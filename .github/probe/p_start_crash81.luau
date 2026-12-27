local PART={start=true,crash81=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpxzB20MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2ZP*8vNka2?zM;{nS7qStp`&dnN*hxYhuGymX7a?pz1zVy2J65Gu6z}Gp=>%Wif&!<<E97}O`tLWM0%VC8VR_GGFm1!_JQ8Sb%&opsXU;Tfd^iQT}*QGw8BK8sbgefU7xo0H-1@Y6_dy<@pVkd<dYHdtzKLJPC`Mg#i`0^V>c%eP4r|BsDin#>b2q#2iK!~;;NACav43d%&6d$-=Y%$GUcIrW0#t-8Q4?s!`I6<lQz#kRVa2g(rP~(Lhe$e@PRu#ZTR)D17u)tpSJr8@HDaMz2_AIS7^y}64^60k9UB3CRcb&HPKM#o|g(}6J9a^&6-Q?X$D;GQ{vGQ;$&t7@3>v5!zIaA(d`&2viK7Y6RUR=t@Ug?MLyPYX6&;IU7p(sfaS-Dm&52bt<-mA~Mg?aQP*wB^Qy@4>DI~P-w%$Fm5#nz;GzAsar?0kOs!&~cTKF8SUH?an4cnO;QA}MxCZ~avsHIC9!<J$4alBt8eOWfz|auYeEcuD0eFQ;ww;l6d7g4IoeTjeAON|EnzU%fLj@wR^C1_^Dedw&jYaKi+&w-(Muqp!p>*A<2iK4klrl$nA98%O}*zrIq*R;!gUCD2Uaw{j_Fis&<CTV%>;0|!nBoUP({)@^GXp0xvG+l3`8fkG0U8HY((S{4tm)VsxE2V@i=!7bf-PObtdJZ_aPx6AHwZZXAjM5`CtN)cV`4$ua9HeLY8G||K{YM>STC{mDk{@vz~7*Im(Zx9WZO?b(N0R>D;NwrHV6>_`49;I`sr<Hh1p4_HZNjs;Vu9QkmMOtYaHCGI9tpwXhly*sGE?4IO%g?&Gl&6o!Gd&S_eiXBk>N7Wq%-!di3<*l)t5y(z6wrcU1Z3ledz}+V#*GU$Vzj=HGJB2#$t;ws@5G)Yny4`hg}WL~Bb}5(?Pc9t@$6R2Gb1QQ5ZGkd4zK8=a_}dnKM)jsc7|n3ul))-$=C!0JKbHc-espLAP*-<zB<?hWt|BEg|er!t@yKdZM_y>UA<CzEB5IB)tGuUV_IF~+ueIBwsmD|3?M<k1m|OfbK-;nn;E8L0DvGk>2^P<?d4)6OlqFY^{~I4_GtA^7Ql!NvV*Vw;c-2@%&j<ot(t-zitFy=EH(GrO1o@m3P?__8NYkRa^^tryUyQfYpcIUrq$}e!QYU%)2}yUcFPhg(ES4u9ykU&U~_jSYNO_dqFCG)l=Rpj5C}yry^mp^i26)kB#zZKZESjSyYpp@sDujiJHKA`yw0nh_v$*Uugw+L>S@odrkL8?eXXwX=hqs$uHEBnKhytOvBn+#YHRm@sdv5mk8Rfes$SRO>D95m9i=nGW-Wz<nBc(&TnDmN3xXqQr!e+Aw8^oRv`gz-OeV20EhMx;dkA|D^Al6TbXJZDf}ltw5@8?J8j6!#u4pe{Bw!c-*xoRCxmvO%?k$QXR%T3nbx&|4W1)I(^pY!{e=)}HyC-%eaeii1sHs8`QDk>f{cBq-cve(MBnpXAR3)t85c&B1UdI{*CG^Ov^|jWM-S41SDAo&0G^00HgEg0qI}fB^r-NR=o%kY0ud~_C-mX@CL%iu-sXb;3Piix^{@>3Q--~F`e@SjJ#n{g6J$ceekZZlVn^Mq%9_i9^{Mc`nBeaBMrb?Aj?T&b|Sl>t&(#4XQKv!*;I4leZ@hs;>Ga6?O=i0X#&u&Kk(my}yttb{T<fSjpbe#8S#<QEs>FRxt>Y2;Q=uPL^<NxjEI>s7~W?KAl9a{~j<5*6n*K*lk8GJQ1(|PueT6Fid?lDX$Kr4Y<?skBAhMegF(qsln&<30y?i)P?ijmFcE-KUG0ZB2_EH6n#Hk^50jjs16<!rp#d+}@??`Jo)_j-2Sq_@JT^EruO9A*QyF<=Gek>&iJH|_0Qb}XJXdSh{|7@j}1`160`*30!R?jj{Fe@aqomXy@ra{i0q&-AxiH*48$XEWaN*K6yg_Rdb$=d{K1TW5K8Hx{)Xt=0Nx?ILPT>%}&6c(dE4aqgNU4r#gPSj`c~nxpM$rZ#)sb#0}-Crhh#*AxG|nr2)reg-hd<?D85wyZClBK1zHvF0)g6dtd?d-e1&*4-;&(Y&@;WM|WNvuC|RWbu`h_)PF3wMw1S_7<Y;?Jiu!JN_btRJ_%(^BvnaQ;uqvi`=BkS<{0#T{<RDu2aLvO|9)XnXpS|>{dt?n5)nZZ8Q>nESCT4l|;iZIihF}DTOIJbZiktP92T1Q|a?Kx_OvN`HU8+Z4>jC4xAb@zFl-)(xtp?7q1|v^wQ~|RP=gahh1A_y)^Tne?#jfZ?@SinVG3#?y<8HSN3KkgTjNm)7u;o7A)=w6b76)fj|k01Pn+)AHT-haauoym3;z%0;c6PO+=LJm0=>aRO{|itUF!1UFof!FV&vs;qG;{wt60YjW6!J>MrL@b?!P3{|%HVtfaTeH6s!LAOMp<02mgKN5tV^JRXq<)Aj>lkz4^m=fR00sCVP*AG7%Wna@ihI}$)SoPkDCtGIEKR2ZhxQ158YGi~t8QloVa@B^gP*SB=ce7&6!wdn4we%<`Crc3_C!nzy&d+-aheTQp6HIL!aCwueq34~cQ;N&h1V4ZM=ZJ22<6jkbmmgA#N`HBc>uH(zhBgL#xB*{4PQI9_o)CE<ut=N=g?b2)l8M=nG{?hsLV}PlpQhrUWy(_Lgw)HE56LJT^a&JE?v7BmW#30-Y?az^*l%dVoQttMmkJ-`D_NhvoP5c0?2}o3OEAN7t@b37Mf+hyfW+1Jx!EiQAnR{Tz>aCg1?o2BO%={D4x%^>WX@pX<WQ0&u>E;kATb-Sl0s7UvkNdobzpKRJE>t?!m_8eB#m(UklHS$E4Glp`;!@BJQ`57v*jou9m4GCZ*?}|19(nsSRBUC~<4U=$aL4jH7EJX*1D;jQHY*DK$7S^56HhrgSyfCB7I;awW)C|8WiT#|-QXN<>KaRb$+^^>g8wL*x1vEPwK=ld(ixCuHSUnu{0k(2l|im8ohso)8<<H?3c3dkojRu=G_*(6ks?%~TbQ6%G5*8o%oS4Y2l)82A-%C&xy)q?%_j<=i=(WB4)#yJzYsC*Q}N6W(g6J0-9!rQR;F*YoDtiq!$m1n@CYVW{Q79Mqp`VCUw#R+shx%NtzD!Fkal^=qvh<d{9J@IjPuUR<I5aE9m5AgvCJw;j)k>-;j`pTnIFgXGU&8J8XheN#{pw+MJ<v+5#R`I@WJwBewva2H&=3tgO+aBkyw5Q^JektPdV;Sw!-lz`B9#o_VH0Z)r%sw3)*3s2}=?3{TR{VmHUW1A}$Lcz3UaI)KlS>8B_dB%u<{n07|SB_`nnDEmh5gyr*L3I@3T5LFp)F8j5FSjBNFy6E*N#X!3@+LCT^;G}==TWDtXc{nrOjb1n^m;o-*WDUJX{iPAjg=Y;$8X@XyfK7#dM)Zu!j7p+`M(Gi1fV~lkU_V7DL8Fe7h@b12wNtT2gHv`c-G)7EPstv@VugzEh2)nf8dP&Ckg^gf2(AV=3WMCuKo7dx(-c)h^PHw|9J_TAPI(d53h3M}k5E3*y33L@u-jepE{o3ZoD22#UY3>$5R&U*KM>H9d1rg_JK%ZsAG%r=x5zf$i2i&5e)4ls%H1y>-)3jjCxae>r3{LlR*pvJ}L&MxTvg_wX1hNXqX}7hYhC-d=MWat9;j#0pbxcIP<2nL^0L*Zylf<7<zpZJ-hGG*p4A1-2@OCKk`beQRg^)XKJPl(7<E$7~82Qc;`3CD4r4K3^jnbyike1n;1oBO}6DF|UF*KwODqx-O-8l?R>3tj|w7;I^zkR)ud#ODLy1yTij&V|+U$5M;6D)_)OTr_$ppIFs<Y{dLNx#vFVKT7YX4dH0AgXv2<Xz`<z&sR&#cUail^B^mDmd}!%`I6FzUZxQnxSsu)&x#zO94GNv?rke<amAgrBR0(5&$Cj#N))*?m=3@i;r&c>tj8-w3{CWDZ_Ds5A2E2kJ$E%H(cEwC{ywl^0P@`l_iSZn7Bdk#-Mz;Xpq^qerA)ICqs|gwqdSS55J_@M89`aNCJw`YlL|yQT80^g*zIc&@Y5!H6F%YUmtjTm=WkEHJ2gPbz+95*!DG5<%*zX%WeoWhWSbkjKZT0T0+g%;rA)RjDDfMChgR0q48;}myW+U<FkMrMpL79I|khk0C{zqqu`01j)a{g_YyG5jj<y45qac^+)WXd>w0^Jdi$)LeDaEijJ(wUfT9BczX;|-hhX_IRa&<@x`$Kh_7uYQP9((SW~P1xIqh+uIH&ho!Dx5<_w`KKA}yO36^LA9XpA1bK*CwV3I@(0ezbgVPX8pNFKK~ZaAeGEF2b-?L(~%CN`^HAYr!O7iy1x$Ofb@HWjqR%aIg?3N<NW<dtVZ2VV#BxPo(_(<aem^31{aj6#yC<*f>7nZN!&BYIaS1^Bx&fAIS+WDd+@8c(dB(+n*FZ2geNCmuFe$q7un=ndHWEU1+vfQ?lBLwUts8Bbi18Zqx)n|GXmi3>f^EsvG@Dqp}#(q`G4370V?%N@<qI?|`Mrm)C+N7`cYcXE-w3w?*i@D0ZGZCq}tqDd|!fzlbYDka0>uHr}DeH~HwlU~GJMmXMa`PlgFY=x^A6b^D?y-mO`EycBVw9;vA1scg`wvU~4|b{&@POl3$rX6(S0acQ5?>ht61Q~>ER;t_^kw3+TSxON3Ll>`sFViXdHN6vJbSz(;6O0?J00I-J>tw7(WxX-limM(aK!W{Ca&h#tl*I^jZP=E|fzZH2h3VENYkAa+n9Ev2br_?dXTh=ldxBiAd*E2oCWsk}5AY_%Fet0R(VR$WL_mq+Li6jNvJ1?8z^42)RB|ndvGp)j~$b`+vWx5gAk|99|Zw%|O8R*x1fY|^PmbF!xJ-IXVVyULFMvP<J9wNkLjY##kE$|^=2qCGXuv~I$kv5ab^n0Anq|}7Z+gPFmRi4+{jz5;zKfuYU>9@Wp2#JB)FXS_2r%#`)%NmH)FjOuT{mOWVklA<a=)CBu_|$$_=(=Ucje65LRL*D!Oa2rhWl6x-nDcI!$34~)fO$Nq);LCKWLXoOr3Bl5cM*XYsCf9N1fD=7(k^N-Q*pW~z4iupJZq3rMW}m+@}R=5CJzy;CUXC9YpaM5dRA{?i9j>qSrLicB%axaDJisQ4P+pN{knz-(cY5QNDhXAsIGnZr+_9w(dI+&JS3V%3)+)w1y;LhV_7byBt})O$|b4-os{LENo=mOk(%*TTy#fy1o0Ie%5phMw}UM2c>)POFyB>N9-yM7-gR;wbU>6y`PW!R^0vA+*t0Hw@VZX$gqCoy{&HekLtLxtBjkYYB{&n`NHpt*l-S#=LJP=+#oZ`?26iyTjd?E)xB&bED(ooqyo3`IAAydO$~usod^)f2Nfiuy=v6q`yzWSS!R@K6=F&WpJ#N=&$?X^sy?1!tY6hH?A86Ykp%P$sA`x3{X%O~$!*ag=#`bj;YeSDlgAPuWs1Vwg3aBCJHfmHx?ATHU54??eB`(m}iJx-h5)<aqm7V+tIm1D>0p{8x`_j-Ex{(mbwVIu;;J#sTp}>Cz+8^k@z#EWyYtJs@t@cj@4WX0T|ISknEdMYIWyJ%=5j2zrh-R07tpOlqi7K52)*4c@Y_64~7KJ&GruPFx9o$iDK#@Ic=Ch89SMq@HhX1m%*I-mCnT1A1*B}^^pw7W^C$czzpvCd^dyZ|&nNI}DsMSCq{BAu$90`E#KMd5^$}skgnNm|Hy>Ye_N6wf9GcW&H2@F4d_V}Z*U%3!5T45nQpE2>7R(by?Swc7ZohbS~_Ri{!X<Ri68;{rwq}OUqAl=I+L0DSJQr7#L%?Lw7M;I%cV;bN>kn&b58`v#pSQ5~mfeaEp7@WT;wIfZ+HLUGO#xFb%Wg%GpldW<kh7n#JbX~V%YhrHxjVt2aDpvqcn-cl{@J$VOHNqDy4$Hro>&Yw|{FZYqV0Q5=q$=`tL&>o`^A5qApoK(XDgWi@wYq9f9)^X~LV?H3twKOpbA=(GSjH`mzIrSHAhffT2+`0w71-{xzerYE!3|};B7VUBV=LI#cEWU!qsQnG3NZYsG~y?kIhR(=E*1YoWpH1ZCm<7~WY8j~8U&%B9nCi!CG1vcQR@afH-Yqb1nFvE!HNjLYSf)a5^~$eASs(nKw745!m>8PCjSuTtWe$%QErX~9_ao#5E21YPpnTg;0I}7lj3;<M500n0O$(mj<b14{R5@w)0R+hH`KS@$9tcB!E{TkMl4nWa~mZ_(L*R!hk9vOA2h;An*=OpI^S>{5f*>+D4W-$KK2fkJ)_x2ZUSo4Sd=AF;Ms2)NB6(#6cy3zD0~R1UFFoH67=Cbj7h}zYcPQ#S4)%82L}p}V(4qWYhBA|#p@@!sqhP)L<LDD9*=q++@;OoOE?h}5>8Z(>Rw+gFXxppQL9zZl}4Q9UFnwRNxpsch5x<^1ksq4J-@?YCPK|Nu=-(!j&?~pw!|CZnQxPKvmMJXDIFUYZgXH87tPOk<Rc*cWsC+@)*1sU8C1AZK)<Wl0`r9=_sWh@H&GuI*{qA)DXUVRZHGM<dmT!!S9p9>h=3(QrZ#~cF>nV8nOGcB^MF<@-f|Pg;GU<sJ*#5?)@4tzNwx6cp%e4?p&lfC&rm>vR5T{&?b-wnhxXCdg+dnSD&|Kx8^uLTVsh`2Xc8Aobg>&PrBC(n&FX4nRmG>T>CV@jaG~IpNccu%pCI=BQ`AGo+m)ZbP8oQ!Fkc{8^ZKp}A@@@GQz%)NQ8yel&ISTJ3P-6wdFaaTv-{?+w*=EB`X5zhQbHU@-C9Eve29d!;~)xV%I*NWAWawd9-<()fU364%v$=%DEb#{Z>ppH|JgI#1oW?FFgkzJB2=>CEt*cI{|}ryBud9><Jfuy>2q{4Oas0e4g1F5&>f+h7I!n^p-CQ(hb2AX<%+b<=1FWfAO}tU%#8y-&6Sl++mmb8Ic71TtGWn<(-dL9S(C{iLR!1I`o`pZ;GvT~CD8M0a<)b1M7~>xprWLMzLE0niwR;g8g095aF*D^QwyzSAzLtDz~nKXn^hBNA0xTxw>KS+c?{Sdi6NJBFauV{+h1eAO9H1$;ow3d4&kORnzv!3Hes8tr2Vn{Ei%!Ktn_5nP@*~5iFEpuJ{S@!5uY5bEa6OdANwuy3M78sJ8T02?7N(W|3uYUY?0@aE5)q9%7rL~i_BAR7~(zlEQk&$+}WTHm2t3&B)P6_BC8`uRR*jL2rt7^3w|;w1+Hu6#CQvony`p?=WfFcu%_;>10bX#U4&-Eg1OxQNRE|3LeHc`Il#<is+BF!JI%oDgGW`Ca|Np36RHdBvy1nGXSw);Mim1r7jHurpW-r5X2YM1C=rQS1_^hJCb)^-im6u#JQy<)_*eK$wQO#lfr=iDaB~($Cq|+<Bjyd+G!gTdy(hT#t;Afo@c1GiDjfaFF=fI3LnY*^_s6X5$4a{P6;Lny5wWtuB@P%<B5CSd9#wtPMEzXP*kL46M^2NiP~$if1tbv^mB~Tub;$|Woz}R%vO!0Ex=g^fpcVd}Thz32+`zxP?{OtnflFQsC(^Dhl8;4Z1HN%;lAlebzv7Gvz8*y`4SzjHwr9kVnKR?}D@PB|4FiDAm*CS4Jqe1>aqr8N0?RyF6{}&1Oa`MAAO~ji*|{(aB58TRt#z;ew|o;ov+8jZy^6RV9MXc4AI@bRuA#*^25?w-uynnzw^YHxg~e!)xAp6;&aKp4K_ZiO$VyE^J}B}!&0%oFwB$g|?mLJ<WFYmK)0+%jrMPhNQ^z?zalgK-)QNO6MC9(MdiGH08kz`CohvUQM3Of~0Il^8X3N8HO)B-dr5qBf`rILMw5oYz?2WerZT-b*b7h|9vEgM5=kWi(AKJzv*IBg9h^1YD-uTUYlnE|k3dO-=!jrzGHJo~nNII31i-a5l!I;f)3z&F6W8<I>sFc?@m{B5Lh{*omuV#>2;Vg7mWZYDX71aEr*Aq$p*wpU&ATwrdvRSBdEij%I?I8g`<lQ)x3;MR8O)uaFBDAS(LE|wgdvx$+<#}UrBy88cku{UMX(JdpZK`dKQ@~m&Y_L64ID}9-Cm|9c_=S$hj*jr(Yr=QenW=5!pb9ypmS_<mXWf&>0ZMr~UIx_e)FlC#f`40_)+|b4LDT(KiWsKZBh86X&?^fOA!U4Vz_jzEEi1a7lB8t!09FZBZ?&c;0z<O`5{beF{AmlEf!uPCfep4hfNf!9`12^($jKgkzjLM|N#~F_05Qt29ao#{shQX`CVx;X;_N8{fzUw{No(NR+8Xd_|Bd2mX{-tB^fncBh-w^eHT|}%O|4qiNvhI&jv~wcO=jvmjRytKT0&j+v3%6G$k_u-X-u00{5@xu4As!rhtKgZ6EE!CBWpf8I`NIxzrJh?;x(oOmS&SUUHWq$MMZ(ojHO`0+@B)fz$upq#7C$GupdGH?)%o*HKj<Stev%AW5cvJiByUC69btt!0DWwZsN&d*i#P0h$m$L_q7?{8o=qW`pp}RJzb6gf7%*@tq##vOhe&*8~M5@2i!>ckhI4k8bbk*u>)*BMLMf|rGQ?8`}-FWTgBtb4Pakjb%c{Q9RLTb#VbDjV#A3Z%N+P`Q4h*8ah`+&J-X?U;V1dTdR><yGJblQkweiGwNG0pNe6cPPAy|c<5#9D%Oh1$$Lum*Avh}a?d{Ty^eDf+9hsj+@VKZhI?F5sj5gIKKyJ`y%fq9Ru_l)>|LhPuQ=#z+6>H_{k_7>+{YN%~I(74;j2ohOOO$If&q76-N=hhU+xVKKw0At#XH_L7TtYfb+?`BxHrEz#O@I%2#S8cU&Ykd}^BVIvMKblZ*kaQ!tC=JGM$X58<1yN;s}YM{`64!om1h(Mb~Ef0*_@npVUvA}(XS_+Umn-Y^Bfn<079n9H?+SCN;}G!SR6=sfi)%*_L@|{WK>8Z2T<IMJy1+3t@$sQ!Ikq2DXYHN5`6VS&15z~y<s_Nf?QgOI0`A>c%xqCh>zb={L!_=zK?mF>>U(ohFy?J*X05XEM1Y%9m}{X6Zt8pRO)UjdxAp;f2*AIu%h1=qjvS_{EbJ~;il{=1cQomDGQ>ze5ryut^_PCKjhzsq1;o$5N5^$ZwolFC{>^#bF*Xn*<f%pQW@3_nFnMWTB}+p-(~xuagqkjA9p-6NPSUV{W7P7B;p!Nr;mR8O_t{->|8y#4i@gmOOC{xqCMt%^=2iSLQ&yuRK8<KOK?Gne`)E_uwV!~V6h&<aRp2PVV$H~5LKOsIEGkNu?vNbqPfnGv2Fp}Qz2X}g};sZ=>JIN9?N(Ob8=D(y206dijr=_o1Xa+V@~vkQMpdXv|DiVzeOP<mA{q7s6B8MYc^OM8v)AKmQVXG;!-Z!?)gHxb1PNRlK>AVmsp1?{fHhKY+2olfR<+X<1F1sOpcutYXn5+438QCy`88&DSw{SNB)b!BD0l%e6QJGj<CpYZANRc3Vu3}X7Q<LXR5@0Q}XLm-4!_05dFsXm&xkn5!Ix>BJ|GRzk4>k8UC9g9F!C{K7Qte9;`zO(;YzHIg14?0^GSL5!Vh&5hni8jto_ipuv%OR9rA4Q<ynqEhRUUFSbmkZ+u@TM<>x|%q<ZMn*WMRKp3Fw)0u~q!L+3_MHD2Cb)PN*ASp1KTD12OBG!N;A2`meUle!@@$}A&HG2>-2?|Ld;0Rpzw6;MmxBn4TLg<Y7k@r@X$!ENMrH$jH-|)aldM#<+OoKSti5+I*b8Yfq4`(ysYEZO6Yi0}gX%HW8b|-o)Deu+(f^H9c;$u}TY_wsSy-=dQin>dhN1oWB^*pfF1A6f_y(0w8H8zIcVc?zanob7|9Op0X#85rc;9909r9s-R!e~X>PD_1e<M2kQ-Y9<;x#Qr_O)aM{0x79NZ2HD9EJfK7!F?#2I&c<GUI^1(ceH~I(iIyqOk>O=h#Sz<-PE{13;LIdn!`;A&y2B&&G@64C~W?_KkBFLxP8jyyoAaa=?%cK#kB62fFffoVZUXr<TpQll?=7(sYw9dHw-N$-~gOaM)lG?1>8r!AHJ|hOLTuqSPpOpZka)X=TmD>-3yLOts}=T_kgI%KWb^0t>Md>d{Bsi6^b(go|!;XuN-G#5O>E}Fpz)2Q*z5x?~;Va$q|e>*TEfhbKT;i9Bgt5#77~Zn<avw#*XUZb=9;vNvAy-0-b$t5Yg6uaLfHl;T%VEUzJ`!>w|WTKo>()=6)~(kpXJDAMqE6seWkQJZO|8%cya*OX-Jf02*yJ=pj>wB;BorS=e>J10(qYp<0|{MUDyv#j7ra%}%B67TsWCLydVxg5AI}Oc6nn(kHrF3gKFhI<xnN9QBqd?Rtrb!H60zA&fvDin+2$5MQ}?7g#-wD&T{kejjQH!h9B@imf1gBPJS~S>)rbBOwZ!;oWi%bW;O>+p)<?Q<{$<N$f;njievsoAuOX-aRyOf9Qq2tWd?S=c)J-vGoCHN~F+JfC=|=ydw2Hh_qoHu>IK322`+jBwU4!Z=^MI1cg}a$0#CT)E#zAB{(2znNCGQlahj?Y=3{$^@s7WEZ1R8d`-90zjSd{+}gs9SI-doGTBuG=0~j(aPc6ehLdz6>ZeaI#a4=SfJYVUiXS{9so~OBKLZCe_D=|~X_u%>{r!%Z{aRlu(oOsvR`hCXHhG3|cPwV`36F1khTj_3JV2Io-x6$YQ%d!sq@ZVl6pNUVP-Xl+epva0hPCxdY2;4)&w9ICe}@&*)7)PVZ9l$$>Z$J7bKSj!jZ`LPRNW)|mAD7u@U;^fbN`SKIC*L#FZXT5G~KI+hBfhcH2U*jN8gx<t#$iSq|}S`o2+ke>Xl^e;hWE9jv%-*tK33*RA6EQ*E&$hr;sQSQGm>Z!TZR;vS<*%bWM0|66pvIEkU4AxR&)B1FnGcYkkf$_Ac*LikTAV%v8RVxKA#bf#nb|S_ZFyR&TdHC=?C&Mtrg#MVjoxb?xSnx#`#&C1;!CyBA_H@dL1dOW>;&`0?wf@x(Ax5`*lDWD^``!G(q;EZg|3MGI>RhnpvoSh>e}Fq0w}t1b1mT0GC)ADqiS^ET{I%Z0IR#1<l~7@0bARZ!&(F<{l`$Zv+oJWI3+CH+<-lN!g1224Y)bV*}0A=toP<<Kr+4&<@AljT8%iBafSN6_Y8Ks@X+i?TXi7OgsUADT2xYS&g+Pc+xxX~U6c;_SMn<q=ws&u5PAj^>rf{@E)D{=ruwR$IKw5fGL%ssQ>CY-Nd6fN*UI?p8+c;LGq!U{~bPZ6puJwSzTBwL}fVlk>bjuY4`CG;)?50hU~WoGlxGAH;OLS&k)!&kSnGrf_jKTvNOE&L|N4UBMsCcCUI8U+|kEXEQ^<9hifKj<G&}5<^yB#5t0$lxc6W*xW`H$dQe&)UH@9_l*`ZWEKCOu{yln3ffa2H)2W)MCr$|1s-t;^pSnQ%3hUP8+O-v6meaaPqOK#hV|#k00#Rbd-5V;pu}drZHRV~C3$p@VWrUALiWAOYe{l|Ud5#3fp(gL;5aR3>ONL?y{NA2tOm(Ny#%>XiE#VqRr!hXdFug2ae7YIpz)(yRQfIVDYCk4PJq8YG3Twy<bIv~A5JUsfFS5>_ee+5V_EM+_}EXT&iir6F9>SvS}BUiRg;>el^G&hrKEuXJP2_wzJ!#+s84%x8q)agNCyep#f6H1CX#N}3p5vVM})O_qSXL9*c0NIV#Xd+Ogl;-IZda4Ds?k@eEllnYpi+-M>JF~goWZ>Gqdx$y@=oY2=g6K>ueo_D~qBAL-y*W6VU+(dsqY&gQ>TGm(8GZc(KH}mj7Xpn8KrM^`-~VwVZ${6i3f2NWh{(4>+a5_Zic+1tZWl{TM^{j*{vO#EilZ+pa<e>Rx-KoqR`M_aiM-N)`0>%{A4l_+S9;5VwX?v1;A^QfzZ<VXl#DawhIiylg={goE)l44Mbi<HVFmc*-PwWotY>mJG(xfY_dp!KEDKF}&iE#s2^kH0hc244H4G;VP?fGeICBeoiugqks@7w|mKv{#n820{{EI$p6gXgDZoODzotBJ$i6ZpVZQLg{w!TH;=amCypU9tS;$^%ZDFpL1e$RZgy(uFLoz*cDTHH?Iy(8eVAcAa#Uvb1(<zm-kt7Fcl)`Pstc-{h}6WpHSj@WR-#F$sfy6wNBFN)r|<SdSMZL^#Y#hfq_g-U=Q(s*Wftg}Gd|8$5oQgF>q08#MSQpF1nr%(PnbD<g(Mhl!a+S3DLSS(4%)Zn8}8BjbNPmk6-CuPhb`sv@~vJc^&U&98__Uju7APC2z?43Y)3PtwloHAd&=va(X-^8o$JP92&c{hWuriHh>UAhjYMS@E}%(%zx8c&z*!v8oG*ZMAjI`(7TG{y{D)j=G;Do1*UK~~Cc5(183aX5gE>Rulab^B@_oQh9@7N(mVLuU$P1xg`#u_5>3hBjETW^HOattrn?={D(UCBC4s{8=q#T7D%JN*nQ^`{T)~26e+Vw=cFRjC1Oy130Dw~%Dt7j3_09Ko7`In>!U^AgXxEmomsDE$B_FL)P!N|TBy#RV?sarKf_*O%l*?toCp!@nKu{ywD_&<nUfIpBwVG2kOopHz+bPY`lBP|K8O`L~Rc5IRKK;iRf+&hb@p?QV>Qsn;s)bAh^l1rD)tUM)&ev|4{=jni(SLe{eaJrl<(d)iMVo=Wl++Pnvvzl+f7~L>)0_G6g%!zo$1&%ySX%^m4eNWo&7;=N}Hj)n}=K<NMkx@^{(f}+4TxH#{oB}itZpQzbn3{!Oj<X_{ZK=+%dZ(4%V@^|N@BnN)LxR{P<QS?b&V6`fCkeW^1NMDhRZ}rM9-in+@nmAwMd`;}L;`1hkWQw=Y>J{-rp%K=#%Z5!ntJsIN~Wn^2=raf8O8Q6eJ8SHMO3fZO*%H#Q><6(AP0mXZ?VWpk;G(mFT*hOO6!MM8Xvnzn#2zWPgF=?E>10n3GOL}?6L1dH*7mwH|(N==SvN}cP$98!QP`UJr_$B4ZVn^AA{Sy(fafQ{+@V@ng|vwK+Z{O$pKUM$j!g84d6fGv8`=o{nY#Nl^V@dG%P--_0#G$?kR41_OzhMWM)$^>Raj~JzSXG^dD5YD0B%ezgkTO@QPO+vAsy10?27{Vjl^5>eI<MMrRqfEuWTesUr1q+gt9w5MBQHK8Tb3V7G?BwfZ1@<@v!$hjgcM8nQ^+25#?z=~$&${|DnIf^hXb52Bp8A$QUuY|*TE;#2J);by3e7F`xhdF>57QHgUV^qVb8P&m)yDVk+$&SBkT7_$=fZhz9s?BuX3bXeX7-&%{XZAs7h(ju@lK^?n+Lc_F0Xucz$e999OyD!l>CzH0PHI?(x=(HjQGuw~Paf)u&W|gu$-Jp+PHrK0P#^$$~d^fZQ&=cnX&X~4B4!P>XR%Ni*W=QYETn6*Xh`DJn1j8<#6dGxVAI`-C%G+jCKjNPz%XK+^p3PSgSj{d>m1e?(QjTy~*J9}HKR7)%&nS!!B2OROZqt2iyI854aOHRvTpjaCM*|;~{kXlxo?o=_?m3$_%1E1D*NO|+#==GCNV=(lflbKP23=~xQpcz_)KZ(5MF+7UFzh$`#KXfKe6mK(rBVH+^cf^YdOh}Be*daP?84Zn4h$PjU33(#r`XzgU8IhJk%|eP-@vq#i`1ENe$cjie*!bnJ8q(?sz&{!8MME0@N?K~vFcpG86DY!g#%2usMXrrPyg#w&Q@gAgi{oNbaEi}pr`{lj8rKZ4da3cWX?ev0S7aMX4*g3WUNZNN<+73)keQtjupDTK+$EsGDkX?dP-<%(ed6G`W_k+-*NpB8{Cd6#Gi$TxiRwfz_>O_33PEDfWkFQv?RAO&r%vgqk3nx<@J|_HhdlTCXCA<;~tb&E6ye;SZ{L|$qtuoEBa*L)7CC6xC!{sdwQD`j`cKapD2CI>Hu`H&Lcb7jzkH{49R2El&O7bU@TI6=$%Vh*c5e*Ft*U=F@#mdaK?^}Q(Yy^o6%^GY2Xjc;t4hapLuy{$MK6kWXNFh0f~2}3WxDf?a0(>dq{IHU^8sA^;XFVLO}|JGV}{xkcx5`N?(xOUL<*Mnc=IBA-;__QTDrtFLdSNx$?XazVLl~>%fn&_h+t_qRdy(Zn0eky+8AHoLl4!%@_4iIfPxGnYo&sUWlJkHBDQXhnKak_ma<y0$Mh!(%5leWRgz%XXAbgDD!D-0yEf`vp~AeP_mM2%t{Ndyc~~C%+v7oev%+rHXZP)G!+7z)cRYoBD;zLTsM<Vk)r%;<z#|B>RdTk8&FQ9-3qt4<PY+mKnlC0b~e(7s-B3d*^ugJGDHAsjzPV$6YrP-dPBdZ?w^8Cqtu1KCB)6mwgB2dcgy>TG_W-C*Bd^^mVrDpmt-Laqgnrd%T8(tTSN9~4H?&wB)0piRfDc05gH$NdZWjX>Zf!NaBp$)+|(7LY>J(?1evv|VphU$ZG_WE<Ss-ZU6ZRj&<_$s^1OBU?}wsl@?9bCvgyBai&zko?Q_ci_Ey1nGe#|qQ>OU!{=;foZUy7D{I}v1OP0tS3eyI8NkT^XYQLb1JWsV3XM??B><XHT`xXfq9iS$&h9Q1jiV=-vem5eCi9u~i_`9BR;S^&3(Yc=9;ldN|_$@Vyb$zgZs4oUdR%;J-PST#??%;h-En$&QS}l{PEn8j;iq#lb#{#8y1P}g&zx#S1O8m?3b&sLwsATFou&8|kVtc>}kF(|0Z(w-3tWa(Z9h17CMohy4^lj;*MP4c>M@DcHYI1vK?JXr5rqL}-xjA<7#Sc$I4tKN8W}XyjE_efx8Ng(X&{?FRCOV319fdaA2WZ^F>VQFNbPh@i-Uof?eOEh?bZ*{gzeT$sRb$CZwRDVF!W8GBx}rtdgRGLlH?l(XWjv{34XrFMtqhtuPS?Tn&lN1R@Jv0xAlR`Uh;(p+dn^Nz-JV#&dQP%7_Td0I&UqAQhfPdXdf+ob`W;4Max(p%?u&qeU1bhhQdyIh<&^D}*1>cj=ILJQs!+<_$>>)IRf8=14gwe|DZ6a6FcPvFO%Uu!yiJJ76MR)J$r2jry|wx>p)N4*a!@eSVWYn%{=A=2>kjm7)a1Ayg5W+z6$Z5MjkJ88|JTfYDeE{NBqV9AvLL4kNeR2x@1Co#YY(L=NcHWk&_75uQ5aOb0*iKy78^2PhQpX5SC&kG+0P*{X7WmNRwmo5!nJS*bOl}eE9^`1op1)Hz3FdaZkB!oGDa&e>57N7k{2T{donAO-at0)Dh#hDSQz*K{=THx*|Ah_tjN%k%;aHY=1p@C-=W~oiWbt8B8gICf^NtZTFFy|CP7<p)U4R<yM{S9n`CC@Q1BC4nDXW-?7u@*8=@fE@1IqhbSHTT{|O%jvxu5^TBSY^YF>NfSf?{sA1b<E;^_}|1A~P9?u6w*b%p)?q1(5Fg-v~V-mpa<vkn_HDe=V)8h;2%#YyR!>{)Jp)HRzaGvAF21I9i8oxW+<7+B=q?Afx<j@o$tfO~MQmC3cbG|#zFY@3X6x?=mhmBwM3PFy@^#0L>F5}#v20;19?cjfE3`)jl##?9I-$;b%8OUq6MOYn2(2D_E+fZ11oN~Y^k9;(1>|DZS<y7|B2g04SbUr>nb&wFd%E~R*bXbxuA#fNOWYwLO!I3RvIUR6SmlJ0Vc$`xePtkctJ>AROA(Z%5eaynATgJ^AMx>5iu&QPpp-dWqmN+)!YWBB;dBBQ~bDF(`}^}&fqd6FAUP8}XK%IaQ(>SvdFd$-!S%uS!g-=nya3*uNV^43_ywb$kuN7ilZafxc9h_xqd>(AP{3Z)=fXFadyhxjLY5cV%6Q>g1AL@m>SVE$at>|8I7NrLPn$QnIsE#k*T2hg%(fUpV3D<w4MO)v`q;TY^k8};AjL<poD0tYh=e+>qD*Jr4l;<5<r*F6rF;Ca+}a7?HDGw@6#uYj-|<!Ok#A6HA-SQHA+P>d4zG*LS?zF+vxYWq}9&W8BCb?I^6G{}v58of><e<VXI8R;T?!VaUZpleOSfyym8xteK4*CA$OMeMw_mJj^hf#&A#qV_=oDErbP<pL9jmKqQfr{n~nL2}_dubFSopvN{<Ht&3l@)j5GTRh3Qca@TArs*<>o&d;v1$=bE*U;E7`zTfXZifO7VUl#dPUWiRCm0Zd@=pO&6AXOFf(KR8b?ut{5SCYg7Qk_wj1x)b^J#rbf&hNV3O{ZAsWN{=m3Xv98|xw}^JlclKeNUZA{{VZldP$LaZ4u&uzedBX#h~<LSPL&FN?;eVRL)R4u4qETOPZVd+e1>A{O^M2`pbQi@xtvCywt>`Vmi%ws~MR;%w##6V$-%>V}aj3&82FwkOy?17UIYLCB4_(qX3%=@dhx){VgT?^2boZXQ=x#>L4w<gQDtu_c0@>L#eo2=N)Vl=5q~HMQ(O9wY+-IsA__O8QJ$WNSdBdSyF+!$5D1LK=6zF|DKqYr9F8uqzvgAA<O;33WkGXP2_wg2O?aEtA}Q(C`9?^j+CytqR45^1~()hM4df0nykw%y+72kUU9?4%Qoyk}Zr-{D(LA8ROLP!rrfZt{m%=nGj-k`$YsU)CuJPqZU6-hJo~cvQ-i;1wW@8HOX$r+7wx8S7LdG>c$Wx_9rh_E;H}>xiyi)@*2XDfmuD6$;%vE<N8uW0%3mze@e2>6f^%(rfbltYbb?X`_xVYxP{f-@3%>LXYz*}a+&P@jbEWV%OL_4YNrrL6_~{T@C^Ia1eo`RvZkbnPIAXkz=-pnH+n_T@mkXdiXl{Lbs)mcNrWyXKykS%*j|kNXtcncs*o+IFx>{>Zz0P3$gZ9E4WNw@q0;VNV<eLRHdng$w(-Pm#_)hm(>Jw=^2Sc7Tvr}22OEEgZt}jED{^?%UuhI9jWl17i#ZZ|VsAkWu6(B0$jFNt-x$~T4jWxRth}&_G_Vyr4`F9W<+vNKT;&|cH%K7{cy?$iGF#{l!O52bQXp&}2-S;!Nr;Uyh|4>r1$#KGhrK5tI}g~0U~coXDJ0lZ?$N%+X&1$>41=XY?yvH^)LlU|ApHYOLI3YIb~a@HhBo~7xZH0!M522e-z+D!6#Ce5^{dXZBD89;WHew1DB@klo5r4&Xjs8|8zE5(nFEzS58>(2m#qe_$a%A7&S!b8;V`^1&@~so=$FkB*onfM9d!N0I$7Ttu)_i`T@m$lym*<=FwkeU39bPQNdWAdRay)vr0Iu{eUw{JeSoAL)pmEBxuFuxFB5vFqu(Mg4CVrTPpc$XFsr-NvPTxDyt+XS(?6w9ATc4pHcNdf@SFz_Au4_kxFwSnl!oM$d=^B{rtnk~Xi~`OXIV!l7KK(Z9hFDyuUG+1<QfNSEsr+H#K;bg7M=(j!yM@3?V<72>NBfMOPsO!;>>Bib$RAifc|_XN1c2)dhz5%C9F_u%kcF0bQ*glvi5+|=Gne(W60e%{9U;5uX@x&UlE-k07U(|SQ%|oN@XOl-NYR!G<yQykl>FDTrW4m`i&0BGR8L6p?JsqbaV*RZ(Rb1#>a81ZRyIt;55nI9bLj0to3JeC|DTdv0$ky6D&RogBq>%5#i%bs?vxn(M+4=AnWdrkix4W3TM~gU^sux7Yu7o=VMlWRAwdd`<tDwr?1S(DL@_D1qH#-&@L5nu!se#SzrMS!j$dfJSskwxw~{u?g;hDO>ErLL*E{n{gIzyemx|hE{bneDu2xTse?$EjPOw&=FGS4Q^Y0<I18vJLW3qzHU&bV)G8mly!IyA*yg1_>8~mSqULC-y+_srhO_dKN!jp8U=7RzdVHbVn|y_I1}Y2?5}JL!i!}0B``dr)XeqD3r~kT#y$tffYIdGRA@G`_62Pt3*Nf4FQPTDxD=rQJuR6@Xvp8|-JTxqOjbsxk>fszSg&g#cgk0PY?^$8&7#1H{N44Xz{wnEZ*3Po%lFdE{?Vk-sZ}xI_B#~9tByzEQ;u!#mTK#!8MF3vOtcu(7uOmtI_!ysC6e2K5M1Fv;v-%lA_U22Cz^ja`)sG<rHg}wGpkK?J9t%PM!RYny6%S`IUEZfkOf441-G$D%?JEde7O6wytWh?I7Tvj_(<~*R4j=s=OX={<L3*M3C@KK{hc;h}sG&kL%I^kCT>{XID%Ipk8sLSr0FP$`A?=r6F|5QMBS=V#dLZ^VO7#wKuRg}F7|4|jeVW{WZaXcs<+4=8B=&aI-2Pvz3IS8A>KhgXL*lF|D1|cT`aKfp2XUIV0FlZy&nBbLA?P4Im$$k48F(gcDGTB3-Gy{_-nct%D4ena?1%{`Z?9PGd}A_ZO#%bt!vJ9OK-335RM;7Ym<;kG@;<@eDc+f<y#604foB&zF_%6#D<)xJdZU(R!qlDL7jKXi@i}FR3=d%|s5tuADNY6pW9EabJR9cDY#jwMXwc|Nj`KIbFjoQZG@abiqS8#LAu3yi2+N1#NW1zjp~?nTXLg{R3dxi;a>+1)nh(5a-V^OjidhHTPEzFfmGUi5-|ijJQG&=6n_<37uJ@Tc(r`4kXBu9~fI_qI(`8reiPysy@(6d|xA1T?%JO%G9zLK^{FO!(Gs3H3yo}23#fV)2Eny`bS4PD_<?PNB;ydgiKr}7p6C5KlAXj_bExiagInZB6Ot3AR>pII1Vm*T#*2OXpwe>GX$j@>6u{8wE{zl7YZCt)WU|BYj{V8Z$-%ex<ioxT(aiB_WwL`I++|MLaudstmp;4@2ezNYYjwo~$x3K(*xJ5Hl_ZdY2ni-T1)TG0tjcW);cnill7Z9zT_EzMF1*SwwkkMzJcEn2GD)N-+`CgRfOO5u4qy{@y_nJ-}hFf(JWZ7Mp080i_haDn3HagPtKe+<zmPL7u9Q_EI3FFw$$g@aNv_}bF=`PbEy+YZ|!GZ>9C?pdl>^6jHC79w#sVlnKpmlj(CHlTyQAqr8xV4>&a865Ha~jFd^dvoPgmZ=P6c{LfE&P#y{r7UPFB=p?(ziqv5zx1X!{g<cfnNf}Dfuu3@>1$mz#>A*trjCeubK((!#J^oH;cxY8c)2mzDkBKLWH^j4!~`ZTOG#w)<5qbDtzud5tr;JpwcX6Bawe2x~)pVkoq7Cw^I*W?2g*vg4!>LSJKPZieTN-;SWD<Lt4|fWd{=H0=SEH_XsNst9}yxh)AHIA4=mRjlJfxl!@)Re%N*?NTy_8TJFG$Mdi+o^&;Y8>9%OzX~@I9!E!+qgs+lPJ{1^(NQjNm3lJZ%yR@H%ll1ADm)>;l01F7_^iWCE54B1-k@R_iPCXDpP{f*rfP7|D2<T=@v_t@wC&PJ2mvy;`l$b^kRPOjGW#K}LB=f5NM*z;i;M|P0WgmKRQ%#*;qa+uoBt0vjB$+A8m>ZcaDD){w+jij`Z)r%<N4eO-7p3ux`YJ~`xi^CDk?5ymk?aD5S^+wI&=o!~ZJQ3jAg$9hqz%}SjN4h%U~EiiT8PlB!=m5*uZrudCm0S+mSbw8obNWHOfsdEQYI@m8*$?z)xuaE<2wN_0c-)e6gts7!6urt$26o=7>P#nS~{8aq7<e|-G#P`oG#R=S1yW&5r;@cM1#^STW)cD)oDW32_DSXKfhHkms?F$R*UMJex70xjO5q!S-%_8C>X^m=&`ltS_)rsm9;VZYGBQS7)6)<1_`4!PBf7O6YXW!C;IXiop{QnDU$V>o1Q*;Z%@+%<k;f&wM$Wpsw?K6RuoTg{)h!4m<1&Em&>11D8&RWaA)zS+OPVBho5O9%hiy4MyUC!+}WC^q}ZuU3X3wM($DaPp%EAoT}YxW$|6k{v%YM_y}#v$+ZBO2L6GM6|2BkuW_o<{X!!JMrsJpj=F96!Wn1qHmS<mKyHu-eKP%-KQIV~=CHqo#OtCGN%4*qLac)o12}(m()XP~z(zsM8D*sJ`vZczJb=P;(pk0#)hsd$y0CkA?U%!i0D&<Sr>Ock2D0Qo1RaES8xT3DxXyAaL4-5ePI<84{K+V(Q<|O0k4-%_%En(_SJF73(S$ZSu@78_PZe`if`C7}?yq@)`hQFx~Yun8!(;=IVYL@%E%Jnq&vfDkuSXoQnGKN?M5LWMAo4BdTahM2q^9HGIul!akDgC`TdB9B;WjD4G1J%@%dg9_0?dE-~)0Z#X!WLgBD!;7Irj)^!6$s?#eAYPLUCGZWEE5*ruehFKuIriD*rKf$`=&q&pL8dHXnP<I@;v?foIteO3gvaqIAsmuR!?WD_7^ksy_Qqi2L$sswX*FK4M_^*+%=zRu2yn&D94s@x~J5=xPSh+bSX=+BY&%Ht2rUo*uJ|`Zt0t^UAR*o1FYDqjd(^j5{zslWosc)2jZDvgo9>jA_|CzXvc&pAOe%wSdak01`&j~V13!Uk);nhU=Mn|I+G67SBMZ70iP}=OUU2UnVp04Kzd*V5Ga5|_-N;L&TG`p*My+(KnCt1<H1A524`yxdm(e8x6{^}QixwHkuCDF4jCOx00F>32oi+IkCo8%+OtfrRqkX8mag{JO$agt$JXfgf!81(3b~bOGObVoAOKQdK3Omz;zU&12onW>s1V4&5&3|C%AlqU66J|M9I!!UAG2lG{(qtx^D81@Wb#0)*=p-l)ai6M69OBOCgGt<LUlMWWQXHCcqf?0F(p)_A$3C4FHM@n<H3<0Xj4K(k&X@vpp}wDhr`Ytj^x2n5#ki#Oq~sga~{)!EGHdoJMn<94h-OQ&#z;**^V>v6>&J(EUADtDwOidh*YtZN)gPesL()~RY4<lgsG3Du(k%Lj=Q+HXh1@RCmc38NpNKprcRUsH%&4i=%AY*3Zi*F8knHzfiUwiWoAJS<hekLh&#ed;=WEvX@CW200AHh6)X&p0Xo1UzyrZRLIRTmECGba^C*i4!$RN0s3_ap?c?%<RKQ>ymA<+yMnv4@I_a<1Q_d1%9Ik3DVoP!y3=YOiV6UD?Hhk@IaBMbr57dbsT~NB78z~sKq4c+6Obo|QbQVf&r07u%Mi6EtBo7i33>qvpG|X~|N78ZB=`^+^Cbu@|>d%P70la8>G%8w<(x}T&nMhF-21cShlGfF%k~K{h(Sw({u;6$y7ZvHiS=`3rR_0a)+PF~a;c##!PR0fHrk;(L5QZ?-ZD&grQek!uX?Doi*yopOeu}Lh-=|B%yUy5>rM6O+S8j_?+K?{Z?)AOcFZnq_+C=+H+c!xjVsol>vR>`ok_=}QJ7SB7Sc0nYpO4PZ?g5W(th81eJ}U+U3DZCTAQ};gBO-}Ro`!KC`vED=5bo$TGV6x+PIE_nOnp3{>6IZj7=1TPkN<98SxD_Ga+s6a9aoArP#H{-$9CLrSe0($gw;ys4F0JE>A5wcL6QB1q7{>lfgFo$$34`rujdu9YS$#Rs8LzKOX-)9L5Sit9S<-JL9AlSs^8LnI~El0QA0tJ&_yj!uBPILXry1;>@xr6Sy`EpzC<W3(zE9lQ3zJh&-9CwVX{|<6_6+#Sa~ZnHkv++?NOhAd=+R7>DX7A#Uu(?y(y4K>WU9$?R<*4Oc<|(n#Z0b<8U`GNE$++$TEzkQ+TbYW!Vvq#;i1HI`|_H7sd-f4cV-au@?(eH21S>``fk5!7Fn83!DH}B5bcOc7^v<!R5&Paa)XrZxC%ggjf$%;c#N8N60?WdLYt-L@PP6;=o9(g!if!FF_z%wN2hCd4v|^*;b)J8N?*l{mEHbT55$x25_w2iy-##hZA`k9cdc)nr&z_q=Rq^{4FaVu?UQo09Yyu^p9DWH!(46`6h*Rrc;KiPSUt-oj(4XNDq|9qDK&Lk3*r0QZ{pk1?EKPEBb3{2B0JlOBKBL*86ktw{lS2gy)bXEV+$ZeK!cxVXThX$pc9zkGSZ78y%)-%Sptt&V0A~<Pn%!dZ{nj(2wG-)l6Wwo~}ERA6&W{R(=G-@Lc_Yup{<cl=FXopckuWItni;53+yHErhw2RQ?9RkN-3I6RhMOt6nm=T=LSWJ5004>svzWnvvg42hWNd6vYU0AxHV^YOCQ_<(6Fzz)u-k)%2&`{3FCEl$E!`+<n)1KZS5a#`hhn<Dnv4_yje!`Awfr%Wn;u$=ly*6e;{u+DjiO!`bx^t{GM1tOxq4)sEx=M?)fdFoMW=u^^X6?`?(gwXT!byTYbb?z8hvfr7H9tSq@FwsNH%n&k+HB(aHi5eS>Dha)~GhC{jCTJ*`^JXwS}3^zm_efxk?;v@nDg&Y~J;vSflUiz_8|4El0F!$@c)2t<HKjkY2%ZGZ1J$L|x8!&n9my_-zU-!&~?&$u-ARprmgoHl|<QHlSC9{;etmodHP(m2Q0YzUS<^#56aP-;>7jo`X;XH#}P4X-VyWzK7g{XK61z;hM978!AX0}Jp|0V862~4ZUQVu^zUXBP^ukr@#6?duGV^T;OK2v0aCBQVa<UtV-%a^b|Zg^Ed7Is%qNZ-W)fgA9~r*fJeAa0VAs;~jyPa~zGHhEs{yzMds(}q^S{Cf?}{h9-)vS)s(bkxx%<>>uZVbA4wS>}-Q$ySHPQ86x(7A#eXXx=3)*Yh7ZDoTFiUmh-Y$2(>dtm?J<wZn$*=Kn>vCf2fNJ<+ej(FX5(-Y#dhZPtndz29}7WT&$~IEP?GUs8B+Tz(*|3th!u^?|;+Mr=kMQO_!tgil67+Ywqn0PYl93>u)a>1EJO0Xdm3Mhf&hbjBz4Pv&uLE%XcAxxU7UE*;&jDO{nO!F&6b2pqH1=|LqVSRSLr)wq!ntaR4(mqnmkDo*;?ou;Q$)sYwsvW?d1_511VB?Ed|>nqzwk?XEE&GNOCTWh*EkWpeFfh$6&z^Io*GR#YBge%2n%611PJwujV?-(g3NGBSA;e#d*A!Rof>RYN6wja7&#$Y}+$UPaSc&wd1e^n}$hXMm7@bXF=ij!V#*D(4IGX%ceLs0s>r$&yHI}3Iw)1PNWIkdacg#k~AOT=QE#8r6I{OwMM^9%dbQA{j-Eo-(GUSeNr{!phXbo>_fQIJC>a?$r3Kp)J@z|U#ajQgv!Qiljk+|+6ez^zW1UWxUy|EcxVeG0rVVeA<y7KrM*>xsJU8T^NJoa!`TF=}F%fo9Y*^$w~qA>1x3((whmAN1vmY2fSZgFTdsAW#&AE*>dYro1!waf8La>*kMZ*pdJaTxF!OMWfcsGVb*d%Q>ZTX`uP8FxALIkNeTVnjk7KPK{=`c4u<qfgpl4|KZu*oo_+P|L7986d&^(+;(Cmq(<f?+($o^9xBPOX_(@pMr<*9mWM2_EpGo;A;ul|OpUC0O1Nn=EMze(@j|hJZ<^X{cca*^V=;=qVxm1bi>XGd4?oi>B<@B={PvSPi2@ZY1Jbd8ojJwkonhNd=JRlzO=LC%T(VX2*h@Y@fAKdIJ&acG=bMZa{4DBkD9UGtzX!Mu5-w6xylME+67__WXeK_+Vyp_}I7k)Gj;eTZ;ME*bd^u(4{6qcidfP45y#AG)-E!Ls3CKPes28OY=o_j3NMZOh+;=4I<k>K4t072ME#=4!A@P*%Cv1ddt9PtL4hI0jhzY=7>O`UVOtj}fhH&A?Rmv5#Km;s{mOP%mp-76+C9&hU-`LZXScKXq0X-x|biCEYx&2KIR!?PI=j<fmK~;CBDD0OJx!g=0IMs_u8}lpJ#nI>)hdU4mi|?4g5*z<8d}ZVcl|(2Cr^S;@FMGj59IFC}{XuHddX6>i{RF{B1;7dv<8=??=pZtyFczy84shn-Z5B#+Km!~-ns5j<qAwq9cF|;r$8kv`uj~~6e#>a3L?@Dsg9KWv0{{_M0*>^x?0vwW#)f``#vYtE6>7;2e_8ZjB~J<>jalrTnFO+Bc@wm}F3-M`j8IZhRtu8K=T05X8w;UB+ijP)n}@m4vAWQ0ufIJ2xX$BEMs$401@cjFRT8~BI$$RWffixa{t)RxgQjKsqH-tfRweRRIpQ6DMI;~tS3ZK!4-x1uvNE|9FW_6RO3YQOJQsBCL8G??ph$H?361frtT;9_P<Y>!TB!y+RRaYr5HT2pxC-e#CEBvYN&UF^c>$CCw>$&4YKj#Nf=nX}t<;$cm2~UdkSzMrSp`Wnofsw8+K$5G2oylYIfNZF9i@^itKiGQR#rU*_A0B=D&B&!3WYDj$tnn-Rk&5HLYrnhwQ402=1!}KB(-Ww|EN|-f8qem1=XH;m6+O>Gvf!?pttvfv69+vr+H#kBz<2Zy$Da$*xMMPtg`*bKqY&b8yEbMha1tpU~RwWjsL&Mis7@A!{IVYpap&t0W>N~L=HnbFU93LShAxN<n`F|X<Ab<{#La+@(nc}QKUz4i%^Uk*ez}#ZP>7A$V0kGOf$(HK}lyWtLTWiZiadfi<c|)LewyLL!;%KP@xLQ&xEF=C5L$MxCwAd?R6eo==DtI#N0mxXN~V}oUUGDH=l{MQ0@-=xLiGa97BXMhK6|myz2Huewf9mI%xO@XRv_@Ez{)5b{`!TQFt+w<Y#|khuKM;<p{X<a%(&7g{0682;A1f2|CLY`d>;D2I)heG@@CO0q??1&Act&ALzox_a<@+fJ#&G$liuZk}qk^83WR_wgmA9+6?{|_t$9c(_I>`yy;O>_htXEP!M{q&D2K$>XRJX)Vg5DqgeWc#>oAFfbw#sY1Q^TJRv+0=ceSsw#<2M6sL9YLedCo2<3CIH}l?0yYOP++SR|Tz*s`_OFa~KqmY1m4$vwoIH{Cm^sXBew#7X|=BM&V7sy<98^mf}Fefc5^$U}u<;Y6;bc_hk_I!lQ8j&Enw}SwlQvMr}x?NieNZZA2FK*xp5=|z_5->o$i1_Sq57sisX@l`+L6(uyJuxn!w<ew4(fUPbsMIe+?so-Go{lyhS-WGh2qruIvWurYmg?~St>k2;>5DCyd&wxy1g*CP11PkIB?)=-f%#c^RUs0>NbB-XWp}u<c|56gd-a(`PgOJGAH;E&ILDST9LI#X2O6IK#PMKdP9C7x*=fiyBxI+5QSU*x1zVPATO<)eX_8Oc@0wA9<kdEWqo@1tNLPa7$s@JRq3>ttMaaD6Hv<PUGM?xtSnvE+i*_x;K6NsKTc-i2iOR;8Y6?Ybc5sAK)Shz{jUs0ev@|$t%ZgOqKJkbg^a$WLk3S$Sam$^Mhqopgeh_=OOW+4FcmYw1y~?sL^7bt@OU-uQ#X|R|kRC4W{_A71aHX&n-t0Py(v6=oMdCDgY*}BoF!!V<wU-3`#LOZqlDYlp!HHC=P`m|_C&$YLvjA|h5Qwa-4#<SUF#mv@Je(Q^Fl!g5vG_;eJ?gF5VL?48j32n0J~K%)xN3|X8)Ttz2RD{+qOz?fz2}u2{V*ieHUUMRiBUeZan=_Wkc{Guq^0xCk+WJ*QdI+BycvywUI54EwvBz`|6GFq7GB!1+7B6oBR8VXR_l)9A20ttir>8VLjY#A0tbFF(0k;cdOQ`K#4-#qy_h^CAqm9SRx>k!_F8Smd?Ey^dPi2R$F@TgCvq?0as$z_CNyM(|0I->+R+0u0_!Jmm&=jBo)Ufbr_FCoa<I8~*{b#d@Eql?dy3G(%5u)#3yQ2yy$MSeuMfyS6Tg%REI(Z^Y7W%UX#~3lX^=aQp?-QNdt32VFBuCmTTaAYvzge3N*)OlZe*TEZjU%j%?h)p|IhrXfsZ^YqL}9zp6Q(LwIFx66j2PFxj^I`W8I)75n^bAaOjDWwFC=sRwlKbyJJYSC2(oh0k@o$76L%K(G`wXb9$PO5a_lLx+|1lOHwqI4SG$f86x8z=EXl-PxT8KtA#Fl8Y%Mx(~NBMYAN73{|s0UD$(}m%|>eiZYHY-7^m*me9^IU3Z<_=unSProxnd*L3=qt$S_i5wI8dS097zoVO{4-#V`y;w<BoMvZ7paoGeBNyT}iMO|tkt)<ym6E(d2X5}{6NrPV!)n%v5T(s+i$jMyZa4FHi1h3OI)xc##I+R#D_jWl+2X2B0_%Eps3G23;LOzU||C)jRN*{cV_=^J1!t5F!7+lz#v{I%*{+L-`Z!~rlVTQ&Ez&4UMQAV@~C+m*+D@LohLA01Jzz6K5zYygqWjJ_~cM~<~Gt4>@YWzLI&2&72ewpNId{wNoUEwb85)Cl4bv(kxAL&%Khh%|7Xe%2X8K-ZOE)csk7oPOg0R9prK&fv}d0R^X`Qd>22FnBX=bLPf~ByM3KRWQTF2~K$FVXz)qLce24r`QJRVsRO}XZYd)r_AOAL0SA@Kep7{(zNPotdH;uQO;y55f{CxoT^#|v8{PA#FL;ErGn-kCH+isO7oCmKawb=UGLvQgyx_~-6Z1&Ru`;H>cO^zVDK?h{f7~04HhfhH%CGiCrZj`3#2@A{If1nN+%_%C+cro&wCst)x3;9>-ld;sIa>z9)mF6DhB`Gx?TokMC}AcpclebXP}5w!Vo0<q3Z;@HUSsKpCs0d<ItZ1SWp$%`B0VEVg++;bIAAJc*fs4oJJnJ^9YWAi63BlRoy(Yxs_1Qv@Zprpy$<n(Y6Dt^`t<aKe04*BD-Q+7UOX|yEWwyFjw2{4H+ZhLS<J=yp)kOUx6g;@+nURZK|v2l?qmDbj6jxqIO_3S27A~dnI(DtOH4fyj27Lz)pj~2B-zq1Q5T8gFAfi<ym#rqkybqFVa>214qcnEFMU2yNY7m@#!YhA&Sc)X6!zczp?6|Q+=+Q5i>F|E9xqwwo;ZzAyeKz@oso7DNGPW<2vz8hhP}nN$%9T`Aq`Zy2AoCW;&5M-{@+m>`$^^LjVXqB0^qwI=O5xB0o$FC|fy`ZWk$+#m6~5s`Z~N`WH~Ggk!&{E(iJy8W5AMUo#HQGRh><+J(~5>34OVYh7AMq`iz}IN>cbq|>>vgeg~}jFvIUx)PwmQ$GGjP7X-lBWqrBM(>6Vlu;0h1fK}UnHR|9`%N4E?1%SM$Wg4HW@O<QvRH*=d@~>D9>{V&0NZ^UaEgt+scybL`FIoCoSx3%c@gAk83K(c?I7b<(gFtmG4t8!T^sT7ssW5@OGA5CCFcF2xcl2Fss}!yVliQkQSwMQu+EW8o-w)Spx=QI`*APlEPhH&BDjm$>?I)UmHY^NtaMwUc32R%SYi7DT7M^38k++rZ_!IG%f(GuOmIK+6<Zx>BBRQx2*DXtWW`TtEGTG6M92k#z|^uZXl{drG9F&vExv^<`LhABcBKO~$asn{Cus1lUV^VZzAmwc;z%m@yk2Q$eoU<ts7g{r>a9D)8vI)gv*-E(6(qzo9If5Sd(p)Ze&?y8S?I0V0Rww|1)i(p6eOXV9*E$hfZz&<7c0ny0oxwf<`-@V5*!o^qb5Ns-c5ms;;MB`POWbX>;Uqs1l#;h2IwX-!|H+=D%?<dV}|cHqg!Nl;vbX&MfdtQ_^{ty_FJZE(xSE?)VRVs!-#<Dm_}I=x7Z$u4jIpZuN{l<(z?zG40uq}8F$qBLJZPDbAn>1`3GkvUq=JhGy&Pb+6C1qg#iXcdy%}j0f|DERh&`gG&^zU>cYevDa{qI<9vWL0B8YKG?b2nEz7+f4Z4{JVt%2rQr2)=-QW<Atl2}0;B%30iVJMe69-HlrD43EdgQJ%WeuD~ysctACI8X}@}!N7hVV2INN44HvA_@&(Y~k7?5(NoE8+F`*yA{?@<4o=CG^8GfKqOc=2}poX3sZ{y}KXy@LUO>l%ByK;Y=XFCfP^sq6XMRll3;>{mKVJh1$jD#V44ip5q$)IL{x}7^yt6%SD3B4Q}hTCUuEUt_O2<)WCn1oWoTofOn^{h`=B#5VI-$KO6!n99o(*=sUpu&JsyK2&+zZnhXEB?zBcPpax1M8KL5x0u!v*m#M!OC~s4UJmeMqVEIQ6#xQbFetj>V-U;hvyYtqJ9aF8aLjuu0W_NeceD7>|2KjE+iZAu{zchFyKE@9gyb0S3<EangKp0XKT$(y!m5E>1)M`qpzMhkTmCrhBFlg8;#z9$8-%dNV3hG3GlAX}}s9ROwqjhP07`?R8!V1PcG{(n8CvdLu<ERqQshu+l-b!x#t<WIsJKK28tgaG9R8an1)MV1(<U45ntg{i$c?OOZKuLXGNz}#cr0wIwgAS#>=;(qfAn>BSDI`PCm1%QQV4d3$KOrd8zVu5}L1nz=$fLhuR|@w}*L@&D1B-w92GU775Cg*4q3-M>*L_`qCm7|50`D&m&0_rje?W1-;=-I!jF-}&jl@UC194qB^C~x>Tdt0ODCpJftg_G9r;B4;F8V`}^bU#6IN1(~SE26WLk%Kqy8fFxP3h6SspR|Y{b?f0oS3a&@>%Ty;2;i!1&JmFOXg&Z8I%p$VpZ#xbMNs=#>&kmk74LS)a}gj@8f5OKE!HGLo{gZyFk2s=ZLS*K4bkrk3)3oGZ8qdBesOn{bZAIk#YSN>^QluF0lW1`f~kC&4Y*lR6RIUnX6#3Xpx57(L%MxE{e!}M{2!ADP)BiX}dKPJW^hS=E|f>C@{jNzS#*b+YGEyJQ?HCFs!UP38SP~ZGC$LHz->a#@X5>f;E8g+<bRMM%N7o3@YoJ3=gOnIJv^eBy+MahJ)IOr#VHX-{e=D9fJX`j_v^SjR`6WJv(>x#5=nW`9Iiu;QQ8*ZfLaR@AL<ea37@dVcJ~B?6T~4Kui6to^7UAw5M0PughN{UzxpgB8q#@v6E|!TltTQ5+ryq=mFGySO!9x61{DN`dKr0ZBQDcS$_uNSa(?9WpfqIZQH>Y&{ZLV0m$_ccYQ2XW#-|2{z<3w07S;*<s}#SmtG|CuO`N?WhVE2H%SENmbWNg7#X?MbWFXOrThTuY2?MKRU(7@knf@*M^hh^hi&ren}?<;v{G{s+da}mA)Oq!navkT2qe!Z{EuPV$~K;zAAoftd()f%EUBty<QrTyKOoXRNRlLiZ$6wnj6^~0F4!0>kl&Iag~baW!U=tIbj`hHwU*t*nG(s#ysxG$>xT(L>~DY#mL^sD9*_M>{%dxo8N4Z!!+Qjto@{xM3830c!Q2iT)bTm4GrR2$J&5(S?p1!eLI3IEAgF8DyPL?J-_Gx<tOJoHp-$BYb;|LNpwTnv!~<P4cillBqL+lo=GDB+K9rLMS~@%8v31Tird))#IZch!g-gs2@CKrz3dtkt*^M3u99n4hYfuzNVdF+m*!2;7-h)mw|D0%#bWJ>UNow+TcPcv-R6gEz=%$1+iQD1~k#7|&LK>at;MzEqVUVX?pFHzdu#kFykYRQdZ8(Jo@<<RMMmSsFpP+x&ugn-QF4yfC>s`a83GZ?<{;WxE8HXt`x6oOXa%Z|HGi$DFpI>$=G-eMCd_dHpO{41c>k3h5G68XUo-+4z`Vn2YaB4k)2$OYy@(h&o5vNxDzOi6iZ<%=^l9djtSdrn(_|k4%Ux!|)3h4~j?U&=$oHFv)egw-zI7=^Bi3;QoLA0{eL6@DZZ4MO&fgvCDhH>m227B@G;;oKym&t((!GVl5FqSyglta>q-sRPYeAcYIf*R$ub<756=^Lsx{hME^bsgetgQHGqG*pIPO{&^IzPH-Tn>R`pcxgUPmm}|jBYEcp&IRd4tZwTkG3(o8=w{yU(T82D<S(VSNGrwPUN?23*bGnk?H^m1s;b(n`}Vbjrr8X#)HvXKFwTFVR;jLdnTs~hpKs=K1Dz=KTCk~1T12K9i4gDrHK0+pht7pw|2CrSesF4)sLe@T)5AzUVj6+7wl~zyjPlAzEGQ(DQM6pRA#HQQV%|%VIv~Y@7C;%pWCt(51bBqn&1i{dX=!_k+gu;kN^wdCYb^?O$#C|&i~+j8#u@GYth`q!fVM4SR9I;MburZRVEFJCsu?t0s)kHwj^hdGi;hZ$4Z8`5;&zAW<S6J#)e#<kuD)MF7tF7#hgjSjqR#n9Xz#AW=w`aQZjhmeqR^R_gA4mwF6H>UkJIKvA7*pGB_amc4k=cE#W@tD&Cg)e2W(6zEhePegdYgMW1bF)zl9Fbz&#(*7dk7C!daf3t_&TmBom&|Y6iAEq9Zh(`c(U=A;(JqNFy3X8Yr?CrM3HzmXQN&4J5@W8}=ELVg9MFrI+j2#UxNPv>Q38G@3Ng0tQDjw1v1Na|M%XNoyi#@$tfwCSJ-MO=b<8db4u?R_e!uJW69C0g=T;w27<et}==}U2=hk1^%i~J~nb;R&kq|^k*RHnfq+IDsm!!7m${eI5A^Y-PW|;sHP<c*I|3ao=FCDSd^UluPNNyf-Nv>_U05q>NeQ~01;R?6Sg5<qkOh%juINB_D%QYXKYH3gwRwntk5SzK*JQDpdhh1QTkH@bD>6YypnNkKIZ=9a&~<a^=et$31&rkEYrnj2CNkWn52|#(o(^9Q#wc1Q6PiJRs$Q$jy<|Teatmc@`Bvhd?h$L5eKo*E%eNrjXmJ|XBg<8x&<B@%b#N44{jtd0wOSIcob!8*8S7zF0-%gq1$cEh=^-gF$;U``Ehf|Qo3_?-3eN_JWlOxun%XsAcq(g1x_uv#r{+SvdYFJj)S=;OU}RAT;4Obx^_*tXga0e&Z43pBLhXbmz|6+BFZ%WAw)_aQQ+vo`5@g4f$rBY2P^7_+%4=8`N68pY=YE;LjDd(`|js<P#j)wRo&w4u#p`F3-i+<+^)t+cvb2z#abYof4d1^!LbCLIEz)+e|d{QM~2v%$67`!oN8zW$)E~i&ng`<h!_p-l96+HIN3*MJJ}FlJ55%C&T6~>zd#k)UJ3C*Oxbs?jX*9B+0ZuX*`Z3Nk!n#L%gVjD1$4jaI4L=#02<h1a8KZ85au>aa6~9z(N(U*VP9D2s$#v{=_8q&U@65!HDQes-?nHU_*vVdni6MmYv_(8{Q=WZG0S4tCEufPbBw1;B2Ts+!U9I*cS+dGI-*akP1*UPfVuur768k;WwQ}Sr+O!%H(DO9b*pkh$xcl6uhKe*-{?HW^SUbl>cXuII5y7?Y|{=bYJkxHSb(*`dA^%wI8?4?V8<UKGeMR|lu!oasmw@jL{Rwtrw%<Aod`nSrx$7k&#a&L_vov39ogwS`2n4a7#Aq&eM+qNs$MXRENzJ?IPn^->5RQcd8UqV16&w8Zh{Sco48bF`Qi)Z4Hd)Nwy9pmP>WQc(Pp40p`Rmvp4A?-q?`;1hg?h=iCe0ESt{x?h|qHwaOoA4Uu#R=!&~B@WC!hgbHLtSpU|c(cbuqQ{Ki0w-1;j9<=hZ3lIw8@@#5XMV#=m;A}^y1tH-J5&Q}@uu&1^KiH{T#n!$<;Er~(GDhK!#&SQL!Ey#NNC^eV$FXFx%gB6ydmIc5m<1b2k&BAD0<d3aBnDJ>PnDT|MN_XQWFx^|A8zYh4_na+o-jM1+g2iP{#Qtdu-j(z1PHO7UF**xrFc*l`&2D9pv%0hcjFaX*4XO(l1xR_-1F;c^R21DljR$B6jAf<zrQTSpl7Ru|>l#?r?K#_v>1P=AI(!rljS~=%j0uz89vzm60FP)f84G`g533mFm;=2$Op+@Qe8Lj26tZG#VmRF+{mL+B)&_p3nO>%JaY_Fr^MPat>yE72LiwWHt`mWPyt9+Pjghc|;0&xPlHM~^zsR#ugFP?*Q+ZjorOv337VLCZmA_$!CQ`sQ<JTUW`}qN>9K^o{$t>eeWmZ6$AX`<Z#B)_bsxD4m;78uZoXXtYNo(MvrrJ?95Y`m^4nUtuv;}H1`?LoLF{a*e7bHw<;yST7{%f3ZWgKXz*H-JAc2aRzY_uM9R^}*YRU=S~CSE8V$`#<<^>^^h9PqK&Tx9X0{=fg=!MZY+5-NKMgBU@Z4FC+6Fafyg(u$RNM=QA7*c4X)=Ax=9TyW)hSE2YzWMf{*f45Mp<c)@wU#rw;Fr=WtL;ZM^0xXG^nj*K{QA!`$em{sVhYH$LAUf}b+pWQ0KJ0OKo5e>c!O!)KXD)t3J*1?uJa5nEfFdTKMUGW=W2S!W*&<lr5gh!>5D{VD&+N20%1|35q5CvvUj@>7(Ro3KFIe&MTtP`0fxkR5Uk2Uld<R@4|1g!Ivm6P~HD#n=a>5alS%+45Ui)(cwl8OU?TzJ@ihBR+3UJoT?qSFZfyl4t?4;{bT?&PwE$q18i};M$Vg=6?btrDwhP7jr@Ika14{}@Bpk14f(+PFqtfScz=7>NEp6Y6Ru*Nxf235Wyc^k^M%<mvz4>?>4w5144P6V8ch<#QEe8+@)yTFFESELHVyM-|{R!_itQ)<Q*<`MV65Tjpf=PbB^0@K`16WkY^v*WxGK^u_&F6J(Ps7k#Azp9{02^4Is%xi%mRWLQE9Q>Y7yW^^>q21wv73*l;1bGIBw|UEXWXHNrfDF|oU8fcr3l@%w-(<kLXJN0Q*cHYilEKa)xucV0=OO<S)dEgALVr%kxIv1Y)1I=(?i{~1swWka$$p)fumSQ9%vhFzYN52-$b76APo)HH_)iKdm<PCRUgUB7`9ezY+J5?x=}#ZGmmq#KFsT?Q+WBYG4`Gu+`&IJx+mI9utqGM!U}Joy!cO9Y%mG{oPq;DwYMTu|AMD7w6PxYZV1kh(_|yEDn81ql_653hip6V{0rzk7P?~-0+Gg#uJ%F{=4Ha*2Ndgc^`)Dy+BW!n7ey85Pi_+Sx_yT!6yoLWws4AL~ek**#%48RzuZOD=4S<~G-yFhqfz$t#f;6XAZp?Ddh(~cVfH_ep=b{6Yo7yu!B<EDWbkSEL87`2v+2aY2^(-yQ^n&KHMZYNe9luuAncG0|c&+4Hch^T3-;fObfVWVOj&)H{jQCne{VpWY%HAJwzb>fjrHWZo4B$zHXVDqJ80Y|q5lk&zFyF-v{&mrZ<^Lw;N><YF=Ygo0i0UWhs7087l7W++0NS1BBeAquRFI6cD=^T-!C2+#-vD76_uw^~X34)M$_E_5Ahli4^XeqcOIRQls^TQuFZ3s$wy1e4ydf^yRG9iwNQ*hwAZrp!`EKpcq8{ebo351FE*6d5{j1+7q?g?<5|u^!Wcj<_vk&)G3Q?bxaq}bz*GHC!yH=Eo{H2o=5<D%ID9Cz~b6&XfkWA;>pytO7erIIV!Fd(3JPCSTnjD){)pb@5e|*IFmXAnIMr4_Kd7$0yV*%mZ=Hp~OeNi%nC=Qf?k3G7#DHmVUK4z)pAQPbZu?IcK0&t<)LIE&1O$Y$_M#awnP8@(>00RdwPh)v1fU3_`_y#=vdyG$zrJacKOElF#+vbPUGS%a?1MlOf{?!4Bb<d;$fAc>si}h(7{i&~2nR-yYauWm6Z7hH;?q_q^PCn$mO!o)Anz09E_R_QSo`y^T6ex4GN;D{BwaA`Qim-rUnb20ReH!!$C|T;BZ{mXKC}#&0O7sxy*>X$p2L14E9N-biwNzJ11~H_^=vi2_!+F|N8jB2(vq){n2E-Q1qCOkQ6*A@)7Yb;Kh|$;0T`97(!-m?*BbMrC=oK@6KfDah)s^QPQF7Et`+UP@UVG;sZ1G;YOfzll5K2&@1HXKaqF6+86P)p>^N+w4W8zFetbOG!Nb$Vh<nzTr5860IJ;W7cJ1UwmAnHYAmA+&EN;!ZM8k3u@g0$a=LT6cd^3HXO*CF$3D?55^wJX*z?cGXs+Ejr0F8pf_lGr?@$*!a(35Y5ANCl;B^e3)BW($yDNQRXQLO@j}kNQ8V_Lu{Q10Z64fPG-iY)%XHRnKO-LVzETB_30>JEw0b8<}3*{Ic5T!rAvid2W?n2ok`J?)m;%+RBHb!zRJ(5=RIY=e+1J4AP?Vl7l>50czQNB|i{rY&rly5dh!{z0AhPx?tf%mGPH>0ssIM@{G>TNVB#^>y3#ogZRDFlsxAkQ%WhNlmxrNsCTph0DvmE0UrWA0!jjVo%`SH>JzJk;kh>Rtl9sp4Us<^eKS8yK0r39@l0G7$H8gRYTdr7%>1{{?mkn0b9ZDk8ae51Qe}ZUl_x?352!Ou^W47gy4}0C=1sYgkTf3-=u_oxa5deYi3}B4dzS3ao1N*L!X62Uc|8&p6(%P6l%;1k<|($%XYAbI*br@3$L)a%Q>|9s{Lb!;zuum!Q|s%8uD5Pzb*hU@F2BW_d;Q(A`<plBK5hIL(!WX|&qZ}{Dl9yiw5;Zb$E~$jw%yIg*-}SDo_JA7e54NNlgaRCE*C`v$GWTw&&Og}NsT7+nP!dUHBIMU&1c5Hw+!r|Pz7(5wxoasR>z89$|fdi;)H#yFsvN5BI@@hW1=cHQ}4(2PjyH9%x(SbKlwYiw#@W@cD&BKMHwMBQD-!gdoY)U)Entk0##@(4@KL{ef877_wM`S=C9b<t$Ez;TkFi@|F)IY8g|ZZx~kcIKD8?I=~mKbJ~?%^#YW@NK%mIzbW82Vo!Q@vyY7pv?PqIy<Y(<h{C>?mUjI#PoUHqbvC#S58Eg7Jg%JxI$_Lg*>gzA0n-&x?;kl}d3IpO`E)PW_qPP(!Ue)AmoS!%8;%8&`cRcU5pLngQzpH**^`4eHcj`V=pH!z;%<)8VFl@>O+n$mgt~6$2&!H5#eFpY7p@_Ls>=}bJ7#q;Vg|wVTsRD5_4O9dQk3@BWtcw=kOO+*YajFfdvy0~yR_3xm6r7Id0#y~S?HBVKg?$6aB4a_YI1^Qbhk0+)7V4@wW~Y=gG$2jKBLTsK$#tHXVKX-H6mjvd_^rKxY4`~x3Twim)1Xn-9D5}U&y~T1OrrZuie0kXh7`M&NFjv)NCU+zlu{!mx)f3>)5MBWOes;O`phPK;wNjmhYUd@ft`r|xQ+EqHkdgT9|@Cpxjwwk{MMLR+c~drSQrVNoQMoSVJj3I_+MQ28=gKus6ASHLb8VJ$d2upfY;ez9yC<&`nIN=|HsU!GPk2cG(r22u_aF?gPA$p)@H@;UdH9$eiD?MRH`zn3G1q`NX=+44TH^(JH0pi5g&vp99Vmu{jK4)7544*vRjoCb;AOul6e2BX?D8wdfsjO9jB;*pry<DN;S>m>Ehe=*Y`MYU44)FU1cLg>O@GIPKA+CO|;8qHf+4^-o7L`Y=CoB8Lrv}Gg~uN+21O*|3rUnA|DhsGEKqRRG0PM+OMCz-&`SN(i%izMOYZbpkgp}v+*^tbJ;7+b@iUxoR#f%>u+zEAL(Opc_yk3dtGd|jT7~nH){Uji2)l@P7z!%T{cU4P{+Estcv^FX4CH8PSwpGIY9({F06>l1EQ!dUW56~cJi@z^YQ(3{`~p7fCUmob#baHQy=4}&0Eu(HO*Y@tMFlA<en5na3mt&YBukPoxH!O&h&ekwO<#%HI-$TCOn{zMFvHcNvzu8wC$hzZF>Wk1dVGW!2yE+s-uB}6a)hWhAc!wf+a-6uo7~ah%igXhl$1X>2UZk5m`1!HY_M<R6FIi=DYpgnBCv1t7<H@b8mGk>Cge`*$QgjEj!%YSI^aK+lV3E^cIzcu~<qjK7H@CsdK{C9G_RNI}u=LZ92{LM2^Q#Y~{>Dc#g?QQW^|{ilp}jmy~RYH(S~I-g#};FIl><PDd_;7Sp}he%rr$;%3Q#1rqZ9L)87=2{&<9Hxw3|=l^}(^k&Oi^LwSu#$uW2%wNT<Q`z>iZoO2g<ME4WnOpAvUuK!xdYaP2L={poPb;0@7+0s<PsJ3(!p64B(~5uFG*md~c#y<WQc@C9QZkiHC9lbt%@A$yE3C3UcVo@Um+jB=!biu0LJH{9fe^AlplQN}bX-7WK(z@qT%$FfPvbf?_HdW=R9jz>p&`3pq}a71#n|y9g%qP00uCD5(Lv#XWWT$Bjt*{(pWZkfPeo&7#(vWA83!3j>S*R^CcnC@&Odu^IW>fwM8^U%k*JMWWlL4d?PTl>A#ur?sHh}XnSX~wDz>n5HB=msC&HrOPUqD<`N%YkRq0(W{#t9(WqxGxlri6(io@BE?|H);T=s4EY$_H=G@B$*aal~HUN&XX$H>Q5ZZ(7s$J60_GHZLY|A0QAYsLH>*~rbycd6s4xSd~X=aR*&RAEukVDW&$)BZum{aCi<=g8=3@=FV0Gc+Cyh#%A1F>Zh6rUY#sz+3HRU!w3tR2Ufjdw73hKm*IHFp8{u^F7sn*W2%#@AP|{v*l*0V&~?s>SH>lvnJ>3em^TtiMy?}6H^mUf3LT-U;j@>PT%F$+o;#_IorKv>;3m`qoXE%zdqufZ{jAdH&6MT-86sly!XUxci(rLe0rMQ%bVU3Kli=yJ|A;PN`X)f7?e2NI|B~~#(pVD*GmZmpRy8*$AulcOkoHy0Rwuy7EcRmg`ufD7sf(I=#xGF8dOzGSgTiM@!-SZD#FII6s5U15}?22XsU^a(7+BU&piOeasWeVz;LyYBu+n4#g+NYz>xSzppS*2$<P4$NVy;lXQDOIrP&}#oQlGONtHBRQ7s7q(n0YuXU2_@j02QWBnm;Pi0JA&C-ORC+dkf==h^UX7r7I^HRXoN?F@<d4YgDA!m6m5{@;|L-4B^DGaH+ERqnQ3s1=G?SPH~w^uQiQ9+wA*(ddN3aw34`LQxDv(}x9!4+{(|Fp3f}5yS_H<$`!=b)cvbOQGO!VU%c68BtWq)ZkP`AC#&vOO6~UP$`y+!-IM}>;qpOa^uqB@Nn|L6NCT-TqecfBa`DoB|<O@UMLUN!K4*Ulna-9K)C?$p%jS7!@`(H$Y|tYGy;(_@{lsRz)mhGme7SM^nfy&LYI^fV+cngEJcJBFoH<gV3rhz5C9UU3xqnrqM|aQMjlLn6e`6d^e}=*c}N+JCJs@B5yV}i04W#7VKO4(s3;SJ=nw{gVz~y_<zQmKhDZX;fyCkxi4YrZfQVLBBzPc#3N9xIP?v>j(7CRTbZw?ys(~oQM1*3fsL;4N5<DmmOhzC)0ze7iBVhtc02Yl-k8h}?k<O>BGXVes<FWuGB#lU8LWv|uA+_=WBm|7o2#`ev*^ojR$BZ%xhztx207eJ^00Kh=kE~gY;Od5^1dv&3W_k*P7?v2S$YZa%O;o|RVAxKIqA=sdFQ1i9MYyfNh%*}%4~%qk)ns3X;N5H%F3R*?p+p1UjKxk5-Pi!j%K?3^hr-RdGbL-fj&_!@WhJYslo={_U2?(f(A#CIbKih|%TrVanVFl=WwBPasRM*x5;Ux#(1|e>8uwhsYFbr6LDXOIuw!mPAK?^P?UJsJqiyDJ2Yhh8Le7D}xSQ}`0l0ETrV17RF<~Y5E8dbb@+3E#AUvw@@!5i9nX%H_Pe~x#6gHb6jN#hU8Ru<KH6?&d-YFw=7vpdx!9$Wwul#QKwC$iOX+s83O#_Qua<>5N5~#bxjY0EJ$*+S#pQdH_Zo0ChPWmqt;owkj%y@+x&8TH*SL-b*6E7K8%j%9$Ks*ix#(=wFg97fhlfl<A1)6JSdDDVvJXsgE^8&1d$`c81`!NbPkMqZvV~dS1E5?NzaVUS4c!3Mh-hGIvw4Czn?}@c7h$;D?MK)xB%B2}27O1drID8;9n?>SNlx{g125iCgw*r%I5Sdl!kVo@UZMEY7GXnOms!?@0*xqx4|KS=4oB+7MHwh<r81r94g@=X39&wE0+I3sDxO}ZcWPJ2U+lKLY{Kge#Bar;E-4Aoy@T4EKM}aD7wx!-57|s_HqI3&6NGlf4R9@L|EQ56Vy`U|5+Pwpb(o`{<3C4U0gw}b4-15!Keda${kMG@u_ryrW`8bwHgF}^EG(A2Y^AxAM-SQGStc3J(FbvXJQ$8M(hg>T1EyT{fGC-i+=`j*d8RvQ$ebqd!Q>ZyRknR=v8NehO!&o}3+oUJKzE--e@s~|1noL>L{&SWRa)pMt%qH0<8nq3ru~fzy%jQx@n@b$hnw!?DsGZ7dhs_)458kUN`zVT;V&x?hh(2s<f4>2jV`zWC0Kf3>B4tDz<LUoIL6~d09wjd(NSiPHhttFbg_;PLK{^)rF=4TUizRK(Stp3?#EVAfq__Aqilvuz{3O%k)AZlDU^@Q#y-*UOEwlI=>p*MY57DUX#I`Sh6unFJU;(qXDh%<?Eu3e)d&cIglZ<q^rBpj;eTSKkxj2SK<Mh7Xr&H;i7(cL+KnadN1vLke6#x%r$=h>zQi~*=MQV@*yy63RHFoIbA3EA4+XBfA`@uSm8}4L>vL$|tNPejUte{%(w7Pv(Tdu3p#uiC2@)!FIhyjrAuaCI<FN#vTN}#!!K5T+pXADY<8kjK^L+)?nRR*WCH;E?YV*$U3_k@Gk9Co{Q_K5x*M*pjL+c(jl=?;&Yi_DjGup_rPOE(}>Si(>P4|0%-AfsH=&u#ZKw*LvpsLCm}k{&MNdv`z7M1RB0-QV$Cy2n7qP{f(7{|&0v#_i>Y?SmVGg+9~9?y9KHrZ~`8XP;;Z^LB4lWze@E`szCBpr2uigs3I<b&1D^UEM?z*KOTWdUS=UY!oY$5uprJVNsUY_HoPBfLR0lweWjA3{6RRo*5a4#2pb4?6PWR7GrLqJ9T~U4x{+$LJJCzPVCLqd>J@PjYyBH<Z;n?4d%$uI-t#=r)ZsDK{;|qe87|tC5Tm?)og@`<tz^@(f}SZaTn5`Td_psp=W#Z>mcs6>$GzWNP}u00TDMkoCy-ys?`JN{IanKO^x+*+pb(NYH-H|g~=rdxZyK5{!P73JZP-mfUbLSI$hl1sd<OB1-Z0a76J^u;bN0(`(fQZB_xtvES-s#m~IYm1npOAbX4jqBRAd>g@69b6;PdaJ}7)0NgCeoeDEY$=J4`rk#R@X{5Of5ZF&t0JNQ5~Pr2ewYV-^HKQ%C?d|ivV$Xrk@QbFap+rH;az%GVI!G`(PE_=z|#CMMpy@_kevNB8{{5|-uI+6*#2pfbD$Z9M#lBGI<yzlNVylZq;T~io>rfPB#!ssqzL(1BBOiPpXE^GIaENn!q17yMaZ=2i*Rs~7oVImWdTxRD~9ix(G&P2ld1S3u5U-}q!6BSI0@JM{uZr_0WO<rBN18T4JpiSp@z}j#Cke@jPmx|XXQWNHnGiwYgnYEi$DsEu&jZ2@VA9x*qlysCcP(0NQelXP(oK@eM-dialtLA6(-(p7^g-{LBBe}XO!VElaCjC1UM6a7oX(kdedZMm7xgmL_b9;%?dzL0Dp}0Lp0DuH2u9}o*mdEyA_<UeHOA#rkK!G4QxF6!5CM>R^y-ujlR8OR{r~!slBV%X~h&acz1ry<Q?nHS>S>l$twi7O_Ei*<|K}Sp`=Y^VruI&p_stlPdw|KA{+8QtFMRv6q<=g}2F!{fJx-wN5Gx@y9qLX@lcS4I5DZ`4o+e@f;43!y-X$uspE~41VXCd$%5n0cm<m{HWCIdQrp?;be)w6@uqaj@^lQ0ZfcyB#x`Mqj6F!%&TuC_TFK=l6JFZWSt7{{+K@ZzJ|SYf!@M}}Y&32jN$B$~QX!VcMNr8H}r{$>UXq*Ke8fxtujibTKRgVl0Zc6&625<sTJT=^O*lZ&8bQ6*~uMw75Qk;tiGn+>>-!nTGlIwH^D0z1t!vh4L}XX!|X5!(I@v|QdUT0txYXx*a`zw``^{Av)%kvVj|z!-=yb%45x$kWj-qF>l895^AV&8pNq?aWq5S7Yb4jc3)%I-_FTc#HK`sRPvB4WXkZcR)CD>_H%Bq!YwaV*z(e<ER_s{@qi;z$-scZ*mwBo#08DdL=4&6Cz-f-1v>`qIMTn6dm>Ne?y5{xwyPs=MYm^D{JF2^)3L0Mo|UN8Q`gBRan5L2wkjG@B7aZ4USsP)O|%PYSWB)F)Ijeqge$8MNw}s<5!3q-b9rZnwcUa$>pkWNk+|T#WXy8B(IP27(&v+wN?svVzrA`do%n1S6SC}a}uz>SYMc&tNknN=}`~Pl#M~vm|@2B0B?~3V*()X=Y?;-ud-cnrp;<&TYMbVd4P0BpD)eY$Zy<(j7sf-E>lyIRXd^}w8$HLED`Z(UDMR08vr^dg?Aqx{tj1bD(0uYmr+8A)aU7`*fR>nl5-Hnl#l{(;MT>{x~RiY&M+IOJD`W9(pFMe&#|Qg?VR9Eg$4lxWNL9Ft3WtiFNFwMkH-A~dM;EwMNP$Fgb69;7KVD3=$WbdYkQnhIN&Z^rLvhzl4oy2(AF9=Ds!StQYB0^k4^EmUQ{a4E=m(&K4)Ef^Et|fE|}lz=yPHt00^pE-rz*O5pqy4^xD+WOK0Lh4U$Ak<C9`~W!P0F>lJRY!P2P!rQl!d8Cn+8EA;!SY)N~hsD>=Zkte|(I7%~|JeSb;Mj)&<iJLKh7gTgbSD(o#^0G<j!?c4C)Boh)@7g>8C{a7w&H_A*1=##RpI-#q@T0H9mm)#flY1>Af(iy@lveQ1aK*F?0#b3V!hUke?}l6Edy7fMvpe%^HxdpnlW(fHzgb2`G490~o0ZCupjqWCc`UZTFQ%9IY{b=|r7B;M?XZG;__q?IRhteavYoi1uB$k|C{QybfcP!c+^>5-MpI*yOO{-X2m9=pjG2FQU4X;@f05lEbC=5JQ^^(y|K@ZcF5w^Qfqs6_e_*tRxx#N8ss&iiTXI2qvJo<&m3L1DAZdaE_j-i^XI-~6TRlOB;)+{zUKQNCaW4tk4SzVJK%EJG96)LW>d2$;4;s!Z+a+^<M|+xdwI^yc6$v2TLFl9>YKkf!*&+pUToM8Hn^BZ!4ut`fNq=m;-|->s@$$%)(7?sWQOI%ad3YIm;noVAHWNT;VoUt!!)~3HVd4C;7b3|dS!}$?{!#Q{=Om-R3#-#PCRPfU&cz^zY2zhP`t73owy6fSYu!i+WPfKHmrYCd0!CchShpI5;h?RcL<IW`Ox(%J{B%C*{Pu0ph-+HNLN{yCG-81^xUbO*f5!<N7XfEe&_Nw?NVEH8bZ-Ovwp0`XP-IFVm#V2n50o_O$TxuU2pE!PThMg%>jE(1dAK@tfC#7l?ac^Q`c|NpdB1uR<wcNd=J4n-8K&#ZAUA#j&a4r<OhE4650p93!n0)p7i(o=ZVx|v9uV@bsYl(5-M`svV>2j6>^jk1$2M7p{grzE;(n$asB^zD6`3p&HXFZ8(}E?wP2rs+NGfPpGNfE9YsaQv#ZoLyKjVIreI@<kmOXub73FRR`j-RpmnZs!zRchnhy<pN#o>-*7u@~l1m;8rG*QBp+bjSZVlt&F&1$4OgfF-d`PESW2dGh>)`CQ-RX=~cDQ;e3i8?vkyq21yCmE}$M9fMnSyNCv8+C;6=yK#6hnANqPKlL9&{BhLGM01?PTML$CuaNeXSM-ICNEaGF?}UXhmqG7TUVWjRs8!exLAf*-MX8!C@N)v9acKylIY?9=HIeF^fuMnkhKXn1%gstBRAIFs<zXV05+N!C;0Qza#{rfWuo3>@CNrIf#&7k*t)-%%V^Q^LxNANi90F#-!+)55xG3gn;=baN2wSQ^0TcQ3}Y?K(wiWv#Qz#LZ79Ar4R8Fd@|I_>bVo1!cfm?()`^Y-wT5#l8PV|F)Z$uad$!gAAUf(|=MU@Bm<@^CKDPB_U=F7=6C%O&l8lflR|by!pD}31BuGU%ej=}vQIc%H%~aALDLeTtO5cdwiu@H&<U1uqj~En~BhcmTaobqGUw0;t#6$dUHbFl|AYj~w_w}%cz(~13SF>&l;&mzTSHLlsf}B`@n<gS&Mu9L13w^mvJkhw|B%o0mQ2vaEMltReh<L`Aey(<p#wg30KIGHANkdLI4Rs)vCwt>WVaf4sxGcE$<_5*l>>O<X2LL9mnm5)6e{k5<fNq_cK8DsZG#5_!ygJ$dl+ATt8cy1xFO?!{vxY6BccdP-takWV0>xoe&!9y3cy2S18z_=d3~1a)l(Z0^_4C#o`k5845a1A)%Fx1DoDntTOOVvwH@Ed?NHX&chmgX%AV0K(s3`G#JlGEhWXC0EbvRhcf7eUKaw*a0Vy}OOx3|m!zSZM$F+rpw^l9K6Id<B65GRI8imM!veW$&S)T91h{5D>_pOdblIx=&^m%dn1KhzpKpgKuj@9x+ks!9THZj=0m1JY-w5r5&hDhtNW%M%59ID1$Ai~a3R?yNDWAz;x*J)q|+H>BG9b=&2)^M+e5kAC3~Qlh_#-SapTW8lI245T)woFv(3|GLwi(Z96(ydOmx=ijA$30-jtl8?mjzWQoIGNN)Fi(@B8A#*V7gmRbbJ2DVS8J<iHDw4oPFFoR=G(0K6OTCC_Q%><@1sKsL(zSp-+4zC9eL#VQvg5@<_RGNYu{C=fMIQAxoBa#JUzS(JAV4pDTg?9E>XbN7Tz+i`w$u(c3UbJB@Y`#RS1z&cMz|3p3PXAzY-ywuFOvz234!qTTg=|U+E=smurDTX6|6;8dZI;s{G<)?%!h{JGRRhMA=<Cld@S&mJ4cRSsQ=@KaBMZ;SYj=<MN4oTYrHd}G;7e9Fc5EBnA^0UJ;c<09o!2y)s^0m=9d}*lLJ_A&^w-O1d_pVWrA`nStatjyXEGwFn$;ogFA*2w~JsW84_C%g2>wt$&b>2PE`&8kn&H$|L|tzMTgy(b@ua;K8f%3E^P#l?XEu{jAHhZ9Hzx}0pFbOqr)m!eRoD-URNZX(co@eI_nQ4+Hxo_91C?J7XBO?77S^;9$2W%$gkyR_)Q7<@a;9kFT&)zwkK!jDiC~4CWy~4Lm1JA!O#EG6A;qbl7)j&oe3T##@p%DRykALf<&gu*5WN?{MJXKUAztbmRjJR8*u-g8iyvI`5}dNVT~9hCPgsC02r^+9Kz-`+hUCtsJ*`L1$Glx0z?-DL`46+k)**KgaKkKIPA!^N@=cEmHX`{1FjZ$NoDivY+2|7HHwAnu=`}l{F$>X#=>Azs<RwHp-wR<q@lY=NaaM<zQef|@(IlihSCa4clr4dBUVpKRqbOkm7@P@Dm=9T?#ZL$zL^DQNBb|YCkJluw8C4PyDk&zJVhHAw@vtf$$(y(c9{u7nHP9Cy^+J~&br#)bQc*@qp6m;J6QL6OyC%%IL$C+ZL3i^Yh9{NZ~B85E9zx}H+O`fFG1*;D4nI^B$1%}6m`Q>Y~FXl|680KZPCL3_t+rTH^q{z?Cw04I#>mFM0D7b1I**cUU7JE&6@b8SmZ(s?Bw}VBk28b|2Sx^e;`qbZv}{L#E_nagDo}eq7s>uF_-BFFr+y}bdQ7K$`J~!Y%zm}b6|`~-nf9aU=)BOtf~Xm{FG8wANhiEcT%b-Qoj9f6YiSSUIm=#epBLX9$^2{huCO6K(%10Z}n4DZlYv6rJ($Q<jD*1Fq*NA<e^-`8s|xA6VnR;AvY>7g)A5)@DO=1$TLVh#ecyT2u=8TFl%&wuB)b)kj|INXW6un!E;8~?*|l`KegXS@GniOOdjdQ(8f(Gs=tF^O(|OLz^Jyb&1-^!manfB#Hcj~-Eile)QuJTliEG3EwT$#oCYy*Je{B=$n7#fqqsSz87|AYIMg=(&EbDq0p<q%HR&dc`|4FcUS0Z(D@+An8~=dcED!4vgNt~4{OG3L#@HGv>^<aSJaGi)6YkH75^Y%2#OX;>N<%r4fAmypRiU%Lkug$FmsK{vU^HJey~_uLY}?yjbR{~HxYcGiY`vIs5+c%xl~$`x&qkOP%@43hE=VEMsOP|;xT@CEA1QfkdX*8h>s4<sj3yb%dK@zDYK`V`$n3}v&BZbXCbV8Gadl-Y%Ic1I)X5blA%Vm;FVYMeaxq$t&#H8L%&EqaH71gHrY+5mXO&z`OfI&Ttbv~oX7i;_IlGey=g|EoTaV)Y<VJNU!+ck%#e%1eTOc}8PX9uL`>vdFZSBWt3|M9`-cG~bBxS4^8_<C3sK=BoWeZ%xX8oHv`@7>t$*$m5Zd~toKYPz7(-x!e=IokSR1@65>xU%@f8V2jia}2z!qCa_Y?7}pU;lWE3vz)7ZDb&`fo<o^x1s*Do8e;fqWKpTH-Rc96J!l1z(^z}-p`$O%<}q4hm5}XVTmO-XQ2)5umom_%WQGyslitDGUqGIzo7JrjSYy_m;vP7RI7zMN<aFHG|BpBSVskZWm<t?tvk*{1}-&8{=_Ih3BqYY)$nb0pA2p;D_iYRMj~@Mw9W&@&{ic~tFlQzc-E95bygnTifzj@n@=fW0*gt5Pm&7yZ^{fLp0wC{^g?DpL4uymc|T^O7kdXZ5@NvI5KuL@Bc8cH0~R7jt>b$;LOKm+QyM)EoaDsT8<4?aU6f4zoi|;2d1=*}<vqOZL<pGs{(y;e-fh=o+9TcxM=wa}v%xwT$ytN-UL&8RqhSvYjv{qnUqtpHzQH8hfa1|Qt4-9vU0ghZRYyklQVO9m^R3c6M7OBKIHOz|B9$eg1R{qUH`gFo4^A)(G4?u(1cw4@e^@c^HTdTdja?T<qD%SWL$Z7JGo?+tf2y_N)e0B!G2d44g=jbfK~7sbt$5Pn6Ndjmhj(Pty=FfN6H<qezAZ$t<RbIPt<pybd<b|HnS1BVF2-yxL{&8yb7Kr<b$**#)Z`FVRxXG%xpY_+2?o@oSE|%Z#ZERN)Jj~G>Q-EBtuwX--uDM^C4#;Hcoj{0Gzv>j&wWvcfsvdmEUBBvxqlEPa0vbb0losq`Z^|B?f;_?wvS2U{qbCtA|?P_VdBpFAXku0Yq;?5U-$zqm6TG}VT^zR^!zN5bW%D^TyG3Rwt%4}nLZuRf|`D2c0rdcK|zrJW<qtQg3|>U9dC7Qj5GZKWeH4iD3j)A)p^GukLWlQ$kNjCbOZ=4hhV@?&3wU_flzP6zBof5>r5dfsIP5#wiJUR-k`mGRmF;xq&UV;Savho$8<;%W+2$Hb+49eQY0`Nlt_T~vY-6?(}wiVxlz(UVq6YBkhS@FngZP$DXNm?T?tE<#A|Yv^`JP7P-nIU!jNjY?s3v{Hc41t!z5GAu#1BUl%Y4<-uIblu>Fztn}?@IG#dd^nVN2lLW=X(y~|4w5SCZ_Ll5Rsnraet3S|jiTzc=La}L-@2#mtN<311Br!9+S4eaKNdxiyQ!LrL`v79uy-KBreEGR)q$I^y7B#ZlY^*cf>1KwIA8$+zJ;xJafk;)*&QV06cIKd<36|IIqyx#<h>A`W(xC6IEwhGJRdOxl1DD0Mu+vxj4*}SkuPln4dt2`>xxF2G_wn6$PQZ%%r4bc}27@2C=?){VPrs{6N*Dv50&+bJK<ax#zIzUZ(tf-EIHmWF>UN;N=*(+TQ_uX;Kw7>!f6rYCl3bYK_YPCZPqIv-X;*vmXqzqwVuhx2oac7T~UNH}>u~rCwV*$VfVFH3Bg1SG<2{te+GG11qFfU_hwBMdc>uM4A3yn=N@T$6pEJcjcM)Cw=tXGi3mn4R5)qzJv@x?q^%=v@=ggJV(HP!YVMtd^GJw@^6o}|mJWHBe-+hG)82Nb*7FP<Kd6<ot|qqE>NPFvb4X0Cmf?ZuKlPYz^=*8tA+ScZ{^EUr30a{Uo+w~?634eNIV?6JNKps0<lXqyd0GW>z{f`|V7c(D|a*4Y(_MVP0cmcu0!w!rV9Ypas}GS13*QVV`lSBFm?4c595elyDkarBkA#r{YRaG*xFu4x;=@to^U)m;$P05qH%F-%GHPYdhc|8JAP)nR5%Zu9FM`?V|sO^2_x7BLKi%gb=0wx-b^+rX2cZ*Mk%xsSegW>o2&#PO41=2TVM-@rOsqMN#P#7#H}@leJO;qd&Kr<}|J4u@rVBJ=Jk*}UQ0szM<ACE6`P!ywc0)HMfxHK@`u+2yMRIX1Wbq~z9H+hRp^a~bGH&3ez&rj0YCXUiTo8FHOYFZEpEqcc;0D{z>F#ar<zKn+OL1g1+b-=(QX#H;by-<6N!Ek;Tq4OEej(t=bOq9U_qsEfDN2L)vIS6BhU%D8e_$@EkZYL5{TjMj`jYjb<$d8>~rEu6~0GOv9_zT&om*;UwdeoRGNZe68oQ51h@EeF%~)K_8>6r=Vov1s>7B~BTXWLYRj_6W=VmjjN`{<KugRD4x{t9gz0SEo4g#a$U^T~WJo5wP}EQ$dQ^Y+dvfaCmFZhX=w~L<Qq!^wcU4>E(dYrYL_9U_7pnaw#j~;PN6?^kjop`q?@y0bEtGT(KHXpi~Tzl!tDy2KK=Q0((Xq1uo~aFy+dgm(siYF4nI7YB`6qc1eD(oXiSy8NihQuoogd_*W@FA|WQDEAu>}hJb`I1Sf{baFF}1V=J!RL}3SXz+sy2SZj$(nVtAm0ajLIU{*a)UstR?fcScq=nF7`LTz<5uBoo304pT+V*zTkhPTwst?J#28E-+C1FT%p#Y2BV+e*ZW7^N!2w>--#AwQ&{7qXP^L2)(mj9!!%ur)wkx%AxvuPa|8HnaFHqK{p`vO{E(xnvf=&Wq}Dz`UIfC9nNKbu(zQ2<R81%d|VuDzfKd&uB>iVhoHdxC2fl6^K??6JIJ|B_X8iM3b4vSo`rI(3j1V8Ltns!s*ozf$O#64V~Eeh5a^GQ|VQ19PH#pQX<-wF)Gx-KkW9**L}le(TK{tYl0f`H$&S>jw3pb8ht%KS?d3)9ylbwN3@1k@)@CCq(!5E=a)XR*J>0^2!IHKM`PuBILdi)ssOivuc}aN<n<6^5pvM9Aeg%tcktlP!IxkLjaU8N*VSzo9vE#6xCBwgOZAJTh-Qc7mvIs+CEaBxJ84Ja<p8EMuseqwBp3Lk6W<jt<j2DI0#=TdRu}*ZS&8FPGN3*Jr9-@+&j!;sLsqSWCS7a}mw9oNrIw~n@)J?DYS<SA0#!BTK3r~GL?=OWEZU7yH)eOk6VHNin|A~}KCj9wu~@@Qd6f=)2lIVu@aXyWP`M#i1|<HVwR<ji-s>9wXvmSSX>RtA9P=1HhB4i;Hf1r-VR_$r$)0NA3^0px%2FQQm0<R&z2|+Qz~>HAgoXdQVII0aDEu9cRV&Q+Nj^-9gCeW&f*?l0;ZnJ@Q<cz7*J)bo*)V(rp_l@tz(YbPUAgBzt3AI>&Oa`k7sBCEvQM_pi!<pQ7k<3!@eq)?;-kovXD*0$-L_-VWmUWXuXUa>1%W==G+35WVuL-s8iik`WE4)&2mzeQHT5FGn-s%JR<tkd;t~{{BFG%UkX3r^4R+JJL4J(G4$pYvq*hWCR00@)-PqIG`#$2vVWO7SJz?&Go_VLWaFUk*QeTMGz~vOt?sPAq04t}!+bniNHv}#A1JZgk{RJF(XRPnK5<EXIdt1w*f?Pf`0szfIABMSWN&|)Y#xcPB8+Fh9G`6wz@^H$zT-Dycg(5b-qW0cB6A*%2CGtd{X;KIkoD*~q>A=?X@qiR?&KU*C@mCVOh|p(QM3AAhxW5V>SKVG$;cZBoI;C2)ky5caImM=-WotidzjvZt_!wHPyZ1_b(YZq9jf&wd^9UoR-gaS{Kgy`#r$icl7mc!WjIX#sPRy0ZEleBa^73<4p~cqn(>prv&TMzv1)1#4;d_0ntSWjEBs8YJ*ER(ut5&G*=x#{PTol{<J2h-rSB@=z`Vgb{&@JcUn>n6ypKB0BWkWaNs5B>Uq1~;7bO@P0wT5-usJ(HcR1Z$rFBS?6rz!kR>bE`k;OBmD6KK8z;!_YxFaPYU7~bJ{EN#Hs1J4=>2jmI>q_qp64XLW1lbca$55RCcwOX%KAkJ$`qZc4Bz7)J-sEI2E8Xdx`dsHG5)@tI2NZuoTBY4co+M3(Gwg6mImnoufZ!na3y(oNdJ?^5Z*gKyfC?!>^W&%U595j1W3m198l3W})ejnH1NAo|=B`0zACs_loziZ<ano_NE*xj0Ls$7y@5>DXe3{QH=?U0aJlSTxIezsHB*jp<-W(T9)B_m{o6y!GaM7K#>Bf}nH#&w{k4z2u-ttnPC_Kq0uXn@MYk21Qseo{3l09!;2rgt(1)6zTX+1k)h(JE0*!DjGLT_EU2^w}oD;;sgJW$^ttp%EC@WH3?>+b9GI)}D+Bf>PqTRKz0UX46TA#R)b#pgg3xU^qbeGvSpa+#qbk7eAcm&ShyX*0k~-HSUxBBmkPas}WKlu%>aG<{4-?y$c~xhMN@CzS~&%9kU*RyLzFoYyx!x$V5?_J}M`r1+rc51EGtE*pPtqKUeRTyDZ5)F_Q}>P{(p5Kh?_rZ`NRvv`3e<(h8H(iKC<xHB3tPhMU-P;(ZY$b%#g;pSW=xDSMvnYC5kfijvp{HdWR+CtR=?z*JFDerS0xNK^J$+*{qf4P<Gtb{yjb+jl||rSVV1AvUM6LHoLPTx>6s>!q7vG$Y)9%{4NSCT}{Ii7KQLEP()uQXB~kpe5;POTv|a9RN5di2#TIk^miUpR{h!zDz@3mA*t7CEwu5oPJa9R^%Na@(al&23La8%hVN%+x80Kpl})Q!_ez6d{;6ZBp-*WXj$EmDX$#n7f$9Ey@)zf4Pp1siFKbf^TMrDIWtp|f8ib<*f2vIN7EBVJvG!#!1!aL6DVyXZp(m5TRlSKq9Z7mXgJ7gV<TiF?aRq=lZ=}$E!zvc)H;0DLyI`H6r6ieMJdQVEv`sZ?%fN6yzi(WEwad8sZ^DQd8Mu`61$WT!^D(C--eX5$p?cd^5cl^sA<@e1%noLkDGkwt=%xXzNYPi=igWHk_@kts(AhW3;sC3fH>7O>0$i%_wg#e{)C3_(KuzahV5q>iy`!Za#vU5WHkipSU41$;MDvx4yEGGHWL!%4igf%{TFpW2}M7di7bMThd}uFL!gJ%L5H)M*lZ|X3u2F24fQ61hzP=rA-Fi09oV0D<b#<yM8p8`5q{!c9H_0X+)J^Qqrjc6D~zbiD}*$@;*NLP#ll-KOe5U#UYRF4G!73h|0IPEdT<^5ORz|JyAp<%RVb*91`&ePtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*5SH)1WGzdQu7MHnHmIzYrANH$Q=r;b28!v`|EY~@JIRFgr{hDBKZ7=e^-ue=&ho70T}LxY6fP^*WwsAFnkp9h1|2w;$5I#UEiirS<D!yr>);1IJ!W=dp4<icba12`~}@C>OLMyQwl7*9<$u%1qGEPRmo%XkDCw60Fld8n3q06G*wfMm}>heSLO=h^m!=vNw7Y7xIcWpKCT$KAPrAa*)nSi*%eg=0kcgT!-Siv`ciD<FCmbRlqA(3&&uhB@*N81K4i#7brJSpfZ;b;~gZ!hk=}@d#SMADP+@2r^hkxiE^>AO0|1zPh#MkTbt<KR=Nkc^h7^DsoDj!eV4z_CZ-UQ~uaR7P;?{=Ar2LS~Tnz*56|xdySu=^%N4HrKdJ4*+iz=q)7y=6fKKBxb08m?EG{6^ciMpWz^v2Q)uDTT5jVH{3t;=B`cv$fW|*4+Hv8Uy9Mc!*5{gVJ}XVSuk?;&=eBK^>X*bSaeD+gwPAc@_{~jy@cS;zbBYX!DaSGDhh<7sW_3n2GH)nd(JOe12NX4H+(>E!@=1qlC||O9LUWga2m#O-L3&MJD<w*X1StGKJN=`+)8hAbrE2^7j8(bHILe?}Xsghrnqi__<{9Pw9?5JO{)s&SLe^Ac1cQ+&II6tb<vFV8RPKLz#0Hzkz%xXtPU$}zjD#N}pqt9vgBD-1RjHRxuMc#Khjfg_eVNck9Kwq10sMCA{|mbgSHv7^aRUWYa`KtftLmwbq8!pgE5Ub2@wQE{df-fU@Op{oN%?;S25cNQ>BEtS;%CJC!e^s6%7UZ{<uj4uS)WxqAVC-s%s~7O;{gRE)OM_{kB81V4VB@{1Po*aw5UiUM1Vps0G{nHVy_J;oXB25wdKE1RV5Rzo>pq|3-B#(-)<jKFTVT>>n|v$j6mYd^=>qXIYm_uq@}*9GZZv8pC~Ij(4&hn`lLvpG}v?xxDo%pCR?ulKwgR{-(P+okFjrO4jd!y>OehTM})#1rP6OdA(ACCm<FN)CbZcPMnU}E!7V(>a6gD132(F_)c3|zuP}!t3mV*GJtx>P&j9x+Q)?#r!zEq@V2&B*f2&5~!Ghh$#vEk^VdB+g2MV#5K*IKdwW1RRYR%5RWW%~C-req&m5<~CS+{=xue1lDZ^_3T=P?2F{oaQD2h@VFenST-MUNURTIY=#$lQi%VL#%F!F}1=dzBMr{aYcoL!lC|I^N_Eie-tKcp5H}fq$mC%=$?DZq`a-NY+&f;;|xkX4rP84u^zutokaB4P8&F(<yFRT!HE1PfgOWF?lu7$ryrP&J#zllO*XDtApFe%5baLVCB>v`HGawX-trC`TTp)@Zov3LJtSG58m}Kq_=uCN`gm7ke)?CTTIwti}KzF`+_D<m!puy859@kA=M+z5bDbnbV=G2QJT$*t-nHf2)_TbD)h->|C54_Awi)nQJ86eK!ZVPq>?lqDr#jP9TfBc+lcgYLYWZ;mJ^7QBA+!07`1XW(~_I3%5w_~gJ?L$3_gU;ve>2u`0n<Mp{-Q_?Ah3^s4zmTaN~!;sIv~+?79uJxW@Vbu?uOtXpS|&q3X4+(=gZvByshr1TSdn_;dIri1YX1UPR#6Oc58B6S1ljM9foXc!+b~?z)csb3XDPU|9btZ>9g)E<pb`hgB1(O~7l_-q%rzVM0NpWn{c*@C17GHP&n#<%_Z1fQrYZt0A5tpI1Y8(8K%~dis;1ha_P&JmXSM0?{+k2GW&wt4~qC8QkDEIO=TQmJUtd&Rs&j4Xuzm?9RaYAG~q!Of<N`-*21^ZV8f>c7)0*_P0l{UV=^Qv6sX3PF&O13pIa*7w!uT+&%;aSo>B|jg!4v^iaA*D8U~=+n4d*rP*9acz++H#`}_j-JfcinbsO&eQ7Nb>vPstPF2>5%gvF&gIkhscQX0BrASA1K%gy*a1YJa*PJU>441AtQ%IjnZ_7_K*44WqTRo!*yV%!WZ+JY8CmH+TRg^fM9SJ?gtQJA@I_464l#2xkVQ>*R2~AW3pK1649Yq!8LK#X9ozBUQP`zSX;do5P;wU`j*x_Dv+ka2%Hm0x#LL)1<M4KuFmV_DvzLWsYx@o$Uy3PHaDQHd~)xFlkF5Y;~rC6-8iTvWhg`WFq2u|b5pX`i3I`fg8P+jWW4HlCD{WIdv&xDT&2G*I>BM~f>_rGTj+})wBtVArnPMzPeSSi$;>Rej~1?o||n=(W7FHR~6Ecfz5ccmaPlEDH8NH@?F_3yiFmH@okRf-hGzBsZIEZ1`HxAYPY>=?m&5JYN(P+Hl+(00RnNpKLFMJbjq<}V!gY3a8B&?o&!^5uo}&Z`}|V2{b7-qrnd3)<KY@<6bKCGp9JIzbfpcR4-4e|P^qsx6E;pChO?73sAEm^%WcFL+e}gd<GYo2gwHab!vCcBv%CSX^T6&%*5Z0^$Q8`YbV_jf5C=$8jKjysVEJnFV@C5NEqQ2Yny1Vmm+`-j{>G*v#%9UoA$7m!M24lA~Oh*U>Nq)g-y$=TY?0oi^l*apt_WgVbt>Aftio<j0#}soy=E68d7I?{nWR2J^eL7CQHWN$@_6d&>a=1WO3t%K%rhGldOWwaR4)sQ)~XxYL|h?l=xHd9c>@AnkW-E{V}IWnM#$*0QN!_@~4}24m02a^_(;C)@aS=vH)NrXniM${a6DMJ6D&=<7=J%@5-8q)lsAyAspf*C5E$Ho>I(Q@bS(6*YcEs)P9mGVttOkSH(%_*0o5shxQ0j345(era_FJing>709AlWnMa=tF?2BVQ=gdgkdJz*K~2gQ$AkS)yJ~3uVITQN|NU)yNuREm)H{Mp+x#Ljj8`|iMjNCQwwSxHNB~Je|xSr;>giczF3}xf>E-+nl3Li^cm%}n)2GRN@AO_waVRQi*T1IaJ{j%#*qWOl4H-i?JFNChSq^emX@jeHgPM*z0k&(WmdfRQ**Ie!`NW=)P8R~hIW_!_^pq^+r`5opTDYhD`N*`8$@0o+p1<h{m@f$5L{;jn@XCsaf4gr<zc~^vhHXtc_Ba58n<P~kM=ozZ|C-Wvu5+lF!wkmG)yT?9N0C=%>;W*ilpP9Su7_|h#5QU+*>+!zTM9TOY{pkWU<OLr6?whpR*UDV?nRZ+9>}#$NnZA=vR|UXkneWiDp+%5;tt9B$>v^{@$iY=G0$Q(eE)LX1J02n)RNcu@Z^Pfcam2#lahoZ|v7ZXIM3Snbv4gpjGKI2EtZf>PdR&**JJUBL=uq+#Tm>&UMP8PySu(U`b0@TnA|#^!GgOV7#p<*}_eYi%tA2uHplU#CrI`54Ez75zNlV9QQ^keF^hfGJ<^2Db8$cPH*!?5clu>@+kjG*|{oPFH2L$vdG*O!E_eLzcvo<mvrXpMTdxP!=pRP*~cR#Q=2<C;JzL|0@T`tZNnuqbFSq{UGsBHjJ_;TbwMKibP1isXjKjOWK=s87_Urmf1*H67JsnyX%a&b%#-!RDhYg*jb{yp%65}jBz|5AN+=hlNiQ@Iv*oeBPB=P{&cG)ELI~7`7Y~}_f*{@Hm(poK$iNZY_NOw6j6a=F#6tRveTWw?J;Arq?W(-va>uN;(KHk8eFPdN3l>mz5_q6PhFbo;K6Bix;daF`$CMv=0s%{zyHx=fpCL=ccqR&w^VI&-kOa`rkkImRbJ2}31DDBvA<PP?+J`dDp@~GbuK0gWQP9Le6lI&?2?EL}!RRR5U0t+P#|diO0VT^lD{4~66j}sMK`ZqJ)(}?Rb!hdWEawu^EyFa}P#$4ybMzhfB)_D;Y)Qg3frI%UKeAIqKx&@=<u<+<SMXjt$bAC+7$h1s$&X+@nBR~!Xb60|1)s!Me2>Gj>+S$J(oK=<v3=?khE&Lx2Zv9mSBNU`($oNcEtE7P_7Coml(QG&&%j~2VLViO(YAt?2r?9QPy_M!`U}B^8hm$v*)!rVELB$Td2;cYf^Z|<O24errSB6CFFOC2P+y4cp3OuV3&g+qjYGv>ujjcJ9#PddtVJ}At0u|oSkuC*!o375I_LT-nqZfAoDQo?DlLR13aU?duY_?seo#X64)b)hHWQ~!hKAU^?jT?*asVQ+H7PrNrx{DTmkM5LOy9Mb^{RQ*Qjp77Fz7b5l+UbwlBwo?<za8F!56q3ql9cApPqj6_ka`q*9*P4VSiQ?nbmvpEZX>iqst?h3FpvP;tA$8Z641sV@OiK-P`V&o+>rMDvLcQK1c95LOqlUgKVD;k;-OOGA*;C-T7m3w_At2Y({B&mNl!0cwMaF=@71NIjRPim2ge02M0lT(Pb^8uKj<putSuKTapq;;pn~=>MHr<pYMN~oEXV!1Yogi0}En}zgamb^E-rq(+Pgg^bzi)tM1gjo{t8)>+Z!2qjcZI1E(cR3?GEz(sK99MQ2fZkZ#2JmYcAF0VGm>;>b8!sw@DO0uNoP^+=Wx94>1GZhEK92pEfJO{p7$M+7Vu`{(WjJ!^YQ!T3DD?I*t1n(g$`aPGvfP<cPg0C=&34mMO|CU*EBeob8p$|?b@C!J*;&oJqQ+<);0YiZ7p5kh#g0`Y>f4th#w?m9nY`)Fj<h0MK4V(oFTWJetJR$i+wn+&+@A7m7<V<ZRCfO_+Yx57Gm*=H1yKEdJvq)Py2G+$o;UI1JG6BqT3wSB`I!4LqJ{=kL1p|epD=5LVDMk!pVAA@WFrN4*~QON}jGYljjT6^tcA3!OxF2)XBgTumTwoE<?lZartfjn@j2%aCCH3UJnj8f+wrhySid{*%T?KJ}3P=phot|A^`lpzp@#>Q0=Dv%XIkP<yuBS9%X(GbeuKpYV$x)*OM3vQ4>0^P4gCM+Q?VryFip(+X=A;nn^2H8dtY(|F(C#BbZHWA{9315B62)>pv0ej(95f@_}&KWkL%0n;+KYXv??yh{xLa5`AG{b!OL*=-A=AMCSL}2^CsAO0symt|(h)H~56`c&R-+>(asYYQOv3vfKlG|iR%K{gIkTAI~)6l@6!-Op+;#mkb5sS-XpFeJeU~piZn{%RY=9nPeXev-LZZ{35511>P?L~tpHZbDPd|a3v7#>Cln);pa36#0wgUEv|F%k^|5GPKI=krl!J4CQw-a_z-H$sq?WEeZv%T<=J1ObEFs1h70Zvr6#gycw)29sP;Yf`vql8dx)W=yIi>6ef!4Y`x+Ut~ki0Nig}>_Y()>Pf4%lQ&R2XXKt?G-ADWX$zlT^|N%G*+B3>?E$Q+-3-n#k|o_zvDyhG010Ql1hNxuFq4V7ZSETN_mRf#bo-~*TuA-UM8Q~3^K}%>FbCLY|G}}^wfddmX7;f6zpfdo^`FYh#;z!tv~X}N;f(>dTsVm{2xguO?9>9CP{!`O?kN}g${wcv)>6&i4h0;6zBo{=|FNglWI6<LDR59A+QV8)ZvyyiD6Se0RWWnP8GZHD&4USDQxsATu&04GBF>=pS8U*A#~0egQ26e-t(%$*2ZZDs!)^CsNnppyEekMcE5p5|zDa_ku^NV9b;_fTAP(R`23Z0=?-p$Tv2Y937GVBf#u6o+dc}L5qq!ud(SkGlM^@$K`XWzG7{sQf`QU(0W!+VYmgBxBhG;9?P@`kbT*6+7GxXNk$m2H2`hHsn+Zqz1{U0w1B6ISW0zR|udpkcDx~K5FMLa)8E7F1iPyerF2~4DU%wb#KTUM`)v6HqUzbRE6rPJWxPR^ay5-f<Aoo7#JIX3)sR^=T%bKQ-6A?_Rzrm%kUE>+$d0gy#{^ag5H(t}aR7p8QmZYfxyoga*C<J7k<p(tIQflP`G$*@6QH3Fig92=YKWJHO{$?Cz53?<cFdC&Dp2`E!DVR129Ota8X%T9TfSV%rMG9h@CUZGB0m;j3?P}d;u(Jkq1wY(y;*K5GrB0k@*2;%?cVJHxLWX1_jJ=yJ09&+GN@JXIm!*L{CLjlf}C(^T=V~}95AjQxUCb-#^#<9s$<uRbAL4?SbAZu(&HEX%OIdBQu#f@;T@@5fXC6~=-;eeQkTNQx<6F0eafr2o(bkq4(?Z{h16T}s%Hiu@h9Vh}%-qfpxBeyeONCDVbp_8#dT}j!E{%24ehfFXAPcT3rX*2dvr&Y1{DnD0Ip=U0{*yoG51%lNpnde9W#`T7!$y#E4W)YwLCl=0$c7P=TR8}@Vc3-z*R?b+~eJ-JO43yU;52z=}B96{bR9U@y4rLixtcH7emi+Ne+TMmKJRGY3*aY96Se_b6;eg!&@CGpK5zXMY2{>X-sqtM@{kaX3Tiv-+!vCIFNU1>L>kcA12%YZ+K6GLe!*=3WI4ps0P@dY#UG^B)p`t$(X)@l^Yr@e5<t+`XFw)-2z&ri(V>6t`0)euZ(CX8ln;;Lch?#rl4~q(Oc+|QBHXysr^~sUr1y2>nE65~8Y!`=wu^QxN|N1A0t#~V>1NAj5YbP_=3#1AG1@35(=9e}@OhT@I&Y`-{6*K3GD~o}YjWiemtnqxLX`Wy7S)o3sAISt9^yb*(@^yW{g`6-$OauG93$!n@&rJ7YI%KL7!BsBsEsKjLNSc^`)JE!D=O}_o`;qn27z_T|>F^Ss+{`hUASg3S8#xJp>k*E@(>}MLsivy*rzMV(OL0)9QW~cCy47WYYbBR+qp(P-fmKnr>|ixA5=(j1znP_4J&?2lK}RfQRL=UR3V(V<-O-;n1i{{v{lPLK%}Dv-RYjF%fv`!05Z-WLCIP~fZ<UzEP8u_iS;IkX>Px~zOhw|UG#Ok8K;+x9X@doIG7|@j1G!}zf?!0nxS$5Mbvz81m~08QGekS)i@*w}s*TCgGfgu&W|jl1FoNn#8b-DQ1@Vp|wETt6f#Y2xGen7e;~-$*dNyHW1GDp+3$yPhyH!uP4Tt-pDan%cZAl7&i5Aco0|V2ouJE8H7Ixl5{*PPW6sl1JQ}4)y^=v8C-#bF>rzl$r9r|7XzBu83cVSo)T%f~rk^%yG#EfB7HEK+jdsP5XWz^X+4W&t4M#3ROTc12p;AR$Q1>3hUipKA%y#~jVhIk_rBN{F%?U>npspT4A<|hp$O}$o)g7KOIh=K*yD-T3AOu|)g&2jYAy>?~+`}YMjN)>4qC)as7EbK=ALwX!xG%e%<LbzgeWO#-X|CBpyv=8(JaU^+|L+<g>g!34?EhU^~NSkZmM~{Q8$A28`gvV%HE?0S9=n><UiA<>3`PE7>UPv&DN!*|9p*6a6e_;!b)6<6^?8^lz!Fr3)azTG8m(it0KE!z{O{Iu(Y@<H0mp1#Co@b-q?1BOy>)p~#{8*0{^Kwz54U~U|4yC{}c=33O1h5gdPDl=0yo7}X5Cn1IC=46N2{``K5}C-f#TOB?y~geY-4hqWvu=!g%XOgBK=u?G&98okBZM7`M~xmq^-!+BlB4x5h}#Z5xZ2+01qcDgT;?_lu1M$;%V%*~E+L7WM;YsIke*`RD(Lh?OTw{x7Y4IN#m0B$q-ruAqO5TrI0vRuFO~?K@w(6HDvE;poziKn^*~yB>IdTr5jeK#q4v13UUTRejdi<XvM7{QtRiB8L6c<Af~pT=+iHnxp~l8fSq8##HTX35>jW?1&!m`8cf;&F271gt#7pv#q#j<?xD>j=RWR-CW-3+RW4;e$)QP_-FLEY4ft4W&xhOHT_ucJuHu15dceYWUw!XPlad;fdzMydno<3{~R*!1U;LAW~oIYrk+R^!f25}B@MZpYVi5%**_+Egxf66*a1dr+uw3(_>HUB{(_X;FVcD5WAjDZK7Cjd7lMMMBb07C%7FdYDf%A`45u(X3E$kz!HZxCB`Ob*xpBE$<}5(dkP<m0(7>-z{+;~{C3H8><eMQ{>%2tP5yp_d0g8ay{^Fi8hOg)G$$h{qP@E%8v_YhfYpFsBV)04$w6VG@HA!e1CAMCfAba9~(z21P;vodW^QksvI>Jk}n_c@Gy0Asb5&RtCTkd>lVvu7jMB9CdRNd?y5s*wV-39(Eieh)`k+ADveG?SkjzR8x!#S4_{a(=p}{>XM?U<3zYvBAlUa0bKY7zzRT)46+Eyh*kI{uezPk#d8SdALs~^!{xIWrwJpxe%OXZ`d3cyA|JXjf5~%d;tQlF(0P;31j=a1H<dCpCQ~sOWP$Chu{Fjs2BD0AK*Jb>tZLE$iCS?A3kpO*9wZ|z_VGtXOdXc3{q~SN=-TwUX79uxrVtS$BXlgxJI8bkv;``nieWdWtfK(`E+C3I`oi?bd_!7*IJCqX;(;W5uk_NDmHQ+yq2YP^NiB>qjT$Z?zvt#i!KWw;hBU8TYcIg0PY1S><gO^V%`RQ`*;}%$g2958AiB@ZxSt>}Ms5}El#;xlsov(iJzxu`O&<cU-!3_hIF$)yHEH;lwVU=%>Lms6Hp|3neqYf=Zd2dScpMqeq-VXv7OaZ)anOSh{&ZHZ#!6Ac9#DkRu`I;pB&{FcoF$q(;Q9t!_fVb0hJC`9`Nul%hqE#g*)Ws-hL%SW;RRUaUpvyA)ZRq$b-&KuDSgMsLmzu=Xb%5?I5Jn=;$ch<F9WQg1BLLf)_=v-#4{T_nQbaWj`$td%wNV&3X+@zJ=K5%*-v=Y30A0p4wf@{C*wkJDUkhOY8I|#fqs6*G%z$&b+H*u<cAUjv;FG|!g18y9J{qjJ?b&5@kY7HGEK`0ZeD;5h_N8n`HIvq97vcsA=gnm7x=*t6+jf2q2o%F6~aK>NfdgdImF%tHf~EpO!)=FbZV21I3>o%zvpAUX3y`9iU#~LN*$NtKzsvsF8f-f$+wfqO-Loqf%@h7Q4b%oE;|`45;AG)rZI7km3`2JUJz)>BN>zPFh|jqlj8tP<NyR-k#*$vQPQxmq^RYf5;P8yy{B%aYhMB0RnkYR|G&n$aZ$M{JNg3I_eG7+vV#vKMjAoW#&dL%I?%zX2(Gxo5hOUM+tM^oCp=#8Rz}SrXWh}g_q!n)hMo*62XAc%F8MNmE)Bs5_J4v+sB%>h7F_d2bA-aMyi2=T3W2V)m@r$v31EWbjYbq*>R-hWGl7WL=ulP}V2H|qv3cnOV~A6gbjv0f5gG-Wq2VbzWsYA%^3f-FsnE(R4e5kbJ$sTk_fQK>q+~XvLR-IDDNqQSF2j1!mY*E)J%(&d!oSNuF3uT)#`&l08*bnDG2D+p1nPU^nVuO@AkYrS!Nf3w4ZN^x1=)%Q&-)ZnKQlhXo~fO#R^u47px@WK#9T2*>mceuSeK2{$I!EB$<hMU+gM6tGg-iy=OLi8^=b{Lfn%0Lsh?{#Hix8)K8>*XX+dA+NUHWXBQ)HTR9KhxOtG1!8L|W-WKU2PBZL~??HPm2#822wdI7<&;K4Ul@aEq8dB6e27+LfImy|WyZyLYZl`;sV=;m@XAK=G}4Om{7NQ|+q{DK%J5si1Y1C%fT#?nG4Ae9>dVsntAz&a8I@CQRxP4*~M{A4IHl`kU_*_+6yVmzl5fJg#qH~=*OHvpoPa}L5`FW9%d_Ijp&mJUekanK5R&NWA(q74V*G|L74{~DXYCgy{DP_$t@SixKovWgchJ{YJ%^7yyzUN3cB38<hxQk{IC4k$0lZt-yzVUE=q95?@s^KUNRw>aMnXSt5u;|ne-b4^>9-tULO1Sk!z%OBX49SUGeUd5U}-*3^D;2HIjhYH;7@|{$h>zv1zm<Byk$Wz2%{(T>8IM5ddIGZ{5HmN>tE;^+K{3rM_YeM83i$rcZ2mV@C&2W6rl_LH%kQxGY4YoNitwL&QH!s{MnFxXIsG&BSENejs0bwZ2A%hSh#7TP6&}hm;(lA3LGE$ftg<%d)>GIRv6I8EPtcV60s<+6znoe%T7IYoDKo7bLn`j5`Mgu!y_#e+K7E^2GU1l1xTt*@GN&Q8S7#_6nyDM(Z#p!o!vQ&ifvDj3D*mQzVW$4-`P0kL`RS9dsd5}6CsE|gJm!eI3*)|Ao@y?Fq6BD&!3y1Bg{xosliuxU>-Lb+|J-kO1GL2nQK@3nZBs*i66oOP7wh}J_0?(q%>sVnY2@!S4atc<|teRLtE{PC+qX7XFB3{UfJ#e%J^aHci;HQMN$7hm}q#OpA=@uU|f4(JT0NYALQW8^%AKecI>Ty)E3turLg5)TDG3BV=oOACcbd#-XAXqq)YH}^s_+d27B0Lwvq$a~5dYCP)W|z{sBq#Es|F&fUGXX-w;L_tFNSxG4B4YFKvzZQ(h`!s{ih95o%OHsyI{jh;1!-By!xN?~ewL}C8pK65-2^U(W27YQPlMM{?~lXfQ@jO|!6LMO|IxI*&@jo3reArH2_6t4=F`QEN!+ktrbnVt5@yszN(LWo8<1N;-ID=kxG;J4BAZ-p>RJ`~nsch$>yH75BEzybJ%0LpAYttdOoyq!r@;zqQ{aqO2Se^Cr;U9oW=agr18l%-huqHk&GAMprPz`21&PdOKnA5j5V8~gf)KF~uNg*yS|GSVn0zlQM|yBfl8uUen_0}a#D<c&Qdq&Sgl4*Ugb$x}XxgKtXG~$JYAViTdm1Ar^B{r>e^2FEawB{+MXgMV3cOxiB^|`a8^k_NmEKhyEhtftuJe`e_w#B1JUvVM_vd1{9z@DUc_p_Y^d-c)0P4`t2k&SsbAlXLL@Mn0L=RcNE$X<yG$*&Nr^Lo7Ua?|<7fjGtovhk>I6S6d`1d9jPH&<1vYhW1!=d>Nb~%W{C}`Q(;Ud7TxP`^l?>aMt*}w>hX$d4}4sXZ9$eSu%O0H<BOs5dG_m6!hEo@f|lyktMGiI5X9~%ebIB3skL##rnv$w*fen8`R`1&y9U|!k+%hle-lj-y1sgbF10y)hB){D^i5qI;z1<X=E{P6E4v4%i3MaT>d;0HblWR4gi8w`8tG_@S}fmGt{7Nf5Lmdqysz$PJ0BwhY02Cg5t<SXoq)N%WP4qn9w$p0#jycRQ^AyQ6K7_SRtD||WQtU8<|8m~;_u0i-LFy6sOf1apf)1yHl9$-)oLGup?p)^H@mnIJ{h|g}^yg?_*5c@JOR!P{PF0ix+)DYcIgDJph8i6C%c%4Swgc-=Wp;_n8Bx>)EjI)b4wZ%o0il~29lRs`WeNIb|dw!m!V`2WwdVL_G@rChLL199#L3GC-yP1{%V7!x)n++gXU0Vmt<s#~SB|Oy}=-NCy<sE2t<<9XV<B@XXd2=`BUc=4QB?YWDC%8pYxc`FF?<^b=@d{ziPnbmk0}utgDRJ<N`4%oe#o0xz5Q4fCT>E+gptYxGSN4LdJWqBua;8%Cx=6tax)@dXKzsswz)n-u>)V)^J!sI*!qV;ob+8eYI#KdH<~RV5H$g3Fhu?d6VU}pQfoJ-WPvn9*5C6-3ncer{+2&S+sN4(}BhTmCIrxTOHG)=U<W!&gvx{e;HZ!j3`qQ7fKb;xAPqL;A7&aAK92ZT65eNLs0qW1-B|89Xh}#$dSg>I255Qs%D*`>yxSOqP3mfb)nRGV6BJ&&zX)!zJc>ywIFRkp}T-uUbPKF;y|3CT<C2|5n0yzQ+NQe_EoFgWs84FC6*+}EmZka5%F<irzEl*W7I2&k)%G$#!x>ePqqoq8=;Kr})ZDJNN5OYk6pfJ&~Fs*{YU@#cJ;FyUg=gq~-o^MEG6`t9^j8!~-<&8`D|EpYIk8+(QC`5YWM&g@?oU(^u83tk)3C9E7cm89dGLz02VV>+qj+CTCq2nb~^tY-`4DzR*F;6*ja*mMj36(L7Cp;7iM6wMWL?lQgA_X8_38dGj=<5y+BFJrE!EFWy*Gdi?Ad#02EFA)eXW#^2ut8DjyfC4ZrZl5VAHzFnBy+|sna-smGkNd%1Ukpz^G)8XyvKQ%WCA;o12KtDo(XX(i7ZwCnCJ@6+6ODdSaOUid@b#jSi17Dwf~L>6EGRF>$DJ%2<7Pp#jF4y3N+m5f2Gn^h@WBFoA>Fx4_!V)SRmqfD*eTCLQnug!~xh=V5sp@{0KlC8XN;e(_c!d;wV{{th^2oO{14rnl_4aRtSg(4Q~9el2VwaR+?1GdL^C?h{ysDCUj0Zr?ej-x{{m@AUsqF!-Z(NWPo5mWPx{V<e$~!?wy=-&RO2e>0rF$ld5$ZqUjf|NBByx^(m->v=WZdSNRVR4ibj?II1%Ge;av1vbyW+6$_taYvX{0hGAmI1(D+48_Wg@u@WN5I@AWX!BoJ2hyz3ehsYrjq(USVkbnUUK%{CdmeAlpKvp;(Q*3brB!XWn-NBS<<bVeM-f*QTdI=~%Bs`{9a%n~?ZFq24z=0#ee`3k+#q}wilu9c}5kSB<l9)zNoeU2XASB>-T4V}4-vtwnobx{boTfc=0@1m=-Webm7&?;BUig0NRDrL0<;fYJz4A>=A*HxR*SNSDWf!?;p)s?D+gdvnlxE|*rhTaC-#AsCN~RI>xYb4*7YmNmSQ{5K6PMX9%ExRWQ(+#Lo_WUtQ$79EdHr^mN>ax6QM6BG%&#wA#Ys21VtQWyi?XO(dbG%r93!31d{hjR_3>`>nP(%`vi1^@!oKS4!zB?H(Wfm?XBzZwf(|!n&;@F4^YHTen|raE8oIQ+ahQn{cf3p{LX^7M5zV<l8cu^lRoqH5w#KgFFv-S8S0sMu^FygPmL0KbJ)w`HliJHTf9N(1_uNN!t&>F4n9zh>F<^#gT>NW0S-7M!x^Yr_y)ze{e;3p0{nCuHIct&Ubn$rNdLeG>jjEjAnb4at{NfZz1t~5(N-o^uV!1@ZK#mb-=?KJxT<Q0uuC|91m4Zs#PUw?5Xe)Ky+H*AR3&keA&L~zKVSQL!?#zF8bt>4I(nkpM^q$Uyod+yfbGBs1(xAJXT|+m1CZ7y5HqGGPuG0AKjqe<;5hN8RUd>8Ud^~T54y)&`&3sf;rWoVEjAKc1#(56o<foy&HiEJ!QV7GmXMK{->lQ3#v@m;?#9<4Nq|tT8;ba)bbKMyke!X9=Jfq|XMu8c{F^lnwe8FhJhH#+SNMMAHD`)xguPesOvN+|sU@~mVE|*=dJC$o7pDxhG=`yLRs&a=;y-kA}OOjzV_b&EUDZY+Nj$<6RBrYKX6DM?r%6L$h<_M6q=Z&pBD@E$M&Pzv8emiuRYJ_iLV5MSluRZ*HI=7OwnsZVC`=7gh6umhtKf0&=KF_^$8w<JVb^2bn7qe&27h2vx#}#Ms`?S(WHZ~U<PpCcVGnsc!QyCvFn`GG2wcp5DtnBE|ntC^h2nrhqi~<C7%L+0_@uwQ6c05=d9~=&ilZNJt<J2FyY|m_T>|FxV7%Poa--pdD!$!se9c);CdJncU5Xns=g%}5biKxLuF>-mKZ&@QTBXk{6;mP33@&lOco)H!7&a&5C`4uA=nS=S`65iTM5wbjsiv!15QDMuyC9m_NU(d5G(7GHJ8yOf9RmO6L`IBYUnCiN+Cr>cfbjq7?YCOx>b)muO5y`Mw9wlTfG@ZexlBtz7&Iliz{45SfDZ{qhSTU$fVN9Hgg^gxPR{k|<za|&VMf4NNgauljrB!v(ul|#Jros``9Klhe{8++fkPgy^<U4GxHsUvBRH`sbL?osGMa`Iu$lt{iekrg~pGrRgga2cO3VdVIIp-zoiRD|@nYdw-SDlRwGd5i(bNHLol8tZTcJ9vjD1J8k*I1aNcwRC#!i%%!DClK!rD&a%kBn2XOBMZnbAA*jbkT!jb#J<^v{gClv-6)yGf!4>jH8VtE}3fE8^7h;c+St$dm10Ez>4&dGU1Y^jhUjoiAlue#jS>oemr|6=Pa>5qh$X@Yd>1tQbeOv<8*;a(nT{q;1@-QrRXYkiffx<;)2fBStfFILhYvOejHmyGG$~msB=|ygDzyq(<VpDZLjq5WMc!a{oUzV&N*^2OgC4gXp}OlbL!R*+vEo8NnC=tvh*9LBqFwS*}^%o@=#RUN~4<xH0Kr?W#LuBYiMYA8mn-!3dAZfyJwYm(SG49S6LR^Y&ILqDN946(zr_VEGUhmG!4){3lRc+bN#;Mi;BwCoY0K#=10cEG9ZS%ETbT=a-1tR<g5Wk2yAdjt6ai04Lv-7G9Wo!*Y(US^X7Y)<k1pny@!Uz%%Fx#xC5C-A;aA<<;TV~51pJ$()|R=3Dj}|UHgfY@F!X3zpm@LF3LOWcc;lC0V%+VWt6ih$z|bk*35ij?i6L=a;N<AJWVE@T^@FMx~i&50<8=6+M-;xc@oND90;5E1j;6`suh(`(5-1vIomk4nOtDjG73@<t17B;t8xkD7Nx2v)T2<&$xlV0s-}UdILXVr(lA#fZq0}K;lXqh9<-L{0Tr~b(mbLjPEBCeaJTJIPDT0QflqiqqotXF$K!3XY{PLDbWoOgK$+`@wLTnabCh){$blQ*a5$9P>C$);peeOH>gDHW#js^6zME2XeQ%pmeb0WAGfFAZ_>cZi8JoZNB)pMp$5Nyry>}2}*RZR-x8(@BCWDPKWgaOjgkiye{Nt?{&pB+;^xs9)LLT|!V7ull`MtEW(x>$~8l@Ng>q}ck^Iz+inu}Vkd6H(9Xe10jyQh<rB($Pt>svH>`1tAHrKp&&EC3!A89q<FE|j0BM3rl$$tHjT!$1HmB9cyJBC$YElO)$3wBw6aOOOPmXqJR2r;H*D3;;+V0000G2mqJ#Y&GdEi~*ZKy7j(131JB0tQpezw4q_!cM2TM(dS3!`_m-sn<rjA&O%`0IkQchpy8h|^a60wJzjg|ek}Dn_~UZJm)D?@b?<=zge9#su}m0noYzDlEH5*C?u{nb{yZ<2vhfW0l?&HWfK2om|7O3nfDjk7&BB__idMMIBXr}$G{~n5LqU@<jMp{cW%K7YJ#MXQkR<Q?JX@D4N|H4dGInCvRd9F{dwT3P<WOPXr-DuV+RZU-1W@`IM0cz}aSMLXW`uSL6^K$vm^#hrK4*S*w_2dO2SIKtZ<V$XY^n_~ko+$b)j0<!TAfKQ+w^@p0A%+tDTIs1C044PFhY^_1g1+(CLtOpqckzsn;oJ!+hOs2@sRW@X9peq(5PD!SGTd^n9TxEl$^(P-+uuhY6g%q1KnG9BjY!A$!Jyx5b8Ub$;m--$MCE8E^(YDA^6|$a!9Z?l2spkk59M`=U8Cw{10^0vB+g_`SX@y3D(fa7}Y*)?=KD&)2qJIitY_lG-Q@{Czvjbn2&T;A3?}18I?BRAkVl5;s;N@6xpp}7mjuUjj@C?f+7PLH~d-e6baSWR>)XH8G&kj3bR}?!-s%UME#B7aOUV+nw;oBC$5P76{b3A`{ywUl!(*Q*+IM1lKDQZrVH@a413`Dh>bLiJ%n)pX@^5SM0tYVup1?=XMW>?(!SnH-xstB6~(a~LC%ByA;;gH7j*`9B^dn)jxQ;!-r{#3_7(KXOcPZZ9UAp&7)D#i0bsWtbnR?73m%gTBa}`YNQ@-D{Z15S8HVL_#=<s2M#HQj%I133NV29)+B4X$G|Za94>)IU9Nh%7jg24`IauIc#=8p_t<FA5H-|g{)dS00W|erfRsZAtJ9Bh|LV0LHK38h!hD!VkBmSCbRI+MeIrb%tGddKjRmYOV^Cfs}ly%t%LK#nkbZiXobs!FFf%q|8nl<MafE=I=O;|7?v)#wUaB2s!`OwP&;#dN2dU*`ijGR;=L|DClbDfE5({w~9(K9K_A1X0ZfwgC7gML2mrwH1ZScz+LEA)&s`h?WT6UGNwfbHVz0aj@uIa!A4ohF(G0(Cl@4%<Lx)exAF>c4(&hJi~zw4kQQueosIaE_b$<tbCal1v7J^!O`8uNq2j_d+7nd}mudqLCqd^ekgMQ%qN*0gocECQ8r}F<rCJXGrm1^H}X>qk^Va3GMyzLuk8YaIx__y#p?eD^!glcX#hr-YhS{NMmbk?vC>7RyV>tzg}>JVoe2-Xml3WM$T3HTa7*Byn|o&QqD~(7t=Fhn5UmtKIxsrij+a77w8qqy<EMlSX2Z)e{lZ=z&_VW%=h`OKV&G>YUIR8sgR|}L>fWj*$VCK?&qPNO?6K_Qq`cU#ru3Qz_nwfFyq+Dabh*w&*N;ER||C=y2euv0&8<;<-pJmiz?w~QA)3j`pnGL8xia}nOT$wjs2P&mgQtK(`wbh{j`261y=_D?@6Jqfdo698%uktiRfL3?RTVCeQ)bHZd1!xKT0)z#pko;tOKSzi2m?{jyH=hhl|~5ynh9Gb^Yqs*v_lg18)}h%1WcQql<PQne8_H@B#$;I0#Qo(>H{~R!A1|mq?Oj)I$x?&76**H(ZdFUsn2Yyr2R=$0y=`xEFFpD6o~8!C<+~d=4hFSSySxVr#_gK~W_h{0dE}s{Y=lJ<u;>OeZBar6M1<+#Z*g;es5#3KF-Q>|ER}K_`Kn>7hfCZbd-(#AYrTEP6<b56&DMqOf8)k@6P7t9_jTjSgK5+pfjAA~vM-c(zN(Z=3^U&W`y<W$_$B88M3d35)C#oNRPlWU2nNlu8nEst5{gZ@k`Ps(-<rmEibzl6awKWW=k8zjsXA?xPgm4Nzkoghm&C(hheU>8z78T?hieYOLoQl!RLzaB|TW`x2t+ix0A-P%wC2oSs>wzIeE`sC4iv+`$rJV{kK%@Va@#*=@NYXyOs8W-D=dg7HyEj_nwN)494ExRJahT)w+VkK$GLd)-t+W^C=rAJ0Ble(uh*(~i~3(}0}Ve{9E1rfs>Ag;I*uFsO5BqRo<<VVL+^ilT6*Lu@nuy=}>y`N5pDHXZvk3Nrgc)a_sTZ23)9->lsI(4Nc0PlhU1NT-TnA3g*DgO;}R!!*GK;uh0z$oh2e1;Oqo0e~-osbfnxD)z#{BxOQrd5CO%DBC-FQcy1oy&AIT6G=P$q@BoVdEMGSnU1bLR^pT9$r~C6t0=i&bA8}2YKXe?!i9}EisE98xCOy<LrH5ohvuz~(U?5y)4b-C5RH{FID3N{NHT+-cUC^HEwUeHbatI-%J%Y}V4GGCTB74EOxjtY@%e-8*=xy$oOq7H*745m1%eurpbQahA|583x_lR-1UhPm3(EUmFDE#pj0H+(7|9@;S$BSF{m{eLJXmYH4P4^xuWhK=^OSWaCk`>PzbX(~T;=_nw@cMTgZ{LfHCUB$jwY9^W>Mjq3y<8|J=ajw5#%HSX3sc!s5B_|z0w34@PwT}Jc2SFBpD5EpFJ}Olia{KsKxO{Z&ID#2`ezE^7=3wz>7=|2EP|mL{hX3^y&%X@!8msViw!pXnQHg0Hlo>+^PV1=(byfwg86*j`XALbjv+xJhB-OHu{i&X<qa&Lb`nhtQRS6o(gkt%*{Sc^Gp2tB2P>8M58cUNByljJ(CVzikqAEY7H}2k{+9%8gL*+v~vU){3*CEr1#B&EIT)-om?o|3!)>kG7efXSvI>mMCwO~FAdeP==bpE^_36)mikv^4MwsNNjMVMl3qCyRb)2&#N_2y9)*Rd{@`m6o;|2jHvpiGhg0raNU5cfQjUgV3IHwo1onivDW-JHvYt-my)E^b2<+@kNUA~2S`Ec~+FH8VGfK{tk9FAzKvIMSZck8ABr`>%uAPyD5&jzn@ti8p%5ll84icy()7zsB!ztvPxuMW8lkUd*YePXxFS}pWp#3&EE(p=xT$)?Qc+ph@0YAxWd=dGw0v+&LSV?M;2U6nd??-#Oqt=-N{HlH*1aJWz*J7~wyzHCoPpi@ICaPw!p<5y4Ft+Wdp#D&?Y!`V;N&;&PB|4NXHr~~Vk9;iYQY7le(_`?;8;hWln_!95E!+3b&H}OoVIksAJp3`H(kk>lntchmu5`}m086U7B`V+qR|5&d&Z{5wbJW8zxD);oe!G!br~x`v)<)?Pd)+-640fz#9z)McEj1|N@Cuk=nk70Pv2L591yc|+wyUHYe=+SHcmWJ(KzMY6Owj0!h%X8ymy4oN36;5s#nFgOxa2`jQ3+^L71A3#6U0NN?Pzdd7M)3shPn|#32!pX{8fH26$`*qb7bM|n(s54Cyf#jf3F9kS<mSi>F8+`lPs|^^}yLPnr`RvMfOFljF>bPuh2)=qeaE4J*<L!Y$2D@thI?c{Nv&jtd9Z!^ua!krA=`RBY4#gP5jLsT2;-7@MnVsVS8JG5D;Fk`%bSd`ze(X2v=!u8h3_uAc?he%n?+@8@d!P0h@r*$R37kk#9P!wDA&zs1ZUlgJV33dKxl*t)~V5q6zwGyFx|UZ5BDgz=r5<wt7D>FDH{{1n&|8X$IOsIXAe6pwN7?_{R}~=st6kP8=+pg0^o^teQ?qLi9l9TOl3$1!Isl1+X~^qlQjAs!vpN9ZJW3-`718XYnkeY2lN+B6foa|Gej_2&TjZ3xaC5=T^fC2-Q4sF7lN|{6%EPh?&*<7$$??my35zr`bUH>yQJBL}w-d88rWKVo=wDn?W_FYB974HGfZs!f67`YfP^ChX$S&NE!GeK)wsQ_A|ICE~p<Kp(Vsq6ffzE5pe#=k>B)TA4DSveifT)D}0>bT`pwc5Fq8GRL->8aCHY@7ikgUSdOq+%^2e}m=097>zmVixuM)PH{_V#O?eanoNyRuq7>WApsxwVD|$J$>90Xr|BpC>HC*sIQc>n?dBC89vHrN@me+9@{|JRK(T3o@PevRW<B!T0hED|XrKXu=XX6M{fPgX}?Bgx_@K*FnG&DSOHCu04st|1mrRfP?Z78j(WG-PGIXV=E1Ag{+72~g3Ix>dS@GP=JK}obW`scC;R)Xm`P5fSO<CpOjeb5Xj%Iy4P9Ol^x9;hj-50@^36OM8JRA&sWeoM%<B2;v97Yp%OTI`585<}@h&ry%$fPybsU*~w;pb0F(fgL01?sS^iT<jC*4AXoCVRcV+=8EIdtBPj|FvT+Uz##Mh08TiHta;ZfE_}-=OzKu(Jh@v|PUi&1sJo97T=bvo0pZAqtTiFhd(5g{cuQWDn|?jB4bxURxPudEw}+m^(J?SiT#<M{F93v=#G`O^u|SkX!a!Cj9YX`7%zZ-*t8?Y13WCqAuTxJl7AljJ#EzHC*C)KhMR8-z<)ryAYi9Zc*taVJP8_SACR)@Sz7aTBZ{4XzPLU9jt{vxbYig%PzFsgA5zd(~Yuw<>sAV#EYE29ZO9<cn`0+fD$LV)gi4>H8m*wuyhuX@Es`|3i>Nu3$!mYfOp~wqYUcNOI$xuL4oQ0kdm6R~O_2NTf=;*3m8P??f^@J@b=elK@t_4P=K=Ww0pcj0rLQ`jc%64HT$hKrk@7iq#O?P7x$C}V+hXn2_>)tS+I_vd}IF_Y+_baFZ-Z|~8x*}Q(x}Y8J6X>yd=Du2&Yx&M!2k)A#yaa0|^ubZA2}9+iI_R^h%rnDca^n}H)!n(N44OY&#CD%3z_~%i>{Z!UP`uT&&y<qKRYby_vbtOPf~}((0*hzq!rpdEllMYhqqEQ8)beq^D_?VUw&D{pG*E}u<wx6!!5obl{L~J#AmaF0RZ=%K+dkr}A+cUh_L*-<EZ<+eFMwuB#CqZ_p7<CsK*Mx}MSmXzvj&5S^HRi=k+aK6g-FKLaj$dRQ=dEI`2v^SE#|TIz>PLM70bs{q)G%!b~K#<{@p1+@u{}t16`ttI;%7)!4$xD;)~nIF@(l3RwdzSF(VIsv37nV3X^CsE8ipI|Gw0&HwKZrRK1X{=%26<55qAD9v;mSNAQ)1DzVBTe&Y$%!_Zt{#!-{$chvs|&%zgq+qKhj5*{BdW5U5lvIaal;5ut%=mIlnVUI@stQqA9EEY8)*&JZ>YSE<WVn9>N!Ox#v20>#H5cIO4PUv~z3V5&k`1AIA?J8}B$3-D{u7MZrgSHo17+XeUILFZ~$h>HL4MO0UHp=LEBP%k*&~h6(L&1Ei&`aPk+ls2pXR(2eTQVv0rq>#soepsRnO)U~9&oG$#1`h5ky`cKN9!_W35I#A=rx!8t)AA_JCiF)C3~ejgt9?SW0{(RrvplS7t44jurDCl4P$dk##N4juzxf{=+~6d@R*d+jFtV%h}%AW*25jrA+V&7o{1?fq59B5{OjCnMT0KZXm2D;f3XyhX;ibeX^gv3)UTnRp=KusqdB6yfJb1fpt^0KWXy)<zpJ9zKAv**8Vu_^4#rF=vt7LHdN)u48K;X-vb`R875Rx5T7$Zi9%}R}rIVk}W~XA6dUB%x^hwr8%{Mpu5HD&8d#D94JLrh!8LmT{kc~0Hq(d1g1(cdlZ?1;}h&mSyT>*^#KTG;#AB~S;4JWgO3E5wZP*Z7L4#c2xn`))>I&ox%0%7Aq;RT-76^}5vT+BiVkh69M6nSCi@wXo2Fe^MP7Enz3=myhTk!s_D?`D~M`c{(BD!qFC1yPaXP`|^UMQD9wA4bcc>~Y24UUA)K#Ce5JM^wYB4)3p%V=S0qC+h2K;XM0rRCYknz>@8h_gli0S+%6%!(jwei-Y*QzOwz*-JpC`=}nU9$~uV}_J*U}M;n9{1n1Hfk7&j20g1Ku%w@agxrb!rQd%}+5Y|pwn346SVWGy?J7$+wd&c`FEBK=!MWTuvIse(FlUI@Et)_eu$g^%9%CtzWzo8q|xA*>ea+}jmfkKIht<h_;x9M@cGI#ps2CEb!YYwm2-d%|+ayg8_Fooz4YvitOl}d9rD3F&GXNRhQ|3kHGSG)4f;mu9iHmf{sUkYMKG>l>01X{a}bK_Hg98N#VhG)P#%B1F1f@K-<qPFeCn4SXJC$I#AtK3$nN#Q)GxY!NKA(4g2^`-Td1{9|BGrilJptW^k1jX)^C<<~=CueOqjWKXl8W*vHN5rX|&E`B+JB6_Nq*$lsUs(3zb%q<Rp2)S%7zu=(EVaH1*P^1&l`9a*Di-}Cvd+=1j*3bRzstbrb{%yRjmJN2g;_zd;>PAJbd{YX^v#7KFexwHz%Fm=6JHeel(=Kt!TreFuR9>IX6AU(nwtqgp%E?iU?h6OPFj}+r{sf73Oem{ED#{dv<6T_G_%+oM_*DYOE;aB>@wHDP0z2TN&3Djb|D!AbkUbf8F&-}k>buaXOmGr!@%kV5J68Ql^8)<;3ir?dA@?!!|~cQ2@ka2i2iRk)(9(N0BPaZvacSKz#@y}e8S9-<e=wdJ~dto{Fc~G=UQC;a^Hhez!p^K@kOE_%S!HUkpCn>5e!hGC<*|$<={9FF`Wg1+kc1U3nrW!u6AcAQ=s-dQ^19m!5<EHn6;id40^DsUgt;GHn`8i*#BverGm_(Mk4|tEC!zQxQTKd%=?J)+@BSsr!|%|dpjDr0p5{@*%98!Q*;&u3hRVkI#w@vtHo=;Sn-L`mFP@W;g(1t(Kcx>!<AO1965KC?X*va0f2pN-q_{1Xa^;SSFF&!N6;@*iGW<}end?PmK_9}D`x$PUgUvBSRys)KcKBbQ*ilwU0xkHXo=2D_Xam0_A8|D(k*W0rbL!0Nx!6WZa6EF<(j!=0=9*A?pO7NHO}OK-rjO{i#=wvm`3i{Hx2N{>ISXEH;i$l+)l&&Y+v=eb#E;@41U19C1~6FGDVO{`9KFn+<17N$X2j5BE=>AFiz4*E2T(k*aCINxZ?Su1kFbZy$>~;y-qmUXf_A_oN^>IljQz}ykl0z%E*6MLXWv|WpXR(ps38rp~uPUXw1AY3FrDfg&l*bvo$x=9&O8N&@d2q{Lr|R#2}Xw{QA;#K@rBsq50AE@tg4QX8@cU<+rvzTR4JAj_qyzfj=+B&h@7`y+Ys~$Gi;+A;NuWmNhkT7w*~ssBbLF8`34Bgpwpxc3=}WwHJnnVqWlb0jZ?&?YqV6c&*H1-4th^e-jyu`6XEj@rZOts7uYBs~=|58wQC^6e_}E0#RL52bdn-0{W(sn4lV>o<j_#?bS^LhF^C~@roY8W({XUFRcP@Ya-5Wl&`x2mbgpdJgX}w8L-uWHpfBSz1&c&%1huTykGrb_HgrD?em1EizJm~m@MJZNVf>6s4-TmJBhA+lrkFGk9eLK?^h9}>gVS$x6G`vr$gZU39C_A)%nen?eqQieM}P(*s3Lb9-@>4R*t&@ilxlDy!AZ{7)wz<Kdk>;WW6}x#AfI0!4-1_kbg~cb_{Kzzj=uM-;(ic<fs_zmUWHX0`xPWX_N_U8O7Jcj?L+esR=5^Q*+CSQZ@EBaiqqPi-!y-ajg;A!zXZ>bDcBUJg_Ge2Hpa^RNhqk>gq+YIJRn|DfnWf<Z5JWr^S&~9=lpgd%ZfK!5F(Me~DWt43p)F=pjz{9ZobANDwmwo&%X$M2{NB)6^rTHbimNwa{fHSp2bNSBo?hx{)T90yfdr?48AP(J(5v1nqv;^$XhQeUVsz`c|7wLIxLnH3mgqdSz*CL%lU3Ld(e03s25M{>(<#LHw90`QfrlXEbRzUxA}2_}I>S_}W@C_uy{3@UR9he@W!BVTdw7h<M!1QfOmPeB~GPpAn4|=HP*)P@MtQOo5NEm>)5OfBs$>+;s!zf%>&rjWi4qJU74B8k>RPUQhVii0T64KA$5Iyks1PM`2Jd!0XB{W4~wlTqnq{)h*#0nR|$^WI(iQZ6}J4_1xbt7C{Ab1s(|tM*|$AYS{5+6rY~=07CXoC!Z(<A9SRIh3d(V!n*FnRWJxu3ne1BTbC)&#1Nu^P08G`O%y`gI5G2R4o19kmPn8*ro^&YDNcPnnihTA#h%9{y%_;$An`A#zCdInZ10oI{|(aTYJ*PGKW1&=*c9kSXp&X)s|t4+liBfF)jw;ET1A2^Dqex1no3@nV%8nnBF4{hwyMyN(Juw8%Ch_N`D5Ev=_fp-FVb7Y)D2e@RK>9@#yj{w-b`yPDT(lTS^;$Ex_b!jaG91unc7fuJ81djF4@wrp=ew(N>3owt4W{YoP#PKjnKTgT1rEH0Cr35EBc@Si7ZuD60>rY%Uw+dUGXfW%QF~Rln&p^<tZ<&`QVwE+d-_>QZy}D{E=8PYi*@M*X)O!ctfN(wdeZ2jlIuJ07Dk!!gi1D%x=~O|Mx{mcwkTuss-807G;IfXD(Ne|EuB(35nX}q=(HSE@Hk-{`_0Wa`)V!oa}bHHSi(Q%U~})P3Bqgp-<06Jx~c+Qlp0Z!sHc7MO^tG7_eRJRoSd=*f>uv1kSd)mt*~i4<8(c^+z5sX+(*hCBLD;Ym%^Cx=jr>bVea!ks<P6^@sP@Xr~^qrK^#jE_xZG^JBs6(kpyVnM%Bw?Wk1aDqiOKSh8@sEQ|z&%xIR-!=Fl^=8KtixDUaJ<~s$|3TpHaA(EgxkBwp?QadFdgGf5YzQDD{3G*lo-U7D7ydr~sF2qIUSTMo>U6#}kX1!r(y*T^IJmc&=8ry^?ZIu`TzLm$*2db32e^5TC#vr3+G2I<h<&lV&r{+S=*7!p$((b#VrfAWA*bnR<qo1UkkO-sRe>6S;8E^OGX(?PEz3qVKCrG^@?G(&lkS-qXYhc<`@I(R>J<SU^wA{s1?8}V&^>U5fvb10$(BhF1I`w}CyM`nrR-%0+hdRK)2YGm~U=aeU4lJA^RebGyImjZ4!2z_Zk#C%S#EQe^QEzj{f+&Z+DK2kVJ46AO9hE(4)#CM>&Y?(m@Kee}9m9NB1N*<ZjR;nD_~NWMi*b>L$v_C|3z8ntt;vS4AwQNKPQoIC;(`ZSIkEueU5H5-`r(X=z`S0s_MwagUMs5SY->OZK@9};hG*_uKl8G7&`<~xIi&!G&=QW@S-y$I)gzoFhUM4&a1=l!!~xomCPt%qvCyR{1=sBFq%yNmlVF_M%OXR{q*PP*84(KE@$b`>v160SL=oJX(^6`c@rfjL5MnZ-$-DA2U>_`^NJ)b{??#s4gFgiC4djS=tv|5N9%f~s8NBFs7OwD)T)T8)&GO+I{#DH?xqDN{$^J(?_ja!_VXM@^0FyIgg<7~d*^wNo5McN^=tOKjhP<F(dYIMLp8?pUfMFf;pKK_n{irh;Rgp^3;dOzK3)&GZr-pjJ7vXrJ<HE)1fa|pt{=T>^GqDmExGni&9YM?@P%7W?!GO0=<`B9i!&YN`{q||h2K9V<g=am)=ze_v80L!>fW+#zEm=$<s3nV`i?ud6_Q9bcgmV{0Mh}c3_#D%Qu7*HJwc_a44aG2y?hz5-V!k_@I}M)7H`s<1Wzd0afLYi>-u>>fama~%V8U8Zv1f4e1^t4?>uU9%f`zTZjXn<C?An|Oe4GJ@@=tS`8dz1%*u3oXT}I<#H%austhfiO`EAZ1Uwi6rvhbQzN}ERC0r(qv1uKG(qiRk9Hf~NEROjH4%9jQV$FR-w+B#HPk>WC-Trq@Ypjf)z9c7>t3AIvTXNZLoYa|Kc8#T11+5WSja7zL-lk@Ah*-X}_Jl+akiR<!XaE=iMwmk$L;g)BWj)ju1SvY5J4wOoQ$$+`p`14yBWAFz<WWxnAk|cJt2F+|d#M{IX8wPKuBll*aF-~J?y8!`p1ruXU^!Zg`0QmvT_FB?Czukk7^bA%9q@y$0^C&`+|GrhY0V53zPE|z~En*Bi5IrF<o~~^pQsg$qXlHRsd5mhCqy6sTjTB&6P&x%ac`RUlNe)SrzSX~ka>P5tYY2?X2NbI~$};eg)vivOw^N2I-6U;Xq8i)AQRRW+<LPJ<D@EVT)={VlNu~e`=5dJLm#VtJxAlfx<=hr&wBg<)^ghi_59-)i+@^HkodoV?BQB!%2AfYF%VRXTgdX3_>HFJ+CZ07ktcq?4wKxd!@E}v|R$jbrz5zGO0w19hJJij6#Pl?3Q+7!0^d|Hs=VU+i2~LzrO&4)17s8%%U1oZ-t$&8y?PHc~2-$v?j_wx?O{UjGMD0pKol7@X@d9asoJrkcaN?hXsJ3}5Ep4PGDf~3j80Wa=;Yy?crWqnN@$W+H8`rQ!-#C;(c=i+{0@#18PD_Bqtr^3``&oZ1E+R|Z3NC$n2rxqGDRf_`w3`CPTjKr>H?a9hRow3o{ZKMDmhQBoInB%DP<K)sAy#v@F+pegioG{2I^q7X%{vc@5BBUV+R9+-n`maWqu0U=K^GYf1V>;L^VkGTbIgT(0%`?XGw{Gn4J>|Yh$!38xE4Ob5>^89I^%VKs!8`&&Qx~Av95=1JP%A1-eA7KsBC%=Nd%xl1n3D%DNY!Q1_iDNV%Aa+L6LC5?j@M-0WpD2y7y-ObGaYRMzzZ4J&#3%47{;={R|Wnd3|2e)A<GJa^TZl&^0H8{;<aL$nTtrmS>t&d)=IjunvXpL!bqkSUbrwB{?k|%u+WFChsF5)&>O<&3ZkMDY&mN$8>5;mzlbjmLS&xwZmBN-kiTWih)Jv2b(lBcue=#j&NY0ANRiUSmF1BV_dB;BN1zJ-!Vc0zxiOPRAzpx;trTILo|{WJpjMfTZ#-Jqw_&UhXjpQ)wL`E#T*M&W1=V#B}+6wpW^KFPac<&c$0LwY@HJ8rqYk-?C8=18X%mOgV=UohHMm##O%(Kk1zMh5}}80cLhiQTHJs)DBy1O9wpFN0djfhCw8wcD$$p<WCrBPl{FA=C??={S~7p4Xhbh=sk8)k=!j!el^@b1is5nGa;L!t%tkVp=vo`e%yU(VVB<vg#En&Jh4PfHBOr=Fcc0DwVv3u6!kx-r0eiR0It@?^JsNZLv8j)dDcBlT$dHa)AwD)vT!W63a~?U8Eut3tf(Tay8L@c_7ks8dSYBkdvOw?9w%Dr?(F;J4rs)udm~mPID3lPe+}m%PxU7fJG73OBie&h^#mm-UV@H#M1EZVhC3v_<l>H&=&-E+3^jBQ$YuONq*Erfqhv(lifW^F>3d2pw7=?W7l{HXUv9UB>)7j!;&I}DiNL@^OKg!g7;G!nW9@Qe?3m2&<V2XHyOV*$vR29cj070{qpdk$W0)kRH0R``oFb8lUk#$m63ev@`W{zYss?<<w!I)YuZP`(iQ?MGG4`!LMpYw>|CK+CkTwK#jL{RcNgutbFS~`flMH*b)B<CP*g-=r-HR`ld8{R{CrHw^yHvHx?5*j}kwNz7a;-W|Gc6>TMr7&XfNT*ZT0A7fisgHrP90rm_Un$dMd^oR{lj4#+i{0%G{5JhefSq<kUU~$bgEsfd!F-O#Y5XUZ@*V>v5|U|WzyGUvb&9z_x=3~o7I&PK28N?S>q}$6OLwG_gph-pOcsXpsw!^Y^7nx75y$Q8j@;CQMZiLE7w{z55(2{pN_}W#fMofxjkkW;zYabF47QoBK`e?Zx|8dd;cw~1(3Fz0zt4dr*;L}wd}?q)E^M?T7J-Gk^{NM)a)$oinzuaoGZ%f^lVA**+T39#5EuNlW06EVD}*g@az1#bpY$B5ta^^711L%qp)U`?_%n!WLR_X<rUSlyFP-ncU=D)$2gmB`6n2xPOMX${@4iFc(%>6qr~nQh`Gwfb%FUtO%Nk<^T@z*@A-04y1`9j!*e!X88^hrtU*jV2u@*LeV8%h1^6vYiKCAqHPY^p622fSftul9#`dx7^{d^=$XlUAUSc)ae*Sx!Ll_K`eqrmu-f#U@#PhDO3yQhBG--1R)th0iY);Op*vp1N!wT`*b{2$EU1com~Njz=o7z;Xcv9#Lcg1r5QsVg6z!Gd$zj-MroxIEdi$-?gw6*$gq)n(W}$146-=v{?%TLpH?d7}<j^@`}8(g;?}bYUwchBUheeLGhoyXcL;Pjaricj7XSs@JHnCfF=DU|SnB2&v)*Q^{3q#i1~R?j4rl8QF{=pxU8j8gPAmM?88c7^YV1+J#@IyAtI0j)|lajaS~LZ)m+3uy&swjUCdprZ){#%Y94$lQ`X9S4ts?7i7XPt8f7*a?JL<JJhi(E<6yC7pxQW73U_FKCQtgam<|YRDLJxjc2pU6g^lfD{}-dFte>=ak?0twx4{ks4b25XtPIa8iDHDb@UsLgIoo7qw17)B10;~m8Vs>j@P>mfi!p?h9BlD6^|Sg{SgZ(V|~{VU%MSB{j+Tg8dXy}<jRG#bVuN|ryeVbY2;;T3;iWVgp?F01B%Xibx&2U*1sBND%xW`eIatY32sImPlqp1oUpa!_*CUd7PJR$plmTjU7>Za=6o|Y4q%LhLcPIw%LpU=OySL18GTbbk`4SKi>&Or`eWE3hdjZ887tD={xb!>Xuvq-{4X*aA}0{sOZt{7krQ6Qr^u~2UR@8+5jnStd&yHd`LA10b1!AfWXkhSK$PpJh}E~RB_P<Wka&(8(cw&P6?^B5ek$AYcksmc<EHLkP?p5gVg$19OKeo>TL}SUy#<vU)>{$fJbEjo1sQpENEc6g(haW@*^|kS5suC$U!D6lVukh@8uo#J5)X<n?vrF&ih$~!ydf15AVNC9^~bT<{YKrNGt$-3VKQPufzEGbg5^b-h-0O|k`48K6i5WZ(NI)L{45{<exIEFff2n~At2Ey(Z2y~=pwD*2tsM)vA<{69=&neBCX&{vQ}+A7t(cA%){%kF0m=DllOX@X__wZLK>e*9ia5W4ZI2<<e~uabfcotXPtNHBaq^k1V9JCj86c@P_G=p1E>pUbjP3za*%(W`0=kwmi&0}cyNIkC;m`jDuYzb6F9(D!v~`#%_ADd%YUb{CJsq017M%C6SPdZxD8p;yRtm>j=Q`p=gqX<3b`Q2O?7rWI;oaf0Egww(Qpz9e%SEOQLZh=kaS6!C-;D{C_MiTWN1lL+yIZ|_4gs-$Mq{|LsqmAKRU>>v<Q*Ju51F8aa0JH8|Z=LJ4|-~N;c}jWZua?RyuEV)traep;H@ltpZ<%B+47zM#YinM^$2%CDB?Ac_oH28-Qp^4=cw-wB8Mv(d>vtA*L2IVd4+kgyUOG2iXo-Fkw8;^TC%CM3_U9v3TDPX-UW9qCQb}4Ec_of<cgnvTju<&IT;sC^8dS1H0o^oQKh6_|3*N^76w+{VDWq8r?DM0qv8%dBmpkTnsRFb2DI}>_RJFYh@}%=PxGFjel!J<$}g`XLM$=K`R?PMl1Fa8p{O5AmhG(V{*j&ArosSf+#T3`Lld@o$QE!7KPb!P5-+TGhM%ywU>>$ek0&2!QIoZZsn4Jog{ZlSs!ZB(Kc-pl|lXuV)VABv(QNg2VtkNW41*BWQX<29gw7&Y^@awO!9`rQpU|(iOv0mOk&AUR1IpSK~DCcn1$TNm3x52)+=(kHm_QX)1Aj`U}Fj`fuiFKkA_@}iNMR!cWIt|0*V*I6y0td5@|<rIb1~uXl35Pjd#qqbuqyfYxz_(=#1lb0>X>)_n2J<{Ex41^yye_2*^s>=#h>UKjgZHH-*Hjg2tm#_6$p^_q-x1h5~406=0o5Fgm5F*m8VH4FBgvecG^)1*HEax3<Rl3Y)(^620Lwa;UBgMUW1A9FAabIrVyOAiJ#Tc2SX)dC)&FiZ6byMY&od^Y`d4a%&3eus_oerV$X`v9@jLtOCSKh?$VU1t5kpQ%Put!Vx;fw{Q_O<Af5f6tGhORvCQcoghtAJW@dxJec96{_TliuLh}Sz=6zURt0P;!!w&VDfrH@XlNA0X%MlVlX1?Q7{wPDjyQ^MXS8W#p3G2Js`UO%(I8WdW&_C7U;JX}#KuL#%oVh0Dqex63rt7}3PZ##HIiF5bvG3Me=~;rxnr@gsRmgT{^fR+?zJJ9oHaszu)+kC@P35MO_xRrvT7XXVp{u=?+@#)g7RP#<2B;Bi409D6bBgCHotZ~s?U^Hb{F^<qo({%Q&VdVVqx%f4m?*x4i!iC{@}(&r!pAnmkz49>1?Z;O<3z~a!v05WU&&GB!m;Pc3p&gG@8jC{{-^6eeOCC7{+*C@t!TF8tx=3nY^NxYlD&jbW8fxxU&kZCx$!x19?`-0S87kx0eC!djIT>FI4&Awl7It`p715dSZd2DyaFAz33vr-}v)BDP9>c`MgW{@eK?V;+(`yH+K3B1;`^nK*t;n2Qa%fX@2|BB=+5GW7AbIRlikT^Rt(UnW(*u-R@EW=a?xKt=8_0@#hD#)m|H^Skh|>$!jWR0$etJ=l5W4>zkE!%_j022?g?RmfJ$!nu#G0eLlE~YN7KU6)#417i+#Ec)KJUeQ=#HxBD(a(%iCFIpocuwW$>-3|l#wE6{}JtRUnpsOq!{w`QX_zD8j(Gu|J+9<08bhI%|bw5AkV3jp}poDp&h+qrCwDJpr|1R%;5wheuUX5U?3`uc)ztgyka=v*_W4pV6EcXB?#jOGhLHWbz9cWRhsKq-^G%aj4*g!o|GP+&;skOFFu(D$&oW0(J(PosV(Sq*gQm!Ih*yc`c+pUm+yijR<hVj4@4Wu8^pR$^KyLI^@0r+4q*1LZBRnwY9)0Y3*tFo?BByKb9ED>ot%Az<YdQkF8@!;c!R&Yk-2TmhyqqPS}PSkm$T8kB>?#%Oq$UjTH04F$xa9n{uw$m#yDasZUN&qyP7J~)Uj`Cp_2nocIZ6pF+&UQu^59d{oRZb)5LsTTor_aVXJBPdDd)gBC22o%Y&^HR4+Yq-HFc0W?IECyyV9Wx=Ox}nugvxHl|3Z#1i&Q5^xE=_V-8vQV=_R&)vt$3I{V{QQlDq`UMF<<X?*R+ifcudD-BBkPRry-0J*d%BFy~~jztxOmDvq@`oV9Hh!!x&Mf`Y?Mg+DAHs{*}W&q9P05XN{7y#xH>$TR*V38g@M;%WC(>d=_EC)lWa^r`)6)Ib~lo>r9>$<|)M63DB$g=NaZT0n-uw1EUl;jT9PQb26rbU;}g9l0_Skq)?%UN)=&l-@%#=^j2YFBMkvPr%56n8zk_jbYQ&+?imNJ%ZWYIT6SmtVxXdgCtRWgPyYyREa|j5+<sl`$4ick6FG<qPD)Wl^)#%H2sGHOa7fV0AbXhobZNv6TnICOR#{SYcB6(YfGTw+;`IE8G7f?`a?W;=)xbo=Yvs)B1gLvRjDqDSddbhpm^6agntJ2rX$+=hS&^1drzqTPCtyn%e*jc!@U4yw>P1nKg&EDkmF4H)&3MTSCRqR^Sm!?G_{GphkIE&dRVafvZK0{_amI~dg+nY@BUh`ZiA9w^s`QZFM2s&Zxk;HbxKphO;M;%R4I`882rvW*a1QF@3(zfmf@hB;Oq{KkW5!ZBQ6T!KwGp+S76D2@t3>ZPyce@sG3KnNo_K#&C%XIf-ZDd$1rQeyOFM|zP?gPV?un`582cl2@+ypVGgN~0lkG^D!%u@aA?Y)=Z%ek`>oCWGmX1IN7^}^99KnW#jL~~DUO_ByP_v>1j>r$t^%>M|1{1$ZvIAmsHa~48SI>Zmdc{#!4o-+;J(O2J#`S*b0Hyn^B-Gc-5<(;*om_0>7C=v0m_|1zZ)SZg5)1?BhO$|ny77Z)cZ)-~m()^sf)fCmsK}r$Nz^aXkerSE+9yw?0DxAu##cf7Sad8NS+|bD`<;Ofr|FuSQ`4+8>>sD1bvV_M@$}^RL138_eA{(A!#EQ$Dax0rfLP5e!_Df;Z#a49Ghl{145Ni8aNJB2XeuH%G|K^+vHTw_u<TA71AIG<IMbev(vJspR(e^7qy`^~7-@HRMMUCS^$>18V`pb)+CMlK{Q=bh`2pRmSy449Fx|-M0YF1FjN7bkmW?Bm5VZkdv4-)S4hCS)l@N0+l}x40g-1y)<Ur^nA+mAr9qpl`V{Te=Q5ORQr!lA5z(JuQ;?(g)ehru9lP~hRUHJaq^@9((*w5wu?!s<{{~mn(u&u}4cOfVDzTvhz+>I^evXs!Dds0S+mTu)YjZQ|W@D48iGWf%OGCFp=4@&tTAG?pwwR{-kg7>>LbP_)J3(iG%FQt2fa}V1y!1$!QlOEqi2j%;R!EtdqCdP)RhK(>(DUn8XRTpk4TL9t#(%?fqHqF-b(58G0cp4aI(;9_D6B#`KQB;hLr1Jp)&B)}oIatTf<3N=@4?rBxMWI~Hm@@Ua*kGpAL|s?*Vj7dLslm~~F4p06Xy?+)q!()v2Tu;A6H<&3iIN~#Wy&pMl4b_0Koq5*Y68&AIl7d-S=gG>D{R~6<V*{vx+a}@SvZys^*(y{M&tb0v6Icx6~~jk@9G28K~12%q7)?|&8acEHuSWRaS>6{s3zpWf`M8kiUS9vi7_{`Lv1<$IwDO3g7xJ7<YGpwjR;acS1Ju)#evlxC<q<)YE^SWd=JXoX2rsmo24t2M}UB-CDQuGMhWty;?v@ZRHZp5xJNa@L;?|~R3dq!LKQ~Hd|*&s5XQWJp|Qoj=_3Ua2}xrpSul<Om7Z8>V{*!5A{;UfGo#w*p&{lGpt8`Iq3R@~!+!Tx_PglhvwQJD$d8|&zlJf&2&KDyes{1R%J(bTC5-=Y`9;YO<#YF%d%siY-5m2iH~YVj{*NE8Z~M^$_Sl@?-^Km+{QODg$NT!RD~!;glkmO6@3!3U9BffG|8tUIgs(+!(4C8rJ@&VCD7E2!_r`VK<rw*SM&xc#c_YJBc5h2j2|q4BZ?8QFqNje}=0{vtg2+5TU@k<~r1GX^S~!v2wkpdgcEf5$U=%amCMjF0xiFbN9RM^H*{t6-`*{*4nx7W8p;+nY3iA&L2ZMropp}h=EsX$^V$W5>Qc*NUJKJ)QNJ<^(cDeoip!??@nGH->96-=;;K8C_jL*;Gd;gZO`#F^A{ajqx57ouj((!u{MuzopV01Xx6oS>1QuPEd7=XFSlTvz9G}>ai%RC~>8^gwweY2AG^$Q@hB?3oy>g^nb`8DyK8qq`Z_5ae3lhA~lD%1C#W6Iz@N1NtG6Pi2-ZQeV=o6k<tz4y)^^nV{6d?GfHT$LtpGgV<`oB(Jfs-Op$WD2pehE0l<u}XkvdKPlUQ%#s`AL~7`ne!6^@3KAM;B1&$^oI=!48>+#WDGdp2wkp=wWVV{uw3hdiZ(BfP^>aQLhy;Nz`X)jRKWeLbIc#%p2xHA<37&)d4G(}>k_h?-7kdSjQMx}nql(=!si_iN3!EjbnEfmUGjSFy`eW;yqWo3yGupI`-sKx#&)Nm;JGe&@q_r{4tw_PN5}4$`CYu%bhSie*RSA7mY(PvUw#C9d5L()5cK?V>4(oX^K0n1bB4`cp&)q+0=0C#?wv92|N7_HU8M8n;(ARM9Y2ye4MG3jPX1rse_YFl9|8L{D8#*7Jnr&lj=s?=Dk>T(8g{!qVj|+)KXR7yk#AqGM0D5+3REVO!DJ{ny#G8A1RX|p{1`H`$G4Z)!T=`1fkEVX#YBW%fy=Z6%f(DY-a<@7-ZkuH0)wGoAdr!eh`?MVFc6oF0tw6|0zqUUC>9iW2$As71PsL6?r?-4&+TwzDAX-xdEn><W#CdtBy+pX$mgT+>{OsXA#^82g<|v#%u7Q9fr*L+#teeNBI04en+hgH@|32M5H$F}0O3rFM+2Q891PG!!I2~E_Yb9W0vC#jeQz1MeJf)_3HQ3~f6hVpQNbc}k+AHQE;{M*`7R)cSa1~(kqz*=!g5^5I5;>8v(DcT7qmkGDz*aq10`~aPDzD^wjT+j0S6#hSqUUk*r}wNX`jhQ;v&=`O^$>BM{}3ZE|>&^BT_nLd_pol3Z?@$o~oS*K+|Cg$cKlgH$VXp5C!@8&<~I1(UFMU?}hbkMz+_n-)Ap6$Bnk?$XM$})s>GUR1->jvw&Eo610lEH|pdTC262OI1BUIovW%JMw(dgj7%94Wo=b|(;HO}7;#qS0VSOjQd)k+m2MLXd(|X`rt79*-LaY$C)>1C)NHd9TQ`;;3y17YmdW&D&U>Xo@a#}{&ki<oUT*ti3Ax)}dXyYD*apXfhH6YG+!fKZHk?h1q$FkRU_(`?iRSDOZ8RVR-JxDws`aECqSt7SMv+0wkue4z>YHaAk5as-&)wMho3d`mQ+LWmsJoPeGDRFKW09G{mc{g0CQi4G&CF>tUrgqfWh*AmD_c}uPpq##LM7(@x~|n0KxyVcUQ}eV)pcDFpKMx{G1t{ZfPRxm_{Qg+LYPXJgn}b<IjJaO;>;O|FiyzCVI}IMOtpX+nbby`owNl|+B{*}VND4kb0g)i>jFtMgwlYZT;oZaFveJPlt{EHnoOaTN>jpx$L%zECZ;OLLjy_^DHUlYWm=kG4jQ=Dz~RzFlO`&aBu+1(iZ6m8v!Evo1p|SQ>99Zns=Dz61XM&sV|2-&I1?8b2*y;hO9hmmsC4#9N+JRR1tim97$hE%h(scRGz_CGtbWu&%TY*=1C;<R6qTY$h+{P4i~$4)24qA=5(ESa7#iA)<DOKiZ~fJ5(Ap1-jmYJ}&2e(W<-J&w2GmFbin~H$iz`wk;lQFYhH#OL02n5=bZxs%Y5aSG4s-CHIZ@xstcNEp7d_ajf&Sz~OGkTRFUs99WBq^&Ld`0(3*r~`=TEgym*%U*2e`$qc?flf(W`_Q$r?N*NC=xyp=p(ITu&P0AZS2C717Te^CH-8F9en{=;AT_JMwmE5v{Ze3*#GFBnhUj4&v|0&gJzP$gfVYh2VN>q_ptprNtyc(Z6%fR7igTabgP&hE&ren2q?37D22V5vHD*;`;5lkh@o}$SQ=M;<jsKyEj<SvQ;hF*|t-&;mq80m#F?ynnRC3piKoH(Ic`zFC}u~)&YG_q$5jZuufh&6_CC(tUGsutM^u?X#-IwKpqFQu4dbt^s!MS6sxsYnj#>OCy0iDdr~44<JVvB=q%-GaCQrFj7MV6QqMaxf+rlQF_6!jEGGooxCtR*xaEO*&m*s|V|}hd6g@tSVGwlYq;+IVT$x*6B4KRYC;+y<&H|Y%+Br!3Cri`*fXW)Kvm7P?I!l#(m@>>CO}Ri!tU@w>lS0#&2jSgZpaA&)A+GDW;j*%rkUM4#&RfE%GBa`}HGKq5k~0MVBNgRd2{L&7yDHSV>EQV%(K3FBLJyyJ%2JSII-xGQEM>^6h_Y3q414bns3kusNO5_7GLT@57erF#@5v}6cO8jxt7Di6=BDKNj{(maCP01&{Q`0o?G>#Yaw`vD+JMh`8MU_^kw6-E5)EX4ROXR@A_Bv+Div6C2fWKVSfv=zeK5&=`bMDruy#xnS}e5fS|DaBxu0pBucaP)_G7l1X#=<LST*wG+^6luEpjJjmGiv(1%OLOzK+^t03XwcsFNW4i~$_d!v`t&STiQ!-?bXii8<3R2CaDaTN6G18j3@=!YS^raM3kiYci6>nMnkVsFM3Y<b5P?M@LY@ZjlZbz>`1^(7<V6H5;~m1@22Bb|rgvt};J*5+6XTAV;@{W)PF!m(?Ba96*-?!x@sU2AQq2Tvc$L99dg@x-9qyKI3DzGExr`MuxH&4#GKPkDuUQMvB^=tUS`}S1CW{JIAGEw}7U|6z<$t7{?_ST3(>A|DE>>#1S~RwspW>6)=OvByUSfnN^7s@)=~kLNA^o^t%+|O|B(`i(P=9WT3Bc<x#U-N6=%yO?Sfee+X0kExy1aXunp<Fk68(=!|(sZVvO<KFXc4GPt)ZXa-o-lcsSTC;U={udzh!glnR!&Rr<a$aNCa#c(qQM9!f6@g{sriNY2RM$~Z<>-28xcOw}uT0v;kZVoL}+)bZ6fh%FNVLhNv0f0J9V0L}U600p5mwmucx2{iJ;IPGd^{%C=C{_c4hpM0rsMjw8TFfkZG*zg4G{Id%0_P5r#G}>)uBr1Yrt^g`^2GK?x{Ve=va9Bca|0D?v??vT5}8!U?Z`=j`zWrjtRj#R&m;(b!7OOIWnoc8$|2!VAUKuFsr#|R45mI~UkvVNY$bk>vX`pO{LNcKGJCTLD2Jxg0u$Bk@}_{FEwpcpox+gRMkoPqeb&WI(}ZWQ>)k0oByR_B3!t265yZ^=L(l=nV=qBhiwJu-<CU?cjFS5&(If)BU((oHP|kb{wO}C;HLR@@JO|O`--^Ij3>GfWH^cuu2RJKBsSaMEG(>Ni2R;R78u)G1gf4MDBu@r++*CgW{8+?KfKRQ>^Yn9=^Im4x?*!Kk%tEo<!r9oxoC)6`CF-IM`ZGh&yBARFj2b8257mPTd9b0~Z~|D<i@&t3fKe>OlO!((yF7hpK;{FaxKX~23Lgpx8zpFyTDc@!2Wa{oVtq@L0~N6zka3AWN;EkOG3q8Xa@q%N1!^2sT|m18qUV72ikE?bZTuMn_`+u<pr$t$zTpx!Pt0|y1?($0iQQwjt66NYN<gV>2U|R}tl`?VzT*Gf?#|tiVtX89L&DmiTtIJI3-PGEzAV@gmG>uILscZCepCSRA<j&7aAOE;5q3m~fdR@tgO7s;C%rcG2+u15MQqO`Ks4qG)^XH&*A#yevBlmx_8uNW9a;>>31$&Z#E~QxS~)GW3nMn9u*0Gin*S8kK7z0(P|t1hPF}2tZukXM<yz%bs9CaDe$%@XKDB*HCcA26LO5PXq17oA$r6Qfsr(A+6Bq2y_Z_oQl5&Roc*p&xDXW2_E{2_Qa<s~nxiu}ldzDbiG?r7zvon2HGKZ|R--=*~fPG4m`LfCc%0L74$>I$_TdGvvwxHa<P^`)@nmXpNe}vAQ155R0KsHE5KiPDqT#aAF_Aq51(#h#%nt<_P+LqjlI9e#Wu9gcLD1Y!G4?O@~zO+YKKVAFbVBnCOPk<0G>F9QZ`n$07rYhXK#gnl}Tum$tSCv_WXd$?#n26fG8@K@TQuE)GO#O4ERyqLF4~`z=(sVM#Cf?j`=s{w~62xr-Y8NEx8ulO8W6Ixx@r369xDA;%u36IL0)UnkV+<ON3_}!94>E2ob3wJJ?{b8f<Jsah9()RH@hpEjs$cj>G=ENhJM?0AXqv>JG%~a&M&d>2yl4i!N;C#qOz%FMo}X5hXyBppkY~a)kxfa5fGEJbS8`>tX9+_CMOc*eo!$EXn`lSjxDvb8IQ$k>#P#wjsGVhnq7^oj1{dzXn|$&jL!iWJM%`D7DO&+FuDA*lHU27Qr!1X~tt%~vTqW4dz_on3G9{8x@=GjefD%V}id8r^9vyB&06ampnVniN-DmH{Nq&eU)>2jgjf5`Cs6h}dXoG;Y&@Ar_i5#nQIXR<p#!J{-Qa%PL`ePd$Dp1nl1F(KWVt0fN+3Q9O7U(ic^^t_Wm8h&&ujruKB)Qb4JoBdwFz87}W&4F^07?zqe$bZt9)E$N0*w;hyq^E^hL$JuAE6VkG5g(^IH@bD=HEZw9RpS18wM$Uo`zjC4nXE~jPP2-c^h8Es+k&4G*nrFb%_8VK1&zuK=uAKf!ag5@n({F2X}md1O^iqXd^vC>!{y$b%M08a%w|GAjyuqbJ3uWewfH3#^ms$=z~dWg2RCok3a{<F`RJ$K#HpuTxV=y_?Vq=`jKIc-^acC#KBF&tnq?%Rab<NK8EV()CD~9Qb4PUk%nzEko_>-4r2rB;2JkFVSlwtpA1G?YK%*UXsIaiN6+N<yJho+BT5*ZnZ96=wXh(rxZf@@WU0URX#4!xR`k0H^}C=4aD!|g_egVvA_4K+oPvosYKpKb%=O-I^*Q?^DkZlXCoVsqHIBcC8}%E1Tpj1?2Vv32SGAq>$!ra2l^Adqj~DT44c=+%p402EA-;jgm2mB`o$=BKO&<31>c1QT{yG6z;cK@n{u~{!xfp0>*zQWRJ)uzyQf2iEt>=7vXOgtPNmS0Ic>;=FCxJpgL*(nc<UhLAN!3SP^v%3oaNgJ5y*cL5lMg)KEIxR3+CPxDc7*p|N_;nWC1dc05Ur+Kqu-HWDp?|iI^|wlVpU_T+dOfrTE&eA{jp>@{W&vZvZN*Z9j~%ujA`#?wz0+y+t+4ShMuZtnAf6X<3Q4L=@w-*7x89r%TG2HsgxK};!Q3!`a=LlgwD0xsSeT<{F6Zry<v7peJ4?!naL&NZHH}*5-ja8oITbU`}Eo*QupNJfAeLkQ^TledAPNh%)kO(k+qCZh1G8)bmu|Qh6{%|+Esv1H~DG2@Pja;iaqvybH9|7^!-PvMtAM}EvR%XU(AuW1)CHf72*JtZ{e^XI@`{P5{0aGV6UjV90_N_^Es`QNq~3%#J|;Sn#4i{oA*YKz(Y<I%OlqJZG5bMt5Ktoodlrcs-L6<doz>~cNA_cf6?-&Z<chDV~`vBhvEPHZQu8f8w5emom5v)_SNEfb$D=w%aaV82<WcyJhd5?1D@oY>ZA7r3yg!Z9CU=M@wA)sSO7DW5(|o3z<Uq7P#}eXJyV4E&JE!xbQ*EhoyZlKUax0-mA+79l)PkE>g4GU;u?=8<k{_&=h=-zooPU@v?I*}k`Iw{KgNE{lUVXS5WW@WGq5qRX_)N>%G(CNsZywUHx<yhY8brtJ@3{R7)^s*;Q`Z-=<y1Yke95yh11M)SjTa|JiYGRB6a5f-@IE=+h$jKq&HKMhz!okCRhQXxDwcSKqcq6PZPUbjWpV!N7U;cC4N-(_tH+h>V%WDRPXz!T-oZnP1hJ9t;I#XQzJlI%3YDyG^x>a09d$%62T&nt#J5dOpWV~X3@edEaK$e|BOCCP)+c=bOLhMEkj?tU?#|tD+Qjxci|($&<Qq;_w@eQ=b2EG`t#8yitZF2kBqn=L~9DWROdKg9k#oJ@Q%<db4F7@KV9B~;r^k&hS3fh$X=|jq;=gjQKg4z3Lfd~oEw35jLU~+iI|nyc)bbQ@X!vzlQwjE-YQp6Ut<xkZ^k5;C0!zC9A!XB&zN%R0`xahhWMppA>nTVgvEdmOcWUaZHFB0&nSm^Wi9!(ei!Bd_&l~FU+TF^fJv#ETbV4HL`sTZT!1s?p`FkYNyg9{7E-Kb2ySa6-J^3J0uEFT&sypzgqU@25u1O%Z6ZscPliZS044{O1nq;F92s1nM8ILKAnP*YWiO=S7c!C4p<+E4xn9wrooKqiW(xPq&yJQ1g@>8|&J*nxtwDwG^+j{~X~j4k%2*yg&EmI7k5p`pWGQ2bY}$gP`DY>FFYGM4IMMnZ&<oPaSLsKn%2coV`PFa5Isxks>zG(<NYV7>cg?vnP-OA(Z#rLLZR1C%J&(RcQU4Ov*ih_DVM(}ry}blw{<16fA4XwN?=wA%?u!{QZ6w`lP1BA2>*`UbQHCb{K`NbZx-Tx%>a`%zuc8N>XW;D}BH5HkHm`(D9`IeAl*_6|3nChBbfq@G$R~dpAxJ+8Q1IU(Cv1^NzIb=^g4t`rPS5<_CiqheRF>JgdQYu{X~2uJA&7j4o?M&!!S7j#r}hpI1Q@gFCEo`=gO{3mH@<s&eMYidT==75CgHjYa9B8CM=Plo>Pig<Ct2BynBCchVROA*1i~*0WBPhkM{tFN;z}&U-B|p+Ul6x9?AT3f2>Gp|L)s?MXpc_NGCQ44o@oI0cjj|wpKun~dAC45J4<jBAOdrrjG<?&0k0UZmRd2%j9#LhpD#$6u_N`-F}vA6Hy`<yj?EHG0=fHAtwuuQc4lLXSp~`H6sD_oXJ6Qh!pKV9t;pj)FBV*qFV?5`g<5FSGOyIHkUHTVNCIOi;im?R6ArSOt$?#Yfl9Cr+j2O>kD0RL2_j_a93~1B-+sSTP_98^or0hr3v^T3<8pd$0R~YzWw;&U|3L{zDp!asI!4XQZ{?5x1j1J_!r`(myP$4}`eoe&-BijFK_^iJ`QU6h6^D=U)+1o|p%C~Zpi}x@X|vQjTBE*%kD^v4%pgui(T&Q<yG=^blC70JN8D;&ZH#$kBHxd7r2vj!y)a-FSVywEZkPn-aU3GcjpN#kZ;{w`OJ-G64C4VfaY)q*pgXf68YOyFH{UBcv&r+e&Sk*G+VB3S5oc0VimW@3=t_>d+U(@=p=@P5{MfeOGHy6_E~BTl;u+LrkKn1h5o*pN!U}*8TmTtV5T1!3gz&iz$rt3m&Ai}LY}CIgSV;uf=Ag}RwI;aoG&u=@KQlU!{2euKW|?fB^FK*n`h9JR$GM<SLo-dDh}kZyBVbSdY*)i!00`8hAL@rw_$FewFHfNyN*Q^pm>IxGT#?VVz8cMjj%ak)3)k?7T=e}xKca{eN@_<$*TJO;BAhdqdG;ZdIDL>kXtjwX@QllLftr__<`^cpD7Jr}61mw5X4K>JpWDRez05qOIUuEO1ghFs_NvE3k!+Qs(I$JfR0$V@dh{XPsQZ+W+mfM6d&<RI33SGxgyB&Kd0KRL-h&lv%dc~>(TG$7qbAU>$bU>wMQU3>^=P9zU2F7FUuZ;h28kKv>5$5f_J&vqaOl8Q227hxKe<~a1<}t8`#}oDx7w2-O0xOF%rE>VyF|nrog4_w4R_}4u%zux)ok<f8eGGjAp)B8qwe_`P~Y1N++q?P(cCBrRs;Scz3gf5($2_d9K(}>(|~)GqSiwNo1TcKi(R7fnQE;c{SnT3BvPk~vxAtbd;8a|gg>Q)VDcIF4wcB<{G9D<pMGM471SM$yY-PE(s^!BOGDgh8NqfO*rBbN4Fl<6sCq}1{FW>Otm)atxZ9}?N<00m404zE+>*SkqW7wJz9cmRq(V>;cV{sX88cW1o%vE!{PtYa%EynH(cik@n@_S-;$BY0j^vLK<uQ;0S3H*>Z#l?5VLTjfu>hrh0~<3fO<B2}!4huI;}TydNs@SCNZ|3rO87FsuA)BYsin|OSdA5mz>0V-3mF@fV%d7;6?)=Nug_iCLMIxxC4qOp7=z#UXk#pu4)`1i#XV$Dykq-^qQN#~ijSa4(YRH_tgQu&auNH|wxyH!U42zWL5&SLK*<e|!~>y8ob5aU21e^0R_G}ChDXK~rrm-3n*a9gNZuHT_YGqM6Z<Y6%Wg3)d}SFGUPDuZcYKO~E2FoA1IWuD&nl#jz{s;NN4{osTrE!Agp27aya8EhczHeq+fYQ&wQEGOSDq3~JnNIPxl@v4I133rh`nN5lk~s{x?B-g7R#vZc$)vz;m_2VY2=3>lCUUDDctGEhG?Kn-4`*bbd-}~aWgZW$COgicqOajph)r(Fp)?YO-C=D)udWf=GzAI?WrE3@w$WuBl{KZ+c{J`d!UrE2Uqn1iW2RA>?qrc9T253d-?`-B`}gpypxJ8j<kytWnONsDGTD$Myjl(Vnk|7dO+-6*+HE<F$DcDeUj!u7#%VuL;+q}_L)KwUf8|~b16;lnvzRYN8Zv+4W7{&8<6K8wn-L$4$>U8270CmkPm7Y`DEd(9$2*-^oK>@lK^mN+65rZtlX6=BUr0C_{#<k-*$n0vN`n|u{oY1n+MS5iQ(z2*|OR0IOU5~{(LJFs+h0_Y^k8}X-2(N#n6`f1e~|^a?DQ=`wO55gBzTmz6WaB>f$M^IE`o71iHSAMC8IfdeLm1wI<i~oEc?2g+Cnz$2$rEAMtEQzlAFz|9rK_tWMRkzyq#0?3|%r&PJIFGjUmsoC{zU<Qp(3SyVA3DiEGr+lW{|lp3?l;nfU!8SfIqlF!*Dnezy!ZSWki;nmr;#3>F#pCJ*O*V{E!i@ZB9?QZff1%e7T5bRbby|f1vqSJ_DI?1?Wo*vy>+I4WCoJt55&<N|SV4b_o8FK%Looaz6l=d6Q+HB;RBOW1}{Ujcngu#(OPflmZCO~>F%^tpbqt2@Wuxxk~5^EK_qqoj##Jfxk0MBCjjN!y8p6>AKl4~Zs3misQ-Ok)|KRThTq9fWzI7_9w_+$%<?RGbuq~BdR$GB>1C_x+IJ@jP}1;qTb$|`tU8zv*JJy}hxuaAt9P4O4L?sJz=JlP(Sg5nu5sWSHaUI+*1k<%6J=r>lbwm#u|4XZ6CjMC9qU-SCz>3p*>P)O~?#Uri|$P^-!t7FWL{|5rp-C#>eD>L342X>Ryfqm0z;5z+!8Q|4wzJ2FPLdCfuyCw618&5`1sakOCVxX6XPz2GIYN9NM@{fLBcHcayV51s!muod=DGc`swm#T+D11DHGcwOz(MqgS!tp~NtgmR|W`JqiM^SMN8ASRK-EYsMh&^DK7LDz!n}nD$6NYII6}FKwSbzXV?fJ`V6fYsJA7Q_g9tnt-g8VLzp33(_faRh@3HJ%`Rfz_snZC)I!1Te#2)8cA_^g++kOY&HVHUoCTanYjes8k^^Iyj@%enSWSB!N>e9pW)Y)uGg*Mp6e2gkwCl7e&oQwe0@#79ED89P4i0ndv#;2MaqXwI`%Gc&P5w5;BgW&GFl7}%Ae3c1AExsydsD>#MHAcJ>FW!o>vloNUO%}Z<RK#$Qx9D#}k>-S#gNGd)@>>q4JVG3?y=Kwc8(H=kvVAp^ZAqMn_hp{Q)R=j&aWQ2+g6&uSVCIG=0wiER{Lj3@b&b8wH*PEFIDhu?PxgX+i6h`LegL8J+9hyPNG`dk0WpMGR+Kdm0YV>l)B$>4Ga-WeA<uQZv;l8QLj9{*Tjzf$kWZfRu1p17dSWoaG4{^k1Ohic`E4{6^`>#ZV1mD}npRX8u;}+y_Dgm0|kl<P-&G;IHrzmG)Oud-~)nCtD52A4v_s0sX^+(5@W#SB4*(W$lN^B-5w4|@}Hg6*IzV*Ks*MKFs9#CG6{ojJRP3fmQAGB_|*d5x!!PXTVYOu$69I<&+z-qf$UN#2U;B-UAb{)6~{f`Aa<yN8+MG_RlGk&;heX_#jhztUBj+YD*r0uv@C!)IM`E~?iTv-8KPFz$Dx;nbNaOB*D_C-XE-@-faWZ$Ouvj&{83WMpPrX&zyq^%95pt+not3OuqJ$Nw+5w@b*_V9m^?4?m3^}Gv8nX~uYiYP_y`xV|40}U@LvMLm|tEC=EK?C6o7!DcXyZ(<;{!k?xw%Ye&_FATh);o@mbB&9T1u9EgB$&m1gL@RSOEd>P@!~tTBE$`Cuywrv{622zH(f7p!D_uhkZ4Y=h31XJB04?&g4usxn;D(r><0`O#*xBSQA|2I@6|3bzuWER+SvGB42Tw-0|8X1ku~&YkISks?y0!tVHWnPHzyci(q+<plZa@K7a+N?azneR7;?lAwwHLQCCaF`6&4<bai)tbkXqq|rCtV!L#4j+;C`3y&f}Ktf!(`E6~(`!4_c>=t8A+qr!zPbNKICI$CD|*&l)#20}HAk?{L8p^+ENmmXf}YF*U6Qo)~dcfr*ti8`kyRDwHOHARqO3vOE2}5zJ{5+@=KtTzE~Z6s!`DTB6Gw&%xxaTSZKh$<fe500*3@pQFEY3?LLxa3VNGMOI8uvo{uG#zm5YoQ2>xsYyj?qMJ<)B3@xe_l5M$b{KVc)2c2Q<XeENxu;P>e^NH}4;H(WR=aFDh)4wpwteQJK9Y*>kRO^ICr8_$7p1!&c6ynTl!sk=03-y1;<}mpR8LQz(qMTs@&hxE3%axxo`v;1K;$&m@G|Nh2|N~{7)ejo4}`oYg^fu?^9rxpGNv{gnB42Iy1y&^>3tesyGYrhR?g!y&k&FJaOH26KDmEA_|)zrpbFtmg2&$=PX1{8d;qCZM6G)zg|ZDmSyyD^p35k2x-B75w_P$mGV*p1SV4czi&eo!RFK)&87E4o9Gy|MjWlPCdsf{Yn~cE~Np(6iK4&2#AB9oC2;!5AOdb!DVEl+5R-#aJ-1jWDj8XVFIO6UF9`pB6V(atoLjkPT1pEo-%OV*#glpmj&5t;Jaexp`Gr(wwvkqP~8CG63$CLdq;Z$ovpiZXrt5w_LbO@rpu3$tmFyW6}^IV$J?`$@IKwR{BEF{)Er&)lwXO-^bB{>zcSa4|ig#E@rf1O;bUT_8O>-atTb4?*K#xKEy?<<~m7)LJ&4bbe!y6R<LUsE@m+*1<^G3PFi_|B8|6y2*cIjLYstCP`lt@dpXFHTN#E`#=pn&Gu@8wZB;9!--Ai}%W`6c9Wy=#^sxJGvSVlFM`kmUDGb0#0?wp7mm9@i8f2r_)bW&~e6YuvmW3eJ#s`E)w}e4@iaN-;;rC@XYtP2<V3xTQ<=lp@`F79u#2f`fTLDFJA<wH8midqK|~L<Q*qeuo>GL^;Y7ZAa0;FuI2MEO|5kq6Rp`CULQq!Bt$U(lYs{Ul<cq5fud(<URdRP=m)?z+G`>JgqdYbDaVwIF$&FY!pg&x{8_%dR7hG-gCXM#>4uvxsVbl)_WuWDCF~zYS(LS-i%5PMHvjRqbX9Po(eU^RKGRFh!DBacISCZM)+E^X#7;f-?;>kYJh5{pOqDuLCI%a2c;@k~<gGVq`mu`g1seF3E<cmYxu~)s{({nS5=B7VC>7;uG#fMCJTYxNQ1tL~1M9HlDE{aA<zYw{E=<*~J<ccz3vKNjJF5V`$ty!;ePrJKaOzZPr@@1o!*(HSW@}{UZil$V&2P9@P*f}2^>_pjWsi*b6)5US$R$*uAi?U<?FH6r2mMvF3DM;T(na<WCnMA?I+CD!r*;(lH_r+MlyvJ6A4iU`=6+4H1#qRvK~EGgoJk-|=y#GYAJz*;j$%b!CR7qGIgkuippOT%uN>4A2l1Q(AP$bR@S#`pF!`QMHj^LI9ZgmW97-bhBZ^0DiISK@N~(MI5q+Sclm$wR*l;eh(`Yy@z)c)1e<7N#n`!)sZs{%P5uUC!eJ53SL8dZD`Ep{By6iFmB+eJ^5svw%Vl-~#F*5xsA@$V8c7mMkh2$wS3Zw?gTpnMg=8W5H+>78}5||1?G(ROWiY2xJDzb073ISsLwFeT8fKOhlv@>A7%w5`G2T?$cZm`}%v=WZ@LU4JOknp54-i5W`xcFcD_RaPO<taym*>YV^CzCBy7~I#$!}lW<^7Mm%<bEaFV|WVc)`;#9Ed?>13Sjq@+0)V~CVA)1<6mq)3hA^{2|bc-AP+g&npu=izaY;@xu@k~bvTMka;-E)Kx&-PwuuL3Iq;d-rol4?*N5;0NEm(O15+dyHlIh7qpZA8kLy4n<qluPD(7L*<{t2t0dC}2%Dh2~rcs&+CVd=m*z9--QuxSHbfdU(0H97q0<@@??t<q52c0I0fEwU*D5h$RjS|g0l1OQWiYm#*HGaSx#XK1ZFHK;(3Hjw2Vf{4heU33s%`u&`tdYrp%J|A8G*3!tI321i=#7v2;E)CZJc!GEA_&CGiM$_gPIXeJWWk|SpWV@IaK7joVfZ%l75r~7;c=&<zk;cGUI5h-SZpcsho>g|TV*-n>U$2{bf3D925JPgSTW|^Q}eZgX6T^td8d70KK2{snNi1!2jWz`XcgW0FT|24rq$@k+d7|*K$g^Sx7Dh33Ab07qH8Lph)_=nVdOt0M9Ga6?pBzpyceC8Seb-J<rjBKH&}S4nY;sN;tI=on!}zZZy*L;*!4>i0$6oBYNV>=oOWI+clB%pbURaA*fyf5`f)6Xx#I)dM?<r)0QG9rNoh&&d9m2L&~dbufPu`<6>~2!((Gp$jEy<SD4%Wc?ANe)j0DnGAWRUD3;f2U=gnIvV6<Q7YQ9}=S@C_&q(S;=N4>8S!@WKuOc(ORa#&Y(NHk992yS-OZua+!unSgLa*S^8nx)T)E?JVta^vdzA+;jpugqb7w<=IigELaG3{pX&TtJS#%sW_?p-uRVg@5-TPt1xPSt#soKzNLSaB`R9`5i9#cMv9>A7u<@dv5(WQ>@)R=aaOstQCJ|G8p-X{o~(w@yaaxAEsy!Zq?>vRTujHCyn`SY*i{@dq>{nrd9l`DVXe&SfWV5fZTGP7qmF91xrf4|DvT$c9q~MJ>`Onb9G?!l-mPi!=$5w3TR9;ZkjS!&v#lvmsda7$x{H5x~mNu;Nn)dOKED%WM4LvE_wNN@!A<30R4F1i)#~&BIuf#UQp_2?T$I51{tKJ5)u#1g5siK?`Tb=?L;R=!*`2J7G3a%a#BKQ5vHZ}L|)&kYY;GouVc6H38h{2^i%>fm+N2Uz4yU~uTAVbWLkG9KQbnDu4I;Rp8dXH89NOigsk`vh-=BCZtN)qX>{8MH@pdyj3LL*@p5irb0rlhd(NEleW>pi5%fSN)S>A7p**ZPr}ofR{BceX`l1)tFN=BMZAs+2;C5oET7gl0RJ0dCdKb?WN@y|N==d&o<_q@no1{WG`EUeIAF*(2^_E+?!~CbQTYNVOdffwSZCvPs5$`h*GpyYWp+sDz;9Umg4hUDhEmeB1yijDj5gY266=1xGEYWP<fHO%U0&d$t*4n@qa~+h!6LZ+nd#o%d1WZ4nOe!(03vt8?Xt@hFJAI%0wC@>{s(6CaK*|T9IG_D=hi-MjlGLHafXlVjYQ3#ivOc?`{kHx+Y0><m2jhx#+cVpxJwgwoVt>r6!B)Mhf0)`QZ3xdTF?7r>bbsasAW+y^+$?gJtq>aGA>2KhSt-q4CqivYVOjj9aO13OF`Edum$Dx)mjHH(0!HD;6b{EZUpSb9(H^vuZWJ}Hm?mnwPG>EkyjgZ=qI>xH7-P)W%2kyT4o3Vjn|&drjJOda^9bRXk^;jQrZa_|*C^YGSAZ}aRUa(=9VkI!2=4&<fdK;7xZ$PDKg-2pUm&F%P1hWq*V`_uZW_$IS^Kgpx!}I21h)<XhUOEVkRp*OWIYIDB6LeNt!b(W|5#0R5A{~MbKrX+CI?=3=30>~cuGSiggQ7OuFEt;-H_}c<y6M3YjspzSZb2T(fsHqFsU;-v$CC~SUso-NFzsqG)wjF2E{<@q1VI7s{3!g3BG6xappLug@v*?ccL8}eI4P!)hd$FWh!8$U}%;<mtokpSDbYtzu*0fr7rhD6?KAf1IN0D9}f8fnpzi~>IPXv<ff!&>>=1Jb-EuV)f3G)#JYCLRHy4r3`Dg*BI%FKFpJ-CrThQjx%(idNe4L&E-sD^Zlw93lGe&8@s)9LOr^#EH2DQ!WH5wKVNfV7hZ?MMVZR4XSNnT)4}RD2z#{bI#=J`|Bl{t3A+<B-t|AXaCYUiVeO-R`fXt9xbHjeqHto>}DLxLg)`Y_YMDOJApn`{^$?$)C(?*umb1c9yr&bCK3FzdoFVesuA{@we5!Tik%eCq&8sO5DYhCn3^=HQJG*sy#nSEGtER#Q1=!}JWIL;}Q30Oc8C<bZq2!q9yFxHj#!DuxRG%_nH%u`be1yrN0*Lbc%CToZ5@ES1``V)WVKfwcId|~Q*9e@F{pBqO&0sQmWaju_Lykk_}aNol#I*u~*x&0#5U_CTC|0oHpAvrp?3?t&$AeyrGTj-qLb;$mjNRRAuR6oi4BAMT0Chi@gt0z*74Q4KsCMFNr7$E1&Mt9qSAfNQcQl-u*u&EhKI{USqIH?J&dR1N+#2QGkC>D4bvpk?g69io^M3Yu@uN+0xgh~Hw@a;0eX<d$#8f;nQAWeI9I`=cFY4Nr>tg4FQMn%k(hC#jh=^kiHJ3cJc>1iHcV_cw7#>k|l*A^7JXggn<<&Xx10aZ8oS|YOof+`9J(@V*;fe#ilR8*y*bGfA2yjYLXWCrr60A_)p<Y+M~SRdV<f!-Q}w_9uISl*gkkB_=*a<CS8M0%>o5ss+{$r%_Z2!4!7Sq2#ATtU?zX8@(#AhC`XLU)R_LEJ|;xD>=o4FWSsti&{~Y|18k)1tG2*rcTE99P7tZPSVje{YvX09fp+*E&0_cK0#3#EPh80!_?=CN@N>&6r%2qjTQ@r^1xoKBtVtvX4BzqZs(^H@x~5g&^u3Ms36DWOTG0AzZmgGQ->0f6$y<<6#Au5p3@To#r9iPp3e5@e9JaAY_SyfTfU#q+K<sKjrLzsiY6vu1I}a2*c1Su-Wy*L^1v{Q{2ijFe?)anhE?S7!#Ew2u#TB*181p(@LU;YTqf7Q>j;7n&*flB@lkjz&YHuf1>KP(qCfFlFD~sSLi{9*$;+QD)Qxb80krGg$1|fCa>eKqL|Hl8PLZA$khNb#PYXRTXu$mxNyLCzccP^2CvMMjiVzPatp;0hn&0!Woc<HK{x|aR`18b>I}xv13{)@{$*SkF>k4c{E9TVUjwtKQ)Xu{EytT+R&#e^F+o7^l6Ly|57ASjIwh}fcnNo>vLa?Gv9@p&(LeznKe_)Ro25wGhhRogVlzbHnaLA7u;>L6G~b(S@8Or9fm96Q<K{DM@Hj7B<}h+FaUvmXn$<IUdW|wq8I>Vrs*FSnFj9N@DkF^e{5Ch2*paZO_EtT1;joWRgn{A0t5SEsqvR|XzMd$>oYk|t*p_^zQ4t5o?V0*n3m5cT3p-lzMA<?P8T-S0>MQvluxz%FNp3CocGla9cMR|Dmu)%*cZCs}owXK44HX}O$FK&_Y1b><w3JZD@IRv~s-Y4WOh0IQW(Tn-St9-$7HOyPRN?(dvkU`@AOC|m+Z2GuX&0Cl07#CF)ckK8cI)0hvu!peV1AJ}4lMSJQ^jy)=S~ByHdZO%JfHcZhu!+PQ2pG78rB#TEXZLP^@e&TMKE@B8JEY9MF@<d^A%jr*(zvH=bSx2(!h8_o|zXmfg$W27k3dsg-9N8ReptlC)rfBMe>#iOu3co*MP6Oi%zB(ljzJjG!o2DaICn0Q@Xr;?eso)e{J^Qkn>G*qx>aslRip_&%h$q*)Yl1*;IyEu6c-VxeK7!v3kZYi~R??7rG?;sAizLBLlZAeaQpzhL)PnX!C&#lp7xE+17%EI$#wHa|}S29>lx4Q#af6w<>(|i7R=Fr;<=$)KITIR`A++j!~?PtT__u*)d$c%3#evi*T5Lj+-eh>w_f}Gn8^RCGdsq57c7}fU>(s2*&_7NhxciU>>s)`fv?`uw7FfEy2T>Af-b^CeU_Y^J7EU$YaKutx>&^wg+MlXJbgoh{%x*Q}jG@cC_jJDM&k+tDGWc4A<^`kb2^ZnguIge;ufYq*hzAnc(w4i>tGR@1ptl9g_sIl6?^QSQ<OD#7bg0KgKr}3D%xW!#;V)L*_G^()2XYqjoY|6uOWZt-PS$!~?yAVEH|SHG&U)son0CV_#(gkTlhim^=x>r%PZqy^Ns*T7IN5Tj0U9Ie8#N#m2EaiaFAj#LxEOTLXmsBMW@Gq2CC<&WbUCHd4G=@D;%fj!uWVveW2Zy6hi?%J_H#2<<Fgh{K`ZS%*PNv&<WOtERc0V;6T3w;u^OUv@q?#r|JZIO2!UAQHwC);3swfc4cKX)3W(Cpx)=1#tM@{WZ=qNcn44uC0PVXk;0IKS)3AWN6Df+9}+VN@R{oHK=ArCjLh58IVCYG^S*HT%h{fM;{ORa}-D;_n*nEluKxB^tqEa%h4HE)WnY&DvspUETN_2V)gWUSs-$}EE?_@^pxGY%6TqU_asN5EJi9CHRCn~4nHePoQ;P9AER)aS*{QYg;?9US?CH@!6`B!O1fU<(yj<d8G90Eh2{EYgW23GFiz}q;#z~o;BxpMUZ>GEgDva0Sx6+{0OMP95qhOPC=)u2fbaiy95$zopon57lrJ8|s0;0*0#dznUs`QxGP;5dxG>Z1Pvi-&Xsw?pW6%x;=&0serh=r_yESW6$liV^EI#R}gfk{M5ioDy`lZ<(p35>bpwdN`4iv-ETzbvBULZ7!<q1p0;%GC0STbFWLYJsh?1Q1>nRzlGd=yh}I7{dWn7<s2W)@aub5q0`&xMQ`SsLcc1B@!H7M8)A_@_UKE)H^FpkSj>1$$9gux-GuR`L{XCZK*5mZx2Pl^rk$H8!Q|#h~!GiI@?|&8TyfcT%LR35dH+x~3sDWyPp3Ll0{KJOZkRrWR2={b?(SiK$N~D7PBVwZpz=O_lzTEY<QNb6#(|7ErtT*5CYu=LWJKsH%3bXqqvC$U{LIE2aHqA%lVmiK6*&0=V3z+YF>|-8b9j?_tT^Pqspg7?hKXMqX3SB!!l<87BsMp1tK1BZ@KFDiGy-UCNdeoDap`G>xy)h=e{&-_ab9==DgRpy)?oz7((nJ)s{gLBarv0xh>X>te=)>U-o1IiPN_cwTu}>5F)9K}5PEF}e9jrM#{jEWtB8-J!9fp?K6wRDR-r)DdZ)_#(fLD?)Ko6OzYp_iCNEfOMMEB*zKWPBhe^0CCWbH^+gFV)ArG3JbXn5MVqxSrsm_O;>cneXQXshQN%1Rrw2KBzf_P0A(&<6P-2Uxn7>{HpYK#dn>F~<d@ms2iMMidF)$To0iRHVnmyC9$b1S@04mOFITY%(jOJ#RFvVK9gJ1Idg(*tKWkF<U=u*8ES8_PfcZyt;m%K{8C0~4JUw1x-3Jr{z(cBLk5n1uMA44?8p{OR{a0_Erz3nOFmf8RPOl1vE0!_}cYkw4%Ym74Dto6>hsUiJ;kKN_Ekr?OP^35(nZ*(%#{6`YN~lTL1f16g+{myu6wV<?f9A8jSx3vr6oZ6Tg>`i*ItlVT+F_(FOp~ZhKaz8RV-=H0x%FI>lnp-B2LCTW+}iX+{uTk3f6J#Mi?Vd*Z+_=nYWmLTfV;GTJ>2wQC)G$_yv{y6BNTKcFDfdYLs#eyI^dvho!GR2zLt%3D~{@2i2VxUx$Z!G#Iz-CQM;tFc5lB6h_z^}LG?R?ZLPBO6VwI*VoQf%B7E#q&o&NYbjlDo2V$7FufwYcSuIh2I&y)j<!|wlsHpyUXOxo)8sg>H=9kB!HZp(2Rps?yy}=LN)E9*`1agL9z>OP7kBNDnfxt%i5pA6eVm?2@q$@CI3#5qv7VeH9&>lCGi2`0Ebjex*S#2uTEkY~%mIQn!f-fGRCmv7%hX8{BjR4)Fu0q?%KXE7W$<8kKshpG&41VEAlJsU_;Bh}9O%7+Xam}mT8a6i`P^T$5kW)mFc1g0<<l3U~F^=PQjjEsB+)G2wVxa|_+;{)`0xdcC*8cS{=kx6MT@(q^QchE+T!QYErvrW!MN!P}Sp4)L;pto}4sN0#{;O0tM1PJ%o*ivo0g;F0Veu|vd3a}uJZyu<Sh`5(9Z8ZT_Z?3G`m}D3VfkiZd?y000qS$6n0^k1kHH78t@x?#zPEek_VKQH{%_N4TZ3P%fBJT-)$z4|L;RrI8h&Wo-et?eW)O5RxLj#<fPT9;WKf&O804$B+RR|Z7@Te2Cia3mYeY@=0%x;#)4NXNO&5pnyFS)noP)gzy}1dTVYYcYGt6v(1I%V4&9<Z{x&edj89B>Q2__*6CP8}|mHh&u_E~HbqYtGxF{+Vh4${hnZydKhl@M5!rHS&rSE2oKg=Uw@qLUWJT?LQayTp~sSOoy^Ia8>Y%WtET=&uCMb1w5SUZzohMXH$Qy~t-T63svd5Si9$!&0cy3W_W%@Zw6MBoI_z{(aV<t%Y5${%IQ4Oh>Bey`t^Y8Pqw1>HC48wKfF7oUg_dhoGfeN_VY!XmhQ3)jDFs-=$jDus*$D)w<@JL;7FNpw;@TpRO{{&6F<jy363dD}7HNh&Ilg{#^B(PD@`<N}tVzB@%`AymRZmoD|v(?dhpNcSufTlErUU&%mSz=O4}sg7gQQrE?=8A9zcu0u$B6^{AE99ZJ#bP)14pa2#pg5a5_JLP5#|?>bBQBW<AiZAPg9V#@rxoIklEuBsl1`h+qthw6a10+aj-MJc_uap0K^7Cd5TYg`o)RAORCD<LN5Wg;vRBwn-2j6Aew(p~F=%1vrLiw7D*Wu<zfx4HAyQ-#Gu%d5%zFr_?4sqjwm{pJ}BBO$MyC}T?zJwc;oJ((X#t{Fki%TgcF8<b&j%k-=v`O5opwO5uwxH0gGyG?_%aiH=D#^~t{G~qG5&0RJlA=At`M0HV*B=)t`J4{c9hjH)GTShhYl(jj9ZVG%U{}<ay6-oD@JxP7#j`Pe9_Y7K5OHHdWFt3u9c;~siTVs`U3agckE(w>oI<!OGGf%W<hMYxBy73<ohuq=YAK!>(bC$7U98k)0E1CB-lZ18ImspI`pZgY)VbaZ-w=NLyl)otsRwhvzK8%=%z`*E=PgFAbKS^?yT9reec7<9k&7s%^u683OCXYmdq9a))oETqsGswrO%=PZ37{zO@PRyh5Nn!k9Wc3|rLdnDIy)&(#vkx<t?QVxJ+ic1@_K~>{JVIlmXD=EKu<CTZx(y{@HT<{)`xRnKE4Gn`wohqJ3^0lsL{;jbK(~T7Hz@)zy7upjDP01?sL~DUrM-ct#dx;-uy|<#e31AAOH*tyAB8UP2qyRluE9X$V7muP27M;38m%(<1|aY?+7;ad4tZex1lR(rfCve2jJp^t);j9olWHy#(`Mj#g>wZbq7s#6^XK$B2N%H19}R(16D)3&gc#RQp+q!!)COPjNEcE}OZi=^3wo&k{@W@{5{N-yBCqS3U0@L9=Wyha#+v-Pm^Tj6lqGY~-H=c~43c4UfjMZGZKT+Fxq$dupu;`zO07W$drT<=`DaV`3R`U}I3~t}@vYRFCxDjcw)gX->O8tE;Z}T#;dNqARUD@}UwSrqxUcCG*hr_1Y5I$|O)~HQ6v0<bNYS{D_M<P|K46sKWLXbz5Fw#+<`vzRI(N8))Oz6uZk+f}PtO+(Ebv%357Bm{UT22xe%6$7V_SM9%KIM+b-3VQ<EhJ0-ksXRZAv8(F<iIltum5X370PJpEVGpW)6I1aH>aK^+kt(A%<2rswTz%)pF~lxX-LGMc;-Dh9B3{&m`YQi0#bMFcQ_R37wPXt@;|QPVEivjBZL^ZRb$fmf#VykhpfkrTEZB-Z<zUO%5$-k*^bk|Fwv~1!b8L4ZarQ7bfys1<!kYmHgKRZp||<Oruk9P1#nMSTe)A&rqrlq<%eY>*2pYq34i;NDq3F$pw#n*K)u^>e2SL|Il3QFU;#Crv;9RX=jGXUcaWm`+)yWG1f-JP{r03;_A$dcM*)7xJ7DR0n0R`l_J1+43*;wS6fGUhgLY<9a8q?5Tv0ob!}_D$aFUwW<p9IP%;(u1Y00DOKw7d@F;R$ItdKOO$O)AXG-I^#kg%HrLDFm8a1$3NM<^OL3%)t@Em(ahT=vbalOh)Jp2q_T&&VX4M<!)`eO3D(i1Jl4htZHVNA(Y{^zd6g1~B4F@sc#w^J6bSg&+-FUe5-OLU_?<WS|<@f8-Y1?}cgw0onWidf;eM2(noq2;`bqVvKySv)*VgOcr4=a3q>oICwuhvS+Hv)Brbj&4Dqbwjmca)cw<Mae>~2y<G&1Dq$g6`C3zOA%pMzG`@Oqx^_d!<#Q%Y=H<#Xe{aP<G8Y2d6p3tL;HpIXd8D`kXy_$uN}V%V;Qt7Efe|=xs@(>P-UZ7t@TYSa<xgf8mWe_xhpxfVsn`n*F3>ELr9q>wkmppz`98eK3lfl9QA0AF7B5`A;B5HUN30FD*!c~BUP2dqeNlUFjzfe-e&b}d4i|}%$lB?5o@_tAQj@6R(-|<=@L$R8x(hhlKI3M@b^zr`AT-Ah@CZt625g;#Zp<mOn3P4ElM=*h=CDcOyJ}Sui8KCKYwZelJ!y$div|!eR;XVoSjpsIHkKmiR2t8)I`7tks}Lef%=wY3PX5R$Xm0{6XN_;PMvsW@%h8tyDQz=X4nCL_dMXD=Mjy%HY)5g3ogm$p~evjr~+{v_Nvlmp`g>Ye;)0(W;E=VmO)*!`P3<$+LE5y!VokJVo`-Of}WK7(XUb^l?sK#FYp!yujNf9?|8hO^%z(g^@BQTlg7)x=!)!^zmJEiBJ*y`C+YZQ85mcQ9>#m=K14a0w3K%e%k#8h=L$Hcq4-rhH|h0m1NIak0?rF83B<3z!pQ3oM^j>l(muht&p#RS6Z?G46ZuYr{&d0t!U-NTK39#S3fZgYnX+tJtzwAmBLiPuN@iN-yq`f)7<p=!0oI~Cj<#lEdc@!cBp1L^ot8Ew^Yz1Pfuy~|)0V<q%Q{-KM~DeAEdotkaeyF^W}e#;9lVuN1mfBWtBE9At1>1pZGd2ed;A=S^qVywjDA8B%i-16{3N#9#1IieY)IoN>PW3n)pVT0-BMZ#1`ZGw5c8vzwmy3bvD6=QP%D{EVYHRVEQIcp2(P74R^s^k%es`_x1OeTIvJKL+Sx~L*sB1J<ng2XE+rCAegRO(_6V2Ol`E$9<*&NnDC6_pGi2lJ+0}v{g{<04EKVv)CH6DE`MbDpu1bF1ZJ2~V9|?==Z7&nZ!sr)x^N`R<y}9XLdpz(0{T$wTxYxz)p-x#rHoaGa+}$$_T^S?_1%{=#?ML@f9CrQhG_{f~XQ3T%7&Erq{Rpsp6ESFnYBDg4({IqyL0DEISV>~KO7T5-V4);&T2=745QKHaR|}p@8Y=6SSIFit5G$LEHQU)x$xqslznaSUOoHNzNbME3gNu0;=klc+FE13U^UYn}@iy{#1^xg>Xr+Ncv>qXuVQY>0c_{E74X_}@2(JB~Sln{wsHN!ZF5_*O6|Lflmke8at2p7Qogj+b$C$Z&R=!y{swQVktAkjROR*M>5A54Hy1LZ4h@e}w*U#nvRND?fQ*glf$m0N8m3x7~MCvNJdzs3Na2+cCb<?#gz!@2q^4y6^`R&tBS)OIk+TgVjv`)NzvP4n0N(c1Wo>2awrZ1$gFWs<2)eEqQkO7n$Wwk(<*fRaE2(->nom;Qk90S6m`gxTmO+57tXVSNg%s}2TQEFgn%HFnLcd{ZC4Hq@sDcZ)Ir7R}%*xz~KGb9<R=vL7D=Dtb)P)Ph}gl0Hlw|djevR1z{yn_(0dB({z`{9=*Ae}aBvXiXOh6@R5-%Bm1Q3Z!%dIT{U&gmUci2BWjgzQi6%H!K*aO+Hmad>z)dqZ9>d%qm6(Ja<ASOGY^ZuJW{-&uGXyKw}3{=d3I8=0m}mM3#iE!9!bAf^{B3~MT3;5G8v07lUkd@Xy`0xZnr)#Kz=?cM_v*SL>db1J3}rN$#--+Ju7PJwsp<l{iu(UB;}B}tYb*-J!~5t1&s_aJu4J95&65KaU>mn5N%b9n(I`@IuNR;)FOkzX$uXQO!KC1d4})rvO{_HlTUd6%zyXnA5B+C*&Vd4r~)8riH}RM4<5t?UxT^7jw<t#5GC$QyWy!YEP-8{$Ew0<i~p4ie1Di|+!H!T(y0l7nG)6;n~(k&Anm>pqK37nE}au8r}Ei_bK0vuZ4J^a?L|UB3A)_7y8ma>kVSGu6>CjEIoLYm$MM{VD^w^UL;NFLF3=IGEpH>*vKzb76jGUGbnE%%Ijay4Msk!)tWAYKiJ9Nn3;i0ex7IlW^BAysYQP3l@0H_%-IN%mzy<KF&rA&Q;WiNUYchgMv>UGC^~s+reSAt`qJqv|1P`aD&xxjjEcYF&ax%jj)R3-DaCF!SO{=V`0i?qbToFke|Pm&JwQ)Xe%e|_&kQ3s4vkM9VE>KD{O`wV@+RJHaV%(F)Nod=Yu;N`|9D@#wB)ad(;4LRJ;(9TwwG_{FvBoyq=c=W9u_6fDd&INE@Z*B>;!Q#VBoC83MP_sp946L04RJ$SV5?0K-)e7-RXdVEYuzQBDS2XLCX4p-6LLi_C^7W{)9hnxL|Uhk*+d@8*!_#ABN=)nr#2LhuN~vNKcy%TzJH$X)XT8nN<bDM`fN&nVaT_`gY*y4i;174p1AD+<<40GLI`!~r@WV`dFX2D))H#nMtdv*h>#f&eF5-zAwwoi^{sdBB|!4k$=rKLJCyZkmJ@C}mcnIGX^Go1auEqbLWeydfQ-l0_a~;??BR0};^tmS2yk1ozTJc(dfA>1WswLBQiOovh!X!N)unF#TzCQAi2jERYpIVV~7B?RWX7RHYDe<1Mi5kVL8l_hS{@y-#%$d%8^iB#iQ<u7z4LvhSrIPUNc`b(6q-dGP3013B+%W{S6pq`{D(*cGzDQUUbZ+AkGUGy_r){hQKxTAnjkx*|2B0B;Q!3Ulc~JI<hbB;`om_3C*AJRC-brISjBtOtTs!zCQCm%(s(8wW|VsWO^P|7c(OZus6Zg+w8DLKD@UMyNKqpkGd96S*0XGufoLSUk>+#xOB1{&LFz<YKS?V;Ur+Sq*Bij@V?>rYZ?9MWGuGhEC8pTwk_WN>jKvQ_oQ9#{F?t%p2j=41qmTN*$<@Xv<KwyXl<~MS*=-1p;aoI<dKOw|>P!6=iP=?rJE@sAR;|$#B%J%N$!;;#HvVBOFo?PqZy^SCSGpzBZg@B<x6&cqPhZ<h!qy>ubv%-&1Ezp%Ckkuj+sMpO{*s?{)ETH`Kf8by8H|t+LjLEsxE$swmuLy`$K*80PLUOT$>!wBAow;(o+?o&Y#e;i>0(;TW>Ip2^}dh&slWS$l4^T|0jp&`RUKk?4GE#pxat6_`F!l(Gt6oPCOCk>rg9zLl|{iXS)4*Jq_d+}VvLgi8jn*gR!4=Nesrl>wK6A7*wCV>=<qv_P)VE()5d;aTG?`=GSOe3lFRfK&b$9nh&mCOI>9geS=e?92fA)o2(UfJ+L)0RS-E+eHKo)_OSb=p&^}DWybeH<$qi0*V2D0eAsn$4asKGbY+>=6jVl>P`Ypv>gdoah90yUl>&U#AHV8sXAlElyn|aXS$>qZuKeGE}q4QMz|wxIWDh)mUQa=C}kVmNQ{&OVQgZau#AnC1`9H+EsCG@Qqi+|GEO11Opy3ulA?5<Zq{=2RnwwU+y#Zr@C6F8mb%)Iu%43>@|`@A)D6?eLsT*qBe5$u=Og&pE3C|DMI#zYDUNR?3};O4Tr0-R4kCj>Iy~4ie-c%YV^ORQ(c&hJteIr#_eb`X<4I-mbcTEre^hY*sGBm67(-;Bu_KXAAH&D<QwbkUK@Zo+923L{DNlt@3>ZLYNHiXZ1OX_B&OVlg6+BChvy7UuQhno-8cQUvb7*;u@6(X1JU*|e>858))S}2Fs;Wv(RTI+UA2d-h(~XGCASAJpcntyxkAGGr$-tlt4i0><gWf=aqL>6T*?|HIuD}fh2|{qZB%2GHin>WJRQ;#99Q)brN~zQ#oN0YDN2hRJOTVY^#A#fOgo2xP%J&}P1ph<E#Hy2!9TIN)xrHEW(g{g}Q`#n4?>oSN>n$S9!An%k#yOnU{x)^op_uYwjnp}eN*Eh<Q=T27n0y1#MBDnyKgv9%O-%)9^s>Z~h_Y~ZH}5zY;}Im-54T{-u|`c9hR0mlmrf=vJay6f>9KJh0(34&x{#f|a+cWEMG|UA;|yWcL@A0sO1Zf%(!#PSQ<TznB+nxHBE{!YLZR8Y_NC}DfB5A`9??t5(z<b{ab^B=qDXJaoHUkA^^YNHsphKYlWqx{m2Nd3zU;?53yHw-REDBtZOG6{RQbw1ep__2p%X>uQBolnftyck%W38++Kk<zOf|>~0c;>Jpnyxs0V4u*fhIti5MzQYrs$M-`N;W@Ph_s@>#{xll+6Z&+h1YN-pO>l`iG*TkBPih=)y!yHL8n+>2!!fOlo?asHjAVz7;O2e9y@q`8f^_e~^TbFcBrR&^P<k$|bt@r0!QMY*&|^WC!^qq*tHDFw*cb+<eLcb=S)wT@@{EltCv6zZ&7{lbOshYP@+=9z--bLcNSkxU5HJrg5(yPgyxdX{o5PWP~;wQt>gTj7e<AVMxQ`Z|0>-)G=Kh(nB^Je=|r_ZQKxdh9puWP@P!5%aR#Vou7e(e`jO1^on69>O#-S6>sK5GyPdIV`dtYdF&`J?N!B-kgz@6rbK)S`OQU#RSM;2U%b28q~fX0)Ub6;reeA_$vUp;Tt%Nn%|o(A$ka;HQb?TAjSQ==C^yu)DeBrUB~$AV4T;K@iXIxN*M$i}C)uOINSF~uN=}r>D&Bpjg;??_snsbzvBQ=|lt@H$yG2D5<6esXPH@zs5(``0WGDH|`f8p#9JOsY8POv;Z&8dLsk%f~_ZKx2zB3iGMy{7mtXN&`HtUbsc33&hGSblzG!{!))>aXMIwhY)oq|!9P%L#Bs-SpC#?CiGj#+a?s-478Sd7J3v&&EZ+RsYrQX)j*gkoqKBK0B+g@VGUG*1$W-{RX~DlSnx&mk{2wSXS)Dr)?*I;~l4HBu8<$&|R>EH_<I?1JBkrc*EB_(CKjjSmw1P^LlFUglYuD{f55Y*AICLoo~)eO332m717#$lB}s&$lH+6Hy~~b8&((V_DE%f7P$pNsoj{A#>75wdw7)*^b4Kw!o+HInyzVsb`KmkxcrRKeI4vORXn6sKnN=_;^XohmGDhX(L8YC1<RvO5>76=8k6ew-<R>Ck|N_owolaGi$@pXJd~qevA3cSmaP^50M{4>dUrp!fJ3LBxRKTlF5rMD$ZseDaS)m{5)8GX*_$Mq6bkvqgY-Ok7MPEL^R?NoEcf1E!zK>C~gssQXWIgiykXl7Sd<q5L*?;T*UVbYi9Sk)EY_1|H}m_5i|EQqA-=psu+njqy{1KlnfM9MKh66#j}x2*&b&qCQ3H1c@mjW#B3}zG_oRAo=)0G=jm6BmvKw@E|HI$5&jfXTRI!A_=-xX#0zdNzOw-1g#io_i9+#^C@QYGIh11!QcB9?<9HMfkK%fegdhR}U;sb>1w%vtfFJ-ErW)7*Nso_hHUSOdd7AEQd!>JUM6=ROjjcv@fgQXS!w)P)uW~MeMXRPE$-VZ})v%|Xuay{+L5q9<Clkhkix`Mg7f8)l<mk!=l)W?ZT~cdCj0nXC<%-ZS8%Yi}LlB*Zy`SfBiqpKZWXfO4qv(}pf!WWc50(?+r=;iMbD5}W%fZU6!MF1S0m-m<aUQCz<s<WM!4OWZE%SSRyJ=@#`ZSd7kEmw*^+2KWC3*$l$d<XO(#9+GP-VSic0Fl`Asw|L1#Y`CG*>M5`p2&EHkndBr#DAYTCdrv1R`wdvDxe(Iz5{js6kQ%B>F+3S#nJDnkX^P)K5iI2K#-ysP1>9)qzugpp~>>zI9k?ZGz}yX8a3eSkTE7esUy+bx|=l>mj|U>=UA=&PE6THv}4+yMJzWpyy0%(*l_2C=@y^8BYftwWxntBC*V<q&`xBfgP9%ldcXccIufsK+%)cX=n*|_3sdEemeP~FqT<4Q$owIt&*_EYPZ2m4kgP8tyXV3Xg6(5X1j$MDv&itXI4&GVuN-?rA+`G1bR<-3_0bq=3Cf-pj!Z!A2VWw7a(h^@0g*xORL~EGE(S_a1EROOKfl;7W)x)c<OLFcN>;*Gy1tEcu|p<^xFfF6f@tI4laymW}0<bhIy*FU|w)5%-eW^#Byh{{>*&3Xw`G`jBVMn^pix{x3XMt8N||B_l&f2<)JbS&2`pOFF`Ek1Yil}Ot{vy{b>M+4MKT~U-*r|)o>It`<?Jgf-7-4GjmA$;4@CJ0pK;-Q`0^y=;dl_k>^{xKXq!Fsl&zq$-t0#&AeCW`{93tM*=0e@6<D8<b=J8#7l7zV0}tZyyNQnnRo81Sb#kO35dOuX#C&5@uwnlqvS&%lhaE2m)#u6-DUVX4ewoPgdL<c;^8N|lbx&Co*Y0(Kpub%7~0EwYiY`ic6GSd{R?nsPz3-ub|oix96lW1W!l$ejluiaq;{Sm5sz(8hsF@7BLM8a&;L;_{l8t0%9Rf0(0eFEmF0ZYAx(@a?siiO!{b?&*k+pPJ|UyZU^7Z@_-GyLl6j_%?`^s>^jsm9RMy|YMnG~u+&pwZW52&TFYYR=fwooCCh)SOMUZp%=tC3gNT@m3y7aop^R6B+Gp!GKliYupH*(f@T9WBrdwM8+vA9`No6`DUw;^e~%|Gq3owq&G88q8l#5aLfKZugLqe@Z_TH?_=s_u(74Pksyqf&oAKeprBvA}qjBI&g2?|Wt23{ZyUo-KOcHy^rqZ{69Fm$p3tjAXkA%O~k>CWH&oVM@QwXX*C$U;<`=WIyB2{uU6JKwI_ETaO|WNV|(&2!|F5e?iJ_q#lQVDSO4%A9~C6{}<NGt%sWZ^ifJJz|Y`z$15C~iyH;Vsn_a4ugx%h0N{Ru(&=ubEU?v_+Nu(ZK<y~E@hs9&zCm|I!G7$A6+95`2L`U6fHEGRO!?$IKUw%TZ1l$q@rq5_+^TzGR;d4uUO2qwYQ;w<k&3x5*dI?gQYGe_&@P`NA&G<$Fje&~MQ1Oq9|%A{?MFrhw!fMcT8o)l`@B~HW!XVDjcj7D9%y}N|2<CEJrXFY)gOHG&vnD^&auW1ji%4t9VRC>_D7@D$1JBF{&Rv==(LLPDc#YK`Ak1(AOy;M#@`x1=!4*8^qrC|?SDo0X&ka$xK5Cj*vJ7g{`ZX#)^8V(vU1e0--X}uHVGO0#t&%6rrf8sXa^OySwKvDqF24!c>~p(6sQ}Zd^F9mIt~5SrN0WHkgjTGfYF{WHw`v2z<NIf1y~^_Jx=p>0_>&$LS<r*yi(G~4=GvSS~0Bi5dR;;!qpKQrhwX{cYpx3pq3p62i6m~pNjEThdI}rGguwldJ}jd(eL?ci6VfJ2Rzd7Su`)Jc~!<>0X&IClHuQj)v0~K)cyzMAKzN|Xy9TsG2Ao)Q0*Nh_uRzVS{Y?Taj#?`u6vX#-Cu|w_?CqsB93UPe#g0zBs$X8bsxaxj{vU$v)GSMgs7MUQ1kw0RhSJHk7S3#e`xjI(oVySfU3^fRn|;AfT+|ww}GhrH-t1qqsagZ;Q=@G?BaetK>K)0!68WNuw-%fi~>^ob)oX>$535QLjl~qx^kG#$x(|R5N8}$@Sz_?Z3*jQ8(@Eya}8_5DIiL=o1!QLczv{%$2{HN*9OJrioExPMIu$pHtB%#U)F{%>2}=}%K*xhp`jA-V`z5TDRiaiyg~Qc1q=k%Vr9!fnFkCj;~7EGgNq|RdvcB{MZKk+f}QmRxR@?blc(uLCy9CbT9t)2*l%cmqdk@-%BoS%H8Jpa^5%p@TsMk?>b92A?~MB|Dt!^9pTHOJhlvsWzb;~qvZ74Wp#Biv;`3>zNBkpLn^=I$q7fAhDRY<vgs3A!wZu*0NIVKqS$ERjJE^)Fw2Q&313G-o@a6@JMr2F;d$%PndKq{Q@ZSo7?{aV8LM9J4|CcR9hP!#X=VsVSD$ZpM;z9gl>I(4iVhA}XUAsn^nbQE<fT(NkUNj|>JRbr+6^2w>#^W*A!f@=O=S2X9^k!Gn+?h==WAyf8Tjc}?OucEeoC9*tfsl7D0t<Z8a9)-3OeWX*RoB$--I5z-5L!=R4FLLQa2T?ci)bCQOJS4dbYwD^d*>47>ZlgkWF4!dC%|D(Q<fXp!ohQ5DQgo5angt9jQuQ^G@f#ECI6mXtAsfyT;mZYzq9@pUp$^4Pls5c+Yc6PNX1m4NVZqQs3aCnjNCM*L+G1N#>!fGQGOwUwqA;hw1SG6fA(;)i2#0;D`NxF1Bd3V-!Fpa<&5(`q-(CR&c_^X@zz94q{9kJzyybRE@!^w2oF;HOCV(cF%~yrWLmt1FDYA756+&A!m=7YfmWFHYm4WyG0>?t(@!NqTwd2~-X8){y>7kCVhRq+d~Va#K}T0AmxJu<)QnWeJL+lzl|o^I<3TYED04BFGs8oS^Mc~k6I3~;{|uCiq$g`UqYnuA^bg`15q4NP$lhY|8od`xT0MifjX2=k#+9cyUkKy79>o61r3u8!4t3O}el8)J<CfV<T#p2Jpi$hI(+XSc03H}40nK;#opTt4!%WXsz=c_SJ-534lAWw|jnCY4@o%3IF-M%?zvsKK!S$;rQ{^}rEUNG6gPeRi$-Fi>YWDjNnV0~X4p7cCtq0o^pbQ+S5tu92wZyC#k$3MY>cMqdeW-0NDU#mfNHHY*Rz0qrAU%KUalDK+N(h@dt&hw*g+ML6Cm)B6P%5u}xq?SOG1bj86pzC6mhC6b?Mov}ajtqNF7S1zj@{Uze*w&iJ;AD3hqHuIP#PDsJVOKfSH3e$2SJ0M%>Jv6j%8#JqhMDm-)lL8l<PX7-L?ASMb&|c7N^Vc;f|a?$`J@!f-cT|MA7*T4|m@L4(Ghhv_w!V1>gA*ZA%sfucscFe!ic)WKSS`#S_$9AkL3QibQacifAO{C)o$i9Tk4Ug(Leb>vqt%DmKKQ`Pe!HdbZ#Q7ZJxw+7EqqWj3b#wkDQ*e{(oTQOv=|InwO3u??4qwZ+-t4>SoaPV%wvL=<GZh)tLj1g1IFBF0eA_gu{m=Us)?O`0iGl-7$Ce8HDfd~p;CV*%}h=*y=h`z(6WIe3}9itY<tCtbnHa(omYd>o6P!14!4+Pyo-w>(Sao6B2TFl%R!i`Gv-K>V-vvIMc#)59NSl!kFuOXmxikv+M6O(ce>7h1~=G&44WvdBT#h!`pFeZj200P*V#{4-j1OMkC+US)Ah0)h1iy&BP@c`v35owU&{NE}#Q%r~n<56hlUIg`n0bl3Q7a_-G7Z!l9T3LAdSOjo)1`aHbL+w%=dCKqhw<Zre^M_X2?6g)=~^B8iYfrj9PKP=A??%S41<A;X0o<9$q2ir5CeD@I%M&}jArCpu{wYHnux!g(aP3TLw<8pczYsMeV`x^47Z_Qk%oIuFxdC-{n7Uzp8+ex%fhEuH^<>lb3eG(a5G&pqWW|o6L#QHNljTjLlhXwW0Tp48_RrWyrB|%)8q^ty$#GR?@F%(8=BS|GQe@c}GoX)}>Ap|=07OC(&x@5XFy~Dj1f?;eS-6Hvz`e6YBj4zc}^#rL!J_+%tcd@NHh*GJ6SjfNHpZ4FX*z%6$VRv@_pQqiHR=<(h(jMGty))At<Th^%)iO7REVx(`IjG#HJl&(kv|^;qU1z8gUlZ{2W5@%SXmm=*J=!Y=AY~7OE^1hpH}70^Sv_+ps}N<Lml!Zjjx)OzwhoH5C}y-c$6E_s>ie7L`!WI8@e#-t0dDw%2!byI<ZO&x^<C)YNCTu+7-fCm@@MoDPoQ{F7zp<UqpiAP(ae5_q#ad5)d2AV5TN`DDO7NzqE%=_v<heAvnsv?2-=Baa98cK!_pY_X3Kq|y`@e@1h~+=b7;B-)ACs?Y+zETKPxEuqTpK+og{-Q+%Nj)0GOZ9mf(@y)G-?$Jx(JTj8cb&rcwtV8$A@t_Fh`I{N8tH*&C6wrd3tuw9dswoW1h+zt%@(9)+R7k``e-nZ;siRMQj!T#{5oJ8eBMH}OnRPr{kp0Dy?Q(ROVt-_f<k*Zk1kA7otu382N)>qN`!-%}Q2KqVkz<Gvh7zZC$erI}$*YZC7cn(PlRTO0tOmm^BEvMqDvmgJ}UccZ@<?&mD+Yjb$WvUe%-KywiNML_M>Cm*9(Ys7530|)r~mWdemJFB&5d0Bp~YP*7pPNVy-NjKng_6di>{EIG}KxfB~RDAl22dsE+^nc~-q8yE&N^vil>KZ@x@}|90zT>~tHD<zEAw)95u1ZjRck$AAxSQM0O!I=DEl^Ao?pItoBHxAhKb@Or)8!svf%=L6;1wB?UEljEOu+S4Mfv+@Ed+Bxtqld%uh}L2A5dZUD^1GCNoan{tn5C28;LfzP&7gI`L7C*ISwX<6;2H<Ti`&2@;fB3fs-`_&f$rK*Q($axEWR)m;S=?<<9|nTh{q6`~x;XKrQ#HuH4niQ!H02cYUPtv&ldE3c!l>Ilz}60RXZH2nfbvCpqA!yGd-ITr@JL;zS@R1x_;O3tV|g1`|#4yI>%q1WN=oQ7GA(w;M*~JClCfK3ployUQ~oGy?BBA!q6#W+|W4r-5)I{N6N-;%Iin4RrZsslMN?6v506*kpx)eAWZ%`3#Kx?oqU%&3wRU*xpqp*IUaU7(Ow6kUSD-mH-kJToBX=M(T2VpcJi%7?S==$AH>O_@_LV(fvn~XY50ue>9oUk^<-?xKBu7{2&NO9!XK|1WMg%I4MBZp&k=8&W{|A=H_afKdf=XWm)T4Se|%|LR1%2rT`9vsRO#4#m<1hYR=&UXkeD-5dfIMN4$AsXV#iHArUb0pIGEAb$y$q9A<_8Fzo_lkn^(e5~Vi^0|3xx7odDb8su~a_r}pJPez-mzng!jtEa=EtTvQW6kZ9%<M{wNJI#c?q<<Kb0XqIq-5%3<j(!3!2F3DFD&zrVcND6j;(w<OWR45#-KgmaZbb_Xip2lMb|uRBwh`5VL2vs1s{0S!FCe=(%yBlw8KN+2rzl0LOkAi<#_jMkh7HrSv`~rRxg<ff{tZd%=5b>8n~HvlSVKV;Aq(^0u$RCB(rYY7Q+}}jWHw#K{jtNcGZ?NOC~eKDXFJ%g%nmY~)rR%twUv$}9)m@W`d>!T_YR|$EeX8)rtn1GJ1{Rv>vw&ZlhM$T#np<8l4_ophw<jPLo$CM`9hLVK*WmPR}~@c+<5vTY3ev6_(dPoxAYRSpTnc2+YVs2Qfs)a2mLx&BMIM3BJ|*!M7^{*GNm}+0ka1s#?4wUDqQi@8I*?e&|q21NocZ_cPb(n|3kPS?aWECg5By%E@|k#&{T%&&#BFaa5EL}f-tMf>$)l|sgE%=VO^zv(G{oQ6NGwajtE|(hDP8TL^uIolNHp`fl}{84x5n`J3pW2AUw#pzX23q4M+OS&L;UsNW`o95#3lViiB-y-)!0|%O>+aAQwjS$9MP(l$fnUdM^%>zQO6$KtCgQQ0EofL6nTl!WVJ%wv|4a=Wa(S`^A+S#Ca(3Sn;jr*{knO8YjQBQ>);)dnW?xKZsx}b@j7uWeO3xJ_*yYM$UuYsf~LU)wy+A!8&;sI)!lYh7Et_GE5OvMAZKbq8=<$a}vf5QV)G60Z-my)os+2`%onGa9^RkdpnXv%^&H$AsZ)m>8md^9eUFVrk+p^BuTcN!Ut6lIdXY}nf(u)lSWf+xUieTPuX#&xS+K|N6lldNzn-`aO?XxRua4t_XJfz{g21YGWG`@^4@1tYM-Wb{7#_s1RsmE^1B}|8N~-|7?OAwD(qxJf4(-_tGot`aE1%}Ma7Qf2iVdHEhzW;=laX+JO6Gh#vD9(xoZXM2kFHjm(OgY!~w4M+re1`<ZS>tUyKYLAh{G9qdv|$;UHfIF&5^4&6PWo+=*N-0FVaY3a|jH0I&cmrmxtpESZ&fJjgt(&ML8WN<!B8gWTy~7NT!PGEFq8p|j5-ku4$XWyjrJue7R$)W2xvzi}HLnWu)f8T+sslUZdZlKUO^_cLQH+KeV8Q}Q9%O6-Pia|q8q|Hmz9#zH$9j_0T~acoS*zbVU{*$z@k@l`RmL_d?WV<*Nb4$)#qcXO2C)zl&*(kf@hkxt1>#-v5Vcj`1lKFW}JsVt-^hn?9RP0Q?*ysjSnWlU>PWO}zY)}?~%gr@R#Vp0m(<$N7>M<roRL^9n{qFDVjF`A((XDa5is@kGkT{D+CU37Vxw}@ygr8>VJ_il4O<$j~4<(5UlI@&(Qx|q%-wc6|0zNpmtY)q_TtawxZrLvsR7@cXVcg<7BSL)-n=;V<zYWY_^c1HG`cJ<Yc<|w-B`>!gK-x``HD^yZ*XC9)Tyq=qTRozpQSjo|l`nf6>&6-9%JUl~u=bx-<Y?73bZpm7OO*kAA`%vGK%WNA`?tHxHGDc-rvLl<hnpQ<Jra?wB&2L=Z^k`JmtE$clab$jYRNVh5-NB;~4(H6Un<}c?j;FHr$Ge&mdAbPIr;`$EWl>x)6Plry%9eUeRZ*Lhr(<Q_l-S2reJi5!)$m-e)Q372_Kfb!y;mSolr%_G_iU4CQbqhC>Fzt4ji;>Z?;4HJ&-V&h&mw>9$Qnk83IL2dnxMcl7|4*IKpi}wp}+|Q09Kd?fI)+S0SI15I6#mPKoUTJfnmYLh!D3T6mE*?Kn4~h1gN`_&3Pgw+~7b0gAEZZoMb*o3j`Y&M6lq(!#UjAfgN`+I(#@HLWK(U8Y~MLfj}+@e%P?!#E1(DA~e{*V1Xgxfe6D!2~4O5!x#!<2q;m4KtZI);NnQG;-ji;Rk*k@(#=d6Iaf!Oe`?eU>nft%_qesPYNbv_R^)rx>_ke%|GSoJ)`*YO>U9+(T`KqL)5qqwwrBTIZ>riU@-{_vR<o7tghtK)9qGufsKS0`+0Am~-#mpSs6!T%-IewY14a=H5{ttjITFN)m{L7sF%zOx7N$swA{m%O&L~2Nh=>FtA~GXV(6kM=r*sCz(68-i^zY!vf~Fxb3Dz&s36UuA#tLdi5LA_)zJDV%Qb4>=gKYr4wm_!#b5?o|4E1EuU{Aa4)TP5KDE2w)4k24f3cl6Es<h>5hUKbegBJjXg))vJ*VXDRa3FIIh3^T^PQUs|cq$T79H16Nr&f3hmL*r*JdNH>6bzaLqy*PQCrtsFu%;*ma|mh+CJ`+MxKJ1K8{c!8Q$Y(JoEs~ebtcq%n2u9U(db)=Eaygx2gL>ZYv1{&Pk1$8ff*>8_<_z%od`0BG{~okJUx>(-1`*o0uC^!WOmr`%%Ci$CSW)087R+0YC<7)q;Yn<#Te&_ybAQKd17?GhldV;yxUbZbuqnr0O+~QyX`FINiB%nk&<Av23_P=aKHtUE#=C<hy2gs?@v3Yq0a3Eym+Tuwj261Cou6V`X|y#?HmX@LHnr}M~5BxeBCznlyYkozt@ppZFU1_o0BnWGL!=BZKtb}5rb#!=$z(YVyT+FJF{2L*}^OLazpJ%`n@#eIWr0;1l6_jKTd$TzxEz@KwHJD0a&*{_N2<fHQMOSkr+p{m?xCj7E0B2o-7h-RRb%IeaC}U2ttC4$}vPT;cap$s0=C5AJLSt#ZAW7fa7n3q)JS3qG0fVxI0tqgBOPb+E=M7t||hq1nwmfiGs_M-ia`Vfj5BlKLSs)GH3m@MHfv{46!E9!bt2)H8IafhCf?`Ca*$d&#4@0WthFyNH^cBn5}FB7Y^{@MtUy>G~KB<YkuwCE4N9TG?dd!!Iy|DqD~d^0fLKz7!u@_7^P0KHvFP@d#N=1O9CZMOma)zXWs%vZ;b`k_%vh}LvWcQJBQbxL4fg7&1|yT1^zKZ$)+?c5@xayRy!i97BBW8)T9nig#4rOmCQQ5zrY1o4>8)P?uYit01itD6NWtpni5{x{g3$T-L}RD4Cy$4@HBgCUJ_~jg79;tFNSP!ymwcvw&N0oGlD;eqznmwO*%Ov13Wt2zD88de{J9S03~nt(*nc0Rk^Ohrf?w)rxl-BCcj6{6B4eXF=0#@`dt#Wu?m3VBm7S~g)E2B#?gt6s4Mpg0ao(D1$O{)$Y(yz*&p6DV6B!eh(B7!{J7x$c0p?hpZ1ypcl&+Di4`&As)gF)z}PXMG#}xr9k!RumzX^?{#<b$Paw$D<`G;dJ=+2TrmG)P@<D*Ha%i`quJZ6tR_OLqa<UyA`7<|umCoUcMX-HA9YXv~&Z);B@-x7hhAyO4n4b`hI|9>0^&L%N=H`@VxDn0NOxo=X3=5h|KR?@IO8{&C&*Cl8qUTI-U6lxS_INTUcux-|u8mK@Y@*c`<rT4ee;}bKGPYW*0%W1Ig6y@_R@BFg=C)pKWUc=No7pywn*2@f(4T3my@P6)hs=wz9qko7;{ExnBE0lS$U8BvTTz4S#v1>IaBaERjHXW{cADTvK1Xs>(6Ku$c1;PS3#owFB4+iHU&jNs<#o;x5PabLlRn8^;Hv;y5tI`J?2e7Q5*M;UJ%w^pJv^W!E|LQ}$v|O3FfdNB+B#syJe!P0hgA_*@(sssJ%D42F!uqTfFMj|=}?pk)~X9ZHzM}zjd#S44R+=t-QHz=pE$9hvIKGMw0Y?Dku-DJj<*|&YOY4tz;BXy?l{9optQnqmx(e~!7{vA{jjp*{>8n$!X9j~43t-mzd`mN%uifMtty7I8=jDYO}MY{wtfx@4c4qoVaGIoPeGzRMeV=}>1x^R`K2;-E?1M3L>`LbIZh|9lzLzsysz#9Y)wVoP%DM?{{%2m=jOz?aW-V4d?fVLmdYA*8(AZm9i5j!H_S<cQYo){JI#^b878yo?*d?44GUcnp^HGGAp;e_;!nR~)|RnH#r|hkIqZELTp+$bFZVwMJsau^l*WR)?<vRpmqoAPq|GfhnyhC5u6(A!vO>Od*U)n1vzN~;W!~o2*|i#d0x*vc3i1)1g$<nbWw&lUuq^4F$7=yp|J_9<38>y;e_toXp#UBj5$G7_bRK+%L;i9|fo!Q7!)s8(Upr}m$#$AlWX$lM_)Opg>pmo*AHFo_`Ga<iY3W7g@_c`5<LO^+T*?F~#hWhOE!h|Q8O>i10|@uDPr(f8Tm+*0G6OcUs>~$gFEWX>D;=6~R`PT5C6XF~S18;TgrH`3-vP*skK0iU8;P%31fbq`^bSvKp5gJ+au(UOb9xWjGR+o0baZ5H)5u$r(RzXjm(SBLpSB4SldB6Lb6Y#jGW=CPWR1I1PkIRq>-WL+&M9sFR5Ecz2__xx#LZqd4}Lm^Cxi6oQlgJxtOv<e{tl72qU`Y%hFhD@Q6Qt2^`u<Dm0brm#gM=i<5I}NzTzncohm}2FrXqPqxfy;gYR6l#cs1fvuc@95HwtzAt$fp@Se~lu@rMiJ-0qb6T|>N`I6|&k4m0d#G|+RZa$j;#{Nj<5DOUn;HIrV8$>SK=0PmCd;Ok>Hbm)i>adoX<n03<Jk+muF!P)9t(m;gnB$hWXQ+tAqrAQM2so=dSTgtyl$R3;M_1YJvEMng^+x+ol{W$Jy3iiMpOPV&wh8%wzuE|1sBukUB)%J=M8;Eic_5EA1nTF2F8L)9)H!VdwLWI0T88it#Q4`)n4W}73X{ikKnb3hBTl}a7gS<ch~VXfbXr<Nm!mwdia9bC2g1Pf_e4fMwa93~vj9lNyGX!Gtv<WFAwB{aMCUUVH)Nn}pgx%B`a>n`sdsm=zI789&m>o4%QiM1ri10%i(QAO%$UrlF**ZXS(?xo(n5hfzjzH%zlM^N4d2|CdJf&>h)E;IglMApEC_wVBliQw<uKH-PI27?^qGtJFwpO(X1;YucG5m&myLnkjG2{F#U*g{&Fco0>uKWgw$vg{6H*pSI{d(G#=RKlHlIqSE21mVC8{QRo-MT8wq=cX*bb7Q2wA+z@A5t_Dnm{Vpr^qg&CF;ffCf39%^Nk}usWBw#yCb<NfLpAJC_!dsD)TS6!hLBc6f&2?CJO3?KLUubD1`;npt->IR}JtK&<ng8@QKJD>|NI^nj6`6UY2mD2q8q_G^VGgw+Uo7YTQV?T_z^>Fjaj!5H!*$%_Xf7nchwx(`GgqIxUtTwWSH-J5O7cLmj*97FWYV@W;}VeL-=Y{pte@s57hZ$B1M=?tIm=CQ<PuXh|NReQ7yp68M7kjnZ~N=?5%0p@cE?}_%)SOAb-d<ET^%W8@V(450s!XKHj`GGD~kZ&sr6Va8a+UA8f8H-BSQA5j#Exgw;WosNtwp+7Fb%3r+)xr@vZ_Km>EQb|vWs1SEDRj8*JVK7O4laWa8!%%@@Ges^BKcJoyXg}$`HG5iAfSS@CQdGYzMeykQ&l<RkLBnA%RfL`&2>jW|NG+390xpWV@~p1k;Wcl0DCv<oiL9vF$ff<Ipt?ls#%2Q+-FQh!#?8H=?;6H!QBSTb^xYohA7~YYy*(7kDZ9%YB>iF{3c3h)vP713oN*@ccvlo`YDOQ7-M<DU;=gkf&hX5oMo%!IY^7!!PwQEN6~~@gEWhZtRiRV%ldnyd}P#Y@*`j|NPvlj2z89;EAuWad3Lj#a;8it=(Ju{6rE4GcE9?qET(StRm-Y5-Bv!Y#rRHp@14_DnA%Ha8pe~FbK;+r{&Y*dzGHui`ud(3P#&7&5eWm|L{{nI@teL7oVY9@A);RrdZ5?wI4QNz%R;cTFa*Jl2jvWgh1UhP%$cw=U}rjBKqfgBDR!op>4=0O7s;)=+;wrG%OQqcS0=DXA<;*cu6tx-x-Sj(CV9aYAY*ruflhL<1^}o_m~MLrEQZ(^7!{^&<}NuyfQSf}OUMKR?eSsI94Hi6lcqt_*oTDFV3!mx8M&{%+C%d|{*``4i71U>Qob@qKQ{E+vx-!y#Hd24c*`(@BE@Ki;1dLZ9%dO{LjEiq4!7BCF;2QkvqYFo<06er+afRO9t*dHUt=zi(;9grwM)+V=!DLbLPH%JNiq34ib(N%-}hyT+yUEka{;ylBhA53&E^yOKQ9!I?n^p@fOOsT{ZYsE*B_pgQq=TSYSOR%)~Zs}9l-rsdMix1^~#_v205!6*!O?z)B1#Li#<lGUQ8$a(9GYpQr@@iLr|Tl`q$^eW1rrqh7CKxZQ@H|+Lc1`{{w|3s6#7jHd0bhkTeDpF%TRgl!&7uaX1)5fZ*l>BT>?kU=|XCIu1sFjv(TQAtEFqA|gRXlBCc9TX<>wjX73#FEG4Pt%X{_Yp9Ca*Jl_oT_#J@)1-KAqmMeam)usqYqyc|>v<1=<bmzvKww)~3wq+)C%xEp@G?*Qkmpq#|690C`<KX7WytRehaaPw!^ZI99Iu1h4yvAQP%ns5<be{2h&+mf2fl$3+~0`|5#X3=BP1J9d$c{}Tzo=BKyuRgx$!(HivT5FB}#XBE{d8me^;SKh49K%cYKkovr|##P4Wy~vT=a;BB9_kLM*CNQS#6^j+l*au_k4l;<+N}N*wpjry>r*y(6~DDhY0Q$kbFa;a=k5P9=IkJ9ym$39L!N<ntHAHO3Z-?OBl+JB<~1R{W{KOv5)yO?7H8z5Mv?qd%zh+mBujcIc*hXSh)EFur1jkQcARP{tnOQ>-0kRtu<EXWS^k;D_!&2%##XH+1L+)kD)hJQ3DI%p^v<sO*Ux8B~h8R1dR15`t<8$JIeG&_!>7dY}U3d?L2k-TtU5-211Fm!Qj%Y(X(naSyQ+9VH*S9@z>iZqip_R!G1Oy^Bbvf>{k&m_~>Z(J!b|t2PBB+m;y53B%ajn4a%|(b{9vRP7jb`w02qyo9|9tSCiNQL&>gU@x*#-r-BkWYKNg8rxZ!&wA}RE%-m8)-mp7T$etH1UyRCK=%_DycTZrKtDpri8%U85rHVNg#Ewp3N6qE&D+qsuF^5G8|(#I5evkY`nMqY&x-0$EgRqpZbEiEm800#=0#=hvC1t#b{&fhgoOKFbO_l+dh!W(49|^FrzG)>txqFWYSt&|)W7yAh3-sAhsH(lgE-l+bozR&{jIy~l@N*iWe>z~%AN;t&Zr%!s+}g9_Gc<XWNRTd4PNhPl@vF~g$tNGYLZe;AZ{;qcT7`<2r7)-UGRQx*9wxmT14S3@Zg39I&CbCw0;82c#my|<~EHo0>2VO7pz~K@U+IvUFW<5&A(?lnc0v~mQ#|FoE>erbtkcHf7~$mV7_}QnLVcXV-%xeF*z8O-CF)?XAD>?rG{xuj{;WDmJM7!Z<_$)&^!=6V)}n*4tU^3r>c^IXWa|2T5Ss*ugjizssP+XvV?$z_qeIkMle<nquMLHZys*#<5SCuw&z5ZYl!|&DwAcljUX!j%1S9Hw+p^h%ee{6S@@|MY^#h1eE8~>G1wG^z%V<CCMww$;LE=bg(k=LX1}(sQnRHpe4M`>agm``M2@B~QB{~jfte#KC{Jov{ZSJB6TIxdGqX;=b=#tx=d=n5!46MzeYTU`zEySi8(^6{)L!_GL^v%wWGsGy43x+cS+d!?<6f{)VQ;N>wYQdnG7WjJAP>U|-~YQJ4{L&)bmoJoSHHy*Kphe*+6Fe9`X5_`G)1BM+#9k%L<<Zl<!ld1pOj$yR5;)~Ni!877?47-Qwo$dveR!>z5#U*w5>6#XDg5W)oTwEs>}eUY=0q2$T7IGKYRL3paCe;6^-k^fof(FLS+?90V)Z%nR6T=5!J<~jxx#%kv@plsQMt%`LLInGch{_Jhdc0;|$h0Iib>QzWM!itxQ4gu(g)!po6q4MDQ5Zb_%mHTs*p5-%?^e`+&2sX{9v#eD(Nv3@DGzc<_ow%FEM3()Y7E^oWb)wUlPaR2)9@3dZA3i@NXPsl!}N^JZaoh67F;j>4qoE#mSqX0|!3Be*(QIKl}A6h}a$PYTb@q=FrW7JESe3lLfd0iM%(z@@&;gtUL9m4IvxSZ4fD8T`8d0|64H9D?(wyJdy}ujp4A)o#Kl8jrNHFm)ik<4s8T<j)n|dH;IH{#`l`x2EqE3qL;qh=olb>WMdrXS$k#H{urMuDj4fOf;s<7ms^m!w*D~vHJITdKgV}_o$Uzf!V$mb1B%VKy+Q(%6>Yn+ItyXkj<a7QMF+3YOI+h2lExXvv_ZSyysUWsXX26bjlI6C(R_myk!vm?HhoWgJPA_@|y%xd)@S5<IAmYK4!d`>GPL`-=YebGU77d0U$;OS`ZeNrV;YKW}Y4^?AdVkU=*Mf0S3_<+I9{ee$N4Lk-QBox0Dql&=EAW)4`P^Ea?o23+;Z5&2?^a*e^7>a7RM42m<$!wca5Zek!>*ZoUfR=jKHv3TBN$YvLC0xVy82m0%OwrDZ7W9sQvYXN0OhTX^JdB#qBf1E1B|;Z5>>qvv^BGg4d_L6(0&j0pkcje)}Qhr_8{P!#so7Sx~>06-qV*lmv2-esm^<N$Iw*p;y*e?&QMG#=|S$g0o`XCs|_vHOr!tO`K4z^i>hs$nBo94^yO!vvH47T<mVBf{qRGoiD0BSN%t4sKG{HU~`bq7kJcJW`U=qg~u>qRsSfsXD@+M*z>&KbKklvqG2omQG>D(%8&;w9lN*I$=$;z|bY4D^&Q)UB-LW!vZVzw-C2RvMWzLM7DD_mfyNvyy~2CM~V)ZQY{a9Z^7ydnc6ATg!yj@4~)U}P+(>e8WLJaE`VqRF<dXoEP1|m{Fr%IGWrbPx8y#=J=?0IRX>#8=Hyz{2VV|WdJ7fyG6f~7(x&pt@yB!$r4Wn$3F2vx%>cN^;N7p#<hnT$e(Zom0=to}FA%_M45MK?{XLZVyN34w{b&<>#C6lZc_E8ko~T3HCIT3Av5O1mVer_GiU*dz4T)VcL=4Bz6~c=wwF9^7S2GGk?m2()>1Kj(GwQ55wz|`*y~_eWs>0_dfOi|?bQ|XvPcy%Agj%cA-OtZ>w-zJkOyk{0evGgD-WDWvCt(m8pl;Gsd5a?^?knG+t*|HF`nZ`;{CndyN*1WZ%^R9rNa&{wwfzHttmj}?P@aQ;o!Yj^B2<e9E%tfmDo-V;vU}w!1h;)8s;@_tv$#u(R8owvX#8}1>Agt3X>PW67Rom&cvu9D4~+vmR+(g-JGvWbmy18114kKYNABJ$(`vU|o1iOtQq4B0i6++a^zoC`eQuL#do~$EnU^~#`yWolCHkD(oixOqlgE&-y~7+}IXjvFTa^}Z`f_D-lq6{MwT|p(>AEcDb$3R~_f-Nb0e(4Z!;6}V1j&^oN)9qKA|{+Gd`<jfeq3;zFt|DEPv(}RU1x-4LDxib?c6Ip@G#_Z)Hl{%i`F!(BJ1DUguZQ}M#ziQshwOt5%HwhnIM_-K=5Aw2d=y*phM1|g+{V)i%Pk}CpJwBjQq%#uwsYkC^00j_SC@#&h60btP$(QX(_Q4FQ(L?xXp2V%W;5T@Y~%_$U%ZEBCrTKK8S1i{-vx84Aj!UzdtJ-=5AU-vf@v}A}gGSxHNJ^z^Dx+4XI`qGR22oQwejC50_xPZo~HWd~&@wmw<(%2GkI0wIPYo7fDxCcv{Kcy`MOZ*)i?HI!Sg#jl=j0VDp_Yr7*O8tN>h<CFjZvLX?tVogF7M>3m5NsnJ)WV0Zm^zuPQGWh^-7MCUkid=w9SmA#94*XPz=vlHM|yot2w)(RVA8P!@qZU9(qlXyhNzJ?z8rAaplCrA=!#w*f9*0-@~rXHh)C1*~uQF&4)96Ol`kC+-rhu9Rk%ZiW7@ipJf=cIkEg#?_N)GR+GeR!;l)dh{!N=qsd)vI?n$EmDzwyQShfGp(F*nh#(F35+UY=5MYLa?trK4^&N_R_m&Dpyyj&`7cM$-B4Wil@TUz$O6F&=bpZ8TQ0k=%}T!Y#suIk$%%*9s{v8%-(li|8P@PsYC9;MyTotKF|*ExdR-`VwWX#w}Va8c80t*OfV&2=-s10&O3E7n~LYWR|K4Fo~78WHdxgr{ud-4ZP!`$J8xzQMADA4Hu#lUI>Ycb<os8n^4AP5C+(LRiu|pp_Axjwr(!dXJ=uH1Q-dV=H3(r!wv(~c(gBom0QJ-Z$UF;DE)e`bx1w?(iAwl98v~#(@z|pg96pZ4rhvVbDh$dTi-#dc8Du6ZJb}gFPvE_7yBS7YvQjde{{T-!(nBkn29>0%#1<07#Bz{J+2E-{*f`%1fo%>#c`%aF%MJ$afo`zX?u}ChV&mv+^;-_vJPP^PY<3tg($5EY>lfsP#I#2wYshzCrxtPX%Lw{WUE@Q+0{|pAdh~Rpsn4DYnEDaxb+d^?JirhkeE-;eDzzBeAi%HU&RRHmlrq6?7b8N2Zt6^ZQx@7olC}8JJP4<-qqi*=Si;x!rQ3=ucKE_3J@biLa74YWHbyhjf~gq9&jFgTs2wTLP$dWR%uzJE-R<4+6U?58-Ve5Of7wk*NlEUyL=v)(Kk$MpOcxJ81_HYQq5&su)iHv=0166hRAkP6Cseg_0J24j#WF-zG*<4Cl0$*EOQlAIP%4JRHrdT;Vj|K^L_9oB<O(>~WLkr9A(H%1x7B6XNZ%D#xFU2Q7M4eaX((JqMp^*0JGqUTYIAOaKT^xN`UXYAB@D&@1`RG88q3r%vN}XG92(JtB#AVxA-QA<Vo?>!IZj1jLe;i_wn3ltEQGY#Xx_ZS%*&?1`&9a?JaOYOc4Z8q$boRMXqvN;fq*Ij=`c7c{bFnoDJiW<DJf4%OF?-^7dli<nzk!aAI^zK6b=^{(NS!iG_7TXWKx8Jff~j-&_H!Kk<(nZ)dO~@)^QnVf&>X3kcLO3(az%*EDf#6xJ*zPS)`~!d8i8unoEg834n{c3{{}r0}2;V2Fb;M#4go#X}OlQ8jD-Enhs!a3@`~REHq%S(qUX2^Z<351lkI6Zl(X`reBLX26Ie<hK6YkQj;vwqN0ICMM|cE5+$k3>rWL?&{P#qNz-x|jRXE-sfp}W6Y+Av$h|ZU6(7w>fmL-0N(%f*7gJpKxVqift5XfL(HN?`5zGb^(kxCex!`n!M$e=TA?%hZgn0c#6{k!Z02i0WnEKdwF7=-TUj^wZ{<PRRm258t;Xp8(G|a-wwhgKi1qG#34>5?rU@j}|Un-`-U@~%OSUE}y+dvI1&8Vp*It>w>k=CVz5QuZ%x+Mn&@5r5vs@+T_C?Yg-vGsFxC#$p7<ivQ7s+1}Ao!F@Q`>4-$SNFp7u8db(1ZMgs-HooSP}TM0Cu=JFb6?@#b4ak3!>!e2#n!IyGwJjHAG5V?H9n!OboP@hRZ2cx`Q5x$Wp4U2KTuvugC9QhG0LpC?yv4b&dF#d3t4O#X948-Zw0Y8*+{z-%o2Cm(%yv6ip!oIVY!hNd=M-s(H;5JHqy@&Q|hi`g&r-H%N{I;OIPJ)TPq$ct29-);U;#)QSU=eO2&P+E*tS8%dy1|ADI}dL&Qw0{hAsTq?w*o<TNcM?OHA*qy$6B62NjL*IIH&C?}3Oj-vovG?Y7O08)mnQ>|%fEupAgZE4L2#;u4P<|aHC;KGTu{=Ps|*8`Gtq2kQTX8Pt&XPyd|H6~6(NF>Z;`^$9|^;vRUV(!nX<YDEApiqj436<D<i3kF`o^>-up74n^u@S)!AWxz;b@E66FKwnK?_307=*wQ6qQCe1SP0uiSJy^Ook;fYA=k;t4n<`1DRN}6^Fn>Z#Kcyr=vI32GH5i8&($hympdkPR2bnO#<xZWFF&>~^X!$|_r(<uWY1ckal6DWXS))Ydu8HY&$!E)f2J~I>V%?-=}Z|y84zprD0EC^iaBLC5JT*Gk;&X%UV1tK0u;@@t66HJGOsReUJYw%R?EQr*J93e;ZhJrBLgG#Wj-%A)A#OHrub}=?P{mHJ8CyusNAninX}YP2J$E)K3ja`mA2XXqA%}rW@>ikt*b17IM}9qOiZ-5-<dMi?JGBNS0yL!!-oUuuBUY+;^ISJ-(EWMC#r1_8kwd9WUSng6&l!ZzfAkcV7+#sQpS~vF<n_j+Nqqakn$w1l*b=F{QOT+P%z1;cInDh5Y*2^{KrJ>qiNiwxVWfzX<~pTefUhZs8SW=xel2K6J_<;h`gg)Bus2~rn<Zh0@BSk*(zePh0A@sm>+w~yYrG$*=jPbmAbvCeV&l9$9HDf{OXJBso6_;wW@Q(I+?=XMCL35^MLL3$7jwoQ8C*Udn(6nygZ~>wpJ=cbt(dRus^XN?k3mhv~@jOO}eXf+Jtr+UCzl!X|R#H0TY-F3&+92X(0LlU2r0Fp*jF`w5H{xSro94fUsZ%g93$tCTggZ3#HCE(Re;x(SvzX57R_Zf)auSgV9#Va50#Kc-<P>t7=sZQn{Rpib_h|6QX;SCQ3?0sWb?sZwRI!An?&?Nro1S7QM1n+{$dXng*I1q<s?`Cl}sZBWaBUb<>3;E-I0IB&7Cd^+4%yoTsIfFi7`6tCFK57R-8tNEi+jVPs}F94K>X84P!q)?C^pq)E_UiZUsQQKJaZlXkV0k&%X3_X)~@F55PqjC_DnN25BNj*kZ(3m%dMNuTIB2ZMv{YU1ZYC|xcJdU=wbjGTwLQFK<50z#JykVzSABnlddL*4^~D3UR8cN$J<(#YA^5RpjF&ehy(6_G$25TsGkFg%WgB$F~CqVW-3D@cHZOG}wcSKw4JQrn<1xv9%mq16>(VrSw?imdZ_LA#iGV?Mv1zv`>q)#XbwfAQU)?VrCZT};>Xl%0HxDMOEDMDbwGlr6Qo5up@xrLw04CgOl@#`v+5s`^&Zp=vYyXKvq2#_+b0dnMEUR9^4T&R%Zj%oHmXmNWTF+&bawcAvF<_x;~9TamHr%1?d8Z%(}OPmYt*w=eDil$EG7ma1CYAm{+&Pyierl1T&-fj}aNIX>41WWq{P%1s2t04*4mLQ2RPYK$?UzyJ^oWFP?nF|cimhMi4TVF#V<yTMu8M%f`=v;+n*7MeMzCEvh(fJ6ZJXeh=c)UdpQDuc0u=K1V0R&5)5Eq13~aH@Fm?&wMuMF-P`WLXaMQqyNQ?O)LkU$J~E83VQ#R8$E9%f2}Z7mzc$e4nD3Z$8&!u32tz&--soWudw7In#Xr@)y0ztOy3H@&h~u5P3K{6`)Uc>EhJn6OR?TOA1Fqjr=T*u@+Ttazn)*PLo}y%xg;RoIIjR3=JT9DRbPbQ@zsj7eX5id0;>|d1csUphA{?fh@zQXU1Rz)^xqCmLb>mY`3yn24q+t!A2M<8MGv-4E}>2p}eT)+B;}e_`Zs<`^_~O-okvaMYLdHGWDmszrQ6@49^4f$?7NJh<YDxt%?J9HPJ)JgSL%~>J=uQS9W~qj#LcY;2R2)K+?0v?`PG@e4AeO+@z4fC*~Cq0X%f{N6G52$c40C)uF{)Sg0(5ma#CA1(r&-{c1dPAkJrA$VEp@o<1wMg)g~!;@uzcdhn-=U(wE!h`|M88BwZUD$FZtS~`$gM^9zx3Wd_B%LS3nWjJLFriYl+CYHGPJ42L1JKidt`nqt1jD77};XfwD?X8q#()~cr1aRiVl}gddY29&ol{ioXFRdly$SzWHg0&@m+-h)aOJ0%5-iU8SC&Kx%xZ<PT3^777U_1`2rx=TRH$BRx!Fi4!E5geX@ZoLP*buV_|Es&;M=8mLZxBw!52LkE=7xV~N=A4)<r(%dWScirv|uo^ujjxUB0i1vi`jFH6mtr^LZaYL9g#F%yIcsC(a~7Ye8g^f7zQ1n<U=|vqI{p&ldQUx-@~w-zf~s2)0E2G;+sOcXhI>nf#UX|JZQl%g-z$`b`#sgGaHNFFL#32#2UG+r8)DL>rV1wb*88nuMMs^b*t=@icuLl53z6n{Hv?vSg~6g{)I3ezNPf5+*kLe?b#l@ZG?r4bsVN{yE1L#(yA2zaa;lHfO`#^brax7!j6jfVdF26XEA7;?+HjoU_uddVTX%@61x?2&TM6bxpDY7#2zztr9o6PvX+WP<N~Szh`T>ww<PLwnN!8#?FfF`Bx9c^4I^Oc4?#vZJqh?&>HUXhWBCgJcgPGlLpT7%I7B0qJ2INfn{R?`xxs(ieSFtH%};y8ZnP-(tpE}tT*=(mfsvltxZbn)(n{I`S<N=}PaVyy>3gBb$%Hc)Wq2S^7?WcRr!GA@s;E+?q$rkKhkaPxi_MEPz5LjqIMxV<sNyD6O(0*bE?onOKD9&lI!8O*=()=JOE`Bn5AzrW8$m=&EzGh4V8FCHUgCwDtn{dB(cj6oPP7w7a1_7}#c9FBlz4`_A($6>(Nu5T2%bn0uA?O&n`PS9YYVcv`5;j3$6*cy)b5F8g2TbF!ImNb>&`}+scLI9;Mo~Z%a~0n)7L|cVBj9CIFIp^FO-$!29u8rfym)9?ICXPA}#py8k&M{+Vhg8$@lmhOSmhL<+$}hENdQxEHm-XBp)Bi$ORc9Lsgj*ZRYG63$KXO<-K$~1=#r~?I3(4O|j@^EWq|apoI?(FLgBn{xVtx0^?T9l+jhGG@N~*mOmw`PWW12Y#&-;<g5RgvO^|H2X4QmuC#ZHS~O(&Hk1K|r-Ibyp{yJeyX9xnSMA2m6oZf^U$#h~zvbEFfX9*9Ag+0)wyk}O5`v!yXNYsQyFO-quaa;)0QkD-dYF-ax=~cvQ<xw=ODAvE&tl?4Fvq~~#7S3Y6Fg+5)#A>AV(gf9T+gA5utG#0@nEhX2LsB!qwvQE`R;c(=~P*+?mC(kPn-HBh6sD>thZ34iEw3tfv|65f>x2`Le@%aYLoukxzDcB4Y2wL6Xkw@c8AHEU_5atV&>Z&*iE~SqiJP9vp3d&A0=d*FjaW|!1}>22oqVplH}$sok&USHf5<Z=2d$dsra^e&fJ5*iRRKilkyfEQmJw85wz_L`rEIs6X@|oAmV0t;sX-Dg#nAvJF)Rs-J@Jfj1aZ~+?w`{<)YfS;a7X7WY-$84UI;Ga7NY)wb50t)RJ&zyVTZ{W9SvEn;zRz>n@r<4b@ufG&8jBsEJQ;iqUNY*s@?@ww%0_w_N4A3E^{|I`<jq5X<q2-bt#18J$$9HDO{U$PiYq517qSkC28LT2AMjLn*KoHS7N*%>~V&Lci35802}3tjGaq=TYeCTIsEGuuK>Z6(Df0<7;yOyh>|P!ja@k`}+aAVEn_@niHcR>gzBOh!sJA74t~9w4*2<sI_OY>7^QAnK!;EAQ`^D{~On2EAVY}p93F(p{DAiIUL8nF_E@D?xQd^i2_vP8&wsM59_ha(`uNV|2SbK>%ix<cX7bCpIw1e{0Iq?{*^c`$Ws3hU}7>$8(^zuBoyO#3C;I0><1NKrF-t3_5dQG=B~R(2b)KtynmLUgLpCEa!SzBw(w@%z7qXqQM+N;Fi_Ls80r}Qb>+6>S$u2k%8PBQBmHuz{;NjkPylOm$TRC+om(KuI6-}Bk`p%eq^$relL2BEFgxN61&>E{`iX1c4rLokM|KtWBdXi!HK~t~;KMDf^o-b^f_h*Ak^8;LZ{`>FkxS5PP^`Mm1Lz&~Y@?%7pJ??LUVj!YD;lRdFGb;yR`KtBI!8c%cH67z$$Pzxl!?=41)})y8X*^HW;yXWgh;4eviprB&ZN8c+nUWAO7C<~V81#fEn}5^M%|OJNwAJ;lwh5~YYewPE}k}?0yM@Y$+ntrHtvg{jviM<+(9$w4V>WtRs*1Zp?gy2lGWG0U<;0tBHNw>q|!rnK?2AoDp81gP<E<y2e3RZCsOZ;ux&n#`r&yH@ZJIByj+X*?Z=1PE(Qgb5t>2#N5Rr<U3qphj94Y*!rPk*e0}r#Y4LrO!|i;ieWESyil{10=~OmUbjP03q0b^C1Wl)z;5L4_+XH@OxB;m7Eyo#NbR&%juj3ML00eQ4?;vI}F@0$af1>CXS?h`fVyP%I0?DgE2I`b>n0D!h3=81~q@5X({^bj2mlAq4N7Vo+RqDgo@*o=mu8c$%Xc}&T-}HEiaJuDWf}t@bn0QRMc=F5`yQJv^R7<qbYkoY-Mo=_uvPnZ1$15ExdxYDn2>91jhERsF$+qdaW7*bU@FxhYM<$~Qd@_<#TcVZ$C}cWjX&Jx9<ZxN{mH3wZC2$tJfFY=51(33o!_RWUXpV@@`e<3lPAP=Oan_0p-B$-RJ+6y~An~V7?H2%d(=$Rs(x}nf55+Y7caz$x#F5c5_`esq`Q_SL!BR~7<7XuA6(Nw>;bEusOx{J63+#P%YLO2YI+vTN%G<GA3CQBqiY$fn%;YupphTwWt<BAaGrnvlXIamM;l9}V{TE}8D<(noiYa}GE2}U%ti0}@B{4F6EGvA#cpy=)kW{Od;Z)@C+$h>lRt#_&C$4r>2LHV(QAKrFUyKYw+hQOw24_RYfMm8MfK_KA$4O+?eQ?75M!t_X;&4C@S-(Dd_U=%tOGn!}c#e%3FRxDy8C2x%GhygIvQ2+GhAx?b`c{x+Ze4UgY!mqrm=&;7#oVH=*W2kqu8jhKf|(*<B*CW<|B#L;Dm1t<Qsg_bF4Sy$lWGUSD<f&M*-C#v)E!%TqI}qFbW-#kkG3EcTnKpWt*M8`*;4KsoMD8M4l+0AdV<$kF4Q5~jgQyGG)M8Bw*T`(BD#ggigC@xJ>#b+!#%z`ACS&t<2OcFZO}w)b_!tFR6cgbR=bc_s%3VO?B1v%+j;WXR8Wha#L#aTfysF5cet>+e-UR~lS^I`$7g?iW`wvK&R|$y+J)Y=QSt@BtD@@@L_{IO6ux0vVo=T*#YPt3x4fr5#H^&eJca$Avoc|5dUCE`W!=wI0{$!f<nyTO2sntNzzRU+K@LkKrNKa<5;k#c(wr!#f)Uo81xbwZEDR$`)&l&=g8g7P4q5fL1=@3;SzeHqA&x^JZmUDhe7$Tl>Tut#Ea8D#eZZK+HhBP#+NXCJ6yKOBaSJLh0skYAZs=i`2}1uXS22k0z^5z_?Z%O0@GyU-$#Hop`IdE%fcy~mypB12j(IF;%)Uwz?s6*UD@&2G22<~5_9FLBUS@PqZG}EX)qC}&YL@lwG{`CzDZ@fJ`7=|^O5~PV0R(W9`SAOpudr5+KMy<MJhG#DSXdnPhS&s6*9FL;fRe&2c3^1PD5L*Or!GqGkS1zHiB!bf!pOJdxF|d0H5`>4Su|%18T(~5226W}0$D}$ExfpQy$I4MZ=*_?`rfK8iP41W&3|y(*XTeQ`51yBA<%s~)*l1ux!ckr4&>pM`*7rjhxU?x<!l0$ZS1}v*55CWLUSldwH>Q=13Yu`8>>`-kl#GyzOf8YdTOch_PigzeYy{F=tSUZDkiO;-S|HYvemuk&%R<WQ1G8$j2LO!Wo$u%7S39xY_h!|NUW+=xIZrQ-Ah@8AKD+;kB6Up(@BN=N*yeCoX(z(o}bd#R$eFVY?FfRg&<oRwuW<7?-R~*-C<|*S1D-09`P4q<(u;yg+FqeCgI=*e7aL_PG|!aw6kc>w$mNcJByTc&2~cY!3qc^I<~_)dRlDA(l>T<9m-KIk6e~mfw81Fe!bm1cxn=nmPrC^DH3&30`8(22_tBlaqsw*P$U|UE$L1y)DwX~7XtQ|{O4aRHP?qJJxYVcnQ>g67B9L0gFNGSw+USCV8rYTtAUMi7Lj*RKJG&PqrTj>zDX?9YpF`ut-P=y)n3FEPG-D;Kz3AP|Db!pF_>SHQLo&#<gxd<c7k-e>c3r>V}s)zNCwMdh0~m;%b6yWWl=dHSw>*e@(M?@Dk0knDmK#jO~Wu)Q`jnRTK-+5$7zVY9L24Xu0oxDDhUYK_pk6?GBPGWt`9vG^L1IEs&>=|`ar$CK)rB)f-?gp#jTatD6kzF!UJ=Oq&OIeK$ODRkkhoUk&z4V!mhta`dsqaf4mB12;ZVv3r8(fC>I}I%4*vrlGiz3Q++knU+$A=n)L5TAXn;k+PS>1x#KfTJ7(ECkOfmqM+%XdK-jA>5s-xG6_Ma63gmcDa}gvg_aGw$cD^Tjju15QL9_AYvqw})$|xXTwW79ntP&`5&=!bg^<vO4ou4w!GxV){lt!jWag=K}Q4I?g!u<773TBd<mG8$n=C7X*&IJ|~<rM2at&o4)aEdbXm2hk&KD$v+OcX;y$xfyG*JB%UECG#Wp(`|%nISfcDl8QGqdV5!2<;&3ybQuoC84)h^HXWHcM{O5Qe!+)6=hUgj$?dkpg{PUjW9jV77M%?P=)kis+g`=qyUDY0cvM%OpWX=t9&5Kp(SHqJ#w4NLg_VNEzIGF#YNM(>_5>Z!`6Sb^!OEaM2;2J)qjJez3|u5ww(CW?vh@sAxd#xm;!g?=?wmTAz|iMk4%SL)_96NYd6b`);Qs2VRJy86`Zz{_dG}ZC3Q;<NNq7x>O4W%)j&a>LNHN8jzQ)dR9nssd5Bu;kdKU#o;jvWoe7pglahRJ38BdyZiR!oOjas_2){e2Db9opu(-E;?(omej&nQ3nXdCl9!bG#g@-KY+kZu*?7P7!{EP~#5u3Nhd~1y9dVC{-&6=uhbG7|_(#L^o4*6AxX!PIAK0X~Tkjvu?_OiL`qAIKu7DK0Xe5GWl`AW|9ALz!Bv5F3M*1ry^KrZ!QjvC&@Q?fJ10EL<t%oM-krJnNm(UNX;REL?oF6nQgIK#nm@W-KN#x0`+BYBL3jB8$<$X_O6#{;G@Fh`l)5Qy(r^jE%b{CBnjQ~5z|ptVjX82iYZZxBX(Fz6r^a3BpV#0#%8V{xCx6i`+_`JsJ7%H{?R3jBGet2Yi^x}wVTm5hLQPz5ML7@lPs5v=l~GcO7f#^NgYBI8QNSrZCa15+NpI7Yw5L?c#yst{B}N5PROPlBumI*7cA%JAT+rN4W?7f4bJ!=ym{Lq~SXfj0X330)`hh<Yx|dnZb3>mq*V%#%rxDI~+C?_!f4GkO}H^~+4QhyFmO?SH>zVqOHHv9Y#5z_)6R%fyb(7S#K@9YI1do%3wLA60|iPfm#z%v(aIll}2`!lV`ihtJT9P{jJw9R9SaEx?lAUDaTIKPTw<@=hPmjwEHJj|bH};dN6Tn>B^VR)rVqG1{FLu!~pbfw^v54a&1T1EN)m<m)AY^czYnUPeu=V=+4CGVx~>(dlP;^tUyCxD!j1yuz0TeFP|u3&U782d#-fT%JhC7G!G7KgwD-wA0sJq1oG+j0i{z2%Q2g;4VX{6k=7h_J%=s00ilDbAyUC<Ov6Qj_NGQAMbo^HfvHSF7mJoU#0z%vZz^dM*Nn(nb7H*4fI`l;uO(Dm^4GjwRS=GOo&_ti3yKGYTi!5)5b$w>c_h0Eo)1`MuJjC0*=fy)*4o9q+VH2QaoxP(R3h2G;y)GJWfRx2Ha!7#(CT$XnW(MS-D7GR?{hZ5(=WiFbgN@=|I={)5J_5YaIt6nbD8qklvk{A^@G<_xZDFw|92C&<epTI$|x@*R-)4n&|Ro4$+Y;ZG@kr_%9OEZxsV|SbQGyOAx>tk43KsyFKcv!CWd{?rQNlC;-a3019akbcLY-PHE3@(0>;&R0^9%%6BL9d`Jk(aD1#OVFYkXbDVP4mvZ#AB*)?6v9eoPA*uv@Q%J(lrgHcyPbysa7$wxk(w0vWRS1m2pG#K<Dyn3?)$@ORXb^0CYbeuro*({q`c=8FJKiK#cMaTtDS1QTqkU(~1TXwaZ~la)sB9}*aG2l|7ECu*mE*9=O`-mRYX3Y)EO~fabvwQD?uso<T7es?Ld)^*PWVqgIe14lVPBzQPEHx)4UaHz4YR5IyvQK5r^v@1C`?r!3mK=nw|_lPESMgY<LW{UZ4zO^_fHxlcZj#iOplD#BU7J>Z$y=umW|x-?m}<i&ZziitPKcPWwUrUJ4p+>F)VBHSaw-b)f#Jw7UHFWOC$3wQB6T?vQesBc$rhae}hlU7hMhyxv0NpA^^6Cqc~d8DGQC4Auld7)lqoC*GT)^h)eE^H~KAGfSERi(ZNtAy`svQH&eh<<i{W#rbh>_1fK@f-!Lrt(x-@WrCd1=(*mNXguWPgwfQOlzqsjHUJMPeza_@mcdBdGa#{8-{q9rt!fL6yKH9J_@~x9vrxwD=$6yZwV1e351J|I9*=8^#A`d^M&JPP1Zqt%j8oEf1$Y@ttcUqF3O?!Pvs{h7kUtA&fs+iuoQsBt7(a2$g*1EQ_r)&&d(q>6j3ukDrFJdVo>4#s)7u~pEEeQd1lv+h{<GB%c5o&i%fx1z9bPF)gE>q3jMr9exY+DCya|)Fc*O=i@t>+E~qtXVyOpa@j@&Y&alOyrFYrMoH(_>>%*%fm2-i3-?;Sk=26fnQ<`K)8JH_MeP$(i(jLoY-$mVV%^_Cp)Q@Kr~!+SVXzD5f2_TH;#;NUJ=UT5}<d$hKJHhDX^ERC)I9&ZZyZ-+~4!3;tFu<?NC>ZB03G6AyRzRv+RIM8VTsdHiF_X$_7*hm!oqQ?9IT8!F|`e-8*h`WR@({Y@Ld3l<m)vXAd6yH=ZxHJ%r_EvFEWjI<_;KPiva@Gr0wpe9n%=V8E4DP92*!UQBCI)c(ss?1KSQd`xv(?KV)m;o@9G7mEmwDAqucO*JTr{RtY+!Vk$gaYr1o`#d4;H;tSXB34KYUa6r`(sK#dBBjcllf|BgI8)RFiYL(_T*~>S353*oW;y#VN60(_#-2VG`~!s_#lJQUNpbEcuvuz9rchsxqSD?nN35%m|uptxzZEGp1JC9Xj4MWV<g2i)Dqmy3k&e^xX$pUVDoAKT>^&tQ*1!pDNsWXf}%2Nl0wZr0xK)&2bqECWx6lBsS;s4@*JR8KU_Eq@KF907@w;+%ss&6(`2?0ka4$h&f;ev@US3XW@QF~#Mq5f;YLMVZZ4R~xMfjB9#tSNa&QIq`p8&hBl#_+P7yI^aTN}0mP?d`Q8MmCssO-S<_CBG*@niMs#?n4Jy$9~fp52Le^UG}H!PhM166-`VU|@zD{!HPGhRa$L=2$xh$K1YOGM7JM71Kewo$8Z^IhDGhA{;eR1wyP*_N0A>P8HJK-k>_4&j^;IV0!KKyne>^VEx$tw+j>({91{pKYlq3|t3U*<VdiCr&sBDXeu#E6Zaf=g}o7#xXs9l0x)>k<dQDcq8`x$i@}PyXfOocmoD-tmGs-vHKSWZZxVd02r)MBFbb1lMla^Kw2?}{`sPnRgXEW6gg(?PsV6r()3rzknzkHPz9?^?f^2eNorP)4}>L7y|@H@;tUS3t^Kti1mW@X#<`m?g$wlzOu%sy%y0h&^n#oDKRRPnKqOID*yux0YeHRM5xB_db=fnlP}PW)UYe`6Qz3d=*We1pbhG+sfmDr78l|FUCXnlztx!0ZEz+)}B^t;w(n>;l(42@FxY*^oQsH|?U){k~rl_1rYm)|&FQc5|zvi<Cr+}=@hwV}|+oPRHvvgP*<h;%m&kETbcEk_d=-d*CBpYn^x|6UXOJlXt+>2<jutq_Ji)&ew(kC9$ut+*Wp-|*P#oK$9OK9h4)*f$_9^L24Hfg@J^D&G$BojVHwSzx=A(|n;i(A?2#1rg7B4zp;@j6S?;6VjUbCV2V7RCB;F!didSeyuBH9(vZ0AJMjG9Iu0xxGCVll4%^u){+`hE~}j(%e2#DWfeYJWyOsOUdcn2zYl)`5`dO%cVfP{qYA5#G}bhvpJtVFJd^<KJ!|WlqK;TVh$>|;D>^R{Qv9XbxdbKxgH<V<g&fz)bCVunADPXAam7}+s^#6{Q+O<7&e{hAH5nOFiz~12;f)lBW){ueWlk=YUGSbj`QLFw^N||Ui&jW1sp(jw&-mpUYT2qfzDTDx}L8s>7VWHAv{~Yu!W?SP9Mq232U^iSXLR4$z0j=H=SL8R`vXNbMU1#SFwywA{E|`GtW;{Ri?U|u9mI*=N>V+X#kbfggr03_U|H#JMxZ!Ar6M&s5{~MQhomXBxpsI{@$2A3@R-70gYxyv6(Iu*U_)G7uPe2Z>p_AVE~>86i&t5yYo*wwsnoRg$l@~h^R_`AVH1J^bv9@a^rvno`dwG*Zz!Yg197@F|U}Fr$SQ%rK#L-OqxnS>T%Bl&K7??oeD;#FfT&J`rjl<Uyl(@!9YbNER6gPtD;}#*!HO`Qq;(_4e!byCm3R8c?3f`Jh(mJnKaY6lPEe5g#N&5%r}?tyZvr$dLy;=uqM!P)NT$C0Wl?UT5+`5+MVx#t7yS+vNylN@@6@hrx>$uzLEu6^PJ_Wld1ZdEd81aJYim%FKG(O`yg~?#3WD)3{*@Vjb$yCAecaMBqB`6_OovhKZ%4JuFz)hWM*OEPAG2B2=Z>PJW`Su2Q7(0X)s~`@Y;MQq9+R^h3UVcthvXb%2M6MxrR&c`O9>+Up&GUXS*X`hlyw7q3_L}5Tpn<g0*OK{nej^u(6mhAd_t`;%Tmsu3Czl?2;DpzaIx7bOKl~{Mfz&z){rUHzaWMWq^A+1y8#kd9LT}z6UG#(YNDDj`V!By*_g8s^ph1no$1EdKKBq8ntN<Gm)P`R)LT`*1WXZg1N6Ipdm;WuB>7ts%eGaE>vKBFkZ{WGe)XQ`9G4oJ^!+9myrS7E@i(IyGP^G&wqaZ0AJ>;NI<KSrkak^8;p;HjA(l0Od9lvO2nF4Tl;l=7)lgEK&=e>v{DYV$$P<`2<`_J0|t0-=sju~@*-w+g~k57*#w53q$%c<o|N}R>Kf3fg5eo=994c7ZgPL3C&zmRl^i690tLXF+wm|2hBoBuL!k>p8#ARQO4OQEP{<o!4Q!S$tp)n0^QY_F308qvR`Z`7T_iZ+=V2Vr2x0=Z5`ojuX&H9?#)DpkgYP14DS6S6KCH}J=Sh>Ol`xpk0u7_z-6^J7&lOB?vDXs|YR6c_dG+aA$0hEJu~HHPuTIf1VcMFv4#EwIk=&VP!<P^$TP|=<38(^LQ7lJhfh}dT@$LMYjB|I88~D@T_bv>u#2qn0-#*jgX8h<1%)j~e|E@_?1-jMoXlWN177!=`nq1Y4f|}u*lNRvu)+UWLu9)6pwe`|h&!GWGSZfSjF;KLVWL%dz$a732YbfeqQGgV-qNe>}R+I})$uY{F7UL9sCMm9D?8{#Y-Z3&69c<|Z-u!Ykd(q{`xHy_wHA4u5;l>V9xI4i?@E2;P+m%xCL236xx`)*bhU+v#wupP+N+^O9VUrsN5{H7d+N1^C4dRDrL?7Yq-Hs&+nN{l?3<}9_%g(>xt>;k8d~L}4V+2ksI#Xu{%Pa9#@Q>W`$aC>@O13q_F2bl$E2APV3CctRv;$`kGG&Mv|IDc<u-d6cZ{lA&z}mM7T_&O@Mk2a`91n^#cRE@ZnFj)5fXRLGR_1hcNzQsurShiZgz>$Ma^NP!Jn8=L%pxOA#w|}C2Qao)b7X8kRrT7{n_johO;0dpDolE$E?qtmuSg63dVL)!0ql+h7}{gh0sEr75g<#zeq94}=+?ZB0y8u@MzyNQrm@#0c5QoW4;q>%4SNo<5+%oImIX3Ip~f{TXhqjp0^lNc64~qr)@IOwUyAc!)HXv9+~7FNLv;V1jo=}oUo@*iUV;S;0p;oma_K<`mPIkqW|!ZDO_o~M$_PRp;QP=VCP;zGWB#myN=tQ(F+!sxvSV*#kztbeae`0Z+-fHZfGiH6Ykfo*j$5FFS_=3zal9n34kSO5pst9hO@~(kz)0@gei4)B${be#4?reULyiy={0-V_5!8VzUq-GcT##0M;z)qq01D43;f`o2G-zOLUa6m^aD9Nma$YM*v18Lo046Zxp~_Q+vA+-XGV04JqIs)_97?tpO}#scN@;|XHs-wl2iMc9o8=jDD>$y$5Mn;VVF61QGD@tSc_9MwMvf6n3I?Mx8bO@0w0NFS7RX0dx!8%wNN?0qv0XVRwq>M*NUUtxGn!?1jOh#}@Io;sKY-7VI0ExSBgI(#6@vR4g3flNo5XU7qsbY&DmADEU_w|z9yid80m%E*wX1Nx>Xn_S#aoL^hz|_2JQ&2CsuGCuOrakknOBey!k%T0Ac#=T&UD*E0rv53DO@aUlPro9k=`wJ-D+``ySAVrtBdM$$yFANM*KkAYiFRYcTCs)2`ar0G>ItiX4n6h=|a?T5;R7C;TRoAIx8NXPg}HlZDFL9rcSDre5jc+Sbhy4vw+>8X?+G-EHh+5JSVl<kPt)VP-tGeqa{b?<K;dZox-uqm}JZt`Cdp572+ZQp)89_&a|UgOPUrr66frCPz$BL#f3t@$1>1>kF4$4UBbur!nX|6*Mnk+fk18}iqo0B{HzS~zkV>pniyF_pA|8h)&*bhgi%yhi9^TxR)!ve5ysYlGZ@X!nuE_iIZ)EPvI!m|tTDQ*0HTC+Y2Z6Lc{i;>EOHT0l!Nn1n!KL6j|)zF<6HUW{iZCc)a;m{oi*}g5#kEzt#B?FB<QM@to0(a{Os(%^h%^eJxq2;{G^Nc@sZP4#zgR$wMZr8_`uiuIC>C6VW=l#AB7eBgxEKZuNDe;6I;p<8*Y9P+Ya`QrG|PxM$v4Kc#!PZLn0#GnnmGHC5OkaPHozBhYE{at&o0BGv9Z?M|RA|wiy9INc&K$Puj52a!~rd(iyb72y&tj@Klzad2g|k;CDf5s%e^qDT)+ne20=~SSw@xO~n%YQ?qOUgMX-p7@>CGA9C<!ZxP(xy~zNMNhD{8+B1fgGF#Jvb0;SPtO>Ochs!lm3@D_Z_ry1ZqP}_&!9#MzkxTXf1esYpDL~*4mlOelr?Jkp$Rj|=u~i>p!JmG3<b(Z5WOI=K3?zI#t{S|v9<=h;{%9O99V*tC(0`N>G**3d`hZJ(Yn6Tw_a^<I_-ckuRz3w80y|vTG_eG!Zzv5#iT0Qb^0Kc>AXvd2f3Ab>*p`KgYqx{A^|lXw5pY?HqEH+``b2c)uS9yRAjjQC>n;T5N7Kc1)g>7_wP|GuPqY3;?NF2J0?+ukTRQaB9a&6ky5@7edO53lY)~%!`>N`(g4v%qdsFcqD<KsW878ZFVT9xpgQ#Z*=_y$-+(XcU4mwSQ{xA@spiq+hRH~&?x6F<S3~BumZ%TlCA>|@G8Pe`Tc7h@$3u?mfk9;dQf(u8*Y1{)5_}((p##k`rdIrG`d3a153RC?3i5;eb=pb=uu(4B?gbWVTV#m5B@s+#h518s$HUe{V_Dj8kwdBiwW<O5X_l=cQ;@dF*P|ej>!l=;`HEih3h@yv2_4Cu6?&>E2y?DV1#{Jt@d#d8^F*lp?;g6fM$!WB40+@(8?ISk|W0j^;fM&8i0OoJxHtS;+t52`QrcIsv3{ZOV`k*4N@_^Ff|Ff|g4WLP&P@Gb%_^Z$iwy=^Hcft3QQi_zj*EWS|hwp=29j#2r8=KU+<sV{xc8=ZdOm(LA4<=23p*$WgwjR<oC}cP)&-L->#_G_G!jg70P2vaDU|;kCwo&d9wh9nx{G!j5=+;!ahLwCB8p(+06dhp-qMG_;9phR`doxVY122Rr+KP7A7-o`pmsP)-qP?}%Gh3!;^AT#D2Sf*mJdhNFx`yGdFiRCj6X!(at77Y-WO(K+w-9x<83k7({Keh86iq09X8SdlrME6&2*B*E(4;cF(hzb6%ob3G`8o=pQMAGIiYnHD93x~5Q1bOW^#{T@4SgPEMgq$TX)rLhPuz@tzOk`frAQ#ab?nWOz%{UV5SbsX51bLs-!2Mg>Ez>YKY2!K{CY;yPIjtjTuF9%0dL`M7s$zF?er*QqZDE(lhA?|OYX(4oCwKn3lX-105qp$Ht%(F=***RUsfiV-xu#2sG)cZ2K7`j)~TiUmADET+}$VF{V4HWE<h8OK_s19g!21LJ(o$tDo4xproZ@RbQPQOZ!es#y?Hg7F}B!M2cGyhcZhLU%S)f9ue1|(%(0(N2Y)M-G$o&xkItErablmF5#nJxfb8r@Zva?A(w`#mj&nB{KWPzqp7M|&l3#lL7(1Zpp7&3S0H<r58swsc!whr;=6vjWg+Pt$1fY<lzq|gw)RR;o^9amYbE)aGJ1T09v+4gwv;0`Mr04mC{tt$0F0v>lp0qBhILC6Hbt$wU!Xl?LlJ>hg1Y}1B`Wb*1Z9d}CTH&!q-)7GRyw&9^^!3~jI70TOC?062n|uf$<{t%!BR%Ueu#Lgdd2^k8EqB$*HiC?h31z!XQORfEBAiRD512bO?k_2tXT}3=buC7oBQVTZiZgjE(+r8RA2<aAn!BGKNEfI;NjZOUHR~}_{pzi}PQPEAfnht<xrs0>Mw1aC`y@Qe^OmDV_zWm)xP;fii8FU7Y^&x2SeJJ_0uz_}0+%*vzr9weu%s^yYcdVbU`@8jZbX%?TXW;#PV!>2VQ94^N$5gHG)xt+9R<YEaj`=8ia0)fN+Fa&v?NBa!34oPL70`<Bl<nb#jxBo@!q0`@&#WwVjEvP%q4;9o~k~hoeAb=!b@1v%p9S&Av9MY{_+|BNFB^LSS9|u>^*<ymNX-*N{6+qDZi1wa*XWo0wyQ0sSIpPn#mO17_E_Ku?p5<jhB^T`AssAmLc#f3yn?h^0JHgbBLV&_>u-&lqFi0?W<(h%?m^$B*&acoeJtH_Ztr;PlJOur`IM+&rf}#Q3+<1hRn9`@edz*v?p;*$MsyU{>PWBJd$@H`tHA8ubmE}eoCYNdHet;C$q8Lk;#u|n<=?{{fDaCkga2mn1IUqM14|H*rLa-f(NfIB7}CU%)D}bkw(Aiq(4}L^m!fFwHHns-h+@lS7E5>m}dR8V6Bzd^i@Xf8i6D<0N=TL2+is@rZ1TNVj^?WETLx6u}smwP2<s;b1N(QY;Fc6S&8n=)FfF2FLypR<PO%iL=n}G)MB97OLXm{SA6rEt)I?DY064biWtZQ?^NLXEDr3dx^!y5T}u2}XB0+K6CZI&?*ajAm<o&tT$+!aY!O?p9&247oNtnA67OqRsR@a<&fKL5dafO(mFR9Uj-HgTEi+gf<yE!YEY#{!$XP8bY(5K4J|$xW_eqkoOdBgdygMH=Y@x#-tt>!R&SrMcQ{SFN6rd0Bq9*Al@G+@IWL&2d_f+Qs$}x;aH1nLrG_cB?!3D~PGqSUq>g^NoBKULrssoH-lwvMJRZ}K3^B92i#lvxIQrwk`wedFObuddxs`0WG#0Dvkfd(rhFB1e0eOjB2l$X}tUtHoG9JxQWLFG)02WXTwz@uz!`QzG4%SYkbNBINjuzgURV>;;K^g?xa)b_?{%}PE>9Yl5P*yU*H6B4Cbf*^{VWX7>Y*71k4fLqx1Z-HiiuU&zg4*p)NjRlv^Tjxvy1(!%VhbZg2M7bE4=!P?lL;;2*^#dt5L3?%_KL9S}bE1D5O6|&vk`B>)J?*3}vyuJQWfNM+Qq=!?&p9c-l1_rsEfbX1?V9$YR=8STfKT^!{RLzpf#6jukbXA(PY4Icsn%K=HHsukhG#>!4RAJIlTd178&W(^DiBFL?M&&s6!?pZLLMk*bQqU7V69>f-m<eWEO2%c`#biOkV=*;8Z|}EZ8G4TB&#V1c2k|D?B%?w2Eu5*27=*`oG_)MZ<2exCZC{!t~`O2Rt$T`2PLl0HbLkNp=%7Vp-#`AIP|lNp-a4Jx}jY~ia;9>GDghCIgqq6Ia(n*#*4sA>|clzARjXDw$#EP;?)ii(GPaS69|>an-XPRRJPipvSo|LFzT-Z8(JoGXC*(CiH!5xNL{qZM>m-*#W?@CtPTQtw8UN9DU^haS!^Yg+F7u;S~wZW<5XjU1q2S`|Fqg+ac2l&h6Q9roI7RohMxDBLW|R6r1|Fb?}~CiRITqrJ`u_@Li4<j&W6yp-DqVvCY2JnB53hZ-+$8yyUAc)7{k{Hd>zqIj^HGLAn)j=WLoJBnlnqH=Fqt|x8nCqhoKVoPUH(86qt=&%rH)r@vfOC9Qhv8AO-}l%StRv%Pmm?>#9jp+rtuin*FI0qOMo3YXbkpX*B~Ohwr>S;0ycBPdvaB4pLYYVi7c^M^tQV5i{8W)x&y{D*l_{9%R)_id4Ry6y?94!BhPY34lTh`dz|;`*Nr-5?Ra_8SXMo6&PgZUEH~8aca<GmBy-KixEOq&CkQ~zc0aiD}Z_r>CVn?M~62^!o2*u6TMf0$`$ltmOu^nOb+2d?Z@IK*v^n^wB2axAX&DJiuQlV$fKS~gpzpO^lr>JHruG-7J5;5W{M3Ap2bka2$bW3bMY5KK-l*v_`y(J*=i4VKsPYa+}Sshh;kzt-Y{v@|CEo{j|{)`a<9XT_5sW69QW@{5+xoC9oA&tnO((jz;mNXLRfEqhVfZ2^57Od_{G$Nh2CV{zQLkk*^i9PtdQDUpg5R;SmNs_t>tt|C{~EhOd?53D7^SQIe;ps`cDFp&&$VV6YAeaqR81A*ous%ivuCf<Z!$!h^8t*ynPPLS@QYFez2#c5j%aT%U#Z<Ol6Ak%V-8`XGP&9Nl85Fg-#CB$gtUVoDJ4TzGGoyu!FmZ?-UUaarQ8eE>Rcc!^(CX`z?{z%t@hYq+mPK4<?n0{u#EM0_U3>rlzH`^5+E`VsBQqgDEuq8{UV|V#k9Kxt^u3iWS1I5JbMraQ%w%LNuD*PZohv9>D(m3J!Gl@gWseLB<%t+NZX*Wcw-U%@@9iE;AsTfhrgFYh;GW(XH5OFFnlL17_#5hcv`B(N(D;o0Sx2EVR!^E;U=;3m`^9yXA@unSM2tWca9xOQZ`N9Z--1heh~gov2zCpO+CK2MYr_J}q?HHjtkJLX=>9U&(5H=nc+mc@17N<E}Cgx}$-+td*SsdODf?T+2vKK}-jo36m+9Ybn>8L}(4*jc^t{5#*40rxuJP+PJ2LL;mv*74y(3E;p@<lMK4RI;CEcB8LK@C`*A^2`caPHkh}lw4}G&hbEk`Jrp>pCUnlU_1Gvyi3|%*h>R!bLX<MpEBX9x=cE|2V3Ov81<vvENlzHfJv~NUcL73YO8AgXppM}VYI@kD!hX+3@Nb7h^b#);^0t}R)bPlnAABEe+jv(s=|eFQeswtjD@jEU+_30_LG9*xhU<p=P4_aK*1{sREW`$~8ta3N#}KN^5j%1S7J*U<fy|s~EUF|^4uhv-(M#&H^m;ZSYlixeuFOA^k@rI{)HbFW+8c}G?0wo3TwQNR93ub2{ATMquedqWMeG+Q<{UAC5=;(j6c`yNscZL%A6gl?r(WRitEyE^MIc4hHy%inlCLfLXBqGSNtWxG>>iWE?oG^;5%)BcHbp<&gF%k$|C}OcsP9Ntov9P<wtq@LGA~M--w9R;rXuS-ri6Jj{J!ZN{TH5tM$T3N>s1E|_4KsPv*DSI6DbZ(Q{@<_4s5$^?QJoIX^`3oR3s7;2;u(&xC_k>2sIATlnaDbjt+!Iw;;5_XCXoX{tzaR8+*{raZ?YHPb0LxYG@3`Ynn%uAu3xFD>CzMhO?eyT&t4ynKFvDJd6`dg($y!AXt+MSlJNK3;r9r4o*1v)1E=uFVB?W)YgjS1-T604pnKc3{^3s(+z8V(&ag^RX~J~{+}V+9g^k20z#+Wo$Nw`?^CNJ6GO+s=M!bz`7e=(u{J4k|DYLx3+oV>Tge6`#&&AA=`n!*8KA^Y#&=Hc0|U&+0_x&qC_yl3Ms2{rz(BPRBglf-)WH^RMc^a8J2wpt?H&aFr)xXnriN#FEXQ7zM)aFa?}+T)v@`NIB}w6<Y9S1ifKmdC0)7H_0@A_719pVRoHM@10_))9RlH)tfD9Xc#tD7kO0}6_%vKT=rZQ*{ma_rFqLKh=7cdg4gp3U3aM96VT+o<Yn9y8gCMYlu0y>@0j1(HDtiXm93aq^Er#LvFeE$GtLw`8qn@lDZhIkL@obh2kOiGDfvuGze5mzvSW>HnEtuPk~3P>BeaPaD2E^MhZ8Vv;nFg_TbYEhgBUUuyEAw8HYn4*D8By!=cYSayE(4fieBLZog@p9BC7)VyFaF0ci<P_;)o{6#jM_-c~OGC;2JB*U{dyOrP52BdfBK!Qo-_J=ecthRvX7EAP)R2v*qN9}QMYFoTBo>JYq$r|@Lc2I>>kP#%Z)T~hT2N3MnnuwmD#p0P>QZabT2Yn@+>o5wsLzS0$i0Y#%44zHQ9b#cv8a|np}8o)+b#9RK#_vubF%p)X@mdpsf>)jX#>Pr#y)LwS!7t=8EBG^D~raN2F0)8`t!y<+2R9ra|qS(8Z^Cslg2-7)%0<yEF^xCuf6Cji|yK`c4F|1DPzS5s?-LHH6f9K5pY&c1yd|9y9!hV#`s`dGOJ=_C=BC#p2yEH=bk_9*`~M9>>`YY`9#%fgE8hny%DhywT1<as6iFeV5iYM5)>2^%U{k0yZLJ|cAL%+QutENcYxy4S;>;h23>pc`J2Dy`^~5Ki=83jePmc{;XFwJX}EY09ngsi93eChJn84y)WyfoXLo}fN6kD8ctkG59MSTkEYQIDJ#@c#ZnhO`rsp+38Qum=6(Jf;)nG{Hi@h)tp4F+M^XkQ>H&d`F>2cUk#woP}`}g*VMW2}Lest21kF|V<cL2G=YOwu`iVbTHZWZsf29bouXpGG#;>~8WajgONaFD5xXq9v<KAd5KcU79*4snD)5f&N<Bwc_wq^&d(1!f&@Z>O>YolA|tocfn-f^RX3t#qz>s>pM1IIE-G@u<Zl%~r`)T-Ti~i3477C2gu(Z}1z2#lWk1F9KtEKFq5#!RF0hHjS#$4n#5LEOaKS%hr)kr%IhD1b;Sf$kFrGyxy%V!~+AirGzU-wHQc99mn2GIr4WioE%c1qjq#~opwDQjvtu^U0GLZpUH{Eu9B_W)rvH5ssjqugwvtbsv7Ji!a$-*6FAHq>|l%}SPam$!Yp&8cGxjRv4}Nf7h#opbiBJvMHi({ip^=MSaab*hEE1fMYUjRfyE%&W;+viCZ`r4TY+hB#K#t4+kKLAVw7uU#vD&n{a`fACyH@XoS}Tes$P57v@C3Sv?j5s8QeC~PHSDy7IBiQYPfJ!E3C1&$wf6|EsoPRbz|wpba$(rN`;#F5k(>9I45OP$<n+Tp_X_m3>Y{V*O3c`tLiH5%O%QCK<B}wFRrS6VaK&Ac2%ewgW+xtS0~{lYD*4*kmPDdyRbHs!?aDbS)u5`A%0XQE(5HpekMX3svMP~t_D@qQCkHa!lpf8M{8nv)m62v&n7cz0G-;}(W+W45*nbxmyL2A{hRY#<k7#OJA`gMWoxg6q`dfS;OAsdj}Cf`KBdgy_%JG|0fuE94UA0_b#ST&;zATT$wf;el>8HhCVWx4|7P#`UYvA3==0T<*$uUe{qB*OIXrF7NLzdk+~0%m-DBVo?c>prI2=xtEbpCjG`{#?2X8`%esAIwciJ9L{pHVpu**nkC9(@sif#ci`L~A><K!RuO@^qr3Je_zlI@7AvTww68|kjad_S{Wft@$Wl3<%VT{3+OC50MM>#8JTQJAhNj_a;WvLgS~f1^}p`SX5!n<s3L42;bpaa~>%>Ou#(7=+ys>Q+Z0TqjH2rdEe*hm%a$Ig277TPIlkaBTkR#q6Affn5@gpdzW$jz1m?t}Io_ZbSq{L6%w!;rfYC8IlQ$M}jX5B%t(vFv>Q07H1jb#i{FSRCgwS3^|;4H&wkWiw&|H8_{CC={%=hlfv_1(;`tFFjUK9c3T!SvY3ylv&F<o{tfb1H4%y+00k9Hz!f|IU;rcmD5X|f8FrUqjO}{%hLC!xYUROQGJycW9L0!xl@`nFMnrQG*v+8`5QnF#)EZqXl`BVuX!vFANE7ApxEf(1qjo@$@Ta(f1|}1^12|f~Wbo!w)z4*9>xO|gKszTUY%aX1I1@3Ds2ho@VNGKoQFooK6_=};_+B#$S@#}+O|o7`%0tcOp2eyEtyyF%R0^~rolfWdon5F5w|J#J<5TGGdHa7y_rAW?>coco;%OO%Rf%j@<W-+s6ItdQm29*DHd0G7`TXa6PMyL2?&&Q)H6@JO71UijK+yer3>|b%e?|#<@Aux^&fj0H8>@C~INBZAh_buodvG><ZpO7%$mF3u6cqD7HZ~y8-`NpTBcB*2*p}OONK@|)j7mOIWi#@jK5V}iP9Mts1Y!zz**toaOxv_g7aVqEf>clZ@$(={xySA~>`xk|;dIzzTN7)kc`jf)8tAI9*7(x_!wPjY>BF(WXe0=wO>4N2E}fb{-vEr-(kBll1kiZ|!2595)5XVbx}G2bd<%Y3lEl?WghOVkQc!G%pL-+_sO9Qfjb~kT4dnI`wHBdD)p5nd1MKL{y>!3lG1};z=)-k(^WC4ASBpinBkQ6=gIdw~CUIwOhML_F??^^A<zY{)R){O_G*@+<2kgnXe=|ZDVg|HfgFB&wTaj<_ylLY+1>ynnHh1~ji%;cpL+*E=+93E`H|gYyF5BJvtQBCt=F?A#fn7X*?y(myx<&Wmln%X7>hAE--uC(a4C7ZGDi!y*zwHnTvZIs<=YxDWCqALb2_uyay025_gt6Z*WdiZ7`~8DQ?|!&L@W2JpO&$_3VDdnE_?sR-sww6EH)GpOl*RWA%3dia6-ntP@n)L;{mmDU_coiwAf%MnF5S~cpR@CXE!*qv36vdW^KR|mT*Kg--tEcRlaj%np?QXUiwojjGoD9p?~OX8JUBy#5D<}D?rXo#8T1J!RBDz4#|!+Lsh`7Y*817)D-Yg{T}~I<^)l-)=e*up`s0M&B+dzAWzzB`<sUk5?_#8s%Fh`=iUZn|3FS?W5PgUhIv*$;o!vO6GxYYc$(Q`yCY?+u<$=!l5TASxBh7R&Ol0V=W>%W^V?z4i?-$$o`NPZ<`npuu;`@KH-6gHi*Al{p4Zdt{LdfsE{zhkXDEUpN;FPg-Lw9HD&o%f>x`gpDKWEsceINh<ApwZ=nEp@t8-14CykEcQ>>h5E596~>Z;#E<IVsKcY))nLLv}vPxWGqc;A5BVVA!I{unV7{sMPleKAQnZ5CDTP02~}D5{V=dfiz9SDAIQXVu_OqPlVJsJswmMAp{L2$QVE%00S^GkN^Py9P?r7d_uYUzyut|`4@c311Lnh@B9V1z(*P_>J&-5@ZWp>%(Ig~a5->~)bJOi+QvWUW@#BOjqdh<2#K^0TRwb&lx6A=v?onOKmbTqs((=j-@Jd$%Tl{^_l(ySE~QE;R7YImg4{SZ@-6_9bnDz4q#&=g9RsHku;fMX$uvgJO0@;nJz)A_3WId)T4RY@;1F#zKqlhS))ffteDW=t!VV9jD<M6HbE>GJFNg`5yivU!a2iqImO@Ie35|Ue)qc7K!B#i9BG(h}UTt)stQEVo7%%Dfi!}7pK%P54jnTRN#I1+tZk)-uxD%{DfD<`YTqf1nF8<=P@P!0E<!qzn325b&$S9jEA`O>yG19De(-%ng9#pl@7#m{=li_=l;_^y?=N4F{gDVLu4oKqL6a^ZtJTHNZBYVaMB$9W7x_%4H)&g}=S->29`{fC1C9HzN>P<H1&^Rx5%U~;rLRyk*0btPpcz}9oos_TU)MHw$z!gcEPdu)=mcCTm`7gU-Fx$ZsxT~tt;>?|sSYm&19*9l>Z@*^?;+JOqA!R<&iAkD@-fp^2Q?Ymbba(M2XhlB`2bhHA0W`OOe;RgIanQSkyJ}vFk3JYc>b(n{MJJX}AuLlC?V6h7d6=t$56DM+Ir=69s8s9vYVmYq+I5Eo4%$Y(&5}E20{~7qgs^~VRnA)ga#(;0F;W%`(#azf%ok^fYKGD?BDyF>Xbx!;2IS`AL~c9i7+PdoL$U3^ogd{`!nBpD<>$WMkYiM)Emr!x!d8}>ks?+?tyan}?`KjHpW$cy3e-NRB-T)|vXNuek{DxH&7DD$=~Jq2smRT+%axAFt}&I7eWfWb;piE;%dMNQ++F96U_6?mZM~aqkF!^AtCuU&O|f!`O0&4VFgJB%!v4pY5dq#l`|8tAMdGB@&sbOnONwZ_(S!ziW4j_bHWNVq-+-+~rPF+Y{J#bikh^LO?jT4Sg`sP(4qUB=Lf)a7+%Xdn4uT9A;U`rU)oC}tp<Ym?f|s1WHk<4W1CQF-xT5<=A}D7#2K=CKSD0=|4g|t`r<f%jR()K^jXtZ>=Mlu^hF1uKWUA$xnB?s^<Yj>YGdb1NdP{?{NS=Y|<6{LMC1iQXZKSQ}h<g(n5ZvIDC7qBRp*T#qc<)8Nrc7|Y?a;Yo=|3~Ajc-OQ(%Z=CIH78h<XZ`3BBCoOs@3geMTe9Kc%V5mIa)rW*K0F+r@D4HkmNx5nRU{ZZQj--t{pV>152SvpiPC^7#e^GOH~pa=t9}-ZVWp7GyS!XPz9Zqx;mQrv%D*x{w{j7N$PYjhG0Dezco$Tk%De9nR;hK+GDR5_wT|Xt9MlN!j#;yFNq*|vb~^eoj8JLD!z}f9jdPfB7EIuCN;g8q?LBDpwY~twpQ&W`w$z+Hk3R=s^mge=GPz6=78bL?HXhVk5PRzA|6APx~@_g_1{-QK!KTpn50FlbZ2J6pI?~a349Q(0z*muNRHoW_QN*HP4zK=7=H-{y~|OPEuW10sKUUUY?v@!v2CY+EKM<4$}S2E2$enm4`_muX|8ikg^Oz+0zd0IW3><s=u;ie(En#Zz&fGH7<Kk3lkGb(Z@1#xsh$snE^T7gg5g-TKv&0njAo`GAlt2t_p+Nbh{c}>nfT-Nd*~_(PhP8Ps->;6z94?jMJDGr!6))tdiR<vr~2o%cup2}gjJ6{`ztmsEbJLpnIS1;gLUnnR4|zK@2vo$MD&dd7G3}deVjyI%O&8DDAqcdw505DUJ4>5%aKgtYta)|Dfmgt>=6f#CUu1=)rQuL&{~0f{PU@kiCZ3`k%ggm8DHbY<Vt(&gyXC#+&JUl|0Kl8^D0(Ecl*<m7ZZa<HQw3xUU3lT3H`00yp)<;YCo=RC5U{EIGg0t?eX07kCEJ}nEE|%dX5LxMLYfNM;7O_LT$y1Hz%zMU68W8g$QZS(Xz^itQ?J|qp4wF)qqHcbpC01&Ew!a5L*->RAvjJfnSQfCL2H~nCteXezEA60zB{9OxINs!Y*7N?t>-xBH<MdEZTlzMo6Al__s`@X=!jEN3fEmjX7sdv9PK>tm1v1REaW8+roIR?^Htt6j6rz<W5#?+q02@1T3u(&S`#oDXj;D=s^_ok-mgKTKe$9?q81N3Yi8wn!Kbx_nq5#y>W_iXz%RmFL-onBhgF2;12h^0~fHb#^g%Gg>P$xWA`rPo~=d+f0Zv;;6_M1-m#^;jpNz6(>le|+sX<G6Wb}8Ie%M7L+%AA&)1ECL#R+fs;=wnv}6Mm4GCCN8QiMQ?n*Aa=RS%N?<;7f#CxXyn+%7A>`qwScWt%NZmy1s>p?}dGJBOIXVs$2kJ<Nc4wCdb^(Oh}#~>ZM`JazbuUI#~@+K6z!G^$AD%O#*XivV8*b0t&NGv-LtowgHoh(NJSOeX6DBo+S7QEVyZ}oDJ<A@Q;7phHY$~b*_bF_+2YzYy$&o<i5;zQ@PLZwDB%PBfCbdR>pNbiXZptcD!{b>z?t0tu6$QqWzJZ(Qj{KLV82ZThzoN}b3m}0WntA&Rr<1&O@Xh~X0$fn@ENrE#_B%6x|yuC5*TqP*B6KH}EFoe*VN&aDO_|q_q_57}Y$MQB_9-FX7E6~^T@Op<n*x~p_6iI-HpN_SNEgv>@qjeG@F^J%Ss#D-EWsjHwij0XJva&4+n&;J7OHzi(u#2eixc6b}xJn`8O3vRRgHdA-Z5bUy73p>?b3s_U?6se)+S@S~lgMK&23&FA5?`KtUdhIn^*PL;$>I%yG*eKTc#_<tQQ`~<i97_diIlT=TVI}cd3$r36XI2qBW&$;cz^o!Wr~k!d|((8+YI>bvN52XhY6uS3BK(^4RGDSxi;}<Oq5RTu?J>uBhwsxFk$!dAeWFCj|poV%FDsHm4Z)3C$KTG#-MU_)6c6wv5>CRN|+=0vUUtfd(OLOomGgIW&=)Vs3}4qY**I)2DZn|NTFr;KqbZ~_9VP${@V~=H1c5Z?PKN*3lctV>3I~o^Zam1R^;ppWbP{eNQ`0wB8dWb`8`1A8{}N{BE=E%Kf`AeNsHOdlRkw}nP>SHs|NLcZkP4cLR-kTlg(>-xvuG-B|`!X&tiFK<lr=nQ08pkL@{~jV^`EiYDCigy5Dx*xR}?oKgi@6YqWz2F~DW2t2Z^?1hA~+3Bi-Se==9?PyMeZoTYrrZkO9P)<E^H1*sfJoneHE2<ol!+LYbq5nw4jt9<#<A?@O*-NgkHTqP^iL{yd>FDdErEwYUoj>RinkV6rQuvv6*{>RXk1HNj2jVy6TFzuNk!UA+p5z46m-F<cqtrA~w*9KcHH}%WKw1rQ8R_VW;%NF6o6BGe!SR092T%za2spG+}&>^ig*}h^(PGF=ZFPo|-?m2776%g;i`JHAqs13_?9S5)LvibUc2+mkJo0p+3>I_XqKwOh0@SRE>V-zZwkXo!Gv~U_>MBsv%Rb)7FX9YxHvm@9RSOh}}7U{X)hPy&{`TrLO5&fcXmWVnCBVp!^%9V?UuIVWXV8>*XNYu$mB~wgF>)`|MMskcSUo$e-o|S>=N44qnLBB*a{&&zDZGbZ4e#QR|NwkU%N%U5vJ}oGtZHfRz!C#k)LojB%DZ~J-G2m20@Lp)!jDb0gWPFx8)?lxQ8{YsG!G$`oa`Bv4o{E1K2geHE@g;G(UmWz+aE!n1skPG}e%L0e*ucvnZUaj&bM2*J>E8a9ddFMIJ|^I(y@Q+ltlP~}1nHc~-XPXL7)ZB{y--!94}2AaUt9fA)QKwIeDx8?{jQk#1}_y-ca?=kSear?bgunxj(xWYka#3H8q9wty@D)p;5deHkTTNSEa;>!l!IC@X_}YKdAOz9$epe%{=BNrk>=->o+a`Nyv{S;_!uGU39-bOx5igqR%$5WO5`c&ndPOFepdwufX&+9bpHCngiMZJ7%d%;U2c!3xSAruS6o!t3gB``ZqBYG*W4cLsFI4WIL@aNd<j^{jJ-7%P<{1)`|7Q9s!i<z*f>HPcMHDFeqH|*4vLU1N85?1doO5;_H!Il4>`96#%Hx6pTHR>&jR5#521}C5mrVPWQ&MOBUhUc+z|s)``L(lrDq);05bTo0CX7{wEi;*ZE=N+p%GsN$|L{hRoLmQ;J5{34w&aDd&VGYh)(3L2$nW*_AiJyT_B$ZDIBbGc6&A1u6lvnr}F8-8d6)W$vTvz7)t#P0j(YaAaCZ{AX9*d{3~S9WffBWKo8+meyUrMh?EV8=Vvgmd~j?pNv%ppgI5xv?d@DiC>FM~#x^~j=#=bUMPDwz4O6xtzPi4<Zxns)69kgY1ij>>C`%SdwmIkMG-{s|!H$}bhhy#|pURw>IoW{n^1LOhwsqo}*T?f~_S5|dkB+}&ai;tsW8P^_mh$C@5P)3I5z-w1XYG7+b{6ntuB|$vhO;t5NjJI+MF)JSz(wA<Lx6hr*kBF-)&rPD8hwrhuePs71*Gpkq^0Jf?am24cQ;XvFiUX;1-w2WrjR+-If(fKCdpLN_f&%7MTA5K3u|k&Zm0s)KB<>0<ho=HJ~{!Nd#5vzbu%EnF`f!oZ^@I#8kmM8`-l`~#abL6W1dz294SHOkb#vRJ3<);KLILrG07neE9|$Dff(EyM-m?6D(GpJ6e1WlCz&itum&mf=s*%~T|mcYYvcdm-wTtTg~><RB=~rAriJ}WNom;(-VNo->>xjShUY;7GXCPkfz#9=;-rY@M8sh5D!28`Le(u|g-8QjH#4LDRRO{IReXaul~tx#Fm3}4pQI}o6j_m^)2;4ewgRw_gBUR(b|SKtC`G5xMw;Fwa73x3w>5w=R{pTnTTnT^Va||UrVZ^7D`I2DiXHN3gzG>HU=gqcbuBN}wC~<PT1!c@KA#xI9BT+m6q}!|SwX}J^#XsJh18CbZAF&si(;NsS<I@4B1rj~Ie*x89@CKX%lYI>8M6Iwr646t<V=2W2*2L{ZI1>(V~X1mSh*%2^2VrLC8d1E{`#_#jGb#~kfo3(WQ0&?=N?1DHn2jZay=$OOmcW`d_B@$&;sG(+V&D}KRkVQ2@Yswacrb<_V~sT=ZF4<mJ}7S9TN6Jv_Oky3Pp?EYn5MD^2N?QzaWNK))Zf-5qsm~%HG4<wYDoeJKkSg))X>ti|#Njw-hROpS__kzm5O+PnCH+E2f24fz4zC$Yy0!9chVCBPA9CmI?gJt}&c+;!WNgg<*6{W@B&jnDG06U$MTwvQSsY|8D{e`M$ptgeb|HC5TU@bGiAB6sw+|?VmT00XtDW9<8pgO9&vq)db{b^T!0nL&cMag{7hkf8h4%@alJ4Il)eP^h#rI;h8W3X$eLAy$oA*AxDy(2zz*#iUzNpVVkl#;X>K_nj6>44=YMhF#q#uC5DKzkiT6+Q;YnYP2t1hNI*-R+23N5?WXu@dWe!t3}*B$JU0kFD5-^_FT*&mkYRm(5v+p9N>;daJfXB{!L_2lZ)h30ec3q==JC4OmWso78RQNee5D2BgGqkZxWGI}VpL&#M>|FUZ-r2?Hq@4tx2?`&8xzSkn$t#}n#gZEK)h=<z?njuIu!UK<%Riy5!17kmWLt`a3x5L2Kzm^r+t>^<pO7PiA)_jRGwLzN!XcIw@hUgKOo#^sZ6CGw^Say`+H8;q9*bScGI%+i@!hQGS15;lsitW0C50JLN)C)H=St&GVrpd2YhNcq743Llf>qVoZYJ&`r^{*k>!1j`c^X2flX{@mIZC@u`u4~yapN8lX661Bu3sj&lh48coN4QH2wH8abRSK0zbB=&@u8z99$lfR!dwb`;cUHzN^=_?%sHoED^Vxl(eJlXx|GprDBmgkqkOQd*ii43N0?FXyLhd3&GJ-=f>Nr>UeCumI5ADMV!Z*I3~~bdmy83LM8gOsbZdKd_odK660kVNOBKo0?tdZLArLStGaLu5EsJp+S#@sulS(U%+MJqt7yTHM(}aVqKDEs3d<n2>CuaogG47>tH{eOyP7&S8Q~C8-VRuY@(pUMoF{OY^q1cqwaC^H9jNA*2RdPBEl6hnHH?+%;1@I&?-YAOt~Y@><^Abmm6HereTzUu3fCM`O53{Q@-JebFj7@GET&cHk|^LHh`2j>&<7rdMj8Q&lTYQ%xfcUWH#C~V&+NR1+FeqJF(@#Bmi>%KL;#meOoiZ=;rcDX8*fm}L0~DSl19lI!7~K4sw7vD52`BQa#Yb5+MSSfh$3_6Ras$zdL+T?Pp6at_cuI*n!(3=otTFD!z7^5<4LU|Xj1hB5C@0)M@5huLv)TZ_O-+@1z!+@18i4$h_;_>i*;&ch}X<3@RG(Y3Fl)aYQ-+t!SndV;fQJ<TLM*nBSVw}I#^o@aNA)qeLrY!VSV?S@2yix<o{8Uj)Nv1Ndqq#=Ewp((#v#&B^TODNhJ)cyLzM(0;=lg1EO<y{yGNYQqFPIRhm1?>bw4wh4IJlO_y83Y@7Jt2Pz4FLYW_^=>xC_o<h50=)&u2)-WD|)CfE}hg9(9e#twiGlhK*!<*;Hi^0<>DxJkR&p-7fDp9+{KFKe;i3~So9{wZpZ=9tyiCo|B@ir_}@t#3@6WF&;t9=I?CKi2w(X~VO@|qULc25tDL+etX{?=zXs+)lkGp$R2vfLu9#U5wuD+e{oo3_APQFr|KM!Y-5BwaDR{DKNTG8~JCC|$&7GP^qi*uA2?frZ~mp$0!k)ryPWlu0zNmgC2F<})^&^{&}mri}QMA3;Fw4u!PDhWixUEUF0Q!LAOIJDioc?&v*d5>+kovDDZJ=Z~OO4#Q^hI1yP5w?zFD6LDB;9=!ZBC;LQ?@m(x|#Z{o&U3{0?${d`G_I{H6oREddeHVIrOoY_-ksw9yN8>ZMyHa+$a#=yTNF4J$1hGV4+<9FujbfEN<uZArPz=qWt0oSNPj#bsOH{m4Dxe!1ZpggI{S)Q(^SsRv%L)|t@RW-L*rKG`aln;0yM1PK81B1}`$`~Z!6vj{YuEdx%j|3>9p~Y=e)!Hh;158nBLZldW^F4aKK(uW?T&g;M@-csFGxaicFMFiV0=;6=G}P{E@J%>QJZ{4s%V<Yhv3uJu7@`7vQ5O0|E<g5MtOCy6DHnT5J4K`%8aprbzg^^aUfGZc&Sa~#hrVe*0l{Hx!aJzG^a15@zYvB!C$oSYpC<E>`x`X@Wk=q);hrtf+pr5m|%yQ)t+-iKj7@@PVArs55YwP9Uy=sM@(lj+D$vEoj)pPCH`tUdjFuOI8&qm5&a<gwE{F_vwwtYj^Z5&>ipw?Neq(`{~^viE|6J1?xGe69-^k^zFU2MQ>XJpDaFcEH<_SrhSGSJUq;d(zomcpR&slh;9$UcLV<P<QDi4$5{Dcl^&}mUz*}Y@VZdhv4LdFg<Nk^{4>m#%ed`uksgj@+%TDE6v1ZJcNKQq>-@ohxjS|bs2cY<PdGJj0778Qlf~zFB!S=MECohP9fN+<*_THzGy);9-T)V*5bY9A{=?H*Vr3p3tA)rZLpo4<L&{h}#x#WR5r@V?&;`}+GQ>Z-botS80bE*ouHteyB^ub`$7fq;Q-0RRDzVA*6sU1Y7`eqYKf0l{fVNSf3f_&sC3}#|VaIq|Lrik~<ZEJg}qHyn_;i$3U^B2p%;U>_jcG`)tj8RLJb4iCb=LB_mbKZv1U>|rt0P{3Oh*#im#X}rIu)5(&*En(}jw+KS3NE!1nRPSI7;&J;ViQc$c$<g$MI7PoYAoMz6qagLjZi<XLleiEu`r~?gxJ`2r)pdEj3g-n<8#q2g+k=Hz!DO;SrIij^i1(1a9eXd0mrH8JXN-?;Qlp7@H7)*?%OASqY;hUg`rg#5TozgFt_|33xLpGwkgpNxv8=@z`yU@YQ_V{-QLd+A&RZBJQFIIM%OdeA2JUGiYoUc8}0{<WAmXw<5p0QSy<&Lk&1L-RXBr8<{M{e5qnjQxUM-XfWY;mZ`75qPK&gG*2t)18?}b~n}iYn6!JsTYm}=<;Y!wz&B=XO-$>00)*Gxx0&RBuTdjZp;3$*m{4=h%m}PxO*A9wy?A?Z@GWW4@tClxQ1R&qxODuK5FPGq;`ebhqMkBo`E)PLRJV|j!kk?Gj!=5>GK=X-W4%iAW79QMW9Rz5{nK(eq&?gzEI1&sb({=|fQP9YeQlF;R6i)xD_xbn8#(KsL&QqA5A<-P?=DHPmN4%}tAyUiaslWQHMGuG@YNRxp1cI-ZRU&8((A`Wqkz;S4&>W(hR7Gn=iVBS=+ym>+B1}ly{)o}GQWoP}P|)FWTtEGb(wb~0sVlwO9tur3P497==i==bhT{5uW)B!mv<r?TOffL*i>vHfK(7DbVrj#Q8kJw5!{*TWAlHE<toA^l7eqBQ+S_;pC&hLYP*<6?&zR;JMinqP+Sin((Ev8&HC`7tA^DZF-*#H}YP53ZuH|CtgsxK_K4eKWH$8!_Qkqf^PxAW{-1$|=$`^|V3ip6jiGgtr67LVS*2kDDvd|{UxAzFD4`4TjFO@otuAi;Omr+DdJQDmgRFApcKY-2}mVSqJHF97Xhoj3mP!i}#Wy@2p@&-1}q(GLctoan?nA6>a+-3QW#`sJPFvG1mI^I@^Bt1Kbdg%fxjtwePwKDmw3Oz|yqo53KQ}_)IS2+MOvU@Yk+K>Jp3x?cJjn#ST0u4a1K)@$}<lV;Phd$`KVQUo)zQJD}p>Tb9fG;rgVN9G!1K(qcWzek~hknaNvE^1QJzWk;OtvgnpjbIWCv5>aP57#~qA?cnQY!&GzMQl;yoSMzY(ycw30&h#fO;ut>^Y<NVLTt1olT=b&WntR!w-eAyn=t(EoT0HR{w=44|*{Ffa-IZCF-=*W(OyzS4aJZ=0+i^eG{d!RAU{jGEUC@&Y(f)G+v>EOU(&=Ggp7xv<GI3DZSZ|dUW>tS0f(MKN4en2LqzQtE#16Xn!I>PqWZDqDa`nC5!J0EuLlO$&CX7Z*qZynMA?G5+Q*}eZ$s5BZL_|Xo2n9AgUL=SBDPA^gU)-J-7gEczq#wzsVvX5#v}|9QjR|Vz}RbQ@jtn#BsQ(4hWYsj`-!_mQlgK-6v~%s~MK#Jvp;wBdb#qs70f#622`fHe=mSZq91hJ!E3cX(UHU2#h;U%IFwXG-`^QiTp{-tzmUG5hemxdngGocx8JnqEk3N3q@opjGBzKd^pK+J471`lBHms&-}_S><Rg4dIRp|K6LYi`GwNXvn<9((I9+kk}r*fJi;8IzN1LM`|4c7|3)vdf932MIvjE;V^M@YJZN4MhulOAOs~xq#)oEuJ||@}iH`2B{%}po%#uKQ*0yQ^q;k?iebS72QB;MCqf}=WF8(x#;LgkeB>%y8_<EGR0TfvXp>=X{kCqZ_%BTVE_l$g8uciL2xl~(e!SxifvmT^9Heija&3$&K&}F%i_!DMbvO)ffRK%^o0Rt!ez{)Xzv*^3{+OEFx{cLL6b=Y^y-^F;48tk4G_!NiYjm>{s6n|GEpD0$dGU}fJB(5T_mLzyVMW}dPLqarf0g233MVRo-f{qV^Y@J4^G%^Hw{^Cm?j2~JOfKYe=yAN3;xch^Y1Xm~cM<cYB=`wyZwq?A;41U#6@_ujg<3;jp(;Pw)edyRzcRb1!c_1H2gf)PuUm4uqjVZpUOy*w(q1nb`sEe9a$)D45<`l%8mMuLM&@{e8yuK6A>@UQ0w1}vSNof@&eRi4BdXb_kjwW_!2lWVR?Z1zk0DW+mdQUcwiQePrb^0NP;^-EEkRV2sZwPzv4hZQlD*C7t@fU=1bJY5DUJ$;x#Um8tkIT5yEOe?tzAp}XfR?1&G=7o_V5Ik$3k$OX>dHqLVuf^3;g4U@@EAdlHC+W<x?HYTUo+D_V4h7Cv_>|B0j+}L79wZP3&?YsR6<0$d6`DIb?0SuF*BH0E)C#!g2yno0*|lG^(F4ei8NBHIiIhYLQoYR^pHg21j9xzpbo4s!%a55&83w#ZGv1UaZpnvVBcgE1$$V4k~cP+8SB`sI$`;e{CJTr=~7;_@p7E5_2p_~j4Qc5&B6hvL2!gk#djF?E)d}GT&SQeYq{FPs_bV|6KmTj^@RT=Zy<H^GJwxm57{IX>7UV9Bjb=k{?^0|_}4FP^_A;CvX{UX2s|7!Kc&{rBv|DJ$8J?6i!!Z+pNd81;MUqM?28uq9~6lnk?n*N^y?#;2R_vS9viHyw?aL2eC^te)#V}h;5pW)hGq6T8o$l9fPIRWvbI)CTeeZ|nrRLA(l(x!AMAxC#|nJXI!?|HbKDrUBYx(6FzKb0fLDb$eR5ib7%O7XIePRKZ-?naWosb3*h}#grhSP{+Zi4IuC<9TF<LpFa^Q2`arVAg`MfQD{4vX!VS#Bcj2!}PhiSpu;i3}$mpIsgAJ#2&_jm;>^^&?G>_Q3THTv*@Zw!AwtKDq=?+5iV_O(pQJjkS+RT~y^WVj|Jc$oWpULENvbVaN~EbmU?dmBq7po|4kuz1de)GYgb<6L@yU@bT+R*-hzbjlnKc-%L;DH_ghQr|3R>hR2a_Ss*rkM6miW($#Xjd@yI%5cNAO`;xL?N9qg*B(A5z~4ZuI5vruX0YtJP-l5u&RPKlz-_4WdOVxqI#gS+_4Ak9h}|Md8%Rkg;~)nnwxQAu?^(b>DhtYRDk;x9tR_-W%WR33(w0E|forgrDDf1%c`KnLbgBS~y2NI@d(*n0OfNZ<;38D&TkKRZj}Z==3#!(JrmLtgf=rhuf;HZ=#Y~05c$<ALz?9KKq??NAbAt_h0A{!?*J$x_^QiS6L9#yK0?XhG)GAahjU`;s)M4mG6-z^U5iouEI|I6jpcwqwsosNR(ijcuA+$CgU@#Ot97_~x^!lny^=#Ks+%#r$@v!YAo(Ur)aO@;hu)Tvt9U^vUIj28g)H*w$XWF`mu8?D>PMx7nH|6h<lsAY9vqgpwRZ40BZrULFtj&WPE<d^Lx95oW59Ag?m_bSD^5<OJpLT8guusZK4>qzv3JhRRla<;D`xaau)gvOLECqv&!h3x*M(DyKxu6q?qXP$)I^x4K6z3wN)D2aaf$_e{b>Aaebed=R#kF2I08rN--?O?>i``R*t7U7h==*lKR0eiLxPGxILHx}%%c+md13p2j%q+yOSe9}Q(nl0A-*Q`C7RMf<Qa$@iGHPg}HRH;H76u-(6vY<{fR~`=EE{A|q5seLlUo_xgZfSj;CHV>9~v&c<3}#(vI0&Up_k+kKLfeuEomP<j;e;DRke<xQ<W~nz}*f6-C$8CG}$b$bX7iI9|X^(Jk$U1NZmBQUI;s9Pvp}_F1eT}ufK2M|5A|*zj7?5rH&meG;D7i>pb)~X|t$7bO#jnpXgFvoB7pBuR*;0JT4_R#Xt@R=p08_5mq8T2g-!-Iehm5N>i7m3RNX&iP=;FG3%@*Mm*-I@fYPHNm=o9ug!iGI9$sy^oH?b&n0MK5?OTKwZd@~N??N$S^TM<;>+~p3gHE&hl3DwC;Cnuc~w#L7ll)yLPCmr`4XmdektQ5+Y?k%r$FNtYcZXn#wf`yc!-7@LGW0m$%B!j*{gE3NlhbB!^o0g@Ix1pz$1z^lwW-bp1N<61x^n4;JA<*S-{y~YIg{AccKyI1)x!NXrrq;od*g5P!w}<PYfMWU-+BX6)bbZD*YXJPyoW;A4#0Mb|V#TH44(W!{ya#s-R8!bgVQ+omzR|^BpOnxn{%SRKkUNe;M}N0AdgA#XJ>n$L!vw2LP7H_2JKCbg!=a_c33w8^Oq+z8@$@L*XuOR!>sK_p3E3Ds06tDW1#huH*?7!a379*kZ1LDnc)7V<2$Rf$P2<F1Q$s+VrH540^GLH93yFL(d~{+G%&=+hPCuqS$^@!=)#!0OL1vBqjhnZ{wO9NnoZ;L%&{FMg_7ZK=!s<v?yPfT|Js0?FB5F6}1$?(u4u$IgWFAfLdf?@YVlcmqXlF9(wd26*4R$S4Izo8NG!$Y8e|0r)j&TVHonxVf^TiskP0YSm+r?{dfn2&d^97K^4LICey-kq^UpJU)poIevRN;Q^(u*^=k#T1NH+$-Gh&rJBb5We7X0}5zZq&-O#xv&g>I%3b0qp5-)X!f(MUC+vAhX^oGHt%%oTry-c9$<!b(vS6q}==oxN9(bc^=NL_jjQv<u5{Pk($VJ)>2ZJ`JFlD+0n;@9{~n!-p?+Gm-@*d;?BuSr-|pCwf^La&S3C3&|MB#DpyvgM9fU%&-h-B$WyZ_yr|d|vy#0GzRGLv4I^zbsg1$T>`0RXbrkLQMyu3=qS*E(lYoQ$GNAw4_c1&!r$2AEPsy#N`$JumCDw+g$z`Fg_ymoCD<4qg;U8pz`AuG_=RcKFX2wWW|8gCoT^&cyu}1_H1ftQb5GaV4&PSvO{TfU!-x|myy)*GYB`W0ef37IM*zCL?0Yr6J{f%>kxC_-w(E-1WJ&x*a%p7+H}p1=P~*n1w|>F<EnI)Vj@CAsfn6iRwBkg#IQ5AYcdLnaYef}P<*zvH>7j`BOavyalO}wo+W?yvWiqNwGE7WGs#v9l_w4jRAYf<Xbe(clp~s<&uz!#cW}2C<kt-o8}7#*>Yq}UOnjiT4Fhi^XB0pZA^G}G6XDN~t*vQ4gCHU~aP7K)^&21=Br16wpj;u4q6leBy&Wj568D}Czk5Q^dia~tk0UGf-9N79<fO=mBk@=DjeU=v20MGqEMj|f7fRSlY?!)~i!$RoS%h&i0qT=Ri@@n1IM3(QBmu;XX|35rfHftw=Rm6d#lyecfs782^VfimO%W)MQ5$DmNJ)k+sizsE3!v=vyNvIc@3h8gMnmjZ#}>8HeIRDKPG(o|ey)Yhg`v#jC}z0({c+3YgJA@HQF`z{3e-hD`yIczJAlGgW!!3QqGkq;%T=C>UI7Tw=$CgU(kgkh)NFZz`FJBISY@1{BY;<uKcUr!n976%8?alkZTxS4xW|~Uaq`ku=h$IO97*J|>A&PSzgM`YNMAHW))VEe6}1@_tRFrX+r#m_WFEbYKRXClUb_4flYyvym@OQy0nGyvqn`ibAKDbhJP8LJFBvD~XYz=r>OJ=f5Hokt?cT_Ofj$wg8O-8y2AT;$_V890<SKZ=5aQZ2+>oKfnjq?>NSd<WFoJg*vNlhLI+1NgS<Y?X?g0(Xki}XmPT-kBHS9XN!K!5CFHsz)EL?TM!SX&$aaB>F%ynZQhkN|oZw+`IE=%bMbSk`adgGdJ#0+{!%Nv}X4ZuZ6SxEC2ZEvXoIBqEmOlmO){G|pl{T1Q91D;pWzAHlXFOU6tcD-2Kydh0M28%VJ)I=*$2>$*;{^oR@Hb_e(pO7F<viM7R0^Z=Vus;uCNU6c_pG)dRm?Hys%$2`U!WZRoc~wyfH%3-tqyTt#BVcps&oh{!SEfjXWNl4xdOGywdJljwDg^T-;kih<@G#*Z)PqSPLiN{<U7EBUq(`RgE=GctBlijW*5AKu4&4w6OYQm^>+i)P{wbxycJh!vUEQN;A-g2bja6!Xp(u24P3$6n&zFM@Dgi9uX8ueAFfvZ5F{S4VEH{VaS_w#Sb~B0t+BU4dQOlNQGT{E$0+~QgM#(;Uj@iq-LvOsLNSY~AbRg@ZHfQJ5lEhnhngF9?bl#)hj-fyfGTHGmC7!yDJ07Y-=q^8Rfd;&H*7Lp5W5jHhJGm}MO_2@s7tV-4p(pLy)|`S5Q`N<p|IL-~hR&TA2!Jm^EcuVGA#)K}nAR;3xba9waA&)aP300z8io0Xp6SZh#!TccexYyrZ1c$?_$b_$Y;h77T!q<L?9ZX7c@s<q<I4Ca{zDWDtop<+YLQ!j0*(L+Y?}$z+QeJ9aeWz|V<-)MRvSQ+Wh)ArM4cRx>r=E#hX-RtJKPOq>K-F8WDMnlx}%(Jb!zR1@Yb`&kr=&gsBvD|>oS1xS`ER#;kVjgp1b`vP(a=HmiCAcXTJrmiZOZO3lkC#!v7f!o(T)khu(i42oR+Ogu%V+d08}IxUz@^##Mhsk8u*t<jYksI!uBj&(}p$E`Eg9@>Qm`!9lNSde!2rFWCT_Yen^{t}qiJ6tX`B-h{@IPha$Lbj*J1nHAw?3HNvi>Mgtrc4Z2=pZvox9*dy&R?z@xCulSNW`yr|f~hVpBGe*^PuJW=)vV1JL|)(^+8OQK74^~WQa0ejm|WtY87xCMn=1L~Ey$YnxU>au$51DD$Thp-HT;vqdiy)$mcd#hJhC!8+U#{ABN!!_H?+UjSQ)~$oWwKG<Z>hfK;y_UU|;Y9hF)tUiKd=jIpiOi;R3wfrU>wx`Bbu+^z@-yfPo+@8YBA5vr(mzTsr@`A2wq~cJVGF<FxfMSuMbMt>FrBQ>II34rG3gLoI}|1(d;TtO$Gu>`R?#0pQTczL7xuj3<JP71FjJM*{fofBr;_(G$pPpc06GT75qMai0Kc)V*(x-!vYe=IUlU!aGonpv81GJ{}ba>WH2!+LH^JWZG8{4=N2q7M+o+6rlSP(Had=Tn=f3IaOo2!bO5d_<1o=PcE_0_a+mI>qnA|IwIX?(JPkpr!_&JE3~WUUebduPvgTYhaOcGt@pEGrYs-gXYGDS2{a57MZlz+7GfS`_DC*xkgU@p7YT#ePGbY5d%?9QhUW~Ak6kWpT=#$JnC$v*y-nx&i9}Amdbx;<<4>vx_8bnOR|Wgq_*AAdFQOu>o01tn8B?M~LBL|7X}D1?46O54+O4GwOR-KCN@4xkt`sE#e{637NV5ckNNlTc==(Q-hpWVY1;!}}+=NWs>9JyY)!#L}uBE3p!G2Ioqk>d4ZiwH7kRHb1LoRL*cuUle+RkoZFXPoA^BGYKV{z~xYY-K{Hw(5Qwf0x5zWAmC)R8%kL?VgP&)cbO@NChX%-<Emo6ru^L|&RUIuL@fGHFD(?rjo6xVuMBr?KNsHdMWZGxkExYeK%jhOV4iG2g4vVx^txbD7cn=%0cd{Hw|z6ET`XUxRHU=5^<B^DOr&AVvmom_v|~;-?3Gw-w)Cmd3;)HGj2^j({_EM!!0dz~tM?CG_ZAGK%3q#ysxJx)Dqnsmf3x0^8Z7<Fq#F<#ds(4pmpStn!NO78+#|^TeJp-a0539ZaO|a>%n*j64L&lGuQ~x>pD+Ev(i~7NTe-1PU+{<J@zaLZn8?>L*y|@p7hCn)I{4{q4B>l2gl-p<W<8UQe2{fc;((khi7|!d7vt_D8XXUf5|d3oy7!9|;Ki?J^39t!tr{4vlAIs;?0mN`~&r-`vttVdAuB_JF)9toRv<n>)#vS+u`{wf%`sQRqGMc#|-COqWPeNdAuk>90&|Pu6@+Z$&D+NDeykw|HYqjA{K-=MK&Y@?~9|ij5L%#*p5DpZcNIk{fl6o^bymNoY4&Un=B7-G9cIp475*s-9Dhf+~kChTWYLc`<chOU$#$fk`wUNL!qmt0-435BtPh_D@JFkUb(2PWfU^dyl{zt`!pHO!`rB=&cd?t24nMi(pHIbpHWa0lf<EwwQfa{3(CF;PohX-O};p+&`OUz*cjl@A265;_4}f9+PO*JWrX}dVNpKj|9<_JSa_frr!;DBL;ipB7M~AOH)WDCG;@WLoz!~*#>-rETk>58ip`9W&X4HehC1V7ZaJgA&d!aY#XT@r!k0~PT&4ka!M3BG+KgyIW*AORB~v8VR=_*5TrL!*cHq>QAIY(zZL)T{zO(7<Ekc_)99Pe<sR&s=OX0{X~yKRk@fPg@wdI8<9rM?D-v5z^H0UrEI?v<oE97(sWBV!xM~O^If9!V1-crHe%;y2fS%B_EDzQ}+s1S1)U5Oj%2owj1A{W&mw*clkQv83`0AOp2bG$Z@1JSd#pw^!`SCC<F8rAxmJ7`8-iETGq5`{*3HA{`@0|9y)Q+#mV5_f?ytrZ4#qP1oa|~Iy;?orh8nt)XtCN1=a;U%++Fy0yeip<Osq=wW4r2r${vGG@2cIiVg{d{iMqzLRz9dESYehZ)9Ub`te}64SUqd*+@zb7uOmzPA`1qi(x|Bb*(@49px(lg;+@foE>w+dw@A?v%4v4a<11)*ZAR1G}Rv&qU!;p&X>NE3;)E8`3Vv9MyL^!}Sm*Py!+_`&9kc;q10qeWqR@-K<4vX{4J$d2lGqg(COnO=4cH^J`0S9S~kW_DSeugy(p>3{?vYY}Ppug&-3=j>D_<7G^8^^+3p)@Fqppt;7qG#jciyHB*lFU@G7>zw}$KC5XFWj_{+ely#ah9+-q)}Kd&(+5*rZPzHEj%!H#rO$6Aso(R#ouL^SIuahtXqL|Ma=h46;4r&-{@M<tq2)+L@NJNhwCm*;21<Npm+OHvI))L|1ha(OvcDP$pJigiXW2EfOT84m$X~7vzOgblGccl#>ABPLtI(W-0F{?D|&&vGyBuNpPOK)+$U!%8lk)q+Y~rL@n5RnbZjjK%LEHpS`>?^XV@=j1Wo^9*d9XB4mWFuG!*ojcAXPlulNiG1>ZJ-z&OXVl0Qd37+>)(%B)>rp%w!_lWIOri2k38<oRFMK|YrIWEo1xhTM#pXn|`naS0#^mw^_njT=d;x#Bc|XETk4NwB}XMn|WPC;hDDhr&dzBajhqxy68eBlZE>LW3VEwF}uoYokQIvo2}xN&mBg6^pwMZ6$dx1VBY>T4hJWQR;kXE2m@i5Cibq4{kz(3l;>OVd=J=>c_XBWt>4C(Z{FhqJ<eos)g_Bc+Pl<3984z;ySchFQ6CheI_7myj=3(ok=Ric0CPkd@T)KIJtRI&ysMib6N-zOrDwp9?P&1dS`VM^GqMv9FScMyT=`e7oflb=A=hg0oFmM<7@y*=<1F$0iBbsC|;VOLE0g3H%`5|a5j<YTLX_XCLLg(P-0|*a*be)Uw4^FT6>WPDzqs4orBnzjWm+clix$3k-I3WwPd%DH+a`EhIP!i?ET>>>3JG+%(&cAP}sAqwGKyrm~jX$9D<<vB`WmL?XilS-N@OMLfcxRi*RLVH-T<3TMd=~=Kzs4H~bHX+olMbid9T6hOr>0ud|*+gn~QFLC1>2$AlQ=J!}zM*gl4VLD4rGDC~Kp=5JoyaayW)^?Fnf5UGiP{sGPESgPlJR+Lfii7$O#>O`hlOmr}s;b5T?+AU4$l=|gv#@aa%Gp7|(=rL9RZ5Uhmi$q@b8BNHB;oK6Gjy_PO(SV0;G>PvtzL(N+scqYMr=e0oy|8_GF5QG$r2RevzjfOlq)H*8e~z3oQZL|!_6pR1a?b#K0o*$QDnyk+bD|$jxlA#%_bj<|@j|Ns@^vp@an3^cb(Qm{f4z(u40n0Vmbl79nPp2!BA=?+%P$KlsPKFkySWg<nY)8!_%pt<Pz;Nw23D*5cLqy}k+KxUUqHRSP(P?P9~_}}1kUb`U1K<6wVpE~7Sr&jI}>!pz<X2C2;vvn3$&{Rmx5o_SDA*grT*KbY#AAr*Uk`s=R=cYFy$x}larW&Pg3b7H3H<Ecwh6b<#TfUApJ(rVfap(q&hbaT0jue9^S$^76D3#S|jet2fD7NdTaxsLntI$c}|*$^AzD;f*N+Hp@Tk=?E;y#U!Ij^1PVX!q?Vf0r4(J&vYp%1!7}18Z6Yexd!IEqU@nCe+U=TCUTiELEY1DW{wfD4L)-2Un;W*-3Ok9ml02At4rxMdS^YinEoUjgEl@-JC@J|PVNt*`N`j#mh?jtRWo1vPkkh&yr2DX)BC4|4C^VVP`CMSEKuU9uQjFn(blk3MeMpMgM+vu|5G5w0^F%J|9UV6tGjy0f@!mu}ToYieSF6Ow^u)6#2A>dp_V=;e&*Aa+W435AIWIUBz+Rm0hPO$3g&{NJnfar>nixn}{V!5<?vI9GvGLf^9XBs5O{JUlvks!1vh$lGVds=^^P%~PI%XD$!N7?~0d2k5V^xE<<FYSZtOH`aJ}|@9FyR`Vq0p%k4w$UDWdvI)VN*rMi?(Qwj9-ee&=x?vOyFLN+C@LeSZ?wp&}yR*U8<6c<InWYpa8=Kt)Sve5$(drrhG(K+mH~pLQrVRktjJQQMFf|&|w01zolRq?>DiQGQ+FS4hk#0pO-Fi*L`_uq_Sje;hNzk3bip*^#ZwL5Uz^})5Nhak3JF56-W^`lUi;6*Ed(2+#swJnGnS*38W&a%9x6oUt!RDF`yW}S$Z;SR8?r~+Rz?h0S<4P5@LMmI5vJbvM^|}CFZ!L7S`uTiDa+noM2(({^Rug>i3~s#y$XcPzcp~)p*aOkWNCNK-`8OTF=^`t4<SnaysHNfWxH(fbwgF<M)1tAS)oj(@|NxvCgejHS(V<Fr4`g+5FKzU*^$QR;{*?EjmOe5Ma~@&VftIkLSujnhXdW&XDaYpWR4k<DF+R+hI4s_k4fx5rYY-I5iTzO$BoL#0?i8ysxecZY3-?eeUzn41o+bBPBk&jNlDr6fpR{XBn`scDH1J9HM<^ds8G7jNR16dqwGzAy#_m`33YylK+}H1KRIK-A`peiMr#-zYrGQXfV;xOJ|84mYTL}6cjc+Y1A}r1d;%_V7hO}k9XjJ10MQGb0$As`s;>xo}mB!;1Zb7r7pK5VW><v$X*Z0vN+gx=YEDY6g`h)$_+hQJA5f2LTnF+_q$$8B=vs6#aAR6hVk#_tiSG=|7cFT|GKGt(K{g{mTCt$|6qJaT=TtFGqvY4%YCJ<p!KEt@p+1yzQWZ5<GHub1j_O^Mb-#bU~Bz5zc6QF%7fr;rP-6-+<awqby=!CJ20)RqDX~V;{p|ORl3klYye4^sEIH$Xl21k$JHEY#J?@G3ZK>PhFl*ni?10ok_@D`ky1lwUA-S@v_V6%hR2<U$0q>d_5`puvjdp@c|8$)o~DF6Gv4dPTzhSP+eG4`oj)au0erZS2LXFL(a{Ik>*K^G236k6DOJ$IijZgsrw7b6sfH&pRe34aiYb-z8rU$s6T+dbi-3E60^-Iou>#s1o8iu}P;?tqiRBudCPU{SQ*VDCyx^^r)69lIq|rG5&H!WdE+q;`laGWAX+@uGZI{B@xYgyg5A<~m;ErYqyMUTu&Ti4l@2E{?&|nSvO?3xVev^81k}1?P5}*60P!rRJH^L;6=hJkati%Lc)gBA!dSQopu(`C0+mZ5B4|_>M_0kUng(5ed9R>r-Tsnv@Rw=cBr*_t@=0eLmuafDVT*L$BS8`iO^obX*2KD;$a5rTkP@SZ`wX8JX=&85W74a`;MNhOUejl_zl};JTAF;XzN9JKV#<Z>M{RHPoKd)Om|Ee3=BHIA}NC+0`g`Q^NKDtp-DD3yb@<+^PjCwh++o}9^;sD61E*s8JsOnEh-+jP+G|g3VEam!2DPN>5_h~;BrLhZ)Nh2p$rD8E_SavTnBZ(^o``u_e$`^y9Zo=*+{>_URZ7tbG=hd^c0W${*8X<st08zrfHME$tRh2tdZ!v6?w6#Q)q?suB12)vG57C+d#aN;ujvZAM<>k{qiqwvxLy`Caf=3u|n1YB5%I{VLw!T`;2EiI;3Q5hqAjX(*(v7ghiEIH<+X7Fw?Zt1}-Y-i|u(GRKc>{Y(gVdi&PnPEca_oZ|uwsWN`70h122zP*jY1IP0Uo$_nZGeV=R3eeY?pj_jSSuRzv{@%!jHI}NxRtUIOZ7D^%S<ON{s8%p62#BiWnbTXm%$T3wzYz&ETEIX3hbizjjC884|S%=q>aR)eSzS9Pd!!%2c<RJ_5dz`;bkWptx=BAa@3y$U{&v8O?l1!STAsxoL)EAT;JDYofU&E4EKA7MtPqzASBOnFkt{3#yk6k|BysS0#Kn{}ykz5%6w9uF9(>!BPWPzpZYnyp-wk$w5tNSzHUWzac+G{L5p(uM!%VBalv|A;kvzV*$Q*CTzW9dpnBX!Owz}>d6(0v>a@V7J%~<^RR#>x7y!Tdhmb1I^>ttY@%(nXB*V6xzio|t;>S&k&*1mE`Rc&pASkZryfv^5l}u^$%>=bRDe6swn(*qE6B~;(Y=#YZ-@Cxd6iHYhe7*`AzsM$qa8u(kU+bQIm!PV7Qx!c4dW8VBEfQs<P`s&D!Z3N&6AGBsx#UWiLFptj7#pw*w1<l4Ax&lDIFN_NbuOSznh_t1d`ikz0xP**&t+ZWS`LlH9Q%4*i6=vLd$|i&PpvnLy>$0&cqj5^FE4ZOEVwyWT`Ih)Pmp9zFJrNNbtdZws^&QFWJVrVRM3Mh)30|dv+;0m!Uq5_QlE8=-Qx&+d?SfxYU)Cpj&!s!Yw8~PQlfg##5bzt03#3Lzf9D+7Q`k5=q#Lb}2HOq|h&WL#SrHC_X*g>ym3y)g*R&cwa~;(}-tUx6@>BGgq@f+fr3%8E-466BmIl&(KnLT+>qqV_v1<zNO~Oec5xSzxAIW#__JG)4j}SO&nOs_q!EL%1thtEfyo&lO56gRBUaU%Ns*z)6vXDCAS15y<`G46$A*fb<o<YlyEu~{Qh8MFR4#_d*halP#8nFP2obL#dbs}(Y*eVJW}R9y_5kS0GX`BklbXHHS}jq*I|t~q}$sBc0^VcP~{AUQ;ndbNYVs?xD$MQlTfY2e@@mc#!wP{GM$yO^d3=FA(3H|@la&frnhdwdH=l~Qja^SZ8}fy$?F10-4+AZ7g0r14H`7L%*)YBDxs*o3Ti9<(Q-n?dB+IQYe=^Q*e8zOQ|)|I6=#{RK3<CwQ(ts=*-ZTMN;W;Dfdmk6*`pIS>gdcvVROSsaN32MLVAY%!}gxB7gz_>3y7$6t)6$KbZJUDh<v!sF{S@vT-qM4Ui&kRciFJjbEsI#<I8;;vbP(`0=D&`e03xRr8Tx|Q#nWjQz|jW=C%Sm4luAozvsu`QJx-RP|z)U(r-U<+g_BcI18Q}GB84ow1-1Kqo)qi1|np&z^}ORPN|rVQY>!LYBawps}s<?Vg)uOd6kv2VAw0R!v&=Y9*}dxtBe?1|Ie!U;tO<ira|SZ5JCVmjv0hSpSr>%+a!<^dEZRxu^?auV^qcv_v2`sn>*!x>?3TznSY!omD`>j3c)9YtWZI?AbitidRc7NR1Gwy1hz`p1R6O%fD1A-u*kmuym>}?W3)>_oJIl{dplbMs|qKtVo_^>N8K+Xgt_+C9PdH7rP`jndG#XVh!5@dS5y-iPt-=nT9}A#aKfr?V4wOAuG(3$ye~xq@)&n#DdN7!ClTr;YUHih_Lr<X5xG8zB9pH}Jd4dI@3)T{I`x+dTh<9>U^@icI%OANyap(!rz*UKFuMFhQrWuX_xs}wyM9k3UnY(V0mdMCrZqa6USDqXJIG2ozR@<jA_*n#i3RUe^}!`UKFW1K2JiS-0vb{IzU3cyf5kFKR!%A!8AX){;&Hls>C<;&v{glWcw}!X3r=`dg$nsB#syajdQ7h5sdOxxEoQZ2D_cMQwHRmf4zO(SE3v(l!_oNV31jI2iC&sw`Ar&T5NfL^krFLa0D)adB!0Esnw}uef+I=PS^zk|qovE^kaF)2aj$~Y#We*Lgba$>ZS4TqdYnf9KYJa|L?MOWLp;H>;3u+e-09<!@J8-c)|H|pXzhV~RkH}*B0m#>sm~iR4CMssj6cq{Ne!FgW52&`c6Opu=QnCwQ4bppcI+6?qQ5h#OIwzZBpX;uSTY}cK45c8CkiDcOq$z~Z73nNo1(GfI^Eu|nc7Xjm)5H)m?})@c7Td2K{5#RC48`{m?O=9Eu-b|8eg`#gDldmOPbP7YR}vfhg8;isDUEs7HnuK+eEMv8J)#&WT3Oz&g|6N<4gq7K3l%ZX^S3~(vfO-X!blgECP6`=+q{!t;cCyGpt^F6LTJ4K2!uDz6>g=U)0myh)R*|IhnqXcqh=^*fKN3m|y0FT6LgPbbpNvXIQ2ZH`CaX4A?Pw8*`RFq>wV`qx}`g#307wb3)6CRA1<DGa?r-8sf^GFvNGw#wq$E_&IXfm)d=fE^5!*xk(S==jP05kY&@9LWf&Y%N}xa$3{X`@dPGd5<}yU3)gt4fK(nvC=EJ;(xwPCmONFHrR<d-EDg2##C^%8p%xmhF<O9mb=I$G?ojgv$oNKy3l6d#FSIw?p2XIskUFXjn1`%Q9xc%~sRLbV@u*@hTEn!;t!nRMfhAWgj!f-;46h&(ClY4j6}J)iiFlAjKq@6ptHcSjBka=MFP%^*F^NaxpP=!KbrK2s%8c#)(=)UorB{#Ua@?{;>fbDFA~VTwzz|@hlzKna`OJC*t7taXIQQcOn6=x5X$pE0wcIHx{F~qRar92~I+CZK1`u8ea{LJIrRt5h!v~=RwcRU7uK3T_yl|SJ|1atLnh!0AT14#i?cpM?-WKkF@3!E}v4RIFUrymMp4-Ys@BkSMz1531<N;`K5N2Vx0rIri)=MQGD;l?8c_j&36HPOaK2*8WJ8#*tTq{~S%C)P*e(+5w2{!NVL`Zd-4o6Y(jJ0ioNgQUXqjHv-A-I8`ZChJ16I(ukKCknFhwsN{9vd8$`^r5#NlP>je|7dnc!B9h!&#W}NI<I0|Crw*2nUqc;tw~z+>(61;+{)>Vk}vYO#32B#(SF=^pG(R=m@gDS-z)=UNmyKDrU9i{tqm$ORhzHctiP<P;l>VUUVMa0JwmU@yS($>0um@%&P5#t%5k<N0%wi7E7<>T(Y@~tgC*Np)UoB%hV5bJjs>9n7R*M(0@#5cXE=#nm6HR=!KSsye<^L%C^C8GR)u&jdKd$c;4K;;LfCCx6{Z3vs}qA^*BnpLtg&1J-Ep@IUiYnGX#+X{H5N}fL`rM;Q=(0j)`FlyziBMj+EY8L%7nL=|qo5Lo{(2EdgdglS96&<p?JSJ@)S3!OeUdc>4v)!b=Js#Ww4!z?rW_olbqIIII4^{&3zCD;k}QRE8KY88N}L-ENV(0PJjci>=aA=*Mm=1*DU&r^sWWZe7Rg(sMINGW_2C*vwrVyu&~Ml^m;D35e8-(yy>Lub(*g4;#in9DzJ`uErDjpv{7CF9t@IF{yQY|5%n}W8b^QiFIG``JMvg$dMesdg4j#y910@p+1%*V}u0ZLxCsN=BhRR<g=CvsE2U)9O!C|`B=^&qC#>{fibPbd>9xv=~%-x7m1uE&nS#kI7e6l`N0t}R?BdH>PB)rAg!h18R6G`NvFju<~D!D=<U6B!F(~#f)zt38j%S#(m2Sn>MNj$f-bl#<c6}w!&^iCyGXzaR0upkEm@S}9vs*v=&Qjffq8NK1`)(Xx+a#N9N+cW5S(yzg&V|`cXNq;5)Qzdt}n&f9G19v*|P&>FLz$o&q6)VQIN8{LYC-fovnv!(c?&!_oA0!ly$DKTmZ)m6+AM9A>&#GfL{$>BX=&?fv;D{wNSGrZD8iWOzX1J`VWWtJy;R={y&L2beKCb2&6aTc&1DV92#tlyZr#6=kTWd$Q_W|YrfvM5%^}d<ov;0rp=45MvZ65T3zz1#-kkX9RoqN9|)<c_m)hc#`=Zfw&=(JYdOFd%%Yk=5TZUtu^QE&yrbo$$3JBi6>rxU_5bRUwU%=gcj3UtoUWFyS+bi_K{k5RHX+&71`2kqYg39;Vff1R5gaDDsfQqiwJsn?NH1=+HSC$#LvxViN1X^3GBz&IvKB9ow@C4Lu@3$<jqoFzxIGotx=`{ZvmzNORT_KLB*GU)X;!j-2>|ueG^FtZRWW>N%r5*8wMGQE3sf@-*p&>iVo^#*5{HP8+pkMK5hr;<%q*D&_RUyl=#MTL?X8;aVx^DBN*<XxODP_uljIV&jE#}jVye2%RLVYUuNNfltFiun&30tL!84EGpsqscdi;yP2z_gspk7G5YcX^LQtc&a8|bXW({f0MMW~lT&>+G+YiS5Qc|e#bX$`!$qR{D@z^^_EVMG1GeHK(sJYW8scsz~+GP7UE8I>4n6>f!%5EL$4mXvH714S(MadXG2HMA9NJUcoUy)*lugI#T~vXOJG(h8cc+St%?Ln#ozF!I4Ci+mjW$WtlhaO7x0@;l~yC?%=z17f8(BpRoJjyw(<rcNNsNSU+tM3$oK%;}?0)YlB(%0lHhO9MH^{4EBDO6E_tC>F0Bv0udlu!;7ssg;q>+z1Szg(o1bI5U|z4@sKNU4JTL0O3R={vpitAQZ_RlY}sai}QA;9ieDFpzt05dgx-Zwu$b^z;tmUw~?@T&-xoH==_jSr6<)mQ@Uu3%f>mo&Q%8FVJYSAPc%|ev$B!wI_xnGO4tDeAa(!ad92IxKH+@kGQO?R8B5AK73;U%?=P}Q*@ude#Xq(V8FcWP!zGhM#tB_@@jv)+=nP~3zjaW9d=071$pj8M9|a*ncv?dknbkU2RoL~UUUIJzPY=q6eDHOTPl26P1q|QI*LrFWC1@wm!<7ZGKD4RAc!x^|FOB*@5-^i?FRle)kxu$wwe9e;Q^Km<$-Fcm7|YM#RXZ>6vr;<L?bLfj2ugL@JNY%q&er}n;N=D`iG`wFrOZ^m4nTPrwPFo1u$txZ4I$%JO=yG*%!nZohoK5cm@0_nN;pl#Z3rRQ$6Xr$4SMY?i}*O5|7`~9swDYbSI0I!j2Z4OmE6Emlr6OMyHaz#6xoZ;H@xed3qe{x89~s2Sysnx;=dgwtb^Hk*EnNNSIC0TXvl`OmE0f_BX>g%{zl)fa5(?UM(+e~vfG*n!3e;-sja%%3aHRk=U17yIV_F?TcO|WZrq8vPF7!Igm8Dow(og7I1!Zo6<=vkWHo1(owVD)<Q0t@E3$;-+8nT0RETXa86DOgLm>X%X1{jt7om)FHtUs*Sc!Nu9CA~qQk$scnn8ZXM}hzWOK<#j2MXsvu4b)I*LWF7@p2<z(FtnunCmZ}ct|MSBGCy*xtYmbyf912#MHTl@J(|0NEA8(UdPjw&U!nO$xU+544gzU$tGPkge4Pj)uxy}-$$FPToMqC4#|e;ce5@xy6U{d7kFoFsFC${tEyc9trQDg^T6@Vr7>e84HP6-rmgB%_;ruT?{>!a>5zso{t_APd$X9Yk^l_X4rJ<TZVi8yGo)TqDU3*uOYK*q9hxQh(;Ipi;hAh#4I^e*22Oe<UG?y&7G$Vop^0F7wFt4Y`41fD0Lgm6E=O?Y(dP9EG>&-a0XqzTZcISVpkr+F5J43v<F%_gX&u|*V%S|sSe=ljUL>yZUJzw1Avy$tmJX<^W;1o-N=w-bh!o_NpAz*0AetHnW5BIm9r-SiZx3>|#>23kVZO*X$IGsuf06AzG6a1`gewZ)@*juN1L`z6e~h6{R|#M=*P-rr9nZTvtd53O;K9NH(zEpp(Nl0Hj8;L@312z13NRW9J*y}WuHvkMa90I6rmFP)fP2U4yIPXHX-<ypUE|Rss_)7n2nn^R00%tGg#L+eb-baHaYf>2?%nqQ>%JDZ@w{mjk_?J&z~^1st!bUHsEL#qZ0AZ2RoEpIc4guT?D})qz*OWYCA1!;Vhw2rsTk0VqfosFBSRLs0Otdr{wMn(H=D$u+*~<=^ILrO(JBF!;uR58Ds)b%8{#xh+P1gfyb?HqB34;-IXYzYjg;)pTfI}kJP~9Nco5R2-aQRwEPCEE!MzWOqYPgk+u%wX5&utvO#VVau@!Q#z^=X!4_%I|eqk2CN&wj=Z?>2K)2*Z1iy7^!-h!$iNaZWQP;8fd>LJP(ed1RWn_2D8)k52PtxH?mN>n2%aCRl0EcV~4;zAV$b=6+u`i6qbwrnJQX9fOZcU`2&Lwae7GevSw*HGN^#4PO2@O`@7a7qwqg(Nz|`CvEinf2w8nTbep+_0p4@GQONP-F3FqiHh}26J^@*`3G(M-f4daPX8KYd<fTf;gtp2EgU=5CeBq4Ld7>CZSsvI^=L|ccPO}P*Bk(hGUY3$q7%OfTL|^;8PNXI|BCAi!8ryK25`|+2>7^Yay-*Y*Z5#Do|yn($>9r9Vljtv9EC{VzeP6_1`AedyfHdDo`wl2olQ3fNTDy&5z8#(XGEWyyd=c88NQ1Qc{f5{g90~{PNm|(1e%donGRrEL`nJ76aVg0s7%QB|0F9I61+RApju&A%u{I#?XPab53g*HOH4VKLo0OMc*;}5pmYGkq|^>W@cu}{+nz<d!Eq%fGa?GPy$8*Oad41!US~!0;0+b3oop@usAk0Ha4_H^ppaWtIK>l)lq-VIvtNE6PdTe;qgBR50-^wfC5JpL4b&8C;$)`6e@I>D3yuO;IvH%laXQAfFWekYv<96*o54pfgLcpaT-`_Jx~Kdg)kh@<Uk;mc@AXKKorO1fiexD%!ED?AdwA-qEI1<E?i&`Ij}TBGD{Hvkr4^$pguCl%NP_<1PU3L?{ZmSLBkB7kZd*zdn2{LMaFW(C?KKPh(a=v1`SI!<wne>;a$szHcS==4w^`_0kL@{s;2<N0ZpcHw1KI~MnMSY^&a}7pSHXD>E$otHB|Sup06b~U;jLJ#MTb`uNRyC@oD<)`nT3y&WD@+?A}r_6ED@>yJ<829e$^K!+c!!ytd81u|J<XW7}Pri=C>=@9Nn3P5WCXYGSuT<>%IGburT&uRq=W*D;%$uRXP~epA=x(?mzk!`9z;ml59=6Y($a^3t`PIklyF`XM78x+1e;+vYshZTp)o`8`{<<HClX=)0Ht{m<%{os7wSddd2)?1_!+iFbGCr;f;&jNX=evwd<)py0rS3=t`!=$hR6F0#}^uD0s6Zsdz19S(vZq6lJxDGM8Gv(QP2W%st|y4SQf13WOeVDQ*f&~R8ZlK_$Er>AJ;^wXm#vXll06&OsL2}K)o9;QAf5jc=tg()Hk&iJAS6f^`-U{qLCR3wUYVGk@KQXj=~vFx_rjrG7nr9`E-#uE=%lt470Fqcw<EPSliaA`iw+)=Ih0a0WUK@i`pStjfCn5?aD$Gv1XCrXwH^*Wh`hc1mxMhLeC^#P*mF0aG-CSfCjVs@LK9j|h!AZ1-Ed9FZGfr0agYI>XJi8-&?Pa_=<@~t}nI-bL&@EW@BQ2MILJf3l(>cY_OIVf=_8o%YW*Hf1$lTz@xwM<&k%JK4{T1^*E`XV%}25FrDQOw$921VExzd-41Iy%`#ouj_oY~smw<=yW)OTIns{cFplw=p#eQ_#Z$b*c04(6>AWvg9VVwr}j!n(DC9yN^HW)6S>8a_32J`6<y_-h{@%hEHRCJl^wGXsLR|FB7HX<sMFRG*HCh(W<+-II8%*e{1jPEA21kTvKB5<zY8Zjl|5#jsF}?WEtWjJMJgqz)QnQ2xLu=sEvieNFoa9z`NYeAM&AX7;7LyB+AH`P^)7?<Dia?C+d)pU=7rW)@Bm{C4@*65u2-H7d71thNMLlvIlx_chG|Ztw~m5@iHT`*2DMdE@t0$v_OGGu^L>mU7oX<r67OA;F{+jM2*hK34>G33YlUs87zcE3PhXT$Lni4<&^F7)V8%9y?iN!UKb<e6Sun*GrNWn#k`G&$z@@&K0YD`Dubg@0UsZc14)L5>*m^t+pf+c3Sz_PA0O*nz9#xdV^3zHiIHAdn+0CEAp~ByR;@<0Wt_e6o?m#kh*^G*GE};&sbZkjOG7GT$|jo03wimvTI|}4A-i^Y?36t+5N8o19?xePH_VX0?4Ap`=p?H0+QrdCuXm^4xeE|7Ej^R3!pUfXKesh9b=pN$oU%1i)S?uPdOR~$I*uweQ70XIaxzh<tZ@ugNs?NC@+?`S1yZGy(2~-=vQ^Z37yy;qFhb(dDBrQ8Y&#5MmJ-E5T5XnCCx6OT+_F+u_@$jF(qw7O{`i+~N;m1JlqhVGn59p>bi3@kPXFGLG<l@6gfySbGg;qq*)hHK9^PD^sG09?U0trK(RcC5u=Y8W&-e#9rn@q7uV)r!HN8FPKNX)Lva@?SEDV2asrSlHog6k`G%9f|q>)~<X$j24x1*dhim?#g*H!-Z?nP9mpjcE~EEtpu1r->Q#d3jhabdxrR5ZA_pkP2jd0+woBofKupn`&OAq}u#!DR7JL4i>KhGYPX3W-$VK=QyrMS~0J0Y#!<aAAOjQXy3utOz8qc(AxwuwWv9B2i#r3n-ER9wbQxhD4HB8t5<6Zsy<a$gB&aOSM;>j>gH1f9>*xTc2~^(cJmEY}Z@Px31fbS@lAC_aG$MMvgXUgbua7+m(3T?dq>FH(&Y+B14DCO7gaQJWqQullkJuN3@z#es6uOJ_{Rk<;uK!a%}zG7ULZ{4=F|<Ojo-fZorW!r4txCHgaP3geje!AG)WRq>a6iqQ1!2oQ`O@-RWKP#%sNc1NFkbRO-nxz23y<s^0NCdRjNei$oN()Y9G!=-5~UXE!n>ngJR|+dY!C7+TyIo#ExCA+Nnt?WI(%>Lwz)@_eB6`Rk6yDuob692pkUa;a1l-YIqPxWTr`$&}XyYqP;+X;=63yG@uE%trR8>~$McGj(5C6WzgdY$a0{Q{t%|(6`fEd#=hi7;|BSdeQFlHia)83w`yrbEbFQ7E&EfA76SndXLZj+R(9Ko10lP_g9tL>K@K*pE`GH+a_tHx6^eYR}EQrdE0%Ow8H%wKaJXJ{l)!0+@+cRyw%az*v%*B_vP9Xk84y!R63EM%??q5-%@q^7&-7My&uE8yNF-thYVUv!qRKaWj*c1-PKNgkiteV%ikSPe15&qE?vl++H{fKrw68DR^-8#Yx|N-cuvtFHi1n*2jaO1nt&K!0OI=9+o@h|DP3<Xdc3?VQmv<Y5)mfaa5!vCR&OPPFc6$?CxH>Ft-EIr*B(1J%pGTLu&?W8-b$r@sh-Bsd{0BU`Z_ug83sreNE#4ekyIKytmch0R4=2$MCsCJd?AjCsCYR|DJ^)xWbDJ-bVdnP8?gAr)smd6@o_x82L(7t>UQ^5Ld(^}FhIBbVci6JGLr}uMqpNp7H+gMk-Lo3$N+#r1QA6RraZ-&eI-@DaP#iQK3ymjmD=Rex5ZJqzo~Iv5?N|#pPQtTThy}q5E-pgVkbB>l#oQ)zx_E<lZ|?uDpLCWStO^dZMby#Ke>v^^Xav5n4O+G8wfj4Vx=<MLzan%Yjthwoyd49lpye+jG@m6g?|wV!qzhLV#j~{){RQ(=4+}F?3J31m`v4I+pD%Z9L<G|<^4?olr6Ya6`IQ05fG3dC<+7uij|8G1jI-sjx|K5oPmJQz`y_m5EK9q09@|cqxq)O-yHr1=Jqk7Wl?M5?SAGCATq7f{w1>*i3(zF48(5N;M+gNmMP2&Lw;zaic%6Ba{Kh<F4UW!fLp<!DxI-PJvo?OrFICmaf~W4CxhFry8x_EwQSLJU!a<{z{q*c@Hs-5rxMj8C+Y>(yCROevpD}rF6vK~KuE_+Gh$%NJP-vI8G4f`L6q*RNP~>DpqGFUa5fizyz{17YzTRcBWJ`QTdH$*E`n=#iVeRG+6aADK|;MWB(a_jYJ-l=61r=C0eThWkDRX1)hPvjn~c~<eFO;?C~`iQcC2%2;K_mbNuff4p$Z=`@@N4gLre&K05Hk`FFx&AlAz0x12X|9OIgr>k;<Lxq*}R@I?OcP_Z`J}9=B8Zl-_W2pWNy536Tk9>H=CM6EyAR-b9|?n^%3tfg=Nz18tO(IJV3HIHmPEyEOVTn0Kxuc>e42kmDmuVfD7KGCzyWjOgE<`2XK!-d%!mU;6Cs(hXdoSXW2hWEE%Kh9{-aWAw#UlDccj_d6k5CSeY*)Fzf=pdRzE_B|$=-#9ipLa|$8mMImTw?wlMo4CaXgp7&Z{9^8ia2TQ)y>MlA-{(aU;-2?j)OeDvJwp*l@)xctNEoVjMWnk6uybUkw941Fxp9@tzdAyon)6u1=+K?suNJ{6mBfYT>Dpgs=w|~+Sv|O|Slqs7AQYIzS-Id98LZIA{(<FAseLx4>n0F#aDUs5sW6)ACa;VqX^E_BQ&%8aFYY}A2cH7_vFOWu*dN@p+ha}LNY46}|8h?c?^O@~bL7N&_ok?pULxp7%eO~M+IN{r8*S3-Y;f~?^#I`6_|ln9GW!z3Cz3?#u(D{cw3+&l4Gg0pnB_Te(NsWpK+^0(M=spUet$uUqnmS#0B2!uKM3dEP(DWd(zdZ8HTo?}o}ywl<~FTU=M@@N6NpfFpm)SNFObx$9BuVc`w24}DcNLAC=vW?3t$wyCb+N|28u44W^OsDa5K9vDE{P4_LM@U=Q7s{VqvCvWp1NL!nZ)9*gVvLwg<R|@J0<_P9S?+(*nlwlsRo|RaBV~H6!*Fv4{%XFcMKu$1^tN<yP-Z2mUOQ(VeBMmtysYcvzHbPpz5`A1rz+^R4&_PW7T8#b}cpE}zJkxfjpZXH3y^w^Xi|J0%Rs6_rVavs7}bb&^kI@9E>Zukqq#RvPVDQX|%2C;0bLv@2}SRs%n&UPip544!x&i_%=u_a4SnAOvA{9)MyT(YZrDF$)-2Y%pk7kXaBYX`v6{00jFA)$(b`@Vjc&rY1mH-jnC~c;9$KDjM3qW*Hh}QYlSBA)yjaW=9C|@LqQxq_R#eD2t(pF+aJ{$$bbkr&O?rpV4VE1nwYPpl3`yShbZ-Ww|-_N4R{d>514eIeu=`z<yMi`Jp{E20uq6y{GtB$-F~Jvc=I}$k<byBW0&#?SZq1MNw$U#ZI$X)mez%IG7CkLl4mYVCT&yLJ}pdB!E<q_I-M8ZNtwxwuzRHY_4$eX{6)(CntjjK^G+1{~<D`_$&HiSqa%M*(VZBQteAVzM-uOXe*SZV(w?hfVtttWvs4in+H>MxBw%O!2;pcJkBVf?NJ2-Es{mUyU}4@O75z=<yG^8w`tm3i^7dM4uXFU>&V3yY8)9Xe{`MIDS!shZa_v@Z%>P(WL2gnAE!6{+WhnMv!V0cA7J5%Zq{bdtE-6HJ}PxJm?o#+76mQ(p5H7s+$1_b7eGg#RCD<4b8#ZTco@t8*wOcA+abn@1Br{JQ$~~b!-dJCu6DE(qN4N=^31W<RX=z~0Dq>;WKo;~E!7qdaAFaJGZG5JHOBE%Xi~TZh8-=?MK9*Fzth2U3H7$RSV;DqNzs@kXPkb%J186+=tU&7IP+bqO`Oau?OA&4{`C=@6}f!U&RnXFM^lL6`t$TJBpfzH#(O1^$6qryB>aD|P1Fr}Bhlw#go2ePm5!UH!v>dAR4}9Ir%8`KXwV?H$34d&19mb15aBxEzwQ|v-Lv`w3g0z*atgHSV?!GUA44SdglXO}-6bbU5jk0MMJ;qdX#g#S{YvCJ);d^y2*RMaA~obVy#Rx+fd|cvv(&vlVF&g@pqHNqy9x6k0e~H9hC``xuJ9>u?c@0dv#~-&Ffae{^;~B%Dii^Kd^5Qq#PSX!kS2RABq(eWn75LToZ4ONhOO$(`Ag-N@Wc)&I3rXK7w|{a<NJ|!C$Kc@eO}W|6F|;)2e9EWipbkWpG>0}pA!bfZ^=~c7+87+3cXZ$K%hjaJzs|i2p*6Ruu9IVLjIRnDiV>t(R^EM52UswBFAS9)ZN)b&t8mvr|HrC-GzO$)o{DxZkUfj#6#`-sPqPU`Gi^z2>2|aiq)<qjm$5LH)dSG9}pr8<?c)XfF%Vbonm)&63>zfB?$mo<$P|d^4zf~X?iYhxA4yi`&}=#zBr#PZly>$gpcr@eXc%ij!@$_dfj858xRTw?TU5XkD;+~1K|(~DE0d62~!FvJT^v4^v9mQ&hiNhP!nx>ET>R%)w;t(BxM*acICctO1GfD!WD%yw04+IeE5k4B$?HJ{-1&7oXZ<VLrcmi(%4i<HA(y2D(BnxKV4nB=&IWP+j;$}=^llOU!*Mmx4uaoyJ{>wYby)!CrXUCuWazRB+h{_lkBzxSg)~D3gG&lIrsUFJXlCEFjA4M?`Y<dRGYC{CJLN^KUhC<n)s6sX|8^ES<%k8b@S7L0+X?1@JA#vJ>8bw{2qn4Uv9#Gd3T7JzY;|(OnP0C(1*%KgndkASZjc8?7U+`x#_X|&X3kd$*-IH0mtc=O^6j#kFCyxuw7+Mib;DQ{2nb@MCg5+fzh&9?CY+QpBemXgPl?jTJxu>z;1=X6mR-JVG3t0affuMDkOW``VMjvmbeg;TaLj`o@`uAY0q)2+3H)CD|6d`Z5PTR{HB17`E+R~xsk@qIZRmVAv}wLIE`6x`v!mQLK%ZF`blq?qh;=ye$0=eFFGKzl@vusIZu)B;pjPmXqt}3q%Q3v3=+Y;*(f*r5*#t>pG*{QJG+(HRZ}e$AZsprQ2&N#k0D^T0$~-~OMpTU{e>zB1Ra2t-Bq*gDi`sSy+h|{y2*)s|Al2TP-Xqqw6UNCb)V+`$_{HD)rCvBD4&Ckg=4ttyyGUQyJ+wccv$(r@i$^29w~3R_?fSff#h$_M$QpoZKn4yD8LGmHuavnr28DI@-D8b=$hz+VZp2$#jZ+_&g^-*SQU{|Y4W@xtqUYY-^|hPiK&rt5eo6Qd$j+W!>ljGdlJA8Xesmyit*FcRGh!7ZKXEym4V_ulm1xz#!2*sk{tIQxG`@S?kQ7!2##?#`^@VEBFtHu+6fIVj}tdQrK1E0VQugQ7uK9$NxHEaqXI6KuoZuiwT}SWkO<vCnFEdkeDnkG0Haw66CBE!r&{OGGs(ga&EteI)q_gh0fAoWB=-?x31V*W&Q`Sv6t)HLR;FEWT^f;eFlI<jhs%@$d@>LKrK%5(rYKxE#*=BjFiGA7yern~zYm~4C45^hWyGxQN7cEPM@mQtu7q5o`GhEjv<XQiu*#gF^sqt2TYn!6F0iZyG!$2BY?mU>g7Xmw@3XYn;sKaUJK$6>Fs+|`toAt#QR`&y(N#LE#0Dv8Av+`?Ru#W^Rd;74h&KZf;akke6Z49=4T0%l!NlWz)m6!2|1_Gnn2`OKS;EkkTU;02(#KSpg|o}1tCLx^Qf;UZRsAx(2&MN@%Fimrmkbi$sGwh(4nA04H;$XzhJJg{!&@O0=jQ3wTz2xojSJrhyx3Tcyj)ff8v!uVi#eqxkQc|+W39ol22Q#*PDo(WR;aGkTw8OZ9@1w^GSR(59l*f}&IE>St7f$KxK-yhP8#OBAO<vT)DprnUV0kXvDX<Pi8K(>WH*+eInfJ!4%RLQLUj+SAe4;@Kyfm8-Q=Y#bvqgHY7;vic_)_^h;4L<WZu4|1l*2IU-poA*O*hEd+lliP2tNlTSH18j7(~>V`%5DH9E8>JSl&e>SnlN_N*b7IoGFx{0;>8k%~K>)xIPCr4dIYgX~(kf*r>{#$*!djp-x{jL#~L9kU^%%AoSyfgocN!;VXtunhR~2yy{5(YdqF0~tY#!B5R8l-J0ICB47wg??<vy^#zd_xPqVj<Bl{F4stdG4<jP-xTQzpjiLMfpq82?tRldpnfnES78L!vCLb%gRFDNLxm~{KXAZVUjuTqYq~>|FUncHS7D4#SY<7_-PK2^|C4}{K9Cn^<nVs+P#y|3zl+((AD)>Wa@%nuU5B0w*264caT6nQoKw`t{sz-Cf3MVuyd@@3F=561(JUa<-JD<(Z7&~p!2G;LQ^6kA0ur>2^i}{Ha*OSqGGKctkD4#u8ReY0*j#g+7#W<=&)f)->&|@^BIz-!C*pW-15;vd%%)-?M^(e|g4M_$4I1^x0)_PG5(^q&6CJ|!_E4D!nLQ!74mq_!RJ#a*#E2f^`q^Y=CJMYhN{tn#c-&tCQHNWXN6SxFr)h&2d3U2J)&7QqoXzQpAOobs_$qs(Gu|Q*5Uh8DT;tl8PT~vvm$2>e6*3~MMmae*a#QJ>crWvGs&|nL0GG>e4(AO4ec7@mHQ|<Mfuy1vW4#q5Q3$K8ijY4vdn6B-1I$uY=fAG!$cITcv5@&Ik^nogz8ET4ien*>cIQR!GnDAB0!tpi4M@FPrgnu^{|~^tm#1#$()_y*bIl$w%l*dly*1jQp@}`?#*)+t`r#z1eQTzF5B)^bbB7qtn<Fj70-Tt909tD(tI>xhSt+yOO}y0`580orG+^inz^E~jOV3QmQn%_jH;uW7W(qUvMXw>7ryF9+6ncz45UP(<xFrF|9C6K?;rr~Iw3~+A9J{~ZV?Y{*!}=YE;Uy@}LwG@gi8yRrRRpswJy6B=!)71p`^Nk37JzY|ocH4w;Cx+8aQzzEc*Rm1P`wq)F<*z^CbsqV_=1|eCi?58iSUaUToqdEVB;2_RvtB3XM~C=Buo3CgmRTO!vOP05%0$SBniA(=gmhuo?&*pQ%ix@t{fR93r9xH>Lk}0$Q&*xMNL(FPsUAJw2F&SFS=}n0(>AFwNp~a$6S86zqv=(Wk_|W=T)!BiltN7lC+c&79ey){Tn>~ZC{1hEQ#n<jCP8T;Tj>f+ePTG^k9LmD<;u6A{OM-#9dj7#Q4l=h7%j3?Vq@Z<opny=?0ahAcRZfa6%n)Pz9%ymd%h&442S^7&p?!*w7;DPRkTR_2&gm5IEqFt&={%tFF=~&F}8@8!u{_K;*xeM{L=_MT4s+E#VLErqNWAr1M`Wxjp#TW~I3><3WD=!{d}P8kv{JjN5jyE^5*Uc(9VU#w#-YMg!Y>`(1Smq<P@-$wLyxfzgXa2IAg~QBZU&eS76Yeb-!0SKB`Cne>G4UjQXNEdOZ%k)1RkJW)1m=#&Hr;kL!S1KhFHayQ+wQ7I3=S3wI*nIq<EpX5H&kK-O;WX&Yarn`R*R3zcSgW`E>y(tFl-w*n?tq7WqgWjC+RjHUo*Iehkes6uqBQh_GCfvtr*W4nvL)OBQsfXNW67O0Bxe9)aZ)^cD7m{q)UiQ0AU(z0-+mO&o;(L%e$Ra0HM8mom2FX$dP(I||ll{dtQNeYtrz@Iff)-~F2Fh&*4Vp%_cl>VX|Co1JJN1*&`)3Z8C)6~E6>Bj19Q*~~@?Nx`>4H#-aW*s$+$I$qNKVXXhDDKJZy}~xJlk~uL!Ya1=&q91%93<38t5`W|MXKP3Se&!q`B^`RH+exDXT~sw+Z~LZfHy12~;ksk3(*aZ9?wgri%ZyN2))-JQPnljm;pV>IM+sZoOo=6O=6Rz=uN`%D;pg$v4Xfm692QfrCKl;3;d;NKlp`$664_ZvGFRCwBwsI}>c)#GjIY;bxnoA;Oz##J3YY;8J&kIDw(SqZ$OQ)v@7p#9vuPd?mq;B{eF5*N0pPCn<8VS12}%zddUBmH~WlJz6Qy#~P+$lt|fCHb!H!R9DRgE`*s~$EK-zb{)RNtqdX@Xy>d0z1yoC4qOg<bkKaR8+nv!X|dNHpu?mR`!?8}%5}v=NyVFQm~Mb9tHbdO^AbvTJ(8@Q+64}`A9Zm>E#;~;(VW*H7K!fJ5+y8S5uM#E4%*@tS46C;lNvuM8cKO(;LCwc>lOj(2@hXLS)J~NRAkE+5Paq>2j9E7RyE#)XjK(}gS7(ktU4$BG$glJ-Z&#jpWx9yq>Nb-Slu2%Q?prO5K6{hA7I1&1F+s7py(|F#Ab2*0JW^pA}&*Qh73wT4HRISUz%+@=MAEH5;ZXKQO`6`MU!=y-0j{}jpi?H@xp>xzM!Q2Cz7uC@UBEEyPQZ}jQ$d)G~6bRcac3$NZb}Wa0BBKQ$@c2b^sXr=2z4mU6<fTA<hUC1U3r?+bQgA-F_p;^y*-jmHeW=`Sn~<nR?49Xh9W9xQ)`Q1v>P6oJ{f%K698oG6mp4AzXxUQGRv5=Rn3hk^O+WAbtLjpPW*JAbo?4n`((+so(HkPu1f@F8@3q3Y}q#*qW2L+BfSc<aT_zIM+`R7Jlp;(gh>3xv!!v6^JmYFcQnxx7qiA+&)!^CnP#H@x0>Lti7J;xGRtcC_qURRN*`xK$eT0K}j%9o<(QHOgV*V+-gMK)G+Jbr>>-u?PbTZ^uo~;38TSTf-Ap;46NCoUG|;C<1Opr(uOtE;{ZgR<)7e80w})Q>;`f^GXXOuYfkTxNi*zFthI?`E91^$<q-l%OJMYu+A29PN{yIVnCHX;GRyNc2D&8E=CT}aT-t#U7XY;PR&&lsR8<bNHE33;vlvKj6ODE!#W?3F5h8@GS7y-<BCND&o8;RJbVi-J!vADxIW{&T-^kJV0YS%F<xw!m35{^N+Hcqyt>;Rq$+4_)rVzH1FLB2#jZRT>j=x=zVC|t9!^pVyjL;la0k=!}X&`jxBPPzOtbLCu2g@}IB$Ie73GAXTFC*ft3NIaQMEL9CLXX)R&T`_ax@WE*&UVe;zbwWVXB{A+c>j1oYHwbQ0d_wWRNmCPHk+f1Ss~-@hYrv6_rRk0G2Pt?l;cCGer3}Vjx#n@V4s#H@$k6_JIV#0!PW%_kU3k@pg<*}GYS(LC4`O&w3mx^bNm_22h5Mp8Tz1Ma^qaD^@l2p?XiM)qjF9!+)-kzm#}E)tKGqsj%pdI*@;t-B4ndgKSMe%GdE$d{12Ij>F9Tff0Na71_tJnek0;HENXFs-FBC$Oa-mGpE#66i_^2F0)LQF!J4)8_=E4m72V|X0ss8}J;5mY^m&4_oTpAfLU;-u!|T)&PcG`93Lz-()l|2wK0jS9v88b}c_5(FO>}ruE#%0fWUJdXh#Z@>28w2hTFS}I1>jcg_h^du^70L2&{O)->!y7_1+QuE)Dn|;x^g0pEn4Ipv!ij8bKyl?)yc*ON<0!%!&C;B=WhDQIR+qWlJxiZ=weOPPdeV|5zA!Vez50(KJtoA&@tftuxI@Kj*V2f{}dt`P#hb%fZX_Fw7+ZD#U4S)D-gK|))cr+j&3ka-R>aGa0BabLN782El@nB2DqViMSfj90%!tCSg~Z+xi<Lg5WY=Zipdm_t1U}Dnk4i>kj@z$DPQ;LoxPb%sEwSv9MkpFuz`8qMCt|U83i<8ug%uiLN4z*1}bl?S;c3&MT#cH#3cxN`T^E3-~6zvg6#uHjDd!e-!F3UZL+9?DF&~eSxf4d*+pl`{Px%jIZM!&%(OZ+WMZsgL!GX^+t9)fgq<og6)D#e114xalgf*s?p#peH61vo2NFH$*xd}R7u77A9>AG#Oz9vl_K;D1Mkz(|O|??;iqKXHr8J<=-chE0=)lyxx#DFlmKU^Mv>Nel_yb=(QWa=$c5?F2OE?`gB#(Cx+_+lX4sm<E2nG5iHL`brcBoCsD!em$034NII>HI<Q8|wz>-zsrw>OQ8ZBTFJJo!o}d>SL;ZJZa>8MbQoquRPjmeZN?f6GPXR!zqsd@|<;MPPPr2P|v-l%!OGS0IIC5bUZLv66S}Q*sVAv3ecn5*63Uf&R5n&{;X*?f;(%9psrKr%=9P+!N4i9$O^1>p=UY5NQ>Y$0<b_T^NxP=K+Nz?E&phz{;JQ@>Mex!qJ*2!=e+&(^jc&#>FjYJA+F(t^^kuvnTZMXK~rcT}6VLU0FmS*U1Qk5NlVTOF(EmS#!O)U;gyIpI1eh1vu{Z?|V%kZP|y(<DSd%sen93@T@MV7rsz%eI@?Cdcxk<PZ1V-P$XTo-TL3eo5qIU>Xxu4V&C@#BsTAM{3kfnC%ptMMZ{A1ilu_0IA;>?S%W1OTCnMEiRhi3SPDrJ*AB~WQ-yrlFs^6}ZVrFLI1bFA_i5rI0#TRKJ;jUR!;yp1vYh;UEi%<bWMMpP(W6bBh9k$vuR)iVecZ!-J&^1*n$idfe9kYfza|s?cdMVchpq2J3z;pKD7!#;@2#FbM+Pm|_1^So#kbjCN|7WaUTWmx!p6b_<B`0WZ-FDt*C3T?<bKKcqdR}2C`m7~EfGT#ru$A!u!bRF0cu^5i9+UJrPvT#I8={$3vzu5M`NRztqgi<R0r572P`TY+x!iq7k7^#W6Hefz2il>_5`?3DkZ67nG0tD;gFq!oea?;6idFlD6FaQS)vg|6vFKLO1Ic}b{s0SOSZUJyRp5LmaPMVBw=hxMvs!28I6_r+vNY%<NMcF@`MSZhOxJA1j@8~yhP-=Ho7GWOJLPo_oETsOy77Gv0w>V)EjIw?I}V1PQ9gaFOY93e|6m-`=V%*3hHeBU={bQQNO56paFwcY4cM@(-_2pyyhTrO<ij%5k6}!I!Z4J*dK0}uY$ueR93+VnNDP_Uzq}7!YEQ<LxCi#?wwCC0Bz`T1UuFdRfLaD7SJF_Sn60T=1<cP2Yk%!<r8n=ovGG|uS2g?rR`s?iGH+2BE5s=mlmI`XD7fY+(F7{Vy#>RG_<+ZOqIS^9^=D#hVw=nQ3obg2~Vq2m6?vSXIZ8f$U}#<OkyyK>5kjA4%ymDS}Q}G#T9vhWn+(u+^z2z=4dZP_gJbxc(u&)AF$IjkPLKzBnphnWvTR53g78JFJS$I+wk7NT_`X`8+OJ3&Iy0)5;~D$R(Uz6Ys)9Es7QOe_IDej_;L3OYi&0|P4%$PYhdd72f9{?hw8HEX|6Pk!t`*EABK>qrz{%2LPt1kNC&)+UKgFjM1l=18{PyZEynq4=Bufocw{yOFy?q%J8A(q5?6NDb18y;8%Ri%>S|#{UwTpQr2QZwCDd;`OL8G{Glm!P!jvc=_edSR$~>jVkEfXPU8DS7c7Ie_z_;{mXkzg|ectdrkr?RG6P&UO_y1^<W1^DHGVrjT_mAlW!C%$;gfm~hZtDmd35P}<EyBGl<+??8p)_~q%ZOvcmN*l4pk=aR%TCA8gFD>tt0YUwz#*S8g}*$rPB3TWKz_dUf{`ILtHk?sN9j*GkQQCTb1>N}AZs7OK)86~u?qHk@jHZ}3&FNJBxHH_zZbg4SG68kt4F*lfe3!4EbRG^L=y!``^{EtL&2rJK59FC1Rv~n8?KAld=%!6?%T}6VjaE$w101%=Cu^2Y_4i)tvE*eIuA#fOyo`o3dcZhS5_*gJ{h;Kb~FY)18n+2x33F;&rD6fREYD-yU;%HKNvsz2!0qgN<!e^Yw!KZRs#W;9UFN%oWp#0hjy8{u^dvDMD4EGEy%WPN`|e%P`udc+pu;bpBxLTYk$hucv7ZUNGf0}b!MFEpbcq!UiQ%`#$J`@A5hr|b(M@e4Nk%--rk-Q3ystGDZ?dTwVZ(pnnFwA?SL`>1w}ZT?iid4C2c=4lgeP~_BC-ts9{Z=5}OQ-4(}^4u8>Z!=bK0&nPn*o!%TV?|Hxm-x7|R{Llh$HO!R$se;PFu<%2z0`ig^UD&+~R+Vyy7f_DdKtjxsKNfGVP-k*VB{?l~N(JZ0ViDpBt%tvWk(#UIgrcI4cu&tVb9ahp_KHB4<AvBUvC$Q#*b_FZ__kx?O^-$uF+iu)2N_81_D2pRs*X6<5%cz>@osl!c8>A)S>dfKq4k46%2#F4m4KTIst5UWXGe>e&1}TJ8hb}-imrzX4Mb-DN#ygqm)^C<RM5cW<$<#3HkA$NgGgWCKkl;aFj|CHUrg-`u25UVVLr;I!tDPjp8GlLH%W^~PjFg~)NFx~4HzpRf!)1_)2RxO5drl#?mk$>_8<wBK;C_lwjkT#n?#Ce*eRMk*sZu{5t1IL}H8k{S4Dk`tu@}4Ph0Tt~L7xqfZKpA@ErlMJ#~GFb3~)Khtv-x=ik@jRa>J1ZQUZdZWnXJvK7+;3TI>#8vGB|!Vkq5|YLX4Bmev=)z*>b%5R_)ohKlpF1j`MNkn2nXZixnDDO-6r$qY@MYvaISaPTHUqBMn*-()4~lA;AC%Bzlu#N}|(aC#V8dpKEY5oV7|EA<H0m8#<S#!j$w@W=fTLL+96ASQ~$2votO`_n5<gf<b6-wEw7wIIaqiAYWT-&5#*&9W3aD<T*>5r^C$W_#m66BYOYHn1De9ick;4}>vb^=sRmbf1L1&Sg2Dr{>#<t$+)n2K2o5;4uk`&>X_+w4RE#U-+MxS0OF0xumd)K72kf2lwD+fdy>;fQoQ<(j-`Xy01DHk30b10klu8qrMcxig0<&5R}=G6xsuv(Uj;kT|0i4j#MR?f3%{C%3hk3O?QougzhgrpDBpJ?DCLkN=Ho#><N?4w+%`WlM&imkX|oi$VXDq=k>YE%5Wn|{{Gn>%JdIW9I|Y*1yO87GFl{YY+v7**i#!AznGFHPO{_R(jkCS^RR><|Eg&Rwr$GFMH9AHteuapLbtS;7-VbFI%yHolM4jfhlMZ8Vsm<l23^}5nLvdF+&~mcK;Zkh0)RL;@^Hdnagozi9>4!9-|L7r%gR4p7j@>a;eES;5Lm?ndjPz)lR-Ku<1CTLcC2F>%<}~7CmQ0AxAji=fh77yDNjr1rDLVVI&e6o0Rks6IVjtL6IRi20kD^A_;G1pdW6!@LGqv2RT-y9&9HL}zO^1Ji~j-ff9a*eW1;0R{8`IkRCP;_ad@z;Io1D<e*e8;Sz(HpdmL)?dg3xd9fJ8WOl(js&Si2Vm0w$IMyWtC5Ky)O`_v36fc~Nqhc%VHMjU$J4#sGL7(artMFG=ctzAZBR{uMqJj&U!OXZV1eunOoE%DudxA%0S*>>qAv--u|nKs^cET=2-@3>X`^_k8P!)NaymKXq>?ZR6c&}{7Lzu_}g<2Q~QJ`6HWmdujx6zIDMA;QDL8}ly>fNRch=+5xR3BLTe?@@BQo*pF%aAHu%El=C*m)^zK9&c4*ubC`{Dbn!UtFc<dIsE8^y^)bY?v&kXu3fg;qh`iN_9U(w*9DG|HX{Fp^-jK#JQ?2r+O)hiEEJ~{Do6&aSUfDTk2X1!`Fn5oiO^Glpk+H%AVnF^@A&hSxw}O7;XZCxrm#Xqds&lm9L-b`9>q-2xZcEUO$P{07-i}*II6q?<o?UgtFxF-ls41L4HhsEAWw<iRLboQ@7}tH{!A`{T2-Zn)n$DI4`Oug#SD!K1dyIaaY3qczv|j+$x-SUG8=$a%zOiocsX5>v;-)903F)^l<);<y>@to!%iTN2{Ub3wCjZ6NH5>d&@AOa`IBu0mfPW_Od&RlEcM1T6jNsg>lX+mSvkH!2qAJ}!Z3tdT+IM`misvI!^h5JQF+?{K6I}<n*nHnp^&X8upDD7NPhJ8Wqa6jHq9%e(3IIpDj%jx6JLK78~TwUhZ#2IpbLBjRZ!`4lg|gF_oNZU2O?U%C*}0+zdXdIZW=Ey8d~aPlXZ&$T-%z<ZvMCOEv^2wMq@FDMJt^<8z@@H^>crxI8e5|!EXd+bR}`aoumV3JE8|jDL^B)M#7^(=EIf@IZsl*Kis0zcnN(c_-X~5WcI%JVsnO-$!%~ry|gugOkOtwD)wzgitI3<JCe=k8l2Tc%Y@Xy7L!CiNRM;Qm7=<C$F?&dXFa$?!0mEG=_U5+XnF>c%xC_lz)8z6<hKEA{d$3;C<*G1X(d#<0FcLT1L(`Z$QtytBs@Kbfd-@RUgWRgeZR$49SxHbHeTOmNS`ZmLAidUv}F|rEqq^3x~r<opYJXNog;ZY&a0Q}3TJzE)Zhg!U|B>44OJwiru3LJ+R{zR?V|ruX#1O(r7EyPPYs<5*{N6n>~Dq7zyMeOx(c!Smo7;YaIpd&G*Pps1>unnp1lWCS@#MK3OUdgv1XwA`$JH+#K@fFCw6b9t4TQrYFyp7`$dyU;MKw+?Xd(NiPliJDj*gV5H+^I0Dd1?kCR3z?`b33)mzYqhS^a*7nLZ_gJOBMx0%?HgUHm=XW2u-l0DYbxI^05YO{lKy@ycC@dRZ~f)SwEAcS;LH$S8PXFDWT-xxjVX})Fit_bZaqr$2=KsqX(3#+c1ud;GqUHj$q!uOouqQ+xij5{qU4@=|g9P;uSWvf?3pO0X!UFf2d!XBLNLVIa+X2Jy-wwCxYiqKV`+us=Th7(-oIdlTq?Orn%KJeEFzU7DtBPXuICV3g|!Vl)IpQz&&4#vGWzxC0`<=89**x^!u7)$}*V5or23dy`PG={jQtcjMeHKzaqi0dH>^jJSI*)B>lHBatn70F&kDTrRI5BD8Yi?$yJgc?m0w31{)cq~r<GRhBQRq%Bk77aVJVbmZCi6<2u2tF#A<<_VHG(ZLCgX*oHu$I?J^NY8Z35``3AnuFG3XS``?`i*HRW}T;a9kLXqwe)UjJ|2H4F($C#WMxxTlAX-HQsZs35Cp@(y+Fc(~Svd$j_IDYuJg))RQ2G$%;v1W5Li(`l7v%SaCA}%G?mS5frhr>1JN5h9A4ve<{FT(sd1h$Fh0+F|8pu&Mp?%%V%rq)sro~+U!^x{G5!Wr1H<bgSn|tqZV{atV|&0`-vKZ!bPjlog{b`7olVpK!`|-@Xp2)AX3l^4!s)C3)UM^uu15`{aEUI|Le0xe$J9kh3Hy8#lylTq}^9l-nQ)M4MhdF&y@^~qIb!D<QrHTE<8a>^~=AbAFIa22QvINGw@crGn$$vYE}gDQB~7srumjqW9h~^xD5jG2qm7*DKY{GAksjz%Oe6e2OtoXEmmjc>f&|oS$xmu<aPJI14nT->sF)8vRrL*?1pxoDJ=UcKRQL@Izq}~NV~*X8>(_l3_8MmyUlBj=+!H_*4Vqt5bKI+F6>OYZlHwGE&tWLxx{fWW=+4?mF5((>ag*-cJj(F&;{zUnM}ETo_RlDpB#*WgLnX#lv|9^Y~G?vyc&QBkoD7xEPwRoSD@JBzup&L4I#JqQ#HZ>CwtJT_<qx5hUgL-Zvl;Zx!@p`)$Izd-|5UBB>=mr6&%<xTYCA!f(d^<WQvu$?ZltXatXZY_kb)=z>>@Y$P?L-IvWCMkQYktVHgF%#=F@N%~G3#K`+Nka8&hzBO&DC^%A~AHF-f_!fjuK?{ifgke7fe;!3OU5-<yZ`>!Qo(<d>624F+y&_5}QM~t%jn^jfb0A>k7hTJv-E4rGZFMx*MVK!f|hY$o=<AyQr%V)uQE@>;Cz4`m70Y_*s%*v%7cUEJFv)bWRXxw-lw+G@cfM_Y^X#N!e6~5kc%A7mib~=nONn_$sdwfPO)WzGyZ$+L1un!jxq`u^4p$pFPbKAIW&_Fg(rHbbdjd^-(k_AQjP~Wp_^wB!>qapTIK+R(o#9pXWxE+0$)|FmDf&!g)UXN=zOqte@zsH7rLRbFKqXrdcAqyl_-j>PK)IeL|tLM7dQoO7h7^*Rp05;+IJLgQZ%mp2<=}>Y+g1`j1BmxSm;9R`xs)HPG`C8SG{Uv0>Oc^E?c8|g$DKv;5e`r$yg)Xv<PNBGi9itaah5ah;q2im-PIx}SqO0`)Q1FL4rgx4V#br8AFj*<{fDLY@{I0f*)KiMOa^<gEh8mN~n!;<~T2D2YdJol)$T$Z}@hGeBV9VIwjueVu$@>UZ+W|6~r&#2ak=F(Ljfj>_*~0W*m9Lo@oC88*z*K3Q_7qzYY+BjL4|;^7cP<hR3>*N!?{SMn=>CMb;<*MX9#M!&$jJGt==-QogYcoJP)w>K3}IIQ?Lq@|fn&;DnfWQm`h3ouqRpyi!Er1n%M!!ad7vEZ@aGdq{#tNJ_8%k!{R8#RlOmCh2?>5vz~^mHBG{~aH|55CiJ3-YD~a*(tKEEgzl*N{*fktxze8E+8r6X+cGC2J5qWR?<(D!0=-~;#-@o}7sfp8k08DcB1qiML`ov^}1Xr6sHWtCQt!6`0_kt%o0Xud}i<c69dn})99|q$g2^p}N3$*V7fS@D64`XE-Y6xo5UmP@Urk&w{Mn)Cb2Lf6G$Jk=*aU4mH1x#1KIr(yInDlP}vs)K|;)j1B3eQF)1V04|Iw^lO1EZz<6^fYi_zz;3u<~Rj)^?sA{G;Uz0MWI!O{6Kw4S0C(3tF_UJ%UtPbW43f$Fm2wRQm7^h!Oseg+n&e-A22;x}U=FPbW->fY*!{z?4s{JyT2sA7X-XMkL+}O9x8GV&H76bBha{4?rc1iGl_&;jlic!Gf#B&GP$dnE^l)DonkJMdZu`QsDwg3Fe2!hsoapVxW<l57?SYJ(6()TBoZC*wPW@m$DUM$V0;@8p0;TLBBe>3q9ijqSp=){sX2#9pbtnzs!xg@Pu3^BadnZS(0RS`wagZcwS{HW8l^cqOUlN_I{PT6~u}uIIBo^X&`<)>#h(mCW_y+gPYqCva&ztuP$+-NCP3}?eJt5+D(j$sxtnYuoXsk<|J6`7qgi<#%-W>6fJvQd0`Y{v|GDwc@1X}Dwc^KYZOHPP{aV3nRG@0Xk1%O>bh1;(*D&MXTb^)SV5g3SX0*@!*KryIDvy$dd8fj<iusgrGh<}p>PEb=f0vCzyfh93^bImB#CT8t-_li^v_wA)J%De|Cz#-aRkRU1z|x9EtljT4<FSSOF6P!#Qg;A+;+w<M$fwvo0!T#T0OuT`0B;(gXMJ=<qjZ}IYiFOJXyw(TXSG1^L{X)RUf!IdU^I}QVXJ5!v=IKl)ev$C({$p7Sth=nI=0OAdaT633@Z?>7U*}-v|W;ch0oBM(6D|HS|wEbXPDcB^1AHQNUdluy#rX48y0z>w<u#4PwLGF^-c2zCSRP|F8;-p(gJJuCRf6kueBvL8QS3Eeud7%!s5^?I~^46?3PMlO3ojuO9x>HO(oYO3Hk-U1rbXV!@#4QwCAU!6iO;=~u(=;n6>PgQ`{5+pt9&ic5@7$ttuo2&EHAO`SEjI&W#dS;y$Gguvd|3WLJD!FxiCW@6$?fdQGMKzhMA26_7T4{xo5HZX2hal2_?l$~hiB4%mA^UHP{po6kos}9kQI!L3Y1|ck}4JW-iCd?G*W6vm$%gvqse-DmAObdT0N-)FOA%DqmYk(mlZUr@rG2o+3ejym2TS&TVr4@Nm>Fm&(eudd4i3>V$!fK68<nt&g-C39p5ix#V9`+qQh^~K$9%JS1B4nyunSt&pX-KI#BdZ}lK<Xv+)OZGRG0|5+7gE+pd8`b%AS3Oac<Sb4NnNO@2L1MuWnhbLWtTb#aOV|qsayVn2c~!Tx3{l7Oa|=!ld_R`L?0};?s-85HG9s-<jJ|n?PxQI>pB%AC#pnF-bK1KZzu{HC_m1LO3<pk*U@Tda0zlbs>66Ws&T;+8BU?&c|SVx1TgL|v_N1DHf}ou2CDn$Z{3y`!>rW7!QH1D9~C0ywGHCl{qo2UIpISCV3&%EIT6&wPC=K@#i{(Se6k9mXC@q|nCG>WBWg^pM-#Uaz>-x!<!PVHD`l+$1|j4ySC)B_sZe<5S?J1K$d+ReGC|9~XLuEQI>%F<QVvgptMX_D&-_}RBEz_Si!&BgTc7)~-jDO?s|~h95Grof!aMJK0)0x&q{&2lC?}jf<UJO!Xt4@629#fX(6i=K&gbDp2Jf(J-%e^}i3Xmc44@`bW?X;%nA<3ae}x*%A+=8Yj_DWf1Pe(3ER)nlfxDbTA^;cg#lx7X#L_=O2!pP+e5$m2XTt7I*y3JVe>lfb!odn`onKn#*tJG#?i}!?ZHiuKswu4QmiNoQGV+VW*Q~Z6)Umn9{)1s=1ic$faVa`MOm1YwYx=*UQ)Mf^ri5ks9~3<48h2B{ecKu4h-i}5RinxbT0t5nxWnA{80fp)pEwp9K>fN2I}p96M;L^5iZh45wxnb>cN4afIz4q|lLTF?Psl+dzzjhr+`9P1M%1_%31LzwUg|CXo=Ikx@L~1RfDMT8pk;tP54~L!9sWq^x+8w_6<J>gBy$O{tCcxsFy$ZmfJ8&mio)i($Q7;R3zs8;7jg}%cpYXBDCzwE*!{`L^wN-ZLFelfN+_i2yRW!UnPw9s0b<+2cin><w^>N<*yWK1!0|u=K^j<+sCxL?L**5PH<*&`MMu9z-+BE>O-3n2rPI@<@8i({k}nL=$_)<eB54!AP(lHAYQ@gATWX+L%#|LhT^qtNRsDzYX#x$!iuAm>fUAc5mnt*^+S(+p=e^guj&0SLjW?1PPE^i4f56*i$_uDD)C`zOE;bsO*9nEW-D%9@_|bA|Op!JXTBJupxpY+WNTTlvAdZt;K<BHAokeE>T%iQ&$azdU@Mwmr4a~sH;u$!D^?h^}9p9oeoHM$Z)F4U@F7ksrD6sg?y)-VQ?443d8PUCI$v{j;L^cr=rX_y_rUan`%9>amD0bSMfIan7`fa4wstI4`bI<P>vTkD?Lx%mF+TldG7dRpZP?rgIWCEe*_i{?3pt@+kFqlLpubpl?|CWgtl5ZD35FJmLeper_Yu8q{`D&;0d>V0s=(Y0J2CIQY!W4>XGIUN|f5U#S=@?=n{ZGh>Vc&LkE_3<kI{jR(a}g-n35F%x`})nLYx<41S-=4{3t-qRz=6#I1h83vM675AcG~RQn*XnpS67N2c-dZ*lp}AvDl{<QBmu!?xz}dOvgW!*d7V51<w5uo=nUQdtnAvgx2Ehr1e%Cf#r4=Pm6lWG7OS?1B;r`UX7>Nyu0DNjNa?s!y%Rr>(AH;g_pOi{6G6qKSCy%KzghBIU0=?97bEa}iHKEcFZ`%Af715*V==-nq=r~Vp@KiXLc{wm<f^M}p5T6=TepwjTXSU&K4?-QfC36Q90gE7fdmeaAVGkFiNi5~1`t3wKm!p59FE9D+e5ldyAD(+Zu6gdQ@Q{GAb^A7b^;loFJ1MnaW9)ho=fJ<|6Z>-|8#dzCIjC__PO1+-%jEg?Ovx)xpQydgD-KOIC{#wTRW-OSMfV*5NOo_<xX9!ztVlv{AGO*;4|g<Ts7TiXZKrnz!vB(spzVMz2D<VMH2B}&6eomc;B!S%+;iV73ZLfWJ+J9&|=9>)T=sC`UR+LJt%6WonMf6=RkYIcKEWXrmnG<VROK2tor<w2v6SR8~R6Ht}5sM(|5d+$FH*`j<b`~=|g5$_nwQirUv1pC;H2P0|5*X2TX<UR{N#Sn^`dR^OlL!)!WyP-|mAEW&YeU$UP6mf2Qa1yY=0fv*wj7{En=@|A@A29O26vNTa?dm2JG-oYxs*^8LQ2_s=yh8VVy~Jc&}?Gq4iDWE9bwBNGbcm$gnh(i47$&oBa0|Gi@<XdT0L42AH$M`5||43F18UCB?DALCtE&XleVw_~@v+OK_E$J9kA62&Y^3O$>pp->Xplcq4-<mH@V$XXGcl2bqw6sbwjBMLS3YsJsGr{C(9A-CmS>|Vqx%?@-q(ELs&l4rO|pFfNw)_acU+po#0^KGp*FU3$MDQ~KFA!TdG>#R-$1nRU$q=okq7ZLvy`x?y0+9Qp-zGSsdP8aeu)@{%IQ4Ai|>F>YfN!UU6_M`+{-vk{#g=(m3+}nB|vNH37aOv{yl-#e6t3EueuFom_)~~IuWo^5U{}r>krZ>mz`H(I51a9P;IpL=6E0o|>D!Hnzd&wV~%zXJ{aFYLbNRepNVI)Y(&HfHCT9qc-Tiw(+l~DQJw-r*UH9K-j)!U9J(jUynD$!izrOSU;-574ark<{we3vnm;!4nh*vEo=Fp05n@uI~6QafXJek^cpn}hq>AA9QSPI-iXdEZLc?^wTo4fpw`cPZaR<jTLkypmSTE5GEM>rCI|{0iN36R%(_cU2gWTg{sOFJun(L_%4HtrDs5R~b7AC^eNQWCvBUo4)OTa*6~}nt=t8HIWU8io}#)5<*T!04X8XN#4vjIPi8F4T{(r#Zu0qNKT@pB_)KE(5UF}aFJN;0XYyG4TS{>3k;fN0?<eqF(LppJEZOgOVl7jrPS$kI(l&c<-~+GSWs-RkUmhvUL0~E+Q`C!K}<f8?9xgU4vK`j6Nu>Qz*4DT7YB!!TBieaQSpGt)Eb0BN@Z*`APvZaH^v9#@rqdu-*<QG8VU`K6&F|#rS|j@BP3F^*UvzL@j+93W5t3Jgbdpg32)RiSbZ=B!3KX7vLZyG@v+3XnJ$-1j+7}jpcvKTDI{8Ol!6LC#*~e`WTZkvOnGs{iAJu(DwBCA%f}Kysgx2l*<2bN3JuYO1@ibP<l)e^pgoYDROk{tpG*s%Y-A=b7>M_c5n=>Z(cl6xz-hn$6{(@GQ@X7$Z`*`?3fq%N_E(*<&%WFfe(f}Uq*>ksTYFm(q3H8x-_#evWoM_(`8^g{?&f}-a`VTomvx3!BNgWN+;6Qk&C5~TzJ*N_bd~p3sz@YHA7uCI`29=GjH5W~o<UWvAoA=!eAd2|IbCfuODvH);r1+9Yn|j@DFx|0Q^R~K<x6fUIcrc)I5kZG6!|My1sO33$OyUk7kQKS&bx`BNDsQc`wk9Ae<b1&%4&B6Qv9_`{@M3SUCST0gnAOndojw&@$-MAS)D^H@Z2{{YF6Rq;_L3ie5s%6GE<3!-9(`?+l2(_E?tOw?iVI^*NS*Fx)l=f%~m6$Fdz&Ee-Wq8P~F7wW7mJ)_PMvc@2RWXR^4{KPG5DKt^()&|Jm=Ax4YHZUHxCa#GRcot$9O|G6VN@KzzIRp|0Ag1<%<8m`HgX@Po@1;XND-Q{?5Qqpd%Qn@A@8+RQYNMx)ZiM}$bX3mZ-1%40}>3lV?JH=R0b|CqNoclWog8bkIN((q-EX^U8p7n-_9cbgz0gu;R*;#OwKI(}Vcx4yc%a^le4xm!QDk!J6J4V6_(xOss=6!91=gwwW{NVLMuR{HhVRM&Eh7jQLM*hMMZ$lKco7V=ORo#pvNo{xp~MplPn#Kn>}kw<+n6h?%hpi8?*|3-Ne$M1M0^=HbZKHX+$-M4VRwJH4GdjVhNR?XG6&J>3UH0o(0E@5~P*dh|?Uc=Ufne20W{n);Vx`mt^@wySW?w){vTzzj>hx>FBHtXG{>0IG;&;GUB^cLy%%L?C0j$;IM(cCXmlO5(3+H8_S(W-h3opQ5xx+WfR_NR~?cK5bi1z*1E6m4>|A_U{OX)2MK4o#{|U`H7UTO^6RN=sx?#;Xc0Ki8Wu()!(i!?_~?3Ep^n^Ec@-hJCNXY#}G8#ZN<{S0O$39L(KJ{POwlbDZ9i1C+h3uns)w7gbgI)Y<mEe*5ZLTZ2rS;{j3ihmr<)JzuYHQ7Qjm^8ZpC1B4HstwM0&K7UIgyDNRn&9qrHb6s2F2h+Cu=Kt;2n>6lOYr?1gn@`;~wrlyB9ZR-tQrWFcmvGbhAUo|WKjt)bb2BB1+{BHXV3Qe<U~k%kZdH9$rvDdoy3YM+YIUzc_zUtJ0qd0YsdFdiXRiVvoPQTS_ps6aF1!~NstpMV(V;akv_vahSvYYK{&w8WZ9;JhL!_-U?5B=f`)l8{p%}=ai)B)gxh&i6rw<!r$j$dXrthw?Mn+^_BcKVCgnd=`+%M#RO%q}Q4cLWUF6t7Vzim1HZMwc@*4$2RP!~VUcRc>)t_}jUrQf~{0Rb>j910YeH~=cUS9NgRa|gf2`}CK$L+7nNVURTEW%?}JtwWLSd+%6MXRlEz{WP8SN^kdP1}W&!rIet?J^#D&uScBQ`OBo)W^b&SsXg~ze^|Mc0|yPld<Us<>q140sR3tCxSyaW%znA-m2S@8|1Pihs(iiKyje5%ht8l04o7yrq<~a%*cjv+gd*X-gC-OSow4QeoO*GPnH)cWqHhb_3k+RFzb&Lp+$6GZ)cmVQBrp4w+E0yHBcz<QoajQmWpUGTlyWYXxSUi@Q{9KN?sg>3UM}h0|H9_RnOc|g4`l8k@2T1}WM0rchnmT?=}Md&gqp7&SsreCr=W<o)!X!(rmHqX1ww9Leuj}{;BTH3$r)y((WvGpft89TT<8fOuZGGml7PCAbaS~_qSsWxrm%6V)Vs;ATHL7n1YP1FGh<C_bNaCIUQ=(qO4D9PnQf{}p=PT_EH7vzE~5N&T~kJ6A)Gh~OEi*RQ<3@=(eAm&?Y`W-?s2kf%i7FAroLGzI)N(QjDP+l@4TA<Htd%{p=ibVpCr;4A`^z^9KLJs!{<o5?AKgI!fFEv3@9M+=1_m_VJmwsbe9i0)#lZ9xzGG~J@)tBIr($xjy*Mq26}4R-Xjf97~nccB*pQ&y6=bn`kdxg!&x*AqFqmBlUB2NX)@8Xq(KA7%i1M((Aj@8X}Fai)7^+-!L|uGH7g?JtjGub5rxez7aP}*m5~t>lTu;PU}HsvrPJV$D;f>w>umxVDy>rK3S9UPHbZP!i&A&XwO~6bASHjc+Ar1V^rz=Qj|>N*7$-u~rDz{C(zCqeUVG1JYFyc8)hpr9x2pI6F(~4JNPxl=PTrJd+H6pX(lV4Fa}me)M)HG@QBtgt5;IeYmooH;k0NBE6Dg&LpmJ!NW@D1S*WUZNjO3Ovo6j8vgTb`tUf1n+I;k<odKQzxuqe2=ZT+p^*1bE*x}ne0YxdYF)YrcM>1sl*#IZ^-%ODjBNfMD$3`NS~r^kwEK#XHB7)r%feC{`A=c}lwNRVhRgc7$5+Tvv2uCI$MZ@$EzlgUz?>GG$fr<xHR$Vg5es3Zvq2?(-Fqsc@F4{=q~Rnz-!@*mnIwc$YVpwDAV2Z;&JO?7CG85RhZ{9bR{9*Z6}8dXo~A^f;_`s$k=jY4sg6$+`6Odutoo4`tyl18+EIf#~_iv>#pDT$W2%G8xz+G?|FtQU*JH$V}N1tX;g*<bvF4^kKUw6%!QfQi&9;c95C*!b9doWkt)l*5Pa8qJaJyT{F-g-d+A3LlX`hBr}G39o}@F1PJTLIZ|`Ohh&sjRajTyp0D284#G1!2m)=2Jtmbo6VAlCLqOuq=^sAm02PbTOkez2ZUBIHrb#Uy&qUCY87IE+D0`FBm#uv0q4Xg^)UfW8eH}xIt_~if@m2?uIs^rC~iJTf;3m9DsnucXzl5vA~l1gd`PnkOP7m+qS#TN%UiiFpNC7uB_#!^XH}8W!^6so`0;#zw2TMrfn&+!aN<LQ!{KmNelQ-)vnXX;JRgjN(kQ4d%{VGFG+Xzy%wn~V@}vl@v|%xR94H1Cjg%=dSQ#k#h=_<5l?9Z^Vrgt}I2=ynB6D>Y;-DZZc=qh#5C_EeqXSt=qF6ANM#hV(LSZ@`X6c<^N{wYj@^=r+O3fBt)$4_PoRY1>9S~+|PZL;5ucO8)A&&PWJ%b=I0=qa=^FQl)tUXRYo=@`wlWDDEp3U~qT5HWCdykKWMduN18iLB8ULMuft?0rc9XM6Gtj&dUS#Mde%LRhdaIC^-5Q>gL5>qTLbB~V(f?*CvBO-#s(U7fMKhhy7QwcUzt_#IRS`q@FOLdg_fEtZPvvv$ZN}oCCY<<~hJ2W&FXv9X0Ac9*84lzht@(~Cbw4%>(1ujd6#-%DQ$Ok6wwPivOA$|Me<9Wa|LV6X%KuTyhIvEG};OzC|0u_1)@&E#^Y_2u<Scjz0(CG<QSxlKyHiej69RVTYMTn|;(emxI@W3*l*YcP~5EdFAXHiCcyoJw-3>qE}gq(O(FZ~6HD3e5Hc;S<6HTpOYBr(?q526TA280MACBz0A*~!jI6}8u@6NIsGZ@dmZJMq(r?vow}L44Nkw-66SQe^vlA`hfIxsV(d5B8woPz#HE$i$eyqGL(mpwN&}kkdhBy5^iR)Y#Ph5vAuy;b>?SdqRDT4aTOWZDbl)bRb7c+8DGNgsq3T)I&l%tWJbjBxu7Ta8TgS=krPSM0`=}iT0w@6X_*tm&Sh9em-ecQqS5|9!$j9fKJ3|!I#|2(x(d&u>nsThGLHJFf$Y*xYOw{M)D^)s<s-&15zo|+AK&!3^M+L%B37w1PU23D-?rFXE#MqlsJ0G9yL4Ea49w{B1F`<94sIvCR$E7B3KDjMFr%rxv`|B@ra&_jEl^P2r^x0zmY@3GG&^W>8|y74B|*01+7>yv0{wifdUIlmbEOO1QqE>$+hoYhzh9r9u^`<h-XC*Jw)L6B#zjGS{H4p&=8{qV#7A9#Tc7wU8uXs<aMbDA=#lSHB3iELW~LxnUr9GS%73X$;nAJGMtquSuPjLs`AL8H$9$)yQlawdRL}oksh2NX3A+aD8vZK$;ToHg9ijb^pRFnj^+;-N|0vI13FeYpU-Oy<DyY%8qJd$P}^1+2Nn*LSs*XaCW6c5;_LxQAsJ62Gwx@>u6kmOpHJ$-dQv@^)D+SlF~a9TC?o^vf=zv(#S8%wXs?r8K;mH2S_6VbsLP!QgD$QdTg%7j?v6c{gF-`2Bml6(gHA&O5)z6H69~jfqyi$-C3ugbDJVD`3&$c?Q^J3(n>V@NF?G36b)|!;m4la}-A}b`gwh(({Vca{gn^sa+1oi7#ZN^>RyP7woja}UGHeU8my^7kF?8CXh*;TD(C6xv>&*Z8;bW^1cH^i%t1gEFufrx~WwtC5%G7s1`?kERaOHxKTA8=~b+<#XFXaQs?#$nrbB(>nWLjH^3gCeV18c(!hA!W6f+6@~ghq@AC}2{6Nafk~Gew{P3Oovg7_#}Obk;desR#f70RXc=02~^c3FP5;G#XC?J@G!YA&HdB59PB!EgBYLI*4SbK?VU50vLcm0000^`c~@@3*?_!1Ni{1UdFRWZ8Yr^=@W+La3?)};q>Ik#T~t)4$cU$V;NDs%>G$Iy=ZV5$oG>v+byPE%4l5`vPrT#l;m2NSGE7<da10q=D@nUrWm%3Oxjy1QGRx&aS)Hxbt~cwHD7x)>>3S;nUz1dsw7;rBZW7oc2(V%{@vkxBVwuPaU<_UBbnst?RPd1>?KPn$-@(NES_{jHRZ33rGUAh<pU>TKP@-p(@CT%@fdTiv{u+?dEB_<CuF=HfRgqhYojfkUJGRJ5=Us)SyArAq4f{WqjO{VN0I`i!-ni~u_^mT6dU%uBd7Or{?#QqOn65r!7@#<044|MdIdH5<x#Wg9>+lyzh-pCG;nF7&#pKi72MEBl_g^ad=_xpN%D5lj!(!A+OVZOac+)RO9<!wiK22Z23t!{goKxL6+jc&%20UP8B&`bH-_-B>8de0W=d+8X-taObKVYJRv;eJal8%5X`Hu(??NB2|8D4@spISM8)~=$0l50#f2tRY4W&SZ7o-6ZsTZsQaW^V%(+N|bgpv?&j5HN=O%5Ps1La5Q0Hp?G%|SAu_Q3rsm<+Oc0D(#u14sVMpC#V^KN>xn6_A0Cn~>!SgSuP0ba)PQc%Vdm$J=NF?-~an19Pa>U~y3yC3oGf>A9{2s>B_945=uC+hb;LWw8B$5c{M6)pL?Pi1xJ}s#9O9>J~dj7e{a*2wL(?M}U-gk`8%4vjid_uYs&SGcfnl%Pd@aKXetz<^OV#m4%caOQ@(gNkp=Nehde#?a%YUf{&=rJUGq;f?LmUGPJ7+jo7dzboKvnamJ@X(pNQ=>}_=&EX+l#(+JBVl;)Pa0rNLeFYsM^CY>WQdOI6Q*wY6BfIia0*Mq0CT!yI3JH_<j$*MTn{9Kk4atzS<a#}HRly2b4<INJeInl?T;)(wF924kz#h)knczT&QXXJPj4X=>2I8^t!j2va1apjp+HN|7Qs0&)V?N)(9W_J2uYijKVJytG*8y$sVLAi%&kb<ldf3BBG9t^o7s^LxJ!TJ9%`XNjsoEZd$aQS%$A1{`&YzJ;-Tmt5AoW*nn$hB<WCVL5+VK}jDOH|-occ!_}GUU8m^^u~abNE=h!8TIwtqnhl*@x*#rr=q9BKCcFp)X&+O-pMZfs7U|X%^X;s*aPScC5CMZUt=IXW?ZqQl6>FhPY-}^~8;N!uACCHo{2Aq&leMVa6RK`MhzSIG*BNQn%0`(2fbsGkt)@4h3nzQhdKHhg?^*?w+T~hXqG9F_#8yqX(c{er5UhjR!~YdidsqU1kjnHzq}|W662yWLN+&ue3+e#}$Lf2Sb6f;^NUgqiiv!q<wc!#OP@vy`cWhuwISHi^|~@k3Teyu83Qy(-~rwER)o`(6g6)I6>*1UQzP;S2m2-1FgiI*mg`xkbiL!m>wJ${Vz;1;Z%o4Yu?CFHsq_c-n{Md^V&*SH<IGc>>~`@8`(VUpcmOWh?AKn4{f9{YM+EI9ns2tsu-F^$}y6=dv#A?3;Yj!hKWdx%7rr2K=O|j7^&>kS^VfRe1T{_rPuzFRZOdv_k9DuXhF*A6kKLN)y=pu3rVqf54`GB_W*S$(6HCFd}+gqlJX4mD>{7`K)HqcCQKU}|9NjUN#ne)x&ixdWT&=aL6j=jc3#=dcjJoCK<fu-E$aiSn3<qyJ1*g7$+w`Yxc^JooX$V`%p$VbmC6afcd|DpGfq^xOFghMJI8)Kt)Nw#kx*`Vq>z5%NK$SoQ_CTU`du&vL+tN=e;w#{=Vb40GB8PCIg6~BBxcO4k?N{mX7MF)BYAZjuYA!B55qSVs{56Jg(#v!Y_FA3>zZZ6f{&jKB8f#FBsrV!7@r-NCDhDy&;FeY3O|`xE?r|qi%x@D3Z~TBmMnyA1{?<mkv%1|%Mcm-xVbU)6Dz9qw&c6^E&XqWG8o?W9w{6t?YuVx9Q)dHBA!%-)zIcO^P5uJkFkCB;lHHI3Vt_;4b$GYfU{4wl)Uc$N+qwFeT3mBlh!y>u%5Kf)aTOQW4_80-Na>1?C5f3JdN7~P<!!ZtK70_oB_~T;$Q=K9G;l~Rk7O}0Hu?*-S+yByUOLjfAJU90iTQTo|%Qub6h~hA_)8DhIAknzU*K-b7DTIz<H1(prL}Qv$y4xPthf>h#W}6NW&dQ!EJK?X%Ub_HXV9zWTu-1cnG3oj2NDCA{laBelOLc&=v#Cmfg9zu2pk*>t7~Dpv!A}B$ASiL}t-7q`-@O*NG3#AqCA)TW__Q;^z;l1Dl^8)fNO&DAXW^S5DX*h9>xNGyAVUV-j)u1zO1qPW#Jzq%m*o1*A17IT(8Xv@@zFr`^xRmAasz${fED+nGZgpztZ-&<rX?WfK}ORlAT?N=1fBn_ckhiy;Wx#-KIm^$a@2|6EX^Z%rN#I)#3;$>WU;+yr9=7rznm>bI?n&}nlK;S0_mO9pdj1Dpj}Y~7;RUB%NchtBX(GUBo$iq`qy^uYhne8ibCu65*_!h?pa9r;dnYdCpif$T_5WFYkku8O|mHS`Gw`_vlvw5ttgCS@@bs0-8x@mcYE#xn2;INm#Ad<*_A`Z$nS-IAeIgp*~2r0*+I1j^;SBLkpk@N?W!CK;nHsNb~|Bwlo8K(bh(;$?(RJ*3TOu3rk&-^v~${$N5(Vn%WlU^)DoAl@xxVWw$A>hg6A`Bg)vKRLl!@=Noo;%ydJW&{2McLcdOs%<Sg3@DK50$i(BrY|yL(-_9IB~(K6Xz9H}eMq7@{syF>3O!e4X<hM-S+f7HbAfnGPzZwN5X>O!Z=d-uxUd}fB5ml1-E(NLrG~Y6^WFUD_6vkymLlwOTgw<*uSO%#zP5f-6u)B~h=5&qO^HX<laTrGE+>3$5G5Yd)spL+wo7m}@!>K%3-BxH>)^r|nvPhZAZ+c4W<|)kh=(f<JvTkIc9h!pZ7PngRQiAL6c%8<jC{Dv%X~wmsDa`2Z*Jb(N5^56_mgXMNdf|*gNLHF)M7(!n~H}tk2JM76*i5L-o%#%s@MaQih)*{a~0y_RP$$7O+4Y+cVD&fG~QBj>tA{Osdso*{!>_C0w;Z;gRWoG%jXjLt8JX4+B@fZfyDW;M3iRQOS2)<AYzeL7;~ZyC4pcJ1d5680muOsZhwS=8wM#l<*JZH?~b0k^1=B>ArG3QT`)}G397#7smmaF`3bU-qj|ujQB)IgAt6g*ri6k~qs%Ef3=+m6>)L=hdKrC_(jQ>1J_|_14blfu-}L|yn0#@{D`@nIo^oNd20=2p3Kih=<HRwM(g0AxSHbBRfZza2o__5%HorboPtoW<C|zL93#haucyo3Hume8|gNpG3=bZdz^#fFhMK#9t7m^=N#N_q>#DB<ZAdsvEiv1d>w9@PC!5KpN*L!sLC?`_tR5AArr3IygQL@<?*<>_zO|&QFe#|-1Vj}>XKguA%@?-~MAqf$CojaH6yN4XdWunhTtK&|r1$H_s1&C@Bz<K$7j}_h*v|In+4@zn}6Rmu{e))@EV@+%JgU@eph6z<Bzv?H1NN0)h@AXm|P>1WKq^?zY-J;>0yr(+8%bfgRBKTS&fs57E=wgY-IPVPmf|1c-GmG8>GX3Fl8%hlM#OQs(<A>>VB(9gvVR%Huw`PSUg&5gh(+z6SD$#$yk2iQR#waV-x;W8!AO{+E!e-b$c(PzRI%&-UVq-zK2c8|+kG8IzSIbS+1uk(AKFjx0W!BX$tcPy2`{;ngjs}P38q~%vS#BaA9X%^u*!kB6JvzXcrUe37)Yp1v2_HI8k3;1wAvpOdI0WCvW?ezR9n;U=0JoPV*$IaX5?VsTwO6jHF-Uy~Mkz*7RRT%hg4J(Xdj!K7aNz9}g@gObK<f;_m%*9}ZQsG%d5%DkL7>u8jW)EPM;N1f5JpRd{Y&wrO<=CmwGY<Y<ucR3mBQAtXa1sE;nQ88Iu+AzZH1qyD45RK^wDgspMD0Y4pOd&A<_9OQr4Izv5X?JB!Vnf6xfAAqDBjIZkN5~_sy9X|NSGCA_|ZcKONfDPO{cJf|pS+Yj(}VoICpJO`lB?8ECFIF_pWCh{n^GNlcRY#{OpF+Kaf2<6RCB<_ZVlJ_#0Xwg8d&7cNpN3&7rWiEJTI?t69POI=s95j0QeBJw{-rba=_Hy$lYAu07PU{$sKbKZRz6)P-OeKKv1o_+7i5e9~)Q=VptOhMd}T=<3T%G-nG(-00cVpSDsRIR1rr$2&xU{U4(svQBO8iu<A2Tf!DEnd+AmPUQC9+r9hS-%@=$rJDJ-41?H^)Q@SY;X+Q)|xiu%D@YzZ%p@W5BE##4Wx0pdx8V|D9E|CE<wel`=n~K{tI8mh<ybT;HGc9d5`?)Z?@Lmtw<r2)gKov8f!bgn~4V}yVwoL<^{f%Nn*j05A@@6+@uk_N`lJ{DVst9^M{T7hD`jM^zv*bM&bQyQ&T?9x`)KR3?+*3Xx^i9Kdv0_?dUH>Hy}q`8Ha){CEO8DE=5OXVAI~zO0c70jj^wF%eGf2b#DH73kJdQbKJtyYBEDK(eZZDK?`X0xl$9D2D}r65?$~D_#;Ohl&@9ktCD%`b!u4iee7S-X$^TuyT%yxQl=be>0rRViNa<lQa_Ta`qGo&UCOh%J74fj&>PcgV-8GQXB<n<yfZ1pWDAYhcg)2~wMy|Vf*j%oahS#jIy1qC5K`#2)x*3f`=k#51;;P$B*Ihal9El@!GC|PgJsHa-_gN|>3~~+O|>Vz^X(Xe6K(@MHyqV0Ah~ydZCWbgJhEq5GNGVTBkb|MHlN(*`pR){K6N<!OQ(v$-6U>O-Xd%P!2DNEl+`#21Zjkp2EVE?eNj01sqT;@cl(i|K9K+>XjdnbeT#{C4)u+jIPMh6-?2cyVHQLXCh18@_9y6f?d8B!@b(%?;Q59d7n)?Mmu!C=h!8ZIVHt)qJ^34HFmS1Z-<Xa?YdtUshYFqg&EkS}SN=K2xZ3^VBbA}M2xQ3px7QZ$iQjtd>JC+m*UT!xPO3uBqC8=*(F6@Wi`y%A8uyOYdzo0;96SjzE!c%-octih6x&dTFJ??TmW2vfIG&WrmDpa4G?PzXDQXCFATM*?!($j&?w!|YeNsS$Fd_3DDq?TvpFx$VtDk87`zj`j6I=LE#7n?69G=xKyTP}{3PKH5x(PU|x3B<={?m>e&dT8R<MRgxE(2faxl7e-Qd^^BD2HdS+g)*`=DM<xP!m=rp7D1IWn`aEEG~6)g_V<(xugyb<wl2bDdM64cIVJYH=-=Qjkds_xv_U>K>~#x$?^)-*5hx8O=gWA2qe5YrX4<%@-lH<4X&$;x5V+-1YkRJY9-1T!l#N}{9%e1YvK8D(RITFdS%#6wY*2&sL-{FRyrqukGcOwB~Km`3f08vwoZxT=GHZ93Vw}suB_;p38c0;B7*ce(z_}~K_ahL_e0A}Z9hTJ^KzZvT3WHY|CEbt>KprD-)IpYe*X%&Md^Hc%?cn1I9lk^-;i4l((JIBf-wx~0vPLU{*jP!#tDPmGb0loX>g3W8$7nPgIgXG5{p=4(!i0z^%44^XL?!_tbucofFh8kUHMm2ceA7qnQS_Ca}Lx*ZIN3%D=1<-tN%9OhJ=*?kqR8LWC3^txE^e5gj-SYM1TiXk35jzx?Q)bN`Nuvni15g4BxPcsy<w#Xs#Yd2nR+}D>$oR+)r&lV_<x;8aMZcaKZMyyeCocV8gQF!qb0v^(q#fKj7M8*lWLJZnb0dT(0YZ@K&}~c3De3_kxCi8e|36+V^FZbtT;k_N#%|4~|MY#<$J?(plJ%C8Z_K8t#PQ<Q6=Dvuq;)V<dTVB&iUrn!8v@V5Z`|Dkb`2?ydi=PHwL7{oSan@5+$vmZ7ix<>)~i`s|ng3q1|Hx<D67cjxS}fOO5Uv?P6fj&yz7ch-;BXI~z{o5vOfc;WU``_DpS9JSFKyKgS^PqG<*cV^%nd+qWtDUao;IV0qjh1Phn<yK=CXAk$LdWgJ)S$F(F(0T3HH)$3Xa<WVW+al@WU_IRraXM)>11*%*OS2cwkI1Q++E$eE<*Q|dL=kz6x7;lQ&Cu3+cE%*CY<pO_?d01*5<UVu{3X7+x4Fg9{S@tT0UXL={Wrl9IDMz9Ap2?%h|SIMjh}YA@Fh{wh}`k*($zySTbxwFbJmCyuVeN(f=sTr&C44yA;{~2HHbPKApB%70opZquB1Ku*1-s91}Ch2;5TGh=tvC83+1k_2%|ZJrbXM*rA4WqoA`!S9=a`L{-JT1+j6IZVmhkg?FNfo_|E1%05@vR-+BSj3F}rNhC+>Q<Rl1F)mn&<bo~YiYvsGHRrPN3UhFzi9`9LwArpZ2)~G}F5&nH@^04G%nB~Ltt5e|^*0POEr2-yr!&@m_mfeK}NFeb|^&9lb1Df2fy<+)7_TN31UrPe);fWLNSX~Lh>?fh{auxDGsSJv$i~yRx4>39ih9EbBT(@c!&CYqc-fC$Jzm`V01$M7e3kj#CF?Rz_Y|w4SgpOeFBx}8LR?!;1iHxcS(gaV^fSU^VXksemwr8>?&bG>+Nb4F#GdLj)Iq}6F47A6Z?YEiFWLj&SfDlZcFiV+|QFlx8vo*Z)NZu1jBEh1VJH_C-hh}G~k>Z~;0-(d=tSFPQrj%Ih8h-A&ny_y>ZJqhNc<e3kN{Z9dpY=hgD8z__&}PJ|sNZ%CE`UM@?&6^&Uf`Yk;G;6;pmj053D#!xQkN@&8lefJ^=3bFKU3gw#Sgo9clu5%<s|vayw`H9*f=hGmQyclhH*ov-azUoisM+8fSzZG8&YV>D}=s(C(56_zSLHX?LoF`OJpw;+u0F8e`?DM{$dd^V!FR|L5x&eNWVcS)IIe9V&EUsG?f+XNNn{IWER;*TIPYx9_Is1cd%e?+#b)Ay9f}D|4gl*;R!HE&E$0GZvE%*45hX})_-=t|287g<N!}M;NQMUj+u=^6LdvX7>vEGq3RrKW#-+4ZN6Gg=zA-shK7a;K*c|OSvlbGe_F+_x<#aS7IrqO4S6=XLngQt%Wu>-(-N9o^7fsf)9824`v$EB9~rNM7nhdTlNWP|{Ba`xwqsny%Ga;5)u$ikM_RZeBbFQo1|$q8ZP6|jh`(N``@3=vJ=Q`@`ev;K7ThAWYue0hNlUK5Af?;3KA35fnFYR`0Yh7ICJw{2zQky~^@=LY<V@uquAPw_6q6dX@6i(~RnS}sFD?A?eAy@gj?&S$xvsa$TpM%Q)Nspnsx&lm@yyW;BBDX4?s8TQKqrzZI*&7!w2_Kh8|@ZD$r#8ACCU(Y`yqf7Bz*2Z>;d?a$scl{jWhh3tJ&HeoPkM<iiq}j9KocD3`;S{hPzOgD7`j`G=Pkn)HMxtY$p#C<3*_@1~2IJlB}~ST*u6paK6Bvmu=F|YFLI2Dv^;Q_@}TC*%n`7MuP&rG$)L0XAZ&J$P$E!3;orwD-IliJcl5@p^EHq(;kb)742FZR#3n%eQW_St^rF#uXFj^*_C7`+Aj@~VpwPHH-rKStv&|Ssn8`yM!d9DwZ0skY}Jd}5sh8pG!X<VY_V7kM0JA)%_>`>Bk{5|j(*mp(vHzKIM)tng9KSw$lC|4FOr~G((M71<UQYm)Puxb1qz!}P<R^`1OpNa{vMn0ytNe%Ti{B^K+*_~gsL65OMkR8q>-&40*uAM$}7*sex2@rJl2pt(Co97aiuZglO{e58mY2hj1xzUsxbpotF0a;@-s>N+nnIL6aEr&VuOy*OFjeLqkGjirna}J4Qs~f2qlbB4Ffn76)<(oipsPMvkjFkPozW+`=?IVvcB&ntCgA<j(tbW9S#q1vlwZv8AkTa+m%nj)m0&_hg}T9y1dLSPn$rjs2XQJKYVHv<&}sEj44&rt?ZM#1IP{hb(Myl<|<B*vjS=|(IqveVl;Z_eZaj)rj-;M9ealQ=R;z>-U*Wz?lYqW1cR$UOssa2BFbI(NY5KG*S__1FY;hi^K{bKv`u`qb_nI<H}iB<N^GTU>efzZpVZ9XXx5Obc8>dseq5lU*7~e@=5geiV9x}*>esSy*v>B<=7JWh#17Z1%ceA{@o&^u7Df%QV8Efu+YRl3dfHeNVbOIRSIALGzagB00S56%OBfvVwJLw|1Kp7(N#UcEN^!c?b5M4eepJMUMk>3Ndw42Oc~y+mO_D2w(nVj#{;9NP8cd%`(D53|FXx18Fz~`Zj<HE%(tx16haS$PJ*Uqn)aF6B!5|*?1H}lswgC*84e8*0)ju`vF3EVP5QR}fIXR1E(spTOW9*C`W`U&nNU$GUg>wvngXEol`9xGuD;tDBr>Jo0vxdM}&tlqWW2842_>Tbe)sPmlEqL^acLYCjQI;po0hr$E=u(YWNWWJ0lZKy-r14E4oxR2x*j@He^>w-Xj+;7!g=K#WNC!3s7IE*AyMPh<A(*?77ZH?;FZQb4exo&!>)>x*fpoQjy!YfEx+r;JdK0vZV?ajn(fjXd<4Jz7)uTPd+NjC=!*&XKv{@-1)4Ik@-C;ukBxU@TB%fb47LLOPrjrh?IPwal+{CH{^FSSQ$R=4cPXJZ=1%x}G8pGLsNRaaDsi_DvdHmcZc^PXrOn5MCY5t(LL%WI46@F1Geq3=bXY5y<(OJ1c$?{)0vQ+dTqT#ByZxT-L3WQ$cCkshd<lY2eoxFy+9Pb&u3s8OdD?M|f;z9C>v4ol_b%IMPvSdzqck+54!)4&Wu+ptiPjBjBga(0e1%`&?Nw`wa?7kw#U~H?C8-*8%9QtY2og!~i40`MJ8nlUNXv`-C2^GlV5%8mTJM9bzt=9^gsy?sUPARS+?RwN5m_homSAZm8a`+8lp=%XQ8J%EKj)6?2Cy4bE)2GTyg8-yA*Y*Bgfa41*ZRBNjqCbh85C5oLEHVQSZg6>>UU(!-(-RH;I0#ORyqENaeQM$lo1wYCJqxGq^6Fz5$tize<WqIh?DDx5_W64f?dzbHuPrTbFx_D!l~>vgrd3%$nIf08`WGV4H9$OZg*!i<O`hO~n~nym!##0vH^D>?jZdJtN<R*`41PE)yl0){^>gUMq6@WJWVu2s8Mn}3T^xmqP^&5G;^;c<?(jb6hmZO8oLW)?<a(`vKi4Hm5fVrVsGZHXc>FtRSv!h`WZWLS9RIaUZ*IsugKwCNM?v6hN`cvNU4FHj!Qv#u#{rDJ@YkNEo}iFfu*{Z#-n-Ts?S%u0pb=3bsI7t^kB}Ii=%?bfzYhjDsm2o@GNnz=vB)2~=)I;=AN)~&bqE+h@szqgcZ$8eGH9;yWb9L;%UbAC>%yV}V)Mvq#>~R0e5-K%@^m%4{A4^t1D_c59!BKM)G9b&O{l=60^r5Rl=f5z)y8#-V**>KxG!l{%qNkF^%N4%u!+OOtlmOCb2YcSoKZkz)*B{CH2(9#JW%`<)41^dw>m452_309^O1mX3>9`CV@yMXf}>EPfsia=)jegF^=iO4S47xj07nNV-z=;(TCF^b^;X5MfgTQj>#qTX!cdrwn2ls>*U(S5m3)M{PrKC(C*ylkdUVmaC??j>v@p!W#?!X8kV*#-z$keQQ?(_GR!`uuN1SaM<5c^faja7qPmU)<JObW5`mt=@I8*&MCr2g0rJitfDUML^*BObu`1{s9A+U74`_Lw<eS%>_IAGJM+oCFh0=Ik?iuqs}sh95@8V%Jk)j6$R=RGfa1~W9&=16|9)QKs<_qkINGTgV1N*}1qLvtcH4QZ9Rah9Vpv10?+5>L^Iz;d8oFv~o)L^DxMgJ`wQHgI5oPHJQQ&m>K;><Xx;f)X|6F?JLf^CI$#P~fauE-CRpC!P5bC+7%$zN#t_2Ra!9MPw_O{<~DF^mDd}DHs@Aog%cZ+hGJ-l^J@a6NeD;VE%6sSXkAwEywEZ&I;wJx1dYLYK^8hI<lE2h+7a1b6Kv6{Le@PsV#E8`8JqxG0Iev3S7`mVgwICEX}so0eOa^JHE#MvJc8^)k|BAwh4WvLn<D^TyUG{40J9fO#sz^X$lBP8rv>u@1oRU`4#Lzn&&nUjHc+?JIm)`nH5{=7g(3gT??}{%n0zN5v^;1TUHamuyJq1a6pVla{MwY|NT7YkVmA?itJuLVy0j#y&gwblz}k(e9{PxKhP!}mtE8OK`H(f55gB#KJxutpHs}ik8;WHc2|#hhn$Jhmv#+Y2;kjgzrbUL)aqx}qL}Z@*6HCA(|WtfhWqHFGD)^dXfg5tYAyH#29e+C!T%>(1fbi)hC_Ig3d|T^dvM`2ks7w0R2aV)Q(s4mdO2crd82(nWFVd~;m$O89U+r|dZ#_aF;^!sFkMzt=T(5ZI%BryF;W&31k_5DQM(%Om~(HCjpA-%jcYdc^XRy}<2DYVl&Krcg}|pa_3~RGtN&?<15^P&(7WI10xsRgd%8Go($m*VbX|{U03!`>>c{?vKL{qAa^5KV5Gvv~?IrLZ4oxq8;)tjO;MKCvi?I@XoR|2M{`2qp^-QiMxMJ|-3v?M;Sv>F`s*}->S^Aq7(NK(odwr%iM`qR<K2sJ6i407nenk{7%)Q;NIVpDDUHJt7$(XQ5Ar<>7-LUC60*q9k8lV(^%-za%LX??m(j1T<WgKNOzFTv#JlHzvrMsYD`orEj;jfM;&)KQaV{)+MAiM7`WpVKyyXzdR5+u`qNamo8hv_zmH&}McS1}gInL`_)NM=vAflLxP+*Fl}_Tk*cjd&<Fb63<1woBF;k7#0#cH+!M-eO1q0)q7bsA}E)r~urK?iahG;sbGBBaE-2klDwJP6;jNR5>%|lgr;w;CSZJ7>rU<;+oQ~bz+b#R@K2xPr?M=n^MwcSWYu_g#Iv1#(P1{CYsRy=b!g(4(_#%JII9ndXv#kX@j#~P<XK=<T3+@zQFSZdZoOVWq(h^#Al>nJaA=5(oujTTr*^CbK`Wm{-THd)u1G!CAn=EMKKULH*<iz@U9OtKlSJYUUy7fXVMK_{uzzJKl{ikg^f6rO-=?GpLtM0JTM>pg#G(Z1RE>~mjHWwNVJ-rSG}1Ym8|c57kw~Qvh!lb#`;jP%eL4Gpt0g7;8ZnhYT*g9Bqb0HIfO7-wGq1*5Zlo7@IPj$ejA{94rq|bawsOjUG$qw(B*4bhmHvbn_5exff_N)9^g)JR}-cXh`Ef>oN8_0ay~1bH6B`#g`yBubdm+`hms7HjX4B4v;T}EGbVw=U3%G|aDQ%dEh%ya_`}LF!^wxG&_*$&3}Y7FM%R0Fn>Y*o^*8&?0g!7#6brpAgRw5_y_?Wd`AUT=OI%66CZ5=#SMHsRG>bz*lTCC)Uv7lAg^*8$dX@9_C{Mw(EsnUy>^Qf}=vlpyse;Nj#kD>W(<lU1;*V3^Z0E``D43idwzQGSb@q0_yAo0IB#_qzBcJlgwLW&W?*}>d^z)HfuH3}+h<C`9#^Xo%hk&>z%hi@IB@{vfsm>6MJ{P9(YljY9oI0ryeCYWht*->8j*WQ%BZ-ay_)3im7{3p4th^brCKCED&s_KDt{U@O$sV#}rXN>e4XY0ojUb5RM0ddassSLBAU-btb4msSc+P1r6!zW*^}vWd3j7ji5pWYxvIK+!!xvQC@TA;c=>Ac+p<B9?hH@Ulv)Hvb4#S4aX_834DbI)qEYUiF(JoN$ia!yi2{~iQJU!<4VR@7822c%r@lnldP4QRZIBVz0iQN`@U|0jmXDkM+zXXl_jIkz{>Mie<9QLt=HwlG()<eiXVgkNoXP=d^G5ydWJ@DGDC_oe7y)`H~O~vH9P$v^0Lf}YtJr++csQ8yMB%)k3t#+M&S8FO+VfNzGh+Kwp+H!5c#t$J`z{KQ3gZXlb@gNs$pI&@W@U)xINS-PD1>_DXr@n3;LE5q(_sFS$chWuLg0<_w|7{gR@65<bDw_Je8iuLA%c(D0prLA$*Q^&6X%=N=$xB-=WY&JJPPacVFGteH_H;Exu?V1zz#cQWK;FjXwuiSA=smgf<_Q0yE$3RK3@$|mt?LEm=JpF4wBC`+X9dg&KeZg)Ay)JNE>59H8a4_S`rbyp2W$jH&p^q>&MMHBwx@z0mTU*91H2$pC~EZdF%sF}e)1?l>FqtJp3Hc5RF+!yglPi96TTu$Tz-XE`^qb{>7rEY(Dna#U56+Fpq@0k44YuZc|Js}x<6tVm!3o^wZb~WOtf!SCcz3~wv`5JA|jB~mw?Zg2&k%?cYcleE^VjOso6Qnjt==rw2q7$F80ly@&P^~PqGwi6p*EnBC?RAFjCZD%|5`NDp52LuZUUxmadg>CxVJ;c`QbRE8%If>n#-s9VM|b7mTl7^Px{}QNf<i0&ZhA%Qw=3i{)Rjb<=X4Wj`2&9<gVZ6Tb8^FoShv*b1a3T{kNoY3hZsGWj23(oW7;sEibl>6cBAiRBbA(~5&@RM=)(Lu*kF2?6xLc=<@mAb>nu+*)Lv8oxb2;E+`Vn^HOSjw>uT<kM;YM09HXX>j)BRiP^Cj(Iw@CB0l^#QDc@r5iimTJ2$}qSsbQD+M|12eA#(Qj=8v@0QdMkjoT70zmBmiEsmS)-R`OvG#q@)5a_sTgv_X+Kfb<F(JP6k0G_rKy=FTM(*n5yLLudVsZ>^e2zs^S`%0dLG=?l$;|Z%^r57Xz&;S)W<=2h>l_TR%@smVA0VX@$wG&yB#(EuEzHxdfsjKq0o+o0ve(ZacxCFfy5{R61Xx>WMtIJ_!XuL0x1a<M1jbDv1@z5CU1b0zA^mTtLb#P0pYq&Mwtib5(~xaCYQkfy^}OX0jmMzCq-Ia-G>kMiLG0Cc7jk5AcQaEt#3y$$IfK36baMvv)vN(aiJC3iR(s7F$k;56rIb+;YP>#y5+uI^HK9a6b;SW9r!K9_H%sD$WXt6e!vc0tS1w2aM-mNuTPdnq2%l(}RF$U|!_mb}nIQ8{ToqQASoGm8)mLRp@{lde%QiJedly{lGi(^yi868P;_;hOit}V5%9zIW1NY4xQWVD$>_igQkIa@lIZe0o89EjQjQd?YVDzX(Or)syGG#GnWxk#b=>_y;!*pr+;x>LBx|vG^_+(=RV+E~hXbv#mB?hbb{9s=EO`b$$Gj?Dw4<Ims8zP6cZW*+rf13$#(51tT++B^C-uS$37P6+W-zJM_6>q=CM`nGyQeM?8?$TD7bq9o6c2R7dPZe^<&_~}v5B@(JXspe3!f!;E<KIk015SgZv(@Ze1hP?B5Hh^B=*$mHF;hFaODCP3IG|=_7x`J%0B{%48L^mr8^3eJEr7v#*Lp@<cEsBG4HT2EBh_QufD_!RxK@o*d+N%&Okh`34o}^V@**a+L>ZXdd4LeI4F>v|PCd|W*7SJr`;h<G9DME#-S`QNP0)E(fZQL8p6ltUQeyHMwcvUwQ6uY_N*19sOzRt^Zne~lT3`Ky71_WWxbU&;TzF0-RGmfDlS$z^xLUK31ME&)lrcN?Hxc?Jjgq7z6tX7~8tTTcW()Wd<jk9ERi1de6U}V5F80!t6T(kbr1nb2ih;o;y)^xG7zJM1opj?0=1npYs-U}qvcNMGP%S*}c?eCgQvPmx58Gg^Z;(r<r@yf6@QZ#rd~J+}Z$tY!c|eg5cy;25F}N{9fIr(T3xbtVS^EBHm*+xa(mUkdmVoyVl6_*I`*AAQq|+)%KA3P=!!TK!pm8BxE1H}{?nYjiE*H?~&tJ<F7(m({4u6+7ZKv2<y3jE`^=rLj-pDv@@EcZQ7%w4pL}e3i-&rXCT4TRSn<_H9Yt7~QAmi(CGD%L?5)njT_vpH3;FCc>QWUr`krsnP0=h+-q8cy0QmL=cz(Qd#$giDd2&!s%e5RU8G-2F}+3fyM^xG-g^dSHWV5PG6M&MEQDe4Koy^}mKU3G>B{$ICt)S}c54CV1Rq|R8xUVfDDx3t*H(3uctC|?ortyy9FlXNU!>pDcLliMN4o<tR6Q&EoG-y=wVEPT-m;Hq0_S`6PDoM@{2dvo@9)n*uo{Ii2?)sT~N9GQjV!CA<p%F*m%aZJGY9G`(h9^KX<3$k;Rh;J*5qHi9b(q;rA-k}%4KF4Lju=1n*arT{b5p%_j3)C~qQtg7MThmtl(nVw&wPH|@r^gsn`3fFzLAA|xE<ZAW3N{&aM?LO;(&0E6#9A<h=M2c0gA}8T5G_a$U*)c)xPU7ZAFMmc+mZuTRtLMPZ`~G?3ROFuR<}so5Ij83$Y4zEgx(GmdKCZ61k=EaycJB7NpfDWS@jNT_X|+Mp-NsBye0UZhO;7HYCB07`?@ve&|CFJ4|*;eRjjfJ7!qe+CXGcCh!$<pt0CaWc_}oUW);s`8(20ifo@te0?aCI&}c6UgTJ`jiWKaE0E<4koH@?;4xBqSww5v@X?gV2H$lXmCJ#PZ`>Jm!$$1UNiJHTqq(-_a7QLw}e6FqGz72zKO3wl(xV^7cFHl2XUkS{(4sahUBiX<NunXQn?Frcv-?0rGMdG-THPpZt-RIZ?q-y+3Tjy{VU@$%vs{rG@4Z{MxbPKG4F=ZsVX(w1R<>~C*dhywW&WpG1=h*Hz2yXyv0GZK|p7esfi}jZKlm27XpG0ErJPN&eCXRP;XAfL&Mj-`)kU$tDoQP~5QXQ`4L8C7HO~N754>vp+I(-rDjQQ63v<(GwteTe32H;IgvIE<8fh`6AO}U!8Ywbq5om;&U?ow(hk`{Cnh$;7Iu7_S)-iVddZD7j@f0S&l`AS9_XXh}BB__l;^j%)vH3~vPv{rW(Vg>}>+p=U_KB84b$+C7jzCuuEU7Y(HL5gQ?tT1?Wt}329yhq#ntexW#^rE}wmr^OLtQ4)bv}HNxl()z-|75j3QReFIA-1{#aiuFWpf_ZrKl`3RmbUi+(8A~3d@W-4W)vYGtlQqMO?;9Z^4MNHvZi(C+4-Z(37hV?+3c=A#W37~Eb@?NHC!1uqZaG_J|mMwTh{6l7Se(c8G})3T^Ie`FEVBG@$r(Gb@3`+7K$t(&Ud8KnB>_~4{&Hs{_Q~K3kk_xc%WIgpIQSD%{uaxki|ONg!F+x1x_b>O?u59Ao}e$c(el5@wk9qD-iL!xH|2;Ccm)!G~7`P8A5z9q*08XAO4FSR7Q}_(Ocfj3n80Yrh=Ks^u(oYs75fAWMN>4#MkMWImwi?!b41bmS|U_V$s3m)t7l3Ib5tIuB4w&{I4#9pbttz^{nSuQK+b9s<V+YGXlwmnBv!TOgQdSS}Vtdm#O#<D+%Om_$eTu(2CbGc$n0=kul#B5Ti5x&t~sN^lTJJgMCvCnh}!jRpag!x+6+P93cT)Yr^W^iHUYw>45xPl0Wk&EGN#ZEodrzgFf4fZ6lM!YYQ}4ZN+7Xn{ZuouW;u&7R4VZ^W9m^%XxQtpf`ag$%HHQ{X~R=623FLs_BI;rutA<4wk}-Fq1x!A=dSTio>R|AtFW?yn*7V=;D==S)u_wv_QI;NVPRYkD35wEm$3rd&SreeyFIQ)J(q4wzR-qJfLU-sSH>)rvS?!6pC_sD1az5?bL%@X^S|a_ohbFjxtvhXu7D(|05L1qCN*a$>;szv`H?ecoY5HncN&?PdFJE`Rn{thlgwsV}xk&!iY$c!{<x*aoX{>Uy6a^j35T9B3{&{1ZypoCKL|Eht*cbhz{a6G>0$f4=W<-6jSR&v0+jB8HrHMzvwKev=|{B_<SGoy=JsqT<lNs^VaJyN>2xU)+B%P!)kE@kA7S~T4fOL5R?wNNTnVOi))8nyo3ulfKR6*FX543AfKK>S{71C7ImyA5Cn{A1Ueyl;kaj<^LGWHASW}oWlGv8q*aeWyV37rh`^r)Uuu1OhW=ZX#v#K2*(3s*`Q)>plm$WF^x<pQoLM5;m0X-A`E#o7_|*V#p1N)Fb0w!2A+$O-k50;?TK`Ha7-)U;G}5I4_CK?ovs|am2BWmiJ&S0O<!Js}i(x53Yk1#qC+gfqyt=UQXhzy-a<&OW5WE0Z>>&`@{6s)+MxP~b91l6*lGDyo5!+>oEkyQm#e-5YV$_)ob&$-I5D3UTYSeIS?naQFRdq^AI`eXr*-)qbJZU$1a6)j<@KhoTS*@}+qAZ?6-W)};4c`E&jN>oum!QTb2yf<ZHBf_J<RLUa2(R9dF!xbSPu4vL0|*tE2%%G;1LIreNF(Ii7jdPT4Vs=IJTXw{X&oCcaF)2h__!6Pb{EChCxDD<JzoTRv%Ru9E_d?OD>>nSY?;qKgW?X6EhXzXmpgE=Do<buCI&&HTlJs1{ejwq1UIbCfybZGm1U(nEG}C?IE@??U!wc!75vAHSQ&FB56~}rmnhhA`Kkb9q_P?yZ6(r*<BZ-Ej_H7w8O;m%)n%Sk2F2HAdjL9THU9X;Qu5Z|uVarjXbra$vngx``I^lmI|AwzMqCxWMz^YfFpND_>|$-~MTw#B>_j`j>V`C4njaxmJv8HidpmH(|A841$(jmVB_Fy43gpHG9q%_Y+C!gRQxJZN>mM+=3}fVtmW;?g2i&0oT}KSYeUModzlS;TWtsgk+uk!qd}MqoR2Yf+HJ%=()|bgi6k;9`BQS?$&Xp!?u(?kS3<K)CO~;!Mi~$p;iz!3w8{3Mt9hhx}5aLJI&dy<K@HIATzgTO^IxpUECCu$+yD$OU#ek+Q>;0tusKEv7Y}KJvxur%DKZ*(xtMa_$xVv;=gbI<3K(W+R2XcxwfgCk8F|HS?b4tWCYS#5L)U}Ctl|rN^ZYk1F1>SbZ>`Lwsut)vZXeEe@_sgQ0cotLyehI^E#Tw?aY*)Yak`Vz-f6mZ}3(6fGm5i#XT@br&2vyuT3sd^+Va;n1Xa^<OJdOV)9n?U|j&%!A=+FHUu)NiZ#0k#W`Y46`{>Viqv<Ju&>P{B`KwP`M^_-fvf+v*Kz@bjk_*-3P-u{Smz0Bc4Znc^=cvS$3FZKvnjromW?l7!YV?+XD5_)OU<wFz)3MRa08Vpy*iup)LhydAfmB&&dyrmhi4mPZdCkTzWSYP&CiIO7bIwZY5Xl<ET|3!8iwp4#{wGxW7&#fI!IygbnvLI8;=>n+}L{BgW_q~rT4<zW7x^%!XN2iF)c=AKs;rLm4l;dxr$Z2>(g-EQ3Wk^1wG66l~bV=z8OSBsM)Pi%eLl`W!4^lD4$-dVcrdgC3?>2XSPp)tWH}bAzHev$GK;2Sx@7%acm@&6X!KNj`BIo8ew@Z&TaI8$$Vxw`(az%7=2~s=?#*1<x9rpDj10E^90+XmVNY=o6Nwc&axh)z^Ki%L9@<?7jF16>eT2Jm53g~`VV@lixxjIR$i`4k;prGwgrle44qUFz7jig00iz<#82Nu%9*x-zBl6%q*kJYnlSZfdTD@BB5rd%V7&K30rXEKC~WK>@TjjWTxxGIwULa4lcn<^}s$I?u$w19#gN?3B>8hbE7S8kgZ1`6Nzr%togt|tbd!bWy|(KHd-2>fgX4la83eo$j5&~6BuC5yr5Ioz{%Tz+#e>qjGYe;fWM(sc=jIL>mQNTUOERCf20=2|JH%>)f-nTVvgAI@&vK%b_l`+)S%Q^yD{XRX{Wwl#U9O8We`eELjl^>J~)xPAPOsxFuWF1%N@a_<t!=QSWU;wLp0lK3zEF^Yd)md_t469;=ntu|+5t%zz{jMw<)ajZt=1NG>_U!ldy?JdYPi~Xxaa&=J)cE^@OFP~Nbweew6R~NxbtjZ#lDltK#!Ey!v4jYBtoR|=ol)6I?TM^I_%pO516M{JznO>ale^}8MGgnG?Ds<$W=2)TxX`ZrwA_vC$XJ`Ziij?Q?X`GrX1|mL&+Y4d5`wW#dh#HP*{4y98U_W>9%oV4_XTz0Z8wRmWN<&1<eki%_;B8RUqwz48=c3tCd#Ndkn5J+SL0+DF_*U{FR0*gtU62wn5<^%Om#)$xG!rSXOjO1u<t&H<>4fxr0lb~UqjqA?u+a#4lV@U4>Q-Lf=?2i$1|Wy^H*I$0Ib<3zg+CM6jPDJ2rO^tNdI;V)$v)f0Fz7w=^(_jgSFBUc<+P5SGE7&;4Hs3dqs5$p4w1m^_5_xx2$t#YRdk}237xJH2^}%^ISid<G*`kW{NHoUkC9uSJD*8l1Tot?Jz?p<6=XN3a*;HM&T5ded88))PVs5GUhM6ITv?o4XC&EFM)MBIXQy|=cyMWv_u}B&w)tScyGjmFjP>tDJv^O(ZM!^fp;U5U61cOOo7AyBS?2e-K;i6JDwG?Oq*l3?8M4Y2r^K^p!wb<8`~6*JdmPT$F>BYnle)VcY>N%UYb@lbm0F6|&iC|kaJ*mcso81Ba4wp-<$kF=uM!jXg!98Mbh0q+sHdkr3mB$*%>5P0&P)oA=L1$69A~&7cM}~!zf2(tdZHz17qzh9UNyl@#sO)ZFM{BP-^8s(iTz;nJ9dtupT&YBJ2X&;gaTSm$c!XBR2Lh%yxsVpwl&LC)q+ERPuS=T%G|wNEX3op!vG$EQpAU!g|r&-x~=qQI_?x~k6bl_XQ*S27|2!!OY)^QRgowsK6n^YpimI>v41@oIF84|ODg2J6t!<gt75Q<O4^VA@kI(ueH}=VneZgNoR4Boh=nVdVaTo8&#Wb0YCzPGJI{Lpyy9nY;lMp*5Tm7hh#2jur1AM64_(hq0iC)$Yh2mpP*u-4Ny;upCDixlWFWY&^0Ypo(H!ljBRU@q1ti<_H((VrCbwhWvKKSZM9<o4>V9aa<ayPP3yLmEi^t)cGN=mYROu;^JaQqHtSY)f_BiWZkHuEYI6nne@RaA)+PZki&E<3t5d6BxjRQS1-ZPFc*-)Q6a)f9V+?3N>nMj@>#rFkx^R<P8#*0gqE$r^I0+$M=&lYsX!z3Or@_al{Y*xjg0l<wjY*sv*EnQB)zDSw_B0L9R0>c`t=#xZZLOMM^Dit{(wmt^uU)VhBi}^Sq=ng-A!DY`3Ga<X+(sksjTic`U*u1vlrif-Yj$TlRzww?QD|o`>j;MWUd-imEtNsxjcQFg~-6@ggt6l=(CYys33P4Q)OM_1p^agjwk}z6OMp?Pf505+xAE*29XV05c5e{8;a&9>-66&^C)L<rXaqT#B*Yf;cLw0!Jq&vqn3D{f}oxqoayK(~#!d(ODs~hCZf|<^6$~mKPKr_i`Sy;rL?`5eBTT3B>4QfYM4rL`XyT1^hhQ%kQtFRDfEx?$L5nPzjmDu?A&%Xh6JAN;z>ZQ1)VF}wQ!`DNBh8+U<Rsm@jQh~$budcS&uM@p6FF838drK#`6mUbC@@t3mEQMDs@DsmfGtgUYxr4>&*x<!%#{bVObf`<`Q-A-q*HqhxPukftp6{D{K2a`FY}m9!2j#jWyCO*z8j6xhMH;g!R6*yo^E5sf1W2GEV;EFqN&Vr<eU4Fp@_8-9V-q<;+#{}*Y+}tzjfk^*k;We9uBq9=gU2P0!^U!Dhr<1}59j|8ekZ#0J0E1Dl)v|J$?m?=0+#@Vmj}ChLcUp*9x+<v4>x}#5~IQCptV33ooX>2d!4d1ttBul27AbZ(pfzdFqz{CHL^ioNl{~HnHg$aMH>%8J-4}`+tn=OLZugS>iDmiFm-{koVn|=T2#TcTGEUQEKqSmD?8Ai_lTP7M3S)Tz=+19pdZ}3#Mcs^Re^=S@ek|J0S|+kB&F42N*vEvm?d!m)>JTGv@k9tv<=91n=pdo<{M$AwR5*=kPrB|=7|MJ*_CEhCtIWoQ(mFKY!~99(GxJR5jF@IC&+~s>#JRnm;12}2dG%vcRKL%F;AmI2Ntav(LxQ@+G((S#!z|`kPe>@JHF$(GA6}W>=Zs8i4dQ5bP5X7-P`;j3B}^9xG#~WVy$I`2|p8m8IA8OLLU^J?PCI$AsP<Mr+tGr+?9M0p0n;bJIC&vQ~k-QAQjBnJ?BiHb1}Had#8M+!tY`XnCirg_8Um@_4&XzJ8vhw_&5410_<<Eh*RpU)hiERYv8=7x}iSL>moUP;vNjbH=`|x9I?*0mi!eSJ@cgLE6?y*F>H!i{O}kI6IogZor`-$cz0X`rxM_(3Bdy!J=01J_*+8i&99BuLNdze_X{9)(8$XN-dO|An{VnQIE@#dVH$X}BGL+mbe2%@00S>lHAUzX>%qb$4B#=NwUu|KJhe2-gLDh|0k<mCWfMjbS{I~{l|t*p+dNGWgZ7~O6_MKq2gX16{0x&m)$HwjyPag4;#CXa#53D}n~Ne+)Y&wEyOf0uP*Jkq*)ZkpK`Ovi(K`U3v?|-|j9btJY&2h;vo;z9q77M73nQnf(O6|UQMwEfhv+@0&DSbc)Ig~4L`5L1XyAO%N2jOWuj;y_=?Dm7Tt4v;-in!ON2o7F*e8CP@zzy0crm3sTsQu^-ov$JO<GfLkoBP_xnN)3uLNV-d=i1++=07vJ6bVampEmUp2#=#$8mF=Sn+#=;7DMl0@P@izwA+ba6%e%nIicpOfpyjR`PnjJ$6>94s;pQ#W&9Xv5;#ZlKVUfmiw;)!*B1EX!de}g8R`9P@H+}N(6HBZBVn<;w;17S$}aeht7#Y1_F1VTA|!8b*5X*PLZ?OW|7nU2H1axwGB<G<YfEpxAK9*45GZoZ%DZzw$3F1h?#C>4);MQl)~9#Q)L*PkH?-(WTO%Lq4qaySM7g?EW!_{t{sgRm}#6CyeD*N8ItVn_WnTobVAr#I}(I~6oNEakR025f$)zRw3**h_7Y&g+zHezz#s!IIf>?B1-hp_0Lq^eza2w1D6@VltD@NN#Goh_aS)Rm!2K=v?J~zLw`Lr9!NsYg8Y*R;4(YgNF_Sj(<mD&>g~3h6JE1eFY=77jxwizd*AFxrNofPyr!5q|KeW6g&vb(W6wuBN*oiH1g>0AP@ei+j#fVtz@pT8;^^VrL7Hr@wKf=&ft^qJFozKrAm=-imP9ALmLEw2~1SCKRk20}R90kCfm9W?lzV6F=dboUgpWIG3O@u3SVIQd#9kwXREsEt$E(BCR3SO9~nB{GTfR2qF8H8WhmKygbM($bN5K6W|R<)Kn*~(kOgdEISGU#dKF_S)XbcE(&)XBxkdok4w%m|OYVVMzV)S#fLFW3S}zikRq)Ul$cFNb;38hN~}P#W|CO66ml*hQY4A{GS!v^k#4@$f+}36O}A%cYdnoGcZ&CP|K^)d-KdY;V7tr5M7Y`b2kC3*|{ppbTC~@jRrO?)PQEb1S;7Z@3O%<0?x0LZ%vBk7?R|a`96J36LtbSmmDcGY?)I0|eVIEbOjX+(Kxtl_p{_J7I78F1c~86S~<RFoLl7&;FLdgnKCfyGDl2wO1d1a@k7}g`VGe{MskW!OJ*KlP7Mr5@uFF*n?-Hq5*$1vMD)QxmDKN)k{3g#pFtRB6U80zB6_J6s1d@#t%QGHQdzXkJ#AjoY2GUP1iDE<)996y9iy*J|?8uuh$fW6WF@Iw+QJ-aT~L%kN%IF`d58=Fyic$tSU}qFGGh--O0#??59+9I<Z*C))yG9fqqKhhVGxXgEL_%@qee?PR!(hj(y=+u4NR(`k}9v>0%>rWw=Buni8MIc+d&66WS1bOIY0IFp#Q$tT@DwjRG(6Bp+yob<c$0d>|{EGt`eU0y#&8p4dE27cHOk%}Sygo=j<V4Jm&q$%d?si0PhacD&9^Muf9LVJL{U&h(YG%xNQps8=E0tkpWAN$)Qls?2Hq*)K9t`B`d5{mjYm^X3P1cq!lM;oI9Bd#IvCC24GyZFa`v5*TA(nx=A5$ZoH2S1Y!yH}%+5ea17HaI_2ekI?3>G+N$~#TJHs-DX*_2SV|shp<r=pO6?#{wh2!rHNSkLght6f7+QjcSgE-vuPTZVL5H+TpkymbiTSbPpBW~_6!i3ntZ>zl~?BmYgQ#hyOyyRdAiQT$IWAQ0lLUgU`PA321;Fn>*6BS=FSJ#&7ItLk88<6TD(-e8hTe%=&xh#&i`2rO*L|3U&|b9H(Q*x@#7_2spbTP)J7Th1D?Ls(=|#|q4N+RjUoYdH+fQoCnmZh?3ylEo!~WjW0|q<+*4dt2`dTetSxME)A3S{CEPc^HzCeDDtryvnv$Y&x|1^^+yVM`C%xQKHJy-tjELw5W@^s5rn(279oVBO4keu&Vy=A@BucVS6B|qSb{;f0{TDY!tK*~O`PB&d{lS~tE`%YJr$@vnlh6S?N_GfYiZKC-57mym$;2xl$@N*z6gJ{S$>IR-MPHcf9EM0r?6C{RRZ7JE+Tzl1p{==PZ3N%KE;L;lC`R~M>4==YAqiGU-f}x^Q;Mrj$28(--><juWi!nJw;B)&{P+=T|LZ{tfG$%JPFh^CE|G29=)ZZ0MKfZb)%6fOuX;f%BbI#q^)VbHDg&~xm_VlZRz9Rmd#e83VY|s&m}7rexjeoDC=^4k_{5XRswND<kehk@fY*m4(!+zsLSM;P#x37~i^Jfp_;*2I96*<{77lRF*R;RKPm;v8R?5UdxnpsZ#%TT!e!>^{h_yjwj=t-#)8rKpq2LUDRhiUtRW?qjC|?$w+y3(4f4@A(=@A^Y*Pg44V4q&dDf~2PZkePq{>@v<*l;#}rFcwfDc=e;U~Bwouj+?^A^y`8a(LUn@$Vp~A+VIvm?Q+uRUp?_tXyAHn0|L=`r)Z?4w?4`jCe4Z(bOW<A$Bcu${E$#r48%VPDKR}NvN<YVan->&$TQxoO{h~9yx+?Saiz8x1a~q&CV-sIIZ&cjq_r*A$-5ao<hqvF9h);#`-;6C#3Co5zaevr7`xv)F@$>t)I_2KyC=USwc2DxPFLE$#b*vX`fYiUwqyArU1uAa2F3{|IrxKj-M9riWIN_Ke(0(FzxJiSe-fLFRAKiy$bA5+?MqbWbB%AYO2H?_))yIbs4&{mq&^vsOkM$R&1$@^96OZti(sFrh0GmbGZ)pDh3%k)v;Pd5{4+kAmYI>I@ZSz1A*a$Q=#|@Chv;_vM8U?@pO>}pR)BBB0Li!d>)&GhFbZ>S5><{PJQxYyu<E4W5hJ#n^67B)eH46SGGg7yK4hbW`p;J2D@bEm2QyVqCS!ZK_73Yqi9o@KvRa6E3jf}2GOZ2ffsiAUBeE1yc^FNbq8{Qd2lzQt?W09Fjzofs(prP(%&^yZ*Bw6<U2;K=prFEWJKy#ZJ>*n|Aij4qV+7SR>M*;-Yvjt82Bc#<=0^r8u}rDF!}t+>4HDNfo3i07Lk^w2aMO6l=(b^6Hdi65EsjGWw5(zBl@01p&1kbW@uT4?H?9Kxu(RbHr8S*K=9DB%^)Gb*5(pGOGA?GP=6@w<O~81(Q_eCRX<~HrkqQ`7Os>bnY6nkgP8)j_o#bRG?DdKvqsoIr)Il@LgwG$!@jJ*{9im8C$HJ*{LAZKP#W7Vq!>uMHv`q_fCwUQPb6LYFjR9{aH`CBWzs36m9%tT!BZ`WY4&77K%oP!tj+e|^yy8>PR*BP1lVnQ>R<IwMerc%Hy0kIt4?Nq(3jw-o|Uxb-nI&>mWy+8r)RsTZ%p4Q{%YgN8iJu4<7q0Bs%%P3%U!f1T(LObI4;RpEv9)tv4BV@eKc~V)0aCIHCh4ja617FcJR6|wI~r|xh>)%<xsr1kA1%AZUpxu{XO2@8~%IkwQh3Or=d}A3c&ijXA_RK%n9^!3I%9JT}|{%Lyerf$k36(L&GSEm1F7#)kt#(q&!GfkRXx)iTy(h+dnsL0L^IMHC8R4sn0RXp$qcF+%+XGfw&HhOfCh9#rK>b-HTpf<>0lL(5^KdH$qvXk#ml?0$_XLr8%nYNLWl)s6<^|i%xc$jRaXf46n1ae{kd}Et&D?$$c`*nwG?9ZsJW%jG*bvwP8mIMR}Pzu}=X%?8SHu3i8iM_0qElMP}i%My!4{5;aUgl<))#N`x8)?~d&>v=XjY5P{WuXS$wU%y`VC%(6OQ20*>U4AA+BmFx|sP|er98?&|OL<r7V;aPl375{KXren*v7d{ydh#8r36R{l4!?8nuE_1>;`EZ^t)X`yr$EahcP_rot8>q!-VV_8oN>PbA0xGyfZ(G+<sS64~Ri#vm0^TM7bqA)n_tW-IKcu~GtU0I&Sbgz5LRAb(h)f_H-2?{f2F4w_iSg&LAY1%1uwnv+Tos?A5a?oN%yB2v{{!2uBJvZEcDF>8SaeFXZpQfyG*RgLFiT=v#r=C4|M*<25FC`nxb?C*C~lENFE{k|=JI+8Wh+M-c3L)<cR4>{mM$8DC3!;}u!l%t3L{tQaC?523YXGx>sOm)coD_;rPX3#GNPX*e!A8XsS9IF889BBe`zr0Lr19-38;P!Mz2mR^mdynjY<%_DL(3uZ_1uH7xYg7VuPN}g<YN6tK`1ZQxxf!FP#D{V@(x`6!n3c3)Yi~N{>g}N1+0Y!L{auigszpS-(pQ<FCT!N7{?@IE6cf(tecG%(uAv+9jD>#OrcRfibW4oaWs*ceSghsO2ONQyUsW$s`}cO=Qpuc7{4S0B4K=-(w4TH}9IK<85zgL>o1fqH8jrsC?VxXWD8Hk?R_CMLIe1Hd)v|DJeY-p-wS+(C8MfA%(*=S5RL~cL<fOYSZP|D3)13Za9u)3O4qm95<n(`n*0`Oq?*Kn~*|$hbiJkOf5b!#UYC+X2sUO6fVe&r$pNS)6)QdACj2r!OcxW`~j}%-`OrY3ggWNULx^7lHxe075Vl?qcZe36PAtFf1o0TAr06VQGn4feDBvAe-HT}pp5_ypkTZ(K;B(6!hwYTQO&{#<AM2S01eI)-r<rUc&lms<JV@Z<l>7#eP+P0@_WgGwlTsQxY$Jj9tgfV{5{ETHN&jElDp0ERIN<z<iU{I5g{y75Y@8|K>&5gD2gjF*zf?<qGt!Ex<lj86#D2r;*L(P1`}K*;m)Zzu}0pTRTgSzv4P=m<iMNK0o{WcxxWcj-}z**K+nWORa@~8FjI8H4Vi@@Bsva-uS@gLdcRFf#U{K{1}~<=4epU=5=nKat;`I(?HUQlybGyP(o>M52yS@>GB=|x_m_-gkZ;%K(ZA5#SfFZ>n-%egW&RL2PxE+qQ6n(~S*^BG>&emraOtH@<++8gBt92@qSF#xYCV5n&d3o1gRF}xv)dXg?x%X8mAn*{8}^^e<5bCt(=G{S{zR{Vvc2-e?a+Z#HQ?ByLF>vO&(_D;;96w0=b1!ehekR5ZbSN~Ni!+crzohW`50(}Hi|vyU_k4-LWna~j846I<ZEwDt%1#hadYI7&Kgu>w*h7X#u#5Y<0@%3>^!C(091e53JksTa%QfXX6|{04Z{`(VYIXSUKhFVj)-I9SfQz2L2h^)E7kxZ=#27$+4v4MuVkTA!!rfAI3sz65HdQjn`z1jJShI@S12$~5}nKSa;ng^$o*h0)2A9Fy%#%3Z6;Oxjx2@KhMsL#NyPm_s9@3Au;*U5kwCzuE~ZGx6Brb}DsLg)&F0+%G~Ulr{wf1=dlHYv>Gku!n=RoYz1P_8=gJp@+|Y4HBNH?-w*MTB5(fL!{>gZU!2*2?wChm-Bb^@&5)xO9)oVzoXQr|@sKJT|)A-0pC^y52P*gqsd(9Mfs4h&nKCuJ-dsBIWzV>O;8Lv<KfCPtr685JJXSmYYCFdUrZ7jh>n&Hl}>adToXMDbf%L4}H&8^svqjQt9ey^&B9P9bf*J0aPWJhKPa|GJsT!L`gYqslQ6A`9p=?!nEcV$%^HfMIiZ<3;rW<V|?PM<)gTy0OMV5lZSclbnQKZ9-Sgl2I5H=S<bDlvcjmfo{_(}d7GbKDJ*>APXtupj3-ly@^8X6?eGn@lV+@2(RYFja=w?iShzbBK%@p}s;5gLth+v9@4%Mm52bURRH{j10|~5{fsmk7`910<=Pp%T-4B9(5Vm7J{ZXmPzAp=>MKj(oXCwkwpQ#+zXIda}s?JK0UUM-hUUf1O1ShtD@AX`1D7)$B%tCRyMoQJaVMGTIW_(Xr!q`6f7Ip&z)UylXxmTOtr(zOW~zsN=;{LqM^leuN{%1A<jV)Sb|xw23~lz<zgD+6E{}5Zib^q0Ns@b3%4r_h_GNr(Pmdtus`e8G6qFom#~Xa#ppufSz+B9mzVgK3Hfd@)Cs5<7a%Q<xLhb1eJ*QmX&y-QVI$WK5E8AJbIx)|Tk3NEX`4V83;RsM!x)ML9gfULkc~Z)cL70j5a>!~=1G3RNLXQ1qH~$>#?Fi$7L_4Ln?OsSenrX^62<K+B)r$2F6f3rC7z{4pKD5?ZhdyvIY<4cQk39(2^$4@l?QB}Cm#WjGTYMj&(UwP-va}Cy2{2+);4hJA_@$suxTlP<v~_o%ihB0SqI$SESEFz`D=2q?ho%1`>EYLo{iW&RI2*hM7mkei<JamxwzCmF0!bGLV9(9R#W&RtrXP+PJeD~>&yJa_ubXUXR)wFjsRk)HcBjN&?sol+0qz~DD9@f)WAH&(kY*c8W6h|YhiAMRi^4og`2fNSEMYbC0}K%q(5Qg?S03H+QY^e%^N!5%)KSV*ILTCxy={$kBHs?Sz^tP(K9(SU5NwUT)V85s9o%k4hoD~h<XAp6J%N^=z$P{wIPA$n^vKKRD1QnLz^VdeS+TtL8A#MI|N=|9Jb}M2{8?KME7#+pW#wbiziBorouFTx{|-6A+bh^9cY-7zy5kLHF#S3@@a!aHuV<V!=Fi*FR)A<f^bdl)=DtaF{|PfK3z1w3Wp6Mn#zB$^lcWtcBx^?p~Wf&0{+AZjx2x>&GBI=QXz0?iU-BUhY%V<8BVH(vULi-4LyEO2*@zF(~&YN{q(ZE!sg-#r=Ei;09n2tv|<k8zl#X#B&eSZUlDPba&G6v=u!`~7wWDZVY6!JTZ#2Kmk%h<7}cv2q@hoBZi74hwYvdd2q<Pt<4|;!q|pxGDbb#VWLd%Dx{UYt>OKFLhEa4R%uKsNoI<2vC?9$^3RVKmcua3lWcqnfPw<0c>@(Xif}vwxO&xUlC7{i4Rb1w_B|<^im)euSEgGkp6gqkXt=pGqpvD<;I3-3FopgaU+z@2<U6ED46iiCyXc+w}!$o*N$25(Q)5f|xYEjL5Y%dq#c($jAa(DA2nOF}Yh4aAFTQ)gja}P9xmq?%~(3gd_*-B}1t5;JVm_M0hWiSB|vs)Ghm^V;(Asvle8v`K%bjkWIX$OKtNAT^*Ap>Kb<|F^Sr4B=E0UV`4GnkZ|voMde1+lr>6J0)cnd@zu2m;)Disj&ky%b$aG>Kb%vRU;|K`aE3)8fWv20|KAKM$qM{>wq1(N(B-Yaos<C>$y+yW|#vwk+xM%p$?8H5RGrZTO}wgc5|LQTLMsu;G57(5M52WJ`Re9X$ZKo4{8Z$Py;@TZ~Vu2qgK?Ipw4__sd(SiH%^1j}j`#+Q42!J)ezCErO7S)mm-32>FNbJi1hK#>+VHI4w0~BB!#w`j0k9ij8TL2hx3yE3jO1cXtw^+OCU6GKkfG-SNh%elncgZ=mH>&#saez9WbSrc4uD+}h%C6BmbzT_IskubQ-5R(<1`_$v1cN`4=n7>g8Z33nuYjAeIp)VR=Kxq*hZ-h{!pYZg+M#S8$oz$G_M_aHrz)SF{^?OmP5qR<A`z>A;^oMkO3KVA(BbW`L+xX?UR5O9PNQVRxIm;G!@DXPwm92lz0j^iaq{2PaP+BfRcOr2I2uJoR@p$OpN?26OA!9j@HQx^FwG-nfUN>(kAgaw!&E>bOr3O0nluAgZ|09ebv_dM0MtZm&Vz}MOxR^wZOHmjYR9nLXC#-N;;{**Ej^FVr^<G`(t1p)^L(w58ddzGNtl1r93K}dPF(_Pf@4&}p3TP3_`qo>G_ca=W9vz(6!o8sGV0)fez%86eU@<xC(C@s_}FribKuLl&8T)<#f;ca7O76bau1(U?r8TC~^g-S3O46rE*Y-h=no&y|$yrLar#w%Mx7sgEu*(`-t_CF!`Bm=NKV4TJ5=`?@_+C1xvkeLfVkHvB|G4U@>PZOY?hpFjo^#<xMazqwOVM6w~bj!1XG~<JOk6CqHXe6eOKwa0hA8R<3%7yC+)>&+Mqy$2s4ojQPzP)5*eC9=iFI?<RTb_i2hjiqsI5}i#vxpQgQl+Lb`pa~L0LJ|xX^;|T`<4hA9FWF&FoOnG4Jmg}1UWi^HNvEy1<5vY)$9pvhry?OQq=}wmkr~^8^33LR)SSN;NUh<5Uf`S7?ft1IaT4_6e<3SL73*?zAx7U!kG7@E1%w+P(sUQio=VNHIE9x_3`&s&UYBtoy!Jg${Ol*r#d&s>#cNZ39oC&l~KV-IpD7`6qxo-P~<dRmsoF7%2Hzr&KaNh68lZQ#CB*ba(8duX(FHU@W#nQ?906NtE3IkWAuvQj)!kjTT%5*CUt4(=%UQ%Qz-KNCFX#ot+RN-`7G%ex|NOA$I2}b&QBH~h#VytJ5$i~8&>N;yK(}imJ4eT5)Lh6<=M>!%{MCXdpG*aW~f@CqCxx7R07?c8{Mi`La(MQ7)WO+VM|g1di<CJ@MErqTTy9&rTXV@=<S;0Sy#Za%r#_zq4N}uWN=MT`XsOWp=z#mP<zb_wY78e2U3R6f@0r#-7CZ8j}rE!=F4<t^hd{wf}4}|snu>P>YLpnucAq)tA0Dc3t;PBnP~_WaOI*2;)|a-+L>N*HtNFN(C<^mYv@Z=UG3$SnQObO4m{eqo<3F45Nk1PL&`Q6zJL~l?4#&myNYm`<Y1rMJ?iKa#oC>Ls35oS0>V@PWtJpwlr@92spIIMAs2~HUMlQ4i(T1Y*5G92-~lLjg?xs&zn;<us<aHDT!SZ>(QpjnW43O~WT+>MK+^9gmK)tE%y0J@e^P81badqLj5H3yet$J3l5a@@l|t|>-?=6-VH875ipv9VJH_g`%L(~G43|$E1_PEU2~1<!bRo1U_IlT=3vu1X%cQ3qX-QeDyUiOZ`y+O=YCnBul`a)c(+N-xGluku$i7IQ^hOJn0-R;YQ!D&KGaPWmn3$MLdNa^@I+NPcAu4DPDi8nWQXen{&t=MHd2%v6OjM!;v66hC1BH<CJBG}o*2i?)vE9)PMfsU6=uq7{oKJ@@0gA0EtJni23U(LKm;i!LRz|i>RnM*>ALFv>_v$0u+@#2$#scoCbBdn-cRoI#M^TL(+btkBRM-|s{Qda;ZM1&ko~+*AFlI^LU#w<oIc0c>CU%(QNrGB@;4}XlH+sZKS+#X;Su5wH3#4`HR6ocq8VdKz5#XpDN2juo6=NCxL?uN)Kn{dgqwK7%1(FzXz|rz7s`Y`T0CWaOX03>L+9B>PH-{@vlW5H}3z{5?AI|Ab;0lX2nW0rPWOHx^C7<il^c<&?T!m1|Fb>5&AB;^<bw;u(W0fUt+4K(-zEb<wG*Kf@t)MLs_~U%_=6sW-^GL~hSybyV;p=Apqed*fwT^*+jb=yJV(%3^Fkpxpd(z;9i)1)*R*f$TaK5c5fFN3B7&;^xcbH7#P2pzs{lF=)xc$c32<jAZ`6*jM;54GOPfqyk68$Yw=_lowf$~aSZ80Gt(VWI?o)%l}2pix4J9^{dB}_kED>B?it)yQe-q3=zj^4;pb=x|~Z=??&1>K}ZwBDmV98pm0wf&PToi|)64>W9^D+qH#JRd3nql06@(mo~TlOxt3Y@Bz-W}QjlFTdH_GAr7R8yCO8NaI2I4ovGMcIke9tdA=ha1y8;?iyhI$tDu#5Ql1BjQ!sNat_}0BpTYql0xDV7PCV%3_9)t4mKecaQG_ZHU)2fh>Ijx<iK`}8e%N5)3;hh4iPC9W;=!UHZ!iY+Rlpgrnw%txnfOA=FKz@vKpQWAIIYHmTVnR#zuJ6I8TLX=<3Ph<qcbQ@dv)<(I#+OyX%vyl|<=AS;>(>6le9smIG|%?Ke;#slW^o)kO*DvEPC^uWf2hd9nWsyW_$|yS%I3mUsOXJ(p>#nd#D7sKkUqI@^uFbKuLs%h6(fOKLV|4-jUhlE3%Bwi~GZ9R8=+3g)b?m5nwefN4e2m_&=OEhXh7K<HdPY?s~c$ki?fVjJkg%TYUpuL^Sz)Q=l5W`}i#D4B|qzQrogOe30^GyIR8Z5kiD)Bj)}vzyvTh}st7Mq6S*O8KzDMk~kGcUcG%wWL?>TjKD)R<~?Wg@T7}1uqPfI6b6WHGv(L8slKI*qxhg-}Bxc_}sJX<;}0JE4OQ}D00xu9C{W}yaOAq7eG~P5(fdM7c&bwjl8LHCk3teQ7n_hpWSc5pGmd6GXu~;KhT{l_Cn4|(rg*$L?w8v-XzUE?}U2u&6(uYH1pVZ_3+nAVv8cP3SH=VJZmc=?Kjkm0nzAAlQwK-184-v{V!*UqE*n)a4aD63jhsy#D7^YqW-Krcs;*Z{SPpBJ9W>v?86gYSL;O{vN-0U(0VsI5!%cs8_qDo_+{W#OW5oJzD;1fY6P8Gid`VXrL7~`Q_!cq{cC~1yI_pBrB$TN^2lPZ8CZLNOY~6MVbQPKwA`VXH}e<V2Blsz&Hh9w-uCv{=u42sL})7NyLs|hQjb6wK5u}D`JhOMp+f|XhGh1MoO^*uC7n*E=pr)NQ9cMbHdnY@x6X0Mt4qZ?GCN{>hw&nhUK<}+LV_V{*LVJy2r3NpM15_vTnE4A*z9-F;F#$9br@M=RZbxu3Zg}Zk!cn^?(RTYqzh>PHK9Qkokw8_%q{Qx;1mLjB{^XjNGqqbG~#!ZZ6n+q>|D<Pio&Mc4yzz#77E{h6x?%`<$^AZH^}`{X0(xZSRu^$BZ25<qU3bU7Yku47P`GS>V@%u$a$Zg7LJ`|{wG}Qs&E99$ijbpV^~~Hrd?{JGFx-Jq)>UHvKXORN_$-rD$8Kgj_@D6XD1GU!Du$^G{!@}u{2;*9HTdNB)C+fm477%lF)CfrN)krH?oWGi^9D%u`**FZXA7+#Cz$Y9phLalb&3F*_v1d_%2M+OOJ<Zv>?3koaDT~xI=2=G;P%{LZ}FUtl8r9VaP`KiOZ5+jDBX3x2asDqs@4O2$9I7NJ&c!u?=G{Mt>^MrKD)cY(ZF(p2<Lh8nSrORa=lv&2P3OJv#3cY5YuGH~`Y`luGx<zug5QD|+1=HrV6SQQ*HkLS3!YNP1xB3Pq&3jyLN(;xGg0Tok)-n|H@0nZZG>s5+}LHu1kHxnzwSpGIlull+KX8fiuUP~yN;d@`&M0!OEEqRj@=M|JX~<_^BNy;=RHtIts=KP)ePr(eiBS$@-|OB%H{lxkX%t?eg2gg7M<2Cyu;lXdq0+<s||Ez_g|QC5xEUlklH({WjNT+g0V54NJ}=!;i8Eng}03Qw<F21I(A@I)~B<1r3rB~3Jz{#^6PW)1|rGjr4*OA)DgX?H}Fjok#aU)iz}*06k8BwTb5V6|VM&3<rZgF20`A{#-W7*chB>0tx@xQM^nBS7WI;>v-TvQeNCH40z3#ifi-hqahDR(JgR#QKePoWuIEm@47K`(t*72Mozi5+=t|MW7plJU5`Deq_3smAES2<o`WJTxu77HKi}M^J|recOdoiE;G*V=rxXUCL2c!NmXeXUrF@~D{9S}Ml`eRfy+99Zcxp`G-wzT3YuO!&Y~t{4Qf81g@Ij3MrE41q)_S2n@Si-u1n;=3Ye(N6r9#O^|-jCXKbRuM?Kdey=uyQ(uIVh5%C##bucWSJOb)l7lJVXLIQ61SocnPG8~A5)0c}&{C;1?HKS=``d|yJBY_n^%<h24Gnqbm&N<d1|5bMCoL`|siP_aF#a)xM@xV1;@vbCLfhuxf=elEvb_ljEd4jSFuS6e5tc0_)EDPW#uXguDSop#w!B3b#?1*;Ms^LPCk=qFPcLps5&lYo^#`FwVg|rHDTa68KH977_#)$IS3%88szX|lkI=_6wT0+LcKMq6DwC@-j{`$Myh)`Qfljba;;4ZWCBv)N^<9E)I$$cJyl+?BA%;XGFUpXkDH2_=z0E3PRrVyf0Arej{{CPr@ASJEZHG~nAsE?(8&))C37JNrS;H08fUK=+x)w!<rxB4ML)RP4Y`Z?ChRV1&iQ(9{7^caK=qwZ~oNH1w8MzgcrYsqq4DPE)Ww%A8*lq%a4W4mD&)&POIG~BdZID9MczG%so?Gw$%5Mf52N&&sV$q|7IX=ZkeeTBg%^a_G6-p~&_`48Hf_*_*(r<B6W_!Q{VMVjLvF)8NtpvdFV>5h<u>dHnbnbAmq9tLgsA;5D{gOP%~I&JK#?xF<#l4iB7DwJ7Eh+zRgsM_B%Ym~lrO@cY)H)!8e0Q0!c8<s@){niTw8~^4fSjjHbjt2D8#Y-i|oVP08n4w@8UM`FHL_}30xhd_{Vh*&-ir!Mc?K(b{G1G<^TWs|Ctvb8biB|H(rxcAf)k*otTQ{csa&<6(B4MbIYUk)0>Yk_SCTvovq5zlqTkziw#q`|{W3gTSRrxsycBP{uXu^@@DSv5E{2p+yhxjlP<Uk#ObnmlRU=<*UOjzoIT2Ez$rZ>kk1}bw{0~iOh)1A{6Z9>Dx3xfuUvnOpWwM!hH$)G=(kgCr~Os!|C5_=5j$cGCa)(d4d*8YB&kUK#qVonCNG+{j{s)dU*9*l@D7vb+2O9K3$t$$9%4P}t7H#&IT^~4DWQu(%yx!+FvaB<W~_Lb<cScbr<$;iLp$O>gjNnHmeK=k_}&fCODa0MxExE2%$ya3i`NZ41(Oc1;k68t4mwTC2HPz4f5`ThtE_B}u1UvXx9X906_d!is@8x0Eb`;z5T-RBtw76L3rTumeWRdalXq_Ak#vv{qXPj3oFm-u^Xf;DJEy~!Z$Gq_=|V$nw6Uc;27lV4kqy1#`()KO<Ykz*Q8P)P1kaOl6vbk8ys0X<aYsZ+`@uFUzw2dK?K&~_apv<AQ+pVUWrfpq(m8VzfMLd^!wBrC)f#mculM7he}zj9;*%sMn<v#N%G;(uc?CXVM#u{`TPiA&h;li8DYb^;L5YSskZ=^pogNA`a+s0mE#L%OiUoJfQq3krVh3P0q{?)7b$=?2v26cs1WTJW|%W|{ZZkqm4SVK)X{CaIG65VTOI6kJhRn;oH0-*+GVibPydc^@}UHoE6<-2iS2J#i%om9TaiV}TU~*W2p$as?iQb4K1($lKKw%^x%|Scx*-#=GL)ucK==`Lh@`q$F@p?&^X>Dvil_tMfBLQ<4kH%#phCtg#^_D9<VCNf-n@<X-*wZ?XCE9y!0cw>so17jM(+zS-SqjA=v9O2ZUK02dEbuzzvgOPpE?+k3%XhFg*-cUj(G!>veU_nmCce>6bwxFBvM80@AO1PeFZNg{AxAG2nn(GRl#zAam>&qu8yxnOr&h*d#NSERJ{vgqbX>aHD%30E^JUE%F})V+1k<ti0rCsLDeVUvQ0NY2h0Z3;`Y{OJ!J=K%G{D(3#IWUCi6ip1?GB5w^b$dT;%HQy9)_j<3f^dXiN^j&%O9k0t0l;l9iloQiX(5U<z=6Ls&0TSGH7BN8d(i4kh8biWgJEVS{*o$$JD8yr!)*Yu_a;M5RdOe8$N-Gk}V)$u_lzH&*RsNSt?e4Iu6Uc&ufKFNj>hf9$0-t2nKL>V(0Fhf-e?6F;R~koX<49CUj!ZW~cp*80Ci}z+8OF2Cq-0HYJp+@wv90?lwsN@udTO4^14{g}LJyr2IHmI1`$nfX>8dixnj^u(kS70;EY~Xf9Kr8c{uq%ziq?|QY56PxZ-5s>BZ!z=D1o4{t%O6=c5X#@2W=0wD*uF9{SpBNx>=b>)Xvfz{5=%QtRrLEziHjw_p~VI<wh63xM{%=ivF~PSkuyPX|uOsDp?8*dsS~cj{h4<^Y9&pU_y_7^c+cU7lvZWhjsOAgiCGlR_$pWxTk#Gh{UHrq&8F@$+9W$sHuj;S^CG|X1b;3p(X6pr$s<h`Oi;962eUnwv;1O)vibm^SYJm$psvB^*AkLJvoIL`bpkzK&O+fs7W#2#+J3K0mh<Ak=n<{2T+0fO!1nO7zTL42ZBAJUW76r>Mj8w-iNjRHuM>~WAgWa2@|RCZ}Z~%H9+kQ0I#nvaCU02nNRkNy)e8y5zQY=mQKw;SB~EG#n70Oy)(rvfc0H~1%gDB)Y{bfeDvBX#zP9hr$QOJH5OL=RHjHWC=WCNTJrPeLqONNx52I-=ckqd=$;4uEz?N;vnrv7%uo406zn5k?p^J|Y})sfnawo0Ms5WN?hDJRKOdnW#+eL1;vFFh@X@6M#{f^|gM7dLk}eaF^W#lt_a_N?ie6<JRkz*P`+s{yutpWWlECP=zYSVgJ=;%!yF*qJ>junX?Xm}8b?$=&et6)dV~ywduEV1{B}@ix7pq*q;@)5yL<g?#H1XTKq^Jq9j6mH}>LelN_asUI=bq-wWA0bta(?cB6+|pI`0g1VtSZgje_J#N<gv}dmFVnX#lKltID_T)Tk#aA(^F4F3||{GO6~lS2Z|BGoFvYbVe1qHi7kh;%E^tb-xcUv0nPMo=v<K$TbRZ!imn3yAc2WHV(SMnDYQ?_y$Y~ll3vS@xMKd2L<-W->*GY>N!RvG{P?cNl!G@}sV8SQs!I`#Ofs>?aP#9?3EP4S7Aav<SioQKpJp=%<jbWhz=e1yrP$G{VbLRQ8x;K=J1g(d$v%xrBOUP?{DyP2R#bywXNb@4BhYiQ73T)p7h?^!gT-pe3bQC*)(w0qhI5|P{hI^Jc=SpFS~eLI%@tTdhf%A`P#F+M1OcQQ%az8fU#ePi-bDxoL(}blG^Rz|V$UhC#UqLOEGDBV{+0fn3x$ULXRqb#*}h!TuI-}bC`+2l(w9ht(42fU@z4?u#2rd%7hv*i|6cdxv%Ga+jG6u;`HFXJcj-=%wOb^?W)cfEY&B3>HF8qcHbZrVN;q!4uMrmQS_(ws$wrc+pf@}Vp($W%OimzbUF5##W<PWe;^00WO<l{mnqf7z|AP%XM*!M;f70MiM-&@OzxL%e;OpXGCacU?UkzO!Z<TTEoW02-<_D?!Fiw?yRiy^nK=0WG1l|AsY!_n6`I+Iv1mi4=Fi!8*zVLjkbDizR#z~j<D2)x<=*wKrrk7aXi`;v>GODBdWAAXd|1dETnmaYg0g!QkY(A%v)KbJ_3rpH1$t*UoP#pCVN0+pz!SB>$?NDmkWDV?6Y!6&(Jnz1m(0(@$sMo24?%m7Rj4$E^<u3ey{6%iw4Cf{Ne!}WMCSe6sR79#l)2mFe&6J?3z^AjDn%j*7x%~r9ba@LZZZ;br!%<j0@b)mA^BESEL?Vt&B)Dth&1?D*N*sN@kEq652@(uXt^RY8sM>yMkk=`8w451F6I}Xl|CTMXuf-_%{bo7^3&@H_7~-2{fOn@TT@G--Q{0=}s;SdGTl)<<epia0_+FZb(P$80G_;WwpI0xITc}Jv1iHYCi>kSx1wul3hzHl{tOC$GsY%Y01|!dl*C>H^H=gz*-g#bMAG3crVwgG?Y9i*ra=8*bqrD&le=Je+cnvp7>?2{tF^n2*D@%0rMkO&R0#s{z(xrF&@K`m4P=iQ~mNQ2M7U8Le`-cG;Y*#nJWYKeV4X(`fCB$@TUgFA>Z5BNl54h<E2`a{7ainY6Mwqqdlzs&K1C8Zzq4(l5svz}gkaCF4iHR3lgr`}eacA2U3RR`lwEhs#J|}JaObcGi)qv}q+58ke4%d#FdA2YN6a*<^C4#qt#L#^7F>4Pm=U@|Jvs>$xEJB<n2TP_#>@<YooJt<P(ZOvI?pNan%}cgzcm-qn0I;MW?G0o>`{viTqP~KL@G&72Ac+c8vM83(kV{=QK^9Y1WVY*ok6K7nsNr`Lj}zOst}eC)ldIzMmAO?74KfMU#OCY9l0HVY!0Jp##uTtF8pb8Jg#PTt;zHS9YX2sDFSxd<LRY=^Mf$!aZZZyY2*Y{Wiizo1S)zgRUgs9Lw#xhQyuSosgq{Y34Q6E-Q{H@fYJ%%5>#A8pjPQQZ3`L(*X|`uM*mL1tJpI=OG-aNWYT(PPc>-#88Q}6_41HoSuw?a}7me3ppPIWXV(`I4a{P{dFE7tV?q51`WohMvQnRCMq&6G`7mPv-aT<{<l4hL_7*yV(dWwkNMiU}$5I~lzr{VQ>Akn>f!yetGhm#NX$uAP6PhwL5IFRSZ6R9y@S6Wjuj67>LW@=pnzLYNU;{cn(TMMsV^1GSwbcC#c1hq<fqzwZcyKh_P&wNi|wIG@samSA6ICF@ekvz9>9KZA1fHRD1#%wD3mpVs+d+GA(g1E5~S^1uw>W|Ei!QxFdyi|I9wuyN1ww*;ld0`Q_3@;L{%pCPHruD(_tBkbP=s@Ih0E0Hf!C3W}fAV(RL{IK6xaI;F(O7si{TOo4Z-Kc!#rSok;&zDuCFFJspA#q~sdZMJx2G6_<3hWKH8b!4_o*hmfbThs4dN1XjFyv#cWx`%vBS<=NzSmC<@%CX26Tc?2OA~FMV@(~KYpwil?rzHq-)}@iLC&8YI2eS*|Sgz;LXk&%)f>*wj?8eY{O>V=fB^6MjhQUS=b8}bX>SkKWm%C*;AtoQA**p<_E&wnaET;Jzx%i06o0Jz`~|>Jc$#uYkoY(NgQvH&G1;C)QrY8;foEKL76EF9jE7uEMa=TM8)$i;B;$+VUT(?EpeT7=k4A!47A_E@$!KIP}@<Y6P|(i)48r#Y<Hzu#QNQfhSur{h6SH6++RgKEE(P%{>r&&`#dlYH18g?&+7XRm7M+8!<$YUG^e3sCX;w7vF77VOZ|hGLG4Or=n!-4Q`vza_Z!J7c7uu&TQW84SHPxQ^P{UWHFRZ@AYqKF>Jdwl;9tBr9VlKy1g`Ev4kH>-i5)WzLI3eIqy*RvwIQDuGRgq0EmW}{eB7ErX*sh5aD4RaT}v+n4VQ#d3`;&C>7WoFu<0UbK99)QMv$^w?)S|$B1`5I63E{*f&#;&#^Ovbt-c<xSF%vV@y+X8KOu}Qm_ZD%X3OjOv*ce$<SaU1912<r=1blY2GYK5Qwz|yn=!Wtn8d++JvcIu!BNxcz?Pz?;xQX0UG~+iC1ycvCtYe-z)qOl<c0g=uKl#+Xe9RX2F(ySkj?&o_S6(yuEAqNsC0nI`T+kaag!4{AXn;Oo#FIXDDrQYxZ;N)zGIAAmpZ*%`MR^<--MbyRu>J<KCUvO8}<*fvStdyK+FE}Ne3N}K_gZg`}slPF!&}7=nyjms|-#SILgQf18EAWB5DT4Ii$h~h?r*&VO#^V?nqWLYD@gIfA|tOHQ)~41960B<|=#{fi#9lRsgjXh8B}{)6^Lu1Tir_6)o5&AAyS`HQB)vO04b8Bs}6CBt>iRojCa~F|17i>c77UeU+s%x(e@Kx=XVs-#sdjvuj>7=VhbIR^9)i$#WlkMjpF-S|PpNRYVNY&9tKbv16EsYVcZ*0<`mSY3P~x3~Ze;m4-IjTBqhF{G!0KB}*wfOG8|%2LvS5^QE&&5x7};is#zr@^_5ZjjV-mxTF4V<2zJ%x6AzmQG_7?6sTkwchu$>xO~^dB&eQg1^(8lTaJ78@lbh2=_;wQZhVQY{<aU*tm1T{6B8RNZgSr~FZQs#>@8k0DkP|W2e8b`Ag!d*|9aQp2d1q8%rA56rV9WLUS-aTxv5LlqDCYEw%S%5B7apwW%E>ht?MkEba3sHnk$zZ2`fGkztcB4M<kvqz;79)li#bQtq8Usr&qOLjxgL<uvkYrjv|l!_gIOP|Hxn^A+(Txg$U!105c3^{qyj9UOr)8-&q^|W>NYwjq6(C2!>|lF&@<nHV~gQ{h&+C7Y~ziz~%g-odFn}RrO+Yx-9m<2AlDrW>)zNuSK?J8y3vt^6hu2W?ECYYwU*u<x&avQG@Ed9phh1f{H1!8uS*DfQ9-Tr9k_@3=CRCei}4e#x2%i2iopWCy+xm)-ETeN%F{_i}($EGWxt{93=p>V{=(qI;6q)^Zj~MZwg(C3;TN+J|2Pvaz#uTF1|q5EN|aZJnH1WSTg1}AAIwK*aZs72k<HDQB;JIUy)xFHkxKQr<_j`6+Ts|_b}hAy^Yvoylw_ri3bGGM|b;+Gi+@M#u+0tHj^I5lv25;z|xaeV8+R}{Rvl&XS^^~mqO-$xTz=(h*KyjVNv#Cuk2e*%zCf|RAE;2M-@CE_vk(bZEwo71`0&I=w9fUovf{ABS}cs>|;`HDo;ouv7@K2GVX{6I+D)4+LKi_(`jUo#^9{oBEu#Z4ERBy%UPfTG)BajRxFkaY?-~0mg<APrLX`@xIzVxxEa=~i!nZQ4eLV5Q+^^q1BRynZ2H|T2WPqIdxRlMZ_Bs7!3?s57`$<K6o!D?D%kpDg65fUMO*;7)`_uY?Bj+MUDXJX=x{&+uPv34gIWB=yec!)VhiG#!{i_9mk-UdyHl?u-L^rg3$4J>H(pU(B0{bKG?=0-T6O}lCYymOK-5{v^xD;rS!GY5j<+>QpuJAV;U&xAk8j5miV%(4L^+_0f+?J2619wQWA~W;$AZh)2env~cZK<mvB%}@r~yZtlxk8(T_=d=g6P(36vz03tOp@rCa~gtx_(udVw2dh>MO{4VS%QIl+dHU0HW(L<)wzSwz>zvFM|*$5)?Ec7={nqO_cWYS!T!*Q9s1WL*|0@eRw=Lv1O)CO{<TY-I`^fXG{^cGcZaQ=;H7VvSyIORU$&`A6*4EL&w_r@CEyWOk%X;-gEj%E(DC?NC~5e$Jfxbbl!c}5rD8=N12|f0p(1d6yn`U((`hlA`<ZIqNZszpg=i)WeyZ8IzVWqa%cQR4qTKSNr_0{ts_7XvW7<xGk1;UQ9ZJ|Rz+L~gG+e~X5>SHsqJOFvNT@8A(yeYAXmJ`={+;t_)b_Wq&Kh6r}X_tJCWmWLv$7jS{N4_3?s!Nw75Otg%IBI#Z|hVAPjt;#2um#d}CPHROr5Dv<HFQw<&TeL&v5J_a8w2tDHA64hHmESgubyUz2iFe2+4o{FS|z#{dGUKp&95w9|P2-c&(P{9q;+E8cx!C(??l>3cZ8cP){390KA4rW(5hmRlW+ny!Bjd$ro$;~uxf*u(w?qsNW-!yk*@V*xu>sS;fW59zxBIFLzELIL7?!e{F!gu6@yGMR&%Ke);2-ItfX2MOBc&vvsXF5EaVwX^Qm%DG6Ko6J)*!tpr``;FKIzN>n^S<+5QQ(?sxX8M8_@Je5t+Z|F8Y|2C>nkxK6g=OcG__H0Y?sui2>dbaY3hqb&tb=tQul;F!_TviSw5gBq2I-yarNUyokfvK{Kh5V>CTyamzTMZMxceMCEeo*mef0_*-92dNCMf)r(=@b^^sp-*M#4DRqdz|6eugR@6S~^8AkZNJoUs+ztUxcw<sh_Ip}`#}W5@-WrB=NX<+*^-v8GCiVv%qVg`I>)v6!OO{>tBd{5!`A&(wc0n+%W_yPj7}j{(00>SCS+G>_7<;1ilR?8WTF&fbIBM&~7H_d<c4m_sJM*7i|Ox6`j#tdI$DpUFGGjBx|b^>EXt8x)vY^aM*&=oXowY>q{6su{OjKJ4j7?5TtUP<b77B$Xq{k?x8$pNtdOOq0jVQ2-Xn>=2|qZ1bt5^x3*FjWqnqJ)~7b0bWCc#tf2w8=U=={8OGY16IyI4D=yD1=0=5C!CFm4jsBsB&26RAEzi`^%>2THW>b!KU$FQy{>%*#NMBNfnXD4l7;&Fabg`!8a3qEDx1xo?u>ALQ<mFk3!q6wb1EzYv;oAkksfFCpSEBq&Vz?yvkFa{_F7G>hf)&FHZ>^R4UyYUebJaL>7Hve?J_AofLlxJ5FR4{6k$gRZ$N*3T7QkDNbV3u#uAMuI&XmLY-P5%>%B}(=DIg7$;?v}7ShGGUmzV_RjtASNnx!pIb-~c-E!->Ub?5B2g}cPwO`Ln<KHa{%9QfDeE0*LVYZg^Vd@Q{KAFwWo<=XnMZFEBc!U^XbFG|U?&ddl5Ho*@qoM!!dJ2OYxd0-J2P+(n5&h93HXa$F{9S5btH~IoJQ)~08V_ubE?)@$yN6=r?3f#0#51ImaLnPx32>rD{$E)|C8$fji;yclY$Q|Zq{-{_=CrI8t_p{rB&}H}16N-!89y?`Hp*FKD%GKe{D?6<R3GgEALr^|-%EZ{x^5qN7}VRsy34Xal%~YV&2j~SzV@w^&TYS7_EtlNQXLFay+ZztT>95xOcXGFY-za=OrTSOk}Ux>9p0I5Q9we;#^+62QhPvO7i^WlFEm{Dm=NV3WJEjNhVr2#a7<3F5}+Y^%m`u{_kCT3)UBUAB?jW#1U)6u%?It>fbv?#%?bV6Q2fw(y;*r~;=KkH`?`^>Z~Y*x^e%arM4r%%{MolHGgJW8C_-$v1Z!}gAAX^rzrX!4e$aak-a7JHSU2NQ^d-I9w{qf_T0^qO=vyx^*d01&z~QCZ_~Ul<C&rhSW-f9}460)rDF5fEQ5VhPyH8d^l$b89xX3>fH_X8|7=ECroLphHeE;Xu_1KWF{}X14&4AvgtGxw@%Raq!!iie&ULc3~B=9%AST|Nx2X%tRUHPAzQXv7F2&8~^U@dGYK#G}rYi*Pa!m+b-83C(V3A|iRd1h#>UN~f%g%Dm2%FN^1Z-y~m;Ae2grRhNdGPJV8VHOs78WX&MGd%$Q<4z<n@q-BevS{&N;~t{Phvl34fe3|5kF^D${wr7=<!~IyM}_Z$RBYn$bZ0KC=#tbZ&-G7}{z+bUZd!fdRHI<0czumPn`*+8@>j6RG90J@?8-Hf2a&CgsCcA)0v1OeA_k7_C5Awm&s(-roXJ_IA7rc!iKPL=nP%?(QDqo0NTZny=^!BPdZ9jwm{zDd7$an{;9kLkvc0O{MLzSnBnD!oI0nK#e;4xhX;l85PeI*+?2Z-C6MF1#at?I?!%_Fz!h;FjNmJF~w4|6Mj!s`5nh2*ZBI%)!&ZX{?NCn=y_i)Jk#RNG3Mys`k*>SA`n=O%w1prI=E<1Grc*Bj&(4rxUG+0!#n;{mhljOj=2v4>3@lUTH{!2z~c<qBrMX^qM)I29kVrrhD9(t;gDQlK)D*5(ab+CHEynk-9Cc>ZEC*cy=IsmFS9%W?>-C7XpK3|z6Xe1KZX86A_91GtCJ@qL=4SJD&-a16B#S=H4^@$&c2X8{r6p;hgT6U@)2x%7sOy+y!?x0*^;sH|=RbyI65rYSy1~Rwvy}D#&&GpGhtYePd#a(x^gBTE{0OKlAVTQJNHa{dz3Q1k`lObJOyew5;JkHl8|Mek7q~2$WbFddH5VXf%^YA$t_C-9{Y8)3D_ov0j$Ymy-K2zwQaAy%TIwElq2HEnBowpwsz}^gQ2Kx|@`Hbae9e@|#3;B~OaXZlx2}d(cjj`Tv4$N*03VibAtBOwB)bdZoQc52nc_?l=RP`tmIs{%0j)suWzg1Rer-9Y?>sBcybuxve))kP3Jb7*`5YMbgX+4%G2>g60b{|rkxZvPYEmv2_7|Y@%rrF^dDCgQ@)WN7R9}$vRm*v`koq@5y@(!9ME!ty}QBE3q9`{@ck7#TqYR`{Af`$$~9j6N+s_0vN{$N!-ZuyT>+C3%T6Aq_Z8C_+2|5G@h4lKduFFJYSO~}04)l(;^7Y9x`<y8)4ka|DEH;;zxbP4=4)((1a!Zb40Ywg96^G<GbUxjVLB|^C5>T4G^a<n6mI}$~hmQQbe1YbI^URFHh>dHU0K~f5Jm;IwME|J&QMYqvLJ5#hxg34Er3X`VTtX1P{TXruRJk|h~(9sXzUEn7xl<X)aNm1@60j4GJc?d#|9;9txaUSPUA9NvzjpmU^ar^Jg_v(q3Z*ZzKr>>%8`cWcH&HX6C?xt2bmukhlO{`@4J8zl<g3hAepLfm-$P2usr~8dcYuVk;l%$svQ1!S<3FA>b>-8gyJ~Y9|(2HJsPEQmrmpGK1N(yG^p}!hbC4$%Ti$h*SRBGZGY3CHC22Coj#^VB##-#t#fVtb0X}u1SGvGq(er%Z>4;mW?fG=LprYk9^K*9B8XMlQKZ%R;$K87vqI9r0gDSSFGyt!#1FR0W4W$A(1j#eo2p_rD6%(T_H;B>1|W2EL>i-$z;8X+kP!sE!-(dtlUHn!;Z_6TDECrDkSLZmNsThW>X?pI5YANi?)#79tBNyW-|x>J-?i8Xi=_*O~V^wSscQ#nGahoc6iyZAi)8l{fM<v6HMw;=S;jmRt6T-r;up4?mx;4Fc;qKPEuyCzw3VJY~fQx+IGF#swejnlJImo={+&dyZUF#n*^mN7kV<;#ej_%6Gmt{kYoDl*Bezz9z`4c+Dk(4f?^pH##>LMwGj9xcfD;6<pg$U;F=9`~8dy2blcnAegdFR8iW<0iEsy~qFq;m{W+TNh_-;($>3{<Ve(paS7a$V$kC!TvOS#io(2e_6j%>*L<%Ke{}=v3BcmIvGz%fKbw{YEN||T#3R2O!>w+*_cf7lIw)F#J`swn^XcHA~eI<oN6w(?4Pjp*y}h=t_5CLcp{U<uc}hsz~Q8iS?}S%cGpq_y|VM`x;(d_Wy$NPy@;Om#y2nPU#(oEH@W}*KtDt@I(PCbnv~=GPb~S8Xi#suX5oZxpuPk{Uf@g~@PA(l1V}3EF8tbLrwEKU0lHF<4kZwA^Z+bMn(<R9&CYFO-!fvww3IqszLZ;Lus38AJ*uiY5GV-P0ObJR01mtVgq|8*4f>A}f(jCS-pWWy8eznsos81xKrE|6@?p1>Hp=(hG*477Gq8;lJ&aF=RAT?6H9mw~GVHQDJ{@uln{(dQuRgtrWK%yza_VWLYDdE6YJAl~%{!2p8~2a=8l?8&U|$clphY?u<43l3)V`emc+Y#7%4lpTjUM^0J32>foUg`NEp0g+h#LzrbS7*MiikkAv3dUnAFgwlWW60yhpcXzF01k7M?BlLt;HL8ApKVzXg1L{Iv*rquFaENs;7h|W-g{;+#WoE5G+oz1sOe~{P-C+dJ7AP2U|=?L>3f~_3igF+B4#73P)ckD3Bu(xlB@9;DRJwuq&`S(P`Yo8EIEW8>up4SZM@_U|4KXw8s)+i-n@%sH)phT`H!kDkd8wxmewo#SG&B2fsh$#`XMm+=XpVcfqhFacK^(9oW?;hyg7teow58%h+TL%g3WR>Og)Ruf-6`V@;Gza=<uWXj3X2%)JnqNZso)N?%GdzAmcWibSH(Ofvu0mfqX!8y=${{})hQs){)PKsVR!L(dtIn;BvALW0-7mIPzj428fj&!@~j^@n7{+_D!J7t#hx+6-kEj(gG4y>NegPS_hYLM^#FND_T_dSjZJe@OJ94aOgzorr6U8e`IFsKy?*+YjUWqr@LuV(gSUA}x&{p?|rWLXLC~z~?E7HU2H1wLbqrsT`mXw)_eA=|ZKepr}jIWW~iuyh=+rNQsx_Kc<s5=knEuEDK{|_gqx5k=X)l1|hH+1H|^(7YMsh`k>k+R;N4OnkF_wF62u3KSFBm_wrk*V2K~!XMvVlCzFYFlZkwmgYLj~Ul&k)xvT5qf&yX+#MY(LvbrNx<$bA`mKcxF1FZqL0k{Dog((k|WpXWz`4W9RF!NCx#5~gAjFuSgyd5q^z7opDWtq{d6WRFfeL*Y>&TsS0lZnNWg(9H3n^7nh%XK}56#?sA%9Cz&8cY3Kvu)dDmF<0RhinoyxiL3T1TiLOV`F5%n*4ZK@47DQaYfok(r=fs^SXx*yIXSp-HMH_iSKBXETxqWzH=aRa~*OIY;NakY?||=C$O2G@>{mcPF8ClJ7+9$6*}@tA{bo_R;)h{)tuIkthTB(UFP>{)^MBp2}#Y2jZK$M9KbH)1$|+%296A<#8|4a0sx~x03aTZNW=k&JSH1yLh3#=!A8%?5X4DjrXj%;nPXs#1(;F57y@8m00=Yz03>&e79m<iN@QG;WcZ`#P`G>+lTn4rDqKuOnxl6&2NpCa>w~Le&Zpy*%;sGjC=f<i>on;Jor6wdJE*-TR^$wiSsptU>GK&d8>6~xBb!XuA)^1A9vx*se*wv28o+svx(ne4&5uM*MTgO+?^`*<IwhV+?<qc2U#)CI`gxO>du5&HD6z`ip^2b^HVUuZ)R25rQeiezAen6HeE=H~LLB-5NA?6a2S_Ix^pP}8Mls6|RptR&lO(b;UKk}fAnRZQ)GU6duyKwa-&?E}le7VgHL0JnQN-wPXrvIo7@sezWf~mFOs8VtU6v23o=b2s5(FC6*{+-mqvAfeuo=z67?O6`^9(N)*k0D}toHiJF@hsyW-9PlX=a(2quVe!E)`dqVp&&EAF80L21u-tNBHuX#%OuNNwf5&p<C*FNT!8mS<S>_jV_mrAqUR>@rovg4=>{Vl?6pPC{WWC;C_G2;*Ic<gbQ}uHu3S5GiAVH;)00K6M(S(Fn>ZNyYchNp@qdi?s0FB+^Y<h+N$<Om5>>^TXcz^Ad{59bJUgQpi*4yn0MwNYr4P3);S`LfsE;`0yQSz!{sbsJ*D+E;<fw&Spp#ung;*HoaN=Gi73X>r79GyTCZ}hM41c-*G~w5irmozwFcp}BtEMyi1&$XN9C2M^ZMcX5Qc}%^$5RLFzX^zMQ1G>WsnuJ)H}A4{^vw8kf(g+I2Rm0eOgRumeJ`*P|r(8m4!7Z1DIVY`0%N<BV)F7<-9Ap_0|di99t!6^gUpH+DH7E$yg9+$G&FqfXCil*5m10K1puh(9#fmOCU-mg0Gn-zoxiX)c%zSOE#S5=0+1_kJ=Q*2=%atPMB7Y+KAJh>o2FH$n>k^OvgPn3?flMX$50kId7!cg~Hm$iMB$c>5wjk=Eh(x9NEYzBt<JT;_IS$!n-FhvdEA{AfCo)%<wu;jbfy8RUHq{$c?%zgn!Cr;FUvtcU3@Qk3c5ERY$tFg9-|yUj4;Sz=Lq-$)-<A$pXA6Lc#sU9Ae=0xAB|l>fy)8P#o)SJirXq)4Z#R%&L2V===3H5f(D9JfGP71Z@#&IdOer5qc}%$XC9{MukZW@}xOo`mjnGD+?{ZzU+9GLxxVeH-4Eww{mA&{QG>2oIwB#l5t=v`=DMTd*Iv|bSXocvq;z&@XGidP+TS)sdyC+PcSTDuAy-ssDLHpKr&g13WDdak-dLF<6GaHt16T$pcMraWwf!~?%F<873}e<Fo@wEB%w>X^B68Wt-Oia=vS-qvBuqNM>be2h@sVK!#DcK(m?Ua#0F})Ak!6LOf1rMyij)H3qpKx_+@p1&?H@)@;8)a?%Dz!x0`GJOLZK^RtL-j+jkGr!Ti9YTs$X^%9+FGxmCGAnZWhQ4?k;cHOirdq}J&q9a-(0!37CT{JMFSl{hr2+QVPVMd7r#YvM&PlX1uwNvqZB*lKco{z?B>gLUR@NyMV6Yvx!bPJ_IXKyvB0R<okU)Rx(DgrQGp=au=2F|JpyF2Gq|nu;apFD_`F7nM8O0vRI#2j(|tP#4+RGc*j2ELOzJ#-y4^mJuq#c{l<O^#R&oq{5*+<8$&;QBacv{h!ecJ35>lrSGXS+VA^dAc>}Priyn+0dGPk0aW<mv=IZ8dJTru_Ir-98cDq~i%P1Uzrlw3(#UP00iYeJ<KC6P<P>oUOM|8j<E9m85M|W?QPjHlC2-d$0F>&Zc=R_PqFWiR((492t~h^O4(z31rUK+GUxO;sJc|HB{m!-)!;IY{*EjvdJG5`kT-WXgKla|XsB=a^=9979idZ%xjqV|7$(-reU`xxQ(j%rw83zA$pWW@5Ed$bKG!bQHhPMN~@LX;7@V&mf2RfDIlx`7N<!P{~cG*d=;bQ1VT~>W+8M3U*R*Jxy{>n!x8@8HD*?mVewexQ`S?xo8;u=+D*FQ=)xG&jjwV8l~e(e|hhYZkl6IQNnQKM`C^PevnFtZXl%fh|DBi@t6^o6u|0u`_U;^KiPR3(eUKbcvZMYi8<8U(`R8b&PtW*i@5Dsbu{JBWLzdiP;zok_4#aQHYDNHq!|e<*E}I@TQSmjf7l527cAQjLOoBpOp7F#w1^9YEw*+YOI9F(pGMEB<rZLf83VCLNbI89v*hl+ubA%X#bo{s2-jacsUZ0t1m@8<#nStc?uPr|l3!>R%MJr5hQEl{Pa$c|e7Vc1;~#4%N7GEs4ZqE;49OVF<j(*l56XL@ps8A`S^F<IDQmxy_o8GBt+)X(Vh)Mc~%wo3ohHiF7Pz$&tn8U*rUASBhY~g)0?+900*v1+1!&5cgjJGY$R^*08k2Y<QuM-_Pp866g<B8|y&VrjHu~QAF#U2Q6K`h(#_4OCrm**J2j=#P7t9f7xA>Ti_S0mr!J`c2ziZJDY(}ctI9CG%^%$O!6n=<b3ij^1}ay$K%sYkT=W<7=jmetM%e<CEHf5#>+)i-5mGu#Y_KEeIl*JYmxz>WqTb0<(%=E;Le+B#{FPen5}`T{b~0RU(UWlroDMhmRmU~QL!b2q%YC*j-@w7g4Gkv1)X^)bz+(|mqR8n%uYZ!0jD|xF3SWL&4?{GKa=-phbEQ_RY+d5fKELYPI2r)MxyeLzsz$)i~>tcOD7Ku;~ZV%Z=x_AR6)<lLRPRug-1`5ard&6Fg8_}L@jNr>2LOAsZ%aSLDbIC?fL-GsAd6ZFc9hokM|B$*Ua@4g+Y90UPX*~AT-M#U?X@>dVpy^g-P;!Q~E(9&=&N>LlHKtu=L-Yr@qP2&^G7^S$q{!L5VWK()vB8nlCTsqY7%z`UEB{a8x#OF$PJo!Q5*Mc|>1@_w?gOIt*wEof2oKGItFw5s$>S3_d{f+mGMotLYbzSHaTa#BbWt^cNyQjM^p+a1-#n)Bc`Mk*kc88^*}+(O>(2!Fp}Ei|Ney+-kVarw7k+?x{WB(cv1ZX6xMhxIDpB)W6u~Z8}-?DzMPtGs2$1dGkqVJl$G<CEzFt>v1|In4AmQ+)-UJBI5b);!?H4wBx+XN#vqm;a=)i?A!o}l$syRZZHzptMp>+jAe+^f|lLMJ;)r^$8S>PCw9A;9v$JG7L6czGq9~1kk5wqz-!X+IPv8o6tYH|3W*Fx_TcXST16eb)qf1LPO?ms4mMQ1^`A&1Cx-W!s_gcxHa9a8>pjQ~GEvqYNtNR471TFXbB~_@Sa98;jIuCo@|RHM2vi)#H2Jzv(DY?u#B6ox_j0hNwCLuICIJUSdN_{gUh#?MV};$~$pjF=+_h<{JpEcC$>o4o^gn3eh6%ID!YpT`O=F{o|Gfd%4kg!}I(bySr=CPoJwBFiNHLbLO5P<y?nqjGynP0MavS4MDJ%<AI4eaC58wI`lrbdaL-&vqo554STbI1|K}j*dZ7-zz#V3Z7e6Uo#`bd<P>rP2a2cGIa@eRH0+n@BHmUa6Qq~DdV-cblDnP#D^|7OzF5_`7IrP}fO8XQ`;f9yJ?Skhi~R`k68pj^uj8dhgnod0Qkh@3gwMOn7JouCaYZ7UNE0f~NP4{R6!p0*E%_LO~Ak+Ee7jkyT5ZX5bJwe$<yXU?T+xY0Ap0m~*N&u?aR2}GgqD_?6=k0r+jsri~0<53ypZl@Pz8MG+b8%(f94SSe~?ldTCD_v6<xDKH6+Awlx!TEw=R?tMa>7^d?reRB4(O78DYr*Z6i7Wli>ar(>Fq>98fl>ndaX#}6d%!N@w{xU$wPPr|1_=Ln@i?H5vZ%sAXlWrIAe(R%a;bB5RF1wZ*T<{#naujx6Z22nlOD?9_vMyrh1Fk%+xNJz_DLJMIC8eH^<%ir>71!|agO=d=||rJ{#Ri`;lSv9prP)WbF{!OP^CGhP_o~1J722#^b2Omlp&%&=@t&AKd$7^KO2MqNelZNpIArHI-@B_nNlgGF&%O*m_gQAheTPklxexav?E-28Rww8Vky!Snd!3}ihC@eOCt14vv45nS8_Gw+)}x9eE34aza{iQPprC$Gaxp05+HxKh|hRuAn?SRN`OOL7kaL+nS!S*f6#i$!_b<_HmQybgS+^=1h(KU27RYh3l1`e(tGm+dM$jzu&arfGj(?lei6CLWalM4mp$T*?x$R_3ECEodm^UT^|)s+3P|OcA0TV$P1VH7r%ux$f(Wyc5bA_2JSjMXN_xn3NEizz{MVugzY=NA*yfJ!L&F+8Ss>|Qy|P-O1kgd_-f?w=N2S?FcwLPu3NQwOayR>8KC}h{RNzRp0r#>2$Hme$scGwgTl778j95Ze!dq9#siE$Et}Ly#)*eh$9KgP-1}1q%dHZ)3aGXd;FGv?n@DaI6IaeX%_{RW_#+4Na|FFmB2<)XK9GIwG)HPRuHB5#vkrxwW3n|rxTb9!|@Dn_4S!sShhG)dYik!0y*0g@75peHQoRZ|%ampQZRrainR^@j*Ebz&CX+-Mnz*{+x!0Jk3H2MeiVk2LQ<0%$6zRE<6JNM?O)0_N-qubz!Vr0DoEl^4T;QAGsEtxqkB7Lk<SXi!zSod63OZCcL5R9Y-p|xy?^?yW}6a0^{jZ6X5#2?E`sPj|;YQ8n)4PWIjYy``HIuno;-cKgzXK1T}_|hE!fP!EUdaT8Ab=tXfwipp(u#7)TfCk%4tNu}(*Nu5y?STPTwc=`BuP!I6J!z$I7o+Bl$%l{)0}4W5CxP68c=|A&Plf2_cxsqZCQr+#Aj^SZQOF4%1lvXg%e;2L2vX37M1)9DfjBlYHo8%$^6tCYCSwja7B6q^>e)-)%#X?>Za^@+dUtTGxI$6J%B3zy;AGnW2#n6zjHcbB_GHjG^kwl;k-3A~t7gPdw#xEvjr6?jrq#hXTh!nnxo5>WZtZB|7?*TzZ$}y5r@QG*(Nj<%kie_%JFp@(=&(L}H?BLaZjSPdB{>Cc3>1Xf@&`81%C~~t8aR6W*AvM4FR;{qBn*Ng!O<)_8I@Si%>rj^=NoxvXn@q_bitBJfM8S%xVg*R>qy;*IdawFKs%#_nKv&&VqhoYdyclIUbu7N;@)#JY0jNl4YxwVbF}UQLDtu4^Wto|OA-7qAMkQBnPu$P=IX>susE1i3rRlp@sn<LTw&yd-6yL=IU|mn7Bi5&m6o1>CiokjG0;&v9{50f6i7~r1(`|uXI-f}J_*6#HcHP>1QE%&Ge*J{cfGvII>%Gg#QLZ)3E7<`<IWh~u6O_kl7qBdCW=7$2IwDb7gBhpRB>_ao`f&ofyk`!$FWC~qM_aHV0GyHV+jX<1V_Qb66}2p>mapJ?9vZ4>Ig~73Y_wisxsdhwe7xy%vkJ}AsiN)Ck_WJb|BSC#`?>T66BS}=(Hr?QgdLAh;9uo?%X(Fa7gxrI;|)8?jlJqA$G-K&$wg1u^9)1B(Y0^@_;A=`q3&(SOt0s%Tb?Jl<VWz!FJc0tH0X|W7QWXw3*?EOde!VAPjSZpOn744@*gCAAH2-sHRGgj}-ugwo}|0aZe8$i~jnH*f4Zr`yP@Ae7G!WT8V9oV5BzYaQb`tV^bXEGa!4Ho%^)Ti|_V?`c`E<@MDu7Z=Y3s3^40O=pY~P*cpUf;r{D?p;9@hYYUXzf9oP$jsnRJYqmJR>K@rm60}zC?V)HUANp_fX;5R8H01`Fy;aMG=VP|ATut4t<rB97*fFo%XySZ?We3?FS+bf6J+x0kMk4YJeQ3|Fbi6^#)4j{+u@uTq)70<#;!U!ogO_Wic8gN8cB4msWmLKi<V2advWADb0#YQ+P1M<hQs1-q@kkdKdDb7twfJl{JnBf<3IQ_h`%RQ}+2@94BosmwYN0=Zg8+>LSZHwUoX9Bw*=n_{`FnD{(IJRJ?XPdpK3#vxy;wb3<apx0lW$zaS&e_t)GwvD$~bWr>b5BKXs9#zp-hp12n1_wn?y5#>!Hx67v!DALz`A98;#98+-65K$4ws`BY=h=j^WXFD?qr&^-5{HH|H$#zO*r=9Z#UIpiDz(%!F68UT&l7@+33uZER$M^60KDJ0`m33v5ghQkG4ow6sQu+KS2oMm4KPRR2?;US9^|nQNn8>Ndcw7oz{6GK)jPhU5cDy(jfsYI&)xqYJ8e^69r<u56Yu<Kg1IRM&kcueBjPh-PQ<uv;5mpfAVK5l3csWD*TxZeU{r4IPaDp<U9kIyu6`s(FM7>r&D!)4o{mOba<uUT+N*<GEQF@%=Vq*QGXGn$#wrkuB1GmfEB>`ISOQ7=i1Ut^zu8I@7V;%Le>&DRy#b4W6XE^V7h#e-6{z3oEUAxFT+zUJ+LmaAgsMCWM2q3Hu5oq0-~RGC<I);q8z_W$CF=r#-DBZxq289@qVj*d3O3I&vm3vMYt9jVfmATO%l+Ipaw12`VR!Bd?`|jTj?0fv2!4ZhA^s01<2P6Q#!b3qJpCa~&9jFKXE;%gneZ?9Xdhnq5}4CN?6;Le3iPf<RkPX*d&qvxo<UD2iD_NVdPO4VLi16<HgVtxp(`TcP6`@w&C@<bdPV6Id5SXEp%C<V>XN(1ZBlc{;QV>c#@Bv!qxrD;vtUD1)3dfEA}3$5fsQ$pOICztP*^EgRMuUYE7vLBf*SgkX(tMwPNssyhawF2*$!edwjodK{<YLW&O=-Q-+-dKwQSFAaK^e9|jbH5C!6vJ_gSQ=Is}RL5j@IDMEBZEy^M5Sa*&Zh7Vq9Uglk$4`Wu$T>OHa#8IHU$qlC#O4HLU~<|X$13M$c~lyyY#vBQfe=Lr=hv-5*bJn$rK5a(FvyZOy{%G^CIg1vIf>P&>p*W$kN(YrAf+CNETQGZ2%>v-W{*_g6&QyIR>mO(VNqu{ZJfFjdgq;_PyAXQBDp`&A9kOtc>fm-c(&hKrf#Cd-2XhfXExNa!$oyaK33H*Un4Vw+jw-XFTuWZl90b1rxGPm{MZ038z5kx<^9=kjIYN-Py2jVjg}}JHByDVy19#!Sl^v*It40e9mo)#H3)Al1Z2*LD3;L+*ScbjxibP&Ds`)s<4Do--vDcKx&3~|VsYX%-~K}l?!lM1@(-gJjw2@BY`~34E6|khDelRAVsjp$yAj5_(5Db2vN8|>oUFSe`3=V?j4+D@s3{Q(&1E1n&z374Aea+HZ8w--(didI&rCJm-l(CN_Y^COL(wf!Hn5R=2YJOKbi1b+VNh_l^X)R?A6r-I+{$g0>{f1?c2ZBvw3(lz5hdk-X`{%ikka{yZi~i`J>|mwQ<!<72eR`pU>=CPP=<y(cu22ry=b#tcCtSSqJnP^S{kuxL4~r$>Ny0!umm4^%h(c!oV`N5*GY#k<<Oe+J$w*=Y+aoKL}RLh33G_i;sAClx&+r-AzyBg{w^L@o@N3u6PBnwxr^N!?@h5f%m~M(#9=94Ed*IIrV^3~i_t-<)Z|<iMbwyReR~zD<+S_|WZ-tkBqR09u2(W}mpWOgbxL|BFqn}w^HD1xf>P`-SPwF6a`mJ{_+yQSB7d$sg^ll$DZwIBVi_%ah-Sv2x;3zGqtlc0G>};w;B4>E?f4JNP^cg0T>I0vlF2~^vH0Q=0TUzM0xAe;6wq>Kb&O@ZR5+lskl5UAlQluo<VU$=9%UQqb3$>}P`8@9or&2gH}Dr~im}|fO&+t^_-J4E!tra>UHGxEx^pK<6yEiQ*Y^HqZM8zM2$Oj<lym=J(yiXvoW#@3EW|fRz{HRJjRkfD1co=9ieJc$9(n%CGok5_cj<9?H1ZrI)Z`c*5zDa8INTO5q=H4_R`<TY_miVr=UYXeSq!$=3pFBm{9}yu&KOqS63)nIY>Z4*K+Se4NImQbFHG?{q=x)v#b7B(IeCpjfQY)=bMGkEa)!@P^Vp~9CfWm&Ri>H_h3cuWqVOYN{uuz1SE}Bs7O|?!fAWLHk<3&BnD+H!KVfA~0KJwP`HZ%E+v0W~`RI+>-{_c|K6cMR?v>f%eyhp$QUTp-!->nKu(^uD6B5CGr8BwTY9@wMmRiH4Im9}CW9>2PdNdWfN%q?m^V!yon^1t#FtY#z?5iB`xpwHMmm7W5$Zd*fuoMwL2?S_dxobXepD3STlZ*^17Acl1hpybOEe2GX7S^?d3JDb*1pp3x^op^NpYc-T#%x;)1`P~Se|r_~8hFR7m{annDk97c@>r<<=qR>(9a}(V+>C*dw4f_2_^zEK{z=X9lg@tAPaM^`pRpkY@r|mS`QINI)1l(n$7P8k2N-cESid$OX7$&Z*ZqSg=p6o>bfNg2CU90z%x|aM@fT^Bm{IBUA64*W&cd*!Ec|6i+Gjc^M#8upN|^9RfapGA$Zvm<!Q$B-0NRakm8Ay2ihzjGp^mN*^8o?WubahHF=UZC-LD2dN!3wjic07_ffX%V99$^4c}0-C0rF1XK^m=CV{556T%;~j<)7Av;a(0RNZ`_X%=c}F@dQ-cr3|B-i%8oVsn5R%pnb%Y`SsyB!5Mxg^1R81DNxeRXa&J#AO?9pBDg#*1!`Y$EATjH*l;toH26gFTnsiqAFq(h-Pv+;_PW(UWX@)z8E?RC(%b=J%X6X?-(Fg}#PqO3l-Wb!h;Nmm-wpynP<dNtMFY*bcmrAXk}>(`+Y^a-CFg&2H9%x2Jz<Q0!AYuPP|6sw@Atu_6hx|%0AuWdn7vY!Pq7uTr1_RT-Im8(p_XzUPbG4AtOf=KlnK|z^<X$U_*^^rQOkdqkIM8tmoPT7<zC$^?IHyMDUfSvgor+_cUj_kby3i5Q#@{2q+lJ}6=B{e*}dlg7~N)X8YQ*dam8pf2r(3_uV(XFYI~_we<rH~0E0*RlK?;uow|E##2|bdP}-E1OE(y+645B~kd3X_B_<foXOc9EOp?k09+pO9s~E&VjdM<=dYu61eR{D!D^&2F%Bd^n>Y>Y&;*{nlSdtW8+P@ei?x1bB5m4zXk>*V&#x^O1mRV$9M(?go#C3N_{qIG*IPd;AHP8Af>=$EKxhG6SFNCijl~lH3GcrfH{p`OTuGCl>Iln`ec!_;=G)rxaH4<my2HaALBM{GQDhQf!#uas2LdxJbJe%G#eg2ODr~tQTMH#2$u)`U<3Kie}Xb6`{Xv}o1$p>Ufw<7JdGAG0D2O)OU4{emW5@QSijB4?yj554hV3u1c`_8s&;2dSGlcz!rCyN8-p#BSVn^e<$)>Zy~QJ2R^E#(BA@As_WYpv_xYUM?SF*K!uMoJxh!hz)EEb%H27xU#*%T;!c%q9`Ia(2O3wy9QA79lh9w8An((iLAnn6F#HnFm4YA6+a-htVhOTzv53_Cf|VZ^xP8xKgEQJz~;GdB^5d)`c*uX-85fFN<$6#*Z>ZedC}<NhQ-6es|sE)u6H%bm>7Z6BTUE{cS{OGj_ED1K_({2?9^~<_#{&%2PIdf`r>lsP7H{6WnYya`U(R)<#>7N*89BHREh&*(a?nQgR@4X)~@BxuxYx3lp?KwV=wt6hRVe`a)O<Bgf~a`l)d~E`-^y@`0HboM@|E*{W)?e^hER=>xrIl7Sdh9tc#H*1bUzoFIbzF^Dz!axd$6B&JME27^PJ|7|%`Fp%fxlyNQ0zQ3$%2n-|8JLItOg@I+lA!iZajBupfR7v*3+A4pU2Lclebq`jMNrkL(7rl;6i*JOfq1Q>I=;axv4V3=vlcw5NlZ7JI9#E1;0K%-Agk|X>X1WFBlrijNzjQShQa^SV)tuuaqi+!n{xHhci}O-G&gF$4(8(6k33+xG0kH*V|Go4xor=&H>~wRHYKVwz3$!aOa1%vD3`Lk=K4ct(x(4{n(7@r*UKXzn<wnngW~?5;5ULbKNr3a$&AR~hF5Q9%f!=f{$9q9D>Qk{JpT>1y60vnl(EuIVQX5K+2XIFA!hU70W^<ff>gl^jG=5sH%{Q$tC#Yici+Sm}tW7`oQM<)ZwFYr2q<Xj`AgKmt)+SyTtYr6p`-Ua`jMD}~8@5J8TF**L@3iB}ig9L#ir!lRm6Ive1{UzD(6{^~C+kdL3m|q0oK|&h26xYgt0qeY!iH+oftbBT_zUAx(Bg5G0Y1W%)b=lgBA`qs-7n9jb#gD>*PGz~lcq*Mka-)P`MW}Ur^6F=Vr6B!JfNe7eN@g<lru0Xnuv!NXpj^?BPe_nGr?^zJGK(>r9E{V*i5o)^8{2vWT>ov)GuftxB+F*Z;`tKx$Z?stbiK&5oD5sGdoDjkkz-P=j;smtaIFu_d(ReP+eD%ea&9F*~lF=iE5p?gTvffK^8Pn?Y-bRY<bqQeON+~shQZ;b07w=x6y>jU2N3bFh>i?Cu$mk*)#9{9~BV4cppkjkh;nvL>bzTU%`4;rxeu@1~%zd)7O&zgk@)arwi#esq}nAZq!u8$B!H*15TCnS8UZhRXb(uGJToc<IH>?&_<~G=lEg5`9e~jolr~Wa%NyADD1YGLsV1i-QZk2=c?=%!`Vv|Gd3Pahy}f{DsJVK)Z-g?$_-^2=iLB;;Av*RYUGD5k;(+G_E+Fqcn-bzh%;KVTdbwX{bX%s%Ej490ynX{1D$&0_SShRdV$M~hf<^xowgr9_70ybSdJe7x6*_5)1MJgy*&-nXVT#j8eq7uhv}%7o3**gvS7O=$ea^yZIi!Lfq?R_sZ57S!-J@_2(ea@yUwT{XU32em`VxD99+u3z$scm(n51Blqs+XFui8<RE$au5PCgIeLUF&{&qpl&bJ3gfWdh=$rF-FXuWtZav?#;K@nu)Zc-A(;ULtd9LGBL5TL0unC|KN1h$f&+S{b0evH-a0v0_C-XOV4>-Gz04G+97Lm9%+aCRbw_duB3nEsA;AaD#i!J@dx7TN|Vs-=p1>D$V$S2L`71&#1Cm-%+Zo4l{bo_t|nBY2<thZ)UB!H-%ViB$xggBDU0da1x>GV)wezpxG0+&Yb<2tOa#g&fphTpZ#fqy3NZtQt_oxxugQt0~1Eh^Dd9Y^|(7{_06N;`pt*ieOIMU@5*I8ENF2ZF9X?BZV1(J6f-r(4(KIy=Tx0GLe>9*RlcXe&Sviq{8sPcj7alUiNsC@<w_kt&uH_N!hKffmN>j_Dctp9)$r_I8Rt7k(E<%R|lR<z-nrTzicMi47i2G=n-}3a8mEzy3qr^W%*;lUNAXjdKm#zanq^I$g1^I%$a$9yeBJER{|ceq%0|-*rXtVVM7&fU{&JfVZqw_Lmn7K8uI0Yy3QP@xLO+>-xP#W0!&DNxi>at>`TpPUZxO>c+@F?ygk~4LmW%>UzCfB`}Z`{h(M$LX=r@h^EqbHAH=$k9@*?&cmmBFjCDt9)$OF2V_aCQ9KCTHg%K21DEBQnh62jHmw6Y1_r#g^9`Zk)?WUs?g>qSmFLQ+OScL0O*<nUDMWFPskC+w09W2<k3eTYOXjx|W6qBJBh~uE+%0`;bggg10(v8clIY=ZB-Y?9<6Go*~@6L|m?Q7j@v%;;$fN%iq(c`uW-OVS_xM9gLj&fMfwnIkdE^d6ei600%Vpi*(%Y(U+r6uN0@Q-_k`jqc%mQ8wWI$9KIhs_C}-&O)@s&W4l*Z(?Nwl@<2Fig-85TJ7t1Yoxea};ahZ8)>?u>H0gj!2H-b8Yf%HAUwfNf0|xZ7=*=h%4kV0}2tfFh<~PsHOw(BBbCpI9p(PgDooYBb>2_AQH1~qGFLS_wj8k>iM(cl%wSvbJd&^ewORckW!|UQi_anr@h?`w3lIqnKOe!t^)W1QUj3lv21P&vh4jdpB*mbYw?8>Gpair6#e7Y9xFrE#-l?vF+&EoLn$0Fq7$jsEln`i00V;&i8vBL<R>#$TCc4yC!#8!&o8^Tob4Qg{J1%V-ypMwyUMQ)*>nEvAv<HX%I%%O*SK}xUF&<k4H;|E%4m>kl9`_tHBR*5ZL1Bw=69{VZtlJCUAxq7_ux}~o6w<az5Og~H_Ydr-M=cdu(09dd>gv2zI^EPzqz+}+sV$qb!&DM7%VmqHa6G=2u;&MLS%6B${mZ53Dclp7>hD6I$CvfWU^nCk2wl!rYPKhy4wzZgBiL?W<i9cX!wLkjVLja>oU>+1LVSkjg3qURmMtCpum|>(eXf^7$XLk7%i9z5=bzBu(_N-Ac+wxVgn^6QWy!1F*nlkw$y8>H8(YX$%#+_1jr&#s)2(B8S6R5!O-gY%XSML+>gAyP88q$uJV3dczKoGU;8Xa){nU-v%be!y|x<BG+Q?xxxmKHji|S7-;dGv-uy5_aNj@eT=jEz{yamrOgUyWKKhR(g+gfzG~ojKzyEIA8h_J>Y3lp9hP)ruopHa_ZMLr;bx(Hhy;Fz%>U4Sixl~@L&AG$_@}Ns!__}>Me|z2j{q2SQ{{EpdzqWsFbwuHE%jVZ!Dz|RjzPW$r@NM^dueLsB*Lz)iD%|z&xBa@kz6VpgHMee?<9DzG!*Om`-(&9Gogwq)Z_u5;erwLRyW#u(eDFbMes$frIa&Lg+isigx$E72?{r&3bq#K}$9jR!Q=vj-k0C!-_PgA)HMN~{FV#72A+p^)$E^JB_HjHR;=b->&Hu})ajfZr;6Naop9ev~XL<iMD>HVuk7?8>5>Zq@USG(smm$N*z4LG8ZT!^55=<q=jFprTk>rFV7AhK#rt+aR7?Szea9BJh9vBLj4(5V)8;<7gQ3<(xWJEle&Igc-lgvg)MkB&Whv~WsdMX}%fd(@#=0dXV;_}g<L@WY<2l7D&nuSHQJXAy$7E;t$heS{a53lmbmyH2c*0v33&TP`RuKp?efW;JfK$6))v`S$2rSfN65R}1C>rG1c=d(I}OlkQ6r@Gt|M!gzKX@fo*Av7k-Ah$f-T$YnP-*ddHt&UaUE9bZF^21lb_L|+_EP<h5KBf8`-EHqT-J^guW&c0lLW_d+^<}*X49s;4O-i79oWP_)iZO9|y;SVDSk^;MUzz_gmSK4Wc@t{-Ddz%_1scG-uJ`FGJNs)+cm5#%f0ucoP8aSr$ON1^WkPH39WQS>9JuPZr?u0j2MIgX)(G%}3R|l`Un+_mz^l-rysA5{D)3Yh&{Q|`y`fumt>2!{%PrEW$b7B0(?Ju80h-$gptV8aY|f|+BU<+alk-UqOF4o&Yj$g80{L4X=bP%R-RlxUms_Rxa<-2gE}{t{4AF(iLli|FD5;$No4z2Ne2RK%x%Y(mT3I@65UYbS>2zs3;fQpWLYYoxCbJ=BG8@o>8U$HL3@L$4*x;bOgT)||lH3qAShx_OqTRJaxUjgWsE9z39Tw~!k5ndXC~>cr1U0y<60N<}2@Ye|r%YOwzt)r)PN$zFYJ!){yjzrTXA=@D7xenwGKag{&nAl1W3!ELjBRX&YsD{75gf~?|Mw88kRn#aAw?8Mf<rl2MgxpE!QoQmh!ADP3}OZu#7d$f1efcHnR_f|5Gz2<f<l5uN*cMCFp}XgV$`Wk8q+cflBP;Exr17#O^wwou1^ToV$`UJWSZ?nGCiiRta1{S@mgj0+KGzO+Gr~S64y=78I{3Ht!X4$vUBOsi5sgd>IZ9J8w+oYZ894gm#3)fwfa4lBNI=}s7e$?ATSP5+=#Fa3dV&D8yg!CX41&n2IeWLA^Yq4^qZ{?$~IY9HXBP)5(eu;*2zu$Y*r<HU@#`K!H}SK&-UNBbqe2VhzNZOz<~!I7dAuh$JD*2fuci(sPi8`_wDaEklgUsEx+cTty5)&`@c}r*LD7^@kS2x9(P9hKq=WCTMCq)5SY&Tu(ox&4V#yNK<TNF*?N1~xVaAT(YAVlvS!hnN|3*C!Ul{dTc%5lNDxWj5JeXmC^}R`7DO7R2CcWPaV%RDuzUmp0u#M!ot$(csDr_YT&eyj(crZFS!n1`GE`_&2}~@F3X8sgkK#gG#WuzA#lCiIqGYN-0kkZrgoPVOa{NP98coImAGBaD6m{YXxkwr&frVgPHMdz47ltU38IJ}S7(f)<_FVl^%R@Hr?r62=BB?!=u^!-oB7zV>0D^!5B3weWfTV0-6@!`p#iZh(HTCD9f1fQ(jF=2G>C=&sH&N0(A~mo9$^rm)gSFb5R<*v8A}R+CT2l)J9iYR617%i-7Ke^vXawIg<CwNVD#19Qm0?{%GAqk6p<P^{fT4l{5dm-<jBr|G*bE9ADr~3_5s{P(6hw%sRJ2GX84AuvCKpPSiAKW2geuXLXyQbP2NQ|n@Zg9rNr^&g-{r2%%|UJ3k0W*NZEe>|hMaCIxQ!Nsi#^r1k~YBBkfHAShVa*NPrvFWO&ywBxBs9vSheNcMX-&bgjPc9*}baA`v?+=n7bY^dXU5jLHZh!2Io?1B9Y!|fRUN3PnXByi0FP7>8e;10u*57C$j@n!GHj)CIOQl9U4(?G*lHrE*=_?OoCiAL<wTKNDy5@@<ak55ZPoP1ROjYjE6QCvN0(+seJp$kW?%m8_k3X6D+uRIx-k67m<smf}uk_F34;yAQOC4E_gN-DyYCi1lpW#=u}MLYI8Wc0tqG^B9I^gNJxmsqa;(Qa7;up8cZ|{AOV;QX95cxFq%wPKsquS9E*hwj>W^mARY;9<UNp!$309eBM^2lP=YDhSnN~Xrhqe=3<Ylx956uGP*hGf7=|F363?b{(NvX81%;5xNamyBsW3s~F|lxm$mZe$6O!3<EKIm?TLHs`2$97Fh>OR`b5qzbBbf~i6A;fy<>P`65R%SD1EjL~xCE`;H6RTQ)m6wLvwn8gUhLp*izL)EdPE_RoAu@Em4PUfsOh%lL`|HKmc|TX2ARpIA9GW)l}cV2OGJ}qzbeHOXkw=i+R4g9CBN_VO64+J?k7vB_iVysX?0Q}F$q?^I>3OlyGu%EF$CI`p{}7#W=R+^u20Pr$t+h?b_K0}D!D>ylGc(CGx3>LQf90cH%kxBL7uAGY9;e{eqUl$CJivE4<{yB!rJqEjO0b;v{Ko&cG~-3L;cI~%GaQ$arVpnS-+Obl)aVxP}h6%%XcBl$&Wv7?A+7V+`07UW*%te(s-h`>rXWt<gM-Fgh1Kt{vm{B(JGp&E(yXl-F4=aRh8SWLU3PSo*qwns*{W$F1R4dbSRnWEDSo9^tvG{IULW|R4g<iYvh73qLHZ48cC-kBg=OL%9t6WWRVQhx%Ah3mUr?>ch0hN+##2P8XX%-E)0?d6h#O_jF}h`gR?xIPePQqDiMn5yOuQ3i7hRi%2Moy^G!r5SNpV9uO+SO1GF4cj{`*|T<x%FjFv7B{`z5R+@7Z;brQY}h9XvyM>;b|qLO67BW0{4CMsG0+l0UCST<9P6=^g1iNwK@sc5*Wr;1f9i4!H++^0V;pXiiC8IKg3J6#hO38^GEnxx`HdNNA9lP0Q?mFh8O9uI}Wn1}N_!Qup?JRT2Q8YWFrHPKN*YRNurQZ}hNq13CQr6O@8iOyeCB$8|zN)#kb5Qm8PAzk7y;h}|)T5d8Psgb5i6CyRsM1xYPJ_$K&T4^AU&WoZ(DnG5Q*HMx<8FAu=Ls<#BNRY$!(FtKohRq~VkW19YF{;H$s+Kd2aDBB*)g~siESd2G11%5xNDydcW|Ps{YlV;1b!+I~-h->IA3}H7`}!$N5bxcuD^y+Qe~(=ud~N%x72n>wDYkVm9*(!($fDxCLZ3PaYQe2c(cF*KE4sCXzduK4iiRc>&r3Sz+ybN3sKnO@KAQmm005Iv02m-B6-mVLU^Ey7QJU!oG{OkfOHf7RKq*Z`JVsH-83l;Q3;+QDAP4{rayGrrr7A#0M1Ch*YAR%1GpngiYl<gKb(!)huc_7%ImdLSoTK<$+Eg|l?NkruLHF<+9NQyR*TX-WDp%R(h}RS_*2Af=UYrUd*#IPmW){}fymZTth}0dV9=&-JgF1&a0oKj65T_fjT`)k@c+|%51OyLVFFz{OfnpRfd{JkO#Hovp@z?sfiT)4bul`H$Ss!qb>071lb4cwDR&)a{a_x+;Gy%LkaLnjNok!<k$DBr22^?(-&w~U}I?&T$%_9YBdnb%I`Zl)i+wP3op=d8o!O_JQsezR?G_#A736jXTIJE{mA}^a=!BgCO2A(<iseG(iagadoC^`TPQH|$5KPk8(NGZs98{bSLHuoAoRvr_M2`lcpn7V>2hE~y}?IH&;C2wrX9~LXNh<5FQQ@XmLo-w}{go_02BDR;XI&LdcHnX;=U|4HI*{~5_{gmWv>NV~q4g@oYchNX|EwI$UcFL7eP!S#E_Gc(*-C<!J$~&ME*ZOS5@!U^dD;Do&vLIj?By=Ah7Q^s~N0$+g>CYrICx5K&kcAK*CWr7#yHS#T-cyqkk4`eDamoUkltSVvaa*GGc0^Hk;neh!(;%(1L#CsTdwCC;6lX}*8vLZ?hE;Gz<@qtoe=xU4$$O{eky?$ts2^P0I{FtZHvrwSd`f-}xneBc)lDm1S77ol&Z*YwdWc_cq0c8(IeX1_JdDvn6hQVR3G9_x#=S@~d+?|L2(>b<{;L<bh-ardb(y$Ls3#O^+e8MR+vROf-fXRf__x&*H$8+ab9ndJ2v%y>F${5;FeTpBLI+ua(Bwi~c^TgAp13~s*iuAS;LP@bEtT90qPNf14AWMDRg@JdyKe$Lzax{XqR_Kjp-8xW{K!|CvE(FIIGC-e!*2F(Iyz(WUe5Qc7lHvU3(pxmr4~p#&B2B!J9ei28^p&CIuSrcb31&V-E_}4qV!x%(J6xxkrDA#9|k)0$>l1f`y+k)FGTRB1dkBJ{jbYGbyV~znojebL2KGajZ=9b=wtQ^pWN$GlYG|;|Juw^6i2LZ4rtG^$<+<IKziPsA|QtU+IqCanwCIU7qU+kQLIm2tZ2VyY)QZ+G2SiSw=ChC<>!`+4%H&$&o}CF#%0r@n4qIO%Si+2*V*~y4LGT*6r?$QI~rOH#DpyXp&(b5mr)QGSQRZDtCGcBprZMTq}nhjo%brG-t4mNETIYcV_R~AJDF82_&I#RPxGTAsZ6apN1_U>5ddM1ME2%W_G2UtQnDp}mX6iyvk#g;wek`Kyq9p)dh*9&Vg=vVbQv|SH03_M!bj=e+);TUMRIyS)#pKdqyqJMM7k)c$z<a*@RUN4@<IgwlL8wH<|mY6evUFhY_oORlzZ^x)+d-9^N87Nd1G3esmG%0O9^T;+}zu2$~W->PtA>XHC)8iwuy!aF$lJ}#y|_|nZ-<Om|KcV4?+>UJoS&PeX1z?qh!5XTaTSkY3ey1!tm)vrkn@>ep>HH<~fFA{~LgtKkon;k%gX(>+697#{?!)5Lbqh@pRww>uC~VB>_smWC;#|%Pcq9ssFZ)<B?*NfR01lIsc*yav(k5@Jc@`xKpoKD@oJ9Yej^aB9w5yr_n-`Wd}AA<v%bB;y-7Q<Jd$4p2G!SN8oIp&*K}z1sTY8;nNX?;^hFy@{8mO(;Dq-=h*dSxVLUdm}CVk6Bo|7$|cH{<32Plcj8KEFkYWfK=h+@m=T=t4S_@*=D89|>r?N_nvjhZ9Ykp;f&n9#i)l&~(-y6AZUlX8>r~kFq?J}<uW@5>(8`R<Eas(bRt#Gc!HHrq)EmqnvPU}VqM&W4N7&#CI3Y{G@kX}bQzsqYy!K%o0|+AHwzb0vz-qjYyyADt2C1+Gn%AD3xFm|xxdL}_F!GIH_0raIhF86Z;4B1^ZejRZ_Wi3Jd!jK3d37jIfGk9efMh+V7FJ<*F>dh9cyS4CKjdEdU9zn<&`6sS7nX9wYP6_?bYc!M>vv9yx`z{F{E1?Vat=U1PpOgO{sEY{W;EI6&FB<J;zfi*w8p&O%eK#)&mzHyt#l&5JVAe`TP|$82K@!s4So?v(4{$1?-U)sO@qIGH0bmirZWkibG((1+b8845ozax`G>C<VZui6Q&F5s(0v5q>E81*P(pG+0GX3?OOfh4Acc>mf!kCJ=!*N@i=b{`Jt^319SZ{;vCPg+(+u{|Ff|6Ynf1Ky^Cq8jCusKJ;m_uCFMD0Z+zi?@FlQ-}i+))6yIQ92n`7cgBVt^kc^GMCsWM32ntrA%j_x>iSF4I;;4Z$Zs$$#0l!!J*lS0Iu5ZE;p5@Y$9A=ux=+l&~UJjD8`R=4w1b9yko$%wA!A09bhgpbMn7f1mD&^LHO+DccHSh&nsv2K_kjS6;jdyw9L*X0a}g$!w-zdW8DI*Dg-lVLTpZ7iCqh#@P49fL%+?j)AwR{N;%#q)OBT|T_t?N=}xupeb$Sq787(&{%XSifl;mwl5@z#9H367>D2A9eHX^BJ&MsKj(UuZkbf^=A;70EQ2aY?9t9S&A_bg}wa7Cjz7KEe5?(T93BQJ<axQ&ecXww;Tsoagi49l6Fo40kOsS;po}hU$vN(oq6Cj;+(p{1WxT567*lI3D_L_Mtoc!uAo8EPbfbPBX>*jDYm;tomwSfeX&gEUge2P?>EO{m$f|K$OeCX(bmrD9gCJ<L*n<29lWft$N3#=;S7;y!Qu+~B(racFtHuS&d|#_#M1#+t(zJObIz;e&xE=(nzEVTA4*5g0oi&mpRewrZ2wQ_M7Yz$h$Z!Je>4?gN&D0eg|uLbjAy7vebtDE_bPz0I2JV(-wb4lLv^x!gwl7_3o`Cyy*fZym{p%j`*`2e!EzB5A<10vE%Ez_ZZ=p6dc~|=&6i%ID~$L1^iV0_l{Q=2T$x1YU4#p&J63LKtp65%-#)|zr3qg64CrR_)XiZwG_(t@Y%0kxiIxcm$SR{HD$z3Sz{$%@L&0RA`s^A1tk~FgG0=qR6(b{CiFW!bPi>5$$Q1fpRhz&~#pp+XnO$*K)%j~_K7A#ImKN`_<(hxoq?d;9JLmbuC_zCHLpxu*Z<DUNN%Bj}d|(;X^(v3u>Vkq01-~859NT_yMusmOI2lS-(?QS8OEBR#McmF+>sitQ*6z_6U9<||P*pvETWAuMfPjcB(8UqRhB_CM1Y$s$P_~wWG+CQr)mNm+EFis3mnmDB_=){~lWm6Ji;C{BM`?OVTMCeyg31f$1}F2%j#b!3hz8E}n9Tp?*PUn`dcC8NpLiiGFrvRLe`hSKDgSB;G$J_<l=|KTD9`F9E#}&r5%pJi>M9k^d0Qt}X32Gnf?#s8`%Z|01-D405%$lG0dSM(OlRN;EUc6uJZBOe)xIXZ8GP<+(gGeO(fiLP(P=*yst0!F*HGs&e}RYzy>v{Oc%_{`-?5}}YJE$uI2&d~F49VR!c$%kJ-MwePo^OqqvS{PWJ~KO;4>dRERFe6ijj}*akn96jRnm&{btx>^+`}MsCk;)l(l~<0!@Pp;UKtQhjfIrCNWwLgb(HSy;bcGbZ$iXPA1A*qRJ}Fc}rPUl+4Ee*TUZKPG?H7*lypfrT6Vsg*#ny>6fk9F%ESOP~eLPU*_BJ7(`#u?)0U?7w`{+&=eyGp{s#v?g=<~T_7wPY4@ASlWPMQPt4vFDbT1zc{+a~^)&e|2XjjZIrx#vQ)=5}s|p2M8gPp_Wm;FA&@iAHE&;h|Hpu&KKz7nom^}yvnyzy`-oArb%KfARpJq+4NnQ7oUduc!7>$PUlrQhLD@d%oHc&LM?ylICOuWN3Vi&8V3OGhtiaBq2rtvot?GB+jltNG1yV9&A+gR5sISc`=zc`O8y&l&oY;_zdX0PPIwr#2q9-4gyZ#NN0c%ArY-5=@YAfDzqS*;LTeQcaZG+dgoOaYFa?=54<`DR(sMAxP3I$?;-B>_p5s)Y)`k)~BhfB)2d;N8ibusc}HpORuEp=HP|lSCYBx+y8h)TiYR_^aQw?Ei2`YyhWnlF5cnQa&?FGu!KC|B^9zQw0ZBCmwM0L~De>U)8Bq?UJcbUu}&X3h>uVKJX2pY=l^(-sqHg3R9Ih{pDjX`^pjQhCl(%ayVGV%4&m_L6td5NzN_5)`6lhl3VPqas-w6-{AikPo(@p?5z)7-mqouggvA&7VSG|C(achQM=+SusrAq!ihkNQC0`zuTD>pLcSPrqM5ey9++3y){a><#<V%Gu876Z3Q1=O=jqXp0E~JahT1Aj@gUHkPFGz68<zu3k-^U^prLiyxXPL`+YxT_30anA;$Uj;LX@eMqa;Py(`xWQ_fw*<IiWP6I}7tnlGr4n?De8@;rlYAPK|rHE}<r<y$)0LA%P&NL6Ij_y&aPsIT0KFzyZk&va^IBM-#l75q@no9GVWSNOLuei<$V&4V<gC(3>nN&*3)N1IW7*%r)Ssc_!qxfaT)y6@iZy6(uhW#WnZKZCG*blFc*%{;p<LvAdmLePO8UcjXn({`8{6#~77h7I8DOzMXE}c2foA-%l_UE@Gl%<|k&XUk;T`5zGb+y8IDXNY?@K%3Z4z)Xd$I$1N5jnbO;e1}p06-UT18EqgHd#M};fB8cQpFXjDeii5w4Ms#TC`7te99_$T`WN7jOUGV?60v%;!n*iNVb)3kBFov_FpQAvxR&%Ew;L$*JVbz9Xx|js;=?%wkFAcZos!w}__T5fOWUKO1leqnaB1`0q`8bC@9_WIpsud3Ew~<j5;sJ`pSwY?7ZelcdBD(AdeYO1n5MB5RqeGYB%`*hrs{B=2-oU5jR?uMCx!Li$D6XKH-5)2LS6px4*3LfTb}=%te`g0l33kDYgU^@9TnFh<Y+`rC(FZPUOvD%*_-;4{+Z$j7^<ZEog6QS3gbd@K*<SCVTrGY2OL_h0TA==0POU<-E-=)gvOgSGFnIUoTQzY*%;W18Hz$iYSHmAq@2LNd28nw@0S#J&^*m$mx_U7oI;v>qkaf8W+Q9>R>=;m@*5$P!0RP|rjA71`Y*zhRumUq1dfj8b4wMi`$_NcTxSwoqBjKk9*qq5SCn3e*{}UTnESJ*3(427eHqMLtG5`dew3!#2w(Zs7Cv^b%JE(htMjE<>KQm(fq!ig*@Csb1W~sEY7TZbh-rG9-PgJTfx9S8?aE3S$;4pFMDC`of$F*fX_U*Ew7bzja3^D@mvO)was+|P}<TFu`P*)#;NF=jsO8+k90i@`wDjv9;k};+`UB9h|t)medHFw}LsAz?LEX0^EkcuEhFGex~1OZPZu{<0&%#wJhFAF(|mby%8g_;g4XQ#pJ<)s~hvx1fFx54AUHc5EGfAL0@g<Z;iOzPQP2w;{Kx9=rC`Utv?Dj1!Bry+$1uiMx(6=UHHeXKL^To}j`wG`RZ4@ReQ&;qB*Rq}dH6s0NpR>0O@+m=zcEhCq<86>>*TWSNGfzaJMi1>D{qz>SlX+S6G^iYolPqW5HDe9R~|NC}+XiD}A$iuU7=EQ?ZdWNiT!lI!$OZV7Gfh7zOz@q>^Uk*VLm#o-6Rw&h~5oQZ9fzug}IBvwFFlc-FP~nIF2Vgv#l&ZF9pr0^|z;q2OGj26y6TX3&WqD~gjh9J!8A`;c`Owt@!NY;pNNtwqAb6>AQhVo}jupV$q&U+Qkdp9<wU#Kwwe3AlX31%+WF7gv`=Md$%`Rk;Sq9Q60GKhEVKA#pjZBhg!#f=1pWQ3+buzVJE<hJ}e?CTvUnGpPxCWT9AF^VRgFI5wLC8nh$73-SptNK9{%|?sw!-oDraWGoP2h*cxXlscBA|Eu_BA5OR5l7z|1!lxe?4jSmpsUQX6Uk#FE>Ug&qjFADj~?|JQZ21A>iWyqF<15?sVb<16$f&>URtJfCnzzAc375P?QC=@fK+BlEDEua22i!M)<b>!d=9D{aL4SYeZ~8n8kldf^Dt6Q&!kTn`b45;sbJ-wplf1pTw+%<Y}a3JDvG>WoxSkQPtFSyuKd6>4Is(I8FM5Mb?a3v+Vs{5?`m^Ye@}l5~ObY)Ai$_c|ngHet8WwU`CGD3?>NiQxhIQ!J(tET=5j&8k&NccRlT0(X)c4&C9AybXrCOFwiWc>sW?$)ZO48yS3$`(M;&TxtqMmfV95IaT7tK*@pydaD@${r%ej2G$sau?2k8Ws7e&uiRnv05kb7ekX<3)RnoPD67QDs>zkoOeJwdYI674lC54x8;l!cVaiqsXHQ`AyABfmh?0A{>j-BLzmy%QvyWiI-!@4dGNC6E&nk^df8F#yHO)<aa+A3kmDdlG$$nI|tB40GQKv?6_EN?O9K)5j!AONQrM6PsIQ`_T8$RK;5&X?e!DyqghWsDkicrZJo_<6IslE!SliEJ8i*_iY)!6KKnQ!2((R8TpKg|pn->$k$gI8h?*1dOszsS)y|#;V6Zh{mHn|HQ|p$Q<fyh~8FBfz&+yP$oWSQG>{p1TIXS)N6%+QoOdKt~8PIt^fzJaNfqSGHHPE$kZf}EHhxpNE8k%?r-Oc7(Rj&ASJ+Z$iQ$|D??0hOX;BEsfgq^@Dg0lBy|z1M%8Jh1lZM;YoZIxMwx(3hO}W<lM70Vd0em{a%?(BMtC=s!mC)pN4!v+?H$5hv)@^Vm@|*U&8uuTr=|L9qU^9cs~PA~MNkpam#7UxN#8!r!e+r=87xskPc@JjvCUA)v=i~bmES>AO{1&<AT0yS{R%*xmnqE2iAGTROm1&mT{FdF&Tu9cOtGw@_&4s-0E=IQL`b#(TfUCh$f05^*HSPe<d?>-Z#;}5C|@t%yRikf$sf3VnnoSSXU|1r)PY>aWFnB<^B)9`qO5!gkl^#l&(N3zk;WD3dkj-oV^02u3P@VD#nbi0XX2jPWM!pACFAZQ`3f|sl^@7~>Y;aKS*B*djEU;VGb>spUW7vQb8Y&&<wezxYa@ajsE9z%L(MgZ)>unHbZz9z^+yP2w>1+BS~qmhZ)s?1kqP{NX^3+!;dj>T(fba;2Iy2RIdmwWQGN)UH&zAl>@ZE=87WzTSOBqj*>+dSYA}Nc+~HlTUl6ag1s*kQIaGRjZT^45pY(v3#6IAnL^H%?DysKUwkDgclQyj}!jtB?Fw|=g!T@DY6`tq~Q5V&YpXvhgNjjN+T&8ZB@Q5cBj*SI%5ZkdkcpmY*wvdVCrZ4Ep1@{R%Sjif%^iGWl3tZ+hH=@}nJYi0GX{qNaW-@SzAHLz&@}M;$11e&h7<M1!o@|ox`AC(#W4jw6FKf4>zDR(99LMm&Z{-;F1j;?Yu^$2`WV^^&;AC#my(!o)wkHz&{X__9vOYBnx}l!C<-OfrwPxK}f|aw<E>LAk_iX6&8E;S?mx8T)G8m?c55e0g$LSTC$8d~OWF{{+)~>jqN#pu%vbp($wKKm0-ZR75!NHc)G;6>w6CYvLC)5l^jxp(KXY8CaK_e%d2gZ}VOkw03QLMQn>223(Zkq6Lf%neIy1^njXL)mB#~3(Mj6AP}BqYgN^ePbA15Tu15crj5Aq*uAVIb!41)lXM=>#c<o7RB!AS-9OqQd8q`5L$%#u?_>Y&#8bm8_f9Q_TqHYJy8lpZ5YjCVpay3#rfZZcJQev`T$|_MS(s4joqpgHdM=xaeB$EsGT9^0B7KM5{MF=l;$%{d=Nyosr-;uD4$BIw4y5Jy37QUYMK$@{g015hc8t_2NXQiTRyvOoEL4=$Ii0X<<>MBXFqg)C5(I-ib*e^BC$9RuXDdHXW2*-=WJR#7iQ-YU&tec|`4)7ve^B`Q{)WJ^;SgSsTW`cpPR)qF`Id`45YkVYj!4)uV<8k5?xgq)yQf*dRJ-j2=mIa3^hro+qZYl}+tw9yE1y3Avphk4SMyg<LSr(8T5NvUh^p&f42rmGHp(FzJlEbc+*K{=dtKkd_5Tz@T%%3|dL%kv1Zbq;qj%xNQmi`Vx_%?w6%TucSdNG?iFXi=fkxJ|FLh0gy$==+X|h9svr~dm0gN=*3##DY`Q?+jVHqt4T1T;|^@qmUtDGa6LIfBsRT+y#DPmr?zE!j${y#uZ^5Me?mJM4Yap~4WA1tbuf7Z{)~CeL5^&&lZBrTwm%47ZdwC-X>~RQQ1dR#vQu;QoIgnis+KVwjOEB@^Wyg{6njo0JGzK$V4NxY#-ncr?#Y}MdV2e5*+H!Lyd4BJP;;l-I;#hAFHSWiHcHN_g676AA|!Vw8JC@+%^_jkB~P3q?8b5F0p7N#Xihl!IexC458sJMYahTa+J*oHe;REr{T?K7-hvye&!?CzzXWN1i`raG(k}&pDWb+vJ~&2YEiFr39Vd~a#B!FKd}YT|X`bvN{Hhtx%X7szydV?exx`)m@IMG?7Z(bfNsJR%jG!VByJt~Ftu|V(!S82PO)C!H`xg$3FR8UO;FH+!(k8}s{D|TW26{R-e=n~esilc$^b*swJq#*)ija$U`D8847Kf(A>z6cAcNO|3y|ek9PZRvU5CT)c7Ys}xq;W{KQmHGJ5)zIYuGg`+k1C0sV1=AmuE3k5>GGQBkgj?f1!T3GowI{b6e!`@y|ORp+2<3hXGxAE=1FCUl_AG<?MQ2nl}P7kTbSOZTx45q^<2w!nFWVokPb{rix-K><^PuX5Y>crhs@hXE3-FT9b6!_0)-`0P=`Y7{s-+6>6eq`1%VCh4TJ^n`eM=h;iH%Txyp?ZKrbW5zf#MGXWQZO?y@l=TL#;vUI;JVqw)zFlVG$8F^A!=>ObtAsneP6qERN2%SL6CLb?#tS#utmceNl`8VJk#JB)GP&#B&NiC%tGG6Qo9w0znWI$bFM>o82G00lp9h$vR@xu~VWD`#ZNN*T47OB~d-p#rT0E9iAu(46Ef3ncj!AiO}mm?@5^#hyMxwl;bj=*?dW4;L+)qA;}vl@=FG3&-_JU7S}S(;PZPRLT57^LEM+eujuFg!I+#RN56#*#3`QLlSB|N2wax5AUgZfCxsG0?u0B%-BxMo{3~-<8J6?mhsjs@T1l>712=E<%D+ok(gJF4ri9&c-zx^M1q^mTTTT4=PJl(H#4g)i))jg_HJ!6GaPzrsWcmT<vFZ}rWVC<n^`3hHg2=Q#`w(45g{hq!^|W7`m@Ve=jpl>vV#ofwXW`^(=v^<-dSPx6zFH{ISUg}u}Rs2%PPDJ;P#w4pN}ws2@EYt<$*j7DaK(g<Ka<cI|yMwu=I9aN+j`tvwXh3ph<)nkXC$CKAw@!S}EJCT`WVaVee?$?8WMqJnYLg?_&2kwDNWVX!SC8XBRJmP^_l$AE74lutIZ6PD>^7p#2<yHu!1QHjq^yZAf@cLZi%}JaohP>rlijNOP^fc-oOEAP6_K=y-W4dOdO+*l9LiuUHnDEF@KB*^#7&@%)3DMvoBj=r~eyYBD<ZD`FP|&S-x-w<uCff?uUGf<DAVt2{x_{K`F>yH*})ywK#TWxUcPPPL^nnCmu@eP@ZacAGw4&Ya<x^8b-lkc{7KKElHh1&S&O*+m|#CtHS$I<&Z=4<9{-)0iwfZZpLb;8_bYhHGjWS%Nkvp7xFgpOqPs;tEcTMFziw7lCN8zJs)w)=%i9+O5=xm*b8Jwioc$e*Flkr6U+1%2+{v2jWGx<st=E)lB1g6gX43&4k;>^CPnFwip5oJ~$x?>Qfht`29^Vm!dYZ7|BDo>1favW!zu2&y{OTQC@}w(>lpaEqLv(sbARF2V4j9C?+D>9v0G+h53Lc_*m?waH88HRj%}m7XmqX36Hi&hVx|W$i4L!o&HOqS+Gpe^@RhlyCZG2Y56D&f-)Zwn&@HJ2_(wuw{LEWHYT@kU)|Bl2)A0e0<sTGG2-#Iy^h&=cgazx4_~&e_Vp@9jseuu&UCY!6pl3-|Nh<-_*e~fWnt8)h}%qSn@+gTUxTJLf~XA_A3HD`%&_Sc5kW~ZBdMBv#B=)6*LD*buAb8Q=aZg$kAaadPj_o6jiT3mlsn-i+j91X42eTsP&yeLp-+|~u}2F@m~DujVS0x3jLELmRv0<$UIZ`Xzg3(}hf9)=$^nIM49WlxZxr`|Q_?<myCxNxwAXz`+9xHUvQ6EW73&PXxzpJt?t<#fI<sU?SF;T~47*GUo*QLsimX2Az{iz76{-!44GojE+D7b(^|*R~4|$Koq6!9BEDLY<-S77~d>vUsAE3u47_+7Co1N<wK38r!eQ`5cwCttp;Yub!e*+)!+h#4>X|5y(^z=J%Ml_0!$fc|HK?4Ved|P0udaS`FpX^D)(QJWzkb-ZB18FHVh{w9-Oss-tD8HdYNDB9pyJY?tq(&2Og8cQyVt9^$A#Y#Hts+&kjDW+@w7H4`%}+QX#zNGM2mFwikFg*2l-X@*Ab7yT7_O@M8cpbMK6q(T+V)~-Ch6KBf&yk9%j1}pOtlhl?;Zq2`MR5jIF;8yoF<$q%&c4#C1be20-b+@od(ScY>6b+G!V~l!f%l#^U|(qq(=dz70nOk2}mNLQNRMk<SAL&=-PL54f!KdhoxQ2=dDrKCm>oel0<8(Ux2a5c$2H($q2Az7%+l=lTX(2=niveY`U`{1Jqa(SsDOV$krD0Y>>!+5iq2(TxHsq(_Yh6S*IG0TzS<4AEq;5@%tm7w+Z6;Q{L20ttn;c1a`%#P*jo%RK7l|tqv{nWrZSv=5yex#d(Av7&1o7ZbkoezAh%+H@wq5Q{i7Ed&D}KkaTZmWy*uxS$u%I8Y=6iwFUb4nHZbYz5z#0Ugoub+~I_05a6+>aM2F#YKdUt20%BRWPcr<x$3VO51ITCD~zN72`Yn+cIR-^!ulx;%Sk7(x`5va-sVi&K(40CF|q;bB%1utE!DzjTxxI&LX6N<k2Hy`NBgbQM`>`f#&meYZ@f~LzyNybqQ~zxt^Ph>AP*EwzNX~elT?HYJ@ngq7Ua{txBh_$O6Fo3qS%_~yPfXUOTjXrFrH!Aa}QkFE2<lP>SwPTZ;@1|Z)<wwh1?v)Vt_`=;mdPW>cIq1h{~>2p|6-&!RG+E>hKz5>a>+m|2$~l5|vF{oANCdgvTgNZ7{E~xyk<n5cTcwI7vktbU<||!jcza&-+2ZrpJ8Fs_Sk0ixkeBQDVb~!ni{|>#=O-L|KktcSV3hZV)DoMn-m=zKJ<wn`L+9E!Ehf>!QvjGndcpY5+}~pN$@HnQFv9^ux#Rc8l_?FML%X9^axgWLaaxQ;yt(%)iDuBEnSji1|rkquqwukD(P>4T!xa=y^^YpHzwqo$QRCMPPy-;FvMnHlZtUYuXl)0Te?6Q~Rv}fHR)^Fx~a4A|&K0*sQ$6(x>=k!3mMnnO%JO5Jj}!g)Nq-01AmXUe=Se)2MQ+Ac?l8iNP8h5KeYX{3rld@2%=o?l3a!aU5k<49Gfd*6wms$p3O-;`;HzggFKU6xO7GB5EvCXuJv%!9SK9LpEMa3k(_|bi8T8gF<?l9~&=OYk=$V_+3h&t4Y|Czq?hpj+gTo8s-Hnnwnl<032$O6@)l_Qk737tdX<h7KG`*sozMdGu5mh9<>~LBmEjpy}!Y@wNm2GU_5oP>|s<P7gC_wi|#|}D_48axySOSepxcsLhfali92Y`kp=~IRG-jC;f<PrTnv*(osl_QrBfO3DT;@>^nNcJ?gIGdp&i^Fz~~c(=%rJh6+Z`~M>`y#6Po+6Md6@%1Tj@E9@Ud{*ftliVQDs7bu^w0{M<ns0*HBVL<7_)>pRD$m_ZC~MLZM!#>(0(ofC~5A-Uy<zL+c@WOZ`Uf-0e;j+2_gqx~$P4{!Vku!fOZ$7IK_>R|owj@k%>%(D3<jgijI2>1#DRx0;6o(S+)(TtA1+RRO7g!n(_(Br1ZWA}`0kOhJ9w72kxdH#oM<{bJa6Djse^L&E~3+Y{piv1=n?N?bIbLWnHy8@dfh7(4fu+}~DxOiw*)*Lm2&i2@*Ol@N<(-V|9U~-tDMyLVB{_?;n$_s{t;d}y^J#m+Uxs)wlZApjAZLYZO7!E))1E{gI^WH35XPsx=Y;LnUzqqKX82+BBF43_A+wE7YvP6DzqKs431bPy>U|U%ubY=Z8<7{fMxG_kgn}7<HASXuI)zX#}LuYf1<sYK2j32(?J~H2uof=ds7^2xHWdluZ=$6VSDBkotzr(UF_md-_YiLqVPhhBbAImJxc%yV~%`MDjuzn@lioT6J(fhlxP~uk_`eqPS0pWiRQiJlZVy<i@Y%_c{H4QnR2M-k2QfevPnY>dl+?${!uyNw|OoMjq=^AN$WSNcTV`vQmY=WCuTt+@Asn@HGLO-@<>!(PrpK5@QZtkLc(~U;3gh9@P7275TgBMJLbq1w2f+b=R=9bdbJ3jX(c8O1uF8A3UVm-+vrimEXXMs&APuMLwFkSoHe4docY9z7Am3AUy2}g!d>~)qr8PDusnoLZFsdxYve@D>;ex83iS(Wu*^4pMHY?-P^=iTo@@<?y&xtK>M$}$=9?8VUeNACVPwC9@jH%thrgrx}JoNBT^_jFSBv?Wxa)pVZi7<ZVUOy=h0hW=>LPO49No(27Tb{Z6ZehYF#U${~)AAib*kPomJI=W<a4xh5_xiXT0>tUf8-=0uWijsOo4^plx_liYIGzK{lr8k|u6My?y*q=$Mw9#B3JH~yo4%qG0m{X(rO0nxUQfh9Y9NvzE@>+0*wd*au#`2(>Kt73~J8g%KYde3&>`RZnKoJI=Z?isf@Dvj3o3ji!KV%X`ctsl>ChCZiA=h>a!#+9Dduqj<j6Q2zRhr|TP-2z7*V@Cs24mo>J)lQY3FwQKN8#=&S<oJrihZ3Hj~xemwzvr1vP;k!mFPcf%RY1L@O9YW9_~bG{PS^*cpQ1?w6edXvctq7G4V5)dqAC@F*r@*9%$65IRi~3Hrxe}WRm=bAcr&=o`&+>UrolOs0QIVhFf;hXb{ar2P@Y^J0KxLy2{*oji92<y`hp>2?22<88x8}!?$YJNGpCQ?kahOk}{wNJS8++M~bxIPS?dSee1!@Q+IIer;U6mG3j-+0A6r&@@Ip+EK)-*_^@Ddc$+DxlVcw#{TeU$edz|1wDQ48h8cYG9XK$QKtid6Y)|b8OQum2VK-_%f0Mqr93E#GBFc5G*Uq+*7@eoNh9xlTOT@EYC5K=CQZ?w28ky~rXWG+sJYf75q@z!#v4i`<x9EfW8?~d|Z(^S73sRLvFpqGOg`FeHQI!Pr?51y)WSjGJ4grGC#sb3%!5$8jetYujp|WW08BMxMUoKLgRvBW{lycTf=m{*uyBu@~5^tW7W(<nDrQ#3nf(P>|%7HWK3_e06+Y{osn3#kC+4+l&#%%^28D<(htwat1hk=3(ziJ(J&;!7DL*uAv!$XAF(M%IC5fg2NkcD&v#Pc70hmlOq3>~hrqP(GPdN!}Uc%2o8h2gZri-TH0cZCw2O-wG#C1y9?fXsjjo&*{qAZ-S%2a&S{4x{9SFZBoF31q*;U`!r9J{*Q&095f^QBUxX-3Lj-Y^iaDvcZ7Q&bs^<@p7E`#|3hOPe9?O_)&F|<SN-Dl)YdIf*zft2{n==AFB_}6npi^xv%mbj#lKB&7TY|!f3TZ1c~>AP)?_g+cGx$SLCaP-Bi3gFcAm1tX2h>lkAos<aIYqvPi4gLHE9q{zZ?HL{@d_Swf&t(B&MX0pek34fV3`ldJCsh%Ix6?jkokA%J~OY}0t-uY3b9|0>r|A{g|8SY5=SC0C!`md@;fG67yAaJOifbq|fYmt7T)7-prZW=dXd>5zJ%w9;c$4Ik%0{y6MaNisq^ePU!*{G}iUQ?2Nr$d|(8+xt+cXY@{Y)qPf=X}`esQDxnt)BvK$wb&GMC3=f<ei@JRo+`!QY9GHcf1K|}NAKy45jaLM^gs~Gi}?S-fSrblYa}ELYN=q%Soi?8OY%>mjzxU|YI*92H-ko=fbRjowN69Omb-Jm!TWz=1RQAPCVF?kNC8JBp7Z#(yX2QFaXCW*=5Ik{F&6MZX~d4re!)wosaTCYETM*Ijj6x06H?#4)oNfsjx&fgGvSnGnKQRKBAB5}CrH%B4jB)A{{5l0I>~XkOGl_NtLue1Jao#U?Y*|~YeUm&G+Y-vs9yCq-^2ll+jRo-3fY^lKJYPzYr*E!HjNS+$jsv@az+i1!t7PL+h!SCF>5?AL8oeM1!ndCmIQijM$7S<bmSXv!E2l%m<2U~xag334nUyGPAH&bb{kz6Q^Y+ekYA%X!aPRI?Ceci1&jo$p^W-Mln<lIL|u7C;~?Nr#BEdGIU^vzIh8T8RehsavjPANFWC@-ZZf6EwvQQvTq1kLjFcjCUCe4gna!BG7*xVT?{quP@q<Y=2#B12Y;%j`x0s@23}t?e)lv;S583eXW>F_}qBzSa1+g2l8*iiQFj?nQYQe}uQKBc4^wi)Y8O?kC(5y_R*MbdlL-}?LN$l9)u_<a$Ndaqq)F%o#W~eXV_`3rg!ZtH3${0LpBUEl@>}4k`<g)HWVa?fCG$VZ#kC_?0vWr6s_zPm?PGeb37x~~MPa{s|qO!OUzqHSptS20tLhoD4>hJNHUx1w}sfQO9JPMN$h2Dhz;{k^nucu^Bf`SO4;cZZ9a)4hJq;4=9Ma`e~%j7Q+59;vOqCBW!Y~Nz`9~Uw$mz;%yR@18G9xbv=5(Hk6(kgoPV>|H8=2MRYxhP`n0Y1bvQ)hk@HVn;)*DBI-;q#ApKMThJu+qnzvRuw%wv5=dgDFY8Ui?kXOKX?$jtE1>)H`hKgPRoP@FNBaZ}II9FT`xk=23v*pk=y{t`wp_Rk3Q?)=1zSC|#ZhvKXf7j3GpO%mE>gq&-&>_#FA(a#L35?4ueW#S@Djks_>q!{A(7uEQnd<*2rH>ah@r7^dSyN*-1z1N5lI{Db7P+HRj>^!vppmjCVk1d|;d<-EywUbaw%@Q;A)Tk4K2MgPVUtP2cmetiH1Zbv5RiT7a<9&6(~YhO*Ac1*B{<>NWr7sKSOQ?zjPY;EN!OJqingNsw1{U?Yzm~mJ_s{pgQUw{vhgD@6IZxaP`g-8mO(3oApQYAy~4e85XDe9cAz*5OvS|ps}Oj1#fdKL~-v#}fGXjvec5u?~QT056HRr(}-3Rt)Wt{0(|xr!!QB8RW^sedWX<TGEQaF>%cQJbE_b$vIIJS33L()l+t@Tg6RC1&1pSSl(>y*^&xy4$HMmh>QU<sFT9UEKVi0_<@U*R}t;F6B95%sJnvF&cg(7i_ZiZKWrh1nm|fyZ6X}Zq_dba(ll6?*~{MfFon!06!7ZExi9(MV44z6fB<@0t>B?DC;ORS0oIq%Q_*k&NzshSr53}W4xc$$?U{_Rap>Yhmo^}9+mf`E+nsrOfu;|=K5U!Zk~t`7Q-#=8SAykcDaWNve2=QqeEu{fA~St`N5~`=M*(4sg<#q)iMNV2cxIWU%q(Tu44#k>v6Mb$oNsI1;_2mzvF)!uI>i<bh(-^i$=M^Qw?F`(tv?sDrHcXMVQ4S+stUyb-Jeb2&_e?ab~5t3dPJ$7BW(5Z5>{^5E1Tk0@H661oSBHTS?;a*ap#|rFCJ`9VD+wMV|r8A15btrYNuQzOUKX$s(smax1{B6b(<c^%SO*u|4S8D5J>Pd6Hn@F3EhGO&Y!&tK(rT5Q2zhIKw8rqo%lk*ASY+x8A@1Lgu_y^*vYLbXZ{w>&x#Rd-H7$*#lp~ld78QvPBy<==dE&8!jjs?*z5WQtqu(6|zBHS80^eL@4BT9w{m$1T+P-q*?vZ2${i*U$z<$BUC`IlM)>WXPa#D=#XAA4R_X_p#dbPh8Q(fW8?u8RP%$8cIw*rI0-4F#}CCkM;D)hlH}EGbK9S91R4&r5-M%6rF7Y8Aw~W<yINfn4W6^1nbFt~^~3~7O*4B&^0hMY5{ACfZsQKllrI%??yaizJR6oZf>iMEDx~5i-M_Hw*7RX9;`kuFuLSBspgjSUec35WuP?h05JQLs1cG{Pu5yGpI`>tW+Nsgn)abDT+=Q<4U$FowTHVEw(L#7$vJKqQc15Yv1_1&zkVGDATU1{vQ3DSujAh@P{gk0c04!iFNFA#ZC`NQP_0>lgxsY_6BLvJPci>9E6>?`%T_6Ai8ItEH{i-uIMJIXG>?b#gyc%-e_(A}$!i+@&xK*{}^)lmmKL1O_h#=ECjz?U?3NP@1F$m0WQMUuM9|AZk`+p{<9O;~>e&|5rt25h+&-KN)T+`-3^uR)I3%wb>`ETz54^IK#=G9m&=4Q#0jG0k#<3knIpy4z5)zqT+$_OFn%~=*)PS&Z3&I?@HU5ypp1wtPYc|4@eT^~#@WmA=~6}umwMc?`SW^p=^O<9}(?^G+B*leZ7*qto@I}j8c3*62;R)J*ijRnS2;19r<5f-Jym;E6HD;T;gf(?G#LQCPoRy7h!#odoehqV(Qw=6`G?*IqEUMV)2K4N-rNSzapiyE=X{-DM&Z*#pj!@881+|Cep$i#kuW(*-w#j#OTbH7-6Umi1cH=?(KAB*MfNg~5HW#1C{69l}d19VY1q{6k;l~lsOl$!TQ5VJaB*NF`EyztfZXM>gS@Ld{#E044>7VlTEnVsX2@Kce9DoBPg*plI6n2}J8Jy^6mH4oLn6Pju9)GX!80oR@6p|w;ebRhXZVicLA6-A~BCu_M!(x7I~6@5cQ8LAr7TC`RI{=I?H>rcl$${zpTrMB*oQFj<k4rED`r)toC0i0v)aiFCF+tc4L^dEw<cRc|806+SBfSB1t;tQyx5M1p#g#Of??KE;xNR3!STL(=|nNncHzx8uus@S^xLH$-#z3pg54-Aj=Y<G`(rZWZ_cj;Dm`QS3}*TY*SNyuQX7|SV?q3pW6Aln>JP*Fv{LUKiW;#S+%QNbxurZk3(3&dgo5FzWh*&{}HCD9SrDDT*{kp752&QddSH-`ZDSja;`C4u8=0T3Hd8^w$V-tOX42y^e{+1-p9Guv<#=0s?_klQ9X`U;R{aeZQQVNqlwPQJO?N%&?&&}i%oqV`VWwtj@5f_}4mJqPxB2(RG@{6by#X+73d7v#cQ%+;K))Qjg^OQ4syxBjBt0=~I<&ZAj$8i(yvzZt9fC46a_IM7Od9oQn`Xd>a8CBV(21C-_&S}eV)p@5ThZ-Pb=c99B6n~J-pe=%$gYtG%E(*Xh8Wu*|a9WVvK+yF6lKpzl*EBMXf`VY_lDzX2wsxYunIMoN&VDkrQ7N|-`EcH&oPUx^OzF}cQe8H?`i=9bdcoHAE_Y^aH%`nhstIEd0w_?j!l!Xk)bn-`C3pbLt5o-xaG2baYv2q%N!Jt{ifS72deAvIFDPHxb@r7h*90o#IZ|q{BfpjWlD7pDyCF$AoavTxnlu&N6y<Ox|3(PagZ-jxbB1Z|SW)?xr$aKySzc2e#m9O82!Kh$Em-)B)NiYw)Zgz8>PUd>us4~R~Eq2;l9*if;=;`fzOa!b@uBGbQQy0g<a_kC2PFBkJ&y(&6WW*BnWH$kcJ|*}pbNdQ_)vAj9*Q%~>d}3~j^eJ_o=~u_)3d(0jmr@S-EAU0pm_!AyJHsgLS9CKTfnudLh{7Gi4#SxADwWLt725%V?6+-WlTgtUpzL)WAH~u>iXk8pW-&ln9^GTW6fv_<T<9BFwYLa=WE&qb4V{#QD!S884D#}ZKN(C{69gh1PJQrSkLrZ13JKFg5TW>SsUuTNneiAM*{dD=@-7->eD#Ib5S!4W+k9O~HAcmy#1VwUgFZ8;LI!pR5U6-6x%5jiA6U^h#WX;{4A@4R+8R<I_pFh0i)d#wk7fy0&I7IY&FzfHd_@~ffO?q7b=I%ClJErKkZ$;Ne)}|?XHiZ#=V{eLVZl3L60L4Rc>?&)?EqcJ6!7xyc&LYixGZGG6n!YxaOV@93K}G@1dwWjrFTNgqfW~N&Q#<%-}|wA9*4Kig%T_ooJNdqnnr*QFM5yqhOh&OUT))e(YdVOSu^oz*&v<KwrmkbCkmi8SWmOZ#Z6|@EF6Y6WU}JF<acIZC-O5%HM2BI@^y1{?p3!pZni)#0oOqcHP<%P->{7H))$Df(0LpTYurRg?pldN?~Q7C7x=UD%BB;=>e%uY@4_6_cDuG!2J)n$6)(BExGh3GB;uSgT}0a-DlbifL*X1>r?8#wWG6TaoNIQ>AB_Ug{dF+cNPnPssPk(;rQfnd1mjAF?eosmpy##yU8Lc8E`N|v^~B|(>_;TZhvb_VbY^vp+@|hlrhFghrxlcaV~|N#wFZi{v_|bX0%t%5b*;N`_yp_FdtBqz`sV5fL=t;~3TcLmM%-oEDzL1jYMGns2yg{mQ*73b4gz*UZVm<lNP6|J_l>&cr3r7w!a<oGt4x1_6HeG)M7uE^U)3Er2%}4o=#jSlb^O50(e5{KlY_px`WuQTK)Y6T>it*v1MhhPlp%-G=Xq9WWj}<n@`!whusSDWRHe*2|FJ)PrOeqCtA?=Zn29~DQ-zHF7vXsZ+6d1v!<Jv&^=&s?G2(I@YyklrEQQRI;XF574`jm=P8B69Lg2|-nXGHW@Zxy&xc)Q<>LZ#3TsDhR`)3B+5*cG?|Ccg6y^$);mvN|TH&}C^nR$`VE(%@*B3I;L8;+#}LSTMcHozkbpJhwj%~&30D=LtsM-PT)__NBzZW5IIXj}7|A~GlL5PNS--sCuC)xe?||A!i#oea=Yq5Y0z%F?hjEQ(QOA7BBHIwQx?Khjc0h#uv19$zU4jA=+lnYa32#`n&lCe)DXUeLg}+-(y%hmA~G_>S6R0ugxz9K{e33>&X5pIQ97g7zGvgv^6t?Y;n5au4cNCS=|H4N}q9t#Z=2d^|5iQ=WmPm>!7k^2=Lc^t^VtFO&E>=bad4gl-)&$TJOgs&E}-9j@a%yd#+LaC}Rdw+I!pjgJW#KzG5j;8KTol})aMQPm=TSW`<~SDSIJ&L$ccQo`LMTL$060wI~0sUJZd@l51Gn$JCrgG4b?A<*`?Vbjz!2w?&!_pa~%0_r+L&3@`FF~i0!*0r;LI*H|Soyt_Rt(M#bAm(I}^zo`atal=Cr&W<&11@z}@T>1<DP0X_$lYCrImMA9-yqFM{a_S1DU0JSoT1P>PN8PaPt&MSn`!M@=!VbqxooW|%B$+TsuhGBEq=Yhryu}=4e~39tU?{%9Yo7Ins{QL#sZoP3H=W5yVM%W@K1tCgoYI#%mcT99CV(amPL)~)CHr;z|EU?MoJY_Uhg~g;+1@^ouvddF-$4*Ww;{AJ$jIxd0t`5|JHb!mz=xG(f_+4vMoK26uCRHzHC!-hV>P}knr(Z`H1}h`=xF)u~jAcRMf52-nt+VwDp|L2Z;-U9C!fZFgMEDI-H^pp*?A25vWwfz~bO*F3pX(*k)Pmqdrkg7P>AAnkecN4nipqLc+rPLVyg&Z&MIbcdimRYky(S1E8P+CT3=w{!~{D^j(n&3gq^eVvRWtS2Rur^Ma@q%m!l9>}PMrO+xfV>*=#|R7hWr)M93hU)uFSAa?>O^ds~vNqON|RWzIuQCt{e$>wt*lF<;rF1CrP-Xd`YOncXghftdTF&oud9#HV&%nI^7LG>)h#pUNEW-XhR-VwHzq<YDA!|bA!e@c9ET-qS#0rAQ3f<+}`6`q#@M)jf{VSWZ$PRYO^u*1G!WW0TtxFvb3a+nvX_q+zTC5lrhI_*qS?L-Z+d$|6ongTe^bgH9Q1D%g0KB1n(;?%PiVw&MG3KOm_ISn{ZC7%cLWUZ1#T16G35TRApxx?{4cmfB!xa9F~gZH%o_NFU88pczYnJX)X(Dh!|DtPIre=`yc3^^JO%f8V24+Nyvw5=Ufn*-5br9(#qjd~M;Jkk4&@Y;uIQ@tK4H<?A0A}*qZ;X2!5c1H(RfGi2pk}Z57arrTV*^(Ng%uU3I2@YwO%9QKVtV+_e^&AtkLJrx#zve6i$0z+mNM`N<#pu|IYNud_xsSTRJz0PUTE8TwrhS%n8K-=wZHi_sKp0b)vyd@*k(<L3-9{aUsNayQGg4_*IL`Xyd;^ATGLMqHz;&`RRBN}q5GRYVCRSuB1|G2tJ>bhfYxvfDd8jKA0rgdw0DBP>nHQ{P*AQ$=7ll}cP)Hy$zrTV&S>7||$l31NeE}y=&q2Qi_*kz%U=+z>M>hw-eBnGUys0DO<QueB<^?|?(?r9&1hudMiIqbp1V{!UfMQe&OI?S(adyDgF%u<zJ`kAtITo_79fr%eRyRD#P_%buJ|Mj_O(;D|PNo@>7(0mU7KKfLaWIat7RTP2gTD!$oyA9X4B$U;W#+sNDX=JdRoTt*i1rw~e`D}Or3|Q_dYN@+s7l&e5VTzZ*)=OwHbFyfPNS0%oK=DD!XiVr%R&}jFUjhdQuE3AO$_ru!3zEUSKMt3&diJVM{6eF<5MP@yh|Y}WAbNVcO=1aC72BT^RixJ^I^6Q%`incoRNMo;TE2xK^Gne;R5i@vmu`fL0leq;yf`OzBCDNW|RE~P!Ooyn5uv!o)E`@oOzJ~(wlaQ+R|=oS-<6YkkoJlNw7-BmS4vp24l^N;l1j!rzcK;)`YwaZ`M1@cK^ls3&Osc>1IL}_*NO<F=$O1QVnhEQT$`9lRPs2dWiR{-ceJ1Zi*S=KW4m;R>CU&&m;jU#^H=4ONsK3YG#ZDj3~8@?m4QP2+90#=uxHmkklV!qcpM~pp)sNM*dU>kH}3&CVrbRtRvx@Qr@+T)l}kMQSnYR`!cawRmE(ReqJoxv1z~V$U)y7`=x=xtyx7De0**!A*L``p>?sl%_wgo|00EaQL-Fe&f*vNaN<}BoAuFU6o3YEy_qo3q)qqF2KRF}8A3KXIZ(Sc;FfxZMwv~WL%)%_VOu0h8k6B!(WjX+l_M<!hS$7GC9Xkf2`>2^o+?&dm+v6|8?oWn_rmJ#CFuZ(kRDp$&*pLrZ|ni*s*fY&GpK|81^qj7;OimIahLU5?ba+3bj2Vpd(#Q_m0%9`x@^-2!f-$f3xhh(6i)+1Jv%4aUJ<P6F<5Uk%k1VFnm7C;MjX5QJ(~&m_+~zquONm2M+HoRndV8UsRha{G@-~6_{hjLk_B08WLvNfGu&GqqdHnj+9}Kv<(oNklDxvmYr+HpaJQ>N!2CAOl-f#MhhZ<v;P4Q7al}8C1|7Mp#aLlj=jFP+)s>y%GKNY4Hlc1K*Y=T0AQbUecTNLLD|FL|K`8aHB*d>L_?Vq{qHbwGS}OOiISc?Z>RT*($)UQD83KC_?{#A2K)FpBgj?z{>^^y&D6)*d>qKERNPP<h{lUu}7SABj6gWVZJctE{DUoaj0MQC;dnm1v1CpSQ;A|sBK&8IC7^oqHxs<wlF(tt1Hmm+%JL=mf1UNaVb|Gezh}cUP^|ik`)=ElQHp1L-t`FpXPZ+_@J_PUvaE`pN#WHY+Z@`RI0<Cfyj(SB6AIvly-@~7ppspRV_fUK!<m2e;k%_=rqEE^A$98ejqMQzlZgG7=l#m}3Luu!8vd>ZcrkeNID{z1qjuja=Df#`CR?GUdx-ysAD@vG86GGe3$)UsIW+h(2wP3)w?<4E09Q_i+^jqK8CA{7wo2`C6OoyHI`j>8FeDx1jxk8X1^55!C$Azuk8`hgQ{wYzM#n<O&RJMMfbxooB;fHwz>R`j9BaAulRmmARo&obq2;-2^>pkEBbjHqe`wCl<fsk_L|6&!ul~0Ao38g$*)p+4NTh;U2wp+&*!>xK)nSUh97WkUI-PGpy8v(TwQbbM66X>$foc2F=Qi-s|=PNA*Pcd|cfn;rY4GYhmr6P9e)=1z+Pu_SFSXp&PF~(Wp30Y|~kb@N+rbhmV-Jzi&h^M8Jn11ox=u&n#nnbx)`aP4O(uhoEgVB9eR%A1-I=um6272recoG7@V3~g_QMiHzur+O)opOj?MM8=W-JTqWTkbr05?$quH*rU3L%GI-Xq#*rnK?)Op$Hjf|N7^7bgAk?=00Hf2xnB~FH||p1u7ExAot`Gu|y@XM}+(|_l<rffftWkXz!T2=O(f`Z9}bL++eL2of{9X@~evlxI@FaRODq0o`ZrU2KE8Le%{P~?PduZBBb-u6?}vP#Gr>&#43YPK!iELij#PywRSwOs4sy`ylk`soF4#s_)KcF+j>Il)Z&wcf9HNP<pa_El1tb<5R4cl=3z?8lJO^aN>ak?<TFSDxIc83a$*6f-(J<PXBLNZLfmO;6kW2eO+G>)noZ`jcu?Pe3Pn-smbqQ2b7)3^D-{i*01A0Pi0`Mdl9?VQ74Cx~{p5dqbJ5g|bp(|~cWp*me0{?nil9StkHC^B;jfn1zzm2TGz-+BC>Eg{Bm7$KfhS8Md(T2Jvfh9~7}Olu-hzcKaGW*Vg@P8_UNi-(VH~qVT{Rxlv4<up*XxI1BT)R{@g@CK90<bd&I71KK*bjT`okMgy>%GzYyRwtoo~!CZGGKhFGyAo3Q#299DWfGS~;Pe1U0gBHp>`|F6m~Z{R94MN=H6jFIm5+^8~d;#W0Pem`1`<tk;(*ZEd{f0VSP^<;6ji6#>-+L6!DMs*BuZPe0@Y`w5C-9cZ{WF>|VEg)byq1;eBxK>MD|sAHc_pX2n+;w$LeF7%_z?rwG4+=J+TH3ZG8ja8SrOG);CZ?`H>PKt1vhA&EifFIsgM8DQ93jI@?L>q~i<4O7!qx;i7&O`Nw`F-I9-=?P{emTL6tBhQ`uBw2~kY4^mDG!KIy+}P=us#UoqU28k-UeCDJg^D*sL5yyKZcNUEbPZEJYcBSDom3EEjs;2DDKQrb<MHz4dB`t+}uIzB6?C20z|hORN{oDO)>85rS=4D*=JIY`{o+p5m^UoCWpUc0{9LTX75(@Fb#TmjpN$M6n{Je`R{@8Z2`{k^fScEMpmqFZhLmiDCiG+WhC|1xhV1zC3O7Pg4sN3Un#3{{t=7JQlv!+yuwcf;Y4$<_8j3^5St?d1Q381k{R5?;j3ZA_D%Vp-0h@L_Z39VN7Oo!f6=p?Ko7u2JlUvkfga9tb2K1CjBeDO6X)cyQE4JMq$fHjpQ6i9yUW1u`m4@`m^SlgU>jl2sDV7kAoRcCC7X?$f67a0!qHahCo&bXLCcXqXZ_t<g7n3nAi_)3AJEfpj&e9ynPNG+PheUKxVi@#bz|T5dT(Nu@jd;t19+fl7S1<*$z3lMWbHCzovHdDOxf)QsW0n7;3Y`Z>L-0}CWF{c8>urZ+!+6VoH2hZ_&MV`!EX$m90_L`rzUybkyymxw2;xP%kca4uBdC?yxEiOk4v6*_kE~_9by%iNbx$A$dJkYxiQMlF~^nnT2|s^0)zb@12y!j+FiQ8-TVa8)p-OHN0;RoK*p9PG;Ip#YFTwEgZDufQu)k`QbKs?%q{5tGuW)=|I-6xa5I|%e#0D(6B>MrAxbR@8yynvIB^C@8^98np<wOue|DM-e|S(nMdXvmPOgSBxzrGkL|dwH>8FyNVv#4&ZlG)_FOpXGbL)xDbiLsZOyWu9;1s?S9LBqa2N8-0AaIM`6udCD*dSU4SNpb^x4w1*+~KJ!ZzpO)G!c=)gCNVTr=y{(Mx8ozO_A85B~RCou$Tvy-S$^5%%C_HuGN5L`Eo|Cz$W1V0Z*-0^F?_B!`_!?X4`rTSufNa1{in7Qx=fIVohCONL#Jdx@$DQmpQK#H!E4;6ATq2BAkh}7ZuVOxSP8FNjB#!qm+{_tn;Dv1-ezJkh~Q?KD#-ia&%2V$>({be8VgZ!$Ll8hy6XaU<Mh0gRY5$P+^&gohZ*S(v!2Nhkvw9)_nO>@O4`$-JqQ#8K)3~V1Qh%Bv$vuog<gh)Vf8|aOV5YI$H<I!Prn2M|0+PSR;FTdl4&8ax<QV13X;?i1vUOYci`mkPxK4_El8G@Qle<=&?Y^5iMfQ%#<~2xUFwy*c9-oeNmL0#oH0<9@@e^$`*_Dibg7IX2k)Z+3k?DrT|PRNiwr`ubj%c?u0dBONdK}cZ?!xYR~)9o59CBR3h_BEA9{v1@ZbshuO@5HyLJgxKcRS<`Z%v$c4}hP_rsfGs77~H?d4SFy5F99ELTMR0<g%Z>nw6aDB2p^^!C`^T1`sa^0orG(|<oXcV>Q_iO#S4|Is<WZG7=yvN;@+~U}YH01=w7+FLZiOKdxiZ5eJUH^_xdgIqX{zR{<k(e#9uei}z(Bc5jM9R0DAu~pl%hZxNztIb<EN?f175&5OMi79_Kplt+yO-SmvgOD%>>JC=2oRA%lX;XXuSV%u<jh2BQ#?6SP=**ztUN>1fgn0Mt2?AL7D-_R_`fw>!tX3+>UZHxYPH#jy*z6SIS__R;|SG99yF3#qOiaIOP6d8+MABrSm!-Kos2_62qiiJLOShUV~QIDN38}EPEViCGx27jf~RStDwL4esb=vu7Z5V=k(w3-cKlQ@7z;^3Q4WjpQAj{|_y`3z#LE-$rR0M>&VOjAMHuQ?0dmY@(XCE@(kU<yyF|0V<dE0FCJu-`Ljib_STsVZrU3>qLo5T~(I_>sXRpaPAUr!eseFUgPx|fxcZ`OPt*J9IabSE+R9VH>PJl{Wtro1@r#eTou_`+3BPAUq4o2rB%B?OECMPN!V6ozWI|y$=oGlgZpd>o{d}WLFh5u~}8@{swt#<;w6)u0%`zae}GMHdmn0p(h%mE=-vSLHeEWkd+1#mp$uI^jU*;n$JMe<={v;yD?@!y05g^F)^2;LWsofs8-r<mO#3nU1u<&*rzm;QE9KcJzIBMR4Odm%Eg0Jso2V$tEm5Q$xk(|9-rEd1GlLZa|FfymHJ(9GaKp_c%rwvP2J<F`cKDq_@4lLXW)0#uj#B2-Rmi^X>+I={eOu&1!o7yG-aM+VdS^H2#Dk<wvmpP3jFha+9h?p3O^Klh$!34zlzfhcj@z$b?#+D;FLARt4KtS9807l^V1>p-nK9CpYQ^ch4c2$2m^pmo!#!aw)8#kDmZd3~8IuD=>7--&E`BdM36o{j|sQZ6X|EI7a*iKI7DbcTEb0WjZu_)2pKwu^UsqxmL1#7mGQF7}I9Jzh@GGZ4~6D(jI7(x77)hk4IC`Pm_{0RpjvawUDuRs`~yrC}$M1wCa<r;od#P`P9)DZS|pD7~f*P1naeuKzpu7fokU%jZKvlPln4(uQ4bHPX|he&@#5SZOOIBH8?mRoJ%hs^?D>W}58}1kYhX40DBeu#rDaCIYwvjym>{Xoz0!Fnr4JDB<`C@CZ{lu8tZr!J~8Jbd>vqll08DL;+a5=OwCPQuvIU{<x@RR_DhHt;*KmHWeBRCMs589d83TZu~H;z>PNQjgfHGWrqXU;x-@b7U=^V#$#kw+<UK45BLZ)Rw3^p&$U7D5N|yzJ0=VOCmi4XTN*l~KYnCtN#5{g1{1@12%aABqje-}KG}G$U4)3Oq9QcH`2$SBQv7Tn`@Rm{+wuJyysYUJ+(2!oJo-Ss0+>Fs6Y1FMkAP#rkiIW$KMyip7X21%{g5?W*$)7)4p=Y;ZA!24xDgqTyV6$E;6k3HNUZkqA0ZkFg>BpBZaLkieAX6O%E9(r|BMDpFl!}`cDu`Za1___#73ic*;sI3ZS^ketGekqqer{G7nv%`G4xa1uKv<N;>OYTm#79t>z})#+)+3j<ZOqGP^3;kQ~>HQsn}j(j{ikJhu)<Tq2?fNO>82qhy+$1<tYf*3G3QL{`~3f_j7n^)P5Gf@~fZMNL}dXs#hcPq0BJ(+D$md_A$&mT(-BO9guQQ)cW^shMrmFkm9CR9NtJoIXOB&S}d&89y$dYKVJRf1y~O$QAVCt0vK<I#S^pj(E(^X6H2jGe1m@s4G_DX9|8NFTlXk|P85~<SmwiG!w>QaFo85BKWOdeJ#~gRNLidr)>C^^poj`@QAq9;bFwjWYXZ522%N<&D?k@B^AU&mZZx9le~>3`T~XE+Jox~!1?eX`4+A5}qVsJ-r&veTnSZ9(wz>*58JBQ`j}<DoluW0v4tIMZOh`ZO<4CBn2oo}isEM+>vFXIl)^YZ=sZEl1ieVz*D#t--CA+_im+obaO?U?YEW{FBgOvhImMiWGj=h~1-foJQ2k&o2AEQ9OrDZb>@VD3_6Vj21EGJsPZS?mq9<YXl$R$lCnVa@KcMvXI1%wP#&?irtIkAtNJE)IaCXM8D*(}tz0@I}f{B*<n4j-wH5B$_nI~(y}W~Mk?EP>2krY%`F&j|a6CK9b!hH(}$2@q`@`Y69UO*I6M51>eA_41RfEHMeLJEWPmfGy@$e!I4Pz2@NePNbJ@X1PJ8$my1}wS9G4<|YvuA=cNs+WC;m#SA$wL)I*{tH8ue-ckN$k#nKfRMfU0Ls7>+6JBxY;ZyJ@^Z2syw^7+Lga&fjspdj;W=d~(yqfu!G%L~1fLuCk>Y%g7{k!}OjwebRDw<gxkj?Y2=PHV6DxJ&Pjw(`Hx%0b3f_0CPS~;U1Z`FTr__ciA-w-pO$8XQUb_#DK6O*dXKQ+&-d&<S6($yk{NT8k!HpoMnp#nnKNv>u=_y*L!rbl49$r^IhoRJX-h#KU_p65$(S{SCiVZ(^#TSIIzMTtN7ua`u9-d-~VLdP7%lB>+H=MWLCf)AQ4M2{_qPfmKgg)9E;#m46aYKA!<@(!~&T|-l61mr8vV;B`;+SYn<ZH-CUI4^>Ed;px%p(lWBh3RP@eC>~f^EBp<O)oq!{A9h0`a{?a7*7Twe(=fnGMQ~_W7*u6hyq#PTlKweW|zrzGf!~Ga99?7r${9-Zbnn5VbtjyN~+WyD)K|AzlSJl^5BK15sLL%TM6aj(S9$vX|tt;G6jYeo+(=LrvtGfYi!Pb%%QKu&x_Z#su_4LM8Xm+M8wz$V#F5_nXonNocSySu;mC{LFJs~|C74@k-3_c4rDD~EDil#CEIZha;OFU{8Opzthv{t%2KIq3t*urH7gtO!E~p9;|&8`()w1Bl@E3@kRk`5UR7r4<3JrI9;ehrCgVx0Q(`5iLwzqD4@n$RKEMAF(^|TH8Z?hClj2p06o4O7g?9zZ6%ThX(x8QLl*BwWnUfBIG{B=g2C5ZB;fh1zfj<t}GQqg`5v%YVJkhrFvEO48sG8>N@|-!3>A7F^B}?YU352@`&5Zz(4U+{sAvq(QOY8ks(gKNgoj=``^=WzQJMn!PP>=EO=}L;$j;c9N9-da6ewv0QhmSW>k)i(ZahW3VZg7$0-l2QN(}4uHHb<7R&0QLhm{B8ZEgXd*OLj!4$uaXk4IW=(iiJA9lekJ`zF=yzaAU~DmKi=Fu&|{Sh7H5*S?5X0$~8mhi<=)A5&7{w_HA2a8MnGwFeGFO4{4Nl9Rz(5^`8-pETfbcrAYZf^$vgD2F%zdf*0FwP{*5vA0<_@dgbq!q$gG#OhEcS;=rmeCDqNwsQGU6Z<&>ai>la87G0C6^POj*u7|`grQ)QrLnKs7JBLW;h$>Y#t`%(mvFR(LVhIY&YNs!P<(;5A-bD&av#liNTsmlHhr$qm`sDnRHRdGZkN*LMs2JPonK5(7Qk&05cy)NBQsQ}n%3$;XbgKW&GgEDJwkkU(it)eMpD?zGzSeb?vfhX!m@So5_^e)usS8YBx9E~#7~1xN@%r<pHod)o$>V)|C|60=5Flt$E17~cmU&g&g9Q#6YDp92#f&`yGKW`GT2bi{k<{B`>UL*|B8D=dque-4P2-^A6$=w-Gc53y`6v%+xM%7qP$rf45!NPLsCmvu?4yZB3w9P3Xb^-V?>0?|qKP#e1;%LGRU9#D5`lBm883`4{2LG1HiZZsPd2(zjkcH+Ej}X)O)ql}$Y)51CJhU_TLrnJaD;w>l&Lj(9fm#KI$Jz*q>)Y!<TjGEuE{4*he-0zUJ#6xhf)aFVIPBO>Rg97y<^HwRIn&09FnbA!pMjpIBc*&Cz%U6$mY0k#2P?sJA^jC3W@l3_WkqQU(AYypupz(*_Vu4gkYQ@GKh5M9fsrOd#e-O?Hx*ns{7%0BG*OCrDC#wnxAsfBysw3)N&S^$7qLv%oROUN#<aM%Y(S!Z=}4xoM``N5BQ1);YD#8$%Ke{H4vcjMg2`KL)#ZNc172x#nz*nt%Mf-^&p{yOjU6ziNBzs>2djABQGq93qOJOhBpi3bm($znet~0|I9m^g!_8&jGm70xp$v=E?MoLDt1eF5E3em2%i4y^uqZEQ$9eE^pLSw7i3DI_>Eu?6NfxlXrj2lTsf7enyGTLA<Gz%_l>NV!w76qb)y9Rng9%uG{>2==6xeDZS-)dB_{T5d9Vrc>Or8&u*fkDNE9&JE0n=SLB06%i8`HaWbqWWxXy*Wo!4xt8uT%CRALk6;4F7AvtcqvR3Hklc;B@#mE6V<sk_sXL;?=Mz7LYd&WLu3&eVW}{D<hr%!(hpD21KRQ(O`=@IA)7q_InI;)l97Zv?b7%u)el%J>nW=HwR;ApV>|aP^_vQp#MLwyX%pCZ@k5rSC+da~01^L;V#xyFoJ9LPnPp6=SD1Nt7qD{-R5*T7f(o4;B(gGCV`=eV_wW;fvr3eHe1wQg~U|#}1do3CN9BkT`0ShLv~=x{9lhr62ugC<86#)ki8}D6#+${M(&!&l~E4eD&{U6C?MaoI$GW{b0-FV++lN%dXQ70(-X5*9>B*&(o4Im=90e#+&CPfU~YT5%iIa^PxLzsT-mMjNbyK*#tPB_~3l#;z_d<Scs@K=Tl>8K77DAK-;b}u?H|25Y;?@y|Q<kuN-sU-o02%C4DJ$us89+d0NHtgcp(B0QCHNq?tKAp>B4-F#>jkmu`s^VM(~=cLC8Q-_p@;-ek=!fC?b2vPa49qRj~3z}1HUVRE4<ENzsUccH4#*(YEYKLC{oP)dfbjCxB7x~z1CS=kI@S<gI<NR$^`ZfHdlSjT)tkbep)N#B1^SI!|5PdJ{B&>_eJsM%Y{LnmcR;_X8;hA!Mx$U-p-e}1Qwxu7Ti=)4k)=~XA6u%Gz)cHU!_?Gkb8Cg&#5Jabmy(kb^$G|39RDZ%1_qk@<kWgXe@xh1~w0JENVRT2)A?yDZ06iV<r*pQ8=OvYKc3?*1brkb)fM@tMHpw-~Ad&9!VrYgFA66~dmSGU^O<Z7s!JrVDQhrdAkFj4!npMhT9E`nHuMPGE}uLUXaWoKp==HVO<WQ9w(EEjbFS!D0%#}!t*X42$C`7gL^=%Z5JreJgvq$ijg+5eTed`|g*Bx<4Lgwt6vA2)qEni~g^<@eg#2ZYQ~@|7P*%nSmtC^YEj*tHu~pclbo&E6fjV%1`3Q7gXeP5v0~?1@hb-4Jm-*EE&Z?M<al;EhBv6xwbO&OW$EKc6PYfY|uhI_x3H$_YEbA3{IjZ5()=d4BuDCYO27-S`LU`nU`2bL?GPU1^)6UYhJlnKDtGnV_`zn0la8{_(geV>zppv_aLUOTJhw4mzGx6GE2U=kCjNIzkuFlCB)AmH3syz97g=kCvjy5uCClUPd?t$Q6NMBqPlSryY`~JQDzfQil|9qDZwh1Zb4aEM$@)-Mkh*W!d+N1z7!@qe@E|V4Vl6aXSDNA&y~ElVRyM7ZCR%iT+Tz!{u?rCiI8{!QiN-`{H{fZ59ai0_Kh5<W18IJP?86x|z^U2P+P!L1$SDV@8^~ltEx8QrtcP`a^^aE+BK;01N<}36LPH!>ZF{7AZ$mKe=jVIk{QPFf}}j?C#!~;HD(ABW41GrQkrp0K5Ra0FTy`+$mEE=W(K>QNc2c%C&u`btpU66-7^H<9j-O?Cq@)!Nj-#Xb77IWeEaF6sVxy=>6wOI^jf$<Iy|}H#JZ*N&b<9ZC7Ki(i$zrGRk=Ej4m&gR9^XSais3Iy{SLS^Q4hcCg4U_Iv3qwX&*)Jv9RO{S9e%pRy|i`icCEU>#QSvpkN^sDHM{<MIF0KNUkTFwse-NniqRY436z9vs_;r?nj~RCw1m!o=XFC1Kab_JU-Zph=hiLz`gb>rDe-v^S(}D+V<Ld-5o>0F;;gPqIseMBEo=y!jd>pfG$#81z5la77!2{d*0a7ipp@ZiHj`t@*5bS7UUi%=goVcx`lFBXFrQP#fQ}4<y;iS7qKXebyHb)Unf5uN~yt`$u;lF_bIP4xgj3h@3v`$Ev0mR!Nae8Z{-?<df4G~DU>u<a+G2n>{UhKjQ<ZinaY%=HFma7ODYP@7_#{s@${;~6(?uRHHO17DN6@AVq44|cL9$Z`<>A{UbIeMI!Pi>Y+)*~NoU2w<6~h`Yni8;!?V{Zi&V}RQID>3GWP6+4Uuer`qTh_IVIjIH7y`$BS+7BN<DoXpm8CF_TA}Ty`RdiHZzfc6Cs&)FIN;}_#P(b<z>*l_?qjQD#%gv?w7OVqKJ|vj)%HW-)w(Z?f`)rQkQ&4A#WY^>}S~Jo1i!Yh1?MK^)AdsnT2t<W^YqVwL6>M?X?)ChHai)4bXv3hxC;+fn@2YogJI^wpow$`!oGap`c}&Gcv4=#6-fTW1J5%VY;tAQ*M!_>y&2qxvDF;@1t*8d*{9-`Cms7M=#>;juyqIT>f0~+9^ZtC&lvXJ4l=$EYViA7O+&pT;Z*<S|~r&Ho}8b3H>Rh*1`^ySLN%A9aGOwm_4sfpH;p)tevqW=FB)m5RujL(zmR&ZvSW2Qr2lCzQ(sYZA`0GF+y!<=bio*UvKR7ojNP)!xFCe#*Y`%8I9|x#CdyhK#~A+FaQ`BB9Vu~;b=e{4udq74`e|H&<YYn$->o`NQ}oQnnD>zoH0fjKrjR&nl=DQR{##Hh0J3$gs6L8z+{IJ20bEB+kU47hme5h!4VlkM1~9L6<HOazWqyIgVutBLsyhQ={=-fIp?v$oF@ux^WZ-qr65(1pzUs{@XH9d;bR0EFOP|9>1O7J_Ud=q4fUIe5p$=ynIg8(<mR`@umSjs-p)~Of*0-b_uDQ+!i2|Q40~n2@luvkwN6}CnI}sjg9$jON$MVto48Vv6q!}@(F^^WW?(yHK)OtF;FpHRd9JtEIm#!80xy!a#Pv?7rsFWniy@B6{KrmS!F@e2yDq~xg=+~O&jb)AjeYzFLe<Ih7PLBsvMw<Q>l}})*9?rwdh^z(F~{pNQxkJzU7*Y%viES!16R{15?o;iS-7@9q7Y9DOrf|;XJ;*hJh{n9InAgoS4B*y!o{;9WnX;$i;Us;vDN|aqh-!-R$Bwn)hi@vl#eTe`a}EcBf^IQaXle`(e$`LYcs-(GT01PBg3|OP*ww`LNkybAf7(HRTDnKb!<0TBv(3>)^r}!vtnN5jYL_bz|HNmRMu0!Qe}Kg2n(b?{)aa9-?kM0GV*CgrJpO!Drf_W8Fc50K~%`|m4zHxSha5-_yd!)oZK#jH{4tQ)yN()u3Te0On2%P-j=<XY8SO_aNntAHF*~mxCgqDOy?v9qG$#0-zTgoF+(^A$2uH=mx5R^_d@J(3pjMM^MDhY3<0aLAz$O)5xv3V|0W<!h(3Dev^P(J<&YnfpYObsE?0sr`(}evfwHrTouwEN6~72Ra*P0)-9#5ZKASvkwJ+=L-zI$LvQJixohB$O<k(Njj0M%1)(gar25W2=Yjz)W(;`(IS#<emm2f}0sQEp7V&%ARo3s-KTB$5c^#P34LbST?yr7p>jR2>b0z$H8+J;Ps9Mz>AEw~RN7dM`H!cY|(>tA%hgpl3_tL=`wQ8Br{@Luta0MY_-P6K;NHH-H;8bL#hu!y7q!;o6SAE(FoDSrIE*OZ!272emXi7l+fie~Zt7n=^$V5Xf6tbx9z8>)7vQR_UUmM+O79n;z|ba?2CWRY~K>4{dM)jY+dPd}!zJb`{mE6g+YYaJO{43_@4iDHf^kH;2*N*YN@=Y;W8U3S1n6HDYxZCaQmCNYVjG<J2Cz36J^jK_|NgW;T+R^W_g=ryQ{F4g8PULLfFkMeb@G6x0BrtRaHz{w0hRlWL!j}o}0c&xEmmjlXhoF%lt(g%?Bz|>A@Xw56D)y=y8Ef6Z9u2xP95*z#SZ4d@R;^&!M49tKlXTxtJ4I_p_;3IFs{9#Z&5)SB0^h-i@ujWZT{dVZVFWjgjiV$c{4w(G<Mpy!$`cBeDX2G@XnU!({9j-HLj(7Ezelesq6^j+YXM<GWo0#E@_8w^?%ZYRA%6+y?`Qtkn5lUro!?kYPTm7l2kt(vp6D#8{6bU)siv@H_W%7Orm?6{;vsX9(wn$$NCuasN<9U3m2V?9qoIOYJzK3FifcDYUh}M1;7LHsBBo2DjonhQYJjg0>5)7yiR+36a*S%t)B$A!|-h<w(k(XO4oOJk4=2aV$Lp??P4~!9{uoYBwsCWvS(@zGRakrzT;c9L~w^xz)XnF89xCVvK1#lD)S<~rJqHBmZ4xScD*;)g;Wg~4p-U0?1$R;SN4A7QMsY<6k+{3a;d;C>bsup=vx<mY!!+HPx9})0@dP{EvJaFB*LCl)a((4%>BT0RoROjm8h_Mwt)#LpX#@PSf%%ek!qHqv>G%?rOX_j>l%7k5Hwlgc@jW(7@KoWkxX+SNT{&9%2sC?<0ddj5N<h-Qy&zH=1jV+iEU>v$Y0i}O4r*OVc$vgb>&f8zd3tp@FMuK!MM+rWRxiUFN3^)e+v9t$E0o%{S)}GTKiX()T5m$kx^H3y~XWEbEoj44jMs2;QG9$pOCSc=)<-sJf1I`p;JJgx?2<~~PJREn0PkEdo9a!$AVk83aYp?!PyK#d@2qh7NFBT8b6_5>Z)y&eTKZeMpRJ?9v6ooc<d+iWW{@Ps83@hh}&KrmPvR$WKyi`NX5CnO#ia9+pifDd;ZG92hr8d01KR>A#L{YsCxF>-)$Yn>E;@v7y=xZ`ZkRnl5+LTZ*Lih7_ArQuv1(__Vf4TYxJWQ{_fX%HFfiv1^sugpcfQXt9Ur&hFUIPlSu=sT@BFv*2lZsiyf{+#7`u@b8V~n*P!$Io=6F9gh1`&3`JmG*E3-4{<TlFOw*2Q`s{=&02T76^uZx9fsFG_d@idq|(pGkc&<nvC;^J~ADWCxRY*U^l?(9!FSQqjW(1wXlx+wqgqe(%0eRp5FR9di>@$z`wCE{^S*hcT;YQ5dr=-Ozl$Aqswl2|L>RLY?L*+9rUZ)k^}ZSQ2&60ks?9zg$ws@?6GTC5Y<gB*bHz{m+7_Bc~|iLTmsS>-dpQm16@PxGrh?nJg=~Cp7s<T;^FE>kbQi_E8pW0B6y+WWfrzjBoTQm+P)iZtdH-lgom}9l&66nMCtHxTTYWdCRExyH!%lkWdM3FKza~qL8nYAXZ{j8iYX;Lh1RpHaaz>9e7P*&J9rWMIw~=cPj~-t`FfXQo`riB2Aq+$opdr$&2>4Glq+4MQFw^@x>d4GkqaVEKf)5xHM-{G68}Pi5^RrAnBP<C@u;OvPmD5QE1@^m{Q1_oyS$?_r*2~V%*nH>pZ5gxcjR)(apOc&+_ZBn(Ob(G!TjAi7i+2z3qOkLK^NW7|3Zp#!$JejO*;$Cedb%Jv!|-$XGO7pEXZ)OE9F!yq^}EuLF1AG!<U(WRvau1q)K)`~mS9b1B9v^lmy;6X;#8O;Kqve>AR|zmr3kzxk(kt*|;(*3RE<#4HiNEbKrL<Ilk@R0B-rFHk6%KZZ$_Fpppc&vDcnlxi+5kVxA|x9T<*!w2|T2=K`hZv3F|OF4nd3Y6F<o~>^rl)4Qw?F{jbh#CkwTwU{BfFn^$q|p^TotWM_aO7Cci>|js<)QgSF46>}!9yLI@mw>A&kSX#w`+4cM~}&A<QLKq-AHMvFJ=v9qRZ#>e0*Jv-aDW`Y9IPqYSOJXDG1Ya&g5E?U&K}HW((zwj5Nd*f?SKP1oa`QR=xueoj_~BYyWmCuR2PUszsqwb$|_}E<Ee!ea2%}%BkemMxYiu`Qbj+@J)mvEg#&Jf>Cn=K|vL16Ytl&MT{y9Wz5KihaH}8u;g&>2#rH5d=p~g&DgM_aa*X-SacJcj^9Q24R+2O(J_m{CAI}J{o&+72RV8<uE*}=en!?g#}ql)zMr7dmm%lWHOCP;XzBCYp%wGT<ecR4-DLt}$MGaIs`R#Km;3-4xKLrgk<y`vl_ZjdOPQo+V<|}52EsJH!(~a{Ep{raKzCEvvb1q0+p1fpI720#KoWq7lF2_CuzVnSs&ivBUs2Nqp1YV>42VmxSol+`fq}5ASolq$MP>2d77@g8?lH>5*SiDaxByklWK(43V%h-yRXBPdY4*NarcITNXIB%!*Py%7&zBstU(py~B;{;LwdR3J!3{m>n%KXvK!X7uk*nd3ftlFi<*=3Qalc8`eaw))ew25;)sn5AyZ#<#SP?MMVfK~v^UVqF7ChG~WKMWARQz~Fh;r`layFw@ir3qaB*h|~>+#F<bS%MG2^0`UHSjC2*o1}Jw+?=~pryl;mCjOQ^PYs&nK}(J)~Q@O0^bcov?u5`ls)!=T*k6+53wy8V+Ob&eM|lZQhMj&r5?^YKCikN3D8A&053)0Y-LafGu=@?NuJ-^Tz#e>R7ubv*E%TPqSBxTi3U5_xa>V0f@9<M1MZ4*KW`SHRRHx$P|~#BTgLv~?||AC%=26;DV}4h>O5t>nGNP*9A}daR8kG*Cq1NBX&Ct0G>%Ds)6VlrwevprD7lD>!5mSwIP>4$g}xfRa0e>tyow4|{TFQbI5e6%PT$>E=3F7H>5~Bveha3;59am^QOY}RfitnE8_qRwiXbF*U<}MoFgqSdf@_Vzf)Ja`b}r4xkJ|;2_e4umpIN~S6(<rQM>a!*rPN4Tb9*yiFYUs3lBm_6%+E-3TK<+Ng>Ee`;mVE*halcW6Fq<pcm79$$1GKDGjpGj5uv3rqBjw1MiY!C#c-ZSoyVMF`u$)^a8danYV7$%3Munc%-yzZz3v1zp%{Y*&0;splMS(`$SmI8#XtEV-Ek}$mY6RHU$YVNVTYTDYgT9zrh9c{n}$rY2(-Hac%!`Y#$&Bhp4wqnn2NL()Esd4{K3uu;bzx3)y&B#%V@_lW%tZ2EX|+Vy^bk}pf|`-=+4ijw$?|DyP3zc0i9A$LUZAUW-hpo?EMi07#7Oip6+dmw$Fn;566{qqKj&19e{yP__VAHtTh}>;4Eyx$ip#|HYGg;(=<_D_I(p_`y4TT#1%X{2r*6j57}7$(7gsTDL!V~#$ohCjo%#1`r!_Wx#B}+iQO`=MWXeJKM=B$Q%@h3>g&4{u+J0(9U}LI<9Oa*lxjL8hLOTYV&oMN8A*VWCOyR@EMaLPII5r`yQqp0bFm+05U%0l{=*@?w(cIm%~DVhpI$K;rmCsDdC!<6$hcaQRy!zS18xd;;&q5bE=(~#yR~Gd7#vLS;pBlT>T4VqsW>#W^&NCcXB6S*wI16x6$uaNSy5etb26_-NPm!E&Ij~1XZCAOEj<ozjAyQ*#wVOOmCCv=5>g_<9mFZ5SmyM-Ccr|4!OB3`VmP3b4WQ%(r-qX*L$YxWSef5rx<4&9X<e26%iqC~HYUy4LTJn2_BQpHlDvC?P{A9$dvid(dMJ&mlRfUN+RcaKyY4p87o!4e=ugYlB>5NoFlAxp8``u<Mxfwe%=;`(O)w)RDSn;(WB)|+L~a&11Z$#D|95gez#bQ-MagX7#qmaeMf6=|Tj$}ZOUAL%u7JJcEF6H{AxCDj77%f+Q8tjf=5EtUft@MN(U!6@$jW)YTaKh&el2|+ynMcq#peZ`dh)S^ba&j6V^z?UcbB+~qb7x#=qwyjdNnB;N_)B~!|bY-q%xo$s4Ftd!|8fkQ6UrRLS*id5Q}$zs~+8aYsZ^G=oDvbLI8@9IZb#kNvpUN=|czTs0&)Huaux!rvtmt06m1Y(t|TKwxyoTbq}^U+)IbH2dEqN^se2xjvz{h7A2+`9wH{d)-{x#V$I^D_N6IjK9t2MUm=QU&eW1ELlV)46jL(1B}G$`jRGWaha=@1Tfqe1XcJ*sz)_5BVnz_nT4v-0@!5W8$u^d(o(?|~I@saJFe8GYXZ-skkC9vQO*h(%REHDmbD;26Ro^jU@Sv-5FP{qlR05-lwnGP1G>g(d-w7n2@Ca{mmpTDW8lJ&U;kaO%8?%dk6LtDy8Zyw8dsK~kgay`HlAA>al19z$_Kfl4(bHyY@#>|gT|<JZm!XuYQ4E6lnd&W1J4s)ss>;(=xmemrZ}PO!IL9L>3+uUvOaD$%`Vruf`teXkfvm`u=|}P-3BI7#<*BHXaj*&F$WoTWhdLklSjyUwIM|y;f{}EE?C9=+)R>w+{d4f6D3H#jA05p`on9qRgD=Eqn-+^`T#9ZrmB=-A*4z#AzgX7GIf5C=H#FkjknZB^*aa)fHzub(B;Z=F(Ns=l8jE?%QEs=E+|q%i-+{t`<3_){u!+y|A0!Iqs#jwA0iZrLd|ac5wahljO4mdg&?B@WLBTr75w{p;OGQ4nf^!<um~-c7Ki5lg9(-ne%`y^>G%nsEYyB!QN`5L+s}Mh~BUsWMD3DDf-31<oh|-5nY_#s5pUl9foFq|(X0Hm>k$1`9H(U*CWB|TK<BUASXz`4nlFK?`Qi@%N$W*_q$PbK2$k=6VJf2+{(CBbfQ3n}k3nDC-ATFj!g*EE#s_E6`18aUwx%Vxcg0bT6<#7-33Mbz|@febCY#GK)%&^$}*TD1$7K<L@5cW^*w^V!ZJBm5tY`W-G2L+q0+RKhm^2RFN!=>eT6)Df)y715q#QPXaMz<1b#nGUd=x~j$(&b$+>RiEcOb%ZE>q0&Me>+sbeFpTAlDvpyYqX^S;V&c_gb);wSk^N!ixK02SKbe2m92aWMRp1>0KL<FXFzwc!(|{?Q$*n*LyuqmD_sd+#ruC9;+hS4O9JsmB)U4p&!SPG-c`_>S$C0R=y#D1H<t=RYt<-K#tX>r_2(wht!_5J;p`jh1$->WvP|(Ea}4_@bW&%EX|qaT)qMU6&EKnSNf{=SDe2crb1F>aP>7+=3l8joph{zTvbEgS0X&}9^G42`$V%@5CYy)<NP8O$T#&HCtf@F$m)zaba1YL4$P)HK^P|d{8DA)oJ3kN>5m!gB4;kwT)GQZkAa<CYEy_)Jm~_U3=lf|oLMHa35TgK!v#J|G7MthV<A##ZKP8|^7@R0vO9p9`U1o_1!G&6VI81mo@)yIi&mjta5xJ&O%`eMihvEnXSXqD%`i&tPknhQ7AH#W6OEN5yM>~MUVSLWw_qpM#6vNek=ES^3ps0u(0&<Q+OpxU9J8G8-xej0}8k9M6OW1!v#F>K!ad*Of@j>l9b1dcf(jfe=$AymS_W|py=@`d$hMFAi<+mOrAS9fY1NuFP#O8Dp`X^F-T+3vT{J&}h56_>P^;<p$<ih&Fk$28wEJ~HQ6d{9hyP%Ox@3jh#9=u#jCh!(C9f4Q#1;^DKOs2l@lp&*LbhFxY{mLEnTN7rHKk2Y2p)DfDm;(pqY-$d`p6SyADo*H92UmI~4dxt;ipwntpJoQ7yDBzLqVC+{i5hkau7ey;S(xKj6K~(S9M=Hlsz8+Gc(r8X<X+eBTgPgf9bVASE}<fgq^7L$<)|vhp7rszIa`HWNmJ!krk)wIx$80payx*CD^!zD=jwTGeBh2vX4pYhjXvLnT7$o>XVjg6&^K8}!J|m*eCg)oJ8`vqLX)9TUKSLj<}3Tzj&vK-Ir<x%5WpI@PQlj>aw(OUOYe$C)l4QPV3C{RYfO6s{z#eAFYU<SfB=FqEKngg3DebEk|iuC>WrUwlx8-ln;PvJaA@`k!Uw4y4gLasGq;)S_|!I*pi%%7!%~$H9FD5|DQm4w8AFf3ujGciIkZ|rc_bUk4xOHCzz#h1i_Hizmj7h8gnCPBDArYJ_K7CBJhc$sF#!quVtL5jN8#SgcXn#t1jCx|_y!?^)h<h#Mv`{l+nKS45Lu(y+B5rROi+x?H*KssPa%Zckx2%E$}h6{2FM)-U)&YAM8%^Wy6x25+bZO{SRucmjd9S>ab*S=`Z0vpAhg8IejCrREbguZDW-&$(*G=P|M6_j=}Ca9hCVrHd20a~WTE9m6G8q)=spsv%kLE>Z0l<3x(D6KRib^C5QUA>_$P2M8)Si5nC3p0pbt*pGkiGZN|SD`yP$F~5K;~;AmB_^a!cNm)z#-9MYtRbg9C~pB~&89x?FYvJnrVXpG-C>wW&~s_?F@;qSNnmD4o=>a{20_1-Y{QIrdR{u>Cv}WG8X6GA;FbKH1aGmX(AdMPSx<M+JRv1XVo~@@RfN1=|rZD8*HZ4wFNwA&UY%f@WUny8sB_zmtFyOfe{!Ne*LKjz$F!kadmFBUvb+J#^io5JY9>=HkvOFVWg=l_zF+>Lb$ujQE6r#FSpOvOy?Yrq0_Ms9$WCj1O^6(>iL9bYNb~NhsRKDt<(lsZ7Mgp?dDHylRsia4C;Mdfz7?`CQY8EJANrG5QbD3ll+el_Bm<L-eAc9U7svq#t07aTHJBc=^!9z3f)C%ZWy!amnT>!N_cpJ-2w{YHfR$D&A$F{NyP>Ae5RKP_2_9%n-*C)>aLhy$SKqCP2uz^HR<L7!t+7noyhB$Wp>qE@6Gkp(-Y?3J_Nf;T~{Z6-Ph@>uXNSHl$)}pRwo2LX}#<bB0hrmpTJo0pmF#8_X9Pyw1Gkeu>ZsDEocy(U4;%7e8w$6~XbA>aZfY=C{b(j_P&9vkhWQb(!7cZAJ7KR3De*NP|V-p_F`|09fM`Xy!KxFn*{5=T5KF^?(u{qoG)*3Rq)de5P*e1}90r_M5V#um(Y@nbTSX${x<eF)$AWbl@sd8+)1Neu3L8b>)9926%WWAUVsvKuj~6Fj_65a;lJ4i_uoZC!@c41*Zhrgr_s$^w+QT$hT*Y7M#?1;%_c@BsAgzUhd{s!@%GR;Nz|`B9Tz6)auSJ16Jj&<*sZ@bMDq~jMtvn0Z4yxdg!K~kl3bt@gf(Ef}Cly{ejfta{PX<T)(X-Eq(yHf=l=09deU^aNOR;Dry$5NB8R^ibE~5*X_b-rgu!6BxBi2)ytFWV{M<%?(1|u2zOgtnkNBR3l_^54P7jj|1+yr@o)?UWqmLlEcr7Us>yY<c=$st2S5#*b&%6^k%V_v!L(2}ApL)!d^`CiWh6DogFLTv@`s~pL6TD$Xm{UE@jp?T%{FkkGw|df5=8jnRmKzV?W)w|<w;iJaE4z(Z5#Dgp#}fOR<#fz*S%-t2fqYHB?T=n^E*fS<TE@{?-21!i?|bTbMPI&#9=zS9Q0nh_myO|*+i=gRn(%4B#<^5lC0WJG8&4Iuq5psnBjcG>mzCGp`XywL)oHiJt`_Y6&T@R-l)sA2^#9QLJVo!qq6%UrhVi&52E(Um_tp`Zc%g=4%{DD7UxN-@!~36UafuGVcvrg&{D)YR@|dBD50kqex?EU0gbJDZJq>@YqbEm&NLQ9amEBGrO_>$w?k=XnIwzJtf`YRs!w!YgqGCx$lk<>3}(a$jNz7xmDd6${o^P<w!%nSdR!{%4~2TAhxd0-^(yv+q4eE#DIhNl@?AUlm$)}x<h<ZG<8})>fC-lzx{}Tg4X)JvSz(k5J$WFcIo4Y5Ansov=vXdr4lzD-{tV?Pr<PU(NKtkiS8CGX(ftP?q4d@ObCDg#9jJgGpI+Jz(5i|q1j9SFek)pVa{pR~=0MMLNz?qin8cu)%muA<t0kL#2|%!U&p`$N*u4A~B95V(xeh5|B1u)GQRFJU<A$hrf5~WEnc(~#lUbE{l5yIOaxV~6%Jv0OieMgN^J~w3KyK2wnBaHD$9yqvXXK})?~AzxU{~I7roBzrF9P9AhAk{{$fYlH8SrwnW+8Ya8_09jSjkVAzIQTGplW`MX2+n3mIv;C3Wa8+XL*P(j!$fACSfDy5c+ZyL!6|o-xiM2u`w^#j_FQl=Nw8mpl3S{7eYVKAG{7N@m4|0Te+WdAf`Md|79y@U-V`nIKJfABLJueNxhh)L_mZ8UUOMG!2F^g&QC{C<<Y)TO)os%D0pf}Gq8GR9J{<#aea+`erz0eEe%oQi-j~hpL{KP<#1ez&7~E`_F;?Sc>)Lof<!ulRl<yd(uQq8K^XYpcm{_mSTqG{W<BCK6oUY#sRq0T3{p+InSp+A_*0ihuF@&X08|heP*_K?ojEhbJXCoaNT#}!qH&q$hRt6rAZdxb7(Pr$-l<}yhU?9bKS4a;ZU}5)1mU(BXBzxX3ATWOCG6-eCc%=%vIn+!1A};_Aqjg81Xd?SaA$p9%IeiohPgQSR_f`EnIze{R>O*Do?wX%iXrxfZ+cZ8I4D!h!E<iLNae@EXM}e9EU*E|c_53%{!SnlP!T4*aLfxRSWOI2lF>%;I=GN9bouLdB<7||qkQausKtmswPkm>FMZd@#z7C-<C8Q>Hb+xV#+8*YhEghG8RO4iskdRMpq-S<dP6t)sz25+s77W}-8Dh2KRm^mRWd04_5-Eo><S1F0Bi2x478qT2%y>gw&djs?G>#8>a_|WXfai#nA_asl-?9|l2V}E`NnL!CEg<8@nVk+i7ZdrMFdINmV%IMM|hYG*Su!kh@fUoC|GUbfs6Su>w9|S<!TxDGgB63CzN??%x-xqseBSJU;>0*3acGMt-0Ij7{0|4_>V_9_09M=%>H<z)GcBgCiM<MKDNgom)qb=Gg`ad5EL8`K=wvxgxcm?av(Vo2{e+|I@t0+5C~PdY^er<{Oxg0@&hzsr_;a*il}x-udCzt^c|3Y^upcM;+`n*;31Tb@|3z$P;4lRSXmP*bb%rbD*d<26JcLk@{2$(y+jjpmNN4juUGwJ$Bo4NC5F-%OcS13z0Fx$yCivS_&3M@QhsdeL`i|nAb7K7Y&3e8$QuQ3fSq<s#C1_`!o_|EGbVQ{>V;R8pH0)i=S=>%y{E8ifs>}5a?6^lxYOP1p_NnGUW3<g<us<?6F*?_)ZGqap28yobQshGmwe~PgA$ep3Y!8$hUwYEw1ek{h<XPyw*#wEIqB1#C*LLVE>QmHwNU;+Xt-K*?Kfa%)RD6DMV!#u^MM}>8>>(g?FcCw5}pBL1JMd6QUC@Xr9p!*oWOv&2sn3{ekN5f>^BPHDr2}}(3lbLq{*M&tfVv$+B*=Ghdzq_Z=y(HK(1ZmHu6}a-g%KNL5FhiUVTO%5Rp#AhU(<+@sQoL34f3}1lC*2#gyj*9PGeho~?-uLMhQ(&*Z}Uj23wWI|Kk4=}~^>lcdvOkJJ1?Vbq_qYD#>rsD>5X_7jE#Nlr2dVxZc2B2%E66}78NZm_nVL6cH&hC{c)XWCi54^O6db;-QsO}7iIgFALT28%U3k+cJ!F}`UNPs0fJ>lYN9T>dovL?SWcsc{IkM6oO+8PImY0FiuAd%zYRPcat?B5JH^#tAy`ffj-fwp^6lbqcF!t|8XIQ&XPAY(}4u3WOm(ee2QmjsQW6+f-p+<6WE9QJG=rH9Y?EsaZ)VFK+Aajy`jvuWe7#5YVf_EByK^HMkC_ier3L_JHCW?-o>K#H7^!<fiAm7npFS+2!+uP3ZqKW!D@HuVI-D-n_&eR6W+~S)|(F2w^lNF*ra~46qKLer6XWp?~LY2|t_D)ztv7D7fvQB4oQ^Ux_HygKEgLBm(^_{76;sT8tW46t_K10H>*TU?WNZlNC!&jm!mcOf)TsLKbVstv#iwfcduQX;*z~<4x``w!IB>4$PAIy?ftpWq2NS7>q+)&wPDbSy-7le2d@esd2vnT`2B1F4Nwju)}Q!%(ryzcP8C)xAVKMusFWo_VxWfC;_w34q^G~?@l}0lcd$Mi&zA@BzYn2neu;S<?ruPJ?RM6^h|2!0eLT)YcL|`iiyR%F{WUUBwO^|od$mUHX4hfHq-eP*!nr^RjXHab|obD)2LHh)UCBd;Y4a(PaRN%usR6}tDA2ZI}CNuY9^e_uVKnPgo`a3EX_JC?Ge-VhIAWQ%Wq1U)}HYXL^)-F!or(B8nT7eaqneO!Qf)DfjsnGtmi?#uLm);gcu{#b`S4*W~l|YZ8!!soNGZ75zY|_<$k0gSJyntN)yas(S#t|zzZDW4Va}iu|a`WEqUZ~fq@*CJXb7x<fv1QHIU(#CXdjqL5wxfp(-%u@n*v1G7!N+!k-7rSMoqY#!F$^omfLtD=iP4ked)+bGaf@=VF{eQMowWpBFdDB7kZq5skM+y4pzOWa|TKcUeBs4cuU{D6~4A3@uVA91AT4#DHKOKR5H_k=lCLM`kY#$X8(=?3E9CA^3g_k1&(U+;&|=#XCclF+uV?_{H|Zx8=f&Z8P3ty|8iYiESq=llAa>qo626US#VLc@?*#88+)I{&e#a1!7vm>)}d1X#!g!#iv?A6_4U-mwL?vx^xow^nWcU2PdAWE<rj2&@bIm&=Jj;T~E!}#}rHn345(HTntEmSUn~U_JrBiJOahQ&}5L%&h3uqb2449q@>SPHx_0LWa0InzD08{`1Su*L7+%8*SbtV@2@7^0+<i^r`~{p`&#HnhByYLxj8mOrM6P9Ln0{6tau>C_FQis211UXYURmwpkv>f|Jl>sZ5euMrPm$Ek(&oMSZQq^@ZPBVJBOr7^je~J2W*7lwFFwg8j)1>q!I{n`upG)%E!+A`VeNU_)BdhiR*5zx<lOzliHfgF}17kTPu{x@!4DyWT~;e-%>LgH~z=5J%rZSCR(7sHnk%AO3GM=57QK5)hDnYmd&gN7if3cnsf!%#0s71P=;3&m42H`+tOtT{;B$;<A_TWfwP7jB9I5KyCUKF`LD1o9x;e_v27bmx$>?l-{?-bs@m%T&F5Nz+*-*~cmBNk`pg|f`~up%pd(D+kVqXc%pryuW|#r}Ao;`8zu1%Q^baccCq$M$ZDkOzWJ5ZHFfs~zxE>4cjvA~xz@G@os+Nb8TS_TYq?I!5-M}4gpJ9fXGlN4*0uTZv0{wHQKx`i%wHRwb-v`rb>%EXI5rTi=0?T@S#gF~@eCV_+mJqWpYL?4S<W?K&^#LAyk+?)H>gdL9$8lV&N+BYV)z$_kFs8Aa29+9F`xQ{KSV|R#LY@yNoC7%3QFZt2zE$6Dj=Mm2$1MO=SrxQYQkDmcK}g!Vr4XOE*w+LuaJVp23daP4IF$ST#I2Z2sZ>f^JW@#zKaI1_%7RyVGo2KA3XX@R|2hcxe*a3g_$C{=KlfXD{m-}8l~Mg)wErVZ*|1~D>hq~S7s^Y+L<f5d&>&QYPFKYMEs!u;(Lma*XdGxU+UdW#^iN2FR870nJ;$fh3i1D~weRm{+)O4Rk0DoVPMe{SIO>p}Cqyh{gkVayuKjG^VAptAP`*WJ?OFMMTG9L%?k_DD9K+E#<BV@#TpVhCe*jqB)v*;;e5`Gw3L32!m(LBx7HZYn1YQ!v&{qr~IMop%fe{*8_3J~#hz~1(`R^YbK!Ae@5hDJ@no`l$vmpi$H((g5WiX)`1`sPc#>oiU=#Jh8)gD%i7-qPtkoeUd-BNoHz^2BA2CN%Y7#G9{P^d!KsR2O+aw9_qDnd|=ErSlA#)b(k9+a@biWD?xAp!=djSaZjuqryBl!6a%sA{kvgd9-UX|ANX<nn<_U8PX>Y4)U$OLd1ayD*bTA5tqU5?%P?(MlddD^_X+g~m*hLBE)wxTKI$OimY-6Q53_k`%4~qIJr|!wHmb1YTzDvFyZY+K12y*d8RU(eF!tuhpw}e35`5|1naNuBds#G`cKaq@Y<85R48TSg5LN-Ri$>NlDd?UDHsq*D=<Ji2H((xi5XSW-W&KX_p%_wu9d>EQMt;cC~29u$b{-NFs^-DJ9(g<3l<lgp|XXKi@_R>O6xeoQ^|EDWQB2jgmHHTHmE$>9abBy=yJy)A&_B{ao(7m*sj&aP$IILu<yYPx|&|#<scUOsmgkTpi87N^-G1#-3Lbw+#B|Kh$K0?9{Xom0dGJyn9#g3EkV!tZsIU9($Wi>u-EU_32W|`SUr>2dVZZjz{S3S3(T2jJb(XW4DYgLq2C%@-_b<oIgt!D~uN{vc}HI&Jgvt?UF<(CEaK?G-i!&tJ_$cpKEOG+!<2J*B;Df(?0&^rt@!eSJ{0u##g!+wycxuFoRFOL8?;2ku3>Tf75l|g){oJ>AvMkF<b54S;6b@Lhs0^nVRbGxnd&{34xNy2wxUkLmHL`f=?xTslf+GGUuqJo^f;~6eU0$2!?_^DJbfOfppHy%S`230TS&@^mllE!`P{O!sl#kN16O}^Y+RBHHrvVEIY*1V#0;OD(@-Xy<B=2l&iry>${?&VgD7S0qp89>%A-yr8x~ZlfKIhrz9tI`}H%SP`XhnZjtKULC8GgUtrWqC#>J_dmt+YiwfQ=f<TwACR#p(^=3FYG7E@sUdQHD{`2_(rY^DExi@Ly<?fD1hb1J^d6Ly4_m(&cvn<O(CIie`&9ZnRW8$Lp3wGOc+p+U_nx{+2yx)|kNhpZ{K_`(wlx8L#$8#FNr=IDOTc4p+T6~Y$X51@fsS`~sb;;%==$F)C>MkfN=f2MA;{303>&;OrFB_>-D<%9n4bU`+0;cm=uT=5qbX}YZJ+mXVu8NfY1wH?<BhT5a{2IUW`FyK*wzzfZ|NDI6$Y;AQk5m8X?w1siosX4|&VQZ%7x7misfv$D)ssdlk5o7IQc^7Fmq}*_nGmYtLZphTDwPf_I()8spU<sQUpsy<AEt7HmYX@cq4-ky7>n_MP?0Dly+3BG%Q8{DdB)@T<YrE8hD(tv+wYva7<akh$GTX?Nz4fj@eAg%T$B%_?STsH5Cigu^ulPd;su--kg00RF(qz>+#O<ZvvxBW_o|`=yP}47^ZD~HRldvv=e(r)Fgg^cU}<0ihVj6DHPd~E5nX@uVqo;k)ozO=Ggov%ixv<L*@P#XGWP#=-IIG~%855KKU~|SM4}dbIMc_5iHf5X>WjN4#Uw0+`gY$C3eI_<7z0_xp3w`-4<3w)cs!g4HD;wuuq_W5yH&`hTLr;(>{;g~ul}~y2K;SCTYol`C<HtjFfo-*9o-$b<GDD~1!ry?9`VS)x!wyQfg{3^)}J`0io+ZecR2t2mep-pC-)=+5H5Pe1zRJfD;&_sgoEk|{cYEyVYL=@Uq4lI7W-(U=A1^qVp{E^4|sRHBjxREwpukR)yS=Rg``QU5|+>D@cDcichi+d;Z&8<l{&i4EJvqzp><PMT4W{uiH`dLfglY_SdhdeaUlt&wStjG%f6?Y46BjfF+Pq+=ztRz(NVr>=|7Gyk#xonS%)+A{r_C$!<w&jLXwo-p!({|1$JCFl3uC-HRh(PjZ&A>pGuAh>1&Xv%_-({`JP6uHonLqtewl~RG#*cy~{$C`z8Kg=KG6`&Q;R-TqUKo&waI3<Iqm^<Z^P9&#7<FQfpmO3S)%xH@EhqzduQjnsll8quZNR^YZ81e4}#Xl=e&5)ai5Vk%08+s^!pn&l%lLcc1gEZJOHb+X<acxy|X3{+8nCF!xM<+ZMe_ODB6ewRv;+rcydNHBn8ejZIN0ZIpt!(RZ$c8mUDj31gB8NgH8C4yMpd*Kw+5l?>ES>QvJB?|vjCA(61WkZ6*`q%==1Deh_X^(H#dN~ffxfJ8P3axMZY0cr@sKAKGq^nmxsZF+$o@zEby3ipwrfL`?scm_~7Gq(8-L&yw`&4Y*-VSr{tYxG9M2+7&{BSe0Rl@<AJitRJeVL<(Hd;1stdL%&K$NhMfCGSUvUmJ}=?#O}60S6oyaa}2@0P10%ff4f$@_zcay~}c;mps~&V%g@oJP@ISsKof1B_(J8qd)*08W2h3;dn3<3x;u+s2|j!2$ji?M6`e*BvIiM#6prd!i*s#Fff7<1_=Oj*{=;Dl(U{`i(I)3JUl)F?JjG1@Qz0lI>7Y7Cd1l@hfv}~zYt7ZUF8<<++`7K3PXz=Ruh%`K?$kMBZ=%U=2PR1_;!Jc<m7)`*7jSE&>;~#nJ-x8#Vb3mp9)8pUH6}32K?xoL_&8@;S=hZ#rJaAec$UUTG$A0V+$*jrs}l4m~_A`hzNA90xlp@n}|wd7({CMI;Ti}`T$1KD%}*rtrkP2x{#qogS6$ync4{pfv<rPz)K8h6=>|zbCI`UCg=bKSv50YyqMdLex`bIF=q7Rl#i>fxzvEPWIk@P!7n#AE6(k>A;d~=sy^@*@6(Kd))Wy)>Jbd3D)F!HF7kKTY(~BU14`k+4@4WkX$@!PcpvFBF(WUVf{MhV6Qw@<s<%VDEnj0|8&*+#-hwKKrPb{ek1LtowD=L}UBvwk6QCd%m3<1+1AlFG1W{suT9`iwr9Cw&tK(GBwnwAsU~n*I&0c#}HgZ~Uu8ev!3+=s5AR|zp><Y4&Qq-8<Ns7kgeUL}4OeYiiK1=6~hoZK##8K2cjSC+hs4@?1pE`|dz~ohUll$PkL2pTlMMu|ALrr?_AFnd)nrX+eitu@x)>;gzN+XJ{JEOqv;g|S3kf_HC0n^Snh<79b-msin$z&*6e0!G+J&I$4I0j-=jSx0vr^f1^&Sv|uy~XQ=yj;uXXNZ(ePz<yW>zG;G8svvRU)GRU+Ghfuqgb|QQSA3wxKi7jSO7e;yB1#QFtH{rVk=)Tk}^atK7b<!!k(_rjI$P3G2#JT1OPF((+#o=z(zxJ$zqomjRZGo=NH0A{R!W+xrDSp?JN~Eymdxq$Zy#s9Ul2@TLK1|iEiD@{r#?iAwkmP9+T*uDHww35B{)I9=J&vQ%8Z`tkit6x$*+B2BSXt?wh|pVq@RL_EMb4c~X}=&wZ^luYD-3NCOt(HCHTgdP!n2fm|$;qI9tuJVWydI>RIt%}#Lf^WoPY7n-b^I$1_eB>9{y=QXF_PTtQw40JMAz<?VvFNlT&thy7L;rLp~H}kT@T4|6JWW8PHB#)0hxG4`wo8!qxZxt8|gi1sw@<9=7Jf`<=%2@Isgo2`sLp8oVKWZQK8h?RIr-7#rC;g3INJ#OGyLt@@WVu)qqY0=Kb!W>gQo{8S#WKs~V>6LJr=zOYoQN^9@ON77zZYr-YoytYX7x8;AXm$+bzoW$+_n~4s33Zj2jL5k41zAj78+74?i?K9RLK&gX?s=LJ-S_#a7nWaHxmU#3*t{TU||4k4iT1i<0h4j$!#rkL8f`GjU;|BmVCoz_?16#wHn4Ijd*XP6SRXUCKz5S03unPzIX$kT@D{Ws**7$P_w|QGm)wLd?Gex{!U-oebugrJRvN1>;;)i8MYEEq68LnDa;k2OQdz9DS3K$L@0QiZWV??WRROIfQ&*hh_|XRQy!kv81xqaE1+`3_u4%%)vtx3iY@YJqDIf_lpc78#bq*xD6BK0I_&<#0|v4fWP7RX0!4h_vp&YuxCivhFFjM68~Wuyj`K_~e*+}7!Ygm`3&@mQakpHf^yRO&5Ncd_UKMksw5cG~QOFWVaige6yYfiH4BbIP3hETm@L$M50R`<B+V#)sT<{??j;Qlp=hiKBpt<Y+$*FN2!4okH_MJ1uv4j(-A+c$wp(~Y7p8PT{gJ|2%)oU0;hcPGg><uIGl3P?DQrIqNa)d$_TKbJIu2OgM{e>{`7Vv<;%7@_;NopncO<8CTK?ZP-k7t300;HNw?D01r;%dYf#Zwb3D00I~3>#Ty{a&@h$)a`Pq-xZ5B&$0F?ab2TKON<Ecbwtm&K7pocky-#&(KDDW`H)zs_WjSTIUhTG<e|P>oOvb4W`FF!HAD!z3l<>?mMXsckWuS3Gvenp3XYz;NN|5RsyE+7l_WNmXVs6%xt3QT-)|wg0}(%q1eZ#km#eLv+)BBDO4YP*42fu4B2p=dGR9sxnT;8Mb}OS{8u{ozPmf#c18*v7^LF&=+HA*=4832_WbnHS}VXaGEBKXt=^By!V<epBun|B@@u_=GCF|r#r#Jg%O4Uzn=V_404dHuYRg+&Tl-57-)9HhiXL*FjjbA8hnmR$l?bwBuqtmIki~HtfWjV&UwYS|3qn9<Jz!t{!iO?Xg9LVaAf|}%cGyoj9n;czByBoCQqCP1+qV7R9$G_f$9im1(2o#%i%2KgCW)Jh*@He@pS1vU@e6XL)$y^lI34G5$YQTk{oSIkvjHTN9iss(vKQD)Gx^}RHvqqN1@@l<RCCIThNDaS!33Id(a>DMgy}6b*7yuXsHS(5cO~bdyVg2>|5M{pp`hu$MMiXcOc_TP*1<CRXyfBO!~3hCy2|F0)aedTn$RrK;!=9dEC%L&&QN(PoDOM+0WD$|pzY=0;fuk%u;wc3gD3#xY(4a>?K{Cu#aB@?S{*Y1AOWTmn^Hv~7f^-zRd_((`Uc#1m23f<Bz7`=d6Sv9p?0T2CZHTWwnfjkygoxs^iKlvah;Y}$CpBpFd9mR$NDw5S`WGL_>%8ljQiuVPsn_&17U=%3rfEINf`XR2QHA6+Xzru8>=3^f3#U~pxUMug0+ra!TB4h$8OgSifM|h%Lcz6%E3Pk+qt+6g^K1RG7^KBFV^GU`!s!zCH+hQ<#T1mF0RdZEtzMZ;@X+(iuM2v>7jdeeH2P8Y}v^e`TGchO{yCHA+!dKV}r1D3=0A48g3kU;i9cU{Ij8`79rusu+4NrWNL9;z8hRi1kvt^o{!JhVuFvhud6G@vQ!3P=~D;7K#9HhKKcA6Q)$8%K-`X4;Z9Klnh)Gu;3i|@J;|nyenvgiz)TrMR!5umfOCrD>U=C^?IYR21Ku-UE?D-#KJ(PEVAhngIPrTM_(}~F$vH6lbY=@*jPyX70K7u^z3__8Fcy$)x`ZR(tuhES1-rG5;#(ynhihiOxG47xJoT4v1)4NG6|HcZV`0120hm0x=%upkN2=s7i|iTEvN$P9I7FJp*Ypo&(^LgqUHEV?l*-=4c)-be#A~Re_bd_}IE7UuAUYQz^nC83@6@0T9ve@DPUiQemX%zD1qiwbBVmKFyfSMV8aJvLPF%G#WP;#k4{&Ihj0>12_T26(U<>&?SRTtWwx#}-sIsqrhWxT8jJKqT%FZKt9g+e|qxjOc-0I%Fu{C-kY!;lRNvPqf`jpb(HQi2f5iku69;9!KcrQ(16<4C18fZw7)gK3iQhwZfjqOATY3ALgiy1(%OFpo&k!y{8op8&`uw&FnLH^CFRl_+&cDZT@jWhe05iG(AjmfXy<{X@+ZIaU%V&6V({&LK>QG~jX{SHfl3h;ha$A52g>&dZs$uYIjxdg!+?3d-PlHHTpHdXt{elv=vu-u0QxJJ^4f!Aiok$C<O>MlAmzVmE9hlmGbgCH!~D4%BdTqd}KDyyeowgyIgsQFNI71*n=$rm{=?;Hd@K@1aI;v@{+Q+GV}#bm$pCQO!D#Iyo-b0I@P2ZDOOXRrKvji%b5(>c1iuH1N9Ou<<0g;txb&Vhk@cr=<FSd<b#gn3scQ7A}Y)w^uYz!_qVN7~I(DFnkFI={ey11J_IM*%+UYjX1DAM^88hN_r@cuS4tYHyj=%`0yJs_WW-EZN;#qR+Gs_CTe-)-DSbol#nt->G`x1!^jQJFSR9bN%aADlU!ShWJuY-23x%ab*u^S2~G#h-T0_g7Pq}@}s}xmXMq0X2@WOPcvie8p-GXwS&SSML!KPf<IMQ*?Z!n=DRSmo^)p6#jRiQO9Y7mZjBuG8y+rmBoNFvPd7*dzeWK95XW6k;sM>O0a|{e_ythe_8C%DS)|$Wtc7?9<Ds9lN*2(0aVi1yCPq+13zUS=yIzE}X#fv{v42Hrp(>uSzGudk9-VbojFspdTo|D^PFw+WP#>d=vH~IAPEo%`awvHttKrJ(;o!UlP50hi6KLk=Xhm$i8hB>VRHDubTIu9O7TZpHZ#DpahIgk&#A@I;5UaVocRXA^drL)#MEr_&gmtdT-u(v=4%1)0E1v@I`Q^HI+@+`eKD5H@(oWqZl^>GPa2vfc)7<8s>A6MlrQ?xa&yFyCEF_tAkMHR(bOvsu?k8gD+g#^>sC+R7HyXKui3Wj)gSN2~;K{yB8s`wm%UjOi?1lka$6vQ1J9s`c0JlGA2~RnL>o#ed3E8Jo7+iI3+h9|?OI&3#N6OB3p|xxDaH6bLPKI%8o^R)MR+2{t?6`K%8r7t_(bAf4#7rtaB!c*0ynt%ENIn#1j7Y<!J%;g}w<up8IeXWzYJUTzgP9<*(ux-%la?2d$f25NAyP`-EYG&eo<==RFI*ZAj86TooB+%vIHj2bVN0@3+%?XgM);%cC<x9(l-L@Z?GF8?8Xl_%jLdedV?sxwDhLv`MeY)R@_WO}XiydJ!<Z({;ecqrR1rYeA&C|p!(KrJ$@%7PvlATUo)UsUsd50gdFVvLlj2iKeohJ69_7B5l$n;|aJJ#7Au!A|jBX|=)k9$Vj1P9TOMvZ<Xf-3i>>p8r(f31KssErt4oym^XRE+MClNS-3B@@&+|}wB5e285^xt-{*In>`-@Js7?!goQKAD0RxT_$BR?Ag~RV8hw;ZP38O_1#1?)NqIa^jp|7A}Ipc=+I4Bi3ZGqnbQp8bj9xuqe@B8z|Kc3MQuOFvULVTJe2GE}e$y84vJ=N-cNJq6=MgYn(n>5*nAMD|${%5Mh3NQb1mQX&`Jw1-jI$b~@$B-E-te6Syx6EByyZQd&MDELIom<N62~yH(@Hy=|_M=I`-e+~uB(DQt*{OLwPrL6TE)*At1%;wGQWg)LKsP*5_&D*8&fPAcd%v`|5f1F%ICsiLJd=p19rFg~KP-h!u24tzQtc25sq&*-hqpPie4Sh(Qm2Wk*01BA_~CvLK5!T|NYM7_agXlfUI{nTfc_;vfRS$N4;Ah5;Ua69j-`$pB2-iD>?4-V^v>km2<icg2%T_>6I=@PstPv4k>8XzoHlMpn%zUUxqIiRnG36FS_!SGOGO{=tW)G?(6z!fe<HyQCjYZ2dxG{ffJw67@9EK+#olrGwdRgO+|L7Zg>Az%B*TY20xTn!l*A@9}Ob$lCt*rG%;PgW-4NHahFX80$EFsyT%Q2nN&=Q+=47(sxTKfB^&Nl6`Bn*LyZG#|Ge<>$jqI=&BlzTtn0-ioo8ITrQoLP(ocZ`mUx#UpD0nCmAAC2hJ!*?6egHF#OzbS)zU%|mB^!tC4@|AUB2puZ`udoBnZWJe0bD^ms@qxlh{UUA}nb~r?L!fjB-P<x%j@gp)}8&EfoNRppik5E!Yad>OGC@~_Pra??~w4sh~6#%%l1nY2fBo-B?Y_hiF(=Zj8!-fq_l1E0(1Sj%&Xtj+BXfP&%F3w(C4JnT|4}GU(ps-|Zvk|**z(TmD3>qB(2}d=j2z`w_-o9HZ$r30zUW%q=yBGGYk)ZF8z*rdy{*tB@5lRMEkxX`6B4dI0iazFquERRgHFDj4p}7IHCKZ~XF@T4YQzFfSNf|KCV7=s+eTuVwvFok#f6oGFs#U5u8i;i9Wpb--54hWED6X%Cdz8Q7tSXQUe3AuWZF{_P+_+0WCcQ!@Gxo+^Yf2GQPGIwk23ZQKi_vLafD-F2jeOL#o4)h)a}NVMT85hZC%{F=vQpTF*e0|%qeLB1C&HXTW6j4_72{*k&}-cbEz+VH7^;^3gw?m(^^jD}XepO3q<VURpH_jB6S4HH!#ZBpG4!w~YCV%RU}lCkx6?+PKB%F`pR3Z?wF`Im?=zZeVq>KBa_|GQNZ^!|49{|CP1)nqmDp{G8nPf6qD#Hfoj=sPIYiMjgBxH;10s}8Z@CZtb5py!(YZH*+M*w1K1q&FKw^^J>d{xl3ar_&LKur2sULAJ>Td{T!H>aWNt|dcdumyIaDGb_hrmJKQI5RE=?F~MNY!1CY2flFx|^CoLR~f~7%?*${z*_>A4_S&xDwP7YBfqP02m(#F9W*{>ZdH#-^qzMkh(?7J3v*+XL}(MBFEdHkrZ)}{TH~^cy1Ta86s|0Y&@sygZ9`U=sIaXgqX7>#rn4Sry5TN132)#xEfa$&vu4~kdmC-XCj5}|Ep4g67g+vL}1xTv0~0lW|KO`Yza~jD|BK6LCd9*5Eh}9`u-mdJAVrEJuVp?g)Wd<U9_t$A81iFbWO)h`#gXsNE#P_-O@d=6|HhL1e<5cJ(su2ACXC*oWXu5bWp(Sit85Kdl8DlwmxD)N?9pg3>sMIR64OBL;rx+`OdC}>HRUa%MW!r1s53q(y>k+bJ5-QJ5(@@X2pNeT*1s-g&n|8op=U6TlN)x04c!KkMOn?Rf5?3NX1pLL5_4nukY(O#CmW-&aWejJ0ZdcZM7_QiK3!Ui0>a>p;QS`c&#J8LX;ay&fPH13P9KD&x+Aa-zG#<ZDIxgM6+&!bHJZq6o5-v@4N9!f#lAQz9(XRhOHNmqLVh<S~L{lY2{_;I$6lygld~7GL42*F>~^${c$hErlZBIu4@p!4o~2}GR|2WU#W^&%SLw$B@G%_iJysS;{3t^ZWe)R`!gL2%#BGuw1I`YVeKG=_$m{F)5@{R)PfN*Jv9)iyWpk3(P|OM!**<k(sUf+^w4|77>&KXV!8;r+w1}!Zmieds7+jdBz$@t@)tsniJa$Qb>nkBFB*8z)j|eFug07#eCd?3=nJt_iAqyccsvwSr!aYH(X2DEwRv7B*suamsbEgT2oEFuj};i##EQpOKBnsWH`RT<f>15%Bb&K-ne35gA`cA+h^A?ir9&0Sq5gqczC%=HIp6_JSJQ-f8NI$ZdvQXY`bu{<R&;EvO?FE6@Wi@c$hd~ah#DFfdr8$DKZd|nlPa8|dt(Lbua`Q_01^1h=-CrS(lj~ooGuw7vGHQkF+1_TL-X{46PuCkJv?OZW0|r`pw4)av~gHRS0(u}Xe;T>P{%%*G39Y&vr9{Q*-?#ZCHu>PcgdxG{cQcMEyyNI;iTn0ylW@*TVv>rJL~Op52r}pU1<Clq7p7oO2ll|GIzbZjHdLceRL)|AKZrrN)XF+(l-5M(MXIt+M@Y&=kmFR&oPijd~opYK&#Z{8Z)-*cc~>JuQXPnH^|a0{0m(KzbMzF*`BU#m*qkp4livqgN}iJfi6u<KFt4`k&oU(OE9s2lBXcpIsr!^_*A{|!uP?gATV)&T^RoB1)kkYydXcyFZj&>hD`Oun;&Ir*zg}J%=WKD$C>Ay-)6)Tt+}`7k&>cqH!PubT*T-1s;)%0H#I8g504@^-6F4SN(xC2|8fSNOP4m<{c}-c0Ry9{$(aeoItU6VM*oo{5GwoC2+{o}Q?B4q<{ch~^`4Oly%aIi6E;QFg5IlAyz^Dn0e4FTxOKikoLX(rs$nhMD1|V4CA_K%Fk_}Q70;~JAMdP0Bf|!lFGDu$B5K>{j05pvqsrgYHt2*^Rz;e_a7CwMjO!(4Tb*dCgq-ad0hPwt!GMDSr_j3Ur-ud>VaTEa`1<gT1Ud)BI0OIL6@_zcLnfrmFwi;-U*5!J`Q=KwvAXt9+}nW8CWjMqc6R48@p$9}58X{osf6akRM-C|@2r=2S&3SgQWWi=W2Ahs$R#!l1a5gfj#pYFikG(hGc89%R3|-J9#ZwO6wo|L?LZj$vtSepH^?=$8!$E;Xe<OQB57qzsZ5RAsmP{xK?IXB(B|8FL9rshXbxWoQ#$}CqO%O4U4uQ70wvvty!))AV#yIyHBm+bV1g&ucDK_5ctHeqfzn01E&uZa{b7Xex!W9qbb@#tN9$@@wW_<@`R`#}{G>M0+v;CjuFSxh+jX}z1<1J2{t*hX=N=*8y1>rgfuaQ1^`@nxb9*tXmgzGBK<$#-0g;L^Y8zrJ1Da<i(pY?n)Z3F-m#=O`v0mS$R9<+%ooiTLT++8}^=yenc#?SON2EG<GiL5AQ5Mk$b<R{rE*Mwv_jJ3#h;I+6DBwq9?3X39xP7$U`~1EcFpc&N^b1zt14GRNpiMqD)tut1$2%FH8!5<ABmM_u3Bi7TRlkGT8f$c-ozzZ+2CGGX|3mH$T2yEd2DRT0xU2G>4~5Qe(naw*e2p}GUi8fp?1_90q@;;UI0U%_c<F)0!t3qxJ={6Ljjq$jH*F3Yv{I*VXVEn*DN?D|d+<53S+g#VEb`$}I~l}r6RwP$SUzei>j>IYWS=)r%nCVGp({`-wE$<%M!NTAx}ypIjIyU@hO9cZCLsOG>n>>bv&vRc{psspYpd><=CRx;=>J)E0Z-6dZ4@iVGP-DBqLqJ!`zNUL^F%*P)b6bubK$wp1Uf($Fl2araI71}@)|glk-f2cDYcqWF%%q~>IFG8ct^f!S_vbPy)0nTc6bGQXG5zGLz9$tXzfD4LTphtilN^}4$_H?#HdLSUOQFJmc|Cz=YJL{_2d$&AE3D|zXH)mweYie%?8%9?={8Y3&5Dmu@-C=vP4iYdNpaFHQ@gVuQ6krh){t9TC)(jPzT!77?KKZtvVU5k&D0zGUPgqBppLA2s^uP0J6*vUw)B%BI=xQ`JnFYOuu~;3#l-+yInpL#Rk;MkG~kgqa>}F?CEiNC5*4sh~jZ8b!AMt!b%;@Td<#-LM-R3BFJYpNP;w6BBUjKOWP<Fy;9|SyG4lBC!dQ3UP$RGsWf%|P<i62GG$NNLI=ZP^IvuHfrQx=vMWb^P(5&m)-4?xl-gr<7}-21$0Z9VJc-sz;ji$b{ejQX4$?g+1(n?=3~SCK>s#ZwWG+b)pNcu2sC9<=GAXDv)Z?^@H15kG$o7Kcab~Vt|A00WNy{h-Ttdo5#glF3p6Jk-?pjZA>z|g*0e#r>o3As2sPJg|S(qMcejGD<gl6C=-a_k;(V_oKdOjW;x3FEJ_FP1s%>rFTLAJt<evu{?(7A=y6Ry7k5n(vI4w_3rL7-aK5-cQhr^PJ~SbXa`Sv?T!Z;qgu02GBKoPx)<GNO{xnsJ~q7#5^}%%&FORivF$3zPtkl8PO(T)$Lpq10RfUrhp;D@=(X>*cyGol^fyQA2^$l7g=QlEHrd!hv9ShDtDl*dhSXoRtG(SL;{}o{DD0H0s-C+kn+eNVJ9|*onnMn6qiXd@~~AeqO|!X5i4hbrucW&{Cv4T+KfkP(NiBy<%}zm!20s2q(q;O>h=!c{$g|X!CP;@@?*OgJ|cmC~w(ztMI{_Kb?`{H6)6%;TF!N#{ID|6!B)AeSdS9RTNXr@pDqw6!2|*WD*egQ;DK~-}cLYu$Q&HslUs_#GwGt05=t2T?qBp*-hw9$IFInKVq-(I2YXOya%C)AQR~EId}zJR(>etz>vs}N}`8+lD9qEhq-xKG*oHG5R1mi=rvXSDK}msE4&#BpIbRjtE`e>AS1ePr}FUb0A43?S2$gx#oCcI9KdQHV~f6#f{7KxAQdUC%N3<l^qB6?IT^+}lP3+5=MM%!dl>Opm~Q277ut^HpSaWSTKU;=>NL(M#fQ0JQjfC}&M(~$^7S6>64!I?8^X|9Pw}m)LCAxys0N?JV;1PbzmRM&8W99)pDT5VIDH1Zb3IguUEqkmtk_4#r)7);Z&j%fIBK?aar$Ed1e$d2^jkS#B9>RwvPH<q*L2M2R(HrXM@ImRPN?R(!qtkP)*O-sL0_>4kZT(Z?&Kgx!TX^~z5<wM@M1IH3|nRL#ZU^ClocjV6u{)h#h_v*zvA$)$I`j6nugIt_sbtha-Gzeokk*D9Z_5e@Z7mI^beYz#)XhVZ(v|09*_5w<H6CQgt{;fI3?4(I%F{ytdxeK6&<WFB_}x|h1il!<Xfd%%U_3ZS+z}@QBDK>+FV@<(fvEk)yx%MVdC-*wKQMyGCRV(Q||tOBi^2Ij@5xP7o5kB7}(LL4^g|v-|EEW@O@!d-vJ!7D-Hs{Fk0Od3~7Y2v&e{M+s08BZr`twD?G`(VWQ=y>yStke9J?&9>&WeJ~BE=-$gdkFE>Jvsz*MjID1Lut<3iQh3NSQu@hOC5_(S0Mpcj`h8;ZOqR7Leey$hS*|_MyWnvLf5~8!=CSXg-eBk0d%Q8qdJtA<Wg(Z;5za6PW5M*c}Tr-@QNN4~6Y`I%ChJ<?vHEL46WeKWkt*^s2uE|NLl^8qGK!ib1W}{rBvn>X>R~j^W_v`GJ^By_rC|Lg^M^nUEkr4RFvn#g4PD;PDd$k3v0SFbr!y@)yXYJD4suI5_x%fQ2Jl2R>R}k)RzL9sH5uz)&xnVX7*Ve?CmEhC9D})%B>5SnHk=Qx;PTlc{?IA+(aZZsYa`LZ3vQW(@OT0*;?ma!YCSM5vp2oGnDFSXPdw)i2=38Ls;X0Gzw^5&*3rvZ9S+5W--|FfJP}~DaftrddbL`mMua?oDYW#G4RI`*9%wzW=H;?L)=@~jbo5@~LF$FCz;QmO2vhfH98MuqRhMm>zspst*IW+u2<lxbRF8=yNNDA0fB0(w5c<^TJd;pv^r3M5sSZey#ms$l<5m9#e*$H>}cyo@UlOjAbp!a3dhId>v&{W80#@t4XYnYHzm^Z;AWr;ie#PD2VXsb0`-1a=P{0-(|GhqrdQGsuGj8Pav6Uo?x+U$B`X`>6ZTzmUggtj#RA7he>u8&KQ&b|iNcK7A>k|RV&Zb^3xp3}12mO!nC@Us?tJ2|Ee+IHR@iJlZQ4?O|f7(tH6n{;6XU2VhAit{E9by(u!=&1SBM{#Q4rrWvFRBFb3F#s`k>%7lh7mH>hOr7kc4qb>_9mvlM!b5Iz(?+?5L8#~2>1~`Ef1PL~vYgr5;x$dR`DFp}mq~cDaVSIzo&nq*g!W4;H9K3Oil%9>bFKyHFSnAs>|LA2Zvkx86D@i6`GV#4#N`_`zAkz;=)24&3=DNYXJRER7>FPy(6`bvlnKKSP7%ey03vIUq=W&z6ON9CWk@HpqA_9^47A3Q6D8A19g$X~6L#H~Dtdo$HzK`yVpaNs4H))5VG9;3RRRO148EWyiDxH!WdoWi`zqPAl9Q}e4Tw_#P;?787Fg2SD1<^C#10|DBo2^;x>8P^47K8+G?6Xv4LV)$YjYu@<)^_MH4mk0M-QwFMcvq}6P97#Oa@L_y4>U)u27w~wlHb3vgD6$jhFqZI@jR6m8(=u<_4A>;%*ex{=;*dsm)Kpg+t6!QAI_YEnwNFcGMEw5HiBpLb!;m&>nuxCpbqLrC8u#I{h5R>>V4BM{2G+87)gduMA<5K#!X(azV%96p$Z68Am;lj!I>!{;B6!SRmEZ0fO1%=fmVDUq*EDHi~&x1o~ET$1f!;^4j;^T#plHoPPFPh}gFf*7_3eWLVDdbE`r`079Q|J|D+nXz|c^@s(GR?vGp~2Qnh>*posrU*d{~EErmw0%{K{TbHr6Z1NO@VayemMXAgkyBV3P4R?Ihymu6d;t;zGmDhIH;OlIuua!9b+Qs-<=y9rzqhOrKPg5kPebjj+a%~3pZ9t&%1O7|pS-Cjj5Hn=~bbaY;OxyfmQ@nizgn5}?JF%<s*<DchX>}f#83)7OWC_{pp$<(SYk9DowE+k%D>-9o$&Yft{-;&?Wi%v(DlFU}5e<o|U#{5_yPp5M|L^0Pv@lQw#~3onAY+fG)}Kh~xeqX#dxmH&_wzm*5`IxMoNcKfGSPG@tU4<Eu%cjWz86kv?EAu@U{a0=bD!(TyD?XGl5pI<Bg`al8d=r<<e#pUFC?(?WG53m0Jxe9g>>JDc!9Jw1=k_paRHj6isX|tbbxZ1Bak*XKa^yW<pQ<y&zPnz5FUs#<BUZ80mDu@7wAwBq#|v;JR!zHU;A)Z6N7dv7Rbh$2vk;Chze@KbiL%sVS>WCSaIxB0v*81`?YOxa5Rqd-i!qC4Zi~isv(ZEUzD4|PsFLeu9v!Q+O*H+Uv;!XT<)YLkPC`o$*i(-$w@U{?{t6`qPq{#LNsfc&fxtw6jD}~=h|+-C)5jS03EZBo1kyd<dA*W?tcc%oc4XTt5tN|1U0)^$$IW&$AaZY&=7scJ?KQ8wm_G%8qRa%j?FtNP!Xd4=>NzMbpiekP>he&9k|h%)#k8tL-a8@%G9-KpXBVzepA28GUI*#;1-Nv0O7>n@ajO!qV__Wjsvd8<Ax|#SIc2}@b1@+yTAI-iBon0b)Nx@X#+Q$yk4jmd_GL#JB3|qZXsn|vnd!tLbRLA7y+C<b{yO=`2sv~`4hCx*Dy{6GnYsR$Qu-k;0p|7AqX;P(h~n=Qyu^bZQgx<5`4|lzWLY2DwUE#1LpuiX|wTdn#XXn(ZRk~(3HDs5&vpT(*5ulFKw(}-gG-Sz$+Uc8q|H|IU5%`#Zy5$C*GJ21RW`DMQ$J#XuK4^(Ea>-8*J;9Z%w;s=qn;r<*XD+jwT{<XH+3nSy7Cd=nsPcYRT)>gK`d5iMT2cvmH(3!|mraRN+m%3@Sfp=^O2IkA~Gf@g%sjZoeXZ0mku<lBer<z;8la5DXv95U<l{fxB5I58-~()v#(+D;1P$4n9Z|RN;V!A#WT4G_pFa84XUahI7oJ8)8>z5pNY}85GNouxEK}*6z&E(+}U-55W3c{bQ(i*W%QqqgLn48aPdBF=gQ0Vonh$P?(N=*&(M~??y#EuT{`PFqTnk^7veM)d0)10+-1PH&vc^9Yq!&XJ5A6USk{&?*4-n1ypa>*R|&!DA2y^a^xXN40rVA&HSYkHgEA|_$lo2vjmy6r`7ORrr?v`Ky89931|m*TqjeufqaaNEK)Fv&qj_(D#<d~i_od$I<mgFPDDPVbdCZg7o^@t?dJPC{y}@#rORPiNnX3y<%(bJvAqV(-xDI}%B_<PPRuEOx+{X4i%oO|N%uX&+C{`Nb}y@fy)FlxI<h#c^^J?dx-sZa(+#ESCjhhYlIQ!Nnbw9J($t80J&D`B8`VLj!*G4bXyFd#e$cfAnrH0^8@zrw1PO5cctRb<llwX|Ls=z%kbu*Z%V_v`;oG3Grw9-|e~0bAl5iU?ub_u<?6bP8T$Ov`JIUJLdTQtQF!QE#KQ;7ctd!zN7rMNRc_BXyMFl8l;oeVHAezp-kou1rc`hT%GqdyA2^%nEJ9<~i#)>Q%nQC|C45PO?RABfGNEp7|5|>tPJP3KBU>nej?I<8V{1iHk+i~NAzDrmC4FH-pe?oI*>q{=qC>-(f<Kc^l#hsa%jS|f34JrK0XgT8YRv&sg%_#ekf!p~bXq+FQ@e9U!j3?;Sng(BBP|YrJ6ECV&K`+yGXxckwShBR!iqEN8x`wr~#@vQUE?EBj$T^PJbSf;@kbr_f$F^{;hmx=w@3tC*(n6lZ#W$O!^>lxGx2Hb@z{Y7pY4`?~P>V{zp#ml)ty=ak(h|vNc*;+t8H#*9LnrLY=zb)J1{tA(MrEKai~lx`5M(KY4syy?Iu!BdUW0Ay9z(>SwvfAvQ)VBu!bM|GR3Z$U2G=lb7$H=b*pb}GNESN5uHxO3kgQ|#uoKW;&S{>^E8rv(i!M}KNj{G>`Kk=(>5MTr%I)F!67=t5s(yylpwUFZ>$aQ4!OE4>CVbhzy(Q{UhX3|e_{_+yv=6!>o1v1U8#I{U`Zi3ovV^LzT9GI0ozXYLo1+1&DOD9f&1Q|KfMSvwsV+8KjTz=t&g1#;h(!^${5CKFRbeA&e0vP|w&XW2Qs{l?D;8;6kOa>EZHQ+U?y{<hl$cqw_a=Lz!cjo<Vpt$n+a)r%YnNgoyC)Wu6R!@ubX*grf~v`Yw}`TUZF%NRG(&o~l|WxJB20A?{fSV=FkW6!CRT;}2IHvoKDanhl>DDYw{&B*vmEc{x$LH(eFHuXjA&VUbhPrJh$&@JFiwUo$^ZPtyp7w+%B#w0og!ed3KdO|=H0zssb)1F`~~e5?v4~4_)1-{4H^&5N|K%3r*N_~X9P!pzo#((8YYRbWHT+m+T#40+>n|}8tQg!g5-HV#R-1&DP<?ey<LZ+K{pni`ebaw)o=pd8a-(stKDlecuqyFcd2DA=XZ=bB7NAwbmlw$lB0RQV8XLXJwKrjah3Tv8%k^%!|5cMPr>ZBU25gpD1I#?V|;Q1?{ht0JoK4~rbHtqgIG9+SrhS_YW6-GsdXFk)N2bx?hx}$NDfEpjX@g*Bwxb}3xIUN(tu1&q}wMHZwKl<fqJ4_RASwB1Ws4B^^Uv9<lXDCU@KWsN$E+&?lX!dO5j!RG@j617))V_fhkXV6-IC9s4EbJ(Rpz|_M@b(?x=^MEvbj~nY$w5N&z#@H~9@nO+=Ift0z9Mhc!MBIu#c4D_OdDcFR<!2eu%0oOM%aD<GZ`uW+hqdty~)p#H)_nL$!)=4vO*LCdNNl)Jga1=JetGnXa?+LL!|Q5v7x*Fm|Xya{U9($SPGu@KN6n&nj>`*&a?(qAZ}>uh0(;<t-y#;4e8>9Ieml$UKcx-4$W&<R8B|FYW}l#z4`|GX~#a!2rfW!x5Lt&3ZMTdQDMGnv^4?<#=NZGA7};#fJ5CNrU1r!J$WQEPWXxak7)Y$m}%9;iljQ1rS3g5Hmw>}rFV$*pyAqhm^us-o2j9`?>AkBxXTzZ&Imk=o{H9Z!Hn$hs3|Stz(+`YsH|BHOh>rcbFiJtv?BQm)*mg_8@kA(oP|t-yI~yj=hiQOS&aRuN~p1R?fpY&a%w7I0(6AdfUot^bQ=v+$X6`s}zA+oV#!02!7F!%#fNL&4cR=4gcuYhZ?B@+~!*4hH>#^xfx*rM&3jTeoL~r_4M}<GU@4I)0rC=*4j^P$r$9cd>Huk5qnK+ymGBz~|!%YAu8r!@bN|Vyxv?r!{?kiB#YU*KJmep#`yJe#&Q9Q1<?qVpLZ@$J5fQG&zrB?eH7h@O^7qHN$4l=nt^gr)ML#Xm&#5OP=eq5mb<unGH7P=VHEIXjy*o!$YONt$fR<u}PGyoV=@}C}f;yXgDYf#n;I9Ptb9-B`otEO9<qPt-6UDMV-O)SNze5`fv8i?<xcX&`R1g{Ul&ZB<N-&VH^MgEa-5>Y?Hoke;bDF;)g(p!m0-Oy5{_VaCiZ89qPkm!Jh_-c0?L0Y^gS(8W3e4xs9lEqDQ(`oMzo%(8EJ~CSI$f@Y99&@&s<TX2~vP?W~ENU987CPZHWDtnSX1Hv;Og?g<P)kz*V#KA|ms)ROE`_t}5au#>`Gnq#Yo4iY6oSy_fEWT#95-FYes^OIu@QX?m!#o*lA4JRG(+N&6y4s)FE29emXXw<x7enW`V*jEW5HZOf(zKkWw#E1KstpAVyyW6(!YqWew!%^q1KLZ2IQO?PD1EL(caUJ|WGPVTT{+T@i$d;f>?Vet=#aeJY^KxQL2Vn2~g=oPn_hR1p^GI60M-LguA<UlLImA(lK;pP)&vt&!-?_}2u!(l?OfJgiK|3o)oDVk=m~KKjcx}nxD20I)8sTIIdQxMr;b*4Vc!EO}QP>~Q=hQ7k;^6Z|>0|j2<|pUi3zyGqo7-xMa{QTa4NT{xu&P_ts!R_bY-dxUX+TmiW~smmtQ6^>!y`fy6j6AK;&j~;pB|42@7%{S`v!r$-Hkhae_>Z<<kR)74UuO0VlHd}3DnVnNX#?W?yMJ?q`5}!0^eY_g4XQtU!tp_pL!<`$<10+m%-G7`wLHvpL_aX|If>B{n~z>Xf&&@0=vO;O$0ILFKNk0%wH;K96Lduh2DQK--)BVqqR>Im!QakZKh>)G!9}9`Y2|YG4XvF@3cq!><>B!w?AaSFG%Pw7=N_W+vh{5_Tr~mYZb3&U)XpOG{<LNq5M2O$4|b&01YnTR#3jxD7J^32w6Ao4^RCJ;?xy*i(@vYyh(kKeL*S9O%kq=f<C!gOQqy&dYcHTV#^D>EOE>ze!OQczKWiwOa^C{oE_-iEEB7*P-b7|4E*OXU9c(O6aq78$V$|19>n$c+QE+l+#f@|UA;k(g;%c7N{!>IG?kTPF{HCdiwdnWLseV2q}<utBMvrVIU%0Rf!p`|?M(ldLsON3g-qM2I5yC<3Jl&|zk^(VeVs2blL5AEcKjnyJ9N{yFJKUuO6BN*nXv`5>Dz<$cuif)aik}8pU37zF=YGSIHP1r2aP_I#XF|{Y4^Bt>9G8xA0J3U@VpZhb};5V!5pr$?yWfhuW}9)B>9pnrcaR?gon~PtWOC+nnCt%HGDvIyC|aLAs`HE?9#Zj`0E4Y{#eD-QusG_QWYo1gv7;vqH{8~FMEJ5ia5*G%OtgJ?^clybA~ec0a;lpFA)KBVFY?eA#@%N_?pWJ`sjJG1kEze-%yehza1MO3DG<J(Y|V(ScWgl(-B2a{%z)5lus;c%K<#~=+bmbS*g}aDPL2os+N5}<SN?I-`X&x@mj#EE$`N#JYbXbe@DqOEG?GLRNcmW_h%`pE)b#=lF|cZqa@;qo~y}j4V*SATH7-XeFgZy&HAm%0q8=If<a^1r00_fBB51>mb2q<l(UthmHwDxW#opVuTPNJ>GFmOQFW^UL0i@T{gh{+_Sq9Nna9D?{&sE~jue7QlduYipaY~Ke%e~)o}PG*hL*HpPI8A8)U7j5o+)T*b@4JP)5Oex93X;1?k1`G=X_z4P|%dD#HCypi6I7rZc>_Pr@NA7?!|&ZqV<)y;JU<Bv?Tf;1U;L}y+q+EBAaaT_VXR^4C|I^-K{nW(?5B8z^)*sfM3&|=HOv0b?n6LXtD71zOk2&5e<8`FcA0P`bfO%%>%I5X2tS|>5C=e)yOU1=YBv1#kM1aYDGhXBmH2H>$IU;spqB~;2>x8!C<Ssv)V34_Cd4}8Cn}Ba!bG-)N1=jy9M}(4TpkzWQ_94`*518EnPMUu8$T`!OoNWtWi;gq?{Ip)l-MrU&)yv6?1!HJgm@xa&d&nH7X_dXY^@pdjMh2T)c!(0?y>3I3btO9~mh$DTBQsJvi{^0+td3Rw-QkpA^?Qf_?^2+&(N7ODEvb_9<FfI3k7O9Te6Llo+6}_1i`B-IIQpp97D+uhn}3%m4*C6uUK*z^-Ea!r;s3(pEm9T_$)>ZOP8#T||0JPd(Rz-$!5-)d~Gq17*r7=^NdC@&pZ4U|&mD)*lh(C<?~joWhuROCjQF4TjSMv_#?#CQN;gh_`bcccaM0m3*+Z-GwrSDE%=X3yTJE6gq2t=wcz<G<dqSQ@qk3_bnpXHzXPzJg6&XqedTe;chjA2I~2_!$!6iAyjAO>vPOQC_Auu`tUM8Ie4D{z$>34_c)-lw7sBjZ*;tGl5?bIqIt{cNPgUd+YIt+QF-?n+7|%s4McsDs{#rVsi((Lt<1B8z+UM>pi`mC#_3(Rqae#i7Jwo0WbzT>eT@Yz`GQ7+704iv{WUvB2t=6x@ZhdE4h21sXcPX;F<8Va0k@w|hT@<fB0SCWb9wN7uQ*vVJ%uuuE)nRknZd6Z#HSZx*CU#%ZW>!5|62`lLprP7+4?)D()xf@T#7xQtyV$9Y7(7p7JlSpkiAImOCp4dU~ta{7sY|srr~qRX&AvoO(xB>17^u4ZdO(jxrc57WG*?xP%J{&k@qM#pL5elb{3nK9OVT<@`!!vc|2t%nh+7B{1nZL@QRLxadr&y@+P2`w)U7Td!~U_DClIG93n9{4KgUSWl90)L+Fbzzmuze7kfZZ(Gz1vF}G%Ok65`3$QM3<%&p(#ML7w!?;&Ue$W8p7)Hwa7wZd)#4!65j?ELXfL$vfAST!|3!pKEHkuZ?Rcll(mI$;&pxorz>hVhh~1&vn{wGh&sB47y%_asUAA?9;gvK@c|)Vq`YH&JdM^OKy{+cp8MGfn8l7@AN@tWQT}P{Ueb|7X<~lyq_7!V0D+mYE?>ELc${V-<E0?2cRR1Zi#TXgG@O3iy^xlhd`+mF9I_GXhdmY>0iwl*<{fm(W6!M)kf0$1zLMZTvvyNu&bd53PpTrACGe9=`bj;+7hO*(U-k?uygkm;ypaMYwZx3a!fud(JJHB{$!KNX_n@qwvs(N^1G}mZvd#s^a!=S;#_(gcZcwR&KRo<)=Uw8Q-v5T()4cF1;;YZ@w}DmiX%nn&plYnFifUF9^>d2iRK6DBrGgUkr+|s~QqG4aW(u+1Ctv&JL$~=NJ0)#tl<o`&xX<oAkN6uVNsQwC5+=cZNnLE{$bXmje<#_)H~BQhe?$!wMFB_W3*W-P)`kt#C`w&63Z3_FmDTUN_~QOwe3{cPeH=c=eH)*X*!+KG`8d1CjvIum$hSg3sxDcK6e6tAX_FhF=sduE=*+d4n4wGfy8jLWnv9fSm#0^vJ<dF$_~Yfzit&sXn5b*t{4$UYd2jp@;y$B*TLF4cWo}qyPa=d|@YwW2_#yzfk(J!!jLsB{E*c^z0bRgZV_Wo~OL`{OyN(Ub>Q9?{yvQZxxv0hJqH=X8!~M?}6D)N>H`~E}c<3NSAvGvlu4Kt=AC33=lYc4BRf&o(>K&-SI%RYu1OKi&^j)6x7asSOra)jsdfn8-+QUS&Zyn+x-(e#U@XPZ(FU>&vcRg)3p!*U7m}pmzHlXBLA-j*FexlSX#G7j<n7ze1UaF-q?eR2}t7FWEsMiuFv%Tn#Hkibbag%7H;0sqq8A>UgNPV70WPXG%tEfy3p?AO56ooxn+2(prHgP-l-pUO@DE7odLf|;L%uR9Y<&Ohf3SAgeQtf-#=7T`3`1{R0J3z7*d3!<wMRHbpCmKznn}+c~xEN)Tk&73p%1*%J}|E#LZkgDTgG3jr5w5+xu-Ti!0I2`!FidLY&Gp$L9HYMHUcHdqK*4nM!$}Or%0x?-r@N)3BLETgiJwiLu&%LCYzwjnM-cCJXPR99me|?g-nV$pG5N=y>(}u0q)}aTd<kgXODdgf6k1#oe3HShIr{pMdtQTIySdsZIs<@7dy2;InUfHYOB`1V!L!KL73h;xV7Jt{g{L7bS4CUB}r5T)O`<?dI`A#B^pDcA}$TFz_FM<vlK`S2Pqli5>5P{A`9U;okMb7#L!2*Y2@2G@rFa{HZjKFgU>M2nyH;<k_TYX$FC>d|vX_t`_W}&1g}x^cqPW0oo8TXIq2x4mw4!dh<2=W9v7Gmo7+@k2kfiwx8qWmE8ioq41d&12U*5tj8!^ONV<FJaB1RqC>SK?_LrtNH<(;KLG2dTWo0&9+g`U9fa3Zk)i2ItTSC_BjRT2W7W9=0@AF{2xn!$t?;V|QWC4JEk&{;7Xr(c(x`CqB~kKw-uD!kNf5n1H1W(&7JD)0H(EBWC$pVzvl$3L_)M;<#zJ8l707p@f{VSh>1Cw{m@Hd>_{;0~^r7^z8{EOJ%SL{-GJ47lf@WLuL&OQE&w#U82cS>ToDgUOF;OiLU*6o)9B;M)XH3WpASzqDW<7qc7}c}hpU!^Sp0h4#1v+jLdYZNLoZv{7*6<lb6z~^=;&?jE;WFbZS^!zE^sQK{<`%G-%EEmqHC3xLSf{^$>g`LpAiUCe*yvR~5Pg?MM4w;TjfSTK07_L0K!O&sp}!?0k%EoQzZM|*ubqZ@Aa&`lxv@=*Ay~xXi{TFRe`Wj{A>T25gN8vRebh1N`JwS|f)6Bn{6?2Q&PY;7noai|hJzS4bqhilm`gfF?Lma$8X!v~)SU)&<0iWzKV=3eVuo4GkO0%!Asd{75jm`H{{yVCexA0e!-Xy!cA;^1yyJlCIU0l$RK-E9Ww}ZK!H}E2wcXwu_TCH3u0Xc!XCLT~P@UELPEeDS+)gPf?zE_&uE>>+2Yi|Zo=($?5u}bHCOkJ@7o#(E{9s;n4;ICC{(XT4%GTKarflTx7=KGmzg*+^L8eD7kM1)D6GN7w6UOR{S!{V<9^kvXyANJ8dTu!$2;aSsiqRfa?gHv)*Cqrgt%idX^V<JN9hvdQmyR8z>cM2wul*yL?hdZ=aS35mdLV=!z>oWst5rXu#8gOYZoyUR^Uw-x?2SszZ5Z}vbjp5{q5>E3=YoBMK0$?HFX-vPLBI1QYb?ph>B~6TFGo<x@R`FP{#vg$nAQ;VIG`8#snWu@u<ZWryB^jMk==UPEjT~RJfEa`_3|b=3J1puYt5YEUA`OabU`N<6;bYnHptk(MYzk9oG3bOW4zsjE6*cf;Z>DaRVAf2%TLWXY^>mhcn%K>9-c8l*NJ&s<=@+)9IG3E##B{!8Hglg<qh(o+Xj*>lbe4rSs{-v^%gTYx<CRgOP&|BL(FOCC0lh|-U*b5ZPSkf+<!bi=C;NP$IlsbDUDUvQ{Q?1G%Wh4#mTYu4KWqb^pN_?Gz*|bHCW$T5UP<LvHcEHqvp{a0|#1c22vGn7aR9hY5oE9#n4*fG4P5St!;YbX=?$0J6b0%#O(@kCve9L?+`AGXa-LYn_flZ;GR(*o(5@h7sa$LfpsdbYZ}5W8N9*%NCORmG*g1KfhX7Ra0{9VRa#o}(Et7sK|FVse)d~Eh@+pnrz=VcTutlm-dC%`@t0j3Z!|xWcg7CfkP83$ZyRsdJ31FZkgoPLdZ5o9)<ux#2V6I`vV-sw(FX6GP`AKp&)#8ZNi^pnZhSDZID_SWf8Kof08@i4``jaOx8f|27Z)iEWR3AY8S$BL*PpSfIFjn5UM0~auVkvW_OGS-9)9DW8lW;K<tX1bPHej#T@R2A5U&?-Y!R*wOR*)_TF~sYe3POobTnwR!K!U2TQLezkKKNt0q{sA@WbBE=9JDAJ;n?HEe8W^ljqMHlEn^f_+Es%Q3F<#tu!MkwgwUI(rO9DB!H_zSsI6{o(|~9^xT9V8dy@zm?gJFIbS#0>V-3`EE6ndtvj?N<&2X01(uhe{4s*ga-{KwQ0K*m8=j(3gQk;TCB~OBFrP~bRuix4RkF^*|4bYo!G<6FAs9#nEd=m@_A$p)sOpzR!c%VC7;S|Y2jHqS!aPl)yVx_jv$2&pYd^h_r<4l?)FYg@&rtSy6&M557oAq>@DpL0VDWtZxGjpjIarl7;f(!C_@l&(SfD>RVkiotbvo27*Y(pLkgA6sST~wwciLooUm{L!pNftcx^*~CbBq?A2OOpO8Ca6&T!L9f7!}F8JS8H{TK-ejW8Lm_x4_|E5m*Z0`e6jCJb`5C4)r7mwymojP-g54{lDC(CizNCe5-(*q26-7(kq;Cw=(Tr_mkW%$}v&q=uB(Tooe1gvG6=bW1Qx-L&|&rpw|F2usm}x3A{>l%*!f0(6PaV$aG5$cu$4iM_51?g#p$fkhOG0B|&uJARbH<wLsNodF9rj-+F2TUvHb5!UR0P&9OTVjVp=z3v65PC8qQ{^l8=6F@y-<L%yaDqp7SSMt|!M@cv1%-^2N`X_*TN6;H2~lMLLTR?7TADM8x7Os;5a<T{?Vt#kd4;S>kC)gRkeorG^$q(mb>g}L`}C(W{bd!Jv4gSE-c0z*C2lXs#<vX!bK+Bh1Qr|DM2)uae$Te3;}ZE)T+E`PI-w+kqHwUu8z#{f;f4gDNtf^&TBM2h_1v~Y#=Rc)xEQbCb?*qQlyN|uPLsO?y1n;hclqU8Lir5>b_OJ<&Lb`2H!mM0&%1pi^8JV)z#`v@lz+<NKaqlb5{WrZG0fhzqAFBm{wk<rk0Ygwsztts5g*1={$0arMX@b{s$fSNb}VK^Vq(=@Eb336P(uyWyvE2@;2l?Hi5zsFVi^61KhFuIN5)pHLT7Q`axjl9(1k>fRx4R{@2ish>_f6*LC`<3`@F;8TUB&A<21Y!!o$_Z|Y=Y2>AetPet{}=QdJkw6hVOB)py4e9s=){^|?=gZ12p~2y{VL?}bAOUEXw)nf<|ceiKn2=0E4weLkW!B-9wP)8$y7#AhLqblY6S6!=W}!E^w*p^$5cN5VhrBI7%ywsTnvIzFT<iICN<%Bj2Yx`yY^p|Kdl2z10CQRjmXHtN)hg0a?DW*q$nymFey*PwtIQ(u>7CwYmiN&)1IWwhnX5?-+afBV#cohpjp=viURP83zMBW-7bw6f?UMDv+$l#w^9V&*eJ%d84<kRpQ@!x$)guRq9rv$w^*@{m<d2EQOBYc(9)e=TE?HoFrL=cI;rSb?t`erp+)3C(UGW^4-QD?H4GQsrS_P?3%#Au!<#i$P|@Hw@N8Bg3_5E~CW5E*6Tv$BpGV}dSx*`(lytb4WkP7VJK~h)PA@!H3TgEnhHCmrRJhY|r}jtQYL)OXKqSVDi^TLYNl!XSHU+k4nW7>dV#Wzo`>3<oP`&@SJcr91TJS{rTFYHdO}ZI7u5?u_3x?aSyE1C58n_-t)Q`7x)mu8SjQb5hZ2iRuuHrR5kwSkECjjqmyCG;a!vRLi`fq&oatvRoPvmesI`&FqVjRsP-{r2(2{8cS_*l(vyytwy!s9|3=+fn+h{0*?Ml<bK;Xd~ib#h3}&DMgCzgXGSm-%WCNZ`Hgp5<au{ar^GZQ!gIU1Z$V)tcrEXi!npI9*u*1Q=pnkY+ioFVsfTz3QL~azqyT9HbmgL93Mgfm~=VGO)w=Rw4p9&cZkczMvmMCFAg96N-i4tletjaFB)Kqa0wW&Q5}QG1Kvc974gAB5<u0l?)=GFL_q`20A>|84C%}Wa#Yr2a%nf!MeJ@%m4A1<aB3%xvCz{O|-(dX+()ak$&%m1w^qD7c%eM!fQtAV~=Zsz8pUdl|_$7?wlTWfjcL;O}O(>nmf;-jq~{h>9`7QZrHO#5H65Qzae%~QeA(Rb^Xql$rvaFg@!BXSCT4!8#E*8z)R{vCs<0UKHIVD@gPMaYhsx4?Dx<dgGI*iP>|jtYZVVYPAD0ya?Wl{mGfB)8Tp_*O)81p8>}%NDH>LR-q~-pE{gx0OoA(-O(4NVHT}-N3xcBya{jA3VtrlCNl8^b;!qE|8B%p9_#CEU%t>vI43dd;a#(dn!}?N^IWZ1dASk+E)sOn=yA#8zFS{6z_N>O_%xb~!tJahrWJEb$p&Ro7BVW3T`AXd}e*h~2%;KL`<38>8^eI0y!JW+o)k{l-5C#_&(%Ph?4ipq-;{13&?F3s$4=V>#z-~pLoIz7G2C#lu0Hr}qGB}&Z{$$1TD;4t*x4NqnND27IN|6bzC>{ndrd|Mb6`(!lJ6uoM;1Qf%#d+GT`?v<FCe?rM^v^T$qjEyp!LD10G`p_*L#jM389RXKO6=_00{`!B(m$jCLcc=b56zGsD7-J|sjWldO4)j~Bg@!~O$oZ^o*BP5q4gtsSz@M0*#6GNXDT8I6ocWrqgdRdX_>$J4szQT*1w<Sp)RKb?3Q}EmJcK*GJkz9^GR=*l6nU>xE}rf8ocU*2Vx3-s3SB<3DJ4@2+%WhIR?1FckS*M4F5ESG!c1K8pEu6q%7xt+m1{)E7{ys(*fWv)Y->nuJmtxy)$ayL-m?MeZVxrEC_d0iy)H#8N=6iMng}xaNFFB90q&vXH%<Az7X5#efa$exW-S0_N_s%jsOf6FpWGQ7_+Cb^>&f=tR&CH8@N{_ILGS!2Mubd3frf0G$*6N!5TG75bZ*Y5%rz@O^*yUfnaKXarn%6MdgqMiw67D@R2u1(4RZ<O2w|PmZfey+*uwSB#4&_t1bHg5<aW`%gFjgXnENolT~I5)kl3SJbmSXU_12xN%(;k+fHi~D&vHlW-6yMaT5v2$^SQwJ|#*~yOLqnHV?sXOlnH&$37Lf_NGof1x0d4e@+oLgYocVi0tSA&ITruG;NVV>{iGa_R%rcs742yBR;?Hiy_Q@v0ZXj_%Fot4y@ek>ZZK0e?yEh&+*h#RG?U`%xPdhJ@6$0^w?F)@}nKNvgh_JT;aV*H{OH&7awc|o=V<pjHl@HNveqRbl*$D8GaFG>kL57oPB~TxiSmriiV8$U@zxh2VkC8Ny&9u<JQ3jH)$i-#Bq3nBow8g*ZXdl1GJhS&#TQp{STp{M7-X^%OCMHBBv#XM_d`6iR1EOFbzAod4ix6g?q+zW7wQYPMPm+#rcxvLaQL1VkL2b1X^ba_w<YgE#waA3~?8XBo<1j*E&DV$pqTjE^)3<A3dsZSqeo2W5!xf^^z0>r_T1yWEI=s_wYIu#gu+HX@Bg~#;Kl0C|@mawI~@Rp{Ua&6=DCm{CvV>K^JAQ@r)nuhZk1OJIO%1>1;NHR9r-zG~OIjbJg-zyr62cDfacp7KP`(m=~0>>Ldzh49^#@MAhj9U8xYQP1YDI>0Qut4MT>9K<3?rJ(Clp_KJ07AxiAMji;`oCrw$T5Ltm(JuBnCu^dwFzuX9s-)@HFuAJpnv?rHxI>Ota50+Fa5n>@+PW(qn4mO|7jUgpmRhU^4E$lm|o9PrV2BIBb%dW0_Foc!!D*w*ZjM_A%km4>`p&brgNc~Epn6Y{}^HEc*Y*w!0q09j$DovPEnM+I=%1X6MGz^;q)1jXh!_XTr=!(89XFsE@EA%^J*u6oA5)%=_(RGU{k4%IghP?!S5>ATQuKah7IAg!f$HVX{#mV@rlem}r|5zAaZ<|nk{#~f%e+ScDo?>A*_$rOW6}`32c4Lva0M?Lw`6HX0XBsl({}(8O8;qED>IIU;HSDH0DrSr~A;c<mppvI9Bm}4oc`u7}j42d-GK5*WLh(j|>Blrlv}%*LmohJHU(RlWcHGN1;x~65?lqNWSAm&?%HX*-3;y$PJK57De=H=R=^KnOp+&9desL|R?Ve+HlUz$nrDPX+10;Zl!%U7%YHRob^rWcT;Y=m=iVAG<DmWXr;5ytPK)=!&_rHQ{aWVhjILewg;eBA!fjy3n-?t2M&#n`BlA2sullnoB(y0>KGpgheaGg-HFGPA%m)ZyuUX3+btg8F{>m$<^xIRc$9zDGV=wYP<sMf<8)QF;m>B!wP33AuY)$x5?=&HN0ZKoeyc~&J;EPdE2$Ypg7EC2yjx0A6rVG{58c~-@t6(#ppv9+gGMLUV4?tw*FD^#-ZgSNh{j#TK5PG}2&jc3cglE19S`rk^nlC3=S2-w{~^*)U|u~Eps3%te>%Av&d5*-Wt${jMY6fKPsm16S{!)~ku_dkT>Ed4T1h%Bo6L99ABLZ&MMaXJz&mV@kt0zUxmN8IBXnA$DuA@nE|23oQwB>^9!v``w%nI`^iUl@gaGq%_JtAHc&A@GcUI8kIlLEm3KmJs}s$3?zJTIl0giV!75pXXPVcKXSk$%yNo9i<>^31LKu;YPxiiwB8GgF$s%25lp($?v&3MAD%udr+ORn6-3ttUYor-3<Eq;PLcB(yZ8>6-2IAPy60*la+)g*bw0OTs$z!%ynjs<@5(vgMEmHzmLN&KmE0r#o#sbIe{OpHcp0kar+@SlHoEIk%akg979hK{0~fB3Ro>kG<3;a=~KAidL+A6<BukIdr%2A(-WDdtJxNXjV2%-UUqo2yjakH$Z0!cpSknM8~Cw2(LERt!`mi!MuOm3>aiFq$DNRVqlh01^a7Z;j+)j%N;n<b*&7O$sYBt+n#RU$OG7PMNt<s1Z(<_~yVS@5K4$aSiWm{R#Y-nYXmCq7nurmg0W;<mzP@TY2NI#PL!!C#9mNp(^STizt0#RD*bB+gACf4#c&K8<Eig=YfP{Mw#dZrPGJEhpMm!>*aAtwJ#H|Y%)=3|t;bZKX9?|M2M6CkMCvkWuJ$PW?VL3OQFf!s8U%I6B6oWD;O^3BGs9Hw{kMCg=rME?D`-{y|vRAj^6h(ALk&V3G@8Knx+<!u)U{656j(QX?cVza=WuzA_SJ6nQO=zVo>x3K7P8~iyCyd)im9l?j2P;$TrW`YdC4uLo2>K+&ALb?lzFy*s)e*f*JSH+-5rk}v20EIM;8~5z{v<Di;cUPVpds&zL0~xCzZq2@I6P0Mv7_e<g7KzcHSP_-i^#))&59z*ei&?%sp-canW&HKF!=RgtmrGRI|?##YfR{-+mrR6Wgi$ExP~T`llGQ&$_puN;AJ^orHFlgku7i;Ex-jPA&%-$7RLfzOCx=~)Oz27`1ILf<YIkmen>D@@lzvlczYtKRW2M*>b0t8Ra0b?^#m!e8l47pj}W<JeN@xZQxsv{uGL2(DWWQ9D>ERXfr6#!&p-9_H*ef6mvGiJB5<|^-`h1lhw7u=sklxffx#Rh{S}P7S9H32yTkLX7Z+n?h;SY$7Bd4deI)V?CN35|YGTa2rr02T%v)c83kyV<=+{FnIs0nAITqa>aDJjwQGfrNrKGuCT7Wz>vX$em$*SjDQGu<VeEiZPgL*HHXTq6rY__a8ZO+F!amghTDXKx_ob!T=fN_jVrji94^)${i&LokDcuyP(bj8yw-`A%eRh3-Jn~!LmNYk@MQ`CEubIx&wde0xy|7bWBJ$sucX{Y3H&^3t!&qLD81$7`V_3(4ysEC`KR|11uXv59*DBFVQe2fo*cNbr3&kPKq>+w#i)=O8V_&Bq9%p1LurKKA&opu20=c(y(b52Jk_2d$O>k)6rhyTE5udL{WX+TZ)lAIyp*`fERAxOPmG8(Z@{Mx;`gW&ryyu8e7p25G$f7kHTxsuH`ca+OATUAo2KfQx&385{Exd5?yuw8%!Uu+%*&dPb%`anw>?=FcFvnZ^@dNR<hG2bWT(JbZhzLm#mL5#tq!|Fyw!3LA6BH~qVpy->dqLkU+TrKVqGSFM%XE$*U?E~$H8N(X9wjfqpwjNXYBnHUQ<}Q&kRgmNkRLqU1zSmJkl>C<q&HS6ekj}a5W8?${w6ryo(s2IEFER~uqs`MzPO%i^heXRlWy&yI41K=xFz&xFh91lYBN>+~J1*n3OMo8MDblX6>RdANTrq@e7yH47h~q(`JwJK1O-PyK>XzX$Fv)yle(fWR{F$R#A__J8@19x<`QS;;x9PB12(~MN<9^olG}uZsi%*CEm@cB&0@X6Tt+v)e7!6$ZvO^z)mXd^|JUz*$eYk$W3^C|z6K~~czhNl*b{Nt)F@#>rJPzWaokAPH*F=xb5*HC|<7p$Ez$qs5Yi?ba&Il2EGxr}KVHTP#<@0Jj9$YP+QTxI&S!dr0J^TQBqY{_mQ_$0mK1n%gBk0AP_*7IhOBbQ&<qp*K;<-H0dEgm_sE}@XRl;{i=7l%C4M9~j*Xd^_xOM`W$K9-^G921>j;R(>l9MJ!1?e@^0Hke(W2gT@q@&A><UlT^_`<Rink{mDcyIn;ksnx&g_Wi~q(grLry}HZO$cpFL^*BWC&~{&xxma0&w5a?C@&L1M~!YRT#;c{N7@b64Xpg%@h8-13Q@73!3_Q>9A^N*m4w_BGB0sA<{CvJJLvet5X~f!)gJoIk_uyt;v$ZG6@HWL$6cCUN7VA;65G@NR<EZ*#1LP|J*VX-YS80yqQ{7!wm7LZ5O5+nrDKybPlCXe8t)>LKVx1*D7Jayb{jkiu-4j+$t;Y~3?<8N0E}yYeLm|~(*k__i(iMz&kO0gC<+IQn_La>UPAFb0viSfVdE5i10>~Sj%5=orx0J387V7@$kSe|?<f!+4hb2Qf6~E`XlUp>EWcL-gvJQFVMTzIXTqlt0*3r}yNA#P`EC3F9?6La-HxYeM=+viKj`KjW~%^Xw><H0ev-s1HET`Cp_V7%!5BYbY!M-OYQQOISWY`;-cu{}m4aSjZ*y2fIJfdJ*?+K1;MRPad$i;R(}2zeX|AN%xj8n^0M&0_P7;<)VgzKwkp`z!N3Vae=J-Csmw!ktam_Z&$8=+wkwmkG)dRsX`SE;_sbQKIDb4i4)LZ^u$#vIBs_1FhH*}EY0OCp*wq&?CtA%kqd$%!i+6or>O2a8;<t%83|LEsc4M{m$)8|+40sP&^bxtJ8$itZr%`1tIM<LfOGF$KL3^y)NRh37Kw{)0e3jb+1D?%jpAP0uj@H~I?H<nXwfvFb;7V?M{I0$UBvqB)(EoxU`*kW2%tAR6n!Z@*dt493G-4zgf7_1^fj#8SEGke@K;WbO)AKOoKN<(s_2TkLu&e0zPn>fCFOl_)(rJqa(qC~;MC&@pVSDLWH2h8zeQFql~dlaTm?<$EP0Q>y{yLv&Bh_L1;u!c(#n4?qIHozT03Pt6q64U$5os?M15|nP-t|ryxPeMAn?G3)l&h##o&^ZpsKG{^4a1&J~;FsC|3b6w<!+^iE0cwbqfUVF@Xn||`^}8Y2rNy@u$=S9H-eX^QzC<0;1P}kU`%xV*NlPp3J!e`|w)0gQEFy^HLeAE9I5g$d$!%WtB#O_Tb=(4ut&VIOlfmy^;)yyFc%hvLOlD#J!7Xk=fB=>I^sz)Xi?nIENyFHgmj@uSR{80+nSP>IVQA3*;N`{?Z0Zc}ha4ZG^w3wVq3VRAI_6RsjXG(Tq#}KN8TJCJx1D(wNuqk#0~nbYM;RdBg@XA}U-sUr)~DvM%Iu!)ugSB5A{eYSd9<Nix$aA?yc%&huidd7?tR89d0zQ&)uCX|FfCv>B3iED!y#qNBkgA|MkcstUI9c#ITKKud{<>BMMoA^3r7?22G$tCw3r`5g@Le0;BB*hO{@(`m!IHa=nVsC2-`6=zVT|0+f^J)8)<sCNC7MMZNoumd=^FifXf`0ju5i7qJJ2Dm&@8#4YXQCOmszuawjXAmPOy+6D663qxT@5iZ3+g0_p;FD?1>KHXQ&^0-XvE4Im5>f}UErrhNr;82)QwFL{pde4JHWv}5nx>uR^iBvVQ$MQXWon<qmMAOQpj1GEC40;K{Po|&Pp-4+j2z-?v^DsVcCi>Pomo@c{>GE)WcuacgE5cF=4cKX3R*11eqF^s*H>Mtvsv}ffXTU;ka%0;KBPlqzFGDk7JFdaHA5TYC`>jG+6I2E9`+2}N8oy;9}{+YdWXMQ;1P@APbw*1SGQNu3Z$*==eP@q6=6wOk~GhN*@lY)6`O*Skt&tzpRHXP)TaV8lk0*eeZ*}zE#EhNugpV>5ur}UNVqmJ%9YonFt=C*C=faYUI<G|y9P8zp{RD<7~W<HlBFRJ$OhujW=1_AT+D(U8)A6|agOy7uuwcnhB<$Oy=^`U4Wjq|Y9v$PjQqmMri+*#{!!%y(y!u8^UU(wxUeM6Irg-iD?W94NxA);GDb~^bruen_l*Mtc7a^-S5%Te-dZ>g5Js9LR0C4ymrRUc?z7{V;mz;-D6vc+acaZ@lLq-7uwl-U6#EELBMKj`Zfl-MX9*(xR#tPu=t=R8iu{wz7*P%I#SrasnI*GRQV((~=~S1qZd-W?_4G|fXL0+hkX+q@d3U{bK6qQZ&+!^-tgV%lZF@A)3T_QGoXN<C**!G9}g+lXJ%7*kt&g~xK`#U8hh_y33+GqrKD>&BQezHRAATC%QkZFKj*q9oW=efx1UT^C9NQzcc-+cZs_>t#5|kEMO5<^nTg!RKHfE?AtVPSe-yvaw^|Z>s(M>^MiN+8;%((U3;;qJGxu4sGzIHhPKuVQnH<=;>Yd<-x*(V+R>9Xs}V<k(rkJkn24WGOiB<+ao9IaSZ@Hp#4}w-e<a3k)%TnAd(Jx0KA;l<ysB~Lnq6zCKwD(FqQ>|h93<EnqW{LU@#sH2IjK?)3H2IeNgRUUR(KKHe$^3GIwAySUejOj3&9WR%YrYgBl3ZV0!UZ`W`V&H6y-g=G4S^4mi$n^zQ7H{G*RCN9)Z}F27}On=ZfRXdmd@%i7$lM#_}xv%U{*IFETpl;dlJ|JrN*R`%qU>oSVoh9@IZrc2f}QV84pk>H>>%3kp)ZQH|!WX7$Z&*ro0m_5{hZm<T&d%fMwr-n_tE61;_o9)!GZI}vyG<c%&VzOrqs5UJ(&;T>o;WnX4deU}tLy=oY`9|&esAH*-&VO#H>FSbh%udtoZcfSAFC|2nBqTzpqmBcyHViBS8i5n~U;>h`5Cn^0K!J#hY6*xaX@ZL?ZK_qeeomRn>Yb7}6|v_gH!3}nC<#98Q&h5MrWJ2eS9j8%B;CmAQYtC0bM%ZGZqzGFl$)I7Ht#+5<{hAn^2snwOtQL4%JlM(5A0UuXBEezXpz~ot~EATd^UTMrN(2f4hWhgOmIx_2@(_90y!KltKn)H7Z8Yr!^4G!49w6#5|9NG2oQ9U9_!Q7(G-F}eaZ=u4^Hyq(6GRah8a*s1j<9<P#y<9SRReDo(u-YS{gAR^6>mPouG*h4}46pqVq;x%?=QwHX2Mi{2T}&LKsJ4@4B_UtIesG+RWUV^z8kcE1ff!+nq8l>#jN^fN?s|rN8N&#~r^;fROHb!f|EH+R-c%oqC3yOhC8mf53u)10}IJ_cG}d2W59!!=-$eGY2zjJNUP;bS&5Zl8GIQrSq6SNqu?KThsEGy_AmmRVmk`swM3Zak^PEyq=wo<V8_1tMNHjW6u}8>>^T@^TMtsv5<PtF5fKOzT)iZ%6w>S*sxmT!llMVX4R<nso5NsT$!vlSX1*!*iP?&YobB$fP<%<I@wzd!Z-I0*YuXJu{D8P1%U3*&USRn@vgCD?|L;}V-Anu;@8afJ0B<R1ImDaL_QTvTkV)dX!iAC<w`_Br)=`!)8V0vJK|MdU2@Ef!5KrYo1gvJ+GP+KcJCX|m3f5qsLbK4v*B3oEPvi7N}>_=VFq-UEp3v%y1I4Mb_Zk4H`B+5n~zL}?H%sZJ*%BzS(@pCwMkqjGnwgh2m&n=I;3588c+kPCu3!LSrBLF$gIozEp*wKJf8n96kxa@kWA&F0kT#`pZ_8DX=FGy&TeZHnAyy;nXS_%E*|<o4I!{Cl&Z`A%-*+4sM4-C&RK;4kxP<Ku6<RtPWO6utJT!z=I$sZW={T9jU*DurC&+adYwcoX=*B>+*Q@9_Lo<3k*j-K$x_^{8~u}-OaGFWe%)PCt+?-@4wA%4@3PKvKrURkaA9%CkSY`j1qBKe6duh838A~9;CGRDIF3`{p`hSE3JR74&>P4GD$-M_K&$eQsVoQMAW~6PDl9xSu0WLqsaU8$>(YP$86?Pr^x3Y}T{dOkge0hlh^V6N!-eYccogu-Sv5zV{ydd&<m(AxL{dHT;d6H?Jn1}moKpeXctEBHh1N&qJ{Wzp@^0<?b&G>6s%$qoa{3$TluJFf{FnV&?Z+GjR9lrflnu`)lxMlVHW9<^yn!#{C_443sgET!GiOOloW0fvXU%{*#u}gqjSR<AW~17sOLdCf^V!umV*I8g9=WS-^^@e4Bz;%>QE${Lb=$b1qRnH}7zq&~V)t6y-hDS|c9g^=R$Q!pbo~PnSyXiZRa{inOB`^z-tTUSq>Q!ZS5CELyOdQa6?Mr(t}~mhZE_NcW>V9WUVbz3dWSj-4Pvu3yw5Rixs4w#|3xF}Xqxz0Zu2H;I2lp;)U`7iOYPw0tG_QfUK@X|txHgjMPURl6b3M%L;!#Skj0Wg1tZ7<9T*hgKp+ql!CDv*pp}CL1mTKMFoOynPy`DHf`bSi6<k08bjiS28;G(Lh%_{4ED8iIjmQ8KAP9#Aq+x*?Ad68h8w{Ed0TUA@NUbd-Q2+u22v8vrK^+i)vQ>_%m%elTO%x@WIC{^KHr6Lm)j6WvKaIF$*cfJyjUQE2*JS7W{57XMa*{gbY})Hwe|z1NZN#kUjGuH#d#~fno^+<N>O(&t?Ptu))YM*gr_-sv*fl%3HMN>r+iqvwmQPNNi^1R9Y8bK+!X}6uYi%@iFWU^50b-X63;>`&hE3IXbW=v<M~6)Z$N~gO*}NZI#@(&?I}Ho)FXRD1d=ljM9&=PyzMihr7T3EgCv(`to3TF-&z#|V*5B&<KNg-To}4|*6OnWj-QlM-!wd%u5ED+YoG>RKn!BW;+|*4`5f!brRAqSKPF>}cHfh6Ei&(4@q`&3t%x2ftIn4B1a{bCRc650yDx<~~`Kmg$sgG-Qi)I2nI!RF0GHm%$gP5Y)gVkRn>QU0PlULI^&{K2ir%^omv;-cfokroPK98fB2{<i*$irn~q5~xbHVVuHpj?hdvzjtPxfZt!W^!&LaWqLh6lbXqG(`<r**!bEGjDyIoSu<eb?=_twXRk^j`PW7;pqs48V7gd6!aKhuo<fZRb*<M%%q}eHl}EjrgiMCh@liKbIzOkilA!#v*(;^O_%QNwDI$tGuK_r?>BR9souUGofzuayR&BRv0Mlk8yr)IlR9y%d@>V#iA$<?*_4y{amCfg7w2j_cWfV2OLT5&b1%KBGh9@C?0t3W`d#(>m-*;p+<o{qmfdV!^~;>hbhui7QJp`V*5&ic%L1T5s6;lbY()ct9s^MT6cCS1<ne$&Ad=*y)Aj+>;mDN9kR-Hl9U=_@6@)UBQGgL+l!1YnA!q^tn|1L~OWKkbsMTO?f4a@zwF{xoQd#GDfPt=*G9PQZF|5JXNH<->Y@1K>;I0oCIyGMx8Lq<T`-y*tDv`1xi0(BfqWg^_u?PAd@62P+p0nIHl}o?W=z(S(b*&9k)dPfHO5ug$Iq65*rPHeFrDiUsL~?IT8s5JM!#Qu=l|!m4>o~k;??LGb@0s48eaHNJYqwZej=$eq+TUCIbc~ui3qfq9_0R8{7bbe4nUx+=<Y-M*LKp*0D3femPvbA9Wv9PqomZQr8Emgxd)}f$RPBgJHSZV$feM^)=Mc2Iy@b~gd0Q8LQf@VF>9ITcj`lDjl#smOlqD-lH6Yw)o6R7Yd5ZG#L9?DLHmMeoRc50Js|w_|08s)G^cxt4Xodjz|HQWArSJlyd_&d-3_<(0IcU>`)IrWq^+%0aNAUin-^rRj=-4f9-VW&Q1*%#lh}<G964g!uco;rOT7_N$-IzcQL!(v@hmU_q)}1605;3BkZjI|>hdH;^WeKWhvPN66i&r_rUJB@p%)fLMMuX!Cn3}gjTI5s(c^7l)wv{thBvZ^{^%;HHz8AD2;~n8=hldjRG`AT^Vx}HkBxM6B#-ii9z93s349)fVZ0y0F<uw^B&?=JtKH%`R{X!e!k=I1@-_iRIWMpt})?T+x5DR78XY?9~=f(6vzi@80f{ju6RSY~rRJ>P&1l#$cOZ@A+cb4*8B6z@v9&ZmD^TiPFJ4u3By8c%&?AE|3s0RVbVGbiWMh$8uAM6*F6`2K`Kfx&s6|Hay+Br@x3fiCu@EJpFur=7~M67*nxRh2Y4499vzEUiq<S^8lVLZe9xJUVj$=iUil|<_+mG$%{^b4mD_F0ES;Ig0SfTDg2Z}(v%Z?)=4W0ztl8p=*7B**^Y-vSJDVVqy<e)N_P$LHHZC<QI>>|!ge@CY&pzT>Vi_5u6J8Ngs|fqmpC2K2D@#fnY0AKPZ-@oRPoiw64y9e0fG=3||3Hq1b|hE>)lO|f}yV-iJPq>P3(aEYfkOTq-Zse5Mefmp*}FEN}Fr~g>YX{OuWih8o$REYnM<w4UX4zFLNxIZB*9bP4nXEvB5E*5E5)y;WFJ=W%YH-wyJUW%jq<JX`RWCAxF)z86%^1F>MJEf11avw6ghhBD98Kg_?sAL1YocnAibWKOd)o%3pk2@QIrQ`xrRtebTWz#japwAC2%p}XJ(en7Qg5|WoPTkwI6SuOLN0hrl^s7J;`Y|`ozNtmi<NIBx_OJ)cB+aW!)rXAlx{-GvPwFXCE^v`ZH|Shz{*0=g8Kl&S28edX9KTV2+jS)RY(87cV7Wj!dLhtY9%{xgaS$p>#%SH_yP2|Xk)4e9J8i~L1?r_O9{RE&G>5?566`+%99!|`e=vuPaY}F-WfI{PNfuyDOVVXMkG+BvM+y8FaLQ#tWC5}x5vVb>L%7cP9;DY2oDsqOsc<n;hE7uzQ?Snh(Kh8p-f2@YStjvKB{&DCi{dB~V;dtZw&ljW=Pe9HEKZ&AY=$L_<Zh1suT2NEUOzM=>T?~akGWI6?MGL3)Eo{*6G)fq_6ju?(%WX$EM|8s)>WqED_t_5f;P($U%XnAF>l*U%>#s*cy<9qr3gUK_jEpBkOpAOwoMvB`Y9&{XwUd;kTW;NNEec)<@sUz{o`+evyUG)YY7-pc`)Pe^A1!v-|o%zl@AG5z(0VWAgO}lrH_zjMP<WX0#E-FKLi$6dn&HdYA_=E?qC`0{||LIx!T`97b|rP_3R@lmP3hyyUzBSO^180VSAmij)-$$XwiADc&;J1T6_=;R%GF-h+<P!Z}26n@w&T*n^5BP*5x)%`6uDiF83;Bh6qx@Wi!eXn+JK#!_OhsbD#0v#Zr(DF`%;JZLZpQr}6~@8&KN%0m29vE5pQ@k^<3*RYf|4GJkvTqKcxTbAP(C^NvGu1niMS*#x1yx!)CX(A&{4_DI%O4nQd3BPSCHbVD@m?ns;C(G}+n(lgQlVWTbX5e&=Ks9QVYh;Q}J+|kdfa~wq5b%90(sP5}9kam5)+}|s07GAW~$ec8wUS0B-`FJm8GhU6I4>12sveDOJ<NERCz*KHenVsqOI&sJM_in$HsTt>dtd^&|)3AsgIXk*+jl;jvgLsw@Bp;MK$o7-59!M=D6>$%uWUc7P%{D)%^JbbiC3i+m2zeln93T{l>i5ysOM;jhUo+o3n-P#DlQF%Oxd7hGIfqqUDdmAoH>KAX^v!E~D+S;7jbQ?uVIiYJfD?q=^b<&v@0ewF00!*t4Isd3?@oVKTp*MBpf*=&lYFJ?Vo#F@AsKLlt|^A;gQE;E53m@T%3rG@gisXf(;9uj97jrmUIqQ@J6{vPt^*G<5iI`aw=`oo?ZvB6yB0L`<~qC2+!YV{Ai%GCkAzz+23mn<25>=X%Ul~9*}ku0Chp4{hPIMOCKRV)oiJTNH-enHg4XX`IXo;3cX_*^JBmz-%RiMckpk`aW!lty6__#o-xW}5B|6Y0li?NUTg#6PGNju3uHcT<V2(urJ@&5PNSP-`OI|@&x}#l^o4R?jWC%xphMLE2a%e-WUjwHCtJknZR{B<NR##!^!kHx>+>2QTJWA0u1TwD$&qjLA28V{c9G}igaMx%S>lzK3Z<(td%dR;PfYBe2EK1^^`inkxHF3|V)imHU;uY3?3i?((j)l9%W}t%3esKl#-J(L<0n{Ie%{SS{k`3tgm9lYfz2!3!f#G472SQ2*f=thN?j%IX*m%RLE$=Zlt?;}V%*QE$P?)WF20ViVmML?;i%+MV-;oAM(09Hku+|LA1tBm#A{C-(#I+FiaS17g2jR*OgxJbS%dz}ALhjOuEmGjv$Gt=zav!@q4_iCn7XPaz&!inrzp;QU&@N;fvc-`ZC!;2e>%u+{0joTS@C0Z#Na0-o7^mcz+ERlits};QlEkB&>xLwhCJjM9j-p}^rGC^ykQ(BOdOXn3O>D^~c$#dMh8a?bR8eg}mnI|?YW%wxTtM=CtSO+Pduyvx;VWQUG=SQJ?j(d#=I#SkT#13cX{{U0yChS)R*_wpt!T5KVw9&ruro>*E_7?>*TK=$VXEFXfl=hy(K9jfdeM1d<PTx}0dWL6S!+Sb@;6VU*kss|1{5UY#>n@P0%2W%fS>@z?;y~#%f5gteR8RjL{alN3I+*bh*;cUxAs?=5Ned0VFal{mp(uo`#GfAK-ODo?QLMhmEE#MiB-VJ-F}e`h^8qPp0!|`FT*Q%{2zh^d@bY%gWer5O}atbeBuPIooIUSia0e$IfKYInj(YYD4<QC4d^n7&<1Et2{^>0Q=Zb!QKfEmKn@xiypu8crI~fp3`cF{O0d{hEm?ManYf0)cnLOK9O0wg2p_0}HbA7s^dC(DPJ`M9sZv<NnVjI)+v6h8{mq&Ylg$JLIGKE9t7loXSD!H>ojGs9?Pt%JDiJnjp$e+-!5b<)6mSf(S|!6d-=5p#y(`D0%U&@vHhR?Fx!3}C)yYj?#Yn#?8e?FMuDlrCH64IW84yh1Ky`y*g`{E#vHeaj%k>j$?TRu#NN_VnB9=^UYM|d#tT8LR^2jkUd^5a36nE|iQ&7N_#xewl#^Z}DuEPg(ook_+4PIwhK9F35&!vsd{PP6}LKFzaJqhp?MaC(U4$)N&7XAo)Fj9JGkfI6kJvaKM)IzuGG7Nte;T)XZr)7+b0Dw>K*Lx2E3?3^`PC09v+?`9}ccTg-xK8{c$bJpdYMHaE;mn@~wkaXHfjLGEtU^Y(tJFhn_Bw)Tf9**^gh;9jydFsNkZ-F8{O<yRcKpljCbSD@m;-@6G{VUN>y(}JAK1&-Sea}bum=Pm`d7j6w%`B$OB5Ew{b-aEt)G7?Y)X}dARx$wY@DUNxuZh3%hSC~P=7=_&Zo~*Y&!`bTOdmIQh<=DJ?TW!5Ij>*v_c@pc;(c=9t-CQgNeivwS(o!92~fCD6ExgwdFPg^$)<E1BbL7hX>mI<&{%Oot2pTkRk&z*M$q0JmG;{K(~#viV=Y3MycBPdQ%uEpUapFW%M~JxlaY0cs~c6TA-pqDl6-<C^A`s+eHDF?{9AcT9EXB^Eq4~6B_;a9{CN_8Z1&=x|?ll`qGIze%Gc=EqEA-zOhc(vl{buKkhyn;yin0**~y_)R{0|--ncsiqi7$Q3G69ovs$EZyY&m^tZ30sr5q+{VS}tpz``Lhfod%ILSB$;hymAtFjcvY^GesJ1E>r9vNs4X?!tTYT7aW$#Y&k^a76(9Gdn2C{65N2rV=~L%o;)!NRCq`b`(P`N3CDfv+n6e{wf%M+7U(`77pf#(P2rd0BXa3nLMm1lNb*71-2uj$hP2wp{nOdbu?Tx~Z6jpJQ)GYyFs=alxY|L5pF&XbazzL(%XneS1*ZV$vs#vj7=@Wb+u>@)k21?678jIdEX_F(wx*U>n2OVhWCom-3bb2#42NGB0e%VN$%t0F@lX3AQv)B6?&{(4H4F9>jq6cLpNz8h9MswPI!(uxK!J;`C)LRy4afe5#I-=?~As48SmmllR5aNCZ#4(B2;UzkUb}^eZp1>B-*qr6f>oZIZMefyn6P3yRJ~>oSLrG0{na3DSTIBtZITSrmUJ71AZu0FsP;2Kv@%3*4)meQq5Q7~wWvCZ!JrfcBziP5MCzk1_hIjGQWq9Aq5pBmB2h#JDkC=Fvd`H1N@;ekaC`25{HJcT#Fa-;CQVw|%=d9(L}rYnkRbo{Y~#kG>S^PD))&f&5|Mu{@%3>I14Ozi+@>I-ubc>wJ)^g2MFSXb~)Lu#3=Vafm)M5+t1o0`&Pq4}P~k>j)3i9}0><`8zhGeq^^f*K7$pF;W6b<=9${hauwjziw_vL|<=KEk3+zI;;vOF>4X3348li@q{oee**?Pg%a&=_(8p(FSHxwBx-tk->2TEeb4rXr}slqLAml52%wcR6U`Ec6GJMJ90-^|oFOf3yM^ya3PRXkHTOkBr~VlB&U0-<Il0>3GV{%-XC1i$pK-bHAV<3E>_G}C+}hb=2y)YeJfYiB93h4f9wLa+^%Isb!?v6o<rfnKeavJp1G^3z9yXhP!vto=fM17MNEf=ZK+@Ip7ZofW)-b4;xa@;|Tn)n6=^%1)C&Q6LmvlNKD~&hAaUX`)<Jbpmr4SDT&*}&^B7g@K;{Y^m+=OLx1GP*ePJgalE6~_<STTuMiVEnYmS!=sfq&`QKy}{gSzznVG0?}Hz#S(g4~rWgxSx7-)oaktzn;If-ts-%pPpLHSs1_MLB8&Q;AtMH3hQsH=dKO{J`&C-9>DAKk{X4SQdL+z?SIEoY_r%r6AKUq@PAB!)B%R23-lqg<m};yk|G$!9J{ETF@c&6zUa;ojzog4SnJJB<72=s9>?B)gY*vSO^*vHvi~c=yFoA>z{!q(cp{6F2xTrPG8}v6lNMR?7OE*AlUD3%+viuRAeeDS7cG-N+)st?av?6xutzo20S8`7G{zj69t8X3!xXy(hX_dHiOR9fu1`VfgMQ&<byXCb4E6{EAt?eo{I9&5y_NSLPq7<rQjSd}g0|y+=(Wy;R|u*VHS`~zcPAsJpOIi0liN;i++w+eg{jWb;z{KtJB0+99N+k1$qLUdni`hCZ^-@re2!F<RcCpd`ll~em<@XlSVy1ehu7!9I4?wHSxZ|LFk~D{edQQ+no>caHb+L)1jeZ29h{!sqh?#*gKL{*C;x;A)L=|PFUmzWTPli7kR*!UX2l#K@Zju=64jhn-&&0be&K99H))B7{(5gChAJ5boO75$_g!DaH8g69W?z`+#P^bE;L-MFM^xJfbLr;O0NBHfjtwCxAz&JKCp6_q(nN8G!L9%B=g%s!W(4kF?q7`1Ry)~T98<hVuVrDV8ZR~}SW(IW?k+JExH~8xxsWhC{&vp35GUQ?lt-70eaFOeE3w%E&`;tN;pa1<(U+Lt>BGJgxbCO&8lv4D>>GdyslM`t{i;U^T0F0n+=o`Vv$R@gC@E$%csvoBfL~>m*XXL!Yc`vB7qoXyVNK+|Q7VmO;9toa<IJtloGd0go?<Xsikpz-*g77S6pkb_?{A@+=}IB!T0#H=6nMV=Z-6Rhkb6`l2g%2{RZc+%ANSyc8!jOCD*zAhc)Be0#JN<lfkAB=TGACsS7lo{YFjURkx_k5<#dd2#<D2{^2vXQu!02bz0cC4s_odeh}Wo3gX~@)m_ZTk6&|j0393Lf8_w>Z2CAti^B$9zauU${la=zgib=A_Y2lUt=KH(sndzQb@Rf*`DE+t6=;JzC1&<YgjobK)YGY6T@og2SPz5T7Yj%87LOhf%b1$WTw0oB%_d%d>V4J9wxYWf~!mxu#I!2k0jUWVaZ!X@QKfeH4;|k}K92f9)v4?bdO2p|Lt@Af?Gj__6(?J(Y6In?ZW3mv$fnv%_VnWwwd-CG2LZJ||i$5foXaxuX@Ly1Sll`Z}k+D^ZDsKB@fjJoC5e%@{8`g?}M`bK}i(c-zl36mqNW!m}fwtru*iJz#V_=nEV4;)R>8%0V2|j{k5$GkLc#5X2zkGvmD#Ch<Du=QB?-np;kPe{RZ<Gor;FR|Txk82j1U>Bt$s7jo?KTeT)Eu>eD_li-(1Pf)dMH6|O1F>osZ_!o1Ovk3Aa^HN#O`T7K<_~_(GHb*_Td*ZkihXh&Jr3txaAK){05xU(#EirGotL2^pKn*Ek?k%wHGXg1X9WYmLxQW_UUp-q*KqJlLF#kpO|B53CmiJM6lRSMI;*M6{VOLa%P(o2UJ~r;U?wDn@~UEBt2%&$}tNc(Z{TBiW_H*G?EmOaF<7T;u;nF=_4|vL|VuiV%fr{6>gIk%n7(5TDeNmfM{-cP_ldv<^>(C6#YEmqZlWKeEva+H~^6{Y@h-0#1Yf_&^(&6p!4M&|7ru^K)ZT&nc6}7PX^XAMPi*u)_pG|?X-pf9HE{GJ|Od$S$_}kK%UCh?H}LmTiD@VD`t4_ZkNJjet{H}i<Oct78?vhj&rHkkNcWCNIbpv-IrdWPA?1hU{9|QBf#?a+No>V>DYVFxNnV!=J%MD72!4}m)HJ!^Sc#A;i`6Uz_6lhjb0!_@(RDOBooOeLIyZilc3imN-|}yc2;8NOYrkJ?#zb^KJQu^TFY+<vr=g3Uw##Ua#-Mb?tyeyh4OoiHMXOuGKn(TBIw+aN*Cg_k_Hosr5Sxo<q=aT{hAiDk$7=y!f5DG+Vym{Eh)uz`Qxr%TH`jJzH27)$$L7QFPbl7=<rz4+#zZ{5jDh{zd)Q0g+GJjUcEpGcKmB0p()|HX>^YX^_XG>q%TMZ^lJz=W}S3_oVO{(M(((F`9Bq2-Q;0ELHhJr7kwY>FS>MA6z>|n;Q&b7Jb=0Suri^7u+uUp3Fjy*QK_WyxGPyIs`4}bqb{+mQ}d=I*UD4s##jiMY+aHfxqo)?l1Pa}N-iTnEK(i*T9PnJejp2{{N@P^sJz`lu@<;)UEWyY^91}Degmp8<C~7>%{Wr`S&}EXeV6wrPuV1zQ|A^2d@g5C9Rv?0A-zV(YHRBij-m{=GVy-}pJ)8(weW(=Wci8>MQnl5JiBgue~52A{1fU#s4I+zx)YBc+Z;!^7I$<&&@z06CT^v4WuEitbUkK9>FckUUaJm=#9cRon6)S#h0PtDc|&rB@{;oNnN~tzom$m<y0p@Arxnqc)jGkVoiu4jwCW#ixJl#^1&OD}$0^dGP;mkmKY!Em$TJU&{GJiTwQRej!JiIn0A7A?N`R$v^QyujOIJwhVY;;6>1@1{?8(ZX`i9Bh0ZPVl%EtgjIR2336YEX^lBUw9yIWt@2kxJbrX+eofx#MrKbbks0cUx}<VSR{C~{zG(o$gbN#ztWr?b`I#xJXd;N_94Ep<#zXp%|Sg)1ZMG~kYKQ6Ol-sE0!-blL%Rrl6LH3lOgg06ncc<OsG)pweE{$0D=8efw{aot8i8MWU3x7G0!|`cFr`AlubeTL@AcWaW>)hdpc3_#qTBB+Su#@s6bSpExv6Sg6qRdc!;iQ8`kO3qra4845*I@@(NTX0d!%Ws|KQ1mE?nz>RhgsH+GYsE4{{RA|^3Xym!;TulF>yAc0UVJx85#K#tF#;&_hCj(URLr!{Gw&MctYu)j8Su2|t(Mm7waajUH`UZ&WXDB5*<T?>h0G6Dba4vdvO0cP?x<5QFDwFY-ImV?!48j}^y5GkSH6f>Sw(l*4p4#Q<kT^;}W8IPBH79ARh9)4L2%8_krJTfNp7j>QUujZ}sU3BJ^i*Z1WJEH)LXO@R{7792Io$AUoK%rJk_xJTaQ*i55Be34MrcBcrp;ftCY-(9hh`6V>+1Wj4OhnW3!8?uFdw5F4aT0zS9nkBIK2X`y(L{d!t@zvAvF}tY3mC8P)ENqp4|qiIntaHB!%?5xo`gG6K_ZRESlefAds2r;27MpFaNNj?%H73ybi=L`bEZ^m(4mN3*hyDI~9qSn1#kwWR{WfhR;x|5~rO--1}mRRUebfVg1to6O*&s<Yev!E2Jv&%@RA#@EsdpFJRL^hdpXz{L#e)p)qEq2d_azhm^6ZuDvG)bs`Kg_okCZ9mUxNh_;{5?j^B^BQHnNT!>T5p7Um%phxc~3Zv7l^>1Bg!Oi4*++%eh)7-pbG&?Y^lnZA;uFg+)!!-&5vM7e8`VZF(^Ng&vw<5g=V>23p45EGWe6ZiC?BT+|#B`lEqdUPVs@BxXwqHl7m5yGqs*ZQXa(h|57V@CasbhW#4SmG%z*Z-Sq!z-6M~HMOpd8nSICeS@A6CyMpDMN~-~}t`DZ13HC_59L2F;H>*SQcz(>m2Us*r_MWr<!4j*Wh#5BLDgK6vSPPJ$PNim4s7{RuZPy_qc?`W@V&bnRFNyV-n}Q2Op~7=snDT#bzlC@~^(iejgLCH>EcegEAenHXGmAP`d2oQFUdVl<et)1QBLy8<jOd{8kYSq&%pKMefprF4P1Km$Qiw*_8ilXlgT<yWETWhsO>Cn}bSwHWpq+bXVrpd#1JuNRsQCkEmiAn#|Ye$Nys6k*db!+^&@AWr@?={n?nJ=eTD=<oU-*OelNp%DUPEmz9^u(O-h;=7YBv%f~TwtE4yn8_3}>#HR=qoY$vX33`cQ+GKbpvIpGW^er-^_B4XW<GASLMBWRF`b?wKcZ3a!+KKCv|vg5vYzF|U(nNx>jL%TvAD0vF(XyLcS+$FNZr5dp{;J6-T`7Xm~`TGP`ge@tg9vifdXGPUn4*R60gcKDRvdwbA#{l)1C7*3}tn9b6LYT7UXS04M(^O?#7!NusG#3=0U`oyWrLIerm~#*7o@osh?LUZV?^y2tJKronGik`bD#zrKdQq9XN`!6hF&Gfc%)^1r-~5H(cr`dN?7$ljMHRzIQMdmp^B((1Y&Jm6BK}(ykh5Vl^(^(&!iLSH_I6&XNyBpaGxk6iMQQ{TGJnEp15LUZ3%UuKd6bx!d(l8XfdVdAbrDUF6cUx(n2wKm<P<M?Jw#MectR2DKu+D6pSgN#Inyb%Iecr=gzQ8;9Bcs0MElwqEO0UzH2;4RPK*a$?&Q<Y&mwEsvG(-8}G9QV<JEji6^!G+uD;1o(dKNdP1PH8>Ub<{AwZf)>FQObA+xmD&v4i(p~YxEmmCLxolQr;KPsckIvBU5~)ggDdqA<K81|3bfNTRYZ(!*)}7VAz)a<K=ZJBB@FZe-Zu=iBZt0-X{?;T#g<8z{O3XLVzm9N{?8I5klI&*=N0WtVd;hYJk+Y9aRFL`$6^}hC^i=s`^b*J45vdmIl`~RZB%twJ@<;4!vvT?xp){HHAw1)ksvj8e|C~zb3m!jvxZ({E;_C@U?oTvBcd377pIUY44xrL(HMV(3@sFPX5mm9jus*g{&{(HVL+~lH<R*G4WLp2rmS1A?EupwIrluWM#$?qIKdD$Qk-6(&FW4?RZ*P8{e~lGaUfI`3P2L(-)x{b#ET&5d5{91judBqC*l<x+1T&k6gq#HDy~LZRu+?x7Jrsgp;DZr>6!x~{qjY*(SQxU!5rwyIsYQ}gU2py8wA)Q!Wxr7%dvh#;D*je6tc?_pDHR2t<e*%I^ZdtQiX~wVtvb=YrnRZk&rWKwGB2GWa0e4O|EL3Y`(6JGB}dAv^hn=?^sExT5V*2W-Waaf|~C%b>HXjLf<Ciap318%}EM?X?>1SRxpy15b9rMzET8W+}DZ{WxV-{5E23;4u|D}QdX{6FZ0rc2Ewf#GG{sFZwMX&yR?ddt-@AQ)5L|-%J#S|D{=a=;v<dA@ouu}JvIVntp7TgrPjr8NbQxe3!+?=(iGYUv&AGBsoY)GV&fcoLkX)OL~HM+8JHf(qkpwE{BX+(24}<&B>qpOx=O2Za&U{D92Lio_OZ}|>K8MF5c_vD>P;8iIFP8hPu>U_1VmAQua8j1%ra@CuK*sv-Hiphj;PdVk;hEQ{}{%czi<Ey$^o5V9o)qgcY|MA{~NTGCV$j$h!GssDI5JYQ4zR8Dc&3n%TXtH#*VKA1~_4eq?GDuRwk=`JRoO17ho$TRk4Z89SO$W4GE#1yg?gVZC2ULMk{|?>fIrz205ro9Vm>hO)P2IVZaoBl|~Ok6QMSDLPV%oi3|=Rbg{gW^eDs(XaMvW(dFdnz!_4o`SZWU-MYAD3eas$LYN)QZYKH4wGH2Yan~e|3ocun&_leUn=a^|rH&pVY55geYNpEHeIgS=Ib7e+ojlLINI$*bNg3R5D&$m$kIq-^m>Djxi~G&_4{WW8P&G)(5hvD{=HE$S5QQiByh=q2n{<=~1c{3a2(XjB2X3O?!R*^aYrXUGHc^GTO|%FI$1nOx-4ct;lu_pyqTQNwHfo#(blSJbJw(*Msgc@&de&wHyVgQH){GDpp0Ingy;--`q|i}@647AwC0QJ;k^MqWxwJU@hwu4@gcQP2LYF`=xHb{VM}r}67JO#@i-@V(Tbl9TvI&h~*BOV%%{)R7j!tSa;!XcFX^4{W?9ghS9ZMx5{0k+W_NuE08J5L7`({5RH3^W8cYqFXwGr%b)d@I#TmJvj&Z1DTO&pC^JTqyMI_%Bx%~e%2nq(b3IR{jacZP1{rTAqS2aAtPb4PjLa_YXEfKe^*Ii-KWhXkfju}?5gj?+O_$1C)c6X`0TpBA1E;eijcIX=1o%x)mGb_k{Y3f+VwEs5gkRIkCbmSep}&*r<6YZT>z5)pnxHGnV?W?xpZwxrI_3$UD32`6yCjFs|5WJxsI6yN%i_;nu?7)ybVS@p};?uaE0Jk}#CFb2bJf0gfwJ0l=nKXrF`Ebz4RY8nra8dR*p2BUyvD&WCa%$Fm$!pSJ;S{1U<!gY}$m1MBKGZ^I-{I<esCE@mfAE*HLWpob96(hF0J<!W}K~`qf8;J0|Deax*TWELJsir@vblw#Sj2-YI=C+UlzSphHZrRuLRR!w?WiZdKq{?Lgy2m-0%$oHi?U9WsI1#yJA<R>C7-K)SC{hPDznd4W+{t$Jp8zX8Sqxl638zDU<=AE)_Pj!^-k}qzI<a2BL&&7CZ}7M4I62u{W(Mhlh>&I()QlP97gnFVcUIDyV{ehITl-ktm0L^tyNOg8o~Tl5>lVfYEs6jNbIfu$!^%rwy-#v!wcD$a>ln8Ny^yfFnsvV^xmo~`yv+3#mii4G*SDW@tY)m-`q^ML-k$xSVO&CYlMzb6cdO-Ly7$>i)6~S6tVYGbb)hDzzfUHu-=%kurM}n@Uu;rhozCyj&~TM;p#8w4I@&CpN$pH4tBEnnAO#{SUfM`GtXLEZy0|o>8Yl&#ze~5GQ?(a<fHem;dBkfDu~ufD&mj+?W-w<sD>!R1mf7OC3=C#k{H9&Cc>ov)B#vC=rYnYD8$jsj)5XJV@`%93KL&8;DOLu}T`$(moJ<NIvIutblGHH-`|E4`(-p(tpA`RN;q>0eGg|m+3pDYoQk{$MAQ`GF1B9#6lMUF6>HO0;{$AUGkz=ikw0H49n}{;Omv8L-sk9;<h<?IeKCQ(UYTtM>$i^)i$)~f-diT4I8hlB*nZVQw9+_9yyN?Y@!!E2+LPZ7(0jVmOR4UZHK%LAi_po$8_MrY5+9$ZS!L)ex-tokCkmFer^&k5*<L)d!!!dwDA}oFF(XUf7KqtikC~SAREQ~t{WpSyIiw>XIq23LwG3JPoQvX&o3+ow{qT<4h>os>wC-&C*NnB&9IuS{mGg>!l6d;-jIq}I6HR0!b3*xtAsm{r%>LR<;tSb&<v6Y#i3UZ^C;>^{ezqKpY7!`HJLPI@3WF#9aS9#>PCUvFVw;2)5{1}CL$RVBE3Ncamk^MuvbL0%%`(@_G_l2qqF_~Ii3H`Rjgg*XhNP+MSfc)V-X4xjTGaKvwrF>M({67uM@RiO7@Rg+Re$hCWacGFda8MXceA*q<Tb1XAZkD{S@heGdx%EK|h)n4sOI|+dMU*Hz@-0cs;51Y6-@Ecd{-o6jOpmwRpUvwOZTGRd_GbYtApQVK%JX!SOC^?NXrYZjAU7ZMrJA>SHlKc4whRY5h;hTeiI^TbQ|2V{V4|bH?3;k58N=cvH|UMI9N7xAU1v<|h_9|<?+i=xXF}Y}d@kl0$etX2lkq{^^L#~nUK!vK0JFK|8PV*!oqDFeo&loZtvmH0?z>X=Ea!LoX^zESQ%uGk$K@?eo;_b)D(%<QsAf1ky%g}xR{a-!#gEwA!yr(=H8fF8CH{PlSg|qkVxSbOnvJ#V)Nl~8Ax4FJJ5%s^5oW{rF&m)NTBjwXxE=TqJ}Qz9K{pob!Y*dUcIbP*ut3Zuo>~|ZE@TH;XM$O4?Uhpxc6{lKp$Bs!9TFSfed*ZLlfy&+tw&m3aQWpDLTyMxlV+ce;Bc2%)`v=cCws(Q1n75Lrs6eK3_60s<J`%vOqRG#FBPWF$U!B_n0l!6B%@b3E^Dr&XQbZi8$P0j1tcW#+emf`1*_-iTka-Qk;d5lf_JnG$5ROeapMift{fCIiFvwY7|{MH*NC{<_<g`f@J5Yvj(vXYvtYyKjo^H&V0eS&VsJHv&99w&uv_RUTWo;$%pRd=2J{EkTUoToED;TbGEkK4H#OO*s{IKWf_If5#$v{^rCzihCNh_hqNYLtwPw#^$w?gkQg&mjGdlsasAEly;Wp2G<oPN?lW~MaH&@&7U|@G86sTON-{{Vpgr^`-Gh%SXx$`}6QmgG0l-30wJyUn+%^uV?0n6$HnBCbF#Xu>|0b%^6#@~QJ<vphk8i8E7%faR$E2)Jm5+03_1;1t;oz-vWU7&eshA;S{L5QO3s~R1qk8iZ(T6=C41crq*v&c_kXja7Nwa-LMZjGUZVjwQ7Fc1EYw=z%&p-HiwJDG{0=8AL(5*{DLXN<WXaup{>2bkP?MiLo$Ba%eB6?7=7Von*CX%k_;S9hJh|1;nd>=vEyIk7ncnj;O&mkC4*0wo%=KyY0OK3N*%XoBOSoKZKM+#1QL2nEax7YdBHbAz4NL>{oj+rO~U@rkR%B$SjBiHLgxif-lx{nH7;`pmS>8(AtSsDIvFZs57b?5y+Hc<P}5j^aMvUHhWD>R<BkEzR1^vYiBaXo(0>v0)k!nktLX9=O*v9#dbCSo#Xgo61uV&5F)GV9IonfD{cK2p6?k7t%Im{D&^%h=<w|orLae<aE9j+BW4_8JJT%>!vfs6uA+im)9rxE`}6?)EQRYY~DTb`Oow!vC@+DJM|!)n61x*o*R!^>#ZJTS<Y%@$vx(3m>ZqV6BxmVSqQkSf_Sv*LE`l_2p%ki*39xd4}zWd%4)Jeb~+;ku9FJ9#USTfVO%n|Ek-{;7MvtjM(;c>hV(kC_Igf-C<SJocDAmw#s$H%LS&@9<o0p+paGS_oMPh<IsN;$%X1&UCthccZ=Cfn|2%U9WvdSayUy1M8rV!OdzH*fTmMG}8!Y3<xIyIl$Q?p#;8~v18mA#@k)#2>^N3ay6Lt70o~EfG`3>SwIf#(G;$N&4SK2BvAP!ZQ3ESX;n-3K>C}eQewvG?V{CW<Xosac}770Ue8L;K`g+Doa8z|WV2IL|F8(dio^tzeS1ILBv$V(*C3L9V5*eG_~oWV+>*s8}wXWugOT{o7{z`{VVVNxgM7CAfgOuPy*^0QcT;o!j7+b1(hVk4QOpO2aNaqV;K3H<Q=<z*^$wb0Q_C*meYhN|<NOAm%=qy`+>Oc&1-(4B&0v;t{RxA+k!<gwtTm1oc{htlOU5m8YNfFWCg+usXoSAz>wdj4ShsPjaDu7kDOV{a3U6D5ndO6V0!5WmnQxuiC$e^>hz@)s%p%{fZz-PN6EYgjH*HCl*GaO{<XGw%Oo040Pjb{V+nR-ZdPbHxFnENdmPl8`t$e~<>0`5CO2G&?zdFxw$qkLB>f26I+As(rw`cieMz#P}00Z?qYVbqxgiN%ehD3U00v>kN|rsvJPjINer@^v>UI;v3c@Vc59F^~f8@b9f<8_krjWm^yB%sEkWl%2pE$yf1Hy6T-m5zj=m(N9Er#YJsy{q8RIj@Wm!H$=8F(kmlAdYmBJnm3@aId?fkVcFcUYhZ^`d1KfnzjSR9_s;EJHL;K|&N_KNlIX8MxQ<JTD0O!y-H8mhzN`4d4GAUl;=d<ubklt=NV5QfiM&8xlpNs*n4U(zM1pg0Mp#lnu-X*BgTJTDSymGWWE)q=vXw%WgU1CDyBhcKcj_W{$Mw!0PdYxcR?0isgz2z><Gri!>7kRXIJ{Q9Yw`w0$nD^QqQw`nz>k%c#ZgFBj8P~zPb@X5mkkidY%CN`ZZZYI3annQ|k((IA%5cSS3X0J!SKuX4lD$XRtgEPLPpozD5XJUyZmpk2+yb2P`LMDFWc-}&grn@!rscd@PIy;nFK1H4Yl<cQ7?$j{zz?w^+T;xu^dPKEPhMLcrjtZV?NxcU&TA$;VL!c~nf#9Lt9XL&$Cp1AAPjV_Dm|D(c*ZT2!amDHZAJRM`d$&~(N&KKcVAz<$WX2AA+yN?o2roMUa&Fo7}1UvnLpJ;UqW@gXmRUk>kH|hgd&jFEdUoxi_8vJ;P?-^fFyW=T=P>M#$8IS_beo0uS4gK`emK;uyJ}P?+vDBSqUVCPP&3gbTcUz!S<p9ig1p|{*!J((sT9G<sM3RMkH(NfEF5oaEJU391>j9gfen`fEZ^0C&#UV|7DUV1%sXJBNK|TH_npyo3t@P88#&5#IJj<l-G2#<ALw1DyzVYp~s!#mk2;0^34nYA0Jvxk8B+_WiJd;#G<n@xvloqJd4ZU+|U7p40^MFh3&Eu2v&Vwz*2<5$N~Y$>g_cXTH#8Xk(lh$ZU5x^Huy0uGo}O>jQt{9R2YC$5sT!B3q|nab0f{5@<v-`-$Q1c?1o8R2AO)c_#;lv7eVe&v5jDJ?hYP`SG%%jm&NtY5Kt>DETN}bHZ4j9jo4LnZ$QR7y(6@`J%TS{RtkLE?<p;%c*_-m1QRsf7_##Z;D0khkck%OV%dX6Lx`t`oTILB5;z^YgWg7tYNdLVgXi@Fu}UfFavvHg2NdW*5`|Tg=|>C?uelg*I5WUDL<g$t5C6=~(0kulO<~60;oy*nD|tZ#qoWqPTQhN_Tn0qtuqjqcmj0D0U<HQQK$d<t+s{}u5a9B%fZIIbP6)w4&AOqB)ol%Pl*Kn3Vft;Tu*-Pk|D;YEM<M1fv7!VMkqm(Gr|Mr<$lJB7Oo72i97@3JSso2>i2!FVzCz}*fr49yi_IdU%eYrwE}~w}1Sx7zfKLUNX1txkqqBIaqgv}6Drab;i%|>Q4SW#DC14VRKfH%Iv0HAmTM|Wt`SZpQqpILaA3;h@NeQjLmgI6-2K*_-W|If(fxABpxB*4y;Gil7+(kG}Lyo~5IMxVSKw+O?zC3pL3+VxiqjC&4dL}o$qm;4T$l6PwQ|!#KX~2{%Pp~LKV?EV3oo$QGbY%X|$-%lQn<wOS4Psyrq`+-)MQjXPEcMJ?&xjH;pUhQ*Rin@~&tKcfDSi+IP+Jya%GTr}JaT_!+GvhquE!)RkIbhM#+x?ymV>?C${z0UI!c1sM{yJzKWK?6esS2F-?7gA`tLJk*2rIjtyozuka4}z#pQzJ>4~kcrzu|>@vMnqlLi$xCi0KH)xO4sKx>_ZuxG}w?s}T?7F;G*%&Il91tR5h+CZ}bsobK0`aVn^qnK$Cg#&UOKYJkYglkOG$vqUF46#-gpJGRL4>A7NULxGpXnoMa7)#pN!q?<*TSL7NSef0>xz06BJ?QJcg*(W?1>nB2$QU8vLl;>x$e2nGGsYz<3U%;X`G|}S0!W}|LyfAPZ6h6h4q(t;fjU&<Q#?npk{@gc=^3)OdMJg|f(xu6(o~y@&|3!iVYIOBTDhB4gyHINcV-Jd9t)GY9Ql~^NID1kr6y4T6_1oLU6;jM3GVMSA57om)lc0OlBPozV1|5jlR}^9ga|<bq%p+|n@B`<$loebGI<YQfy9KWWnn)a!!Unnq3RLL(%p=GUW-V;dKd35l>$A!1A!O&r>=1`?Pnju!@d#Q&Xh+g#)@;b{|;_^0S-Y1_~I=x1>0vc;C|S$<aESiQ!DSx)t416m9r2@WXI1$_y4Rvh=c|BoG4Tl^k7-LY0O}^E}K~MB9pQ2@W_^(S~hhPmbQy7s|253GJ`p)ado%pfFuFw1}FkpiBeQBXuJL9Gr3jowR~Fm1)0R6e9(&2jRkG?9F)=tWhB+cw#4S7dE_<yv^{*q-_cw+<Y3w0VdY~h(S!5|O`MV4$$4W(YHwTs!1s}EF;$0DBt1w&rPFw0XN@yaf+mOufE;5XURcZp4kBSFBp@hkOX)<C<|q}kT<^X`{;N(P|7Sj43|$(B&TgQS4WyO}DI*Z&8{38|o1(wtFBG#?12)08v#s4rIu^AWmAoRO#i&*S6G0&R&mXYU&c@e5p5PAl=Qj8j@u?_FaL<bT;nzCE0$L;;Rw*IL!EU<WT;#)-Y9(wv?vJ&|KKcOqAf^v*TxVWvV#@5_k`;8zK<OBumzo+w@3;8AmBN%vb_QekOO15D96~2@47k0leW|RlpM1chLZ>5&238I~e3sZA&HV>NiW&d+UI4Z5eZ;56vn$T@R}oPepnvIK9njmwr;r&)lnYhu@Pd9(Joil{)hbse@jhZSEQPwyl-^egAFI-OV_+IFyVb~Yik|`nyqAKFL|f%gWNVGZZ2N1DjHPphxWuvI>f7XXPtM_SD40~TH4gJ&<FrukyZ^&cl+Z+&WS>)!ka!FoBgxI?T>bN$`yI=*ss$oXJ;Kpsd|ceTa#1RCG+qj*nY;PrV{ZcW__Vcg6(g4BjitS(RFU+HRRFd`?Jplkes50%@=OVBev!@oGmxep#_lYJ18+^-uFdHHA0mJi8T*6|-no|GgiDKkXY(}Rq^@XbT=8Shu>~h(DI13M#=Nlzgh)p)B>+fiJvJHM$VkBeVm+sMK(%G2v}d{n<2#`gbcNN({8Itd=-Lx8`UF(wpDIw9im^sN+)qB8HZl$40?YUza@+vI-k*q_3xTcM6dNHK5O_xCCxQULX;>ZtMK%MV0nQ6%3!F`I6fe{iW0X_jW#sUsjDAen&lC`O?~Lh!QO9IgVZXSN1AQ1{1}b0XyMEW}%-97cUhV+-ke?$D%(mG|B%T3(;2M*uAs^z5S#NnzHyzd%c})+?#P^%q<*UCGiJ+1=O1QcS8x!oGXSK*-H;F45g%AX_)ljQwX8Mz!;z<LlaowbhC}zf<PFVZzP2*X3^MsUvHQ_8hn<I-#G;(DK@+j@rl$1<wq*uZ0^`ObnQDy;KjbL6JZDY-z#U#4qcV>5^wkMiDNKCD9=Ph@|Qz2zRL9s@&P%!hH)vnPN-He#Qp4Uu0EvB7G!bhX4s>WDEqv`^1lJ%cHL?nyG0;KO<TQ3PdaxE^6cX_H?n7;fnWNmT-rl5#`LO~ISYcJ|&zYjIbHU9fInz0)I7q_hNa3ej8_In32=m!AF-mvXwfeO}&fQ-rw5p3^}(<3}*6Ey#grV?SgJI%%5Z;zNUz<hh@>#x-@+sH4lr$z|FYBM}s+FtLR%GCmS(JuW`ZDM&H@5;+bV1LNM#~qDGfj{j08FEw6Wug~3C7q0E`Rq*m)bo&7a5gj`h{Qy;_-`B8!Lv$AD#HKhGM$!7s?RXgHEF9<<)nlGtl%bo0dpS8{6ZY_0y2RZOZ#OeUx3X()ppLx7L7>UvCfvC+U~wj)kGozHMQU!jeLzbOlj|2IC0~m8}2GE*6)j2Fz}2)O)W}GD+nx5so5FPgb7cq0?k}c`>RK(7}Hmw49@O`7rBE?p`flA-z%+>)pcDiK8X29fRvRd961fqIR4_1lv^<p--B2H8xTFm9*hny9RNpmEX6$y1$3bomTIul740EFE#S##VT>LH5_IMFsgMRTXUY1?PVzx2ltu=XFUyz_^6a=UTeqAu5t14ypGc1wd4oxBkD!l%<RS_+NE1&dY9-eoG`H9w9b?8*8{`7W4RUEkBAlS+&To(|4&fjjjN%~Ol2>$iXF~+yDF397RBF$PT1-xx*3Sn#LT-F&i(WXhzd?B|&WDaacFvPmQbo$I3ka}IvuL`g!1xj$`T%=sea98GPjzo`kx7O79UyQeCGA1@z>UJ2DW8fWycGii73cUFr;nol?-A>Dzs@k&(-<hX&|`a*frIQ%eHLbcJ8Cq2+yul#c_Q;<j0OOb8`C=vZy8s|;cdwA-(7>809@C76`ppH?L`LaYJ!YiWmgD+enwA6QG8OUS#R99i`U%2s>Kn)b=xk7Xha0JLmhz94(;VmxtS3u6@5I6IWkq<XRv5bQxAx`#9-l5u?hQ=;Oe!zjboiSI4>`n+mIYA<MK?z`+CAY9Vce~Akfcpj(pT~%eU<9MkSTsP0?;EHxWLo!e)ay?HcitOMrTGTCkMtukYnr@-+!S#hAoz2oN!J(1&AqWOGD=29{A+#;k1}LN*^DTJ7cS3b8f=5_`Pwe~YmVPAWIazRmCoL~l(zQ2@x$C3oi)79{Q<x>^1oxg$?q1&!Shp+4%#X`$R4qOSs7FFJ`?&MZ}$s^lJGFEt`REFt`-altTzWG>-PVo8W})|PPW(wJ)_R$q>Irm@VRi)T&?dJDj4r^p$Ov<LqQJkQ9kRmR?;PrCZx08Fg_ICMV|A<Vu*4B@&h2{f&Oa^kL3TPX9#cIq4>c<j@c-}++lCitmb@mMDOq(G27y8-JlA>2wP`G3r{+YGoP2UuI}Gp!3@Rp<KYaAv-Ct~+{I?BHfrCX$<jjHU0UYvLTv3PL6=j_;oPxik9ht&?fSEW0<(?&>(5{PI`%pJcEx*V5No#$%D!#f;{?9-$xr8xv7D!~uw6-Xktqltb$sc|8gasC7OBT);~`k^BVu<`lg|E5HEMY~~j`YdVUv5CuSEJZi~PQ7!)o{7+hzer4+h-<s+3G63iGh$))9+U1P=)6R_Z@jlk~Aj$46f@0r!bz{ne{u;gZe<Svm;Lo_3$&S$!qS*(*$4RomLkB1V@8ovDD2Jc|yncBheR*FMlz2%H$fajY3M=oxqKx(NkjhS{Dm7EBbyHiV_&h0w3}F_GOG5X<-()1sL`?C?VM#PzWqC>y>`sw$m<P{Yqhvy?cdU|5MBYitE}m3UwM029QI__gPE=(`0`&bWW*Q_2QlKPmgIwlg+eFEUZMkFA65)5FhJm4_FH4N~PQ#*fgm55B)+)dTY>E-aO(}T;8H^~duk>H;T1dc%iYYu8${}?Et}J$EqT*9~eVQX~fWe;P)B^SjCDFh(I|W0s>UjelY!E6pho(8}Zf<?_j;+gQB|I)D6KYszzgP#G0=#363R7?mKxLgz(AQk&xFbs3xi0F3gQ|1lGLSD8v1UP3h1C1BQ+ePhC@k%K9m}weveBsMGQZS-Xg7ACTs|T{s<aNUM{#ZBiVDcDy5ZqCr#cf!!X5>rAIf+)FhnPMmaGnyklrg-wU$JUlB1{i5+;@FdFjyk?aPP{_bB<!DrotLy6{M&qv2>UUJpWfY1wa8&ev_s57JTBIRh4#d#VvelnFr638y|&Pbmql@4zV~qm7L)yH^zfD}bbM#R%gS{e}zlq9nSQ`05Lqj7lE+v&sK21SnJ*Jlv!H5Z5b#>xO78BAP+ZlP>pOB0hNShs0Dx&#3A}jhO1!)sl5?+(>v*k<EL36O5KKnDvDt$Qs&P#Mkk@`pCa+?gZ8J=ZGfqqv?~b@OoDxzN(*j`cDTt4D)f#U3doLOh<6kZ0!X|wf`hvrJ++lXS|;^ItmEgjTs`#Rx%+Z5+$D^$pWjT2dFSpfpuja0(P8RbO5T0GdkpiI4Pz1@BejX4haBQ??~#C%>2@fY(UQ-&FXVE%JHbOA&&_LI9ZwV3>D3k2N=0WPpt=>nt&%x&SQs?0xMHu_DJm33Vcd0OqJzgJ2}e=^v>h;wvG(85Fa=F?*yHWAaX1#dJCk!oPI<nZ$iY~^UT^rWm`2xF(d^=h8WwCr)fL$I#sjeK@j7eQSS5PQvB2W<U)D@>}iJ8qjts)N_0?w?`{Tt=bnQT6Y9=gk;|7iq6D)Y(ru5`ycV9Qg`AFMv8m8P>j8?k808-e@6>IGbR!+>6+xbRjFL}riUihHC7>mIKGnBV?HJfvO@2mlhj5_z!v8LP=jdXFT17~;N(Z$Jz7T2zPc2@H`IV{2g}FNf$etm-)#;k)qCom{eSSbkeqTs|j$W*FI1$1qQAK5LG)m*2Rayj5*UW9k{iLxO2REox!mG*f;WOl+x6@g1lP$xW@|#gOU|To+g-m3jLGzOX>M8bZCe$b2T@V_2PZ5NqqPvqNcwn$P>!c7|j#bhgwaNmCgh~#_Np(0>vQ%|<0zCO{KOD7_#B=|KnYJ-qnTDxjMXKReybAP~2=F{Zl+mYF<STcdkQGUw7d?g<6ys`=ct7)mlB97+5~}tVuKhzU{1=^xB93$eTg+c-54jq;3ZHh0`oiB@{XhfKqjxRtGE^oy+j?lsv6~W*Y*>gq@-0Ew;7jC`D7_$YM}^hn2=8<hFPB>EFS8GR@c05!ek!K!Rh>9;d}}yQdR)*}c>sW2q{GO0%3}~>S@uzFi~<xcZOh3fRLa<p<UZLrUWP{5N(-Y~+2SO4u{vy`Nu(Jyl!OA6prn<Q`)m$&Ld<GDkX;uE)1*a^8B<GqfaJvmyys3(3}_u`Vw(I{a;8N9wq#e)(5ppmiF)h7CWxStIbejqOxm3QE-b$SpgYPhswr&PZK82B^)#L=V6ggjzSM*E-A+@Q{f~cIC%Yw?N$pL7{rRD$I+SP0r}Z5U;O}JpeFW_)y-i%>u1^1(5`Gl>1Ss0i-g(f|PhIQ_yoCXI`DJT0YVaug!XX5}ZcwpcFev+ae-jBSAVIz{4k5RqVoH;X${{Ks?`?y@ivXvYIbj_-9hkzz69)bw7s>>YkD4=wG1{05-|C}b^*UXe(1OB1QZ$AE<HJ9fXaexq!y)uwX*GFdXT!DL5xLuweNi*53JKeh-{ENTMtEH&Gv=b6Ck{DnbAvcXF$*ye8~yUb97p-j$Dl<JBPkR?4CwzF(EPYrsR0AK;BUQCBb@HNTwT+Xd6sbIyRk7VFz(Jc4;?73l~<J=06*AlMgZ<|eOa0aId$3%mQjG=t}`sZj8vJR@<OPwTXj0av61?fG2rER6&C3av=ZPT;y)*fN<bln0;_}^0h&Ayo0~|%*X1K+sL=4neXyGc-mmE6%h7ZjEK)Th`_x0a_Jer6WDn)UXPwB(x_VkP$j$`!Pny9axP^`fNF>wJ>J-WPd^(|M^N|30Fn8uMxmBOTVVzm>Fa0e6fq|#shh5*YAC)w10*lB0Z8cg<SWwJ8)<z#r5ugGObK6Qv57h-?7O)N699J`LG*#cYLLtWN6b%MBp#kFbOQaD6)a!~PUMROy)E%LH&CMwDE)`kVzH>HJSMxp%yZ&IIz0sxNk3a%0YNnxa{!dEjSYr}}&H*DDBU9*PNn7H`bG=8>EF3+EzyQ9w%d`oqO#+V(Nr0lH#l{yXUBr&ERnwN1eur8L*@rl;s7gPfaC#e4b&`L~F)`AdKon)G+cZVVIL0P<E%}+BSmhSW@|%oNhKn`bq&=l-XFLE2^QVZg#^PvH8#b6W<-KlvOADI}4#R_gqNpe-P`Fiwr|%!GvtR(##6u1d8@DHfiVqiygAU<VIf^iagydulRQi#G8Ry?;-A+;U7Xgp_H}U!vk*9+G=w3Il^+%Ql&VLTm-%s>v3y=^Z<w*7z2eDr+ForQBaiUts8`b4?-hfq60QgD73y>Y<5JmJ<Koo@w8Ut=rtaOof@<plEJxHJvS8eE&B5z-kvn^CA(oMZMSS+prflMWo&i3P7zM$Wz<<$5Ji?QanDL;i3Kvq+A<MD-7U)#@jE1Rq6JU6^0yMq$8a#sxPR789pDjd-RPPv0xsz>MrjM}CiZ6c8*>4??0WW;UlR-mWJuTCHQl`mbZFifEh*+7B$1A&$&xrz(N!%uR~J-5Gh#Z4D+sj!c=FoG}j>(DtRudhUclvw(If_WDuj4d`+$9bg_?5)dM|AakP2%oSp5E7}s(0J_ylfEfju=mEPx{v&V{s^Xm{i;(-V4B3Y6=mnkxzHOeKX57g38;$QuS6a>P2)J;fWgp2spFVFlQ)_#BOY}dg)Yb$S=BdBcyVzh6$)lQqgyDz9Ct@dqzE9<l&|4CB|%zY=%|IxlYfc$1;5xkDP~HRz%$I2bQm+Zf1$tI60;Rj62s%`w$zHC>@fMFbSBlKT^gdY-)K`!07O1Ki?oSB1~&+Zp}4poEhY;^UDhCOb3auO6&N_cMc&>I^cdM@LN>B|Asz+*`3Q?54ccjh!5{wOE{qz2pSwcU`&*Kx(5Pez{`FVYKnx0Z%xN%`dPMNHG>=cCFMGxY%}@cmskC{9<owdqonruzz&3FYv8I-2aWhw^cGHdVreXt-r`x=>9Pdn3l4KONZ`K!@FwORU=1qS{6jZT1Av=`8=e**8;&lM($bPWM`=kHO5Dx8-K7gyrHQsd-k4;=Fr-z}dIUU&)`FWc3(-CvlS#4ZKdn*GG(mJ=3;+T}%DKf22^>iau%fEgWou^;6;PLSt_*90(K(OiDP?F#2c)WYvT<=XgnsPQkD+w(2v1+Ze>OK(J3M%&^JP6RX+JVv{A>WigOTs2MrE^}XWxp46BL2uM&(O~WD&b`RtYW*?9Kgs1U!c4PcRRvM)Da6_CYNrLFWxxTDvT1mhT@xY*S0ewFYK;k91VppwowVWQ{YsL0fl!GJ$>>mec^b-x9$|74M<b;WJeSv2>cbRO$^oW=>6w?;$Tr~(n9S7YXtn=q`ZSWOF8>PQS;{c+7=0z61@QQ%+lbm9tNA|Btj84P-{K9!0CUs%f`-*lF;{dC5_Dz6-3E;fI$^x8}ha+@z>oZxleYqe{p2d((3(h>g=95QI|kPgiGpNfSJr`%M4A=Qgg`1=!XX%L2*wR<qK{V7q(6WlbLX6M(FxjT(A2bX6J$Y5ePE<9ef))lijhf``z0C-%uDeUz{dU{(oggKdXiD`;=OPI^4X~7|Oww&l00*BsX*v4s5z7KF=NDyeVv%e?MLjKxR9E0y5=ujq@Qg=#b?}VGlwF541Viu2X*x(F9#c>Agmnu|Up#Mo{q@nm;)qttHBPI`U+s?i6}BP$M#5{VC$O7bBs2bg11sV9kdVybInB_6W$(dtvMBrE$jG*RLE4Bg=9co$n(N^=$dK9iI@t<{9o2GaUA<5L4dFo~)jgoYy;BiDso;luy#rC~pROO&dPM^LLv-T}n=Y|EiRHcT5O(#lw>{<3DwZ>>=1w&Bwl&X5xUu*s2$jAq2;jq!U9XFh)TG+QRuqIi>U2Y`_|0Lxb!Ct5Ro$1KaCLWgsZb`?5=GBx9{uub)Ur3@FNi56aY~KT|LwONlog+mEvMCar8UnX_&OA^E*G?Y{sq6|@-jEZ9NWU+uJ0DN`02CbiZc<X_AgUI^7M3(Pd`i?+i-5gcaTEOsq;j+?~iVHfMYGG?nZH8exK3Ynv*5qXgPYwZL@KS_sfn#H>tb_Z@|V`8E`2zjnnG#h#7P!vn(Mi=t`7>3~UA}*~KAZW6J!A)ASWHB=>qI4bFWLG84=RYHkAxHVi;crbzcM!lYy29k}7GEz3!n@PNb8*l~E=Do#B<8exurP>=Gz5@ER{w#lL)t8e$u1!|gql>E9{h5(1RAUKT>nTN@UMhm26l-|Ftq6m1sU}`4gpOUKYbzWJ9P63UHC#~aWi<8=a8(xIV{@MIe~kerfwv~iASMFo(a)(%mMD3s5L)W9$zXs6~+ngBvBLxjnJ|E^9rG;ef>8&FQ67p#Q~TD8{EKUMGINLt?Kkw7e4+W8D}_TlrkZrM3>!>S-rv@%W1#YoVmc_!$@CBClx&WEG{qMHH@6K!Sf|cN1u2>OmEMGtV~fJ`KAoRjd|?Y_W<9TCaUgA<R@e%<jJ{@g%E4yHER?fUaQoY14^8z5iACZNpz|RKm@~37X^U<B+^aNKs2Km00&l$#8PQ(OEvQQO2c#UAU0ok)Il6<OUWxn5bNXbqiNw14wvT;dD5p}T&~=K@+Czd@ieQ@WgHx%E%5#@If<U2|LwnAw34Dzy3cd<d{cWBKr&1K(w{HWLsS+s<^IfA5SEy>tyr1rzNECV*MR|fnJ=smefb^)^w2B<W993#;KtpycszQMJbL}tgT;T-Bw?<xj%>_q-xB+;AHL$>+;}3Rb}z|&2PxL5u}G4v(GXDLQpwd)2fRSjdW@oK>7Y+6!X+DJBS&SV$X&Js^1i?-Po<A}iJ{1s`MqgBS!plLlnqoNZ7U7=h`z&fHC%}=BA?8>LJPkkpNF55V|%6mr;VZ!rghkWkHYINu93pj0@+TH_z;@GqPyxWn*YYkh#d;F*d4bAq{DwTtQR|)xcy@C*4HVIr!~eA_Y-#-5)~m%wnFf1&g<f>k#^5N{}N9XK1fd)CuV~8-N*|Bfw|}oyyMH<i^zvBCJAVzF@&D85Cwf5tzrHmW_}GD4UczcXglYCdpb1?t=f`)-%Z0Re(3!Ws1D~C4QJmNEL^c!pC^>?^=2w@YA5BwL&H7Uw%-a<1Ev~*w)EP(xVfaa?F&dUwpmn#Aclb^P`3^aiv=P`yV3@zNkTsBnE$YD0Jgn+_28ZWBLWhd%PAX-X>t4#`XHW}jT!4l<UZp-4K*El+)utOI@X0|%A1E_>j;UtV&3P(JV`-r<dD0fyyHZ&U~?4Q);b(A<~@4=o-z)%5d>X=*a}!s5nl10vWz{MEMn9#r1+g(T+)HNs7W|4!Zl6jEwaZM^(K^vnP#i+5F;C3VKOf&tX=1zDFwd9iugMfvDUwRu9SIw<b@kCThS8R;(n>R07ZDkd;?nm@yzc=5(5fY0m!|T6kRWJZEwk=J?P)wG2)ny`Ie5LSz~=p4WUukM6$-GexVz|iP3FJ)nzBt#roUp@SCBzc~PpSdxdNN%YsfViqXLQR8-H(KEzD`ZCsvZ7hd*{85Y1q<=0zJOSyJu|CO@`1UMSf!!h)ahxr`1!7O{jQ4c8lKx#ET3uBXPx<xQqOVO2>4*GBlG>}h5T$@bjX>vlHq6X>Xc`~0pM|-kQlr;LllUT=sJH%NZrzf84cP(DMr?uF*$W=3)E*yJ0wJ?LVb=pq=S&zq(S1gr|iMA~~6iH&-k7$7b<L|o7v5i?ys=Punyl6hvycFYoN`q(5gS4%U|JMTO@ES8>JIOToOMNc|aK>YR%XyxKgX2CrdZCLG5z+t8#_2B$-WdtF9UfU@RY>83Ya?CVPXV+i?9Q-7)UGb<VPjT_d7Hi_;jqrTaedK}+oKyc?VHBA9<6<zD6_9OdP{ePQuo*;Q-xve!7nb;!hBBIQ&or$o)HLSNHZYYnBs@j`QTJzWO~{L(6;_~C%CID3RVG#n>aMhObpPfZ6OuX(r$JzTey-Yk*?An`d$`_u{OxR2eDnv*Vmh=Cl!vtz3)a|`uc%$<^3qM`TK|JQrAU);IdW^GFd%t3P0>w!qtI%N4zuU<p`L(;`KN~xPR_Ah1S6Qbrfb`WA_`5P|LjCycH9l_sSpfIjurPc1%)Bdn<^Cg|4(lnXCMCD6gxFDLQ1m3xnTMu_d+vkx;RKMS<YEbh`v*+0{jE8>!+-b~ggd;r$l1gGRAYt46VXcSND=G94d;`bPP{*%gtTQBiuwh{---(>D#EF?v41gW`rlvisK-pRO`P07gN{NV*$yAi6q;ZXlo}Q}=<)_i|&E$k}96PIpmOk)NG+&c{G)^+T7S?~^lM{x3qJK}Qm=2pUHUC=|-6s{S%cihaJldnxHgOdECE+l;Th@?AKXdB4XUnSYwsV#`6F9+reENc&R;s5+Hkyej9p@l(%zoc)vq!vnY>D%0C-PmL?}qWgu0Y>Rg>Sv<g1lITs1<TS=3GbA&8kk=J>d<<C>Z2!ngkLhqotxcqmR0}u;BV48@v?gRm$jvCev-cSok=&dk|IL;+f-Uxgdqx=p<{Q&<$b_KoLR>iC6A|*WCfDMlOuJwxHesR(7_Lz@A$9_)Fk4e~l~eMZ&Nx-q%+@$AN|Gmy$C#wa>NB2dZqm9yPORCGb?;X4(svsT4wfe=bqB!6R_m8#)nfbGeiabZY_bSLlLrK*!S=gx3oU6Njq4kAt{gsdeA>k|9@?aT=z(1hf|8|TI0$MdSjdIS4LlBuD^mD}R4q+PIx>rh4$>Ktbaf^gvI6x;j7whTM1Z^Dn$3#O)o(b)5goS)4IUP7;NxS=Uy<)+w4vj9e%i(v)!Y*2_v0o1x<aB3EQ*bB{bx1Qf0LH$PUbzjG}MmS*lNFrt4XvNp+iNxa${51ShG-T?{Yel8TNNqVz!shQ=;sxiDgaY01&qkt~FvLixr3j2ahfkaX|<x*E*1@Q_p@2f`O}Ym43r%H4j6{7CLKd&>%m26afY(fiysmbHnIEe2F8Y*#}G?;)KwcNLhO<&9;}~W6QU=AY471)er33%I>w5Jwl-<=@~${GXZb_a{zGw*p?yL?>swJeU{QRyHolEj_r_2a*Fyt9Q8#NhzPg>-}fW`(@9E?c47MX*vVS@`}@mkfbei|;3K|ZSFp}oedhn$vhL*t?$6pc#9;eVC)F0|Wo<$55)8nW#XOFhzUlAp{-f+pSC7*FHX~679M_%9uH2M;;<!#jdL!a}*Rwg<-=1e5KfBk7?%-PIKdE(c+q4P@Ns0%_lm8?q7$Gi7{>eH6jh<+Gcwty`v2dM(6#r?>A#+>R)%4}c{yy)Ml;Vo3p%TjZ%%7_6m<h3E!*6^qSi*d+=4L8BCXNT%oK~Bl4<vZ~o}|{~<K$;+uhBBgWp?+4cG^v8SBt;v#$vg!g{dy4)PK8N7rrc*jBNvD;0$+GfDv`b5?xop#TUD(s=5br{+}vbI<$oesHfC3MY%6{iPEPki7_b5v>Etd#c$<z^cH!{vW#{C*5j^ES6GO$BtrSZEPyCx`&~9BysLO*m%0FBoBe`XnJenfnxQa0K5lE8WR_idD7Ok<ZrO}<Uo29{t&m1<bu_0OeHdnU>E70JGI<yp1lWe`Vil`6ttd(b(C2yFw>3t^L*g`;N|en$gK&c;N(Tn20gPU(WZU)(0Anx!IB0-0Ae0E?!FVi5;yL>*9(bUZ%_5&d<(4edx)LxNNT&JobB^=+V{k%tsiQ~=_h#?)?qeJ0yrgp6b}4%V1<mc!3!Kg*5$%+aj|GI(O*m}=Jpm0qMhWqX0BkPyFj!j^DAiH##puPSQ2<32vDt{V&egANk#=Mx$G^m6vkgsoo9qn%Ou_|R7h;aqe75jp0orY4GXMedti6ykP|&=j`3@diYk_u1n%$40@iOiu!(1<+H8^Jfz?W&edZ|mrmU0yRl{1yg3xquEPmL`Ho8E5zpfSfTrdkqb@!H>u^PcLmsw`S>YD61PmGtg8#0;*^O`0kwwtV(gb6L2DvkvH9O9h?SenBhKLI-V;7~Oq?6t5RYd>}2Ba*<oiYQP99IT@BC>ajL&m!6B0u%Hp)^b@v1#H_X7y=)AUq<{v|i>6@1jjUdp3+p2v>FkvCGYkpoB@*a|kD9L_i{z-{2P5nSwfUe+Ps!W&g>HV85XygqSbfL1r;v$dpB^$epVoX6=P{}9_G|2J%JppJ=AyziMq<>2OTU7y2^<__nzCWg>Hz2iC$UQrdd}7CKCo55t5>giW-Uo@dvE5PKxbzLgg`$(tVu?KgLQKmfyg2F6h>8+Isd9E)WYkbNs@6DV;P}ww3du5gIcVSu1)#dxP1dBM|0{iQGUz^id7O+DV;^Av)o-A48bggbJ3Hh3soSZ;c^*q2fGGfpsvK(M&}czZN*rz;jyg}`VpI()Rex1CnN379Xj@VlTNB^@0I_FuuP{rlCUje5U?);u{qi|=HZrg5BxP5Wv{BS#r*dPvLOrAqUrIE{+?DSwzVE`?=5B_T1(r;h9I00J3^e1Y4(R3a<`VKfOlFRX_hD&4zY6>=2ej^!)%h}P8I=22p5M(J8T+A2-0n9W1Q3&&s`7A8?nNI{lZ=vC3^4bW`YB}Tmzt`0Pno^z{49|Voi?@e%hqF=pntz1?)|#SJ(`Y3}HJ_4LR|mHW^IvSfHQSZljGksW8ftEm;e4LUe!Z7E0ff*9Qg{F&bA4%Flz^$Xjk1=?*uOaY;Y@q?h=UNavlC{{5wA&X|}w$Xjl8v}JmKESO|I>ndFs{olu1!YSOv1vmW6B7b*ST58pEJrnpyTbEGY>Zic<NBb#8wEekX>_$W6ka;~aJ?+>NO5yMQiLfb!oB2TC&Yz5lhEw{p_y(a%uEjItDJ#g-kzGH~|2xO1BV*_4r4IF}@TKUda5Si|!aI2(UmfAKO>xY$$c=k-^2Hy=jnaei%YZ-mP9UIsB<df?!I7I2-zSkiVZ!v$I|19-|Lze=R=#{)5Yt$52ilaYPaHC$IIe5TdX*DDC28D<K>w)sDh@mmzC|l!CXu-i4Z`UGYhL6a6pT;B8Qhe28krUv=Zb@RU?+9-*vNPeL*5~i=E|T67szX$89w#Dy|X(SI3&4SV)<euNdzaoE%CO}ZA(<`m!u6URO3uPOTS3?^!jL!X=E~LXc6|f8y4NZ&5wzg+{z=|JXZ0H1#slwiP#H8gf>KP&Gg_@&{1g%I4u;5Q!(A|1v^d_V1>O<<HXT^oQWtbtSY>;SS-v$M44aPq@%-#>(PWw%GyoIU-iCCSu`PNd%na=^#qMJ!8W%N%t(~H%8?`p52lvc$MMh{lWl@Pa_7nxUPtp@79`DInU&^5O(`nxJr1b~qN!m(U$q$9QaxYg0PgYm2B0Ylo2Nc!m!@vQy9>g;1y1<dnWL6uq5pfStP$a|t{_yXv!;2=^MCj`k@a;Z&M!!AQgZ2bo@4tlbk_}=m!sgciqVj01?*IVIvG7CD5xB>O`(wZ=fq_s>zNgr4pFVE3cYg1lTq3dPuyl4xykY*RP}+5ex}TxDmF>3#UeJD$VelFY@2brF=<2bNu>nf_vm(A3`L<&2g+^J@<)eC0Iu;MGbcQj0*^24&)lit?rpzEd*<9UmX(4vI1FQDml=yW7n;Yap;xRoS}Rl<)#_Yal&N$*qqD>40|Ac~yNGAOpd~5>`J(v+V9&_G?l^fl6p7UOWedGz0OC-9);=OpGBF<KoQbM&`;)r<+^QN4N2V@D=@Kt-O#JTsQ1Q_CgD^+PKWs)CPZRgW!Ygm8C0UWOk#xDj%y$AG=GvaAm06beMj8M>u7;84-b%%}e`&KNjX|wKns0GJ`85P_WP1cABb`3)Rym%0WVzr}Wn^RyeY?IsHFzREzQJS1RI@!PW5-%S3JwYpibO$3L{<94K<XZe*>_+}<by0wjg&G<IdFpJ6x)C1k{-K%4D+~a=uIv|Q`S9HPk+n98_#SD$>XYxf%t>3--^s77^?tXLu2I)YzMi%d#%g#Q3I?>Z@Dw2bx-81F&=KWbn3y7Et4n($MV>H@6cu}o!G!GXKB5HxAJ1z>V)092y3%74v2NK@wjr*1<OMjapki>MpO4jDo;v|%3zdn0>lJ4F%y2NqURXLGavHt<8!S$KH1HNOWNSF=s32!BczqW%MB<|t+q#x5z9S-g(buO0P>Yh{KH5yQOMGh<Rw7ltVjq$D^_k<8N+WAFem(GHUUWtitCVz@*iEj3`0x&S#+=|$vBcd64P5jyjQmn5PF7>pK&rjJxTS)^^qDg*i;^-u&|lVnp;H>zHDZFW+8t6`)~PR4!8s3RbZrkKJMVWH?~0}WUG)~s)7AnW$GR?=@AARfd<~XYb6s&47*xPc7|tC@9bE2;JZFc|EWR~44|EbuxKX1jfoSws|_jo`LId}5z*-oA$MEiqvi(+<0DAk%TGY2fD%fHbiyeP=c86X$eE{oO?5k^3PY>MDj0&+SHXYHc5!4JBEX;eRf%H#*$@hjneA=a)?jX&cvINKJ8wd+Z8w>Q`!o-RBhKl>`=~KCF<|Y=B`4GXMTa4yZJE{qD51hfB3#%AlayM?*b!i!Fe7&S#YM`(RDtr%kxJSG$%U}S{Y-2K=d8ja(qn0(Xd3ANI~H0!9s)O04WgN8c|CRMWIjQJ!4XDB%Q4EHlHF4%Pz&c@3v_S_Xv5ySRy;fl{=&4FMK)DOgD@MK!%Nn#QQsFLJk2bDJfRLyhJkzWPphxl_*@j|jq9V@fSVs~1qEAs`$h;Y@k5K-iFlkS>|N+kEdA(A!64T;1o<S#*zA<OVHPlKE}pbk{OD@^_*c1_aG4?*OuxGHj0X{g1$&JGFpw%lF!$LzBP-MrklxV=-Kl;FnV3`D!I;FJwV2rNDXeUmBg`EZ?(+_G6QLf3pNnFQN5|R_7X#BsR={$iC@a!3@Op*ZFOx&V#AhW(6dUaKG6b`D`qdJOa!4bgPvIv|V!$rot1s3WhzS{FzaCoZJ)wqM*mV?;s?o{{L_e1qUQ9{xV$x1u;_D;G%=D*R&iz2sGmjYu-pkzl$U-+-Y${4lfUm?W^|)k*aK3wvYJkeu#+;1ETF`M%fPGMMK3g3ekS)IVwIJ{y_8C9XMj45u7s(l}8d0cHU3D9x*V++!VR9yzLM%ja5>Pv)FXW<D2$w>Q)1rE?*^SZd7CBz-adZ9-a}WJN95DBe!Prj1Cjs#0KvAxd(?>t;7I#CM24Dw}2A(r6+6iVdDo>)d4^)}Q3JF_G-B=DP)O`jD-~#7zIrC1^J()P1L*Xj~2kR%L^$T5g(;0^j^r(@j&)X-Xw6Qb4ketEPjiz7|@gZBf+R2yyGk7;13{dgBq6mZ_`b}pfI0dv^#-aNHd0jAcBLw5P9lDMD`j`Ah$z67h4*48&t=uM>x|9d#JorhRn-<aueOXj&$nU5p=8Usi>;Grsi|{}`KrqkuaA@*|mfxbjoi!hmo;-~Y1C*j-`3nHXe@3he9sbzbqYF)_YRhQx)8b-N$m+%F%y8#HZXoQKd1TO8Sr8{!v6?y=vOa%CY((nww~(hBPNkvST9W(&FrR5CpD$m4$V?H~wr4(Q7Tg7lY|&Wq0*2OXPZeOQ*lc7_rHGJV8K+pr#+<H;ekPK~{V3rAljtP&hTc5I>mFUGZb~n6+fzAyRa_PN_G-*DW<6Pw3Wp-7Di;z-Ct!glLT)`Et|w_UZsyvw?quN#A=+=CpPPt$tG5E=RAdH~+v<;pB2Se2JIVhA6v~r;2ffOT9ER8CjE<a**rc{VFJ;u9GoF8H_)P@N|Jn%i@UvAT6bOvvbFtoq+Cu3$0bD={GQx#}!a&k<gAU`!t$UI@36A>bt97T)w<^1hw380g3?&2+c*ZPGNxIl~2dC{B(5pD%P&A3}xoE?h7<epXc08(cww5aKjBwvU-u3-NO}>*iH0xppJ|QwqGXh5VTVTJd%0gHC+Cn(hD0M*?0VK${$p$hAOrRu1uDQtYh5V7*=-AB`?1&Exc(pR6%IXljTa=u7Y5?pQIcaVmy^{ZIO~|~6YLCn`IlXqAw5~vnx<w`$L}L!;1L|1W0YLQjN^K%5*9im%=r1eoyq$IpQkkO^p5{YLY2zSAg|>$!LZvv1woMPkf}E_p%m|dwv03~rp9!@A=fJVIr2!0mXzecPq-jKxxT-@rA|*`{ELF@*mDZSU$ozcP30L~GvQjNF@YncZn%me3MW$1@Cp2C~_yNaXv<b=pTIm&KLQH7oR>*O4$_6g$w!+Xxs#FR1EGzHL<HYj8Ov3ul!-U&AH+AZ)#`1z*tOR2fEYJ>uV<I+jwundT#Uly@yYoix)#u6DoUt>-5IVh=##Z<s^y0)R5K<QWubclEZ-=V(Uw+b2)joR)_bl4)<mHkBI+*|#7>H+Z!J#BXY##x2ltffzcxXTkGz1FX6xe0{bWWl)6`+4o!o5ai?e((pUSwq;tZPEfJiRwtt_HOKdd8+*wnt9dA2sy5J@+@EX4P4|8n~_ofVnL5_7xeye?jJYNsW2ZTaS6FtM~)zHG1R+(11jKWZ^4>5<V^klZSyT>+m3Aa$tMtHzv8H8HHcR`UWk2vr%JQqB)7|4bX^*#KAT}$r~FJax*6nYBm`<8dU}|xVh?I=ml#1gbpj0PQWq<o-`f^cZgU#UHW%bK0OLA`5yN5b&n&9x_}R{fwDfqAM4u3V~w3%$&_pd1z0EE^&uq`c5N{-sqt{0!@V%%OehImmmX213LOBefh`Kfo$DLQ4?(?aX7>qS?noXwV$k8{VI+Y0f6bCWh!u11{og}DdQE-UVZw5F?Q&=V>7HXO&)43~3R(C@45-xcaKO~9L`C6p`Pm4qF+a>SJ^=JJnscS02o(ORM<zwhwGY*H8X1)_f+YaKRVRZT{y4;QdA?_0qxW2Ww&4Rv$z1y8D+s7!d5{}$NjM>xB0wvPvBQOx8$4|riVt_Er$JD>nG;i%zl7jZfX_kqFrZ)5&8>Eryv0u;fJSWjdCHm*S!N8riWN#0aWXmTi@#ebmL<)arXQ~_&6|E$Ip;pFj}8zN*U}Mm2~GB#yxE>qOBbh`%vV!wx;(9n1atI{Qd9&x%kd4@ImV-!S(l#303<U%BpfRF%)Gbga7BLPYcUvLQ!1T<D$AIjB|Sc~gG2~y;Nj$`GLbWCxKLIJfX|8*5%Z5(js-)6mqLRTKS7mIey*7P7ePwCwa3!X-|#VdsOT-l%@PkDF=^IjfdJA7l)wYTeG<rZghQdbV+IbYXI&KJj-Gctqi1VpddO?FETFRQh^qHF2*5gJzLFE6>=?l@CWE$y%bbD9tQ$a^_{ah0M7^Z@;!%<d)KiH<MB`<wgL2IJbe)pahbA0YGCeHq!zJj}O+KrK0CltpN7=%xawJ9*qmz0@XN<IT6Cm7z2}{FMINXp%1SGWPWKZ*~?b%%FyJAnIn<XwymjGU9f;Qr!wcdZw%(f?}OCT_HNQq)2Q*Mu{z@>A$rInGde70fV6!1I+xgx7wg<A3w2X0H8OOYfDgTgx)xXLw7Ar42|#0*kT<qBPI1T1z)C&=H7cRRpRtqX2h$r7!0eKOrq24z>5r1W7r0`H-BMzW5f7Nql`jz_)Mq_abK?K27;kFEck^u;C`y#j~a$A)klnMHZUd6TCf7~AXTBoJ^#t}36p6fAjiuo9Si=~T~mBJQn)YQ0;Ld{xbo$eF+1Iv1(e&}ziCCMbou82SRLImER~R2RrxXwGVBfhrthx%k{z^WTe<um+mp6XnL*IJ7pJn!){+mSDix2iZ8!<v{jCHY#QJHy=U`_Ctnl&P*(X9iTJT-z2UoSS}@3@e(X<ZnChZg!ZNL3Xywpa?jAp@pKG#ZBqG0`2~U;hJq0?s~$$t%p(EWo|_NM)K(~q9BJdhTw;GqC>$0xa;%xd2pkM-F@}g>$-4ccs#!o_-Q}k~{A`A6c8E^7*H%^35R?l3)D{8L2n0I;L<pCS2n>IW>j&prl`P0@5P!nzO9yF~T3I^Z64)D<E9eh+{e!+%R}{G@Kmu#q)GSJ<DI%Da-V3!EVnOH)Nx?2O1^WyWyEK=UyJh>c3!g>#z4xp>W7H1<#~)GvnIMZ8wDg*17N5{W9AYp5GVcz@86zaj!s~{7)=B68v%;oG`j*Ex3Da!&*>5$C4PRDB(-xO@)FJ8$na3AiIL{(#XMyLxnEE!_K(9*sb_y}5H8UhZVw)03{-j8}-*mS$Ot(2AEbSo%7LL(68isNuULmf;PG1E<K%I@>y723SLGcXXx+qs1B|U<=iS#`_po$|I1P(5?Uf5e1z*hS6U%AU-Kwf&YHMjQCN7f4wsv~->7<_E<*)@dh*}Mo>NQ5#(s8QLw?AKJZ6aUY(8zOva=++7HV4)Z3cARCaAxgH+?yJFv2m(+^o{_60HUW%?fxt}x{S$EH-1#546cSI8^iTtnjsqr|Knrl}XvdgL;qN)cjcj(&-K|o;C&2?Mc#svgCfc{N-D?$lI#^!=AaQ;%7su5LZfxj&LN*q*FGCLN#j*6KKMH?Ro>oI(2OgWI85bs5Tg$724;^{C(5Y(&5ja$R-$`DP&>7-A(|Yck$PF@zJfEFb<B(K;X2*O&&x;G&@KFHLa!ina6yPhDzoYH6YsgVhAsrcBeerR*_r2H?BxapV8nLzVz5D_VAcx39Vbe!2Y44NXK?%eHGkr&q>nNm~2`4NCIw+Hf9e|9$YaY4qcxwxzLW9yZi5Ar!g1A9p_Qd2!y|5Z}iLlf-A(yBB@YNx~IwTZE=E4&=&Qn!Xa?a-*=)JeDw3i#swMcLVm;v8Nr@#w7Yv%wt%l}886@#Bk3511g2oe>UywkOC=cFm;lSoL;P>hJo?UvISsQnpR*XdcgpAo!NG5vBMtaohf2ei`wL9OE;<8F#1);Y#+Tax|_cmZDUPG#2&O1}zVywg;L2SVu{7HZQ>q3iQ%!M{mpet)@(ZMDARl+S6vwZI6=iZLEGZ4<5+iGc0Buh|C6QNAp9unn@*rBqD7NgX0M8?BH;E93&Tms3a=t*waHkWag197MqXd8N_>J?N``&i%rSUSe%P$StJsNt|D3$T1Kx7=teVVmxpZ)u}QY35?#wRJw|XO3xEb&X7|{HtK|S)Ja@E{+5CvCE<@+OnfoeHvl5oqy#9{GOBJt{nKy2H#VqBE%2>x`M#dnY}#&*nQB01Wdo3LE6b60>FB`F6nMpBPrye&WMfSNH?1M?>nZ4tofH5<mkRGVi;Jk)p(QM8c4+oYW}#PMQOas!Uz;-sdVHe=qLciHUv$<G20b1=gpkNy+mwSACmPn)Y7ccM%`r0-SjuA>Nd~LG*R!G+SlO}FKsgaFG#Fhs6qC#~X($1vZ%hsf96II~AUf*vaV?UJgi-z`x0q1pgeYkNP@P>;50%D<V}?+9x2zfuSqfWcAn$(}PSQOZC@M=-*826t?2<osVCOEz;w}0?E)cS_Qss#y(`*fZoEtoVrAn3M#h>5@MI=~A6=lgEU&OmtAAAi)M*lSaVb5oq))){BaXSjb1<CFvlp;z!V&R6uTdO3ECTrE=I5+Mk*r$W^uwM3&px``pA6f9^E<P)0Oa@3$b}+-w_Gwl%5%RKvP7CHb`!Fr*`Ysnv>^q$oM_uEqI`PX2#M$A20>IP3-ef^Urynaoa*rh=&1d|?x%-q0B{8$SG799l56f6Ar;PjxJL}`0Pg%R*yYoA$n=<E9gFXTo>EW(PA%^nC2;R%KQqeFqyv1mMzyuT+ia9~({gtHzV6s9W>@wP)FWTZ+LvqUh=LQL8nPNb4nV&f`w+z@S83yRf{O#lI^E088psti(j=vqdTV3^3<9t^(A2t2*_5-P>)-_)JG9C3C76fwa2GWj}vxKq{Tnul~@&#;5s_@UVRRe*t+VX7;SMYM+&5OD7FCcBWQ16OHI0_UHtBsWuGA%aKg_ZQ5xElRujmoB@XaFSzwLTOE1$P!p=+Zz0%j$H&kj<$~%^C6Z*bw!fu_L>l6G4tfvEXVt_jU9CSD&pF*<5n$hh?FEJw<V|m!uK4Tiknq5e?$WiP3<Tv{7fQbb$bMlJT4w!{7v?zsgv2c4oo~D|x>PUMvEY{04|0D%||&4&vTPF+*`V*QAcn9=j{TCAASClUGm>>9P|3uE1U8W<H8-k;EESegE(Udpj@wAO@D5;t3%>LOrNpt!1F9e?<XS3%KPQDG;gUimhXJqo!XEJ^4f>Jr*X0+!v2RurD=>|0PzwQ;Kq=$5E-XuN(f(%<*2r3H-W42O_+kyDR#RQHoOx=S?C4GbS}>A89l38c{aXT9TXM0Ob8aZPN<Udk>xm;c?jYA6wZ?i5f$y9Mjv=wtUKGVQfAIUx{Kxe26}5xQeo3)BDbTnT=5nFTpQ2InWf<M16+XFPp$WS@6iDD4qx0WzJ~3C}~|W;n3GbVc~vC^=|LJalY&!9SMe#`9%rFZt0dPvo*b{qxT4sCrvWvgOy$;*w{VX8}@d{`uQ$2p1NvG@kPFRxHhiS`f-hs7z`XVYa^vqnuhL>);%q08m`#=dsJGjK5gi-lJI-r&{bvq1!@DkNK>SN5$mEJYH2~JevOVkJWiF$zN4JHXlWv9%czm3946*k%6wK$l*p(J@9fe~e3~oaJmoEJ%=PzgZLhD%Tj19=m-uYYZBm7(x@SjNip7!>ZvTnIsuJz+aB?$Dp6+2kCx5d_Xy}ZeDqRxP(E7qDeTgXt53X<ujg1>Tv{a<gp@)}R-@EoZzKd0zo$zn~MGUiMBB7Sok6f5O;F4qnR`;f6Vy5**!DaMa@JC*-42vpcbP>qS=x|)-{AQ*pJGGn~e&Muj6V>RrnqO?%H&@&^Ese7Bj*0^ZTa-v0M`r06ePs7bDmpZ(y-as=WA**{(f1g>QQ$q`yjjVbL(v``3~;I3W3lP53HUMw$a6e3mH2+{Bq7!bOXP$T?~LS+FyZ)_K}W{*371~!nP>mRb$PB4&`VlZel#qj-)*itY@sB<@5Z9ZXybd6ADVbGp}PgtguUq7+Z7U%K7KQF^MtngVYAS={UaZ^O#djvF;3fgvm<p%&cJ3AGHkYaoeN$J&bI9BnI3JTg_-f&27Ev`u{!$OZ@P@1(t&hE-YyQPp<((eCEP9as^3M*Gn!Ii<u9Dc>Ik7P4AI+~m>%IjVfs<?*hq*9h=E)q-bpPMv#CH}k&6&O941)qv;J3#-13Fg`2e-tfC_4g#6J%BtmS7{1R#m~vY}^c)iVus*vtHrfeUywJgsh+St5X%Jy6tHC8=GELHZh}eo5icRM-D0DLj)Uo?qQtN6UF&ZLvRZmduV2Ld9A+(m`oMdBPjB)e3tEp>IHp7?8+NT@BUdIe7H|MHt({4adG;{YY#zt#JDqy5Ql{$v6BAnkeA~7VS<%V!Ofz+b3Rvk^FtNj0UbsBF&(*D=gU+f20)txJ9}G#PT-(5&yB89;-&gx_@M$>za<h$!}kE_h@z363+_fMLXv~-(_0S{-u-t(gr@!?>1<XD>Ymyvv5l~Cini*O)iO<SFuCSv%z*!*TOB=hx~8?;TeVag>xSwdRcx)L$u_vwZJQ^_@IUVWiSnOPBly*F5^nzP(Ol^z%uy@y|J94jh^=naA3C&rp(^HMWX~Y9F6%$B-1@781xTV_YyX~uD<`5zzm4v?z>Uw=19x2$p_tq-*6a>1Q#hnJNxcGfMVvl>(lw+ediR=aOJGwPS!$r!fw&{ns^fH_<FgqMp)c37;lrF01wSh;{JNa%g-TPbU+r+NTps0TBL;eN>m?0nolp#nJonTusU!pP7nswh#d!IW=pe8%F&%zC2Ld^IKrYSa|x#TwYiw1qRmn?&Rh2JQrP~913(Y9vwxT*dL1jK{1O-|{Bd_`h}KCbt2*PzF3(lp2-X~ihl;&w!Qf;9R&q=}V^|;cW7LALLC^FRbk#=$whzp$5ujxzkD<+yL_S0s{<;@P!cXA@y;+aTO87P-c3XWf=2@e``ONx;<HAe_CzAIVG)@BdH;IfznzWYtd&vAvqjH`&9c2LDE}#%V!C9xWHeHh=?f{*-Vfxr>ZW#JPRHLY<)y^mOzC?aZdm*4b-zI8ZZYj0O%EiePi1P52lC@VgAC_h96afB{G$J|?yc^}!FRrQ@gim?AGJluUkTk0+983bU2XJUblUpzs41ZhlCkOypLix|9Iv`$X0DnmQjRR@yX9}-LaOOd4_WBHp7w&x*=Q~MCQTE!Kd~wBkjWS+T@jlXQHTtaXxZhQ>W-B~fBciai&Z3+=;4_JN29_yve%s}f0tpd#!y|2OxVobm{{G<09e}gzSBy-P&^Q^T5b#l)3k20kF4il>*s-B+&=#Og*S;q5f5tmvK${=54NF$k%vHlT_(c=T6Q-g&&oR$~rDRxO#YE;5C!YP>FXYSsDn_^rHUO2=0ZER>kl>9BwsS@(MFb$?mBj$zkLd^`kF^6BB5Ae`P$rX1DW#P3_ew)jsdMT7>OYjW0Hy%Z0L%Z0kFTk!?7VIBP3FG25uN%oaw2EL>@h+Hhk>SnheQE~<hfZjGZ~-XInR9ezp2T*%$v+x(_wSBuin_Q+jZyGUEL<rc75(`{Y=BS$YPYhgs@N{&XcGN%sHdZn(BL7l#>K)>y^sMR6SfiGtC{H@wQ4ZPa^rKwsQECDUkA#Ee{aOWLX8C2&N3zNpgw$2$xOTu|!Wpdv#)Y5_$$CiQrIBXPF{hE|@5<N|djpP?Z#j@6NX!*|Da3JjX>klji`2%>G4e+Pt}E$1+*jCBE|K$Bj<Reb;_&?ie>*)>g;P-?*+d^!A>ti>+DX?9n^2faC*&VzSH1==;gCWoz#58soe4b?(2N@49rXUBhm6>));0&+1fPv(XndoGm)!^=6IVTXCPY*4IRJn5}s?8{4SHO(qg}LZ$>FAsRvzl-Y5*=B*VmIh7r~cUwbbm)+Rd2Z^gX?Xqr3rT6%9S%Co7d!vetsF9UyB}4#@s(K>E{^%VYysV{aE{C07SjjWTg(q}5qDC+?P^eh(>2&m?!=TS{ut38un8nl}!7M#>E%qB#W)F0!s;W2qk}(}Fx+`=^ys#D06_ZfPk{(7aBNmH_gbDFh5OdNL#sOqynSee7L?PxmAqjjw96l$X0GSj4pZBpm2@qDQj5JJz0W^<LpbeHvvv?X%VHQS0i2%_PQ3x81_A$_O9z4((u;5a^-?6pU_FXr1R?ltL<~E`b??WN<`E;z=sxG-TR_@lgtic^S=WfMR&1P1oAYyHq%}y2nn{%4!GMV*xYMm+|Hi$eO1R~VPqd=C*3IN95O9!3<8xP4v1q*gL5#Y(fDlEmZLMCO}u^LPrBvs9<RY9UaSksf`UrQ##ytKE4<2rZ0oLrp1Wtys*S^D9v4kM>eA1vRvlmA_qWpSfon5074puvzLF(5>N$D@F=;J^kY0!jo5Mhb?_SedF`D-_SetPc_CQgK!lLyU(FpAU$Cyp%YZrJ?}<AOR3i06z@?Fr9%CC?%|x5vXBxcp<=wUFIZc{Opag&ChYZU<uPS+_mnZ(?!umA%jLY3}^!mv1rD`;#DeP0Fk~XR$gL-6z`N|(Px+7kmHw_q&wqydqi~sOd-uFM>|&=gK;m{V7@bp*RrlMAZJ^w%61nTw0^^e%Z6gj*~RkZh;Qu;%?QOv(J}Jo6lva$`Jo)ZhrC+mkQ>I)OoZT1P>JLOG_zCDRP=3Q@P6D9_xiVvFyN53d~C+%4~Cl51P%{G*8;F-j|+faq;`8Isl1kg?`<dpqtA1^>)$(<0PJv8V#!)wl8Fe1OLST4U}0}c&e8V!c?qY#S1Bi>rH)W_Hu4mIp~lEddlQI7OD*ZSl7HqDrEvH~erXK4@|~k5_h{TAFFrHAK%qUV`3b3Y`2V7lEW$%N7{9ey4c&}_a{1`0gn7PAJN2!902|d@b2CX5UtK+7NNTtrQa8Ul3C=>O9ZF2STer1{Mmladpax=RBF8v9Us?9jiD?jp(h(0CBXl=j(K8Q7{4oB5t@D;Z;+;-*>|Kao7E#C~%MXzb%=<_79m1<$6JTJ{#o3>m%yOC%XG3c`=%bTUgff>)>qZfa$K#&#Kck;OoN|D~rDU7zad#E{&3)pAoXKt=5Uk;`#VG0*i*Z7o!&oh{SjIdt!9z#d5`&hq1E=CU)OH(P{#0-(oZV;~^+QUq=VDZtE=s??6yKnzcCusN2{KkL9x+1x@LcVnPx@%t9<SlE{trbW3AK8qI-dV@R!f4yRe*oRfL>^yg>bZW6(>`9eP4{UK4Q#&R7nSD&>&Hnlt=xuDkvU%pGTtjb*8S%M%uj*bZg~`D?3!x9LNsZy5z`WOLh%lY!MHh5^f5tKUvw8(uE+_yk}CfgyYZ3L`3CQz2nib?~T|>9o+4D_eUa=C$jy8OgZ81IRW4!9rXkXLJ;YK<}+KEgW;z19sQriQ8+FqcDfA_nM8n9q{Xm~da$=|4+94r7sx!%iyqHptkwg04r&;OTdd$-OW&Dxee~M0x-CW#4v;vQvgwCL2d9BTFJeR*mlj6HZSe0b)GB(XXFNv6O#*!_U0Sp~CtP%=34IDfslWpQa$SXy@ey$dRN>QWnT$!dm;6~n>KRa_C1A42(8BA?Tdb=PrWp_H7dx1cRgD5F`ZBlF(xyPG)V98eC8I~e8)l<wP7QrjLJb5bU^VhyCEJ<ymt^dIBJ+Pt_UnYWqwiNJ<A5sAILxfB*T&tYhy0dh^698pOdzA~PJsZvF8}~5an75o;L~@e>f3rT7Zh^nni9@}<%X>7D0w0F#;8qFtU@OtU*oY~vXkhg7#y!E)AAsg5gT7(4E^b|OaFEAb0?wrxXVi)tcgNy>Y?Lw+R!7X${&6*gxHIl)IfSFs8#sNPMB}LZ_WzbBdv=Bj%<=iW6zN*bCOZ}xOeROI*A^51T#|y8(Xa02r<;7^}A+h*QO_kkrM)`L{hiAH8)7|7#%B2<gTa3fC1Cg{V~XCKsP>d@xj=L5Nmu5&;P~T3H6W{`;}11xXAJ&GYX(VbfXRjyTE<(n<xySG*p}>iPdD#8p<4~rkvm+HZx$5zSUVxaM6SdmT1!r>GIKXnjRO<E<{Yva(01LW#o!tj+`lE9+M)HaAFf@UJ)+c36dxy#+fGy*R`#BKaSs-DY!&>+y$Wj28a6sGAUBxZFV+rLB_-#Da;W2NC)DyaBB-MbS26v<i12xcm<d&=Cr)2xN#{yXoD1xf1!=Z<^290x03=C3eEuL3BDZ_@&J$u_fcl2CGVMIyQVPsBX!k@uc53(?t_&H<N!I^W-4owsEV~q2z_c1pOdJ(*O)f2IwIsq+4(<P-@BGYXaR~V{c5;u*r$+7UXKt43jf--{I4#NWaU)Sb;ad6p2L=eVf<w+hbEtsx1bQbDt6U=%-sdq#5B$z7^)r0tZ9IxhFy#^g?hjYToj=%6}n#4jj^h@cHG>0@Vh)~I@v7$%bPWwk3hQB1v=bex?hHbkyT2^Fc+lOB95j|hh^a_kD-tm?RkY8&Au52d=jaD?yuT+e9(L`*klwhqhydcF#keLXP2M}*lxKswxKZisRiE~bT*}nJcJ8Y0I(1}1Aul&ZM^IHxjZutcR_?xvY~Fg;;4J_ENE*3{gVUgPL=l12Rp=shVt<AESAk10ued?0hB<gc*2KDA}nE}pdE69q(5NDtu=N5n@}P-Z{IS7+D!3|4s-_;gpc3=#BI~AQgNn&>x)?c5Ja1Umtr-2pI?Iz#Lkd`O*nn7E1bi{_DvfAuGhXEqyqI9rTWs*m-BhGr5ln|KX=c79S6mPoLi~GF}7MW__aqNd5aN&s+#*IbiQM=-y6W2OQ<r5r=MH+;T8wmVdd=mr}Dltbc}#m6a*#H(ZMlTI3aEG<t@pb4S|{P_UBFX`v=W_7R4JS*j&nOMsgS<$|Oh8u9tXt&C(J@URabHSmrTFnv(^iEWI2<WQy?WAka?nQz#HO07LeJyUSFSf81O4Q;o9FU*NcZ$aGA7Ak!WNO*pwE+%(<;jtlUA<q1zAW*f3ytY65a+YrWf!tsu55(x`v5(43GP>67o?Gt*qCmF|rO+`@xFGM4867}z?D5ZhIhoIMV&2WJg-Cu6g%mp>^rina`f;s!rj0V4=-;R74bf%HfP;ZNC3KX)S_gAZ1T3pj&F&ZilllWMnQ3?zO$Hl=8HgqMt1OZ1)1%EXV{jxB)*jDUn(OaX|7)(b@oS<C@OE3$%yoQZXZvm+wp_&KAB1_C;K2U-o(ARy26nv=I8%jn=+GRA#?dfOn<RnmCHIoVcJAW=ZDBP4%NwIs;D*Tu8Qj-X-66JwOF5Y|_l?7TF-G9%Jhlq2`V6s@Rh0oezDAlPs{ZG18zeLD?cGoPofe+jM@Vvc7c?@V7ZLHn+w3lp{u&)gJDk=LUeWvQv3>XA_sb6hHe(rvOBXUyR+`Pw_?!SWn+Z%C;c|g!+z7bAHUDI!b0SSdF1f~?@bgpik!bjF<zavoh1O@Fj-qxdnLJ0w;I5)^1@^2ML3~B3V^mi_-6plG7Yhmv*k(@DHWoazcN)~dqO=c~Rz&52mMYYXB6=8>Q%&XJ}TMoY7cE7w&!->Bor8UxxPIxQ)QYPdsn1`59dzBKuZJ|)BIoklF218dSY=Oe8G9mZW^cV~Tec=>TnT<b0R?!f|eSwhJmI)D$BcmIN)-ti;LA99{`OlPUg%wQ5DIaOUu-nDd-iprD7XLJ41D1RMA~v6!&c3DAe5m6CXfNZbeJr2aMp~d+mcK9XQ~J*lE$Dr+O-8o;vV5seL)nXhtyVw3KIrf#jDyXEPc7MpAx>Q7%RX^~y+68Pm(=ut&v^sXiGG8@(~Qz{I)*vGqTd_s>;}8pJqk1Iu6dxHmpXvPZHwX)q@zB|@A5o3<_{8Z12O|DInsh0e%wa3YfA>*SQg!mAVQ$GT^$_6Pqw(*0a@3di0<sH<Z~9h#{D9`*Kfwf^<~UmF3B1q!=SSv%=XX1KS@Er`XiQJcd7(mqAXQ}1dX_(*#H)YLfz?yiON{rDA=^jihCmUEiOP+i8vqC6kdg{kJhQ(!)Vbq=y*8?k{l@s1^WaiLo_FQ5NOG`3ar-TJ;iwfZ@hM7xAmo_Q#oDf0ERI={ugIV_;!$4L#11+1kyy5lF<a05<2Qm230hV$llf3l?#$6w3{&aMh?vSYerAy94__F6lDnQ`n2t6%I?alqbg_3b&w3czj}HeH#cqHxnYWTgRW(@%D%t~Ru?JNjiZqMk>36-c0_+>ak~ynlQYGxBWoc67z~4jiQGtN9h(9>>a?Q#yA2@t3d$S8GoAb{@<E{cP@5QoEnwW^TxDPK32|u$RDJItUA5?%KfyX3x~tgfv|{pInQCD{TfpVsFZz3p41nL9!S0Iw5P%P6?!j*0Lb|;xf%a7pUkM3bme2$imS|}<WgT)CT1C(^t27LV0a8JdlkCS#!bdhrkHKEa!;~erwmanXZ#oooyikC9_3bcd5lS%(BI2KiaB+iXgp@co@NPNAH8lwhA;g9v_DbdS?|I4kX|7GXR^hV0q;R0zZ6{Pkj-^re+Cs>w5+Tc8V&ObfmS$fN!x_fS5zeV|%P)rUSAezRs&_r(F%URQuEXo~KgXgl3vP!?7TlVYM)vSt7ljXkEGM#}<X~$^glehqFczq*;HJYz&~1VQ4f|Zd2y<bYagp<F_}Je*f`XmC;EzH;ZDLi)9jxU@Ufl7wHs3*0Es&-M`kI3k<W$^Kq6}~D05>9r+A>;ON7RPikRL%HB!-UIEQ98{?AgOJE?Wn*SMg-dv}sQP3`Zh{(pqKH9_O#d$sd+9b9snVOx8OP3EU+ZYT*LMnUuEr!;$c#Cyk>Hy4#}HAPaATF!EKMRN7-cr~q@IW)Se4mz~61&v~&*C66`&5%H+$5WGp+C<j=(9!qz}uz$=<T}!sOk$x+dN1h!(aINS6PE+6P3s}C8wkJe}{&U6U@SXDM7Vax1`DI$A*!Xx_c3>R??V(VzQ>^6EeWHNCqzb&WXwqqfKCbcy2MuaX{7@Hfp61|pgkQa{j}a8HKP@#@OoYIy+qWX<2@n@7Hx4C+tzI&!uqNP1;0ehseC~>ymmgF5lM6bCCwVb%J$OU#o)`;#)9smMAV5buYL7Vy#}f3@uFI%WyRrSuG1FD_MoewER1drFWR)!JAG-eE<6?W$ZJ=oEZ@xELt^PZ#aD_d8&b1yF0S=SL(@jALW#7A*{`toEC@w$UdHfWf1;gs;E>Y#-`f0#K)d4qN*={nAQaRxm-mlgOCmiBqQ|9W#Leikh&q#~-3_HELeHJ>U*2$E`8B74Lxkr}B&0p;RZDkFYCgw&_tQ(uAG$}}f#>9N+b#m{EhT(1#+D(_CxoNA&H8S;F<7V_6T%52M2$nhyH=$^U6ofcD`?x=ue~O`xxuq&4m|oH}OA+K;<fa*H<y>-9nQpM%^NoE053-pZlu=~O0drU@QrEz%;5U65-&CC?PQQ@1j5+sC;2e?WpSHG$Sizv!Rh4l^Jw3yA@eAqceLy{849xBEZT_SS@R`)=V<z6Sby>O6-L*@!l;%G-U7nnuG`m^U<E{TQRF&8oTY`!jAL$+=EY>iezAnP$^^Y_`5v~yuBi;3mo{e(LC%sIfA1>GeOhO8CO2#TC+fs8ctI8%!1eVWf<;GRK>8u7ot_Yu_xCsKPXkY-hpk2XL3~6Zn|K*dz6W2r&JPL5(IIuD)gxa(&X{K9OCNQ0>n~{8U0@km%7NbcVNuXQe$@KXQo?zoS&pl=)fYfe9Mz>tJW7XJtVCmI3GYSUojE1FLaC2+xl@}FhgD@l%hWpQ{gEH>!<?0*{>Y(tp_18M8SlaSxkQJE9{i>&Fp6*zh46HYLQ#+M9<MDZ<woVRAgNRSgWVlx#$iGtDEsEktojw|sa`-wr*vGxNX5!vIHcOa1G@Phjlh-KAdXy|Hj-WQ0r6Q2@k|}Ym?5_rGMi7h_z$!N_J6)Of9BCsW<V@mPyT|#lxWjT{UAk_@8#mcI%Vt}E=riY6Ev}8=3K!lAHv^(2b4>1y9=d@62wG&Zx8dPMrxU=FY8Ocz!Et4AycBWiv^n%Ildw+0`bq&T520cvkH7-XWJN;C!3?T5OHs{26^Yh;GsGY?Z;u=8Q`&m;s+sEZUrjQuWZ1A)?ixX!%($h6=+HZJxr48ktXYCS@8Y6o*T0`?4twhZS_b*KvnO?FNM|VFYm;MHu9TSA*_aqw<=je><pH`>wH{mX=p#4(aMztDzd6v?ow4)_)3ajvL)_?bBE{Ef+Q8f&gfcY4b1Z`2?6pb5S|e=eLoC~-+YMsKEjF#P0L^1h{PicK&Apw0SNq6;eOMmS4nLj@!Bth|kr-53c?zETf}~uX8|OHvUWo--mwCoIQ2p1%fugoIh3cs&L!o&k(O#Ttl8IY6eB)A7s_A6vzI7)-aYc$^5Q9nG-{HrZ?q2}>W^{6{wI5?K(xpcA^NH<&en7nKV0te%K$2Ey6W0(-lZ;!c_YD8a3fv7dR3xSja1fchyl@FieFFDK&(&nxU^L6pH3WuSYH_(xJInT?I#`9vI8#L8j6FlPh+fKwj&7^>3cmtM4J^Uz;nw48;sUkoFf3!-szYHUTONmhaD))N0`4l(D<Ex*3<*Yc<ioi%hBC9nU)iLRZc<vtlU)c_SATIO9L}@Q@Xesn{N)28(hI%xucSam!{2l#4V6OBUUH)24V$`+(Tn}_O?9jJ5G+w?xF8=!J(qHUN)XgLucU?T@EB}E6>9r9cm<#hU0JB<&y>kiCrZjf`mIp%jDM6V@EIjAfj2d2b}pd#qsv-&rrV2Ysg&gHRB4_^_+PM`GFcu1;k?O9VFR7#$W%5q2y_8i9^5DgYA7hn(uP88`{d4P*qSCTHVq)(alO;jqQVyu<CO0x5q@L`49ee|r5hM(?}J8v1Q-C`FvK2kE-<a71MdBj_X3U_(+DKf@}1!SPG*#r>z?Vo3`2{|XNN0|=q8aCPM`@}6_%zKU6w35LI(cJ;0qEBZd;@Q4=PZSk-ILp3h+wg8$d)+&)g9%V;clxG4h=y4$+dCu<B7iiXkzPV1c_QpReR68Xu^F;}8u_O!R=GJLbcijG0H02G|ekN|XCALpg2U+wGU=I8t!q11+VX3;|%_qUZw)^FhsNMIs#$jvvkvX1|f-%tqOY{zA-Ci_<H~*9i*|$A?ty@tp<My6e8Q9nu5g(F2pVfv~Bq-rMsF8N?q(9jx6E>fWa3uQjHWkHn*0UNV*)560?}z}-8Lvl0ZbL+TRt^93N~r(6_9JK+(u+iv`WL@c2$m(Feo?#DtQ-gYydGpya$k>QczJ0vIDMP_wayuJ6j%_9O~4GyNo^9PYI0FFQl)<B}e2eHud1FP~VFVjlHq>ubifWN-O1S-(u%{hNE*Rzx33|MZci3N@W?Dhst;f(Wv(rioKl={ZHPU~Uv&vM9>tXmJ;o$WN*RL$W95l^p5xb(!16~9JR?TGCTQ_j{nSRdXepjbXJ@R_`W0;+>*CRSk8jg_-aQI(qji^=CBSGIDc|Lm>B#+>4+Zv(<+U=@9-{7_UIbh{?bB{!JzV`TOTNGYx$_}Jdr;~GpjJ2Q?r&LCJC_9*|?<oyN}2?Z1O;PTS+8cwAD;o?fBM@Y0C5ZfNi8@>B-aee@l#rg9gI)3ge*M>uM(0L-F!QXel5jWOaeA93N-}cE*b5_x{)L#!<B{Nm|R8~SoK%=ZG$$%zGUb$QwPSpIsCvo%fqVVyL@yT(OIZz<&Ji#zXqOJXQ&^hLeGW8&aZ<9=&G($rTEw$+o)14+7R&bA<XbdIGq(A=8{q|QbGv^+}v2@|WBFQ5ng>WWy4iNI3Dxz|`5xjvJ=#&UCh`VoBT(JYX6m>F3ux^N|4Q%>kL+$A_kq?c1*hC5EG}&~UiB`SieP6f6X1Z37Rvq3&w8?(1bA5<fr|&DWcP5#U-ZBwUaW291r}U@N56%S*0|f&o1Cyg5A(@=hF?*5rP8^I)`MeoyN8?KPx4Yp&c9!fs(GMSGVWK2yI_yV>e~DNjy@E=rq;@tQSU`wUQ2<3z9-ycZGzuLZ88W7=b}b)|4vU3Ev2YO_IG`**5U581z0%w1E2UKvDw9;O3}abX*OU&kk_?xzZ!uieAQLFAPRyK#s$1Gnc0*;)m^T-FXI;=)8;Nh}bHZxTFa3g-lPFQa!h}_8r$edLP1WUQj2`ObVv^DN#R?RrlSsGF&8c#j1%zv*WN57W)DH=gMm^HdsFWy_&(h&5{d_l(@bR&0@b!C+UAuo0l1)cP-KaiY#H!ZEMtt`H*$)T>01jpXreYXVsO;>Rd0D#YCKz}+D!?s$tdp(>wxzvbK}AYpJsOOJq(o5^MNt+WR8W+Mdck5p6sFH7W5OGHw+eK7Pt48)h2$+Cjml(+o<t6Ggp#?Dm{BsJ#7FLm3*K%eAOsq^zQD|&<FVUGY?sXpf(q<7G3f_Lo6kGN$L|26&j}je|NBw~puj{0MZrhVvA{wJc%}oO02fY2qw*dJCXm5U`QCQefLl0w>;-gqe5gMS*xdn>0u~TmZXA$<{LP`!(Qu0Kbw>{Y1}eyK;sG?44HhO$44`=#2*GrRJHg_DzfcbW78h7dpN`MZ*c)WvfQ`^4%J)=*nG<dZGN>S5d>&1p02#W^=?ef=I#D*|3P^aLx;fno!BP?&C5p1(fDEPxa7wQm#`!ox$&$j@&$*{Z_<Yhg|2<|%BaIBdWBh06Q@;GCKc(}FOnb77&rZ4DVK<Bv_IHHy$#0MGqi;|o?S5uTC;jIxVbjU4eNrl6d=I`Cn<;y@?D*a{Y%0=^Gd^d?Qu6D_4rfzt?<jdL^=Pv{hctdWo&Wwcx<A%HKQno#5hfH9E~w9?$k9XJk4j16v@`qbf6UbB(;#{Dqp`oG!|(ZVI)Br5c8C4maLP&LMoQTkQs{eg#+FQBgb;FbXEc_+_}o%<oY7-%P<D2V{Y_a?rV{c$$=^=-Wd{|VzO9y3sRC6BoPZNkg7%r&1XD1E$%PC9J8V8@&D2%94>q&Qz$VCWj3KiJA;0LLo6HVI=MP@9<vOI_?;Fwwo#!cpwQF`DO8GUctPC0KF-~Mq>=#{i)$Nb@V6_e-Pm_Ka*)Qk}&In<&fEX`_2FAHcsZz;!O@Xz!Hk&D4E|cqU9i<i<5|UW2n-B+k))EvGb175wxG>3t<Yk2Y+{7$O?^$GtpD^~^o(#kwf837@N-1eeScP}Ia(V{evZidQ3TjKdF7k^9tNwl8TZyMn(X2om3mp#<+A|)WwvD}w<o^d5V+t5n5Av=J*Vw2!!h#N>xiJNlskA!OVCd?I$MSfr7V6N&p-3pxLRN>@oz<ZVIaGVfL^>W;SEknEEB2)-l^~>4a_smVpYu-nBK62oI`iC*{QT#ekU~kjnabGQQ~vk#pC2WB^g;L&a*2Zc5jO3~Gg{(1jQk*Nm+|rcq^LX3$<X6Ji2)*!u!&w%r(GZr#578^vJaI+(h-`A)_Khu7a;Xgy<OhvBAJ|q`XQoiYgaX~|9(+we6e0&Xvkyn!OANLnmVj%ns!|kWbdj~furFnM?;8G^6;3d2c$b*$LxKy!i5P*0;tWj(|=Yi=ko~nqc#zRy}w?pBGv!}`MM~m>W2w53_xR9g;);}&6ln7`bC{D=GUxRg!SWVV`XKVoy@eneN;exHDIdv;eK?s!uU<p`Ix*#BGKfck8q#JvfDj3Zc|X@9c2@>pW3U)<ITNqa)T8KPd=;pthWV30kXd|pDKQf)1y~S{cLclwW9$mrqY1Pz$yx$4}?k*ji&5ISU!~cp-?h9ut5cdJa}+FAOhdcvFY4daRk=0O^=g1Oj5`qn(q*yxwzQxbXfJMz$B6gP_?3_DxoZ(>LeEp6c$o~5eB@!uBexl2Ji9fNaM(h5^^NM{G6Yo2Ed-=2*nW})jJB;j}Et0BXN>TGrDLO93!@DHKXMiQIZdg(y#=mLYdt#O_(XV%Ay9Br)n9?Vi-h3mG$)+Wi0C&X{?MzX`~AzLe-8VR7|s2BYh%ZSo5_ETAK<vY;#!V5bNlppZBP_$DngCvbr-ynK~MA5LJ;(wSmMWeK)mN+q4pvRVo!x#uBZB2&)<fk;-};@o1uoM6n}^6;VJ)qs#;oNVbAB+Df{xN(2pYpzCF!g`y7-B2lesrM#<BsN?vIm(gt&yBY-&nlJ=md~3U1Xezm5YN;*33c|nwk*bK~ni|nmP%w6`fx(DGA|`qg0;wAty0z*qzG_2wJ}A|7<A9tMxi*YT)GQ5jxsa|6T^OXR)t%l%orePgO&!m&iUaXPSU)PniU3t25k~bkB7mBqQ=(KVr$Qa2MSv=&_@j6j+h9#p_U`dajMLnkWt2wQFw&^<T%P~7E>Cqe_SrDKw#(k<J#?Umh1x8bI9L)STpki6T%@U8R2Z6sW{2${9%@?MXr{KG2>{Sok?K3_1d<iRKoQv-v7T$It1P1WFp)@>wic3QGhHkSqb#K@#iLOy#w@U)UL7tLOwD4|<#Bmbu2?O5;VvK+3S$&5bXfCwc!WN#4sFyj>sQBl7zqR8;-a!J)KDnItlB;(jYTff$W<bYQ88$&y{3+b#Z{(DNZ(n~|2IF6wa-7NmgiLwBdw)bA4?i-2a995SXC`f={>}NP)QdMEDR8yW0>X_r)rE!7cUj}zOEP$_5#9UfG{=XSe0c})L6W%vNG@cT20-h^vR9J?&m&soJ?jb$f#6GyLbCN=X#u6#%~T$F!h5otAeS(^c5?ccbf>u;T&ioo6+`eI2d2vrSiC3CVrO;-`+byuA5QY(uN1P&%7QFyFjp}nHtBkNSi9g)vefuk5{(Zfn=C6!x?g+ctRcjdDF<ezw)iSUPv{2yL5m0?@c5XLKuYJ7rS)6I9gUycXfD#F*~Lg$A%3Qi!BB-VO8KWj9m<nD&L!=i-cN9x^II(Q!-gHnZsB%cvld1y6>9C^$7{~?-wUe7r!;@wf7a;3SkP^&zBB^QJO?j>U4<W4?2C{e#uY%$+-Qr<B8wf>>-;efx?3b7Zxa7FtNa3El4OyMi^w7H}hpoem7$iBaMF9gS8StPjV(2VbBZdaX+%gI&8i;Q-w>Lk>uzZ6MYso<%ZBBW;rs++FX#OkeE1l&~{_PidYc||6`5(U?X36*FT=P-A_18Q^?{mP1Dax^bONAO(evA5MEGhbH#ArELE)_Al?(#s=+3N#*@~oE_k(@?KOR_My8zSa)f2P`=KeDuE7B`vt`?^C#|cxBq~UTRUrrgkW8lf!D7Nd8HQnOWK|F&YjknJngm)$F-bTPlwgAm<a_i7XS4i{UR}%?c4Hg;ko_TX#?QEnWDOc}XuWFSrVE1?xe>C{$lxowRW(Czj?2VPyOq3&*B^F{JmHKolz=o&=5$Kh65Tz)biVh|k*|L2*_`YyV@o*2ODdV@NtDnz;YxmR0$*H*9p`)Vv42V>b21-ubWAAP8-p4j(DTWlYofj4p_J=0%AUV1_u<53qjOLoLoSZPVHt?aR5S#zTsfdPa6lq0gh2?%!z!MMKURMl0>bpPAA-HujcTA*BWR6i>>c7-h{Ya_;5-rb(O!fH<4@Tt<$WyZMaYox;Oma?U3AP9<X*u;)zpvX(}7HkZ9FcPA)|^98{<tD7MRMa^{5aC28o(rL#D3mBQlVfmD~f|2NlcegI!wjRVSce91!<by$Yf;**}LDX|~6U)S>x5tqXo+_Zl)^+A~f)#f}yR@+Da{T|;*58{U=%)4(*!EQk>~!$>Mf&XccZ$<2{c`IEjgCU@B^G5`3MG3&x$x(Fm8Li-UW%{d}+om4QYQ6)O=PZ^i3pz<tGTTrVYi(QOeBp+1`hHb~w;i;Yyr^6r>jP+qNEF@xrd~9f0t)301)Tz``5f{W~IW91)r{p-3C&TkGxgg<zhmys@dc>k-430=qLn3)LMk7y$!;Uy~r)BVXIvEsoDK;+BXtSbACAB&tS?bggsS!-pko65ijIH+kMW*kcKWn283tpGYC9Y(7EwGB^=8$xCSj}PTU=D3%C=oKu0#!&RsW7O-_t`C)0RRB>0MkGK92^peBm!|X7E6*K4@5t7f=QGLP{rdo9gspi1+fey%0OZW0SpXa00961*I{r;KaQ_avXDC-gwauGa+1}LOPzYg)4jYsD8Ngzvz_Ai>K@)!4`_vkh;P5=)-H`kl!eT@hc7GR;WbH!8$7k=H^FqZFGSIHEF_XxLW4j_V?$&U82jp03*j(R5Ds9QUR?t#ERwwC*8>N6=CFW>dmm7|4$4V(qVZcsLaB8R&Y<1GK#N<pZ(UNzQs_i4*2)h|^h4EIcdiY|JG+C~)s8oB|3+~^AQsb`YNOWq2)<y}0^Z6%$}lABI3%>D5AB_N!oznq7iWYB6CUlOX;LD|Fid}Hk&_jqK|zf3hF?<W(ucmmI7XqRZwgl#k}Om;V;k|TRDp<8BuPDlJJ=J>E!XWa&je%F&^xfrnqKB}Mc2KZ`yKcgY~<wIC#f{-hD+Yu?fOBEL5kXivCI*q3fM7J84^~bvO)pTLGz^?HH94rqaMY+@`v}+)Z<9*eB{KLCjC9(eyZ{FQRd>5k%AC-Hh~7KwBS89S7xWF>YbLwHmJ*(BQg)Y&s$Z$Z}H!tIPU(@q#FjrXt!wtW7ADeg=T?7o?K8`Y`}8pH59&U*awJ}_qfJ{-LM%=*sSCmLP)11Go=ItYP~~Nm@N{sa+*4h;I6M_K_LCOM%qVt5cZWY1$O-AEeSG{Vd?H+@$4tS#~Gsr3gULbGq~nH`I%M!upl^?<Ea@~*(~&uFcI9MmtHQ6($yDEStBnA%a~buI7$rSoi0~nhk>#pc*)+r<YR?Nb-mb~5>P?b|0Hb~>tgqk@mm)2G&nAgsjnIA=GjhA-0(3aJ(oqU-a{kP)MA8vf`ozTnZ6MtU5v{0l_#SE`WgHa-3#fK3>qy+ZL)G4>RZLMX{|x_oZviP;LhJt;1-76JF-H+)K;;6dKK`LlnXkf4+^CwE%<PdKRCO=sKF3>C5VN*Wn=`&@nfLKg=KXPtjpuTeY6po1JEX7sThBhpa#xQOMQ)w+@RTmLleb71?ryPVvdX2^q%`M&;W}2Nwh@3MJt2x&js>PSB3`6R*+R&QGhs!3PLMrQj%7%HsXZpheg|jG~}>UKKG*BQ5y{3pesBzd&xb&Gg3C|dI!#+_Yp_$;XSAe35^n}4~Ig3IX347dxGKfmg#(*UQ1iVK|dXNbp-F=Ck*SF@nhV>!D13=;V?g@JdF>xW<S8+^h`x0bav;xik8@#kf?l4g69iIIWI&&<csN~&T^cI0oYLU{r(54yYW`&jR{Ts3pZf4L>=nNZtDw&j)d5u7w2S4%78W0LtAbgWhYSWAbN~xGM&O2hEAm#(>Crw8jM~*jmvWOfsCabT`L#&-fUtuPQ*bO6t0Dj@cmA~mwcaI9us7Z((7xI5MRl3_Ov$i^LRl^1=}T}S>AVX<g8(-X}E4AChZ1Qp@xqSo-**5Eoo`P7{J|zMRR3+4k!)<NUjc0{k8fK4u7MxVcjTc2KUldX_}_Q6o@K9L7t<)7;FhU8BP^O%Yeper(Qdkr=axp6jjzJ1^!~iVd?+KC@boca8!|{D`JH%8)8YGnad{IT3S(0By73DDEiN*DvRnGIi$aZ4Lu=;3vjreDmD$?zU#|CN+lH=z~uzj6biA{H-agOhXZV`jLObeijm9U8x=TCdnaKZ<yd?nhr~K4kTTDfJe0W8;e;WR=m-i*L~U<y!PJ+9<F-P<Vpj35QwXy612@@4)W!=an7UA&AkGKtR#@6iekY_2d`3|ImpK)<Kxv4?i22MCT#5H3S`fn9J0V9OXEXQYwqfe2@hS1<4*i6G!B(J@daesV6I99vQWO=7A!3aaT^Mt`332nD(uaeBrgT&E)hF(st^{WtgJUd-l!dhZaY6_?%W+9C%+ynhb$_pMYpJR9v7JPh{3@k)&^!G7*f)O9V&k@N0S!!x<z;bmuD7B^@M85iQ9{j-3kI#5s5MN1Hc>o;74*S@dSH5IJQZh(xV~YDyO2tpqX6O<qPLymma#EhHf|VQ1=fM7sQMhU**_i%Gx>ZymRO0%jNMPEjWMy|mf{HSJfR!`l|{9mqjdMEPfR~TO8IfKOrqFy={1ugDh}aDVCxMmuV3*Y+%cFtD>C?{_2Pk6W&h9Xx^09#;|#og=G`jFp^Yd$;oP^1$8C+My%~db=)KMRnmK7K`EV+bhq(phIGhJDf&N<*!|QVc{sZw37Yh%CA%YGT_OKqqaWYZTLCC$WCCQvd4+0aX_uE+FpnEt(bsJcJNXl&eu+sTmo);9O)j(sm;GH2ik2uk${Jo}=r}$B*1BT!Sr*moGL-VKzv{OdCk?bfJD|F+;(L2r|%8BD8X9v}CKyEx_`PV3agcZ1B%HsbD#h0yk%qV;QfJXH@l5Py-P6MBdOQIh9exRUDgh~$3i34#AW7y3W__gVJsq&17*j;YjDOq?iTR$sRq)=Yz;3*`yT;(D_DypgTWT|g0T=2p|S)1gnRh4aqqM)LUo7BYIq8K|{hQZMtfPY0mVb%H3*XtX67+hv9+@ZdNJp&EKx>im6A*e%q`P0l|*8GFOJOZlEX<8|DPyn*_q189)aUnHrh6VxjpQaC-;o(Ox&iqXJmkLcJIO`ho@oU({O)P$*J!ph_QbO*+T=?551}4&da`SzH7;eT_{ww}*qN&%uQ%}!Gogfu3S|As+8E;_roig!{)(E+>H2G9;F)6|7xw0`GDRHul`L#=1FVy21Km<ibNnuTQs#fzV8m3<|Xs&Ag5||9Yl}|>(UNSw}O9q{;)=q~>?`M9=C{6B`t7I7aKLx@NpzG+85pDJfWJ;I=0}a3z=LB5THESN39b!bpm=+`y9AKXA@~gynY=&-f$2mu-S8tTcQ2*#K=Yww$oss{T6tw}~U{BhipeLFF1w%Z$g1!VKT__XL=|H3$j{<iJy6o@Q;v<3g(r0@k1uR%ZI6b)~aWFpuh$KS`VP5c)`#Tc%vDt)n%&dF}w@q%(|2+l@Ox!>XeGkjWaTL!~&?0ABw23K<Q#h3KyR8T)r$!_nVPk}6cr-mv6nz(o1YI!CQDY{KE_Cg)Bc`tL6b?SP9BZyXH$i4<vM9?TJ-5M{Y}2H%BQxF&LsomNrmFV>u@M*_hVR5I@BZHRV#vVaDQaH;BIrx-gx(;NagUGRVnU7h++E57$49ZFXL|Zx-($yVOh;5FVP&*GsewSqmJoN5sBO^ubb|!6s-Ptf%*2o9FN$&pI`@Xc-xx*J+wk@Yi*crX{OC<;9{2i@ww*qtB1C>{;Y9?xW6#RnV6Z=T6?f$gHEN|07OxW(_4i7ezS-6Rz+R&!*<+mT9UG)^!le|Qp0`NlgxKn+<BL0G4NP@y%?RG%5esU%|2qnNm{8s36^P=i9~3GO0-MgI_YQzNJXH`1Tz|c_TtY_sUtg`elFk9Z|C;6?cyU6tNdY*WMKH9P1qwegH7~Id4#3&l-4rHHTux!ma+orD{C}{~b*rL~PEnU6sqZg<Z#O~<*me=`dSQ`=<Cj{NME5hsp(~&C1vK%=<JBvxckE48;&Go9<FA()Id9#y&;u)WU2B+xvvPmsZU8kW9`Ibu<?XnQ39KSBIt~oW-p&ZHnPZ+Q560Qbz^CAzi<xArDVvW%4dN=v&;=&plu5R7$Tlv!(T-gXYmBdGe!mGX9HibtLtT&R<qMPoNhvB>D~{jaf?Db+H%&hCZe;)TBp1Yb>HNksaIX?W_cv#pS;`;%>!@NTo@}s+wB9QzdA~ZFI+P9c7jASedh1GG(i`&?3{_F!vj86R=QXK2;b_<)tdXSrE<oRh3?En_E5d+dfAZRr&oD3J;3#=1BDnV7!;nk!5SB1J`CUXHl0Xs;u(Re@Ur;&5T!z3f#h2N_X4yI*m@T8wmxN^zqTce#$Zf)Hdh%`R(|FAnti#`+q|$F`R%lC@aUVcPj=))1eSVtA2GnTbgbAI_>C#aP(XAZ>q~usTY4v@66+@mHvq19xa~V)y7V|*7f$22q{_bR&(>DxYst0QB(P?2CQ7IUzTLC`jA{H(P_KV~152B1ayZpi}b6Dp7A)pUFKHlN;`0k8jbQ5M_WKPlgTT@VtlH3|$PWua92m}uGLv5P0od)%u2d-C~Fz5Cn2EJuEZzO$<5I6zi>6I>)1JJ3n1$X#>jEJX`o>8_Nvjoq{EGGY7CN$%`xw~#7$*%I06<f=aqLBYSW=^~zYjoh<IO6re)d(;BXlq^isg5D8Di_oPvDcBo!u5#etbBp){|-xdH9a?nIV_PMRw*P8ADdyz;^rxV=%utDu}3vaiek@-aBYHVRpC$~egRwA-QqG<3O!`C;xFr~@r!F7CA7glbp7msg~T~DSt3`JbBJ?LR3yYXO@CmL1#~Zwb9xk*n!TT9V)PRA_`bD$CdAk;7K@L5xD~dSe?{M=Sik~a=+>WBP6JrKm{{dLmlo>9K(#AMRN1^38;eEN+&)isCVepnx<nG8n3m*W%?|VvQ6rXx5FFT&1a=8IGOmab_KXs!8txW1qdJaHN+x1XK9)ge-KPc}*AVubOOO`f`XQ)^P;YObTGL&<fpYJX;6KRH6ZEWpQa23mM~2=+42@&`s{(7mZQG3(^mN0QK%b45RqVFd$WshtgL-ovKuqzMVP>9QO5+v;4p*Mz4OfCEDS>Q+ZOx9f1wy-E&*SNGbwb1=_TH~)vxSK{7SlJgOPR4uwbh{we_I?Y;|UVx^L;3zz<YYF0Ts<|TPeDpeOc0%f?hy%i~bD=bQ^~s3SFa7p;ugssx~5nUo|7=0!(UKIAjc%(m+BA4=%@R9)CO4_r7-(56wscTgARpEo`-xmOeB~x_C;z%GGyC0;Mp)Aac)4)gN_LqirQ4?_k7+Cyktc1u7spj<shQQ(X-0a1$yT$WEnheo#P3<1hX$tGv0j9%Ic-I-a_2Lpgs<#+m_cHB(L8$4TaN!ks{BSUXYNdV^x-IZ38m^Eu=>#pVh5os8jRrzDvAFJj6=hyv20GnwP@A%>i8L7+W8Dt~bt&g@TA7rjRU*NNRHEXg`dVd;w~I><K!h@py7ESn+U2#uQJ8L9%}xMM%2MBLf(s&2<v>E)D*%Qw*An(8V$2A){|q>Jhfek$<SWa-tsRk>qk&i)t;ao9`zYuvYb+aqa(0xwWjREvxIGB>J4%Cy-2Aw)5eK~{iQjDP#c$JutaX7cn}%-Grvh`%4O-y~9vRLGhA2+-k4R$2Nc<_0W(o0EVcqVj>c@do~>Se%%CNz6Bn=fPV3Ps1@RbHm<7Zo#Rh0z-)R;`8^)w=2*Mrgd(zPqtysbBGx$0;G-w9-y<KqIuY7f*r+$dRbFmg4K%ALCg14)8^H0@0mi6hJ>ADZ*T#2)DZxB|Hs1yFQ|GY;G1}mL*`#GNGa#ry+^P6N5>D#Z&srijL<v+T^wVjuByFvo<hvj_hX9``yF|?`2sl`iocLUirX2N1K@ipfU+gbnmU?JrS1f;LiM;OmvL6;yO4Z#$}Uq2<6^^k;BNeLWw>s_?wd@iH*CKP1N#%O>oyxIba?iP-FWGgN;RpuNUr8)i&S}%z{&-c;=VF5UbX$P7G0Sp+5C-NEQyu~?fe)fY??PgsYz|qJB5Xr4KJq0Ozaw@wPtXbIOU~PNDsAU!a(fdiy`Qh<_bTNS~P8V4;%}-e0fCGlIYh!!zhb5I;`!88AkpVS<e9`K8xFajvnfLv7u5h=GBj}!)99reQP*UQ~NJ!5K(V<py4uLT$tg-<YN4G#u6a=x{3R|qr9M7Tq9K6xKa!06>X30rQZ&<!4oZI@bXj1YY!eCPLVx)%&9ubdGIoRi+FbyzL=2YxsC$DIAxfh!C`g<3{vn(F+phCwqgT78JAd%=U51bBXA2ztYk<S{#A*9xNi}S#B+%}xoeigmllz&4y#0U(fuigP(R_Y#<1mjVqjh5@{z&S^%x)u+<O#h_3-!B-&o|J54fGU--uraROlej9u@(-9>3W!4c@ea8z`H2z5<N$KH)b0Fa+9#$Uw*A!i1l3ynFzHjOAPRO^~axY}}+Yx<w@VI{~{2Nj#3VfJ)k=rdO$uk($2l-^8`yDkSLXt+x5tJK<Ju(6uef5f`U_I&RiM)M2ZFW;mJ%Q>%t!Y7^ZcX-Vy7M+sv2Y4~JnOK)dtxp$gcHkEX1)zo5*NXF+8abr%2EdSvx)-nL_nM`C_&M4-Tq>J_CXCvrdV8FjT4TN-&zMw$BwV>f$I+8Do%9BI3z}bSWTrcyQFx3pTEJ2v#1|4&xIAoDG@x>e&aLV6;nUzKKDld#M9Fn0!qLmeGgM_D+<a9?sHR%;Mz9Q8)KzwrLHaR1o*q|2EU;G8$?thCo&aU=5*FjtSLCq@G&Eu$Fwk%XH^3Tx1>u_+0zVqa@ipsI1HUdp6$iZk|=!UMCY#dp&X6mK!Jbfy=Y6mw?r?NVskKU(0&Y9UpFmd4x2*~QStrSiHEWQHh(l$E0#ws;hW#f!UFE-35D>fe`sD|R>e|S2_EE33_BmrpuuZ%Pq1$(K_Z~3C<*d@E#%MKa;#&lmw16gJ!wyCxr3p&&qKni}gN6blNxul`e+<e4ML35`e9j@?G@C7uCI=5dF7VM?le`sAlu@To20*X;(P>9}<^W3XJCA&7YvdPi8;P+zFoAU`Wgrx>*GJReVPl>UvjWD}8ATU}HBS8Si7@%c6@QmT)GHACpja$OdpgzTuvp;B{&Zr{7{0|1R^e!G)Mp8o?TVN}ssEnry+PIn)0R{ePjTm`90gT#9BamGk1<05TN$dtkeO4~^MKpH=D=BnSZRAha4CjAAH#p+=OM51rIFiDERBXS#0gjwBR5ltYJ>;D;ABNwzlHbh(kHiX0y13RK{HrvARx0>14+&-ww81AEIJiKc1Iax{AjAM!T!b7l8;J3`p`q#(kU8~ZOvWkmcSm2&p4>cx_oDkY$1g-vEwx#3GDS}ldbmHcr05*=RV}t>r(tyd`#*R$J*Al0S~MIi7a@o|2Kj4A#0I!3krO=Xv`~1Q1hklq(&|3RIvetR4Xg(kH(4nVbre4;j7i7}AUO;tHtdJl&EgcneQ_;;IKQ#D$lp|I{|!P!mYC%UemqYVUw$-bTkf+WN|?5FE40NmA<~xXF>P$w7e}$>k2<1M#;+`0KpX67{*cMYn~{RW3?)pCMP-N+at}|GIrJ@Wj$9m0NDsD4QMfT*{Qq!7<rx5vr5aw)&JP7O+yW!lmP>SZIC7Q`K&u5GF46ykR!*Ohje;7sb!1NI!rc)NZ!AEX*U|kr0QuootX1B*p&gVF-kC~+$NX=z>=jT@oXimWX@R8MutX&IB6;{?-x#G}lpIdFZZvze@-u^ln3=<@XW^NQEmRLZ*3D=&$$`|0-??cKPYZf!6Xee94G`^V+7oLQDp9>OrST|{P!LUElNqMjxx8X5j77Gq<QC$4N8b#q?X;9o#J}{=hiZG)xZ^CMLdwMGaMGAElylZx@9&hgh29;^V#6+g&}ImOH5T@rGTKAYBM7U0`hJgKs}KE%tx*~xbP6SAD8EJ#OriBui3Si~#$_{1`0E<ylr==**xM)jD@8OxF0gNaBECsj2t_$|k)-2+@i&Z<&wARwNm+ZmDUe$xQ-3T|64>6zu<nY9{-xtPgum75Tj#R}7r=MYu#dG{QONt!_vJrcCeYb38_UiS9b=*AS%@vnf=T9-OKA}@?K2#WT8t#|KZx%kwpXrl1bx&n!X=WXe5|j^{u{;q>Bw^s#w|;bQBn}w7>dgpdNnF-EUp}-Tp0U$2klfYb*<tqD(XEjsl~ptd>Vf@*oRt|LCnDTu@Kv&s`J_sKF1`x*6#3F(`qhN%OHr0SScN{0;y(9a886W{D;ai7s~FWP4*^VA7m*cdvBqvGxGl_h=4etP!&z}Qc-t#&7P6c({Kot7Qn}LyWA>{(1vg-M{UOR6U+yD(k!mxgWzcWNnCzWS)2r*!|I-&$dzESo*!E_oMUl;^rJL`0kW4q0C<HQf09NK+Cgfi5Exftv;d4pDqb2q+{hJ{LphQ&j6U*5t+?6r!qreLEtSsAl~8l59N-_Ofu0Sv6@FL{$6zNIIXiiJv`6Np#inyS>_g}{nsfXarq{09RQOM<yDn5f%+h%i%+OE&bbA&L_4~ODs=Bd^X;4LvP@zMV2Dk2~T=q$rXp%FbxpKJ_8TL%>*py)8XKM5**ITR(b4BV9O{VH&n{N)CB^;?hIDS(vcoN-?rdK(WTAZpdQ+!Up!1%{S@|^v62jZcSIqbQ@Q}0B@aT~F#ajtI=xU8uf5vnUprP?lV$lBS4vuQ@7{`lBCML=@mN<ZV_Df#BFIuk4Bh3v3KMyVKy1fJEi>mdf=$}S}HMQFu205~yNOpYGnO5xSiUp`K(K~OHyX0a&`U!#F4^mAj&6d+jPz(aZ(A0sz+Qwzh=T7Z3{@WeYGXrgFoMW2|Ts2G5al-&rl1E<r&^M45Ttln3b1gx0NO6R*h%z@>|k8H4ssooj&Yv`;9K?7~VgWk2N68bSR(--2KJ>liYp}&QkwEkUILLY1{L~iEAlY-mhiQ5zKlDu1<Xw9pnCoGlhj|}XmK4!Ns^3AM~23OxAh*u!)2spU`A$INcwn}j1wFC6*rKb!|BP%}EVwVC@HV4D<lB=Nk>_tYk-dQD#;=l9rL4N3WnZTAMWJYw!TsH_AL_Y`#mHxp^ps#bf@>n^nuM_{DcrIIp+pU-hG9^a~GJq<)*=>U)0CzTrX>$PRB1rqY0!?cy(zGJd6JIws>JXVV)R*I&-7Fa&hb;l!-C6IxBsTcv5Q0ONyIcwg3Xkj#2k`@r?`kL!r2_jDXR*DuvEm{9m;!qN=n0cAIJ<H}-cVXX^P`&Lm;wdTQpO&vptLgW4?fjGgAk`Ga|F%ZdSWaPyC~)-*WP+L6xWmUVU6(KxE1F&m_YGqf4e>HT9mS}T9G7su!I3wEZ!7s(!%xue`MJrN=M1gaHmcW7H!B|K~ZcdgNPGMwA&JN>xltRSPsb!jq>PD2i<jS^Z$;ld<PI@z7ojzwo9>tCxQ*5y^8X;hA$UHiIGW+v%h5Es`#cfSoFp1HpuKYk)bX%*jC`jE#PX;_?3xs%at?W^LC)&u-i3pN}z`%Q>~lUJ1jUPXX7_r1`-nqD3Mq<5Y&b#@^6$F1Vf__<&50hNS|0S*@29N#R-h%H?D#{Q5)c)2&=sqWR{Bu851bjgk8-~33oFz12bq8{S}H!UDR7Q?P!K$zjae}PT~Yn`PoHE*`fekS^7~KI1V$o?@4gt{Pu8DGA2`;dDX55YDT(~fJDb;EbI|GJVeJ>QXCo`%ohTu$s*oj<5Hb!j-CYV4-{;exDE)*FPppQCe;E=HUnuNJO*Gru-nhZ@t_m^F4@T<Zc|5ZZ&;}aZv+I7(@-A?&w!UW(9J;{s#41Bh=~HAtOG+4NPY7hP1Yl-i1F$B-^23%_<C_H6|RN2<c;_=_=qSzw<2QOA4!T3$R~lg_S0M`l`-=%xME`an3_Ayi8_kC)rxQ4rv@HA`hW0nJq$|Rkrwkoukc9kjusPz?SonwQd(eC2jQ-*&b+M!>asnq2}+^kyA2Jk<Xg3_K+|G>pS#vAZaek%5Q|HWAj>5X8Ve_t14-B?QbJj2(1cPdS(pOY*?681D=6XoHVfb@7O#V0bMB^6D9$bZA`j5>9TXSVY6aNXN&5;TVTfU`gV>qLyNrt9a!J6LD68_ssqI+I<cu<aPX8Ii#>qMa?ZQ7%!XR~EPR4)WjtmiE!#=p`*?C>D&Em@Fg>eu|>R-0V@O!9PkFlx~R{}H1O|RfzRh(`f1><_FK<2=e)(kk)_Sg@jGtdGwe`)rHT6u5%JR@@udg|2}9D-r(HE><@ZV4eP9^qv43-%2rY;fU&d+iyjhgY?AqHRbJ=LCj;D>+}?r%Fq<?haEvb0%L6%$1n`5s20Z+8?e5|L77n(rTbzG8jB;xvnTGv;1P-iEhMwcq9?{;V5-pGGa5nl6Bh`rUaGtuI>)iXDe|3KRRQDp_@1QVw3ysh{Px+(1#ga;e~!fQ$Huc=01q-h3)taRDYe8#TTzE{?GPpE0De=L3pVH<^5p-;KOg}moOo!Z@W1mM9qg%WY+LsxU?=9rqqP9lSf{sR&W0~Jj1Idsi_mej7&0~F=S)4%@UyqQ}{4-?62iUO(Dcwx&T#>MGPbru(&za&(oN{?o*~@o-M<MVD)`N+(`NFi3|iY)CC;<szusQ3}{5!?KA3y^Y~k`PtD}G_;od9MbDXr2^>C_FUtKp-g*N@Ad!w_;0SY8f_+shk`ZrOH0WOhrt@9W;GnI|a1hUfJRi;|EHneAW2wPO&^iE6AxD3IEhmI?_p$XJ&LP0m+x0-r6%Zx_<Of$mftIq+XVd|v=7afG45-0>Q^uK>$6bfu8Y!ZiKQ0GKidM=Siy5;-2u}@;9<=hjFBd4nz?6N4w=i5B*-BDj1`b$ig@iDCP1Nre5ts39ul9#ee=6V|vBb2=sUY@aX#yF8hAz+3rL<jm|4FSZ6imIB@1)avIPjMfem)fSigi}He%r#p56<LJ>Xj0x2sY=ShPo6(XEH-W?X}lXg(MCXBvilb%GT-w+Tyl{OoND4L*Kw?i1|nujHONVC6XG6+JZ+JAnb?CLwVuo4iZ~7Iv4J`e7shK=D;3nJxpL&nP<VS-(iUh*V^o$A;|FN50y9?7&&OEF9wBZPS>WZ2GsKgDoz3l4ad+op0Z4E2@^or;XF)wv(!hIUMtC7^uaw<>@u$|j6QJw7+yw@fStiS)~LS0K`WLkkA4(_8~0@CoExt~+RkYc`fKU)pf4q3qs_}`$_GY3nJ!=jY~ok{Y+S5x*m!+B7VSEAvkW$UQg^WK^7zDStek$gezbhP`RE0IgywjW+0EUUXn&A$)gcl7MRT)g0IO<TV+(t4lcFcg`7<rrW3w*;^!PJ$u2WE1Pzgus;wlQFPk+V(6S0Ah1@gBc+M9ktm@J@~lbGDK9JPtl`KtYy%L=(+4jq4%hyas^r^3v*3teD!tTNnM=1GqNbIyIh&4<>CZc4u^{eAE-kqn6db@Gld|JcCf8i*_Ssz8{bKl`Mn5--qp%t{$1@E*4L&m<VX5~tJ3_+2NBS4s+)ax2eabU@ohMW>=w9h`$o2Cw?5@!BnSd00Vt@ye*K_|c-dHM@9S*z4&Z1$U1h!{j-Guy%SI?3rX{cnpfkVSvcLFGP6cX3GU@=Ww01-IAYUI-CtE^Ry$D_%i(R3h0d|oM)8XvxqSr4SE;1hH~AepWrCW6(T63{-h7w8|O%Iaq7XLE1RDwQ2iQ?P)}yH@B%S?$A_3a)@L`W#z_loGyVV?_;u{3z5wvPFPOJGq2)L2`jvXx6!Yl0q{p~gO$#@t%NA>b$&AQIDXMn-i;*sjuM+(aEMdz(JsF_`&8Ow-7KqpD>QBS!FU3;&>y9w46W{g{=<<~doqdUJBbvCAe2NDYt}j!q(OFLk6mqr`u&BThYAH=pq^4&ZCiA!^U{?>iu5unaSLJVYvE9X0ZI54E6KWLdxpgVjy06%)o~CG>LE`p-%<$SUxqa$OF0-%Q6M*l>mf{h_KO=w!bzfQb0H_OWFFQkg^YT(>@mS1X-4Z0^y&m=fbnO#3a>4!RL!h+546e+F$bb96$fRxPo&y3iV4gfAB2r%AdOWO|9zDVsvc9Tt_v6B~peV2qI_*VlDn2<;N{E6R|3A>R^c5&n1SXZF%_}SVyXfE{q0iJ5UtwV)sFyLM%tC0-40HZDoa_o|@WP@d$JUiVwCoAPI@^e3u;?r?r-<$9TU{{hn6fB((S{*Bh<FW%K<}OYH8f{iz8Hvdh}_1l;KbOW|MY_k8x)2Rb0`_`6+EZ}87Q!3H<>GRz7s+h8W!Lo{#UI=s|jdbYB}`OTd%(C1Tf7&#tfxpiBy?Yb8Iwzg@%DpfPmwPNK1*>b2Bav4l4;>VVDIZmBqqM*jG|Oe&kX^0maApy|qeU@qpkandam&A~rxtn6KVP1_7ttMQA6ZB&TTQE!8&YG2~z|gW&Dypyx7OZE|r>3XZq<gVivucKH%;-vKmM*G1je5p#w}NW5Ng;qd0~wyYWW*fx1?o<Tz)fXZKZ-Lb@tvlL$lwI;3CBE(&c`4IHe;BcfdWnL{HJWT3aGz%T0?lMTeFw`Dn2k$U^nZRAg=OU`$;eEF{4Lm$noci1(9s@Sqfxed+N99(ZicSl@U#K?5?}|#z&m`??iITU2<O?Q%<qLYoghH6;U7I8n5IIz%lrlt(GIu`dV|`C754>l-dz6d&O_@<w?^XK%I!20sohzGT1lFQ>c+A^w!vMrIc#0?ACy0?Vr~|{gqmvyThXdSTtLQ1MwK|DdRZGm0<x)!5yA>;jbhnG{H!MJZVQ={9Hymz@2Bk~++`-_cF<;&mI?TehF_`KyHm)?5ods>hZJYRnyN_+6*XdvB`<jXgA=uFW=6Kww3d%AVuecM0nV5b9>jSYhMd3_s<|iG7n75_5Ou8lv{Q{WKhV*NW59;CSdvb?`v{sVUg4$FLhdP5;>rs42Ct^!bOyWawm}WQ3MHlG63E2vRUuNoVI**o|64`#*ES6_nBimG-9Njk+p}rzSk%^|!t`?PK^rU2U3e(~PTR43lY_VSbrxMLe{33$z;8To;#bG^5{IOUXc_CM1GNW~Qn^U$m0iK(EWl`RPTR}fWcTh7%6*Fj~{Kgov=Z~Obag8$cJyzoyaV{f=@H_Q-rbVTp1@wp<U(x{E%fl4ysP2cU2Bl+KhDMVucVm37txRgT8YwXWrk;pfXN0UiG%woW2ZDdWCHM`*7I%tg@fp69a~lCZY4k71$u8jQn{{4I`4})ZWwKLhw1in(<{FINpzKB>%xeSQkKW?qFGdQA8@dOk<e?B0hSiTEQP$>?H1MmA(>`Yho-DlZHuNRyqSH8QBBeH2*klo6P|M;^nrt^E(1^vUdTR{N05MRdbP}_W9ID-+r#>a)zgxUYzt5?7TK~&SkR=YD9=O7>pe4b)1aE#3K*AHH_5G75gk<U#CQ$@Xs;K>P6Z5!h7!CLSG@sL^@>3jj5N+I>GdKet-Oyx0SGiIRBX<_PP@Y5i;xxPcp_R5ao9{o=hN%%#01eaPFsvC-&KcP&Ei4sSB66IO{opO)@6TyC9CGv`H%wl|PP6Ee3Qt$wB0vMnobk2nq9C;+;IAbwvUNhR6;QoI;vrVQDEnvQH=tT$DwMm+5%Xq+0t3|=q4WXyv6oUIY&rO`3E?b3Kns5u68hTv2<4TJBvftLp3J*&Bx4uRQ6x%C9sm|2H%sEI%(A{<g8g%wvS$DDG{o7A7-QlmtXcdU=a;QPgx5F@sRzK|6pm*`6uH(~kx$99T&t&zw}@+)${y^Wa9z(4kSsgCmE8y&v)f6S1NRPs+rSA(G&?lY!<*+4Td_TeoQ%2fK>{nBk4#Ra5?4sJjr0ATM&wxcX69|-1|c>CxgMf4;vXP$V(qG{Y{Z3y(qL$ASZ%`E2X&?$vuEu_kn?tCCUZbn7)RE(L^y`SWU#IHVDmGnxA*DC*Lr>40oGU0+*R(vZ8yIsrLQUszfZ@}y-ZeuiX}vn6J~F)h(r2x$jqn|k!Zo@8wm)>cQ5j*RdeLmXn*E^etdmy%zQDJ8$1bib&gn-OT!V81^N+zn*!Zu6?h54Z00ia$H6A%LBFWa8gwqCC^pses*t=@(rr-?Df?SAfFo|o5hid3AOkmAM#^Z*cf~+zF)on%<;=+u(hTkjtPE`qR5Y#kV0D`<J66wl$;p90kaX;B@x`osvWS8Ks0}^>)3l?K<3k?LhL8t?iWdBAkiRpwL0Rs@<%F@F%H*Xw1P?=lB`I=S#ASaF6kEhcUiG!$PvFA#1X)|o%k%Bda2cHv-Um574|4tQXOxQ8TDk5NLObP93+0H-!_>r|fyujYSid6)ju$oyNj;Kkr@^X-+(yP3>G9cDUkCFY18{M%gk8Ny!9HHlPbQDi6+Bk|HIzLj`}x7U=rVH7bnF~1mrz8^53hY+&vC)P)PgSyb7oADNLWh?|GFn^xz8G}q%AS9-vEt;MWpHD(1#0<o(R15;efKW>Hd|$Ml3!ckj&^O4F@@D)C?~~n|m7nogW3dkdf?7uIK+I`^8P5pNO26NpAFa(MqIZ*H3yTgq0%iNF%o~wt>6`XsHTl1s32N-GATMF`xEn9=M=36n_IOz_~ykrfH!PP$w@7tzFwa;G~)DuG_{4_cV%~r^B)fu~u+^8O&zl`8S5nlU7F3cdkCkRFz<h&(P(xnur{2kr5IIV)vjx0<d&tF*u>00sihGUW8mnVo@Q@c-N`WnU>+t_d%hQU*JRo4WM@{t!r8-#*%1J@gwi8>8JT!VY7Pi$)=~v{QbkCF$w=^MBO5*+RZeO&p2UYB>@S3+GJDBo&?JH=h3QE5dJoC4grX;08VELYexg5)fIe;01&Qd)Q#aj5P3$|tkZf=gk2`Adq6+JCBc`0V{&=N6N$q7eC2V(n9_5=B*<C-4_NJdb`jNCWOR|Nlgm2f+Br_thiF#l?vPIMRo&q85MYjb*SAo3mZ5mY6PztggK{5T3Uq^;N#P#LM)b@g)0r*}?OL=t0b~*zFZ<yEg#Ga0X(7EpZi^^7=_y+Dp10V4#B$#XJb1=@5b3}m)U2;*BfRTC?DO=z#GaM$LWW!d2MMA4-jIg}fm5X8P`**zf;G;&#52$^$sJ5t_(Sk}YHMl7^U+`dy38VSP&2)8%j{+@cd+Mj*4E=Gk`S08(^{8(WQW8+{_oI1->sa=PPd*~?FEi13nUcR48jig-6e}=rJpcMhA82Yy}&LBS6RM%kmaHv{x^I?#nAS6O5*P@i4zP!n!pT0>U+fpnchxLDV)6fn?NU0JNir^7R7%)UaO34_ZKd${|82h4}@F}S<r!l03zw~Gpfg^A}D$tC;PN}6|L1@Fedh4Rm*gZ_o+!>D09hs-3Le~cHQoxQD@y(seJL$BZ2VV1jl<KDqX^J9kWv~S*9BvAdpwqF73CywH&^tJ>A$=p=+BsLZA}61kRJFYwUP)TCytgQTyC(Pb2?8b68e4&QaVLk1~jP=A$8bn~-T#b*7u>hB#emV_ut%=&$t3@1r}fG4mgJ*}n**@>nEl_CysWm%Nt7CnydQqK{1)-{NA)56hJCPw{JAHclFs;jxf=hfRZB#onQ5_Eoxsog#O)P2gjGZ}lmGTP}D=a&Z}1|BCT?z}Wxzk&X^uAfxT0Z;>!ZjhzQkT3iWmW8>u%Y?!LPltc;a=^rYcz@kp*@1kIlT~Ny9SzEC@MLITa)W_VoDgCSy?CEn|l;n^Mdq3@ao<|NLnMOWrMCAP)4*8Jv_QaA*s!<sdB&s-#Aj5z3L+)(f#9Rhar6@`eP3BL6RWUjPX|s#Dr4(eIGr1@uA`rLXd>{gWe25Rp7Ihc!NUs2IpL~bcSn}Ofx^@^fhUX&a1UNE#3)nieMt(}M3MYSe1RaQvjG#Jz6UY!uvp=?y`QT)a0^+T9oXhgt5fwm!#JKq02|Fy`qwpFGB$e&(?Q>2ahP-suR~r=sl1v&*oY26kb0msLcC2<fvCW>!Iei)&`*OKT2heyySZ1%GJ&QJp!IP618k{&W{^38sw<#vmOG1DG^A%K5Mx2P`N!0~fvEFst-8x|MlO0jctdp&%@a0PA2@$~Ap>E9#UY+8=8Z;b^<?1Jrhu%anWm;S_j>lA+A%tTA13lhBh#JfUxL^$y6zZ+0FYm@3QsLvqA}*3od>o-~39(ix^JQ^yNL3JM;es8jR*TkrL)b`Qf)~hNz33$k1KjzD7sZ!DPlXB*g*NEq<el&{mBBSJ>=wBjPU$lBHjtw#B&bha{VuarDA5@<AFaGmgKa=*Rz{NG*w#V@ZqMg4W``44Ktz=lyW*;V=)zQKh?<tGIpg)Fnt?*>GCt$ws>GCuJQT?^#Q#+&4FR&8IxG_d-xOhM&rK1C6kv>6zFfBKG>zZA+S8Vn$$HBR@LtqfH18k0Y2+a3+}i6*-?e~RQK<2o&$y1=h4q+?ael1YQPgmdb<F{4-L{(<07JzIS~rPPN>FYT$D?iiKSKAwS`b#vMZVW1?1tN;&R$c6@)UYlDQu!nX&^QW5!5tIIkz-t`vmtuD$8FKJG^PmuP<|+;;H_OQOMrIs-*7OD%BL6E`?Q^a6(`Vxjj2Axx8>oZ|j!bEUw?4*#r@gane#Shg&k8r3zTEjj{4s7s;2%w^JYI%`O+xogEn7QFt9GSVp%pG{{q!ArFqwIV%~7DC*?xNb65(xg<F);YzRhw#@6Xx$C2h<q$Z?sgPi4BOW85HwiiV8gx?PY#yHK85`8;b7<4(>Sy<@iGnSK^=C8JYV%I*qYQN`p2eixn~!FsxAXyf)_$%ih!4&#<wx>O3p%rb<_Fpbv3||g4H6sh5a^8n)?<W{vw7N92Q?qyUvb{?bvkT$FZ*h0j;A`&HO^=OMT+@EhQO$GVAy##M-32`xR#m683!cSjXLlVj`1nzjBraoZ-hqEqj<SOvX7A#OlhdH_Hj%_)Dw#kOV~HvbOowONp;R*PB`a35VxFM3nZ5a1;ilPdaXP_Ty=I0T6YFP=icb+J(K=8ssY%+=ROdNoU$}^jNE^7Kf{2+(VGm|?Iz<IA(qz1gT1#eMTlLK-$Phqk5bd|;8q+uKUh)tEZH3!VeG2PlYs<&Ee*e<ylTj4@vJruO!mb_PdYkF3x)tzds7;>Mo9cSWP7Rtkx5-=E3qbRymZFszeC_A(E;$kcFHDz)#=2DA0b_=hTA6aL<<IbqJ9s0Qc#zv&M?cG9SUqY{BWU5&Sld1fa9<-_>dUjjM|*Aq2dydpZbR3-$GH)_loUnsXO7(05IKCYLlpiBd*H@sE+eRMW>l2D9w|TF;z<xWVgWKani>DPU608E8;*9(_LLW<L^=q970Gm@E2<xJn`SJyD=m|EM6Hr{QNS@(`*5PL$Hg@!3I`esQaGu=5Ybx-Wj9cE`P<63%ue&{o?Gw!#H?jv+&-czc$~+mp^+rY7IM(QOSQ}Xb-Chy+(d(gAgHt??_xN_Al_<-kTh0uYEY%yH1vrFME6Sq}nU2V3ved)M;<3-w(SqZ_4oOU2c4}Hx7ti&@%4G>*>Qogjl;PZ(XX{(xO$~1rC2UzQgtsfZ65$y4k_3)&u$NhlCnevrEq>)?f&+(n%45Q3~fcJvEmiQ|%g`z<Q6yFtUk$DLNICnfL1aAH`UYR{ko8p@{8ber)l;_Vg&z{V>(>T?YYDiON3p9FfcE=^VSB2^cDiC97`bmx%?&94K8pUjTa3YCB)^bT8vHz2hT0cV>TWuGiO`XxM|iAd=672nDIn_^O^}DU!0ML#|Rl&y-$NFxPnU<s>+1t1fve_24dMK_*BxVB}51K_yXc>+AuGZ-?1p=x;(&YM)EFlmHPGI$gxiD?$bl%b<DR_k4L8&&O@>HWG#Ey(8i8A9PfgWG*n&p)T%1k<&$4++f95gDS*Axg8Sdn&3y>eaBXtw5JdHDY<}gw#(cg1E;%AxSRM?7Ig+XpgF;Y7R8<AuC568d-A&2-*><d#{=#P47p<td|J(Al!@E}V~;@)gLv4-Osa>NQXWqgsB7~2Tl6@a(K{g~^dr|jH?FB<vMG4J&@%XC$|o(50W4!KxS3s5MlU1O0p`r!zX|#{LC1@c`5zVLiBX{A@f&B<&^gxX<t|dyu}{DvLGAr|NSU(j2NF+>2`Dz9OzngAB^1|*p-&(S)qvD&pm1wE4`&x~ej#2;->1i9H$i7UU`?H`<=~fmZhSuZllzBt-}?LJuwjg}!IYb|Gdg?2k_(>}#eZ|fB7r@Lq$tm)7Dxcic}oeGoeH_A9@wmdu4a1p*!VdT0{>eemW9jxn8h${+W$=wOS>LOLQ!Ity7(dRfBZsLW)*(Wvg|W#_9wjz+tf)))P3SOa^NU6LF=<@5wte<!FhH(h^_V<Lkr4WQt=NiE=eS!{2vDb?w&Gm#8#}?8bjOmR|p2I^JNCTp4Dh(mxFUq{aiY|4u`V8h-e0516WUaiKF(O!CC}7+mh??1`f)8nI{zpW5FTrBCZ2|BBQh%UC0#08hKa{!cZ*^Ft~?5ax2EJ`P9P@VAhbYkYrHxGAbdI`|bXMMr%EzdoBpb2&a#=qWILv194QN%a_7XPQ6;NUw697$+D0fW#h@Mr$?+J=mwld@6a*<Lt-C#>Pa7qs!!i@Nf3i6ow6u~!-y&Z1APOZPOijxrfT(XKO;4G+EAXagd>6?eJ|3zz=BBhRp<zHk8A}$>!J`m(dNOO-&JjS4xan!Hh+QrWvOlHZ@1-c?=0$>Xhno#54tW0DZcS}q^O0gocTb&6)^oJ8pW3<HGNjcsi3;&mK#kd3CryxH0Xju`(8vv0%XWDAgl|NNC40vl4vNr&l@qBL8ABY;sWSkJ6h%X(|evaEslm|{QqK?R3R;B>o%f453`PnMu|mU7?M|1rmB#eF-V)aHKjqF+#0L21aE}%6ePB)075yhZ`%*%rm)o5IzW=4fAcDi(cUo%5tdoi(ZTb#>HgU6)4zT<xX9mk)i#X~A{A20S8))Hez<H~8z8s*MCQAyVV$vLXiACP+9hX(eMcH<>!Q*&La0Ph<%PV4(uDgFmO7#94;C8=)?(^Zpz(3pg$vsVmZD2A&FXN=+{T#@CdVY=iC+SNQ?@*zxfY1pH(Vu;f&$l%HozYtXmGTm35iiwF}p~%6x2LE$c|TT0Y5>do&{C&R`y2b9-V}H2|qLUREu=xp7;$>Dn*-n?uI*{!PFFW$%m&|9i{ylo>4ghj(XPK2H!k*e9lyTnEI$iC}fQc$U(i3&8s$0Ihdr_ge_+GT1SQn0l#EG09Z1p<ks1VC5HGwz!D%!2d+<+0XsT_@3Q_TK9jjfepFX3U+l}CO6LhJJiLtl)^vvp#8bc%2=2k>7ZwW<#H#yg^Tns+_`tA1-8U3;^$J{mt_>^gZEOLn{rT;00Y*bwoDa(UsT_9F$vG~t=0FWRM`t;uK(VL@_4ayC?az7MKKx33y?ZAK>%C4%UzCqRBdq7G(&$XXf!s6YR){DVh*-$3!+1GBP3lxu(2c;xaOA(bd%^Rb3eN{{3j>kPY@Oqe0}{QTwHRONvXOi}uUJ(*m>db{L!r$-nLEK4l!r%wEjia6%JIhPq0v6~ksh7%!9p^E41Vem;k8S%QJ1)9U>Zp7O>LdvnSO~KlynOw&zXI&1ylFu5~?XSUcNx9C3o83x}pBT8-n`Sd0o)&#%0=PniO<O2w$Y$FdP&s+KcAG$*g${hMy95Qak6ADb8SM6Pg7!qGRa}!K;2IAygR`sVBKimFw0yx<26eK6fr(L=_v#MKWTqJ;r=g)l)8x#tD!+hA9=#5)b^n<A%6kR8>P~l@0g!(5azbxwq~gMry`-dM#N^gWmw1sVPuOH8mql7-ev_#U<T`tT=DtM^XAXQsu)g7E8nzVW8t3HnquSI0b#J|F`%UDy0M~)Y%T%{u47d%YJ&10^1%!#G6lO<cEbT?Dx+ojk658uErF@2?pP2vh1ND(he@9eo_UR{J07~4-l)pj}BC}0LCmLRo#m(>tD)X3QM(57BHuqzyGj9)|-|E?EU(fvJ7}WX$WvJ`rBhTSf3m=IRkdkn7Ix5x)dMGca7#k0<;PpN3C2y>mJYGCjTTDm*1SGb`s~wuk`x;oN#Rn0!&uTId~d=zpK=|%mjVmqVHdi!O0XZ`;bqJ5dTpFChy7QzdYl=?tr|`XVVmr0#*u(+{5?TTM$_Ipyteng$P17dD_C_U~~@N#4JbbtXu;+AFhv&`Rqf<`=dg)|5q1-EE<Ba*Ks#Lbu<)as68~#v=^Nlsf~EG=E9G@T~VeN;*jJ-L_<ykDkwzvJ#?r^#CKHpcC6(q7GR2VE=l2bLIM`cExw8=ka}&f1C*k%%;i9}ONxQip?t}fWkK?J{5c4WtLAxleS?x=ZO?ENJQ?DX#I4bhv*y7;p6?5N@}x5WFEveSl-7pcbWY+|gJWAZM!rVar{?3%kd1KgWb;vuZ#_F#dGrNeheD3^`+`>uDct`<d>XZ%O~qjWy^#P&b~C`9HbR~xY@WwYUV0sJ?NG%y5`ZVKl>-&)6HvO_#~rbe@#W!VuU>)tS*~Z;^uG^ED}MfsD8<%^so!orx5;)_C>Wb$QcY263<>#06@!|G687i&k$&8{a5@<bA(~TgbC1FLcS}H|!z8gNyO<qd?En1M??0ofnGc>LOJfX`lZubtBV^34e@NzHBvMmnYAHH6i(|>}@{C#^Gi(79=TVsZGy{R4uW(OPb~JxhF^0H1;f=DlPeF1_*MZ7!36^plSf1VrrBTD%rL~I)&alLl_|Xq0vnwFE19*c=+iaSsKyqbz;O5~Z0{qLuWKG2j82G$*1dErHr*-)J3&DMHq`P@u4sG~VHjIzHTZdok5bsr6eko*0OM9~KF+tzML)cX<b1nK7+|*<R8$@q>z;Fa>#C6Sj7a%mg>)&uwm<kM&v9AAJ>HPH*#5LJ(ee_JEcM|35n;q2v1wLQ^XA-#UZh$}&>>)mm_t17UA?9^)(1B7Vt$%fL1(LGIQnj^7(8atNovGD?$D8H7?RL-#4IRce?T;MeJ%hnKm-VCV<tL1gPZlLECd!<`_-#XdRLA=OKBP6zPCwKxw|2LF(!;gTomSjlU~nWtNQCX(r)3ZkMt0-{0}hg%0mddQ7?1FH0_(!PK6f!QpYNz=0^G5f0Ro{Q@vA0Xloc)_%LF-r|922-te$pNpkfT42F^T>3v`eyda2O2m_87dz5xj<Ty{7X78!O%$imx*;H97e!3b^in(iEl2Iu7<3hs=3fv0Bo_yB15&p8=I?D$qoxlK>%?n564I%AU?w4GoDEG=9$UqUE}-X<VbI2p^R_9uuR<vH8ljs^gR`3Yyb6x}yeAqbkgxuJvoRo3mNkP_;R0B9y2Tdol@KU@T`#}N*mYJi3@lw2~Y0i%g>xpfx0KsuGurd0>l8%yVa{JD<*qqcFj6?9I*n2>b@1IA&i3_`zx*lW=lO5hjl-g|YNOXmnMA<Q&uxVYmr01`uv8R04fp6L_i8V9!T(o$CTFEhqrrVHMm`DXs!6Q^_JP}%ZGTHJ1oSv6G(tl_yhP+&B~_ta@%{?tFZ_5RzvYU&)rAAy|?lwPM<seVVHc4o;et{3seu`RjVD&k<hPgqd|v;n~X2jS_~i5E^|pd<27#Kqn~qKMDgAbJoIaYd$n6TeHhTaA#n$WSvh`lhvv2voAEzNXX|?&nGisyuHt?+D-uX8YYYFjgVjzkms$D`q|qC8=Q>Ld!D}I;9Ypiz2NaTCJz9aYRm}osj#^c)`ViHBPaM>qztnfEC*`-jri8QNo9{ip)%WyjNLz9`~l}a0e{`ukn~5Qk=h<(lp_q^U@_9Qx8^9@fT(@>xz(;X=KId^E?!JE;Z<;^mE)S%-AZ9FA$eM3>diD>~TBCnnfh1;;=dq1%TcFJkV`$^yJq}G#@1Pqw`n~b9r9nuw})+^6wYV!4CeITv_M^5A4D|^(@?_C3>_;>6AL7zg~Ul43hYW=`D$&wH_OnO8HSe1vOA6OkJ{gKWgB#ubOAPx(dMGliKJ}e_W{(mbHXe{U9`cIqKX3goIF&$!_1QjKLM1DMSy7)p~?+s#Yf_PXv=&lJ)sI{d0;vZn~8|ojY)@G`xgP8!i4H$&PhmH@=jF&Zy{kC|kq90_|)lquf`RNbgdKC!o7lDI<SP0E^3%P>I;O<S3tB`9l+#v!9X#2M#60f3|eM%u()hUoG_Rd;ZwdJ<aSh^h!td1jVpD!{80U0@#wES@<o`uQGVp)@0nnHsNucZDZvL$7>JC1X_x~m#B93O8m6Gd57W>nN4otdJ_3$PyFwSiX(PfN&VB#AZBtN8z_rCn;O~kkxex@FFyh?h3c=z1g<Yv9S|XYbAQdCCcO|1BIJ%$<X#U1O5vh;Fr?+hl?*3yoGCgT$|+tnCDF9kM*Aum$Hx}<wc2)p<0As|I3l&wTrevUWO;T$XNSY!x3jw!@I3|WKb1}sD^ZrNqg#o9RNq`M0p_y<=syo*RjpQyZfurIjOH#@RVSy&!tV?z!V^O@Jo(-PABbhcAp^!c><?>t2tUR7?z?C(%;rVofka~K8M=b*#CAXm8)&EkGyveAEUKvvaxc&A%t}DUifWNr3o_pTfwf2RFcL3ycI5TT4y><-ZFmJCapw-@eVF)GgP@1rREZjp>BGU0OzncWrb;LzgE99sRIe}5YFAoKyUPE#JeZy~r-Hkhl7UiQ(G^)(bgg?X6{Vi=fM9K`FF1I@0k9`xG#PA^qHUDBBP6F|VE^+$TvL^nuE77bLUIP%2R4yruo+{&bJz*+W7I9ApM)kBw9lEa+yttd^%!L=)HqkRD0t)Ns_Fc}Fr`#8h`h$Tqpdz$cDM01;nd<j;XrOmaa^qIF-fU3*dviQd|``j5>ZqyTEQ}X0RzNIMs~9_k4g|+94i%PKsF#Bk)qG9%u__p#%wkM1Mkv&e84a|Je#pqVMGu+K@C;C8_s>rO-GlL1|S7?1SM1LKGtlFP|stGRtV_44if<2yF+z-w!kzBjU%l`q6Q}uk3iMU%KsKa2S&uRgdVb~T^42La!I9s{NK=l7l5*0M_W@a#!v0SC5&CGba@j&fTjMoa<cBbZ%N3_;Y>!TF+?;v)X+|2X7;d!G1|)|A{Rrz47>?UM6UKFB5Rzai-@mZgt>G_N@z|yr70v&?2-60BkOOjOhl+nbvPw)NAveNg`bq_Z>rc65pl!y%HHoZg6Y!o{c^!c7y?P;5=_2sN=W%z9c7cppFI)gX^M6w#$vUHcBHH0<Ip{i;?7aM6DiSQRJx2Uk8H9cqvYg~Hfj~5JQzY89iXsR!AeaWOd|}*6<cCK1Yp<*ds{Oop-B6rR@L*hE0qtFIl{FA!9+}Q&5<z2iAV6y)#nc<BbD^bE}fW0v2V?Qx8Bk$EQ_f<N~(wpqVSNug3*@Xo=fuzzu6WMUbf%Bvc;ORDEpyk2MUz0mZQm9vA?XGR&eIeZ(L?&qG}+8myrWPVwMw3fdfThv}~mgY2V_Y6<ob9d^err6_2R&yBp<4GG#)rgd<rQ$na=RxUuljoX>x80Vb8rC2EAQZWA{4Y%Y{2A^4-=kh51}CC_Auu<K=bsGh1X;rBg+_lMv<RGgv`kCC+<?O}9=Mp-p9BHy#6(H;f)VuZY?SEri8C(P`Q*g1m2@RlBX7@s#rRxY+1v|t`<3+fu93bbgsX9j&{sYvi2_)O&_w@=7~m%v2c+yhANeb|s)th5fo0lTc$+M1^YCu!U*V-QG;uaY>yU+wTz#f!nf1ixLy=6btU;>zG8J2b4EF<4L<oU4WAh^@>mT>7k^)26~t=8x%6ii@wI;q;2}#?;u*G{j>9@ntjU23{22cl`YlpLq*y9_V?7hQ0|lcNDNYUJXvN2W0U~evNnK21I=+ve!>oo+c|j_anezujPafMS{%_r$tXvR^6&i_ltRJtwS$FOG`9v4)ZiZ`q(Qt@_%~BapS(Flu11dAMk-w3rF%#nK$-B#>J34u-6fxWxEa-<ZoeY?q}^d2Xsc-|HZVYYov_~CQ!4i4P<HAZ?3pzwsG7+2Q}z9_(6@c^gwT(Np5?EwoyGs?|<(j3Ph~bVk5f#r(%0vP3v<EGbk4~;9&2Y-Adw5fg_WyNYTzh9HQxh6fO;=XYua#03!cKzj0Sl@2C*Esz?F{E-@9nF56to)_vY=cc|3$TiA8a3kZ664wwOOIkBe7NwnpN|I{m&_n-ZAHeW7Tr}q|EJIq_)62^!L#glEJf&nDw#59LR`cGG#s*#aBJUAZtKSK_U^cZdM%LU|QnI0eEznz-bXHFV56sqlNHhVyNJ_~dtuno-JbBFUKHYiX-X`q@Z>6HM<^plc}VjFnwRV7qzpa(>+^c04p5gtOgp<hO#>tY#ER>Uqole&W&dIt}2xb9e!sOhsmMljc40b;&{DVbciHd@nO14LBqDz)K)N?kTY7l|vexVLJlX-?2ffk2T|1z!7;%`PmSKgDThl$cWj!(@{2!ff=3LIl{4m%2W&G6vcF{xzr0z}3zuhc9TH5TzR;(zi1{7IgL95geB~(?xXFia|*WM|sdpBw=aeL!6Vj@+1}3BD~fiac00?V-DgGI<pJp&S3KU0sk!fY|0RuDeM;zZK<gmn=4gf)iS9RL&=qRE<2IIS*~f$c=601K2j`oYzsX`T{?vW!T2AexvzlPMhk;PDYZ~&0pQ27|AAlbV{4Oj9DYrXL=U2mF#%#u-}ZD&6Ny5Ci!h>^_}S+-7aVMO+4Fu3>23+dCP}`G)hB!HPDpSyc{k9fKp_KiVTQcugHu&}j)+%E6brLOZ$hB!V2s*;aSl$_6p=&-E@we!I`OpV0GuXhDQeCyN<T5z7Rs4(CL0}1StAIRI75m@0c)=AEdwupHeHLB?zUz6wcDoC)eCSC<6j|-^~}*q8YbB*J_QF(0t=?xsS5<O#+F#Sn#+O}3RprjlHaHQru&#Vw{v3C1{KJfqO3@svzsO>ig;={SX48|!8Y_k&CL8o-eUPKxCar3nnOMQ_=B7WDWN~f#&hVUQ&YknmQYhfJkgu;YJe}KthQ@q!ZGa?F=?)b=^Nkn+OXz^;B}9KTk;)^h_N+_6Wtmlxa7nT3j-9zV$1#a0sumSBYL6FP$t+iQr51Khw`)_3?1B86z4GfkBo&YrB+6)^jnC>PmxNWMM@8uIyFp-TK~YA>PuNQJlR$+wCMT#i3qyodUYF)nDj@L0axT98BY-ooRZ-FcLjdIi4c0tVa2xAdl1TbJvjYasa*|}vHg+;vGCAlUL6-&;ax&P=)<4MYZy&Y))Wh1Q`#>?OT#^aBe*+oKms{R4ZdZiAgdBgpd3U__`Xz_*oV_)Y2%aTXbhVnmQ;7?tvapNq_28>wb;A<G_7LGRWeo`hJ!Sx>*Uu$juoD8pKKwk`m7C2xAaR5oyYoRe(`!S-2WF8eynWnAU$&~-vZMqlS1d|$4wi_0zuF#Em;Kjm(&p@GTrb4gJ)$j7*Uy>{RGmp4~jp7J#+<hGyqP);>H@f_1}xM<J`Z8J9U|oS-+r6yQwmaOo`q##m(p+i7P~kZW$*DHNcG|4D}eiwFo0HSzw=)Gl!aag0uhfMYzD~KreV;?~6?B$zyWMS5sz%v#6o6`WbA7S3Hirp_R*qVyEv+D%2W)s_l4a+F_0iN_Q+o$0r6<DVg#AS1J8-TmZHpgZ7&u`M{|QP!E0bmjW~79FzWqQN;j@kOkC245eH~U)U8x50i$!m{S!Xy`-Bn;FvQ4-c3pgwc8qoC`*?ffnZE0B86{V{DV!Dh(_~BX&X;*2Yb9R+~UNh%2V;U$eViXw3pvuLXIdVXmfpFP*DvdRI;n|L5k5gZZ9SFzY2tf`RCaj>A?ZnoQeWU2J=)t6HOi6KU4Jsf-zwg1)LZs?iBIngp4l=pGS+Y3NeYrKLjaa&|3QYfeE*jKm6A|%gaKGv!gJPNDoH<-usAi&MgSK48lI0!F8>e)V2!EBGkX<91j9)wKvCs_&Tq6o(6Sb*O30|K`i<hMzB;vpN$xFQlIU%`R9#fWlJ{eRk%$mNT)bWy$L|=6`gkn<k_7`Kg(SsHjz{Q%Qd`fW>=X3c$uTgGbOI7Gd%_6t8p!p1tD#8H%3#UWUVpD;q#<BTl4uh?K%+`Z)}R{Lj*_E*d!bQ{z`^v_j|ca`B2Zu&tO01?F#xMO=J4-jj`<=ywx7UvVVs-D=Xow1F_iF*hN-ov#<e8O9r1h$5;`wej1QjVbTArLcYr7_}t=$j(~pdoQ6yh4DY8l7l71rZ<7UQ_(KZ;RICsN6lZRcK(Rkx6)5%<5$}5g54H|%ov$_irmW0!wC=Fj(6=9y%~GQ<%^_2sgi!RDl;-U2Z5NT#8Z!WfjrEb!WW$C$JD?s*T8~_~sk=6S?=;NwD$u?7gMNJTJBE-P(K>%{UNd`k3I(I@1A_z~XX-#c<ZPG%QZJv**LygM>3(iax2`dyD9nTQMB01DRI46JMt|YRS!KJUt0&e3ARXnS9Y7P`GPMbKwo{gqVcIIEM|myov%!EfpeC8#-2C>EU8an~v9=TS;3~DqQ)YtgAwv&p(J8z&*gBV{_3|L3&YBQ%AQE!L>#SzKiFVB9`?1}3*}3$Zn7In=ZGekM%YBoahqFf2=}wqFGMK9C%@<U7JC8zAGniuTDxiEB$p0R}V8J^p=pomz`rIh(EofW-)`w4N)ejlLapEkZI?Px|tdN^Jp|E}4L<Jz8D4G}8w~!Ki_G=Rd(PaR#?AH^{EZZO_1Jg1$iwkiA@l?IX-GzqQBxZq3@KnMu97IT8#@7ISg*6!E=+bWl5xBuhP*DpN@^Xu4dpdDDq0J%5sYfrtJ+89CxFEoLu;g?7F=+C7g-=iuf<%&zeroUqM~kz@_5r9-uS}DTuwbumH-qdVlwGQ2$#Horwap4>M?owZ|0l)*RSm+)RjqZ$*Kja=C?B}>&=kTWaq=gblv>N<h7T1fwNUTVpW8aOVd|oGiTSuSPf7q&?u60#0t}aFd6wP;r$uY=MhnF)0PX=!SsoE&r40D)DQivi3l9kpLFmBfFoA5WWR96^tuwXEESV=X#?C!^ac<{%d58A3kw5U~Yku<!f2oB}YP(V`BJovqXSn)fdJkvu_j&{Dh>MV*Pyp)YuM7#6)-?ZH&t6DU2>bk~bzM((d&6O(5j{o|85@{*+xp--$OiV6M&1oRVNxSDP%x73EFf<l=QOP6(vAV5?5i$}Tn|7B!YJk&cy-ut!&o`O@z*K3{2dvaKpewL6TDUFh?z7W<sn3?B7j6OOmby7Bl`1@$4g0?5}AW5srg6nevw1hBY@#fjv~6!4$a?LNLUh#+#m<72+JX>H3uXu2w#kD@_|cqco}CHXT1wL!0s<LwCO0f)~6w>B5^q)AAf*3LtOOzVNP(cai8PCD5*K3^vRcD$Wm!1@y2Ed0n7yP6ACMgfC^aocoSp!c{9OTqmJe^cx`{A0L6Q6>xCZ-Ugd;Xlyg7~0AFvyMmS;iMyX!TI|iWIE8V<Zd}^J^LbfJN78Z(ByfW!k=0Pk9Sc)e&+1(eJysU<QXoFHG8}@o|n}hG%<q<1#dC^H=OJ;oR8lu(-JNK{#O}NXqsv#|+7dhyP(cxxBIG82_#|e9QqgZi0Sk(0op1N3w|Ghpp+^vkm(4bSsc-;J9feEFR_!jXh!-!Z2<_#L|c?7RwXZ%w;h9x-Sn3|7&V+PbxX=-%;Gk;~VhSj{P6W=xY+@RFz)l|M^1B%~J17IO!N!A&hzp52~>lCo`5lELnA4!ab+jOyV>)mZCq*E{i2eeZu+&$XkdDf-gBM;~Xqt(@1M_nAxXxv{lWrL9-l1?_J^t0x)jW}3iAAj%#kzp%%CjdoN%pyfoO==UBWjq&La5wAno*d!~h^yUL#kBpU=eWLly??SG2m*x!xA%@}LPn%i2H~yhM;enkyrFRZ3s||S$z9uH?w}Rx_Lx=F$U7yIIiQf}gZKL?%o-dOt{kioRxB$Z$Es+tAKV@&ws870KJUJM6cf10Ssx22dqo4qcm5;uegQotk~IHVsVn;oC?4$%tHn+^)!xMK(lQrQL;%(AT|ZT@r>cp?H}d2H)wWy8Y|i<b2~tNfn*NZ5a?6Nj-J-olU3}6dt2*30dVOZ1AP)1_k#qaGUF8fLLy{x2h4IXS55VrgQPEfC0UxGyj@E#hSUPN;5rIB&kNa(?t9b)F700i=U~z2awb*AV&QyA9z7RfpdlW4RVG}(w`PrkMwVkiK8mV2uQV2~=&U%l~E*k?;;&$ZZ7;S{QKX7v^k^(G%D=7sy6a!IOsJcX-&&<VwM6mk-%&*x#6m&<y+dJqlG-#>xOGro(+PuYrqNIc?90!{I%t7>pya{XkD*X7+-(z477Zr0h`u;P1%&9I}vEER3x6br6zJ?qN2KQvrJ~aEAVI-Qa+n(H%VZH!&TNRyoElNU(zvK3VyASyzKydr7gL~s4)ahbJ@$elDC=Pmbn>$Rh4|hZSh+E7LA)CprRR<r~CriJIpoOlK6QmV<{7I7%Z85I5gZX<+9kx^@S3fDFIjczhMYaL2jjfk4g!kOARi%LiEC8ngz;q|g4`e_dO%;f)+z^`ozKK>)W`;*Ug%w5qyUDHIA$r<bp^Bw|!Hednk%Im=7;~s%DeCsU7H0&D1S7z!I+S>Ub|b1N)h$dU^Ui&PoY%K#@^^iMQnQ5QUV1mCf&kLsjWz;=lJV(k(F5`;+ruax$N6~5`TQj7x`w9AM2n6(4&edfh}_|<>6lo4jH6*{RSK%cQN4|3IR-Do=2Bw^OlYHSE%NvTo&$|6uM6n5x+sLRDaa*;B*v2{=-9MZLOP~mh04wWNh?Vyfz)s)G5nW1d&fbC4l&^j5#}siD7jEt`&+U;JB=?WS%&|l+OZ2pQ>%N{LTp*?o2mDe$jqRbkWZOZNb`5xi5vY^6$_e@JxzBsryt9#S~_I$JvQW{i`0s`6p(aX$U&^)m0G!{&~mc_lDX7SIE5|-^gpx7TQO;VLPjlZaIX)`5#xt}OO_B8M4SfPG(3rdMiCy`<cx>EA-CxV85e`pN@RP)8>V=~>FekMpb;$(Erk}5pN%lXRpzA*2BWO&6#2B4rO|OfwPD<wd#*3@-hXWkIyv9w8ZgG}QNzzuw~F{N#b%0pFTB;3`6HT*p8nYSxu-&c=!Z6Fcr^1-`I$!`d3D*m!WwiY)zxhg9xJm7fqisrFU~jrFXBKN4F7IoN1X4ThQ}eqZ`)FiriyS@s0y59d)e_rwo4~7((G-CfdCu}+@$2H9!&?6zh>Ymhq4KHiMrinX=4OZdIKp6wF723R+@$_hp$iIuj&B<Gx*A2YIfQnZ&O0S`90A@oCb6}4dtcZ1ZI}YNxy*~sOs_e=+3EB30sXrcq!mP8Szx=Q0SO#&SxMhI><>XLVW=QW}8U=4V|beUi59M%;iq>K(%cF1DdW&=swWc=m?$0QkYGJ2gVEGP8Az&*RTzkZd5(e4riGnN!w)AJ9MnPC!%`1%_CI|Xd2>>Z3QjcweiO2f>AS0(KOFR0fsMxi*CwbZJIM<u^+{c6ksq9?rtCUAI2YqYyvbLI2X}Kkdi0MoU&PfZwJ6fv``HZbZ!}jhtU1IkS%ZJ7$CcopG}WltqPaB670slWww;dEHeA19f4ITedH2SWmP|atF%rPIiv-;2_#=Wm9t@}>v|FR#e?S$wqxdUK{JcN7w)P&L!|?t@l1Z5gM=!Uf-Lbo#w3uKg)m%Rd`m;oCIH<X6%c0aSTp9_l#jaGfx$d`p3r9y1A7?doPm*S+|&1Q5i{z$$8E>ftGv?h*GcY2-hCkfRAyd9WK39KKaZOPQT!Vs5J@-VIe;1Cvha}xq0h{1m<WBi!+S3-1!7_LAXR*ER^@*)531K&LZxsUd8ib!kv~*ChdP*ycYt!=8AkF3H8Rd`TPJx$;s$e!Ef7*n7>@{ava+3@V0HYa(ir%as4ggdG@Mh+fMatAw!9LdFDqE>4fB=xN?J}$s`D+57jo=hAkYwO;}-f4^nRn5gFr!aYm=;p{goP_g~O|f(WY+G&6MJ@keu;EyQJ&tsqDmNRu&ub91S*bx*ctL7uE$GSsI#z_<K8SY?PeThJ*7=JR05#LAVR>y>-_$kXbv7=C(gI)2wK6imk3TWv6CBCAOf`gJg*rGw~P6v<aCZ*_vn95kB6XGniKVkV6IjI_2E$d*pGi@%s;(Taq3-B<JgK&%&rTHgsF*F`-Ma!2aF+F3vx}=?kEst{>{C=$p?MH2g$c_}=ynLiYxVMIndvUKNI^F0+5Zt&GU-x<(KRfER%a07CjbU9Q(1q)qn*CP9~x;ho+iXFy$XD9KZXLJ~?HPI*p9BTY%5807qV6Hti^1}UC~M!M7<M$TE$KFXsj4~AauWoi1W$v3KG#@xMo|4j+0TR&YxtZXQV&Iimn^qo#w0gy1~nV!~2ByLdkJ<X6@+Zc^RN`>;5moky%tb#wnS+^9_z~5TDy?~K4Kej?UaRnivj6k(ceys)}G3piYCq1)(8VX-kVw$gSq7{aQZmH`@-Ef~oVtgHp7;wvx2H!CJDS6kzVB~6Q^kbXdWPgnckvO(KFbcjHAuLF+jZCn=>a-Ov*0qbl5P<|pE`XBoJEhVAUUC)AaD^TeBqMXH7Si`n1h)XRL@FV6v%A3p`NCdvcvmYJ+SS^^;Q%h6OyI6KLMEW;v84YPK?)qFLtITZ3M3PaPY!Aee$EJ)F}KQ2%lr{kQQ_Fk;wOxS(W8&$*|)A`i!3yESEbIGlGxY4_Gq-76&c(+eqJxfiEPxhhoogHg0LW2GC!_`46zE49Qe~cnZdGuile##&9w-6fa)ZODNWMRvu+>{56wO_QK}ES&E;7pByTO{V^SJM{yDEcibvhkIAjOqX0h0wxt1o-L}OrE2E$GDjYI-r5q^OIzeke2$43b9Z4Gvp52K{CzWYm*iDojhAGYu@FS_<4e<y)rPuoS=7&^#xq3?i*NONmsV!Km)FKSK_j%xtH3p~tV^D^YIpK2x?Ao%Wc>u9njrc5IGlUs^0GAIt>d6Z7|44-4|pn4X+3w|Rah*ZAI+p>R60#&>xU_dSs+iACGmyhc3#iC3Wr9hQFLzV-j1)69LJsScGF5^|J8qfHnod^#eTICzHb6Eg_{?V!z=DsCzH9lllOBl=1+mh0j6%hY4rsB5|u~(F2VmDU-q<4M>tD!j-IcK4ma52uQ40bFRvD?JexP4_X(1%DYGK<_c0JIol(-&yr&luw$XBsk1I8gCDMTmg!4I9MVoCKcFU@2-#jgpKjSj4~op~AFtNMtZfpX3iYt+4|4q%#yWp!O>5{2;SI+2m)V-u;jg%}gXbXDA!zEYQ);(@F}Q`*|6LYpyyWt(W2v#{oyjgzBC|-FQlguwB8CQyESqI}xbSY^RE0b+x%AJ-Vi}u9_%VJhlt%5>UV}ACM`sK$`2iih-{%9?3z5oj<TRCv=rHl9^;V`|)-Gjd}guML{J58A~B+@^3#eE-&0%?VtcaYL1SuKvIi(DcxvCdl5EV-U<!6FQwe(m|#JCE6}ISBzTs;g{jh+43x<gU}%Ut%CrzVYrhMX4K@4{)v~`MTshff5q=jblqfkO#l2z0Kj}!7H8AlzNfg3}+t|SY{vL@Y_7hQmlD7u^g#+T7K`19W0ucPHo_203Pmk2vs!JbfEC2`LW^J;xrXmE}3M|v@#wg-In3#+5BoBqpf@#WoZ>iKhl*!!m>njW-t?klmtk(Z}8E;Q<0ujK?#UO4z+()?em=fMoP;NbePkENvgGpAIt9wG+_3tjdS2j=ylM5$^hJsL=ce|N{Y64bm5G*u<YZ2x^9f|z-^#l}-^C`d8pEIf`+lEWgt71(4wL_UDg${RpaBbMiXDB37n6rcPVfWmFa7hPl<p~xsv}eqkwXunq?)**>gbl#`LeudTdxsto&-Np6^M2KdM{`8^MwePkInZjB)?v}s1WRu`$3Z+g0s0k&)^yl)K7N2QX6}ID#o6JpS+Vfm+l>G_Nx-E6m!Ie^##Z*KNDaqxk9f~c%L<Q~=^}8rgiJ!lAJp5{<FKIO5(;f_s(3@2eVTxkztXF3Icmp?+qq|r64cnImC8lE$jh%$@p0R@hVD<f|ABNdZ5g7D%(+SZl$}BS{xiu9A8goY+CgwK)~ZR5+Gqz%)5_j=+<P^Y`MR+Kjf>47-<V!*U~`xN{6I{z(KQYo(q%A2BbV(?9K3V!-{Ys<F1cjwNagtyU7F8@6E8VQeSa~zA;e+xf%@fRQw)-RhN#j!-)p&Kk5T@YRjDhcxa;7rQJyyq!O$N=J!Mjo6(D;I<iqKlf;&I5NhZ%-|JwCY>=OvEB4k*Da>fAG;YCMGSJJ!>R~ck5G8UO^jT1?yP{^w&UbLQQw~nqbo77_Rc=`p919V=!vHt;|+iO(`=2R*4;pfUKXlVfNEfP@?OnZ*YyuP{U22N(dqrD*6lm5Gh&Nn_ptRvs7Zb93g4RDYNc8RV+)e&80J5`*zhuQ8G2?1Z)186d&))ys)hSq&t-rJ~y^2L8KTFMnm5E|eD2C@!R792~cJoAP%W1xE(-uKmL85^Tb#gq0N=Nk^sWdXu&fU79aj6;AYi4O_06j-9DGe-v4qcY!L^2oN1pJ=RVAc_rw7A9=}kg*jGiaSx5*34-Sk$>-+8#6}HGH)tmr1D@{WI9o%(h`WDJywbvn7NtAy9?WJ0$a<q>xa20r8V$-`G-&w$=xby475WfR3R~yfrTadX*(K9Pxh2$iD}fL_?~}oBhvprDof0L@wzq*DOCb$c|Dl^H3>I;-dCawuyov2e8IB$b?ra?++rR4QXNK2?nkID2o3wThM!f|fNWKel4prf%z%o6f{<}1o>67ViI7cU1XcllzjaHWo@#BMivG>z_$7vkV=b9ZS!ugJE%X-gQ$>9V<FfHr)3ui2OfqT6R){-gfiB#=d`BvPQgUCS^&RnL4Ke^D)F?w{yrTx*1>;;cX+cw5Q+XgsF1@`~H=e~2ha3{zeFzoo3=i5ZXvbtuNDcmvFH>J&JxY3|ay(%ySosYt*(j$ko~+)$_6EXCZ~Zc7CD1>cYiW`M%*=u&9qNRGkhB(@%@p%<l=+q-Pb=T~;77QZ(^g#MK1JWP5YyfM6fXbw6t&^Rvp2~Kzti+Gl%~q=Qxs+<as$&e+DzC7X~UOCE7}Ht7D(_Ia-PufXwQ<#mL&|OYE?}iQC8l}|NZDd1(2-{?9ZYb5fK$)yrpjAVxoNSJRn}Y(b?<rQ-k#2q`8jNy$Bo*ke+ajH7t-N7dunz=7eU5<5MM|;TZw@9^HV+UkJDO-_0k}maFgk<0St>9At>s)8_{y(-;9=wJ8iD|CB$y-%x<#HN11YBrgRVIny&hMU=_|A%)a)VhG!ONl=E?yP8igVzDERGY-ig^5<`e<OXDUZH%e4Patw#_87$L+sc1-ey!y@eprp4n<T)d>)$)j-oVk46wval&3P1E4i2M-Qwax!TO*(^MoxWP)QoclLNZQl2l(iJa_dR*60*-4ftwE$PCs98Coz1P1p3VpM}YVKvJ`Uo=<b8UG)x8ENtJW>yA3soL;?lVgKUoc@bQjADfS`7#-l3`p2td#H%9ObN`EL1aB#s?S@Knr?WK0ZQd0!0K-pwI82ut1MS{J@nC~RMtHY22n*w@+7z*OAJhmI;6|4Qr5&{-o{!5)!{X8sZZ%A}-+m6vtOB}e9n(R!{)qg@e8OiRRW+~cWEDg$q=%;8#aXy@)LS}!@MaA@j)*q|Sx}y+?E@A3ukV`IrMgD@Afi$Y7neLlof6d>3Rp9+%OXx(2QxAzD$1MPc(p3<?jdD`Fbgr}N-W)djQ_98?272UN(ZLmCi>2H`Wo=Ke)DqPA|Kwkh!XmT;=w~E1(HNqSk=;JaiF$O5JjYr-a}6_p!VHxD2@#GQ{`Mp&Yf%iz?bUm?m#`B{>HwXOoGQXa?JP-m4$|2==0iCdV*&=9XhKX51=cM4GKg%Ml~HP%Sb&eb$#{L(xaCh2E>=4_d^gPZcCik13H$iJ{078IlS{-LV;jo3$&0C!$aSZ=$(~(rT`{P=k0JM|J#b7mP3?rmY+e{MmYDw|*%dj8JX>rfe#aE2;`KBSN>GQxFPYnkXM3B;ZS%c5RY(*(9Tgji=TTxRxB!CZ2O$QVmt*$rC7C-oP+z?SlGd3x#EUFXtR0hp*(=?Fn}-?#5_xYglK?TfY!nCd;jdDPb$&rBKaX_IH<!3&Gj*0|y9Y1FLCkc1X8ikK0$!IAAoQeYoYzo!Mu)RfCLS_P#i_H$Vz_0OWK}V3B)Y8jt$lCe{NtE#noCf0Fa5*II*G!P+}LO7N(3?C$ps`1h|ptMfELZh@YJ=-Aur1z`bj|&Zm#5lh^iw5u|;k(S^c>ivP+y@Lu=O3Jz0+ABva?SP*-ofyy>bg_g02hP>q*2+Fa-`;;F_C#KH7PDXuBg4krX|Tw2#9R~f+*ls>3C8;GEMN2f`scg*=&I6Q8wb&O20?b~RxFLKV!Cc}i3^e4U9b2%Q2t)!XE?Ae^6#^n0GQUQQHB2@!LGDse`%C$A}Y?)T*Bj`c&+j0b18Nbn<0hO<o*`Y-3(Qb8)Nb|7$qyF!PKsLaezr@pENJwKSFIV}z0}TPP4S^bVbMt(RIwg9+{<OyUG(X9gLMOAIipy(P0UTEiHm@gl3c1<0ya;C@2`Pc0KRQTC2`**`P7$`{089j4s;4e17!JAt<_&E8h0K&~+6@WBS&BK+>HRA}Xv*(!5Di9OGThfOhuv2e)Y8O&B>M`z3mxM8b*1)0r|AOgt{!5GkoE9%^ueL&)fn_qU(uvU5k7`r7hodmtf(=Pbe$-ZGWaB6umvBW{2iYy*1;@@N8dzO`}MCP(^=2`dimm&B=I^Q6O#v=;#IqZ*cSf7d~(84P2F##S6{{{zQ+<&6FrLUy`Z|F2s{T}f!dKy_<EO@4M~WGytM!NrmZ{_NCE6fC~rzyA-NF9ZoZBbU@B^A=e4zV#m<Zh_)QLSRu=&BCgCh7ejg<QRTSFTDIZ(`=r1q!e{|_Hyx1eb6DLA%MT^}k(stEpot8-tl2oQ8`CWq*w?b4uXsb^t4m5A?@G8K9W~O{02+MedgjU;hPVo&1DJh%vtg~XE%pj4&1@*5;wGvctAAzHWYz#;id?66qST@qdeajH$i;n55`-GV>Y72xA1WNDhD@4#vhB^l@u?6us>S34&3yEa}!7%W9{R*w=_Basz9^bGijDst!k1?s`r(EB048y^aQpzM{iu9(C?(NH8JitF5#vri*!~&H9?;pHC&zAug0RkexfbZ5Ir7$4p0xIwa)ce=~c7O)jUj-j{0VLp~p}cnm8TbwW0gNFi35buNW&$!mRZMXZD3{QU%cLHdfWw6H2;g(Ymk5;lCyH1S2kpQEDh|29WDbD<C<+p)16);8Rhi+%+wiI%G5{zpbg)BgNTEpL<Ri#Pgb~VQQilnrg9s8WU*g~(fs-fEK9ZhBDLa)FA}%7e4(K1DoRPYR&b8A_`gdgz@c{IYdVEKF_UAQp5_U)D-g{3%3rGWlN%9}1(lz`0>GRv&1xCiC(w~d()Tzc`@(#xT=-m;%o-Rfw>zfUsgpXFA@~69xRW^n6p_?vF8sF>s(qTgvY0nB_d=EZ3yPuSfy4TaGdl%=sYfD=m{f6x^KK1GPMQ=DAx@^}lI_Kg`3hqBA{pT&Goc}mZI^#!oa!NNj7Wx)BIi~EE&guVrKPi0L4(C()&fQN6<8)0aSC$t$&M2oQqVZxNUZy$#h5{VejD?0P@Sk3#Md}>09y5EC!9~WX*FJ3FVoPGryq2=eMD0FJM)bOWQ51y7<5|n93{y5?u7RT5#o1}`rb3;VA-H1sLZQO6!Lbop7mJGp!K5m!I;VHU&W)_W3!?`>V_`4`VC3Pbp7nT03%O=4pz4qYtTG1TBH?|FjmqPpNOVMLY|T6rt1%x&d8%sS1{R#5wr#7N$=J^XNMBpFZJTxRZp|c$Q%4hwFAF(GvaU?#qNV`OQArK$HmJc686D74(13Yb4hwTOU|h^(9M(k!^Y0gG<8s-+#v8`HhSJ2@C@v4FPQ!-Pt)nqv!o&nsYe<7bRs_mtv$jlf>Ea@Fx0AtJ!%}R}w+y0MY}>YNq{{VNy&5P_#XQ(j&OohoEhq!2piW~t72c6lC9DeR1phq7wOsQkT%%!<eC^Wxe9Hb}JB9Dv%>1$J__7hjy8dIyYo%qq{R*+RJ}O58!^~3x!9bIEzzryf;0YeI2(fak{0u9Ho&UKrcrc2PK!U_oRaIP#YBsrqA@Cz{tPSS6HMAC<QtjT9sNEPrMFwiAnn;xERGBZfIeM0@1=5zQ%D!JUGl3I+gX_K|2M0UXK1D2ao)0^rKPLI<FjU`Kl4%oyz)xrYcE+dc4?c*_TCgclRnRHMdu0}t(NDR%S~vHP4!eC@eXtp_R_r+Y<q~xBYe%8B2s0mEA}Vx=LUJP#EmxR76zd+L?Vd}3C#^O*gzVMwEfF7-up}g?c%oti3ltVgaBqd-JS;3Mri}#&*(auB9QdA_?nwwc=l+pxg<;;R0)YZFiJwsVB2Sq-jZbQnh-Bg%Ce$bX9&CqDMxrJij6lu%(RNp%F#2sSF1$#TJZ(a?r@ZGUiS29g#zmsqhiHO3KoFj=jdjRc5)XBmtJS(7>bPK8bz@XV6~cjp1gU~zR7s41L4mOt{^6adT1ll5=&}|R78w-`3~ND+$V$^F^I43i3?d9F3?S_8WMwdEG(BaoKrZseQ~_8?<Ye05t+I@H!#ptwRBEtLFO_90RZIS+`Y5Q_4H--tRW4ENsqmrjc7XV^6N@(?6e_*s2oof1Ep=(LY6Zn)7c6E~s@AMhyPHv?YFQ7Tiv$)F7R*tq6f!I_7HrhrQ6;h&7wdAlWYoIhR3;Y|2!MeR`A{sFw%S<cr>iA8?+foNnF}3|41X%Aj<OAEA3E$&FKb$hVj0z1QBh=YWF?A(2^v@zAnHMB9@|z8ptnr|MV+9*14}3pA`q%%<n_7iSr-mwF4f8x&9n`w3PDmU14pGa431$!8r4Z8KKT&}IpE(G2<bxrKW!o%Bo=Tcd4I<T9K8H48Wd{GdNZ^k3Xmnj9D;RZ2Ea5LOs$v-9>)}Q7-wN?L?3K}S=eOiGQ=o&P18nrx%lR0f?q92f4U-GZ;Un;{rSASX}j37>&N0lf*IG>zXzq8kX)=H2s>bV+{!QA6a3+9oSk3}r}U}y0;h89imuPY!Z!SQU=}i)kINZj!-lt`(kQJ~T4U78W7}s83@Imt42X$|&m>F|4k8C0;ZHXHbm!KwjqjQkbS%><^C;6MCnfeh`tduqYtB6wl#Y(#H0jPxvV`CJa83`O|HB>|V=~B)LXQW7dDq^u=f}D+#zjch<9ms_pS5B<lW_@Wzo-6q{yydD^C6YZ4%X(zc-z-4<zA}!o+N8Dv^5a2bhcoj*-rI_rjJ|q;k?J=kNv;AYyVY;$Lo}4VAk0&D&T8}o)RZL%B-Qgz}U@Zv!OKWHJl6|#X_Htdt9}l+auAjR_$mgnPr-(YA)7VY(27_99Ir1I={>+CTlr76n}3vG1Hz)<}*ym)XYU+E_1>VOQ7?nKysgt?>a<&dY^xmKmL3^pUB0<MXxs9Uyx{=y!D{hiPAyw-s&a@6d@RZN(zNM6uKYrM_SP&Eb-tV!VMTmP~c#J20@C?Nk@XuN%-7D=rcBzZ$pxi_P-b>l#kAr-%Y3V=uLS>8l{x|?<RzU|LIi5DP2#e{c%R8)A@Yw|3#1Q{Kfg6K9>%D!}m$u;gnBZgzhGlP*Uj+M(Ak67-jqGmy^PtEg$GYU0AE7tpI75$|~-bRw)o@V>8WDH7Y1-#^h>7hbIgmSc2m4FimpOpp<40LbX(xAf!1_rQ^}zIlzaKXLWT$(;XTOkT&^b7B72rCPT+D=n)DzcGiP{Wdc&;qty)xI9YFPYC}CiknpI81bgTRB_ZO$Dab^!3D$B_tb8Z~RuAR51&IkLuB9gNxi>`Lc48&uF(JdXKeNr_u`<s_ZCpB}wJfzx8kWW3RGZ2mn&9Agu<H3xJjA&pv%Cx!r(zh3sJht%OIT2*Nn~1<T|AxIS^mhkmPW|AM_P9nh80tKuuRo@P$DJ_c(Pz#!B|T%2CFhP>3g5UhY^_wLt4K)7?|}MB1(S<=3tC&;jt1fgmmrpXzW3PY2!Y$*u8vkQ}ZvUzggS%^uO1=8J*nN6%mFdLk0;|=uB=8=zKQjkN^4H?qzcB5#?JNW7jf=Txb39U)HqwFAo>7=mEN{+QAy7(1Z=~N5$f5h}$t1MgyZ!Ll|C+DU#5y1e3XXnC<WOqCA^FC(o$kiNqY@YN2#!IWz~XQLT%<TLHTvgGbyC&cgzA&YgQofAe3ur7Fi-+CeVL$#Gwvr;dRc#=Hw%YH=Z7xBvi(3#1W;*ip#8i}d2JHDeu88V+s2R5jP2F)z3q-Lm|0wNgCiWYT+I{0}m?gV{Czvk_z;%ghfot#9lkyJsBS7_wH~*71Cg3^%Bt4N25_znU>??FNS}t6A8?nSW1Vwd!XdwGS_r*>#CFDqQ>~?`*eG!54DHx<z3(Eax4kdazM}Cti(hjJcs=+3+$u{LBJv1)`QGvWw@l_OF`Z_|wg%8Be9=il>8J+NWj}&njk)8sC&@92SQM2Z+iW<q>si<|5Iq#W*5BwE<?JCK63l1`w%4;*5)Hcun_e$PNRe^BD5ZE@e(r{d}@UQ$6L_LFPw=R1DPhn%N^ZL&L)#vdhkwg?Cf^RHhK+E@!crb?r|G^@r<;31@Ll6DD}Vg$dEbX6s}+RkeWvt+1#BnQEm000000gFpZr91=+c;&3z=%91qRiw`8?2UAH-#R#L7pg0JsAQ~YVMJPdp0U#)VkthKGYOc4{h|NauP52*ZrM>U?GY&VR80sz&m_3wH>L(z*nLBxHC-{VSSIe}C*xpht3@R-3jp_gflUy+ysef))RrdWn?6p4NHt#tJ{SYY%d)nS8BkIG2=*RQ3M*AzkSo5ei@ZJ0#8fo}|ZP(K-4s!DMH)G77_t8OEi~s_P*YXn<4}9ywsd6mhGhryB^eXSs|6PJlss*P|Bq=BV&WcpS^zCL*Xk&)pm8OT#1XMD<q->EtTBFU&<6A)1zj)19{@0D5pBRIR+72%k7WA-ulO%riap!fc&u{&~jgr4FqCbacpuP{8(Dk!7vbo`)?uZ;jRaqgJzm1STKy%p0r$1``L(*DEVRG7$m0^H=X4uD|!iL=N<v3T?v_D=({o1{2afJEs71y_x)A4@id~h`6TvHaqphQ!w)U1p<Xz^|$2=`a#4{^z`$4{0Ii-4puY-{>KEynA6)oS%Ih$(+SU0)40OyrbG@!m^0xu^#3l*6<K(hp>iEtWAxuk1-{3S*+aLjby3CYSkoCe!(9p$j)p-t)W=m*gt=nt1VGyuL~l5FII?wrf~K8pgU|!&P6vbvTWKr%G}|T#GOal#Kt}-UbT=_IFSfjc1r7eiYOZg*9^O`RnwQfZR20MYx1Rmhbs&fJNEhHYp&Kj=JO`VsI}a%XT+%P85%ezZmXK$J9qh15KmpaQ;&%sy^zR(Gjyf_pDD71Z<%1cs%I;4%&z{=`hlm|IFSGXvAE5^hwnk$))DjI$A<JM9rKbxk=xpZTfQfW1Hn@U~T0_wCuMGKmbzzYu)C_w2SK{0E3%lWi;A#<tdULNRP`}Xa4dR4!wb_Sk{e7l0|9B|CIQqkZQ(b+51WgIPHQ05sL*XVTc~lpEACm5k{=N!PN@eRn~<nv9}g0JFBD(Ej=m)Gd$3Hy7DqH5?VhV1b-*7#SR5Z-6$WqT4b@>?dyM)lp;R|4vGl%(Va-<p*am1U>vybs!EkAFl1JoxLV&U;(ko`mnT~zalj$)Ie8WZz({a#^1kSFU&-Yhec4q!3Sx)a&3Lz)G@vP3TE4eZ$3^)Xy$C~gmGB0QeQSF(?ea^qfUq=|wbh0hh^QD5++>8TZRYapD(SQI=wrC-9+S2|(gQGWb(Kf&u=*`hlN;$OLybaYN)222OVf8AUkp5d&g6Z-Mo0b&0#&I=Ztp&GAma<l;gO^j^<Nc5o54eLQy^Ur-b-OacX&zwZ^bxghsL>-<S1|5Fo~V}{)dd8$$5s~cMj(C_b3edJHP>siXj|q!p-D)8nd}Ia8Z*ckjbkq`Jby?G!Hv5;1|Z+OBc2>W-biCKXu{)RlXHH8>zYi3*!uw7lG}Odq;NiDOxF?2kWVb1tB9)rdz(~KD#8VGK(CxNY~1E$3*m)JtT%|Dz#zVkh(cZe5cR+scx?~e%oe(-6a5G8`g}t`o}_d9$q_|wO9ZFE6ZsOD#=NOT{V(;C52LA+9O=Of1Powu7yIyDr>n@i)5Cd$V^a3soJVPPYplqD2|%ct)mYs$Wv@g2uBTvjD?e)ll;4KKn0W-Z*q(v68-ME0rQ1`Y#zCgA;4nxVc3l;4ZZA0vxQ)lFl%MZ8EM5=E9_0a|0O3LhvBrC<2=PA%k`Gh?#Ij<7e^*CWl91(F*5h48;lb0o}g(p#=;fRodv~nc14*6yN508=-0yPwPHn2s9Bj0D3Xs`awt3;A!3`)mRJvc`gc${wHubD3^+2tlmC`3PEej+JqT0rLz_kCLSo@;uS!(Pql*(9HJEkR@-rBGqwnBG*%VUGGXTH9M-vI?#c*sb!iI`Fb218+20p2Fh43zz9GP)(3Ul(=o_>(QYW8}Ax|vyRiZ)YTIfo4}I*u2L$Nxhyo%kpPDUirW`oWONR5Ll!qQg`TWyJCY{dKck!u#<hMvF4<#2h&8K^h<M1+oZ(^h|Zwtx~0$m?J~ucWuY07RP<uGP{o}97_CjZj2tNtR=mu!)EkFiT9#}Kicu3N0G~d%A{=f?oJt-<w#(*ZW6f?^YXe#d_C{`Avw=f%iW71xKV~m)dy7zk~UEx=6m7P<4<Ty#$gAX$D<8{p5<WSHr+)HBWj<7iUJTT4)Kr(rDd=|dQTzI4uRqCZPip9)Go>k2L&XWAIZtN1mqIN-pbskL=4`V;7sbE|9eWL+9>>P0jxHey)tIk9!)VoESY=Uw~lHtO~(WD%lPq^`Zb8c8%Ia#FhRLt6E?w0czxeVpBy7=p^+ICuI|lRnXx#3YPpY4dl!I4^J*F!8s};~Y=hnzfDKc;D-%j2@)Oi;dNfztBJdM6!!z!qr#UsWz4I{ZUn<Xka1xN(3Q?1W>v2!bIR9CN7}jy|&YtCoTtF3Lr8_yNWQ3%79t)@n{~LkpNeT-=US}FY9-)K^bu3=}OCaX?hIKn#rIYs)8np&-HlT*y1d}x0o$J8k{&te4r*+Q3E0AUF0YJR6qh>m1RPTJ$U8pT3N04Rr_J8wo(VAT){Jr+H@N>&lu}}rcbS{OxsQah4x_K@mYlNp_(CJiu@1dA*5H_hmoJ|ZTDWdQU@*}Wq(}^(X*8etU*D<F4(;pLvs;i*Z7eT69T!5%$)z;^kNdc$4)9+=6Bo#VmCIOcraQ6yUf7%y<nX4niNz4ysE}jSb-k96vM5Ckh&^G6^u?x<v-<a*cqpX!AfECv!(3|A}?_H0Zz0I$Q#cf1DRuX#waKlF>6(AQ|$FzL%vhe*N2s3_LG%(SyuWs)WBC2GCNv={Ywi5D40k6+SNg$fvlN&pBK(5_de)xnZ0V}jIl=WwD<=JllLkpqqJ}r<K8p~pkA*iXpdgD=k!_96%%OxBCiU2fys%<uVn{|H24bh?Xl*PLUqBqdF87-byGyAv|?4!ly*Mv0XftOPN1xsQF257LT;q~j44pa3Y!1@Uz-TWVlCirYbu_YABFTkOn4EOLbmsGuH)K6}is5R52oEM|POV+jFFG0vq$*lR)Bg`<m3O=$JSI{Dr$_jJCfTTz?H_3Yc4r~Y`-KI>0y$Wj_C`kI{!%Vbc-}B1-XDZ!x0VN~JF8?ENc2?CgF*c7?H3AlLWkE(&&J!n2WR&A`HU&c9)u}|dSM4#FeDA`30T%>AI8R(sO;l^x0lETpGxj4J9ak_-H$}Eyhhk$qu8iJhA*T2|aSOLpAg;^yzTyOiV#LWSt;V7|7&~11B8ssM6w=bwsEtQ}TW!)E$b>o-BN1diXToXXy9X1{)H$QN6TWt^6LL2X0pWf=`tJVegBqF2nf+eo?xEu!-789&bD1kb)Xs#sh+{2rp2-T(ron!L=U{+<sA4%)A-82gC@l39YsT%Ps_=s`r`zEpWuF%$1$cc{1R%0jX_W<GUB$HiY?AW1(#C1=8IoGPeAi4R(P_{`8_kBv9Y1Dqpz(dBDgjVEv-^C++ZMHu-*J^ye&@Pf3M28VZQ$}u>7gLO`H;uAr9CW$CM2Ge5eAV6W5!wi)R#h&r+V_R|IKvg66UfBxke?7O!{Ili0-g#p3*=`*d-SIT_vWYFWlLl<swu~VIJH3wEBj<NhG6wBC&gUx_W;HS@m5fqXF#bf>V2-!S^Y>hdP^)B<Y-D6p(#(UoGVIPFVBrfEisrHgyp=NB2cY-qs;I>M@@w3i6N^VaPCSW2$#i#sV;_jevdaexE-R4Zs_S;oi{B9d@mXNs*NYsZf=B!WZMQ#I%_n7tTM)9g-!CvSJU(5YyqX_|T{`6T3Em<m^Do5jS@1dzZjA2WWaL(V*UrY(Sb}<k&0wCf%Mrrlep+Q32-NRDL)WbnK`(iaO&Y$ZY&&X+YZV+iq_J#nw)&97BlBr3?_g(piPFlAeXFjc6v%k|U96O_b}67V;<Ir<Oi5+&OuJQiSXujUU+DA7@x^giqhm0%Uou*Ye%#j09lt*4xNd*by^!+{LnoylQ4kyyCmpr1fyqzS$li8!=TC>#R~1+cH8xAY!(;bL(NY<4bk=$=}_pH@z*#f{l-=JRA{ifglZxoN%pN6Jk{M;l=78Vs)2Y&cRgIH^2eH8hv4PR#v*{hibA44m{oDt4^b%RV#;pg37qfa^gm*O`j)?AX0g5Cd=vc7G_pEy?qapNOG~64YI4@^9<-HH-pP<WXh;|!;|cGMnvMF1cg+J-vCL6@Jg&{Pq!80BinKo0M+Ge=X7}L3V=uR@<}VcHAnV&V2;x9?9P{dB&@`AwF7w+YlO)y27~X;1|?q3YQ(Wpr>&2Z3#N!kuzDfKMR|ac6Dl^{a18I&snSnO@;Rab1U1p;AZs<p_*06nDzn8prP|a_IVmSAV3ttM`1(d6?<hx8l_XpfK9Uq!uGWE2NmUA2kQY7rAVAEy46^2!uzdN3W^uw0;?sDkh+5VXlz3?GsbMd$ZUV^|3IVZ)AGHszFrkHLw?C;#H9#(Bm9aET-B%tPs6I2$$<({unoY2+gY^cSP4f)`SuyGju#sKpL1^u8y`R_ko+$@7nm@jx>;i5CHhVnJFlSFR1w`g6irm%+5M3w63cc)-#2O&7NWhva1P`cC1BILDu!Zv39Tg<V4!*Wqx@sEYpkpT_Bh^y8xG_YJm-*vx|NDxCnnp?;svc9#7NEc>g#ymkEf8~Ci%7JnRZvGwbUffTjrybcA+cR;?Ry)ZwmoJmCOJuC*iGA+(|XFRi{Z&ci{z7NfgJCM{TveWR#nZKVB=g+9PJv(r37=?YHYhGpnednl69j$#bInXK1M1B1X_hDxsekMtOrQ#*dGp1dsZ{b$zdCRTSHP8ie@`g`0C6e+=}l0^`ScIGbUnOZUVYpcM_QH4rO2wnoumcV{-j`kV?Xdm{{?4sbdBVeiVc1(bEFra!qu~A8|_F*s%U1GF3bgez9%Yo}fRX(&2Dy_uRnMO|AB*ccC?Y7WfPnYS3%=Th0uI-Hf+M)8(}wRfM39?$6ylN{`HGsn|1daY6yprhxaX@3LgNw9uzb>||aJ4F;&G$JhbeqL>;6HIJxSpVw&``4{k)R#PkF^>+(8*t6YHS)<9fYc;O72@6P(oN_VU{E!y@K$NsK5dqZmiDf;tFf0pK8mtmv7UX-HN+J%4{PES6un!$XDi4RzjPdVFY3R=c#8QCDB5N@(AR7=fOWEyJnd9&laD)s~MnhAES=9=I92zmgs=oyYaPC9&oPkBr9xE{l=?J%G!ox0;1*?-RI?gKuhVlf)eIr^l$_I2pV{a>4Rp+$sc6Dg*iXO__HTcd<VkE;#_GQ+Wz{Oa=8Wd(;A&=?W{+AWNLFE7g*a-wF^8l3tLMB3kr)=5SX~aJ(7OI48MU39LfG(Gg-EY!s{jMP<FHkAp!oK^(T85UDdf&|Ymd!Irw~lvG#vaJJp?fZ6hCa#`CMV3b82Eja{vk|=`H6hJ`YvjSHN4%~%8X~09e8A<S{$@0?AbIr0si?xg$oRw$X4LD1S`N>*>tuGZ-20s+6-TgekIBS0<Qom9ra$7o)uuG^Yy+LhnI2nR5%*-dZj@n!s!L7x|X`_piCb=8p(b_(abp;BCjL0Q<p7=reCh|>W1Y&$SDB)r!)~QQ<(J@d^7b6!68gl#R5+QL=x4;&YXp6V4`ib6g!~`3k(KaZAwpe(WO){;dSdSR+WV>Uyod5d4@4LTQNlL1Oz(SuP(B*#C^k)Ws{ATEGK%Bk;!E;hlJT`>f$XImzqu?T`p8W`Z7*&l-$QD;YemfEGslT0eG4^aQiz<vlIE-UEPAj?{$^?LH=<4hDVjD9c1uxdi-bPmpTp3=C$%dd40N}{7-28r1?=M#JNUI$!mhnOyrbqTL0XN&D0ama0K*32osRH91(8^d2o3{_n+eRbVI~%;;ucPKBSV3?B-Y?{ivx4h`{`*F)mhe$mrmqjKkepKVk7hLma;jB2-OslHK^%t3nwzgSI-ZIsS=)?7K#)jb?Zrxh$7K@-=%1m{u!Y&xHb(a^_E^KC03>^RF&7_DxL2GIW+9M0&FWlSZokiD}U{W1goOcU+>Y<q%*A<xv2@rUV74Ml*aHPXf8{FMae?_c^%v=w%rdEQcpDozRhdiy8Gz1MhS!F=H%ECfAC7{z|8xCXR9gXlizXCEhT)LLSe<I7G3FLeMX2!%lFXbmZ0Eet&}tL97!W9R63}kwBwXeI71x!L>XWrD)S+=>&u|om|INckoUE%|KphL-!9;834_I>EAg*D(ACtj(Xh@YUo5Gc<dkEHr(W+!GM7$d#n^NyRJdnO5I)C5yF9T!Z`evv1|?~4A(9ZjU_180lzlSS4y*X^3;z4Bf$$^NCwe)CkoKPv(^U}p2?SOV)l`Lhwb~!FU){PjZAZJBVYfUef>&(`9=bxavY4INgaDQ4e^g;ITA$KjyLD63s)Udt_2M~>NFF(+`rQz(AlMvp4`qNc1xM&nGs5uO}v*XugHnf^yhWZ2MGn*0wuJ4y`AOm{-9)qQ7`9h_%mUu{d@vK1z28cJdBJnPWoB>Udw1nMkafC@xzH@b8BBrW?CCN8wn!@x1uWX{R1OO&#xLpM6A|DhU?InwJKnE?Rnb*a!#Qk^d2;b&gbKkTd>)u&JH&~FlrXVXuo>_fa;@VeCh>$l(^q4l_c{qi8*%|+Xws0759S!5#QMTkgA)5i@)=)L>(DGFP3OWS8&9hWP4=Kq}&!51dwpaepY<=Hr!(`#S4yKI8?8p2=^O1W=B#N62vKL6B98$x}-247H`|b`~CR53gE4fKJ#}?;>G;BkM!NNu<y8S$jU|nrq3Dxt~G+d-I7w5IrBuj1pfpM(1SAb;EYu1BGd~>H>E86l$}y+NUVr%B7zs?>l@&M7n2ccv(M>lQTRBG3BLRN9xj2*AnZ0bxG2{RfSt3<fL0BQhXd|j(5-6VWW<oCV^MLT&tyVWAZ_;Efu$huOA_GnFV_+HhNz;b)`GUPLCwRw+^umyE-+u_mXVJ^n@J!mx{qr?l&~>Z+POPSvd`77Ji7pB6(B{Y{iV(gZovw=b(p%66dF$A{V~E9H&f3FY6OJGKWj_5f)6voyaUA=Ah!WkfO_!#Ase!4glOh;ywAC5m&T`Pw`&*-jw?9i`kqKC!m|v=)w>&1c$QkVp{88TBk-}8%Rt(%KGqBqK^=@_3IfgK?hG}Xx4qCmGmT?YEM1nLpu!8(?UUPDx0FGm9}BS3+iD$6*^)}@HaVDmUkO*ufDW~Q*!5ITJrOr?12l*h6IP2dt`%bzj~a#i$-tbyWt=gey|2+EM)5_lrsHCZ)6Na6(?-RZS644oBTf^fxyK?Ic!VUgxSDd)#}i>C0a3=+Lym5wdd#L|ZCTd{BFupnPh)fvz-C*DZ3ArGa%Y-E0epR_h1-e*%osFMvxZM$2hRjD<BKq(KR)K=vg(rQ2mG`Bfq_&V4frlcv=4mf#4NOn|M52xTBJLrFy!1XYT6}jEg_B(KuHC{yb8mMvnL|D);(fNDS*XbfTWQwXApgNO2^-A;h3obHFcJp#!v!CKT#;SYP%*HvG>^>SH4h9Z~Y+xx`?b|zu#&V_8V-%`zK>YV#8u{>4FC~6x;&PMly@+WUBQSI!dyJbgI>PSS$_2l)qfoZByqr&6Od0;{~%1K!Dhm=q@Ev6Sst1{PRv6ZdUYY&81huu6sFTY3N4kGR0=`ocQFx!YebN0LZRmUQOy^sPu8uY#9cDZ{S-yFfk`Wxt*7&Tz|s?P7X(`&b81U$QorA=!O70z8i4Dea5>py9`7vc>wznI;U<JbJ>$t{0Y?TgMSbq#Y^ac(Ry^%oj<*z&<;)bD*T_gfR={f>@|V!DCE0f1vV5tA;V|GK~mwG77M;$KP)-G^3oK~s7>VSQvwcL^Yy)Hg3;!L)v4o@lE}+M$UXgpq}Y>vrK7kR(M_BGc>=+qxOH}yM4FIa|E3T~)P<0q*QA6rWznx|$etCpMZa69&{a|=bk@IE*(z%ejP(T^u|k3khg9BY0m<=A0V{gTMK1S<##qhfUH`T3o`xxW1M4HPsfIEW6;?E9wxy;z%%$P<9MW8rf+M)_4piukRme1TRo%G2gwCsBgT9pqUI~(L<Ej)fph#K_6^g}TJ2*zHwCwbTv;+(ugsM8zZEw{{8LN9ErhwaCY=0yKbhu3h)*UB6B9Lb9+0!;0dTkRg^v8YRfi>($9d0Y?e@vO7IaQhJYdAe9&;5I$;O4qOb0#2{tL@@*5I(Bs_=D^@Y5_SA20-&nTm@6*q+9&HiLI##eGBQ3T67n4%PXzldO!Dkj=aiunb}DMmZHL=8T{(Y?qnfoJgys=^T8@bcj0z&g$34wizO<rWBR%;Joc{zd0?W;4fFM$K_?3HVxZ_BK{P!mPm_WGzfl{OB~UMtTticDBv>ffB~O|Va|?r=vfwF)L*b?43f%h|Wky~^1ro<xce7QfrPDGb|1ex&r0s8Z&5HjA(uy`OhKLUWmH5)=H@Q=F(Bsd(jV`e_+9N6CXb^OlwIChaC`v&uT02)Lfp4G}v3vE$?U6V0HV5ZMQVV{6V$dY~MmEtn#Nt2g#UCmP${a*<u!gB=N8;$ykHJfjhzPn9^)uIQuu*gzU3=i|OCTm%@rGdkF*&m(XMUw8FK!T~w>y)YFD`hq#-TZPG;eYyeW-v-#Vf^ienJ4Ggrqr!!xDWO6p;!}Vg??-36<&P90ihLMYoQUYFFzV(^TPpnX8!d8;I(Fv3uCf6~Sp|(=0y(VDV4#%I*Y#Dc@qdZSdIvnoYKS2J=pGJf5*Cd{?+GsTwBgJ)b6}ZXJii2`wPZK7C#(d|dk9b!dwd(I!T?3@@`nf40ahf)}0DAbjrvm0@&hITIr<03JCeKPKe#=_FjLP@H;d;<+f#f9K!N0LGZZ7hw@VIphNtG!K0D84YPFWg;)#b9SBr$_sF7?qDyb6l@foGRgl}L=p%RLTbAVQ+q5j{YcZhf8*a`=&~Y5JY1uEWVMgNjnZIAIrJ3I_Hx1*UA`^(jGh+fq{~NV#e3@p3MGGqI}|teYAH|Z0y1l%8<UC3w8505lA@vlfCfOWi(SjkyadNXgaLBZ6yUl?&QfTFD%kGc>y1o3_Q-Lb3i+#!DZC4`M|V8yPJ1`!<xZP=+eccy!_|px>0N)Xgt|O~bcMDd4}_-yG?(%C-XCCah>&pK*d(>IYJR5&a(f5NU2;f%3OI2VWJU{{*P>4Ldk%VgLC3e!yENdS?(VBoRH()YajlG$e|Dq|ppKvLUeDqTJ_qVoSi7&>|GNbP`+;UT>7u@3Lw49FfBrgS7a<gSWYY^udBoEWmJ0=J*_AcD1pESe2ty%K)`8lF9Af!S7plM1pU*Z>VrLh$sp%`7{!N@!#mvzCsIqxM8)oK4hQzD<WjV-$iu5nq6@WjP3$)~B=JIKl)&E`_&D0Ba9#WzVrZ)f0n86`Hgo{T*{$2<VF`-jHf~+FhDUr?u4l_QxS{d0tko<!kiffQ6g82<VkBF=>NdVK4Ob+FBu6W_D_-@}ooEXS$M<@`6WWd(bO>^q^o6Sh@&M2JoNO?nh!r0&Rga!8|{fasb+umWwfIu0`KbbqisvLxx0OJt+A-&{{{UYQSgB|^nk*-rPDjMKFRhKtI<Spb@Lpi|RCKW&yvZJ3bd0cBT7+Jw8@Z<{Im|2|4ViI`WNNs98%$xecIA<km=n(l?{aqhz!vy`B)V&FjLob|McIR%c%Y~B^=Olob4o73-Yt%Q@1jcwd7&WgG5MwjtR}97q>Xc#?oHQkGv;`**i2^_X1{%^;=g|(-T-X*!<Ek;HxLSv23bKLlpc-YANuai>>Y-fnY6{sK^G|@SeZckwmMO$Sp@I#^*`1G$tA*}(+`x((nt&NqVB>p>n|y*Y1@=1dB?ysi{_RTy=+g@D({3yM-tZ(w7o(aws9o(>2DPkUFgUfl+?ReaCW>G}w}}+bm%pznzC1L)U(o`v9CYw)-AS$Kr$e;QeLk)9gIH@L-$H8L%Q+fZG8v1>zUo}9;r!irv`%~V76=yRmB|{gQqVO*6S3e161ob~LQz+)b&Sms!|CUt)20ZT8#LD2wcxy=idk@DecF~cQEKEgV29AS67rzC-n~}0;oLq!fS;&i7IUW^pg+`@L=c0rLOML<`r==3d=9im!q9H9e>9XZB`#o}YhAl3zg#(94x~Dl<}o)bvKjx7j_PbC8HDOI%1Vk~0&k(oDDp@wFF!dr5men<j!y7l8sz7-R(*{qr-JTcr}`cPOE}S#aVBcqAMGI040F<K+W!zHeJuv7-$lXgyq!8;l-^3HI$x+2EOZ}Oa2m+*0RC@3N``QwKN)c3_#))DCD@^pBKuNy&N;POQPURt{aumL5Q%7r2GcA+2g9lZDsh~9!s+gzM@q<%>NjHlTvF1Sp}Hg@l2^o_XqGW~pfnr+6lcVW|4bcYa)=rYI!eCk^?ZXm=f#u1#(@vQR2s0z1x3;-V>!|cNgz;l;RLHIKwm%OBUdPAs|j^Ct>Mr%k`b$8boHrP%#+5iIt&RgnzZ7zW8;1wd=(>D?<aX*;}@!QF)t7PLPR05jr^kxU-vtPeyu$kFV=1c?$gyDbBL=&IZ*WtTa!q3Au`a_>9IMH7SG2>XJYX9xKSq9Su$`}8OSS0fd{l1e^7}phJz`r8i^(oOs*2H0SDYHJ)j09#6Ja;SJ$qJ_4Ey$za(<CZE4qn1q2fajZ=kdtTBuNv}GXWz^wq3v^n`wdkam7>E_{+Px$nrT-*9=Nm{9Q!my992nH}}&hUo)o?ac=<_(~jev#YC>13_W4%QRfXdagAh+z$KowJX2zLrMctlqYxT>{hvd~a$jC4;<fX8ff>Hng+?uzEW?tCd15dfzOrAbWm0EQrAE=<Q(0#S-ZSA1LsC1Dp@MIZHe59AJC~gY$oDh}Au)YG$!?*{*&`Rj(xT(G_epao|OgoqM`9qHWC!V6Z(^n1!vnj%w9Ti*~Ptgvkz}S-Ch5!ChhBCPkB44#hZjirG$Nr3@Gwp3bvgRx)$Y0P@g($?BJS*_xEi0ZhunLA?rnblWE%p-b0O5_HH3q+pH-u?bh%{bou7I+5~YjMQ`kg9?NY6<+r2Ih|~YyMp+n1mx;X_ZishbcW1`eD)g>E6Wg1+nHL_W&izpL}|n}9gNtO`2$ovmA+iqYp8)C`U+a}*>^(pJgL<EM?{}K6jhZQtgApjBV>O_yD`t7%3hr4r3J^lWp8;*lJ3{FQ^ZRctQZHxVf{+PTf3JND7GSuj!Da5(9My`Gj&Hs>u$&JgwihAsQJh0`5OQ-gkGEw6nqj1r-+|L8TBQ144m9}iq_b14v_BH{W_IFrPhV0fM3_U`QJ`LJ2z^B81+;hQz;+Ro2@k1in4PhXTy^(4ECuJ^NAmPPqEGI-~yvjOoN*-*N;Qwd(2;ja3-SmCNcu%{z)FYGe;!N#xZ^z7#Z<AP=Q>O%~LA@pQ#(P>kxH6Rp}CAx~38RM!hmZ$VNYIul7cMSLo>@M;AaH%FKcN)zX`qni%ghP3=IgG#q&}wKG@8t?zs1v&#QhKitF8{gO4cjwi;y*%vvhK)4h%jZTp&A@?(S`}0y;emg%&Ns9_2{rH<7L+6q~z%%J-Z*y~Yb_jjXx)2A-P~j6$p2SR&EAab{@*!&$WRzMf9}5~77loZ*+bfMir9Gii4{=XCal$~tL!e9;c@u-3)w46{IG86WDZnZa=s;l<goDND3F<jOAv=7sGSUw$z&N_;n`b-?`B|`_Oi4!JeUEqQQ`R}=gX15lSy<vxecOu5>{sV*>`wdpm+s5{`u}|)%gj$ePhKLi*k@m+1p%&mz;GbHxQA$!W$91zmVtoX{ejYiVT{iWSYujAX?XV94V^KF`hZ_QQL-T_q;o!S6RGIpL>D;+TdNQi6&a%kVWw9bp`^gVc(WAmzor<?8ZQx1X>_U=F+PqC*(o_qZU5HQ>rD#-@h*o;-sS_U?TwoVSOqWvg~4u9c(<7#OwcTes3^vi&V={0lW4~7dL*0y8^nX;*V%tEP4P(zX)LT;c{^euKLkdW9Z@1d8=CRI$i3Y-@K;#C@T;*WkW?A!@LlbZu|3?>h5lm+i~CC;VgKa9)S!1qsB6dLj^LAKQ>!5TOHH5;KpaS%N|+bP>+x3~BiAj2RtfD5pFyEDm|VW();-)aGg~w3{w^ZUM*Q4zj>SZCdDjpTXE%Js-w`7P?TSytrb*iVK<EsqKZV6{Q&#AXf(!)Nf`m(8sCx~sfvc@~yIu%LYaBN~)Tve<V`)i~p)6slTPsXcXIN<h&Z7wnX`Jzix30u`a^^cUUOf$S#@`Y`Ov7Xyktc#wJ|JCI@P}E<oP>6jUWDFAI^^7y7|r!H`Ze`6E0caq<n-h@+%usBPI~tMPce5Xe_#~rle2F4R&G#xr}!+M-IW9?l6P{mzZ2y$hud%xbho|<m7VNITCj<PlNwpf4_kk-#C6##C{!?wUT(Tjc{gbrTHp;+8>Po47$%`k2{;&PK1gJ_58)Sq1MjYsQ@HjUc|>KBn@LUtq7UE_5!Jo3vwjjtTD)hiy_F<f4pvSH&Rg9E2gq0(n|m9ZjY+(nS)L5AdMb68So@@oAh`}scS4go)5tYggovZjwKv7YW<2F!jI)WAyNZ)9DgVTvX$Q7}YC<%VnYLZ|c+sH^o#D<2=E?1A499$28i}Q#@?HTDT4301!`sRUL5?L2RWLxz2Hl{jwfKMs^%l4xjIkPBYBG0Y;m>?F^5tkO7z!|EjlL@AAVO9a7@NN5B@t8|h@pPQ8{Vc=WDFi<u<q)R6{kEv$y6{(uy;S0y*~K^rJR%~gjjPi4H+(>5uzFY7qGM2toB&|1%tRiVRDP1E#7Fbh=nP;ZVro-x{nCGC}CA&MI4fZ`9`x30t@Z9SCG2>7$ulpvk@!Oby-rQGIMYd{12FpNpxcBdDTZwhJNt}Ei-VC+=R%;sf7hmiJKy)8VOU(8C~BiTe@bdA0(~RG^AVJgVu?T;CjVwGVRnBa0ps`)JGd2a02imCmKHwKvB;=3i7|%K?!@u88?{m-&P)A;}VCRkz)YZ*NzL(Cr6O)K}=#??EWd{xIzcp*FS_?k<%RXK=*_iNrV4BT2VGM(CpfFK(lfpluTzG9cJMY(5mc>DMQIthOmz?8Z=6H&UN#V5U;=A2vBQh_`+9<hpucI%KAJMqTuLz5LWzk!@pXj0uTG+NA1`Ka?+zwDB<{hgh7qcjLd?>FNXtDUmHx#@9f;7eDo{S6O8)xt!*H9FZ5WBi;ReXWIP1o=zx2vBh5F-NX_oRl?ILk$;?j(j9Ps`7z|OH34>^i7C8AAJ;_pFPM9*#|0zTy7?nv^vb~bMl#DjlQ3@Z?8J){+)Wy!I;^IdgXco!xq7u(@mSI7ef%H-XX@+(^XvP7l?be{d)e)!Zq`H9s$gefjVBe@-4=L)N?4C{_o(C==N|*H|2-pOj01%(}E1msH6q4?A0+;as$qzTfK>oa4-yN3hO_+!TY68)83Tn+XNJI8qgsd0WAqI*#rT3Qqh^FECTf32JWYZy>BsCWTs5X4P;hF#`R8$)rW6=l-@H@zj;>JkrFET(izn$wIxCUKgKqG{IAP>vsCt&B#iX~^|w03fOI7tYy^68Wu*+vPCk$(jaHi-G@Ohw<*HDy^_!Llr+)jWw20M8MM8zpXEUNbKF2`Jj$BZVx9ZSf#EQv(4=Nf|^gTjj2!6Us0g6T(qekrq7{w`@s#VYFyhN=i1iggdA(B#2)Ah?u7udMFzGzuI;FJ8^Gy4Z+lIK(1@UDCtB6;%|c|%p|ji#7o%KujWJ|y?Xv&=(N8rX+#^0qdClV&XE2Ry0@@uPIc^yNCyu$fetOuF~waudZfhLeTrM$M<c8O6_v_b>jWnXWJvd(kdNh77e;@``Cr??R%>it4Z>*Zy5p93`Rq$^yTWW#d#;-z0Un%^Q)1zynK2n$pD;~jNKZU9k}<Qlo#62hm_j#!w^Y0Y*!bRPBh&}klh8&Ri@%XmWIi-C`I&WaAsq%RQidUo<d(wN9NOzL@HCMKA@?;jQeQ;Vl?jwHk8+}l+nRCxcda;WSeAO=AfXEwj=G3CaKQxqs&X(X7l4#xrl(k>+2JdYV;4PFsc2dg_B~X9MOZbsof9af(igyz_v0q7ML+<cn_gNBVhZ=<fV7$maT`AEn%o3xBrhBUGNyY!Uy(FtUMYyu+Q{qzSPl=YY;!;p@i^`%#{rLhErNZ)81J(G!WY`G4Pq4lC7m;CLFhwSw780~-2O7A6-A9oSRliZ$n9vQz70x9R!f^c*bR49UGAQOz7dZsE3Ha9p%vix@nIGZ&m6ef5Yf2-?;E$WbNd;kY8n)#!=<FIvb-k!(00_IWe%H4Z8UU{N0sU<5$eood9x-m4?^J6-lhL*bml{o|LgUa16MI?%dZ>FP>TYA3+@CtBWf~_KWB&0mpJI57YgUm-o-)bzXcT;<$V(;MYP`FfI%Q6_VEWLMGuSLsBfW^gZF?~7ztt{#*mGm1oSk?j*com|6ipx;&dj)^JsIkxWxpS4XVfxDnyvuXuLu~oj}^ncSGP&*3inoDo!I~PDE2M2bB>wW#|05qjHqwwm;kGeL<-t>yOhmcOp<_EIji4FS%1z^7*Kj2<li1Pk+QyB?eKGQE)XzW|8dy$;aMaV>&bckGbW0_C8n_Y)@`%fV1t8l9ZK0@T$;d^8RpE!TT)8&m|gQXfOlb&+dJP!P53{42r5N404q@!$!4;ofa{VmzVybuOln+t!R=iig6{h`nzJz7CUyArRJGC(N_Hk)l{EKcqY%_DMyAf*o3<$&_L<clI3#~ZmeZ~t<Ni}I6yeazCeU5uCxVtTO5mn-JvWeVJt&$*96S0J><Y<tc26bl-ZqDCY_-K)lfa<HnC)=f%%!iq{(Dj#k)4<9=t)7%FC7+`8HEBd6eXMMihU`Rz0>If_-`Cv--@r>k=%&L8k_BUK+j6r`AMyvy=o&W#m+9NRi2}IxzOh_h;I~{#Ak~F2@5Scp^yel+xh;Z~Xrc522fK{u3)S5rZt+taMX-qWm{OiPcntI*;ev?fSFf6GTSz3Z_I7-S4ctkl;Mh1|YI_v^>zx;C${+&Zw0Qk9zPj&os^&`=iKcl%;PrN{oUbyO8OyFFC@I!k_{_DQ?7;X2`4mB7Ini5M6<fRY^pMCzUb$^$p=qQf~gBB*gsir|*Y93$`0yn=_~f5##TCc%}_IW5u0SJXe2Jt%BHqYMmvk{EK*!zR6*&G~x%<Ar}}3uJqkM*Hi=)9ky?fel_C!(Ab*}D&n;s(JQYN<)PLHm0}V;a+vV{17V}Yk4X0m<7;4QGnaOPWqAeY{-~ppB@iOD|M2z*qeZNBW+0^A5o5!i=!Hq%!3GaocS*AJAXh%3$aa#^JaydD5_4BHN$7syMgV{?IWRJVuntn499RPF#rN-$!$3ASptm8c?KW6=6I~xzA0;x7>|*PL;h2|taxk~~q)?4$jS-Tct8zD^$v6^M*TLF?W?y4+o%AXn$e*iH`fv^xuS*4*%9a!{&Rf3BI?cJY5Qwa5C$u*9b`drQ3V#*f2~~+Ydzf+L>t>2`$hTcN5#C9?VBr~9f{I_5lXad!o!}kQvWz)cg7xYa+{b?AA6~rxpIhvfAa0*+So}Wm8YtK`4F^{du7v(+wdI~Br~6qWD-wS^25;<x)Cj?|vE0LP{BjnWt52;Ap89vN8H1lAp;t%Gi|7ii@yfusH=4$ClRs8f-rh`Pm|mw~ZLS!Ec3U~&n2w4Zsp|7uX<t-W(|5`abNFLaB!6v=B!yz5J8t%H_tltU*?}r9Wl@llUQ0mgxgq%m8ZjcN?db(NF6#oPIyr8R{8m9R8axPN^h=ARK%NzM-OmkC(WS%qsTv6j$-HW}kdgX1j(m14dJUMM$Gy!HnBnsnE&o~}C-k6}n|fAW#g#CxggJPb-qOETWu7#gw8U-*8ZX?}Lscs5ntzqK2Ph+wC@Ecb4@L{GLADg6ZTJ?DLw8inK&Y;lRg1M0$TzLKiR2A$FrxaHQYZE`z$|@8E<;8hHB4;9&S7EHpaBvsAIWSl08ra=%x5$D4gm~4Uho6zY!og7)7gU;@fv^31;!R0b@cvXvB|B#U0MdnJdLf~H@Dvx%V_WqKZ{6tAau@L_*qtX5}CvnLhA5*G&C2dBhyG1QGA~kL|L0J5B_s-jQ}lCK-BEpJ3`Cdax6moU#=Zs_&;5HU(6@8=7s65AbPJU$mZU72ilauV(TBEU3H~}WE-MbUfd6f`G+pG<41G_&C((Ps)DFhma{y%&YVgLAf}KX6;u^0S$<MfN2DP15}CyVshb-uK50)DWqF~n>_-~<=iU`1g*%M`f3X-P_OmwtjEqhbR3~$66q$&HjtdB@h;ECyGw?dwV0En>>(=23zX(@@yn7oxPzxskCIy7`$pGU9Vs$i&KKq0Ra)Y1Bx9J-3>AZz5)x9nfqPrCC<Th!9{;r~AoroY0ukt5I;<(-vmD?UtHYJk)dJN5qN{6wCv$43S$r6i-CAh`WbNWW3>&(6iHl4!2TpNyRj?P*WsVYGsuJte&Pc2badH00LG1+JVpD7WE+#N`bt;2mF!cq|I;GN-e0jZ=tSQZYtiz#af09ww31Yt|sin7B+7KTgI?t>qTUA*#lvKD^p$6B=iWi6PCC6|VgM08AU2z4E1^1KNS_Cg89S9{QznvYaQj*1{lmU@sv6ENtn!PD9YGp<xG5UYgdTV~hMNNIWqU8qN*$Oh@lQ^MBbg?3wm>TK=!PR_jlE3|Nv_i^qwc3?OT<Akl7U@4$`!u7J!&w-)#|GFum-1#<S&Xpj9QStrQft>N@{uH?C05-=ZPor6|cD+%8Q|Cb|e{}@{7JqFkC+ZZpmd{Gj0VFffF9WwgY{CIZWr-@}w4pWplJst0Fq@%&-(Aa|%dxC+s%=JYX609Ct72JgiI!3n!tV?*1P4#nN;!6SZZ-Dthy;xJK4D-#1Dn3LPI90LFI$;q_JwBLduif%Yjh$w%>`mc2Aezt5Dbyt*)*rgJI}-*@Ul+?l>?~AEoJfE4v+z#peSJ>^VzauH2w#n<yZtA-*U$G6Eo4yT4{R3L~oZ88zxj8#*C->WMz4iQ#j+2xkQ@5OKn(5Hp*I5z1GY1`m4gM=Su~N4+j^!D12+4vXXV7tKrY75>#UwIUa0<@8cJ$>Vl&%r&wa;F&z9qb0Xxx!o5n$i%%<tr60M1)lSz5N1YIiTxT(QfWnS&l~{5U{v7J6C{~2leZ;y{Fy~Qfao_!GQ&<v43YctC(aL`n#y1QAXs_P8P(aecqD0ebI6H9Iv8~^?)lpRiu7_Ul02!uG>#Uv5)?g__5k;C5V%ugX#6Vh$!90MDbW!}yPs2h}y*6;CG%s;sI5;$js^uE<G~|DS!WuL3Qwaui?g!T+>`1p`qdX`MS5yCD-a&}Rb!-a#;b4w)ylE|va2-0kUL|%2wJT>%<dVw^P3Dpfj#e`Z%eGJo5C2DJ>0<-(^x5kLsAdc#6wp%bH*}h7k7h13+DM{$Ga>Z?F{oqaWQA|~6N}+~m*z&Eh_ut{d-7eF-ujo%o4rZz&&(uAo&95f?LBZqs+2Vf?Ew9Vg{ZamqbsS&k)ZU9L=(|ss*kxb^g9UV=)#j3D#UDf<c!-n`hpyh{kQs7IGCCzU|z<DLDol+m)6Da8epvN*YzVDT=I$Nf}@^Mid~Gy8ZU6jI^1Q57!+%2E1Q&H%<DLlPbBOO*+P>VOI#Jh`$dFTr1s=o45+|0x0Pr94wa88Ws*<`^RJnx8h76X^E#Cr;C`@(6Ieo4oAuZaxSUCm2}NzszJQ<^xdux|?FR*F=5I5nFd1OMJk40|_11x<a53~QJdpw3iOgjnr;1FKxH2O4QVLZakVL&h<q5bAnx{s`#<UjszV#!^fm>RCO_;_>jY2n^fThqDz6hXAZi?3Y_qz3G3;UTh*g?{)RGmeQ*D$F=gf&UgbxXQLz-YWLIuAEu_5Jxs8PzA#EgzDP?ak+Dgv9cVV1oXINFCi@7y=s*0xh~51CY88R38-BPxgn>;r1Hy8x<W%djg0fp@nEeAx%0+k_Q8QriC8HjHszKHJ#LCrb(#rcl$J*tn0f1HSEw4fXeFm%n=CGzRCrUfJ#rts)o+VRd1t?KsR8C3OQ6ahE!uK{by-6t8Tu7PF+@%AStxzu9fXU%=!E05oPMhvJh6{<k?~-V4i4avf49^knJ*SbN8ka5MYdFP8*Bee<{ssr4&oUS{j|9-Odvb5yfaq$%a||j^9_BwgJe+)tqTLsU{wa2Z}(6chY6R^uwX@ds=R;dri+*>b>@nYBr<__eQGsCl;VqO9l9Z`i`|@lBcs5M<0N<L7To1W`mwM<3~#cbTKc;5#~dd;$T1{+JqV>ok4P<S~t~Vzy!Hu&_nQ=<_zCO$Xo}79#a_&-uCU>1;YzT+5NgQwDeqttY$qT)OZVul>ZE}{AQFHQ#}^0TJ(xe>bT~B5-j;)a))-@!%ASb7&Gcb?$HMViGwTiLwxDpsCCjUG^QMRC^L>Am4=YT&W1p77t;)dB%Pul>2B+4hiMYx6EydlT{OByL#cS2O(+Kje~<JL*l^XYftpM8ejfSm#GgtE?6L%y(Klen@<9_myrWp+H_}1s9pb}3tB~~~e?z<a_0g=!qehfD5*`jI*+yV6*g-S=DI0N@0Yv*<{sv9X?73lIQtnIQf-eA+-Gqt<C$d@6OPu8<LdM8jw;9i^sgsYYH36JCEgscI0<{HM_8;U9z3!sbEdVdP&ifY6M}M-WH)V)5-9*)H!tIw~dQ>O|tZ!)|FK*8Zbx+Ym(tl_BdO@m%O-44L#H8=X5-Pa<<o+hwT375odt&^0$lw_AC^gPzi{13G@|~^LCaE++eY$MzhKc||XrPC3L^XLY$+abh7VX9o5`_8D-MY<Rc+L8LGNrJx7O^-~t1#hW=1B)JE0k`^V;Sj>JEXgSqNt0P1MK5gl(KUQs&zD%G+sv^Q0nPleUpZs#3soE6krzRlAic)uBfFdWf(yE@?!}nMBb-aMK5)>BDgc4NL&%-n>v{cwZfZJFZ9YD5G$@M9Pu!M9RoYri`jF(VV4(bPQXtloEb7`#v;ulwlOeflG_JjpzOQlY}~8PPi1jrNQP&bPVkrcmOrE(Oe*|?LBq&H;eubMfHj4Xe+??A+M|{V^@C0&)nNt}=%HOikuw&&G($s#*Z*nsL7^H2r6&Dm!UroVCdglfh)uMAX)rATZV`wd<E;dEO&OFoA6!EjWA?SWyMuCd2}UUAF(pZmT7}c|r%mFW*yLX}?NoEVV*-JyMfp5E=o+Y-WXHcI#L##8wCoVnECKQ~lm+E=45|+LG|FD%9d!RPs4pNCqeZAq`rTzNnMODDCr|VdK(xoB)X-Qe13UudVmvw$RmD=5?x#Rcs7-L<Lr?Y6d;TIRX<WQ(Rh7v>A3DInVfAH$YioBhSqfYk5-+DE-PeXvRV9l)4WYQ@wprr6p<QNtEQdY}HwXaL%GQ@5BBhj(=d`HKY-dYA-DAaSK#O7`%i%^?Q8mFm>l6de<WFNno|(xq@7ku#+{dJ=G5Z@_gA^}NB<A*&u!c_vy48kJzgS`vx3M7(dGzg7!xeI03MPgS&~*x3mMMP|lL-7P0R2{|Ihvl;6^$UZV_MZ}$787b4@$7AD<BavzGPmYm?S*rGC`$cU3iL^Tu@wP0RlZMOV5(iEv)Oqc>m-<-Q#oDt={@p<8b0C>foH3B%F&guRxK7Pp9S06Z0Iwk79P|3sAHr@WX+fqBqwO>_Syp&3gnUjYLM#A%VI5CV6Vfw!W=5sR;GrW#$CaV9=^#o;3iYmp@GQa!1z%#wwE;j~PIy*8?IT*`vYxI}w0fE!;m+B%H%PW*yZ#-&E1i?K2?88vj}ASPI5m%~-9iOVJq`r>pFeKGH^V4BRv_b?BPBD558iFB$?qi25)+(Q#0yhY>A2^mbCHh#N~E;uJ4EI#tAE7#N`8ri~xz78SQ*Ks;{qek$ONgKAN|gf7J)>BbLlWK(KH;mD2Aut{t>-6#XkVg1<swYlTB;-R8hMXlLsHTsb!)IfjzUIEj`5$QYXLVB-<l?bb@w+D&rJd+0PDPHg|!G2yPxrhB>{v=-;)c~2H1Rtp6TdFmh@;s7%98UKsf&k;hT-T@x#=jglxdV}so=3Q}i!J9^fG^tnGjLw+PwG;Y3S<W{Qgr#%jXNR)R_Lg==U)8~Ma3y!QD%+E<X!JoxD7UQ0el;;&}|b0loofba`~;a8?mmXvEQJ@1UTEkSJ^eR0Jrj`#K&RP@zhj9>H1K0MrBP1iH4RSMKw?3^suX#$yzcf0_PGy1JY5AELEk!(l_lcWnHYuA{L7O5hEM#ON2orDtIB*Us?=U=(H(Ffi*Y`2KWyoyf+8?a<<9h2Vcywq4vX41$l8dCQj%k6Rp`jW%EN>1|M8uq<c#*8LcEctTX>`7*KEcU*}0k*&RhuzlAPJjCxF)r}UR)RVch^sw(V9xrpk7yA1dA1L6`JldF9#11oiu0))qM`QDI3ryQND0RS!?JX;Xt=EwM})i`<?X2wNuheLf=<-Ga$R^3SVOq`#!1a}ra(EXk*PF@(+SB{;-!)EBtRdYvK<YQw=9LuGCr#H@@wFU=<>S70B51}?8AD3DzsZIyB39$#T!RbDwSHi$rDnJ{T>x;jQ=j6jfYjB{tbF_Ci#<LKX#v(28+8$Hk9^28wU`i*mTtROTs8~HolKD~o7utcrfcOeAuDNc>ty*fsGl;0HO5K`+6L*Zd5#Rus(l1OwBf;aySAcLviZxHK$sxSc0BNghaDwuy|0rpEdiGXdpJI-?sjJ)91<cjxCi>B!UREPk60VC3j2d&<B#O=mo(P=Ae9ep<FU6(*D^99K5Q9YpNin}*>Q+>p=NNg8Z59+gxGM3ZpQ4+RQu>Z^^%pbto|!%815BCIpB)IgSSPtl<M26c9ZciIV&#T$`|t_%^@f^M=h9e*I1e0gIK@{Tq<diYJL({^E`}q{htBE#Q#C9=ob|h|vhuP+uMo}uIg84K1;uykpb2TpWI#Kb_cJ@oKSo8ReNd%euX16SYJqt$yY-|@50e*xZ_2g<MPon0K1ww90F|*Xuqt2z!Bz?oZ#I($$X8Kqz`Bf$Sk+!cR^UM?5o?Uwx*7=?pt-8Nb$!-M^wAH{#jSRgD>tDsAeADxz1TO-Qqi>i-_Q#TXQAE-8t_&ZZp7HBfKn%A*Z%O>yFht43E3x-J%dg=2+CF?{Co?97<!+pu0zjZ?Tt|YcaCPA8css_4M+aB?|&PA!(ACBgyh(o#(%gLoUh=I16?3+twPEZ$CYos5!G5H$7z~&m5YJlj46%})7Hkc!od`$=uTmNl^QMGLW*O@ai~^Tp)gV*R>-BIBgi$y4*+MF!o+@|6y#FfXqqt=!LZknVb}7?yhy<;UEoZ0z_j&Pp3I)vVW6f&P-B<JOe3i(?ydt6QhZbOb5lKnYz${-tJ9&tHdQU%I5D=@2AGo44N;Qt21Cu}MVll!jbhQ07Rh7}oQWPc-?=(yU1=r@R0o@<QPP05&KlUjXCUh+Gp$*f&NXD0Gav%pva~lrB*2>hY?-gLfV9Ua@-dAHycngLmj6weI7oyhp8{1Lr!at4y5h7WO#9n*v4*#x-4HSu=pzUDuu8uvI0&AfV@5Ml#^day@$5ziyv+Go?+QP3kdq5jPHm}bH^V`}$@yTV7%vtX|Ba+}<GaKuWW8ODxJgD(YlUH%ufM{V7gIuHQS*HN&E*s}Kk6ZZV0)-Rjq5r}lm0rlQm{BlxF7P&ZdB5Aax}M<%mQ`=1S943ccM04-MY#^?#PP(5a#MlNTS_dD#&tlBj!3<sGKr0DOdzR$I5lV5~2fH!D}V05k(5gqeRMjH_onc1a4d&GdH?)KdaLQI7|1Dgg6yK#9!Dze4~SHO>7p2{Zzx0^4fjR*2ktbSO;{ZsZ36>F)&j5lg?XBSySaZzz@`<3EU0ZT*2I9o{esZd-$8w$_6E8NWpoT%5<i+pg@M&0><%4l>x<1Dz7|y^yuodtw^aNZdkf%f}aCUIKl40jPh$WYd}~Ss&VWw%pn^ZCX=H^tB*Z&ettWRShKcQA|X#JWh_N9<}bnVyQt|l2f<VI5LLVNP&;;`wu$EiiLLM`1Neaj`^(GVSyQ6ZJPQ4v;ws<QwYY(B=!B;qPS;9ubW(XcTAmWMX*1w~DTq1;=p;k3HfW5TH)OPFbN+U*vZ-sS@Fh3wo{_15uHMyG|6tjJ!!9KzQbwCkn`!CT(!HQ^Nz7G73)(#!q?h+bd-o?!bt~xZgob(kBXE>B*BUfa!e&)Df6%7=pAZKL<ps&>eH*Cr%!h05QmD+Pl#pGDp7h&AX20iv&kFP3vH3RLI7tqNouOi?m1rogai6aw-v4HCOj2q<Vf5$2DB6(KpiZUWu7-X7*J?Fnc{CAOuuOPpl^}<PClg49!IgyAVQ;}QX-f>7&lOMg9sp#;mZA_ey%=_GMRb^XSq$_(fJm7aY81S%;}9qiiI>s~6_82~wFUrD8z58A`yAz<;Phk=4b>Wf>EZ4K$1OHzMe|`za71<lg1=KjhB8{EhM!_#GZBKS2zoFmP!-+(`hx^up#-NL@$ku!VzB7^M=C~*kZOxm#Qz5&P!O3zRq~8v9crTdJa?*=Qjl@5a^Mmt5>$ThMuqxT)R`+P5^E(We^8YySGYnG9~hNup<-vx1&=&Es?7>>+_Pgz)P??%i>>lUw-G2&h`PT~nwuRqg90+(t~M#{+rEAu@C`CTe@uj|)027p4FXT(CB$+P3Pzww5#|geQcE-;woxQ5DOGc@W1HyCPB^j2-0E_sAwpU|$f+XZF~{KvJBPIc{e)XJP4y{7fGPuG@O+?M*UrZ>A%^*MKzp{S$uiW#?b!%cD900AsjG!8p18PIg#AUS|6T>o|7h`=tigmL6FcfOXvCar|20y5wjSIF_h*H>@<&-s>4H5wIb!t3<{`^>c<*m{5B*h3FCm&{)&X@J&pif1!;?_pILtt6oT!fa>o8H=7HUh6My<|i*m_-LRblxrRl^np2aR%|s&}Ro23mzooIQx_qBE*|r)@BQ)oPaw`ZE?3EQLG>ZUau3ij2NSpw6r!EVg&#EM_#^g5k)X3Ia$c_FT~K2ga$0<zD6`_8l{+0JJsm06@f|n*Vp4Hs|4RrxqB2KvHC^9eGTM3Im0$xGJ$Vs*%SRy|q238mGrlVk<iO=G%9omPJyUhDJt2aFD&+{?`?2G(ajc*4qPd+a4!%EM|mn1WjJwfU0{!DOnY`_g62kKE4t-*vwUO2tp%LgmH{zFFE3ojF85XoxQ$I&1MrrU^N934mc!`6bt-ukjus_**YnheOgvE9Os)-F~q?SO>;XmxYHfNz!>9E4B)`ky?mS38+?4!e0`=Ie=VCSGS5y`bc#fjzx^`M<2K<E0)FRNwn>azRvZ?N@d`wXqM_CpIEO0uyb%QrIH)U3GQ$Z%K3(QPus`<i#jzW>A}Q68KVvLWF*N*7Du+x6YwwUS=8Fj6^!O7o1p2WgsT^MBLxQ!(&{MTYc&ct#NK{p<pUvh!q4&EJi@gpTl-!qL*=wP5mC`?lqdK{WXD0Q-%w@{CC~hq4^rpvocSlFf0szl>kN&{hd_($TISHyp7O%o?HP5h8$=cJzbFc|~A<*zgiI9xFJY;WaWmjk6I7^!OSGcZvPRr23p8w~V$q;{E_?56GN|DykJS?u64tNg_Q<AW_e^B??_i3Qmg}3r*qOd*yR|36E2ROTiNg`UcMjCgS?fngl=e0Vw)qCXu7Y*;c@~bFqrQ^xWhzaooNnKVFM|4MsTWS!Xp;!BZN#qXzKF8@93z=y{JOL$n6zjkKEP|wLzee*hC=7f@G^yDCul#6lV_-S^zGLGfTlRT}F1Lmi+0qr#np|=_95833e!6sCaE8MSaHezJvX1ntCSd4;ox(hcnQqgE>XILf-_LGT_=Jnou3pOoG9zb7<79tSL|}bqxJ&sNzzq+bu0iVK^ifEhK-zbcOCKI#ovhHoAh(K8{Hmk9JT?mDIC;_t>&3>^Y_uIo7p%4Nc!}VIG5QK`XO?YaMh954x%dM>bW|&x+YL1J1RH{VjwID<`Ji=rlxt@eLIP%lw_~E6Z&FF#oFH{W`b?MV=Ge~kV50rGqMbo7FVxbvk}BOin^u+Na=~QCCE*Y<XEP{2DUePvYOg-B0m8U&5gwWeZ!=ZzhD#ZQZ;R`c@CE9=no~Xa{&Q32ZGD+f40P0bA)OgRRn~SOsQCTslVVn=6Fg>)`v}mbL2zbE=jkFJ{ZG#3JrkG+beV2*SBK>|nB1o2u;6maH}1qUUY(Bdu3s46hZmogRqC_W1F93&5CjH67`o3B&*___wP9FW?jk3us9|ziN;hf&Ru!Yr&Hvr$M0m*n3g9T5Sdo^NYSvw<8eyWu@kq_$zaWgNfhsY))_26S;|+zI@3kS9WsI9;F2bx0cy^p+2xWwhcQLFuI1@K~3Od}v{QRqu1C!aTpqC1Z8PpuHRYCFyAkG^6D8P>j3A0s7>tlzB#5x>c)BfDjeT436wn^-Go;gOUi*EZ9i9<;KXwcJe(p1w&at`D#v|lCKKQ4?(?JrI8g!6@3!)dvDW<PM~kr>ENrDH}jS_UelChfYTte+fj8cCua032KtydsItrr#D@=&#!7=qNox|6tOJoNkzh+0ZbD<!2_MShIB)Jk@^8>1E5gob5_HY9!(R!So&*FWl{h=X7EyXhzX_M^`Fr`<jPA<3O?I19BQS1hmHDSfm3!G~B8<ZjjuZrJ{|0Yx4o*<~|`36h?*3xRPl+*J5v+hn_BqmiK*un1<GY6?p&Fu-#~j*mj^2e^QI(Y7Y4^egvkNJ)u!{4);YGUv|o_InSDpX#GHNCZr{^$MIbjUKfJ!<~z{bbmYHnoN@2T<qMbk)fBF2Gq+-(w9+{ejR{qr&B;{|&;XbTa+xJ~#mRGHS8DNdN49b}bPg^g0!eA_NcT$xMfeD~g^fv^A9UU%bUPJ`vdmaMJd|-3+o#SIC5qogl=h<Fb>(7Qhpj{n$2T`9EFAy`>6g6KW)8R&9BnZ@Y7m7#|9c`tDQ6NrBA$!`V?;p&{#-C8!!}?hiTOe1vgk^qMJ{Cyx<Wykc${CI+;Dvmi%20jRa<^12LKGvop>-DA<M<1K-YIvd(9S9R9iUO;Z;a&M_=&hd^wN?VMIij#7}bmmXs9DDx@2e6eP{!(>AxMU(BKz>_81wvi#sRjFBekQ~P87-+oZ?J)J=9B>?9LSFbU6ct=z+Od3^*xU)!psY-0+Mpa1>7^#xVQa1<Nzza^Q5_-B|b371iGC^m82))~?q<S!7%|{|Qh_Om)E@BKjLu!Wf0>xAT&!zUBwhWu63zPQn1xbongD7xRyvGLBvrRZogtO)V0!L6j>aiW%O#tq4#EEWBP_tz%p-ODT*h5xVCH0j^goI!o>UH`Tb|{i!(m{m}A@+nO$&HywD+x@0kw7PJ_*u!Rs&SonXC+HI$H27e8rNCLvf7?nkuj}s)zPYQvTJehp>C|llAKb(H^+A6u>_fv2v16Mr%%%^c-1%nM^Q{>BGWPJktG}%G>qRcN(reb4Mi#0gl|?QnQ?E(BR}ib5AJ@WwO-jP$poPlJYT;(f}-zDtJe^So9!$utg%j7&+SvdnOT?}PqzR(NSZj`;gsOKZ#2?0!i^tGF1+cM6%#O7*YAQ9*(EWewj^idVY0w>0}tW20txulw~3&0GeMM@pqN^lkbiJ97Smi^oy-dy138*6k0Ox>waQ5NmpybG>4vXNwk?@vtze>P3cOiolC-I>m0fNHn~ZLw;XEHiv%UjIh$1`_U&>1cHt94hh2n7oGoQi#Ffk#7bBCcUZ%Zw5Xpfxu;IAYlQN$%&`B)@71cNZrJUUkfy5*T6045<i9H7<n15IdvbmIq0N&q2YnIX-b9Rn->pZGo30`&DMjZIO*h5aFY?9>1+Eqt1aznw2>!+<<40e(Bn8pK?%QR5XPSO~-vV$kFwxEv?+##~rEzm!lXn!|FCWuER4-BR5hIrrEy!S5NFKX)ZdM`#20k-7$ot|`r0A}IRCuKqV<M&?u-e2}cQ=7NuydCgNSSKE}_q#c?;1d_24bU7R!;>Ju~)EBi8M==Z$PEs4?D|@7UjVX|Aza*s6&K&5q%*q)Ut`FFO_$*fobzGWrQy1W@1baZc$SLQ5q({7cced7Zl$5quM1+c58<75;jY1{#&%vUq0#?fVNS1IUx6)4jFlO^HGiV}BZJ=R5@aX4hI*|~Wn6<VM`+z8tX#sZIXndGul(+-ba9lKi06oq8K5+bCv)_c>`Z%xY(2;vk3u?MdNp_H|LZXLRNB*%fi+^CEiCKuaYk+a@L<+SHxoDQ`=Jo~=+!G_PLFu?9zsGfgysYK6u)LxpXd)LAc#U&=?DF%^!Q5`u9oF~t6}9YgUI-L}L5c~FG%)hi4I(@ECq7^H%<&iw1mR`)9DB%eIms0t7l?J+dd{CuV~HBMlSEW8`H>qgE`FJ=afnwl!0Go_I@_R?8=f@yb4Dw{OQ!{zI9VxLbp)9fTV<YO%6%d|0o5?NFxb$iuGVRbp6gBciy_oLV8?*DGm_|{YM$Flej?rX^-NMD?bXLkCmnNlV9IR5;(Yk+^j9oZ&RJ31>qj5sdFTgyMZVJ~v%9lkcjvz?Ki;t}Dok*Wg++0i$q$uER|09ijzu&hRS-SSOI^!eR149x@`WDc`};G!5i{3fcu*3D>z17ys4+mk&j;Xgj|64Oz;YZu0MFO~RPm|@z&%%$jC5qT=3CJuH!VZw;XjnsP>xyzHCHK^ilFE}2p`*OX(x4<Klv~&`(-s6_{<GRgHQi1<_Sc0^$%Jd&)(bN^jbfTHs#JARcuofE1(q<tXun|CD@>9HiJXU69a@tPikcD0g?5~V+l$p;7=4O@2vi`(1tkNZr1Lo`jFsrwVwW9hck1m7v3Shxh*o5ucZVs&pfFv4~Y0U_1s}OUT~4Hu>T4SnSSLwJ1*>Maj38`Y)#fMu4tt82IEBhll|7`U^V|sD@;1!ud2*zGKe|_PYuAL+lj1?0MbV%5<fjgwd4FzF%l}b((ycZlW`zf9TX~IH}|2ayBeBwr*t+?JXTAyTii4nC!`08wPZwN=4w7)2O3Gr4C&C_JVyOjKZtN-eg4Noi%L#5H$CBwo-LqeWHGCjbl2B&RpWOuMi{4j`Lm`m@(8u9YIcZB%5S*+qTs>rAX5TC5zyK>6lF2)Sw#>OwZJ(2mB*@Whv|+aEGR&hibXSkexAeG)x8heBrpPt&G~n_`V2$CQo6;}7c8Z~!PC3-Lq;gL8F`yv88aLi7-S=WB^i6ve~IYYT#D$mx#u$_(4wLd;3**Q<}H>ap(7x3fMz+wNS>5tbWmd<h=N|vLLLlnx`cV+nCi5c=nYfeNbMv5*h;1mR5Lo{pi2L`ps}X;&3SaE3LEhAkZYZXKcK)7j#}Vm#ELZiw+L@iD8O30h2v1KFtD<0xKXuilg7<=y`(~7pUqIip9v-@QlmivaxGxm1DNwb5vu2mO)pZTvsoZ+WZXt3|6&5A4iAB~uFeAg6y!GBSbsd9W&LXO-NeF;U`WviMev>d+e<Phyr3|KX|Gi(2p1U;!%|A_5E_?j^;Dn83-zl8jkQS^VUI5kF?~j0w@xjfQeptocxCUaCSldf>M<cilpxy0_S8CUubL;p#hWlG8%oJ)Z*Np{gTt9P4;)@CwrN-3tx=rbRqxJ#El0?tn4cjsGHp6}R?$BKBkx|$zM$pqJA&<T=ItUaq~hSzl5h;c<KafeTrH-A{!iMou{q)?090yP0&{T6Rfh11l<`~B@5%IoD~pv%TWu43c6)4P5@>)eh9~9xNtYcl1bxtj!Ye)HKtD7iMd}9*RgZMj26}2&yA}D?r!|VOyn9g+kVidJ7hj1*th^t9zL;+jNZCPT_p8)NhTVIo9U;%4#90fP6X}RO?JtQkksd763`L<5kW5@-;q*xR`q<1uHVrLoWX-~+H(J;Th=q;P=}W*_jbvhA-ln&t6my}iB`vdFgy`8A@miGi!_WGa%VDoyVSe2p*q3CDB7Jyo5Bm|_`pHCY@Zo??@VB?!*k&vJbOgKkA;u9X97)$yGpEu!{X`Qk3_=uAKOx^{mHYw)WoTVU;%&OJ#C(xVcywgaYRMF9=upyw&c8e)w3yS0PNxwqiA}8zEn4S{+uSfjmXzPs`+$&X2qX!EH<W>~GLlJlRg8aq@H&nk_^{yfN=M^!(rD($Quv?yU+j$^`V$GT8tZ-*g`=Wgy7dn6F5@>kQG_kG$|xt$CsmAh(Jd@^U?FU0;x@1cUwvW>PeM@Q5gAMvSrJ^wP@(e$n;byRmYFRtU~p~@aL=CR_A09UACmn*Q1w4x0B;MFN{%)cftPuH2PxoDY4{F<l^Z5y!X2qd>veXB*|$AGYuqx{MFq7S>TC?G`-yb%rX7Q>oh+9%P%t*I)kulQ+jLc@1IA&}3zdvpbn#`P^s9o}DZ%-txF?xXC!?fjlBEs8@VwL+oYJ%66zsj$K(0KeY{Om^!j4J_JC11_RTv3@6YyHeUh~+e<YbKYEhPaNr?br&Vw%n)$6*el*+f87dDhARM+4uhgSv_wf12|JcC1aBD~Na_XhRVM@B#>{QtTw)MW=6{4|7KeE$i38Lunp#hN{W<Fr9f(oP_~=jRw-IEH>`NMX3)~fID3c`7u?o2ORytKTAs&nw&ymSG>#nkUd;TpEX*Md=5uMtw-f|iw$Z906<5zqoKs^BU#-p676MMOHdGjPyJSOghKq*i7HREX&2qF)LT1PPA1nxxPv3AZl6CPW^IHPA_VWlY@%xa#IJ(Q!y#iI@Btsq=<Vey7#Bo@B_L*}eTHR5wfm!pu%EhzL^bne@)|BMrb2=xVLFV^ozY59*F(xgGJ6WNLiwhJ<CsuF@@}<Tx<|MgfGyrt1j5&4ln@3WB62ahJUY>_P-kcJou9=V6np4ntlA9yU)EYdN)ur>+=auf04mLT>@H=)G(st^=N~2CkvvNLAVWd6CAm&4-0N%whS`p{V~$Y22S{q>qFpCx{a(|nSb+S&gqNf{l(=*;Qj^B)5kW1X8tcH4Qla=7w;zW}s`1s#XqIG{OGU5eJ4uW1D}H^5rJ3C~%R=@%ZZA94>`+ppw6U>l%Q9(msDyOs)h#+2LJQ45I|LG*Ao#C46Md7QE#=-%=3$=3acEosDmiOp5Ki>wib>HlDn}B~YMGh6HAS%opMl=MY1|QTfmwXX`-T;yjB6Q9ZR6f}EeE@iRth&VE#p~Zt$E91@M$X4+Bevsz98}_0KoEgFq)N2SzL~$%sFjJrl!<d9TQ8t6hTq2!orq!ytthIB_=n^p07tU$pG@c|KeQ*ruG_=!(RMwC;`EBYy)po=8&sg;jQ>#%am$&nqY37Q&H^GTF7t_t8jLHBYhVMAqtNH(ijv`&**X(ItqpY85g2^xZv~&`ZN_mV+lEP|GYW~9H~Y%m2C|~W1U?+)x<=^=rrdwUxN{Xj_3Nn{OJ#dD#=X!?%JnH`*DZLvGEJG+F8$B)yVasM`9*Bo>v9oP@No(&ZdoZAYsl=o+&>NVRofiZ`rFUXI8oeM@+X~-e9f2Z3pJ@X|Zgxu&R+UO?Rl(S;}UttUMs4DVAgy8RwK<TcuIh^$o+Old|q6+u*n@<tibs@eqd6iIU`^e-LK(HwY=lscn&ae+uM%gS(L24b7PeJ=$Z9!-3RL>B=OKR3MEYsDT)x)5Bh;neK@mRfMsM;H*-RQ7e77lr>9R7|yr8*o~}t0S4iFl*TP_mlAFp7{3&T^@hz@vkBq4oD+>_io#!Y>z=TtzfBtO6rLzjB!S9TXo4sZWwy9lK&%YR)PndtQEdgb10x`<l-b>>0T~R(I@q`rfSt@!bq>WD6_Di78!aYxTl06nQGyGtOj~5oFnH(qi|0_6Muo%KI!~LsPr^{7L%MHXfNg>8VBf?|I{B0)Tjjz<0d})K=If;Z05EG;#{6kIxbkz(7T{GYc`HQaJQ3(slCAaZs1!UjqJxl6)gJ6&v(U0laOjY>NRi-a1JtG4ma%Fq2}?BGP2ILk>{}|=%-}MB%>*4|-+ROS0>ME>6r@lMR@!;f=;g6|u}A1@_uQfJ-E@$0l%oAck~<m(uRy*Me9HVumYULp-i4h)JuC^nk8zX03avUb6!?}<QY2y{5X#i^)s7OprF<!d8=DIQEOHl~PMP8w|4YWf{h2X!Wmy#v>`7X~@N~n#C&JO8V6DMypNDqmBr%abt}UN#7eVuT-67Yx&Jh;Fq<uzdkOwHeWQ&(|UV|<nI11vyM5aEB9nHpezgBNA!{j@<8$!5mepZ^Pfg#ZYX=kJb6^IpvP6<fREjQq9wvd@wKE?1Fb>=lh^Jo;lou79AUzqzy)W@W<19~03`)U>yVu#5yYX#<HbpnKC6P6H>_!F%S!DKDuI&qEL8->MHwDfqRODs%@!yI(N@5)b1nUo(%g*sca22}RE2wqD#Q#HFZkz`rC2ppy{C0NbO#=3^EjcXowbkEWIs^xw0kk<>c4|qPL6n;DKDeE-#^$+VZTYIJqYD<z!jm|*}vHky8nx6l(JvT*BP6IN~|8{ZYvlx|0o4hJvl7ZR8i4{8a`ftSA(Nu6JQ6L+VCg))s`Qi!-^xOTx+3Mu~B4Ots?_XXJt~=AQK9algRDKqLD8$jA7LB+e+Mib%j3JUqk}{%s7ffEHo2V|m`!kZ(EmkV?`l@d7FwW8`Ir;Bl9SaM@+#4dj1I5m;;!+_$jfi!+4t%`qq5N%;?EAJcsBQzmwne-dhRg_lF9Z;9u}6_EMip}7B?{ywx9^PxOI$T-*a2U09RE-0yXB_M)M|Z5E85y(Dr0t@6mGcYu{!MdTUm}-q)yRol?<yFzUPUgdZ;5jY?@XrD50)A$vV878ML#Eto&CHvBeHBso$3k6KcTe-!kw#@`A8#F-U}#$|=1y^@h-xWWAga8>KHSYWFgR^{<SRLGyE5?3Gk1=`J~m*=h|wxdl#U?JU;$E?7W6C;#5Tgb*AFVUY!9C(#oX5U!Hs9|a&ju$C26+_ccpQ2)84`>R_QC+wTGbk{T>Pd3R>>;o0IO8=-tgmNL#`GD(rA)Q04-@}CQHhJ^uWZR#wCy9JlHa!FFqq$g*7E!MBMSFtc7l=WW;E8<U;j+6;_(?z6z#X`a;@VxS@T7lg&nDYtC-L~w;r)PE6<sxVVn9lVN;<(cC;{RNsSZ1QgDRmqau8Wc_@QOR^Wh!E`e&Vk9q1e-s+$S_*L6qxX9903HSoYp2&eX<U9pK^JfwG%Z+DCS0ijIvs_@4O*)RW_X;sc9RKFnub?{Jn5*f@(xLx_1wU)n+!ifB3p$VFMeii{V5QRJ@i!-l4LS&PhsgU5g5GZCz`@xT!Us?zPmWUjfK&W7p;*{`W;u4125Ibx1>AAX%{4wHKKk;6mY(K^rF0>c?*ME=@*l2&T^f8;aX&eW_&sKuL7!6@qqK+Y`Eej6_5Yh)$w?rqHt|_{uLV-436N2@^p)UMAa6ZnZ?79KapeOU$Jzq7X_jwF=!w5`^#xeZC;L>wBz|+scpalHm<Y*Gg4RAP?Lw!2`GeEn`q~>vw_0O;(XVQfMjNMg>hSF-28lf{A$%EEG3De5P6d6Zy;Zm<ptJjjGl38LQQvQbQq){oWTZ=Q%UVrVd+HayoF}oa2K)$jEkSYzZeb!#QTmAJFU6zCjvb<1D3JYhV9ZxF4i&L5=`ew<8y^ota>v#N)(C_DJRKkUY{5Q}af`rvBN@{HQu<)EC^8mZFNc!-t|0{X#E6pO`>g|*~hOdglcf58-V*Rg*6^M<<qiM~OjP%27vTwwrpgL;rJMsNW)I2_L;8P=j9rV=@j?zf`!x9Iq$*x>t3CmAi%Q0A#28AsxZJsnva#;}W(;VhDy5|FoA=8i6b6gry33Aq4e$4UA2yY(|xfUlpx*^kH;m3Fakq>(ug~DAakxPG>Tt#s#G7aKG3JNEY+auT!PcxVwdJp8DoFuCS=N0lec{pqvM>)Q?2bRZ~iNDG5?+z77>`H_W)<UpEi%}PlgBU{kxN??BhwxG3^6uz6JQ;o8PmS7YH~M{G(gTZK{>a|xu7pAY^H|Kh3w#asS&;hnB0aP+(;9Q5=O~km13C2F>Rm(#96bWn`LYRdGxc<Wo<ThVlaogvsz{8g!KHEy>oS%%#{A*iW`Ox-jz7`iQEvWJifj}^$jF1EyY=t`<>t#O=)w4G>c|yLU5~PHFqJ~GCQcM$co<1y`O*!9SJ1TdfbQ{v*cF&v(})gzkx^H@C<-<@vrvZAhReV=*&(B@HhSv)HnfH(n6oN;>VJ#20G{Uhv`tc^cUkRn8$kSKor4-WT3eIkn0p=8UF&Q3*5D&*&+=^^GJcnCJMk<Fqf5uX)N%4ks;GiS+|B{kAXVn(;%Bpvj4Q*8&?rpy8PR?PKYD3|hvabvfU?YkECyg8btsEUwsiDY_$FVfBs#Vd+Cu0c9jmJL>k)-g+&ej(s<z_3ME7W$KE)mfQ&nVE2S64G$1T@cHo&*2_rDW^hIffzz%F7Eko$IP#1H{fU#uyW)K)H?N5#x;2q^&%AZ6UI4%8mjw2T?lJ24nhuaH!X{}t~&@is%?S^(-5>>dmlmL)|Y0ov2{u?6`(S!8mJus;DudIqt@*T8uwIajkB<Pu8J2+ze^-Zfo0W`C6MBge%}Z^+%pJC7Hv0d8rGn=>*4C{B?v=;FF0tZ1}bFXCZTuxNrRteEYJ;hw<8Jt53Xb6_2(e3Qc^d|DjBh~Bh}tuAEqR2xSrbS2dK`oX$SnXb}r-bM(h&9q3AGo(N9{}(6TU7mJZ@iq^fH1H-djk~E`4Thphse1_7=&)H@`R_RsyRkQ;{~-C#zN<VpjYw-qAzm5>ie<Hsuis2$xn9-5uaLWHG9Exw;@FjC%3mXiBTHlPq|K?`nsmFofk(Nk|K@Q$E6V)j&t6+%wSk7Q;u#lXuMqOkn+Og}XxGXa=VhKf>&jbuz;DkK4BIo93$@6L6J6b%Gj!<nkjDiMxlxYb#Vr176r3XB@2NYqLd#Tv<=74X$AP9C$mq!(3<Gjr_HrFMsK=of10ng3z@4l*bAKpF@6-ZJJf(HscBC#?)g^?QL)VRiAQu=-Dbt&{Cv@Dvc`r>a@yFOYCc1Iki%dc^F&j88`jf;i9OanwkRy&H8%RI{oH-g4Im|Uhee5P~Q{Xl)`YSDPpiA-^ir1ah>J<@@8*T@IwTBN!>0p0kR$;Zr4A4ZyV<}(J{&0i-2g<8XDhmGsRXbtx+rxqaML^Z*k))T8zs$jCrp(SJ{aiY3oaTXt{XskXJnS>($E85oYdx$+z?ihxT|pq*jhy-L!qM$b;-WaHc(;PQ@dx-h62YMco`kp_hVcXKYtovj9vRMGSaJ;2n!_LkklJDP5XN`sqV%;{JWG(pqf%_PsrEKt8j<KsN|d?b2>Z@FIa@)40{4KnBFB+CDb&-7J3bX&0#b%`vA$4T9TzU_V0!D!el1(c(P+kR%~rR%Tf4zJ?L)qgDqW32ypaMBfO8n^RHhC#WAWh}6UjO@UWc*75uH^W(cZ^<jf)kpGB@pNAmdTGF~n>z99eZdXicbH$TAjWFI*{wK#4JgG_jfJYv;M5KPj&3AYq{y@rB?s71cXKPkXC@ph7EK3D6zy@mhF_OL7hH&BmzZ{iP{aG{`)PxWUVf;3&#HL2V@S${PqA4Zs;$^TE~nDW$}ucn<>^HI_V;S*qrPJh;#WC@MYeru_Y6W>*F~*<hf{nvXIWU7$<(kuU}u1yS~0W5cw<GTF$4pcU)q03FC`1a9yz?l)zDIdH&lPj&mSMIji24jH^VIfy}6V-{0kFz#^o&au09=mbOAu-t>M`m=|C9*qc?b#B(F^8=At$I?cdRHvcsVgqmks_2|cC#>AAQd8Nj?yt*#8^(m_v$y+P!Ac!qgT~trAUXFBl|lK2tCOhwqK@6LQysH<T@<pe0LGAYdv`5e+}ByD#TN@aRTxo}15T_7Lk?8xF{(u(n{8Rng~kb=Hwi|<r9;z9tOj{rT@h8i7(Eh0NT?(~DQKUfCtogZt(Ci2)Jn22h`GLv{NT?GXgL)+_Unllb7<QC$!@})TtVN>v_T38gk+=)gY({X?FPWZQM`nU)$nJTWdN<(5Uqf;VmAdL=I#j%hqNJ?G=T*R3FZJ_+wheF)CjI}oOZ-F{J{xGO{75b<}X=%s$1Px-0NbYw$sfoJOr^)H<(`!zvg(%YZbl47?#94VkIw_XxRpPGrOi-o*zvs%r8@^d1_P^Ng;fNH`f~*T%kqqcC!kJ&r7w9?b}=$Uu|nAXY<w)6mu=Nq!XsmvK|WBot)!ZkR_(3baP1LyhHN{oO$i0DUcU-AYA(KpDw?CCY{5p?`Y_DPXqR3UqmB5Px3n47$#H}3|LqY3*`mYcTZPp)kT*XO%AdxF09_2p1&i6WmR!Pm>td#mkP%74Iyh98amwA7fZq~jh{&zuS<Hh1H?!Mp!er*{Tn`zSLPkThQO2fKh}T3@_domdp+qD)sR!0iKS8}XMD)FUK&{Dfi=^Zk1gVHp<k`0!g|*rr0X_&P(FnHb2tgim@G6nK5z)nfUJCM@YZs>@Jm7zF3zR}W>z}D4iQ-lX&D}5*y`rU0imD=Gs=~U9P~agaz9A62^wqaaEGhNRlHz8p8F1`YFFAA6|CZOMG4aCDz2K$6;Yd$i2G=JXn0qR+=Xt-wrrN3PzPo+OD$&5x`J^qH|tEE(V}YqP1hBZ=mP1g@}7pU0x7)_q<kmv`P6nA7rp#x|Chhzd51rk&hcN?Z{8E`0-Rsg^E5)JQpQSOt_|U)f`a))m}FrxaAn1z{{pO+_<1#v$;lx<52yvl@~4nm`SO%;`I>2$*byUNiRx==>{g3KRRJxS-Wai<Ey-(2<4?`&u}B?bqES|KTm81l(X|Ha&t^?Da!xu){TtA)@{4BsXO|cxqrksEG#LCAh{};+e?l6DmlJWdii;!DhY8Mq_(lMJ=mzMNkvK4+BLH%jwgL;%WGjG!pTML%WvKpl`AUvYi3$;w&U|YxFw%Gr4)U;4d86E{{p9V7Jf{$x7Kp3eqcr_G#it`c?uoN&+Rk38N+9TQ0y3$>34?&~6)^?~bPr_{<Y+v{o?E=fu|;+grPv)2$>&|Vl;v<b+}O#Mxn9Z?FRuJ88EafNsHc)z!UO=hS0dKQJY}lj!$%6IB%-hR=6g&6UB5)GV})^wWEw`LBptEfjjWKnQL)z1%fw*!rH27F9L0qf>{PW%gd|@l$hpRk?{nJVA$fvf50jHbJ&Zbi6*$!4m8T8Xbw^)_^)QNro+dKPIkur^y>)`l<E5n1#Ed0UiPcV9Zsf(6S;4s{si0^8Ml##v{RV>7np`2OhGO<hOcS^O6?j!4Kn3~EzTz4MIKM@n)l7-_5RlAf1MRO5vCN$<Vd*SB*YY;5Bh*pb4%^;Y2R1Hm>xMibx1GpJF~}vP%9FO$6>W8(s+NvY_or$`(o~5frvy#kB5EVhC_T?3dvN!Y=4xYS4MnP7U!p%e*~9&^hxVXhP)LLE0NNu3ogJwh;;@5^fPSb-$zRPhul}LB5dDfF>?`XuJX#-LA^ZZv5QIBa=zJ_;P^?{!`uUJ*-Z|BB+>46fvj30r^YNsW*lU1M1`y)#!OUq>&0!jP!ppqchh>~4J9JYn6J~r@H!0aB@agSi!(KQXE~?knE;4HE_?k6Z$h{Fi!A(RA6I~CAf^{*8=wTzL;``8q&i8RT#||h+-e!i`C_s}N4x7faZJ=>_bvWr)A<QbMAOBqcQY%%*$+@Kx8Wg$_%$kx;Z><nFoVzwd`wg6~e}Di7fbT3|AATKIEW)}i98;e-1DR>EuL|TcgQ!K5?fRf|$g#V)U$}0V8Ij#(OVpS7P70i7deo9zKukvzk*H<bc+TcQ>CyTtI_@n7Vs^>1SDD5B6n}oWz$IkGtAa6PQ-^qRgP;JsI@2EsA3X>0-8ngDG`O;Fhyy*&jb=mca_TyBUg40o5EXNAYlfpme7nD%-m_D?OsSc3KPe|g)m$e4l)%^DJnynKgQS2({$Mg!s`mnXZH`A%++DuIY`+rH$dkYVf8MLPmv#HEhxX~!?n9*Ze{60M@ecOsN0os{S=imvB78K>xqt@weSS5PV~UG`+u_@(@rbh<54uXoq58qEgzV{q4V496bPr&qp5|7{)u@fO(&fRp+JrLbXku%=)9%h5T=(PJZ3!uukoJcL`6?3>_hH@a`s8k3B-K@N@S9jOI^5z=HC0lY;}}cFb34tN`5&JThii>>gY^V*Xm!8^t}tA_#7toz9o29*xox=J6B<+c5iPc+?*_RB^3|M`DrWt-jH$t19KxlxQ*GV<cv1q#xe6vyd7oCWE#=Q%q&h~lyZg)J_U`$%O=h91ameH#Sc4KdaI}Oz^D9qS4{8wIPtO+Q^VlOP7U;oLjU7zQBv(Y=xgQeFSOo%`h3DMaBsL_MMAEKMDhJM^U_0}Onj_<!zcm4#uz|590IdIWOb!zEHhGk<WMqB5in$r;KHsGn!I1e?DlurmfIZP49z-F58g)jq*R>r(fLG)A;qaXfWCOR@R{0WOdfCUjBkYXF2ok#@X*!jH$E~9{-J($rI|zA5iM2ur45GzZ5Cx0aLaR{h5i2GuYDUshiB*PqueQs)3bWTzv8V)lT^Afr+t$mhS)zi;vzk&l)tL~55#D3J`&&lyv<$fsHt>DrSz6)Xm*JQysRtA(CbJ<7`>hcpCJInr*3_m|QLCHtKyfw1(aKW;W9}^2`3(8~FY<x7(@r*@wD?*ISDwFt@iTx#3|FvExx2LE+fD}Whkb4<0LH!S>1%hIR~IJXQJhjnfiI?=+i42AKmiyZOrW$9*vQYwJ`yR36b(%kI?8ajh0~#kCT?6t@HBZk@xoRrn4UpwilN3vf!NEYQ*BKfE5+K#M;aSez~ZBlXyTUtm*gM8Jaae=8~P-E*a?B>y6`scUd<(>+qYD(9DFY!k2xrgPRER#D+&tzM`GxswV<E)js~nT6`)dz<$6Iz0Jzsg^FD^?r(Km^a0E7L-DeALp9DR|CUSqF<!Q9Iy`7JIkLvMX+~otDW>p*E@&qx3hI6wAMI<eD5pPBDpG?5_I*3p<aI(%nPTmZ3ceemJjPg7EAtsd)*pKL&X8w;ZiZm{3>?9Cc{AjJ8F^-Xn6@EkY%iQa&#@B5&jxBbyeGfQP-%(L&s##xH+El`x3S%tc!!#c%On+2KXL2_KJ2Nr3N~bJ2ZPcKg;Fmx{LqK_T4)$iXk`rE5r+g3CKVF}A(-)ze<cvH50>jbW3I4fxqk0ImZVhqd_i)aw<JWrqvbDT$CL}Wxiv3&3*i@%we&6uGuA8NUBwRhvz#*V~^|SxdJEsVYQe2J@E&qi82U*zQvQRjycqBZ;@)g2q^aa!F<#rhy%FI=Wh_Wy^!2sKXGWg5a;{Ib=!G45W4HCjsX{BIk&YsC2XMk}US&x@T^&#49^l=^AIzm1hc$^y3(FMAY<*HJ;NQu{;5aoCa3W%OA>gy;%X98tn&36bx%-cTW$5@uGlh(d6uUbbdZu%aaa1O1Zp229#0i+0=c~3q}?|TjSPtsx|TNhdAzVx;obwt2EMT$J$L^0CukRH|~Y;HkQQT7!4j=887YMGdS%T9h-yIZ4B_K-l>O@zXjw=i$VCT6+Z5=*k&)p8tyv7aV<rXKX<8K{EX)6y2KkRN5jNhlkR$cVNKfqLmc2}OiH<38gqrNok}OaCyhgjK0&ql_#DZ(g-VsU>mYoR1ZWXL$;tI@@o!_mI{}TovzLS~~#eJFg{Qq8N%!nMGBOAck!TTp6?Db`rI4`v*PY!LOFRUr)e4J^SH5^fgOKXAgr4M^$2<1!Ps)h*s;e4xICanba;vv<7d}=07){I0B8VX&=XczSdO)=$nI0;|a4?A>#qeVO^zKi-IzpCi_yjh=T@`H8Ak3m9C_b)i*B)HT5y=fzltn2T0XRHbD}rET?#EWi_N_1H&^q+ce0^G}_#aOzLf1+S2uZk#QN6YnIFw9}`k{N2kAg6ngnQm2spQfZhlH7{nHBa$F`_6A-b~^9ny(6;SC)UeA6)>N*iQ4{^1(soIG5FcBe-UAN&i(h}qDtrW4-pMdt??*9s65%;y;AGp+6p0FtHkwUs>NiA%;0E8hvhmM=RZ$l-<IXbZc`;HxM8sGveP73W)ZWjTE`Jb9zP*+aBq3Ht-XV~KN#Q2<{KBP5-VOej~;83RB^?OVoC<zcqg8b<~NWX%7-P6`jNNLS94L_9bE-fx8r;7ei?H;IPcXk>#W;CQXl9|MTV3m56O-;^63&fLJw*rKFKgKkMMl`beS{4a85T!JqpA2cm#&dSWoK%I+I8{NUA+04O{ixfP{rG&C!oF0GY@>b@(Sf+hx+eFEM-%tNK)z!`QTbvNiO?EWMq+I=90Y5aXcPkY4QRcfhg|1qYNsI`=VLJ>Zo09=+Vj<al+#GM@69B2WA&!Q-K0kMa?g19Nal&BwYM{hV~`>eZxllCBJ-R+0p%^B9ya7AZit+}cG$#c9kLR$rij?jo7$59drve$2(WfOy#MDp(o&++!UZUcuDXc8EjD3N1uHz{NK3_yn3gQSq0@9YIx@WboBYf*<McD?i4C@!rXU2WXn^d368U40B(uQacpK%wc8?Ww<l(qgZIEN)+uU~Y^a~Ht*MJD&J}k-14q@3QBPPlFA%qk`UM5d<7e1}puR|e)=^oz+_0p-e5=ORU_0rw2fuDCU2>jb9JadRv&#4zGWUIUeoj!;(KkEi7;n~lqe{n0$Rejb#$JIS`k_wIk3ABI)V+%{ev>gW&AyHjm1l@!r7N7y9fLB$<EA!?%liwUT9w<5CKz@n>$&G>^;sqw|5-0M0Y)*nS!*~;^3P7C8JoT&zq!mtT_htnCV_ASOLXj8a&RY7ZJ$YiRwF@5Dy<OdQ5i=rWFv1MdoTm=+BB+!|c3>fm(na)jtwE(Gz6d`5$0<T=tJZ6D()@DU8G#u~0$<ziKQL0}CF7JKb=c1Z4h=whx+u@NTVbe_&Awl}!l>->t}#TGnfo;$W0xn~MG|H6!hNFTT$V_m>2fZkCn{rVd`eR)Wk2?|t;U(}{_~tjO85_C!@db94K(KiS`E1`Lf}rOrVVfz#yOCmcH}{x<Qom~tmMb4>?-c-cggPSJ)b!`d$I#m!aof<+HgG~A~$W?8Hv3UA&uY!z!+mpFz*HL0`>y<0#N#7&4&8uXMzI8g(OW8C;hc={mnslF2)TC+s!p8-MfE}nH{{pb(AqWMEAyS@|MY@RUUSO$7hMoHIo(TvRR_H=58+?UVM<^+@X1;pM~O*Vu6$IC@qxtj<J3Gifry+X`eKVZ}OOf3{ontTR%IcNmyyv8aQ_Ue|*@HeY3dN+#+Qn9VV5B6^rcuiA6U4#@=(Nxcet#e`EM=iSHaJ?-id=+Bewz-rkGt-A(C9l$Oe*p)LN+Ve-74Q{JQ^9bUt;NXO#4XKwC!^Y=PVDnE&p=J4Ko%ZpJ)7bi`|*N?y1TPAT58(KH-2Agy8zw#&*>Hp6gWfCp%J*POt7bmaXMR(>aGMOGRYPz|el~>t`V{9vver;+hOeU4Z3WE876^W*#+EQB_H2_xM?n3&IiCVNX()b#TnyOAyW2(E@pcc2uHC4LcG(9&;r+tnUk=SVL7f<`TA#=+aoOY7CpqV=}mko%hK{6KPuM8&1m<{{=k$4P3<D$U?*-WW(nia2U&5NZH8<aDOiHa|Rh&WKwX<@O)6yY&h0S3?j+U6Y{RHe;xf?TvIN%Ly+2#baB8DXJcUDn&&WMIU(c`dReT{g3ev5J9_B%LHC0g0-HwA+|9Vy=t@E9BOCNIV!kJXUqvZbVQ}cyD8aQ5w~PE)B^=JH`MR0H!|72vS}Okob%gLRTlL>1>H*3I8bC3VhpdJ~<}GN-;{0r2(M81{N5mF&$veJnVE{92kD9n3W{V+}OZwP{3&AVUzY-QGgCbg{3i05^gD735n$aK`nACH^La@KKFC7NFOqGrIt1*NW0SO3Kgs(njo5hRm?Rdc22-ifip!mW12vuBjW`sBYP53f9`<sl0g-UTGh=&wI`iJXnt&_*1F-4N*i11HM^xTPLs-7tTx1;Yrz?sqPeRRqy-InuvDVW#k&fOh-J*v=H}uz)Xhp_bxfFc!AuL&V##;|vW<^9Ka^tynu>~Qf<(qJEi`L#Bc`dN-q-^NR3j5{IGoMK0>k0B$CYf+T3fI;KhD647ta|tWZw<4h_;)+id3L|^VpeB#+`GCv&%r;L`kMV!nz86kOXyM%uKLqn(o~*>WlTgsD6Thfk7?DUgkm-EH8#B;fs~1@Q@Cv7$gy85*_n+m;wpx@u*I^aigquJLmC4m<oqFYK|!Np;&iotYU7|^lV3~Fcu{l!`NUVk9Br=!hoEcObqwl_!>*a2idf~SwD-5CeoOSvNe9Tz<5op2Ag=^@u7ET(&h}BY9&kVQ2HM0RYCnksZMV>9!OU!i0bIIl};av(p7={homQJG4*NYm2Rp^J+jA|p);K(SW%h|q!iVwnRCxlHmg8wDr%~rw<`C3p~0m*D7Mk1vsxT8)--p%zOIOY%E+Y+E00ZvTac&JKfBd<t*VNW<x|zI_EbhBS?WvQGcqKqA(bl2nAT@*Je&s}3azesOkikE$|M~VQjlpsI}&M+Y*f_*!r`z64-yeBC^TG9Xkg9F&sl$Gzy}%gGiC|h%otb>z|r;;13)_;Xx5s&sc8@p4}t0X<BlE0_aLa%*(a)LbnUD)ou?7*zyG(y#MB&_j3VsVn^!`o7wTK56@6ruO)^m$K@mwUVT;ebZtk_XK<fYQwh*AxSuooi>1U@uy~j+ViPR|z+P7yEMbAx_BZVR;iaZ`jGcrdeNa##6nv@0W;NTEnL+w$jBb(GJgWR4v)-0(9SL=$=1A-5FRrQ=^II3<^3m|sU)hXKLi^Gh(0WhbF$#iM0HGht2Y<6kZQFBn=0s%w~YJ6ePyA0>TktJ{uGO*xOMAJrs&1RZV`;S-!WC3Xs?9w=}wViWDcxYG_FvsCE&}i5&0CSLGu%S3OOoz=60D7w^K=iyl4h+gj;6Q`Ig<`3!ax!Lzg;v^4>Bo>!3)p5eOJy<;!{~CQk!To929rkuV)j^~nIyKtV0g{QDkm#;*Bu;ddg#~<5orSsSm^@`Scw4*aNvN3xs-`CClRC>VIMjwh5&F>Iwpq*^Y>%S>%<s8sz!|ZGw0i~^k7D?eZ#`aI#;lO2DG_92}Hy|(JhHch3)MXI{^#2x?06p7~HUTf;*-iy7y4MpY#<HStTk652_D87~5;~2cGR{toA1+9)q$<;V91JFnFxVZsxBdE=KAiQVv<YuorS`G#+nkN)W|bj7_z+DU6Q~7I8$zu@!figFjnMfJ`iki3M3-)vDsP?k3IwCPLOJiRu?e0unMIF##fhD~XATZC_Adoz6<HR^<!RDP6wc;RtA;lzR-aj9emlF=yFsO-Rk#0>cH;5w+*h;nDF+w$@U#wrb2RK63?Npgq52ivcqDtfP@JB0F<Z8|Yh%PnG0#|2a8P9t^W>r#7qZNHW7qJ`Fb4tcHT@dK5Tgh{8b8dB;u>5ucd2-|2Lox#lFD@1GjkKRzb*ER*-OJeWu@Cj?at%1naQi`Dp~$erA5HXdy*LG-sVgx%1+<Lk%FuQ_w|jk5nS%lM#s?!kBG+>5YZLzdj4QXSL6!~`K`-)5C&N!E#o)W@to+Uxt)$ImBf+;+(kA~?rwnL|WW+xZ(m^q2e3T~w)sAQHg{9-vMEO<1%O8!4m<I1f6I2jr^}fPf?gAmS1sNz(*GC8eOb%#qGMml4$vrPau#f|{90>8hla)QMcG$>53b*kYI?7o956Pas+kWMKE<VZuQ)Jvc14r)w_~j4-2gMF?V-$;0{Za3*x=%Vk~E9mu}7v2$ZplXYMvAu%!0)ESxBV&mfJSk|K!6tiP8kqUEaEKM&g*KAWuw_CL|y1hInNT}NP)Ev3`==A#dPQv%H{ogI<y}3cx*35&Cy+uuv&Ob5?A5+5~7K-4e**+J@NIL@k#0YS(2L%!^OFy6K!?D^Jb$!w`W7vdF45ACA0783Ao3mr;aa*&ux9?i?-S2OoN5|S)n$I8^s+%v3NA**)u%m=8x_<4^`AO*hvAa2b*DT|U-JWZ9$^6YZhwR*a<HwHSvwJT#7@G%$4*T=h?=}DC9`fUU=6~`XzjoQr$>)E5`O!VP2mO7&bjgk1w&bu~dsIYz(ZLu$zGlb$?k|^L?2oYZ%jeeao!>q7bJ?<ejNZ{f_zynG{kS=n-A+pG_P9wB^k+_zF0ym4+xvaX?)MHp3E?}361L|S`@txi!xtq#$C24NZpe(`b0^(%P{wcV$=1>va+ET%uS*dv9ent_5`}-1{$9pr-VyQWJ}!h#a(n+MrNigILHQ5cx0es{a@ib%<{n1}J;r6&%*-p_nY}gErsg9)$VdLW*DX45{3M2gJGG%6PZWwILS;R8z|i5K!+~T$AygKFX{Ty1jzl^$fI!LT0`iZK<q+v$*ysc_+#i7p;ZY!gc`{Q21sTt1K;b@d)u?p3h=M|0+!)_S$;3qIXUzwW2CPE%HD(^wg$b>XViqN_bUlNj*Gnh5ANx^ZCd{Hxjz}j63<5%fb=Qw|UBk+gc%gfSt#98ObNts@#5sFjVbTtodB*O6TCZg@k!zlmeXt!4Vq7O@gvvsw#MOpLlaq=7+OtCds@1*s@8|B=;oF3-*1sh)<EqUB5Hn=k1Qo=>XNu(G$ML=1N#xj|i}BwZr1J`FimZ5aaEIxt+EDjDc@@{(yOBuUt14|vgKHPvAxXJ~XoFY`u^7Vik)cS7)2+!JPw7eHZBxCgZ8K|eGvie4`?`8pO;DWWk9w7KvJlCt37^&ZEUfk6m;g|LtO*i@tO2$kBIW$Qdr^31hucp3pawx4&R#eiPJ_t&!m@A|S!iSu2q_~}=sY}I>{+Y<X>2eao-=-J0eg6`K}M~`kzmorX5*P?8#nKCcRHO8s-q)PrX16UWM4VtRj`o&&1sIPdtktb%o(e>s8m?_F#-UBpa8>A0303?38e98FcQhqFi+$?^g&3~$&N*7(K<*LLn;V{7-0k&0}Oxw0Y;M~0Lp4#8Sz+jr=LYiW9)~Qfrc*1^8CLV;N^HGcWFX9bCndAZU4pv+P~%7>0=KCO4++d2U#wF4DG!Pr>y9|ZuyA28N(KofFQD=5qH^dl;x}7ia3Z_xz73cjsnplFm;@)^s4bF*W^u-fN5&^2%wgW>FPIe*R#;52Ekj_KY?I~2ebQCxGPHw`B@oJj@KL*AwjPxUdkII?zBD$ctbfi9t;<7sA9KwbUE)Kd4UBd0)jRk^-g(^YeJr;la<sfuJrztPzd1TU#trx()z1o#2uk#G6`%<iLs3(=e$C#FA2`@_q7?UY;s%D;wI3Y7WAIpg8>4S$wEjN!m}wUXp1Nr=Xj;T6dbB8KbI`&)_kDW_K`VAVH?FbB7?Tt|E};|`#*nIjK{X~(q0nx25nb@`4uj-Z|k0$F@;`mdd&{h>U4alaC(t61NrIm1R_AlY>H99{Hsy7Qa5CpNBHh?8jFaS#;?Y>vKlY_4Z5Tm@EMa&Q%FveEkCSw+ornUS$KVlX++x$VK`o~C&>P*6O$7$F6qr#cIW+;iG|MVoCe;CKA%k5`H7i)MzZsI>euVC9{Fz|iHoH0x`FBqg^~9V4+29mnIm4hA{WC5*%v~1^>rZl5{9ITBX&mrgGTnE?VxC5F-)Qvvr?>L1MEn(2`YSqEdOhN0m};f4~mi&HT^VbB-XvvbAPySWGFKX#^U!lg+5RJKz>hS<oXH?RiQ-Xpap@5l5t+@rJsdkC-kVd``6;Pfi)_TTrbe9P^s)l*RHEQYl*9jG0J#MU1eKpD1vEFLjWWETCcF0s1fhUU(A79ElDkUBl&s&?q$_fQv1-=i#cBODkdZWiv%UNZ|x*0W|gx_u8U}Od0K873vcFEH!m4leh<$)iFFrktlj$})t)eLhWaDO%_a*Ki71(bexk-!o-p`PTLf@;@dBZrE6dl5sqo)QNVN4^@z`EHeT#N1R0+L470M#SVC*+iS}HRhqqTfJeZXU76aas!a{KKwML-zqfN4uPCYq1sZM)6R$zvoh!!C$WLKaQ}+*w~Raas%_YbT*_k`Cohv|<3~!6B=*!IybL&xIygKfNN>?OTEl6ZtCgEfWf+KVAI>BJ{h!^@4-IDuBco1H|U3h=~FPdi~as$R;S7%*D)%=#ExJkA+%_uZ0-joxy_WoY?}@+Fcx1ygAcSV4^A)Y=t8MzQL{ifWnsLn=Q=mUB)e$sfbrF4@*nxL&5~Sd|~IDI_=kM3V4AFTkz#MQVBsejYxXsS?86h+d&d&gIh!-AwY;;>nVyFk879^ud)`g!3e%MP0_4h%UK_?&A_h7EPWg{0+?$ssF7mc#D?Km3CtXCly&^rPeW%(;mT~GZl=6qN!W$re1$|y6#67{nENcEXvYY`MSMJ#{reea=r8Xc&vTf3FR+!P9$KL>&GYXdbr|Lq>%%kT@NP_;CQ}5Qz)UHlM>gI&I-lk_4qfWCh7=Ylvh_F5FI;{D5Ulk|PLcuz-r<>w5v{+t9fF_aP7)OcN_AB~5ChblYXuqtjPfY}rk4Hd8flsYwhu1yVq_<2#`e|gYVHv7`=}4C9d{K#oFq3OR5L$9*gpp`1ZrdFq6&mxK23?YAy|7??Ml{}qqm!M&y)&?4w!)1K>mI&;H*aj!%bbUPkLqhg5*r)q^rjI&bU(ZAm1a1&u{`ls*P>&lX>x5FGOwMJ#=xMHGvDc)rPkO)06Uaf#q=I8tQ27<v1%=KUZ0c1wJ!8X<)|>gZ)MZ3kD`#5uhE^A9oljzu~5D^kHIkP4I^J{0nR59>f*F-5I?+cNEzWnv3@&b<P^)+7@J}@|+o%pYS>NWHyQhm3i+_CPE1ppMtpcnqnbG^iSqJ%^OX+FwE7tl@OG6VPZfV45$B3EK$f?fjS@|v=Vp*-K=hi&JOSM#JEn>I(@x3lM?1nwU5JeMEcu9Ke|CVdcbq~I@=FPk_2Fq1Hygan{2`JX_(B@e^Sme+PZbnG+S%e;o@!h2pl%SF?OQkNDE8@BsBJh18$J<;9juYII*AlJ1a-~oZ<#isNkw=yC;Wh{~+>*9VGSf_^-g!nUCq~DV!OCycTfd__@hs<JO0{e<}l#qefHF#tv9Ajpe4~2V$Z9@eC$IVM$$}d8b8uSC=NaEwejN66joOri)XVQERT#cTi{<A3T9KRyq6ZsjWY@A@D$)N7@QAwBndiGz+RrkVCV8w(D*Vu`*2TuCreY`D42B8VBPQyAyjEuiTH8AjW+^-Ll9*5hrtdL;<V}rclHRM>jm8soak9k+|=pa{eXn<HI-!XMd2DYWPgqV$W!#gwGv)M5n-E(&D=#J}k>2LQ}cdW4*uSi;<tY5Pu&G9QMK6WdXSeicMmey@Ro5KlXKOnPcJ~N2_D9JXL*oJ!HiZNU>FM6%`j@nA1D3fC3-1AApAzhr+E2i{tHwQ|n==OV56!5a~`nL|4N&n36+6WQ3`i0Xv!jN2y4Vi94w$(mg{6k)A)v8&@sy@qUs|TYj7NsT4aK1>GrtHT^BvDxUEB@G)lRDBu;?G~BW+TFmhanM%u9^>1~x-f1F4=BTNodIOQ)WqXFu+8ta}rc!hV&XhSl{A+yx8}6roG_V8DgEXhzaLQ&`44UnEu=FB<)=fViUjPb&3s)2kt@H9o;>I+$HsiXDGlaZ1LKv(Vu{Hq4S?Z+ntg%hmu1h~3JR|#Tl)8Gx<yX2bJy~I*QQ>@i3Xa^fkTF>P39sPF*jWk-`+ti_^6;{Fp9-=j+~5PPidP{FMf@&5)7|Y=Na*8iG(M#855EGBN0mR;5_!iMbt&@h=O!MrJy0yU4DsMiO|?zHqE6!ibz3ol!e~iM9Qy~P15{+O+1KCNg5ie3z1HoD>ca*)FDAo;5@O9d3p^2+VP%~OZzeQTkR=3VGo#-yurDrI7o@-*nWb+OkvZ)q0jUnf%{We0S5cJ6Nbl!OA$av+T0~Ep9|7<T5sBVB&6M9^)+Qxyun5Mqmh%T;euN9Hy+qFjBHtlsDZcs12~J*>)SgdTDA-PC1sdWsLQ9?k@uTz+I9IFDzTe$SKyzzvQQM`=IJf7aNn#^TytPis^$5s|e~+f;dQ{z42%pEfMx}uc%MIUpH$|~=b|-F)qyWTEP?ltU|2_|+vsjfn2}se&Lq8k2n8oNRObtk(ZckwlOEdP#_YL0&?!z@y?$A3YGMvM{v$q%R$xO3E;wBf$qv!3qvEQ0nMn}m0Ybl=OZ(T@L<q@i$Buo<vU1UdanXv_V=c1QZ3f)<snQ{QPGvEt}-{DXYU8<mv&)@4B454zpJ`4;6<_*3j?M-ZS*IY&54k<Bafk#4(If!JA(f_G?4*D!MmlyW;3b4KuwZv}BN$z~<eYB@HtRcd4a%N*~7|4<4Gd%z=e+^{QJCZlO3*RI{8a<e0cz498;gY?BK_)GMX-P(MQr@@Zuf#l4v0&xNSV=K_RHSvUK!|wv3Y`}QLR->2m8Zc<O6UQ&{(#guYeq-RQ8xg3p$m6d3T)_sUpJvgv7bo`>U%Tv6s|AAYyR3!Q`?xEBUbWwGv`P&Ul@jIL;)D4m&bT?0cl17Uf&r93h~_o<=W;{MIRr%<m^N2NyB#9)cX~kl!PuyUmculFkxk@{fC)lDHeiYWLZ^lga{?dt1m#c<gvB*8omq^`)l`bO+B*)a03RawM_6E)$B^r08D@_^{{)*?KK=db5e)2K!=F5_(xqbR28a~;w5P}C2r0$QlAkA{GL?Sr=dUG8KO;ttLMO+-9Tm*zt|N61@hHvF~o4vW+JJ>4U>14?335{D-bXYqbEu2s+*%)3|oj8sMrtR(cRYG4OK^!8y6_lyAzkshwbv_8XP;v1XG^$e-V0|CbAlt1JDDV3-uG&5s7I65<!i?$&Oo@?(0&RiU1Gm*|qzupxH0LWx&Lq!lIt3stbUit^K(zeQx!F+ktLxn6N+b2D<EaAlIWnZU^?L+<~NM?m*F>|8+f+bqCp)X(dQ|W3&QFNhkFUdP<OIhCYx=XYFB$Qr-sTPVl&y4^J8Gl{+VCxZX)^?h0LJP}K@4q<!GB>*OaWTqWH+jdmnhLQrsjV(qCZ!b<U=p@JmAFi`L)Lonq7Tse29>&V)6og_89uEX43;IAm$=A0mzW=9cB^iqYaE#e&u$T4|&s8lb3zGYdLt-^t7<GNNrH{y+quUXO-wGx~+!Ufkic6q?-k{E3gN9Oo9M(V?w7{+vQQh!|}NP|6!Q&uKVYPLv&a-l9-$B<(UJ?8#`4j$hFniSr#?ivE}d>_+xYp5^|Sf&Ftbja-7?%Iw6^hpb+m)F_SFO(kCB!uu*?EppqXey%xrQq2w0xspzih^PD(SYF?ZWqi9>_bqu03A_N8<S$v;74Et$9K5*XUD|8cwBozO)feGEJoWFawhvG6@%m0u#NQ0sqnp?H|az4(8wSlM#)+6fQ{Amu&_6ajP)Y&N($w2B7>Z;M{N%^c!k%~2RlESqpCH;AToxKGi2huN9QLEtYCeM8L=Vo2^?Ef?}W7lZ)|-g>LqX29S1kj{>SUoD4+~P$s|U|Uz`XL^Y;!3os;mV$h%vuH-sWmxe=0HXGSu5|7>;T>zKDB@bFOwh;D%UAb0{~n$k$5@{zr{gLR^!7{&X|sVB4`UG(WjEf!mFsDO7|++kY)V?e$Jk~k(x6;UvCqzF||+foWF?Y7PabxcQ!2LQ*LUU|y7Ks`Jl1%kduiwtq-&FVGFvaoZ8UH^^u6YD7>`>v?1s%`_-iy>qV?Eo@^z)&B1WYq)Pi-2)w&oB=L{O^rKW`sd~5cyn3FiPyf;4ho6s!GWnvjY78Vq~bL%B+!9e-X90TKv18VemFm0ddvF=2;>THfXUa8qg7I`A6Gm4Ur{WgeMFba!Kuzjd3vrjR^=HJvGTOJzWc}zw^vh1l~S2vD?Lq;6<n1GjNHq7nV-M<z7rda^(9aV11!@a3&g~#&SQ+gwxYY`Vb!xl`tQipdC3X9ci|JTr!RcYb>6Rm<Tw`ot4VI&<7)zmfv+)_zfd3YiCL|A%(Ue5p<nhHQ_}pgBhN{hSeQ?`4zKN*Fo18P*c9eO&nO4OXyDQkf?);p?i-9ob)zfiWCmZe2AKz+6P7kb4U_ID7@~R^$EIo+2e=8>L$<FMB0{i&^Oqgpzv%;FnrIuWjUu{=xcH#1fIWW5vF-vL$=R?ff}Ch(ugMu=qcf93Rl@D@}_(%jEA(cLu-^Dc=G~Ikd37QTS7f!WevhV&kj75pl8!c4#J=w=!yW2A9I26W$_vp=Fim{NlQ3P7?yktLa$G}cWf$?Vk|Vnhzm)Zan+`vMTjx%X=ccf1=+B{>w)oQf&0n#hzn>u=j?B4PDziaI#$dtKGY8}z;hw<SMaBd;wZW}qBDf<L_Pk;sqxyG+@pkUa#UWtr>#?8ECSY<u*xvYigbjcV;}8hlp$4lLfgTcCEOBm4>H3Vh?Zn~(TbLD+$0!eXGmEzhI~$t;G(FOLvl0y;9o1v9~3t@ia-H;MyY^e?8=!^j->0m3G7f*Iy{Gl+ZZrow3^0@rV?lcH;ru55Jt7lg2F!9_-_o>y{f*HS%W*VExVi{`At28*-dEhw!Y!39F7~g26H-#7*<Y6U^oz(Gi-3MOeCKN9dptI-4+_-*JxPczqpUQdR^jUHXuj|YClA{@HDVRS#xv1l`b8Cu6`rF(H<z24T5Ec_044`GToOGWlA2f1l)!b)PNW7#{`>?l<YP;Y>pU)4rVHVez}Q4(DnnEm9Awpse_UUr3KxSjyN+_`%P2m=24#}2P*6kj2&ngFRZTbi7Wou`jzsZB*=IHs{p1HkqmxxB=V;UkciWD)8m9jYC3B8?pGhm^POfJZ`3l3ANUcFsBc6L6jI<R>VY{@0W-VON)u=dIynCPsNGKrvQI`W86SjTOI*lugW^QSgk;F`W&~I({uUNkd`W<*BSml+#A!XRCph|ER}{uvKNV(8!mgzb!6hM$mr#m=i-9uUwkHhy-P5FF`3|%%LHJEamhmu&l2ASoj4GFO(gS1<<jSICY8eglM*iWZq-I4<+ONzV0tu&7<O`PtEYC)BfUTY^hcK_l8{Yei8{0kOv>NOaOPWUi^a%3mlUXQzEI+kr-nTwumu{tNoQD$dnT71IGaG>E?KRh++3TyLZ7AH2P;nS4=6vENov18pq*RU_fDQmF?>SVFgsA9mYiMmEvVXsm0zYLichm9~d@`n6(lIzF5Q<IzgF~0aXL3VXNjlij64sb$r!=_@do6r9YH+(+wq8^Pw}G`Vp>v_dH?GjmEmgRoJ4ON;>U5d-M%48l7_|Fq@6lCTw;&fjgDw%k1vzORC&v|c+?M`moHHi1#ckmDy8X3Diih1P9E>1FpTmnEy?&&NoJeSzoC7LAI@$yWFh3Erl!9$BjE4_R^U;CNLTpBUxCLC4GrI=(qX~Q#Z;DL&{}K?rIBc9GplHQ-XC~~3I-j|Eprigu@0zcX-4hcegc->oa6p;uUMuZp(!c|h31w1>k1T@?#F<w=FTsXrrbx@f-*{nK8^zsKh4I{^*`lrhp)DMo9pcG6H{vF>=%}ft%b<s%tV|H-Ns1YjK#Rf;>iQKW6GJYlbnE<@FK$-61ejv|?AM)c@Wg+!T4ui?tOt#?2dh7fRhjfX9>6>@`Z%pU;QDBU;t1eTAmIT@71`h^y2|n8Nt9}d28go?2Gt!TL+Wr5Q%hi&W`s}jN>F_$<Sj(M^9FzQM*mrD5}~}1;hgBq?rJzQd4C3^z4;JJ0UF}eipIg*^9oR=AI9SJ6TCXd&zKtHPaqc|PVlic3m|Z8zxG0abP2sZ-4Q-`4v*1Ye&;B!O-+lre{(7AS(gnZ1YAJ8zqrYKF#*ynU`Anzv0kIQ^f)97E)4FtrB11jP{}WF?lK7})&!f1iB{(ka`+r|Mah(rlQ`%lkjj!Y``tH@zZS%lHV2)4NAe%RS2g2nbe5>ZIS>hCqASI8EI@A_o)tb%c7_J`$P>|#6woZzXq#tc(o^DWjSJ6@m+*{h{QCf7EtMD(rd2!QM~i60d#HB8)Oc`OCY#}<faj<+m(q9Q2i>p>Q+2eI4;<p^FEOAMoccf}m{v_#+4XhK%65hzX41{XWtwiff(fTsChC5($|b4PG1Qp5Ht~#GnK_Ijb!#bzjGjUz-yM*<A@oc5{sb#sz-R#+at#K@xsn^&x39X*exQOqoF|&y)=!2cK|-pb+<ygb{|YKsMvH)q{sK2b^Zh%Dinru12#Fyi4|V;uyMK`tG00=KS?n89ov3~V!sb*gVLj;xBIincef-j!66zCX{TWdG5y?!8qoeTQ7E{6wgw?_Ym|=CDdTpridQN8MUBgV5t&??zFSLuvMtIcj4}?euK)ibZ)x_*H$WsMH#8Cf`|1&n@5qZ{Gj=hV;gH}{}`XJOT?W9udU}}Dho@LpgG<Etn!S4XYH~<jt4pK*h#)G?I>lOgfnPBfcp-=Lm97Qrw5BG5O!ZdA@!&hLmsomj|80eS?*3EMII&Sgnc!rqAA6Ac2WK7rSOH53c$a4pRG@dhL9;>|60e35c`&GfE(D4z*Tg@ZKZl;grKfmLn0K$s7!1i=&exh)R*<BhkP6Tq9pB{Phq*@h$Gr>lQ{WJRsA!C9GpeQs_h1#`>)Z8dA$Jrknv`1ve+i3qv@NKA>PYckmRCc!R9`mIa(_sNzB@(Oz)d!k}bIOVQn@h~=rHRDR@<OO_nn)RedcedcWP(Jrpta3szQX_^f(RA6lF*vTn(E7t6pN5Ny19<PH4_~Q{Xyqc*w<53oPa}Qr9-rJIMS1*Lc_N@R6h<h;^QPO^NZgGYkcn+`^#A1?NHxjM3^2*S~M};z;}N&2N$!?N~OwcaGwZ^MA?iu1fErg<19M8QM%&0I487qv9xj?JML6tdN!qF2M;4cM++7rs~({Y??7y^*36LXu5E*5dkbT0r(H^tHH3c28)<LxlDKI9%DHEx{L%<m;Bf`8*wG*v*p#5msfhT>8({=Ey#K=N;E0Q<{=(6#cBFQ5tcI+q+fUm^?-{e8#KrG}8ym(TFEYNz^t<^))fPo?zuuV@337(uw(G+)zuKdQ6g-vN{n`dHJc~pna0Boyaz-&I#j9V_#i{%^N^^|iB_Yx^2!T(PB6n7UM9h9A{b6oSBT)>Ba2FR@7w+AfRxaKAH7*%1Kq2q@+IL|ut2X(2A}lxU&R{gaGccLx&hWUIUrX~l-S9&=<JgILb+0a~Lbx7q9le-NhiXVUQQIHS^6oqjq{>r>Qb8JTBAyWCnO0`UY9}x_?k5&--~?rvF1n8{Vr@jUOo{N2FK_40T?ek<dnh%`ymxyL`)+SLG(&5Z{WM|OFI?l><pO)WwrX=sNQj3MSe-a&m`!oQ>!VIVP)T7FJr72(BZssZ$?FBBP9M69?X98O^JuZ=n8Ee->hzX#<KIKpmQtWpw~yq!@86;4ss8OGJVnpwGHxMe5e#@SF_8m`13^PSvUAT!Db~KQ`OL0p-3Or+@?|Dv&Fu*_V!E_y=>QMcCK3pLcp;cuXs+=jUSzy6r!@fi_yymns68Bo*-d?AU{V=FR4W&H<0nAJxhnQk?K{P_%W}K6<i32WMN1Pdxp2N;$U3n5*_X_AY)D15DVM<`+Y#|>Y&`_*axf}4Csx8>I2A#zPkE+Jh2eU5qj)GJv{^NsqGX-7Pr0B_Lmc|}oYAj7#S%a7zJLyda&7>4T-G1wec%bM48uQ86G)3c89R|Ni8`%5Id$f^bv#rvvvf-`Qdma`EX_6hbx{hxQ<`_YkdF?wqvpiS2e*e47G{#VK!e%sQDAc%xJ)Zd;>^5Oy<iLW>-Zl`jk6Q!l2PVp?g)Wq(5Z-Mp0N@~FYpl7cqpx!3>>whyF=kYL*%+Q8G9mXtWktA?t;WiL{2Jw2r9m>Tyh6rO-y`AN-$iE<2v3(4^3C4%Q-G^=yiGC==~V?5AioLaevc`Z{@O1S0^JfEffS?A&oUY;$;ab_1ov|I+5gy37~5p6Pv{o(11o41{GUX+7kWVhdgq$sLHWixL_StsgjRpPYCn+eU|GrmuKckBA9BeqH1N!TlA)Z&z{fdJQOMk<t8ipF4y=f{>5w*Ss>aZ_;GHAU>pkCjSK&ONIiiA;DvxLXQ`NMM^!2B6I3oK8eTl(>FODM3(A{P<8$5E>9+joVuAxT)*~ASt#MmpXQQ%rq*8$+HSgZdRbX{Ac95NTjD9xPbOet$dVAigx}eZK*_f(}AytL@UJAET3^`2pfVtI8<v#2@@SY!T6i@{{WQA?o-=cP?mQBVge#1N8Trvie7*&_Zz?5{v7Z4;>#r-i&xzEnFy5mZ|*(d${|4xrX^+*<S8Asv>@hb8&us*cq=G8-3S@lG+#rI&KL>uuCGfefm6FZV&il1;xOcyfc45bC>_!%M-hyBj6&m3Wj{zx8$UO^w%P8vkHLv+(3et-r@5=;4H?vDi_u>{~tR%M0q1lYI^JZ(lZ9(JjZN^~JjIhI_t8&8o-s5ia92UeCBemL&gXm_vD0C_1w|By^SV7&7_AmOHEQ$V3hBvO8tAuz~ibMLd-qOs`g<4#M6OG%7oOv<qs3H64lSMZyZQb!U-iV>P!tAZZm@7l{UleRxSME566dGQf}JL#FrTUrRDu~J4r>3qj~p)j^jNWYB`3rzcd`vVT)T0omq*luVP%zq$eWW4(TZje0WK9P3>-4&zeIii+K&*XH#4=)UMP!1h{1&y<Z%NN2Lh9QrZrgC-ONXWg=j#ape3&u1B<{hE6^`9#W=mK@j!i0{6z4ucezQUh6UqPB8AKjm^-tamFQ$pfRuco+GGz00)nyMQiZ|tX|?R8B~dVdu_EK}FsZu(|<dKX2pR&+?&aNB#4P%~(3M3WW*E1BRpkp8mnA{fWaJNP!6Z)M|?ll9a|2|^dNAW9GzS=z%UtQ2HH7Z#|?Dx&9$JMYtLI|{f*_epzwT2=QHTf(Z}g8{7clzu2Yt`?Wx$fx__Mvnbk0Tw+N>U#mgB+zR%>E|)=L;mkAKnQ`e$^(n60-$HWn|d&o09^s4*u{MGU<f}D56Q?RD1nVAC;NkY&LkaNg;5IfK>pyzUqB@@T^E|2JSNac&G|9KV~0ND===#!Zc=cNu~%NmH;GTC<CSO;$pqWXVqO6|H_l_At;axlye(I-AP@?43%QIn>kxlXgeo_FOa1id#Ybd-0x(!6ve85^Z&i>2BLUcXyzeQ<wh06^#&!tXay=0EB%`9V9mA!G8GrMU%dN~pTZ-M3F?k<Mw8^M>kxOfFbStJVSs0uUt&T1)7<F$<PLbRg4>M%Hccdv!`dHCfmfvtpv37O}Jwt*lN|^*`5ZUfmFvYP6g4Z`WZftqV*+PN#zXli~GxXcp3OKCAw-E{UMqPUfA-oV;XQMvd9m=4elv15`0f1fy<waUOiS{EBRbvY&Y)38x(o-!;>Nu$I-I{gYbrAUtNazMRTL8#@af#128q{_v#DE9+zRSP2J$$pKhO_tL{wgcB&*gfjj4Cqql1qaM!r(S0dM9v!8c+QQl;LmG@?ED3-s8_YXIc)Z<qsV}tbb!vi-w<wgJ26`v$;d%rK5+r%F-y5{is)~bqCnAHZi?kGB!I|smN~X$bchB(pmaajYtp<-MBLVm^rS{TQq7FT@7Y;shFT`z$G39jE}&t2ZjI)1=Eh>&c=cU!eokJmNZFVyX6v~)-Om<UlK&UKfpU6;KN8g4oS%7z8#=ABaAN_o~wYw{s(Mm#&=Os8*R~?26<VmSqjZ|#5#+Z<oF{dDPDm%=)20K+j;K9R4yA1kN4n3XIi}s5Iugdg3ltcidW8Y*22>q2l;T(bo0fu#Bc?EQjoy(yCVu3;`KT!;V0*jb+_-#f57BX(AF=I+H_5$AVHP)hcHmHvZwdX(=YzqJ5EQ3i|B`usWcQnLszv(RYT6lSEv`_kA7Tw{t=Ayw{14He7Ve;y*aQG2r569uYLgfgrB8i{@K)93l1mgDahViV3XNnVTA5)hBQaEwV}MW5RyU47)(Wzt}dEZ!)P`=0+W{~CU44(h2CUqK42I8^QJKsh9?T!MhB5anq^T`oXQu7lo$NKR^yxRbAgW@@LOLv)8U_>FFDf<`}jZEpRac;t!9YELd`4~uwb7PyuLh3LLi=nIO@{sN1vF)(N$X0WG|d72EhQ=IFmHLtW0$-XU0htVKI>QX=^Fe$>=DzAA@(WP!HA!#95K~N@<AwqQ^Z&L9zqz#sw7+-H;#v`X*0syH(_IuelN_b{oe=vohgb^+qto+VC-=?Ic^I_qOD&MOq<V6PO89jfRxP-Fu>_U0FW4q!n4tQiUX+F$}gw{*ZvP$jSWKN9*N1Q}{rPQJZ8ovkU6qZ-6dp5PQnfpiIX{v-|<V%e0e~Nga?7hFVwz601xdkm)QOdZ7iV#F1VdGu#UBd3Y9BD>?;Xmo8D&hJ6Qw_>v_eNB3_k%PL}8)eqXY<pzz|HdQA;ysVaq4<6@#j(?pIs1+N8>IKha-t$jRThGt|`f$PNF#K1D)p9x)7RCngqmb+zkm=Q+F;Psq9jvTf$kF!c00T-Bu)rdvLY~eYPEiU{2&srs`WMIs6%s>$N}i?V(1dKJQB}#(_-WWXojzVTv7Aoyk0H4dVtEIU15<KzxiY3pS844CvT9ZW=!`M2cC;38CRGFI>%Lt@C1?a#xz*BSzQxwh8!k%De;DMdiS<-7ruT_E1k=)uM=>i}2Vo`}u`2@Hq_*_<CY^qX1b4I}1)483BX>yE>CMs7EB|dgXeEk8B&c(#^z-*Zt+=S0&fGbPSxtxzPfZ&rG0&2bBcr8Z@mYTcDWI|Lr|+8S0@k#)H0^zEdR!(A=K1p#p-&vH=|yF=HP@x0wg;gr>N6D5x0H^%Bso($P(+%S&Gm1Z5D;mP&)a8_poN0|_lwBAnZ-KUUtbXjzA&pH{cB3fJp0~z-t*NjXQyYdK5N*~3o+>F{zC2Om;4-WihWXB;FFm0N|is{*2E1F-5Tgd0cavM2cmeVh7CqQ23{+>lAuR-O<6zwUEISWiqHbJ5tbZ|yVa9s+3IGc4`e(O)p_e8Q_j7@(AA}?h=S^ZJ=WSm2~w3GJ=F!@+|<qwD-eElV=!@?v^os!Bn@HyyxNlz&V(nQxj93k-Fd(m2afV*NUU)54nohN8bT#hJ=N5uJUiEY{%Rjo8x>yVT^Au6l)!k*IAwr^yAaeFI?}B8^V%8rubpN16=_xVKLwo>;6z`Z(cba&NR4>Z(%(z3MjuMX`SS1-*o(q85-t7OymXve!kX_q{mB&}nbaCO1kW<%5gq0Z{tj$+-oIMA_zG~CSE?Y912$w4Er))unnvGAyg?M6Jtf`KGh7BDtf5}Px@xfqEhsO0=-1rcNb4pDzOV@_6Kx6CwM>Dj7{*)8sB^Xsk)-u--PE)+-Po*8tc_lKjOkcWHkOE%%{B4nJu^1c3amvrQQq|5>hH(xfSg!Kc-f3mw`!-;cL+$&5%ZxC&|hLBb3Ns+%b8;G<TMqa8~k=?;>~iT8X7>#A^K>kYXS}~op;=5gYQeH`}BY&cwW}<uvF=vY9S8+ad^QU@NKJLGRd?@&*b+?90YX+*@N-7h5$tHp`6W7SRnqx=wk`VH`w4UZ78sFD2@E?$08t<wY=e#MR<3MF=Q2A%Xvhg^FFx`2XcyxJ)k!$Iqe8PlJ3gpK`lIybEokcc#V*5^Ig>2Kx!t|j$@b<ap)sseHqH&1bg$MrI5L>US0cF9|iP6BHPj|9A+nnF<j>ZN`Os{c#Eb~JXn!fIHn8qjhMwjY&e0~yB4`RCxP7@+7i}V(TelHD{+eKuOLlVfak11E1M<^NnS$O{LdP~u8UqsMOF$?2Wc8^uASf=-h!hK_+W;OBvE;auv5|dAPX3$BO{xe1tUC_ZJ>T?Vt(v1LcqoxP*~v=WV&EDi#DRSE-yegY@^vBCd;1`T3AsdE27>|db{CFSq4>5>6JnRU6q6#s^!zH3utG}&8~J~vhQ6b@fH9Sd=>2wsAD&-a4^YEYN2VAg@?h-rnp@+t{}$H>!D~ppO|`iP}mPrhkdB3PjrJiItCmiZ*xaOo1Sx;@Z{qbf<sb;7;oJn6`{z>N?qvCOY5diX(j%phXvIlMc<&bg4zhF9h+MUXf^kY7&i;Ru?Rhrt!?UkiO7NAv{M@0c2yG<@yGag1#m;uAB)p<;hd)<o%#+rtnAWQw6K!wM4!lHgubfB8;&NSY9LiDPg=?LyrMh6vRMg_B1|Q50K$LTV@{@ODc(n4a*C=0Ha{Sh61GWuhBnLvp^)-M2A=p)sJo7aH{^MOoDCv&YS^sTHDDUGmvJtTSjTpGtcU+^ux>{7q+;03^aB=pqyZGJ-!^Ai#b@o3lL?CfEPlafh!wNO@{1T6MvUtAoFNWzCCF(>Qy2NIbZwcKqI@~)CSY{Cb<dSFI8837*_c;)>qAaxfz22~eY#DNK~45Z?qI@9%~#MOpr;pm5}4iyp9rG-LMjPVhEabsvyKlFf_GqfGNK!63>4B5tI$yz#1lKMKJAn%#ihkpa9Y5*k8ZRzife@6Qc_zIbAz3B^&2^!8X>wRir;$)3w3n>fTj}CT9Fa~>_|P~df<+e*{I|%`eMjPtRa3`sP*C*{7=Bo6730D<L<1LkWoPLOs!72&n*3(TF%(gJObIbS!h&GK&y|^0Y@+@(b)As5--k^)96($8_{#x&@S}WAX4hDOv%_2z*V;4%KJtlp(fIwE$1ITDy1$>ic7h3G{=|a#FkyEu<ucGtYcuT(dVK#E+W7jaD}u-RT`MxAe$y;fKYKcDx&TnC<<QV^yV)R7s=bj`h}D6S5{oRv|YGXr8D@}Ax&u#I{@SOQl(Ai&Vbgqjdz^c<fT-r^AAgU-|?H5F0m*?8}IiqqT9sRQ4nDYv{(#CBu5i&##y5X+XGL4S<4eHYN0x8@KwwI4m#?6M2CXw+Htki=xQN6Mmh1VQlO)7(hn^*ira~`vBQPMfqXmEt?ib2ApUq^j9@gWg9|`3hK$ecm}Y$_`X^}usaz2Q*2iD;0xm{&TFqJ!Bn(96GtySn-Sk5n*prW2oT)S^DGQtY@Rf13LvjWBG3z>@KM=O}tSPqdRsomT!k))MPofpO8+$rg(CBy4^@V?(E90*IuEGT6JDGR47stMuSoP?+RPwm|2-CND+fP&zTsl{ejtxyk1y>04-d9Q^mWcdhZP=e?A1HV;<tvYsBh^Ypm?b5buf+M&xG{5u1c@_!OK}3oC$;ZJXb56pPx~s#b3O1zwQdwy=%|QZ<OSKko>4fy7CZ8c^shoR;Iz7cFHTnDX9+#OERr^5`bq}~#EZM3Xz(mY%%g)r8JLp^4U!9+GMaSp3dW^8&7rSOnRc9+pi^VC<za&~lI8l}j^&8JUiLFI<I`g|D9FuUOAs?bL}<BuX?W_#nPLI!5tgxfNrS#X+`Z1_v^dQh{h1A8c_WhNW2nf!->TPBy<UkfTWODiI><o;*lm5Ics;}fz<mdaw4lP+RGk+&tdI%bf-<7V-aXT|;`#uXGGXDv?#$p3p~v=>1{8*}%(jIcf<uAAb6u<{yy)FsDiYa*1aD|QVJ+fKvLWvw^iRHER!@(~n4XZE!_D4nKrS%LiAw65`&58M8^2?A9w(>IS!$+o>bf=XR>{LiYt9!V53ixH?yzY-KB!376=U|ialuBH?Qyb~B{=u!sATS`Xwx!dxB%?g?S<%1IpT$pm`lGeDF_y3qX;1m;9ou)3|%1O62UDM!v^BStXv-iV71Z7yuF2xnP%_fMj&zH%65~cYbTQx>Lze5Ss0GkSsO~D0mG!}gav+e9bZE=rzt}iWI{7f8m%Dw!Bzhiz%rAp&w+KNOnFdu!f25(cLMKK8cNCR0Mh#m_+LqhUiNMA%&o1PF!N(Rg!WDUeaK#86=Ej%wK!0-eq_wYP*D8o<<Hw3KF~Gmd6zOI56)PS7B?r*3WZ*<kzb=L>=iJ$B_`__4ivtNJP$iZBAm4FiFX#W^{%)Lg4GC=?YxqJPhys|r?jNe_2?38j9?Kh&Y|IRb34S^^xMD)KhU=tHKAiotwe3XLCvDwbw_CbLICw8iHx{P6%M8v3yP;qg4PFhi$`cgwWHibHhpEKTnk(FhsyvyrX{8lGZNAaCzH!?^r)q?(TQ&ok`{<C{*8$qMdFWRLZj2kZ?ZBkM_>3eE2%1D;Qmc9o|^U)H}4d6Wgb&HeVe#urFC7i294Q24r>5#hlGIGyO`M#m(t{X>5e+q`&K(3@!_~QCXC3UPLqv&$cZ{bi;)J`LMAGx#<FI*y?BITTS*Sw8!JvIAUqDNfxi7OrKJ|<JnRZnHus%fVHe<h?Oi&q)ior}Js{{Cb&hyt=0&cdZBmJAoF~9*MCK~9Is+4v-B=MI>xUv_%bZLV`mRZVtAYsvv2MRNnM6N;1GsA-{H9xhB?E}VRY^a=UK|mYb~$e0YDxT0-(I8)Z!BsP1*@Tuuy!qNqMZ9?!`<f@Navg{PY@ZCCF+yoC!dwYxkA*e6@J6|#pBh=xY|K8gTx`8Gz-Y1p7g6gNN`o-9hUhSL5s~UpUW@9b_r)L^pG|=(pmY!R0IDJmLMh)@V^bh#|By)EMTxQd`-$k?w~-YkQxkK>Klv|Lw_fQqwbRu2UauD*M^C2-nOhjLJMC54I8%&oqdUhJdqM4h*Yfx;Q!0OEiq<t)X8E9<Y&T|$h6ndmJW%?V))HbU4<%870v~tr3ZvfA=CL3^jqGH6EWiV7K?;9u&9<t=Gp9C`S3FYhO)`~1~fGllS)nPrIy4B2zEDyKNGDCAZ%>U<&TV}-4>;Rz$O`97EF1;E({}F(`I`NPIMeDmBslX5)&n&{NszHF_8+=cGWs`v(_cB(PcG}+6=O$a3JXnM*v|vN~6WhIcD1zaFVoTa49y=JO{ZA7dvdD`!_`vQY)1s{afGZW`wJ?Piom%WFtC}YU#4;xq8aBkXMkIxJ^K{NWIjI9tTVnN&BzH(%iTzj*K01!Y4q!92Tppus$^f%QgWGaOps2Ex2+|MG#@OJJO%IA7)uG|1V~x5|F#%rtnj-z%A;jlh<GXLbfO{fT-Xe!?5sBZuA7X*m}^tn3yf?dq2Y{Rxz0P9~S2Y%+Hg4zE27pO(sSzN>d+Z8!F|gJtEA?2p))7joR#XMXo#apDR#e93Q`6g*t&Bn`beupmVwxbcLqLXnB}t79*2T;b%uNWI_x|qrincw^Yn?a<@ri;gD!+@Yg4&>lzSsfQYy?io3>57Ap~s+K2#KSxNr|5<i|;+1Y~wnwzauF`iBVOL|hQ@g&#a7B$eTH7g)z_WoUD;A-<BbT?V127qB`$Bwr6&QKM?oU6R{Al^T$-aq>9x|&YBEO69W)29Dp0w)1f|G_y(783!F*S2yXyP-XCLw9^v8ESTuugFXi!GmYP(0uG>OsjO)^?68rS$FeWD#LwNtuQaJUrTNXb&qit*7f3&y<<Z%Eq2RU!?^u5w1B}8d#T|I1An{pEtj$es;mxD4*sJ>t<##XY~KYBqC!PaqM*KFpO;fP$#<fh?MBc&nY8)=9z@(p%hmWSk-tu^2~En+aUeT7TYyTUTM^3BuO@LtnjBkJC5_c}6$}LbH_yo-2nX+uqPPh22+>1LJw-zUoI7@Lvlw~bn?|t+?=|7-f>=UI((p%6v68(*?*e|1z0vAK{~6gmtG}VpzcFtRR&$DxX-PA(F!DM;4RULC1h`Pxs+Q<8A4yMu=m&~p$r%T(&F`p$cr^K_qeSyICppQ_yaTy?!YrC3V&==SVuzx|n2~iNczeE(E4xx8vYg?$2E_ExJX+f8Kc`2q3dftsQ`6%d&7ZXoZKbO}7nQ|SBC39w3<v<{_HTu?&9oy$5D2Hm7ww^%VdlC&Ae&`=f;wbQnnx_6kD=mqwb^^GXq@aF9$(zdr`V{xax7x|6hB#zRsE}+yrEuR<dW2u74Fet(;S5sf$KLEIo&^s_p20jE}ggj!pn|b(3ot^5(OXuhl2!KaTR*YAB%yxAX6+UOpFV4w18X*DUTnKWYeCz!PVjhOoQHWN?iP+nEQoOZ2szfLwO<*NN{M`^e8Ym0Cu^WEjkG6tm*7{r~pEUe;Rf}%M-F&%27bofgGgT$e9Jx!Qb9Rn5iYrbSOmnpvLOHpz#%V80?X9ye3s|uiAodjjkp(J|tj#x^`n%tnCbZ^AkN9g9fZnT_BdAa~Z#IxPwMT7n957?$Uue_NkcghscUFm#|MC#-xrXuEDNUdg^^hU`JG~sIjV*{W+|NGdMX$9T|mT5-d|v5DYTQ-P}<t9%#w&*$!dwD&AgbQ)niyh=C06TmkAun#zp$bV;}S=}{lEIN}cMIL41iD@oIJ6d>u03ucQ7YI}EzGiYeA9wBgBT)Lwxk5*><2i%s<mK$Q)IaDT(k1KhL+`^N&9)lg8huJYrp+uQP=2M7dKAJt|NzG{;IaHLoY$HE^`0cY-j-zc68UU`ffCOU#0p;e(fu1;M8<x&QP)sxtGpC4q6^x;fYL=AVlz=%pE+I88q=s`SlJK>PgU#$g!jkX%FV0K4LejN7CwmE&2+zXvT5OYm$gCZiLiPU|e9eM^g0IAebyP{cjV+d#<E~cZ85%~l6696?NxND2<p>}KI*ipv1i;h0OL2UMdl$h9)kMkR{Z_QNVnh%J0X~nSLxiT4)f6T6{^kLEIb+~jL^RTqhn*cz9+YxD?UwX&KX52KmXn3UA>bmCL9JA5gp<I?o;%>c6z<#4AI)dj;W#qyp78+}p|AK8GQip3d*oXJ!wScD;{Qum$0ce3iX<dn)_^bSM9}S-YCrPoR&;<@QL{mRlFR_FKQg1J)3@2_sX++$L_fX*PjJ%IS?^*(&alPh?K)#pq8_5Ktc*)c7~Q!R1O!g22XX)&SH1_f^U65Xl00nt212}2P&tl$283FNV0j%xD?SQEx!q(Y8ZDqQ!!Gl!;d)51w5u%4kvAQCj5@7lBgQ~HOfW^JI8gK7-_&ttWKls2IeaW?=#O>F@AI`MOfWr>CX?S4aGfb=<vBEL7}a>!O9BF`B5)r`z$SD0e-j;UoUTG6FLQoB?V8yUJ5pa4;4)9<gigLnZ<FihdHJ-Nj>V=(IOl0aKkE3m?8${8>ZLI#Ng-3wf$x<I=9!ay(lO{<@(9I>$0aHs=9ucaYC(VpsoNIR>uY;e0K!ejL?&A>z5zD0WvTiWu-~`e(y^u@OZ`1byjOvpL<3@vPAUWMb8H3Pld*J`%{B&DP;tx^^v)B8_QWa$mwK3Le@6Mx4aJ`D=S)GpSL`XXsMT%<M0g1MgC&i<<rN(Er1c5MlHn_8X$5>-2eCcQ27suWb}c~L6oh$|0#6C<E6A>ehKT&zBIt5nS!|6ju4`M<ip|1ab$6^uPG!!2D3?u$3IN=P=C#?e>t&XiB2_Ygbb;>^+0>Yfy%?@-NVXoj&;2ShA>FF*)q{w4eU<le8^bl>&eTUu|NY2hpoY)=5oNaF<75F2@`MZ?urKlMFh%{X(Ic26OzvdB`wWh7ZDB+zpYMq}_~kdn|Gi?2;sD_LZjELX(%KIb{c0j~!`EBi(t~b<tN$;@gV~a7gym&l@LE+*Sg|!FA2bkUEPmV{xFUil;-}A6!jge0FX>U356$sOwpBN26m*q26CH0?Fq|v7N<L7Y1m=70&~s`Cb#HSjI^knuy}#M^eS>Z-j+`M+fsz^ZTYwQr71-*d$M;WOm#HjwN#!~CexxGshg^k0(s}H0rk301CT7(-f<M6+3_isSl&W(7F<}u=5QyW1|I;(7Ot1I8@YXDNm0zVjFmO=Jpo=f@TH^?J!5-ieuC4M|2wy4Vm@om9MkTpIM1#r_i8?}9@X>`Wyw^J_5*2qRL2K;*mH@mOENbn~U`s+wPss3oq^Dg7Cl8D#6*35vfD0>7ZEo3?GeZRM4edMT@Jk=*nu7<b);fB0GjYV<Sj+nG#}#+zlq7pSr-FZLA*TF5-OxUaMrAV#RKdmv)K{UaPK-UI1FH>zD!$Xm9lEy?F5T4!dJ^eS6}6CWW_YX)AN;rr+<~j!yF1jr;U9*Qj5t80d97|coT}Lr=lhKzXzMT#;Ym)O9Du~gl`0vc)yR3a-%0sS;R#QwcZ(1*Wf?!nT%<SZS@XUvAzU6pTpym;;vq!p8p}$ad&JBf=yQ6oF{z@=4qCcF7!Vp?P&^L;^jYT>-B96&L1-bG$Wxuw1{s2-8bU{^Rv`~!o%&E1vK5M96aavpOh?xW&f&-tJbs5Hj}}rjU3#8{QXYpsebb-xN``W3JD>_=Bj}lPYi9X0@X1a6g=;jT+G{=z4Phg($uFj{*<$nrh)-*%SRuftDnBG;wG;!@07ok$YzF<wSHqS-1(D^KknkSQ$%+tVo`YW+Xn(G!)d8yxQladyGHT$FFnDe-%{t89QLTi%>^FlR=nyNgr!<UkO_J%{Q3bCbt+sY)&!%-GJ^;O+Bg8DdEYH)U4Lg4A5{C|GDIZeOUp}^gmzIukM5l~pZBHZRniO=MaTM)I_&FhB%pp(da?PkpBSk138=ruarvs`MMrd#>-l(7*A21c_Ly09m#wbws_$VK;HVhM>Xv@jSV*dd;w0?S{sw>GPkfUQKFN2wxh5TjuOK74|UZ;zptfdvuXXFYc2yx;G*Szil#q_1RV2Td3K)9Opv|<H?)`V7}vQyp^G{KxW`MBBPRYaZcWf!nO108s&gG?fMa0(Dur5hG<wHBNa3AfSN2DVp&jR^l8GU^bd8@9UQfz)9X3A&)I=T2eM>NOK5E;LAqDdt!mXOJ<3Pdz1pS5Zh&AButM!s%}INhz13q>xc`{|_y;@7;n_jM;}&ocnz{>8C7j8pK9&^$yUekve4)4}OVE)In$_aOQ1HBOww)gzeTa)&Xja?Qjy3O5+6E7-^dXpS?oAYg3`Vzg$s8+da=~<?y?fMQtXB<ye4r^TRzqv$NiwW`YUzYU=>$in>?P|Jc-o20#b?e`MGmQiK*<_6JJ0;a_hPsRS-l&n{Eo<~na{Q-NjMB0rt;DF)3Mb|RlPS&xi}L{))gv>qB-GeMve-`l*7V@s;R{C8gSnUg6r-4*I_4*Cj0i^%)f!3-S3O?@m>CfL(q>gT^}NzJrhK079J#(zS!8UwK^xzB(8?EQd`8Sz!lA#;|OJ+6jNduz$2_+kcSyEs!hqA^naD5({WnL=zR??JP4g=k}u6QJCZL>n>gYH8r(hDK}wheT7IHnXPSD2zwPGM%goXwb3ZxjJGwV7OMf?3C7yx&QM!0TiNb*+mV*%CY*uR|{(FX7QT98C2D2BvP;h`E)5Bwjac@hx{V!(6`!^JJ_|XXg;hjR3krTI#mm1PN6o3>cf%5(7ZHA^+c?%gI7Vky|%AkuhFJY>I0pubV3wLh)U*B`a=&hhsYAHpnas~$4;g|fN_DTE#=q(0HQM8!gqnFos*a({KHT#nk)-0j-ytKyMX|Uz4G)ldy+<^h&{*XI2u1CYHpF-NcRv@Zk0BE-3V3J)R6F?5s*{n2Q!wsRHHk%Ss=f>n<u@Z8(ENv!$OwhSNJ6^hLQV!<t+gWXU_`g0Dr~JmJ<s-Kf{(bray4k-MwYKZ_2znbC`%gM86++K>ic*^{E%2gbVP@1{7F7s_%>R#JMZ2c!c~RGVv2ZR)UXsYvXsy1C`*Ya@Li&GXE}^Dl;}Icsbt$dlmn%oDP~jk%OmX8WiJb-3fBgM$IDE(@b1Hz$W`F5AB(oH|__FJq45paDG+O^h}hXn!H~|*JKtnMiT(9<*Wc>9gW{tr2Qu;u`rxJAP7}JefC4c9s`O@g--V+sY+gKXh6@#d@cXw9fAHx!h8_6BlIZGG8RED<8}k-cri7h!=2Ps*+1v918qVbxehuW$+YbyR%-i5-RSWdMWF7i%ZNz1w$h(Ewm~Jp4q1F=Lh+cfq?^G9FkT5?z>;FD1F(<9(12cwda<~V{Zk0gh6ze384Q|uYeJY-x6Ib?wn7h!^-QM<qw}Arwu<@xidYLOyUFHcj0>L_Wd<SJe_8WGlL1mX$ELA%(gCvdjnp(&i8D`zw>l*GfAo`nsXhN~b~FMcT2B6a%$Oq0Ho*m79m}4O*}4rH;TXXki||s5YHv0{eOQzo$wO;|4ybROX#`hE^(~uQIcNgCXgHRAOWlhiiyHjzQ?X|?iXA?BhWCcJSi$ki4qL56Z-)~>6gBYs0(A27eZ1}fyXyj2WaK<473QVwErwm($-mk#M^AN=B=&Jbq;Dj^AC^^zDx4yT)8lcd>Vu{l07V->r(Z~|9XiVZKp?S&EbDl$)9GSn!A@(K2g`d^GYP2qJiP;@XOIfV3V|YQYNV>ZEvZh{gDyTH0=3XDq5_mcO@NA6RT2Hh$3>g4PO_ruS!;LJs;5IdruCom8dhXWNg~?CEK^;SU6oltRL<b#_={(K22tsAscyUa6-IFBVdOYy)~Gf`4EG3)8<U&O%V=3HLL1aa<6cp;(2rund!2~PQE?Ey7d$SBB#;<)s<4$C36NrjSm7<jL|4fRKWc)huMvT)1*lDc4YW4?g40&11M68kPfIUh03)JiG%NHSoFl7^i<_Qbu5^``DWd|jJeG}=!pgzBh8I)11q8a$v&Qpy>&IV?dbJ-lIv#Jb_wg+UW^H00k#)K$M0r0V$$a?=4^R8_Xp>`~ofhW3oInbAfda9If}CV;q)MHgq?$a>3MRzAb=dAK9w6&G<oVcTmjK4+b2eH4Zv723_X|a%_)ig7b&UjO@@=qfrc*h7r#U?=!<M4Qy#P5op~=^IMbxrJi`iNFB(|}bJO$@5dAVic=Mp#W>~k5dnZH8rRW3yItCVV4ht4=obwR)3Dw)g*R%UARE?wSJ^eR;_q70Kb*{4HI^f@42VD0W_Xt1CE*)|X(rK+9WyQ!(qY!nN=15&p$K{nvfB~xhVT&nuP+)c!z7XBIjTX1v%1$dJH>f-R4OdbpjRbVv;M9aV$Nw1*HyMYpMaNy~n>8^5>T0~#&1m$c^LevF*I5&vuDDU-;oMr(2ug_Xzz{%=e@ZvvQ9fZAby*|8Qxt0eQ?7j1&e7@0@$K(Ns?jIzun~?Xa8(SKP0)dJ_U{9=53~We-H!@c(9xoAwpbtx}e&YFJr9X<_p1>POLbpCMy$QwTo^2D8#W9+YW;YK&@0?&ueHm)zck!8Mclv<sL7A|@a1kyD$7ejm%ItMgjJ7W6l&XI2@|N7|13R-tOlUvCqB1(Os4-3`W%$b>r#>e|TpWREV(ZoDfJTw!?>C(M_L9!8VXLl7PM1_7TujF=9*VFV+b}BUL6d5PZ^40GU@SA}?>>}vy9v}`8ik);E5f96dxQD%VS`D*MpWBTH|Dk@I88Mg;0&W#0iaKN#v6HzY)@2d1sE86(wQUDbG#zA5Nl#r^ExPrPbT6Pf7d#1&d6vPuOP=Wc&I6hAtc9l11*O$9UV8(Qgh5)YAqd1k?0wk{x*&@ajxKsv`fC|i(FAN5p2mUa|Lb($In0Sb}?agtwi1*-H;a9v+)->T0c%Q+hk{9qGJM38$v_Qw$R;m6a-#_iL_sYDcAtAq5HhQn%rAP52e%LXDJUQ@4|-!Sfm<)0nR`_nEd&PWmHqm2_X88GoO{Jn_A}jK_M|NF{8ogrn2A^JxUVCPbWoOO1|(bD1-YH!ep&qkuL*?_@elG$@HD+M*dQpQNHIQ3djC;(9r{|X0Yc1<5@$00=-2TgP>~e;6%Vr{++c9N+{RI!$2t-SiRU!MTOwC^s?^*!ygz!=Y4Cn&{wM*EiRBg(n{R6Av1++>P3#O23YjhtHMgYLh(|V8PPbv@jl1AuYTnl>1UdW&wJ_|QxAvI1^7hhMbD`Tv>}EhF>l#OdG2RNOGaP=I^eEK>Ke>5En?MH_bhy?BK?Wi;e*eBfCyQ09}->yek%VtPw%Spbmm!4KfK{5E=Ge=%Wc*ySj+|nOHa*Uk+i`g$3s$LMlrx|(6@~2?WF0WgX#*|DK_LB#XBs6C|&z#U>C--?j~<gp?>We**<;wtqXocN0}InO4RB+W!}CI5&9d1!t<2BS;WjB6wUAETGp47=5=F;Bk&TN-fV0`N?f4|aXB>T=c;G$pzQ9KhNsO;aWh}R*Q2oue(++x<`nd`g<O}1RvMS>7ZfVs-<4n<ztux>;lRkSOy#5qVY`}^y4jS$5|Y@s#DG4KSo<L5$0)fPhR%_{GL{7|h8xvek!Jk{{RNG@d56LV{w&%Rr@bQ>-ItKESQ`)t{;b{at34giRHWUAS0o1`o>hZudx}kb^8U`92Pft4LGKgU)y3LlQ9P^hRo$4~PE=?y3K&}l%J)jm1ugm(;9f=wkN<t)r(-2Qc*X$av(+JqJ8XU1(&xb1H9`oAU+WgI)0yf~Sfdl|<DZUK!lH!E3Y!m(5c-pj55z2@gEoH~ykz+dHdoUH2<Vy$6e$x){!oJEPVEqgF>56F5Y-^Fk*e&jbDo!YuZnw1`5z|DloP^c=NSNX<^<DbRE{B2=mU_0Ka1~RVK{tb$Pf$F9uWvYS0c3q^fVT98C_Q{k~F<}9#dBr#LcZXCD9zWEPyhI2JSGkQ{Ku;h$Fx@%sAPd!wr>>|5GcwHib(uTM(Xc1P>(Mn-I0CPyjI<AmYt;`v*_1Bi{0Fd?+y6W4hPCO3=X9iFOP9hVYeUO;~HhiQhRdrei6ann(QHi9N3@X7Lp%@IbBMBAH@hK*{Ap#S_QB4ZQiA&(jB^RI(GUs#MHxxKon=Ou}2$6ex~aDoBrTjaK0I)7^%Vnrw+7=usNR7KLc2R1W>+$}H1p<T^f*ELun}t9*zZ|Dy5DX>*$A#?d*nYDG@nRsa5`V-e@-j_=csm3pj&-4RPTicB6Pxcb@xHK(sh`&M;Rcf<{B<7*8u$N>iQ1lm%XzzvWT4QB)V*;r%dSw9ujKoncrtpMNg8dCL~n^p)lHmfTI{LZkK{=Hx!v@nEVXn@Vw6c;kb^&i80n-urh`=$wq2t@68=*#51vY0*{gzRv<ZoUj*tF2bE@`)<Ipz6r%I7IKj0=(kp9Ljx8Ju$vmwka&a(YD6a{IbK^M|-h;*lefLQb3412i`7q#SM37n84yi>=;1+G{`Qw>Qx)-k$~`E=G4L^>WuIo0dhw=t}eKtQqBR#zdC~PlaMw4C3{JX+<~|Tg`*qzrf|U*E@$8vd-??iFh4DAO}V1D@}?&!)?oQC(<+@To<+z;XWd&{fV&nCUpwE!^(+>9E^IYM+sLPgt)+<LFq4Rx=kYoWj9HpuB>6`Z$xuL=IP^s12B8qT|4t-J&et)+U5;EI0kwv{fy&KM@)@8nayrags7N4-d(ne$vJq7S0R9t*GR81yMFm9fA@oos#2<4G9c5!niQrPsi%4T^&Qq>%m9WF!$p!h~(Ild*C!oBYJ1#LJ#FjI@$OA%^u4#HRaM{5@iTUx5#v&6qMz5y3R@e&)?kRx;@cnbp@7$ADeVQ|4lY>%xUL_PbI~j%RpkYZx_PkhW^-+AkTxLw;`Yl7TmHg8qlr23Wg-|(C*k8Sptt3cE(qzp=GHLW~*<{@5$empd=qwe?pe^{5I&nGjC`Weziovr{pzmp{ig*ErG8RPO@Po_}<K2WD+X;!R%VWhTb3TjEGKC0@7(8)dnu#%76j)-62W{lLVh3qQRR%i<Cm}h9BPHgTiZY}MA{`^6;@EH<^A?RTR`ELNqbn=?J6tQ>WqX&F8sHFLe66<q7j*2x<(xb>Rqfr{xhc*1L^r>-I>29~r>5t!0#HqN2rL^pO2iVgmR2@cHe1l^#t5JK^ukl_EM(9#mOz+aq3dhlT98L!-Vma%mD@%Yl{%%;9;yD^1nCU<8T5xCXB_$~D)m9k`T0+}zD^7+0|>u**7bF7hdY|9;8N;4Jg!9(-k{-8Mhw>`zL(${7Ol2)4)2vFv>L_HeEWb5&yu<{KWFvtM+=JI5}G9@pJW^!0d&6*f9wP-AzEb-NSaQPVUzCMH|>%g7N6QZXc#oHKvkf#n~zZ9NLLznPbW&bx=QkWQ#=@^HE27jH&vFBv|UZltVnk{Bf%7_*Xq{H(&j)LTkCv!8Q&r4&UB{k14r<Xq{`)QWQ`vHGSO~X0%98nr-1@gP?2{8075PQ45RfyCSU;;h+LlTiXa2jr?x#xu3;lUGF*@wIA9$QFY|OjhPhE}aiGdzmT3_l>mTgafJ06*Iubu9Wv~YS=#3qwMb2a$8vupVs#kD-zSs16$e6#E5mW^-(XgNPsJ2I3<bVG2P^a7`_@0!VR>-Tjh8z*ws6^fd&FA+7;ZnHMO5CzYwxCG)Oe{NHUgIlJ15`b&uvc<lh5<6jBuJr1a2Bz8pp>K$?y2v!^_>g+6>=BAi841JSdWui$bdtjL`z{d{2+wB+5;P4GdHD?E(Kp^69%?0NRORrH@4RXb@f^XqCWhWwLR>jcC^cy8ewnnz9JjU2yer@lKt5S%nF{NnqUD2ojK@Kkf<>O2`A*;1G#Lxk$Kv_dienq=B1?xWY7w9V@=+BZ&18H>fej35A`4inK$GpgThQ1AV3jXIv3hyx=n<z>l&6(0H0x5dWtkd`M2Z!L{e?kWpC{QE5dtvm3Q{HFA(nvD2!<y_4eco-Xg~@NN0DLDH4k0l<?Rs2qdgkdx|3Gt27OI<z{0nqUl2+X5O)ng!iy63VMJ)tG>C^8KI(_YH3k=+e_+92`DIzS>U2?5kKRo?MwG_G|6-JxMGD>nXC%4B~v<&k=YrrTpML*anE7&`LEK}E2&Lv&uC5Fx?R5PAkm2L@I>0LoukDIAi*!*XA-}X(ldT;NuW`eSa4|0HfKp=ZqV9Q*LjXiyX^fRt0A)Z3Pt!qcJUh7i9sX;#}A`ql7VvR?G|k3{jdzZK>&a<hB*F3jwq<0AwHaO#OZ!V*dV{G8X(nlVG*L7>|~g1^CIDmv`<>G17_#}eC>@mkdrqWG*8L#hLGrEBg4Vh<GmsG^CxV&9^gVvuRWwtrP-%1(9d`+5<W>S2pw-Z{?MWl_&$H;adHSjz2l_Z>paV=M;@!Nr=N%U95^v0$d`$Ij}ol``9K~nN-0H9hWY1Q_9PJ6>(=w1jd5oscCu~gTyR6S*INx@&>Kpjg&K<+2B2Bq1n{+aJMq=ix&_`K@91V6YSuoP9+6n)K3B&<G5v)w`FT>MYV5235VZi=&GIaX=WIkGHH_o}OqC(;3`8((h;eja4Bt<j(o4mmF4XU^p@ff+AwsFBOXwGV%uw**{2aU~4<cX}lS1;P2y~ARmOGn*LnuStB6KmFF~wya)=sSL{ALHgaWmN0fN_fom=<ljzh63ki*zP&sA+|iK0%ez%}q}*m)U``I+00uwJ~WtS)9qv)((y#WF^#BVRSFb*y1w{GKRtS-s~wHT8Hts{D3{vk)1$QU@zp1SP>S8SzFr_LToOe6N&}Y(&A<C7L9m~_oJS(kWMZ~qq;5hn%SBS18Ze6SPhcEz*7t6Ix@1FtBRi|N(p0ruE+##u~GHv=*nC!Y})Y{f!UH&?F`<Wx0Sy!VN7o7RX>Kk2!*A9LQQdohf}_^5^dgqQ2n~*IU&Om#;F0_pd<AB@6M>u7!&~sI*t*(F;efQGR_Lk{36@(eF8Bvp%li?6lxm1H!X6^tM7b>;=42&E3BXVA?eHwJXUwoR8X0su2sTRSXf;M5oBvV5EqNU`^r$*&(e7x$^;zP{8w4!gi={8#4jQe_YxaG&;nJ;P~Q$2F$e|2R@sRMM%j*-#Em1MUuL__8{vU&pCE@MTwlf2KQbCC(j8jAXF-%9wtTjtKEuXEd$?R`&8E&9OjesI$f&qG-$9(hS@BsNJFUxn#*$pY2xk<!=AuG<5qNr#U$wZ;#0+|NB$bXvBLIKZ=~NlgGaovqJSO;nM~h%J95wSZc%Atw+44H-C<_wt<L%%JzD)J90Bu?HdUt*1J<CGslIUPN$rg7gE>LOQd{kc&Mdj^kWn4d4w7Zdj+np6Dwe~8h$Y(GhRuKH639WU_4Q+7GF;F-XuOhs>gpijL2uigeKx}#Nro1Hl=FQn4MN%`be73TG%Iq%DjsAs<lRLx+mmF7J&t#V%nmvjefD<K<$TAVB2N4lAd#3sn$nhFS?vXq*^?LVr5ym`REd2cJ_6k%yur|=6Nb|bTi;Me`RYR{&Hsip4_~18j0U~9UrFC)gHp-jI>KKzZr0R)R0JsS_w$PBy8cfg!7!&<q`LFoqqZs*#j`+V)u&%E?Ae3ss(yrGMJ&c^Z(}yA-2cOpc8%~BltqYrNLM2P7v<%o^3%-w`ifR98C6s4sFB$AhkClkL*{lHdb}#+fcWgZmx7&FD=zv1dyk$L)QUZVhRA?Qq#;x{$)5vwR@qBk~_Q8<#<01?LP7Zs7>!R{UWP?oub%rUX3jyIUjidMtnvJ*&iGLo^gJs6`1wRV7O1}?6-trs4AQMUQnq28^_{-nh6#Y;5O5A+^ZcOsRc=^G|{Mj&%HHOY7>WfGkO3YQcr_u(3eAnmh^-CTMTCw%_GdbRBU=(1l+65$fa!mJOqL_HrD!}l;D8cC?<B@dU2B@mgT$PLZA7vzd<s-m}_&1bnS`FTJ2mAl}-cpO4X<ie_y!L0P3>j|+EKP<OzskowcF8>ovZ0R-W@9iBsGRE&Ke1ijZQLqcCMk9OsqU1`v+_H2K)D7~;)K40We=7>4<qpE_dCW1qy26$J3E%G%2JPOij3Y96H?yfKoV2=bBq-;rsev$=R!aF$oPd``SQNp&v+Gm*lv5wk06KPONmmpZSPwJ%_~OdU$U^3j>Tv?2IvWCoRHYMYUVn00arsJ7Nvo6F;dH>UlgjYJ-i4{BGgnix=eQiH+&MYXldYXW-Y(OL~mv_TV`!TFZ2{*eB+udyga?;h!8#L)~f{7tHG93#dKbb)@465UH>bHms9evt^kS65au5;kVc|I+)DferNc2SK!FfC*6R@bRpxGZ5^Z2pChttOz@m~;81zc&aa_kjs)nmZ|Hi@mNLy*mw3)(ZSaw66a9g0qCh$x*?MlvK5tHdM{cFba{IZMFx`Lq-P-(jDDdSGSTZX(6G0*R1QzQ2!x!+CR<vG?E?<~CL0CYAbr_7T8$^_r3u_$uH7;yOQSz~2DD=1*2H4_{LBVMQoZ;Dh!35<XA6swmmJ{N%&iTKB+I>v|(%zb0YWx?WJj>SADBZdIlhe+tsGreFMhAS+~^VNP<P8BI4R~02Ydyr}G!F0Bl(DDH#hIEBWKGo~32UT)bC15V*o$2|`x`xBxPeV@HNMHm7g%bDO=|Hs@lEfI6-z1y(^FgsRqiom61MVHd-Rs&GXE)2rNo5saMV|(71=ETdDmTc(J2|7$s0pUs7s{gcQv7F_ECHsOU*BN4yGgQ{C*{cx5`D)(VmxR-5X^-{fg^yhXDqla&x|%{-x^jKx}6wmC<YH2RyYsAMh_(9{vWDDrfA}sBjm>K+8l)A0e;0gwi|U_)$+i_Qr}S)gxh<lq##UDV4ak8!s?RgH4b}qVj)oojVlYP)WV?PjiA@y$=Y`pM;M=GIzVN=bVnd2xr`3@l8mZ2<CXz-woOdbo#^91*G&{S{PeiGSLTqbYv}OiCZrY2zJf9x=M&+HVj_LLI&i2y;*p~+%ylP|B5pM`fp7ZCUz2yytnR2`yG+wzwY`fB7EVRWGVz=JJi?9ddz)z;_{e|WccksGzSsG<S*6gq*KkXX-$AP@LI0%>9$oWEauk-%FWyTZf;WjDW?KtGmc8$BgU}%9zM-w`RgJ=qqDF>&GNvP1N6@~VK{2MolS&VfM5d>3+$$(Xp4}-!<6NhY<d=YpO~K5E1lzYG3_EH*K{`Wz*e;FYmWBR&z`o{UygxxLEbMy+CbjjJ88&M(JPT{xN62|~Wh{>DfHoc8RBlk?BJ{`>&vjb1$X$h*%15Y~UVW+oH4Pb`H|FZJNff0zBR}PUF7di%l0Oj%5=P#33RnW1Gp*Pmnc@>jNwg$Y`N?OEhqON2vRxjV?io}6EuNp)ik9@`PO=OGDklMI=O%wVc{Ut}F_1ewOR%M}x%}j^>4Hdsw-FD_Se$oiVV`ei-6zK9ES*#Dm}VDSQWt7yrNj_2qhx}dUEGv4DQ8b@!q@HALC484vx6C@dYhCO{pVr3FVHI-w(&;Vv8@w+?`+CE`;)#&>T+^L8*?DD?~89Us-?{Urtb2<Xa;A=OwCC{ETiW7eK0q|E$My+wOdj?dCb+(IE94yX#-r-+SNy3#mGjUiI4X5xp4g>)a!w}yPlCC7^7lG-h#|&is?|OO|4-G;8B6&NjH-S7vyoE+qSUrJMt_Iwyhc6{j3c~1qM$BN0=$H8H}qz8iuv$1vWAx1hE^>gA$_mBk-D=^l!37L_55#J8xX0^^gf?WcEIl6ep}F_>OL<=#$Nw4sb(2+W;ws4$5I=Am_`xwuI1v0EaQ$02Q1KYq_i8dgqIQx#*fY%ox}~Mvr}yE48v;0&`kEr0>bH4ChMgcM_{O_Iqylhg33l*rqcpO~;zk>%4nsz6LuAhyr?9>I(2*ppe&HR37~*&DWVTf{v+AfN7uI(typF?{8OVKUUuDq`cygdEDT&fvxuVW~&e?erBYH$P|P_ZW@^JK3jopL^vn-xKA&gV!HDw^%$4dv4InzB*tZr!lLbpCkslX!q@@#HEVQ42o`a>IA;&i#E%*(Ywx+16<sGYYZb1ta59;I%Dix3&%dPRDUQf0_WplTD!mkZ1%#@Gg9<`dbVw_A+N#69%^Zh!@Ka3ADzvv`nI+opwb5y}f>h{JhE!Z!r~M5S*=rq9i5&JOBYX&~rb#tYrbzNLK#G1jrl0qcA@={;{?P6pkfV2t%Teq-l>N}mYle%_JLbd!ml#`43%F&a^eW>LbvcrBh;n2n)YG2Dj{Jm+Vk`DYW=f(eA&aVerS{jUp?rCQ(!W0Kk@Vn;{zm$Qj~bd@J8Mf%WHpqw)CMuZ2$X_(x@vkrlX+vJZM)Atkrj6B728b|6tnz`2{iFE&%sK8L976d^P7@!>MWy>6`#S}i86Mq0}eb6!W0fzmr%X2K;VOE_~LW`xntgTK@t|~!sJ^Mz%l&{@f&za^R#R4oTlZ4Q^Q*J0H<47fj6;H*28eYJTCtGaZ~=7hjU}uWEnAt$ADm0I*6-RxA6=!z!orpdjnkxA2jfO)K5vn#5(wI2nA0GOw452(gith6kG%5*OK`WiAlW^a@72ng>C+Hwcl3kgB`rF>*FDVZ|EM)nz|QWwba{>6<x){(<gY{D8!^AX(60f->hC(n??>=&4QsCpk*?4OBr>Wiy)e_`(lSSRE~@)aL;#O5^bmaC}49#lNGs$3T6`*Q6$2I2pVGan@JnR6jmrJn=S%J4QaG4-_+EpBJmj;Wu^DFYyW@SaJR_JZPWTfU+QrWpSLIgN(kThVlX{$INy|K%j+l{GSa?AQJ+N#34eUO0E{r`^1VC$$dLL-Jyto0h0yi~y&U5X-_v_h*oGep#0D@TZQNEiz5ZZAx^`2`In<s7T|kR4TZoy5n&Zkwv!a5pT*7kfhtPD0=*DFV@%a<nDR$MC(wKox4FZ~M^r!~kRs|BaBKDLH-?1tlLxBMq<+xNd6%56vg<!8L6^fH}zI&aof{d^p+BsaJI*CxDrzkpk$H?BtbJ<&4LD@qrZaY{+aN#gp*MDA7IC|knr!3ii77;BvRYH+HSkwn#5ff&itM$4FIxk*LIsdghVs|V~G`eWMZI0{}%+#(12o`E9xm<dsPA&I{=r2z3#L}Z%KIBx`TIa*FPyo#BEwIUf?rG<_Nj^;iUXme{Ozg<H<mqUMn8=Q==_!!PS<feS+&XE6M<H-`u?bS1ec5R?UY0Hw78$>;)M!_aIMZn8ugO!?uP!l0Ej%M&b&sAW$Lts0RXTXkv?K7cFEr76F#T-(O0Ht5DL{|Q1z*B3`x1tKlRWYgT0pC?h^y-7n{ejW114+lM1w=l=+?cEPts9cm*cxoV5u5sOR!PO%Mu~jklN_CAo$C3*d*I)kZ@OE;GGGO3?@-A_hy6E9NXT61kgSKWD)NMhocCBkP6m(mGGvkoigaDBMu=g79xGS8rT&G%M}ja+#w<)*m8Fm!U#e@tQ*B<IG)1)@oLZ%M`QWlMB5u+^fNIFwD@@&lb##f9%PO#Jh~N6S3TARQ4AM1ach(IN*f7mF9%BG9Q!s(n~Ctq2!2AhZftum&zs3%3jWD^hF7$EY(>m1eHOgPjl?h4{^56OOJNf4uBOmBu1iEn+Rm+?fZEsRIAAYh(XpscxM*GkKazOp19pn!#$3yObA>p2AZr2rxhn{%Iwqt_3q}SiV{IMpwh&jdS6iCs1w*4IXgNsBQR6NmGqDZ>y7&+%uLJm1tlLnJT?=@A#8)F=sTK1x*gVqCNV7N0K+&N44&8HzBTrMC#G6E4StCShI|3sTaQpz_*U$|r%H3qC0|Rmp6=7*EE~6StZTTb8KvEHTNIC7fWAEfyH|C`I*I5FCR!CTX6)Rr_Rn?34Cj9wqGMatgN=z1LuSL)Fg$1o#BPHoC>@U}6)Ch-P^CeAijAjYC;pJFVPD0DOwGba~$NKKil@_^D`sd~~eD?t23-oh%JMR8&6kWSlaAA!eefC)whWrl(H7yTn{WUz~2?uQdcAg=Kj_bQ|SsF;Fbs87S@nfWrafo0Bj4o91vpbJwe9V->x5v*Sg2+}D?k8ccFq{Ny=6SkykR`a$RJS2euLoEWjg#<4tyc0ltgF~YPaUKjpZIPC;~^badWF>N^J~rq;9ax!obYHWu=|b&)F_e1I@~W`3gOkB&;xF_xu1o>H$;NImTBM}kAU&0h_rRRgnr0#CU!$?Gx+izZX^_L3XitwG9Kfs)k(>^C>q$H3{@0P5Hdw|&j)!RFy^Re8$lA=3o>Fv5IqLSji`D6dfKX1FnwaEJV4RhiFdOddm|vA)^<MyN|>4dnuh2T_>L4ZI^5%eQnnAbF%rtSXYR#3U0n4hSp2o{m&e7^$1Lb50_cMWXEEYknJcuY=q}^#-Nqa^Yb%t!;=r4L*dFUy&_jOon^XS-*>T5DMHdsbe9^<ew~eG=(pq+pgh4Z}y-;QN>D9WMh)Z=CJyKv|H?x7mn<wQo(nrAh60^JXW_P3q3gXSKc|q@#1sp$(J;vF#w(xO`1Owt0qo3ZEGxGn&5Hydzyqj}6>n)(tBl!I+=n(7-b|;ngu%p}cQS~`X02P!L(rqs@L!eeokq&`MFmnrPBRU*nL7WknhYbPesQ+O{*cv_xZO)hOhfCRmKL|%_o>NJTai+n70>sh+GOD@Hr+``jYxLfR&fY_oqldBvs7z!Y{x+#=g6<^}mmrg?`(rssVvCksN<d08t#-*UttUc!c3<yHyq3A*iQsg?a<&7=<2W_aRo}i*#|qxorJe0@PGA!UexMq=st93C+_e4f$1QsV>rSVAAD)0`vp}H|$^1fb0`t-&PQG$!-F~GAK{PDbDgrV{HLOX(g?dlcg!Q5n&(43yu=TD<3Z2Q*XZyJ{dJAlv%f=g9)rlaJDCCCObOrC|!CzLQLn-2Ni6CI1MTr@_{%0tyZ{3E&39QtQZnpvd{mN;wWD7$l;CbH60-@}^H_r%FzSr$ub)(C>*m+vC8R=s&&d5+*iUiZ5v@%tK0aG>&qp0CvnH-qrl+%RMSwHamI-%ydjdnRIDMJsy+A|(GidP4C*zF?qy7{3~Uu76-J`JD^%1)>`4gIITlmtUQXK7uAgB+*45G!pHI;S$&ivlT#9jbnvO5uHi82vx!1t#_)p|GN+%r1~&a;fl9ab(xxoa?5M2kR2?)zsxTAz2C--59Awq<&t)1A&MSFz2FnG*=Z~(1mzk3(lr-{Y`K=gA$N616o6`H)B<{-r>K*z%{|Cb%C}`F*<Qkt?4ud-pQ$h*d~=DkId<K<eF>fDGhJv7JFp_by!9PFo^6=?$Nlzgr{`F`o{8H#?nPg|Ez00Hfz5K5rVeO60iuRP2IFy21x1v{Ya$<4wFT&){t2BG)v!ZVX*l)Y8DV=Xj`5~rUjdguoJ;D*7+)ihxM5L)=c2x9^a=^T~iY^n<qg<vNd?lJl&Py+vkJSH&URcwIZeE_i(gL=W1B9nZ{6t-tDkrf6s>N&F?F#`7`Uv%xiLGZP5-WSMcH98HQcsjYJ6g+I0hr5&BxYazARY^r=HuWxp=NEdj^+g%tG|d4Echf8}4Aw|*wkA+AN&rfaf86osK(<wk3S9tP*w^AH)4nHKhH+lC6ny>l7z%qt9r)ZVE8&&>r2IE^+p1h>lYZ)@B#Oqd=_YZ32x2@_vk{JUPz8h^x={@5+D$cM)CyA|lVw?+ZX$kz=JOQv_UCNcPN0e>2{pLjo`<FTNyQ#rMh(`YRv2$5_~&hH3p)RvOy?yTns_zNuLF(zB)xi5PH(Obz`-y2lrsAzk!RvgNB&Q?QLrb89q+0WlI+z|kR@0ud#M>LECG_Crp!3aJaAQgX|NaH<73Q(+Y`}JV1S>2`vZd7xcxCzPQrhSKJB-IL-WEoD^Z?}|Nyc|SNd(2(LEzQtQmC@KkxsPAgQxX?peG@rH7zkvRj~Wof#;WWvO>c1!YEstKg0irjc*ZR*IEUbgvyGRJqqKJGZF`_SO`H{@@}%H9`{CwcdT`+~5d+J6%qd$zcNu1gMls9U8O?m9x+!20Y`;uQARn&0O(jmYV2UM?bLECCM4pnKxxl~j&92)6tg}6To-L0IX`}g2Z_FSGCjN@%Vd#K?IX3~x&MJ%$Bia3>n~=h}Y@Tm%o{{W)?fXa%T?hayT&8gny<rCwt#q5_RUy^T1U$ikiJDC+TStY{X&Gz{>jznFGj()!l?b2s=Zo7FX7r0sqD!r>aVyGZUsZFn<{E!dT$<3zShC`}k}rO^j3Wpo0qJ#IJkI1nE`<Q}YIe_vvEvZU^`i2JBTl8^<_?zmUuq7Tq=!7cpqaE&IUs81PG$A<;xt5_@CN6v%^Wc&=45VI1NH2rrXm9?#b=Qq1fQC}h_CbM!U4&G{p)Zw+&OQU9$qD95-o?pHh9H@6y%#C3i4znaJb9$+qnaOJC&O%6Ot*@AYeFtPShlFz56Czv^`JC&<SIu^{<Nr)CH89jNya07CJ&U%OK+_KrDj@8z!p8xb~2TETLVe0c)y8qmEH8g*02lQEHj5^To06_i@wq><*LK2cuP!dCU<(8z@FGTwTTp8I|jEkg_Qj*~xk1NJ!RjePQ@3pQd$xQcnb6U7~t;nmshQi!J=mcxeo<mf&}(p8~AaELpEojOTHo#D~o=QrEH{RijXyVkG==HflAH2{g#R#0G@5ICR+zh!F1i09}l+!OV)8P<SFao0jET=JsPn)C0!-b4=Eo6Q=kXe3Qq6fg{xi_M8OI=d~*E;zUBdk+`U8gl&?Ta2<$J+S~1U?$$sLoimIw=GVpnK0hIxivKH0VS(gAGV7KTkV($1)=t851VFcW0EQd<-<F-Q#?7O62J~)ybo%p0yEkGNfQ{G~<xOBhL^6x8*`x+_wK9(OIshe#B=4#v8*uuM{BY1}dF!vKMJ{RJ&9MOb#y8<NZbe=m8yfzs+-}Z|Ay*&@L`|*I2?<u5P<D@IX_{2<!dGbUh!IjVOu+NL`Y1x*d>Lf1($QOlSJ;lT@&vJf^fK=;av(UQ;-;*)ONh?oNZXMa%c))GGQ}YpSThuM@h5MX)B^8*2YT$V4SDM)G5)zwy3^khGM;-LAA0iK>|lk-HIcvspO<drn#fY2(}V?!x;D}Vju0DxkB?)xm+#~zF8;7dcFMn%zRLM?i+;760#TM7+*N-<z|b!2qK}m-=tSbVWh$_N6TT3?63&Z~7ZT2ckI;d<$kPY~R$mSE|BqTiE?)~;Lkk)eCSD%)M|0;4sr4BSFphkSJki|ZBD4Hvj_VF)d(_*ksg-#qSUc^~SLk@5SV{Uf!PPeNbQ*xi3yG0P<)xL5>a^p9jvl8^gNVFP@quubs;LLgs6oQqx&Rc)IzJ&u=Th33q~*+vw*p+9Ia!-B_1b&!DWAh9;YUl7AA#IOWU<D?+7;P@GLa#6bri?-H8&WP32ha1Mb}jSw!5fj2=j%%hz;l}!O<Y|*UT<wRA5-2jXnRw+(;`pkrm*U1JfY@pmv+a3DLBUgb1lwT$f1nV^(VUX6zo_yrO6KxV$S9_CWongyLjf0%^X8YWSX#Sy`4m$9K%x_Eb|sBT9*gy@cbp<G({s+fv2+u~k&}O1)2V<mEE_caWLIMZ?3BNJL<$(`CdaR7^QQAX<p{lYDE~Unk&CzI%o7>?~;`HtK*75n77|fv^LEm3Q(SLZNYBqzSgT#$VnnO_df0EVPr&7zgTlGy@af&SW)m8ENi-&`K-e6kWPEd6BJCH$++@WJkJ5B%})t84{tZcjKB?7y~54VTveL<k`#A7~4onQ3o@Jd5wlf6(ZwjnieR#G8DRgTxt$I>h`wudvjr;<NN^V$T{Q6e@KLxQe^iHaO8lML4XV^QoT;kX8E}WNs|95c=*@BI5Y|rZl$$yMWae1Q2;GNQ?`ou%w2v`2UwHRh#=ZSzxv7qz}@ioB!_Nk_<58|$lnrhAVD>{XHg0&x;|U^2J7IVwr=)%7B_T+Pm3%=geu@EF<$6d@j-+k`3COsd<WeHYE>i2TQXwe_AP{vhGX~fh~0s}CxeF+fo6w0aO$X?R!b$_k%25W%wkqf{+<l6Zm%m*{M~|a+m#7ZTW;LQ%^f({dD>|t3GB1&Yc*mtsP`1D+SIcVf-Al)=)m&YbxFU#nPt!<TOjGj8=lN5-fZ_k%N2}Y^^dYJtJkdkk1StPfbF^YcYe*2wWvjm4)Wl&Osu^B6}XtJ!ztK`20<7>OP$%c0O6rsfvl%_Af4~{NM?>q<jD$8#2ZL&%fiw2%y3^Fr1JM|&4hEx#-SlU!_AoqkUvwLa?iXcuWr7|#D_IFP)#Z+FOI@!U5yTGvn#5^0$Uad3bXQ|uM4cGwd1^7JE}LU6uLQ5-7Wk^XsSV}R@ZJUzcV`O^m@*uks~c`16-L<1*#vD?euX3^hcc-S+HqeLBQz~(AuKdqXy}y#?-lt1Ph0E@2a68QV#(}hW&E4!2CM8JWESKAw=?PjJ{=bqFrTHrhH6Z0%S~%M}4Kds$UI9X*?Vr$R51yI(AxVoB}SE_CBsL$7&F!jV2iq?UdGshRn3$m(e%M0HBC5KNS)a*i6UEo>1-UmVZP+&Ov)f&UAC&s~fsbhBNGLI3N$9{~h)a&#81gC3e&s`hd0`8Ybsg>X{jspqH~uPFmxWcD%H$XvB<J2>(09HhwoiA<7tzF)T(9P6=N?Q8ILIo3ZHMYWj53ZhQh@M@mslGV^dpna{q=W4bN%%^$ypYEOZSY;UeW1&VHLm-DH56Bc{hw*7zI#0GCmkOnL(WY#5U-dCMY@^v9dy`Q~@$V9}h2)jX=DFj78n&JVz!Z5V<cWP?L71Pj*6IuCfi!PC)R(36gvETC^q7R%us1kV=E4ZZ5ybooFZ;?`}uAkbOD1@!+%DU}P4EjaueXl>q7d`BO&}p3^fMTN*K^V#RLIawPwkw!{9@NyQi&Ex|ca_MZ9{AU>*ni|gX8`JfirRq#TOfsK9cMB~e>dSew=4DUh!ia05u_={ngS`YVqWSVhGP8#0uzUqx(9_{+7+7&IS#0r)N3gM0h)2v2{}n=>hdrQm@Al2hT~?7bXpJLMt)8t6IhNPxOK`Qu+{F@jdYrJ6(Z{@NcttIk<8J)wrO9?3dPnyO~AR7@3Msly|M6dCP6VoY_SCC_Z#zPRv3><_PFe;Z}3wp<DUg55bOnfwYVy)F{OG%c(?NlpH1>9Q2J-#e&WQh0*??GWu3erP<?>8UxEd!i4&q-A&$VzE(tFPG7!S_LzrPE&=^DcHg%6Ds5U|%tZEKf>N5YrR>uqH$Q90!o({f0?^;3)oMc<=N5xsp-$ODbiQ3c2NqTt`GGkPGBfx+cx-?*y%?>cm4zu(6`$&Spd6VS>op-aL@7vNMjj->_!UbRjL4bd%1JM#i1W|yg0bso?=1xXkxxY7kgus9HDnPV2`sPwK7bA~v{FxF_^H7?pkXuBYQ@RV-u5b#z2^)VRHz*?NgY8XJhSwXv)~<lu;pAZX_*T6>2AeP3oxa1y!7<^IG=0jVlHQKRr<ZEtnyr-|34d)Mtiwy1T>VXz1Be8v;w@x10Ospf7O*G70W3-g03LwLNy?O@OfuHN8m9zM08ao>0N<1o-Gpeil8b8|AvYjU7`X}wCK=wKBJ)zJZcsU^DRyIpW`-w}Ftwd)eGRJ?<d7GJWFBKk#`R0;REmr3ZkM{sKU|gZISLwaFEY;b5(5z(RqyLsN3+qenL{SMAAi);4i#x8>f|ZDK?z!HkQt{NdR*FgpIh~r&(UNUez#M<uV&(?p)f%3is>^ttWSl+GimHgv8Gkq@T>?2dp`_7O(_wau13_?hQnAg@xA+pAwsv5Dw_sH-Rh7E4#w8;PMNLw&JB4Cy_@#0(Ts!f)#|IE(FBmGYWT1DEhL9df`2$Ff>1ysB9fU!0~5fZNXXa(&5#)irjDdU#Mw>q6Qw3eGDCMdC)=I>Rf99D50aQfNnD^k6i10#7H2KjxZ*-{StUx;v1NW<AvIA>DIfmx#u6G!>cjzpqpZ@?wC4dLVgiJNSO@|_E{Oyp!viQlDq?x5KE3ee-p*9Mvk%~L_aMc@xff=AGxwrd<~XZRmq8MuHh!COp(3ry$u{QS{HAnv8<HP3()LFqmqoG8-ds@YgcE41$P)(Nc69$gu}v`i9Lio}^2#bz6CKZ2ZpbZFj(2)JlTi5rDplt7B4YF1u_C?_(b+)Fg^f^(uXXSv6a+CMw4b_sOYgxQY_zcZ+Qr>zPyi-MfnY>P>`H1iRlfaF<6XSYDf9<$Wfp@!JSL@VKrv0DUHjz?mXgo*;X}nR!9<EEaCNXo&ke)zZ_T>Q4gR9s*S5Gz6U4BSDPWgYy#35}ud5h*wySO!+Ib)tQ{rokCvkkC%m|srDB2f+I=kB=?fggJQ71URPJ1v7ZA85y7z+V0m4=OD&0ezp;gX(<9mX;V9?c<;-yT~rHOsizn};DASmuU@9ixKrmAZq)+pHiye>u;G^-b3l@NKRiH@f_6;<v_2(r0%0h8IQWw4Mf+ku5QRnh>npA%{fdIUCnAqA~e>$-&&faz{ZY%ac20tl2D%IPj9^0(<LmCXuNc#BLD@&BDve0^9&*4tInuGF}@{9|SByoUa<-7KSSU#NU>Q;Nk%jlp{)K&0Hjrue8^N7iG|6a8|OkY>@<o+F;Q?ac0$nMHA<yZs>bn@yhztWuLGMg>Q2zvvgOPv0cDfd;l{Kp%#vg`E>dJV0r!U70To?O4L$i|LhQE{*Zz7>!znh>h%Y~B$UO;uQ5+A(<A8z<FLV_?yK6jjoVC3YB_m^CWl;cE79|u8nf6@brJVb!Iu(;>U6sb3`Z#x-i$B6hJn-aQF=7AX^+hnGpKV?HWr?-f9F&D#jcFYPXti;NPSpj3&}NP!qecbrTW7=xZOzkro#EfzWMb5yK<yv89N*WP(s0dclOb5WuYYkH+1nlfvL<d3n{{NY`c;p&%P2tA|>%12({|s18qHo=6B1<xygi29aNF+HtGr(y)-pJU2J(6DqfW<1uWq$5{Zn<_p&GYyvwNfC~~N*w@faKGeoPzWjd>{+#wG#V<`3OFyY~#Z<2RB>}bimwO+(kAB;Dya_dO)&j2w(gav~qF8?Igq`|ho_&QJYpJbuLUamEte)Ut)#UZBy;%iB_CRA;U=7Kj@`Q{NVrt#hCf(bS!<+=ee8%AjXA{wL_RiG{#h|cs3Hp7T70_z>(3-z=Mblf7&G*mcU62x>Z;GebT642^f?toe)yz=Ui7=?pa<Dz`O8=5qgxj=ujKo#e0+v%g+p!o1~su;M;@JP}Co0#QFAK#UhS@4aRIbwFm;q1pxD5|zyQJ|4Y0%BQWTr-!5o9KWvslRsaQ4aQx9EsPFeF4d6Po!c!P-G*EyVYRzPbw8k3r`E}HMZQW!V>L$^M7k$EZsHO`xpd|;*-V?!VY2ST>5i&CPvpU<j#H#=a-0;tb#&U(5CEai03y$Gy~3UZ=i{uRgk-U4R>U?WMZ$)Q9V*Ey$ak>GG%~=!Rnb$rTBpn;5wXT($UjTwXpka7uth|L&SJieW%JmXd~F<iYD6r`*Vu;EK_z!fz*aJkYE3dHn9oN>Q2rn+pHh9U1>?S_a%5krY1M<ckl3EMX1{Ap(}>ltwrXA;?r@{!voPco0QeTIqmLCD{dw87Uu&*ChLpgez8$DWwD?}+|t%xKHMcQ<cv0&Gkefq#_h(&f!FPJe!g#^9~wv)mYrOGxFvFG%H3u$s6gf1sbCQo5Qic`YSbD=vE<G4C_0LxR1Y7W$)^2qC0qU$rAC1R0^@kKN6%~(+S`%fa2P=XY0KxJSsmvJ>mOTjmK&JeB!iIgh&Fz5n}j0)x&$pB9w0enIR#27m2yB_cQlg~mr|ybWGWMfaSi~&0&WG+0n7o(0XAn4nvois86i#>o|bWzx+%7OorrR}YL@HyOyadYG}9YKhBQLc*HPapL|4e_7_UX4Q#qemU5F(zNl4EL4})4&@9VVSYGoMJYmLu|@k6^?<Vw-}CEGU*&6FqPNK9NR7oLLS`t|uvMq!|<R33(3BC59bp_%g5OFTlvD(Qob60vj*Mb6d|GNz$)lpS#;IVbVL<hmb>!vR7RvPT;w?m7GjyDX6;Vr=&+n#EI1@tGKL+<NB@its?yx<a^e`~Xf^u~w8`LynXtD09Y)3I}>6k<2fPoSD`0CZCplgdU{-ME)SFPKs(oOtcd54WVaFc`L+2Thu^TP*$dmQ8F!#e72VBm$yu6$s@Ly#+I^h4|b+Rcz{&v$<*g*71yy>vzYCUy;C&MLq1WiCwi$^F6C;@sGgyeiAajX4H9dDJO`3RUr{$L2p3W{|723os^4$&N0oX|>5eq>p$lbfIpuLelIm&l%rjNDL>iqby?i)e6%z8NedguY%2Wz<Rt}v)2lAR(65o|LoeT}z)7%IlvbZ=dXEw1yl&-b;_9KPNp+1fcO>IcB2Be^QOfqtm{_GQx^_5mOH5=WxBvo89^|F%7A^c^cxZ1WC`_2(E!70XqO&3^Jt}n)~Tjusnnvq&jB%<joB2K!ZN)?erin?-z9h17qU7snc&qm~)wrjMC3e8N4qtJ^Z3gnXZqJ{OFA<ukn5t)pY%e0W%g3JO*LbPqBIFD?SaONl^A!f-`c`O5Ce_MS?^m;ZP@$g+c_Oy^gejHC}poQ!XZKe>H+RFSjbn>Nlk;p4g=O$IWc&f6nj5LGrebL^L*_3MvX-N2*B1qWI&f)a4uKr7q(CcLvS!N+-aoS%QZ^4!L!8Xi0^`V+(#x0v@*Qr=0TGc~4WvW9``=<C-sg~J;4&!=fp+%xbrCgGwq&wgK9-c!(o^F{C{qvTho|cR6lO17<OvK>I%s7fpJ2n0m=Uq|imOZk59BD&*B1x|PRley<iJXQ+wBYVV!`GNZ8o48-n)$|jyEWF{rn%!4RL)$+>q0$+Dhr<_?CzB5NoF0((fiVE`(zFjPG-hQMB6r#873nVw<eR?7WbEQt(jyY`Z76jWNA97Vo|u1%^*T<E2dPi<Nj|!mnsv5n;E{Pg-vrprp!QCIhBdaSEs7Hj7_rVKVu$kh(o2C5^2_XMdVG$*u7MW0W;Lo9+94E^>umuBvp@7I+6T6jc9Ds%!`u9JvA{pE)2D4beSfvnTEzB8eb}AF}w8+&GagokugO@CQ}Z(O7-&O2@WOB&Q;c}JSNf;Eow43x+zPhbdOszLcSDvBDRsf?zGkU3|Up`<tr6Yi6rtoGLh2q7*w9jM`)QLYh*&|e5e$cN~YCzLt+`lG^$*WVTLW5lD+e&RB4`WK2s&(*fW*aTpr_R#2(f$4;qbfKPuLljuQ&m44PIionKv|c3q!2V!mP-iKsg9j8xg9&J-JdI(qWgsiu6gJyIN5pV2?##;yow*0Z+R?2zKzS6yj7CnyY#b7DjoBzn!eVf}cG5M8Sh%DSlvZK&#SiW;Zh<<xJ}bXcb)E6-syJ)}{N67f!1eKatt>wF>~)S4+nGenArylAd`ChTV;3f{n}eTdYGOh);JhSjO^=&{h{nV1nLed*zGTrM*~B4)U~7(^nyOj$@fU%Jr6sR)WxF@!YTtfz35Y4eKcS3M=4tb9wRPR6B=M5~f;JyCERBf>_}&8c-x{aU|x_vCNNEw6@TiYh)OL8-_#j&L)2ko<AFRv{%*nM=nZ@}xD}Zjpxt7>Gb7ZH2^EAukOW1Tb7o0_cE>5CX`B0cfmwSO5<Yz`>ye4m^0^PyzuU3;@CmAV7oy2mql(zyK#i1_;Cg0jzhSfOZ4|$b}Aq01FCTV0eeK2$(|_W&jBX4ZJO^fTm!;;UEqV1|UG<Py$ZE0Va?Dz`_V56tDp-IACGHn*a$Td@w)(Q40W=E|9|xrUeTl*c8I@;Xd?y*MkFx5E=*}gb+5^VFwZjC?FC5U;_Y5I0O(c0u(@CnU^TR1OXT*rfLobkzYp0HKKzA0IaZq1{q**K?Dl4HW<>NG8hbgfi3WWgjzTZ1sV(oDItX#=o1Sil(2!Jf(8y#m!<CDJW47|mhNZR8osQ)WNna`6hg$7M6pIj<yVcfH@8U2^NO;jS!Mjr&~H@z$0oA5D&y4}U$b4OxhwHS&v;h)J<~Kj(PbRf6lLP<kcOK|CbGEn4SHu<)1ZDM#wx;pEUX7ZNrm(njz5-X7<5`y`02wHANSqVBSlLU@q~=xkw8^5^Qs>sD%$>XRjDGD6PdBo@{utnF&E>kjIyLPBhhY@GG|KS{ObJcsW^U-&+bv(AC@NEuB$67TxaGQx*>ThQ=bx%7MbL|R8>wQU&U|@8H*IH<*0GYsTo_OScz9Hh+#sO2iqDsk)*asy<woMUUl-R_0(eg(uQO>Z+$vNAzG0H*V(DOMmJOQDXEL)kr<xJzF*kFsE5p$`l(uqIX@z*x5k|@QEXv~Bs6wqm@1NFL)<=%A*e(x&8y23^Z?Uz0SpudiNUBS&O<d*MD-NmN0T0y2#v?Zz=#wu24WQhQ5eq<U;zNY00005hk8oNP8)G4thFge0Y2D6Z)S?SVgf8kEn_NQ(7^Osyz}(3(MdqgHcV;jWp7D=lt7v$IQcvylHk%(vEMWPcZD>nK!WnPP}E|2d(2^K=<Zf4VJMUfa<AZsOZY`04~dZEE#Fnv2)h~=PK=Nr{a)TxR0lTggu%Q~X)$`qD`5!dS6BFfP))K(1a|5|@AW|2g?i5}uWa`pYo#Qwij49R7BqDUU19=GA>2BtYtj)x1*UIf0e#N_;;NmAEUzZ1iOxxUf}^T-w~!g%yyZ5Rd>lt1dzhU<5#QiatCfx$CHc^|G2FyFK1lxqYxH6$8wiXds5P@f4YOkIt4R>Iy@oZy5zGVx{&%Gfah@A$t<$mXDxdSQrdEzJo@H)I;(+BkS`%g(OXf|x<Bh(>kP3E|e>S=&a<yGETqe*LX+M<bg>%VsW^T_x<&bh1foSEiQI}wR`+rlMRLMGTb9e=?Q9dBr&yMEI80JAI%|nocB3a81p&J)Nc`?$t><3)*cY<uJat`U8`9L`6_^2Y>a<xaj2-y1N=k!VsR2#K!S$tb_5W|dj2F|i1`YwyV<MQ)h!ha^&_rd}^aF$c&4JHgoBKS{TI((dMRn0IAJhhXVv7%bn))iWa;)8$}MvF-JCzz2YW)F)O-`GFq!mKTi+_L`^*Z7=!K(Gm7kUslp8Hn(q>Pi>NocRU#GO~aQ0E@^4VzYP50uexupAnXy5FNMUJu8{D)6p=txmK+#H*y&bOT(W&3Uapb`c}unmWGhpx)L!olLO6?f<H1dF;FE{`iS&mLZ1FZDY3Kc#DfEWqURE=_<5mUu)ZaIk^||hbWEJWz0vce8*X*b{qxRcziM{;hsBD}`-NQ&`_v3Hx-yG0_-@(iX*xmVbbMlGsIf?eat@&%wAHMcoYdHbt-S;fK)i?vf@G7Vl8(+;Nqr)#Hw)MFV<ok`T1LfYiQ6dWQDai`4F!B_r$n52-?2+!3w3qH9kikWwJlD5ba|niT$wPY>_$97frz}A09F@oC6x1K)wgZB0DKeCbfp8AIe}eO#LJtPP}%Fi@nwq`TcB#i1)c1eOFkq}KWJuOyM61D)Xj>me{)m6SZJ;@V3=@F<S>lxd_As(Gane%S^Cjs96NaZ2V{FBaD&zou(#SunAS~=)w5xsV)eUOA-(<jq0SsTvc3`Ethn2(V{bz4tTPqk0hjM|yFn;l7PhYZuWidG(5;KBuGr9V7|QT$t84rc;m!5)Un#Z?2bwDiyq2f+C9$xMcUTssXS=@n<OZWdi7ESNaXOyEXDKe-xXvV-_OJ>im3Z>Bw$}lDK~`!i^h50Ik6Kr*?4_(?vmiy+aAujJk2|6)=l5n44vbzBwIoIO#@N7|68R-HZ_dOI5=s)s%xXnt$z47?Rc41&41gJ8#%Oz)G{ljC3FZ}!F`=G!XaQJ<y~@@Fa7GvCgCRGSheg|Yga31IG$sI-<P$IO`AT82lI}&!9|o*JlHhq6BvrBN@7=~Ii-k_DxFy1Tor?8O+F_kFQYmh~LkpmRQ$ba`<_r~HaZx&b{d9c|VRtOcX6y0a8(?TG8qJBUkLo6OB7`~h5t`FZv!AOh8=3%?red<q@3BuoI*Gb+a4HF+M~xPGNKQfng`*JQC_$w1dFd9q=SwSRpf^NrU?4ybs|U}QhreQM+Ibohx<f+&J#8A?a^v`ML1_E`Sl#e&5wdfvNiB#FO2w7r=|M{-Kj7GfzN$mFlm|{@d=qrn$<cfK44Bg<ikZ;TB|>|02f<ZS>nMyqwn=)8kANO8aFI2Wg+*+xs2`X$mdo5_LiyC;je+&5jYwBbdPg=qRwK<Er(qDH4YERTxh&#vMP8m+S!1f~p9brI>rng41r^dTGIlA_0cpkc=|f3k5drp;giErW@Gla_LJ+(RcYH5e<ULggN_5n=6i*<4;gDqQ$08$JZ+-I5Z_W}{cA7LW_hQ*l7^g*O@J+BZ$hkQpPl0{JwZWn6Ac}LNZXCNR#EGErnJQ|#_Z#17X|q{^aDzHEav4Ku_#9>7vYa5X5whrMl^~=nXznP@!mVILI#c#@aFrMbZ*4e;%#Vvu0c9Np`5mIL9tnowu4NEA_y&*$V&egCQ$)NU|25ZR3yjd(!&*FnpqbJ<MfAw3PuJZBz`5Bw+`=6q0O9UmC%+;|H!~KBcW&VglT~nQR33(vLA>B;>PNxIEo_m{#VPT3h$pu8W|<<3hzYF_NMIy)>IGra2Wu;wQ5%d@W{;?(jA&`$ZYhp9GcZ{y`K3!e>IO*%N~*$K24<#;wbI7S4LyM5-eyXgr+4ZlVRAeU8vSzI0gnGsgEtx+qDxC|Jn;u4)i%{*Vd%yo{H~nzh-Z0ZZ?o;nV@Z$>c<U($5LM_=$}Zl1yxtUjOluB7u9q=`mdwZ*XqjcwN#kWN8t})UL`+7BR#QePH>q#>f!2}1Ewr_<p`WYQx#;g{bIb*mD6_<ymM~L=>nZ_Ckqw<%1;mL9z~x;fu}%AxzEyN9Tpq601O&{al_0&q>}&#An&f<5LGVD%<n1(K9(dEU88g<)2QCnUoS?`~(g^nmI<krIgISg3&`fSs%xE8Kaezy-%fTWps4oiObya{nm0K*?^Dki;ddEIdqnauFK`HZsoTf%>2Xg8ONqnP{+YLA$loWZ|sYq*a>RD2wNAw;@FnY*QpjSV8*sKJ3mvN*Hi_G}jt$K)X(DSQyf$6kAwg}?A_m!g%b%))}s)qPOyjOa0ZbQjlGO{j#5ocE7k7~FoC-KZBF?@mu8@jS!YZ@!PsslWb|D62Oi~yC4VflFI>g|i_l2Jyo!B$A1k&=;r8EJqlD@g9t0kHZVy8MBjhdkg_tN^ut_YCgI$MqjD)bRNotdSLSpNtXVdw*_A^?e2<=^q#QCuhOn(Ij#~sgd$yE}?+~&SPA?;MI}P1D;*fdaRsZ9-0&qO;ioK#nCxGWtNU|wjVJrLwT(Du(hcFWefPDqvSb7GVwbQ)+wGb%~CvGcr9XIhOj{2VqgbDZwEsXlWK>l^t(t<ml@f?hy!osHOtjV$_RF>lvPpuH3No}gn!N;nH?Q)`qH%1ArAJ5m62u)+J1Bk$PE2IaI!&D5bgiF0ZbP(PMNUW4iY4+IS_n41D;?X*Mtyc7=DiV?QFwl0qC#>Sh6JZ+HfZ~!MP)t`B<}{t;AZ#>d{(^<%TH5zzzydcBqLQ&b|<p<|c}N5U3)atF@{f2?1(AfX6FagE8@g2t9RM6ag1`c3%syfH$W4todMGi_?AS>}3TsI}9+uu%&jSJz|r92!xb1V~3;~<oE+OE}0GKvpELP4yQW$@3TkA_KeY4bK%rF*0M(YQ}7~qNb)uX?beV6N2ic0s>-Kxg!ac99EI|j<(I$VVnyH13`oIM<?x@&)~mdhCF9=WmCC#s_omv^5-;5&UXomxi@4=635iO3N>?iBkRZLLTl?fg+<N07XNXrJldc0^oZMDl3^MjT$eRV8cbPQ128n@R2w><%exQoCfL<g>hCl5V3Cb@0!IJqAe9}!LnUI0S^9d$!EQ!Xb)k6UU6IgCemte#|2%_G%y5Uh*%Z)wgg}r$pPJ#6f9<$>4Px}mbC_%(f>9JVx>=+g+!~|P|+E!xF3gfRX3poi>!|LdTMziI&NlXmS4R0MGp~}Nm`GUiL7BIqrTVOreOS&A6@F&#Ia%FP>^B0OT0s5z{>%v7b7bJ@;ez$d*qLA=dQ~`B`2z4uA?5Jj*-^sABqbo>8n<MEpJP{fiGWB`VpAI(qfKArlZZz#n$HIZmH-xRkbpr2S2@3dy@=IjTR!r``G=fBsqS|+YFbo2u7`tTMfwl_~hI&bo)#*ES@Kt5n!yt#Yh(NtmxafpLdJCiwAWfi=F?_F53*6c!2eZ*6%B&4OO*H{A3aE2QhsNRJLX(VE#1vtmMXtD?9=Q1)iKdnX3yzG<r;*1Q0aIBMHKayHAsfo@%SOlc7Lr=JU#lk&PA@C`$4Pn!N|jLHaGR`P`CJ)5Iq37mJJx5+ej0WDq>J1DqezrFG`3;bH(Av>lD98<=~g@;ABJJa9G7zy0)f%J+d{_<K-<0x;O%T;J~IMDI+kcQxRoy^9O#PrmqB}L7k|PbuOgmL@c$ly2JB@yKVYXbk8kkN3&i*bbc5=6rUFEKPDbdI4?&716UUl(>aUxlmjy|ZP_F~&(MfZ+07ygugzPNMnuWPB$L&<O_l4=9Mcm?a8hVZ|Pmh7~a9<;4-XXLK9S%sb>#yoZ@U$ry7Md8*2tr#sSJ~<-0B?XD?=l$N6gcDaliTo0TpIP~EmU=|?5*q4KFoXY4ZC^|$KVZAdT0dHdi+!&K}I!_a329mEW4^QNpHNx)Y}|)0w9Z#iHFtqM0t*%Mvu*@E<!$sMisK~8RE+9vE!`nBhdZ@#ua#L+T&(+4iahOD3`Ei@$67Cq8|}T6Zg$YhM$>^_P82+h?B;Nm&ChJ4-aVX?I3la;j$4b7H_{(sFH^{O0xs$2(&)*X>&ZMUL4m|?*&jGO&#cp>b74WW~4>j3~`WPc>_0h_Bwd*382vrpDqn(ep0FEuyhLd$7dAakGjEVD^0ss=0o?aK)d+Sj37f-dOwE{vBm90hug@ja_G@Ng%>anuAwWzJ}#%G^;T-i#jh@8fU;=p^%V5c?5Ax6v4^H8NBr3<=I<7O6o42`xp3UKX}_NDb?^Sa&M}~4rAZgA^pSweRx-5N8pB4ODNd`7MQwcO>ha)UkmQIwWMO!W`Nz%&!Z97da8$=SEMe4_rQ=&X7p`)Cd-VgUX2xu7K}UD5t$pw^H*;NjiMs}65>5B?@bXho<RBX8HqZ2$W(tX-II1yoJrbSVl(o7nD@HF=2Lxad-Zn~(NW%kkT`5c2GCFwUz?(&|k8E@4AX?nnr~%U4q|XVql77^*KaIfZ8SgPFA08yKHe-9bFnL&Ps-pZsBe2a(O{b3@V0M6LEeuGOxeXoqO703~=y|{N@~pqX+Ch(nQv-hhbpCY&Vh>yAKkXy(ovHgRM<~K^%oP!e->&Ib<&z5)=9cj-uc_VyYOM3AvX4jMed|<SIl`^hG>AP+xgD?mSpUP(i)8ofhZ{(j{QlRd*4QcXx-)h@k#P#FAm;gEoADPxNO?f5Y`>-VUC+UaMy=<OVy5P<5h-rTF@N8?+c79`aA{S<u%f`0G=T>*bM!9a^M}^9S%!Hotn4-u4}#kf6+!AHz>OYNe+Wkh*9ej<Ar>-w4f#Zavub~Nq$E-Fuwm+%Bixy?DdwQ-lNjlJ@sD4ycOD2nV7{hiRc|*@5u%dKq6u?$zKLg!AIO>7n_z<WGX|)VRoV|66o-x9lszvPWnOAT-9<m~W8FEC4I4am-aR}HXGrV^yUT+hnpZGo3F;oA?&z^}2ro5O?#6br82<+O(6+=TK5nZO!SJHE7DCq4^CiLtRxyU;{?6vPCHb`-h{OEX-NKH=2wEaF_(1l%Jz<I|%JCN6X3zSGVHf@2ct~n%!hP*ZOTP^|&wh&}kq5XPn$yZi)qC%}r}sq@L0|~iY}c^kqvgKB1jN;+D$G90M^VY>8+IjexUPHyIyn8WXD1CtsWEY7kYI5S{{jr%6+JLGd%IC~2O&`blaJE#iT%A};c+y$A`9q0P)Z>Vh>#>?WWXwzd0lulZePn)@`hr)LPq%W)L1V_*8W<1^s}g=r*s~smVE(of}Gcb@gITVVFV#KD_TK}(7fJON{o~i8nS0fbpDVH0?_H}Z_^bX+H#n5-Me3Je0a~m?=|a*+nj6x0BGX6AuA_Pp3n(`!>b|o4cXz_z6daCW_zN8waNMOa1?c71oe3oEYD7!p>Vw$V<n(8_Cu4Yaq4xTALK(VtarAGeCGzfY}&N;xfU88)YKD^sbVDdU8TZ!boJ>LOA4b>z>4G;T2kFt`~h$0j*{@z%|r+qZAmx!qNo<51nZ>3oQHWyoB==Bl<>G=*5sPOUfQ_N!@;{WA@TuCoeqqW=DDRI)<<5el&hW5>Wj13P@u|Gj#mf8=RYP304|>cB48goy$N{qk66d8*weM4wuF%kk3C;)+mlNG154-QjG(AEg%NDuMa16t)k=i=KZ+ve<$RRpFKO4t^X}yUVCs;WVX3!xRpM8P?Q@|WZso)rcd%4#GSl7!OVUA&vjvD#3ilP<W`~oigpGMn2Lhs#`F$|*YWc?>CAy^+<A<E3Pd6OHBrMn|y#oUx_ynS7MTlg+tTb!xoFK-nigLa@Zs;zE;hjzx%%xY3(dAsI=>85#dUyZPK(v8SL(K0Q=>il|`VXWG-{;4%ESXDWgFkf=llsdGa$!&nT}KB(MJbMJ)HOm@2@T@amEC(?p4_lFE`LTo1>F%RH4j4BAnN{=IPb7e26|4>sJk7y+P*6Qd^k}D6%c5Pk$szfUr#Yn)}TyE@yS|AZ{+-w29Nr(Sc9soE9fcxJMTKWL2@8Hz&iEBC=&8GwrEH@iCYV~{9{o{;jj^-q30{2sk&uWTR1(IJGT9`VNj7JqoJT9e3qix2|9k`^y?v4ZtCXu1^cQI0L)hU$6fsFp<bRIdtq_-V`hz=P^k#_SEGCHpz!?N0!Rg~T?L%9?%b_A8<h|_^NAh&A?k(BV6le3ZUS?qMsxCS3<CGU(G&=;Uz0(Uz%lhuq2q=syloZSnD>c|jS{_KalBi6PtYq^B><PP(4%^BqI$|crk5%1sP1p`bMk|oE8*r>x~o~+_Q5%<x<bxK?qJ@K)ZZs)l63z+Kt9t!%Z6hY%OJTn(coINr4)5g$sxou`|SuM$?HS9s7c(BM?x+^h1l5W<aJSKCiYBnchd+Cty&JzU%Q$IoGJi>RoNZGYPyPMi5Lzavs~nmP)E+iiYLyK|6ChUjkC~ef_DGmVj6VINwH5ZQVYV9aEPj?L^(V=jlSnpdvcW=ev=e3Ms?8cQa+TQWIeXN?Poa$q(58+K%!D|DJ>Qe)r$5X^;UU)VOp=C6wV&~chPs~0E-7fug#ZkQCg#_uM;W=u1{k3L4A&WyGNBNWWlyY2eQYPKgZ?8K=%;DvcuEaBMg;`M?-p7Aswp&2%}?2l{)SR<!8ZA(q)69B-9YXb4m4<gTIO>_<dyHMMWj^6<dd&O>l7CzhJ9Y&n(!6vUgEKJpMQ!-$|whrzq_IqCjJHgGT5;kh%9?>Q7Y2nysaHS|0$=__RYyN#@bbXN6-1Ol5)$_`q9i5C(Wj%z~YM0PK;8S@lI-So;;v89mhaf{V@^BrIBYS{NE?Nwe;~gk#-T3m<}M9HYo8PZ#hBB0y5HST!gXxeTL7W%ygh*R-r>oC*nRJu^TwfyK06ojhvQ{)N&8Fg+nWE85{NmFBsu7|J9L6O@Ilbdzpijm)Wnx(6(<hEOJk#a8Y)4U0{s{h_1%?J<-6P!StTQm)A$dfo$;E9wa%LHkjr5&XAk{?S|8`fCH_)Hm+60$^LMl+lt$Jww{ECzX7Me);E)83r9`^|eQ$N%^0DS-AF6y=PHMxM(nTog2Q<UKT9+GbgGa@jd$*4Y7FdUblf)0Lo!-;?i;f+pBr<0DiqF0`e;eyU3WIDzOyEj&}DHkzxM7kDiE&1MHOmlu7QGbU+}VFvvVRMBSw7K?WifV#}P=2KJ^&t9EG57UpU^FsH_mwnp2fL`(dM_F&PBs=wKO?9{sg6ALt@DRrr1!RUDJ_$elIs$(EbzlS2R&=13+3+*62+J<-q@EyU0J09}Xs^hi8G&PQKLtZRh58`k0ANZ^(znzTB<}L<PzT`*LubTZzY)I@@!0FB*3<7PRHZzh)l9#fgD}x8MD}GQ<p)D*TL>2b-{X)GoY_Y&%GzYnvE#q}v7yb7ZcjF)^0_5MyTeRWA=Bf+>Jt2mgS;f4rela^?(p}>n{baDWH93_ZY~SLfi^khf0+p<K26ObyI+g<=APpZfUwkUMKR$k}_$Abf=k(~p&$!;-PT3B2N_ZKqu?8^E!2SZ*B7`}V2mJ?#JN2-@uk$IM%Pjn#uTE`s5j;Qzu01x$y&;F$Eg(K%{KET<V*@U=Fo6Vl<-9l<AQsEZY9=_5L0$_8-T$UVW<oluR_LW10CWBZWTBKGmrJHxATW}NJea=$0Hz=wQ5Z?{_goIRJ3>T*Ymc=a9V!4E+Rv=~%jR<VIHokmAy-8u)2TOS&Jd}+=Fc-ztmJ>7+Dqa31u|<+Q`8h#MD@(Kl7h7ofxUvyk)yQp_#vG#H0t_^6dXI{{tS_wz2JA1rhae%ckaDJZ1M3)v1J}^i1}hzyFria8b7S>yki@BuDud6o_tONt#0>}0toq9H@`&_F4jt}l_mh6v(=K^nTwdT3kzs(I61}~%nM;@0f0-J0+4+9M}lNcyUI`-#A8J!d8EiH{wyR~1FK6UlRbM7>wb?4ri78{r?9(;BjScJ+7?;j@tGNP<vG9Ku~1D4dGT-$oT#}_d}(Eps2af<mVDX|Wr?@d@av9+JLZ6RNuf25M+a%g5;GpZ5iYEMqRZACqCP^5`bgF-Hp&nygi<4`K`?sf1CI!GN2X^wn^!n0Pxl#cI_Vn9X^#ipdl6f|txu~r#-OCa6e<HOI;TmB%w>H6RoIUYFB{cCWBY)oaIA`YGi_0U`{o1Zy~W=UbQ7CNnIFxD-Ozt?y9mrp*+BPBy4m{%&{$s6du1>tpc(}@yVVm~C}2{Hyz+^=E*l*4E5VuWu|_lEK$n~C`7fR>$Gb5nd7(p#Z-1ldL?wUB8$B*2qv5TGfpkex>1oh9<L#t=-GbM6fbm9L1bz^@)lNW<aI9<h18os><5HNx%a-_4?>nljUfu)vD<JDu^@8#n0=M`Mv@d=RqBsS3aFaWrXha%M)%{-%jgeJSRgYgtN#>39^Qn%%t5Y)Oo9k!1N+MlRG9s{AuoP36lk3^ycWMvaWaw*q$HhG|v^~6Y9N9V>3$XOx0gK0UWF@G)GSt87+Zbl$3rsC006%vC^E=~S(hl7EBMa;Fhh#_SWKJE()sXT2WbeE4E4LrYsyQd0n5?6wwH#%h0B6m2uVsg#;}>6uL{^%8VcIAQk>G#59Y?b~4sgzBi(96DBNK@B678M%%U(QMA6y;K`8?{VYB2?GKqyV2woMU#+qVyvG@XXtN|&@x?ctNO1#?m?lWw?&UW+<~RJ{1_zWhb*A2kRdm)zdbFI+FYawveQ`M^Yp0jPbgExQl-Kex=`KuL}jX;l013AEz4&4wx3g2gQNglPt$sa1_#Nf48kKmUAT{~Y7!-;gMPC^qA{RFlAmRfDz35ykc_*x@GZBC%2X*`f*o)2abo)z$#9FXw*EIhy)qvbO>Yj@i#YA;jzdX<$HmESrvGFM-q-E8(zFyKe&}sa(@;p})$~CntGFa{Z`0Vv4OYA6~^TZ-(IGGy63<oojHaj3BRE9KQk@(!?Yzuu|1F;CRJJt52lfcH3^dL_|bk*;y6;iDbLGvLex4G1D~SjGdjGX@5E#BLX`DW&*6k<btlIacQ@vnug@H2x(Nn_iyQ5<HBd?m-p_6lx!Xw2{n6koa5)aFfNpq-C>09PL=I<U)03`xj33~bd3Xgg>^s`1cmBXF2lc4sUw4F#?$fc9yvtn4dB_1?$CMLjEvnt8`x&qL6+F6kE&|7JG;Mz{-keKf^QS?#dxxu{1k%T?-{BElKi~=@xMFxni<Q;GhDid&Y^Py1PaIk8OwD}&0}}c$L^ON6}Zyde}BvzU7Q#dDRJ!B2;H@Q5B%OGbRYj8jIOOOOVEAyZLB1pYZo1EU?#Yw23AA?1Q7)uSg1@Ch!FYtOy+bE{04v}iHvP3|APb~4c^qS)HR~I&{ibp&b;cb-#6@T@KJh^`AHB$cP!yQNkG1T3k(hmRemUv5z6-AH5MOy$?wvkv+F|$V{_2*SfQ8AyjKJAe@Etz?$X~$jvTuqJHF_VyQPK=-$I7Z*_RbMclvHS`|EK^45+HAs-AQ~35|cpSVOZATBHSoAi^PyMmmDQ@*Ks+DK@M^188a%(kM(z5^R#6l=0((&5&J6`2KU^FS0z|{H5CiNh$jw%~%iE?xltwp?^d^M;PCoU9*MG0LAT`n_38^a~WL?z}OD9n@u7^n*;=f#6zFG+u4H*<7@elt<Ag0f=GvT*vFBkBYk<!3Ew3PQA>ySHoG5lK_rhut%{l-W~I`c6#>caMv`Z5?_8to*RnZw3>S=(@w)N+(4K3M-vBwlAq!vv&wkMhlkkM<=mCjfFf<y?6F~KOJU0@t4s3u(^O-bD`>QcF=HhecJrh3m%-eHNkV>A6C>um2q>S7;#}CFPKrC556Q+s5phVA{7$`a_JG|b=gN+b~OrR{+wKF#Myaui7LOO7yn+NiU>1)%s-8|Z=IXQSk!?4c!r)DPy2lZw_szqTvNx?uJJQ4~lumo%a4-gm6txBE)Rse;f7c8{vx-Q6dJ*I((2UFoTg)x<C6vgwvfMjH>s_I*-YLrz9H8FH3Y{nAMy!J#8pm>nLK*YsTdth!JcZg6xz(*L6DCYMDfsj?gP?pV8q0aFRzf?|92LKczD4q<2Th9;LZX>$Oor}2?Q`^^FxA!eFKp*&?i`<g)*4O)9$9LBc#&bb|(H_|&^jwgPgUro(P!~KQ{Ni+6lj9xQE_hopxH%8ZnZR*0iUNYpfAL#NmHJ&&jJLP^fB4=?a^*jX_qnfx936D7-#r+iyO-TkK9~GSvRz^)#fC0jdeJ@TAV>C>PeS;Rn@y%j@3}90=j{6NJ-&Q)_u%HcpKA$$WI{prGIaRdoph4-N8I(}_T2l)s8Ov)H4eP!&ybxX_r7l@wR4Ql?fXFm>A7_0c9LC+{n|BdC^b7LG0PZXKPV+Ay^oT6QvNpt_U?GMy9Z;FAdF6e+u`Vs&N<0>gb9(zdmbe-OMViR1RzjW!e7R2ol2|l_Wm)pK4|H6sbyWX8rwT3>t0?LwdSE0hhtB0!nu5FG!Nr&R4{fM{8Ot(hneGKvea`KdYBv>6&+8vf3ckzzRtWJ60<NC0gzJRiU@?~!O2lEXGGb$i_(du*6G7!gR$9-Dzh(#!#3;@w=V|ctQB38bJ@#(VS7|FE1(MwCsSj?vTEVUk~A+EY&0w^Ae>8Qu5x5&Q+zDahl@7vzPafo-XK$IV#nNMs@SGsB1w`w91X)T8os$>Q>5=$1xYMX6-gGIp>)61%a{&}r5-#xRaH%jqAF#74+NqpGis|nC_6hHYc`zhoaqDEq#g_m#?B~;AP=+Hg*NYnwb8>_3>JxL*(X|EXREp@xoCw_S?Q5WG>6lhh_6<;DiV)bsU&mhG-viTCto`~M9>Hkb~Tb7fmK*6ViiS%K8$fHl}KlV<-&yu6(CGnfp}L{9d_g2Jt80|BCe*rA!3)Q2m*o&6?hlIBIs<#!}M<Ay<r@S4ZAF!s$$72qvx?KPDL+Krt*GXR4W_`#V^LGTos71%QagJ`=O_3gJDrsYf)t~j|!zSVbEz+CKVPCjs;`x5nJobve1<*s15Z@eE`qwAU%R2YQth<V=Wug#%={dX&7@(X%QcGi_ux#OuE4~G8?>!CWoVyY|FyX8)jiPaIoe^9ZgIy%`^ewVVmJ(Vq)R~vDn(mPReda-c!45s>MVWhqG3uimGa=*kqHLGEBoVoL03~CbJUVxH1f4&W<P=DwIhrjkOwzPDhib!@C{!5Ovmq;?bdYLQpKXp9Z8UAwWXD2hvWM<z+FUG%#qu265O0eF_!b`f=05>-R`yf23Lk{&aQbgh<xL9H)H?H@@rVnojq4+)csDvvCNAJ$JV&WcV?kWqp(%iU*k+io%KyJ>Pr|pjBu*8Q#5PmCo{u6iI`IDAA@w+@Vx9n*5q;w*RnVsgfoYY!%ek8Y)M2kDNI5p3CJ@P4^74mJb#RO+~-fY(rC~4U}GXkz>nvdfq+C>3D3VQhA>frp$42STdb`rv5%UoY}D*mpQBL$>nmPU_jV20kMfv62`eaG&mjuV{*N?8g_1Ko`!+A4jc{#dtlgF^WqRq_vyj`;&6bj8T|ufm!(hOL^+d9m&Vk6K>p9HE+QnQ`N+t4WK5M3eTiZ!lv9zI`74jI4i4y*3PdY&PEuo@XKEA<eigc_9GSXp`rb`1P4r>SAkv#83^x08$XHKSwuRh!ESrt)I%%bj;A>#ZB7fde4}@7-W#=3$84t~%TEk!_oGA5RN7lretZBh46`P`{e2uL|C2L>Reab#uU5b-)2q*mPfuhGx`VaZ3lcyzq&!`N0lQP-lYu#_5PYzn?&2{8vCJNI2O=6C{)KH|)pGmD>cFXbgO6Scc?x-0hA!O{|%&LG9JLzAgW;n5Av46-P%o20zmObdQr7~RcD0}ndVX+MvW@R>DIOtp0%X(XO1g(V2oTYM?@-{1vs(#B+W(lKxbU4c#p$(F#!-hk1!`cbt8iVX-WHG<BaF&ZC)|=MG#-uJ64I0=%G_5?1a(OZmOhQ5fp8u${_n9^m0OLRa93YU10}^>W9!@eGjpKdPp+}Srjm1eMrI17gL=ep=gA61B1|TqiBn<$Wn6mi?q?5lpHUAePI8B89uV78?9L%6DJuDB9d(hF@nd`RxgO_42A1<UO<6eeBc%+x&D%FNbQn#g_$>Jv{D?H_f_XEeIsk{k<Hto^@afV)7Wpxj1Y9n9G)VAf_Ha=-IfKP%Rdc(q{-3>?pb}68BYqq~ofA+ovu!96*(;I-UG`3YUC1wMApBnfqzWIG~cQO;2K<jBAX2A2V)6@>18}9qoiF{qnGAXbl-`kW%w+m|ljUu4qY;Eo%F43E%EG;n2)v=U{PAsnt7pkbH+`1PB^hos2oh_6BGHSY>WxE^88x%cx7e9jtP+6ej6Bt3{SaZiKxOTIJZT1Q$sy_DQLX<L@F5HOG()+=mXYhaaEE7{N3c6W{nQ`?y&_+f{X&)i)M5UZ+j@ng(^xU{;aEu+p^b;%i2#42eK$NP(atKA)xlR?eJs(H4{CXtWf+>@%?bi?QDD?Jabjl4Q?EKCtb>#z((2*qrNI1c;vscA2&U_tU_zCfVyc$CIfyc=?Q?qryLAJyrK?1@6Lykt7VJkvE{cpIi0Dg+M?+*%DKr@|HFZk3xt7CS!i;5_qORmLm25bb3z{*#UU#L|LWggq&uL+}C9Yu}%&i8gUO-en14~&3Aa~68x_Lh7XHL6J&ZH>n)`pnpQA2!V8lx=ZCZWcYTG*cHnV@c~tUjEb^DVW(n+6<(|!%jMz+7pX#RIcVG+<=5llE}Gx+=u<cQIE<-7carrAdiea?_wJ-AZeQ3evb7o#}=nKA7*wuit{5#2T$wCa7q;~Wug^@$s+IK7+f2+9M3PY6{CujBSq?Lr?JLMZfZ9K-dBYA<x%>(%h;rHfy6#nb5~ghAEUoG0`p7YG7`BF{&Zn!r=wMpH7c7}-oQ6ri*(I8&x<MMTY`t0{r?4R@Ae-v4yX}$Fq3Ow36lw#dK5FuUDp5-I4%=yiVKAvWp5kfhf$|qT2SCmSxAd-x4<oG85SpP7^(86i<2n{e=y4dg4V9lzSim-N}5f4hgPP=Z#sv5j`GiMzC~X$Rfk<1(f4iZ!RO+zln~&im{~e94@EzNNSgwZIPBkCyQ$!j^A`7xlcP^RBZn;LJ~6?LqP?0vq%?UBtvE_kH>2+&k}85&g*+j9);9rOac8=66*OD>85~!P%eLY6PFR)9(@%8mzFTQ2`Z9J;9`_gn{2!gt(^0?mi6BBh%?bOt_v@zev3JyCHG=(2+A~Uh&dw!UHhIrpEmmt%=2a~!FP5HM&{R7I>eJtCYJU>IO`j4-a4lf}Jy$xgHU6!*_{4GTuR=LM5y^E-BI`O*?k=E<Z1xcB)=pvVyQ<G~dJrN|GW5O%HN-rSft6uj@T~$X%HWX%Q@Q(+Bf7+;giIWI`&kT)@aoJe%}JgipNAi1P8`P~M0_hG{Cgm|UAjS|G*H>4(DFb&vb#H-Z8ZoJt!cPJ)rb2AIXQ?*WoW!T45AYP(srs8kK4j-;XZbAqy=s@BuQ@!_4&(DoX!n!9@h|Qv;{e?_6M(~fAj#u?x8E@jO2H?B(_d2kmaG&B7<q8wW#SyUDSe>l}XZ_hWcThsuA6jdK=Sr0JaUnT9-9$g@;CxRrVtR46`2PR<!vNm7;z`KA;V6j~eLLu0}uiq<f!q(0DZ0c&^f^bwImlQYx3-|DE0abH+Ttkc&$X=R!o66g3%A9|Wne+C70^Ly%yohKi8IXbs9)qT^yYqPOQG_|Zwhx?qu~7>4V$A77=TWaLK`1D~DEDk@R1D^UhW6uV+?Gs0d*B%ZZArX0awavYtb7nx$M&vGx({dgFwp=eK-O|zkyq>l>gC(zaa9!mma3x0KA5oeB++c`noG)54M=-w7TLj=d=G4BP1%<EAY>I+z>1!BOKCcU4!7DJoLE1<G|qTR(&8_N*Pb-W-p@5bCpN(B$*sjIJPjwj#pJOTXAp+Hu@ZEl|P;_B&*L%*<oA|tz2!})<&NQs>{NDM+4ge>c?$!4I|ARE#+<46#yBxC{2*V0eZ$)LqoIWJkd*3kju&)DMUYbJmzf*@4H<~Nl6^hE9f(L)Oms|$J}YRFdD4jLD(GFqMjJD*j`5+?@OrMO-_cPM$LM0~b)UU6flz!eKfMiX?bq0I<Mk>;HQh(q4}%!ix!OkYTd&t}AD2(?0*gPww`&)2kk`{UWcohgJm%gAz32vw59(enby6GB}qvT}71ioe6SWiCSH#VxTkHLAZsAla@R1`$RJ;V2;Qkma}-^;4*y#TKn71wlJUu@J}p(G5YoHBu1sO;ri5gjeI_u%+x3R=<El6U(2XZTjm4Z`fB9MPd`<zDkFRz@|kxBg$d$&VDEi&V+!yjC98NMdB<^BRG6Gk@t=4TuWKZ3|wC${OA+0QY$9K&Xr*(QCYO?Th94f%nmFz$Nx7&Rkb0t6B0&ZO}p<0<@+cF&OzsfN6(<5W0SlS4YGeb=p>GN9g~}$9g;J4d%h}A7h*CdoyBJ^?ULSDx$D*4J%FBpirv5AOxZh-3b2Bi*T70%I5(+^C_w&&CX$26PQT!XS+wO`y0vZ{9WXf)%g7zhl>x)SjhY%Fk`d#~m1+=tU#MLh*Q|`wvH1br6P;AdVg)P3f8x&hDz#^DDZ<=l5LP*>4+l(ly;gx?gSnz*5otoI;PkfO%H}I_Pu-fY0^ZwJUeCRu4@2nQ<Qh;>V95J+V|)cfR~|hO5}dFko`_%9U#%zj!#$yp8FG_Wh%D4oL3~SE6o1;gr=D-my=ye-t=do53jKFUN6R>Ut_Ab+<7t6hQBWZfQTPAR@Zx@Y2Rt`xRY~BF;`E~tTaiCneV8qBquOOJcSKE;E{icXS3KHC+QZD8DvZ5?#jLA?G%E890#OEgXcw6=^mI<4@sFI^cF<B;LtH!;Co9gV?PG_@m*kY4bTw88`Ipzzpu)hAmN;{q-{fI?6^YNLa;)Y)FBC&{DaJkmh587Yo8lHy=PTvJ^URF$4l@y;?_%>X*@in@9&u=I2vLtXQ;b(?#nj7c|3M6&(PL3X|A^XF3lEzSDoM0-i$TjaB0y=MH77ZVHn76_8Fz$7j4&P{7q!7tDhmgSvl<j%%wLWpuBYOt3L7Q@0ZNy63Vj|Obcqs0Xw`5fs0Z%81@i6#fZZ_iB~DdBVMKDR4_8F(?$g_#O?!nSPvErFf!#!@TVV^w_pCZ~L+NBlyA>)YLKl}==p5I4*qAJgEm_dAPtN`ybQi`7$YU39)B$RM)n<<suq5s8c%#CJ7;%|}L;0alq#GW5vDQ!`$9S8X@oc94G`u|8qFO?qdJ%~r>88^Y0ySw+nv7=I8EM(x?hr%ahGwyXh@oqeC=^z07JJB$f3EXlBXL<kMRWh?FTTgb2{DrZOG`ac#hK{ZzS3%|wvL0$jW82a0DMKcZ#X{GkT{(^H}i`Cf}(I99TY{Cf7@0gN9se^&o9|LZjVj-9nc$kt|8TP4avbKN>vHlvGh^lmZ+|%><<;vFRiiCOofPE$YnxmwDPJpuvvM1(^3yBug*Jyr}C^u<M?LbWUoM$)d&_K<rT9O!tz=W;;+1N7n95RCa=+h4x0dBRjs@teB~9d38n8c0MgW3bmIAzi~mwPuc0KK9yIlUjq@7Mhcb2pnO8@F^SY%O#rCN}5VWpI_9Wo#nWawSGW?O+MycQ!7~8iGg_e^`(dPWDTL<uiQ;67AZen}qywp1>i8+guS->Py^&me=0H7$9L(?g(?zbHd4O6}HU7|uuVVN8STt%t&Fj0}NDvQl^PAwQ3B{I}(*QW`-5~Qq`+2({!=nfp5n8~c9X0m>w#Z{JB9il@`Ws-D3q9Pz*v_`75>p${auH*aq&;ni_p%-~8Ar;RmMXjr-VuGl&jBrQ=NvO5d1UGe~!q3^IRk^H}c4{HuHy0voUahE<4+*!1VgSIydP)qU1DFXQSPT<mIo*qypZdlBLF2vzRESEMt-?NmXTd)wP(<-7nLyaC&0YLWce({q%-jbcb{rCU{)=l#Y@u;8uK^jEBcZnFdI|dL*XgCW4bn&usr&+uC&m68!NT2BON)PXDc1Lf)z1N7sT6M}78b>CV1^Gw9}D<`tff6n6?dxIl|WXif$#GWu5c`V$Z2);6@GnO=Y%X)EO503JHzo&&Gt(T>+8fb?h_~8(QdURrHKL9?i77pJ2yf-34VQ;EURgsWVHN(Dt`xe-+5qQM%_P&IvvG9X9?wOmnesEEjDDdA6ZYU;Me4D4^=nQ-Wbi*&An8iBtdC|;06}M5{iAXV!qlT10f;j{jOeGJuO$w8all^_#_TJ;;AWOcNcKexWcKg`nzH@`GN>vYDumUY4STx^cL4t?pL^7x0q?OS^j6sBL5^Q=hlh?jhgES41Juc*yh2*j>wTkghuXBA-HbtnKbxeTkmo!AgfYqP!?g*@}T7VlA1SZN<{Ygb`gwUAq57&R377J%&$35bpOh`<lE<(VsoBPWaB27xfKk4Jcv)X(|Yb4&VNA3U#VJ;;npS3DB)$UZo_n2yhO_0nW91@{_MfT)IoUrCY<Oe0{}JqFBw23tMH>62%eV-EBhad=nxDhdX?DSqYHUnl_g?t>4A5Z+(x;N!y_NN&Zon$Gm@p^ANC%YWTl_h6A05kva>wm5xrT&TBT$;!wZ2Zi|`3<@G2sq&7<5#0o!@sokTkyL`<L0X;U-?y0R3aebt=@3d?9Rq#azulORH)GVGXIJTazV9aDEaoE~|Jq-B>U2+UoUu5~=2@Pzt8EYhM0qhHQq&5?Hkx_!mM(Q^%MvCsdO%ud3FNo!};tl0B(#{owKg@i7`Thn6ac>{ZmYTv^_0i>Boh9x_iuthorDScpyx??96_oA1$M(<hHk)Ed0a65H-Ib5;Yxb5m48!^#|v;p`wqBM|z3cHv5-}x_Z!R{Fz{*{%y`jXXKY|!Fh(*^ZY%YQj^tK;%+%wl@&mm3|L@YEhFlWR@OhIm9~en1x0--Rn?g^rjGzn&9t<vKiO_sAqo{mID6OP@ocioQxTkv0YgMd}z(OeUbifbd<P-U6U`0>z;3d~Eq4(`_NyTYu?$IOym}Kywv_^VCjMbWm;>-EmHcY^KUKKUCkHA^&bHZif>_jr}XP8m*DR^fb288)SrCGYAsQ!EhsEmSE5&wQ*82IXX}Mq=<alN&A9=;#XiMR*2Zhwq#iE!2gt(f~)fxN0&$>;6a;{t#c>ETm^mH`Gzp2QGe7OHgZ*Kz5oL&D^AO$CSkWSG&g$6)dFhHbn<JI{Bk_>19suMxhb}ygQS{rw@`<UnTVVJ@%qWJZ!{0mwsKk*4Uj<2K;G3+5xJ|e$fREz0eb}*boH6ThlcE(DzFUl{rpfUBJ?gthPyI+6rV6F`PC7d64VnfAm|O2JY%5J&q7`&GQj|IbCd(fCHZ1HP?}SkDhPby^{C)(c0hFu6ZFnrft7-J0*d1ofWcc2#U34+9sZL^SohK=-k;CC250-0B#v&Fg(Qd-h#6>e>ZPU7{;G>!Ut#MB&-jISDB__&Z~j_8dI2-f8h_!$9!kO$xyrO<>{$$VKnM>397iJYUN6)Yy~CXy03zgDIW+HV9_^_W-Yj@2Dw+RpC}QQVmT{UKdDL1mTLRsZ%SbJOih0y4XQO|_d(8t8BCjX_J|pPSB^Uk8OLHTJyqVaY4CJouIIzs9S76Zk4~dNf*1M<oK5-2mA3)I|?#d)qgb=xu(1D8gO6L5-$mzNSk-J_CM}enA1bM^`M3wY5j}mC*S6@7Zri<e>!n#Je3x?H8tZ!7=M3X#}NX05Tbi7?a2qvt|aPJhfblW+lIt|wVa@i<|nJm2mIbEl4#l~7=K`|KScr@$!Ql0%%RSFS_WG@3=vUSYl=7@*x(hA^dqUuN$&e>}p88hnG5S`++qK&&hy!qf2K;OJ+eNT(cX(yD{j6yGr&c2z&oIUeVi}C-GWd%#@vl}jgd!&)=tkU>Rw_neQi<N3gY`N*qe2tdEqZdK}I%+t<Cx<bu1E?&sG>)is7;r;Wmf51Uy~IC=<4|3nfebj4)pkiP-qBq^;`J<CV_uSuZS3Q)LjBWoT&q9rpGl-{$Qn2p?L@14LDp#PyD2u1GdEIii6lRw86`}0NVxdX?Ju=l9L``xuS6sn#Qwl_S{BMAz&mMUX8wdpwm9a%^HB^{Tyg*7a5bif?zua9`r~1I)v^>4C#iC@DzDojxokfXIqGCU_xHPpde!YA7PReI3DojoicRc$$BX(b6s<>Fxekjq3Y2Qaf^9f_q(9qLmD=DFMZ=ZM7T3=5(2yAdU5D-7w!)hztvU^eJOZ<4bT<KRc?F+?ALL$M>6oNLijMA5M!^SnV&&b-)TKJad+vYcrgE%&-p1?`cwv$2ybKu5$t|q;oS?|%D0FlX@FHJK%4$m~r4fw713;z(Tiq=bgDozIlmvI|$tUPdsfR-eOH@vL_EGbS@}wfCQl~t0DwzBK2YwY8cmW<xIi!UGaT8Vh|B-+AH0F)7ykU1eMd7gRLJE&Sa|Kt#A{e>z3yJp9lllEdW4L4~_^8mIjWdz@$XEhnf^l6x{JP+t>N<9BP>E0~&OYJ~(CW**9?^*;fd^*B(qYzazJw_FA~Kf{CDR?%IONH7p5=KG%Qu(FW1FalnlN%kEbBs+gnF$)MPJ(@reve0!+Q-ReVhFq=VJ7#dwWqa1Q!C_Fs+$*?^xr%)<nKCmNQzHRKt%w^HgJUI+~KeuH$sciqd+qYo+BO{uODEGxF%TGllg}QdEn5fkmQ4(~5jBPsMg`p5J_Ndtc#Kg8q#1YRM6Ol(9=vnr#k<HPW^(>fS3NxuPtddHOlk>^pg9c@y%e3J)P2Lfb7*z3kLT*`ah(C4_|I1a~YOMh!$Vg~(V_VomOYXz5LN$dnAHMc307GCh<2tlSbc*4(>5JPadrD1sF19GvxOWUNxJ@EIi_JM*$K{Bj0Eq_yvBUyTW~!&{e#M2fb{<c(xdrd8=ZEA(>1B`N#vq1h2F@uSO@e@-dvgM}-H_C?V#tj6ZQNx5}X%auSopPSOCH_-TC<y;pE<G3QJOqi`{T9}|=L7;x^<$PaIL5W0PUqgQOg>f&90Hw1W>-RG!)NuOIafqqtloC?75IRz({Ht?d@s2&r<2r8y_eq}LE8(K~Xd<S-d-mKt`CMn-i&T7UJzksKi8z^9+WX-MGwQX7Yg$(rOM+2R?Bs~gmL^?xMH9rG=QKN|GX<OkxL@l5<$F)PT`@@IHRmKisA1tLu@e_FymOu)9x_WI>on<Xx*C>+A5WUvV!5mpD8i&p0Ji6r0wckh-A#bbTuj;@!HWf#1S81;=_0ueN$y>^l_*=3Uz$i$^y{AfeGU>c0ucK2-;z)aLy&;h9R>>5&&L3R2yQ%EdDxp|{z{K64XT~MmWQDTT`ADLJON`PoW_uE81)M+E}-Zul#Gu&K;rK~6)jJS2kDlP6fMu<C0jtJR^u1JXxKrb<0vJj%<hYhnUA(KbCsse5JinuU`a&Q53kQ^afM8tmThq|Xk0-RBM#$!>5i=NI`%EYqlM6i(4!X|>VTP^<qWwGp8aJ(Tw5-p0mLftVcfIh$^BYp6{}|H+iBQDOoewmj^j&Y-z*^=`+Tyr70v&9%pqc8oQ;ggi0wb$v>8V`cx_79?K+8{fu?Rzu!&;+jnkf-BA?Q+_y3UB+1iDE*n*J&+l)ZSHyBvMOES>Tu~Ck$ZIcJm<L!PgJqM>|Tm|ucq^2WhA>;t?ylv2vT%V3>?uSn(*CN6em=?75hVGI;U_Kd0nE~lM51mFXJkPos1LTs>#F=I1-=-?TO{{>`<TN4Z>3L&P&SC?gq!D+VRHb-X$q7%uNAM4OOEc^f#+^icVrsY(+(_!Xx!nt~VY3pqsdyucFvZOp^1Cr`7EDRF)f$3%qs)RsX#Z-vwo7&4sNks+t?8;20L@bf#5WuFx@DH)!6ROv1ju6)L~W2H9Xf&#DQ{@!=x;tJv4y-oFIyPJID@vMJazy`g7y$XsC$IHJ^`OeyJd9D!hd!d{B(z)O->_7h=af){D#z{X)N**Fc&~EzWy@cKR70`LHi>$YXUQ7AY<cy#6(U@ioq6>$JnDHndT)1@ec`Jvl>GsEZITN?0y^pc*W64<d8OqTJ-6Pa4{cNe~|<VbI*D5ZGKpM+)MXfYa$kZ`xyIi4TjB!tBLDWqE64Xrt=zmCH%`R!3%LIi6q7P!R`0@2C*d{G?VlJD%u<xHpr5@Gnu@kV9JKIQ`*nYMg~!N)>$M$=b($H4%8}U!tHnPpf;e95=MN>y)sVVcO|)l7U{vLLZ)RHF)Vu!nX=$1R=rs#-uFH^U;5P=`=cnztYB4hq_npT8$2KmTYCCDKs+#K91N=2FJUFueg3k;YUDu0kduEbHjTS{w#gI;$Ln9OtJx2pow3|C_ZZ{0g~08fE!%yXCUL|qo3?=D9AUnKlnoGX8~$T&5hI;-sa9NCAb8`BVBfP=!K7#6)upYwS3We_Pne^9aSJ&BAOzvCh?z298I0Was7e%3BmL>wpoSm*9`gb7V`+E}U`P9a?1L4zerRMm+;|UdAS)mCX%95dbwxdk1r3oixJ%e#I^dCChI}h87ct|RmxSJi!aR8iex1|BtbSu_*<Y#Ajtzt*RXt1nQcIBlS~#P}ACtYSk?Xj$cR;3~Qnj=sK>99fEgv_Kvqrk~z~L|B0|$iol>&$R2rK-UF2Ykfswm!gh7oraSZ-hrAcNbnAO*>Em%~Iq_LS%+iejIf{3a4PVO}@Gg!}{eXE1r5uW=sFnURVGqdk#9u6|_?pqG|spKV8RRtLLd+X$Qq;2EP)7q$De=L4W)Kf+z*Nqi&@6o;}|CG^#Kqn_ml<6owSX9-1)LnqpM7{JprGpF$crC>0Hw)^$8{x-g)#&fg*$?K<ZgM{aL4cEYJ5b06Vv9H})@TBx{x1UfY9|uG>Ah0+&SV|nkdD-#QZ;zz6T+OeL74u3|{>TsYIXiN(wgGcyE3t<%Tdjcywcf$@Bg~A_7qG26XKycLyNs-mewf@|O}4qy!kytXt*=W6LQE|~sM+m;ukvUinT6h>=k8?#1;{X6eA*E>zM6MI;WyF4G?*NTg~`#Hr<Xc&RuwtQI;hhcFbN}n8hWm}B3a+UKi@n_M@Z&W;sG@6V0LgZK+{^#5MvGHrU;lpVAVap$*0zX>yE*eBT`|R>xKoD=txK;dJt1zMN~Isf^zD~A)f~zwZ4H|=qbDPRd}Nb$U(Bfor7r(P!IC-$)gIIEoB=O_Ey$oS4*p($&&|MX128BTwrM22{gcB@pDaUoX!<Zb4kj=waG|j{%YYppiO0#E)hnQ%h}6YTKd9La>FXcxhb7M2J`9XYBp)V48Q#9+?R<DzGMos!Bj|Hj~0Y2UCSAiu}6~h+E!F6m}}YKR<tj3t=|VdB2!kR<tGFab*+eGx$T_}P-|yX)b64fmV}KWo~4?(zS}-!km`*(5|lLHEns7*2Nq?*xQ2`4KGnLIu+x>}qXJf5M~ugHNB&|lCqy+e2okrT@tW!7HvCyltJfkj1m<x9x$qxmrgIqjHDa%cPz~UR>R+8Y5fjoTRWZaY5N35yT)0vlGNIAGu-V|;E6&UUOaNtS`(`(Da@J}fvo4jjo}cGl0{E2kKFP&E-T(?(Yu=BE$9je3eK^KzDxgv-#`*tuZ4j2xp5RmBE`?I9GOQH`bA^-q1>Bu3IZh4Gm22|)Iej3-=HfY71TngjVEcbMTYamTYAUKj38B<tDUN~1CR&myfhf9!2NHtM@S{4E*5#qDPHKd|T5c+I*1m{+BG+A(Qwu0_CT)sQA)J|ioa(h@R!CD(=g##}S%?L==ih{T`piblmUU3$yO06B^8f0F!y=w`^bk)+PS{M4)^H?2dy&b{t<)d=gNi|OxQ58+;55Gm_|>ALjK_O&P;AUnR8$iQaL=D%q5r#y?W20!TMdyvd;VR>>$!#6okEZ<*OwMd&DA~>110|t@=P!ChSc^vmFXqUanRMNLZ4UH3$Nqh(zlUO*3YKYZE>K=bYyZ}s`2)Lw&CA-kldr8X?B76sQJEvtr~2o2ugDg2uH{D1EAdbzSU4H5!Ak11ubOdo*1ymI^RC!k=I_M%r1*cYJaTP&&fclm3*o{0SQibpdT2~d2Y;ov+6!tRqFj8dlsTUp+Lckyoo+PP8<(9Vy`%0r37SzE{0rMl(Arv8_=iM*qRXVx%Vvp>z2OEH8U<{4-~mc(8BEghA0tVrOQ{xi3Oo-P9Zy?OSi$y7ICX%I3ZFC+q=V9&M32?-nfkYhyX>n91f}ndSp!ZT<1zQEfylU%a7V%2~<}0OJq1Gpu}Ly^YTPNm%bLx_^ybF?{4vQ%D49u_uR+L;6nBY=?YJX9QfS@oxHoqP*6Lg4SO`cO_%(29nHB{dq_`$k2l&lfK#z5klDPLn2153JGO*Q*dp5T883PCr(AD-KFn#2{27W!i##(!oKrvFPv-<wai_bSBp@`5O6?h^kbGK`EFJyqV<3$PLlh+Z<~qPlvuVPC8Og0A$9gm<?cniYxNKte)9xwF6m;gWrNk-WFH@*W1q)bIRlQ3(n91v@H0oq0HGmrxD(Y^amMM4$MVFSkFFybhy%4rY!Fb2Q$Jr+5KM^<;#`_Zx5T;bZwRrFnKv=(`5Rs(WV_bY}y1rcR`_uAH!%`-1EdM3UN9wEm(`ANsvdx?Ba}QtFE@YM5rjHsRRp|ar`!L<h+H~)hy-o-mcyC`J(E_6SgKEaaFRR*AkgUcC%jzgEA^Z!>Sgnuhkg~+4`tO?o(KvpyBe|LlPDt*Ih`P#5@FPf78BX|@b<&Gw;^g%ktvS1Q+jMA$xyG!0ClIu<g!BN%fd!IbRi!nzIjK*H0Ikf1aC(lJ#4Nrrn6a>2N{HsMF!E1oC+C@8i%uXkId4uS7?0|J_uO9LJC#_?KJBus9jxrrbPSU~m8vCXi^i11koKK6<2VJ~A(;&r-YHB6+h27AeQgYDd3SCTq?{a791Y~3WjiAhm4U`x42qAOMO{9=_`3MY{pw1{+INMb>ML<D<t1lO@>`Xnh!9|bMm}(COl1QnB|WfGzSP%P-m2~~5k)lSumr-c!yTS=t|W5}Q>;W+s}zLLOHj=++%6QsN@JWhDF%!!QHgw#X{3dc+9WFe@J^q&)0E{qO#G#Qu(HOtV@AB1q>yYKcq=8m@e55rCmA;wurp7YSH>e{z7-n6<WNL2cs)-(1u#nfM|5`Jt2`WYtnde2uV<J1#F_7L^6>)#BFsDJ@l;)}z$Om-$~efjCN1FTP~#>hEp8iN7$r#Fq7iZ4?JfDnE6iXPgVJ*_Ar5|56P{SHvxhLu@K3Y3B42OYwwjgFIe!ELhaRj5iP_UFoDuCZ;xS>J+1o{P2ln(BvEz(6dvGkdC~_Gktx&!XRYVrtM*8^Bf(XW>JD!(e2gUX^(2<-qD7Ufb!W$THKCx;yxanG}f$bhU=gg72Yp}C_>_IO(@@#fW;hb^WTcN+k3uj;!7zx|4%=*I)4q{K?G={kMJ-f30+ak)T{30QDAEcP5S2*f?LWnmFXwdU2N8;7t>AEwk>kL~a;}UaBW0iFjbe}<Z7?9@FmQuEMjAT==hfE7RUIN#nYx1n(71+`8&ia%JtlTCo=xb%{e>DMUma(nY3l7h*^Ie!_8qi^-!e-hZuIyw4^<8VKcbI)&htBJ_y(YsTmhSkX#gD=3kB!t*Xya$gX#*xP%gE-+JE3%%$$F18rTPl`$Ye615Lq4`GxG|?HwG%hJIbY0=eWUUzpY;Y0xzyf_AdUl=XS0U4@b=^y6X_4`27;2N-eUFyvBI&IHpnnwnwTekRLIxY(|gYU0&K$5lED`7TJGEeFM3!a+~jLkPOP9{bMuYCIhf)qMH?_Fmw4WJKmo=OtB8kyWhrr;f>ya(MIm%*ChJKV3jBhII$IUs>%-v<hO}PeH06H)CCAM_n`|p@^j?CnQa)d<F$~tb|!JbMbOuj`cZHkpN|n{b8yiXG(F+Z&9FaEN95smDuhl-^;w6h8k*l77(t0mu2S!$H3_c7DY~|}fV<xsF$_i#koUqRVzMGML0`BDGLKG-w*IdgWcdZGRwWUOLW#0coZWP(i9EMJt<jrVP!s_}b!Te5GAO-cCnWim@rAyhCUa!m@aZf^o*+ZK?fwJ<#)B#)^a303S0ceCJ!|Az{rQE91L9<PW3fpMjXs?mEIDKqk;bF?3zFa$=OIlj6jDBHS}?>&q+m~d&ia>uW@1E)?%bFOHahS(&$OLLvHOF<PHYY9Nbx??G7E;-RUH1)6!htbt<tR^UVfN&G;#G&-5E1AQ@Js840<toBvu&XNg_H8U#!zm=nuda(Nz~IIR)zN)WX87=omOA1*>0EvZV90mPbDNkp;tbfp~#uuTIh-TW!CT0jK$)b-1Y!E0ZzP_q9k-)$0~cS&frd4AEqI$(YgfXJH#3LhF7Hs-Ei_ah^Kzh&q7f6JR1=W#K(qDe#j?<W7<FWL&obS>@p>kL&tTZd&xcm(03=PBt7YtD0SV<@k|N$`$@RY%rqBirTxJvBOTi%p<zpfjG}7YBrkVKf+u`H9e$^gpUw<;osLf01~r%85Wc~yv8&E2h5dc_%VPHtgQ2kN^FdJc+t95Eudj>lY>W{&Q*+Ub6jBfS#Oog7<3_f`vTCyQGqB0&(I6_A6ueZg3u$|KfvG8fA>y211$*os?9hJFkO`%Shbyi0f(kYC&Wc`4MlPk!HNKn<73r{5v*7t9|Es%BUtgV5evZw;<_A_IxN}&fC*mZ^J$K-^3bHBMt+E@tZEx6B4y6qajYx0PQ5Wv{u2LE!NZ3}n()Q%9;;QlKzbi{bCF^Yy|ol#2u5x@60xxA)i|^9q6f+jbDZJ@IIvwq4M5mnuz)iXu|I$0K*wz!HMx|COclakdQM-A5%Tg8A@n{t_k)s5UxnDGR;&*$i;DvV8|Wbb#(GJBDCm`g>8nN-O-EgJi^X-cU*n{5zedbY)!Z|N*nO`?>;&-2<&EaupHmPThWw!!AJ!!DVGXF=J-%tw0EHZ|vXOt5;Q7Iv3r^j#kcO`!Gzc;Ng|U2JgZP-a8vB`gv8icn+{}UzA;*(onaZX>`h00q(lR}|SF<G%%d&d`O@y>LAlvDwz4V?jlLa)X6Y_e}SPGF}IWDxE%D9LVXv!1{a^4gOWq1yNc16me2bsuy{1_`;a7(F>_njorxZb;8y??tbzM6UjmbwYc>af?iup4Bs>3;*4nQmxtO<~ynH<3&tV^m<WM8Y&m+`+zkxtu=*up%yOn*zakAwqhsDTUHnFTe@y9cr0n5Ra)<PtMe<SDfBn54q}xtZaA=s^WQa(JCtnDijX8p${^w7#rGDF_$(^UV)Appbq7<tYWyuzl7VvFtf|SFDZdbZ=b|ghz{<u`B1$R-)wo*H~Ndl_S(!tVR4C@(J`*|3@0m!x>5TIPjukTl+P*L>FYjMT76b=45p4TCv0RUg$_iUaj>eEhW$G_A04;y!G(P`9PbYY@#lO{o5AA;uxGwtt!1+J$kmkxsR~y6w30gs0&gz|!cIxvR|vINeA+?*6QOp~m=C;N^{3vAq0(0cB1;GBVDc_v5I^PDBT)x!M6y~|`;oi)*ex#hUlSBhw}Eke)ukq+RL$4iun-<VnHTCTN=}^qy(m$lt7rxkD7^lM7UJ`fHV-+B#LYJARN5r-oCaL~;Ibpo8ce>Z$o{<CKKC<iZCd6zGWRH5xs}txlW78QzK}bLB|3OTO|A)!d?&yv!CG@uY;7P9c=&#^JbAD~)-Kp9eL(qoOx#m1{#==7nXr_mZb3l}k6T`|PtqVS7?m7^NTPh1_L{eXqkkOBZXzC5^spDk5c~hC(5<jmL#NX*dQt@a;y#-$?4yh*_6r<M!C<{O3RIzS955~oZvyF0kcUalBisdWBndvRs{77<5Dj6<NHOIEAyuBPh8_H?0Y0YeQ+4h@zeNXQ3?B0`kWJZo-QTfcR7DC}-x7QPqShy%h@$L8rjH94x_#2Kezw{YDja)pMTE1E=+CDZ_A2NgaAeC|D&>J<+>q}9{ma;~Q_Gsn$m`vmVZ8N4{df*Pm7eHMGLVq(1fK-^-A+hN2Ri7GK#yzO1sGfedO^whAU74zhoIH05vnarni`D<=@RLTEzXx-1gwExB$Wf@%GHA;1TG`;5}T-*=RpsG2B*_VVcr+80;Jk{9?#HD)J9BAeMt?4wTbmPf6#a1G;McmIwmh670OBfg?SlN8ZS@|r_u;{rzj>QAxy_$nt}YDi;|G<V^6nsO(cb(Tph3u2V+urS{|rK<N);5-T|Lx!X*){D4EwDxD2C1xn1B^UPu!F;Z*Y$-0oX7iY>=<Y@n{R3c2j@ohl~LY`m83RCR?Q1Q-5dvEG%7i*K@w*!;q}Tf#yFIKX(gMh4mMat|u0cp(ss{laQSgWw#Lpu`dkV1zxTu7o7+a4?YUBLMAD_MXfKY}XG6pL@11f`9!h$t&K=Mg7*&$Et7rujZ5*AQE~E0>5g|yk9lgH>4Q;5WWgjny2EPMJ_4ey!xlhWAlC0`lGBO$2>i36sK>Hz18;jGpT-*KmasEML!1ZbA;f7T@06VfH&>69&B36Dpd$UsLKz2{2Q)1D>QR*bLIDZ0U6(ERFH58DEemBPe2+eAOjMRP6EiDm^YMP^~}Ja)ypY>T*-SCES*e~kE+Eh0wyndMfp=Ht0&9+{a2WLo~nhI)cjU8HWQq5w@if3j1xbCy8;3{w8B>TyCPx(h!TWj$`-OULMCZZckYUhVCu)pkd17PnYQ#E1ByFs`IJK|lkh4n61})sSw-Ef<S>N5xIjlxtXry}S60f&){bdu(aN%P#j|0_c6?>(rp4cPS}3)lIY+=Ca|pRvdasthD0iNV7mpmE`P)pw)J6%@F>W!;IVrmTDDJ-mUqsv+wAh9$`{>SFaXAVNG8@n~Hg<+`i47*B{1+G0rQDIv!O?L5=+bnw`$kRxlEvA#;QKVwfZx!wbiGxPSy7e2!C9oUr^LtKpJ$%~W(|=l59z5qXbR4jogE5xb>YRk;0)WImyf2WL}2w^<^XboFKXn&UiK+fjjd;&%NwwM31Q@P(N80KAEv2kVm^v9QFSp8(%FaR;AF)vUyu*&*gFT={TSPX1yLit(GI(>=PXtI;=SFiIqNWRoVWF1cA7U7K;$yov%0H`F-wJX%xPN#u>6OKhk*vXuvRm?Y_V%}cYs!-5{k(XK`RdT@bW>yjUte8XrP6iGk7a~LJJ}_2fR!|i?}(C2_m#;G~_m>V|?tQR6%o9nEZ@Ppn*uiNr5Ym|INslJAhoR3Tbdvql@z_HnpiKy?X+DYmH9&UU%eJoT5R4gvsWb08AU$65Zr@CoPVPu7+8i#L*#6FH~1<2w4|WYxNpvIwT>KpiCf1YQEKOU&_Gq&rmZ}@~_C4t&ZTSB_Jz*T#H{$znl>MP_zrD)Q$rybf2)rmRTyK&g`E9t{27~e%zhen0tH<-i%B3-<eWid_=-NH6EAD#DZWw!^+n*Y!ef`wB@=?S|--Awp-Vj4I*9^%O6(u(1=>sLt*no^9z1o<yu7T*sTiJ+&bUWV2nA*+30F(+o%j~1G#RW2zwh<Coy}IM2(RxXy{yVn}wu@e44MJT$&f70Knl^dy*bbi|zg8$-xQ1fp7fRrs*k-TCX6R_Ma>@$Vw6mAt7S3Jp20xN#+-rRZ@Y^7SE{E0^Y_UGton$n;%L5nR@nK&|R$YaL0*SX}E~6%cPZN>P<Cp^%CrShmf8Zzs0ITFO^%w*^!XmjUafQT1{{1I(yb>l8wq`$qG*OLe{Yn{6U+}PkKCD-IqY6rOhX(!pDV&<oA6?(Rq0F+xY=ceXs(_)5;loY?*!nh61j%tIHL}w6h$A{ZC(s9i7dA=uge)f2M8K<LwKeRp^!qX{WUj2AJednX^a{7z5X?HOy<aFo&;A1y^6r-ny%!pFkuCBkexoB(Y|BTYdSXiicwoD#6YLSFl|Pm|U_)ryM&Y6S!WYD0Etc{H-zl$6y0N$E+I+vnD(Dl0$=VNO?;tMQ3kN2SCr#f@3o$@MlBG+##F~Y###(hqPO}M}rHwAm;r+p=8<^vr4PuDP_p9JxhP%+5}nJ3Xf;x7v!bBz49=~cn-1(%Xql9c~(cjn73Oe=FG&EL>W!q2qx5wDO+N3RKGh`kp-+|zT<4>)^C&J5;AWT6-Xnj%!hmz$XmTLS_SOv6Bmi4F{O#baf}|CKRwQq#36sd>9HME*4VkC5j(^n{l9fflB!M|p%SXMU?t9HsQ`@6N?rQWr(H_zUu)7Tb}BK~UZxqa5g&wU?c>i+q1joYe&R_Q&rhR`*exdvlJ|%OG^wP$>}t&owuoAKe|GBXOspJ`U;qFtGUGBHE2ZIzVG2E6@x0WK^+=EeS&vv#_AzQC2yfA265|xve~zcLy4_NW(4o}MG%sw#E{4p>YXHUm((EZ6bO)}0?V#!(#GP>Rg*KkZVfEDk7x~iQaK4@sBv7jDfa)zgAhVt;ipQ;?x6F_v5NPN2_E@h=F1x7ca>5_Y>AxwEE(=?_&e~GkOX-8uU5=jL<q^4szcZ7k$R6EcDVoQyw3Yi0Tp4SSj$0Cm4Nzw@l84Atwf2Y8t?;C{X>jGZ1k_}_psN5!kY`Qz7gA+ZI6F3XI9^1I&8tc|)M^#S@QMzY{I}$!Dw=4qEWj}FKqS{)4$gOk{Q^WtI;>-s0_{&5bW9S;&y8K}Y;E>hZhQi%h72B~SsHPyCO=5Hq-M<E9}-{B3W21{3V~3@R+9*|&$!{m0iO^%L@zz}3x&GjU6!S^S)2uqiZ|nOI!nJfr7)OH(d<h@kzv$|s(~)%vQuN>zpW@-soBc3Xh%OvM(DzW<_RbAu34cm137VHqfxJb`Y6I6_TosN$B=nHtp%L*CVXcF{Qx6Udoq@WyJi6;JYB&)bnp!ZOq~Ug%XxT<YO44dWHtK-P!<gPN1zFcfQnl8PMIyeK@dcvG-Ljp2z~CDytF<jy9$91icA)?0o(PTHW^8o%o7G!YzJ*Tu8+!_vZ}KpH+>ieSO&$!ze^v*GjDv4rKv)bJr9cHo}paE;}Jl4;PuGty&YCLKiVgvXH+S#`9h&_EYpWOI8qizet@tMGu90@ugF=^>$ms3Sxay8I(M9)cLxGm1iWv?(A`Q#;F32w$=CcGRB0ZpM~<y(Xz89b=+mrNg$C-v0`fB={`0$Fd?`r^(rB5NwXX5f?VQe9h9vOU@OpM?OB@3iY=RbxuT)24s@NzNty`+BTUfyGwM%5Y?+D8@G}VpTbIqvg$qv7E4Z8tl!-op6A;m&f(DW^7K8ppM4$Nb9;xv*$qf25cpf~tbU`YWEr3begD;gX+$2+C;t@L`m%=Lcjw@wea=JdR`E6Yw-YrsgB0QNC$4AgV4M_P2Lp?S5FRw7h%t*N%CDf*?OWN~g6xt;4XU}=ZpXayMXM&%RD6o#LWw4XNtU@2^TKW2`N%3!C&9@Xv+I1qRAmdC}gDVENL#hQ6p<EXPSTdi?C!_LL{=d;jbJgL1~f8U))RsJW1ccF|57%>jVvx8GDu0py;ndZRA-va)P69!<9Lds6a&7c~T0e?6Ryf{P-{;hRv=P^z=*H>vVC=KkkP!P!KbQoatNf&c>&3F@K3&q?cYHXN3SFt{bN9E#zg)3HqY~w^+Rf43zZ^4D15>^8M*aE5B^umUSUgdAdAP$)jk%n{4ZpBym(H7p$TM{5d`JiPF`j{Rx6*4A$fOewpr)$_JBpa7aZ7~w=JL|<0sUXZ8v77}J5_7<K)Sv>JehQi<E_g`HO+{ST{z$#_c~ys`htxT415#Wab)xmvoV&dITdf!s)Q;Ogx6jffhz<l!O^*!}qyH}lQ0#(kMGnI@ZL}s0-&(bkF1yrg1Xz)5RXe2bgW_0>1E*OahJ~6yBEg<xFXTE*1HxgDO2{M-FRqh~%yIWr#=@bTgCNq2Ip*TNzFXtgql<W4Zdy?9<&pJ5e#V24VcK;-yL@Wy%6kyqdRHj|n)TQLh=UsthX|pf9uYD>t&>d$A8K|zMULfLJ);9`j*mC$q1-?vH@?P!Md2e0RtSRx@x-y;gkge9NJOkG9Se;qHJTep8AW1PHGpKYz{^3vBRW~u81Y8Si6S28_%DTOEmyr<)}n{8#Pygw#P$10_Hn+m_J>wSN0WO5Oohrfo;@T6TvlvBdY+-whI5+u>7*CVkPNpD&vpUymJJ!zg)|mwOjtmGRKTsa!Z7i11GGpiU*k^`(Pn#QIam>Gbj}mAIw6XZ<~iYDrBpOUeF<4PVp~+%x?EUPlg<iDmZHIMh%!yh6nRvpYXYgGd{fR<r&pEUTD_H4ENBxZjMKyQNT9TdtNI_)8Z!7J*LWdsx{U>}UJq_#^V9XJa$Gu{AFZW@?~nE&dOdy3ha3gv1cHm<(RTf>h9}|0SsQqSP`MCY2yFHuGtt&;6ZVZBlGUKNLowEn(tra;Rs$7i444`!kQdR1rb?vaBDvU61;LKKMms{%ao{Gx@^QyrX)88n7DIq@xux_kc%AN0w#~pLjBIHS7J`U7yw0fCiTIQ-y1-go>E1BHH0Y9ipX16KT5@H*PzPy=Ulm5${+D8;6~7Y5H6Va(XK6=qK!f1kH3!?nEKcf@_A8Q4_iwo?VZpS^fh4fNK8}xh!LUopk*Xrrt2jbdt6Gq@NK_n%Ja#0H#cSeL@=Tl?>Q$_Bx))5$d=%6w{{T>NZINynZ-52NTdos1kf*c4Oos9%pH2|xhoMG$2huGU%k~%Mhmp{_6>RnEr2+A<W*bA}gJbAhhm)MMyvTR|=E?%U<V8ABNnhRfTi`&-z_6fzk>fm7B`Jnl)yM<d^!hmu;^72@6(1VzEfwPLW3JKvYud{E<{x~p9?jLK$A0Q2rgg;BLru&HMtk5%L3pgYRRpeN|M`!|)hF?#!Pb~e`V4cn7R9_+_wYx`NN?dgv%_t@FiT#ufhNIvUz1_jlPZ}2(Qg7X!aOkQjFQ`aT9MUohzv*_CLT2iTbkQG+b%SXvA~yyn%FIgHs%htU)_WLjxh|F5OV2Ha(GJw69Xqk>EPOwqgn5Nk;;cBkC>BUmH{!NDu*&3X<epdB5(wI;l4x$x$=UY+8BY9=8%((cteO``ewtE-7sus%D7ojd^5XIHH9j~&AX|GHGqQF<(88K$mu2$H8V_ahw!Tja1sHp119SWnM=h}T=7$0xk{~bhz<G6ntXtcXGtc6NE6XLWjzN}Kfjk#zklWgTZ(m3ZHlf9p;74|85{}1y)RhdYD<`Dt1%sH=rYTAi`;afT;EHy>NAZ-_&1;i73P`wOU=HQ)vK67NO@;$<3><ke3b+RgCHlT-&$D{t`^~<(SRjr6|9C+j96j@9QfzKEi$U0EHX+@fCrNOEF;v>e-QnkLR0mdLvbQqq(QN>sF$UO1O;MDP^Fbt{&4}?au$D>_QvZdx{fBYo6rW07}qScse@$oi^a=}Q@XQIF?<t%Pk_`#@*|r9mWb8Qmtm#F(pn+X@x(&}<_K+#aLUJBcegG|qpURMmC>2I2Os=8;N$;4vW&3mSnsWKY)u5N$SorP|LnStE#t$IAqy`F<E%5Vd4thphVZq01fN;wNKG}VQ*k))-4H7FPzAlo1qqUx-N?pK;Wu$IyaHL^Y@?iNa^cbLZiM=10<{IJ0Ia-$tR15oCQNacn=v-<Mh|PRo#=ZIXo*rg5$Tpjg$hOZiSnF;;)mNKSvBg?zSH<4j0Z3p$H@32E1ZnMQ(IMEqKIcFVe73z;2Il0IAGh3iQ_Ho|4lQ}SgDX+yP8`;@F?5X6zU2VRwJLS06XP~;-axrBN`?UceKwKcRK<@(<aSn50X)X<!lyUU*iC@x-#?5a1;DTV<__j)yBXevoSdS54?cxs_+L}miH@@=#?%UvfO3f+xp6sDIq;9gn1HzMT=)^$J2$lAeI4Eu&3Ghe)w92MwkPewY-vxbUg@DHl{T~H<N}Gc_6jMmdkV@t~Iy3Eb03}k-wjNNf&l_WqW$grDw!`;!hjZ_xhgy^p<rD4h~MR>N2fy$5^^zx(q3aN5%>=mL#y&Vl`auWb&8rs0@Elj@Wf*tAV*nmdLXF&U0w}&-lQo8g+=yGBbD!YR^(Eo`){MyAdbnLfrAdmOb1su_yzCe$FiJdHPP^n;3UvV?JA-&+4%!IA)kY6*eLsm6G-^l;A){m|DdJHIx>Vr$KX?B|8%ur?CavA7>;{C}THc5jt$K@LL)2gcn8`3HB-v2?f4}xCyytLWBAvxv#?s$PKvWW<7l4lo6b@u$5gG4nYPP83X*~3Zb&cSwOdqTPiN5L5d$-p?th&Kr;dO;bakZEriRDLs4nL?a9;rRJ6_Qmy<~rlVoX+y~s+J^LgEW?n-+r0J^XcKH|afb^5$imhbN@r)uuX+cZvXI@ynkY+OuC=^?$#SG$S=y<*N0=G1@{<$cLj6w9<KCj2AKOl6k!@S9%RI|1v9)W_Ncch@sA_l$H1qam9EF=6vNZM`1W60kirw{|}X$~fkcXPvvLP}1cCDA^H;8k4#0IbV>XBBG2qn&;*@?3|a&QQo{GEE8}=A!sd8LokE@Zu7Q{_tMgz$#2dQ)uER#uPE=`u-u!ob*U97hX#@BLz_Q>JkrRJ)yb4HD>0xrt>}Ws{3t)EqNWxB)Z>}nAFXg%zqGQ>AbfG>i*c)>baZI<sKCvv_VxOYnt1kdD^2;+b94aUv_Y?xf@%1l1-BO&xd)_IySA_hItls4rvwT&$hz0x-<%lM3!^pOUrpysiZ!8LZBIY#c0LHq6W*uRknmyS{^oCU7H9L>vpGR~V_Aq)@TX2B?Jj<1PPxRWOJ24s4r^nqVs-O_sO7ipyqaIO(Io+Fb~X~j&#gDc+3_luyr-tm^{9Q&+)xkgL!Li+Wc`Dr(~}RYAwg>t3?xYzlf|#N<3Jfzr}Uw}@(@Kzt9W4=>0T#eM>J}9sczv`woYJ^TC**1nP{R;zGUdHg)}5IB+Gj&b(K@(gGMX)nJ=!{kbV!;u$QO@VWMV%r|pVrs8<!o)ag7fjSPbdSS^*5HB+66LY32UhWWLV)6JWRi8sVl@7XG9+hjk;Q2^y2o`G2W68I(1EI1BW$r%(ik&*>UkcZThwsuLztZ4<|&p2J>8i)VJuVp1Q3ere(-n27;>`YV#3jlsV168l>iUWZ+t4?&nm5UA{ilGx-8}-VfDQvwAkFvwSoegilGr&F%rjks`*p5k+QL{NJf6h^Oc_ELxb3(1uvEq>VW6p0@T4pH*!C2NPRvtZsfp7J`by;S~@LU(OMca2Rhn#CWkjmZk>=@ykFg##_tpihAxI{Bl^~V)wOrDpk#2_kpZ3u@2<}})_?M;IRp(8j2$jb2{nJA%uU~hNfeH_^Sr#xsOJQE~z$)M^ZAlfBdsbp&7Bw1a6!#*a4+AxTd2YqFPg}Ixec)CyRRJkeii{s$Ue72W7*!`>R4@4g0l3@z2_Xagoz`YZ(W{(DB_FGqNDDFcoM<Apw_eGSyN3h5A&W=ygiR+@7Vexc%$#Ya-p#U2B&J*ZlOyObLTVV~1l8U43Mj~bW=X6_Is#0XE#O1m`64Fbx;(4W~^{Eh30M(WTg$Z`p%o6xhKkFwA2l7RG{FsT{cnla!>|0_dcY*K%rmg>1R><}+zzV|I9XGI_yW0BDFeYr~Sim_D9*Y87ZoWacNFE`~dyy~el^7BPCkgxQRO-NsI`9j2js2B&WZhJ0=%9xte=me6DP`P7f!5*abGodg_cE&jd*~PVDse+Uj;ryXfw!Mk^T2P6rSRN->iabJg(J;aGDJ1ReNl9r3;iLio8zQesx97kXF{Xq<&l1|pbyI20v>;Ky5If0J_q67%0!O+uo675c~B>iQdwnI%|)&rkD0X+P~Iju2PAgFc54yVRc!^U=%w~A5ng@iGBn2nhQe+hx)P^kbL9n+PW%+<<r0apyiys9pskgUA*RKPY@L5Qm1eB8JVK1b<ln;dc}MYe<>Y`Ky-@eemW^vOpf-aOnVXc9D%K8Q9dfiG7ark-?vU@tRW)m#Asr11zV_($jB%Ht6uz_f=HZNQ5B%@8_%>+HhA9tuMh$$O(<14_?s=zk14sb|x1TFXv`%cYL;U=#dp`t&+er3ZSUmgOQ~^GOM`^0qA792hI-28@?CwaCKL1hD(03u6=}{E(?x5IEpc{uks5)}@m<V|g5PgKjz*%-X89!i1X-VqEb3jDc$3yY1K{pv~uwqESDI=n%qsg6X!?*vuRT1lM>HJHM>fJ3Bko8Du>aC>J_nOT;EWfk(Nc6t;TxbdxR2Wq-++sPtEpP=f)NQZX>ymRAyDx1|s`Gm6-B1abB6`M@G4qhY;m4+kd~_9$Z&``|PeoLsm2?~%=&iI>q3`cfE1BB2{>t_bz9Zx!B2i_r?t*qsG%CHCYt0qI4~9C~#3&{TFM~`f<UP~?_|>)jFNTPl?iX;&ih^-6plCjYIqXf(cKk<UZuHh*bEIt5?uhZ=9Lv(QZx>or64fJ9`^V^|viIgsKd(f`c-L%g;XzGhvF8l72(%a_Zn8j5AgxYB?Nc2+Umn!j1zl_>eM^q6fh@!paUHK8!X|4G+DZ+@{p(A`iC8$g5EZQX2PrdKYcM^HW{x)P*1%2ahNzo&Il>FY`MY`^GdwT+6nD}mpaA!nrlGfw0@4(wgEw|RHHM^D_-N|R>J0In%zA*ra=U&pgJY~#oC>t?xjiyWf_Q7kXSP+Al5rbfGv83`oAY<apL`~0JG8k+1`SI&US_r_K}PB(gGOXvQ#JP4>~GyWHi_=^^JKW~%szlbAm`z<Cb74xanaRa2=s^p1%*Z*^j^_&2?zcdfl`oZi`hM=n^Kz^^vofY(lcZ7AJ$#N>O#6wus{Tey(8?p9U>0<swZkN65S0UI1p{_07@dFrV>~7|3Tu)5UTDafeY>6SqL$fnL71n^Yf`_SAE_s!wK?{=w!>pd9v;DBh(1`8+iQcnm5kq;o@9!>52&|tmg%}wc#h_EB)pnUEPo;*(ajohuGlTD4F}lMT^8dna_GM0|{6`%)G@x)|yGROWkuhOWc^|zuC$hTV$bsQ9Q@sgIBb!;uuxz{DQ709WdUfUk!=Ft+Ue=tiA|7=?L!tkz^v9#r$(ZL{D!1-5nlQjlEkXSF<-W7TSzS)h-DpbOuH1*Lt6q^=VyMAD$atEPjU<J?zQka8*k_2zsH!1goy6yR3S?1~_N=Tj!6UP7EP#cr@e0w|Bxe@PUF%)Y<GZs!OnRs@3S4{2P2D;nAY^HI3Du1UWv-n=8P!R`ez+=ywuaMxaZ5Qmq6BjO*NA+MEw`ue}9H(`FQtMg<$OOfUAIbw7h`V1OsU*n&}r@pkVYgJZrJj6!YbCHNYc;phaY`T{?AJ^y8|Mrf)_>%!gR?v$&k@^asYD^xmjwtbTm1=O#X5nKR%LtqLaq7$hppgNOw)y5fSgUUEs_+J3SJL<Xo8!~7>Ouj=Uh0I(>3d6P3{~u;p3oT~(nQ`HH@l5g72qhyzdE01B4&1$>eqcweiv}&6UC5Lmk**8I<uagSTbje9%9cb`q9fr8fcTgu6c>~&Y|;=M`5!H5sbM5^x^7l}oG1?k-b$c@sB=mnc<9uVemeMGjeT0d7agK%Z1c>jTNPv5w`qgeUR^OiC?U_v^pNdC9D}!GqLdG-{pwg%a@0IXMH^7gSmL*xN1z#)rh8KJK9ZbndIj*GbY{+Br-&BvM+(op>i+qmNiTxhTsxUa92bvoG5PMD;mxU$*kHDkYM`H|7k0A|1}-DFOM=3v5#~)rc8jcP@63F{C*3VNY4%U6zpC2L6*hS>E2fl<0CLC=I4NDf*u8N<e979VFd~LWoPy9CcWu<LPHbDu;=j1eLqTqa8kR)I6;rYw$H1Z2y$=HVKSJi^sdSU{|3Hb-p9dswK;>uTN(>1qeT(UPUcNPL$iq*`%c#@SZ+b$35DRk}TynY$KXw$DUcBYgPmMS2yWWHgj1grKcWwwtcrL**4;#05u(HA4x?Uv+A<*oX^Mi$aanvkT`=#9}3~GG@{;*tVG=hNx3Xr5e$fN~*c2^=FK9k9dY9AtG)$WMYPRbhCrxy|<XJFRe!nCOQ_87EGc0q^!6$_9b79s-ad;<u|=z{cls=^(hE|Zfv{_zDfiK8O3#=Pr`NK*Gpb`;<rn1$c7pe6N3&zb7R`%k|}$nW|}62>kfuK-EV!p!RfgH@2s*MPR8>YB+O$gZXeYI8@EXRv2hU*m3k?B>*3tBRd;C>a^-Xj1B7j9t5x03Ha7gF$>8K~NY>us}^xlGD&XNv*7!<-fwe(IB8*=5QeOQ7Xb#!)ctg)6Gvr_nk<lNVrsR(!)L$YyTCOvEFIAr83A>t4EwcH^gWNQpMc1lbNR%j(k~(A+)3qSxO&63{(U&Ub1Pgfqj`Ryw0cT_5aeJ6fV)>Vj0kiSu1ISJNrP+tjbTjbXJ%SlE@i<*QdI-cF!}=N&Q}E(*D^~UiaZNKL6!gxG5VFiQPi%j2X#qwLwp+s7JUft!Es&f8Jsdso@M1&c-$_egk$)rznO|NtVF_k>+}6CKSM>{vk~9%AX%tw}#f=_OI%~X*A@$FhLG~KAX~T^et8D&%XZzfR7x?caQRD;<S?CobdPz{~zzB!cR0!Bj7`?$10Wg74hKiXiD!B^nZ>92Qy+R{}%UXQ6Fqf6`nsf(V2)crsSZPk-RDR6rgZJfH%S$TjeasD19e5{6qOts!M7VROCf89;>(zWh4w)VPw`*6uB^a@y#i^MAuC0Dq^q5z1P)|U~k##uzhRH3EV2)XIXt{X=4$+F^|KJB79*>fm|5KZoe>ZwJ%1l{(hZSXA`zZ3?9&;z%>)&Xei&dNWOAtvIX`7tJlx9+iDY*(*J>gyi9zG&U+I~{pVU`#}$0?`j@?u$Mi7$uJ*Wr!jDwe=tU4vyr;wt$)tKXIY(1_KuDpY$saF=SXDWEh}z&13b4tlEa(!n?eqrp#Jz6Y8Y|1$*y0pRir!c@@544RqNa94+|xGp$gV?0Jy6yN_L^xb+I|-m{nQp3xBh_nFaGUEX-KZ@GCqe|hDj{Sf#r~;jGGTbqZtE~Fay>C8G7<tRH00Rt!S*Js-k2&+C@|@!s_J;HjkUCaH+CLK6vtSEd^9ZPJ5JHUAEfr9NVq&>V3vo!F|X}9U0?pLiyHe*!FGNew{&o!XU_B#u&t|0%uTQM-dAfFnDN~G0;HRWn0X-!VSQ`<qRJ?wm^R34YID4BkigGJUsfPY7+=oB^Gq*5=IXQh>hSHIrTQ_40FLT85TRGiDOxiw%ani3>5<R`L>VXheqZ1dpjy%!{EZM$eMdoV3Yl6cd|TiZouTn)BaoXj*HOo770sZV56?IQkW;YW|BH==uuRM2Tzm1tTSgd&xC3X7CZB>FN|Ts9iLAR;yfG6DglF7yqz2}z-exzpx%>ruAUL)+kY=Ve5ymToGviCWuk*>DF_u=qSmFP1tdNYs*n1NVJvDUnZlDFlf<zuca7FCU>K{nzyxJ46ZwvkCl2=sue4OYzUilAi8YXONH*gUv1%+(1CNn|Ngtc_C+ObzjJFiIUO+`k&TQ)7_28S;f}WVRq5x!SKBP|IESybEXFYX9CVoiAU;Nq%b)NW+h;D{E_I(~~VCT8&w~Kl7D5jD8OF=OVe(DUFST)`~kYW9f=I-b#fbS6C@YNXiEkvP(jNrM%a0CADz$K~J5)+Bz5waSiX*b;t%k!MQ8`0m;Ii45dqUmOy14;4<Y3h=deZ9biIWlIJU^7(jgYreISoj!dX!VRPo8RTtFr<M3fI{NwTX2YDnoU5|u8$d@;TfF&#-0sybw#+8?bMF$?HKxB0AJ$QttPd9jE{E|4m_Rdk1j^VUIHAN07mSMGZ1y#0D#b2o`$ergH9s|`YD6)g=WgbZCD2c{YprG{j1s++1<VA4B1J<2t)<|00aO6dH{d`egNF&Uw4Y9k6IIC<1Y(3z2Hj3dc0cO`CYbPfOQl*SQ=D%24^N|eq1H|uK^-0;(-G}6eJWV6kM<|EbC?}<$opjmcB~}oz4^XRflr<jVpERB9pbww$pLf?L=jCD+0pwob`z56|EJ09CMEL%BN20q?NuTsQDWP4S$OVR>zJA2mzWjJy~buXpS;|5W_^acyQpK2hqJmYUAd$*XEi+AIqozZ70gA1xBSMTHVTIGDTCTC@{Jk<RheGxLd=fTAx-YjI0~U8indGtdbSAi&9=tbz{I2458=5{3*JD+M4TorP6Bb-CbLQMzB<UDYZ`DJH3nnn6F&5CB5^q!8$)C-{zXBxlLmv3$7_r^ZJ{6ZIp`hP8|VCH6SIok!kgAUZq!y1U+|`+G`p+?fXbYj*EligDsGiEGVNke*jA<0Nv+H&%+ZFUU}UdCkV7|ixtPpO>8uB6Py6dx?WG<izO&ym--|3k@}0IuhQ62mjOCIJvdkAbSmuc<IoG<v8rE8Lp6^uiR#FFSoZ7N5Y8e{MF~$CvXj1ul4|JEfS4>kiqT(MLr$^=Z$Y`_bTOLqT8l@ZNdl8$B_93Tn+*@sh{~C-fyJUs`WM?dXA!=k>RB8e9o)si%g#a5N7iY`CyA5rV;8xrSPZHnFgPYI9*<9kbGYN1PMZ{#G1K7Dvf(T$2vsD8BteXbh|EYJ5{O8WB$W;Wa|^Ni20+U&9O*`WVS(ADAWamiQR-2|Bb<>rA~Jmly@-@3WWIl_`63l6jGQ!6KG)%oe_9Yt?S^limVP%fpz}XBN?P^|zE6)hI{oitJ$#~(jsz2Lt7c%<^K5qI%koj3)!fk|FiCR9Z-JVIp2M8q+KK-d4g{)<d~T8MAC-HRo0}ELmtnV_edK8wq$n;4fe}60&}f!U6>K1)Q0&swjU0jg43|8G;WE(7Gx^Anz#n*4jrF?9ahYC(ToclTUnP{2W<a_f$e(QMK9--%Imx#kY{cH2Z_6!Nek}8MMoxb{^sy>DAoplUq^#VIXjxra&wr=tz5cFS=CNSaIoYdCVSiE(;8Jab$IyO^6O0ZAUXl=LfJX{5nt|#X{6Lqb=P%%zuM0tfP^i>TF1?Mk&wDR(hwZCK*nS`6OW|yVXm-NJ*%;cX&@M-HC5CSW2n`6&mY=*K9;1l^)3H4bRZuz&20&4+=Pkk4J<^Plv1%p_rEx(?Uv6Q28i#X7Zm6YI0HH0!!)_i*f0eMh0A4WFNlXa809x{wlH5vs+L5d*h<gd3&^onu(9^v>au*sXS`-0bD6_bwxD{J_kX(~@4YQ@@w8v>*CuHtt^hzv!UAWTCO`iDH&1K885#F?;vqZJ8Coocv<=xY<vDnQ^59Yu)Fg>rWrVX|-B&Pd)(Z*JnW`^Kt{#dwiT<!SYGJLRCqMEuiA=&Fv-AwWa+ODsx(o|E4zvQMh3L69JYQHzd$;R7%x2)*|f^W0`L_+d06Tg7Ba;c3L#XC6s!xanq1hM<Su0_~xa`kmsn*2Q9gGDCtxF;GrQv@*q_N72}qm3}1g?<XNamDgr4d|H?b&hOsU|GP!yvN>ZPw8I<baYni2Y1!8fsI=NzCa#actcs}4$xx>;(zXc%lH5!OqhD3m+Y9hz{J3K%meYkFzo>cTsL851EpT(pLE4rYmKwibAw}@Zq1j_vv6L&<gaS~`Hi6tz`ZnBsvkyxe9-P4chVbbb>5UO@RLQ5;9moascWr*ZnWwdtxm`|TNrRg<%dkF0OgqQVSlV}8j|*WJg2`))nKZgb^nc8sN->+-767iGb+76?Z#3&ck;awREdL1-}@@?%Z7cxvnN|I0K4@2VNRVZwK+7ivS}4E+T92UOj^cEUcm$Sm_{hle<kNhCPuS07==b{0^uwX&{}AQPte3(q}M~1MW^K=%&js%mXPZZ6r+gk0ny7-WGEW)&|4X|IWk4p*5;?#D>w7g_U6$R<{)*X8rxW}xxoXvO*SN|wj^*H;*BMN-1q`T6{c2kMbMcg(Gv#e34&q(=+!Mm&CM|ys$QM<NQ}UglH|8;e}zg)IDc_-H1JAPLsXF?Jq4OPw_Du>okLEZ7?A-^pNR$$5pdCH%=I*m$~+hfzNQi(=v3-3&dN711GR_HS0+S^$MjcR1$Bm}V}Xk+8%y*w&Ao7puvtN9Hd@?ZkhNthSjWAwYLerdp-QToX&kg9FBYfySVKd>C<-IQl`Z5}+)_1kc`<CauY|BU*1a-M4^%#U(Xqi><C1ufG38#8Z;iK>!VM(Ht8gp$&hUb~5|P}IB|r2>kJ^nTKqXaz(#7h#$OZIqpwIh<W^J>WB|~GO>5#N<<%4qflsa&X-lc7T1M(<>gKJa6;%lk;@%Hy8MKJ6?_dT&Y+Za2jRYT1aT64w0@fu7g=OSep@#Yz5K?-DE#jb@c7hK>TM6VU*UFt@5+|6q*Iu<k}UA|-M@WA5O=-j8G6cGN%qUp&q&KiJc-9R;-V+a8RMds)sI(nKKqF`U<r0ndfQrISdD$3ERR5$1{D$HQWyMlS42qHww9Z-?rEi3g4RGU<q7f!o9eJtI}z1k(DY_^m=3ixT-gx}PA^dMZ2+92PlN>6gRrE+y%aED}2Qa-zuAtBg6Eyg!Pij-ZO48AyNp3%I}BPOZ)V^*&8*zy7qwd@E51(F=L^r4qdhkqb+x*rW}Hfrhgx4Z&Zh|oBnug-8w(1{&9jg8YmZ<EgJPHzH$+_((hE(5>M-d;3nr&roX5DHdTiA15xi16@^oVH!_-35l+D7)PoT|FZ>&^l=8J^@yS#aWpbSlt#0l@*myz?5(PCdjP8u)AydE9aDO5%+hlZIZpbNvWBdhqfwQsMVZhH9u~$m{KWmj?9A_3zvit@!5oC%)c0pcfw?6j?W<+LjCk1@t>?#Xo=??uuUZ<(=eV!N6?0~L{TBqz=P;ewdQv8)MO2zY>`Zz5ofL5qzqF#tZ)sr@zVciD=`y1d5!ZA_FYYwaTp#GS||X3V!$D1`$Y;u-iN3g>ya39E<OiBH~eMF1l#*(+zS%oqIcR3*~)`o3xibHT7j3CpGIYIq+!+?`pNOpRX?NvBt2>XPmtsG=F4v{N9T3wy>m_XV%Q*V*_r!Cqu4GcB@cWO2s@`5MK21~0E_J(*XLIObQ`Ad6f2-AS^-Z#)4aZ{@trAX8LyeFvxp$wj^vH42Z5j}Vn`dc16-@8w4r&5e@jstv_^P{GGZ-yjE>a#CJROXq&&3NHB#MTEJvogOg(3$(6f8c(|co<7Zpl;UUU6iM8SR{b`6`iqU0?K-2W^+s7kSblZl!^uOWd0-=DIxwG%9jNu`?(F3r?A6te7Xf3s7^fJUhrQyzIt;?~6Ie!!o3kqR{NmwQu5Wob;aJoZ}9Lo6PVsCp!tzGCU2#;SRleoG|FTP&h7qVF??y%&Fu>#UWG4Xrz+QLSf!ITJvRJyUcynF4z78C|~SHp5o{oULWD{7OKQMU8$J9^_q=m?^$kkZ#d??zNJki!`PoiMO-7<c3$qG=<&)v($o&=`5P7W>l-Y+!r0P%DyXXtL~<IE_5R_;YO)7t6Vqx#Zv(!OcT{G&Q`+XEHjFbN)Xlp!u4mH&sA`IFv6}dh1GOW+U$M_37h8yy#s>yPS1}3euj<hO=!q+Z)GHsBBl;wK9IXzmIlX4xu8xw9<fP4EfvlhU@3-dCP*P~Ld`o=yoBO#f2S$wPI}m(aC=3Vda-1rr(Y~o36v@E=l;90Kr6pCwr9E3O7XS{2f6GLZI}O)m=3ZO<Q9O;6!jJ?J6>oo+PIlf09<<N$0QkK`v(yhpW#_Z8#fNEN~E~504~F)J`;CC#NM2Z&TY<#({N%OKp5I}f+%7liZ9uDlWx6S##)fMwtGNzSqv6$xQ=~6^jz|c#Av48dv4)A8fmMyx&M^%J#1^=^T4Ca)F^$;r?1X%ETIIH3=5zeOwyWN=o(<zqE4EwGmr|P($uGrMjG{NvU|OXL%IKH=;GvoM1Y9oRJGJPH(jGv#gQ=bm2w9iE%?b>gW=|D!^uY3)7ah`dwq-Xd@z8RqAaYB3s_EmpN{ew##NdzavU|fFYWnBDS&IMH->uKVvRb=7BkzGvL<k$T*Q65V6Rv+@fDqk%rn<+s)T<6@~bukH$}GYnU|-YAZVUyVa+xlh`{{TFMs5E%nKNR)nm3F(tK_UL%8ewI=Rlz_>0YBJ1Dc@e|1U`HB7w%_=In*|Ie<8YoEAXoi0cwii8RAnB7&MlQVaCj;(PSr|>hFz#=jOjEd1*W<JvCe0w=A<1|2fRm)2w*hDQMDCsL6;n_=B=cv=_!b~oryAMK^nd9BwO>9<YN}k<9-rJJZoIQ13_NMwZ>Sj&9_^!1Ep(HJ}g1MFEbTOty5R^1Fp<e`sM#&xCZUOg`Zwu8O1z|VIB8|va=eg>sFJf+S>%U@|DQ1I4s~`o-Q9-Yc98d}Xxymnx0xhA0M6`G*eY`W&x`5p-Lneueb<0p&;mJW^Gm_d(Mb{fV*gqhG!1uo9HB#(m!Yz2c$V_z$Lv%)<&a#B+&9QkzS47zG83P_InLC_KcCvuRZb3kZx1ITYxv8)f-f7J+uc=X@Y041h(W*`snVE=q%uG5RENHkH=rEftO-h*t6neyqV9^Zx`C(G@RIq$}XC_i@7RYFO2hCeWp-J`!!oU}Y|IC#IBpl5-Zm2q~lmtJAc}D;J9OU{+fkljA71nLkJi**>Z!ZiMI_A_!Ox~jDT<Xe@%L>FGU>jg;!+UliIGTJLp{DzS{#S}|-=<1tz)a}_5fj|B_Bv!JSjDp7s3v!wuy|4Jwp)&Reut!(HYmJ3p;@C8^$G^1{yqOUIG}n^ZzJ5|>vnH8;tPF&WO8Cc{<V+^k)zs?g<<yS20&xqIRfZE6dNoXo%@b0_8ms7ZTOp^!SHZ!;P4lYXV3EZk-qW$7Ap%?-AYdf+WX26Vqvu~b=g_fZaTkksB%X<vZCF#?I$k-sA-_UeWUObdTw+K=kPx6u9;-+OKU07#yucpl!hNN^iv*n=%ZuR6a6R0<sr!GGn7|;Omp^`*tm5oGIzr(mbI38G^l_gG;W4xOJpjbk7I4i9K(U6tspivTa!c*?M*0L{cO;E)B^1GTm6LR-938a#(1)!kG_cX-zBaRS(LuzMFwGrVJLYB`ulmDmr}LauxN%yp#5VqnaM=2GMv>^i`EDlW?JZey6AIAA95hlYe5g+5To0TL?C?YB$3a$`&hrGT!w3s)QnEn`$Q;U|6n_Fg56ulw|_>l$K@kg+`&^d37c_Vq~M?X64PU2?7DAci^4ALYKY78m||B-8EJg2R}*Ux@xshXAHnUMqgz(B+63LfYd^ZFyvfHmo+y|67;y!}CAIDaroF!l5*N^iW__{Ov=@X8Gw>laz5+z?AI$DaflqyrbkVAwTD8q^gyHXg5e3K~NbfS_+IQvUsV;k)b>gOxHiW+>8RdG4EsF2(=^^%=soF)E@)YyDkelX=W;Ovfxo0uetH>d+BrNY^s*im~&QcYwA_5BtjFL0&-x$JItWoXfhFZ}DyHVu`%t9MM&p(4(L2O6mhn%>PRF8>VWai0=Pur8fYwd)VZy^Acrf2wmuq+rb4B@O~G^=At+)`)nzNhPuVq=}i_yzQp2RR?>5O<8=t|yP0`acW9-`BhyD-ay8F(_^F%~w&3D1ig(Cc~M|+yQ8RT`wi?gW7hECSj8LAS%gSL?iszOd;G7s$v+BHm-(P*tk&CZor~pQ?K6RUR_c{o^m=eFwR`5-0b~^KU%~qJju&QTyLNeg$1-&%^9C|uR<S!x-JP)wU8Ep7b$Qqg<Mf=SH-!d=(Zt@9dKCxi8`_mAM0k|Ha&#<Dxs1?fDcQ%?u1=?oWT=cnchW1L=g(VnUy5uXPG4DKw1R|Ta7XzA9{b1?fvd#v-zb^VkY5;uI?sA+X>wGX_(kIV(V&!sopzE<ynVrs{GW!`|GjGKfXqaA4->QL<Uo$WnX<rybd4?xj^s`l!~0^W-*jq#NK=?9^D1TP?^oCb2pN%F=od|#4!k#rk3l%jDuOy4#!mu8B~$cY0GQ7mrTWUqI3S3EW_^Ngz~~MP&F;Ve7*RYB_}}Bt`4^XTA8<zCDRu_gSuigW|ak!(LW%6vF*ipUdiO2bIHvk0+58B(79OuvtJD}di{Z*;0Lv;9n@~#Ilu1~$0W`$F%9C#nq_qSUGQmkLvqJ8J<c4Ov~NRV7_-z@XjVsWG<*caDM$yeUohliIq?OWQ<h!oT8hnqR;-As!Kz+Jm1K{m`AH^8-eON0RLBErsX!n>;25U^Fw8K-IAfHl?7@nTJ-`bxQX{e+tp6aE?SAotR|ca&h>e=bCo<AV*4vg_$|O@tvUm1(F?KXC!z{$`3l{<a0^<R6mLw#Ya(+HicGXUQAUvG6_l?d<D!mEiyxta<YG-Z7BfDxvw41LZ=MA0jS8dzg9jzOQcmMXy1)U>KIINQWduEm0v*(9v4s&c@P8^>g^gS96Keg*v_MD+v(shcg*PkQs=exSO%*52l_Y+KH$Zm!VAR=04=R7aAXOY9BRNC)Uiw`SA$F0w>;WKMh;zaaCE?jtViUmXOzDFb?hI|*Xv`qhBte7X>vDE2x+dyJF_x#mE1h);84^!IRw!LS!wgiUt_|Wd_w$Z2DN<oIQs~(Si_U4BKzVw=@$L@;SN{J<al-WR%ub@cZ2}SY~>54GU(E|?Hd2vQK9}(xneTeCeLPtrA7969=4>aMg4<%_1^%=4`QBDs9kYh*54<}Nx!zq^RfJJ<G05Aq^SX6{QkDZqhJ^=?X7wLfyUqE(#(z%)u!YKiu11AYH^Y}>rs-v@`!Q}*!0Y5JQ49IaGuTs94;UoofJqEDgxVmhNjF>lGFkXn<=wXqM9~wT+L3l(+V0+ilQdhgJE~o!s9TqLYA?1XXzKA0}iqxo5`X_p!gk3mGVw9jFB`AKL=)eIwDi8eOo*O+MO$i(vM%lobjrp~`mZ*TDLz`XJ^M;%bcS3}y$q~l!cE)17dN2l{2<LFn1r25=K17s&@<Ji9vSr7R<DN=8XumbEiI;Q<$8dtghl890CH0`lwI!%Vc5X+pW&J*WiJ*J4)J3IKUZyqLShfm%6oiX<&hJf$!wLr$7LKotN{lb8ZRKw2rY@`;fe%InCgwquvO%bng9Cgz-3%02wYsfVRB;3B+d!9@S%S$WO$1naj2NXbE-s!nM_o$ieIu`20>s2%%px&Imc2<Sv-{$5wHQ>){JX`zqf8|$D1^G4N~$^plf7S1inDIUK&E>medbe2JYlOyfbS_|%0;+<b$7(jYAe&Vm0raZV;J`xX`mG>f#OJxPOf_(s-W7Gf>&kK!qsoQH!~>rY=y%zU?herRV&8UO>E8Oa?6FWt9_B<QZK6O!XJc}ugc07PbbqT(vZug(RAVyw@mA#nPgfrttgto`mV4I-wVVzCMJgC!CmN*qPeLXV+O-~FAe>sbG4BVV{;r&rVQWh?z<o9gRYO|fNY^!GB0KOW$F<wNcompcb4C>Qoqo5gPDmfNMhh1^~}35_cF^|mn!hyXn=uA#he%r$PNwI0|Uht+i<1QiAx++GHB2)N#^OyMy-+o)~smY%)Lo{CkPr)G6)VZs44Klu!NT@(w(#33?E7%-2ehsNT}?yA=MO+P1yy#b*Qx{XwR;Lm^TO>-Y+f-EWEgQT;2USx4pTV?etfXzK>TXTGO=$Wz8;dpcEw_x%Ei^K^b-xK?9_;@~!pZ9>;2LHeeCUqE|O{XKt(fu6}?Q_TEgta~f?|S5bEU{N;blQerp8Y~vcl*IGcGp=h}^5#%!VP0l)9z;-ncF}1ytv)M{#jh^dP+)SLFbKPocI=+M0D@Nf!?B?d*-pzn&*af(HI7LYij7#xxf@|uGgBuF}s~zvK+C61|7wfalaoG^UWN0K@uO3^{kmYJ87Olo&X&A;|#}7@nRAQNJK4QI}JdYmOo@zBK_~*$JPISN4un@~#^AxRyJ>tAxwqtK^(pjx<9>0MZTY6ia)n4O^tdqt%!GxmSN}qfgOROx_07HPfCldt>yD1Cb3(UUD7<O&=M8k|=0<GW56j>G+!VuYw@x~=%Zo$=RwOXy%HCOB_?$vGCu5-R$6_^oq7&*Ukl<l3g_Cxh%_NB;f`iEkJCXHOro>r^%Hdcj{+Es6@phs`Z!m?S-TQruJJW9_rJ1cz8c6v2`EsI%A?Y1@K(OXj?MbelDlO<2!_x6rf%PpgU(yg6xSE%&gdRxlAg7t;w)WO8v>OJ++t6LkrU3jLm?=&V;(WW*%Cyi9jW_@huSY6h_Vlgqx^FEFgSv=FMkaWlb&F=80(}^X^UOEXAV`7Y9n*}ixZt}j+taP*)JCp+BD~?!F0a`SsrN0yylw5s5(Pco|7+Dd+3Q4-8(Rv)c3g45e{wtNOa#f_YK3BV|QhEGoUA~?D?9^FybenBnPuH~t5iCUT=`G0Q%a6boBG|}TyS-)YYEQGh?qvN~-+j97=zY4i)5TcnvngTq|GHe!H)%P(_l9M1Qt8smwwUq^b{e=`y*dbRYl?#a-4SxqL$!X4+a0|-pc=`61P;ZWW9(Uus?MX=EbFEsO|~k2DyvOR`57^cu~RmRfL$m(+P3aL!+8f1Q3M4GB>pakuur92+1qXx;MX~!ZCT+@m34Qgmda{riuL)>o>ZWUXYEGdfOaUTn1?u)&guZIPwCG&vZsH8T-I7Kc3Roin$qsh%|!Xy|Btif??8<H+S8OOzfvowYtq@H>?3T)-9hGTon*uJ_HG2OdoMGy&D~mPb-C(G+HdE7s#P81Hj4TQYmkWIGtPI}WW`FQRC@H6)<O59?sC#Tr3$pYs4sd;j8*n*6c^Hg9JQP6w2NUWu_wDvRIJ>BqV)UO<x*j6Qc0D{#%IPj()U*UeCJP~wrCmK|93jOo_@Y-*0qmSyA5<#USBUTDW3+bxu~RCM{NWIb1(o95)MZMGKowklg2oT=lkS9ND_*XM2tdbpfm+V7|key03-qgFfafF2mq?enK!f>AlsnkO<cO%?bx{&h47oit@%;Rq_@^9I|-UUAD{E&T~f}cX!r2EB0=@u8=F~r#}U-~XT)f?`o<d{QPOqa^1XQ17_x6hYbssZKqjuJc?M7~oNNZg;$#zF5lEB3WG?m%Rd(3bim6INXH9;lH+EpG90bWxsmN*X+(y313yOeDHEINNE^^OXf1DcHtCn`p{~!E5>j+Cf&xcs-oXc*6yWQmbg98j}-Ylp01Aj9Oq^&h}jvGmdq#&2<6A9EN>tUy&=5n;t<*$BeIQ7zFM?J%7zW6|Y{QuhLApr^M*{O6sCZ(EfzP~&@OSh-cLeLBk1D~Ly2^KPo9aTOPH$cI-K*lM?!p&y%wg*qqbG#+dY*;z?xZ@S5Njr>(g{Somz?etLbA~>`#p1^Q@k}>Q&D|N_BmhWDmb9hzxdbj~zBLLLf`hR`6)!;f^e)68!I9!r;AAHSn=AcfsQEzYEA9wE!R_k_GCG;W5MFwIiUtlzFrwwIf(b|*-7GaEHTY?gdnDs<1mR=G4MyDCN5q9MNy!Q(5)(O0>V~SV!i``~=07eaerd*UYJdmoSqWogWK*~pCYv=zy$mIrFwVg<9e)nVrf67Y)#wI}5;w4nFh@|SIDDL3i5DWY4+}9&4P|9dgD(<=*hB@)7Mq9$6|8q`NV&>Ow3xc}?L5sftP)1hnm#y5ojVp4(_cV8pDCjJ>0W~DcZ9ggg^ytVuG-VZ78bZbunE}%3&><!g~XMd4l=%hXNubLm}*nnnYfz`Xk~lu$sI%*h(|c(2(i~vwZ-ab$OMP9VOY`#*g;D0Oyi+!m>FXU9jv;;qZ6W&a^)A#(i4s4m64cWnkkaU1uXqqAY#5!U5II<l00oFX8alvhw|9cZ9X~Ez;<m}@Cg`4ZaWEYMw7){XHnK733=7Gm&-NCa(7l~k*9XomoWH*U4lB}u4y=oDfWH9Ps`9|b!~Jz=Sd%t1tOdt*9i4!eXOrm_B#N2Mp6oP0QiHvH7OaE8Mq^LGTtjBMokUCMc#*Y?2*?y;0t*dG&ZUb;9^v;gC}7|n^Zdk9Jt(}(gD#|i|ypLld7QM83WmHTnTbK*iVQf<+xw|F-SrD4X}pT3Gxz!Bg1KSH}PolL~E!-#1ji|NF(@U;e`^xlPsl~He?WSe=@nXS&vfK-!+jDU-;r}oZNFvZE6)>>`2=d?LgIIE>8ac6kxrlZ`y=au;XnHmxYH9z_!A6gRlp^>4VXQ5N$rh8Er=Hd};@A*flIWV%>EiJh8&|999C3xdx@Pxckh4HRQ7S=hvqP+gm(O=7_<>!``Q%vOk)mL=Umv>hm4c3Gsw(hGbdtA#~ngEwohuL0+BEE6`V<Xi}GEkb%V-2Qy-vf3Mo`%?%iT#qUwm9id7$WjcEe%w{y6rxpA-6hPR4C3DY8A2r41w7fnHq1&hB7Q+Bz(hWl<$2x-o%u8Mm4*QdoUsYF;o4{^{{hxw=-G?wbFa_48C7!J>Duc{PZg66j9ngQ3bE5`(G9l~gOZXB3NmzOIoxgiNO>^_mwBW&Xiye_YsMta~xLMDu;|4)L8}5v^nDnf)F-H!y?C60{M4k!Qb)Ybk-<>`cC<~vCfA)*2NWKg(Et*k`ds83-Y312Cmk@y~2<n!JOu@jo^-1nK^|6(&w(bI#HiQfisgRR19@|UEzNv~Ro&kX9Amgu0-y%r<u!SVzAGvF{kfWK681dCT4_m0ajN~$ODN`0w@jrHa#l<Tr^h#*QEcBk#_!1oy4~ZEwW)%%^bX<l2Y(ie&`sgy@m2IeWBit<)l_<KAtae>^@gMBahNh?C^-PA*sBQm=#Z!(_-)co(I4ZJb+T+Q2)szLVksT;Y*of_F$S{S_kyxVuQ95`%ia<pX+=$gX#?4){<hB-URag2^mnqV7plq}EE4Tu_W7)hNw#BT%?DCtBPSLsyX))+?hs0}v)}?aQL4+&PNYy)80)oteidxrz;)1aslojTONjM`#-E~0@|0t3@<j#E6%`o$5T?)w_jv=_%#83}xX(-wd!yT%3+rFa|&z+};`|_<^FYN`zZ@~MQvKYxWi(No8jGNVyh0-(jTz@)|jIpzxg{dc<FA38nVfBz9dr%|yX!HoJNT-0%HJ7DEdTbt0`2igU6#FM7SZt#4LeORc+6Gd|jTS>;JmINOK7Pn>n=&wOoD&F-UEYtUZtM#W{17i0R!*U9_esZztnv_)oQGmm_|{V7?IgqS37R(qwkufLrmii9ndADQXEZ1(G)%k1lw2MU)PW?Kw>EG6rE{9HS2$HS{H)e<osROEI|Hx(TijTfYRU4NYTuY}j-0)Z!#%~OOraaOkO+7j8B$;5>4lU_8eV-iA5;z$@LW6NHt)oqa3%@1PRM2J0@TpB()6)|Wa-HcQ3YbIMI><%Ng7U0&DIo|shSHqYE33-F_}sQ$gktM+X>};18)+(?*U@)<uMJ+FoAbe!CQAd_1!{9=k*eB(_XX43%mhqs!GDFk=G}$&-Id(tveN3PfoU~+1+4o>3SxIfsWe=6UG6*cEY=@DiubkQuif$bwW?u*+VU>r*)}4X|qf9ny^PH0=@eg#N*uQ7+T!3%V&e%z@6}$1k&ZV>y*}5zmn>MHk&2}Z>=Ghj=qZPqd|nMpTfPP`wqLu_}L9#EJ0W}F)uL0hELqZ?Q-z3&dzn4O^~PAD}`n#Bjg}D_Lz5Gk(keJy$--6mSyfy^9<K_6(u!%Z@>P5RR`)XUJvo_oQdDoX572l%I_)%JT0Qj>9(Ch`1Wa%)64=F)MIV0a2Fz~l$htnvGCxHCKn7dVx9R4GSXCVi1lHU@J0XC;4nA1oiL9a*qZ0?3PdtJ_q%~Wbz^<(F;C`7O@pzj_=EdrmR>(B7c7-4USX>ZNu0ha$a^!hXl_L8|1jSWdqOrTnN;Wr&h)%?^~5b$PgB%Sor{aXAH_a!I7z3TDa}C>Aj%GS$oJxfZSK@Kn8U3`b*#wip?CL1nFbt;s>0OBMp+7Mkkgi6ElB9wjj?fOVAYl$vgKr*B1k*Akld1$KHupCIiCZqE{|H!zo<(=;~T3#Rz>|QL4}SCn@jX>e(UEfcHN1N$Fnd%J+UD`;)rm>O8z(+Nr+rMzj<d%N7H?{y`F070JO{301%ESMAP)|cBeoN5$m6!S_BQ)a<;HBiUBd`Ed>g1X%qBFHz2hmq;_}!T^m+aCmy#BP4Yayb`-5;$y{in=t94h0@0Vq21{*g14-G?Hc{GD<0`4izu|{<{VR%Ehac+TRE`-@GNJG6p&o;+HLQTC{aQiQ>TMo-wCNnP*(nIgguy0Ddx1F`+ZP6PqMkZ=E)?^Uk4bYuMdiQ@&nS`jHK6q75vh1LdFo?yQgeI>iIU30@StoQ;#7y27~F(c5K`dATOz|@vVK)w<OGgLZe9T5*W%9^1d<t6mK_xf({tbkxT>qw%Cpkq$9a=>Kn1gh^2d)=99{)WXv{{vEW&W7)3ttzsNd|UE3-^OKIkNNz#4#pRO#5`X=|r%m-&85n2R=_2^(x+a7zzy8!8Cho;IRAQ!wqjKi#bi2E3<7ne92<m2Nl^hf?|2^#8}UuO_0u75lR)%qWR4=q_nzB2v~8@6PRP9k)mIY#Y7Y8bB(XhG|Q%?fbH=4bW}k5ayVHLHBldf2g!yi3)Flzszli?GD?>+27#9&NF~}q=oi;hJoAlBMuIHhr1E;_c+#E5O(eER;PGC@d~mrk!KD%@lV+HT=~l)7+d9K%8)Nw@Wjj`o=43Vrtx@&QOEA7Akw4rd^KvdVtTLZ*(Mzy;bWYma(m>Lb8Rb+iGQiEJ>6oQ*)pGL1^$HJ5aX+IE8T5xiMJe5u;sfB*m4xNg?&SA?*U7;#HPklW%m7nXc(3>xBqbo*MND*veK30Cz_vTPi0@IgQjibJ5$y_*Ls!3C_T#|8)bUeo00i1n8X((h9E)}&@$TwtS8y0Q7L+~oCU|W%}~*GMPm_upywYOCEvQZ3=T7z+YLMelr-t=kfeuK)-oTI_ukqAY9a37z;VwR^xgB8AM9*CE9*Gi!n|d$;|WT=AWBO2C9ccgItA_NdMM8xX2)Cm=)eO6z;Rlp$i@jk#tD4*@%KOnI-T^ldbv-O%BU2G&#i=uFspwTF3u~XB`cg#5j0~kzFChKtpkWai{KWa_Of=FQSS1i4q(EGEc$jrk9tHvq9+i{#)s8X68y?a0(*s>V@bfPlI<2Uh>}l3z_Tn)MzC3=iI51dKW7vkZ@g9b)|a*qQa8%BE^+zP)GO>vH#xhcC)mi<_cGOeU76&v+eK~$RFls#r+hc@gpk@ZAFgbb=TAHN2euVRgSTWWSW&`bVmAUfI|g^vI`v7R9Mc{DzG}rk=~!$d37|B@i(kr+yv1yX^qmirPU;(+V}f!t$47BQ(ZAS0Le;h6V}k&4gB&w!=q>NTl>kT5pEb)tIhb~eE)t>nQ&a`TdrqGP=K#>5^Qa!J*z(vWzv95zkh}QVBvxy<vgoza+1kzA{MftAICHbXI2Lex+e$Bt!PFG(q-o_lW>8!#U*qn6h=W$p%9v+PbiYxV7L{lcRBJZLB%!@#-lZfb&LEN<Go#uBzBqjRYplS`bp!~8%42hwSxG%29)N22317P|PC7#}!h??i?=UdsZ70v+IL%=s#fQ;Kd!TEhR`>{cZmKYO9XAQ|EL1y%2iZeGVBUzitjOzYJ$J;kn{7~~cZGT?o1V-8J<j@To~J;1^l-%2i|T#FqL>MSgCG2s6MKmjoVzKcxML{(y@x6*Gp8bx>`-xqhSTnf5ZBT6Z<+(TM~=dK645z!B<fzw2n&d=J@8Xva!nbn-vQ=v1HDTQhUO7MTbrMEeSiEV)@rLBo9E`|vac`>aVtcg`2}{{WBH3Kxc&|IjIX7v0VEM>tP#xz^pi@M?yIAB5P2G5LNZRH1Q|(H@R~3fxxv{(tRIabE3I^d;5iT-W${cc-&xS%9X?y$1kp*UAtb$0wid%~_!I8!cdDG8d-=JLG$&ys%&-x|%)xCgmd3)cscyzMZ-Hk_T+{8G8+FUWgy3IQi>d`CrXKC+MV_IVozfJ2q#M<ZcyQAGsvD(eDmds8d~tPBCI_~9ryfN!9qSN@JOp2IkG1xfdO*>+MV-1MQG@7zD=Z;SiF9G_)^H~c)w|Yt-jcEuMS{Sn$d)1J$w*`bz?hC{UB7y!!O`qZuk(NcI@>)*v)yC*-Ag~062f;#1q7q7IuAPJ!j6n)OuS1FBOmx`Rl!-FV6c$vYHt;#_AoqU9%Trn*+qSw4L5Efuns&DQ}RLUUflEH#~Zvn{Hi1^jT6mo3nd<FBggM|s3>l3yzsCjtlEiiQ}HRaF}c<hFD835j{cF9C9oxC6W!m~M$!*go2~J-MX`o+2rv~tj@i-`@j?7wWG%kP_3lYTdylH<M%dTI^|7*Fx9pUbVc;OctOXjzj2}3FE##0WP$qaBK%g&+^_Oi`(i)z4zo7FW*3Yf3rZ#zXwQgXGd4hkH)T*+n-?DrOF|dA6e(&L5)zzC*s-?h3viROPKfmid6{&DEQ!HZ$Q*7Eb(dwC#vPuhsMKYH>jQD(falQo5Ly|}XdA<%<&n@88pQRsu^gPWvodrD8LJoloNA)=iBV7q36#omAF3{I1+i_sts}ddEtMiGg6qbDOJ3Hg(oCjG+%r==~!<=n}AV(tG%M7;<rDP9A?!X8*xPXO1#h8EKpnyv?XEtIA{Du!5pmB2pC%BVfNwI-jd1ahci}aCDBk0tirilFF3{wVP2ty@&jGn~t;hvZ75#|LJ>RgmiK=@R&8|?AoyNpfLMtJr_0W9s{8DG4COdN4X8-T^--SWV~vtgSY<#*{{D6H)vu>56N8*5-Wbwo878q=F+NKU6*diIVM=yM74svxIZr#{p1?V)bi=Few7QDU<`Q8ah@G|wL4q(zy+y}|B!IcrAj+^A0q-Li^npl)tSaO>6Lp6GMB{tWl=`VIHXacCOXq_k?UyKmjFht~?dSEd&*9E25^uxHNx+&Dq5ER2csHT#8b8-#J%w7rQDwHsZP#wZFcU&;V;?KAq7Y3Ge-$59m@RLMh><9Mcm)pIVDC(@LUcIS1jKag<#By3vPGY3dyqXr<hpyM{+`d#`*z~I-Ndh@6tVV0I6EOJ50w@}Zkrq~@M*rl;Xac`imJ!5zXZD3dVk?iAG{%`|Cdu@I-&)r{H&^F;65?PJT=+%{YX$b@BnlO3HkOi#d4q6@_3Hf`Dv59#p=8`}4U3nrA*RPNwnXYbcU{CAn!DT-!&*X6~RmzvVX`D_k>C0m2oA^~Z%#w(7I(+H>90*zx2n%We*kIc6^gnb|ZcSh%=cK{HDY#9%CMa*SEj%J^DY8?s<kpx)l%|eYd(`KNqEh{-*dY>Qlk)1Y!>vfU`Gc68GsX(+M@9DiqQA!$x>FApfDU6LWW8sO<s!g-RG2aCloj2dEhdOQX{35LpZlYRR-n(}lk!dM@qrI=G~1?A_~7kSOha=sNt#_kp<u8$J=B6N&@9=^OS^x@8pH|8)IN}zlLD<7n#Q<{zE7WHbPFjjZ8@m5wT;?ZxD6TwOjk@B=KTsV1_$I3I%cNnuJV^WD=%;!dO;zTw7@&v&&({yBrJ4N3UzHCzIxl(10PiJbisGzu5#F=up^kg0tnC9Ftsv`<-(_6XRJ?(9hU?NF#?2XMX<oK)d)L^V=-TV9L76LWCDE2;w|>3DF^7kWu)>%-a9Y_wEP?s?6&=-agT@g(iMaH_zK6)pl48Q&<|mrK4bkTY3bW)so>8qU)VD};*`q2!q$C}lhdrpVSrRXS-nYWCCR3JL3JnbJ_0to9QlLPzbX~xR&7O~a5Fr^r;2KYG*%CwbN#+(u~s<dLJ*=s`Y;E|%%n%Gc(zrn@K81>9ub=IxoPW?HWUgss}rE;++u8iF2)IDKlFiUZK2&gEzq>mb<3RSD~dQV<2wr0W7LMcR$XPe4Z)^Qf<P<MFu-NO4RL7juzkL<A|bL*NFzCPgB+}I^fmVTSYX3b#8!c-@)TX(*{iDmIRg0<o0PE~&3gMvNRpUkQP@LR9Bjw~{bCk(wip|bu|o$Y-=(#JZuq^vK&*J5v^s7SQjr23G4yY-T|WU!nah)ZrnI#jik1^h&_IvI(|Is_XC7--$y?PyOo{30-TU=j{7iPX9yjIh-S3!cVC~)B5}EpLpb&Wzn-j329YOd3JY#RyM{l?OJE-Wur5eBNUY7!iQGeQo%;4`1{-UL38bOue3}rpG=8+WB8@H^ah=!~pMgy0t_>ED`c+SiR5&_3f+65byp?npg2-_*ggpFr4)9g8y>|}@D>ab7g(FD;q{DOsM&ZvPq59#O^Jc2Z2{7%N-1t7|%4PQw^JYfcCg?RGt7BC;27pHo^^RiWeZ{~5S&+#o`*8{G|j|PSXY9<6&R-?f}Zs&yzid6+pffq|tf`+BV#0S5^ZS?{3Z0Hp9-$Bm&=RBZ#S1)rU>zgGjN;=eZMK$WPTJ?$ypDX+j#%ACbk;$YKU=tE2QWa5sc;b5O)rY1BSKk>b{ry@j=TLOSVncO_bnEukcgD8NrqD59YxHw(Lw+VWo&HK!HLZs;PsU!-Akw>I;sk41ETSYnoH_M~<N*ykWm>*9geqdVxr++l@Hxh$$oq!m`9+9paJ+@s*mkVvwdje27O(A*S7L>kZHN1X3;X~7F<OTkRT7i+RY4|Nx6m*HLTbkx&r@|?c-o_W;@$G8%@%urD;DxBW#>aa_{{aO!hN#EFrz{;_rl`Uvp`dOmyxfo21A0aumyDXQ?;@d=K>D#AyP;(K^$*x0wdd)zwoe9;D7Bflz@~ESvi@%rb;4TUh_a}7Y-CXG{{oo&4W^1Q{eGa!PvXb<oN?OB0^FRMRA2PNvZviwv&i7r-9pY?JQIT^(&Z3HVw9^`DWBjg8_D)($z!QNHprb9@U`5E-46&;WT^%dBrXo_?WDqyP%g!#7QgdTsxRI0PAA$J>;4Q-;87I)(M;OCq_`;kUAIr2~?;u=)$CmCq1PJ%YwS{x-V1&ls6pz-Jp3l+<nD%p6-}1EE7himj!Ms&XRH2pptclOrRq#d8k}|Y++`l0YIIOR!l-{-G9I6^%V4cG{FrkKiaU~;Oe`{Z6u#rM*D$7pJ>VefA0wd4KXtvNlqCrY4wp;IagZG_yVaZZ){fTJ_;=tL}Bt*9F?uEU$$^-ph+Y&>~m8pGaKa~;hD+9gxUi{fU2)(ibGkAJ`5;~Nv@1r3CNX_T+r4&5*j6=kI>B8C7_@nwM$KDG(<ORQ9JTMczIn$#bl(um+<VzHzxX8G{Qs+3YVrNKcCOYMDnxLbR$Zcal;ie$rx^yh`Rs*`%H^oBqCVYX;yG^=D-SztB<;KC4jk~LjN&aJ6gnsgw%CLdb8<UIvRZ!_J?h7PGZqRY5Qv+NY)-77=xmb0$}v{4;S>RsxmFoZ8H^Y$BrDrK<Tax$O8v({8(K?7uZ;Hv{x$7`Ijv0iOuxJHBGH}MBjr&e^HiMo<=$y5Rt>>6d8%Z;XHc=&4DIzCDrB+K+erQogMng;Q9r5&m$=ssQ?&{ITmFs@Y&rka!3sBxJpQ_woYqQ!As{W^~6j)F$2&fy1+a}d}D!}NL82Syk_bEDHJf0Ng?7OPk=3$8jRKy24&`ERZ4t?TQ%XkZSlWHJU#@-vnXny5iK^=8~KXsdtnd=Sv9a~!3;mhozn0g!6_Df+Vr*Ky|Z6VcUn~)*!C?6DphzU$hEi4B#1?04ES@(FI35#H4`Y+v7s?sLl>)tzov|d1(O(=WSSW896P5NzbYTh_LkXBrz5DjF=cl<tAEj^R8d^n+rxC7x6$mv<IJGODZrU6I|yrWsaKANE!AC8%GV$5yYz<u+;_W}HC#mr>k_z_VW${J3)5;DouTRnXA0~0^9@nA-Y*Vevz2^7R>id>!14GOH$~Za5FKy7UxQ*HmsC9aP4*MnH9k_{qEAD0y4<XLtLRoXvOpmM%^Rg@Y@YJ3_NGkg8yMoomAR5b7}Mm}!$gfQ8=tNMcYD7Y?J@VARV0X<s7wf9m|i_J$^C9!D)N++9R`cv>&jWQk<Nu?4sa^}*Ql~lC5%;czhC}d?>7S&=QH*I4g`Z(6!saxI2FarBOaC%C>Ss*DvXG_&cNa4<LOYCs-)n;>XvB>;V@XOJi8S}oNMPl63|}z&+=*G@bLI}(L}$mUFwJw4<{I+0YwuXFtO%!h8NJp(+_8OCTe*L9j;B0nsOl7pKcEWWh3{j5!0I5iT&Gzp>%8CS?Ddg6)Q2Q`Y&x_?WIXbg~J1Rip7T&Y$C8EfvDzH6HjOUX#OMKi@h9e!Q_<BYHqjkg!QXZ2Bw{r-4B1If{K7j!mQEDi0r3UL)6Gonp8<6z*o;~AbJqu)1gQ%LQIdK+XGEa)AzgE3RM8z5XGZYBp{f11-5Q^h$pKaPSK^@Vp)lOC_KQ;O!ixLfU%`oc+@gThmh2~5zM%Ca&(8}^0W&O#n?wuX&wt3=165rx~8YcAx8xhQDWenhKLMmQY6ZxHNL``R1H5GZQ`jEaI*|Gu4E;jz2prn`Fs|G*^uU;Lh&YTngN?O%xjvV8grToUx^N@GR)aZ9{S4}2!&*^CX>wMgdzRG!Yf_C&C@pOY`COR8HdXR0irTZun3C;mcJ8kl#(ioQLN#ACktT<YS_|)y1IRY9lOLWx!8k|i3qAQcnV^lHqu^)6XdUJJ3{8-E@w}d<uP4RE~nMg#F-JjN4Jgzo3|IT4|w=wxW#dXq#-=&3r<%x`f!{4F0-4?3^}tz*O8~`*<W5df(E4-D6>x$SCVMY{D$IyZw*g(*F-qd=)TJtgM{WG@GH}wg{?>)$Y~9aVbks3?E`-B)xRTU7s|RSSPzA*`G<0#$Vg=vkgVDm>Xt^sWHneGNJbi`B5EjE;BB>9z*YHSwA~V!HkAB8ei7sKuAS4WULKZ0G=qf$Em6n<8RwC0;kbaJkuEM<etr9;ftJRlpFraI#19c$KscOG%fk*KJb2wo*p1>4nP@*3ivKkqp4J$gp(WW|N;nW-E@Pj$G*KqK;`Li}E;i7c9L)xcz0JT&W|G#KEy+da%(n*ju@$ww2mazUa;yA-0MO;gX|Wd1eL6MXrlop=DNHJW%$mQBYo7tAzV(#!Yjp*D#yZ9&)$Xe#_f+{4f<Fr@Ll0ZxUJ@}V!cj8PN$&{!fpt@fZ~L({OL3%7RQX_WpK?@~8_QI|USebyqJfOK0HGj@zJP{vbb&Nn&lx5-++Mwy-2)V(0GF2zH#m2JpBDG^?hZeJWH9Vv>;mj<Pei6jlpA?b>PT>v#R~qlAvLmj&2ksi@sa+-NnOQ*LoRk%93^x|@tzjlFh<X>PE*vHoY~{sF2s}-Cd8V{5x<vjbaP-;dV|{<1h^*8Sq1>oX%z-=3lC!63abi{OdCoj)k^N)wW)t3+SG%2jRj!Jvx<}(Bug}Bx^tr7)5HVQ0@_Sx0KTeg09<2Pm_12b82(>$)tbC8hdQC$Rw=g}D!_q32poLcMUv}YDmDBeMjxRb=cpzWn9@emWAX*`S`CGgUYM#ZPny!#vFmiBKd~x#LC_;yK;FAo?9@xj10Mllf67Yu|B|L~i0`4i^T}P$TpeF85n$(iwXJJzQ<VUMKiGm{hgQfQK$~gPy{&c+gGjkLB+rdGli&fq$Wz>{^#J`tJrXaa?;vlFGsEv&Po`ytWJ9w^{#jE}pPIYye(D5a=}J#fl$RIYap{}6hT$qEQO*u(xmq882U0Pg<jridv&WS<`UgQn!fEK&v;s{;{igt;2Oh>aT7iRj8|A+kkPX}^3UZKkuQvMzwwxW7ugk}yxg+Kx8&C2HIQk#8L05TAK`C9qx1svxE>FByGAznFZWp}p8Z<{HpMq7HONx#E{LBQc^-eDQedMf>6)ZuJ<MbUo|8%D9BQ5Y-Z~{;4IizO}3ms>j%0?X>BF+d-$$2Rm->E5nzsI~x(b&YA=+*^q^Smq(vS`th%puG7gNPjB^7OKq+uf5e3HQ`@o&Y-Nmgn+WJ}!Y|@a%GEq1|S@FZqIe=X+aOQKAa~$cf<Vble9(zZ~X#1_D2L)AYkua-mmchTe?DKRybVx56Gn@}Z4e6?P@km)^~Unhuvzv%_?VSPzwC<+32jnXRXwxM;Xq8mM{voI6`iHGJS6VUGQrbB@e&MUI3@1CyoMWM+;P1R$P1!X-3<%Y@BB31{y&Im`|Mx5=%^rC|&nb2_+}M+gb|AcQdC?US}hz*~PC7-MEj`?Dx!pW}??{SLpl#p)2GqZYBEo~r0~!|8jNFb5EEK(6n9TV|#oXL<Lr>#6x+5)BeXln|f8(c$&<EiLvm3U)CYP+7@aHj|dQVaPE-gV)O?1Jzb#2)y5Jm4V5YqweQXd{_~3G1-hF*XUxqkbe@4q9HGGCu%?gGK_**KU=DTrF@$ls)NZw6?|A3v@<Fe0|7H;qYx>|{m-nSR@a&fz#}C?&~sTUBUu%Sj<z8+jefE`*X-QLF3)JvT|n?(BcOdsUZ_>FcQ#ao5r?|}OiuvGx-vxgjYTD&C4zxT;-G4s#Tf{h;hR7%hK-@W()&pNrH~`**M_nJ?Dv52A%FLM&F6fouTc}C98fo|*B)-A8<yF?UMktUxqzloA1MXPTRPi=tLqFMb>zysuqE4-phqKvUN*!L8)d;)Hif^{xX*8uxpSS{Teqep(6~a~@L%c=gvow<9Q2MT$ahiOd*JsXLJXq*1hj;b_lGzu*%I`T#zze;8AVOl;_`<@SjKiB9p9x|4Q3i}u+I2FU;ifLM2_1{5?M#~2>3Ds8dzQ2tnnjS%{LK=W5^MAgh|VI9gzwvB(?Q}!qTPVE~7}WUDi(n&K%ZLRoQ<QATq@O?2?Ugqnm8?;*a=YQ(Hk<5yWn*Q7{i<!J@6z`AHbV*y~(eL=w!CEB!h}d=$C>Evw97js+b$f(<B?I2Y>6-d+0N*a#L|Mu#3BDWX7~naOuLW|p}HKYMTna4b_x1x~5ijK`?5q2>NfL_-Po9f9^ZDlx5t3^x2k(^ttfuQdjYWg}VsfPe-j%Vdbvp3?{;1+1!ZNHj=+MaK=2Y3k%OTVI4UeVZ^pOi4uxB6`u@WrYSelp23TaA6sw^m>^8w=&)OFpVq2HXqU{A9dT$G|dhj3Y3)*iaw~yY?do_A+{T{GCi#Kvoceg?&gC<7v6x+iIsUf9;Wc7)G3HY+D2*O%0vwqkK*z)v;-QJfmU4eIJhEX&H`Mt*)Nw5E@sem#ep)0D+`*8Y}FMrR{z4%g?15~XZyP!4c6GaW{u%deFPSOeBgueB;mrp2W|)J{EItpu+WK}$WqsHyos$*r087}DWa7QjGL8Q&r+Kk=I`!Rh+3LpBBM=5HyhgZ)SL}no7_tCQvk=HL!uEo#(|ZxE$Ynn=JCI4@Wbx6Uh9f!Z8`fXh>~4#E3~PeieZ49Xu2uV&q|m@=pKO$8$tid`;KG9+Yl5FyEDrcomkGc4B}FrY^TaA{_DoI;ag^LObrwo&?EOTj@DwKT~Ek6d!Arw&KLp^d6~hraZ|T)n*T-M(M&W%tw~{wLSlKnX5!UjPvwJap04g)MKqH;S*vfteOk<f7g4FZ5R9u8wPe;rx@z8JV&<+1wMp!f!e9uK)>^_K#A=Ia;H&_KCN|Lqlz96IXzHrw3aJseTYy??fUvl$Q+0|Q@XDw<$FzYYe0^i<#Vxd?5MF)TfCYu)kJh>WgN59BoE8;pQ@)Ibvy9`dD8<!mWyEt?^p9fZ3d|T{L$B5aXrhaFL>4C%#W3_O<#taOXqy~l8SHaafI%+(dcUOR%9@vItv5ZPq7EfSUGlWZ71X~wr*GJqQVd_QB%CU19x9e=Q(U-`$E28JU4xf6$Lrk|p!rG_(C}{m8FqOnxsw^AX11g0k8Qa?;QZJHj|}RBX_;hi>0szNmFPl5b=5feASWan_D3fb$I;2J5X=Mi$sv^C4iO7<QL(<4+ViU@qA6n>D4pd4vvIc=hfF8jKleR|SSjS7Hm>cQaSbNi;#z2D#*w&gcWa32$IuPIwLt~0At&Hke2AdFS(g51wq8t7Xyrf2M#MlNNEdQqR%_(p5C%oFXX!rGWe8CBm#G_OMEgoDd)}$k1t+XDol>Y5j~JZVQWTw0`uYXs8p<&lFG>?-zud5x_V;{87JcqcNf!*<bp<XXW*X|87K{e4*9S#^ylfd_Y?W<(8VIEKhm8P@=>!-8q?{IyeLhg1Eoy#b7mrMF4Aj{0p(&mibwRc5i!h{sL&Br0t=|3Ci=rLoCyf2pj5;h^yLh6Uz*LB_VHIjI1bgMgNh`!(FZYNg*nGKILOg7Mi}HDO5Z9J>_bdqq9O>p@ea^xg#OXn?bIP({BIhgpm1k8Rpip3Fz&}asPlx#u2tKQngy^vI9PQ!zW!MO2<!v*e!-*N>ja;=$DyVl}Xse#XBK&v#2*N%gmp5djipe)><c=`slPzTCVvfg&>!1$>PQw<k-R*Y%77gBo*xo94DBCAC8?md&5iB$qGAaWZp3ZJ(NRTw$*_5b>{vB7a)OA;5;bU;p0`sRzEK*TOuN4YFgc4nd()2Tx!#RuSJk9c`>(DVc8~S1u5%y={+?%#xR`vo=Kim%yOYhoG2%a2`c(^8S(~r(>G6hqOXf}g~P>vECDx{z$u*;xg8;dv95SM&abWZ{ZAL@Gp3&p58Qgs|ZL1L8ykzx_=5?c&J!lEFYA*YmVUj)d#;~|_rKMWYm1@Wfxxe>h?(*2vugv3t&khx?00HSZv+!OH-1||nN0jl!-MXmd1N#>keU3Z=rGQlWINmO*>9F*Nrj2M<^E8;AG{AxafnMy;hI}(VCsvIGAH|kIX7FEvy+B?v+D}ikzQxK<Ar*EFR(a>!puO4Pe14Qt)wY&J)a@U0979UCCs&7JiM=9gM46QX}0J31#$k|wa++`Q6n`)t|tFY?+V%<LV>MV;lwV0np2~RU8Xa>t$DYt0w5f6ct4#PXINIHYEJH$4+<#QCo7o{)~XCRme^975cG7nRj)E&VJuUtZ+dV9_=9X%fgE2fd_@B<TkzVAl}90UBeyw}hQKoQPcVwJwSJ@?p(yZQ=Z%&YDQ^`^c;c~Wc5!XtbndDkz%_)31H9oB1V6qM1$e3B<^o%eUEb&Ys}$eFn&z(^$K_Owvs6+c*=qXfgN|G)J^*{tlup0{t)=|(5<)b<7W)386SVB#=@r9qHSbRr;E$6sZ~Kkl%rRU!c5_TY+&G1b!ZN-cI{1WE?955uqtyvi{^JQ0soAnMm5uu2@WCsjUXU&6{TU9R7nX3-5}k>_VmJ`<1<i4Tt6t5SHL{<PNMmOQ4P>r1-&wLuJ}Kjz*#O|^x^Qk~hOPlb{%l)l)-fTpS#^K{Z6gTCBF6jzSF7B-P(S)>n?TTlgwtZDFZ&;rbO7le@l|FB-9XI(b&Iw)OB^{Rc-#VtbnYPn=#HPN%io^iJYLW|V0E#M4Y;rmDoh0g>eGQVi$_|xy)h1`z>2#b1vW{Xek#&<BKl}YJha720oN?`P5&d)$(M{AW&A6WgD-w(=syZ5On_DOWd?gI}+5a%}%f5Vu^a&1Yx(}m)02d<$O7!He$D7;HjhnCY6ndtX)>FDoJh~#Sn{3;kO@9j+DG|+(YXvSt(4gw5&wI5jr2Tm*om78kG_Z$n6ewRM+vynHqfA8OQ1|=KE6g2QUrRRIRN-KE7^J=v~Md8rcoi8TD?{=yh#tp?uFX+6;<zKFEb&YzBeVeQmFK`{0Iau;Z5D7=cst;_zp*9b$Hi!hPPML31*MzkI!2J!Ky_AYaVGrck3zCU#d#XB-oYs>mH0BcMlTR>3J(9bB;{+3LinuHoeLMgeZtw-orm;9_7T-i)BQ)WU-&^uq4Urrq^hHe97FH-gq{xD7qKcA#x{i`s(tsiuM6d1g7OanAEWXNo-inSIls$JCNX~R=0o9oDkUw58S$<&<QWv@Q7XS_dS?QdP^iZfRoj{cAe|3b$i=abOxZ~3W<~$H3+oGmg(U8CIc4le!s^c!O_Xh1WC6aCNZ*)wcY&gA81(kGr4Y#HtDSkJ|A7jqF)SA*W{RKNn-!A3{UXuZ=N{ZM4;*5*fMrsCs$tiBdtLJ8`2uz1z`kXTz3~cq(?svK(eSiH(zdEzf*L^fU&%nerynB1MgaHNyKGG-OxwX1v(q(nOz+K5YDml9?+PHhv3sf<)0@RLEY+W*{LuM6=jdD%Z_=ip<So0!;^AsBgitH!@<rD7A7w&Z63oNm&c*r|Q(lHvsEOx~_^?>nAlvpiVR98|EvXw9sMCO7J^@?PP!LNsaSRWfJfH;#zV|x8Iyi=KNcP&8%#Xyhar+(=}eZTd`ar)aJ$Mq6&)I^1QkeoI3sl0`XlHxQ}OfOA>92eg!4<dxgzTQJ<c3@0DV~d`A5hPXg$zc-UP_R7%Eqb<}OcL+XPM|$}b=Cn}(R0ze#m^-D_UFj)_anuuQ9Ba@V`1geXq=<PWs<KBBrcPewKkw?A?tp|-H;bG*Clq_4VfLSqeOII<#{`%xUAEiMB-$gQdExParT5>Y~SKFT}IvaalCWHo{>A&4{ppk3O%`76QC@X1*X9`TJ(r|M^xM!9G>U8q$cS_QC2w#-n3b*$^t!aMmUBHWiX_kD2^P*%)!Jj+<l)xVz0=PqMuKOUqFl0xz#;44Su2%B4yH{y=SQ`FMi0GkpmU8U0P7c?L${C33-RQc?kV`Dg)^Sr)kWR_8E<OS_=-89y8BTH~eBd)A;C=hFxmQ5yb_TvZpN;Ge^?QsiKEaflt9T*{dG{I@9uHH5B5fiT`a)QFu!-Z)y_nop_wt9O;&ib3|s>UIC9^)6>gOz!h_nWg0%Kuj@AYWm%wa(_I$*BxVT~UY47tgpKEJ#A89PAcJPu$5}Cx3LW$%;wh)2_^5$KBWf!*#XJJH^M}OjNeX%DInoFDSKF}ky|To56yKse;%Iln57J{uS;~mi+adDCI`hqlk<A??F*Qm{#AU+bX&*Q;QnipFIFfdwY`3Thw-i4n1RGw;nbRJf%JGq{L>W8bx_daRs-m!lhz0?w<XkJ%<dG%InhrG`gRvo|U63WFl<J?>ABWHz;s#vFCTYh)5qQP^$&qInPq!<-9A{(|``1WFz^6=lZPgRt2v|vbCKr1k6_N)kI};=gM|$2&#2l@$d?!OYMw!W*d?cJO-8fb<@aY)%!V#QjP;8I(4$7bF3{M%9J=rXsRa%sbrjX%fKcSXbI!BvLeV@{SEaudjBly^nav`;VFTtF7lQcib%HPg;BIhLYt78cnW@Oy|^^;Dy#-?SQsGDBvu$SwivA>JXT~3x;u7cYE&LN?!;$Z|vkd~U2>+F*d>qJF^)dwF*DML71;=%#9jCi`c2IiQvjIIQXr0miF*9i~e`yF-u)>Y(Zfo};@&sFXe8T}Kq%vEU6<6*da{j2|eoQH{hwYv*^>;M2qfFkjsy%kjY64w%=1D!lLim6fnYPG$r)X8*Wr5{L{X0~>eHE+-;REqD#a3SoG9ME*g{)#q&TR)8-U<5+b(B2SY6VV}O+&Qyquyu4pow@&QrkQW(ShJF7jh&+ICe8(E&KM%G_g{zcDxv}ip$lo|M<U35k8I}7tt?_c!qpf(Vd5m66audAo<fr=d*DJQCg^3Xvf{Sb<UT31zz<HCDGIEu?Q0>5zm&#2;}b3=Mg0H*G`U6oJwQXb<yN^Ndn9P(VaE-0yWugY@vhW7NOm2ZKN^^y4OQI~mLI$y8NxdM!ujCXpqZCOxZNcYl!%zas>p`fdRaQ6^S-QMlw$gZX$CZ<cb__WIne@orvAT<44)apaT(l*4I+cPgem#k!Q(|KloY$&gc`?^qQ<TC$tw0;zeeCYkp@wA1!yvn@o#A<NjHcX|43<@)v3IJ_`x8cVL287sw=oa(EeDca>O$*rp(pgR2zxz@*RsnJ}lzK4d)NW<kwkL6he@;0E7Q-e?UCO5E)P<1^r@$qPteSX^`3*f{6JF3<I(=wO#{7B7W#Px5wl&&suI52`1yrtV$<y3m;e8i2O6lU%BYmafMH}3b(u)0i8w)kR(AT(RNe4&h%08U65#OFdx4z*DZF@bjhIsbTyQh+mFjU06!{I21?iM-)`{yw;WttZSG#O%_Mbwd32skjdSib9?0!cxG{}i0A(d?d_V!beqT&I5$oGboT+<{3-x__U9_X&+&mOGsLQ&nh2AkJ!U0Ilump^0R{dtcYuD<e?4-}71ir)e7n5j#o@%hby*WfUNXGf9_v_Xspu(Orz5?-P^Fz)_ry*uno-HnU$c~SXim=;&uVE;y5gGHnem*=Fxp<KUF}SvXZ>;b4Gp?pj#B}Pl5{57>3a?xFb>$pyyy%<i<aEFM`aH+6^l@6FgM+{PEreO=z%B)wA6g?^XNJ@5O^4Wxe8@PyZ_JLlInfhpH9%GX{`Wi~oJQ!lVW1A2o3@uAsu)q6&NEQXmtyFSvSZc$RKE=G_Q={*6gvm6xkxWj*HNk*POGh_<a?MKr6B1Nx|)gCs<#Jmsg?lbyL$slDC4gNgW|X+X{0o5l5=BW=a~BNvWqMrDd}?d{Gn)+yt#qKp95$986hmqJwQzfi;)sl_DH8}xIwUmAPW6{RNG2PxQ90BN^dSIlJ`TgQj|DkTb9EM1`Aa`9C~~EGuDU#H>HaPwO^6vOLu_Xxr~x`Gyy~P2Gbv-Ac%#TV)G+g4>%kp1PfjMm2aQ~M4}$-p)#OOya%s$n>zG?oOust({8d6bAnKHamQp5`SFYuOunCc3fT`Fhw1B*BnSo~q+2doRFkUo#o2ISF4Nb@G7=UB%NaDUnm1{~PS8OxyNPz5F*lstdPkfacDh`=Qz$e$_!IL4#1tQiL$-QjBNoR|h;`m6io5t(Qk(!2FgvFXi8Z^Br?yeroZoq9bJ|H_v<eAmBiGuB%fgrv|7;}mA`j?iGaA7y9K?_LRQ>l6fM)(43+sN7!B2>|KXZUuFuR$|WHKlml=Hqwz`)RKj3pmbT7*c#BF}t8Vek=8XR|X`)t0i)FLVmoE1s_wl_i2H&KkwW{*xolzaK@kujGDBo&{vV1~JL^$G1$tah#mvYuYR{J$UnvW})8yVz-u<S@X{7Sm-<p$pF$MrMv#hpvYu^!n!gWE4+?X0%@gFJMca$^YnHfy6K1QDkdA56~iP5$>&VZJ0$Q0Nsc>`Sqtqs#SaZP>=OQL{hk`Bc|Q=nZ{<`8Zq(n~PCItaogucGf|FYj-!xd}Zh%{i5ADCoL!unZG=vBMPV&|&M}~kbc}>L2_6^RtE~bty{~qnjQ8K<#iLqSeG2+v!RP`c4XO*GBXth?SVYLoq#mkmN@qxZ&UkJLJ!5qgzy`U;roM3I!fXM#?2~lwiWOfEQ86dQ|N(`NFr9@F5Fs6J>C%Ia3$Gq!H&y3=5g+5C18sRhiaJQ6!(5m8b&F`p2uG<$0Ox-*qnV>({E%$iEUTX{K%M$Echv7seW|u%&Q!rZmqpnTy`iZ}hrxbKdt(HYxHTIO)v-MIA6huZeWl!j_l5jA#?Sn*B<Zq@!zvZ#r=YQ=eqs|%|X3JpSpP~J7S3`raZ&EG5fSq?$DYIevwTeJw4ig>4IqX`G*2<!Akc2;V=*d}x-v}Kco%#nbkg-}EoAqIsY<`J2d7t<HYAJ?f%}e%#UA$VF9sR$;u<f^Wf^P1i<gh_C|1F7@Hq(WO9ko$R>S_$ga&907`eDjYD7Tz=dtGV$W!{=o3ryIjf%#oE%py~a2~ERoQeD!rDJL(BD6qz|*F&~7{j59M*YIGFt&6GN3NR8w??e9|9)Q}@2Zyqzj&D0SjWp@(x$LRTi>&3F1Ar^mXF7!*4%qI2a#v#;AB)A{nx7DumW~nTzr+ZpfA|SIj?0r}!EMiEdWJkABt^|e3c*UjpdoQN*FGxA2Elg5KwC~qjJJV+MgsRskzyw$@kq%GNyt>hJ9XS2g5_zBU|A^11lAQA<U)^nmUw;k+5ZgO8+lP(mvJRX?_zwvHidkH!8Q$xSlE!lqHlyqbT3h-r&O;BJYQ3~aRLr;59)SC-;EW+l-=a^HMHUL(uRa*&)7F1uM5t}ApM+s`T^7d8jYw~)ZT-ZIb|-(B{ajNF_YeRFRsOCbPnio>0PBom!MTY2G`GgJLg4BRU$eL7vQo3zUVgz)zx71N@od<rU5fSFd8rqWbVS^@kA-Ie#yOQlTJm$<gP0mNQBmLrP;XFexo_7Zu-4Vu#lfVw7F;&Lqz}0asd(l#xL^ZeUSOw0IowL9hU?Rxi>yb0b|ktZ3r#yH!*gXQHeYnz)joMMP#A#*lg3EhH3I6#DPaE5=&nX-mYCvl(IjYv*|2HPaN7S8Wcp&tF7PVr%7%39cL5gApsaU(C6qTP^68VKJpa%cDLfSUqOxPP5=SXSy<f4mgBPfw(pj@$*fYHh}pqHQ++G=$OYB&ekN}MAH{mAJc6otv09|(D^VL4r|aUy33VAGZ35kU|2pUZ2{KE;`GPKt9L1hY!MEI$mJ`2T8<dkjf9kbSk%%^4l(*jnh3}o6?_{Gc7eluaRpslY?D~g#%av=JsWaj<5*WI<AZPU%=0kj<v<p<N<?LNgAXgo$fG!f_Usw7S_tcwRpL0&e@j>(+0QH-~N<ho0%Gh^Px@q;nFd}#>d=#5p8g0%PMR%5W;XxC>tIZyv@L#+=LA&C}$TV|nj~5YhoR{VC@en@+sy_odg?}F`LT__bHt`q%S7g<=QJo9)2wJPLN~zUi&dBfov^Utgvj<$Y=C}sxD2XuNc7gC=NElreOXpI(L}{rF89tyxK>P-iqh<H}r%eT{-ekf+)7(nWlAZ(vKv<i}U}pLakQAuCX30&It|ypD)Uk(`&9%}J%J<0X+p=y&@;Kt;e!vKHL6=^9Jz;cfHn%jygDBNU=vJE>t3xtkHZ(bJl5DMl$SGm0b;N8ftq{24zY6)30j4*<h`}X9SYvre*c&uJA-bbLRtDID)mZU>tOI<GLO<fGh_frc@G5HKkV$jgd0366@!NW~!7rxn5~W2KPcT)$a?NXtJBR#5+Pi*XGBXYqd=M8ChaPAIcsG8Gk(ZExDp1`SpPzpWhyaZ^dschIh6{zG{xJqjbccPlgb$@L!CnsyJUK@oMJtR$IScinK*2E?i(v5NEMLTPRMw)SM8;7=vC?wLr|ZNm=6Y{gon^;nqNIR!zSXushxuF!NaD5{rn$dR!0c-|51@u?5o*lvUsEfAqx5Mj7f|rc{3r_Fp_5InhJ<-DpyzHm(!RfI7#JeV+ky6U7wipXr<Z;$p+M>eTDkcrN&D-+j}HdwaO}>MP4Y|S03hrh2oM9Ja;EUZ(6$xkMzzYIXFL=&IIS1z08iB<o4!HaGT9hhNRO{~1!!Q@B->tF19Zc%4#}qyqC&ibVVlo!4*Md|rsahEEy}PM0v7Z2Z*!96V`$GNBVo>yle7AlZ7ZFF86sHU@mC|}IJW<nbB7J}D-&2KA=^^FazuypGSwn&#&<l$tyk+7>x2T$?v^x2VEsWj`6u{iCxE+~*cm7`q(4M}-2~4@q-*<y%LCm+sI|pdDkZU2{0s04Gn3-q)Y_l82`YpkxF`m=v`OSy<jR!FQ}4Dt2pNa1;L@r*$o9$HhiE5G<>!cqA0d$avcGVaVE5CUP!ueoT4HX8576+;B%e@oJc(GvqA7TgU2Na$waB?E&ZvoT=*k|%c+6!W*kwO^Q`eyqbTJv;sUDn9$>5AcA?q5jJUnm5P|yG<>Y7+YM%#r2;*(W~`7}`GbF|W48-?=k&L6|C<Ku$Wl9iPk48wtj%)QZ}-+LA}wQNp`p4B%=CXOLpiq}@Z`>|W6069o6+3v&^QV5NsHqPc$edRI_#)g8hM<%40$LvXxMHR?!*eq32Q+JJ1<m_+>Sqk%lwZl#F{_eTi91OV(8{|74u7UE*Ky`k9*AN9aKe_;*P$zSvKZcWB*{QBoFc9PVREOFtUOD2X!+Y_3%mYvGKO`qxY()YU5gEJ%ta_GRhdj|S6yycT);nWvXl?%dNbqpr)!L>(Tz2QcTZves^r{3ZD}~})V^{nQ;zq~<`nIACeNN3v$-}XUK{+zhT|iIz=uVL{dR)_VV5`XSKcEfDg$HEGtG1RPSAlueKrKeZR*dz@`8FCrHIv(bi~%(hToaw*WI1T)B!E>(zk`Qf0DEk3k13I)3Q%@uP?<^v)>zYbC{(jWaYywRxT}oh>Ro2c2~FIRgV4b@xECczzBwi&lQ;{@HiN0#c5=*GeP9^%9xk|E?Zci}ec|}jE~@v}?Fe2>!F=$tsF#w&izu^8)Ukir?U^YJ5pPV$_8RU_J&KUN8s1f6TCYU-IB!0O#%n@Ej%&dE{BlJ!C(zJ2>S5fug5!lcRfe@R^)Rk{^-fgm`h;<E7{B4+Di)vLis!&VVSt7&92*%#;GGuYk{D(C(&;iIGuxaa6<f)ZS$>egBtF^P*9`13xozfs(j7i3Ps={#_5Ikv3di^($Z#|MisMxTp1u<XMrPfpnG=m?4*=%Q)fS^xaT@=kOq{wFR$~!ulNYQ4a2U#qUb}c}5YE`d;Rb1DT9ceq_&{*-J<#w#dw<u}Fx34%!FV;=Ru;CytcYm8LW;l_s;#!$*{C;8EWHdAq~UA|fF(j~RFIj<=yf|U@aXVYZ13>kIpvh85_aI^2Tx2#kXVu2q6#(CwdeOEvcpJcV3-HNNe4{C6-Dl==}A=TDWC)bX?jyQdewNcrU?#qm=-<vwBFE)Z$)asy5%Q#K!;dwWdeIS05H;spe;~tMl!s}m;zbq@%L<1Wb)b6v}_bb4hKXFe4R3wATA_M&H}n#k_(!Cpt>`hB%ntdhNF~1OiB_loEc)$)(fL$qzxEvs$$kmG>8tm7bw0=2%K>V)`7SXYiqzxFytS=+|V}|1c?w$NEqW05R;^3AH}!+)=KMy4gH?yRihq^*1pj)G?2J{?ZeBTVIe!r&aAVgFD(CrSJ3>;NRoyCTKK$B^tz5{Ts->%;lA(4!d8==#z(qQOphv5`h{1sBlJt){2r*!iHvqdjH<`pg{wTA9rDw?9STDr@^eEmjHGZzY3{QqN_O#Ab?nW(Mg&HQc{F@FW|==YIcZ3S2v)o7?YFP`2z!pgLaR3?pn3K}<irtKmh|h8)m?HOHjX-B)*`t5h|xn>ZkGu%rp3ZndJ5kRXH+jvi2{%$)Y?cZ0f*%Af<|Tj+y%QjX!CNIQP;)z<pf+OEn966NyaN#n<&+V0@DHX!UJLegELjw;!UpHz-79SEAfc7TBW)QWK6^8NuZ#Q+byVL<*gFbjSpe*Dsd#?uKi`^Cdy9h1-kSp`%RzS0lOuXR_zEKt7T`GiPsMsz8K^(f`^M(;BIAK%sNKnDVf{oP4)AxE+emA&;zLu=!lgcpmR-RGozD*(qN>e35r(IV5~}rq5y8m1X9{cw=|axW>eJOMqoCW>8CNR-WH8ac9OwF<Hb+cS?mJW$nX+!62!+DoM|M(M{u|bY8py1AoGt#1!YP{u#tJ!hpU0*e{I7ZOqrDcql~J%C55JA^8v;M5vH9*iC9__Vrh^Lk3Cz7e_L#Ues+`@%IOta;897z?QKz#jNgbXy<Hb8QFb*yP!~q8b!WXhor`ChbyzO#<#n+G6l7Ar$|Viu7WCg8JRnI{Ri>&`v(gPF@f{31Jz*cw@;~())R`x$ZwHtCv^q`<6h!!n7jvaKtZfhCsO~NNYbze`Nn75hbHRxk?+qIOwJbU^y{~-QmTo%Bc{P1l$`3q0!_jz%LmliL&U!bX)3ZBUr^EJiY@+5{T@0+Z`h^Lb0!&!~+<{F`%D@?{_|SBQwh|U!`x_#T16R7_YCy|BPS4oLfMhnAV6k<^C4uX>0l$aEz~oDHmE$Dw8=Gq;!0AB*c73<eXImRt$Kw@KM6O-sE_SVVsGXE-D-xqzAqlS?it4pD`)rUt!%@E;1w!`Uqh|nQ+zTLz)b1NSd#3=Ed4@E)Tr+TDK4@^S!C7U4SIp^+S3BsWO|77*X7-+`Pu7HmCuzmeYo7;XIj!%naKfStLr0PU8q%1l>uht)-LINlJw_K7$Zw7yi4dP6q2mE;4SoSggvcHCm*P8&s0uLZm12mXRy?(e*fEGPybob{J1_fRM}6OmWtIVT1W9a844RdRVspyYIS@<a^CL!<@8}|@Ka@0ubyReO+6)a6mT)@9oCvHni@|BN#C-T5rRr1gmbCmTkZ-Y=t2)>Ed)s1*ZUxl~4Xqm{*RHpUjU~4%HERRTBD!Z5)eW-m0@bIS+}}vGS%rKVgpPD^#MP-ys7v>sd^6#HuaOSopu0lwd~gi|_+S>nj=8~DEYZ63co1RKF4yjr%Ul6b$`pfO*F@KC`HJPpG-@V_3Re(wm7yJ|up7(ehNJs3E5)UK#Ra-p=uMF)0oENi^1+#zYm5y={hK+a98eQAgiK@NStE({kkarE)pWXOM@T-XhW>|YnRxk#J%CKiY&72NN9M_*Qga3UgVa^gU~rTmmYD*3{PGu`R9arpAcmZa=Qu^F`o^gg%GYvLnU)`CM9{38Bni8-Jiqvj7t%Q<k~{W!LTHUes!#MqX$%i@QXvT-MNl3hl4xj>oa`uoYnX{eq^P_Zr7>qb0R@ygo-EF)7BMh<vyuypIQRAJd{rPF?d!?*fdXtXEA;1Stui3)HYg^Xcq;1q>5X8~FLBj{>t#I;kB(JNBptISXut-KeV(_4EeO>U{1p|k#{O?e70}>us6Qx9uXcb>#XuH7XXpqypuchsCP-2zvE0sty3}am_8D^Y7^7^XaF=6Btk?kvGO)pol?7$zEfAp==Z)eY`$$_YG-cHCYgn(>S_Th5Tk(lBKa-lsd;H%12qz=i78)i#i0dBBblvT!A+xPOMq{!@#g_AXc;|@Yj&s+TT>aT4&*0EpU>JT;^NVDcBTiZAD@VfaQwa}(9K98*kjab{d|eLcUq=lu1kALE@{0zovYjhU`T*Jll7pCx*UU;b$zFMQjC4QjLfn2P+LZ+w76JPa>W9I*xJ_C^L9wEN3QXIW`ZGEw`O(05YD&AgBv_cac;G|&CUT;rV3diCRDG%Xl8>^L!4gsyVlOJJ#8E;!AkNKoca&ER8A>Rm$VwIHWm&2uz5K6Su)sZ!;--J@n3HU^6@s5jgr}L!MEckE6Qf+1K@zC=xpsO>rpE}78+NxKtPrsrN|pPr8&)Y1Fv`Z6M%EOkhxPMD;z=WWxC9L+5TuSaP?m=L`woRMY#&_+yQ#o;fVYIte2dz;a8Kp*PefWFor^vWB)m?%jgfnFB4|TPBRd<q0Aqba&d9(DeI1|+F4Qe^tU2C<7Hx77yI2Elw>>;R^wVW{RPJ{kCC*JOGW{+Wumus5bi7$O;sjthQ{{BDvZh!LlTDkQ<~Z_7!~@&A*tDPS066HNT~1zdB8k1z5(`%a(_rdC)51Q)Jb01@5_^o10VRFJYh%N5PC<yZ?VJSHZjkJOw)Ojg7c4Ti5jAtwsrjc_pl)!29@t~koCf!Hhgqbx)oDQg04d4YpC1G)VVq^(MUmF0$@OMV<owXNcI0-a62<ZxL(;`F;pdQ8PiKA&D-z4g{B>w93SCovoaJVA5qTEIHZ`5~MC7jDD#Ii_@Z?v}qks{WM)`p*>1`<LsW_tCpf)A*O(=?%<=Fi5(IA^`?-fPs;hH0;8GpB_EMh7HK#44a!3ZeAZkwa~{GWIEfhf$haQ^eb3ahK`yNap)LX59WVt1Ixa0L+fr0@BUN&ttH<cnWP0q-&;N-<~ojTU5;e+&9>bl94x_j&(BF!7{ksR8Kq<?Jc>LC2nzk|AN@fG?AGr@*#vwciu9bPya!2=aj!2QvaA?3LBW7Q5T~3qx1&dUz?g9~e37q~1I><iwc^%Hz&FB-}PdV%E4etnsEJcfuePJ3%f!Q_IXMHujzQlj6%BbxdhegM>?`xlN5*Yk=XJ_{i<T2OTU5D|~6QSV<Zk^BU*Pxz8@0-EMzao_B;j*yLRVy<q*hH!<~;Sc<_V0}kQSmW2!#F>0SH<9vh6C{)x2Fu%i0-NfcGV>6acM6dDtXr$C1Dc;_{`;x@mj*+oEm3E?*d1aFx{#&6(O5=gYP&Bbk|A40`>3T(h_b|Q1Of*yz6VtF84fPipJN%a-WyEDc%q>836mVW8!9*cqv7DJK#7Ai+gY}#cGHzh0*u8@n;;Uv#(BZT&kP2RsxK(^c%-vYky$Ce8CYVMNYj0aKLeHHD?(lFj%1;mTai$q|!V0uf;Qcp4TYJqwSrtmnRWu@@Nk5|3rW(5d>4M7hV?|+bc_7a=2u)Ccvz<5J$&Rcet_<s7jeg7EQkZ=)&;nlrl*Ye77X^%684@K|nOiE5h>>-)VH_YljO(T!M!B+TnR^2#qSTHYad4Xsxx;@OwObl&)y6C1eWZ@$x@zlfL9-+m{}m_!h~3L3lzN#`+7G{WSTj81tu}xrlfl$r01Sl%r#5ylzh+OyG;rw}?N(YLnvp`#O>IP2Wo5UUjWqOSr8flMuL5*cV<1EJslGLEQDVVaWyElU<tYGpPd|0(eI;bH*F1pgbk~qliy}Eq!JsGEF|Hv&JAS3cgVGF)+4a&j1$+j(cIz*p(?By~uv4WIdDoe)NExu}PnNc|!AYpTx7EDF)n*eRNX{7RW^~D6IER(d$N{qY-u5b_3}v8!qZLV}s>fGxk=!s0R*z-xG8xYiS=td5K?Z$qD9y+N$%FRzCf%JIpC)*^i`*Vbxwe7J!l}S*5F-x6yD~a5!<rgf^072$;it7*pVSIQmZXr7p*zgqLqy-nEs78c*aZ+Nk~(*1%W?tnBpqP(28jy@9Z5y8_YQf-!>0WwUz6<GBI3?_DQwu0##v0LR2>Y%^=tuA`Z3tNYT83-Y5c+vo9PC{eb(QOSBL|K*p)fnQ~j`>)CXk?q1eQ1f`g7-Xc}XH?CG)o$AhmrW9+OecF~Uaua3L?8P_@ig>5>ERb%*9D2*K-A&n`{I6R~}rxM!9?W1BN5@k93rp;r~`<x+7Y6ihIJ3~Q)S>tjzVI7oDfKeK|{n-e*C!J-NRH&GuH$k7asht~_qt4S=Fnoe8l>b;v%soB=h8n=cX!WlBHJh<e`y0{5J9!wM74SeB*zRLZ*OV+q@eT*W%NIl?ch@fF&=&|d{`JnvS?`?wwmI#4MH3@DuWt_ESO*Ce{ku@v(Tl4$dm>PjU?B(?c0(XLwcOB)PlLWr-hMO+XW|=h3V55Ue#p9}BT-teP~Ozf`tgG7Q?pGhI>}bV=fpeMb>xsyZ<#US9!f>e4T`XKz=jvUOwdNnp<MUA2zHfD8TCGtvKP^rXS7lG5@Q1x_qe;gXZ$Xkzh(%E^u1x-rw0=Z-{<0+h|8*DH2Tnp*w|=Jd(F1;`2&{AK^y5_mK~=6wT!)z47{rg4#S;SRl<;yhMg1}*gt5cBwUqMvC2h`=<)o1v<$G&I-1>-C^w#tQHQ25xICrHG1oM?b1`&8e#9zV&wOPAFXa%5$4-qDxr}Y0KDydgAz;1Z<&P`>b?7{C<jQavJ)BL;T3fJADUdz-cI2t2I*SYx6m{7bFU8^@!j*1R6V(c+)U&m!g{_!4vkT`7qDe{0XUFQLT#KVUKogF>grp7Re?+RkLQ`+qQ(B3UYe)@p0Odh*Y4N8&aKL$C7bU|oXtR^x3im9W;Y-0A4jji{uDd!`Cy>qxo{a41P(M59fk3_-(w>^QRUD+UK68q7UKwy=Vl1{IDa((Odio6V<hs1flK-e}VmaG_+Gq*iHBgj(iCV;}I_)I4Q<B;46rM!Z;OXMZD_ZN^ELO4RKeo~L2;?H!73enDF30c#qfY=KGYq%E;(TUk8H3+m4wyE9`K?`wfI#89!k3ZH3^Y*nlN|JmhLw*GW_}i*D1=4@@4|y*_*5pYG_6r_r;KM(s9&U6!!zO8*$-Cl(=E?1snx0B7UTlefx1Hz%(*Xw;O_ePa`B0WOpf)?4y{mOs?H>b(#rukl;W07R4w$P-sXN&MU-RKcbE)-z8FHzQ<8z44?X-uHCg%a3es5Wq;V?TZ3Vq5)}M>T7e<@V6AEEi$21;<xH=#M|0Kkxdp20uG}60%l`c$6jiC!gxWypLopFh}Lb-D&h+)3}=S*<5Iqx>9`%hHG$xo5`QP{2G$;3)NNOnLcjd}r8I&_OH%}qNnmkwIha8;s35o32CV+YAesucM&)Bgde$6--Br1^0%@&Q0Jf$?@oh>m6L<%Q;hwDlzVpON{o^LsLJ{$d>PPW#688Cua_stQL7k>!6COL%?h$;#<LCqc-)rk_bAPoYK7kohqnIB{uMa>Cr+Z8s7;L{K}g<K{y~4Lof2ipBUY48%^0CL(0|NBbh7;ihdKHO54Ymz$1&(L=}Js0;XoziS1J#oB5Q@ss<Gj-}FOBecD&#EaD@BNNzPm{ST4!@}3gBFyPJanLHE#w+2-LzugI2A-~BkyXyUj(d-(z#9Q0Ah1LwPUo3#roiY<uG9$#+y+&Q2(Fl3p^+}g=zJe$KjB}GMOqld-Qv8OLojeZ25G_<`_e2^n&h_@4&6b-lViAg@BIZ^S|Ne6Vv!>lPv8sHE{dsWY&r2()Lker#ndar1^nx<r*IKp#|;+#l3sE7AY%UWe{eoKtnE~R2mt;KZp#nzv(9pUJIgyR?dj!yEjL2N8<aGZ(M0#XRq=`H6z%5AIx(3~-cSWJp{V=P-puSSauM~R`mn*P`C5YosQq6oVLR~BMcDVaB+28R@-<Q=mR#uTDT~q7+8#W^yBY`-gAs3_*3IWUm+3L3%%i*g1cNlD*pb4YV|YKz1Enn@ehFOOcUhJVM<6^)pOdRjHs=MdDDams4@W<;=?GOneREW1VCV8QT9|fyjhiPm0;{lMdj)voGuqoPt=$AwzZ5dXw^3bWZX={x4U&16u|3O9w;~N^PkDQ%#g<sFO;9VJ9tA#xg`NBdvvPw6z^?QbU3nBx{0q8_sUW*@FCJQJQgX2$XmU&iYZ891avb;l-I_2Aa^j>Ro*RkLT;#0p1&`DSE_iKZ1TZU&?Q@@PWe=$&hOiwLGWeeDIG0Fh$}B(#^fw#H09=8>5*U(1Zebt_cC({wW<`B9Vn3-t7uXL?j-<x8OjZgIi!kSkozW<3-mM{!Fp`34tZ2GUVMB1RIx+g0fu#ec?R-ftfpzUjuI98Qz|A>K;5I7YP3(IyjLV~rp6(G`eQ=QG!RM}yl~=^sH<gdswaT}(BTfDv0<dI|R#`4SionW_$_ZY3Pf+4bojZ(=7H>K6IU~M$U8KMoV!PV7-Ms{oN}Np_XE*E>yzW|73rF>aXQU=e_RL-v=Jm&_-em!?<zJ~QaA63~)SPs*TN1hExZX|?gPl-Z40L|;1~xr7E4R3TkNH_#WzYA0`o~x44e>$+wyh$adu0mFG+JJ+>9i(bM$1Y#VSxubD+T2S9Da;P&Sl7>*Hr5~L@CQw1^WGS!N9j@bjG#lX!lh`I|e@BE`<4@tZ;Xd5<B}u7_3+tR<P@g!7J0Kw*Z)c@cV~W8N0{ce*Q5cY5~eNlFbjRN?o|bFeO{YFA6}y6XE+nme0d>P3_L(w5?>-1)5S({StNfju1#{RFS8agg)LH=^$N~wPOSGtdVFr*T4K3$dOzje<rV7*P241K^OE2K}IA3WOe73IkFj@<j74NcAWslk&puU1PkpsD}>Iyvv*6U7P?X*b3O)f3?090bfho=<}2YFZD^YDZUjHqG~RP);^MiZDx@U!O|%UhkW)$9NE=g&dM^K{>5DBHQ&~{~AqJE>TMJwSL=ux`B#7a06lG`+IH&)_xnU*Q*R)_VJ+l)Ate>y3UQsy~b!v}?rEp!`oftq=B090r*<yVCiTg?I;D|xI;27{r9mIyC=dD<Ru~{7ffpr7=!f}jAw(Erk;IDLQCovG%d}7m48Z;axRSuJmc2p=hsMjLy7EDxh_a#vl&@!k6R2D<>mEqW=1&9sIDlzU+uh3Bzm|7Yt2FAfqe>=XCIk#PAbjYEfuZ;w@^*^IrbfQugv{DV5qgOGUJwnWLH`D#j<X1}ghK1vcmb-(7;Oe{|+vs};L?x;v6RmoM^ItTa8{7N=kg~B}*}!eC#f$-x^`!t4YvLx8MuNa758yy%Gh76o4`gP#(zzPVm{vUraOB)jf(;@A6X6)Nr6zEuoNPY*q@$kok08|xhe>wn6H~)>lYs(tO~I;-9G>|%(wvic=o>g(q*mhyTP&@O*ezjR;rK@@yRy*=-&1%!ATl)G>!x#EIIgwfd~zqc1~zzsIG50gW#H#W;3pXf#`=qusA$c3e6;WJ<Zdg)0N3_qJB+UKgz*wJ#V^bU`K(;PjdgadomYw<WimG{m|VDO52-HU%JNIU@G`7hKXF$(L{?)D!oGP?z<O(sjF7ko=t`}c#1^}~7xz{K%roSR9Whqtn_#SS^kr0r8l+U?N2LeEfk(6*K}oZ3?1-b|1E>K(R_EurYrYOPh+X<G@})NRXbQ*UUYfUBE_5PI7kH~u1YOWc4dXJ2o9NTQB4W)suALsbrOG~vYN}NR6O2I}DiA9qY@lOSbsg60TxM2RoHvJ&Cs6eW%5*#?QN`*V3dNpURmXVD%we=e(WwmJvWPG)1_vTLH$7N$xFagmvLmr?DlOJZW6xAZH)X<1`L~G0l6|glAJbv=6wa!hEzIqum(eryn5RB{_xygU+Ky7S^fpRG+p^~av1FZYs|*7<w%D*MDKpwEXRuH2^EJkytS*IB<{zKIbepL`dV0)YG?!qolbYEDSG6r&Fafsi8wqX_j1Zd5WPSyip&aCn7~VW4GayL))tDyKJ1-)?JP!ML<<LHFVub<?Vmk;&zPpg~toFc~0(=f1svHbwxsDJGRYvmlWWv};0w_cTAoDjAsk=F#*-dY;(T438e&L0jCj!saOhc<bo2$f026B1p1{zX6#@Zs(JO~Bqww-9_7n<37XpeZ#c5OTtB;O1!{}}aS7+KhD#3MsMX2*~u3%%CPu$-Ff-lOonrptQ8{x<++Q|O7g*eQw^ZVc$U!;BtXtD(0&!1pbtIdlIyBc5d1qh2Cm|C-qh2u~Dzl3wfpIAwY3P0d;{Jiuh!9#8rAs3^7FP?1b|!U0O5s)&?$pucCz?sZR1_-yq1K1;%E`PRCN<n)4rPQ$5G5bSv~;V7{A&o5A^5d1Z&Ugu+_&I@_`>2!Jut1<-s|MM)tqY0TXy<Veaj=pJGTe|7hja(hr)#l^~(eiwEv@v;3IeBbuf!`$<6!jUlY(YF>@0h>P@>o>*Cw@m3*{==jb)?1d$)pWX>?))limT1Wtaz<BIB9aWoKk=aC@CIZ?Z$YQPM^yAr^kR0Lsj?pA~aclnnVB|`^{CDPKiH86N6h1k7qpYo^$^j&r@3dc*#$Myj>{oG>;ojCPqfXQ;UU5yo6Lk2x0t#I2rN2v5M=C+ry$f29tR}iM&sK)$nb)_`9z?@+|Le)UqXvca_>jV^q7k%iXY!DIeVS5-#Lo2dp-~4W{2d1Nhj+z!j>|5y$m*^KAn1SSfErQQ_nz*Fd0z`%M=~l8kZGa?cKa13e9EFSbAYKM7}dauzK9@gG^La0+gLMo@p~T8z$dGdB@b7Frd8?Otd&k;oxVo7)^W0T|lKTP@#O7_nIWro)yGJYp_CuSTtCwbhG=m#<xZrQ<|MD!r%p97;Y|&?x!@R`|Y=py%!~J$Mbu<bZ1O9U#V}-FZt_F1-M#SB#LGTLS>GT=|mjI0^ti(ziS$XlfGn19tv?+yj9@<zzzvtm;eSUSNB?0Xz7`sWd{!5}eO&fVUgdYMj?@3SaY>Embpe>%~Nvz!S9GRzn$)Q)P9?Y7g7OD)Mrb8kRZKo-slH@IM9bGgIAW%5OUF$3X;`lbuzDs2De7dG2A@YM!g-<Del<C$@MK*_cGF9lB7D=JZK%5=>Hxp*uy6Mju7;4#;E-g05Ko?3w}bs&&&7(lkWu-$hhq5ht~827OXWzRr-X5dEV?cNkX8GY|5ud`iSELB}Y=57#<)7R&N57_@prv2R{gX?>SWpnuK;6%h-xg)rNPnkLlGoJmm+N2>Yu&f;W0-(5~I4QfG#C=efJgQSsz(%6ACl~Bjo_tk}2W<eW=+n;?5n2;{Q1{i3UzdMc7(%)1yo0QxLM428L<%J)glA#UBIjo=^INF%n|J~M-DDu(F%YFx-ath0nH1DJEz&V$PMT{cMBA>duWD2z$(AIt*<u{aF#%_aVuo`t3ZfYw)4D?$~Wrs~^fPr33sU&q4k)(p$i-XgBw<Svi5UuK0679n|6Vc>qQvrOaT%r0XWeOG;pi)RS2z}^CQO!LGN(3F;;_jc(OU^||0btYaAoRow3tgBA&A>&Cz|%Ob6l);>G(|+cMu-v#^MXn-MxOt3b{98Ws}Jkzo6c$7W&;Y}&V0C``8d8*6ll=pSG6_2;qKlk98Gwj82R<lJfW*o^YBwv0kOEID%S-MN{C)V*F#7FCGSZ+9}t*;@TQugZdWHMaW?-1xTpt}qBHND@f?&aTUNNXS;X{?rN?}6YXg*51AHA3IsRbI#)UAZl@Tb(vTlKsNNckf+l6r8&$lEr3MYQ!>*9Ys$?nrf4upZKzMP=`O23pIY3RQ#-_3QQ+6|$Mun&qU9u_H?@+E7V>_XxNajklSGRRs>6b_~XbV1oPcf%T>{C=sEGXcw?p(9$PVL*s48ChskGv*F#Obca`ILUEfjvKEqP90CFEgVJpx0$2?{PjZg1MsS|`kV4Z4P8bP)jL~gaeYSn$<v8HiX;nV?hx2NB<#jIbulbW#@$ECiMY{F1yN)vQ!YVxIF*#JMYpFxarRVkvr3&FzI+_UN}#8ogF-XG46yMb56#CEo&A8MX*MA-E;3;F0>^{^rDm0Dko4InIj}WDwTY+5($yHsJ*9@ePy^&&cIwCaWcCwhF$(k>x<BuXacH*rN7togy;B$mIbPI|N>5#6T|hYKkwXkETfL5Qjl*?G5D2CAu28Sm0FQzk62kcN+=4+)WDax$v0Q?ke((z1wW%n{o*5Dhv|EXv?}6weTz*cohf;UlbjAq=5$-r%miZpjCb&%EfjoE);DxH8z>UGiMYZ`Z#`@yrX=CFUdu5$Kd*twn6-^d|y7aJsnC9u&N)!q`sJPh)|2>D=Vx;^gR0Z|(sb^F3|IjCb7C~(AC)ZZRUL2isjjZQmDeCnE8p_$YCu|YUjdGeELvOKxuI~50hNry5As(&s{$O_!UNGVFV4@seMr=8f=99Z>=oFUT)w6cb)t<btF2tUXFHDX5zOV-{W8+;j*VC|<tEnKu{}6^Jxd2qhZejIohI&{A7B<6H|3Z!};~Wi+^#=AipX_86%$wd?3hKuQP3=2Vbr|K<dAH8Z)pBB(-9kjP9<UA0&xtsBU{}z%m-iZtt$Fhy1cg2oW@`cqd{_o{7qtl%wWByuonhHWo(ji`KLB|#SU))N>y&9|(_nXqIk{6LtXY%r_<hs5ZM`%<uHx(4sl&pbNiV^}catn$RN)uP6Dvwv6F}$Yf73SooU}W|BFe+(hiA%5H!Q3XE4v;ZTkt9_DJg`(wa67QazWyUQf!0Va?`yU2Sxh0iYz`bJ;S6?8Mek7u~p3_g7Uw%u|Zc5+D(Y)kqY9wwX|0?u)$wXw%Bk)nTV3nPXs(w%t{=;+x1q6J`~$oQqg%DWU+HJOdNwZn#qdc9zzm)dB8=1T*(AW<5|C}2c?dGsCoyrfv@w+3CL}a1%1(;3&IUMgnTacjPFfAgz={d^N1s@x=~L{DIX~<=Z-zF8=%q$rjNHjhEjYpLM430b@Q|lByRt@6Cjby>-UFbk>Of#1IB{b1V7p_KGv^l&KM+fO92yCn$t2Fe~P7at`NGBixAVZ3BbZEA-wN|)Ce&q`sG-{7x31k_yv1sj4-J9iwpEe3XOaHZO6u0cOrV(X(E6g%vA27v8Z?KLU5OwKg{5ggYG+VZ%TB$D<{p`@kNDfkqBXP`fs_z_zQ!3MhmJwX_fNoW@LTd$*DjxYPzhVuwsmhcI4=_zcMo}(mlp>#13V5^{EaP<PdhH9T6)xO&J25_90F$oVXgp(lc2xEee+xqqQvjE4~zmY5Fdwn*<R2LA&79sQRE=r-;mLThevOD-8L+*M9f=a$H{uhe(Jp7obBzk*orawt#fWn6#;^>hcEc_U->C#a#L%8s)*LQKtq#+4m!ygiJ^r-YwLMhVJH}n;3Jp+&1lPZd%@xBI%Mah;M`7#R<Ag8hP2=iog7M;_<#&5{n3Q^3+|i2Qcs(Z1zLw>79_F4j!ZXPVKkVp0wTd!%n-xGFmLyj8nX^U<a?*r4H!NSeX=6Ey+f@8dVo2*cDDe_n6O%AqgYez)>kJzJ0&vFkJFZ^fnc<T4YK)2ef|2xmd$5^w99*Z8qA^gim)9rx@(!DfmmKJyZ&!PKcWO442_mjs&)kH0lUGC1uWKNg0Fhj0l+3w2}ha8DBxvcZH`|uH2e+)$ZVSpwy0jODKjbONjQ_8Czf<N?0fWn@5(_E<A07ZOezWmHUn~EnLp)8$uZi^R`#t74kepIi=mV(Z9*fYv0nxsNJpcQ+@(5vfpNUQ--@>Kia!yg(76*ub7tG$k)42<gXXQ%?sgdYl&0UW`wrrIn+rB<vyP*?uR3|*glz)TZTpOGdXJXpla+uOqYuYw@ly<Q;NN8XtJWMOEQ8z`jOR~C{`vYa$E@oVsXsfZ_-{o^9belc8B~g`Z4Qw3Ibi-e&ghDsR2q!QL2TpWJE3w1Zr$aXSmNmn^HBE<i(;4%mU1aJEjosUD&DLiUKgVY*wPFc#2JUfxL5+xPjD<{B?yY)eVn0z|isrkkDSAz^S{~0qn%^sSa%3+VmtBMrS!c@HTltsM@jkJfkQvd?tQUf;RX(w7523dB3u#nFbV|Rx>IFF^ESuP$v`M?v40b^x`CG!W%Dj^rI0RqehM1Zcuv21z+3T2DHqa5=M&1Lo4uz)}u%QF-L)GCG{gtF@ftKNu0H9wW_m%oq_SLSRoA|9s~Ug)sZh&9xmcMbP_&XA8X27o3$g~cR(8bRU6kqB}8evzRJ_TYsM&Oeox-kK^DCuUBGHW|J|$JuIT8GM|htCe7i8iA2LUr#NmK3`;b8wxjjhWBFeD^tDM&o#$#t!Jx))xD*h~yw*~nZKXi8;EOh;To|jD7dEZlRr(sHqd?tbKc}%p+xdJ1}FuE8R(8G4r!BLHSkN8y^8^S}-xmi%g@8wm>5=L3WJN&aX?JgarVlk^hcwOa3u|_|&`UHUVUbph=D7<Y~)rfaStB8n!;g`2smthzbx(bV}>z28Zb0N@m&_RP*Q`G1O>W4mK#Zse-0A=9mzd4yHHSbmT`&*P6k#~Q48$CKSVjDZ6pt&=mz*@I5guLWPD%G7AKeNI&q1L(=#p=?v2-ZMRNJ?w>B1Ve`s>Q$<>iU%gm;EM)sEY%i<p1K;M=u_zLpSh&1M#r99;KDo-=Av2vBVMr4hI9q6<`ttEf`TD3cxC+6GF~aC<^58E8zMl^_H8?Y1Q6~Pm*WcRzrYIld@0lLy!!iwu0N_@O!8iZ*og|Zbt0+0s#jJ!hNEm7Yl7)0CrT6^vNAO%Cg^5uEzkR1jEijhK$nGlanWB{AlG4tdFB)q4!zFrt$ivJX13S5^2$BID@hgf*T(2bSVM|a*gz98Xl22mgk6aWvcNIKTiyH6vA(b33dzgn;e3Dwz%w?u;pe9KyaW}!HSY*5Wg%wbi;%@ZGilT=R{l~xAgAGmZ&Wo%DZ&0s9Y;;=>ub1H`%Zwy;6ClLfrKIV8ydPM#3t)cxp&IGxp}~^yRiFuLNa)1?ob;LPU`o)A7?9H+sUvRjl5KZwdiy?%3#8+Y8Fk1VED{cZ6JMZ*ltMMU2h|5nuNg^t%tHX_YR0n3Pn)qXQOz?z_Oi$;VV_XUM9OVh6663DYI23gQD}3_LAdr~~)lf>REH_aT||eBY+UXar`x({^RVNTwHVDbmU%TCPDskZO-%Ges*svNtI(So<<48Wsq$0`o(Og&9oQo_-U^fSVV02ULrKg1FDVga={)zwb%q{0LIALw|id<t;FBqAy;Q<oK!nKrZFXpEO=7>mBssQtCqc9Im9$&i$8dj}Y-XdCCT*M1)<AbI@3v9zu@5yTV?_S28WXbV;EUkN*1y(h^*2^H*&$^qL2+TG6<6Rh!TQg|gz%hpVU|<y-ZkE+3_95hCJPVLNsJ*TgNUv1rj>jsOnHGRX1TXcviOGWoCqn!Ss-WT@nX*gl0HJkdSxtvQB|7J%ZQ=9%-jh<!q!0d-hySRc&s@f-&q^`Rlexg(8_+w~ew=Cx2WLQr$vlvlO1wBIKCm#?XVuMbUR6WF-Mo!hR&O8E6Xc^nl1(SJYzuL?z#`HK_yx;QCfep2O51KQ4MZLMe116a?$JVi<{VWt;4Y{4nw>Uc#$gl?gyrN*ZoKwYG9YryFI5=8_TL!1}-ikVOo#&vAkDA>*I<g)5EA~(5nBXOFiiDor~pnJNDe9R|JVzo9T{U7RZC_nru8#({ApNC?L&*`_5WR~h((WAWbLP?Z6nl`EmS@t^*q%hyEt{<Ex#ll`u$+AZerd?6Ub3(!O%t{>u+Ab=4fK{@Bbu>|^UMG!${Rk#$u43EjeRjIJ1L+);TSprG3Bc=>fDFUo9(_UDVlzzO)l<ZXJ9)AtJTRg)?+&F5pp^)^OIWD_B6eyW<guf;+pGp8kZ6&GqM%|y_O%x`t5&XcRglPMw;h7x1oJGx#eJ!AD@u80BQ&Qv7_-JIf!#*IfHTPQErM4sLJ6E!OcEMBWrTSU%8BGxe(q8KJH%1|*W257?#^%e+vgDoRWDmpG!AD*zOHsSvSh)j6TAAShuV0XzYO3$2a{sg0Pzlyp!v@Y#-fp#4nuIeR<tJ%K@XoQIB*-K-D?C8gLPiEWo2TE57c<m{gxc?$hF|H5enp(@)7Hy%9R?GRU6+88gTy*eoTS%tbPNTl(mQ}eM83n-dtQV?ZCqX%b@*A_t*^y>~bBXB2M>IR9|0^ze(}8D(?*>U6;YcjTaxJB2S&VjY{#3J8a|pe(-0Vb5uMM8j%X%kvfh?PK~by3DU_0&q(y2t&aXym$c7UoBAqLT*8Gzx*JT3j6{OFs~p7MWS5<LFtwD`4|mNKioo_CuGzMt%#F&X_Y=O^^z414NnZ-FGsp&LRhxYI`0Gt^ZwCKGd?x^J6jV!xgROgNFcl6^1iQ*adY}b!5&Fazaq%-Kv7EU2`+i{;GmGDC^3Y72@Q7bqzSy`+)lxexHqO+0Pp*iONz;|ELPd+{aLw))ZPA?Mb+Z`yCbKJn$cV?(w)yDzv1iK=qyo)OYisR|>d#`zDN^+T<>G)r^lW`tS)i?lROMg#wmDZ7V=Coq{DK#^|82949$g*7bItu9(Z6}f-z4}+nx6dwo)aa%-M=M4Jwyv?DBWS@kes3}Ncqd|3bTyS7b!H8AF=PTjy5Wi!esH2^rX1F|JCLyNT>X8{eVY%Gl_tun~Il$A-zK0ZQX5`iFO+q9mAdC#mpUzA1<ztvNw95x<;NU-|k`Uo8B8+5Vi+M6D_1|lR)&HuH6a;SUN7J60os9N^c6jqq|_*Ji`$6_j%J#!>BFrv{<*thUw*Dyu-<Teje4Xww|H=4rtr9T4vR%?S2|R8PgbQa!UBv5S*lDcQbYOkB4sH@-%sK#yFG_ArCHYe>KhIl!&RTLP5Ww7vZQWnVZikjhZ#;e@y(~Z`>P{tYVgMMY4gdb08a`P48fLR)Q2|%JdF%BB(k!$GGQ_wm`Ks1&c1#O$Zrhmz0u5;i~9NZhPO352)xJ8+$V-%$)X(%zkK8?wt`E7<-r+Il<y!I2oEO_)ii91{zN?wfp3D-l5IRNSIkX5)2U_Ou(FVSJ&k3)&MFa&*bgmE&)Q2+?@8Vq^%l@i882@_8acWsYZG5JV%w0rWYcHC8?Gcm7PcAiAt!`jW*F9F78LoaK#9E!n^|G@%a#>m5*?S3@~j3sf^CrKc=deR)ok&qa=Z>E*dH~y;EFnZnMZOzj|_~EMA?;7^L(-xVPR8ERv!yw>+45Z_0uIL>AUk$L%SRMdYuqUM6;;h<TPKR9+?jYj>R{_P`b-#^Qb=h^92|E1PLL!{KU-l#(7}|5bsRu`uQMabBkeM!+AIO&MG{0!*C(`gHsiKhSWB+SsrI8OH_b?GLg3Na(c4_99TRyJ;8Dw~-d{vFa4MhW}j*B=QAsizAVncFG9$r@w^b5G=glYW`x*PXS#4Ndf!~`Qw2;6IX|%mVm&J^+ePEQOaNH>@YrON@^&n%p^il$(pbF&vKEHiV%q!n_dNdpx)DTG?E1J4{9vzqdR@MaK8GnwaLl6Qsfs=r6np|w18L-%}}Tks-cJxSxM`G-g04dOGha!l}IE~M;q>37*({pD~T$G!>AuYNv*c;PQ?<cycWtA<nDEsb)h_>Nm$xqL9uuOZsbBu)DbAF=BSQD2Frqdan!kmKAn64fsmGyOfuK!NH=I`n^NnC=>&_iBnp1hEDtN=TvoNPad6k0yCe#P^0Bb_NGaAEK!PdF<GQY_HmOOM^cLG`op+j=G{MPIL&_fabdu(ckbsGyPcz&V6wX7Z+hgN=q1(26<?~#Hlmw?iPJ~jv=?!Wg0H*5kcuLyG6AAk2Ieif5dH8OISuf(kvQ9|ANWEkTV`V4mKZL1ODfJUwrQwtQA}$~*0#uQ4K5YMSWR=79NQEPyhm_5zP9Gl@t%F08kwHVl2Lc%kUzasuq*k;dL#v$w!nvvoI!IfQ%1AeIWQX71oWA0WFG59}BRP>d)>~I4IdYOhJZL(jQ8ggLxoGa~E@wF^E|#N1Bg5stzmKx)KQ<2Fh;hAoclR>02z(7VXDwe;uw<k5XXjvKI}a!uY@@**95x!EiV4SUSJCi@unUF5@}g|j_z0WAtwwP+$LYO1sv21a6r=`n1q&kRfI`W@$F5-h2?+@P5^xF_^y~oc2O@-c`E){AIj{_H5Q3$A%?n8TfGhzvOX?8=dinnmR)P&;&&MG^&=FE^2q{bPT}YUstf-`tt4XWb(mm35NTH+~Iwt5`Rajuy$RHrwiEoR@)Zqf`SWhm5E?}Y$6qu%E@J<|N!Ll`*{?Zw%R>Rk!Q0Tv7C=?1sN&}d#92_4@YlQ(89S2}GG*m#yRRfdxii=V8z&VP(<}T~nY-`)jN+KOmb0Q*cYv!>iAQCN=vE6Buo8Eg8lG}wsezL*25)zV<l|neGg4Y_MsflunVYRjD&+wgD_Oo=}YK|te|2kdw5$wp(J2IKaNB8KAM_KgPzcI?`qb%d#<#==a-jm5JJ5o`zclT9s!%2CC>Hcy4mDANSgtuZGF6b&KJ65aJ=qszmK^Za5c4%$WTubjx;!A~|mN`&QBO_8s`ZUjpbXg~rypj@%N-?Qf=7J+5BU0PC%o4S&wbtGWhK}=L#|#DK=&P8lqa7rC+0jwhj?v*H+}NaG%|ikEp68*Uz<{B$@jx6_G3tecbbNTM|D%iz3rvI@x2uP<VU*k1V3>>@76p7umyvE<s_7_~PRWxU=%=4lPAU_^+3#nYWf|Q6h0e~Gj+8ERrdH)NQV!)v5b4kvQYj^MUXRU#^_rSmAU~_`|Ms7=nw7h|jQq`Seg%O&BjmqazUh?j5yEQrY;Kl2yPcOO(~q(8c<IZ(%NHeG-UyqwpFcKrDw`SdC!@Me$?C*P&QZ;EuC_q|1vfpEkO-y_6HL$;+23h|lsQWGZr+CU|0|!ga*@7kU)b7RqB(u1-B1Sb`8X0yM+OZJSZm0_O_IB)TgZ|@78qzzQR$i8S*gUhe{Thtc0FKQ-L!5$*jikgR;5}U1(YVxgvHZ%ZthvQ5R5df2~wRZ*lDM!ULa~0seV3ay4H_Yo5RSkOm^a2ka+ge9Eiop_>fg>Gtv|?0pc;qYC>X(iPNc;hq=_PDJg3ag?1;AhAk*2C>|yolM0cHii?LS;cSRP9wq>Hk$3@}?yR&L2X6u>0s@mT02CM!$t2=<ED{QZVU$MwwO^cIo8(dE9CIfCwQ@m%-k$djZ@;QGQ&NEA{T(D`vm^p$AcKthrey1c+cvXPPY=vj#65KL7r4N$+FNm440jfAT9Or~V=);@<~Z4UP6tGND{(F@2pMhD<eBSst>#Fr06@u2hRN0y9lCQg5HW(TSN4Z43ncUH;>j(Fdth7wHkM3b@;rd8_{3wLfSKB63vKA+|0oWcLJ~|hSBB2_2hTUy6?<p#U2QTXI<&<2tRla=-(=@_)i8FW1l5M(=ei0X6HVI(4*k@Swc~b128{AHzdoTZqzsc|ykRE4yK^1SQXnG}A)f6Qf0_OC$ZK^#KJ(1z3|kd4D7}kf8_2a(=Apvgn(L(vL!2q(c1=l>&=an(1h9FA+P@6u{;D&6EUzW1rPLM$(kmy#c~=n%+lb49*6P&Qlp`12L>#BJsmIMsoM_#uiMi-*`!3K?SSg>yDEH%My>LuQ&t`ax@YWCAyD>NRX={9APBequoWoP@m4?TKxVlEKmw+>EkyNXHFyT3Ih;<(U3408}h=YR+MuYBbfJ}$*bZKitUjCBcZysFvwRbx#Uv6MG`<|FrMtcL!vx*F!84u@JhulnPi&-;)U`)eq+GzRRof+BF5BOXBAB?i%PqG<(0`}PvkjXF8*|{cK>J+kgWo0YLj06}>217s|gGC}I1wH*BdOi(&|5NZUp$>PB96tySGj`?dx&;4Jsk+#Y#t|CJX0~w17FEz3F4dSEbA{O&Jg0%nsg6Xwdn`YIFz8OC+64J}VyKkxo<pXqP{3b7JFm@AAqoTYha(G1xCly~PzF&`(eHqxiwY14wy^w|=8eXe{9<7yS2w8c_13)Wf}gExCm+q5k|bl`=vQ6t<Co;Uu)>75!_EVRmGoX-u77mI=brFz)~f1#m8y1zDjH*CgBqgN76fG&5*Y`@pf11@U%<8$z|BA8Ay(6`GH9?{jAOkVFBWUlm)xj5^3RN<c$DtO6aNdv;sgICZ$O}7PXVpEFMtE0`iF#6?vf1(CJjlP&B-~??<~$1r1mtFt0o@F1ft)t7+>O5grr0geJ?8&3BT1wlo|Fm5t<V(Bp9x9J)70vT0G9y1ZH8_D}ID*b=0ma2*R4UeTJRzwdtROdER7r>zeJ+g33iRsTp*C3k#1Aq?eT_wcb(j7MB1uB}0s119ucWxiIE*5I|qRrh^dWW`x+?WX*FV5Su^R{YeYc@G5sk!3zb?XAX$I4aYhs6Ti`d<UIz5kZ0pXTYQz&Ehn$lZ*>R%u#q4JQoD_5A<x?#K5xD^bh;o7TE!J%<>Rv5*)Vxu&pDVG!eCZz?Jcti#a>uh{51mgJbgV8PqQ6U(BjX6_`$N+2QLHvXukV(ZX*ewh;p0Vuxg$oE*t_i8Hf^9z+Gd2IM5y4xA601Z(n&64q;_gxXb)u)!!MsAzSurZ3D(UB1>IEp-T2Tr$$}TF5ib<@-?LPtZ0W0&L^JR6+e<tIKUOSwt|&NJdPLD#e{K%qc-#5Y1>h%-(n9Z;bIsQ@A(mMNY0pm4z3v5dm1UU#BBSYyim+_9vAqI5p$5JucH95LKx8EGjs5b_SXtJxsVpKRN<V)!BDGcix#$Y^w%$`-m-uz0^bLvG%TjN%DIVYt~cP&A5QN!$nDm9WJ6@jI>s6)3Je7r>QH!z_XJ2!ud;xhl207zlJ!T%HilBa`i7HSOO>f`<u=Zfx6Zeim%*P{>MvJy%g*;B5jP84sGf@q$C=&~70`Nf)w+#ba^jkg8nJ~7qP+^D&_Cz7vD*555~`NVyv|uTD9`0C6WAl?DH^Sb?%J=MG#~Oft5I7GVv(Mj1q7Sv^r@+BN4{mN_vMI%SaeHzkE6`Vie<9x98?K2`k?z#tDSLGQBgUM+re!hUVHC#;ah<znKoTjDniuTLDs_axQ(8|1iuKzaw!qf@U(~{;}CHE%QBF?O2xbM({o3Nqt0vM<B$BV2p04OZ1H{0H*EjH@i_C<O;l-W&WdKkPgDTlHo$*@0QA4;vrpYgt;G(z^|Su6uu9q`RjaHW>D0Vw3uE(?{|p^z!w5fpLOj~-vLCgUG4Ttyy<TelW6)7Zix@dP)6h_&Jhuxm0Gu0sinL-v{^XPUzi2G(e}Huc{fg+QH6({GQ&mA?_--!`q~?Ywpqo*kWnoM3U#IN+ZWTu^`g9Sf+j~%Flwb%Z7#<6^9V<)BI5CL~EWHqNLq}ldDu8?AU&p3hAtw!p*1l?XFWbgR_M`kSPeo$pDC7cu!H_f)@UFvzF9m#4#e35oF%IW1DP?vPmC>-dR!^u3Xj*y(x=Yl#n!yI6`|stAApo!yNcYn!9E9sGBs3(oVqUo?6i6ODu%XV{4?!y4lRKz-sB_-L39?GKWMDuXknion^|WKO>w%)s8M83uyy`iKXwZ4<+pC*2z4hZRq#PT9Eix>3W>tJL08jXU%de$^a?_bVCOFN$_S`O(p^u$=E2mcne!Dq<Yp&bIkf>wEiRWK48Q9R11uCSe2WXG2Qh;tRK!mTy>Rza6PAlgoE^1Y<{d53)86;5N8>f{8gE-S7+{knhR4eZ4|4@W@Pqf@xdxd1Y)gwHEGtJlVLh~Y+Jg%+NwTZ?Gt^u786aho4V_LS^b_%8R?k*$7o1ZRTzoxS?XmIaz1C6Ioe^$kC>rFGGBA*yI#s6NeA5H9OJLqq@xI$c3CMFp&Q=Fl}v93ZeY3V_@JUMoUBnyFyl}zd)U4MBuT3Euhn?Qw$%iuGVVH9wxD9BdGg-(Nfc8373`i)-+n~`S2uzJXR^z?CAxCwSJ&LST_6=Py(xQ);qrOpWhyxZc2Y#T_1>J!X-ZHjBcCv+F<?#K*zrUeFyu7S;U6L3PtU~V10gIkWK@c{mwe4AD`Hf?jt*chitx~6U1(3&>ZSGZ;&d)X}X@;l#*eg}!#P-=Tc>G^QJD$Vs}Fm~V10#4AaI3E3^dh|Yf>O`^5nj&oN%(IZZ9BiW=rEl*_=RSJGO6&RHIJTkB7jZf_&;88Kcr8U+3qGW(7jJ+1y*q|A(0X1MrpRRrV@GZ6SP3mvG4K85|6fhZ`rbMB_KtckYMNOp<17Zl{=_P`*h~4jZx<#vOkBo!HiapMUr}jmuH7>CK#HIstZwyLu^;LMTWI8Zvf&4H*}QbQp2kP2h`p#Uf6w8o-}APasl@=EPatk#dh${HD}Ds?NpbO(t>WWq&6KP-y<EyA{t*Xe$1fSIG<2Q|b*UJmbI81!vg?|1zCcM06l+00on%s%CX4m6Eh_8AaS}7+^NnPj>ABDWdy_yN31>vv#*EOm4@>l!!VfH<9}yipT|BOx?MTfW++&)7hzW`ld<8W8*`wf-*5a>P#%UL17i_c^Q=^v>6Z3bZv2>I^I;YS^#@93=UmOx0HDed&`N<^p%XEebUkR4hMos(V4~X=CElOdzm@V2F+nAc_)&hnRY&r8)a1&jPDg?mt^_PmwSVW1n73GD%<-`6_-WA@ZaTA3NL}&JOcWVkj`#TVXXE@40kzp^5Ob+ft0O5YY9vM){c2an9Xp^zm180}P-*ZIVN4@QW$au+M#l?r0p`WeqGsuH*=f=h>y(Scg9I&B-!Z0Cv=zgS5_JF^Wy`gzThn)ita#@|*;OoF#SVhes?Bp0D+q77|T~!)Kh5#$O`kFuj+N!uf_2~6_Zj*>B@x+C*x-a=iopW(*@+AXq8dVo(#9;Z00R=a0O8^TgC+$2r4+DrsRRr*BQ=wU!`!If_=Y$2MkODtk(Afi!ncUzV&Zldfc&O`kR=go`MytK&>mBB(k=cs+2}+%Flkkm2+zdcDAdYCDq>N*vL#>XKy_hWWD=5b~WVO_X{M0FvczI>f*e|$1Sf+I(nuKOkZxXB~qBk{OLS~XvjH!x4ml2s!`r}T8$_i~;F9`<Lg?o9=F*S^p1ZNEQ4`QIm*qV{%N)F<^yzX99kuW1+m`5G?ivJ}G)y21>ZiYiqwm}nFHM3K+B&HC*U;jFow!+gOktI^-_KTcNZ`A$00n#!|+pifyw64ch#|p)r9wffe;;z?(@D$tT-Ydr{^$Qe<JI*fo!BW{4-pBW5mk=ImuaZ45GGFtd4Xee*sz`$JP%HI~Lh@R(>RZ84GE96(-Snv441^xZkiAiB-72lnI?FXjiXRjhtv<TKeOf;5yv@YOZ$yA$g2;gpH%#Tr(KL}>zR^38LF84$T@aBwLZOXbT(7=bo+83Rd}`ZqZlYz6G$H~>nh<}J>_LgW6VR5M$DQz!#e_}f<e#=%tno|-)|g{2+^u`DvA}5MI?4-y?)AcH!5eA%h6N~|i~qAx_BSr_>vv7k_<La=h$&?xI>p_<usuRuzYXfr10VLlRo|FdIj44q;UaIUrLK18aS@FN53DcX*VG8wEw*fR`rP>GybeTn1*y|gSwPB@peaa3Ib(p1lDbaMjrSFckH)tr4dA0_jb+Kv(v<P|#7;7T4zX&%M%h81bqD<q8gplF_C!W!!@mPa)UiG+Z+kX>c~Gupo6iZu9NY@V6~GU~WIVz1koua}9ctJ9Sck3Fw0DXJ;n;Novvaz-pd5c^0h$4#ajz2A3m!RE58JcvU}YS#h`D-C4~Qjx#!;e&BWVw?YU_w4DBm(#p(ou==g9*tdw1-k;C01kT#XUM9|0`c`J)_rsPWEVV5ynR`2EUOX$yoS{6q*?OYvgs5;m$=bgx+zQdr@QoT2Un2ca9+OA<7m`0Or1l(^g4^dq?4eXtJFR?&d4x{K21PZl*AFJmHR+brc#p$V&5#}c-pR2G$~151)MdH{>4Sw9+6VKN;MITnkr4`bjK;^|!B2U70o;o%H44gnXNcmA{QGoLUCyB~HO#(m@6QmA>RACuu#Z^ExF8iJMGq>{pNX7xtmT(K3e3r~%5%EL~8PczKX8~PUEy%JuSSV#+E?~ck}b5^)2c7P0}3P1Cn{m*ruC`V|%5xW$Tlw1cskTNj<lIGtPhG7?la>*FwScVYOGS9?8;?VYOy!o>^)*x)+pqW^J$)12FCe}(d)OsY%ja8kN-?<$7@klIZuva^UfpDk-cmFI9sXNS)ZMEBn`ST*`J;bmv(MAUq@3)u@=h^TFfjUU&^rhX6HStAl4KdAASDoh}#j(yDqx*)qI&M~pC^NizN?wh@0I)$xw^e6V!7ARR!Ojs!G5IT(lH`;q1(#l0_S8P4Wg`iaH3Z1Yo(l{s0SOVfIt-A(R`d^3D1Emf!sOuov{5CbO?x~`oBjS&wPg7Iq>TY3!T~DfLd$LmMWkMx9!&2k5F<71nYx{gHz;_}1xo_3@z-xxkAkJ%mY&8ujzof5DQX4hJ=`Q!_VJwg8AW${d%t1>BMV}jL$sEl%A?m;XSL8*QY(=4xGgJ&WC~ycqlIC$c2ah5xV3k>_UlN&o?GdC02c26Bmm<y%!gzmd>CxpELl};UU&cD1sy6&;NkM?l?c1*{JznTVe)H72Z>K=fa;W^X3k-73LU%RqM5rAKPIot`uQ1IjN58S1eA18uNGxEsf?~lSh%=_v59$@pg^@~CRiRsf%Wpw1r`>(1>BJMbp_T#9T|w90Ao1k#W1d#3@~nEk3rxeo2yx|HG_6J9(IhF&T{q{@Ok9`m1v2t#*d4~%P6k6K2mRoahp$cOxB{+zT76^1y$tp`t+KR?X}n>B9ix&W7LWH!pg*a5s_5mujT*ok=WKu&Pz}8x$LD8)W}nP4$`%>?-kS^_Qu$Sc-<zS#9$!XYV9^;krxe@MZ;M41?HQ?b{6KE5au;*E%Ou)2QhcH2nG_{=-rf^CYvE7$7)Si;W*61;$7jMkBlszuf6bLnb0%}h-QzGlF0)eh=3hPJ=4q!Ql#d;#yb9pCKLk7B_f|v`-~o(7d%ZUy9~Q;R}sm%YHM~k`CmZ-DslDGygY&MHF_WB{d`dgp}@X&{d&1Ws)!0<gr`Nl{|Leb5yNy>OquIb(b`gx?m5zDqOsYtXhOX7NR4~O4TDslDv>50*M916w(O;{0=YPa7phNA%<~12Ao_uM(c%d^9?2LycZc2IxRD7DsbV<Hq1H46a7(@xL~ZeZpA%sef53>rd)Y6n0s!+4L_1r8wv8Z^a;JySGdLkWZ?lyy>s7epK?vXq#utLqWw&ll$WP$$S3d=u2xu~ZYz{}O|AzHGmUwBpWK$hIr|irUXc9O=qshsOx1*uwGp0*W&gckqUA2(gac4E=?L{$7l<!eJ5LNz>>ywEATTFBSYTC)<g`1I-@W1jKJ7NM^^BSPg<m=w;GXumvGqWr$KjxrpacRT$c7y?d;+%;PmacvWU14}F2suO8fzFkM!_SD;s)Y@_F&ytqW}#D4gj7lX$t654bUy6nh)+*#oRLS*6`5jU5ec}uEjDorlw&eU+V@qZB=KJCiPBQ58C-%D=HD*BSz#a~Q1ym)wN6^zzSi29qJSWDCTaK&>W0I`Vhro2X}-?Y*5v3-1AnC$^>Jc2gpbQhz8;BqNpW04r9G({#CeSGpZL(h1UKz!)~ildU8R&u=5L+S3`*f|<7${*Rc67GTcn5i9J2pO#rB3!R6V-@tBmL}3NVi?PRBEd)gbMg0=k^V`-TpQEj8w`3kV?Kv6~08n9M-?-D$V&x@wL2TjL`Pq`DqhK#9P6jtTl>hAdBYXUS6}v;MG4qBM<NmH#Ix7<wHe9Wu(xOUGr6<OT7<hLMVZazbtH19afYVvr#wGHg319Rt02Zu3RJpdbPf<bT%3Uc#0y$ZC!8Q;&68Xb@JbOV~^P3%kJgJ|FDJU(UU+QL`s7DpLP#HG07@sRK7{&wijEJ+76VM@0)+YeN5`yXOk=jA-zDpNhYk*M8LTZH&g!{m?HRZBaW+TfURvZP89Ae|YNs^m#`qxf>rG!$q8-tMMCYt`}=<Q4pJtmb-WQc<7wbT-dEpP?VFlmI5ILMK{P&yrT2DY8{>uFQCRy26Uz*nI89u<7mI-(L%)GXJaCO(kva7X8JL$UIOi%f*Qdk!(#&om0z>|*aj0H)wzsMcX;<Y_&9;fxgZhUqir_vY_u4YPablf03t%hWz?|&L%7qE>m@E!v(c@VoRq7*$yL{4$z)kbi-~^37Gos!R%(-%FZ9>;uon1w(Pc##C>E&)vQEAp;2Ix?fYvH{MdYl|RrWL>`;knV=B`QDDb-0!O!RVpn{g)<@acE*>iM13q4IMCrEZ6cbJoXJ_A`&Id%xPSY=Hwx#`@Ec^w$!^(DP5}EJP^FoT&Yww6UpPhdSXm8=I5p;m!tN%&uV&2ff~efq^}i4cR56z!eofP*MptSL8U6#qU+jqT!%8OvJI1m>pvO`dAkI7jvw=vaBbF#OxG+>F~))3Byt-3|vN9k^Le5{o!|$4gh`IoAVBq4V~L39jb*pxdEurc$D!P)Z8-)S`=s!SiM88Eu*%Q>6A`oWEK8lKbP1$glirOmHg`n36RD9cdRTea&joCu>eJjZA%)#tOd&=SS{1d_8lR9ZjzRbC4uielmiPUsM|w<ZH~qGO$cm7=|jUr1H(rCp!${uFy*LFVAeFQm7yu$lcDSk_46S;pxvc)0FxwnOw3f*Yrxk;SO1OPlK$`4sa<EmT%b=|3Sn|{w*O0tc$MlX4%VYeBEJ^M{fgQarl*F0oXLF<FJ}9RfPMrF>+@H4T$b-)FxtT2+9!Apc{&Vk$E#0wcQ3%4Z?)J!{WTlkTTPXo^c;(v%aertn7798Fyy_&E~WY8P#1pf!c&$%v_=72@JgEE+y5R?fivyHDu?X$8`2Z%91ngI&ktxAb_L)vD)30K!sK<kSuV38MBC2bi(Ux3Oa#3mWwJp(G%i}FVvNAF7*P@1^ehIsZjn<!6%8>kV(L$is^=eS1~OugKfaeSHsFe3VH<vd8dSyvA);p_44&HdIav&tvBl4w(2M^%8AB%BOdJI~jtOh9;JHcqRWOq`R!TLLLt(&tUYBDmE6aQC!T1c<{oLFisgUPV?h5NH7UwtM@g*)!G9Yo`bVaDmE;~mCMP^;ce{_uW^j+Y@v2R9$bjkm`+c@8>u*dcwOy`F{JsDwu(ix(LY<aMdO@|m8&MsQ9>7K6~Fyr~Z@-4K~O<mUq*|`&%Ru{po5g<EyUv}d#tATwhR#N{fE&8vf%n_K?PZM97M&P_g4$Lo9s82eG$;<)PFV_;aDxL~eXs&r8Rv6rA>n1vxBoGzc#lw3sNQiK09C>P?cYPNYRUI7)0)Z8S(IGzuG3PGU4vr4A<3%_x?ccgUeNW*SWq{H|;t16GV;v;{|J5cbQa^ne()ZTo`#33ZR4Pyv{ju{Lt_e90>}+Qk$XO2_+K6IYSJf2h?11=1u+b7ywnE8f)8&V#4F9TrrItx@RtGDrO0IV!rplx>0>hxw$RxozTa|GVCqZ!m#myH$L5HZ1;_(t0a^(THP7Dqvd~8WvyL_&iuBDibsBv3^6F&WVaTOiJ$Z_618N{TWV#7>Z{68H}8lZGfZf9+ttec#0WdWafA}f_bJMNRMD?5er2XP$Vz|fEF{b2y}ngLaJSSj0eR8*`F+43%B;k)7hU^>L{8-Rew7jW-<i{2fpPN*y4Tv^wON!^0!1Y#E?FT7vV8UPRj4nG2CBul-3_tPOigid3X;FgdE@I|A)6n!?B5)J`s9SU7lM}AKheFvpgip>%l<$k^#H8XiTH{dIifbPO>ch?C3;9tg%X`Ro2iRSpH7#GVXW-+R}lvBwWe_*RGy63#R{;2P>^T*cl=5lP@@7FFLpFg6-utlBu3dAt;7#YN^{xM-bZc!rN7z--cNJyHm#|C7w1)IlgtjAC@iYy^B<G;TusswV$OuNTweR^afZ`=~(aUY<XP6EJ}CW^Rj7`tHoR(IK?n_hcG<*${V89}vI$af@sOYNJ8vVfrm%*!tIAN=e+PCT%&H%<>=g*=SW@c2(B&_T;aatB8t>N~^z_Fm~);KOPMTMiJzFH+?K_RM3*6>|1hTjR7CYnjszxQB#Omr(Sah^z?mb#5d(^ckuSNl;N+-PJNV@kg7mS40&*ZD!Z;O@mgrVvXOpw~Ct7@&5`h+ImH&2m^H~#5tyW_SG7GBJ^AJu_MZfPFRXj%+6qLf-~H*W^MtyBFRY>sV)^tpr%G3O}-F;f#?|)+MhO(q#+t{;`TM|Ov0{YjCNr+@6UXq+1Uo0|4lef9)JKRoLis~jD@)D?@<yM#o042#_oJIy^c)l^k&>e?<<vatoQe77{ah|?9`SnZY%(bK)!{ctqBAV2bZX&=@a$i(QZKC$L%f)zx7I6Vu)l*rjpLz;a)#5E2WE?K*LQB{qcjIalMKbin4R$t_Fl)ok@A6tF?haWOhd}=T(nExS1v9mF0(dv}5pJwC?6}w|yj9;J@K_o;Y3sLmUzuhyBlEwN&(F1wEV#Rhk(nLih%v&*LH8vfS1Of8aoBV<bY1V#mcBw^QuH&zG4qN@UYkCfbx%cbQ_!sK~K;QQw!UvwOUtN?`-56C^b>Bq?_LW_Csc9PNU53t42be`W6ar+MnM?PB<A>m!#L3XVUT-2S-sfPfGd#psZaqU}iK*a4fujyyE5<CZJ7Ns&H&DlvQQpqUtaJod|3em);X!tbLxdArRX2eal)Q`$Slus9RL=hS5Uwf))GIP+kZy1_u)LAv8BX~CuU^|F4+A9-La36vr2I7mb%k&6XfTHD$+^h%a0A`>)#t_F9?^llont`z<{O+aQ)G$>bN0xnFcV@3c}QFP_{$qC7<Xvr9{$EgSj?<Su_Q7u5bT2lD3Zs>)xkhva7mjk+80QoS>^J_&i<(~hZW+T^&!*j8b*_(m)yv*+DLZ3HXc}q8PaaPLZ?BKZ1+xJY>H%Kh!yL8JTkP)P6MDoKFO-Qr)za@RzHd09aQMF#RjP8JZJ)y!EiMl$vi~JIuvFU^DYE7tK^42B#0&{s%x`*QEmINHuG9Hv0@H)B#TIYa+h$-fk@j6n02{2=XL{l^M!Ri`R3@A;b8`o*7GUM$lb#9PSVGs>ej?h6K>j#8Jk!_8)s9CqSw56+O<tphVC4Z8$_P31Q6$j$&wgR+!x1OX4W7YB<T-hgXXe!ho-|_-fi({r-6BJSEqh*lE!dA`=7Q#WO!<pStI%d*(!XW?<Q4C2$0jd@frg?rLsVgf??px4rdLR9ur1ql^avB(Z;QXh=vkM8Ua_b&N6quxoAFu1CZ!5k#w`@ry>q*6Zy@1TKPJ28ohs0YqqFEyx5gKaqE)SsguPnrK7F+?*7m*7Yyp7@#esc>PTi~45?(}b4JxMdvSI~-jf%dA>GBn#t+4_AOA5}u|=aJ?d0u^ouPFHU(DFbv8Jbn!#@D5;6$siF8V|kzXdCyHo`gs>6bnNH#lVr9a1Bbw&wkND>F=7%CfoN+){mNAeFSr$gzxF9!_*5%fzp&gG9NdaFLmt0qnVCHRm-`HV!rH|fd6oZoDrj&vr{d<d)yh|d*bq`Zpbnd-Sj<Uh4c&`$uM0su(PVMb6*d)->?I!r0pxe3dpoG4QJ(tYlqC_DZI>+7=*%?QCR1X$sC1Er7??v5lRM69RE8Pk&NFH`8BwjfgR1Z%2J!A@8=|4>c+wguoTdyXju5uOxKRyoM!6{**9=mQ;C_Un?9kY*Jqd2%Lr$9TiaO_HU@Hi82V4q7Ws=#(@)Vw-q|HTnYI`+IG~tW6W>?CUgXT0%x0U+ZH{widu?lEawa-l`1^tq#d;g^vOrGlmyqQy`sE_^T(@Q5p*d5O>)7hkt;r%ez+AesS7R+X_J{^FVi7GOX26Z={ik5uqm?Ng5^^gOFBYrZ-`N*|Ge<Su<O_iy*U0_Qb%yJ3bp`@2et^b-b$6^jKQuMXBsMDckiyQlZ8$m@|Gm**spkpvBZRUpd{=N2Xa95Xb&o&_HPxm^ZN<b`grx{;4sI*j-GZGJbY^c6LYMi2M(ZqTAIZ^ktCW=bnflcTm+fZ`GMFw1W)z)MUE;TOOjmLI0=JC3+?j6~qGZbwj3%Z}pVgauM&g}0_iN-q%a7|iL0_ULcS%rBk;l(X;FrKC!r@#U-eRV4ER465Ni6-uU)xqE;b<IB}y4wE(8vZ;gwXj%QZrLA@gn$n;frgeN%p`KH1QuGQhvF&}m<C#Tq|;2jLLGgg{2xQPR;ZP9u0q7}(pwXC$M;P!W<v!)W6;zD_eU3eaU{T5Xw8_+oYMqFMAIk`p2H@2x6Dl1=g$r_6Cg}3J6Uh#@@n-hNozP}9DN`P8rYLBATq`U&}#Hd1{ww%e5<Ox1r<sz^tNQy+hbB728xI-2Cs9NRt2tu+L6N=Lrjwg<P0#OqR-t##pa;Q7o1zjqL0_eqfjKq#fQz!ALw~voyBhM_Shj&brBD2I1zLv@LAP!n-BnFrULj-ucdqrcJE|MFbl&!3;b9Ng=kwRSbJt^dOWHKeHt>-sX2MsIvzZoD2nSc-O5f%NCpF^AHsT{PE#}@K(yd*0=1#zrCdhc)P?lEkphwjew~Z;nBgGGIE(Sb^8{qstK-Sj-+zkoh&B8Pw;*alZr4J>ZAg`Myhrr#z3&anXrus_|J-ZYyeETn!$WP{eYOTnjHyo9SAhI*5JQW+KqA&$(P~S1*NxNIP~J<^fiL;jT8@)2>dgt<OUb`A0J0Ff8)v1J5dY2}+oR&8w)6-1@HaWz-RfmQcW(7V(6?)n6gWR%2sR6uF@TfFx9Bb*pS+}oi*mgal?*ndx42%M4)iUhCp5yKkwBSyR?tSo{QU^gjF*}h6a-^z<5Cf$0LVzsPrG*>3}P5V^C(mIf*Ln0D(lBZ4aGq~v?*>tE&w#af_Jx*J{&^4#<S70Ns)e1UmmH+`hYIT5Yz)76S#19o>4A$T_C8vnW(E)Pn6Z!>N`UaA-193usOu!JoMl92lIv!O_<!Zww&$Z3kWdeZY<87a^*xHxglG;+_U-O$|&e)?kJJmkjWGQsKXDywSi#&UmS+5`4^Kn1b<S9qdK}2hR9P<UF*cRQ$!=*(>9Z1keyP-Ra(VQqUBiD_L$!ZQV|+o5Kn}#!bKmYE=LrL`UpA9=)!9PBi2oBI|fnH5`C<Nc9%+srG}UZ6)-V+D}xXe2o{ypxL}3e++Q5N0#zYPm>2EL@E(Sx-^Fr)oIzzhL&NngjymD2{<>i~WowRRP5P+kIgja_qan0U4v3Nzy(NKvOsaU3G+6T^iuxw<I6kM8q{8>wlnq)$bZ3mP=Ydq*`4qr<8PSz6Kr{ReMEzGV+GvFgBFL5`F|GK0MqXeLX9FNi%;+%fyJ)Y1wv>6@-Xw|C)aIc)Vq3C6tg(w@%Eoft@eCy~w7BM6GYIao8t(W75Ga3e?YM9UUcJB~I1CYKP<s-d6@fE&Ey59F5Il7b^jbfDeQ*Wgn<N}%dCVI@y;g@@Or!15!YN(f3Pl^iZkF#2n_LuB8-Yz>4vs!_9;jP6?BuJ{F}A`dBi9K^x%L+xWx$2rlr~4hS!&|U-z)XG)1jur#J27Qqla=SZ$>((abaEC+~zvj?PC)X@siYOC;cQ7F&9s^@#T8cId$Mr{aVlorKl`mivZaIZJymmLt&iRB{4zqnlROa$c`eV3aljtX8bbtGmQ+(Nt~avT6Y%hmj`nm%7TZ_{;tz{9NMo~Be3U~$&xWzRq6&)EgQSg-ci|~(mu)-Vq?I*jdq2iBW^ayeoO`sJJ<qxmO`sm3wLb%V5e_U^Ib%U*jV{jf696)csx^#gvG#S1t=H{Os)(XA%yf7l%lK>MEt65X}{$p)sE!ADRY5qM3Zu8@8UNf{Z4l%4r*Nm3K6fP8_o2JRDWMaktf3O{v-<cUs&eCeFHcJ72L75tLT$k3WE|E2ceObh;i~Kr4nwB8fzu|(XN#dnzOPwZP2+e+d|(11MyM}qqG==29ofJ$_MMf;|9lC-;43ACm4CFU<Cnp)b81jXtze|aukPUW;sHy37K!~o>U1ou?oE5eG`15tG_>}C7uHx-i)<X6cJ`^9Uf7z>I_3Web<|?{4b_Dxmo|6n;DjhZfP^%;v29+yIQbQEP}WH%ESb&>0<hXoH5O-o)U29IBS%lYo*rQ#VS&AJ+lSTr?!Lx#x`|e>NQ(8v<Z*TQSR=F_te6niX58tHU=*JwHsEFYb#9--cC%s=QKIi#3MY8r%Z~|{pUjmw;v+c6$XZIBG_uh`~+O84x^2Jfy=#_M4(b9z^YNBhUj*p>6jpS$w;HHoBm_ael(ahizKPd#FM7?SWacbDo!SJuVNOJ&&Ut&a%n*CI#F%cBH=cJo2xX!DiTk;kMf-`tm+F1?0DZi%0Y4l{($#m@;(}-*~PWFz5Sk^tIsu-2{c+ct#0ljf(<4duW&(YOh6NQ-Vu&8QHybmLui!xp4VHIR^dK^f0JeU1O5S})&;?xVV+m5P0!V=7s<by<+<~;QI_xr<g+wzw(Wag7s*_C&^ii^lVs~N+F?%J^gZnK!z>Gwxf4y5oWW<Z|AK&{8&iLu<;+|Bq0z!QjV}#)u;)J>J0#7U+g}Ai0UJiU=21P@dOsJliizeH)^e!o=cZsBkb%LpnnX-JiFiRGHiy5FaT%97^jfT9CraC~n2eWDw9{q8S{z5r57hwK-ydjLh`W%%!9%X22JRTqYuo{CQfO7L4hX)AyXnW}1&Hyz*oo|y=v<*9-~RlkO`cs|t^)ZL3^W;#Ad>+et#aHdmJ_y-0Q!D5_%}37CvRXFY?7#Xb)j~~)Ha4Z_3je;Qrn^(AoV@IczzI~*L%)gWLhe>UmxEe17(31SrFk}uMV*e=5iE~AEL=ikp#SKa2Hiq_KmIxlVbE+Cn%4zJHj3nOVkx79Os<pP-cq%9vCC56S4elBLu98VZ-JWVz;v@`39<BeH6iKRT+oK+PX+TRToi1>2r>o6RKwRA*Zich>2T)(;~B@II{8xdG?>8hUX2q_XsQsomEBUxi%`X*A`uBoaGtU2wNWUE!Q^PI=?HcrE6sqmXk~Xr8zF@`OM{ElPgLR6|7SWx|~fNB@4riGDB6`S6LaBQQEq7vwcekmXlT2IpE#REeGG_<V1zf4YAi1g*$=7hz#tE5+HS{@9&>j{|4`eI*@JjONQ^0QCi8mrDsuOEY2SprpGe*J~Udz)8q6=r7~D4b{~;Unhhc;g*H(7qvQrw^#7Mx>0e5~0T7m-%|?L<O*B<nM@ze=BIr+ccjBhid#Y~Yv!2(#Dy30uK3Ra8VXmXA=)ZTu6rIUUT=bPLoVMV(G^3Q%lu#RP!dUp8N<};xyGKV|U`{uH3Hz9-#4(QyDkW1}FcO|@@~ly8^iN3{q$F+fN{caHvn%2j=h*?u`FKe@M1u$3I}poBN-m0xTr}!zVc%Ny@E4QX{K-B+-BHbo-}x35sQwI?(&%uzY(>J<ttKvtHbjd+Kv`O;l?m(e?Td<#&2L5QG!tM6b`&5f%BEy#d1r@vpv|=2uv$#Cue{h-nO~hyht4*U8a+s6wQayr(U?7nQp1|j9&r@q5{0?nBrP^-AZYqXs)B$zD288juJ)!g=In~M%?a)IZhqTN6SD@Z;xAE1Td=(P8&gTc_;X=j)e}gAf`D6@o-HmNp!hvNL-14NcsU*{rGaC{hYd6W`R1sFWw8UU7bceLqku17RPJ6{0c>bV5tW7<2m$6BX_$3<Tbi7A0nfXx668W(byNp%Pl|O&f!!V@_do{}-N$qK89ja7AL3$A9P>F2C}yM_IB2n@%(;}wSjc!ox_K(E(K5g`!nc-{7V?pPS--^Txhw{82T$ISqkDcXc{t)+-$etj;Go!sDK=U%N_VUtq>O{koR{u@lK{&UB*-NKQFv4!)MCXh5)!p*_{7l<^E!{<T95R=0GK-yLbA>1!mbdlMFH&aY%!D@&W}57BHI*dMNFtOL4O<CdPM;O_<*CMRdAtJXCFm4et*iw4KE9id=!4&roLi3!BZN5Vf{?9VL=m&0R5gFG{lQY5EkF=kOX1Zl0?pmN2;Sjo?>eYK*U?L#F~^t^?<~4cV5=XqniRRK96d4P&jWjt%<RDi;tGOro|<DIgE9>Mx1Y*1ervVIr$XS<y%AOsLUr1SS+XK&LW8A>}4SAtrb$e-J=6lF64_Rp<(bymK=MI36=uc>Dw}(yc^1qhRPljX8H^2XM+Az;*(1YL1{zVkqED4Ug2`jb{isrr6XiY=52_RX?#!T@Havc_Cwa14mE?rH%@*-T^WNbm1tZey?0Ss5*{*`Z~A=l6W5DGdeDY8=i6dPtFru1WYz`~)Q2B7sJObdLI^b0u~y@m4Qb!-fi#{US*qwRdKkYIRp3yvHwlb!ZKUd-%KrInUKy)+YdZOfaaSYO8zaj8!l0+ORlI<}&3AC{fIDtzC)U^se{Q-tCY7c+a4zs~nE>Cr*xcX5z?E}j4i~c?jr|sq*JF&EcAT0j@{PZNGAQ0vv`1tgToV`LHL36m8HEMz(LMk(*b)Ktx|r90<DE}N?z5OEMU!GS(tKMeX5@3S{1CZ8DFpJ&Yy}BP`#jO#<Um7^m)8AA5K0CsdIHZ^q=#OF6@fFe`$L6VZ+}7<ceTaUiT5Msd=&9lEsh5j<LiTx)@W>snSJ2Ir^paYdTB`TXRU-1;r}32$M<Bl*}(4!8pmmSIM$TQW)a%+;<AoW+d^!C`celuDXr;nd*Z=2fn1i)XrL83FUEV%8_uIY`0xBEUE0@QF<7yu0m?tCSLM=!3L4H782qjr{JjYTyRpIND}>PgBX0=&U9CH=&fG9ZPpN!^?pma|NN1Rtm<q7AbdjWCKM4Gc8TRRA90U`<xf1%tgpZe%!qtjP7iCHq{1y2{ea>8pGzYJgi)w@;u^fYc03&UH>Kuti{y?bZdF|9qIgOsDVbW1h;1Tl%c+eu<@huSwx`q7m-THDg95-T2g0@R=uN)SnJM|Cai~rN`Lp?`9lAiUrFeqQ1T=E7U>n^pIaa(;QN+*&rua}84nJd+UMdxxD@%F%HQQN(-ICI^q)r5gK`l`H+@rxdNhY~PlX}A*_H5gUgx@)EytSPI(JfUWZE3!x&9aV!<@xeRnT1#C4REBS$kHD5@z9$eI(;-+;^c(<fO$b6ia=zSmZvl`>HLPuqomWVvfc}!$dm4KCvU-$bgnZ8lVTp&^3Mq*{1Bww5hyaCsbVTf64Xn(^4mYeXtLOD{H4YH&q!QDfUo?*4(qOZmt{S94fa`0|+TA?1C)?S38^+j@C|tpg)KbIkNkZZym9`Jm8k<3Z!}o+Woy_Lj<SlCMk<(hd`QG7-W8DDp&Ll3aD?;W{YOD%>2eYg)4xF{URFgq<&8lu0OoS(ve1W0Tsz|$&6AA*R>M}>Nt~<*kV(iw41;JvH5c<Ij@$pL-KYsHOI~Pc=^TFotKYL|`OADSUcU&cB_7f$PgH5dGP-^k;+XczgM@~mLaJH@lW4=o|FCe#RNlWK@odXY}W;wHai{)TJ%3h$_WVPa69wrI#>3hnBqwWoD&7W|~%v`W_IoQ-@AcF^h7$`FM>T%CkbTN{Lr`%g2IzX^)=b#2!nVmk(Z-#_5q3(zlfiDvd4XHG1R3t^h+9qK*oe{POpS$Zgo9d5&1)`a;0+Sdzo4^R0x1yQvGl8IW@j%r3T7flI?id~7;UApPs-0Z84#A;kA`IJn0CGTHxo1zLgg1=ZFueVals~1zwmeAvH3=cTPCdVwPv@x{#c=MBJbklo8#OsNctnlb%ZIDIlN5Pb77WWiszj2&^lRYGca^3Vb#x8R*n2p;nG+ep;mIXH7H;=+63^8qi4iVj0653LoX3jTYpqeH8FzX|JPRP`gc~cFTD6W8PnJ+%+xim?3U>z8+lI7J)Yy#W<8cU<^ZpwuXuO8`U#GWQc-2Z_eE+r3jFi<m9N>lxA}C|v#v!Ez_RuUjdtPJncdY|ox5U86o~LCp0upS=!0s&-({-UG-@WhNrpGiXUVD2X#-dQ6MgD*nrglqbVonlXS2~YjygOVcjR^Q`#Yi+gtQK#lUMdL%o=`>;$pweVGkVD^4>ZAm`n53dJ7VRCM}FFAm~&0X)alC3^mnatCKvew<?CrhJl7O0=2f`Y46=jRcTOst<FWK9&W@=LAM*FCAPtQi-XCh{DHUGb_jr<IfWm!=_*pLn@|?Yf*7RiF3mmiy!l%~!dx1;)B5L*V<C{#DrHAkg@rXnqCT_=h0koq5HeA~mYO~~&iH-Y&zu~ZUe{sM6L7Nsxyv*$zh(-!QFh+1l&|ntsibJham9At~8S&xtN$@7gpPU1sbb2BH$Fl}CLEmU)WV{c!yuHBIO2|hqdef~l@J@<SPr-7Aqi9e>UQy3HM5&Z4@sgz0eFxqRUJ3xl8WAkZj^0stU9&hKpG?3xMHU}kpq=6FE>&aq!t77-zq+juYvk&xPu|0410CE+q`ksb?lV?t&I9}}kb5z;R-{pkfp#DHJGfLXt^yt!dY4enDxx{r4uQ)b!f;$s!sjmvLNVpU6e{qe`4KdIX3fh_>(k$2<qeWsWtf0$Kl(QYepL5S-(j>=aw{D&x2Dn8ntI^_Q=T9&;8|Q@Y1snY9J15W<qUvYiYQ}xj0x~g7HWmv4^1h*p90j|U!PGi1Z*vnyguWHYS<EicxwmmPxDB*WpSdHixXPppV~*PvimGI+&4>&VMGGo4ZOwhe3<Z&6Q$C(*M=gXQ9xlwHy%inHG}XFw6WYNI>R@_P>Ed}xcf`tX1))#GO6%}e&BXPF?`<`YVLl=D-|L8S-AEa({gAeMP#@TDw8ELI4WrXvMFcvS%Rk>OHN&b8SN%BkxF}hE^wMK58po<rM?{unKf>Ev*%EJ{W%!Vdru3XR3%~~AWcbF_JI#gH_s3G0aSo~k`CG+>&TIehk=Wl5*-L6eJ)JDJ~h3Lfl40oDYiA<lY)Q8?M{FPtVfX3$)&H8MWzgIl`;VJrv<<v@cld4V`UQqTNTB^&+h#{^t(OBOoV&5u~KTmvW7=kL1O0I-7wW!#g`r<(R1?8eW+@3+;7)-Ced+H?4s$I35X4GJHeKQnGI$!`$vA!6p(x_<!sryvBeYRpNRgOU%lEeuIuIT)dKo?gO69GNmo|~T_gw}St}wX3VwJxHoJIjNpQOs+Gn;h5sbQ0>e`GE1u}nGiSaf}zgf~r_TgDp`-#xAFOQ|}MA_5c^Mz$`4%VNL!ux?QLEya5NEh?L0CET)&(uZA!oK2Wai@U-@~rr?>QR@~w}e}01HhJrq|s1~T9~VXJ}k)bl3q<w5cca_%c^};@eB$)xA`3SoP@L-iI|T28bL|0Npq(mkB|oF@BlAD>linoza&_1T(Gbm$v(8|zC;9g+a!IS1{D}H!o)$XDqL+t;*0lNY0Oz~km%+OFIneab|LXL=r$G4dZ(zl(+I(2i=FH~yjTnjF$(gkq;(0sVN81N{;xMg80=eX1`kGluH+*Ysfi-c{EqvAcs9m4ji}k7PC2Ron+Ji`BEeq^Z+f_t2R3H`&`v_C(4je@A7Gu+{L`8z+wfK*L+*bcG?|NSpnxT*`ah3V;-lP0kT3Z^xrd-~YW&(i*?mJt;#vOqqldj=-cTK5Q~&9b(Le>|tSa!P>S>{|q0o(1)#J!WesPv5)DyiBY!eeB05sJyrX_a>m|}-*up|Xy<u0{2&`=iz>Di{Ae|T+BK%7tHn}_{y$_P^yWj%dEOu%nJRH4cc2T~t$F!vZ2EmfgLIF-WF+mkvagyG)}CTUB&L#GpK^mcxY=Z(M<<0O?w8n$QdR<0FM7I^p2>f>0`AZEcq2(Ka8Ap?{B_>^o5{ew)y3;=&h69En8o=4MO*}*hk!Z?Eir-BoP3}t&dl-PelxiD0<E+^!J(5Z4lO@-Lhi8FlQgTQAFNt`>=kn!|Li8^G_?R-9=%+$kJLVrXsYWjOp9MaHbY$8kXS!s(5P-`Ob`oZVMNfZ*O>h$(y|6fSO4DN59OtAL9)RP>sd$F;ashNt@msItnc9qOcLS_lXE9b5td0K*C<^Q5W1FFcvKf@~x)jqLz0;ysGM-!L5QNd2qzN&EIS-QHib(!J|61MvYSmK}SBFra2lWd(tO~aD~A=3!xqWx*Lh3eF#9W*Z-XoiDy#xcG|osn`Nzh}wj%|r{&W<lk<T+f{Y`l}k<Ocg>3H*LaMzKG+e+lXcN8(lVBjhmg1q_s(*p3|^}XiczfH9)Kk1Aa=Bi08L|5{EiYi8WmYRJhtO`Om=zUg<=Jg!}GU&7r<lI}!0%vwkW)D+ehTvv9n^t2^BZs{2!hRbH9oO9RW`-*9i~Ms+=CE1n7Rzr61uXo^SbApj`QFLjv)a};cHlYgfCc?7A#_xWqqs!vXa+2@*~BEI`iRz9TSXd&uU6y(N-31$wQ3gXW`s%u|{B0dhX`Ed`+aSkhiGL&>>*k9My^=KwETm`h?5Z)R<Hb_S~l>dY;a@GX{jWS89p#?X2zQ)4Ux0a8{jhX!a3Qx4xR&PN4NXlO{wMLgdSQsAx9$V0I%cJ^Mhu0q^A338onSdbo#j78m_O;s;!XaIbLBgU>{H&>EU#=r#F0RmG%J8|WQoFU#N)qTnIW?*GY=hx5Sl9HAht0#s8%Bl`BGC_=Zj&gNX|^G=xNd;0x!&lfhtE5EfUX@Fg2s@Tnp_y)W>2<P2y&G&-<2AHzk?%G$<7(c46c0_(@G;P%m$Iw%g$&^Vu-9Dcrbo#*9m+4X@E4+P6pA7h*0q%7UOADbd`FDngP1Rw1Dh%0sGJ=-BI}S%~@3fgiFt!l<e!pr5>}Re)rA_DQ1{G|K69g`J;pd2l9$X;182=p)MSuirK(PTUar#5zKWB17Vm{b!|e(K1~Nr8{XM3j*M}mul-+8PX3}rG&;Y!sXEE&Ep)Id403l8Abc%HOiIZ1)kcY9O)c!P#QI2QYTJ6$oA!0M#-+ZsYa6hPvAVNnON?bZ{p!*{a%l4Cq*Rw!Zw<xloSIq}iW3ZywHD}-$f?`^7jHt$;Ia0}y$1TJYXG``3>o#6-J<01_pZk(_0Gi6dMk~i={&&dy7A)Ia)lx^u^WTdCZWZQaD;}JWY^y3g|wTHZRG)lIJQ2t7fuv}Z;{6$j!aK-#8FIWLMJU7_Qr@KfB5Re(Y=nLIEsA1$FU|kmmE{r2selK1o*!8-xtuuLgX0;Fv-9Bt{KA-*zX2#;Z+nGK-)1$?%)1A28kTNhkl1aMpQHJF${8gQ8CEYi}xVrXLh+lAcBE+o&Ycy2JVGf8KmVF6A5Th76265_)VVI$)6SzAtSL%ge>E70g-=%Mo~q*x9t)kz4)Q9OO`}PrjJBOTfZzw;YO+jS*ZC_me2%3?n%8OV@ymE_Ug3B%bySPg1o3x?2_|~Jfj=)`qFCHGNPVN%KqE$zqGk(i1B2Qz7NA7#d}hSPh3l$nXL6q$wBr37f3yo9=(}C3#Xy%p=Y&0#<gHAoZBFq24`2mpC?^m$fd48?mxo}GhONa)S+1aS0MP}9rns{X;1UK>T@7Ri`7^8b4#9Jnn#jRV4KI}IkL6bC($Z{h}xERsQieyYdzWqd35?a&H;^UIeBR(hSY|xGaB{e-@ivKTf&2Tu<blzMVfBe=Vi1+uES1`Ra+dQta`mpx#-96ILrwZax<@(75nLfYuP713s%w=zbtxafnhc#@xTk;SGKu$Xv|w!t`RKoNsAN?3QUMfjK%LARdgyRJBs4u2#LFJw5n24wXfoyPvyOYc3vlAeJ}4PfM>H&A=YH_<YMCx$I^9=I)1H7uBtg4k0x!jcma1I->4ng=v+A$$Ja*p)+?@-^@9_);SW_z;mMsOt(_wWzMY7@cLHO>#Y^7y>Zq*C-~5vtSw9LxK8cu@(G0PdiHh7pf-951Ka*#x!Z#)P7HX%^L$5+jq87_ID!uT<X5?7F^+8C@WUn?ai)ZfdRNihm#ah4=C^b1imUKC_ZZD=8wz7k@E>MS`)4?uLZ%i$Fj6TWV2grP1%dsLiA|*ctM`U4ESM1tPpR!X`_RM?#eiPaD1;tUWa2b~b_z2s38z0}ehOxmL;)&--u3SQ{q|{@r6y%`NL8n$ZJq9F&*um{NeG-5ubCo<<2a+>8uC1+imlTOEnbaO%y#5-lDFP9hayedpfVR}hhF9L3M$|3Kh`44=XYVXElkp}Orr+TWdEbyI?6_7^rVi9fin%H^6P|JBVUo6c)Z8lV%U9Qwr4Lv`N(`RH7t@k?`6O#D5x;vmPbn9YK7MM#eF=j5_*~F-iVm=7<5;22=G;Y25~N%nBo~;X-R0_L2g-(ry0+^m|D9ML5xo|$LKr~SJnYK}o~@6;3P;eCv03GA#j-Z6CX;ELm<eg3OlMq8-1$c)m|7b0*(>q$b!^=xTp5Pc!ctAK6U&|<X`?cb)!50|+IesLqAMC~9#>57=BP`ly510%wuvJC@$aK()Z#-_p^DDZu@hzQ)eBC?UhAJ0K6#>8Bqn4hB=@a0GCia}b9NllFf<fB5lXSm_QNC3fr9#og!wQad{D;>&#2+x1?$zYn0aAN{Upc68qWD8c~920FOlT)nfm<)>1v3fA^jNYtR!hGBYJT=I#o`bK2n)d2=#XKQxHkx3??OIhYt{P_i+XtD((~Nnpc9p9zK)2oRBZq$q;=1K_?3`m4$O1pf^dFUsBd_B~>6AzGilQuT!~j?r8yl4P7zC5o>5R^EknvY-`kAU2gt!99_tDwSDETQl<*X>nT#=P*oTHgBtG|yS1>_r~zWHP$DXPC8CbI^1dHd-U|g~ePss#VzQV1Jpu~Lz0~YyiIi$HFKjFjW*1^tFail?<x-K(Yd72ct`~z_j=J;osdvj^x4fWB8lT22F<<G)0<HWXZWg>tjod9y6{j5nni=d}TNZK?X`UHoLFwW@|0+iAa6Nr#N4nL=+C}J$EiMhr3FfpF)>;Xi+!PFkgC}al>kSiG07LJtE_(HQg+(Z#w^L-2l*Y=XOaY@(*gA)58LgiidK#oxkB$0@_ZMWKR^|}OF#t|30Ey1kZP2U%#94!;8X%ApjWkY?W0yMJ006^C8Awve9|}AP_8wDPyJte#eOe(^5;~*m=?`$5G~F?xK#swZ>dmmni$OB!v?y(Q=9rWQ*(yj`2#a5;wATI}rMZ_e9)>QuErvt|H6Du*Y&elX=T9cEKD~4s7Lb?9LhuxBYriH)%41D7AD?W;y-Ai)f?lP<5EP}XGsy~G+1Q>CfWgn<*BuQ8*HLqB<w6ko<Wo{SP^+y#7T1B_hw)`VK!OS%ah~gTF%1nhZYtdyG52uk)dMfrn2i3y(uUrDPX@OUpPh%AjPS8QCAyg1CJ|v5KKpxJWMME(X3k?Lhp!2+!+nGTE6Te_nWR_CsqQJProUiTa&21VxGsFA*zh^zUy~XimS@^(i{Dg1hVi=zge3P}P$m^mek88%QVYtG{ZUrnxH6f<D3A9Ljq#yZu%tP~$5D~T2rro?ZSXlHW!8}YI~v^o9$pJ=?pW}-NU_@NsL^n4ox$-MXrJ+c4Rbaq`+${L)h4$BBhZsbatBY{H!V&S59IFi`k4t({!BRqMB!{$-I9z(do~__Yb%G_VSB%A(cktEFA#l+&YPJOg7IY`|50=VCc<@v<~KI7qo39cSq7=AL<**}u(syZhqkc`O-kx<lYmAOFD-nGu#PUiAK52AVwMQX+7SpBt65@{h8BH7oRo`H(0X^e)9USZwq`zT)?VHh!Bu1MxX4Pg$~%jZGJ%w`WqfEAdkWty)&_IufT_BG0^B)cyWZ8v(IDkqHaRvy2q2@pFr6_ZdqRtxCltCU?Vs2ccntm6OapurGEp-}5sv{tPp(k7XXXJ?|H8+RRyi7uG{wwrXNsey%vv{JWk;?5(7Gn(hv_|zOD2?ucCs`>dcy_K&7ujk|Ety|hg#tk;llhrG?v?_mrNbDp(6GdCOiZ_|5$^;>yq3{y!227I2Zn8WR@<lc|({0?G-U!6Wl)_$X<Km(?n3)cF^)XE4hwY!(KFizbQoTeM-Ii8YR1F+~LQFK+>JYW0I#XRd-3fcgk`gm_XT0Zon$aar=8l3*B5{EFj3%UV_yeqcBsk5*1#_{+nerbtH3NVJ3El^p!Jv0ma4@fE^p3F)07tpO-JKGg8y^9RZTl)owI;&7l+Ysd_5%*h>b8Z!3;WXobIGsNY8B;6SWIJMK%X4+}^JAaQKK!pEfoP%#&&6=9<Zc|+EF3+Wr96zU{nD|P!sU-o}ak5&A5BzLo(3c?n&xMQ{ZH>IGyeIcT#_<@B4v5CFF?(72T_Pmfy_Ps*@k$*@D_j1sOc8y9Z2Uv!5G36$lhZVK%U~x30=30Lfkxtsdw6nLAtgN*7EiQ|6Zq~>3vyqc!=cjS5LilJ;@?!=4B3a6Pqxyy_dr*S9(zjl}s}_iW?})fS^-?CR+4CH87>;xw_TL7+rMp?rr6hWn-L$oOahNbKT(3K0ae7?cVCkFr9<}(5p7)D9P|!<O4bQ$Libo2X4BpaKBJ@~HETY!nzHn5-!P6k{HN9`!c_IZcz1!dNc@PPdfG#2rr`w(SEeDO5@5x^0i@?Qj27)=wO<^{yvmNM|PMj<5=pVY_veAYmfI3npH-HkU=eO9U5=3J`!?^w=@e3#W8b1mUH!NqsH8o5K2Q<zs;#n(y=;kUv0W^r5yXIAf8BdC0i9eMdp?;a5gN2)E9e0OQ=rG@c8?f5_aR_ecHbwkH8DL|LI#QId+2)W|u)ohu*MZl@z?V)1mnRXrDntdTD^s$%gN0Ve_PwSc3st*Mb(2#!^|SguRCI)%B(?UP+X&e$zD8F000Lrtvs>5jp(~;~4025d=3g$HYS-+6^5gMWZqr)}q7yJPHu1<8%&tGB4z+Ju;}9s8uL)Dy0v;aQ)-=bX9B3>iWPO5yT%X4vjwEG7Pwc<EuAX^oDjODZ0zuU|J^<<2LDuu9$`~a8w3e8cQbk<C%tJPsH_l@wdmm<yN#5@50I@TZK^;P;*tid7UM^+0pH|sNwVib%kvT@Dmz0+(`%li}@XapO>*p83Zun9X?wr7icy_7?wPIpM)(;K&$#TOT_$}Ilm+~tl<(P?_=E}|*oq`b9l3Ioh9jD^r<ePFr*hRWt>N5S&QFU2Q2+rs{J%0f@P8<$0#tiGt0B^q>tbxDWq0U#3_j^naJvvrrmM5dJwZ>gd6~q_VXu<kbTBwhn2mT!q%~!w{!p3fAcujRG#5k+t1TVpw9#s)BfiC}6d=N|hz~2kcdn|d0mA)R$d&2$jlyLk|uY67zM_pDxf}{_gvpkQ!2ObUWfxPEHi;!3lNv)4N!Ql2YJp{)kb+bz?EE}+>vB^OlX&S2rI;_FqCxGhtQ?jvHp)In>6~DF}o;$j05eA~<9lCx*o{t9n#Oc6Cc&13%pbda>?a!QLkXFTd?6mJdcK4YPf(Fw+8`|%#NTy2oMe9gVXUWSp+oING<tGa^Nhq#5r$^_kF)iL@3$%ak^;zSCQYG9XoXO7(X(X_qLjYG|!G!Tz&M5B8B0rC;*Z5JZW7wIk!7}ND7VPEOlA@;HmofrGy&dWzGpYvyT&s3cYZ{r=-hZD${)OCa)DjJfd|?9S7<8+ERAkQp)5(L&xrEOl1@_m9TP2wpu>==B{4h+h;GQC_z)2Ggg$_sko!IsmaR|tr=U6=7Z7c4p-I3l${+$uDAc5W`_jj~e_2I0MV~svv`TBd<wu2o_u#TO>?ZDJqtYmjZ1{&;aaDr9z);N7z4Cscisn~*EtZQ3Xl|1Cig@P2jS(kWVw5NvyNr?$U_Ib_pI)S*@++w)7gjcaZQq4K_FlRtsLte17Xx8|%Ubx`7{YdcwoXK6m?GkEs?bBOGSneyq_4@r>=GV}cmU(?*8;dMQPOwchTl24b_&$z)z%WSmtZZldaxwHtCrHXx^n))BDI6~?_R1SN1@-}a8>>REe;rjb%2pEHwv_agADbm-scop^3+MS#t}%fNaIjjh&fI&Y!99DLhv>?{xP?ayXpBn0C)HF2z6PpGWoFo{>v;oh5g@MzdWdCN#;^HJE0LT@f|mQ3X&E16lJUd`j$9Y5^5|u>3Jb`uZHbF?!QpCAZzab*MOQz#uYFiZJxsZ4Qn-tocONXBs3L-E=cx*=U5>||NJt!}w_!%HAQ%SoAQuW)D7|?k>|y(T$8e4sQ8}5sbW_EmQC;2CecPcngd~Dy;%&9pl(01s@1gjDk{;*OBO_$-Qeipk*4pJRL|gLzf+CBQ#qc4*hYChgE<M^SIP4nO%+63E80~Rr?1!Y_qywuceNYy?_~J~jz!j?GT+$ppKcKX20eEMMbg~Rg#Xwo38Z4SCu%GypIE$@ptl&qMLAF0oRbK)@zy*Uj?68X@BBsJQ&zS<clBQcNdE9=BgH7e<ngv#BMzE-KIw9fR%;$c8?7X-%i&EwpIrA=decskvLB|yJZq*iX;NU@VKeAm%L_@v0o@BP$Bh4u0%SR)PAM63|cnO2Z>N_x#`cyZ66!po#GBG|95nY)D;&$GNQDx|R7nFWM0*D3P$qyrlUbL0O2*^1FpcA8ttAai38%?6ZH;)Niu<rPtr0=k)pFZ-(__f%q?!<13(GxAFL~0DAojb^R`O<8%2q{8<Dn4e=C?l$|7EdG}NB00jy_5h}>?h1z=`H=HY)s&}G-;h3u*W!KG$?1|wgtbnAo~m~fS=^oH^1^g>E3}>JvpvY6`>?RaVYW?$$T+8@0_B^N3d$$O@NQl#R9?e?)T0da^jM;hOIzYH{j4YP%qRZJ;+m-Kl9@W7+pYcF%A7Fh76al(s%jn<M*x2$5m-YrOClXK(i4=XCQ#$nSA|2+senSms3R6z&t+90pzy;+E6447mz1u1HY^Aqpho|9LbfNcFIeTbFZHho&cNxm;iRVcjk;nuFcMn3Kre^5&HeA(mTo2w1(k^%G;80rM{k91<m!wGzc53in{2rLv5aVTK`t2ntRxKzyoLUqm-xz7gt@}98?BXP#_p9j~EqsY866fi8XbQ>Yav?wxHb1@9T9+FpMbIbA6bsgm~jSIF-hRjUkWkwm4QPh+QaykCzP&3R>`+)EldsKVC@(&T><`X3ktfy3Gp^G%R5x-5_73qFOycbF`vD&@a3qOULd^v?9-RI5Nk-Li0`4OE~0d%S!KNQ)$zbd`AiIZe_#d>HU^J{#NAa2n5h9g;muTm_HaWI5^6PNmN(4Ds$gm(Fk3m%E2@-b4(p%+=e@3lpJQCH!ilyD9-pltmvlePb?3@qsFv`$uzXz>myf+6&-<wu|XA1P$+Qm#;V})jLlI4BoQSWd9S}2E3#RhY(1}&6?r-$oVr(dGFR(QE0I%<km_LV;IYnhtKv|Z;UuglO2qM3N#@VU)jIRWRLqMEXG4ngQ?%-&Y@1db(<9%lbE0QDh_N?_i(`jqXsTRZPjK$+HRL$6znjteqg;2JilU&UwhMiZOzD|t5(vuHDfWEAg&J6`P<Y{T!<U}ir!LDub0b5&!@yyts-s7rqp|(Rs^JC<%;4ZyE{k6h>Z?T2F7ErP5{{c*h8hT{m!Ws6r>GLVN(Vs~oyZKM^e%Rpv<Rn0lPS7TAO~Xf6OWR<s#rA~q&N9lR@07^Ql&+P?nWN7Q&^`9wJxHVIko$kY0Qk%?VB<2bVs|MUB**KJwMZ)%jY;=%UbHUyA5;AifBn>hU_<rrM=Qo0f_^sB-L+o1w;Y`gW>=P2%-wZ;jnDlO9CJ})W8Up4wnRuLkWR#FlYvZ1wa5802IJLREoq9l7Rrnp`LL7emGeZ9!QPt^LMf2$)Rb!;g-N3)P$$XJ~H{)9ds%f=bJ~D5ej<45;R&yMbP<x$Sb%YY-n@PuTgMpqDAY)*;B`qLaKzC-x7wiM_c_*hDW_rEM=x!q%;CrG6909x-3oiFldNpU|3p`ny955=ne%&2`!X_O}rJ0CEa(vdH1Mw-{p`Iq_dbG<E)}&9zK4+q20FE`c5}+Y98cA-i!B2w6s!U%Wt`0$I0F@I!$oshjB1+SuIuiUcx7Op-9HS(6w2WGe1b1SEPn((xn_h6t+zFS*>ki<X{+no8Z}E|0LYf273ug+{tKF`NVTm(T{WZY+_N&mcQp&^Mf<HsAZl~rdGR{0k<uI%{W+jRjnV7GfQel4-<X#2>tLMXB=O8$);&95oT3rbFNDL%D@Ej#5l4;)^iSFu{uRta9ldMTuU<|f$w?rlrNvd-2fTDfpqn_9vQv(pb{|L)MKCnzLxZyQR42bfl_;E<sC7sB@hG=U^$vCuZEQQX4;8m*yw+fRg2wlH}mU@I1@-x{s)cH-@%T>*j40tc!PJ<Y)C<)M6!qM>{wVnb7X~##aCl4w}_0b?j}|fUtC*UK~sQaWQh9Uv+i-CGC&CLcLt=F9~Un9xwiG_qfLcq%~FFGW4~Tm4YvbvS+U}#<wIDv;C)k$<1AQG>GRvaPi8}c)EKu!+{2ZNC<o61gf{@nFXn*JMFN<&kbo?D*of53qTgoBC=tf>k%)6r7BHmizsCtnZ|4#c972rGI(4fWT6Aj(RLruM3jfxPKqV2wEjCQyB796Rk<f+N|Lk8E9r*z_GiFh-ViZn*5o=x2$A8!n=JdgkR@>!0<QMs)ilPPr2A1^UmY4nFcOIZPa{!`*T$!#>ExnaC9^P109v4jnQTN(Ci)U=cJ8~A>Zv?1E85&J(fwAc-eT%15-u9q%(Ww5qQDoo+q&5gu?~t}cWlEr2PZZC;D8U8eVB8o`m75yKyYm-^E6<rEWJ?B$T5+F91<^CV>+$uLk2CuwQCxSt3Zy}T8;8dt=QU_^ib%s7{nZ1RqOU0hId&k}h8zaX$WYZL8z_XP%RrX&6(E|A^*@9FoYF!}y)tBDHN!$T02fRX;LKcn%}ZnWZb~uHOEIs{JWHFBF-?~5C?<=@zB?U6l6n~dUjW&%;<*DUjR;5G)2kv8gW#{)-vyAOvcsV`6IS!Yqrw$yeYFWOx>sXX1%W?;ekGf^!zTJwsB|d}Qyko-s#eC}AwV9D%j69eN%fJ(c%J)pZ2uf_<$pq%)~~nmK>a8kuRv0*RG)<cX@vxtEXb2l0BKR>jy+yZ&k&ZX&vo)~_%>chOgiSK_9Q0+fq>|!Q0@+XectAlc2{i}eNc`aaI(h>OjXOwi7x^qCm)o<#{VieR(^Kbok+N`8_(t?$E3JeOWy`FFTuKjX^bLrmrwSPpfwF>!epIfh2HLFJgX2yRn(<hH~%CiorCb^C7eMvCC@QxDqXJbH-^u#Q3c|QMCUOR#(ju)&J~Wxr~HzxlLll|zn?@Cw748%V}h9M3YM-L>OM1AQEx$8h@~M7>$kcA8Ts@|<g3_1ssX7LB0h+dbAL74a5pEqRzk^DTeq;~HH_X@?9doZyqlT8J-Q`?cmoGpEdrGf?EEZ_vczCqiO9-aI_)mHRp*a7P829w@G>Y>O<-Hr`La<g*^@hm#7$>LQrTd{AQt2O1=+^y?BtGPHQ&Nu_|uil$q~aPJ|lHN>5nNfHO}c1v*}m^_~CjOZQrpBR$9Y3f9X^MipgAOa^g;4B@o*wd&bC53NYmdUZzF1Xckh|+d`{MhyUGn7!7rt4Sh&ro3Jvz?K8scZO|`nF^4M80gI$3!N8c3KatM9aX+>CNbsIzSM60}*Wt>$32Qu>`Vqz%SV1$`fXyPfL1%{S?JMFmF8KSm7(jUmuOaLx<@g}zTN3CG{1Rx$1oV;lMl{R9Zm&!@qc1i&m~S%~MSho+i}3eNaxz|KpW(D;VHyob+s#dd!>w$SCgfEWA`roxK(oeictXWe%ekQV96cC_n$_K8APiblvDj{MY=&TBl{mz;G6Jh)zt+D<6P(uMb&I4ytE~H~isC`>+cBmiZE`3mlBGy9Qbh0Mhz4|PAO6MkoGt<L0oCIx$E^e+o_4Q5wfWoa720k_xC0~4bFCkKP^gLk9ACvzn?EOT<&V+@0v_`?hE1Nd?}Iwxtk%w|WQ`n<7$2x3>H<*Qdg*!YAO8j(yk(dW)jX=1v@6ctJt8HthWLHPsv=wZZMw7k%50Z|qDd<$dOH24V`GHMWy9TYH<7mS2t%i(P?sP42tX_Nr4O*x<3H0mZ*aZ{9|w3E%_8Du=&`tcO00X`S<>#fxrMThR5aE_RJb3*V--mL<w|P?ecaFas5;A#Js8aGj-zxNe@EnU_1pw6vtm+o1l@k2H-Dkpl;8|Xn!Zc^@@);|zAcs6c>)$Y(AfeFd&QA_72@%(NgqL?!qib(yave2V^b85mOg~qbPXbr${-93F1Lg_oZAJt+ymtjS!KB;27z_Lm5n3SlWd7`-~5hu#GEWdWhqRa*YWJt*RB+qg2qX=z~r&W0QL!}x>y$Fk?YTont(^>=$25+h|CkDu%N07m+Aw-Ou;wWGrKU$=?z01By~wdT*s=tPOu&1lMzmiiUj)hq|Sa=K^;Um<*nRCa_C;j`fA-ZHrT!dE$HTH`y-D06{n*4%UteJEp+-t?QD1Ek1^{OyafCmO*=><v+O00I!WZ84Sa?Vjy|KXD|-Q7z&i8|RhQ-+(WXDZ;|w;Y1Y6dbEqa(?7rExYb(m*>GU)tzfaeKtOZX_W$@ok!)0?ds-&qc7ZZdM{3oa`{2hZgCGBPD9-Pp1&>t*RuSkB9v%otU;4(T_3gE_<ou!HSyEH(&%wEF@*`{~brsc`_lrFQ;0{sBBQ;Mh>fdQ9&I9||AXMv7e0b#!8J`0G=lbj8{xK|8Hn7)fQo)qMNH0`-+>P9RyU&vkWJ$)3^@p}WJ;qeh!MIs{RlWD|(Y__grMvvUr<MOE^bBJ9@p9?aU@4Sh#n&+7tZkK+-D+-1&A^j0)<MN=X*ai?A?jmd$BTdvxRn|#&Ink#S@nui>E$lG?vQc8!Sn)?@ON<9^9R~E7hO$7!gn&DtH0F1C{CLIbB_J~VMP^b!P(qnWlB_m2zd-QkXaOZ1T8{ng7)lsu23^L~YVgi+n@5<Tu_zKIvt2_#|B-vXK->yk3n~(&`O0{GnxHIELT$_m^Z}A{PnQ$sd7Dx+1icuydw^}7ih!;NfZK~f3QV6`*vHAXRP9g7L$l@E1L<+c>Iy@+7h?h!p^YXxB_&@5nT^M?2B4lB_Ok*dGpYnp6mMe1yfM*A!_S&ukvJY_S_Q@uJT=VDm_@kTiQKwd5F0xU|z}nq<3C9nNZ@_o0qErS&)3##qckxGqh_Qf7U`A^()3x<>$}#)_hWEovj^oNc;s@OkPMA`*B%3vXpb1L_MaqBv^3#2S?)9@08&TwZ$uNhJ>T-`>rZmaDgyE$Nl~{*F84B`dJe78PxO?ZV-R4>YUnrABTQxdgeTiMz9PKAPN1Znz%!+aw!RBoY65Ll-$$QNW<A58bF7UN#qIC_)`O%7tC*=)*URnKdfsD#G%8RfIrc+IOpbbOy4;Ey2Jov_rQ%SCKn{>ZfRYTzkj3tIoVC9WDuTa_aj!@mB#CLzi#Ta^{(a7t%M~juqKugP1#u-F=*$5qR@c>_jp%B%WhbYhoZ~)@Hz~m$gx{64Zg`31Ut~-zb=GC4ZcibZQKkV?jK8J1nlARP$?6cPfTDKOmCB<CWJ#2}r)>^WQ0qapgOrjY#6?-IAT7|q)I84nfsg={;O!<qJVHi`;W8Cp$ig_0w&%v6aV5~8QBisX*Wf3VH6V7G@@3c{3V1}rFIEcyllnnblx_OtwVRY_P4EUX999(eNx6)JAQJz7mp6^i!tG!udOKTRJ&=PC61|k>GNj+a6OTWqP3GC@8FZ@t!AO@Mz<lL>s;GxlUBor6KG?p_tKtGNuy9G&CVXg7$pBgl;-Wr<3s}R1(p?@IxBI|R59*bD!q3F(-ZY{5(s9a-|FRyJf&IC-9jPsYn2@<<Yce<CFO$yXo(vGx7V9#|AqFD1PgmgK~Cpk5_L|uhsVVOtreNlN7SOY->7mMj`qF${<7j=UDSuCZI<7r3i*2PR6CNUECMK(4ZY9F0zS!S1Xi<XjJHZeh2nhw`ku{ch{D6A57hOo*#zX&V1yGL~T80LPa#~MWk0@J%MmgoS9vaA>vQPfL5Q-}{YW+?qRM!vc32#w)r&BtdSRlu-L)ObA)H}*thwk~#7J|#@P%Gy<EU0DM(8)vD@g2pYifSm8LQ56H33D}%o2+LhFH-Zp&w7cLM0Njl}$p<ob&@w`-m^_+YNstiy8)k?xuLjG^6QU6TXFb)lVW3FAuPX>k13@S|2eb>f+y1HR=3oi_WWaWECE>fC5Z1@LtgPKc)c89?p2zZB1)vwDx9YyffjxPG@2F?Pjef<L_@d90!jG4{#QwhS`3>hcuyAxlVxXlW6ikA~2e9o=5jEN9iBRZ+!=r5GP$pr-CS8`jKqwss9WlgO{yf!8_w>0!?;LH=X7!E^21a`edyvbChw}IAlrtTACijSZx(!^11(jc+Vt;m1Ajs}8&Bm{Qll;MT4e@4?YhwW&9i&uxtSu4mi=tP!V8kQYvN%<wwkUYr-S&w3?%d<^$s4d=eiwlkNQ*l9`=YH_)^bKS3&-aM5L`=OkD@5e1AyklsDW!N9*wo^*G(Mn)im~KQ!)T59rT#@v7j7v0ry)S+}5WI_{jwq)^A7V9I}Ivxn{@@!iJxmxi88rn2^OHrj!%*DDE+0L}5Hu$FkLLVI3bSHDs>kjs8pfvF-QbaKjc462C2q`)`i9m?$jkQp0t3F9J(iEgdS6wJEMk@iZOH@d7msIgm!w-o!Kf#dy~L$C>-~`sxbLEbS$vtajM}VGVSX@$}Z)6G|ozPqfX6=C`6MkGDUE;Am;N#y~9*hQ3G?Yab(Dx3dM-GART<gma0UrbQZdtrJe<{LDmRb*paC{Batf_O)G7y+enU@bPR}9+9V8NFTGtcxG%qzRH^qhN^(BO;TzZq~!2TFT0q8JYJnw<XWMG4w)#Hbt5!F*dzq4v|<kjS*s;+N;7kQ&jiFD!63YBhFJd4AI#qXy#(JO^vR@>BvceiL;OJv2X0`ahBkot^I3FnlXsun2on5iy|64cLzPvPRi_VoD&&c$qDN?rCO>6R?=IE=SXuiF0l?~X|DG-E<r~O`45JTGw7uot49b#ztb;9lgTolInRD3qlg~XFYp*AfZeBuyA4?`qfm#+`6-JO56ywoH^C)#AcDGe+dW7eTzAvt`fh}aah6$h1-g0krRp~ubU;^+rO*+%d877_PST5-3C~#-=Jq_u8+#3C`IbGKeks_^5N6g^eb6B73r0-mvbo$w((J&hw(sXlc_A6Rk*Tvw~x(C#rH>%+UHHmqS98{Go0iwVlxcj|w3RF+`PjVk`MlleI<E*HtTH|b?+=960SX#3gvM51@-&{_(xE<T{VKze6M-=^1bGIOP+y|Wke}#G#(yplJ1<t908jKVgl<Cbh)>7Rn71~Nus}vPB>O(TDNij2sLB96ju%^zj0k4Y{R4{H~4o$P%o0qne>CX1+4v5k@D#U%$3rN{cp@t?2jfNQ7Ho}7VH+a?(N|)Gp9d~KnSSr*6-i_;hfreE(VoM!X*{w(n#I$J}bX%y$v$2oRwss-(r5?;1K`CjtwbKzIjs^B0s$R7+)zVbt`4JWUJqI$xlVW976p)h<G#I{-&bOWLL2WH*B((j)RnTt@vA(-Fg1NGW^ncesMW0io#cZ+0)lC(reN*@ucO?Ks?sXDu|Nau|M{cyQdxv4v^5*@gWE(c&CovsFM>$Q@wPCZ8=;n%^d!2KtWK%oj9#hFQurN;A!@OQQYQ>v1wQwm2v7#;CKaRA<V$~;o#?)0?&h-N1=VY>2a_~8S*hTTfyW{v3jDMGCE&)rnT|)D)%vAtI@hF<ilxp3~g_s_7lEiO<NjAy%1~Yfc8X+AJ0-=&3OmPOdSk2#{IMKYDHaoemtYTZ25eIC=BlNmJnKE}>j3Y^g{mNGVuq~MRO^2`-!c@m#<&`B5Eq>)U<{egS$HVNJx!RxwQq#sp3H|40y)clK5oI=|?0v0guXCU(z`v!cbMcPmnh&HOI(ncCd5I*0yZG=?7h-^FR3#>fEG02H*Ps6!105y*bPR^kkA`>7FE{$a6q}-+Q2tsB`X%cNX{x%iH=RAl3LCSx<jDUyJ|NX)2oWPurgaSL?k}Bnw6vxZnT&CQSWMyn2l#$Q3U~N}wd$pAK4GQ79RdQxq05Rf4ApSyOAA*Z=74062pd`5fr4=t=t3lVjU?1m_BXm2@hG_Qmoc)~Nd5kzfa@-x0`s7@YnAz8RK_@bo#-AHVM3612gUdyoa%?71uf1=yi{$_#g@6!o)~NaFLoEIBYG#JEkttNV=78W^z#4)@8`FGQ5DsqY>|;>MAUqtL>P7c{uN@BoOFol<U^Y0>!rK=Jz@Ib6LS0dg^j0mdQo%G7e$kAuPuBxrm)AC>9~@8&i*avW$J9X!X3&K7GEc3qzo|**UW#DRKe@7z%M`q#T5XOL=hKo%>x9&X7M6&`acLA3{_4^P{OLO`T|c=_j8u5Rbf~_v2EMMPTxIfp!eA%^}l?sAcnScrrAh^BD(<*cyP1Di#Zj5(%^xJfFNTKLB<#XF-}4GS(rQd4-CZv7SQ=wi406oz*`$9A)CR6t{?%?GzMNrX(Z_Fe^<Tg+uOMv8Ft4JrX31huC~_kzJ-l=4^e*lh4VmG=SXdj=m_TIHl?VUs*Sx&FkI4X%s_M$#QSVD9?&>tY6}_==^h-;4;<YCDmw_%J%|kLkj=uE!WW)n%V|UR7^fYWPj%UW`=>s@yxjKSx>h4uD{!@9Jp7rf)e9HP+=EA(4%vag9T4D}q4HX(Sk6BL;>_W67jp2Curl?+n*|TM<DJ@ve5Jr{mxBE>DfR833kwRKqK^rol|iY_c()8oZefGkLTGqq)1SEy>>(!eCaRrTRZ<JbRQ|_PlZ&t5q#LVZe%+onZe%btXDPq^z%@VbFgrA#Ya4biimnpIEvZu0JA#An+<w<z<H_5uWGzJ954E|oc!J(EI0|h##HYwKdJ?zZg_h|hkB8Z@$mmWF<t*XZmR<ht5lqf&vmF6#agJPyn>hL+69fMkCMuQn+Th<54GL`xEF~h}bOs-}9BH8oCmtBa+1aoC2NcIT%Q5v`v5gS7SYJtdYYOqSS?VT_(nkbQb9vT{S3fRWoj)%%f&l;+jRQ~j5=)kBS!0z<03mjf5XC!3!yCPDFW+>AgQQ&!Y?Q?%tcsS6R?%5b;?*6RgPZLx5fat*wj5m3=j4no%84UYlu}I$3uiRM$zk@$Lg0v1G`O^AH5fkmYV_E!$OdII<IggHZ$_*xT~}3+X#egM5=FvqS{2jFy<77O;fSJxh;k8{mS(uRQEmc`%KjT0#g;@35>9sj",567611),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14578},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57882},{"Dynamics",27658},{"Geometry",155715},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52656},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",8300},{"Scenery",12130},{"Traffic",90279},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",50102},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6085},{"Roll",6068},{"Posts",4177},{"Dents",20458},{"Lock",13270},{"Ride",23753},{"Boutique",46879},{"Arms",94031},{"Skies",16482},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56663},{"Cabin",46513},{"Chase",50360},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
{"r96_panes",114194178688054}, 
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
msg=tostring(msg):gsub("Players%.[^%.]+%.","Players.*."):sub(1,420) 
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
local serverPace=60 game:GetService("RunService").Heartbeat:Connect(function(dt)serverPace+=(1/math.max(dt,.004)-serverPace)*.01 end) 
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
touch=y.touch==true,h=num("h"),car=type(y.car)=="string"and y.car:sub(1,20)or "",foot=y.foot==true,x=type(y.x)=="number"and y.x==y.x and math.clamp(y.x,-20000,20000)or 0,z=type(y.z)=="number"and y.z==y.z and math.clamp(y.z,-20000,20000)or 0,n=#Players:GetPlayers(),sv=math.floor(serverPace*10)/10,part=(function()local o={}if type(y.part)=="table"then for _,k in ipairs({"tex","mesh","inst","lua","snd","phy","script","gui","ping","kin","kout","cpu","gpu","draw","shad","tri","beat"})do local w=y.part[k]if type(w)=="number"and w==w then o[k]=math.floor(math.clamp(w,0,100000))end end end return o end)()})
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
function Atelier.exitPoint(car,yaw,clear,first)
local frame=CFrame.new(car)*CFrame.Angles(0,-yaw,0)
local ways={Vector3.new(-6.8,0,0),Vector3.new(6.8,0,0),Vector3.new(0,0,11.8)}
if first==2 or first==3 then table.insert(ways,1,table.remove(ways,first))end 
for _,offset in ipairs(ways)do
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
end,arg)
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
rig.paintHex=spec.police and spec.paint or palette[paint]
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
holder.AnchorPoint=Vector2.new(0,0)holder.Position=UDim2.new(0,24,0,G.hotLow and 330+math.floor(140*s)or 314)
uiScale.Scale=math.clamp(vp.Y/720,.7,1.25)car.Visible=true list.Position=UDim2.fromOffset(66,0)
maxRows=math.clamp(math.floor((524*s-(G.hotLow and 330+140*s or 314)-8)/(21*uiScale.Scale)),0,8)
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
list.Visible=small or now-shownAt<6 or math.abs(v.speed or 0)<2 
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
elseif not garage and not visiting and not trial.active and not trial.bench and math.abs(v.speed)<4 then
local side for i,o in ipairs({V(-6.8,0,0),V(6.8,0,0),V(0,0,11.8)})do if not side and not flow:taken(C(v.x,v.y,v.z)*A(0,-v.yaw,0)*o,1.6,G.patrols and G.patrols())then side=i end end
footRemote:FireServer("exit",side)
end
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
if R.space then module("Posts").install(G,R,{knock=function(...)flow.onKnock(...)end,eye=function()return camera.CFrame end,car=function()return not garage and not street.on and v or nil end})end 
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
do local e=G.lodEye or{n=0}local q=camera.CFrame e.x,e.z,e.lx,e.lz,e.n=q.X,q.Z,q.LookVector.X,q.LookVector.Z,(e.n+1)%600 G.lodEye=e end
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
pcall(function()part.ping=math.floor(player:GetNetworkPing()*1000)end)
local stats=game:GetService("Stats")
for k,q in pairs({kin={"DataReceiveKbps",1},kout={"DataSendKbps",1},cpu={"RenderCPUFrameTime",10},gpu={"RenderGPUFrameTime",10},draw={"SceneDrawcallCount",1},shad={"ShadowsDrawcallCount",1},tri={"SceneTriangleCount",.001},beat={"HeartbeatTime",10000}})do
pcall(function()local x=stats[q[1]]if type(x)=="number"and x==x then part[k]=math.floor(x*q[2])end end)
end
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
local shelves,turn={},0
local out=setmetatable({},{__mode="k"})
while true do
task.wait(.35)
turn+=1
local eye=camera.CFrame.Position
local tops=workspace:GetChildren()
if turn%3==0 or turn<40 then 
local list={}for _,m in ipairs(tops)do if(m:IsA("Model")or m:IsA("Folder"))and(m.Name:sub(1,3)=="NYD"or m.Name=="TideBank")then list[#list+1]=m end end
local m=list[turn%math.max(1,#list)+1]
if m then local l={}for _,p in ipairs(m:GetDescendants())do if p:IsA("Light")then l[#l+1]=p end end shelves[m]=#l>0 and l or nil end
end
for m,l in pairs(shelves)do
if not m.Parent then shelves[m]=nil continue end
for _,p in ipairs(l)do
local host=p.Parent local at=host and(host:IsA("BasePart")and host.Position or host:IsA("Attachment")and host.WorldPosition)
if at then
local far=(at-eye).Magnitude>p.Range*2+(G.quality==1 and 90 or 190)
if far then if p.Enabled then p.Enabled=false out[p]=true end
elseif out[p]then out[p]=nil p.Enabled=true end
end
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
guard("crash81",function() 
local X=R.origin local function pick(name)for i,m in ipairs(Motors)do if m.name==name then return i end end end
local PROPS={"Color","Material","MaterialVariant","Transparency","Reflectance","DoubleSided","Size","CastShadow","LocalTransparencyModifier"}
local function watch(list) 
local w={n=0,what={},c={}}
local function note(p,k)w.n+=1 w.what[k]=(w.what[k]or 0)+1 w.first=w.first or(p.Name.." "..k)end
for _,p in ipairs(list)do if p:IsA("MeshPart")then for _,k in ipairs(PROPS)do w.c[#w.c+1]=p:GetPropertyChangedSignal(k):Connect(function()note(p,k)end)end
w.c[#w.c+1]=p.ChildAdded:Connect(function(c)note(p,"+"..c.ClassName)end)w.c[#w.c+1]=p.AncestryChanged:Connect(function()note(p,"parent")end)end end
function w.stop()task.wait()for _,c in ipairs(w.c)do c:Disconnect()end local o={}for k,n in pairs(w.what)do o[#o+1]=k.." "..n end return w.n,table.concat(o,", ").." "..(w.first or "")end
return w end
local function straight(speed,x,z,yaw)place({x=x,y=0,z=z,yaw=yaw})flow.protect=flow.time+30 v.kx=nil v.kz=nil v.twist=0 v.speed=0 keys={}down={}frames(3)v.speed=speed v.travel=v.yaw v.cool=0 end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE","ORBIT"})do for _,speed in ipairs({50,100,190})do
index=pick(name)spawn()straight(0,X-640+4,1500,math.pi/2)local w=watch(rig.body:GetDescendants())local bones=0
v.speed=speed local tilt,high,hop,s0,t,gone=0,0,0,v.serial,0,nil
for i=1,150 do frames(1,1/60)if v.serial>s0 then t+=1 local b=rig.bodyCF tilt=math.max(tilt,math.abs(b.LookVector.Y))high=math.max(high,b.Position.Y)hop=math.max(hop,v.hop and v.hop.a or 0)end if v.tumble then gone=true end end
local n,what=w.stop()
report("CRASH81 wall",name,speed,"force",v.hit and math.floor(v.hit.power),v.hit and v.hit.kind,string.format("nose down %.1f deg, body up to %.2f, tail jumped %.1f deg, shorter by %.2f, wheels lost %d, failed %s, left speed %.0f, dents %d, looks changed %d %s",math.deg(math.asin(math.min(1,tilt))),high,math.deg(hop),v.cutF or 0,v.limp,tostring(v.failed),v.speed,#rig.skin.dents,n,what))
do local far=0 for _,w in ipairs(rig.wheels)do if w.push then far=math.max(far,w.push.Magnitude)end end report("CRASH81 the hubs moved by",string.format("%.2f",far))assert(far<2.3,"a wheel outside the arch")end
assert(v.serial>s0,"no crash")assert(not gone and tilt<.26,"it stood on its nose")assert(n==0,"a piece of the body changed its look: "..what)
local moved=0 for _,b in ipairs(rig.skin.bones)do if b.bone.Transform.Position.Magnitude>.2 then moved+=1 end end do local g=rig.skin.meta.grid local F=rig.skin.field local off=0 for k=1,#rig.skin.bones,37 do local b=rig.skin.bones[k]local rest=Vector3.new(g.x[b.ix],g.y[b.iy],g.z[b.iz])local at=rig.body:GetPivot():PointToObjectSpace(b.bone.TransformedWorldCFrame.Position)if at.Y>-40 then off=math.max(off,(at-rest-F[b.ix][b.iy][b.iz].d).Magnitude)end end assert(off<.03,"a joint stands beside its place by "..off)end assert(speed<60 or moved>20,"the sheet did not bend")
end end
index=pick("SOVEREIGN")spawn()straight(80,X-640+4.6,2300,0)local w=watch(rig.body:GetDescendants())light.filter={hour=22}applyDay(true)local seen={}for i=1,200 do keys={}down={}if i%40<15 then down[Enum.KeyCode.S]=true else down[Enum.KeyCode.W]=true end flow.protect=flow.time+9 frames(1,1/60)for _,q in ipairs(rig.skin.sets)do if q.kind=="lamp"then seen[q.cur]=true end end if i==100 then light.filter={hour=12}applyDay(true)end end down={}
local n,what=w.stop()report("CRASH81 lamps shown",seen.off,seen.on,seen.brake,"looks changed",n,what)assert(seen.off and seen.on and seen.brake and n==0,"lamps")
for _,q in ipairs(rig.skin.sets)do local p=q.parts[q.cur]local at=rig.body:GetPivot():ToObjectSpace(p.CFrame).Position assert((at-q.cf.Position).Magnitude<.05,"a lamp lies beside its place "..p.Name)for s,o in pairs(q.parts)do if s~=q.cur then assert((o.Position-p.Position).Magnitude>50,"a spare lamp is in the picture")end end end
light.filter=nil applyDay(true)
for _,q in ipairs({{"SOVEREIGN","taxi_t3",1840},{"VETRA","ambul_t3",2600},{"SOVEREIGN","corolla_t3",1240},{"VETRA","corolla_t3",1240},{"MAYWALD","kiri_t3",1250}})do
index=pick(q[1])spawn()straight(0,X-640+4.6,2000,0)flow.enabled=true flow.protect=flow.time+99 frames(20)
local a for _=1,80 do for _,c in ipairs(flow.cars)do if c.obj and c.extra==0 and not c.wreck and not c.free and c.kind~=9 then a=c break end end if a then break end frames(6,1/30)task.wait(.05)end assert(a,"no street car")
for _,c in ipairs(flow.cars)do if c~=a and c.obj then c.hidden=flow.time+60 end end
local dims=a.dims assert(dims,"no measures of the street car")a.mass=q[3]a.wreck=nil a.hits=nil a.free={x=v.x,z=v.z-40,yaw=0,vx=0,vz=0,w=0,rest=0,t=0}a.x,a.z,a.yaw=v.x,v.z-40,0
local w=watch(a.obj:GetDescendants())flow.protect=0 v.cool=0 v.speed=100 local s0=v.serial local mine,his
for i=1,60 do local was=v.speed frames(1,1/60)if v.serial>s0 and not mine then mine=v.speed his=a.free and math.sqrt(a.free.vx^2+a.free.vz^2)or 0 break end end
local before,after=100*spec.mass,(mine or 0)*spec.mass+(his or 0)*q[3]local nose=(-rig.skin.meta.dims.front)+(dims.rear)local z0=a.z frames(150,1/60)local n,what=w.stop()
report("CRASH81 weight",q[1],spec.mass,"into",q[2],q[3],string.format("at 100: goes on with %.0f, the other gets %.0f, momentum kept %.2f, pushed %.0f studs, looks changed %d %s",mine or -1,his or -1,after/before,math.abs(a.z-z0),n,what))
assert(mine and math.abs(after/before-1)<.09,"momentum")assert(n==0,"looks of the street car changed "..what)a.free=nil a.wreck=nil a.hidden=flow.time+9 frames(3)
end
report("CRASH81 heavy goes on, light stops: see above")
index=pick("SOVEREIGN")spawn()local post,heads=nil,0 straight(0,X-640+4.6,1500,0)frames(20)
R.space.each(function(o)if o.post and not o.off and o.a<1 and o.b<1 then heads+=1 local d=(o.x-v.x)^2+(o.z-v.z)^2 if not post or d<post.d then post={o=o,d=d}end end end)assert(post,"no posts")report("CRASH81 posts that can fall",heads)
do local o=post.o local best for _,yaw in ipairs({0,math.pi/2,math.pi,-math.pi/2})do local free=true for k=1,9 do local px,pz=o.x-math.sin(yaw)*k*7,o.z+math.cos(yaw)*k*7 if R.space.push(px,pz,0,yaw,7.7)>0 and k>1 then free=false end end if free then best=yaw break end end assert(best,"no way to the post")
local top=o.post[1]local up0=top.CFrame straight(0,o.x-math.sin(best)*50,o.z+math.cos(best)*50,best)local s0=v.serial v.speed=95 v.travel=v.yaw local tilt=0 for i=1,100 do frames(1,1/60)tilt=math.max(tilt,math.abs(rig.bodyCF.LookVector.Y))end
report("CRASH81 post",#o.post,"parts, speed after",math.floor(v.speed),"hit",v.serial>s0 and math.floor(v.hit.power),v.hit and v.hit.kind,"down",G.postsDown(),string.format("post up vector %.2f, car nose %.2f",top.CFrame.UpVector.Y,tilt))assert(o.off and G.postsDown()>=1 and v.speed>40 and v.speed<95 and tilt<.2,"post")
frames(60,1/30)assert(math.abs(top.CFrame.UpVector.Y)<.5,"the post did not fall")frames(420,1/30)report("CRASH81 post later","there",top.Parent~=nil,"seen through",top.Transparency,"down",G.postsDown())assert(top.Parent==nil or top.Transparency>.9 or not o.off,"it still lies there")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(20,1/30)
report("CRASH81 post stands again",not o.off or top.Parent==nil,(top.CFrame.Position-up0.Position).Magnitude,G.postsDown())assert(G.postsDown()==0)end
do local g for i,q in ipairs(R.greens)do if R.greenUse(i)=="parking"then g=q break end end assert(g,"no car park")index=pick("SOVEREIGN")spawn()local cx,cz=X+(g[1]+g[3])/2,(g[2]+g[4])/2 straight(0,cx,cz,0)flow.protect=flow.time+99 local box for _=1,60 do frames(20,1/30)task.wait(.05)box=nil R.space.each(function(o)if o.parked and not o.off and(o.x-cx)^2+(o.z-cz)^2<160^2 and(not box or(o.x-cx)^2+(o.z-cz)^2<(box.x-cx)^2+(box.z-cz)^2)then box=o end end)if box then break end end assert(box,"no parked car stands there")
local yaw=math.atan2(box.v,box.u)local bx,bz=box.x,box.z local best for _,y in ipairs({yaw,yaw+math.pi,yaw+math.pi/2,yaw-math.pi/2})do local free=true for k=3,6 do if R.space.push(bx-math.sin(y)*k*7,bz+math.cos(y)*k*7,0,y,7.7)>0 then free=false end end if free then best=y break end end assert(best,"no way to the parked car")
straight(0,bx-math.sin(best)*34,bz+math.cos(best)*34,best)flow.protect=0 local s0=v.serial v.speed=80 v.travel=v.yaw local after for i=1,150 do frames(1,1/60)if v.serial>s0 and not after then after=v.speed end end local k=flow.loose and flow.loose[#flow.loose]
report("CRASH81 parked car",k and k.parked and "gave way"or "stood like a wall","my speed after",after and math.floor(after),"it moved",k and string.format("%.1f studs, mass %d, rests %.1f s",math.sqrt((k.x-bx)^2+(k.z-bz)^2),k.mass,k.free and k.free.rest or 0),"old place free",box.off==true)assert(k and k.parked and after and after>25 and(k.x-bx)^2+(k.z-bz)^2>9 and box.off,"parked car")
local at=k.obj:GetPivot().Position assert(math.abs(at.X-k.x)+math.abs(at.Z-k.z)<1.5,"the model is somewhere else")place({x=X-640+4.6,y=0,z=2900,yaw=0})flow.protect=flow.time+9 frames(60,1/30)task.wait(.2)frames(20,1/30)assert(k.gone and not k.parked.body,"the pushed car was not put away")end
for _,name in ipairs({"SOVEREIGN","VETRA","GELANDE"})do for _,s in ipairs({84,110,140})do index=pick(name)spawn()local e do for _,q in ipairs(R.edges)do if q.k==4 and q.len>500 and(not e or q.curb>e.curb)then e=q end end end local yaw=math.atan2(e.dx,-e.dz)place({x=e.a.x+e.dx*250,y=0,z=e.a.z+e.dz*250,yaw=yaw})flow.protect=flow.time+9 flow.enabled=false frames(3)v.speed=0 v.cool=0 D.impact(v,80,-1,.1,"traffic")D.setVelocity(v,math.cos(yaw)*s,math.sin(yaw)*s)local x0,z0=v.x,v.z local rolls,high,nose,t=false,0,0,0
for k=1,300 do frames(1,1/60)if v.tumble then rolls=true local f=v.tumble.frame high=math.max(high,v.tumble.b.p.Y)nose=math.max(nose,math.abs(f.LookVector.Y))t=k/60 elseif rolls then break end end
report("CRASH81 roll",name,s,"rolled",rolls,string.format("middle up to %.1f (rest %.1f), nose %.2f, %.1f s, moved %.0f",high,rig.skin.meta.dims.height*.4,nose,t,math.sqrt((v.x-x0)^2+(v.z-z0)^2)))assert(high<6.5 and nose<.2,"it flies")end end flow.enabled=true
do index=1 spawn()straight(0,X-640+13,1450,math.pi)local net=remote("Drivers")local x,z=X-640+40,1440 local function send(d)net.OnClientEvent:Fire(777002,x,0,z,.4,0,3,0x9A1C1C,d)end for _=1,40 do send(0)frames(1)task.wait(.03)if flow.remote[777002]and flow.remote[777002].obj then break end end local a=flow.remote[777002]assert(a and a.obj,"no car of the other player")local obj=a.obj local w=watch(obj:GetDescendants())for _=1,8 do send(3*4^5+2*4^4)frames(1)task.wait(.05)end local n,what=w.stop()local rec=G.trafficSkins[obj]
report("CRASH81 other player",a.obj==obj and "same car"or "built anew","dents",rec and#rec.dents,"looks changed",n,what)assert(a.obj==obj and rec and#rec.dents>=1 and n==0,"other player's car")end
do local list={}R.space.each(function(o)if not o.kind and not o.post and o.a<1.1 and o.b<1.1 and o.top-o.base>6 and not o.wood and not o.parked then local k=string.format("%.2f x %.2f x %.1f",o.a*2,o.b*2,o.top-o.base)local q=list[k]or{n=0,x=o.x-X,z=o.z}list[k]=q q.n+=1 end end)local out={}for k,q in pairs(list)do out[#out+1]={k=k,q=q}end table.sort(out,function(a,b)return a.q.n>b.q.n end)for i=1,math.min(24,#out)do report("CRASH81 thin",out[i].k,out[i].q.n,"at",math.floor(out[i].q.x),math.floor(out[i].q.z))end end
report("CRASH81 PASS")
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
