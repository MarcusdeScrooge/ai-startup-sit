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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bpee~80MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6H5!vY%L)F(h7YesDV3;+yZ0wEGrI0Ar>o3Eh0@h$l$CeS~M_?SA=K#k{TK3$jebYXq@@A1m+O*<ohQ<4;Xh7SQkfIwk=0(1go0wE4njY?6M09CY6TLm4$rafU#*gRSi%d4)cZFw{pi2%^4tsAYX)e^A*I(*qE*U`T>&qW^n8@fyA)>F3jT1d(Z&jb9N?CH@#uhFNJAC3>Bk_4z&w#mTQGSSASb{;ZBk&|4sG(yQgVQ9h^rTcI8p6|s;A3q1@gFatvnB7pj*zX>hS)<eDjI_n)!2Lb=-aUr~(K;L)X|vfx$@1PgN8^hQcJL;A==UT(ai`7k)L;I52fK`vQX*5PlMXH%uqQa?obfppSO+DK;ut0j(D1;|D4`XmRGJBv*earus18lSZXUp}s3?G11_=t4!Usb&xZq?kGC&~7Fp;^yOi)NT2;gu+Gfrrnk^&o2CXn*Jf8yYT@_hx$hW>EICy_`f{O}&qIb&s3CY?mDS+o<Jh%vB3v#6@oRuY#A3P>BeXz=1#Bra^JGMP*T1u#4qooZ1V2wryV)*(5VF)&2~7YO9STh*u=cwj>YvyKU*ZN|JDH42Bwsu<j3Q6%|9c35X(^V$BRugQ$1VPyXuMoIg<#+JqhQA}@;eO~eRbJ7deP&d69d{8y@Bjc&)C}n!ltgf$!C87c;iYTJcE{)n6L$S-7S?a13R7R#zG>VEPTw-;pwP>v<%LQggPG!{JL{#J+<U+N(Q9b$nSyWS?$XpcQ?Us6Dph&^-IoW)Yw84M))Cc2ldf?&gvrn5`79Yzy15NUAWyv^$fa2G1{W)WwZ1I8oL2bMSP4C|X!9Q))^l_>zBEHGjUUZhlc5PETEBrHkR*axZJz%jWA}|mF&bq<C6zk2-0%d_QJQx?usu&nbf^9s{<71d}&p%8)|2dyiXRyC}dW%m@3FCGJb=M6LbpIYh2c6TOQNH(kZ|Co?){Ip*G92xOWJKBB@;x{kJ~!i9>tpIr9tw(e9vK-D=<n?Ks1Q$#6Ku=v`=hD%28>2LQe_k3p*(EA7fv3^{RCnPciB98i%i?JO&J_EWP(&r{L%9sOS#AHHQ1jrEVJRT$F?TcQtM=p=xm^?!dm0c1{J$Dn&jD7NMs<CG`-<Mx^yZ5`UYUsmOK%K#%K(UCt{68qj9Z)XATD#3=*voj)jLcOz^HMv)dt!5D4Nz1A(LqkcPBXMxu~d$J@)P?7-zxCore}Wt-qzjAARDtDOq++#Am7Xm31fF)6b(vK7~LXDi~JO43xf-r%>2t>DeP2Z6CV9$uUYHgEp2wF6O%xeF83Wow9sQzcFmf<K!#<mh>8UhmfR0fGVBGEz0F<q#op9D6h6$luLyMhGdeQ8zZYPP-fq2cawLO6@Z_vDh`Tb-P;8hD~))p^|Jkv|5z_dx1DaR4IWCvj#gDBMKG|x>gd)Y=Kfa6vZOekR60o>e2D;G8J8vJ}EY*rQ%G63>rKdG8n1_QwuEi&@{`Lm@_$rv0h->3-Pf{;C7$noEYVrnK8!`RXq|J<`c!ZDaKHqz^Yz**R(8bakLhpsUL0{X{WWWXM?y%Riz78mBN{|Y%FeaQT?pNZJMTPEWHxl-72S2p=NeOQHVE@bJC|umgfD0I?|~sDmD|YAr}d*s;js!mq<ea90-@bxT^Mr9oMedRiSPP3GUu-brCM2w&Ws&Bv&_DhNYRDMAJl?6^a}jVh3g7@?cffGZA!FCK{aGIHxo8_OZ#A{M{y%Na&<OXRO30-@`~T91Rm1IGmZ3rtO%JI{5p=c7FCSGljk`6}A}P|C8-5DTTh45H@V^Wpfike(&`+I-^6MPQfW->xS;m)Sqimx`gpDKWEscbwqfOfWTw=FX?aeS#tA!{i3sbxKTcg&py39Hb>{2G}p5^_33}?eD=A(M`7S&m*q&XMTKEErRWzPlYe(6F-pGDZ}J1hVW{9#i0npO)fZyANOvvf`<Pt|?0iYE&7CfpzJ;<vji_}s0<kJg*VM*!WI_I^|3)dy^5^yVHc!|d7#N#H;<~&l)P)V?Vi0yis9OzzaGfl5n_3*M8!jSY=PZJFY@J}$!?C%i7q5#juq(n4R3vela_s3?aAm1Rb|D}r>ao<~2Uib-`a~uyod~`-L_q2PV3ciwG-qJ5jPc^s6zY79YR=@3p@#GBrmA;ku{|~;BU%h*4G)-kfd<}mp3|;L(ebcpiKq=Ks>Lz8Eejfb&&Sl+LgFO9L;k8JLK6nC;DQSH0tWyLfHVN5)JjXk?oy1gUC-X|Q7=`cRNNyH2@lLsgt%8}G0bK_G#7#09D)F8bSg@%(S=gEYSc%DUsjGZQ5_8(S0_w->V|{}e~K+YAc2Y80URw~KCJOn)pOC*s$rlE(9VejG#A!XjENi~swSdlIMW;=>aMf3;&L?;-z#Px>)s)-Mb_&`b*S0Avo`g=HG`~$N`V%H!+C#a7wY2{ue4`;3jIBA|L^GD*VkH|$Z%ggEvs0R$aX<q^~p1kWzNw^MtiW4S~}hBvwylrf6=FdQNriwi&ElZ!@?6uqWAePI@ulZIv#xa-%d)8T_cUAD2G}dE^Rj#=CDr>0^^(x`h3{#C8q#~1P7f8&V~%dLuT?Is&qmrU+JfB)*A7CAT~&ta2DlVn^;?nRZ)2BN+h5{%oe*|z*HBR0|=l1Ap(Sogd%a!E<}hVvMCP^9w2lSUijidgniP!>0FFlXtjYFS$~hkHm7xNTBy-_uxbDtM*zGIcRgKv?567kD1eW_PfCio3W0FQOjQbs<?!=PL;|&3U7P8wtFD3EUZU0}RH-_~Fj0XWy}6g}_dG@$ofCPu&ThW@6Z2}Z*^qUyfdCZ)=bOZwxfp78KfECr*;I!+wOS#rywhA&bsPxX!MJ}jLKtEP+OWZ$P{O6iCwbnqZGQ4lfxOLKzV_l%x!jQZ9jG=4KG#h;`J&5q_dcry*suBYlUA^c=g&R%;zhUUUYydQH%j4??hYUAZJ+PYFg~S1p}5EWZGTXZ9i2=#EAru#xMU(Hj8r!0zCM`~#(uvO$-}qq_Z5%c?QoYMf()XQR1h#g0zq>4n;t)^Ddqk*W7ABO#rF-$UMVFMIg#BY)=cxizxm?vo<_46gmm)SrF+`wb9SDvWqaK%fwH4)-mU$cXBd3byFEF3PCo3P%=6=0To3p9c^<vJH|lg!afS{b9wN8g*M6Tf=o3n)%&Z8G8Td0(zXqFG>u0y8RJ<FzoG!NOWyWF7dA+stw+TH-oD)Whq~*)WKXl;U#YiWVpEH6J2ec=W$(tG>T8WgOU8v;u7&@B)5daN?FaR7JC=!Vz5`j1k!z_~b^dZTUich4(I6WRxF(CwrB+3{-L;wb0Fu(u-0AcKSoha^x0n#|p+X;N4A0lCQOm{c{j$P0=^vE}1&ppcuIHChf{+Ji6=ejF8CHD6a8Wv#ajX^7I;se1@phLo49Vp~cxwAQ%ycP-;Nf~usA*<~t((~v%WLvKeh%mrD66wk+eAL5!m@)mTh%;3{(MTu<8tN2pMH>tqlWvJI8&VAT;^!?y!LAJ~*E7Ti8MX7okE38Hy1Kpw9omb_Ko@NaT6A!*&MUKVEnk=q_HpE&?(->qCVXF9IVgVGmmIEjFLQyK>fr<EdE71crWp$Ax&bO=XW|`EV>I%+&6ftoA7=v=Xa_j{C_PkLHOF<Tc!iHf(7__(b#{Qej8!PK<H9$o#%s%`w<|Je&tr3&ZFvFAZX+D-Q1S59OC+(jA?|&74~ekAz1T^+-Kx%+O<g<+PKYj2jIwgHRd|@)aG-v6v!#!yKKYL(IL33ORITB;eGYxgx&nrY>#v(Beq#6@*dMgu&LwiKW)MR+iQmug80g7|cz(fG&!_15c&`sf!&70+xk*}cj50@My|@6>{1#W#w%HWIZPi%kw^jmWak6AV8xWI)0lLLM0G3o%QHScO86WGv{8FpHdz=nF2wJa`hVAtL_T2$7kqCU=E1#aGarmmO;l<ZV!5IT!;ksNH1HgDs@PlXx;;`AGvg_jYX2P}7PjIBi)#5D0g1&6<-3h`N=hn9k8oEStatXeRlhJy8R%*^xve?d+7y2;?OX~ee_1T8~%F!#LAy;Rzc*xE%W>ywU#nBM@eN@aM)XDl1pi9}rKEDn#$9Z7DPnAX3&4nvYB@h_V0<D|6Cd9M?X$WwGb1I`7O}UxaA!F#DYZO*}`Z;zkK+_>}j-Ks&x7pgw^9n$G>JpA4C~>_yqZuLgDnKE#k0)$|+k_Ee-vROD(M(!*sk2QFLkrdWeR_bn4tXQ_Nf7@?$*+!R;wx%sl7~DVA2Pmk_QVmL<TSc7@*RcsRn3J_$rWQ9PI=}UxYr8~^Xe?WuQZx5A2(q>tGN38REbfks`b^{owA9H%YZVNknWS<#`-Ko0i5<w1mKLJLv&a!8DkB)>qF6%(gq{U##Nx-v3JJ)q<bQKa-kwdp~kVy=;^Z~WWp|j2-v6*2DIWq69!7!^dCx)yB#?Z&I*&Xc^2=ZhrTus7p|37!pI}gLJ=c1ff-0qEC136O<`eGh}d~dc+;l%T#2%Lq1DAA2pnvO5(8?Wn}LJm?Tzm8y6LdkJFz`tJerYN6~(6Q1rkLfF-D_nZ+JMg7#@9pJV4K_5{V;6hjTyjvX9_94qMzuqKlvyia#e{p+(@E8F`UR5z7_qI$iI1B#@_^d*f>O0`j$Iz&T#p#!E$qJt#s{@57!C2d0FXb_neWCgKo)-*oE#!@)!EpLwBam#~M&TN_X*G=-c8C$%7B!ba9bRV4kKGlCT4)zf6)<pd7n2~w5D>s(fw(You54RR@<6m~PVzG(rXRd#V1x-=^G>6VYUMSCbD`u9s%;xtZ8q19E`6vEE<Z1fF{>x*3w6txY;21PTU4x^AO!=4aP#En`TJ^;1iQlp|n`Z*DeehEmK&M#v`E>3TW9I^wwDvnGdrWIh!Xd?`h61Ky?G9J=pZl>|rbT0GZ@-Ux_RbdK43xW)GCe{!HnW+Y_3yANS@K)IFWLWP6;JBgO7wOiO<PL(d26r?;(O7_$z|@gzUih;E<S47-2DAD>pRDxaqrMk;eOk$1a^cQ#mvgw$OQ2=O7eup`TC!pwX8?bEjDKE+uaoF8T`Nbppsgn!SGh|etF7KwznGuxya^msS;2I+ok|?Ny95Z(t&X?nk%?l<S=Nxw!)}D6*Fpq0bre)=cYW4f@O_oKgTs4RqUr$h!a2~L-Sar8p6b?DkWQK^3t71z7tVErOQ>X#FB5HC&B9RtVvztc;F&cp5+c-2E4pLxycze}23`MXY`@K-9J2)gUm78|v9yNCTU;~c&y5JZ_uJ;=GZc`IL!zR+G`mzM`V*SvwMiMdNq8UqUFm2hzf+mp4&`1(WbD+m3gqx^Uw6pKKGSkodDGcSEY08>D;clW?D-coDbmjoMt^Do5uA$lx{~5ElNw4(7)fo;pzQc*)<+9+I{hVI2fb_FVcJi5x*TxTQEhzI`ji!yx+n5brYlKTEuvzEicR&-W)9Qa&Eh@TRwS%W9R$YzUJpFLL*~4PdGd-_MAd;I6_01-sc#s@0=*f#NRG}aa+Nna4P9tzeSy0x{Q9Ubx>Wvm<Qbx5b*)dV*F(PFZ>2Vy39_PsgFA4eDeSts#vlk`D5qwFpVFd|dO;R)cI+E9KP1untj7SO@33mt9S)ATB<Lwv(t&&dKeSe1oVbdBGxx@h8a$_c--Lgz`L%B1^Q=VnzswEKEPnzJ)|C%?884g56Hp^P@1S_}ErHEtrkL^UJ{bwm!2S0v@}+I^TjYh$MMM9|X>EEJvYcI5jKhU$e@9>mBBz96pd#kedvxPrmI4s*k6KxgHRKMXFHVPzh2h>0k**k_M-g(JN!MesbV~~vOCA@nQ*F$kUp2K6{7?sFfelaOF81`UKL#Z7v2qAyD23zZs@{coDUGOufIn{5;QKH@sNx&jWQ*%K2A<o<UE?$eZo%rGQTrKLmkBN;$^XukVk=4KIP3&7!uI(mcV<rCj*`?2kPKYfgMub~lC{aNEm8~dHrZ-*jOh&)^6fs|zL{W!e_QcSpj8F(ktbIb23+?(Wdw?-3CjvdRL~@OK7pd1Zxet4j{z}W9n}DaB&^I$+-YhDIJUa*SpZA_9`tu7q7I9dc<-eJ16S1~VU)1|PJelLaQfh^gbM)69=;D;7AJ(Qa7_hR<sN(&uIkrnRm#v|4p&GdP%gsyipjQ0xv9wptW(BW`giF@3!q4w;^>0u?Q{Z+J|;sCxemB}%jA1OPM7A)o-1MYxcWVJox&ThRWQ}^P+1^!z!M{Z^XuSNCO3^!E90rwa@+l-RU*P3QxC*KTT4EKW(svin%|L)-X}N@)AoC-hRBkYQ-PGX0$1rG;cGVp`h=0R!Y1wEPe+@Ayh#p{XB|p3{MBJU$(VWIV9B+yzS0!kvJuTIKrH{<0t++i?zwRw4W9VXiX58ak)65to76YRZeIy4EyjB3p1bQB%7=-8yk2)C$9G@y)C6ytQ)mS@mx?X4tpO*;A$|h6b*p?sDQ6^G5K~(Z{J-Erb8Dx1ztTa9*m5HQ%!y9xUzeLwa42&+^-!t(1=efhOmu0bK}N4lA>1RirY1w3w`X&)>BMRwyVywmpiyt>l;9}Ow4OTLNROW|5!!kj1vs*6jdMq-Uc6SvIYH`AtVWU}3PG2FDqss<$gq`YvJpd@6Oyf}@iuJCn<G&Ud|RdG8k>rsz;Dca-`q{?c>~TiV1uY~A9%vr5KYrZ2epjiEuvre)}c?%u&bBzTHxhm2e(V!=la_=7GnIgJLe<2QVbZMs<y*v0nEcy>zXJ0m>6C8xJPZ2a6G(=#81@(G_KGf>&yt4<U6()H3m#fcbdL<x~(ih;lnsZm2-xi5h<YN$#fd3@L?2&0Hk5-x?M606b%tbt4wbFvwJlfme)MNi2K5ZWFo%P|Ky6xE_Uyu4z60;2qR}l&H5-2?b~u>(sH%z>c{Q=cZIIKPCO=42Qj@n+R*J|Zz~wiU$VJmZ(uL5^#TV<so7&~WW@?Aha~NG2TRSLl_fVSQK*4tv4o#CfeXft$A^1~WQan8<VWKsJY-yfzva5(g=#rd0X3wpGCbTWbZBf@&eM@HNy=R2a8JWPRGYv-QmeRKMK7$bsi75I(^iv+#6Y}yAbdg?Ag8v|Dd4Glk`#Sn(BS4mxsrZDMS1})JDWk6>r6@chEn4PR6v`bU>=1KA{53<>k0#spYTGo?biZ4;knu4vxMI<!T!sG>W&5i9#@C0$Btnxz!hnm0%0~~EsDSlLE{djco70CE5%%0`ACLm2DfPt=2tt2LHiPwTL+H^ZK7M<RTdieIxh`L7$NRz)#xJlNULK>Bf{Ke(fWC6;ys*Rg+tcV!Icj#S>%Z*OE$Z#rv-kjTyGG@n3|voo*Yc3f5x;(R3>0;B$LHhdRIi(m^Z3Fq1c)s!p~k)`qNsnq>xPe4;C`laP0AiB7)mfa|)_Sa0{~Pm02dVdkCSBo|w))5Mb6UGJ&0Z2wRm0<O@ml7|XU3Z<Y_P>iv5<T-ON^RE@RgRjtTBcBJ$&1Qd~#6(J-Y<{VZwrG2af4!FpXnfU|?vND2#vW*@|+L9R_9{iA!Bpyn9xJ~FH08tDtoK0^O9@pc-mivi2hp;T<sDS<l46r~)o+0*Wa|uks!~+SQQn-?y9(RNa8{|X;@*VI9Pob6tZQr_CX8n{~0OBnT7s4yjdrcr$8UnLyNHD^)S{pidI4yORS_m{mOwZ@JMZD1fQCGjTx1}{Y<RuIiW_d=N?P64n7{BY}fw=YuEPH;!aI^Ye(^MN_{h|ryChf3K0`_fxppYx_PzZo7j4vWyT7Q3r*8uueV+jXUt}}E-c1;xhP{-saQW!cRYNGZ_g3_snv-*)@c!k~*Kfr#o?`dKCE9lDvUpa6qOLhDp6~vQc0S(POC8f0AJ-hl=2_5*?=1ncv`UQ%3;F&+e*1t*cmZNs$XvaF3t(7r8(G!0zq2v~2NU^DJXFEg_7}pY%P1Y;-Z5!%rNOhrZ=QmrcMZ&zs!|Q69lz=Y=PMp?EOi=rRqd<j$`2Q@ghDv=$Fe)gOTdX@g1u()m3I;T)LU0I;2FBjAV*yL7T!ym0GP>=CfdXFn%@?Ph!Q-seH99<^jOR*aUB;uN>39VQ(`2eh7?)F5rW*?I;biaT+mowq7zxx4PAk?Mvnlpa&zne|oUk2T+_I{DHM}Fnv;sbuAf2jNEzPa%@qr>}3c%kX0A!?4)yfuJaMy_aUi5-|hAoXV`7ASbt-A;f-^eQRh5Gz!@t!!B4NZ#Jjnl2s_;cZ`xcQRsK+bH9kClMruw%3XOjoR?MqqIIN1sQ^x`21}u55k258ya_H#fblE5wQ@Kd#B}Bo>lzf^K>J+ODS)OBLgWj{YNRp4Zxb;Smt5Q>Xd5$qOWQm1|Q_zmt_NY5Nw`e1U6lZiYFU(|_K*0xU(NNC;dXbx<Yk15~w>`)p9=h1cnRNToKto1zB(ELNR^F4rpJrIHK8kTX{SHRS6xx&*IVw^V>un_~f-tlXe80$4@<P6-fa^{$%^1AB%Elbp<5Ru>Qz?~a3g&8Ca4Sg3Lq;GRgX&n`qzIT7q6Nr9l?&nHFLBE}%g@HQh<ZT_F4`Y5&5hB_tNAk&6-jW3}>>@L~A8&t|ISb)0NV5p@4IaFgl8L%llw!HCLc_zb0&T_#6d)<$^m-hjRg8tpdw&tz;1NoFt`H`{`Jn2UaY5&fEOvR&4{_*&2x_!Q!iAU9^(fT<J$`9^GaREudNT16vF^Eb;$Cg(t!wD{p#2Y^z3T=O=3l??)ANcLc<t+J8jqz^50ISc~C6oMw(~0cGY7emH^<)0YR0(nWG*t9ig$XO?;$Tav^4FIT*Z_MD7X}Iej)EoBDmu~>=t6vW+ppXSq%FtPQ(-l|DY>Zk^1rWPmKLD9zK8J}ZeM<aSTd*T#26eTjNvjq=S)vS>=Q(=$mZ<>IXyBrjbD<RIDo%ACEPk@Y4U)=s@Bv?$7~F7^cG8I%7U?ahivl5>&<4s_df@|yA>+1q3c{xfQ6~L>ZS-MhuLkpjVyj0h*ZxO<<5x*O4vhy|KDz+V8}F(NAEWfz78c2r~d=MHD7BkXZE?@#Bqe@(--~K^cC|uCRz7E>;Wj{m@@Eu1c@gR&ly-)M3U8^!u9XTzY5ONbL7uQ`m3T2XcbGz%k|+iUR3z=WIeH2yVoFvQdsh2uGJOO7a`>+l3{Q$(x4(^hjiS~P4KB>OG=(W;r>b)Ho@!TXyB1g#3W5}Au$y9(JTG@*0ALtvlo<LHU)@&X1E6*sd`b`ZdNx&Px_A~+|1p3JW`@MBloCOnK(R%&v86V*vf}IfvJvEjtKHgOC>4~gacMtMv?<b1s2Of8pw6iGQb-s1dc|<NU5nzWz0^v!&!1z-sYMIv?CGos+qlY*4RNrW2USV+q8*|aZ1*}PGte_WNAD_^WEc3nk}&09!v(S4@GfXeOU2H&?9m&_(#hK{CEcWtn=gE=~QZ5Z76CzB2@)aB`C%9q0~S$qqZIv;Zya1*$Xy;c9S6-(j_-)XR>=`QFT?J*5}VH?dJniLx!5hxn0WE;f6DeOpJHm+fkS7dh~mIvX(?;#3lzw@U6;dPo;N$nk1I1yG({FpBcJOIW?6@Lp`~HSd2b^ZPkbyW5HbeZReM7(b<BEnB0F6kYF3=4Q8Qmt`+3bRhEOda)wZN0he_*DGYYFiDomyvO3?xJM?@(y<jwAzDCt!e!Y^KI%tWpQbgeG-fBK<vsdzQ+S)>?>3EyoU3iJfGHv(SU-~kn_^<xd)mQjpdV3Y3JXeNDy^n|SUpmq#Wo07MlIx4gg-Pe0DIKF=m7X$A%r@^O^boif3n1q#H(lz>cLHhByk_aQ*3k#cp?{!r?D8QguKN3Q3=Tmz3`KP^t&Z<E`EUc5wk_L6+C&kc+Th_}J<#sozFjwV9^~^U_-o*7LyzsaGFTxErihAH?N%Ph!^qaN2cD<m7PX1YCi0$)+4n%r7VCwC6`3lS(7eQ?HsUOtY`>wgA_HcdGc4cRZUm6f8Tu^<Mfv2WrsXKv!(c`?!F7Y|r?O%}d7_Qw3Yk6?6elx?jb!BtO|!?i63$5V#trSr*Oxs4WJY9+&8h|xWMD>Pn^#*T{hT`27r$p&4NV`s(_zcBBVgzkl|wzU@)wJM??l$`#7Np9Q`__NhH=)q+-pvGEKaL0hPfnYV08V2lG{4sM7n?+bnLg5`*d7oYXLKM+Q?d!xq1N8z#2Z-D(=OX)}n~Npp!fKsG*aBkcDzFS}k<t8r^~HeC6+ty-D+>38dqbVj|pt38qmy6Qn+(0*AeN^?+QRPAKTUtP>dfMhNpNa$gK_LFAIJpGPo`C9qH0`DiK9dlU>Mx{N{gI;ja!PU%P}r-YA=9J9nJM_02s|I0B$nj!u-<(f%vW6tAq@^I+@$0O8-wAG2JoWAwA@#V6NyD$B(9EFVVUP3Mv6#1@Y5+mIAY)MXN;jF@nPvW%(Z%RF7Dp^5%@k+As^Dx8)L$30hGv~q|L94x}RMslOc8tS1(E*D+woF;+L$V2}F0DQCqe~9d#gQek6yCEIwnZ1kXQXC@&H`Db6bwqjk!TqWC>=O2F<2WJy+*jxbON`<wA^mT)NvaV_2s4Ofb4_jpRUT8>WOn^dBI7dY#Gt7YIVSmYDQyBGIoz)Z@CnJK<jw;`CIlLV;DZar#@C^#5nY0j02sC9Z&}~q&qeYCS6K5RORcF+J$bl0w+NPxD$hZ;2}+<NU)muRBujZF>oBBSv7uX=k3()Wsy+q<GN&7=fgb2xa7ks#J^1C-`d~Y0Tn5Pqhf0s)vYmaLz&n{trR(=>M^5BEl<(dRRb$3)*ZdoLQ&^z35xwRrXsjY;cvMd&PvVX?D$`|fY=;QqZgr{>^m4498@2ABiMq$@tiqPs>_u7iVOx|i^@Z^{p1QTlLJF+W*)%fHZDfE?O6#c07%dl?Jx*4?S9yzsr-%xk&KMsO=}dy#>8;FLNla@UMgQ==9IwyN6BG>Sv(RssA8Bf|M!S$b2qFvoFyef7-#O)B+r$i(%)x<&cgZd*Z{I2B1)g=BU#e!;2;v7kB>Fgj}InVc7}X|RN)hyf6&x7aG&+m%vZt%p66*{rU;bL_|!Qh#c%v&pHrgOMLdkGuPR1^f-M(n<ka_i9~kja?STvErd&)gluU-41FPh6GFl%(NAT||ybtHsM_@mI+CCC{h;SghnghnU9YEy2Eimqare^$0myqh4KDEnqVMYWUHUMohkg!ER9kkoNz-#YC3)YIR;b$4~%LR1g3=;Q?FL><yc8S@WiQlJic8;6-fCUOYf5(JY{d%h3C|WxwA&)6ePP_9~89$a8KeCUN)aU9^)3WZk?IpgxUxI6D6-Qp|7i_povl5gJe(z>ow~^TuJ;Cb!k+m=8ONKuuD6St%sC^dP_8`+j{`~!El2B@9fmXokEmX;lTvDr&5@xS~o=wMypx1D+!oBh!CY9fG3p1REL2)`L@}EC1uo-Z*<6Tjc#9WG}BJVmUaeZg`CV=lt;dDXBn#gx6Q~Q=y)+MvJkIdj8EQM1OZMd#I{P8XaG*|eOmP_PuE!^LLn>ZVKW^)+A?6B5K-0<0Mu}8Ka8LgG<0MRJ=OVj0W!n&mkVXomJ%(~0k1J$<qBm3i}cBPJhD5pnkLvyjhL|h{2R`th#Tar6wOEDo8Ee`pi2^NZI(sscoS??53dC|}w7u~J=E^0TMUfbkCH56?bqn_zHIltsM&{im_6y&{c&OU8n_I|=dDk0Y{AzTZcix5@$tgxV=q>?(pm5oALA&|cwO5m6@IZw@~-K{nF%@M=mm)CnZr8@is0~shpjV+N$vs1!8ER*d*sKP2S$nTo@!$Q-(2S9+Fg4*kuWV*ms-Y*qNJ9SLGi?i_i3*!cmh1N0v*?5%1N)CJ~sM4<HyvnAuB*~_w-3xP=V#qx)^0AP5sB%sv8ss<9XT4w!ne7uI(hWw0(PqA6H+?^(*qIF~QmspPRQxG}i&Feq(aSI7<=NPSnlck^x!j}Oeo{o<?LMhi>QysPzK4;+u!m!|g0Z;IcoO~q6GkpoX+YzjJR-YDl!rJt3+7zNXGTfABwcg4X9s>7Ql;mJzquvSg8RPEJC3Q7zRaL3VXau?+%h$<!#b>!sIa8MH9qY3-)(`MomZ8PTJ8Z&v=70!76GM8w<-uXiMdY9VgR|WRsAjq%?PP9TdCruE`U5SJ6}%FQ53-d`a_;?R1J5ZFicJQln;iEeV#-{8=d^9uH<>$Hti@}0}HwM1K{Wo8&UuYOfqq!H~<d(ae??M{JiUy&KEZx(9j4J%^F<8A)nG8F?P0SY)$moqqP9^{vX&V(2Mcmmxbl+)u@dK`_u(2sjHTXFF;#Bt&3s*kCLhoe09#Mo`I>@rsdYG<LKB&C!U-!YKC5wRymiYb`qJ7TPi`m9eJVdBxurB@d;qDLUS*Od5&+1NH|Rkwqr*Xv8qg4C7eXSzk}nR^1Xx+l)EgL*;>W>mQ!55GH$N6C+7<Nyy1fF4iIpgwmp;k$G&duX|KSPK9NEVP#QQ~sczNy!w70FahTB8R{Ed`+i0Ws4EKfxL)oI@ZbAzS(BMpPF3|WG)Kw*<h#G;;IvFRJOegb}+ge14RX3Q{{@efgJ*JW7eB~~Ze#%6|8{6n;IEm*M*oVE3<T^98atc*tJrscV1seEK(+UX#HO94L2Y-G16C4;u5*6{%GBahEZqF&g&59%zj-~ifF>S2n8IJ#7TfLc&PAKjrmJ~cy4=ny67r|c%Y_LEiEm9Gl05_ze%0ZZVXBPWpE7d6JlzDUzh^=AbBr)_5W1w+l7%CRp3NAz`>j}!XkX(JzMdOn@<&T$%89$tdxxRuSXPj!YRn(3wvu0g=j;&L7*RTAZFI>b(!DuP^trDCxOmaA_i7rN%r~QEVL?y}-g;f}rn1SGo%RPxi9c7pkLzkT-<a7YS-bbo#auF&UV~vEYtRyNBsNgiHzBV}%%-=PMD#P<1Jz0{~KN!KseW@qvi({v<uAqwKs1vhfKl@IMVb76U2Xb7pA2}yFx3GxX?1#|`StL1CG0!$Ti&u<SBTHgE3N6dPJRYm`@vaA6teAq=WiirZ@WoY8-JcQH0n%Vs<)HKL1Bx<IsIT<tp+9it>!L4j1s0ILCyESX``mm!9eV49FNC+5!5~$>xHYFu?kij>e>8dvcBd~XA3awkC}yaEbH{(9&hC}I?B?oa@Rr7+JL}De=3QmWhUoEUwo5TVnX0cT2Xh1wZNLL$A&c(qOc-G1Ejj?vhEgOUJL{9uk0Klh{GmEz!m$EOLz&t^>B#Q(8!oRq0NAt>+c2{@nm;BvP(Ssq^IStOfU>5Ct_*UxjglW&;&bz@)ih8BmpsD4_oV^8V2r_-c=iqa5mOnUTgM7LmrKf)yI6R-1(dK7S!{t)b%yRD`|*YFRd5RpEdt=H#Pxjf?{IhxgI}}J^l2AzZIuA{QXaSGjNXUic{2~2mb{w|9)lD<KGq%@iRozB{LxeWi*Y=|z&yLE_KRhrhDkfRKv0AqMF}Ar#jQe#sNzyB;AqV{Ph2N}?iD0)p$0B6xZtO;Iz4&-kX`Kh3r4E3vwUBzyj7l*c=R1Y4i$J+Po*Re2_LqZe{#f{uo;%jATl)jETK%=I0odfi2%(cj1;R16UgK@JdGGpUV$^tw+|Lkujp+GTPm`8_{;LfmD%9yi<8}Z7OjMcBl4oLUyUh<*ZHlvK6wc}!<}_|xUz6uEKfF!GWr^0GPPR|VM+8fo_&t2n3G-FdToaVTMTTG<93V_N&~{c#!S!>ST6Ax;*EqYVUW>a7WE{;lmNAym#=g&6ExHdCjj9UD6W9OMSMOM(O!7R+p6hd3U4=k%@l-7i9hP|pMLQ>&`k7<yt2EOo)^=FeEFWTTk|1F`}`PO1{bmjxuIQmk`V2yYldF|U*hhSS<m1AA=fn{R`|;S6`T0>W*5Lj-yFmUVK(t|x;Mk!{dTP%E~Ly|N(5+it0Qg^Bb{pRbW4vKTwv)GjmyB|AA=W&%+$)gH{6Gq!(FsIjf^6ER!$D#C+|BRPl(N)1!UKyme)Si0UyAS6pLe(=FSE%nPekIV5j;e&`6T;ysmeE^};SHRxk!hCvxA#Yx=P~x*iKx&i(zoYA1JCw&f#X34|KFV%67!LoKIZZ7piKtCvqKcdV`Yi2<2IBr8j*upkgBE3TH<i!0ZmGISQ~@CG@=&xATZBUqXpB0YcgDJj7YI*G^>kb#eejuU|Xpp4*dD*ma*Usa;dZ?LwEnwXKRCzeLu-8_5!JjQ85#iE3qa$#w{H6bThB3-ZsD(Y976}vaZ^(zz0$G~B1hJ49#*+DY=WN?itozsCiOnDWeJL9Ma2H5!vt`4J!8YL)gqYN7*QT`X%T*Uzhhh|ofP+0qZlvtCmmZY}-$zO&M6{iaS;T<Q46!;&6ezHTP=M893@q(CNOY!%rcn)`{kWLpwaMv`V-H<f!*2=<@8pQu%L=PyE>`gPhJO@S)jA3F4t`uE!zc>Vpkt+J}i!>%iFk_Yjf=lPW<FVa@o#TjiQ^mZH3>(1X;J5<i?DC+YT;`Gxl5W00nC;!U=^qSvCeGV{SH0UX%&ow5D|32``&B_2xCqX!O@;uaNOvHlB`HT>(;N5#N8s_Z8t!8Wu8*5I*M&G3DICl<FYjTk6-KiS!Oi-ob3a!xA8#Mur>o_Z?NGcrI<EL~kut`tT#x4Wd}&}B%|`mYmmMS!bZ_V?TzZwv^kgby*$9EDG@m-c@119^yZ$uVG;Vi21a#?cq%gF|w(P%}d}rM)!OkJp`oAnBgM|$f$IQ>evoAST`8T3V(aEYztHXzCvmLmVwhPabr8);C=|{|VH2Zq{ed38vbzs51C+c&N7sNo9R$b+P_BxapyPHwbyq%~|TYMuI#s{oT5KSJ-V6)6V1}o1p1Qn9lqGDdfVk!VgCVKVRpltW1xI36U)T*G{K$>tl4WEcTPs(`&Im?s7NuXS53XJ&$|EcZn%5H4q4qnz8%69{4rB0Dm8Rr2ypLaVRi%WjYy~kTxvcZ|Xy~i<1Fjcr1fPXb&INzh=7V1%}Tm`*MJ%o*3!gKjK{DF<3gTtzHHfuPbvvXFB)-oquPG^%1g<9G@3oJj9`|UCE)6^0opdo;CNAK2dQQ6~QfdDMxzmO7T1^XFGoaCIFgVRgQ{OlQgw865AJwy7F(d0Jt401dN-(^W7HUs)1&$V4l2}yOB_AL!<Hr(5r=>1i9t!HTMA=e}vP~fYBArUvD&W8$T0KjIY4Zg=M<C6?vQZiK^*M=USXu5sSy^2IoNr4w9d;P;EE#2szC!|YdAsCArW1_?Ggu>2T?O=an2hJZ@nY;r6l;mKr3h2J2cBja`Y<9nw(v`s^(4pQgw!*nTOBH|sbHH6t`>OLfN`|7=@o^foVlW#wbrlAVSvmphf?{ZAA~Mp2hado0$c==H6go3U?QP(`RVEUc_f~kZf)dGC;q{^l84N`rEYS*TfB|=Po>k9D5zH=(7nGOg(4cOib?^Y|p`ODLL;<_jmQm$q+Z_!|V<r?2wncJXUjit{%0LC0+Yl2WUWQI*`sJX=vjg0weShdcIfm-g8UA#``5sJpgGe=701={6QWe0uhCODn+{5tw)A;`nM{9o}*CzlOlvFIY=i1C^2WA)e9-C6dHXC5p_<7N1cpcDSv1uSZEg@u6pw1<<4M1Cf6i(L|8IjWe7ZBYW9}GryZjq7ResdSQZ-HD5AyKHanT6F&^>1T@1UBP?S~0ZaKFY9tmnI9{%HG3|V(hxcS0)33tDKq?`M@UtXON$Yb?ivNP*jCnv=-5LoJM9uwLK)(8!{t}JqcZfsiH(-z?lVJ31aD4BnbS9rj=D(iLretSAJW7-oQfo1#$R*hLQX8(2hD$faOQ{uDD~tL3DCM284%^E^z2ao>TOEqlo~x3pBdw+v8*+G0mZysOon4kK7IAr~d|3CX)ul!sDcgk)9sX&YnCS|F-LY$8H9>B(=X<qUm5Dg<F)ygz7&2UE4}6)^wCL@V!CD-xrutdAP&D&$|Rt8`z}v!7XS16KQqCvtdA}L<oOn2`Gw2gGlX8DJ=k`KMT%{X{jCm9BwkTqbSp$NLAD|ek<4Jl{`Tlk%>HN28C93Z|UR&Dv2^Ej<tUOQ`a(UO%d>cC&v7J+zg(n<4RGe{HlDeQ4B}1mstXh=#?f;g!hJP?hCNUy;{yQY!N)HgFA#&KM0DfYUu&)*q~KK_ovBAlmfJ*3nalp=y)txtJ>?@<9Y5I>uB>R6&ju9COSCLu^#0>gF2~&0KkpdTx&D|PFJnMw~4-A6afQA2n+Ac+YU>mSfzZ24~ikY<RgkB*N*;!%%EU3|Fk@4RSp_yPtTOnRhOK<c-|SCD=xM-JClG=FHe#lWJk<{c#%%Us}a*@^8<jkWS{c~;+xy@{rRXcSdC6H=<)~Cjn?e4H{4SXW0kA*io9)cnz+wpc@<gj7~RNi93)~&f#TpU?J*=IPk<l22q#*M#WcG%NH7~g1(iAO;XzGWaHDA#Oqwtu0N!lcs>#+vt)Rk>kx_!*>TH(pLeB7%V_2`#pD}Rq10>#eEom(2e~!^ZX*FO|tV*D?YD^@jXPn^12I>nOuvNXkCLK~hSs?bJ2}H<;Ta*T^tab=_)a;3QPqLmi)pB`dlEF%1oszHpoM-_X&L!>&GoA6+Iy@BX_arH&QA}=c1f%PTr1KbOw1&cyIL)u(tsVLSgVqC#9XLq<Sbo{}(-GyjKg;RdN!*KaEvv~?-&hc33j*h)0$k^lsjv#cgjp-RKMydS#^u`oRLQm`w@mq61(6kdB7v&xlym+$wlVTwJi=}i2NV^|pIE!<w{ltQEP4W+ayTCeU%2C!_+a?6@5~5Oq2aE1sY^TzE5*XSvrLCmlU{R;YQ6UVw(GZZ^qwka&%v1-N23W}Y<E0H|1~d&sao+^RNq|Be<%7>Qn!Lg3Qf<a2TrMc!FQS{Z9Pjku@iWFmVXx5#-?|S|1!Yj2$K;2q8g0|C{4Dl!^Zja(nUp4yP5<T5&PV|Rc1#w<X4?fERCK-d=e(f4ZAmxJ#7eP_!_v;c1^~d2MwoV|J6;QCdE&D9)OLY1CPDVifi_MsC@{jgPS=;c-&?ID1=bA=<O&HC5>-SC0Ppnri@(Xb-*_SAp@Dp9@>6r3^EB++&mx}vC~>19{_;UE;S~!wH7lhYT=4i<{43&#Tc7OE?MSSjOd@*-i^<<;O}CnPE7Ys=Z2rt+}(9QY6aGS2=EAK1ft~K+>|L0t-5dyFXT_7qkkL``3kU;C-$+zov;CD5yddl$Aw`Ux#%S63W^Y_sT%6_in1zo+U5|0Av~n_-xPW{BBj3iaTJ@uH(;Eq2*Ymo(e{NBW6M~JDE$zI6K2leXirpiAH$QF5gLxgWjSbp>t_6r#t?#(A<X*L2Oy||SUiVKzPSC%hmdi6aGDzIaU-gk?p;I2<u2vn&~WL6?v7|)MOXf7;5!F6tr>_t?${Pt4sZZW+%x4U9`Ca*QJyD$h{ASvKc7`uYcNidANITGi*D+W+N;C7-pF290(7gSjmb<4aB0hPoGTR}G>BZsI+i5!m0~ULuIDY}l2t?sv~X-C&-Sy!5OX(>SYzo$bb&GJdvP!}KCV{+&Qlzg`q-OW81qYy<9mhI)Wn5`*g~R6O_83I1^dQlqkHPQm(Hb^<7D~jN*&w(Z8GrGI&;A;8o+tL!&>tnJq0a6#nZXKK8bI+e)h(AHac|&0zGqzy~-*q{+A}ff1yl_yrEwmW}eyZV!m=Mh0ugeCs(n{tOF9-C}eNzF)etm9!v2As}tE~xaI6d;vO_)#t1g3a!8aXF6PeBW6dk(abnu&48wi}{yqC&dQ^)Pn(efeg>i2i$u6C%Y*;wap=$BYYspr92a{kYiPT=?Y#gplWMGMoC~q~|e{nlLTFQ^`YnJ3usP7dr9nJY_-kmttzgW-FZ)e2r%KJeAGKiV(q$Y|@AqaaHx>tJBl<GPGbjAU3GR0q36A%K|-~Oi#qgMt4|EN$e(z+PYFb;gf0$-Gg%d3i#x;e9a(FK6&`VO1ke<rYwU6~FQ7*J?(=o#!wM1}10R%pbRz>7sd;Zbo1PamX$12$IzHd%`$k{*Y$yBG;Rj+__Bni=`hgxlB!*6{N)3ugI_>6eTW+u;G<$)X-D3bAMmQ&cCp!r+JltZ#NIl`XC|1jiRpl4*w3FC8aS^Dk#h^EZFRwJR*U*!at_YCEK~q)nAvKY%bNfH5J*gugsKOLo}aEyvFC7s^iD8%z$h8Y(kYO6x2F0%~-!I<gY5`A`snO!l+9wP#MJjc3yqTF4`Yz|zsL>gML&Ve+%eK`st`rr-v;3kO8E(961iYYvTG=|`sGB=(V{+24Xc00gxl#{8q0mmE6~rgKZQd^~Is(abg^T~S4=Mq#mF%G?*$947L0m06PB#Cre8aG$g*T;dlFL~V$@E6<^oxoVggCz+Qg*oPAg3N^%2qoRw40)hw&*p>-gb*o<}k?t|^=aL0|$~!HoN*p~+ylNinkPi2<at>J;Fl)aXeEAOZevs_C=js;bb}g015eKb$2tEm8S@pDTvWhbU57eoBBKUtRY|PV<ZZ(GJePcHMuoUb)!D}iWl@j6*(GsS;XdN>}Qu1W_Uk(90a6lM>X8paD1IA*j=-nIcFD@=hL^G*02^PWxPG-+|(TU>TP?UQWL2V#*oe`~T+fGEvgeB{QuAUxUCX@iKEtNaTys&4l?-#&2ma+AliU9dYJuU=AE!YKUiedyLuT2v7!RJn^&gXLkYB+>hAO;=Js+Ud3)N$Xd)zyPedfDb1e=mjBz1zB6ap#6I4Q-V5b~o*j_WL=pJE9ZmhQ0)zmciu+#fGw60w8X*XCt>CoPeku@um#&bHS1Ffum8c<qEL?5otr&gf_4Zl6e=-{SR{}&WmrZQHf$*fCg1RQyzw|cUH*@5(C<yyroYT2>-FU-!m!eLqR}1K=vCW=geWFpGxf1i18j%eF>H5T_?b2>tfR9+2FKhXQggWCmRI3VQz!|2$@fpP_GR!MgeS=ky#vI|HD0}Ch5`4C(|sXj9x|fmkL9^R8+AN2xOQPYhMboxcuWm0Mni!uY`kLEig%awRRLZOp`yw!fK>|Fb`7`w{x;)E@8-=uLwb*8H6l*Mj)}J)`!+wrJ~4}&_OLlr{$bL-jA^{tOK+7%4<qYdHd36nfwt`Hw_W%L(NgjG-gS|Bg*fE7%zE4lBU7pfk8j5@9Wo@o6(<7^sKTE1o{BOThR>Z%2b#-EuKdS1$^lQ?q*<Mo6~?sDZ-zYig`LC;G^N|95>{j@r<*vU#HQ^H-VFhmj(EW&H7jBVSuBVh3Xf~tw-?B9x|lZ)C7sIpMoy=QvLQRT`0Fussh9K#oQEAkWmC9V_blJw*EbVdg;{HC(>wN00rAxe98D90JD6EUr=$%BpybleMyXxoA$6wr)jyfl_1*(Z@$<7ilpWT5us-?w2+4zOw<<jqqbrV#+J$INMI&}sTksT2shFNCH2LMFD>jpQy-Yo|1r!=hs5*uhcKpZ(NNdb4uvMQm&-idjoNtP=ZB;sFv6%-s1A|3v2940|8_{+R5~~Ek11EUdasf=UEym~&zYT-N`IBT8)DN7k%0!5918Y9P$VvH!mpffG(c1^nTCtBRr2mcOJh)#*$dM2I0yaiIkxYs8jsf5+K1_`smH8E?w5(!O<JW4e~#6XYm5cX!~k4As6JG+N*GpR-p)rK2dg?A3D?!0VNC^b`7TknBvF+Bo~7sVTgzskHv!YR?Cadd%A1@hX!NIxF+p_Ng4t)HWNKRCHL$8l92i*CuF|F{nv}?bBkQQ@@n08c&l{3dg2bn?)U46R?QK<N@Odfn>jqLT)T5vD??}ke!<~j_!3GyeB;m9_SGMp#xX4uJ(5fEOf%)JoE8KqnF4b5MJL(?e!q@Evqg%kBwhQ1*5e*KN_uA(=n<q=%_Q*A@EM5aae<w;E)G+VwNFQ>L%E{>(pV-C41>aLzsL4kzteIGLNjfogH40xi!}xCe(TyUN%SvGxBI_$dNYRuW88SE&cNh|=O0Cd!vqU%HBdIPI_Fx;q1$BXb>TN+@N3k7*Oc8JH)zj#Qd@gOHe!`%DQ2CH?s!3NEFMh7Ux`mVLp^xF5Har1On!y$EfmzAxsQvpCR<%koNARZj3Fvm^>x6eF)#PFAZ#E@QRX`9r(C%3|^{YDW1BrpPTG{p^JRPhgK;^;JJPz8X+c?|yVcTAoGRLxQ;!<I6kCr5y|KO0FsRW_D)e3oSQzbeQJB|F@=Q(kW1LkaqgFFwrvXW)%Kq{ldpnnoJ-RGA~h;Yf5%=KKSUNYEF4if})j|Yu(l7)RxnLzQGhTr=>epa8+>O-2_yp5M~;aaeho`O$#C6l#b==HC_v1OEF_6iwFB=(**H^tg49#&dwmOtK{|F~hTX9wg_nI5x)atoLH7Jv@`8ti5FXDq%}xV8yELGgbc*;;0b%%MB(=t{O9LmaE)>toO^Dp@H`CtEIaQv~$#L&D1C{4@Vnq_Zxl=48J{@@F0gl+PD$xAZ_-BrG8kZBTp0fH$IaAOgR3hAdA0M%~>yD#&pdqp9rgJ@|fnnca*L`Z@$J%WE`eHLP!Chyy@yfd8St)M{R623L}uiRtx(-oFA=ze7?<KwwD|&kHL>Bc;j+bopECpkaC!2ayRTQ5L2^!{@(=Ms}?7@%3=ttCV7W2<sw+%ZN&BQt~aDg3IYCr-;TbY>$=0>Z%m5bQEqqZwAw5as0yxZ}IxftF*|ZSZhFZ926_yK+*A*3PTR^VGU$hbmFKj$EgEYqPoKYhK6Gx=XRLmShXvU21yZE5)xIEY#0q^1_L%i&oGL?+H>)^l3Zhp9!oVl5GuqDCY%^D4VLw}Vtb1T4*L7L$B>UNL~F&bL!Mm4?#;>%Itnc-x<Jqt`}`Hly;LKwVl5hGMdoqglAp5!*!D`q2kRHG?13jB#$vDk@SrJ9KER%&024vB8_g4|{TiwZ*>GIdnS72E&vXC4JPXkyuBL5YuZt5_d;s}1o7*10n<UhopWIm-V37f4)kg>MFRI^pEL~&D1i5uR%yARfkY;ZP7oWf}EQ06`N7QNQ5YVpdZEAM>qFHJWui=3JM~<8ll$=EnJxpKsSQf*ET@1h`RpGb|g?ujk&!}AYCRmWkl2Jm|xz%Y-1@3R+mV<2L`;4<DGy<)5kJCgGY8nq8AfMP8PMu_&bFP*Sg$22103t}pQ2~Y$&y!%2C_&N2uChh0jmCZlvuN1__Ya3^tHwSRmGsmSzo1vt!445ewC6+qG##u%FOkngxnphPSP&^=>(^_O0Qv7tvQ$YlK0d82s)k{#c7KP*bBswO6Ftr+uCt`|gS7x|Pr_{DLGVxS*tI2Wm+PS^uXU${C6^b~cLdA4igh55$-g<^j0_tByzFTq#>pZH0nyE<A-kgR0tQ%IzJGMpzs7m5So=-TXdO4YsS~1MO~-l*28@ZvsaOjIc`@KUA@>1sK1i6HK|T}=C10*2Nkc8^P^LwZ-RbJm5{xV}<M}QGd;M#|uGIp|vxVT!y~vKA3!pz?@t)^pjsX`k1tr7n?C&7Rhbap|0wNeO!9<06x<ypcb&oi(S7<~_WD%z<?ZkJB%GH1ZxUcg_)51}JVWTO>saRF#i_tBX<7=HK7m;uZ^E30_BsQOTd4E0<Eqjllhn@A^0)=rNY5dJE9;_Ei9=#`V#;Dx<NdL!X{3@0CK1*}dOT?EeEVUxrDAyc}S#Yq>X{kaRIwpU)0=jadh?(DtsqFE`ptJ`E1wzlS_8w8#9<;KMkV1PYGZ)a&k$B?QjAu|<3M$Ap_L}pR!4h24&V^E<`;_lqdT*TVu~r2n@6SoT4CsLys8{CZ19k>jiPxS98X>|S&9Uxi*fmA2zeiRJrOc+<k{?q614k4h+ph9@?~5HVR#3?xY+0DhVkMhZR~bu3+K(<vD}fK|Za>8Ew!J|7{BYbUl_lfpkgF?tz*w_jq?0Z8m+-ZT^aDe4WdmZx;ih!QqJg9J))7avFiU>AN{2T*Z*RETNNiAfw!3b61^DWWDu2W^@sYB)Cdgm-{2_H|Hdq}$!wqLlxX6_NA%oqbM$lsnuQk=Rd_aza)3^*ezTb&Aszc?R1yCWa{w+daVK{`Yb>pslgDW+?_%x4m1Vpl%8>0xXKgk<Z(9404j`i|a(L<d{llINX5BRQ2S!%n!t7yNLC8SM#fyr*L$&a&LpR9>*aM!M~2Gw(Tu^oHpGmlHNuN+{9%1b<GZrNrl>?GQo*r4o5w}kq&T=K-Xn56_;IZf|T(%GQsqqi8NBnuuUUh-x7N`3`L4%y3)?#Ohe{4ZfP4SDuP)#CjCU(E*8@`MW$aN9yF6Aa9ou-ra(l3sA&3jv(ZKs(czzTx%$eiI}g5e^+yt+JeHz|IC39G>Wq-+{S@g9-2R<PhPD?{rd;>qV>^51WvO4`Hzp898eGnSr#_KeA$YK4uIF7?z#+(NiI~orcOUcTmF5oIl+hdv2P04v0MJOj*zfmPv=oF!cg3_D8smOT%7bYB%E-ff>SsndK-Sg+`Tdz+}xWBk-uiYZWV6H1>O>x{?ZorU5E8frVbwF8X{%5|bqXd!vl$;(siSwI+FnK@3;vW`s7CRu|gc>BU5v#!X-W!S??YY0mhWQn-?b4o%V7RtaQ0+prG9NUuI6Or;$7yt~A8_uPSzgC(+sYlg?RljcyKt>w-kxNZuh33ZSEe1f!5kb-cYTWxx-Z(Ew&DXgRlv4wXM*bjy(jf;I;;i-GQ=Bmvhm6~Oq7@Y9-f*ynb4$6TMZ;)<n<bBkwj4Qk(=DwvC_vwdDR;Lg!Sm3Pz@L7Jf{D@r2z7$<gqJw?2{bPJf=Qk>kLG(-Z;3II$PGbd?Ds~wQ&^m#dlCaw1jgNmgD?-B(@ob=R=ZL6Y@+lUMyp4aT{?}hy=Oa;94cEv4I^@X?uo4jbfGgMev(;fzwi+GihvVX&P4bZ8)ptJUp0@<I8oYL8f&_dxtP<Jg1d4fvnAQ%VuS)8JN`UUwO!0V7`4E|raes1=0{##wW^TJ)iDIwlo_&CDw5|i-K?FgUI?cv!E8}{+nq)}w%MVJD#A@beXz!R&Kjp&G)t!}FL6LkRWg>2Go+WSQblV3f=hd^xz`iY%7y$rqmTwfN?^xdfuN<y9lgeHEyCalK;QwlHNu1DEmu-@;u}tu1ONEq)is18dKZ`vSUr_NxH)FZ>7^@E+*rw<`UayHQ)*k1@w<Hvj`IqN-z3$9^7LazoYm{Eiw;*#|N*AN;fQJU2Aw8*_S|OR`1U;|#hY~F(YQ!d)aH$e+dS@1>JM*_oYs3=!Ye}EqGH1&7HHhd}785piX=MdamTG(9mo5(_P<+?eL4_GgJG2yyE;1}W5w;{+srHCeB@@H>YY|ofJC!=K);Sf5qc#!^2a@DSqbruG>TC>ip1rY_;}*i>6oBFeB-|0%;moeT9x<Mx0b6EI0C!}r%_pl_BFWPFX8COZ3>Oc7!X2k@YZLD9J)+$}CHInSvadWLv>GC2{m+A|#uEgUYAIs{kV?EdI<CCa%1}ba+1H;sw($kA0th;!K$!Tibla%JqBJq{;YpBhZ=Dea^ESe%L55AFX>CJ}k})#w$|{dJyTDAdqC5JQ=R!r?%FI(BxQzr1qoYyHFlT3P)ric<GpOJS`=Yvos=s(UdF2!U--uWIV<{<ULS8{a()lb-6BaW;V(R9DcD=B#3p9GRmF-Aot%C_AOMBx4f<}{_eog~{B}_U<7YCGD&Rrd=#&Do(Y&5Cj4*kS|_nW#2M(XHmNF%+(k#V82knjRw9ko1!Z<N$~>k6B=aUU#8O}}q9FZGpL#wnh?6V9fQ7-L(kjPpcPO+BV-X9lWE7Btfs{agqD=})i6xCfng1Ummcg8T#LGr3-rpr|NQ!!dACRUeD9XodW1I`o0D`N}~gxy-NGaf2wD+^4lvY-N^syhLtSxng-1vmD#KL{6<c*{fL(doDl|-fVI;77YLDbXBg+)C10fjwN0T8li~y08RvbjaXG{t9(PMqA9;8<F9Edp#V?#Mha+EANuvY$xf`ISsSTm<z)yX4GlhRoiG=1!Naf$FaCHBl%H1MvA!}j`w-wo2~uo)K?a?q-NCn##jFgci%VJe+S_aZxutv$QJf953ItBL_K?0`J#{M3XPpHe!-{Y2MRDo$GiU|ZHHx2^?hHWPXWC}`oPX>G3tB|TC2Dme9;%~n`JO6v=9yx1aBNCcLlhRVRie+Ih9{iIRD|G=!k+h7l+mLZhKH`e%(pPJTh|+U%uv;C-}uZnRJWBBQp$stgj5>7@B^$)t|OaiLW9OSquAe9LLb5?L^R_f1q<sQhi(WBg)llhn@w*iw_TU06nvvYd-jxRD0`1f{x>gOB||FrB`$E__?x&TMv%P?Gb(SO1cMr|`e=1D<>gM7AcqY~+v3}xX^loH%3p>Kd6lMMjyVx4jkg;7_fW!*GGXhDn%l9EuzsOJhn5#dw`g!pApsX?5v%Qn3JFFSRGs~jYE2~K_9zKzGS}6Cm-R&IJU0?S+2L7!cjhym%7z0vd-G`}@9~{TH5GC|ua?mC?h$g#8F}wC)O&@%k(wpM#S!<uOsD(%9<qyk9qhPDKo|Lsogzs4m0?4|SR`0Zk(}P8Gi~>hsJRxlSan9*UE%`Dl5nX^7kW>$L0$HXKvH1hQUizGt!Xx~O8{__jaT4A$l62ekIZGFGqbZ751Wk+OXyqBxZ0=@G~6s3S2qcS)?HPi?b6D}L|M8EF}2(u9bav&`ZR2$%m!Vtj9j)6Y?v)5d$CVr(v`ZD_+`6Kg3>sd6<y&x;)XUun~r*L0_c{O*#yh3e2)OpheEfhpF@K)&%PAxndCNU687djlFTLv;j6wqRP#lQPMM{7;F=_Di`+O~kpseP;;HNIRp<-M)ojr9R2A6Q(=^tKB|vf2rOXTY<ZR%YR)D&1?D@6=%^~||IwvJ<uq)DxuF@FIhLJ4qX31D_i73Rq{MF4dMl{qEZT%n=w>Y%=U~HfzKl$=3nN`hTJAxn`gm!4jw@U>Jek?FL-Lu$U@1=q)3MG~%exZkA6A7Q15%&o>!njT^_kxE}N=rZ_#~7^-{Q=N9HX{ou^(Mhpj|BxZEp{-kt<NX0TsA`9;5uE>rr^|%uQ!W4yhR_T&U)-wLsU?x@0i5M)2P2`<s&i9e=iPo!(9tGT+w?n$QUKAmKth{ugy{wYDrRhtryQK1<M>E^@^1<+^}uj!2qP|*B<xw<GGJ+b)3@nEaP!+H)*8YL?2z~y|(}viVl7t1O!0#xP)y+RpwB}Suql{ccH^D&bogr-&fd$zX65?>Qz#!?Y|y7AY}|r0k8c^X{H!!!3b-A04AmzC~VOj6;_=AZxRgy+a0i3Z2h;MmZl(43ih=xC(+21UW_qtI|wcRLtVe8F)6^#o@*{B7>hoGn?JqnIZA7s6;P@afKnr4ZIJ)5&3tSF5u7YA6I>T(QsQwZ(>2kbC|<$pUNmD;fq5j(at<{V`zB`X@{z2b>f8)wu7$h_mWI%G0*RfeP`NhT0DuX}G{6#1wde>l>E(p3Z)$yg43;XM%Gh#;827dj=iU%M>7qHEW5-!=+blXeSO_7rWs$9D|KC}V!6-FVThl2qu1OgrL=Hz+L9HtfYVbebk&@_{>^o&HBc6*ro%z72!pQ?n)ON^G#p)76O1<^WdQfi5rsr-Ry@+vyP(0lf)wGf)%8((JIf69Xebp3n&-p*AhmQ2MD?yk%BGEF`mM_v)rfLl~@+)Njed`KBYOpS-`fAWC<|G;8H+t=uI#FS~6`L|BMB%ti)de$O5hvx;>4*lgmtP81rbohlueu=7*NE-QO_3vnpI{ET#;VEm1?PmrCX_oJt>Y{9p~PCTjF{@mT+;j^d;l!uV2ULK7tY>@bU+SuOiZ%YNd?0wsxg~5j=`5cekYE%8u1dx<xRcAdB7_$vtTWv{K>$L2^u_Y)3W`?Y#ruoE&IoogrDG8if6xa+e^*-wAY$2Og+ESD=L=fB(i3x=trqG(HH`VnuX;5tI~FBg6fBEqnU67K$ZtBT{8}~cz=FYN5~kKDLB()kfUzP6=2c!JPde@b<`UQVSK&gi7D10aa!a4lMV+9#IUluivoYFJ>FHX8_0#(#SqBl&&ZDFjm!@1akj10OgDDSHF?ToF5MciA*V_fvk=KrkO9p~I)yi><@Jd(Vkv|5^1&PewUyF|SGt7JvK_%^AtczQsD6BQTbnjh8_0cu@|Qw=g=oE#m!U#H1vSS+QkpIN$krd|<)&XK%KBj#8wu!==IzAO2vhYrL=GLdIyZ!VR>zbez?nzDVphSlNo{9zY;!~-y6Dg5xO&=p2uohQ86PcUo@|T&az;8;F=~8vYNQzgZ)U_CEH6)m)VnX6iUI)jyf>n@vOQ(i7Ymv4Tr#%YO&Rmgyx?>BHjeJ|V~+#NZp5v?J;Eb)tkpl8<cAgvFp_BLLK!jidfdj#0RPw*G-^xAg>plj*UyvqzHNjvf1++9SNgF_w~;gknaewwSKT(8IZd-%A`Nb^k4lMS#pcT>r0Tz9GVd6Q{_xGChQW}kV`KwC^D1qaZ>sWAwKQa}hAPBRU{3K%^cs4=Do$g|q>{dJXynvS-Z02F^oYZN(8KZerR_oaEb2=~d;=25spL^9bj_9CbSNI{)Im3nC%Hw7dp1};o=Za#VU8^pY&&u440myE1R)VSd=b*6B$Jc3tJc;o=K9423e`*!(cnp2yt-mU^1hNVrT@Fcj_gdY>f8FbU5IX&av5;<B4EH^tHmiDKJ&)UmuGy;Y{~KIbMz;p)P==5<J8V_yr?KW`{=RhO_XsYH7gh(UF~ap72d1sja9S_!X6I0TM1kFpRX&v>83zj()1B0W)QWA*wWgArOd1C&Vf>G!I#zZjx#}y!ea}y6(-{Wsp3`}75>O`#^8?4QosTk53PxnO1ju^Ex~dmhP6FTU)X+dbEgU1vg@Z-ge-h&CzJiCw=)uUmftCWZan?wG)a}`+_Uk(R11S^6ePGqw%bX+VBL86eDryq3+_W7*7WEZ4&3~AbmJf)dWh$<m^a(|uR3Mm@{yol0E+wH!X_Qi_KQEju#%O0+m16UH3>P|dQy^&EFEihUNw)5*`sNIQ&9IVrSx9RW%68BTgZQ4=_6A8;{zF#Z>EBqxyh~bI32*veT<hyMG6SxAaqvcJK5^1JpJf`;?T47CeBF!tq@Y{vkdJ$6wH(MO~>E2QuyTU!{>?5gt1CapQ?G;eui*%X~^M1-K=b9_Dy>3XJi^%U_|HqTRZAZNO!x`nNZ@FOXUep{s6?`SG)(lsNqVN<(47OI-o`h4l?whKNRYLP<4$Mu73NTA}K{AI2R7OI@A~P@EheO>!?^@)-wt4WqL;?xvpc?@Xlkkz7YB^<UG9m^3uyQSOIRp4VvaK!{1oVtJX|8pT*}BdocN){qMti?5$R!X#IoPoR$J*t<Vd*Z4r<TI~{(H2j8BI*QMuXki+o%`?2!7I^=bc0*0JYt`bd<7AV7AGM{dS^bb6Yp$mb4>s*_s<v}}kVE{5PuBb8_>^NeXjg6Ogi&gk-&GNNokYgh`f(k_QJ?{u9r#gQu?R_7J>_dTkm5Eeq{>dkn3hY;L_{7Irj`&!-45Fg&o?@YVRoV?;bHM1TITDGSE6*ZKvT=^E1R{h#VnmkVei4l%cvhNA#WZ52`;sP$8_zBMs?EE5?T2{}@0)chv`~?W5j%4bU+r!{a~Gt>v68}jxQG+182Me3u!0r17NAznK`Bx4WjplaFiQF?gD*=3p^{#YH6cfdFB6iRVNO3qIlihcjhJLD5Pde$V$H`^UA$mkpuF$S2=y~J*l$x(euh9NPN?fV!*rD_A}?by(g{SxU?T_RB<oEc`8M!cTw&m^($<JZ*On0tmwPQ_PLqn6{hnzNss#S?SbV<U2D_;z(H;7e8*T<;k8vxRc?a7NHim}%FtX>fn6j}f_^LI2pk_c^A+>}_Nft*?gj8e1Q+Y0~m3ATdAg$ZLLfVh@R|WG12dE|bg*#hh^Kos9@M*|mPOt)*$0*@r&{*2+gUSM)If`nt>wCGlwq;sN0bHK&<r7m#3pLAmZs#gvx@l9$cQsqEYe!K_Sb&vM7>Ek_cnz}Ll#LsLeJmipNKd%hcJ@rCgMZoaxh50}nGM%;Wfw2ozevRKRR?BIKP<ORub;4M<toK2v+@ySE?pmmoN)zO8f$sp9mIsXDiP#?mzY;QVtPKgt(k+}WokyXI|N6p%$M?e9v;TPt+G-%i4()1VZYmgL$mW4dN{X+zEjCBVx^yDrMJu+*(jc?bA2hfELHs?VoIOS)Z?F(qt`Lc(suHH!LWaUziRKLs*pbE*8O|J=;zfmK)leU&eDj3@$AiR8~3c&XXOwG%g-uBbuYucX=!jV@?d&M`T>{=LF>{ffMI>Ggwy$pG+R)FIFBrJc02<H&}PJvGdVHz>O2}7BB(^T3@O<(B1A0fYrl?lYltw~Fn{DKR>6khENao9RwMhisuo~fVB-AG8N-2qdEbU4O!J{UFaFBI;b_`~>Q|rKP%!7MDu$YuvP(4R2N8H2kc>L1Ex9*XLs?b|C^>aUsZc>Me5)UoW77?U7URg=i&a?(3RZAsMZz>xJSIuB&!<)w`S6B!2uYtHw#uD}A)u4*(?($;4GWG)q>M0MQlWfe+*FdJs#`o>&)boL!v>Vw1Dpry6SgMlUN%@SPV7etxawJvf`Gmsl9KeK7G_FM8+@xcXR~pYfH^E9?zV<TT6<2$$cn?>@NNfLfdI(?M5MI+=<tamhW*mCwIyQ#!&9;3)xOV1mc;w48c-l?oI!{!#$>o@N}Aow;IB1x7dIab_QT{18jydbo*eFCnUg3ev&UX+2%|q6cghL7;_79_Rl?!1`1T;SbXps5d?UU$y+A*(V$oyi0yJFtAgiQ}0GM%j4&V7nAmP8)&iapQJ;>Jy(O0ch;MtI{YGq1P8U{?3NAIM^pQk8_j@hO_FE9Y5I-nlumC~ov@Z)8<p<d&_Fssl3axZ>>QVesmhCW&hPkh6pxuxc4q*BbmkZ4+{;-9Vx=yBzP=EEC95&n^`&4USgUC1J|PGbl36!hQ$ison~IWUPRIglg_3=9mwfV>yBSzW`&@WCF`-hK8)7u6TdX|aE>)>;F=0LjeE%#{6?NJ4h-pc@SGQaMEeOafm5k*?26yKFbw+>$!4#_0I%T4GkW5F#;e<5|)iIIxZm<|ZTv7<~-r=y)bTAc(kLuAR8;>Ixz)xG;K0$1<0%iQchPlM&IxM>W`mfmdEg!8WZ%TB|tQ@R~QgTeO&8qY9I*EmezSZ5%S8QWeq6#B9js>&e))l|psv^3<t%R36MCN;IC$Dqd(&fz>q{a*;_?U2JRoP_(@>{mf~gkQz`!1eJmUVoD8$8tgQfg~Y(Xz|e=#Qw&b7uJY|vCjGVQOjO>ChsOUXAYd7?0Sp$Nhr$Ag3k6_71Pl&*h@_Mu!GT$u5GJGA&|$+zq}NQNCvo|><^n%h^1?h|W{tBvP#uc}CvqN6%4p6bvOJQ7NaJKIbTTNknec$Pcq9zZqd`LfPXu=Hkzt8|1r`t=A5upK@-l}B5g0rQV1R)6DwPKrG}HkMAeT$R-X}2t!NMFZ3ruKWJRcbk2M(5&awBH5@NVTh9U|tzgT|xL0kL@@s@K3H0*#EtPY0DEmj)l4*L&!Te%kKpr<cEow@}@eJ>N=PzW#ach-)48UoS5G<J0up^<S-P&WD@+?7mVl6E9iay_YuQ-{E(<FU-ef&s)3v7yI+MGp=33T<la`epkoNU)sMqQ4@O|DnGBb)x}JAy#93eU&m~2zV_6``b%A#PZJ$E4_E)<T}FIgOvJyu%jCyP*LLRAmFnq-jCkmZ%!+H9^H_H+uHRhA@42!a4HtT%?_TQnKdWPQGA8%wCF{SkCpNMtUcT7T@z`?7?^%cSWw@XxSLNN2<Ld8ajCaVqqxg6zUF~l80S1ziUQq1V$cfz-qI7nC=bBDP7ki^beUWc58_)8()3b2P8*lZR1=I?=Dbx`qdcBCxHNE5a)2v>M2jN&U?d^b$ODVuCM&`siK!dpkV#bc~VswR<mxXM5r`ncMuIeTtd-7}?`}}o=V^cy09}5<iAt{x~B;j4soA7wSwaKZJZNHV>W~#QwRLi~{x02nQ2vH)`>r@vUY8Mxa4{i>r!^7?_?}PoSfT4g|cAK9aZ&I0{WL+nDo+27R9BAMiA}zhkbHtq2?57YL4f5F?02|GrCA@a-H<G?;DvoE44b6p4taB2VqVZSWdOdYW5~&26TS}x8og6P8CR=J8>674K?a@l%p%&X^<viFGuQ<tEHagWM9izV7D&ncu^6vLtr7FHX?)_^@q=ykL2}_WJ1J%-TaOhLs;!sjAv2}f8+gj;^rFS3y)2E%y`s7TLzVdTotvm`11{XGq_3?Pmds`h-^@(35LdWJD%wja0#{x&I?xyiG@qPcb-q9D@H|0#eJnZGE0Wq`k;y*?MVih8H^LSw6VCi_+1xUg$3qBLi#|Pf!bsmus>!Q>H5I{T@78J=g9*5%MoQ;j<*_fEPz>CK&7X`4w2SgEZc{+8^(!E50EQo}vaS*sWCt`uMAUm;mX^~+T@qN0B*|+^XXaF%V36+%V@|exA<oM$T*J!>$yl9K;h!k+CIiXUE1%eD8&jQb7_wo8P%H|Pv5vR$BJeW|zV(T&7$1))9EbuNY04U&D@H`Zjyu_J(Ayu#N^6teRRU{IHR^-q(#Syx{XmM7O!pKl#)X+XJNFk>vW%n0Ytj>w0@UU<K0@42M&rgb6(qlA%((jJ~xx{v%srfg#ipjHSyD+Ry&zXyZ8#rO9toBf4BBHI@u3m}^&xDW!B0eP&{z;_AE;AcD{^PH1R7p4AQiWh!YC2*nRbO47mTfSahD+uBMJqj%Z^Fr#fj_q|GBw&oRg7{qN|d4!4NnV8hS8KF$|QqLMj{E7FHWH*2uch{UM1_pKq{0FQWDx%wTgNT1CVkTN=!5w%6IA{+YAOv+lo~}k_TwD8Dfq6B|CA-LOJ1wHj+RQWik8XSH2~^ppO!gFa=_UUXohrRoQoq{=Fe6;z(ENXf_#5#D3+nV|wc~ylJ1P8Q<T!YObl#cd^M}?Q<ue@y~HgcV*;W&oGNEy*=kY6<;B;t7|^khCgNLeezMKhR8z)i$+Scb@b7DE<ItP_-2xGMpEiS_jQ%Oy?YVW8Au#dR45T76%8sPKokmu2oNApB1kGEK!CuY00t5XDi8nyfhZFy7)T&M13Y*TIf$rW5W#>5kO3T2K%j~V5CkSvNPqw#Ab}VZ0O0_Nqym~qun8z|5a9sAg9i}-5=aAzdLV%W5CK6dB0wMrMS}h+?N<Knj?8KnHPv2aHWnu<e%s{=w?5}SqjBeU*{<h&>$=S<krs36b@Z-52eOU)bkGOgS$(&bc-`&kuQ4|t`UxUCXUR$Ou4_C`dofc5?P({@QmwO2>4=&4C(*{W2LS0(^*!{O4O@<fw$Y9KCGVnMq)B?FOgGm!D)WG?zj+?VYRIjPd7HGym5=JShiMU&YSQDRh_e7rI20Z%<{`ns9|$BQU6s2zL7^9}eso<|ev8}9Ldlruj<s?tb#{I9#l)S=IWT+4xR@B}S@@D8Uae+}X_N2UTe1}oXZIS9NIR<5G2^R##e6*uyJtL=%@MJ)X6>{8BE-ZCnbS_9pD0B+E<?Mzr{62WtY9{(M^&%en3}2k%Bo5eow01}BvTg?;;9?XuhX<W*W?(CY51Vt?(?>UD;tJxz3W`*U9WZ02Ghrv9E{#$b8j6sI&5>ZYUTc#Qd^yax$RTuPF=eoo%D9PuH$JT>n?A*N0CmrU&Bu$?X~{mejl!BMt`1dG&c6~$obt|JHl~|iik-g6|~hMR`4@Tw~tQ*pV0d$%)66#LqAlGSp{Rg)?C)pUff;n)CMsugvI<lg2d<7>#V6EbL!GXb)OuVYO#ldFKzo$U1(0x9d$unKxRR6kK;7Zz=G>nUzd8hp>(~S=<)K}lUh&pCLYU!!Fa%kte&NEEEJeuH-Qpq*<G`Tw#UxPa>tn%?CZLjXPMM5Q?o2A-@8bzzK+ZSivu7JAQA|mKqe9*ta+ac)wB2zNox9v@550M6)UF+B?T*(jD47!&IqCE0~D{gQj*ge8^_a&Sil36Zg<bpF;9`&;9Qhms1%hdm9;AXk^tjC02msR$>affG#(HGG0i&!LQ0hjkR!B6DbF-eh@4@djKIJE1ON~K5CG@k7c20BY41MBO>XzazraV1U^K;Yg@DL^C7s}=P+s9i9W>fP0t{cU@ybrgZ|1J|0DWY9h?1Uh>Z~*I;>!YJQsrI~{2<{p(^ME>6wX;N2IvYldTiRO+D;&9p-9DsrEfWTd2Uoi?=b^91YUlMhC=giA>Sp`z<~R!RpLplYoSK#45TSfzqcn7nom*<!;(*dAMF&eV=GMHP;jxq)h~q2(nW%)RsR;e<o%2aG7{#yD^Cn+#Wuub;2I1u&Q)DSd*U9Uq>=YH)FS{y107L&#sw0ceCV;PEQIJn-)!fXsp<jBe|;{&>?lk)Ai0v0YA=<c!ufHq44dO~@_%nigmYKlLAwyXmBfm(9Ey`lzmaeLgYDT=K(n#^C#;oGz1DslJ?`ZG>g(R7HxatBu0At@M&MZua{r8?diZp^2E%QWH1NNyj>zGa2Wq1+z;##k(HIxh%htWsXyuhD+D*dmEBZoGi_45!<GZpWzD9T;27s|+6aY&IN>*gz;%jQr=|BDqvB2>V+njGew^=3+FOU?F4H6sYm*QA~k3BEt77^Je5V|>0i*u8xLe9GE2Oyj{wRk-)rSmrFYpai1Hc1FN0(gHc&W!yp@R8QxcQA#?Zf2k)?My(g`6|7(N0q2I^8$T%8Y4q3y+!~cl`&*+xS2{elc6^p;p5HXt~?(AdHGqXIWdx;wHRGZn$Q|gW{2HcGpIGWzGG?KJVY_zUfcZ`WpZ2}JNE#2yhc!0GOGe~70Y=6>cVnU94*ipcHA4cpw^~dOJJzxrZ+DyaT#Otfx7!vnElxNmP+5WH7GbPRima=lU~bzMf|Hl8UQIaau@q`mYGGh=r19{R)CXAMAQT61Nm1ZImDeq3F?geJ`{C&AV;Z~8c&}sQm(`X-pFK9LN^!YmHG{XkiOw)rHUCJqpwZ$<;k9dvgj6U58V`|E*s))X{{$jdI>-#ux)ObB4?W>d%64+Tnkh7K~9u`a!5q!_SE&1^&9WR&D!!Gbl3W-?p@t{>=1Xki^}PNBvgSVMg_*O2q)w=7ywOzenY0p2#=6a1*%6oh!0i<6<%6sIel^8@~n2eFL|CV4(^Ix6nw*_Hl$=3V8#L3(#dYzw>}7RDc?b8s8u;}bVR9yT=Ms)qgMkBkgUOc)L0)_pO5Vdh{)QlBgTmeLL3U~*w)$XsH|zeUZV2?-ns1~8wOk&xlXf{{Cg^Fh86fyAxOjKMbKWxKap{VRdZ=78+iZlR8F>CRV{l13IB(4-@^s|UA-~62Jl!#O(USC5FE8~qUW>mW6Qd`l_%+K^uK>mVj+Uho!mq7<Tyh!OXMXQ)RkU|j`SucfnZ=Cm@?%R*q0syEEIN;{qVH|RG-Pe7k?x7_FyEWsL|j}KXV=s&0BJRiG-EJ2{9KO_+hi%&L_OuPedI<g2hNFcN&MXefr`Hwc^h$Ra(%8&hU~%{-Re3I841!p~{~d!R@cRz#yplSu~q3?xZaVat=iP8w`dgi3)%dbuyze2uXMRK{#ziK_?tg0Ip@dh({U*mW}kkIO@^A4+K>+(&Ar&grNOUJay-(>c}Cy9z2H>2A!!!#kmHr;j9e50Z=l1Uxfr`X*#j~iidx+%@PD>e(4?+&LbzU5cQPOVVewLq*g$}E2H>hF`E<JS|9Vcg2F?oOsK*<#-V0Y<Z1(UT>zs7$m)%#pJWx=a$pv65kb}un56DpHmW5<R+z#3zCV@m81o$R31h?M`wPBJ21Fss2MfF+Z5Y|%WfQUhHH=riibNv=m#}TLn|Kr#0}jS{o%M|7^vv6w5@7!o0`Bs+NMU0wtk>^9c}7HP&!UCbDDIN^+gD6>wKy|nAW;`E(K2;s-7&dSykdy(W0K3U<mP*tEjjQ+Zs=9Z!C;RWr2UIY`tR2b@=(*(n2wYRW?+J7#HOpobRipJ7X(~9svUP}Mg+Cuy!!K+2_Z;(UfWKIJ2@jQP?l#kQxL<eH%BDWi+MTZMP21<=|-kn{a>92P!xHLaogz5<yE!3psH|ToVw2A455yc#H!PBD{;5y0>U>o?kN`lO9Kl{^*`Wuax=fMd>8~G$^9?eA)u9sAYDqlL`Y3rD<TGxqkFD5;m9dtKQUj%C4AtXx;`$#C4u-BrAshPLA*Zvb>wuN<V|^Fp^CsBceV%Mv~S3y-rM}@{95bR^BCya#?zUxWQkf~e@3Del`Ps`TDU%B3&ZFO>{J9W2r2+OAOQRD!K-a}ziYvbqn{lk<+I$cALM3lNG79pcx@F@gI#6Gqo{1hBu@tGyyixQ2OA3?<E2pNX%cgl=hh!pzF`J{lC9XxEP^+wz-7U7g6oMvQ|zI9=C;Zey|F8d;!iG<B{WnDRsKgooC(cyR7uL?e3vu|?L)FhKB_jbAZjEusooQtR=v*CLuq5Hp-PVS8!4^eMHJ{RkceJ1o{^cyx0>z_{6xe`ck5T2h{+GAVR8R^>chGku;>NW8}SRA3LA&ie@!w~KE*@ktS0+D@+cPlb`smCBqzC0D}0>A7FVtP)9UWji@2`=?w9d<^vO{}h+xMO?WLLy9Ol$)emh^b_GtMV@hB;tkK1>MF-2vKVnSx54_4*wl3!-o3G5>bG8V>IP(7_su5cg^dWPDFq24cD9bkK4DZ~2Yc^%$8-Vl<8%s(hYnV3|zNkmD=`^kg>AsP9?+(W4((_Ymf6~yzO+)lo|4YilTToi3IhZ({di4~j}Q%|dQez}yJz5j@cPt1GZ?Kj6?2@S}Bm7|BYhudJ_2wLyW{;WK2V@S4^RGf^}>Z$1K2w8iD3_=t&E^?~SY(<@&F#Pcypg&XrLXI>ZS|aH7&f)@)l4wuC_^iqNY>t{}TV$pQ950PsrGb;*poj<p!RP<gB~R^D!7*b3VoUb*=`E=CliPk_D+$_a!KK;zMKfTq@M50T1)0sms=5|b2m!emYaT}@3drMW;h{zLqhdDAwQyvPyj#MXzn)FYs%nuHWXEs(L#~eOaiLO?Wb#MAgV6%00c?H9p*7rWdA_X5pycZGqQK76YHOy@`L+WrY{8OM6D+H{wdUwWjGE`7DS2#f19uS6vWkO?1D*d!&=FkP9)4T6IBN7BvS!dj`c5)CB!6N7aZ$bsqYZwzV!hF{XjXlw$Tx&)RsD6@58w$pX9^&TY?3Kb4LW=iizrToP#A)*9;-l;U_UbuwvZCNy-$yG2i{4j#R^E5$#WWuW-VEL(7P_WaO_K+kiEsp46c4cvRR6srF-zN$^0t<O+wYVl-VbkDiUtY)O#gZhNid2miolIi%dg8z~etxouq3WZO`Wv1W;1>-E^SDft}ugaGJB0ar6@gf}A#)9Q6~h>9@m!)X6^D2R*ung^ym4hj2+hx~q@<T3hi6BeN%@bv|DoX++w`td2OWUiloxhpz>!g}h_DWYrfL24Y>cq0lx6!2eQ6&RmkD@N0k_U_AsE#d2Eu_O}E8#Op~sLxHaysJz8Q4UOmaE*ptlCDN;Bk0~i><h_OFd_fS;FDH<R?X^6h{v?3j%FHOWyI~p@N_T!cm87)PEB!$-M)kS?<|aMxkJN7~)=KaHX{t;D$n(I%6%Rw3<lXm^tC}%qV^Fe|sD7S_0!*MtS>+jW)sj;Fb?kuf1loWx<gB{l-~LiL5NW}t>S9X(wJo(A6WFMBX9+q5VFzwag+BW&&m&Kf#~tfnK2C|pBHqV#cl_mZ1wA0-c|x_Kt`(4He{ydO!wNqjn6l2*d;>s_f<i&D=QycXNwXm7rmQOQxl{RMvGDn^TynQ?AVJu_Z*QIFe37D)+Tw5~3Xio{S0WkE)Q9=&hZdZxlEG>-=d>U14&nv^-5@2}8Q9|sgp~L<jveup_Vh5zDINfI3)6cj86#fOJYXW(gb_j)V2z`83-bzBItipT3S8Gmxq(5FS-<Bm3v|(Qw=fwkwOo<DCg{Y4iRS}35q)3j3Xl3n`3J-RK#^Kl9;VRcwCAX$jtvG<1nE~>@!X#@vZ+PeVE0XMfv_%Fs|qmv#**wnr=LpT^G*3%AqiomxK;{QhMUo5@s_bMa3BTNUq6k-{a`lN$nl<7Wn(bvIYL2G-2{K+T=>+H#>%}Yljm}?NU9eDG3Qn~Kw)C*l8X$dj|hx2nTl(GL+mn+t(fTz{021?M@gu@*a3&%m(9p3s21AM6GEL7T`8vLKzRQq5D_8S%K!$n#gbJ=X1q}Fj~sB9f@_UFZ3I-6F!&31`M;%b%GYtwHKtXvf>hsIF=2TPF=9K0KzTOeYIHuwQ+{LJvX(5V0jpi)Lr_owJN-GaFy-MiR&yAm#z%OFf#e&rpuC2!iq1ri`1XTHFh?csdHZ96U0<+wZ!2H)JaV3k;lnF)0#OF1CJaH1To?(0l-Y=Ghyc)J-+dh@hxP1cwu>^=K!A(6>>d49vNb-zEZ@n~xk%UIvWziSY-ZiP720Llb_!k)M7@LMbh~i~y#G})u><RTvfkL%g70r+{mSq4ifRVKT<YtEsjFn*P~OEgi*McV5lgJRy>dKaRlI<=3iO$WNO>~!bs=#WpEe`JBU73$l0o&Je9|q4i%RJkg~K5_yL5KeIgSS<z0Ry~fUVm9Q+>}{Mt$;s_GZApN^_3LVHt#*-J|>Bt_IN*`ILh>uy*dVMTAcGu;Tn(1S`!xj~S?mnRK4ww^z|yx8!&tVBmSP2tqle!|sk-a%cY1Cf`0#Q_?Fs_Z(uQbvhQ*<7+HmLMneJ!=H4=+$08DWNL)u=BL3a&Mx4_8<a)^9!yg)5j9LsdMZK=9dTK>**u;nrg}ojJ-u!9J_Q~*y&!^{hM6^hKy4v9IKx=uZ;No@-n-#W+^L}F>oPbAlo}2WE>Sq-7(9-|IM?39l`A&lzYlymCGu4+Wz4KI=hC@LM|v7$yM#`#Mu&ib)QQALt!hpY^sv>`t9>sIE{LoyFqCF$tj<MNb?lf8Uvp`U;lU*NJRoerh&p@LS(}4P!qrJqck|U@x-xJ{8ww!_pQ>lqt7;>wrM$64glgZY&TuP&g#;$03npv*R;x}0%AgT##RT^s(+6iQx4Q&<MFoE_3-dVB_7G+&C0J46wd!>GqE)#hte^2OJ{=_dqUnC=A3hMi?uDD4gX!1M{#xlSj`0GKF}sr`+aMkRX4h06$R#-){fLc`&gB#yfnNNd9?J~}bvWsMaY7&)prKl-S!d0yno^szB!5SSIuIN^_`z9g%W7sMul-!(T>JI+UA`;UfI_3Ta4h4}X=I4a-wPe5fz6oNSPIVryg*aIic26=b9@I*Y+U5W!zPTOMmsjzPJ;BBLUv^8PJF9h+h{4t_<f734jiRc?4fv6%wg$<ETn<P@I~_P!UP4(m1;=CwR1}~ItBxtd_OsKvnDa{qj6o%WmAy7GZwc2>J2w_c6^k@xP#;<yXI!FiNl9+ob+{LYGrliFP)bYZ&<GKRsLrn0yo&O%!Mwx1{FOCr~x!OG(Z^yf7Q5n!+%qr*XyD>z4!JqJvP&Cgn?j6e6ftf*ffaSZKJ_FQ~a?vMPM7m@Bi?Z?$p?IL)rrL7+i}RHsV-+@e1C7%N#0FFG|9c!S$6QLoPQUcPRBDH^9)Ps_`j7S%~hv@Ce)4FknI-4)=jM9KT#5FLat;@NCduJp;ekz+qXogD11?Va}_MIU+ja&h!y^<4xG!+&U3#iK<lWS8-n(JP6Wr0+(eJRp%cH;sSUpP;);*(-j_9x<bH)>m~b+U)ZInqUM?3LCD}-My|QcM}}$4B$I^rb?eCVq2xz1Bm(c#23|$DW>bSE&!J9wL44&?4O;KW5DKMmiM<W56({Paa<EOz5022k4tWDXRQnn~o{bOgz1Hs#_6JwN)F(Lw2qGtt4ss5JtgwS~v<;%|?zYa2Y*83AhnG)bGC(=w%j+5M_ijbN>In^2-DfPFgedY$a1eGZ1|Y0)ZE}*z>O+(eACpt74<nHW6hrPBUCIPJX3MwKX^02gd(T@eni8aO3oA?&LH}f%7o2+L0J*=<VQ?^sKNdWnBMG`{>WkapSHb~RQgL2@=4Yz?D!`I=&42`u&luOe1!&@%ij5q>7Ri4`Z7uwOS$g*Q+m4~iO@8doZ!Ev-s~)#Qzgbu8Bj~pZJ?2R;)I`@+2y>N_T+OMn>JazXAlwaaCFyTUp8AAt`a;hFMfD^X9Wfzt@ANHin(IEvJ#kbHy=)sM8e$8c>&f~jx<kTQC1LWT_*C+$KA$yZ!$6yJ@2$cokjG3`+HxSvCv!sX7wjbhfHt7kj6v1|F}Aa8mB{Lcw*4Xi{(^JT4_^ohG<tUX``dV|{a)7M<$V;b3%Z%O5qxa{>b!=8^_D~lMGRsJeYq<mozH%dS_m1ze+qBWCcZ&oN*fvgB(8||BW#lX-?1*xM*}s(M0%$Pz-xj$Qrdwdzh<Q>-O%Ju7Su&H*xQM=Nx7@IrPT}TtWdlsvQZehiG1bVPe|b1lel_(kJhesi0mregmtC~v$>#B7wz8{@^5QD5@|^<>RL2i;n1Mr)^6uRC#EqAbf#j`p-04>M&VV@W0`UsVGXDL8727`_aNhkp-i_jb_D~u6fm5)Q3@3}#fpZKA+htaS47jc4Ua>8(>%4wg+d32UTYw@+<pz8AbG1~jppzA`puyLBQIG~^QEIJ(9hs{rOx-kwrNxmNrt8@xO)i8yGd#;eDv0Bgtf&a9y)PYFcBS3W{R3=1jJNw`FL4wbbNE5aD}Zpa+(M0qVs?%9-yDlS6S@97zIkllDV#YpweX7qSoX{&!h^D?|@6)AOcSUEI4T!onma*5RefhwAp5E2CinIPf#Mtb`ziE+<x>(y@QwwJGp(pC=M9m+t!1`O&6OprfFG)=S#<-ji*0Ze!u^3ts)@b{i{WZCr8*2E}}k&>UU7{;>N5)Nyl6I?tf3`Wvp)sf*+R67Q1UnZ}mL!u(93B4`jJfR@pCbf#fC%&Ik7!jes;}SF}+<5pd{*6(mdIn(@k`E=|`nN!Gk^p+vc!^n>O-k6Wz?FtgjPWmw|opc09$fu*gUde8BnA^%LF(y(}lJ|DjTf!+%W@wsf>F^~hzJGaT4rN<Mq$QVc@boJ{Ts^3`Ouy3xcK=&J3xk=H-XoT+ogru1;(NXs-sm*EL$}>?3fmI19zlvXHb-*ckS<!K^^71sxVG{zqo609W>F8#lI3eErG%y0>s+;qmT|&t6mXu7)b1H{(lYd7yazGXeDkW5=4bD$###5aBoL|E?@g90VXt(%-Hzj)z(6a<g-t?9-KHM|ps7SaK7;!j9U-ETY=ZGT_=0e&5htmPLE<hpWgC9|JHV{p%xMe3P()yru+k^gDMD><>`1C(JqrfsWOt&6DVwVB1L^D=bd<<MT%w|^`sS=0#*EzBmLp;!yu@0myNI4g{I@V`YeO#CFs21O$U&&;LRX2N?GM3KiikC^v?i-0VtXTWmJq2<Jlf^}FAwca@JG0Zd>~V|YX-$OdHB3j#cs4MYwX298p2aD!xZujZRX#VzqB>hvp#~Gj{b?5pV4fKMj%7tCHyOxQRRICYTkOAA-CDh9CtUgrfn)U$(79?n>6x{ha|y)}kUm4T(jhmtRG;aB2<i53sX*Ecw!Q&)91hroaKI(e3((D)1P35e;k+)BKw}rL0JVC+loSWHALngM^AvXAif`!8P&GvBr<m3qtt8FgFvbf<46#U*>d*d-)R|NX8@rqV5f{}ZXlHy;>D_gDo^rV@u)q*SlYK|NtCI$}{qd`qMP?WBqqt85F0dZO$M!mVb8mkED*8G`Vr7UkL@%mwD-~{e05zrp<=BL@Z9#q5*Fq*O!Dp_jS5=04QwaKQ6?fI|L*^w+5t%gL95f^=aV95u2*}7`qoYC|maYw<Y6wLf4;Ky3Q<GCt1A5HK1mA`&C=?cxxYF%Sm7YKAXyHsEBHx$dE)~#h7dT0<*KV`fwy72OJxh{0c7-ms8Cp9q({X!{=Pn>o6x4|xPj>i=w-{J1k#huRZ4rJd*@QDWY}PXC)~WlilA9REf_d9$3WT89zRr@H>x-4+&vrp4kt~mOx`MC})rkP2;_~P0g~-ZxgKz_WHl6^_tjQYQ36>4Aw}M`sA$bYI_7GSr!L9RdQ+dGBH;(y~=RnxV6v#7ha!IMpg&^E))Dyjk2WVsIf}9aYRgSYY&|5rb1xYR%jrM@dH`kv5qJgczW>F3$tOsiA#@qZXMq^AzZ`@3BVpwvxk)!hl1jF#O<Y2Imk8tKp^>Rf(XlOaFnVjM`_7$dELoqE2j&#X1qWIbsVb>m#SVW`gek6#aR^o=rkA6mZA2FAKswX~f5*n_*p!me&ssBdzE+ZmX)mrkf5oxfUg*IlPsLYVJwJok6g-!MlfIf;C#U2*K+5Yh$Qp3EM3$Xie?iZr#wb{BZ&<fQh0qTBEYzLCHjrozFIQZ~%{*ppV611V#meY4!#Djem{Bg=WgSC?;pnSFzhXOf=&Jg1>$a@<?r8^hZ%?U6bqFR{le-Y42Gfho+y~f{EsbmiZJ`dINdtvAf5z4~yn`LKHuiR5xQLP$IF+j+s(5e^h-)7xJlFB~qv8Er^B_EsY9z1aN%k`T&x8b+NW|ot*az%G^S$^VM5-F6Pg>VW)j0ZAXuV{gYaM;jIj2zIG?oSCLq;H5%tfcc~Dxigj-vjVE3&T?pILM0-i!dhj(N@n-mP_Pl1~)+<9{D7C>7}SA)zz%k^@b&8%0dFJXOZgQN9GAASnZ97Kb3Nz3uN>!Q=euRy+4H4mUm2v$qEUTZpRlb!fV>mK+icCP^zzF?*~>ql1#$*1sCLQXyu$SicC83_lG@@No{i<SBs4ePGvqEDaB9IyBF{iaO1Jo-)A_fzcq|ezdl*l$jB{69pn7~f*jiiN??Sj#8}gwd~gk6FeR9=?8SAgv25g`R5^4eQ*Fth?K6=procVn-9XsTb$uHs>X2E}%LSMu#Z^KjAE-ZeQa5zsj^M8Qpl}~y{n`kr``5(zG}~FOWd-#je1>X`vk^I!F$d|j{Xbq}Z5<ysn<$znfx8+cWCIp$dndL>RJcn@EQ$<{(=T#Rb+OnEQR@yDxMX;uuHw36<QCcs4dB8TkKU;!WbUagL!G*MK{SR3LNXP4X%4p_h9+oiEfuz*18%s28iKK$LjygTw7Y4snaWk#AXqRnHx8kU#7HZxDfvVqNljJGs?b)_(G;SiUPy+1Sj6=F^kM78nvZJRzjcyk_=8?OJ_<Cql`&JSh?EgDB%F8P=5&qU4gnnL3qx7UfyFYfc1XZGsZyCeiP)oF)aVL@N0mpsG<&gQ4-(@e0n|4fuTc|Xo>sy7_EMhef>iAWU8j<E)~J$Q-QljfHLLVlECaBUP<87~pZT30Y(%VFg=BP{E|_~ICu}Bi83gL~u5u|o*O4~zT~rYE-~@yGp-e={Y0bQZ|EjttpsYDyi2=P|f~FwpH<L5Eqngf`NM+>Nhip>-(O!V;j(_qoJzc_M<WWXPC(P8TQfbC9EJ%|K$2YDdCHCY3wBjRoS)H~D`8K-`HiaU&5@bNEKtu0<aJrwx9p`>M)3tuyvDO?M2l{tgO-OFp&rsz83+jbHd_(YcI@Ak$UvAxszYLym>-8Ch1!n$rH910c1c|qXx{LgFRiZbM=DrIcu|yqi!Z6u!Dft`?Wavo6yUvpH*wk>0OBH3hQX=$;fsVNPWtzTa_cbBEV;IwjxWUAOS(zhs?>_19Kp<4}QOtNhKk&*ZTgrtPHht8Ht%+X37P)M9L^#%^ew8)Tg~vSw?^zQKqY0UnK<xbD`pq&3|5^H_a@gKJT#y%XUD*W<QrA561Y{uV2X(F3;I4^tY)MFhi+hm^ku8Lw4wR(G!~s??*Q<D>iS&{IL<joKdAU5n6HE(jn5}SvweYu_t=C_S^hBLQBi|vwXOa5gTc^~AF725m9c9d<!t;BfnqmDOU9WA}T;4GKP+R8rddFbOaT4In2O1q5r!Q3eEQc90w&!SzuHf_VcHv(IwM63*(FwEjD_uon?>J8OFQag=LX^9VE!zu%Fy^?Ve`-bpX1qq?*2({<hxjj#L4*)QC1CG%B)^XM&_h&mtxQYQC_$>X4w7Z8;c$I+SVkQ(L}YHC?V|g3nR1pYDUceHV7;V2`{2;jW#;*QU=?$$R9sLdP{)YYz4@ub2GHUwULTQom72?RkppY3ltQ~oI)Bhux~iIGOJ24y>pd6szA_bry)s8i0d-b5>F|;1w?%s+$iHk<Q4(abfD1w2rEc>_{RAxQU=G*0I^&m?0!$@O9e>?bf-G;t=%+Xmi7lGXxwtK2JTv#B6`}Me_M{@9(PpnfE|j&sCmmhKf>#?xkv%cb*!?7RraR>MHP&K?z1S*F47v1_*r;nJ(<_xaYNZ`r=Btv8syKC*`p&*z3x?;z@@0ILSkNV^z)VKkkn3F(?7_tA6Pegt`nL*jKk?Z!Bez()jv$wvXn-#Q6uVY*r7kOPoNqg1@@|TTZ&yXNt%Z4ZzufV{2!N^wI$kjWr)}JI1xr$-i;O_jP7tWd0oqoDq@H_dcn9HOG$S4OVfq%G(2f*QE^HEbC_bpvubEo|MDZAO$_3?kxK{N6nGjcm)aX<QeLIjku(VH6a0vC2*~u2|aIN1(d6wssh=U`Skw8!t!XotVF*x37Jc=cdry!??JOQVdgs3opw&ciI#=QjH2>A|83>@x4j)B3hKN`ex$dgeFd`{=lCK^ugzxrA@Gly3{%4ag8(W-kRT*IZ5G8QSIzcXivXw<rk3%UdSla=~6<QV$y!->3<-sU<-Yu;h^vhhvx&NSih;mK=thEI!<=${f&V6{021cT-#GU$S9`@<lU8=}8TdV4-_z&HxQL_HI|d#4>kWKCcrm=PclJ9W4z^9Z*4-q+^ADeVA3>5U-#a`V%^U73LB8hZK`n(b6vXIOuTE7-YfGh!X<%(KTF+mz)saDL+ava}O8X74&&LYO=u_K$VPSbOPKs!u)id|lnNdhrozbW~qggmlh`HhbxabIx}m`&xgt{&XSUP3DuP;Mq0GhlQ~j2=EjeO1hIOIgUWPN9J2Js!x7x``Rrlw+s^vUBj?6w54wo`-wTZN4(d5AP?6QJYR8D`61IbM=$d??A7PRk4_1*03siuig4dl_T$`ONqE8S4FmxJq1KsRk;lt%R!4d!TguTo{1{3xqqL`+-D`cb@fW$s%<l@jI*x!vuPLOK+#%;Azry={=mcicf)sEKQ&FhMw7RH{&f<P+1_m?45P^82kNH3-vB5hZjFu%f9FWaZP@rX-1BMfAJ41(J9EZy`?QMO?EJYem?Vf44oI`W8T5O!*Xj}d0WJ;MgZAK)tDwD~qkX~)K`6D4TOQWVkxEIbYSS7vLZVZ`d;!7^WgA4=O_rrcsL`S`%51sKwzS29f&d{r18-c5U<3V>sUv>f$-CP-X)U0<<xjc9h$<Z}r5dJ%K6QO!Sp&Bmg-n+Gu$vm?92Ka|ATQjHZOHMG!k9P@FaEZw<Pb82QFrm~TF}+tUUM2fMSk;3&j@+5a8ZrUlpwEL^#9(nzZljyBN~<@ux_^o+{A64`r{ea};|rb=@>3PJpQ5Yjd@cJUI@Dtl4i7VRkIx4V!U@`f!%ur5J~2A#*iFT8(7Cuye&F7x+CSSGTEP3E5}i2v-T2SDq46mQKEJ>Y83a=L3!g2jZ)Bwgi#hSFC}d<)SV;Wnty8Kq8&0fPUnrGpBA1|yX2(^<1-Arq0*_I9OG8B#4JlG>fz^c1SoQCX0_PxTHJK5mS)92h4^jKHQV4NmjR$wCWs|t+fzTMU$x4fCbL@ddMkF=a;q{yJgQbOk0*^o$;d+Ebupl7{Z8PbN^g<Lt0>r~U2kT@#g@|?HfopG3dR%rf7)9HP9YMnMM+f_Ej}kPQG)Q0#_W97Hg^Bh{F(53TZMy;-OAeu)z|z#zQFloiutn5ydGR`11dmcu((oFk=dNY&SQYaWxa9>)dlvU#Zm1BjF|M@b&w2$Mgi0$biPh6B($Xx7hm;c_J<Odqq#(mNzK^=ls~%~=mH7*a>r-kiK+Y5mDtY@L6@}R&&yFlrAqxfbq@~B_P-5_|4C)T4-^+pBf%t_Nqk1i?qP<ak_R)sCNJTlU&uGG!6_VxepY4{@dwgL^-*19QG=q6Gkyu;Y+2#<vf@d!(4r?py%6N1LhSY4JFO6Ml+F984*~&#*pd@Jm79s(Gw7CtE@L<KdAw6|ld}aoPr)cR!(~_NZ4L6cQRA`yQ2l<!5l}{7^WWed^Q*(=DoH}^?<B!R~L&Z5>e%h<ng>xgfi=e@M4M?HZGcvIlGFT-c*+|et+w448?SDJm+-;o?KVqNP4uQs@_be-o+GuhkN-muqF{4NsClQTiZD+3I0Mw;rQ|OeY0HWcd{-lZ4HN#U3Hpz7dE&eDZG_e3{8Jovp_@f?&5S1xCwQw)n^91dGyk^o3xD;N*9FjwA1v4#7gr{H*0&ER&i>6E-cEV+6Faq{SHU!RYK%QHM6>#U|0|!}JeHJ)G3p?=Dq^ax3$QUvetGiP7%1tc)=&D5wws5JCM2-f}yRe1K0v|QjGUr@cT4f@A@ozTO{xr$yt%+c+0DsNaWn=h=o!-iX={s+`<+ykaDgXC-rh5E7smv$(2j&wknQ72>8luL-<x!Gg-T+9-cZdESayr3~@BCXOcdmz(62#7I3c2M{nZw4b|Jrq_%Ih_2FB0{Y-7Ra>L{{z$1>t4rWe^w?JKAZN-S^m$v5k9NSE!x6v!m@u+F9lD8$TzbqsOKg+(fyfir}AQ+(dc@Sn<(%CqVdXuuTtl#2K{w+agZr@VpLxg4us~(P(z%wj28b7^Ih3Dg7TtWs3fgZOu=6$d$<f!H`k3t|X(%E`apE)Vz6%enx5Qb-Bgx5(GFyQY2{1b35a$ZDFB}4*a*q{9#){9g%?;IHxdD6P3;huX5C@tY32NN9k;B46R}R7m;J^2TOG63um#eNPzYs_9rVCs=aoQg~L)Xh6x93C#m=ZO33Qe9n{gvE9oQ9iU4;E)Gy(D)+u#+HPn61>|`-VCt2wSf)XJHc1e(9jt^%5VX{499ioxHQQmpu6F%~+yzCKUfrXGc6sX!}A0$efQkfD8Im6`DRBLMCB$bcT6MY+BZ9V|1su{8gV8K@D0jW`X(E}z1wo$B*#zX5^y<XwQ`d`|xWj8HoFKSw9a?@kQKqa<yh~0$b`|Sk`YS*!z0b#3E^R{W2qL*Di=x?wC2?<JAPhh|ROgpiLb1-a0P3BwqcUaXM9&P4)_~M}&BIW187mFy~+jj%LlEL}o&Kee*k5~z7BO;}z94ye`b!WwF-)>&v944?c>XHwdvrY6)fzq;L?jV!(acXi|ESWvjwuF&~5tARdO%M@#DZ9E1ope&_nHfSfg$_e2Y~D<uFLFF5owJGVgj#75xmOoG>d10_(ja{M0&4ijuPQWTkh}H8wv|>B9rlV(Eu^Lm)l#_rO=&+=?F>0?P0{TT-tTgS0&tOI7mzE43t75(V8mDiq+?+@?5mn1NK?{J6n9yN3J;OnWu@Cwu2$>sFfZd-VD@EaZsN=DQ*6cXzp98I$?5mvh8D_o0Yp^nX%Gs^K)$y=p4Nbr^Sc5tA=43P{{5i%Rx&bQ{ih4e^4eU^*+5t~?3`>eygyo;ND(E$c5Z5@t?H!Y0uTkjMKGx-NrW>&DZuHFPWCKg16A2m51UF9$Rp~evL={IyMm(BKVn&oK=(b?W8A6K*nDF>7GiY%uM9vrhF~xqDex_V)!#B!m)%YY9c7G_r<NU^y*zS(;z>cIu^-Dmp0w!hIp1h<k1safXaJo2;Nt30P0Y2Gq5?|;go*h68e%I$%zY0bhCOne2Y2~9SaF8I2}NjWZM`<rj3N*=c2l$SxV4nh)~Orz3Un?y_}f#-<cqS6r`*P-3h}Sv4ZezqUevO#aQpUF?HF>oc|3sxohRVxdII7Yp@97`$}+`Yf@lcG1Ok!;QlZI=0H|qz-917@t+7(mXhW+=NG#kzbmu>HU{A5Ur5!4y(d5&WpXrG&O@0_Q0SL&vT4j|XEbzk{IS#ba@EeIe)D9&d<;on^s9h4KV(_3m>rHqK_+0-~<~94pNJ;jgJUT(<D`ij<yrk}>jlKb9^3L8qgc!r7KouCE-NotkqIUGZfEuIZ9Fy1>yM{J4L}VK)&b-rOCe~2i%XI$T5(|w<HIrb73HxZhkVgR{p_;i9d23Z(6o@^q>G*lH^J@yA23Qp}i4U_`u{|w3I}F4JrY2xj_R~VP!NAz!n$Te8p%f72_t}y?IGPr;<HAZHX6hjjgUT!)IAhspT0lXLRj`Rj+N=j20>oa>3Z@n{xEXAD#Ly;f9PWWqzxPml*7B2^-wVvx>q(#cY)~4#){}?j+}|)&iG2>=_)w&3uNORrf~>+5k&%1}IE!V~)tr##+-8k(rTz42QHq-Bz=ai?HVZP}evUGss1t+?fPqjlhN04tD}Wh|oA$hG@Omo%PqU@qIaQ6t%yuO|V@{O3|6LoJhHH%>1>U8cnj<jmF22LmtJjYaNz;)nqxZ%OW344vLwITla}zgbAY!r3-;SYp^N6_1)f?az38;1dLSw#OUmGzE7>r|x$F6KvkdVP_<3tTtK$2dh8O)B#XbhV}&wr8^Ry6ekOy0QSD4EmLuFq;Dooue(QDpg|7h{DcCkGMr_|Zr*<D2N@$QKZhCO!v^&t}L|Y#1&M)LUN?XfY)gqM_8L8o1{VO|9UdEzGP3!2MjH;)isvSeHIGv7T8%51wuokhPZKNkUj;BFn&klapq4jE5ftMhR^E7$(t4i2Qf>dukFzRSaCmG6ubxcsukG4qQ{B{c;$av*`fU)Bzw>r$<d0VEu@Gtta0CvLs~5C380awPZoU+R;5)RWA*wctf1ez-F>g))Wv5VDXa&HCOCariP4D-3mA|TQnLI##MygD(C+HQ}h<vm*d}bMk(ZrZQ}Y;+CWp89`i36WK)uZ=9|C2*`jpHI66CbN*HX(g^9oLl|^4%5m$}hl$HR%9WF@-b@DF*db-m?m+U5|LFT&&6Q0kR5Iv70^<0N6b+OtybPiJLLfg%$?1f%KLIyj2muttviLe4Ku6Z7A!GXR>1Jv6Z{LS6e<BW<R5u(1u1MJMg#V@Y$-KD~;=knT8G^`qC*DU}7+gFj0BSMwtg2YtQ{p0{3xCDDcfhKy-LM>ZWJN5eG+UOQ!9E+yQ4v+2xNFOUoI-qd<kEi~VEwUNHL;oji#^8Asb(K4!;uKg=CAnr%snuH?(3Rk#`{*+QWS&QvSdw+Xp64r{Q`=GXo}#Lxk$P*V#<udIL>s)<lYy9ehq*E^t%R~jmDSb3XrRUEm&2uA_|Dt0kdc|X3o0W^SB?83(@lBLG}r%-=><XtBpBtoY1=ljtUpS9?Bj<T`skgXWP=<=5AfRr<`HvpL5##7Gmdjp1XBXi1uA-Og20Wr^;;xJRhhW4)**IiP`|w;=M{}+u}VU0)+yRiW(y|Yn6j6e6xIUGehy2+Nz!`=>!2(?#jK#rJE`=#A=@Xon=%tJ0|@D@^6mVMqq=I^%T~JLqokersyi2p0PxIk(@ux7()BTcAnf!EKSp%8fsb#SuS1e2Nc_I$(@Onvsl#Ma<aZ)C5~T+vV~(7tS+kK3<hI&8G(cYPj1$!Gwz+thk&}&$ly!*IIHbg(3ihb=3seTf3Vt}jhp8j@oPTS9z>;>ax{DeGF}^#Xi5|yZXpfo{XACyi?<Dlab(m^zLHxJ!0lgnsA@G<Tf)I-+PSD5vy@84r^aCjP%R}I9^xT#yH5TZexrijnnFZr(g-yIE-_42go&@M3uf+<cHPMzP1g~d1+#1y*UqNj3y$cuVtnfv$o6P(;GgK0rm<H~RuLz4PlJ^X>B0$ELmn(tz<_+@-k!1j4b<^p(;ZWa%SMkb#D>%MM7hH68AL9Q%nHdbwp#oWNr-)#gAboUzIYAeRLa6vQI3^)dg6obkxlXb;py(8^1G^+*+R|qs34w0NNkfc=dFZi@d!ewnCgQ?FO#c5gCx=d7lAjr)VtER_lYyg1Qkx`E+#VX=(~+ZkNsut<1^ug;Mniv%Jm=z83U8-K7nuJ)%2ui}pr6aG1VE=9c_s8!f3XRtHZ=@z-lrG4=-tM+AYVSH2?0mlcP0&N6NL?4V<ZH$MxndY%G#swrx~=<(`)ck#4L&Y_|YQz4<ojCp7R;sC~!m2gwYi|q`Ryh_6K{1uqTbVv<9S#OHy0<;EWx_{5N`*f{T-tW|w?TLa7cMMuDm<fF0udooCBbNs?rrt@?W)RK6e!eHOH);ZXBx`qub`fuN_l;!@q?qIBJof37PRm25rSwiUM8BFL+WPl~gRW-YT|A9c|fz;Zb+paYMxfXH&fF?^g4>MeFK(FN<YatiREuMjGXaS>NT%RtA<*7xG`40wdIk#ckDrHY+`dBQL;Y2Dlqz+*pfc7#T-H`G+aFXo&!&$`>cs)-cP+ro{(<z<+W0tpOL_09DQ)UhLBGHaG}BE<uM7^MZ)huHIEEZ|m^w5O#h_=55t+cc<*&Mb}OqdG8cgbgfTAxA)xP%!_1r=OWaiYlLR0`lHq!J+10b%0=5zAy^cFE*JwN8@`Ow9ECphF#gfyOhjT)&7g3P%|;q_)NGx+%$hI)<_fxb9;et0YZ9nd(GxvSaaqPL&Vbjc~Pk0e)0Y1%h6y&hMO4OR&B%T2A4czTRM3B*b03%U<5pv1S-3AN;UvbL~Z>4x=SCz1#K;csKc^hY9Sv&ryIy%gAFz;?!f={7y0g;Qc4;5y=h5}1<n8e(0?caS_Gd2YXmJpK-t?23&E6rQT0=2+xPnIt7~lyGHnh>MAaWo8sznSy}m`Q{DaB=TX78#K76(c!G-($Ersl^^f5QnX4TAfZHXUD+wPnHw_k6{v?hG&zxmW{W4o50+3{qXCY9aFbO|+`53<vY<;R?+Zf>S@k(#)X1JGnrB-onvpj%ZPh3WqVovw3#np)j!5dMlhhq5Nt2#TFHv!{MazfXFtn(%c#_xz3_>ptrkGVJHn4k^lAfkX0ux=gSo6bL=Pms1%9)kgc}0YyT2?R4AuH%#1^e7o40$nb>eclGhQc5QW=uXZ}mrx8PlUMp{fupmq(T&bugL+8}>H|+P0p+uzr30WoBx1F8CT>iO?elFKJ37jlNf+ySi`pu<l`p?r?@PNjG28{&~Xe=l|V?jm4=mvJ$?Ax0Euaj3-iY9p3UX+w0e_k0L9&oD2;IiCnb7fg`U8}rOzM=9U{0a1iZhuyG?b=&c_CJG6#H-?Z?3YT*sd9@|n`9z!EMGJGe{WZxzCNUM+^OD)B~)nZH@N#&$Sn~;l}N8DQ~Q3i<hQ!Mock_n;QJL3tI}ThQETp`?f1uGg@2@m7={6ZKRv_4`#y5j)iz&nztFAQ$M3DRI`|-p0|E*t;BX|MfC2<OurPt(0E)w5fCCUz9&kX?fWsl7Xp3lW({2O~6}S0My(^tS0SGuMZYi(<`qEYJ8uv1a<hf+t{O|Re^G|mdVKDHmWS`r8`|T!<(e8B$l{@$LJ@^yniKC~?yEP;A`YL{BEds4Zpxmj8^;f!Yn!l`X1NcmNK37fm+1dS;Bd`U!PaJgB!QSt&#9<=wU(J^2;&|V%6U@z|f)36>C&`q)N}<J)8Bwpwh|)ixvh|>-m1g{-;#~yo4cp<%rkc9OUWUy9v$5*)J4l%FDBsXulB>%3|MVR%<?-w6iR0|#bo!9l)xGB=t*JpsX^Q?f;DDe(;()2}-D<zoc`*y7e%>&Vx_bNi@!Ne+qRgLL2D!(%_|NoQez(3mbJo0*h2N6(_b<`5jVXLN17*}V#bFySH|KSR5*m$szwhb&bI-=3Cd3JEqLp_HbdX47MDbd)gi@)zb4p8^!q4y-N?_{0_X!GG$FO~ZLipaRu-x~C$LpW&<SEOK@jjL_rAx!@*zK+=gnsSYI;KuinJ8vaQpnM)%!R7RrgVkjCNJj{M|>>`PRTEzi;K)8=n{pR`au!2;^*AcZ*|L%+wv}UPvQ>E5p+e!{8A{Be}=2{`NODUz2|to{hF*YzOB{fr5M5_<xSN-Qnrq~jFmwVfil`D(&K%_1_fNn|HZxr^Rf0Q<E}q(Oj{?Xk9>`F+jDo+gNSwd`#*UTcF?^!Spipl6Lk0&>QU9WxAi_`W#$Lr(&gPLxnCVug>YD1pHuj)Ut3+v+IAoRD`s^~Z;sjXAzN+=T*)_c!cE;*Si!4Qa#h_J45^bOAQ7NTz)F>qC#rx&h?b#^hlPNgL`z&{>dG!{wb?b+iv{8zAj!ruA*Bb|Z~TJ~QXBfTwTOX5tAy*(h_MmUaSF5FQw|@xdzvHNcMp18;^Sp_$pkh$in304AvANjZBrH?G%R2!@_C*FT`s&&!~+Tw5{bft4KhB6uW8a~Rz+k1sZAtVNS5ZAC`rtTL_)a16p#{P8OfU%2ngPc=edZjT`b+Ki`=A2T2gM16&V#FA}$r0b%8(;#OGnCVBztg8AgC7QHXH>s2L)4KUg9N6e^{RjEoGuM1a!5LLn?DLU^POM6nl$d_)^*Xgr9?Es|YY>B4c5P?s_hT_X|>80-Q85mW1gfHp876Pa3@P)Mna&l7nf5Z)Le5y-2=y7<1kTlX+LJS#3xL6q84NQ{wq(O!Q82}TKB@r@V@N)R?|QzpDI17Q`y6a*Xm)yRqwhNokRaWh>mnH(uoe4rQ=<Y^>nY!rhMAY;lWFBFpDA*Q@IqQ#RdvBF>=%F?k^P^tr^lpu=c^59^2h%77-NJk?OhqemZ1j$K-E|Js8^yuV+vA9S~yl<=!D=-WQ7pQ@a0}NoKhQ40uw!XY=7xF1=Z!+0m-LLGkFE@o>J53*DmN&uH-nOKo&!2r$UkI0-ojR|OEO&FiPPzGG*UK8isuBn0_uOx-GR^ENZr{SD2|9=OR&tn3o<7L#*YW$8n%PEe);)u&{D6qF`|w%&R_1i|>1K&5aw*)NCu^;n{3~@pde77_-%9zCTT0Fv)D%ulC4eIT1NMN75)x#LZ2Xfv%6sSCl(<L{y1x4m4oAO4;*!d0w**%FwNL)p_e)*NA9sa%70P=hl$GP>e@U}CpIG3zZxX4Q12-36cOT|U{ZyBkPA2Rq3Z2<L5~RCyBhNkeOCopIqJTWz8lm`R>%piA&;$s75~t5l9mVlu*MHvjxwpOVsjJ&o-FCiCUv-=A0nYvZv)?OkcdN6z`oDaMJ3C=o^Nu9t2kz^L_;xQuUA0pc{AL4?h!iIRN4RVi9>l>gNnUO`+WMO~%7oId%`5|DG^$L5#EEqK&}0%jyoU7mkoaT1>C{>K$Gp9{yT5JK7_!Ha$Co{(jbcH5G<A>eHci9{hDRpiR_4h%eqCj^zPh@S;?Ui>TR*sxX77Lvl~qqzS@YvTMDZSMgwwX4Ow@s!t@P`!sjlT1H{fcru!~Z*k+-)KYy_e<G8U&3aXJ>(8(AHS6c<a<L>$$bpe95U6m)4D>E9}k;`kk}r2b5~)Ti4Gt@{@4w|0f!doSRt+^V_S*16&^fQ)*Xl{83v((oj(Nh;F4hOJA2vd``HWBVxT7IHGh>q^|Z`vL^H`rfV%_vt2V*1Jv9*@4$R`*xe&y8W`kx02&nL2Wemjm%^Qa|>xSNug*}J%&!X**jenmpJ=V$PT-ETdsmHUv-K!sabJ?anv-e$V^8jIZ$9n7zkT5kvxa4$fS%{6<mI<H=(5U+X07jhXf1Wczg3V>9U4>&w<%OPEd=Tho_ezJ@*{U<(JQYpX2o1yvhBJsmslTsw*8#tsJ}+?S86lC6!i*ZfCiDB@NuX&fd<!D0VPXvbqwe>fEWrF2lAkdpF6u8AGSfMa0UMf<E8smFvv^`Qc-$5O&+BKC3PV1TVxUWo5Q370T3iKl`@4t8nGoAhj}Y`|EDcU|&iJklmTTGv^w6FM(-oCtAP+k_J{tfuYNHv|tFnSmB9r017AxNF1JRKhpscP~cTIi0hQ~sdFdiXD<a4&c6$vd-$}!3-1Po>chf9glG>9Jy8dCSV(aa{&w6=sd%M9($*RFQ^&3SwQu^U1mw`gLczdXmTmXbhmA4h=KCJgch}gH6qwfo=t5;-Ull(03;AEug-8GdcDblmc>cEK{I}`)nptx@xj|k0FyHa`o4Yy?XiL9++W-YLR2&B=K;Zx?yH|B^-E#-O$NTh`w?pTxPHC7l=VkgV+pR;9?tAZ8QfIGK9QtWG?Uml{&kRz~p-U;jjC=lf=U<mNxAT`Nv(4UEGgEu+y&kc0sR$7og!vIt<JJd8jL89KPq?3;C(M4i><-<WzyDoc?^XGFvw5>-?hm~|7aWf4e0c$><gl^Gx5!1peFsr45;|kc<vH~dAu~Ca07c&(+z*D%LBB1mP#h()Z_NCwOC~S-mD*2@StF#IwVP-|y=8IJZj^2=mbjbLO;cTnv+j1J&0a3)-v7ep#+h1|^A2S0Bk!rwG-O`TJ%^gfwdqQn9E6&$9$6l4d%w7dw$<D8oTjUGg9C)zzWfX&+rZ!aB00m1G8xtUCeXn_6E5_Gk5@zG7ga$0B-LClmguzvo5IGeQtu|eYEh#u{U_)X2bmdXTAR~{4(~Ni>s6WdI>KyIWePQ0m16mknK+5^({)W0Bnu(MO?aY`^qPv)FN${0J#P2q?sbooU0c>>4l?!4deH%>;-&D<-{hTlH^7GdC{!xy;QVhQX$=xe!*dSbwfEt(q+RxFj>5vK0}Bl(F!AP4f9+u_doFaB4?5N6)pohh{CGX~_ue`AbLoyfwMYhfYTDkT3@=1QRvf>p`+n%J%KfIf^*Bo=LbS_CtJ%CVnCN)|0RrS@?UFm_?7x{Z+{%yX?rwf`v0&STtcejRCq_!>mndv@+0eL-ED9MVVpcFTAZ*0Iuw*<qWQ^x=zTPOX!J#=gv;$oD4>nI|Sc_73%T>X4q97%Iw%RY1k<p)i13@sGh+>-<NtdEs2~T>Km)vXbIZfHvVV_lRg+t$}Vg$rm+hwLr-2}lQO8roR%tadCpX9eeMoGPY{iMXq6vRszy2VGTStylQ7QxU+s)(FoC{h+bJywYaO1OlCL<M8r=YDf`J`4<ug^Bh;IC0ycEmHRF`Z~$-=1crZp=`yOF8@k;suW@bDM`u%4ymG|0*dU)WH51qh`6fhs_A_-`4R1s`aoPn==0bTqQZi6Qz6<T1<MAO{9bR{9*ZJ08C6f}Um3FT^wl>x8HJ)IF#=EH=8^SR7TJi5kWi6s7Zg2H{SV^mR!YgUDN71k{T|WEj>K1>ONHl25Xz{ZF6%=<1s(r1^X>>-Rhg`%%VVsb@xRVx2TA@QX*phyf@E-6=`q))(2|G|1`+$Qf~CTK6cG`hXSy0m48;dQEMDMhRqr6|>_N>6qDkppY2t(Ag+wGr$5HVl=#e6<i6>&AW>;p38e1cd3CDywOweS5V)T|^v8dIE1!@}AHjxSw4hd}0NrhNI6bP4nij2oH$spPWlIxNnA&Q$Xk|NDjsfrtqE?RpE!AQ*_DL>Ne!qVlUpeSaj&gHFKmrle5<B};UNIffzj3OddV#H2FVt7VG8U+a~Vq?kNY+}T-*=#l|I}#j;XHlYX;dCS_R7OE{X~vP^q1n2pWg4q>6emS!B@K(Q6G1)Lcv7bHU}2!>DJUpfR2onwjivF~Y&M%`BXe~(0&ze*;Muc_M;sH|kc`MyQpF-+c_=(3k&(eHy%S8SvBXIJ4kEEqv&XA?{m92D**e@2VV3rEfu;01YOE64ctg@NC=x5Myf{?zKkIs|IZivAPBTOz(^|(kn=PWX)|yB5ARP^j3`nGD2r7emaUiAIx)p6`Bm}2Qm!-LEF6&(`6Pw4e3ZFqJIu=PxvAE1ZI+=(Bb2uJ~3J%9Zwr&kch@?y<*i^YL6rZ##2%t-KlnH^J=V{iCK}hK{2c4}i`)r7ZXMra^QG*I@F*wvP>B&nVY)}V%jve5#bZA_yDprsaP@J~R4AQqZIvfd1W29F>4Wxy~k%57L5zbyiE>NL|A`&Lx%H~>wkcCJL53$n&SY<I~O4$@j<Z6lyC|-=HsuwNaPLB!pf?msG8g1}+Ius)0Jvu8scsQI5lEP8F^dA*bri#Syqmykl>Nrj$F;@u^q6!d&4JOh;bl}O1%vh<S_F8p<CTQFnZ-mc`*vW{llN^{qeAe!_5za+kWb1Sy4x~8wNDd7Mi(qi5hDJtUVhlhd!x8`l!vjV^P6(ChnsdrfV^eoXl%C^-<H;!Yg!&US6ErRDgMpxt0Xb6A#-P<AY(>PSB61>PWyFX^f;3D62nOzSI-O)r#22-kXfH}RkzS&9dA75*(@Cq6a@MZm#2_Q$)Zk0*W$DvLMa1A~o1mB}ILr)13eL#L;0ei{<fz(e6CjXEnU>~J5k1KG50y(nFbx<e#Kce!Fc}GAQv^kcqlfHKvqO(d@zIDAQR9Npn6PMR;m}|OpfE5Xh)s<pEe|AeHYjXlT11fPqy0t@56hHkVy3$m<gth&aTK&7hQ*3e0|^IMShB2T=>&k0j+9*c-krdJnlIv^K}I-BgD64+M<;Q_EY!MaONNISEfX51VJ*hkT<b!GtI6bbskuS2Lse>+4vd8u86GfcK||sZ!EADqlzcFol_^;+7t5;h2%<MRoX6c${1kdurlgS|oFHbpc^(*Ih1}$0QRD#xf+7k@t3~B#E`gyGX$C={V|ByQ>Ac1!Tr{f8(>UpY+P1<(uxudA0(pTn8eA@y4ibj*WXA1Ou&bOHW2ck)SWYSjlbS{vBv$CW35{SNtzc6pXc2<|0qvEN3rr$tT6-o~gu1LG47#{-Y%L$7I|Nw}3=e4m07FQ~c)(yGq4+RBq)0F(GF<@gUG&ApW@FiC<Z4RzuLZKhsI=B8PE-T{C<3!E02~|=4&>o@G#pR#IPpHD;YgHA&?Lk_DIQZ{8ABOrkTHOS00tls00;ocHoHcBt$!DJahmqZY}^ZngtDZVm6L-il$Uo^$h3a~&~(PPWpeBvOi6VY1_yFJDw}LE5CT+gI$Y-7lKXPnQ}|U$l|7uAQ`Lwqr8{V(C%s9Y3;cuqU0*M6`y0&~!Qa@RW($o%JpcfZoyafdo`Eh}uQin#MTvt+?u35Wjpm{FUxH|lfKeokze_<8kM}8Ry0k>w7H9x9Xem^$e}v6QD8T=WVqrvx207U!BurB2pEP6|kj4(M8Dh)Z#BlDjS$4L#(asM7=|S~Xh5z-|rpyM`s7<P%Q<-p>s36F4r<3ey9kAtiZMGzIg-$m!lKK~jG3-6u!sID7I`f5(2LYCe3WM2sasR)F5AlBn_aJ!e+C)_W?T0Ef->XyVJKo_Y3E_0^NWU}90JKhjr35p(-$#axn!e)yBJiA&EwZvJCN<4GIy1HgUn1;PYyQ3L8KLW!-mDS%^M_=Rowa4A<XkWt0Lb?1a6rrAosM%6rI?s?4Dat!%uXqG0Si?2sytLzTE83Msnk=pbKV_3<`qrT>o5FBm&ik*G2wsLT+azCX=0w%FfNw(&dtd>&&0TzknP+A;|{R#kwr5n4tg0b{SU=8l_i~ZLimoci=g8uhU4lX^Jz_qQAIj2DKOIEI1RM=>orwjF1NJNOHAydC4j%!ZWq<unn0n=>%BAGN5k{PXuOO;Qc+!@>NtZB$?Fcv^aZK)C=HxjS$4F5zZQ^~C-iF4OtaXYM1g;=7q>@0+57rFD5mqJ$YEq~?3}DV<f34`ycRDGn9J~~WLsU*LlpOg5SC#X-r7q*GkhR+Pdz|@^ya60tL&tbu=;3$MM?~Tl85VnT!Fj{AEa+!qHrurY$)tK@CcjV-_agW9fOl#(WA%;XHZans%m4C+N#nK7*?`i&Hu_Sz6HbqJ9;d?3)ywSnV&X3)0_+bkmYeKN&qL=LS%)C5arx2K38<3u+`{}QkqRgit)hSaxj76;`Kk$p8pX(t7;U4EaX>Zf~M>YAljv+nccF2#C|1Fjw_q8E223u5=#jm7)i6)#FuNHH8?Tjc}M+K&3N<^wU--o;!R}QG_X9c<+|ZsfgX?q17F9VIeYo74XInE&+8hGBvndFlg{MZy0<?)ko~et4}5uV1xr@$L_6H^WOu8nc69%y$5r&&GD0*`OAkl#^wtn7?91n6F>@yxOmn(SB>KX1=P>4LdWv>4<zJ~Md}*b^1CZa6)+#nEs%Y5U%+F&0`h5^stRt_x(AJQV5uYmPI7NT64R;gZD8-k8BuqKOrkhmkSj5Xz#w4+6AmHEb9N_4WCAOG*L!Iqk7bh-kQ2Uxd{5JR)GnoNf_enO%lGVd*W?ih?SZxmymP13w&U3+Pn}KBCGe1sPP`35)z-4oa(R>2$X$<)v`0kLQlvKV^Rl1Ca@YK27Q9Vren8u(~lK?R(2=}o_+Mu=lJnF_`LQkn+Fux%z3S3bB{mkEaTTf}k%LyGMW)Lp?mWMAcm5%jp?Fin!BroHAh1v|x2WnWDodvp)K5-GXPFKW&unE`>H&?yl^~)9Z1Bx%6O5Ec|K1PCQiEAeijK5>zo_B^FP1?Y8>=dcUGACZ!i!5I2=JtQA`X4eaeV2)#8?Q42q;a*ecw{yc6s?>1dwDrVkOL5X-;|Q07mH0^wwmEY6G_~W2>WV6ztqGKW=}*e{sh<BR@p{&k#6MmY^6D1QjZ^Wb^7e)niulm(2Eyp$rJoDqsN@}ZsN+L#wYRFOiZZ|qU$PT(Go@&Fx7BORjjS$<p<%Vqvon+4kjB2+RLv*G1Pt#_u-^^D`Idpui|JUWHesl<xcNLCU}}_)OkH>Ds|8KcmDs4fTb4m`FjwJRFbR2-syloa(F@@lRm5~O3>-9DQ4SeVX&YBTNGHohvUZ!l1K^hP;9Q)Al68JYWc?OGhW!B)x;aG#&9@o3S?}C#&(yLQCxrF<R4I@e|fJrmtryeZQOF<Yw{M4lXV5oMR_^@m7yg}#wmg<Hm%+O9tO?5LZ}|Y!W?i9aqvbuX0(|Gv9u9`t_w)<Hnc?$M=+C~QB-x3jNC6{*x1@FH1ZRGp0R3#!o_}~K;GJUV0waTjg>})l_JX-8$B=IrtcuVRFxu1H42R(!P=J<lgxUKQ=toV#0xv_v?1FYhre*vy#es`0!a)wz7GE}ozD(HdjF$3^wK3dAe4hcMnyy(Fc%nK?L)bnLHK<V%7e}^_L9^!f+a#{%?9liXvfw&o)0~>pW;6kWYDa#{%2gwcgvrbLsoMA0tAfi&x#1RS3{J#e38wqRcB9)*ImD;-+1t9;4;mCWIUDmE0!uXTpEArLTu@dBB}1+?lwg=6bo~D8?U+{I_Qv+(F%k4AS!?LIS_h7s#~XH1ULdKh!iDx;s{_PBe^c`Ye*n?^BVk*CsVkueSwcA`uQ4jT7WNF8D>bOwB$lXR3>I;S(6u%+rE*r{CZDK_TZBBNn1mP(}Nj7EJ}6+v3UBg!$}`<l1hcIw(lZ!kZ)e<i#Ax}kgFKr@C%OFzA(G@*>H|{)r(t8y6?^iw)T<!vchH1<f=er3n)&kp3KC_s^+pH#3py%f70x)f&76hkUf;hgIYdE#3sV4T1&v!tHF$<!c$t}@*}5+WO9GV52f(yCDJRUjA^+yHU2jW7A2;&7v}ueh1r>gtw|^`=%#Iwtm!B`wfeiIf%V0ZR&u#kvdTT3R@^kU2WbCC+}C27M20{ZWJ>q#(3x0Drf6jC9RLY@<8YQ~_|<ypA=-h=<uZIY?4pv#Re*FUMc+36sV9#(Iyj>Y37ntD{ZN;%(n>Aph8LDd|Ac*fZ<q4_mNXiLPLRexd30NLTGd5NDjN$g?5#Fhx-4G?o;Iok7c9;X^H1FAgS8vLH)cizQ7NptMrZ82lHZFJ9+BdRv{(W`^5k^ZdEDRGaYh<gP6o0ffIF;qjYia&VdqnQw4|@?YroO+tH?KP$QBK+do?Fm>;PeDKd|K%DBn)9hXtOz*wy+iS-r9J+!Po$v*@UpM{4SeB@l(U!6`oqFn@Yg0g%)^1f6r%_&T7(8c%mbDw#<*--Y~M_TmKAcao=mS68+KUQntM7sK`iC}n<&+dz77L4|ugCJR(`>RQ7;N9`wH#*yZ4FHgc&t7|RClWKk5u%!ddhYe!HI*<5Prs>i~I-oW#Hqm~ta{Zx0vvcPQ04S{uEbN&7%FVDRh7qcmJOj{oY*CL0VNT`Gkl_nLrXwxwcid!J??S_?*@_+vmP<i%0SQwo9oVW=bnL+UtvUs^LBR-1S;dz&EReL#utP!XLrm}%wl|?T*ci%t^i3M?zUo--zmc78bp?^AUfX*`?5~Y0f&|((NZY?H$zq0urtW0MHLE2Nu8b7_U^BgbKn$I|RntKVDLV-PCkZ4xy5k;rn*Im)dI}8p%6CY~vJv?_Tu#Ejl+Zlz=Si0nhBEdht~*81A#yD4>N8ljWuX_6n(GOvb)!ZvMy(1->Il(rMX2R5!-Gss;R(7bz7R8dh}N|*L|U^GvEcDDobsy3gNwcD3*)olvcsEE%y%CW1=Y6x6s03GR^6-PRVD}cbvsT~vLP*+fQW2<1~i}U=G@#G;EDA=hFFW;7YFmbWk>~by^E_Vi2CkrrNw?7goRtiVWo-nn*OH5{$qGzbfUD@$c3UCItVL|s`o`_Mkn4AtY6aYE;>xA6N;FS%ddV$XL~W+molH&L-*rf4s*S90)ob!yyvH^Y&TKa0D1m=wkcSJJ#J)YFz&JXm2NVw6=rxYWtV+9SX%c*yPMZV06xr$&C^9ckg#3*<A%gPW{uaYp8+U8Qy{PWaBV-K-89684xbp7>qO2fP~<W}k$s!zzYPRz({0b}-I^)9bsZf1jS*FIhT0R(<jZNT5?_Pnvt{*MR`9|&yzdth5a^N$CK1;4Bf=;u4XR|K|JLe*%_AW-SiDCxt$1K=k>dgZ8>-NQbrdsP!Rsa%1-J=iZ>0YBmzdo1l<$&NXl)8pH9R2LUPLH{(m~cY&@4xjr9u7FF{&5!-4FG*V4eR$!-w|x478vJflE(~gkqU&U!fpGuIj0O{|C)6SQ;J-_(LENvfrT?giX_d*I^KH34W}ok*dFYaKMfr3m=3pg7}(?{jUeT2>^^H{NHB1RcS?mbQR`tj-m-c0iw%f6ixZk_2~Q|`0>J>?Mh^mA^_Hvf21#cTdPl?`Qsxku|M<@EFf6v+fZy??J*S1$=sI3Ov!c!Kms(y#K&msNx$F=MR||y@g=!x^t~dZS|Kly2kTdsNv}r;j3(Fr64KweDf!(}(Gt8Pu1RfG0$BPytq{w7y^P#JgJerI;y>H*YqN)aPMG*kaF86jDF;3iBx4I}Ks5D8rO9+40M#&KC2iabJT<RAmd*Cc*@l1MkI2Yz%sS6AfkL4!qHAa6f+A+#h^d_RdXYmC3jH(IB%GD&Cf(HJYZZQH+AdgrOvr?6{&hVdMvws^z83^L2<7`}YbAFJ1Gl7GD2xLF47R&rw3g1CPl`V&4Q4089?5G&v5{-54d3a9D=q(3%p-|}zIRn3J81$uKS%?@geES6)i1=mPO8j_W0P>A*4)`&K<=O}EK3AG<!2LCDB@pH^_;p*1vpx!lQb1so_VA7-7OXV{JXmX(90AK+T7>6?4}4sUKgMyz{U^j>cuVTP?zxVtz3M>wD}dYS=w{(FDpw^zEj!A7#Qk07oZ|2Ks^f%`<#CGD^ID)9!dOwYvR5(O#`@1<i1+@*e`T=o_TGOz(wvEom)^p=;eQtRK%tlKiU__b$`YAJpL1Je@A!7&S-xT&0%#j%{@2p4MabPZ(ySIgiv4IUrUe_X?qYs9(3p6UAgS}pwS(Q3G4SItcDBU0Iv%V={o$7W}(H)1jxt|5J4IpV47<mktXwU4hIQ3C{-Jfv94ku5LQMynjh;B4Fhn;!Np!ofsF6}vtpt22#OBRm<%cYFIAeS5hv=2Yyto^wE#PZrSdjV5(bfT+2m?o`tL@69O3k7K8vzo-r^=B`uq5`tXK@@IA^*BMj(9xAhP)AQ|Nh^&LNBM9%TAE73Z^QLdo|)`zU@iyOvTx&yeJ<jJgx9TA;HQx~5bC4_>kf`DC*&Ol%MA{)`|{rX#r1e`F)Uy3_zfz9A7(lY8grb8ES#)uP*lRs!=+3AQkVT1Z=5IQMGbm4_Dr?V;HlvlF#1UsTqww^q;}Srg3%@<}0t2t;k-M*4*zWR^4hBmax?ft(sQnCN|8L*S~P_LO2e(-I!Q1Hr=!K>COjF|+85z&oY7@L?ou)&f0Pr5i5SS4k&6x#1I9c;=nS;xg(`_#VOd))eqQ>m$=TxV;)Arl-pCzy&Yl=b9?=5|jF|wlPOqRVBp!CG(^Vd`=U<L9BA?=-fhIWGE~z<p;J2U^JZ1gDOFKl4=dryDJyDl)>^QGHUMD!4p<wIT!+on5;Kp?K~S1T>v#S!xi0J+-aW*`C#oEY;&i9*#8TH%u?m$7ofPMu{_+|V$S`qX*zXGHC*A9YtQ=W9|BWnv5m?islH(0FYC6HoWb2Nol&IM*i6C-Wcvq9xx#=LSiiktM;)Xn>6WBI?DP_1phx>?sBrg^oN_6Q>y+Mt6r)?I)~jloRD)V0sv-%Hx{$)vvNp;`NQ*wPgaj&3<*#CJ-Yf*jIsj0g4LtQAqO2iJ0!|ak&hfbZOe}j{LqiqDJMwnNUvXzP`ZgJ<lwVuG?&<KNu3<^P?mxtCyRKM6clYb72b*Zp&5Has+XrqprA9omkfbFENy%SLfi;n=aqP1oeFSU=zI#z1ykvzKe&KrJ$g+4;$xE$or_Hi7ZpdL!HFRc#+%$8Mp3)`h8~=)Jdn5r~+Q%2Eo`@!YX=iGknjVhjsC%hhfIv~Fxyn=hf)v8N$OZPpmL>r&2mP<m*Bp7+*TZTUKQJR;0<1HKG#eXGei+BjO*BRSCuAj|C%fxu?-u4D&Z=&#kkZ-5yXpIany_vPs@IuQO)g4`%z&dD-Q;&=52&jAp%4>lGokvOToCQLj)-3V@|@S|^Najq5O~FcuH`A-qLN(0KjYS!En6XVKp%4zZ?-F)2}JSB5&Z`Ed1vIfF!8IZdb#rREn~z)Nl=#H$w^Uw!O_lQ;RPi{8cRy%iSJs1I#50KI0n`MZXma1X!@sjA2I;%rMl4}=>SkSbp#n)IJisNp+kzysCT>OirXQV`Otf|EwXntb+Y*rwFcqwa}l~XX!02dK>sqM2?R(`qT>3NN_ayQ5?y!%@B~Mvs%7<H5k_x(DEU_th}c7nsRhBI#gq~k5j6{V=y$-d3TYUftUr&dH`6n-E6bB^X9Vy>@S(uCqxQiYDIB8CG@6odA6rPYFn$GAai6U$c7_Oms7>^P`AnigJj(9t^{6X~i1af+dHAJ<bZ091Q-V$zFkb}7fOdr~6*?G6IS>|Ljg+Lp{1(O_k6Rd>6b>c}r1kD(+ZE^<6nkh&f(!COkQga9FA0e`M;k3#Q%Q!l_+TsmGE9@tEh71x%Ymzi%BNY#kw&W0FiVZ0FCp<%dN)ZIua9JU5otTVENBI6wU}b_3OL$y<EJo?h{cjVAAp8bpdXpo{$hC%4Z~1u%41Vfix)2U$2>(`GW`n<QInpD<g_Lu-S*)?P`ZwdJspE3J+===oQrB^>5#a`e{o|>1vSA)Unn@T3<)OXoy8OK>9mgAw|{ZY+zafR86sI!g~S@W+=ygx`Bb5C=;-xRiAGbvFQLW~a-o^)%w`w-1J_MBjDA{YV1a7Rd-L=lwEvK5NM+qi6Pomu#loWO8v~<VgtgDJw2yTm6r@6x?D6w6o{BBb%lZC&F&ML<*@5TIt2h#FhO6Uh=UR~3M{fzvGPdcNW#>XVVOxV{)UMPO%mcCE&ig+%f0(;RuCt`L@wbb1k5l<8RlF0ee9GIp^~CsjFChCO#*ti-xgJ>cNrBR;;#Q)>I`+LtZdq~zAz0hU8S5E(d)F2`P~=FEJZJP3+xJ>>#@_ysaEp}o@Zl1}*3So!F6Ur|MNJbGxLK+RDXZW+9^PSg4V~rHD8obB)S5yL8`&D2QD>EePNAX>E#&2}#i8<>X9x&xSkfKigLY6$?+t|GJGzyv7#|R{2PV|Kr{yPR#d!rSU4El73+LJ%LeJaf`o6WbBD4QQPS}a7<+U$;^M)|?{fL4sv-6AAdBZ=G)<Pxx2HSGD#m>akr{M|u-)B?g*CaxXCJW_F42Bx%#?0?SO=`V^o?0~%qF-aIhy4;V8>~UdtYAbSfn5)QM`SKdh+Fxg2a*H+zY(nGysatHqJVfJQ7kj0JWc)VcMhr(K5apH8At-c`ccp%k!YtO;05iDqc%XSQSb>l@Q2el#O^RjW-kHGN7Lw6W6^P+acY2gM(EFb^8~Q&1Sm6uVQvMe`P$p!fvC0nkfR*n?w^f)T;tVuEkX>5G;S_ET0=uD9RR4^r=A^cO4!pEaOi8`Je5wq>++-h6c$4`ppYJHUP^W1`kQoi0K?P_ejqjY6)!{m>n((2eld2j3$>1y9~e4UgOJ+iz(GApT7@O0nJW*r=-QlXA(@XbEQ6*9kKi<jLPL2LM*m@Af*qiqg^X^C_M8b^l;&KKny)d)t?f=wqd>31JpSNPE&xZxoyzZm&>u5u<l)Sl%QkduGq`+HG^aE39p=cfge}D=UpJpM@~j+JlI7XMnAA3xZY$Q_`G@qsHtLq$hK4njq)l+>75QTw>S2u@E$xl{yKuSfqVn{^SX#C=>pqBFbdM$?vt3R)u^ns5Nrw*3e1_%r3jUPT*Q1NOe}JFQ*T~^*R0|<P)*OJm?8U#JET=Usir6*pB=Ho~gw_8FXa;owA`6zr*6zxCeZ>HCxM5Ac2!w5jdd6{cim~~4PlyL{J<$89g#_UVCan5;1&+rsj@otX@td%+lL;0rj1+Ws!^iEk=1xdNy74Pk^QW>%DvP+Qp;Cax#~eN>7%fxK6+(f>{Z)I^uqkU~LqD|*gw5_ID{+=T47fQdaTA3J9(kM<8|0IEeL)xRrPWQ^aOiScDnvy&M;2o|&`W6!&2yAUoniZh{gBTx2uH+t(1s<lvBn7bP02WwvlmA@F}@c#!Atl>#D^EntE|)#UU%~6h(DtcD$($0c>X3;YGv6&D9oy(H<aW;flAI*)0c7>lVXa|Bcy2btVY<iqvLO7Hk7Z-wvIs3+E+dPRc2y!ysre^MrED|^9+I3n?Dp=Bg~+%nNet-X=QuRru0hoUmUI^(8?K40lwthv53~!mucUl!hmHfpiK%<Y{1ohYYn_0{c<N1VGuPam~GRl6N_rwh6qTY#Fs8atcdo*R5DJOGxH-vW@>Ic97)t9wX_zWX0tf3p{6WIbx~TW1OsLh4|OeO^F1O-)M;3aXK0(Pcl`w^VW6q-f$YjsL7Qw(lZ?#hoi3-sRoVEK>)k)k0edJawHP&YbU!!;CE)Y5NS0$+nD1E^j>lotEQ^KcX<W!ro<mtxU?a1{LKhnBD^$Lp1cjBohPUIjW#0y0ORP*lU@#-ZXRi<!Tt^@=LTHzkwupOG0evZ0pu^F%WZ;EN6DYH&jM5BC&?T}JD{}?{`s*2i?1&#11V$(*r*Rs){%Nh&3=%jW1(=-BOVGp$e^+c}R=d&szT(CY{d)_H!2dk~JLV+=KEz2?VKnx(#_D+u)!1-%VE05Pf}jh^C@2+HbSci<OGW64<ZK!)oh`cDS&YQnEB8d^N@v^#>?5UYO5bR&%iF0#g9u@F3Z((6rWtw3vaNEg`Xy&ewIy=3RmY-RE*h(09Z(~<=r^Qr69t<Pbh4_iF}pGw0?rq<ZhC?wL!+7@!aE68Rg!qv(Qh)gMx_GoonZ6af)4iEWYU4sq@0jhIjiHq)~5`%2QGLBH93)3GOL!1M#qZ;jhyen;n<ZH`z(ryBV7YCnt?`3mskEcfm1R2QU?ZXCNd)=7jhNX)JQaxbZTey20B?ZMJqm|t4h!LyNA5zkk~`G=$Jd+{{a!g8~MrfVb9=827izPHg5c*FxN_Ogognb5fD>jb)+a2B`$@73h0F{-Rl-4VL}RNscRb)&5$}G#EYR<7Tn%!CYkCmxKu<<hKF;SCksl<yetbkbUtHGJdr~5U0S>hIC^jxpoT1$wszRwx|YC+r2A)}C#K(s6&@ON^;OfuReJOqFR<$pthRtU^dSM{T?5aUzIS8i!z(dQNL?C0#lN-MJ%kAXnA{pr=U|kas`V(Jc01RO<kL0Y5ow>Y47CM|q*!SWLU7AWX5BAYQ@nmP@)c50!WUgnoofNKmkhc|gsTC3-<&}=N5c`7<em0U3P&=R0+f`XK9FV%M+_zuei$8LQ`U1l@}QdR;?qIo5n>x$?(i)X(m_~+2-qkNKCC<%Gw(FuTQG|B0jdp*Obtqz2Z@HwUr3e7W<hb(VU$t;wWjqZArPtW-;xABP57>uqY2ssy;<hp=*>mVn3P;eZ&*D@M?5X$)D^&SD)6=3N}7SU(mqsdo=7k`ES@@iI;uP~`BJJV!+SlF-Jwf}OUX$8oqlAKZukEEtm_<C)w!e;IPK+-^R!IC?bY~=YM~QOG$^7fz(|kDSa=^p4$xXKWT{f&RIhNtZSLzlAQX#I9-Sr%JvnbK$@E>Z;YKqQ%a1Xu=M6CVuTUY*-d{hp8~UtzGh-SQ7U_9|<uY4){E0j;V?7QVn+|j*RV1O+f?YkXt;8<#N*#L%Ewr1d+(tTD)l#|d^N)LG!qDk^#)cfhj?to5P$e)E4l5E`LkU6SE|G@y%5KU{1=Tk&D+@gX%oK1Obvs<c$9fWoVr8i=$KMzv`)>$~2#Y~%6HM)lc&&~uH^DAwS%Bg?rII$i<s7s-(myJ`&@RiaU=QP#N3e;JmTykYVyN{iS^or^9tG1bBe&>HdDA(;8`OYpk4S8qMym3pF4Binis!`i2{n39xD5isilxv)k1{w!*@q77QvDI*ZYY_gN*x%*`Q27a9I4hXTV!|ko(jNO|C#tWCOpT09^?+`)<}N#ZO1qgbp91C=+qE^b+OY=n}}kr{t)-WsZw4jreKpM5+gXxMaUdA#}x@uzn9{@GV-R~PaSGCa_u)rb=EUZ-qP8z(x&CocZ8_~_A8Sy6FNveaK;^z+z(&*qi-&j7ek0XUwl&Mzr>D23c<;|!sIDCXs?n@@0QZgG{l+%TltWSuPDEB5&e%aHQ(ncyQL=aQ<b~YqhbSmbl{r(ZVI&lX)mLyWKMyuQ#sD1;vj7dHo=MhBXCx5!7+q6S9^`km;y-K4-m{`<_enXMIAC+-(_4{!C-S2ry1=07hhlvN(BeDH&j7xTELc^qIa+hoZ{F&IofGSXXVD+v3td=K$6S|3RfL`F*xm{3;Y^)AtYtxuK|qo92#qtG0y-}Kreee)R(bzFQ!Zm8({-``5R98lfTdV-I+Q0D1&9Bl)8a3?W?*G%7gI&hxsXKx$@8K4Mlz(3fiegsgVTk3^RwyBX3jZ3*`0sTVj$u(~d$y<<Mw(e98SG=OwlE90ZMBpFjikc_rdskKzgrkUrHEu&lJ)xtX32S_M(Y)-d5=T<HcXu{yE*`${V;z&UGL-ro<r^sq5xoTl!CP9pY>kN$5n6biykF3;Z!Omazd7RRpwIm9diNeF64HT;1EwDMJFtIS%ie9Wgb#RW!8s*cXCpVpe(B%Czz`g>5cox&c5F+N(zH;f_iJ1MhDcXRwh)7uurL+?%|#}lgI_v)a@baWU}7mFsiH+_i&+%HEc^IZ-<Vs+j}m3sV-^<gQhdM+|z<ewV{pyRqYiIkug69N6`M%F#veQ{wqNbNmRl0W!+tq0s(n=Orout=b`EguZ?KT@0R_C0PXQ1CMAYw>HWF`v71Lw5RMuRg%73g#N;^C3waKtsYSNB7uGf1xyQQW}}+rC|wFy)DY9D?IvwP7y^M4ilA_Wy6Z&erA60`=*qAHK>z-m7?(qi|)}#bil~LaKxpTQUC@cXogSO?Z=a^U^J6BCekNmPE-ifx|R^>@b$dwIkWICj#XOUgs)g#{@4OhWXlTLlce}2DF6;a;ij)??AOYOWHG6^vIh<Vp28^R+?RY+?#XxAnD4Da=*ICeD}j(UP@Uct<&taaiil~+*MF{=Es7s8-i642{oid-&=HO@9}$Sd3|IH*foWJMcqk>R3APR^*12j~O@o^=<K6BAV2&{PV^L1HX2Qc+=c*kI^j!EyzlE?GmxZm_;073r4^??cxe=jU&Se1%x!jXRM07GIEUQRCb?p^Xrro=RD-IwAqY@>|7>X{|o<Q6l1KP9#Q*A%vu$)3UInQo%)Pe3<W27y?8FBPU{7Yh^bzH%LAEAREnU1~SXagLNKZ?J^!YrBg36>1<0dq}N#jS`iZqZ#RKu}o{6sTF;jfT>QD4ZOp@J^Rd#sv+JbL>5s$B9I+`m9Q}V4wFW#Lppc(VWWZ^2|mzg5|7E&=UVt<WlJ9TXl~on58Hk%aodnFmcIv3H~r(Olr4AF`!WXs^sfeffLzzeUSkycy-om1OP@YFy;84?~ZvxvFX;&;VCpk`+*o>S!4^Y{GQYh+B2_YN)pqlmsGTC_V&}tH)F4H2M`$t!EdP2i6VAXrIqr^%nZxB3c6G>hiz(Vfni#}mw{+U&rxWwvx*e-GKp{%rQH?TW0bw6US(ZrARIKdu-IBxD;0|D_zZtQJqUCBmlhIjt5u&4B|XA&VKZ}0G2j|8W){J~uLI7jnifG{fi%K$5lFKe&2b=4OVReb#pn4RxC$5ai{i~`DDY`fG=t6LlV?QRiV0w_v3Nx7LOMdk%ZV%hovGhDEM=x=zV{;ltDfp~;<JSU^uxat1;K-ZYn0uFvYfw=;#cz^sFlQfydCK`(-r*HN&ZrzcA9e0koJ9{bGS)e;DS{<j7b)&-eRpYeoBQpU2hk@YnP0I!9FUJWN&|qkvphaqN8s5zDy_lx1dFk<`uYIU_(Y=#tXcH)6>M(u<WE@jG~w`Ay%E*#1K-Awveb)++mW_$>1P@m4Km5m6JH@l_Z`tlZ&t#Ev^A$80Qnx>gHi|Zqa1(D&m+kQ6%b>69<iJ63o4*tiC7hu)dT_wYv$!r&%oYH)nSCF%nEx0W;n6eg_3yx{dxqaU>^duaEC)3ozOsC?Jj<1seX<F>&YIr|2701cp`{aEuu<i}lIdj1s{s>V@YeRLXI(#h>)gzthu0@&%C<hZbF+8=XD(>i?)t!O%2$a9&hGaS-=j3iehsTdT-S2|oz3H$<uzQJiOnb{qSo9Q_#Oqb-t!VNbX0Q?NAXP6E&|%HL~%eE!+)eX^raWT|m_K+=_AbV0Wmh>P;IOM4I;j0oxfZ7BquI+A&bp(2a4h697BRlozw)^n&e<N(;>)*i@hJx;4#x5>Q0vUi#WH6h^fyO_ys`DClsq_*K^XSZNq+N_a?rmSYOzT$rsc<tf{aHFnC&VsTz5&JHLKYx!p)BPg=xAwMwt(afau<4V#Q+0XV-A|p;$2mNni9?<0ZYV5cPXi97$7@10J8iXs6e#FWkzM+Y05-%GG*t*E+J1ZXn6&*|0M8;gu;m?H-*Vu~Xq^nWfh}u?(Vv6CiMXKl*Rau@$v+*K>;e?6&`Zz%UJ89@S4ce2JtToBAR=5gWNLHgbh8%G9RBM3B}-CWY_mmiV=Oh{#M#p>r$<i4quV$;F!9LLH#FjBume9b0kx3B;mBk;8K7KGf#C6=e()3I?Q<e9Tr$0C@|G|@s(DZK$?u}-d{=<z7^reYCZ;>qAJu5rUt*ku(VrBds#&a-y)d&fcsNK*!cNs1jKx+Ph1@z%Oj+S+|FHyEA{i~Nn8fYSoi&)vsG1C$5fppW`nSQf#?<xzL``4yOm#xcI_5YPVxX6H43agTbc!`!tEhS;E5(Pq)Dey9X61}!(n@Gt_|a<h?>Y6v+~x&SjA!@*%MwQR54D-ep-0)220VPXcbz(MEcrt-JuFS&7iktydIo}Fl&r_J79F!3Q8f5-A80)i+g}=YgppQ5FXos;*WaUB?pjk)=1i|v`C9Z-g5vj8Y;<Ir?J|izPpH43!k*%+!kB5WL7v9n$R6LPax4fY^S@SSfXckxr$Am%4|So)*FbZ9`b(`iyR+9265{?DoQ%J~lJVI$<-x~0MY*B?m$z_7%_5_mP#VG*dLW2_W~EhL0hyaGp&xuTvLP{d9_GfzpaKSoP5~wmTxLuRsEBn@Y0hehlPqw$ZB?&_pz8U^4r2N%5hHPV;xvIg!Y1MYbGMO$s8sQ%{GU5yIKWFa?J=--IoV@s>?PrUQ+bS+#M%Ie3T(R277RxS(+=>D^ay)$IRTfWtBr+JT;tFhvKyV`>P_Dxc41lQ1Uhg5Ne_qfT8K=%y35nQg@+{XaBq`p;E7PFrRh_*2NBhmg6?vyQ7VB2|9^3kZ~Q6$(L^sM{#0=yEqni?2;GWp_*o2y`OO5(%BDVxV-jUTif`~bp$SlT?7Iq}4jRp}xAChEh-%;%8Rr6Hzn`@=RY62?X87zj2j1RP9EIh@O{3$Ov1!X~1zSIa+yT>9rn$>kmc!$pD#`GRK9J*7!c%!@DD!ugBjo>?+(AIF@B06g=$%Y0+@jj`$p3YLp=JJdC2CpnPTR1y-*Kq3LII*#@#&h9ibN7+6>>za%qinNt(+I1O55+ZsX=#j03`nk2yCo<s$*>I+V;ZExoi+U=W3!M&S5f*qetaQ105Q_RW|`b)BDN#t=cI5XSt@?DlHq_&?TsW1*ec=b9Lekd1{^720Hs$U(T>vXQ@dD8yw)bwM`cAGvFmki%xok=vy!%xv_tiF*n^^>2;Q5EW1_q{Diq{$_~uEqEG%I=V1F-oFnRjs&#0`|KV=!9Rb@r4FU{6u)YBw8djh1V<4pu&5u&+djJ$%+aN~BDsQ&eg0&H%OzH{K=35MRtKrV$+n^?}5^~k>ILWJ1u_e*}0v0a&&yMWjZ;{S1{2~fCF#;O507{@Yikh<y{U0zWgv1#FPv)o9^-dSjh}~%u<XwuQk^g9^5Q_h#urWA>9i*$dEu^Sqch(=WYeCG{%tBPK4{?XkvS)W6fz?Jtm&X&UG%<w+$(+Xu>E3*HUEe6DNh=b$9hgjWstBr_2BdR{B+#4<2$8ilqcUP{*U7eDQ!dK5Rl`Vcw5iBXNylAj;WE>9{Rs0h&74wJ4xMjQ<q-1A&@)k*`v)>dKNFTfm5f_Boefe_#yGj%W!%==4`%J@u9TDM2Be+_x$32`S7?bz`kQZys4g%NLx%+Y4{&f|11xvNMl)k|{^pp0&45-dRg$G`LQ_R#SmAzC%-FJUsmvmXb*Z&>7Fl9)U~RmCMVrj))XTW~*_dvxdZGDaBSAbq*C#VU(Oj(>1Y?L*M2T=8A`AXPpHvdd8`w5GwHZ^k-M;|V^f<DwXA|%^^;%qI(_00sf1BB2!yq=)M(T~aym5w|K!(757pki)0GA4#5=um#i0WVc2*Q+iASRg4<|-HU3xsj-{9+w5$gopan_;Bf7S~A+CA`lBI@n!RrB+ZPqyXxLn3w{1O*6bcM(UhonmsCsrD0(&B-iLTU&?cYIe~6ntEmZ!NvjUf(_3Yje-rfq^Y%{KB!|+)o1>LBWD(XadQK9BTlr@@O!$;fbJ>Ug5Szwl$r*QXDE`pYZaH-+5>4A@w}@QC)I;f7rbODXPfY`Xq^31Z_JmTW$uP*6`SoKa2V|9|v2k1{!oPk}PVjURxm})RPRbwacWHkOV+1i#_`U3P#IWtK<MM$Km?R;mOVO{lF!|7Bmk2sm3pz$_T6Gf!xZWMOONeTrL{pJ4_0GN~db<d~y$ddIfGSfhriT8SK6GKW3m3?)BxZZa&hsciEeI5dB{9zY+g<?|F%_*8&1vPfNya6c1Cl7a2G$sANNUGW)=xp_?woBgh=w~M?1+-^?>0|^O9A?<v-ML%Y?NG36n=o{%nzrSX?w(`GtEwCAdKP+_^BHJ#f6e53qhawmoqU0<gf2{uoshcPMan}alB)s>bGCgNkLUbSI<q_Z)GnaPK#DP++rf>R&CGHg6%vggmUp;enY1*Vc!jUyyJc7Cu9pIdO;*Mt+Gw5U=tGlqvrM9YKkS&t$}vcUc!oWJyUQ3C~M_=f2rFoky6&MJ-JW(_FDF?_)gBtp@b{2s4lrVoS|u17^<G`bkhPW((5Kdv@E=n5HDdUq!9tz#?iQiT6N4wl`+O}U?(&a)3##=8DRsOx_H1;u~mc{Ttgw#z(WvNYhRX|w9pcCgx?AP8WbK6F#*+wV};ipY266Su6NS1zShnZ0?KVQXQzHmrbEpLFpc)RUwI$a^8xBYJ-aYVM@QOY>TWnnWF*SV!*uZ$K9c^Bd$a^@4q5dISjk^8WF}>+%;6yk@%x1F+N8z>b&yb;NsBk2LwDRAjhb&c=7Z6V)L$aI&S}eG-D(qE;uETdd(0F*gYUm$CFZnTtzRnTBKRV}NZz{R4eJ?{*~Bz8`_tug{zA9Fq^vxE8LLZ~o=Kg&0HId!nLqYDQ5B&7B~{tF2>JRbh5_(Fk^K5W3wk5RB4x6Aewo8Q7tJn?Ce%>^kq<PWkQ7z|-w1HJI0b!;$@jq{hR(0AMgIfnd{?K)CQwT7!jpDc)HhO)Yc1XP<zUs{4W(E-KKm=|{%{>;C<`Ze=%sZCwI_i^0Qi*88t%4aI6=Pk1$<&`5<HF6(@``OjWdx-xe6GEhvfOl=Fr1wYLpkEIKdIp>1ro=8i&lPe2x`)A*oNw-D&Dqm4=nyAIJ$F|7Yb7+YNWo_8INc2_Qd+s~*h(0wF@&fuK>~QV3xQSNeL@LT5lKqnY*YFIE5p%@K{*n@{h5j9)|sjkKhPYIqm?$3KqEP+2p%T6Ne?S2yKI?!@6R;p(}^jq*%|g1TfUW+m9qqC03>eMIpjC^OC|ulkMJ=@<o$!;bbPp;Hwo|J?j%mUgDC88+=qBgtXG9_SsVyFZz%z)+a7Y-Z4h#hT8y{)9G9$t#I?J%1MMJkNG)5apE-dPt0DGEuKAF-)|nS%v`oYoU;DY1Jo7BYD241a2m1HLi}hQ8a5-A$pr$8>9#e0#x(~sEX73Ufy5(X)&h<m01)A%YY9`@?apgN!*>mB!_EIIck=P3k!Y9G?>YXxZaY~-lVh!J-N=J1{>U0*$XU3o>;PeT)U%Be#{#4z^0pXGkZ3M1nk&KN1q&1W+s2AMI8Csf<)Dr)7B{}y#eEo;+HwqIRdxgC9?qAGlrt@?Hy69DZ`lO>I&f|FOSE%+Q*)&7F|tpe|n>%Gi!n`j_Ez=Pi@C7KIsqGi9cI1GO_PGG^;^ROinApKp<N|Kq7MLA$Pbq90TgIXAhpt?9kmL<#auKU;MJ+pbLn})4=k31c2A5fey8{do}(11?pf9h6U3s<B#(hh$ty|#48Y6pfa~;o?shl$G8;p_Xp}!=cuBtg-WJ;h6XU}NpC@V@LCexH454>u7-9L_I7jAR5H%m4RR;~*%&W1aSx`D>z(e6!joQltOSx)ZDB6kofIpyn9N!5@z0I&OHn0PR-d4?d^Z^1V*Rm_e>eu7wCS2SXqE*&$l_pnw71CO3JrmFitTM&sc>@QX%*#mI0|nPsh&@&B0ibHL&Gd&;7HLQ^$N<-(=gM~nD@w^S#;xAE%eS&9x4@7=X$fAr((IE-QCIxWsx2bL(VF0adi8{FLKJF>F%1C_1g5k@&zk}UhS!akvwM$8vwxC8>#@Dmw$4YaH{ujI_8WxvKUHBO%^Kg4&fefAUK`ue88LPf!)l!g0mIjZM%6q6QP)1i!4&MYxttIJ&lcK$XjvQAV~YxbKuH5ZjN`bMx{~-+GD^pnH{|!_>(Y7SOxK~^aoBfL(nIQc`H$5UNH)my@-AFB8Fun4@Nz2l*55;T`Fdi65Hx$P%BG1Rpzp5z+{aorwVc=a|uga-zHW~|Afcsq(`zXG4F{Fa*1$73QB$0W}<Y0pa=fW@DY+tgrE=e+A08MoS9(QF&5kTCJQbh*UA`gTb$93*OUZWQBM`!CG|<s$_$j((EDEmT$^Zou0XlpO~D!}c37et7Es)XY84Y;y+cP@Z{c?RMwnSBV?0<)f|?qRfH2mgph=Q&<$iyH<Dfds*W9kuJTFdL>0t#+`XCX-o~ZQ$cU8pHQ@jnZf;hjQ%p$t+%Gj&|hQ3Mw#n2zJ8c5H!0i~@J+bQfMXlHGsC0gnxUpZt^=PorU-ArNRyQu-rGDJd^JUx^m(x;z#8XRH4C*1FZv()`+<{ftks(m1BW}}Rsm?xoJUr=hVNs<Shtj_XZpn{_a0-XA6Cm+Dna56oth^xn;Gznd~%+)8aAHF6RLVvSn4!fS@CW0lckYoOQwK0{s)8nGx6%>I3)USjrNak)TE!RDd1_bM5RHHW3>JvhJ{thqi#jRu8Z4}%~)tR(Ke6C1rjzx<dxpSiugby3HAFW23Whj(fS+*(K35%n(q(4xIqLWx|l<(;e3m5USjrej|m{dAb6T%z-s6(LQ1agkrlW?{eG=Pe(y5*K4Y1>Vk2UCBqmatgEA2{DKdg(y5FE6lp4By{Qe3ZfQo&`oM5V}@1AH2<@QX6q1vE<&*!T;;4=Jwp-wm+%}5l4hdW!(%DDZ15SmDDxaahB4^gXviq@OIv<4&K^-E~Ik%Fc;)(iZ|wwGtqQ!s{|{o>by;LA$H6vbPIBvTt3iI!8_O^BclDJm{xnT1k@OU;K$|Qoh9st%c5QgD5!`drL2y9ByBnqmdPLpus^!`OyKFXBY|6WpV%zM_ZE|+UhPxX?$3fS01?CM$7Y{eC4n-hJO_MJN>odx!5JAAw6yj>^S$of&u!M_8XW9Nj)mkk`qFt6NX<P#2SN{7s6a#rtpXhq-!ezGk&V9imEJaJ*2PDnFrIxn_U1uD;<3{3U<~9gwmv?YHL2~B(<P?uK#DQCl6U7h$<Mh;`m{eN?mf#%_Et~11DC7vBzGS-2uRy%i#lpZM^-kb`s&;`et_*HuiSHS`X_{QMo~#Xx_i^S0bmFlX5!=-K9|eA<WVl~+5`yvs0LD7WwqJK6Q{dlL12l|o^3{>QbqdS@U@)Ym(JOhc>H>l+}<ekPf#=(>C3G|nro_EtWJt$+1<QE`J&vIRa^l}`=`2v&>R!T!=Fbx5pKXBAlNRbsA*NByv@V{)&o?3ctr#SWU5x|V*r5qXJco_ea-9#R!_PqjFRFY2&lYlEmSp28Ysg8yift<lqTz0V2p~Y!!&JK2H)7U=NUsdG6Jl{Mqc_Frcn#0WOA9pB*&-`v0*WCltj~P?#G|Hu-J3%cw-f!<G*r%Fa)+R>qv`-EFSj|Cx_c$6POHNtyx#a+NLaF@vi$|+ihER0($X4)4=rx<?qvP@kBf{sZ~Wj0_^LeOsi&R!8!&9x|%4V$Of7GY89+~!LX2rO&?n7#ROl_?y4GfL65O^JYJ0u^@%}>*i-?A=_fOh-VCN0{wtOUqVXzOG)s?7r5y5JL#fzJaF)UKu~YS;(CKrAo)}SX6cmS^n!yF(pdODlNUtHIk5<-rE@1s2SewuAzchn-NZF!qIOhI}CMnC}7~*SDMMNJcEa+E61c$bSJkjnX6z)td-&%8_k;|zB*9`#R!yLFT)=3*pFvIQm0dRVSXoFG~jwnaHX1d&epW{wq{c;hFj?rtpityfvI68(>MY;|t9~87(Lw*BR#O*)25Wkfyz?QtxqV(_~$>3*HM-|;2C?woM6N!G2@%;aU)!z#C`?i&s62!EwaMJrkR5TyG0IthUop^zH#HUk@zcZGPA4TUqj@gsRxEID&?GAcpnUot&L+;AG5lkQkpbJB+jCKu_g%c*F&)gj)U88BvITKM&U3yE-4_yB=(J(bvW`IrTJZo~-UAYmq(&*EWSo$RvDU`?sRzg*$<<gR<W9@ADJkmEbo4}m^(yBNa%oU_ft|t%!YcT$<#alEqo47P`_6p0ywt87(7h!uy58HH6Egi;U-rSD7_^)RrtBV$Uwg~F8;TzR)b3K^HQdg$(m4oK(kE|vgN0uLv?^%40W_~L$GfoZCo0z{bZf!ofV?3_1OAtB(iAicCtQ&>;QjV+U?KJ0sI+D-6IyOwFuW`)})d}HQ{a8>~xQ|6juHFDJQTEG2^8nr6!4sSt7egV1*7zK^|6e%+QB`3&>(Jl`UL^Dr0_Old9j8QyTXH8ko8j(*g)Q8z_PAqnM=OKLdcTVL?L#Ns8K|LRor}0*V(7oy8Ot5qSbJj(Y+Uk8L>;bcoPs{ds6$5L=ch_!7gtfnT$5_JantlkO?<q(=h@;0ecT4~Kh9XNCDv=MsHglT64^e07ZHkcBN_0&fh`ctxMRQ@UZ;fh8&T0!h`?#dq%hZb^0>f$Ndxb+%T|pRl@!_G=z{u7qM^FJV*iqa2$utr1lCOh<H-AHC10r{T{bb(8yVfj|LI)%ANxUwxZFRR{=hB)m27^XseFa&VPt)g%88)ySj&>@8ptJs04z)=3ht=KD+cMSWE<=VZWBp!gV`aBH6u*%DIyp2$9kXDHUrb6_Rn8o*zEAU*$n(+aj<o7J-n~dCE7mnFX2ITD<ed+vwjDLx-=JR&EqU=L9EIYORDYVKg}mqE3}m`yd$CHMhn>F7f-6X<fKI;Xm*fxZ9?I2fN>|gXZ#sAAF$Gib4J!i@Z$6)5tO&m|CXM@OhH2mEPLanqlde~AXw-`U^eyvlr$Pb;?Va2*uEx)b&}i=*5ucBC<+C>Oj#<lu&xq>oB4Yb>?DGf)AAa?fUtl4YK;k2qr8h`=}b%c2xQ6k>*qY}^sc!OQO_(g*Z4h^6ERYv`;%F+t$GgD4z6YiPKvJ+S(-At@WL6QeRGIe<1QdqWA2*8pHfCnKa6O0SoSp!G`KnWk$74BRaf;on7(Vn0k&lQ%h>Uj5mnKbCs1{Hj?jIZ8{H-O-OrN7S8H1Le?&$VGbvgKXWh|Of;c@^NSh5>PHcVrl<@JUvz=MPnITU0z7AGY9P85{NQKg=$XCtPC&P)IWwd6Q;&!uO3oL6c{?tipni1hh`5j8Mg}VN0s#g!g^str7rC|9BpYHtoTybv=jC(GmD>#?QSHUz}YIo7{T$BrEmTx(bo-YVaXkj0E)yw9(;eA8qB<HgPa5Ra#oRxeGCmbp0iE7pP6K2(raZBKP#45E~O!jnaoQ6_Z{?mYh<?O8h%nU`tXWing=5@UsJDDbP8t-^ky{nNsLp26rr-LO4QmMQ)LS7kApBLH{nfrJ<d4?m+#-B)(;26{JHe(RS$kPJCia+p00+^67MM0k=lrmXs(P?7f3QifIIcF0N3DFziErTw{J|I633iyL$`a)@N<gQ~aIt`lm_@i~aawG8U-E$*OI5`9>Y?xulX`|-+>03npAuu>@j{={dwdu*u%1FTMZMPe|2t|!6fUepb(Y4aWq-?maSs-|h<FTj;LOJHO`nJ_-2TYAJz5*9fpg>!S5Ab>fy;H};Ci$4YU!4v+<FVHA9R~3z0KhwU{<a{iXO;Msfz+mx42D?X-9%ZMTgtwsV0U1;n(K|`9ZpEmRwHH0eE_hZ*77QVDcy~mwYP=W+866kmHhci8BpiSve7Ab2s_#aI3T}sT9D96!BkO_PJC}Cs|Afp!AWlyFmVdWfc_>Q;{v1L9Tafufv_QGmx0jLH#ym}`Bj#rRwBsvL^dWUm@6o-@oT9k;c#H)EUTR=TfVD<#KCdX0@T4t6xOA0li&=47YPJ_2!LfFrP)c3r!!6<3sR$G>iyg1Fplllf!f8eR{v<>LQZVrWZiNt67J^On=ln{c5`vyt`&`SMdIX;ZI`LQ4~#6AHwshZzVz<a=>xyv&i7@QRi7aIimxVj8JC;?@p8w<V4%=}xP*4}i|iaHq-Qo<L)5<fVOWDfM+@*A42Fo(s9|PpX+L^oyy<n_v{fKv%57PKJ!L36LB!WZaP^*9b;~(;C=QM9A=X}hELk<dMB=OS%E){xJl*W=i%--;-(8l#iwJyDykoWH1~=9*K28@eeLWwKvFQ9Eo_n3vCRM*RN6I|0u^zR_#EKIk`M1Edo#GoDn#4#I^Gqt-z6*9k<j*td8IA}3sZ@;S80a!90Lx(D*%ng#T7<VzfZvenQC~}zSmRO$zyC}%(T>m6mXN(E=29rw07|R)-iMR)bia<_m7Gs;oUQ`cZ?X<F@Utv$PNWgx^q}WM_{Hr<(h%GSX^>_F*JMYLsQ9JG@q_A~t&xt%)buGWcr^Ml;yWn_)+d?KDq&7Pgy`)PP0_-teKwq_p79DED*KEV5@PJGxDoW!h@S5ck1kcsoY+!4^G6!ZF{TS76fKVm?xYHnIKi)?Z?Fk=F7e++$vheMKEtFs%u5beO{#UXnCg}@cuN;8lB4zIS{Btsg|^5fw+=D*_Qo{xkfZ|)p87oDqu;dO$%?a*x@_9vm{W%zV9G?f*xp@bdv}m=ErbgMj%-GBKCV+2E^6Ft(_-AoDtQ7ejGQMcWYFBH&&r+hj6wD&$U}3sVDv>TrP|gUN-}d6nWedrVHi1rmTyCu5~PB6;1Z#E{p#k|gK~S%8gHyA&kTYG{*S(ZsFb{G*=wq_zSnPzFoq&5Cafz9CdI0F#W3xu<0}rCLtlDpcW@tam-4j%z2=mWcG$rgYW*O>U*!ldB)z(7`taU63Tf7=#m1v;p*V!uGOUPqJ<SRGXcCa$Y*+<|h9H`Xm5$Y0-s2eeGtOzFG%7S;-R~2Cp%8D@&4rJSWYidHW{LSxR6rU2O~CpsU^bofTOggTg#btBM;s3B5I&EGIx_4l=ijJ_`Pm|plJnk1L=N$Diwv6__(7eoxd6QaQFeVULg+Q6cd20&9Jx8V<9h44d)D}LQVF%F&3fFjSw)R?G!6*AkUG>?j;3_5Ov(<{7|r^tq(|KFkyBOaQK1$bw4ODi^)JJ5YK}&^pVy4#Wf{+b(+PA=(Z$ZoY@Tq@@x%RynEw#FXf`P=Iht41B!TIPbZ$-(4QkaArLPd<_`Lf`xlV1+#7U}P4Fo$y!SA3}crLwPh{T=5kvRBD9;$zE5Ri9=URD~{D~_#l#1l8n7<H1FZF9R2Km@oE?M%!R3}XgQg3(j7h#v4>*dpYG#6R8AbAWVKMXHDwF|`4)gUZ(~?WIi!Rh-R#2p*bYKCeXcLA_?w<rulkH%eeP(U4?YW0^9q{Daf4oyf>?4I^(u8L)BasQIDO-bZnF(m(|UHSAd6(6)`)M7m8@l+RDZCYwF^)6@oDP=*o+6||hhn{pdBjtN!R$jGXG{kHHn9P&9QUja4ZMuM$+yC3DY1pk0N0#T!I?`?|{C8PTfzLo5cBQBgF`97dQ;i}Hv`B~!;PsNO6{hyQiB=S79hr@gmTBTBVSggN&oPt**idEO)a}5Kahic4Nwz5pCUE=7;r`%9o?%U%M{Bk(8)OrTaT9L-!D<-eOAUyP!<uJM|PS7W&g(A5VJ&y_*8O*}reY5Yo)cniH{LkmY=KOltdG8#&NK?(SNS7#+stoQMgRfk3b7qy?t!%a^EFZhGniXxLl%XusOwCLlnkh0TrV-PrCxpUVXcb)hdmS-Gm1AEil&0wvac{|bk)q3V?nl56WUR@!e;iNvx!Eo--_b4?xtT#q=QGTIjI6C&8A}f6b-OU-wzZ3v8JBth@(LXi7DuSU$7NXtU2vDBAl<m~G4wm0OKBOodyTBgf_nIeM+dqEz3=tnz6B!^b$0-~StnzbZahNtVe-;9{0=(1Wry{6ADM6@^$*>&*b0N}Ne$k|4w1J=Pkbi26f8}E2avcsFq93f`H*gj`RKYsnMY6bcqkb0P>xDk%?=xYW*bpe;o)3fo~hQ{a9N0<PVZh@6%qO7f`P7OgIv)nqyelKR6AWW$0<Y3;ZI9tcSRrDPG-Y}!6Xt%Jmj+Ta{TIza7!WiLoUS5=_<NyW6K*D$z~n0&8;M(xiLHx?H=4~<qn5zVdB@3xe;3tg5y2p8dcy862g!_{lJ;DI^0`W!8`O`i?DO&0M56Y!rz_Bnd(xdTSAg54OCLo_3=QUT~Ip7nbWt<<+)>R--+vyjHx@NSY}NTT-|}ebwYh$cdT=y6OYp0#4Z`-)>dE2t$m4&b!4Elyl@LJdL%~JkDF9Yp^q_+G)M1m#N5huTL{u;M=*PlMhFho`ttojL2TP`QNN4e@s+PFTE4@wJQ2Wm8rRuCdKWBhnw>lh&2&~_6T&LMujS-?%65`5jwz!Uj@1_jl_r4-KI8XY(wI3IbM}Ti^5&t^e>s(G0=1Y!^dDT#ewIY5J5bxZL%rUt<jBr*H7DTmhSVY=#qMx}VB&L0Y|OIGe4z!|5f9G*izmFEPRM(`h<;U}R?U<FCo&3C42sghojm>v>qM$3`jq)>EX3S046j)*LgXCG50(hb0tpqC*s%r6<?%b)MFiDC)y14iz0^mHfQZ>)cr?QrtnP*8q6#0#bx+DP1>$yKhw+WIm4dSxDLFigDX{;0BM9g*QhA=bZF_@~DeowmkO*rtCD^sAChS}_L0d|&d{61)nGwMP<X$mB>-Z*Qpw4-?R~a$gq+GPIiMOI0kb?(`nOLdGi^;wc>)u6vw;(|CAuMS7mSbeBbi=s$9&pRxixuxLz>L*6SXROt@BbO%;QAel4Fp(*2&gt}6Ln<Rt>M?dgC93*Stj*eCz~dWG_eJT$*Y!0FV?boqD+%n<hU)C8<he~G^QUhtDV2GWe@wbt?lV6Yc4`O%Uqj`TZYfsV3i@R5-xoE;j^{T2H0S~AtSz9)8rr(V;eXoheE(q(=fph=#Z8iWd?K0g)>#}Z2d#`!p&wL2eR?Z=f!^ufWsqO?3A0VRjM1<)gOugf0EdyYCh)EeLY_?Et$I`|L){Waxj0jA|Hh$=oLE?!E0>g8*qRw@D{~45qtKuzPV9A9&whhLuJHR7VrGLI0wbn44$9_cAC0=xC20f9sz+y7B208dn)PkEC_8YEM5kE9dRnfvD;nFY}vrP73v3DD}o|vKhsKhJp~GOzZ+)8r(CXUH9fs@c5ZKr`W<o(rc+gFsw3zsnq7Oj%gGlOi{`T_z*?4jO{;o*bsQ<*qKc`LH)0m7b9-gNgm?~;|0lUYM8u$b5Ez~9mrs?zb;3thd>}&U;Q-^xkx&zWk&I8|dYFDZBfY$yeTO!-a%|*9yLyUA<D0Fa?)nyviNNcB=@J=R8RiN;Xr;SL0bDGgglPD3(_W1*^IPQTS%|NX-E>G~g=J?-s&OS$m}U^_T}hGxgWs<aicfaqTC?tNHJI~#ku*i_ISMn%>6MqqX-!&P<8yPMzy=*hoEPnMhYlG_-Oyrms+_>||E;ibR@CV%t<pO-tcxMqBV%|Smq6(EK;*>_@|_a*uMb8qi?{gdZ&F}Jji;G6N^mAFGJO7Ul?n|;%N|kUNf+9L2$^r9Wz7ECFpfE8(A15sZp8^MH;Vq%iV5ai3|fL}xsJ{cyidMk?jZ>aKdfp5X3jUeOijfse<X#pYm$LP<yAFwZ`LL<J<Y7YS)oHZ@1V%EPX8bhE8b0uzr^HgE1f@krEHXj@&(!1(C)l}p>#I{_CAP~t7sflk&IpHG<c|L8j4!<=u{j}#}U)Old(WkM+0B`^ci~gO;MhnmOTRO%R=ht^>YRGAX0u0UM*I)GUhFqoH(G(XhGK7jexC)X%A1#Hcq7hv{S+n;FHM(<3o&#sAN=`Y)p2wp^jX+<-HLv$)1l6Q)gn8EtGlCfSDsqlnyU??Bo%M4|H+}buqPw>c%o#f{Q5*d=dO+dHvF{Vou`wze^n^?W!$sf~~Niww@R0@L^ES4l6S>FlDA|^N5gYx{QrpO4aR4Cf&^C-Kk_Jl(}zCBjxogPt^`akPMO;!{(q}|F@!WxX7H@QCDox?9LvG<SwWQQh}A|WQ0YOrn;P+=r7&`PcMLql<O@RhEA81xDk`h%1u0idx7H%gXWySOX)5B0EN7DnF8EhYSaUbczB@;_WO`$E8(f>O;(#9#~LkY1ebU-fF!gRz*>W&Fh%2n){LJhzb*3k_ZF1I^U3b1&>|-CVNjg1D?~GZewA$UgJmJc+KFb5F(N2bsX)NR$ZQG(UmVxWBu&+pUc2#oX@#NF3FpTSwrH{6u<Ax*r!m|#0y*19i`l8-=hKKr78*H<mf=uFBNKG0=SQ;&?9h^~ISA~5s341~5<H={b=eWl!HXh>h+f(bGqOQl^le8NlUUKt)=`4$?jk^y1uCPM<;>4zV9-H?nz%qono$4S5tWf_SG}C53m}7P-xBlTco?6U*WoY1Jukts$$<_lgh}GI{Q1#Umj)BTJuB5bY%}#RA7aAWfT=stQ*y~Piff1|h4NxHqXnx#A~l>hb)|GoXo|tpoARKXB^*8MEXtc=>sQ}aK(gX#HdS_seVQ!&Ju7GS2AdEJaZ4&9Q5g~GCYo|C<thQ>k|o|h#mc2N;@U~#Hcg3i=MiBMBL;Rb+InWhF#2~1X-6Jt(hTD^orK*!JjIGClwI?b-X+{no)i=xv<dD(Ru>EdP&uluR@8$NHB{H18VxYDgl3g%K#>;bIlM}UqoVDj`i<bj!AI3`Y5a+TYY1a~rTHZAlAke~_qKgw`CN0dXz8^U?p*FvW^hH-UkzxGo7E+?=V_}IzsRO|Xb6&vN(?t)&_8y*I!Xj*HUL&=;+$1;W|%+s-Y!j$(5}^85SVb)(wnUAZQ>!<D<*yM5=wZ^jfUH))TAN(P^=zGU689xG;-M@YZtyJgnCpJf3<A%wnyJUYl=H-6KPTYO{j|cTOVbB_L_=M@Tlt86b#I!;6<AP&)O7Fap8A{12lsY@S6YZ82~b$IGgHpEuSIl0ebJT)-EQ6qg)`|iuX5?0)1YR^KI9zQui3RpiQY?9wgOwFCSQ-c*6_%GDRHu9#+NRnsB(FKrdrJuUpI0e^{#c&$2A*fa+)Te9Y4m!V^JYu4x8Yd9{kCT#u<f^VhifsmVdzFSLI?_@kI>1gj2*qRLJb16H*;Zy<XLUfs6LUs|;z3Y$*_|7fKt3o0W~R3}l*A(FvE$URPVO3s_9vLAj9DP6t#5|Bjp-Sx&Vi$rfVYtW9#I7u4iD);HE%lm>Z<#bVoCbQ;BYMOwkT+I=ZX)nZm2E{m}tUJZWrQc`(_9g&s6GC1FeXGMA_pmcdND=csCY&K~48-_?JE<P7;df&QK4B?gLMCn*?H_I0<i3yx@x@1mW?<q>*Ql_S%jp=hr<yU3k=lY<!no{#k4^+F=xt#ND51-fB|y+{D!Mqz6QTKc=Rh3waPjI*S^OPX+fQ^B4f6F;VIm$KXU^43H-QP6Oh~NznQ5&<9LwXkX*P<a5zKG+cxAnzu-BGI`#%%%qJ30Ur$E?8`i(j1Jpz<IfowwqKPd9SjWD$E6%Ha=0WRyE-d}^_Y8_fpi0#dn*cZeWos@LfHRfw84VR>_uph5_j`#LQ3n>?#_nB*L&9%oEZzzvDD5ITceP71yJ1H@ngC$7l1u(-A!&s4LK|hShh?@RXi+2VA13xn>Zeq1#%3-WLc(R#yA%;@t1<aQ5D0?)mMfH`IyA--@ZR-O69jdGHsdhU~oSh_d)&{q&GxZL8wu!se%h<Nwd7VI&rd>{QnhM;7A1~qJ4dZ4AAZWzRCBab~7=F5V4dQ9kg5(Oc)uy_!tOdD)f8RL1;|NKzU@w6JC3SzJ5CX+by+3ABK{8Sz0tOrpBctBAf{xl6tk2++Z)^dJibJzV@}tm&HBh@qo9;v}P!tIMXvGHX^4Zol!{JU}?wDUcxZFez#q{`x0DtVJ16TpS@_(NqKY&dEat%oE#>RgjTQgt2)d|rTT-oz0j|S%H_Tgu&^Ubq<uO^2a>)D{MyX_8V2XBM&(Cu-qf^hblN%XKmg%e|VhR&%-p`OF$G^>_Lp;NdS+V{fAColxAc2j#ERUXkQncmvZB-`H73}EX`rziMw30Qv2`!l_1@;A>|>;`=I-Gpovin;ja-E6B>+s)BU6pPG{)QJ@^HTSX0KzW1#q=_00zBLU4thRw-YhZZfG{KzaP>=S63{4lt#7?olyrRoVTSr8ytE7GJXc_w@jV7|aOXKbI8Xs+582c)u1yh4~36R+{UYlU#)u_T46sKkfokQl>LaA}C>5q6FKMv%W6gM{WZjnnBgX5VvPgCh#unb&zcJ}+0i&jlW7Laz7f%h9Dp6=D0lmMQ)M?{K)bVX)WNsVANzXY=7x;5e;&QbxpIkX$0=qQs`C7_c?gryio-yEKS?yQ^T5fEMFY5hej<|k5`@7H1BvWRb?b>A&ZHR2@3H6T>)Ijh%RACl%4!3Sy_SdnZ61m7#>e!3h!OI<2{+6EKGqCCN<a*_h1!$c+mcJ5ZPN&mAM1-hcle9kWz0V~vvSda;<+3D$Fg)sy}ZDG~IWw9!kLG&i@Ncq}x9l8O$aj=%4&)F!{jRb>rMyKJa>IQqO!bX9K%LCixIfVmKUR%1_Ip!noLt)tdx3cqOE`}dXAe99AXBq|g9XD%D*{jNl>!$67^0a}QAI*<ZKi4PP<#m#Il3@3TR9kC3)lCZbFA12@V$Sz*sZ;HQNYf{yrrC$N6pcDK?PzVtmw|}Swg<*XVqt_FeZuHAk|-+C=!MVOiW*Nk+%3R@%RK%bHjkGYklc&G!i1tN;!`p8otHpSqyWTY9>lEJe^TcyhmJf2vDG))Tj{7h_Xg(!re}#bo3Bb6eW?L5xXq7$W^#6OB`0|Kby<HX(Cn}lHb&JE^^`2r2(2IJfh&P=d|{zYx3Wj6P|fSmz7nmH;KPCP(ZrNxA3qf@Z`oc#py?iUy-xdQ*^ltm93|COVJaTN%ir@ruaU+KbcSbQu{$@pby^mh#D;v?)Kj>>pHVUz;0_9FfE@0o!)YX%Rgd{R9gzHThfM-ml|Zl<&@8QYsgZy~3v{Mf{E3vG767W|c*{FdNpKj&FGZLK3sRxzOR8?=e#-M6xx_so!bC}7kU><g^hJAx`%fggJx5Id7OMb6r5#j%_a0a$sD3)9PQ(G_+&!DsrO{}w@s7KFPSPmm^<rrp_yC4=6sb;7qCVA@pze-qw`v&)#G5T+`RJ-jqoWp5Gd(Z)N+p8pGV%YX|MG|nBj@VzE3F=JYB&X(JM=;oj075;nU;;I<nB=k4-z6cE_SXE!-N$V51~~r18sx7beY(^3HdN8D!eGTfVgWW(a9QY-M)|m0yHMapD=RK=?JW82-#lU-P!X?sS-AVyF^-vE<%floVA8D*;p4+i*k|22D54%&o_!FU^kag-FhBU*bGdj1@wpwuaFzObUsai`+(8O+FzStsC%NsS}|rPgBg$5?pR@fN#F7td6c5s&<Mf`FH5k_Y8ny(#aB%ZhZHXm-q^F1I(&fz;GB+T09JAcF-oV6UUP*@<b3W<)Z4TX1o$&o=*N$^6up-i;JEiecZC$2o$+%e)V*Z}5@?8M9?B+Lq-LM~6M-7bJKQ-GbF4(R<+hWyOtsHbAi>OF7>nvX+iEVF5O%U!r(*)x8u_Wv_!$c6B0g(HdH@th-oP{vDxi~7Vb)eT;`ZU}lr`EWm$$ltGr=!jCqT8h27bqePTD#F7Bn4J^KMg)@()wt@mK9xUb4Ys@717*9L)EcnPQMy8zA)uefOZO@ba3w-Xug`y-phG9?SnV?Tx;WWe9MGaIT|-odqw(#|+P=bdr<Y81eKNmxg=0TVd31x}sZFef2X@(Hj(~r6A%PYbcxvaGGsYvP*sHb>S*<0}Yj)gu$}Q2U6<9#sQ^~uMkdZD?KcUCu4G<ccc!D0^OwnBZ3*YlC@-hye`b-cEUj2ra4NG@rW9N9SoTZelbfQ)g>A^22hu&QVrKgz~M96w=i1KTIIO+1mgCS2=x~>GH>5-7epl}i+WbL<cZ{tjOKCk0!?xkI+k<=W5AZmPeT$9R>*#%JFD9)1l{+e-v17oQIX3w;Faoz-eZXQlSn?CDX1j8ARX@DX2pLEyh>-#R?G2YDhaSPiw{>l3Vd7#D|Ycfl2xl>K($(fWZMwzieAM%sC;M9WF#9SD3dj!Njz1^+xsk^Xn{o0!?0?(?w~ZdfF&T@8X4$e^)vDlP!b3;GM|11JK<(vRy!$_4Gv!L9B>hNg^}&`op}u^VX$h*H>DIxb@~WR*n{P%a0X}>rvcT`W>`~&aKD`JSkmefS^eU`T8{co+&<-0ji|rkBeMDwR%ka(x2P4Q)|J$Y`goR<=6m{RuK}%OSkqET7XPeTokil2*P{ZRTiVoB(N-nn14bJBOT^xe^-KtR=%gUOnMKx>N#gZFE=Z2ie@=C_<-2c@27#CpKSn@(K)vVLdNeRpB;`jVrt8Gk5i|TOBDVQbv(w9V6h14H`h^@VZv$W6_#x{n2X1;0K9B(ldhne9b@z<Dsp{;)5!&B8j8)v!o)?-2m#L3^y8@O>fH{FT!T%j8g4kjFuAT3&zmTghWdRSC%h5S~jIN>k6l1*Zkd^g9Cgqa9%3Gk?JDpA9ZuGphmy&)!YMN)YSUhw>i-$heSOnkR?h;Wx=3()bLU?8Nq&^lJzV>L=;ps`3@2)6IITPnJ4|UNn`c#puv_uo&w{?a@IDbAtLzmT}_1Sb^0*i$`;o~Ma$zuXE{miO$7<OubO*6tV*k^~pY4X^)!_3olVAh*-t0&A{BC$*Rai@*DW52r{S3=JHb$mcqAz@c30jzeIzxZiU4Hu_ygQX$M!O`2bY;#t)Wtqdt0&?dojzq|sAoC=zZp~9K$LVpj772{)_L!Hk{eneW*GsPJlrkK!FZCNUE8{=9EmR+FXi_WKHc#Jd!n}$cp`Q8eC|m$TJLF75vjTmI#u{|=)`*$um8C}mmyQ)bXJ<pTRMoaRuF^7v3wPjQ@b%O}1+UfWu&Ys~yI2MEk7t0I5!*e~<*Q(Qw6O68-*eVZjk@*d#H-Bd!BD^?MJJ*eR7YI_{|dRtaNZTcZbbZ_fJ8~i9`zUSDg2{Jp#C|f=Akqvge(ot0Ha}h5I=8g+ad!LVFat)g}4~FQ$XHMsQjex#~{YY(=ZY)=-~TzN(enu8d8bg-tvbv(bg!&>P}W;Lw!T=dhRC~?A3PTr}7s8FUnM=aUM?)1u6CoM$XH)Zon0kTDWORH)-DHFe$-DvS{_3eK(cRE1K>ipmzNQp-K3@$jARiB9#K-4d$s8kqi*ni~s{;!X9(E)%lgvn$++Loku=!Jbrgr_W>4o&hwDNjhX2IQDw8@CHcw~C=|^P+BJ{5W7@WJ07rLb`MF-KP^CJYsDv-i5Zj(r^sL`g?Jfe5zy?vQjBJ~#j95ia9Eqy&QWdbi+5M3ibVfB_O632)fAj&}^XqfIZ~>X80?I&wo5lBhq%|k*N%sC?HcKj2!C9sny=RvLXNMq9=}_kmeDhD3(c?|32C{Eu)UcfNE@`zn)r!b1*TSuo6x^4C<Ebp(#aIS3Q8^BukZ*!|DmxF*0(pTrlwY1zdVN(XW1UaQJnKZ%c2c?J#zo~hPm3vc&s16bh=i^QS2|}+jQ?to`o~$De4Kj4^LzgFR7)sRcPOWsU}UoAnaHaA4q4(6;qd^2H@3gC>h>|d6+8j~h>2Xi$}gJ)b)@W;&DA;#_@vN(_z+7*)-fz#YU`s_u%8|tz!@ZseFvNXkQgAEF@PtQyVW*h0L8yK)FIJvhu0w9Qk>zC2O)_)?l*5yN=ZaZPuUMiX}D`2GUgN9=i7nPFW4b6%IkY=NkYVuG>s_?EqD(los5IZ=ncjop?$j6h~d8QC;bR<Ru=3t^cG9i?WhEvBYhgE=_Zx&dM|l+9H1D#C{NzZTrcczprMq5CTum9I_?0bhGR%#pRVyq;H<&UIPd4M=15&Gzs%ceOf;t(t{+Dj$jyBRYVIX2?tX`>J~T4Gk}#U3YuZ%}oA!@g4%KI<Sq2Skn?Bc2EToI&)+h;Q9VPSwOW}gImk>*>$qIIs!rWEDToRNxkYf_E9e23VTR9Je2)F(+ox;qx6}4UMOH{phd>(!jRRbgQMz0RCW>0|>$1w5qiO~mVBOL#^qb@dd;k3Jpp7o6Hp`OPO_^Ih}49G_CJZnlBczqEPW%a~Ey+JDMJJTzvKvO=^(g}2Hzm+23WI7wZw*QyI@#4o7wF5V!()IgmE^|~fb)`4HEDI%3wj0{>vCELU*kUptHJfM7ZJVD;=-z{F+(7+vh@FBum~*>K8|@z))9OxRAuGP>mXvLr(3N!9Zsu3<!d(u-ZJ-`6N7khE6y_kXA6Mm=E$XmSw-x1Wj91W+d^9tgs~nwWYJ8qfQSpxqHMR97GAuBNHlITH`Dkrp^Mm(yUjh?_q*wl1;<%f(d0BGe$ywbIUQiNe%|f?b00)bG=b+ick<E<nxor=?>)GD&2JkDU?aC{Pyh)ftnTn{#fraP=PAfJDK*97#?}%35FO`^BMDuwR3lCFh2bxl7-j_G`7#iDu@h6K^h`CT1G9x4O5&OW1%IJ<rP;W>xNn|w5jO@F+`|hR1yMduW7briTycIbU8>+>C_Y9duAvW_A)IxGG>?ok%6EqwX7BKoPKpm0zj~t5Ne^xLrm@j(&6AaE)-Sb^`e!`1wy=Z_eE_*0s-i>yIfPKSu4Ks2461!@FpIz|u2@Fq-*yWSOPWj+ceCh3J{b@TAfFal<w2y5`(v+EXhUkn0*4o+<Z3Q$Ib-T@Q4!wCZpLjdS<TVpZVif;vM;{xlSoVcZ<4{u1le>B9VXGv+1v=#^5)q+8*ha&9#!=3t)k-C+mx4l@h_EAJpmyv^p`~u^#Zg(8VyjgwfcPESi98!^ypvdj0oN|((J_(34CI9RI>fmS;gDlT+eHgwLhY@g!%m`d!kbW#6d9&G%_0Zv4ogqE5FPlS5u(v4hQ%w~a@Y?}iMd#x3HMeu<rL*1K5T6p3+7;YEFDcrY>I;Z4C>4RAxVs-{fn~HX!7G^T%TBmH_BsOK@^N4<><DK^f4iHn7QI~1VpnJ_jqY+d{G}#tjaWp?BS+D>s2)l|9Cd%a5R~b){Vm~1U???@+@hHD7VB08IMCt76e$FKWTAbIE2BVY>Lwu=tQwh;9gHePt=hNV4*R_$c(YGZ%4dD(^IGKL-Qg4vRz2bkVIsP)!|;5KHOu9XwzebOslmEs{k50I@X<dwnm+VBZNA_AXp+<Cqm!$$0Eo!7e>fi!ii^uhM^eWG0Px?9kz{Z`YQH}-dxkTOqMRo!UFCMVMN?k(aSr-dGio0bd(|ExPZo~Ngfdy=QhWN=qThI`6*G56_6Lk;$Qx6F#hCTzus_uGX#!{l1GftwK!|JB<84e8$&^j#X3p_ZE<Y|OZiabGPpPvC1RFa#G#&+?%su3(@kDKpGaI~O4aeN_SpUn=TnlnV#BAy$%|3+?jCGnO)skAGBl&$i{Z_xfc6>=ZTU%l@vR-#^kg&sJzvslZILs|l5%E0CO+QKNbJLc>5jLvf9Up$47LCy71Ucb%0^Y7Zq*K~;W6Uu$zZUR(~my9;6g4M&<l8axeea#X@1*a#A)ff!j-f?mS$b&(@qXpAjWeXtV<Kd@zO?AQD(9UxUI6aR#(HcGB#gysK{!|pn>*)_YCS@M5Ei5!Ujo$fRw|=^5BiX$d}>d$d~2MrEFuN&Ksjgu{bKtAG5v^yU|#`Bz^s|9j6g}nXw8=wH=&RlLv+*Bj4R+(H+ojIW{1m$dAl+%yxSl$IHKmkxNZwUQJ<(ZD^(^n)FEhKT?jHcl3HRUkPC7Krx{_j;G7}Ee??s(c<S>Vc_B^P-lwaF!c>%q|~Ap!P%&14s3b|&_ac-<Q+7c4j`xm&71ZZNx>zYWM!7cGI68zYJMH=FBTjAaP-bkNaIYoC0$_gXvCHRuZawA$@@T!>+q{ifT)oRKGrb0_zVY0g9&68XH<d@`kE7mUk=y;>PTFMA7*`6;~M5edf!sE86_K??wmiof<)Y)l?ppXO2zOzU@>Se(1(gR9^@)x$TkS}SDl~-T^S<gBhg5-a0X=OCi>v+rp5WL{(~<ff!HwZ2xQ^Ha3i<+(m6&GlFAm@NMnSC`&wcObDzexVKv$R5j%uKsNEi*`Lh(idYw<-z{8MZcpit5X<9$VGJl1QDx&PtBaS(l;9-}wJ;}veb#olD#JF8ICMB-0>Wp%NsIOL)ry4Y_z^RbM0rdr<5r<PtB_#{;DB%MhwkH@_P@*}`{GO@6qfrnD5+WF++1c3uAfn85N6O2GKB8VIgwqdoE5~9hWSx3cxYOF~!y`1tc8Fm~OShDra33Z6Bb9DdN=L=M<3_<=XN+A6yLyHqnET?UImzLrp!bUlw!#p=d<+Rn^{E5U3!xnOT1cm6$H*rPN%9poe6fXoIL&`pv+Z&M4IPaXMB@VqpDqTDGa{t8TSxDsZd3y;s<Vm|m)cMo2{`ebP0|F|D{2@ibgT1^UHy_vkTGeU+iI0E;Dl!y@VV7~&Q4?S^)~zGl!KrJn=Z)AJFixPt%|KjH8TE=Pq5Iu`F}Kcr^_Yn2FbZX@dm86hk?7S#1lQK5@SedDULa?Y*spp%eG(iDTVm~v4_}U&hyn>T_@b~<x?pXtXaBgM~>Ah<QJubVHOE9T&hJ-m;0t2|4lfDdKLvpn#2Tum+3w)b{KmV#$Ofrq~U7f4yDOk_DNTs{i%I1=j5)DTtFRZx))X~uyr9w>MynPT6krq(%bcn1uL_>0T=7*9vEtlR6;|_3xfcQgEOA3^(9Veycal0b=|~Ckl>kq#D)(jJ`Dz{;tL`)EG#GxId}4!Vh9b2HsQLkLF{%uKiDXy6dkx{EHNOx9&l4sH`IB0Npt{v*HR!H%H-QDlsmLXyt&&(f?uNDqZtGaW+Uf-!xqZy%5=?v0FmW?24{2W;3870a-HiW&=L5aAp!4{86%)oNKiw+Y7d5B88479ZuLi)+b#TvQV27koE9)EWD^Auo93XP%j|`jif%^vQ4J_{1e!GRSv9B6#0v)8Eko7HOK?x&%9p>p>$o@V^f!4r#|FCXS-;u_4(LW+TIOrJ$Ni0eh+69G$B-PxFS0*8&M@hq)86hxZL09(EpAlroGx4Mc7bj=2m@UQNv#1q=qKem3!t;tX69x)AX&59@KwrTDEMgRk|*x}f36%V&8se8+05fkoS43`-vGyhQY@$SzkC-KE7J`3s2qQY2$wZV<8%Y{#~^zvFsNOowMn|J%QF;-AiITr%nE)$`-uAB%5?XsohYI!uO7l}J7#%r?~r<H5?8J{bds;q_+T-i4oMJD*$F!$XWti_e#IV<t-Ko>N*i5BxNdT{fIR_lUX{9)b&O>`s_5Iw>T<;-2q%VUsp#0%MYun}$6ys@Z=3vzJ1=sV(d25yV+>^A&fC?M1R5IC@m37^h{gw(G&7f5<r!Z?3OW~1)Gfor5^^7`>6o~9dH*H9-<v7<5*KfJs!y}K6pZO<&(Z|!A^;1VQ=$Fh!Y(m>>8AITyNrKHV&r9cM4(#r$?nTNvpFn1`EMjR#7r+j3-Gy<25_G#^N@7V{$~LpEL#Sj@3o4JU<s#*)iq65q_WW*%AO`^H++T(fA)~v=ly$>Lv&Dfm5N8lB0pRbq##W#xbp&=!niJfE<PQ5fOoP=L}aU!>iinTOuNYZyJrmY!JaeZo0@kId^<+MLuVSZSSQ@$yWyXXV(9p@#MBbhBmajSFTFC9g2m1v0Yq_`2sYEWsV5{Nb(+MUK`Du<>BF>2cj^!C*lg3MgRrl(?ZQ|%o^}y14nD@s|F+Z)MXEXh$4Ut3bme*qAg?8$u$rvudjMw$E^s?f57r)eUb%@pGmZ=k<VdI^d@UqpYobcckYQ=InNY0B7Bg^}ZmeW|iYb?9K@a~^d299mL+Gi8gHsY-yU}+F(_Gc!S#veK8q)M@%aZgx-)QxYpA%ybqli%w2j|bSs|`f9(6}0Nw+ILXww2bRW_7IyLZGcai1iP`>LC}PpkFAn2>4Y_PQRxb<>6SSm6+BUEz^o>USjE@iZ>$ozjzieL1UWoZf{m-AWW9E(TUl+$MMsk(#U>?frIIBjh<s-Kf<s<$+52EjrvquM3{$~fDhHeD;E(Jm(*&@BiS?MUt87?JximW+eWt(=Cy<x6SZM7Rozuozyxd2L;TRys$;h$r?YM$s@19;bt{<`6o8yd4gKKuccqK46%`(m=)}faIRIO%DSY+use^&QXbFc-N@@b+1q30D2wk8)Aa}L`*wCj(f8+Ie-O)GqV1~)2@UMMwAsnDM8GzUa6*xmQ*vuSv#x7)O9iwTIN=Q%5t}Dm7HCx2DlYN-tmWQ<sfQ1`jN@{>s>G{Y(RE!2Gn_WQ}+poVL_0vzWam>BBKosQX$%lZ~yA#8%R?m;V8;~d0@wYBe>kmlM48?WI7p%a=i0Mye7cyucu*z)4$s=}N0OI+mxXbs^&S0Eu_#|Cw261~YB|dU^&$8sX{p$>w>>H9JGUB&jD%9~RbDSMdW8?o#x`mM};gux)j{Czop4DdF4Y)l-e6e0i%UctNxRZuzY^4g!w@pc7nNiwS=eaf)W(YpOF5JNgC}A6W2M+HvaRa1;cnPvwqJk{BBwj%AG^c=)PqV$4x-0oQXLp%(cC7!b;pq?Ql;%3$7EJLV@>1}BG8Z?dVA2=Pyv@K?N)L5r4taJyL%cTV$hA{j9>`G$vsgV>Bvja_3hY&+^B)n3(&Q_?6~#>dQ1caP;*M$CqUhG)020Xf|GIY2RWUcs@~Zd`6RlcC;)eB?jDWVGgW~C;liui?JWQd|bcr`TqHka~awI$^*_e1}xH0|@bVsU0ikD)hNZ>5<uVZz>c=b}PaUr~vEZdPQL(v1b4Z?mU$jY1avk$uB_D7ruC%?JcL#T1LGdO2Z6fko-xNpzMSF#h^an}mOGTKdK*7Yrkh0|(vVaU;E94Z}#o|`O;HgBvT4Abh0undSj@&?jDb)_-oOW*9Lwj6?S8R+)q@l+JIc$_S@sF8@2MMs)~7D;vIebA74Ou3xN+j^X|U#7ns^pYm;R11%g&Y%!YOt4UXo`Z9-46Hvp>@}`I*_(keF3aLrS{KB2vUduFzhxV2CV!|=tAUkOF=vWxCUe)2a9CDfqvABKR0MgEY*at=R=P}o0c7lkt;Pa@2&$`nk#2wJ7R$jcdNg02bHRpEtQ`s)VMhrxI3!7fyBo<u^Zek;oij6wOPj22T8lJv``*e{**fg)j~GNq-7TGJ=T*hQrqS(LX&scx_t-A&Dfi9Xhk4OiCO<g6n|*-{Ohh_c)5f`x_9)!{ztOi^&hCI%-#owfcxqI~{!QQEfd9l|BAV9`%>kU@0B)aCPeN0~8U?o6bIPnbSg{-hgQM%MsafFEEd5ieIc06+QeF>Sn>_EnpFqTHo{!b3WbfnU6ONz7w#vPD{HjaM-V9vfbl(VSOeTRGs8B@uu+yv5CY-1stw74VUz<>k0|Yn>P8hxgEr*Z|3{n)9e!M-|&p9SVwUB>f6L_+lUT!xz2PIDU-lu%DRyiBN4y#`=N#JI`u*hqZr7of8X+rjPit7F?pUM75&D=*ZI}8>f5e+}Y)W`tbnlSyR;Xt5u|D3ay&BD0vPjURr6fp4tcqK+<sFo|Ze;1!NF9z|xO7;D-jR}lurJ@DW7d)7c*Qs9xAa@d}=SpHmMK5-t4Xz*(u(!GMdS4si@?ki5=t{3ikq2{x5?6DC0U!J&Pt7A{xS?ksI(J04EZo-b=qSXM#EJxb-S+fg75PEZssT~bky_CXwguMQsATfPYx-+F6JYXvxq1#=*YyRkzBH8LN@wE%J^ci@`%IrI##C{vqwKbuwRM%A34CmgWlm^9@i|mJ=%aUghyi+|3v9wC11r0u`3Qv~rPTF*2-pHANqw_bb?sFcKARPOdT$NSGay-7VR#kzJMojjJ3V1(KDo_W$rlDZ3w_^JdL^)mIMNIl<vZ1elsRYXQ7>&9n%(<AAAYit>>{*NOpWnu`bm!lGHw#{=nGQUNJHTJAtW+DpJlShEKA57T8eNKra;{6kp(`gYh0z_D@;6&Z+T3*1q~KZ#RqhC#~DkcCsY#yT{o63rNFjY?JqL=3hRzA-Y!e9&MuUT#QjpqH&NkJYi$%7)3t?c-MPr(CVyx`+(u7ZgV>an?J8*fI#S_gtD}#{`b%IS453A_P*;k~s}rZEa^PB}CS}`vgz<?p)as;)*3TsvoxAtq3AQ$1MdmB2feo7Gi3hKy$l{#Fkk7$j39HX9Fux9e_fAp~D+j~Lh%@>%czG<Ae`ytuC6W_b%_{kw%Jm=^SVbbxXGF@5G~<52ko^v5sEB}IG&%By@?_3>`W+_+306*R`=h%6P-4|S>2fOdNl^)U09p4?_8Py_C3+%<k$&eiQzL4Cr-Fkv#Mm4}@_c2g-_7Eljzk9Zzg0>CZNQ+|ebFjs<~syY3yHaK7tFzgGZWa1s&b3P{+(Ab5Wy@4n2m>iR|g}(OI>qxffbCBtfVtj{Z;c2SR4}#M1{9L%ZPYVB_u__zZe8Q!;6qsW&!|&IV^Gfs*!9=CTJvwP0(gyoP~PyPF~P%BKVT_c2vQOjLQ&B4MUbgF3#ywtXxM6+^!8!ro6||xwWE7UuTt~JzXKV9Ia{%GE)QGyaeC{80IkGA+C87ba+|31L>kY58Hb;at7aGxytB_;9l?n^iN5#sFfG)@5eTx?_kUyT@!m=Y^8%CCnpD_o{{N;HhV=f{}Re*nT&w7EgI{7YpnO-cXXR&VTjJaIpQ9atPP7`SDcu=5%FtHPs6<Fk*Rlja0%cCJy65I<i=2i6uXsEZ*dAI0VpCHeZ_h`vp;I`78^p)%Z!1DJZxBJUF`kA3UYS=^sJ&SiTu`d<!blNWpBDFwEE0bYpPE`XjnP3d<L?m)voAlcfVQ0W@8tP?rV&W6t?5Mwu*YNWavBmf$4VM=lgC!ysObZ>&rhBa9CjSz5&*7l!pGg0n^!It;L(}2NUuSYSQ`4WT$hl!7PJlZ%9(?GBr+k$&{^Mu^Hb6<*f?uWXdKffH97v$4HVy;p4?~VEY=9bbUo~JVFLV@0c|Sn)qJDHDooECHX{=Q7mb#9iMy%8P?qJP}y$t<Ksr}E4}<R+>@6)Yqrxs|CRVCO&8gX@Gi4%&`@@dCg0o^nSVYBg!~l|6ci^l2p;QI?CZVsN_|C~rt|uRCxpa;+1C1v$-Ev_mb3whyhVrWV9`>;x#WprAV=FakN_=Zvwn+6NE~pr2jB4C3{j_pL@D4G|KefNtH;1v;&uh3&K7v{T?TL4SY98us!vxFgk~@8wPfIcAohRV^Qdrf&8~GiEe}kyPY7tlPfq9wrsoA4g}q<7kblGC3dsyHh%u;hsrV9~uXBQbo77CO8fXA_-mw|mu{EHXwY=~Q0=K;@ZOs4zn^_Azo{1C=bT`F-J~j`hXNa~yFF!;WNTNs;FsCkhAr%@yJZ=m`^%{HKEwKWk?dqrX;7c7Kc<#+3h(~xX$H|wG5)9#Q|4@~1b1`hvxH>{8s*iR~wD?aR`&~d3!45K#&ds$+2*kaoRMpX);AFhSu)k8&A;4RuQi{$P8{T7mNBLscEv;fHx_C9t>(8{QTv;WE82d=rz_iFKWhdBObqPR#{Gn_D@=bo>f8e!r1;AUghT*=n64=TNz|5(%wWOJw$k2^vt4t~Iob$NW69~x8=Zk1XByfkdujMoC@^{%<cfW;lxEKF!FFADEZkOXnUF56sX}ah+OqS*m)aJOf1>=_8(&)@QF2^lRgeRV+bSZUjweZB&9C-)rMhQ_*nTgF%Zc<Fcs~y!ZbB~wI0NJBRfEIHaBwSJYx$PR{Vp{O=_?Sv>`T=0a#nh~?Q(ej|YU&NJQ`@TZ2;F8`$fJsB-EX9`0oQs{vu3$*$l~Mt9cjop6@@4T_z;S8(%@Qh*}+i7Np`J@BWx%niw#GwA@b$_J<AdC9~qqIgdXkJi17ai$HN@tKYfbl^;Y&3mObxpj<V}?+m;hRW@?%eb)m+&fpRhj1Q#*?dw|IbT=Ey~Eca4a)jsHFAY>0h12b+4c3MrVtMmF~SY#_MnY@%VQ}=~CFFqW)m(ChCv)m=v=I+@EI*B67{`Vp`E>xRQ3fAY+z@RVkw@I@%kz5YDl`wzl1roEdZXg0QDI39Th+nM}*5^H;DFLYZGMBBThZ;|EzU$Z$qn4sLr++V<ly<NX-^3KgiU@T3wf46(S)CLV3%LANfRB1Y%s^f90iI=DIu;@AGxD(^jiz(eDCbEk9;eq0n0Ha8D~<h^-B2>J@n{Zc;^-vg0IiWK<T$8<joafmGG@PE8uHF26x+|YG+<SZGQJYZNcPx+=0n*9*s!uvMW^gtU)jdTlmuXVVS%semnt6+?$I#?&10|901AV8VR4~jnyhphNm7}twUDOVte8kIj)?Ge<5jN{q;elu2{S4=jiixr9*eW)UJaXo8~_FFhRwq%0%Kc@nr-N~%$5h|tuQ{I6lIytB*-{^p==~ATZ|coK$6B1zVwMm9UB5gu)(@+`I?oK@)3sQdK;Q`1!hnaCTim#QW&COs{p<88=7Rom6!^Iv<`>O5lZb^^oAlpLx;l<cn+z|9Zd8q_Eq)SB|pTIZpfd?Uv4nVmE*3CINJuL&RhRRdmBYDD<WVuV*^a?(c(IYi)1rb0e1AaOvqP{%<`TI9UC=bq20LS$VuezT;49PDMH9iTsi341%;We6JyqMeW+vlmIaf&4|cFLYZT-=?i!b%QbXQ1Y0Z;5aGgV>L&Yu7SRB(2ISw+kOu!chbp2IticQMS<F26Xf>I;Y7+86T0YcYfYUm8r8f6ZuS_USlNZf`9;5q-1{iwY18U7G`LHz*91H=Wj_8~VoWv@$}q$VF9bnDJQj7<^P%@rtZ37!KDFwY?WG1r6y`vQvjhE4<C90XDZ?T*RcedE3(sSGg!l8%m|4ZcQV=`4nHMfx$(6&v?VUCG%QQc~|u<LAX7^`{@*Ma{2dKpDze*e*k^<90yfTDedBM5Ui+0ZEAs@Kymp*fRAah*P^pv+tY|T&s^87J<GQ21ooMRcrfWfrOcjP^i<bTaYha2gzZnF5D#gt8)A2&!-%;!ou_8@4_IO$w|hw48wSd2#<gdS|Qxzcyje?8wh2pFcO2P4c?BdZ0cQK^Pz*F?t2_LHABY`hMNr({?nV6n-v95EgYy%E3YXv8ofudwEWf7qa}a{seowlQWQBYelb=-gPeI2W-AVSVToi%XnNT<$GZ)fR}P8zKzL(*25S-5#inbsAxy5e+l}llx$rRCU;r&g%;U$ZRA9gUf~GXCV}Nwo0d~rq&`^NWp2S!)bcX}xfr96(&BoqjsXP@-y$1=2&Ce{PXD-}8G_{i-yGpG#&dtnIc*3nYjrxs`D!xJW6j73VNmDV3EX>=39?1<~o!ecE(>2E=BRb>viSkOPSA5@&|CwH8qv|BSB-M6ADCWXGk5}>uK5Og>LGaK=sI+^*wxEh<tka<Tv7d(0R{qjNJ4@T-iUR0!!nCY#<C|s|x_mcf&`ogoP+ro|W+RfUTxbbHWDjM$np+ua%1r1t(}EO-1UTbQWcw1mAd7?4FPMWn#*E>YVwT;eO4M@!LsCxF7m5|cekd#nkF=OcRqcOCnSo-@RG66k)t(i;fL9C*+t*g>XuzV)qp!vI#OdtZ89VM~?~g*W5gN2-P?Vn7A`{=&ee~q5N2V#<nTgcT)EVGpj#!6#20NzPNSRt37mFNA7b&7yj<ubtQMTM1cWq7eCE2eKMx>5z^-BiO-M8jLZvv}T{V~)OknguzHi#7?{9q~BTOUmS4Zkp`c(aRN*k25Trk9myH8|l@axSNA20+iDAk<z^3;sNmCpR`@57)X7RemX;Nv8mR^cChx4Yq{MZ^pkbt-B5bHr^lqPzDop$U?LFaaEniL=8>Ys`O@(?j)QeP~+NY4U8&v?$Ic3DDfO;>T_pAO<UG@?!e}-(GjB5;I$%QJqndiZE9z5kO(F_l}<CRq?K56Zps)%)RMKRhn0>S@Y@}c>W}76FHl7i>SAPf*7(?Y1NsdpJGVOCi>`^hJI5uQdf*yzhUxp|r=vq}6{J{Nd!_n(;1lBNtDbw<J)us*Up}j^dWJn#xR2nLlqdCJ?&6G_sAPKPZ$x@mHh+H_g&#g-94CI|9})eeA1F<bTh8{x%*SywP<mI7q1L59z=rV<oTE{pzZSqo(h=mp+ZgE8j8U5=L%N63fpHeifP^HkN{rE&xr#?*giI@(jOA<Uim2WGw}{AXXdQBW4YS2mRhkJpy(I^01vBBqOVXx3W$gF$y0!{do>e!EqEfKPMD+6I7}dwIw5D7znBuajlutz|-tAi>MJ-V7^`$LFat?HbW`;lOKquViF#GV3Rjdvo#Hx@LORi-?FGB<vCl71+|J|U9O13n(=@>c>jQA4cyk?x%ew_!%b6H3gd_m(XfLT%gi?Nj}ZO}X=ez1M<k^t!ZznF=OLA-mUdR-#2=VKszMbH%qpncHHhUC`*E1KYEdrw_!T(bg_+2b0R=vzmHe(m7x)h`*nL@wz%<t)<*GE9Q?QJjKqw)J@rd45Qc;oq9Xetu04o)>uuse9s4v_Gj8%q7gPqw$k*MCL9qu^rk!fZa+kMqlmvo%cO3X(*FpiX)dTlzi=@db(%=-@U~WuE0cS#ZvxsZV(1Or|?6h&_jhe{(ZuH({Mq4t51-ln<+OxU12Rq$NFB{Nw$JWQo^ecD!IiNfOXH^jc~X$KvnA8j|zEfqK_0Cwq1dRVs9~X0{D-@!EkIiSSdX2($q@lLu;|oA>AzE81F#H9}mbg?7PT)mL-tv1qGtJ$Qzt~VSA=A&<&iBC#xV_n<a-s!!Jt$|3lpan*2|`hh-7roeHll1ghGCl@f=uNLDL+12DyK9<Q9aoTSUfjlxZTs_UO@bO$-r2i}f?LG<hE02!%?5&WyzZCqPZ&5|o`MaoCEVnxLtaR{I|@>>fs>@48{R~&$yPpw4Giu^FK8zdGC4l_M3{YN@r1i+(YY={NEaBw=<8DyFxmD3xc!Geti3k>a5B|zj8&m~VGD<f`8?loADw~<Cc;Cu>56=UxhGpc{=zJvMDN4PaW7x^Ac8l1E}9S-glP8@|R4mErBg^09C>~$*+pGc|Eu;)eV7npJ}A$qOthS@@{f=afe(*;bC1a9EzXMgPqv|CGo$ftAZPuz_CQJG7&f(o9gP#<dz>!82<<p$SGAf6O5wTv2B`zNd>;Y-g;V_AHfB}Y=qmn-aofUQsLw%n2WU-wC6*XaA%_jo)**4)<uF!xC_Np_2)hz{UOYiU;BMDS5rh7Pnvd1KQdXDgndTJ<D~%A-4TYUYS~vDjdzu0Tl0#K6Gsl)EP6a=8$EzNosMkfjVV08Qkm%qR526-d{w>#-0xwkLOPG+Sdp{Y}Xgs-kh(;=TWnI!Qt~(aX<t2TQC7Ch|D69{;a+DQfSwPld5|EdBrrL--3P5U;oa09CG!7Y9OY*gzPZK4if>w73^yODlIW<c8P=egOa|s$d4N0J#9P0IkX9Y-}{#Go`oCKHy&q$+QSYM>%kMv&k6^#x6gg11FDt%kXEoErw0pYbcZpZn3qytj>RK&fpg8=*Zil04uYs)&KzP9``=^UfxC$KHf({Q~xWXZDePH;Ot7Dt@>=ABGtM!X}euc4oYEea))qIsHVefq+*=#QSDXP=7iF;k@gh*F~?Y8gnXmOLD6ppHIgWY({dpi$Sx;^9^cf_X}>MC?CII(9?2_p8jzOF*<kOgQQ1<vD1y9@hdhPdAu8AXSigp1tA+NV&D&6Fu~_P3u|(*4UQ5qC#03-nWs5mtS<RW{aOE_7ePIcsL%%%b71TpxD<mSQiizoR?)MA#1wx#`;A|rEFd~sm@*Y)%J=Q!bLCHnjM_3~?Qv2wnAQ6jeuL%cjoOZLBurMs^Gpx*VEX!)qO_c0n#;$Ak!2yi*_P5c)(ph@4tt>0fUJ;pVfLMA=Tk<U4bwOv#h4~ZLlR9<rMK8&>{)S=Ajp2FXa;hTen&hWs1KK-Xz*&p5QmIs!jgy_(GK{Zq^_6Z%OZm8AD4e+JZm6p1EipzSiM&xwpD=A5`byMNNV(Rc6ir-%);&WO&JL?}$dyxN#gSMi^vLuK<M}qiJn$SonY5^#BUEckZ_F77=6f7nqFa*9_)z=+Msbk>b0Q!OM?5bBf2W-8=?GDuuFFEQ5A;x)3b#ETw+DIL765Wf&H|E(3F*~rI5@IF-PD@8*b7$+FF)gfaG#RFU>gaWN>qi;%@}0!c={vfwOFpLHWPvgGq+4;v%xTEpGM$<J_A)xrKrw!=PFn3NFz7@XGBVq>vp4wnp%r8s*o~hE;?-Nf-nrbpw-0ch|}FWRsQ48A2U~yL$9guiJ(6d#*MMY=lLVO-ROII9FLbJr!aE87PdTgSVrgQexFEdrSvhhPq(E!^hxn4)T1zpr>X651dC<7#5l^S0RRHgoSQ3RU75}hE5SwG-MbZR-;HNF_%esV!#>Szi_?B{M!`eb->Yx49DJzWdZI5>Z@zJhZW_Jh@$Rrr%cEu;&mnnn8nfC2kJ-4O85QDe?}G`N?n^<T6_fR(aw)hgjkE2O;{9sEL#zoLS9vV)N@sfMivbFX{ittTKkE;m_MtTSKNEq~9rv-<91bZ{r?$ZTJ(c~G`&o*-kx)qBaAc!oY)FV(?64Wx1ZeDUOeIoPB0;<K!h^}QTNyTL{-EF<AO__p`!)?M@d|uU=9Se>6V4?whm^vn=6c0(#If-h3ZMAN06S%_^(Wvc$#gRc;hEJ{SA-`>(*)b}*i=s*@8D$$bnT*0#pWuh0zerO+M5LI{uE1i%d^P?T>xiRpU44_0Xo<O*;+JKxv*wDM%1dS6r3RMNO4Q|SZizF!ion-PU;b-rz0b#eO)`VXbS@2cm#|hWv-<gJ<h%V&fX?1v>18D@D-)Sd%ceqWle-$vABudmTW=y4F7t_9;U8{8b+!H-5@KHv{9cuPoG(@lj+V6p)(?Q8-?<MsZY8Xa-OKzu)x@k%BZBQCMCfL&lt<#$had6H3yMkQ%BY+iQ0-6CP#p2M;nK+1H#rsHNQ5&W$Wm^{^{K=B7D3w16#a}*V^%*MF^y@c<GCafShn(sUK_cb2uy9rL(?Cp|U{L3Kjo7x+k>m@uPV&vgkwQ$Xy&n^GQ&7)H7{Yt+P<s1qO0I{)lierTi1v=NC_?6x;VwtI{+dmFKJfk13H|hUjzIFk4xLYL8s#vgEW!UX18Y%BeV;>$ikwpCYAsiQgUj4r(66ltr$$$t0m_`jv{I`4TpPg$H<sGUQMX%S*U;r}IBAa|@0;W0wjcNF)=o7=qyM>azC-6Tj!p6`?{#-zy<!MQJd$%eXe^Ai?E()gEFe4?@u;Ad!Ta#n5)1k=tQiFQpi@@j?(Rjybs6w&B<GB4n;0|JGOY_#%I2QO)dE(D5eS&W~LY!{JG9NtIF5#a|zVvQiI8A#%I>4x~gLhlT6DHdLSPAvk~=V^KDrcSq$94*!OH0?AVX_k;c!zx--mCU1Beofvd`slcS0uQ>^fl|R|l)hO*pFs;mF)Do3tC_<4$$F^vvakU=Urc1+Ou<piw_@qJ7c5QzgKFajPe7C<M;)pnW2KJ3{0>*FN2u=|9!8x2R)r?qA|C;uz{Foq$Ti$#iuvIR)7(v<qA$AtD;+0B^QD(-*H2v~E$%s3dNQ)QZkNBbPKPo(_5LKSg8{eiV<Pxs_x0tGuzDY||N}`GOLs}|fQgAlQ4X0ZGNd)=qtGAVnD5z2+Vd$+jW{Ff|pO=X!Zx-nd*kEI6Y+8u#1xJYu_BkImIb0-cP+G$vrwZl-ZFQHR(wg{QwK;?Vvg)xR@w^-&)W=&xF9`JblcM01X&wSr-^r=}0A@hFy7RUBJ8!KNGi<c+zFHlvnf0%+mUhD$`L2>hJt7F9`DBr9MVV+sw7v)4YctfZ0X<VWhNEdhXBf<L(loUvz%l^XjEWdF=6lVL6sKt_TajEw`CI0`iAgEQR-Vj**ouoRuwDOnnIQDEf;d`5s}!7MI>yH%8_;RKfw?B(*3PcogtRf$r|GD4a`chhgLMfI7H+3E_zQc%qmcQceLwb7Hik<;tmV%+^~j%8wk(M(XkE=@&dP-}K1l=EfiQDm3hIEx!5%m1DvQtGwbKwBCd(xNvUORPd+hKWP55X42zAUpSXpladra5uVuun&;Z6=m(U4u;2leIXgS&(1c5tNU0vW_3rch-77=KbQkfUU0blii9eRTTqPu3P<GG8d8Fg!oyYt9@RwSw<C>feDDMvx2ZIKPN+Mugyv(Ge=1CZuTIj}=wCSw{e*ExH-CbIld!!8H_~YnJm8R!zTX8AtGrikwoX5FvQUu@8pn3w*gHSez6V%NF&uZJYBDKc7K>Kc7>^0(Yxnn|d&3LB}O72QRV3U&MuclH+)f3tB+|YAV55rMRX+hWA4NS`bu%`&jxneNO)4_{kMK*h!E_0thS*@pmNx7SWmFK_8<=L_@9uOBN-rYq3N=?A^q<f7$sBghmUNQ@e}PhpJs=J3E70T`_$f;w1`})I%y}N-rsK*B<^SNZOKqSSs0+&4j*ioz>~}%vMY7Hr|(6g+Jq7MZAVCjUqzwz8?h;il?i6p`1F@32xT#U3dZ8s-rdZYDZWN+JQ4FE~)GO$)r#&=KW}MBE;#_y~ExnG0-?F>qEp2`8xP;jlJ&F-<t|RIvJep3@g39ezDl49`8w!sH7%N7szS0)M_6Yn@w8BfG`iV#k~yXkr@BQwncKU69#15{5Lx_eeVMB>Fz5uT$hnJ9(SWW6#mI;kH|@$6#dOTHp+s67epDH<*o^^DryYEWB?&bAk@b^Pnu~Q<pe=s%xja-4`|+U;O-|K^dVk*;=>RlQ1N?o(=QO%F+UQq1(Zp1#MJ=6-c-G@$%(6|07`5ll*W4_Ns5xj93-k%nc{QDi`!u<gc?I#Y+#OY)iRk^su_CogD3_>fsPs{T$!xFeP^_g5^@Z|bvxs<c`uq9<eJa87xqhCX8$f4Cz1ZQahUiE_Qschd@95L6~lUXjSsCWCc*j!tQHy8-N<%Y@cM8t1I|C_a6`0g?cok9RWxbzaJGA!vYJWxZp4}br9Z`5;TC5{<=l4?P|`%|)+G@tD0JHB8=_ale}z8?j#E$HyLnKDh%9k0e0qbG>lO7uEWJCxfD+HAEk*4J$fu|ER2ClnK?b!xGWV%?(t$+uizIn@6bmmupn-C=W9SXz^N;0#tNVHWlniLP5unefD>C!nmvVHe$>S7ibdPT|5H2r%`bkb}n%~J>re0Y)RC{l%l7O8h`L{}d@g`PYVevYBTeDA361J|NQLv0mZqJ>bL6u;fxo`CYAHO^g00Fr~>vG6bP|=-^ruu5pd4!Miy^>1shKJGY$ypM?`L)xU^5i;&gtpI$=Kj=Pm0*}W3#^=-GL7T`_voD|QlPtm_jso#<`I6tSbz`o4SlFyT?+3)guI;*x@@iuv}XWUZ!uB_ser7MT7zgojo~>!WFIO5L>or%E|NAGWD_%^<8Wi<56x|P_m|znqSeOwqnii&1ZD4!uG^h&3sQ2TtlF1ce~~!ppzGcQH!3Qf$iH>BdtkeCV(^M3oc5q8*d+B?^wV5^<2jEY?-rQ(XETs8p(XTioSjkxoh@8pgWh)O0V3KBCT?YWR+)i`68Hn8&b%Z%`&wcxt)Q$;dxrc<H2kIHQ#+O9pFuGCIcC#OZzqC8p(t1ZD=$y-(xspLPQlYIY@jj_Tnwd>h2Kww@QW&Vz3hf0utq!OjbAxaUu7dYqQyOjP&Vls{ro3{(_gCKg&14z6=m5!Z{n$r^*pmv&3*-a2)M9h78D+Q@*k2twFx%t_%k2uD}z)?Y|D@<pbY}kOV5dXkOpYp0$Jmhc_YOkuVw3-*u<N191X=z=C)uLlb2`SV*TjyD<V2@vlN~l%v}zhPSZNL>}%od&pI7T3MNi^MJLjUah1XSR0&;mlaUkVf@-+|8V9e6guOq-i<-hBb#A)AS&L)p(Z?cKo4CF9c5r*PN5E*bB{(CxuduY5kXOSg#Og+;^a5;$_117CYphs}u2#G<tbNQ06kTs+vDvpJ(n6r{8_hE$fA$h2Hu1FfL*h~ByUPa^W<EK|+S}d|9{E1$SwI3N=nkUM&GrLgI6m}j4X%aWYgngdiE(&aOPq(4RW@P{$uQ6Ww>!?+HQ(DFC{iH{043MFHXx1vAlB(TFxAQG?e<SZ`KVq;DKwi<V(-l*eyrGGgM_vjP9bcxO|%CZvg~F!OCqf*bGJYGmbVeq57f02`BZ<L55f_d@^M^@9SM*0G6GbIMDKs)e)QpQ4X2z6>8)46T=zH~tbi4Kcd?*FQHR&B>J}Fm<2+`|`+9yUNgb&`wrVGLJ3q~3rShDE>!)dDV@L+E`c{HfS0iJ(L;FdrgV9p$p;JtXV1LyCbF@)fcX$7~6KU8BHN8<WBDAH))#oxwqZ5+ut*AFV)2Z}zQsVyA{-2iUx<_LBtaF31BEF;lJ&l2qMS9`<WawzBf4}ANj25$^IDvtI4cAfv?zI~aJ;4?@We5C7*(g_E)mK?bCz~KbL(K!gu9veFsNtOV?V5M}x&(Lmlf}Yf!Dk}fJC_a++0HaupzHq;_sehtjaFCy4DaODf}5m%OgxboDb-w$F4%Le9%2-5kgg;i=)p7)?;lQX#_g~DHp#;jA};fuxoa4tAaT_&UR6AYmfU)DNhZ5#<Sb-5_9RH6h6wfopg)b*L6cGeqJlmfu4RodGkBjJMZXD&7rqct&|0_16JZDj>M04>y3TevQSD&4wfid&UP)D^<Yd=i%B|5Mr>oG8joX~AEK1q{>==uEP_02e1TsZ4N^mTe>6$Ea*RByD-4~nrJ0xeYKJC;-Qx>XU#~d#VOoa`DaE@1dqPRJ3r<xTvN*LZ8w~ws=#o<fk>ou{RJpCUCH$JZGX)x~`wE9>8-S6lw22i1@DIBzrfiy&$$hBRU8@8x&>+=a36P+PTcJ-a)zGRVbm%i`m*YsxfQ;1GrP^_CBzgZNYVHNf6scu?sj@D@JaQKK8P_VUyG8m*a-7+dN@crH`O5onOz&ZFa`iFu_H)D0lgIGn5F@D_Z!5o)?L-FY;1$-+(V3=9r*qf+Sgi4ZWqMn2mK@J7Kc8Iy4p{p?v<Z?8hK^70OR)N=WbC97EQiY#~s=evKr6Es`#)r5w5%LbX>}8)bP+`AI2X~txk29e<njTYm(z6za5aYhoe-0Aeja&_{lx9euSwjmmctGbRTolVgHjs@1-4?>aP%^W@_~WUD^dt!lT}ckZj9@<8YL^Ptio3vu`pnJ8G4jvN<YVSP$@u)hn@-Yh+j0lV#U+|<zF|7t(7?!wiEyCDP-9q@P#O<fn&JPe$>Y%8X00>4?K0Z|&jM9c6KI@%&}(<%_<p*!0yBe0E0kXA3}Y1{N9=5_O(GCT7wt*|(mUah0@B=<q0m($3P*bi))swFu$AXvegp<<Nc~Pg;D6yq5pu_S(!(x&_OfetEP*O3M@G6YFQugJuOq|JIEYtO99`sZ<heNhB5PIB=A%WgDOSqe$rV!Y#OepNtZ4}EZK{K+ch4jd8>L9g0v3RXNBbv^3V;;oqf#)KoY6s=Ia)()oOiT<@6nS7IySOOzb4y*stLWD;T?c}ktk`QBZN>%ha`M&wR6&0wPqt!CR``!7<&#?xoK6gMk^QiR7jef*uA(x=#Gx;TojsxY5Tt(cfY%wG_GyMfac<){ijim-fO<7{tQiM<0h<v$_2WMOONUpd5BBPnlPqhCN0`P`J&3qZztYyf9e0J^<W;{LjTZ$jpqO?B9pS-2`*9)!!b6jv{d2~YBS6VrlH9UfZd+t>Lk|2bQZQTJVOvk#S0F0pt9$Dki&Rdb}xFhX({rl#P~L$g`aepy9J#9cny*-RBi)&4D}9kx5^Q-d64TWyecxk7TovbQZEGWxJHA7QD=!91nppM>(Gb%XsJjLV4P==uO(rtZt#Gtt!Ol2QCdUgXu9Az80%=z^ig5=VvPcVBeFE(FVJYI+{6V&y5RteEqL`Lr(P39RvTYv)&8<1nM-%b*5Q$H2VecP)nYC^Okds@y_Sp4gmAZN`4=z87$S}Wz~~cS#N3s}wls8f1_alVj=<H|g22VE1-&lP-XGfAKSH!dM+#@HNoVkzg<8AclE`Rr8|K@~=G4g6lpd05(K>x@U*JXn-LR{Wjr5txu_sFs`Zr`d2(^t12CwteKnGUy@a@G;+mIK8K{PtwtVSh(g6*M!3_?u%G_wK+IguXxl!t_5@s=c+%F?qkOcq*)$SBfE0I=>EwY@;|O`#ZuC`JnFHBl_<Xa3`uIc)%M5M6{#<Q2YsOCloEgjKue4;oGDgnb!essBXr@wcWY0XChXppGK$4Jw|3`v^-5G;GWb)u4%WrB-_sqr=NS;|8|_G00k28RDUcC=SICJlhM24VJ$DLZR|o69}s3zMb9ujMj|mWKQGN8gtE47755<q9~s#?m>Kb9*aMtl)8Y*vy_J~yWl6gPN+6rz{**T124}{P-el^lM!*mfX!BhcUIkbQez!AL5eA3QY8nVXH8(+l^zMr3Hl+lzqN^ovC}xjEgIKQ%)0BxL*W|qn9igRf148ds=O_kz=_Y!N+#R9KfB1-2JePIA`^V+f6pD!L1wU!VS~jA`F7M=F4DLHXSqUJ*+v(Qm*ivGXvmFPp0gUMZyw-@f(R4}=Vw?U%nXFN;G&F_53GAOt%6dCroNN3Nr^$p?SQWxM&V81@lEcMPw<n2z=zLe=(+TqrdWq$<++iFH|JJMVa5{IJNYE{;#YT6CpuziIC--8{+kWH(Q>~r?>-5bwkMCi8S^?ue?jly!LkFbyRgH{11A@3(H*EJul!YYI?F$~gKbqj3OuWdbpv#-Ts$7NXrGRdMYH*$2dRSIy0KICuF7{_%_-2NbpWq-A{9y<ddPfjnMk;dR#6cWa|a4cz0{3XITrpqdt`nvcemflSbR+2l*fN?02R$;wEQcZu!+Sa$!2=Tq#S5b96EloTg2vgLf6_6w%wmH(a4@bw6Vud*2A1#!`AMx!dSaRoCU(Wy)wu8O3hH*tjyvCq_6n<;bT~t{!y*CsF;@!D@$1Anx$-D3;DuKNss2+y>6UAIr>9dluiFwpCaJ8@K;-2=QiICagAi$s9`9%_)_eA9YWYh*s5HgWgM@kB*nyX<<y`LgSujZK81ubKD$GJ6ee?jdfH=$UXzt7l)fL6IMpr?Ka8PYnBaKg>ujyySRB%$@yUTsCqlG*Qo1jIKi8nu{nJsSs16+sLyWA$dT`!~({BV+jybfONmjB@N?-Q@It-FhMCBX*rq~V72s!+_VVnCc1jWfv738|kU_V8#g{`!X=;1`M@Kx-W;|)XLk=yB#jJRJ?zcQ>{GUSF%5kaRtfGBJ5QO8Eair4{%9=O{ixkQk#2kKKRf3CY=@0Ki3c78mPozf0=K@0_rfN+~lPr~r(*WaeI;c?h8Db~sgzijSr)VE&XLB<0Duyp|yk@f=WTl$WJRj0NXswOMkC;KjpvOsg7C+Wna4$HjJCTD5n>&4{EHJ5LP>6G(RBWGc@+$x_u+Gc}ydo^S|(~5uaLvBE_%t<Va>z%>&&OWngQ$eYb!K0yuo2Za(+W$gGJ4Ks?9tYV*+@-$>VFdyL-yF`&7p~G{M;jcfPIzy}+qsa(F|Pz|dLjm7H&wb0E!<<w5WimY`>`25`oWnhmlPDau@_6k@d(49;Z9AiG*7shk<k$Ws{-N&@H8F(qVUE7&mjx)!^AyB?m+D52m#3K_UFvevc<YDq`8_|^8{7Edjr>+8$j=hcodKXd=LXb)#tQDW-(En|0heZvdFxfi)OPQ-$^&~Ev#;Zk&8aRVn1lvE-z|mSucC4RkHIqxHLv53=dl2G=?*8A^#RGW)G{Mhqj;=be6)(tNx!;Mpt8Nr2*>@xFru!0?b!vOO`hMcD1dzn^2HoSiS&#JVA~=2r{J8lZ_j7MI{9sP>Q2z0zr;I`wqb)kzz?f<wY?#HihetGIqZeNU}I#>k0uC&{lLw1RPR^{LPWe;w2D`sjtDsKpCXt06n$tG`l!71RXd1#<o7kS|^5Qesx<~TV#E1_GR9z^mFCXI3=-rP-dB-W8L(`9@WdAaWVxPJGh)Lmlf)GlFS$HECZHY!^J6$^>^~|OZuYzb+6cGomM|5GZa&Z)eXdo`JMYj9}ha={!OQ`R27WWvoJD|g<(e8@l1DYk#KWY4HF&+5Ud{{8K1l^;G*+E08lf8WKagCDf(P)ODK&2!7)(km#oHzVG!~BA?K4iAYHDfEbz~)4;(JSyZKAd!T|YBUc1z+#xrR#aJVsaP|&EcE8t$3<q=3}m9_cm=P7k_w6`|euw=E3f(w+a1OTy>r~T!TInjFsB;w|QZ)k_1=y0Nad&CaI_{do8TgUBhilzf9vcLx9M@EBtzP-f-|Ld}bK)E@~ZQW(v2q5xeqi05Iz-`FR3y!50qWDeMSqy9EvGU^Cpzx35l-}R=Lear_9p{Iiz}>q6ZCHsFS>xLuGfyA$`|22vC{dikn8jZcM_)%NH$r_OX_A`{OnLFbxJhba)g64QQxVI!Ms+}J4c_x-BsC|L_TaH1jKs{QIc4c9<295p01Sc_qXX|F!#9_fQ)9azGdZalW#7TFbno;H%F<-9L~8j`(6zRda?AdX9P@H`EaQQBF97hl%|qWks<|WSuVUh0sP8^<KRS7BoPUUvS{wj~9O>nyK|Qqa^wxrn!nd`IrY>COp$2#+CNd8hX~h;A32>A*j~zTcc9zUJ&e*XMq-+4-{FzAg1Obrh(>woWw}M-#ob|_Cr|HsLnrm~@I?=_mRjvvo4zh)|5#s8r?%sK!lxI@Pks0E?+>}Xm9#{1t#omjlioG-9RE0HVu3uu^i^qh?@c;1tqVk2W7`>TaZ<7?gO?s&Z8WF!MP2#)yDswJn0@gg7$+zK_v&ewrp{ANC&Bi!UpC$Q;5>6hxd*+<~Bmk-txA#RsBh#?$8S^t#(*3z+xXeoDz{c=@;DK}-O*`$WTX#KT#m@VoEi(dRbRK{q_d!x-6P`0LcUwt)3()7lIaKY)r;<#Z^f;IU?Jpd+Nj>IIzUtoJc}$EjfllzeX)ibgskQ6|7f3IF8pC=jfSRa7m9RFI;CH+LLtXdf^Oozmqpz#*m)lzbmQ_^?%_76hTp(5%ywa8Deh?_#QV}Sl_MwMC_R<KA51flYeO!7Wv7UDgnPI^ZOZ1Cy)Eu~Dn|d{dFga@nDW7t2eT%V&lDhN8$&QlxrW2F7izcrKR~EnC(S!d(4W_i|Ohlr>*rg2&)>Gy2Kk&)dis0C++>xd)O5B<WK6FPK1fRDu*;FQPYN0JfB{MT$ngi^Py^m~5e;d*sWg|0*yy?1ShzV<`7GPOTEB1sn1wt4l1LohUmY7;S?8GQ;k*1IrmC;tSC{=i5)5K|M&`0UMAwEP$Rv<OALfe}iz_Aao85f*MK8vWjz(|ZJ62Yv{4LRGfDFB}5c8Y8*oVn>-jR*_{&>UoE`H}(33CCkQD}!*wUZuJXdNNY{1=kKxTBF8b@C{UqD(C5W6YZN3mV{n3i<C4y6WDm_-+pq@`eITnXxRe-5+r~Sq?+J~qDKTe7Z9)+gG%;0_^^=i@is<vj1b63zQ_rG7{qGuc|9LT=f&pGN%u)7E$=QuW5S%>^ipb@kTC$9cCq+oh=}&!<l}C@J4M9W<rI~C2wf6N1LB$Clf#+4tdkpZjGn<XJ7qA%3C@s9w$A7N?*iEB(t)T#>jrzouoognT1sDEpyR;tV(T`H24L0fd?Gmt2F_elivMs2*$gX7-N;1{jXzyA@@*%V6U$@U&2{O#Y}!LLr7mK3TB~I$sCc+R5FKuEyhZ_;3XHpIJ7|dpO*9v#j)VjXgmeRn9Mv*M@Jy(t11ydnR|oi%MwN@Vn!-y*@=xOV*hIKo1{NzK+M)F8*@{z+ShX?MYPAvRdKG6#DP>A2MMk;P-bR+%VFsRe*op?(0xJVf1J0Po*z`j+<*lknGvq<bAk8bJaZE5OSkTbWh%(el-!w9Bq6@;0f8#!H%w=nA>h1W0`#r9{e#z1E<(cYMIR}iS7u$IUQxJCjeA%dO*(7u9WMe{fX64)`N^1--K71nPXLit#X7I$K<L9ap3O#Pv>JT>Bu^n9bob2Y3dHe0l7U944y79Jq-(+;{%kQBx$g|7VoWwF1=z>%=<Rr(DnjNo$&P8|s&hkNry6!N_xEopJOX!?EQebzf5x$1+?Mey?7((#b<v(xKC*i*5{@sJ@+VG!q=M5z;C@vZrt-=GhaUdlb?cRFWrUYu1Nv1U^1EaGR2Zu&IT9f8IS;;RhvqSluwBVMu3Lxm@La0PlEi>Yy4D(@t@lnBnhKA~emBA4bBycPyI-V#r=lp<~^OBhmLFB`O3q$fiWI`~AE7HuYG7&qcUK4xARrJX@NV$)jOF0lIcp%%f6@vy0GFW7=aWK}3A9Yzm$xnJ0JJNiQd7C{j&CT2Y(S^8Y^Vt5idt+?1cp==XbN3&NbRFSm-?@AKGW*_HL*0?&_aXnbJpO;TY}~e|#uC~Wn@%PZ&qNj#`d@s{9Xr?0t<+XGhM>#lH}}7_M_%^E8`^(u7~_Nc(%-`6=8sUfS+4sY@q9!H^;t%DPrsjg%l`PWv-J1zJ-OX)-HVX-vy$7XcXUy=ox66=!S~?H$nNi**Y{<Z-x>PrO6Gqa*`vF+F-qqkLv~P(WH=Bq@B44>{hWOGZ=ZAU+1+J){xr%czxyq8*WTLe&p~#_3gbg(_W0nkbGgt-b{BgwGQO@{xh=Nr_}d<HyY<y|2w~KPuw9Az!w9>#-$RZZPs!xy&dvKh?%lxVmOF5w57yA@FhPi$UtI6))-O4>ojXG$i3!>KEIT^4Y$?G9|9LmNjtl2VrZT5aYf^|QLgJZp!gRuP(nOfZWdn50jVE!JeS+3(G!ouBWVm>6NmNL#Ov?|E5zp1ZY^;iALIOzTqw%PCCRl7dpi6UvTooP}5Y5%0U{L|Na&0DDRDd8+RCK^}ki2#)UFM_Fuz)^1Boz-29v>o|%kojVJTMe08_%Y~!8r+{@whfF9#BU{0;ZGk@Zh!K{yQol7!OT|C)45ZQ9+{70MS?=kaXHIw4|rf@g6MQ%^8dcy9$g)XCgJp0~}BX8*mg965B8#QBX{hYYrksB^#pEp;6reyS<JX;H~PW=iGX4!VcQh5C<ZvuEZAt%u%<WIu=D49XV&6xIcZpaAQxLb^z|O|L7!V3s>u+kfme;;%3o^{u1}XaBIKD2%C9*VeiVft<RUapNy7tZ`J)p^^V9?QeU<EILqwfV}(%y(I@=g)5sB%=#7qH5h5d%AxqGR{GXJJuB<vUspwoy4$OtU2=3eN7hAKyUXsl!Hx-Y|senWQ26QuYj?3HMAHDVA$LQaCP_<&=vSjv;2>istx%gmnUmcF*h3yn$inT+e;jZrkI?9#nd_O){lGK3ajo9SvK5T0OaTft@msQ`pguKxA`Ri+L59v&(M(6AbC1_#*2N{BhX-rzZb*@VY=T1rGgfs)&hVb93?rVXfk1PbAb-&l0p-KsrEq&)!_hyC)NdoCYsvvEUBuT?Wx78o(^9M&?RlSPA_bN3y^tLYQg^@<#vUMb!kPh2O(^1uEG$xH^6S2re5e2=_2+aaR1NR!R7J)_-!@NMD0)z>F=>MRCqGDnKf`oEVG>rYJSYR0Wx7ZXp$-NQIMP3T0^>5rZanr{br5SLkM@^LkQM<jn8S&pJ5lmSW{XuRonb}{Xs@|X87y`DY!5P0+zo~-Q;8wjCpNu9Z2xe_eQk99=*o~IK0Ao@%ewrIIny_iXw7`OCP1TGfgHCmWu}ur+gve1yMA%tPp9+gl2E>?iDMwi-Zc{W-6^nWp`BJPF=54Z2Npo{rDj^yXDz<&wEI3seZ>@}HOjVO&8jekdRQy(DG*^uJ%!_s~8ah*hx6SqF3+<wK*V?7guwdR~VXBj5BIaox`VleJTp7+qUm1I$JD2}ljFK1nlk#6WM~^GDLwxY@uiWMD7i0fQ`PT8<op|oOy9B#V#>08%EKy9npV+wY!BVtuOL%+i{RwwY@$X+la0!>7$ty-7{C3+ewJw)d6GrRI*3oN*E>@Wy7_Eg|7*pi%HGU65hASg)$&5k;(13%VEWPD>Yzt$&Afds6<oaSq`1~K#fVRuWkUKi~8pGXg$?tLG_ASGI%{5O>6l42FC3Ucq#*;`xB~gckdL6@Mm)_hyB7I%ijo(Fe?Vy*0*717S=54;)2=wu^z>x8%Q~iif1X6?yl2l<qLc@eqfpmd#5sU2H1~(>w%ab}>KyhY_grp-y9Sn~2Tlt$2PEzb6#f8qq!o<3T0EJm5D7->OiHda->=N7+933{w2sL4Xh*8)Gj&>i)c@AoAHkyl!5tGW1)R_zfGi_Rg29o(*W$(>oGek8V3@|=Km1OtYdR(y$>fYTY<|33P7h48%zy=BFfpkH1K>{E?f}{YQWPlf=iogU^Y2e&`Y~YVyW0^TKnuyxCpHHMF`VXNP$iRdFpq&9@E>g^5&zc~t1`V9sOBEd;njlW3IzeI?I*YNAjIY}U#V*>2wh=K43<IKCVHXQmQ9;7R!~`J%;57JfoL_K;1Pl`}On`vUiG>Lu%-w2UrV)(<$3vqmrwX)*0D-EJ&B$g_Hh`vTqhkXCq?5$t&+OR$b~`B7vB#G7+u1p0Ok1`>o&Z^5QnG&CXKTVBoy(TX?75VWF&Ot*?j}lugADmaxlUS+!G{pA>qsM}5qk~aZby6&A`w%WJLc>VnKO#^Std&>SBw&wB4dD|s=aYp2it&fe^6Qts3L()un7SQz%-=Fk(pRP0GNxAQ4bCeNv{jm1Q1Ne=0l?&m<y7ATrd$xS^-fK2z(&qy1)lAc&<#xItX%sMo22pd1yo`7msUWVPR1L#>0UL!E7oQ9NXdH1GB+=NZ?Va;JGGHK*0tG*1^TlsenEe54_IVa0()TG(Zpmgbxr9PsfO+QsIC?G#5Y@29UvUB%qKXv(b3P<KkQ>XmBnam;UfXXrCBAFrM!KT|QEFEHIK8xhObp%20iXcu``^vzjy<oW<cnu?ixm8dXip(!>dEloP#w4!&&HE<$(P@%uYAGnDRkqptokYiETqJr-K%K@|-efkeql5@RGJlOo@4d#yuZ5oKPO7PC0o@o+BBbX^@qk~&q8k4@`qN6>l{bLw3I2dJBlM5LRLRQ3%jn{>h^Y$u4nXnM(%Xk<8`jtM9W2hRU3k;Ssh8@=r2ufNw>L&@wR8o8Yvl5Fpd8l7pP$wYF?jyZEPDHGdi!L&d%3Mp?qjl69gF+tuQ?=(pw3R4`mqZO*se$Uj~O1WDE2?^UOzD5DDwMa&$7SXJ?4L)#~nN9j_f<(+R7J77P*n}}Bd%CJ28g8pnw<7l9PQMYOCdML6&3tXGNp)Jf0m8^*S!^+F9?#<!!7Nb5RtzvK4kREQX)by^K3btlG2O<_;W|g@8-ENo)99kjx5w>Y^XPQjw#d|<T=rf&>VqK5(a^_s4Pjj89zy-s-aHXgw(&@j`Qut(^v-eQfJEvJ-;?^lQMd^QEsS=6ZkfNq?cHt1ybu2Q*{jE+9*ab02M-=3O=qI)0|%SlG6+)+hw<y%R46R7Ey^Mc=`&YiABFq*u;)*tQ+3XXLR%_?`fn3*ZKnSmZU|e0GAJz^*F@RHL=j0dx|mb-LNPeZ;|XarnXEFSsn3i}l+JW|=~P&PL#>fAD`ox^W6s#bEDjNSS;Y)hrIPtew^L%vHvC%-lxz2zVpB(DyfPBgnmY8mMN_3B6wjp7ilC}lfpnCAuyeVnIV;meJ;{{eqN!MZ*JDj<j!epkI{5Tov!^f)Bd#@`X}X8YD42+8M6ZojlcFA-5f4sORndwSTQ`qqGHK1jc}!`O(khR~)7Yj>)MQb7ModoosS4}l(%mXr^HP~OQ$*)sHe`xiE~hG*s3-%(<e)!gU>uaP!Iex-C8$f&p__@aHYK`YAj_m;g*1BU*4jiJQJOm|4LQf6&uLPLGeevSPZ4H{UOJBs$i>1%O;z+$b-`A-Nlg~}wh+H>FO+pnjo5Svrp&0+*9bbB0RR91lTZK{ASe_`#Nl8xm<3sy=?5f&2oy|EMdUy!Acu$yvWznf5D_2%0ssL30A_rQOO7pqI7I9xu%^oND7=_%;qJOLdwTz;UtD-|{~jU=wQ9D!0!dHgXCzPUU=sp2Lq_8InVKgkY`1X^m}$aSC+|%Y6E5(S4^zl<&nf<?g}ZJn?o;s!Ln{TeSe{AowxJY7f@P(gw}xkr^z>n#fCa=Q{}r$)_(_DmXFNRKxcxx7l9BSMjEu3}N7!0=OKrBcZ}PnGZ~R^G{TdT~3iQmN$l0P(irA(iZ~o)}mY0}})<sE69qjj1DIDFQ*(McZPcx)^zVOGyxZPECgqX2f<*w$s+!x#H^oA;Jy~kJxe*-4P6MqcxMExDccELwR{WGX3&X7=|1tFpqT=5#3K&jdS+7ZvqF=Ys3iw4$@azdnVp01Cq%}4ovUJHi~o^!Rp!G0NY)Q%i7p11|tH$J$-$rY8CIefk(kRa(87&cZ>aQM-0I}NW0Lk1WKSj<fV(+^$MbaSKBkvPGH@G-7W8I(C`<;A6eD!qeF+3lm4eYl9!2ju#qpJP2G5}tQ&iDzgi?^Rf~0}**eY^YA?ehn!?D<snBbzps4w3t$CY{8BiCY3c+5EvyY>ZBa54|lo?$R!<=Nskg{K6y@-^*BKvnUHf5l<(?nBN--l+j8(`l!uYM{Xe{<1}NW*67sLhOoR`HQK5Kn#!$E3;@DZ$6(;Dr+LZb1Dm4=LyNC0HHxU+|khFduh@}}Gder)o`XLO;w-1`4A|aTuw>Y!4z=VSbAH+{!XBzCH`!fsKr`jcnND;he`2b>k4ux6+H4AFgIzl*?JUG9A)YvDXX`}B$lLaviuzP4aY(Y@o8J-B#xc5fDm6$uEFdjd*gr*8gCdaK`YV_?NeG%h4yTN^xrfBF7!~=8%>%gN`DF?pjnf8(84_76LOm53gP66@fW=H8=nNaad+s}9yyhau_5QxN;Rwby{J)&F}P$Q$^z;OId4A=zPeqTK$p}%p7WS`AZLs9^}XRPHw9NB17qETr6AI<<NFzAn8VHwoGEo0Q^=YT!6(>}V~4qpIyTLgT*70VO8zTtgL^dN|07t77p9zJtsfwkPH-EUAE^SR@c7~4(ffL{kU>id#OhWS>911rSK%-OA#Q+}(o_knxz2R+=>AI`(wAYf}ukYrPS-A2v*&WTQG^F66G!4u*x-i5fKR!*xQLpX^RcfB33G-lb*&DJKmB#lCB#^wKFejwu(UL}s&T7~ag?8tlBTw^2BSxmIa8{Y+k7=3_#Uvk-#4<MQbOl*0kIni{dBi%cfN>(Fg(+8+i@YE?m`XH>-%8WOlqm0h2ZFCOW2IE#>J~A_5l}HU+vNE_>dh*0bypo7KZTpsPqqL+1)@P`_f&rgqQu?Gc=9F=1b8_4(dF|QRsIx&2=(~p_gnU1c^9d!>DLr=2>h+W~4zN+l^D#P8f>up9hf{EUBuD4bJWZ9puy^8gv}@^6cliylOKk#*0+ZtK$Z!GyIWB$I0%qYg2R+u1y3wo?lxseX>DNQ8z!7Ag3Am*mNQx5vI+&J{1PMV>inQG&4NdgAJ3xx8(rf)~K5Sh&<IIQsLbx|C5)xuSzI_r`J1~8&uaT2%2CD8F$De&8nsAZ4Gcz`{Fr^AtXz>)sMNR>;`C=2%-iDpkdMQpGC<IfV2E>-o?+@G)om7Z<v?9+0WCU^!+RuSTY!Cizk-77l%Pkf%Y}^IrHLY?yJ?!2na8}S--8P}M8V`#Zd$Zgms;>p{rqdiQ2J&N0(`I=ypBg(<nJZ4agcxP$5?R3GKQ|}AO#BXV30nPeuV|2&OiXY`re+4kl)1GAeb%C?__Keh7?TG);pMI2G>U;G8^CZqx1UF!PtyfWJ~F4UQ_$XEQ8WDYF68%<QQNTh&)S5U_ZJh``{|_{0rUQ=$d9ZEj9N=3L*7AYIEW2tV0`Eh9Fo79Iq1RJ1+yGZp~K!j@A8awfTl*YFv#e=usu#Z69!F2vfW&AfLdrbp&HZsOmQ#$@d|R<h4JlTw=z_mHF8wkuSY8&r=SOaS3b0bx&x2#xo>AnBu)x=)yd-JTW1iVRw-{qzgoq-h1dZcqn-HyyLJ}GxUm_SMq})ynKCK)XsH#S=bkiT@X~Asq_v>;E^Kbvf`QiTHNq{p65YZzYyb{LQNp*`|DqS;Y)CoNS5ZVl7V%j%lrl1%bwP)D^}l*y`XX_Nw42xD@gJL=x!PFyB6w0z@&LbQ4wv9W3ql#GcrOeY*5~RdD7uklm_LM%3h4hE9~Bw%lXq0SM6aBWa#PP4t_#o^QRK3Z%7|%g`iMuazMXM*t5HDS`0Y`uih0IRO(~k*A0_ksqgMOlIYt`zu-^9!wmi|y+1h&aQ*sD`9GWQd>`#Yeo_uYNJc8B1Xk1YcUdgqwt7sA^auBN#MkY>l60ghHH!xc_gHZ4DZ_~!d0u)5gDgk>Ai|(`PrvL@TCQp{8(etD&MYoDP`j34DYxD+ioT2tTG5Jzvd_S!>^_-S@!okt0W9!e~^2&}~ncwQoBBEp-SS_KWUEBk(oeb0|>u~ZBWJB@8LoI!eGr&)E2g`~B8^jz%8{i#G(N>64ikm@nTp(-vD>NcI(bb#t7?hZB&aR68N~o4m+J&?kaqw*KmnQq2;IE+-cdb(`Jlkg+(X$|$TJbI0l4@Y2x;YdX+v5;CK|@254V`1iTP3kcj^-7gxv+0y7l`R-0=nzPv|Je;RfSP&e}Ix+4*PFW-nm$T*7H^z7q;1GrSk423<3^C!qwqfGc8IyIxgbz{VYTr`Qvwv8Fb=<$`W4C4bna5s9H7g$QR2@Eux<IP7#tSJ_vDNN0jJ=i%-koBAxx+Habe`8}$6ODvRlJ>Aem&2m)6t9|7yWFta}&P1kE=C)-#S^^b?G`}5*tGx&}rQ!>XP8(`_PY<=~0#SW#RK<U@3C!ORLZZfG<WBfhyW2z1kW^~_{V0M3B(na!o;~H=<pp}v454~t|+4`Di1rwJ*9DzuaOe)*C@o%>B))E%tVq3X$(}qT0R19CHVxy-WLnba`QerOXGiVlwMJ>eM&G7K|DD<h=mcoBR0Qei*QXf4dl>5oeu;dl=sg$@I(vftc8n7y9&r0eA;af2z^eKB}s3^9s$rW5iM(X*jxn+*saPlP6|ILIC0GHomFBY$b#qebe@CBV&?~M+zXMGz4OqR7G4#Pe_T^fHqg4XU-6+`5A_EjGqOnn=<O7;D5Lm^i{c#}_phfw`jnC+Z~Jqke1O($p0-7jFuoPqn8`i0LwT~5U9g@^wpqdkiIPzguagV7XqgVITJG!qHz&ELU!w3pfZ(W641Kh23%04u7{@VrM-szi@lmltO|d~-fA5gbrZ@aHp5U7m2+CCW{7{Ndb)cRB()(>(u)&MHMIOM{op7KsB}F(8mRb#{X%JwPK7;X^(;5YE~2L&!i!&;;{d)nsaoPgh9Ka2!2LZh(;ab&B4>RrE%Ajt~MfZa6|d<<g-MH$t*eIAvFC=^)+I>R?y>uzvfXXv}#RN5H)Rk6L?*RqR&qMvcwU%hW2_WIudV{^2?DUgsBg|Jw~7;3E}sgU3%7tD1Z^oPmWhio`FJATLQTmSAsU7!&lUDyL(Or9IqY&j+7S{xSJatb7~OQYKT3jw%W&TkfV7W*y&TA}DCcLAcz4XWMRQ4oI5ViWAec5YL=v!q~Rtkv-T>`s8URknK~rB#InN!deP;da<c~eMk&VP3q>P34Cb1*&@#|fqhE>N`Jmp<a1Ur;abK6<gf#HsL-)_)5){Hhp$IhhzJV+eU2q4N^Vs-Lzc&VbwnXC1+ob+RX_eksl+8iKKs=xtf2Q^5mypi&#zVFIfnS*yob~(EzA0|p)~2MDZJjmpqa4tFI*-GJ{<w7dEV`F2XVy&i-b?qDBCLqu|+bH8=At}H$;0T3+moILqfs|j$VCtU?~@wEyn`t2;%q^Ub&;POhL$xMqozd!`F%#nxiK;ltwLYbtNI|-2`x$p@<%xQZ`YuX__7Cqv8<Wh1IE;(Sh!DR#?`Gb4nyFA+vZ&+0hxcGRO>pgp4PcKffDs*hR5^WIQ9l|8QC{>3Ab)B&YtmlqdN~X$*M8vF#`aeE{3#UTvw~=}Sm07Y_J(B4akl3eL6VXkp~HfmMgCohp{~ew3&jINgGf)G`xb5LoMm_EXo4Jq}-WSg;L4t{k0By<^;aC*{Q*y6qL?cDNE-Nu`n0C2ZK(#8YlT8?t@D!n@C&)T3F=+b|^NEjo2@6P8D8YUxYgA=++cTV+%(3*vUJ-N!m|JPqs~%O&FkV|AsVQ1&W0lU7;65MA==c%E>TPs!uvL8Vi4DAo*4d_mAb<{|}B@I2?Oh2WkQ-+bseACyd#zUB>mgBWENFqJ%Gt^MjDVdvz_@B%|zNYPBA!~h!NiSpA@2}$moD!$*==c1WH&F&XD$qUPVcK#44KPcZ{Yc5k$9V74H4{=5l0`dG%&i}@(^F^4N#zd=-U|iUbMV+e|Ql@cgWT6#d3I7)$cME23t42^qH~maOpLC?SliPgB<|asIo3HJG*@&j1Q7tb{D9hCZi4lGe3;gdkZFpand||y{t}gR|xmv{1xQedipMl&wBVwbU3E2Tc`;D~|Bj>LL&bGnT&9nO}8pZ8$9E5WJF55Fa2rXz~m;904Nr?v_4^JguAJ~!F!ypTNAO@}e)%2H}0`Cx9t;+?k(=)tw?Ef(H3I3j4OBZ}KjiOl7%+h5~vLCP}dx{CDs)h=T{WMMsI2Ov!g)R@*qstAL0+|2|4;(pYg;&k_VwA#O`Gz<F250RHPNhTwcmAGZ4c45_UQfLo2TF11Pwr5GC7p1|zF2DU(#vPqmlcqCq*Z_1dHjRIl^5;vU(pI?56ki#T-@!H?J_*T<88rqON12LR}>hkmC#C6B40=4T}kg#9Bbd|B5#BRoxWgWMVAD2lv<-Yl)yMKQ0yEnfhGRLkqW{Nh5v+5kIA&H1c!zTi$meb$lS<j%^I(zM+^v}kF;xUASj2jL(_n4pP<N>?&-5X6UyTJ1i|RX<=Y!IL73EhYMUxkiwffz{-Us|;vw{hxoUR0i{*2~AzO?elKRsmqE)Y)<6h9!fy)YF?#tRo(>-09i=v@s@z-rBcDT8G!b-F+W@(ox-HbXv0`}R<DS+LaPqa9x+MGj~7L;y!LDA3`Z}#>1pcNz&c;Pd!Azl-_hUL%*49WPXXiK$OESw;#bYfJc%e0SmzmSANkO33fQvlFc6E>LSEK2&)05(YNbVr+mF`g|B`c+zOSj>DejQ|mQYs&0#&IjO(NsI?th~nk;|8YjI10hQY`Qy-m3UzRnxO`t5EypecK2!W*U{vaFS515PfDMG-!fcMspj0OQ3++5vKT%6QXXQ0D0XQpXS*Mq52plW)=&x{ChtO9+4@&ASW91@)qiiYy2BbtMiOB*3q)c#ITgPjPjV%doP(tQN5A<f1EzJPM2E0@@yEFfZzMkIm9hiL&$OWL+i*zO-UB$=KuhcIO$4#LHgySTgdL8{{i(povpb@~xd)qw7drVmVN)~ANq3GxLZ5)t*)97Nwsp9ygP<Py7lXqNj=^wVwb$0=MaxBeAApa_DOdk?3Ul=3Oi*lpC$1x?GogkF%qI_|JQhPIaOR&>|j4jHQL@&ydes0M_zwc<E&N2U3y}JE$43~JL;0I5!q~hp^rDAcCN6oCsNqWAM>mD?<ts*B-f&qgR=6ArQHD@LKt{b`jB3`q}JK~w%rkFEY{9bvp(94#viJ{c*5pq-Lt4NfSh7^Wd*sr(O5pF?qSO9S_yzATgoR5i)hId77cwa$g6(6Mkv|3TpUP354y2+3Z%!HM_ezl(Sx3>zn`R0;9wl*^kqreI=K^I&LH^1IfTuiQ+be><^4~$_Biy$yjL*(53jMxD|_^xaB87GgfRUV&-S}8`cQB?wR8a!CD{w}AeB^>)ct&$z3TCUYik+y<%+)UqHE5ifrRI9HvQZl*QySF)ZLAd?!7-XWZhk|-4nkY(>4y%+Gg81O-<aw>t8VqWLOo6@VTR=g!y@lsLAzlB&ki?#y{1jRWWkXp>SGkdr3yu2TkhdG<eo&RNXO1APrTAZTAZ&ZzT0g<XK2&qGj(|+f(UL{52dkc`f`4d6GkEy1KV<9fTWq3e6$hWK#A_=1{^lXNc>*9fHVVCQ+!c>o!NouAZeF=ATmPltBX<O89U2-^K?`FxAf0cYs&DVm(&aRj&zCTKVvixO7O%Gq_V_MxQzSvgpB5me;{wzY{}0D%gE<vjNg8s|=GjZl{9FI}O{MToFWAm9e2byHs1XL9x^JxA%g74pw$%wx*z4-<_ZyO&k$EB`M&tI>K`c@E)tJ2M7#j2&Iu#>G<**b>;DIiBl{rA`%}qY7fugV^_f3;>B-MYi!6izUD7^x~8y|Ywfn|&tc$hV=+Q(KSpY<j2xFYvlt3<(dAmw66V_G4ks1dllB+bOE(;E+F>(>U&O*LfN9B@Fv^w0{10tkou=&uNdxekMP(}HRcX;6kUEj^9TL8PYOBT{sr6K%@M5;CgZwmEsuDm3xsYR>?M)Jg<00d}#ubJ=`wn=>sA9YfQUcz1~)S<c=<O-u288B;dqw>+QF*5g}uYnesRkyN1CvUh)vRE}`P1}Q{<>J<E#l@y=`Qe&*I86yW-W#t%P{h^(jqT>-5ossk=4B?fWjjzfB_Il@9XvjSiELVVqw|wIT5W7chX@@!O^#YrmIbD}EH6}nNU0Dj<&h);Jusccp>P~XO&}>E<ouL)_0Ho&JVr_6FHK^}LADpaE$buy%V?jhSo|Mp9D~wb<2N=;)z*S{-t5nR&t&Q5aYCRd~+lmEC5ayxQ7^5v=7#zwRh!O`A7BIK#$7<i;kH;o1B<X`NRoX`Etwk1Y_JThBPkm+18d)<?Zhka!WHa~DR?0uE%y!q#sRwy1$?YPw>6k7KgM4K`vg|#}C0y!wKSQQ&(Q=Vh*>8m`K1YKkYC-Ir18^Ovlv6btD0JaSpbFlteSDn>-DfwRN(ynTY$FE%e%6To>e0!c)rhkhk=N;5Oc7@Qi+CSd@z`Jfx(Wp>AhSvzoe26i5xA`LO=K-L#Y5I?AxL#NyZ$I|$<0}igG~^NJ3{#sjmFrD!CUJtCRd9PW3KpJ90CfNO*~%nRPj6G7BnK)mp*2>;s`m1Nj_o-JE7l4KIZZE$H+JfR^QzQ2P}wG-2%bQ$sV88PQs=Sg3^(0$TlcYgVShW&eYfXyrzJQ5R?$8Y23x`;ENdyX0u`pGIa<}(dqqnxw2|D^L{zA(Z0U@uR&bCGX=ylLQnYWKaduPF6cpE4%z%9q-NOq2BsFvWjYujH;&E@uW_ghAPXcm<Aqzl;dA(l4rm4r3K13%&u;19j5wcGA-ip^WI6jS?XaxtbOP3UMaO@uAP@e_DS<9)kQqTQ?-(@B0tHL6x-xP3c31QUN@8YssQ=NcP^p!BK!K6xOmrl})i~f0GwgO$Q7ae#Dfudje=c9-kLgC#x9Z_<1cc_;4*WGb?cNVw8sjdc!lBVSoG^ia@uULF!=8C(5;yc^Ee>m`RTLz9x)tRnX|P#d4kOs!X0m-Xj5;tM3Fr6U(g+)&_3+0O!Az?T%&IaLxZ+12S=SLqqs#EjgAh@(jj^Uoh!jMRW=1{>1K30=MVscq;8YH5;3zqIUYQ9?G-Vu*)MNWZsOa<-vtkK@wzXbMt%CC@^cn}*-@lcx;sY{KnuTtUxUv3e#Q4Z(Ju&v<p5}X>^4kCzeA9y07h=uJ&Gk*25}Ir89&;7ILKMV6gz4wW5D{^RCp*e2Ta7i&Y(`ArBeNq?Mhp=KRV71IX(;>v@!34uWi}M(8N*?kuKgh6epWkjFS{5GFY%`FhNRaOil{UnSluDWf1otdo4pMpD%Ec4*xadO6`*($PMU$Fba-QxNnCMl_#UTOawaQi8?>`O3v9w;7b{8XK)@4L8IyZ?u+mgnLlR1Oi=ezn_m_hg=I7GN^aLLFYtX+-0Yit21hXJPQ7p@le+r+Qwi>4QIVN8ibB=ESF1WST%HL{~U$PlI{B*M01Y}%RdcU{6W|2%MhOPSB#y0e)Dy>Si#~Vm7E7j^Ha*%Zy10HeTybGC6X>PR~KXS<QOZlD4P5jEh=JzU(e={rlB#RwTRA+OrO((&(5H?maqJWF8a=&1^wk3yoqbLCV>uGZ(ioFW+`WH$_sr5VsQazmssw>bcMYMS{on&^3n75F`MOv!+dXN808H*o<xHgzf&^ej^S3(HZ%uOiE!sWTgfxr5&ONlU5)4@lAnljX`exfuO&}Y$gt=jL%q;XKd1V{eJq!TEB??_b-PeK>2X=dgfs68~!R!|+PaUdkq8qNXstcJ6+#<ljncl!slwhM~$1UfEviz?FDtzYoD-J+F!;)1l;mvL9ZnnJdX5g-Vj<8|9~r??&k?&1^?AvsLCSBRsEw=MDFJZy)q$xxE7rHBWIE*(Rk#mkOBaY8(fH<+R>Jl$*%5mQPzFa6#z*?HsTQ3av*)g3WdqzlLVC?T)6bxM4N%XC<ZKvm2lCCGb9C-es*^czmh7X_}z)>kw;T9Y`?-Wa$D_gW0OrLwBN?RzC-{sPo_B$)RLQ?*VZP~#OI{o^6NZ)Zu~XhLrMO~X|YlN(IX=Zs%U)tS5sdiEfQ%l~(v)-@P9N@Pr|RQI$rT5Z&LFinO*^zLk*D7X|a@g>;MZ*?w^I=v6~#wSJeH9|?r3uBo2Q<hMAgLYGpP*cGVa0s)d?*QBvv^gFDG-<HqOc)Reg(Jf1cU|a&Z=G^e>E_%hE*x0O_}Xp31mv}UNJs^;hwFODGdea3X{r=wTfTAu^Rj9bOJEjfX5^`6&2BNyg<2x%PX~z+f|?Ng7j%5&Cln=nw{X|Mch)Fo*dr&+TM?gQMgBFx_02U>GRRg*#;E2c*?^%qX^CgKu-ET=mtfFStxb5?MgwnfA|KR}bOBp9)Hi@n{9rkZ0FlM(6ourb5tMT#yBh_jOz>DKK8b-TVHFDdjk`21<#+My0A4_okHtwyqDJMG>ThJv^0Dn3VK)f2*2By&Heg%$=*CPV)qxuJxbhtO>19kUgoS(BkK+)Ib;@!V)VwYk7IT)<z0ym;&J@*{kXw*6Xq&bqca?Zd+_R-UR<%fE6akD~0$pw!10WGm980pL;@**CsNg)QAwJ^oCsbMy<}YSR(Mkvp)29h#HuP|6Qdnh;x=U79;rN~hg^*zTGOeKXX4m;lLlYL6-sCJzqqrwwVem973pZ~FDn^&B%Fu!BSa%&P_*fP6?9fhJSdpl+E+t~O%xx!#`!++jaEo2fQJKj`0z9I#GIa0hd3=}s9^C-;fVY6F%rgX;si+XOSG}7NsWzc;!V};359-|v${0$%lR@Y`Q4rOhKmH>z<sc?4KSlTO*N7oij13OjXu|D0cqaASJ0gkZ0=e3O46esJ5WI8``wqL+1)<DUFuUc(OI{^8W+}otSiX^ujP&}TmIrUN70|$E!q~l*qUz1Y-V>Q9os8av99O%lK^#?vz_5arE<~*G?_q;Mp9y3<G~w2>I*hq(;#$7#9A^m3eNP;s{zE%w=^l2jm7Uw^)C%rP5=s7@c6CTr*+)>P&SZl^Ub5`t{a|P*QVP7rHi=hIJ#nMjT9*9Xp1R_L_!#GOl!fNQ(w*E^q&+Mg4rI57rD1}f_|`}rJ$b~C)~wRk<U~;&7n`Hm+;)fQf(pwG6<>-AFIc#=lFg6@ShPW077?t#bDrx8J4ThuVi1*NL8hv@x?V;79w5LDW`<w>NF*VpNP=Gu8pEaqNfD5eI#Q-p5_00EZxw)vl&Mk+U#?*;$iD6o%lX}|pNdL2`$>Ju{(PwTDmw;KB1V0rh*c_&(N6LiWlHX-dNWy>Q+JQeu!YsdYb}PE5bNC#kK#poek3YtSno;g0Yhb(U(!+^uZ{T2ZzVc#yo$*j_z&Zgyjb97Ca&`tALe(1nGa;@qTfgIBi%)T9YImsNBL8g{Y_1Z%rj}1U`(h?@#UaMa+sbBA*cyY6#+*vGn3kxJKQnq;-9D)IJWqXC#YBAWj7in*}iSfD<=#yLuGC&p+^-H9)$il%bAg<E;n={jIh(f;!au=YMzL#HkC^kd{7KWsgv7ledH?>QS$`!3^kV175l{8+}7rrRpAeK#?@oQOQ%3sIsaX5gtW*R@%??)K^7DUda<2$$0Cbs#uIDV8`oYH&JZhxd)67Y&;$gRS_FxPbbVBg0>C6fW_MlM>J(n6Z`Fu^L9Y*W3)!7fZJ$#+UQNgfJ-R5XoW!fLfa^ICf?-pW<v@7q(YkG+P>{@m!dLK{O^T!)LIag;VO`9no4VF51j@!na?n^dWy;d<19(R!?TRfWM_Wx7?NLdAfyylMDC&|Mmq+hFJsQ(xvpoH2{rI!u$p%Y=u`gmVTIEsSJoF7ACz;nsPbu)U^#An+w!@gl)d>QyqUuH6i*OCrLP?6jMO)Vk`t9x!;-0jLa+ln5jTYzlApt()Fq3{d%F&Te+RwD3Y<F_Y+c5-o&E!GBO`{Y@4}~(EM+KQ$=@g6P_c@KtS(J}SQfm;5#dI8k56W)4(r78(JIJK&k_FSQuQ>(P<&Q2D<qA6fb%w{I3^E&h$bThwlf$TXgO#AHU7Ve;1>7P+O2(SdYfJPxKZsJIX##v7@2cN339*3#i%Q)awG&gI5q=v9hvObPIEa%*zg<X9q+MW8N-4rmyv!)6>f8B)_xr!Bkcmk+Z<563U!OJ6|HTVTG2stJ7L9~BQoWZx35tOP)Q0)SC3vICVkZ!i8WwQZuC0RH`L3cEp2wm(GuROt5E3=YewMs!T*o{kqvCwYag2HN8M<j`bA=zh?Qs?9nRW{Up%iqs{nRIFxp}fsP4V%*NkLskq+Cw2F&Uz2pKjk=H=Cqp!|$^TmQV<7;R<?ZIr_`s0YLkebc@9afc?y`V6#${$S$glQg&^rxNaKdfE{aB`Jif>S+WkHPF*`Aq|^iP#aBX@P|6s%#8Pn>PHp~-%`-!mxstfXG`T`uqO7FAB+FX2Lvx@OjK~XGd7tI{_Wgs+>!;c!dqFT@$TCZ%l$g`o0DvDkbb?gsb1jiuC2TV`6TUrTrl+tomj0GIxg%HRbz)IA%8AK+CYmS!*|DSr!Ns${GS>C0{No3&!uDR=fiv~Zi6{!nY7k%Rn@7R&UZEQasludFlJZfNj3y7-MkE#(QlxVztfVos=8?2!?O|Dx(AAtq)!+mPucQG)II=aam1D^cOe5zqlE-F_6qXDf;IBzX&3NjIh8tVh{QO5>$Ez?)J_22HrA>7Nw_GN#3fN<7`|z-2GP=an`kZzI{7TLrddrzA8!ei1z?e`i-SjA1rKk}-%5$Sh8Bc3%h&cvQvTDEFcNyV|tU}CafQR{i<NxKuG-G<{6qtRW^`p3DMMtjp;#GU295(H1y`i7iBTRAhULzlgfTu&Mlm4Vw1_xmdLMXH!#qB>;Ehca^nCBNX6X67p5)rLZxPp1H6SCqB_op@dKCD%UQpOgmeyQfBbl+xFYc7DZ{<u5Eq9u43YZAXX8YBgHOm=dcQ6gj%4-K3qmtm;IA?5OO(_KbdWX6+AJSe(eMp#z44EjUv*ky9QbC^|v=h7%zB69S!E7lzRRt?WgjZ}55BfrN=|6>EXxFEvTag(Od<Ud`kR9W1d5QB4yQe=Yx|Cuum0K~-9Jh8ov30d8_v>0jBzzN#Nbo2;zwZ-OY@L3W3Z-V3XFJ*`vUEx^sPbaIYblk&z#KKWP6t%P1FbY`1ZyBx-t}Qv#9yEr@mF!ThCn3}M;Ry0)eEb<%fHvOmc$fPRZ-%UE1>n@T!Y*-^N3@*N^zLq@IrMaSQ)On$5ebcrvtFoQPeE#ZPU_=NJ0Rvjqzr#dS%Gz$8Ieb6-5|y^1VCWsitO-#gc{=nB_a`6!$Hru4RcX2P&eZ7P>>EDZHs;D*QEqn<;V$^=t)<E*qve5ww#oN-Ddk%Xg>;4m1$bWZe)-O0M$9<9Onqau@G;rl>Tq&ki8}$7P8iwv0%E>oC_ESMI~Wc2D5x&5unr&U)eOO)PhomwuL70aO`*y*gR~ni=uV=Hi@r9T72M9^+3SV4{IIqEZaVq?B1JfC&0%$pxYXZs?p(GgIdS_A>IY&6isE|Qwn~p1VKYE(o)!MroEje-3JjS(-%S8hL!M*R}P38b2^2g(#S|yrY?0e8G>AQjwG5F$z$V>WCjz#^tp>;Xgq<DV-Ng=b(tr08jv*D0n^Uy3+`9Bih4xFX^hQ~saNh^NxiZvR;sobly)79z$4&IO`5|cDwxAXgP<$K1jQ5j@5F~Xeudnn-E!9DCPBbSQK{9;v%nMtl}@?iMH2@n)tR_1S^27Y0G{Vvb_;MAWgu1-sA45$wF#XPvJDyqvf{u>*QttfeF%nJ3ABqj^Q<Ci9)o6U+=OgNeI2&KI)_f$@#b%r#vN8vw<~50cRy7<Trh6i#uW&W{>GSSxBW6f)7+Tz%z$<dgE#7kKuhmijg+rFu(vd<+{hKnKFLD^HQz!8W_-GfLsC#}ptI$g^R4d9P#aG5*MBuLMlW8SQ=>(Pd#a?!#3n}+m#&55rkpYN7`m3!&U2O7HorRIiiMsYfBj38LtO{VB;scC(osP17!Gf9K}`k7$(YSYLm@+9-slS91GO?=edFlSOJ?P)6~+kS?$>dEj9FL*HmTnaabxNzJ{R?U{5oAd&^!Yx>^+Od*g!lJHDZejftMDg$sPoVR=_Kd7&e2H^Z|hYrl*u`qg$Wojp;fE8dju3LXu3h9$KAIMHkyG1_BJF5~jAEBtgvPHsI3zC!c;x*HW>u?Wxr625n=T&O)cKGC;PDvYkhEjtU15U{Qv=oP@HA^*TR1HsP!O8Wk-FOArzP<w=L<OV<)3ZKS*169(#eJ*G-mWKF7BR(jR4mQ~jWtHEtmz2}h^23Elmloh(rGLM*4vo<HQ7>s|x<4Epgvg6+D%ajm8QgmZ><=tkj#@>H|lWc7AxbTlqd7*e9_%RdW7{PNO;Zzb_jwLq>hFwi#5|+;hBdEVLrNUSzwus~d5{w1_f8Z3A(<%WlB3vEI>S$BhK$fD_a&^c(A{%k0*U3L+<V^94ZboV`VWDV4<mcuPd2gN82Bx8PZ^q`0Z$UGF{@)|LREqO-ksIl7E<Z<G(7H$enl(qT0|zR_9urVa_g6~c$jMN`IbtQ$hY^#+10SWBgZ?~u<wX3WDMmybwbe@lXjD~m+^W3zmqWM@gnS|qoKcpSc;=x3kfGXJE1HiZX}-1&>InKSUe#c9clhAaz9DX7m_1Wj3djt_82utJQ|5%C1b*w@;o)bB+9mtcB9#|w{K9AXeu>6zqUPmo<rXPGXG^BUn|G0=BJ0i1o{0jSA$M=Up}3$?L<1nZ3;HGi$Hr#2kXR}_5ttJ>Pi8)!+mDC!zJmoD@P!{@i2B2X-?~;CIV`@a&{_b*cF3<*hkuS0fXs=F)l7s5uZa07Nzu8jr;`MMfG&u7&C{cuI3}soS)GjVTr05!QZq86YugH<z)fUeEnBBFP!w%81;n2LrK!#4q>2I|S97x>2^-v+mt`BgrA~X~>q``-^{)Bco?|GaCq1tx(IoN3Re4AtPx}K<HX#4(PBB3MTpJ=?D4L~7$iQ(5{uYgMdTw3(jSQdT3)AJ-x)X8$3Pf3=2}KaPO!a0JLV}I#7zTH|{BtP)Kqy>N){B9KnBON}A~v2jICi+np-ItbQ?q+F-9!(}gEX)UaA@A8S=65JB0t50^y${%i-CEta5e#rqc^u?R9~$5iKf*)s#bJ0%3pt2T4>Cqh>41SV#mYgLj9x2THxKsSa+!Q89j`}PyRC5D!%At1vk3SsyIz3>c2jrPZSz80l5&9Ryw(JSkN~z;8PS2YQuh3HoOHe&tnSMAb{5r3E73SJWE2?MTd46E2Np<V++GUe{^H2JdX-V@6c@-VWXqj3@<S}K@oG0Hlz@5+)@U>L{{m_%_Lb8uB==p{EhY6ylGAtJQ%qJH+>4iKWgp-jN49<New4Pg=;-nC>|jfgGUV`VI4E-O$yWc30K#UmCRD}B`+gkOazD$VN>eu#Ww^9R-jRdUfr~9rcnHg`Ro6YRgK>4*r0<zw1&5Er+NMd*Tp&XtCAuu8sozLT2<^azYzpamg!enJm$`wO=t!BEtrsvJloYhm3{F%t&E<%2_0{2gH@T@E2d}cP+3r#fgn@^#C~Fi)7}bZ9&j@Os6CBK__-9ad=ip_XKzZ`GC5Adx&+v-h4a11s^2URyV)MZEPt7kQz8DI2i;OfC$__{R+;ShnWO@BstI1k&{DDIVrXse06J_6wX8*sAoG(HD*MBtu&b-NHkAiOD(C<Yn3*d9;65^PB|Dzw=|^R9#>fWL>%wWAPiVdA9jwC=r}Y!sQ6OznXp==~bsq=H$SfeR*5DElOW6G_wUv&LS0bt1S|IVCxH)bI9DuMt4$6k|{$fV9Qm-w1xHhG4&z}Q|V#~^>Y)FnxPysX06BxPid!<1i{@Yp=BNCUD8FYLG2R8YeSS=$VDYfejQ}T1A;y|d`2SO1hk8Zl?o^->~gh+ss{<Jo8Afa(IgCPfXj^L8UDf0M&|6?7q1LLte>$%_DH+vrCK!FoPda9>6W4CY946N=?DdVQevX)^kI~6!l^Qx~uhkg~4z~WW?ds82iA2w0mhJi%%$Iq8$r-ZTuCKfjliaIG7lHvOW886!{4Hv8YL`kQzp34C@m&n~e_uf>){tXj0CEpYQp;J};xuHEuFSi8+Rpl9(n$(90#tEm?bkKhmN7d|T?^y)jGuD}<wf6xxRE4X<Gwr7eI>Vrgulh1_XZ(qE&n=@oCZ7|k`|VMS8*FjsY4l>F^4z>}f#Mwy(fI1@A-WbvzcxqAZ2zPM6k~uV>xbR$=ACOcJi3jyu`jO_yx|Qgyn2d8X{~O9Ml*+I0%0Y_If67WU0dsTzA`Jr?argpeEa%(<jJi=T$%NC1&YlQEt+YOxFv8C1%a^>G0^1fv`q_l5}Sg?Bx$s}48^OYosm6QxQp9g?OQ#PyI5H26$+PKQh<PPJ<`{ey|jq>Y_U7WkV1l1OE?D^O!oN{!xwo=k;C1Vil5IQnxv7Fq&fZ)gbovXh>23i+^4i@#(;I3?3q)YPO?QJ@k_&>2hd$*H^j>$#>8L~T&#lM2hLCM@fGyVcrN}qBxX<9XxLCR7CcG_yIUSd3)36235vueZsbmDa1!~}Mp<2{g5t4FUKT0<Edb(6va@P+ruwN_7{;}}&3q>fR?B)M=#fHymf(Os9DzT-$E`scBo`k>qycX`^g1@=MHN5SPq&A&_-HI2G|4av#MbQLdO=owM;Cc&AFyN+r3kyV=7iq)y33(Bd?9jX!gsyR$cQC8-KZ>qyS~J@G(CFwb*5Fr5UGV}pS`9H9qju0?I{ZSb{Y$yFT9G-J;b;*YJL-eT>Buf(&&Gbb3u3+k&LRuK)-H!vt-qrk5g0~_!KWNG6-1df!=oo05DV;t%o;Bb1TXv^=T}__nJ~%UqUz;3(0;GN|-IdM`;R!efiS!;3fis9Siy3gw7zRA-ifqJU=F;I&@uv^rE^gLdT_<2ER%KL%=ftV8dap;~a|sPH!f6f(YXfk#)ll_F=`>S|OXD&;)gkMyu%}4-e0YcRCbmFhI{QMQ+`<Dq9%;*5l&93*SSHv}AL~1qfbt4H-1qNKqg`AcCu{-<?mn+2VZ^ig+ZNL-2rXeeiwcnBqfVhdSg0xGR_mEwOV*Vo)eisEBRQ{OstE_ZU*fs{d<Y+{g|nXe#z6mylZ*kA+5xU#YXWX;7iYjdreG{VX}?j+*-#@3oOc64U(YCmak`t0PDtObE-_=on@iXGujqcl!+8qMI(;z{_Hd)|(Mo`61OPro|p&wL9q8x9DH#QIdiEP$63iSO8rJVN_~phT>3fh8?)7evk;3;B-XfO30B?=iO@BlYh3G#+iq*gHnw_Gvu<1*j41}*jVPa9_B8&Cj;abWvC&z{PudOdJ{)h+DN91XgG(sYmFs6e69D<;_?T9>B$Y`e8UqXhjOI@G@KTR4!W>}Wm)xrIz68|MZhq!PKox5um397EjS18XRZaYo9pi_zWrrLpZC~UOI!Mwl=A#d+A)O`x;}9XU+9I5c7^D_LC_9EMY0ki`|+p4+oM{*NS*NOsN-g*06I_PD9m<79Fh0H<Qhdi(5dd6)nJk8X#}|Y3`|yoVwA?C9L^E`9dk6wAOb8UfWCwew2FnTQ0AIrp}v5U=}lH+H<nO8nk{kB3PKug-?y4FAdd{9rkQXnECc1Bs5l7C)=eX>*y_gvnSVcj+s^PL=S*gtXz4nV7M?|R!!F-t{Ch(b8PTkpQ*!tE9o4ISUUoesT4G>FQy-itn8jThiQPnx$71F9h%6I}ZlE%iZnYt1<eqFNV?e4}HNgs<XI*ek-w@uoEgfO^O)MB^N63Inc4jm_JqIi3Z(|)9iwQ>O!c-oW4;Y^T6v9jpGe3N{>|u-qrC>wg;*;MmRd%Zu3k?G9L#;;ii8TU<j8hp6Th&90wKV_`{8}bTE+uG-Ugyp1GnXhjd@+>t<@#(j&}6eBU-;<Z(NV&762n0sz5rmpW28lkm)inSG8C3@3CU8YgBQ|Rsi8;^=CwHMP6Y+G9T0B=%wbsJQ^SJkM>%OvX8X6`2sIihJ>*&0N$)l6qMj7wx}mo2yl9RrrP=rI<wrYFY&Ao+1?S##pm^BkmS`B`KW3b1bM`khfdoxPr}*&!8+q=cujV~7#XEL&ND;jthU2s>+v%bYPSt6|-(04N3puSe1%C2O!50K~YZ?6gn^DbpQ!llk>w#)#^48HQF-bfa!>SvU?48K>5gM!oDs=~V*+AF^bC=dWXqQY*iKJGTv6kdPO@sRutN*x=Pus|>5oqzfTHQ|zJA@Y>3N5WP-96R=>(V@Z9Ef2Y#vTwre0Du%$@0Q(PCTn3J;N~{i1)))889q*A>@_gyUN~`x0W9znb(PbsdZ^BFka5ZM$L+aaSULSm>m3w!T(#3{V8b9+S@!D0UTUN5#sBe453)2NUf~uUd$vv6I$4LYim_3k?;bkdC=N}S2f<(-LZlc63>2+4CG;7Vy!uZK5xk0Rm-)Z3XY^@R$n()z$u0+WiuDEOv(g1j**-|=AJEYpW=Jw%@9kUczVDDM@B{OWLS_b1LcMty2A~!<9X4?>qGHY|KJM~B!gNbk~kfmRfNksIL~I9@t_?oL}81b1N%)a8!MYDye*nfiEb$>lLF8I*X3-#6iu#z$)TZKV(S-JR|TNf1k&$PLAnqyp<*=xDgd7EkyS%5+E+!jt1D{4nyXUyOR@wPty0feVI5}Wf?OP{DFZWM$)3o99rmF&GUi4DE7%6tC8-Hf-GuTZKUQ&X@k#aYS)~+iT9RB|Q;T7+4&fx22pH!+?mC$lrP0#{OS%l}F8Cl9tS&9BIE_WlHTa#8<RT!8^ZyOMb~fR4U5n8r&__(dcZ#H`&Sys5BXM*}7&(&=ZzeLUk2*ePn-QRu7dwA|KY)K^EDmrmLb}5H0|3byJ7sv~fg$Mp8bJw>5*_9V1Io5j=$JEY7s&+!B=7Oq&Nbu@;<YM$PzOs{nSCCQ_h>C-3z#K^FBG;Hxu&yDL~MvXmM$5?yGSOTaH=U}@Z^9Y>7hFOrj|M4)9UBU8Z=;;_*5YoRNJ<Zz)db#ehb+#+_i-pu-j*rsG_IfHrk*3Ps^%l0q$Hbgct#%#4Icgqv~?1NH2cBht(q7#nDL7u}Xcaq7cN+OYKRe=DOU%%mo%=R%(Nu5W2*O`~H+u@+`)HffE@UVxs|u97{`*wW%wTS2U!-V9X!Gt9Par$JyV<Z4Aqz(4&0gU{)F(>RxvSGa6%SXl|4d_jk6>3y_i0d~#x$TP50`W;+O37;RgX8gH=)xVT^ld)}>~5OP7cCVPEPv~LQiJ`G!BuhWnxYzpJ=uPB77Ge2nu3G8EcH$-a}kd0;p1wkpxr_{S_2wg*EJUJqiutgrh@CXlD04*VW{(y(%V6a^l2!to<s*RW&2HG<RZCdIfVX{YJzfquxAjeI}lB#*+feI1wLzNeDRD4hgAJXH7BATPSo<f%}73C(>|8F6BL^c!3$(l@*F~UOG@pA^XS0<V~XG53J6eX&N32;rrUq*tn8ssI-Mpd@~8Z19w&gsQkRfjo7O==XWD3u<pPTW~whSSIC(<{cwf?Vm1|Al}8L5_N2st86;tZu+M^7{V?db*hd5t+K&DY4*nhqc!<#};q~T}Qw80<dWH5J!eRtNF>sY&KXL+BZ$;?PszQ5ODmV(ocyzx=s<xzH@ftz6%0qA?(uWFrdFN>8#&SAE?-c&~c7jU@qCQ^+3tcmVvd-RnSrp-BA*==Gc^G@+eZ3+=TkQkeka3CwUNO%nQId%WJJ>dbJDU1Jptt0bmTvSYhZtz_YS^D(ZWvI6{!4vf<A-<&fo6>sPisxBA&$Y+GNz<+|Ex@EtDn7SNma&A*hkA9}biyQ|g(Z8sZ6vL}0MSO+eh1#PEhZzPMlWT$|!o7}QYJ=&1Vxmh-EH!c?WkAPu}$o7zo{kD;833?s5saQPi@O~%##R>Uj_$^@th|=8gy%-~LV<(9AuacnPbKvdFn+nACDi&CulAnoIjCzqJfFB;ZSivT5BEN`j0WAd=wpJrPHg<DV`UXK9J(mza`87DC9FeacYIoD?J$23-ToeR0U(xcNJ-h2&2kTg=aeHX(V5e_{93)h(DpbR`oxBC<t#1&NI>g={|5$LPXGAYT#mkpH!;g37kr@<@qj2taM;tjRZJQ?vid66VH_@y=FY52;vjGAZ9G{Lr^pVEaidX%wxtIf^{pl>l3E#sWVPO#zH&oKvWIsgzPqAHTJb0vzwn!^h{xhFKUeB9{c~U)#1J44l0&fyf6vb6g6UHKKE1?)h4QI%Z+89Bi=?S=ko9M4UXl;*t6MFY(D>=+fuB^t%IW<UN05)2Cj6{_u?NM#$^bfpb&jDa}fIRx{^`B;N=*3}B2>izn?>{xu@-5oukv3gnwx9>TK!Z{kfxct7=F4v%AhyZT-wy?sg?=T5^p{m6iqW?fHyp$M-E;s~R<1*8mHVLXzaj!C1!_l@aAQFt`X1n*qBnaa$q6!X&u!1QYKufnnH`Q@AXfko{i0(RJ+bJO6rni9d&X;m-J-lKOIgUcKLn&>86BHF0RUIqli2aw9*Ws7b{3P#g`2MP*<-MnS#`TDF(}(^xqb-5SD-W-@AF4p6q>r;M8mZT!l!$Od}ALHYM;<y+0Y1v=r^htb70XC9*T9)o7AO5nhTh6A{XF_Ie+1ud+|w&AEKl*)}O5FIuIJFV-(0wqn|+MoZ+Kif*~#agv6JoG5R8%a}o9rqFyr;0Ir>Zp3<8cPdGX6CP-l5F57Zv<~(R?mGV(*5Hq-iZRO0tfi;D76x^U-<(58R1BdgQQ}7?y|Mj*1b9gYEOXBN;L$XmBX-HIMOg4wNrkz-nD~uc?h`7&jX_seRevsrsxK9EzB%fy}VAcVFQK`gcAe8+Xfz0I3xB15l8?MMcnBu%SI{Zo$2E(vsWfx)!7m=|4SSS|3r?G&<WgNzcQUBir(FXDt#9vwSyt+?!vwa*WEE5*l`AJ$4OD*yovbhl)UD=oi=9`%r5t8ZoA$|q?sYe359`nSa!7b*ud5~~VXkG2*I{n?}x>17`5K8Q@$2?qMh~ebT`4}|Vz7$LK$G<0>124)Xh@4J9<&Eb~9Knp`D^6=VBX2_RMfd0}KsQn=mjA=E*cz!cop}?A{L*uzD9e|!%9GlW%O}rX#2}I*5>&hrJCrzP#zu`g*AoP~0?Q^bss1UsMyh%pf=sk+7s@>X))10(usr7!J@G-8YgdcHu#&>SY#k~c0-b>0A$9kLd`7H%eUX{`og>ymL`3iMV2D-MLQNV(a5(AVydIJUvPZ&n?;)il#jzX>|IdPOl_Npl3kMxx<Zz_~aYi>OihmjXNCg%gYr+v+$Ae^MhLVA=#n6MfRg&lHHA7e~oAPZ4&I~9=+RJ;QfqQyY-NYSJWzy!gR$id3mjQB#)PBV+yg-+`A`AJhYlg*{;jkgOd3_5;zUEX;e6MNcBY=WuA);7S@<)2)kCUuW_Y@FvcVPGq56Mj<l_^GCHdhTMnF<0(o=A_z#@4%fHb+;>B+fk}sPAopVjfFdC$^@xc{r`YHz!7oMk%hY;D*3q;jZa1+M{Qj@JkalGTBf+(>C#<Mb8R=Dp+p{ujQ!ir3oCCC+G{x1I~Avq!WX3J)tObWz+pMo^5!y<Bvi;#IU8AQT+xRs>`yh+1B|$yH<E2b2X769h+-Ka=E?sN9XHC?Su$4iovFO6}Y^dId;3dRYuFCS~GFCDsfW;1|;^qFgZlqe@Z(|f&;l;d9h;~g;Py11mN7(m~B4AAouH-U0`lN<xs=Y0MdQEj#$sXF4Pe^w?T{2_RnE$8EZrze*qH*OW7-&C`GDh5W2?794VXjsJij3V1!n@?C&FlbXjZQogQi=u;UPRSUA@FTdkF@TS3G=Y`KtaT7OurC#phiQqkOhiai7t_Nvx=d>!(yU~h`mn+$>6U%J(CN%^c)Kh+mGL%LMc!m>Fi`#tKnpZSC}_BUGptJ@`Z^`U#n7i4=RZ~vas-2tldL(G=0FID}s!0C&jbLu($72&}<XMiyzP3XTlcd=qqY3$+%IWwM?lA`Zid3O#@s`6Y3ydr%WPeDi0CU7$$G5tii-#{9vJmx9-wZ2NC8-{y^4{-p&KZTqp!%a6lg=(;e&-9rna6#glTAJ7X;EMnZ@%?EK`qMDYUF8?ic2ybFJu8lAUu&P&mXX>y-EdTDccOOku+$VkBbB@a@~hK^&6damzkqeBZa}yfej`Xg8BZQh>w?CnaJ&HTOK^@K-_>REVq5d5x?+mlA$D&}yr}_YuK~rf-W3F$G#?<L;{7}5OhaL5uN6aOn?M3UJA;mcvV%%>0XV31_`U`T`G17=W?t<x8qc3!O{l~+q7dhDv9lhedV-h|&70AZw1+qtoW;Nc8T?+U9K9gX6+B{$hB)7wH9-YnG<!G}nRvb6HmKAW+l5K<^C5oWLV4g|O7vj3Y+N4Wrw42-V(Gy51nfjVL*5RN#vjOF*EG67qOd$i#XG`{*Xp-K+eMlC@d6epTm{||H-WPD^yg!%;uvwd2CtI3N?&rtfn}JtRBW0|^Lr&0&*;7^ZA#^+dg5kjlpb6ZN|fk?c(WTEyrs$*Xt1wQ61~3_Sn39V_tVgbnYzL<C#^l>)hLrIHKvxeTH+?o73|_l((@M_xao<oORGG4B{y=d20nddNc~1hA#nHDrg};4c-L<h#9yMwv6CAp=7h@Tv4xuU^O#D7yQcM1p=86K--X*wRdm(M>P`@*o%kmvndlMvWyvoEqyu#*?!~*h*}wmN1}g#=Vtve;f2hIbU*QR63H1TS7vIF<)$el@SlqSelrsZTz_Eg`FBwyEEJhmVC7ap#IP>Jq_?c2WpMXLm{b`>;B~k^JkCw}2o`<-K(es}}<c`{ofI@bTzt{fe*%eTWVZ*ULrRbW#&5OFYt=eVwsX#q4dl~^WXj+WRR~HvK=5&3AUT##$@{>RrDiWjt{=#?w0MbL13(uO(0VC_-;OfERQy6-c&?2ixry!nu5eW+3$pHvJ=3|0K!b-AK%Y~2;pqQ_|n1pZ!@n3!M35kqApoK2YB4+jf&7vJl5~8?<jd&$lM}0FcNnaPDr=S%m)A>ThkC_gB;6o1tIVZ^Iqn)*b-#zOJ(<nQLnlTu=)?9~3AR`fWuT4eO$-!4h*c(j^#Bl|QZ&gik{8ks=jb&HUqt`sbUL9W27GSXw#;+A?859O3d?H#6qr~@!ixT|3m3+3McqlgQZf_Acs^jda^{e2Fm4XE!T<qJ6j@#n|h?KV@hZ&Jtt!$wFM9C19a|a{UKGYDphg+Pgrb@?oaz*-Tfa)>eC!R^*onqb6r|^G=(7bBJ($IQTS9tJrA}eu7fU7>l{Ge@Z!&M6znmfd^TRecqZR;H~014Bcmx96+NoT^BDQVbWvkEb}9Z}|5JOcj)bJ=I8CIdJjJ#BF}&E^7>xAIACuqALLF-MEBU3_h0%Gp5Yr+!$astA+ZLfJGm>gtHXWgkm}SUL+QP9#5p5YCClE%T3<7{ej+Qf1_RoE3}Iv=%g6gk)6q3B{1LAl6CZ3KD2bKp3$%T-cG0gVI|!^w|iQ)`3V6!odU9E&;Uel>1Ii)dbuqL<(7$4|D?9n?p|D2$&m%x<!@V4ZqmIAZ*dlA8%h$32->pBQ*vryZA!*@Wj|wV6dY-tBDRcGw3l-Jd-WrQ4LSnfbHfJnFZ!%R}zh-O%YXwIwUcYa{584q+gSLlwp6G3m|um&mmZ2NUW0|t)T=g*iHGtjJ4*53e*8}z;>^pd1p@O2BQB>!u;5P?&cn3NhE_cfH%qyO9q&)nHTWrQHYvJWro0ejzl)Bx<=lvRyWFQn8TPQqA0fER5>qZC({5)njJKB$3~+NIZ)8AhR@ep=$8pj&bFo#485P>8go7qMM~7YEYF&JM_V7PYGYt7MIzVjoPEW~jPhga51KWOPPCjVh_9jbOd~xIRCdGc&w`MV7K=<o?~%6iTNa7o8yDur3M+*DE4XR~U$<4MH1(6=qqGX*->=hEf~T0mbS#%^bugEW^X6S+dh%5?++Qw>#2-~@yKNp=ff96{R)HYSL#Z$-Rid11YRym+?<TD~V>?a)78P9g&!)(shjFW+&GtwNNk?lG&0^EFyuW4JxL&A2Aq{s?axY|10C!>4vHb_H&x4QvmjuKvQ~q?SKHr@b7tp?zzhDyV@s=3q#^e~0*qw~<6MLrCktH(EqK4~Z@2Jt@DlJHt-!5*JDsdA3!6cR>#2iEv<wSWgwLiuXj1u2Qv=0Xx#prrr^<a&BMC!A%VF97v!0ANsp<+~o9o|rr$!9MGu|4FY)PEg48q{!w)C44)e6iOcX^mPMUM^a;=)1rzdhm0LP}aZ_mR5^3c0xrmFuE{um6cmBWhxI9`^7o>Wh53|9wO=>)KpU{SO)Xt2MU4pj+y*{x0dmXg6eaX3=y`R)TtRFlgfA*o%`d>r60}N04?+-^vUk6U_GKNBSeZF<#a4~zOC#-_ZIoOLWQfY)2&*MEQI6>0eMO%SvQGQ$RBMhhhMpp4e;67?<0Ufvr{0-t#>kZ4F<q6psfKbs|I2Xd4#qI$OXLlSU#%F_5Mm0ePES3S@2;O_PXI^pomm)R`Vp%s}KY3t(epN>m_!Lzv|ix)Qj+?%m(O*L;n@XVGvZ5CHJg<(maV9%EnFjiOh}@F{67R!4I-Xg)r_=G$&I56N%~wQ)ESRlERRx4%rZP1;BEcoFCX|Goa|L#A+CNy)VrV@^4G>1qs@st%?pJv0#p8bv_Qu87iYB3L`^dtT0dptz+`v{&erN*sUb@%23J2BHmu%3dAeg3;M@#2EWB2h-SqQw@Yjl+UpXkbIhQz7qD*`&L65R&ftDqh&6Z3TZROsn{FA>_7~)4D60&@*02P=ia|_GTWy#V2wWmTWI+g{*pYNw9Ro@j1B3r*VnMeD<l+>CvZbStOaCw=O|Qu+9Eu=+eL>PFL{}?VyFGd^3CO!HCRnVaNF3!>(@BmJ(}XZii+-pjxnJ<|cuOmAGz`F&RZd#gw~bBp+a85)8z@RJnhb_|`v)Z@yD6*)8VkeIndp*XPzU<7txUeO6vwRmW+A20)J;cH*C-P6O&bV1<I3+sYAfR6{}?tLHewV5YFaR~ffWxb)BM49o#x2(fLV-}pcXPR+y(3n)goO2oql)jJ_xTg3rpG-2SlYWE%csmTea`SSZ&(z!255)lWo~FZJ#y)T)+CV@?y{Yw1rXc!*>*-AL5W#K-V|eIYRFOahP1jv0o~`tALk`pZ6jU0vMZsi`&>x4J4pfF3(hdsC=?`997C^RILZjXLZrffjahVf!O-gO6^Cax0t3Gm!_lqJ2R{0Iz?(?r$OTT3}O8LW~%{Oy$YqJ^Qki+uN+n{uOa6dS1KZwa*qUF^rRYT6CGRWCSm(l1mPzg&~e<WLzCoBrjHiu!EZ$;tf@5)KZ?AD6G($NrJXVXqBQK4&>00)<!)^j_|ofY$pC;I@cT7}G2q3uq!iJk0e?+1oKBHtubq$rtJ@*RbjwU8s?w;8)XUpJw$WItU-Tf$M54!`eiyxr7XQ@4EV`-c%X0_DP=X8vv`0*7<brL8R1n$aGe=Y+Lq=DUf8&TVErAiweY4N}PJI)hGxc}YoN3_tC=RiM>=D?-uMe+<bBKv8-JMHL5~m$mVFV(wD{Zq+8$y(M5wm-ghK)vhFJgVc=*+_{QQj$f$@+B`QZa>)iD+Oz2K5d=QpiG@x63~v(ABvFE_@Jw)RfYwu^S~1PuE6Z=^Ibsu+9__2r?02v+e3L3LN4jBw?|*^bD`+S6T_IIVtWm^;egy)_9-PAr2-togskSHX1^x?EVc_&<d2Jz?%wnqR=e)MJPxd@KJDMnXKu35f10JzIm$Y-s(_7a?3Npx-&g{K7`x@Pmgs)OTw<w+Q9#b9TbJ@p<oWZ8REZv_rU)pk?n^eI%zlHCJd8}{I@{K7I@DZ5<o%y*?!6t%*#2<`EjY?2+AHv8@V=c2u(m!1`kiVh2kI(q;~#9rJa~QBGBJ&0QJ@ZTTt+4S8V)a7GCSA7MnmKhzGo!eE(wCK!&mr+9}YoTW52Oadl~AM%&NsUwd?2(>2M0K@m^MvOCn$$o^?A7Hxf#Ofn7D2^vt`sR$GWabgSTjRGpO$KqTDDZAiU0N8OA4eDsI-hIrm&~&p<VCM%938CkE9L9EkQ~K)0_Y@b4@1Eh{LwkO!#3yRlR>bsa=P(?)T04_8uf3xJ8gR6X(;2>g3nArjXJYmQ$sfQAZC2Juc#Eg$v`CLZ>7yPxFZ_zMrS=}3Ml9z9m!C8e`}KsvZ3b8W)5@X=!%IZo5W&<I*h<WrgdKLXJn=vkDx=S`F7QZ(#;c^?N6h{_T4R`|MOpOd1tEa*1c;i0l}~1=Gq||{v5WJdN*Iau;=@tN4t38$L{~+~4sV~u^6*cuNT+dat(lQ9924DtPYAsi(1Ysk@Dh$Clj-*h26An3I4c86!ULUB_l|N3f>SEl<$;yG<jQ<4v~K3DPlwR4D)D9Oq4rH#h56%|T^^wfQlJig*aZ#}dnNr~&5~)3EC{RT`6gye7w1nyJeE6U_T)?_Bs94oUp@iq==5uh<sv*DKf;HiE*tbckF&@FN*cPk-8VQV0~-|+DUnan`TQyKNeOxwKCZtWT&SrTTmwNwgn$g{c_?h&j$CRl?z!Mx!V%h4iI~aiA&Vi$={xIV-YLwkR-P5?<WfIKe%8t1-O7ID{GVlMNx&7sWF;qk4d32i;gCoEX9(c4WsCtB`Dk&yL-2y`oo8Cig)lB?*UW`dYXvX%bJ35_b4wNwb}~wx1ws=w$VbFHQ^AN9_YIC%=uDwIEOBlr-5rTQq)tmK>+S`;R}UB6uR%8>vLSxfygCn$a?l|#xRewhs?-jdDbI~-c2+n~Wj|^qrU}Hy#IZv|K7ryu(3tj47+u375;qz(#eds-ZbG6d$k$RkQv(1Vq_8p05Vi9IrITnu@lTY^*c2&-Ku7JnsX}he@pww(FG42Km$uzDNg3y2fYu>7fh~&KPW{h-$^V20;LC`(=TQpP#FxP}WRMto#pjEOc<0XI8QNDwDkZv)(xLh<mCUUh>A{h}rA2PS;Df{TpYV8$GKrG59-Bf6BSz&@kZ^b2HuCmpx9WDO8o1=xjr%D>6cW({G|-9ojq9OnYMlynYmT_0CC}F&Scr#n+@e&9tcmDab|qT0Tt5S@R9@;5*+mYkQJ7i)CaVVX!^$5E(c)=D1Nb<PqZ&|eVWpHVyi^UT++jCW2so2BNcpb(BsH2ktT+?#7VRymE*!PCJ*6!TyB~oFm+oKZdPxejQF1aSi@m+}k;`_7N6hk=_jo~WwG1oCL>$oe>ul&wFp55>(}aM`au%C#&Y?5O(VSad25VA#S<J9os?w~Hi<k_j6hQ)YT=dHT^u@~{hj!CSgitucdP|*`1C3!!FN#}b^7B(<IN@~>uqM%Mn8hQ0+X9e;zZrA_Dub-8199M@7YiP&<hy#T8#18dFt%huw3>*m*TpG+jsGq>s%+<Xxmw^_tkQZ#fnJL~$#9@B0(5`dYo^%-4n(qNNaGmqBfdCut5h5A5kaI?geuyZp6KTLd58*5KCR+5WK9%)pDZeyFqkRBtmDXpPklS_P6Sa9I;<$`xuQ%WgSh!0QwRPU+H?aF;xOVKv{S}uIT}Kod7e+!t2@4}zpXfTl_EF@FEaZzVe^Ybza<X{;<?whkSq!39pTJ^gzmC%!j1`A+_Mrpdc)|i!APqvm?5L$H$gYaSZAoatl+{%Rv0#7I#iMlZu2nJ5$m#Q!IOd8<E1Q~He)RM6?KsiE@qDP+JoIOWzOm$vr_6S2Ll8j5xTN-MA}e;yHdz!*oZj!mC08I91~kzLg{ckI<V3$QU2Dcm;~T&r)gz$AkKup&`g2a<OqJA^AH?}Q%hrns?V+yN25d)zS={FB=YHG6m22o3^^xCV?6?mBLQ#CXHsL9U_J(4W5!)fEvL%Zw4`Y#@S@U6$gH_BkAe%2>v5w)0}FOCD_B1ZbDH>xrHfD~Ks>Ap1rx?g2KQwsQtj3<5PL;y<jDY@Ek}v5+&xeO`M|x9VR7Yk{$Nd~L$!wdDHqZ-n?%=mgI5YWKrlU&Xy#d6V~pEQ68(-HU)c*>yC&N}@|DiLj1glI4}9w2_Y!BFx?kx6jd7~Rc_>yyhi_7DoWxypE_2?05qxr*v;Gya0o-8#B*bRvaw|n{Ax<id_MZhrD%Tc~Aqc%K1W&*pP455oG3nN$&!=}aoCSxngA|nRbYQ{u1QBp-MjYL{B}6X}&OE7%baF++5@NrJs?Gl2R*<Ow55}Wi@80u+V*q$#KZT2&8g}x1C4ZQnVM7j!(hhcH9v~t?m5B9$iy`82Q6RkPEvfO21BFNengqN<LNPjn7WHgHbhlO36&SA(?^Q#n(@oA2ZwpXZUKUvvK-&zy3(>g*mxkeQow5A&x@R1$V$O#pyoqRrwe-yR6F5IZ#kreQ=lo?_B3Bfg$q1yB;x;Zz%xTloK}PrtahXgga#-+R$<yJGbuM<UDZVu5vk^KNrvNDfstJBdlbm&r9X|eho`o8ZM&hU;C7-MMb}0SEPsfc(7TXHPGnOi$inMo-${=vTr+xU*Ho;`^ByZHfGKP2wk|<nJ<fTXWBvJ<ASERuzp^_-*9>(QU@>U*pY)xqh`S#w^!q?u7B=b7hOR@OUrx(u$HnzfXvYrLL2mmkE#swsbG02tOt)8YSA<CR^IBBf}Mtqw1p{J><)!nY)KADA1Nm)SNSFi+&7Pk5!I+3hhn1LW;s0fW5TOI)Nnh8T**9fAvI5Hd}6wLh232csaCbgfUZWTkL0!=m{2N#V}n_zb``C+BL&Un6JFp~1mhAmi&SjLxP{H-0fFnOkou@IwX70&UZG_bXYfd_81acPVWZ(VX0ur8``Aiwrb06RSLG8)f(4W?hG;;{Jn|0b6zqUpO8N!fW}GB|Pk-*4YAdw%!hg%yJ0mei*e)(ZHxz<up4-t`gNL$nJ)3^5g(QP%%rdN9%Q0@dr?(%y-0UDU<$t+2t#HuAiK090$b(J4jTwkQGIH|(BkJ*Y^4rgL)NK6?*GRO`r5TZ?pcK+t_|1&c4q5Y1JVFsg^kVJ5>)TLe)=!@ckuY$ySiYa>sY%jJ>3W+uWIO~N*<NKhwxL0LuNRNi7|6p?KM4%0{xM|GXs05J4c)WwS_EPsE#S>EbWI%OP-2ylr?HfJCFDWW@sQ+Eu~qo;)49JLfJ9qc3qqMUF<q0cZls-O&^+v;Mm>Vv|*Y~v<N2sUJ`plQimS&$|F61iW=;Z>`ZOo#KTN_O^ZnB45C3sy@@!qpBH*dbec59=_rbpoOZaC2jecnGG!rg10O^j8H6V)uh}U`pty^B;87)qbdb7n%#V_FHv(T`#OJETwz+?<UozLo(~a@`C_CU+RLQ;up!S3<1ic;`S@4gzpU?ON7rF*>9CF<25_STQ8`fM9TS<{%Fp94k}0wE6S~FnpMe@4af#^U4t6}0*v@haho5vSo1LaLnC&o%1?e#GYtOF+=#>&*LZ;<q7r&}Hk--p@V^=7oYn+T!IHX3#f)Og;>F{#Mc{Bvlv=_n`@W<v=y=DKE#&0ATrn4RPFQvhy+Irq6^$6H0{5_D5}dC+&T3s49LB_~3?xyfqcxM3iun(R2<N?NH%oxPQL^D5V<*ni5}^&|{@w|Q(8$)y$uUqWOT_0D82CrLmDh;Xtj&&l`3r3iL=7q*xDb2s))?o|HDN8Bk2ya!MOAloy8ZymZn(a~39{wqFtv@&zj!c~DW1+CkWb&f9@WY7;t@9Y`}-<?v+6txn@cCqiIh%I>!0PV#@q%EXwqPtk^WMBnq@=zM*UYyYoCWAyVky5mjpyN?v~Y;xmjj)n~HXGPIT2QB{4Z7vu}6R;Ui7JBRW?@b~^QBfJ#lWYs<~CuAsB2hPL3>kN0N!0}B38!Txd@Ci6z{d`6MWkOnaBc8r?Nmno^mx;ZZHJXxwA?9W)%Kt_kUjunY)@N84?$DRcAbQ$i#wh1dPbVQKPA4y2cTeew=RIM9satgsaun)h3!RZEbEGfHra5NnfPu-@Gtee!GZSR_y?kVlP`Yh#r3HA461E~V)SJqQFCy~t@z?aGYiz)x#kkLwtMd<O1GOEtVcX!;@_%c1c@x#?>Nk+GJ1g<~3S8cqTw?bpBLB}aY0RWb_=YOJA9S2t|#J(214~ldb60DZzy66!L6P%WH@XqcNt(}-#1n6XMX&5<T`e{9CY>mS=a2H8+yciT2AcdrzO8A<eTLwMCfx^S30WpN`e98cB3mu4`Mb+P!j86QRFyA{ivZ-A`WpW7!N__9+-^0ve64z~+;8~bsnH3#}3dFcoOg)A@r?4uiUw4>tC9+|hO<CkI8&-xGr4I;Y=FzN%R*TLJdw2?i8aW$U<Ie-}tjt7f&U%|K*3Vm3+m4JV7X)Ig7E8$Y35$qt7};}c7|&oY#9?!VvVjVob@)Yf|B-Puf*m(0U)uZp8=nMm5!9*$)tRWS+Q}T#`H0c9U<>#~BqXRl@m08w$MNzc!)TRO;Q}A%G9X0`p!QQ{;o}-D|GH+pi^g<mr(IjOk!%VAT~p*Z(tOg;p=d3`f6i}CS{d<`k>`Mq$;pd-{*+gBFtttiMi%njQ9cHH<}Hsiek|2C)vM|t*8mNN5}0bZU858GGVJJ(i@1H<AdnEv=?p67e6ma5*ViJM{1ZHM58t_ASu-fhHX$vIz%8XW?X2=|?1Ufm(DZ>03n$@o8NME$@$5>v)sCvEN-XhDi~sC}AcxyE3X>o2<#9P7y*8w7X`iAi2r)p}w00SFtHwzKh{q_zUGc6=?w_}2XyZX(FS-a`<3T;hh!b}OQfWSbDsOkllr6J&m#)Z51A<M?a#p7z$>wTQp0sL3Fya;;TM8v>Q61bElQJYyDm>IEX<Y@~A9<L`6A>$^GNp+WKsC5~-UiIrE(WgKyU|OS#i2PSqv|T(v62U^mO*{>e70Z}MDwPF#BAtp`0``Lc}`R;c@;{9ci)tQE#0yNUpmVcmM0s}7Rn|Y!_i)~Hli+n>)-?lI=k-n|J6=TpT2JcaS%}BeXw1uIoGYOhkbxbws<}~MpcUZb|v=SHL8+YS1`5@Db&N92(LUgr%62DNEt=xMO$^aa%C@y_omdimYmF2{e?%9m1{l7QudoG2?nhag`fQ^)wsaO>Q>i;4nruju4mm3YN~)Nt2~diu_UGL^#~`3iSKQPCx@+1JzQV{q1Gc&4paE<z4C^pr_IiNhosjAb=<B6<u64N;>el6Qu_u~DzWGhq?ZWxH6u31lluk=YZW;J?Y7BXu<}{NXtFh~kj({J$FK+HF(!p3i4{lFa3fU;McnSP&%62P%*vW>cJ6KgwJS~4;xbgDh1pbgoRMRVDs&Et$sUB@2@^8xSEJn#e=DS)iUhG&Kd=jx-^yT-&H<=5G;6)gVV^D^`kzZQES_mIeMQ0q{8u!F4n*{V{5{!NF|tsR&C2AHSrKUPu-Yc0SuV0a+D~51A|367Fal~$B2i}VVSZAInXteTn5G|nlCO(yP6Q+e0cuX8*l6%x<YcOz234V}>hO4w>_xy+amhdJNI6Q<_?9v%K26Rex<fa_nd`g>tBk^Mm4V9>RpsSWROa1T+plmE>=g&kOxWL7aL6WKww@n{vP)vDs|fQXY=Ly?d9uK}o-s<uP!(CpUu-gDyvX%yKd7p4X}n~Cyt+UN4_!Nc>3=3d$qv}IaVHkh>6r^3h#}c`&1h57q4iTkL&B|zV7$<}w%GpV3m*XFYRMBa4_QED#5OyK<={b;KNLH`3=UMG$kN^DkR{$dY>|#iE|XYuQK@Tt6o(@P1u<DNp=S7pR<k-k%C(bWbM)AV?g}gtZ#;C|26U7Q8&*65L?PYK^O-um+Nkpl)p4DKyPat^hZ^-UD%7?U$m{TT5NAR>E7T7K4&26do{BHPLaJX}377<eAl^6Rzg~#Pix<_%mh@G{WAF-K2vM4yTfr?i*5W~<MM-*hs0Bx$w<<oetW0VFc*aN)P|u_~;5Gf8=x__5(p;{T9;H;t&bIo!7iB$Vq3;z_N<-F_HoH<T;|7T?6BVOf?M@^h3Lm0Ntx;h=79R={nlijXZ5uKJqQVzxg<2ST98!>j7m6J|MG4qNTb4O$YVz`VJG7FkQBrvRZzzG@jeH}QV7e6o82(O9U1YR-gMRhXWQs-Rw6(lcO-#E;a@GY4{D~HG2Wh58&`V6QT~)VDC3cCkg56HLdFY&dEY|XyH!h4ms|P7HA<DvtTii6-0Kujl#Tza>f4qJGVbvOSGB9{Ut2hsDF7F~HR*;3FKU}U=`f&Y@8JyL-YbhHkT$Y@pKsTaEe{@O$F*G$}M_jy>_AN*#ksa6^ZJHOHu#giWBD9Gs9@G(?EVk-fV#7a91L#tglJ`YwhX+}2IHqT0FLbO+MOEy`Q>B?PskZfzVSNaco3(Jm9bSXm_*N9fEw|0|r@#sq*Wn=qf}x<)fl(L81S^QQ?MX<0_h<RP%*AsCME&?TnYf)i^ieK7W->%M7lb<p02Fig=WkU$6qxHD+0B5Vq|`$v{$c@x&s38~eH6~wq`3rUagX8dGZpJuazwGnG8jB?Oi0WtSce%mvr=e%z}(`$3fqAK=%+`hfinDFF;u?@`(q1Sh6OAmOHI|7V?Blz&}wkmyW!enQT4ih4tA1=hgEAdfkUDSD1owg1ChTA8K1yzJhTd92Kac8Nclj!Z)L3zaCW!h5kRE^B6Fd=DIK-gxe8IDqfGFH!*m{03RnTt1WOtp=Kq3WF|RUWG{ut}>^;G_5&v(BWv8wP=%N-1C;Xi%<#Fj#rH48Y7=M?ZSQ#XalCS)rgytDgMNNV|Co(c8pI)|tRrd3;wQ}Wxj@Hb34=_*sc;EU_z&L!XvZkse+iiRztI(umV_>oQE}nBahOj!Z{k)&SlT8QmdS$SvP@sQ^xmll&v+yrC4E)Cn3a+1yCf-)Bz+%^ALyFm)X}aXRHZPeR0rfKB7|5KReOs_bH%EIebllg=AUeU`wm?2-0>_ehUE?!_2E-w9LVa_t5d45h*%DR@dkqcRMZTX9!ufQTF)XTmjG)ip%zhvVWcmYH;>-NGihQ@shDJj6i;QL@yw;LTmO-x8u4>;hs<u=Ce|CTyM*~n1>KIryeU|RId2uk3_)l{+O&`ZyLLb2q%Z@A5C_X^oZLv@%K;AG)-XxkiKKu-4PEPj_a(lDCEyY%0RS1+SL*Hq%ka_gb6rj;bdMYh}AoMKK(a$Qox>x{NWqU;o>|H3c60S<1aF|$0lKAQe6xax3`rA0TJD+%L>$lfW6%l~PQJ#fGV(c`0t(CYesr|dv@P5(pat<aA5HhRI0BV&vQV?Tle!%>i^}GIh-;PL{t!D$cZG<{9aPxnR@SD`~URhWPqHgLmekK#49RY4I<6efjtR8Xu$19r}9eTjFrG{z)Uhg@-IR>9-<fC7kBG2Svq2e2$AxZA-+$D^P?-Uh~03}O1KiP)M#TWD>V*AZhv9Tq2y%6F4249Le1@nA(3u};wwK9bU9&{;c^|0R*b3_n@oo5fO=#fTM!fOPKtpiHgpeRh>kT`8H%pryuW|#r}L0*DC&{F#xlw51Hu86x`+-)eJZ-&-?i!g(!p;7Vw{&6kPc-$j^7S*e$?B3imQ+mrpMDoEP0W!?s2s1BN0-XY90@;1JvfBTb3W+9_sm)=ZOx%3Arnug?g0^bVGILB7bVuEg2v#biN^|)(`t<%l`EjXE)5HMKkMGV`XPorK(0`niIX?P5zV`p8^mSI+jE$>p`yQ9?dfJpNXY}qjo5<RLNNF8ViKsRl>-&aM+SFZ^IL4Wwz{a-Dezre1({jYgkIE|Bsjbbnr}tAd&Soz=ZG{f2GnCj%w`{vg*qsZ~eveeibw!T18~f3wa8{I*gf^s$O(hSr1ATjDCHPUc>bt5G6(LIwK?1tev(VINk22cRbn#(Qfj1(#(9`^#zgvxw`s|~v%I?|hA9>PJ3djpFv6yOC^UpEXzV;zSK4_&!HRxES*k!I)u$e{7?cR&3DtBcf9#{RF<Zf(<E_Xg}<l+=3E)%DeYt&1&qo=G;AUqgeevd^>M53zFhU7q-XyvDGs*=B++yr4Xkxrhg!90f3xm<H)pL@BalBrK;x*G*f&9$9<rj^dx-J}%@;p~2u_vbex0TClW7*JvZvf=S4SVEK`X^@aKG~V$;CbedgzXr0iL~aUIQH^W2VK7feR2$t(;_}Y;#r2z#n*uk3{=T1xqN)lyXyfeFFuM{niym;<FGkE_S!1n6Zy76<QcXOTy(z!O(*Kv9@#m9k)lmF#&GyUczYD7u_0O@b(fpIp-5=+ERKY(_A&#z6k<f&MUub1(G*%;WDQ18om9BejTu3^>%W10pRB>5Frb48Nzzb_3xwKTuRnmTuBNA26!y$2&ZQV9Ek5nSiAVCKc2MHd<(dcpk(_415ljMXhzgIG;Fso3FODJy#VQU{917k)SsT|bN-UC%LyrAH<B1pw8#zSZpDB-*h+Ex1NclQ6&2kHUNs$DSV1K}&KUJ24gguq|GpsHS5(IbC8pIIZfuc{{DWt)UwZhIw{>Zl$g0Me`y)(M|{FkiRhI4)8ol9Q8)D-LF~Yhx+Llp9(36+o(}77BShq;L>urw@vmFY~3CImBIn`QsK~qAChjEvHJO5;5WGl0q%TMYbr2frE9GSU4t{h*P=GQ=ChwbULwc)lN_n)O^OTPgU^B<~D!AUcmve)87XH&fZSRrjlW|H+DNM_jhYq8<e{>**!|huv1Cu`}3hb7fOr6#7AoufI%h>ty~rZxNw5VB@<!il5wETWGn8qWq(3aq-NQD_gq_9X(76`*4y1jT0#-(8DtCUvJa6&5tI0joV<_`f|qSO^XI0JYqTmTy_&P~*XI8A<b8&2msN~5gPZZ=N4F(dEyT_H0Z=j5zFKJEv9gUUW~{7!3Zo0PW+<RF0bA|#0V07B9JIC-B4R{H6~Mc9NCyz$U_yilf3coeaP@3};lmBrW#SlSw2D8p;1m-w(G|Uqi9xCvV35J0NTO3$bV=+XaXp6z2do@a85qO}RG>iE=YYTh*%5;VEI>>Ss(}ZP!()bv4^ZHs#R?n1ARz;jhX?HNuq-^7vjPxsplY~agd9xQWe$ZK3dTbtF?BLspO}wGFtr;-4Aa_Z<l*GfPEIiG<H<-GA(!gpq9SX}1cQx1p#sA)VnMNjX<2D2D<Tw@j2)Bl35CXp3Ns0pnDYxuaaraeGy+*e&Kmn&ws);vyZLmY4X3l;_glilbpLjk*pL7T=^()n$`2VkqzC1iP}s}J?$o*~&byU3@oK)aj?>8rpM<zlh(}W)NFlZw^Uq5{Qiw0}4VmCSW?l_oSZi!zn)KkgW{F2*B*a(MP9<1@z{t!(@}xBcj{NnhwAk5J9?<DWTm2bI6A2IpP?Sh3AIu-O<FPm&gY%TrPIzMASnrXXz$xL#%HIm7L~$CY)H)pZ=2gX9RVg<`gAXzIM2uFQAX&{SAw#-fBOcuoZXPAkeNn;+nFYz{KvB24lsj7#6pCGQOasZ@&QvE(8e1^7#u&CZvo_P(%P==;>__vyt`$|)E(?YW&5MsOV-iiQzm$-=M~Cwxgp<R0f67J+>UaZ9_%4K$QbGxuQBIz1R(C6!?61zkW_WpLETzxrRr>s3?!EWrdKd`73)Ic58(*Jn`hJ5_#|_Ksvl~`t<FAff<c^X5ZX(^7Z@R-wa>#y`iKgVb0m8evHa~Q3Ltou<j2)SNo7FvhqxQFy^8LNVe{g1A;&g=V+$GfNwecM>ZY<rP8`9fGC4J)#!nHT)VwF*X3t3}l#XgAYlwOl4XUE2a<7;$V+s4YRIVgAI4JqYg&t<W<uemp#@0S}>*nKm`N4l9-RVlY227Nk<P$Y&TixR5+-i103)3EunckaTn8Q=R9ybUkxj*Oe%)P~;bB^r%LkWidx_r=!G=H-FlYr$M*@BtIdxoKx(H=|l~Boz#ZIFU<5^RTF>Gy~_q#-)aGwgfv9?49<`Fm|YZ_?(U0D&M?zxV1Lg1!9$wMp9xi!!lh|^GkPcBfX5u-CT_Eb!o{i_p0K+Wp(&^?@Lr+4#SQQ{;IU|n}<)dIYcASQRn=2dK1rSBTv&Q6R})Q<elqaHsTUFy4nZ@k1|n4<lu^ytaKfR;?|;pn>l;R8U5XlgeD`CCNU<NG(kc76by@d*?im)9ms`QSXe+M6oOorfEWNV1YIHAN)Gfuv&ePu0z4vwL$DPt1XBS$>K*V7nD95~dqWU%gQLSmM2t9KGlDs|L&ONlp&UXYeT9pQe0K$PO>`L$hg_!qVqcI1<_ozYkE-Mi>1c2_&qN}UzS$L}z*3}0F~YJ=Qvnn8F4w@A@#`YqEB@%aFBdk-oBZ>_s0Z^viBYQV#?->wm^&q%mrzN^M-`Xci{d84FbpI423pH1hQ$#L3KwN#uFIawt~G3N9uK#7EE?~7^6<zcGa%Tb5ok`##N&8YM9^nznAGfDIi^Bo@x9ip#yt{tO4&pbqtG6~zN1c?&VrJ1&g;L6AH6<h>YQbqQ(898o>ofe|4uhtqJVdv>XE1>TCprng`Vfg)=_azx1h&A_Jnh&mEG($dgt?TZt>7aJJbDrKJmndT9&70d+csYmdMV>$~WJi)p7Tdeie?W_}Yl_(FqEK`FboY6>QAU_dr83TO5gOaTL|k;YEkfb?@`J)X6KyPv+C6<iN$n+@z*<r?eT5$UHeY$!3q5>b|^*X;&|!#^X}1Cgo}xDK^ToJLhi3-Nx|4DfiMinHgy$jmg}XtMY-9KVYFX%z)bAyfR?4fDb)WqPXe|sd0minWSpmva88-R~9a=d&2P2et*YQ`7jUszoY6fI#XMr+F-_&(P(|M(sh?Px&7wNz}T3Z-AZciNeVDre2@*B2~Vjzs5IG{B?S}-lP~}r8juLY;dn3@jD~3%sUM_4NL0#C#0bNcs5}N#5DYou2r~wh0RkC}G)MqDJ+r@8`1PPu{}G}8?g?UMMd-RpbmU~yzG}f?Vdtx^@Rbtwrkl(@vgl<aItZ67fhK?;4kH1-`Q=sj#FRi?I3S_yDbaRehV5C?vX~SNh)m=#(6T4wkxXn*YNzc6xLTyPS+r`sB~(CZ9hqb_u)kU){u7S6PavWcLcsZCsduSO+&*mTm7Gp_OM#U~HV`0x5#ntVW^{Y6)2cZ{6$wIR*AP9<%N}}0FjwDONRZv6x5h?xT&6OYXFEvU!{1>!FbwBq1RB?qF)FB>**atxEMnzJ<8dp0cZyrX^KBz=a!fxDm)Yk#tu=-VlnV<}J*`2P#>k`6{8nXC?UTg@y42_=U?-zwbV;#E5{A!s+GHOVLDnU1SGI(Ik`Gr<c)1a`8P%n-H3aZ4D-kvM7&YS~vN2>Lj31o!d#sj2X`0-Q8HZT(r<`AoVeO9yEVQ^1Nwk3YUzPWswpML!L_v>d6ZC=yGm~GETqR3ST-!@`A@>dz(<$COS-`mpAH55h?U=U%m7!boyGT@+_Cg(M*I}u1Mi(>Xx{HiJENw-8f0d6A!O!J;O<!Ol1L-}=0snK*^a;F-a|t3Cx~lG!cpH=TN*rNgWf6@Pu#<wQ5mcSsvsq!K*|7|fgDTG9l5!cxh2rAh$hJuLtI(+!;DYy{^}9t02!i#yGMPs4S7X>ka|R0%c|4I_vNg~6)B{<x8014~{wAUC>3%qeOZ@#4Xz@r)867P(1XkCUY48VYpOLihrjd<k+T@;@uo@i;X}oGFo@zSEy3j72^0+`*^|urkA+LHr#7d~}59Rt?s55Qz+RIfVGHjp*WXGU6WgSEwnDl(~i>1|g=-+(70}-7guCB;C#9wQhfE@DQ9Grj<a%#3^4!HCj#@aJ8?U1pB6|d=TVZ+em#(u+dlU2xm$H>bM^a?(a22r++ZIoy&j!FsbuHZghDjU<u3sS%jeOzh_T!cPl?j8LBI<6Q9)wTPDLIwd6x@)V8kPscXVlZV8Cyj}5=UK*Fk=91nvwE8oo$+A~Ub;-xm7fOVO4D8-WL9X$PZT^Pyj?T9I6WMRx7jsp`(^?miB{Pc8zZHH8N@Dew`^2SUAYQ*9c+6qu(Cu*=2Tc+Hx3*V>e}vE05d%65EsNxTa2*i_|@z6ATlsb_LZ@LA4861cm*w}nVV~5%BfBPjZ*F)qi(g8_fts8+=1Rt2yQw)GlVQ3CX|Dw!3-<B`$!!>&C4E9m_wKoFd$0It-_5izI2@+=apLpx?ml^Pxpo#V41Il8M@;8TZnd>$|QI`WW()S3JkVI+rI=-|3G#qDNJ|NFl{gq-bMPqIAO4KyTpYW1x}Pbm3tUBmN2#fe%2dDId)^N*G-ok!~cj|R3XbwN3B^rp`DoyNRAWw{R&@dxx_Gpy%(hyRGjT-MLpd>4ZR8KMr-6^Woy7jRq-?Qm93=|DFWGX>Dk9idg1LO!1VmP_ZVQdr6N-f%-a*|<S#O-Ibtx{Ur!KKq;586=C9cBU?VV6s*=uG$nmit!P%Djl6X+R1CB?7R7menT_u(D*A;1W9rjujfE$V|Na!$kF*|j;dnXC9d_{OdjIR?ro`_y4j?W>AbrhZ<DRI0M%Gs8-hENjOm&NP`0`x%UQydgjYXh4-emf_C$=^lkH!o#YW$6NyFqV|C@$&>&)=I$a6AHU!m7bAdJZwx=+@HUL>+U+GaI-Xo!odWaDw+tI<8Drj8xh;Y^`iFjAM%|0lw|o2_C3;zJj;ozLm|XT_X3^|V&xWFMv?vzgKbaSCzm5NfL0E49T!({G;nnNuDcrj<No${$=p5P5ZlmVg1V3y8S<D)buQ1^89DKyU7Y2&{{n_9lPZX!+Xb+9>YS$(&r!0g%))S3%a<YWfAImBSgG0Mx1+)EMU9!~+I)>dSVvlMME&?JdLaswZUpO6iVI0=PwE858+tMyIGMhzAeI8_I9IlGvedm0XFfBu1iyq4#WS&CNi$jo;)wd!)Q@g*)S2A81rHv9ncT-0c7g*E_XQmgP&B0H5!Oi0rIEc=zM&J1S_+Hssf+2^sePQ}8zoXqcqZ>ZH~<7NcqH#ZZ4x!dbVeBU=Y|c*^+Gxr&!=x^DU&z(+!b&C>Bp*_`iX(oqyQQ^uVOvfn{%bv(bU@kIRGK^w<Ehg`kfYgizQ0Y>y~D(D+O<fw1Ihurk6}x_Hyjw5HFgKRnCyQKpRyCfl6GYO!*ob1`lcn5ypkyajys;YXs4BR}@1yprMHKc7Rh;3)aCv7<yBYc}`HwgmAFGN49DZPv<p|z>mNGc*LFWiG0jFm%lMyEBse~Kmn*ahsE|*h<UT@P31?Uh`T1|U2Hn(__QHEiid^-f>UcRPA@V@5GHiiLHuSvVt5dWg*+Y2cj2N!(l-`Cpk!+0VLW>u`1F-3J6t@pR&pl5%96_ccnG2cwxQ%0h@7~e4TSp2;T*SkodrXGuMB9aZ-+XLg8<0Av00<>Sm>)bWJ6$f9h8M*1kw<UMV(CQqnL`%Ue%TxDZ6kQbPZ%SwY5$481XlNk$<6Ti;B>>xQm&luZFluMW}d)S$+}&u~bO~R${lPn{(_Iq0KD9StfyDHWa9t7#krJGbUri?Z`$Sg;5aN5r;GmnRu^JL;K~b2Iu7|l!6`t7DGvC!3c(UKs<n)>0z!aR-lXy?*o2?1yw05k@8R?2;<ASR+Y-QCXM@_t{@QFJEB!Zt+ZHJp{k*WA00KS;p<+npp0p5!7Q1ce!Z#A{KDfOR2bset&6n;g1?O;^upKfmfN?18ly?EnMjg%=j4?Rd~DfTuV(mB`~vbpCFrfGZq;dgWesikqYx}DjzL@nt3NR<%GR*&L>etztZM{bETBXOV+u%Pynyf$S^5+nRYip}Ss445UFXTj!k++aGxl+dH?&lM*Z+IQ5EnM$`68SjuqO$`kP`S?URVt>-u3L=mSUUM_&exAuT=T67?+!<^t?wgtMqz1S>`Qw03|nhyE|v??zey1<C}Bw^#TAUsw6LNAy&YDY5eo~uqLkP<wZT49JTQgKZ&FaYncHp`UBQ&9eB%OXqs|_X>^c~263cYyI=}I;UG1)I&`)w7-4c8{FdE37E6P}oi*jMVm0DMu)S&whi$i>1y2#0&&i1tATbsd&p};@r{rSI2{)@ODoJ}ix+D?S*I;YOxkA>gr~}t+I2dDn1$3fw0(r-lRQqj{DAh<Aq~TL2;tW&G_Y{kcV0tF8z9mVxTGudT(hDzcsrw=Vij{S`6kx=OVdm#_h+i7!pO%ZBwXY&In);tI_?i(e_8_D5k);9zg3p@Uf~fJc%LyUs*!K;>L$Mq_>=y3fRWz1|A=t|6fP_391tcoSq0=xnAq55Gy{oQk;nq<<Sp*{nQ^;j`jG#@nrMf`~0{REA&VF_^Chw1hSt+ZH0<&=9f8Au_S(ZecpSMCO5gxv4<oapbDXam0YPLQ20gzbXhm8W5cwi}cs8_`1M`~+|2h!{aU4K92ktl;xz+x6t!Jsgf+NWsgkSLBeC`9@&9pM3m{q+Iiq0rOYYla`z+ytE+uvO6AiZ-Fo)I0&=PqgU<XDS#87z@jjqI)-(#Rm`bql%BjPEw1Dr~V`h&6Zwj|J0o?^tPa4jD)idJ`z&2Q=LHp<l$jcix$=jtL|#BULT*qPdvy;IZ&#~Wu3iwyv~g)jO4lp^obz~o_PC~Q`4_#mC|Z<p=d2%TuLa1C#qyJB+S-;ltD&-*+rx?PoH|Am{6IAlQh_a5~IP<BZ2vPH^5)MVj-xA<04*Ix!t7$eZ1c;0f-FjAC$-Q%DehHqc)LO8J<IHAv4s=tWF>&xs>v6;h5w^;~**@e`=beb7d--HGZt8&ldeVU7!{n%)>0<nU(yIm9aKfJSCT`O^JU~-RG~MsURQezMDtWBNY_eX1=%?{+TQt={kmb^u#hkX)5DDB4`09mcNhmn#IW_h9>G;H(_`}w-GVfS*ETN>-Rx-BQz2ep}crc)pflw-b;tz(>cV(p5XoJe4!c87m0pmE0QBhlM_{06v`2uKipQOg5C>gK1TQj5LU-jLiVdRrffUFrYS@=CZEHpkE{~NmK5d?6b`9}Xf{Jx4T#l?t6pZ?yUTm=QZE{zUegaZ!KCmcRH?Y-Cu@f?G`-o>DlCL<C*QCU?#omOFC-<!XX-Dw-dms+cZB>n`DY&SR0~RA<`vd<jjCjh9N>WDP}I1}2b#NLsT-Xl&OWA2Am?*5tql1Qfw2>-m~aGRwovn&1>i*~nr1r%ZTq5R;eg$N8!WUN@}e5qKy+yAZ>M|oZkN3|OV?evm1$}?&hk(tjTa06Cx})`2iS%2Tfx%=J>rGVEWeQG0Wg#RNp0dVjg~VMAwCBrTUlqpyRCfYLukHX`>+9r6IXnQzTzVIi`(xIy54$kKxZCB8XZLV!ju$DAM!#<`)!Ce9$i|W!iD+%bxEdKTL(pUdJm(&g=D{w{rFd2{oS?}CHvEUhC|(5{ah|tm`4?xP6AvmK`*XoG$_NOB`Kpi!XV~WC}^Xvd2I5kh`pnERRxbRb6QgX*7nJc4$)=U;22EEvR%}58wG73hHP|8dwQ2nP`av*a}ZZFjK(-{8n6cm@=nM}o}46WygrzZBVatR!THqT#T*SC(3_qRzG3Ii;Tc=<-&MV@#bEzK3_k^0!*JpyUkxu;_Qg_nAmWY<EV;jOFz0g+nAOUQ6mMn+&ft+Xe0bsdKR;Z0{Z5kMc`36y3ySZ%*F>%WNkDZQ<l`jYBJs1dWi^EO%~5^zXn9B##8Ti6k{XDRX7OnQ8{eP`$J;R7V4$(Sv*^{z*i%r9yQA`~(dF({FX)-o?FAhB5`$Z~4#zZrRNHN1g9lk&b_*(We@ypu1y*G{NR)3Fb=Cx<V|#6<!{LQ!`lxH0<0$^81o%TI-BVo-Fmx(-ct^Y4<OST_z422exm8lv*4s)i&J|@q>(h0kHwC<0O#d{6*qx40cb~J$SFB6`Pk0mBk?vM8Qp@mw0M%Pyt)`?gr0Q^eHEEhpFlaPi8uHc=D-Ev>1%Ezkpi#Da!u_Hy7o+kmwLV+F5q|UH<-}ecli6E2lbi{AP}cyt_9i2Wz^<sBJDWShpAD(-=SLk;0wUVoevRGXnMpI?^ZR=4x0%34E6vYLo1B_zxZ-q=$1pxEQjn+-&j(~cVL!fFzawmm8ohT*YQdQXlLB9P%jfnjvNnccT<rrQ&x5y=;uRM55d71RZHYfAeYv5vIll~29?GSPAP2Re?V3L7iux{xSDZlH)@g{unyzJJHsnlfk&!z0n7A)9w_I@X?IQmrYL!Eb>xsh16q1usS-c=)it)T7#LVFItjBe|RDuE3|01;S%XByE@l13N$&gqMl*b*nmk(*M{Ktenyq=kxL8_Oz6AxoKq2T^gf&xAgZ+OIt-8i}!!9LdeMEnz=qnwD}$6n~AJk`Qe&*Xo=FyI`#4qDcg%JQJ}D5E_xMJwmaP_d`~9O5z79yBRF)vsnjQhb?XvYq(~F47|wpRpw+j>NL>aE06IG>R3kk5JQzWQf5|*hSSuw`{aNvBLhR&ZlEB)w*b|_3HyYS7(9=uV&6YVvkbsq-Zt69RJg%2us8`qq>@ST9b}kV9(ZHPv|MEpfxX%8)TqFjS;DCYZa4STI&kc0K>*<^zB#yYqRNg3Q)RC|I!pEAfmUalDAYiSr*zyVjz*E9i)pZpV&a9?f8qi)Jfu+Nky}TR}y&3MkF3LydGoM*Daus(xL`u!(;HAb(Ea2LD<N3FJLk0zt}3U+ci~FT7L+U8~OYm@C}qFC8;UQhf4acDuw$(mSGSt(EqhbJ{--CkX<M819pP@nQm#nLBu*x2OZ{NI4&>zwL-LB3M;xd%?~XsRWR<sMo<xVLg;`S>BT5MgfbyCV{XVr5rt$B$%%q09R#Q9rm^Q6f;=<F3v+Xw`~X^Ll6L1Ra11FXO*e-!Ep5Y9`pbHhtv?Vj2V~iEXisSdnexl(AL?ZbdoFnL2*Ecf1`G9u{e#-u`h0j9$D=)yx%ruF%>smWK;*y<8sQQuXo`oPB>ccIQNwcB60=K1L7@B)B-j9w6UME?D0VZa(|qUhiYlOk0Eva=C6?Tmq&5j-&2YU%i}TVEXS1dD3TbE2SeL1zjBZD-*RSn&Cp}kSRnZ~yiz#`O@>;M<xBQZcIG`f63S(`?-<t+3o5<eI=m0Z<Eg}GNQaSJ@T}`JMWyE|!<L>)Tjf8nAy){fDF#$ZptCzm!zj1X$9F|7pI*3|)3`f`<_Hsp)x8V1ZftDy=`4tQOBhkFDa#NwzZ&C}p$4WDZc!{5)lizZmE3ciq?f9|%R>tR|e=H#5DyEAL-7OqZWBU<fDB#Tshpx^sq9`8ED0850SmaxFWD*|uhsi?!^7>sr*sKns(fh^3=1c%+a!mywE~NMCMiZjK@y<Z5j&MhLoGtgl@8UJ#yaP9W4%QFOm6sDDG7Qp*^5o$aH&HLOVNO*R&32j?V$o!UcuiG5<;F{d7r~~()>aXH9P6qGBngipcKn$;fbS&kilu9l=5!gW5wNP!*seAbBD6mcBs8UUj?!_87t?))lh5#harGeiRbWsvHd^~T$t`KwXB)pcB<}3(QX*oUxyD&TDKMa$RQ&8n_@yL3ARmT2Yjh6uhUi->6uxy4kU1!W`n)GeWmzoeNRi%?utDQQ<mE0ILBj#8AcT^!3n0<ufA<J6QW>kk{4EOmQ`>Dt5q$80NZngK(^j%f#4*pB#Bdp@GN)l@m4+OlOYlF_5v%!*?N|d;dno7?{S{(>tG2<2lMZqSm@ov!!Lj)4A%@{QtJOJQJ4zsvCWeVeVYA<a52zUD7Y%*+hB+jwrW%dC{mKl)PE~qkXRZjJCps)wJa?2r``ojwaOWj71{kP{;2C~ooE=@1T^Hj8r%aVsLyMTj0&SR6sslfaG)lti$Jmt;1NB3%NXJ81I}T~H@M(Z9DhJyRdhkvsqE$^TOkwT_IrEvV%sIIC^xev=h+}8`o_gHu5$BU54m&#G72a<6TViq9!bBL#k;B1&N}xHeN~`k*LuOI7t&M0sZ7_FX!g)Qio|6Qc?WX+1JCaO+-3TPXPhK|uBa=qyrbxE^P$vXrdQ|3=j+YF-$V|*HKo}qDok-S{hp0#xHJ&60cGOTSX%rr^A-uT6#uWu{B1Il65K+UKfUY6)G8czZ-a^vavw^cOERvakcVq(wfI$o4`GExjf;@m8=I)EJo}fTD*-7!1nvB}1p3g3vR#ZatM&)qB+v+*#jbanFZ4t>;Y0yY^FSk45JrktEDc>#@QIQ8wcPJ#!*)a|~pgwEu)gHEnXW@SDLGL@ARmdyU_8e?jk^c0CT|*(E8PNFHErv6r4XrrmW^LA;4K!nlf||ao8!?2@N#Kh_e{=Fe-G>na)}4@CZa57&?P-U!>asI0ekaiha2j5d&j<j$R|W_u2kxSIKTqq!7C7}_$BgoWP(OZ&lvcj17!Z!S1JxZA<%8sc8KqT4hKp6E?&)u8V0&GZBl#3u6lWG2AEuK@9i2WZ7q95C!<OeYlJ%gr@vuGeYc*B|Nh)Bb$NPpHmiR&~_UPgGf8CKq1sW+qS4yC)YeQOol+9kC0hQK>HZp6YR()60TA}<l;b48n&q40wh9{coFm`Ns|CRPg^#fpRw}F2RleztP_nnF?lS$hL&xQ4x#gGffoM+yyf!kvXLPCNn+zlT*Dyh<lL3Tl$O(^EMAm$8GZrZ+)jA+`0k7Zt>`r@K_W{&|reEZto!hib1z`||eiN@}22XF!ep5?-Or>E2Uhs)EpubKL?Lp*>~Mv!LOmPk+|tBNqB&bj3wE=%%ebW~#ZguyOwyPeAX4MkFp+<b6uO4kp?MN7vkugnG&Tu`@h8g%<-iEQl+igMjmGvTHtsJI)>u3I$u(Xtz_RaTYY^@;17NvSiISwr)91Szb8_RGa)eI(ly4ilmW+kz}AXVZV|k!g@o&X=+$sl42<{cY?UUNtNDHPrK%-=z&fVbg~Hhn3Y}37kuSW-cC02KmV~(wyk)WDtOx4fyzr8<6Q|sP32wKnMVgPVB;iV9ZS&L99p%2Dj-dT6tk@gtO@2M}Hj71u-|Cg)N>O0uj-wCD?=77M_DHE)De))@$jyRXohfZ~%OFp?sa-B(MWmn~)+TKdd46*-HnAU`ndf$q>m0G%4Sbz5xPBBoJFww47rwblHG^?TEJ@cv23w5`@x;wb5W)!djSc3<<RN)~sGJfo<idqJ}h&vTK!GZsV$C;+3N{YL$$Qs2FaR;7kd9$|oENJ%ui+y@Fu0eoCm84n{U3pW(sfX3h678PMOnOhzLXTJ-i^Q+YD>H-gl&1_X#d^8Nl}kQhMR<n{q;6_k)ud&ayJxUEu5r|L>>Mkx$Y^bP>^k8dW&j183Npl!IIivqf=<hoxRSOgwgxSxR~7Mu<VDF^|24M>(P?d6cpU^Vqn{GnDkxz2~uSWr9`Tae{z6V$^Z$&z*DUAs~}<}cjcc<MVPQP6h<vH>#&8PHO(q~dQvCg#WPVLr&z%l0s`gm`G=3*OqxQYX%J5d<z9{yIXKsMkhWAt+5fM*Y<$_{(2$Voe=WLA};*zAXaPJ788YIy4d|eKb>XKq>06mNMX{b;1l+Ow8NrYYJV}64O8IAJy{+GK?>LfF+&54HBK7$Md*j*W7#nJ&c2<mZ(||K1wqR(sBk)NS}Dis?bS&^Xo91IOSP!ujb7-k~RueK(Qey7#-Lnn)hcC^X$VUbMppTIdGPr>4Ik43FQeD^H-S;=Tr4W6_)d`nsy$Oke%;vkSV<-zwjZy@~$JD-4~8UvIWim&TK9lvUpmn#e%yP7CZIe0ZB$Kw5TJm+fBTql(e47BR0=qMo8eKh&Efu7(vp3*#ka?+%!WAOhzwtLBxZrnfHOxa=3-nGRZ##=;>ioq#CrXJ6{2Bt2gIX0UcdLlkzYM5^|ENqSw?04wrNv2clPx;*ZB2o2B+tIL6@&>w-9lnBhloP-Sme?D=rr`~rLbOT3l^cRO<ok&g2#n7I=Nfdo<PMSrTxr83ocJh+*3hweU??$D%V$_GYHN{GKg-f^%1p%f|MPdoeFHT)_j01)@N%QGlLZr`7OS1b93PWBrlMLt)jD?JhDyj;L(L)TKM545PrK%VYBY~Gr`>EC{|KJp&0V~^nczSSEJO3{hPUTR4^bg`#N<I0=V;spF{)a7zpKQA6Y1jf?1Te*d|N<d7psDM}lXHbr>zYdpZ6IX=RPPt)m*%j)E^Z7?PoLMdo@eI>H65=n-01NZQ$gxZF6NGoYY}#$HLsL_^ZVr>(h_o6h$iIxc<p=9{4KuR#Z;7;KythjvW=60P!y&XL{jR_?--B{av)jIC*;S6~CLlGEgQ)Iqp$*)78rwTlN({nThR+>TcYdg1%}}4^(Vr!`x3LE1Po)8)T@A@$xVm+E4s)Rmo)f^v#YNNk(EVVo_Kn1XFla*twCZ>7(zf2`_h^6iv$|+HB+~_>qd|!bKz*X=uuxH#0EHb`vR8}U?`3rrk?AzK*(OhlB_9U-QbdeocI2!>k?)^$uE^lN=aOivTf2JQt+{djC}Bm2H|F^=|6JHlHpXJ#DeyHx#Ub2tts1LVqQ;p(<e<K{naqJh$VgvdRn1_hIwIeDbCViBXp&|RHXQT>B2H6s;xjUB)PXzSbe^?$=Jv4eMIbAv^0gvlnup+V;~LlrYeC?6_nxp1ovbCU-p3)Sui0mxk@o`hU>{2nW;n0f&^CZbhu{6n3vLx#d}NVt;+$F#?L`>Z!QuWOkp#8q+pYHe3k9+uI$1odK*OD*(d94kjq{d)8Gog+h4nHH?RC8MJyL+<XRghD<N+>l>o<@68byzBmPKYZ+#FUbfsqUhd&yr4OncWCkBJ~ON+%OUa?$Ki6WWS0oH*zTyHp((RLL!h<*hX6M-_{rc?Y2dT}ji}(1<C_Pxpf0wz!EAi{<{CP~WIsrpC*1cho0BOA##2a(xr;ayDN2F&3j!{e-|wpk%!}D26u!NHi5geN0-)vW@;HWz~?O{bq*uyVurhWxG;`#RjhbWetMU>kfgu?_@vEEP}uU3z#|X)Dsw<+My`W=b;CP<h@z^_aR(pbsf+&4mZqMK2(uC^-c`-2TzUo9>N96Y`R)5|B(wW$%RptG1in>`s`lYSxEonbgs{G7g`BL@8+^k{%v;g_KJXE0!NQSHYO7mnWWsT0eoIGJ*mTwUSfd2CMmRr16;7GBvX@L{>~iY8>WS$G8~7O`rKhx-hQT~`N7QguQKBzTH$ysw-Ua>#BC*+8B{e_&z{2N9(tqm3f|D&?ToTWZrbibb>_nT<cVce7ld`fA;R}0>?Hnz;|sAD2lO&+^`Mn!#wDB4$G5IG&m!z3!$<e9VMXVIAA#dkP4dEy4GG@>L~IM{+fWKiL(f)gRAOSn{CN4ZRORrgbTAceU}2okPdhd+zDiRR56orS$<qq2qMFg9M|GSDn%db9nCFC_jId+E$<e4Sz^epq1>B#oh_?EEEJ1#^rQ;qI=QVHzYvk1vV^UkJXUg?K+ZdV^iN{)S8MyY)c3#hvJRQlEjD&;})Cy=l5OM@IMr;6FqdCnRbJw3_bJ2!smt=pgB^#9^o(7@$YWW^2^7msO_xhP|4VpLoZQcTlM^>K@nBcRJ_L0a@42s$(;Bz6@*|tu}>`7&iY@lNT<J-b|ye>1ml3IjTCL<dD)+E?a5j7-mkc|=#?D#_33w6#rY0H>{Ia1_55a&WL62f2>6rx~3V{<V!n{SKx;=8s(e3uBUg~rhSOlBhUsmszuq<F~7(^z&bg;{{$%V0nzZH$@O=d^r{48xI5qj;q|Ve#HD-rFTG+}z3{q-D}J(Rn<$l!r6T;N(;z8VzDs!?<`|nII=zAsDaL_L;<~qA+}z-eRi991f9`A(YgrzGO|bV1(aNWNJzxMI54v#Gq&Dx|Sy>&wsnkTHa03qRAe9snKZKH}6VFE~Q^~Y<jjH)*WGTx`#L{UuYjpUeea=9!bcmHX}hc{4DPO4@`=~Vw{PJHS+n@b}MWw3a=ZQ@}KItO7QMrU`k!J_AECvGhxgDMiLBH*<i5nQuMS2Sl(-&f6jsy`_c)t^SkUDvV2h5_|11^xuN-4`9UJ3etLdm{FQMwn?B=Wn%8Az3SjmyPOVxSS%Z@$jxT}`NCv@ggr+epBi&{)mIb~;KjLH4V(-RAhpI70x>k3Q>KmwG$o0$3M$o`V<lC6<0d8N%WuI1v;EC<@+JV^kk<#n-l~lWnY@@_;5XZjP*X_IW!zoWxynXWc)bjz7X5ijC-ASl|42J1fU{ECE6=u~nG<+sU6tOt5^HHb`IwTJhkksu%KS%qnMJzqyH{%J(&mEK&1RLKFd3w>tFzs{-MTDt<6#m(zqw*5+g3K13-Ku3qb+)K*yk;MJ*PLEdc~yTtLskM(gz9Qr%H4FFQgw@#*kJ^q)-9g52)b5uaP=2Xyst^VqwpVUG}HZNl~S%Q4~6oCxH<|u3(FU}HptpcHx&Lv{O=>sD@CDd8kUfA2Otx}86Dx_e#q|r2ectwet}mozYZ4MeyQ5xUh3jwVD|!+{U%cbVeA4Nxh>DtV-4s7M>&(N)M<Sbe(3B@gfO>cy2Ci!@i<e~FJrYe02zu=MqO>2`r4Jh_AjR5siN9I!ILCwVhrme-wU7|JyO?tt>^^Sg!l@k<Vt@zuHBJ29)`LC_uc$@poe5=G;mzo+P?ol_pua&4G7@F*6M}vWj)q0XsS!cN;>U?^$yLn2$*fH?cBQ;&Gx-OHT#MweqtKWw@r!y=BZQ(cbJM`8VYU?8;gaJqUIT1pKl>*lr|76n1O{`8|(^MzwJGP$T{Eph^MWdX!L6qOgEZliRA&FIWL9aKRUc_dx5sk;6umlP~+TXbQj`s1R%?zG;0cD3#lj;HB+nzp~cmfuau8h01JH^6&<_FTzi(j7oyyWwYM^98+Z;W{|w(^&ck+~-@5O1*zJT+zU~{E;oAmREgR5}*$QA(P_u+u;5n`D^LU6o*(CN^x$@Sc1~pEQ>0_WAxHFXRpVILGDv7~AmY@f6MS7C}MYRA^ocMzZ^)KENu_sXnwJ#bJ`tiX0<~?7~@W}FiCO(H%a6x=X`+FF*3n&F4B&iw@=$c&t4d6tWwRgCPzCsrO=ZH{N_swNO@u0_ke;dtqqW1o#_}sev1Nu=2^*&3p5~nHew63DgwT8`s!m%YYT^*fpf+e?2pv~=@BLV7--eV17Rbas9by93fWO{>f)0ueE!A69mON!NA=|czyS=mx`ShXZCY|e7Ryl-5z5I`gJdKy&OK@?<?JuHc%oKnvD-k<YRt^EOmWe`yDYATGMJ4mEITqDk-JG^a)vs*Cn2XWgFfJ1c)E|Sa~c$ysG^2&LXr_-<^6Rzg}-L@{E1zVOn>DC3h^hb&cuL^&a<+=42#e-e{3!)yT<Ps8Ru(SSp0Ntv#t!PVkIDdswoOHz<OTn4{FV0ZVz}s>-&Oj)8S%5Q;s=04Z-=XKlFHR-mrW6?(W&e}uFxc#$=h~T6;txhu%g!=z_2(@R(j+FJ8sl$me%}RPuCWJ9GKVTj<+g5Vi$@1cA*r^8Kr%^iQnfk9HH9P~Jxjl<C_xfk9V?zp)q;{4MJ6+D@I=t4&&IT?cqfSGEi~BjV>=ZNpr?emE+Ua<RHBvtBxEB40WTgY-CUkm(&3d7mu4d(5VWyB{@w1<mGpj&s7$VHb~oGvlz@;ThMBe7_WuM$o8Ka4MVtH9loLQr-5}&&OUbu%)6B?JL7gvcZ>hhN;nnUgeynanGyW~G#xIKUMf=V#F&*D*U&tb-u^co%uTrZGjGp^$wf*6?M2rw&rhr@VdU9_(fkOTrs-}kveDXJk57n!};kOLj>B9|j`2TokbFf72b?``P>c)^;*rr<<>vN*5s}EWdS1D-yc;PJw%{`mz$>WS?hTUq=qNtFvE?wjUt5Uz8M<6}hT!5{zx??Fjf6!a}5@nD#{Rc{yH#1FP-(XsH56;cwaDB`|@I`=w%uoYTFBq)2P7#!Uqs>?h&683XbLL=Ce?n&eZPu3+YXA1<hC}3(Hjt@u`>?;|?`?4u!(QT$aXM9VpSdIgq<0JN!01x1^9AfO+{Lrj&=hNYH*xp^34z){yrPj4q|JKDFvOb5)V1hGGG*#jCN!L--vGKT-HAkhfrE9TgJhs<@0I_U<(XgiY+CYi?5UXDm`Eeoa%Xyh=Fk$OZonZa6^$@?inK=fliuN_N(ci6k*F%3*Vh{6B2*UvWmtnjBQ@e4==ATsDk^#s-@YCcFJ;q><}67ybIKy?0c{k0w<Ldu*woOb(tYu}-6SUxa;c_WMAgNLHeiI%j=kZREobpZh-A58mRGnzE=~X|_ah|=mgu{E>{J073Rw168vcW^p~f_hwhma1v5Mz3)9un~7gc)wny<XERQnyOv?g+*_PMFnT@`BLl=;X5iJ@;5)3?ilVmVCpFv&N6HrDn6flMKQ9@rkGR6OmmnqX_eZQOd>VHo5S;0G}?ZdATtHwye^A4wDJmL#|ftsELf9Y59CRt5(R4|%<)!2Gv>K+*`8WsE}X-a7)_s+RTVpTlk+9m&X)&I6@kr(9K?epE6w?i|7nFqG>dZ&mu_v>P!^DW-CbEJ>i1&WI=se^e2O*YW8|25*;xP+ej}Bw2sP=5>k-<||1lD_@Ip6oEjW)(8rpB(E4tSP&dWq9TYVCsc<XpWQ)1v$eXtP@tk_llZ%R7~a7&ZK+1ssm;UqwT2d`BS`A-Wj3B1+}AVCmpC{I3GS8R8UirHF@7zI^^Qva!1w%lkLH_EqpUE_H5HzX^yPAd2dEq07D*^}8kC`>Wh}uL4bqpf?au*@r;H>Ud{tkf?X;LJ^fMAb>vwL|Y<N2}fFDM;7;%u6p`sq$xkQBmGF5n@4DlE%+vF<jRpamMCiX~<tx!>F^d<Tw%NAs3RwuD5OWG06PcCpnO8;FFl}}7xFz%VNOEmM~u%<4LoQ0v^qp>%Q5!#?u9)R-$77oKLD;W3>wWw$VUk-xZL}>7b8@WgAr=+wlh;ZlvxRoPN`Vm6AZ$FvuROxuWry%nTsorm!0jS3db|a~}H68nfH3H77tq3;{8MhA3CY#s0E;mwyI_N9c$I+a*0*f^ENDCig+<+ar$r{S$>6OB)KQ_#0Dh&Fofi+1*RZ*NCXlg{FurT_`RiIW#@T+m$C1!?2_$b7m1Q`j@>SH*0EcwnzbT%HC#f2c!z;0+xi17{9Lu9NTmKb!vMg1X%gj}EDxz*PQNu@~*K)8>+&Zy-<>TqmASttI|h8^?a3dn@xBfipB;sBivLP4cPqwl|O%?J}!b_%xQG;umumUjQj-kF-AO#ps3{BJj0F;MVGl@u?x@?9g}Z3W9N9Ryttlb(VPkGXfpQPPA0*n>w1lo}JX0&(O1ZNRM{_P4Z3;F;e6faSR|aIS(q>n-OOR}v0()m(a^5{^!b@G$LN>mI<io&RLNy#|WtC_ap$rGE!U3Aq#sj*jr5x&xB%7*s_?&ly`~!!dqS=LKzj6q!LfdhaTVk<mk(v50!0L4RAvu8)*})EH`=dV#@bte;ty*Tjw}qXZ*zUwu!?wvs7dW2lec9m#CV*DlzOR>dgUfM=DTsBHZ&1CIIyLfeSmEH}Kq(=naUD3zwL%bg4dh^V!J@)P;Zl}S<;pS>7DE26PhzOX#7sJlT3dKrplWDPVTSGXmO|9;CaKn0e+xKcr@JhyNQi^q9J@R;XSx>qdG-PIX!1rJc#g*Q?CB44yZ1M9v@+m{86jlMW&93HeMJZc<q5J$BrXbIUVU}$2rw5;J5tc7*JPj(g)R{((oXatKA1|{)2Qc29SrayfG0dhD<{8tWrGS(%XL3zyw3@Mrz(aVE`%Co4BIxT?ZVuYEUKv0K@g38tNMPYwND?wvtoA9gf5oHc;qZ5(lut$RyvO|D<Nxw6fPCe+M%LNESP5R;Y9ThJ(Jmjzhf97iVm>+vxM65{zg(gC!$snW}kI@Vj@N{jbbxv4paFT@(#*8Tw8M=IH+lVae8PsEa)dxT>-K@l!Y@K7~rb(#7A#T)i@`-L^f~NQ;`IaK2t_y^TC%Ml`AZ2O*U17K^2Qh2GMsIDQ2e&&y^=Uv>2=p5@%C*}$vR>?+UBf1;f>D_C0X|v~MFjv-L7H@lWrdJ=RUU*fV#IJMpqn?gJa^vqEfKxhDe){Zq>6b5+4uSL%85o~)vD=*-PRnRz0fs_?OJum5-eG6>lIw2TMmr3r)9q8o)gc35N#bLLU2#J1R#uL)CPlN@hD@`HLpJI!dVT<mCN2ST)|JrT`qgautg%f+{3SYBWJIDh7(`@$Y{_LDHA-r<@c@tAfOrF%v;DrGN>vi623j!mRnOqTe^-s24B8kx0=6{&Tyc6*gzvsjKW48HP;k4Nnr;v2OT;PTc_^CVry|?M`t_l4pRQTkXJnlA5E{^c#<5FZ=<}viPLV%Jb4g-Z?8mCH>jFvm&>)I&C6o*tCD~@x@&}Q1|SYK0w;r7&j(jJda+vOYB5sJ`6aM=e$eL-a|E?aS_UXS0RyIPUQkx!*sW8gi~gqX5y%V{nV@6=9Q#+A2SQ?u{&SU^SM$$o03!rNgt2u?$Pe$lk{AB5RSbKkSY+4vvMiB3?keofkF<v+gd(u_)zw)_diZUc=Y`+x+Sf-$H;<e5>;$dOONv^!D_MredDvuu#mmj3zRVMqv$a}xtd|%8<8O^(@3m^U?N5Wg-unYIYSZq0>g1IC=~{GI6#lV%07-vf#E>&ChEsRzrdccR<6cxo?0ERx>t9lFWO$tc!ld`aio<_sR-viv8LIf70O0VpEJh?hFK=NA?Qy)!e#~2U#J<w`rO{%<JB^=dYA?a$GpxJ%q^(1~wu<7!c*WsLNP4u&=n{BfO)9ECnv8iAordDb5RaOz2FsL@g&DDbUhTh}0b&Q84~Xt^S1J>OQ>MaA_F%^g0}A(7Eha%kLeao38{oNh@wBH|jgEI_aZ(j+E*4V*y26}ta<{<~F5eLxocLeBo2T^0+L4ngRRB7mN#a9sgDK;HP&i<~MGP|rTMw%OmqKkh``||jv<##;cE6Tovh6ZVuA<&{Iu~=^t@-v)GdtDZ8*Lt)qBRf6`&b&`lrza#Z4rU}#^@U`6&*;HPh){Ekv)7`88U8SGL~R%Zu>n)k)bRA_ing?67)I?Xor6NmG>TZT<n3Pienp_PYHDjpC$|NMlvjh>FSJMUd;5zF4Lb>Qh?;7SYM@sWDc&x*Dq}rR?KH`gjY@)9~)1jTCP3HPQLlsLol1c<6zI~nb$`0MtFbdEv*mJdB$bt9XNiIo3_h|gsCzm-*%%de%YhHwggb1f`F>lrUUp+RgmA!6`YnUDa4l{pa*|L(Tu$Cgassc*|M1Fr6G-(kh_EsgNIbzm)!=x$-0%s5bDPRAXV(uA1ThQ$4$3=o^h{&=V_N5<4mt>JNb?~p~H)<e7AWPg<D?0FDs-Y-jkT5&m7GcT6JVq=je6H60BA0QX-W~bnGkZ*Zk%MgtLazcP`w-&D6?*efVv>m8X#S*Qdh(n8FfC?w`b-4rs%ZtH!2sd6ZcR1QfYQH-RS?m|_AU7tW2AYxdXg&4;}hd<I16f{%aB4u$`&JJs)z+#>{K-V`6j7?7Y|j1Yx($rA)TtjBP8-%|_sk6p=#SJMyUr(}PrP;f~UE`@At_>npFID9W2zoE2>ud@Qz#bf52q*A}rkTU<o@dj+Y-vZmOPLS|JtR}fJ2-SS4?y4u7um_9TcP~>Kf4_33RbD5WCb`$<;oNFRr#}I)ENdNyv;sVxj6qyRrKd`ma<39YTxkJqxw<2Yx-YAEI>UEKO7bq>Z`@@%u3;68y1ZGl6pa1@${8|73)Oi-h_IRhGr+I(=<)U~ZZ=O$RNKnN30QbB6puY9B+`?@R+g%9C=Hz5el>VID$0%DACCyI#TzLbWG$3rYmWX}n=*n+IRi0$5HpSgxf0$7-KX;aoweL(#~~KTz>6q)gPD|imQeb52Z_FDJQ`Uo1gHo+zy+fpEWH}VSoeBO{Jw(p`-o<fMm`({JV+J6wB*ws$MIFjhbs2M*#$XmJ_4lT33G9&!@^3$;^#@Ju`HSZlJ)mGpH(Y_8+++5Fy*XMv@O;nHdKVq=5UoJDk5{axhV8%%R!0<1npF-R9!FI_J!WWK%*9>=meplLud}(EWcDWcbZjO^MF~&esRT5U$!m5LK{ec!EV9?#2Uw9S7A_!a3&@?bT5KfgtGnlQom^xU)2^|UN|rwv`IplHd~$@&7!fG<3~7_$miEVs2@RcN{XKJalX;Mos06V1PuP~tT~-eMNOIw?P`KYO1|sjo88kc(BO!dT-B(J!$w%Km@$B6@u-${23uiKUaKDKp4^{e2Q-%R;ou<b1hZ#byM?P-P$0o`tGLg6yR+0E>HZl&aY4TUy|#4eoiV7^3xrco#H?uge|e$2(6rG*vW^)xjO&>M+Op2*q3aywaC)dnSY&>~r4+gZc*uFsp3N?HbjygsFVYaDojruoJhEl-uR69}w60Q70Wt96yafTg%@P^%*2mT4%BxlkDlYHC962MAW!z!hT2C<$9H&zR&y4aieZy1gQM|&p`f);1Tciw6`@oU>;1u%!7WK{G>4kM#=_S=FSXZK9o}_lhv#v>m7_<fmstaXdO7^+?aj%sL0v>L+0mtr}WE|}KzI?T<2bAfU4NjFxFrGl$r$QPlt@QYs(s?qVK-HCpkRcq-?eo~8DoFw=i2FshVV|iDbX8|_RPa7)silgHtx*ZhasV|$U@ndOics&e?2}NJoSt9PX_NMfMya2Z_!_(9IH9Qz{f(0`aWb5>4r$`ArXRIP_+o$5#}x>jvtYCfDlvmjkFTGGYsqG-;@8s8n=#6Exjj{k=S;>(7zPA;6rlB+o>303aoYmLIh<03Bul8SiTk-QQ(#4ZxW!1uF{Yr)dd@o=r5024!yCh6pA0~%W?uC#WvE92(6M<WHeIK8GzjQh4te;CKK1?pdOwAnLh!l5Lj)v#c3^H&qD<n^WA6$XoRngRCoR%CG<7uGkApk-=9fC`T7^|cJ4=BBcJMGzOxZ_+XFYR_0T~AEKJLbg52*$Tm2%w4s|Bt<kc=bgB&TX|=8|C1{j-O$oXh)@*_k}lE0`5|qZzovIq30JrAi_=_=OiSrfu@3hhEt5BeE47fOVjL(n3BFLt(&4kYdBMIPp52p!^3Dcv_$nv8#?Z^e3MhMbwODQJ8qFviIn_p)od5PX{{yfTVK0A8(#<d6*#rSUullN6=KZ)a2it0=zs@zwhCaolKr4;m0G5$uviwN#HWSUrJ~=lI6h78re@|_H3@-8YIO*-avYNSSJ-wEGVJK-)Y_ZoU50l)=tJB<iK;ut<gXo{|DWIk))z(WN#dv7F+@xao1BJ`A0p{e*c{JIhS8~3R>FbyOqi^<!4AGA47l7k^-WA?NbV;-ZVOo<(u)OfWeu_C4)=edP;JWn$_2;XPX>C!Nu|flCt)nvR`H%zuDD16|HMN!UX<Lqx>kBm*eq{sI*|)zUeX3O!x|=q(Epj2F;OVn#*X{O<qKjmRc^{8;8@)$&r=<AmQ>uD<3uSfo0HbB&12KWdU;h!M?d*{))<(mo=01#d`d~2zFIuLf>v<m+RTwp8ggQq>19@+$cefLKIL(BgI@N=vcL1d4zf9i43KWemMdFOsX|In80{uNA?E*CKUL8;oT5*!onOrS`@3B9o7Y6RW=8Vn28nvB6(M=xlAXF^DcwQv&7kK;427Kb%(C9^G1b2NL1+<rhwsiES_XGq>W>45YHW-a<eG@m8;t%>BlOjgs|eE!tz0p?xirkrdm+P32(_*a)*1XXVtf9<7%q!?7C>|jNM!-@a}>S^($(Ws1gH{@ifc6CdUrt|3tb5`8UeliQN3yQ|~s-yAi1oJmCigb?SB@ito^z?1<<_>R+(Wh3NYX--EtYIq)V3F-DVd%ggvqg+u}pc@fMZDHIxswYtL$#A1nNCi(_cUFlF`yeCHF$?d9>Jso8}086%7IFndT^Li%X%*?RCM(FNC?;*UP?iL>2@>MktRsSfM?T+c%eHP3rcuII;gw6o+G#CWwV`6cV0q$)xxwo7#w@9(mA<q?WTC2J?p??y%tJ86zz2j^(uz2>_!sVu0IC4pJXD5lVY0k3@aQ%gqI7v-$gtc`@t2;OZ<mf~8J&}p%BG*G28XgBu&V+5)Rf}P6k0ezCpSdd9j@?{(OU*2!;f5v-=8^|8q4rNiv@gLhfL|w8=%{GpzQ&6BLh9WJhVRA`In;s1qK+<u4wA@MR;M!ot#?`?=0{#2aw?_p=#U0QnpMUj^v^lnqy3k-r#(f+d@pnJwTSq;l?n1PhXy$LRPV}JGSiGEgR$@iZhjaF7`MLqaye5&RFYnAE13Y|iFoU}bdh}P-LP}OEa*c1k)<{ViND?AO{5wS-R2TGyguKc%?K`7II=)U_Cvj7Xr3%g{18m5`z;Q!z}$Gl2d38Sh`%^84NoutbxeT+@>;R|EA%P17qV{@LlB*@91FLC`mURc8BuYQgD08z5L)x2^d#mA9A3p_E)X`oK60n^?|nZ^C{~h8HO-&=$&)?yzDooLI0$q!h~F9?xXaz(9R2t;uIa~Li_&Du{$28(%Vjbk!djIQIVd%n+74Hv#r*u)`S}PhGkAqgJl|Ee7insJX($nt(<OOACoD=nAIb^(Ah6GaHO<utmMJtx{vbn^ZpKHVr%nR!31ytKmB&3d9fe%MbHNx+scZ(XA8Qn2iZ((GGSnB5i!3q5pWqm19Z2wEZoVVzCg9*EXK|bPy}$K3r#h-Sj5Z&1K$_8^$2HtU9+8?YUn0}#BsJ%h+w;<xIWeCmO;8BZoI_;Xa2eE`^Wx$@j7aAS4{7!9Q`S5^$VmBS#M<$(0$+N|e8zM~egG{3%&Kfw14#Qr`<yv61D#El(95A>5yq2h>cXWAju{lWX8C--;shH@FChn8bjLDS@t;>TreA}4<TSxIximY_24unWgKF?VlYn@p52fa<iU4atD7Uy%*rfnMwRww-&TvoJ;FOSbdxF!~?&E-|c7y*;Gl$p9M<s>ur9n3kY0RK|_o=*4)Kz}dJ#>BBhzA2*qJ79QCwq$o=s7<<aIfRcxveC`9kQi+@3-^PL8-~FZQ8vYAp%7@Yl9_UY(LrJmtJQP(xvbLA_cccdl7&2GEv<Z*2Ks1AWEl$TJAYTqz~-Pl%KPgxygA-S6FZZE9<OCO`*PDcQR9z=pHJQF}R+f&kVgum!qK@ylc0<<B;WIs2n9$y)=?YtC5Nv@^Qr&T8Yk0H5~xX^__hb2#x*8*YmITK2+(1`hsUP=zn=f0SG!)##($IXS8wsoz!MyB>&RumXV6u$p?>l+=pnNfVvr{<|9ozHoJ~Mj!}`p1zlV>Ze_sHz{>O0n&+lR0$;4Y?w~=ws<7=MN9!{xeodp^2_nW&jZvPa64RrtCU}wB7Y3dDcNhU#sMKIzJb-Yn2r_RU92M?R#L}CK9LKdm=N#&ifcIm9K%xfL^14Ev1hhN|#J0*LwEEy5dqrRQrfE*<e;B{U$F}PiR*Gw&&>@6qrYj-=S_*z+;Fkj^YE$ae+TtO&jhS4Dqu@*g*WSn}ML`ka$P*7L3!A&&TZVLc!&%HkGN6kLdfR;&Lq9skChr%pg5_qe{3*%vFXmM4!D35AQ@EAer)SrB=*7ZH%yWmHB4y*eG7f|Ha47Bcv?r^o6Mkd_R*AX2%Sw2U9OFIk|MG)Tz?{i@(_ol<KJSX?asd7{+zkQzdoqAF=70$<$i*mNQ9m-?^Syjz4WD^lq|&BnL97?A2#KgnCyuHKgdkPpwjBK@{}ATy<<(lIR}#*k$iX@9l{~h(a$n}~4aC1@M+0^&D%U0Sr!7hmvkA99EXkQTC^PAbIQM=}a}cr{dm?_Hpu*eNa5uupYa#0FTXzycV)=v?Sa;YtmB1slOXXK+09|R#%W5GaqNLPSP`zXgl2duCGkHdqZ`gkq^@N~joTDH6DC5Mi2h?z1x1T5(v#FtHuG-Dtw6s`ZvhEZ!<MC{EPztGW%)673VABO)BB_Chb}9J1qE_n1eE@0NV^e(S^QwB!<1?>To~pwQPBc7TVwF<E7j&UTOkY@P{Fo7E4)b#2Ed-5s|IstjAe9&FF1Jx)8{UF-5PMWAo)PvHD53X47-^=DjU!pEMkL?O`II|uF}wA`zrE1ztitmxY?c1>*zGU>{hO<W&JL200;#ag?5p~%OaPn71=R7_PNn7Mv}rv3j@JJEohfVX&&`lxvI;5#SwbQDmB{A8?*$ML&2HJO%8mz~^MKfv(a9DM%D#}>)J7@tmq4Z+P;35Lk7&sgdReqNv(75?BUt`YEyz!mziNDQ5g0iKl)sw==5v;c+4As<9C7x(%TJTPbjk?i<UsabivR2JmwNlg=wtse`guE;YJRH6-{b4{+BWnqBKvB0Z99$z51l{qF2T<+F(7|63~mi(-U&&zC}yT!|4+tD33C;z$ODypPG7L8x`now(_B`v+H3DuV|AN%Umk}=?K;lZ;z^Ogr0rUEzgsXb2an%Vc=!WUnq38ELU!sNjvV}F_Ls58!|pMWfK+a<)Zo^>p8L(llFrU??*vfWp2Erm)dB*-*T#n5AHfc=KbD@C*XBTCkB{t+t<Bk()ZVpq0sXhsxE~BH7I%byg`<$Y3FLuIKX`6u{KjX&_pqLbdiHLn%w`V~>1K`|;F=1HfNDZX_LSx0R?<c!C<NAGv3Vcv&yO5hfM|?eiRiHzpz*RGK#Yfl-3a{!h9ei|L`!Bgx#Ig`;Gg;n2%O=&`cxgUSp3wfAo&Km7i~N#oU;RQLRZXL;Y1SBaFjOKPMe8E5-&n@jXh-*tgy(S2&;-tuTUc7Hd8JW?7e>0GL2+CC?Y6>SCA4cm|kf2@w-gi2}eS{Bar9rBo`9bJbBC$drQ~I!sgLgn{g?I!;KfEK>uz?PGDcYLZn1Bt&$3zBP72f=)HsUx*T*b6vHZgkm4Sd|Hv9}8-yOqF({BdKMA9C&o1X?6EG#)g&YORW^``JXNDs(%#VrfshpGrKqlX~CLvmebL#^T3d{6Lh7iqzxT|Egb<m_O*AVBcK%`hoQEo)3<!1F39D@X>ft)b6C2gas$-`Wwh$Qj{{AfM0&02qS#NR;|+VlxW>gPH=im%uitsV!D8T)Ry4@BbErZCVMPGB!eVWwF1Q{x-{`n~v}-i|}A*Z9(9L1@O3m{dJ%_FG%EZuZbDq~RVyK;BDue1nPf#L|tww3^=m|E3|dyAP$r6Z+zvYqi@bZMCl@Y$bYP_qCd;qmaFc!-FY@OkozQ7qa;O5Z8~77gaPd5^iu0Jz|j5q|lKRUN1E+hU~Z<(q$-uW+AcwOxMx4p`fjOgI4AZYngZ{oUzhU#y1$CMZjp2gFw8lf;tp=ah0ULj3G7*jkM_g2_PC=8}?VN{{}70Yul!3Uk>HUn%|<;KJqAac;x0HKvmB(CEyqBvxOo|cipJsH+NM`xCs?oj19#WSTaW*n1v`rY=mN^|BQ_wGUSsx@{*4c;1AJNPi(3J+0)+i%6fb-(BE=hov=m3@q@5=-`&YzDNQfPcBb-V2)wZ>6n{7VI84|@meT#X5z}nbEn2qH^}B})$mPD=l2ZDFD7aE1yr3Y%I2WU&w*QMp0&GH?X2;3~Xvl=7M{Z@YkBKsJ>IZSt0E`4?-@||hU{UTjg%jp(1KzXZ9f1YO^c_=*NfD6xfd(L&n9H-;Kl>AXPQlrLR?v{?%e_o(+(oK%J=i~Quko^{HAZ2xpbPGCf)}~qz{&9hRsBG0lbQ5mmHOI8&oD50{29GfraSsKa^raDe4JdBqh&r!61Z>>vq|fazv0%j0lXQX;VEJvTZRu@jCaHes%!)Gb5+nlBiB^DUdh|TqWx@l_)2q!B@-mrzCNfV4i_3IWLtltClq#kr>n)~77X#M)Wrd7=m#R#vs!LivWWMr+gWwMghJF;IFbxRG@>9p{TY~gPUDT^(nwnaMdpTYLCtp9b5t`iUG3LtS76{Iq-Pct8x|d974L}L+Ert&3=shH#1bR`ua0DVW8#0SKq~{}H{Ayb<lh<xaDxC*rhHxP_1Ty1o8!NJ4UVu_D(vr{xRl>tqVhaKD*@IGR@o`t4-&FX(KNp@WGw0B0+Ti)j=QG^`&NoLjguT%L;|=>$N&D)U_iJw#--pa3-;f7jvt+g$As7$f*NR_r-CnZlycnWaXsFA7*UFXo;A_4&|B~wXHpjWN)SDGwH<Ucw|UM}9-V@ElQ@7ukyTmJocc>WFlxgqtK&g_ZEgc+g)2C%*IwxF8+SmmmO}UCvlN<Hc-IMZ%eZTBa{D00l=K)`70>9V0v(*Rm~}>Pcbq(R_{n+y$S+tluX&<;$D!yg<Z_CvJ0d#A`PTPHDd`l!#|qj>Y_og4gJfM6r1b#oH29Z^>(H*m<8992eb+dMZi={#N~K!#+OVZ(w<(1I((1ir>=GP@a|-o>&T;htf>f|Rwn^0JuHq!gK)uF%pOi`zGAA=;&Pal$1ev$T1qo|C@<#&37mp9Yr}7|v%LTaNTq0zOZMnhj5WcXUY(IQj!`DjS^=#gP>$+J1(3&=I1oYYxVRN85Ul;A>*O(_+Rqk4UY-?03+gn)(1{9s8ExU=58x+@0{sp<rTOH;!lLMa+6&Gkz5@qy<?aE%fhDQ1$Nd7PC?M?nT$*<*$3OM4-w`$bUMSJ$ppWSvv4n9R(t)$s`h`HLH2ACsk8UC_69@|(rBSLTk<H{1{do%eC(OPI5!6Ug%r^R9!!Da6$>6;sWg-NA4g^4&#p8a2e*1FypYq1|J28W6tpkJV&=;?^6!K3S_DzcwW4CpjJ*92cf^GEw@{-FB#L*!dL5-1?|LMgzTMM#QGmOroI+(<`-H1>xpn}Zw6`-nXb2oiT;{Xo;vdF>sKXCNL`TS>!Msh%o;1X(uij7nN4i~=F2_yoXRO~zSq!c)vfD+^NwwR51BT}jCkq6Si7h$qyw*Ypn%tz38m+GsK}+3{3hn&>gHIM2<S$}VZ&Q%qVgq|Jh~2ISIEGYD-Pv6Wu@k;bVPaD`mh@x`<Qi2Oz|3D|b2hy15q&8L`DFhF<@M=1cv{nVm(h;r%zG3b}kSb!O)E>)?8P@PO<k71nqp*Kc|Il_`>E%$)jE3DWu`SHSlmZOYQoNGXvYg#?|DO%!kCt*GgLUIwnP}wB0q^<MK3<~1`!W1p*(wjydy9=UPA5_?n%c|2?LA_qK;6{8^dJgU<su4uatgm!{*tni%?PNq~<_Zp1o&+@9a<wl{jtJj~wAiu6VHfX2h84DP)PZ1*EVdAj0HC1V50P0>aumo1;Yj{CoZu(li*miZI6t3R3Nl32;}OF^AO4NvE5TBk%xO@~!!N{V%P6Q7{rv=v>S7eD2V=Abfjv2L$Q#-dFNhCcjy{EGZP>$M_)MUr*Z~6wqQk0>2T4NQp|pCs`Vby4bx4d2bm+tCI%TVz_apucS^kvP6cKCfW?97buRifrJKD2#CBE44T0uOXfif<V$3hXm7y_~ITdVTnbk_d{kjJ(MD|>Fqjf~-ut&zdzSDrbx*7&Z!x17Ym(qhD2#KD(z>G?i>C~|B=<rYB46@+FR=0lJ1%{zs54YLHlvv~iLLdH+ByF^;b%iWvNz0$|mh6B*a|84xpoB_;=3=3EQK5Kwe-*-W=lC^-Fi^`I#WB7ex`u;H>Z;>SBrnZY;>jA_A$K9Xo%M6MepU$h%A5$Y2CbHAtVdph2nJPPG61VJu$CLlTaAia`^B~ZeS-07l^tTONZh<#ShLt{Wr5O;||FQxlr(M*xj5P&ut>%XQ-pO#vYlWH`(sLKVD|)Gv)N|`zhnyIlXPe(Cg%1vga50^mpAs~!sN<zSm;~)(?xTgK8&I6Q7~+o<8hntICUc=hwX}yT-eLl%E+@)?4;oMnACeM|M|O=bkW55@BnK(sVkoup>MaxS3d;eBniTf*9;A24%W^xn84J`@RpLV{KTCSIUuFM#QzUdaz+xpf_hGZ+mH7beYhhQ|aX4zZ32ih>RJnmD*aBKbdByt0v24@gpJn2=y@B@;b1W&{5AVQFY3)7@UF6=<)?eEA)8M=JDo>*bVU4=^a9&#?2?U`*0O?ex(Gj^tLBebxHQ6S|Kv*J=`ciq_4Y0~?wG3;g_9?0Y=gTVag<ub{++01o84C>tPerP<aih2~Wva02HI(4-hT@08%qd|x<_OM1-z<mJ3B+}>0Te~s+#?c;6nYtInh8^N;j`8|Yw+jAK>~XM0LxtQCEM?H*b?DPmtbvZsoS>|sSb*a{9cM^6n%0n$6k5$kO$|5({ngzWKbRQ9tx6+3VY_Mm@tTFoJ~d-DZZba3VQ*o;2vZJATTFO`Zk_k+?<Lrwh&u*Oc8ylh7QvnJQ)fMz-$2<n=MYNY@0+LQf3UQmq8=x7}YQ^RLdi%hB0I)@x&qk01|)FNI_bBQ1TQY_ZnH8Fk3eUl+nIW)Hjs|YASxBP|~XDuL2YKTPICGQ^k8Tee<hp(v|ODsTBP!6{Dy-U;5S#H^FX|Ij!m(1m&U?CwN5WTNU2EcpQugmtN#D2G;68;Lw%dKJS_8<%(n}C9zM6whM+RC<Goh`&}wEJ^7!y13pIa1a{r`icT^2&s4v2>Q%p)N@9Mjn<-+8mpPN)`%@zjfQg1hF#)1lULryH7zS@rCE9q2c9LXHmc7ggQYdGFs;EhhKA@ZEx+Gz;8Q{RPzI&I#cAS8|nZ#!<Z3{yFo0jm1HK>6`k}8RhMovlLA<K&|9>5K{N?ieqdaE$41lZ1X29Mc-4P%Xc@ByKc6xuFYc(_;{DJau{A6c&%7?bs8tO*Cl8(`KD3*L3HD!bqJK$i!!r%`OU;xDpzmLt!=YpYr2)iRwkYoTf{HJ;=27sQ}aZe`Rv?^oV_fyhR|7%&vy19S(vbI=80?MDAzAz7?vS;p!Qkcy5xfC8a@;sd7Q;h?oaCmBVA8Rny^T{|e(17?3<!bKeJ_Ty9D5CVs6x3hq+w3bFuMWJg)fl6o{qxeKNcg#}xLLEbuARr;cc>X9nw4`?%EG{sa(wt9!`83B;@kykwt1E`TAkPv;HlpxjZ{GV|nb(^#T?&>7w$0QjpDi-8WQH?W>J=K1j##!c&iufAT8c<%WU5X)u`6A1PTUbic(4U5QA@Emyo{g*vjSQb#427andxEeDl9#CII+$U=Z%fJ&ETV<H?|Ug6QmOY8jGwMGf%}b#M?k_hw+qzTv_aJn1W|1Whhiw%MnF*eh0rt?1E@qfG&<ar}sRTCrgR{tMHBKFszH6JhZcU?58{%8_$`ri>o?XbFx|1SO%!j7M++y@%6z~+JDYv@onG}Ly!A3(oQ01bUoJU86;L~q;*Hsf{a$#6L0i}3a!mMHl&LjrQKZwdcufY<;eErqpFVb|BeGz0`k^`Hpj^85Ec6i>lJ4fFh4;ieo#-*WAW~x!8Jq<2TO8c82(AP<G6J`<?Au}yix~Q{QO#XGlezwr&<4h&Yvr4u>ODeDa_}~cNJ>|?@HvoD?yt_x2-j5=)m4DvY!kk*Phr3wd5%#f4Z1F^Q5y&$?VY3uR+Vkh_w>gB%4|#L>^mEE2;l<9><Qe?q#zEbnq756xANEM4#!|Kx6B*Y!hDXWAL%-$6#1b!YN$c7_kjXJ$F+>iI>_4lRt<$)e4TG&8A^xOaKBWeu{hbi=?*C*`Bb*PF)Ttz;Q6NKq)@};R7{xIzi)JS*Ypj`c*~<MO`Y+;H97JfkO)RMq=>8yo#CuXWOaXJ-T0vB?1UH`4PQxKaxn$so5m7x>qyKntp?NRu&NrupkLXb1gb@VyN|YUhyiQmAtnTt)!^vmk_O#^R8&r6o{;ewitf+oJoag6B6)De~MWDVAk7$KkOeB<%^Ae_h-V<wGPR5?uEC;z}bgdR>n62^OJlM3+VVTfjdN3H`X6J=vUQvAeDk8wF-(s4Dv*?R{Xq<9R$U|o{_DE_CegM)wq?|^Djjs0gh@LhPa4$!zw1<84wDSNSvG(y1An99&jSAaC!%WjN57Jw~$+%fiUKVdQ$qAjuD}hOOADDtbj9_b(h{8iak=k*@)|2Rm7v>gSW#AB6gRq=m>J7(*uqUCO1x&CYBPe2GL~++yIQxWl+o}H&upL?lj33nabhGiI-)clkRaXs8zBw$AN_3hK_&b@F5*Yj|M#O-vYA_`CAQ{4bKaWer2jeb-?~Qg~EG)?NhObzd(3Y$S6_BM5(YuUx|-7a_eh?3Nb{qV)K@d<uXW4^l^CY3fbQ{J9Y_Q-)66ZNKFn)G@D;C_82=6(Ew|BiknCJDY*ahz*X&yo)&L|I*$0&XpD!^mz*ega3p<ckQ|)bXM$Zuz{0Pu7}B(6eD<GU1yQ^yf{BcJDwE>YNRafvV06`s`tbzhZNd<8s&GzH7!Yxgi^Jof?I6)Z<Kd8`-)Dm<Su6CGMGgJwqTWTN>nSS;&t~8~zjDD+fvYLj;smsNe8)ga#gsdoN~T)!78||Tfv>nxRT9n)9tGO&)B={V^%>%Ya4|PY+%Ulcy3rJWFaN+%`UBE!^5c9g5!{)|#xMH=(Xif3oQxMf>zX8Ji-^VoW)jOaBd>`^0ka&%_0{!u1fb0fZ^r5JI#G{8ro9L@OOizNyT7FnuSp0fe3T0=O9x>$;UCW#Qx=3im@Rs@e~y(JdQ=qR8W<3iVhZ8}5q2dFHMW<x1t1XDNLUy9K9mVhk~sgyD86aPD4vDz+*`^%t?(BE{JfK3!YuBSwY-JhIhq7IbXdL7PQ2EhN5!lub^Mlj;ai`mD!{y=1A$9UcH?5>z6Flucs~G@q2*@HS5fo<PSg>wbhEm7M|L^;Z2~d0dU?SdA)JIdVB-?~3wUyuBFGw6qNN})NnUIVE1O`B%|Gim)CLHQW=Ke<*l_@*uG6CZJorjR<dXmsm$=!x(H)L`qU+No1)Kr!e7XR!GrskbfoytxlCzPUUm!CbchIH_<Q(FCI0^EciCV^l-@Prh3_FmF`}wnHWE7fA2_kNcP(V28N+CbMpEktXYC+fc-v|L}!bk?1aaTKG`|CsKJ0;Vetxr<j26>lTLv*SjTUKx}ln4#sQ*g6_^-R}J*UJ+@cdl$R$pHX8hD6uXC8YFVC@n4u%?iH2WE3Je=}alGj+f&e=Qq|f3u<R+Z{{A5!g>zPI7pkPmOYDQ3NyainZ7L}zhl2`zq_{!o<K0%u^_=YKL&_$r!w~06`icvJ33|Uw|Sa3SL6MzN-aVC9P`_7{(czv%cfmUiy$3!;E`GIk$5lr&sa0H0H?x@CdNjEOS#FGZSS7eGk8w|T6Yf$7A_|)mum5Nj~53;;-wFcpG>;Pi)d4?>bnQVr0*VusS^3dR=eT2Ig6o#hZOiP0(gd4|E=;?RMWr4lWN4kn<51cE=N$%pLha1l2Ez`4wbt?)J3GHZNd0=-8RV!nnW7HC2<M<Rt!guYEEyxRjE80YrI`17%eOm(Tw5NllUZ2reeENNw?IotBnjtnl>9LU+U97vrMw-Iqm3uUA<mg=Dw>wRG=7%t~O;5dO#Dcy0{xAE0PG7syBkjB`X3sp1O+HhcK;tA|N_4T1&w=*{PLkvnvHK3T0UTc`zN@tZroZo3o5^M0}q1-8dv4p}~U;;*V$f{WvCrx*7=DnMh;mAexnGO?fJVf^<3TP+C6xN*gc=hlqte3?pVxaH}xfR?yf+o{e@QBuI9_Qm%Pq4&%K><Nuh&EL_<@+Bd*??arrX;O=qw7bOkV`a|U=<OBSIR=tEh3TPW3ePotMUMeNJ2AmyJAl2@cE6C4<SrsZ{{D5@$o|P!cQb?KTXG1Ya2n>Yl_`a1T`C06nd3twKH*-?XOZuxwnPMkOY=8&90GcTO{I)E|x}&NYAA7xKD|j{>tTG@t+N`>tDb`ZQpTcUrg_gx8WP_3b9OtAc6Py(zXo*XlT2?!0W+rl)j8j=d+900S$9>b1vNP;uB5=xdDSZo*W1Op?sn#TdF{EbM;uFEQO(&54)d*@O^8BiLM*v`pO3Y&8rjCm{xol2x@$ymLuC3OnszDC%WP}w%iBlw|GCi-H;KV1hMaX?bD9culXoMK${u<6^Kud9E8&axRV*Pr`M1vdj!bt=KNT|lvt|IXPS<%osZz`xVe@XILDxu0qTI)<RBan5<Xh*ubi4w)r+=ds&rI4rW?CojH6fO7xZlF^IbCYzWlMiMM!3&>g-2^>Qop=CVMKEsFGZgvHsQV;_uYWEcGR0ofJ^+P2kuf}ZWu_+$FF#1f*|8Dh0ret1NHl$LM8vtuQ6geTg@XC8cBC7d$VG_}7Ee|(dmL*9v`^&nCbN&mb?2VQq<T255-<3O_YS+iRgi$SPG|YtBbLfJCvsSQaAt4<sQDPY&~m8Q8z9tW^si~duc6Vg1=-c$78enMARoa%;agY|pwS3s;Zo9Zn>~}3ZfvZ<QVBxOEn|@Egz#~pB)HEVEbPQ&nCa4-{9G@HeciGn^+^ln%wY}$Mb&0lWT_F7)x1EawwJUp{?+s!>fnLfoEU%0kD^<Cm*8y&HA9GRBA{eGr%dr9<42~;ZSvh`EFw%kgkBqmn~e{n=?czEQFk)0(BFk>7w#w@@SA!5X+l;f8@Z${v|rcfM&e8_0!ZvSd$I~FV={YM50jPH2%|F=BDTDrC9heWrKHh81OjJT6Q=t(l81*>hXqROjdYg0Eysi0P9gY<3~(ycYT-j?9RA=d(021<Je!#<l-1brP&y);4@;wLFWuCF2<eLz>12wz&epG}z3o>$OW0F|Nk~;N+RR0|k(GXUCd0nJ8#j9kpzY(e&nvi6KccG-SqGpMFQ3_niqbt<5t7(no#g2Zvzvkd1=C-YlXh;C;v@dR88JA%J&5<yMgp=?`H=1fb5(qvcoGBiqykSn*m=0i!d&r72U6ZLup+7UN;F^{PNvA}A9>$*F$xe%HX<!TLrtR#1*by-jubZ%V_$C|FuE#9pi_vpgdY>QqZ$hSi9#CjBP(Qv?HY7AI2h9(j_?rJTu+_*nw7C3MeXXf@$8r&3tcNT+aLw|ax>S-h*eSxBEWb-tCLLe&vA4MlMi^RKjH~W*3hf1XXZqXV6>cT<!DhVFrT6Mn^J6q#8Y1&e{S^fBss(>#A^>|9E&%ggSoQA=Na=xn$M|4QpHOqy>Hh>=2Ur2;0SeNVYQm}BR2_vxWP@p$%7$lya24o?=imTq~Wqq<^ARH;3yv@<8&g_B7y9+{q}XPkNF5&8Qz;WIp9Odug-UsvZ||;jDua+qF#Io(1zY*+mEci^!iW94K(++)xH7cB4ZZD4yx*61e+MwHA{j_EZ^gH0=Qc7m<;4r)M>n1L1~dp{$JcYItxS*C))-oulatHkgOH37Z%}=sV6yH*+K@K^gARD)o3oUA~{@fb?_BaRwzDi+)#THSI@eZqEjaBYTy++3MW0}Rd02d3(&EqR>^G}+&0-=QaaJ0j40dE=rB~}^jwB0bth4AfLg72NG6PB8VMjlf<lrZnJytXuTEb{Bo6eOzzssBxIz=!N{HmgZ8Ia|;+jmayA0Ezu)YDJOjpZ1z#a=Cu&tClINUg-o3Rpqu;Jng9Xd;-^ud|)?@l!Y(O0x+EG_X6N&c^{$#@XfEM00JK{+4U;NlFo60q1$ml|AbbkK@G2!?UA&&LUg;4+UmH+q9p-z%+nwMeQv*rZ=S-;&MATkmW8Azs^bBt1O`x3hGIcm_!X!<_~0kJ2J%={Gd_;fPI6>|ig;W@=N%#NNrQGhROJ13<?kn=(jHY|4lnKNF3;{4ti=)Gl?_CPhuj8{}~beKFFEW=kw{UIj06=Xn))lnDIG_Jfu{<b8BP-5VFjzvgd!^YqT>Z{5TbN{At$luk`JNh6l_Tc@*kpi=f*AG>=E9kqUI_N3e^6ydY7-j_cnDb)gqjG_}YCd70I%1p%C^LIWW5g;is6K6<y5oReWGfWv`z!=Qh`NL=%eGNwP8?vMQf%IuL3HbZ$$J;2D(H=L=Lpr-z>KkvsXX}Vv9ajpEipW_R4K^HO#lKk0X92<<(gqh1ZcJFCb?nlW5F4Y~uknM{Bc4<hvZcjU?lrD>7TNkh74KXbz<cyqBD2YZ{I_DOI5`@XGXTh`8-j;l#QbEN4CVP33&?C#?I>8EI&zC~vopuiQ&PW9hih)6p0*t2U=2>T*DT8%n7hSWjO!$c(HB)nMfQAkEpMT7o?x2tt+k%p5|z(jZQSpl4<y0%oW?Iod!TONFltkGr&%&ihfLABowd_g3%uVfa@nf!d&-w=#BwN=(~7fk*}JR)pjl@EeLp!7-NYt-r2+e$p>UVfKaCmg6KH_Whd=<GMwivNd$S)W%WZTa=%)=rQ&vK~pC!B@PL*<|KR(i%18TlF>4#mfyVf^Hgfv}FO9y4tR?(%7P^1>C3WtmSF|0{8LucVZQc~@XE*ZH<sPsT1f<MCuy2>c;UfE?yaK?mv{U8hVeEjXddhIhf5@W<kaILsq8r(u(qG1~eABFNS8(jJ<Vgblaeck4Cb}6{IdS^UZJRDaumywFPpmsyCJzjr66v0Iih8Ot|8QBncN${@`Sz+ps&&pdp08P$zFLLzpE<!lw5)fKNN3(XknEdlo9I5Yf^Q#V--B_<;WO6LX74I0$pp<+jeDi)D*N2tL^H)p%UYeE^=MF+hzhJ$U-&qU_@w+X!*+Btuy8Xnb<&p=%yj)@&Qva%>Ucjs-?;k;H{eg=XJ1oVj{$Cn~zcd8EIcLZsctOFYB+d*vjN(RKtA|3z5eyL-wFfnai**<~3_n{^OnCS{kBOOY)ifmM?%@&R1~h9`w<&DqpKHGj<q-UoZZsrtig4{uy%YJ$68nd1ivIBO$<+`^TxFk=C_T#H|3)=ySq>3;2_wKJ0iMZka?yOh1!A8|Vr#4&gC4@yI{@RT8E4VZ+&rn2GU|a!$NZc?{Y91s8XSBaDZ-adXuH(#HS*6KW~baJ@CSqyb6XHoCpdWnTv{{gQ%+Z!yY=hgBLDS!33XgL=E3$Ynq2R)O2x(p6qc4Z@@o<aOw(xU+bQB*%+fXLyebV3$3HzQQ$E1MBKtWYZ#MNTOVwWroCY;|@s~|kv<gRpak-XEIxcEDm^Z@pzZsl!CVrv`UZ%+pv+mn^SCez4Bx8|%=?y3?<AHW;=qBI{3)df)>C;P!Nvf#RPkJ^5GfBfc$}RQN%yf1!Y&%F`om+sQ2BP45ljCKR1DuuP?e=Yem!J$32~Y#PAgP^A*YJB-tXd5LUbdfIT1*-nq!joPxT<)2Z{WFbwjSI{N|nztH3H0FQ<q_o!2#U7LQC-JlAf1I3=tR^3_G~0F%#yfH7VJeLbX~5ZC|ictte7Dp9ynDB)BY}rpZ%aNfsD`<$>tgZoiFZJGw+d1Q2dK4YQ%;6ODu{myjyj_L)vhye^XsOTNMfF0<>7@|Iw#AVKi@(#4xe)mgonr^13zS3f>bBx(@VR8-fXp;acyytJAG`0EVfw<WOks%?HiwF2;n3#n5@-nRv(@Uns;3_}lJ2^#KMXpyDzUNaQ>Hlf>Mec)#-=^5gU|HI!f^;}v3tOFfE64cA(BLxoo2CMMP?ZM<eQrep}GVFQl6*}yOP)QKUb6JpS1ebj<&I}m|nI6sbp51S{gnw)Y?1nk!O=O&{n#{qt{e^*n^g!6){jSJkr~o|F_D&s(@e1x+uiz=#7&9CCoy;ji0|(*J2&sD$aF03DMfjC>#bnfy7!q;ppH!2Xo<FGeWRsMLFBa&Jv_zbBA}+i^w2wcQ=Cv9nRCPhQPEp<0mC`gt-=vk|{ADbd?O}nHn8v9~oDcB6XFZ(KPLpA-d!cgZ5ONh-oZw7DG9j<!)k(`CW^g$ngL4%{$W<aJ8Lo5yJMR2AL(D9}$W(G52O;Y>@sf7~A)RnzHGM<Eby)gTkKmE}T=8gy!%jud$_3O``PippEtrY56rpFm7`2)o_G>v6$g6qCYH>#}r$}?D%S?E7C-xC&%rx%OQ{j4*8bksoF#TV_yLcF3{m2x|0Z^-+aUA=E<i2$a&JdOT4d5?rF+&SdDX?hcuTR?nuK0w$#AIA0)gV+@rcT%zf9LRuWkwCBS&te@I;<~~WLxb)MR}p_6csTIP`wB&uWT|4GNEW-c;BZ<K8<R`VM9-=BJ_vIYaKx`k|FX$L%5<s9eSq~r=Nt+?|fbXxL*5(doxz0+KHB+A1{Q--I&fI!{_<G%`@H}Dc<OSrsO?FAg6+)!t4C#b%jh5rc$Mty%`T^$s=TVyGvuBof^L7nox@{!ctesWuCvKLMDZu1c-|b;U6%CD(*#Y_LrQlFr<iUUjcj0(94YubB4ZvfI8EuaE@|19*ps5aNjcF&(p(3lDIm?-fNFzHa0&aZ;v2%OL;1haPqg#W7GO4#o6$s*l`!#H!Ku=6DnDqaHp3XBBYcapOCH9I|}U_PWb%@6wYNYr@M{*9+RV9PiU~$h3;8*YXqJq)B1h91Xub%sH=|30RazBixa>VDsc?%9*cOH_BH`kp>t0^Cj_q22mwx^FMerenW>R&MGT1=l~1%SxCiKO3k9d|Y$D(cQykFWKJqr%2bVzVf8srp8zD`>0v_(>rs2@T|H*JyR4uWyjOJ@Q0Ia61(V?=DbMF4<Sguvypij}}c*wRXA%Vlb@1ZZ|gq-<jJA}siZUxu?+5HB#`u=9Vgtq%$PfkZ(8e|*B+tkOXZ(Pw?_7T-XUG`!%;WX3<kxFy1Y~jz#K-I;#PYCL(xjtyvUcAyx0vMJkmJ<ZJ_}S*;b;f+3aq*G*@OQ9uXEc11>&;8@!&9E0!~SAm(ezUjziAs|p*<k|av)8A>&xC`XG|WXe(76Ji;^FbyrQD@>UKi3i87B<fhc!kCWp2UL;zmJIym00`adt9uS*#h_z!Zvab>#``<e6RDhO-cHb(y7ON290$>k5Yv$RiMh^JRS2DbIvJE_waw-K2*=4a<9-g~gV0=wFluDZOss0fjNB(3&5RSSfyLv&Je$&FWMIB)RwsK_4hH(JUlILeu$QhL|`Y9D5zx)9p1vD#L6p;3EOu*1OojxNUlRIg0P2rJri6j=wwmV#q)iYXE=&Li2?O@A@YPjSJkh<;jxvFYs~^nAdN(g0ha;R9{+)VYid4xkRm8(d5D8>u8jNyD{l&JKl`?<!f$7g~>uu}$*$3>1*Mi)^Bic*%iCh%tQTqUW%H*}i+oCcllaI^&(D`a_s1Lk92%ujZ9=K#wKRT__-L0*+i<&XH6Zr{`hd$jXrl9f1m$9DF6G35uxHRkK>gSv<KmjENaqSV8<uARUMn*hSVLbfy{(rA04+&ZlrpfKN)&;qez%Jkt>!z?@V}fKOdu&Zo;90P<AD9>JVS%rq2x@WV3_Lvx@NE+p3cV@!Im%NRzilu%2+ED-=;8h%D50I=uFPltBcpxNe-@Y1!Y%??D8_kC<(p~i*c;>s|}-~B;VW<m_5Eh+ax*C?<7P*GvcA!9aw_G7be{-%$9XZBfA;C5#E`Mllm5x}<x@{ZkG68j|zXUnriSO@Rs1#Tz1l-3@Cz-J@YuPQAWozpiZjI=5>KQ$XIXrlRmYlnv5Tfto3fG>$BKDDRF`Gep*n1La>#H4SA19xyTFKl<T6T)#0<Pij<9m@-$F}WO?WiO0%YYMG=LOCQ;9-jZcm7iY}IU8J=HG9MvfUJwsCY;l5aSkSCNgW!G!>{JoWE7b8?MQ03p{drjjIT}s^91iO_gnQfuOaFDN6a}}p=f9<NOP=^uM2F3!(41;e>mnaTgdVRB@iGJ=?eJx4G<vo+6F~oU@(8oQfI+hZq>{=_&X>N0m8~$?g2K6R1E}1M~Op$68%G!oZk<?y^%qQbvSJKGW!gejo3hJs!LWI=PGU_+^$M0Z37VA#<abi^5hn8+5BW-$ua4&!xk<OQ#J!kf`@fxC0PK3ozue2tdf=N(IixbK`_Z$<()Eu`AN}bR>-0(WgRsr8P#KAFTBhkMb2H}mm_YPmHGfr?rS#8BISXk81)A^$2^AM{sZbWXuEwf^WKQaXW=gjJ~T5;1C!n^%$X*mP2x%5NTB7FQD_--dD`zvM*5dVli10qb&@~zHgPzodsi@{u?Nk+GkCSDVU<jg<r>08LE5kr_wt@$UoccKASP=A)K(txJ+ggGYG#vMPe!XBp7FFpz^1c*el5PYa0r-z4ozxUx1P#0!chOLB4yq2k&0=ux(XDwm_%mnY@qdqmPVb{vSDt5sIRSSR;gRL*pm&3pqs$;0ZDXb2O;?={M@H%sb<hb@FEf}^T*nGpn5*o|4U`I{Z9tQOg6FI31=DMyM>H~)ISMyZvql$L26)z{a)ee1MaIOxDOp*;J_wSl>jz-rz=p8IxsUcGZmE`3rImhLDGYI9rc7CB+ZO{zb>UrDWw!?rOdYVE2^F#437Yy0HXlyy59%vek~c8E5w_2+YCJ~7`gHC2qe>H25M0QWf{dIQLXT9#oJbzb-{kvn53Jaff8e53nPpUA`l3o%}sq5chlGB;>W1{@0gwM(-@bvEl4XztsQCm*BnmU>;Ck8U-Un>UA}%}i@~AQ8Jwt#n(nO8Rn>iC%n!Y|(Vf2cb65U-p~Xx<CtTZmtQirD0?UyjmJ5PKzmoMZw%^d)=%!oRTpolL-=Dg%TvaDKl81>pcXds@MJw~G?9fQye+561uGJrqCOOc@#hpl0m7Iz<B0;Kva1iMpCN3joB$rtaC61pbv8|s9;?$eWO~dghXsm_gZ&1?c=Kt(?+reJ+JFh3I^U&sQQ&96*%$J=OzPnB+UPKZg0Y(;E@Zv6*e(5dF;+K@Xe+{tt{!1Ls7oK22KV^jmJZ^zc-GkzxJl6pi0#OD=m5u`?3UbO6U6Bodei=ZziEb9mg&=*b$L0VLs=hcupfA@zK%;zvUf=t4t%&OEW=YnDqH@z&noiZMqNEL#TcJ9v>ZGQlj3YJrRCX&EW-7X+jDkEh#m(&{R8tKLanq*b3O-s(Ro4TQl_XV^uV&0fXpxa<CUn}K#E=fg$+LwOFcXS0F(7R;dvmp%R8C4rO!Q)4EL|}(7G9c$uW<qwUo6*fFY&usJY<V?JT)Y6ox0B7VzPdFHD!+{@FASqQ*~WyKX<LY&DQOV>;;j)3HV`tJ^y{IOQwJK*<*X#42QykDZspU7K^2I#f>PNeH?VHDpEn8i~&r!_(X0ax6%8l>(|fF?K*VW(f72w4yWlmT<VzO<N=0;tg~vPI7w^6U=Sn}5=^BMkw~1zKn?==0ecD2iHZPDIED(qiWia~-6a)>o|yUTAij|Za%5^!BHtU=FT7rfBertbpAIsxEe6|+u;R|@-6@32BQKY9^4yJn3Al1qO3VIww9sfnUop5bZGrfgI4O>xLXSYKIKk(L?o&#cK#cbM{R@iWUgVPWP?JT55+E~$CM=;1w=a^iaLFot7vF#@!~Xt>zPX1@^w5|9oARL$(Cby^H72#lS^9$gV9iz2{4tl412w4bx5N(ZA3kgYmmiS~?(Gp@NX29wi!8$W?9i3i1GzL^S1V&$K8icv_Z?~Nmh7lTg434{?k*?L_hNTGl{)6%4#go%EDhr$l_rZag_TGpD?Y(ZUwO;U;Yz5FOe5sgUAW=$`RVhFY)_=&^fG9~%MNStD8zIzf&R-ml9k~22AajE84mP0{>?KqH57E--Fy#_R%1oQJpx(g#>LZGJJpPM;i7~4in@z+6N4suo?y^%TGVdP()k(u@G+0JAK^vwGr{t1;1CEd^W+XgHecc&Sv^{qytG4I5LwQ{5ma?FhxtKM-_6-*_!khKOPz!EAk`op+QO>=Q#oJ!4Ey2YIh<v0IH$v4Jf$>_dF{fd>ZpC8obb22N%>arl+PLar0&{O5fK-(s|%}SOlD9OmRN_Ij7k~;EY=AKy7o3;f<NrDM*2_Wh7efdbS~}*KSkI{bNy!n5xg3M!P&WH&M0HWF!IeisHvxeCurfgG)F}=)3&(>+wGB_8uLDjnCYS1M9a%vSBb$1YT&lon=1J9fei&)A9(&{YNFl|pbU`7_ko~1j3ul8%|wE7{C6QIy_jjH_giw{ZF0@?bRr8UQ)NQM=A=!&h}EE(q%X)f6&5ZPptN(h!nN@~C}P$}GFv-9ZU2RvFUn`LqHj?eDn=2B1>2M@fY<RmBZ-j;tM5-@^%S>7l#*By+POW)8^#}KCZeR)muU=|Q^j=-o*`M&Tl_+GL2XlDN?XhNj>RIU%NQnx-MkP~kEV;ok&;fSwhR&ZeYP#3c4&Mk*T?Im|CW-dyv-jI{Z;B`lPhyb{MFHq+STNyvvIc=HhDa5l<+6sL;>Y_APps+g{Vokpxh5(EXCXUIod;ay8{=92rpS^N%DdZpJnN*`ec3`boy=IP11e=BLUnkz5))*os)Q`KaF^OHLcBf`E*zYsNveu$>JG_KA7ixrV5YCJ{9TJo>8$iOex>D(8^N?7reU8EyAqooU6pLCnD^StrhXs{b^S6^1svm|4s}#1Scxk=a>fGrtk9W1~yDo*Yj+3aDhj6_;5H8q4j@i3Vq(CH1Cw@h$ZS?p;Y)s3(LFuDOU7^KsjQM6kNz)<Nd3&*jYQ3z{wYE3Lbc{X-uwhex_j`(#mYzH+m&@T4`3_Wx5Ij^+Ogeg@qY7<xX`dzN%Irs36Uf*v7IyWC<VSGz+HJZ@}qgk9>~1E=<8Hjk_iaM$sh($fs@fRLF>5f`jpJB`35%r5$?uE@epVr2cMTGR9l4x2&h~95<O=Ta)w^iSy3;F=+E~KlBB<&J)m<M;k$c_^MWDKEeiEh2cAHbG+7KBI8xkF&V<B@aBX!_LdolDLo<huFKji$7E}RTXXG-cm(fE0rl?o=`J7bB%Bwz+8WJJ>E#evYL>2asJt_QUk|ZAMJt4;Z{XSFbUo271(Q#8QMOI0*gd-k09Wt|f?Yr>Hty7j+Y2HJo?Z9x`BLBL)XCf@`i(G40+L9U6TZF*-G6=deh<<J3Z&huElavphYlJAV`KRu1|W(&LN|zPl4X4$&fC8-B{(rJTKV0Ct;a`sBpKtsTh&IF2;mckFY7EqlZTEF>F3Nv3NF0CL8cCVl)yB*9$u=Vrj$0;N!7C3K3yNtGjs37k%&(7D%Mh8A*&$9VsU?Zibtm0BRRR|Fh8Z~!?T~}VR#U4h=kDXwo%pLxo8KW?bqU4Oy)htD&*+pLjp6#&OCPIGLXkE!1icdv|2F8m&@tEqD`xkLPaet3N~3<;G@P^=15zDdxu^_Jw~eOq3j)tH>eVe;EqxT$Bg&%4cZxX2#8DXEbt+x(#fF`=Kp@eaOni`^i3Qla6L>*g~u5YKBQbJV#u_%*L@Kc(|9HPfnxZKhmVl7-icGqhApVWqRx_T5Q7zj2xZ?3SWw0BXDsh$&+pe9EyafLFtzj<JWYY$%`H7?2N{a&H{KneDFz#&mOm3GCoZsQhO#)NXd{8zF$=lq4IYj@%9||gk(!rAqeCjY@qtV{iOp<JkJLfmoRM%BhKDz-<eD|iI$J#%z|XMTdrr8v{f@qe=f)Ws`SHq+VEl#I7CZkgT#{cyNVJ1R@nO0BSrb~#70c-$$uhdw2uEJoY6E1RiMPK(2O+xBrYWiGv*;*8`Cw~7xcZfV4E*L-QexADyHu$I{N&Q+CdOlVp(RVe<A73uatF7ohGlyUHA-2nl5>LX(tW7ef_-g8Cv7>GO=+WrYWqxobK4tuZunf_cUkPgTZ|@PfVILVL~VS8P)b?zxw1E-a*KWLsfe}T5Vb=UNx43_iZVD=$i*Z(ZQF=!pRUNb{1323e?5FBMeq=Pk<4o_mcJhXpdzRKV=&`29YIvh=_ukKd~}EF`(mvcgweMJ7rt)IypX+cI-rDz_|%Zn84y)LMCBM3gId<B2}goHfZ$l6JF9cM`l>Wa9$HO^F9&04cI60Q3akNMG{zw4(S*(MZo?|kF#(x~DnA(eMv-9)*kW{ac}mQcp*eLxjtd1&mBCuWSxIM{FUgpdVa?*5-8UHY))e3*1rS?rh<MVsUF2gQrn&j<EEtO#CJmM|70Fo%ex97NL6l31s8Ay2B^B!jzI|$&-(ur7DE!ylSNyf)&F!=d-~ccIJ9sIAWcW@KH4rd_lN3M|2X0-2O=B3<m!}ZF|0J5KKwhkPxQte&eq$T<YHAgM(`@0&99|Y*1e#$TfmEUtaUlSzh}IR8!F8@oP2TMtoREK?Lv1Z2BgR!(MNP&~%7_0vb$45OA$0ZGsE1w}y(X$f)7H?>`s1L1o63c;kyj+uqu!?OJQ7ruMqsk3nV!1NjTi2fQHK_a(=KXIY=jAKTsgJO1=Inz*UOXUd!qyKQ>s<>h7E$JMp2$lZTneoabh8fw54GWkpcp$Y5Sdy84@K0%h2H785TfXCKZPj$XnfFD>7kmqV1W?&rx_eA;!bxBWbZx>7bGH{m2Cde1+FxkIEx0YlU$?I_KN{m4g-QKqAbc6`fqRXct}_xP;m%ThpLTM|c5i#c&H$=(y(WZ80GAz13}b2$)VTDlwM%{$g*y((I`E9uvLkHU+jUeSTJ5@+*qrR>$Nu-<#Af5E&(EV8pkt*8jSB+dC`{iRFk~m#AZ!?3E6_z%!S{yzp`@hLU@NR@@~$GW(RScZN9HWkAO;L61SR(3E`Y>m7a=)&Y$?J`)LRMjrQ#^zqq+a}ow3>dJ}BP=<mG$ivDTp<A4hm8>u?Q?1PgjhcAdL`i}zdr-z6QZheC9B-Utm_r*xMZkk%%|P*~sf6S)1q+JI4vl&HSI_?9*cx^`Rh$fJyig%k8z*rMU9#-ZR5XFJh`J>iB2=7b+g1szzPGfF%*epwGi>yuuJ(J&Fm7{Cy)@-Jj1D)9t$^S!w*Z=nl|Qgkbfgsoi1H!LyU_=Hl|Dt66nc*8rgOg8fZ7S{14lWQ(w2c}x>2Mfer^K<;A2BSwQ?D^ka4fv?xG7;ncY;oFiIc^@(R48#S??lkkzCyuD8)a=)j}dyZwGkNTd!259MzA=sh^9A7eOBsz9e{NVa^s;i8!pCoKoKqLd`xn&+HwL3b%P&cdQSkQSG7jzpIL*UhEedLR&u@o2e93xpC#PZqN2vLryQDka;nfy)j04uCA6vBZ~l85sLs>k5TxBWUI*W=kc=X^V%;-vi}zCgXG1;lon~k{B(#l!RVGd*OgSRxTq1G?rg7q&Ae(FVk|Ihh6-GNUDQZt@0z2iK}0<sg1}twKNfJVuf4~CeG=?bCeMUl5L(8=`4MTc+7C5Do|03h3gR{3Lx##wWXf>xweqx2dNX>OLqCpv)sh6DXei}z!SZN<i0<JS*HnlNNi*3<4TFePLUW{BHr5xSc9DCy!p7N*Rb>f*~<eHVX4xN5Zo48?H_PuPdI{Xi+`yQY$m*FF?jfPY}|e9=94pH0QdNq^sYTjs7Y0fAJ-vLTD_*8G%)2i;%#c!C^hSsD`{H{ML2i7S+|3!ek4GFO$CFxcMU%7^LZ4-+8Rx}aFx~GgKBq#)pj>^BjT@ltki8`MvN*JszzvaAHPQ1GZgN-SsTq+Trd*ivkjKes_OJ__N9|h)3^bmKQ%Vqx2c(UiZZ=zhbDUzK;&jgtoztBO2^>&PJEH`tP6=Zyu=Li3`H4oM*{cIEjWYj{|>b5?v^()o=HoMb>h_5<Cy%C%&hiFeKoBQ+Zh8>_DDN;WaP<Z*D$g)e=B#^D?y{TQ=ZR{1Ulg%(a6f|wE+Tlb84fLpf=<sD84b|&MqEOB=3$PI*m-s|1g5G#l6b&5u_2PW#rIUeXCd_ISmRwy8-6<g+!UdK;-N;K*|Bb*4d9U-TxHrSai4Gb2-$|Uy~5W=5>wQP8ZrF<JONoU6J5z({pGPM_<3K?-Ibwf7rP)KQ3EC(D^HekoHm-P75kbdnu|N*#Ue+7EmzF*m%pMg?a0%dxrD>937<Xbtw&)qLGUf!~LCIo5wL=M~)El_l$SFaZ$Ql<Zpx57?l&9&$nVhWP8j2gAsuhN!+AOWq6+XSL3+KiWBNomMo2E7N+=<7-$xaN#rcpXNFT&TLQHAT@cmFX6G--Z2QyvbuSgbg&mKckM*CJI}$=jB~4Q{jL2m25(omJHJ+%%&QaW;zx3w9E|nL<avDyUM=D_+ZN}Yg0`z}Qk2>#k8?Mj5TZ_|2KKjegR%(1ZWpM<FZn4?Dvs#|H&3QqbXvEgIa7P}m^&kxFx-k5<(SLCJ7Qa~jZbM))5O*fee862%TWvuLNvvM3I%hAzg?0}GSxu|DfMEQgOz^2}m&6S>DkCQ|CT_6;*6R*L!rW0yG`#~Va(`A9cWl5>vg6usZKSYXpVbgI`;zW_b6`r#Rc^(vj|4S|(<nhu4T{%;hCA~D!DJ1=93f4_+Un^gO{A45;JEq{JV!A6Sft);cfDZX+tjn_c`XF`pZYCbhhUZ#BKU^75nkxqivwm&e{CwM?PAGopA`X7)bxGq&2?>ardB0nb?=N6s;NzRNEVsO2LL)gHxo>e{`&a;poE9V0}3A=q_W-}8_u}QYO~neDpjI^vP~2LM4JMN?YJj8AZ?Wn08j#*3J(n+3;{|?JG83b8a?G^ChTX2?B1@yuWx?uy^R~)E0atqrIa$t9a&!-A;17sT_$S+VghLb|7;x=z&IIn=`Z?UjXQpofROG|yJERAX3aFqM3<gnCl}D|`XBhfu%VLJoO_mh$D$3&zFNbTe3dhX8MPVyZ7dn(`kxXpqgbxT{6Xr=o8Foq4+FD@(lNiP<XVHKc4p|So7K|Tyq=v*vXUwys_`+ZvF8x&kX^*ea$Z=~C=^QXS;)7KZm;3&smh#yXwaY<WJ8%_39^wnHK~1SHs&K$ChHN_)O-@Q(@9WOGzcDGlB10}*;5U|H@DBYrnh{JsS4aF0CYw>+tD%RH(g`P-t~gK#tZ`DnI7uejqyMQ+-CNm0;dyk6BlcwX-1ZlmMMUL6ZBg_2lQ?Zy&A$j*11eqMHqW0)n8VY(ViOr_``Kppj>oG`gA7)D_bhkN`#~n108h3hq{0u7^{NwHn(v#W}VCzuYYDQ-I*JHaH!2vA6x!q$arCwzbw3*iwPFUO{-j#R-UQq#$-k0DU~sTVQDgy1!H942FuE@I1yl2oQx67upkEH+3GDNP2wnhm$HpIy4UFBxw&myI-vP@T^wi}(2T~d9lhW;r<u<o%6q15{2{l4ph3X=mD0^UH@pn7nZ6GW)P8dg)cTf7wW(a3%Ysm<QQE3<(Z-txzLa{@@EN$V;kvQGujnpAeLEQ;7P@yCD=#~ViEa%auTK8UYi`#>B{AV%s$9;c93jv4R%(iSCe_+#JaAZG)dwIV?1(G_!Df_w*<!PkxGNaYp;;UpC!HigijRup#SQxU<RmtWNw$lO3)Tk?ZMT{=u|Go&tcnHX&(z1->iVcQ2x`7p|J0B=>D^TxR=Wh<YH@q_T}HE$C@%40Lv^F-n}~-+RR_++#xy-;+X1KR{hpemDUdSOnm@VJlC4^0)ygD=SRU7w&DIt<3Pm%e=s_>P8CgA}&O(dW><jO6j9YHwhsz%V^7Nxo#Lse@HxXpzBk5Du&SVTV!@J5?e;;zJO8mLD4mnLVAKqx@)Z};$EVmrJJ9{bL=wr;!dNY*EZ`s?X%dh#_2|D+(HutKJvZUIqZ-XN%AM<`B$JgiGJN|30`CHkOTdvFJc^aC0fHIx3u8%_4=8XiVvXs5zSK78@#;u>tX0z&;{W=Zk2zM~=^>#OJ8MUZk)9%UfE9+)Eb!;1^IyfDksJxi0*#oAMmK$h*9^RO7o6ZD1XuG+c$E}lmpZ09jvDAmoe|B|BH)a=oYr5UdC>i^ugb0y@#0b?)m#!6|N+>J^oxloxP~k{e=R~jx3JXkZOk2PsK@#qnw5d+%`Z;AOr+10s(!-vc+@$mek|cPvFG<OonND1iy1J2m1nE9bS5ioMouAiaj3wNpSB4}PImnf~_t=}0I8Hv<SeT|rvO2SLOd(|&0+AE-K({JC)9B^T;}|Y7Yt}W028_>UO|k@e%$0GRNP+|-;Sv-Q%AxBIXB>X0hN^jNI5>Q4fY|8pK#z+<;aHFX!Er*MiTd<pnmQ4vPdOtJVkI{W2nKpI^l&^PR2qv_X&8j~Xf8`N77h-j^x=R9i08&><W!JM+=*~f!HUkEMqb5$N#Zc6<RX%bM>2RBbPyd8Cb4&&+TPXX(o1b-ZVh_&Ucaf*Idi$)DdV#4YTCHsTy5u$?L=yc&M9r~p;vW=i>i;kt4>wFtDgTd8-0ws6W_+No2{FE*~(0Zs`VGu`Lk$UHm}PbL&fSfv;EG;ZWDLnWJrJ_8x4`B+A*8B>}$iy8qZeHD<%1`A(<%So_HFs4moDV;EWyD&CmW!?Xn09yLS!f$~=O4RK~1bBaHH;ym^l#ibmLmDd;X!+8}*(b*rlF4CBkUK0e%>WHM~exKG!tb_Vs)OdqI{#9e98v~>DMgbcLHt^+$*JsB(05aoc(s=VJiAtM=$=f8~wn1e-Q(&3<#MW6p8QXks~;=z=x-PS5Fvzccz+tn&ICfYa+Be1QLs>}Y&-nUCfqg|IcXBP)N4nZEd_S4il-Rs?*R#TgsyPt%ZIr&%hp->=)ey4A}j-nG3we(2trs+-l%L}>3)x9lcCGOUJ{z1*5f67C@?k=TP-1iO%L~+myS=^-<hYJ@jTu>W4AdL#eV!{NA35{ligwQ=%@C%`sthFjM784k>nDC(hdIQ;j2GnS1I7$P;qM??EgNKVr<H7<&V+}_`IcQkWP$3N*kO6Y2fIi!`y33~Qn+}CEG4Wiqg}5+HCKCfbIj82w)1Rj@etbP0j)zpweE8f~g(la7#;pp@$iyL<OlW;lZX=?NPOhz;zy9G?mF*@!PJbVba;3+V|FT!BY@#1q6jWQ4t;(}X<yo$)O%&mF9>Hf>iY~os>O?`!%$d>@XRmd_SyNEQxWkzM@o*evHmPm8RF~L2pIv<)#&3z@kGtwlA3;7r(D%gu^geA;w~Zyz!zEAhw1|WU5iuSQcn}akMkN9S0bl{=<0AtNd>kgoU|_&<aB!Rm6o$eF0a`bJI1Z|Z3T9Bj#EF2hAUKF%Qo#ijI01xsaHtZeq84~SIzUv#aTLhI01{3FgW-T+V26WZm5>q)noa=~5)x2r>rfbwKmh_=P)tY&1fXnD`I#R2&h-~b5+&m2JwMu5n?zOTM{@u4!7alUVfNUVt*WXgJKyK8x#W+7)G24vcCNp@?kw3p%$m-)NvE{;ZlsSo&TN*^naZjYMfcfgKVxQ=qV}4})v2zKU9*#?sI~2O)@|8j)VLV@y{U#F8y(mL52I8`2X`;q44A=TAr~kBut0`Q)n~dXqw<8Lgv7DnI8Zk4W*K+4=I=Tf;9rM{1LC6~zxSAva&q-_S6fu?uAFSKNj76|BAz+J_pHBl{Wlh#C61gm%oPv06n$~injzD$Y`_o^VFk+wvm&CoQzpqp-IDZ3&uU9mh8ynGO)hDJN}m1pqMu-ufNA<$&dzLhZQWv~-;nE1uJO`krKEfs)#Izm+ObV-T&sUvGMq*uii%o>EgxzQw<NU*tG_<dlb~oLpQ2^Z^AgfcvuLzw3N))%vskK4vouqI)f9MOCN2{bmy;IQEHD*tQmxBHHDz{EDQ*^#$hi`TpNOKVI7@Au=xNBx?%CO$dF$ik^nBc^d-v?FTYEN+v&oCH(DZ|ZmxWv6lJgjcU^CX`Tx4FBCF7!9MxrNzqIK-8$e|J|bIzOk1FGgfd(OGmbm{KxlxgGUIcKiBBER3vxutr$nsjogWADzIy~lDjA#iALOqrG18l$qYWav|zGQG>DoXm|YZk-LRG*--X#S!!Z6Hx#Z5RZ+-@qj=e()6U$_yKucaSTe25NPo7QF5JuDd=EeU3SM`e72L*<ce2wuNkV<ZI_3XdqNT(rxG`ILBIuDZu)|Qw<q&pT+w#<o|Ki~q1z~vf7bF4Ar~ojr_4NwO{JV|BB`kGn9DaoQ)aR%Of4i=xyuulD44PXKO`V`Znj~o=`!H|sFZXsi5Cd@hN&Ac`1I-Bw4axvgZwzP(lx`5`lAq^Xf)H<+4lJR6wuHGYMCt{R!0m{RMpIMeE4L)3c&>1n5g!LMl!(z9||G4kt7n)F~Usu|LT*3Ip?p5vYWfl8ZD<CopNrOrP|C_d_Msg?LZT7C}kyb<b;TFckR`kA7*R`<ebIt^YyZuFIZ}z-Rx(?hXDC0>4!<o+X(KLQVD{Ib?dvjL{<-0%FXx!T(v#>XtFesRfOK&{s?OUf>z;?j*ch-q0tOPo2l(6T1Q|3qbN?#v^EgG+39HYLaf{hm^<<}7&w2a*rtd&0s@Dd_}8=9SsJ*+To2=Fy!{l-7f-#vlcMoE{V`%_uK~P(!vrjY6^cMv8f>h5VqUye<nM6)lGBMRccE;BbLU)4w!!07XU5n_eEjL;vAxi6jIL7H-40-Fg%pC?-KibMcrN*Ik0l}6yur4uMv19ZM$*3MBfoWEjviMeE>Qg2Lb|@a5x1IhGVF593E*U>j%2KV|F=NRx(V}hv|s7+isS&?8o1E~2w_$3;hohC0{XZE=_mj~Px*gxlwMKLq=0)6{jd==n}UT^c~qUPjYUInf-yQq%m1+`{Dc5iZex_CT2mNr;k8$S5IaT_1;4~~X3=9p@LC5}d?3s)*p(QL&goAq6)nwnYDFy^+}lA*0pgJ|1uw9LUEFUGEz{5?fH7y8q!Sj=KF&sbM<9X58)XPt_`H<sMRN~<63GN?xS`*`1a}JmUOS18P`Qs?o5u{UhqFdYov7P(YaxWLN2n;U1dqFk)*l;^0GW~_Wn}>*l`F&lAP~L;x|c~77kJ(YvV!Yrf3+bPs7G9kFLCQ$@}pB|E22NSo6^@U3V3|>f@uVL7??E9r{4Hp#p-PrNaA+g$V6oox#b33Y|YO>)sv6TJK_)uozaZn>0frhL}jXK%{Q<`pj|I!hkFmr!7x*Y>!eh)Zj~-joO0~`kReytPN42GieHtT6Ced}@qzuzAhK1J{x8lU+)lCE#)3pRD6z%;Qz2Em&7WB@*+jzDi>ji)LR)azQ3GmB`v{I)d^5PKGn|@mhgRT?^ni|{iv6%LfoK$EO7BF{=&Zi@rWBkT(^cY32C<Eygs%l05A*1AR#<i2>gfbySZ6mEg<rD(;8g$AhV<o}PTzm0Jh8d1Zqz!DW7DJ8)(|Sk0c7LsQif-D=+%YS<o!C;0)-oEDhfIlC9lM$nI#8kMi_BnX!#%@P>^+4g&keOiDav8yy#ss1qhxIp@5bKr;zUET}!c;@3qGzg!~87P1b5KqVim)KB+!Mi~ZP*qWc;W{%y7Xb&=EzibVqXvh;P{zQbelsy>z$R~QM72a6VgqY~ie?7y2HD$(fgw}_QG+sWls3&|A3!Fpk>E_eZ_RjPH!WV(oRz@X@C>iJg_IJNi;7^`T(`5wh?s_vIdn(?}Q{XcAF=DFO|Ej|T&j=R@eW?Cf`mXGN@A+D-7F?|lPCHKL~1^Ei{4+gBw`ejL~()636tm37$9w1&6&T%%*v=PYo@nWQt5$12WR#Yk~y5FxcT;A{qihW*jerX((At<}f40?EU#~#Y%2M4gtYGi66(HS9hyG!Al<8<D6LvThILfBx6TNlHc`tU4e9I+PuHFr2>&5whKM_n(U0jhsF3^rZgiD>+4hXpX&sxKoGTuohm%zV;I`iy67=P}H==Dhhj!nuTeX*E^vDRD8=-QLpd?~?sq^L*4LxNQ9T+rmUWJ6g7TK`RdPr04PKAxI`Dd9aHZxCW4gvUFxVsI;46lrwIAD3i=cYf5U&w-7=AX>ou`9(KPEdC$lV{9h%@UjIgPC@^M&vSh<~v&S5Ib$7}<FrBEeLZELzEv`*Gk?mWx1USQ<qFxjy2*i9rxN*LF@Y#XkS*?4Fz@U8u{r`3m($pvRWSTZ1NY`zjxZ`k=ks*`?Vwhwn@X!G;hF<xrxCkK`g$hs!ugb=e7XX}~OPihl%)9F#$4nep8axWe(zuG^k=2q3eZA3|-OZxn;bI&3)7`t_#v3b0=rW_(g6ZCA*;j#D?o~AmsW*K6H5C*2)B#;Q&{PMmm&$T@0T^-1TR5>AnUXI{l`sGX?Z#zF<WAHw#(~m0(4ZBSkFE-{b>Qk+@+-*jE)1;$daMTKEeek1tOEziJmtDv2UOBiU`SF0oBwq(_~)~}VbbS^mdE$CJI%gY(Mu?!FB6)zWM+Z_9pnP9Bj8cW4Y=%_3_lwonN1WLmK@fYH~FrS4XtZr=)L7ob}RvXfdEH;;MFJze+@6l?dsn>qf#lzXT)z{7U4+b*c?5nF6u8wRW3ChxURqmZG&rW#+%z@uSmx0_H%sW-m3k2Bm!yPF3$rk4v;cE``w9%Be9vrDoEagw^|{3n-m}W;83WA)e{gT2ur#2JISyA_flz)WWC9F0<)c=(RBpoAa)>kqb3UD)+Qlwco1$BioQ)Ewk4$H#(tg9ozKMfgc;s<zF3C*jU6POt?hJ+ch!_w(GF+C>LV66TO*4|gzK{mP!o{u!ZJPR)gFlG0jPA4@<<)8o2r$HR)aiQNBjoWi%U7j0BPGM&3`|DZ5c%SsOTYxAL0rh9(d~}_+;~Yx>c5jK2ivi_A@|36WS|ke98tFB6z+#7jVmaiy!Oo6?rWhWaB|G2^l<dcU^B?iMsObRJP_j2}i5@>t{*|ws}fXA+A6SXC#l?xvhQWV78r85*bYRsaDqFniW$UZ*vv$(Lm(EGj5$6u0iwU;|iqBk_REJOp}ZclRtwLDg};!TFMAyN}$t5`~s}@<TbGn(aqyf9N2{+w88b+-QO~;)rxGV5hRpGd4OpAO{dy*tm@QY;<gV5bxf)RMgZB-rUYf^W9ziC7No_K_k)`M!$OgYg|NbK?!f4=TQ3_Br+V2Em!4SUQ45kNh<t66G^jb^kEPB4oey-K0ar_gh%o72Q(SY@J#Zi(AdL+BS8V5lVnORtQ6Im;K`&HqmK||TT<0)erW!6z_-N_14)9y^2U#lpk5ho9ap{X+3f<>t47_U=CjwApwgSZDB0>SpCXcb``SbSV&zPRhbTi>q?DnMU8yjP*GF1-n9xr1GI3w~yN%lFPR9EeGwV6O)O=iY?9*lP`mPrM*|F=*(({Ezq`k~fqWQW#E9e&dChyNh=y1_Hsq~a;!S~Dn*>&M@E9SEZxcrnGJY*;B`K(DEI_*S?(^d)uMj1NIH5BuR|ItS_%WEp+Xe%uZSJL<!8C2hf11~(}z4OlPulhH<xe$D^_6%54wcLW$We&Mb1j%XAHTSx$Wkp6m}i=v(Rp0j>avY^{?(!bZcR?aEzk7vk5EopTwt$QW_F&`_iLYP65)19Zz-=GSsah+-+p?)oCwQSDSIpBrHLQ}{HKh8kS#fyvpS|tJ0wo>;Z{IzWf5jZXvV;)rVwropautkd5#|A8JH9{+{Kp(&>pb<dNdjKiI^A3_1D^^kohqVD=c(kZB9FgxI<0V21;;ZOzk=0M03WHIl76b(Sk!#M<@?2M;<npdxCeGib9pChsAxlo8Z41Jbohm?KN+db~5CWDdgssq>F`kpUw#UMqFjyn8u695&*@yraaEi57R@>iZBYs$4IzUU?BT+@`v%LPXq7%{F6Du+bx-K|#$r2Bf3s~|Vs}cc7HcIJ@%bS&fs$53HN=MDEBx@@0Q+7GgsoNEeQe{=bqHxW8>V*+-;V+;VxN(vmGYp5zJ`9bX&u`8%cmrK2E{c&Ie)p2NV>{beQwym@?ryANnQUa=-p3tl3Ve63sP<=~5Zd}fFMow1M@1n8bHv66BiHq@ij8$<&v^SjWDR<tKa9dK04g8G9FCpuf4Pw#gnKqbUscQpvl(<5zbWo3IX7^Gg#VLlx+%i=Z{&{obb20JpjWNGNkL%$nYd8{ByG|7PYZQ$>5Ey&p^k>0B5zdwO3dloSQ0Ew=U<8Rv+=4vy`(_*^dM+~(*%2sFm>HS1nMta*Zux}4A25CDyoW~a}4cn{mITa3GTB%$1u2V3!BK{p6``@deHVSNhXc&j~kHU8$&~RiwOtqSTiUf3D`9H$t5JPaWa0Nf@2aed?gXW*0l(51RIJb;|XAZ`t=^ct_e0p*Ax9Y!er7TYF=K?K<A|f-ZR}HChG@_W=u11hX!Xw7eNl61Tiu(E9lpuf>WHlwb0gd;c53{*~4^9{ZOAJHXYepi<BfQ(<Tw+5zuI5Y%BUNS~nzty=h5T6J*B}NKpD|S$=*d|D{WQ#fll7EnbAD&3z9mh8xPIYcJkU3Wh$z?oZ-M`#};PV`f!GIxB<>$~e|7e5|JkudBFB!$9gh@L{JucgBta#NEbsu)vB8j9c~FK2B~tq1?N3l-7N`REHsg8YJvaN_6o8`NufKX+$N{4=7uHZwp*I;1GAF^Fh6wo9RP<MUvfMeL|mWq(?K7TWJa9>GMMbKV1XpxQzIjm4~kUeIC|+<kJMyJcA=KYL3!qY%OG7i1<pc+iFI{0XHjAe7JZzoXjB@wFtozfOuQoqY9MY0QcG&Kge%*MS8JZXb#G0L^$EzC;g}Y&-RB)ufzH>>GBsW;F83r>?;sILiUL*NSqRgEBhQUbf5t?Y_EC#6)y2Tw0-9}IZ+OKB)1X$gp#zrR$yJY+<B1GPMsak1%9hL6B~j$kWi%VI`$*fC4|-m$#(t0axrWZexu%EB(aYR?LB4JfyvW9#&5{(=1KfIyoGn6+YY#Q&6!bQb6D7dic_i&wnXR<{mv4R^>#9dOm_CCGosRXTY~$ry&iAhAu0u2H}GCZ@J6QiN;od}iJLQ}ZXoW{h*QqBiwZPA09ITpGQI}5S4*3NXuv;xHo!Y?XBSvwCmZNlC2+6J$%AhNANYLTiNPA0=Z~gDtyk-woTgWu=8WfuV7TaBGM?53RcY95b>r&L`jJ>9#rIpEYXuvqk*Y#$)8lqBfHsH!GbTC0Y(^hdO<jD5$O1)UDvr%CS{4JUSwIylGci-s1B<9xi{O)ui*3D;(l`v*SmW3@y?w9JdeeFuifntA#~3l5#I+@Vm<Y>JgmMRpK#o1d@rdl~Hm4~LlXi;T0{5?`!ZY2EZY;$;3Qdi(a^YN@VVr2n-y9q$(U>`MxKTooC{t`D&ZZ2MQ_bL--I-$MgPEbLcU1uEGPolKLTLwf<X6sP_I~k?x?(pmDd(jUbJ}r<C~fCb-38SihQ1}wqsg4jXQT|qTt5)nx6oXDX{ujaJiNRFOd)tCM<ISlX23I!rG~Td`)|JwKL-fUDoNfRN6v&H=|mFJveA=%c#Rf}lZNb;MIc{=UB<K2AMLL*u*%E9J%=#{Fo7Mf;`Z!5>caXiRM9L$`~H}an-?kc{qBadd!$H2F^cFZR&03z1ZT%7@tN~lsr#3}Vs^nzdf(88907M1{No*P`oYw{?n;@st5Gw~>>c-3z88cB3hhpIG`{&^u7I3V1$z+mTkJ$1z-;f76c|YwHGT-VRT<{~Su1Hq3=ZZRIMh6+Q|quXw2F($y2goC`X=s*vL4&+5|)_Jj;Hu-6%5a_o#O|{q`L{_;UHtHns}L%*qLtgAtn5<{M6j~5~Er4VFv(Yd#f=`4cxtC8T2hQ)O^GC46+3dJg;HghuOAc^V+a6S=DGzCWV@S50lF4-Kvt|F`KA}((CYIO%(4&+%)QoUtKg73AX}!GE#OtOJa0{n_K1Bc020Lj`T*}-=ZuNBF$jZzH0vqp3fT_AgdVU;PkIS`>AaeGfUq`AH=ZX0(Cfg$AdsJT{=8*2C3L^tc{3lx3YC*`73w54M;OG9qmh3+yPjI?xxU;CI8oIDPVJA`&{}3t--d1rjB(Q^!Eb6o?Emqf4IjbdWyenc(y;nsiq#xo7!GR-^Wj~N|ml+eM^XR+MA~5i?}^Qu?HK!63UO#hZQ?LQa5t15&_&US>LX>_w--RRw@fsY~|8GT8|6Dr|M;{>iP%N-m!8&J~TA@i(0;$x>)!r?3h%?_!p0{BLc#ktL@I7F94Ca!bg$^`S`m1A%&F^@ek+Q{H^I#kA{`^4Ayd!#2!{GOfYkxNcEB!=9SGOxl62&aLBXx6ZFdxgnkgxxZYlY@?$kJwk}28+x}l*M#g9l1H5oUL&eCcj62+7{GR(DOYSoixF^$Y=lzk|Ibaz>SBU}(p{dDj_pv?QLK@Z#y%>m_sA*e`M|DmIS&ySXExhmDBFnd_{>r&gx;VXn)C-?$hOiB)&<KeE2E20{Q|JU4Gxc^~Wo1&Uh@LM&Q7Ak1(h3QJQ6LPU$3gn<rHEJ3KXbW+O?o>Y^_<u5ZXhv}tTjtWAHk3hCei=dCepUIt1vL_#Pkd~_a2PEfkzN&5q|h+ER%$C#6)W65b@PBmq}JR*cLNhT3Q*ZBhf?K8BY<RM4}W`LJkuA+n~|KcWY9FyouXKpVcONhSauj+kMR3rdZ=lXCsL&Nmha1g)&rt$HAd85NRydKx9LlW;~m`IH#e5Xz43Ov;4W`Ee*?8WVn--is0u78NoQ4@+l<B!T^ZoVD}!xGm2Qth~}Bk0^lznJ+Ib*d$OxX5%5m4zHul&voCf;$$KI_p}BSC`4Q^i;N8r_XWd8xHptI_Znzq#U8arkT2;Utb~_@H`I+)9Txl6@K{puYRN$pvDemv=X#VsnT`#@%IK8r50-jz)EMecjmyVujrvvBV;=V;AhQs<5(}bHlU0$;F#&VE~BB|Op0K=N3HM+o*<duHeOfHhJgiHXe=y6`;k$zNa?JP=1h@jHr@|wgK1>SZmvX*=bvpTdIT)sL0CAr`shV|%qh5LJ<H%7Loo<uoo5sdFhXAJS&NP}v{;yGhW^drVjzj}(tNO8jxks5$XyIfz>q++pMOmf!?`2X5co4%9zp?Nw-6>ZPp9d=utCJi+|JPo1sFYw;A>(2vuST9h|jv-%YJSB9giIp+^kD0AtUxM_ZU=4X=*25)`Gj2*9@oi!G{!b;V%XHFDJ)i#0qQ}5~m{eWk1V*DzbU+b91pu}_ASbpV#k6#mI7^C_RRd`TcSVwND#eWd^-C<@0KM7Cwe-qE8VfCx7@X6{ZpH3V5(y?!%re@9MH1{^E52#T@25VEZ`y)^DBJp9OcUIF<J~AG#!tTFo4gvc(AsdLP*JpqCV7fENjy?{WlW;cKBuKddR%TMo&5u>_^ffe4oa(}qbQJDUHl$?mFEf9LVPas<ttYe>jg&FG9bKDL;R;<RgeclUA4T;ohW=1bsQzMxSs>pIqK0(e38;sPtIrSa@&lO)nB#0Rv&(kyW+lLRyRMYmti<_YZDsqVa!Y`76235X+rf<k)6}3%FBuevuO8Z+R<J0vJEdisivm!6o02pJ9SE#<>ItAt))D(^T@ZktXjCX6Ad1kbOt~u_9XdOx=%V%IJ0zTSs+Zu9(OuX;v^ph)<@A0@OQP6pF;Ui{Lv<!SU%S76kpy{a&~uTXMMi@S%HT{Jro#`A^4JC3^)tdF6XaLH;p)QAQ#dQGwPwdrASAiI!&u6Grk;3Mj%c0m7J|No)LqKzc2;B9jCBB(1=s;LmTL{bn48)l!%sy7ad?`8px0%sW*X&^iv<(%>JtEKNoUZ{x6D{P{y{XBOU5LwfF_jE3zsiU}@~ipIX{NI>`@*(A*$l8Ra`VPlY%g(VSp`qvzlk<~)choB|kxYT!?=6z9*geaslU<(o8+EE6j`^Qi(q=0Vt@BK)5oYML3KVf)j_ebKqJ{7-fe`=!uZK(vaFEznS1S6WO4WL8sb^Rm>yr5V>c#oyIeWG|_ehTCJV1VHu~j_dnSN)5<$`Je!EI62=ZdT}YiP4h<|F)o^wF$i<a-6HcrqFYCQ(hp@R4q7;0QhGSGJI^7JO~AtCAHk7J({O<%N=}3#FkqaVw3OlE?I|14@0zA|umw75%8m&G7lz6``YHvGL==W{)3AYE0cIplRcyjRcEcas6x9eO0RS3R{+4k#CA-hWeQ>$h_hDJc%+nVL5oO^uR@>VPHZ|7vo}7Mqd+lahxQM>!A&>`3Ehy2+TJ#{+{F1+DOf<tu6G5;I?i<9ujngJxk%U_`rqzx>-l(xKxJgO=5l>yX!M1q?h+!0lj7d1zjHM&YQb28oh5R!Mjlf7SoqF$_q4W}s!3>-XB73XhCYSKFi%$@f9@*sl#H6)+Rs5KA?6}UmweGpBO#={n^o8-Qiwk6BTtbief-W8s#;Tt79>=CS;m3FTiIsJfXMQJg`9sf3iYrc-9W~4?LNO&BM(aTxX+O~m?>o@%^7Vq7iAZrH@!&8LE**BXL|jmi7X-nQ|4u3I8s%oTDA%TAhwJ}5!(BVFBEyKWF%Ln>fqeu2jPDf7b7AOVx`oXs%y1B+;coETk5JvEqg`U<;vLp<d%B+AJWb~yct(N%aKuS@9*>Dc8ez#JaMvf$JJ%=dUGSrYwX*5nN@xnO!>sl^Ts&8$tuvlz%@6PEKnSzKI@^N2kd*>S#H<W~Ms43a?-p2c@Cx;uT>MJ-B)ZyO%9|y<K@qfhI=IhtZ&-(_Y!2p7dPUzbQ7d9$jE!L^v8v@1txHM$<?kNLbJ6aY7^oN!xG}0jhd@7ZG*}g+H2rPq3YfYuwK7Yx>?Oy07&yGk&~kQxJj9vw7RWSLBDG}89va35E?_=Ehb&e;tcI40i!0#G>*lFTwg(cLDJRi%4shsYs;FlQQ~cC>r!b&|AP|y2?{*#jzEn|PAM{s!7hx|4fuX?*Xq65B`9!0eHQ9G6sPmqWaGv*qckI{kBy+hX0HLD?Oa8K{xKnpAP};;FCi5}<kMy1JsW1~{vjPiKl$uTq%a279lw!RSwR5m^EjVjwnP*jzW^QS86X+3-L4D1~jMN9;J%k@X1spD6TfHnj7JOo)>ckhIc1uHTKz=mun?2RD3`!cnmCDjJ?7D8vX0qth4OqVB4Ry7Vmo?kJAm=XBj0yLMHl76m=T}ZQ52D(iOJGfZcFTH*yw4BZh&hbnn1=&DV9}VN(=Sfacfu5~^!JZ9!>7W-8|FzPNRGMGz;?r*8kJs94@W$BR1~k={~cVZF<!Zpos!cVmC}C{2}z9<Ty=+TDf9)qs9;9mqvS)M(12Haqhz(p{wt!xOB=TLVItgdTt65AxkEIQMxPxO`Ev-4?tkyH7%XMQu1(x#m|divVuvF4#rFjv5yB|2UVfBSPciWtQIXOR56ggeeWg<2Z&60Cfux9+UmQ>>`~N?p(-Z_1I+5G5l`v#pV5X$FhiQzUk|{bBa^wOvA8|^|8URI3^SzDE0EVd%2HLdDUTdxspatFn+FOT1#D*8E_S%f-M&AeMjdeZ4@Bzl^AwK*gtPyCQnhMp=*TDZ2ZbMDdjWR>Y%6U;{BNJzo`J5lV%WbSewp1V6F7wZW(W?JCF)p7;sH5wA;dwdaO!bM;h+LOd<$WJB+X0L5K^=@Ctdq&Czbra~5*os!h-wa4wwl=`CoBlHgYwfQfNPLh#uc-XBM^6zM{sOR;kge-CqJaR+TcTwTu{&&zV4=w@Xjv71_Tx@Aj@4SPhHNTNAduO`0OSe6ITV~YPw0#m;V5&Cjim4U_1I=PDa~PWVRvC^kf2-*}frp9PJ6h*i}*DYJH$4=2~K^N@p8ib3a4S7ea<00gFwb)RPUE-JJ-maHL7O2B#tl1`P{p^o*CnC8+h5C>65CeN5Lo5W((N&PfR{s`JeZSWc0pxl1`yq-~<1(e{-g;4X?`lSnyzKIqS`aAK-=+FPT3+ydQ0C8f$Twt!&EUakG1mQkK((sCP;yegqNKbsxVIF-Imh%&65x1n>2{qF!@N>!rB0F$-841yZ-PwK|!--Vu(@p!ZqW7j0L(X<MmQDzrO)n9j?BEB66o`6psHD%C_9MFIOmFS0Y?DU1#+onhmEpV&U#x@-ApB=}tE^SbI%gHXQ4LPN0E(V{<E>7pD%1Do%UWcx_hE0bVQ@`F|>0kjo<Q)XpnJ54(?UVZkL1q~6t~6g}ysHYm!GCw4{nidZ^FSV8ZN92D<83rbKxE`kNMMo5eHEASQn|J|avaBY_<=)@(pyX{AvV0D>03E`hQU$JH@tC}pTpelsJ&wu!NH_^r6TFv${(x=l*1g5r5d#*|J50x09b%3=<LgjGjT#zU<ALk`nTvrH91kk1paBLFg6kzB2{#Szwt48%u%PPOe$Z?EO2Nc!bGYkr%YB7_XRh=T*6k`QdlO++wiMnHyn|8q~INFLbC=l^1Syso8GI@8PuVwjsq{cIkBXm3<KsyDKT0IXf|{|tRd^gO2{2FASM5iJdYx2()_55=!y4qQifEP{CWD~9!o+p8+B_YQ^=0W{tmm+(-3!pnNq?RY0EuM4iK-l&28`XP&0c>xTR|kMeaau-$=kw4xn!q5St^M96Qx^dI2}g3rudncl8(?;;aem5_;v^4z40pT~U&4L-W=CcST`z!ln7BN|l98I*K5{fdd9mx+87k9l?9T+8seykF@EI7-zX7W@XW4V*R1IrF4=NkhC3#z~w}I?4&tXs-pxvMC&fV5#vA^=b(eSYvCIibl?h}P-l$Z?6@MK7Jk1F<Y1g?+?$8N_e*eYvB31VrRMFQ2jaBEygaWcZM=X9qQaTc=6UgZC8h?qw8N+XCD&kAE)Nl~hJrRY8)`y{x1|Z%ALoIA!=^ECI7`Ho1UQ^X%2h?+w=DkfJ^zqo88e)C3_4IcYE$o^clGDZ_g8`06cK@)A~if+plenq@7Iuq)f6$x=g}c{Q}meJ&vYXl!hWGsSm?;MiYDu|w&6<^;4OZmDa#6)A!h`Qsp&%HOPq0a%&Na8kr5mDSYU7fp?!f(a!d%Y?m`1FN2fR<%}fZB&D0YoWHz7=YSmSA1K-VajbJi*$o(^_=!bnmgR;l9zjY{_D-~Yl8Y+pNH7^{Ck&=T}n74;dY4W5XXhA4&#K*gZ+BCPs`9X5xphafzrz5_-j{E~mrH$Uc9t)8cTTL4WQay@Q%U~2trv8C*mFJ!WS70*wtX9Qsv;i)1MoC`iJ9jF#C2y-=D`{d6xI+cFxQuphx$<Yb3!RiWCCEx_O{4J$HUWDF^A`5rH9Y9gPn37v1i}owK)MYSj^1_oqFa)*&whTfKpCq}?h$br81HdCCbNG%+4#^{3MN!xnQ|mlwH#Su-%)iqoBlxsD|e{fm?wsntSo3yM7iqF=Xz9A9DDZA<9EV~RDoX~;URQVAY3up_?-;xEfb^VQIqgt*<`VdQ-W18BTQz<M}ej_Tfh5Qnl`tF|J}k?8310THQ){if_5T+!`GNxu}9JZSZgC(T95W>&9&y%XeUruSJT}IB3G*}l4spTw2TK68*e8j$7*Zk2F3(dOYfO7+IPwMXN>dIzFSQL)11#1VpCro6xuFstjlPI`-EiD?Jj+TtoA~R_#!8XbrOz3gO{sNfrbP&=MZLbDb-q9fiR3g527Izak55=e#IUppo?}hm`5p~OQ3Dr$Bpj55AZqAKaTjgK&<g;^Bmd`CI)kZv*P+q=#st7=)sMq$#&C*4G_XWf;kjc0$tVk)onso<}T7^(?A5`K6OBVL9J9j9D0RjX7{Y{L5KvImlG00UbKCU2D)PV{Sxy(7C=!=^9)lrn+5CIiUa2&B53YC$N&LXpKL(p^xwhTRG+x*e4&fhMdn@nr%lw5VEQKMIF;6R$SL1&7f*oH58B57GqY(#Bi`BvUO)ZTQAw6$KV?chfJfR1%n~H(bpnAtmlBmS%ON1Bt4?L2j?RDX&a@A60c4N$N1J`hY8$?aXYpNGZ6|QgEGdGv+>G?t9-00S77~&3wf}ydoFTaR2O!CIP71wRITU3}O)NS(#*VZb$fPkx?xp^r(JZ!S07v~21lQ}LGF9#E?I)4JR7XlA-OlKtrBNuaL*0a)MNtz5zPB8|2}^^4oT?wm>(q+Qb4*W+1Gz*?%gxnjric}>8l`o`PC=bc$N-HiY%Rhe!MQ8lqZvJBCPo=QnW4`u1L-Q_$X-IT3+1er;$;%WFBiZv#GzXJ-5)5z5<~mWQ#pm0nOS|MyPeg<kIUKCiz&rCp7~d?ncbDnXA#>GM(t3gSw6wgO#7VdH1TCPh>a?Tjq8jFU*l4ec4zDB7|)E#;aM{DWPDMpAJ!+Im@yfqjJ-F_4<06-3z!~NbvMm5CfY1vx8Fa0)oArwN@^bHCe|gE!_Y~aY#m|t@}-(@^B}hJY5f=u>QmyjW}28PHB-jQO<$PDzxGWSsu}O1Pwo@|+k4rH7OXQGcfLVaDPWeR*=9yWlR#XhP>{t~{5Evj+cb=BHoP(~S@Sy!=CYO8clUZ`te!nz@US^`(Ajs|jvLJH{?lBuy`V9tdfnxnpF99~d482&laLL}@N~fK%@VfPZYMl2&9sdX0?|;DY7P9=X=254EHZ*a*n2h=cP+!g!6Oa@ip)&7R%>9B^RqNy`hc949PwZK5bjl^vhc{j_JjsGyhzgbrXr4*XuEqEA}(Yc$ubwRmOen_!~D9`c7TJ~0<%QEvb&56l#@e)fp&-%<TC#@3Pk2s3oRX2)k(PYXMHQH@6w7mv4)?uSMfSu48A}i&fFO>`$P1`9jdy{xJ@O(c!SW+D$&~gD(6<xJC+Lf4T59!0zw>BX(Z$mEXPy!E#@7oh_|yc1^@f}Z5MkWWaEv-S~);rvVuW#P{8?Lu8DB9RL<)op+Prg9j1J-&wz%_F@ow?(d-Q-tHCt@!%Vvt+iuiTma~<Bv^>vH18VqmN580pSyCFSVF1SEH|5ziE&W&Wbnl9gFQlx#<+MaNx-##PqNt04jm$oj(m4|BOWqA)XJ!hprOwaZcN?$!NGJ`1Us?5)Ye8lgi-Gx+P}b-|fjqp0r?;SHWH7dKr&_5{nzqxE)&+$fsr#$V9&ek3Zgr;FjzUDSAxm?ngIORv<Ms@>eLDwSxeLwa;Z}+16+51ZZ%NO;Gdjy@XRY8GvVbplMFROnlUJ1pzB_&u3KVmzzA&r}ltnxdx3D7INc#w4<<_Vs;zOBYlX-A)AS2rdq4~<M-0_(hDwarRA))k99G07F0yJcH>Ijr;<Vb`vI>Jl!5ndb$Scd3vnO-7n^#k2$RX<HXByZ8qos-!Syc1{u8z!(>5Kqwr0fJt?F92=`sR?RmWg40}bZa8#eN^FQv{BH)UGML_A?{pD<m!8libdQgCjC+lLPp#Zndrtp(?8)Wh0k#6yh53Tg7@>5<xah8OwT%#jR%1X@GHLNr|uVB*8jRyooLY%88ax*K$ch&Rmx8TQKzy??Xh>N!THPbVME^pI#WmmSx|J+co)ep68)k9L*XJa!UfKzLVr+h+;%9y#GcTJ2bsY)z1(&#E5mCyuuAE1SdH7;(ks;@3uRPaAm6b1GnB}lC{h(6Vg-Nmb?Q~T@D-d1jn5!s194zv^@KAXi(#0nifGt0Pr?L=W}%*P1x3<sf<(F3Ai7x_KYcwf528Hpm(?^6iEzuiQ#B9pBZJbtU|b*$BSss9?3kTaCie6#hLCnvT|6VY2!T$Yc8U){3yl=5P^H{H8hd;AU~VT=8inzT%=P6PuG&XfJ(I&XF8L!rxjuqU)(6l%^mW?SH-qY46+2;;lA6OnZ5;Obgxq3qhky;-=8RagDZ5&vF~DCoDzst}fQq!DNi_supKyc?BDI73iy`8AxQe93!SZY0EL?Eb)o6{B4A6Np@Hv^MwhF@LF{w}(Jq3gxY}o?FpY+=X%87tcx)gvD6j;4>Ql>EjmqPTRArg;eLkyeMh#rTi;A<#$*+Zn8+A<361e@Nfz<9?soldz$iHBY~UX2W(E-r9^3otftM6z2+h{Nf{CoFznT_p1RK72d#vJhHYxRIgrH<QD5%`urvHp5~s_JM2+7yE|L9hQZZQ6g6Ne#B*)u9(u;X7Eyn(({=JQ7r_(NIin*Z+U#xumy&jeY<^wtZGW?L~WqTw_M{al0`LTy6MVJPjg9*Qwu`r>Vp;kWg&!l@wEPzI()X~HJLV}eb^d~<s2ME{|5{pQs^@1`9oMWtkYYoIF=RmEqPsl5(jX!m_Ykt{{kmX0uVox?ftwS{^Ld6<sl04U4PMboQf}D08ke$+U(T22FmuN@_tZaVQ#&3p0~yt89+A`&~Apbus}D>3hTi$YyblY6%Do=jveq1fanh}cUY+U^ii1HttPm*@2?&wL>7lnc!pt)fc{aA=<cmVbJp1WfpME;fE(ivMb>$C4?z<8{tkQii1nN#oUD3i`$8~qc8Q}D!HuQN7Q}rm6KBSKYYmm7BX*glIFE-rgMo{`2098URf-pt+S%|!XxjiEup0BIDN)8eoQyIeA2z3w>iSQ`c?W}wUU_lE7K<N$DEtQTC=w|OU~8g{MJ2X4AHnd}0RfIEV5Ieb)(Zq{*De!<^p-1jn)CwlgyPY5;q&Dteye6svE6GJQ9g7{zn(kd?N&trmU8{ct>Ybopr)ILIwL)PyBCwUt|oRePbOSYmm%GRCb*^BBj9_~WH66V<g!nIpD2CzA-?zT!dh>I7&$m<^D&wqp1XnWL}J*d!75y1iRcl^l7mkb``+MgGAv8q0&(mYk>?GX8kgz8fWms@+HROWzW^~GXtGtdCbcJurx#LFlvF*LCwMWwbZ*hZKr>f~qAi3cPs#}U6e_5da){N5%1e(H{)jI3wS<dIRE0cb5PM)5g-rGZq4IUnaI}3Z-y|Kc)b%bF_kkNJNKYXif&9+^xJquWT)%>~{2&5I;vivEB}3ynrB)sq5^)|dQ!n3M33*rseTnb}2qvl2Nr6qedLz2aI0>(5-!(;?BeMUbgVOnN^=aoGjyofo^5n1;@`3PxJfI>G2A~NWfqL#15d_YJTy^?Il97TPom|EVO0_4+Qb=IJ)aW8Mq-}{`@LVmgO(m5B-1n$Fg&#%F+QoMaKq>O=3~s95$WC(e=ZZp#o}I0fo@pb-b3mguJAIOnhBsqO4BQHHIv9X~WDx?5j08ZHwFOMrEUO?7R7y)T{gd-uJd9h#F|A>=4)b8a1~N|0Sd=FYJHgBKM(PKZ$94t#&zf;gH!bEE2=yH0N50?)_PB{t)^=y}IPfVobUAzDmWp?Fr4D12kWiFv)66F*<gV!Ve%58h&w^I3AjbM$iZaFU{w*nG<o;~N3Pht1Bs=+w^%qa-*imslo;@lw;T&a<b9I}u&*|Pf=p{M1t?J4R9*rG{#vanpKEP6_QQ$13kkE#7He%lD$y1@ih-e@l&XYvX+h;Co`sfBW!pp0Ums%It*cl<@YeP6e{{)9tpn2Rf)L?u1(c`EB0^qWnM^L)lqfB`L0{Ew-PerWlcO$-PE-+lk>NaAgv$#`7^nNQJiI|qdzX$&kVs?pDOE58K*t|dWdtLdgNw3@jMjz3-z{9f~3*rKAp1IVD%w^l+sqTo)L`47iX<sg!FE@fjD{X*H1qWrkIRc5Z<LaoT;(jv7X4(pP+u?>Ih}QX)G6O5`5I(S5#JAfSd;`ko5r{ie*cy#+l$vY_&BB&(K|=<waaDULFN&$V)73nSqQ7xa=&{(qi%vr<g9QNthE`wLdoYh4yZnWqUAPql#sPX7ckh5yZc|<JH8+##nPbSn6c|tKp#<T_RPT0Houtoh`G4qOXy<Jzkkh*MdiT6cYYm94&}>60l)D}d5(o3vud0R`#m9W9wo$E^AqsW2tc&A1iH1a^b$Vi>bQI~HGmPVV)_Z-?2xIC7pX6Yyx6;DawK=&I>L@DQY@--!kxarmRY_aDA+rWp4U{9Vf}-Ji*-)2@$#ZLoeT_@`58_z^hCmur^N-8Vz8!jW3xRbyr;%lBXMKsqNG5Po>rtC%A{M-r%%%i-9iU=M56YP{#vkj9Z5|EqqYe6MxP~;nTP9^J16m5olfTi<Ax%){Jr5TYLJ(Tg<`)~gkeU=?YhWD$E4vsv-?jOSNBg?nW(S#~1F&~2vL8rG>LP=Oj0{P7#&x6z9uuv+OU6bRht7pWje^}=Nb5)XZ-1meK(p~F`=j9JgLQ*>29K@2Odvr9g=grGX;T58En<B5p{Ki7u3QvhxU+z=<eAUP!b}%*9JD`@Gza`rSqt=v7o45icr?j=JvyH9;hPBP2Y_ZrU;__0^FCro0S7kPLb?b>m~z5RAE~_mWm%Vw+CHoj8=pKL)$>!~WOkBJW&|5`h+&_<CBn1blXWp=8;{FCAkhA~>O7ii6^?~8WmMTc@R$xm#$>RMhdbW22*_X?swxw(dTij_52<sHLOe`rgJrJzW^yYzv!q3$_~1?WpH)#8iB}YAOYE$A-4rqTwjP<ZCk`>JU3g?0POZOzi2%pkc6+<cB7+9}h>f#HbbyI~5M2$Ss6@XUFz|c(;n1ezwS2|ni=E^uQ==6uH<p#zuTbe^oC=lAwgfP^>=rjIwO_Jw>8P-bWoYfBvGO0)g4vV<ZDhvogt8e>Y8;#cz*LiNC3?Wp%00+yr5$@?{GK!E2ov_qG>cqa6ecgiC`ZDmr6m+?OXZIwTv94V&)hqAi-Q1qk;l?Fzg7VV*^#nb7>p1ojY$p)z)}RzB4mz@*#yJS0`>;wS$GYqpoSS6rfnrCUIaw^Jm%fi>_}|#1V6Qho>;dmtHYcGlT^HsNu4faKs)J2#=j)ld(&s<RvzA#+!}4j{Uz<~=`%oEvYf+H<V}D)WnQ-=5~5;2Sq5F@Qd0=daF-7AnIjAW@s~yEUN{6^<QSq~83a;U(my#<k2jrGr75d0{7~4fe7O4$Ar&(c19*vQ@xT$Ep@LRvsgH_?&cgjm?dlM{9X`b*6F|8#y=o8Ui!u-1BWqRhWfHHLDr=%pW0-c`Li2Z;%o_v0SbL17dMo@Cv74h@Vk8@BJ2f;MEE2d<k0&gMu87mTKd$D3Q?A@OXorFWrJSZZ4@yl7<lW6bx}!WbAL;8)CyI!d>Q0h?Y!3cESaaX+b3DaF<T)cg^c)|gn`5q^wy4G%4-V(<ip1&7{5@}NHb_O;nnICi#}y|@kFf)3OT7-T9u@a)Gmy8q((m!!Ouy|lo#C1?;;+|D-r$-{arnBSq#L}?8^;~J1Sh((1Kv|R?(=8ld0n2>1Se(mf4`JtM!S3<<0IgJ07$9&$^30*r13tNo~H1C$}+2f{LZRG2h=CLML%Aq<*%uL`rb*<Flid4l&=G|kD+I}C$dg6nf|rF$ktwsK2{0)8L`nRm?MDVKmY(}pPji^zyNp}mLDWkW&je%F~NRvNk%O3{7vz}98|v<In!#2PaONz0z`T-Te$$2SUJOMtgNcn`{Kqxq02nwkG#rZyTHWa4lo`>pyDvvBE7WxPw-olDJ>g9DmIhfTO`z#%HARmC5L%J1<u;}ngvA;R1(KNu2=&8iE_`T))Uwbd{&}-fFPNUJ}1s98>A8OWa#>;J18cKSrBXq@%_D_E#$aG#$|wQElMeKt!L+jTw8F9*V>(ufP4*6R`BFC+5u{uG51yjwI$?jV<MhKK%B|1J*c9#C+a^SOxBRL5^!^D6osas#BByB<Wyc{18QCL8Xuj$Mk?Sm&Yg+66hIfM#(<`O)0qNxox&eNCX1#w(p@i!?jVhdEYC)VBAgRMUxsO!>w$sMu1tNFLJ>sQ(Khv7k80{`Gp}q3F*!8XVOe3==K63BSo&h(1AsNcyAFZbf^tX!Rj)hic0EOo=e!(}ZvMxW+`g}<nHA4W9ah!~^Y5kiy=cU=RHXoc8Xri~=Em-_WxZ2s*nXI4O?y6CoF3#(UW${we@NMnaUL-j{|Qh1p+%RLxe&RHGy#Xj1T*2+%6npYKZt!Vh=~eCzIl!9&e~wqsQ>X?`UV&OzGaAO*p{RcS1EB?T}|2rCOukm6>)3=G4;VKl#c<u3Ni!Qv^_qyhA%kB@_t3?cK3b_h-d<8YUQ@4dqp38LYUW$(9x~}cf~`j^@~~)d^Ca{TQp3&2Tu4iV{S8pg;z5CM7N~<byAOD7!W~4b8n4PIbYjJ+n_=Jrb#u}b$uoH5c7dW3d9r6ZH;GBe$J>Vsn*!OQ!HIh(oSMet`e8@z_2`)!kp$UbYTzEew1YSG$UXj^2cX^5bgsBV#J?<%R7p`a#&g)?WB=d<jb-y2OYY%OTb&s@JLmS!gFg!jojpGM@G!cTJb_v!pFf)CxUD-d}yijk2MqwKYVm*BR+I$A${`4KAGa9!;Qs<0?(bdii&I08qpWW>yJ8h<pZcrjHJ71y{82cTE;<Ji}RS(=z0rsSa$w1fu6kbF0XmnLv(7J)w-gtw`Y6qVv~nb?Xm9OACnthWl~XoyGpL41bSm3pyqiqWv8M@wnfKw5L{|->nLLU9_z5~^cmLj8hn#HN!`&h)8pAe1@0hZMdOAD+}6>P4`Va{@oKeQA^DJT0U~|?xZYF-!uJjXy`T)nF0sA9z+X*}y{l{sAz07k>8OEEE}8X*8=!dYBv{o@gcR6jamd~fQL9iW(3V4;x!0QMGo|K^SD7VDrwb4)D*x{zs}2}!n{F{-O9(EicHbQ9lz~J1jp+?3ww~H<pgK4k{Ht-p%;N+7(O8scO1GwQrH&M-tg@-zx3Vj)xa#a|Hq)LhUJ3%JTCqY&nSU*!yeV%X!7mg~JVF2u1BX5UhKD|9ZP1`HLHw9C)*<G`8%C(TsIJ(5o9W)o_sYen0w++XZr_Lac<2GNC$9i^x?;Mk2}_wBQ*VAzIrrXD{h&-Yoc4n_86Z?|pr)^2>-SEAmb0!(M=H61<VyX>W=mxL={p4&#xu9<CqW5jIU7Qpvo!NyZ7NJ_VZH)Ha$0s<AVo`LPF<v3?oR+ABc!cz@Rs?djR$`VYE9-4R2o7IAe{ojl}|}@v^tm*_9zC#=xQ=ejNOm@0E&JNCEgBys#PAd58tXtktc7!S{#&a$s|8zbFIlX^@ax+tbOuUy{yW?;&gl{RzK^GvaTFv^N@+0)j<aR-6@(d1cz0wy<Z6CzUUdM_DT!90knJQ>A4O~=Wzc7|Hlua=K{C1ka?`iqY5L0>&F=aC^Hd(M;HK)&Bw&0uyP!|!+xKJgF&7Li;GHWGg5<q<UX`6(LNZ!nZ<TzXJtomhp`4UrAMVav8by*;q#Lv>2qx@?;$rmAZy|Ly;!X#uwI-oar&6?Io^>h96pzHAx86eJh~BOY`R97{jYb@V)+^EGjU@2ggEh$apxpm;J|^;#SU!6XEqoqyuNuM@q$?$ySrq5<Z@@s`jz*nqVW2-BxSFrD&<oxXcH-=xKdK=7149XrPS?(69SThA*SrJ6_Tl5%`p=Q$fd|F@xg;<lz=qr9Yx7hMCeIsPS?_Q!75oSQ6~1F;FdBF5&EbUO^q9bHqg79ZLX6eaH2%uw>$~zOV{oKFaX#x4xYs;Q|}XmC=a9>D;TgdHroh;qtpolnaC{fmVRhe7UFkA3lyH^<PZb_d5hJYNd45}nC1Wtgkg`IkAVx}2Q~0}r@~pD%HPNbQG&`T2PbEpX1C^a%rvSY3tSZp!WzUmUaVtHf#{g23gfsYVP#z|5ZhI!yCdq}TycBZC~TRLG7zy?#3!^WYurRFc|NEcmae~?WmpIEL#56-zo3F>>TviQ{4+l~v<}RpxasDh_){)A9E@Rbh!^l(c?G5L21&^7<1SeOm1ynBs(hBz9o3;HdgdV+<O$Lt2n)pu&c!{-IxW9ZE)3S__!kY4>w&A6-2N8U?%u}d8D!Lp+kmy?zGv*~GM-2}N9qx%J0&0a4i@oXM6pRl_C`d23(OW>f#rB9zi|;>q=s%tKF<=8b&>`2O!EJm0m_yJ0{1vPDDX=8(Gc~Ih)U3-q|1#dkq_FR_Nf}ks2aOi2;p@RDTut*_<icPluPehK+Cq6WmiY&mnO8XEo8eb^}hw~9MUMLo1ZM!QkX8;s;@?;s^19uXA>?whH?E=c!cp?f3_r_*CT?;`N>Bm)Oolw-q;!~0fg(`FJzZ&V<0XQC0ucM1=-TWTH#jdbtMX+W}Fao0OQ4J403Te$=>{7{&~p^MFpUBq@<Iqa{Z5N*vZVAwdhb|)KSBbLkcdEY<o8Wb(KK`jF?1kT!$bvfg^TeCC6g~>U@v@Oe?kCJ{1zvc5_LdoD&6V5+`}KjtpMJ$K{64)YJ(`Ovwr!`=>9f7}1fv2?bH3O|&L|DaGK~CNg~gJUvZTH|VmOWpyA%&J3i_%b(&M=XVA@1+eA}E0}7gJgCIY9`55#a^prIoY;VW?)6w1-k`j1D_p9LR4e&Vq854@?_x861q}m~vp>oYzo1N^5Q(C6SSbQ;zBEc0#oY)@SG_{Zp_AxuwbU_8b&mXK$ra(i(t`g2eIK{QgzF$7b*o*~LT(}35E@##*&*r_X)(`+VDbu%ZxUQ*y;{ZmMVm5!FV+?kxnmPMvnQn$3n`+^O{h|^7X*m-)cv{bw4YaOW|%u^#iwU!eApLxSU*A5!$^ZsrhMp8EU=Y^e<1;1Xuyu_fL_DCL4>H}yRtyT?ywiCqM(x{cBNqT(n$vFik;D38I{0qn|P$kh>9cYvA+t4lzYVJby})z+R^>gX4>$3r4q`DIjM$U1LDk!D1><8s*DYAnOC`SzEuIC35p1}E-|YPiT!s)6N%GdQdA91$ohwm@U$o(Vi?toOff;J2s^dKhp<O|8XpBdNCN3%b1iNeDiJ+xd5}`8n+CDYC`9V}mK!!LNaUoIUfra&qVzbjJskn}*FITI-3LK=yxnol6hrr_UOYLzH5^MGm#$Ws01*5zS~i+}140pW(P)ew6t8&8!+-+S-jKWz*|09NXW7cMl>6M`O!$X7kf%wl8g;IO5S5^fk(BN14EC&M1|P^m7dmMQM39(Dt^WXPj0^bXQlJ>nn$*Os`S0dT8335WuHuh9Hr5giEJIC@G*u$Oh%?M+@BEHbiH_aRRrylQe~WE*8f$aW<g$QG)wlWjCA4of?b7Cc{Pc9UThiFn2}uw-ZE8eENapagK0*QHFqwKEDZWbjfzU9j#{cbym&82N{L&ZlOU0<4-uPc|ZW;M9sLArh<W}JerxXB#%f3oK)a~p4TO?Ef37#Bo5xB!HrUL4xqkI9ew~dir1W42A@mGQMriXaK{4Al>Pte2>Waj)w8;ju;TN=K!&dmuG=ZF|ZV;C?#=f8|5KnZ);i5-?`C6E1V*m@uv%k|_tHTPFRxE<R&EJ7jhuH1C;O6mFIkeN5Y2n-bSfPmP|F9i&*$olhJv^d6pi6V$I{XYZt9@jTDpa$`M_&fF3X_FT@XOTw9B51zjJm!(d=MZ=3Q0`jUz1gu0wMM%EES4*sB_4H5`^mtz1sLOWcJXECkkK+POeDLNx-*829DEs}{&G+|l>UbPOExb0IHCw0DAYJ`S7<Px`SoEdiPU0U#(4k=O@4d?Q+eR(6%Brro34&UV2lENDo$sZ5x13eswBw*F|3xCK-UI?7@hO}DJ0l-w%B-}B$8rUrXgWJACgc4KMYWhan4XMx2oUaoj0C*e*bkqAlMUpc0W1xS2=Ahc=52Xtxbyr3-{aOo5k)FaVpq3H=Rg{zdB;fGHM)5Xf+o@Qxc6UlVMCu(cF>q5Qwux42xzNv##jyWOAcNF9>~>xfzVpOQGuFc5p_Oe#RLshn5hmwOkt36C?njW=bN?zu%P3LRXb=EntMmB!KSkY0Hs33-^c^0HYxy@SRuJo;E?gNsz{D0pdxzF8Bgzj4~*TC85*O?5IVOtp^7ysx&3x4G7Y$XMW5XJJQyJsJJ!IoFm(DEKTw%;~93b%Dm&p92%pf7i+SwkuGXSvu*-=PlaMlHzGPiG7Ou_TX%S|We5xg_ZT=)!b%Eo(fF6lhn}q~MvBMELxq8f68-1m)8XqN5aHg!7oS4n<)49texyFe>HRE$h?>eoDUttd-m&WAsfazo*R5NBbtEeDKVRq<5*=#frcD4vBpy>hsTUWtWm+WxRI7O7DPc4jFh$f1`uOnL&gOcEIDRTEC*1_i$|wdam8@RnlBbR(NML@h26dXqm@dvzBKjHW7HlL#ETRHWrsPkDaO1^(!;h+I6~4k~=r&yNPR$(o1E?}WdKC@~*dlHPyo!E4I3PiA$YJN)71Et*mB<0lmv)kg9stFk0zY{3Hs#hPfh1{2i32l_l*V~OJ5BQI?t{$jrT-UW5F{WQIGE0dYPlP$xN&nhSlzjY`LzSt*A<oGxYojjdj`C2peYIBB4A^QTmR3o%U8nWnV54WB%Sb?Ll#9$+jE8R3G{(LBew}l*WNIBH<<+;GFGa?fCS+We9{k`I$#M*N@827?R?fGGbf$uQ`=A4DlR?Rgyksl#}NYzVQ|+x-ubKzj^V_=+?KkWxce68VF`bzps(WOXg^n!P;k3<jssI^q_8x_8oD_r@H1!<tfvAzpKR5aIf)HvYSD%SP%x`Y_cH_JH}>$A5L+SJjJg7$9ay$(sZ8^CW-UGXPjhbe7n_zJz%Ah^HBHQJ-0(Ptk`%?m3R);63<au(dnC!Jz)|92mFoSP_{X9mWclz#co;n7BjgvU1yA7#e>6UJUC@7dUIx`hzZEy7YhF<#Uq6EeDky{)_=3T|5aDKd#GiSu@{N<4(K=j{mcNXf{IZGVhigQF%fw}4tz@Ddhz*@uX7Q^lh&>^5x8GAarkTD?N@OTI1|Av-N~3h~Q~r>BUta<s1L`Z}MCpKObr717USgy7*B+Z;0?L+iHS?1#f~oQB>RJgu4C~Da%ccms;77uXDj%Me^<|h8R8fMSza96EX($*XY4wDY@>N}UDWT|^{o)CaQ-H>^EF?Un&5Z;!!jF=i!~5X6CEHQCX#=n_VDUJsmYqNB1Ba^Mw5t(^9t~JKps6ExT>i5fHpEOj-Ym7HoJsEG&o+fPh;qSfPWI;{+m+G*WMSAfisH~gM>qx3Vc})c={8agjo0CR5#j+n6LZko_KsY?E``a_6x)u*mJqA9O1v<j!A}0CKX&Oa9*;om2?tRD`SVMTwiChEuN^xxN=J{LNF}zdgi<dpv?c!t%&tk)JR$3+{10`E0Xe#@*nYCP1)$CHwe<J_v*%PX5ocDzMy+6pAKS?s`i4T?_jDz-OOgt-ioRtL5oFlpZFa{jy6v?-d1UieGCoPL|KF}<RP02Je?sJuY+N9(GH0I{;yO#mHo;^Kj|6hWv1EkyN;z!mI+y(+;Tj)t`1rTQ^1XfM0gEH}H$AZuHhHwT<9o*I4ucm1I%ZzB!}e$xB3(g0W(%f$#@b^YRzlhE2y2H^=!{BnX6P<wX0*>sAn(L^p)eAU>3HR+7TbNiV65aCn1|S*QI;>j-m(tHZ*v`8&3#|d1iBEwOEflPfW$n;p~}p2!sHG>;?sK_+?ga47Rs=|kp1f)4hP6atM1{kHs;e9r%~uDcx#kL&?$O>wZ2{&U=(tFpRfTzOwOY71>T}cEdLEg_S4opLwAmXQ@*9e;7#Ez)w2`&x(7%xlt75`e|%5k%^$BxdiF?VZ&Ndl;p_10m6A0R3$d<lUmp4S)4n;LY&|0q!Gt9n^9YO~zmS?waE3`DWT=y4NHzc^!#*ZZM4l~2W*3$Za`rt)wkuo$s$f(gf+AQD0%eUhv?3n+iBB=KHw*f%j3E693&Q~)wW(oyVtcPm<yNL2>q8lm+j?KWOi)cX;eT2b+d;u!ZK+eqR~EvI1X&&AzvDIhwguh_C}6jJ`h;UOI1Igcb<J{nPU1_$E~{LT;Z_|pG=T47zwL>8{2sSaWycZ^L+>|DNZy2qPnk`J9p4}r)lebr!G?~NSlIZsIQ+*S2sSUg{A#(0#x<A=X^AS6(6q>;>(KrblEuC|Bf<^2?kAUfYkM_S08i<vJ;Ph@WO2e5I+i^bkUPl(SIQP*RaO8NSUQ7J2`1vrA3P0dmyQ_L;FUwmNYB-Sgmfwh45b&~3DiNRRRj)TSE&SpfX=YUQE#jPxQfANA}qSY6@TwS#<RvZBeR`H$0(iyatDtK`l8dM5Sbh1Cz8lP5lyWe1`qdC!?=nvFiN~avhdodgR)d@IG_omPy)5v|8~oZLZS{l0QY2ro4EiSpb5AYdhyEdw<aWQ8Ey-OA*d?}W;aCk!0E-D+CMR8*0bYbRJvlBvEO_K$4m5L)Qx5Ei<sAIZM+CJdzlk7U(X}Xrp)%nT02U6thQE=sjhRp1IjMsgY#Va^g_vN&bVs`xVnxhmQdy~Y!nZiO95stmNYPtbHIQtLxg0mM4!r`$W`vbab~r=-~HXY4c@|V+saObO=aCk$QHNC_G6}$928(hfdPd8hX9EHjjc76I3Vk>oefYZ;aInINcB6<j@{2OhO$4UXOO5LQYlJ}{s%|hK{FK?oB6&U`KP=T<Av4{f*ke9I{N$jM?YAYNJwxLww-EfYNFEK@BDvTmfd{DzNBqM54EYRS`)pjISM|SFxaY?$IbAQ{{HTdiv4No&G{d~NTU^EXHGrLJkxVkxjT4i&cE=z)s5Jr;>enr-UQ(Gx*a`7MrBzxJC5sGWK&MYPKj8bCyjvObuF8V{q1>n)Mxj)lSjDr`7df++%^rsMCFBq<l$TYNnU`W=qNcT>khP;n(g3)Vb4axb#BV|Piv8w+q%}%8yoxkyf4m)FGocyQ{prK>RMC>#8w4Az0r}Bar7XV-J^TGNQDl92bc<x{X|dnB<txE8$zGwao^S+02d?)h_F=E>~jcrNV<$*A*xAPHED7J2Cv_Xv$B-5ylm|~T4s67?(Wb&yXS0L@i#@#XfAAVuElfuZ=37FmxlAPZJ`gG;m!;=8ZELkuFJq;i(U6#n;_+XYQtkhTezV586Z%Ds2#nr)`h{>0LEaN=H}A~?OuEZunfi%zV$Xph?&@)Px<w#J$rE%11rljcc4d)u?;UituV|+Q(5R@ZYz};-My?!E0)8$K`&5WOjKDGqI_XB;B?CM+k{|v2XGO))CL&W>>abld@Czyr{XwnONKGWz7EFi;>$G%Dcu{3Byvjx5{~MqWZU)(0CO+^95g^2j|t@Aa6Fhq`I>!1;l)k}(t`-Y<}hg>GKB#F%diZ}AYu(*pbQkvHW-0X8fTmcbp-U$fRx|YnZUQ+i|<myep{318*UZqH31Dx)+6$Ai3GK0{18YtPNt-80si{8f515sjHEnKV)xn_7FjJ3VkQ}K+SBtW?=VGSrmvfx<0igm+4xePT*RSNi`xg_3UhCTxk9*d;>p`%9=c}+ARd`wZ>UN(=OTb7;Sv`6%`%JCRG5U}Tr=$j?chSzz5)Z`97^GkN1dpY<eHFJaCPYE3QR4QNM!7T(92qJd(LW~>Q;_-$yE8UG~XB}<HFi*7b?kOPFq^pK<}n<M_w9n%~I1dcoIDi{T|+VS?e2a2AM%;@4hsQ43yA_$uTU@>%|#v_Ht0pRWw5$pcbliax2~(U-^e(cb3i!2;c4;=$A*&V&M-ZVE0pt`a)Bn;dmsJc^DqVf+w>FlQwVxpNz#^vJ|>qDJ`Rdu*w3^JTEGvfN&k|=i|THx8MFl1|gk<xWbg3mtjX+MU9tKAZj0!M7px!887uplR%r5%}_+=Pc5#M)r&J!H+Ey7n3oLg1sIUD$jbX07j&<tGn-6<P@GQ>NhXM`$E+pcN6q(71Py0&n^%(`a|`LJs{W*~{r?Ai_ux#Q|I-;66m;X7)-;K|l!6%R*Rnu3%v+JTAAplG_u9hcN&T(+qsRH%Hi5?_e{F_Ummau0-p*G3st3#VGP<gR&)D7&U4)dHQIgy0sq3%6)doI&55o(gkBeim!#^A2Jsk?8{45S1WrPrh0&YwAs!)wUhGeEXlGgbUg{FQ4p)ALeZseE>u<nE=!6H@(XYbSs-;f)x@_s;{p~-_kNeZNtzlko%a2Z#52{AX`M6TQPg4s7{s=MSvZbggX+<ZvP>XZ3XdDItpJX)Caj=|)sLhZ-FqyQQ<C2yuS(+h|=FAV&#I<t`q{MU@FuTO!IaEybSnfs=bp0o>NyuApO(i2`w)pQ<VmRH_%WmyQebHFEqZP%9{Q*E-Lg$p?Bz~)S{hFJW!4Pn``(w(zgo%f546o7VIiD+tSVNNhkIY(LHqb~-fnj3^0#b~}K7DW&cFj6l}4p=U{)7k;WKEN|k9BDlTB4=sMzOM{1O80ds-7VMQ71Qf*r6uAf(qb8!P?h;;T(8SA`4Q7nUdmq&ba0!Lkv%|A67H@GNy&nGL5yF!5P;ka0PfS2kHvU)7T;(Iosg8b$AbZ7u|@&XE0nHCOyORyPB*WEU7LF#eg{eLW;Q*fMgaJMwqoZ#4=Cp>y{Ucz#gWcjKG;)=V+h~*R)P!7=YyKldSvMk{g0R6=k^;J*D1=aSO=haszdjY%p@#*kN>kO^(QHvs<QjC3)0u+q3tehBSx1S?>K%zmzn|iSk@gO^)|+L(BxS@n8(@h6^4z+P`V@ldxua~A`Lq{C}Al|0J>hvbxiGK#I;4e{}W0q^DLLja0K_h0MsekoVU?u-#mzTWbwV-`9KJ>rEjpmuiNxXn<#i+Ee9?T-@xt&ihvR%&pvQ3-Ue{t3B0V9hABSs$8<_9R-vg7*_#v27SQL+nlq4ApLPU}<Dk1Aw5rp~Q#ZZFm@VjoglL*xOl5W!S?9RT)NY)fqJdVscLqZ6sxAqD2b1E>U`;z>xQZ!rYn*#S=X+JGni_c8Uro%ZgNm4jWmUq;X`)oc?SW<ee4M_O{{E9POJtZ+R<0TZZHD>iJH-z`wNco0dv5j(<~EEC`{2{9mlHmZcffH1M#D~Fyp7BwYYhj2uUj&a1X;wX3wt1ePkIJtssE_BNb3m6y#sVcB(krBA&aF2fc5pevG-TCSI!2He0b%F*#@U}z{Ogfy0d9S0k2%5@HE+=Ti^e#XqaZ6s7F>IDkei&g_CJ<Z%O2`B+O7#G*FVW3f`d)P|Sg>zYHt@itcO3puugVfC#6AGgm`>3?7VRmH<Kv-%Ql$5T`s%8M)r1I?>2Y>cGu-j_<Z}<ud8+B)(~RTAL)DN2DltlH35&)WHcsw;Ll2MBOQSv_bdR{2DmbvJH?=T^b~VU|o5P27<eI4%j<7{A`(!JvEB#RH_X3>pezWTO=nuWh;{5JrSrLTr&rf{76efG-CmQ9ZbkSp*TS!d^jb<&xOoRt-PRZRS>E_yVpY>K^N^@M2ISkluc4~aR%vD88s;UFvZ!18rVY;kpL#Z3vMseLTg!DE3yD8ZSr%20D^0;0vjk`Ea_hdX=^P$+enStkKDqG5Xqa@k?1}MwRiAk<<y|jGD=J1#928<xeNoL8T+uZVg*ibgMAQ6J1sLUUAcIz$>KbVnrD?jwB8`o#!Im5^9d{XR*ZRO9;}n+B+b+h?oL_X?6tJ5!S)cekSBD&RQTe<7l-0?q=koiUQ!;Tirdu{LMJB!%BMS?_I8b3oaP0M$k*;AD1;U1nh<I(u2TZ4iC##84VTz@DNf2dj(KL|o}UGu;Ju)MUhy{T*;x@F)!V_2dnqve7)sC0TemDV?+FkG|G=R8j%80<CenAI9hWEc)fd{_Cn9hE;VmJxuB$x1s1?SDjq2R1D1av$t*RWleTvql^v)g5P7!+MZo`_N76l*hpzhg$BwzQvnTPef`3(eto&_Z(+-dMt!J~)&AUG+E6P9`N$^&X~<3+E+Scfqwp=k-Mt;ItvQb^BJ{x)gf;!Dz;(jmn>MnA=>TdP55QKwnkF77qKN!V5q=dXgqhiIUF8PNl~5_)10@sROJ2t#kvf34}TGk$(1%qeGj-y&k9B|yh!`%N3UDHHEa@}rfR)15fk7V`*!_(frW${W-FFU`xbL0k4Z=@v7%Cv#4gwu+{K(H8so6dUjZZY5w+Xs;zU{&@j$kSaE4=sW8sE8Gy`TDk(FrzM}}3q|D!c5a4wwd4w8QYW611us;C<A+CAHf@{(>Gn8`^J0u!>!B7SmW%BFwji9;v96vbNZr0w3L**c`qvf!xgm0E8Zht^#y}Se=+!HD*bq8g<4p2In->M!i9g$fn;69+ePVkJKXbO{VnyE09oP?|`>`9cUXoECFCCJIqWvdV4r*c;+cpQbZS*%r&t9Vg*lFEy?qv07(la+wKaw(7ZnE7=dVbvHOrAb7uEoI`87y)NcZ0!=ce6;b2_|PRzD_e{Ab_oT`j~#oLzS_g!dhG2e(`lwiyWG>Ba^52od`{>eAB%#_aI;pD>~(jX_Qm4LB2u8OKZps0YC*=TiNv~{Qv1mbVznCh}NNJs@Ri#3I}DiGd$gW@Qb$g^%J6|MecN;ySLY<nm_jL;xFEv@5{SiER@4Mi&fKP%H)6(b)t_RL)cCzWjWARe0gaJ(<non^b@Y1IF6z?yiH=2lwNsC?qAqI-`6ZD^yVAzj23Dpktc};E%fj;A32!gUrlia@#URTX`$#>Dj)~e@}s8_RdX0xBE1kRgV^o^7dbQE2=Y^%b<p=9Ms<k)#)t|L^cEdrSS>?`sO*Q598|bP75(Jk7UVRql?LG>)289^nW)Y*Qh%ETis;}zA{-7k@fQO4@|#3a(XW9PqVc(1u<U)PC@O<iZHp$B?T3L)B#E%<UT$sT>b59i2o`n~PA%l`iCB#Jl}}wPBbcEnEh#Bm1n=v8rgDBEXvBOWO7+|c?Zq}XTg=Fb{N>17*Xn|j8OO=j91*zpNb}AWmq14fZ^1}vkuoc(7dbIB^gWtV$%saW0j6r_wu{d~HJE$U!~twIC(J1{vx_k|q1|<1F9#2P?Ss^neD0@Ps;36@Rul&DN1cn!qi_Vn505Nb*KvM9xGj^DciI{2=k|y03#l7|>v?7zNpv6<LLhsCCkcw+9J9Vq2*ML|;XGwvh0nZJ7OT=+TB90CP{bLw83Jx**Duw`K$bqkYmYPn6{lulb|&)Ih>``9Q0I*_qWIKR0;_v;{}jW*u#Pjyt<VxfhiZm~c#z)F8B38*6y`-;ZgB8zqef*r!!(B1!5U<Rv0|4Qy*V2LVAT*Wwjk{$wv6rrD6E{Fbl20QWBT^MYg+Om{!tt25*6GR%@ih`Ej~uasp^DJWT9*(T$2&4a|XRaL9&gGaeZfeRE=^^>Ylq*H`pr*&MIndrijNN7kVDWeK$VNQy|1ZX3KWcanJwhv7lV*C$cP(4lK+#acl^J_KbWAk>zenTL6&p+nv-2N(qzba?BPz6T3UHzr~FR`XLfWuB|W`nC;_fkcpHJ9v2*RMi$+nL9Xw%1`m|EH+Y6Nh20cq?3ljsvS~6kkuwl9ikT)<INE?<v2goBQ>+rIBBenp2ezS&6nScLA&%V}4EJ!-h{@B76GeLvJR|BfjCwA&kj_4~G1Q*;mQSI*1d~>rH4dx|bI#GyimqO$9dD~tiH18<T|bJPZN|gF7F%JD70ZY;z-I*eQMTFk(g|zWWnoPZ@9n-^T>+s(sYEUK{$I9}$z!D+5NsUEgI2x{8C+90fIm;NQO1qN2_zy&gPG8xijU)$2=?121Dq?@(PGsYE}#sIj<a%iZODcRCm6uQlWQXV<>el_h26sbfORGNei%uJ2+=%`%orxO6uK~6#l9_=q55r7cvMsF698stz7A0&|2g)hAXLboMY^WU#F6?)4DBY@UflK%Y-Y7GbW+`(q{E_o^o%(nr5UDB$czq^t|)+f2W9;##OsFl*Ksfzckn?KsN%v0+?^N39EsCy6-q}1x*s_?z`9H^gh@l7`insCOTx&o3&3P^JQI9pPj&~&>qGyi3aP<B$t;ABW^(J1I05n+KuQs%s(_IdA^;IuC7<{x;<qq9N*HVD2FT-$cPFP4PMOUIRQ(|1PW#&Hy`+jmGmcfL1XotU<IU-+nHnS@LOoH@<)PV-YR-Y}8LP!(Zc=$uQQ|;1AtAKwrQv?;gW=dYrMVxSAie`&uK?sUCZKDPS}Fa2b;L;sxk!2n8`MlmE2kU^1~oJC#b4T`+D)ONJW$fhCN{Y66fV19L#UBT6h4n-7)9=-Bkfpi^_UF|G=+~MrsehH(n&#rPJ<(k6H8aHo`vlo2~Y>8t4HUG1YBnyvIwuof<F>|Y>}^R(WlIY#qjdCTdPk@1fpg!Amyp^Q*Oh(-qPxEWpfp`dgK37|EGQ`?@#2BHh-0{M9cx=-l>irI<OTTbhSI&oV~|&4naQV7#lE_H)I_J(Yz+d6hB7YRDEl!2?u&aep0h8vc`jm!-7*r0VjimeBwU4W2ClP0y2>3glyC=MJ8s$9n5;`jaJ|KHsSS=!!D?^VbFF&O~fW%dhUvWc&yT+T#TZTl2~$=mlbFkNVkMU_{S+^Qg@FliVX+mG7PhLplwDGxltpLPhlnRJ2u$SpOMsseB=2LR^JNOVA2yqwvHYXAzH}+@{hm_$vdHPvt!sUN%nCNw4I;4ocsIgyk~;b-OCn!IYE^c8b!G=u!;C29fs^sxx3Q7|31C~;G`^TL42A3xe<CkgT|ub6?%QGN1{a!ltgT7NhEzF_g^(eVPthxr<>=p1L=hkNT8BfIC0XX9X&2YR4d7$P|38Yda!);A@$6hS|{EdhJz1ozxe|oUN&Uip?pSwXAgjNjlw+*)6VM+IWhpdT@w17hiHeG$%vb9);?6(!3t@+$h)yZRmlGvMZX7~%W>wNv2B@HP7bG6h$vqsHtQEr*!^bQ1(3W(qQ21m7ZnQg_6tdw_0FIOHfSHBr7JRd>VM|^#^Vmk)gH=q2%;BsMo_2KmUB6Dd||4j%l&C#poQb!sG9y6-<16AuHhkDFo!p(%{fxtfPTa4;JhRMM_`vlQ^N!iG{vQ0wU(uyNfE+o`9(0#{c%B6A4}W`_3d=dkx-;Fd`X`W|6w0#82+;qEzQG^kua9#p;cQi3s)@yoBE~~%RaMq{ojJWq3}4-8MVhF1P~fUIR9n;3XGOt_5k_P$2(E;y!Isw#p2r<2DRdw5b0?a`*~;$S`B4#i7!SFGr8!R?S%qN752tI&<g}rmdVF5^5=9B?=!tT7>^QJnZ!4_YUpi8vObQKdO%9UWzWgGR{{OA=OUBbf6|kkRBXP=U1cmHxd1b0vhvph;!2XzxT!J5x|7OR2oX}8eKsfZ@!mU-3L-y<O<jHx@O6&AkCOc5pwOsnEVxo`t}y17Y}#_};!G`rW>NGQH#|32`<sZ9|CKVo!{VuMa3wJK&&9A8>J=J)0+<q|X@qBjxdE}~_29x0Q^(;vC9eL@-Q-SY-~9I}X>S~`Gq?~xU^1ph3gTj)9n6B~yQBVrCu;K0i)hfA*m^8vP#!zEk(QN^jL^_Q@AVB#jj_KlsC6+jGl*<-M}RcEyx70D=ILf1b?DG8I$RK5fNU8z86Z2u<a<#>8l#6VL^+?0-EJNs`ScaQs(&YsREK*z+Y-5#DFDleOqp%zRW&8+g^WQ|ILS;Br|OOaxRH!Xm0&O$!~}Qf1FEd-xFLEwr81F~-#Ix2SJa$42iLSlUFNu(mnJl<ShL5jQ8tk!LiwCU<EDp&fgF$iErRNGxE6y)GAVyx9@CDt*I4TYzfPD=CZx(lr0gqaM80=SfGT(<)>q6EWd8m<!tw2cO{52yF)=GrEE&3`FLDE|gCg4iAFh>7vU9D?m26a#qem4sZf?-P<g#fCnp8Bi{IW=K9*<Lx4<!lsGVe58!MVw(3-|Fheq$w={}MmL1~4Nw+4Lkl^oz$j2<-Ae{~Pn*ZKURyz5|{9^%5&a%{!9#glJg7{}M^^`vC=L|D{bNV*9`;tY5TW+((N8PEP;>IS83S?V%c?6XxK4lq6kcW@*y!EhV}+Hh&hc<s=xU9Qk)8+{<;^d`TOR)mO2?8kLY!OfRD;#(?ertFoy}wxv$|A2pSI67ZWr&HS2W47kbwP+XThn;L-3j7~D3xFm1%eUhgs6@UC*V|G444K&^lSs0X1QV)`*$pgWa7OP+=H^BM(KN7e!Kl5X;>VU=X32Ka!Xn>+%13KzuG1#mjnW_2`pC>jL(SXe;!tvMV23`MxO{j*1Mk1HKV;MD18q9{n5{nC@zcQ7Vj>5F}kgTtBE=<%HAF6}0VuD9IO~iZ<yRu^1&Ot%-x%n#-2&HU+5xT}H<2mfxFOF%(3G{jq#fQu3AE2<s8Uuk|pfog_>%}OZ(^_-1)FA~Oo(M+d%;ziCN%&i#+{b?rCGUOkVY}hFUi&);01266F3;RZft9iNjfheC@=qD5qZ7q?b@|bXoW|cUUmOJJ|5!5ELi_+hcvcK|nybJ~i-R!K00@@K<68S*ssA`RxwzRg_~|`)Sz8GwlaiVHb}N3Q;xCY2<?<<MOcB|Ye%W#HOMs{Cho;Qk%{K@yWadPx<zyuozswBWhXIqLC~oyNd10ACIuIM&dB~gTuuS~-#IQ?NJDDH#Lf%!?@<=E$%;nyTc`+YSNf<)t{!WpEQt7OgP!rGLpLd_T9FAUVKDa05Sy^!j#*mNFUy*f|BN?_i!lSyLmmcHhqg_9UhRWQ`+CwT_sTzs97z_?4E`P4t&-60V<7zudypcE!B}P>s=a%6bV3pc^_F5tw$1Ly*!;Bsu4c{=C6rluvZT3f7YTDXz(rDb|!IZ1$$H}z}9=zbCSs8&~(tzb>%43%$K#(I$p^JfO%|;Jk9OVAkyOQZ;XlEMYwbl?&_;;KFF&l=IN1yWJh%q|``ItE`Yz?drnt8BppvwypHk^~|dcTWn!&@w;QdC5R)>x-Bq~|qt%1fwBzARar>Di$XIIW8btFHobYLmFK`B1s>qe0q9ozNKry>2k#R;j3OsF>PP%u4$$Y}33R->mJ)-uj*x!}6Jl>*xYW?2@df7wuzUf)d#t-o6AhsY4#AHJEw}jXEsNwun|IU)lYJoh;fq#kwMEU4{NteFIKPMN5(O=|6EAlyL`XoJ0(TZiN}7oJw(e-{@c_5V`=o8BaT`Qj-8~xy2G)x(!cvL<c3<mZV`}+W9@#+c#Oq`vo}>P{&$AYEpp{d+j5PE5{uFpC!eF8oiPq?qe%=8~dZoZQewnA8A9}2XX}9I`D5j>{9cXtDwyYZ>ikKm!-z7#n5`!8~MtkB@vnzy;)48Lqo`jElo5L%mvUFK}}{{yM%owlZ9AT?gCXPVmTXcF!`nzG(iiR8Dms$XydxtY-$F{EiIvevC);{(n~UXf*D2Z@Qo5d!(Wdvt266^u<JF<eNIYO>Esf)rr>*Jbd!a6o!L9XD>Uw5E)kwKYM!(}Fe!2kj=~~`RIrK}P7f!Vd2kofviCu?w!%7cBz+EZ!J92%92RiMuTj0IIu!gV>?fxZP5Zl`S-ZM!#i(a0Y=*DZ!INOJ2U?#7ieX4<OGXNOU@hQ;a35j<nz=yzFgcl$1@{`i6C__c-AAl7&G{CA^(@42EX(X46hk>evF`#Tw6;y(QPNsONKuk30Ai>M%F8Adj7l5WW|+{0xy0=j=g;EK)4`gw^cllyZT_2CtF?I)htVJTeYyB5b)^kk4#<3L&^vBIJyU~D!snam{EZd1JnP$<Zjvt7^eJ8Xc!Jyo2xE(r1L}Y~f;90R7tUxzrRu=*8~;#oF4?NG4~-f_p%O!|gwpm7qnPyNxi?5I4YoJO&}Mt6GOuFv45y)l6Su;Lk+Pz~8df^%wAkP`c7x(~+;IWEIBGXl+@AM6+N#-+H-SSF+hFTg1Qvwa`0nSj*x-ddE99-cWXXC#^mNcyE`$G1J|hi*Jexbh6_l(Mt~DxnXOo)x8-o8{1w#)t<<jj4$OEw#;pPRFlV&KfG`pV%A7lzZzEqAhNpuPEydZ(&0B9#1pAqNZekqhY3HzZ&P&$r^s4gu)Fo!veSsebH(|=d9qc*tJm8~}q;5Fu0P&L}OtIk)Yj&zm2#&YxTsi8lpgfF~+j*nO@)hR>%+{z6t2|gw_DZfzzB?FJ;ron|t83*zR;6uc{T_Eb(Gr&tKnVh8E9y)`MnbuX@M0}9A$g}0Nn$2MRPun6AdQV(9=K21ua!f(#``eUDv7?pb8Z{}XPe(?KzSddpRWC`ddO3L}FKpFBbW$(^<Y+J@Jm!%YZTW;zPy!;uOh+_+m8`_E)d`zGZ^jid@*#CZ%|RE=uyTiuW^SNnfT&&%+zke#VJ8RRg+3y)!GiE7w14`0TMbvNLuz5!7oJ#go&us0M#GMq+4~E?yuZI(O8{q}>G)DQg)*9EH3#UP{~x_ChFePsRF7<IM}?Pn<T36XgI7N35^5RnCu+K38ma_)my8rSJ#+egLB%WL;)V~VoU~$r5z_$Ke>lkCs7Is%R8_Q9%+DAvz&IF{bx;Cyt^$PZilT0TFO8jr1zM&=j(JG&hsHF@zcj<Pt>4xuA6<b1K0<k8FksVf!S#X@u#v$vz_PT$%Yp>9Ri$Q1#UD6n6M{c$EfcM|m`!I&!AJ+1Qd~p+zsnpDeE;oI?Fm}It4=i+C!_0iHej@c9P&iv3k}Cm$H5qA@)_bmld4k%8VOA7Vo-9$3XFWz$vKN138y+Ab92(w$6iv9v9t6E6cc7H`UX%1k1qillep2d)jtUXUd9IhYk{9&%PV?j?X;~qW-^p+X;}lKQ<hhrM(7~6gRnw?C$L4pVytBX=rsg=dJ5{X8_$MXD%@R{D%xZRVG`2}XZ9eO5eKt}xbzpj0%zd6?@c8Tzb9FI=Ip648jaJVAd!~a7V@;Bn4#4d^DyqDN33fE7Ira4z!Ledb5_&A$~3J89-@juOX<1=nq<#Oqjt*n`Q@<7>8}d`@=%}8%KKnq8D;+$BZ(jlLZ<~FqC!b1_r&PP3|(Sk32K?N6ok$|PcUT^Ams&sDg;rPzw4D__xbS#E_X526quiBfv=tQl;;!E^R^uLBzOQ#St>&>_J)TMF-##<AT<2X3xs<u;|n=5daLqZey01~Si#s3=OFjX;k(PNR1ozf0=mL?RVf~=wVFbsGrG!=Pj8fi2h%tHg7YMrB;DzD@mWU08jyk<_oB<wrA;R^<n;%Af0^qQ6)o$`T>wJdJDu61uIj5bam@;xu<anPfa@c*$wEUVas0!+hq}GyI6pm3JLNwJ<SbVnQHy`i3yU);BW;Cg>r<!0B&)-_^RYIg%<+l&9I1>n`!-1-isTKJ-}SXWAxJN~V>A@>K!I}(8c5D|uLJ?AZ0q4Uqg}mIJZoi0{#^XIMe?gnYv8zCw4rB8*|ftj7U(lfzaQ*BpF98!iu4>M(c7uGSyXYg%@@bEO4Bc_%0lX<YK$@AmmWGFh!7dRfzdH5`%=d0V)jZZxxlu$O4vL}H4snMv}jtXA}HZ<*OvtrV^tWqxMXmPBR~^9Rib%XY^JR%xwhwObk7?31}!l=DDJfQ@G|H%JgRtJx<;@JnJ##0?o~vP0VMW~2=`2iY?Pc_a`Yw)R%In0%sJoVt;xr6k+8^J3TyTBoLe*SjO~J{-qOC8;23+s1jq?FD$HUR2pl{S5yLkTxZ$u@8B5I0401u+opPWWiy-&v0P%BfG9RcG)yXMlp_I-QR=dml%R4YlZH~)a2X>P#M})Kv>{V`#iUK2&sA2!_&;M*VIWJ-m9F}5n<U1Y}dQe`~aiEHEMTb_~ust6s&@f8{TSs`oOvycGFjh)UELVm!%l;j_F8PO-B&wIVq385Cv^Lo5(0iBqGnX)Ee&Nu;n731133hy?IO;LKAYy?pQvbVN`NW$>=un@CYl_2)hYysd6*8W3ux!v@hx~EX3NkO$BBaVFZ-3izPA`D5xH0&1HYyH7#G!94$}5?DJLDyXQJ!1IzvSuA1v{E*=5+Hb@E1ARN9mpi&db{}ZVC3XS~E2n>-=F^eo92U72SA3nLVB79+Jf~3M9B?XqCY;r4FNa5vn43f%CzlekRzWAMUr8A!Jke79pOB_?RMXYv-+CvK|On8AlluI7<H1BDThqvJ;VMv36;=PtJ8DM0&Q^)#X?O*Fkjc^x#q#yX87bVd@|z6a!;1gHjKTj=W_23}t#ppImhO24j1TThr%NIn6SAwDqJrYVyo<5kY+Vhu+KqZ7o{i?`&;#$pTsvj$%89ZO@HuCsed2NU#*}rxR}RiQB7co^gdZ)`WZQqpzmORDV6zZ=O9%!0L!E_~^&_^{tfVE;7rjce=R<CLrCE+OBt%6JM-dXA62*DiPyZ+kl~#-%l=R514@9s-o+aGqKQ(OBfqP67DquSO!+rvRo{=pC1km&KqX>uD0WDct@wrBT;I{IDfHE&)m*9-9cHJM@4}j7v-URB<ny%$Lf9$MVB0PTIOs1HoIjn`Yy*}1^zqE<Vx5&6zvEw_@&T~Ezc?q;+HW<p5xb~#1Fc*2ysoAAt%hgfh7OhmDwk@9Mji>XS&j!RXj2A1o9UFgk&js?--VWI+*)`Ef11lh7!{*qVwLW*7go0=qnou#&g}SNHM80gP}VokmCovLJ|1q4P4VrLAWu_S-c%c{rNL;jA{+5VqVh)=E8K__Jrw}tzS%Ld>_CE5GTx|zi~+yig0;OubLZX0QDYbxrdO<cTcZ`6eu$(SysH1M0axP3+K_>nM{4mJ~sU@%-9gh{$rkNJhr+bKaUgy7Io2&I22s!W&J;jxaSM9^U;ui899h35)F>XneU)babgm{@~J1jvK}q!sAHg$$HjX!ibZaHC{RCbKof(m!_&gzVSbIPq~O;$4Acrt@LP~3J!o)mT?gj@+~SWMBAGQI;S_7`k<OiO<3Uqn_BbqMh*qo-sUbm7ST$6I=S-_d2ZB?JA{^I`w#U$xV1*~gitCm+=6rl-kfV(+Fw8D-db<LI&14P?N0z=KbOJAwAk2U=`xWrjOoT8px!rouV~7{#!Pv2o9!?`1<?@iC=gW<Tk{lM*+SY1?1<wIih1Qu>`<-Y~O$U+=siFA(f0RL!TS;@NAj3u0k6a)aw=QDlX5TQsh_eYgYO4)Ut}yvQ5}?W0BYZdOvE!G8cQj;`no{i)=M$%C0dfY@^+MCi)x%&A119^C41i^8P^1-3mxp%w2AH(Vx*+ZCtIsHfjH5B|$ZQsJ7=uc&bg^RB>gtt$34b~s2H!3Pe~#gDF!{i=a1R`T??5_YE`7M01`IH>S4ILpv;{j2`P6YD!`=QuczXi(d(^xci|2Z|*D#C!z<6hK3V_j^*zt-Tui+6=(!naA50y4cP(}sESEThp*8DyM6W~|nVIbgoogf3MpiTgVtl5$%VWI1ja%)s9IY6W7z>>pZWnnSPmX=FVCAT)tQuv;LD37`A>;WeHu486`Ac3*^pSaU)OHSmm>K2~5Zm#-@v8E;{RlJ;My8Xxq$?<7Mh9C9NPP!#&PCRAD@dpE&3Yo26AZDhIA^#FLAIFTz+NN}UGoj7B*?`MRP+>+KjI6qP0F5x`ch)CA4(v0C#@=HXyu{NNiJC>$krwxR_`hk)$5YIrWc2I_U32zV>!j5tEIDE`bnM#BW8K_v{)MO(Zl%@f=gPO}Z#`QGX^%!tSLd!2+UxMZyZ&Jnu2I&#3hOhUterIgu{aH+ga{9f@|IoLPP6M%uvfPGydUi!|0S42cn^(3OI(I@xyHD(B`>eo$1ao)ik$<}#R2$><Favv`#yCdViHh$@O;v`4c5C=@0RhQ$Q|W-1Xx!Uxz(s)qvGz@wMC=Pxyt>nm`VEDAVcE9Ry-^0<kFv3Sj=js4D+@ipEMUu@REzPs^IG#i_!N7?}p6H|6c>LO+vzFltRHru|f#@A$co~im^*W-w06$yAi)8p3%m&><Nue+6F`sY6ESbZr_54lPBPyGG|p1W4O{-ASXj&ZK~j7DZa;(07M!>d6;Z?b?p+am27yFGz$b^C*L_3#(anbKIuF1tDWAMOQ1gBG$m|ch4X(t-s5s|L^xEO>%4Sb=LrdJ5O6Tw32o4xUGA$n7irr-prekuCa3!8KN8v=q*~l18SBib(+c6GBsr!Ka&L+Z@AcDfoaAr?5$ej6!~4;mTUg<}u9OEm|KHnZrKyCy-*fHnTYnIY9e0+Sv6W(VeqVs|Tda`)wmYvi0F#pgvwqj109757QaTclSp`y-3?fwls;WGIhM50o#SgxVZ&?u$5s8S>p18KT^nd9;l#u|40JQ+gE~A)6fhf=cp$de6TmVr}=Em8WvsT39RCe^<Weky9b|brA{!e^-O;zRQY?*If`{qV$>d(lDnhbMC2NoIxm;{{>1DcWNX4TAOeE!xv^V|QXCi60Hp0{R0=51e{-E!OY*4ACy=4rb=vzEQA|1gY;x8g$uC8|Ig%fc7+W2*0LOD5!JSx>2)r@BE3>bcFz+9JL;-*)82n%?mm57|&15eu39i^!BYYtQX6S-B;?@~20PPRxDRerDc|87^yUW9M(&#uz$#Pu4}&jB)Ph<s2CC_>@H0Wo7jJykyCk`!~k;Eqz=2@8-KL+jV2u&29a=HE&b5pS7tzCZj1{_$@Z%^*+Y$t+;=z^)*o&CTrde7Rj+c`o;$Du~f~~a8rr%{2)AQNK9eNP{paV5J94ZXR}d{4Szh7f&-Y7DqDHsfiFFEn(i~IeAY+0uB$U_C08^^x)VrBlx_lPN(7L}WU(q5aiZwNQbDm&5R+1q%kYshMfi9)NI>T)Avrvr44w%d02h-09?KJ14;oB)62jaGXEbxF4~FQ%OdPT5LJ7DkQ{@4K03;Skg`ZGpEd-bi0|uA@6<X@|J2J-Deru-A0Vbde5sKB>5D2L_R`oHRq-5M#Rx0R-WI7`f2@~9s;$SK|3R`JRAe5eNObI9r7FE4W6NLrU$1$C-{2N^^%#-$>a9rnZD=8Eqa8FZJFOzbxrVS&fQyija+{tfA7fsx#m9v~wFkBo~9t40G=yVKd4v1t*9F#byRE#+6W9904y-GS(W%3BINEhdI9ac7A@O<K`QoGk}QHy1<B$dF7$+AM%g(}XJmx2O7<GKQcw!E_|HbXNal9VJVv<AH@3=~U=*j^st0v_rq!ppw_N)t;_(sN(_5e7X;AtIcLEc0-oznQE!I9Fag@}9|L$5iVj9O*FsU6;_n2tnca`tG<8IinKZ99^e`OL@})eM@w}_PV5OI#Q>rZHbsl43{kGX5L)^XK7`JFOG0IHeJiXMhZxScyoL`#62o&wnUI=B81Z8hei?lgjYU{V<aiYe{Aj4kwAK*lWi*t@#G>3Gi3QDGEdz8$i9>=_d-_KOItX5yveLVQ^am)5(oW_<WvwJ$#S|;nBsY+z8vv*9f;c<pgBtRG9H0do4;n02}o<Zp*Vt-iY=d}UyKqbRHV(;$O11HiEW0$Y5okUl(n1+6?@v1>ey%cRKRlSaUg~i_-+ehWxD8id=}4UQYn$0_0YK}S-fZklfYuy0k8B6u)X=h=g1z4hjge_fl7J)t+OPlgM%}rQ9)~=y)Y!uVqJ0a$m<v;q4maq{Lqk0YXkg~pXqeeOa03v#$Iy!#Q&O4*S%QH9WnH&a>XROd4DpvaHjpqQe2B>A3zap4KRbY<?gjm)^+0=a5VB=nro17E{W6=RNVm2*nV%Ew#NZ-{~FsOO`e!7QcUF)YL5yaAL-Z`wB?7r_nXfi!aRRBO?C9UG>(k8JbDdnh#<>NBt>f#*5Nb}8;;>C#Kvhv^t|um`7BoJWzUfuikph*zmrU#a=SiIZ7VyEjj|jdfiz_k291u-hTP)4sC-<>Gx9GFBrbtmk;FYyAHU5P=*Oq!Ld~f^(G?{0Qy5C#PY94#DU2ypfP-Op&s_leO=^$n+TqmiAUl`ADT|?v=uAP}P$4of?g2S$J|Tb|g+BBhxYA`#V5LGfzhExMlOViuY?Ma|*Ks>)c+~_n%GV21oiC~+L#ih-UlljM6CE9WC*Ly$s!SR~-wnMv=&qw@01=GA-^7Cfy3F0_2;k)lK&}ZlqT#wDfLlz3*Lu;Sy<;dd<)sDb8k4r_<b{PbhPNb@Ds)itHBek6XNrz_Pvc*i3Ks~(#MOGfg?suoz<=Gp+|AHG?(v)lbsH(0LI!|lZ0HeEZ8UTjl{U~ODSfXfdZL92U3fMpz}zO>$G(9D{5GM9PtU<Be`Zvn?M)z3mMj~1EX~}H4Y_z+Fc=!z`aU$YQ%zq-SS4-bgrsbD&uvm=S_alJkb?jn!^=o>|AS`^13KiJES88(yjWfC@Z7wJgIROb#Kxy`rYsDyh$$ZMfjLG&L?r=NkSRfD==O<kb@(csbuLhIr}F=xIkBYxLD*J$YAOj3Mz?G>{l+hk=-T%9rNKM2S1TjiR6WS2h}w};kjyEns{>UwCod|}Nq0m^)Z0B~vcfYKtYRX^FNA(9;(NRozWv4(_tH&LF~mc`tZxPxk9&S%20WS_aNLC(H~6+9qPha0m*>I@gvrE=%A3M8>WL3pAbreS=rg$@i0|HZ;($VtF^p1X*iyJr#ig)H!R*L?&oXG&tTSb#-xB9*xMNxOL6-^Kz$W^$kwpwq9o}V-G4&O{g{Xkn7`Uk_S-TNZ=hbYj-?av`{2zixkAWBim5vDUdMihu(66~Fm#V9bSuT~NW*S>R&RLN#iM~|Tp*K9M2o?u(NvJ9&W;er4O!)^V7*1#Y6b!gZ!y)TTxu&uJ{fbzWichb=b5`YFh)co|JnCnfaLDI=FJ_uPBQO*^VH0<Jg7#vEeFmizpAfLmI+>=h%d$YhW5@$Wqq@RPPT#Kr?t|3d@Tb*x<81ORa(|OMF?NvOJO9q6|1QxwzAhfye8E3B;GUr`J)3kiLxV&sz_AFl`Jo7@5wXs|<)2X76G)u0({Xd!Lv3z?0SRs#{e%-S89f`chiPM?(3Q6_U6mslk{6jDtA!|C@l^jlHt>oK6vH^9Mt|%lJ!$OnY=V;H<a*0zln7Rc8DgYDhs}!fH(Jv!tUObB7FpH+bVBRGOTn&haWx1^d`br9httOmEjIKy%cJrm1@SpiD#*X?)t7|6T#&0R@xs9G+aVrM2cMW2;sA6w2^@M1emO)Ty`hD2swVd~be^%#@Aa~x9xO45_s=baX^B(q=w&p0(()x4vO~Z%C<tX4AZsJ&pXXn@m$#wRHGz*=;v;ZS;z0vRH>pryHg<A>kz94d$t1U>WhoKu)y0;le1W&jW`P+qf*Dz?#iU2!#FUcK=mX9aKkWi(24M7lz_%RN<bNBi>8e~U$S=TwKQQlHA2qb6cE6i+BsI?_1pc1W7pn;ms9y_M6VETnq*E!mR<cnViRgC^K)4W@w3$#3XKerAA?Lbq1%;v<OH^4jf;dr5*;Z0=P{LB@I{nzRq)5d9z^h5>M-YCT!XP1Qr-hv&+4<%bC~<OH=y<|S;Egde+n1+XB6Ph%Z(5-42C=IZ<}5JMu`z~~U_(?A@A)s83c_lr?Z@Zfl1;IDjo#+2F_M2T5kwoEkDyr4WiU2^1PeghnsiLC8ClAWVRQvUP`~ceFYTjZPnKi?WmrbMOaeU=&q)H95?#xj?|feCz;sjHO3JzKqr$ZKYF*OC)ulXK$vv3qQF)~$E|(X!YS=j~a#gGzweTfG483{0oSunprJwLVoZUut+rW1~f52p~**u0`m^Q}O7!qM@Vq7MMc^*^tEB@W-oO#jy)jfP{A}NKLfZ%+jTh#ID&H27CCUyA-)G#6gJ<P}V?<mTnfA~SZQ$^O4em0#W$SD|+UAEtAf%Xsu9bJ4#k1I-d1sGXNCAN;d4Mt*!wneeUK8}@wD@T+0Yet$#CB~7}nisX=zK$=yvayeVmm)Zk3uar2rVclVSBF$YJfoWU4;8uvw_L4<mbQWXiCbYqk&qjO5Q-@6E)(u1Qk0g0tZOSZ3!P{Ja}>6fk$X2V&Mfr%g?Xs*41WkD($Jv$@`$pH1Mz^~UQNukyyh`&TIfX%xj3ya!-QOWm6(MlolHB#!Au)BGQS3Lt)HYhS7X<VX`{5X)_?j=O&j#qw22AXw3%E|IMv!8g)uW1$~L7yy2^B(EJhPvL4w*=KG;ByKLH=)Kdou~#)kMc<;zau?r(q85#(v$#Cv`zr2l^7?x=C>a2$>K8H;WR;cSK7Y!hYH4)nWUeU*xfE;beQs*<@+{FkFAZ7hO>xB)=|tq5t}{C)IO;o1g2k>w9ffhj{xf?em=({C}7+j1vHM~iS^XRSZ4?=_&8CVL-d0Jw(Wvdh`6{bfCXY)F58{&6Nr5b*pMrPpm_>K0PwXhM`ntk;YND+JoLcD7kk@p_~1?-;9!y3-SJ0cmDCNHvp`3gt3dcXkg|sBJv)oqt9`TN2tzbV|BtPM~42MUjoJ+Ew)Q{|UTxv?$9~9W-QAvg=7^_eER&PVGxS8AQ-{>A2RC@-RxVFrb#gQ`8+y>`o4c8fyLKVl0uM_C@JqO_vGY%zMgdYU$Eblm<-ZleeSk<6alIkeo6()5+lT*Rtm=d(&o}yL$0^fXnf$XJ@mjNNN<@jk^;TjxYL?|A_v;xLp`Y13BAWM_U0DBiISmh}>Xn9aH%a<E*8us5B419oUUdna(Zr>j>{-D4iJ31hOdM{Fr^I65?zfEcyhD<!KRP%*f}|!991HQ#j_p1aVr#0Tv+LQ`U^0CUf-1GbOIbkj>F&OuMsZMbJ|3YDD`o#J3*_qs_de4nVV4wOD$EZL4xMW>qRCbRMUWWS0H-6Mf_n(qrqD9Obj*j@_@G9(ibhss`uOS>Fzjh-WB+Rm9x9<ck|oBRd(8f!jhZT#F_z6GCiQeOCxio1T}3vB}+XwYe=9OUeqxqI`}D(8oosWDDVsN`zl)sla(wP};tDp1*Ir5Z=_e5kSB1QB_n?%e!7w$`4K@*Zw2rN(M%177VN+3(kQ`BPKlZMb!@?h7(Xx@`^Pi-m+A<jOFI4GTq_Zahn)Gg9=wL(s@*xanrGBVB0(^1_j&pLVOgOaFdxA6DZ9!d5IY3>gM}5l?XC5(04d1XhCtSi!w}c1KjH5>7`^%8X`CJ2KO-p%4#So(G{?x0-pIZC?zWy_VG^UlBVD>j42+1;ku?w!K2r!>vUFyFv2Mi|71OBckB`ZCAAR#@pi?>{&0r;siVaxl`v7^$siB5>2U8?I5okO8&IKcI*nLUmY+@n1<m<B{X}&(1mfZ))FH?x^qw^SN+_>WF$uVq?3#W0japtr<ganrC0GihK{dnc=um{`RfhKLiu>@Lz;T1HD6aEm+DvSG`~iA^_SD%xmF$qY*ArD)AK)wnUPKzLX?1<PG_nT`+F9?=H;Q_iz3B+QfWF8Sa6!K$Pgp%71pnN=o`arNMZK2dP-3;YTRBxJpJ{==O?FT~ZKu3`OzB^)GagU!;Jo$J4FM7(5$$DfFJoOltv|-Tp?-+J%U?>$=owbdd~ZElUjYCy8R2V827S+=q@`$R=uxZ16sGJ?!Lz>rl-KGrh_G`NwiX6gTPosG-xg0t10gQ@LK^-2jd5IlSqaMYP{8(lRsUfL{GN`VhRKEoAUj#M(%H$YNqtQHKn-dgLw1s7)+Gsku&6X4L0D$Q^ec_Y(onQ8nJQzx+<cUqX04+6>vxRuYUpV)4vnghvCu=4K{d5pOy^u<K{vq>bjvhMw%g<ys(Y@z2dE7j$EZ02$hu-~T5cx`#KOJ&=RZbyGPcHCr7AW>b7^Su#^hj88S(knixLqP@3+m~SL{nxL4&e`g-utJ#2gqS)CTI6Bh9wThnr>Dpf5nHv2b3WOrz<^16x6b-pp{8)xn#in(otXW7~OdRfe8T1||vYw%w!)6+kuR7^*O9?%SQ&XZPWMjp!x=`K<1ulJ4Tq_nfV}BYjZJk7f4f`LKHVbTqtgm5_B7@4j90MxFU!V_C-$Bz#-2<Vy%11qR{soRViKCX=fGFL~uyCU%$428wD`fc7Ar1WF@(pC%E4X@91Sn_B>cMO?xCl41z8Fqc;xTU?W7kL{m#9JZO%lg+dOX}(;FnOxHkQD$|ZRsTYv>tH|O2M~Q<vP02kR}qw%jgWl=kZj_}C~n|yP=k$L@pYzyQMJ4?N{y5&&SfbXTO{m@TIdF&5g$Swrlrrj)ny*kq3!_BpE;`FQPXvXcua-S&}lP!yc%x>TtA~};wp7w943UXlj{(6`6b;|n^dSGA$;@$8YZPRN5F1~s10a)=1b$;t!@ro^2<*iOp*t^FW48QZO_^RTJ8U8Cw-m*dy!R*teW#40j%sLQg-*Iosr)=5mDxl?5`+_0$jzpJOeWWRRfaUJ#y@C+TRi`BcvpjWl|Bw1ABPjPlS{avx0twm0Zb{a5NrJzz3TofTAc5P}B&V1&$3F6IaZXP6r2tBEl>lNWy~$ltt!=Ktap{N029ZF;`W%O+o=Ti)CS5l|BngGF}El#(0&JDq!zU-Cjmr9%(S<aGPx1n#;;(UGZ6(2<h}|jn~2@{Rxs%%!msZB&>Tm9PGn=@0+UY)j2;d#RWx%b2u+ps82#4$5*GjX%<r7i)Cc^b#6x#MIjGmGLw;wR5twxN3zOCK|xN~&qe4EzJC5BjF4z9$JMxBAH=$rhsKo8Lt+n!0>H*n!E!CFIUEbOzh8HA(^nsb1sTVM$Rjy#wfxa|#2GB8Nkwpmu|!Bl6h%=Kg#khZMSa{17TmEgbvhXm@A2JH!2MmKawH}slG4dcYDYN5<bcm8shWs7B{fFK*<O+1{c%KmfXC++s2Om;eoQg_sds~55`9Wk`vH-rBY#3p=^@Uq5_Uo<<ug@)2}o2>7JdYr3UG`-Rv!QasBAcy34|n&z{O%IgzRAhZ}I)p6~NKau@5!q{|3|vP&}5~Z9Ffw^o<OM$7xRJK0gE(py0BZ2Eb4_V5mS*01U)H2<m_23KkP&g@OmLm|!t=I6AUU-ynkqXnZP@LTNFUS|f)bg9{W+*`W#+V#ohlUjd#8XHvIK0ZFs8uhs`cz*NM>h@vnwAcF}4n-O%6v%;Q{Hnnj&{Py}Y!mk!q31N4%)6S04=ajPJS1PHLR#y5AXIrmLr|h@w@}qm4HoEi~E2PqYPB~u#qt;z^TU)J!|1`R-4gIUNG)@R3gwxyhyHmFlLg~?|Y2~aFe#fS?p-b4aKUTNx?~`_A3R>@nAMKR>wo3WZ&VSe#Sb3Q~t^|sS3KOpE4)#W~=YOO_OQ~q%-~G@f?6z-VM%3ZZPM1z!Mz3<#Z|PQk|3{bavC?WOPiy--Viv+$r_;7^#u(e%FB!IQ%63Y9*7?&lFs?qQOSesJTN+zJ+S1>8Y)KufZQonE+kQ&lUs4I<bEbVeUrLAV-tyn)h2x!e%eU^ZR%)$x+wOm_@2G6ZQhr1o903=L5>cX356f=ZBzmGPjdE<3$Z4>`Z{GG*%rJWQ+t4P+c&%eM7-Pfv;;Y>+&i620)hU0p5=xI2#+OMeHGkgEV{Jo^m9^mmw#{tMbU0siU3QNOW5pk5PZTcW?7!l-SZ9or;%Utr8OwW<(PWYV-GQaKG@5BvD%0b593wYf%8Wh{{8#hYXtH_4ghXX*njMuUk&s9_qr*2fixHG<c7&{PdS$P#d0K2aS<V(IrPd|wf_%+%k}X1RZW~h-6pxx4e9%`qS~b0t&+^@<>rWL_E15~ft2`SFoDT~AmyXP_YfwX5N*G&f2OTRY!As*a8kI+^_#nJpJFso3_22$+@pCyOv$D)`AOBqafqX9RV{w}QS^l|k#%J~C`gDPCIxN3!E!fxeN;MkAXf5sOQ}%@4Tq&IPXHWXwmE~;svcei|q}IJHo!(xllwMy}IcbCz#wcs-5fxj`=+<l3NtyEFY#6OSov@{>l>P5oJN}fAYLFz7HrZ?9xQY}#Ei<~eeW)Z7k6<pK<3R6B2I*ER$lN?tB+|p+euy}B?y4kM%D=EX;k*|bWPC24OOV@yvHA)|_Dq~sIgGomDmMA9bzzfvcZ0zP8+CL{w?lFc$Wfi4y^ujd(#;5<G!xgCwQ^eF&&VFvfv^VU1?L5|2B_HA<)FGBCcxl=47Urx9})N5_?!Q--&gyqRu0k}_Qi9;)K$)<TJJn2p1+s@Q`IuE2ZwK*(t$W0(>n+RnjQp_Gcp8GnB6N+cI&C$Cv_kvC;tn|-rE`0c5%{A(i9!Wboia(u@IZQFr8{jH|x*8nA_Q)s@%)T#A~TAuxx0R1<waQBT2?F<_M*O-42FjbYO$)`FwP=b_YN}`ggnOHgc_6Li6hC&)OV`(llyggJ7hG2<GB~C5O{)$Au=5K!CaxHC+is@!Th=U|@lzQG_f&KJ<!`w9){=h7NHJfs@9DK)T^KeAERE(uPnS@u=j(`g(9Yz8J}qT$s>>yVwXdZViJ)m=JG-D9MLLVZZ~ZJ{RUNO_piC%HmGXLIiEJw$}|#>pX3=Rw;aM(Vv|x>70y-%M%)xD5POf<%&QPA$LO}%AGhMH`3^J|5(!Fr?urm4Z>-mgfE*5d06qXDwWD)2{&Vq?V>1phl!&*xOKrKG-*|&%av6YKtR>B?iIRN))m577YlQuiX@@(*AlM9S<Q(gSep06En1ozJFs`)?l5o2!{K|#Js97Ekma5cy4+Bx1L&VO`xWF;O(G23CX)&1Vu3I)1xTx$1(3>u4e4;8N;JWt2?k9_qR?f62_#%03h@<HCK3DD#OK^T96=u-K%iUQ8!>oYY|7T$EIX@R4wF7Leqx-`V(fjU(Z8mc;!(UF3oMW5f<$d$_?Qd9R7|vfpRrg#AW#EADoM9#aB%1DyZX8gk$GVEdCNAQjmI-_GH%sI%4WPC7cxWucLQgHP3~r5ALb&S>amAdW=Y&8Kg*`J@pcV2%wd{Pm0g*XZe3Y*xz^z@LC4%+2g>+75DeE<Fm<pfP`ElMP`E^syQnlc3f>?6LCA=4SA&@vY{#7n0Kiy~N_ya_>Gd=ZgnCCfyZFA_BGrdUB%(N`h$xz=Vqpzq%rVyCFzb3+tDu5=d8kw{IjdDy$JH^p=B4n3M8R6Kkb%Rhu%qMSad~hdcj3P{FKZ$UjEjrP(r`bYPqVJ`z+8h|qR^W_8slofSbR;K4$7O<r_su9YNdp=1Doqe_}0qc1vL><oaMoy5PPsTl&e+O+Kix#7!j`MB7&tM0({Nl{@PToS^8$BYG>#dBLZJUU=0x_x0~r>O}JGPV>P$Rx<Kg{V=l9`kZQPovNG(qxm=injLF6P$;Z-b<)72jDZMct%yK_`vnG}bi(hl1kxvtO8}E5o(uCMqv(dT&D^*9OGBvDhkZzLiGxpVl9FH_UBFk>hvQ~j;4l}t8ZVlq5YkBW-1-B-`X6i0S+E8i6w^YHhk538T?d)dB6!ORWoFnD^{`6m32_c2#MybX4e)ZGutEXkTeb+-;_iKA?aNuAywpb*rNt6wPS%Y*bg!Dl^Zbbc`-Q%f}+LAh-Ym?7H;qYEb{g&l(JNYFd`lZ8JyS^!%v!K6UAHGsMXtGNBFdF70k`c#0n8bM)-^yo~5=kK;o$S(bvMHUtKPo#(x13g^$`g#~xDxY(#@I%O#OYu{6-L3T2|T*Ay0v;+wAv<faQo>FES3A|;A7Ldo3`1E+ViboAL%+I;x11nU=rLUhuUnWk^O+c(eB%1G>#hGw4o@8DNwjFWm$H)l4%|cNMBi2UEH$f(WG%dq@VG5fN)e@l?SH<yTChl6lwSz%o8%2Ps>1oS!$S$N3D@bgR}BF6^F`1O2;M+hGih*493U@Nh8DLPnt;PZl>YDz__@W?)AXI9x4keJXw`J${#Q&xvgn3oJCqj_MW{7my%^!mW?i45#B2@ZLZt6HaW!9s;hk}ko(c}M6<zrjxL7kYAOW_5F}h+urPtb!UD!1u_6j-61VsE+!~ectxZi7lH6dtlj)J7Z=eu{y`Vo?&d%^h?`t#N$kv;PhGc7?4oA1`G5)l0&lXvlOX7(LiU$xJYiL*y3qqrm^Uj9AvopX;!k*fnte!Yc(}&VAO_QvX`5dNcqM$Gx#&|Ko-WTJ+qg1zoklv@hH`6Lara@}K>WY`Y>Y#KB-<?f;SMJu#AKbS3T)e=$abtJE>WZkOORGK+0wAH7?gxtIxim{_A$LPo1rf4B7Z=S%9)1&3#1laYHrRm5pATd8rp=|#udenT-8BuDv0qBFHu!eR%e&ClU_N{7&tDDRRB5q7dB%Qy&9^G=_`Z3U+408`C;`3G-?JsY*%%S+tnF>3)+5|qqHTrH!)IR(n{2iAKb;=&6Ovj9`;^!!sWmcf7%3v0{LyEHu)-##wUSCvVQ+9yO!x$qi0@j=bUg5DdoBt83K=QouakO}?387cpy2r%SZt~CHk)>l-i0r`Nk#zN)dTFo1CfZO79~&CCfU>-hlnsq>k^{D>5g(9cq8^kT$2xRv1B!9CA<vMTyqUdfN{!7-Nh#8!5+9F14igRqkQvqU(f%AkBhk-4CZpAsWnZ<)iz{QQ%1+gEG#ZHiCmieHW}F<>Nfh1cq1bS72GZauHd^N`Rt4eQ!s&+$Fav<kJYZ$F42cB#?qLRab!0eZ8%MuSga4cfu+bKdGLqZy_se+;!sRQE{NOVjd!7;ao}w9Hd#jIL6Lz1gpU!0(md24ZY_pH6C)C38lh0e>A;~5&T$*EEUX)-#P``PngIX+^Z?U902~|=$RzS`G#Cn!Bv14`bYh9r3eY6fI3bWiKm?%-Bg{ZzKmiO0U;qIC00q}`GuR%dBBT$@)USBkM8}$?h1qn<t@KV_gtr(M+^&h8TwNjRqVQ)nQpYuair6V9k@C?-!ZB?$>6=cM@XD-O_=*qjl|*srwn(WDhPBT2redLX(rWW#BIf8py8E7-m2~;ipf2xe{N%$s-9fuqk9$h^0i2G~_(t>h?kV8sF39R9B~NR+f8><5dFy#?aaPe_zNAWc@&WI&hJt?!FviCZ-^3wR|9x&Jn8-c(!y4XM>-zCdnAW}>k@-qo9ovk_W${Q=$O(7%pCe}JB|P2rrRG(4tr<Dd1~0l%?X`7<S~LCWW`!^kC7t`x?00WFQLg>m5|CtAc;YW;4PFOKFpt0;p~u7L0w%erlE}!~7u!30$!Y=W-a`tN2d4gIm`@oddqA3!eWf1gMJSe5CfvDIiZLcpZOUDJZ+#A<A#cJ#ZY!PaKCwDa-mJ1!o<liMyV}W0!(vlV5CO)EaW>A|@j_LP1y~%uzNj5x6fiz6j19&;Ky8H_HR2r1t-5hIthIr~QTgG-=@&iM{sl)Zavrhh!%A_>tD>k>C0Qe>6#OUkxdJei@T5hwiBa-CB1KPZAZ~u$9#eqMFR_k5FBl`)(kP`QS*(W%lycWyv~fH-G3`AlvSuxmxYVK@RsDm=XP*g4Uhx3*>k_UYok{XUx=r*VtI~?Y;OF#4Yrog~;U^(`Hy)^QV20U7bMU}bPj8}Agetw!SSlift1uG635JYHC+@H6TtfS7I3@C?hUdSg@ON;DLSheM3A~}gSzUS+<^RuD?BJ|~aFNK%C>kDKlHu1tUG*U_vk^-uPUdqZ--aJzvbvvQ1wHFXRbXaW$g}Xaa{@<!0;sE8ew$Y%5)F;gj04aEjXFwIM)8olgQn|krj2E5cWhfWuKXkxBSw~JnKS#dHFKUc#T~VWD%;D#ng9jB=*aTJI6{UF0fx5ERU@IED7DyssBYX_Da6>78)8PQNndf3kK!z30C8+SRu(3i%c<G8oKJF2)NMtW_{HTjqI|KK+H+M2yJZUFavLbQQd`qRs$R=S;@QMQp}=Cex+5hyY5O!Oz9#!TmOLOPal)QgkJBzeZdtsOI2L|yWS;tFj0Zp$1<KV@hvdMNa|iRWVK+2<V{PIcQ0d+B|L}?|NE3SEfCyoi>Bm;oAvOu1<E!NEu^aCaz^MB05F!L1_Yrjb7`xG6u_tFRcX45mFF>w;1_8j83Rs&pu~^KpkV*d+BiR(Ai(>#n6*O{|&`>gJ5YPew&^d%%xC5+ngU)eT2`pkOUN+nH-d!zVdCCR3q-982_RQDPbbtpT78?YDBtihXjYMQx`obk_30h|mR(wk74Aw~V8Oz~#P#{+)HyDG>=`o{`l``Wg-lrfJ@9cA&I*qUnkfgPO+m^?SJS_q6=#6`=JxobN%{csEpY+wA9W$UrOn*#;j}{D)i(U(d|6X~$`{Nq}&qz#x#2F?-CEyz!{RI?yum5hT%pZ=}-p1SoQRYb)@FKf7h^F6b1Le%ZUbt<2K9&3ejYIBpL}wghF1FVW!~9GQA%i{aX$nK<cU4W{5|8kWx9eNv)#TUgf^`+Pjf!&T@uiQPRv@5N&9s($JI}<N6F@#6Ii(MzN!o>1W+BA|;@_~2QSVlo(?FbNA;Kb>@uVPMExCct3}@fMoEyeTnCOWLCoq1b?0RYIFb0aslK5B!L?9hCkz(BTaJ%F*0`(K7U#{B?H{im1SK;wMxzqG_tMK9i{zW^lHTmxVm~8PXs3etFTPcj^du+yz6lnT5>KoPMy^CrA4_(BDJXn#`pP+#IB~(1WqI+F)e`og~bWq7d^@BGYxMcD3mZa8Y|Cd$}^T>}QF3v_AesGgiB}a^!U76^xnn%a>7l2#zBCG7J7i4Y8QuOpmYFI{W3Cm}9!z0i6O5FjL@5c^y-T8GX2N|p2m6~&WvI#&%0cjLg&~TWA(+gc@e#UDs;XUiyq4U&eaV;4+{^xSxy~t^y{tWWz3No|_0*clfr#A<MM2{GVASG5N<P#taNjzEP6f^`s*AavFrE5k<m0qNb_FlzK-VtRf+*b%CE`ditvo@$124I#NaP|H;G+j-LsEBwr=;i|v-b4$v+)gO=O=Xq0;U7d0h5Qy1UPfmVhJ!CdNm2#CdIXB>0R@&6?0d}xcDwXQi>`Xs3wu`HjYGF`>g!GH`(^O<Hzw5Hy!sg!M2pdt5AD2V9SoH5T4H%zE1={y_8HqfboVv#Nf7L+GWOm9bNf-j>mvYR?fB)$$AI`V2jRe->Q@k{3DSs?4z7oeDq#7zH-KSgwUtq+B0Pf>CeXY^VZa(4n?s343;C8xstgk~)~rAuQA4W4{r?Zj)c9p4avJwjKPF92U(^JUGb%Edb@>*i(&x+E6y7Sowsy@|G!(K-0{?P9w%YRH_Gtl@H`&OvM!gCNmV|z|JTkA$I=<j)AKIS^Q!7XIc#TWb7=IDyMIlcE{izoEh>&0Pa1!^hz-b8>^{_ZWPJwWd+Q;ggdmLfaSEz9^?cM_*nhDuRPX1A(N?@{Iro9Poe)nYv4PapChxcu-&XMsl=T0NWcbJO3LR+!aX@`n;ZJNe<xXtHRbeoyDpP{v};Xi~Hb$+E91p-9=%(174G5F2&WT=mxENZV1igf%bvozvbG!+fy_eTcVZ6fBI4_FCQ7z!a4IdPFQ^!tE48?xDYG56}oXVj2jCr!FL$<FI$!$yqRbix(20RZGyz9gXBYnX)LoE-@Sg;@hxVXJNl(!O?Jl$uQslF&TffrIBF?oRaQ=+qI|6#vQ@S@?GZSZ3iqH=V-CDonyNOZ^ajv3ElTb2)*7Yn-0{0c{kTB#^-NT!#Ll+Xnnt=<bi^RRhUsH0sJC*m(mZCqPbvH}grf_6g)jXKoss8v&gKejL%1az0&Lb5*Wg#K&u)SBT>o3S6%u<kp0zT$F3#+jpP_Vq~JyNo8mqI@~J@)jHa%8{os|?tIiZk#<w*z`(W?Qd&N??u(6ml6#4(|4y*v&D)!!)ht1x{1yDV$?Qn;Fr!#&++;O22JR@W#H>UMi44WRrAB^q(GU#zHjLeivI3+dE6xMMCNi(nM_FbC^ddDcgCK4ATp;wSGtl+d<3tv$P*+x@JHb1g1rNNvE8`_gGzvl-rRa-1ITVXab%y6~iB<&(HL4Jk!SHPWvly{lBHT)RbXWZu8E2=4dlLgwNM&*Er9g&ppyB<BJ_8ZUT9t|VPgO8<DuI@Pc616UgLrs0@6Cs^;O}sU5S~7)5RWKpZfa(u*hZYTlv;B3fOw0Z=Q8y;r-U`gv<f`LqiHd(Bj$q^+7mQ8vo&jWu?XWY8QZPLaC$^&q5)X2ZfCVt1wEH0TaLm~hZs!$(!k4S)gcFLW7=^h<{#cCF5p@Hg_K)LHJ04A${LtkeNo%8aeOUbo2_<YV(4iKh`qg}X(a{w&=L+}-I4)RkD7zX(J=^yL2-QM%`EuVhZ6)IHdJMZ`$X7bc^ixuoj<P*p)!-8TT;fL)ERar`IV=<`JG$ANjKFXyG>EULo9U)DPBA8feS^p7d}K$5M*TF8(22q3YD!*5QIG4BQbEr1t5o793J-t7K&RIS@GVxP}|ZeWdL5SW+($rJ9O)P`>mof*D`VcCaj+c#+6JcBUKX%%DF84-lTN%8jh^D5g(7qsU=ZCEJ#2eP`_7@7HMLNPKYzzW~~^cP9wk_Ip+kE>EeE(WW?;-jkz55!Ejq0IJ;7hDQTkTRP;FP2=G%A_YMV(1-f2U?ussmA!whCZS9e|XvT?K!mCtqK>qk4a=O@KBwGz3g)j^?kZatZ>QRs@3{5!S_t#Q8we@_A6MGrv3FPr0rX!JLm<YBDY~f`v5fl7E&bR?o#9ZWL9b(WbjZCsTBnbJj3@Oy*oj+Ip4OMN&NA)JESHm{=7G+;f35-WIOJ$4pbp|t*DSquX*vVGxw_k^G(1*PTIfH6bgHUY7$wygvGMcjogi+>!!N<K}1If>epH(9^&(uia4|tLmaYbH3bt@E2XooQBfP-h=dELxWEeSd&$*G6{<QiBF;G~?u=>COH@1~0~O2rXd>`Tyg=#0%F8wf0bsDW*BBUte%6ho^l&1OUe;Q$%qjgSv#KA?|`jc42elJPn|D3a#^`j{j1Mds->o!e?!l#y%Fe<wE(kw8)84=Fz4hW=|#gP(W&6DZWka!a-yUst;dMm?jVs=;|2KQU%@@zkeL_yUx&51ZUMm$<O;rGamO1TG+paWUwKhvTem8}JJZvD<2CM@E2g!YgT!&b#^U;y0m<N1V>H;raOs<P@c2PO{*KfRmu{AsWF5_J|St-SyvsC;BygX~{$FyW#r4_?<hfhe&ZNsc3>)t0%U+73Hxiv#YEhF-i^rA*PkqojNf`qE3~b>A-V-ltw+PXx1KT$DdjOMuV`{g9kkLtE$^NYO&ebM;&nY(i6o>#uS{?N!}$K3<I{=OC~n$LI|&CSUe#9xj;m_LEGBv-)X?Z3zsPPd`-GZ(_`3J)#S-(-}1OtFK=M!^aNseV}LV99S05h-LoX+kq%pJa^%=b2~gLnd3P35zs3<6olV&x!~O8pX*JZu;a24GF8XS{v*O^fb1)qMYkw3ZWl{4DRLWF&^)gzC2U6<1j09bSC-!y|p0D^q7}@ra)RU!n5W+D2)`_x}pgsPY1C<DJ1CA(pE$*IG2_}Ols)H;0J7=v~L!itu-I%@mlj2W^q#hn(G}4tpearG%TZNRFI+06SL2{&2@bLf$77VJLU0`;+p?(YW6AnEyh4U0<A`291D45uSmmTO4+}U-u6Vlv2eMhsZ_d4|DE@9TF>?q+27OU{*>}KW{7+JBXu@UDDRwUXL0!e`2Fp6Y0(Sgc($s%6qUR0#+hSH&Um%3Q?2&61o&fA|n!-PT?E&}swfJ&)@ZXN<IJ75qML!EC;S1qj!=X`Sqp<`VJWoT}A4sN-s#K&pMV^~U+-X)d}*GmG(I6IZG8RenL9==FZH>=o2ku|}z_t%8)shrPG87e|Y{slNPHBID%&-?fWd0AS{8(BQQpfrt*LRGPuEcvK*TRwXBnCqk4FpP4VqoMsj&nAx1;z5`BikKy+fmilU(0+Gd8USAHi;5Wnfay+R=*VFl!UIx-?L@^4@~81?EPN1$6X=NP0Ucq!0^?_kQX@+!SY8Qx1R!t64TQrF!QVY%srr1!PL@n7kPsKj2X~kvZ@v0M1+f=n4%66HW-<DDf5!(``W-Mzn~;}d5dJ?b0QuUNLA^)(sHqx%2AV~XE=`hlcLOFh2;EsT6G(FZ1~iW{x0*|lY>`;jqAKtHvWDLoov%z<2=Bl=YlZ56RuPnHiS&FZ3By0_J}C2GpRw;NcRAUSxXlkYP14q#p-i^Hkz&S@i2^ZAS|Kah%3VPC&)*`@RYTI79EE^9LRnlg*;u4f?Ta)!*yPlu1{O{?&K*CuRD%%5ueU+190?LR6<<-ySiu@yV)a<jvM_V?t|=^4#4rc-AbO9~Iq#9f@gdKWg9`LOjq}^cyV@U@De;y5U;LoSo{*mG?IJNE%SUP%luH<adBccSkR1yu7f~O@E~2*)BJ^Eq${3XsTWQL1DdnzEz3Feyrk~p#mbugFW|v&QlVnfT?Y*Z5rJsZrOlTmJPl(UiTJu0i!_qVo+59Ku&r|<Mmvs2RGE7DU>SC6QhT+TwO;kD3a_PzOQCzhhyB-;$K|(&au2<voqY3AhZzNp3fR^7v0))7j-s>zO-{@sq?gpC(P(6+pL@6dTJrHNm+D>(dNw!?y0Uh07hc6D4t=Tc|j~8v*)WjQBwI%2+)0Bcu>gY})vB*x`MKrLzM1yOY!Uf8E{SSX8R`(V`O`N=<NfJgoWOEmZazIopklUc+ctA&!Uig};vxNGfi{KhL9PF4#%=y~US3~4@w$Qm9xU&UxLl2)Dcv5ZE6g7+;3IJ9cg64`p>s~1o0l31G1oz9&hzkv%W$LAP=tG+L0b5iP?P!OB;-Q$|^du(wK?W6P%YbHbi$FgWwOQBtlv^%Ur=72jVM$;C$TZnY+NsbgY#WED?7Nb@!ye6OYiX{YcCf_>|4MKj7Zm+4Qi)0(?n^?#Ex>d=1!a<vk1Zx^cG?WVPnmNVz2qPmpB&P{Yxqi6q&$>#iV2MJ2AXj(^PyQ>bF*J)jVeqmhYQ3!v@x{Q@q|^~91i+xWHW`g+WKYc-FB^41R?&33lZx5Cj9P%vU~xU)Kto|W^`Fk^{{>nS=mmA7VtY+-zu$YSKgfv83u8SKy(N@iLi`??<HIMAMcn`;hxAK18Sf?!*`ZlW-ts`O+DVseUW+O%T$HpVuZ`66rH^$8I<atrxe$6u_;~t!p%qwFoXPki2)*pl6AL`;<9Ye1-Zswg27h|G{C7eY)%nO4UeQrRMvZ0>S&BdZ)Ol~=!n(hLgPUh;GStNq2zZbyA$q_;NfaBn<&S$FUk~{O_lO3T{fu=Tjhh)qhwJ6`FNWtF4*&sLQ}+0hKIx}Wb<YNE~jGHY@jhZ3+yRVk@q=Dxqs|dV2pbegjj#B7ek*?g=S*=?i7bgKch7}D%@^A+v*+~pJmAN2(Cef(`m>iCS6og2qSc^5VquWf1ispI6nr{u0{qQvL*?r<5KZ<FTafhY#;#T7Xk;L6!@B=r<)&KahJK*#5dzir?_Wt?OydQ_3K8h^rTzBCLpT-BgjHGp?Mu@001C|t)~(~-H6xo_X57haFR@|bkMk2AX!bP4&9B$rz!n=dz!V^ZcQ-*n+2&bpL*_E!iO`RV%#+In2p3|%>8<L+}<DBAcsH|8YMBmbn`^F&UEsQif3EO$N_bda?P$wKaJSq4y~U?3pwNJ_V?Rd$nmdu{zz0f!o%LawW#gNE?7l*{DFH?)?0egQz8vCPuRF%8g{HOC=K)AKmE-#{ca4Xil%aSsW%qBPdUw5okC(NF2z%^EL;x%PfajHr#CFy6kA6U1Rg6GTIm`UG@`7&lkFZ?GpTDv2rbV|!rcl+(x?u=81(S6j+~Np(SWtTc}-|&{a~I;Z^6(Fh7n&5&FCznoljw(vK$pE&$gj}A$|q_>?XiwL&Lr`Q1)|q{gYkYdnxO<fU*M#_d>a+F)~s@KISbKcbA7)7t99KnC?*sK@5XC^-oEK&FL+hZwO*4GcNtF_=?k1mzhQani;1v61nhE0b#f{t1~Gprq4wDF{R5#47Rfb2KSyh@&$qer3oyBoz+hx&jVtV8Wn|c@1HYT*9Nu$yD)s+fe{XZU5bvsE_?aw5-Hs7&DFCR&;oYZGD&c>bvZ4rB4Z(tKD*ZiIc7?fDIpW`d+5yOA9Rt>jK$_Aha;3F<(^VFz=zX)gA!eAtTcU4Y)VO9FVhi7an?bS=kA79bp2$gi-AoZkdv50wJjL+?Biixv3100`Jg!<%6{j9K4n~HkC(4Z$9qZaruzYVL@5oIoGqufvpS`^xM2sx;M>IpX{*LdX4A(?gK(3~8~VQ-gPDZ<qtW${d=?Vir0BQtq{UvRMr!Wi5x;d6adSXK0yG=5e->U-@>Wq)(Ms?lN?CtqB5^V1mjEKK%}G-Clh)W5vFrt36Aw}|qlpakoYt(>n1+p=Z{i7D4^;^xjbowJE@x42JDhxZ^AB}Tn+$N1q9JtEczwx8K;X+*dzKKor3%JNM5N5Be8ru8rgOS%<QUy^;0xTORlK|xjm>j!iFenDXoIg9;gtehijeg{p7^l|`s6P?xttUh0$}uh!>XUG!7-xad*8riev1P1!qY1iD9TbsSr|Y}_LSV=2chTgMWUooQ=J6^yhv1zzY=BUvCYgPz0#>89voyRBp~h~kr;Kob*S4Ddn@WZC{YwQ)&=x@p&*S$A{UD8B1gF#mrzH)dPcnS149MNz|nzSdgu+)k_UMbqSu?g%gX5g`?%U4X#%FkVQQ2FFb*v?7LcZM3<j53Nbv4c?Sc-$Th4ou8{q`yZXqOD4toZMdg8_B8D$RG400hG>gNK0c8yRiwvlD-viTDa)i3pviQLbhf<#h!01(FK7k{sm-|0Ci$CrI(QPl}L0uCZ~M~_-Kb>(ETou#Xg^L*4y^UUE=m*+a=9{p9faL!x8__oTDjo(zMyztK!7Ks!#_SjcdQ>f&u8mFy(ZcFPAp0J9TbjD@PTxzZpjqw!?@*8Z$PU?Es^3o%#5?2C>VhX-x_#*O;pnQ8`G*X`@m(G8A5(|!KRJD;Z57eBM{5?L-!a^4PryfU=8|fB7QvYf+biX8f1!Wmp3^$Sy1q1jC5jlfjz`VHtt1vX%aEz0!!nV?s+<o<jm_|v165<a>HV+y)<l!l}qwMv~WYF|vgnPosW8v*C57Dimgmn%+8DW}a@uth8$~}TnWb()~ULq3;GBRD`?%1-LVmh^M%g&5BszB6jW${xpf(DBXq&S6DX({U_v+Xei*%#oFIxc__{zw<S$FA@|nGNep>+aA&CJ>}_d*A#d1}fm}H_JSzBCo*vmYCEA4sJ*F?k|P|8|P_;^IOib5545*b&`TC%XUewg5+>l*k=G8oPU|p?CvXiUsEh2Cs->r-)+y7`JU_T%&}>Zd`-0d30fw1Ns#>Ob^S|H%oh^<5d0!hXY#sz{OlDiud%&s4DY!9nKm0Z@*CDbdv(Xsj<9Bm4%TKT7TjOy)P!l>nqcf?mgddNDkuFj=G}7#;h?QC&sI?)i2_Vj>Y>BK05<jvCx)twN04<VXBz8{$)Geq|DbYkHi8udCwhE<FBIth=dgs-(_?e2%s3Kk;^eCzX5jRr*L*<zk#+vP^-M(1)(-2hnThlVf<x4Z)!$=$&ZBqIc}=MX{$EHq_0G>b5cNXP{241nB{uF4)7=%)li2k2<|H;^{&tB6c7LVV@coy|sUIj?THJaR*vob%%Gi-|{3%r&-uH5g_cQzM;`eBA=69u80DZp`=}P6+K%@c}>?8uy45@IeJ4sPcVH8}yV-m1F75Wss<QOZ+|60Mt6LkekV4grYg$z9uLPNV2t9KVN@!%8{%d)?XS3cJg<L}yR?moELu+nvFE?MTo>7S+v>fT{8iAvFi$y7G%WNLPcDtcmi2c>GR8gCk61iC{3uK@wGLF5KEj8+a>z%-=xZ+mWzPM?xM3@93hIMh#P$-k^bG!LlyM10~JPcyWgqzR-EwKX@w7wGK*KaVHL^#<bro?m`}&3_Zbqln#jF4<!cRpjv#tZjZ|kLya%B}9mP2jA3I4H#&`3S-dqEU*nOMYS-gkHi`P(5<f<6cGzDZjC+-u9}IAHkw|I4s50q@LLbW98CmE+_+v}qx;=bm6SObdU`39FGIo}YvCt%t=Lda#9S&ToE%xIkO|SOv&f=-HTTs_|2+cmW`T7ZJ8DnH3MfEc0QTZ?<2JI%w;A^>GBm+hQ*=ba66<ELjDQl=KVr+osZC|ixHksZ4C`JdYgwknUkhS4X~(w@$L1-Kf!RjV3`Hap668RE4QmS{GEw3jUWoX{>MuFQ)ceB!FPvos0+*YsKO1+*3yo#jyRwx-&to1JD}gdpj>ZO}>C#<oEx?lz2L2uVn_GFF$%b8Sl^7j?RMJSfap3Q4vs~wRa^EU{abwpkE<oatm3ZXYVz}as1Gr&WnOvYHs}<SZabZ8eX~T=Kd&zJWldIN>RaQ6BY<w;e$<Qbj#cS!m%EPFlgTe}^E9xXsb<&#|rdSe?MbqQYf}P7=#A9Lq4S@ASdVUK+#T9fm`(U0|vqSRdt<<Obu4uB~u0$nDlna!9@X_lKsbzdN;;I$cgnKMh(glw;c}Sjpl1vQfpIGkTQt}LB{&s>o<T&)|pFt-BYu)9=`(8@jidvzBNaQ?S0GX`&cM%}^UAVDV7_^Xqx*e?mp@}?k{9$@esJ6P&=uL!qAnh*|Tde+&|9v(1!7R-t5QyV{)GyD`<5fNxbp^KQv4B4>ZZ*qv8{nMXbKOd8QC4@e`8l?O>{|z+r)qCz>j4v~J9;5JsHiJlJgX~eMO`m)rMh-F#|opHhWciTfFs+W!h}wvBaS~VVGnS<L^Gt$Y-PtkJGB4oyGTd)@PoDb`0nEtqg9EK!MrA5T^4{VOnF;EDmq1hk1uKxRbLQ!NfknxRkC+k_I26PBuOF%Is4+@%MpJo2=rtv7XJkCD=I!GU)RjlX>nN85O<h!3TH<)lkLNO*7$4gMwbIwC2YYYU-3$6@!~udDBOjCXFRlB1)i_dAj)0HD~C8)uoUyZ$^dsN1qL?wU?42_1CWmqf(n~cZ58$xlqooPbJ%?!RM8z#!#n8WSN%???p)~vI4@A`a2y9v0%s1&wxxOpA)BLFgg2ReY2W047pw0zBYo)rClt35*o?+e`f-Ku!t)!56`=^|MZGi7jZG4Eb_Xx&3UsuH#2w261THKMGMeaU;anewqZ!J!;su(C_jL-@NA4A|!YPgHSBFabwW!9EIKL7&%3Z)8uw47qV;k<*>ev0+<F&5u?pFgUErLo8u6q<AqJD|bz*fL(CSmN6E7I$7geYjQj>z>TqXONg@k?dv=LAv|i?U&4qUN%2a{A=6)<km6guHllJUY-_rp#92fbL5CsKd|zGrAJ_kAnIFwht@aH7XUD5?^X#7aNl{)?#x%E^7Ic`=<j5Wspwd;HRu2t>OT|vU;bxd<k2%sVr?ATTQu$o`NKEr5~Xk82UP0RS=?ZFVU2rE@c)CUvx{FQ(~`L3DXsQ9zEg`pN|(7bt0Q>*-JrW-K>QH>|?GJZUfl)Etmnz!xl~}X6++9+|cgmP&7Yw#;5XRSu4)0@CjbAreq)3_laA~`K$5u=${dGlUNBpH7z?AznOJ>85#H-F67ATD)grOgh>ayP*n;7c8X^4pA$&Y3rjEoU6eT+V~98r5R%@`8#l3znY~!?d%KOZj(v{rWfQcjy~0j;l{oz`q%@N$ui44)+TGK=RipAmVz(>bC?Pz$h(BN{0YQe(!y3JV&Z#%MP}_5&y`r*ViO<~&>{m9lGczBTkaA3!gM47Sr469C0U}$aMbQ-R8v48kA<1hSCUB?*IJdSyW!oI1zdz04okb)P`lUU8R61Yzi{7D`FC<SWQ6Q;zB0-zgQw4AV$88to`AW9}EX;JMGE6cM>dNgE`I0nhsrT;}6Hcz3dW6Lg721f#!xW%Z;SiR{Ga5&c;ZhgYqc|d*A@x2!A6QXKNrq1-Q?Iy)AyoSmriW*#r~Cg4^6)w5Gr}tmmrIUPCgZ5ms>T?|w6yAy=2P1|+&=+lu)x#W&ehe3{fdMA%~m5;<L0WtTZ%ERJGlq$6;(IG?)E}V+z{=*>^shxr%+8Q;t4q=?gtOg2bqjrSfyfW$aRCt*Frpq?1=R1dh>)hDqiK%by*IQqa+Xo0je^)98)-gb#m{*cwLp=d`JvMz*JPP4D28CarhX-$LGHLA?U{E<fWD~_NgC)ocaFawk(*KsC;q>U+V1qpu9f=!{8R$q?N*t@(4go98SGKm_!fj$ol9aP7f&ccaS&Lt#7Ir?0fhyS8qC?io;jquAMX)ABRjm#r#=Ij%sC4moo=Qljq86RU?|R6;8#^29s0?xf#=H7^~PSAtNxud-40(0<}Zf)2q00j2uAP)CN4Xr>h9>Cr%k7uwvO7FE7`V)ItsSDD{zW-{O~8K-@hXSgzglOFhgchai976I+t~p|75TrQHU5jkT9&L$v~_T3@9=WZ{aAt!s<ijuAV31o=p61cWu~a1d#Go|lL6LluBWyTWdJp}RwQ@qUR@b~o7_2Oan>Je&C`!pa8Jzve5y$yb9E^LR=yA$G#oo{;#0X+MO_A_eIZ2X(nqrGcPVZWWlZB}H<(ADlyBIl>=Hrvok|y_S~BK<k2k`oT$u@P~jKj`_5n@Su>e*LnV6toi&YMFuztDJL*ugszG^&O7(6#{5})?!y&$h);ljy`Z@aoaHVaLBFD^_e~W`G44!>GLnX2QN7?oP2Q6yZ%b_^FAA)3Qo4Glw`*ep6Nh@ssRL~2d5vqkxHA5#yhz{b`2ZvMY!FWN(6Vb+ERkp5XR1k1WbPinQ&G$KxHBp@gQ(yomWN)0%4tseT9~I1>07m+$vp9y^bhj9&vr$#>(9i9BQYKt{?nlU7`jCAPv{-SZZJz)jm5rB?(jr^sz9lRKZGAH6jhB0q6Btd(2Pd>Bj*G9>kw`u1cB`fU%(6)?ZObE9lMhGxd**LQwcOY5oVfFsf^t;{8{&XQ?-|kjP~Gu#5}xG`bt<=>=B!cS#;A9P5nQe$L>HLWF4I6Rnwjn^M4fc9j}==xxvZcR>AmI-1!UEMmA1#;qCRUl|A`}xqWXxbN}<&r5Y;NWzMO*ubB!iP*~h?Xg9csd!%Gnm_%wII=p<-c5ho|lKKa37n(|JLr#Ipb~t(?X9nOV+c@u@@94$vRZu9ML?C=Pg1d~%rU30B*Og*rTl@04tG+5(4FVE}iaLQZ!aPASWKhlYPHe`h%|F{v3McDngx~}#QHb`xmkb&clbm5Qun;S88gOcEM7S+f1cuUCIVId?y>e)c9;}8&P1zMiGD&AOvloza)fc46tt3x(tH2quG=m+Et;zb!cmT|yhhT9)yOR+6NcXZ6qV{kChxt=k0~SNT_`<1hO1AXH6LnpT+{KcVqFsN^@~?AP4K|IzIUp_tvrqMGrsc1d!fa>I6*}i6n(D;-Iv^tze3zkfvqN0~;)>Nwc%VQ*3YE$<y5ljEBSKJfa1L3IQeYD9SodYJLc^8n3%YfV8Q0I)Rlq{bi?f9foE#LS`Ln}acW%noYgJCK9UH0Bs~T9`?^F`U3WO(Ea=@uf5B%Pl14u-v+^{_b*`HC~X<Ziom`LF_S(W+t&zFu&(M#u!8X1gJ;gmHhl~^ehNs>=^n{O?I-^C6|kn-sLH{u@WIyP}It>TG<aiF%PC)J9X9#G{ZmUfi723YLpVTr@bXQW(z_lISf8W9rpLs2Sm4}qElLFvE5!1{-7Py^MyeE783FWJoFZv}V-6PWtimFjbKl>N&k4OUC3BC#DQ|4CZiN@WB)VO0Mq(!R_|r^BY8k#;9o4~|1Js$w5bx?8#-u#@N=4P-{A>A*5RfM|fZZ?T>t0hV0Y!f{9cj+-X{=@BBhFsLsT#6<-`NYuEm5q8>rlP}i@0M)Q8HrAI7%vQaln=W`q55HCvkGCiE#MAlXCkaT<S*t3PpY##uVO%(P+oR?d9YL<GHU9qHHNVGd6A@Cjo<x}4O=Z2cO1mitD7rZT>CI`tba?1FL;()Rtru0(YD9sC8;AmP5bzC;ekRkQ=F^<^3e#m4qtLZf(s2%bKxOZ(h_`2v4J?;sCkT3z6^xfY@NFB?sf>U0qmUq!CPdQMI1tiy&YIBgORvX1&J^{F9Y)xPCm!Qt;VU2=|G{>Gz(qqy>&x-v^gYx6bD8PHMo`X~JeKUK)^a#L!7;2!*wy@f<|VHe#ctxDt+*D6!@&L1ne`A2Rx#2}J-EUi?N1;bnncr@9ZYu52<FVmDW>tW@(Q7ZV;;soeUuVdX^}lNhVgA!uiCd4Nr-t)i{$?5%$jcnD)E?;hS#;BKj;BTIS9fdKLb&o3Edqd=fqOHy-;!H>;hCI6Pc~i?GQFTc~@F0mAwlCy0H_lzc?@s4}1>(o2p*@9}uaEfMm3xWU0ah1dDzB129@&4AWNTd!Le)Nnr&h$J%jV98kJvkdt>b=1={aL~LH-Lw4WY93m~WEY6p!^<SiFHczegyZt%HpnAusE%)X@(2vh-YZtXLWEv<bIv|dKd5|Tsl*gjSIb07PKAOvz0IrzIw(Yc|`iMJgL-=ZmmpPYC<t2<pqt2V9fyRW-2B<HjjT+m=vLu|woSGSkeIW)`wYsdFfeLGz13dtXjT(U^Hx_2_zh0M-6N*;MOy4)qkYY_g&K&^qx!uVsfzs}WYv1b6n(|TZ^6jE!G;vgw*0m}k3PPdyXKXqx3Bdb;GEY=6F$52PtAYX@^tPqe7YG|*Qu%U5Q$noHF(O=sNsH;77`%JbG8Y#$CjlR;k(zoeHybyg^r2L%{-`*cgyukVXl22E(0iOPT<!dFHrw>O+Nm72-IIzN6N@509Oa^r`#{UB`2&sn##t}b?0oh}mkokDWY>h6xQ|>*oOzbK&4?>kW;yL?Q&Of+JdQXq{V;;N?2t>M#cbuZA_;2PQ^{u~(gS)eNEjDN>&gF5vhFZzWe`1%)`Ko1YkDfS9VUdutZ+yrJi_Usk^XsF5lZAQJn`l;ab!PNb`V`y7fp&yBp@hxsdexFM)d?0)?v)$=;!3e3hUDycWCCTxkUoPhNvI^If`-CzGG%MSI8GJHnl0(Os!Kw{kLHaB|b@_U?57l4n}_m&cz_Y?228K?N(>&IoRfO@$8T^iPl5w1Rd;`wpT!AWQoJN7^>zli8wF0xQEhTj|;M7r>p=3NrwR7@fs2{v%E0S%y*><i}uYT&JLAJp(zCg341ud3~<)t;+VCOcmqZ*jV$ucK-Bk)-&Q){tNym<zFj_EBq6lyCy+tSL_%h=PO{VU!O(<C6qF(kFi*5VSyDnI2k_19B7c)C9@p|?#+qM0v8X<HP?^V7{RBGaZKthdh7&}6c#;uTf#3(*gH`>vpwv<24T$1otR4=WX=FfX&!AeK)Y6?--O6Z<%`$D&*mFh_wh*M3$NzX`URPXfW;7IH`SGfx2`4X>G+!+VY<G-2Cl#^y7g;(PD>8B$bi#=$Ep4Y4ok)p$zmpU%MDljZbH_jp#4weUx5m<uOFRNq=JvFDAqgyx0}Xd(A4VW|szgG!nC0Z856$hAb2#jxYLu}=k&z!dht?W@MR+z5P^nR1L|&HB-WN@<Y0x1J3B!PIKZv~4N!a}A!x5IdfMJ7DpeMI=6l!`1cVj`56+#Zl#7zcSTkG9G;|WB<n?v=<L_&UqGGDK_KUA9r5u4(ZeZLVGblRC-?>D8>9AkkD2WjZVUf&@G+K=bk^il#=gM|se&$bH_VMWHI$1D1*+KuM&wN9x`F;dQiKQ*H}LkM{a&>Z{T9jd<tf#4*#BP=R<t{EVyXI+$~qm_T~oQs<+NvRw;^_Z-CyCh0`lZ2VpG4B4_#uzU$*!UU=9NR`Vf3Bs0k;pwfW&eqf4A+m{)=>MLkQ?lL;Z@Sh+{NVAY=p?7UR@7G*n|73KxxwNEkMFor2^M5FawBd!QdoJp|O^pV=;X0?=K>}yNkl9>$4hTikKwMGzD;MprFG=riiv(kw#JzWAwc>p}ZqMDlAw1Z!*$0X%h3f`#{5QfMM?`AM7a>bvZ2V(Xlim9=$wcG^^)R2hbjOonV!RtC5*S;NehvHDmV}%3h^WLPGFj)flhRCYElJmMLgDS3wGKBKy`4ry%~^=BU9pE3bWIcipOCiWbikbgwP2S)OE7-(DXw4tq$x9)5ML0GU{l?2?BLow19fKZLr0agATVjqQy<Hd_Nfsl$yH3&{N5zT3f3@D@#C&eDOFP)J6&Y>yI>M`t8=D6%#&W89JN4w2*sl+5q=)rS?VQc?NAw18RubGND*$K{nZit;pLI&6EgA3Dujt)ZIN=<(&kO5haJXBgOP<-A?*PjpU~Or-!0S9tPz>ONuo#xWOpIuN^R=nXOsR?q=-2i4!XiGyfCXnAhRhbLBAIY?MMvMxcW){&15Nu->rkOgj3+Z}2|e~!N~Z<rh4Y6yosq@$4p_?X_jwTNs~7R{w$fw<w<piCX$VLxpD9sxnd^pe||gGy9bqc0~RGyJAewlMe0&$#}%PX}LX>hlMnh=MrexhuQf9-p*#WlH--_l+(PS*=-?Scw33y@3OqWyGgSZjgt>zNRhWU>5$dbYEEq)O|xOCgWP*dvR0Ap~Bp#q>B|~C@P4XlISiFS`DHbz<$WrC0-LrnaLU#G_eml*?fxcEk|f@zYtcn=%3P9iGm4A22m^cb90(7%2~V!_`hWwp^txe4dkkM#rsE}oOu)$D5bCJS`CorX~lxoY$)V0M&q3X$ABRySFR%~1dF&D@jJmBpiGMhnQ<M&ijeVOe9^L~4Zf@{Gi>X83|&z?O;^0mXx`yPEEUfF8)B9ZZud7FH#uJfemPtoPcX9O@N+)aTM<*%Z8iw$^EeEgAX9<z>)p1YekfPQQ#=SLMJenw>Hi|(thiMPB$4aE#$ULIxb`SG6Ct+iV8%$C^$|Q3nSklJXf6R*e^Jg!7ci1(dt=3on_UeU9yR?i@C$T4xjSgHhO;7X)b4xi!Y^^u_BS?d$gZ4iD3UKTX`sJGKrJ_0!w_iY+~oIEK*K`ZbRg)T1$+#Izb1}ZnZJ=62f#+0KbVl<#Fd8T2Q_Uj6rz+n1OL5`0eq2>j3(^!50e$fO*@}XX_m2ROqYvMCsTB!K$sf|&_1cHnd0)QAZuPccPs)A1OENS&U~^@^TU0#bLlr?0n5c>ic5TufRYvR)a2Us1H4mYFUB=Sf1^?KJV8@k(1d^kQlV~crN1+DoHP`%d=qp=maUR*^n~vGrU|5#3eQtK;1&<E5B()B*vCe$(h)Y`k}@zJC}fenBCjX!kfN9)vwS88_)8&E!#A=4u$oe?CVeec{7474+q>a>AivjM(Z@bH8eIb2eOR=eFrWSw5yDJv%Yp(O=k7%j_N>!NnGL%`xrLvPhz14m@(M4n6Z|q@IrA(#bX!^>zqdpKT%sRtjQkm{L(#I|C^s<-MS-;eUf!D?s^slA7lBiC6V5X{rUQ&AJ_nRyr3b*b`d~N^-E>2C6$zzWj^EZ6si_PR#!5^NnCi9a<yJ7~Z{S{A3kfAM^*eaxkfjx+4mt+|@gQZA+=IJtFk4A+rl+B#Oe{4_Kf(t24tScwAsFz;Z(f+SR8~P+uNIjmA<!RCS(O4qkdzN74Hrb3J1T7iaLf#)C6)&{t-`(lBZs9NAwz)*gYfv+0(2Y7BM?(i?(?Emei_MveG8Vx5P~O@Rt|4H+9p|$V?}mIra|SHExY9e<692YXIM%VMAN+J)CEksA2CY*+i!?;>qN2xs#mW)DPWE(6Lchl=E6dEy{-+=!FDC%i{Q;|*_PhBJ?1zFT0juJT_KV)G%#L>I66Gz1Ow0~Aj6TuUi3l6rjuL(C%DEUbb#dUK3<4NIh=*ZDr@gX$1O5{K>+dD9G7d}b6Jo^2%gx6r$NRC3y0t;&(|(l>+J!9L>n;DxLuS!1rvOQm(<iPnledu?JBjZo`XwkgKzo)5a`<85a6NP6g;FDnz9$V^ve?nY?ZmC)0MZTI@d0Q8)sDhw%sBKhlEoAJVhLdfY(MBD<Gd9n|JhL_7gNvUbS_Oo5;O!fj2AX9Tt9xU?Z({z@!(#c{U$;*JH#oC0|D9tO_6b^MuP5$^MC!9ufQ&>I%1njk|iaGLbNH*br3`j+0)vii!uyokC=kq;VOK#Y9}FFxXfR7mDUv1*hnQYZBXQUMAaC5+!hmevuSh#GtaTKqm)${$CiW>Ew!f%m?<B69&w1R}hg!v1A(-ymG*!34x1el(HVPKc$G=nu+t>efH7e5`t_*E7_+vcfrkN<%YkdX+M1N`_|QM7NlplNI<Odj{iqT=nV`2c#r{}Hx#`cuOtuE6n5KZG^K|AUk-`a_bb(M!;GS?p=3<tsUP3$JikYZTSe1%Sxtj7PRE^^zy>mq>8Uu6%zFfXC=S%`#_8n`%@N%pC#}PAQkVmvBju`$1BGy)3L-3s-Tc-UBIq>eV(g)#jd%t;n)Z{G;yD>BLUC@~m$GP@ZW@7APB=>?!PjwFI-2D#G-gw`io)_cX2w0EzEV*Mh+tBlorKPD(IM>_*+yZ@Idy1LdeLX_5@&Ko9b`zDzDzxjYaVn9g1{VUMv#Vy^#>WTx9!iAUK0|h!&grED2t(p<AvhKsIyM0x~2eMcj;&>W@fZOr!7}PG^_am4++Wg%&j-?Ly_MwpjY2Xpn8L2N)2L%IHIR23~zk}x^*-TGHUXV-<qF7;L>JAewl}Lu?kifYx|LEBH0GDC46l4t)3ar8uNe~?S|83G<jO5ZUnQwJ`ldY(Zem!Fzu5D^P&W^`E2T)YL}stOf4$Es347rSz5=spp;Z&o`tmeUwe5xWS<H<69&#U@4x?y)>8sX4`JluMsBS-XZG5ks5*>OIa4SBm;CmNM=p^U4Dl}9Q)h&o&XAQwr`|e;oy}w-`XL#KhQGx{^MF7N1jcsyn$EFqW52-|LW;pkH^VXARqb0hrmhuUF~ODg*7LCH85{o-v|S5y#pIDpmrF|VM!e*WWlK9^!ocp2S2zs(2<w88LdBp+{dE^HAm~R6+If6GAbd^Cg|7@flX>qj)Gt=rGQLimYib!&Nj65mT!7!_RM#V?=lpB-C~10!lIB|T7e60=%0}UZ-%L8U;UOb8Y_efS{jCRTqR8IZ%I690=!8+4Gx&gU^~C}!w`i?MXiE^Mswk>Y)sJ2?A%5&(vvfTsahZUzhVPRHj0V&W%+a($K{1wX9JJV>`Z{HhN4HvNINtdo53$h2SH%!fkC{D0{o8Ailbj01O0S$ZXz<*)Bc(8J$UJCWSi1LtQ!JqOVsi9DW77L;9@zDaZJtm#PBlH}b9DO?-Iwz6XLG#OCQfn7%Ty)q#f|BiQRcK~!2xt;M86_02_Py&$Tw9gZFvkFj+BNS+)^L#>~1H}3ks+A`Fzbrs1h1#K9G8!eA_2*xSb7I+ss_fb-HeBavF;0a}81kqn3rau?rk&qeUZrnm*ASV6CT>#-ldGr$DzELua57`s$BL^lFw=AygRip&r_&O8u_rgYcC^Y`UofiZ(S{IE$Jv!G9oqW@61c?j960WwF?`!kM`0zBPNW3DP2n(c?aoa&Tl>u!D&{kl8+E8Om{7f5&B30wrQ^AlMas2#tT1rsZjP@opYSTmGJp$goF&$sWDs?{F%55P`U4*J!)2X_bpZ#_xdd;i3w50qfP-@j3tp7a={Vj+Pc|0$44rPTZp)|98o5Rs}ASQk?{vHhHDrFnZ$<xHoh^+_9Z9J-{j$hKo;67l`4u3wR1z0ae9{hcGFs%~W@lWpPZAR|5R7kR{9o>HNZR1~PD`)$f3+m~cTp5i+0plJIYJissv_&=BRKHPC>Xpwc2aZ^aN-^a5wc`HBJ1d@hHk*Z~>Y1m$|dLqIsrd2?gWZ$&&27C~1(%=p`h1BX4G2L1}F6Y&52UcHATDhXXdh7?5p0m{Z2@CIHDIoPP{3$ou6a6B#$+zVp#d&OT-?E<essNd~9@w~_`Q%87j(67xGetqhlg|FdVGVF=^7t6yZtJlgdeIjUx;2VgmMf2-xZZ9k#?X6PJ_AZsB>6g7$HL3QlQcz0*59+knv+n2FH19d{>`gbm+It2>uW1=y^m^KwG1<=Fl{Z$^ER|8@)IuLN9p7Alh=W<A|8@VvEF3TL@rRTzuI>iUr;lL!|6j@GD?^HMTs+m6B9qcJoG}0C#t+$qepn!tt(o^?{2#qpe=C2j2<1Z4A`-TEl<euD@#Gd-q?8iURAd=jJx8s-*qp;%&j&+g`8I<~-g_9WiGlZu=PRH$#n;XkWmUpB?e_S{NS)a)o2%3uw@UWuAQ0m+A+Cbdwrx@QX?>(R>5x__&a<GG9N0C|eg=u@nT@MVr8?ZLytIQClZb2!@4%EO_jPuO)C*$VXzDj%X=)!`x%3qg1D`J9=ei+dg=IAFB?yYoENK_9n0TSAMI|BzxCak9uq9Cu7#dR-TZp~rpDb=|Vy8MMi1#Tt+H?)%2aJ8^4K}x@H~Nvdka4!3c}a%T^-j*sQx6x(@~LM#9czkhC;Vw1rM_|eHWb6NPrUn@cs_BaxVLNs%-Nr+xjdVJ`z7|g58^&Z`3;l06VvrgP332yyU&Q8b3k|-VM43nx|J|A#d0<Uv}3XKzl6DYr9P5(^|jY2*0<;#ftF!FYu_J3Z}@o_<j54lg?WbRd6@FX843UgwhFm#Rkh|*u}Bz9zosWE`TC3PQ!o?73YbRIsi8|BRm@rt`s*wZ{eKYjjpuczl;&OKrAqs>BiRjHeFJZ6mvs$ZlFz2|X$5KLeRFe)KP2ng8EKbQZpMM=?BZNcAh4(udlKsgb~BP1J^j2MIVtDu@&Yv7eNoRi;f?y5>9J#jtvgWaU(%Qbv-%N&X;erbk0ciBg^Pru*DTqdSHT~!7qZ(jkhcQr*++ImH4MQ*JN4;40f=v9C=G|jWo!|kc<u;%(FkI$dI_OL)L}5jr3l?<`xh!;;Mr=9h+I4q)@uHR5p2k<%FMp1)zM5{iv70w!=-s?=b69UA%jT;u=L#_qr9HM3l8}5YS$wGZk3J6lWGaJq)~3B&>?psG+K~B$Zo~TvG-?VtCkTB;ecOCiV-4oilGQdE9AE(8R1-}Q9LdU`vpO-Su)c7XAYzq&Wp679NY*rrB@e|FNLI>dURmF?(~$)60DDBm&sXAk2*?91q4g)!es*SvVq%#gMJHD&)nw{%7TesMJWadup~JHefgfwKSG(On)Pr0fEs*^xXxFq4?+24-spH>!6Y~<bfn!Qn*^M7Xb7H>d9cOrYEF3$Ui#|0c%klPF==_X?Q^%k70FCA4+Oxcxpaizp6fjLr~wP)A_)XQ3j2me@iAIWOD5bVkj!&4_VSa#a{CSHtcZ!li^51uk5(4EYl;#WQ~lE?07dq^6{1rkHxDsfpltL&>pxt)w$oUJewg+D{X04J$%1)oBd0Sj>*!*%awL|=Kc!%*io?qV6Q_bE6bh!GF`t%TmiHKZiLJ5_b(kO8Fk5d@h%~kiAW6klcvRD<l;7kimg0&kScXlS{v~|>{m$)o`DuryNqb2+ZIn$6s{U&}OafcaFui;_%qzQ*Ib(llietHvaB`NxSeAg2j3TariCRG9IFwE3!5qm6PJ_l$p@<YKfC3#DmrGoD*vb=&IJ~RFOhz&{LhyA=5*S<z#LZ`mgUyw9Y2WBtILRL{<1PU#_-i4`ie@3SSE>gihn`g9@jozLCl3z@DlIL918<#{4d4+k+yhWQfX8z(1bEsu#8ylT@VH&>psFXS!y})SW{;HicRcUO5s1OFhs^W@#j|uK|M&!>d%lT#*yg53*+Y+N)XI@pvx&_Zcdx}0CJ_7*I0E3?qmqzjnImE11tb!{{v8rNS<~4OZy(wH+XP4kNBKFV+_J?g$F~Q?mdir(zs;A&vbP9$>VkXf?!wHWuvk?{C42Lfn-5U7&iID@_Uypz&$R*Ky^R^L+R*C;F2Lxd1@Pd6-(h^FHW{vka}LzjQ#LbIibc<ROlPn6<g9_0?bmMfW6kYk^H_wGq|Wka6k&M}D*4NlGLRtKc51}0pF9=&azF@tyJ#wlB_ptB82K#Sy;&fS#lsZ1g+obap*q|nh4k#3CAPB^+en3;KU@<%m`non(4f7U#9l6p-ByRti=4|2m3XnfjC(KeEr((#mLK7J`1Wv6c#o&qxl6|kOojTq5nd;uU0fE22@?d_b5<W#!T9@gDbn;8FD4)%$(=j6=2rhu&Mw|%UhC_3b27zhn%8vlNJpWdlNEF=8jI$_WY#nWLO*rqMPvSy>0z*b6O;s&(0^|Ac5?oyW~j7_$dh!YidE{ATpwtDk2IGrUYrd~Lo&A48e<-`J`e{ldPM(S!;p$_iAR6vaf@73t17DV$;M}V$ka%z!241TaiWO4`$}Pjfqe*MYGnTUmDS8TVJd_ZnkRG^KFw+0kDly%kXm52znzh>umF^Iv#Ex$#VLri{(q~-Tx&V;HAjCa`_D#h#wO#zi(h*PeQQ1{lAk_Y5nBpQB9Ub<5-y~Dhtvk0DbzzoTRWRd{Vo;AtwpLjrYKe$3LTQN1xQ)^sJd5OhA?0O5rXj0rGiVgnM03^$a*7Lr1^EA&9l{{zhVUV^H*3d99Yf|TR8)+?U8E>;HY5-^L-hipbf2p!ILN#V2sET2qI()n42)AZ6`tTWGfwEKffYb;q;T$Th@;@t=~Cy0yV*-aN+-Z#^4+$7k=0)BQ)v&O$GGu=)d0hUUxZO;cQ(6m}FFHND#xXjx&Q)97rbQ!-9_}bI#e0f)Sm{N~1-Ih*z$$*8#U|Wb$-O*=?3S)&DY!1s9F&?sXsVcj_0)YN!d#*R&VSjMT=xT66ZJZ&}gP^Ke#f4=bVQfGRIUV2?Z0<i#(lyOC<uIRk*8YRh2Zb~J(%yA+%fq6af=H3FqzShjgUIhPbT^~WGG!LpuwR{kOKq*XH+UcZ54Sleefib{t3WKVzP#QoV=$;P)wpFHYJ(o4-@Sqc}SH=d*WtLa!R``*_U?zv^$8PZ4&o?Jc3d#9(#9SePW<RR>}erxarMGE)-5TD4}uc^2<#K}&8w~4G4!RBB&-5czV6F9vNj$u!99IwEWrE-+Rx*<?Zzt<X3+2(bSvzJC7f6Fp54(IK;rK6{Eqt9X+A)XI(J!_KJ6;%EV8H2-z^4qf><Jq&xb<OuPr;*R;TzH(+=uSo(42oxd{Yy=ZG+^>U6lt6Yu<=qq4)4{`HSN{?yHX9THtbVx>m4$vaD3=_F|5=SWNOqqIA7Sc@ZI69y9`_72=)lfeVYB~#}CpIm4%u!OA9dYUTdTN+oy*dW2b?VY=e=BwsM`*3W?b6+od>*3=JQmY=~I<GD3Ak+=s8hHQPM9ey#6H$72!g=qn480g4v`epPq=Tiz*8N8$6M(tX5a?-;xeG4-`DtQcLOQ(p=m^e7qoLZ?F(3%k)fukS&3VUDy~EIKYkqbUm;q|mryFjr2rQq4LSAT(a&Z^TpBaf}J^Yd>@8{HPP+HQ8--ln}EW+2on`8_f&__Au}>35vfGfP)EApbd`q1?<Qa=5-m+!5|>5U-ZuYk;1}KJZp#Gjd=w+)4mCh-pK2;@_|Nc$QIwAKS_o62LmK82aes#PhcUFEJ)nvlYoQq+D3l3j^#mJNcudJeq>)x_-_5j!0D|!@4CI6)41$>gbnu?4+7y4b`=X+pReryq)d7+xnVeqsR^@~clj}&Dp2zUf_mNSmg!%f+&kx4xDRMHJxm;GAcWdHBaVzBbea2XejgFSB^3&;3Z#pvk=U8X=yH7%Q!iEh7Tp6;Ns5V(;pB%8K`Fx}@GM+L1mYD92!E@Q({z{5c!KRet&)np5G-pj-vt0C$SV&=IgjsO3VC``$rz=R;4nMhpy6`ZKe?b5QAmu)K;8sYyGdTh=07vDKF_Z``;UKM8O@}oOQB^$0)e);o4XwBH*KLlg#=V@MCN8v+46DY+@Z}<o=L)y(FTZ_WaW|x0dOqk#IfTE1f8a}ZcBCO>3J$0&tC2l%zY$`xTEy-3Vu$)Bq5P_#==o|Rw6$H@tU6_bzri0@7Z>oyKn?BA<P_9!o@jkf0>(LOritava63b9HlqF9u3hH{s6EPA)t_AfNn2-{jG0B=#?$J(&BjzoK@39VOen7kN1^=WtA^Euqgow!$Vl%fL_}7PwkD1fO31Y$h<EodLShor{Ry<GAR>X^ELX|A$9v+GE3EqxPs^_94nQuS=QgY=%N_vMA22CB5o0$=9+lX`zW(x8;ZWzBS;jPIX|FBW)oMG^lx%hG<D1h@)q@JhP~gkzYT#(_SE-^Udw?;&mY8LWrXv_SdqWnecNMI;r)xp5+S+RQ&7^n5g>S5BO#DfDRa>wt0yS8)b+l|G4A+e-{~*7*n39lTKWHgepvV5a%>(&hnUFpZB|i=iBIrVme`Gp>3-fp?}LAM5*;ZHU3h4YbB$<mIgug53Mv`28Pie`k_}N+G5XCzk$VLP4Z{4u8=j<81wD%4k}?}pNy{p3XEC!NvxOV#C*J^$3^)Oe41%)VU8DKj%>E|t>T560o8N=1^H==4+vTgK;KId6hu}wC*uS2Sm$Bv%1&M@Gr{^73bI(8$haK?c5mW2gV(nLcoYGpnN+P6m{quna7F?-$iFqB@=hAAKL0@qamTQsM#2|$9a?o935ea{jm)$PP*ib7VQ%C?cRLv6Blxtz8LWaItlJ)=Rf4+1p-7<GzW6irVopvGqF9H$6q4fQowar`*_h(=Y2W#4KNwT=F^pM`AdQU)oS1IFpO#oGvlst(zx8&HLUjIUPnKR)fj}II*ihm|a4Kqi^b1N;t-B<B>r+d0tli_)c?g{!-`>CfJ&SchNsadElaHcZ2o7QC310v#CnbU@eCme$$BvaQ?<So%uEeQ3#`eq)AOJsc9@=kv48PW5y9jI{FY1z&{(SoWg=ke<-e#_OM-bZ_?R{oDfy(c!m9^bjXJjbelM4k0D$)1!pf)$W2R#ClD6I{ii@L)*GBSx4zY`L&?>X*|!)s)U@^+hL(F!Y`+K*MT1L2^fg2w2411+}0NB3NqEMa=dLgAZhPU+Q-vK>zeg6Lm#dVgQ{&0g}1-vUJG41lWHb#;RPcQ8qR*BC#cR_*F;C^SeE?Oc%8n!^0ChH9@x+*76aQyF<gdJwR?L?rPsf{GwxC8e#{sT4%2nw9X$CSOTE9BN{LwPL{`D3%D<#cV?|P#;T0StRD5-5W?Ck`7(u-jUF=kZ_vkIV;ew$kT`sY^7wx$tARfb&8QMphRKJ6p-t_=xQ0upYX<Rd`BW}1z)x3DO{@L?c-=5Pn@t6}T8)7?y%;jG;FmA(6!o&6AdcVz@m~D!#A@1}pjtAhP}^+O?T#RA$H0aw21-j+BE166*J|YqJw8rcG{bO=EqaF?Lh%@eC5w|kSwK3k3At^&x*d;E4nrM$tqdDCf_KH5A5aq$GJ~)<-racB_BEv%Srbkg-zT)@3ZB3vARZILRSMe#@-~ib(Sah00<DP+>#u6y?AFLeE^V*`oW)(HGLGi{@DV6`^vdE3#3lA-btf?4&6p375xobDnOz35$I|nx%*ti$72JCKP8ygQ*inZ}HTPppq&s(LWB7+6N8wAyFWk{~ZMeWdZjC}(FQX_=Cf-1Cn3ex1o~;ZdatUd(QM?ce!R5?qyl&jD;34pdh|XK9dQ;E!MJP16R*80vK>&9BSaR~<8&Y}F+u=-x9XNqFI~2f9kyrnEej&aV2sSEuvjuW{*#cpcjK@Iq`T9P|Pa|s_oIVv26IG=B+{pSH!7Y%Yjy*|9T<eFs$aW`(6qwGP3xpq@9Z~EFg#KBs@7g%2rXlWKI7{Ca{sCXUqX>C)ve%lPUbOebNZLtgv){QF*UtNU-ORZ6l#uxX>B`vsQBQ{YC<xipM!__M2NMbW2`|`IF!My#4-Ml)rWOh!fEF7KwKd%;6rG;b&U?Q8Ca{h&+nc#SLc~m<ArR)c6A^q}ll-kU{*!t%e0y0`L1=bmBPYGA=8Ng^vWkd!6wb|8__TZKtTeCi+qOV;f;zXDEh3ObsSFi+R7v4A+DF%lpiA8;e$M=*a9;uw)x9h7FmeVHl{vxurb+0Uv3CD?dqW_u`IWxEm)ECU0R$BgwTXZ9lcohr8j_WPhDUq@jD^PPJi=EWjxxYpq6rdWZNfCq?S&E%G=F5D>~-~(3>T0H0V0D(=1HTF?<61`K7`Vt;<KX?t&S#Mc)}3UPZ);x4A5x2f*d6w*VZc<Fn&pYxg&N?P?+}8YlNZB5mpKfyHzVV^=;umW9WjG2-oay%nTO^+Xp@e4zczLg~4-3f}3N&e7z4l*u@&w0dioMjk2^cZObK%850<v1NfR3EBvboJX`VN8k^u-tEyc8ZtV#fY^OuR!!ZUu%2OSus2SmAu8vD3{p`+E8)5zq9ZHFq3N5f#ylYJ4h9bSl3*cJNKbOFZDRakf@4K0~(SAX%%Q*DSp}C{lyW@r6w>)A(WP()`*K<Iqmuh?Vge^E(v2zCkT=80t%uuY@V3V)(B(dtAYkGCgyEL79p;}s@*|Vyd5!QcL!IA&d0|Yk)So%y5Vz{7>n;JQZe>z~JUNBs8Ny5FR2rW1DMWApCBYQuq_&JDYqyt|-0a}x6<UZjy%W)v%%T6K1wXC=O4)~}6J!cFt+_{JO_Dz19VrU!TV_Xk!KVBeWp%yiw?SFjN^fI+_$ChEYXa|A%z*$dHHuaD6_xuz=+kHq|ZZ@21D22t_&;t=2eUyy5T<h3CG*pq)OekUxcwH^KmL>SSd5?8YGjCy!oEH%GkP9#qI6q={%W2TJj{jPxk@pAvQ8r&YvQF%lwsu(E;uFRs2{kP@qk;jbf5Zld1$5N!oZylXGCUm3x_kyTjczg8h{|Bd*)%<mg}gmEuVk(ng%o19(j*T77Mcl|2(k@>-A|{=ml##_LMfp_DX*0PRrKK{8{?R9&a8@KZlKf<UFa#1qY<lw5JJ<9K<#3ASJuHUUL=3xoAIy!aks7tAaU%oZ;v3*U;&=LbSRizS2hZ!g9nIQ+LgB%1~t88>fMMkvADTvsd-M&O97?GT!Ha##s@BJfM2R<XI7cX1%`GK){fce#R44a9>{fl#$*f@_#rf>9_ngODyJkdIU($&J?w60G#33e(h<Bb^`lD$YsL9VArFkZ7?QBG#G#D?t@@K2)*{Rhp<!k?T)GZY7n-t<$jx9yi~#a1Tgj9`n<<nR(5citjZG+33Y8<NBqOlJcn|QaAS&0K%!u)<7&1~UC$^s+moA;6YbneXS3#*jY&b77T9nEQS^y<t*&}rj&l-zRZblAj#8MC;1`QCGefx=H3gnU?oCqU)#m}zrxP)j!%b)mTO!iZ>tVv>NtWM@>n@2LO$=rb|f|Z;}*!;mp)8<vt8_{VTQ9aDd^Mru&Yg{lOMocSN1Wb=W1S$mrKWmzzRRm4xrRbW-_kMy8TqvjKOmB28+raIjKM0{{j!DwnG)DZH?-X8li^BnG{iZj_3lOq4L*cOX%o~-o0_<gFik!hY6hygG9SOROb(gj~Ck8wePWUlIun+uAcQAAAm$#-5Dv(7)m6JSYH|KDZb}9~0$T5fXK-5Rg%s55fa``UIgA9kdtCV#7hnxo^p$o~zcj%@w$2<+dP@zTq-&=Dvvlnh!g0+6gF-;yZ$yW`-jxXujXmLYOV2&ZKc~+UDh%Lw@0bcA4Dj3560XEWdXTGQajW8J~kQj^`TSnH}mGYq*Euf(T=W6eralf5WSafP-<T6&pDEt(u?pdVzkf}?<w5jzUoT<N*Rl}8SV}jN)iSJjYTidHsam4FCu?)BY51)8GY2eCe>VHjOLDY!i*K{nlZ?k-8$?Gxc)=H&nfEL^DH;DCzw*Kk|Xaz~Q*dZSNjABD+iu$Bn0E~D=f$6gCRvbhP2Coy2P`ctPMGEFBLBNzlTql!3-nI?_OaDJ<OO0Xh#gfNM4~NrAq<^XxtHlcJPm^y~u7ba+!z+-cscr`+L`0DZ_s=AB8pE0-g%-Kgz@)5Sqpo;uMwa}7Hk*|VEf`WxcUWMOVmRtNiRPwLW}zeqw<Z5J;yrcM5;-R%f?)}n?u^)Cld)Ts<Ku+SxTRHKM^_)GIBuDQZm)Tf=63F0a2G67Ce|-Pnl_Q{QBv}Bv*YHX-QHFy#Wh9<LXB}FA%l8!UM)f^_!t<=%DJPymf#Y8_7j3+b>IYpcl4$G3HiI+QWQQ*=@vEAa(kB7<4Trek5O{j!0hzRNo7F;K;INGG+j~&!x|imOP5fgREjBnimT-H9OtnuJk!1$2^f@{=6r=W6H*X_<2C8$VI&`5I`eV_dU1r1QL$Z7^gYiO6L;FvC!JJq1{^O&K->bN8oLeLaJ6)4Dlngkg8X=pOB=D^i)d^*Qgf4uED(H~X<D3>R(X;gmt|80e|kMVOsLyMB6O|~1vRT-gmXxWD@ZYXlVK^+{#S8y*#C^nX$B4`OC3XSg`TEr>lNqt{-IMLAQ(^FCxndQb*I{OP6&9B{JaoRP6Q+|_QFO6&A#M5p8Tv*hc;T+B1`Z%0}GSQz1sNWjfnE*+|nFN0;A6!+-*$+LZp-y!CZUJqaXm<@;C9p*BOcD38{nO4CxOU#Hx>R1fzyVu@Qq$JlJj<-`Jk4Y<2#1B5IF<bfsza+cDJMbe)Q~oT-p3cOUveP92wPxUJc-FazS0MI&QMU{qn~DZ;PD>FJ+BhvA{>O(j&a7HAI7krLRfM_^i;ppCHeFGheM*i#EZZshqD+o0X!(dGOFIumvV+jfj3h@3RBR^U5gi*Hry@vCG0j(R>TA$q672(CIcp7`qYf8X8drilhmY%I<Oq%|xe5>{cfa{HiQ>bYKB4|`5qYJ_a<adGnwTnS=9cAo&sFhL9`2smd1ile!qKyfP~INTr{+Z?rZYX|r*i8G$F{ea~wa$=A_OH5&UOr{fw4AJvNI>4bf8;P6{W&&Wh(&H%lg%R=WK!IIo>GO}NYrAsWwOYJR@KF^5f%xWcGVB`Vn#I6fvyTUqlHr-ydvG6n{~2HVFYIus*VZ2<c}(L|dz=lmuCb4p?*Umu>T{n|D^<cGUhlr9N{cF~m=Sb5Ea#(!Kod`8`YoQd^UKMJ&Xe0ac`a}TrO<jnH<>nWeuoP#QyIxI>60qpDtGRD7D4qkXh)CeR4rrryatv$0SGA!%h4)uj4$!prjXf0^RVgt*!Nw+TzVo-(>)a$RKz2teM8P~lojXqsscMqvhY^x7nG-+AL5u8U^I8NW4=7bzeX?^;GGb3WNTQxZj`ncG%gP7|C++<hs;HzZMsk$EEN(L=BA}kSR`+v$K#0__W~~#uLwR;Y~o%AcRZ-kAff4>FWBFZ$&Xm6uSWoxs(WsZXUH&)9-vdrBo4+zgw&(m6Npz>oAKye_QoXvH_RawRl>n6vJifo6IYXFZZ|1^^j^6O#zl*goBD$FKG$c0NJJ^@b)qyRjp+!}_7(9h&e(GYNP&9&Nwz?Ny*^hNWD221>3$`1<*fuRD<B^QF&6Oi8*8G%$0=9k)g2S%U{FT+ATH^q5U6D*-^4W4;=&UaQl$4y6`lTs`{{%c79C6YsK$g+)=IfULFY>q4y`pTy(#n-t%#d1SYZK?1%PJbLy*)mu5eHBb;d8$mjL;e&OvMixMZDiES*daE@Y;BL!f6nPTuQYWJk5;%iBkEZMARx&8p~&96m|O#%UdCj0(Zi?z?)jX&L=R2JF~};JrgYy^wB%5zDLT@%sh5u1Jq3`BUn;PIlETUe*ykuIZc_7{!{5K>+3pY`m#^UBO`DelL*FX6QKG#7=7(R%>aD0u9BLdQfgstpr1q;SCJbY`Do-{Jw$gQZD}|RzEn7VFe$&wf>07Fdu2ruTaN<3>YR;E1GJBbLjY`+@HG3{VU<&BWGiZO|Jp~Or0EKG^rhG6s=HY1&qG+|MUpUsYg(To))?<$!>DwKl+A@dB$1hHXP*l7dsqWG;izX@JW$aXpxVr-kd>S^nEr@z_9V0W5?*WIRfbu7hp(AX(RC`RtWK!0P)ia3yFX#pz=|ZVx7F%!D}PGMlpEt{zyr{dw=WY91LFm#3@YYRS2BQGH3`NYeEe?voL^17XBV|&d&{_$!*_cnbo+#tKi%ubU;6KNwE+ov-2e|FRQr>?Q!ZH-Cmt;bI6^$9r1K-AUc~($qaN|L;E^mFCErc2zUABG^9oJBFBm~I%v!YW!t2zI9U(h6DuwZ%as0;QCAD`aT4092QG0AI&l&i50pP_Fe$u})1q=`ST_sn+|9?HG4Uz_!T)N<FoHvit9$%AMUxhZu0^LW^XDFGXw0j+^4;>!4T@Tvk!oBvp#F_F02V-&zn#GWlb7({I!Q{OgNzgOnK4-mPuFugUT9MxYG)cq$Ntxf;IR(uYbZ$`d9*g@MpqL)>elQLL-nee8O#(>sOK*R&f2AI1eP@x-<Mfb8MdPL#!Pg`EZRHO_M7Zk)_<b_cefw$B(!KA+ZM;F(ZCi2mG?#H3Fng_2+u1(z3sZ8Gmu3YgtOC+hY5r3hGOzRz{;j(P>aB115h4}z}!(IgLE?%MWNC_-DCUwYBMU_U9NIgv0R39QZdatRy|NmgVWtuMJMlACSaVi2HH;cD9eWL`$y(20$@obN&XRASM@nIJl1_w)17iUy_p^eF*{R4>(%etKRvLg8jG#p$Wyg5@QRh$43o2j*`&Nqe?YGzVmd37Xzd*rJ@0bd&gzYOoS7)9Yw}xjZhvoA`NFm<l4SxhgmJ+~touW2woCqi4?3OW@(FEQdQC1O*dy+NrDYr~hX+r^v=tlxH<WjI$gpBFw8WYx#A0s`XO@K4M9)Hg(owHx=gZR=$*bTf7D(xu-Xm0&je(S?J92hL-qgU?(A>(11M_YrB~piC`YbJkBJp{dx$wcgS402?(`+{f-LdO2gZ^j>fC%{I9Fm0TphCf?qy!kw$pECSfWtywi|uy>KB)Bf7y*a23QroP{~5Uqp^Lry^s1-JTGAR1A;-4CDLG6ZTK~;(6;0O?hMdVPURIraMQ4sh$y8$OxIJNiU_HTrJZ3CY@eFukVPxgun`)X0x_6uTT(XaTL;UC?AM?<gRZ-J~$o#o350an-xt0m`2|fm|_Y%=#TsLgOs}y-x;w+o?CDuBt{QgBe$FB|l%Wgf@Ef4@37T_}g@Rl#L2^rK#aH7SPn?dt`OT>ydzjkw|4^G_vI61*y3%}`pHz7V?@a*C=67;`iit#4g%hrBg+$^a`unAsu2R8`NWZr}y*<Jc(=gh0+d~Hi0e-9zD>9JFlxG^XQpaw6uF98Hdk0Njv(7oD$M0t6f4^Yk%PO`>nXjzd*o#;3Z)Bk)K4UsUZh?_C)Jk>%K>>9`5rkG+_ei__lz2lH9iMs2^gMzRdXwdHJq49MwBb^zLJ7XZ&FD(Ydj$Ea5Oc569>~kTlq*warbEw6ziaS$@(+M3YlS@jN&u?Myg-*@AWY@D(3V@Ol{HJ3txL~DP-DfSJnMZsxKBwNy9K@t@$~-}u`p4ZGfwz8KSV{)I>5e)5kmr!4ON;2?A-lTRe!3-zq<cpWg4nBM#XZF=H_N!PC7*?Jc`+dVnbzKlLF^|CfuSIE{WM1m8a=I|2@wgPGN9BLLVHVecS{q)5BC%~K^=_8j1+8CB3l-3;MODZS9X7DiEeplVYOV*8A5w5Lzg-_gkoLigbz!Wm<MjxhOIZ3>b;14PuVi);T&C_;IyyC_9vl!gNbAETPFFfFtly|hXEU6`(sDI{htKg45UKsD&|EmEsc1#=VFmgC$Lzns}YgsY{9ZD`%v9p+-Nqz!XXeCeZ7fY{8oErkI6Q|+!tj%CD}Wod3f1z6I)ei5+&N34rM^P&C6tPRXwNkoI}apaY5MzJVkNbjB8_ru=MsU!P;?PIS!r%fkVM3TkZ5(1{Qu5l{WTBEN{Ek;uuL<e$@m^CJ&3XH_|i9$7*ks3<|FJoBMxMo|5sr5MH&Vg+#In2|_-vOh6dMvCZ+2G=8yAl~-nnKS2(s@)vfS{G;v>7qV+Zkn{`=b@fA<B7f>MhBagqLa+yf+cQJOo{sITbYKCVea3FVBa=y^N8GcrO``f(o#jZNY1J*XSrqi%l(&TIN=>^((+WX47B@27@F@q@rj2sFJ&Ny9K&#qr!$0tz79NnG%%JJmzUZks3Z(Jnz$RqA1pua^Vd@Idmt`XlFSK0&rM;WFf=!Wp$@DO23%=Y{z?_-4%n7-Sqs?o^3|nQMjgV3J>fu>{z|}F3Ln`H>fZeC0gjPm>?!kdxgy$J$J02_-G+qqQg1d@8#J?Mw`ckk7J#@wrEc=e{Ou(X9;_1nww>0!%0+5|1`eaLU?QzbH^bu%#r)t4!82Zd~Pza;!Brux|8uaBaBDX5{knBWtWv?H|b*>~7b)SxW#L3%-jEP3dKN#}>&B=!NK+?@<4q&1a6WpRf7c+B<FG8QOs;>|0gjj`rLS0{+Dfl0q2hnSr;3y265Gq9vx{r)ErVdIw2VmZJ_jKMYMyB{}lO*GL+w8P`3jc};zl=o9NfvL25d~XDF#xz@h)Pfz6HT+ppqdnrYv~v&u3E6#i{|To1sViH*i}^kzdo#+fsjg&#r^+{0sA$WLl{->@+Nr>BMasL0f$l|(L8;sn<?x!A~^|(_Bznx@i}YaSHX|%8G1Hw!!zpg?m_nolQcL<ZRzd1*qmH&4Oi!xcvOWd1ag;%99SoCkVrYtoJHuVSyoZhQ`}r_h@6^5Be6A{4?-3*Cgd*$Xehk6*afezqsm!2r#4zKP7Wpg*9mhI@sW3W{q~;`Zoxd>(phi&Kg;%8Af=t#V_d?d2;+12r+Ui-n@?tfP5W?H>6^_CFwCy-_o~qw1PupCn?nxUO0D&;E=qsFLl_a&b%iFPuvr8M03Jfj9KUxtq>YpZh9g%X!>Cn9^x)Ux5RWGdg$|TD1baS6BW2Aq9pwBsdO#TrWGN-}9-1n^jGQrkF0`R5@2g&}Yias)iE-&7;<rmUQp?et^rTf}Ih)4okw<$MQC29E>+t}j=tY5vQd>PWNUj$~EV892_9a7^$aq%KXgDifXA{I)D{cPANNW4`yB2=e&4r0ot)tYlsU1eP0`62y4;W^sOQ5Ft_Ipni96DR7oSe4aC(#{WlMn++qZYn=xPHRjH6WPY3K9Awvy0RJScN3WtUHW?`XPjP5-chS3!FF&%g09hBL*TgU67M0iK|X!I^b-Igfm<bhk}yG@Yh1EMvAZyP>_fXpk~I(1XBj!UPIoUCKch=T2DAO7t$ecw`C!>>9;JM!xaH}jvFEF0&Pk*qv4Y?kJ4SMw9FU^%C0>92p3U-YG%46jAeI2zgH<P2;fN;4)_1k^?@ld+BAyM^4p5+jdPr+z0`?pNotQ)%N2wP*J9deB^wmN4kDZO5O}x&W`Bvr^Z}YP5v+j-j}kMFsGw);Kp7sgc~X;9E5?euvkdmDa{QPS!1$ll34#g`(A0;lfjljnHa4zRTbZsSZJS}Tsmzm9;1I%gFeF||Bk+j`OTNCr?vn$dm5lE`)r9ZJX7&SKK1!hH`?>CPu;pyuk+DO!4lRTn5TW*Gt(({mM_(+>N&VuQ)O`FNl|V@@W>$cdW^rH;>OOQtb9Z8jx9I8L#>b*Valp$X?j&c=IWi^5S?If*wQitI{Vv~}{qHHL(VoB!x(K$19iwb9Y~n61PGZvbv2;>c*p`+h1YPv_$jrY?QmyuSCPO>Xr1ED^Pp>_q90U4Bs;&+Ce)-jfkOi&rEc0;+{aZE=r_q=q-riTQKsFQmYXx-go(;@}W~a!xoMPj}xJfZQV!cHuxRDn9N|kI6`{JsDWZMIk#EOl*K%GCMxqmNdl&s;9hz}GA1Uxrn5KliI@H~SUqV_8WWc+W5{&qkhuyx%<<Vf%53P4T}1c!L08KO6^cSXBz;M|}-X}4)d5?7)CDKMXcVB_=)q_i`iA_C{r_o~fibmyQIJiULI_LxlII=WDqkpdH4mv1?huryC6@byc6su;vO9JgK^&=_@<Ps@r&!?v!s1>Bwii7*S~N^_7ATnJ-!f5NcvDT%X(uF^&dNT%ZJZU@jTUVr~6pof5nNnP73*-tdfSDHKy3bdt0=%5w@)KC}xjb=M5+Jw2S;%V)&$W4wp7rd~#XIe~x*`?hDL#xX`eO#f1hDb>v1a+~mGNDAM5u=V4<=y^!6J?3sc9C$Q<cMUc&Tj{yBT<%x%5?gp5T0&JfCIFd+f3mnV%w9P1oRg?6U73loG3W}DYJT}bDKOpsI^tsuA>nSu&IGH@vfH|D%cjdMYkHSh_YobdGaK)3i&!12lPh?z<cPC`OvSQ5qC7ND>fo6sp@51A>4#jfOvuFaL_VdV9k)A2-bQsPFa=N8&0a3t4oB%wWQN|f5{LL<`+&dBn823?{a67_5`fjKoBXQ*5b^;dqDoN+Y@!fFsb~@KhITR>nxYQKA$n2wxhD81-eP}5!<us$k2yONxTTp$IwFu!leQ3(}{U5Xug<rnz1Qt-Ff^HL<)dof~Lt=R0TQ$Jq<>J*Zb9Ak5-TJhc2}la_SpRI>VyxZ|0fx95CYUgix<QYmo)EIm`fkyXgYui?L&9Bf}~aw)=qMC6SOSxKIMTuv>YoBGnV%#o|3ktuK6Lq>Dh@S~Dsc8X>r?y~85p5;$wKt(b<s_h|!BfBmk0=Y)>;*|}P26O6V`8<h)nk!M*$!Mas*)!tDX{)y<~|1uOG)Z9G$cNl|`{xcLe%<Hz%B*X@1EQym2{^$Zs^Xe8kUh(Sx^i{Eg%!@gZi%35qu*s$XY!Ix0)mH}_X=q>A8$P>b2Ps_8?uE7+BM+=KQ0bf>rA>R`S~4ZG?@dgKhZtf$N56b*DOJ)J9%V7lm$VESF&g=@D6zo!b|v_%=6O~Stb1e5lPgN9f?$e)KAawDF!DznGxF4R7rU<6p3nhagv@F*X8{0vi0K&OBANG6RhDff!;;Ba<aA6mg?1I;)$_@;>uF5XLrs#$-!F(9xX{&4?H|gz{c%EK4N5l;Kb5S5mH|L-v4@JJz2}<CYeI{z`L8Sy?cfPJ`d1NmzUraWI{wYt2JJOWHwS^R<G4z=j$8u!)bE;mSaxqT23(o-pU9A!SQH*QK=)va-YBNzmd3?bDOW5(XoU+kkmW=*aIE0+Lqea~?y<zU-d6)yG#%{>uj%REDtzEW@ekdgTt%KV4nb*By)?{!U=4G~pwO&WVQ#JdA(y&+;xno_tQsU-46xmVAgyo$?g(MTX093H_n!IOG#H`Dys7ph>%lVcbS&QSmcT008}5x}h-6w`B5c12?v~%KNk38I)?`uSr=;$aXH_&2Xh$QEA~6|d32*che>A3_bt&rs)2K!2p8sjHq!)ioEWsY`bqyI3jRe%}dVu|&86N(;KZOu5`P@}Z!G`(h+Uoteev$lA1x7&b*@BV|9`-?opRUMb*IJO0pM0U#0i#2f0CFdwk;RhgA)7i6tTukRb=Z_%*IGUm;>~^ImqZJ4Etyf-0@(gz=*4Z4-Q8lvLe@{FODjVh$>c7`k0L|C->|k=F0lTY3VI=K)Zu0g<WmN8QHBie*aXW3^Tj49_eI>q@<8mD#@ni=pT&gRH3<ei?G4-v4}vXd!eqIS+Wk){yHVvF6+KruKrnc9?n0Ijl<yYLRWH;=!vHegSTX|=d@t%WK0$^w=9ne|I>SLYT4$Vv6jOQ#`6e$<ClL9BMevsuRz_sQ-QG?SQ_lVnKJwQVZQ_JMZ>1H^+4RAb9>}goeld`#0}eGBT)+g$?JGcw-A00zUhpmC?4iTdp1R2XC9I%orB4%4=Jx#e`<np}Fr$vv&mx0}D;2J}rFz5^LA$ra8Q!_k*z5SIX?oDo*hgeu1ZEv&Pq?NUhRzb#98-LAn=-`w=?u_thCtd%?)?b`g!BHd<df&I>cRbymoF!d58}D?>I2eajDXVF$Oo~w^gjKLQ1Ig=v_srO6@?Mm(1W0$DwXZ^eULe+hAn&vRE9MA)%h1i@Dah8m_!iybJd7M12TGT%(F-{P;%XWZ$!22@@00xTFX{ySdAZ_6ac*oyZ6uD`q2^>wDa!GB@{6nkkJE083qM3Bj5=}lKQx=vGWCDKThxmZv1C*o0EixVqblK8xKX`B9~(-q2n?E^!EZn07(B*DTMIj4)^CXXkoikI9GtR?Sk__k_A@>lpIZ3cT+-Xd%DCawonk5`l@h8LC8y#xR46K<w9CH@Yz@Dg}T9@DbiBmZ_);gQV@^O8ofF($0R<=QjlVrVt#`KRLWl~G&Wd#ZqqT(pCnT7FSlBiAxHdoNRMQX92JJHJJ6fW*n@Za{s~UPjh!CeJh{M#WFd>xkMvxJd>DL%OrAZ3iq8dkpRfnr<^hW?nTCUpC<7pW`L;Gal&W$-rwC)!E}uX$ka%y1KwW$jB@%*5>Gz^cD5!h7ynvT3=Rft0o5bczDYYC>4>~G$xX#sf#|=eUh$nDc0wn&QD@!Nht#$$9j30UZvh8DFb7$#vM_-Zma^ln581}c7NlTun=YnDfYylk>l2W*Z-R<HNg0o5;c>Cz9QeM<{O(M;yfP5l~`zE_hjzEWCJ`%>TLK>QXM3>3mp%%uz!YB=m>3>EoSVZ|r+QSmNk=||Jc8ZXkmGX-;;N~=52Ov~692!rSo9e63J(ZLEdJ7l8KPNuVfsz^>=S%4jCp=gglBN%Z<$uJ#x{8AAgnhYFFyj<w-6`4ve0lwn%TD~Xx0$eAqquW|5`5=GB;#Qo<#q)(3Gn<9jZ$|_vd=5oa|;IuXfGh)EmI|$j_*_-(gODP0}j6PdPBfLyY2KOz?V9l6c>HCASDux{YUTFp3Z+WjRiH1voc_9upF-^OQX&VujC7qz_-9aB*aU34T)!5IksK`@zW+`oF5ivqK1UMRr<0o!F1BP^(N%tfvMN>0z@5}k6gAXQLw4QZrU+|AP5g@K%$FyXqLr7L1^;qu3dXF(gLEo5D50hkX#TB$Y-!Ea$Aze&)qY-Y&jBI<2cY$G?HI3CFVaJc^kn@<0`DTvYvx#cD<4Kh0c?j+J7JilN?Gh)|?h*LTKQ&bs;&{3;?0@E#29G5>%R??uU|NJ<qn|abK;IWoT_#i<Wr7##u5MmZzMN;*I&s*n`xH?qo(!#uRlX*Ef|}0Nf*DHPE<0WVxrVQ6cZmG<P3?Rkpj-qiAJ3llD$v{_6b>22=;_5%bwJuhzfAml(ox0}0PrVfCbukQcjr&VYt6+Xe<2@SH6l(x0SSPisD-p9n~ioY~LC<%z2RMk5XWFDJj4nBSjMNXLVOvcS+69pd5$eltX=nA-XPQ~FU>hNNtR$r~H}#p{%1nj8L#KNRoM^vzea#FQ`TATm=E2nb%FhJ9L=VT&39@%_rgE2-ps_X_%N-LNm}Zb672u{#@eLZ+G_GG3^s{;{IC5^IzHE<kvea=Mu4sFnoS5`y;+v#TT^r8a&}u})@@>h|`cwq0Kh8DQJN*LjLRxBAcpOoRwH>#xD(Ut3`etJlCRvG&Hhyy%ar@EwbxmIy@5>*}iq^XW|Ka<mii@Z1freH1?oaihX@gtvexz;`fvXj@9z3Pm9Rz6`q2!?;ssI+?2ym8Ke1)X?p2)+oR{9t*b6tUgi^grI<6TlmZb%=&5q{$H1#;jR6LKQSV-AX-o@QyXeu>SINoRNs>=-|v3v*ot`nflwW!2-CtfH?0CuXx$Di=~x&RQnA{DTgoNmi77ab$DQ>UMUyv9GtPY+sTHMiKgmrHYTQ4uJeI&L7O;tSZV)RlvAv8>C$gb19`;`p0OZa<{uY8|86l}fU1;G>VvxC*{A62^p+k$)h`m-bTL;{lP7hBfPKH306oI=D<7cK!u$Tm4L})3g*khJp>(<IlWtV_A$M?@$-IQK$L^A@0NFhZ_=c=H<ipv4VZ&G=AD`5jeJ4;Hn5bWi$6T2T9|8v=8siGF1wwC$GAEwAV$sxtLH?sH2;CwjLDn9w)8<i>qfAC7yh0Hn^YC`@tF_;*fJ)@1=3e)ydG1^X#{~!e|liSgaRscB8^3E~K4C*cumAuxkZ}`AAqVODVY&qtdLV)y?P9l+aniciS@`;!{mg_m21`M3MDv$!y9Rv#bNG(S2PKMM0@QSbT#A?2l5VBKLx!%LKEig9htS}?SAmfp1V0|SR4I5((oksB)&VuCT!10k%$|Pk<vU_LS%jJIJu=vg}(8vPA0<Qv;Mdvg>yh*cFO!M_a#*RGZVjt6TGJGoA*^X)e?MEri0-g_{(8t5Az=8@oKl;N{O$!wiZJ<{*r#Z1XsVX*k%&L0uxkzBK93K^Pb}rTBa=FZjv5}x$=pewwh2&GwKq(AM{PeUu_TKPp$*8|>&=AS&XO5-^)|vDjUyw@Ds$%h&(*jkI!GV2LDog;Ox&WFWlLq4PPy=X>rvipqsF)K#c(9X71qlV8jj>i;ICl4A&b??Pg+NUTlQ|tY=A?082g=A}QY5dzmq@n(|F$>?=aZJr0NXMOgqTpkcjW#3By9WUD$ucAz(Zhw2PojXGbbktz?gsx{NYj(ruJ_E%K#0uw+uY+0yw}&Q+e+Yj39%IYXxw?wGq=qM1!9&#RFV`*(Yi%Okwhg>|CPkKm;Htaz)^Nsl8Mnr*EPOI^vKVXn=&f6#;~}3jzU57+{!899W8ysJZJdw2o8#ZUIoSLBm44u6X7umC2+0ZUwN?Dv~#$NSvfXi4r2Z7@>lRhChLTm^ezCWdBAjlX6|c3=)>WY~=i(gYijz$J~<NU3(IP{yiN`kN|oo{rzjtvSWW*JBF_NF}KzlbQX}t#g5=NDIxcI`{?o8zd2vH$cPd$!*}j>{i1CA-dVmTT{eU;b3l1^@BexCbFCx4$8fgT&Oz7Y^awvX|C_L-lkYh4dw;F<eCVznKiP3Q_gZtVH5j`age<vrbji;zzB9MjZD~uB->&_=mmay>^LEjl!{&C6ncqVU?jNK4<_#l^-}Xfr-#=#<A;*nHz6C~(2)iM>{EzLUbT8Xod?};jes=yS-HY5(E@f%2UwklXB-tt^qGhN8U@+K#W-K(DfxpzKY@cMmDoAY7fgiRP)6#aS)2q_aI_C2O%Se-I(_}oK`qnf>a5x;Ts_7tM(!~$c#1{8P<E0!S7l1hmg*ejjy6gAYe^Mfw?8Jizl7--4f`SMQvWU@Z40+@lL)ZA7^Y~iAhB1PVzd_mG-ir=486SSPjL@Gqgs}fPMnw3JF5!!iJG$(D@wtrbu{8+Y{kP}u+1rclWpl{x|FvxHC3GI8yNmE8Kj$1JbWlQX?m3q2-h=I}A4cgqHf*5FblGfvs0EN_CrrY<%H{+Dbrj1uQ^P_9)|nYt2a|YaY%Ik=#7<No9!L_DG^CW6gwXtum>`s~NMgeuM1yee;KnI|XGhZ-G#a3c^1&=18_{8d7X%4~c)4m6uFN-oPb=573fE|M1Y0}gk1yBTYnQG)N31RE*D#MtWqk!Lg;mw`XQa{znHvqv?#4-kgKR>=LZD#6PVgYB;LUw=f8E@y?>Bb`5<DhIFfrO)ilV5cJSHajWGQTuY^u)g)EQC>&d2P=n6x7T3m2Fllr)k%r8(#B1#Rb!VOoJQT}ndVt(l>?=>CDbEy%&K%<U0rf;!*$K%?`&CLi5}X47gSVT2;?)7XB~_+F|v*CIBwa*Y8+IhWU}g;i5V|K!eddiWt5%i27%x!#CYZ^PFum!NxFGltnBOnhgFrjR8HK@5>dq${!esZe)`Y;F#Ljg&rjZhcz5Cth<C)r17pO4F;L1B1GWZKW_9h=qlPgwX-rIz{wr<67g$4MvukAA;>FMSTDP5|Ye4Mam}m3gzW%Fsn!=6o#Nkr+90w-8m?E8DuAMnRk=zEHPbl!?>`aN#3Mo6q$Xc{kF+#*J?YL2}&U%iq!y$taNp>ns6jzJZH5*q+vr<P4$=_Ga|yo#K=O0#~kg&MTK7YXH}Z!9DR6PRH#LTMTW%1Mb%(Vz&<38%ttR?I*>S!a6my-r7B}b9@0yP3dC<a(gYkeffT8;N@3V8#;&v@(8oi^yae9Xesd1a4zuDv<`L1qGVwD>>Yin|?iqHTjcBF3u|YCBK^P;^#=F&v(Mmg;Rm*ZV^X;XZplW`!P5RE-1~JPLbuw7ndNnq8GPt_6pk7J0dEQVGIvG}4)zH3nA0#Zg>+Z1%q!eh<2BN^MjjhtRW@g_<jxDj3K6)iM8&>w2n1o~0F2{UL!ZHpE!~=+kxt@t5+L)QkB(wAa%?FopnMg!29Wc=7W3(9;erPS#YPXDWkNt&wLm!j7>8YE?)o7@nc-iejBJ%=84D#CH0pcG~U0<u?S(+aSDKxRg7J5~devC+ma8s~_C0RhR7HpspVR#g}%mzhyK&#s>G$_<p)nZ6P6`)FVdF0Z7U2thMm^m>SIJ}eOYoo43p9|yaz{pHpcTLWcBz?}}*CK}Ges(~AsiIZyOZN4=d9=J`^Xu62WAPce47c^IImna|zbSG~gKK|E`K6m;KbzfbK0b49*h~&pk@bO87sh@dS4Rfp<FLi|9xzrlP}!7CD(j0W0rBYX#RY^BLq-Gz#bXtu35ZsX;Lq_sMc+qfR=@N$D^|`gEStL?SSB%?(AMNX=eSh9Uwg*Rxu~db>&F$&p!+gh=)Uz`l-@P}c0oLg!Q49OI2;V-xxHb>f77!V4vcfl6DI1f{lxj>oEXn!9J<);rMHc*EjN06Ct)wU+1uAfGPGS;<+e)A_cJEJ)o5gEoLlH?xk9mhY7I#r=FjFi9Ea%trCIuILbO(wG6SQ&eqq72hUhq9=nrD;_`-!^U|?WOS=IUz*ERY1e3&8DeCXy(Xwc|>^rz-hX|)yPJq%M0@8p=A>G?jyEJ&4da3&0lmub!=^O?ynm#ERr&`unCV;FJgAs&Q8v&es8Bp>Cg=6p&O4Ha*l%<w~@A{H4q7>d%0!XogXx<TzOcdKPynu}JcT^o7`IfO#1y1X4rCc}THgS9%yhQ$%RHXbs(VGa-rz*Gs-oFwh501s|XYC+XjD~fgcW&7gZG%W^?m*rzOJ=3#Pj52ho03?8c2!?S?2D&v5J6&HMO#dooDGD<?7}!n*j9MTp<F^+ed@>%F##mk2LUb>eD<nxgwUrxTjB>w4xAD!1O)5cSmvX9;fm-ULKg=PJDNPql7ho6WH7`3a@OW_MXf>(}Mjo+lpfX}FC3RcD@FXTpAdpqvR1kjI9F%6qrefDkZ-6kikXP?^X^d4i*^5<|9Q2B~ma1v)ss*Y6OA;XF1fw<?uU)`kSqua5++@6twrO21jtavPm?~0T4G~==)*Xm-I_7A0sON$l*|c;h*kC<-(ojnjDzr&5xgNA+sxaY!Q;?Bh6KLh5C-I>SH#wE&9TO8&SUOQ&bANd5Q3{0-NOTUCe#AT+PK9wi6Qpz57-?mhQ_`ra&4$954k8MU4d<GiPsK-kHDq+v!P?C0TG2EWqu2@x!m<f0!>|iyV{SlzO)HHMa~r8MW?#FB`FLQFW(BECpeTw1%&ug)Tmn<6yc{YCslT<kdp7|SVMfYsaW1Z^b;N`Ik&E4X-T_hQG%~W(1L^C51d={|S1mt;Y)|nmm+z@Oo|pfv+~Q-XuO&p7g$`IGl%X-`S;rpxa>##dta_1{ArF3)?Pck1h#TvV?tQ~r_WlLpq7^|vRy8%O#z!c+jyOcZ!ZWn(m<pqT(U>93>a~?g=v9KaOFf9~&uUGM#gCF>l2;n-hJL4|(jn!@A~X$3`MLIk$99KgcHfTBTl|Nwn`E6Phg#Z4AbwDiylrt_I>uqwuBvmGJ$1Wb0{|*Ej6629EF=H?q_sb1hPs<H99aWtX8fQLEvNdts@$43#<-&ou4bqNd1|E*00000gFpZn93&bE<k4s_7G`lIC?6E!2h+)oL<*yYs5C@X5X^84Bhnz^01yyhq)7no<FFm){Js!9;ww=1$_$LzXHABT10pr;59*(W0r7+vtqsoe(xT&EHAbcQ#Dz}dpBx`83t4cLFk*B?hy~wyiuf?96ubSK<^DcClSLDSt&E%?$INlMdeSSYHL6QusEGluL|-kw7&wh+hpjIb(N`D*k56#+$asj1E3ZO?_59km0hl7Jy)M+7@^uB`5-YIxirV!>Ot{W^C31rMZLVV};0^QB*OZMGpQtZMMHG<7i8+V72C-9!#ZoEg;Xpz$Rk)m+T()D*alMhO?)QR)MCeI4#gHOYCm!ToJaQ^hiy%4LUAgX6I>G`heN<h5+SsZNW-gdG;(l;!6J#eH)d7KvH3gpnfsN_zN%VgLxg+ZaXZQF)$xEy<OoEB-nb}B57Z>9Mv)fSkyK@s1m;pr~!1KN+EJnPS#Rm*QNG2fQR;_VhZGEt-1B^w<PEL8e&ZmHWo1x+(JLB<FmSm!2jN7d!;DGQqE0&#<YS2tJFZ3YKdevo9E8cVGBt(?2-`GHVO&F%EavfAIv4w1vNs{Wpf_bxSMvZx7MaNGnAM0$t?I4bxVCuOw=;wrT2J^oVl5up(n_i}~?E;&REFV;W<cU_q2^(k$JKhL}&ivJXTH#YjM_%F$p|0|4hwvfHxOM-?0Ec1_Z(#5sgn-)xkuFR}L>v{2C`<RGd-hO(aPs&@ca7-68vv*Pv1kE-A^&2j$lZ@-dhd&~x1uJPKL-PZA)ya{N9qcqBNU0ZAX{~}Txz%^Z6QJl(r?CrDXXhY%{<a}-}_3u^zl}tf^>pDive778f{_Kqc*f`g|2n~gFD_Yuz7^LK4aI+fw0<dxDWYpV6kk4RolM3m4F9AfwB;H|3dl9yka0uY_hag_tt@1)LU#7tqfuw)RXWky~kt1%IowJn}3KUq{fKrH2FAnvvZ4&1)>VE7#R_Sq&3fTO!d(n&AF&bcPB**FM+W9vM4@-Uq8swnvL<{u%(sS((RI9x{opMS!f@30tM%Q8ITL!gI4)CiZ>|N5H~t~V6i~UbC^-@)QjxQb<`_YHCBkq7U73m^JXSA-h0Jr&TpD<!}>nLH+Ls1(|pSj(7K$flXt=&LeJNWr8tV9H46C4Zw>?Ze17wwP<>wKy#KtU$O>UNOII6~ocJh8to$OHrcwcKs7aBLYI!J?QsxA0`e)E4OsxBK^1@o_FOX{bLE;dzcd#OydoDr;bYcH$*!jgKbH$^plVT~#%Kzeltbhj?c+ofb<^rs7FAA?k7Z|U9lO@hX1ZguprqK1ITb0qf)IcXvBRHnc<5sM$Nq(xOZOmYQ5Z)keqC2dC1qH^)=usl)F~ZH*^@D+9I693%yg%V=l|nk6>QwE8W7B)}L>KlK*9PIC)<=kh!7~iNe@gq6Y4pap)P4OmrU;l))}DotShXM{H<8>9>oIN?hGl5H4+-HCtc)aFB?20Q7s^;qL3x6iFl#(+f~RY*Wr`LzwMw$qSi3uUbwi(LLdqKHuj#(1eZi(a{;YGov>?;f9gbF6Sh4R<y)NMW-9vuBdOP#Fv>#U@13DKx)SYo6Uw#8NbUl-AAQg2z^HmN`4LegORJLqU%XHNt)*?td8ly&2fP9UAdA+$I^$xh!D4ED*Zz;xycG03;5qRvIW3pIPfReN()<-K*IP4v>Ew@5fSZ*8vm7xD?EI181r9--+_o6E`%iPH>7jjy1@IN7nx-RJYvE}^mlHRgoXpI7&IDl42bh{XZcX_NpEoQTK>{>hchXqJSuE!pz%~*Kv)8>=Q;^H_<kVP_`_;G~7s5F|`y7VeXATRURS^VBIYF}&yqWncE{3odDUq!zP(UZO4#Nhq6<1kP`XCEEUR7yZ7{7Q=3W2x{n-2&6^4I@P%Gd<U|)t=8v3Ix9*^6ODmNp+jq;5N>G;s&d;R?Fs_k<2e(oK?DTp0-i$=k^wq8TRWN04wZuDqmwKm-~382C}zdEk@2E2Q|CVgNJ`@ER{ymMJ>+W+IH6#6wRgdGHh{-X@-|;St2P2rDYXPE1iC{V@98_NVWjuD4vJS9;#IllMo0SW{+y_*2EB|8soy*9DIg!Q%)83MZk)MPcb8%eSIY?{!6byn0BrdPHu*_c&+@h-MtRjwiiB6CF(vTX!hw%Gf1L{j<r&dF($A^FnG@31p+Ds#&QK0;&5KfcsWs1V2w5|$1f&{AOL2UjltFI;Gn8y?p$7n@fyB@XKuRVpy|Xq*_`&5*=nI*d4!5-qvut!z^5lmuTIG~SF|M(MgtafqLd`(vNj1jGo)B^2gN9|-weOz%iy5AIiUce7z>`iGFQmu9iZ7<d_|($7~EWP6{4pnAr&`go89$4hm^ZZ)VEn*+Dto_0;006R`%C#RRkNHYuzoYam0lzi5=^t9GC5`S|)fd3St=hGmD4YaWUcKfKCX1*=hw{sxS->aky1QD?_pBSG=PQ^b5@fx=}}56gBF(?0wjCNjtRvszmO1V7xz!o%J@0eaoL6cZf2qt+C?&>qY`~8}o{yitLJjj?kZ`h9xS*QhPeLqWH$GZgn3G8hjd{m#RW{>|TR3iU`@fK2lEwR6*Y-aMt_XT&Saov$)I@M+$AWFeU~c+`$B>7@v)Y&ggdl!<92+UqOmafNlwr*dzSJiX!G;)p&C8zi^os{73&nOG7Jk70YmFXtjiT+mINK;e~<`i-i={>RR3@A8r&Q(2uVSIC-kkc>MIg3`&SYEO{9q=AO67Dq|+re9eTb$)+3`uSA=Vj&lZFknUe7vaT&*GC;2@;dszAQa$*WX#PppYIRY`+ZYnY;?2xaKzMa6MJUFYkA?5y=a0}iGbtkt?ZSEH=z1#RThI&ZC?ZM5n_dE42?JWW?EU#~T}MBvs(`?o;!<qj!mmfjxk^TCr8~r3X=fZJ?Np@2fszpsX0ez}ETpde3Z@nbKrPbV*yCa`SS5Ss2dy5rDNkiej6NUN1%*v0u@hj_XPa1D@`Y?Mra5rX2<J8Zh*las0xSA9L*x3*75UENE1v!CdrH}o0ovAmb)kZ90$HRw2Nod<+r+HABbNGr(m^cUeFJY~sE)rOo+i7r7&7Bg16Q39#UTKU4TWrZDQ`&Wac>^ZICR;DH~S`0<eXR9%HMK~=kkn?YVzFqP{2fp<X@T33x5QwNvW`@HEpGaKpVSa>oLYj>V-5>%SB9F;ANA{fyGh=%9*tfyi+%|rEFQaiwZ(eAzyXS$7-vfP)=YHR<UVQUmxpBWDgeChbDvh2zAS+8I4doG1XAW*;;M1fvd4Kl-Eav50`rP@uWUOp+3WR*@w<*)A7t?-?-JxwY!5{@8~v5zRNuS`T?f&?F_CD#YXAD;%W_A4mv2|`e>18;6f`0*Joes?+XRu`WPRDgNPVBKIkC5E2uEYOE>cvN}H<~#O3OUr+B$7N_Q@9HYuQ=1rU>_c${nclH{0C<Yqwh$bsmJ7^`v^BK9q<3pHqN4OI>qMGc*6;=h%8)DvX+)V_$n+%hd`Bn5I<S0pL^_eh3GAyyhnD|?X@&Rgcj1%It}Fvc-GX&t=?R$G{ZS?X|A#B*VY;N84Nm)bUo-SLmJ75q{t5BL$hWC_rjZ+4A46q;v4cDCp})!Ar74@nd!9-OR=l|*?_s$clPz5Ts}P<7d0c`m`csO0dJcmReRwpf6o7BEKat>bUk9Y6%^QDBHx^#9Y9hLCJY^+iO%LED<VWug0?vzx(|*PWBD1j;1e2iN%Q&B8@}*TF)&48~Y#*9#SxcsY|Z4^=feg0QUxzz4~p!^@Mm<htQk#gg42Kw>1>%&a@fxuI@UVg+&VO`4y<#|pZ=jKRP|Qp%oY2^-K;4XThNex`<fSt&xHcg96v=rMvLjiYzL4fo{7Z?N8&e6Yvn?=}Odxlq=QIllH83<UF@0iTr`h;>NFsnFKUDDcS2{;Rv@6`jGxcZ}@2t2|&%q2L#iOM4+^QhE|bt9f<eLHR9usUz7aIQzXvTfyQUL6Hea*4BzOh@YS{{N2#U>aJl$ptVwN^i`SypEAL<Y&qN}$`fl1W9jQ#b8b<4#ufJ9*bzu_1sSW@_m)U3&297KP~l+wQF1)g1>9V2wV)<P$K!K#eUQi%3#(?SDkr=rL8KdRB{qN8%DB5?Z*03+gK~4%%3u408l47v7n8}eR~n){WvK`v?BVPwUW9PqIPFe3ztCb9UbeOQNI#@_a`$1eB`}d=8o#6;H8Rtxspk*7#G?T3yV*H!_M|gvO`(Hch#~b>rv4q{n5`ED8&!jzMhL2?HtweKY1e;j-wK{sdF7%Rx+QAp?LovTNw16HXpCl<Bq%{i{+4LMd#A!^7-u-XV}gK0>`Mw1v+-BAP7(8ABSg<RTDojOg-Lbe4ouM%HfVv>(E31Ec7(K{aB8h)Z^4f0#>$Ac-`K5Cc86_OLaEi)SIY0*j;e9bX>N2&vorveSx1Qcn7tqiUZydJ6M`&oFDvxd(*{86sTeIr<I%)4lH14oJLA1e^6;Yw0p2wGrLn+HuSuJzmf(W7<%BtKx#?TG!shznN*MLQJrff<VQVT<Vi)$~VZuD=W^7l<X+`lAP)VZ>Yvef=gfJjG$q}HPAf)ia)ml#(ZD$6!ASwHatz__R8Y?qGWUt$b!-ZN0RY^3{{Ruf+VNYNFu)CW@QDFY>l*aMA)A24bD4b&>?YuJ=)UQf!<~0#C9|DlHdS^~BXme@Aj9Ik)w~CElBB1bQ40C9Z3P=j<3m5?dB~|bT{U6epH0?DLbaq6K;?c}413nt<%evFoLaX$HYsB&tzeq^v3RFSS!Mi*kTYOh2zVLhj>L#?8!srx^C6~-ug7&>qCrrK{s=@ZD(V)kX^As5klvsSw!}AkN;H!t(wUNiHhPWgB_PmZZUwMKZoa(1*wxQ=W?;$sV8Dq%F9ghNi8k5UXhINZVga-S=>JqU!!+g32Fn~6owbsG=J|%(PE7i6*&49_#J%L>Ewjj2q=6{IP84#1J<f;w?y_~yxHe8C(RvSJ#ff@>dzf#wegDulE0OsWw?{fy*cWzgn?}QdC1P9(%j-mo-!o^&#?r^IH1|V=}wUCXFyqmgW3-Ja(yBuc`MPRuZWPOX1tY%(rC;)ju@G=!Q+tFzU2-gwAeN=;6e*Ue`&Y7*YtQ-7k;$77eJqYNRtRoEtL}`nCbO^wOEi?hOl-n-AztEKMap93z0+IzcDT6mY&DIc)i|=u|)dv(g5=nmr>mk@f@PGlK_bKhP5mvIl3o?sHqCga%1@<Eo|8JOg%G??uK``}zAbz0(fIyCEyh8s8E?g2|^PLY>`ky3)i>{HbWcH*^eJDy30{vXgvC?JYjIDGRPB*F&N6NqbFFE}Z>PtsfvLBVyl(TJ!fG2SFFAs4BH|kW^_p$6Q<qM)qJ69LthQEHX??2wCr`p4_rD*62ZnTJ){`gt=C{}Pm-;?RdbfT?90fT8Grn_~=IP1#Gz3DLo2Hd&lr4sERrOQhhdBc@sC*0(rY*W#+h>RRVKfIlL)?E`t{=^O_BTu+`CaR8w%|74NWzOg@J#<J`QGG-fX<;76>SM>Os`-+vEC{U3b0|h9hcsJnPPGpg;ccDEpd;}&wNiBG(pICO7&$vo{HIsi#Y#3Wz42ISILq36#I%P?l0+{^<+Zw9Hdz<@g~mpED{Ms^zuQADPUpzGn9W$$^a`u&D&OU`w(mCnoWvH0l&PM!7&RONY*!&)gl1#Ettd-)R7plmSLj9>e_$MHjf+Dg8|e8f%o_!qV;AX3k+q9dJuvS}rpi3x<NjkGb)nuP`@aMw40K8viuC5*)~vX-s~uAQOnYDmGBw@#)-@$#zp~-}vHRehj~4-{`2szY?O*8y{SOQfl)G+BmO_u`8wK;LKPRt)3%~IPe<i5Z5|cZ85A_Mkn))**l>Hih_eJtRs@h{o_#Hxi1kKqjpJFw4bl;9%J#o8OR^kopoMA6EB{q&nl5t*X)AaDt|7+)6vq6qVUc6LVPP+Enb7g|JajU(8-w;iGHA{JY(AOQDApBdi5`xZy$1i0MM*<@>Qll0FVR1wD3XZ5lVB*Js^1cdJ+?S7>;_gem<Dwex6tIR1xIXwdTVG?$Q*SY-CS!hmX8-_O%3AXE=P%&<1mLHgryjZdD9Ob6x_ev!AbnL4AS6>1wOf!Ve8#%eMiJpV1bKK9puD+5EIv>Lc*du|{<*9NNvk$96-s9wqZ5=6#P{2z8&}dJ0W)i$bEDJ+DMMw5bcsQQ0j2n<Q5|uso(yQ(45JHh$RzmkIkuhZ8lDlIITW`Q23LEQ*5jjs62Pl)bANr3-`WFu9jd$O!#IBzGo5OU8=D0aGySg99%)i9qg*O4t%EtFm#Ftokt^-HVABSMKYCL|L&8?p7&QN40KVZlHqdRRM0@NVCtHYF=7I*6o&ATsVXtkn)@;aKJ45dcR>%^U8Oah@QfW%4!IfFhkaqaV0<Q*8z!`fRt_<lBhZNrTvu+%(e1)7`TxGtgS|A^=y0=PlsRc%bW5%O>PiS5vCSixicjCtr>*P>UsT;v(p`+QFv10%4_v9S<|CA!CKkTu*fMch-1LHXU5-P3gM2_;q321$jAPyG1pK0o(0}dWsWk!^3b0s(i#<x6O8(I`{lW|?__h@xyGq!z61~klH-@mUi#Fj6C;@QXF<QJf@Z>`Cug-y8`P)U<qgC><~BsUf<92d&1ZDSmyHH<AiP7FuB$Eq#fzu(4NQsr4JmcNR4<i@|sAW=wEX;S6B*fciEtwWVFc^|OJF7u7R-l#|O&2J9P!6KSDk{ZR>uj<gc@OVY;3opobSJ?0pbS2Ka3Fpkdyp$-9$E~aMB=XY#p}C&iWXN1c+MG5WJwX%z8Nk6Ogp)n;jtbx_B}SVi818~YupUbAb6q~q3Q$by!anm7kgZ&Hn}Y!hDH*>JL5fl$)s(=(I)O3{wmmYh^~sf@wUqO)zA9p5V}xY-$QSEpm&f)ih(e&%$r!I&!ieZro&c2^*?=EXCozetX!zguKg(K(jnzkI34pMLH7?OlLaDun7mMh!4&cIt14oq>m8tMPjU-;AQ2uq}x(L-#W~vl_p<4m+T3(48A|WW^Arw--$KYBXJWp!Z2R?Y~n89iC(2J<(1It9_x2)%U=*}mgMu|y0K+zV7>%T_WWg!5RNA55Lo?ss)JA=v4-yLDL4-(JCUZyUYPVmFR-i(k}!bC&(yAJXbGg?x2y@(XPCycyesN5A4m8RJd$<@l>qXeL}jKo(Z4|D~kU@o2-sZ4*>l<6v8GF>ZLS;G_R!GQFKmoFAS3oAm?<;T4xcA-9}?9DSA^paTlyDPvO2{^Yp0mmN(M5g$0!J<o$*qDEaqN>V(pcB+-Jo51}39ZCN5+5#=5z@xzuTFpW=w;}o>?C<K2f&#u^TpEyc+hLI_s*D{J>bL?X7X2<;mu(E>Z*~HoY`+g+r_cOD+icDyX=|$EH^bbXOspHB&&AY@aM?{PdVbNf#fYNGx!VTm7`@4#sVD5Sef649N2&$k2|tN3)U<|tQ4$&A5TrppbDr)wqvQq5h16{db_|w$(}Peno#;btr8Qcwmdi!OHla+I1zX-#Bx7n_&;bKr;O7|MSCkn2`qw3UN19m{PVs-8kw#hcQN(_@KA~OplWJANpgt6E$a;X30S0A*ddQW6JemOoHn{mj<jJU6D1C30AR&2I{B1Gku_xEDO7ZB`&zE;)f6Yc2^u}A#+i(0!U4bG+EUi~)hHSXo|fRKA|<`6m1rVS+_#{k*2xfzY~WoQ7-ps1cJApT9!yjA009RdqoRq)W~nl;N={%wY=W@k^_)g47ZpM)LA)y*)EgGwrxO0}*hfNpV@jigw0>$D=XiZVM))~^Po)4?X4sXkBk^i_O0KF9Stpa>arL85KlHGh_6YPF`&ew}3*0q{z(^nWCPx21=Da9}%OhCdowT#60g)}{Y|RMG<au~fHQ-;!eMb)#A~BuGMIOn78tPbd@|UieY|Y`)U8M_|%`PwvQe9Feym^y~ad$ca@Ah>VOb;^WdJ5dKW(^?Z*`aSPF<k$e92z<;P(~1TfB65~3d5P5Og;B{vhhLA=40dq$uEwDy}9wBTZ(xzqaEQ>G5nqR?|DoMhlZq`yrGFPQus7r0Pc9*cjbV>WU9%oBrXkI47rFLr`K|3bx`vpKh%P=bwpcr82fm;>>yGB;GFu4n{m6>6zz>gB_LOK8MZM$3$wKzX7<b?`68L4`Ps~y>!uKpa091~uR&QclgcK6RG0vKSsq*pZN~5anjhJQs`{eQ-AGwzh+Kdg3LYe<CWD3a1%l|qfw!aSj-c<d-lae^H*+be5(jKGao7Vd%7Q}Z&F|;UiX8^nZiZ(lQAOZ_)|G;mbUe29&0)hZD7sRFB-27F7YqbS^sCce`)7$30X-0EKSKi4oNCq0kk2}eD~9OU6qOaUFxlIY-HZy)>6kscBlbz+YM3XO6)%$~fJ!6rfCIEGuEb#)eF#e+A$>q+1pVd*uSr0=;I=Hn#9?yyQ^x=Sj!IJAHzurf=LR<}rCcJw!xPS%DU={ysoc~U)(HK8Hlaoq8Y;-<%`xTK@QO<fXEdqM{{&W$5q49M+f5y)u0@=FuVH4iVW(*T`1FHrzKW7=X4vfkaoW|tEKl>tc8rh%n6f-koU^3UW-`h7TumcNKsYxMkg6G>I$v6tNr21WFyooZtC?!`aG+c?HzNz;;nxO_^cBeV<S1lDNrj!OEtHo2<^FOjtq&Sg@3EM~=M0G5YK@CAQpZMLZz{4IypUB_+XjJYF12ZLKnU$gBe}Czk?`Og()QlRW<msoND}N0$Qp<6AUW*Or*HVb3aAl-&VYi;O&*T)OFc2H+z7fN0@&vq7cs77fX1g$xM5Qmd;%m1vagh<7jioUWQ+s7!h73BQnf|cr@1jwI9wcuq&Rz}#wH@f6QWxXtT0pcViB0-f70A(fc&6VF+Me>;&%*m9Spybpdi0&4?KRy=_&_QmvB!LA+ts61r-jN%6D8=M11I9H3X#;280c)AOrI15$PoMuepPa_=hcs7`y~~(!EsOq%Z~^)xUWQ-!@^P0rN)!Mge&N*6mF+<CKD-q<t4-d7%=7$buWCXO4o{8-THGHf%dTA`*1e|4AM$kBi=^pcHnO&kfjMg5A2l0=Z05?_p=z)*8l7Q7VG@(+9%zo+PX*_7tZsubaWMv70WLboM$3P`x6WV8CSb-LVbKkGXpPRyJUkM$gXILb;|7j6~M9Qcx9cA6?aqorMzZ>L}fFaT%u7VqNn<NqF;`lq@P#7h7Rkf{wmLx8jpEQD+1Ao&A<iPfKS%^s6;eh90$9N4TNX5?I+JUw`7R<i<>UA`8TT8Q8pqdbK#MSBaCOhzTdbqpYjs2g2^Yt&0zDc)UK?BIK|+@j%(zmQ_BLR3VmP9IvF<E$VB=L}K2sB7JT@U;3nL_q8Jo5mJfKsLXwG^oJFTd@_O-@ZM`zOOYO4;cXtKxbuK~xOv9L`yYefILvI>Zh|0+EI*tf2K1S_3?q6K6)R<(TSf)cbFZ{Qg;)g&aH*zQ@^|-Q3gOfgv+<34gj__G5yYwwS5Yg*{Eq@%x!A*`*TW>TWLh0|)j&}M+ay#EJG@eYAMVxJt?uZ`SG{d3QCtMSF4ZGL<3i(y4S~Xtypl$nAtC<sz%$ERdRt+?8mz!rJ<+{UcrM{|<HK@;o?cW5%HMX|If$I<zf3CSG??Rp`x$FGcUx)r_Wvc)s#EUn60uUJs5^3r+s@=f&2@dI4gG4DA+RMJ`FTQ6Z4X+CbbRus0PwwO*vE@Vjc5u9srFHK!Ol!#cC2Z{DL<c>9}!J!9Im_wRawx28yI_JKo4?YR5kh0lpHCn(6T>>BQ+^0bI2u1!N?$g_^?LN>qz7umbhQ<9|<4RR_nLy5p;?y2#emf{E+F~FR^fp4l=t*W94N8*=0~H2AmCAA`k69%_FT;l#rew5l&*@QSTL;kS0WHmlBNU1EdTeh)<(TKtTwC>SdY&*mAe`vgu(E!3>ayUgpb<o`>qKC9tyS=F`kTs2|h#43PxRv9SCl7`s?^hb8blSTj4UPSWY}wo^j9k?wVmr!|~iDk~uA;v_{DI(A)!vIRFuMGNJQcT|=@8H}i&5(o2ijZSkUlVLb9xG@r95WZ>aLJwCZl)16rfrgm#17#$k6m(g>?m|9jEq1+nnxGyvwW>xfAOuJAUcD3Tu_~%2z2h})b9|DLoE}fBCJzd;_JScmsLS_*qI$f0Tf@5@Y;HR0MkKdId8I|^s-F#^;z^k*tT^ZUQzcLv6~?O69N=1>xj$G1-@6ez8sq^e?y+|cww|ZC?a4v-bT)R53(jo+MNimxJ(-H`8nsHD{}~A|cx}SGNj(YI<Zq+|j3G^TGNaeR7MMc7iI^(!9;sc%4@L~Wrq!x*(1PmaqS3}9&c(A>Gzr(_21AM`h+b?Zn`a$2Y@_wf<P3~^nN}+<>S1?{Zwfv<m+~wuJ4+ab#d=<4QA{@r3_&n)gC5MO(Mvy0H2%?O?pQ(r=ceF!0vr~CP+DNE;p_>H7=uAt3Qz3Vw6tNtki-orF%!mwuGcyDOLr81^1dUM<`uTP9SF?whNi~lRwDpUBM0K9CHS367s$SSj_q#2JZa-larZ-Mfm}L0AF{XDWYaa3B)GaSG9@)8PdlDo+b6Vi?T%7P>_2nBOQDZNj!Hk+bs%Qyu*s@@+CVVi%qgZ|L(_%zIttPb{kAD|rUghir$G3bL76Wby(gz&q-vQk$DL$kaULm%a3*p?mC$~IA)X}-y<==r1gxoM3awrrfM~;x;X5_ShMbk)$&??8%dv<@q42y)O}4YFUnT<Mepbb=gDE0Q0{U}OO(cV-*8hAG4*vWbhv(YOocgT=ZkGbjXH~!Z-LaQb=v}_wAfekFVwWn@`9jw>P|r}Jb@W3SqLtvk;%lA_bxN~H!Y%fJKNwsr2+DVT`|Cj}s$^u1fs==1&>&^!Bcs%ESFn5FCa<SmClnP#m_5lW^oOqHAGPvdYxo3i)E5<Ca0vRrP=*EGP)KQVxhiu4%Pz+d{M)qaf|_Cu*ha-&c9xi+1%5Zb0m98-sspRM^b=+?&wuIb$jI@4Xo6^Zccs+<EC<IN^W%S=CaU(pET!ffFI;H(OF;?zW*WAwJr&uJ+MifJ^eTm62g`EbBa?)y#>*~lONEFVhI_Nadb3cENkrN+>^bmZh>9nmWlv{SWYH3tjkorgsLjARksEU%FLC{Zsn66=)kTv@+;P<17eMDS!dQ`A%MtiJqA_Gupria;rYO?>D3c^Y{se*Jq_9P!%KZaNc>Rgwh*t**IQ?e)XZA}eea=>0`Ch<2grN(8st2dZs%@_ynJaN+4`&9i1Z%#@=Y)%Mc7eDO<Lpu<2h}i=XQ9#P)pGNvs1l<970FJbq#vN7Z${qbiWzH?RG0`?WUlyoy205(K%i-0p*Ci$RcoX;QD+iphPi&6_$N!KSm*&+69?p>U77bB-*PP04xH0{$Z;v+dFYgK;z`eGftPUxq5^`d7C7@di)M5tXT~J^1qVIhoLjI#RMN1<i8={w&d%JxM2Er<AQY0Lywrv*6vDb@D3Fvi?C=-2GgfzUaAfwzG%FYyo<12ZN02aPvJeeywCnSQ2BJ(pH@{GH%|<zA@D#|@-UQ1!U^u4!96;+<+7gAVk3aZicSj(i%90*_E(t;bRjye2SJ+47Q%hx_6wToNPe7FD_!cn&g!xRG;;PT`jv8j5UfRg`$GGgM+1_Z&+|IyUUcxgD3Zn-GqoH{06>oEHj*<H7zYWxj9>y5WIhwU&YMlT`^F_ZyOJm9@)mU7|s?u2MhzqT2Jb2g=t4N+ND3m3b<lkB=%;CdD1=rpBV1gofzC~1gROhJj9{GjQ<I#%KOnT&=_06rn5}$r0fe{?HwK6Alpy~{suvc3}3|7*OkUGx2NcxJ`WhQmBi(Q~3V8~dpO{RBNN62<dv8K6-Buv8;_>)*D2xj7vpk|A#(lP>LW3D`0W$Z+=X%kkB>V;$LcpmB6=O>`I0jo>>;c+<WtYh^tPUHGN>~kE6f1bF@(v}MTXv~*!BOhUK6`&I8H)tQ*Gr}kdJi@}Hx+J)oysnCJdoHs8;VC>s7<oLB^Qrx^1-`k<pDTwarT@G!ntNFfyYrPr7s<i@7x!bN@?<V0F>4Nkd16Pl;s<ez#vj|CQ<W7iH_?+qk|;s&)`@}bJdH?6toFqTDK`Qm07SBcJk(|UE%w-(Y2A-6ybtHtQLbItJ*i$71|S?W<rE{c=t{nd4v;~vFpnYsSO9~_^j2gjLcCZj94SQ8Vq%BoAv+4mF+FP!yG9q_cJq?Bo0F^Ol6X2v+#Zx!SXU+gfg>+O<iRaUEIW>|aa2Vn;VH(^<X!);AxK0;mhDZqLLn0y6H4D-<6u0u7=~$)DDlzV0HdAdx>s5Zn1)j+!EF^N*=7eR-G;G)MLs1&-L%P;v?h5m>nR=u|6v_+^x`1&wkCWPZ=j!&V+5K_%7uf^-!jN(X|W1Kc!;mNno?_(px$?gN`_HDwP+WxqyowzO^9=1!mUgNx;Uh+5J0;O>ALOYYhv11k&IxQUbmt#YyRm+*k@39L#Z1H1+YrKmu1tdUUOuQjlnsuw%I@x-ILEjnsG5ePVEV&q9t1wZslIHEKe5I=48ra(R8$^7M|&oNb3Y9zHv~=OZ2si!!!9bFMlD++j*9b^RWKwgc^ZO5w=~tCJH;4SL9AG_|#GGqas^6Z-cCVT)5=?JVDT*Eg(EbwG&K~j_H90_hKT&Zp8WChnYczLYy-G&s`Zm?VI|Q-kcCEPpmmyf;hz8FjB1?$edxdrn-GHP(>NGV&Ji8E2CgKxX&6nRxZPs=r{``bi>laS4t%3*!uJsF^XW=7*oMy7N>N(kFBR1xlj7Z*JhQoE$F~Iy)6!pa#j0wruOElB1!!rnPYJ^B;*AS&Q>`FntlY6>p9WV!_<<P(Ej@qph&opS*e1M^HkI<zj5Y&z7W1M@&K%U2(P7^nTVSCsFn-8g}j|0nOIsfTRuzyt!ZI(Q_FE&keonh7g!Sa*Ql5K?M-vU8*Fm6?@CA6e&YI?%Ij5KnZUI6ER{jDy^KU=1;2DruR{g!DpE!L2iU;$piW?vvX=HN(O6h4T#EWiGOXO@@teOWW&0b0{07j>rqDOX?y|<A<<C(FFp%f$CWf_N@c{3sc(a^zw2{CIvq&4D^6|O#6ED-CAoVGsLr1AAE5A|&5K6~P@?l1_IiZ`+e%kJ*K{w`I7I8lQo()02zus+^%?r-+mIP)Ik5|^Rd}SyHNJ>`Hjf+g&euIroYkg@@95M)4F$#u3O+A2hF=YEosXO_F2>;Up$kfPv|Ayd+VgjPmN~dPnOnmnIXbbbONzjJ1u+#v_G@20CXIxG+sVz_k4=!>D*a6VBpp*TXMX!%Q^mK8OIHf6(4&|oKKWMr0suy5ttdkWGg<(M4yh2c~NQ7CvrabZVY2>s9T@&2E6@N=z_xrn~nG4F6s)LwH{ChWQ9XQw_1#bU>bB|Kr26T&e6vQ-PPi!isLw+YWJYu=3{h;<vgK3HO%;;e0h7OO=$lEM0KbN8kPC_xyB*wBfp87Lv<bb)%3jyMLFCKorNV!bY2?j7}BOirES$q!u7bzc37Lk@8gR}2lX1ZJa;3!k<F=tV8dm7gg4}lK8slBt~{ILJkwzim7Re8bd9I~FaBbbzH-q#N2K=>c4W@vw^MCL7v9s~7XJ?l84QJ~4*2+J^;tjsXAA54ye4(wKS92f+k;fY8C4=S6P_+KV`oC%x@afH;W@^RQ#8YeZ3OM&GqRfa21;yQy;%-oSdIee`)^>XyW8SV@y*B4qWGBn)UuIcZpH-S+DI<}-RG4+3Ox4G@oJkV7V#As1MJhjAR1O^>pJDD_yuZ>>A1;LpjavI|0DXx#?v^<F}T9OAA(m;%Tpoc=q5+?mMtVT{*7A*X@Y*U9qwbOC~lUaP}v+)?_8gM5WNEoe0>~waoF(W_!hH{*$QIBs4M{2#4l9}UViJTZCs7>dO^;(LN(|R)qD*DE~h}Wxu965P}-yBCbqN(8c5`&YZ8kM!NQ5NHAF9T#D5VNXj{guhDBYnyZuUYi5D?$t=&O>zKU=TNv)=513(t%NJsjsI&f89iqTS{7F&Te9f+udd@$MP>wj+?9!O)=V_=5V0H6?urSgslbuE;Ymb5tMDrt)?kJAnvSdg#}`9IoBh5S@FG3rWRCnVj38H!rUHnY6zlCVJz{IHAG(QEQ#e017OJ$C?1rKV3M*JZ<~S>vw+impITIf8-34M6uu3dgH*bHOq|^ln_GWDueuhHGOeFJmz*9shUw-EPCz?G5C=_Ip?+I9Fai;MYQVb}F(w~9($L#+T)+-;_<9X;=2Q7WLE)gyr&T={0RX`HGk{z^7a0~wk;M^Uqui0%=Qr*>M<F-w0e2pt%1h`U+h~bl2{u}0d=X<0@&np@UwfCl3-yG&AECWx4$e2<)90}*osBPF2>*!FdNW8g2%_S}9#6<Jt98qCLe_HV+Th1k<PZY$Fh2lC%hcTdR*F%jhD;)~U^2^odyZs`mnkU(K<HN~L*M7R=qG4~t0o1Kcgmi6_Fx@Su=RdRT80Rfig6AZQdN?Ne4l0y|9a+$_ZG4Rm2;iyYH1Ps$t$XYoj87$P_7_Mw(mca+dE(a&D7jrPbZKuG>8qG)jSE3)vD<1^2BfA6D&i-1z)g*XNI?fWvxlBd(KlYr16GINJBJhB_8Y8+rhQ5RjV-N_Z%rE7~?pyt~p7A|A0#I2Xh1Wz1?E0ewb{z;%H9@$xhg#LNl$aNiyB<Y3?t%_Xv(Kf{D&9jBSZ47E_q4zDQ3foet9M4hfd)qKu=nMQ7WQPp8akHggI^|0GUJr`$9xjIbuq#%@48;H()qayg2FnRGDPklM1CE4Osk%(*omB4oz8m<koFWRO%5Nq+R}_{br!n;W95f1uFwHpDYPpr{qul$6d0h&zk#t_&0SMoDZGDmRGZ`r8+fh1T5|M*t}%ddEr~U#@~DwW@I#PTa1-qks019KbcO-Dxy^*(-SIeM@f^lt9(xRryCl*n}_8PeI4y>>0it{+E670q6!QLbs6s7-hoW;B}eN6;}Mm72URYKn%D-pn;3u0(QJWIN(_7oVmID0CG>G_I&r%mM?>1DU~lul!pg-cz>Jxl?oG6i*Sl5%4UHbSlvXz^K72quT`w;{g#JVPPL{*qP>8363edI%`(`XgzGE`?96pt$PrxXW;8rtd?$?T`Sllne`a=S5`j7)8_`LpLgG0(X}v^Y7I2@~@^X2sqnf4@Sg>&IFDb5l_?S|ykE|E>8r?EI7h64e*a|xierJyPDDKsgU+=&YF=M1q*ABFC+m7kA6+3)4pjd8~T1G`d;9KwCv&VcUDGO<ZVT#bQ*`ffy>UsRd(X!v`@#q?U4*W;W`O|z9%?t)?ZZso>nKLXA1nJUQQp~^iBS;Jni1%A*0K)&={j1wGp4c&clWk$im7bePslY9ys&jLWp41W>k(Dj~n_)A5J@#*@&nWaU2u3Zl28<MxjZh;CzO9#s`kYYRl>?MLbI-6R9_8jr5FOYRWxJknUM?{lZog0C_r`Nyue&|l6|q5{fi@^d>7R}x62_t@uFYa@vupaxm`M~gDCVTwq#Vw0)QsYAR8DR3#OIEOg?WwuJZW_oOgg}Yl@5GZtjJ?*R_J`1H)E<pU}g|R)8hGK`w|nNhT)Ni_i`q%&kz@NdtU5>!vE*bBUi0a(k%#ee_c=vD=|h#$&a&wMzB3_Fx$G$tEv5m7bANa%q+lX&qCRS3Ha=#go*Qsu7FWDu@wk`@ASWB62l{!s(x%>VAe5Ha3#l>Mp8tNGH98nM)+!4W4}u)5+19;#69C2c(#yKb@UYnsEiGv9a=nv)KvE=a^n8P)}Tc9H-h9j8N_k}MhD`IBT^WM+CbufliH{Y<NyI3XW#HT)WDiu@%k6n6MRfC_)7Ynx1qLA*`q^*5Ef}rZsx1LFZxP`ZA4!0`ik>GS{Xq*Q_)Vi(eDdSi^+tnam?_)<bBEB>A{Gf+`$ZHz4yWUf=E5DV)jIM0TEVS7gSTA*5cVQo1V+@`C`FqQyueWX{+3KLt!DDn=*=*B#;6pY*^ZB$ZBNC*G%ww$ucxS7^R)}#xO7R(K(<v@gy=iVRk||s=43*EmuCOT25t(!T^6z6!J?z{YMK;PH?MT`HPV2(yOx;p%9fo*f!M)L&v}kuz?}`N!TMGX~pRP9uczDNt_pArn(zoNkZsL?gvGW>K;Y|cPMn>yeeoRV#m;X(9#H7zM?EbH|PlcqVsSsbnphFtbZU}<GbInV?JY{g#on}<(QuYKXy_A_niqNiGcpQid3Fs2K2Zy53?CUH-z(Lu@ADyar?MT2<a&<+}_J2dcyS`D7|y;34>D3elS3-<k5^z9M<4P7U$3v;~260=!@gU<j&w(x@5Rdi$G8kzZH{I1Y{?vKEpOkFs=Yz?-<fg;TAT8fy`$W1aD-wnx`fuM`J9|%E|0NT<xnn6lTZ0B`m8Ef!K7&dH+XMD)qp807&rQY@lmaOL}BIW8HB|?qO&;0~j_0zd@Nd<{1#c7pXbMX&%lVh7STm8ekkgakyCb`T@mK!Y21f=M0n!1F{$jEaf9=y$vcc@m~fC+7w=xV2zI`YtHXzeD;CPQYb;iiSxVzWvfKW`a)xNo}{qK(5~!-hh)g*tUf@0JF;K2-RR&?cW6$eTJ{%)G+!R2(S1nk6zOFZ0zvM#?T3VXPS%{PSoK2_%9Z1h9)$5TO^u9Ibj(76Cb}dgEl0ycc19MH=!H0q21f5d<6MRyQe7Cb8im?T(E@fFW_kTZ`BPr2AEFI=@QZtyzl}+pb5n7UnF_BXOE)-{#%|bLQQNL$cRduDs%Z&&3*vL2CrxuRT=tK~ayzF~lmP>Yvy@C$2sm85!^(|prb_JWE)^3vJ<6T&(a3y#N@>wl@BLUU`Cws#p%UfsBO&RnO#j*d@5dRBv$Iisdq3HTdW0Tt<WK=9h%O97x!THpp^4o-qpuy)D$mGFoxgCA*nM9&AAWvh^#d!SW^J7-Q(5y|E;~Fmm0yyAxY5DEl}LOhdEbSqkDo0janV{~ppSk2;{v>P=u;&vR`tu2=dVEX#(xlWW}~3JMI_EiuI%5#xsTbvm(_JG@A)1~wm@qdrB^6rSGztLJ?H|q$^S=!MS?fXz7nIA6|oj|OgEi?$Up=LDKHtA!cw_<jyw%0*atW3nSL>V(qr%h@8Z^w?JL-lOl%LW@1ag@wK|6<INHHvsw$rMH(hbv)#@~MyF-8BY2WT&|FtiK%6!M@X{V{HR{T<cBT()d7#zqHo`@}G8Nu0Xq4?MxJwQ!3!SdapH6{%1d}OcF?wJlzTl^Rkbs)aspIe06mZ@f#`B<l=wf?q9-=gUeO9^cRrPg;Cpq6I_Q!}HfkV&)}8W;Q(ARiT}>s$&_LtmmQQ8GY9_?06f)I{Z>c`qgkR?<yCl#a^~o^96fy;po9W@^Q5DM2Ca5;WVl9xZ)<h4S#gv=chnPK>)OBpqC-@U;0C<pCl+`YV=gKEFE$mi%t{FaF4=k8|M@_DWAe5@o7=1!NE}DOjUBq4P^Q+|&g6b<;ON4K$w!SzR9M1Rw1jCq+Y6C<yN#7RFg4%)C5ntPVN_tG5ResLPtQ%pq&0c;8Q9XrhxDpybee=&r>|vB`Q4i{T)anVg8}l^p8d?CW?<)QADQXhoY5w}G~#vkC7_PD01mb_N>l1)I>JtujeIKG&JKZ~ozsuojqImZy2ym(n|%B?n9EmY}s|k20??p7A6j=2nsZv54;o@_lIGJNZ1oV@?RQhRHgH8@a*zCpQ<0JUl6Oh<v*#Km<oh31rLbApKsM=Qo!YLFSON#2Vu{x10KR&FiJOBi$nDq&>rUTy^Hl^il%c5y;|T<oQ3|y&caBaR(UQxr}viXV1wn%y#@pM;(dbq-4m=@B54qSe|=z1qIViX(9^8GQpXjJPRa&kWDcL8A^r`G6F!!`uHd*Bap?plx$KE=@J>2MC7Q?rY5J$jpl1{n0hRR-R}k}iOQ^#4H@~$A=#FM$<3DctQtdSb3r4fF?WJAmP2v+o6(LI>)!4AmuJ7Zoj6i8hrMDqYG)L>W^*Z*RZJOf<D^(QOFG$nEYA(r?m%@kK136!<(8H}EAmZW4evwRM#JQI=<;!uNeu<=Hb2u)feCA~JWDeR0?Hg(#h)0QG`K)$Azg=#5fn}Kfr^G^(m5+SXGi8+%TZpa3Syj-SITlYL)LU$m%ge}#h8<0!!pL3J#a#1r7tN>P`t8&h7Od!g^;9w_X6GhQ{ALZdXIt%HO2|?0q35Git$$ItKH_Zss*4Lhh+-lp6w}NmH|!plCm~ePW41j2>91LRyWr4A--}SMy8I$F!3X3v<x2-hm6d6krLG#G^z~)9)aV*j+j&@rZ%ry>XKiUhfDqpCt#<3ZO)Bc$Ss_DWOQtz6Poh$A$Kxk8uzf@608|@d3&Pko5H!p*6X0fZIpvf*xiLTet<{uN)dX?c9qU40TjxvL;+9GA=Z{Pi6m)~9`Edd<zQC&-MhtLaL6S?mXZzbryxcQNXBR#NtZ3N*_>+%nUWIUh=LdO=Fy6pK6Tl?@3QT7&S_|}2^|)~HEVMViG4!i!GJN!7Y3^KJfXS+B+%<YB){33;_q+Y;?On9X|T-)$}PAt55|gDXTX;QC&17Pe$Q?==t?>pb%Z}{8UZqtZN#Dd=t3R60uK-z{+@7f<tD~?J_OK@U*iE4^df;}FY<46CPNZ5Mi0hIDVeY+VQTZjh>^LUD=D?WjC{LS%}u`9q?y1;zTzc|I3-Khsx4CJis)1ZZ{qqTBk3bqi5W${B1v={yHR4Fg5l3HPPkc0E0_wN7bdSMSZr(*Z2hFV!6i5jq_eIa29QA<>3Ev8uwA}v@JHVs!@AgXuR=f+6^~$4M|3U&siIKB`<)CQyZA~rf>;Lns`vn}R+ZF3&UJUL*Ln7LCJslaU^>uX$}|n`Fq(@y_YgS*j=HDREh+EC)7bPm(>dc;Jt3!&8l`7cnNsg?dO&c!Ycs8oL4yK|4&gwfce4Ev1}Ml+=VBU|Kvx1git-Q4!@5LiJC{~0clK{kYcpFUwqTQ{y@}rT1<^pVJL+eFIm7IVyXP=JvL?Y?CBw?rq+|f&Rf^?G!~&K2FVzgpOD+q-D-vVy%xB~PFpvh`Le4L<`hE$>VJLc=(W@qw9%CUEM>$4YSaR<m7q^U0Ah1wUZ2&=qQU`j>8@;%JLH=*yL^+r_K$~1HV<3F$wvNZVjm6?xuyZ&Av4!J*5xOm|!@xKkgLGk;D&W|$uVCkFLj2EsJz|=x{EK)ZUN6C<S|GDd`geC8>|S?40JVe)?kJ<6g8m&9WQ3gD<hr`%c~=2Q&>~_1w1y{#!XcMN?Q?E9ej%1Z*$xU8x^4(td(}R46@Ux-Lv*SG@J+42>AW-&GBdLM@o`d`J~girDlI7<yv=B0M%XYBhY>kjoGZdpA@yOpbUc0~XPxydGKgr@l<_;6z9sJbr692+lw`<G0N!i^YerlC;6#zW_2(Y#>OfSr%lL#nWCJuFIY^ucHn&B_l&`K_EH{v~=i6W)1LzBF<EUMwC>W6@B)S5JqoCJ?Xb!Vg`f3GlSKQ~Dhye`r_12v^GAWY~sa69LLBj1^Gv@MK9>+@>o$<M1Ssr7~QkG7G8i6Q)ap<)gC_jsrez}8~B@CX%{<7~cJw(1oSc5tgv3JI^_a631l=<-KK!>uIVKAAqil$0*7D=Eb%DS3TZUan;XGJD>e?#G55{A{&LZX%Srdu?O`RIpq?;g&*xRn6u*|GQKLz&NrS7kLB6|=)7lBeG{x4y5s1i310RjC#r_6c92{=TZ8c|b_glS+ZsYir!LUNI6?m}pM5{%-#~o*v7qI5SyEAX3tkAZJ8ywF@}RYm1OcJ*3arD%<;5`^Q_>hT$PvY+b}m8pMkm2&8xPkF6jPtNjx%2k(XLvFHUm;LIX0CA7>*mg}e}{Xg{D#FiQE7F9t6$t_}#^aZU)qL9Pf)#w-a*LX}r1Q-H@qCxBAE<KXvM1j!;H&lkT&h+rt<Ck<N>Ki?JrYt=nM?V&AG4NV}`Lij=_xmVZSRrHuUazg3LvFdyckEREV5ivf>W=&&@*VhmFkSNeE^=R2O?-!5E2^^0&*{$NR1(A{<#Wh+*Vz5-6%I2tp#=H4!~-@hZSa&Vzo#>xZ!O1J6#T|-<a1^iwOaYtxO02C#?N7CS)Dbc5nm7kLPSv*sQcObSX+9UH;%lNx+la_O*INRT}B&Q8OpleEc(TKQL6w(`+Bp3mL-I^STyZ`V$f(M5FRdW1=;uyy@Pe9YUt>=#-QCu7#w@;oM*(`d*`_#BYjEInHSIxad;rp$DCmWhu_TJvSP)kXe2PKtY4{}f$K!_Kf=mNCc$4Sd0L^uWc`q=OQCo<*YFq?Qf@}DdJrLgG(vdjwk~UV+O1Qj4`lotWZ+Q1(u{2F7)k7b5nzQw8?e~>fsl)k7?|<yi0n|}2un1kVm$TRS__{=$;uJ)MbiQSpjRW6A)Aoq@qnW=Bp8UW^d%NNvPUhVj3aYkMIdWWN)_mpq#0HcJrnd~Z>UOXrV-Qg?;jWKf0;hvtgOdR_W}D^^c|rUD=<o36w5F?lgdKLt#=SHMX*TgidNHSC0x7-HuLN%Pd)kpXZj$g=_=tJ>^|-_*LoOle6)=Y8xatTSH8y1hsqDQfpMS*W@>`do1L<fVGgG=y9SJ)eqX<{;T86ok_693sV)Y;6AXaLT10WvO|&V(hmA2w>Oi4BCT3wFs`}v#7E~26+WqdFlkkx7Hot2REkh@x1~RxRl(f6eN2LOBYGM>46HPHGyNse`R8PSe5Ftwt;iE*$eYB<V{lY>xK9~zCP#3j6`WqKA1F}EXxm>jPzjeclOu1cH0zAd-J=x~F$zMA2`Z5dSSh%?!@4PVP5MVgs^J3ZRELFrD0R@se9}~KC;ndn3-mZWK@NKAMhFsWyj=Ye4u#r!_<LY+sch~iupJb2Uz~s&v0f+eOU8aOfPldt>s96s7iARmEdxRM;j*`>|WGO+rj?vwP{gvBM(Fe0_Y0(~KGoP31s&YG&>B9BVQW;m|OD83sZ|#;2^&f$KuP}su^ZV}pv)O~^)^J3+I1M(z{QgA(%n-FK(RzVr#(G4^Tnpxfw--&SV1VW?=^vfVgBt5(b%ulsfMFG_L{em*sl|#sYp|AqKi#KXboc{(4FB4yy^p|+6ABggZi&*-$Bwh?<RCyEnHZSQ=KiJN4Vuw#M~rhS=`+p?klf@Koon?K+>NV>kz8w=JU3;=`<*`7wEPvCpPQKeI`{H@b!y|o@T37ilqV&5m-B|_0O5%P0sUG;cY|TM)TqRXKyXIB8bS)~?sh;jj_QgN%>nq|4OO-fcAO~eme}JjF!X`zIudoXc6(k;iuza=MJjS^ay-ku$-?>0RkV2RSU}Dp*-nf=^P~!fAa~;!r{%+KE0vc9T99opQ|a%D33p(ZPuV?$mx#BAf##TXq6>dlKS!d0yh0Y|5FtX1?fUfzr@!bjlg>F1QEBho-(vi`pTJCk`$RX#xbD3qRw@AGQ&$17GVy+O5n0{;Bms1voR1W;phHjk#`|@F+4JZFO&*vQZ?$vA*L!AD<VNDLa9_#cc6{92A6X12>bZ#xoeNxBueK&mVVK5+f4NU5%G~eox{7|-e@_x$pNO1$pg+7M?7FD4UJ4+*We&>FI2$SlD!+T$qct<70}U7bM@DJWG!&G8{?QzBdxp<D0z}P+@D&2f@4QD?ii17ewNO_Hdo4El1<{q<lI6pG!m4}0T?54To>$=W0>;f8?j+#_Yyi@@qB58g=9Gc-Kb3(*S#n4+Qkt&f79j{YD`L8-y^BgFe_^&cx>NJWsI?;eWN8ozYXVhiN+93DfplbMX(lO<Z+}&;SOJBb6Ff9HgAQNaQ9wE>ABmWq%lqT867PHetR<$@UNl2#xet_&j{bDh_2oL3+)bTv(md49QHzY<FO8rAXer`6DG@f!f93z*w*3Vi$m=-fY4wGn%b8BlDl;;g%r#KH)j#RYK(^E>HC#L~Aj%|XcRmMD0@<rqFXu8X>6k>~J_Z*I;QM@94P6BMPm`U;btXo?h`gpM7`Hh?F`2)shzXHgwyLgOX_HiqlNcPUSxO8H_XDqMqV=2uJr}JM+3Frh^wW@MZl2d<ohG^n`Z}Z+ph5g@WZQU%hpEN1=`|2qC7Dou3D8YDBR2ozO$|=1$rW_KNSfH2!lBl*?E=y9t!-?JV<z`mu2;_|^mh4v(*d%^$h9@hX=1!dn4?LP*nNhTWux6i#npaYuf9r8-Tx|tXBBfxlinBRDXUsrnHGikG=eHMZ6u{v4p1?S1*M!aDiN#86MX7BCT_1H@#3S7VX48QV8tU7x(XA5(b6m`YKQKxTtz4sbmyV2>Khc~J|9uNCADQrEj4!6-4wLQNTE`wBGB-klCi4*z(dqqM<@_vVWFWZd7ch^c0KF219fk&@~niaf8Zps(>m6SbBnbUusT8L3o(8dEO^jvF@6uAtL|9YlchQ7<?BoCc+dRN+5+&F>w&T(|H<$@Od&>$DWt{VDL3Lek@?vjrq6p6M=fTro+%JqYxyyO{%SBub6`#5ja=@rC$B8%5VI3w&ahR13rQ+d7ecKzRF`cSf9)DaM@FyY5%8mKtc%ZBj!<AvHE2n(+Mb%ZP@8#o#$E_I0=go<BF=RXpFn7Kh-;hvHY8p<joy<##q=J+iu_NwoCPzhlX@$4-PX?GhA=6^%QHzbEEduO@D6=N^+Il;XPq9-{8fJ^jbYQZx1-e4{y@F$ZBQL6uL}TVn<Q*k3;W&fabI7C6@yu$o0iGNXI?PY2CwTl5OgO(4^YQbS6e$7@-S-PSSDV))N&kDUn>JA!SG)&B5r+_&tnU<4zMq+A8hyXMd5%Dz&PnMph2wob8+xK>hEcimEHe52jy=o`i^XO(kDU~WM4Du`}=h!OJ*o4J&{(%Maa9l6G`1t<VEC;S8~a)HcY$-=mEa+GqWv=UWUmbhL;@T4T_>>37#o;5VfQ?e9%Pfm9<MF^Y~o?IxbAB9KZ)=A|1F>>(2uMm|j9?mlMFmqGA*Q)KLr><B$#*MC)+>;D$aJ9D9LTL2L9~>JT+1si7`CF3k~{1cks2Ie<8<Y6{zBnZn{f!I0rox(u+De>3oeTfv!*xEDrjFvocF-;KCI(G8~u1>jJ<M{41nhZv2D2T41D$-tQCXoCbX;5#vxBQA-X_8@MIVCb<zofN9KN+NtZNo0q~r;?I*i{N*W)z^aH|72hLuYzBRLnTsb)9tEvC&8~PQW1^qAr-cmU33J5MN*XLjs&NbgfA(t>8>~3#s=w~$Fs6fm<<V*B3tv5M#X$m91q$$LksLOwa*>3dhLP>aV7P6*niDt6%<eCx`b|vb8RRdPeX~(hLYWCW*x4tJ~0lIh1GP?Dyb$02n`|tL=VmjY<k0>!*fz@e*cxuJB+Oeae}NolVYQ1GDmrdD1`(`2Y#1|h;~6=yuY|cgapl77xxg`r@0q)Z5Y5koD6fVAqE+&I9ebHUqNb)K$gjMqWpVJAo&Jy2v`?<t^54eB%nVFH1xpVz0Z3l*8E7hZ$Lu^e)1t$XbedH`+#;{tzy!EJ>#Are;)Joq9SH>ojJP%Z+N$VP&*){1eTkAGiutRBdgaS%vS1nk8#twy10TBDMM3|$N~3Jx8C}0o)Kx?YR}{&6i`qwJk$ciS;<qDJn5Pf(M>HZot0zTbxPsvu^X2fGIRMqbSc`;laWH(BzqnVOU^U817|^6Fu_au(LUG3OvWA-_*x9GSpWTbR0&YZT6@$<AVHPtL8RpEa})u-ZnC3?d>RDEUhk5=e;N~!PqoUqwOJLs5YYNtNl-zW9NCmJvmcGg=D)<`G516rknyD2z)Lh1?9L{uSdKcrJVrA$*_`$lu<_O{-&)e5mwRd6Cc*}PG@i2M_R~VTff9e~Gabz{mJqP?tvQ-HN{MJ)S*l)!-S;KpsE?PCQkeJNH;`uF8kcwUgc>^!#0eZ5EuE>CU}(AJ@qoV`NRWfP((8m7p?`QKZN7u5;yIZ!nyoX)wGE<gUhvk^!S#n-EUVLZIEk>$D}o&8?+=mW&V_KYsrqh|;YsJkb;Pv?qj>6t^kwP=!VF#JRwI_{{#Rij5jEr8ogQzx@1{S?QN}{AjV{_XSLIPIvH$>m)`5o;{`P4Ll1xie{$>m)@+4s|Llej{-|@=9%e|_6qPi8x=AgB><P*3M?#b{*(pQI?z(LkFg~cBiQ92D;`Ve-m=>3l{!;67<=B2k`r)K5=e@V51551FNl$WRn7}Yrg2@ilL!HA~|9u^3o_R&=wcc8Hp=8V|`un5vL4<>pd>hnmWwHo~hddh1oW5~G9L-cYWk5uqtzeD^4z{iK<@0q&}-A(X8SMH*RY#LX2*TV_4^WNE2GrKRcj)i_fGN(a&g+T*Cr^e`)gSfQ$l_H5Nb_xG@qN6v9{_CG%pSH!g3ZjXmpZW41VL!K}ko_Os3xFmI{YV|P0LC25iFvFD5Jn479Lz9YwnRGitmkBL;&oZ*pkn>I6El){QZ@&{LdEV*mz><)f`|uPi*L8AUeV>>sE~-G2GFL-_kQRM0*B$t1{GMb(^fm&#!0;5xaETfj8T=p1m_FKP0Gp^;{|oOBTg~c!mxt@NL4n1t^iSZ8Tn4fH?&svU!oOO%n4|06B$ds*6I-w$pn=P@Q(a-jMOvNmi$m%$=%u*bB3LNcJfY&yiz>eIv-?1A+uV=8_g<UHCG#cqy;8RuNsCZ%1&Zovmkfss&Z2DQ<%8hzrr<dMOxt97eD6kVA5!{j*K<tIG>K=!}XICU52C0i{QWs$05CH)UA>qTyiG$^TtKvvoCyBozHNj4?FrNHg)eGMRoty$EdvsaZ%TQs&kVuZFz;HTfFq6R~o_2k=7`9O<xS5y(LgR>y!jyBOc?rry6i3-Yp|h9SDmrv3_HpIbqw*^(HWc7U|Stn`y9WI4yXQA}%CJOxAIl>i|fN)Q!gs5DGf-&yr@N?Ab*pQIN}vEo<Z(&T@UPbJN!(cKfOQtT1Exe^#P)vl>^kf~DWk7(?@Zl?_p!RgoMUw?<}BK5vdt;t&@ydLOh=pMWQv4Qh9o>$nZaoJ1D^&T5vm)Ng7=MPk|jb3EKs5<=>gWvQHSgU2Jz&p0tCEKC3y?A!AxU>ZXXMKEWE((LIr$+=(<`Mr!%Kkm%LH&o3H3HmEKyB*C=KPo^iKz*0t1?xBzzBH@!x%Cn^!Wb)6P~6VL@}Op+5WtI_ahv+~j&N^Z?Q8%rga~<H@CoA$Y#~59@rFZzo+8j79ZUy2h)CwS#XMLFDDQcB%j7$9S9;cJd4K#|#O|bCsh%MVtVq$J0%s^9LQg<Py*=sGFHy1#ZFBL%)cI&Ct-^&5Czev4yGNT&tZ^;w`e)t1Za1{9wX<b`(xbMufh3Vn&<1Z2ONoVAZIdFBf=~6Kv8%|M2ogOg&GTmr#c8^m;$-C;=^Jm+qX7wBgJ4z44F3$x=2;hfGAowKe_}|Z$7OmD`Zl&VT$dHsqlC0EZhO=ltN^eKNNBd&TX|euHMT5>LPJ3-9TlYDZhZUNOi^0%p2TI1z8GjYMv+9}kIbSYNvdY}&rTOTLytO>0L-p&arhP;Y?A7+^PaMAmhsMY2Cvew@mCBg5-x8z1O)^$WJ#J0ugaIv=kwt_e)7G~Q%u>#uZGhtV}RvBuf=F%=N1h0l6(f6kZPCe?iLs8Tgl%{`xt<}{m=Z8enI|dO*CMsOJ8|Uj=7D2OI3ZMtWdWJ4>(qx(4l7p-vbx+U&fj%ysbHHf^uB-OY%Jqa}j<HH-k%hDX;W}wR1p=mTwkg<M+hyoHgRHH$&HPCXi<koWVsJc+QJJcoDW^!(<!{?pQ&}Akc0-F_IQlcF)=^j(LAgi<P(L>VF!wX)@@^e$o<QO@kAJx|3m`K>=QPWhL>ok&lo+8G<IigE#DHZ?xStdU^Tv8YMA5%^d-*BXQ$y3es)h5^^>0jfxGTDXX0j-j(hx*MgpXB37C6B&*)4cg(2aX?A^IL8V&YB(PxkSalUsoT6ItsL2z=ml#*AM>!TX<+_WMKJF;4zcwR32i$ue1l*k7`~$(SbyyWYO%|u}IDVRD7rqb`6TNt3&$uN8UCQYYn!(YHqtU8URTHL)j5>Ae0#jn0(D&}|R)ZYGNhuj8*Or})9HJSYGl@)6P{dw0NGLC3*xPB}57n~<G0s}r>-z3`bqv|41zm%gStn&;_LqQdQ&xLb7Se(Bld{mm;(Kj@x1rmE;~P1&DOLhgzLsaH68;<GAl&cSs-=4P2g9g!#bIjjWwjj|)xMd=Q6s5~7wmd0lcDA#mDt7h;%C9BxN7@p(yJOd{L_<#HPuwy2q5d>V765&FnEBw3Gy-k--kay{Il;;%C;)}dIj?Ry+5_CtrMeYc@4%oLR}4!j=r)2`K-3fdmBWik#&*kY#ZB4J@m7z3VuG&ZE^%Bp1gS+zK$Mg5S&=*pK6?R6-Y#%X^1g6M~`K=XPRiwqV_=bc>l|08ZjJ~5XMP2M&bi1Y=hF`ZkJpF@Qo?$*f~lOi{DIab3U_sPj_xzD|P0m`mNSQ5UK>#GUp;^<WdrTAgs?_7siyA)+P?G10m9BYW2f%jL<g*{fBDNLCnTZrkgn^_SOa#-np3^67L4DX9=&~kb{P?NEn@Ef&}jQqZ#Le@>gHk5kQm*oBK@~`yGS}h`Yb{W)UyOtp8U-Wug=iNVj|LEt&xF%G*&!EM<{y-8Br5f=IRmF*`tOFR44qLVHh<BGi|7rzdhLV&`5@lSplhJ0oXWW|`?{-|2Rip!qyxyq;sWiLQ))*hwC822s4ovI|r6-S^G16YX3r9+Wf16T$bDv0_{<raJz$J2`_0QVqNZ^i<?N%21BN@U>s7v<`xvNV3rS4*rGwk_tbkDR=>Uae{8Hi%-*XskI63S<dWFKw0lbR-{4r+)Zc9*x@6Myw{t&)8ciTg|T`^FA}|9t1pmiyNkC_CEUzG>%7grCzbi-91pvP=g2@GTYAzHtGPO4A(F#V*pSZTv4$wP!Me!AXsA%7qBf*2G%po4-vmB;HI&|h2V$PsYZz`JXiN6?%sslp4bb2o(Ceil?~PV<YC=Ahs~RlY>T&mi&NTHM2%0Tva{?W>8NdG246#xaWf8Vov7W>pOs3dS4-+!^ItmFi5F(XTp50b|hS)w*ENpI$9N27)fM#@&$8>^FJy}H)c1}n7vF?}YBf}2E)FK^<!)+CI0t$ToSG9yf*5xDhX9U**>s>a<e+NKt^)wTS^-x`i(S4MCg3vF#H9)rhe!J2Do{Fe~ERA7=Sw7`UwN?TfPuk%r(&>!W`&L!fMT>!#WylA#YV<xhD>g{)wv0;+^W$`hWh}s5U}I`q8oI;^j9>6eaQP|PkyAZu_`{l#<zXvR@+Mec?AQ-y&{-1S7X0FO4_46Q_-KFni7|hAnw?;=HI@B;DF-wlAq!+z54KhrK7WteH-4gTVDGD;3MHRcd$kt)_~eQ(G7Q+K7q<wzRu@z-?HxeK-At4mdzo)q48#(3?lJY1g~ES+WyO3tvWHr@-FSW!?F>Nii?Jr{CaTvW8kem~OBP3yIAm64g`hK^Xrky$`q<%E>lH=qdwl1frg-K<$Eg+SBy?|y!mvW7<65E1&ORal*Gel&s4!MAkr`lGa<KeI-V(?OQ6P9Q(2M4SmPXMOp}x~(em~TcIuuQf+5Cv+T%c$a?~EzE^!XgZzX?YxFm?%U-)!P}VuYJb(*L=p!+@O=jcb*=d7n^SHLWiuC>_n#CnkV@#ybfS(s?%FFcOov25N^;7Iia!8)Qfrl|t@7?KJliJZeP+;#-0l(1Z8pY?8MXP7;RTgUH>g?1lM2A^(hGuzJ~?-E28>8DqJ4s08SvVaIucA~fy4jV^V~s|4CXR<ixW(<gjdf4Fat+VB)e%i|7<2~FynAms?E)(b14VMaR6^#pFV80J=q0(8f1jX%1VkFxo8mo_C4v8{L~7De`Gf%OTUBV?TUiY-IOJ``#}iexg&4d8h=yL${5L4u;2Wcl0m)J7QB{rOZh3zAsP*In0TEoNU#sAxf?spnn=`2Vc;8W|<|(Qf94QlS8O)<R2&^4YKbPrLHzuJZ?m<uG7JBM9i`$KF#3f!aYyOra1ha8`qXm9p60DA;i@+^nkMSO|h!ry7jXdDfqcB>6-caCZ)+n1t@jgAi1vUQ#{OB+#N!fMjwOq{C4tAc(VRBK38?i<-Fy;}Bmll5=|oQ9`#3m+{B&Z4tqFRDheh27<?QjO6bliQ6lqb!ey+Eu<zJ_Fa5JgTw6QHN^Jj9tY^QK0{wD6`IO-R;OvRu|?)s?X{;c7qXFZ-xJaFr3wPPc(%w9<feeiqg)MG&1<F#G&rp%0^eR+OIsZY*5q-3x-eVz3Gb|5f*I?7195nXFOo|v#5xfe9M<5ZfrKbwE_n2pm)EuF1OV}kNvntNMU3zh3>{LK^=OEk!O7BIyTYqVXWkDChshj{e7It{J`TzQkAhmKFknQdPgP&=fv?46ojBWoxEo}sieq5RY7i84OsIQJothtf$Z5VMp&S(<N`;xjWF<O9v8LL7`hT^5aNPjaco;EZk-5|c5MbCp%ITdB3Nbmbuh@MraDi*x^vYVcp#kH%T&1%0-zqM5n?ml?%Q$>>qM#UFsZKh|uJthLYFPZi7ltc)sf;iG*keYT?qKyoCkhJnj;LhY5sd;o6aJYw4@rgOx@&T~y^L{=(EkSMxrNXw2CWKCoob#=MJj~3*%7xVR_K>w-ghs;j*PMc=*78=OtrDaW=Fobp^#SK19q)KA9qDg*2BM4L4-Vo!S(PQX1#K{px>gXuF)dHe__gPvA{h?d&uO%)(@RAgLf>v%gs=%Q!JfNZTF|SsNj)439{Qw%WwQc@=`zyE2_L=1h)=@3v+>mz0WQkHTqzPGz1#SO;|5@UwY+PvenxK{Dls015GGyYX^1tt;L#3fvv77Ss;E#$lGvx(VHBW@zCT$DiGxApO76Cjfo#p)01LdYnvsFj8%QeG5dqT!%zbFK9m&Oh#x|pd`U$#HkRne)mIiIyKpT7AW`dK$H>D`_zZAo5`|(WTzxbK#mp_C8wyOn(1#`qLL~UEDF?BBBQ(Ho-KeU`|I*Gw8Dpf1t)9fm!l)P*n8s(9^D_k)E*IS;Jf6+al{mLHi3RWS4v&O>60&K1!HNI;-q5xl%NSy4eu6{NB6_HlX@mvn;yvev&A(!FH2+L9JFPJ?Yf(Ahf`3{O(;CjOCYd4u)EG*JCOi=dc?r4J8h#6{3Fi8bi2n1pR1*<C9_ACajG*c%j(d9C*^k?)ozczx&)==~DUE-7Fp9+T4rCI#EHJ@|VkQ5<pVTp?rrynZ!Yp->5*ka!Z+c?kunytz#a0M>0sfBKRMn?{!BPgdo~IzD18S&S4I^8WUZ3a98~1ezV>Y-8JnxSi1j6g_uO^lTbt@Y+ChgC>C_DtdqC4T$xjFbbxspWwxJ>hnJ7LDL)-fdRqsB)t9h<DW_L&b0r&((hf_xAj-G@<J)+9r=Dpn?!$cyz4C`5`8vIT}J$d7-pxZz!sm+uI{#R`uo(l(xOT8^q`MIBW=a>e-Q<R?E+HUk~`_oxUwpg`<Bj-tLybhB`!Fi$crND=7Rs>%>18CKp|!7!EI=N2ygU+I$+Jx2u{MR?49+flm$={zkh%i#wB<MIkD=|<SC0$CD>ct4OG7A@sUSsAptN4)2)F{*fhX>P=YgglFKnr;&PluEsG5Wg^gwq&3Cb1)`BBFhtKQuB?I^%x;uM(EbOjL&60&hdc-tfT~Zw?AwaIT62(`yL0}J(?XeG}NZA7EtJeUSdbo7GdtdZN;;jC;Abp`{}m_{S73x4F*r7<IRcDM$lFPbS_A^)*qs7%~{^v&Ht(E`D+T)XtIH<i1@zlV1Pq(t9Y<a3+oY<wKyH=RH9<7X53$JE7FQsm48XC-b6MxRsb2Xkq&_*t<IIwG1WbCmNp^!aPghP*IDn%o?#jjM0%P7rV{!RU_`|c`J<{GUhI|fDC3uVSB=j<)obaLQip8n8_J%J!E6w|+wEP=QoKnG6vB21p3SBmJ>%boq%Sp<Gi_Q|-!iRCj%+c>$cj0677P{;o&XVBf>t~#RBDebxGL3*VE$imokTeKlZFl`aukIR&MMxv=<<VnA%t(8Vv#5_LdUZ*(oEmwG=v_NW)Z2f_<&rwsMQ(UCU`!D{ipQkwQjr)+83`Rpi-$mvf<hc*zye_!baW)DH`HlIIt^XT*{0kb1rPVe2|hKCd-W&Cm+OL*!MJ`z>reqC<2PvI<X2BRY9W25jLp9ItR`WzZ$hCqeflw&Sct%Qy5=`C1b;xCxPao`~k4CK~v!)`3{ng<gg&=LRzVGTt&c0I_T3zDU#c}MH80y<QJm+!PAY1)w-kguk(&sLCNfK!vUN2E$g3mECY=4xDX<<14GoENBANba&8s{L%6PkfP^o%2*8T7cn}P+qKoXx1B8QBlprTong~O5kF`|h^Z_Z1VaS<W5Yayo!WlimBkY1B#D+@SiC$7?Ql{}A{u3)V|4bf0v%w+RsJn@bts3!XLTon}Va@3$&%4U3p~W<6X03u>h<DH&4BWM4a9e#26$ItZX^{#jy<)=etPY%&Rk`SH5UFJdvHphk+M!ov2txjc0s>AMvPfQN_#g#<DMQw)k=DwTNk1*^<Vr;`t(GQ`Y|I<NSRVOD^keddnDnN8U65Gnp!)wEIu8EP%$&ePY^KRA5xhEPZa$4wNNRLqScM?0z6V1*>nO^QpNy>^?^l@BMH4lI5B{Cx+VgwtK!Y~zyz}ROh>o;&^uLHGN2GbmO%P;+ZXwyATRj$?Op$&-)5kTe%W;rhIHdo)6;KCQcH=01t?!9yNomM9vM_-+A*2M8ssdd;7PWK{$amfezB#{Qo<fTyEm=+X*ee9skc#HdgAx+qvLuKIsqWOTZo(8L^DTD65U@s?h_}{ocV$*qcrH!g;>O<?s}xoVv+IlqQH>IEtJR{@3~`O|!_k0XwlhRO$RPw{ZZp*F22}WtqsZB(Q<g-$TNOMgHvY}7ZBVqe-}WM)hfc8Tjj5``7-*vUxyA;k^R-2Z2GB92ciaohkXEHLP8=;6g&xqc>nLi7_m?b-OHJg^;?uM^R_u`q2f%Y@@Run2a;OV(4RUiF3OA;>2R~f&i})!korl%aP7Mz~lBb`c(Cek)ZD5)y<V436d}Sc#PoqMKBZT<`g^Dw*&Z-PuRJnOj9DYS~<wajxNU;|7TU!FbkY51q3`(;|9EW>0c1tFdL9{-I9Rp&VZr)ZO<upVHz7`y>j`qW@u}*<avq|L|wFmN7#ls6Nj@?7>tdxuFFujsc9>Ki?jNX7ytzQYHu1#SVyT9+)Ji2g1?kKvBsJLo|>fSF6;*qVzKUG3!(565i9pW(6{G66St9ai4e)?~Owq-he3ijg@%!sfMG?=M;^1~zqxQXPs!w}}M%`N?$CRI;1^ca=AD&u;*VAHWAYrqv`-s}hlvDx#*4Q8G4Uk|bQd<1eMPw;vT^zW^vhG#1ml_iWZphpDg)rG^9E=;o7;tG^j(3#6FC-i_ZKF+vk+1+Z9$)mg`!CWbq9-X58S7oEc>WKyWk7pFEd0TbU5)DnS7A_wZYXISL0t%RxG_obtn>deI+nz)hn?%uiN@GY=TsW_M%)iu=c=Hq?ykw=8E3I@;kcXTU<8$mQxHDt8Vp@Rw5iaNmi*V7(BpTrhO%PHU_6$9shyHDHm>b8Cm?2<mtHWa5<;+e@_km?aNs}hD(;PiKBw}jGR-?s14!oEf+$sUYI;sj=S!}G?8QM|ca^3k5s_@WJIa#)?0PVhbP(G&%7{(g>#;`(ln(*Qd+TF_*vPU6%_{^=%MJRHIVDBhJEWQG;AyLwIG(Gj;T2&I#o{Nl_tV@QiRQdCfyPp~APoqrb3%u^P`~s-_0q#}rV0FbEk5fswY4=(8UvVfq@qiD{-6o<iUmFT|IHnaHPp)B(^5wN`PG6$pVSOe#=>MmKX$ieT0vYOO{idA{7xJ3!o2|<^g=0oxb37qxc6&N{%@(kx6S&BtR5*~2Jt-^%&S8sW>bac`V2+i8xY>TMkA|o;Q#AL2kCq_h!d}nW_X3JvZKeP`-NrYj-4Yg=m4@RR9*A)jbxm|%jwq7cY4rFE!4g-)9h`UPo*Jhx7b{q!RH_cb6rsghFAz(}ly>pvWer>8SMwF3C5Q@z?K3@(wp3oF&3h(-iA)D@=Qn*E!$&2DMKomZ;S)>Z*#7x9_utGv6^?R2$J4~M33w{I4;DsuDLIy;uW|Uo^quGHUQGLzddSMkjT?M3W(C~mco+%Cr&^rO!(i{3y!v`0G7n8_B20(9&Qf%vR?L&b*GBkEcNnqEDK&D8Rx#f4?xHaGTgM8^l*ZC6Tn<EM=lx0`C`ZDaitXlVc^|wL5+m&5|20bt$0yvL|1*(;gq<XW1v&Az1S4%=YFTL8_3@!-PaaBFK5L6*H&gwmm`GsqF=pjO^X_`(AS;D6{^)n43=-FwD=mYTQxG01Vy8KpNi=iI-xf;0XyX1T=h$9qafshd@^1w|N+kGAKKH&5@>#dzp>^`3Z<Af$fRBc{Jrj`*#b3pVG$~h<jBr{FLi?r|#efd)5J+z@>lGI$=Qn!nvTZVPQPV1lZWQmQCUbyJprp1yQoTUNG#JpFy{%I{VH^)7f(Ht=H{gAc(DKLDILyK7<Y;IWoy`zp2AA0jOHr<yKXBEa?2IOke+Ln8yr;QD3Ju&A3c8})a#>)NTP`1z5X&XG`e$wp8gUQECc=-8yR0(kGIQ}n-1_=_%Pt+|1KBe=y(_;yio+p46k2b56|Xz3fRN@o96A^vqNw+2lc5YJMbJXU@q57!DdIzle6WJ*5<Vj7r7Fmd?@w}9WEVS}Eb5%J6Owan9RB@VK-bJ1b?%Yp1n@ts8}~r>9^PB#<~@;bu~vv>4R@jpVp%2{w)m%J9(lZOMq>H^6#)4ebrC}GmmS(*S|Jz;<;mhzza-kpAEjpnGPEy{2SmYu*$X#nwe{;0pW;bg@N5)!vM#MHoFHNa5gEHQpL1?j5FAE3(3OOhT31BsIQ4BYUiNOf_64nLXw{m&U*c=vbmSpw2AQL&c9Ba%sY<m1&$7^z=b}ML^PNcyvdn}Kr9@Xv@@H1cviKmyx`VKr)GNUu57?nf+`y6%rG^YpU6GON$ly?`GwkKPpuh6XP!<AHeNX%X5tzLtb&6C71>!k!cJ%WRVc&tFgf!cL!3%%t7WaBSKshJfaC4L=gki3zVo|1M<E8l(W`vS}wB#)d0?Kg?s(SwB+ox0+daOFvs|4+j9~~i1CL^kY^*)YwY6i=V?_C7P42mN4fO?tGZo(%JjUD44NB7^n0MCQxB)<B_pni8!V%1fIVTODhDe#(uu!LT96xjku+%GtXtO@{}LO<g7I2?N!6XwGBlnFtnzUl>^Saqv*3S`sWUS+GP=Izx?(5qB{0_|~QZ^xLp1@F27y&juW4x>5@{g}i?zR6amSw#Q}nSknh9F4uvV|TZZcYpU;`*)mn5c6b>ybS^R&__gArU+=n)uwMCkFU;7E+@$YYg2MO%wr7dCLKg@9L50{{FfuBpa|_<6r~8Psytl{h&kF~55P5nN+l2%x(AzqN%7A4fKa%oFc!Z4!l4*RtH)gL+M8kg>jb(5qj7>&QhIc=NWJGMT!bJ3iT7J}NHcM*6Qm$ut|_|V@OzU8OZk~Al;7|L5v%8?#<bU)ih70zVs^~8f9!Xdyh$J$n^6oOP3=}wvLTGVd}F{`<?xm=V~;3%{_=^(WCU{5i3_3a$_|#Kb3hx;J1d^9xm4y@t1q)!&Y>2pF&PVqmDP@^9_ikI>;*PS5q?o<f2=7Ypz53$I#phUXD6>aPedGc>=D3Nv%U6*lR%nC3uD`Q^Mt=JR2tarfJ61S5eS@J@<Qih`)E|~Lm_fYP1{@`=^6xO6U4tdUwgmag3a4d)Jdauxqpfn&_8f_Egav#E({c@dG%5YM+u_Q3mgikA<4o;FH{1QuaKnUqL^|wOnR1+L`!WOVjV6b+Qqm9*x%zw**Ptp(O(or-|>R5+}grGAsu=VJ1<2jp*_ux6^2^}zgP1IW!Bi9!j0p$7>+nzoy*ctB}>>25pQ`cw5A1yICyFeVWnAS2(7qteCCG6ewvA()8RQ`-i=bkyBw5}c~z{QYgM=s?HZJbEHGK^QvZ(Mz`=yjiZL)kZChv9Fo5Oj@Y2#qNzPOHo0A99$W3YmbgqDw4h<r%Qog3=qTGA-_X>0t)kPiS|H(Wb8S*>?Oynp8MfLH#D*<iw(YA$2>ri=JRn#7@l?j3abzPEiP9U+PN*w_cBlzqbnJ`hb5y#va`oGZtyqwT@c2s@^;wc!?Y|{0&!%7sV#-1|n{<U?0>pX9Muj~#)sX8t6-1xr3_sETj207$TnZYwRBg|v)C}H6(M%NHG+@E+T1RGu0YN2+}jAAypoUmm=b7kqx<J&ypdS65IABk{3ah~HUVs)0f#RjQmQnSo+KxC8Yc7r7!if=Rz@^foh4l9Z^@j0AUWs@mkCE^MNQ$<mV(I@%CxxpDi?5T9v6e+20l0J@`l5Xo$O%2|Yos_hd6*$o>g(*rgTiZ$xAvZXSI+{ds|1d3>pTT8%YK>^?r7><8;0VU@-KKfzKBmm|+ssXsH(1cFQkYx%39<P){!@gs4nzEeh+W6<IcFH0jE2;L=rVHKfN)v6Oug15+w(8;o0({|Qc?bjKHk4M7~Z7eCiRLKP86#Y0u&Ijl_AxuvBg3$)9wUtqDphO7YpIElH-RZTFl-}?udp;%yEjH;%u3cC#YqbZ<N(jtgzW&n-4BTS?zsjUJMK`#z&PdEfo&acAmhDWPhF0vQm>Hdm)0&A=v~6sq0yK@W5#l3TS5i^S3t%K;;8k9rI`Ez+I1Z`WY{s8lo<Y^K5{gswI%I<E7xF(Xtlw1okp)5C_{E1&4;)Q20koueK%71dND_?JA!g0|reH1IiZ9)he7QU{j+bD4XtZ8BtLOA%$-}S50x=*yQDN@KzoVRq92Dy6Kpusl$tCGm=KcU6Ir+=-wa6637!Fk4;W+@;`?xFdxaA1+37rnt?jh1tdc!vPtlfc)t1}>g`G4#c*qjJ>WN?BR-U?3fvLN4elRLO!0drVrNfQGz|6{J@|aeWfB2?MyBT{MnkLbM2Mf{lhj3U{PGSXa2{{M?lajuLl<&CiadE8y*b99KoFc!Jmg|zA9_Law%w1Zx4fA=McfT-_az~=M7vAS^>5`%QB?KC3U8+zGp6Pl#LDOnb}GJq7<P5WH>T#P4kxi%2OnGN<i@ITQW@RPWAAuu)+z`<;vu&pUCD9+!n4uVvu1>h7M%cNEuqAz4&|P9W$%rq$HJXGiw`n;m+0eP^LMy}ftgMWrCBN=uziIMbt3wQzBXd$$E2|@jCkgbE@^DTG;088uh(gHB*%Fu$AZyM|3m-!FE_qvU8s@0pf38?j&dl5A|Zcp>|V4!G7fH={EO|8FKucwkQvoaIi5Pk=%1A8Ri2X!jVGE{Rh<F9yf0&97+N5KOjMpS!wf!Rd-`%C==)>~jvnEeePLco3q^?ZOyXM987XDu4{3EFu|T^ptq;nkd!@|{9ZV0(DBHW(q>-Xhb>ZMLgP<;GspADuMhHG`^`65u$)yT1)&pFmpzC;wfwAMVMIJ@~b-K=;x@X^Td?3(<(mSX@T6DWKUYA6y2?i7vf|%G7OEKfy#kax+{F4nToG?p)ky{3U1@UmEQc~O<d(%={u4{W;nUQ%4;07*$%?Hg<A#+TSTB5`JbC=4RUWAsK{f;cOS#cPy%yk>x&24u&xMW$ka!jy#D;P-WOYapXVtLHeU6+nVhJ?^!FbAy(Q$mBB8@`xCA~~6`F@NOcS#lKhn;j>9<3~^g%Ni<aKypIZoQ5a4E>7rnj?}3V<FCrB{^Sr4A*=!^=pb{Xs67=BWJ%vgsTUuhc%XB+v|wroQ(WTvRf3CsdxV79#5gvdEdbZ<!HR=YOvDzU@=43M;E!IF&N-=fTw%JXK2a~q=2@{@E9Y2a7Id3v&h63u$gv#J4qRk`sCQr*{@rx5=BdGBMWd`mFSStx8gCVD{cAc1p?B_`d~QbEN1Cw<Vu07>G97a*Pgui>{|>#O;Xo*$I3QeUecX6r|M2T>!=qd693=A&4ETDol}E3`!-iL<yYxaQ)PD6M)>-SJBsJONuBxB!CN_@>o$U!NGF@7$&}@)uJDJr3+39i0Ah<-^dqSGR@J$mc+<EOvWbQp;0Ubcx;W5(q>LLmIo8TZxeCd{{m;`O(pUr4Xl|IRXH*b9@!Gs{-0WoS56wY7Pj=?9%4eFZ2A7vyBD3Q;?!&T47N1ktL$k|OS-1?XslYYBSr!VXwU7UtgELp)=zIZ7HCT`a08r%s<5HhpfqN<{ev<U~eK!yv<=1so;QpIavcifQKAl5Yr>2V&!JzylH1q3n9V8H338HDtw!F&+HQ*t}P$9_1r$m^ft-v+jO5y^WjX5APj!&%5N05@#L@KE$1i*a`rK{EJ4cMy3KE;fUNzlS(_iuJHa!ZN=Xcjbp;Lmw3k0D9_~O!Nu4-DVQ4-T*w}95QGgwgmAQ?k9SdESoE??y`<ljOFDyQeulDjO=unN`z>3ks}qUAuV|O7tu2VSU!WxPGOW)vYQ0(#OE37E-Cr^Lvko{bO(8*O`DGy{UF~03*sy8R{x1_9sMK}U*!P;av9f=tUv%nMi@BxlD$49@be*gG(^W~hmbY<Q;f`aq`lZW2f(!Byu*}X-z=tp-V3gZ<}#gBE;wf6JI;V&CDOAKRaMr<II$a(gNtCE3zdEtdzi^kQp*q-&S^^z3yjjSJR>}uM|%xow|L@vY;3yshrw2=vXk(5h^{D72YJwd0&`gH$wXC*FM8gH{9<?RGiqkH7n$lLzAr+HvMoaXE~h?WI^#x1x7R#E(+jk)|ImWa#dDgph50I+0VPV}itPmo=4tf4yg>RY1~S0>`<OJtAPd0V<(ey@B7wR96|V|EXyM=m{S#3q{s}R_1nOS<XF2=j@<kPnhz7|js5#%C@Ki%Z3;=~UtKf)S6)-BR9b>8~vwLR6@|!W=Lz!e{47f!T()Fyml#b|&!pUVqj}|7GcJa||!FbBb%X0v^O~3NcqV~FSX)Pg8H}*DC!QPi1Vd_xAqvy*(3<(l}!D|ZAnW_@aO0Chrf(|H1sHKLoA@fvkdb;`c6reyjtipU+e~X!mZITPY8Oq3{urG6mS%{{Kqa;dQ+XVu+zP3v*)R(XZIiNn0Z`YH7wNlk%vn)MQO0JbcFcqX5&MX^N;X0v0qxyP3tuYN;(lm;{Iv;)7_Cv}1l@e03gZ`qO&TUs#0m<4#*Y{2K7R|w>p#?$G2~g!z?G2*`rOn{sW)Ik$JLz{vSG1n{X6SK{l!`>zfO~->Z~IOH0se})zeNnSd|Qa*;#07&D)n9R(TO-~_npp&Vi<Tc3K#=K8P}Hsi)&oFnHl64BHcE$Ih6~^h4$WkR0IIG@dgWSf(L}p!e8)(eTNSTn^5#iIM_G<g<f>*k_)80Bsq~;b9akVqf>u2&Z|T>nh}qp{%D6V58E5>vC~GH*3fLuo<Cn(3-=HP{dQhI9U>{#`^|wqPXOos^>B4_FjHh+=eDx#p+_LV$pT!0C#HQgiiQ33EUb!0^xrg(Fs$8d5iDa=e`0zqc3s|`{I}o=4~R2P%)}178N$efJ%~{%5n>d!3MK!aw<HK3R>1#+=*9NxcKb6l{4M7J3^~n-&(nHA5br1{4tDLpgOYn)>$1W{`N)?_izla0rPi#zivjqOUmenobX8}6#-H_W5o_GpYS}YBjdTG0SzzabYpwH^Gh&_qW75TV48YjB&1bdW84<>|BPez81J3Y8?_*DS4ml{1;>z!k_$r>FZ@aRGC%bayh7TZ_hB>f==$oEDZj|zJvX7Zd`ELyP{95c3mfiL{qe8dp0VI}UW^KfN*P-firsi-Fjj}*4g9eWPMB?@-&cKg{E0^5Fm>d&s-29GAO8&|V8RuC$XP<aRm`IW%tw@d#FaVs=LsW;kMbU}fR0RbF;}@-^wF*6wOh9p!vo<B9$B`P!d1lbb$uTIB9}tNbbb2#PkOZvR6^#u(1<4w<{YhwhqHJ$FY<~N+L3~6*okmEFDiI5Rj0($aLF#AlSo*+P312wo+Gj<54t`umvirotenid$hBT77Y~ON{504r!X!;i$pyGsOKX`D5r3Q&Sj0^>i&S_IL!64HcsIIFlU-OVQ^l1*66~JUBKj#!1jnH_+AJiOoP-949lTFWbF>cT)^1<M07sE&`d6KhNHYj~G%v25@{l?V_ByqY;oR?Te8aG5=`k{`sB{}i>xjA33OfmG}3okBH!PPpva6QF#_~1>>{U0EAvlx<o7zE2(oG|0>Xg(RNa*VWw9G?wx_On4n1o+z^LbZpR#@|4EYj-inGJXA@WDvKe04O9Tf1g~NQX?o$5CVrwvbiQh8IHlU9Ww$zbNzg?9Tnvv!=4tafv`e5yEM?D?>Vq=kOo)aug!jOQFxxR*Otf?N*{sFDPXj^+b&yJmgrW;s}bf$$mEbAr5~9BgP2;tV8P3Dre%?u4>D2+qoAnxRk|?wlfnF|EQNC7%=2ljLJlGz6++`(*@$i4o;I9=E{Pd<##-TZqM}t+gY@fF#}HxJ4Ca)BAN*QqqOYWJ%)XEHdB7mTBaDnjVYz|F=X;SpAJM4}oI}wAU*R`~y=?9yR7l~hqvr)grfN&;w=VcAW5xy+3^ax2=A;L2ldLA{aCLVbdRZ%np-=Em@ybuUfDIttE<pU;KQ*Qe82(41auxN3*}*#cU>5<{N(Z@N)bHJOvv5BzyM;$C1WIsZdJd4NN%9eyczfW=M|MzR#MO%vDq}{%aiv-VJ63BUuO5imc`<MFtI$)*ICwl`S_2b?#7yi*4#F<U7R1coUqA4ZAGCrBKHq@UpK++{|1>k$-Kc`jo3{pd`olb=0f777Ig`Yf@hE=6$ws#C<v)CCpoqRm7NzrYq;dQNsi*bAhiSLX3VCw`ZssL8e@p<^9;eCTTii<ibLX1h^!!yvQFY_`dQF=A<ZxQ>rXUd8`rmqWsZN-xe~`Mj0K=E{EkN>s5~bQ83uaHtr85t)uJ|&Ynvd$eP!7V^yHh<N!PO#y(`#1Ub|NUd;eG?I@zA_kie?^Af)3QuFw&WZX%(%!xD&L8Rt<nvKf6{~iO9)AGc&R4`%MEU8PLnep6v%TztIJhx#BzgyN!s?-GL3guiJ56=MTe7mzbas7NQ88z<Y>vX}h{Mc`!L={v3DpzV}4*I9MJOCqL{Uw9peNLT!0jKbTl#WS=d&`%-=*;#{312oDsDWP_f!f6JWq!%um11i(>Do%~p@kmbcidp^>n7fV2;S?$YA-8SQN-omd_qgcc|jf+uH%n!(9xD=`dDhTN|pyK<%b!crnQRPP4i=%0YKzMj$?Xg)`y6Ok@p5Zvh;c(OBtHBG9>XAii%J9;IwXv3`!r-TyWEBI-)C49#@GcBd8>|wCn-m*wU8^5{W?T$rsup!M1zy1?s!!_Jm>Yb6;0@<6(ag{mHDK=U-n3Iv<xYeozaI>X!-GYIK>|qvQUVs<K<1ruPT07hC}3@~VQ}GqaR6oj%mR(1QkfOa8vuN+P=Lt2cPb2mFbxcFVZkDyOjb7*Q)5CYb%)F*i971KW-&WqFc7=wHkFBF7R&`uGuM%f6tUFh(rZRWHA(e1cPM{$Ml*TTBVnO}Vt$%@_g;fAdh=s{+~BtsBZh@_ZY*Vc?K#)omG{RUE0No|em7~c@kfbIoXLrN$&~o)%`Uo2f0ZguzQPqreEIzSyU6mrM|SBZGRCSxdF;5FM23{=DeqW=3`!==S;GG+Mt)i8cIXIs5?NO8p?eNJvd5I>yg5lFE7jz|2}MG886Wp!=3Hg+?Kv6!we<It__$j|^0IP}j~_$t_bz&S=XQx#QBo$AgHxU>6}xu{J-Vzo2S<^O#n)apH)dw;9E;WDRdK=<Cm+Q*WY}I(V1$)(=bY>3>`|&%MF)0%XV~O>6DOHSS#?8p&yp%qBD;K8z3BWYjah$l@t^&Es<{zke>ZN`R@~S`a$#X7u2qg_=0a6XRx1c*1ojh6h^j+)b>sk8b-N4c1192VXY`@bF^pJMrFk*+TV#mivRo3S3rf;!o>by}8T*OAVD?r^>)au0>lu_*lFLA;^UU0dv0y+%-eJKY-?Cs4i|MfIxhKLghzkk^vqLkbPH9rTq%|p)Mqo_OC`eOu5k$0sSSg8N^@cQIW3mDa0Mg~x(3mLop0mTEK6S)<m4Cv-y8N6lp^vic^VC>W#Hn!{8v?N`M%t}dt-u5hf><C>7e<Ukv&krF{=3h}DfX9wdR0Y51ze4}5345FUJWzS6dO_DJ=}w8h(r=^FIKU!PKPCk(4E*(t(==BtM09JI-Te;$<Q{<51l+aF?VK0b@LQ;R)eXEHA%)QFxba2&TdN;P;1q!`1g(PVyEaJlh$+QZi0e8+*6dy{TKu5C9xMw!o9}_-zDX5$WSX=HfPdRVS3V}D!JWsAYG-PNrO^}V@<lKj>i#kX<9vbU^{zCH58>EnPcAYnMx9*rVIztY4YW)wbxQQyD(`e1xykJx%JJOYVJ7$!<{xJrqQL7S{*HxG<QCI?yaa{!pNl#sSS-qqqf88^j^2cy%t5q$oi?;nBQa(MV9{3_ZAirRS!y)SxCz>HJy!v4TV-$HzYJPCw<K#8WYkEX+8T9sefQll+>}=Fa{415GX7-P*`wa-rnw+KevDmvhK&aBe*wPKtaGp`ArP~<$Qo~yP07Ki1&c$d-w5<9>wS&$o2cBi8VHV<{6ID2=~2z&m$xx@5p5QyubHG>6YoaN-KJ?TS7P@O*(->1aS#Dy5^jl<EQ}Q@3}jL0342j+4I96d)-uW(lv|pB?^9hMv-nu3Pn&9bvjVyV}3}8z>#J&B?`7usYK_HcXaZ|=CsOSv(v`B<>cUUT`_Jz&_Rx(TvN<OwarNZ#4NfhMZ0aO%;+5eQ=+IO3p>`#{H`&L&MeM6;s(_z5J1Ebw}nBkVK$bI-Jmg?olS*E(lpR$qzUnR5vu@EIyiy_t3xAVx1q72@m6$pNVJyXZjO&V12Dj^pJb~6GWZxrW5<5hq%u&qmzSu>(|t`!)AC9@opO(4H@t|4A%A8sv}3oE;8{b{1&Zx8c78rTFL57-!+ET6i*TO5sj;7fLt>6ny(cTb6bDs<IU$H@&~C6wu^JsD`X)6RO-K1<hrZ>8&>jAJbnd#_@w3<8DE+x^8J%mex#r;e)|!jZox_&RQ6~+FK|+F1_pdW5vn1n8h!e-8JnH-F){7ob)VTf-Ahg!J-5wuR|9;#L{*(LMx2O<)2tg!*5kx?r0#vbRB{ot>6>J=Epbcp5uTDS$5J&(fSfB|Ih*WhbL@i`2^MkYQWi&Z7DfMBQCT32$D9A#zeJs>$=s;krVSZRtnnaHR8i>{d8Q6VzkT5_bJyf>Y=~_#Jk7kpu2tmvubv7KG&4es&u`G*z>sa>X9L7$JMNP(mR7AwQTq23{A@u}?rNg0YM<*yujrqAS=LLIM8E06ZS)Z1!Gqp0hzOAycDIo&I&n55J6bHxGi?2cVr2l(uLGQg8zPe%@bp0GNEZcKn8aQT#JuC#FNs~Pnz(95co;ZOF_K+aLWvRy_c`{c0qOVRi?+cSqX+dP!xV(Ex@PHlD4Dfej`f=I&^6d6Cj-LB_*W7(<t?ZEbx&t#g|H^#S&s3mhM`R5WgEN*pL6SK7%pN+R7nsdvqtQ%UHk<#r@@;fI!R!<L-mWvyB87X_4%u^t{ZVi40tNO{0e<|^F&@mf_K?l)0&UVHS%L`LDs;;uQiUe8JbGDE#L~qKikvU4bUBuTx=5ErK{Fzi9x#Xp4ECG5)@=?a4$=$TYv}6sJ$J|F*gx%=`wNv<6!Tbr2V!5!Vxs0fCF@`{3=rcsIU!8;!6dFaR4gls0P2%NfXTJF_s`vb>&jyZkJ^78nV3dt7636lmKQ)lFnFX$x^^9%^Q~e>hAqbT_#I^X33Q2^e5`!CI7MM-d#`en#_hF_NSmW5b&5mt7XKlLHhU;TtcF<qKzgy^hvRH(w#JjVbm7(~-&J1BTJ6m?l>a)XUZW(Y&3ZRIh3I4+l2H;oi{oKf%ab8>sE#!|B9A@5`a_)BzvsRvbS9@+S_d%%Z8mG!Y&Hymc?@gfTQs4OMIfYvaDnsi*y_&e3+O^q@!+1dV+HKNL56HvYZJjD42?z;JtkUievUhb!_k;DG$Li1A#q6dsE54?G!dXF%@1u44VTZH8B2Q5Sd0&Z0}xoq2O6*t2Ry(45RkxJNd=h|1jvN24;oZM05T>TGvm|!-1WtAVvH}U#*6;z&Esu|0~lun`8h0{?Dqu=Y(V+nMIhn@ifu(c7uMHTbOkWza%#0=RkTB23I7-Q{9#k5?@s>mh|~iIl&2kx{51Y@G*bH{BwmGtLYp=V9Fx+W{nJm2aiWN{J(e%@h3%P4=b23iL}6`(hFa@W1qTO<GU8Ir>5TR)CD9?VC`fF_{;E<`ul*)%5Fp{PKSfY)Z6X~W5)l#|5t@pSkXU~P{l(#|d}>k8Fn{Xx3>%*S20AszV9V$uvKRZ7-j)P}pBWkkqIjrOc<C*Y00f`_!%zSmAQK6s;b1Tl$+9$0BtIl#$WqGA1<8Vim@r0E5DPKFfHMd%00RUtGMfefhJm>KTXVn9+=e0kKt-<p`a?USH#F2M#T5Ei2!I6|7v%Gv=dw*aXXoMoHP(r%9n(X<1}i!Wc4s(77RH2-kAf81oHW($%mdg$i3&5&##r*V$givhA#Cgm1;~2vE?Gb>Ys34SX74{ivxd$cTb=Z@M^CGxMN(Yh)kQtszujN86N$lbR1U)(FVHv#?YG^b`;E}5R`5`Ddz|+<bzZO^F^+Tt*w59|k)u$^uv0lA$be12aI3Ti_}>v~@Dy!vK}5q(+UBZtCz&5{-ImK%)aYQRp#^&kaBzRSDd}aVRkuY-9Az*ShHR$Pu6h!DA>HXbi`E-jqj#Pes3=nE#9*JUcNvy_aAy8wb79${ePYYZ5dJ%twq`g9M1Qv<=Z?%tG@O{1RRuCqPFs3W!EdIY@-F}dgDtzGTh@6H4?x5;Uu_0;8;=QjXErukScNu%=lyLW(NxM!E=8A~CjR&>1^^Af72A&7mfH->M3(|>)XLG^>r@kO?M190RJck?GJA;@w=)H0X=~!B6?bA4lmb*CE))T~^`N`1$b4u7(Q`En@n^H>L-Scaq9(_4G51x%j@0@+T#f9jTASlMTZG~}fo+}6rs1|^L^9EmsL$7cBp#?}f>f!$)dYEWg&kUsD`RWdSG!OQlRc3Rt5Cp3K!%KPrY~n;h(b~!AhEt(+CeiXlBaAuM`+QRh;YvaAvOrdDACZD-AQAjbVdjy&`BZHhx;P>(0ZuTyx6q2{dm+aQK>iLnhAr}&m)}A3*01gSFI<zaOfC^M5TC(hn&gh_oNnXnnbfZ-4JNJuI7Q{DRVESgMkx^8twjHs1zo*R*M=w%0w9d8$=@_;y_sYr{s)K#-{HPT#-etHRF(d@Eus|(*n6+_<l}E8)wGdYD55l(C}kP_WEN-Feeu4Y&if)GkHvGh&En~&cHHZ3KjGUYbTmgGy0KYf1d-qLgmfbIbFgz{flv3(;ihfOQmk?UuA@Dp&$EYe%<Jp;#kR3$$3O;Ae|q)EE+3R0yrgkeYMQakz8V4PEeSF_0LpnTsv*V)AK|M1s75ktUZ4L&chH&73;&8P$Ip-qt&B2;~M%Yzln={=+rmeYO+F(7CZIIQt63eSTE3|cME9=NpR`Au_nEO7VHHy*olT1z{xnPJ;Mqsx=;2HRV;Nh80^&%gRQu4n<Gj!sR|JZAj3RL|M@Spn9Pz%a#G7}eOrk(r{X*2Njj23mF<iBXIdnk0gNn{*j<|<>=B`!J_uON(>tB1bFJ8%r7kwC?KO9FICa>7*2Fc!qnK(Y&Eeu^ycbL#M%6iOy4;3{@!`^5vyJ!2H+>icv9;Lzy{f>YCpfBtL-jvrFo@_L;jM4yZ46T!D#x|hSTq8Y@wQS6WHB6$eAStiU2Mv691GI~&JhR#B&Wv1bt4ofKYS5TDudJAp)Xn>#T=y9Mb8%|5MoQ4yrQ!{=P7FC0q;5G$QJvV+fl@*kEz>EU3cJ4*|(ZWCKYGhv}Z!syF(IBe0}cehr5^|J~wS3X2^dUylBM%T{n9saf$a=2)-v~@gy(LA$!Y43%^j8vrK`QUvDmGu4sgH)yJW7%qi?O@WfBlq0E5qhAS7?H%=->-Kn9UPjAr8n}9y;5mV~Wzvw4UlSGZ;$gO>74;2;Yh{W9l5<y3STi1V?ZuQbnl_(x7;*LwLV7=ermjSt-Y)9Fq6?kzUXZ?8!eV&j)p?zWx3-TTa_SwA9KDM_}h4!u4MEjzjqJ0<C{&)6BUmT=LX>CmHt;Hu4i8b~0W`^ITeQqEB^5U>)rM%V^>%Q?cA0BRvcb*}t!WS`9b}V!qK&N_A$eze$SBzhtmhu&Mn&UY?GN<4ulXN;K!SdmOMrA>2WK>W&LntT6S~-xM&GFjSnq-CFgG1h4c`jXVvwkey@NXGJvi1tqX7Or-{n)=UTB`Ly2NA4?P+>o`kIWn&olOI#QS48<arlKECk3Y%yC!t=_Yfm>GE?|_CY8Bz+4`xJbPp_&`@9l;F1<;>G+=~I9UKcV2V*mDqyxQ#W8+K!FB8ZlzlI-q#k+Id+L2NDXgz_NH)I~Fh4q>kI%!@qi?L`|3xBYpQQ@;y7(ja!G}U;46_|gc_}1-c!D#zD7GT_I1O>qYJS+7mppIzt>q&`N<&g#!;qTe|-0PgNIWR`0B9=~(n$fl*Ig`HU8q;wZqC$G^%mAF{OZpIbXv_@|!{>~CR&&NT$nDKC%Qrv^R6#Hl4Kf^j9<}VK!78u!$Lib>jzi<%L<a%VH{|Ah*3W=)nt=04MoF9FzDBH|-vicpMx}kVsK+znW3-%)0vk<Sd|)#WKatQQca(-RSBh2<KqsLWD*U5FH-zY7xe?0EUW=9+|Isw!=ol$;@K~(_j$*(99JIh%UTM_3^3eo>LM2gdijwHf^#r{~3SM*r1D3EVs1V&!?nGB8zA7D`HU7luTdD|yDMC@Ga_yG5U|}96MxtXnSv-JpyeXBZhzoSz1JZ?ib5KZ{%~Hz<)A)=PUqdh|SmycqA%^fMViDwRg!aX3WDYF=okL)F4cUm~Ik^{Xp-UlPiUn5qW}Fw%!GF;E_^3Iw|8rpEHD5KAk|btj>9@=9q4q{un?ZlyT{9G&a<L&QZ6tc-DpB=MVjyf7U;r8ruGaDw453Dm#ay5*88BW+T_>h$nBwoXkPNMm)L>d93*B54%;JVynXqFUT!|o|4(du@m0&MEoCwebk%CAkwn|L+4)Y2Y-A8G;A2@_mlg>R(i`q#932e6;89YI<twCHlV8R}j5<*QBugM*(_*VFok(2a;aPfgh7KA0iNkuG;S4IUn$*$I6U1nP$b->Q`m5%#b2&%iHwg?DT0Nw+h*;}K$6KzWPA>q)yxBksW8*4?9hGjlLnZ4CxBm=8T4#xq}?gKeNBd*Pmx$u{&^Z!?-Sa0G+Fsu|19m@o@mZR*1m<ct^_(RQ5CL^#iuUkv@SqFej7>+hdiUulWwVNk3`(euPZHDlW+I(ZH^8+tlzzg<S8t`3OXU?oaig?$Nr(V2ku59^`*1=tIM>%v2O3fL9DFyT4S|e*h%w4Iop$UJ6hpERVLu`1-A^57#cJsV!3OZx^K$>PoNLj!R8;ED%9jUIL%E^#0$m4JSj&s6!b`OeLcv*?xXOAfZMFLB{>UM0h7q>7sbdR5@d(j&2g98@gftze{;d>fzYAmb7oXJy}&{mP7&>{A5lZX#YMI^x5Jq_s`IXZ<I))HvRV2Dw)S>q<rpi+jQm@x|F1jUAnYR!w8$?VN*<@dpAc2@%PFLk7%%)G9C)N&*ZgH3(cztVwr*prQQ(wXToOaR3a2V2}MHtiXzWy#ELk-DtHZqlm~*qE{_aNF|zhb=X1V^`rFyAmAh4x{+!u(GRgq!G=%jZ|hWXpt?ul7mP-lb3%B3i5f02Pogdc870|eAdl&j}}nnHdzbm9qSD&@(iYJ;YyAUvD{qiN@5&Nr@uiv<$Bw)w=wRP6Vpf@U_-hMjn+sP>yODApC#FS0sI_!yS<fKX!;+-2qoIDI9B3iwEJALbje5z$;H{K_o6NspnFC=m{?F@*7tH`!<fq3Ijo-Nn5^Gf2^wR^3$+)2Y96u{=pd0lv4KP?zJ`txNrt3aJ<e1*tR%E~BNV~-)ym<X`kG|xT+B*57R)ge)y(!38z31KG&6J9Y9Lb3Ns1heJ8%dXJ$;K_oW-#JO?_>d5vYpzd)`38G{#@g0JImqjq+4awC3KzdN6K$CF{uy5^S5&Z->M@v?{8(22k>bkT9O)o<JRoyl&ZQ-*2?YN&yr0m8A^L-s^}|Jv#OtR@Nn_%LtG+epCOW*DCa+eNS#1kn2rFsChD|>{%<1ypqYxkckAa(UiZ?kBNu4R)#;Z>N4^_Z6R+t(JiIF=9Alq_loC_cWd(+f;P?-S@?m=>hIybk#`LWcA8=QpyApOMah?;l20@4gom-ledPZgV2H?@T^ft*;lPDfzV#MM_wO3j{K?t{F)hD%PcGq+uIGbq6^TR}oTNVR;xS}ZYJWFc{lUxxrr+35!Qq$PceQ}!%bhAJIG<lxlO<UXaYci?<-Hoja}v;6C&>gTq8xib&F)_dM_1p<fE0WN6_@)hu+lt`fmXD1Tk4~2!PuMjwvRz<2?}W+_I8(8``@je6FNWmDAXihwKVh>o6$Oh&#pHhD<anr%G4g%5-!44+8r}XUe4ffi+8my3kdK7T)->MR88W4NVgO?>^X2R5r7HOyrsi9&v|=4xXzPGBCS!Z`&Il2tRMr*KsB~ot~$A-IiMGZHwcq+zktojnN$g`;Py9D+|7gW4Bv5$qE5YZ@LE?X6j%YM78IKuh}Dl8(uQ+oPewD7&|hyvya+4_u?Vf4e}s=E0uc;4d#9;y8QT&JH`{zEJLP?FwU}-v=ilrlQLjP`r^VV^)k9*{hI8v)7p|~dPRj={Hsqfty%Yp^{z+Ozfl$(3a%4YrQyfMEj1z=GZ^D%-HArJI0J=W_GWSPNz$GLhb$;QD7}Ig)hP?=BWFZd+I$|wqprqZp70*ob#7F^hI;D?}!J&9c(fAL_qUYz+0Z87CTJ!<H8mTYSFJggsIM!;rGeD>M=Wb0gQke;}NK<4cBK~w%$IQAZzwGPF#<c#HBHqWb$@~ieb~enTFb<@yncaG1lm$=*<&08apwml`7dThDg%tVU!F3eH<`Kqvj@M&m>g=r>MD;{POq#j=NHSjnRWKJ~F+B(J|JPDA7e?$-``F%y$Oy)d<S!PWu|fi+lPCW`gAaj>@ILUeD%NPEKq2;YU0ja~kHgO}>2=}D!-1BV@b@F{9O(y+XvC<g5r5S8ZJM&t`sJqEXkDX(HIlwnunrRe?UN7Snqx0{{2p~49}`SUz3#GWKZmegRkR%H?a5_EZj6Hsr`RUy9-#^}j1(|bm|NxVjQE&2qla`WadeD)iMrh;%H1&ZO9=ji3YGe30T?7928WC!f!eBX>h*ae0N*>S7pQWXVkAqVb~&v40o+c??^0qK0eSuSHoB(!ck=zuC@u(F&6WHq`L(;7vJj!m31cJd8xEa_`k8{TP%Xcd#81qYW_+FdqBkW}3bUS`IFE*4uF4rNCQn0GQUt<8uLbD1x;9qSL&>q5jMlkgX3o}WrseGs6<c*4)f`3_I|m3V&H%3FC@Q9@g6d%?`k-7EGqi(hl}$;5hrB^UVM6E~iwG-k8$Cflff5N2JU-g?9ONAqShoK#N>K+@(4W*6kgHOxEysl&Na&MELbHQQ(Zikk{!QtZB%PTR9JLGOluKU;4k5`#98K81qZ)I-_J=JM;DSU*JPB~8%SzUPAmHZ$GLQLP>b<zlrr;<VDLXa&P*?Llbm^*(<yYRZ66XI^T2t3{bz8Y#@z{#VC=fxi%yVx`^Q2N0ftZX8g$$zQ$tPpUn9aW!<(|?aKwJW%>v}$7<MAW1#Xgb+)RFO}WXbQ>UEM(jO^>|LbJ`)XTMa^IiNO)`8EXU+$!`tIx=D7I>GH?6XVlrPyW6)s0mI-tEu1-v>F1y<h+sm+_9A}eZ%uVG>Ao;*S1qqBNhPtE6@31j3W!%;6=CEktceH71q*r7rO+^h9(>2~N1RG`lvRQTXEd;SelpC@lLx+pgc8<Yca$%oN8mZ;opFl~@~E@&h|(v1L>|sGf|tvxDm*$)SCp>(=chPrQM^zJ#{iu!FrAzK_$P+F)MyDt!Bo%Hlx-%g5%lPww3=-o$4<mh<*SgAbY?VH5Jy@q{^cWPHXK(vIQA^B_66c@Y09)AQ~;C9U5L6juUPartk#9O07(q9d?9sJTi4Ywbq$XcvTrbG;L^|*MR*d!{otsZjA8Fl*!lStes;G-)iK-FB(L{Op=(=RugQS+Btpt0DcK}g6)4z5VxJyvFANu~4>Zr&*PXdk0*0bn$?NHJ-Gz@}UG?V!-b%%FNv<afq|!)hBuq}aOSy|qL-?@a%4I!&DNB$SfXMs0+PfP~(v*Xd?&iOj;&U-ne1o=1@ew!8uch+kH~bn-K5ox^bBoOCU-8cxQmeJ|b#XW@h#cRMVv1*hf&cvIJH>3=x)basv%HYO7}i|}6aGH}hn~PnCIsN4gjmCoh1U+Kze~JXvm3ay0X49LTr?d3X~YST#)ec1DVgO(p=NnN4Ungn(c|M(E+C6uFnY^~{taA!CMh|>O>F7uhR(9rQ5jkw$!k_RpzFzlh+~~?{5_i!qSQ0kjou^TNv!>)@wA1kSClIji4*-(PbO7_Tm)Nf26O+dWR|jkB2HeGuyZhI)vBm&k9-tVw_*NaK%lEYC`G=Oq;lkT-e*TWwlgNftI$Nn@aIGbfGu@m36K})&+EoMfH@vm7y@cdmoW2gFMd|hA*PlA3o+djEaM~M*TdsGzx<OiUR&Bw3)my`3pcv(HtWCYQ0P@I*%-F;#1O87J)>&G`bccNO0+Q`qQ7^lz=tPwK@M0z#zZMii@A1riVW&jO~*yj!y{5|7qKAa1bj;GQtD=jly^a=XB6b@BJo`7V=DUq%iQwUADkeQmIZzJQiIewRwW-E9xcQsRON5N&hM-+xl%ON4omB{SBDbAw)JFE2177+f`^Yd&n--qHWi7HX4B!wb|ToFEdkk^-C7s#^sB4mcSu3+$)`)gWjncKp3G7=qYff3#U;Eh$V82xh#FMzaaHSD!ncOUb-Z2T$o+ANsN?POh+D|cWmX?blDIWq3yu)5dJsS`H!69}dwjj4&&APM2m>s4gEmfh-l^ceDPGTx(&8e)BPnhvlP*9y4<(<k{aAyw?h`u&ti6CWts+gC1Eq3#!~x$C2~@d@4<K_f7LkB(CWxG!Tx8Yd!v4<_6mtAI8+E)lPv6p?>z~=4=>2l4aKj#**4upZ-MN=8eL?<1RBB@g_sPEs+BrFpAoiHV8Jx=t<DA3(v&}hAk(gxdCo~D}d5ig~mWyGYIN}OKLoZX$B0jHMSeAH9zH0Md_tU4H6XsuP(`}rzA5gy>CSJX4lnR&<Mc1%)K@&z}UOK{CBv^(fPVktccjT=k3;Dy?L|a`EqIpN@wYwG4JrW`T2+`81$tU9%d470ML`S5QrMpH}ivr;@29s&<@-Mg(V0TPPQ*lRTD3%daY@k~T_IU<bUZ$0BI~r*@4&=woiMlq`+HTsigO?e`Rc(c>{(SP!mkqhir9=uW<~2BrEP$bKm(te8^pv6F_Cc&mBB;+9{+iEmD>73Y_J?c01A><R2yne|tbU~ueNZtm(RD@sfG>!YO@R(_OS8*|WvNL;-KPSRe&a9$KSPZJ$cs{J$Kz=JSkgrwMd516G7N~Pt1MOGGwu<D>0YG)GBsc8a2*JbM~(VLq-<eg<Eb4eG9qcn0OS+m?}N7}Q<ULxk0%1}qXIE{`>_Dy)dp+1Jja_&P%^9bOVyEs694gn*o!xla0zZ0?_rt}k|UBiaW|L8w-7jPWm@cY;Tb@rfJrADyGGy$LQG~th73U}z@bjt9`p!?4~QHEq;CLjeI9s@bawc<8e?oZexXcW<m^HVU(jI?1|0?yq_u}f*IUq?B1AMuXLX)P&OL{Y<+h7cB3Fw1nmJ(8G@%r0L08Zm9mBdj{!Rcv`#YUkL4vXwN5xp#K*p7jghK5yq&7J*k9)wJBE67zo#<5Yu(T(=mx}>ELYY|9?gLKm-BXqduBBXTd&ffvip+Y|QVSJt&luPsx!ZFQJUHexAUB&b+2E7h9oET{P>X1ZPoOwh+Ds-aRi-zXhzuuk&~vUk@9w*Q?ca&^F*?~6bx#sI!Kxk4$*SdQ=^Z?s7URA@zgKHT4scpQM->=I?!}r5P?nOVr(5E*{67MFkfXB-C>GfqFy;g2fVB(K`0<<F;^!foAw-<mBhOGvB&DTokZ*YRBQ1phMoq|tWoj-m0M#Wk+GuuCo8ZTctF=dgDh_SKF}x=XSw&$ii%dWcK9nz*Gtj?ONhbbg%6J8?*$=M(m0kgEUMKE{1<g>`)Tbn@kq+^Gj&M=BZ=q%fUtw9mL;ytcoEzoOG^v7MGI9`O^LCp;uw$Ra#tVJ0oP-0x7L5HgL)mQ?Dlp@J1$A&AfPPm$fE0)+8RTVW;#K9`fV|b+==^|oWMF89s0UKK0B*UVI*;U*-sl(O-@7GoCgOv<?#X%b8&>pKgP&fO(rx_@!0oSkNI}kZ$Z|)1(^@7qW8I?sU&GTJj7^ef<fz%=I}r)InZi5=ir9muwC5j#sI3s^kz`IQ#eNP%o<;(eh_>|*6~0X$vynd7=w%Wm4HQ(;Z>pJh*A@9KNP>d|o%;`%jJ&J|4Q3p<To<#x@4_D@Zx+ndoScm8mulKl^6=fMY2M`=k(syv0D26`?tBsru|lM6PMvx#bXRqOYy5`h+Li;aB1=Lt>-UmsVFF3ryw$?4YzR=f(~sb?x2=5ILs^Q++yRgD6-#a_y++qUy}Jzom+&yC8ienS5uvwVi!##ulGGL0o%rnbIl!R1!V$DLk%Wgp@_`8J0X!3+VEyAb8Dl4bFe6~&MinGy|I;%NE)xxduAb2jjAWzc?c8Hyr3MiDs&O~Yh}vU=L{Dg#XmgBK`YtfO(QXlnza$rs1?tZDgtXxVDYZC3mH-fgk>#t1Cw811I$4B+#{z+>*|4tg*$Cer$E*b}Ay*POYt*M{=5oKSbZ1wxIym{iYzSPsGcpvWIz!yZWTjt=XbtYn$}Z2{(uvoQCCz=rs-X6??Z;8iwy1+JIX&V4pgoRHYOmn5@L71Cq^nqZj~|-QFhEY?kFJ{}TE7|TI=hFGWGcQ{t9#EB4{DfEFP=Rd*BvoR%_~Wlne-H5?@h4Da5f$E``hzLi=4e4@!NEfm@=5GqQO)b&8Wa=dOYmpogkAphJK+pKtA{}Apg99qu$WO1g(w>6X;b@h6-{P@6Z<d4%7(nPK+e}*EO@9lQ-e`XY`U(6tF^C3HMWa{c~4Recs5n1!HO(o&a;pH81Yu%s2y>yL7;0MUEoo1SY%SX+jVt^32YpVMPAfGB#85Q<2ku95Ka=UMeX?jP0Mi^G}vbxr6p$Ry!p&73$G~ivpISeT5u%@JKw83vgW2KW+($Y~kC?t-QD@p$A!}k(2C@s908f44ONMHvp}bv1>Ui1kY?z0?($L{Ghf$6lYgCO~z?;mh%!JNvKYF)`LH^Ar=XrAJAxrdvCrR$i~VhfO=hl|JwzKMa_;Vro6@=(4j3yQ!3f+^ylrvv&(V*C=4eg_u+~8g+oWlAUJw`!@>+#-kS=A|4y|9z{m3IBtD2iJbh1k9kjQ<N?AT6rV08%qm;p0*xL<y2Cm8~yj+mjgJ4pNV~o0L+t@Jo>{`x}>*V`c)<7ZLE~&r^6~SCo=d#jhBHUHzwZJP$9`p{1zP4L~<qXSOmlmZ^)KU^B^zHX@<{)O*d>E7}sXDU|7-%vW;G}x^APZ|X?030qri?smfN=fpPY7*tiCx0$!6H`|2h-?8L&TV*&rMAbakV*B>l0we?3O~%WW5HSR6;d`8}xXrd^|D1?j&bJEL^1CZ=CBYW9s==)Z4pS5+~E5#-RdQlbcLHWNR<CiLGZpEHa1<394-;0R~<uLVzpUGMq;pt{k}4Ue*hXN%Zo@&G0>BntCObfbF61G97iCI`jjec4n(AAkLbG=4WXbhCy5IthF^~6<8@a0V>ga*VtycgijDqp+DJJ%?9bU*Q+XmVtlx|)5kKPvhf=nXuo(P8A(al89?8({e**?m}H;DGZqR3@7H(fO?TWKAe)Jnin(*z<<rev5y_|4`yGH)!G*(m2G}x8F?z5yo+c<nc>VBQU@o{yygs5yJG=nPh?z1-KjoCU&Zl=oo)jN6-nC*>fMs|g#oYime`P4J@48wZ7X927cqwgES0r@JcI#uC)qa<2ezPU1qevT#g^fp-N`*c61Zr7;h8Lvzyw%|o$5A}aPa%Z=)vaaXz=!-wk1ggb{_isq$U?%?s?~crAJI8IjRU$Ln1k`#{RDCIEOX$An0qx<E@TJvB*EK8*+xkzdDrF71~7u#ZPx~HSH3!Ynw75(?|2#qkLL~7uv)eKQ@DuC8nW$-&6~^3&s4tdin&M!j>p9yS$+uuE~7lxbLqL7pTAQZ81CIU<5%U9iDv_hc%i0@y~C~8-wF)P`=4$XUjhDiH?`zKf&~jAA`|9*(g=GJJFLKar<$LC2Iv6+G@ut;SMU~LHszJT!!g*+Yu(JmUvz<!*e&6g(hu{J^*PGu_GZ#5N?s59YfZb*Ma_D|((DtpG!0^kV98g}qT4Mf?6M+T!L=wHKTWFJ-uqD)9T%)5tZ$@Pnq;WybEq5HJeMIH<6+l@T+ifpmZyN85RQuF2GkuYqq1(OCIc_OP(3(R4B;S{ylWP1n7(1Umk*eRTgVzCm-Mi*rV;^hBFbHFWlX%xf5?ISPQsxm$P-;M4z1Dv2Hu#nuN8LCK1?I0gh#U)+)gVBoXsJN8Mf|}0g8EPTZagrj2P2aj~0qY+I(J~csMr4)Uju7*23Fa`049Wlm|HF2|;$6m|<hYS2mxhYyzoJI%*hVA|{9Csr80U=Td1lUuudPkDEdp6iz0fNkHW)8wFVQFpOb4fi;y?G9v9UB}ala1M*O^;B55NIEd!SJak1}J#K4l%KMO?%1tsuo~NJ?BII+vq9CXKfXEnPNRlMfX6V}g>qk{W2C`DG1x~^uO6_oOAuc$85dIW`JOyb>>D~z{3}ifoA^Kr+Sv6Xf+D6mQP|RYVy$Fu8LP0UN0&904XDy=Cw{LYo|Cy=AySTWZ!VFhyqeMIweus#^(}p{GqPW6Aa93p6Veb5^;DQq|rr%%}0qvKjq?{#=1XF@70rGcO(+FG#Ny$A$S^;`+vzKX$RH3`t=`%E<Y4bI$I|_@S)V(G|@xw;Q79anaB+l$;&8D|X6Bv9TPrOSG$XT>54!PKY9#WTG?9z<Z397^+@;YseNQdr$k|5gz>5fetCAZb}*~VQY;2^y`o573S57siYcAjiT<-97rcKBHP9bLGgL|o#z)*v6IBd7gI^C}6t*N0ct;4Fp6O!cVh<qbz@nhKD5q}zHH4PJMDUNNq|W0(bkWT4MKnHDF^x|Fm7QF2!0Ks`UBsw&nbE(YhG`)@0^K$cF<L#XQx+BW3eK`sjs9wSlgrZu32@_y{YS3ty&uonxz`V*{^BYUP8c4ztk3rQ6B8|x?4S)}5Fc1h&b5AH*M?n>e@0+x7Ynr)#q-OxOp<rd*TEi!f4DUXfa3wWBM6LywEbZ5$QiGmYP3yNd$LZR0ffZN7%=k8|fA~J|}9Eo2?7~c6RPXvbP#gYWZjqoUfD8CR-0*zr*C(W$Shk3#K;*pF3Z826Wx?#o3Fh-#nHTO?;vVOQIvOaVRWbaFpYK`$4lyJe+#>TnHPJ<6mT|te=-ttPeTaF34Tm!&OsiLh=K!CA#y3MWu!JG(1r9C3Nd&S@!0)axU7CdA533v<87AtEM%<@n<1tCvrCCS~GHJ8k)!1$a0fqkb%oa&)6^(Hl-T}&ccx}I&~1wZ9DdZi=+dQmo@1nf1eOQE`49r8p@D@GXoa+4Ii6Ysa>wGZXgwf2<aC2jdA?=?A7U%!$BdsNG;qYKucUnxek#$!n75rrcg8`!}c8$TByuUI)1?5-bby(jS&2&>s~>OtsU#Sp=YV|_MG7yRX_u}iIweLZ543xs;G(zQv5GkZRpH6u-ujBEb%TcKn24xup-fN0S0BpOhg5_Hr;n13zC5E9W-0-LeZSYfNBZya{%#6y1!9%}eHG%*6ZIsS-`;3{>z3H7zw@r_YM{B9^v4L}zeo5btf=#dg_!bM=(4wm*dh#MMz#Kw~j>PFzAA{vvFJvV7V1)hE1Ac3w|bAUxU;5!$?k@xE|n+t(iB8p1*N|{*rc&B96;tpvJCa`3ET^_zNtmfkQfHr1bwB^sl%{l{vKhrAm#9Fu!%=_K3%eYlfB8#pL0eZj2*15~vRq+uHH&rKJciW%}pB<~}&ZQ_EmzyE`HqXn%!h%cm_d?h(85O)V)oN~Twrzyg&p?KK6?PrLyUKiptb0gE`sz(2^miqN4#wTPQ4dH|YH+X#!k<+88^J;lhkKS3L>@21Et*QY$cjgW{%Qz~bMuTPaxDr8#nh5ON&t^_F(0-{DbM0RTP%9iGQF$>RIR{W`(@6;*Ym)eC)0K^)k;EjqzuGd{DWfZ-JJQwEwjy`Nn8p|lMGvi%2~JS?aYpf-L*9(SE5YH2e04G*DJ*Sh{!C5;i?;caJyL8y`;+|Un-(6Aon+8vQ(Vv4f-5sun1Q1C5h_3^J-P1`BayE>;`GS*xTD8f^A^F@jXLF1;954jhBN!_Em#K#3|&rPeXa5$KrjJxAtiOW=Ua@Xm?oQh@Hm{*^U84xeWJS6)7WRKyO|16powS!);OJF$QI@UqBPTTi%8j2gN=4t5{8)<lntQcAm$0DI^_WFE1piNM39Lta9>>Tkv?6KIg9~m7a5J3|r5*kp`SE8D6gmU)`YrXYzs-n`1flOzJ|ylnoy|FXvwc!NrfcciN`ES6dYtXCD>OCFQ9s%=<L$#iVXin8dlbKnIsqYmn^%p+^YTsF;Kjr+moui~o{`PPXcer7zP3!`Ryr%`c{YF*$HD@l<YV2U@^K0DjsC7-1Ct_6peLSG8UWlED9P_csE1QPSYWci*krM}(8z6KM|2ZZauD<!NC;o<GJ1Jj!PzvrG5=DdLY*Q39Xaf=1L9eXr<6o-8v#CF_`6%hp*;<g&oDaQz)7TUSfv$oobZX8Q?QH4YaN)IE%T7HLkxKGg1o40;z?d}qnxSwdjcix2w_I?vTPb*x6VOU^SS$Cy9?Sk`V+hJF|VEjf894rYolre%uX7}=k@Gt>{wEx~|!(l6T)zKI^WaOBCFx-)_LIp0^FiI6BO2&rz@31P_g^d1b2`|#W*2<k>AE6oyrhxO$8eym*q<?N$13VjCNnPzKkXd&z(*wEbNL8!K)9wTf;Z`!1T_cx|^93}p^%%atM(}`=Wssf%_Ey&4&`<I2w3NGj9yPXqHS2%im8Q_}LxwYB5jWDiGYqd{NB?OagF^r2OX}5<X1UspJ&A2wLHRJNWFoH*2(a-fV-(oB-5Lu|GFvwOK8?dJO_Pw)m5?gTv7X@E7rU+P8fPVcB6j+>afA=%8nW*6XBw6!K@9AJ!w;^d}K$=I^;V`7626EuGLglKsFo1U+nU758G?&=P|D=#CI?A2Z^f*w(yZ$fFg{TP9x=X-}wEMCqps4}-{Zl)N2^<cQlL~0{GDNW11zCj;8*#&UN+mL6Pf^9yWX7Yf+Lay?y}3>s{W;HkI>&r@^1~Pvluw*x38Spf3nDgT!dul|0ABT)ydB{NLNxRlS#z015}ZH#Tw{|?<T9WKv}>_e_~kQ?bv4sM<Kw;De5m}RkbHbvdsE?ka~{C5u9k`NBY}KF`a~@T$aStkLk(<zQ^rtbyquKlO-GOwPVsZ4{{`KhnQeHYf4^S?LX8S7UThIc?yVdBHA#;G+W#-FDdL>JvdP&6<YnSaRc+I6OCX3cVi?m=@(L78rK0Mf<p+dS98*JQH=p6NT0c~LIONc(+|U@BVR-eC%%CClLjtCqscUg5`}8+?OWZ&pb{h^%Q09MFu0zc~5G552$OnQV0CVu3&jGrE^5DA7th2K92}NpCr${i<d!c5<7oyQ26+!AM+-ODC^(vzi7$W5lWaW8mq(O?RSgTf(#~fo|*cT|%q-Ag?HqV)F*$fvd$YyjmMJS~9<r#hV*y(0ur*WRN<S-@B-j&oSE12_jp=;44ToIThQdnwct^>A{eLYm*J2K<i8EHzkMieGr+6pRFo}9YQ@*e@QbSY)BHWH`zMG#r3A?}q))+<#gTkPeN5-hdirHEy*AQj)KXIJM1;V+7R4pb11R@m^M=skf^Zr!=}q_!=owiCZpBylatKAeFC;0mfU&6A+8Lt-M^Vo?^|Ppm{VOM^Q@Cd4&jW~f!$k2zqVKeR$=aK)$wGoYbM;hD(zM4a2;1S^(iMqfd6vsBrJO2sv4pA+)|jq(QMyQC`R)v+uz7K*f3L-$2Ayl%%#ZbTzNNy=L7VUUTq!>)t(UdV1PE_m^=kbNE;dXu!`26H%W0HUY$e(qjb{o%k>4YgV+rj6g#&hE++`g=3kHJ}Qc<X%3~Vq)km(uDQ##`BnA`HpdXo78ksrQl_znx55<*^pN1^rzDx!IMTZ!z<`Ib^tKE8)D;CXjtwhhz>JBg0HvZK+!SDtsrU92;f}iW$E4_(ZeOH^i3P6T;beMHDTGQth@P=H)2EAwy5UOr|jf4^Z^ExDoKs_3!QDJ@rtObP>C=|tmKbFz9-+K8hz{N4VAkJ&_{}kmEcZ@Ew~khXfuny!^n~-mHfnhxh(dG1dDMO6tS7|HV#ahZU(}DcD0~<7nY=8Sb(vGL}|FX?#dZ3-6o?wbkg6sCyKyi62e!gRo{>eO(i7n885-*d(6-2;iFi4gcH_5Nm#vWC06hqRuFa{Ag{4Ht77=tB-NM`+A?O`B5Jz9mwc}9m1<s>$$?s*#y}Fvgx>4ie1$B+4$XX+8|C1@7v&vK29K*j+2ez}h1VvfpmyNV4=xKM35W9eyz#4OgXdhh{;}y?eHRc}5}8mCtAP=Fd_F8~c|O$9S*2}3JQjNbjKZ(NhlRe?oST7PRpOq0KMXDa?`^0xwQVj~7ewNuB`6LZWaiSw6_DVMpCs+%tGN#;gFn}I3ERjq2sDzu4S*llc}qM%Ubh!9{)9Xgu&I7f+`S)-y<$n~PyH6zfc+kTmjD{~Zkht0!)Yo7!@W8!d!e!kB|Zk{>jQO2c*l{37GQOG>#-@Iz+y>RS_yB$LhF0n`DABnE3m_q*Yxi^M_xL9dG6T=F)SO5wgMs}<G8NyW4BhoU{FrEW?H98uDNN?idt}cBYMy5G|TbH4a!d`Hep+&X2GDv-Vrms2*}e{gYBY%?J<#CxKy1PH1Noa*`(gctK-44q^mAn(MNfop4*s<<U4O}GJMIN7zLwLFPsb*pT#HKEfoTB#N>M^26{gDKJPbT;6YJv6#_K!8mr#B<^rh%#^;W(CMq?GfN)Y*<#ZD{agwJTk$cw*&`mio;^KcVYLmoZG=lPSCYvZ#TxDZZ4$Bo}EmAUMd}~HpH99R(p&NhWM0d>^w@%`v|1T&Fo63Qd#vX`hIjTUTu~VeMTZ6R^wEa`W9Q|vwJi~H8wp6_strlMK=beHx)^d>)Z&OF^SEW3hiK$8wwcuJ#XRqb-T7C6uB0ApNQEJK<8TjLHzkX$kmQQFnvgidQ+^LNyH>Us$$ZUQ6UP!n2u8C+)VW!tB)<@m4VyaMb*VtIX9i!w7_2DTga1|h(0XGOs(oep4l|AR9>*xJ?|C<OugC{0f_y5qMPfS7k#gzBj1rT_zVe{Y(Qmwt^mWb)Wj2DE76MVTv!~I)z)61tv+!!!$T^b9{p#_&B_+8~Lq|tf;$t*e~uyDyPLJ|V%2uuy_PQTTCKD~>=0cAJ?=+S(%&o{OWQ*d*|cVu!LcA;K0iW8G!?ciL05kyiCDxzX`zFZGraNrv9{+UzCXF%b=nP(P#`SQ@u|C6!qVoK=y#H_CmH{(0;|E<9k1fusa5dGr9tnc@&-@-Ft%y0D(hcZ8l2|@ob=gIuWJA543w{v_tUp!!<F5kx<HV4*OBADni(s&}aG%snaMs~dQMHnHBKwQJUe65vR>w6>>OS{;mBKOc;UeUhXEnbL{F9{sxzt+P-b(mujA5Dva-1n!DGO3WDstW#jB)*QDu>yp7m0sKqaYSpDf!>1xgh{cM52gjtb997$dZ&&8>Z5ns=VLqq6TjnsCI0@?eD>$|+M<e)d4>a<|EQJwBzu^T=?_`NgO5W$ygoyRAc|$KWL+3IejpKIOAW!wmwUrPh{^Y|I>%(5CebG0#5RG<G|$cS8>`-ONhJ(P*P<x#pDD-}K9*bn$oy{3vtG~h=4xFxmr)rO$5hXwrvZpi=8wd!_cR_L1ZDeLAf>?a2Bo1#1!|YW?xvIHAE+~W3O{(%)`DO=-s%x2nYN)mt2BebqbO#XwqIZ9C!oj&Ly~bJH5ieJq}FTHXQF&CD-tJB;Fq5Sk;K8R=~3Ul^$s`hU{O1(h*OR@{jf@3KD7@{;E~+W@g})g^ja)LdOvq-D*F-%E-r|~?Fs1o%hy}oC|THu=UsVwsg=b?tMdD5NG`XXPbkz)kT_(w(b`Jhm-pg%7LZE@XQkllO*R8eTNe+h&d@QnwIaWIrn$9Oe3gN?u&;u@^2VT;!kGx`-+O<qH1J__CIpwra3PVPs2omqI}H^UVcwd*U$>B7gaLCt1MxaqKvWuuzvl}~ePS7zPX1n6sxz5Tuv?~S4H5q@4?i>qIyP{cf6Reqa=Y)B3ocgOXbu+K`Wl%*_J4rrMUf8NWT`82V#?=i5o`oCc98h$cS8=igdyGc6`-rOnEEQCj4-T`b;8-@$!zVw95R<?-|l&?q9HjRx-EOF&o|)ELdluvsV$iy{|y)ts6w)S`r`S?o7=!Ls0N-*?nlxHG?1%z8l4(3&N3;BZGvL0+pZH}rTJFOS5wW_9}nizLq<7Hil=o}%G^@ofvu)m*-oeqfq{m_lojzMtKJ#-E{p@*RsT_M3*jn7MB!}*nNdk5rBpENKckMY2s~FbgMCXlB7X?XN$^SsfN=ocjz!(~=+~0q_7*a+?_8trIfSU-xFMdQ%fZEv7`R1@<z$!_tvRla0lI=eT;*V9VlIv@x^eX5cl)uv<m3JwngzJ7@Tnn>RD-Fk@G;C;HlPkPv(&Mn0GTREB@1m`qk&6<4S@7bxg%4p1f{ua)K9_zs=gEvzxWKqLra5oiMv<*c7@KoROnw&5+x3BCS9wag~Rfh;%c8f;Pr5rDLihxvjFfASqOvw=MHq9>;Dtd^HrC_a}-8{1vR`unyy%`{CDNW87dq_!{Q5xtwzzn*L6i$1zud3*+X;6vC)CGey&}F2gw&SUZ+mR!)+#qRt5<C|GDE2`{d=GRi3$SxfVhWs{SEw0mSK)_fwN<;b;J$Y?;Q;H3)a$x^E1s%o}E(Dolks38ioVGk1}PxO#x0FRY+OFrM{VE4^@jAUA7@UJ(SUCFhrK7@Xw2`~n+^mKG&I@?busQdnmy*+W7Rz!4hiX;~JjC)b}QwOR@EgEC8r(qU^&_w-P&97NqX5=CGUj#vee!ext<-2;z=p)v#I)j=v}5~1W}zb8EKh7<!ip;^8wpiIM#vT)aNj`bsZ8u|5y3PgTmA!haK11sDGU;`e1JM4g{*i%XA-(2m9K&;$NKw?Ps3m8<!T~NuHnGz@e?uQ6^D(O3xSB_Si4MGjt+yqK*x}VtVUz$=;jS60m{YqJ2ie4v<AxJ6A+9m#9voZ-ETkhQz3|xkXH?5<ty0VhWS066=Jj_rlxi13-LzB+Sy0I8)Ev*54C|9sg3<)c^(Cb<%W(_JQra@xFs`dX_idZQCHomlv9mG=5@bK*->t;J&t7@{B;s6^bi_ZzTyd<IsjX+(y`VNviLUGErc8oqW<iGlvg2L13Oou_OW<LtbnhvghNrlePv0}4Q|5pBNB$eYU;42hLqzBk!<R}&pwSi1*I`#!*e9X1RiE^mm>c2UQmi3%d+>MV_+zknEOmvC$H4g!ZPz}c*{-IaY1U8cx@s*Ql)hp->5*MF@;v(BH>o(~h1gKLs?I1|{=GlpXmpgzt)b#%|J%ro8x~O8S8l)3XlvmmfylPK`jWp4SIMivQi*-eShN{4yn`!qpu*N5Rd()tl5DX_mzl^QIQQ{)0;*xiq&)!YcbhxbPUDhI`#Hjgu;tirjHtFVrGNLOuk<Z+e8`dIp^hc5nzFBA|i8Ug=-h%c%TwM8T`BM94PA+3Qc%w(c^figfk>RlepYVVq_E-T>*)BHe$9ZR-&6K`8HHPN={`9I!gk_h!Ki~GF3l0!lmnA%RySnVTid!<Od6-2{8ISD}q|&JgRQhpKAT)G^bRdKWN9l6V5sRXNZ4mn^p^ba;!-ZZrq%R316zeXUF8hTpes-+Uum01%uImQtZMlMJW#IsJfizqUKU<ZTIJV6sHNadZDdM}@;G1@7Y9gu_bbAX*fu-GF#4yy;_JZklc$#qEDhQjt$grZzyrdjm{F!OHdUml#l>P9;0k@Bc$wy1FST|GBK~?K%J^VLwh;8g+M|Ju5@RJZ{+8{Ac4^v%?8(jQ-$WOo>!T}kR;Bd6f@c;k{ONIqvvjBl_-LfDlP*N|4^b;};t=5l<f2HxwLtJR1(Ebp!1~FlXe-0?O#TJpi5s+D|@#udc)MiNzc|j)gJdaPCiC6+GMa{C~dUzi_K6u4#(o)!k`GAcV0J^vuPVWPH1P>r3Mb&!;hcj*>oowc-tm}NyoshQaj*#7Uyw0nk!xEGfE}x2%k|U0qTXVr$44cjd3g=!SBG<U}oPyDc-CQ5Rd`ASwZhHKwjeF)DHwYY+<E-N~4!a<eysWr*gmUxx)wYMt@kSm%%MDNVpzl5FEQneg!KhX)HL>;6*xj(B9{@XfBR0UmS)Uneo0Ha*&xQ!pWQWjZ4ADnsAp)|QrxG02QQiBZOZ;6(75KBK7hjr`{(hvZM{@z3kI>~4nL=3;9dlz|zKuV+BdqL^q<3<5bp13V>Pwbg*eMSh9}-D!2L0;BFWTG*_{*hZ#qq4;rv8QFthR`(m2*7S63ZUT<d+EG<H{~?h+TXA`{h`GXVQ5Lf6~GCzdu<Cd_aLQCIcQLpa{j`Wa#s1jDE0%`JMy4oeb>b-a22H*tgZm)~a$z1YicRg4J0|>8)7uzm6CJ8eQ{nM#_EU7>P>hS+><o6p|4-pMlZ8)VPYJ0U~W_hY^)x8-y{_M9%vU_NV%ifs$pUn#d%mXM8K+m;gHn3=&;9){0P~x}^e7V2yR|(4ZEA)`ysL%;_w{hKz~svJa1G1O*iARk=%rf$a5|!<}sBFx5H<YUl(|8hKHrInQC~4^qH)8~14dBpmMOb1v|7^EfJl>dRQis|yphyPmEqfLKIgIjPL^atCVB3lI6}r!=j^9!aPk1Vorm;@N1eK5{XeC72x#L?ssVs$whNK)HQ=wF1>yhKu=X6P8#cd)`hMGfQ^LV%{X)L&zj1+vn5nPg(`8oO=)!@k^sYeTr&uG9P@kP6%`hWf2uDDVP}QD8~}fQ6rn!uypclgv3I3hA)do1wDd4Yw=gJwmmFE7aGt+ZdH!Q=W=EP$833EGv$_xpn9UKAq7inZ1UpKxj~mHrp_*K(U_&#JeI+p6WU|ZRMe^nixq}5yrPM~+_KiJbCm(=55j?TC+f+gVK$;A8e5i%7AK9juzw2{G7|@fc%8<;|3L8S?=0F)rjw_X&R^)&6mTw3gwB?5SLNnDW#RAGa|2z$WkyvEEQf8D4y>$G*DS8HQN9{k-o@z)u?FkQyH_#_GwltieZN%?bu6m~pau?w*X{R&WQUuj!87xxMBk}u^}1zHfEU;g>ms8)#)80~9Vaz&pDm^kA?e8e)KCS)ZRjQ1%^@brupw7+h`x8*?Aj)3OyQqc;Og24%zJEJJ%X>~b6sg%rH}61U~S~@CJB&Nc_BzTx<-UX-zRCY_&U{0{xi2pu}|M!-BiU&wV5IdPf@9Zz*o;5sHRSNJZY4*p))awCFd>Y(H?9m*6~`RkU8NW6;bgkG44b#-1;^GKEqG>F&aViFDhtqY>eheCsbNMnL%y`6xqa+jjp&sMcLtfZg5bx^89B>)GN!?CPt~gM^D0Qw_8PMG6VEr;8=#y2(Cg0@1l?h4WL&dpYGO!Mxo300C?h5(v>cygYM!<^Kz?B=UxJm_c*=`0C0%*U3d+51)D6#-U9%B+D?Ee+v)rh-Yxd<Pz`_@{ox05Czvj<v5W>%C6WpV$`>2_+7|D?#OEi`qb^_&nqdX$cAg^G600U{PTb;5cVRJmHA!7rFge+<dQnB1ndBLzoGZLea7#cxG9}+yG@pu>fq67R+~^0XVHwy;GA)qPCA3CrQUU>8P$+jku0kEL4^LMF672YsbkgBH1^%4d@7C#E;ug`&pngq9SO8h9`$U1gm+SmGTX$V6fhO5sGqF5TRDRUXg_S@GEM7z3_YI)<V#JKso)M;6C;$`Ya_RJ%RwR129naj#ClakQQYTmWF>M;wP<rCBRvoh+AS)$~49s8G-e1hYEU5R?;YAeXcmiA-EXS_J>%^zVm^ioAIL<m0X-(y}3^XL`5RWXjP_xcIXee9A2x*xLzQl}QD#)O*63=hBx-b%hW`~_@Tx5zT<EoBAB!xcdAaDyfKK)NCXJfKUYx#Nh4S_;i%oI=D1D7OsKs36%<$7QJ<iu$DOs*RO5&h$rdZ<mE8tU1P=DnhF{g)oGlJ16O!z6k*pBqpBqEvK50}<db`wnO1N_8R(xE|Xy52@N}8G#4o!i>ugty&c7KFH%yL|htOhCon~t)HICrjMAM%#vLIE_{TBqJT@)7v3~-pt4ESogfZyG_P-r7U*T>0bMYd*{>4FTqgZSE^}>7wDv?qyIUevYpxy)QXhLlh43^h#;$28yDKos`C@J!qe@44ffa%UGX;uWw8maA(>`vUxULGjVoK4nSK(F6UsNt50>4_r=XmPJPkAEwOlR^%N*E*Ok$HTuzYf~Q&9VzO$YhJcDEkSI;C5W2C0O(VG^rAQgJInzm}X&5L=P0)c1W+#$OCBi5d3m5b}r~jC}>#dmWYJ{Wn3r~P&H>_2%}8j#%#w)R(+hPJ;+IdA}4?`!O7UPG2ceyWq<8NR?ifKd5C;5K8Ufr)@0ln;Lim;!Uap!<ThTi7AsvMkSouM$B)F6=?toDRQV?$9_~N{)gz4*)%h~)M^u9h_uWQ|Oq!@w@`>3>)Ph%tFKq0b6(SlWMr1bX*rTBl*7y=Ar)kw{T6>gg*<`H^Azi6=l%=kaTjdXWM<V(Xd+LujF@(K!L`0Mu7p=FDoWP?Bm8pAO44;-0NwWzbn&UzrfZm~6hhLIH7-lD+$_U_DJKUfF$rm{##|&lOXV{>ainftxKlsf3ZxkNYVWa^6x2s-h5(k=;wTELX)(hdO?_qYNVkd?j|Ml~XNcnWzV{WY}afjGNX*HltH|DXjTD{H!*7il|SP$bEq=Y$?ix>f>(Y|n^2Rc7^TL3Uejvlv%H0;zSUq#0*1i#Ip;Tq`R%#ow;qbvpePhcxSB4ITKcz34|R&ve<5B8#irD_}O<d_T|d+`O^aC8Na`EN}=kpu!BWC#jn@xi??hR4o8s7zgN&lZBNC2iaJ^Ii3|6WjLMGyv(0y_t4UMtru=H&za8v8pczTzDVwA)e@kMC>H`W@pg$!U)o_jx-*}GyY^pM%}t2`1(a>Jq@nA*|kF8Ai<({9$q9ArxL<#<H+r{H4DPezl_<bN0h=BLAK)n8ziB9+)VnH0D>4qMt$qHKr6Y+s3`l;9x!~No1y}141uqhEiKqp!|9MU?5n_oI%it_j=n54d2DJ!QC|NOZml)x(S$OHh>rvplZg%$nYi(`H8WnA2O4~+(mLF?Qe+-Zo4Pz7V^V8yJfdaO%<#@P!eYYCq|_H~BJbZaoPkz`aMBBX;9;YVxNVJ(e(76XmQQNNyOmAWik_f^4Byb!gxF@CcSasl>-tjJ^0RInuf+Ay!8>4jG~i)(O(gy5t^vFinZ1msw*sZs++l5a7EktikHX#PHG%GIqOD^_?*t>p=y4ztVun;6bSF=^UDORdV|Xi4QRZS@Kvy==^+_1i*L~dZ>`NKnal`5+Sc6b4K*1c5y#`M0j;W)H@WV*|-rhr~r@lq#+Xs?zWxxsc#Bew_>rA~F$iZ}bS`EE+g-=|GCmr<LT{%gD<Qpy&U|-~23i9eQT9DMBJu&YqxXC+$O}a=D*9SB4u)(;@dZtu?m{*?o0l2udJs9dyo2?dgKwgHo1&iQ}vfIAHt(8|Kl<Xi+<8)mW)k6pAclA|vNu;$Cu1pdqdh>>O!DJ?$hA^srmm&8ZSXxc8YYbkN73a>t^6RuqHZi=>#fGBpX$GBs80_`>6+r2y=+kYnOPsaqO(4dWIvJbi!CDfo4S3SYa@^|CKJk1e&q&RMX*-A$`ArAG<O=c$jHn;QofEjb-E=As9Vht;wJ2#4e`rc4v=9;XQg!2I-W<fzhOy;Oju;!;5FM3N;KtCu=^x&k>nxYZ5G)nWJh4f6CEcNu>u{4ncf(C3yOkdzE>EPg-3D6{;G)FcJ$6^_j&xwKOh$~|s_$z5jKOzB4rP+<I_V_)g-+B#F&**#LlAfBUNh~?ki48IPY5cRbUe2)F6FkW<OuV2L{ibS>S>;&Wej0XvM>AXG-t#5r-LkNq%%}Aq@>Y8z;~pDDcbKx#;$+vZ$^t>Pn<8v%P6LH($^EY%*HDgC2b<29*nXG5M$x%U`iZj6I-JbE3htK72`N`7V$Fk!it!d#M^3#fN&uR!{`EWv|NOpY3JAXbrw<*JLHXu%h3qy5P?GuK1S~`<_e>Yfe1uJ#=~yDJIL=qJ7*N_T7*^{BJb?=U{qev@e7wWd2X9$_Y*r$XwqM<FKzJ4)nIp>UP!ip#J|N?<`^c@sIm6$Y%DWf_~{a-C{^Mmm!#=K#5)<$;shBgnSLvYr$L!R?paq>qZXGkpVIhq{V*NANt{bV6(qbjv|Whxpu+?CSJvQD_cc2r{?w}!a=i!6N3H^-wC*0b{xVto3^EzUxyf(5SJQxHg~vS{WAc=(2Z)Lb=#%!0r(yXO>rX#$8T%7SH!Kk(gdrH9orO5Xj;`RzD%(LW=nO`@cvtf7mOHZOXLnU`!(v5mCDfcEn_}=>=?1PjdKXLrb={)kbu~kvxfGN`40NRFnl@X;wZj_JOGUgE;p2jBUT>uqPYz+$m!y<Al1-}{RS5+VWWQ}_<bq6z<c9MXygY0SYn=i@O-GR&Sj1tNvu7QN0T?ymX4EMPu?}SRR&n5nZQ+qgr&ncSFF2N$$M_zmKY9{WHt}VdiC^pngm&Pd(~MZ+TPlj0Q6Gh3yJ_*+7zaP(Mn@G}@=wqeRSz{5FFvNK@GctOCFgk7;U9Tq&h{|`;s+l{<zFUprduQMPic{;)iw)sb-B1y2T@a6!Y7YWexB)cOy2?d)&mEH4(@xnxrv}LL&>RX`&VYoW)M)CTnO~)TmD^0yzdAbInVHK2OP3r<u7G$M)ilen4dhz!!Pi`2)geUi0I4r>)S+ZDDUa<@OR_Y<x#hISQdtu<Pt3<?#&-<Or@hAZS9Tlh#3#spsBJ~<-r+UKOnUQ6z0r}9zS$rxDD<QvR;tONexfJphfbZpc-BErbbGwm?PF5;~Nlz>$?5Jp69eh1dgkvSuTjolm^{=PhL%voS8|!hgFN|8L!voy_eolk!=B=Ze*j5_1-QYB|Ka?c_+VmZ}Gf9-lKV>Z^10!3CCT6%G`aUC?y~(;mJ55b|CZ<<&T^~dR7FG8=Enyrh(7Q{>HFGyvLV_|7ZNE_x+<zeu+W?vdUE%z_Ttxp{qEArDQS({ug1KGc2fKpJNBF{lx5Ch^q>l?Bu3Fa`W`Mj!v9_Pb2yB2~Rt8A{w?nZ>7AL>~D9aMBm1P9C>zs4k#EVvar|y(lsij)$e(00?WJfR;Ky-PC=#vD2qc~GI7*&vm^L1*~DUP^h6Kl;GZbn2(CgnwulI~blOr3O5>0xwXdp_2)v3b5MnAD(fa@)7Cz7PNI@cs_dR{n9zbp#<ryM5?bL=k#tp)|)RZ)5$9I!Lz%@v4*eB2EgQ9Nr&46WSSEdEH*9?e61u0;@Vgr<$_hMW=HLNkb#LB@Y5)SD%1B*vlQEAC+qJ6^i(73S6y_=z{TRW>#Uc8PlgYknxN>C|gh$91h4;(os%b6eLOZ5!hhH$J?9H}<a;Ej&@Ycbx6zD?WExd4V-LT|X$VBc0jd`(820xWEKf`M0*+p(%2`WC;rT(e&#-n4!aP9qu3U8EjA6$u#v`Wfj;3xFDaH|j3iou4N#&&Uxks9wzlnX-(;K@^BL!FAjd9@0K3Z7;3Trb1jvXH8$Nob~mmO4(K+-W(}~v*>H{{H}byNE8AIW$2oES#PbxhaV<)r|5XO=oHm;nd<QE<ap<s+90xDg~=7chFmoJNA*pPT9dc4nT8dvgM=beiSPffuIT;^ohUUt@o1R)`L14`)*L|%hb5@h_5T;@kgT`{L&H;7_qqJpH$i?;7{GS`YlmZ9N-Jn8Z-z<0R6f$FySCb;p#d`d<b$y1Eq!Si#yqE4oJ@_KR1z{A_cVzV>sN`Z+AKjerCZjwdB~<=j{y!y3I5qnkY{f38mC2q3vKxi-0f2Wf3qD-2!t_2>t0;sc-OSFL%viIn1zUfqy!B^rVduGLd&cvB>Wn-4<-TJ^I~{YkL>&v!7BTuPyq7ibrygxa|kzR6B?X%m9uPD<B^98sJLlAy!%+rFc>cmUdZmih4g61@gMmNf1;bdO~YZox+HSgMO|0H!VE(oudYeBI8CmO7m8Awx~Fk_5@=#6UNI_T^L!17t*jx8M$|wV%NLy?A{yaZWob(!;*6OxFUbm7FD&phd!o*RGw~uBSR58Y*N96{*&Iy91dASq@Ux*r7)9}^E63-9+^yitg_Mlwe8Xlnra+F2pC~+$9KLh#I_j^L2yX0i0|js~s98}8?Q6xN%l~d(U<@KcCnAh#ceF!-RV`OlF})?lOa?h27obw0qpVOrs6qC{OW9s3<Dj&VHbEA}`1a(cZE!$lwk$qehj~(|P+s0tI=JVuBk_W&hu4k;=FN8}rQWU!kFQU=x-PiunQ}q*M0Ptd!HG?R`rXjFc>q;)H<_XMK-|>@=_H39A0Crdj1shQd~s4?``d3wg6>!VT=p!_ekgU_repnL8sK4DwZL|EGH-wxr?gYlQ315CU2#qA7PtyZB3jg$gpN0>jU3HD<<|ZJo(A+Y1rLP6W<%)fCSwt(HAn4hu1&I5+Lg-5En?-7i2cD}`?O!yJ2Kei%yS<w>hfGXjA<Br)bG1$;o6>n<%S1=iz<;}4fViUsUDH}32yG1*zRwo>V>Mx06$);M|xk651=P)cjeR~sO3W-tTm%>lP?TycTjv%%<zsU2K-rNoXo=BgMc_uH5-^3;#fVX4plKkyrfb=UK|Gi0f1=(NspWa^tLN4PhG0rpA~00DQdj>gHR1rIZvjB^lnlr45Dul7GI1H`Mu!>!d#hAY0oNLYHv84Dc^aIKwCc$u2T|6xTL+%xHb@rUFF55;z?{=-)jV~<^#sQAbgec;k_?P{ytxdoGxwsl|H?ak`qf>-?EVaCY=Uqh<uur!2UelaI7D&3$ZCydjai38;r7DKU1jF-rxPyg)3~*-w0=T%pTAqtop;&!90KiwfkVbDhh{HhhVL?x>pF>MM%T6<i6_KGxIsg9Kref*KgWBymyYy+l0&=xaw|Dk?+hNb|iAB*bB5(1EfUCdx^iXyHG@uD;v%JdyQ!1`=<Fi&^!8>lLXgiV3Xyi!}zdK`WvTX^}gvC{0)IYtNff49B+%d-RGLoy?*`3|L--8);-PZ(T=cmaQYf~-2_TqjX)U#O>w#nqL+>0flqUZS7do&4EbSl-9Rj+*+n&$H_m$)<8J0&sD;<=wPwYD1Oy);Wm78Q(L0;%v(#4UHf_TUiZnT-QQ!%XOCl}14YNWtr-l0xh{y}LnDa!w4^VKfSQw-(xdsyWR;D}<8RWMCF^U+A0$h+U!hC%OGH1G4E4wQ-Y+?+bqiEks5q4r&m0<{vk*doi@^Vlu2Jp9OfgM?Phw5mFs`IM(omIse<4{^-H&aj%mI;t2`Uv#E13c@RR3uOAqR(9ZVNIVr3B-kR9jfZsDLwU+0<wQ{3pTHMj8ov}IZ|qe0a4FQJfFzZy~1f=KsM0RRG-8bPS`6ol`}n-0ae<b?C|8PPJxPCFNtli@<NA@$xl^;0Q)Cj@%%`kA~T~jAty7xg?Pl8$ID)eLcMFwxRkzl5d0}>0);N09ONqcfFVZSxpv{@7f8{)s<V`Cdp3X1MrWH_ZD4X;jf)<~Ife0IO;5uq0q2?bjL!GWG@L{~jRVq#3}X^DlDJi*lWFyjFL>Bflf3?)4|faJ)MOl*ae`>-e)*!HW!zCtD%|5J;WYSPSX9qazd;_}?HQH+W*;T9z!f#0@}I%F1k^K&^iiGKCV|h)lqYkT3^)#QBQOktP;k8TasdQyE<lewlZGTsD~tk>GP~YGNO>EcwTnbAdXOad9*=!Oy8mZ-$^5@DbI?Wyxbo{564bR_Ejygv^^b!foW2L96v-3?ZI!aN$17=E<4|QMmViReSY^R~SQz{pFm$P&tOD=qiOKGi18r<H-62Qv%V;+bA*1axZYXs9(}ShDL;Bdxx=aO5f*xu5%06V~9y(O131!04uMkzmS<AbFD5S3u8aOl^Ie1YQ=(<y+5VyJ#V3+v!zLKvyF@U0x;$IE+^mz-B-?9b%_F*2y;2mLa+8aKCfEVLv%U$mUGHrI2bndU8A`d(0l}k`<X*?NSSdy(V{e~g}f8pTX;)lC_VSIV-dm?lnq;3am9L7)e*tuMzxu10FNTH*%&%&VS;!sYdS3|<+DO_^}mn1K8Hqki2>BIUZ$d8RWa{vSz=?G~U`F(KOrF>Ec5&pu6e!=IGx4bsO8`~`WKmn6lZ<HB+wHaiEHAqXyc`Zp{7r_9N9wz;PDPt}4NbR+{FIy;I?U}-%P}W#|5MHy`Ha<`D>a;wu#F!x=<)ANN;F`o95tVT8t3wK731By^h%Cwe6Y0`yS*zt)4<(N&^eJUKe0=irCi=H%FCZ;j0ONmT$P8#IiD+JJ#|QPadTh?-a*LHfM2}qQBt<4SkzU$Hbccnk|CFzT)k=oQD=^tXr+#CmMr@^A&d{n5Ll8Ab|8a9gJay>6&hldptYFhUPSa)wK%7doQR%68P5T0W3I`dyahciH_Akv%jdXtkc9PPHTp@`9h{^i`C9mcEUs2yOWVlz+SL9Q3xEjmoczxtlKCnW%%Rrq-VhTRyYG-^qq0eXGv0>^WP=z8$MxMvFXFfGJ#Y@TNf%`1aWhWR*u_Idp&J&8uP#`b3VSqT)%kYNmlL*&v90=OBF#J2xP<V;fOgQ=sp%28=A=$l_iLv#KE4|Eyec@?tnnZ|bx9GDZE$_!)X)M{RY>*B&9a(pNIr}x2^n0ZBWJ*dbtY`UVZm4{@fBp=%p+Va)kxK&qL<EpC(Y&69(89BTv8{j#_=e7)w9tBIG7OZh5};!Z#@erXrAF;iD<;c_-maA@dX~K8%K&|4a!u?&IyelOZtA?BrjWMn9N#@{pjJO2L;+2$`HJE%n9%F?!dLyf=6m~rOh+3)H7fRQY5wLg_qPkQ%~wu#?jVehFI0GoP%5T;)A|rf>!uL2SPz5?;V7ZbAMh1rND1*}zfW~eF}m}qugay3clFW1Hr^%UchUC8lm&KlP5eNNnsp%&%_6%-9qNWOv6dQIt|~igLf2uz{#o~nVn`7XY;*MQ_*Yf<NAi@;zhKrAl@;n}HvDg6k7MXA6*l5^XQx+vGY9M)M2IN93SE~hQ$$<50zG-VU=Xx2DpTszX%~sY#A{uo7?wbV2vP-h7~lcz{~q*^K#CWirNev40ao6a{t)h8ilUeDbdZQ2l=^7NYu7kd9?fF`Ey!EQl%(IX{rb38v@8yO25hxv$f3r=Moz{>p&I^37MesvlSTV`W&7)FQoiu8wLL%W5pdw6{=9>6n;4oHwQ)^DWHkzaf@K&82^8V;91=Ysc;*co_U*p+oLcNU_G~w6P)zlU3C6_J9pEfkGTH{%(WgO@9@B+bu6zc?lRqb~)gKI<hMhD3e2l8Gfj~Y3_u}CJG{WxNL(1p_FD159@R3VbSZus-F*B%rb((GFN3Hc*&_~(w<?GRzVMl@Zd0ahO%cFT1l#{mX=oDhuv*DhP9T-*jZ$cSn(=A2<_q=<`CWwLOULRi?=4#NZAx?No7Gmy`Eyc3WMrkr&VwFrgTKCbLA%Dq)G;DKESHj!+K1j+tlENEd@p0UvN%h~rkVm~`w?tP(K2Z#>fg$D>l@`A7s><pSw`t$8Xhkx73rZ$qwuDf(^B=@vy)S}izzLgC1^Wqw)sESeKgOGlIN8*eR6%UwA_`QP7>R-qJgd@1F~SOkvMF`os3Ik;r<s~Ds&Y1CV~8biRO^>GitXC;+vr<g=&C*L>Cd|s@F;XKJ|GMz9Io2(EKqge2S~tQqvf-x&%hs9Q2-X{bh)68>oX+irXDL8#3E?dirx{%+|Q{!ux-Ok1)>6s7#E)=n{HhzJ`}sDLc_q)2Uflt<cu|(<#e(wVMr3`k;)AT$G(fEhDEpIQ|P?NF0PF?$!-1&fYhMTWb;ck$h<0kuvMI%D)^2s@dXMDqbQ9_g_y?ai&zNm$*JI*S%<0D;VQ_H_yV2e2&ofEH98ohQ$<Ghfu9TZv=zV~YPoHk0<{bG=DNP}55fzJ-knmH-81MW?Wr@H;!zPf0DGA(F%NBdJ`nN0B76C-)F8vG=1c=dqwD6tUXn~TYJlLww%X6-P2kg#)et?PSw*J3v?V%-q<{Y^zJOA|vfMl?6zK9Rgun4Z9<9AU;>i@9gV2#~fyb7#YbYGyj*wN(vUXxq)=5qt9L~DVO{nv~mgTTqrQ~u6k=5&p&vvyWXW52+jQMZ<x@cphkZ0snHwgOVvh2d6r>iXu)(9B3+rgUMb+04us;FD0umC;obiM@N_a$&^lf=zSFr`*uT2NK!Gt`dI{c+X~zL$j6kSp6?Q0bWkxU+ggfsJ{bP2iuD*F!=uY1Kvr$e_nc#uB!YfV5hH3B!ula4^~Q;7l4CUn6kl6dZOE8!fOK9iDkRAS%1qR6-<B?HEDNsh&V2m=I}|YNoKjQ!YRM=5i5&!|rmo;`pCI2ct_4FIMb6UJ9BR=?fd5DE|*n9v^>Fdj)HeqUUD52P~+|7jGp{RUi86$jOyjD?jww<G~?AZ!ImHSwLp6+#&$eB68zX8{3wbXIwtpMDgT__KJc!-bk3fo!xd69r3HVBm2EeUYNMMJ1?{f*YzQU)Xsf5pf>h7GqsoX6Ce(!Q7hHUAK_ZzG+;%-rPng~9K_nqu38Xy^A)62B!jt1YgPu9Pk-&W4T`HVsx1TbMWj&&wH*BCsB@Q-nHa_aj{A5ouc@2Wq}%9<U89%%h&&_U{S{LctgO>cEi)X=_|>2*R@u|YcjiKy)GvuHZ7s0^4zy2{;%EXo(a=Cpp|4h+Yb8wj(H-jq+Xwk9HIzqm0*QLVTck73TAY$Z)=8sGonsg@5riG>*l?;^l^RHIT+drGy4hn_!l5wwEgG&5?h@yU)j|)_{<1!kAsoJ%FL5M7H;`faV@Eg%=dW86%ifqH!*m`!)8w*$bgnJAN6#0KRX72p+yMHvh!!3IolFN+uhdQc(}2{d8M-T_Oex7!M*c)?RaJfWc%%VP0Y?EFEweK|p~T1bPIFO7w3vsKLr3;8I@0?^LN%T!`R}bB$|OFSRTr}K#Z62_%I;kvV@q_&km{!~3C&XHn)XD7?7|h97#6OzJw!T_%4438u{nvwrWgwI;zA26tQK)iJNl5%Jbt_DGSieTTI&1vI<+L8+K=;9t=3|GphJg37e1hwWQb1YWPJO2n2DzezP_NmdrNeS6(=f5X6|u~UdW1+sxiE9aF~9BIF!&tOqM>2^krN#mrhN5LG(~X$5gY7Hj#0*VdF}PWr`l*3RXFzDq0`vumMZv^F26t&{Nef;)bq3LrG2#Gg6E9RMqhWGWEA69xu-hXoW`}2=Pd!L=PKo+e5uuBQ}HrA-q730fzd;44OdZ;-H0=8=?h_P=Gf;0}U*2fddCrP(cDJOrXL93m`y%1r8kWzyJ>l5MaWF6J`S}P+bBs%mOfo06<@O;UNVYWKbai6sQ5`;Wf+y1}q4W!3GvU7ytqRKxhdNc+fIX0!%P~00krf4?G}1=z++m1v(g@00Lk*KmiF(FkuXk0RhK0upmPpDP$h%<Ji#Dh9rML3R=e`BS-1a<T4RiUumhbsi_ZrW6yRtj#P2Y)XPdP4>Ur?8azY#;PCNAJTvU-BUMB3NshF<>(>1DUNv%XC%IxGMq&~kxdZ=F9-gsDtf@1ddWw>1$t>X+kEXL)6haNNrc_zAZzP$~oLVbixgL4|)szU<qs_Qz<-<tQsFhb$hRD>#V_93rgl}>=9f&Ye#bH0nrPDskyF)5E<<$&V(WZScYBZ`*XFLy(5;<N)t-6flgD1hNcvysl4mh37%t*WN!werp<??CXbeo5D51F`LQ5F8!9pbb>H6%e(mV*+r*n@PeSHAbGU+pHU?#0cdjF-2XQ@B>6P9F5&AOQtsIZw1fis6!~mXYtA{v|}JiMFyx5wF#3c$2ALx{;Ke_R4F5lOO_z&B=j=kCX+1I}~Y|LcU|nj!JaGQ_$x-8HEE~rSdTR5>d6a56z>z#3Mwkl0Mid5lh!lWJZ3rmXI+WN=MldSCVrQFHElc!FV`8h(h*gqr^RjzX-c5ktAYl_bQsjQ%&)i7;)Ts=MIYSfvR<daOL;`oUmf8D7~g6M@kcvIb&vq2YMxu%rA?anbq?qpO$@u9;E+7{y|oq6xE2BXeHtsLeHG?R)~kTC|yCR4O^KuM#;3wp^(qka{cm_NiBKA7Sq^L7Vg2$ln4)yYCW0yJgwq7_G%Wh-LZFy4)l;ul<SFJDwa#Rnlq|rC}kp&B5{Mnnjp^u$)c~Qn>Gj+QZ@f%QqZd3Z}LZ#dQj<(H1nYgWo$X+aYB;nX|iXkZizHHQ+jm{ScRnIPy5Wvua&73>Z}|(h7ja6vn0MNaXJ|qwx_ufLS%7qT+VD_g(zKX^KG@v9`rD-cQ&+0)Toq8vXpe^+uy@;Xvoto6QY0KQq<FO@qMx*jFE{rxH2=2qEq8<ao!cBZrLO2$B{O~Cz9mqU*(&=l*orfw87nrhNlg$F^M#CM@lvGjrn$Kti4Th$1A9uxl`AL{vcE-nOVZ_PMMx$*0CJDFWt6J=7GY=%s7c?+h#I{$%w?Q$)vW${Uu#%CRvESOio0Wrjsfbg-h8SMCi0zN(DRa{}%KzQMj4mTUyYgxs`}1vk_KKW#aPHsVXl+vgbcz9&Lz2rJB+@uZX+}8M~KC(dHb4W~7E@Mu-!Jr)8X_Zi;PRC!(CLn&o;vlXz_p&GZf<LmHuZ9TN4eLUe_!j`3O)I+gR8)rD9hlZ5n~@Gz)V^}bFEu2v4CdaaolKeW3=t`yB*vVGIgOnE|%#KfiYiXW`RE^KSO0W*{V3>bzA;-GON$C)vx?g3=ib_%NyF2~~tRH-!%PzO$A9r0T%C!3-X1?fPDTA1rUOBh^X#VqV)L!$<79Ko*>ou@VmH_6fum5Cq(t&Wd;qaK>Q%W#aI9sTbs$Li%+AkumNm-MjrpHOOB4R?sj=tx5-zYhOq6b%n3f@^wBOc)iwYP7och1?Mh1Fq2s?KeUV1|6q$f2X{PIzq2W#L3zP^bK*J@y~xH=roGb=B`jccwIkkMUCjm1`@w$dK~W%l>TBV`^nMvq(WJjT~It_9g;6j)7s$ZAXPr$iRx;BMDbt$s=Vex2QdfdbSpux-m#8@v1g4&@#nOxVMOu<nb9aAInWzvqezQt1Lr|E8qgOkYGYl6DY!7PcGIBL*Dr1NK!Bss=A@ahu9_Q=572=%QOo@9zn91wjsi0z^GCOp(l&nRSKHyrS=8c~N|qSHT5o=5qt?Gr0Hg=Le1elLz~ZB-$uXf$`={giJM7ifU?DsH_a>JRI0njJqQrrl2z5N7(bPhFlx86sqC?OUnYnz{s=f&PSK+aBTK-CK8?EM99R-wNm6xBjgs0j;h%&p6Wiu6bEcd^?z!}Dy>!{|pX0~Gu8woT1yUOa_7ed}ZQcPEo0>=9P&nll8hO*Je0T&PC+V3*?qb-@MgL{OK*~5Q3mROPpigX1bh&v`KRU+ER5g5f-6g`r}X_Vx~(n!*+%5S2-bTu(dvyi;X)E$Fm7!qhLVt_mbMWme2WXOv|hf@!KHZh_qz0f^^cK*%?Qs}y2c5yvw)2nS?gs2WEC<jNn^bcRVKDh+VLh8}SsN()7_T{1DyJ~|TZ_=0GVv;Ca4tb&~AuF9hbYewe?eG&7^^Uir1f_iPXa*Pc(Mlx*2KA7}RVmn3|7cUd(vi}A|DRK@UGc`$TEqB7#~zOl%O{sdqDgOLc9lg{(eo4jhYijH=>Z8Tunr`SPHDALXMDf>Ji<`WJv9oFN<s%H@^y3V6zin2fRBp~rL~ke4*cMNgO7R~Y>D;MJ2w=&7j@e+j&W_?vtDf#b@IbN<6Ek$n1e<?+`z04fP%HoNNX0zZG-O^G^RZ!#i5ua)6dOKdf~K2Dh203Xn5DE*DLQt&WK*WEP$Vh-Pjk6boZ2SgHb`_ffnT^Yb8W>dUhy*R+{U#m(&#ayeKK?#!;Ih<8&K2LA;bkI`KbX3)Eht@PYEfIA3L*o*@Ia`{$bhd=6Nb`ju!CO|`%6gAHIxqd^ktu`hMO*Bk34$(n3?%GlCwiUVtpa;ojxsYHE5%R~~{ir?TXF;;qYc(m?5=II9xFwMCefcy3<Gm$T~ZtO~~Vsj1|&3@5}40@{|;60dy;I{UT4N%nC{ir3Mm^h4<Y6bBfGLe5IGsEqWw&T-?D^t!2f5G?KuWX;~ERoRQF|<8=)17sdU@vp>;(_Q{8BVc;?XGGCwiWmvgELZ_8f*>5PyuY{iz3CB7)~d1B=Cz=y>Df9MA<jtPM!avjrV9cfLw_KGM$P^Dirz5wD{Ue)a|RvHt(O(R8~k0y!UZER_E9=j@<FU@<?_;MpRxJE~9K<j0=P(_OcQpQT1@PF`24cCQC%F)QBz>^GDEsha)C8XQ}MV(KlBzv9u5jOM0|JHGO+^0SuwQ7T^N9{;V6uGp!x&sc}fb{l(%zA^s{806s)887E8GR2ZM>7?Lr;P_xT>&D8AHajN=v3^|RbC?t&f(+O!=_({;9o)*)Us2WuZ+Q|TwSwu@j7_~k(_xpMMdpd;gA0<(`M^cx>%4=c6!Q!flfi9DZaH;}sV7>cYq@a7tGr!AV?J7B<f5pCIQUy3~!-;HzCl99g%{uCVz;82W5>9_AT|fSVIBCmnP?^({il0?={|S5TAk~C)qBZRRjD}@@4Ynwt9_4Y;2k5&aEOC$LmEuByf38!7X6}Q(yJkX<MKsp2mwiF~MxtR@b_NYNszUe*@-j!1XMmpkK|DWV#SEgffb`1$xJ>*-I<|bh(*OuLzX2dsN`~zcgkK;K$v6&L&H`WzXo|vj+OhvWpi4U!)=!#rYjl+WxMP22rSBz|YvT)3`dG-+l1k#uH)rrdOe;wGA1jFgLym%XLIh-%Lrur1(%<AvXsqOfrWoLI_#=kW1jojkf@Rbdx1`{uWZ%z^`kMxybZOq>1(<9Hy+k{Ijul(WZ|pull{HG*BLnVpjlR%hBf3=C(~LpLx&2Rdmo?BjUnYl5P1y65{Oi*Ke^>AJaK9Qf)d^Vuw{o(a*+0*?R9XO_)20i8V*V8?Q7)?V@(tpiB3mAbMTI|kiFLrb+mcKw#X<d;2bC#<6Z+k==NY6DH}Hb7>Sc+&f8~X|$;gx4C$uQB2MN$zfO*+3!bHZvoIFj54Z8Jbd@O9sIPjkof+L#dAYWTz3P3T!jrd>xIwC`G6k<2VQv#Jlnf!q%1uPc}1|s?(E1>R8^rB{=gu}?`W&o#WS*ddt8*c7h`_?$r*<>wrKzZaa+(Rj-pJV`GZp&7VB<%5pFPrV2#^(5I#%QLl+uEYsgw0puUDSsK%JeLZt7<eGc~^h><TC`nD4PiHnn`tW0I$t!WL0Lc0xE<eb_)l(?+D`l$yq?$Y1n(#JpovEJ7fIBfi~RnSQg*Vc>d<hBs72Vj5nHHRmp$zM&%$Tqaj`ovgr&^*Tp_`reY^I&Ubk&U(MPG-oOi;ZWV%{M{`eWcYAFW>PGT0H?jpB%KIGBs&{n&y#AAQC;A!ru8|0x0~M|u3sFox>ft8rJ)+TkA0K;m9U3831OW}722tj<{dvzwwxQE&_!ixUohb@0S28ZEB{s^&urjpj2gvWfLuZ(kt-a&#AR4-zci4e!>1GOW!QXks;}uv*#k|tz&?Q{i59t>W1x)~^UVvroJmm(!m3cy9osKJckvmzCqxdw^Dg9)e$%|1r{ZPi>tT{3H0cUqK%ABE(SutgKUv%<_FTB~0=4hrRyP%o-*O_uu9C4sDqrYC|Y?PrL?H(InhGefX<FoJq%=xi8aqLV1GyRk%tT~J||K?i|x1>2ndYbeEMC}|-Qj+Z??0(&`klsu^1>$*=zI(?N?>K5Q%`K^zj?S_7NYg+SsR41KXBDWuK3g^lp=-BMDS?7<QFc`A0ZpJ+j@vgJ!xliWxaa&C1giFv*LUbmdmx;nsEKn7$A2TFz#ulW?JP4WXB92NlOyQYvs5um*h{hL`vHPM5VtN4z_shZ$anUBH26%_o$9S{7Q_X08TxgSQZjkZ$lh!XETV2&-EDKXC^2nF?g%fUr9470M>!2IdB{_O@DYFZTRbgSI5oZWZIDM56RHj3Rjd{byl)pl;PK8N@ljnAFh8Y>B4x~dQlUn0_N1)zHepw!I_0=xe!!IS+4*z%{i07_?r>=V)`Xj@FE4lxc@OfSd7u#816z8NEx!X0`NrDnrsKoLvjbbmJu63%#&<1Tx$LNf)~hbD96cF{%1T6CZ_Sw*f{tI~gdgJYAx3nqSbD>|Ma)F=tM<dj#mSXH3YQT{&Z5fdRE64?Sh(AhW<C}2$}CVmWH8H^O{U4gtgVp-!=(;Scx_>#Iv*l)a5RvpAmh(s70?<i{moynxY^_Umv$^*uUc$BnbvQL4367Xri<wOi$=sPq8f=JUj$ObF7R8uFFcxe7iYT<v(iv;oZr1hf{T+{Hx>*}661^uYhtBuva!PX=OT>p7a}xQ&f=H#iZF#I;o*X6DK((lF}@h*sY4*1Wb2AEfB5PucbcZC-3H;YU|w2${;fdmZ{~4MyP!Ir))T=vGF*mDgNXI%kh2?kPKim#p_oxyL2dJPw~ynKS!A4_Znjk%De97y0vop@m5~V;*1ahaY0=C12Rw&*=Gakye!$`_OC=aM|6d0udal}Ti!~8JGzVP!i!0rcIh1jQeuXeZmF%62--ptUj3mH25K&Nw0>S?gJ|oHbB4&LuW^ev_2)4=iNok$Tm`xj17Xi~2LcJ^<SnA*Y>yehNx_#<tRBjQs!|m;4C#*l_gjJ;e<bvSgRa_S*&DqjtB(%amK#v-NRZDMUWlUXX3HXq>az(Nc{mT)7#g4|jxlbZ|4;!j;EaXz0kU}BOzzG}JpYBff$JC}zHn-BCfL)p)=ab|+MDgajYInIu09Y5PyHK$rEjMrQhGzJyCET7xu4P1ix8M9S0B7`x<iM631xK+Ae(rkeie=$j-3FBMl!3`ir7ToxF{bT|Gq~OzM<PYf&Lk&)q8e?D^OU<ilCvgPed4YLiQCi^MD!L+B2cl-dT7h43UXnoB>dJ^RFuo!yJf@T{vU;o%B@dTdUvvC94nH0wus54wEA^?!qq@kBoq8_!8uH=6)LW{WASDwH)2Kq2p}CI0p0N8+Cg%a+@Ji<gMht2(gJdJ<>K~Hswk;E4Mv^!z)y7hFO@o)fd1x2Yz7yWL=;TN@>8C*kTc1sW+1Swj1a}GdjUb29_n%WXB6g^@)-pwc7GGsL|XjppDqV6?KAzwT66Vi&7|CJStWwE`uM`AL`<(Uz6n3|LsKF0h=sPV<{!%;I><j%;SiYJHa!9cV)jixCgSsb88))nY}J@^uAQH>zSg$!K!6^RBwYOx5iuQ9OU|#2=?X6PSBgZekZ*uQy;%zbwPs{oo&c1JbTnvU{TkONtw@Qa89>~cD3-pWuxlPT>cTrpD12Qj@_1?Q-1pRWp3oiTYu~@b0c90D&;sqXVE-QKr}nO`Lru}Miq@X5;*NmY6l>}VOpg*tuP_UiFar3wJ=2D=DS_fFRE!@))e-nlKOFrm7uueO$7py~^-dLD;uV4KYq4kz?#D02XZ!Ae1abjrqoegFPLur)+IZyArRI(ERX*(vd#n7|a4X8P72)tYkwB-GA0bsCeAdG9&Ur4}Okk~ohzZMH=-#vjeaUg7skblRGcquJ1;}n2g+9;{WD(c?_xc$w-(jXl>pP4z^nb-2!iI|%-0cSHK4-`#ToC)i{b;+exn6Ho(X$UscsA~civXkj?HRR09xQ3RAyKpvtL1_B;Wp%3?6^kC283+#YJasLB!t?I=su??X@7!ZnEB_rDL@lP-M!4VV2{Pg<Ti_*lx_9%qdf3+5@vAcGP@Ayvi#>S1(-QH;5jwnzDi6YSZJ<q29U910j19FDd*o-?09lhcJRNWYunEVTkQmpH3#pqEoBpNGKm7s><)Qm7$X4#;=!X_rUvc#TT{49_{iWEi;c;f&H@XE2JW)w>0yd`nAKH%5i~8mxq%Tay}r;@NU@fnt~GNU8d&&$QY1I2VsG_5^RgnGzeVfko(IwDo7Bp=-gD^<|2BXm{ko@Rt0J{KgPk+~b*uzA@6=jh611Y=s)g(^qHa(7|87!I5qh!R5vUpmq1AM}XxW*_C{hZl+TOV^k=pZFqV0U9L1L6C-=Q7amgAs=uC@QvphSCbE4MTWxHr&tp3y1cM=M#^vKhO~jR+y?EBul13slbBm1PDL)G*zSgnX!UD?z)THXKjt9;t|<b!Gjqg7>j7=Dpb=M^d`+<8Gr<19;%kGeX1AvanUh!gsB*fA7T9#Lg#YYtIum(?^}lIxX*t_tTx}62dHBt~&=76t8PS^UKH`_>%8{I}ujiF}!N+uQz+lHOY8FoXJO_x4r1i0Es)<Bck5<<gfhLw(Z@ZstSH-mhfUAVE`+n);<*;4Q{vgLYP{c`PPg1Eza%f9uRBmmBK%ZhsmpWpO>9hf~PH>U5sE@E_#Z}g^8HK<_xLFJlAlosDuBZeOoh63WG8CC6xt-9e2txYh|j;0QDLjb-$sveNbN65`&+j5O35}<jKqDz$>+dx*j)z9WG{mL`mb3E<9Y>4vC0z*gXlt4zP(xQvSODQ1o>9aTvBlnYo76@RvQm)#oTA+O4W<nyr3W@W~h0LcJi!)JtzfzNlXi{fQK8M^6|`ww7fuEc!2@JOA+)@+5zk9h*|DNXRjLMmziqShRJj6%nd%xJ3yygTEd7IU~9)HNb#Wq1%TlNz`E}h005kJpN$3-DggW$)1}CXmBf8pOKWDy2GjvqSoMHEGnj)^PUwQ><jN_)82rUYJ!U^nq}0hu&#K^h%llr_yQ2`TRQ2HT^ZLs-Oa`ugjsT?!WGo9?i-47(3u(*5O+bMDJn5@LcBwMXTjuW<3AI)z(EHqQSj@cR#RDYc{884-o^C6a#5{Dpm_2PnnJmm4Q_y56hWXSE@nf~>eCB7mWe^H46L;-Dysmwt=7iS94D#mR)%|PaT;{Lwy=s*%5tS-V)Ke0%9arhSNsDIUy~VuR*NNOBm#0f7$M=fi@3=88dE9yQs}#`D?#}a@T3H$i1rX8oNt1*(WfSvY2PRW(C~h;KFdv4ideYQD6ztloThT6)<lO)Xir(TP2nr*m<2)v2z&fjMzZnd4CUR4t;0Nfdu%<emnImp^tN%1>fkOB%l^oht(Bk^D9PLhppluH32kI!;713ld9p*7=QXn7q;WCU<RsITEAWBM*?EWPCMf`kH}q#}vJutAE&P5GZ%8!M^4OpO_vsGss)F<h4lrb?NJ&KIlL}6T0^+x4S6)D5y)+}ruU;YKTd3{o<6U`{<5_NCx<gZJnBV;~9MXp1Vpu`=rcLA1X(ABOyJ}XlUVQZ4N%t_RXdoAHX!nQZ2{6w30&)ofG|rSZ*RYMKOcyOlR}E`*C`~L{W3({ia^=(tDYlj;XNzAWg2;noDk$A`79uRSknxsOb`kcDIbLu<{T^3==VaE6@~_GLFYu}JN$wpf@^w{$wV+~>{`Jqk_D2Sc@(59wRY4*KeRa)*JLdE2tqJKM)(N+d@s3$zz}o9HdpU}vO1BQ);r1s!ikim&A;MG{(u&P!S8tMcf<HHEo9Ch+B?~YmL38qy<Q*qx`7&%cXmym3Rnsoj?`N08g#Tk7Spqb%?)(VyN}`-WlNAVKK{g7$0bJQmRKm}<wP@T)=mn$?GjQdQLiEth98fP>QO3@4U;81Uh3H#-Ns$xc?s~fkxj0tqf4-#JK{@v)NY<dPL*%X2d%&p*E(k<)YNq!SCxg!$PLv|!(OxX~7j_0O*vc6NTfmS-L5jSvW<tpUulOJYw|5v_oE?`%7v4UGc27~;3JnS7IAXgyIMW-}8F6>0j1#@6sq$h3@wCYqC+_@RkvQi5P>#v$%j*a<)ocMzM}sCGZ_bwJB9uBCIfM)qi&9pX)$Lt+(K5-}6R2C29UdVy0Q$ItkZk9cMl+Plu@)`q7wzlgs3D*Wq@(p%nOV86vuT>bzGoj~bsKzw04sk$4&(sh0N((@UnYvHZF{lr93c~&Vr;O3W##%}{JLds-=rC-6-6SN&LZNZE2>lxNu;PNSJ*Krk-I)qRG*E=J#E)$6&0G96i1;K#}~*Y?L`~bZ-)H2MP$0Xpc;v`%@pU6O%l!=g(So*nJSOvz}VkbUlP5ZjYm9u*N#0c<d7f7Q##N>c84}oh)Zo{{tume>0Ko9%G0??6)&EuEG#3<LHHg}+B-6va!nx(313qL3ESB@oPO5Te+d$Lz3d{(Y=~K$_E*N+;7a_#c9?hSLp9BeTQ<?IQ?X36s)u&UREMPYO)&z+kq;bAabs76oatHHY<5U-?yIgepA!@gj&ou}Nc5U_!}{?WA-Yy2lyy@TI#hKyE$UrP{WeVx>$GI$d00&kX_TWxyi-;m9T?ShK9LV<&6J@TB1J@AG*><o_OlTM@4%^jh}4QqM)`(@)v5C6vC!q2m=Py^>EUr)E@MF=X1Ki=L?XRRSx7ryx@^Qnic~R#G~KMHaFuB@(XV<+K3VyeOr4BNABk2a;d-LrI7WnxqMK9eocgtX@$Sjrlv^Ij6jgjm!nAROo0056f1IvWNXb;@(s779Y0b7<0wdB>t-da=pQP$>N+*)PrxA^9nt4$Yxu+&Z$Av>}8eOKzYo?(wiN=?TS<G&|Lo>aKW@JoJk;#<9u2Q``d4fZUvvZYoE02lvM2nhCj&915Dc$4NjF2xyA&U|BHN~{m`3zZA>g6jHQHdn-JTfUQyJJw5Cv#6mXc@9bCZx`XN^z-VT5UHZmQhTj%Jn$Rutig{cOI20&C|_isw5nHrt+H0WBiQR!#d_cqfze1I@57NA)7(d>ZS9mOVqCGGe^u<EF%$BC!Ucid(@d?!%s&~{yNo^Pqs$_4>Yhr?@VhN)NjOCMfi^m>w`l{FY@un@(hDcs|r7TxZ>l!n|h>ZsUn_`Q9Ko>YGz*bV?;&UU#==u#Bw4tc3M6%#w6xqoRv|Qv}PpQjZ)@JNt|Due?1k)FY?(vs{6yzgxhs>g@x<PT!-#6m#LRXkx723s+{Dj7_K2>k)pL6wW*O}C0?~b942IWu&rU7h*aC8-f*C+PCm7sT8v-XkPPRoPp2qEE0W+kJC)byW@<hqb+J4W!&BM!3tJfVkQq}yRZB7FM@043xHBe-ZI~hnja@lR6-lxoZa+gk9fkp@BX*;?ACq+nAV3TxML|It$eNm@2XpX20=gg;216Xk&=5s4#4rO1A&y8Sfk+@!k_R@n3{K>goU**%T<VHjdJy1DS=WQ1#QNUSagdZk?y!V9w7?tV5Tnxx2F~NHBZPj-g9ef#MsHN=@AInH3VSXXS*wSW`=NywG%jTWyceB2Rz3NPXxui^EPz_uzky|uGdD9`O!{NtDG!pk9e{_u%b;a=e=rb6@iLLY`j-L-=^@)nlx3PkR6ywIs9>aE5Y};I3HVkDp*9VvUmQ``8!?B%FY`I#$mq2ysi8~7Cnoj?N>O+L4_i#dg|IPGI|vYTaHey8zy8-YOt7D!ftLgIsr(NYJRim(I#;=V`VX94+gW2_6omj~r66M*m!q>at}n@04Imv#Y)c(-+c;5*Jk(C7ky6a+v<eGScnzx3OGai1Ef5k=+8=sh(=84XD(>4SYMnxybA9s};ySBlsn!P29;9`D(esr(=F%6GJp^+~(TfUaBmwfx4W0K%;3RzLG8z-7LHp1}OmrhC4=Xi^3O=)(j!rO}b)p+hTJlmIghB3VM~!TK-t^^+x$vF_b{H~RXD80>v|R`aipGjBKU>ueg)_IV|6A_+6bEwESq?%8wNd9y{OKy-u;x}*_NYp#m%dw|8s*dCkDASNm8?b_`cg?`{i6X2K-#M&MfE6DZG!ZKlu7M6z4iM9sH)N7`O$%_J@hR=@6Xt9<#f=H(LadAmhavA#1al<epTU2ht;1Y@_OI6Jc<)^=DYdb5MN~drWe$0C^S8vXwsOFe}!PQ8RTR}(+HAJG8A^{+QHrtH@zCn8y$}3{b`{A@e_M{S7Fxzw5SfHjNJ2cb}N*10aFUU=>#Wbg*l$Oz;S<T<28l!@ZXY%6&}6A1X@Qks3OHsBgl7P;}z#VcOl{J{wO;0`!q_@**^d5|9;iLFMEWNGV<dsp@CYQHKc{`s)W#T|8sQmSeMfn+Z4*+szz9Lbi4!RodhjINEEE0eO{@!X`g<I3TV|)x=xY3^q5!|?vKF_Q<xVTL~I`!3*I5BSs3a)Y9&=~Ae)NvFwt(Q7}G=i>B<5sS3`?mqR~04;kKU%m{Jt@NrCfdG~l#$S))T&U=gM3FASP;bVo!VU>D>K_PByB{0tsITu>{euz0k12qobo>3yahU?19t(ow@tM1K33VdVgzElzOX3FbiDF(lM9UN^iB1ualJXoxz3ryw@~mP$0VaSD){s5SfkC7YXIKhwwt;$2${=p(W54wxSg$u{vuo)!DlsYUwCaWQo*Krz46@>wSusuXS-<90G)@5TWJU_r+M@rd}W)Xh*KQfK<TVGJ<l>af1pU*a*qwRE4M4WErzvS)<M+Tr7%;q*14K*6i3ASpyP1TRU0!wVXVUKT-Gwfp0F*rq%dwC=~?SJb1>rA-BQD>9JsxN`4;Y+t{{`El%_s2VLf@=NQvOH$k{A)<L~DzPp}!Np1v8A$i(_P_Z+tKR%g7UCt?!qCWmZ*E<fLB?JU^5(!~iAiB|E0)MEc$?_?cBA5*f?i{i!TFs?yk$2}VL43?KB+PWRiS`^7O$n%&9R2nBbNYPfngrONXKfq`{AuRxOSChL=n9jo0pdtSoId{igyAYLGe&^iJ_SXLke<aFzUs`=?DG*#Sl=@UvC?7B3a?jI2MhF%MWs-7}S9!H1<F(*~;>T*bj9GU}{NU2+3vc92)I644?%yRqgf{rAVmqPvhu<A#-6>JE;EKx?#*8ecU5^y8_e*pfGmWv*&pc$Wyv<E4$SRy*Q7%h{QD%^W(GejJTKYBP(G!CA6e6HZM5hkSULAy?8555Zo8~K9P-E7Pj*N<q1K)#0?2jnIDj9%mShVF$xX|>IFHgO7YkOZk0_BgG*)vfqJWvx+2lj3R1906BaQsN<oR5uI;=;7fo!AY4FUNsuxCKFig&XjejuE#1rZZx>BLdRqqE&H~^GH8Op%|ImXVT>bW1OA`3<FdeQ1+BR?L^L-_`tvzCUbRpt<<Rf_&@s)r=Q{MQZEDrs2RK6pPt#KCyOK>>$(2Wz`!diEly3~ELh1Kxis9AqKc5-T#SUbN;dV<aC73KG2a(kh_?qY{?a3=M(GBrmMCv!D6oM=s8A&^&vUF8~2hkZQ67byYjxO1j3-t8jt5K0I2Y!DHPi5MXfTjadVGLc7fa8iZ|??tv)$poNx0APDD&(Xo6_y+oQ`EGi&cy>8A&?#x{&hlr9IVTv{@26OYF+f!K$WYeRIba9sd%M2&b?6lzXzLs;|y>_k{)R1QVVAanqW-ORonxq$8vaVn|hqwB$yGx|}V(~7+h#R~cKE2-tcH`1Fe72{r5z^jz_}tvy!xr?_1Dk?3SS8325I5(k+GL{6d6L-xiF&E3Y)sFM#V`LdZV4dbkRb$CaYU9G_!!l6PE{K6=P^}yqh-WZM{$Na;iI1PQU*}*>cH7Q1_udX<8UW#PS_4+sQx4IXzstI;P7*L(xR)DwD57%d`Z0fJ*-+GmlDyTxMu%qZ3(WY1deAJGS>&vytHD@@yo!PsvxcuNCwcjO&xlSic$YFDudY644fdxc_Z(G_Epzc+U)2mmhN?*_qwU-m#!>~>$*5BRJVKq$~BC#F6e#(e9Z6A6DwZ1Tm)iu@$Z%nNxV)OD+yGF0j5zv^y%5>*y#%cqD}GrbBQH)M2ZAG#o}1~JKIZ*(d?6|paqfpX#u!*KNXevL!rEXaMym#YmP&n5fMdXD+1k>7H}uc6jt6CyoiO%bn7@D$QOz#4~*xU3^R}~<}o%uo+4^91i3cs)p4REj3%;FAI6KCt0?T3tsu!O!{mEF3y$UPMYX@8a2D>;(cg8Iv})=_KR0h{fsAMp%YEvann93j_)$k9<}>f)tccs?x|nNHjR-&-^|nz%1b#ojx*by@{Gx+|kJ2nR`iaj=2QSk1#aYDyK7DD~%KD=*^;6+iOYo4RQs_3p>@)_elTOQ1O-0r3Ne8wF|4A3=b<GC|ntFhX%+)l~N2>!BTmp0hm^k-(FxVS%t&ydHZML3%ozEWE+vC6fPYsLwr>O%FM??=g1~VYN&NC`kK<Q!mEwwtYt$H&>xbw=PxQ5Jc!&LDc(P;sIp?)#Fhj{hb`hhHIB!8dN$l##C-e!tw@J_L~i~{s!nNutwdgzOr>t{Ves%5qA6fVNE79gzO;NQK9Sv|VORJw(`pDp=9Ba9%7X=N}4*>@?CfH0exNnRXRJ8S>6j4LawjES-aG405_Ace)Rdhg&G?yC2VBXh<C8ITa)q`l<6g<!jC*Qs45itua-56y#OZsHQy(XE$EeyRVF<oAxF!2jVU2~I*CCm{XVWF=$L^v?ee%~v^)sa>&V|G8u!Jh={k*e_QVFH|UWB7k`<iBiD*bX(auK^VnqJnFrw4#&dxL(rNGDd$efG>3rq5~sqyszmdg8siZ(3>N1c`?pL#aY0|Vfri=Zw$@%`$<#-RTj&3rO1mt()+buL0I@@TVVo|!IHM)V50=rtyIfjP^HuX<O?&81!;bQ{0=XMGCU*_1HwO!-r*jjp?nv<q5?cZ42Y{0GZ#o)U+tra@5&sHed@WppfWxxfD}co{Fw$o#zeSv5ML4<$U+Hh(E3=1=dmi^J@DU@AOC}m5{=El+hGKVm3?tMY5<s8EoW{Y-KKAUcPHIFyjx|TF`1GJfz&aqxsE{`c*5KovE^6(+y7s~&TK3vZ;1AGag)3Q!f$gi$%1B?i&S<sn3rLC-x(DGQ2t)A%p_`?9K_q~$R~oBE)~}Im4ueOKWe`Roz<y_$t5H75o^B2Y_WfW<3v^yJYUt+C3c!*U*FMvt1cDUJcC1DXg24eFKPiI?1e--32n#v?SLj;mB%c9#>vfsgJx<|*dkYB)TXf+;Yh-C1h-rbdd&-PosRal-f3{3_pX1%DK@5DNvMSZK@68ys1`VGr&!pokwX;Y(gcgEB6c)@1{F0q|Ax&gEM@z-gH+<^4KUmkLeG)Uk+XYZlQ@ia(o0wmN?Ut~shhB7vPsp${RjS@4!6iVWb^hfw92M-rR>MDgpW0Roth}-)u9*tiWj37|pgMjmGGeL`=3<k#D2FZ$xD_JKtAYDf1-QB-Y_Prj7tvx@r%?R?uUWRnvR37pe=gv7H23_VzouR9ly{JSz>bK#2$n*Aug3kO@KCsjftM|24Ztc2$|P+FmQ<mxs4Jl6QTb7Q<eURqBW*KA08is|{IBbH->IUiy7mvLL*1JOX`;b5)JsjWzz)Jb_NNQ*=ZJBW_yve!n;GKFY0xUAlqt!S^rcLDOB)EKs;Z(;69Vf3Ap<=FZ&{?c-`xM}-tIjw+c>Sx=;-{pey$-L9^yl$>NV%)x1Dsz>=LRxm9Osoy9*th7?mg&ekgqH8oPyk@A#ZU_kYkeZC&}gRi8s;e8&#<<G@HP%L}T82MZb=B4|*Nc)%dyGn&llrss`<l?)NKxz_(VL@xNbQLSE)wN%oIbltnU+VML-<_jFkhr2J|d+jzp|L73k-2$V-Vy$&)itxpD;TwbhJg#@_*W1hAd$74@`CXDnX3e_s)}7(5!|vGb;=+aei3}e$TxQ9S-|O4=y1uQuo@=+<=|^1~&Ikw^jYbny>hWbKV#D3B-Pq`RmT19P(9qImML0rXc{jo72@acZfiyP?X%vQ~d@b(B2pxWG`!+`3Iq9D)AHN*GaEqiEBfGRR74+D-<md3UM>19Pg%5i7I%fJD1hwpXnbP;7>j-;6Jjm{`n=K+^wFn0j5zz8&=4Su)!RP32D~`KJ0U{sfp}*7S6I*xA`MenvvMe6nZ8AHi17Y}%RcWYsVQQ9~Q{%v(s;^B9zTMpQf{~viFJ$<Rox5DO%<j6MgNOhi^4#}|OzyhX-J;0t-^!4Pg`pLOB|@upi7q^?4QX9Gu83o)xox$4-XwR->TVgk-g$WIeb(1<@vmz<ZPenK8%zE%sk&cFwA`w%w_%(O)G!-~BMRfCJfCbZ6e4M5gFZIQ2J1JaVgBQ~map&CUq5Hp3RD9^Lqp?&m36bEoj?~5M<M%sPPpJ5d>&f@0w9sNP(JrkLX9~0o`WvF<QOHW1n6^NK~+>DG`PHg(Lz$N;#Hnv*~q5s(UFL{>cb=P!EIG_5zzobp}%}5-*3aW(#id9@An5`yM+C`r9bJ|eWUy4xbfRpwuFwO{3j(h|1-bK=;XsE*V{irb_f4CNBl8I>F>e+`2L%ve?RGx`$_(P`69n_KiLoAL+SC~d;b0ionMU4aleGJ+rfS9usiZTO2^LeKIbnSjbf(C<IyUknK-&M5)GShGLj6Vp!;T}(JGTshQ*<s40A9iPZSE3j8Y`4+Eluk`0xaAC)s>f^|KbHk6KJXA4;c#3Ek!sLe7W>5%D8Po$SUAHK8^rHeQoFtn*rO!8{qyZL4{qy=!kDLWIz7AFP9KU)F^&?1bV8f<!PFo6RN)z*^Do)JUYNKm#IYG+}jJ-x_o9TbiQzo;mC09h9^pVw{{hw-93)NE;bP8Av7ugEB>PQcQeS^jIH>pb>{i29%}Kp)9(=F=1oTYcGX(?6f$M)Dv6ZB;J%0t)`i?V>KFuHg9xxR9M|Kh^v~YK28{59Uu}x5b#id>VaNh!NJ8lU2!J_eL$hC4K!$-PNxIubf5{*up-R$lqrn4s76gh5C$Y8L)TjCwYs!Rqv)bglj4&A%}|HUx2VBkBEkS58ZMO53MS{*1A~VL-T)z~UGD~YZ<oYS7EV;L+S4E1Sy2L+JSa#&!$g#UY~y)hvD3&>-Ot6;iJ9TncHG`u1j35mzk|!tHLqv=XXx!X!iX*=Fu371l%ftK<KAwoAnIbLgYI}fI@8l1t6i+}qHv9xvw}GX;5r&LAz@8_=p5sc><%tWb8~d}_pdT)^p~sOt??~%&pCGY559IDnPdEx{W5aPbrSOH*z%$K=ib6?k00Ojx6I~J<bSt5cfGwFdP9%C?f!9``5j9O7$gV)nRQ>k?{?A2W{<$wv>pGpcdh&pE?7lt<6-;0?S;$w&Q5YKgv}8q$nV&_?BceB{7>>aCwC)+kN-va<a=~y3ETW>Zubv1`5tug>8FDoI_IQo3^IsB{u{>Kjr;ON2MH97XpfNFr_w6Ac{_x>{#C2fSygq>n8&0eb=pQ}abv1&Fnoj3M#b}Xj?Nd<=llBN%?w2b4#bHPGw9>oeycvHPwI9*_`Ka(Y`H^qIv|~nwide9@w&o3B#ncKwOr#e+BHjlWU!SHeRy}n3e#$)AX0|i&vny`4CP1~jHBx$3*@z6V<}o|E#~g+et!M2IV#_CrtPqu8|VI#Ui13~P7*~Emy;DSW)S%j2KIP+_G8R>qOqyeRb=6Cma3B~d3sKPDVsWar6S0#)U~cFSTdlMLA8d#%r{xoKc1>dC8?$bqZDL{vf?+UmK7PduBA><s8`Fi5GZl|-ejFc(ge9=xkG%eNyKvB8I@r#SuD2rjrsMp#7P>vxlh!Lgvvm;y-DVnOO~ef9Z6Q@x=t59Yjl$3i5V5&W82QGs(8~n>AocIldP<myVTIGWNtZK3rm?&nXQP{Htz(gm_~+G84XN@_4-&DD@UFrjZc}YR#c_BO-)CWhF?8vH@-=sk4JZ*q`@$GaI`czDxFBKu~|LlbE<Y<EnMX$hU#a<!7-`JWnQ2_VV#4vDp8|cqD%yfh*%rSIwxb+RX6cgx`9^5vydfk;<;R$H=Bs5r=x<c<5-_d1ATTEPUcFUy3fMw=&1OJn)gHQ-S?l_fh4OimIseg*@}pS=wF*1mWnwSQ`e!EWF;@jg$W0Pqnx#NTRk4e*`AhLH%eI;%%j!RnVySw+V!=Kv{{>3A#KoaGB-FZx-2_a%6VY`&W42r#B=#fT?@CF1U{P<<R*?gZ%*P2-5y(%WF2!8iH30+W@3ms8irvgcx%Tb({jf&5`$&ZOwxig6lSlObuk|nN<lk6TWK_tqA1PU{s<yblsR$LAd0un&!?LF=DKDpdTde=M#Es}oTdp9v5H+RUcIPviabhTiI^6RCSBT0*V4ssSrtk}V^1By9uIS-?X*g#5&=!kV#r(~*fY5^=XP{jz+hp3f$ExKW56mZHZjda!-^R5R4UV&4VDcym@q+tWK|rv(`Y=D!`(p*4kj8pZLvm!>Qa*g3pSXrsuI+KkA5sj+)bJ}%wxe}9g9e#*|-{~D4JB2r?M_nrt&^7YgIfHN_Uv2(y2(yqpahYDTQ8O$;831&}h^`lgU68N<~7kW>uL~SU@}$jCD_2X|u{=skERtR5X`U5P8I&q>19N;NVaThlE2hv;v_tj5%ktfYG`S#rWvrNEQd<(9FzmEN7Y?&(cJ$DhlSX3Zqe>nmS2HY$Os6EGX}rNJvOrAk|h{(MeI|saeu40U$U51kzLl?;#{QTWAA(e*_8v5Rjlj^a2owhG2Fg4Ld@>KpX+|3!_7L`4Ayo1RC&wUcYQ`z@S9O4;&yo=iT5C4*_!EqmofwJT&x&un^Co-vdcm9-M>k#fJxu0U6ME93Q&h2R1k=56%q@;Usi;u|YyK2A)bO8zO}87)Zn6FiS-9+y`zS-a3SJ3|NTRaT|6g@Zy8F&;bxQ-~yNum>{wgfV{Fp2k}5eWk<L@0NH>-=L*D^089Hl?Y?F@3`5OHrXyiy8<F&I+UI=;Vy#rAC`P?asq*M(8i+<yEoF!((BdY!mPBTTwd<NOm{{Q!WC)b4Vj|6{eQeJvCU2~QF|0@*Vi>AMS>BYQ-B{Hiv}zF5dz-#%Y7vk&4#ipy6vAQnU1KgAw`xTq7N!;vu@z=wwgNgP=HP=*z687@w|DDv5%^5N0u7p<N~O{&m3CZQRQ1EdGbJoI=~9=J`cRi>UWhc4nHPuxHOWGe5jv`u^?-<kIv3f#&<y;&{N8tlG_LB@rw%FsbsW0C^~O-mjZIrks!^3g?qj1N(AtlMw+%}AT+b+iLu7iKXfOe);Jndt5xea8yt<!)28m(=_FzH)1`xmj1OQnYiA2+Nba-<Onf3EtUTfV^aX&KyWxOMni2t2FZ@1e&Q9f-1QA|{ty=~DU4f=S;CS`k&+t=Osd-LRF>*B_dlSuHk>DhZ)ksVU4@?6sS%n6CR+Afsn>r?2C-?cRz^vg`WOT=jh{dlS>^MuSoGtynr+Gye-lS5gr;sVc~-xRcpjc5VxSmmSpkaCd}C_skAlxaVdicWLCIrd=c{xmB!a-w-n^S<$03)e+)($q(n%SAJtGl*I)SSB_V{Ee9gQzRM`)^(F(%2pD&i<ajD(n_V`Jtu7K!r5WTd^DQN75aGQhkjh<)F@9bmkR|0!XgQYO%}z#JQrxA!!a->ork(v=jJAA7>M)mcsdxgm{zk>VVd2NO9jbOLF!D{7a*z|d-5jBGnu5bF_%J;)I7CEQ*!~OD7i@!%E*8+=86o<85X8uc`9;uy%H_<(eb)cfvn1$63Lh-k~B)ke#KH<3)yno)_bTvs6;nfx)Y!X0`pJ+ARds30|I$C8Vo`p&eMI=fd|!1jm1d>rHDKQL=?>+qKG2~7yy8QK)?V1_C=T>k1WrwUv&AGUt((1kFbpJ<&Dj@&M&*X4Rwv_><}sW$OdYTr1%PRhw}sl3kp70@YE&!1{E2bOHfe5*y`O?8qT-%^BHDIiODext(R<A9(&Z>-?JtW5Pp-!aiZA9L&!PBs+)}j02;q(po7DlUf$O2Yh{ry@KY1uO^9~ZytvwuLN%N62*xwE;hg)9jtJQ~B4%iHPkK6_K0}Q;6-xM5>D))QD<DE%!fMd)DRWrBr?OAe`%Dmqu}RTIwhmHo-A<1YOuPGhzKQKLh$E}s7~+}4F2-n$%ps<Uc9VKlcP-T2NGBn_gAF^F<@Iq+GVyXvPXImwV(Tix{$o-+9FHz0T#zsE)W8IairM=7z{Dve&bALOU_=>$MHVd$B@=Y9Ss3H~Ko4G`Icc(zAiT^iJ6?vsYQmK^=v?km4a!R}=d=z@CM^MXf;?)&GIpOY6!&xS-pz9oIdV~X-M}PLV3P9`T3aHl5iZQ!Ga`+bUZ}w(EN1`MO(TVqMwl~Gj$g;Xd#o&*()uZxmz})DAJG4Rn6!w1d6*pmb51@U2BGyr8zI>ZQuD7(voHH|aCBgOwRax5NQ8Yt+sFqEkOj^*?zM7s3n<gmCXj7a4v4*&HRBj4@@yJr4DFa1J}GVw3D~*OmZ2fXJ{yoPq(akUB7(4QPH*0UIR2mhft*vj)i`H}K59-E2cZX>YeAX;ZgB4Kox{z9{DB)P!cqtLX>*~^=U%aQ$1E^aS5<sVW-<FNgZcttRUl@%`+SsqoF+1p?SdNwh^6MgUML-YU%A3wG;HZ}g^@1BLAZFsk1@%#TL9So(3Rh~l`KH~hGFc040n+M4SmHE;sFY7@WMK#5uCiEn#U_3Y93qFH#ZQs_RB`6rotg)j6|zW@31cO`Glpx?~X2PJ1laZs0ju$CZ381l%s6?pk)T$9>ahEW?sgyZakD)^*CPr!Dq{inO)nS!f(uRJcG%$@CZr`glUAvTf(q-M-BV{xDDm6EXHET7M>ugeJAE$x{z}$6A%=dphLs&Ou9;atFrdydEER89+tGH-qc?ahoZ^X`If0%YnXX+ef2KrH_O1-%#_lD_+;`5`(j8ZqdjjLJ9~!Y;BbU}rt>hxYwRHA7Vq!pc2-?JcZ~L<55pbD(TI((_wHZGoz&B|RGhpnW%)`N&3c*0A>k|lhKu$ttPPllX-^ZU@&xbP3U`UI!;5cOlGw+zJ`lR(7CYLuw+H;^uORPQ;$eEK;3KEeNWI%CG<mujtiLS9$FUct;Dcz_V0Q|mh^It_9Sdt2cEZBCoi(NZxr=b%b_>Haj|C|gP_fMDXw&M4@|fU&vls9lT^>=GY89sp&|>+yEH2>I(EvPx!igwZYH(8hqdrv30P=i&_6iTCcSLcv>2&_D@;SF_X#<!hg`+QB5fDz$36XYUcuH>m7Q@1SeYPibEIL3v%H1gum6~_0s7(iv565>jIG<q3v4k&9wBl_gOiV*oCgMir4f!wFWNE%Z8=Y$-zv4lR2wz<pU;FY+XB)Su&Eop0SEBt!p;%}lq|mfV(A7VcWI`Ie&_Cv}eT<<i%&qJJphf+x2t`t04V9j`t6CcDhzRQ)j3l!dy(fTdFc*S&jp-Abn5+`)8G#yyxU3<b$`CB3DHE>~Rq83Mfv7_}`6oS~pw5L0(LUG%(NCr<DB@6fCnIJ#61rR+<1150X^6W^&E`v!jmtjg_q@AkgS%vwL~=mwef2CP++SkS%m<8xnK`|_njjc0-Zcy%Hu)MH0virqAlqhP?><jjI`Uy?Cz9%Ax72i(P);?1q_N{L3QwQ3EJzOmjb+_cQy;yc3n7egfRE=jv~Y+WqqdUT-76xWuza~YqR=-~VbsqeS{K5jc657w2wOLsu^GUQ_TLAGp4w1}PnO0S-vKyTz#BPMjRN{>xwD3Wi1-*i@~hBE&&_~?DsepJoq3I+kzmY-4&qZ5@>IN0S#@>kjQFlZvAGgMuy^`U-1(ve0hwqJ91gC^p3q^9t(L)|2?5q%5AcUU9dTVEMMg_5sR#YRZi*l!RT|}$73?B*JiNF)zlEaue4$F_Wr69iCcnxD<&1muUo5-&y5UV>WdwlKr4?Ad($$Ne{(JHDV*hT0h=JEl@iG848j2WIL-RBbuRl4OZHuKe51$4UqP+WbWF6a$aP1h-(S@+Eu&o{9p9gmlI}D|Z>z-Z<SfcFhb5hP_!mF_7J2+<L0$ghdC1TD(p+4X?MLkf_N+vWxGlPQe^hTJpMZldrF<+)?V9!X<Wf0SK24Vpe79ICU1<dCx7ZFC8!~a%K)q6^8de?2eB}^n!C*3G0OPeKx;%KqhiKOg}&`wFn^D3W2zGp(51_nhmd$a)Vz;;tH5->!fWP4<y#W|)~6j2`vt8?$$ghxv(5nL$9Mzq7paZGvb)FETu>5%C@Yqi;!l_+MGm8MsEG~Q(nq3x{?@9dJbv~kR)cpgH10&q~nP&m6kGbso1Q>=E^tDrwnt?q?g3M{lc@J2W-xJ@OtsAGOS+>b^zd%OA9Rw%Ba8d&vP#j~7J+14o=nL$8<kN(CwN`7RQ((w7>_U;^x(WLL|aJxe_nha^N6b0JQv#XIe|0*U-fO(#w-N=1WL%@$h(HlQeNUuCZYFUa=UwpnshoiW@{_gjmJdb`WRm+?0rXEZ$8mid*AxMk#LE;=F0iKSq`p;jAstmV`oM9uT<N{*511Ho)pVwEB@<`d_uUtQQ9W|J39cUr&w^=^O<BYrEB88zdp@|z^7y`h~!$FoRKc;%E)$xdbLW*SWUNhiUeTcMbm@OR@9}|;{s3ArfDD38s8ykK5u>#OjBS{>Bw4(*Sc(ipncOo<9FeVn`0U^tX+>8MNEf!7iWS5w?yVM)ngqnycvlo>{A)&8gm}pbnCsdLOcjm!vBc;BZXD(8(Ome4CAU9gV8%rJqK}{TsrpG79))a!^rP>j$xF{Ia)NOz%;^m<^7^gy3TmSJkUdRNT#IlXXrCu3s0dO)oC#YYL#;X^+I(JWVE%K1}{h@gYBecSOXDl;-mmz7JfFb5089`zs`1^<l=<d)WtGtHN=JC*DZc;4hs;*0R=p5@CGqZ`23rYNOaoqD#rI&;4a!ENaSNM&bV(hv+Ya=<Oj+l{6$VGd2p3?TPoM4S-uca?l*mHE|m0XgSS^xXM{pU3>k7$*-QiRlHAXfs3smq8$|I)90?+@+Ql)&K%pg)@k=24Roa&+2qR{(@Zhmr9tq^lLC=aX!3bgzJNB=Kxn-GN5ec<$kht`+G|8|@s;xC4e9Tk^;T75ML7ggCZ?o~Q27KXB0JQel67t~1-syxtx|TpLkghPi|gSx`a+B*y^@ic^R1(Swa4KC0<CYO?_#M17t(I_F;S9IlU5`@8yZfKO=U-<BnEe$4s64E+SQ!Hi}7d$G^k(t&n_UO#;eEJSD(P-M^|(8*m_oI^=Pl2hYN19}2b=N#iQkXT{VL=x+)FKU)Z`I20jOekH-3bDqv^5o5{VN3RiXT^Fl&7T#)ydn&L@V4KX@S|n`)M3DT$x_-$A>$Jl(5Khf9AbjXxE3*%AZGQ$YtG8|Ebwa(Rc4ZYBr{XCj)`eFm7VKo7x6=$r(h2g(#o{z^hXwO>p)Yo7tU<AMMi>%U4}ZMCwX2hZofYnaH>|jUz3;e-WsYrkLTZ%Myi!E9gSJmpz^oWl6{F`9cG3A614H@94NaYAhPd|nSUpVygTtPicY;{s`|3%0%@3fGyX!_!l?Bwa6>J@lx*Z)<sc{A7ftp6<1$|BNG=YX!rd#Z%qYU`gQN2iEqM{HVRNGW_;Ao=bly+1BdQ{m#S@A^_Jyx1jqeS~3uq8TvM9&tdSHVRKHN&#@YFSdUyw|&k1SDBee_8mX%!4`CI{*s2?cl`@F<GKy={BYz`Q#W@pBQ5x$qbc;dotic`BBd6DXNxe3DhX<$^15Omqc)!|6nM;_<XuJZx8k7fVlCM8f9vIa@O9vcEceRb0FdPOU96Xu~o(h8{PHhZGn;>H{-rc#=<~r6E3wTGCf)E+0jxh}p~_73ka>Ge`>NloZxTxOSl49rRm9CX;YM*mB1e&49W%=hn6P;we!joBC^m?mhQH$*r&nYD}s~Hh?FEqpatBj7x3lF&G75dPjJ=!qw+~1o0!$;9lgAun?`cOJpe)TW%52bf<ES)^KR?O+R>~ihd&@q~d3+@nrL%s$U`yZ}xLM^B=Y7aQkRe$bx6vLEZ(}{}Eg2(t2agIsLD+J)1$mz894&xvFB&8d|SC)Pa>!VC;Oyl_2{6b{W!O4TLi_07KW3n#GhxO#q`@Ajm>@UxIP=5!nVWT9cU&bV#L<9~{`G;y+bbpAyGxI~)j9>e&~hdy7WwOa%-&f=AGA2FHB)DOyY;b+33isv4|(%H*f4#bo;fN+1$E(j<Sk@d4p7+KaM?4$WTEfwguq%%G-tJ(lH;co>qp@Xa(BYxu_NO^_O*+6Z+Pf;34%uwmG3I`m}#?SW#CUzvII3dn4_6Le0!U$H={xByv7T(X4F9johBfmTcOK4SGJdEDUTy36s5F7}}*jiytl;Cy!6GPDpsN)@&sfZzw!aD5YT!w2Ki&vN9y8zu!Mago%*Tj*vsD5f5Q&^5zh>mno&_h7q2f=>L0mLmv0#y|KUP~i7WmQVP)S+%ozDVYzV-@nL^DkIy{RiAIN<VdLwJ6%QAyiK~eQQXc`+l|cNndF+T^AC1|=i;|(S6;`_?ZnJ=n6W>+xi>^?Z{~k=dZU>&>=vwY=fOyp-vK(23z5sGqiL26Yj2xB!>1+SVre8^Y`d3`#cSV%5)l95@vRM;R(N={Rm2vv(Mf<1mI;fi1sRhKhrmnt1%9e?299!|v3mBiXD<N#tA}U90y&O@I0G4C_ErKC``>wjQJy^;)88KmmydjY6Jich7073%_hXzHbPitrpRPB*A;1;mkg@h?UQT$P#?vbI!wN=x-mid@<|F4s<TRS7>r6c!rDvL;VU=DD;*?Oa?L&E*fX2Wo=CQ!s9^u>Cu5jqRF?ARk$<C6Y@eIXiS*F~ElmQl3Q8n@!HobsklM#}AIa>WxAuvCkOw$ARb35gysnZu&;tt-vxkaj-;pM#QpvQ6a4R&an_;x^`XQaMkJa2#wPLUZ437n$9V<}vzCfMaHOv<aeSY!|)3W~4<W>8&kY>3+<Fvk#6B>EOOV}A+n*n*D^{yH?>C##`o5MBd*7t_2PP`*x-{_#Ry9s6;32Z{A<ESvt+Z7i7sRcK*=3`D0(cNcty`S(&JP(vk=Psf+q4N8-fzKDNW?ZGr^jXCl|1E$+?D;in}nk1{LHpk$tC5JlrFu0E>52?Sw_o7Ahte7$uHTm*%lolvk;t(mmXX1G5*j_GE9cqnT*`Zuz9sIs!@aqu7VBic%aB0G>E+TMXq|3GF)gII=l0t9sjVf-*vMyU-T-IH1hk5=kI1I!IU8QzC`V#uw7Sa*k%2v&v@SbFzw`5Y*_L*!0C_IfYhoW4EQPlRv9np!f1e=`5>GBm%L$B<GAgtPB5rA7?^Gwzzp;Lvg)rrfd&akdRg%W+cbC475YK+CS1bBhiprqhvt!wcxUi^TXW+FXi=3hF`zPnv8MT#lkS?4^o=oKDXWu&Z=+X?yHzq?>i?$M#B7xc<Xk?g#cPsQ%DsyP836X&K?R%zLp2S`Nxwnaes<TrKD7qE$2Y$W@fc)d(RKpT^(uq(!7%{7G43uGQqnd|XOts~2#WmU)R)G6@e1|#Q&Q%V#Pl%2G-Jy-`U-DvJ@?1X~M$4{dIwo6)PZ>xDF3%oWltN%r^-|ot>y9__}7}vC1IDEy@1kgC3LQK(OxPxZNxZ|5~9^Q-;$~Gm~KU9A)p~YxkN$7ENfvXU?lZ4xaOzW(?FPT2Gx~WmHAs>{qZZ($$qH|e{N!<`?CUa!TFS;yU@YA}ne0NR{h=wK`-jJLa_sA6hn7zdfAL%FM`r!2InjF~1U4i=PvZGV(u<6s}T|^alp<b9)WRF4l$q6R8a;9O~`W<P`UpJqBg&{aj*4O`KmJ1ooAVZuhH6Z>V0<)94<NtB0ie6}35SgqP^d3Nw+G{8+4AYgj6*Q9rpWtKR*&E);K4zs#AZYZJsSgK^vZ?}z+qkMGPTOp^C4Mr>P)nyhw9P8E74aZ|xhWWS>#%36DCd2yK-mPsq&Ea#@;LOl9uNb2X{z>Fqy{zcKt=3K5!BNk&XDfz?x~SqHeBzm)2L3v5Yd_=J8zS1w_$6+4ag!M2=16V5&=0^;Aq8{xjL#+L5Zd7a7ivzl^eOl7ase(wX^_b*hjr4wrtEFa(>BAc<hZIpSUYv_-KqEEUh`4xPncHVf#AECUTBFi4y|W-;Qj=aOnMstntIW%9aV0h=P`ldL|oH&UQnuBt9SQcSfXLHAS6+!&Mfc030(E)ASS4S%>@6Yao(p#c~2gcX^%v({^X<x%|>R*$P1<S>9g=;h7TKL(-8mT)Oj@4;3Gcts&J*7nVqlVQ0}uV%+t0?!%AE0cDFCg`dw(u8JD2T>{RfS_=|23gqEtl<Z=E^J!wQ+0th-bNg;(h&P%^;(7r#Z<Z#mhKm@#0%+x0RLqb^Ku}oY7W{HV)woST8+&eAc)U@(xMA}>38hK#CeVx#Dxx{^Uf_HiMFfdfgiV?8A4UF6CBvhQSc6doC;1kk2PieOvYvBg`6FEZEuZOU&=A}aCgMRs$dwj{MQkru_7!Y^!R8}!whmo~A#hCrbYSd_tisnG&xSKg3`@<BJWSg@)g@LUH%7sSFgu%z^Dw4^Pxxf8Ty!o_qP69c#hWYzC}^h=#SbnG=~^lAPwI3PcAm@mw40spt8o3b*3n(-Ek~{3yt>q*t6t!;adh7S!4mN?lK1aA+W#JtgVV%8AD6}g;~K*u#{rGzbOQKR>BDgUrv&YI`|C3f!U%&iGbpegNsAdh1=g24PR3Gl+$P!^M+?2zw+-cQ=<h2EpRS`#q&>9TA(ymh6+<?OYvs+(U7vuDk+XoHP$^np1d1$6iH5p^WHa!a$w$B6`4crqq%WCO2P>5D&f^z=CMjVF0#HnFSeBk2lz69*sOe2u_pf>TRCbP2AQuozp__fyvTS!Bc!A%by*wFGYI+X4I7*mq#>0xpOa!M2AtHO+Z^B#ai*!_FX{gpSC=N6p^n`U{NQ0S=Of7@C{?c-^yw>JEW?%?Oe{@f$BL(Xl2YGs$6M=JO*P)gV#*sm*4*T!t{c!v_t6VC!$x*h~;#8J0FJL3J0PM+Xu*vB`1AO-+5R=^B)Dr;VK+EI5%2jr@MqDdyIniC5@}Qg#L2~0RkvkkocNe~iY!q<e*4o7M57bz8iV~EdWYE6$^fxJ&;Y`0C^sNIcvKKiBB9Q1CrO~mP5^{SK^s~^;Z~aPT)F5c4!9||mJ3<~;5LQ;K^t&NU`^thw8_L~Dv9aJA-Q203Z5f*-s%|*{1N0>wIXR?liqCAtI6@U6!ZwBp9$@Zc|9#}ll?5LDAkr2X>-k-xcqGtkF(LgBWDB|HWB@<LHCd*|7-kl)XgMsuV^LzuwZPDaN_RlEjN~J#abaNwxz&M^?!4=_U#eDb4QXl?+J&|_Xl-49xTO>t#m%#yVcAPo-&oBHLOyc)(EmVTm^sU!@wyr-yeBQY7lTIJagCo=O3x!ok@9fax!Bnv34Ry`4B>ET*13?3m(oav-V1_!*t_N6HM9<l?!Ed@60M02OlN5IeP_>nw8}J6nm$($wS}I1-e1?KA7kZ_Vh(9$iyxId=}NqT4aEtmgp9}`QW8@8XVqv3Bo4=1fFn&T^I7&JrUl>I8wy{B?y5%W@b<Q9yYNHX3kWX>{7nj>Ll&%LCu;8mNr{T&2GM<8{8I?-wYqM36<)W)c-I$DVmHLVVNLoP;8Oi3l?egWOsA^AqqhF$Z;Oqf%f&8H+m*@<Hb1YvuQ{&smgbFUs#c!^8E=_rQ#h}+o^Uv%?&b*rZI1HKkA#J^o_S*<^FhstSU+<&A#V#Jkw#fZ1))ku0MU9aqn=D2T70$REk)N#JYb0DfuwrY1)#nM!9yZyt2>-t$!8zn%U|$4W@SSSEic>QY2ZSs<;k;qQDZBIiAj(=>Qx2-oacR*&*GeDwjA`MR+D7nwp;TFMest@*N<W8p01hs1gVdeoP<5IWeHp{9q~NW7kKpvw;JD8ophkiRZOKgn4eZLbxyt?7hK0GrmjVH`EW7mx=IcdE+%*oB8D#hbO=lY&vAjP?Oo4s?iClZb1|V^BEXEN8WU7y2-Hz9<+5^It$?Q>#b$n6RXm$w8hDHfI$4qPBf+azm=nDqITcRxRF$UaqR(?gbjRrH2$bA24hPue^)59K+T&&D8Rr`kD+h`}@WTb(rO4ZLTkcsUnT@m|FlU9Sw3en<20|k4*`(*m)H5y5E0#gM-a=L5;ejTkAe|c3zW>Vv5)RlgqqUNrv7)=ic&9d3{c)HI$If+JnV#J`#tQ@a;-a36Neo4YzgF4><zoGTtJ`yc(E``Hf2}k9WR61OY%^nkUA;Q0$yt(s*e#K84>U6+L7xAKe6Ls54eF>T*38pZ6HF_^KgTyEwMRVZi<#3t8mPT&yR5I-G7kFk0(#l$Hz~pj$aa-P3wSi@*`R<3BY?q1B|<>BGq^ilUBC?nji!=FH{QzRcN-zIR+n~W%3AGscUx(x&Q>=4tFtB6fTDo7?-%0jg#fzB_%yhY<U8?<eO=$ey86@IBZtiFkF*k~C3-5nHzdTs%YFCU#!#u3jh=2*0O@*QZ;Dv+$fo8hc7FEj6^Jnk1Sk*<dpimwSx1|m7^6&a$^B7O{Yc|4`D3#*scqA!e0SwcRuenQqT)3v_FIrD8-q|4)<1L@;R_!R$`FIS$~Y0)e3N9(ZSpKTns+eoS$F?n`##^Kz*9yRMlf-fRkITd#)@SA0qR*j2@Q10nH(21S+EsHo_$i8u1BCe1S#E)u}@+wKEmRxaGERR%A|3~n2J*;<PJz}V?08!;S?-5+XM`>A)IXn<2jOwQ&nvEpeW1GhoY)~L?2HJ|BVqEl<58q+|M>NidCDFVB{n&A6<=e+#!e<M}B1YOa_^AS~zexi`S3LoOK+*PevTLlP>^Bzq>?<TF4_(E)@5j4GL92qYdrT_h=tn+?}fzda9eA`{8LOW{1XTU$+fvIUQW_4VX9KccTY$ibEW~r0P)BA5IXmTo8BRdbsrBt5<rl!Qx^J5kWBfxQN8SZW;@9vb@^{Fi#3rik9+dBLKg#zbeXUv#D!VC_fY+>_(6e%o;4mm~vBN$VU8cn3qPY5S5_0Jclw69%?yNLrtDfQ}_~=;Q%Jt%=igB%Ba(!Vp(HnjoyHyah?nra$QL56)_6XGWQY9IVL2%5ebPlQq7-I;}Tiw3%3@Gtg~hs4)eVQa8$Yd#(Zi9M$U;pGw%?<G4`^fgD)-@SOIC|v_A0e@=`SqbFpcl!+IW<N{Di)<2mlj1$EXcV?9FJmMZ>L{kGzcRJt^hvyi~+R~^J$MpPw)A0w(JZX#Vol{rUbD!*wog1DKKEG&=>7!`(tsG^l3NK`#S(Icwl;_*VYhbmd1zf@+-pAl6C9#NGYW9gE6M0k3O|G04}@s~2Anz}^RF}hw+NnunU{uI@z|Drl&6SOu^A^6qQl#3Atjo?T{;~G558d7?-7-;J|uSr#?95b@M)J-SxgBOU{Ra9a=_&g#p8SPDlI(y_8lGY%llmJDgM)yYI-L7B)q>}pL^<)t(3TZgtin8p%pd#&6)}@S;Xff1GWV7)<Z|D(4O4nOvxoZko5IER8lWmgVlk!<J#3tVK24$57`N4%t(Sfj`H3rkJ6IIJMoz2(R?PEQHJ<3~gev8oP5?#fCi6rGM_#s1(G_LzNG6`~}J|}CdB9^Y+GYjREB>I&GZOaI15OIB}0^n6G8FgqGP?}0$DJ7QOQ5VD<41`~){NioeAyR{Eb@2(f1SdIxF&4ju34}8E?dXxNk_sHBXFia#BRb?6RA3jPBjmeeC6$q*1evN&kA^+yAw8PXARPqR$}cEvQsB?MTexXzfA_CD#ob<uTKAu&{#@%9UKHJcnMLOM*}fKJ=hPi~%<1N?#9}E7d_Uf}`&$&1rd88d=<nl16UFheAl5>>8HkT`9Un!~qmpdQ@RK<8kF^0Qd1I<7U#F^ku4VM3@$1tCSxvi@(&-m)dOLXd&I$vQ;Qcev$)q?%m}s#~l5Q9*)%oQ2@YF;)@(YOOM)&mFn?x7IT8~a8NrBEFxB?4W`(OBGlAb!8ffSI_eb*YFOq8qUWQr>v`@q5=`jK?zPKI1AN^}}e`_yMX`DMcMS%S#&NX3r-U6KmEc~`Pz;KR-~3(q;&cK`d+s6{?!A=x^Jfqrbju)>>i4r0tlgfaId5H~j$Ng6z08~0)|AnT^UDBnkKrM2WGDRly(PjpE*I&h4gK}scnBkBenZ_p$mx~))o3sFz!885Oz1Pivp4U3n@Q{J?mZHEgR;QpVe#t_`<l1WJ%8ux6NFk2L3=6{hoVX+TSIgqxZ+uwo&eV_w%Me++eNM*JC$OXZ7WRlGOe&SIAiAiUuwE*<QKgDI?=dE<$XeAd{W{YE=FT_~VJ#3&PMDb$-;74{ML|Y3q?jHeKBGd+JaqSC5IXd$i;hE*51Tv*)Sn&{$aZ?J|+LhkpRVxEQcuuFCP%044w!+m@L>&xFt;w(!W7$r^6dD~hLNf7*DHTRYGc1#=mzVWCV&xzT?($h~bQ2Ae3R`QD8k;bDV=><xdFG&NSFDcmccoQ1@$VW>Bu$vq=C_msUk+y+*yJF@W<?llS`<HT-1Cu<cpMf$>428uj5`wkSErCkA8=9c??g~t^rQ=W8`4YB*YQ;DaTbw<@l-LhUH`|<CyOL((4Q^pB_tqhH@%nR{9m_Oi{lA?g~6^yqqP%dw|cWOpa7vIP!7droc6DaSh+UnMgW@7dXK0WMQ36|NarPgPKi3~sv^}wM~qe1?xcNk{+}lRL+U11$f)m2pC(a1)k&bNHYP4%?5$5C6Ntfp`mawq10bpdLU-RGWBIvN+d@o_{*vo&(9KA&&RGn{tDVx)L2AS3E({N8l`?1^QpA^F{@z%;P9wS++MnHO9FU9Yr%do|oQ<+5AV|m0;l_kv%b=r5<2W-dJf1p95kcEY`3fnDcC44sB0?hD#;je30Fy@$q!!ri`YDVqQ6?(4QvOwwT#>n|I>mD(zb2*dsvA8@x6XVa1G`py#ii1uS{2k>$aGW@*ehw|x3LRhN9ad+iD&On4x|C5q>8PsuEz8+3-X^FMdQ;HAEb6=B_kSK0kBbh*LVfR4zehf85{Q*6vY137p0%Ov-e<Nz4!IQJ`z-5*CZBZA%7GZ7`FKQ*}NWRxLrW^JMqcC#HFxm5BF!f0JDvR1GGrs9_n@v8QBzMZQ|yrVA5$Gb%u%X^rv=8!7xzU@VUXDk)yCjd#ntfZqo-hXcpf8egDIg*FiEC;7gkl`~qSgxk3ue;#r^ALBG6o_31N?;x&l`U(l;^9gn7G+_EQMxX8nnuqGFiHq-a)RMZEhB2aWCkm%MWwo@zb*O?qT9hxO;9!Sj!Z_wUt1;GC*DpJnz5aYNmVQRHwcmR(HDI%*d`ZpE2Lx`vPy;^|<QN$*D%oFsrWXBfrGK&#Qypifo0s_(o8;Ua~C_uDI1j@DuhBLZyMR7>a?v3Lrm|2l-ge<#M(SgAB>hbA^$}x0_m&>(QLV*~r2wdt8DV(G=&j5Jm@U@r-%_NpJsc^N?#T2XmtYee-r)GMnl#0z*=+txp?o1bq;Zs#zCj#sA6j;>4hEte)*_35@+y?Ktf>N=@krLqLMr+oRVKRrV77NTJnoS1P&PbR=O)(F^Bova;E*=|boYM<&m@w|x4mv%uB8@eB=^ve?Uw`1#`G$phPtRFVv#UTCy1sef*Nu5p3nA>1Y#)}CA3U7aJwQ#Zbdu~AxjmlIJS**XYBB51f(?;E^luIT!caQ#W-9PM1IR6NG7cE)sPcxs%-Uw5QzYbwgb>g#D|sT5L%VQLyu-YJoatG3ZN6e0irMxdsrsAG7+8Jjb0lGJXr*x>+6qqha$5t?@@BvFnNj=50>~*uOzV%fl2hSBX1CmO9SF5kB=RVcNJhq<Zv|-B9=}qZDn#E;e`E`|Og07*8ec<*BKO)~^=Nwrqvv-6XQ@fTYLi46!s~$SSOCxO4qrrd3=jcG_ZrXj972@0X;&>l{9!kU`=j_4J_~~D(Ox^gk^S&}m10#q;Va(6<6vb^@V7IvMitFZ9sl^-3i$YA5O0IutTUsIQAJ*}X}Tdaoojii&dEHbk5^Ol`)e_wbU=0y!|3An&Y#o;Af$}lzvk?6;t#wPH)jT&P-b=!$i~SbCi0|F&~p^Qb?A6;D+XXyEm$A{B4QDcPo-A3{>F1#+>O+}FZNU^&NljR1(o%su)F(Fx{9VOk(>TT`7Vf;0?)Xs1q@CHVUl*I#iBJ5xBLH-Ka_q)muLC9b3GwK&8~wy4?K-QR<yJ*z&-dRdZ_?&$wrgW!q)i+(x2jMAjOk0DW;dmiZf`iTHD-p6kabS(i>#1%Kt-+uZwylWtjkuBI-t#8M$Mtq0kF3YBdy+tfy2%Zp7pwcTFtuxa{MTAR*M3Bd3dHrKJg|n5tnJtbZgU+b|s#)j*m7#_{<!rntISCl#}L{efE>Q;CL;)!)}n;A=AF%*7LGXl>8THKu`TQx5Ao>MPlAZ5-{IdwD3qAYFDwenjeQ6!6KYkEeNM)w1Xwpbk{k!vxK<&6kOV>vHAWex|Tm#8g8$a7noRY+YCYn61;j2qM8$ww;CMIqAr^?#|LCTm@r1Y+wjAYq`E`-9uahP(qb}X^Im<jMs2!iR&mD!{E0w30f>;M7j@>4(vx=I9i^XT^dn`M!mDP!G-rQ_>P_GDT8u;cF>RUiF*CohMerX%0kPRjX-eJ3AW`rnw&elssx-6usTj&Zr);wk=}5jOC0X_CEw+ny|l`9B5wGjD>Z#krE*ceST}~yu{p+4T3G5$36$NlF=6U$FMdmqbpeRlRp*^C-kS7<otqU9)vrO^-B%kJkxvzBfXwzi?xYc=bXA9zg-i+zFE~2f02Q6TgdCC-Is)&V)5JT9GSA<68>CN$oUJMquSa!*N8YoA?)fOhuxzBde6{Y{9!kU&H^w~@PW_4+J5|#>6<<;aDr%ZUd?fP8Wq33o-anrepl@ryNsabvm!YuBQ)@j&t<0Y}=~1;LJRSUrw+U~3Kn8>3)d^`%IUlda>#0k}g#lJOso>O^r{_ra{8xdIa)v*nJ^T`r(i-3<!6j%9;D2%?-!aMmB~FoVK>0N$Qa``e*?8d~pHTpYoc@Ro1^WnEX;xw3+>IOK7Y)(I1C{5g66T-Qu?2PB8*xjxypZ)E<q>yO(OB)by?z7>t0<ZY15x8?r}**OMc+*C5bkIx-K<z6vPH0|Df|jd61FCFMONg88JePFgd>_pS`}!cK~Y0GtXh!|g_p9n1d?8#&GwNM<UkO{DC=>&|3*$;=hBwqXr|@n?|Kmnss%<HYk}wwihE?it-aGVIm*U*I1uA#juAz|UM=QLEnaQJupL&s>nB1-KIO>?#jwAhr3VUOhU$FyD1vdO^05AHAD+fUERLlVECSkvNBpCFrsdBK5xpB{PlRguL4~z{PIr$SSA0$uY6LmFfIn_SOwBdPxRJx2NwPMaJT{GY=smue9Z11~jc*g`6j=ixWWevY;hbdWv{|!me4@5|54*S&sC8Nuj}DjkI3eX3MCOrXntS272h)2%hlCKuVmtp2RqJeGHLU)X!wZ)t8nY<g_Iw=Sfs7N1DgItW0UY?O{q4O;g$*EQC%d1R6u%R80idnW?m=(3n`v7V-sD6G?9&>eHgBE-w#eKnH$C=7oq|&m{?!*?oni__1<}O(WoPNH1>&3L9uHKQ?D1gwG~JVyz0Uy=e1buMvaAPAc$ecz*RRF=aXnb44hr|f4qj|+$0N->kG4LHo^1~zI<ebFTG)OZAZRQ92ztb+VAuS{&`mT7c?OIH0F2L1n&1!6w|`IlNO77_iy6qVxg9Y?PD`&~JM=Le8-YUU5<~Te(pR&&86pfuV`EO1`~cXF;uHFn_J1kbbVZh#uVi&J>V=Wnc?RwBu;|~53Jp0VBuUt3=*JLnrQNA*?%3s&nr#jJ+}K<4-w*`D#qqy%38{m-*)<4EEcv=8`iIC!b1geTfYeMJ&L>47+iNErUPOj05L{Q8ZFq!-*)g4HRvP0ueM&s`0NV|I%(M@ek_eKj5I5+d8!#TpR1ackY1!iyeX3eonqwlo_kms$?v4VY`KfI2(kv@n-)2Zf-*ef;*JRgUn)^kX=&toLD)Mjh&AqtS0fY}ZbE8|+RKN%2IPE!lN2H&obVJ(vu+FPd7|+%gnJ>f4b#^}3e6qCKA|U61`wE=SORzcnyWd$heeN==7+Y@RY5ekTj}V>-@uusF*3d_Of3!`w66&MP65~QJK2C|`_M-q}fyWW*>R^%HM>^Q}VNeoq9;8BESagCLm3?ol(?d9u!ma&a`?&e&oc6qVW>@v%+xPez1AM}9h5Fuf8OGVXC5q_0w;l)qIk3KXD`9t|Rt)S7-SUP@jmM)0Y8CaP=~pLR2`u4d5?yra?jcd&QpJ^V3Y;kDKY-W@B{TB4QO+7+X~neO!w2&`;5WQrHZo&vV_iH?QB>vShX0UR5X(`4G>i@wj(IjiA;2Aqe#29mu^3<8cVaJ)2nSQ@dJN9@Jxj!7I1&xccqWh3Jfih1hbcA8UKf>Go?YyA#2M1JJBN)JqAHwmr{A7}w@;qxeAxi*LVxW6bfDPX#Z`{imK&pI$orf!otswRJM5R9!^CshX$0zDBWMoV`X-sT@jf-KwLeQ<f5{ktK6kotBW^=&|3#-LM8Ou2B7?h#lDg)`05cYJEH*iq(-|MG;yP5?Ig;i%GY=%bAxA+8KrxJH4?Eo1*>QZ967g+)P_q_dJz8QwAf^fz(xnx1TdZ5#J%xuuculV^^qx~vk!&ih_mO5oOf560A)vp13ryczt(ng=dx@dqL?|zSxgn4cjM>Uv!Jen=LNpaKL{sfNRoyqWp?ibv%}g7`q%r%s@KCh^vvzjhd@<@AfLT|G1qk2vxWG}DrBNbl9`_|pA1VS-m6dZr$gydzo((g{c4`5r3g%J$5%|TSQJ1tdQ)h|-*hz!#cz+vUIS0Z>7IMO^!oF532Z5P>4yw9fdi_()9+@js<r+h0bzyy6ANlT_om>(WG0+{lQ6Se9?4%cqS87^_|4ND?B^K?LJOuG@&Z2-Yw$ap8qC+T%vlDIUOLL%-sW)2T1vF)O{;tIl*N}P{ez}`tFbn^DX9T4sqKiVZ1$bIp(=;e!6-iuBooB>%tsz~Vr?uCbS0#BYp)5BMZ!b*TUzIp2ZAUsEZJq5-yFXxfI;@o`MSXw^A;>htM{m0bTM`1#h8c)yRc6yxZ4{>yMXM+jOdA@X89BEYBOYH3sh>7zK)v0<$GdE?&2p7y@Y#DgFJS9$jC@*@(f^^NQyI87VT)@P4UosYpG2QmfMy~I)EAzdi^AFFtIn^G6#v}ksg!UMl{vG^Ov+`Bot>MV@lmx5IfDvH&w~dD>2Av5!QDU~Z`2cnmbrzg#Mbpumv+XZ?4g4$;e6M-9(LvQpx;M03Pb6Ga@HCUbLD;LqSw{8n5YFHl^XN)q=tv0uPl~C!G&<B4?D>k3s9qzT^_?&8hl@c3VZ-bBQMc(9$MIpLl`B}?)dl4;wk}j(^JBqELRrVdVj}$-RmyhFBw!=b5p22%FKL(Q`;@?tTbirbHW2ElUY1^{|0W4idkl@SqBS$6&aA7zqI-|%wseOVDU8N1Q|#?8i^95R%C3MfeO)&TCrX8DNxIyPs0WfUrSRBKYnw>xRp}0sq(MS9WxDasOvm!KU?5F*--853ty_QXAQXBx8ADTH#t8#R{;bD$iN?fC3=~frR|l!t1dZ5j>@NusJUb?yT*hmeof$6W}D)N-$N>!jVaShkvu6tBx%pOi9@E4Co$$}`NpxX$|Rczp62s8KfdbUOR_(!Pa`H*OGCIW5wyy@cU`e{p8Tm%IdLH|)$G3#`;kK)^afG~{6s*Hp%>jiKkbNEzwrW_m3i8#;^-gGv%aGO1qJN(&GZTQh%?eriXem9n~hHEV&bKVQ|OYBfptd*zdh@QLeHw2ZWD%B8keO}b}UKItP{Idspn4W<#WU-vgVf2k<E~@dwCzWZsl~SA%d0LolYPpH`}4cy*xagMNoT#gNmUtGAw)LIV+gfAkhWoqgtynDnI=h*#(qE;s(o?budnNU$NYH!9=2|TdF!H+57br-r{Vqbr(S>h1g^XFxk?<BwH~kJYip9BeG-CF8`uqOZT|drN0e@g^(P|Y0?Tbf8vOkl$3eVu)@wZvEQiTuLAnBGo*YVm?%wm00lI}br~b1W-ecQ(>|CYUej<oLdZPJXA+##9bYN4oZ#n)A*BQrHIP7ND{O0KlMxP#6|I6C0%D<nf^82-D--C?9k)HcVit#-;(!tnGEq?~oWNu&>Z5~Z27*VI`I42?0$fz+cX@-S?sAiPEj^|`{vs329$Hty=KoO7M%TAHGB^bp4<=wz8Z6)n^z<b#zjAdeZb_ffyja;5eGy)r(*isVM@$w8_shUdQ{nQj(Y#IY7BbzJ41D6idlo(nmShawk@1-N01VeZFx&;bUI=?_xMM>~Ysc_+pl%{iRii=?n3s*htfSyU2-+xvq90X^G5{N#vIm8S5ymA%(9#+f2xgDiRDT85`)!RfWD<?%rH5zIfMRdLa`sKj1C~RjAu@|6#CzYUI&jB<P>aRAuu``|>V4*yu5=JA<ByHhp&X;jkFeZRLYobSB1f~6`%KcJUsB4>yH*Q_Ssg;&2={MC>(^W9liMl^o8c5MBRJ+u<;XY@PD!z$tqi*#|B%4pq{U!fg{A;vYKjvNa0nc0%w>O$siI2#APm;h6T?G^AJwHniTQ3PhvPW|{jJzvmFZY`S5pD0{svQ?WBe9XHL9rMIj$q53f1dMCg78Z@9NwSuxZ#|{*fdCqAk>hA4Q8<RXb4Xfa}+eVqCUtRTYHYP^Y(o+>S8j)yN2r;Ia@_MH5-RCu44CaHL_$WN+`fe5j%v#(AcoSoQ8`!wGkdoG)2QxveFP`*U01UkSG}n3$&!&%~1<hX@Vgjw!`PuAZDeB@JcuBkC0R<UWuj_8Wp|VuVLpW5xF~^0f>?9+2hvxK|8UMHA=!O1*_graa(Y)IAfN7pa?QSj8Q;=7@;GZY}ZSRPr3wq2gTe5DUMnc@bBzQ$&~q*{)A6pR9Ku*;@sB%<t=dVA%mes;8*+raUe}Ze7=k_qasfGmt(j>^SH5y|OwXihZ~QDtWwl($2!K5l`P3D_7Vk8pfsVK(Wv91kz^>Xq%9Fdz&fFItoHBcS>s<B;31jUNJHU4W{A`xsb~>KcBZMD6?sMpXx*OLOzpiMS@y(S%b0T2gy?w!_X#tN3m_EZBg+o5F?=^5KuJi#TF%CLi2qC+Cg|WN4`^$NqYxZxmgtE6CP~3&Eg7#$3gT*e~h3Rr%W@(aB{A}n-$1>GY&<^@`8$Zu)_$R1u9kk>?RfaT=k^VG{q>EWYV=|*U+%Tyjo!`&>>r4UhHGES8{Xk0<4J*uYCU<3KMAsA;Uy0Y+@tEZ=L&(BF>$DqWiL7*GHL~kByFB=F)rw>m<KGRhrTrT5DMH3FA^I4hSApj5GfNEuG_*Hsx)7JYcQ(@ieWt!=6<G`17w?+SqPz_S>`j;f+;xg5r%sg9mGslCV9JQ;qz0GZ0wnc!kTYO&vmCdFEnH;Day{LQG|K`rjXT^P&CKXXs4^Y!w^kO1<DlWq<;BA@5LN`7w_#jivtjx_t;@?wqeNdVs(_1Q%wv(#;YmKefr96(Y-#g?z9-kOB9y7c}sIAr@z!XT}!OG#)feB!esozlPbv+3`C*-SAx0Kv;v-*#r-(t{<)ln7R}ldUxsv!7`Y5N4to!=0+4!#boN9sG#ZV?GM)y%JLcv$iL{n6ICElGnj(&-83u^PI+4|t2*BLGG{BIFsg$vxl+WAwDO4}$3zX%j9FFOmZ73sW>!D7x8oCnh|BdQUO(tLreJ8lCN>t4O~<5rB=-P7I9c9qJlQF;fPJ4o%&GqV1&70CKeyK}kM_4dVvdH~_4-JI{n>@-|BLhxKNds{r82$f$Vk*u=aXao6gKlmh-9JXokRemGd#E?+e(H_860k6>r}`2fJqix3q<i^JJfQ3M7IZct_g8y<Jbof*DZj~oT-xUgGz4DLembR*BG`Ez&J>uDbWN|fT?Jsl|E@Gc-^|c)BJf$xYNVxZ-%KzVk|n(^F4|eGhM(cs_Z98GAxcQy!mg>AXzWJd*2yl7RtpQk^`VF->E=xw((ARl@D%>W&SA@v5zfXbRc-A9ZMGs;XtHoEEYy4He?m%m3V-jOkVFay`GZw6woFw!#xaN6KST+a0|-prTAlagC&+`?Z|a}@^C4@1}rT>XzG5>&Wbun!_uxsh{)iPPjrW$SZ_ind+eQoAK3)E-@rN=Dq}7gjxKi<AwpVjnCsmP$G}jqe8?VNr7=DCawDY5T|<5$$BZalA&Rn{PhgY|h?>12DD|t^g-D3er^q%>dP0hKi0C1KEzLRyGN0wY9^=H|1VSy<@?H&QogN%<O>l|;7*nCL!+_xA6tqr0)dB}mm_uLr)Oo~1H+JmusZPYg>Y_Q!k%QbewHg3$f)IRg@HrHn@KoH((ZWAhb<YKIvuHuIF-3c*_sQnJfOaZ;&}n=K-`}}Z#Lc{8|0`!BX#;UcdpR7zo4u&SGmBKsv51#$NqYi^K-jYY2d3f704O*FcRF)ggmIh9)Dg~XlcQ3ZsfF-L0L&$s?+IHT1w&$AWRn}G3|E*?)sj%lRM~d1V0Z`Xe-|kAgI=9n<~W!MXnx|It`whUE1Cl|u4s+?yp@}PO<gE!#54*`U7y#sZ`<w{Ulp%3`%sD9hl)ncT5g*(L(t)PL=5!DV~z=CxEaceDrmbrOf<1`gjGHm>D;ZkqWdwuZlZ|_xZ#A66&z2O_;?dvdU&ZS-^w@wH4sj9)PlXVC_Eab4MS-gz42b$UP@q!N0(NZQcb5IT%2<xYYTT%WfAt`taZ~g05u;SMO?<N3S%)pns~gYbRUE_P67Q0Te-@7QsXNXp~95S!D{WqUg}~-krCMP2re@_37VxEt^MOfB2@m-abyZJ$5URloU=7&ehO%^9N4asadJU`bp96!q1EXI4Vu_2J2-Q^0agMwc(hOFnWyOq1jiwTsxp49NOrIo<zut9C^clw)qXZca00*cQJ~-}qG$4mAQ5`UwAg+b*AZ#zQzUVSTj`qz=$9Hxy!%!MxG6@;1-g8*2uzwnI_TnMZOxpiNA$H|JqM-SwCy(uM|-ty9T@4+GDX5>j^;1SBbanN_$)*ADzz8hLE^kC)oKDb_61F^ksDZyFORSTFduQu0$yhY@h%roJ->tYDS~r2RU)6a*Pk>GEGbofTcu>_+Q1Om7bO@S1-7OhW?PAtrH0RydP14hf?fbXQ_<Rq%4rqAvzm7Qv*Z|Yj4^zDKK(6<(RN{AU&3fqR_N6R9^4w_%<N|!Xo<bnm@BDZS`q<X!-fd$+uI@`9H^yJGn4xkS@|l(3-AGGM>ivre5g!*T&02NXP(+k=03u=t2lS>rdAqJ39$9TJ=mJ;20&DMe)jkEK3jmh<X+h-Q>A~;*>NJugPtr?!S=eDir0rGOgB|<g_$Mkw3BQ@jxugn6I7ZiLRB24gkE`c<}1|wy~la*K(lZBe6Y4v1K}=_<(JQ|KI{;52##x$J9sR1Q{U$_=$Rp4fzcosM9NRlJjF(L!*&$<$mt)O<i2}8=<pvmJhekXW0y%xrhcrrI(kIADo=uF=b<WeFP!ewZQ`ht#Thdogh}|#rhi@BUxMCCEqJX_Sq&UY%Nz})a0Zd%5`Ie_FJ?N$JuM)^VqLk;0g14z?5PpZ1?8c}l;wxwLA@?W*aA5FlI-YEi=Q9zyc!Pm3i)<@H00&<6DK5egm58AljyY$5@JK2@7ja4O&c`<a<(8ZFGOocYtYN8q}lkiGFHjCBvVXZ+1|f`^9$Xi13)KM5FmraYK5}7+_qavk=f!QwBv-DQ%HT@(;f5`T6yfB(Iq%L{aO8FN9eQMCS1@dK+_d*btE6ABLB=^hAM$)S>2-kF-Sgj0>P>IiMr_0IG90*-<eioyLa0~N@_-zq_SF9{*pi`@1p;vfb0y90u2r@s;)Z_q9d_)G8~9;x;Z~9nRoZUj1LY}?b}5CyoLu6tPLYNlrHP>oE1|Qh{(pbHAux4@o?fomRK^;aY4{yl2KI$vVOPqII`V00bb6$@T`2!kUGZ)mMkS$%iw4@jb<d*nA`V9p~LOH#INDwL;1-Cl}?0C?)QSiQE(IDI2X!a#SRh|FUGQcP3da&IQ}~gCIcWU?Cik;&2Z{Kvpl~eiVzG-N(#-Q48LKcmouN;<poraS|MR3p0$XSU|mR(T~vWxIUUO^Kh*;4QADLPI%`KlHc|}_iyJ_==oM-&i`%I~3?R5B39SCbKxY2XH&Mr`cVoQ>fwlOAc@QXiGgL@;S|#cr5W5m0A}B~#5LlIrlCcyyejg=}yGk`Qh&mgS@F_B6i9bbAW2j~q8uy-ID?F)RA~?DgoS8nIChnUM#LYi*{8%N(0msMzj{E>lSG$-IWnEfBWIIF`P5I32lGhXTfy>Co%Ou#c@qb*G#ia4sStC>WR!!vf8Z~eRjqr|^kpXK18RLaHvEWyNStJ|5Y4YQ(v;k!n-<6QUvy%Uxt47nzjtL;x7{O;#VCUxEIjR~hYCrL7W1@8bM)X33JnLK$icm)OnWrFz-n<>ohSZ@yc8UY(A>0*_VS~GYig0l?nnFz%H%kBbw+U3H+l6U{&^Q2>u@oEBq0pAo42ge~PG~@GRAjZtJ^$M#2-Xk;A<^^`=(EZhpa}we{c(;BlKdJv3UQWJ4!Ql0pqJXI3)qlE9toKc*puIi!>I<nh>vPL?>c5WUc^6y0ieAFC3_}EWkv_TOKF%Hd4%J`K>R)qbc1jhL_-Y{nIYMQ?}*&_S*gw_#9*T)6tk~=vgkm}#}N*aIMvJwskU@3JqJ%^M^67jgGN%Px8CwUJ<Xq$*gL4)Iqpv$d|)#M(l|t#=+l9>UwUbxesUnIw=|Kp!)Yl?6GsEIT+YRbHzcUGQw`h!yC^+CFEJ^2<r)277YBrl3&n&BttzDzXhOhk%2RUBGv7j8a=qJ#{6u+Z2$RIqT<>j9<FcU}i!aHv8F#C3s<Y~|em#WB#=o%O2Dy56*G~z}A_*2h`$StX?T!eyJO2f$QYR4=Iqi4}tQP?Z#7F#D)l^sIo_`<$;oj_+O$gZ$mXb1F?<gtygLPNjahGFu$7<vj|AKd=CAr}v)-S$!x^x;3<CC!NG?E2@H3zg}DLaE|*-Vf&U0KoAD|TUz?Rd)@Rkk5)+J}p<0YVc9UaRHWlk1QydRA^t)y422v(S)Zy&Nd%v8;jMZU1KP9QDF$mLE~^$Z%=MsR$uLf?Rzvu0bVb{)tcvBWt51bVrBk-Nv)m5jt@;{)?DtNgi0YC)@gc5VcB;#14?~NvP3?{KtpP(1poG2|`z#Cis-qjOu0LL5~|M%559L8K<FccA>F%IIe+_`9G&F_tE@xOsK6iP7v*jiS%3iJPr&uRUCGib4%-;mf(|ZHIFGcGiRX1g?6kCv+Q}6W5*P4^iX?3;-PwllQ=Az%n{nu5x8t?$Sx=|Fl$+Ub0g#wj57kosq|Vx=4ys&D@9c?r7SBg0+0UXD-WhK<A3<`+`^s@?Bl^zkuhZ6njh6+tt+h{BY8Q?4c#u#wyQx=Wy_d~(o!MidQ<JOIhauyb#!RjAp;F--?NWO4EZ=B(<lAw!r)-NQ)68+e>h8(Q_gC=!P-EFMfcwcvz^U02vKHpW0ED%WzP)`<DR@DF&jX3dRG6fN(p@8n*@Iv2&4x^?7jM^Ag;-j+Oh@|aDtqVgW(~w3CarZj0Lv@8J9R;7z2kX_aw4<hI8nyG0a0EfJMl`;o!fIz%~^zT$c;c7So(!a*VWw_EUj-{bI@rF+D2TyehOHER{-%tB9@tjpJ8j@U*bU1#~2b91?7{iU^u#yqO0V2}`5g5>E1jHsU^YGLLdk^kSgL`lVJbuL`z&5DxSI>XtXE0&x^Fs8Xh*unG|cFvwD3Hm^UUC5rw9ZdpwhrEz~{!T_S<8``Yx(}}06?aS~7n}XrQ^U+8P`DU&LN6aJ%QqRR$&Om^H@HNsiuXi;QzEKEfEx^X@j;?_;gbUbb=Nd$cr*BAbS!?32RV>nYru7~XbJ<-ph*5%1b(f;4pVL%zizU+5r&C(|tgxv3PcPzRw5w0hY{2up!)_lSIE4YL4WQ2pg+C1j@S`SNt{=al(<G^ma`dLr`!j2pW{FX6jdITWrMFr?!@g+~w8l30m<*-;4p0=r-w$N_gAkhgVC|%`HvZeAtU6j0ho1hoguZm%xztQ#f(~+tV#JQF%6%+WQre2i9ZkFWCxJ4mh5o#0PX-;tmuOP}YK}W-W=y$k`dUcS%XE1+syGuXjnmE`h7V7>DhIdTU1XqKQKlVZjkSqPL^m6A!L6|cTc<P3cy<#h2$<4gf&Sn3ZRVpDhm#m&Vq~nKrt?kEkq1Uy3{ykMD5!go&WOWJ7XQp%=fR_8?BHP-#*}x>d3~+nk9INnos=zggmS9>xVvE@T>-wAjeaSE%sFeF$s&W89@MGahd_qXW2S(;iJqm9!!NThK+KLAI)N;X+6RIU9FuV5vSPZYWClU1k!`d-G(V&;7(El*r7?8<x!M3Fddn<^g2K-P!Mp`8+#OTj5gz)o$CbK)mZa5Quo3dxz?Ad-U~RSf#ZV#)Ee$I|gg0t<kA`h&Sb7reqb=v>iz$CoQ>FjWmI`L^&=-53SD0pwu7e3@UY5qJ%l>l%{;Dr{GphPPwrQJD#$qeW{#)n}3{$J_Fb#8bX`C7)*i*^%avZtS$f{Ako-x1*x}%}o7Kl=HH6ar7?#!ekO+Z3@WI_&xZpH<^T9yOWx${Lm|EsLGa?NXbqP<#2SajHPDChz%rV%86J+iJ!xj^vGSH8n0gXgL_NvfxFdI1U(gm|Qz-TX7_y+Rlm!4o4=!_qRRkA3rust=}WUwgl7l94$5COrckH$`&;jn0{gXh&|#ucqDursA&o3Ghz0lCwlat5E-d3EI-K-KW7V0u*6aUPu_xLK5M`qObOqusYG0cF`RqaYV>!d1{kTbuZFG+m6XZeqNyOq-LgP0E^)Aj_*2qa{*hL$dY((D=ZJR+nPTn{*pD@;2?~&U=lo0aCjC=i<l<VjP~+mU1zU^NhL}N!18<5Ki}hZlI|GjW(RQXw%LwcLeQ6aE0PALLcUP&)5tByqyb5s6dF20sbf1K0OMIXb4cr#D&F<X?BIYHt+%PeFdMlQX#TuoJC5&kyL$7e+UH$^tQ|4T12tkdz!1O@_t!=ies=Rxjn2(9&9T>)2=cz2@w04P38&#ISf-+ZEfo?RgPVhaD8R_??lu`w!abpp|Hym<au?V5hnv@>Kw*QzE_GCJ0tzm5XyLQ*$d%-(foIs!sVdW<53$@T-$M{$`a_M>%tZxHxz|T)_x5&&W+2u<6L?t1+`R;k(-a6Af;w+(xz3OxG+rr}k&a}a7Week;pK>9-c4*s^Px(-iCz0s;AGW6l7v4-)!_TTer4-%I@vdPo9s4*a`guT%2y-iDBPRXN}yUb3<lTu6BB-F!0uFOT-AvCSULB_&LA#w$Rh&dU{Y}s!(}@ERrguJ5DE8bXYBj<9D8G!YL+o$VUtM=D|E~qGQqTc5Of#`iK62DII<BSO<Ss1az<kb;klTaI>+a8t8PS*t$}XS`hA}Q&Jt-830l>{J22zJ*<abbP|+=6HzBH7kyih~xcS9#2iY6Q9sFsz*z`3iyVFxZA-!@lL&7^-Mm1c3|0&ze^{K4pk}M1shB~u?#v6RY<SU^-Vr4r-BYJP#_dtT_+ve@}z+}-dhbBi+Xw2?Mjy7*fJOHxrhpE}2kZ9KOxv?|>O<sQW`&$A_s+3v=*WvY=b~Tii$`j9ZBt}V&W<heFp^;N3HSt#})n+CPR|V$m0^)55GMHBYj_jBq+Q{ZuV|s<D2e}zKkr-jwjtio*nNlUQA{vxd%*E7O#)L>YVY!k#Xo?&Olk&T5`5=6-yttdBTv*hp!8jmFPdQUG@jgTY`i_Exa{ey8>gIj@R<g0EhcJSz*A?fmX|pWf;44U8FoYg#dy1Hn8mRJk*u3Yb@v5@M>U6}q*$k%tvU)Tg7fki&hjB9Wt>h2-^uHPpMHUZg;1xpE=deLoG(R}g5qUD~>$w$bEPY@KC(<;pK{FUz5;1Qr>i^)%5BTr)6Jp0vR`i*f&1d46cMRe|IO4<f#+|#;mcf{H!vL3}5AuRUH|Lsc0jX*IXuh*4*dy*;pOkbnwe^tLz_5zaXzT~Pk8mWongmB?Pl90t+QB`3bN%r7AMS@K{7R7Pg8)pi&zryjGXy8mIQZ;X3>t~+$C9j1e^-494+kfwmrSSqr6kM?l3WtnRC1-#T_KDBYe6mRqOL&{y^ir%C?)}l0Ac|{-KcfW@<O>_g9NzNE7_?~%jwm>0AnH4EvNIJ#avp!U(R{63axl0Lp!5G4r!>%xx<n9aSOdJ2!{AHrLlZUb3TCx{1fP{(@Ht7yU`tF%{jV&W5~v%$V+WuRKQPU;O0Q-$IhOXNYX{!KzsvKNyyD?=h3~<9~@I8i&{KP9~V7#Og5)i`$O-`j%mz#j8I*#1dAB+Xr0x&B_ETcu?BK(3Gdq&NZEw(`Gjd{@M}zty-y3TGDTiw{72)&Nc?cS2@to=lO+wXfvBK;U;A;alPZmX<lz9RHx{kc87DW5;EHUPLsGE=o?H)VKF}5K*$yB&-W*@}G5^@gguCV2eq9IMxx@dP5X$FIn(~&JF%;%T`N_3O=;FQqqO6FQ6tOeNEKIRLRcf&o=?<pMMIcS^wew0cPp|^L+9)~p<&blWcoPS^R{laEc4G{h$+{V&m}qvhi@BsEH&?4CfX_nfdCEzY_FS0Wovi0Pg8Hxa?*P_$07bhC6?scQ6yk@AuWiaxI@%1AH5~yLh3k~B&i<MB(sEkY?*$fXcmF&DCJMV3{s*9k<On^_P)r6dT%z!k3St<a?%M?31~Qwll`pWDR$xJ+`k39}Itkdh{}ki&mDrExxv-MdqFj4PgptgfqZ*+^L3HIr)sL0bB?-7_A&3u+ft;WtVSKO#ru#)R_BB)R^Sdw-JdHgAE`%!n9~^KfVN~Is$x5WcA4Y7tdietx+Ta{R1g-pL5t<BM&L0%h47?7c*wF!YJAsYSMq|V@87M3pV$pkX7S}NrBBg_4<`G$_c6nAG7hIPhvPJZ|8+5$GLsxSURzrrPTu$G&hLy1_Hcnr5l>8lvJcuBsFH4_T6sos9XNP1>6jv#+<evRmr`GuyAEH7g3Zz9Qi8ewE+4FdiOkW4q8MT(0ti_Y4Y>nDYsB}XOQY!;a5ZlVb&W;LTi2DE+DBe3T3Q2iOrh~d-w4&WbDX^Mhm5frYJ3^Q+fezE`VZ#LUK-E5oP8fmi-1#6XWK7a#QdB2Vn~+TWM0Mo5Mjz}u9Xx{002jn@TmFKkdVzUTQ&qRfgR-M;d6^K{-NX-`ylu1PLLYlxy9Uu4*u@F1&QmrX9RPJGxY8Vdsn%A!Q8}(SO6;@<4W)=X{9_E9PK_ZHlkD`(k}<_%RR}O5JisGeDSH?E==<UbkU3{-<0OX<q8#fAyh-k=AKxt}|CKY|dD>~PtRL^q-iaxjtRA*+^JED{bCzod(uFDza{+c-`p@8j@a~$XaU<Ru!66r$e^9LKSNjM#b@WkvfwUD{L#6|9t*3N<NoxY7(fhY0TX$ZS&GC(2@_@nJS1TjfyY&3Re_0ZPLs$~5r+M@G87ZG#pCQ*F`x_=;IT>qZhbN_MCTA5#)%&Ab!mgEBU;sFu%BAv--XZ6aB507+vmg@jnGvJTZlu|$M3@9}qc{Z?^0WsN@96^*Sq`kg1!j?;5;}p(VRs1|^Bl%>R=9Zrn1Kv*?FgYFMKpz>gf7GgjZj>uB57ea4O+HYMh2moBevklCW9|JWwfjZV8l}_ynfvlr@{!B=uPE_P+-%JbGtQ*HArV<fa^#HStYEwS&#3}Vgv^*M6c_PK;Tix1s$I!5vuse0U$?KON7SYeeqL?orIELYCHkI)v~&MXDRIiu+pNn=T%#+Xt+1^PIgqrD@#|~p0&A*!^`+H!0b)3Ay)aS;9z;ziL_E~eRrQ(PCoN`>ZQqEXV>X5F-x)ST}<r~dFd6~M<`(<50qzcu1d7bRbm;Akv5p`n1O3gZag*!Aveg@#(A*(fw^~eMHo=o;1UzQUmx-(@DRX^_~O*CXf;bv31ZY@z$Aajh*26$XB?s65h1r3{0s6aA_a&8^+YDhll?ai<VrolS;84n2;L><(XSo1(Sv!TCRJKmG4XU*4mvUklL_T^+cJZ00Nt3Sa!8$=6t(P?_D6Qvi8|*fE0hNG(@ZUhoiA?URDUk9D~R}`yeY46ooi`Dc|mB$&i%1cg(#dLEvP^&UG38QA2o^fax0OMb4&?2+jMr**{s(}K~4P6Le*sPwJ2{oCkWPc;R6H`PJMXD8TTC3>)n3g*g+QJH3q%-mKnyic<I_cIqiyl=$@+$AZyah$;?W3H6JUkqm#@%K?_4NAq1785=c%KKT1xzV#I>@Y%T{>DX7aj{?WYhWHQE>=hYaHz>+FN2;sL39HUWtl1-{XL(4qVHPBg6PqU$5i5?x9WztmjVMApNF3L}0DbA2e6kZR4!1;=JdMytSbb)$RjggLbGT1s*14G;`#3$?o7Bwvo1(yjXi0nppd4izTi9DKm58ADA))`xvau^fSxbo-*STR;KX2;>$EWmQsu#NRf38$SL2lxos=eL$6$*gLssav>+R%RH>tde>ujF`|gOgWydq*R;Se)tNX1ZXnv0(elfgwNvZfGep~(GMv&R)SuNIoY;+W{jLh6>g2wja`coaO^NE#zjG1Q{K(Z0uUtOZm`Vw@juw=JB~{TJeVrHuc*g5pvbW9gKJ!`ESj*Umys_!G|^>&^t%B-`Cz^aJlM4l3UUNKLNcH$1@0OSIa{R7W}R{-ORq|bjPA^=ItcbTXj*w2A?o&9$ExR@J%{SO%oa-V+8+#{TUiw+rqU?r+!-Fg1lzH!EeOV1LuqO2{UpY(t3-@k5H|!s05cq!UMnOI|EvT!_2|oSYFm`hJJ%a{ejlpj|KuCAJVDbAu~wie3y3F%Q&%$8aX5^sr=hBek-#utt%G(NakK0u-Nfz#Z>o@l?%@TnW1Ve)9z2?8TW<XCaBd)+2fpEq3JAN^|DS@O0Y~Gdido2g0Lu~fpz6jVc;9c>qsn9{r;6g<-KAJ<1FM@xdE&G$TLJ39I>8N)hYkT)U0O-Yizq`)8GJ-iJu+2kd91W>J%=aN<*n#Y>1jeL>@ENeODl#6qaNCV*{q+VL0mzjqWR0r1YT1Ho)i0;SaL29WBSr+|LPg#_enD(I6IYWs5jDl8ZH?QH*<~TIS|@~-Ig2PkW-{_3Uf&$IeaDhr?Qg-9Xl0v;L#HNg<@mBs~xSIJPaK&)wI_Oc_3;B2L@;@mn3-@CMLby*>)SZdavAV!iaH&ZW!0Md18=u|JZVtzRkf!vrQ<TSf*)H6A&0hm${f6LNC-7*-{VV_j(y+(EA<zdL19sU<Ul7=*+nL_J9sxr14Q3(uZ~T!0P`EqN10TY5c0NbT4xVNxAYil{r#k6}MZ4uq9hVEJXjp{?*{xmoDIw2*C2N!$Q}^DVdqPvMK=EBVC3>g2ZcK#^POTlVZTN%%AOb+0ItEEy>l`@*#WYD$Z=`(jD|5McsF70Z2OmoijKwD*>TYq&oxC`+<HS@O)6{`h0Jss!8M-P@~=8y**T)Mb-F^&ewred%!Trg@4^F<`ne0#FS5-aRXm*Jrb$A`@#aR=^cRqpQj}?ND-hg5HM8M9UQ^XWm13F?L0wl{R1CRd7AG6kZ-b%<#c@A8jqr<5<b>%edqt#BZX@2T90!$-9`?2R>}?jL<m)ZXAu_lk+Q3=oK7c7yG0iZFm(V>OPUXg=3pd)6*j@GOc05{hj6aP+y8j&A-HrMFp;ZxxmE>mGg1t1E9n5f@`Q&u41WJIV!NJmeZmD!0!kx3A0j4!eQHC|>h+v1p$>xk5WW#F_?vE02{0^rcq}_%$g+Z;ro<h)W)@|#Ao%aQfQiQJ<T%iwccBw0)dFHMHDdiG6p}s!eJ>FwD~rGDkUh~y3|dk(m))v6W#yfyWeN+X?(_N`vj8A3)^`8vxt$I$fEFua#%Y6c%oL8>+lkuNcC_FdwR+N#9;aEwQ{5#_OcQD+wDgmRIH$H1doEEfS^wxHp*x1=W`&jn%9f9w<GIDM-IhR`1@Z#9>NK$}t7G|Ua;@E}^SJ+8JhT|HRBR#Y(@YW8RZU}QYbg7FDV6KuuFZz11^qq_AI6G6K}{KU*hI7RZqhKg-JFYxRV0pt)r5(_ya1Yhk17Ebf6oRRx`&Z5O-)?9N!pz;_<og&vUMuXfb67p3zW&W%8R#fn786X;1(Xv<Ap&5D>;1D8TMv-Y-6+;8%lh0C71j&;DVM_Hg~De=hp3HMz927#59@YMXj4E5I#H0TD$Znv6qCUn8S9V7}Nf-A)M~BcDu9*Q|-G)l^u9ch{K@kXG#)U6#o&JhQyw$Yd3c(|JOO3{mj1^P!#yv+vg(Tq~I5?!;33NzuQOoIP8O-Sinm6ZusCKX)7jxMB6%*thD(lKVYC8=Dt85v>Cn-p2<3J0q6Gf3A`omfjjdEvN(ZP{R83K_6R9kMfW$I+o|hXoWqCvDh5u9e6*l^J5W3EpA<5}$9=oPV3q`;lj1UgMK#BU!3=qo!{k7ZEb#!`TR|+{0>EtjNqe`o2sfqN*yKQr>}0KoPfKy(%_zp(x9$Q)wGXX&R`k}E=?PXZ#^-016c;OUQFtV)CwLAsAzCE<dqU96&E4)Mht;WFtwPI9Ee@;ak}zeHkO_T8Mfi2e4Hk8xSy4y+_S=cSA%DMes7_Ti@efo?D2)Vb%IWYO?%qh2G<uZ2=Q)N!RUF=V7O5730N)RoCYqmj_614-tN3U&TnCCpHH;s5db6SQ`ZF%Gq)|fwtTdX`<_gkff-?(v)W<<0=zCN;xBgqwskA1&YOfup>_pjPBjWeP{>kpQVZRLU4zev6PQ+;9{kii0w%bprIC_z<LE1RVx3a!~j~ee+*~<}HyJub8^SEVa$5USAhU0oqH#@c~Q_B(_F=b>4;BMfXVkN>)YFMJqoVtwzgH6+ojL3Zgerb;LPx@;N)Y<RvP);F&wIk=aUg#w&W^_R8A5&)hpD(!Cw6$Ukf6Cf6MJWdzuTagf%fCfBjO_@S3ld%Ig5?w$bc~~R*s=0aQRUY$gkT;2_6fa?a)T~`1V{LzB`FmK&&=1It~?UBP~d$7ln_;F2_y)eYShnD`Re>mOO&FrspeRoz59dW*hW)rkk;#p>B%ItgI1SuPqbsuI1HtXvGT)BO@tgNL+;u@A45jk+BqgQgIMk<419w;R5ytL7AM_4=k$O?qy3A{3_n?4b(q?V%3EGr5Io++!;6??J%!+My6%10Uh-uIs`SDKHlEmJY}c4Dj16H^R8U_XO_w`!gCa;bdskTVQzE~hGIQnLyf{DV$w&<g`L6*=cRhB`;UK=Da#X$)!{_k6n<`!#(yW8p7N_*z5%^FfzoEwS(J>H==d@Jdpx<dp69W9hUTY9-&Ac{H@9=X*fevp})xp9Lm7=dn8kvx9oej;@Qz94*Y>CaDXwm~<;t!W=ms!P*+{gab{^@k=&FM9D!VAWT-^D!$fg_wtP?LuSEFQX?u=jC7WkM0?>}5A<Ihq3yQ*5(@xify``YTZDk3k_7P<WBrXQpZH%wHGz!!b-&<jN5N3h$VGcGGfOo4raIoq?ZwYo;~Iv&vv%3JC)9*RcS6VIv|ihnHcjWkO1uXD8ehWGOwl^j||5SvWc}Lz87%dy|^Owxa^SCZqp;FD(fCXctqL+UrE8gk<5Ghz&MO@>(ATEjTY^+|z=9-Yzsp^lU)d1H5XdibXT3B9N`3ZoX}@rA>?j2$?b>MV%k3trHk~bE`Rc=q?Tb;-3ORmoYIvYG&g+1OFw3m?aYV1m8w!ZOz940BK?4x{~yRsBfppod~TUmrP%GsBlYRgDgz{E5aZ)bLSM02v%$TF~bkYWD;bXdHhbMEH8NavbPpmfDbW+T|;~ZJZAQ_S1W;C)z&L;is{7v^FGN4ro&X`=94E2&4I)EkioLKr{i=)wRs|}jE2us)msv(s-+rZEi~|d#<$RR|6SRCX(!yIhVW6l%`Id0%6S=@8YI+3xPAQ@dG{l?C@u9qL(O@`jSJrA9dj;PbadNg@{q^85fFPWxE~*)GQ7E`gJIv$-5Vk?X`KMy{Hz&t#2+zh3EDoFpmyB%PympTBeU<(q~=H~d!AFaUfU1mP1m#Inj0B7{XD$tgkWI2rpn=?#Y^LL{U~~<7YLJicZ+YeD93M1E#6T!^-gXX(BzntQN~nd6dHpY&CpMi>r~39LQfFE2M<!ryaNi<ewuS<3b(+~Lw_(ZQlBTaxuCmqnG;4lr%5y)!_MqF(d8qtWeJ4_?XsC8;_hyqqI%Dz%@6v(Jfc{NfTorj>!@HYH=p^hxgO#4*Uz*9k=Ncnd3dw}t_3kTN_mPRK-fcJp_DI>rheGIHY!X=za9ZNrS<F#hfQ7TuV@XOU#-d4uGGpCwn5eVOgE;&SyDTqgN10<3rS{Jp6WQc!F+nIE0Phg;$T$W#v~ZPy++{-U}bT`(}v{@$RUKft$M7LTS>38a49ZA*}M!JYq)vUh?s=7CMY=Ei0l24m)L=mQX%}i0|`=F61cU3IXU8Q;t#gj((7;?dSGa+C=a&KS<+(@+k)7Q$8#k`S7s59?4@o6{9r3Ds)X}A%SGW#a1WCBU9kVy1nMRKA|3JM_O;odIx?bB{%VHnfWxvI{Mh?r!yr~53H?s=g$Wf}Q^oeQrPXK&{j1F|UoGL-{sRu}&xFJYHsCo4LE_Z{QA#CSt0`Wtz=qk+>$bp?c;Q(T%TaUGuQsCnrr5;!s;Si=IQ;*!Ma24W1LuO9xaYZGE=JqJ($rfvqU~RX^M!1{B_a4hy)oE-nm$8Y$sE^+RjlSB7pP*N!(EWg6c3mm^t6^$-ZhLXU72F(p6wS(>u~1fYkm*_t<|ChJ#?7tgmt6TbTF^hmZ2>V{l*f0wwDm&IWd0$kxF0!=T?M3hB_K+DdqQ6L{<+-{`T9&hcS>smUES7x0M9cP5?l`K59zGwjkGoME$7W{>8FlLIcP=jwG|YNXW@-+lB!>3y-92STlB%N;;5CtgkJ?_P0*1CDpu}jDeXy#DC-Q6gQ+C#uJf*kM^F884uyPE1@ETXNLbH>^ZB;l-)RJ&j6%uKFFQ?SZs~^4bhA<cJlG<?Z$3}Ecw7KK{vVm^eG=iVA{F%=f&7LjncjrSfEXeQiOcK*iqh@kg$Gy%-yIKfawqb$Z8D!wZ33Org4~{QikcDMughpo{`wf*8^iv`I|RU;Bvl60nDg3RIs;by$hKo)8`c+)M2xV4)ctCoy{x=7OJj9`J6NsP6gZ2N{-fr+9H*um>;2-h_Li2If&DF6QK9j2aM3Wermm<y7}b0LY|aNYUT3w029W6zyAGQ`F0QrVj5C@Z^V?N%g+wsfkVK2yLK{43&+#$^?D#1>jMg_XS`-FgUClPgsp-!kIlwBLCzGbZTY<^2qhtq1X+&|BB@<<6#6|e1zXYl6<kp6O{j$+q}_2+urf$r^C@zeM_)nx68=tOhO84$AB&WnvKkVc2p|kSALL!KMv+?@213(X07rQRr0}nyH9ug7CQzF7shc%-prJ!w>D?6S|5sCTp(0&<WW!t*bcz<t7_KjMdjS!|CHF!2t#_u4BPEmbQ&idWqV5Jl{&vqq8J)Mf?0Gjuc^`NLM3G;YlWx&*rF4WUH3lG7HwbZX4?Ubl6BsX3>rCrc0=Yz(uwB=vOB(-7@XMB0GS_DMl9`U<wEC8LO+28C$GA%2s<LwEyDM0dYg%isp4!l|C3}Yc4*djP6Mx|Rko=t0!rAvMtJ?{n^oH`>L6EU+*1<Tq(-f|Cm31sT0t2||1cVm+Ak&!rJPJ!@Kje&L{{Q!OhXF2TpCi9D2Ih&Ou_EpewB3)?p<*~3?gDC$GZEa3t4%(bZfQXJD982T>K+*n&spiBi`JOa_@`igysW*23#4#DmWm6T0&GjL@mfAF&1_XS?cvGAI$q>&!w!lSQ3wQ%fp!}jf?4jlf&z&@?B58OZ*k`&{TpO_`UI>YsCCNnqz)v<W;1eYIV&(A4;gYpP6XLQY=txnz@Y{A1QsJih&!IFv^2XAGwgF}EcMq2wZu{g)<^GVBO4E7!DL8zbys2xvP}miX@f0{1o=60wqV{u_4-TxfMOWWcE7?i#`!Be5<^&LfV?&he`U-(m1ZN&>E(E|0fEGB#3!f%Gn|XuCx*0SM27)Rh#2SEcdMDxgyv)z{^{*qZK%pL4D@O?l#`A<5km(0fKG}DE_*$(MmenGFK?9qa!p80YHHd{WwU?`ucpR-5B$u9$H(iBm3~LA5%p1w)wV?$5M15I#XeI*$z~%R&2Cmo;F38n=EJdzCw$5|hxl#qA%OoZP1DKjBa7Izw0$iX;O*KXUu+3kIj{q29?ke%f|6x#$N9Cdw{>xqPr0}<9jYQ^ib^m%h8o@HV6``iGTfKC8ZkjwT)8rT`U9eVG?>{H9eu=E!f>1L_1Tyj%08?tq=!Uu;OOjtPJwdex{2X18SsoP(KRkF*H(7}l4KVChYGM+OA54cf7liUyQ70~*>*NiYWNR5YDclomyNHKcT$R%{O}&{ry`TIvz5hqZgfD*6T3^BHS+LD<foZF`LcOfDlHI6%3c2m+gDtTSfMCb`x>ZnUb<`+j!}jkbPDy+lf|4boemcvlkgzP;1)0bV$T0$_43Sb2PDpPa4$aZARWz-uUZ-Js$3@^SAdN;eIEm5yyX!WigaWwGij{`&Es}(b9N3O;x3S9D4W+VA*eUxDvB_bfWR4#F8HVe@>O#4h04l%>m_tN0Ysk)=KfxH4<<~=N!ZPh((<$jq;2do#6kG3-3&C0YnqBMo#Fefic&MX(}2D$PbcS<NWz65_RutEHhmkFbHj8^KjqYK(+3z1eOW-AxGko!&L{zf3G3yT2ujK|8dN7Ie?`NQJJATT!LOf(9`AmJzVQ~a1{nduTW~!`i2oi(&?D|}=WigOVT!b$CRZ+)9e+O73`b<hpDa8ZqQ}YFxRO|%XsPJOh>M@zF45K4Nce$+>rp32!gX<HC3da^f$D4`+o^#~x(r)X-1c1~Zq)?&!^JVT!}Dt`?jt;@$4ki!n4qH!3nAu;0)|-;<jg28vB_1(ekGXQC+aoRny#8O$OBmjk~OX~o2*kirXZW;<>um#lU;qmWA?tX%E)fOy1ou4pNhMmPLL6YFK*h3qVf?*HUU9O329H3H3$z;PNBbf;-AbgxGUkt*D9sE%X_~R_6?UOuWPr)uz((#WC&y+D4BGsBGT_CD1J?!boBt5SeA%EF<AsYaMsbTqYHC%cY#T?YZu5MJDl7+3{1OHdOHzRf0RWb|06nS*=@EeT<YLJonOYMQrf2}>smRFr<DklJ^`jJl{4_#=FGs3!rOX|?i#>Ru3a+<kfeg`T$WJFD228=xp?pzvZa(#%2aZH(`O@^fv2z)4U7Pa0D=Ic3<}}(;@>%CZkAel`$2fw`m#!nQm6}@(I|4wx&s<<#P6Y4mn8kM%WPTx`TnFI)M0l@J9AQbZAAhy%DHp?*U6eiqoiUx8O!JtN`#&plVi_ZvkyczO|MF%ht>^hppwf|XuVmPdsnsGP+JS7YeH(8_wN+=(<ziuzcv|z(+#BZ1hRB_`osa&-LrGGKWCLxYG!f0nr5r*5e(UK;>*QyZH|6PvQEz1a{Vj<1BeI_0dJs0dJnPkzKNCh6P~I|_4We;x1&w$HgT&b^gWc-z;sR1C|CYlP5ZKcGkxn`GmGMZjaw&!b&HZT5>cv7b!V&3QMX!FPzYA3r5_$dn+(;{-7#@~y<rHe$Y>=Y1n<~ht^QYkEymK6*3Xx=zs~5L?sPWxef8G4PD&#V*~)>0j2GkS)B{AxFYWT*5lM~}UoFFfgJjlkG1*LfV<XhrOYz5KwE8l=a@NjV9peHh6NR7uMn|Og%DQUw@BlW(OUuV~)}hS$UC-RMR#1e)>9NJ7oV!j^#?O7b&Z=!2-B9O;r=s+#C@RH4fu{-(fbhN&k3?a*t@LY_d=G8TEY>N;GWBla^RAJ>;GmJgRoCwS*X=XQJJYWn-uLx~geAew$$1AJHUJEpFni={0Fcwth=v6^=_k&KZ>C>`w)b}z&eP6svfE$PNJm_py)%wYd~;_pt>L7uusV1>dyf&Q#9L-Hf&z0O01ONV#blDXTteCc#&F;V)L_Y#nI(zskSnBRIASai7$5)`06+o|0J}541KWiN4%^9W5={4<X|rI+6)uKII(?_PFK)*3K1q(G5qd=g9u{cwEx&423ly?w7ELUSKW0#O#802=4Nx6uuAn}dsiMy=sOBFUHdmTi(89*Sz$Vwt5WpPz!7Om?*fg+r9Z1p~T1mGzVjQKcy^!tG^u6Ko*gWKv9C=?vghKnRC28@@OL9kS)^T|uYZ}y-jf!uw3t7lJ@8LH3N9nnaZSsB+Q{-m)Ryhv&y|dJUsI1zLya?++Pq773@G}ElLi-d7T+Bn!Y^CN_!|@wd8Dm7EJ)t#6{?mnS<&EJLB=&<g*Ma;7BTqco{X1SytcSO(KrlYj;=eo}e1(we%B%Q1raI3L&1`buz@P~bq>NbPKb%06lmu!6BQ@U966K$>_Ko(Lu(XE*vbAfTyuT-y9O*gL9KDX8JvTpS-D4?F5=I{I`TITvqQ3R<P1L!A5Fnvv1MisD1AnpCO~0D$?z+zzx&rD!D!3ysfYeFZc@(%4x(OM&QJ9B9w9AMGqpKUp@TNR>{2&zNf;@JnE?G2|>`uW+kt7`zh^(Z>$fYsxrludQ9|6}WAy?I(=u#A#@uh-dl@lFwjazeuL6`or9X?cy_Z-;|RKE~>BNh;b4)REN{V2E`;H7eu3@|)l)VuEQU?yK4qvA*t=Xbi0S7<V3TO*}JSp2=0hq)X}eaKZ0<d!kF*BQ&Y(m>R*ZZ<hDH&uQ7V?4;ViMz$7`0>;t*{(?R9?M(YPeaFKq&|j0wf@Sp!=q57&0X>q0|Hc50?vyrP@(x-EX*d0fqCJw%-X6YC?<uuu3rwmiB{CBy#%cir1FN5yj2Vj1f*fKgsW7KItbG|%>rXEix}$Oz})^?B!$`!v!JQG{c!~XQwaZrd<J`QLs|Besw$9?5KT8nADqHIWMdXphcqGf$yJ9uYlX~o2>{qd=1KAfV1NgGeR?6RAU4m<F_{4yXz|o=(4kz5G$b-h9%-Pxc5RzzsX5dIIXMi^EQbm7FNdI7ski6KN5LHJ=tu!NWk^5#`Y&yk5DG&JgYg>+j6$-J>b*;?WTJv;_1L`QW;UPDQz&JADyZ{#hS;R24eTbm*2;#mDnw?zvZ$cp>T$A89hXhG)0UNykdPF}D_f|lG2tpNhFxgQN`VGu^#f2-yOs2rd*PVALWz9NDmX^cl%)q?Q`4sxeRyXVG;wCLAz!~?iKcFIjlyAl$&SZm5s0%NM&Tc;4PNnDymkEe{lL3_0Zy~r%ZAy<>lU5)o8f()rZjst5EolKO?{nW)m^T{I-nH@WP&&C#wiEn&Qj?UPBv~$ua0vuaipH)JQMI?+K!)GM2f3+rus|V+{`fo5=+epOfgy+UMH7P2WSp<(g+B%7BWpR%4Kn$vB@<ee>3*-4{X-ssKkuy`n7OUW8>R|rHlHxS58kRPvIsRgAi?Zn9V~d-pMhFa0ToR;6_WGLuRvvU(k_`EaHa71wzNvBUMUBzlv~M7TNr7*G@Kfb|ZM}%BXSv5R#*V>6spgLcD&I$t$ltz`~1r9%8dD=-g-B_DLaf7-E=tZcHf<^6}Q%vH>mAz6oj_d0Y5m>#{ewkte|ibh<K5x9?)X^RbS*{)}y%ix5MZ#gZ7zA$*;KqH6HPQ!Ru<q0OliEctts%ZU0e4{wTpgnNI>D`Xx7@$6g-;?|<caLPKUmLw&@7yq-v8w=WJmugT+JSO99Dyf__F4UdcEGRuC7n;5i6Nkso1)C5eeY6_a<}tn3v;BSAc$^2|$oO3EzB-_2Xi6-L!9jQc81;fM<?fTkV0^)*@gI4Mv^H0ZV3q>jOG-@2^A>Y}x|NeqnZJ9>%3d7D?5IF7#X>w7c7Z_Nv}=n7Q-fN~$NiWJ%i@bT#n`6D(Rf`ua+MYj%2WMm2J0u3+IfQOwHg$k18+lo9!F6xZ)0*Dir=2w`C)~?=82yhbZ5=QHnp8yt10vL(L&d6mzgY(Y=N;qKof$Q<DR*@tm>NS6zKzj2`fER5x#HsoQXzLJ*m+L6VXMZrS@dyd1nydT@F#ClPr5qd9<v&l2mzT1-ju*UKKy&8nFAZ!5KJHDd1Jf3rs5umpZh^4^joQtyAo#igID-7y+87T-2y2cUsf=&h>R9JOUuR&pdI27dM1(Nn^GxA4R|*AC$HRo%wqE_+yPG*=Z*Z4-D7SLxT=1)>1mvKz50#Np()$B{Csi$*`MOd39BCEu_)+RP9i%XRE6gG)!%K4f@M5=s)gf(dt*ONwg1W0#BE4vw_WzJJ>56>TRv$R$^lfxIklpGN_g&dwRDKu?_V0Jjg*iqQj}xv$n(66E8V%)V|m*caKiM-L|?MvLmO?J3>_+jsoPKnpqWJQTAw-!|E$TNzBKl6-i!xRq9z8%m)l<*unoJrb(#REg~N+8TkVx?VnMLm{sRfaxKZ>&5eLCcWk2QEG|lkY1*4L6bm%zn3qRLMDwXY=CPe)Rv%gM2{@CP#obu^#>~YS6zb(^S_@QZ?Gpjvg<*v+7$g^<LLE)G(BBT9<IQ2*i?12-dm7k<Og^inZrp_;<m(n04^?QJNK=KU_WRk-R6o+KSD1R#DW=7kM;Cy<&;%=Y3KW*3JT4a>8^}bhhgWEwhv_?$@IStcaVQZlf%s)`jh@XNtcWOB)@L!9UoXc)o|WVj=ZGK3eUo5xMEpqIXhCDUps=sP|6S_WK;{WiP?*EI?f4&Yy&xm~B%WQz#)Bwz)!v0xf|#N;2GkMZMvy_yFc@`Zx$_isn6K~^5a?LYyB~GaqUxXg>ZyB#d@8oRSF?>1*Ac<zGC;!6RkE~~_6jZ?wp#F2B{Gx&Pyn(zh)&Y*^V8P<bK5d<qEnGhiF)w^a5TYEsEiYx<l0L|7tkw}6@9glGj^aSTjekO0c_eow9gESzCA09EIcZ%+dLulqLa0t$900PUfX7p<0)(+m@`iX1QeIglH`urEp~(BA(wWxq4_QzKF83$7scpe>%n46{e>xmW$uel!!g)Ak&B7JYa)-p<I~6B)dfZ2M_WO&SZdzG`$^kTb*Xl5v~I5|UIh4L9f8AQYfAYsoV=bxn2PH_K{LV2E5wl}8;tA6_*OBVsvKO$S!K%OjZhJASc1gsyx^Nb7=7dl2tYtKr~=v|V;VpsFUZ7aD9ll!vYt#@Mj@cZQOyV#IE#TN;j2uV4NAK*GlMmDyZAna#T$jMV@nS5!U}tiz}7+whN0xem)Q!-SfRR5yJAWgI0`u3aZ|X!SE~VjU_V<f|3ZvDe}hxnL4K!7BJlm&WoyE`oLN4<&GN25d%E0T=4OtYKM6NcI3#>lG5Upv33c;Low4u}G{g#;NXbGZBcGX5bgtxJb696Z6}5q->;5qoc{^t5O8d(tNvya7K3=NDl1E<$S?o|d761rd#(}^t7<NN4obM|A{zpx>N4NS}^%yCM&iKnw<nIRpP>K=pRN$7s+p+|81X{BkPHsP`=k;1yfxo0Kj#cE7BNV8D$jZ#n8^_bWR&sd_H*af%53KmTUcT`Fm7cfPPOBTq;5hSbq>H3Bl4z^pp6@cSXWZ$k&2Zv9&2HVx@Pf4o*5$(~D8N9mlT8s=xy=J4=D3C{(*tV1RAr2S%wEWITx+W2Vijm^%mdS;dE{NR_NThV7)F#hIz(e5!8E7&{ov#A{6zQl8)<Q^K<^5GXYbvFbg43zWrg&;cN#~Cgp|zkLm<;^T!=@lWcQCHiP(kT6-=^&+RX|YB;k2dqgmh(Iul7<u}r>tp-ZY%f!OfT$~=BU2Vu$uPgb0}ps?H>Y~4qHXkbZT>Ynf9l8$S~yJFLp2sdPy&^P+)P2i4F7w3x(vz5(Ta1}=A;1Q!@85ZFgydfVlHuu{ylqQi6!MJ1|Y^mfKHDE<VC4+bB2^-%3xmtWIc%y*dk66Rk1p`azt7dGl+C>DZrRmY)->6n_cWYT?Ml~GICYqG?tk#8xe>(-Z>@%_r`c8)nVtFRDr2lWJ4rHOO>sOF#k5W5EkDEELGjJNajRLdtW5o@-%D4Eh4)YCxVGg%#pd0NTBRFGeSyj{JCdm0vk(*(Gu${34%>gHy@sjxrd6Z2xpTm^0vI@~}n+xu@c(Fxl*|8nE3aXwXP+;R_e<fMYAtjFP6Ww7&l%EBlF!olosJ8%^T=-?6<zkW8vCnT35d;WmWb2nx=j!4-R!TO<uPXrdi3a;%<#WKU1Mj@BuN6$qrrAaHUa3Q8gy7W3EOFXUeD1zTxO6vb-vpRZW4@f2-@pteB%8>u=ACu56zYe5Jlzl^BC(L!xLXeYC>qGwP1JTBkm5~<UhLuu;|Y~)=Z@^KB+NpQl<fC$g&iM5_Fs-2mrcNYUB1ySnjY_$^RBbA3=@{PW$9>z6j0xuZ9oAs2XBc1=h2h8EJ00AYst2<y#gQxAf1UpM|>j*W=IIw@JNa>^8?m&>9|B#$?zIjR#gXPhXJ3-Xjp?C6nD<;$7d-F2lp8R(n>^#UCb8n>j~VEwSzham>>u6KRSuc-?Q`X|EO7ofY5E^FDzx0w2ARxe+n~Z@V&KHdBr9{sr)ib@El$zoH!|1qhdtW+sdd2(3hkyYRhN~2#bL&o=y~^1ug@#j8FiuF5S`#u2y=^Tw-XbD~``^PMXOm#>f%JY$VW~6JDB&eq74FGL@lJ>Q-4NjF43Bc5uIzUv1xOUrm_5sJS~U1a6MGcnb`}E~<~ss`BX-yMGZnx9$6bJ>`tvz=Yc<iaAig)1Lr#)d3*{%{^YvVgd)^C>I{sK46&XJ`^<?V48EXbL5yPFF6(AisY!%G!V>4f3o5FQAe%(kBsVN!CJeF#Q5xXLqo@|*{vGG;U|B4=Ul_XG;qd|+R9OfmvHvbuygH&!jG<9foO%vQ()bM3<vK4A{%ZRu8pqRa`kZyFuFikN@&0`K*ggx^b62tRoeDvANbO7?Y1M#-8{uiaphziOs%4k5ivF8Q<wqy8W%ueeXn(YrPLF_%C#86NHo_@sSdu9%F_Q#VCm}nICR#I6WMk|GP#oJ+J~*<^T>wv2+&q8HJvQ>Z!e72BMb`p!hLDeb*B{9mTdiHC7NJTLh_?ri<16Q+D<7c;mtP~FdTsDqr3{iJfh}1u%UMGbCD-%_eVDvbUA^TH!~Mbky;5js?^*HI;UZPCZR-+A1sHpHRg6cx-GMBjA}w8a>+6HfC{|O2?gtzX;ptZZ7%%wc+=)^aH6Y6g$#~IhpH9hP$YarrsI=G)f}ZQx}3%zWI;z+*b$YcYI?jmycZR&?6BAur9Qw8?4HqH>zcq(#>`i=(}(Ayk#JTG)VFj5{B4Tq&ByAD@I))GcI8if*%7leUU}DYr2Rb~NuuJmR*8WeO6(h8XIzAB8M!|2tkta;V2~6}nS?iTg*WveEp0`v+9eR$Nie%R)x1d;*#IqlQ-%Y`$gOE1i&hYTLcFMie)BjqxbN7jF=D7AdAZNByROsyM9%39cekCAY`chghYLAkB>-#nm-V|>B{5uml{yVgj09@8(kKxF_(p_Io;Sp<yAMEe)94GN;M&PurQ^~O_foShq(Kjz$Ktd?u4~;aLJDuJ&5ud<QD8R3crL$?WpAuKd~WaBAQxO~o|iu}{b(c0qAhi|f$RYfKtBbg)gahsy*WTbExLxrdL{PXcuG2+4ioGK#RqPDbsab(ZC?`<Xh-?JF+OK5f-}NJCXnk}6L!0q^FV++_#}Q4n$OBs>rF=cFzRO@+y!m04^%W1SUCylp_>Dgt*S8MNdfMj7IZT`)h;X1_RW-pX?chtiFN74-<F`93Ku=^6FCKX|M>-174j|kuzLK`;R?vpn$Fx)PGyFPuCG}VE9{EH&37drPv{$ieRVYTJX(tneZB|AT<9d*<XB^(NjZ(xzzGB{z+hEOflr2ILNH|5FA>f3iu-$z$D|F-z#}G((khR1k_JCrA4Z`Q$Ia$RkqNulY4Wie`#_-vN@I9=EW%Ef6a!avma|x4ds^{B3IqmpIxJ9bTy42a&BH-MQ&DysCC_M33x~@wb}(P}mgaN*_jVcgSb9O&zi2H9c;K<xVlaOxIt4JE8PAcB*CI5-F><5r1Q`&S9h4V+5hVywQ}H)K8#`EZF4S_UCEZ=HcHu^q!d)Z`>r3TcZB}7PE{0*XZ`ojzD9Jzj-gSiz2BW5<k?VW&jespyAm~F3aH8oN6qLBWDYztML{WQtn(OO}IjjM;a`-_Br*HBP*8KRNEuxWt=KcBaZRZrDxVZU9#9*O9A=j>zhF21wcrmxr4B}h5l`}0T+byv`@Pt#9kBk`m|J5iidbL`L7`?XmRW2kNt7K2mIi!4OSd;e&h2i@&Q7H*Sl<zgr<bVooI{&;$5Ld}0mwo`<ip%2W(?~$_72wjLqZs(9-twC$q=pdfRrULYqu=8tXAH$JtH;Gr&|v%lOmON@Tv&l6V8CBvYxmdt8)>vDG{$3As<!057`re53c9haMA^Jkxz4B-Oj{R4UP9?|*`xL&69j&;Qg|IPduyg()9v!Jki(q5sgj@qZAk6hqa3T{s|v@wAudhqzlk_ZGHYip)T9wMDNYhm3Z$_5hHpWlNR9z02}RKH>gTW7w{LCkF(GM)IQ}cEyOi6ckcP}qPU`22gRBR<{XE@)s@QJ6)LZJ5$bUklQ6As2b!e8H@(vA}up!{)9QCU&VNM{QQ%*$`g>NC{eMmH6bLRRKO&qPjB-QYt`zgEJG7So-gBBB?yg@?bUHOR*T1luf>ig)zOeTaj!1fmle(R+BIRm`dMR%7vEw@c&X;MO%2d{d>_kxPYl%WcVre>Th&SXrI|9)EHM_yrG=65iYQ(2z$ym#UChm6j%7{M}&BXy-@qP5&*Yt~0MEpE%)ozo0Jqb#^-Lt!D%>zcyD1~&`=f!bcFHH)<R0@4>O5-Oz3XgD;bh4U*9KHQoJ3a&+k!BDPHxhN$StOuACk^wmX8%kGWPU8Mve>U8iGhlMO)OAlHy$;JAG%#~vF*FGmDFSmC7O5-(2k0wedsRd+3FtzD4n(RSI=iwPXgr0?^&N9s$?2iOM|mHhZG2EH#T1Cr=T~*jFE~B#7)L{9h_S90zx*wwX8#AT!fo~>U9Sr+N+Dl^x41uDX4PCcpR79kb5wHxZkLrLJxhNAD|!qOaLk<xgM$XKkOcZRGe++oy?bv(8@W7T##cw={=t0XZVL<sBapUbSzss9K<vu41_!$How3|QlNi$K(7(oJLFu!CgrEwSZ`5D+ON}CBTDvdkrr<H-)*xNj`^4m6QEnzz>SuSC3@<=;h!CqFo0ktBCsf2}r?NOVWlbfSNU66>U~{M|ZI;`x2J!6n=v--5+^Z;Apru2Pdj|@2l?bElc*GN+&&og1ChzHA51f<sV4V&8`XE|#(Gztyn?rFuK>O6weZMC8f_3gD89$&qC7pT=i<L2YB$kNC?du?%OfY2+a>r@jz!ujHf48h%#i2@B9&i^DO1YznYWO+(VMb{D_#xxCpWnP?>1q?5arprM3l~uEL6}X~Z0lo^z?#iMx5+7TS&eJ%k=cN)79f7v*+2Lvlh06!(bdmG39pZFc()ncCdt2!S{NRET>0`z6B$|ks{<nC*w?cDby(GbUAG7ll3Q#7A+?4)iUBhB_Rr%HlyPEm(6PmGFFQWUIMy=Y1;@6tut!3Nc9r;Se|r30@|=VoX1fN=S0<QJxW{<8^Jz~0&y$Ej9{<qGjcO=K5YTuL42FTIKQS~*HnL$a*9oR0hi6O<1`x$1Y=OR-C$vQ+6y{sumJ@V)ZrgHFen-_{Kf}*v449Zd$ixdO17#yN@g!ca+j^T#Iv-Zl+Yo4#v%e>t2!}_(_UIsfUw$k6X4WvA7dY{_H19RLhw%Da04Et`eHl6RNSG%t)WNW{E9Xnn6dQ0X?I724qLhz8Oig5nTvVz}Uf0ACSuXx+-Vy8HZ*Y;zt2)pN>ueS^Ar>2K7OomXw8YZe<&Kdz)i-B$SXJ<*b#1Hu>Y)jFU#gB;p1`|xZfwi3F*`3J#sVg+o88kzWP%ST);PtDiN=H9JVDUVQ~94YeZiImzq@2jaHWOBi8RBY4?b0bBz};334wl|q{FG*P#AM^D4H&&soGMJ$s_em*W>a^f6TyF-f3dtV78WE`rTaM#fkeOe6ix9)=X9Go|MpFXNmBWU8h(=X*@sWr1W+xV6rxf8{shrp9&@YAS}@WR)pdU0tRZ@25PxGU(K>gUUehDVWuxlFe=eoP^;vLw+(vgD;pc=znp~-=~w{l>egs)2giV_eH>zQ`=P_hu%S^r0#Fun#_^e5j~C*H;-Dl5367lykd8Q@Vb``#+sO(Gk8zJ+HkDSnh{n|=*vB*R!xUcQaRI9LDGt`6zxoP%d%n>Z++0jyh&#>aS$cd(K(F1PEOD0@Rh44(TuS@ORh6m~5VIzk#J?3&<Ms!XqGm)ZVKX5&?@4gH65>1nsWMOS=Xq-kV1)=UFtH(ihZ`*hdg6@;63$Ydi3{Vj!FYnOl;f3wOS$|uJ!k+qW^sOOrc(P9r(qq*N~nM*u1H(uJ8$ryBF7g<M}o%v|F*Gl$ep-VR-vbT#ti*EHx+ed7s$JW{(uuMT^pMzk!gbybm2&oZ(~p)zSlrr;H}s0ki){j&L|z#CZZj>s*|?<D9kBhKIybv&A(y@MY}j0#b0?jcG3ak8nIHQNcE$^>JDKk?Od#uX{iWs^&x{_*l9Hu>A9o$MPaviFB%q@VsUYP)0;V1B;5S-VS48yoTN(=5!?;m^3yY~+>i%eE4Fmqy1x`EDN(bT2v8G>@+v*rw)u;-WmmFdebArooA@Vle*YwJc?dPisDYb(rqlw|A#u{Tm=%2oy5ZDBnFYBup>uZSxuQRkG8K?G46h=%F+r}R>1CH$eDtTsqt+}SfclrE*IoLB8~8fF&NuheRi^(<9YfNcdTJ|3y1IV*X&Jbvr3P$birQEZ;>BGGjRv5V(N#4N8!^rjS&G4PxX0bYX?mavBW7^4^Z?(QIchssYtPFz!(wU03GMhL&1>YM4gc(6;K!GZb{J#R?Q=W`sOy6sKP^C|k~_g_?vp6TsvQZUkMu1gQ1RStamlv9GmXe*S1d+qWlmQx{v9|6-NY?*amFPT!`b5~r-V5inGnU<D{OBca#<b#pbvzreV;bAZP_6mgRP<(f4X(P0m@i3FT5&-@biL|GqY3Aio%<(z|wEj?$%h!^GERZ+tKSXoPfP!?=BR|%9JlOkX!iIBlwiZ7USoIAGfvQDIw3I4I>;RNwIQYB#RZY2s_(zbJEBVf=8E=;Oj(AeC4NZn7}PQ@I^|!%O*4lx3wZ836!?c=0tY@c+TVPEcmgU-`H2UkbNyeRlRvD_0c|_{hYzVmG@gChkOlqCwb-b!;*nqj|gfLlkUCD@R9P9d!R*AhN!>=aZf132?%lQTYLb|<SuGZ)R3a2sUJNEa9)Ao$4p&;AgK+GhD3~I4Imls^)&V~xN_StJfy#qH)m>nqk^smx9>kMnxS^+;=56O`IwoUL_-^&4?qk}hK#7JifMk~nKUDQkb*z}0|A*kcO&9M)4NDw!uJAGq-g}osIW#i9rPEjmko_%11Sv(>5}4jC<)%Ro+}d19j#yo@;a^<4!Ew9ByF1>8DaLZ$S+ym>RbD1*+v|pUqZyHEfZrzC;o=SfVK4)TGr9?-7n2jNuKLK&&|=0uR4-kBV&9thrnHGnS~(IKURO~&~{O%hQ0pC`R26R*Dm7!gUpEY?1i@4K8Wbz?ct39fV`|za~od5aCS~;?UJjOm(K#fO&hQKTU6U$)3yGLSF$utdkFdE!^kl5Pk~?JDbe0?a7JQb<O~ebv((vNQe(7=d-%qX@L-%9AA0iDS1Fk=poXXTpK7Q&4W>^qvw*OU-v`ZIo1s4MExqS$dmW{!%kqriINB)d$E)1ErM(QBaAYp5w=MzDHI_$!Q(u2SwM;0%b360bT*Q8(i-r}!(_|ZY1hkh=aNKXXYXozDMB9L_j7Y?;^3w2DF5c_gG92Y_D_ly@m3s=px1g4|M`5LOor3krSc1$OyAwsA{f}Z`g}U?Vf{VNf8+FjY$6xMQGWLoGjH8<qIIO!R9-@?p^>>)%G)k2DcgtXqz&c2xdmuapL=slLobXl`fziMRUvI4ktLL`FTte)9J}G_?ZM|<o%Ih_`&mhr4?I&Sz(|o9x=e`9xcToU5P2jI}6#s<Qi%M!zjCWK=de0rAvf*3WJCiR;kl-92$e2Ek+pRhSjg~ra8i(bPW;00J&ucJwnqYJ#zi7nISlULx$q(o)wFlyiq8|EEI@Ga*BMKVWdWZP=#I&P0-@+1XPLK20v-b<kWf5Tuw*YH|1Jw#%lvoe<I(B(8lCr4)lpR(OAs}yhe`RZJD~6J#yYmTS$(E8ZUXbkZ=#~1yidP)bod>lmGQKfVL21WxAo0I3vKQ00z$$uOl!4<PODxV26?FTiht`DXX>wMg-W}c~1RC6V^sChcrS8K=k)%1oB1Ga0;UAIwhg~%f^t-^Wz%(yO10U{^r*K!m3h=WF22Jlsm0-pe1%_m}3VU~~wg9?;0rcf*>Ov1B8ALqdV8F8*3u^8CwPZ#h?j7t%4pNp;a8ksQ%ae`2K#=-l_&jA)FYJ8@43D_`=~``qEQ~rQP~QFMy|8`-GW})@caTz16t}V|l>i|g{naO_B9D;iZI9*GPmOrBM*f;5ioQI)s!$*&lg0&&mioK{LtMtLZl5n6=*+Y8vg?SB*8)27w<}^%EtvT<fmwy5g4#Gdy03sOH+5-J>OjJs7|9k~wP96q84e*_BO|P>muk;G&`wq$`F1I~q_R}2ki;MB`pykDZ(%kYfh)LGY|JHEH_W?Cisd$-9KAb{V3UuFiaHdO)5L-}VI~wPOvAfBLUrU=(0%v90kt)U^&57mK!f<O<XA1uabrXY1+^|l&6Ib5ZNpJHGk4eOGJ^Nvx?u)t$+#fR|3<b1VO|$afQD{u{T;~;X9c5Fp4j;?0#W!#fguVdBaa5=|GIEe#9y0gr$yfW`IcEkI^muy|452l!5yZL@7Mxj#OES(`Tr6^?Gk%}!o7%7vMGQe{&JKER&=}xErNOM8ESKymM-jUp0(vqo(E_$8Vz7-rit9|e`1Ve7OS9-z-(mJk<J_1%~>UnJtcPk6&Mebn|70B8HqjBU(qdG*(o{0{gaGhAPq9Qn=AC&Mf_y6CKi5+x?-evxOT;l>&EX0?@($P=s{FKfR&`cTJJiS^28(n5tCA&r>k<c{84nXUrM(IH&*EIWcKJQNj$qoQE~mSi$NO$Kh+|(cN)!BIxyHebayc@tdmXTxwP$JgY%l#c4tR>`dtl5AQvZ+qH-^u*hw!6fSGiKn%^ASX##?=1xo_)1kW1R!q1@jB1EJ5DM%tEmeb@FSqlbLzZSt`?eOIoB&nhY%eq}f`AP2Qce?a?(KY~Ty~1AItoHk-U3XI+@W3@G;{@Qy2Zo0;<jlPcQdawKGAyFaFayk<%ZijmLR`D%Q<lK`a3O9?-XwUO6?x>X=s{AxgAP$Xy!M3{wDYc&wLQD=5JjfxR;g5$HYeE_kxfP@pRNb6u3}WWS+s7X6xQ?T&kY>UlKNz~qMD8Q2AMrEdvTkzpNGm>2A)r0W;M7h53Auc8_-jE-)Q8QF~r}Ihiu|l9E7mNJ-(L}_c%#38VT+OQ@8h6e@V{oHfmVC=zECN@fvxHZw?u(lL1~On$IilI(s2a(I7>=;h}AHA#%6Ah(U1jFJBdW$;;^3VKS<$*<H46t^kNAeAy`5Quml=q27exOZ3Q23r&+HafdLH*3PozOYE;*io=J}m+@TyWo54H#EPwIP$}v&_y|hM#Bu<|Tma4>)@;}rZu31`#(m+ni(+xQ?MA9X63_11#SmrdD<ewQ(szc*v9+<yAn2kJI;yR1%J#Ywy9FtUI5jI^7MS@3h!`Fd)8Yri5Bu|La0*b=o2-pKoXb8lKtLBYsH#^QnEcPaVdXKxBKb7<#T;%@UB{T`_(WRPHHku6v5}_>eb~=hyLbE7FnMbUPJX@vKjNGyh}-d74E2uhlil4Xs|;Lu5_hf#@+);HcurDMhFe13Vx_mqQvfa$a?2MgtozfUQ-TiIWwQs|C-RQOe_cY8uZ2$C)A0>_646<g96i)RwiS<$5*}HXjr1@Sp*o6zcI7bj_?E+lH?b`a4f*8z*~^kFm>@WwM$U7sLb15)NI=UVC}`>pS2{sYG@(dTwDE?Y-l&!Mey7HW#nKxX*UGl_nI7+1f;!q$bqKuTwkR{Lg8S*$le)%Gs!@Jpc3+_;D@ByD*LytALbJ|75uu<35%6%2{m+^el#tXzA^xwN-f%ZkL3b$uO#A{Wk#rhG5OJFh000001?oHFFv!~u%Z)qPGLYW<_d>hhO=h*y<72Zo-5v%SfPcts4)B<O6u_F?QYM*FlD%`2%~;8*s-^-Q2crR-0e=Bi&x-Ps7`7Y={YRL;U?|Nup31b3DbX(q{KcvM5X%D?4`^sm`ydq64jfNOJ?1grB$WZ{pmb;w(DxX+U^-Cjb$#>?Ehl@AM>$)8O;E<~?k-?`o|R!=tGXCFGMR}4D^;Xwe%&lHq0zYQT<q#Tp5A-Wb7Wr9Tr|*sQvOQBc@mObp5i<XOFE*6_d}SCnAchV8h!VQ=;boauzy9X3O7;~A*!!zlQ3XQ7@R3)om>8j1ZB+vY2{Te3i~`oM=2M!FzqRojg|fSAymetJHnt`hP&9t;doR%A<9zb*OOWI5~dV|$#6ciSZlve!NByotcpg-rJ0Y`wb$~-b4k|5v+<|^9*#eABQTEUR-@5SAW+{jm=ce9)u?0lzl2A`KCneFNcOxbQ>&Mifjw8)W7q}OK9~l@^Za`}7tbcc-{by`Z4u%<pK*4-7xy_o89N03)FNvq^ctXIN7=VY#%um}H{XxaK14(Y7mRKi2`6mOL~xLL7KE}`uC=UEGDJv!vGE9_3R5!LM^>VFd<X`+6cBOQY@k5kqkzr>g;sEC=dL`U4V@p`0en{2hzcb*Dl!5E`yo9#gm`ezPUy->X871EmA;cb$c)%0ahnnge9KmTQ8HIf=yXb*j^x~8)q1nuV%Zl>UFmpVlS!nQJW3xHYzr{JK)E2mV=OsIr(5cX^s%ju(qLBGJb@9)+0$fQgU7UBe9CqXxjDeJb4i`6L!xuCVBXT7S~?M?!fhadu`YjE9-Mm&2#lje*spUBvR8@S4GctyWtMh8Y-<rjuNsosXxG!SEX%TNKQP<Qmb3RvmJoVpPwA+{?s(AU>f^57oDj&#DufXhc@=Dz=zff-;ET$~cOuDkspaaNOq~xAS;@{kS!+z2r-sHfrQVRV)0WoPku>24?Qn+N@ul`iqYueErDPKS<3r>{O#)E9WnjIzt0?F4MnsGg`?mUQ-njfhM)%na<9600M~RDswN>UlAI4wHo>QAM>rqYbsEIg{BM3tnH9p84S8l3PMH?LrYdez(MqOxU)q^{d*R2CVCgIn0X+#l6^*TCKqpDdD4jK;+=}PG11y4?#3%HZB9-jn}5r^vBx+|)@h5PneC(my8pt^!8xFCi0ekLpnGOk?Lz0Gq9(Og2<CO_F6a%OjTobkySBeS8mc~KgNvrtwNKpz|+T}!Ba-67Ft!`HqZJcjKI^^;P%?I?Fj8R71xJoHKKE%eUCC{)`ej}iG?#`$1NuXhr+C79JRmjI#XdfdFZnKyj?e|JHC+KBS=k^Un4gzgxRY)4J;;;?ZrK@1HQdcPMez>qP%)|T#XHuTt59J?Qkd|?XU`4>!kLsdS8e4!*EG%C(%R_jrE=OW5*yWvIUZd_t?_WgV~ZY|EX?B;N$`mS4zKCz$$ui7)n4Jq2`?j0e^%b~Y4Tf#cBnxM~Gb^tMO?|Gb=LIk`wpU(-6(34d;HDrWS7ir73n4_NZc_n?K1Lw^fy=t8-o0G-u#oC`^yYIPIjV7u>UE%;Fl;~WR1ZY&WJv}I42Qa<Fye-){IeU<IzV1|<sxk`Wp>WbGr;iU-Z)jTvn5*Kk-Q9+Lg;so&L=Ac<HYOr*o|nHOO}-v?uU^&^K@_Pa$s<7rG&4n&&pbJSG{R6gSk~)Fr$TAQS@E<{?GGt+K9cz(`vma;+K~Se4h1W++6Gj-fGiB_bGfXaxX`x?A-!6(@pMdFbhHqQ8lb%pjO)5S4>hP=joPeYT?TobgPMC4ON;iQxGSh>UVjEu8KzGS+!O^U2~0P}g~ENhEyYL&rT?mqC>Q8m{7Fewus09~0PZ<Bpy(aBi4zLWxY<w`aQBm0lw@N070UA{N`B8H>!KJ-aL~6b1PSW0B+|44t!Q8-Hl&Rfe-8*)KKzh=G`y+WQ48bZ^@}<utCJ7T&|SvIoaShh(kWRzhtukC_VWqZw`1>P?HNtIm%P3u4i+FR8csMw&!1Z?2nz@Dpk!`-QqBwVgsUfArFX-N^7)E4>^b3QodpB2IO+cX`DjmXu6pz2q6g#aH;E?2bjE}lex+ij4in#@Wu(Idvo`9rL`qkkzT({>N*5hQEI?hhYA0JcRqKQ|p|hw|T8D201amL|6c!>7h~wdSI3CWj7*YEH^x#Gk6P^f{1<v6DDK5qFjAIzEzyJd<FfbTs2ms3Dzh|;IwGLCVe4%o&X=kM%CTbB3*JBfWF*qDcYcmLh!`NjyJ_*sJSz7Tzom4=F7n?Q*sE0$HjuIp@YT9aQjRg|q=d9?`k%^PQW7J{!`@q+YCWDO6W^DBEv>B~g-BPm?eM-tkqNW9(z~!)@f)ws)G9Q<0TL}7k8@3~#YGQ+@CQqD7b+H<W?jaUSOF@Pq4LZ%oofr@soCi1lJj*Ym!Bs-G4&K4+6g!TtEa`1@2}Yi&GWlzmOHqypmDo}G0sNACHY4S|-$dOwM(j1~jrY!YnOrm(nEqaGNWCFV?O5J}%B7)H;&)X!+d<<l)`Y)%th^;`qvxoh(+9CdN_;?vFRG=qlkk)?k&*Z?FHPP^f`1TjUl`%ed>h(c>HwFt?HTYpQ#+*dAvig7h6^;K-2rv8S;tw!R%>~bPn%fhMK9!7A@w53zPRM}vn4%P50C?0PggbSy?}|u0AE^g=#nO?j&Y6SKzw+_)TSq&Wf&o^<MuYz>R&-MbE+YC))g6&Br4;!S~t(uA_i(KI_Y4$alv)54>e5H03l>rt3*U{?pq)Vr3j*eip~aLC;G?L3)6G2$JG^@?Pesj)Y3^J_YIOv+q?gVhK<SHM#+N-Q2&?4vH9obk=~=r0TY%!sH28wEQlbX%xd_p;}yR*jbmfK=%Ptp>9ti460&_jdjHW`X<}$4KL#7lNm_A4C+<gm%_-p5ev+s{`H%isBq=%rR7vOX(L)jrG-pbutI1rj6ba58qx0wHI{lrX&-3J0rgzWP0q;%n{WBu)R#6(3q0F4U_o9l9Z4V}ZOkBm+FVOJci*a6s;;fH|(|G?so?s$(7|=g%S~aTII6?~u-4yNs-R_TC_bX`Da`Suxkgw1tD|{uQjthBrU8C&BQnE%F0r2z%OPi$sSmkEa$#)=6l+&$c9Hpb4;9Y@#%*WSK@vZ1C+XE3S#w|y#(Y&m8lY>r}AoDc7z*oS%{F6Fb`##(pyvvPTLr#^j?gE4})m<BHNQWny2uJn)0-w(+nx(__?S=i+X^WiMjPG!6iIIt!HW@^xB=AGg4*U_Dh<oJaDp9t^urOWq>-7p_L7CHTrAZ1JIhQgXMy0kDJ5(NgTbz>jh5+Q|sTk=muYo$mshcnW8ZUsbjiz9KYLE@8QAZ7M0Y)PQ6xp(rtUtog@PqxRFL}-a-`ck)#@4k=Xwaumr^--+sz)%uXCT%Fu0Wv9Qu1b^#)|>_=rqfvnOr8xCR@d~EQG?BsyEudf;7)=jK@1CtvQgWp^C?PLxlqkbUw6t=t){y&p@6O3lXY_t=05VDHD%WQ#1`VA(J#ldU~hAuw^R76T}LJN#mIXfWbTI*Y%J3R;X^9;-aJEkVukFpmy8BSlj}?_QsbWDYg-*DjqEFu3Fo~v!7o#*nRHO%O(#;kWBtU>=F#UY=PD+STVB2Fa(q%i<LNuPJZ}o9D5-z8o!jqI!j{n6G`KIJfOLeN<M@{18FG2Jc~<5#9B57VJecSSZE5s&{X~FxsDG%V6tmlZ(2c(;CJ6d*86V7Mk=HHu-A9724zXeErUSeLQ0N&$Kjz;BSkZ7L{y4Qb|N=TsHlTfgeH-csb25m%(>qnc3o!U2nbCT#lo?p{0vtt44&2KWn)htkmLm&4Ok`A`sCs;f{moY?dsHhZY@y>;qBU2Pzea-yp&U}D4Y-d?OHV2H%jlZG2(C=!u##a{cRQTBI?|8c?NtCY%C1<heWHG2#v1Lm&DpTyIo^q8BD4o6->9Qar7u3T6h=YEve7NeHzWP4fhCPokV^=Vwn8c`-s!>u8nZ<lqH5etzi>lOOAq|PwsT=)yw69ONke=*5(^_szyrVqF`Eqb`~-R3n?WZ<7X*`7QQ8MJk0$F<n%y_wQ>ydtEo8Fr?6H^u163e=V$d@$aQ1KyJ%2^w2RXIIkL3lpugO--J@NmP?JPV87%Z94+Zcu88GP=4E@l_(fBA+_HsKrDJf;vx|1mS;QMn~CeF^sdmNSCC=V^NR6zbe7Y=5Kfv^8pOqU!-;Z=wi=3CHMe`8-Vh4Wd8*f*H)aF_kZdMU39%U*WU108ULo{YyI`$;Vsq5`rfhWTo~{xK_ieX~z4Kt<bux2L=0I+8V@qQN#(2vnhzR-W;x`R42nT$ckG=v*}>fVwmQ#OKK<OSoXV&e;`$HBk;P?-`lUJ&1v@J*M$QR+AT{)UaYNy!!n|$%@NSNxs6S?fAkHE4!y+BPhUbiBJA#-4?;iyVn`ibksXQ2Iy)*hwrlV1YJ|0MIN7PfJkk{fl{0B2MqQ1zhUoXnUmvsX_sTsZvRWO9k6)d(x>cXIyxO(Xkp&!ZCnTx1~U-a%!mWKeR`5%&dC53KkW&-Sxu?2Gicqou``$+(A{1mIad5!MuJe&Uch<5b;4NBbKCLLJqQr}10mra2TfqpXpwRNvtuqVEu6El!g3cIwn8$l^;;&Ai5i&f?ag3iQGnmtvuA+JR#QJ)yZFYRX10o*j`o-zEAgLqDOWw!I;vbl>B;fF^@^@4AObETS{tf|NeyIg>#^HE(k0M;W4D;@<~&#tRVlkA*yg29FfYJOcgE7axH??v+uDv=?i&@rM|rj(!0a5J5s5M_MPv`&*sVltu%1|C*1W$ctsa1<S;5y{plv53j9iMezxC!p6w1JIF-e?mOV9@~G-B!|%g&dfh~eBtasp0al&q85bWC(`Umd`QYB*!xxC>NAO0og)KXuC%=~E{(7JbHLZv@|LvUq+JR10q83<js01n>&tOl3z{Vh<&*Y7szS<k2+l{e4MLEK11z%xKVCxn|g>nfAFms6~fi3^%+;Ime-8=#~WWSQ&uf8my&CTUF!`U%GzYAS}&mXX49B1!puSu=uMW1%WA<>|l>5WH%gBkU#o9r`F_jj{4a~AF2<b-=<cT&TZ#*o8XXDR-f;$)$EqiKIaWlGpE&>%<-$#xiEunqGEK1k8N20(+Qwl^6w6v$<2vHbG2?-=Md=Ne>JIUsU8(W-Dob2oMRPX0*b&0xo%<*dJ;E6PQ$-E2G9J$RL;U0QmR5bjuxyAvSd7J>R0Y=8YSCOal{VH+}mh);XlcKh?7nyy{flk78^5ub!d2ca3B6<0FWV6HLp?DRsxGebR(3I3a?aI?KzJxm|g4ZXDq_D@g)Oy4p_o7v#AJ9H?cz2%UyorR>B>Kn)VPZKM1lhDdkqsvU`k8K?$a>_X)2N*sXHvo2!S#LyhepWf^pokoCNs(LCvS7to<}I6xXRRLy{#Tn@<9mvq0*55B5C1(NVhi)Q)0Bvzv<O|<{Nz@ZduLutt$4Ujy+pQ%?6*U!cZ{&`KIys{M2{TwgBUy@V=i#x%~jt#O%KQPC#?uzRmA&D_p_zU)QX6QQq(yPilNUN2eFf}O-?=1Y$HzuTfN<qFf%>*K`0!Nv~!efY?T%D<5Zd_fLu9gUp^wnG((q1+tqDDUI{JSBx^(;R&FP29uw{%Y19M3UTP$6(9v`z+ZM$vr-^TR-ak0x2OZ+=9Ga=jn^1m4@iw5_|VbhO{Z`3530|J;v^-Aq+!B%P{3moTX>LK8<i2%wsSqkTZc6;5v(hdB7hRF`tDtSLD}CHdfMX}_JCQ{2SJP`1J9R(*2Ay-|M<l5c8mX1NA|O3tvnObs}bG_)Yl?8r+tjddx56jdPB6hm)qh-EUB3(zC-BJBOIAJQPQ%-$@~2vVs3!?^IO*}!OW-_@A+<Ae;Ku%NgW75pUiuvr~f!SMHR*G_biG;7XvG@3gcO+7r;*@!b8)qTHO_ozH)!|e{WKACqyp=AwlE)97Htwo>JHOSf3k0UR#>{zt2V`tKo8GQTYsKv@%6)E3v*`5dpj8BFJ2ytO-%&PDv3MISpc<iLgD6CY3HW|HgmDj=p@$Hrefr5U^;lC5}7YA8|?hfJAU;qd?CzgyE5Y7j@NDpoOr3NlIxwp?)0PHZWH<ZIUx%P)xM?mZ;AwGoqRn4#a?v{ByLYhU^EvQq8#?ATHKYW*^A7*4)eJtB;{7G)U%abGFDe^N*A1TzJA-ckWX24a-{bnTa7Ql;or;iJQm$I~aN@Hfpcp|Pd>kH@pQVRPV0YJBfn=}8!*(%Gq=OKeK_-LW0fprsbE)5-r#x+Qt%26X>-K&san}G~7&;xUdFK5k#cKL*Pt0b4hr_0J<8YBlc?D%xqEAC!K_oyuMWV2bMoe$T3TS+W<Z-_1-HedG(xhgesH?*nMg|J>S;KlYtE?vOb50G~ckM%AAAvFaJ(TYW5#PC7cFJ1xi`-gPHmihq4IclaEGRX5vU4ljfy;6k~Lz+Pt1+;rVs{vDz(?s`Y;&IY9xm2V|Ah15ToRydA(tv1h_OBqIR&;6jSf8PSNy??b^a}dBmQ}DrT_O<>!OqLq&4@$YDq0VgMSpdi>142Z!VC)Czghv{+uxUYGU;T485Pj7KDKwz79e$kf1x>EDv$)<r+wJ_Kn?$>kObT_9NZoDf<(kY5a=@#I9=(xYDv!aqk6DO3b^^tN}3Tn^(dVX^vnCXU!Ts4`ETTDbjAe#ThnYsy)>*TPkjTjn4w+~H1;>N>t0a+?CM1&&o4A<V@CL>9v6X;@Q#r%h_5bJ$5BpSM<Cfg8N`#xM{<f*CV^(>WsE8se@B8c3bNo>m^(>$l=VeCQ45QgpTK`hL7*rA8Q<tS+0Rxr4GPGejtBQ>>;e;!uPzAM;#c3rc8a+(ixUiMWYYc}_CwPub3FnU59_*98WlXk1oNBBxQ81(-OEa%07qG>MbB&H_D~uozT9YfeH~7@UCK_Ympt;~4cu_-&)wJNm#;Fv$_u3$2ipAPIN~aD)Bwd6$wM)`p>=pqjAkDKjBCXM#Kt6+BYj!`Z~l`LlT<g{3V3z{ZkcK63pH@(okaeLABBU_{Pu!N(2u|)H_LiDmt+6<-LeVXK4~=_01!p~v_ls&52)Hzd+Zn30yS)tS|Hwwr^*C-v2~b>M^<t=k+_J2Q?U)bgs^WC_G?AZgV_Sv*eqrKMCdtry9zRD3iR0D#Y`Xtfjyks;0P*bBET)T>h?4}^06zprQ71O3fV^rAC=8*pr!jg!vUZzd^>|Cg(niz>6!IqqUXu$tUpW|^;U)FtXTQe#3dM00d=cwAi|6LA!v^_kqmh$0yRnni`(-`5T6F-&eHC=`GN0qrZkw(A0e6-;MxcJ!Itv<$^rb>mh^Z(q;Ez}u3LM0(I`qdtyz+7&uBK$!;WfZ-S!or*Qoql?kb-ql+R^E@!cE$FKz$53n3`qVa}HgI%+ie{%-ZGwx^ztAn}I*b)jPd3kiuO7(A0W#9$_oaN6cqZ#lP0xe>Q)TZ{??mV-nR3&D^y7JO}Pz`g+(tx+b<uq0eSZPp*Z>LzP*`AkXzz>8#gxsY`y!-Z_FQ344LTOBZXVL$0zX=4okC0XF~M#LK(lkwp$z~<fEZJ?Do5J6j$N!Eq)gY$a%x+Iuqi6CIId7jFqhGLJ$ve~0Y4l58oD$)k9XU_~5LP!c8Os<$vFm!HcZ0A^|Jf0i8B!0P%4{tm({Fol&p|4UXh~$>KjGBDomeHIuJsp>#;+Bn|rWUAuNlF|?8KHAfQ*neifu0>AeE)?Yrej&z;Prt*VG^RkUyE(#paNaod?ps+M9a5Zy!gMcwMqm*Yh5p#^yFA{-d|8+Tj<!rr{{u{-z^AIB_<d-Pn}VH^xwFzfGSJ`ECMDQekh~l)RUAq9gGx0`?;;rnL^+2o6c=AC&LiITRgHU&gEOfno_J;11vZWUL^8TfDAl>hiS-^%^Kr~P?c4GdC4(4siOSwEWJl8A1#jMhlc5LB(Ek|I>JCiMP*&E)DlWQVkj=;mCpm}4*abhr)0#fwwCyW)gfr-$5Wz7C--MjtcoP|LP6@`8f<k>ty2Ct+(uj&Tu)pBN8KD|nvAJ*eO$yc9G~JCwa<CSrIFVQi$bL%khDHBlf!=p*flV8*a5=_`Prl@D>HbJIsr@LD6gr3U2zit95TpjZ16R{s%Sh>2>clpB=C1Fh^A_f2?v7g5Dp+J(IQb9m$_Qd<W2%1b|VBP4kE8`-f++_gp3qoG6GK^_M@qx>@y;~s#oh7SKAU&I=NB9+our~vT&n`?T>&aB@-D;T>hL~OYTM~Y|{;G+$^;CLF4rprsf6ZFV3X}^h_Y&G0se0?!>E+rx^(1>T0LHy=)8rOn_}gb%UUdh)und{pW&cqU;5GO@8MauzK0i=gLoUVnyf~K-U{=u2u71z6;FyFEf1EtZ$~gRa7%`gna_j`?Rl6&N*t1<Wv+o;I20T>(Jpzup)o>+YO_ItqKqFLI}Nz1*1gsk6v%6tTisY=r*n{z3_7bke&DNPSvrY0&U8h_8K;ut=!$F6#zz-28gPAHuI<fZ64zF$qe04*FVe*7_)B}@f-^zD3H7)<tg$^64`Zq72FcUmZ$$H_(||^S_gBS*^}Gctcw_zoMfq{G&2IMZfb5=p-z5f9eN2}q)0-}GNjObOZYUonTPc@fT?jg{v1?lLZfhjzQ@f8!Uvn;dSNl>jcB8c^Uu4{-!PGECLrnHWsJYad@3$eu8x1}zpLo81Yj?kEg1I=O7F1bxpxpDdU<K-Ky*(r$+-VijPEeMm8Y;yBZ+>A1Q1G<lP8XeCuHMkJG3)?!F7-kNOF3|Xg@5_LEVq!YP85(hx34C!ES_oyt_5PsB~#5yIK(yb$os0en201at8x+yHOsBBIyTacJTvPUY2bMD1^)}TuAQV`b$bgo2#sdMEF~mYS&o{7$B<P@L;1$I+NjTN7=K3#W^RcZw;MYvJ*i|P&np1V?@7#yX<S|nuqQfGE%te;i^%pC>CCi@Nl9C*0Fja7N1gz+!mSMaa;dA78;uzD2zeB!Us&!>ZLP-U1MF&E+Wmwbl#yHLqXprB%UR=F2!7Rdf_^aLPExsi=Yrtx#}9MDj3m%vdUpM3Hvz4)dl7Lqi_JAjqO!uVC4Iz?CB8BL_}<290n^jsvBZaXYSo*TI0Zu^Az=;Z)Nt<Fox%5mdBJ971m-v+o5FK;yg(R&)Bx1k6DI|ok|uN<fJS_n7j$A<&&&yn7hZCk64Is7Z6NyiQLF#Hde>r4}(?bf|mKMu(Pz=OeB7Qh;yUfP~`1rbexZW{IQeu;EhWoJRUU9fT#)V*9<=dS%$?_h<bOy4JWH`LCFOuM!b98B-lNo8@>|rW^ijoW9*ZWX~BV1K4qi1UZI)UF(~7rexRIBVteal-M=*VDch@4mCes)Evbw6?(){*mH&nt3tX+pyhiw46HdIdw;E1O&6Fw2kPH6-qa*14195p_=mWp?nU#S`?+bX|&Zv+VSx*Kg9igZ5thxXfG;TC~fRHQ(*<AvGzGaAHK!~K0lN)BKeX4A~1#P5~>BX5$w*r{!cvEwryl)&cS(@UY8jSNy4%|oJeO2w&9SQpPg+OWbnz?DTZp(`j2D8E>@zjW_la~VZr|hEMZ#yR&c@8%g9;Ut^hla4)h=j=nzvz6o1-ldCxI$gQX>TS)&iSpL$d1~?8!Y8(GNcL-D)qB7n+}sMToT*mOTjh^oeZ9Y!17xNN$a&Sg6arOl_r*3YkAb8FXDYPzi0hqkR4t3aC;0EyCI820mClleL}SI6kObL6M<IqTt~VI{B>bcPl6VO+AX$Hyz~B}*}hv70GO1sOl>vKczm}^QlsJaOCA{gfp*2Cc>diq@dL3lYL`{{9dU@KDd{k2wjqS?W|}BJ8_j}ptW7E0{)j3)^O$igyR6J!1qY1S>3qc-JqqunK5Ry~p#Ks$%un7<YNs4H>yr#;L2UG#Ho^92^8|OBIsC98d8xWcxU<L7`vc1jQaQjYBDW!tVOQnA+k0!08*%I(4#=j&9e*;!4t_WR+WM}CDRHWpQkAZwPM!Vrg;*arA?eh|&O7u15apaY<ahCaI|pkA=H~XPLVx9T-EDl;rU3wo>UwIVFH7+{NTC`mDH2M$4@}aftQx9^*xAGZ4!xD!S1!^h|K4eO&L@XfpNd*kNv$K-=@Y97s;E-)0C5|JO}qY0fPT)|>rNYaJb?xE95k_yp_PN8{B1NLM0`EMyfY4<;}N$Pw7N9_t@_%hYr=G8ngY7LmAD|K(&_{SwPed%LwOXlHZNO9D4*$Piyo1%Q{w3d2GGY>W?I9$b=2#1ugnWNTc*opBZ?jRpvg~taoK3d*6~2nCaUyEyChvD;KgC+xLp5Yp~=vx130qOh*~~<dF6!jr;6V}OznTs_Ew+yOrnL#D$NdK@8Nqib(g`+K?J{WIz&D93CSXvmk1}#2vihT3#_1nu(Sb184p_FsLNBp!ATwQMU^PhT!x3kI1)}pk%^%-jE|9WD*f#U;U=q3(I+QpBcWpw347MFXAqwm7FKqwELfc5AONMV`mV%ITD;LWxg1o$9!hI|tV?(mMWK_;{jy(%6HM1giX6vl#c*|5Hwnq32%m%~kQRUiuypJ;Z5jI&tV11;a{<d?G6lA>a8nL(WEGRUB`5$^pkSJ1e;lzgJoBDKneDi^bh?Jra_;)rRQQi=QY(zV73&if2DOtbCoVZ-qC@KlNzeUnsBZf=@HP#(M}bthhRNsKw!CFi8=y1A-<j6{gX8Zm@lfD?*-EZ`m?3tt8!&847k}}BonzEfES2_rm!n!QBaT9R1G|~^k637_19r{XEum{bk?~zp_PE}p`JV{lIii)tOj|`DIyb#D=n0e~o^#D0Pve1x5!dc1FQn0VdK<N`VmQ7IzfH<4;qN*}ttOK<jPb3;lR-wp0K3J$Z<+L*0VReXi?Ob9EWO*duw^-IFvfShsU=>VSNn#sy$P1W6GM)rIxOo4(uc65KK}zPTzAfk%Sv3*mT1^Ad!PL`1Z`GB-I;`cp6OKw_&cv>xqL+iS<?<M$u<;*QsgKAZ*9Y|$F`of#&(3!3|DYvINuXRgR?-NW*!^ix^;Ptp&0G(q_E#g8c=o^p+}0%GEcYn3biK&5N-6J<@Vq~yKXo-vt_=VA{N?%d8f4FrzjwxJ4#nQ*ColGg1}22N^cMLc$a3-_V1huW}y__ID}3qe*-@-IJ4ltLw2jE`^-B7gwEn~hp={-RlN&?^OR}HZb~W0HXn>UjNXfS1FS#`c#Ey=9}k&v-si_{fVn2JirZOq)EN~|O8zq&7pi42@hdhtj>H$ol02G9UJ`K*O4gZ-rWCCdqc>#MkSI3Lp5Pv(9tn5Z+vGW;WR;ZmS?HVDvNB;duBa4j$JI(QA)P9jB!N%M&Cq<6qtB7=em)`W{LH64UXn+h53=%EAR!+}-Gmk86_a@*Fq_zCd#yD_&`F)T<14Rh>ywT=8|&(Vf}T#<7?M|*m8b70N;>JeX&4iOqdE1(5h`-A(U9ue{n((sj33@UYfa#BT9*Lj(tDb6ARZh>(K54$2<@iO8rpFdou%d2?9e%~&0NwHSh0y+Ol-|Q^(=;J&BPZKt90t?W<-7@*k-D814IE9H@*$j3o`{RiHPA>f{qzAE|y$Fe?M{D8K=FiDaX2>Ez=@bnrx^wWX?C|m6<b8@`9ldHDJ3ZOJc+(IaxH8H;5A-f^dv&sc-f?9@Y;GH4#FnHi&n|O%RxoWAJxunVN%ovp!B~NtWUQ2Bju2YNPahu)Yc>j^jka3^)-joH{}lV^Gf<+r=rO>TBvdO4x-q2-iEQ>NF5eEC!tH2QiY;5mIn=BI`x?z7(Q_g5Y62iX+GV5)Yg+XV7guLIO$;#g$oH!ME&?@oEVtJz^mqKc(NKqBaggN;dtFaO_CBsmp*B9Jx4>2M1~xNm@Uud~+RognZl0n-1*;@;ur52`#Zf3By>YK{^k;LJR9wZ1k*6wQD|P0#}6Qx2=CeR<X{WgdN_Xm5=wIU{u{VJMT0aHOK}j*iRAZ+KVmY0>H?QxDW4m^aZkir2|?2LX(t5gw%4KVH|$ov*kz-$pl(`Knsg4PrDWX6YgI!rj){)<YvzS6Gob724Z#fa3`S6QW{(K7k={<+SJ7HHq4LCwuA((>T1_WpfF+pR%Q<3nakPPH-*}|G1iFpPL00eDaNL9t4nYlr&urocT?=tZqZ!M6k^9i_~auaB-T<d^}CW@mh2R9>ab(}tpJBOWy*!>t#PlKvUgqMStGGix_+utQbR@~k`j^nDKRysrSsJj$uc7_EusO1PVvsvWSfrZ-Y)&D5&~+FssqNR>a6~d>xc{#p|}buG5Njgss%lo0cXL!)h-80!o$Flc?i6MWgP`J1e_X!<(h;@jLWC%cwm?VYc_bn_*h<0EGL?3Tj>3RWgp*+R9*4D@!a_uZb?mpo6RtvGrsF#@myqahsZzfS%ONgTNZ0@aHvaKXk{PGT2|b0jyopwhAT?yM~p@Mgk>ogxx#04l>6goP>8+1@HAF7QOl0Whk-c2A+6y6J$~>2MaUtFz(f2v05E;6t^cZ3Z-8!6`}Lm>ad~b>JhkqttBws+Fi!=ElUmU=^=I2PA%@KlANL+-yR#<2!PMA%B(r(vnEIWgJ%AEN2|0<)=h?D-iHdRk`AHgV1fsjhY{|*v#fc99Wg`h02yZaF*Y_|^-CJ5GjxxyCNlML1b~pnA^jUB;+!abE!QEddkb#D)yyt-gfdsfhuO7f~QIP!h)p^YUavlm!Ql!bi2GE}sAI`s*jpefsnPe|d?mrM8xkCubiqU@Bkpkj;SZO!(>K+Ajkb|iO1Kv&oT1@h0=gOdJfxPjdroB@unqo%kW*8rW7SQR)*~_HCoN*4hBbpZ!v2%%_fbgk|A<S_$Vn{tr8dm0snzj^GyHsfdg0$9d0b>i7x637kyIUMt<nIDp_Y<3!z;a}1jx|t!>IkhO72r)Xc+4%gN^$iJvu2?+vMQcaTU<`L`Sv6?c$DOnZ_jKwoQ%qieO6|V8`7c+pC?^+zMQQ{jC|Bf%EqCt@OPG7622?N;$A}>xjL`fdJog~nmM$yvszlUboa>?iE~k*XP4<1hU0n#^jER7uV$Q>BnzF)`2ubIvPMEbZCYKq2wjcHs4<@^D?e+-eAL)i<pupKesPG3TUBfkF&&qH!0J(#D28D8K^Eq9v=>Mk{UqaB*xCamu~7*?3?~0%>^k%5=cb$&6?=2ATP%52R9!u>z?V_0J*8b2ktjy7$m_0E*Jd3aItc92c-{NhHXCk0X@94AmYMD+SRh7tr%bO!(|GkSQ2N4v@K87sl%WKy(Ktrt_z8_V$M|OMIG-ir<l6&$j}}Tf1&^-I{MeJ-_8=dLmIzTr{1mj6JodCBFHLh337QC1DPjx}iR|!={@KY|5*8K|4`BPW<Edrn=n8F8P2rm4L|335FK2bF*E<o>VT!D%7{*JG@02Engm6^ziSkZuQ?c3;)0pytvp=l}>iI?t$=Ddm!G1<B_Eq+tIJ8Z@;Q%#a`~z@C&IOi@U6`?ZG)4Cum;`!Gn&@vmKG#!&0L;xnmD+`+`G6xiOm2r%Ab5Ng^`UtRN#I<<^@^OpU#Nv8XdZ9sV!P*yH985B))a7*hI-cp4&x>nO`pIR9g(m?i5!}?)kg+fh=kB6KvB%^u8e2wGAufZ7o@7XmrPgGz%A%?f|MD9KUOuR08GhxF-@t}HFWq>Y)gA!!4>N+Xac!AinIgT1v8rjLhwD^Y>yst{V8}n26QHlGzqF=gdQW0SaAYdBcRK!ShE0m7?(F>0+F1+&BbWS3+O+BQzeN!Hn0S=M~(^2=lJC>FAaOyvc38kwvAI@8I*4lbolpA0aui)O>)r+f4;6>*dKWW2?}@PX7^Z5(5=Zafz(JDIoN1nlFiwjW=}%)jvhEQ(()a5&jQSITM_wj<vPQQ_A&uwtSr&FxL?$(R&?gVJ<%ZLo&$soa-?7PkAIkqH=7iIo=Xv7+W651WrUlZ2t<9`Y!c8r<1WF6I*E28G#F1bmM4p>(@UZy=_tPA(PI<~q2E0<Qd{Fqf(gP`Y{I}ct2ScV(BJlXS(Se%o{;`=tQ0MndGy=;zV+S(3sI|3=)uBY-J$B}e{?{qiwk9VqW9k3g!)ZPUNr3EiV-#>jeaR*?p22kjB>V(673e+wl{otzZO>f2VNb1lv_xZ`OElQ+5Vq^Fqz9++{!3xS$#dv8|ec9Gg9z0e7`x?C?)T<0YE3FyLay<*)Xe_*m~YX@7<@3r_tZH{V6gvdjp_~CKe}PeQ*Q;4v>%iL9e@R{deHkTk$lsWVfa?Ne1s}K4ieZJ6wwf&NSkM43ElsMw*9FDL0N*G7*Yakq`$iN%7FpjPXYE1AqcAJFf{gR^dU`WkDLMl4Ii)nQ6p1)8EOI-s-j&&`kQA<otrtgD4LN-aDifQSj~3aN9cfbr&!T&oO+#AL3LRz|%TAW+|XvaC$19Zue553Yxak2ENm}<Xw-XAwSbE4D0&OCW9s9oqA)$TfGhn+*z9M8<uQ|4<HIxt`8Wz(PnKuDmeR|#em|kp5n+DZ<hL?X3ptq#;E_$s&@rGU-+TA&}{cDLWvmo5t7HQC3gCMM(UB}>`Ef8mV<Ba|9`P)L%l_83aUcV*}_x*`JYtYgns0$K|7TF@-sW>^Z&gns2)PDBX(8>k*hmP=ZUSbazvfQ=G2ms$Im}y%DXkJCmN!;uQbcNImS+mF4LXv1#{g8-wbRLz0`|c^cbY2XWxuQxC6}T;XdJ#BL5eT)&p6Ugq-A(Xrgr+8p1#b>X__!s;&!9@99;%aQUv;Ms}Wtc90`c9)k}^=lYGpG>c-$R!An&k!~yI++lOdh^a35kxJIUf_*oK*xMCi;OO=c`^ijp;0<Vrh1THj7akY5Z5`&VezA-yr^>yiEs;gmJXG36K*|gsWG(TcNvTsP@Oaj3*Q9YG*a2G;*Q?7!YK=0snXAX{Nd%Rz%5Al17Si|{RVf4s+PG|;870x+Iv*<2bwT)IG+5J_W#HmT7Y>bSVE9bi4I!GKg)!k~K@*j{C#~Fb?Fdg9YGU_DUI7t4CXVsuQEkRV4heTMB3b<jTB!Pug`*Xp^y1h(v1TY;HdLseH_Y?hj`ME4_Z7fAi(@cg88MPp7O<^Ukc?=9qGK7d1KMEcvGm#2+ne+96|ATg`-#o_?`hGc3VOg!aKomHHrO#3|6RarG?`gG^g*Vb=#>Nf&J+k#P$f;3Qx;!B^)6SrYm(`*K%kc4I3XQQp&7pg%DZN$WWqHH0=I_Ya&t-=F-c%%xiK1g7+aV#NIR5KZ4pfY6@RRDpO|6Cgs<iJ>8dx1KzVbX#`2Mw8+!pH6{L*R6kvv^okYXRKFF0V8%dZ9>6Cx_t;S`KzC?{}Zp=vz&op0WWZVu!YA#@<4F1T9turPJCF1E~eh*fwgb9Mh8nS;IlmjbjE<fr<OQ3f@E3l7Il^MY$Br;h?p!e^gQ9kZFB7Z=K;z=@k2vvebe6;qs(vqi2>;p#U{}4e>&kv%O8pmXQu-LIL3?%8bVf0{4*gNkKz#X9A7w#z4#Qd8+?BSig(UYd;dPM5L_}_KNg7Yh)5{PI+y@@0-IALebC_2#dT$w}uKuB_P&2fUP3@#->K6%7e7u6f%NoDfbn|!$&VGr32cUmO`Tf30fFk$QND<fh?Qetbc4}D#}623!#22)Ur=1f280J%`i6FEb46%OE^PnHd0Q+zgD+8w7)wh6b7@M$eYe@jde0>m$hJc<!1PBh-4wI^AEE)YUVN<N=VR^gl^Jns>uM*pth0PtsTW4h@U^{X*032J#XrJl9-BME|Ei~&zT`I9P)1xWx;5L@TuuAxP%fs3X)t^zR``6sgU-;RfufUBjev%Nq*{pmy5?N@f!6z6(I8AWlirtHva-r_<FFEgL*c>rhN*vy%4`<T9)v8lVzO4nc8H?R+J+YRD!)^G|XeDjc!@pv85F7&G9ZbL1ImXxvIPj4t;>$Y)-lC7lmv|6t9zk<g(JcN+o@mCMQuMM=k>nuck6N`!rHQLZ1u{fgou1?nl0MVs0D%d;(k~b<|?2JCW8W3f2+Q6`lE59WtX-rwIhO$J{K8joA`u6y1Y~C7=q)1}HO|c5OA!E!?BX|DjQeiHp>a$Rm)|LO%-I#G^4*JBntCc!Vuea$~uU{H_VPyu)!OmFv?gvaP3T8{|T@^*`(Ns%{PgsbG>LsG0Bj;Q4@#hr=E1jQQ7$89TU@Nlg)~V;LauSi|Z)x#te4E}w-Ul8{yZYMHjwr@(q7tpH=sFG|{a<Iw7m%vp(R7~4E>k)$;wB;}xkxrY43BVVw4UAaJ*WxWEd6xCu!cB`<cg%Q%3<;P=q7eiT1;vNj+CSrAx(jF0;f-9=o^jkn)BW9<LA1V|2Ztk<0nhK6;4=cuASrSi+^+QB@t8z7#Yl>yNuW}Uma!{BU8mCjrdP*H-HQv#5*@{yvDE|aXJorN)z@=ujqtCHEd_b2|u+bjRnrM6A}ycx(<V-oWlZYK8(B0Wgp;5dI4jX3WlgmNJnFI?MMh1;N(N<Em_{hW7bU%>jDwM2ZLROF2mKcf5@>0lp}U~PP`Z7jCpeei#5`OL`4le8vXFp)OtnQh;cQy%e-nkj7Tsfft;=4=COwvRcS+aP4}xY{iMKuME9z2<XMu3j+KF+EQ@6`i76*sI}a9UUhp21wn4WcDTj*0Fv@#CWYDaO5J?&`5@Iz{N6Bo?2>LtKhYhabmA+}KXZe^opD4xW=tU+`^o_hq5H+-s!DNU;e_b095{|q4Ivq2{bhEh}=ubz?h!hx|I^H)gt&q39WX%p92uHdLxurf=x@yVC$h%2iZkpg_iR8A9bY;(!c<FKv3@X!?Q5+|(MB8LS4-}DM)VmvRS;l>Cl7VNNvyUL8Om7x)l037+T%$k?w{Ks-$6~g6-fzZv)m1Tv!m{!YUqD&y-Wupx)e=c13)d<ty3iqs(-4HJrewDqYEe<HVxQ4Mr2*Qc<mcgupkMFVFlg$%vuKEB5_h0w98F;I^V^mV79%avHIOZ-=`E?%DdVC^AbFC>tH+i+4k!5X2v=`Mpxb|Tb6=+ri|29~e{JWd-3-p$l1jgnln|pYqi%A^0E6R>Kag0s7|=iD&KoTD7kDOhNQ%x(As3a1Z;i>ZzqRxZ5{U=i3z7?hA`}~oVy%`5X3Bn>?(7XP(WpA|FYh*&0(eK6S1MBF)Y^UGSksb)jZ(=65G1VI+vF6oJg_h~=`)b*QPM{zgK<tW+fL#e`?2(xpED0ZNf<`A5Y<Iv8P95ygWH8L5s(PgX(`k<LC<bs8TK^J#8q!^wwNuVOi<kAjg1>JcNtALyJk}#N<ad^o`*lZQo|I1DTH#{Er1;fQ&Fzq1&&-JTW=Q0g1R-*;c>DX_W-CmCQZ*k?GW#2hE-x5ozQ8E)}-{0?}{O&08AK~%e1eON9aO;A-%DoHTbzECI1ByQYnRj$->h&Y!#`-NG(*2soGxdmuvE{T)V07M5p-&^E4tQP{>k%|J?CM!LbP*<|BNWIn-G#X=DdJvSJ_+1-tT(4I<;w9ytAk!pc>?b_fOp=CljeoDkpwR9P48Lu#`*9YbGwG}S>ffo?|~(A%%AYwWYG-)6MwAqD_?8&rsu%?m4D(1L2iTd{R=xEDsL2klZI#{B1_!czLKLNJHxqRAEgdX+aOe^jtK9qp*Zc<cwa7#6)khEO|f0NuZ9ca=q|#350m(J;Y7h<T^-N^8Jy2ZeH|gv>)_d(^XSo_aFbG9=r`9-04}62ee*Yd+sZ^<GIeLA5LU3tJL)=Jt#$mc(|}mL#J-9wVfps^slyw$~VzIEsS+2f}gEk6Q(_i7F-qxMLI?bs)q+mtK!xF<80i6(yG)-dt^84`enDk+vh_@IqlR%1Wbkj{ak#HmX`)({}5zoB7g)u?ei(sZcW7hOq#{Yt`JS0}vVPA_<BAe1HV))=sW_ABi!tLUznzJblf*@Ci>^z_1{H_N-#0=aNeoOqc!mbff;4FIyc_@r4moW(wbnQo=B{%BJ`FK0M><s%k7)Jk9jLUi4u`4zziini+SO`X_#|(48mdI^=fY@(xLZSbGKI;A%gnO|ZUr3fb=W!T<y$y6}oy!SmBO4}jV^%vJ^hN_bP6p^&;hN2IUbw%RoWz~!IVV>un#m{h?l;)BDsp|fd$jwl3|7S0OH@szogog^dkoSt5<FRJqRtUFtShL2o0lUF|xUk}q|L?HQ0Jt-wlC<Vtn0st|6hHEt1hY2SOaLx`$a%zXa+w9hwq;!VRoDQ=b0=_F<^ff|gQe(VSm9tC!6Tp}x<J(7eb}j!DkV#M&eG%32n+~%`DC7mfZ586BgzyYx$3NEDTX~rtDZQfp4`@ot&q%}|ifF8tg(J7;w33h&GOBJXw)vBYaail9O~~mD3_<}HoN^;&I$%F}%K{}@PPU(}6IbCGCj=<|r_v;LA@||e(?DKKBx-0S8OBxCFOaH$+_&ivT<mzO;3vYMWh#lq+@6C<T0BO!%3WFbYEA%;d6A%GauzuXdr;=hWNhoa6U#1My^VBx#`x|6aQYHKAt-r$(I76<kamRt3jXbOh>%gp;3q4D8vJTZh!FHJ=sL?`AlAbNg<Pjbf3k$$p!&T+Ay`+wj0usy2<$=m-|yqUt0(o^j*xx_h2Yh7@>Y7!f{ht@a7}LXO{w%Ag7Ldqt{&>%Tga0djO?-t5?G1rY2-#=V-lBB5qx_V1wDghM<tR;h9Da!U<zvLRu~O2ODRB@JRIN1V~^@vaZC_h*6xh37#B3v?8^PwJA~^x`$V%DL6XEpZQ8}vfJKPYDIE^ql!VD-61c+n<fUImCSd}?t*c;MArlV(nSeAfTO4@!J!TqIBCuP?8E*$uDpPS3A-dm7wiz0vOPpQ~$Q=7t7z30LqQ^ot`&oo2;ChcSCZN`5G&F?o#1BktcghM~?6Hle_-XHXqDvM}iUY&09dVf|5twA@>(|4;S8Xy3urN+7unRsm`~|1}{1p7nP5nPfxYnam3diVX&hu`TnQ5GEw>LN=IhM6#`;P?6bevf>3UePSqJ3lb9ftNsCNYJB<-2|MI1R*&y&8tUp{-kfFR>OT1x9|~nA2`g3LyDCJ6K5pbLlBu^&s<1Z~Y<|@c6Y>coGX1bmSy%EUT9KmFE7y;PM1!-FRe=L5epzIvQ>{H!kTAC(zVGKP80@A@sHsN(9oj1j%J~=SI!mmP9_7Z%ZhJ-FCxLgf`Hg?zZ?jF6j15^u6>F@~tlttU6bW>gsZ3Fr!Zi(|wR{7F_9B$Re(Ve3Wa7i}~pSt$QIx)Bm|jM{2_vIsbX7%LftUN(6LP+yE4#)tbUX`wJG{^j$nRA{qun-zAeA`xE7)%fohsQJs#Xq^)ik-_L{*fUTr$)+`}JO7H!H-fd<fYIQ<QMhV@1q(#-{#2WIBZRzHxWO011WWb@rQOejR>wkNT_}>P=zu2Z`>WXn>k$stnvQ=>xw5jT=!FZc!6GI~vpesZc9B~aWg?=-ygnMqzCx|+1eku#4YnTz)!|i*r{5n@W(Z^`RLbmBi9EweCkNX%Cy=dq*P8FCv$%N=-Z2B^Ka@sDD!CCdqLm&3gC!0=7yg0bqtfYQ1@s={CV!{3(uB@(2G*fZZRc~^SjwSJ3DDS%@j9I#M=}=u#g?y8JI=kYieOV@@iJ=byPO?b|eKfYgSR@Zk4kB)l-~|Kn(~l(<RnA!2=(KczAmJ*Xy0-fsm-Um)A_jAOa27bL%c)2)m8X^s3$~44Y*Q5e9KxjNASza~d?^p#!wC124AX2udn(I3DVDg-GG=TD>~$eSpblSBnM_6N1<O`y^_&yrr_yqNqdJ2nIIMcKN8-x<fRfbEZcsycX3tDgi!m_uU#03BcB>S^Fjv~;uDVnsvZPa<B=0O_=6K6s9wN%RR1Gh&;)j>%mGHtgc#V-65jBHSG+m0?HVG5`y5O-O*dM7Z>6VVVp7Z9WP=ePYCyzKGorFD;RB>oK`MALx1F_9dWk^Iy)dnK?y(~VzXo{ZoE1XDMKDuo7ig7_*aNqH&^9?K)XQpx87{(QClEt;q&TK&98sEQ&YaE6n1XnT{xJICWtM4I#RIn^8F<Y-p<T9lxxMpHFjmzJ0vsZtT=TQvQ#h%jrye`uLg?-th9goD9)EbUi%0+MrsOD6+rnvv$gp@!LP%>WtRG|Sd@vup<U-nxI(^P-eKiz_55SAoMA$W?6xJPuXHxoNxuK)u0nAEai%Ap;4feF(4*AxDL(+M;}oUshI3m>R*7rk_>Ebi2M2dnK=ReL<Olc2cn7nt$^PrXt6e1v_MR~#vt30wbOe#X3OS1^hfW9pM^41`)50-)^g<P~D_v%QB1mG2h|hxa-_9)Dg)1aipJ90?MRsow~Gd&z>*GwA1>g)PC%SIRYh+7Uo;U_jV^st-EtI!55d3VIj!bJ%eohmGib!XV+KOspUu+D-fSBEAYzTWt;7;=iGdAngf_=K>ko*L)2nbo4oK;E?gp#M_>@WRDUEN3$^0{io}9CX_C|_DJVY{9j^X<a)H4VQ7cR&&agBogwbgRE})=`e#)f3H@$qEnt8zgI1?bEJ=~UUVRiuqb<64(tI#AYd9b1Jf|s>N3)bTwDip?>h<)&`D)r_R_X>IPj>iF!fvoe?c~!)glko8hSAhzs_@W+#ssrZ%$-G^p-L0zvb+(;;*Aw?NnIW2Nnri@L*_#jw$T7ny5k!pwC8~6b4S5<6DN~bXb^5F(BK*<UlGIca8;9EI1E37c*FO=icStibY0{du?&CQC=5P=V8n=Lkwf5pzIFo80DTpn=!KQ6rE#{LE_Y)vqD07WF~G_vprBx2^3m9bEXGpMTm>_M>S>#Iaf^yMLfl@bi#il4(ScKImSHY7Zi#%O@afGcJh0v6A*LWn+9}Ec;N9#Ga03&Z6<>t(QXNXTIx0GZrEk9%J+1*VhZ#$sSVQTvTuxOKaeXmr`@m|Qnkb7!W&KZ-1*)e<<eHXhxjhWD));*|k;UIL4=n64S{$l`Zh1=r5g3JrM1hFO1q6O0rbl6jyfNwvxkzD&R3q{SS^x0Sy{<+s5~NC~_`dz*LJaY@WkDZ2a5t@HZL4a}+#$wRTuk2`mW)*(B+84RBYD!=j|aMh0;AvfCv5oTI!NHWs7FSZEK=@m{q=WN>l%{@8aw+>5F<Y?+IvF~{CzJtKuIOO%Yf*ob&R1C+cI7-Cx%AH_1nkhK!fUOTM~x>SPKaFgb^aTI^LL@|FOiYrdt$TJO#eHxFnXAQnxODu27PNT^EK%4pS~4{ti%#0uj9ybiCg`tL*k8Lk)9fymDlZA$vn?4cWh(94{u}aQs8g*^Qs#M8faeMEkzy$~Qu84sxSL{?ua3LJ@n!t#|O{m!xgkp*fMSyh~TbK$RkhI?Hj^!c~G<-q%OuQT9@Y;?F70T(LrNQ8VI#;uMtjIh20^Vq<4a)3Jla<{flhD?)=Gi=H<0xZ5JJ-C;Lj1ajtTzK;Y$d=D&+`W>qrmE{>->@69<mZ=M<cp-~1-I7C_lN((g5lX5;IBa=Y{sUv=lBuPs4+<K=`wJ?)E%xDg!aQ)pZmJ*VK*Zf>|3`^DmTLg<0xonZVxR#PB<@f)qIg-lcIrB9lxYtMYniHF=7(%Jx=%`Q?=CQjlh2%rdo$YRwoJ@3^2eM9*I*U{0e4#1p3*AV?@uR=_Z!dsALHFkE32$&5;POO1M^jgk)5{j77}Wqqj1pdPF|cHzuUkwY^5l!y}$sGvsG<ftt;4TRHxj`Ahm(u$Vc-NJ>`4!t4&}FfOOBeDY&_1ep=Y#t_f@p0M);&(@+>5eLNgvFJvMX+p~xlauMI8loOuK$k!}wj)FEm#+s#F%9B<EeR~CsE)99m=4~}<7vEFw3Qe%bQ!V1IhG4RX^z`i47JdSZB?P)TJo?^Wg1DOEw7dw0`z2a`#A;QXxtE;)C((HV8Fv+eRK}MUjE(UR*Wr4GDp8@Eqlo*51*Tz-0Z0p^k%QjS1X;2Si4OREVw?QJj87{f=K;CEV~Q?v0)stZXJ5N7#3w=Ky{SIkM_gs`mmQmk?WPlz)XbQG5u=d-L)$#La?GI~t$|0O9|c?RR~gk%CJEzwB-93oL8$gN>c;zf#tXzZG%uxy_lmK1#7Yzl4P4S8Hr=Cqp#9#_O-z&!QDctWY0K~-*}EtPP(<J@?%hVzw2~Pv8(P6~Yu4oC&Sf5B^-E7)#kgLgEz-a`L4I=-PxlZV+oaK}UrCtrXh<7-h~MI^s5Q8d<#IFp^nf?jfLj}&J&qrH4v!$MUd>5J!82sej@?L$_kn{d^5t132#(#HD#EPXST@3sxh;S_6Ch+F9>MLmWSHSGGsqx$TN3#<mi*`XM=*)XuVfOXzf7Wt6$3c5)*6h}CL>zMR7R{`jbjoqKc#;|iV45x^Bgt+rPHU2G#y&*b6GNiGv?8+0pb>Ep1zHw@WxI9Jj|@KN~0ppn244KbG-mA(ed#`MAokdCL_i|@6u$#$1uxIUp+efCeO&)$e#ZdJ8d`_#bTF>tAvxWxjBr09DyN!39EvybzsAm%3mT{DbjFLAWf^6;x#cw5qwFsbHqBAI~yK+pYwmo>6RSWSd1#)91pb75#G#<n5A$TO=CGB(xEmmbTlygv;_G;&lBJkGNNtd_)A9O$x%q?Sq0zkd-HG`nM7Pb+N@GkExlNL$M~t6a4Jtb%sV1$^2|f-h_<NM8!H3iTq$&gNkW6r_(LdJ%BjAILe?}*MSbYboAxLNOvR7X-!|Us&a~Dlpk$UBPXL&UtI^Yj?#Pk2<y7!NC~$AIc;wZT0ga`6K`IJ0(=7eA4HOQL9DCDSo(epnfY`_+GkMkJ-A-Z$KWeAl1*!!1$g+JtYt%J8^!r-y;==r#?I-jSY@RGCEfokJ_YsdnZW9IpKgDWJquLx}MX1u_s5(JlfkainO)2#5d_AAduX<91K_{m|kUt3CRM1UIlWHjo$S!VbFH$4jcxZ!kN|Bw(DqM_zjIQW`%b`-bcg0|Jz@I~H#G=goQ5y}~Ae$;ld^?si3CO1HlGqd%-Q?I_5dpAS?{|umbwfGz4e?t{D!;C^?#-%3WX;3wX0Z>5$tp-GrUdG6@JGraDu|15rK6>6C3WD{_VXf>%bu>^HEXtzRS;j*Kte~E)ZY@GpmM>A(4Sn03B?&VR)(1HARKXAEnYcs<Ezd(`HF&+H_=i!xx4XF*}z#fa5Ev+dh8U0)&qc_Yi>`Wm3@1&#8k9aE*?aNm*bgG>eFpBHu^qC2dWtOGe=NmN2-j}2SI3QWR_CCE2}V_^G~jcRICaUshE!e_^)p`F*ddv`$s*~wWfF>ITHI6I?aMtZb3V^s@R4iVij5QFHmn_C|+fr#8UqP4ca;Qx|Ozs=qJt#xM{?b*_Evv!_QXBjM0`|!ocP5;s3oy9fS23LAQ{xgquSecZvi4J#XBo%FFR!jdy*qzaPfKMEWXu7ZL9$0S8M(f=;_Gl*6)I={G7=!SWfN_F=6$yLi;eEs;P!@S8T^VvvA0*eOTK_hLXm*tr}~l;3o<F9bFHWO=}kh4P_RLsm`XoS&Q1=&FW6(hYI*i#G%jIVp_r+W^J&rn?(Z4$VA61it>uHC~aZf)GF<V|<zjGR`CW+?iY!7e_cZMogUdw@U?V*H=ZM)XF?iB;!k7387XzCN^D6E-mo<PTCZ!_IvXh7Nt*0bDWVIFGK%6T9BCdlW~v0qTC)<&XCO;l;z7Z`A#>h4Al5m3<ru=4W32iz^(@kG9v%~_ERCUGGCax-Wl?5$_g(wqJxrzcuI|Fz^9j`NpvPF=}cnhQz&6@T6*OIkweos%(KD&J7oOKMRbvYGOd-Cvt<UzZ`sa}iYr3wHd&U9y_scGLPyl}JLxjONJY9uS#6**a>K8p^-TK1H2lR%BdtzboZyQG0UgP(<W=b%IBH%-Na|oS(2-KFgLBu^Tc?*Q#C#Bp*ayxs+{3RdR1^v$nE-=@hd;lJF^~+`^7_13XJ%Yu%`}+vP#|`GxrRyG33M(WcY+QYoLgX0nrGVQkLiR@W~<UEZs8lZjX-^9v|yYXS^4i#s($>2fxtu;0alXjB!kV<m#TwHKHr2wtn#JrB5sch-IhNZBv(Te#=an#5BP)hC8l!4eA`Wpf4<;CwM||xSc8+su4cxUO`30eM?k@QL@}nJh}>4f#s|#f>-WM`#97~o<gV@ouuzI`S4E>9&N*O2gSx|I4LHZ3;RPUg(IoWr&~!Ef=2u1La&_KKRM;J(z7Sy8`HIkHE$HMo+lvuN8N?|?2!w4hiBnojSVNgv+7Pk=_$*oyPPmT)5g``$-kX)yV|M7$J6s-1W}HZ%F3hg?ja~hHrc(na;x%iijUpC4Mc`I?$DHGVYgMb8rsHp4-^Ow5e2mlBV!(g$R!uB+VB21m??WRkO<)i94`*0FK3^Q;u7*J_E|Izv2oMhdZ+mbM<(4-dAE+*K)BVCr7sHVw+oc)j+fdz+++W#X%8gZ*ORHw0m{h#x0ym1f8dC+5Q+>`}<!<YZLeh0TG{W;q&!{lcq7#qpmOu$m_6sgP*7wmy3XL9|K0<SL`+>+VSlO4Pi!ZViMMM4a1I?Zef&9-@v1I=s%$BguCaT1fPV?vXt}W!b_s+GpktMiZ7IiBLUSuJ|4F&I%xURNOhZh~pt5R{l+riH`M#5-vQ#43=T^>_93)r1ylt!Wn4pgYYL}irZ3xs*e*!<>jH9J^T%>U5>OQgu6gMGUU_X+L?peBJV*uor<2WKy;tbxJFSJkKvk!k7kFj#@fcUh;9^8i~M5(l9Ki6O#6%h^uk*!V^@c^BJd8Vgw?0io3}dE_--h7_D0^h)bAYnSk)3a7q?!qz?slgkSmL0cC}EGhx@@sTQo5Z*Wp9lJp>V+V@-F7B5UU;tA@%%k&Qy_=BXvQawx&N_c{8YU6E{m9eEO|70WLINrOm`&vc3+U5kWM}YN*QD=k{Wl#4&BQ$*;pQTPGa-6EbAzH&NKx*bo(!pj(m43>s5&nyV~GZpuI&j>^E1Cl7~IES*?gE=a!cXPuT2V-6%VZz<(HWB&Z=alUxp>(Zi*t>x?6uGk9czTfytNsZa=ywK;tC=*Q~&f2MO?r6?pf*fm>2$CcU$=nC3hKGCUivZ>D~w6<h_7PggS5?OQ3Yw{JrOELfREZ+8ppEvuWYVkU0{j>(V?&ve`&1W^#3*!f<cze4T`ypRcz@E7!Zg2X1yKqTL4+D&jYes5FS5q0jIek}=kj(b^A7-jAnWnn(FaFweeDg@I=EdcW7to^$Pf;!~&kzU4RaF%}u4s8Fg+Lz*F@sku|`}9xvN5!NzLoKs}(Nwh7ug;ok{bap^ty{$^{TAv%?Cn=QPLBEq6m4-@wXLC5{_(pIlv_yVQ^@y#&~+-AcS=GvwmoeKoojN)Wx5~JkYC!tNS7nD1<8AW&9K3p4+YXz!PB1~t$Gi)^^?)vn2luAK7qHZ!pC{6{V$&-dfqyv0V)wndSZQHw72dU8^`N6G%}7+Fol{C7M%*(Q-aGIOBpGMNp4D->5L_X!q|ie7-c8_I0+rrV?%&<>}W`_(Aaw`*1RHsV&zT^1;YMAfv690(5i~ShTWGct=$r|TfLW%ZN1hv44Vc?<EcaG6vLqnfmC#!2YJk|>DcL?7GRiTestmF<Q@nbX$&bc(Vox{uel}}{X@IhzFD%%hvXNMORydFEv-sps!Kv1xkV;JZv;{aZ4iNxJhcI8d{`pAuK0f`XVskoGtwsrbC)%YW>Z`YE&Of5u%t6793LXWSf5`Pc;@OUeLJDoH*aZ>^iatBZzL&RhYo)VcG!m@C%>BFM+-iuN#7_r;;Al3*19$mGgpM?@g1?cV0ZMXrZ+f_4PtnmM`1?mt50yH#Be3b_Z@90MW1DE4pFi*10NB9*-%HOX{@iNnAFQcFO}>SY>Qk@FF|!C2HYEo5xkUVW0FUT&N1OvG1jR*IM5gCLG;Bdwcx9+Ve>nBT(h9pSD%G41BDUcNo}c=pkWux646>w^2>*QPOienESa~UORTOv(UTn9-2F`K8=wiu!yVtP0DW+*Xs1pq*_SjgoP!&Z$_7k#<WxL5gM&<ljL=U+2FSInVSjtCM46Ry5y(7gCyg=mCVO!<cJds!*-Pa|S{4jf6?(A$DQbZbfgwla%wZE;KgkzW&1_u_yH~n3-kk=#gCrUt2mI~9!l9n1D5=vPZj<h#WpXPNT4-M%RlzI!)_x=OlwDrk8Zjn(x*VDlnMP_v_kObgQ6JljLSlYUVg>;fCyxyH_EapyPKNa;`-MhC!21odnPgBRj)pR)jb!Orj7d5h$B#p5a!#Af@fJEJu$#X)P8U`7`R5P1k<pW!7LGcCgmce!V3EF)`qlonkZXFI{tDq#_Jjv%!?VAqch#hezv>96iT~sQSXUM*<?%MU7OSahA(+a#mWjwLSYA~5KS5|wv16y~kfTs$PtPx)B;G=x>R5R~8^PH$X;=>Nu+S!0Igwp056~r(B~)LZg~6g^D^rmz=gx8}S4JnwsXzbSDoIO@)Gp84nSzAV&SURn6E|DPw3UwZIj)SHWF6PbHSyF51~m^X*$DTu(7}7;j`Vf`fR!AY>uK<D4d@k<Sm^<||B7_?WP>Y8f#*#F)H~c=+tQ|(F=4T9JL=nF1mh}v9N1VULEDvwbcNhSD#71%5Nc@;{ujItZ0k5la)kNt0YH==yOfpKc!WL$@oxk==Sva@hObhwSU|W@a4@Vzn#-vmk3hQ`v?-OW7;o|W10+CA!)yz4)WOocISM@n)ZiRGzy{-y+U9quo<^;qA+rcb3%J@~M$v-U?WkR0R=32k@X=hMm*8GZhK<w)Iha|ezv6%t!<>1;%~1oIL`C-0W;GUCXL*X&s_m-Xhdthb-1C^^7GfFX&?m?XKeH%J0#Zx$VB6~X@zg<?OA0r~m%n-pb4k42Ydt1g&6RtuSYNW<h5%DlD5i*k>Na`??ByF^B|0hs#i7jx+t_rdtOb0Ih<=%`Vi&KN-m8$5LnfQ!{DW1Q-xg>x!7>vziZWf)!IaI#nwJ!pO@4{x?)t$qS03!?AbMSKD2A>=x{+d>&EepDJ?Z3_LH@BYLX1f1*{a7OoE;B%B^aR49cZiVzk%KbJMa*Yr*i~(X!T5;UU`QL6gD`)(0iO-wI`~iVJi_zRGS)0FD()Jf)00!kG=mUvbb&2B*3lwB-@3q@$p6_U^vx)=6+)7vVRMAKn)mg6`1i~)7-m)z;iA@z4!WOUF1UZTQW5>;LY#?XU3`a1K%t#CqfI|XNJ4rQd@CAdUFZIs++;&1s%uaujDBjB%qF%E}f|)@B^RkU!Oog-V=~>gcpXtt&G-Nt1_4XL-FB?dx7UXQL{RI%LHZYSe?y`uX+E6$*4!&-Y<A-5qM3FbCRPz-s55G_2C@c63gZJAk!LU@HJ${dx7JeB=a%UmL(%okI)fi^X0a2{8q5h;|(UlSUZiGWQMh#FRP`altb*J)bCvFAwH%CNvGhOO|sUD<`&aKf&RNi*#va_pou_s)cM-P-L)+8N82<*1er~6F<er0QAmA^Ox72*Fv$}V`Fd+l{qju-@w?7^NNza-^#q4Az~q=j)FSJqmGU&ZEri5ja0^}9rVo<;N$WFjb*HY*5epen*#4uu@H}Dt($1+UE>&w8Y=;V<=Rrx@Sxx9AS*b=-sDp$7-;P(gv_y`Grhr4YC<wVRcfJ6T#Y711QA+4{C<xOfaK%aeT#d+e4S9cbOhqS107YFUfJVlSg`D$+6$<v`Kv^?Tlbbz-`-hd^fS-)7htl$pmFEzKI|eQGrlQ^BtxXk;Z6G|crsPNB1RF9ss~YCNj=KU9Aa@Uj1EUxrqk~%OG*|K!qUl#YP+-@Xpec{NCkY!BdWQptW@FQq%QnF7*CugII>YbRp7RdjWjQ05CM^)OI3A&m@Fq}){H{xmf|DV-a-dn~|3>i+r{~+-U2AM0bI4COgjcrcJRO;P$+uAfRxnk_62oC-5!E{Vy2V@d#&#ii+QksTt1hkgwA^I&e4C2CfWS+9X#fh@@?m{=gq->61Alfo>yXOE21FysKNu~vk#mIPQWiV00k;?|`fdl7*GYH6JfrX$j*PQI&R@4!Z5Q5lhvPED<hWBhF5@Xg)K(ld1@~=j068?H6f(RQKycT=vELmGrzHNjPrP$Z1-$CfpgqNZ;~h{5=S6v*2D1%BfgF@16Kn<giy90WIrJpNzMhq}q@!r?f$v2DCZ9eNj!B^xR?7nupF#qcHTG}VOYvH{SnZ2VSbg17(!wd!s}lbXk76!=Eet8g<|CpXb7A-i#@uC^OU?ykgkB54)`sH>ttp5i7JVb4h$9EZ&doGL*wt9K;aNjyhyDnf*$Ea8M>r<rFyoj<HivxGuNQ`jIVy=W=2$S$T*b0Ft$;lh2L^T6A-zZ$eP>SObo43P<kDqk$n12A1PbQK5<JLQ0H4fC5e71Li8g&zbcfq@)7)o#{SKS;!m-~7J4T6TbfkTrL-96X+;C9YlSn+*KxpppcHmi6ry+kUWT<O5b`^QwDFGI$ugJH=zNcEtIb$gfS43}X5ymPZ2gyeg0NG=P?HpV~c&F-wzp2p(Wf$UyDrV3MbP8Xg7V5gp5v((f^>ip5uQFd~L84{j4KtnsWZG2$v<bet4kbg|<*G>~<9y2>t1APE#x`;w!?_sMp8t;k(<8J2VILePW5C23QH)Ywo`h4n0xBVCvzzI7Tum{1dTr3NwdXxgrp76z7O;Xf8lS*{c8sY}>YHR?vDZiM5sFN2_`6U6E8X~S_Lwt4vd0mNI<*neudmx2v&V&*J6Qu*6KVt|P{}he1|U)Xz3q+y9B&8s0t;|V<ihA1Ssde;yJ9lwh7yAg4U|C=3ml__c}+CnY`bG8o{AU%74}AoFk46wQW}l~TO|eAx9DwA_heO_1GB4n)tz?)pD%tH4oXI%_NC-0x==Hi*jcwv0Wkb3Ky?1SBas6&E$C<?U3Gnwvuk+krrW2^LXKo7dpNcFk4IlrTH)0*6!OJ-M1@t0Cd0QC#`V~Xuz6Q3@;)`Uo6RUi3EU2OC52Tr+1;fmB}Jd%P48|B5s-Plp>*CX8V>P@@%ko&1VvkDk5C;U>+#2t7W3eK=6Q_p5=Tg_syC6%cH*G0snv<R7QveX#?G<u7Nq1sv^<#80tFPt+vH>^NT59JieMIS>W(kiMR<M^(iDxw>@XKx5Yx-8U!2gr+6JVOxnG3g*_5d=Khr>H>ii~SROs59q*}JN%pq55h`1_J=_)|hV^2ll>OQPn1rN$qhSfBU4dSuI{7@>LQ)&5#eZB2j*(k_tn&~36O@pp)3j_-=840Zyf*@+j&>kM#?X)Vg4n=qx=PF7~zv70z(lutNg>|lS`5=inq!|t+vU_f2mLHzIom-hy>V<JeD-`Go#?k`F-AYL5)bi_YCE(M<f{V6;Cp)dxQnUh^)3k^q#@JgDYZ6>@jp34!{1LdLf<i$y01*Guvy@D%kw$*rMd51X@-yth!4#R3;V6&3o`?~|Z(O}_`)>5z3l|pQ^9n0ES*bbS_hNy@cdG&c#YQDSYp`$OwWtHI2ZSUItxJ-~eHl4wS3&Q}&hT>5HC!63sE<rhFs&}6Xqmd|LUA(F=mot*OrwDs6G=Xz_6_#`4s-0Zvg?DjeyVgWu{l1@_Oz+eOmPA&h<+(X;&NoTdf~zny0q}Xt(dl)WNl-glM*%8vQ8Dsgf>8wpMEmhbTbhA%VM!$Ik4&(V&RD%3TN+-$Gdr0<m6PnHtBU;9Q}FSADhJ7v1Kr<{>~B~Ue_3^{9>jqAFXE$FI~|w$Tviuo+jwRK64ekb_3~0v3(@msUZu@jsHCc6ilF~FR4_Lr%AZ^0z{1I57h6R`)reaV7!t6MPB#*=JH25gUO_c?VlLiA3yl!Q0PB#x2S^T8G-seB@oE}>Uu`)wzx%uK8IoFk!A(xS7$h*8O;V0SB3_5jm2tA_^UB*Txtg|X<y5$)eR*bHAb7T@Dx^zeC_jSOUT+a0DxW;C=_WKwB<g^uA1#ebET`M+~@hl3;OFuSX8dgA<+SV;|ETGDPp}t)@AV>mkR~-Nh2Z9(45}kBqnlV%*;b3YsY5))bxGfBgjRt0YR9a6S1JEbO$zx)*NR`90m--T19Ug)9urx5QwUNA#0K3gVsUL%OQeL%~&RvdZfY|Cshr5n2yH3`jWNlc~u3aem%38^Y%;iod(0lPBXcyI9M1f3ur08`GQX5q8UJ@dmwEzBGR{5!x;-sGSR@7Mh;I=3H6tgCc7Hw`v$2iPBvGh>w`^UyhySfS#OI##YAUipCbxm4~e+PE7R>GM!5yLE{WHB{lp5L>4<nD;0SmrsCH?ELSrfUDODWvOpY;Q059ZaVC~_!5i4lZ_Y;FNfr3FA?D{v-n{uXQ5Nwhe>?z{_DwyJ?;i+COXknW<mRX-<8Au23k<bB&8NHY03eKz@QPE#Pv^=d3eHrZPt(Z&O6AaP9s!Gvi4zd$+F&Tu7dUx7%jpPDX{Sc~gSolo8dR;J?wYeN==tJ5ndZ9-o{}Z;Q$n`m06hiwecPP9LeFQQ>uKb3A-9U>1Tn)lD9YpqHq<W9YIaKiB0m+O}72Jk#lqOsZ54jg+Z>H!_v#ce1jLzJ|O?ICvvkHtz{9s6okF&L}5Y`@cdAX(jSubmTxOKuA-iVGp5kqQvtjz-;Y?V=C0g_77W$OcZ()2hH6Z&?(@f3TjQ=P8>>_C%{Fzi^%QHf+aJyH7ld0^6rUJb~G7J5WIg;D;MSOFkGeAnC#ax-$OwG6wi*ND(7Y$Ih~CE0tWH`L<QaHIWnl{h49S#GE4;6_+y85ucdVMbzu2<_4F*ORu#l-#8;(2~RziVsCM9AsRPZ(<E{_3v_bH-%Pq?c6;w>W!;!F1ID4)WVik2RjDYW^by~PKw+<N$!kZm5nYeSXL_e?m#=G#K@99{xs!G^x1BfZoejR2sDq;`$z_SCP>2A`N$CMrUy_Ce3-#RX)G3W6y2;Lzb!RFblAl`Jq?xtDla7=d3E{X!$TV`-9-q6gx?)<Q~EnVa?)C<kj1PDCt0(PpooDj$h7>CG#wH))PV!EL~huiCEL?jD;icv{v$t;k{kv*UM3f~pa6K1*=3|_1w4@CLM7s%WOUTnbz~HAlsa&Cl`zpwo;sB8#2vVaV&#$5t~@5Hr7s02jWAF0bhJzfKY5)Sk?>=oM89cK$i=oe7F<>K?M51dY!hzN5f?8|qdzwS2$(GNQ6zyOJgpJj_=`Sa0oKUeQ0MAuKRNOYfZEJS)Zi{%6pj_Jw(iN(YwCjkqgm{cv=T~Z;mPY@zF&Me+1`Ep_62cvL8eo_EN)@~{J`qOW#%&f;0pC=UJ85$jDZ14N>~m#0I{e89JEy|Wq(y{e6S~AEXJt)_V@okoQ)~QNXTwlAcFsY`7V+mQc9UpiVVp#1MF^vswyZ{gwz1n0NVh2HH4I{e;E|lOAVD&vSw1vZ0Y_qI;2q21)&Q%Ya*0zQaU>s8XX)3wj~f7V<K=p5CHotN&qH6%OGHAo{GamISl}2>oz?~XRVGJzQ!=DAHy*0DdpIZKi)}6Nr^?^blOfP6(zy}Sy7&j@t>uPOPwA5bGBFwrG;~uFfLm&sm6!NNclKpxyZ8Cu2)YWoOsW3@>mu~e9$w};=9u*7tU8dwpMa7ugpA?U7AYFJto3BHZkmiRqR4UYOE!J-t1g<dB^l;Bu0~ECTq*ol!!N@_7X^mq#;2E>Csd9bf2Fc#*STT($9}3YVwjSJx4B$;)tY?C3#sPBc4+#RTFSZ8<l&zTUt<OV?m)0hszi}dTQIEe{?Va{jXQ=?p|g#!AHTl(Q<|bW=pk4_R>bS8&MHyq7QpG5Ph&q3jekfxqL`6jilmWc~!Q4;zO=Y;c8Mpn}2#Qr|M_(HK0OvkS#QTpipACCdBUyGonmLc)Y+XHuMAmcZ7)$QARqU)Wo<GK7?Q?U$X>jE65bESze(28)zoRcw#Sj_@0kTSm=k;Wd~5cR@w)ZsB&#ZcNS+VB&jxc(wB&cg;^yl6$#49tg}!a3W~+Dl2SL$28e@Ws<m3Tjk0QMt+n@}(LX!Feh!Ak(RWE%M;}NSWxu1a{Xob`*dbccsu2VSHikHl1Or1u<I?d!oK`i<3keB*_}3Uy932^(hy2@`2xr5WdlG4<)gteQG7!X;E}!l%_4Lc7Q}SeY5~rgssLO<K_KUNYyt_1f(%(hq#By<Rkw2fd@$rJT3UXaVE_?w;Rz#_KeSBn8A&`f|z(>JH1I~s?q|t;=M?ZRo0gK77-7E7jMkPhXBSn<bF>!P@-Ug-Ak%hqeHUV5_z}s{Mfj*YjPJ)aOgH4Bm4uo7k8&2$Oq^bz#Ec8{5G%9Udt39phlvU1Ts?}}XNHAHp7LM&xWpUSg1AHMjeTQL=THqXti3!SDA)KYdJ37&p%i>nkYE@N_45Ks4jx3#5GgFh<<2qgU-`KF9-$R_uBffj|#;NW7JMO=np4v7LZ^@fK_M#@U?57K}X76s2h8s@GEv9>kb6k0mT88je%>l`2pzN=ss=jY^0g)A~M7lRm0tg5Iqd))@7?TJk!gw?kiIOZ#bAHH#7pgvv4p4KNfi+csfFZQuuQ9AF6n1LJ_hGWnT44bH^I<&Om{vvP+P7bdM>3!gByOLT=CuR36Lgg43alfC6I1=(ocT}eG+vGw*b&cPjA{f`&R-_$<hboi7m{2R^bzYmA}~wq5}+m*8+;rIJ$6H^1VusT>9bWO={r!?FT+}iV7K;r)pO$G?_4RL7|6y%`EEp8m`u1?L&3<#-3}8I`h}c<!Y5yU+!q-j`RSX5r1N15Wd-pvTxSQt-izko2qkva!gT_LtOc;}5Rf3J1~s7_5lP)%m1tw&enbpnHbs((^EO<<BSvRrSJAO^HpEo&IH=MoR%NXKnA?04<Kgc(B6U1|g;NrTH*?bYokgwlz(w;(M%n{o5;9PgCf-3&8m?L=A%mjfxaU}~_nShC;D#{H>Zh5X3X92b`=(}jWJW!ZYp%f4@L1Q^Ph1`_PEk93Osv<27{8H5wQzzK+LixDrJru2a!JgO%nb&+z}5Iwl3s;itRt-k4)cWXetuxfVf!-`Y@+hh@(v)5PaFkL0<A{^G${>|6YmS^1J-D)C9dFtNE#9zbN3y)?vrzg*yU_4j2<NMVA&MWnYfffy%+w^!g@cl`xi<4?2g|-2?0odtb5hpDFsVEV*WHEAHnE;qK~oyFU&dC1{$8w@B2FkgcYVXwe*Eu&?ID_F<zFo2&h6l_&NK}`sfpg+v1B-hc7;Ew~!0023lc>`LAk`+gmVL(3zj}tx*w{Uyg!|wr!*VCs*rRGxl8KTu81}ae^y~VOZn*b(u%Xq?w33mk;%%@sC|d!q>gVXm^+2JIbckz_z@TzO~TGpOo-IlWRE=rOI#oUipNYdT7iqX*TSY*=)gMJyjg<AS<CQXVX_)q4+50VP{O(T-9S<X=fp5{3|2|p~QTsaUTIR%a**{mE)*jH{sE?aoDTg0>C=&D@wyWrskIheg{3)H_4FOz>3MLF@O69Grpc<Z>AegvQ9>v(ol{knto8r<9BSdq(Yp0Q*eN7LJpseu_8mHB$u?@;s<-}&Abc_xk51`bFIK88=SO)_oI*)i=Z;#<nbyYVQr7!1HUh>Q-nsbKs}JL<lX>2(9vhy+M>6q&hFhyo<<IBViNeaD9y^Fn2v-Q;>vH6@3aA1p-v|~pC#ufr|@!=^iTogLf9%T=N?2eHF;GZDua9;ut%NRLop9ZP@bFyTQ3up9)dnLKS+@iq13J|3Kdk@0FJ9Q_`pF;6D%^_Vb26zLc_Qs*#@ji&~s%k`O*L0Av=Z$!gwMk9iZqCRjxV9qWVgVp;tO-^pWI20uCJpwepW4iV9~z$SAG9A>ZU|B&1J5<Ly)9zBPsZ_D+UnuUNKa(vUprzlK)#NWq~54BKnZ3fHSBwqiQ<l3i95|Cs0^G6LarNTIf}js*ce<9`qI()#Cv5}*a5N)c@U5h`L*EflNeW=UUKwC7@J*((Up=9$$&fJd<lofPs@V$N@7To*<^xF_5NQ~ATCTN<{M)1W{^vrlqDKfjj^k|7Z1LyMy`%lW~INfI(<bFZ1e=NDZ+t=lFTy{B01`XJ__2ZGdTa?MKX6U@HVJMj$Wx|I~SBXGtQIV~JgL(@5Hd@vI8=aZnW3ef+3FZzls$g>c%<G|-92&C`1mtqGZM8E7lH3nx@K!BzzX}od7lv(Jj7de<G68*St&ADWdyTn{d2XB9Vbsgb9r=Pe+rCb1>=)lkqzL)}H!{<MaG261r>j@BF|BPXWF^1IxY?BIli803QaS3FJ8kHX2cg8_9qwvMl@GH_JQuo47RCP+jh@KY8C=!>7i6>$f^+ZlVFa{P>e;Vo>p5LNP&gAggGWG>dcq_6B0izs@DiJ*_VbH0$muqc_8MD58R;B%`&G<KIXObxdlS%M{f<l|;0|i4sL%FF5$r4iK^FMMt=*LRgbucKy@qOgWAQ2<9h;^1YE6ouIP`oPaj00*H4r_$6d1U8nAi~6C@ZTK0oqkQ0l=eSZpxTVi?ZVDaQFO5#itYXWNUjVKAf1NBK`jqVaj8$wEYV%f)tFya9?X9JoATo<*#?g3dF;3bu#$n7&ldm^RJzk$StvsffLzjaub_1{%?d{FRLG8r<V7HW)C~Ao-tr`+C~xN6@+`#@B`V(1*Dz{xMxPfDTIr^0z9(?~aItH83r2p%X`J08=rH_e_DjJWz5_bu1r&82XEO&}ELC6*=1U)3*}u-#Kz*uNjESHGvTvM;`WcT%f*fe$Bnh0v4D-B|{MKdMTURMdHjLNR7HY~E{EandXmXmX4zmSU^i?2_G;8L5Le(IIOg>LSXmgoEP>r{0uj^v+L6K8suY!r+I1+?EErGm@^kVHVWqmRk3`uBMEP3V2L{Kmep|orwBVCP^ctZocBm|L!^8kO@$0Y~Pbr{TvZ8Gm!i{#IF8#yvsJ}SMj1NS?nvck*oYQUtsBcK)SlU&I-E^MG87H<VB00?+$yrQsqKN41U8Q6D5sdI+k+XYW>A{(czi$7(y!U}RJGy7Ug`jx=3$iQY9G5z9Fx0v-Y&oNwSUz9=B&xj_7P9WKWG|YEt`YOOEu)bPwW_hVEa6Od;3OSPiC7Tk@CG|=WTH2lgDD3xT%A!AoGst5zfv2PJCb6Oz&7$7{N9`rKKQ~mAi9&LpJDTd2-M8R}N5IZ^$m(-^TrqWr5b@?-x6Y`90)AWY7nN(aZQoHU7tXI+r$rxNQ;L(RptM4aib+?Uqbnd_=3gpc>++GSo13eNuNdW1pg5v5JzF2hC|k=fSj3Ux5lX%G{c`6>b)oS1u_`;Zs$OG6NA|j<))5rYS<7PivY^srf0(cX^?7h~rS<kaoys&;0uTCY?TKTfsJ83w&Sl9cU`T`mzQ<VK-P<q1=r7NHB_6E%cB219K$fS(Nvj4aE^_w#?N{l?z#of0*wRkMS-^<JYB3!XTFpSd%-XzNVQO>w4B${1K@p7~7PhKF-zyBY@7HjZ7=sEI0g-~E%8#}Q&<Hp7sZpc55Qm|N)?92N&f21#i~Y-ZQKv_DioB^b;YN^N+aYi4iHvFO!wy<PMuM)k8Q6aU5-5XgWd<|wRIc>cmG;rM113%cVgnM!9dJUSWBtjaJ(`93R-=4KVU@6Vh9ljJ^|Hk?nVp{jnZ}Z$lkl!&NhwXtjn;Py`<pchf^zHo8&Mcvsscy(Ub@9R#IC#t@iq5H3IQ+G%L;Aa7xqw7BH+;CP0IxGaKU}V{lrZDbTlFL@@We!^W2(qNukLvk!6wQ6S#*r2m?SDm_hz+jQsQ`jzhirUWxiF<gEmHY`6>RDp@^)MGDg$E7lbyCvX`is;jJI&E_SGacO;L(rod%wBdgL0<^GNb%R(!!F^T>2q)~YcyRi2Y5ia))b1vWb1fmgUB2vVFkpNTn-hPVuwnRzb|1!W`Vg71D&o<YyclNP(iA>aFR`STD=%wI@)!#+DJbg~F{<(%mtq4Xi)IsxO95m%TSC_*K^ytOKFD17g7*ck=Jtz?Mx9M=&`9;b$Pe_`U(lYb^mWwN$q~BF0oz^YEkbO=-}k(insN=m!K3wWzIU-aEk7+|`IQOY%9k9k`qic!?Fj~06Fi!?F+6rxlEs&i;}+0#;3asBRG62Xc!}QBB`?K!_%76(M2tb1VJk|ukAG)<+uB}GDcPtN^PIq-24{ol(fDS?$Npu$Qp_$i9u6r%#XT_JMs)ljk`gsxf<}e?2Y)S0wz!(RQ~Dx+w!rKf{@j7?Ixp2LW-Jm~4(Jzl_@gS*7jIL^-F}lUiG?rb6W>td3qx>@Wp|wYnx_`9#M)?ZQD_EOwlVJhZq8;lMxf0@bW3I+4~cYxsQ>27#4zjmd{@{FT1jp75nk#+;h?<Dc)<JGSUs+bR1zZ+@1gKKo%MHku8F3>&?qUbDNYO<pjaGZ-zxzeT$j;&2q+;^mrgN8TobV0Wn3(1XQeshSl48d(ms0O;1D&ITc5$_YAIO;aWMW7IjB%QOdux2)(Z=Pb-FsXAr97(N`A`opC_l)moX6i0ER?Juxu~OlWM}Hnl^B&*}0W&JOW$3^{J;g2eh3CPC9*Xv0P7WI4mdA6gotFAx9OXlip5O4k`ex#JB=-p-7PI3GQowuFW2|Wl2X701<r?Y4@X>IfMZJG&M7XXBL?zYD*ova4!-IG~Uh4J60UOZ3U?)TbA1Ss_{rSD6Miq9ymA*Q%qso0A!ffOkOu2Xn7Em+5G?;^^Q|!QWc0xdcti1KX9va$><Rx>Lv|KpMmw?d45!}SkLq{Di%2TyLQfj_c_W&M^tb?#S-4Cgq^1xxN0h>$;;8A)`KK3J+gsn^H>Ziws}Q$UboHDBA>iI;+zC*+3IYnb;G1_=zlE;N&%oOtj|_2<<09}e`gjsKO;CL_p@bOBph!*q22YS@Y!>@ylkkr$gA@Ew0px__Tb37{&Sr;J$?{CE;l&L!&WBA*I-`cd*RUFl};9U%&qYTS$Ft@;9k0~^2_m*Cd&CMraTf!?X+N(?wmYeu^24NLXInJAd9$@E{%5|TsN3K%)H)c(~Qb~HSJR^T9E8+4PX>>Rva^c?L?6!FwLo|Y8nHaAvm^`U{XncDubIv5#=&=jn|X?YXZ^ZuB$u;c`1@Rs3sB-;7E|fNhmulRV3p{vJ>x`j7R4_cA4qa#bc}zbv`Z9WrCeN&?GKp#c_xmn8Ua)JInk*-(jNPDZVXxndLb4<bQ#Tki3C$g4xFpohjd^QVmUyC)hG}xBGnY5hjOXMM|qX_5|Lf?!EZf6M~@`06QWdHnJqwb@@%9*IGdBi68(o(-5Xbpd^L}y-efZgz2?*)&RvQx+Q&X%r&`v-9#fM^dKfK;T~p$VM&vAVt;Q}x<1=+4To#vp*Fm!b6B@qsg~2>T7QmZh@3TeoGF(2Hk#rE2N7$Ii;kX}rEQ}?xE2rr-<J*&v9J?73sVm!oZzFrJzIVxLtD(MZi==05<4p|+n1p192SRc{d%n*VoLNDg{z=LSv9xv4<%+<soz^L*?5I=bV`Yo#`Uh5Q!^de9-3e^Pz`_{*>2ypYjN!kV@A#k(rFKoS{`*k%K#o@h#Dk@2%C;ESt)v|zGP6mU&dHLeN&HKra7Xk?{|jy^iS{7*(naqqQ?-GcHb~*Gyl|ovAkm<F?##jJEIP}*BV3!X6Yx$B4eRpIUVa}FDRHKmlt!@On!(A*7UKJ^##(IAeoggW9bF*6QN07h!_PHJ9<Pj*<r6QQ(KV=juW@7Ab)COFpC2II8xNPg?MK8Oi@+kveOJJf@l-GoiRxQR3COKa<zJy0c3<C*glpZ&x|74B)+_xq4Dso7)#&0@|bUl-^(qGR$}g~;$&k_J7KMjfhpa*U2FJuY{Bs?;_@%6fQP#QRnR)8S9_u<I6SHVY#B1r>09}g^%|*`!XDR}w~`=APzDpnt?N-|QzfF2Uc~Tez|Ua8$Gvn*6!GAzu?LbVzJ&{NW<hYm5E~N0Qv{UUCxMTbw3iRmQ3Cn1(H+9VrliOC($EZg@jfBkqyY_u5p*Fh|2XUVybgop95QVZ`d|%y)unf8aG@;75PSW&!yt-1XQ&FMs~uRZ$?X89aA)vTt!KmyndVi#k^47|tfWJI$gOoQM0BX*c|7(gE9?O$tVu>crg~Dqzf>>iT06)aaHB$dczb`@E)=p}xa_p$Gb?I%xZJ};?ZXC|xH^T30r~*+7~;zq04Ui+Wo+x1VJ_~|2<W~+hk0nN>4m5T2u&J1Za?tmP~wmhJc+snY8+ruTYpSu6dHqOOrZe?0<y&i9p5hYAq!*c%H_T#o%&t<JcNi48M@&im=51eK;~4AbGh8S0M+_1HCF*GXUNNWI;#!x-cr22=Decfd3TeQ*Sk@IgSpI%Gipu&Nj;X~X^E{#%UPk#vHnZ8?A^VW9Ys7s(V0z?xbJ-u)pmA%;)`;CPpMcxR}3FYQJ<Kq<HRuZN<|+Z$&05bF>jK8Ch7=D{-cFkVk>C*wX(6*cV;S<a*7Wp$}COMs;RBvc@cWZ;S}AXSr{>M0_0==I4$97E!w#NVJT1aMyMtUz(jdN>`$;L?S<i$Q=`9l_tj{ICqXB&$%pUIBi++A0$rBM`lg0kAdV=(fd0B;x#c3BBxm7$-*e=ove62ZLncZ|n%R=t50h8k+#HHwM8n?^XLEC^Lm0fjr7Ww^(g!udivnReH5tIuG6InB76-pCh!#<BG+LF1{;u*MroFNE+>{^73_1clVH`kD03FSp7a~^OBuTuuWNciCShXyOUh2-9!n&s}JwuoH4Aw($-hlW1>b}2%H$#}sXV9!*%I>;=jUhxDpjd+uz?t0^3x{{c%*h?7#(Wy>gTH#*uD@R8W1g!Ko4UrXENZ)FYuD5E3avohXq!%vL<s60kw}FI&N$%o&kY;)XUg>ui;gFr>&&x7qk-oQKrtwn#YmXy;Ofl0o;JTQ6hFproEw3WJrv<*ICW6_oo4P56YQ4%fusGN(qFkgfk({e$z6TNZj(oyJg8tx<(1?jBeA&wK60&iH%lRZVRj-9sHK6?ZW}UVB+QapOfo(+fxTVZk=?$<A=cIIi%sufWl62FyICzpu@}YOESPape&K(}t(V_uA?RmY6vHU#oBBFs54Ra$_YFhwisNQ!Lcc44C7`f@3!ySaWQ`pgBweW6X{{6`uCFRMkDsZH36{v|!bT9$+5y6Q{D@i+b0^4s5gKJXbDwmFApdkYi>G^?Dvqsntlgj-9{hRoe@+lfa!(4;;au;trln_vbiT-5Gqdf!bO-)l^iGXp$rpFs?&$3MhzJ+8MS(CwtwsqEK8O#oru{u-2D@<k4QQRdW3(;e@i)h4_w1vJ<=!bE%#{ZbNq{(#kB`IW#()0aAEv@jNIEP0hJbg>hKnG>c7Flh>sa}HMwm<#a)N_5;@@Q{#f{#3q^D1Xbd)Q?YS>O`)MA(*H>>!w`RS{>FtXCSC#3#AX>i>x>o++Cvr5#HN+v6U0|RLI*E)nnjA`BelFtj_nI$}?Q&r_Aa{3w(bdHKgJF!veW;iXVb6?9kASWe>N{U%TL)CZ|z=)T&9RDlso4(mxS30)v*Me<yb0Jo@-9eZVSXQ_B13w}QPU&y*{D;>I#D;rZ6}%Vo#>RQ~fL~Q&$9%zZY*GIjQ>>?8a^gO+ff>%A*3Nnw(~N{m_Iuer9%jGzyN&lnMSd54B__WPyYUKbTk!;?F)-xw)BDu!1p8G*kQr<HOM`HGv%0IhpWF7AKx|!`=9)$G*#$6n;usjQ%^%(Ai^ySsbUcYcLzsZt;dw@UT%!aB^Nl>_J=d?d>UKgF1V1Lsw95GJm0Dj0w=?s6OznrLro2do-A(70(?$ise?1@HAh))+NG!h^@Sr}5KP}0Yw7<iQ-1Gt4X<RH@lp%$tmJDXGt^a}mpqnG~mIdIs`>i3v`No&NYt_>mN10IHTF|MkOGt{TSsRS!Q1>%>Rxvh?t*e2mT0K=>=hWv+r<R48SP{=lgk(ezir148M}v(Na8PPUSG>@OO%9tu1SzRtTKH#&cgKK636}E}STi@2jMX6a#_$1zmO?}3OJJdj0LC0g8E^qzr~9FQYH|nFe5EI88j{j+S@!Ky@Y4hWTN&ZYFy*ptg^kmof|dF_*zUzkZ`|}SSQ=4t2;uUK$=eK>ZJG_cnk&z+Hs=W+8-!qz?#3?6z_#^Myw}M=^I?hzB0MeZY23w!5e8c{DY_@gJtrHbxG>(xh;R8vUSEPsI7@Kfs8Pi8!+PVLvmORRQQrgJh};);tyTmeZeoCCdCk|kIhnWs;UV51a7(v;Azbg|B*xf3)Rtj!FO>osIQtNHH&~-Wy1epWFg`PO@Oa$ur|9x|AaEYR!0{1MPY1i2hnw1NlZ^9o#wX&pK)d}o-gbj`8U1tZHQ^Oxd)^gp>>A3=fXyT*326dTGqks+kLF!L-FSNx-nFfaun*gD-G*!q-e&S0OYqUMZTlK{GnpzV6h=F|iXEPyV#GKMCz%l~l>@IN#b2W9kJSnc56XxFzUWz-Ze9-&xY*K9yxB2<z7M1tz0?GKNK&oVLfr>2BZ28bj-mfh=2kkx<!4K>0{sQWHoy}_B&DVj=4A)1hvTeXQ<`lj_OirHrS~lD4^F$bF_$a_EQY1tJdyLpTx#^i5~iXjH}lFyc7n8pT3N=i2R)?8aM{Pd6YW)d`8d3dIRZ~u@6v!H^O9(Ml|oDPR2lX3ogKq<_QvZCGg8VX-&!2{nq4xsSkR&!7{N=@V-@}&u>-dNActrphn)JkuozZ7#RXL?Xfh;ta8%3MP252RUc=0FbvxWtQ<2bqtI-fe_t3T$JwZ9&9<3vAeqRwXcdzNfVuCdxpaA|*_B~5OcNkjxnWJTr)gsJkxf)c;nsP>EKHH5WdzWN|+5js+Q=V`my0sm9#Q!K=3v>LFv<6h*IoYCH?LlfN22)Y1YSNj}nTNOA@@$xHcI)nmnZd64^ifbO%CCHlOi9W369c}A5F>*Iz?U*TOD;8}m;u}72vHdDv^+ejX_4n`1jYiAWPX3b%##}xCXng_p&~qVx>Z(ywrROJr2!oqTLmNS#x*PJfb%ZAr>oN<6Z8e@5ulT27yGG{+cS6x^fyWSGhHL=%uoB(6myF+FPDrj#0Rn!yZ>a#6bmahYz+@aNcjgOeDXziS2r!JMY`_&lGJl}JGIqMR=LUUISD&$J+2##2A{zhY8!Yqx}hj7R6VF!2OT$8%wH|xHd&CX%Q2#xsH4@+r`?S$?M8h0Uxs<DM-b_e)-j+3k%<6QGomPLKKn0#Q_d~|AV%M7)Bdkr9w&AQH4yr@q1&(E5}1S&6WawB4Iu#>as2D2N!&!PaO7jDM{HhK6bm0pmtZK4$rk39_=+3vwL`N7#1Wyd?b1yUXRTl4a(G5)RN_frZAv3BMU%0b&Q8yn=)beRLOetO(y+-<oNN%dR&CL{-x|%3-gV;X-wVfBoQx-5D=VlZ0q11J58!Kv;)b()NPu%9JtxC8*0VdHt(QTVn7DryqJ70*G-hE#DT)$(%w(W`Xy|{%&CVLbILW>ZDrVWr`D+ya8OMiA2_ew0ws8xwYo5X_DYDi^CQFC1z}{M^GnjlIoC@1z!FxECTVuVlp&y63A+=Z8T%|8BBLT_imzZ0yu6u%1(twwj+XRSBhvjPp7h5`?Df!kik^-2gwp46CASs&V2vj3UF#T(UL3R8+B%?4rpx1HM%&}E7C2D?UUN`EWniPYrHF|ih@t)emJKO9<D27<yYukc*r_*R`$hvXO*e*0&4gW>)O5|$ml+_d`jBgyazyjPJ#|_&;ko5vszG4O?hOo7u^B7l*xOuB0)BPJ!hAyQFl?m@N6?2QUeTVj<j3NZb=X<G)Y6&X!0YntNQQPza?Qcn7ic`2sJZD=dyh`Sj`q+K54us3h6fgDYBX`oBi9rM07M=Dekc$Az`3ciqNeBJ~wj4r?+Oy%Pntgn+HKiO@!sCZQ^AYLiKH(1v)N3^=V|9%wZ}*vp=SezbyZ|L6k_d1jmi6m|k0DXLwxQJ%;%+6oi}i<PLD9)G#;Fps+(Kr7cvEhiJ`%@0J>-Ht0=Y=fZZHt~><xZAKgpAPq;8U<hV-w$c;Nb;I;nNSt}2^wNt<XaE{I6w;Ob4-V2lkm|F}W)4{XcaiE7OjIORm@iYeymWk-w6lxYbi{ocZ~tz+V!p9b%Zb;6%}hy*zW&Xu?(+W3%S*h{<_XH}vo#Ser%+|8*-F*I1!gQ#HWE!*w_2QX>|X3w|K&<9{G&uS--81<Aq4L~fYh~Z6x2O1<bZqs~`W8P=rt<9t1SP;V)v_s8$^|m0(-Zb=H&BNb5<~s@-G*0h^8F{6IBpU~}mQH(F+W^kcl6Et5y$p=Wod$F&ntgwWw?nilO=}`*5T|{vKdW&xEmBF0@%0E>&piOe)7I~MZ|xa|Tesg^q5ym=4F!w{ki|CX$OoLd#%!al%t$D>$*KmbTMVsm-Uo>i9U2QJ&B4+3g|P7-&4=>IIp9#LVY%&j{F*Zq@Vk_Do`v(YXpd?}v@O3LTGD12a-HruC^)blqH$p#UnUIeL6xy&wPcN9^%^(0rUOK!RN}y>L`(s2X@hP>@e65aXr>ixZ6_Xkc4O9q_Uo}r6b8wTm_3#iC>t@b@~5_sTKzvCUY1)eadSwoc3vB^I9H1|p~20(Fg0-WOVUW|GeHRuHI&xh0p$-Y)&pEF;O6IKWX#$}^wxj#Sy->J8Y+O@)`5UQaWM;rYS8k<F`+fWK!CJl+Y59)iG5w^7r*%wPZjzo@D=US;JiMLrKO6!+=((|_F#0oz;di-S*mWU*Fj?cBQHlyW||MtsGkk}87$niL>;cVbCL}QOBY9qw}b>uxj@yzY9&w}*2jm__aKGAEC_9tH;-jzU{Me+5N^9S5|6DIBWzl|0DLMEjp2i%yp#=HB8+YlK|)c?WuIEw41p>gb2Ew1iRp&HbR%9eEZ-+~@7fGvr1gy)?NC}<_K&j>K67LXZw%3W)52@z4v;gMpmRkTe8buo!_6qLtH!-yR>D&``MD0U24I|~?(A5ivG-n!e_4#m%c783zN0!%>7*}@;I_?cXjZP-4Cd6zy%rp(BoC_D*Go-~1w0~<_A<py?@0;)EDLNO7dl1)%ya;7XGfLO<m}VfUY!eZsxzlH#C^#{Ni6K_xnM>$q-%uhHGq+$V>x}<XaB5`^BMQviszOcIs_XlR;?O?6psc@0Lb;zt#D_LYyS_g5v3>sGtQKU56I_@Y<NcF?Gw;-BHY5k+Yx3)U5_-flCOT9<4FxXX;i3BVMRDiuTW`hw61kP(k-zv;?0wBIlvaSWCG#~E$OLAzX{)0Y12cx&e5)AEGFjvu>2K(Vw23y?$IVyuW`o4P-};`NP_{N9Y7=+1gnL+Q;#tTg;3~2df&V!evA?VA`kR+Ks~&$7&{ctcawkGo0z+71JY@q&h%%k3kmIo1LfMYh4@@)C%ac5Z)?a791c$^*5b+cNsk@l52NK^S=ooI?<fxC<S7*p+)3a~^X%}yM9fq##b@9)E#5q1Ub4(1B}kwK^Y_w(cGjHx_^}`nSe!R2>Ta4jpZK17e-CWo{8gtCKh#I%lsAC;1ZG2a?fzQ7Z-cfk5J;JrH}JyEg>XbIFm*6G?jAr&O@u~Btg_RP^ku+X2!B!s!szr0iHm2AYl2Sb%4q(5Xz|VjkFfa8_R@>BQiB^(hr$mKVEe*t5fnsPM!Hgg4yacwMPD2^H~LTj$b*@8rS5UG!fXF{04Op6xpyge@1^(*_i4%g_F2<Ll9#LJED5u-u6~)?9TDiz?vR4uz}nZRG~RnaGr?zdgy76`vReWl`JuxDzF!4Abo9)jod1aRs8fO|Kd7BIcnP=+iU<D^CswHMSo0%%);vF4S!wn!S>+9IRPMWjJDvX<130SLsPFiC3|u4)nOpzqcw)15BvT^LEbv6E5G-s7?Yr~Q=}H@bG#^Y#dL#PkgBBtMyJt=*KRN|MZ{K%D*+;e5Uhw)16RLr6eY?#L|E1v3dJ9FAS%i6Rv1V$YbigjubKRafYwErSAi~<sj0cPf*xxFZjvFv1>j4E!c2W3uNLk51c%Znk9C^P&hRSzwF!?V<mia!J5<yEFx{9|OoZ$NmsNXm{8fXf6!NRre)|Sr36C#6<P?=7gfTOGipyqW}#~^r`@XM+Dm?mzrb14YG%7jkk^Y8;tZmA6nV3fQyO?w<7fS&`xcy-ePSgYpd{C`pssQ-ZviFKsY{UM~ti9z0Ni0KMrtA~K<5?v+yBVlKgRei`B9j{8{h=0)DyazpW2i2Vj5BPu#qBEGj-V~YQe>=^^4o_(RqVn0+kUfMnF+dV17RI}i{6iF%99a<ZM^{CH7x;S`p(2T<j^>7G!Lu6^W+YnmP%eivCdZvE0sAI8UWHxkA2VS&5VsC&X$Z4nkY+QGU*-m~nM+GsX0~gWMftnFN92@O8?|+jkd`8aeu9p#s8eT`GY4JF2_IKmM{y3+M`AQxLZVov+Gp7^5&p7L%3$UXWwQL`K);guw=CzUl?OSh(P<gwB_4|+B3CiJ=OyZ$f!{Vl3dj$9<^t!TM!G}_2JCILx1TPulIk@wi>s^FPFc!dKDnm!89Mh?J;;oSiT-@|q0Ov+vq~sW=nPidHP$hMxO^s_(7GP)CM1!QLbn|Vs823?8iEzF08MW}MQxp98&p)3;SEJ=sVLjS8ulfa!P{~Y%!5#YoR=XE;w#j3V6w6_zHE(&bOx2*gu)}Ni}WkRw0OTw$7dKRihF5<!`kBQ4IVG14Th@%s&Z_7s#usq`ihw`M0obCWrGJT?V?y8Kx)L4&M%SDskXsEV-r=y2{U&Eee)px;pYBp^iOY;qH62<9BmMl{hTr<6lCpkzMt-QuFV=vWOVt&f|j?X8z?DB!q`Mxt$&{q2lT=2=EM+0Ta7>3!>O+3;+fq)cvP@Aj8RmFOJ_GF%@6p7a-NDrC>u==xX#X?RV9oH;y{43l>4q1c05}|M+Kz!<1fh_A5SqZ?khAPR&q#93TVj%Jc!zW&A)A%1cb{${PHY595aGaQR>Sw$9DKHh)Q$<vDBb?D7*<H%2Hrzey7q#+#bfR8$7>I*^Ag<&6xQ3=%LnH@Bx7*SUVkUe0P4#zYi$;vv{{q`ff}b{KpMJ0M+oVq3+1;IU3n^?ty&b1wcW{B7(0h&ruhMrPBG^>WqwXoYKjF#Rt;Sq2&66TMt8G;b*g!f$%Akgc@1g@5EnO^3UO)LmX?2sB4N<2v15bI-So&2A2|J!)0Mqp;bRo-Wy7hEKfk{M=K=}s^;+#Tw(V>W$;{ua#|45&wm2KF5i0~hMCmzl{(Y+y2586Qx4D$iLlae0IL|ZNr;y?++<GA_t4TMSh-#~G$2&3`U9b+A=xK(>oEkMIGXU1^atKMr{%@;0<hE1tN3V*!?|+g>?9JP`(q(nm^9i#CHkg<Q4B?wnkMa(hQdMG4M+<d!fV1AcMel|ayG9}wD4@!(Z0)V+;hO}6Q51hNyxRPB|4Lv8<%xwvwXbS&4%mQW*&DjSh3K_H0r@wN86S;Q8&Xts&ao~Z6k3e_geIR*Zn|+6f>KD4p^X$C&eYIcbo6kar)py1WwS}W=k2@pZJ&sX)w+6*qtD#KTlHSX`d?%3bVPrc#GUr_m|x71S9`<@jcv4saAM_IEw0)%~W6=MJBhdXOPV!wIF=be?L~ezocPmC5*J#-9M##29KlN(m#ch+a5HSX$lo2ntgahd||)<jVA*(0E|-{*13Z9^Ai9e&IKo8%tpBCF(VF*W+k(6E*W6qra<PhL@z-&*eK|-)+V-LKvXRrw`1<VbeD?WR&Rjaq{%ilB}OIWSB@Xae(ajvd>w6NGMIUXT14GD<N*+qfR{Gfs@E(Ka23*ZKm%JI?A?-j`f?rk%UWW|4}VuwsB`Oa4Uw<Jaf)4@Z0vqlPWf{amHnc{D#ivUgaZuJ%%!`KSk55J-m^eSe4X&qgFrcZF#VMGpvDlk09Gm*>`Wn_lgkqV|0;fo)kae@$J#RzrObUb@cxen79@F9Ac@gl6GZMHc&1u^ISBu@pPfMQlWV@y(cCyxW<eG_1qwQ&VuBYtopwW)A`ijIB$xb*oUaOi-0u0%mHm8NX)7wqxnNR|MuXY&dG!^VA0sRj;ne*IF2BOK4z%vgZZZdx6a&FRztYbPgIBK+0@^=IJPZ!+5QnoQOhjlGD@bd32@wHYo4N&sY0UO@u*%C5Hi=?*jBX_nijrDlnVXfadTe%mq|UT$vGvC8b*P4U-<n1ntZBp)Q_Z$Ohc*7)Qbly=;B7&km{^AyNaQ({Q5A|QnI&r}Gm=nKw}mg>eNp~n){}d~Nl@yo>waZ@c_xdr6LGWau}!@L;%I>{ZPH}jVOyDK^Vdp75%HFZeSnE#Z$MaIgU#91?eo&$n{fP3=y&3}VZBh`g79s62~Sk+`|!j%sSws_S?9d)#2#E*o(MM%n<tXK#-9l8kmOS<e0`&vC_+A8`~3xUXG3ujBHwq%Cg5Y(uIt$2E_|JUCqG0OWB>CP5ym<JSKR}`Xj6Uk{ezJ=AcPUQVh@6Vv@E?4@}k5|2>=W#+Rczh7^$J6J)lOi%%IT5ykat)d_8`|DCPTz@tfHQQ~x8JiflClYJJ2Q$PbBKG9EFuzaz$Z^aUdZPLRP^y7|)(VphiWq*?YAqt^+$#Wa=LPY-i28q_Hi$a$qB)aGLQLM7Bw#F~YaeWTwIcctE7QzMMM?;niIx5WaVhyuNjSVL@K7{!DOm!7`O!kp5F(-3sna90?w6>L=(7RD{XWr$Dq)+3Oyq$3dLzc5^;(TyFAR*wG_98N>WvASB?UY?7i1Ch_L66$?E*O~|2)jaMc%;qBuKv3;dsCqmKno2jcwISLdziiWZbk_Gl2Mu$b954+sDnn&68hG|mcEg{)pxex_?J^}r({4QCt7soVJx<hJDrYLIcc+?iP3Dg!d|P($7d7BgT-IB!>OX#FX|Gh)vM_K{f=f)o7B8N!R$QT-hi_58Cakz?D?r4^T@@-ZGG{0>?^F)=BX?IO##(U|R3+6^fE8`Yvu1D=HVET;7n^o#jUB)W^D)M{b6Tt_i3-EyXKgO#aJq8tpzmLhGnzhXFUV+{Qq%jbcaN#;q4tah;Idu#PqQTH-i#dPiNx(235-x3mmHW)0i{8n{!e<z;88jANnKk;*TJ4lROk(JLN_uVL|g#EN+ld%+W|28vc)K$1n$`NW+=jVPuezZ@n_mPT7o4QS7}?(yGrpLaFF3&7>bcnQ9(6~f=vHQXOxI11o6)PFWK*WKmU_`iUcvB2fcHt2zCllgq9cpCn!Ef!TvhvTmJof_nBUSA?Rm|9ld)%2l$nJ?r+gT%^v{%{*|?GXMYOz2!&|3l?DooXNzPPh-m2F<2Vk4MZ7b9Z8brSiLfOKa`C8&2M16NAHDE}E*sorh+^(u;mg<U(y=|GuZcLloA9fb!$4WO!G%;Ev%<pv+DXlJFZ?p$2*k^+Y&F8U<>omRkG;J8!EsR;pSUZFg2W3P;KPxiG*ji<Edk_=T>v@Lw1|1Z&?co9q61x7_4bPXVot4m1`W&2v}x{!GWlaIrzYi$4_NQTAUuM;R(G3AW)D+J@whu76yIk;J-wMY!l+8|Hmv*}Y+kI&@V`4DM)i4O-4r5ETTN(U?)Ld#RY-%-zfJ5cGNZ|1jbd0@!K7<JuV^MUgQPq;OUk3LkywBK>r#;8vOAM>#B=B~xFEWxGz>fwz(UI?T4uBDEuM1}shHD-;+Z;5zV-BdS>O<nGtQh4-}4@KNEl7@cM^EIhHf+?)~XF_#^e)TaShYggcHQ(xBGF{|1p^iinkG^r}|mRpo-SxBfZsf15eY<$)QT>j(8N;BqQ4$(llr#hSH$1{U0$YjBX}{wXym5^x<#_ZBF~y?dFvbQ)zO31{eBO3S&XHVh;N7Jm|^$P!ELO>Y4C%X-Wam-nG7VM6Utx#P)qTLaX<1-1@cR$0LV&zfHp!P9eGx3VBK<th5K}-0{^i9y32FY=L{Wxidl&Jjqu0AlQA4J?|;q_Wf;+t#>*^nbL+*nR{Lql$Wap&R)6?HC&j=02F8OSPE0a_?!~5Sf`2hz&S_3H{R*4NjsFdu+XUONr*q^vXs)cdK4drk*-m{e~u4azo$MjOJWncIPu&<_BKNmkW7)0LBfSCTg}HEDkzh|^m1H=s26dZS6<ezPU!$$z>*_Iv0>Y4ZqPM}eSt(YkkE4<O)|{OPH^x^7By_+0&Qhr+l@!gbiL38dzwH>!Xu(Y#_VLrfaT&e?{7X(fEb0MTY>|LcJrnO7X2=8FpX2<PGLiFa}#%qR_N`lo5F(rvPQ=@H55={5_oqRD-rgQh0<r_b@fNSG!scm-d$MnlWgh_H4l?Sy3X0^HvNrk9@z7>a0s+9yR@^g6AcHOFBp(qx4Bo*SGrnk2%7a(tm$PY2!PtUu@Eb(usF(t9CZ0<qNTjh*=^k*ngV%x2Xf+BXfoJ0tcY*PUVq3^w^~Xe2P&N{YEBAm1b;2;nlhM;MB4sH5V{AkC9en<J}H3y5WXMkJOFn<C*H+1q3x+&?K+ge1ht`_CS_tr{F&H^;PS##CR^|d(Yei1I&psbP>jEwj+Se)Sc1FiH8B0KrS9taA+gx1tEk>?wRYPj;?q3wbB6V0E@D%TO@gl`z_3v_f`<Sv2Qi@VCbmprRp10RPqQH%(YSK}V>=br8E6LrmR8I%OcfI_;KIyje`(}~mT(^87Z^j^#Ncl>N{G<apsQR-)DZH9=3!VhanNwk@7)DylG%=cKoO0@bcA@_ke!-b^}k#WGVGu=7s?X@NCNfBNh`i^fp}}{*fvRhQfl#7j?s5s)VpJn@6n{s&_#<oD19SHVWZO7wnKu^bum3o8-1s)^39RQ1R#1!-Ruq-SILdMHP5wU6$v|wk(s$8rPOb-XkBD0?q;wTCACu0P-_|#4PyG1+4aqUA)HVebh0hw-A+W=5*t&W77*-ww2hCbLxFlMI93a8&Ixg|DowqHgr{#V+`W=srQBdi2;<!C%qY}h;CS);n1tY=C`#zPk-36TZ3K(OpNk~JLyAOIf3#nt#IPUZ$*?=Iwdq&8wGbIPAabHsf>jK!Va_#G6lf4MqI@a`_auF}yO4<^fQR0M3B>^;X*e{2#DtSx;)m%3>A71dxF7~_wnB5cI8MGA$|Cy0AhjkrP>B)`Bw|5aN-e(0>0tBTJ#|~m*O@KJFW7V>ou>`RV-$Pm3^$hrS^$4D05m!o?sOfzxuIVgYNP|Uu>rvF@Jm)*Gv!Bobvamc1y6`~-iZ#eO^Ftei+rJK-Ue~eFdd@Qs0$QM%2Iu@Z}pR6fph<KY^?3f!SzezvmcUlCn%GR?#BG-wEpv^vZ=W(6rg+J;3DETxQN^UMs!Ez#PJlxzv4?tllH*+!D=^1H)VQ05ik<c!TCrqh)^?cPNuH}BW=o?XJmkE(zk6}I*v4GYi%=@=?*e}{rmz{53|6iCG~;s^U`V_R8)I*7g^R13!c^PygR}OysnOq9oy9z<@U)7h-0)3dkx_MrNn$cYQ=Il@M_Qy=Dt!FpzC?wyBIypqdiO<cOj;cEL+iRJ=^v^&yeTVhBY77)^(T3YPeCjPg<$$kN5a&dNv2uN*U+ga`8C5uOj@x_TYal17BK0sG`i8Q$^RkLSso{D(a4ch`L*lWW?6LTz8S7@HC8+K8;(Gle*mzl|dKOIh9`j6!jtls}b2;W8@mq#9sltE47CtWA9B34FA?j570qPzs@KXfHkLM!7~3k5CcO;JX!nq(eV@ic^H<z)O3=Yh4+1F^Otb<t670TzVRvDBX{@X7NyFVxoS^_AdZ^^S%93mXd?wzn6oOwn@&x1>JX5k7>;&$IfU?5!JAK5(xS25BIJ_=D{2)6AjPSI&iYf8>O2BvodzuNC+M7%cpxU_i%dq=k2QoE79}BJ43Rh?E@Ek6C?w(S;ns5aQ$mkH-DIF`%*P~ez`SVCN^ZDXTN<R5TgzA5zx%OBY&0-bONAlqXpOV}{D~gjw=`O9_BrtBh;kin+ZeLC!G_6O55hTWcx|D2{5WT3&H_k;sBO~#bKd-+yiwk-Ghm?Jv{%}Ok5FS2C*~;MC=H+=Y`G<A_6%5KyS!*PiWRGI1rkzQkWw7^CFY)thd4GwK~Mt|S^lgwOg!H{Y*WV=83qLS8HEhr!olR+wA1Y>&W|?ca&6}SchvIaqey!N;=-^jjbSMD5@iyLPB-mbq6|mMewbo7^Di#QL}ivdjL@#nw?YKd9zFD2XK;wHE2ZeF#Le7f7Os-B{TUSodI$Vm!{f@}9m6r#>ng``v`#U?Xe^}9PN%II8`vdmNn9|z0KE&fL19#$z}UMbm4EJ$_XIG`f&K8e`GFq{w!j%u#o5WK?Q*znjThLkkcEeo@zj1GUCo;fkW`aH^wA(aFb2<^60MmQ26NG|P(U@)SNq2@l~uno$YK<|l0?-*2d{i5gQzgDWUz3d77{(>T)F}*QQ%<Ro?CO<yBb)Vc##*2ILU6!J0dcu)ktDYbi{ZrnQ9LFf*wGyhnj0x$p;MH8x7_LAYG1)V9;ja014R<&5f@s&m*C(W?rZMjWL@~8cYfr)d-RpV4Eru9P+f&$P6+R5x8+z^=6casgIQ*ZV_gQ<WrTe!yH1({GQDe%YPb?MN2QIDx7rTp)LuGU+FzK?{E7|I<a^FaSWS;XkEHpMzFC88_W+9S6!E84V$OHnzx;J$<z6UKUv7!V!Wa3%trrDAXW^zs&E(<igKHKwj0Hcu8nGirJ)HM5V_t#$`*$?DI#~M^GpmDPDF=4G*)sL`d7#;r$O#iyL)<40`Rvv_IklStpe<3QIl`x|80abX#VQfeI|kG)&TODL+(o{2tK~+=Z6Cr%0_fZjd^a>|4rc9&?r#G!uU*%Iwrw)GxjJn=eDE<L7!SmSC&Kv*ceC^sS;%1Rjo@`Ghyve<GvwV;iQ?s&9qcJ;}w_=g?qeLMlyy6?uh%_ytVt3E&!qk8yldj1HXRzANz1Jyu6lDrX*X+Bn`hS=u)rY0lUbz(1Q8T*w-!FI?bk>yxQ-lnJyzn!B$bq(gH*RK*#}_EJMMV9!tQkrFZlEUe}rXe${O1nwgOwjqGuoQQsV(e*(Puh%Z~!y&;NF3W6fM(q=X7XP_LmLMcP<$Ub39%b^Lr6TV~*7_7LNN_Ri+cacw~|L@s1mPmtn<0Fo>Mas5f=mCCfs+npS7~N=MFcalGy8=qiyM02ElTU413`#HZYNwG_;P3exmVGXusG8;eh@3XxGdW1Aatr=;R19iL`zNHcvjAh^s$wvu$s;NyDv}QP)@i~XHs0fruX_v$@AU{1{ohAt@z!YWA~u^4?EE}Wsd;0N?YHXdsHLm7tib2C(s&@L!<54<`;4P@f`lUVp^AuCX#rK2;-JxNU?6g3WlVC-Alt3xX9_&^<#lHP*^>-DS2cB-22FhnNvwtAx?=6roEtvZ{1Xuhe$mx>Vn$G`X!1vWS&hgVZ~+b)06-+2Kg^d(ws@NaXvmqXTw}w@&Z11A$p<l8dG(R-B6`MRFw<8Ng{NjnsH`MJc&avq45YWAr#S;ctD%y6cn|(n7LO5{gck{W1qeaZ33Yru0xoj4Td)%v9sZv)TbOnoyJpiVff@}RPpa6wbpem@N`EUkvCSvLTXY3AB?GA#-nfG>$pv<$!}iVmDi2`*vJkj_lU18R2yMQz`-3jS@bc@_i5F6uqYjASN*iH)gAjxkFfTbA0+;<An)xm?u240ve*Y=>jWGy^kXqZAb?&HXqeo3N6(<N8PUTv)Rrxa7og%7R)z1WN656nGr#X*z;_4BV?u;RB&%*G;_gF<U1=0O1sEn6IZqTm%BP;Iqu0}lj6qV1?jZB*wam)~|Q%HTNWurm^#ER~Q-gVA%kl@9*IQ+}pac|TQ#BgWmhHM!rs_jG{BG#?OWEIFe1~$4xJ4_F^tX2wHp2Cg_n@{f?KK!7g5SD}UZ$)4t$uuuz7L%rRP038w({%?_AB(-6$P0Q*{F^`!BlTkfMRh`H&%sEirTI<${a0eHE^$w97uyD%`f4r>+t;sb`D=rZ$<_kaofh^>HaQeFW{^-H8j6SK5B<5a^R`2Tiaz9^Lk)gY>Ev8zn&BHH=#N+%8`X9~dJ=}9&-xI^CBYa94m^`!hs?y4-Xmo(3ust3-<9jbF}74nz3Q7IwkLI`<8rpgI&T$&V)2dEiG}?FSNB-`@rcq`jxG4-qSQF!MsWZ&Zm#;b-OH@FhH8zhY~iL?u`2pQpA%GD!kz^1Zwcf%vx?;`+$#bbNO(w2Yl5{VKmV8y;c+=?)W&WOEe!$z%#4($!#dWy&DGh9PDK}aOBEAGMTW)lrVR#&0rT8rW4WjuntUiIXKU3ad_k+dcW~dfU{4-3LjAc2!3z9vALlfcQEHA}wx}#hM6H~bIx@ck?q6AcvbIu56>@qz_pnrM4Qcv^?G)jI?tv`|AKML^T|6F<zv7BEO*L0!wf8L~{cVr%_Y6RH5?kxpognM#c$qnC-3qqBujHg|bmJS{n`$w(7<riwE%Gx{Pfy%~JudeZukee}w=MN1nU5<67A>|2l@fzm)UAwK$O_2P!V_I9SN9j6Y{8}NW#3M$d(rPTV+2F4_KFh~#t0Ye4S~q0a1>G-D{UM^36kKx4#l<Nm{6Yt)$JNT?-*1EAq--Hg)203wa`J#uZQ$lGPxSjfw-t(l=0DFU!8=-3zTNKic2a;DkL}dFv>4aPD$5dE(<!35RWnT`0_tA3Eecst8O6stR!Z&yo{#}YYUVEpjT;|(S7(<><bdSPL}Y=5y^wHunQ*Ma+?Pszen&6izg%^h1P69)fx%`HuB_NK9T1!>g7F?N)?#T^5|)8Eu1^;oHjmd)RI*TlXyzca%X7C&YmY`5@@R*-IfRg^e+Gw7c~>0so3q$3J@}GuG}e;1cX}^i~%tKF90n7RrO9W5F8RH0C<9d?1)4xnVntRmZykw7zGSMvkVyq@m5reoY6R(DvTu3JH^<X0)_bTG9q!{;V%#IYDLd)u7rfMTxnN(=8~aXPohFP9fST0>6~!AfB2ycRq4nBLLbu5L_>;qGB{%wBiH^u9?QaEG;%!G50jP9Tz!cXsdm^=a($CEHHtxOLxt6fMZMq+4cc6~q<<?@_3n@+m~bY)5fU+Ran*}^4k|<)424>`VpQbPSOkJ2s50fyCZ*-#Km=iMm}H4oG9n^!dUB9RPE#BL1%wbq2oewh5f}j>iin7ah={S~*%2r_gTW8R!1J>TJZxa;VrDANZ6V&8Ua;^fY~ky(k74^oX=zu;;O4=QvQMG5VkGoi5W@@z3wQSK)#fQ(o_gI~j2S_(0$z24vQ;1<)jqH#IaYD4Xbhj2$7*n?P{{~jJA}5ktLjhq@i%{OhNEiN><9<}(c>XK!xcBBp@hy4dy}t8Amw;+?Mw@WJb{FU*Ir0HPCJ2}-XuvR;7^6ixNaMhzQG*f%C4uUSl^evjZuHu8W>l@iesos_@7-V00goF5?lv!xu)ouWV>5nT9=jg43upW!kETFK#Ee4sMEpbq@ow@WxaIDX`d?VWDhBlvv&TIX5!qgaW&$b=e2w(;4hl31wYo3?;@J`Pp#B}Qat+-<~i6mAr8Kuzwe7$;GT$%Q?R#5Dn)VCibz9qFzi*@C5jlYL-a)Lz!gH`=`e^N9;c?>euEb?JylSjAy}zo%1!YX;N&+SMZw0qmY(dCf``@^XT;eNJO<a*Bv;MD#l(`N;ao7aJjP+#$XL2vkc<Kmyn1C=pm>A%ReJV{O0ce7f1ABorLV*+Pv0E4{_Z4WM6?~H{NI-ry^0=I2F@%c=f!2sRX?yCow4H(E{H_nMjqS~T@3acwSki2C2XV_`lHmbUMa<a!hjk>fP~cfstEDur%igEAScZUiDX7XdO5Ca8vVx6uwl=(75PiX2RiDa2qLhIK@}MG4lmg{@?8T7S&dIQi=F&mLa(L_yrVf-<DGOTgslcg2q3^7nk+tT$ev4A5Z6tsUZf2XtY^-8YwooFCIUl=sws(ed&r2MvfQ!62x^Vw`3nZ}xa<i`PHL~KFuJH#Jba6&;6(r;h;$B%Kn_k`q4Pnfa$2{Oajg=Mj_=u?I4gjk`(%m)QIXL;M7ri<OBj+{9s>9teF#RGvZ7G{8WutYz9<b7$Dc70Q&HOm;7$^w{Y<@a#UK`@!hFiDwV%%HX+^!Ta8M{ZQh8$^?Jfcqf1!b6>}{D<(6H&;vV*HdrWon<w~V9&6F}4d<|>}hV_9>!^@gazIwa2|C+icCmyH-<V9y!zR4ttD<%S8m$4PoJQi5-RzBrjNZr6<HhaN!S(Sx`zOTov~(s7Uvx3V~uY6Ur#+7ls%qV3QxK+vraaEpx;Ct}Q_uKw0Wj)a&cO`;&Y-npHaw~B^Wi<`CXFE1B1XB1D^LhKw4E5Xhz3?`ihs|fG$c{mDYhl$&U=74^XZa&coRPWLat>XfUZrEw;?T2tx2?@`=i~HytkGaogm{Fpk|6TH_i;J09Lp7Khu=>cMd-c&tocj`>H`5_RRFy+>416a0XP1gE5Xhj2xYie!nL&!Y6NFl1#c5|W2pPi6A_)AG`a4f^@oJhfd~qUG%NkuQ;aqNQz@72kL0~{{^$awp=n$-Un?WA4MB}V_SQo8j^GtSemV{7-3~<x!z){T*HNyj<xK&bf9bNoDP`0dKF3Q|V&tzhml*uzW0|Q2Zh`1eIM6<v!QjSUnv8h7C`tR8#Pz5`jCYRJ6d5WO&q$5~kZX*iwsLN(-GbA`>_<(_$jLj$$f{<WR)KZ=#C1ejnTmN;`TB^brv=rOZ%PO9(3^JSkp?$_K=axeXhKls{pvBnYkkzo4XFru6eSz12X|{8dnB!bgg_i&j6x#qC0X?z+hChiNP)(9HPzj(j|9_W2MyDZKmt47NX9-$YV#O?5Yk&ZE0CWIFp3VXRG)rMs^$X@37%((YMogo+%2k>B?uusIRa8mX#LOwEQrrr+kfLN^_Ibs{)+zoMR&>+#CzgrfqKau1CezsO^^q&Zir#>TF+&}$a9Hq-)xqN#o1@z4-kCERxi&jkbnE<nRq35%YFY$wMCENsaizYVTL;bc#zX{G?2+%*A$q1_>=EPR*dfu-l*``W+}Uer_BVb}uDeY~anLdr`W%^_nV?X%DfWEBhca00aQNYuo_y-EENE_Is5h)(B>CFv4VpzeItE>MMV5};nP^3x>2PF@e}y+C9P+efrFWZ3o2I1jZe@kZ)B7!dyalJQP8VujL@{$}_c2p3Q=D$!jESc^+V$)*o;vFJnf6>hi{rJd>$kgAMoDCb>{YD2MUqjnk@xzWu_Bu#*?L|lEAn(iICZb^WUN1}oN|U#3FEPDnEoRwL!5^7Mv3?$nLi^}>&%LI5u%Epqg5wm+YAvLC=3Y_7#s=#0~C08v{;DnU|}JE0FVJ;Bp@IU9xS+9kp}|<0fq$}pkSeZ0R#pP6f!M3hZ6)bQ+4z?n*Ufu90LYpXz=K<To%71)K`t7UEKFoB`j`wA&O9-UWPu^b5sppi9wrAWD1ks#V(T;;nZj{MIRQVL5zOlqNJ}XRt+J&$<MNycC3^tEi!aB@|XpPi>M@)PFn*42>>&~01OJB3Zt>0V6un}GN%W`;71e>mjsT3mBJ%Yzzhfq0Rcb&KmcHf2;>+Npa98%4i5o7m-qi!q*?ptt=O5KkXFMinReTPWsp1g+Ci$jl*JJ4$Vq^N`|l=1j@$9KN3gpT3bdbVx?B=MTK#%VXOHqNC7NoO;U=U_M;*tDOmcyL%SJEMP`{0x`S2Z*E0imK$U(E&AvitaB|I2eC3gFIog3@AeOb9e18-m6uwo2hwtl9m=yM$B7kAE2q2hVE8U0f~Lxtf0XfNlrDkN(q#fk&`S*um47NLxS%RyTUuE2mE5f@A6A!=G%`j&qqadJ*yCpje{uga6s!P@5Cxj)pQ@Y1gBk$Tlbm-?s9Qo{4jxfg=+qI$BO*I1#2+r129A<WBnO=7^DpRSe>#J!AmCMRV~pqC=%^=TSEJGOTUTTM;*n>I%V6K{fwpdUDa^R)Ia{?)?lH0M9XF5sQlJ)agSBuOu;qv(XswOvDKw_x7UvlFmb4!mT@^f@$}=xCV5ia9kM@nX2i<9S`wFd|OV#pg%LEU3NY9^g(LZK{Yg4(Gf>Ny`T<vxNX|jFw8}1o+*LgJ@6{KB%nd<8jSM4^hr0y258)Ev#0<ULJoyPxi<XtXC@<3?OM4U#0(+slCImlywA@S_0SY@=QEn`ti06IG5i53TOYfgC~{c(pz9VNd}aeq4p~DL9I7HgKm6*pz@p?{+B;E@Eg*WM80rEWIU%UI+;D4E!AsCqerFtLqn85Ie4O1THT@@yq83Y{ET=DgETmx23HQcits@04D{7HSV6Bfg?AR$PBYVi^202FBHC=x9;V8_@Aq4p(-U;km!yha<LnkC5{}SEPtPfD<4LF+VYV`X95@?AG<}25ekjbucw$OyuE&H0L#}+!(zH5$FHYb!yTasWk|1B;jMtA{rMGMn9VSplKw2I8ft0NuCv1S`sGsoQc#xD==Veb76C$axF~8Y|+jBxcC>YOAN0H5zGT1F5gWjxL{HhifY|M)^mywb%k3rsyK+WgU$uEZ<R08ajByYT>m!;j0@ur3-n7p7U{eC)2^2nwK;IkR9y4z-1(Q3xN&*bP$1`i6#*r`O2EosmQEl~E=XiO$i9mW7T%I;gzY&`U#S6TBIzB@~+65$C6Q^M4+Cf)l7QP5^OidNXh<_?AgZzCte_U+&nbYSm}3wu7T4*hU$K3AM0r%mp~Eco+zG!<~Z0<sK9C{t#t>3Yp&*$kbPm#X^7ccyhS)L>%JKG84#XyU0#uh=zPaviIJIdavgued7^k&aU+WTh|&3;PtM!!hOL36rK569Ak?zWr3V)eXpi4zShZ+>k-ZC6$2P?u;Q;wUazxrslhI<;pUNol^i}a1)4u^>R5{D+7j<AXVwa>Nc7=Yt;#FxDkqwWt=6jQ=T&#?cQnq9uD4>G2#u0wjZZRL41*HPj<T%)(|_gX~xRbfR<-P@?4?J0IR)LHpGFZ5y@DscSf>qOR6mp+}Qo-(mN*}O&*aGy6rz&g^0XTgA`+*Us+=Q3UPO1j87|1*d@g4fs9vdULn!6x063f;1^j=k6V4*W3YOZCAI*;4S>Q6eW0()y5^sdz!qiI;19vkZ&D_62qPXz#F>=#89M!MXu{IDb5I9|V~$VN-lSe-U{M5cXKB0ek#{2C6JqErgej84m{_81FHHO_|1}U#euT}8CNw^h_9igm_*MPg3_F6ZK6qF)63*0ozdx#6)MtP-Dt~RsWzFyHkBajnAQI{z=^727uWDnUyWo{aM3ZXNZW}A}j0!wKejfS<An46-qv2Cvj7GGG66az$g2$^1lIahKB82NfY5}OO45^85ru5oGqPXHk352v+#?9m`H!_%a>|YEhZ%`X#KSB^<#a)*JL<9WFo!6TlCn8H;+8@0Nsz?$;=@4@+?J%IM)PT{W4akuDno+c3_la#KVW9N|tGYJT#j)uV0P((pkojPpESr9(^o-hV3E3#;u%L%*0;XAZX1JE-rQw@<`dEA^{`G;q{!DZ*4UF#?lckt_K@Rfby$pI^K-Q>aW`HRog{$w=uat<9>Nlcx1(2b#9lAI<tnP_t#KC5LZ45ENtA?Zsbrn>9rQLaG+vO@0$5OXYoZGdiTF1d10Ip*t{2SWfq~gz&=dqt$yY`6pGdBV|UC}n)fv2G3l`YkJ>hrlk4l+Sv1<7FyMOuQ~MaEgC=Z1OjDNa`Ym%&16(udt-Tyh2*h{Ptc#Q)IJhc;K}mZ)8%JI+xpzV~<mTeSqv@dZb6_Tj<Lj<3>?%1<mSEC?H0{P9w9;r1^I`!=@CC6rNuk8$4Ta?(9e(VAnCFt1HgskdGm$twq86_tF|MV<H1xn8tp0#Q!W_8e(bA#fF9`sQ;tWkP(B=$<&r2)93m`N%DKy<Sp5s{tA9^^<6F7nf#3JOL@YqdcxVa0D|bsB1*)&a#k(-VMJ7%kpV}$YI#xSHr9ED;E%F<^F0mDQ@n+76~PowjyA&G@SZGG3_z``UEqYblsLv)4iPDmLr5|{?7MJILf2JIAg)3*6XxM_Kwa|nG<>79*7oJP!4Zrz)-zrT_GF6Av@KgUBqE$3{yD+_8_+O{?KmQ0_;ABn>D|}R7!@BWFD+B{N!gu1NQ8pRMP4OPe>iJwP*;4deN<pg=QrJAz|*;sRlH$xn2O_7ht6#7My*)$j?_`nhzk`7xYG%g%tNqp)aCCd@BGu!UTy!9fLxj%eGAl(Qo@`aepQD>t4(e^EsSsyA}`f*{=aeogLA3LLC&rdoD+{*Nv@%t{hBQ4kh&$b|p3E3My-DW=FxrX=Y?^Pl3~@pz+@xfa*`Us-Vhts6Y_vBIX~zCBTLWWJiJx3@ZC>v4Z!|EHdP9ioghsa4gI&B3?Vmt#|==iV{4n*l35^-cj{_*RoAX$Y)eYlv8b*W-YXzTjii3y`cIWJqSaTue(ONQ9nl1RG5$-9jp3^R%xxRDI@Td?CHFVl)`D3y#ypJwo2buofea$eKT;Rm2i*=%I&uowlLC%caBec-P+~;#iFN6t$au8@kQ|_Kqm44ZC`t8Z6>$&7H+0N$PD<I)9XYT6o@W>;iGa@CNL?X&40loj}rx`lO}CYdz6jtlav%9N6h18b%c~a*MnARz81_m-_5kV1(pz<Gb)GB$GgHjq7PZK#?7!Q4=e30jc0lNeLkR~87L_PosOX+v5}Cejk{al65qzKhOStkE+zb6z&QV3*c}eoFO@&EQ&1rP2u}>qewyXO%f_&{lA?6A(Ac-G-8HI(0*n;O)+Indis2I~@I6%$3^`@)_xTt)r;&6p{+sM5HOJpH=d$*k3g@6A-*rdpRp^L+&2CCPgJM(<M||O@4J1ih{$@4-Iyw-B1x)*sBXkwR<8AeWQ@jkLq|{N}czei;o=qIDUq3`)69`1Mlz~<hNG=F<p4!&Z^KEgpxn(J&C`T;<*1@L8O~qfnx-GI~T(aLKBUuR6QqOu`XxY$f1sF?$#y@Y@k-EqT_6^cHKmz8`)!(dXtZjIth$ESAk*xLvSr)`{;WqmCnOS+q0_6*}9TkePjR=;M;dP8H?=u086|kE_a_30Ed{3h0heg3AHYt<g8-Iolr-4@=U894|Qq<xIt5bhCA*|uliof)JbJP(m<h7!9ww)Tr53q5I!9IW{48l6g)7Gt%mj2lSsNh4?2MjxaAMO2Vi<1jF&O1~#wY!HiSdcbO)-iMH9mB43%{^)Zo&gHft9QW^Pn3X5<*S*^n`hXY=G>a|lYA5F$f(*Eb{Qs+c&5gyBITlzm~F6?L!_)9`<GXdm*}{D)o*Nl9AcW<Vf8oL7|fuK`#$#i7nG-{mKhin>afr0AGDeQiHAz!z%(9wZSa9BBufOZ^Is0Z9T{J@EtI3`L454G;%y`q6s@MaAB!bCD?vd)C#_!04vSlS4{%Bzgq9sgn<iRyU=`Yb(uqLc$!Q5xM&&g4)T$J`6eLLBQzI>{5k2<b3(}4<eqgPL{K#Y{|5o(7qMd22q*E%(fXRKsokz8gFnLn!SL(|O-<cGQA~?9Ek`ZDd+77Xh(oR&t|At$vPxTR%<s@QL6~Iwu5;NKcqx3Wv4o%M<lhQJ%ScSpqvAXVLw8v_X@NVP;zMIzucyy9BRw_<|q>fr7Kqa3BvrbMZu?iNyD}NNRB#BfIT&Qo<FX>XSJvBHH+?nAbPF4oU5quDgPkIOvEoAG}I7{=TRIP+@+{%Qcx2cH{r;rb^OGBz1J138OFa-B9p1%U~mK+{bEz6~6xd|P3Ty6lMpsU;f-QG#r3Px=<cKP_pHkhbqYObC)d|x27$ZZ$CeNaHU)z~BmpZABn)bw|L&eTR<n~Y``P8D1KaQxWtQuxSMlr^Bmw|^U7XP(nwa4du#U>Ge1cWrf?vJp?)Ku~5v_NLFf7;(n#=vx>jTQba=T97<j1tpgLJ(u(FjIN*lKF|&uiKk%6w8KcRbAw!FKgp1Uv9$}0SVs;DGSe2hGvk17$HUZjr20?SChOy8=4eZ@&azhnpoVXK^5lqllg=Ek+$Jo%O$Q0@%3keUY1tacql5tOc3n=_P*#3i`oQY*#))2GYh1XXqPFr9?A%+etQx&2!zjFx1-dyN;IYH4N8WUEPPdNLZk~YT#0Uzk*@}P*6(?sjDjg*j_E&YXdX28z$wk^57MTGq$3Q|86wG288gAfCqcTI#D9Jxj*=he|#~X)999RAIk+LH^iMM{)Avu|6Ztd6tYB~N1leY|Vnc)}OOEjX^y0_{CfmVZsR<EzF!!h#tBGPKD_5&PfoeOP3He*ZD07-crKlUg&Q|oBUitO+19tF#GjCo_jxHJ8P5iEW+jxXX139`1E&dL-x)!QXCnGBp(0EJm}3G_|Hgacvz^^yTzKozen9MbIuZhL>zoOh6O;HVB)zdHM^gGLjkn%+a0YsuVXOJ5gv-jb~Qj3bvC{5wRDg~f#N1f6Wy#y*-Dj>!OA0vD?hp=mS*3GsoG?C;cc*N+2sV9Hg}6;^9}yF)GF`?uDcgwC9cVYQVB@>Gg9=m8`U4;6bI*Ns;_m8dBDmv`3^$e9jIcUj7h;Z)7OL)E#F8si{P17$NNPGH#fD5uYawVrgni%)7b0g<}A!(q8QxyEwBUtm>01UD43QF*>Q7jvNrR=-$OWY@+eIs#1fk`$4|FqzI>SX@^fot&gTyF_V<Sdb!?tYzpOaEJj^EGcRj>!3vC5mpAzC&J>c>7P$u-?`KBPQ&XLiZ<OB+jM~1S@Mqy5QRl(Ax6Uu2g+1&oNpdN7Y7`AR{84eKMokzNdo%HK(mc#<nm!+##1tnR|)&F(kp2Nf`zjrXKUn^xj>xl67XB*HA*nc_!g{bYS)yG%d!S)EkP;0m`NqcM1j`0v~p<047>#Y9$K-Hw@fPHlmSLGk>MmmZ6xMl6~e|=BMU$f)XodaT~Mek!1A;Yi<|vKKtxwc1n{yvS^FQ)iVAm=GxG1Yd0xo51q;2H-V*$tO!hh!e6c+b5=B#{d_DTag5P(^z4VtxoL`u>01H=%90!Oag!F}A&Vj;xM*<MrhY0ly7d+}UhtL=X?4mB~_0ZUZnwD-*ry;iZpBhc|o{p#QPJs=5d!@wlfjOzd7Ljs3L^=C*nsX}jR5u~@X%9H93u?K7as2sBQ6LKiAsbr+ZvH3NRftPhuGALr>L9DrV-MNVHyv%@f_ARCT}k39by08wcl*n;?!n?yo!0|@`^{8ZPXl$mbQ+Dg)o@178P50(D0Xe$9y_NrD*#O;dH!qcDm0e48@`mDYiOCoYB~U%bpSrEQCD(=$lQ<j<+cK2z#=DZVR<`2&dU-^!8Hi{gztC9$$hs>!h|Ll3Gc;+Un7r^N7RL3#&-WYKwMbEk$N%J8rkI!S~)gppX~%Y5Por#sPb<%dYic_L!#l@xhD)uk(MR1#kzy*Y&?ZPrF#jH{0;nI&^Gx9e{r9k)B{uBQc0a-qf2{*kiqU8kl#Rm8E@8li>hR4;YnytM17l;-u1RH)Xd(l%dBe+D@5Y;g>_hG96fY1SU?h$EKocRNyzCe5;500Xd?R`5|M7!+QQ&ZHGsaaj*{{pTG^+@v$Va$4JNQIX60<oJ99Z0Z}udpn!Elb#M&kpLW6#FTmp^e%A>+(IXpH{wpcbGE|10}+~0Un4=Ivrw>jnd`JPYs;_v1{_>qQMTc?-I|22BCHbQtTlMRwgQM8cwtGNdbW}~oe!0S_t!QM8_4YwA;y_arTF@%pQOja4_A2|MJPe;Ag$+tPlB;kJ{X?9TvAeFVv(Aron=e4t?T>0j*A<y{`f3~-*OyD3L@>1a{`<N5Oi#{mF#?St;WNy43zHVM&0dOo~hywa7yhRuR807d77{x`Y<yg@mLBJ4xWAtZm-FR2DrWQ;<iM<=W6<Z~BnV1B?VVe64)E68D*Ogh2_8A>yWXbe7oSYibWQSfY8uBYtn@*dd1Lv&RWTU%%^`yGbhLc?)ik+tMrk$>+#JcGRPoqCa^gK>=(x68A&)EyPacLgy4uVF!SE|607V}g1<C;-f6kwd7DC%jPbCnY0Cy%AI#vu#iKZ*W6fD7KSbvg`STveR@L~7tI@I#593&kI*UbVDqIXVq<TDBpOM1VfKZYC<#V=F~%#Zk(NVv{u)z03gs",563299),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52803},{"Venues",15809},{"Midtown",100080},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
