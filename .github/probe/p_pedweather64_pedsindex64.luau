local PART={pedweather64=true,pedsindex64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpbN|&0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8Oh*8AR!SiN*A6ZKNdPNh<v<l^1!5>3Rh#VAWFt++oKgD!p)L;uKL9@fK>#i2K5e&Pr2JdpH8bDYJ=K#vS3Z4DYHgMU1|6w6XUqyNtonwu<4B?O#6gV*U(rJ8v5rEvq=fvG#JKYsGz5!t{J#CEJLlendV=Q{H%GXBZ*LlQ?c3aId_VtC-&Tjfo#!nQwY%9}c-xoAaEFo@+|@4b5+^B9QJ=C~it8qMHxuTXF1bcy0hOu&hG5uMBLv$D8zAa(F|@3lbFN;&4wy?Q<>J|Yiv0$_=qkPIvMuA<`+W1<)9~Fq3$-etSDKaCSJzw6YKpd0t#7#jfSGb^+5cwdN1{wAV$VlN>{BGb@;|3?QWB)9+S*S!61AqV90b3C(Z`5&5t9Ui61>vIM`<@&(FV&)Qp-G(av>*EJE!0S=$jTjs8t2l)+r&LcJ=`JKv~LNH3Plspl+>&#d>u36FYrxd+YTVIEGL0=6)uq)0A*pBj=MaWEZUl#Yb4=7~gV7Q{hrfDD2Ry5M`X3n>KPcRMjTaWEX&4=2TC3>GOg4@=g#7f`geQ&JuTtQ2;@}z%Db3cSz>8VXS~}P?_FOg!M}w_>Tw>P@utAnH&#t4hRI?b?g2p>c2I+rC!Zd456`HdC|L<Qh=e4M(=Jb^IjOeqa0TpK->#fd*BVmJ=hNaY!9PM`~T@>Nv=D8Tc^r|IlfzBl5~u<CipLi9V&RU65P+RlbZ%!`pc~~sgkc5L^u@y{EVC4JR~`T$YmgM2DuW<#m#b{+p_!3s5a<{5gTbH334oSYyPPgMYl#h!l?QzdMT2e?_owvd4&30B74u6wAK(-d|9rJhKXRSmD22Wgo|TpIEQ%D0lbe!`n#G0lcmw(tMVGnH6<=PspP82mo*MQ#6StcjTjsP@CBUQk*eLn5CnhjmON?-AQen#+B-zHb0LaTb~mcnwdqVv8%AjPTacF27)ZuF0#=orHFrEKS5x)tM6<_Exy&6z>53~!QBrk}*+usr5y;Ix;Wa2ajn7Q^LeyDRBZ4HW%8UzjQj#LV*u-ciw_o;?CVGcSCzxj|S?W5A*f4lwvET?nNiB{DW3Q;r**oxOZUIzrPG#ASAhw{}R0C-ANSij|T+WEDUWs{gT<(i8KW(wKU2mL1SuuN>yWWs_Fg*+vhkRlgoHowd(Lrgbpj>1iHXX@wx;i6(SikajJWN*rzD|VD^l^hZEH=jnnc;MWZci;l4)e3MLpW7^;*0B9#NbPjz7TxT(u^AwS!6n7@XQ(cA@XBO*}Fvrb59vDi+1DOSK_KRbF)rcz>3bUYE!f>9$e3nVxQVIG~}!05f}j;v`}5C#8_3Z2L+y8Xe6?ZW=c$c8iZ_49?`B!K~Pu1iTr$Hh~fQPIo>z=2KPj;A?(P{HnfSm1zXq{;b|_A8e~;nAN{QmCTb<6RLl$f5b0XXzNlDO8?z=U86r@rdNVmgw}ohKX?p9O_`t5akF!-dmv%s!{1v*PJ4T$pz@BUk6?#Vr5Kol=NZs~<lGe8Uq1g4Hy5N-2on0AnaBlyjf{e-pbSBd#I8cdY#`kJftTQ=DRaJXP!XE)izqPj42N!R&+7o%;oa?B-WWGhaQ#`;2%^m)@-O@#WL5;VX*wj*PoU>;Px?U2U#tZLT^dsLW6ua=rE!dD@ZqQZ$b8h;3)?v%bAMu_}wR4D};sNxa0kJIVOA%8n&GRvN0Gun|X7zvpT8A&=QsbT63-;+|D`@7xpOrq(Tq*@NgobrzEEmjZkdu<j=|8_`4F_9FTIHg98v!)bIlwNdxhj^uhIjxKS{V=HU`@|S9dBEcRt6e@foT9Xp*~#gz{D6qhSs`q_XeO<m#2FCrhn<8Q6Rtho+3*?NR9m$19<Fhh@&t$ab#sa4;YI725dmu&XJ6vvPB34lhSE622jA;@lDMFw~s^xUeci#c_NWi;_W<BdcvixMv1krKetYdbE%p_2_~mc^PY*K5Z|`i+fc{;-w?Hk;u`*;-uk?Tsx;3La&-z;t@^K51a{AmcTd_Swf<nt0L7!^MYhm7<f6LhEuRuuRCq%W4S(L4Bc@?xC~(V2yEaij)_qO}yiMg64`D2Hs@<4Pi^Ft1iaKxLhwKX8xMedR*x*pnfeu6(QBaJWq+Yek)a!TZb>+R!uvju=8$?#apfTfVHQ|QG)8HcZ+SgDLHOf(MOd|^Qi8=6ph%mTpvOStK^W(Y7zcTdpT1+v9*t=nbA(=boxOyW-2iC>qM7@dbVBYNm|2RA_G=Q)0&{YH!ZIMmz#Ej-->k3MdQb(Hd>sT0g-Feqrw8A1}T1IUEGulO^ISr^yG@o<^7y7L&HoRrh_lU|MFX--$M9X#ZZy76TN|d{jBuktu#35NhNXJ3!LO9+UFMm1QF9e}?<?G1q>2&&@(f$=;lC82x04BN!jTZ_2Y@MmWR{;u*iPhbl6pwp`hy%TCjnc#oBsK$RkeS(x7nQn2sSZv>^z!!r`OR;5(<s}`1V|hyM`cUENhMJO5TZ~f{`!uinBcWlj;w=ZcPqvXr-kY5F28sd-4Y^R2wYY0%J;H(=4LQ#ndjvQQdUuSSJa9v+;GNv@-xNg+#PVl@XL_ll>B;jROH(3!Exm<c>g%}$+j9kj{Ef6*tMN5YlZq~(f+0IX4l2HtI!Mp)CwZJ8qgIq%@Qhl$4isUbZdjZS;)tBJ})I&Zk1jzVya?xh!h$d4k(4>zO-y_sOCe+=n10Dt0ZeCKN^gR>5m#T{W#Vl<<^)-;%!#@6dY$1l>laZ5_$5Ls)#x+n=AvFAO{Em3IcP};eRjwicr*CV+HJtD>`)ZGWf2E6tkW<vl)=`M8pd$A401O>_MiN?;Q3Q3%V%4(<)x>={u?dY3mccIGB<*U?W=EOX3JpyD9CD<J7czW#S?Dz(c25lRK-%2(S{o1)ya4tHQP)k&y=sd{=`76eR%Sjw~H8aobQoTFsp1V!W&AVt3Fh+fAh1O8kC07_?9@o4>wD<N0<RB+c3(32DYJ=$r~z6~pl8INvuZoXN@9W8-+6_hFd1ZdHBVyNp}5*N1CnbPYb;Yw*m3O<Rn2ESdkllJ%LtY+o+7+sf?vwYK$i{0xI7BrHG<;#td)FjDw9qP75DdsYfl!hu1;NevDJg^r_ulm*b3;-i~9mkLEak>o)t3IGHXba@s_C&8ovfr-4qDw||DDDzi?RaU5mn*&EcP{-HKCSXRN)<A{g&k6M5V!tRPbY5h3x;vqyQ-w<ZRRACI5;`B`xY*^D4G8g+neG`_nWlyK4i`<^3`~UV6NQn?gbreNaqnD>(ikryWGPjc!*Cp430LmXij#=g#EJa4%~TFmS2nr}!PI{|w6>@%n30r%p{0b%a>JqT($V==NQCZsg?E`Bnxt;7k77SRV-3bK^iGPyrcqSd=pi1$MbN0=E~&U&5M*d5g5~Q|%0pp65HI-^q;`!<hXg@vSH?)FF1Ou>L);+n#G+GRqh_)!dhwA@wTmxhU#e%A4Jmm%OJo<6SDSZ?p1}$yvf8eS+ByO?CFL2RWR-NM#3U@E<OUK(b10)Hl}MeKyI6ml$+wWv;OKwE*MAf_s~-`x1RWHE@!2n|F-_)-$A&^RnWyrr!q@P~bCEBh2v0<V_JczgYpSBUtSTuRK(`4@f^6u{@(-7R5f!AUbTu?I%>CBNmLn<?LT+<I0U)@UH&SGFWh5|0W72}I`<~I7m2F4(N->ljm;`Si8f7O5=F}l<zM}C#>TqSE(=Kh!(9d#s*X_v}!PE`^O74Rwq2=H@BZoI>BS2+XJ>{eYJ}J&h0&xqC;=@V|p(!VGVB{CX%j&OyRbi^=<4~|h;jiMl4bEV6>0RozqhD+3H4zIbA~Qj`A~N}>VY686TJX*n7k30b+YHloH(<?IpBbu#F}dlc4ZMbiVmbjKf9HP!yuip$dc@MieOVQ4&2=z{2$yLqGBS|n++uX#iQMtWh79LMQ8Qe98>|zvzBjDuP1l&B3qG~1DkhRu!$R}h9xm7bG{U({^BS$OE1)wXLF%g=YgKe%LiE#nKdeDA))555S#TcY3zubX3cC>aaHcD(<5107o0k<qk;q>lZy+q>6@Sm`u_NEfD>lWZn|nU>HkSY*IQ$`*DiN%MJZxY+GK~`pg~LLWiWclfb<5vGoawU8KS8JEdp-?SOSWO5VX=gB{Z|q3=#JuorC5NBB229#<bWOiLVY|i-i4O<`DGzkhTB|<hHwQY3{@RJQv9rWuCrs2k}wdzwTqG`*mb}*Tc)WPIc~4&#NVVg5sDO6%e|y;Zr)2*${GZPbIyoxRc!*umxVzrz(H1vKG1XcUlFy24N%cCH^6nH2L=(;TzAR~jBFL}{3_$8lV@(0^l>9nJ6lXPoA=G^R1`05fM6FTDdpx;U$9xd@Sfp(SLwn+?AEBoVZn0I%4XYPKp|sMRR^SppKypq<v9m3alI8XMIJO3H*23=6bG)d&nI-k0lXssMj}TPuxU9*45B*^rkzSDlT0Zk-*1?zLI6PkK>!Jozy#mmplDMt3?>{P96>yRf*E9YNu-<z6`2g*Q1zcEF6&dorW=mvjO(nF^hPPPEB9$KJFzTM(8{sLy)Q$Z<2uUs&M4MI@p`8cuaV1X+B&|^YZkgxW`w>Nay5dns;Y`p)ht~7N3+_DIT103pcpImIvB|C{ljug1_ou25HFRqr+0DA{#A7V>e85R>>>`tniS#jclgNsRED!cqfcsrvKe)YqL_>gXAle+yqKr3f&hehc-Azn^)<;}cNGf@of;`bYMu96KfI%kA+d-=({Mv}vJBH1Au**`-B4uIjut+AbxHpc)kwxw%R|InN^FbL*7VCKc)DzXiLBAFmDL*25Ftnz!ze^SMDl35WTAnxYX?+h038^XB49geQ=(vBmvMe)0ho1fATa>M^Y1i9z;(m0towBO#DL|0G!IM(?7x&&A^eZwbBwk4l3FBa550K+$Lo2hQSKzvmQU-vx9QySm}qJeWTA4>eTcv(8$*Glc)X+dpwF1ti4uxT;jkalfII%rwtqWEB1E7CiG_=lJX-<8Yvrzq|0{WjE~@ntqsB?Jc9Pan<o|EElt=)R5*-Fp1pcM<FKR#7nnCre4^}BP8k5eQcp{OvZ-TgRYm{kKqo0MnUQ(tO!<~jRH2;63RRzcd7H?{D>5p4cmm=x-Pp$32#_0mfddmIjUo%&e#AEOqbY~W>F_lKl{pg`ZduG`T+1l{5UZ->r@kE!L5s{U28C<1=k|*w79)4XfYkukVySZg!6O>sbw<0&G>Amz@FkdMd?n(1yQbLgt6T-gIRiw!=eqC&Xy82|QXovb{oW%E2^JrGK74~+u)7w4}5HxL@&{VHa6TUC?cE}q_VF6DQYt6zby5lsgOUy8@4WcdCX@UXbL;!;tLJ$GPwv=4UbEAlu21!<nA}y}ds=b2b-7_*QJ*tdQAu@mh(*(V&zf(o#83^DrDUNt~fg*4OkwpAzdPa>Hi06sG0zz%<pD;W~GBOkfkokOo)ZFec|4t=hiAhJExP7wYCiZikvn*)a2fV^P2jdP7fJPP_KvWzk{D#DV8V+&8&R>dQM|EUzpP@qUy1SD}`r^S390?_^B|fmv(!LM3=K7TAi;vF<tjm%dq~99Og`vqfCDVvtzCDiTIZ8<Js{<+}X|%cIEuXS=@u1<!EPY4}b9GYBVDP~_n+GTC#6TCMsNuJiw(OugC`d?S`?R^g9C^yRu73p}JMY5S8!l`^H9H}LS$QH!6X_o!6c*>mzy?XxUyGLF)>SF?M)(GS`|P3FMEuB(d9cXxtyAwdjx7w?-bpV&5%$gaMV1c_s`5VGlu|yl8`+6Y=u$k$Q`}pzWNL2DTl^jbxR1wuqT5OzLuge5m=A6(h`oJki$uyi`Z{&cbgpN{N3oyzeFc+^!G!!)7OuCT#uKiU%~Nr3O#9K=Ie$+{iINfA$N*Z@=oc7pD@t;ZU>FDmG(V)IC+uAj5s9?^|9{?m0d)a%0aUrU9?F8X7)vPCb`cWJYbfCwQ8YW(zDBP2gI_-M5PFrYtQ&U;S9^q^yrVcJti|*XA<|0C&CI9V3O1{56Aymuhk2GLz;INPpf)II^$AS*>K?x>bg_^NC3zT4&=ug~lWkpMo{>e^9V(`QtOURY01#jR*QfxY05kzT05u6i1hFikQQ`H_`JhkQOka=f=)-J)xcw9C*gHkTo6E?<BHk)_u*_s+v`3>M@hS9kkr9Qy6&GfF$Hfl)3<m~(5CusfLKxAKFZP&?D|GK^?oY*bbL|v6h%X|&c{Bv01QiNFJ$!1x4y%OKkFdyM5#MLL$t57|BD4(!&u~^);J+AT_y|)>+RHS;3^D2)>^!=Z5ZvZ5o?VXcpdq*+cR~<{>s3HUjk!OnYy%exp~?edScEx(H8!*oIH2fkVfa|D2|cGLWrj--tq3At77f)sx>(1dpNWo?ns65+*bIJv0j*K#W+7r7CnM;)cofxLusj?hqYDjADe7lGyt~;{Ii?X4Y&}y{rfZAV@J#0!c`VEvqBR7?tP-sRg;QN9IQ@ijA(bbgp8XnXR!mq!$cXZo1WAgNt&HiA(C8CbKyuL@8khtk0-=%-M%sjTpJ@q4k5W2~@{=8GHG~R9L~eIvL_)aN$lnN@bYx_)!%e%y^~pHj%y9>Y*%q88@(>#DNEjQMdZf+$g^7u8L}kv%^=gC-r<>ho{a`j4tS%NCB&@Qt1%fn2kA=AehI&L<BN62gjg2pY46|m0rkz4i9EOE)V%IPJ+Q&xo5hWBS2|-H;rB@&*2^7Qp4+;xsE)qK^xb5R6136PCQ3Ip2EwbKs00TVl2xShuLS;6b!Da1lOT!Jy)Q1zAGnkAR7VM%t8zN!)0-;5=_18aYj>=+U0%h{D!chogad#JQI531Gpuj%32gEq6p{9btVXo{e7n2q*UFiJsuyLLN<XoU!?5nfFwjPS4K@DdR!$hcrkuMqv>m8)RPH_0}QHTc{df${y7<w6<VKY++S1iq)#O!Y$ad0jSvK+Z=|3@=tLC9laj~{*u@rZHAkk(!R0u&;C5b4LZIB^;{NmPc)Kbk)D$S@Xjs0@cV4E#!X_8ub-LOn)VpUL5{aitI%!b4z0XyNS0{)Y&|Ed+;B4?*igj}tl;<*_k@oys9D`HtYMqA|PAmCh&<|1TFvg%EQe6A6||ITJ#m4VpkAj!_^%W+Wy}D#s>Lh|$6xV?tQeyhxm6LWsps6Ebo_Sa~^Rq0Z577+!{3!S_fX7a{%<R9lS&H~if5aZooy%ME3aQ^apV+<cnF9K(bc57mPRO@^dbD1ys66cG*g`f!xhC6v~LDMuk$EGWZ=I2ER_9fLs)mcNLXu1Lf5G$;>RF#JWJFtc!j+z5&$IP#eb$9Fl3pv?IQMEn~Ivz1Q>Lc&~hTwHk(7m4W4iWwrJVVXz1v^SNfpkO<=#Ynyc{bn9(!oUs#-GvF05;?n=a63^9JB;yyTN(<Nirf``szhS&!#5M1Efa*@Y~;UmtV2AECsQ_muj*?6W0W&=Vi*{-MuDp!F8V`*ql0vj1TIIBH&~SjxvCZ6^R%MN5+9_?Bbbq182EoOMea>R0us|Wx=)R*4PsVTf7A{m6O0IDTkvXxB0TItCN~~pW{Cws6EYE5NqK8fjHh*Dvep_HLuK}cO*8`e;gT~%Nn0j@h>HoKU9%cuJhM@lhBfc76buug1&)pgi@<vl?&8f29tacq4N?_?n23$XSKNbqE;LV(gx~UwfT&!dJkLQd7xMslcsF6fKc~@&%{HN#v{8&)Z`Msu7<Pf*MWQhuF?@+A)bK!o4=NhS*~dJqxpG5P%#O@7G$aIrCg02*V>J<?4RZGR{`2ifBtn>pyLlLaA;Maaeg3IGVJ965rUb<)qtp%o<?XiF4huoq1AGZDIMX2(qMkYKBAWV-9}7Y|icF}4E3VGoBvY0NFi0SX!f~LAa#cE1!wr%N3#H?56by@k10f1QLjW)UAQ+M<A_N2g065xIaRT^wWJ&vUA;k${FM=9&ydtU|W?q@(nlWF2`5~%wP$b^Z|2i@bCg3bx@VVW4ncVzD!g8_Ad-pp}UQfFp1au1^)Iys+n85gYyYxRs%*$Pa7bY56B@#D}P%_-wTrRfjOTcsvc*)yVNT-MbYW!d|wG4ePV#mLxFhvwW3N4DcphSV##Fw*f=$Z^8D&p<NBZL55rYz<@p@Y@}4R+wUMk14eTB_vm8vudnof7cb*YDT|nZE)eOuZUSn6klXU=mv%tpR|T@Vis**5Pk?Chs3x#=`p%=C^!BE?MVX?PNxt(G9#ZuKg~gh1~k!q8A8J&JZ;5t6oqUFlBN?N%dpGT?gQ^AQLc7e@vpvp==ZDaPFq<Gn4q~;Q2l^<r)0bIiOd|<pNh^oR!sxEV!!m`k~52lUSoHy@-=7#bRC;=(sZ>3}TQ7SF&lFu7)H^6+IUiTDEn|YRga!lJ|rJJ~_Dt)L3mZGAuv`4+ix>-%J8&kR`L<2#F1wV!5&uw3L;=KW@1?tyLFFB^IHegGW4-7C<xa=l#QrkqPoLF$3UQcgmdoHaMWQu+P2FOL<t>COsN?v5s7Z@Q-Cm>~Ca$>4id=M9{fqeTU#_;|DrdYvd7A>QC}~1|qlJn~Poy5zoWd{hcL*gonKLUA`+Q9aRNPym<)hlNM`=0z4RNldyfG*R*~tT<>8%gBp(|pA))6=uov;_e41l^C2tbX(;uy`dhVZ{oZX`<zbIvF8;-FXKbM6PJ94|feWJ+ViTonh#lXm$@XJSfU0?clV$aRx3j-&PE|6=cgyIMtWmRz>j8aB)e3zB8xOAqWNJ!WNje;3G&&r27^7pY&r<zi95EJL-epy&7I(nC#T7&^U%?0(au%fiolNp7bWTD}RoTY>)2L#WFxG^lKso{}-qrA#!^pFT_ipD3`L=}t>~1DxWFAfekmO2pBv4AJ-x|`nt(XedK4P!S9D7;bSzut`d_v|oHvvQG^9Ogfd9r^s##s?g4V+25Kz$D<p9R+YRhbMn(O+Vg<sK4s?Z_Rcg;@ng(_+Za1KgCsY#W?f;1Fg*Z?5d!ak%mYWY2B-1n_V$rQ*SlZD25fbsFcP_HE5~<lvQ_prp7wP9SM^R;49iUos|ApP0vo%Q|76s8@EC0@vdOq?3qeycgVw3ufGcp;v)gHg9Hf(*U{jkW0rO&B7S<D2%F0G_rlkV7uvl5#iLJnmz72B1a@VM@2a1wsnUFXv-&rdm}2DoEe`XPsA9v*IgokxX+H*jCK%T&!)!Dlhp4N7*g4+nN40(wakUeDd@^UO^X+}KaMOIPMlv_iN(%DM5xy88wVn1KY)BIoh+kDcH`D<V-fp$d@m}_{UOOnr$P`}a<`?zL+Po*Z7QX8io#dZqTqB`0*G>#ivYU53>8U%Bz6GQKrT3}Aa&f10Hq<Tqp%9V{l90_9Q5RmVyqhFthz<em`1`bI9>`f3VUX<*gX0rZ+oHd^ecPGu@gnjBJqK*xH)SV_pWtI2u6>crL~u`=AWDhYKxgK1J+|@fF-M&^=IfhMXNn&TmxFIT)WDD(P3wV?IF(|rjDh^ZbFUP#Pf0mFUG|LYvS`DEpw&md!bt$zWde7t}SHi&;@QQ@NP%8EKei@naP2PR_FW9SRXAfFVcu?jZkk-Z)rW#8r@-o*B-{nI!{P1v!pWuP?+>6lGX)2J%EHyLYdR1>4x0p;dkaL$*F|#%zB9STXo|&I1ELzqm}lELPxE(m-#v&$=~H8&9{4tI@OlU4fCGN_XGWiObHOcET=wRkrSqL690VJHTV<=dRP-$dGFjsu>kmb$PPp04s;R|^fqCfD35;zWAd>q`R0L)0A)vH=Xr9zOes$TOIr%RgQUVTJi_jq7O&fL9fXwM0k(kAPpW9gn^q!%HDJ15HF2X90MKQ(^aT&)`SD#@KfL55coRtKdcqIlku$&vp<+Z$o-S*WygQ{I>GeRy=vK3B428CwPAt8&VvL*HAr~DTPl2<|_$pySlBB|BUx@pNA=V{c-JjiU+Qwkn{s^+(KTI|P<bGRC$Aks@v+Q}FGPGh-b>P)kIzi0la`_M{!%&lF8xl~+6JMDz1=SaIW9Q$bw<*>)nUm3r_cX@*2!*dHDlzUK<B&kVP0B-=+9~d_NeT88>eBtK-j$L<2V%OrZ|U7T$X|$8KeYSzxzyJzGzcYk>_qsCy4rWd^FcCX0|+@)VXEIJ^@A?8QZb9&j>XJJW8-BDrb1?*BgYsp484>i*6NYZhpdmA9;J>6<e5II;ld1tv@w)2k`!hKuZvnj>J;(AVJ~3%JIP}C?}D{i>jkr4uc+h#{BW^%ygSebXHfN*dNboNAZzR)UH6Mhx4oT13e<9Hw@Dm>+Qju`BU+5|&at~Y`v^EV{;gxREa`Vma2h`8OM<ESBgCf+)1${gx?h<^Sogkn(77G`<&Bz47Jt^}iW%v-Kg&2mi18<iD?XM&!W_}v7s(Vw>z4L7XY%%4je41#zwioe5YDw0Y_Ecqy~z%ZEE%xiO?^04m!>Q91`3wykBt4}f`PkplJSF1)Bl90DOMr-XVUf2#7+2raj-r<ZDIHX-mwk`(GNLcEOaRFMJYk3(xeLHL>-R(kM4ca_Z+WAM`fk_cWc3);zs`ZVFWx^E{oKKba&<^asLIo!bk1n`?MA<QOY)BzmCGaYOI~NjQNwo#~&QS0gcsM=>M4hdxWZ2L9PJ=%~LHu00Rt|fF90=XNSSg{=0=6RJIl5R!VF|4J8XjaJOzR^Z)-dTurod3hdi@j|n^r8p(L#VLh(!tQy|xOt>aem)0n?G~rSd#^`A3C_s$V!Q&F2zvkzJS3Tzopv+1FTK{%NzA{Mj)jt*ScUudm4cwP-8>txp!B@N7(DvR>L<4%3G6vNvgB#aX+Og{I*Be#KQd@}oH&u!_H^D?#eO(vZg+&jrJTRyKcxH%-d#eEVzlT3>$ofdIFdm`RYfAGIW`yJti+`pA>jMZ-jlT`ciJl=_LlA)mXeTwmU%;svZ3lo!w=@C?X=jEkM!vy>)YJ=wuKriv^c)J{RaXarz@W%#m)brfKWe|TqJ|=o@?1ddAIn2j0s2GoF3BHOEg<xr%s+6REbMDR(>i)un=rZ%SO_p58=G@%_!vZ~V?i1a>0%bBFkGwX%Uc2yd-qG+&#Q6OjuXq?E&$RIZ+N{y#j5-VR{OP97)}?&=jqs^BT+;6?=;Oe*wdl@Ni@rnbv4?rCT;%3(3~z{`q@p%K5NhD4X@rOr0*E_Qym2!Fy^z8*H_G2_=t&jdmKWZI-lCLOQRXq76|ZKCnup6QiSOup$;Ibg>b5l)KGxUy29JtlZ=VEehz+ifcjo*XkH%C^!+OF-YtovxlBt2NMePXgx-6lAt?_pSKAh1i)g$YNt2D?#kmn&Jj6guJl?lt4Po!njpBAQo9J#4)^{ylFO80|phMs*l9<|}8;#r+s>1+2Z3VzZZ>nzViR;ikW9<0+_SjLx-}`tuU+A8<An(~l3k2Zgm?@{XOfGrfIq`b;iH5md`XQkPAVCow)@3X&TBmh9VxyC<Z2A>SE_tHL@@Jk5d6m=}Fl<w0iGjp*D2P~A6&?^5MR>x)&$gKI_$4yA9sC-AYJvg{k1%~Fvu0!&&%sU89-~uG3MWr36_Xw%nFYyRt-~P$Z})j;%?n^7w{SY;ZMY~qgEKA-^qhu2FKnrobTCzmCNV4YaDEdJ&zvjKikoW~(N0BAeD;m6bG)du5nkq_%LhJl5L)4t0VIDzXs*XRE@xi+tcMf?BM?f2RGGQh{);QYuV}587361#ory*(S=3@!N{$C-49XEVKUB#P7HxK!_oE4$`x%j01UFh_mg#gM=K-|v<eKbgH6t?dK8lz@P+stsmHtDGFqvKW@nAWmMJxYbayiXr{x9;5U|zIvKro{}O4nFc%Yew}V^~Ikx@<xDj6WO6${B<!56X;NmXBEtE30@LA=Ve_AfD)%lQD&!c_+9Y?eV}FGcl(ND>6rTV0hgi+2M+|8--3xA6j!Z^PUSs$b!;&6Q*xmIk?E*G3y<jX`p8~*r0cbC$#s<3>LQY2xlmBgfcf{hniN|vajHTOoj$+n$8AW4{)MGjeO?&*9gaB$;glAwp9r^jVROv-=|#N@mUx$B2%|>P7n$F^#CpF8-*>KO*mf2PJhL4>PhIsZd`a3$;05mSdO&$*%(GSTub>UPa9YZ`qXZnO)UkG?Y(F1rN0xH*LixTW>IIkbx__tK(IkmY~H>TWv8i2x#>R8<-{_gc&8F4<s(~W0OgV(bnA3!eV=iDM62a;xwvE7k8-pIjX;QVa-xXg4^gA(MX1GNGhxiAmGE~aWP@3jiEi$?b2urnFFBqHQL+E&Ev57KnIg3>k|-Jp<Rm}FnN+JUT*9)CrtW(|u8KkYLLa*ef#?fU;X-4q5XYczjcwjK#bIL9?{N<|91Ku=944tXZKlB`r(tnBiJKm#McqDbkm91cY_)@SIbyQJ=B7lv-$6rlbyiCER?u!rF7Rl%n}hJhtx2&*%zEvN;|E#m-y>jIY|1HknY|ai4C_bUvX#kWJm0*tkT8K|ZAl{S=ZxVzzX6>qLRu3sIyV=+aRXi9_Z|;g2(m2*Rc>Y{2F<xcI$ddo&uIr~nHVAxXe~<9tlS9SA_?^2<0uvT1q%#_92?~$YIMbxF1NuSmc_jU(%*_I6?lqvU916G4Cr%j!IT$bqWi+7Hdmc!5XGF~Z`V@rdb#EnL!T)H2>Z!3k)mA6e*#Rk?PdAJ#|u8_?Ij_zA(r`9LLwN6c__I!OG9L<;nYbSZp0P|1c|$4c%3{T8QQa&`Oe)=7?0Sh&ETli)YnLA&pMV|P$6{^j;qQU$4dCc?b?(qUq7*v*OfpTc!_?RF@5*K`$+1FPwY-Lc9bKO@8n64b5VIH@n*mW&sgY>Z+gX3f>IIRrMzO4&R*>R{mb>1bS!42M2S;;rN=NtDLaxH#paa~z%iXyI)Ya_sfl#5d7RaBlX%~7FV3YvAuV?G_I?4Hy5-5*_D&sAmwcMt(TXQP=_dN5Q({x!)n0f1T*WRswvF1^w!l0R%eO%%kcwOXuvT<tEl*@31j~jgOt=MSd!zxC2LVrtwRpu$z6z~l5tvLR_y)%i9`3Xn07E}<DSv=+-$K_U>>#4|TV2eP;gvgcDa|Err@4&j<RDDWIzG?>%V=yl4qs>+?bQ<AXW}{(j(rJ%m=LfeCkH`YGk}(;on?~>{lzo@nhT4ar?&mfR$Kz97ny<0Nck{VpLiIB*BnJqncWSLy>w^*3X~@zh3%B|VihbR0u4?1P8BHzf*wN~C0wrAp(hNqvxOrpr|Hgh>lnLZG%SP9hDr$tpKf;})PpU(gF~SrS88$wA%)^?CI9p|Kp(%>t=a=_+E3Nw#TV1U7h)QA^Hp82TH+Kw_g)TLA<XX%3Kec=<*q^vR@#rKo`q`We|&P2`9_9PN*WFIWL6Y&xu)*~xa>(Q+U)CLaG5hPAaf%C58#ft2)$<1@&)Q39)X`G`r~jRkl3)}`$@yV{;<k)$*TmEHj``$4%Uo}xMpFi`pcl;4Wr-wLbi5~7?ReWIG4oEGpD8h;2n5s4EHiFz<0>oo|HhakWKF;l!b-DJC9ovZFMsTMEtFFlIHCfad^i?-TA53Hp|yBHlDjC#DKutXTc+Npe?I#LKTD`GEU8d{uu#QcG-K)1$Hb)A)<_?DB<V7-Lxhbl<`}-ws{zL2n~&pR;3%Cuz24A!Aw?QnM(L+4@D={{Z*I#kh_?2ti;7|L4V&Leq0#|SA=xU`eRoi1$Vb9r@NoX&s+11#q&!2i!Z2;7&6~}-J~Np-Oj%fDDlqUTlLL$6dlc%e>VX_2*>Mb1!UMmvK1kTLknU%L-b+_P>1i*6jMigxYsJ)`K)9{{k{&O`%g<20eQ=H#J;PQ%UGr?cj?O_fRBB>K#UoCX8=0m0pMp1Ea=sXc1~LO-R$NhLp|irCJ0n+WArO~0X4jc2Xm18Ltp?JQY`|04eGb3cT7;P%YXGl`)%Ch+EpkLAb8afA^4M7?MjY}0W%^-Z=xElmsHsd_=WsSv_AHwP|R)|Ng9OvG6d8Q8}Qx@&W?gS^I_BI3IfceB_P2vJYak})FLp80O1u-hTv2%pUc_c6);Vbz!Sm@xNtho5gY&5q6-4ad~1EAX#kK0!w3O8H);XCofH$4>{3q;T{5PuNIAa@*b#R`(@a+f<{Ot)_#yCDC^R$xRy1Z5z-Kx4!hovYn<|q`DJ3a+C)6L@TmW4FU;q`uPEHjRlPEndw}Gm<hK#M0J!6$1|3X2XX-#Gp#Eb3CJ&m4u%!L+C-uc{i7^{mPhpW>RFHwKNGjkI+#3iH;i63myF&f<^+ue2JQ1CEh8UNKWhAMV;ju;)^id9AvOK?FHo#|JTF%G-KXkN~SOsR2@hVpoFYnDff{=%Pb7_y?CkNV062oottJFZBULg^xSi?q%vAsWuawV$I-^u_w3w2R9RRcZ3aP-vEl*}0Kq^q~|dMwPEQbq0>Gihs!-QW_=^ZX)A>6f!at^r>s#N)t&V5>+(ZeGJu9D^+QxMj^W~ltM{rc3#6t%}S_aZ`+qeWnymN9P0n9WsvHGj7(91YV7)?lGn7oq{_33ypISgC=_O33IGQO0W&}#NT^0FXs{>SA)$t(H8UoWDOVT&jJk!4c7@J!xRJ?Q_@$D|x=B<KKK!qmIf_s6T?-Q7YOcojL-W(NqO-ahdmD?K#&yw%v{FSUN}wgJQdti4qL>1Llen@fyY8~kM2ljSQN|$RkSQ6FKmrLxf`TL|NTCB&V=<?TdFF7z6}pL<tGx@UiFw=%iW*Iq7x&kFS1hZ6<NNj8MLVb-RGB{Ax1iY~Xrt9y&d-I;9&F+w-(4j)or5mILWAyzq|XI_jk_GRL_EF!R3mtRT-##FKpD5?Ye9r=Rlrx^wq?+ty_noAGsGje?mb*J|1HdQ9kfpf1OlYUBR>RMQE{%J78C&qhU?^I0xOc?o}JXl$QpNE)e&Ad?lIeCjE>fIezkt{1GH1&lSP{XHu@V0(ftfLDjw)@-}@c#Xbi%YMQo&)FIj*be=cNxJmuNYvPIs{U55LSF1XQ?b+wR}6UJt!Cg*qF5B@#XYT|y1O`xM%%tAw@(wS8p<sT?-xC#evO#me1C&9{xW~+rE9AO)G4$q=`oHD;2JH^g$$e~H7wCpuZ$B>WuQRtOTKdki~7B5YU@HN5At3+f-xt2NG{DUxO%ls+Jrpell{E8^i9|%xLj_rCu?CW|DSa!GC{Cdo|maf<S&HCwK*M>ABRsWSbuZx^(FBc`|QN3+ndo@b!&%x<)^CJz{A>=nMuA8Nnpc~s00=~56GUr!v3S#~(esnmJ2Sq_L+Cl#ykS<FHW&on=W#2k$<%Nz7Rq?s_n{MS-V6X(Vj?0N5>}p$gg*7C6JzLJU?@B@m#gapThV`hbS-m)lMAiY1<{hfRMyn27Nl<g3*#oMPxWYa_F%W{9N_|mUTC1X$Nk?oQ8=sdy5}}!kLi8?-rVSDyDoapqr)7j*twyWNwI*2qnlHu<Wj^3`?${5MUX21LlONugVA<uYZk%$Q=HlMtV*hNh_>|uhpDE8jaU;%|RmH$1LsqcRI*G54Lp%p0NM=@6>X?toTTHZ>Sfj($Nr!9}$LE^0AXjTZC=XSRcL7cwLp>6M*RA)VsHw~|tOZw$AbFxD&&IgmJTXyh?>)68DDv@)(hC4L&da4e^LgBe|8un6FCle?{aeQZz-=|SLq$v+1(L4>T>^^#RZ5V^@D7XpRmI>n>f2o4srvIg{#}!E1u_&c7R<93z4zx3Qo~VIJq9mXZ$n=`1r@GBo)Ea|cqATGO|8;9O4Mort#+#nq)CG&I}b(jz!~-IPTYH)ZND?hEr6Q6>y%0UR?lyrcHMU^fJ8=gxxY)N9#cT%njxLKK@`JZkc}}!N(<ThY22xq_i*ByP)=}GMV6rPMd3d$ghMb)*uV3!dzp`_xZJp(M@GdlnC`cI?Y+_5W@32+jAWc=vyOH+ewNuezAG3(^e-~+wYNr>aSD_Ip3pj!z-zD->~7ai#}I%^^tcJl{NK#Sm;tC8i8|K5%>uyyAVm?aw$uCZ;#&qk0Em8-ZvCD&&1*3VmyhSWL@XMo;!6u4yVp*ozWnZfh(UL^zVz5(4c}X-_gQ+(uY(P)2&vF;0?RJ9d30#XpUeb*E*U?j+5<6K@*_4`j<UqM!agdtNxqR$pG<lPCA`x2HU<J6Q22>yMMwaHVvWpKk)pN8sE7O5Ie%#FPVjTkyh>&S3Yy@ZVbxvBraz&L++z;rOFlL9nSb&Cq3BCy1iiN6fV>)?-rl5qb}p|*h9##SDKe}*Fv>>^<fpT&+~&k9CgFk8x*c>p0A>|NAn+JHbX{A37p&{Am|kKb)eYj2BBYe7qW&0L92R|((>(w{05t%w-LZeTcx)l(W$RPps~v8f$I4_(##DSdt0=`hf8@FjXDXkje0sxHx_M2Q5RDQ9rwF%%^e{ZKN}53ec-HwJA_9@0%afq)lDa?-TCNZ(2kjQ#V9`YTGKDaTg%H@SM`5!+fVY5blOAj2WPI(YQqmNE^B&mM8CyJabVA*})|mRl58he-YMb%Zvx1*?f2-fG&H1{$_qto1slE6Eb9U_Rc{-)j{{t=kIzRu!0kYH48Q(2#_LuOo#ONxqv$Y!^uW61+5Cg-@ci9_5eG+vI2G<}fnf4{<xB+0|$S|2nWaS$<ne7^vlAa1Xf|IDi#WhJvh2g>wgdtfH1VN6Y2=Q1wa)2}lV<>|{3KEA15fTv*kw8R5K?;(j&;fQbW*SaAQY=fIN1g`z)u3waY2t!kc$L-z6JyP>Ej3`&JQYuD!oN@>Ejxh_QynBaaFQ$cJ(4dR_s~H(LvP8}ZhUPsd&4oqv|zv&tSOznAK~P*J*S?qFFMM+bB^Tl4mzU4a5HWK5=!0;yM^ix#mc@ZV|=iOX@F-lOtIpB<Ac>hM8}HZP`I+F6(ZgB6S<e5?!nc@K|%7W5Bmckt^b+wJ?Cc!sAuo%O!pd^23Eake%Gs>b~yca<WT5z#wGQvtim#;9@XPD(R9jkqQOR7N8(~LX5SY{iYtiR(Y9=Y6rCX|pZhh}K`l4?t7m=PeEeRMtlKnD)RUT;Fuza^5VfHhQOMc7Bs9S8-9ul#7k%r#`n<hlzw_v1s{sokJq-kYZAdka%fc)8?v_kqJ6cQ}GfRctCT)b+>|q!j)c^iUNfFjsiX*pv*7t~CZera*Zw?M(HTxfRx)bX~@xB+wOMIz7EK3rfYq)0Q$gg<Py<E8oyDhizn%uxl(~-8H!B(=E(WtruObpQSBF&2kDHza$t7vXb5(1K#H1Zlgk(}AUHTj2Q!?z1uE)z-WJkCzJD#xe~WRUtPCT7Kf<v`Ro<#Q1}!YTx^t_dc;HNv@QPSkNH>cVB5lGD{T1m;^&yW&vSG9Zh9?fUs_ngR>-)9-HqBtGo*IMyO`bbFTF?8@6Kl`qmeT=w1OaK}@D4I)wk(m*5R<%}8gh;^jWSez{Q?1%#Cu*`tk8iw|DT?Jf<_1Ne4U~Z|@rzd41d1ZiuS<l)?z3_nr<u}=0HxrCKY<HjNGb%UH80GWxwG#n|n`azGNcX+nu=!Z?h2=V9dt}Tu#G%e{VujwaG{+8{3<3R0F!Z``ENSvGD=3K-B|M<c2C399tW(!}F;fvB*(@&MC6^~dL<Q|df%c{++WU9okq~&^|6B`g5fV-C*%T9dC}&-%rieZchRuY2G|;e+{TAzkylw6ajX7CPSV;<BJ85S2FBK*yQ<V{?KWU5V@}(v%YJUr9Z}NOtqioQA9@wAn7Xg6q&}|W9>@Q0o+ClXLCe<5f@=U`?kTx%FDDvR<_QHC@?wEOPpl{yLz3-HrxhyBU9w!YTK0_ukkJ@(+h1=j|K`5{hDo6wVR4~^LvF4&k+V%lhIL7-US5A4w%sLSA7CLJN@{k>19cV{{C*6kdZ2C#tgEuYin+GEQ;;^f!%@WR5mNQv|bRNnr%=h8gLRzRQ<{8nQj&Q_Qp+d9*0dvFVofrvbY9a0QY|7w^ry2w$>`(bJi7Fk=c^_&3y@EkFM$_;Zf5HrE2tqE)v2tY7OQ6^Xc1B&b7Mg{uH7xNOVq_&}Ul{NvtYj_Hb?7QwfQS=x@M|@<>Z^sCixTo9Z|bP&nj^@{v!jHRT`(8Hc3}G!WSD9I3g@68+<ljY38rZz!8Se%V96zwMKd=-<)5gsah;!ulU9y@)Ij^VhVh{=94>c9Slr%l0fUMoKMeltN^mRpk1g2qKH6|qq+Dn9of09g5rF6FAHZhV1N1C-4WYy#aCS5m4UEA(1@^ueM5U=l6p;F+#I(qiKXgl60<_UE1YUvf0_vq8DT8ARrzMc=&zaxXe-7baLVEkx#v6~o%bn5J7+FDi{>z}iYA+)M%I+rs2T2^%$5p%@*sXQ8-j{-3-lW6+%$><lwjI?Hv0otPYIl^X+%l~@x#M|;uyghfrPmFWu9n}!PtF}qqPV_=K_ITV<nwg~&#%{%;u1?<iWpfb#(q)g&f*CcQm<peoVZCDbIZoc^Vo|QC%(%;1%UxFf@p|jnKs8@OorrS_(Kz0WEx)s|Bay16O+7ig~9inpO{f`P#y!Q?SrpYAL0TQSbIpM|Gq3h-Z@J12zadFxudb?5x{KZ1!83)x9TTt3?uocx;L7D#KoK}La2s;h6LjD0dS)mx1zJe0zt(>VGuOf0AV*0L9$MQRGhT>Yq$DQ%4U8jr~Bj~IZus;^90xzXQSJzh|~>P{g29zv>5-HJdvikk`08@Nqeq}L4=VuQh$hkN}NkH=pXE@V3ubN3;&eOGtaG5&@(*~oh|C)MYNp4fms0i_?2W#cmSp;f+66TZHTBgGFH=U=2j#B7+`*714-nzWRq+Fl)(&R7%v2T0DJ&+0OzJ;l<PdtQ&XI94r<;qpPd_frl`G;iA1DkSCE>hsWLCMT2hltQ76+BMO7xIP2-q~BI;F}Qa7P)Qkem=rZ8Kk;!KmOWTojvtEF$fcedC%9Y;~r1<Y2e-f36E?0r@DxMv*oaw`Kh^DQ83K?Xtq;NLvEyb2IT7M?Ly@4f!n#W*1p28ca1PCkw#qSw<Xnwo6OG92xqi!M4{*x!sV>ChZLj+++sh({=V{mIAncx2kc@p!K($FXG^m!h{2KtClpW<sBsRO*64m032})`HPIq~)S@NK2WxFqbkt-6NtY?`YKKzkO=t3D;KPSO`@qgC|y)`IRoMrww3NXn6{s${*l+xs2mA?+RR#NPFAsS5tL<`U!Fvf1f?`$Ke}ZFNgWV|A2q5!(Iq}-+g#+2%~cO58eHH!RNZ4RPVsgGD!A7Y{83h`g+dayXW1-ux!74z2_Dee0$$EJ{^aa9O!)@4wp%hvGuB5O9xiWh4?uKpYy!$<3Q_H?~D%Lx`TGhdanFqNtAgN@4r!Pc|y-2*8bfaYz()hD?nm846T_Nc=bRRzic&}Z3kAa`?^ZX9v2!iL)Vq`<{rzsWxabkoxF?v_wT(iu4d3L-q+rD16-Z`0);22BO8lGl0uEf6EP4VAQQ)95^*RR$&lcl4?|({iEt1RBRUR6c#bIJh#?{+5{QV1CP^|J)i?RA`9&Fhu~m5RFb)W^qa4?r%RL7KPMyh8^AZkahRkc9J;Q`5XZuoO>6I>a%4G64FCVRCWVnKt4;)@*A4p`Jr{MPoFKQLL{uim0+2a`gcy0+{U_^6rAclB7hWF>eza-wnvI)EWA0WH}8X5bu5fz(X1m%L`5KX^VZs;_vSbI9_{PrrS+x8_HOVC8qRABWv)roB4<TnWj-=yJrzQDfd+a(K5L=W0p<P+{kDq-5IKVL*P*ad0yjn9*++qB12Zy1|g7}d0e^huK7Jh`2_axpN@h<SLikl^cwSSiQgDgttfphGgvMWjoH#pQ>UJdS%TyXDY<s$!vVSnB%|3PnQF5ncdQ3CoPCLYX$Y=2KQpg7lWxDO7*2Lkqm#!X@iUrHau$RpromGt8<gwEm5L-cO1^=LhJtswx3=gfRIP=>}f7((jrj5$ooVPKVE8xg0>kIH^MRIm!&+8a@$Z&D`pp1M=@bLnh)*?rKI+AWHXAh+r{>%Vdk?(jZ0}y30x=kYN2wl7Y_+$BQ#KhFKrgN^g|B3&N?TU2zRt2Gc9nF56iX`tXP#;p?<37oXmF;Xg;?wYX#qLxBpj(1!0`RZs_GLyrH~GP?<a=!uxG>X7m_;Q)X5W}Zf%giA|54AK|@l*Fp4R%PXlyddA4C5})Ufkv#3l9^<$L0Kpwpzy1_-E8DG&~7Kf`s@Yp@j>$Hna0x2jw4JP=3EmJ1eWSRZgrp<NaN8LSmk%X^12*m(Rm2gbB;aUGUe?GbOUu87hta?h>4UPjE7`%GCe4yLVT?d=Dvej1{g|+xHB(W*@RGlaTk*Mi=Vk4ENPD{ddGGE=E&xZlU~Rrf`%M&daf{zW@j!)44Tr~;DkV~XYBBI4g#u&FgxlD));M3QlZK;)c@ob)&#1KZ`b3qUAU5bYKGznEjcMz;q*g@BbwO^Eiz^|SDN?;K6UcV1Vo(q_fAVuvPQ?Q!pNtwWy$Qz(uG1ZaRN?cyRog&@OtV6*lekns(}w&jD+S2f*Z#Rh38paJpgkwcTqdFC4uuf#wzliA(IG-MvCWxoXUTCXakvs9VnvCcxmLvx0VY&KQ@V>G^*Wr)FYbnA`7G6Ov3)`2xv^$1YjtZ&*vwB>T(+g2nu=3fx0AXe4O=(WvHE_QfO6F8^MZP4SdG^a|Rwog}5KXAqvynkHD$>u_*6{CLbPu%>QEG<Ez$>;QFzC9B7=Zy&4MY`5K|f^+*fEh{|PHLsMdi&MHRoLIO`C#_1a~@SHqtBls8*q3UlCB~<pbXy-YwbE})0K$+YQ#_G8qq{^dPPO5Q*&JeSHA^aJS55BnQa8Fuu_LGy+I<gPr9$+-eNyi@m*<N87mF?8(JJ;ed*Gg){$eR2aB;+FK1Lg=XZp8pL^Jqvn-i;mqXGf|@?%N&Nk&}veOpclY#ijx^xd1RVgWsolj5!8lOIw=#PX_0vfUjK@@oDg_osi6`!S>+O%^AleLDz1#fQXP%ER<FjD2u!#RL;vKw_?adzb;rt{$x^AD;F40h`Hs(rrA34c9w=(N5Gtu(9Nd@2mV%^W~OE)l1@NGe^)b50|vy18em-_p!hzIINH?QMUxF>d<>D6w(T#0JUW^nt>a^_5c6snIUB;+8Hp$ZJz@M19UI8o#XxXM<*M4zo@%U|I-%74Ueh&d@NMaJMFvk#k6s7az!6)a)E7gXcjBmC_meBUqqT4M46~bw>1C2C#(w)|rp`jCP$eCoTlc|3Psf-_I&=R?m{VI&p@Zb^?x<4i-92Nkx_4n>QWyfTfe2%274E;DzD}Dc>3{Rz(!5#BN{@Q4AQ~nUuExw|GW5bwQ0lyv15r>j2>|o?#qsL=ov=NmqO)UUnhW~HMv9Q;s2xq3X*5|*1dkK2dasc!4teR4b+IHbs4Z0Xog(l^$q@Y`DM!amy24ul31~!l5lJanx1k-XX|zQY4hl=EO?6)0pz(NXw8>3|*Ej&J25p)h4yxQ<B0Cl@VRsetQ)DcPtEhO2Ntcv3eMzz@K8wnQ2dV6TjU1eo{O3Yj8IvqdnNKY<*O<~e`Ah^$4mVe*+>%-9dXK^=5DAyS`H$R0i_2h`HgK=2N=EjDJ%#_l0)AipZjhx<XHJLe4bTZUIlv`_Rm|A@qndM5c?ApCRhYr-xc|8rLdHc;L_#6ms*TI3Ilh7EW5AL66Fe#xJNsBEbtc+LC1Ch`HWYtca7}BEg<Y7g1J{2s2G0xh^SJ&qiXMh)>)n{hvz>(aYCLV=UeU-Z6`P$*7XH)IlhVDAV^1$Ij!&nbfi*7Wcg)`me=~$)P@Y&;vy0Tpb7=?iD`0kb%s*6Tdz2ILi$ydJv6TZ(-Pm`3eflPD)E8$uyQ;ThN-~Lq(LOpEf^5%XR3M6}4XF+H%HWTG=Lu1voF{kNqDNvbc4`SFPXRud`g(G&)PQ;Y%O{40z>AR`+xdLdyj6Ijm6Yt-Lo7>XOz4^X?cu2;dlW9ae*S}TRF_qE7{DAQE!b*^T-Q29A?wY`iBWq8ElPweOGYkd2iYMbK;C0+Xe5agTANBmMHkUGAUY<4y{{mJAmV}tvsM5HHQE8r>7Rt4ub7?wqr4kGYvTrH;e3<YMbn>PrWwhxMv~gVppqac%ce|p;;m=>k?h)$gp+^Vu|_P|{$E1C?OoZAw}a*Llb3;gIfm6PS}TT|Xom!c9T~@0zV?a{16Oxy%@poffg5_eKByhRn!5mp_1XMS(Cm;|?9fzx1zPWSVj}5~y{ZPAE*>H@_h9Fu3oqdWYZ&R4Cma;7ETLahsZ(d}s!=#}u_nbcvOT_=L=HY0{0WC+cVg-cQFGH(Jst1YvW}QlYZS`l2x0c7q}KevD|?(hRu)q7<T?X~<1MBH%0oAR>;A}md*Zti(v=5aVYD1T&uWq|QrpOUAnRU?m5lk_-`vT5xs^HlwOhwWBI`C<+_*1fwzn>%k4xGB@g8@?GZ_n7r^bz6)a<!55ypN#1qj4b(xY>H%xmEG47(h8S2PP{c}=R-Vgz}OUo5R*91oBtjvT16pViaeDQDLUHIi9Riz-|e=UcukI@#rTQRoux^~3iCnL<NA`bn?a>`$RpW1G@MMm50F-k7*PUQ9DjMaaUh7EMO-d(69?Mv{6Xj5b(N+LhqHbS~k7z~w=Yz2ykZcr}M_o23q6_-O{i6T!Kjb{-~{>>h4Y10LkkbE4=2e;RF*5rJ{7;*q2wO@@!7T#GC`zlqyRWPyIKtN1~%!4y)nIxkt%FjP|>TH$lQgLBW>!GuUIRRQZ1riv@T3&=js0D+8<cy!W3lj`&B!fmM$7&iHp452aev<T&lSd%eAbe$1I;6zQadEvDTvsB>o@?nQEeH@g(-OL{$Hm<Jzpwa9ZY#Co>uo%D!VJz3d!Gdg0-aSpTUE_!a;SWUpEDrEShM&h4zGk~H_#xf9T~$N{GT6t~j0ab%mNYC`&fZzToB66%w7w8IIso}62G#C^VY9I<zmDH~JL>-0n+7jr(I6IfW~+@lN##LK8#}HECeX$={)c0$3f0%UQG#cZg^$bw3oYl6WbSXD=FS!wqMs{vc=`DX<~6|^AMzp&=b-#lG=8i0rRg=MA-91+0UUO}yC<ukaSJ&1FGKP5C3kF3`HExEUQpQ)s3h5AnIhvo0BE*|f_yos@j(jEfX$yul*N3j?@NG*VT19@yA}UVglc8=obDz2HJ0Gr5_C#Gn*KyUy!6aW$x=!xvSr>)5FJVX^n<`bHS-&%jHykT!0gf*Sa@ER5n+WSN)S!((2)wW_t%H5c+U45ru_kuLMm$_e-6$PVTt7{o)gLovxG*d<j`EjTj{mP9qA{myeiynvmG{pQD|g2P-iY#cFMkN{YR#@rSl^J-!1KEEId8IyAOEoad(3!Y#T#7G<P-3^-Oes`oTZwV+z9s+3d11vOHrf78PeiTO4#nF986Yv2*upi)Zc=a)GgXAk5C9E;B>yZoZ&?l7u(XqpeqhgvK@mD8hV3zv6rfhiaY|s02Yv%`P+5Ny*lii|))i_?7_l6Bj)J|4_4H(vo-6$;)%3Z<`NG7bbJc`*(@pxTC5pJZnCZ_%2uJM72A6^N>jMu+gfTn>UD2nsE9Y*fbWheyfu<cH8HnD03DxZOEzX4U+_&fQV0nmb!6|%lczWY9k-vk$g(Sn}>Dy3239-x0iGgRI?FE=pO)HQzZ=Z^!OJS;jPMxS7@{c!PhOa%K9Z8R0jhr(gDi2=pHZ7igI#;H0Cpj{yB=*w#f~Clp4ZH)kG{#E@q(>5fPDYy+jhSRvCd8Tw%I+00IaC!vU%R7)ci@&b&Aclg;$apUylLE^ADDXmCiF$@Z7)D(bVWxWwF_Rma0x(Ey<k4G-$D`3?;Wcs*;z$PfOo9w-`^0pm&3ram4Q;HAyf<eiHc41L+FL-hB4AIo67=<3?2sSnBiJ>xn#*`bDPKE;X&c3!BDn3&i~72Qfto=Bxte6Cg>ZPl@1K?DQ@HYze_zYnU~8G&pOVzCL0OeJ%ZlolAYT`Dyygi<LE+hjMZhlfV<(73objbq?klh(C{lKfD&)rnA~Z^jj_2pwo-<k8Ylm~3p6Bxv_>8#UGD+yn1Ft1v-GE?FoM4<Jk`Dyq<z=0ZbLQHdlZM^w3n<B}<8L^V*(aV~gJwJm_NDp~~kq-P<d&6`)4dD-B7D*aW?jmzlD7($VwU_qj34u!}9RRW}gz)9&BV^a_k(wY<!@`SVy5Qg-CMTL*1?TXaJ`JhAxLGjVFHj#lz5r_q9lvMx(W#O#IX(ro>0WDOsI1D5qLWB#bauHS9U7Ux5Mbesyi3F9AM2Z@y3)M_I7CI74xSLQ6+9^O`0yM!f8NgweYMYc?$y$xXty@ha9^3;<!UhgNc(Bq@CJA(eI?Vyv3UY3x|K_G&iMqvdjD)0F8idp&iIivnL83uOrh*bAsm$w76;aSs4W5ps<R}aHi=`&AS53spgpxaH78+av3i8|qOoNBA`fN1b(IpZlwmVZ@-p0V_W}9pkG1<c9K3>er-tz9e<WzQyYo%^4YM&=$?D3r$Hoy8JdusMlUajgJu}-G&H<>dL=7{a}$7jwoQ8C*Udn(6nygY<hwpJ=cbt=Mmus@9;?k3j=SJ$)EBvb3I)@c%MqsciFArL51w;45+L`Txl6KP#a2w^z)ty@}n@Q&QssM^ic0ir>v1<hP+{aoG2>TESRG2WvpWr}?#HmdsR@1s83UEK@QyE0yF3^3F8=x%gng{rO}KUq`ZpL>RXZ{dKo7H+LBE4FrppGkS~{~xo(8kf*Ao&6+Bm6A_aemAdGnVbI13MemCVTOyoMVS@X{nfS0I0vJdEMu`voC6roe=CT+2SwV2V3xScmi8umR$TV%#>j1C@G-zahwjFwwvB$Km{NBgEA(ioT)r4NT)HYZ+sa&wtkP8FhMU+GN4*a@DH-?Onry_2BgYmqTrx3MhlrV0`!zKxNHaaF$Z1MC+Lc^JMh65POMsE<xYp7_0{L*%aU7LkLIb&vmLOr+I@Owz))I)?)soh1P%fi!mV3B((75nnt-mh})%66YN=YpOOm6D3RcLiZnAn-Pk|OJTUeGS4-k8tt=db!|cXj#F%wK%>XZz>xN*B{LJ!K~!W6JQN89^?XGi6JyQZy(9U8(HpfQcB<%@{v+QdQq7I#g|j|IF>1$rvK{N~Zm(yxyOkz1+;1DOMFm&f_m}>w~Y`eb)Bf_kYi9MaHfxKlK&AIq}N>I8ILAp18AJ?wHh3VT6B_@5%%(KejLP?9A=^Vg>`*v({(a?y$?*u0&k!m8sV=?y}~eDUnQ_KvXfEDMM%iVyzy9j;TyBrwIpQh+QXOFt?YNo(|FMyPBmoDz7eWUJYw%Ruf_VYcXfKa4E=AnV_V;%;)81`rh5j6rXLfUF~#tN9|?{mHU+`bC#OPFdk*ZXN!-#(l%RP^yPidOwG=`b(I}Z1>2O5hllp|J5$!}D>rdhB_}V##esC!)4CFIk)f||FCF<4)wTs1nPvoJtlW_m4nX04n0A?9y>_8e#+8aOU0Frishn*f<Vjp1k275S{69iKEXk;L>B?0M)Xzlxw?ypHH11MdTvWXD5TQvKK2t5K)F6}%WuYn<zIrwS-fAirD4(cNMj!}UA~+&pq`^#tOhbV(w=xQ3LPbS|lk2Y-RsOB2Zd9Mg%y`{@J1RmxlAkkIyp;Cds#KL}Reqv2ZZww`Hk_k?QFjn|fP;Wuz$h5Fj<`Tv1MW4l)q0wbh$4%mSr(dAawJW192N*5PnR<}_7F;xyF7c&his@vh0+X{OUoRy*G8v80pfg6I?utxix?vZNk;Yl2?7A^CguZmK9D0Sdor$wz5px$A_+jsKxru$5R#m-*lf*tuuw=i3ldJlPzGoMCqfgHMFNY~lzcP^1`-YnILJ^SKptpfMX3o&o%2z7K3&mcc~Z~PL{WlL!HC78t&rhbED7<tN!qJwRSl{zxe8vPLQ35dqWcO>lvD*(p+P8pD_}~20(^8zlA*++M6YZOZe_Mx%>kMlq<s$*9}m2@#?cxF>ZZ#`TvQtSL`dz=>VeYZI8O`dc<`iqpjBDX(THU|Do7LuiYS?w3J1bW8U}*9Noyu;lF=mSFGZM;#HbMi(35tx%*IButh)r|K$C40&qOjn$)Zsfj>ScR3kMH}gQQRNoI|N#yPEj95K5Pef?j^4CnM)!R&-XA0z#7u0FyA-I1pIKV}KAfCLZpN<di0j9102zhxF`R&COO32Sfoum5xTaI1Ua>$c9Gc5?w1ufC!V8Cg~Uil$xjnmYQO>0dxT4Pyiepl1&5>c|;`0K`7S;bRvt=ijCyN_$(T!pbmmY8UzLq49I{$1`rScN)q6@4=nBjsNmUkxkZ*@4u}OmS<Nkaq#-(g;_d;C1mSleDrMzWIgXvvzY!&g1@g3A|J)r8EtV9bVGQd-a`TD;F7|TZh`tTM;R6+TZ6SD>yR#BuRN&)HcAdcj2k))=NR>%OFL6Az6=MwUERk5x$r5UemOOjJ_6@`Xe(}IRpima>uzJwTk4<gRc}43~CBvPyH1{pubK$DIyJkC6d<Qb87n8f6;<jwck`a~|_yY+toMxYVNj6cbHKURT#14T7OSSy#4uF~i_tjQWtKVaE_Z~9_R#d4ez^-uliF2TID&r#PBLx<^Xg#2l*?@C>^(|`oaQN^9hC2E<oki}pGbE&G21c&@vf1jkA&zN~E81DRHW|3&!x?C>RrWi#NU|$4FZY?}tg{*$o^1bb3!?M5+G{4_zrhw6n-dZwbyKKH<RI#dCU=P$1IJ+(_WLE;y2Q;cs*>u4YgZ|CHCV$XN-@IjTZ$0@SyJ_B|Al69PQBs15gv5ys%U3~T{%X(bXB`lEe2OHRw8I!Eo!W6Bm~FN;8t7Wa{McgHWj}>6ZAt5;;Q(S{Y|dB6YP6npenao)sl>!_d@kC*2*1N*GO4wQiO=GC$M%PF9fvRt#w@iPh6O#VrGIx3i9GpqC)_vt+D6?+!Toz^+f(6m$H$CEbR>Pl0Y0U4uQM>HH>u#GDbmj`@Hr41=|O7Ykx;VMVzS;cGsLc6|HmR1Ds<oNr34*^fi*68-SCmaYmrH2vEY$RYB|FBDl~n09*w8!MS{knB_w-OgdCg8*ufuz83SSW|T`~&8{MOL<|ddh-xw(YuolcnGj=@n!4#|k`p0~niJS3g(a*WX4ee1LMo<OqB_q<X*RJ}_ELP2B2dYdu~c{oS932=7+kRauNCbIJ|iLS0n*`e%KF7vNjTs)5r$=UU;MAj=l-cJlUkNUWc6!&4h|pV(t#9dXuwhem1>|<<HeNDRa**PXst&RIWVit6(4QH#s=5XnR!`H_t*@W6^x2u^ldMxO)E$`sYJzEct^uy9o7cJpoWLk7S0Vo;OMYIE|<jS4{}t*WA`5*jO0VQwjrXrmL(*nuB`ww1S^9<;6P5r6xokIU3Q?tma%(fFCvU&wGeWCH0w1xjeaXhk7x&Y<@;ol{a!y!r+Cy=p7s<<;vf0AY<pQ^?z}+L>&3;SKiJDp95|$8v|8f8OdG=P<i493Fbpw~r6^e1rGL9|NoygJS!0p6;;=6thZf^G@=`nwnkNT{po_Q+h!J@V6p^AE@bx$3y1ar3j0?YI<WDXOCf<o2@~<2;E6wJ>oSltWG}~JneA#SkB)bbbj1nqThJq7q4Fe03?A)>5ha?pELHVf3Z0gP>q6DebDb0<dF!_pYnf#md3tq=@(q1n4sL*e8jQ2D&rUU+m3FgeG5%dX)*hv7+yrjMV!Tknl{eED|9)Joe7Lb+hGQZ^uNc7<Yt<AzXl#+tz2rq5L0N70$_H6zI83@__OrEuEzK+MDrKPwnbo#}VoEq*FW%uCYOd}>~W629bt=f%1&!@~-^V^W8*eP;_P;Jcn$XCi0_Xd;_3pfBwF9ZBP-pXJ3vQpMM0<m5wC?y2;d-ED@iZj{)Zl#mxUh>8!Sg|Rb0B=cU%5n)NpRWKs(CAIL7@6jZa}3*iX2vTmp$|isudVG!1Wja#?Kb9A^(aoUwruWkVhtNk%esb`*9dK3dBht`A3(N=X%v@DUAf-{tr^WVfM1BLj+hsyz{Ex%%h%NJstz4Corm?Tkh31QC|4;U8rC;rT6xt^PX?!V9m@f7NX_rsg`$cjDwe#auE~@wx&#~4K84Au@BIG#piTD2|5;?UFyVN*564!l05(eWDEjzYv0(`<Z?a_vTX(L&P`L^<)i-SM7yf&SAfVg#vS}g(;Z0jdh}q!j#S;RCKk&#VRF4!u#VRbYJ$m*&z<#0Rh%su*YBQKB%1=Ycwx>0Ne6}aFkMs_l-C;WN+EWs&XopV3pq#O;7*VeZ^D;6ma|^7aT48Ci&`;>X0h*3u<T6pz1A!E}CCd8U5X+(c6Y^6buHzvf^j+K9N7Fd*69I*P*^vJ#B)RcRDVUGhRw(Zm2So5zKtw#+#aEJ$7N*bfk9t9bZ)WT_a!u-9I$xGMKBAj#Aml6<%ns*}VS0CVL)iyVowvtIus=d>HI0VBWtO&{ur5R~Avp?-!M*WEbRWu`sM^d25uPEl!H(mU)>gVK2xlhYc{uapwfX&>qp}Z615ja8wDZveyoTux2Z3^Q3hO9G<d#RJ5CW9wprb|<;t9)EYHRR4E~fK?io$({QVBA?UlW&_VD}f~zxB$4*ON$C>3n&c2vjo36UEb)!$OR*Mw%&HVbh>jijhz`*7V}V2s1okRe{ycG#)E;Sj7S+wpIQ-W=9yr3!xdpLW;hs!}s>bKRkGX3vJ2l_yF8?Otfj+R;ys5wlL`dA#Bhn4U-2DWEBsO*^;ax)P&Hap9l#fVimzz%dR-Mu$zL8Vw)nWo9@$0?DZ^_mZlCxS1LxA)lefpF5O`rlBmFCgordZZQpE-d0%@J-hhddWqeBa0D!Wf{WZ-d{Z}nkj^ALOKX;;d6ddRamYa(rLAm^($A9geeimo%KTBf&w<x{K0ERF(82-SmpMI<H{COK`Gc8nBQ=9Uq);YgVx=wa7K`e$b4@DN%aIAtNOKeAQs-!3!#p*a<U(`LFM~@0Gg>N4oDE;&e%*|W~6jBuB(zFxYp~=M_U^^duE;a31=0_Qi%~+x@5WB_)GZ_FfF|9iueB4cBm*%Q;H^@eaONCL91r-gWWY3%s)_{V@*#b3McTJneBV6GUwuIPfo@~W3L4tP;f(?J1FjYu?mIM(Y9>=2Xj|1S&(b5c{twAcdF-VgUlTeUj4G}@fJ&ibN=o%B$ES|d&4k{we?x)!VX45_1!Z6>Wb$-*DANBOMw-)H)8^zm(N{?9?$LPDv3>33`tRkaC0SF1F(%W+xW3%{PkvA(#o7a?pCr?6)x{P|R`BfMy-GXxqaRB0)PZ;p;v{ll>{+L*;t6Ep6!osEEMkJxqb5xM|qAw^m59ujo-onQWwas&-XUU*qDU)*0LI;m1(uPN_gGBg{uY{0CrwkZAMQUx<lU)TqZvOup+8GzH&@)|<@7iwVJq@gQ*J9NQ_L7Pg1c?9>H?-)x1o$aXQsJuP{`f3SouMB_iNjzzZ+Ckq{RlRxkin}xtu0L`P@1crpEoguz&YTcy<7<c$G(I6k9lN~JJw>Pqg+{6I*U4Y?iWBJCR!`e!YYzv6HDZ=Q5ng}PM!!^7Ob)N+{e$|UKN`Jo;#H0>^PY_2;Vf+iA%c~YpuYhvv3Teiv;MwNCtjJkO9wuU+@Ff1!*93xbm4RN7lPUG-J0X%a3rCxh1=bH_h|G8k{B?JNba%!?AkXjol)Qw=-2Yk-qY^izC>?j^VinX8b<EkRd#=?yu}cxlTyH&KWmAp5aSLH5RI_AW-Sm9SR0TL#CW2n*m|FYoS__hf*#fI@YMb?WLO@Pt<dkwm<E*0c&J?b+4(~;rIV&1PVQ(7dp-C4ht~$rEbb6ga48HkPERWVxj{>D-;Ac6lYC7uWmE+1tj~4ImpAjH-mdRpL!^awo|MB&vKqNM+=h3E`WWSw>c>cM>~&$NY~hF7Q>0bj8vBKX>DE<gOc#vwCZae6VE~YSeAmskj*&&Izj!Dvw_%02FRm%1d~)K>I7;D3~*A80sQgCi47ow?Eik><v!@W7n3>gAwb>SJ><CEa6cHG);SzOI3ggBe0*=JGXEhmQa<k+*TB#3TqTV5P8%jJSlD?C$UQ(GQR`l*3IWMFL;;h`VZQ-3au0ncJ|D3w!G5uzTpr1urxT6^5Gv{-`J!M4NEZ9by2?whu**v7TdWJm)RLKtWCxozpya`I9qy5_bH$GJ$=i|77ZJmAc~Kf%*C28A-(SM!1KVx@#K0{+xI*a6C2L(F@H)Rd$083X|8vQN3cBp{=J|`AHG)3axUh_CVZ!GQEGfi_?DQkx^#KLSde-?c(14UjkT2`9je3E-=n(ct!4QQqkPf6E%eY$6CC&V~&`bDSU5!D_<h)fQRqlN|RKjNxAMD?@{=R+3nc1Y+*x;^LgL<M~_|4f~2SlrvJfhL<O<KcSTi?8e*ht<AEQmuS7>ltD`<6Kc?9EWk9Ep?08Y9BT3m!t+-z_dOGs1j>*O$9`Be)9a4p9MUz)8AWbpR?@)~1vu;ph4<?cykI+}H!zlz#pZpulxvfhKtD9>oR;i8&S7L8deSK{DH=sNJdcu>Y!q?0~s?SZtQpkao)wmPwkjmO#NebeZI2+Z>TY%G%r88u$|P|Fl5-XvX1u9Dij9ZxK{s#6xNyD#E8n=ip0`;vI8t+Q79hMR|n2@&o)Oz{l@BFFKZnK-V$F0dzoNQnw_hGFg`3lD;Sg!J{cE3kg(|?o_ryoPlm7mgCX$m&gjC3jWWG@_+csvjY=ZQGFHnp_DT7X{>w5N(1PT$PUfQb&NN&Ry)olIoY|1Q#umo<bc4+wqnq<FPv%>Tk=|h7_-@BTiY;c0t4cf&*S8Av!DrkT&4RoV?^2IVq({>`d=J^L-hzW)c^rD4RE4<fVw&v2r`u4q^jyG)6-605wjG<ozU{0uU%SN$^o~W`kEuHjsfPYu``pLqo*`!LM2?k6OU=@9cWy&N=s*KHQhy=q!u$8-hQ}If@j^dDoey@q*wGHjlMjr75xh8kDguvy#@k2t||<iZKPCS+~gColl8t(p?`smYAx!D6S6C{gm;x3&sOMMO_;Iasn{U>ncW62wX%yQIQ9kCPq|dfY!J`U*GF%(tBMGtrxZXGvk;S^FS)|^G7b=b3dGjK(tx@<JP${EL<<n7so`NabaCIj5+T$Jb4(HIE&EH-Okv{C6f`a2NV_^YHl);aou_KpzpeL=B05NV;rUnnkbMQzandooNnEKL#$Sgg%sjM+_U&V62T~$GM*Y^`K&<DnbyZwo&saZx?hxy{szNoJ^!C-WbREd*cnd(yY5-VFKv6v(tYiEO(tC_QaZ;=3Fmj0c+9o)1)hA!{izRgzGv~>_&4!Yq%Y|Z7o_#(X=q`F{0orY~l=$TzoCMEAnV1T8+#FA;aj;!ZqGgtfWiR{652@?NUJrv1=S|E@5e)a_cV4W{1IcQb)~TK$QS@f8wo@5HsV>@uK&k%(|6_2)gtLN-wNpXK3#5f^gIg+AcyCGHyq+~2$Ic^{+#ScAvvl@CTu5i;e|S`l3uL1n2BE0E@`<UWs)isyDJ?tEmyA}6tXaEqsE)v_e*RPnGn})WVhD8-j~`j*GL`W5igNoZ>xvrb;~)$Lrt^Tq15P|>C=|k0CiuRHGI(5A*Bp&Rkmu{z=%n-bCJT)Z)*XVVXA74e_n^X3BMs3p1jen7Ze}dA%`k>pyV8ZHuvWqFZQGOwJb*s^W>B-xOoe_>`2-vuLAjwVn=yp`U#Vu;%>%(KFuV7b`bK3|u?BzhQgB3SF`#NgJgJTedX6nEq%~}nDDOQgomb{5Wz%-=CeTaG|8~}KIKV36nNhu~uf|!{PjVz4rAR#%TH((O${d8Lj7)$S$I6D5Y4U{{N&KC$eKIOLh=%2&129AkkY!y8EDB~T%wmIqfJYgbnfSOU&8Z|YD$1^2d<!qLr{Pxi0nBz(lw^_I2o&rWe+&rV1qh@O(ZToPAocR8pSr0^xwpM7AYq}&MH~Cxn6DW;Wo%@SLU^HD$Cye6`xn2}>t@JffqlB=MzZ$amz5I>`rG)L5E}|u9@lXn`6f9cUym~fb9m+rOsaq)2@iYUUIUt!TDTY{Pu*{i>VvZeEbxXelSYtB{SVG;JMYQc_st77{c~57B~8DzEjlSiGt88gY}X5^GBrW&r*7UbTvkU4`<^W4;YYrSS&RO(4h~NYPDw{WChrRxuj}q?*umy2OiFdJ;q-m~5HS!cRQ&t`1(INf3<7ul*HokPBR6MDxS0%T-Sz4Z*g*w17FDF}N@Lo-$Q7?yadSRc;YcncJ50wX#0F3LN^PD+IX>l4faMgpWqQLjiJ1pACc*VGnt%X8LRtYXT%b!>zNQg+Cs4^2qR(szImfba2y{{*UVh=!e7&0DO5SioZD2GrF63zqQWvVohsOIDaG{VU=6G6-%9+m*eTq`26%QG8;I{NB!hv^6+XZFy{taOFvQRhz;`MN_9w_#8+*^!6luHEw<Q^pA^@@fGChOY!c4S8m0>k5WS4(EjeIAoDc?rUzutc&xcQ5pghh{a2?5tHxP3Km_rt&RpOkY#~U6mfQCSn;02aV(;Wpaq03)os;Vd7$=<$$mcd#Y6FvOZO*s7L!CKYLrfXp#bZ`X|;~tk?)pJNCjSeTlq(FzQQmgAt6=X0Nx&MRp2bf0y{&r`c&6iYul57i!@oKq2751F7QK*d$D>CBAn4YMEaaO}d&$Vk8+H%C`O#9<&+bhpL^NvPYE&Q~NvAAAmqu?t}=qY@&!GL8vIeJt$8Q<aGB4lLCQ!wEBs#W}L%-;!D6D`Igk9fWm9VRpD5YSw_|t$l9vRpv5{*ah$2@+W-_r=Ba`zR|0BGnhP=Tx?0g*{Oo4-+o)E5HXrVk>$zeZ&dsdQk!<V~+4GgB-^#*vkI2mrfo#dHW&ZqFLpj!-#@eN829*+sofD=ZwU_(!h3c9M1YII*QTo_X|4~=3`aWruz5s7km7zSTa%8kLhde*EKp+H~4S~fG6To*ls#FNx0Mpes_>K%)04HSb#E+~AmhI=N(M=|7#pdSELi|WcExzH1j%Vgfvi6)whQ*oD<nf8$mN+Ycp?)P^hzsX}wmI@gU6-tJEzsY=lN9(O&su-*MZmLLJ&v7PS+y0rT5DM5u5rRs!d?UQR5<ObBLFvjz;3%7fYB9`(;2(ituhMg1Z@(19Ro7|=6O6z<lVK&AxALsdEMMI4P1bZ_^!E-OSTB-mrMt<gQ3iZE__$C;Y|)XV$oVY<NoKs#u;czVy=}-u3v#yUmt2<R{t`Evg?D9{5lj?SDSwg<ksrY9XL5cO3PE*WYre-Ne~B+Ip`jQM(9DOef;yN05Xpq?6<TGROKoH6uZ#6lcohKmy)Y!PWl7MSmS|R+}GACBugD5N6GoJBiThTtX3^IGe1|HsCOPeMbc4$YN3*AY)W4gSv;6>{#x-&zGb;!RPWFivf*zl`CmY6Ibf{<ekC(r0r80yy`(=A|G}ElR5IuqXr0qZ{yqW~k3&o!_-0OjscQf@Ue3=Jwfkt3n&STQ^P|$pyZvJo3S@Yv{fmVzeOzTEJ0m29GXa?i@v|&ABBT5S_gKJWEUSaGvZtHB!k$oB7|`KET>8-?8nN;7fe1zbN(B;hQl~Oq$nx%#QHPh4{`b@t2xl?Ohf>iG^)`Z_J^CIA-2jZcnj1^4^UbyOhw@+aiFieZB&CaB@jH&4DGfK9%dB*5kRt|sfPWc-9N$MHSt~|>5Vb*t=|B|@8ssml=73n&d2;t3*C5}M>yRcRW~}Yj9$cm@Zfi^Q_gnCa2%g#i7d5pzNOQN}EbQQK#r&0b62c6+q;uMaqgu~@Dp_Vz&7@Oays*V=JJ0^T(Xtez5I>~_p2atPX4fdaQYDPMp}^wtsQo_^BiKt76sul}k7;n<o~Uq9hd>iZ-3Af_Sc(huJTQTJNZ>0^wvbg|GbcbKJ{s-3pRSnyc40sdkLwMNmT7s{fKs-JMX+{~LAOzYv{|(=*&0LKDteCYr)7_FJ`bBtQU@-w7E6~9Ef`r8OFF~Gqz{jA`T_z?o}Sh!ia7+T?7*O163J5dF2hX0CO<XjM6fyFA#jcZ$@7-eQV=;oCDk5tMvVn$D|R!l43Xe)BScY_3?YZP*s*LlMRp*(FXw`ER1>t!#*=X)q<2Bn@$-}##LRew^H5V+*E!IP6{c#Phmdg9N#m~GUEwGIncnZ}vLn2E9J@LsLaTzj7GKveKsS0(`NsG$MRIP0$5HtgP3cUCVPRN`=d}`?U>(L%+=KNo*n&QnewT^bB4`vPCKUmZ2E1+_G@UT@j2HC<fnz7bs!Uleg&r3P34QRbJ|!#y4%B>5g!s-c)Xi#1UOY+r94qo5J~G882Q6~}0Qd*&eLCTaB!m!Yr%#IN0G8<I;8a*-kvPceiz^tU$3%R4mT6}m?f#K^Ed8!4-Xx-S?e1=>B$A$Sg|iI>i~1xq?}0@rBPzH!q@WRQ_bZBL#_>xgLSIR2KeI@ldI+h`JJ)(2q%VwIy)a~0i{EdsF`g)#x6w_euP7TqQv>1qYB5k$yj*zT#UN#j<l`3@&MgiLX~#Ole}$(h^a5o9vw9VCFUYY6d~$-^n%hlidIhx3=R%W+Bl6BfG=iV!mV1Gl8H)91ZL>{{C(pY_Wh1P8$o0fyqPK3;q;CK%w3kMQMs~489fC-92B>MxWJN>p21>6&WH}G{uD|#XWo&sJ(MOS}EWR)6yl&>DC*d8{h~l{tm)^xgbkAG*5Od`*fWc3C>B*TgL6B(?fIvnrJqo^(a2h5KtDMgZKE>pf!dSehMRCzu`o*MEy_F7rYS&l1ShFn=E>T*%)A{y|OA{}xYeSGSVGU6sJkbC!GROICyp_QLkHZKRcw)4XJ@2HAXI=&&4NYtO*?{SUmO8j)qsfSL<H)&qfmFWPPD`Z7sD@j;B1hUN(2y#XKm@rCX2B4xnju`D*=TY}vtpwXE}-p5)k;RB&$)WWV)sD85qc#cH5Eb(=SCP4DqV|0N}~wSO+enIr-C$$#0+V6JqNjS(!z<&oFQNB@%VZ(Vnak`kLO3)g0cIxBi-GDyni~|!_p9@H^WEUrstk86CN=<{QvAAf@5L2CFR=JndEN<93cL(&i_{1jOr>5)}c_d=##|{5kOOI_MSqf<xi#}s7OV`Yb?Sv`0xf69Q(+#Z;26Uf!fLlxmBaec8lwcDevI4Uh_Zyb`Thz=Z_yuIj6!gb8v_eKXS_=wShi=y!Id&(Hw#v>d(0WZh68t!Hj>;?9ghmT2tE~r!}gA;7H```+j*8Kpz;T%ygWd6kzqG?*c^rL@Oa1g$9%|%&4m-UsW9Ga5r0vVPN>|vzrLC@rFayi8geny{5u_3iqi?;q8h$)IsL==}@9(R2zjg=XdQYzvF;hCqeWJWHm~`6>a;O`PLtEf-chS9dAIYGM)R<j8HS4i#V1_U8b0QKxTnI&ABd_Q(tMv(a$~uW8QkRIZLkTZxLZHy{Om&sE&slL1xs{vQnT(;CNohfw95;ifMuNr3N|)SPVa<i(a)id?Y9gBZ`ds+_A7ik!~h)8{fWt`c_F7Q{Z74mB~8drdxN9WDG!i&*EGo=ZczUl#LSJT!#AMUP*<8I$2lJ%an)<tDGV?UVKI2A{M4BG0MQ`nD`-F?q#p32zvIHpP$tI0fSguMU7@ti7AMe3|>g70-({!mAhrIfqX`(2iZe%<qRnHUDn~3#zC=ZHCRz^Rb(%0Y0b2PO4P*TEeMAO`<0&8zXZTUG@4LURYmn6rgS#v#kFo2qBMj0&U!D~Dj9%D#H<9w1T|oWTZ~=TLZ{OjOh9x~`@_;<^rJY}Ezti;OKo9*G3coMB}J8;kAqKPT9?#W9&0%EE?F~9)8k6|yoib}<QCv#vGEayUTK_CpHboK5z)M=lh}&=;MZ|~(X&wyacmb+1Ra$?`I;Tll2miggI27H>S0R+p!G&;-U6n%bVzODxfh_es-fLcJYiHSS62+AElxOG26|!vhls6NWx;_=^YiMtN*KXiL<SJK`N)jD{}T1k4c%WN0|eM9>XbF5A*!2l55@9z`*Yg%Y$IhYq)k5(s<Bt7l`TjX0i(MiN+kTLtCKI>Q~N}xy2b?c7IsSg#k2%_SiMulX|I|A8J&wPuWLnoj!1zWzk3Oag0y05M)YMLQz+?m9`<xSn))*!O$|Mf=WTOC&WBy<I6|oG$%#dr_5tjN@Fl3N((@bPFY=vE30~5}7E4l?8&tGC;gv%BK!h%xsX%-%NDwxctVX6c#W{I#pY)tOx9q9qOFIo=n2ls&X>=R*gKtc;1i08M8{%Z*6eO+8z0v4VVi0^+fHW17p+y<heeY83iH%V@3pI-3Fay9wgOouy|KN5rRczPRwWWR>NN2SAXwq8tqe`{iBIAKOb-}vfl0whdsB@!k2s)QCBltfKC=>EGJ1S>*y=Zh8R6lbaCQ01sCh9wtWAPKDCJX#ccr{FilZu=O@#W&q_{{38GN;<o^e5%lP%g)b(Tfi|QW!Q1rpMjX0N)EsN@!~-QFQcCKe{;UC;NhkP$yuKmZ+2TyIhv$HW{xs;B5ie6b@KF)@Ax!%_{o2Y|!j%dxZdQ=kg`Y2XXiU7Y{Q(Rcxff^aH+arj^s}1jwyQ$Kea-TgxAIe28%2&ID`PuYwtB+_K_m^;tET;3jrxqLAzX&TCB-Zr-lbT0Ao@hP};{jS0rTZJwYbt08l*ut0bu<N(n49D`<PedLC_EL_m+)FyfLr1bX;xSmXp<UGgE3SM><OEDSbC&)BxZ&2KbO#O`P4b3!#1LDBku2X(KHX&Ei=@C-Gbdj)BMBWB(SVI$u)By1g|4((vr??BuK5|xO`ti9Adi*L8P2c#$1;G^dQ!7dnthk1@Y$@faxecvCRcBu)uRZZ12_F6q{7&L&;7P=`hCwIR>eh#3cRe8b?9;zF8zwFA<#2Hd2)j_@NbC^RS5u5T)~DPDQR27b3Fn6EV8S;hzA#q`ghp}}6_}?uGw%&YOL!K$lq2<5j|<k{>T8b}1`S|zYUZb{Tnzz*%ZDwaa-GEA;`M&)bYq##1~comj@vA`VDhR%rqYr2^)D_Gd^|uti-8QH?MI(jCFPCFOs}Z@i+YnZJ(P=1@5RI-<`-fSQa-di!2&Z71&`R?%tbg(;}0vClGC|=%&-ZYRlk{R34EHXLg)!4_Re*JUw@kiJ?VtEr`V~#n<qy^j2Ou4$irx%rif>IIJ~9*(Xkksn4k~NY_((M6ngsD)OF@tJn>2A9SbWqQkkg~DRrPiH0>?$LZvMb`(6O)g8Xy?OB%DMq|&j_7W=`#l#9PmJYB=TQZ7vX_;nkN4=}V2Ux8}XhlF49z6QXa=NCv=RQ*y&5AQ9;PeB4W9rrYjGDPjiLLNHJ(<U_%E(DN5hLz+dQk3Dn<Dm@I#xXM|_<}VS8yON34_%94r+!NRp!Bqs<SRv{`?KI$Q(KC!v)|v%=V57jqV}Y-XE9iG=#_2-V)K+owI2-l@>RL`twnp!RM%igZN}{>>n`b$C0!KWENAOy*Qo(i0y0#)AI}zqobvMMiXRR>fr4_v<9#nFy8z?2*XtlDB1}shLron9Y}Ov9NNlbY{AYCy7yX<A<JVxTCmahu`kFd6*73Y7jn}wIJYyb|Qml@Pa#;F6voodLh#Se#H9CAbVb_~wks;FwPisnC0zpv<>#L;GR{zyE%-G;lzg>4d$ui}L2tAQVz0F0VAec`h?Dai6=y@q%bYX}6EqL@Hnwm^VoQ|5|Mo3G%aTzNMcEcAQ6wc>YlH63!{kOoFru)|(i!R>_X}<+Yv|`|Cf(5|v8&69Oa>kP+92lpkHCm))!3KdtSD05<%Bpn|vEW+h@#rOww7M|lTj)$)saQn^iQx|pzCiroRB<PX>$|;)<2ma+CYw5lM>*l59jyNY5UT?9h|pKHGvT;^&U{m1;pq7Ys8}`QP0`RpioKqM7?kF4cePed465Z-y_#y<A1DH-dAq9YgUK`dP{@-!w#w~!kR|t+!5>7@mmx{tO8v%40SgJf0GZ%k@yvG|`&gMwq}`M!L-46Rk&5qm2BeVp6}XlZ)xX&|y=WY&L_@z`VcK4^af~>&qoM!IhAKvMZ^_j&0euE~WtM~jn)I4W98E9|e#TVn;lz|-S8f`gW^RB>qkE>4%rQ;C2ScSUESpz6t+l{0YUxAgN2p*>mD?qyjmqvDfO5!Ojv=1&27de=iljy=UGe5*LHa@SX;J5LHk1}g9Ff<i{-p1<SOgOFBLx(T0u#Ya%9bsM0#~WE1|2#CtmA?X1FpsAwuSDo6lX6srJRHZnZQKz6D?^r<PQ7Lkmt)0W}K{J^r%M4VFJb+E-0}FaXhL_t0HnuQmws!pai#nOt3naQdkY=_xyL%--B~Md9N`5Pk>Gkgq+_2S197|23#V=uU5dyiN77cA?^e8o4~C#tB+QK1Ulb48QmHIZXA47+)RFVg9pA-QaCcnHz5F+<v<-c8EY~A8&Q(v4u-bA0L*4V@{U|p*Wg<L8IhT?*0*7CfrpZ5k?HRcg4HCNNg?rI|BdCd#5Czais(zpTZI%7g;?N_AQ7#tEnby=)a!=`B*k)R5sd<j7i}$$;R*a9T`oqXMC9;0is)J4%GVlF^eZXU2_&j|V~R037CfMP_!y$$EbMr3Yk@!nZMM;@lVR^v7~)5H)6ry!RWM~;^cWLcQLO!mGzd8weaU;rpEUa{d{dZ^L6=W^MQXthNLok_G|EIzv;v~!0tBN5AU>$racHJQ6ML=xiiW6QMx%#gs3<bV^(?nh*>YE`qaoKsRZhwZ4K`bRJJ)M!AFh{;j-CZdn?u(pp}ox_aZ{kxrq(5(k^==hbP(*5v~-QypfcIEHIyjdlqflc66Y>Kb%SVv_1sG9zSzW_wMtIsG~JiWB8Z@Z9j4uq-gykT_1n+%#<y59ixo?rj@$IbPy7%aXFn;{(#x*WmK@EV&F>!CKtg|XAkr7(2rw~*3m2J}jN!fbWO4fH4GmS`CwG;+CYtdMG%DLO9~F47axFrVv<jwcKmK&79K#wC;r2YFp$w?NI_+ACO60fA9QG^+FlyAiUjt8Wi$i}7qYYG-@o0J77<@Q%B9NYDkW@Dd&Y<ZS;jk_^Obq%+VAF?Ch-M-W;c-P+buUI<k6CW6kObiE4p$pqJ=u5lERhydTAE3qawIBbpr+QBRCW=cLMRi79_A6zQ~$5rfW53TRyx0buLz7QzNUeAh2h}57j{Kv*f;F^11Pq*QnBvma|hJ;XgGtJp(BXITRF&K+LE6_lwUACjCFc&5r$#9?f<l&v%pgQ?s8hG1#pxM73fNmz{*>J{iyT<ilNpH8Tz)7k{vj9KZR=<2Fv`~{*I)wz~A4Qb}krp@^`AV9TP@ER~ioVTL(hC)U{L?DrD&K&0S6k0UWX|As)_2q|hM9FCQZ$n92K>#ouS)6XCA0cL)ZiW8jCt?U-ji1n4v6kc}Pf;iU$J2esGTX$qFC$j(;=;^Q8i=vn=}e7gwX$Z}3I^Nk8a5Rrk&u_#USfj}Dm_^X7Vh@ylbm$}Nu^)#V_fGl6(E)ODgJXx|b(J2N_UaYqWLEiT!F5*ZmIqi<D?lX{HLnACqbeG@A5enyl?1!dkqnsfX#KC1!01QGN(`04kQ;Nj@E}0Z60oEPB6|`nu*e_$8Cl&{Z*C2r*f%|lKrq^$E3x<uq|2two*q3&8Wo`5>x_{vrk`RB4a4@HXvtgZ*@&hD2q`A2|2_nd9&AAE*XpukVWl?U}*g>`-?Z4BY1b8D|Exjk7v=X8O%;+c!s^C5F?+Qb`sE~K*@(8H7gs<w9V(jPangiPeEPjXEbCo4OR?Dn3Njjr(OBt$|c#^<8Svf1i0h8*={dSqk2`bc~i~U1ox3QILa%~`Yhz{IzEHo3bIl%yiFP}b0i5jO+XX(F;C@rK75l@tBBQziMXccG(+9;ui*DE4q1Ey0jkN|^COw@J|0Ow^+3fso)G17D@jJ7o*z*>yHwRp@$#nWz3V7tyxCW#KAwpOI4+zsCAO*%SdqsH{#910tfc>Qz(GH{hcCE)Wp>-q`HYdtu(eyo#pu`YR0AumrgJ2bS0&OLOwQ}dT95{fhd4wkrIWY>9WLFw7pjuA%4g%GTp9Br0bG(<#QhyND5Z(@=4&OSpF%Z^S~a`;EVwgAgd*aYAN_v5hco<!?YHw>fiuaOY{j^jDJ=1Df#X6XaRr&UPIYev>|3}U!Mo6n;!Oi(A_OI#&5s1Li%g-@0Xde&)IUGa=`qK9Mjav{M3oQZ+@-d;<hO5%j%C$L*`8J?i>li-_Qf+q|)D*cB;y|Hq95yjQ}+bA-K9(l(;al%M2go`v&c?LstO#(a(`oMK9OOj}LStG=Zf3sM+cS=zPzej@I3OWUrLqjvq+RO9$&_;)__YfG{_)}t}b^VBY0yae#EP1?HUP5KPV9!a7Ko1aA0STbVATn{UO9zG%Mb#T#P|7|?+cgcn(~H3q|Dr3khJDEnJLP7isbi&hbXtp9WM$A0XC9%Nrci(j53ch4f-2BoQ!`*RO>9C9>THI?Wnd#v*Le>mfz`;MJS!{%`fR+CaU6~~d@|E9qgtggDLyM!L^p~VpT*?81Q&qTY4C3KSd4Bk;_wb7MC7}Eh42`PNOB0hG_2UkK`rX;HKmTQRc(^NArY))?1*Rc0gHgVoXojD4B0>0y8b|j$vq}QU^|X~wmsXdP?ow&6FolEMIG|_W-e+p8100?qDy<CwUll-9dzc2%>W81Mu5pgBDEm*BQyL+gHbli@wL_=dZKYNr=Ym%3$#lGHg#VNyCI<#9K9y!QeE_?51umW3bt!i<{a{)PBvM8%4=I6z0jZRI(wq%4YZV`h3~jGc64Ur*foD@jE<#xMVjtoh`1E&FRw$8o~}dW0j~%4ola!2n1OC+gvG54W$xP5wRv4{u($;d8XVk-*tGUmKltoD_pij0L=C&#--SC8f;BRn++{XfCkybf&r1I=rSs*YJhW?%JRt?^JuqLB9*z#Z*a=X3Noomz<}~P8vA=W5A~~>%PH?u~uMt%Sm`lJvlSOQHdhX;&$397fsYO`8=w`PnKt{l2^4oAVG@+l1%P9hXb3$TX(%UwQ-_11o>^w{i!~`LsSePXQY(pJfVV%k`NLp%#;&w%hpVr&`j4b6|veYI{TNU^)Ruzvdj=8U6eg(T<U~Wr*@~+XUycD%w4T<a?`mwi&-^1B2GVqSA0O5>WofZMI8(Kp>G^Q<Etw3vKIc?Z&JU`8DWUnvMqyiPme$tTS;lY5msb)ZB;dVbHst>@_czUw1^s5i&N9Utn{fVt;{{hsf9LQNNd+%S7*B@bt(qXR^PuU6Qkp(}~VRw(ro_V;D{okrti{+||G-285fhAG^&9XII$zG?*g5WVSMe(`~i3+4aC;rGf$^hNK(f)$hARbI4r8+`p4w6aMviypIMuqiX9|l2PKw<~uuaTpHh*|j0RlQ79SON$6MoA*rEA6h$GJU6HIkR&uc53v~{4}4`?=pF&k>JQ-#kmNvC6A%Pp12<#<A1-~Rq98E_cU1r%0&RG?UmGOOr@-fr2vr(DuG^KE)?bB#L2H&&{96?8jiLh6!MVgx~!;zVF&pYT5|s!P1@z^jc1Y=TN>YdJZdvsJtdS-j5Lvg|Ih$&OjeLz)Bu55q~sSi7$c`vp}}zWI?17_k2MPKl?#h6bSz0LFp!mw8E2s=a5p_Brn4bolgu#iqo{^(U*nVQCnB4b<0cw$tT6N3SXeNT8m9U-N5^>hBXLnC+>p2TDj9j42?GEHB<6!L!0o34PQRZX7Togtvygwt%Hk(-CC}*@^gb43uMFt?A-K!g+M+USH9NTYoO1+eWdv_35_Y?-G1>qIve{tc&7fe}6D{qjJidSVK=BHgk*luL3PL@VRhPiSDtm$+-g!DAI7oUSQjV}zOPVHI;b`!VNQo%|*XJ*#1CRafxYw&5@GU~??P-pi9M}X(QIV<>qJTn)($fP?5za}-#A+l72M}%l$@@&~1Yn)?Cd0}oYa_dpt*AoiW7m0^&+Io?Hi7nzPw?w3zoUGu5^t00`E6R1arPVNNlY{lYS?O>H_GKLmRdCe(%?|o5`9Bi+HWnZjC0~egBQ?s4{VJN6IyMo90{0NYCZ@sC$}}I3htsJCJ&P{Aj}5?@Kzj|r=u+F7A!XX{UCP{l29vFJ{Ze$8_U3!`f6quvU1%(?BPiH0-<Pr-hdRpCNUF6t}Og||3`Te++g;7v?A+y^pr4tMG~{hu327sgo5{)X_8;|vET@7itC)KsE=F#>`qQXm@o&bM*B2SoPa(&(fK*XU(+12nqw{NJoK$81mrx}aUibAke7PMGN;wj<&0l0=j`)qG_fH&Ap?xw&=8S$vb}*>iXpUt+51(`$5w(<&K3`G3U{6izgy;}w`AC=Q0VxP#1o^WCWHl=JX`(sPOJ3JBH<e4Tnl}6N%$Ljpf-iKJS0Ku-8z=l{C=PuJV)9@foI6MxIPl*A8@;e;R2lwW$x<I#nH!q4}>=EppVW1(QtVknP@QV1P~@Cb7nr5)(n1U_KkyacrCyXdPs+ivQhoxQ}HE~_l%g8Q8aCDC*~u%cuZ@24&H=yz~?JOlgMSus9DKflANgcXIDsr-WJ!S_*bG`1!f${K6~j9=zE_yiD+>3!b%w{KZWBU!YhHjxXLF^vzVshZX$X}z8>ze%YSq}zdVN=t5-$<dMfaDG4|CGDEGns>NRjkSeL9;|AbiHV{P`@4GwzfEYT=qBG1RDeC_r2ZKPjU3qWjOwxl}&snJDZ!-YI=Y1n;1C1k1sq}&;y%%e-)nE{IfS&Bb2V4b0{kgmFp5@qV<D!MwIc16H-lMyjffl6H5!U9U(#3w;OX`>FqFbuP+9gv$GM^!I3`X3e6R)+!=Z=}KRx87dFh$+vwQfoLy@y2$gR#8eRWs)h<%ANL(qWYFCV>E#ac>;3+Wda&CQ&|Hm+NjNf4q?-tuqSLDF^T0>XVu0$8;qm@^lIxyvud?SXn+o1w#s$%Z_aa(NB@TI5xVu1t-ThK^1`!$pOZa3I_Nd}l=8#zVOUawilsOj7@H>A;MC3ohA489i<U+x`6mob_@Z?G&EE69IO*f(;C#^Ms|~XoY8U(6BQtAs+MJQL_#oWhgYVsQU=XdtaY-BwCrXz0&N&)ibTGu5@S)$6_{5zy$5Vg#^BwFmQc8(TnNC7nIABX~%sJz8D6kGn9>p(E6p&%V&nTf4rdS&ao>)u5ny3yf!g4lXSXdK44a3BQI^lz<7+hQ$3=9rPFi>bNFcg^y#{kzAnsGwoloZ&IGJ%x${SyZ#l<zB0HuQ%xK8Zv^;fME-&KWDSGU+6GO+`y_MSOuBnu@Gytu=9>kbtzIiw3jHGI3#xrO{|8B!J<;=vb`cMDVg>w+_j{e1S6zTp*AOuT`UFV1ot?W*reo+Z6M1)G`hcRxh|mMUmta*`YcUHJ{pl^fjrmG>q)O!zgLL*QllOL7C|dvd=62eolJ98|tPv1s`Nh{mA$#I!c*dG*#DG#3C_)6h)aRv`nM6#$=XxQ<lnVrpnN?Ov_k2;SyE1VvJU+vRq(><W)v}PE<wiK`dCi8`hKGA6E5*jOKy>Z@1JN1&SGt&&lSKqz(SVuRa)m(}ssrpMBaSv-nuvDbOSzTNaH|4pjUau0Ln&lPx}wKdOz_py~aa9Qdcrnm$gJg~T`c+KbM@sAb#L&I<ob9~L91RvRoBg#-phz*#vLIJ4gDDpVC1!-H|bu!@1HCMb^Qd3+4z-184kor3+{(_8#%N*K2*sJm`}p!@e2I_RAKjPkwTdpm!BwPvuok>O}JBqPf1mhZvY@VP0jwLYd!<;hf3=aG>Sf&R{pj|%a`IKjr;zCXHpXF$=2N2=6>cq$LI-wP*C<$eNj#$7g#-XhaBZ4(BE4Vhro6Myu)$5!sKdkpp`4W;2+?6I+lYN>TFOms9*R$;C2CxeP*8%^?XEG9G%N}JYjAzgZf0Q~|mYD=DILSr<>#uM>ov)Q=Dz*7zg%ms<o$YtT-3>3V~((HCfBLs@D&_E#R0;D0WrI9id>v(&w$_-pDRRZPJzibnHjH;-W&ee_udF~Bob+k8L#VAR$HL@1hb*EUwJC?MmZoR>86<fipc`pKkbv(?j2{v#3vb6(M6y+>XRF|zGo~ue%6oNmSH{|GfYhLfx_2EGQ+cHu$Eao5~U5>q(a^&x3I3a`**r*#DT&HCYhkMYK>RRnna-w3_$kuI(MH)C2f`TRCT-0J#gS|i;B&vh}hgpLijL`%O2VJd+Wv)P}S5;9F)sP*8s??+7-Q_B}D1BDcoED2U7%*h;WYAow7F;R7sE4-MYvOBi3S+gvv^U~olfdmh$vIJ#Yi5daJXO^*p`m=LDDH|el_S8a*IqU;3tJqmNo?we+eX@nt?St!E@D;b!d9iQW-T0xn_N^sYjK>msT)i0M0dA()hg7?jwlK-Cvr~uRLRo3pHN3SRz(Ge!ZqYF!B%w^_vI30AmDm%>5H>!U)XVNi=7qfo|xcn4p%4PBx*|zLP&CTqhVm1$xXCPv|*vh!69}~C@v0|RXr3T4%KwVN__G?j1+TapvZ8sW>T8AV?yfS?-$$o*~82fI=fWZVtoHkw!5Sh`dUKRu)&wjO$hnD*Wc)j4t;tBr;M!|x;s;Uu0iP%#>f1eVVl+g;UU5S59u-em-ILKEV+5Ve$m-I+$bN$XP@34o1=41n(NuT`t(0`KJ~f4S7G3zE_+R|g@s`^rRWwOlYe(6F-pGDZ}J1hU8uMyM0O*x>Kid#q{|rP`<UGd?3_uk&7CfpzJ-!PjjDAu62T};*A>TgghBqR|3)he^XK*WHc!|d7#N#H;=0Tz)P)Qrqaf^tP{$eq;W}CBcEv8P8!jSY=TsE&*h)cF569-7X1p#E;fN}duC5$=Iu=}6s*&A@h^l&Q#rRP@km?hmuyiDrnNd6{E~-OvaIGN+iDmJ+I7mS0|6r7Df;3-%<50I+yg2oQI$x{$n*1@;aNgZj^{!NGkIl%47K1s117=o$fj6D!v}|TN9%@=7Duaq@am;Saf=1u-F?F_(ILYsj&n$|N1OX_hU;?hd0RRIa2|#JJ63ei=6-80Yp1t9tUaU%~xJM)r9+;yDajz1iFq;w4Tm*J=C<3I>u_(1h7fR)-Q6Cz9Subg-IvF~yN}%}EjR+F{6<2Uz0uwm{I9k4Zc;m6E=d!7FLxD0tJ1G#@TzF$KCUTId8;Po6O>>Z_yG}6{nX8)kUNQSv_YQ$A!d}O!Q_bcb#;O0UDacl+6^KEu>;0X&R3Eo^r9I<Q=<j*^e@FMezSb&5hCAbFsR~Ak)H2AcKDh?6lyfwa(Hv}~mZs$MpYsJ8GSU0|7oF^mcpVSE{BI|v$F7k^SCvDpm$sY>U+mL^z&NLaJ|DJwc@f}<0MV(qG-xspnu&v`(g~$}rJuf8YsCAB&=6sAG0M9(QEf4pmGRb<I6#e<Eq1klu`V<Q3^3sVga;J~MFP<*K!_x=DGv}25IPDkd|?5?K55@{E=DZ0%0P{*zemM3r*&>ts1b9(Y5<ob0A7c?o-RIi(=`GTz_;LMB}H6?L^x!wY9_N6Kkq~$RLoVjn$EiF8p!P>YE43ws^be371+_6d+C19W3<t)$isDZ^WC2)w-_}WvMw@cP%m8HB);Zis@eVUhG1k@9qv?%g}CxglUdbW54eMI|7L_R#16D!gFB&wOOa3VylLb7<e>t2o4b7N#iw$)A@@5_Z4i8}n{@I;m+kI-)(Ws+^XVt8pe~+2_ox>yx<&Wmln%X73ZHa$_-JqYe1C@VDHRIEJ??M&qk`<{WWrgI52wT>6FFg|vO)Lt$(%6u`-$Y?Tlf2lNAGsHL-4=_(Mc)?6d-vZIs8qJU)7Xy|C_OGCQ8Nk4a#0AB@{W4-6Y;j^S{6O;_=>Q!zc*p<h4upw9)76JYmcBx?2KeN7=kv`#0B6@J;Xb<m@^5uzxhqk8hDZ-0SCg^!DDU(@Dh{I(&GD+;U(0eNI82P(r1KNpQr#ubKKWSPf%8yFI1i-Pq-Hv0X1y7v-GSTT6eO(38YDVWdb}zMT9+2=^{VI-&fW5u8BKo=7HdYJ_MdQs}HqG_Kt^r!(~SvB{VG-6oYt=%f;#RH)P!89JK*5daN?FaR7JC=!Vz5`j2P!z@zw^dZU8ich4Zae6$aVnPTSNt7{whyV=0V4wj40GR~4*rzzpslM;3TrA$&=L^?#UJRfH81WH#W_qpo$qXTN9fA;~W04^=N#C&?uz?2pALpDAv=0og#P<oV8Qn(xID(aMP(dW|IYF4a5LBzuah_>j<<<;ST?-R5<~zuiZTUZ>upRooB2lrQPt?(%E>0lgL---8{G>|e)st%XXk&pKypOP;vdpZ)-m|_3%A1=Tl@Vp8O`^T#@Lyx<9G&3{aWDE(U@C6|M&XF1(%lKG_l&qv1h0S@giX!k`ZH_-J#i7v$Lkt8@SN{F>w%x{TCnWWqd3E(rlzu|l{+*-%$4^Gnnk>=TDDn!OQ11LocyoG1acv3wf<s&rQRyyPe32y<ARIOZWMb9AVG=OcJD;Tv^J=&Yw#yhK#%-bQ`Kw?|8;Bd`>xRWKfo-rEFE$H*jfl}KyAqzrrK3_U%dWIs8;?7uJm=am}OShmkgsjVVhfP{m}vllhB{!cn9<Qvt+SJ(4j1L8ytBdyo#{7djU}ZRbI=|;f2+{oLTJ?GWT?vaYCwZI`kJ`6!Qgv!m}Lcqj<udU-i79LNjQk&}!;<z-<!>O-KBP)*!u;KJ8Xo7!I7d0p`s6?khj18ldXB13QG?NjM$Ebc(3ML0iO~RzWkUvbCQ25n~GNp|XB4&Fm8iR@8uoG&Y7BGR&se07cnyCiT0ZYu|4G)aMD`9UQt3+(4G%mVc!Bt0Qjl72h+}!xg7*vtBzfAu?BaO0JFcjKX$PdB>>aP4Nz@J9+WT8zzu>xs=}}#*CTf%C#O>oc(Uv#EMka`fAZa@kGQ`K#5CB&xvp&KMSt}27gB3bLP$`dMlkg&IaA%q2NklgAromJ=yQvJ0pM6e-R!TQLLk+eXIfW?eXzd@-Be~Y|IFAUJacgLnUqg4<#aUPfrwH<w=X5#n0@aQBB3=mP;dHBnk9e1d$rQ5=7K$zcfXYt-Oq)YTg45byyB50$p=xfsSYbx*evhjGE+TfF`-GQAS>uV_5D^wI1n5*A@%IrD+{@bP@exH;UFhkLwZ7!-Y=>%5tti;>hQSjzSXQJFrwkg7EF<I^clN42fC96ZpMjSCKDbw3>Z92RzgS;+Ml<1O$GItkY~b9hUs@Ub(c_gusjYO7oR|FM$LcuKMSR9R!msmHL%*u)X)y9O$&G+L!Tu5@^XDg~l9rrl56YqiJyqNew4FL2`LrDH&iefgSh*t6O7e&Z@0;-Ev0$coil6>P=SbAc1I7-CcSvi7EM2z-O7oT*wduU?qg(h)&?1+ttl=a5SW~`<xcz$F9Jev@T<fqRh`{5qVgILs3uA4Xa@?*tPnac10-tMv;wv8pvYKPd&O7uJ1C=+1phu7muJd1ZW0230O$&+5ul12X=8U>)0^x7W=Y1zK7!!E{mb>pyuV$Yjz>oizCo7hG=Bi4$hlXxbN|o?mPBKig#rN$AM2IPLx42lRRR8x5(zM{Tu&26zVC1nVF!GQ{ot}@3*`ftOPwW;<j<hIe_g&Ynh!3A_Gg%3j+`hq#ydhOGm(Y9zAl^;sY-fCBMR9!%~WB`}ztlhN2y61f~U}mQJ(3CHC4vgbBEU!<%rbvH-d)9ddxzka(=i;eeZPA{7f-f6!fEy-ksh!&D$?aRAMsa-)ykHXH<q8uzP__Mz62Hm(SGqcy<`DjdjdqkUPEa&G;|L<K=L%Z68k#I@Y|t1KQ<3{zb+H^5e{n4*Nn`~Zw6r7ZS5tyuFG|4aY#B2u@1JUaP=0`lV!QIS-dHfj{a2+iSb`iz`i3`kx79BJF9Dq^<VxpHGW4wxqVp*Xp(^vD^J=>-^iQrb$)W^f!Uc~WbYyc{?wme08&fl>h!^b!wTOf@i>B9>McOfk(S{rhxjq6mq=yrxlyOV_X&*-}wj8t8-rTXu_8Dm|yai+3*LJo2s*p=IvMo$9@0uFUfd;Bd;VC@h{jOp5=h{?|YzMm?|@$?CXPHF8lEhQ{L4(j&YDrwr?$8Y5}XitqgG8BuD!z&xw{|4(H&r4(@7F#^&xSSv2lPqW9LrRbUod<O!>4&O=buJN!Ma(FnD4VD>BMyn*-DhHw#q#Af8lBjf;f&uc>c~ya%^}P@c4E1bD-^c|2a2iE&`W`{#+z=?5AWj~9lcT)imt2a1m!&V`l`e^i7VvMdQc5f!j$SU$R*WQ^0aB$G1%~^TqNMXLNr||PEADa7*YrfijvWFQDSh0f1>m1lnL8Nb9XM4vFd7RBn-z+K%2`&OhI<d1{{J+&XK^KF;df<vcg`e625<g}F~SZ_L(X*}T?4zN3yR|{xho*g9TS5FmDT3ipFWh;^gER2<0P+h#|P!CRFKQ`gyy1C$$M}?%~S`uSlGD1_(9;%h4;3g6XO9IIF#|bE;9?RkgA|y^f?lgI0Ff6`KcSiHl59PVAI?T+bEvjQ81M|T~agfGe~LA2%4lx*CsH#q#EM+X{(X}OAkQEhx=6W*#r{)MJ2%aEG&*kFl}K$ZuQ%h5#XULJSNx>ca!AZWC}HYPG1Hr24r`5XayKbFePv9PD2ylNZul_0Z{dqoge%O)lB@ve=jW<wy-V=qZ12#`b)xw(*|mRSm3zn>3iU>M1f_EYbsDA58)W0tF%^YpoZ@1a10=aPz}~2O>QSDPNZyIkH<vozMZ*e2jpq<AuO1&O&-{$R$}yTtAUelS>FrxbluJGxfuK&x8GyeRCw`P^;0cvm31L!JP{>1zs7Epan`6bG#1q|x7}S}g(K|k^?<1}w}e7#o=<J0mL0uFes<+&+P}9th{9JtZrFb9041&y0PU23^A}8~V$z=X0qrS>vZy5qnx{r%SwZ!aHM0{Oyf51eRjQ$3GeT+w67x^wBluZ?JUUj+>@iRcu>mTf*kO!Ag{uDWjZ`7N!(O4<d0A0g9W$|9SMAo~{tgvhn}RHM3UtB4rQ-dZ>)}E-#~vr|Z-Z^FK#gR<#8l#eH*as(K{Md<t(Z~A8rzFM9@4aubs3Gaqh4mOjW6sn0JuUPLz)T&R?S5=L^xh6Y9?s(0_^nq&L2|H<a#MmnuP70SUeDy+zWSmDe@CCM7JIz0*QPr;QUo;7mpCZA4T?wStNO^aAldO0lb)m{J4^IHsU*TLe;9`orm=E^b+lUdu#Gs!>OnWoEkQ!mb<&1dT#6lAE?zK0jYp((f#=DK(#1hB8v(iNBUKS-IX~B0W$k`t6d59oK0@yHRDXNi{7xSx8SX*P1Vo}gUq-`XK9H*6Ui%p?t*O|jxTqSo`afXCe~%LjxhqhM8_6C_K4|qr-6&7V=D_N46LQ7ckYiix*5|#Q3(SU)`K#H*8p?Zv63lJH0nXO%Hh^MyPYxd=;aUA*q8bYE5eXIx-Gf{vwJ6X;3~jI0CI5DtVfAx|167=MyzGwKQ6+5*XZ|k;zTl;64SN24H`c7xB~n9Rhw&h1DgU{Z@7Y#Dm4~H7DrfZU=nW^uw?pKQ*yBqbq_R!Jv^%ksbIW(d{~vBgf2uOKWc8mSH_jrTb30sMa#Jia6;c|;mu2-)5h9zz8xuxyo_a>_Xq}<*`!tl(wfgz>t2Dj8^S=XZ54>f1?aT_!so|;a%!7e;fLxciBKu#8b>aalJq205*6l>I2Z)C)Ra%keKPJi9Tb=e)Kv&5LfFhCmM}N^{f<N~K1Tr4U0fv}O4z&>?7K*a?`9_6aUHJvNIawjyY^Ek6C+FRI^atZEc`%E7UaPtPfVdtCWvLJ$d(FP=hflC(7~L3i}HAUB-DG)N<HJs&kv$IqdD<SJGvz@(yUnGMwpbW@_(v9)R)M^FvXg~a9zU1N}k-El8s~Q^IC|Zg*FIwrZ8zjyzwOL|JXSa?+DO|L}hVZUk&L6;9Wc>#9Wh^aM)|8`gMEkDJ`aLg1woBZ|bx4qy!zT#6cKRg4l{}BOfs&xi33|`YbXN;Rmy?$kYtLpRnyb*jC7e#~Rp9^CdmL>h|sLp0rw|L1oq!*S2u@<Z-hr5qtDh)}ujEDQ8f*g6VJN=zz%vXL=?u!j*9C^GyOTraT!W)5oJqI`LKF<!wS20hS_O^z444l6W2$rrdAUIZ`De$qDN}Sg?gU0&B5QiCbWrr5`8oWXz28Y`G)U*`Q8D44`3;=oBihtgT!3W8&|*1uGn;eIfKDo!8`YrL(YQ69fZ1tKp$jj?+>=X@N{r!Sqc2TO=RN6ZP^-d0VnZXI>(}1(|33uU(?WNZA`-+lFz6VHv6tjvA`+@l3Um)E}B~c+wdAm{;Gn2MWGo_T&Jig#keXSgp5c?*+L3G@0m4<)1^xWS8bp5pkI0EKR0>qZ)3#BoQzTkySld+^$e7z9&%ix}WFeznwlE;Hw3$WU0D8l4gtvEI`gorUXjc-LY$Em8^kNZC<G5uwQTv73}>dd-@Xtdl}P_SP)tpv!6W1GkTt%8k67J2<hu|?<|FK0vlR_vZ?&aeQiUGJ#iuIKl^E=wW$Em;PJ99%OvBc!THOwi4fGjkdvuU#Lv$4Mz54*yrA-HDZz?EvXPOUn0T;SbAUrrWUy^9J65mI$~%;eBD>pfm?<F3Z+dZx4Qvu}Sf#@+N`Ee+tad!gnhvG_O(xTbgeN)mXS$|94`=mmUOc?&kC9mI03d~Xs!d-HAl*lq<BF8gEGV1m*UEQ5p_MxZ7HAVT)Y4+wUOgznoG|<?1OP@#D^=wJ3GSTO*NYy(e^{Y$qR+C&(sLd0=Nq6R0#OJ5E{+px@es>~<M?uSw2NG5iyK5jp2VfS0b(ei8Fn4*ef5f@!4U_J+eq}7vORFC-j!I7ZzDJ^@5W89b*Wbu<)33R^u)p)&ciK!zt(N(L^H*>(Lw)$n&*le$3MdJ8WnoJ&T#~5yUN)YsM?g%jLiK6g1*aoBqh9$=JlW8uE0vrD^>z2NF6k(ivUyeoHsK}vgu{hd`4*v@Uke0KjT#AuE)WO;!=eIQR&Q)ABgyRO)tUHt-BR?t3^!!Ci^h-4E$kZzqA1aGJWiCfsLVH3MNNw$CV6#y3?b()=1>8OFgP?2$0Jp8E4rNSZ)n=WJ$$U+~(5@4hRd#Sl;r4k24D(i26$ksSSjaZ{Ma({EpA32E7yH04dlh=f?~bV6RGJ`*IlK3{~(3#z%N2AEg>8&yoGM45E4<>7=?9C>ITHKziAcQV@6(Iu!`i3f@FZ0;I@04H`b)n+QN4*Ru5g;w%12&qn>9>A+FYzj6ymqK9!td&3~{5qY)35f@b8?cY{hxe&7eB0X4G5dLs%SA<Y0;K|Q+4qmldID27|`z8Hb-mQEXz`TK2fK#d>(H=F6CRIef*2(?LAyygr6(%+SniGlvT*866#J<Y5wBC7<u-w|nqb#!}^1PNDCV3D?l_y>}5n9xO0@nIyaYOL$C#X)&<V}zJdgQS!DdZg6Q(*hg5J+$Q{0j$2Jf0!Ur6l6h%Y&t;$(9q(3#__LsC2}^C&%ctYg1(K$M;hwetA@B5>(Z5c)PQJPP-4C#R?#p=B_^9aO}*hse9f<pMy`-;UeHXFrZO;;(GzKB6Lgu4K-;0hQQaC2C;#^@fYVEjpihuTQ|{;FnI=}XIj5ljt8yRJ&FAR)eS3yo?}6xK*UW3hDCI~I#dgOKgn0Qsd`p>&#3<;>iW6GCRuTVc*hGB9-atKjBE26w4fIbKZ({_VE~&=G3xRP!i(%z=j<#F9WV$cYKN1CIrQB>DT8Dff1D#8hPqIt`7^|Z;X$gK&mZg>|0nc_99SIzFP{eV=Hn1AkhPv-MW;#fagmd^laDC{W;0+r^j-#rjpCWkgT-2W7$;1NhshLoBLu}qxA|Q%>=6aIf6MwL&vD)V48Z7f0*9kwp6paq8DW>XLo0kJH@l3wGbQtX6})XBG<k5;;KA>c7tMm7k+PapOl9E6#EE|*`_>p5{g$@8<mH2=LoqR2?Q0ptvx)Ns)X^5ietm#^)%>y5)T&KiO($?&7S&r#F_^fz5te5BVz&UJ&@B4D?;Qojb0d%s3new`J6TSpS(Ra+#^c+s*Hhw_p$QG-*k8)rZ^ku=SUheIJWI=Wk^E)+l=j5_VHv_91dkrpUt{BC=83CSn<YIeqBZSV6s0xqP%dny0TUx&k2K|CiJ+KWciG}$be*6gC)GJ*q_YKp_p>lKqZRDvAme#B`9qesn2T;379cxJK<ctY6rJYLO*&Mez0)ynZ=&tVy=38M{S(FOB`#-oYeCoA&K4;-ZEc~|e7sHJE~xaRLjC#dcYPU~{8xVJ&R1|Ty}Sxfo+eL5?xylcBQ-TBb#f?8;8vNU0kuohRHTS(rArtpTAN2kp9p-0-Mw;|kS+MfJOOgiS-(V8_xOh;sgK;bqxkz2KYD3sB)*M%COHkyXCCRZXtjYO$i|HzI_2X3Lgiss`qADWa{Dl7Dfl~2Aj#NSIj0?_Vx%FZPZ8cP)~!g8fyl;Z&*G;-I%|WAO)wv~*8OSiXzICymCq`8&d3BMD&p)$*_ok9MK;QIPnf&6rwOI!8O&PXK?S9E)6pmi#n49!J8}c)r!pb|dUzO{3t6M7DL8Eq<7G7lWm7`D3F`%V;)c-C&X=nGH-fRpY*YaRKDMH?$%+%0@|TL%8XKGZ3{WS$-eJwO5s+vU)rNYm{+ETfr(&;9#bMexQ(O2shw;`z=t1W@BDcVFMqJWVbsBV9$+Mc`9d$qs+V8iH`^;^#cl>?K9LVI#qsp)7lPZ+P>J>$qWuXgSAeD*qG9i`G$4-2Bv!;shf?pkMexVGRGs$#>3Gt3YE*DyWVO(E3K}+gTMDM!x^&qKx$1X7bwv&H+=C$#vh2BNFds5t2+k$wUbzq>_fyKf$drXXdx|%`udQy{77E+Tir+g4KdCmG$j;^*j<1Yt8R^k3yD)x}%CYsZ*@RqKA>DtM+?9~yV0-x>c#uu~9b|2EexeAHiUT}=67uj0Zq#?Y~%t<Z};XDctU&U({yan}aPRhbbMV(_W=OHHewZOlhHp!7s0J#QOLS37F9T|V>M+=roYNdkWTl5pQUt$0xESF5w<x1tzA-ve0vPG4|&!UEg4uMz=7aVcK?Z`@8DPd`L2yq+ly^gs}ae^jAw)F7&6iqTRFyv_90I+=)AdLz|s$Mp~B;PSXR*F#N5^LCxTZZzVWQ1VDkFzYApiS@{$eUeBkHVhfUo@7kLpnseNQZMouu($;kZXJkGCax>s-fGd!9s&@0g50T-5~=t@L(m<8d*Ago^Q5|nC6><F_qSQ=Q`A)s9@si=`wg(K|?+?av4Wd9J`qGZ++ebfC>&mO0km~1=rY%AtuZtw2JIlC3H?k^{Qy=?BKO@jU8_lo7l6U2{wP?Bs{pM;T>9(xk=OPtGIwG0)joB;}*dyZ?EY>&;)<Egh~R5b2Vc}i;h$96dVk|9hHY-_R|KCChrB>CISTB-ndrb#ld1G`8l$ZUAMW}l83_9MKx;d2+NI~u32UaEd9R?JT%ScFdW$zACQv%|0rqapS?z+fxCvu@PChJVy?n^gp;L2hH>y-J0jg<D*gLR=<G3{9h)B>9lF$l{@s=AotdHHwee&VAb8TD?OxzFDAhmFs2{X?3GZ2%n($({#<P|#W`)2TjXWKPWbvzC1~~n5yy_1lLDfdupkd00qMHV9<FOH+t39HCUX<$*5~X{AZxa{C!`!+hV6sxigZ%;V$vEm0I|aIT?;8$etFpkTHRFc}8!b$AFQy-h-z5(n-ltt+hSx`21v7w`<RdJ9AK-KENf1W7WDAgrBE=6X@u&~z(LyokuP``@?k5M<!3J*6cj+jf++z<|w*2iGTKe@<{i0|UPD1$0ax&=7kCJ{kCjCGhF_D?KziSqEacMh)@DPEPs8}rdvj<<vMcq2qaQ@zLHJ(J~awc1S+$`~WzGrx2LrZ;KjpkX&7Kl6|d~4aO&!oGdyt0T?H)6!~nW=4~kg0DzXO?33(v@6uzSSLxUe%WgdfCQg1ar<_<rlm!-WK+pBjZiqH}1vm9s9D2=sssf6L9paaHSx0P1JW2gBwXPOC&`MG{X3VD3P0JHGiZ$|E(<wj6o<AG8+mQSA^<)!^DZ(Gx3C(vX-5d)obVcO75o3ktmk3YwYZtk@EOq`0FMU&a6_ynO|FLcM8b+_w6r7dB_}*S#X{bhpAzRp@T#9sIaoI=Qya5JYgY6Ss$XKIf}3pp^2m(rh6Bj_yRwxoU>cj`|w>zdpgJKwfS6Xm~ejQ0t+zLp0&kD?QGuhxksiTV~GoFayL~hisguC=}F2^&6*)P8`^WlIbVrU7yvR!wNL&fhe<f?plil+-GCT?Lf7D%bvJ+l%@Kh7DQ)>uXI06%u{~EeDQXfvKq|i>;l#(^Kvsk7Yn-tTbRTf97XKZ^WjD(?`vjM<Z6H@<C9r5n8mYnq9VxEicGe#@Vn^N$G-g?ZL>ITRzdw#0R175ZHSmI4V6w=NL;XBpQugyjx*+jy3p}#X7F}-L3-e3$-5Er}qsJ*1#S{S=PRw2n5BMA&^ycZ$*%J2KLeIAoL9G=R%71i)rKdbTRrKAgpkLeW1Q91;y&D<mx!IHN7!ZNN$JFn6rEtrcI;x<NtSDz#dHH~I)G(!)hAaim?@F+D0gayMr?YIJr!o=X0inTE!4^`{QM|4jkz#8sZmSiqcYww~qbd`NdwffDgk^qQz**SkR%t1^2Kw~qCKixQoLYVM_sFPRL{i;hXbb4uQSt_ia><1W4Spb#UF23TVmaiFcG+3UY`ro?6rWLQDT;QR#5$e8CN~Pl-=FS;W0zB>_a^{Y6zlv+zWQX8gSFe{R#g<-Cq<Vurq1><!&k+%VqJ5~G<pHGYn=rALQ>aw8^8Y&1#;uBD(z^wM>WyjKE}0hlrF9GAgmN>oydX#z+J2HyH4~Jq{5L>HA_tmpkn@fNu#4EIsx>hJl{~Y?LOTw5%eh@3|sek8X0Zk<a=F7=XJw0t#A!w<YEqhAA~5R00KYB1cw>`9GJxg+N%&M-87spP9~tCeNZ%Fa1BJR>nwb%c+uEBP+O1I?&<v?=Ww7G<A>i*%3D{)R1tPj7qFrh`xal|eL=1s!<ru@E5aSC(^@?PRbd-QSrfu8V;`vUT*jz1@Tw3&E=y@4LLc{0@_pClt-Yhdq^;uP!D5Qly`Z)nV-u0mG%aYyjv!)nnYQjYiBNw>3!ZX_3nQF&S+dw#=l3nmRQbxWxk67K5&C)HC72!{;APr2Dfi=jRT$G=c~iPY3PrCp@V~;kRhx$)sJSH$La$Vb9wzJ*8pSu<8yX*FiHgk$ZCF5qv+22j#`jP+m5?fG1WM{0oM1LLnHO$p5hYdK+_Zjg|JQGsMtbKfw@7lNiHHfZ(S_lRonK%cPCjhq%+w|-u$A@50Nyij9EqA1Fbvcq*N#2^t@>YZU~oZDiI=v@lwrePr(`!PayJ}Hk-K8rE6Y0`|G#JTstcXa)=It=JlPkV{zLAG#}e2?nMm4WAS?lPNJGhiyLx8|dt@s`QS$WjHW1dW$izu8bQfbFcVri;G1>|)M5*ct%A}CoJ<=uPldIxMC&Y{c&ZBjGg>udqaI;mj4lA=}wLZsNQ@-ohY!44^!ALG>HvLv<oHRf<2Ca!gMF6G!;6jP8$P?8l$hyox*u=Pd5`7(I<U>TeJ4sk_0D{loRow&-Dmw*T@}^j3R3O~pv`)V$ITOi`If-iYDRu~1l3{41xQqd*C*T*y7SdX~Dw1s{W?Me}nixZ$hmH;qFWHrHPVjDFLAKcsY%63xIaOOd+oTq+SgXjC#F`XZ1^`q%RvXw|52{!(0bZA#ktTC5u1Y|EM$iGIVXMmF>3<)bWu(2n((^)pKu9(vOzJ4G;2_UiGK`Ps%vkS`>=(WqyUlF2yuHb-`8c^R!&2dE^mW+!zQksF0wlpBp%&*Z_UAgwn)C>6u2O@yG`iGTIw_hDDqAW{kJs815EDRD|4sTZXL!&C)F>84bj>q`4Q39%0~R)<EeW%;mXwCz;MjtVs$?e1%DGtNL=Q^d?Umn{;3)?{XFD*48TI7-asHtC)Hpj&HRu4SfgXA|D1F$7ZCEEh7i;~X9T}+0I|J3%1Na_B8jQ&^HSm8-xr1&yGW5D!GF$Fqsngw2Qs>EH1xn=^Ivm-L7s6MCD;l&2kg5{b^Tof%;k6n(Wuwrit;soF0*sdO!=6+028rjF`Lk*F-MpeP0r<ffuh592qYdVd80ue+;~4|ynXkHC42jx*?N~N~qC1K{gfxm%1uId7OSQb9HT8VCP5|9%mBe*CT##_VV>9)_?g1dS*zxxaseWhKzgoanc{1|WcbGX;u&Pi>NhT{EYBOV$Bb32rRWhsf(9E-hhJE9h$YT@Xa+CBbR`n*3F>ZK1Vnlxh4iU#bIHI1>+eWuk<oA%vvc;97!SNU8U4|^W2^~kgMT=jVDafz?TfcoWBy@*6benKBaGYG8d>Li-b!;+)wmxAA>uCb^1z9m98?>cu_X@Tcu;s_?AQHX?jKPkXP)of);#ovA62`|MNCPSgN`x%|+#)Yu3u8uTsFy+jhF5T00f~wH{3xQW@Ct9M-opfWyJ4CqNNY;ysLX%(;&C9H;4^&XcUL_xju-NBJ!RMCL!$Y79bC>4LJqkBgzi^@@~f{6e__5v<du$Rn8A?qG9#YR(+3$eaaNm#z|7uU;K=!G(&e3Ms_K4Q_8;=4Tv`XD*08H4ZV~U2YEQYPr*ST@1PXr3z_Nys7^KX|%-$R5!%D{zOP<C@5w1{9TJV$9b_`000UZKz(^8{mAIgdk;75x4G)r?wOBkMH6Y0NGt72j#<g8s6F&grsC1kEhLdX+H@8X;MSRA{Jh3hQ&er&a)I;@)I8*x1@4A!yglhvXAPQJF5VYz#jPce6_x9Ud#F`kH@CFNaE7Al9X31Ba7*P)VB7Ce5VF~oy~Iww$PN(9Y%{{4EFU`Ox-Uli5BDuyNrUHt(g!SOx**`u#2=`6powG2Hm<ERZwNiXoM@gzOXqzy?$vAZ5s77c1bUa~}zWep(FuM94BV--IslfjqGhq05sWNFz!B6cd_8nuY0zcoy?EJRo6s6PNW`~?RcR)`u&DQ!y`2PILCFS4-W01b!cN{`^I{lzd@lSh`M_M?-(C=nIs3jg6IPPi`cAqaihwMY*HXmIqRB@a&#c!4@MhayaO1!05RW`v6T47?r0LXsLR`~tcMaZS3L#v`i`jP#26Vqq(gUHM!b8kDva_IOZ@ixI3b%LU-l=`;11*#z@(#A~QxT1Z9)urfFTV{*nhQyP~qCd8wgbr5D#ci#C2>y~LyHsD3wZP@NsP~6ItMdH2}AdOdoa|M$jvMJL44(XAU2iWu$?tu|F{LE(itTfdpO_b|s9PAYWCY!hSuv!bn*@k?xp3}L;8=h~gk2%w=TFRUhZ&%0lQV!n62$bvi_}x?*6vW!e(q3f03k224P6eA@CGk8_%IF(KF!*{^fAb0QT%>M^M&pRfp@)DRo(6#pEhg;Yr%jw$cMD;Dh_y;aAgPlDrTsMX^6*?nK2>g!=u#Y#J=5s$p|s!woZWWx^W@{5gGl*_XPeBvUVoohz*Chi*f)tfVZ<CU(4|sWIi3X%1&rlpR8?;g>eD#i$VKq^*Cs)e$1<-hvx|X?XPGo51GcDAsLGfG29kpYeKs%KRSFCaCQ`I2&@hnZxSUoehfR@k3WA(9!2#+hNH<p&c&U2|d0(Y&Y*_~aYmM_;5L(Go;;M|pfX+L+9p}dnKW2{ESQ2Pvc#qxVxH*^?T)g1Fq#oM-!J&mPrd2K?y`&F>T`7UL<{Tc|jp5N@wV2JQIiN?JRS#pCYmwEN+=if)cF+G44rG5Zd48G}LWE<8<L-p9+9WEsHY^^2C0`a2pd37Y#&Rw>=ZTjjG8a92#t3cb+hWg%{$w;qA9}_zJO@Xzq-U4`J(lOvYo>%!9cK25N1Ltgg(iCCDog8`F!ta^4=@zx=E#tQnjxWBhcp1-tkMRX;+DBh2Jk1D>Wgc`e9yFQAE>d4WUHjWhBKJ|VMmv4Ztn+)Q{e*b;>P&spm;(7Sywv%-`GLa4|Go6K^RJM6s&?%-%_1YgkLtp-&@nQVw&PmC>Jf^+^?hxzyLU)ET~0Q`y7=}5y#~?4Ol}w+j43g2BX<g0hx{dN@pT`z?tkV09fuVm5Y=}21iBr*kC(NBv9|I7>zO#$#}!sMHLJfiXcFul^Kl39(10qos+`my@(f7geKo06QOy)13iM6!<mc9zSb6s%gwqw8<=V?6koQ81cAN;L5`V|3ibB&BtnD?E$8%aMzv)JvCY{25aM&cYS($nbhZCZOmTxSJ+=WN+@u5tmURt&&hCJR;rR1PdRWi&{(Ejn$TARASYFSywbKsFE{HugrG#xZz?|{%;vn%lkilZxfb=wk(566{OXwwlw#ZUAqA~J4CI2swh&Dcd4CLIcjI{XXE>zw*xde_xr*3AJ?3n7SX9#_7#)F17Zo_?)0r@WN7xboGAWWX&y2c0L42W-X%~<3^N&to+6;Q0B8U;hSB;=wlCG<G$l@spvP`6%dMy4<mx{{}gVhjUemR+TjRk29W`xUJRt4Juu_R?GdZ2@{7%itHn;n5gIZqGwIYH$J0A7Q)V4n_qL$qiu_9tQZrp-+2GA=iy20O6i%=%#Ov!^y=ogKnZq%;nc~HxwnkY;1|0)DQ~`XMTx&T1abq@^s+0Q~zsr804~D{%Sd(i-Z)wR~naZ_wh|_duoxTqp5+9aytGL!Ia9)9a4U75J-(YkWnAE9L%4npNPLn0pXhvet9OKsA~)&<yED$%#i*p05_)PaQxE;lBuPmOn4%q68-U8O&dY-1iT}d^0YD#+S$D=#fhjSia~Lq^@Ew#k=bsFpa`r^=kL>J@J#epin8w)bEl+YO^Zv>5+sOTN#I11??aPTfCZ@6Ae|wK$6;O85Cr%^z+iQx9z;g2Ru#N2O-`cpuO)3DB^H9hW0AE|UpGFUw{I*(n-Hnc@B=p!!CBy%l>_zeL@3k-fQii=NBf-aAqzoqRCkeI3~8iZ_-tMqEK|cO;T`Ir0O8Xfzc{&e_z$uc1*`lu@?ffR&`5rIQ!0hJ#D2;1PR(3#u|3_HgpGQUOM0N|F%Rj*i4u=$c4_l^0D9zr`v=1}SH1iDH)F6`=g1J1|EJnovj<*h?{yw2R|PAQ+m~k|U@q%bWNBrj2)A)7%5(#5hr15OM0uA0r|}|ee6jGR*(s5*O^OQYf83}CHSyphr@h3MgjvG=VlzMuOizHqJ-=L}68yur&5n`;ur9|?T$>;ROvevkeA8MIqNIP4M>|r3faS2llWJ&8Fc3WBSC<^9g(fCe{r|O{r~_re2OCYGCm(JE^xS8)+j*n56jL#Oc$!@o^UCCf>1CbLcAIqKtTx<A+!dNS_ycQrDBJHz&z(k*%HD{Hu6JqYF$if5DzD?BU&Y>~`UkFcuOBw<1Rmh~*xp5ln-hIXq1%=~Bg!?qCR0UZK~y#foSAvtMo!ks?gNvkTH!~k`gHo2YxYxe+nThP^7}K0EaG_us^S~K`RCon$W?WOQK-ZzZ<xQg?Ja-SvPN0-WH{k)K903eN0az+2xhU(3{wfiU2mgHL>N}E!#(Ovhl`S4IgV<%p#QdcH}>c~GPBpkStv)NAzf@21_SnM9ugZg<gu@Aw4Mbg8ZW8qg|G@e>__>ISgL~W+)>)5k8omJaWczi3ChN%F^~Up#{q;^5P;BoMFfb=zt&-ce|qdiMSZ)PPFWKB)TLEkM;C%rolh-|c0_yvCg%-CZy>q$3uYV>xRFv#22lnLm}CEmPoZYNO?)uGP8@+p?^DD5YCl+h2n0a}pCaUMvl_a7s9T(NB#F|Vx2IMtO}JAA2{X^gOqG~G1iRI4mm7n20u^5#&}wX@tq?E(+q6mzBW<jO3=4NqQsq7)s<4<vGiyqg2ir3GC#HAf{g&(9gsT(t%K5zET{L&6!|#Z|+Li%4-ij=jrk|T~P=!<%js=3eU3L49Ba&7DR_(;T$?zm>04<uCOP0DY9FdC-$F8s~go4yly};yKrNeDb9vH&E^q@`I!hu)nq8~nu9DMWLsfri|cOPw*C^24)wW#w$sGY!ar;YZ+Q1|h2sx!jRVlHb2rM_+!Z$b>gYc|(-RDE!VDrn^3e)7fFzx+YQ)PwWVfD%VhdnoRjXIx0hh18HsFBP|n<~6@uU!w2C;k2(u>}$t%VlOfPFlo<}o8s}$x}fPiaU%-b)BXHbWp2SLOMVCqqA$9sLwc_c^LitO!miQnmNo`6?Z>4H&oQplhtMGAI@Vc|&{@i{yw8%ikPEC*DbPx)l{{=eJ4VdfKqi_XFQQKtvwq&??8Nv~X{qz;untCQZsFc99p&GvTmz*k8e-^)B5#T`$`>p~K7-#&lD+gLy&NRVFjwk4`xBFasRo%V&!Pd$10L3z|L8Ah31Xh^0A@*iC-O5pz%$W+J0Pf-i`U6mVQIfK`S}ZFUa|$XAu;p%QWtp@zbAw!Y&yA$U1mLyuty<#S&tdPbM;t;ClH*-He)PjHZb=PAu}eiA(bVfJaMt?jNW-(G1L;%M#C`dRp6iD|B{PRyRc)Yt(=Q{!AN#bT+N0>z5!~BcaxNC>D!Y8I}b?hWzO;;Y$5}b>WD(6(dLL-d!nTWG-R`s9)<d>km;bz^XJ_KY5j}zjy@G5=0zTC5|FXYHY_#KN(w>TztDLFo2F)}&T=vzh-EPTTbckNxRCA-gBV;Y82CrgdXcP)5fJ0xn=AODTwQKel-A9a<!K}UWY+`Obow(m>$u9aRG>_u$xqM3zC;ePkDWqizF=A?0vjHcDR}W912|y24zNi}EOGQWi`~UftaId8f!xf_7ecs=6|iQXpK&nDSCW3o#^@x^_fA&zXd#G4VqBs+<rjz|j;Ov_2UFQ{xj`?!fXPgAUj4#2xte=9TLHYe?XHzVb{Ctu91z=RWrZ5Fw8Mb{85O`3azXs%(XwPu?HzIKEd5ZXi+ke~Q>zJ1Q%|(c%9B5%v(TZJfNcf^70zVelZ!q7I$^vet<kLtG6Zan9#JoL?wypMRT?re&}SAj&sp$bpM^YD)wYJ&^h!lC6@S@By2}0*%>y9J1~JMXRlQ`)mN2<nBH`mvA8}%|A-D=Iv@r^U0aNC`u;w6<jjPO<^eESR#D&{PyV4ZDa2RTz?Oj<9t<N>V#CUSBJi)lFU{K!>laGo3B^03IED&cVcx#WoP>!^*$vT%T^vU08fhjNaG~ZMMgG1Wh%gS>|aKNn1-QeYS7(-RE>xQXMF}G_TJdPl4)#%}|8Re^|W0O_>Gr)vSZKWadTf<_Wj&v(6MDH8C@rNy7?+IQ~@fd^=he(jHtVY|N8J?2o=Ffu!E-(OLpqlk=*AE!-Hotf8`oDBslr&_5XcE)}6P3IS{6z~zxZx@EDkIzAcyvZ|u5Fvjm-#@}2`GB{F_~8axHc|#(zanw&EGGMb?k2IZ7Kr(k$P$fYFMxf-xS4oL|#)#+=9<_Rz1(>Ak=jTvj_}2j#V#tLMGyUALw+aA?f9qZ+tH)Gy-SqqR5>K&NPU@)*I8@Anh;n#JGb_q!xV%EGvUM7mDrwxdbTeR?kgte<pyazhp!iOmo5Y<O9dOy(Sf6(ThVvzJ&JAHt2d6PInJ8Db9;-uF=Y3U2F&Bypk&nop)B}ND~9vk*q2L9?AaLWbB!A=tDzbJwP@ZBhgG_qlrp@RK|Gks=kD{+Itk>yDevu`LnTVePpE`Ojj5L>|t(eFobgflkwVyF-QSylbY!sVEn^<kCXH$<(p|8QgW{){OfihU()Jmi9a$-3AHah$vyvo5WtkgkQdEO(H59qoLc)493}-n#b`AyRG)`QeAPJ_n9GG^qE?u-a0WTcmJwVOsr66L8viIZN$9YaLelaikjF9T8P>@!hIH2w``*4pwj%k+?xrEg`@~O_(hjpE^@tL7h2%?c&_-z#ycp;y3e0uL?8#2WH$KbcL#=#(0i$3@x;hocRf`ArVFv>`;dx~+@I7gwqcr1BQ{dvxv-t34y~kDj?|R1cv#--o=9@^!#M|zA#X0_!dUU|i5JL6a`_`ktWe+(xHdRC_>F1V6;MA>s%2rArl#;;UesMMxDX1wT$Y?77K3nlUfk-&@LzgtKFW`vn2KQ|Ie$bzMXw_4k;)_+6NlFq^=%&3%(-~T-XeIdm!I&j3fa1sb?TFBQY$Y_|M&xcY`jI5DhNLA+br4`C9GjS2Jd_My!I*!6{4eeQWvb6(^xrEp&mnPy{UN;RTQ%HtwL_svyX7(%_o5b?`1$Fn2#he96{<s|ZfKh&tbIF#$*Rw}|6>Xd=hQrj(_a4G>RGX~DEY29FGXxhATsS)7>5EUxE_f!O~CaFjRs;BOxtiV5lY^LE+P#unr0#s9;dtC-O&2J4B^pAS^FltRD8@Y$bAiw=*ja+v(HgmGLXT`nK;zTSJj6mRXM{_EZg~=<KR)J<8gi2<E^RuIN!nGRw{}Yz-xNkeM>-obV^`4H^0tftoh4{;zNI$4-*7=EjZ;&6y#4!I0dDc#P0%&l2+QZv`K1NaP%2fJ>|~==XqC>Ns#(gnz~W?q`i^ID?U*Q`nm;?3$^MeZ9mFV^<Jm_S-8PNl2179kCz2J&|WmEH?)GE=_o(&g&l4`ey26of}M7camCl|fYmMFRokWdrpN{k6%qD%Je$8j-B!b*R+gfIpn?-c0csd(??@ZWAeH%ajl_0wej)9Y7JQPAHLRIKyCiLC7L~%+fRVa0X!N{EMKIDiLkj*Tl628z6S)M3njGdhHLGRgfKZ~F-I2VMi;uI-(1Jmr1lgk?=<IH<LZ(nH7v*X6Omr@7;~#!dKu$hvnHva3j2E+Ou!h3vuh7?ZPFqR{kY=K^_y8mFiq-y^g`Cn<tS9(#{L^=v`1L6{`)hJu+cKNpshSML$kezjpPE-4<3Pk<uhwmQ3s=We5&(HHH7^6L)9uZ++0>FRD>jD!4{@oAw?|tNj(Tv&&Q^lZ-r5U!x2e(}i48=4?!|M$#{qLT{6UC^U9ytZ>M+&OVcb6pn*i&VY)HJxm+W<PST9*rIN1b}yT_A8x>>@0EwM-O?S<#K*Bi@$5%qY_z23%SJ54%}NlO7)-u^sqXnOq@=h!C7@py%V5{av)0XM~OHWe$ynk9^L&fmCU(X%Ug)YcwzK)FxkzGdqJ026yzm>;XYUDq}ZNKl8IN0tPef*|O=DmuLFCyWabyy{XFBGqRK)G0#1T>1b<^WeYbem=Y3I`gdNsyQ)&LB5yA0j$lH-YpH9N(D<Oa0_ZbGGK8j{fvP9XUJg4pSZhQF9WR{#z-jpdj{VRA~TwCM_&%<%3h3eSq)3B3~>SwAK(Z6$yyDCX7G|^hiZCFr1viZ)$d9wi3gT6)&IguSxKofgf8|L1vCu3i*IB?QIv%mXw>;H(byNSeAE<9+A5H$Z%{5$!g)f8?LvH7Q*h}a#VBI3bM_cPSY1g0OD@B$hs|L6EY4v#VJ)lA@G31cDa;x$5C_E$IFNLBQelvTD6EMLt(`b*$^q#B4^($ufVpuD=N?Bqj%s&Nq$y*RCG|#?1{+z!nMc4z3scKtr1pLt&W7uF;mN*c2l9q!c!XIY`M`2NSI=%SRY7LU;{opDOLMKb?(l8b=KjXKQAY)35eg6{V!I#Kq8gReJE&#JLXpWqEa8vqc7R?9#&Pfh=6~Rc$5^cQ9}+eB$phGv1Oal8?NGVwwO_wCwY`WSI+Lf8;#p`W&aep*;tJLFmGXGN%0`gcGML(zx(SvF`N>&}15~taR(<CX->1qNkMgB5n4n14!^bjh7zx1~!O$N7J3;`_VTd{)T?)E{yj*6-Q8!EO;Wa1_pv{q0g3nn8qW9~|^{W{e-C__hQ?|!(p|s}&;{Dxq5sS4nnII*EA~zof*uX_k+<K5-e4hbp!bb0Ew>V8yLrCL_1LPsrVADa3b0(@;K*>Sw06>Jj96Dgk;(1zZASEb5(!aJG+vub3))aiUEdEJWZMEEIzLINO;xF`yuCWtv6nZ|S0@I;)z$o%rRj$=q3k%|4mi>ASoV{hvB+KTl$;T($rGFTHm4%<Sc(p|dzw2>&<2tAkf3SA+_T=a`Ue|wm#k_*bcG()peT^EHu-v^Uq9a&FP^`leCV-m5Wo6J2=xK2axhIRH4v1Dp5!n^f20*~#^!=f$fNPxP#@bJTHr8>H5IX&hSUT2WAZ<*1LyEOfo2vp(EdC#y`5^7cJaQw!w)%1vOxkrx2YOl*_RjIZoE@5x0pzdSi0WTcf30y?coAqO_rfklTz388k-T|2bIee#Qczgj&I%6CN0@O4E^0y0`6en9(k=Lk?s>$ak-}qJB8<36w3B^X)Tjn5!2O;_x)P262DPT_qGDC0FUGUzmam0QTtvVt%umdFqu6|=<^9)4w5&gd47=BN4-{s2r1ST_c%ojYwDfxT43LTWM*qLfxLzvL`>f(ouZS-jP--n~tz2^!v*5HsC$tJ};#m1|6?Em~7c;XJQ||E_gVI1j6bQXt?HQlg_F$zYtwQXjDqTP)YOWBkF^*1YSwQ!<F{N#;R!DHoKbQC<K&N~M(tG!5kJ~CBWd5AWQCKgy;k{;VzPU3%y3qD-02yN9(HwC{W2Y(T`aPUlJY_bOS3W5UC~`+3#dej<TVJt`S%X;atfd%aj!fA|x^bs(r2Smcr_0o_={8CXz4rpk@+W;qz7}9l5)8g#0LEH_ky)u)zlL9-M?ZEqgD@agAMV&4yFfT9Xni1J2*ZY_yK#8KoO@%_+QrbIr={z0SAaRrs5BARMjqnDwN3nmGlvC`X2Z$3Fx>cj!bL;{2=Qp3HA);~xT$B?vTkzBF>N^L82V0cP~C_<EWjet^4y|?B`6UZtp;}GGb>V)<kLJ<5va+AX^bLbct-f3f<_$*bgZ|!iXP;Aj%5>!rtG_JQ>DiBk>ZQB?87!SZ%lT$4RM_9QfE!@q04)fb-u2N7h|Xgr@2-dj>=&%v<C5@QD7&naF-~w#0F1Ke-o;t6}u-MewNZ{<#ecz66gj+8>$-^CB2|G@e+|ftbA1j<d!@d>5|w?%KQ>e!H{R_RR!J;fTkHhX+gL!3%8A0xx&C0tb*ImCF!LOe4&x^8PtRsqZ?jt?>3?I5g*W@)GFyQ?eFZ%!7W6${oM@r23X+zK8^vt_+BU#xn6{J<9!Kv{~#?Mk&&a;nixo1{Szw&>tjZclp))h9UU!%RMNou<pw4B`SYh(Gv`Kq&*2J1omm$2V43NLGLgN2W3Pv+b7}1Hm@vfnWnjjJp-31dK_RG;4*0COH3W7l@m9s^7maC;WM0~^P!T{jOn`V(+XWNMC~g`_0B@9!U3?r%V~0u4FplAJ+Klj|BX*%+8+_qN(-;ZtBiJfGMH(4DQSw)k(xD?d+o~drXWQFhnB>)`nyD1I2S}H=<(@mUIaoNh4wyZ^cG9?tWr5srgX=_fnt1i)@e`Q65-AX8MXN3F`c{j{?SYj^BU^Yi0pP$;Sw%7SD~x+Dh8*9Qr59!`fWe8=UdjW5fKxIsV$kT;hQ}XuD+qNxiTStG);|5n$Lf@r3l=@JWiHAu(eIK=+h?Nd>E&P_Z2x#1(#eg=qtE@4CHM$D*l9woQbil~K(g=%QIysjeDLuPPG!=tR5a@=?zvy9RDP0O&A;)_BLMo>*JB10QcE%dhz@Jx1eg<o81U(Zy}EiNEq^2j`mwxf&u%o_c*8qQxtA@^tp#3tU_KEP4u?dhGl9}RAEvdR>nqkWxYB_aKS4aqsC=YmL}_2Yh=4z}ignwr+jrUPyQdi-9Ifl(dJsL)rIu@BqdK{YttRb){8Bw7Np+gJAKIcu*-yvdyt?b<R+u7RXupWj+h@rKbGkRd$(i+SGQQsyl0yJ@T){VZ+B;<LfL8=-&IVo={O$<#ru;uTxE3aq)h+KO3@j54+3Q1c*(&(l(NAIx#Yw4nqK^Tty~OH+8@7pkkFM8zinYgQ@hu#OH2&pqysvxzKP=Mjp*2dk@X^TaE~RtSc95@uXFQMLO)ZnnGP`Ok<U)yNIth9cOStF6o8G|%ZrJ>-qBW{3w6!G9Z<8}+`%Vz~R~9R5?owstO_pkV;g>BZN}%u8xPS_)YCW_Bgf22Hz9MWlTB-M_R3-PF^Vh~!0WT_bKG*vcienpzCI=E@q`51W>UB28IM1$Jn{kW7BO$QjCM4Wdvg6ENc|9^uqybcBY5;cyT$><k2_nhT>do@&05n`2dBR;;;Y23f`SpmVhAP&}IbdILBP=uo*!rKJtiTf-D)mxqwU&zWdSu+a)8bIV!tw7v^>pJ4umVUqj6m)27j)ZJiA6Cn^S#L>zux)^4DhzlsaX!2q-lIZ9ECA5?&d0wsefS>vZ7!0E#DwZ-1_7j5Zo37*r?GP2AQ)jvY?2}urs)Ng&n!QgO5IcJ2_|S2;XSA&ajkpxIupfiQV~3OcORW!A)w_sA9b^Ru^de@qTw?D$T&mlAm6PfuMIu^1j#{0U)*x*lR7NR&`g$OJh2iH62YVy`w&HocPVz6eD$lO0G{Hz|=ZyS;)nVu#Qpw&Nou-#dYOQ-1u^qrLo^1gqIpxE#tJ$-ce`M7>)5aR#rVRQd3XMwNok8ttpymT7S+2u=>YqBkqC19f5A&Jwp5!^I1|a2Uk>-iQpLM9IEGrBeFuiF#Ym@+!)9~1ic7hAh|(=O73lcdTM1>wRnk!ZiAxU%x#IhK}LdCmD#Jgrac$tRE=_SHG7({bh=8?M(5>a*~Suw2O8l4djK7TyGE==YpWR|RUJRSC-K)bZL|PS<U$HKs1Nnoya^s#g%2C4Wb!gyk%l5fZJi`+Q9;4D3NJ(C21;)$>R3Oyn*9mzvIHrHzaWH8$n6#@Nny67DaG=qOYK26d)iXYB`&f_STz75u00_iupavr=!?$+P_QC6u%x(jr3{P&@*1hlOcw>9?q%BM`<#FACktAH$R#dxBPyz+Tlt>qcIMq;^Kfhes__&S`6}_yPxlhe(>OwYNMVb6EUMtqoWet=aps#KSgz|0%_bPN+jx9t8>-v8N-O0-LqckQU-$vGljD$0G@%M(ouTjVE1?ZxbR(KMm4dgrNANd<9N`+B9nYpWlH0CJC>Fla{hmE#dY=u(B}1&2K8zv08<Yzi;(rtI(j!pZhFq4{SAw+$xIS6kW_kJ3Ws?Jt(su9-&~&3&iqe;H>|doZn1d!<r7^9B^TQeSWIk`*7|!i|B*{-xPS$ecBT6oKsUU{MG$GXnO_h2P1{GGnY<Uwoygd$}uGrb`;BMVNJdcZHS9bB058Ql+p|awD!QOnL-+P<@`KH2Q)~kh@-km`XEspLTc)es0II>O&(m00i$<yi3zJGQwS_d1~8sg&r5nlw!e`VN87`p@;H<DAlbf!~Y5(yrn79*U|0+(0@<(RoN(S@#uH)fZ8l#mHbVrt+#cMtj}x&(}Ff#KDn6|(kl`y(3(e`fZZ=3%qmVTra1D&Q~*11&hqhRjd%(5_V_u2&iy9F(<t`J|@(lCssf+KYyb>Dm4%)}P2W-iD2gloz`+CT-D6iC?z&Nhyt!+0hleB5o)%wCSe@Cys9EgiWyG%J;~KK9nz;`Z+K-Gs#R*ok@<ZC1G#gqs(lQ{vYt=qMBb~bhNF?@!h0QTjV5olOGU97oWF2phDkGu9`s4q^f+po+hMKEP?1BmNH-Glk>Q1TK(F6SI-m+G>7M(sh}-sLtK$(bd_B+8)JgJn{8vor9mO?<ySX{5Yg<UXzRwKxP?mUgV~#7{N(dt$=GU8jS$4^Ah%FUzAY70_-(+%=$=b^$(IIXQ6O2G{)GIBokQr{Y*+lq5vD)A3<{n*BCGh2++L(S^k;z1@eCcL^cw=lLKYCv;@E>pZG1jKyJ-t~^W<_Qh00Jr&e|-J-~sw@I_no|4N+eqc*mq#p2p=(tANBf^SxN8IPNmY;q>lFHGY&hDrTrHj%}81Q%e$%YlnPPDcH;rQreH4;cRW=4ilh1x%LRyhtJmN)+wmUXPLykT|pz|sr1p=#e2(~q39+7KM>loS4r4FS3HN3$%;s1u?r2sXHNdx|GuIdJPptiXe-WIZRz#au>@mqC*U=ql%~X3Cq`Jp12EUx|HJmkiLkaA@P=o|*KWH#_14Gh=@=9g(J-$4If-Vb)MAX2+d&ZdAFld6ok_ua_B`yMpjh+~+<fV6`B1XyEQ3*{z<3&I*arDb)yzj5h_JH2VBwCRNm-6NiL=S+l<_)P*R8o&1qLG-m-wimK)E;omXFMOGR@6Tb1iyIu+&Q53DN2qf(nJ98URcu(_KqE3`IxQDVLKheG|aJF<3axP{u$y#2~kgxNs}`r0eG>jU5M_+g8)rLE3~&ltuRc{p!9489diiISfomGY!}nItqL=6(nDIkRJZLW`b$Y<kBp2+5IlI-OPt|)h+*6QCpoyRjEr1neDA<(SvqdHa&au^&-*{y5i|JsHSh8h|>+RFcGBLq*Yz$KHVQ&J#^HjU5QTQF^!g?RDF>!GF4082(U=;kFA?7ve~+z;#Y%aF(*fa-)L+8)M+XFSxuF}I1I;a)Go03+BhjETt_rOd-)$)WqQQ-dDR8CzD87E&I2<-`vh~vwaFSvUo1{IxK25a(YC)LJtdBgCDK$?<x<uc;hA6|_hl>riQsxoumf^!h}1_`A{A>!(SqN^VPU>x?mH>pDlnHgo^J{gP6u9rs0r5M)=vifOdjJYX_nmyvm!8xt?_@CAoT=Cuu%Kez+Wo1PkZ2m$?7eF-e0ktM@(V>YWXNpiMA0yf>B6pepNSzksvm78>iGT0BrmQrOV(@xc5J!Is$*dJq4YC3=;3Q&j8lE&trgRy^i!z2>w?Yo-lG9652Fw{e3uyBIzp2%1{(+?SWgB(LipSkCed3{26h1-UR7T3TN9$&APE;x~8Q(hOA=(8)~ayF$)!zXdBR=w^Mi%JFici(VH?@mk)L!P&1cKB$XzNn(at%7DD7SMfJmHx4pNS+EtJjjK3-rD#Yp?JrpVecu;RhB-AWlj%@#cUN-#&q^!4xxkzZ2M6(l<A)G}3B&X23)Vb~LXQiBZW}YPi7E=nQjb=L+$2Q0M(M5=CcV*QUA}pQi%_z_Y@?@6?fMcUmPhA7gX{MS{d08jsdc8bWbl$!UD~bZtQ{{*XmF?Aoz7;W39@^L%$|RW~@q&!Yw?%ay85JQ|P7@bU+#?^b;|Kq23_HvY;G-Su7t+Ll*T-!~Au$Mjfi+fEF4!AlO<iHcH`k``@*C<l@~7`vx{Vw$$lU))kE+|onA4c0>C)hadsNC@R&2jUgH_)ilevbW_=kr+Y8Z%A4Mr9Wnn!8F`KBtJswGMGN{T`Zg?tLWMAy*6R&lahKaljbMI)zq@`h!6LvtL4lRaG6S8WfT&!TiXA`Xay_$QBPkxyLdg{XK)QwOzStL0`Y?$-cI_gtFk0dtg7aP|qZYq-0n5sHb3po@4bCH|be6=gN-LfkJKp&(>(h;{>QvDu1|gZs)0%l@k^c4RHR8t}r8TOrhH%4JX7i<|-Tju)qN`OF)CzP|TKv!%kP&(XUXK^GS5j8k9BF;P*=>>$UcH&Mos)XY$Tl(esLS$MCmHzv_G2wOPpZY695f4-{trn&-gNyFEiP(gG=L?o>}E*-D76OKx?<zHscJC+G@8XjAyEizdTNYS_2TzDtX_k+7VOW_z~JhUcODtWr$+KS~%4Qm~ozBur~;ZA?KWzkQq9I5)$4mbPJ*v?3_EWgt{-FW)jX_6|;xwGSesTLg9D3ajT#%#;|f}w%sGwJi37rcc&9OjYX$hg1X(QRs?^Y9sGpTrB^KYGf*@J9k5#SACX7JNFOc^Ch$VdduJ`w@3kawX)b|D-e&Sw6P&ybh_1>40f~_dWM6RrI3E<#I8rE&qRD!6Q;#?gIqMSA>G=as#3Bpbo%2Y>ca{B1jM8Zgo~A&DrXE{r~8S;?S`4e$L5&RtVMhw+#J16kL)1QpYt!DNy6R&*zzA!u`pKzN~q>pCJc(X$WzlS}NPX{U*QrGcv6!u%L7Dtr2i0q`O_ROla`SMRS5vcmP822i}7c)NmBb5}zS=Ie<b64h}ktp9@t$NOXM+7g>EzpOoTloC}e6R`LUV7>!_)byOfQ>zM@jGF?Yix!$oFe&;J%UkLpdavWZcc<JQ_tN^#*1`&CP;bW}kcIr(z569>8a4_jB{_jJ^SYNF~Xt9OavzAQ-W}$y}n;4K2XP<-}TZ^8I+ojvhv(xYp_rrp9J>qr21LrxVK&99rEmDTN)IZ%^=^tq^1_uJ!*tr5t<%71VLiRB*M4-yd@F8NEh>efmEl%;<O67YBkRwNO92|(IR^Q=LPO1H|K!trErVj=BRU4_+^d;YID&QS1;d8JnH27mVj1U!)Jq0%T5^9gw<|v}8c3dQasQI(LVdHl<UzCGq#Gsd9<sw@CxLE{CWz5K;jgsDrRm{!MO0}czrGxn)o(3zF(4&$GA?kM!!m1uXqgIfbfRaK=XonN5-u%7bWCfjaEtnRIL5Vy0GE4g1FbeAgg747<d671W1ujP>Unb}bVNL}(@Z@eRQG%oe@TToUu{Om5EM69Tplr>Zx%4vz>^HNd%(++*Kdp=R0WCBZd7ClWalodYu#q8kk_iHj{9<S+t}xG6X=_A<YvXtg%h?t(r%AQVet~HLS#tl`SbUz=20O`<@&WD0?J|Rr#W;obyn}2A8>7X3l<Rp~o3e2RxYL?`s2PYqBwEs3Nfr+jA+53IDSIxCns(vzAnlxiLhXlMs=9eQ6sQ4y;nEgS`MBgo_+n<ECt3n4#VBcGbS!P|L1oEjK1H>y>w{5TTl%b}L@iJF;(;loMK#MZw{s`s-LyeSbhRq5Yon+o3W23j7<h%sc+F>Sf|VPBvn?QwqzARy()CQv(M;I!IZkK{nU`zMr4lduSR~6aSVxpjKPZfw-k&gQMU`TmS(!Fulde1poN+}`8f$q04r0Q$DiQpFKQT`|VgY<ftyKi-BG8ORJBvxI8if)Z9v&3RZBV6xh?C|KvTM@<Pcuds`V*HylTZO+VWoD;!g6Mg7ZeX{$9^ecS<><-VoGD4sprqiwbvVGpzZR1<@H&Czq)r7RY)J`*8N+-=%H$w6kkkKXR*b>D8nmZ8^&3eXO$s1mM<qo+5f^l0%!okd3be5$`E*kpb*hapqIWGL8bnJ4K1ik@mIO{f4rRo5a$+_gOC{F|6YO(J9rl^h?KcBRwEAR%K(l-YgjtkAUP5&_QROr81-vV+{iwyDiR=EpykBOS<yhiUEhW@Q}v-<FT3&*a5TNc?N>~0sF?Fs28QBG*-bQzg7|tIiIzICE#D2+l0Zm`r3_9-5vfi%d_$MY>7@ox#5!f}MS-j^0V}v!B4L^pk7*O_#8WFoKCE#tgq%+xT#;rH5LuJZiIFf7yarh%vz9R5Mkt>S{x!*_>Lxt*tL!-2VFO6@0QupTgsp3Jj~pC`lle#i2YJ>iKtO>H5h6X2ZZqZ42CpX0c`sK<v=7S@chAvCradR5WN2ld>~_E(K!9%m5m#(KYJ6h9VZU;=7LBpk@Kn^i>c2-Li@|)p1{5reGgwBYm<&Zp&#{{stV==N#efGuADo;45ro^RCxN?ICL{_^_SkU+!uX$!Q-Z=SP4&{fN<{Qn95;xq*sKl2?1-;WUL+D&F&VRTfty@O7wfGJeKa_xg^BZ%O6E^#XWfsx5$Nf(|5xoh`?gWAYB-@S4FVJU(Hl+i=Ly$x2XRxO7Z_Nnp2#D;ZfVA7_+M(d5v*}Q$SQOiavvq{1fS5YL5>!qL%#h>qg65*nT#1aBvL0-aVS^?^hEif`OwC|hWhYp^T3Q=*JTkSr!7R)4W!=zn&n(2IWVavIglg_3=9mwfWSCU9HWO^toDCuw{m0ul!E|yDjcG3tu+9ca49J%DRbK;l8_xdKg>wcF$_flN&;8{jb}-7;J`dQn46F|F!~ta;qgp>aFDoOuAR8;>M9~BxG=hh$1<0%iSDsflM&IxM?37oz$-7LV4GGWtyP?Dc+DH$En3X4QH4p@ma4_Ewhoz4sfuW3Vm4&+^^_dV4O3ewRJSfqovKIm!7SoL<Jqj@g%%Z9UDJ_^Orq*yTjQsq?Vagou7g5$U`GVCf&ya74#N(+4zrLL7#JA(5qgTj$<<Z9oyw%YR-Ft-lZnck`Ox?u1q3WZHh{sx^H5L_aiIVxh=9QX5RsHJCOR-{6T)Ov8$4_X5$QG4=uKQgTyudSEO}uxm|5ej4^+ou!HL|5lQNq7h^&ufA<{S*3!RJ#Z74n>E*}ZQ^K^6+@H}7_Au=oxpui#`1c>C3fxO&dLWBj60vI?jU#0ROgN8a_0pxN?*!v^~AXu2AWdRBej3?vi(81DDZp3UB-mQGcL&QFO(0DXFAT}>V^%{IUppmio@t{)V(jWxq^&a}7pSHXD>E$otEmZeq&$kknuYaC9;#!CO*NaR4_%!`?{a5Rn^WmmHyRTHt#7kCp@1@Q7cle#|3-fW=^VTl^#r}NmjBD307dus#-_^16m-eqt)Wlwg%FnB9burT&uRq=W*D;%$uRV3K{!-WG(?mzk!_~idml59=6Y($aGWqe+wVgS2rF!}yBObaUv*Oz3Jl0){>o-^Od#-F>=!w32so(#sj@ikW+^3hU|H_`&$ewt2hkojajLGP0xi{A*cLfX&T;LD^1&-qLp>(yoVGRr<CB2~7v5^zIFGT6={LVF<kS_K{iTWbnVm6-Tb*E?HmN(w&H4CT}c2lS$O7waWpKE%@@26S47%#%HWZLTi9hXvoS&U4Ib$|wQ4aAHc<HhI-FE0z(_D;1erCilbME2y_IQIGL6AZ_ugbqFyEHWgeGMOa2OL`L?FSs^2m9p)(vfE76_Lyqfx8qi_n-d{QgnFIof<x`%ViAJ7L-P2ryUPP%zbarTpqAa{XUCgVCMa3gNuDQ(1`r1tIFCq6@A4cm=QaCj#72XBb_c*lb7%>#o%@ZXubPVEnPWq9p%m+!#I0!jmA76`9g;*U!RD3{=|m^T%ZJI98b|sjI#_?SR(z<%c3C+OcEu}BGM9}`bxFslFSm+#s<piPeOIZ9Z;yNbniA<@L`%XF<lsQHbQ~P|l(#sP)Jtq#-`KWR0%7Uh$N%(cXR|&z)1<Hbq*yDjLW9AD&0>8#-t*p8$5egdmx<7^IR~>C4d=1I(W<*?{7ih`f30`)h4xK3lP?c@d1^q+ti1S-(TG@u$lW|2*g9A`A9ewfFwBAv#S;Pq@A5jANQre(N&|<8$HJl_*~a5kT%5D9(L5Uz6c>2$*yW-CRtN!6L|mRu-LrHr5g;ofp=uli?#_`|U@gc}EM8h<m`Qw}?qc?BKMxu}3rs>K<+?m(Gb}m&xWP4=ZxAoqB0VAnTxw3J)MDX~A;h!5bJ=~oK8-Tc^?7NR?M9nhQs>ne9lu>m%<2|KB<2mOUg724i#@7HBnqv_p>K*Kbbry}tR#hzp~k48eO{14PEpG4E3jCd6kG9OAq6C&{o9|P6uG3wXac3*9|dxW?Lt%YZ*morXVZ3JSlz19bLQgU22xlmt36bih-j;}tG6P<Ga)1aiO-3Ie-rt!%gn}(|M;sLRnpD3R3X@wnvR%C)mPW2WgCp9;Zk{j(Mr$cn{YB_;Lq)gOpSI?6{B2@5~Zj_!_&f&VKk+PGRa_*kw`-2i&Llxf)WFgSIPP?kP0P)l!W$Gt)gDT0HoZ76BLbx@|`-#HiN;^wqli#^Z{CJhFBwi$xfWIP)_)vjU-S+S<L?Um2XKe=%a)rOo5o8m!wvDRrXz@e{TqiIMP)*noUL%v0u6DnBIB~Z`vnn#`m|bnrmwGU2HN~``pQA{Bs=BT^YI8Gt6R3Z_oKp#aD>z>KYKX;ZIq5pM2EW5q<Dr(MXB5jy`(Nr70{Gznn9YQXzC-SNYq!7g2qI!~uf}C4z)O0|pTw3I#$02oNX{Bn%`#fUux|1ri7*5C8&!C=(bgkU)S2c<>-{Ai-ck1Op;K25`Ut0x_5XL0|#{2@oIzB+!BaARIuEFn}f!ECLA}NH~D-;6X%y1k!+_9!MYoNI(z<5g-tRB0+zZb}RpOM`ksPnyNyj%*Ntm#c#V@;nwHeXEg5IF5C5-Z(X-pC(>e0y^h{B=s>oS9}oJVJFD;360f^G{Wa$1Lq9=e=PWr%-gS-VX)k6fU-a;JY`Nt3%)|OJT+oxN^6toS_4hKyJ7hj~>EJ*I)6F%G%4o3lH_zi(4Y{>3Z<F@8@=@LPFfF1|O?sRZaTY)dr{aUfJ|;T&!$CsQRk@oK6nf$6N7r@bx47Lbl#Ge)SSz<uXV*txOx(%51GATmi;0mQUvk8&)od|s@_l<tw({ZZUh@%YN7XuJeATa#XoC5A9CpumDw`u>XU*DY|3!$27c!@vL_blAa$JUXbx*%ngjvCCRFA4&w=p$S_mx$ZCOTu;*h!`?Cd5-WoL{GDd#=eb7}M}Uy=V7%Tf&tML$}^_uJo?gI%$LH<4X=k@3FZz4;vn~xmmSxe@&^a&cWRFsdJ~UU64+CJ6+fDw2*a|x80*iC)}^$r;+wre{sJL*EFL)&o&wxdwJyiZmu2SxJE_9q>&2R>JTgVnWo#v=Ydb?{S@ZiO?<i^npH5?Yt3an?Zw^IPHhmwMp(?>A4q(D>#V6EbL!GXb)OuVYO#ldFKzo$U1(0x9d$unKt@4xj|Pb2G|+&8>sMcwdby!=y`AXs^4gPHPxUAs%Y(suz=*7#rE)A3m|sVM6KUC9vxm0F&dYMgnHcQrx|wI0)Gt%BEG*x<NUpw)i~<V@2ap3G4<Hf<pg<-PB&>O#3)Qm#5lL$LiZ6ttA}Ur+6G{qJFd6$WH=PkeRSgucxKfhS8XL#clUU#blx}y=(lJkw+TfhIgk8jGG9nKqoUqt>4EM2&h&v0s3kv`WcoaMjg(WX>W?v|jPN)=hDy6k60Fs~s^FRO?8WaiT0dX`O5Cb)>I|M=s)XR?}#7HTgX`m2t$Pony1_nR?002M$qR|Ly4-$dIFb+Lp78XLW=-c%CKB^vO_%8+Fi;n^b2jN#+Rn@y07S0z7im`b~PM-HBKU{WoyoPJx=5$yQ=g<l1`Eh@9onSkO28J%STf*Qn#%oR45!0Pq*S?0^q%Q&p_tkfOYy{IvPcFbv#DP!e*1c_>0tYtBDwi}}sZcf`QKGxhJgVS~lFXe@8*P<L-DncmeWg<PYn#nnG`?UK?v;wCPXIx6yaI>|E6JM5K8CC_%Kd39Qws1N4$I96*)~xkF&2UvQXR1sDN8hK^e@d7T%@nI1gAZx*pWY>n8343`vt7&v(-Ql1$f@ZsO<LL9}|2*FQfNo4rhka1s=Sd|3W4-*~Lss(pVGFH?ESY@~GAIejcL_du(J_qgPizB{~-m4hmDraWeFBqkT#!`Z7srA}{SqjWr|vQ=<u^Nts#WIRJ~hOi}eX=>%M@D?m8|u1>n&(~^_)vEKl&#cOrC68aSANy)qkP(!CpJ!-|vu$A3tOMo^N$OeWvH*NBgUCJBhJJ7Cdg{jXA-cs?Vt%ZW)y&AP!HEC->N7SIUrBWb`A~&RuXCbq(MV~Swj0kX=A&G*JzRT^3WXj%)D*-mhPdsU-4bqT`jq&tIBXcFb^E`eGOVXxqzSfU<gp3YH00sB*w|%V=AD@vqXuEFV;Lu(8^jfK1n6W*na906|1XeG?7t!mybj=m(rMUFY(PmEgfwxFW?P}DO)%5G{$Y!nTA3W6nEB&@OdhBs`iHq9kff!WLNc{vxeubmrHevvcy%rFI<p+=Ou9$~M`xYM<3Ka%h=sBlxpZTm*ypI$ww;9~^q?3L5Q5#C@GGL$qJ?La_+P&@)SSsJ?HSAF7ZGd!*hg?Ma^VQb}4R9$#`lz%%a33+kwd~>AZ64m4ZVChv1Y%x?#$;59)&fTU)<w3)Tbp`aXTRs~J!x|xaKOSTmCf$Jd@cV3&z!7wr#UR)CE<w_xo%aJ&<$k!C6;p!6J@*ji_f)#FDY%#gw{oO)X0e*7>zYtRwk?jsn^o~{e`kI5m@fz1sWj7nK`gTEZ(55e>HlpTb+*tgN1;BS+8<m$`80&*wvvAV40o<P5eRm8}V)r5bH&)0p9X6=YVK+N%~6^S4^A|bLT)nd$>(~C1^!?^<zj^A_K%AaG2Dmw_d0nfA(JmLgPDQluvRPy*kq2)C~w!MLY%EvbhVXpek64%75Wh+Datnm;2j*V+fU~;5$(#{;7lzcgHL^XOT!SvjC-UFpCiZ-qK<toqn=`kFNV1(?CWV=tU$1?wI1Zcb=M72?6E4d0ZHJM3wNI%Wn-g=kRker^)vVq>80;66+&60@T7Rp$z7iTd9C|<faOBpHggZ69ywS79>pnQ$3dF!Ryu+^Q+Yq7lX=+D$Hu!m^MXQoo7}9807$IZ=8H4)UEvkvoohOzJI{5-OdG5t+7hOjMDoqqKpTutt_AP8cyyf?{LCFBt<#1021*9vz_;wF!!&-Raa9oGP**-Mj462tS#WIlGnL}(Nm3ixF@mBf33J3|F0C**uqx(8<1_-NbOB#=Oyy4b&UI(W`7p&r4sDbg$hL@{H(wGHj6L|7Y35#>XzKJnadVw%oAs{VmTP<F@s`%W7_bYvSB?`35{usQmPl8WR2KmwU}GT*z5xT){neHh9<wjuFKo#ydoj$(4==<*CeFQ)C4yCLjM#5!0O$EWc^}g4ieL3`MLrmtLF2s4ggef9(uANx^rSHllW3qTu^ha0Y8R3$|C)0wQZ%i?ZAL=h9y*#3y<oag{Jxs7(1QIJB$@GfdJ<I?{=tXYd*GH!90ndrLzs=KvI!j>{A>yO4U#0%g9waxcAmy#WyAv-vV?2olby_hkK43-3ED6jMEbmlnc%FNKgBYn4Er_8J!_({p%h&JrhhibCL|8L=b{Yw4R$qn@j7g4@pTFZ4GmV3=T#GNC)J`KKyabo#~e%OL6ou$LM($#Px&7><z-x(hdnwM{1<2EHxFC<(QnQ!=1OyD44-<;r+eb>$I9=RpofbN4=Ra^HDMrHxG*7Nhn}0bRfYqVCX8?Xui3nS_K8{`bqJZT0U74D!nVaq#(|g=6RS@<<Y-Q8b!5ZRihwQ8ORVdQZuFQaZPI!$x}|WF>O)h_VOngjzA>p@2*NjuNcpO&y%%Utqwd^v_QAoS2KfE7SOQxzdbdh+fn7WJ599sNP6))v}s6<sYyQN(*|WORvG0}z2ffcB8fO9g_3J!EW=qg%W5s-hDAupDEJ!6cp19^&P5aP3U+n;UOIM2zNm`w+vH^{kC2@rp46hVZUJF4raHNZMyi*!Vff_E$Y5svz*@v0A~A;r?a&bY5)K@Ykx+_4f&8!Qdu%um<)}}d+hZPah|Ow9j>|Gsg-MlyBuEKuJpoJzo!zZ(*oUaZ(@O=SH)5`y+&gif0c9zzE3$v|#|(9N3k!P2)Gn*`>2=D@M13U3Cz(BDd&lEXfb>$prRM+I^J*Y>q^kGM{P#ZZHAuEvnmHK@<+WJpU|Tzztfwd{5pp?bR-`(6pZS9-tUtH`;w9+4S|T#_)D{CE4bVPL@LZkpv-U92<{_J3xEmUQo|)6VK@kWK!Uq4+F&D)PSh4uTzDrhH*IlUdCA)oXD^j%eMN7l>Uol`o;l)r^S9+RHRoN`~V<mhk&TNiG6p*iQg=34ff<145SrG}PzFUSrmwv5FIMkxYhmS<~2Ui{0<3goHTJlGQr@95u4D4ozSnG!6xxHDHrsUrAYNy)#q0#v{2UuT%Bx^dbsXJrMjYa5Uw#!lO<c<TYAEwb1YmO$JUpvszfCLtPrMfuH^C53D6lV1OZgxm>;$p;!ybwdC{cwBksAecv_E1rO2nA~Bbr2u6D-h09&Mf*Oi%K;_*d-RRICi2i1X5L&1x-qKemL5aA$n{+fz2SCkWfqO`&u&3vlY#<WWhWiyQ9LPk7}Xt7UvZh+Yg1FrAA9%-oJ+4cY!kxz0IWnhLB2Z+_I(QL#QOpd%d?h06tz04T&;dNZj@p*F+STH@}Fsq*7>8R}wGpGyvCW)@kaauiF}A^32Ln1OeMm-5$uC?;kw)(LL;bWns}nOnh;_`WUn=z$cHeJV63y<Ry|0QVJMh^x+^hSVQ{MDrN=LJNA99{v*PmIVz8DJwt)|E4;OHcOeyDuh{{pLvRw&q0wKz9RQH8LfbJ4=6;3p7R%GqbhbH}i4t`iZyz4!T1X~=?KF881PVt}0;y{+9)XHLBK=ls8?D_PwqfGkd8SesRApb=5p)Wwu>~Ap>a+bw;C^C}_r8hd>?eRV@cUfaVhl;%o<5mDGsF%I$^}X5rCBK{0tG;;JegE8Ddn%r4hSq@1AJO%l_CEnm#RXfD>U2}+mNVjgU+#*2D3XGE+`B0#Aph1S#d?4C`u~sC<^A|k$9HpeZ;wSFCSge0~OvPR4wn?eZ2ey@W!+*nFGRgHE)j+0NyMppA<XANo$mpCz4UfDu&O0m0u7G+$hFtcndR{u$QRqr5NYi;`~(AL2igVDB^(G8-*j!maZb1!xkn9Xw09x{up`14fH#~OGHt?4{Z)!Qf@SYME|#^-&hV50;q4AK1j$LIfE7=6sanV?7Ki|98tHhpm1GAOIKQ(JJd%qd+q!M0^L7XGbT}srxj^1LQjR5`|OwV*f({$YBgV}9aY=nb1CLnV!<3wM;lN;245_tOPjQn^!@3VJx#C~JcmRW2wx}DvH)jb?6(;d^dkj62PzjWBvwWeZI^h7#(vstr)6RZD4=@{0HvwjmJp_EDtssesOn35{Gen#91COl-Clchaq~3_6uR65i2{Z|Ow~&CsW8jB#4o%7LWImr=0!C?V0PVOL#^p~e(M~RM+r&i`~k<u%f@gO)VY=o31O2IUW%1J5N13xfr#+U+XsVTu_&^uzJDF~2No1d1+oL5>H<A13<mVN|HWT8>*Yj9rvqCufT3?@kg&vsn5{d8XnD49HQIZQXHcuvvW_gK0XtNHLa;~ytHooc7j%U*e{&eO#)5!~fgl>QAQuDBLTw@jf%^$xFvkh*3H&i(tG-~{=Mp0dJUI`b@Zml?fsA{DBS`i=^VlK?HXC`vihv~Z=$nVKzLRdTyN#(v1u&n>4$_B;R%0`m4K!Vw^&-Cz1opy(b)!SKrd;l}EwKw~Tkja$jc(*K=6_|HsC|KMXKr|DLGD+uUpbJCq5?ujuA@A%ny6|Jl6MndAufG<&<|F2Sx-jn0sqQdy?gSp%asW0>W~Q3Nt;#OscF=^gpYbplyoCuq}KA1dhRAVS21qZ4aa{asLpJ1s8*rDDQ?e0Nqw9(lanxiLpVyT#Sx;!?!oX%XZ<iW!rTHoKy3!tp@>h1>*D;mSSt-UGcwSJnUw6sZ|9=-Ajz@RK#_QD1hmq!gIbQeuFqUe4Zo{fQ%qu-<;mk-uXGgB?<)wt(8&HMXufo_+%P;_WDtg&-oL>q;xFK#5v-O19v!5lco?Pyda73rB~lg+XddUnRMMRA%G$!pMa4&$UJyIR({3O_plD0~Eir%Zz2%{x2iy?VBk0FDx(sRorR{@bRut|#22UV2UIlLg<cjfu-zVLrgr=NJood#C0PkGcNV^xpNJ3)(&?M3!^-CfvD=??fJZx3)rrT==r$1Jg8;avK#(j}BIe7$!Ct2Fc_W+1&7yyxAc%7b<tV?fIi0hPqtv|+L{*MFlgBED2;uNpy-K_5OW)%?*kp_0mSP`pSU;<t+@pG@XDqrx4Mvp0GfBzXS$l7v?B!F1jm}yx!rCGP@VrE_{j0%;l`qMwE&<(HoS#R;NA%PNg?3cpe!|QcJxEV)g-VL|16$iw*3~(7}IC-@WB3Yz%P40lakz>u97&Fq5oWdZmir?t5Y|AkQCs`OLtYl*!sx9g}s5#HZ)hkPq%_&faun7dVCYvo}%^JsXkJUJH{Qa}bca<?9mQgbo%LuD9cd_g2i?nG7e*WE9mNR)TJT$PD3kZekJ_2?&F2%>h3I0%HC>srw_Ii1~oqN5LsA|GCib}Fr-!h#uhj~!;@O(Mu*lJsLqk&fVV!5xwfe!}1HP%(_oDCWs<iiu7k3`(eLJX=ma>==HD-iFZhjV>~BbfR+Mq)RXLjsmv0~r`_gvH2Din}rHv+Vh7=0(FE$XEG4A1M$iIAiGI(s~YJQ(gtx0Gf*~Z_I+kv@h=7*GbLmiCBT&*Ly)9o4{`bLJ&P(TV@2-2n4|u+F+<pe7~C_OA<=r|1^;9<k*Eq8qM=0oQfMa!r6ZGxZOd49NMMcOu{B`8?0GRd^MwXi2R}qU+X4^@kv}+0&YL@h}hRWuuLBxAB;IXi%uhNcFk|hY$#u4hQZg&VcBh`C$r&Uo+{+!`}yNE__(++FbH2mI?;TIyHzZ!;-ZE35vAt@FUl-b_dFtsf_NvUW_*058-z{iDu4~s%gr5sU|FM6&2zj1?gDkOTyxn18CEjwr3x|EtvzW)G7o}ck-M)A7#Gbjn?gqZTs6uInw5VxXxfqV6$aZSb`fA3d`wO25S>`3Z--_&B>RA<qV;}#G(-sNNqn##^)E50vg8y6FG?Uf;)%)c6^_rHHb|d$w*#BnE_N`_TtvTQfK12Nf~ULf4Hy9rr#0I3Eq3YD(CuI1r|Mojg)lAW<oqE)3|G<^pYv7SBC!QXp*U?EBp-;*mKD@`4ky;~qjr}XAV^diR&o__`Wcij9HYkpzFz;s_h6DuEJMzYB=i@qF9y5E#9dQNpn0Lm+hpoj!jhM<2BaWAYhBk>GDDw$?n-3atA1!YTc8AH=|Q1lQwDiAGO-u6u{2q4dka87*5bwgh~6k9ZHGaRUo7ih1gb~Iv|r0EGYq7WeH-3@(B&#ZN))wKf}VIB1wOg>!-UXxFIT^5a`jKHC8IFw)!PtE5nHgN2QaJAVG>q8DHi}@ycz`iPT;g726M`z?*R`$54%|%k%RB*!*SRzIFSe<P2F`F%cqAGY){ipQDmR&uX+LOw&c(+|M~3neZ;_h+4#SGkaAK9Ib7Ch-^^|-Jh(t>USoyzUg8=>jAjat*r9=n&kmScgc-qM3JB8fL!ly-HhlrFwa9m4Ym(~SOm6F=aUH|3dZ!S;YcL*pd%1(S)`k>tB#q|_+M=&*<z(3;!Brg1>cvY|D2i{fQQ+86;&l&f5g;Gr+dh($o>w0tJAm%^0@MH2bP&>2^>5n$+wvSkT^MQ_7uwc2Tr>x>+v(8(DZ>T2UQC+%5y_d=;?wy!l1vA+HKYF{ntH4rqWA$W(@ofV0}+>=gcJYCA_q<}J6owu>|yDmsIP@n_s|nsXmO&Ugfbaf7a-QzX3r-W@hVMe{>)#$T@83-OJ0JUs;CR7HMl@32>h(nH1b3e+Du%KuU`xFw6w3e&?eis1##^rmYx}}%24Hy@)b1~5^%eclgA5Y#z;Ls?Vge9c-cGvK=bvOs6by~U2>TzW0b9qr4+7wWXhELHWl36K9kK0zBwk1V{o4f@Kn-zbB$tQ1BX6HIIk@`2!72fGg&DjTMXQIa{k>eRfL!`X)^k-4^FHISbH9+B>nYGnkGs)#;?vxD^35O{(j%T?M1M=2PlRr@8^O>aaHvS>vzIrh9@H%P^!)7zV$}ombCb&Sv|^j($KC2*cE)D>Be>;S8%vd$g*E`YovaNxQ5w#l-6UiDM3RK6*3_iWG7h)Y0M*w#)OoY(#hqJv#4tB)E^7%)h)J_K%2{^O|a58`)cgP3@;6>?@Jp3cK35aKYG>}`t17!RPkPnzW*Y|O~Yz5?`bBXGzy=X|BO44AomGp0LOZ5j<wCz2;KR%^;aqs7>ywYKr{f)3?ek<Qgi#Zk`Ri4oMA|rs#tkekzYxMF#R$$(GIj4n-HbkRH89RN)rKgRPnA)g9%tv-H49Zjd+&tL`f~4-EwGf`PXG531+Q?Qu4>h;OJ70cuKCE`P03RzaeiyyJ<amJ+TVpZj>nSri_$k!)-~976?z}ab+{LBp#nUgSa>$nIj(-INbwR;|Nj|@x#f?3_fYd3-w7#$RDM|2Ko0QD&A59pXT#E3eZ=>1RfW)O}TMZT4;6kOTh)Dt>uL>)%%;kU>}EJSORSm>%d@H%GH4fWBsdC$u*Nl)#*)oK1qV0<9^2>d+DevK$cXIeFMmbs>R2X$MZ`Vti-sO_0~49KZ~%#IL@dkt%+t{qq@ip&!z>oZjNXuvpC`wXt?5PRn$iLbV4c>1YyHrHLWT_5B?6OhOE-d%`4d=Eg<ah7Ub{kcC87)ge4ZEAnZB{Dy_OtUQ=C%URdKiq>sHu8Ig3A@H?;pLYw?E=@CF?rI%nE3lrcBCg_X+rb4q*V1jyA*q+NcjS&ngpq?0*CUG-+!+C?zJb4Uk_XFZ4RCUpM5YD>KtEu^?GxS0`g<FtK33Aw?b~;r;Y?sqL^hHhyn>fDg!*_-}PZ(|saNwiF6v86EDvTbuUHR3=7|V<FqqrXeMOK@_WP`rFRc!wTvF|!=vy#$E=pH<8F(J2%VA7~UNY;v6w$RNGFgTOm;4}Qcx0C0_UkD{#EXe8l_24n=oJ<ff42lz5asQK8FGwQT;H)+ZOD!8m%Xd<aj0?hZSQn|P&HtE_4{Ht^Aar(loV-oWyE=sg=;C-Iy51LxDi!?FMsRV!@1)s+YFX3M{-slLY&BYPTeCJdr=v-bXGXw^C@4)lo{sMtWc9Z$4vc+gjUEVPami=QYHVRv7N?H8lI=Jv0(+d%l(3*neVswxz(=dnpUw53vREM_cV}UNs+oPF_T|m2FQQW4-FpKfS!`hrrj%-XEGr?dmZpvZE9QJo>=1xcf?e*0d-1}F8Um&(&$Vlj3CpwV<&y3;7hJe4PytatG0^hYN6rYPDq-31YTcx>-bt<*jXXI18y!yqMUJgLW~t6Gtj=pI5x2QgMo*-v#~GIDkXLmgkt5;*c)bYKoWWpp9pMC-_~naWFwu2hGO2kFSuWI@aKc)Pn`-cCO7SaK<gPt#F=GbQiji+e>EYZJLd~Hre8eKCmd-tmJ(##pV9CUzuJAKOUq)21+Ni{p5z%!k#o?D@5ub~0ZvI@qQJZw30YMWta0EugVgCRPQscdtGtl#4pe{#mZnK*%)D_x^9BBQVzYY+~W@b2=g4x>><ckF@k&6bZwlfd%2+x6Q;es<@7%b%(g6`RJFbY%xI;e`()XNJI2f21&H^-0h=#<0Y_RoiIL@8^6^%{><rH^|T@ZhMt-wOygiIo(VH6~MgYh{Ky71f&T6x>5LS5~sf^nL10SQXd7flb|OT@r5M=|zB@eM!G*OdI!FY+$L8St@8>)8!{ZBoR>P*~_Iypm-pk^+wi+xWf`95~~4S-Tz2qsQOs)#AZ5As)E(<5PA%*lOH@QN(WI00r8TO9Bt(JVRi{Fjir(W<sYlWCe@T+f*lOEy0mb`-CQETcosu85VA7>dDVE2zM)<wlYxv3I^dah;`^ELn&W1z#FX$yNKDxxmAf5{Ae<Bbuqu{pdSKck886I#aG~vHNzPGHqLhmMz9{%fX=-oK4VG4>#d?sA6GGT^HK0?#bz`sly#$*-0}ibd%|ABw4AhE*VKl~%<-~_ZX$?dwk2L~}8}6P0Q}gOdU}(vDTZmMYB8Pf5g%U~h9&@>?1mqKQ36Pz+I=A704rx@X`6a`MT>UHg;O*b8Xmba2q{el*3Hl!%t&I?Rah`;yi6Q%y98xb5XQ0`TKq0CsijV`eul8fnpyRjI{za1-=a~ZfT!M81Z)I&6MLg*xCUavi_lw+7X)H=1r;Qf^ItkWJUGXc+-1zrG-CO%M&q1vSnYA@fP^W}HGn2TEaHgWmig82Y#RP%br6M!bC3~#kAr7Q?kgX?nb~lOiNwqv@2er(O-yC`kky6L%OX^5YQdj%4ZL}3pWoXjU6O=I=PB7Rmt#}hx_6J%L)t`b6f9|V?*#eEDVrDX5!U>6nq;Us_n7Z}bA%T&eUO-Ffuo!054hg%NVi#r)0CnI??;N7ar~W{UmM?I1Lx?GupdO4PDU^lzX<Dmt#OiFvLe(b7rK$!qNY8!g6z2}DMaf!4H07EJ-koRN17F_2BWwjGBs0D=!u(cpb<K~_P($Z0JeR(>4nD@eas@qVPLTXxWiq6k4yGo2FQa<`R?WDU2uQ#O$eKuDGkJ-d>hRu;<X=x|h@l$L?*!ED(J$X}b0*wCjxvBbflH}6<YrvoLSrPEv2Z1W2qEV{*FH&?W${(`q}jAyUy!@SzyM<9**c9v3Hvzi4EO7qHXZhg^~B(K?!Q}VVr0vHa9WpIfGi5427>43px#sZbt6ptarcCmu>P2^@X^250U|UScpNHdJjic5B>)l;_N6Tn+t^{D-YSf@2>&Ba3m`Gmjcy<B&H4><s`OE?C1Oz{08)G3r%_sV0TMFug0bIh<EvbXn;b)~@3Rb(0>K`qgE4>Vi#v<*TsjWh#))dypwJbzsPQ)7!r{GXSsj-ac-$_q|HcX)O&#|MWak$YYoclTkD@<?!$w7u2pKCskzIg{#>P(HM}|+F&)AUZJ2rleGvQ9S?IUslw;|Y%{7Y6Q5@1eqUJ5kL950zTbhy94lGmHNz_)0Iag-BFMZm}`@H)DvPt-XS6B*)SmZ%TCeaijk*l<U7C`(i-oL?)d2<z1WcCaSurSt-j@-qLYcVMEN00ExKprbyq`Gt_ken4E_7Ky@u@SWc-6xvm|N;K9G>0$P6rSoeH8poZ!rcN&AhKgU#vduw|w2e-Zp>pKSj0s6JBKc4Art`foj!=LoZuX8JDa+`OQV2O$&9g+|60>;gceOkXX{)rCMW-W60jBqJC)>m89hYgH0+|YFR@)si_e#wlGSct|E;03zKD08yZ;TagPmvw4d@jfET2Eq6`k6y7(Ps^ef~Z7^^#{lDR^Tk7(KRxPmXk|wR2D|qu>?yRqi;1MCxx6a8+8<d_e+&3s$8iH#2|3B)E&mkPgk)K=4`2}QEyolAXR<T(ZP)si2W@I{j4sLWJmL@7l$xR=&es}I!fhYe<lKPZI&9w(kzQS>~O`7f3rD!W7=6>*b|4D4y8vn!>y9&(LyOP^)jT&=8pO7N<uZC4dehLU#o1iu?Y<4J9qx>f}IjKmG`Y*S?@`)S)<CHye(1S-qNr0V8X)me>nj92_%3_-2%y_ghlSe08a_3*vZMQ3a-3a_PnK&cdF>T-8r)DQPkLd*2DcqoKQWi_6h_<O`KhQSCtA){O+SotAGGGSgl(0{9#(dlL99%7D<CKp$eiC-$*N@<qfSq?ZZoc&DdHwibto@gE7ZLZ@~^QDRBjqb_Zwb`vI&$rW+M|KeU$;o$}BTCHi!3PY=FE5H@&<1RS+9hy>3)!UMq!NpVy4q~W|>CgaY?iOc{omH^fjb3L(=tbExM0}y-55nr(8pCY2(ICCWf|J_Z`GHN3Dae5h?*~!~u@dcRFIIXKjIMY(D*Oe;dy))+-NwKt-E8hX1$x3r~h8P;iVdTHmBKbGRJCj`l`%oD2(Vn3Ff${YXgCt9nsg^2I<up4W3BmJMnayr%Q|{o3Gh!ABA^QVw!xDu6e!Vokd#E^!s8*o&C-E7uz-e-|u?T+g_SgDBD8~ii^&9?v-J+g->y(&iRhmE&rcFDpx2j7-2prw4SvHMzKNnZ-ZJp#bo;Halvb66w#&n&y5T-$LEu^tyl-(p&s?*G8?k*DzuHZN|w@7yvg&Z|3jWIOD`NzAUSe78iuSkKOUAZMxaLUT<w|dFt2TY0`BwbE>FjAv^kvZ)d*odpPliY0$T56Yur-4__+M?U=dg7d%0DI6rnNR159IxamN}<%5>4~2ky!F{!c&89M{+xeirEU*ZAZUg_DFpNF4MKtbxTa2F$LTHb8W>fxvXnquC=6FY1GBBqy4s48xQsre8j{MpbB<g<yH}?ot`YqCUm@v~bwYo-M+#d^T2U}!%yChL&Thqp2F5VBAVOE7j}UOGwH25T8qN}CPU~`(4RB?@$9!|`06<eIrX$NR+Hn2GOhQ*r<2-}7bdi}FcxtHov`xAgHl)lxRwJQWg@fgmW4%<{p^+9^-BA-BJPg+gR+-nnTY{yVTp@?TAj3Ge<0F45uApRrgE)K=dC<EzXVgL9J>cq+?xriFs-6FdPA>)>HSQZw-X4xdawA7#2v>)OMNlfC_{l|LPP?YiWJulHtkI(v-t3U6!?(&rJWeMSV<H>BLy3_!Ou_tdY_n@uQ;`G7xNf#h2it;V*v5_!$rnNdicoY^ya9h%1-4e@<hN1`mon<ds@}Hsb%H06!)hpjSjDU5yqq`)kh76_^K+2;^Yf95a0&^bxDPpq52}ucv71l~dKCVFdWh}W-p01hK=6ALNe^JXZ&dPe`2Q4_dxW8fXa`cT;|X)X0bl=M*{iL^g+#3cM-UC!NJ?d6Lzu<y%M7Jkd<pWS*@#f_=9u8r$D{0Or9oNgP^c8RT|q$+!xmtx<M3@36e~onpd$w*AC#X!3oja9i4E;nLa}#x`j;=EWN6{G6*;_;i0~%?xQctsElv63uL%hw%|~iv#fhz`&ZL{C7feKsBp$zm#k0{_1oSEWclW_lyjaJ=DTG!m1pP7~o!D)AM4-uxf(NLt+owHMB;fbGMZkh<+b5$DB_?+zi`J$i8XCz!QA9noyB9@6T$Br$3a=Y|<85^oQ(V4qmRBG~l4B2-4}^mgxGt>!btFJ4d?y(Sm`{h8MZd^pGp+#kmp<~LAOLTOmxe=0-E+YmQy39z)lF??T&lDyss6Hx(u?EI=@}A_i`4j}(xgKqF&Hio<r?X#r2(`bgxyv+9hX_v-aLExLPOq8MX~GiUl(4rWcmANyVWG$)R@BXr+^y`U^TLc$IYHB6bS7C^NUtP+z@(U96H1$HD^*6$WoYgL2p|qanX55!ZZ^Eoxmb(&Zjguv7GIR&fXrEv7rZ0x=~|t5>VHw899pT7o%8U{5a_LO#*;07%i>hX0eo0a~^N}A2fs@IQcD$#i@Aj*5F-!&;dgMSm0-N#^FVcX$f{V>XXq8o#(*WKM(G=t<S>`yhk>ESZ?mC#7cMA86LukWz?DF6=CB<VbSaB(sgYBUs^o<PH8YOMHq>moFTPlXo$fixlV({e?xNn0kD=acprv;=6#4zgVIAu>}z{Sx&KGdH|imtA|hgj=TNC$tTl|_70fT-x&wA$DU+)g@Y*A$cbyV0flM19+{R%5C=%%KA(dDqg%43e5NtJ9<x;Y#1x_i_X$iB6^Xdm-1tXNrwN$8*=Mv&w-V&|MhjbN9hAl9$WX50oC|hZTY~*w^5y;z;zc%YzF}(7=yD9~RU6{;LHXMgY{=0alLVV>&{v&r2Z*G!MAJKO)vckh(CQm@z0LbJe4LupqI>Eob{w*Xo+M7-Z#+(@nxv{65_m-RZ+7+R)=ryw~7&U|qPG}%KhAsp;0>p@C5c>#Ing^Hd^=Y56TYKEATpMX8f;J+vwl>u_t|lY=^fnc0D`h+_;Wf#)dbE!`;G_ADV6gZOTOai46SSOD#hp0dc@X@u6Z`L_MRe=ZH2h_YrI)`cNin24DL=^!8XG&wS}_N~4Ws+I@loY;fMmS#ye}3PMrq^ga$ms{1bAlBBXq2L^WIyx0!vK~W4A_l!!&qOk^!MQ*J3^lRYKGDa`~$iPj~Hz=FDoGo56p+bieRVYq}~2b6Hg`2a_NC{|zLqUps~iM<uri6NYW|RDXgR^k*8+6CmYP&!c8VzRU2_HDN#dA@zR^l}cxJSYbyCS?O9qRUwqRc354S6Eh$#<u06V5q3XQAiSdyJ_J`D{LHaHPDnTu2>+-j(!kAUCt{<sM0r)|P2Zg4{ii)*@XRak2EzuKB%A&*;3i4H$x1(ZyWF65i5t>?pcJc@nA|o0hXy9bO#{$Hyi37t&UrC#U2N&Fo22%N%l(>Kb1WylZ?f9F^}<s0@au8>Ez5yiJ{7+RcAo!gQLHcz(JgvMtXAs&+B(al<<Ex=8d?}q#7B5iNaJLDzThiETutuc;Ii3|mF{lbQo7H;f#9ykRJ8iWbP9qnxoHuYcrl$}0&XI7dx#;HtjEX6%B7rA+SaxxMz)EOsO-8>MD@%4>cj%Mq}XQa52&Fj3}tKUS{hx&(UvUAGO8}BUCCunx#-R#d-X_$IPQzDSsuc2&X&>aIxn^_tSMet-M*@jKp3#itsmr}Ktqk}tR-OP_~rW<B@l>wGr_t1TrbGwV_E~<;RDtOyg=2Qo|;m2aze|uC`d$+s?RSm$x`uJM>7oRWwMjLAJbpIpDQ}r55WpOh_sGsd)mY;4c<|6Okacm4a6R6?7-^s0^S&$A7P3iN$q3Fy9t>o`RCrO6<K&W2l4R=W;c?io4wN7B9{{e!M3mQwyMq$S|G~*M!`a2r9@6QrG2NH!7*te&L_-6`8HJI2Oifon-#*y)*-A`FPO@<NF4K6iQ!B`W6>E~T{#Ai{Lo+~+XTa|@q$qYxP5<dJ0{yXaDa<Z?Cf%!6WB&ns5>ukQyfT8;`y-Z((?Ui?#8<I8?P465?l~@Y=}I}(uA=z(qJW$uTi#MzuE%{4%aC^@ZidW;}usukZ1%AD{S7=ric<DBRJ-p&Am%UXXohFF(`3iz@IbalY5eL1o6L{{I>6ki12%}bzRHG!|c1ewPDBwVBrtQRsMiw=nqhl0|fD3psk#J6iOc`Lj+(JM1^t@VjzzKcHuac$zMjzn4OCvWugWEqN4mFFdk%eM@O{(qlxV+oqr(Q*%d(Mw2JHdkU<{Z%ekAa7RpHKpMnVasMhAEM(vUe73v2?BF}=4Kk4`f0uMSrLb7lF)d31EUkUih0#0?~3R*{jfnX-zCd9arv8l#9%tl1V*B1u>NvKgJ=MIRFx4Y+LIXcea;w-tm=dXsPyG-r4R#|&Yx+e;TezNcUh3FKm5R#b}MJ}V_Ytzcn>xcsHwi6lzSpQpPO7816ci@qhPDk=k0*h(b!uFPz?Jqp0#wJr>^Kbl{S^ZJu5YDItZL`Qyj)^^b#h{245qcQ*n&}Ubj|H+IlEDG*&H-8$<WADArj>(5k1%CYeb1f0G~<07&$Rr+1nvlywjP$7flc+MQdjbhGQPJns*^rvG)xzX+3vxdNwEcRM!pd-SkBB?^#Feop4*I_T6I0^<fwYh+^}lpls0RaZv&xH<kne!B*2VN_Fk@>+#<kE14)~#_4uPjfS}tV?#wEOU~D6yoarZz?0-~+tT9)ufKvAIrKW}q)TK8W^(rXiMLR!w)(Y8#=~)d3+00BiA=Z88)kHASIX7j*-C_@YW=qL8M+WEu|Dr^PsKte_M&m-6yJOdPB{VcJ-1v{+LyZLT)(EqpGD{(J&GMphyrPC5=z(XB=CjOz3ie)YQ4`wrmyaxs^t!A>-AOR)6~&p*UzAhWIQ1C<umj3X!}tv0h>f9ziF%bu2+cg{MZ%Na@Zom;-c)W5rUbLlF)+~!uKa7;H>ykX6eu@Kw}Pti0a;W5{|E_iPh<x7dn&6_UY?<dY80}Kk9%QA10e!3ewwC$s9p;S;~J-~Dc=qq!f~4-XqOn~=V(1RO`-p<iiT*a<G25iUyA^=hBOPob8p=I|K_YM5j4gZI~A#cr|yZZExeHw&`L!?1SWq1z~+k0O4E~i6<9G<Zws%Iqj(F_8#wa|FpA1R`O4)T115_QXDf$jG6!eH01^Lkt@ji;6nrb~{g#59va^%2zpybUv6%R(UR=yTrQDzReOx&}i{au!io@|rIOS$fG~~D#4aZ(j0PuX=gXpCjtWk1F35>DVq4<wgbD2H;P>=Ln5@WMzcZFOHEm{@m&658iHb-x!4qUaxA!G*oJXzEgNx-x&3&0xIE;ljG`4$Z0o;%)_Vq?{8xOB-0ur)(Oog`{C7l5*wu95pfpc9KQAmj)R7J$rEt*Dm*i;TN~V_X`4_I}18O#YS}Nudw>x=aITu*l8=C)M#+4s7|Bx>XKH#h<OL@M--5uv@i0xF*?!Y|v`(VX8MO$qeLx72-EHs<u7ln<`Psiju3O#x4Y*7B;~8lktUmhm(>py+CfXmDT>gbU@+vbI&EbNOQQ}$XHEtL|fjViyZyZW=;8$31R(~S?(YP+y_9kw4A!sS{s+FY}gNvGIRbx;yflJDDeBXa>^0h5ia4CDS}s)gB0T78Wr_sr}W-tJ&jya^+70EAV?n?;MwZZc?FkRc;VnStQ2hm6DEAmOsXXq1A~DJ{|BVnJW)H4RU&qu)ar=-MINoOIm40uP3Z=oAxyPQ`6m6w-C98*zLl`?(XEdCr(KL90Jw1Y;ogPv@A|HRUUoi|za*+|kmYaX?qJ}#f4^e$HB#qW?P!?f?hgnqU1>4Mh@&oPR_xFOGFy#&t=@~%>;yKk%`IN$a;9UoWN)ly56KUKKdosL0Bks5zz^Zum~9Ap)?YfvLZrQJ1=dCZ+xG=D$!P37?yV#Np};DDokw5d2vbNcw0dg-u>2xe2oYxK5`u{m44sz0EWT)VUKIsLdAImR5ZG>RVkz(0ulFm*F^FC3$ApbS+nAd7zMu)=+DedD>BJIJAb1w$7Ggg>05PqnaAEn*rjG4ySH+J8bSSF{1VFO!fS5H1!*joipguNGuGz(tXfO;wh7AZ+r%2Z|4o4@v2<!&j!TBW=0NB;E7yL2b%#MH#)lt29mq^+K8DxRX30}^%0_JaZu?~>>NvBLuEXf!F6Q>FgShh&6OXq?KNO^<lhbS5{pqD#33*9k0BGwNN<vnRk9X9ew{v8+v<H^08yag2$ASA(idp~>av=Ehnbb#j<<g7j#%lkLvQ4sG_FvUfR4LpBehHA~R{t0%a0G;hfEb}k=8z(r=r-7Pzv3}Nt`A%?Au{^mZbOd!zC^?F)Ew&DgQ313XZD+%kREolbmea08T_fKzW_j|dk0#Nt9}&d!g3p{zfh%E?M%S>C2C{lv9PAWgGJ&Dpnp^5F5N*{0CwLI!$9P-{Kg6swaQDK8A~|^EWGY$#dPvRJ9{H#wY5wN4@E#qZQx{f6Gxjy7;h!gU9b=&efnEkMmtc=BflC(|e7U&{WARzj#(*^!NUuih<YsF$`OG?ew8gFjt7_K0957o1qHcMvMB~KQ8?(E3mw0J)7HAN?2DBLTi%KmX13;^T-_gNi>ojN1l->kP^qrE!E2hrG`(`;X55fWd5v;)BRGb<GpEthg>2&)kno&5<*6s!O;J`}CnLRAXAZz@<)y8_^FayS^j>iPFlsH(!vGmC^jtfe|t`K=chjSY{u07%$Tcna=^;NbBI51m6F1p#H;C%EGo0tocDmgtbUe670Xwu-iA?8)qOof9%8rSiTp5QH5TV1@v3K=-Gapf}Q7FJjkutIgjOJlr$L*3Z?RrOf4BpmhTDl7@Z_U_osz#x?49|P}{lJe!F{50Jg$UEEt-y%-v-H#i&0w=2Tpjdjk@omPAQs6hd%89`d95u=0`5_tfVxQ{GFdsONAdop(5phmFWXcWB<ji8+_!kCn<3)rK{uvPSOC|G3&rMs&41t`VMvz@Eq-cvvXZ6;!SAt%b6rKknsIJ~(Bfs_$3p4CshoO_>QD>{gpn3-kIcl;(LRGty4tZ|45ttI3$b)F(Q+z6n2b_Yx1au?m%H@G`b&eiEI~_V<@1C}>^rqGZr?tbBfm%G9=hCqhIIjhx+iYG+q;0+yRG9>-z1d1T@Mwmr4a~sH;u$zH`F!mxIzD4%Kh7yz1R*;(9l%}u0=00*iZ|XsMDCPQ%1CcXO9o;(BC?5qCNu<M1fB$U1j+w9aSRYXe6|X~h5P(1h3u~MF*nm@)y#Emi62bc?wkL&UvI*=XRQgJ`fomU+t{w<XLcOfmPuu|GF`$<=Y#BYv;3IT)XmM5C^8c_vVu&eM1q}Z54u&=QJ4N-(CIq&r>WJw2H~&AV<>B4b)eX3GkfZ%^!udOstI4`bI<P>vhK5vA;W%7?NFlJ5ilSJP?rfdL;|7b_i_rOpt@+cERaAXubpl?|8|KNk#83}5gSjKeper_Yu8q{`D&;0d>S!>=(X}z28%%?!jp+=GIUN|f5U$77(zt)pO6)TecRc&i{+o&^mDn+L11Jh5FFXw*KaOe(|=xO0SCw|fFZMh2Qmu~KxP3GvBH~yoi_Wn=Kt&D)s-R$UbYt{<;b7cg@y&3CM2*d_u4#J)?C*nuaak&JP1DmouS*Gm0i2`)|36002A@5xE}kZ(sHWYV$}wTKpe~0%>Lio)u*owDIIsJcj5;V+WHLcz7=vqL{K5ptIE{A-z@p9t}o}lixc?%M8vAJ7k<>5J8Ap<u{hxysUdb*sNhe((D1&ETy?e072Gd$>-O<`Ypo7GNJ1gN0t+x01z2E#1P-7OL4X1h24esYAYgI;2OteF7!ZlJhvqizK0ukc&421W=>iCV0E~%S31oo2bk)1Yy-WgmE}1v~d%foT)7?dv3w#UN=XT$IyNF-3d!0h%&b@sPe#Cj==qdAV-K1V$#qX>=pw$PIJ9V-CO7~6km-R(}&y?qL)pVbo-EY|eSD<@@qN@z{evcuP2*iIiS0W4JeZx*L7n2H7oP!RMDSef~N+mZ@ui8ZE8&KJLP}E8{-<Wv!KzqY>__C>{uCbS4W58^z`ur3KOP=H#`a^P6Isc!&<CQ#qogHzUot#b|GP}C>9Hcch2qi7i-v$^6V1O_PppY;XzFX~=I`3t{)X&=`Qde(ZKYqIpLX`P)%OLkS6#to?%kS2AXU>{8vhW+S{{A7_wy}gSV<3$BmQc3wa&um12$8YK_xqmSKlfZb3PObNB071$KnesRBZ<}wkxVA<T+)!1@H2dd5SaS!9fE?^F>HsR5We>&Eccz^@%pD5dCBr)yp82d>B?|BcDt*}pkMp8j;Vu8B8pj*6ml{PL!l<JB|Txd$;&y#4_`}yQ*sK3f+8^qIz*wSe$WH0_&N9VTir6`w!DkogE*zxfi4G_Ux_60&v2DKe;7@y_ZZK&Uz645+gfd2ilIwV-c)TPW$VY=tc}D2+O$ig#`}p23Am7dihT{{W9<>fT|eTOwoXnP`5NoC=kBNl59{>zKk_2%pnG$20<QWd=<q4jqpERl>wU<|%n!n)%ezx@zdEk!;IO(rr|?_9wz`(J?dl`7$N!31UDKOm_I${eTLKsI&75#k_Z3d?DwSMyqw8LBhbA*${uo^3{~b;u7<CX7B;{@hp;ckBz12;OQwf#deOn=wTC)QU5JXdfkkW(fFaE&?sSADDT5LdrRteXmv0|g6;}mAUryM?X_cTYk?;baU8kYEY7akIU3{Rr05ncz)TyEPE1qKWX7m0kHCqWhq@AI%gLIgyTupmOl1@SdanarAq8bC_(NDUw>^F$ORW&|Q3)LaCR5@MU=&5MHr@8+S1tx+u1EQ-{mNmf!u$O(*!4iA=z%(6J32jcTAM4-@E(CiX`CrOAA0jSv_bvINZ1`;Zz&1SPvivuVdG*AW$iVPa514*pKAsf*~78VO)@&?H+twh0~NT@4`h^`L^N(HkxIK<RC9iWQ}M?|L9A{0_8<MTY8hl4jp$HVaou`Ist?$$jE4bO@UL=dI+)Dhz&Qnc6KK!Wi>Pkdv=f)a!b+mZ-x#4uQOFa^N|fAz8AW8vvkV%$s?OD0Cj6dx!?<#_r?78<pn0+2D~lNJfN&=6Bv7_q^VE3vv<9IDc(Oi-!=r36VbmIlT`L)4)1aCG$HU}%e=L6DqO$Pzi7OpQ)Hmj;&ijT7PoR>8mmHK1|802QgBuTQ$IFK=6gd<xr(MD|zrC;RNnE#cQr(?^))O|Z4M4VmckXW!Hp!ewWt&L<$t-Q2HJZvNQyvc9k?gu?uu`>hqGdAW((x3Fn~j`H40lt|?1gY14CzkjKjX_RK&GpNcHh&a0spS5pgPFJ61i6?R;+@2$At&99Cr9gVm)G*&l`I1{o&KlGbPE8X4Mg9t`0vRC^knwTx5Ar1Mop%$0B0cE(?mI9T{Sb&lCac{LIPupW`DfoRbuE9~6Y5PU?}boSj-US_&FVaYf#<$Kq-GRuF23$Q%$NG9E;Efp*hv&Rvuz|ucj-Q!d+rxR?ye=_c)Il=@y*tAQ4k;q4*nocpP@R5<HxT5yzO&ud*4%6x2?MEe4W1PHeCgr`~PRZSKjVcXLt2~`4V?_y0qr~NXiS`m+|oJUWdABry_XGDu9R-#{oaMY!jY?!7xEyZZg{Xi#SO{(yz@717S2OOmxJEblb>a5>p;S`fEV^G2e9Rto>u&-rU{awrUL7<HzI69@8eVAUB%2M|YbdV#GoN6LBkZWF5b*vRhwWT`6(s?%b^(Tu8HLz=q1IBdn~su^^Io3--Zj+eacw;btrS`fI9dImQdPnkvkqlx^hgEd={;sEf_wbRtft!g?dCLs7y~NtuYFIuI0u2!etv?IQi#<VhUA<CWB(DVO?mo1t~z!u{5s@Oy6te3e@@SKB&I94f%5hgk>%#3Kw30vlu^-D}voASC<TUO%=^qHZB4OS~?`t-C8AAXnep)!{zfgw1-lX*yGQ-Lrq~HobNGWrc4g$8mzXXzmw@$qjQ0Wim;jXjMIiPPy4TT@r^l`%}mcyL(%%f-hfniZYp5F@kZ-G@Zyy1}0G?u%iovEs8)Mr6)2e<5dNhpX*HsY5jJ9;hd2G1#i5)`I~eZ!@fshwvZFlVyEHhT}aP82Xp!5^WWz<y(I@IdwXFWSkf=5e(G%dUcY^Ht*t?(jp2Bx`ol<ryq>Sux2ThUFuo85ZeC|^=U@~&6$x2g2vl|Ml(NgPEzDj`@@~e^=|d5*vZbKU)hpMT|MSDgRw3-BQGHfj3<q9^P0Gq_RVJV^_1(|DE$=E^xgw-i=52r7?Go%u`2eyz^LOT4WA7m@t!+dF00D%76-r>p@*Nv61Yex+#E5_bBn5y_o^3x<1PZXgn?#7~l=Z1|C+BCc0wSD$7e4p!X@3^piwe~S1%>F)8W=jF6s9bcI0%0`?v_k^!T@RO4Ew3$*8bWzeG~$6$WoD1TrA7B`{~2R7;^J{kLkN>>`95sYXnqbqOh+DpZkUUuc<;zfB~~u)F(WD+j9QfbbZaNxt-jgE`FHLc>K*>83brczkM450$`Xh6j(sw0I2L<)xmYo8T=ma(_h{WowvG#A<~?e>9cIN4n?}}y<<t8y*8or({$P^z1^P~q@Y8WQi2%w{O``c4smYhFB4{)y|HGd_S}2@VdYW|95e{?9i+ysjfxnP1J0gsKS58J{c_nU-JHMwU0&~1`FgW?vu5rOok0~CjO=_#0jcD$vB$RuMZ$dtNhlIJ<BH`u)#4yCIeq{|-x}NvhK{1&7EUBi64^Im{?#Fom;FlZr^c)iQq5XTbfMm|xM?*?HI_<TO{%7;uESY(Gm>U4mUQobVRPe5t;=}_GWU=7RAm}6FX)~_&E(p2B~A`P%~y{q54XKjP(<76ZF)}ARhxkVA-69-L&!4lH>XI>Fe3~`HNOa?P&DB}PxyE>RDRI})KAik#Zrl0Qw5vC#;sECCckPiqb~g?=n)5*8Dm<T(}$GzntJP1nD#olY*S?lHCt6;xq*o|i1O2QO%fmrp~OWvqLB2OiqtQOcF#R-_vP+&kCR<n)@BYe_03Ar3RLk*_~$S3&bt|4!+sJb6Qwx+i$EF!M8fc#!*}g{_zY>6{hE`Yu<C$90}DjFG1Oms*vg&@-Q|N$wRyE&?lV7LkNv%OPX1iFV^8gYfu5SS_Xxx5Fp(3-@9MrE`m1u^+<IIE;~?7QTrz1jn-}I1Jx3TYfV`|-atEFLHxq_i`7zzy&5tM+Y@3iZD<b8r$Oruph0QD%8P|^`AtOZ0NreT2jTIG@O@l+Ocpm5LO#&GxjY4S(T=)+*M`T!wQg_Q0!FEzWO8#uMUuv`IPp^R-7tKR4O?;$F(e8sMy~=a1z2`J#W6D0O-U)}kRmBI0wYJMlo4SbsB})BJg3Lu4-=E|cA)}<;zkX6;W(wk^486fesx?pwvFuTyk2DcE#ZaUyetN7B4}@?C2#86=y3hUQ?0gj!6$%mUg)rilL0gpU+x2yj<;|D)QzF@kGhO}>g`A|PDj`0Qkd#0`NfQ$j&|?<{bBPfi;;N>rruWU{KQv3~<3RDC&tpr6i3XgT>d+n~R3cRJd%bOYEPBXbR6VJGu;b$Ct8a2J3dKxTETl#<fs}x50xMNUo+tw5AX<hl8kGbx5-V|)sVlRz)n?aNEft3k*_0&(t$vMYWe4IXkY&R2BnV~HPnWf!pn{BlntAsFuBuGdlI1a0&-h>GvU4PVj<g&vNI4|1tn`>`Q)ofNr~wcAaYALne)RAVpJ%%INDRdXK`dI}YE|zX?Ce3!%8^OwU1j2e<aInGMu#!+B&d-btcd4fp=MWBi5goUj0i@AQXpiqK{0wis8rPIqXM;zYMRG{2*v|$&`EVPfFuko`x2X{5|JR<29oP~@F0qt?~xwORjG;^k0@Gu>ZnM~9x4CP%)*kzqM#^lRLAmGE=%XZQenxI6r`S2MMe(~D=T8>AuBu|9!<gn_MoX`YBcfT(P%W9l^qBU#Iq<#uy8sM6AGiCvNYqk(9mq%(=v<II*OAbw9+NRV(dsn90zK_#gj6n1?vJuFCih(qOyQ8SuBl@Mx)U@7n!TO4+jOJ0?(dV{K1IWc5EJ-CKZUvBjG8C&4yWeCzw)WS&{sm17f9SjaT)$k&jcdWjN!(D($HPOX+pgSS6(KcBE&}BTisxVW{SR*7aC(oOU>!W(P#3wT^K%+e2%uHIM8$Iu;fiN0ey@Dua4)Af?*66<t`Q1E)%sm9c0n>sc%jnuoCppFt=(_DD>zxXd{^m<I%7Fdm5s3`Rq?ZtX~iq)a8)RJkq`pR6bZK$q$$(*Zrt)2tnXkkV%kI$K}%*$xd415bS71QXm^aEKw&k%vIYpcH+MDR5abG%i&!f`mZgv}H<=zJ1Z*JYX6hy$Wg|DLjnL#Q{Dzd+o45g&ul5h=41bYYjTqAuTk-PFJwXV#<`VDTK(?5)mX`e5k4yE#FQJ2$li8mB%!S(0Do$qT@9>D=v6AoCqo5s9ySwi73-VUbxZ8wi<OD=aHD}g9p(BNJ4}tA}K@%p4{YSrHa~X)d_--ac{g1J~y$miLR3zC_#MI?zayPMN(wzbRrI<IN3-H3kQ2xV5o&fK3rl{V6mwva9C)#D9GucGF@{{8ES0m?ugQJq+mQ4#hy?fLIy&nrF||8EH)4$C2b5^?ZMVVT<Res9@Zv4EE1Gq6F4kzr_<>qb0W5=<wR>y%8AqxHOsS|wVh5{m6Wq~6=wrB5vK)PaxF`rHYQ>No;C=IS%SmNP?X@!X2TGYJIPVC)gU+^l`^eNV<K9R@f#|aa$plINQhaX7F;&TVN(P}iKB<?QL{sjOYyOY5mDoEu!v~TvH@d)r9f3wKn|OkN>(06<XlL&$ZQZnrj7O+IW#O&riq#ET8_sajKopUiWLo3j1xRipu$pRtx88hMKV%y?Rz((0&2d8#svA`tO=rr2^gKk5o@59MO!X3#8`>QuncQ4#^zcVD%?yauS?Ac$qZGgVOA)_xX^G(3KkHJ$3>Hxl;m?+nNr1KsjMoG9D0+(dE7n4FQIp3N*2k%31X(2r(q#ZNKHN#Jr+11=%J3ZqGB|Ez)*TLgB*~tdQs_gUSkj}8WrYgob*6#TU{JfG|+{Cv_P2&EEdZH(uMP6#_dF~tDG2Pr<2-PPAcb;nm(E%PUyS{eOw@oU{fJz@j`$E+N&fPh&af!_C&A<by-0eWO3!#Rz5~|$gvz28nOWZ*x|vZp#cgB#RdeT1X2-^=@h(2(G(OKO+{mot102X*3FyT@0hyWOsKlj!PJVuJJIf^+7>cth3IycJF?2CwALw3R0IGh0<$mx92}Aj<l%TU98dH-@jkTS2o%iE1jIlo9+aXwMl#eWf&d8t3_u_N5CA~sFNN~|N3{}W1>HZR?TrYNkh`FSgpNA*AR%)Ce(iuXLv+2(Z_d%4WwDJLa(oa=4^+=q&b&_7zHA7J8koMHG82c{Fo7(3spCGk&@J!AW*drD$i11DtY1Nl%e=t~lgeTvA}-9|d0_VF2+R(G_Ww_Oh($BFCc#UlEGk{mzN{|t9iCE);|ZIz$EG(&`r9M}q;)!!q6pc29~Ewt_lo};fm53%k{hp>sLA)}%(6Uw`Du@R((It82pyl0f=nF$KO};7(p{d)IgMEyG1#q#a!q~jbkAiKf5jy+G<$b3yN@xUEO>HPMKE3|{yZ^HTS?ih^R9TuSEHI<ZSdQ)ME(km?EkpY4JSmBidkC2yjUxqy9H~JX{Fvn_P8mbI{@O2EZ|Qas4HC7J(M1*4Gimm@VjVN#g97&_pOJ>i#k<8^><>X(5u4`G|=&_hfq*l?(U|LD*;4HbUAuk9%Q;Z;z9Uc2W7en8ip35Yhx#*T<X&Oaqg^><~k@H+E+_6G&p0a#MaVmEn2g0)_YAeP?<or1jt|Sw!Twa<J<e7PUrgxN0`C4azgo#E$DiQSd>QsIs++^uj`UIQyd$@Bz-ebNk0M2twGhEf&_t}m!JBLgPBr_)ky;uniyus8W%C50!=i$>}CVC!r7+Zp~&xnlHV+U*Lq+$hQ9}k2O`Uf$w4U@Rq3^DYfUG2SihpWxt5Rkwm~CU?6H?FJkkX*Bif*)c?kR>EZ<_?0Gx~qaS(z<ju{qyuE34L)}#kYX*m^%=7H&!gKUP2+x*Bq|KsVb-fABil3#rwP01NRl!;4oxMc!a`IQtY3vI`)NONKzmO_0zl18&>K39Kh+{6s+j_RSB>*$ARhua{DVWMbL&{DmY8!Gn}l151kd=dW4-OFulOx-%gVb^dZ;Zhn}+Q7f5yZv|rw-;F`<jYy>6S68M+HsF3!?v0#pzBwCT&UO95~7i{^>DjSWDUM*zPv9B{yVk7G@Q%CqHm@<gfU#NRcxAJdO3#RODhl_V9S;yRk2ag5{8XoPCWo{!Ba?)y?B>~&<TOm_e?d%3HqB|xSI+`sl61$Vg4I7MW`IeDPE>Hrio1-;r%w@0LS`RJ_pcmH^Tm9angc&YR3YI-#V)?6AgasK8+?>R6WLKp2fN{Yo%j&={7FdVqU7YT{P^I;>QomlD0lhyu3v*i%*Pslp#ML*@rNcGA$eJq|2%io<G-8N{4Qb>1vd25+L@1a1x88J*w^Jux{*x^b`zc^BdNvz_rUitob9UpefD1Y{Nl<1;YEI^6*Zj(mXo49kK2E^DVe(QEvhFzy`&$tw6WR!(Gs<Fc!2BmVMi4^ki6W{c>defc{0O;(P4Sfk_Z8aq9%KVRua2>z$LLNv)fX_99h+<^*W(lJ{uYZ2vj4|2Jth@k|8QxK=~(60SChFKHP;QLKrpm6sbtP@u5y+bcOPvDmastFfLWkp$mFt*$2I^F#b*_I&2z9k|wKmF=~Qba$_3Kg|Itb@;)mn-4#(dEp0#*sxHyJOMK^W{j+tAXgGKJBi6=&9n_6%BezjmW@J@$q#K*9oQr<XO%BDYOXbXGTE%4J%1%CmEVKKSDBt$k&&x;JdPG2qfs&GcYT*J!QWk@+S61EQFoNTulsMrEOi^iUyEpDl3d~5Q786G#2Ny*#9`f{1YLAZA+^aC@(b#=MPdKB89)9Zi7*n6XwQ`{Vomgu$Uz$%<3$5^_T#v51jA`)Aj2>;=5((Zb>T1c|KKw^4D5P+Qm}#?j&3g3CU1=(TtBi!`qcBc92;TsaX-*R)9?n6a-fP=XxHypm_PS;4PqE<Mo-hwL>pyvtpzE;hSmge)H35!j=d)-m79CU8*jUX*Lot*Ggqx7+)O5l%zHRbOHZJzu_{!6FS75^)g$q3T8jWoh&x34jjJ(vtQ}D?31iPGDs+`b{7J{H8uE1GXbZ>qPC%-=pmhhwm*PLB_v`?8?N572m()Q=gA#m5Rz!3dCIaJI>nUb)5t^O^Zmc+lR8Dqn?=<K@Z9*FaYPM;RB|}N=NB?Ie88oOM0oW`yyz&S9Axl6-17Jp1&dLtlYY@+0zL4hDsIrH&>#kkY$2)vA@KtD_GE&U;6|0rnma)Bb7hAdwAOLs3x=pDJe}_4}c2{6gC&Z)-v4k0IkSmZH76`oy)y>Q?ijK%d9YsmxI0C20NG{9!3M3E<yvFY1xexDZU+|;he*Q<x7UYXoh8R*QE$dJbWQoFA;Nit^+ehRizn)8zJ-C!j*w&EY^lYOLOQVrOES~=DaKopcq+jKg?`vNjFq%#JqWN|>B&-2kVS6&Q7r`!luAC!HdTnco@{==y%s$dwPFbc#P6(*%4aNNG$rzk0WG<s){BWoJlg@r>WFK&4l82I83e4ni+iZEawPekD^_`LAc^XI@eB|VjGwct^nhB>|e7m@mky_SJS^kZfqGDP*>HNRcm>p@@8jKQyO4<(0k`A|1qrZ0=^rs84l@qs;?Znn8;<CYifapKceHEsqvdh8{N+EAC&e~E=$X%A&0dU4Q7_)e+uf%sMpIy}!FZefOl`2uLI;3)`>9&~)^~#8&)AQSq!22`Z&vgsstptK@9DqprFzhSzK9;X)Npq{Z1o;NCqTaG2R-Nvo>#_7A)XLv@i1B62)J~<jiZT0O|HQ36TN@C32QwmQky5L3b;f^{e6(2M6)7GVk*yQ7WxmtTK>wT_I;DZ;1T1R;xXx;QG$_an`-O_HC1oqq{3SNOZa!d>C8zLOL*<0gt_{oJX)sGi$#BejSb)9%UL{_^ReDPgu>v`E79Bv7R9${V0)ad?Y|Tn%BS5ck(U%5L0Ue$vZi9HNRC>fpC2NV|yXf!b4o-maPL0&>WSafJt4md4S=c7VrRTS}2&AVLF1Qz4f=5;7N^8{5QFZba-_pG9<uh#cx!y8-46fydeHLe9Lm&XH?-37Sni_2+0@S9(CprTwC;Blo^>)7KCen&SVOP?fbqzyj7&pb_5a8vG0rkik=D7cu815%z2BzA6&55QZ5%lbutr*T=2^Rzz@WcmcY?w+rQ3qab)ho~&6jWKu>ThYojWT$K2a2ygq$qD;y$OAVja}YLbJ7^@t8O^{8`*WMD_BM4v%gp1t!+#ZEYSW!+Fsj87PDDsYTr9<izf-x%1H4Kw(0!`!0f1DZ4FY$zLQySl0^d3-R*&eIdkCGbIU5Ql?Qp2Ry5BG&?H1i3D01EK6E)@*ka%3x>Jn~Bggh`0fSH#7IuNCnVtk(Co0qe;2I(+Pp|=3Ku;cfJV@CTf)uUt3sJO(_+2YVgf%-6iyuGK$-0U>NMG9CEk3_4%eR@wHuxJTsC2wfJ^D&uRj00Bn>l*0x3gNs88*5Ez{)_+OmG;l&E_@=PfYb0#|n1b*`vQR{VH1M9U$~fba`*TOYF-LUU+smEP`IInQuzge~fX74%g6HTKKzBg>dGD^pNOK>BIvC_)7vaqO(qQ!jeI9rP873Y%k;cYNkVb=rq2xHrJPqK=|00_jJpYEjcP1lIIW4TEWiYStdgW+~Y`k6Q71bA07N33eRC~kry2au@}vGdJCK9h<=DfFz%ZV>31wpF|T&UetxF_u?ho#$NfZS;uF36N91h=il8(oI%o&{*F*qe-4FC$qnQS%>*PWG7$G&srkY_vK8M!N_!=5KTfWcbCM*o@&8Co`K$l4}iO}UA5o%Ft=#q&>TUH-z@&f~*XcJN6;z{{jF2&YsTtg32qwb*`uShTo$|VTArS;`6Fxkjc{y0`axOtM);Khr*NKp)B2e)r9gCfnA2KCd&XztPn7{1?>bsmKVC)(mO&_PrD*1%&3wPo_XT0w}is;B<tAH>BF>3J~Z4}m~szf&;?J52}P!yvRJ{;>)pvVXV1K^{T=e0j16+G{S>crEBn@UV{I|L|#8xfMm~DvZiGiY7)Jh&Gc@G{INaqxXl<$A{wV3z0zzb=bk+kuM2iU7R}eN32xG{#;8ij<0gJAr8IT6JMH>xXl+cwQfBCAP9zuPu$jHhy@>y@?MhTbLU;qM~?h?g?vIDpqIxceLo%$NG|`yuRn2W^SULY6_`g{H=3w;vCvr+TdZR6GV%ls0+VPIZ)?Xd%N|X}!$dW)MRI0XPT@?D!*f<>H0=z~1ypq)L8_tlO8QVbTvuLY=*>8Y*_MA`gsh7r{X5T<1r<%*7}o&GK}F1>5!*X$9v}x{3jJpOBt$D06pF7wXa@Yw#OPQCn9zi5`s-{UM(_wiTq6W35b-zU(@NrV2DV9?&Wn5Y4L0~&G#j6y$E82%2<9rneidsBv9)Wgg+RaiERmgIL<|XtzT;6M9ch9+KPoH2v|=t|U#^c|PBP`hb(3`e){NR;1n!|OEPYKr<>EnBFygI@J~!c}k{&HnE)I-MX5Ja4UM*Gs{M)-?>m?Bm-W2BBa+?ScuQ*Us{Z0$(>hLXzUze1UxlDRQYI7>)S=vn4G7G7u1gEm5F<z(t9Ds^YVE-)quygvMtvnSbJ0fvEt_k~EH3{H0ko$P$A-~MwS?8rO1^2sWbZ$}okeC04<RdoK_-bD)*Zn8w^YWiK^E<jNJEN;b^q$qt^cLE{0}$;ZzJW>96GDG=e=R{$r0t#rfzzFfcjcDn14Ty&p9Bz?5L`Zd1F|k0((mv?kcAd969^+qU_!n+zz`{{#C4f7I(8&nkZs$*9l4fjK*t&3Xg;h%3>X+<2G4uQ25NlkpS9KJ0VO&tVpT{0Csc_%9Xfe0stEvM)dCnFCCXcf(oKaN(Z;RV>AM(xaboq$_&`dMdEYP@k!bZ}^>s1zvZA>SEQ<7r-pS%duSm~>AcuUid${WFnh9moxFp{e>rt_2wq#0eU#lc%bL385Q-NNmPz9wjxZo0>kS8m&VWK@r_u~hFG9AGk{v$OB)}?kJ@{PBUnw%F$pHnC{jTUV=wDPkpm1eU*s2R1rf^*0A9X`BB&<>crv7D&&$*6LEePIRtkace|lFzO-h&if%AJw-Hd9tkYKg++UHJ(-OsYh4ydVqypMNdK1Q<t^?9+a`_fb|!uxZYfsHSa9bg#<Ha^8)DsQTlVaxk_yDi5Nb?#{2J37uSJ9A=t>>w}wLov>KVt!R^$b6(Kq+j{)#P_1vk9mnf#&Ya6_}t%{>05Ft;>0sk}x)Zpk_S7&~nB7^Uz=_HJm0H%R`9=Ob;r&NC&;GMY0r3$bKkx_HE4xX?g%jFnIyk?yVGw0db=mPA}oT)C(<+lGw$VWDwFqk`Cgy26l1fn`AzX0j~jAeA^jF~^brY+AgrQw=Uu9nu1<q$D(7VRpD{@>oRtTv+984$p93N&8(Y*=ea^?pEGg~!LhnD)j@X;8Wnklq!X*87U-JA|S+h8ZN-rPd&+(`^o(i*9i%wTjME+fFR1uva%#gcPoP;gu(l*6=i(K<Jw)|9~Dkxe(yu;7L8!`$QoTRVZlkohCwt#$)uE5E;}Ox=oVzGs8Q4MV#66EmEXX2DZq})8(N;S|wfh^NHtQU3|UnuJ~6UI?-e-3-8q$@wW{WNpVhvq(8|;lK*aU)<kTK<6%L<B47o1V4Ewb1fRt^5e|lurEKeBTxxhYZL>tRT5g!CiDpI^)66x+ns!TCbKclXAgT42pH~6<12nl<YbI<}BQY(GzEAB41mt?=DbM#2qykQbT<ss$Wqo<=Z?1(KYxl$BKdk5YQ5=CAXialiv!#L5VW{oEq-ofHlNJ4X^4pKV!(bi~*0;tQHQH9X8~n=(g~3UnYX4Si)uE)0431%RQ{K;ekgL8v5$mC%RPd)i1)=M87pOWe&!4vWUsN6g`77SK_Ga=z6y$IJMz$tzr4MNge*C2<tmXIyAr5hw-5W4G?|zF5seTpJ%k??m&c=t7;G<zreiRiLFj_3oUJ#{7gI;B(_^x@pgldosF>taf2J$IGW4>JXVZeDW^+yjW2B5d80?6*d!ClgV9#UjRwc9mUqfRlwhmx~x!d}{}gUz3)8ic2xyU@K)lS@EwJ+B#W4>04Ds@=CN!zfX0x_}gb(;S7$la=-t80mgO>0C{%#J*)rVFU+tcbeFQJS-s1++oNnL^gH8{v=n!OwXOpkY~N!QNuI)=YZ8kQG>TWaSWY#VA5o57AjF_jE`WgfErr74N(Snjr9X+Gm(NEDTG_=VN{e2=^KE8_lpbJ%vAKH<eM_!xd@N}?PpsebnusQAS^&$KuMqZ7LCCbw=upHj-wV>>m4FiH;Oj%_Bbdh5G<sWGIrsNl1_7;9Uru&B;RZ;3s^{8FYS$6xS6Ocj0g!S?O51A8X%<+ks6@yCF!Y*Zjv-)9|?OA={mmb_5<vnm{@ZNakLS_PobHJ1-8x|Ab~(Y&oi-?#jhiG23kDO4^r}m7gG4gBuBVp`xhL-W<N7em`!YSZookxa~&IdItG{Y$RHeXE~=fyK;j<%H;o}=q6s$rAnZsiB)63JEgs1)(>h{*3dT26E?_5P<z&%RDQnz!my^ZiGls^Yqt~n@9&LhAggguXLXPe;4`29iO4r~pu5?#|6{-dgrlX0d{zJYYm9AGwsAyWtzb)Jy3|#d;)*JWIV5W<xlnTAF=jSK+>T=$$bN+o~)Md|7u;-!IStJa%RhQAiwY#*BrV?CoY}5Ce)U`Qb=YnR1-I@^?0RovjFYw&+Vg3vjPpjg_#d2){r{bYhaZFhADUOQbli=q)A^3}qBe}%odf?vS1woUIQ;8BM!1~T|+mZ_cHQd`uhmYy)eOoS}WRYBYPODd}&b8Dqz1tvxZ>03XKN5zm-zFeA=i#(P?Iucavs9B)R;gb<yu<7oI?F4iUfa+%m(__OjH*Um)Z;k*Q`D5c!oPX;EmTsK3}Ld>mYkRV;1JY8!~(&Yjt=LFhYLX~VSZ2yGh1L*BGbdt^=S@g8B^Os(Q~_8pKq;J-0eTe>1*OnyY{JX9ubCpKUT11=ltrrjP+-awNSv{;JX|y*%>wc9V~(VxBJfdHHlE8$wGS%!%#<h3uE<1liKf~-v&X3=xdBMu)hRngLsg!5^QfsVD2HX5V@uK;8uRzLvn=AtAq78H#X^QaS=}@6fZ-{?gSVz3}e=X(;_JE7D+(ZKMJtG6Qwo;kkC1?)ds|38uup$$~lwy#QlYgnMJ&kp*q@iWHjY7<@!;c$?)mEod8xlk#A-I+HwJEANBS;AZo>)8A%R$|D(d2uJ^rNYnCA+{g5J$PUr_q#|91e)FUsRl6mL_3Mm<wq|zYo()#FX`U(X0D%1=W>7_5?+9REr!0;(OAoLo-MD^tSb%c<tr~tljK;p6O2lCA+LP*>>usNTkv>=kwYtVxY`)p2JNL?dLh!ayBd(|{Yp<yO7MSl<0gS|M?LQJ={du|CFM02i54X=>Q*>;!7(LPM!iD+;j3&6AE4kKSgAdGgkt%KOpQUg8GQY}BorHcyV99G8I@rp6w12&%_w^^-(lBM$Sn8bybE<2V6`Dd<ZZSoe-hGH}oeA#fwp7N&v>WQ8np}mv!epR*Y3fimQSPtKkF+Mm((GPZ%L0o=&l^rW+KD}B(ex921J@u60u198cp9TNK7YgC+PKfPckU4;=><<4{EFoxGv@@C>Q<4VMCPC*H&;YP`i8PjWYP;O&AsM|)Vv0563FJtTBaNVDC&uPG96t~8de-~7#s@Sem^bL_5In0J9dGM|2Zw@7HYxBmB8k)4In##O#@j5B=mxH^L(o!@^ntiDLcaqor}KPAaxNT4cR{=yTdV%6p%P?rO5Q*kVLQ8D%HyEovVipg#WKolcQl<9ERY~|DFY|^u9lOum8w5$kr?OX;8Kj!AT6c2*V<7cb%yOX_n||`U>=oza0~0XC5_QyAIXH4<G!FhNHQ59!i(HX!G}qjuB=ofymIp25r2j!mAT>7@cc}wMD8YuP?+N{a;V6KDk`@GO<#&PniM94kC37+v|4S~M#n$I*|0~PEvo`aTd(@8AI>E6cy|+Y8>Mza8E9p++U2448i7U!{EVV;Ou}J9t94zDeR0pljAm{;1;~=`jzvWOYNq)ftpzul7;TP$nFFrwD{<h2w3nMubc3j&V7A?Doub%nIV2;26nJ$Zv7)sfQ^`2O8=RGp2@Q1Pa3sklsnuHi?whs1h8nRXE01F(8xHE5Xvll(o9_|1qR!<so)Y2gyX!-xgab{*hn|+j0Ggn^nbb0)*L8UbZcO#pVDI{Q{M(01sejgRsl)mhDS?%*g+Y;JlY-CwLmm%Yv*ahl9!A}c?rdUF12%{y{(Yh8uF$%FRj4lZ`k&V?vAfm-+p;oUF=HG79Rdqqa4Vw6i2ZhHZ<rNW>6Wp8It?zak%1RkO<39C15k4;LD`Yb!ay79&|e_zw8t3Go(8r;+n2;OcFFW{bILUP5MXjgMuiUc1H@)Kvf6+8_e29i*n?Zx1OM+E?wDs#FgcD(h4WO}8mpg39LTm?4@*Au5&ceh077C?;U)2|m*j9UdU-%}x@=M4&H^G*V2dX^+1Tzr!KU-oHibcRP~MI*GywX2@@_(tG$YUX!Bt|azROGZY#V^KtSEYm&|$Txg=&~5^GW?}l3_uqoGgjo&8}>cfb+%9n4TuNP&sCbAoj+pdki6V`d2#GD5#7v73@5>z`^F5OfXQO2o*9eXN?+0dN4!l-#{jTQ%<y*w5qXdw2fy@FT+EqG}Gm-go?sqcbCEG(x{4G%oTNn!?hT*0fQN>L(LG93$sLQMI;*Ty0^1R2A%XxQQ(?^+|#ECxd&eZN$L?LYPyfR_(K3e@%g;@upQzX0zXKHjVu3daJ4EN-@!tR5@Zh~9RW&3rb{uG7+tnY%*BO7R31fN>beS*x6*EG@k0Cx1TSq-lRPaFE|^6VErpy0$*}TW&(>lA9na7gU!+*Qt`_&Pj-H$}sD;hdb{+q>z!JcSe*Y-wsVY9=o`-Hfvu5{j10It`ChQs*>nI?LJ}JPXYcO=v3xL>-eWl20P?yF=q3hcg0ue^gD~|x`aEp=yoSqX@L{5{#1ofDA1dSUmX}4e*EY|dc3*C6hto2LK7cZ`czJeiI>Y`U<=XwBj6BZu`$x?vt55o}J;qX8ud7<Hx!V%4-0VOSv5~LZ!QG+dtI*jWunbjSS(5NQ2_|cG1c<c<9n0$eS(GXD~(l?4@4=ZEGYMqNr5vD(VU{dQPk5X7(BKA@R1W{$zSXmrVU07<O)?~eztV8Pjw<y666TU3wZ-efmH?Ole%4bnCmM6z~8&((Th`0HjdIxYkip+jq$!7qqxIY!NClVru^;09Cj+pO2K9wqFcu|k!b?6o1(lXLVCmz`}+daHi>&m;;nJ0z?M|(NsJS|gje>HxOw3vhwjfpr7FfxNLHrm%G2k;ggP^xr0*(;p*o1eNph`kn;xuuPuPtKb}GIddG_{<Ce%Q3j>ffFXjS0qGs{iUe76`v-A8ST(tF*$D&_uDDS`Q<?ZkmQ1~X#&5hx(S%o)sN&$N^F}~>h4Qu6}y?cRi~v@?U(y@e;mLO#+i_3^zN*6q+Yz5s(_Vn*t?1wIS3lD#HFp*;HJc_o4)a1S)ew+6alBE+xc6wrYEQ9t9f;A{FWx!{)RA$01P4)VW!Rq*6QHq6l{Zr1t_9ZDrwVA=fJun{iEUx?Y-<u_Aq{V1d<qOS;DDNgSx)T^-rg0QZVf@&x>x9FPu}_-~ix!UBae{NDnvd)_gcCdQJ_WP>=`7;VEP24-|ChJA-g2JHf$Os>fv9Z<2~sI|8Fzyw0_T3)uQ#IjlTALjf1-KPn&P2?sQMf;c_BTYI18&oS3QCtBgkO$`C1&OC*+X_MnsR@}ZK)z<|_3jT6}H-i1SSee)6P$NyX;Iir!zi-F=ghEs!ef(yx&gKT;8=svt%35*yUbDl%L*+Q8(ZSdU61dOF4Pco+zvf8tf*qCk;!QfCOPon06QY@iKwhliHjo^Cca|Rc$8WQCh~IYcAz67Ux_=W5^i-bm+ttKH9(1%G!Pd#gty~itQ{){?<T7z353X}nE5}t8ZPJ@b6Z7;RsI#ij2N_DZT3*;pB7ktd9f29ASm-X0&LP>lFAw4J2(P=)$X?`+{+7#88a>#(;SWO7>h}ATx-+KV1iJpt(N0J@FE`{a=__Lel4>qfxZoh8!C@y|pw_r`At^)t8)l;C-e9Wyc?OIEI;rs?y6L5B8E7&h2piwae|*ZF{CeJhpv>(>8D(OyREl(yZdHv?J{Ye#%uYqi1>l(rDDLY}*Y3+G#3asTm|0X_d1oVEC$HDm5)<6BbQJC?w#J&rSMQuHF9utWAgJT|6g0{{W5V(E2veX0>4TzxK>FprUh`zpDoQe1g9#5?Nh2W4dI{jqmvO-d^g-5o|1Re_gatdZIz<sbNwCy>F@Kv0DF{!weAZsD%NwY30sJTsEk-*|@<aox;SUU;jSM?mnzH5iL*k?<E-=zkbzpYgv({*n;-u;8F9M+L7?v=c@z8?4ArR8&7@5ht!p9#5y-gw>N_R3LJOQoB*Nn(aL5HDsv2=pF(o4j_?XrcB-!=Hrsq;QiDdT@$AC`!!M<OF6FWfl5`>cyY<OH>7k${iRY272-7pm4l(B2CrIfC!k`rtm=(9%E%Uc%YV@=q|olS<T11-vaJ1uwe3b~yD~l)38|*r<JW>jS*0V6Jf<AGWgrG$cH6w2vk97fSOc<&ddf8kRuW`vr`G!bB}-gDBlVo)GgD8$j&$)9~oO4;48@12<;a02)bH+#bN9uMAG6$1SInA27g8v%>B!D8_y<qe-)#h$1>TQSqAAZ^d87(&w)8ndN@YtlafQa)0aaXCf#f&sW4heanW@1#qY?t9}yW?N*D3EtA_7HOU~zv{7;7zO1WvPck-{S(6&#97oz&lY|_E>KA@4ug|6{NDNQP{&RR{D*nL?F3|ofi?4-(gIJfpIY4;^g1S#2OoOq4S5l&gkak!hnunGpHNH6>jo}SIZiLAqEyKiuMs%CCR<&rLf`vo$-w5RZS=gHmZ1l2$Q0{A#3(*Pve0u<p#h%2&a%T|&%Bm5u7hSPbS|VGx>HupnDw4s}LG+^V3B2tQy-nLQ)&4Vb<y6YaxfZYMsOBy{<{Asm5Jykyvm`3|z;c}85r8<7DX|xfwhO%zQsm1nOv$=Wuwsx5n9&YaJc<b57Ue<#3w<a-Cz>VMXlPIV;e<gDZ+2;9+|qD92jPRcoX7;tkE(<?_OW3??(7HW%;}7a&nR^hR?g-L67dN}4u_8R$@sX2S*miqOe?MkBbTt001t!4q;_i+qZQ?+1iuayfH;}Amq);e7j67N0B6*)Q!4-S?1r~O8)E$&kzPYIACLk5MYaIM&q<9#N%KI4RWY4<Pd&R~PY<*7GXzR^91wUA{EhmekW>LyNGWES*_gk7LB1a|(k8ld*rR!U1&LO#JOnj6SA;>{F^A*9&8~p1p=2vkEAbi$5l6s9#nvMFw7_D=bNF-YotTinG>d3E6J|P0=E<K6v$<osq2h>GAp(vbDUeeY%!vMH<TaKP0YR;9k^_k>srB3;p9lIKR$S08(r->s^-zhTnQUf1NTb-YOu&GR!$(XNavcIuE?@a4$9r!<={TBm!5@K{3^gPOpG_2?55Kx73SJ!CbMiKn<@}Wtzmf+*(LnF@))>VZpy01x@)xtfQ{mHvwDiAk?KUe9(X8xAPZF*A7i;~>DfiWB6Z;3AU$Q5j@KGNmyUkmSenD+#k#-BoWgqw-LyHVQSGWVf<|_hoMadO-Pd{60vr`FUUScNnlO$53{ShsS2AOd3+J)@6N)nkshJIQ?dw8aqc|KNRaycNIoFkGDRe0E*MTgL8)*}zukladV;%i*%&NPnp-7BVTE~R`*7#tvc+R!$??PTF!Ln4VP0FnppmtR0%x7R-w$EWoD^`a-|IT_%90<7$)1;Z~cCbOIa79EI+6!Ihl)@w1_uYRT~DfsZ}xolqczB;No{z8BG$9nN3PRd#L3*9w>=qP(H|3h^mG!&NY=OsIePvD-Psp072wT8(li$t!RNTiq|YK2yyoqkV>(Qi|}^FXo=_G5JOc>~*QitR|0e*hUEoPWGKNOn3@b!w77AiZTA{I`4cbFpfmHL-!Ipm_R&DiGnOjtbrrRP4680nn6d%MZYUZpgLpImAu3y)AER($enIZ4_=W)rO`+QcOzxf+OGdJ=u2Aoo%}*=a%h@vgIUVG^>*>?rdQTSPL*hT-R%nb3wMo^1cjF(3zypb^i#!t-DHK3)V|EY@XzHs&bU2w@9aKaSkhIqDD^D7z#tdQ+)>$zYbEXA7SmT1XOOwWofJ(z(tFKn*PB9``I2oCSyPgkXd*LB6*=mTn`^54b4Y|AZki6Y)4{n@)p!99dFdjFozMCcTI^#^@8=^7m9DDS{M(n4ykq&@(9NaG;Q9UG;GFbCx7*K$;L?$+eT3=oO$g?Zl=9^9V3tN=nKCAO#Eh|9eUguci?xpnbvJI9Dpt-gOj^22zWf84}Jo^J!%95mqah3q$oV2npLTedyG_t?~jS@gg&IjM1sUxrAjFhOpfp{_>(47HDT2v5GHm5j|O2$SWmTku-JARvsl-U(Wz>!H1hyRNI)_wrek;XNylaZ^_Br<&Xpt`^&XorIMg0!k^0vgQv-;J#1K!#Gg^pJwq%WUZD^%+Hrg@CD)S*A6;MlDq@2N;lsYpOei2)jcYmEKw;9Y7g&F>6vPx0=VILbjj4Q+Qfw$X}TzyWQA%8|EwxtlrGtGjMp4wnckag@@VyVm=aC0Xzgq;;Y?C>4#l}CDArJH3Y+I~rE!S`<inoM~0@bylfk_GCk!H&rIw@Xb5@gXM#U2KZ;4Wp*P2P@SHM|#Ar%rRtOX|J@H(c|RRzM|?j4cc9WTn62`*&Au^*&RG8kcYEQ(DU7T8q8;2%s(DqJIV|Iz~0aefw@Q5LN9pEu#7O>Ia}8R5W#NENJen`#RldcwJ;+auLMdGy9@}z1KMpcFu>SFt;v=p-b{p3R$)DR8&&1wb~Gr*gpRD}Y1B-9H=Df!s@yX}bcM`!^&h6lK!DdF?cKm$BVvz3u|I@YmE=(*IkN(AA+W;5^%?fCN~7~1;ZhAHisvnX>`nH%){a9d9yngozni{~Ai}bT6KLTAn_aQ3TiUW8E3v0S3r9`fncgGSuvURki>9zB5TZO{%H6}or1W?feEh-#zwrb5M{geyCsbjHw`@d5k+T`w?z8w1^ZN-HmQ8&YYYobT6aT^Mv?E}KCGn0y;b;$<<n9A?;E2Fstn0km+dtkgszS7J3<#P($-miD{0Ym&wMJM#+H{g@hK<Jv`G6^&bLi!(`Qdp^Nj>t52g~t7!izi|$^Hk-p<usJPC`E2p?hvA@9m~@ZXeo7;y)U}aAc-hC0>p5HKyU!@17xTod*9I+Fi}Xiu4v`o8@b*u1X_(J=`u|r=H?<)HvoU8iD^Z5g1K4Y)9ANwC(W`&$U@}TWoG3rg5;wuBUX<frwewRjlZviA-f$SJ9~LvoR((qgxwp03<O0Ij6AILwhO@GH*|&6%qfdODnOOv!ab3n*{LN%1Rd48FeH|)Fr(d=uH@^s;NH<HE!zWsjf@|lD#VPt+w1f<*Mc0Ats(;bKt&m&5?CM&2?z{e^wU>5CO9%?J$O0u<U{l8(v)>F}J0Exk;cW9Z%>N<SLWL3NqV>fHegXZ0b`0Ebh)~Ri&Lz)@UIO)2M0+PIMVg*kbGc#R@Ja%%1xJpdxP>|7sM_#{gn(k#T4=dQV{;`X3M|#2FL<8RYM(yE_drois$#!Wh*Gqd}vk5=Z-!voQ$9bL*;s{i*2CzP}%1>j~yu*%DOndGY_zg3eMO1!yB0$*AF9g8)J6zHQBBHr}l63{xsS#aXgX{!IW2Rb18c2#9=$<iN}Vg!p@=QFOub)k(L1E~g}LTZVDvMDfQ5J(go(fj&!m=@IfWppg(pj-NhSMHuqMxHf4pRIP6=dUh>zm4YvMI`|n+={}#M&gkUF9?bBgFQYf6%Jd$CXvA2!&uPac<p$-_R&*e1289Hz72x2$0phLr0ceDEeFlJp;cN|%=3}cNqp8*kSjpU-XF2)9#KSttjESpua#;d)%x;W^MPq1V18kuBO&_;w_%hVPn*<J?I8LUJ0w_;4Ohqykjg}HC!W0^XuBjw|o4IX=WxGmjtCs+Q&=lFr%sBXl)a$03talq&Pn&@chLL8@M%&A~c*6rDf}H^223S|00Eh{C9;la?2+liI;E4q{`am!x%}XIi7~NgN!jaWBZuM%{y2B_P%cQG%*ZIwft695>L#>E=VF-8!n$QriO|yMvkDd@_A7fX_S}N5rFzx73L4@>#@dce-Nkc=*V5<(G_0MJ){3g}|b9Zdp?IzyE8`707WD%w<h7cyIw?bz=Ot_Rgt)TmJ5;=`ef{<>x@CSm>C^}TBKrKm!v~XYW)P+X3X34o>={gc(63JFQHq=7>#vmqRde;xY77!*A#>UT1#Jhf8cqHWHx&4?q&-mZ8-<kN5j84Qv$fX_T2>9pl=F0~e>Pb#cmu{nO!T8XsE|KP-7Fh<=wCW?=b&+4s>nPG9!v%RWX_6%n+<A!xsnWL~2=z<bdX4*Ce2d{F02jV~D*F1th;%4~CkPOTg0ZoB3Ll&3Sh`k9%A9ozYvNLr17eX~Jxnb!^sr+BW=`SyOP!h+#A!KUV??v^FQiHXTEp?#s@_v1*eF~O5?(LpOe?FHX?ujGGs{j-AcR6Z{CqM%;Ucjl3sevL7X}doyk8HNt>=_opLUoG#b$3#Rce!_6K2(<tHw>bdF3|Ytfeg%-oK)d7H*-^&h30JByy2!?tu;t@!dUoJmGz4C&3F7db}EJhO=4hTGMI#Hzo~UWa^QqH8q;jUSKMJJ*!|d@Zl4@a47<}lu)C*J=t&hcH8MK_nm|1xr8dPC?>f!T)#V67E7w`d(((n((5Kdw<NHWv}rK*G!UWNI@3IQ+R>Py2ooc5%=?^!Xp3aKpO1qhMm&aFNmt|ulyR0p$HNwQXzS;Ol>k(W#9#$F4a$obG68kP(IhLTWZbOFqzBQ0zU~$jGAy>bvJt;7rUS49CVDriUz5+~`G9;Gy;xE;qQlfP=vO%8GWu@I+jPkmvJyRz8&wI+hqm4dw#$EUdnQe*<iM7MgnYut+T_MXbmA$}B)T^eLPsu&MlFXTGmp`Xj$jJA<|%r;m+PJ`@(EePK4uDW!IvL-CFZu&u79d=S@<5pSl-&u$7_+6S;1+J`qSlb{=!<o;OtX?9}7koJp-SnP(qd9s3V&oq7q>HR@fDbTI5!L&m$9%U@yNO#7NjBa)C494!;g>UsSW#10zJ5*xm;?P!!PX)i;9gKA$3ZT+eH85Cc2wQ_}ydE?=iSWHwYb80{&dxw<$eh;d6-dimbx?~WQ4FrUqomOoF270SYlOnNang!)O4A_QWJ$Ah{%GHjrqU;)>kH3{NQ-0313+QpejC0zxLV?+3STXX1enswm|I|kASsa8){o<^qmRG%v>ykIwz%Kpe&-7;XcmlMjt<I_R>hqBt8+FsyYIy1@-E2~E=`XIGZUO{Wfr4V=p3-wXu@y>v>pebM9-zhi)TM>b{AfKo7kN=DeO5I8iJAN1TkGs6hbX)WGT9tQ_E|-!id(pyi+eJA%8zsaF1r*gzdXC4RS8`yJ`WVCmQEFDw?dsS4(lI91hkfl?pQi>P{HgrEHiDK~QqK{zKvMe!Thcpbc0Woc1oLDRc-Wvn6Klxt`UFCF%2~<E_<Wzs^C~#9L7uY=M<5Z-$z-;qL`@^LW*7pnfrS+Kc`ILx*6>VY39QTMAGn(AhV~#^x&O*KqaXzv^rWbbL=}sxF~0YY($e4^)UiukmR=uSwZ~9sG5Jyhk?PlgLDXat7c8Q>(O}yYaSKXPy-6v7dveaA6KuS%iZ8HGo*s$PxHe>;l(A^A0-RRSE%(^!3DvQshA%nDXD+~}RfF+Of=EG~h1YeI-i+dUaoC7d5AIj+rB8voGp0n8n;4O!Da{P&#FwB=M%>@J5yxgHMV+W@|7J$VVjh9%o!;BhpJvAMd=j^_b46GZK9SLdE34j3bc-rwLnyl-NTLpTh;#rwb_Df_7wGEI+thB#G95qsAK6&%&;?S=U4a6B0+2d&Os8?%rI@p4gj$<h&gu-7VcX#k?1&UMaxWYxa5m>}G@~+#ZDK6Sw>awLd=%pDzY?mzh1N0~l~UpDRJUdwO%&;MS12p12<t}aLo;;M3DHzUbw-%ZLJv@B0iVkoZ$2->tkB%47Se3;y-Jn1B(udI2oxdwMO4o#17v@l`V~wInE{E&pO`TZ#BAG7xT(KB1!ZlP^+LgMKfXh$(sC*yR%WPu;|lJ!kIFJhWax8M6Q2z5QeO*kKwjw&J;-r9V3=KM%zMVqbS`u38)E9H4P{-ba9?H5cRUNw_HLzx(nt!3F=w^6I;#Eli#ugoqjycrnmqvDKAM$etoGJ<B<8b)0Jwns_P4;pt2jAKD9{Rn4+};wPO+pDCJSV_!@CD>5S>nXC*ZYufH(uS;BE!-aNaUPi9qeT#f?tx8h&B@je4U#<f|xcNJx^e9Z%&RH#<FeBT}iP_%UGO41+rm&1sJIl!f3{62c`^BGVJcgf%o$ToDQicEq~!6O$h#ucMsD$>C&M;*}e`#A9_f5uZ$~RldTh*QAO1B^;KMmIz5inI|SqPQrtL(p>T_+z!QaGKjt+1*9JAPNj4~n1^0x*x1e{2SFS2VzmHaoR~n8GRE8WW(AY5-)3xYd7Yqk+Q<fgNV6)M_4*mpnhOCJ=-V`c+|5N~vFxGZA;FF-)U3sgR>*lI(kfnqx&wXAa2@KNjaV#{DLMR0dfW>~ngZ4$&?HH|a=t&oaZsIycWzh5o)?dD>Ak^{(o#gRCrEwoT}^TKRCDXDXcq5xazrX#x>`W&(fbWZSMdj2gWx%CK+%_Ck*+#n*tykcDM(N9X{ISk)Aa@goe~VwE43!Gj91u`r-yOG)wEj=7y(&K0_kDlEDqe48M?fULLUO0Tz&DL@FYOh7qFPb>g4eyx)XdAI8jhUxI|g*uSZRVOIyts5&q~RvO<xIdFzAh`Uem?Vem#A*j%rFQ-MQs%j<uCRZj(y^Z=};1%2Rv*()KllcEny#9mL}``~plYB>y5`r**+2V~2`vjQ3QlZyR2bsmkqpDWCpYhhvMw`i18@L@yEkM<{98B}GE`Qf2Oz~Uk&MiA~JbUe!q)ZPffD;<v83y&)c>+NPb&5Q%mjS!@q5OJqn9?rlK1<*cFH?`%Fw%oLRFyU`*W(#llQ|8mxEzPSYdIT25(B)g%(=e{@Su$dQDzsMf32EMxFj^ByN=|+bKE8fxB<DuAog+nvIU-b6@@|_*(X19%New0(*PceqnV!Xjx3he8|91*hYn0=uxj+t~c<bPC;=1c?5><shopCB>s>EhP2|<ns+JgZV_<}v8Vu+tOXbX--iyC7o&A33{S!%~~nc{`mC5i~8<mkAN)1Wg+naY9y^CR)e#GLM3(zI144#MJ1w&+Oe`rkX-&6^4ax)|QfnDMFgHzh-v=V)!7bXwjT79>MQOUnt2-=$y7e0)XJAW}l)j7>(ScRCNA)Q^)hSa|?Kg?WTXDaerc205}4N%e)3Qe%TgBAhdA^jxQ7IS(!p`+kOo(E@jI&+$q4`L}0pE^lowGsaVuyw1bPEukw%r}Lmd@+>DQT0LbATu_zAqWhphKqOWz)KQB$az-%aSI5Qi>u%?H=Vpv!Fd<wsib?|M?zH0#fG2D?i6YP7Tz;q~?{j(g%0C3DnqO@t(TZnD+^mi%fu=V+3ll|Uhg3?#*UCLPowFYC_{=D|&J?<zqi6u5ovW)c7ooM-)?*GKZ#R4}i)bVI$NW_+PE}+gGA=5TrAKliM1T_^-dtSXRjEp1&16Z{Loa_YN5oc{S~ZhnK!EzWv1`X2&8$LgPq-<}gW?he9Hrncotve-+*`qzP_f~N7RM|Ij*6DTOz&92-!(Pyj6^tc1;p4!4t)*MOof?b(vyNB7q=19unf6ZLKJQ8#)rMM*aLUG0aMV$1#(a^gjm>1q!oi~w&)?QS=&Mq@D1ObStrHXzARbsj{0DWX%lV&Aj&}#y6f%Ixi5A}+;XT*t3;gv7}rJVsyJuPIc`dH0Y*NNjaZphs}Ac0T#;9r>SU=GPh~;j^*ZVj;>Auyyr7W$S&kIJsR9x*T*D&w8H@`2ueBm5#=~XNjJ*l9rr5nYq+&_uECcGl+tZUmr`{O~Vns<nIUMt9Y8OO}!aJ(aSVNaSVp(&#$oGSiY#zh^)(tKqg|53Hi~9pk$SsXb2r!+B*}kCAs(%wv2<;{E%(;Kf+rPD{TGu~gD%kyP5afW*yt`TJv@vRCj*$3#K!CN{1{usJA&+{Z)Wbg&aWi41>mueIV}4zAdSgbc4TgHf2`iMW{I*L%I0Nj6n|O4AFO-CUBi*#<^Uy~I!)!>JTGR$8NVcGvMGwj7`oD}@*u?e=vz4f&VQDRM(m{kyRHwV3qsvvDKx91frBgdmXO{;;>QOz8Ik%B9Z-x!}4)xBGE!U^!+}(OZ@E<y$m4-kWjSNJFJ4{L>(VeqVquQLa4FZv)^qg)Va?oj(A!e@3bq~_*YjVH(u~AW_=8ch3Iz1Kww8e$#eoChCx|OD5t*rAr3?MWbf%X3a7BQ*Hg%UO{Bi`eEFdkeB9<?YNSZU<>3R`KmdRb!;zI#Xy+jJ2x!No>inT~||uTLmzi#lYs$TG9x8whaYdXmRlGY5B%gMNM=b0yjBUT&fdG^dYdN-OF!-VBnGQov%khvTHvc&ubsS-K3c1gTf4`<%2>=nK+2TpWyYB*lFpH#a9(<0>t^g#uLlyr8i79t)FPtpN%`_*aC$0xrLVCrCCfC?RfE=JQOWyg~-FD)F??p*a=E?B@dlrxtpaZiX<qWKLu@`(6CXShzy(al_`mmL22u{*0RWBRcvSs6~G}_j<>~(8KOZ%VE0t_U9PjxXheLb=1|sfj%kmLyE-DN$rRdj;iEMCAD><%=AGTC%IJ53ghDXxP9;+lUXnc+{mu#p=>0QOg~^Y;)z_NH1IFG77#(YBV-%Cr`q+gP;n~6>SmduU}*gGxQa4H19xs|t)}i3Thn3Gzx7=rq-t<QBOnP1m(vsZ6-(Dnq<7FtIMtD&o0uzO7_o@|{aiXDu!N<!d?cHm!M=ee>Hj8EnF!-y<a#kqxM1$J%dyKfE<lEuOc*3eEu)7k22t~46<!A15lQ_95X8<e<9zWQ)GUY(e4nW|!zDaznBT$h_i*mhOk2mILA_qQa*s1glw9x6=iw2kOpG?WW|RQ6U@p2kC8#j1NX8W7ioBP%6DN&TB$t4wQ$cBpbFd^5@0Gjcp+zL^kRT~-zO!&{cjqwA{6`-mOxlU+jMGM7EA%=ERk!N@E8WFRyAlxGdqbupj*G~Y+2e$u<IFA^9faM`%%^KBP0D&n62pd*sqa>l6nL4MR|x4*B|tIrk0)4HzN-uFHQfPf|FqU4hpo4HSKS7h$n8ijjql3Oo!;qXbNwREV`Q!=z$ss_xfb^)v$Qq$T&yiz%@)8ESSRv)WVSDbvq<FT6r0K25VXec+KE4;j9X9`v23tOY+h3ad$$<IzIfAxwJi8?cLN7F8v0LUHCnn=F_)*^<nj=T`=0*>OUf38RS#E#6a)GQPeCz>wsxSp|EpYfs{g5)7F3<szwnfO<Djz}S-W#V?CHURS1MTQq=D2by;J?Enxt)w6CKM?Jv4Q6vs8;(Zrm5rxz{|fgroC2)qe}+&esIbI1Ce4mHSG09SlD8`D<O`J{pQ-F7+r7S|(QEom#rwMTABtH?cZz;UsND0*?K^R(sX{wl(y9r<$X%XEAZ4u5}5KFoUoKDV2mks@s{Ts=sj?hCIR{wa6N~^KCT8cU8W@I)gFT;{iZ`a>wV`a$Sv7CS6kb1#{}WuUBp0y8wzBx3odQ;w8E?M;jM(52m;aq!qV(oF2Ib=Xd9}B!TRhM`xQ6oiRWS0cFh}d=UXAO2?weCt!C>=Cz<pBEl8eG9bxi69Y-p8(__j9>_jGJP-@mg)Dt*W^i?_;}}5(k@&!Mb&_&yAj@uO3{G=7G*mE*&n3Q5>*w?e3;$CR+==Iq&lcL0%Fcx$AnJDi2307cBo#n6?u}@r=}S^X-N(%$Jg@6<tudmQ^U8d8v)V6qO!cRL%lc1%FKGuHJ%Zk;V`39O=B~9)&zw0~Tl)@{I2xqie>>b;l-093<jp{|(#ZznH}HU;3{x!SskvE9*p%+wNw*0Pr||NS%5r~z8mRcTYT$S`YFn*tXKMw?ZwN|T{YFO9`Lb+E3N<1cwHY1|;W;o!2t;gJE~zKPx0BlTN4Hd_i3$jRe}qe)myc;-QGg8!DD^Pdkh2Rm8(cA^WlTcG@6;!7_&z?yhZ3CK3AyE3*(MAnE0<NYBTdfN1dn(>u2MicIEe((^l1{DeZVMz0T2hUsJrevX>f2g2%Lg-lneU)37yAl{+UF3G%VZC+F4);e4K<^eTrn<E6agR1^Q1}ocpztv93`09AevLR1boOh5kn1Ufh#{-5Pw!Hze-99J6{8K49V1$SdD)^M8)qg9an8GUI^&p%0lvm8&%Yk+qj*WKVy0)*$B5n}&u@TA!q4m|6eqhdUN;_{E#Lipoa07cIeZWvF%XCifw4x2kH(f%7=rnO9y@{dlh`PV>aP+bg%ZF&f6nBo`ZQ&scZ)fQS)ajd-xNt*Wg?$H5_8P5P&5nZ}Cu4`A_?5SeVB;vB6Z#qN5gswNJELi*eSqYT9xza5DKlNd0KrrH+)n#wf?zh}Y*`$Lq(#4r$%Hz4T*-&ZZ9;ZsV6qa6PMm`AIY3$ak8_N)`l6vQ>=S&zKw4caAtx<e&J@HGzS={@}BSXae-);P7EUf0T|qQEStTs!WDE678IKj$mwheRznjsW5A2#yhs+ELm|kz>EpxmzP0vGwTFy>`TjWK=$}X3*!&xGG_Ke^i9^xgF8NPJITP2A`dQrZ|0;33Iii7i<Tbz&M=CvyP%v!dBUlaQQEdW&*qg+>3TgHE}A1rX0R0(JF`pIWF<8=EkH~dWVv#S`1^3bgik<v(^<wr%X$CC}bmBwP052!h}i?Bu@_E{Wjy7OGr~o1x5P+*%9va_Nf}1mAY-(shCr*pJLKPx!B%GWqW&&d7*_%g3N<Pbv~XA7;fweZTDi-$trvTEsUHGE~FdR>9w~`+l=$|Xk?bTyx}6oPC-O8x3i5oy@+NmWf-z|;O5)hngnITJ8(v55`HBV>5<#sGbM-n$b-$_*`uSyAo@-08ZtGHfA2FC^^3jQiV2R&f=IDySaD8!4$F!MxX{DcT3RHBbj_S<z^^%3r5$!WLv0UAM5}nhi%-WZ$v(q-0wKX#HLvlljT6_vS$0(jpD{Smk2liyn@z$1(GaAmwUTMY&u<-;IirT8pGKD=Q~O=P{S@M14Y+LRNSYc$EhsS}L<?xj-!@jE1qTz5BHW_`T6$QAkjcGKFbb+*tD^zda`VM7-`_;ynj!M>MdT=c?$daa>yy<v#ueZ$5T&o<A^^RhlsYx~z}Xp~J3em}M%5Bco0iUt!K}AB`_D<ePN8Gow_QiyVHuQ$6BXHkBu4B0ip7q@eB?w_*HmtUzjVJIsD5RYPPEaWZ%&UfbhgHBS-Sf@UqrFPI1lA5AIx?yq7=Y}7M+#KDWr3vY$Rkn1<cLEL^=DwBy1T3Iwta{QwvmgG%-OH93CNyGUBmC`$2#2*F@s3!sru}m0#S8I|$yp!<&_y-ilGJBIxc7^QC57%ZBnU2@o8vhyiA3LRL4+CBg0@x=0N`F}A$(YJbz%?f_9HODb#sGaaX}Ys`OR>JvWX*w04927}HzkF+BCpu6+vvWztPS1#~hG_}Fmx;-)_=i_$P2xX<5`(V9|Y-nt~nEsB`yF=&>nM8q%ZWwU{-2!9m8NDHj^6&O%6NqORg5CN6P(%a4BBE2cj^A{}u{#Pc1X*L%?JdQId!$cqS12yu=zj>`l1E&{;5Wd=DA)GB!?6;s<nI1~U!DDFgn%>T+Q+d<n8k2+dZ12;C$TcN|JOG?2|O>XeqvtQtWZ*Sw$z_J&c`bPX*KJxT>Aoupo;BUn<?(L-4Fofm4&D}=jm~z%A7ehX+2BkOdDe`{*wRF6OYp$I(%6;PV5sOK#|r&=c7WQ4Q6==x!L`_hx_Gu{<Da-xnMo)_#GWgq)E-PqbrI{RYvWx!N<^a%NZ<pdV?_L4q=yX&9Z(gC6cX4!eb_fMz*9AX+(?Q6SmO)T;;B<F_7rR=2)swF-LYv+#7SfNaT{<_UGtB85(=-Uu7Sj{It)_VrbVzM&dY16H5x90M@XtQuPd!wbF3Wa5l|rn5#v)^5j2-o)Y)$qvcHoIV{bXpbI(Cct$Xut!|CSjz;>v{hs>)&w<$j+_!yk!)g?fUOO1x>{pj%H6En;u<Y~=x`VQA!3RCrO7<c3`UfCdKf*AEqc-K&h)b#fR4Eh1O09<TfTO?;rOGa<Rm57qzC-K^XVbGtwn|-W7}64?X4j1&&PH=pP$~_UC&x19TnMqeyS^`0YeW-6$FNixGW)aG($L$h)Q&>tEESwv`@2f`e%<@FD;bF430X=yv{_cw8Apv5uE;Nc!iALQyGlZ>*zgAGv3ZA#Lu=q@Z=5ee`)KyJc_NE#o%l`UoW$D#L#2nOBNTQ*1qSo+7Oa#^S^M*qe23<1F>@|ly7{%~lwR1}siIcKV>?MOL76sb9|G-}1|`DW@$Oc<@EWWgoEV??_`3~@e{>*W(PbB`TCop60G*ef{MvFTV#$TK(fSN;<1=r>N)E*01%3m^W=O()9cz64Z(~8KA$ot8=To-S!ixAioZm$?MKDu~M(hVjP<e+gKSly+THnUp`bal<?uH+zb0?mdF6{esQrW>WlU(9WhgGis)~WfFN~L1fQ^h6RsxO6D&2<&?48}3aO>;ix@e6m@oo`LsTWZn?$}$wOe_$ldSr0;81<yVny8E^z2U9UuPy#D&=s2Qt>9%$sW;<ufCTMj|i-NEk5f~D9dfO#4ghcd+D1H*Uv>;15CLPLrRXY^q8p?oR(cCPHZeSA)i$A=JzWB;Hu#%KmX$>Bvl(_vO@#=VLy8}FH8NS8TY`XL$Ml#9p;Wk-=IM$L>>_Q$%itC1yX{y+Lzn<fxYZZcEH9{8n3gfT;|3(tvc%-7dqnq`nFx%$nzw?kEGqb$NS3nrP>XR0gF#8~+kBdg62gtx-0vzL8ZGsBzsa{RTb~AqA#(v&OIb#PgD8^*<Bts@+CDwNqsW>!&lMl_<v=zz%tYis{+tvYR!+xw7cVT1f{(G|p2fr)8WSj06Su{oTX6xX8AUD+!*&2qQ&<;Lgt-_hB?>cUpqyq#N982$UCOsf$%L%0UvdD2;F8?lK*lzqja#rhxC1<Pb)2dC|pRBpdkvNNPm|6z1v*A*~EKCCUR=8nyQj<ZzzJ{gvj_jTTk)v(m^&AqxQo+OoL!d*>a}?;&EtkSnywmcJDGDc=c@#*+E0UM^Ezk}R-KvFLaqXhoP_Cj<lo*i&I92dLoNnxilGV-JSNnjIbCrY3?Ya0q3`C>sT(U3Vwd;LDxyUyf-_O`n(Jjr8g7k<9{1M#{fh^wBdF**N=3p=j4YTRhU9c3a8N>*98(+G^Gmo{LbF*Hw8&r5l`Wp47aK~<UF@t4;@KUHhKCM8Cr2S0&;L8=n+1+l4P@lrR9@P}|%Go)*?b9m|Cu&Z?sepH&s7NN(WmcBG=PZ_>rVnei+(K;V?bP8(*^5f1V&1sfug>#TLlfdTSpNLv29X_u?m=L5)UQ5NLe0q<Lh%u(u!jU}DMvz0(nZieQR~5j@Qn0QdS(*Z(8@6}Bkk#7#+cu*zPeaar3t_{vFA&l=a+c6$_#4j4hf(SE8B2Xv{#*1R>r_B$nh+P`tULxo=suGo-#D9fQqRZ#P~u9P+I*vy}WRkyP@ixyV(Hqy=tkJkkc^2uUdV<<I|x@hiW)(?i2K~or(HImsGhSL#Z3yx=xjFm`11-KJ3?enWabb9)vw<giK@%UdI*I`fKjzdV=t%H2!r#>1Dz#9{t=an6JU4%xefvwTnG&MQr<(0g*J7Fg)LdexL--(z2wmKV=vJrx@4&$n{p1;Cv$&ptSha<~Ej=9DeS=_z=V7Q7kybVBtus@&WUCI2YG<S;#>WQhRzb?9?9xgy93jM87AP^)CH$Lf#z+%)!wjeqsgVWbqCnQ`tl({rnoda&o)yfN9%(8Zb+<KtQ{hVtj>-R;nl)rm&5Nq((%cMT_22@cas5pq_XX3UHt)YjMw@Z*mIJY0?s<fQ{I8omc;Tf(QMQhj0^JRaa($zJ$(Rt&!%y+a9aqx)+xGyll-$7;QWCfi69nKrsHsxGR-Rl`W6i-+^|v3Y^CqLy#=QqA^zzyPd>IPhg~UhQj|%Bh?U(E%2fK2fs1Yve#wSZ_iv*$MrCr4x)Fm8!hipz8@XE;nSCtbrS;e4Z?Ik0VyAt*;M+Z2>@tTeb<_(H4}|#gyw5qug5e~QQmq=#>g=hfF;s|k@8?)Fa>FnOxtWow0QYzhz}cO`VRK$GMen%Wbt-^ga}B(6iz^(qal+E?G*dgCw1}mRvEcaMPJl=9mm~6);!T{M*uDGL%4Sib$6ap)SFebwC+)o9cux6Pzl2`{=2V6o;RgNj~*ma_P5p?B}NSqZ@@7EPjA-tbHFIptY<a?rSRKPjQ>DEd7tmWKm{of3!iy~Upz$M0kfqfODs_KXUm*A_CO<kLcI&Ee7r!Y$l1j;kD0~f5B1dpsF%qAotHRzjZi$+d?}`J5irgLZ%z)LMLSec0B0moe~zjY(I~FbQ6)EN%hAXvJJj`MPC6wM)iP046eg5y{da<MWTeO;9*nl(i3IQ>y`>|1LkTH~bqJL@x4>IvlqV_95c~NX7|3u_Q_>-rrntQesB*;SRU1NejgnC9?P$^*7uE^JJv7dT&#yr?iEm&9p{ckRpI=$_Qe{x$)@9fOTL8ZCvw2``Ky~Nn6dY4WH4jKpC=Hm!@OSkWckRnyuiuy|`eI;xzd0yZLZbIL0(&!OYl-IqB9$JVO{^|&56hC<!tm4HkQ4ku=9Kcvkvim(;!=sF{Am49XSwN!qID@Ep^S`}O|v9jXcXka7_|%-kBlER81ohtsnH&)9|xmLCq6>oR27Lznk}e`Zw=p6PW%-SJRN?3rVHnERW4LPtLVWJ*^9bWi9Wb`g(k~+K(WQkS*;SPqpinR0jA)}4!(-EG=wUSON;Th!bcNWisYDO`-HIV-{M5GxYe~g#Jp%rWrKvcT|E^z*W@U)SM%)3Vz8-FX{aV=eGGfZa5}c(dT|Bki~(xNfWaE9oi<-E-U3QW(G~=7${1ZLoSSfM+SNnQS9GfwQjVBs15IgzYH34WQOp#s)4mG;2=IbJGq1_VjVe=B@Dgm4XY9U8C5zp@Db`R{n$R!$U?1)9mZp-MLSg?k6>hYt^5v$=(>GN@!R>d1gEWI8@{)h(2>`BN*rw`ip`aoE0iNmKZWj%O!Kgki(eoQgiE&;K`SwwxviCSK&yA`7ts;fS*CvdRkTdi9B)J{)9zO4$&3>SxbpB{)FQUmXfLiLA+q%s5pz&wLe9zN+VU8fw*Cb|Xpwz{~JY#5|d2P6gUb4t<9s+I^epGk^F|Wg#nRg<U5@~(56>jlPPt@p~e2=WzBCBPJ=<Jqz%~2i+#e5Qj86NZ?`rzPH75xlNm74A2?&$1gFacOZ@9sYWvl6jBwgz^(4WAQ0XZFp`q#X>(#!t5x;b3c4uhTTk6KfWJnU))BF+a;ECAu3v9$kxe{x$(EHZfC~;0jNFa2EvgAq9D3Wk}!--^>6h&W!3o3<4e#;Jl58?VoaH{T_h(`F3hvIv00zs06}g5EsN`WlJ@Pkf#|8Uex4w9;Q6QaR7>Cfgb23cX?jMS5oD|b)#P?lxDp@kNf8sh50QYO87BhGJnkzHS?AqWnlid33-BM_<c>q1Wp23rWoQ&qDy<fLxNYtcLC6=%9V78z|{6E+bc}qC)K8UX~!Y725!_c>a&*-rRnfA{U*g8;#8;YT@ji8N~u$?Gx?eYw5#)4NDS9%0;ll1s27t>2gXDTzzCA+8J5CS5*+idp=6%k!8f$M?a&s@u%R}KgA`V}-+Sl!yCX`QJXWB_bpRWV&x)mh5QK_Ej=;Fjr5a}t7{W90cT@F7rVbIt@K4Y*3l=C5M<2PsXsH#<w(C>l*OHszY{jY`;JV$NAhqi9@x(F~oOXlY-KsI!U-t8gd&A~1g^UD(QtCn_VV=OC@CEV~h5$O9NI;wNEZuG)wVNm^6FA;U|BIKmjZM79y!Nl#16YSwJ-c8kE9`IRQt$#;4cpKy(g4<bdCE>J6fjskMvc&LRn=ZoOg&SVz2O0=B1}e8rcYrZ21}*s(Xs<m9#OXB)Cypa={2nLWak~%9GMS)Q3VMpjW+C0DJ<$rXOS5G63r)pOgf8u9;(qEW5;v;TNbkg>3psAk4NWb=l0%S4@K8MN8fYXk;@JT4&ZUx;{XQXm^Gu>!$t_sy&w&mQ#yqo4jY^->A0`0ATgY67$+oP1zZgyNcmOLK-Y4LwV$!JWkWNFrZ=6K;N<0ReVJEC^`@EMJcGF#)atvTU=Jqjiko+Ho3?E-M>h>Dve~LrATV{`lh-q;#0z+d8i#tdGz^hiAH^Dk;fd1(1DY5;+7B6;;ujg;z&=eBT{7899&4`B{yp4fuxcBccrBF1`_S!hHi`Iat@KwK&EgF}=6nEhV~KC$USU>bn;jMondc@-4St|May))apySgKSk7RTNUFko!-R3NN-u+Dz{<0;zqf59YCgX3M5BGYPK@z%Z<8x(Ja@4{q)-kQW!#ni1Z#f8g)LW;aj)@^>ewBb4aq~_m%5rrRSY65#VGnFa1OL(-3*U_=<UwzK%_7hknhaAJ{6at_*ORhZuu(ukr<Z+DS}6>H}(BPG`BDxC};RUE)WnptC%xV<&Z3Ox%g?D3K&cB_=Xe{7L?yMG8qt5+sY#Oq6Z6f9cCs^enA4P@DHL~CV<aQ2@lJ}5cIQ=CF1r4S}lpVFhCMcYmXu527krJl0u&|QK(}BJXS9Kg{>+S1g?Y{1%@^coSo+&14vnI>1EHMfY6VHQQOza?vptl+cp7I9PpM&4q#`x)!=1s@v~NdZ4b*4Lt=gfG2ZyZO2E_7jpgZ|-AkitMf-|wvbuOlz(E#w+sCz?YG`EpA`La&KD?%=NZ|BmYg@idBEIiEF+LLu6mkR}Dz(u-k%mTtI%kX5c&g;?5#}fJ%p1(!RciQluZ@K+3eJc)^^|{B1<H~-pbmTBvSRs3owp=9R+aKr)M&4yqx9Tc%)>4(6Txi0T5VKb17uh+KYp9Z+2cwk;H4tSMxns9!$O!CRVV5xTBaeiexe7y1jf>Zg*GLM-lalyuS5Gvd|JQ)28u&7P?l_bp}4f=RS9*TlLYY!*gp#;JC|*gbaaKOcnCdz&jY<i8sU!`9tp?J+~mY*xnv$2_5iQ<;2!);#^?d}QCI}hxSN#CBr&Y|=I3<$^2-NolE$z^!eUgjbQ!%4d=4$@%w_Q>qKsMKcbfyPZb~k}a~02(Wga|8j4}ra8*;lU%p3BGd%_Jv6D3G;QH>HY?G?s5ofvu!F#-6Z8c<YCyQDP=Kb=TF;w0r<o)y=n8MN1`PQ1gWY9!?Q+IXBifPK{zNhb*99&F!dyuWMrPD}-M%$Cbubah2<C2OhWJzIOLlEHN`@E7Z|{~3n)<q%kswnLl(mVzN1`uoaa0?kq8B#W=KeZfV7hXOP@woRa+z%IOVD5cjxtKgNqOs2aJ$rd5iMkc<nJT+P9cN>^)Um}2-#pke3OkH%c4XhaeE-SrLcKuS~lF5Kx?ibFB75GKsSxJ%_>#(auIri89tghqvfFdf>&DBrOCWI7E1CzIGa>T|EWCbq)Wm5pCE>c-<X>-OjP_`J3S*K($xgNqREeu?7yh4ab5~?;Pg28{UwW>#wo}@&nRF>xh1Pa$T<B_Hgdw&Bs$fFtLl^h!w(zN;4Tm_QRKDTFj8-E3X4x6R?`&(X$#3e_sc0h|;#13%tezZw?Lz#gP4XK)kQpx_F325-npUm0|M~C8p)y;;v`O=oz`aD=jFw-3LSM~OJS`4iONF3JhssOg2pDi>-ghGxJpQTU_fS19U6bwWg$TBVFO{=W7gUFm>M4KPVTj$thunxZhRC8e<2du46tnR;s62oe3Y`QxBp}!u>s&&$37CiEb#`evzyw?{a1Zi~hN|&&5|6GMu)ZDcuA#&t(!jb+s;on|w^!<p2fIH+yJ3`pidEtEo^7NF3RKzVh9s%PX+`bDF=JGnSx~1sr4ig!>P2nbL;{NgH-cl@;2}d`(k(1AbM$5C%=;(bhm|XWlY9m@%pu{;D!fBM!Ly;&vCTG1P;Q=UQdo?f-w1L~KW#GrFVCHVe1n@S@@q$W6^dT6*(0+-Aar(5X(8#fScbOE2a9zY4-q5~frZKHmjsZ(7Za<1pXF(w%_6>DFM7pxJp7oDZ0fbS~qcJ-`H69~rIjUegxRWAuP3~sp^Y_hFXtM>{eeDeU^*}U6wS?nXQQ(LkLo6@S$>&VLC*f!*iy22NeJc>+JA}4cj$cy=LTy@-w(!B^fjC|fg||j*TiX7$#Xgdq3q23;tv7J;?Q~O=YmY#gtZ57Jqe4#J<LpBVEVUOW72~pw64nI_RWNLX)0?WIkwzd%{F+g}`f1p-{lNTprL-()c*}DjA><W@st35(HJrle(v|~C`M}ckgGj(EmVe<qVh5Za@vzM!{TEW^Qt?>&(=9&#;!tQ~>TzKWimF{j{oRSkno!uw4&`p8D@Zvhuh)j7TJ(*;=_3e+wYFdlrc%{=wW2zUEsvCo7Sv;D(?<c9q>PXJY4E9wy*1&n(C?wN@hDCWS!HIp8wRV;Ax1wo-L&@aXG$70e`fM9F-HMC%;V^2V0)yXMkWfP6Ldy6{Va@ZL!)Mwwe7-vBa%+cf_T~Ff6%zu=&K0K<DVEDE)?|6{QxnyjjgNd?7|V*-#$!PINYxPnFo?di-{lkt&D|9gx7+<9zz0;k+IjLVR6Wp+nO>mg6N9RMK@#U=T=n`UPwrDyDE@E$zRzRMeUuk5}~&n&+S8>Y9V$;`uysLOU?S>MjMM-Y40r{(1UxFxP2k{GRKfyf(HH&Zz!PeX-%~&N|4OyoJN|u$b>#2L;hGo26k+n2_c-PW8S!GsnGf;-FJ~9VjlOq!D2)*gr=YGwGJ#tMbOaouop}jPe>Zv?u;SlQC%w=Zs)267A_C$)qZT&V(<ZPaKtO2RbUF^(b**|OO=3j-R9VSoT%Z3EtO!2hH@_H?M~LH#aCITF<D^AnV%!Qw<ahk$@>VE77y0R$gLs@3y#I(Si=PYU*F5Di%4@gu`e}>rIoEeI(8Htr#Dgyp?#}wwyV4fJ)z?H?T{^oH9B>sA%w8-Doq%u=d;m<$;)>*GZ(YE-&2>vrBroMHTQOs+67(UG4gt<r3&<?q+!cY2Dq*QI+kXG;t|^&{ZdXW4p`o}l5d!`gGMes5Y7vXX%UL?BvIkg47#Ci`TvDn@Hpv8!0r<*Pp8lmqetCFc!D$elu`darPe7a8$yZ(=a<p27Q|P!gtm|YwlIQ|?z&qF+$jWU?_57AL@|gb^7KYR4%&bJFeRkVAn{b9$G805nrJhM@wJl`IRoF2w4OT|DG_zvf~oU5;1y+>X`H)5L^Z{}eDU)lt{d#iP!Tsq(jhf%b6854l_FYwYTuzsSc|5652&gxgLo2{U*wy8W0FdN#{TfsQzaV&HV5#<n9yJ@HI_ef3QcP0L$-(r?hox<kbGbop0ff(af)PmZuEc4Qj&a#0)-&wR{+c-*kZceq07;|T=`kRL8wL@&dS4=3yF=DRp`wJN_H2akwAk@tc+=!icPMf8vCN^`cexF*o<~O2413_BOxsR??e57mf%(TaeIuIR7gCKXo2y4gK6!_J&AsQZ;>U{t#RV1h26HxzTe@Hr_|J0fp7m`Y4muM4(u&jmkPs4Zy~J~r&@^Iawy!YkB)nAo}bF31RKj>A}UAv4f%4=#LCWZEs$V{1C8a`iq?-SC7?sMWH?47haEq(+@z*Fv81K)Q87ysKONGW;fh?Vj8R(|q6Ih?P5%Cp=owUeL*=lQ-wri_I2fJABaI|g#zdBQC3ixI<X`PCj$A-SZUtW;015G{SNL0z;E$C3WfQaxl|0hozZAr><8@3wP~AQhW9&DE2e1QsW1j#g5?h8CW$XJ1fo`!)4B(_m86rbW;SQNXynk7?z7IMjkL@>N!5BUevp8iWWTXMBeYt_p{B+-NmVP^q;wrC*Y10#89-?V9+1a9U7r__~L`H8W1_|KPwJe7FyPuR*NE)(Wp`rI&s?H^aa2e@ipqDqPz}I`$!_xr8;6-`zW*&NB2LsKd{54_XuG--Tu&5n_CH83|KKWw}UB-F$4eJf5a`{2tR&}D8+~C&uvvBU~J6P&o;=cRM==8DAU`X<4M2nu695y{a(m9mQu(Ajy04|koNfA^RD{?wHtZ%H)7i8Rp0xuz!r8O&%cM74_3adzf=fF()m2LE4wB8zWIHY71=HwIr;#qWdA5^-Eq(k&BpsuPMnKuAA$htnYr8suuB^Gv{-HkAi=8<aI(6!U3$TL>6zaROWVKaZHRIwokzxiA`WoGbED3sL`TYA@5*mtH^Qh_G?qoot*-F_>Syw!9zd~N?PhvOxWDs2aE#-#2y(p=`MW@<@qt1K2urffI7=R=o4q_M@U7S!y8IhSodD3SLbG;ss9&jEA_+F;J@&TX`Nb4+VDjagaoRaR1_aYCoiVLQ{+1uu6w_-_Mcyc}Q?no^i!qy4yoW45S6O}SMRqm#3OPKRh__Cg6d9N+jnouZ`Q87gYWOB`6x7wvh5?DN644PnR1?DhpF`cALxw!~>MZRN6M$R=lYC%iCAteS~#+W<2xEtro+@piU0zUS3F@TX_p%NxYU-nQ$wDDqXp92zd7GY8h97ci&Tc!4s|o6kY5!lzW~sh}qHD5f?_r*le3r@b$AsPXi^f37DBqqtT9Gx3a>&?T1K5SVe!OHgl46G;F!&4Kh?49oP=S6#wHhc1LaKCl&8NgJxN0oMzhnNT(}3W6ZH-0U!*@Dnurg$1I1K|q6$_%8uP)IaNre}FHF|8xf0tL}wec5}khX}$D87H4@VZ{CeTM5B4no(y|EetB87^q*ZInF)+cjW}mwv1fd6X?y(k6#lf!{(dKL6|%;*6lls!7o+q<0&8b%i9^L=EM9h-9*4zxGt+ldnDUxg5@9O&wik_!J}LndNlPo7=gBiY^(2CXe*ijpC=!s+;X|XLai%5bvT3D~>q{5`nrN^iQJ_0^q0msb_QkPWmm1MFhP(J3nna$(Hr_*Q1deMLMd+Bg9t|Y4`Z~n94(gC&tJ_5lF*)x?OJ{jeIfaB!5EU6#8_l8t><*PIT}Ug)%@kScJcK2D+;Y_kPHAwl_7g@OHszF>Lp-syZM@IH%&~Jfao7}V^)ZypGT{h~p?wf#&CuP#)mS|V73#Qy)hbXk$|-#99zWxJ)c|V6j>w4PFI?^3IQg(Tuo#sI?l{Dp3eu@?g#61`{vpid09iT$+eUjo>g8>cQKE1uhOr+rEd>a8G5MI<*zjqLq_X9vfrN9#T7k~I5*txJ;2*<Me27WodY@`IicJqFd?E@L(O%OqE)xlmECz=|x+G!}BkCF;gXFlVX&44X%jq#-iKl5iBy3=?#|pu^fTiNz+e|D%!EtAl+`{Rwjk7Q-aUb_#8wByOp_SjFk0Fuuji#glurl=FD*sZVZxzUQb7*dMSJ9&%GDrw+teNx>Qe$)T0;ESD&R-uCf2>D#XPoN=>Nev~?h)1=PH&jHiE;ags5uy=EIT5PYPUflz_D2e<WCrtP53AxMqPr0doheyZ=w%>wD9#b^lQ=}(pkml%R#6;lGIAX@1bQ%5>t5ibT~Qjiq5wan-`Oe>a-Zm6@0OKvsxy#o+Da*Ze3g~<*hhb6tB{kglcWx#%4(k*)Q>a?@A;LVcB;l<Luvn{Q?8FLY4}Utr|B*RbUglW0T>rID3*i*ovh`p9#1scMs@goL=pQq<fk@HyDAj0FHGfZ3s)_sPoBG4g?~_cJx*y3(0wD4^@;!*aT><Y;&utVP1L47af(dT71xidvGO#x+tPT9ZSJaQbth9VQYQZ#NYi@Iyo|Hx#m)~?@*6M>AYB+lIDL|QfWQu;;&|3f8CB#QeO_N4w>>!rqx7%A<>`O?6~X>=*B1)9AM-}mL0R1+{}sN-$TQthKN_wjm5Uf(HW&VQhyOB$}=6ksF<~+Af#XetPbUDa)63MX+pYKKEn-M1{bJI$sET2hF20_^!jtQ%T5M4kpi?h)s<XUK~t{=l`ivUI7V`I2^v}94q}<T(fTg0K35ovjd^$`=Xs<@Oo>FgU^z6Rd;+hb436ZPftu!wQYS!+!yi7@ko|miN29^z+r`-_$4`B2Y$GuDECY2UKg18SJ}hxP(=R>ms9gMxnND!dmo6d^Zy2S`{v@5mz!$KHk_!YzH9a_TRWRHh1e;o&AVF9q!t;^qquV;0sf&|t;I7g!_$vL!hnGNXn05qu;likq+p^{&6A@)-izB2liH2)iB8IuW#<sPZZ2gEW1TE0KjX?9CCxr2x-*1@SpkkOFhs!jrFUB~30g5)F#xf+1Ih`P2m-Ri#X<2nk9I_;vjRTVs)UfJIbIho(Bb9+oIj%rjd!p(3e9<VI|5Ay%MJGy_SVt}hLKc)LjwSwqsqyF)1ciji19f(EHh_sJbKN0w^r4TarwMBGo7l>VFcPv(!4d8>G}P=AE#3~XNz$4-WoO(+$!4TdewETyu`jvNI2apanZhoYu?Xg#x@kCYctw=|MVe8t2rwTULQQ>YBlH3(M}!xWV(l1P34@msg^n+(p&wN9AM$C(OroLtkV5776yeiF%5ids6qMC}zU#1SOGJ1Ml8{nLp^^L!+gTZXVDzH?B6Zs8G})DDatZ#D#%fzDDf6Asp#hIl?bquxvc76lcur{ynyclGEV}a^NQg>$>x)OmU;PPIk=Oi3gCXgXq`8uumlbbpQ)n1oFN=C2CRHL!Deb>82O-RA!(!QX@IK`;UqI|3JHUDRy4%+YQ@%V@3V}6CH|xl;Muq(1bTGOiVKtX(@#><sfyaCkzES_803cJC;Ab-2>Z1;0)Ux=iexF`-CAcGPuE`p*_2(98Kg^MuX7m?O2aN807Yis}2!i`dUA)#`nZfjCea7I*9B2SfwRXzOwWX8L@bZPhhsF8xF4yi7Hv`%WoTR#L;v{JBOdn!{2NZC|16A<_85&j+6o{KUc}+2m1}U46tMre&A)X(s7HLdp+%uLMFhT*aLCP8mI-NK=fW2!u5Do?MZ6@Uond9DEY$N5DsO{0r0SCE}bHHH>W%gCN=0Jc*@*jg{bANF0DXVkU<2*nJ?8cCQcFK$mP%0!0AQZKSd$6JkBvj4)5sqy*euO)ORxz&2^j>YEpxGKZD7f`YCOI+A13pz4pqjWPjU-mhhjZqIoNbu-wQ{9f)e4p7Z+4o{eXIXX*3$?fT07jgTbyIK!Glip+KO_2(;T95I{Oll#(3n+Z;u0+^y@U2n^7C8J-HG?syC+2zPV$tP7Xp#*TH;i8b|x2ID7%*?6jPra5x~=>=AmK;x8afn`_~-<^M5P4q2vFmoIJxQHM@U-`H<}<3TBw%lcQl7YmJnhI4F=4Mfb#8pm?FY5ISVy)g`G7t`7*T?gVH3L?lZKtE;yKcGH}K74h$1k@vnI+S+~<o1bKUblP5$(jU!J1?Y?J!^a*nowsML#S*hI|ADGnoYmfM!r;DEF18R4kcW-yIXTlTs^-^X~i95xsO`+ZDoDAVjP4MMU+%@>FOfcAK)}t<+9IBbj6()xmz~bqX;#KGjM0_>T2SP#$>z|O+2V^f=ip3%c}B>sUZcOrxZ1550MGE%i42K)OvZ}mbdP0og4xePds&o+1(t*w7qA6!BKGl6^>Tee(`%Qu~|RUdk4GBN|NY(S#}&~t@LE~SDx9Nqh5v^2^M6g7l8%P+({F-&z^ZOUC~9e063Pd$7f%yB6+Y&X<{{8(-kRi<Oa0o3A~$mVZxt1NCnyc9@P;YRJ}?S)#1nw7Xwm|@Dk|RkWFD%mp_e9#~GkTS>*x}7D;uuM$x2wJO2h5gUn#h&GJo`yQh)C9__&qQCG4X>hZ47uSXhmj9p@~3;K{>p&ZX#8J+O3vrqt{$(hibY3$D_IU;p~#NLsVMA`9S+R~kR`g?Y^dC);quC$osEb>o}Xa@&Bck@3hwXc<`PR#6O0O%Yez&)?^qK!>fK^g#M2v%_`fgUJ6a$Y&FJRL{ID{>^b5k3n^d1)f2=8$1|+e|vvWRo*+xf?5*pJFeU9H58ysT{+!eLeJy!N(;Juf6DXTF_iom1oT*I3LmsXV*%oJHI699jqqC$)mVY5{>82l8p_Mv(P9Sb5{rmaJH2tM9p=r2<f1WA^7!w#OkjXfQMfwv;12tSG(U+jq-3PQxZ(ui;{IEYCf@aQ^gGt9A5>AouDyI@@_RNG|(l>+A!7ZZR7a6P-$$x!+=eCOi9l%*@rM_R~D^%dLy2yEn?uUqPDl{@-B3^s!VE2%OlN9`2-d>PM@`=?S`jYOZ-|IeYu)>tkqX_l`#3D=%GI}b!*sd$r)NVcPh3JN8Nx-3l|_~P(wf7{nOKd+=|K|#!K{A;|E~-IEAl1K6Nk@7%ySbNy$>2w3skt644gO1Cq`#0D^ts=<iye(H&QF56>{s3ICcG2gd=5uK_6gLV>eYgU!kD&e+wJ*>Ra3!G!MAs=9KlQ_DrXJK4`EZVBvb11tatq@+%3rJRpIq~d1K+{G6P+pR$(>ZfLkL_?vC1`v@SJ0AkE-n|fZH9S8m?m?pL{cmA`Dt^+kXK2_dKga^V#my_3U09@jX;fzWHrn`j0hr~fa=qP06pC?{;aj+^70``+vG`c$;f_5I_%9R5WUKHzTG9Wtr&c?wj81lZjn4n~pB8$u4p$P|9rt=>_*X^q6rg?xzG6KtDSNFLF(+3SZYo%qzm}ylYdV43kjK2d*dVz18gVTto{FjW4xH6#!s71|)+ETvMSZR4N!)+vX_x{EJ<Y~qXjc|>zC`(T<5-wg&(l3vDb4+LTQq`WD9pnB&urY3j#*zg10^$Ci#^n-9`blUgXh|y0M|}Zd7!Bfru_F@bq_GpDlo-J^FKb=b%A5}Rt_`0BxWr-N&6<9MUmP614uCOuXM+Ok)mVL%&U+*EL$}&iJRMB5|MU82Z*OzPI{|vax#gkQz72ei@t{4s3h5%Fk|Aa;imsz&|Rsv7OzE3QDL<NK8}Sdq}EGyi3^cPacxJV3`LK<ZIJt~P*&cdpM7|Wm>+Rq?Cs`iIztVCoq?E9Q6RqVzk{PAU!BF+4q7W3OX;qWS$AI29nN5@TPlZu@##8C`fai^E!|i_g{IZ9!!jUklnkV!?n(obFRgB0+vN!cEzs@T<LM}FiFJn9;z6P=787U+AEd?34nYI$G2(KvZ(BNPM_Ima>Lty}Q8SD}3Wb6+F<?D?ya-iAGO&48wO3RFzb6F7v>m&nba4>dA=xQ%{uVi~ne(AStyZ$EX>LchndfeG!iih@8VydHO5K@TvXQh7^d|N}cLQv7xdb98ZS0Fi<3l$m4sPPn;KiIPA4p@ZG1vfel%qj`Ck<|NeDwVDYhP|hSy~)ovbva+f}xA_tqRMwV^8piAw%l$)~WQb3hc`oMV^(YprpQ^?NUv-mxg?pmz`yzj?+8Z7f8TTth149oT+_}q6~E#9b4pV6%gyA<M-YrM|H<9{0?XFu_`9g`9X*rAUF;n?sF=!Bt`sC?5d@u%<6(Q$x#|OdZRTpO`MwE|FU+|QX`iV<-j$;^B(94@MiPqtxkpY5?&7Icvy_1+>J*_U3~Ut#Fb9>A)(G?65fG^BC=?mUbQayBnn0azT)-r+-e-i!LM_o@hzaalWZVNMPZ4?+jBYRhp>u)Y>iD`#d;RD_2e%oaq@d#&;vGBu@@w=`r{<|F#GjLUN;=237Mw}iJK~F_iy<j``;DQAKA=nAOvY?ln|OD12EJCsZC1<24#68xHT|Wr`=zR<FBTIi4UZUQ7I#byutlld>VLhj`mo}4<qeOWK@q7Eufx2!f?D!%PIi5ljuEP5;J;wsgUe(1##fL&7D{LnhTc?!@x!tdQECPm?M;U8lw$};4gJ*9?`=MJ^Rq8Q^IZGwthuNL9irNB;fD1r<beB50X|5ib{{v7(16Qu)>TA=!s4P;Owjflda3u(RID9ue<uvREsMy`yupX5a6y)*i|uI#gV158^o-wR(b~TpKC0SK`)EXKs7_3%-TcD)oHGx2_F!D*`3fwD9kCPUj0J=Avj4eZM-VKSK;+|R`Am+H9W82WLbsbQ9%F1Mh5Tl#HINFH*2FWqaZ`rzANdK92Id%GtiFjv=mb2oK45R#I0)f?gM-N$xX70(7rM4inA$BdK<`iNYA4$ka{Bxfy<wem?8b`$s$dbg=w@PqC!obxLIEdd=#xwOvCe;czE9=m~;Ue44{h7=K|NW70OhoCZ=6C7GSc2jk#)GWc&*22x0tFmW-X94wr@drIv4^!>?<eDYVk{71_FD+09LLXpFdyp0<wIIxCAhNZ{+RV#8L2kEilWu!@jF$6?=A#*||hN)Kh=s;2&y8U6@!CeBc<NfiJeO&dB_<HZAcZGeKzrd0z#IL(s~j3~ExfyOX32ZIk*A5?I-4kzv{SVjCEJdkwG=m+EFqb>iE5Sx7{=R`GYrZ;Q)AgDG4BeBnjG#_a$e!#HvhGTRQ0mo=^@rKID%zFA)P74xLT-z3-yP#11);{TSHuXtq38sMj{&?9nX3-URT7;2w=NnVIYXGN=gDk|@9Ng-Z)q~&78Ba%40*bs<Y8+r}DSqMZq?m7EWGy7kg<U*HA<o?OWpvIhcEs<zVqiY(JYY7k`oTR#g2%eH)djz-v9hqwh5GB}!Lm4rH;@&^`fNJliIsR30p*$@@Cq+NvNEG7vSyFX@vBa5*;t{G97RSOx6vu;(L8x!yNMu1=G%(|0n#sOG(3iy48PQaPa%3832-Y`KqvAVM(R=uL}EUx?)KD^;QVMwye1hO;Jgw6FQ71osfW1Q50K(w@eYL-jb_-`JC`$qjODtVV}iJXACvzj?&4EkNO?a_i_``^zkE&f@?tA))=o|mVED{V)7b3YlKHn$Mt3r@*LGd3`<Afbm)_A8kcA634`+!RO3HREuifLsn2(KLt08Ufm5of{)5BSSd+4DF10y$vFSyvLoT|lNIGIWj*)SFBj+xz16NK21ikBH&qWbC4Ix}SNvsM`01)*nIX;t*Nru{3%J7;*)UZJfgURzdq4qCk8xzsZdDBX6&uia6ZMeH8CXt-Xhaj?)bCTgpwtR=(E;jf{a#y)>>CE{IJ`}~{yLk)Z##{EWH<DoQE(gm;%FV-}?=?nPKYfvN1ZH9>cy%<(Wr2Gad#qO<fA|=!0`jy>+)_>lr^iL?8rUi^4JbDx>Nm!59wId_1AyHRfB!}rEQDTpoo1hu&Ra}EmL;aC&6&VFeYsm1*2ga~wWk<_-n;#$3dS&TFrs1l2$hOKmK~$y0$5*-tAj0Fu(t%akt(biCzsNT8i3{@YM^O4WsV;bHZ$Mvf)GLW9;%Lw70z4rY7tBu^xB$-U$+KhzB&HS}tPTe)1;Zup2?J@{wkZZ^yv?XvgjeFw&mJ6TSLf9_9h^u3R1}P_Nv{}#Y>8Vd9(y*qv+pLT+t~8@xW_)F9Q8GOd92L?2Q9JxZ-1x7$2F|f?}S-k^6|mJ@Og6Lbzt`kmVT^!1wj5aiz{py;xoql<kI9_Jzqxx|FBboWn-Wr?!(t+bjQAcWvo467hG?i4s-Pb=4@lEb9x?7IK*$51YK;lN9R!N0);$)Fi;~%6)a6)ghMKRL7ZGXMBX)ub?2~Rp{>zRW5Aafplj~UjEF~gDp${!)zWXl&wo{wX=Gun+yEUR%rg&o?ppj$9v@x6ifjjYNtIivNh#vqU24+T9pGdyF)Y18sL&t;<(Hx}>Im<mzIzFA?D|&u8R~ck=Y@`Rs$5?sk{AA{Y;c<6o3at?uDZlIK>gz0{$eUkcr|z}T>&spEMvGY!34I#|D8GBww5S!6DV}^Y%NiWN2fckwK4=`@bh(DhY8#rt;8Z)XZahk){WIBINUUUw~HOhx!aZeaV0{if`U{84w9&O1$?<Lo1hqGK527l7B9zrI<#j^Q@T#7=US=6*74YfTElkOXP=49C2rChBTyYfFLjTXtN;n42mu|l8l>k@`uXe{++$jBfBczAa=HLu?V4xS!&6-XEo!nGU|+LUBgmX*1&E|a)4FP;gM(|Cwq~~6(q!>L|D9gQIqAg%1^8x)bUNl*+SkDb<Mg@~%n>S7g~c$V=RoAu|9zC`XO9e8<b;as*Fhxy2%KRi<3HuZ^QKnzb<67S*Ol_xq?_frK#XeMO-rE$yn&SS#so>2k9)|-1}+j5?M(PRShWvGXlSwrL4g@J27=ly3#>ExYFLOYF4?^MG}DiTJ9i%ry-O$k%2`el*7Eoa2|A4;%lLYfjV#p1C<WXHcwk@_`K_ec8b}_8-Fk?>qymZGST_?1np79fY>(gI$^7$vt(5>UeVI$w(zA^(Ip1}r^r+QPoa4Wj7D_c(2%y9ipcM~vu}kc4*<PKn7wfqEGJsn>A-F&x^8t`$PdFS!89vgTfsH1{3R2EVsvIZR1sHEosVjIbn7yBB<nyo%Xr{Fy>SU~ADC+$4g-z7sXt0N0BI7w`>y25@w>PdTM=riticVtKhUG^21@IXe>VZ@CmalBx!^!|)Bez7as+0{MsP^cpf~l-yDF#%BdYQP;0Zdj2iz;1A)>uhX?hFj2mc|0<>anQP6#}xS3w<$lj0VuiG!M;Jc@Kt74jl*tEraLD6tS@@#xOE~%*>Y6=CH^faElV^XOdM+zlb!LmMO*zLmy0I32*sCq>U4EB-rG*TfWKCNNa>4F}*EfeRDJD3>VrsVibn7*(wa$={=22xZ+0vhSm|Y<v_0uExHmBpsa8Q1YTDv>jd+na(`7yc6kWmSvTY#@|P=SY3WR;0nWB_sc}}poxR<n%!_!mq}X5veY6Y;f-cz%ssP3JMPu-*udtRUnU0E@YS6yhadakfc$2rEYl_ftdshy`cLBmobK*LCyYcFn9&SN;?}H*(6c0uFj_r&~zSK+iO?vI5gs*81??~a6P!`9MA)A7fIuo404W08UvSJh4-*8uudkxeFIM!AgZWyEM@gby!X`M3%_m=^ZDiY`)2&l^!h(6U|`8*n88>k-}^5)=z#y&(29@{mg&L5MH({A-+;Krs1fHMe6hkF0;h0Qa_rH%C=8{a2|X+sBYEY1QigMeeGcH$)MPMV1r$w;50=!>sGSUPbTbun8k)I~i!Q>W)_l@yD+6ZrGOmG<8c;i4v8GN9b$3^GfSxpBadr&jJFKT*u*B0y4N1H4rZ5VE}I2=dFW(aWb!CD-b|eqEqrhQVlmNUPem&KP-yNg(JH>lWmN*8p)_Y70k;rj^4k`r9e@*<xYm@pnFkY;u=z4Z|>wB2qZ;Ct3(u(!8MhybXk6R2zv!)E;k-E1P=P*L>?BDEb~#PR+_O)Nu0w<^NRXWn)pnXA7hC>B4J*jKlBoB`tq(_Gb)OLn>%o<%*L=qo2Y-1szl&;0sU4f{dmgyz#$lz`WCth7WdZ++DCbWhZ62zBpXa)t1;tou(KMtPQrvibQh!STqRo*DG{N;5tS~mmFY&%sCAOc<k8$TR>wtpqx<X9NIkNP1fK`*<|z}A;J8*a(d#z4Lnmjr6X9$Xz3ixJT*@^nA4!&D5dVZSI-Yh+9qi#6xqN`b<n~%<Lh&~qix3KniNIndY>qlbPS3&-H|k-t87)B)R&~?j<#Y;*#7Z4v*5F(u22ab`Us&lmu=-L7K|GjbW`o8$+eXgnrJ27rd&}PeNL5@<<$6^>_UU@njX3d2tJfc8rtB9kCg{0A%N_E8Xq(vL%lc?vSeCt=#X>H=!$IJqZc@Hkl@SG;4X(TELO}?*;I*cE?`)cQ&odvq1GGaC1ITw6RfJeQ71Vt?3sEKv+dWvqGRxi@lh+AXdMq&qVlMz7@rh({k!5$+w7fEX7yczwhRi|6BA_O8+9Mqd27uy^Eo-m_?boqn3z@T#1DRlb(=0zi*vE)v3QZvH1F8*Q?+NyP2jG|Y+smgfE=$=M@jQn&f~7O=HowsZImuaU<#<>&$<M`mLZ>AO8PAgrnd}#3$$&S#vAMd*q})okn0RiV@f8L>oo(P^8=K$7gvE<g>u-CjjCgXE;L474cO)se_Fn#xq|*x&Q^gE?EBnl$AAj&k8nWW1WmHgVn6;(Csm+^nzo9u{nAYv&KguP8con5Ol|b+avF`3`y6P?8Hv-@Oq)kgL2QzNwZVL?Lac|F;#!;9YFtKw*G?tUj3{Zv)SP89W)_!4E&8F?Q3P7<PNFWN`2xvPkwoVh8J;yhciw=)g3Gt9p7)|+V(T)wr0Sj*2A<#he!1!B@V5#Qma<-De=hThyY{N*%y&=NB;YdFYL}jwjvVeH7$xPV{)k(g*%Xy*q+AXNJvp17o<@$31scS;jr@b9qV&^F(`Wn1hnQ(>91X#ItR=*t5EK|2JecQb1nmz9*f{uz*zZsSXE<XB(PW(M$u+PH#Wbpp{5>T`)@E+rBfcShgkz?xO&k$5uKyJxQW|oBT*bp6G4&!%kxsAGV69}DaD*jkb%-(;`Fe9%3#+)=n?q5lF)}B-f7wO#Q7f!0^9=^LoGc~t(2K=-*d|fKl}j&O!_XpuuAr*m(jw_3_7lwhGh|EE!ERm^GRBfqL;wc30OO&;T3)?-qEeA92{awLj>98eLYcJ@uIr}rfM^eEDe_);JY}#Q%5Ud&a}*n%r-Tf&HI5O`j4zlR;bn|sztn0sRrc}>#Ht9oMMAL;j@Z1yTF8nf`q}hsd@azd$T0tC1_J-oaiDi0s5`<-9+${7y5Twd*>i>@aC#Iwp!;d9+cV9N9F+I>z;GZ**n{gLFHY(Pc@)J=L=JP2@Ed4sgdKUV3k<eH=L~R6$;~jfU2x|ThbP;uIi_ED*>=eXe$-7Djq}}eme3BEv{uaIKjQ{Sz*i1GWYsfNn7ZF*l7|{9$nW@s^}Ct7{dDnYK~mb6-%fanTx=yoX0VA=j0mjT@wP+I(;%!a=I*c1Y7+xe#6de25)?nh%w(wFlmnY%FTvoz>CU2J@;tPbfDSojNox2AAAUbPs?mN+-9%U<sa{aPtBJy~^b0#XjWKUvhCEpy!YxXoIPZR0SNnhI9(M9`@(moj2z9!>wh*F96|4drPI_`q;R{z4`+2<a%!M&s5;w}f`O~a_lEIyuRv#F26l~G2ZvzydCIFDzQs*)6%r+{noD<PMvQ-QfQ-n`I&yhzQ_^_qK5Xj&|<dg~qIqUCZhpi$pHvBr%ZRtPi0V5b4C|5^B?vWGVc&8WBqSQ5?)C~((CRi|PuO0!B&mosIj;sW_E5Em4LEd#5^|AAp;4TEdV-eJLSpVg+qHdv9u&)32V3Kjt6m&SY7JT9ek~qxl*>fTi7(%cOIZq;$gJ9CbRIf4S#h&K7ni%G9xeB`35?dEI2hzAg6NdavHz;@47F8G8r2uhL^GA^`*%?$orgD8GwJoszl9U@-djRdQSkWG8gbbT-n~h(pmsn-mX_oFHTUjoE2^wrYF%8=?`y>|>T7R259s|kR&sq@1eHxe~wA?_#dhyQ-DHmRXc;Zxs{>P#zMRgdc6i;RT^b`N!-Q566&4`w*Vc4lI5K`~(aN#S+-9@>~Q6MgJR6SEjN(NAXVtb(GL(oC1n(NbDv92?A&s~qq4l|(2gOaP1!T{Rhxqe833{sl3NS^F<gdF538eLcXmyi@ayj?TTK~}6l<^?|TLuYc$7wyEJIz6cTDi&EIZ%#U+O`#&fT@%pIMPg@Ovmpp}ntsshdxP|3{6o0u85zxT887uOKuWgce}V!e49qkIGehBAUt&1EU~P`ARLOVhN3C5#%((PBlgH$C&2u2q(beJQOwiDI{*7+kZVimOhqX#4QVCS(UUi^t@D#hfFRkH`GA1msCh#MtaCHQH!YYDGgq-mq6fFDzm^b`h@FyS2sJZcMzL=abN%OSX7y}!?JKSj1IoflM(N7wmJ#K?Tr(|&i>Rm-XM$k-(s0{${(baG?F@$0WZg9#*LStaxurL1GPksRX8^kM0W+V{L_KopxWBl8;2=2Or@9y5TQ&LNkhzOrrsu|?!SL)5R1GEDm1P`~VJB&a5=X2~iDYJCxEUCw$k<z^*gbx0TOreCaBeR75|8&NWJL#nGz1Z^k{oB_cS^BfDoKU{|&nVmZX-lU5JYQGngxj=fyZPvwuw8V2+~3<TrJUPRJ`UN3a?1DmMJRo0I3d;Nzq@}i`s+(NZug*J9loLHVS<o9kF)>va}QFVu4~tiNMeFMhfd#ofArBvMhWA;=lo{N>ake0Zmpz^s30JYWNoBvq;153G!TuAPo`d+*Vad9L@y#r62=ow+pKj_Ukx!i*XjpI2lRQ4qnu3F%L}sjbeOop-j>N+&H8LmZ0s%r0r`ADAgWcK1{YO9D62*Z=W|Qa+_~)0m$%jsE`6}qq}HHhB4NxQoNgk4N!|{0Q6LcLqMFAi^>3+0^VO-Vu6EawO;yiy6LdYj^X5K%s(O-DYp}9pqSdyQ9UYXoWj0f7w9k88s%`Q(C)Flq?PH3S^!hQWCLoW>Gnvv2i9hz_+ACfem2qVt5HG{1yU|Z#!RI8FQ9q+GU^U{34Ka@(K!C71&3~h3p^yq<tqOvf@_W^GqLZw}?7_0WS#BpI19pV<E$Oh<uA7{+=q3_lF5!m6s3z5=G`;Pt)^4q6K5HpH-!<hs1lq3}Wmlr2y|KX{_c}EvzmE8KiLa{lwlHUe-Y1VL0s4^K0~B#kp5>S-5Les3G_g~$CD*0NXcIL}JkvGSp;}g1RLdf6`EAI8h5jS9*<$grWC=pI&7xY=kL~_oNz4_*)#K5uMzu<Ps!xoWOlD4*j8oTCv8<#@ZN<jcwwGPX<-!}fL~BLtD&FjK-mW)w(wIplqG2o?6HJHX>gC#-<&C2jBxFM!AXNy363VDLSQe;SPZgz;5=E-+CZ$#JCl(aV)vgYSYA$J?Psb(Xa;YIMp-XhRT$oFekI=OXx~|qLClS(`yJ~RS*DI$`oBKdS?cxYY9;lVoM$V`-)pfbv%+;xkJr*^Oh>)h2Rij!5SFdIP!k}~MLjrE0Ul317Yumv^Zli)K1KA3)tbsrqQuTa%aF#jamO}GuUDg<_S<0}vDF&C&<-#};*{&05l4?u3ZK?*JtG0F6z_IJa!J2QhaUp8$^|RT}E%6EC$z)^hC!uiyk|f>ENjO+fd-}xvT{U6VeC*#zN%P1O?`qe5I;XlpNGGu}2@}c*jrcVSkK2A9U3(>Ak63Li`LSebl{Cqou_Hf*6Nj<g#4|Rdb6M$?G(|^E32a%l)?l>x8&2p{6gA*^vlfZnP`;`HvpWIY?Yj{^mEQ6@KHT{H{l{ivck=tMq@TzESh@t(G9qvPZSAKK{6Epvgmy#w*$)DQulK*J4}-IXB=l|g`rqYJD%Y!p?{7KQ4Hc0D5r*hO)FFx@4w3D*AAO;BXf{$*q?(Ly>CTt$n%Qf~Fe|$?gESwT)(o@R#b7cd4CZ2uF=G}M!$xouDrms5L38Zm*$S!#3l|_vJd_U~R8Uk*OhAy>4-`+%*Rdv4;DNAe5@YJGCCt-%qHz!QY$v(f*xIxhvZpvnlmv61gU?k0p_@qBHa0&>caXaKM>kQgVSVQj(zy)BfL*;PQ4t&Ns2FFYAQGF9B3iW}MU+Ld(UZF2Fc@6a$p)0_MrDy!L(~u<Y9&#X(I$U-PEJ=t)C!C#BqDUBq)x?z4u-s_wI`k^lRJq?lT}SnvhT^4(%#h;3UOR3#rnX2Ow+}7m6Rxq*cAqBK2ddQ8QiK%O5;?UI#pvg6%L!4;q7W)o(7kpfb3iblR>G(NXu{S=XBed-t>;LqWbZ`ZHQ{-!$mGGWXQ<KV3w&P=rSxZvhCr~Vb6~5+S9kw?RWTtKYQbY)ERUQ=+kr5e~>JS^YL@E^=KJbA$8Mx)KUM?k&PO$sTBW96XzIQfapkSr+V1XVz|^MJ9Nqlg`z+C_N8?6&BwB7Wcu7w_kOV<byLFV;&a}QBXo4~`}PRsy9e~A&T-T*KD!&@h&9o3_GZaEpCNpwQNG;%my^!!=}RG%{QlE||I?i^J{e;-rLa&zNJ4)Kq4(TKWyi=6a+Lo2B#iw0PfB2*aFCI4;Q?Rl5rXj;R#3VceH<lXaW2BR*mU*b17?3#5%(|B)Z=XTmozfX@YOmCAZ$cKC}b&B(%Dw&Fu3Tr;2<Mo7ej^N5(*SF6DBqs7OJ&^sMM-qsSp7K#Dh!)^Z=wrw1^B_OQkH5u5~j~gY49NiCInz=V~BO@PIlAO)+S|0HaOmG#6b>IJccj>M?>mH&Knz`}w8v{CPhJCx`r1_tQbR@AaH-EAI&I<!9KbP<~T(8uD}eXz2*wH}oE(9%1O=tA0WV-=of5zlx!RI!?EdNaQVS!i5LpjPco-U*wKlZ_ki?`aIT#(7m7D{?0qp5bl$6M%j>lY}x)CPPzS@HpA!PbWAE2I-SpP;foyGKYH|c%KdQ0Nc+9m9H;c|G<Dv8ljrv1=f{y{j1to6{}I0TceJ>}cNy(Z|GDd63%BWW4tXv=mLC#o_P(Iqy9&7@*ywe67fL!2L=iSbQAGv`4ik|Dk%oy`o6fx9u2DcEdU(L(y)_VM6S2*OCW1|UtP-YEgOftTCX!*Ixg#)XlnIKjpi`ovdBR`9Uxm+?ZsM6LOu(9jmV9{Ju^MQx)pcPs=wywqvuIOW<WZ3>7r}X0y4U|*wbhTsa4@(4!6@n+UlpBd9hTw$M~$b9B%ThVIiQ0?^dNcwd%yr9-~<$~kqvlXP!foItOm>tXM>L(U9;3`!LX@kcRF*5EQArOfel0&0Nyibjpx*=7Aq;DYS4hWH7JIF`q8l63Q^n87ah?VpWB$6SxejoYZ+R_W7ldL6S(361q>4(0?;(*X!tQW289YLR8S!zVj~$QfKZ#N8j=Sip}AnzsYHD)$>&3PF3(jb9X=AZ!LbqXSxG{A=ncYtk0ovPpD$|o-kH6%ee|vL3euxSX?t)RdL>mr`RS8D+nrl{N@HtscC4PIi33ZQ9w%+46*mc`1n0+=wPh_n8M`@Vi~y0;b?2y+1Ef~QI#MLctDI^Rh%_66i`{)ayK%IQi2o>~#(XRaZK6dAV1Txv-4B+D1q7gR1j}ANP@>Ifs493=IIa%Nc2qP(+o4g3AgXvQC;}n)$YdY{8#oyYN3-<Ed^{j4@&yB8X<Rbbgb5QYsBk`1J}Q@m;X`v=fXP%kB)C`?IGG9*P|!g_v+N2s)~91p@7HWR1ra_RBt!tA!^4Ba;lWsz=JSEk@X<g3OGP7rg$<Sq^VTJUp=dNLWN0)vG+qZMg6quLQQ<(2k4A^m4F)_GPlm#0xBmnWb73gJ_pkxOgN%d)%2*!l0P%1#o61#Lm<b9U%*EnVm~e4E8t=nLrs87pz+^TSCR9kbGFJr*7a&9w6&@-ap!m2cTRNBw%BO<^vMv`~IzToVN{5xXR4iB*=dvuAsR!ng+0fv8I4l$@8_NYzW;Pf?4$Gr*!F+Hm8;gz#5GKO|LxBL=xOQ1lj>Q2lpuG3oQUP(Us9ZLY$VDLVz&hvvQ&2>$!$d?uAw}%oBVr*PX2r2{9|PU5*%|O}m!-&G#pn)P-46#KJa;+dI|A-=`^DwP7{+7#zLEd9@wM#vBD^1v-3`LY(L2SdW)`A^Tpx-%N(O@(vojTc`{2$4$SI$Df6Ld){8qyCrm^3~Z}%7JtSHCc|M*X0q3A}cJ8IgUr|hNCH{vTN1?ERQ#<<g2lXyM9(q@E(u1lwskB357CzfqWJxiVDJ5@haG+Jb`W4{-ta~T?p=<}tQ^|Lh>h%CT>_gucu_I~ie`EQ|wlff9H+^uNYPTjvl0<vLb0`rXW`O9oH)O#=T{nUK&<p6oI`x^pp(hi|(H7vr&64J+yr+n@=;e&5JcS#v`&+UcXs;<;U<z#Rn_^~)_1QH=0MXiBAbwXpei*7Svld7Rst<vm<qsefjOy)5bE$@1CT<tB~=bo(M)Oi0{U?KO~NU*&^)J?WQC$~u(X_3}a1jOK0!xEBV(R?^2m?k)2jUPe^g;6No-VD;`K0f&R+mqD&KbCP<j>v<)e?518!>~vs;&ygTz3N12T|?9mi&;6nbIB9iJxTq%i{4TNv58L>y;*Cb_C@GZY-;^E2?*4hn$b-@tt*g6auQd?ZU92#?oC?gst5Ci(ehaa)1-@9Tio9L!1$}E{ff0XTY}BnB()ZyVrq0<NxQXb@7;Egl5wiatG15Ai5?}b`Y^btEI^<2IG&tKXDfE6w(Xo>_WPuNeQffzoy@Kay66r@_mj6>yV>?5?H1v_xlwwwW<zj3ep1e6hEgt!?;VG=Z5Jn+?r=6mGRW*x<H7b{#z-G91y8W7D(gXVyF(}Yb@yZUegL7v2A9KGP6gWP;erby%qFr8#D}O!vE8GsM$;T_j4q3UQXgd-yNEiqqt;p3olb+^VOw`=l_>Vnm2zRcLai-?8h=tg4%;N9e8@z$VUQ?TR2ha^cQNdRrg1o-Ws%yf%IZRIO`2>fug1o52@k!UlS*xSIJNezNv*PA4N_`ups1zoA?2=7>(&9rwwU;Fd{dJ)OJ~L+Q7egK;d4x)7G%PawpNmfsuob5z$iBwnW<Jw%1jU>ZP3726xdzWs(R|gvn=Dn_!^uv3r~dMNR^@NHmOJ?&t|Tr>SQ@vB~eNfWvx{`$KgaG&T%vvS0|3*a5%1APMV}@@>L@7J~&yvk<4~ev#J`Fq>&_>Sm}=nl6fjoOq$q+h-$G=+R!X^(ji3Rtt6%lhGQ>js;-c|+J_Rcs?ah>xvPtD%&2yyHpJZKS4rAPQ$w1FOROR>NckdpXk^Gt62+iIWu&9HPEtp}j;%3OnYyfL?AB&sjpHuc!P;Un7|ipV&e!t!DU3WP^_Cwgg^<3_pH0`pj52z+!x!g#uqlnr9=j(ZNBA${ys>aJkl!PUi3sI`rg+~^;@{8LaN_wXV1)5Oc!{T<2;9m_2_Lu1Y^9M|O1f~H>NcCHp-i*t<-)m-%!R~W#wexBrqes5vXB8d-~d*q|0w+FTF$9Kf<uPrH_kU@d>ADM_C1X*{Y{q9x$J(AdW_DvW4naW@$;%-bH3kb9dyKbgl#B<wa{yJ8L}s+6xjGR69E7K0Fyuf7$7DS3B=)OIGkotnCS=PVaSsU5JmJ@DI!lH9b_R#7$`6>00aR92mrqEDjzn?xUS-FbNkms_Bva*Nn1qf76QkBiO0mBqda<1hv63L$dLc;H1$cU)4yP50)tge+!N4IJIQwIxf!9qKnB>rS}P|KMCPe6CEMXBU*xsm=OFW}78u#@ep1kpya~7))imXU8C+R5Ve(n_k}KpMsl!;eT7+;&e@$snK$sZ8;P00kZW#SQRhIt=P=Lf-N9~I-E-WawnU&X<hC1~Qq)Q|p#mk!)0R)g-mvN23mXLKmvL*DPO}|%%sjeZi60tdIGH?<yf+iYABSC>RYq4v}-Y^6^&X|8|8iKG(G}iz*c3+#jx*$hC5c3-)RC{u8KHoUsAAZQ$sVoSMww*G}?zZjWkHZ|s2=ssAC=8$vOi4&ymyckp3v)rP!I_6{6_u_tH{?u$cg;5Q{4EFqP5tMH{N^isP)X9pusW4SJN}CJZRzJR*zjy<`9%`kjNZpV*WxcVj}*~(0@D}RYwQy&gpV~YVIocG&{86(^y5|tC}>;6f6o!fbReM~G19I*3B8QoA{F|FY3S~#>3Ic$KKMKFU!#4Rfe&MGAwqlnam-S+>HGv+|3~P{6Mf^zJa>g+b#x)^ui`QEhq-}qRe28R@L}!yPC&qvqMY0+I{5;d&h_f#wQOrs{>68592c))+6KcGaobeM>$PFR>#itaH1G}%x*G<(1d|@=y_3+_I!L0<=C}kYi29`0bf6|BwcE2R{5ouBN1zu})>l|4CBcaswce^>(``#h_1^&zz;e!ikN%2fy%*r@857h5QGjB_?b@R>G}>MJ;k5hF+ThF`0e!KZpQBLoxQ)I~k~3^(I;@}}M#!YNt=#il#Q4{^GhdX+of{#U+z~jm#s`mVUufLIkKY05uiB-UwiI?fxs8`kZm**1YC;IXv*p&<S)<+Tr@wCvpi2&C7TY2GU&}9G?nn;f1gx{zU3*2|@tR8;k?vn&R^C{^7&wOd`EXa!UNAHoXV-TLP!c-5zT^4%EyYZpX8MA4YE<32ToCf0*0&e}9#QoC7Nh6)TP)qk>$5l$-v+7S%QgTPBW=tW-B()F({|F+ZMT-sH+@F4oEe<?m~uK6GcBi<j<VyP$f%Rl1}K|#Mc;Y5<>WiI@t?eszzMN?46f%s)fo2BaX!iU6*OqV`6l6fj|_2D%|oW-#TgXx6kjt2bwk{MQEKxhD3CRZM-~<Aa$FQ$nf40foMx<HJfpL7nb`DGOalyjfn&#JCi43oNWLWeFqlLoAri8=l)7E58k$oJ9f1bf0O1iFYrb_h#yJh5OW0DoD5e5IOv}&|+iI+NO(Q4qIDomsTKnuU&V){>qZ#(0<sfwcp+!{uA4ccSUe>-vFNXaW8#g?1$5ltQ+;ikfzR%9h@TBtV(Um#~BXd-F;66Wlv0XykRyUh?ixGs4=c2#13OHF0V;cpX$+88fH_KL3t(dP*F6Z-BTcU6J(a?l|ko--}W%Buyzfjd*VeOK{9HUD>0iJ*1Ing-rkls9KJS4tQQyx}gw4I-tAr@26BMuH)Cxygc_|cS@gwhkvY|Wo32L0UuWqod^UOu;V3*v>ytcBI!xnLO|`4?7{*%M67gdO12qnYE}7a;d%ApHUJq#cp(oROE>PbEX@)ue$(HYD3kqHr7%PnsE%KuP(|5>vAdTJ)sId+WfQi_%oW<Y8gsCxnI*4Ii1`bg0oxq$vZi6Yb$OHD&8rSlTUs+Xd4;Xb)>dQh#VjDv*=vgYR}eKTLFo#0VHDXaf>Y8-3N>ihdMm{4%b5SzR3xHoo!ME{lbrF)@Y&?b5h$p`+#`&ZyzC;rY6w6(BDTX{HD2Yz{~vA4G}UY_f8JUcv5&L2x&mh+}{OxPu}IZ?m=~EYmtIm12!W!X$(sXuGf~O6vG)2*29@)mD@MY{>7g?|6BVyMOk#JgP8L5#Zv%hhFpGT^n$WWRp)inf8*S)G7iYrkr_FrMPdkP?hSlAsAMro)=)10v3=na?QvYn{&HLO(ZBVdhR2KrOrs#V^S+`BU7pV?45z3rv6#8m3q2cDHuU@j<i}otk3u2Ek__lI~YHDbCm>!4n-13o7s|@w_Rf)w0Y~cjkXXb@N#{1RX77hOhkAy%KVASQ|ofGcV`Fvk=2VlU)ssU7e%>Ym8Q=D`>WQY_M$l1$J3?B^?|gl=>CU~PGg5Ejm`j$GSpVTg;$AjAL8}<JEs>u^*DNVtQaU<8{Wa*<Tw0liR=CX>q0oPi{cHglc{k^z&}1tHR%O}m;>Q)R`7GpF<)^qgZ)t)1IuMB>UcPn;8(CU0x|*qDUE1!7JD{4Hn9?h-!&$##8MSXtCKd*2NB(F)Tm$PfmLMl_5W3Sw2$@?fd%1xLvT%(ROxXPiZ<?}Ep-$mZALZ>fKM+ZDWWrty!1f8%*YPeh^8SXu2+VwEGaq}6xaelNqji4?Qy)H=QuR7syL2#B-2Xg-BtyGrHO3x;hAC<ka)%d!~_3V#8~+g>#rC%;sd$}f5}Cp0nc@HA@Qi6)+~*lo`aeqVHB|;+`f&d)(gL%G^g#(85<ny=r4HmuO=+xuvpZ`SZ-tm+f`lzMtzTY+ET0wL&+237#iyDtXdcH0xmP=j>SsSamd85^qa0!CAtCt4<&>uZp8chy@k(DQZ?5PeC%VM93<KQ{_?>5a9`4kBz!--Yp~zSkkMbis8X@D_a}*oOF?jgK#QGBgmcU9%jQ+)FT`A16>yU#oG%o1zc1ELza8^WTvk%zO}b}DEf5<P;!w}<s(W1asYgpuKcOOEz;CI1ZWpKh&Sn_T3Nee9Xfps3v;G>+DzA5E@`Cl2eq@*;dz@AETaJ1wYzDlPgi`Y~Iy`9dP)wj_9_j$D5f8T6Pz#pB&M<2XY}Te?42enSZTP-eejWHEb_dMTDC!+FsT1xDBE!j4eI!2h{kaOC{qa;d*PHOB;{Xr({Y#74`4TA*My;|glCa<>osBu$@-dx-FECx91lU8vzl_}!#r<uHbJ(Lbw!1+uNM$yA3ykUyLLTk5*#gnsAXjB+iRHA$b+`1~36hS4gUpz3X&Am4sILeNP%x_dGwNJMT=oWKg*yiH^9aT|iJfmN07*_Mg(vO8mZpk<_FBmxW4bMOh-j#QmEy__h$N_|(@BPqs?48BXuJvnwbu8Cq!*ewvQKUpli`G+UgaF>N07Xbx1nlyA$b1i;KFwyd2yMtRxUx1T1}&2xpG)R`JmITd{-j)nysT2t$CI25`0CoctnN8VYb*0ACV6T9pv-j7ope3GJMC!I4Z*nhf|c>8rGJ9ObH6W7iz82-3w1Z8Ic{+bQHO@wC-$w?vH1CpYZFLdXiWJjVX1eO%<KI6kpSKGd#0QzPS=CYQjOdd<hKOel%f72yEpO!(NEZ_%rc1Tk0?#l%<H|X>-K(snp6v3YTK_>^i~x)Ve;x!|;v0aY6zpu3k1N;h4aFMu66z9~qfGOS%K1`~eS113)Uq_2~rnY}~`{i4Y>(0xmvF2~f7%T@Hs<bGIHHNS{R>QUdEjf6<9>rJwKNRhtzg*DL-{g8%KcS}+S_7~b<LT4l3rgl$S`OPccWj|}=AJBau)Si$EL_{j6Lz8+9KJs2N+TA=zKFOV%mk^IUO)4n~`O0p2`9SI2)t-yMtyt}DfTZQGw#Iqhwk%HcD)VLK?{pdAjL^b>=qC|IlB8Sr6R<BYMvSbDU;p~YZ;Xq|3{k+tf_6`vaF)R=|6(~J7yJywzxL7Yx@}!f+ddda~*eb-!P+<0Wm;8OdivtnGe%#}m2|k{a^9j8-BBSXw&gnC!9#><qMa;MTI4%XSrU(eG;Z8w<6l39~sV7RV30>`6ojtoDe+I02+S>jY*LwiMI)w5q^si-2?oKe;I0%py75OX-!o%@JBl&ZNP4xle((m2H)xO;=giPaVY)widyGnR=vB{_X!X%`BJBDd5J}IiN8t6Gp5G>ku2)|B92owbLKFKw%$oAcA=OKh2Tf5BB<TEC)=_5<77>qNe&vgbuxjZ?!Kz<hGuP|_7+(A$-I;W_y=-^%&9{Zs|=Wb+b6yLenTP%`)-o7C*J|D<(reB#J1{rx&6m&uPCTH8CMh>a7n_Lt4YG0DFmlPp*7dcVF+R*IesWFOA8m_v0QT(%!H9mRs@`;^O?eg($2W;V!s_<X(HX<O-!t6pHY~>Rl0xrMgj;2wCLsEG!P{jh|${dDi#HL5y^j{CGTcoW+#T0ecBs2A6kAt}z%;Xo>Zm)ot{OS*viD;#mX_;$6qus%fn9uK%X#ND&;F+={G1f7*di^JwL-JG_XmrK>RLLVNN-TUofdmK$d?Q?6a^GT4**<b-NP7~Y(aFwqK<MS~(mex9p(iaQ$Q!g{D)Hc$rYf*&!roJI09mfCV9=d%H36Ak{~fyc=v-%YAHwUiy%Q4*te^}y?~Z9>(3ytw&NPK|*(=(kt1+0O=@OGB(g=SQ-@=cDGTZ)T765>`C4rzWfSJHi*RpsW&n@OE>=f@pCP3gFe>p3qrDI3)8Rd6Pr8xSx;y5hDA$)Sido9Tb5BxR%r%vCVd%srU%;OdM@nO{;e8^wqfB$VQKRwK?afxMpzU-Dhf~#$doLgF-*bd1;s~*ibtx}o6Ql4A(zQVDLtVZWXD>&~9Wn0-&FhzMao5>VxK?23j^AyaB(?innZYcSCKK*z^xVoOkCM?GUPbO?qZe;XZEy-R^h_mTMHwhtjz&yzMV_C>b?neJcXg{IU2380XTU?+1F*w4KmZ`<g)Hpi8Gmu0PtcwTMKNPF3&|SaJ=?z)sZ%9aiDLFp9rmnqgs{^Qs8t>1v5AmK>G8ck^DdVKKbo|2^w8zS|Ure|VR&LEYd|vk2Zy*5BU(M)o*}yqqnbe9R?Tp5QmhD;MKVLq~@xt@~Q%##d956;leF`^0X+{HQfgloDxdNjpDbr5C`ehL6O9tM{o|ZVj?ASMsYS6v=mvOdYrD~^(?0k*!-`1e7WVK1^@k?<8yxFs4*N}H!F6ZUM4AA1JFPHhpnZ6YW-}R9*4hWQwi*umsWO&yS`i1W2mM_qeS})VpZcPuESon<ubL=H}WedJ=@X1b-+p0PzKB$T6IDQtXb!GQ*SQn2b?1}9MeYNOOVe6%=(6e};8d5BQfCz9gUmyv`gu`ns=(g_|_reLKtcvtpw|Lo!3@rA~)3TW<mss=_=AH(G*lq!N3tC<f;8NtX3X^_?wtIZM8UO`8zQ7}#;{lipHuon83ycunwt=?C%;o=s1R6yM{S<hU0(#5(Xu~)qEj|x(*0)>6Aa_V>i8;AW^^lmHd@vH}Mpipi>Ercruu6WeT-{)EjtJKh1eDH|TQF1dss&#V^t6D(T)AX_u6*z3{!DNK-bm4T3tWURwU3VZC0<tA@XbjoyAiRZ7pFRz(h`5@2|Zo(Ao6W>HxZH%4AP;%i!H6MK@a%S+YFfNf4%h(U%zdU(Rc{F=SZX%D}im;Vc<KOO`(oRls65Mhgncx2j~d$ZlPGNL!rHQ`hcjvMy|AX%TRmw$Z<7rmW3+)ldPQsm(_1*r_(Ak%;t96=f&IOhC9<-hMleZ$04^6B9!_wm-fbbEQT(vcc3EWPv{3!XfH$%wA6rLuCzDouMjR#X?K;$qt`4NkEh}lQPn75UAa9{t69A+=hza6dM~XaqERi?>PrC-e>Se3_M?@#0R^cNuOYJ5H2(eQk<I#E*dAU3%%;Z`R)>t26y4}ZJ^hSeTIM>I*8&fP4~-%>yf5=6D=6i7Wxr3*;TCb0Tw*6qoEC^On@M!Bl4qf}KYDwEelA!1Ao9DOZ;@zKrvf|aVDr@A_v7%SL|dunh>6G?d0ByaP{f%^%R>`617=5I+FMPZ_RB^2IB@cy7F03ap67hc1Ao0SS#Fo(k$6oETK;*C^O@^Xb?5~db6wpsqB0?pd`2@t()s+UTG$b7(wk;Od5Q8T>=@WOh3FQ@rs}oYbP2N9Xqmo9<%=3Me^_l6>eSK(rdga#&-`j0jw>v{HVt31unk+o)Wqd#jhNu0Y{*J}*;R=9t-6R}deXJ`{f2xx@-6~t^e9jD%My}*Z_J}l++fMjCf-1zZ%f0KJ0QQJGAopTljfHlC_*9u?8Q>nAW0^hC@FxcD0XZ--GwpMSnVN=hn&W}eN19iwO%ASS3;PlS}6DkgmF6Qu0EUej*ga(@0b{^T;^G=`W5gMDrIubi4UFNHMGLl)PoB!dR&BI*I^n@wiq@DX(;hyi&x`t5Q!=H@f79gM;l^g^9&5tHXE^A;Z8iS+OvdktrSVF&_!0M^Ppd*&!(!a9<ssk*CoN`UXomP>ZH7{Ev@D%SB4VYjgw0cJ<4blc>)wJqvKlf_DHzc;0qM!m}DYD4F`$@)0p?wyM1sCJ3Q_xP#F7Wi+m!{vs-WCUw-#l+8p$B?>(36<<2vaGXGcf%h#S<u}0JfTKeheFOdNI>2BFkV^+Y@mP)_dN!%B{K0;er<Gb=5N_hUGQnn$kidw<9tXu!3H1GZ93ZI2iElgTRi|)w4tT3c%wIdIYf-0^CV5nfUN@lzB8o~WpDU<Jttt381Hov@#v1=)*@q?M?{%~NaU30A-s{R@L`Fr^SlinB;+!kVQPNeH5d+6_X@P%g0A{zs1|3>3SmV2~#h5Rg`nQV<N^$=eNygjQnyVFGpfR7hYw(IAsW=@qAF?6QeTw*Sj<@kb;XDKZaG5q2jy32u_ld5X@q0L9es(^#+Lm2kZRl2cjoe(gNNqKhpSw{4;g_h&>L;R+Ox~DZ<C|+EM;=SYixVhBYt?8`b+x9<zq0Vo-z^%{V2;922Xu!=I!YKH(XPODu&RhZjGlCG!g3GnbXzG_3bjU9<V;kS5o1ZP2e#o=ENETP&M->Oj7N~TjX3<A3ufR<ndyy}=dQXlOZg0+A{gL+5!cs7}+m2_|23)<YIY6pf1%o%Ow<ev4+tCKP^elvT=TxsfpS=k(F|+!Bq{Cep6FfTf!W1btB3BP#L!90L5LzB)BiXOWsSvPj|3#l`q@{pUM%-9leM6Z7!6iL>2Sgfd60#fkJ`=XZ>X8nF<iwG^DFqysfvMz+RXuRfZ<icyt^>-$K`ojDMCz9Goe|Gdc4s%us|%sBr5TlVd?#Uhuch&yMB)K)6$zf38iYp_JRO4^*c-4!uMGo;Z&QojrsT<t2ksx+6rx!_cP%h-X2Pb3T%7|`g2?Xon`<SYNBOAMd*X7GOq%{ZeXt%@A3A8acVPH&)EfQxMlpVoiXo3)I!OTtEKhK{JiIs!lL&a1{W|tb%_~K|>GqfF(_mhCd4V9PN@csq2zTIM68`jG0;BUbE#{9Ak+9Yj%%VgNbK%cE`mQ7TMyKIt%OS$44SG#oES!iQe+DKQ2E^nmZSLbi(o?xGfKGCN{N4!QY6=ytQ}-6Cq$t0lvVtxKacVtCUI5NY=v@bBybD))JYcd+`4C+aP-C5FwDD0yJ=@skHkl8ax{?7o>Kx}*-=rzbzVA(OvzaTi$Dj&S!fZq%di3)&fQdN4f|qZoSctmCyaE&8PveLVMyw8ls>z{BIGlR`>)CLyI7<V4jv+PE6|Ky;O<YH8M;e3SB~>(Dkn{p+5tHUWt0V-A50peYvzI}nq-sf>k=yH743wDkO*0B9!9%Qz1O`}}_;DbSoW{que%m+R<P8LNX(w?Th(AIMz~pOdR%9ykNn#9MHz+^sKFz4Zh7ql3Am9=IChvD+V7%ehVb&I`jwM;dnDPLMJrHB_6Q+-JbBymZmn&#1_}_*okFl8+e%8coP>kyyy``gToFvoM$f^F*+YbGkrd5u2{YGjtmCCtPHX|?t;mH}WySR8t@K#fikwd0m({ZjzMSTDppI%9Zr@7T<kRibHIlFF5c7|e0XxAju7;s<}MhYg^HVmh$P~+-%PW9Hf*u5}?zg7ZGS_-FR6)+lq&VmpcC^Oqe2xjNRs)8hLq~-1lc$X|?SQcAq-DJ8<2N$w{c48XM_=HB5sj)zQ`}Yub$o*1nGNegRTZ>iHPe$Jfz0`iRWlTp_9)D9MXz?2-7eJv&M?aqMbh~m*K8<&n_AnP)!K`h}kxCQpoI{x7cFtP(vnAq2?w_Q!+6bKu(8b(sq(~vP{yNKT51rbl6)@R+S!kx66dG;J7zDW=kGCZc#YJFmcfBIQ>BC@MA>UO{we$!-1=Hx1q4abu=?M;z<qfThmyKNFfMpy938dn98ktf=%&90|_Ibzk^Ujwb6}0X5b&RlFFZ@zLhXBd;sCd_RQ?VeGMa4OkaO0G02_MMZH|P;xoLv2{Cp2qorEwsaF@zAPD1wD9w+dRDZbiW8zn?}VSm6<-WIAO^4Kq9vPi1@wVJm5Wa^G+=jk-ckOqhV5Q;(FIY)&e;?V4Z@aN#*yuQXLMCJbgsK2H>*6^9ySwPy(7sTt*oFV_2#f!+<YtqAt0Eqqu)K4KC4k&^VbFz@Srg*l}mZO2_{l8$-=$6r~-et;uigYHq;CMmLP#DGUAJhN22&~;h(bW%K($|E;k!U2LZ`P!E0f^fhb5_;gEa8;eGj0}&SaZ1^ELn9ZBFBuwz0!G`G8OFu5lv-?e(I1gA(>W-@f;9+IWWqjD3&qEtBHW|y&U(d!@W{1!<EqKAk-sLdH@j_ug}f?{ix@2V$PA^bRyeC^cYR=7QsqwlKe1t(4uZk49Z*Zdy(qt7#=v3PfaPco=n3Oe;2Gi&l>H3(Iw4EB<H_<=r61<fSA*a;PSSW0&rZKXM}buSH|yqzddo?xZX;;~h-_a#ZII&Z(iO%Cfy1o?{WX1}4(73k&O^~Wk+Cug3hr4s=DBR>tfY`6c)>f(ATe7s_ezNx6$4bGGD{8yNaA@5vNOeh!2Mb4k!U+W#-?99Akg{G81Rmuc(9~brXU>|gsO}exqL{%@r1zr!Gu*sC`xAC;a%;a=7V0HnpuljBd9Rd6|8pXV<LRsNG23$SEW0;+0f}Cdv2VCN5y*5_6D8~ti_!(K@xNdD+zSyrS|TH)#<9dFm^s$MixzdI+jN)d1lxJ*=?9%Hr!da%4Z78ItLFLQyJuV8WR2ve(#I`^TtTvN9Y-1k`q;`2&}`+QCFK-oYzUsnSpv935AD}%qSK*7kS62y`K*|F`EICHLynKx7WCnb{Lxh1zm*0b?{Jmf`eNU;%1`Skqs``JKzh_ZT)VG+X`Fea;o(5PXu3JnSQC$t63(H4{xZwgIc~c*9xUEX-?Q3m31~M$I550R^6992AOfYTpEsW2N7Te-cBi40TIw0Lw^#;z8~SPvUHHS$>ENFBj9YvVn`>xrD}wo3Db=`cbBGi1ga&`=On(|jdmGX*1x@1XEGUselAt(>tQmiDz1dlW|;UZ1SaF4NE4U*xxu-@AMF&^b!tP*2XdWMsrGv)xCdx%Z%Vrb?(H^_?aqYCz#Fhi5`v1Aa!_c{vRN?#)0Zer9L0UnEsTn(CI_CK*^h?@+g7rCV3D6Av(U^jIrl9_BCve&Wb9S@D$MqP`(E%h{HBF|33B@-tmiPbHNBgpi4?VpGWH@9W5o1f0Va{y8hH4N3+5u(uC8MVq8t55cYd>XQc2mLj}g0asxRf7)d!hxWo9#4r#>H`<l0mZ%qkNF9kQz)UM=<JMIuugE*-)V_DD}J%}~uy@3|H?9OMLoZ9~PzE1HPr_qQ%^h+{Gw0N1vYyx7oY@-_cSp!VI&%nUN5(QoJek-sPzB1oz2hWJ$RC6Y-E;YI2affMRq3mnu=by;sC#6(0@IoLU6V^ceU4pT;P`z<^Mb~@jCm+8f_*bOpCtYTZ%--OGVA&uJ$=~3@~2aY$g<ec=tYaBX-k2r)5xsz>$QnLyU1uN=69?*GI3%1?Ak4*O#l})hB5Ygo{vd72GZEc=dr89tT$dL71x;?*2%HQ<}qzueRS+H8jN>Fr{i|x-H_bBQfu3MQ;x>BuRH>{99-fuz+trK?BA{rX9;SD-HK!FH}y2*EIYdE8}N+UvpUPw=O(0SfyyPDcjitJU$|GBKPB+iX9um6hBhE2A62EuobR&7hmcVxzSujR&UI+}Kl8Yu0BVGb8J>fIs)Rvc%|LDkr*ljZThT1qCim8+D%!eqJt-&_i`e-Fu~Q9rM^p5_Khr%RX1a`C4F@dK2#^(m1VaS>u6mgjw|u5V1!GQYff;`+2~^4E)D2d0KpgSxN~)QjGW9Sv5Ck{+!HZCEeNg1b8zS40ddd&Z%=mYXw>8+g+5sS8x$TnhQFf0`XqxRcA=j$J!<#zzGcjT|UF7nX3|uEtb=Qyh_BLur&GQQ1aPtU<69)p1BYDERD3-St@FARRfK6c=?p=vSy(u+SlG)V-%=S7;nYklC|gTb6W{9QL&<%ra$8qCiV6porR&OiQ9co6AcmA}B>xo2d8VmHNeml<5ud1lf6aII)#Y;eC;a9q#sKgQQAbZ@lwM(o!=hYbYW@JjO**#cplT_B*LOwb_#RZW15n_pOJTFIX)_76(jdVI(6$HFen%%KH%<jV_#9p&v(Io!F%7aEY!Rj6>wRu8Nd<W+UvGX$P-CNYzpE*$-s{UChT88I6z}5avPNP=vu2SMAYvj}Vb&D^(bSQXI3bs@5d=yCRF%5g#HmffY2ekjsqC+zk~EyV7P^C6h24uH#*RN&(E}x1g(U^dS!d04lnowxH(Mub1H!_;Fe_*$FSHB$%ESYlu|(Nt!i7ANJOoONfi-z^lSMl_=r7V7NXe#f}E7;(&1))Oeo8rnCE&w_=LpCYj3?Mcv32fy-sjq0>|=#VBH}zQ4!+{(XAqMGWq)?R*%g9GWxJY{rRN0H{1*I_Y)tdC?@U0_}b54&NSSlWoqA9XZ9F=$s18MeI<f3FgU1?U^ts;Nvt4*=rq;e5`tJ0z@k!i%oiR`N%~%?{X+W)ga=doS8!Nx`I6<HVg7YNuT0L7KnPZ&Q1C;GK8jttm8M%)CFvHM_ySKq0~7z)yNnrp5_chLu57{QvW6c^^z=_B#&C#U~h7Ucwplmwel&;8P?oiGyKQOf7(hoxgh^qh2A;+ZL=SK72p`FIU&Bu(dtq`lO5WNy_-zV<_!XNHtO2u5Ff>wtz{~sN;p}W$~Z+PX>_H;JfLSHO+M4Flv+l5zg0gi8a^`LpoGi(4F+ai9YnInpZ=I{t@@D;pL?xe)(JoR-!o<PWCSE$@0O~PtMW!jVV0#Vz;2MoASA~5QU6&e@QZ}rj(My=11LN{lxS*t4CI)DUQerdDS$G^V8zC!Pzp<2)lk+HWA5W=g+&1b^>laVDK$b|Z;j|{LgzBndh%A5b`o=0;@N{Ladie<;z?~-AfhkJ=9rP_BXBR*V~{G6%c1__j=Z$ZheE;?LA<Ppa#<YVerWCEoz<DlfqSYtI@0SAH~)}8cLgFE-JfYPmK-dX70Qc&qw0H3YKrvH-*03_TOpXR#uFAch&gUSSKStkBm~I@8O3_RBDG^|Y9KD+g)*3yD@<C~XYMwx{9k2NEFtfqkMMBBprW!ayLw-pS7j(6;F>%9?PFoUlw^fHs${Ru&aU9v;xmqsiD=%zlvnZNy5Yq>8QIGU+;<I&xdfR((1NIm&C(Sr)0kFI;WaErHy4`#^2+-<&(n5vs4q5l!0AAKpb5FF|7vO`@*D+e1uPqH6=3ciS+-<#+l&S75H$2O6i)x!MnBQQBXbf9D@KXC);8*Gzpj_g>L4+&9yfG#(gkhlTAXRBu!pI){^C(*#-}BnYa?Bf09+744(Oam{ta<;CD}lej@4U$d_y&ljiIvyKD%7`TQo<SW%_?F_(A3!nFgj^uev+R^z~-qp~CKtzOTln-7#9SZfkx8<Ff(wstFH>`7nYD&)pUXVE^1kK5g4Wiv@I6UUy8rMU1AbYhn1r+u$%oGf~(|mdDQq*$I|^v8y*LWfNm}?L5jpeIONsl=lYnfL5eAgZV?%Fp;oLW9BqTWM5Z-ps$X^9XcYC18a`4n~r1G3P402=y)KE&b(S~D>*HZ#~mVv=JtRWH?bOY`%^Y*IvTRqc)f=88t=eT2Vr!z^Os;AkSA*d+Lm~PBF+sI=PX7dbaTtYSw{IQ=gZ7iu8+h90wh)LvNKQoQs8xH<=*Z|+(A@l_R(a+sHPb3NOtioObV2FC0Xvt^&u;{I3-s!#6`Z9EQ`ox)z&36q2-RaE+Da4jkG^b*3Na)*~#NN0EJq$4(oBRyxm52)>@3Nh5+ueZh)B8&#fX?V`%zKLt^XJZv4_5M9#45+M!HkRG8J2Qo2tVun-rt<&onC-|YKjDjG#&3&VcJS5X`WiK;-)k7!O|UEV@vF$%TASEmj166?_$0srCC`8FozIf5a;*1&nnmMf5*3rQVrtIW~-*a-<1dG~nN&r~@$m*A1AdG<ol1I7)fyCGwyQJV0A({KcqfO3k5+1K?B2MWtPwBt;@G{#DhJ`N@b+plXxl8Ld7K}^4yDP)DB7?h&?=ybY1ra4TkitHBw_<%S&UX;y2o?h1;mD&(DtrqlQ4t_L}aZyoLu{;q18|f|?#e+$)i(yfXvPxy7_1Wp%TC_U2MT392Y>MgPs-)=H@C<;$|Hzls(tk;8NDA=84@{&nyRz0Ith_Q?U)kW0-AASZFCdnEM^41Fi(;Jw9-;dR7XL+C=2_rG#r0rE|23n=*nAp|rSnFtlKqtRGnqO5EV|Zd$(3m}7>?o4su0@|X024!u+pk8&+?f|QY<~E7}nf=dDYRoF`-0nU|&ix679b+y{cz&O?rO?j+3^U;8B8(aCtovZ*VRWp1f`6IpMZ@a0*MfCK#AQ-Xzt?5N2F|(pa1^L(DW%IV6}Ff8K=CSlO!LVTm^IC)7<FHh}4y(CEmjZ7Ok55Y1-e7x#A-L!anOcu1jIEJ>uVuOt#aoj%b~Q-X$u>l^DxLzERjs=M?9);iA{B->mPo}Dba1>nn?BEgLrH0T%;T&LRzw2m$<i6LrFgjJqC=3o(@&lEoly7Bygf_M*=0nuVaQt$51V9yk}gU-e8jz$O|L_z66ZnbO>b3Pd0O{t(-MF%LUDgVqt?kM|$rFFp)4d2G#8+;}WkBkrtnBd}cqtNQk#O@X+0h!VcJcvfoKdPt3Vvw<)ZyUMZPatZXbMm`AT}Uw_TiO{NyvysbWV66-iDLG_%S1s94sHb;rVF-MG)81oqBoUs>{)g*uTql{e}2myIdlHFo#E&QH7t#Q*DMfYeLqzFdU}{4l=oc~9OptLhg8-&c*{c}#hgE^F*uleDwr>s0*2cV4knn$dEvlo*F8(V@gWtoX|f=snTQrVoQfIwZHoc`w}01)&68SHX!N=rU_PTz7om-#Ds~_j_pu^UHr!GvOFjNfN73??O%$Pd7d$zinH{799S|mwButyD1WCH56@b1gphNb9xWDx6+-$ih)k7w9WE_Hhi;z5B0bJpx&o?r{l=+$C1oHX>bgZOSBJNS9^r=FFV6^QULn2=AEQMVabooRC^uYc&ffdOmtJG;dCXJg5^hAqpK6We74f4&rkw$evF3mqP3)d4Z<Rbw|AKR*1ac|xX+dZIaq0T7`)hKJmQ9`Zz8y5*iP3o@)71~vrV`hm(;ppL2dh;mM?N{zo40<YmXFVe_Fuwz9l@swYqSd;ymZsT<x(p}WDncU>An(B>S;yuak=BqjH08Owy|4qm#=HRKJgflc1ki9H!Mo_bGvuJVpkjwp_BGQbc3ur$kAI-rf>CkRZmL}yHX_aDk+)$}q0Fb!#vZXBCuQWIvVVur9H=A#<@jaF-*_#Xy*44~?qXZM=>zEF!M_uGYIaIVfH?k5%(#Z-{i#<N`d=7n==k7iQUS|ve18p=EK8CsS&DR|A>c?pL8-8(bP%AZZRQDg^>c5URPiJJW1maf0lo3Jfl>n+P~9RH+j*ka&~fO>z@qNijr&U^R?F=+ByO8L8n0M+IKmwqR01t6rhz*iR&P&;BA$wszT+G}=eXJ|QQ_Y=dQMw{mIgD<h1wt2?;SOb@Lzreni~LKPpDF@l_K5$A|dc;%_>_1#}|%Ha7Pn4r#FWT<?{PAb3u*EEpG7CXWwtDyL605yZvXi3Wy(!irFlgP+qjws((wg)*O!et!dlRed7h~H2tTfLn;SXyIo~eX68ywk$O_OEK1K!WQrzhOyU!!_+*`D4c=VDwVfvjiRnv3V5t!L**v4eKT?D`BxD^QEkV`fqxK_lUil^@|2wD^2*ImwrS4NO!xLJ$I1k(O;7b;yQSu`(g|~7mC;SIBxjD~+qlvSc7X)pE!6re_GT<F5xWOLR0kOAk#rqQR5H4dlf<_CrI+`d(#*kE@=;emgb}b8UC<pO|a<ZevQ1n`K`#L2g#8dl8^~R4-5Xa!+m-huYGa5*4UZ#d*r+Nr+*ui2`oanWlZ#Z4U1ciX@Iknhnvqb{@uD~kurh>9!Zt_6IWg-ji3qV+U%_Upo2OZj`C6mam{=7%!i+~P4N}@R{Df?oQv*}SZPt}no;+J;;<&NC87+gb1L|&dW_HA6*?idb3q(=M$OuUL(96~=*g`MaA3`(EfP!(h}wU-*N>?J%B8<_~`&zD?A?qrNvpJvZ;16+cSrZq&V)dTWkPAzI-z{IVCWlYZ#1LYnYThJwcKM0)diHT{LyUTCDO;V-LkYg#E9%|5xA$u$|(IM$65*;Ujx`S#A_(=y;H$nrYrTpc=$Hrpc7W~K!UL1`AwQ0M`f?vuUpavv;FsSO(XrZ=k(|?`U3Ren=bNQO|v5`0bc(@ssi}xyKQ-Im04etQmCMIOpX2<Z7S(rBY+$~Q89Wf=ojtUT~dViD!)7@?WS#3Hul4c^Z3>M)q3@b`ddj3~;eG*U?hiok{{}%GeXM<%zFf(I5E!BH5Ui$@Z1W7yjpn{5aIYDYRzVzT;g434>ImvCJ9%C3VQ%la;<dm8<4-&*E{9RS<LX9D+$8EfSVc^!+NqT{mLN$%S!ii_#lQ;n-p|`~5Vv)gcs@}UOXx!V_khRVT2(l5j+MAP!ThZ)*g-VHoI=pik0?+{r=*fgK;n_E**d<KMGTHLvys!G2BNkH{D%_I+lyQaj8Ai?*IU##H40n9FZ93gecoz-+b%AjQ-1#FZdqClY>E&8OhmQ;(?vAK~sohn{URVV-rbarbXCsjl=kP*CKz8p8C_hGg+iCcQ1f<9kS_69Ijo0T-qqtD33ZLhLRyaxb5yiep;a4b@x-2||`X9&GXn=E5WUQW04WF@kbOIBpGc>nU-9V4837O<KIF(LY8aS5~khBm8@gUFlvbY$q8BM@8NhY(DHS#&SW41IY3`Rnsk%GM63?8P7<rUc>!Ja2mgWX<;%#M>)@WjpdZAo4Y6dpQ=%N%zt1%TnaU6rGEqk+RC5+`67uGT>P)jEfDKjMuWcbgpqBKNLlU*BL6=}^cqY(iLFcd)%^WY@}Y$U+2C4DjjB18kh#wvIy>3^oyN$O?h@8;Pb_#ftpTbZ8%DjH>`)K*|BGJy;_yw$|eJsMFLWZm@KMnYL40vY5A?HkQtDPJp=LMzD@O2ONihk^oCw!QRQP#((sZW{l(4i}6O$J|Un;+ql%<qcLQ&eL;CrLuTV#G}>F*)z}UR&pSkI-v)MDH^)=QKdQk&__G#1;$yP&jf_TY(h8Hr@i{2bC^r3YzRh=$m!Q*(Ag~WA-k>gBLfrq|Pe-HV%K|tgV;=ATy67=#H24e!p&nB^xSW3=2o%KOiO7MllzL^xYFgR+U_F6SfC2zT$)I#-+C@ll<mwnx=CYpQ=(#@ubrv1HA-ELxa-gCX>8x~^OmS>=4hajql3u<x@EKY1hrj7bh_!-q6C=||(ZPP0icSadx9nLqIia@C;+-m_FIiL4ezDXG&bmcN1GvDo5Gpg%-U8phj0(I5j1sl!$MMXi&PS)Cv;@a`9OE<e7%YN?^uIco!B8O^6SBP%%Gs5qK)?i@@ZPB7rM`fbL*yRJcC!7*dj#S-K@T*0cV2(c^ec=2oNkBdr|~fQlu@;FQuxJvF{LrGH6_54gb!Je#g|Yj%&~7@oXHdcR>Q>-<QXjoC2R%3iQCex91Mszga0-Y@Bqtla={W2`j>U8h(C79@qqpBk75f*-us;EMidXYo?+q1Nu5|f*N#8?5V}U6b)N{{ZGH`ZnV<Y!e_ED^nYs1h5Y6(>D|rG#kwl5s=FsH`!&-DOkV>CgPXnTjMSC<LP_3Atu&$diz~zR>e9TBki?t^VjdM*i1d<rqH5xpJ0_X^1WsQu{N9V&-TxSnh%eXONE{B;1j$t+^BY~?1(OE|4L#cAL8%7mN5O5vGwPD|d5x_v6$~f_=t|`__06=h>nJ06Vj{Sdq&P;$@LgnzqP)d^P?A1UPo3Tvi(~Ad^684=K4qNdB@HaK%Of5azl0(U|6y(Y{OC3$4rL|E-5h@IIarQ0>l5HI%-UiWOAjYS&g3*SWP)|nsPH<a18l7J?!}+oZ044%HAVk>;T<@;eFqVA3`)B5dnkYh>A%lf;X+OXnwxRkDGd|ypP2)NL@iblGCCh6=;Dc4PrP0aaF!8NEmUl?cxggc$^j(c~0UsQ)G!nD9w6zOqT~j_hxnY7$wBK6PfA?ksPQQVdI^Xp`R+xNb(MkXl5B}BG@sd3if+K{+&qt-r0bT@<fx%q5nj7txc~~MP6vM1Nd2rDf&c*y67Xo*9neYXzq+RRyBVs}_aL`b*8%VoPaZUfyv&I=@#R1o2Jw!4ZvcBdo{FzgdDgvK1W)ShRU6o1UO+om*Zl<p6S^l;FUPF`UozL95=+dScuhAmMa}5V$&B#8`#Q2EytasJ>6K0z=(L7WQI6zIX(X~j8Lyez*HDwYn(uBHWTZ8jPeOuvS_+?_-K@N|w$2{PpW~C^si1)A)5W~L4U7H}#WFvBgTdswJa4(9pk1o63g&5{QPBG?G$|$zSp}h&NZ`{V|Q>r(E4Dp=-ArH{R#VGKdj5gUK2sn&{uA@bB-1_?a`Y;><04%)(e;hX;*YZY}ituPZ;aT9>B<-j|D7MaXNW5E3X6d`aB??Mqqp7%2#sR8WV5TdSq7f8K%InYNL%+~v$pJDskXFD7bP9nNDw-(0f@SzWks9)~`cPEwU6DkPT;9t!Q%h1&2lWgYdtyHxkk6tv+Q97FT0&XshJEN|##|r<*f>qhWo-OZVnO4`V-<!&f5J3;wlRfUH-V9g>3oQ;^GA{xgywM{2eXEZIti$n<rIfyLr#z<S6$jzaeBp1)&p*x<f20h`Ttpim2Ltu{j=y2?1+&twIWw!^!wN)$#6O)K7SItTb>NoN7t+wyHL+v`^C^7V0FM4iNFDuMu@%Obif~3h@BCv^lu0pzef5i-$XlSVL)qE3K>TRp0wvKz~?=7{CS8hyeOxNA7qJivOK28;ytv51O*34fk>Qfe<JHHC!zylpQUHUP%eUVKycy~D!p@t5dJ_OenEg;@agiVat#`=Wui-}m=I!{**yI%zniORs}N;t%7&sUnT}gY|L;HStv&%5;d1+63P%0N?ll~tYlxP<zWpBNdEtnTMuq+AsT1uALBtX|+iNPz4PDH@vk-Nuy>7|V1&cHmC!Abmk$Sn8$u*HX7+{F{w3I2EC?R=UOgeUG{<u1UGj%?IeqY!IP?iEcqBk(JB4=2?d$%#08QWZ6w2V$-XL?eCc!~P6>}J1Jr>zESfzY(lwgHl>7fZv%5JPy^-MUOT7dK?twm18IlebD}SRq3x8PELXM_!?eH>y0tnTAQdpTmz3HFY81s3WM@OPN2VR?EiYO3CgCG(x!vc_hRmtTp#&3FP@xhmgW7zHD0{fT#vCVsbi=&HP}~nnNIDroYSM1WkY(FEPWarjchZ?7<JIM$19_RVCJ>M-Ylxj?O*>F4-!D%}W2g(P&<*X{gw1l0jt+3kBlm1XNlk;(UrmaH45`#1Rv8O+%lIWO)tYCBdFlx2YwD&zJIZ_f`cs4?{9lNGcjj57zs6z7r6&?eu9LanL~AX4=h$pd}&TwOCh>xfa6@fJmkOBLs%E86w0(T<*1IlHaw`Nu$nip{x5R7fnU0!8o$&S<M6Wn}oqmtvA%X<9?=sn9ELx`#vS;qC1aUc7U_<#1>?%x_|Ueg-@VL(OE-KeGHTf0oxq0MlM;%)&toUFaP!BNm2n&w4>OHEwL$$<x#P7xCxlPkjs)6{yB|ioC3ggPns?3rQI28GSmqJ0q{g5R)`KB`x9ES$`J}d&V(GJa`Wdn<#1(CW&OVPx5(MvPh0QDWo*5y2VNC=J?QQCO;StkuX;Bi7_6%cs5k2-nQn#(WM@>cL3>=YH^8Dm8$n?HEukzE9jxEwJczbJw>4Jb*#SpH<nfTkcjW@N;H8notdJz|#J*E>5ygE9l4l|f*i!DRzNSFp#IEz%n@d6A*~r-$@G9VUWh}HjBF|RD7|)tX3Y<JFv2x1{1$I$3V!Q*FdaH)^HQAg|vGs&FOEdxZ<OOgzD1TotD925&Bh<;5aDgct9v_<T>~^kKk66d5#x19{!$-amqQ}6_tH>M1F!N2Mr;htjWXO7p`?2tM2S<U6qH=M{e&>%DcUYSWr(XE?=_85xl*Hz}1XWPS{F{gi&&vk1<k^5_6L_nR!1$3~e~J(OYlNCZXZZ<i+zJ1~%wS=0X@zJr)j-ZdpNpcR(s-AVI#-vrO(9M`^5wePJY-BY{tT2NUd6_wR#8-}aJH5bCJlV-86k2gxP}{JvWwQ_kz4cvN4h_|-(zM!b!(57v_ll-oZg+<R)bXs;HtGJF7F+zJw^>>`$KMa_Z4UzU>?3pm#3L!_CgC40zSkJ*)+8ZE8XJHM!WslY=o`1eD0^%P{gyg<kzs;fKyGRmnRooGWu<7xiyRWD70=X262e{cXti0oOV6CRaOF3(G~NG6pF{l)Grec!B8qXp<hIffr)!UJ2Qk^ti%+Yu*3pW2!I|0bZG7o!(2(S;#R_!dQEs(*ra6%IoYQ}Kus*pQK%W9Yqcec4YJLsnEh^g(OlbtvU>{kIG<+TQk{#qvYlA2;zQ^wT+E{SJiJIr^5T16bKR)n%i#fO?BVcQ%G|J-SOiac*QOWd0J9^U3F{yuQsXS0`<l{;T$G5p#;u$A#S<*S5arEXf2eK>VaAaXU~yP@oJP-q&c}?fehEfeh77agm<CgbSkNLIO9@oXG5~7OjO3JFemTMk+%-Wbhjy(kcP5^RmU5Ycw+10WOp;e7TozdJC4<2Y1+0wh2SDar1#<TO<MO|5?f<C{hAbD^|H1X!ltY>@RS8Oy*GsY!bmt0#^gt0WWGc~|t;>53G9=uGh8fn)_2o6o*M$&TV#^JblPBC`RR)69U@q)wMb<qPy*jU>Ew~;GGR+DI5K~1yXMgylBn3WwJA#675K4^dyc5$6Bn~Bg+?qcYgtQxW<3!b(SWVw<s?|<vDX~!Tjo@vSh<V^^W)}<bOlKAGlQ5s!2=I;_6%-w;aQ<rzX*8Uc`!2n+8<nmwLU0Zuhh6b#;z6BQHP&-&rVR{S7E>Q`9t!jTgRq3TPu!I9=5vvCu-#J1>Kav-aJuj<Yw8g#N+}n%_&!=?1z7og3g^qr>GvX<C0vl6P^M$cCq#|Jn34k-IP_|aT%wU7EGBi+tJnwL`EZxXy-!I?rK;}{WUXzxVeXN)<B&7h%4;^%yA6jHyi$mVW#tPNcC9j}{)x!-q@p0?QJ2b(=bq{MiiCgVh`YbMs?2uT)nvSgiIWKi>2Yu%iz%af0eXA{daa`j^enoTbv(D$lSju!{Vt%OB%n<Qt-`earC9CBGB`p&c#wJ-1<OE3rS+J&O78ZWCPY@vrV0#MnL&Y)zDQLhb5C26p6~#+?4%j5m9uE;{fp<s2VV&aW1w&>mqp^Q7B}R~cQ|<8<lo-FYEy&@rrO-i(N@8qkmapD$|Di>f|p9Db`&<@?r^=sl7+G{kEuOo7ggh+QpG5W#N8vgNc75X(-G3Ll=I4X==;~;p2z;J(^-*K3#Zlj29hzmu8PQAZ3x&E+~1CSW(zU}pR8$8fRirpXS!0-wUoX92Ej7L?HXh!Fx%iT)j{V@9{+p?ES(r?0d+R4E2}R$c(xF^{Y-xLV6-Yt0y1#*sQ!T+W?P2^IV#NqdOtT1Jl#s<<u>>~I&iG(PA#faEO~leA@Xvj)a}kzX<m>Dbw6)`#jRH_kfo`HuQ%GzQoFPsTzF&UH;-*eCt!lZI2SBqmY`IeV(Y*Lz?=*xL(NJ9qGiBpq70{<y?}Ju2Hhs@55j%TrOSQjAtnwHWv@+?*~rplb&a(+qBf1$qvP$df?I2HTG%Jjs@4#uDxeY1j=p<sp{U!pSBPC`c@iV>?Vq+H{o#S0xEgeTqA5FT>=Uq%rP|AJ>)@z`B~UE+vJk9&dbck&pzogQlOP@E{H4RuVyi>>4^q+4sYqC3f26O#tfI0DmFS04L6S$@_Iom*^*|e+Wl+-aBCCHl+?pSkr!nWh!U4R;CIDyD2E91v+gIMm8#5oB(&?w;WTaoQWSoQ5wy;<pUO}Mgr;df`=G9`AfkYUBfgECa%;fcZ?j}!eIDI=GqymE93mJwCH*T0GNzG2o^r=-o$H{163emQ}M2JRW{%H{XVPa-F6)lYIH5vTxSLADdiau`%kS;re;YiSKcD-xQat@wgRjUPxT<3-jsJ{m~0qbPlfNU22S(H#RmU(imx(JP$@)*31sXR_?gHg#B+ZrX`iY(<0(!E(Ld@a5~88j(P2|5@Lgiz)AyJ-eNVL|?h0c9tfI)HpA$6+NwwXE<w|8&M&GYT<igtB{H^vM`6060qq_VT4vsJWnI3Zx5{O}K}EFx-lfUo)Cs%RFGw?g|4bj509)@b$3;NSZxhv`pOJs0^xzmyLJQj(m|{$X?JQOt&7exAO9c2t9~PQI>Ih9bzZ&F~$)p@zD7KyRR;WR|-pWB;Jvqc(`**LBciD5P(w;C57wc3GvaCwRurKzEu5)ziYFmq$_5ct5ht*-x*|c5ZV7%Vw>gy1_mQA&r1{8NVAvh!X6@ECxnz8@tQ8tIwOaU2<`{TQ&uGNJdYXwO5*&TyZACGQdfFREoimQO&%3+#U+NJFx)X4C$g7T@%B1Io?AD>^xYtZC`!sAx%D~mEqUjgqB#@)3k5ePH|rWFz?ioQwL0Rlm#R0LE~P@lgg@_#W=(}WmDXyKAlN(cE1H^y3-|NMukOeOQb&#{gf$rQ?{TbZxzORj-mfT1TmGdZ!T6AcRD5yY%~U;BCzpj$GoEVJA7wr!2z!)MCC9X<ao))@J1!@Ec{3<eIyR@ykgmtsx1od7KjjyRT;_Qojz#+YvmrQiwp$?17J&P;NmEws?_{uYoK}$=O(6Eg-3r$!a_Lm&Xv$utKmr;KEYF7#*9*|PB=eXXV90)ypc_d@(#YPx0QLXU!^z_3*5(?~4Dqx2PBB$zc-PPaWk_4KJ^fS3HF#wPTmX4=3Rnb}!Kp(FYo-q653pilar#<yMb=jp8C;;$UJ52=#QvL4G#GP4X*?T0NU}b7v-2d$ZnY<v?aJO+r-!4=KiCI8{Q>fMkQoQ?Z0FzZ!qr1#U=Y=yDz@F6JVcZjH0;8gkgCJAp)kZ=A!;E|`%V0qYQj$iaB<a|>=;&(%A?6O^M$KI@hn37wE_!0!`y*=idF-g`0lxgfnQjX4_wX<OYO$HBp5^W+dJBSJ7~Bv+=9>p`=l1-l0?EH`R$3rW~Bxb9vB}{4~WVy-)yQ@)ZpDii>H1ml5vh(ZB09{`IxuU+$35-#cxB?z-Nk>0u|5FFcvC%cn}TTEA2=;P|>pf!)M(&96&<O|G*VXQOphAJsqI<3Cqh6X96NKRSQKL^lnxmL(1${CNCc0d4tUCV?dLEfdE5WQDy9A1!}8OF>pZRJt8d`|FUU&ZEgB_Oot8SvvT|*XV${ak+lrdVXVl$j$^Sm3;2|F?vBU=jQxd1gjayO&ZWWU@;a-PBy5${aPg2M?0;J)%ZJjFo(d8)s){hG>X6bA*Vn42XrN#tAZdFeIVpp$y<NJi@04P1nu-%nC?E=%Ob>VYu$`bzauDh^g>^0}{Rx*^y!+VT6+w!zWCq|@S`O6ESq5r4VOohR`V6n93s0YQWcy%%Iq8tH2-1$9&;+*T6J-eBo4qA$mU6jO{cuQUWcpDA`I5Wsk|P2vYFt5_19=X?v{qtGu|*u}qJ`fu0OnT6Zhb)=1&`gpI-7Ingk~aoUrIcP4WJDAp@k(Gqy}iBdReMsh%GS#)*o%6-14Mhzvl#+WQ8J)Wwj87h78#Nwv<)eHs{p}BPnINN7C5Q-0pjHRGx#|{}q^sZDGcmu&&clU4lvD9NKVBd|mDmZe15pO|YVM51!i?zLp{<bqpb3-PlKc!2LVZn!ihQUKJG8(BMqN00hr}JX>(-YE)}i?sNUf=op?Y3D;YO-+DF`oc)Dz{Tmz@;^+z2b>U+<8$`ePK&gaxo<iS<i)%y!(PYljyT)bsS9KM@^GAk&42|&K{H%?_p#Gf-%xj*r#G{6W=G08chV>gmsns(q<0OzMvFl=t2nTJ<a!u46j|h;~^oXL_^RLDDExHdH1{-)$pBH?5r-3k77uHbkB{%&(Uj(>JV79Pw*O_hl<6gPkY;U0jiwPc2=m1I^OC!TeWw+q4_p}aIk;wxjxkP?PsU@xwu%!K<<C;_nr1)PZ@g*83Aaau)%Uh}a#lW89(g>HMw3kn55`Logi`*&oZL%SPWRKu<mDut;3W<dGOUYDRdO-sw<bNr1UBooa;#BA`5?;AD`yHvza2H;XD!k}-niuWr(2LG$ppvB(XX>3PkqrJV486G8*Grj{ztDbpP~W1Hk1cH?P|9jDUfPt26v`|B8XguiNd#}*^h*s2=1Mk%WI0iyCcsn`TQ_uivMslMsA&7O_>$yKCUJ$};cDq)X{?~o@z<?xf**7*+>Q#RzHYh^s`Yo;Mt&RGPkl3ib4`Z~-=A`jm2(n+C(no<VMuP{rLFw+j-ju?fTYHl3(Tt4*jSTjK`Q$4mj~`M{ZwXa_0m~=NRG5@v#?r?bXYkMgt75)ttH+c65sTG%4rU9LA%4xa?K@l^MSc!-z=d+<@L~EF4Ve76OQ<}HUST1Q=V{x%sv`HMo}T+gG{C=Fn%{@POaX#lCTt}X_m%TVTe8e@<-STU>jU=6qvaUn?eBzei+35jhYi{%MENg(zh*M4RjERkhxW;P;yg;ql~C1*vClU>scJC-YLHw)4f+py22=}q1InZEVRPa2ama}#*a%IK-YqAv^oaRxx^N$Js42keuj@d9vs)u{G2)B3}RN1xbn`8YsgoyD6Zjb#XwF3CDy>XhNbKX86^qks<k$OMM|ViHiJ|Oaz*E=1;AB+4XmAsg>WS!E2k)gp4LI``heSMLZ4MGw17N;s-31LbX&r!^WhGWKVH33VJD9wooTTe84;lPS_nf}kHhYU`|8X0w<rPfh5>>vm?YG=ZDPRO_M5|PtFgYL4;bpoCo8e~%#TIK%o+L{sc8(`H}KibmHab{;=;<aJGLs_(Mi#1jT>UVm(*Y*x<a~2+i=d~Pz?JJt22fHk}a*(zzT<0lk(4PmU3sYVQLmHORH!z+$F}0nm1np*StG-M+~nmOK4q12j_G(eSXoKL$wpdj6vM-9sXPViMeb#nu*WRvyX0B`7UC9pyk8&`8x_-hUMZFhzT3E9D$~RH%QLon3T%zQV1*K-+PV6N*asIg%&nH2a@rX>v!y5JfAY-&`$Zas)fV(Th04<ytAn-nzsIH<@2cE7ENkS+w_+YcE8j(rbx=MSWr)&m4^Qjy2=q2s#0k=UgZhMiwJw>H86NIJQZh>x<&%3df3LULyraW!Emw_rZ7*3>Nrx=;VAQW?(w$vA<CZ<Wr`84j*48vxk}bfX?`Z9RvHxuRE)k=*|#>+;PgI2GJtRAFnJAG4A1+)2*r13FsNz9vQxB(w+N&V{Vj!KcZ;YKov>6=^bYHg+YqhE6J3yVk^JCOr@SxY%s=Z1k8Y=WiQGFe{Gh(-?8#Q*<bvj+T1c6E@XTQZ=!kse->!NV5_sTE-s}(UU~VFt(+X!z_JfZ{ajPC=!EYCX;yxeeyvSd&J7YzX*maTzZwj@a;AZ(7!fNvpWcPT4+M~S<vG&iX@K<4)sPj<Z@;O<gP&T1HQDE4Cf*OE2v`NOdlYT;3w7egS{AGT3aHN6t4oapx=#6YhvuFy(Zg-BzZa{>mNBhy}-KqzYAi#pJGkn9}^kc_HG4ANqgD%0W5PxPud``F&l3>0#Pzz~nv2a^)7F3b~7ZpWBL11#SAT}H@f`S{lLDrWe=;ed>=98vdk5DSx3TcijhUv4(7FrFrJ?e6qxU8yv0~-@NU{qL#f=TW)xPJEC!<I@SX3rKHBvS(rVNh}$Y72t5z&~r23kBE1h8$AB-uz+1ol|v36nk*taxwZ4!htRg#!u2kiq;^M-noWKSY2iUpflS5)-5l?pyL0o`1#H(#MVPCMnFR4M5bW*vdgX!4Z<R{=b$ITosFYr^Jc{P&Hr^qAHJ@UECDR@lu5XQagA`AhQlh>yJn&jcpaC3`i_b+!XVz2fH)?gvON~!qEp%R20g%@p{P+G&3Z>*&a?)2g`@Qk{8Di`-vA8!>KW#nHNIn>DZcB28>*j<;N`#^wvErUv+X)mtYb6Dd9*h?;tp<$!08ZQ$Az>xJQ~OSVaOjyx;77GBo@X~looYut$OG~+y%<UB%-}FrxE|0p!*9)`oCUKSehZ@UuGF8VfdV=@FJK9X|U*Gl_<lWEo~iKLT6N*?WH}ck-|0LCrAox*=<vY=_|_Oxn30dT|+w5_pIz#mb%Te2gF&<12Nq>T0*v?mpat_hCkg=C#acy@}0vI{5c)KU0kyinQ)A0xjvBfPQD&uyThx$!c3;>4;+X!&tZ)Xu!Q$RO5N>AF$hkXWcLz?`^hWR6lps+!#-X@2QlNzfJd$HvJB>5Y_ax2T%&*l{J;qu5A`bj*~&7~T>ElV&(lqqF;}jS_5hndCHmxgCqIh0pd_E7))DpV#&X<yEIwkcqJ9XviAVV31%fnmo88+vHy0bni3lT8(Q*ALYs5D?F>0?LNG>L+naW06#Fc=|>Z8&IeNrwdY~?&@E?pz?RjEx7YLHEpV@EivB0Vk`7f7BJ&})JJGJd#|<6&*T60SqEKv2LM!DNAwzJzbD)>zBKd=LR-(=v91y8LEbzZ6`nc|@9GDIh!$?XLW1>hR#Lf135feC~82#!e~Jc_x%z;Cx8U2P!CSakt>B3!PHIv4<0swAdjxBJZ>~o2Xw51?xr8c@%o{D;w4<n;q*HC?Gn7s>{1#ES0X1@$<P6rOs!UJoP+Qf+2w^Q#!_LD5WM&rr~Pu%%;zIq~S)%BLXn8Pbb8h#_Ap3XfDv@Q5PEQOsk!rP1;BcEC29qL5&{rR$bJhH&yP|$D<XRw7zLDx=fpqCAM*<2iO=Q32ccdHW>d1A-P;Ia7>LzB0M6fCTRIoLpBn@SABSySUN5&9txczPo=C+lp2Hok~eNW<{qTjVQR4^Od1@+_z8CvDum)`W7xF5@ER(gFc0@(+sa!J`%||&`+-aGY}`+WBq1VZYanqYPfmfgwa(I7mvR#?YDs;C1B?7&0=L&nnC}sDg|CilEg@y2mCqzEq0`1=HJ7QXVB$}~{Mwvi;W#`EzyKkka;O0rDy)~T3k}uImAiN|$p`0VJuKf9gfuPK1OI2TV$q+-)Rj?B-cvHruuJt1{n6!hCX1)Q8s8_=h1ff_D?k%Oz&avKk8ul>LPc)98+M$j#EH+T^F>%6Y^Ki*HX)E&JYqkcb0Z}=u=6~$V57H}nF!FWD*YQ)5{cnN7i3e%l_fbtUl;_r=ryfZp296FMOC;QOcCQ*P@IL6-yTKwx#}X^G|4S6i?y<D8xV&7b?HZ_45Y17&VkEOEO=STy6~7{$eF`o<jJJBnp<1vTvIZ>EIfMDj@8}SRjg~FM*%A<^mZ;v&w-*D=;fWSnZ7GLh@_5HmNyPV@N$xx{CM)c$o>qTs;Q8@)|*BB?gX6tsB&Ojw4vboB2?L%f>koCS3xGT-S8+o5p+Rtt3+vhi86%@7Kne892nVjs2ixkVMKd>r-;+;HT-AlJ%W5)=lf9eTzTIW1rH$_WX!dw#qXy50zKfo=SJJkZwa5fbJN0~OEdk%6{A^v+Y*C%<Ji}tNUI&0Aur@t=$gd%atK~lFa^Oje7MG5tOOu#6HOi^wqezBnbva$udGUJ#zOQF>PjPE%$#&b5q77{S$V~>`oxzH1B4n8q9%0&+fV^?rNC#3zc~3lv!l#|CicC7(&>o~TIqr;^HHRL2PkhjYQl7oWrMfuOo7^1#C}$GXB-2hmdXi*Z@P1qZX!{94Oq8k>}irL+N>ooIw!GfA6hL)K&n!6&zKpWkFman{);9rr_k74;I&h9qS_>srxr4S;9`?v-_T6&hTRJ)IL5+@CfbgLA{1u4JnV#ms`C;HeaShi-RzBEU-6JU$-r`jQtE7u?`@|ZD3-x24LQ+yuwCmAA>NWf5?`6DP3mjF!EA*kMDPwJv3bJL7@gb6#dt@K%l9y<-FF-0veH2><A||{exEw{dyA=48mPIT8=Nv^dx|E}2}DYxG;x*A6`22DWLi!KyMOH}fH$5l3E3>AZa~N_T#!lw_VI;KmEC``O`uni>g>Qx!}}g(PonbZ^IcI5FoHu5B<`fG9xQ-80S6#FV@CJ4`01senP;9P^?3!Vgy3u98<qDr+A!DSfh`N;tFLh4I0m}hPtit>PSD`LoF77-wpoUqw4V@}BNQr#IkBO;EJQ*sqJ>v|%$WQZnnFlnP(tAFOuWocmy#_Zr`j^>0>_JpS5>L23r#9hdkNsT(2H<cPFpp;572!Mw}gea-o8wT%>gzTLe6m|kVSb7Q}qngge}2m1HQhyWHruT%TAP|!+qL-01>YLLt*e%hqn-f`4A0?2};KdD=a~EyjdMMyEDZT2J0?_eD7wI=x9}^o_MKzjc&)L|AMEY8h<7GS&%Q3f;x_9{9{Ru8~di@mF!`dSyD$ToRDfDaOjgP{Fosjy9kgs#pFlBP!k6fuH%)ZM|EO}#(*m#YAsW#3tAi|jVRd|4m+-nH#nd6M%o|PeJ+&^9PIS6Ako5q^idj`{gqk1!u<~bk8g7Ji(+i%T8&~KsYxIkoN(M}424-m>ROhk?>8@ow`pw|I6_J3SSDo%!LkZXdYErWdVU-uY!2l^BSVBo^&F(xP?Ebr6kr^&LZFWJUs8e1+{mQhx6G}gPSlWDS;)!JC;=ygPbP;x?H4(on&^?l;~5`+*CNW~uZ(%$h(#sOx-`~CE>_hX7nue&@bu-trS>O{u;HCcyan(oI1Z)@b^?$`xR;&p;cH}>e(i_#%?E#SQA8AccQcgr7Ye`?PW*mtw!G*0zq(i<Ddvn1v#`E^w+Eoz{^pUNU_NLU7sPl_rI|$j4yHvWwgE7_UV-**`ueIax!(%^Lbha|KiEcUr{Oj%vTfZ9;3QzXy1HsY0x=zq`^L3<7)z~lj@k;NYc_(GaqAq<N=BPk$^EFXmV0Lm7r3ZKEe(}Id$3ua5M7~n%3Usu{hHGprpzRRY1E9m<i(Oz3{ZLWolS^rHh`Vxgflfi$50vP!gRDb=H>tUqYn!Al2UFXyXccky_-3ssiJb<IrMnPwLJobEu8IAD0TRe$Rb&Wze;F^U7dm`Q_*cHc1TKy$3Hm6sWaFxzVoIf(~KfZ?$0t`$!)e2t>hLgqAI!J1;T@-X3?>tg5F$($P;$675>B69?G4K-50lLV*GG0AS_xRhK*en?lHQb(B7%_>M8#?x30cG?Tb(`ysC9|s8?`dspwMr!9VwrIYp(%E*d{^0D_?|9a2B}-D(Sv8s)IO$(BfL#H)yjbHTq}siwJ7Cy%d#oeSlhaq0CA(Jx#@!*3XA>NqDXTO$Ufc!6th3o^hLgI?T5;r-UEI{tw<9BfjGU$hy7b3Af6F_ax)XbHg&osZ6DDmpJ5r1O*pL{t!WT+?FQtyMAlF&pFma19zQVVHd%*B3Roqp}$`>Af6<r^6)-xwYPY2soNW3@U+(nMg@4uakt>@)%>lgsd5eu&YNwCPFKg4hM$L>*{WVyn(?z=pO?n*3#l)80#9g{NC*o+L0iXlW(AKYAD}2umLK9v@l4BW^I!0bX|}FNC>DC<3bRKx5k}+%i%Ru!smFhsn&od)9n;s<%Y33%#<z9jj3^UAo{^lrP%xnfvoz*`$#v>M;6|UR1Vnro0U~4-n=;8PGm%g%KI!2^2*J90h8K>9|`xsX|5Z}7mIyZ&isf~WNYl}byoUxfHtXonbTw*l2Fm3o{!eGRVrT$9&mnFff}WHaJ^=^kf%x4a;67-+=u0oK&{}(R88Ax*N^v@KFj=uRj}VU4Fh>O_^YE3GxP(r6h~&Q4>RRAUauU77X^#x8}VnnZD7%%-)f5d8nZU#87kkAPr3{xmA1tc_nbduX^epgNTinS;6zgEoSvKl5C`_?pBencW2UIaZXOj)C&1cEG?FcQy;~mBCX9PZCHJZ|@+l#wp8OkGpiX`G+{DRLGu-(8{a5_R4_ZlD|IHv{{NYDsxCGA`aW?ntg}q^6?n0GeTM;qynGk~dh6!2P*;<8;1_gcqmb+&yVyp@d@-0O45!BCu>Btdv{nUNdhY&I$Es5hDc_&(6Krag5WG`zN9X<_fJ<GO6hBwO>sd+q4&m&NmU8mLh=W;DeE#au}L}@^9rklN!0M)t!#P3k`LnmVyKjPwhFQvB7&Zk5`o`df19sMObvuNSEwkLSYac(wCSE$}GE}2u0;moNoB^B2lmM@90EWZgVd8h&65S`1i8i%s>Xl1vonYWC!G=-T)PKNIIMSz%8kD)bZrO=oA=UKPyA=Ax;l|<8`E&@4$9^$h_JhldTW-JTqSfrsIsDiU(ze9cT*sX@U6IRPtVXJ-=!&96Mxz&p1Tvb4J<gQX2F;YI;0xG1A1l1g0Y3_P(oIJ@e3a`~?<*Q4EQ-loC+B2s<Ht5i=>l<CR3^1wif-8N=rdvSQpv95-o#PJ0)>8YWe)Hp+iN_$+00_(&JmIrcFu8-l*6e#)-hYiU9qbWFdAx$LL^o}(>Y@+@VjVPOise3yBB-5#lg=qP@6!!|Tr}q>W|?!)TlmDj!ekgfA+3A#9J@`>^eoB=**pTXcwa#L<kP1Uz5_nf3OcNogvezHdc2L>R-&!esirLjhkttU!>Gk}NZp7CX61;-rCd_bPN!R1NO!ymG3a$`Z>U>Mf{}nb>`B~}%avCDd3%Rs6a+rd_Kj;?S`|i|)ho?9=98)N4#q#W{Ao$)VqITM*j4)3N}TRlqQ-C-u~rQuBHFQc((V@b#~m{=h6GRH2_0gHSWw=P3NrK%dzJcA+(;l~r-IMXkTbTaL2(HiLfK|PVmoHwKj=I5;f)nfP~U=&GFV0JyeUy*(z_cTeyj#QA7w>e)n2vTT;Jfdu8_oD#!}xhd}DMQJorYq;O}w!a=YJhaDsf!ib(t0wPTY{-{qh`%zN<$v27$~>v6KB{XYSD$^17kl|1rWP0jn|RBCK3-WXHJqiXYWyccXvQ+VEasgD9jt!qqjag2)FJCi{(Y0yXd$Kn>IwMEa;kOw6R!cskqd~L6^#0ARNEnt&04EdUMW$)Wizd9|Y^5p1|3AMlbDD@hq592(<9JXNeC<co{?G1_2eBry;nE9I?EjxERlC-<)b-OlBz>Y}J0cQ$Jbsbdv#QKd84eQY8JWdCDcPFI?l*tlxthr}pyBO!&#%L;GmXnPM^u%F{%p<$<Pg04axzWSe)P=Ylec#&jwc3*Hnw@60fC}VR{9AU7(b{e*TbU6`;~6=}{3!!ODPfZ9h7fnKITkOv^iw?fdL57a3gmG!c1Q;dlZ`mFzT!Y7`UmarEcq8tzV^P_VXMy@&7uPXz0?s-|5nZ|hGZ8(0%YV3T<Wlr$sm>MXC93luK<yb7LND<aFU3^vwxW%dxQ;HR0+)KN8IGAMNV!Vl9A|w*4TAyycc-(_gaIWkb^xul4NI*hg59NPlQlCRZ2e8jI__a^00MCA>v#*H)A$Knq5S2wVdY5Td1gvinFX==_RO8+#)+60AI|b-TAV3bsfqmjU~P!{xfH5z*WwZk^Pzu6T*xt*_C9+CW{-Oz@O(qRi6vzCA-j*2jq8%$lw=>PcoD&Lya9bZt?Y=|M1x|By+5cT5FoP@@vdWXk!s%UaeM3?4PXaLxMC;b3!YTEk1y@KZDp~gR2~&)DcFXkM51E=mv=_AHQcyIoReh0rf@QE#U(k)+sbNkY((e^-*YLqZd%{8ao?W!Dcd7Nb=1`hzn={Ma}2B1oK5C(=Rx$LnpdXJ$u-WOCh&6#?98Kh(2~jjo*YYxPgu*cBvtTF;F_|)j0hp^8#$mb+srFl_(%{Zn*r{c_Q;7uQmQmay|60uzKl7ykKXVWtKR#cogGP()jJ`9Ea9>WCXLwru+cfY@8#2%4GHo<M^L{!wo?7EVN7;6{k{1_4>UvrEVv~yjGe14_#Jj>>|n8ffL(JV8&J2vly-|Hi=jDcGde>@W7NnnqfI~zuPk^GaULW4#Jp6H!U5!^x8otmY{b$_nD(;lNYr&g(|kXTT0fy456^Y1#yHVOsr%8&=1wAJbBgO=vm$I7`73CVJ-YCebcTha-)@%{Djo32ZZr1_(}e;l)<0@Cw85%!fuhdd3A6;ey*9TaO_)r3Wpx*LbQqTY<V@70ftBlh;U5tv}y(diiS05Cj&h=3dK37CXS9`-u5ldu;FsKl`re|@yZc;_qc45dQ09JQvU|$w6L&}PKdxJ;E3z!y20%M^|b@I)|n<rC#*o+M6Oozl`9TJC$*aT{f-d>VgcGx7Ebf!Z`((3?+m;%2rsnxr8mj#1XS58Fe%;ln0+Azl(E(S_%7Ch1o5r+Ig`BqU;>zf|JkkJ6Et=3ufwnS$jLe-oGK}g0q_6MUowwJHT?TErSawu_wYp7hnPAL-4+psgk7Upp+EVVFtGs1|Gp~&TO_5{HlZkXbl@BbxW3nH_DhaN5FPHZovW21KY&^a^KBtw@IW2z@VT>ixu8&#C6^fi$VpA>zz&EKKVcFRT;#v1A%Dbbt{{6ED4I25>{LS?n=_DyR>wZ*+y2z(QpK(xfFmQqWbic7063zF2~q5LqIZE8hM!R4c#)nk4AAgkKV{h2*_6}q<(%*$r2xznu8j5^vvL~#h*oPQuFED^IKXpLH%S%HO)xv}q5ChmvL_!S`&7VigQuQdZ-D==JA$Za33ziBd{20%CD3c=P1arkL2%sj?J1!__~_K-XN(J~!C2Jw-Q(Lz=Cs_)r(mT0?b^1AauuUVKGGQcn2*_^PKmoAe1o&_RI(?wl6+KXI`&8q()O-ITshpBv=|0^D1(C>4bqm@!1<v-QRk<&`aox45bZG7BJ0qe{VZyJ`%AwT1LS#9Mkb-A3zXu1Nq<_Ym#xY`;>=jvg6|kGp{TfwFa4TC3ryWq)#n^RG8wwae3(RnbcJPTp~xZwKOj<o_}1h>{ezr`k2Az$Ae&_j32vBCsI74F4kWRx;8FMbk3UI8@-5eBe4CAuX^$itT6BYD7^<FE?dL^}FD3i4OW!~Z#1-?8fi9D~bT}6mNlkKoAXfwTI6x9QXof)f_i#*6b_g@Jb*X6V4PNr@YWCNMACoy*yod0AWl&o_wWO*LY^sL73DJTxdf=o%qi;R^-9P|)mJ*REl!dsMgLtyNwg*NRP_`e}*Pw7%u0$ffDo24zEM*BQn$F+(#AAEXUNET003K|43M`^>bNrQ-er79%&`|~A(HSp8P3I8EtzHI@A|<4>%xUxEj7H+;6yv^S-8pUp3b^Ghb!2a~0vgMkM9IA>KnFzC>NHv>fk3-(;xW<sBU4k=i38xJY~&q!&{|84z5|xZl-L}?PsHk@)S3-o8aGrJ2FRYI1a^LrQDudto*78UlI9e9cs4Pao+OpLSxlVs2EMYz^xsHJQLIp%ugH=Y3_XP=%D@9Haa>&iAjRMxs8Z*54-4NJd_fwVXg;%CEO!ntd`n*-edn;k^x@)nM~ciD@G#S)RWTZCn=$23R`}I-TYx%L?=#W2r}WjgVnd^>-0eCnx}1@%<4=+<rcqbx@c3cZEE8Rvjq%|?GpunGERC$&Ek^=(aewk&gm}M@@SbY|04a~jcm-$bW3lgoA~@>9uOIrIQ&&%##N&L!!j8+lrx9+D5u~=tT-BBMg^Jb?W|C7f4o7zNXv3nPVyA0l<5uau2b9Po5(%Nwixoa*LuJ_L;SXxbD8hC5EgrssA{qt<o@mHur>TB}&8E&iA-7&DU^o`ChnH#1y<bBNsrdmHkeUanAaKH~2gwX_*ms-HNA;@5dyl3D1ii?rqMQo*0I&_Y<{gI`|Eo)L<@qWq{Q`%tJ|gxp;pqGlQfpDFlFb?|g6nF_ub%vOB=9Y9x7N7hVhsXxFZFnR2a$-XeR!PNp9`YSDU=+Duq(@LkMCcULg3L=Xc>RTz7i$Qy)H)QwkD-l1auSMEm^1TnJ9Y69^Qq-ypgJ&3%0et+Gu8P-QUm=k!g1bfgH`Kn?c@!!JA%O<a~)@YXEp>c2vS%lOY8Q)fh{2WSAlnH3xaeWL>VZ5)E)&SWnj_5_Kg*Bf?fB)oiK?r>!IQ#H7115aAc48LT6PT->mO2tgob0(xI8L;K_iOP%fF6T;)+#*URw+Fllzs#@UkQ90tbrq7yhrW_BCBb?$eKvuyctDeMnbvd(!T_ErM@>7ImKx%&xSpAdN6GcytNUUa>57P71{}^wx%a-@KoG|@Z^=l72>#~Znj+_EboRp2onJ{b>oIO$m^nNov&>XZph+8&RcaRT)@QIj2ux9T*0+TwqPC$B-q%@`EjQ5%U4I_7WarLIM68c{<QzcFWAGc0>e~|Y#uNmr9NU?V%gsv#<$M)W}kAO#j&#wwvY|w+WbV*1g!I7<JD^<s>Z_SfZv}U}(6c!aexZ-F-we%u%nuDCLuV%g`6P?AU*^k}v#ypnqGUMf88x7M{^VG$GUWl^1PLizQb_{z{G8TvMx{(dlHurG9!a*!bo9#VO`Gdn36GWNqlfY4+p0WPKQkR{NpPKuHVk6I(nz?Iktg%vw><VI(;iE{)nPh4y)G`!zCBX?;<ZQ22L>8W;;kU}&eF~d<tO&C|-Wp|!@bhl2f8r9d5B>a&@k#@Jp$2zh%XhF?y~Jk3LgCj`RFz+eEOf8T-J+?=Re~Yz48W+J1*N=srG=YGXJZQU@}Jle?=t`5%h~byP>4qbcPdy@o+ubhrznV0&;H|Ts_rm#%dV6h5$#fGsesAFIm&K0>vl=d2oQYr4sHYlD|H@*6tRpc;c6WBmKz($BC7#5R4$Dx77}~GRRWKV{14k7F7I;?wPAum1%t$2^(1Q1`u-eMMPz`X_2D7$J{_Xd$J-lyGxQi<i-Nz7c?hyPB#%97Cj<H$cfJ7M0M<GtBfIK%z;CpMt!RxO+I`g}cswoYBZA<sPlkRgK;Vst>3g^YHk00KuzOTa5U5UUHw>&lK<)0)x(pCBBO))23vcpAihY_&Q03@??*VJ>yXi{7bLFWTzbn){@3!LOWoqvXPkvG=gi<iZ^miZKY&h0j1m+q6w{~{BiPUhZ&sj$)f%HdE4!lduSVDJtsNa(cdWEbW?E-+M+A>@cns5ELw;qX+lU)|}1!rKH%zQ7z&L^RO9uRLIsG&r$I4r?U7MaD__u*+s!-U-jKxR#=yN{`Tj#~X_fPiZIJ_M{A0QQLNwHpRqF$#4%9EF4Isyakp4k>tXh&~5LY$!NJOg|J527uF_n>upvyUNEMnA*^hBK{iKLg42wH5&fr1bq%DhgD~oUe1&qu&Ff2t#zC$N6>@_%8ec@R76uqQ4pyjs#v@Za42=Hk~;8abMk-(mD4q?cuB3sqtG&<d7g_5##8tQuUf1pVfq40ZwWJ>y%oiDef_A-DxsVHK!9z{DY;Sp)~uT!F$WBfOSn9|#36sN3~)$}<7e?$F#xPo0u@yzm<FM;KLN;cMkUaQr3;4g@*n>{`~nbl5)48B!QMluu7njL3JLU}r>GI4B3FbZic*ZV=#+dq$i(sfvRO6|1}0b==`PNl*!CUR*=A7emg)D<>QSLfJ-RZ<^^)N3+VTHGj4kOiC3U9XeD4dVB3;0qauujy#>+gbbwzHG!RzT#rbPl$Cgg1ht#-8)lob!6g3FXl!vtYl&{_ki_C%|}6*-f58g+F(*=EYYOg|b`usD5c?ik->7?>TE4gA^huft-lvF%U&`k@Vo<iWws8q4a}PbF@s$K(+eVW5fMlmjnYw6{x-bwumXAWGTUM!u9VCI*!H)?)0NhM_qZ{F|$q9<u;?{_aVRuhUU?Jnl(3XE^RlAO%J8l$3AkIFb+)c0p9&>g|dE^rFU`aJvvn2^k0Wl-7*vn(+@zWnNVlp}_lC&J)b43qQcLzB>#FNo!mm1>6e!zZ8fr+l%@zXKOWJv^UZ;HVS(cltl?u+R{p2L9dj{I!Fq%>K~tLS+K9IFwGd!W5e#oRU}P%cAKFSeo)4Mv(O2_d9tP>5TO7VKA{}rGtoJ5%XBP_4D#8}c#HUzEYshFhY_ObZ=ag@o>%1`;L}dA^#K1@6Xx@4xoBNnhOI|nwa~MGk!*)NpN50UL|#D0J~WA~>32ZsIy#MhVso|WRGC!kjo6d=X{K8%uFf`6iuADr>^hN3W5LKh3UxP-4p9qIyu!1{JDu^^w+z%Fsh7Av&)pj4$`(Khj(6Xzro;;fS8)Xdq|wvbE2}!OA&XiciaWSA>8T>RTExG_DwCIQ5J0)q>Eum)j*jI_sCzAcx^!tO9iR{HtT6M{&3t69$;;B#(aqyE^j%)f@_z_y>h4vMsd83kR9hD-vS7fH%v9olu_aQj0QNfCwwO<UDQqofMllZzX*zdeg<6O)C6lEeu=vs$0O+Digv${lT}AhObRfQ32#@=tu~#J?9Q>F>pNy0dP+c3!m3O_TNV~!*8i()tS5*zWviPI3deh_&IP=~|OA18W(;jbV&pe_4jDYb;e?yUaUDt~{cF0DuJeTd_0e6h%Iu}N&0u{4VWCReVBw~mhAo_<=psjr+ct;ZN4f=_x_*%FQ;t%ckcXuL|yvRI!Me6gx-ca^lR^1N%W|2<tvc<lf`1Q_7Cy#s6=f+N@GtXNua*yGc&hU7p49AyY3U*0x7Z){`^zmF*u$#5w`BTqGnSx5_pE;dN5wKf0(Sn}M(m8(6sZQK{drAog#1eSHkh&U^)ufiVNZVi5(w@!!>9p#l>XUO_<e%X&ibi#_sUArLNef%C1Xg}}$?GQ*@;gMH_JhfkL4AVL68pcOnaMAnv{%`UxPdi=)RN1UVfrd3(`l_CIn?RN2|Dv1Te!rf1|D?S>Zsx_!sk7As%!6=vp8qJ<~AfbEExleJU+Pz$u7H3iaZ`>UZf{Xs$}1m0e1Qus;8HPmU2+`xWD;inm79!I}SPMt)H)&-@D~#j5?VMe7hK{9AOsgxh}silGV*p<Uqlk73g%1v`)dk;PU;Mz21_#lSyalM9N}ZRpfs9`mVYZ^I;A-Ej>Wv+)&Mc*)hfQOyRK9a605!O$I&|!r9y2)?Sl3@H~?d&>U?Q9#9=zfJ2h<m0fCjouaetRiE-YW(buvs~AC7i!1bPgK_p|SFO3tRPG?{16OOKmxQ=BHBtSDSM)aWMvvYF@0Wne-w9=JhwAm<?UTW<@WvkB2$P%b9Jt3H@W~CNqFz&2*PR#(5u9S|8&dYQ!wjTg036(YFlRSzOz&2ts)Mc)cwU<}jDPIvv_qHbgz39|G(<V7msb=zPAswgZZS4Rv2(AAHz}uPF5Vn?pn=27hGHbrP-VGJt}fA0q<o;bB<i>%g}hUCloWXyd15I-p@xYd8zG^TfZXr<0J5%vuR?mRsNw<lNSrdw3VPXCAl5`3FUXa5(az}FW1h+{dcaBQJq3!b*1J#Sr@bt0o>M~mX?AQ37$r9NGeBL}otVz!evs;*{a||}RBsKqtqQ4(Hk4cN-QV;?r}sjqH+miMW9c#Kxs1FK9b}32iyCgo&Z)0I%DAt#AJKB1Q%Y>a>f9}t#CN{G*ED#to<0{pdA&1*=eIlmjJjG8Utl1D4A*o89Ap}InBX~h%MPK9+bC6EUFlrOa!o)(%U$VMI#5n8@ZFrBdCir4P=X8L0>x*CGDRZHI)@b?^37@1L3itj7Ry8iBB6W(NRE^9G;SjEj`8!4k$UGED_>s5vJs<L0a+$V2Px}>NPQdTW{~(($R^2^63J!8ICq^ZNiMFk*Q?-Sm?&D0HYAfkG;&fhD)!_jQG+A);=w<S+)OW}DwGQPWw^vOVv51ya1<3Jq=N9N9!0^rl{_(MFz`)Dj9WL4%MsP4FG1ZOQ{<I|mMK<jFih!Bbmab9?CE&q(G^=uo869ylMiw_0D&N@=&J>{!HT<tWy<Nq9;DIUg#95{9`&huGTJVo#((|TzhZQ6MkId>*)<{lSOL{R++c8cTiwxHNfyDtD&yD0Y?CAZ=QkiST~B-5hS*2sW_6#COXC6cTFoq=%?u>Ns!B%GbwBqPRgZo%L2rxB-pQ^{_4%+4zuYC;^K@tQlJzM-6X-mwo0YX$C_cjy^ln_-v)ugM=%TRpxpGFqX$v_psD-zMfo>r5+hUf$$bW&Z_s5kUiiar2)RF;FmON(spw^I+HUqSr)N>a=Fu~C<Jo9l|s6^{JbRk4N#^gr!9K-GCxgeq+P9(_Hx7>~l9O`+2dv(quKLKimgI7j-`yliQQeVW=<Zcn54k`U*hA_-yKThu-oAHMeAk~{bQ&*$8enuTb$P(Yt5_c4dXv9Loc|L89^D+3MPE;VN<c~M-DFyo$qG+aOHtq_$Lc}3$O9qMyn!`9k;EY=lNrejNE`o_cOYP&N;6!J1W9HLH`x%Wlbx6Bu%UyIXL1-H4hLx<L>2G@`XAmEtHHHEx(x~sGnNuE2?uGU?Yw0itF0%%BR_H@jjK%3>wRQ&@-;Zo7IAHLYlJpASFq%hX-iYUH!o*kFYGc<c{fdgqD;@nKC3Ec|KH@EZZL!1&*20`Nk64H`=-=@f`1g>K2Dx;eT;8Pwy$IVKW>9I;{Rz8t!@ZO;XI`fkLlaQTRF$X5$K;vfIHH-=JNMC=PAOKVy)!7J=8V;2L0O*+Z(Ae>ReR5*tZdXkmVPh*!ztZP90b5T(BVtLz@m%}Y(wc<6u~g1BbzFnJJR1kR*7nE7F5|5)0yVO`CTkb-#V6#!*nKt+fO??&MI>@9?LWmVLBL(peq6&jGOa`0k8bhnu?vlRWf&MBKcg=QK-&i>4eThXPGvY?HH)m%5)YT%7DFf7TxqvVKHv{YD{VGch2cntvDT=)0x?5+8}8m>*q_A6K}Ct<^Fu^PsyIo;G*|%DcE2MV0I0bFE8IBD8ezul9!hLmI*Z-W}nc|*djD=VU?6X37N`+0tU|{sn@vNgUzfg(+}dG1ZGr`P2;3zdCG{i0(ySRWgV@c1LzuL^H3=Rpt<wMox8zC8B_?*DDX;0zvkrGzvMMf@om5HB~&j<81QYg<a!F~^CL&qRd<|h39Zz}l`eR+^DK>Z7iAWT&7}*^!5E(h$-z_jN(=|uI98<@IzbXGJ(^fV02&UN*n*;l=cv|<qC?{yt$JCOjIuR{^dLMG?||e_)bOwS0u1Ip*DVA)6U4i<;N$n@xMhgr8&8^eBIbBCwljtfkAQ$l(s3^B7DtlpmUCTV0e@)W#tYF-JW^(B%^gE#78v4wc~|GtHVktwn}H*nipr2wr?vAN>LO<Z5VLa?ypTpVj?G>O%704PiLW(KBOZ%surgJR<lBn|ZAa)q7^L_Tb2%zy3#EYuqAJXTPZL9$A(QCA&ToKY7H<h*q%4)l&a|d=b{R!+gUfZl35P*-u=B+7Mk7?%<T5edF8F^ub1I$uB*;Pxh`i$YiiyWfEUc--AB5XcA?zTCz3LPFiyWdG9^agoAl*fQxL<t6oC&LDFf8(oYSqMI<jub;BZ`-etQb5e>&Qh=K4gF*0lk%xQ?}P<8?1YChg{{iC`&&-^x5Xo^M&&-LK;&i$3I>@>t)_JBmyxekj_*09>gNgQ|5N1p$iz5C1QTrEAq2(61&j?tiYCW!pjqu<|DZ33DJsd*}!c0`_yq~5v#oklbvK5ojUZNJAtaJb0icI=tF29txZU_nntDWR9vG0@ixky0*Gs-5NRkvK5>7I+D1*$#COl!lZ}iMUslrww?kNw2_Dl?&o81g8(2vAQEY{re@?bsU|c=zyh6fe1AQ1TMV7iT$&I!=sx;D?JP;QJEhrGqA9jWKGZ5Z9i~{gUpyt_>Zc03wD(>AjB(_WI4r0|aj&9B|Z?Y0+0yQ}ZoLGAeJ*cdtGV73WNpv)k@_c>;;*_fCU4D{K;@6FUWKn`XJbJQt{+AGZLs9(3w7pEggsVInW=+;H`i0$V3JcTvq7G}GHF!RcODQ!qALXy0r+}Z;?bZ;+C~)<`SQB%5?a|{=Zu|U^EZSziD2^(uST~2my{p~Mci|N1v`)nJPM6%I=4)gkW0{EiNA0xK7;_T@=8x3vtsDXScRmtMO#1eldMv0XUgGfICxJtAX*U0EY_LVeB*#YfW3m^tU+*>e<m$x63PLAWK(?Asf#b+dL4@36qayL_B_<WT*QlZdQ!NXg^{Hj_)>Y);e8YXqF0gdP>?dxpGHgO-F<3D_AXYAL@@uHF0Vc?IBZEBpZ+E<*4yyR1QB=nL!&Qyl>u<l>awoTT?NTz5;p=#4aPcAsIyf+ckq}FMZME@4Pq7YO%EiBWe$eVY<N3*NC<D-)M@W4*2Nc|RJ2OvI)l+VOG~%chPY6{4njrxdt9I6xyebaK9r)btNkceHRwZCT2Pm3a^d+h_`07AXGQ^NNu*23X<{lu(zQ&<YBeqG^A^_VDqA_*867Ao3qhgaGBTmcj25O$L5C|ZKB1C2ftN|pw=DXrLqUVVuwO6ruIamyVO}Q<PWI+Dq_?5Tpk}J1uC=!j5;K?@pQ6Yo~ZQ2319yqf}s(m0jhYd$c{<LqBL0Zz>8J4ML%`zRt2%_Y~2;ObU=}9HVrvW#2Ry=?^T*dOM@SEojM}5nSILOE$416WvAd*=?dFHvHo{TD<{%X608-Oj1Q8w<J+(<g?(E~E~@ZdQxQ5+dOYny$y!)VGGEx_|%RBojxd04YScYC1-RIk-V@T=}_@@<khvg^G&+xvAOR71J~C2OFe(+zHsZrA^x$f%x}g^-5K5l6Yd*<k$#0wfAf_7{n>2kLC~8UT4kjEyEQ51@8s&8CKk%f7BJc64DGCN8UNS>IsV-l5+*Qzb5e!a4R5M;|<9Fg|}L2nExG3(&~;jf_<Rd=9DEw@m;EZ@gGI<XL{>K~<Tq&+bqmz;JH%q&n)hYRNY?{{wNh$#bw7$`a>h=(U101$hENegU3tp2{V&pj2=F6A9L2nTinI{P?py5s<mA)g>|V=dCOr!SZxopa~3;8EhYG*Q(`GO;Q+swdCVECz3sUT%4dhtk!vp6jb|XGorle7dIuNZ6sQmigj#?lE-tr%shIT#5@27a$8kyLX8AN&;=r3{5gIh$Y`e78}Vzml@vSM2pRDSMB1n$7a#8(^^<Ik%oBt~6mmpS+V7W-@A=Kqy7)r{fh)S-0uDSY0ZYj2@e+x~26yao#~Gw=K(n@s%8R?%3v^mp^128mp2pt(d$^_LTxPi0;N;DEJXdmirzA_iZI&VHuy1;gM|DY`v5NvQ{a%ilmldmdlE4dtmU)RBk;G}k`kV9diu8rW>wdE@bXNbIPoY3yZFfN{=65F|x?^(_it}`u^jE>}J_|FMvT!hi3Vo)JUL?G#D-{zy2$1CuYQfK&5LtA71^_ApAss~T^mbXy<(aN=XAuMX{w1prF{~nyES7u{=|$!3l$C{NRso0k!`(at+{^&4PTo<}EKxCORc*KtE>X9hV(-DdK9@(vN~_7{D}bBQV@>U?Q+Sr`Y(tJdk9`2+rc@<gWSkRpl^}`aIq(G|5A_kv+P4qCFmjJTZu=IL(wpLFASJWJkep^{@G#ZhQV9RM;mRn9XDcm^>((D4l`<7%R5sl1=_tjq<Peo!T%aFQf|inX>@z6*b)1sl?AyGa-I;PixM$u_5LUt?3xE65$uP+4zq;p=bQE})bN1JSqNgaONvNOwF3Hz>r}Cj={32D>)$UW!9I-*@XkFGb;oHuVR0<(wdw8sSa@N#<#D`kM)s6DjzH6gX8-Y(kAI?+4j@<<f%ihf>ZchDBOGgg#p|%%G1eH7m&DNBnZrR#N9K{y_%0TwIRRQ|lW}IUn@43Ts+88Sgoz`c30LooI@Zqnt*Z{zdk+!8~-a~(g-kM{Kzg?BlRF%sXd~3)Ukv!zZt=QX`;3?xDZy*8kI+KnDRvjytvSAYEEnTYD768e9dgj;l6}-C2xh&1qhb}40RGgdL5>LEe<f=vD^esCzLZZI1)H^Da+6O81%M4^+R+dS*9_R8yD)nB(!M*R}lwjAblYYx~b6OK7vESj;AC-Jpv2-wReLEq2`*BkNG@`zDNa7RsRZBt&M_9`_lc<B+wCJ+M=S-iBX25u{ZiPRk{tw{Edq(!&4*@EL+pmd|2GcNGX9PM_H}{7vaT#`7gN?EKz?F1un|2IKZpAx$7dzn#&6|ymvE>3VXTRa{`|$F>9L~!2SDK&&&au&ec`8D1@;`t%&i}f#O(NxdwN?9l*+IkTAMb?9E9HVirdqRNaM|;6n=zE2f<J~j+KGz4g})DPDfHgH+-14=<Y3hZ|4P&szAR5IN!WtTOgH<HahR^e?FUcYt)qa_);@U{exr8Kq>*z0rjKV864H5ho*CkZW*&_faaFPJ*rtweB+LeACv73Q4oU0w_)<*6IB!wX)pRt1yE^5iv6jWq8$AGhs7pwj6pM%^8au%QgO^k}i=vqMBpgl~D+|^1Et2?V5(9U3j^K-}o;S-EW>xBzv9gDm;3g;UsNTc2NPipb8)d6LB2vGzmlqR&j%q<A1|%`vSOXTqbThL2m}-2E)#DeKDqAEO<+UN&7#4x*0kVOtE@$+KW6uzVC?qQo!>k*711E8)6l}3UVUy23s$M-31BioQK`8V&+cFiX&m(s#vKF?x$6cccjNG8JvikY>frJTX#X^%F;rc<9ilg%6Q29%2J3s?Q%><9vK!scRpr0_&rYe$sp_e<6BClr_8?pMMokVHmOyUbGdVotP96;b#6QTHU#7%txk(4nkvfpwa7K%UaAEKHb02%&^NZb#@L8X4)^y6lE(G)u26w*oH=q{F6C1>%y^wLd#fB~;{8<87`ge}>*cW%IPC?ao&#Kz}Ct|0RoATxtB4rlCT%h?dl(ewEX%+Xc(H+x!gpU>{S3;4{X_b?8vTXOpCUergRPCdP^;K1Ke>k^CxEOqz{lMw9z=R@C?5B{y$++LTO*F_TjX}bUAn^!F-{9^l}d1-1{mDd!kTEReCLojvG$8d*W7?x$jbTFCcPj2h2!<ORQ5v@|%&>wxa9-LzT)wWe;$%!~r+$4ocoG{dx*veH!{moD5RA*?m(2E6v;jS)~!AZ==7fnV7a^MA|gJ<ilB47NTqG~2p38H#Avo7RPmW79K(tFEuu|L=c=<8-||E+V4@V2s9&4M-xNpeM53wGity%?)W5nmfBw-jX(Cfg*@LWF2c#n(fCdVINyG}kVVMf`|7B@?}6r)}@RVBg>Pl&k}4+Sn*f;E*_NFw7x_8D^LP{Xt%WKhRS99F$yZw62J|UEFObpx+2v{Y|tr`WttNe*7QT0*%K#0%%daipuWp-kH){CL)p#1|@<q#zdHT0bBx}0%`*BAC*I+c<q!b?kC0a>-#6pk4rmMQv+bBgt@|7WwlU-D3#SV$A{CG(4SIjE$pngDqUafn0kJ~>~VGatn%Gqb)#wna__gLJ?E?rXd&9B<)z;EH`ZFW|FhImRtzP&#<x0cOzWm%4p|%8d8fa{*Bg6%r<9e|VGCD$<H!3Q=SAn^#(rn?j*HgmORB`OBnQPCOeId?tSBi7Z8ED(B~Nz)p1oqFNab{mdb<=QW6uUb0?PKWP}T64Q{q#75?)gQNFvG6<DR~!k2OXv#L&7s-K+Og+0~X(Kw!v8)s)K`3Lk?pbRScs16P8Si+^3JUnYNx-aYDeIa^d~&%#7J?>=?2-E}p}-TA-~t5KL(CvU0e?3b|1r#^Ue%nf0W+$f`3X_GbJCVQJ&YPz%OJ-sPLY06HXtiezWr(?aw!amvhX=mH7&y+U`oV>3;Oxs>tue)a}IL7KuRp`UdAqj*K@xcHR8;}hTNJSE(Or}ASX=u>bG<N2^Gxt>UDv_K*HLH0pI}C<e66HuakFegcet8b-Y^OlR;zR0iL{Y892W=kCn(kNX?oo=L4yC;Ch56;Ke4p}CDfh&K``tFxU`r{TpLzJT@6}MQKhODv9b%V4>$(<2DF?eoL*b174>_4i6;10Y)bcfz8Ba!hj(EC8)38P)=ZxwSR93RGwUJ|Xikah-!~8E=RpeHIsSt4@(YjhPmzHb$PU}!|Mxz!z9Fp(p__4S5NCQCz2soHHMl>l)63Kd`OufzhXUs|=5}%0YawVvF!3(qeo0SDEh8I-Kl?16g#ykkk0wo;yVg1gBPQRbhlLy-&*5)i26?#BhH#ov{AszS@ENBgSC13XE^Ql+1qpi6aE$pIx$qtres-wY10K`=!Dp89*x~<%KoF}P_L?mk6G??M64YnM0Zsu)RK-OL|%7s!wo(?G-1l;L^>h9c~sm|RX@&er-xd0Q@C{1fQHH{{6(k<sK<WipON`e?RR91<FW5S6%l?*@Sxs*z$6H7N|LQRnSD(R(Ei+OsxN^A5L91vU|eh~2e{?v3kJG#H?$F=&WkE?2f`mbvL%Q-uC+N7v|KGY}2S#g;7aNYtm$kd^g%whl*N*K9dBK=%2PQ)2(<^THhPiTr<49oPv=T=r$kdHBb|3{@Qod|ghvxR*a4Ux!ElRO;}y_nJgIvqRqwB5$OvTAXDtMxX$?w?{2{TSSTwiqskS0$BHJ|3ZRp?2>OfYyE8TA{_u+gP%wvQ<uPlq}qforqNgE_CHiA0HAB!C|jgAt6MBv;gS8hiu@04JJZ_cqs3QMK?%;3m$5)EK|QQ!?pI%qEkq~MtKB3rUq#-xBx>%k;td=C}-^%VNnhbj(9b=GAxh}pg?`Vl*0iEX2%N{u=r3pECw7z4v#v+MF%Em&?1ElV2E&m$-^UdcwiPB)H;C&Hc&HE5W)?n{IG}84h7S}Wlfz-`Rny063lgv^1?VrB6T>qIFShBJ{~O72)VSAiwexSlPfyrgbEA`iRHu!re(#gtc*}tuzn2IrxO|@D%~S~Uhl0d<zZNd&`4~JS+8{Z)8Fs)>)xl6^;o|@)6XP4Oqu2m6PpnrAsr(+#`!U2$Mm3H6T<R~g<YpKQ=w6%GS_|dlc~LPUlcjN>lSfy5qEP;Ev}nZYsM_pxjTnUky1>x7`QIySH-y5!DH1DkH$!-t>#Xp*g&G}W-+_k`$5a5m)cqNH*OyBEtU8_?Kn*%KpHqv%2qzQKXS)YacB$<wH#;Sd4W?wNKyi)gfrX26;6rbI8MoRIREZj>uxP2r+DBYMw`TN%_OT_MMB2>w@6LOqIMpoQGPK(3K#~-;6PEiW$M2%3JTTFy_O-v*)z>V<hqK|xyE$W7{(drAco0OgFoE6Wvyt<SrrTynio{U%!xd~Pv?yGUw*7q##lKV`jo;FgF5d(HPQ!S&N<_JP?fWGb@l#R;il93qV<mToL}YN`SpXzIp>$`DFLDvxSM)6=!MfQq#M@0b{BRb-l#g8hnMtZyOd4yM%s-E>wm;%hcLykQJsA^KD>KhZyMj@5WSDKlrGy+SMPiL#&zm*PWtqnq%c<OOB|Qc-@Am|wKiynlpAa}?8bbz(dKXdKRkaopS&_ga51m!tYG@#zP0&8&f2l@pjSS=j^%CV9Jbx{#+(zj$HEuI(EYov^mDtWt_-V`P?P11Yb_;vyyDky5i09A!YHBZkiJj{V%$|BM&G-r8e^R^rDFD&qj#p<(9QMu?ph-fX+(Cy#N`)!Lz@=}im>JSiNzEr*LxLLzcNNS`7#wHM4pJH!g*L!T$_oNQq4~d^)QKkCi**$en;7%oJRPtY*(S~Z^z>eXMtL!#F3O(%&1Hj<xS_y*<~=Jk~dagon2Zm>;I}WU{xIG&G|*DG^b++t?#qLohB!g8^V%FrCWt^T|&LT7@ec?F;QaKNPAF+gAf!LsY@owa-<U&2^(cbFRp08O8If9b}gE?snzSO@?rkWctSdH6LW&ilM@+D!LU4tRoET!fn1t}g#}b%Bj|Yvs064Z$O>s!dY}~Equ0?3w1|)nxmLW8O9ccecmO=0M!I3?d;BmrI67V=gopz+BATN+LWr0g+aV<LSGc%Lm{-`>$d>_iNN)R3dIm|L!jK#SsWx*+N2A?6HX4z5#_|Zog#rZ%5mj}n3QQ9Pt=B}E`TQd9D-SKqFF862tWB$RSq~;fsZpA{Yl~xc-JO!oOQ@vtq}C-lqr4ig>$*rN1I}Uhy5xxF#FNu8R&G!3=RCGNkEb1dESmRx@-)fRW(E|UL;}@%nSdP6$|!zyO=sTk?JpGylMp(GH4kRjDP<$GMzKyJMbD&;tFMZadhai#Pg41p+P3d|%35cIW%Y{Zj8Ey?O_L~qK2L)g<wh%2#ktW#TQ+`_to5tt`42XEj>Xfx|H|)tKHn`KD{ZI#!_P;Wd~8*Dy!uObuV%^YeDH*oKCC+bU*hma5+$J{QBN|VK)Nl+!qTE+Xr&xzNNUR?nJtf^S~$Gm@W~H;KAAfGZTZQ3T%8)Y$k(gZ<Z_)j;}NMM(P?_W)U^CUO>Mo=DK(zwQnDr`Yg{HBh5O%oIrFmX_-WbFyqOtsB#z1Cm#p%MwL4J3dCY+PW6d&Pw1_l*rbKn~Oy=4}*G<w~J1lE5?w5rND~md2>-6bk?u3^oQkqHkqkJZpLd#%=mC<mXu~Pn*5oK==Va=H+9h0%#rY4I{fZ@W!^yo}@E;?oZ+bXZT_v|W1W({?$<0KNbDCCtwJWQCNKxCn=0;wseH2I1p1r!OBFaR7HkO;)#crX}@rfC|fACy6eQ_4@o2m_X=Km}wF3_0QmGYFJ{ff<Z6NB}|iKGQVr74ExSE=={V20a=h07`>gjh<>x7BbM-uAc;hjC9mZ-7P^Ve8$lx>oWjRm$<941<oY-Ktb>2cE)DZMwG2c9Ke!AM61dOjZ5~#P-Vha;n!>F!2C&*u$N{EqVk>!cqqDV@knc-1M)~D3$%aLs84LOxa7?VUXKl>Ybqu`zr1i2o}O^-#Bm`@2v`hlIz3SapcH<W!(TR>w?mSJZs2#3w}-mt6`@@-t*(wPKv7r=G6IMCTA2C;GD7J$mnmh{0wY}j_#Fp=&H>~TlQ^Lz?lE*gbO-rJCVM)F#Q2qk2P+y*3UVhXsANw~g_X32Wo<a<o%2u1r5K+S-vlpv|8ij2_>)l)JPS>%EJ{t_>c1-=H;T!j&YsK}C|{iMAUph2_@Yk_!r3xV4rS`}fWAuiueq-B?_)+wqc7!BbgA*N>RYCT#ADm(ydJwq*2Ie^>CMQ`=#(z~DwgmR*wLJtbqUMk68zKO>+Fbu>iuF?>Suz0zvpr%b=!;RtvZuoGc!4Mm?p6HfZK3ca<pGCS&cVw6V(o+YB*wSw%_M}4U1-2cAtilf$h~6xjhB1OQtb4vClju$;MUj+Gq>w!8T5I96aw?LH1i$o&q44Oo|bR)SK*+L=S3I+Gz0c?bA@%{1_#W>Yf(l2qADW{h;|klqH}$#XQ+)n=+?H6VR~Iwvh;l&p{{#>s@e?-*k5@Jeq^GHd1?50zA=~Oyhy}tyg8u+A)?^ZUP}mXLkHIq(iRHow<S2!!f(H(tEeLEKrTvmL0OueM8J3DJ9~YMrEDDRc#}^+rou4{zz)>ja5wJKv>4yZOC>p3t5LKL;QGpgmo@nJ?ICK#M5Wp$^Q3+-{pm;&}Ew4T$EH^bq8pC%nkw&t4*7qAxq}$^?pK#qT`|a$aXQ+8}J(dlEur6bg^n85Vt~}g1I#T(RdRJe6)K+zX`f-XeG`|3SNBqV9f!?_gcDvv&rAq#J8d>g6Bgo-2M}UX4|{99*{#fWXF@jJSFF}L3Qvh7F@>E%mLi1EYt|&L~*F`Zn$xbv2Ah+mpQn$H*>vwbIF74k3w4ut6g@i`H&~_m`N9MY`_gL=TZwt4CB{(>Af7M+_pGa=LSlHO;9UcBbTO9duFPNpPR4jETzcF$hK48ResV7Zyy1sH@|y{0Q2w~`Qm``x>={XKV}0F^3m2;0+iyxX3_lq$A*V00yE%~^cbIxmkN@>wwSKORs0=u?iw^vdJp*olcYyhtflJ!rA1{;QmjGZfZR#wSf$-VLy*eVk0*D0o#c2@LP`lh6jA0;Ec{6k|56;wHk}*75n*2nW*9im2L+!B;HaVv`1SzoZ~|&S7D$S?hgOvf532BCNWzKE6I|RW0fA2_uXn-oOo2fFV`@l$;|}7q+ZDl0oe(1JU}^w{p0l~TBp6lOmgqWsyWk)4c^y--kGE(N)+Mv$glM4<mf0VJ0&`;Jiw&blfB3<ohw77*ks46{4b;?%YZUhzEx+r2M?4k4;98cu7@}=Ev}jcq+}a=yO9|2CsW2mlRV*C`Ljk~SDP{^KqOiNH_)c^4RL*nMrTAGZ9M**(1+`5+JXWkLQ~Y)$II^hm^H#yH5fAGqTwIvGVcNpL^-9-;brY9`B-;}_P4h;VO!h{m7NMYt#(MfyFP-E?FN7i6tY^Y+(na|=(Xe=oo`G0IJ<g&?W1RRTH{f>%>!~I8HHF<O0nxbN#{xPY(maPfqNmwpuj^&>&O`-`F<`2vc)`>-zw_sCnkTGb?tcvI=nF2Fcf$RMswJKA+y0`#jO_ZJj=}5Gc@<@{C!a`;w|)9!wbO9|DQc2I<Ms>UTDDPKX$ThhCWsBSN;^1`oJYDP$6&F%QgqlWj@>Ka5%Fe_NdD=Kxt6sTiTp4Zt#OqTqUN)vRzti87a?4>o`x?e)IsF9r}sx5;41n{G;N}4IF1vo#HW09nyv*CWFWNMR48~(uE!9br0{JPj)bS&38e9H!b>sY*1JmXz&ywB7Y{oA;~}F^g89Q$V=E-7dG=fjcB7HIQsiBblB6)&BvjP@hT0Xr7S%}Cn3kYEbVd^V=AXbksFewM^nAM2BHN*Fv>+-p4dRiUcb{FWrG-|C9<(EJ#?O>G<%j_afd<=HgCm46rBxClW14uzZPA$p1G=sZL8@B@b^P!EeB1=A;j~^DulUf$zjYna3ddAzD4=s4B5J9b6`ymj?RPD^$P09XC_J@9xl7UUuY(arpwJc-p?7hM)dH}0aV`*CF)9*&SOu{RLrGNPyeOK3*e!&wS%gC&fhA@ra7i#WGZgUF(Wu(7RyGAStg|D9XB?9FS)=Cm%drN>%Tro`LPHQvky67GY<xg<1C_eNEG|xDl1>H4__-DU(^V<Oa3ik7m&sPGMEd!-F>|Rb+B|z#YE>D(5f)Z3dgbBQqsnLa+UgY~51M;9BvT--H&vWp`07W|LL7MOf|10S+jvNC^V;2JY&g`}XHsBBy7R(1M@o@goZSbj*<otI#!%J-z1CE>>P%l%LmSE{1fs=#5UwEgCl3+Zs^^`EL<@o38qxd)n7O)`0xXgj7*3N+C+wr5sHjX<`u#HC37BFb21RoY<_ZrytuiPb|DOqc3!7h!gq;sKO@bU!a`={RyZ6Ssjsdo%n6xUE2VK-FmA**h<K`-n7v9S%O=%|!-*PX&<R%aAPEpVO_M7&w;#jl10G|nJC5(y}EBr5wTSGnst+~iTQ7@V#Y<zepk&J=0%&W!ypt)Ozg=Y+{pd6(cf6WB?91B(#w5v0mtVTqK?r{r7+bkXDM>+?TrP+`itECjN8rdzV=RXE<@~wHn(-EI^xI}hHheeGuh;z!Lxu}BKO`C_3R7EQNCc?@wb34fi4{ugTrNH$!CaC2M{S$l`>8&Nje%k=0n)D1VxKc!1SsD4Qh^SLdTSKh(PO@BG8K$UU;e`+DzEqK7)iLt}q2o~UCCPWNmWGiAmW#vdD}QYd`W+d3Wuznapl+I-QsJ$?=aIJHpfTHJfD#q$djP_qFdQCs8~1QkG?a%BY#l2jgFGq%QkCQo$<Uj2K!HW9Rd;&$R=Tz<YQ))6J_e5@s5A1C#bE^z{UcT>Z+6w3ygz$jDOrA5X#O|FWWqiR#Lcgd>UH`Ky_Lw-y0cTH0Df51KKQ{%z3}5p0j6AlY4I@geDgB`Ys$O92NKP{PsK6DgVV@1F0S97aM?DfH={^2wfaw(e%QOA`h>?d>F_~e-q>pnAJ%LPdi}6f!rfeMLNTZvB;-%T$Sv3+V0oBJ@+U6%P9V|8jq)SLA7u|X8il9KNf2mQ+STf*3Sa2_{9-JHiyAx<jIvWPgO|w9Aul3rv=vm{#bCWYobgXesFPeEsOn}Bd;fS$Hy(`Cbq~0S!3-XD0YxWMKhfGQYk$hz8dV6gpB(m>R%9qvucfGiS6ya_NJoJ_^=4Z_MGt3v-ZiBJzekP6_|;<_Vf->h(3EITys&VKOLua2zX^iK8N??jk8LaOF6f5ZL|#RB?x=;-O0U^E5j<H_iobzlk`s-isC@h>(-5#(Q}V1aV!e2_AY4&_$aXM4u!Kjj<R_3A!&vbwG?Y1Y{!MkC|K6sGe59Igj+!1}5Nn%h#?1(FvZUINGE`<Q<{Z2!3J3F`#TVfTKhSFxCyyAKs&BoP_z8`T$Yf`^yH2d%hq{^2cu{0|@tCUX`^FeO9l`-8g;7I6|Iz+|W?&KN|LLbnj&Mp&yh~3gM|wWCx0PpmSD^VV;ade>-Si6CbH++Jci_mR(BYXu6vtq)N+5DlFa%IIq#mN#3}v-HtX^Donr-Lq-q=gMbcA{heTe;%B9lNC<er^uKK#&}V^jYj63SeCV-$QpP9?mQlr)^FLGF5!fLh!U{^O>Yc|?;aD8aK_v$ob>${dl)DU!5O=PsY9N{g*-Sc*9Np#FyJPs6lc_Flxf6s)q5IvCl4pE--%7bPvtM$xtHjAjal)Cf?s&~C^}L=Do=fwBGh?$V3S_u@#4_d*Y+(cqXVNqstA@DH3LR+J8~3&3BET66UlFT7Rxg}N2M5CXYti=~%z%AklqJRp%hp8>p6=<i8H8x7kb(>G)Wn?z_JE@INM-x1O6?WYd3)lnp^gUC-xNnz_lUZAPpme9u5Y5Vz9z~;Cvc_P7;v0$g>Ir>LPY7er%|DD#QOxPB>Jnb|*y!5|7=lZ~N31HJMG3V-)ky}K`%Mi7n9aS9}IP*9KUGx!;O&%m-FSPZl;4x-SYXHDXI1w%)bQv~=!Gt5bi>PiRxDAAsjU{4F&(aAvS=Dh)=86Vuj1yup_9#K82s!&>49kY3Lwa!p&Zh6shZYyPh@oRH>xsiR9(0Z=W6%E`jQXWT>>-?_txzotH(sx+?d2*WGPMFkoVv*_|ALd}z8e{{h+QPfEj##_9SO&Wo7X?|_)PouNOBfe!M|M47OZ#s$z4YRI=2};PI`+3n4~Q<w27CD>YI<2gH!>Q0xu$|A%r~3uQqUd19my|4eJII8td;x*H#7(74Nu=3K)tmKuPt2a@J`t;3khUIFRdb$p@swzC1Sg+X*vFz)1I%x!;+rs)IpRreV~FCm1ER_jWpf7s7Y4#qEn_@joo!4~x+~Y;ri&iOC;0TFItQ0o~oJpD4-gB(+(+J$~^DQwB7!t{bT-VB=!*Piu%>dV~`9t!zGLWe@O_HzA63w+bV&3^N3%-+i@8NdiMw=hRpCXvaE2fA|uaH#M;wzFK@#^d?F>WfxK0-|2EerEj^?v!##lWPZ#cR&@f;Q{zmMIf6jl0m#MY8d1!=VhamewP$=0qzV*2>iF~$(RKSZ><-VYhXFs^*Qeix0v}d1hlV!m*i<zXXB@Z0xJ0BNrAB}<&<_Ip+X;S4XA98i&_PmL5e+^l@NJ#XT|qJ10IJyJJ|LA$JVz|3v-VEX-~PKpxRUDA46WDs>5y`LE{_OuU&wMN_)*ukuW;aY(pkMucWl(OEEDeg&S^7=RKGV(iJ7_Yf{WWO@-<Nl1>zFx69zy$9wU{N0_IT0&%1j}bDWIfol+`k0j2yRop*wCx59YVql?MJS_$P6K$*)UALRTE${zcN&3lmQN$+U<Sk6x1=$l#rudTNj49B)KyI5i8zxzb^C#a(%5&utG=xv_v!couUKVUfE6ub^`tSe-BaGxk+J)$Bjr^`^%i2_9{$2b<G<DS}miE)7K)qN<ddj-XC9sB0hk`r*pvTL})ZFN41jn_sfsuS4*lS;g++AC)^mwjUPf8<(paBWA;g644iDuv`~mY8sio2iG`qf}oOu?9EC+qG$ai8#UNtLaK>oO2GO16S;XI0Zzswj^>V9^h9aBPwnEHd&9SP(t-)sQ5JQI=*34HXU9FWK4{{^I|AOG_?)$)K99Gm3<TexstS;`IPd>2dEZ`zW|XsX{ni(v{Um+M1S2#uW>-uV_x);l_*8Dyl^&DSeCQ$l3O>3F@0zR`dj+=v>bN3sOPKpgAjc#pHT$9h7w*nHWl?y8RAvtd8e_Z0d5H6zc$H-uh~&$*C{{XRJb3kTUr`KU+?drX&&asCCKMCMC+xnqA%0@FoRO1?H+6jD&iADDM%w7jN;0r%R(g<4Y?*!PzLQeA*fO{aIWr4w)_wTPjfsqGuQhypbbaTQbhsaNYw&+$WxZOHY8GXtVinl13q&=R`wk5RL&qne!2dEJ}_tRg9nZfbOptjP#0%EsCrAC4~H>4+DbGx|H8H`K-Lb3H`qZEF5wOek&q>X7WFEsGlvT?yEGICgbqPsUVJ%xxP_Q`7k4ksFTu{%0y=n|b-Z=wX2B}Lw8?X8Ms*b}%R4mjvMu>5w;c&>Sk#UZ6+2N}f8;x!`?&&M%?TMBn3C0kY=tk~W=f{60RpMzjGa;}-w2|$VflB4CCt#Xh!N0X<%qoW%0o@bh`9ib_-X0X`0`TOts#+3Qu9E8fEk#V#Q#RbD<;Cyfv74m99E~X3sG#mcED2&7zzJMs#uVaic$*izJ^YClg4#{Oy*8v_V_70`EC1LJleV2e~|BQWj;6g$9yunVr<dzZ{a*Ow%i#*0dH0~=xUB3Me+P@H3xJ9A--itCIP@dfUNtM+3)Ow4Yem4{a+@wX99pGmnr~QA-!KW8X-E5cW83?2>;9DjJOxzF02V}8@TaturfGRUO<TMFbpROKo7ynp!!n^bE7P3@h`>7iAL1nHJyG+nqES^1iK$&TFKlyW{o94P*4om@jve1tOjt`6J6$|sE2kafHg#8E4h(>!v0QB7AdW7rN$}VrTYL*{sS^&jX|mwFM|k#w6?k#w<JoRYE<VixHD{biN0}WH_lp1fdOw)v9crLmlA-$e;B%<(RuEMiE6Ei^R2Cb?x1FBlAlDG#j*sDB49Ll14%;3`CX!ub_3n>5vIg0UZTcu-(TXkGR}h+TNE_Uu-p0~_}~Lk%Fg=htwdQO$|*Go%VmVkSTxXP54okK_dicpQ1hT}WN)B)o1kgrD|83)w$Y4RKgbifZx|^T#^NiEnAZ2$Ryn?R6pkhx4O0un0lDEHP;t+%pR)6Lbe>i*J{q?DDg=bzsWfC~9}#Xu^eU}*ZnJQEA-G53-mB0P7@X$71NoXb(7Y(KE{+IJX*92Pi<qT+Y#2Sz0Ut&hCSmoXc%>wP<VLUbcgUn2_q6%{H1wC|DhUt$-l;<^s~QFq**h<s`9CW&2i!ZkyS@+c-56J(ZZ@0C`EA6kf`0B^+bw(xUEE-R2s6ZO;E+Ov;xiZ3>afEQYLpFMBYM>~4qUi<h!?r{B+CtfSbqABWTe1v1j2AtUY7omRG}18By2y53t=-oiaAxuOOhor^YIJ$7$3GyBzj7P=~qUrC222qh(#+22#@Z$E{=EO;(;fT;(-+iGsB4i=@;|Bi=$pPAi?PFffEoG=S<`}G6ZzNtcURTaIFEt1t8VrZt^I8P#~uJq!=9EqfpFWAH=7PDIu``a*K!9s7}*HArVAd^mAZnP?X&(&?EC6JL3H1D2-iEWP#Eh79`KbY=)hQo<n;TtGxyx+J2Ma?XS+N2SjRH9Xzbq_w=Z*sSsZbh_lWa$Cwe%R^+)&H@nZa&zS7NF5iWN7zpd|@E?(?IjL566U4M{C)^-(xF<P~*&*4$veO$+k?7r=URIL|0>HLwhz;tGJF4EF(t7<CSb3N*qtr8~8)-RZFkiMhgae?5x(bSQa8h7Kky=ICVl}D?=vOqYeIu$}Dg{e@QpRngLNW<Nr|swH6+POi<#{a~J}7KFlYso1ftBHE8m}qezF`iFzffZ%dU(}eN0F@pZAx$|C8VR<-!OlL^9k1gE8Io@WR0m+(JQJ|C<jeAESBNt;5b<|eN9?uXorU3sGw7sC~l+D1ok{RLW_}#>`tZY29Hr+v?aQWC7EZNp#eu?3wfcUDl`%PFzTK(VtaN$pRH_sJ}gEDB{#>u!3sJJ$H$`GQBC1;o|&Zqwn2U8-tG_pHB{jm<I(r^HW+{g0vFA~Yp2h&mbc~Ud$qZ8*&zmitP!Mv3<nitXRFFEq;qcLAwEko6CKrJ_lRN_INwf7Z-^=s2X8)DW&!M*-395ytHz9&6I}1xo*Sn9!_zlRBU-uk>zi;32Ne&BN7pTCJX$7>*Xs5x^CofqxzgYaw5*{Y{8H@g(D|Zbvu?{ag#p6RDOeD{%ROn!-Y?u~|5}0ZY%gzn$baJ-lWxt~e1i2n^LJ?=ps?xo|FD=O7%;tHLw~QIEi5syIoqNy4<rC)#A=T>&eqV_iuPS9iYCS(I*%@5f-x=XsCz{U25>u2(dSF15rPwi8~3Mn+Jqs<=eHPD1w;UhmH>OyLh<aDa%tR8Sf5E&SKtf_{lV)UK`HA5C%_71ZGuHW-dRF$vPTaPH7F@_PKHt)(2P8kL<7X*lzg^7pyi0ckYz(!v?GL&c`{Shc?abMFor>cz;9tP7a5e!t(9Ie{Q%{sEseB4j0Gzh-o<xbl>*irt5Fe1;4REl_)pP>6XPkTM3qwz?C+=KYUyfZGI9qzNKsZK53>jTJ!@nXaiK+LACi?M1L7k{qHD`Q{1NZ%KNd+xag$#!SgYU&pm=ROO-a2irJt%r?PmO|5OwST{qpf)<zHi;h=$(=y__qc#Y!&mi<?ChWQ!XPSYp=G!SDpJy4N5zC2F}H8jK#hmeAkupcDIi>=2vAqbLNZyze@DPLXulSl&6548|OWOQ2bl=cNkVPCzzf#!%N;+L=@gy~so&&LQ3xnS#3^UhBiFHg<4#ySa+<TvwDlvm&n=4V6057$gMw)C1ICgak+1E?%sxV;ZT~?A3Qgpn3yllTjyu;)I-L3La>Wnbx2H{BVw$;VM7#Vt);wt3vPjSNrGGJVZ45;u^<fdT_&!`FZrk`FN3-4~E0|W7N`m<rr%zDFIvuT?s3Rx3dEJzJ~s2GtsBKp6*QF<5RO2QAH0S^sr-&{oTC3I_c*=Oft8}K&!>iQZ`-iVLM?ZrJ^P(Q)E7sqA<j|53A|qF%h?;9uAhFw>%d<JX+rMJg_^$u^_hKbK%VPz9G|2)3#WERUxsH86J@K&V`mcdUd-Qm`bbl?9LAJ3^GE>XBZlQh0GhI&CDJ`V@T&2+Sz49R~M`f!kEbcD|Ntstd@)VLl_ek>pRup@G3zI{IOzl4i+V5E{!@sQeuoxS~lIT$#R(Bl-!>pLn@wXZdR7s(BT-L-P_$?Adlf&$C2OluvV<%pYpf7`0x9c7wcBBsn12OywGx|Hv&bWShfC?k4ptx<MCRgE*`r3<i$gimMI+={wN{l2YENU0>o0Zn}5aZ_pRagbC>wsUoOug8QXmy`d$4xYMrX6N!Gq}Pgg$Y)d{tc>IPl&U=V1o$gp_w{9|6~LfNnIC^_<xOPal6wZCyT9B$F^+&;kpJ?JpN2#}L-1;*~fJc{ii;7Wf1kOoGvxZ6ymUiCptF|$b0z~PeM?O%s0-ozz9Yxi$wow0i2#3_E`5zfR9M?6E&iG(mnGd#mQKNajs`2-PJFZ;AT@6c>2*L}upHzuuS2=aGgCu+l*Uqc~`?ze=g8S`q1jF}PmWjB(wNw*xBraBzWX|OvIqTR%C-36p(Gl=@`7uwLirvZFtdc`pC5`){D>iLJNzA$QaOnrPwZXs5vwiG(pu&X#bgsMC2=O7ol%5#Dj6}ja)9SWql6~3ieoMkx#LBW*PJHgf;ekAQ%$2I4gIOhZLbd(^eK9+%NVk{@;656l>ch1-<_Nld9V2pZNG21Samy$yP?-NnOv`abF5cd*jdzWuE?`a`@rCV!q!3AZUMwEae#KZqTl7B(YD(l(II|bUt%{qj2u2rC_6_Y<rB{_H>I89@RAyn2^I0nYBllYOwjeed+{&qOngM|z|A#t^rL<>gtD|+CrL*2veD7#odGGI9jX1G@Pn?kFDTvr1cYb_KAyyGYKp*CwNyiYmg$92T))8Xv}J;cW%+6>RG4c!Ld$>A3ud4WhpgWo8!RB^t~r|n>j_2A|on7TkEeY>mnoJj!=L{}pZw{E!OZHMz0r;vH$ID=QI4Bd>zg*~mezAgo4e#>i<jXa<mT$Bx<zDDmc&a=oM#y9C|CHazJVlO*`60Br>`7RN4MkyG{OD>C+`KFy1OO=BjuuF}@0+QT)vFw$${)aXP&HEKv=*l&Xl_Vw|{6rlHuBlB$>Ac+a2sP-$Wt?8teMjAWG}p8^EA-8|pJ)&DPkN?;>c<GP;_@fm0bXwgj?h$c_4Tr`)^_SodIQ6OSI+K6c7M2DGtW&e78|VnDK7{xUUy4Xf4h7>b4w{974RUqQ^;UAZA+-2L2n-rJbypwf2eTsnR}q!II5v&sb^fa>^pVXpCq;V_aM38v;VZ)ZAr3l%NP2VvCF4E7zjQ|XMw_#?J7WzU5FbL&7RBD^4aWU>^1@nKpZ^}vVopa;v4PW&?By6dj15zfMm(!og~rnMj4$`$>nA|kDW`z2bSWGhd7Rc<a6(@yoEs<<vTK4c{P@cX@x^!4n_D56SsLXGg-G^75fOg1N5!v*}<V*w>8S*ylK0H>dX%JyGAFeLLTevQJXL9u#^9SZ@S~>4(Mgt3Pvl}j9Iqk-uLw<pHY}NGeFn&!;0REAA!utnuNmc8xnp1W^9Y-+t3haWALq(caUNPId0u$>B!;Bbx;~^@Yy(_rR8~GeWkAy9+fn~ZFS|mB6}m2&45hG8nc5C%=2Crnf1rG5v`Fy<evnR&%M9$krlIlh=P15OUFGb&NFa)>X0VJ3h7$qOUeA8u^5dhF<dRkj!tb?F`LG+jDogJM)I>0xr(+PyUbOaNj3o3b50YDx$Y<VTtuNDOUhz#`A+>vp5Gw9q+-u2@+Y-VCjE?8gQh?IId9a&%~hlRCE6WMOCp*s2A$f+`8bd}J-IUo8+fJPHu#wE@a^<^uOS&;eV(iphEb#KwWyF$3jhhwmJNYtJ#``3NgeS{8eq(QjuiQ%#mo><fG~gu<*Y@}h+7Q2rfV_hy|nEB))Fzapv`9gtDDH2+GQ0HDcR)ZCn@_?p#cz<3^)j~wd|QkPK%3?efY2Q9IqglEs`3hyIsP78&z3^wM?oex)&3-9`LRiToXH@CnFX&jGtGP2_nM%gK=VQpH-YG3h{^ME#~XZbxf*ULdme|B5U#+j9@K2p{4*)L@lH!16-*NYk6YM{FB?P<=tE@n(X11Hi@Qv^RA>4)3VDB7PIwY-I2D_z1ZpmgZ9DbC81{b379Ok8J$MP?-2jbU=kZv^m1^ltAJl;SKwjMzRu8~Q*6&;pLVBYQr=Z-|FI#z24e&hl6Wk<2H}O5pr>_!<yQNgbC$KZETt*hSa{eFnSGdGy5zgM9H9A0`9U61KTCdNB$RP0n+D)ws^Wa*@?rK!NUd5MS%Z_MjjxIjL3hH3gdRgHBl%}C)D)f;KjH$DVDGI)4zMxfYi(SSq4}p-ksH#lNub75&R2IP29RE4WuMYTv}^Ee-+_W@lah6FNn(0u<k2}Z`DEwm>zdrcaOzIfka-ez>dA`)XJC&zeG<CC22%<kFkCzF3bVNy8eNkkiddZV_b8YK9ooZ$CUpzh&k?$7QA&@P&Uk$Cvj(NTU;~syp3ZqUTmd?TB|<823ghe&s{DasL56M7_T6%$I!r2@f3gn@$y1K1M5sTQAtW3r@^rP&=HK#8S-ORV*g=WknlE`Gf!-@R>RQ7v?dy5(sBMLsv`B(q73^~~FUUzsTwMj6g*g|3-)XHzH}rgH|GR|6D}iNj8gq$rR>;I>8ARcbem8fUgTYQWT$<P2Z~qORyo9{PsdRBDfZPL?7n5C!FdG6_-4^1S0353auxqAU>11rwa`^5}$}zWQE5$gsJkF-#B*s!@5YWna(5_b9``X{XmI0<pQWXQBV6#$dc`Rex-=`?Yn^F^7t>*;XLUQb=j7onu*Y1{8KP<c2+2Eu|peJIX5gM_*VMGgoR$(a>-xUCa{iF*(k$M~uXe#2tN&@eM6%KpyZ<TE@rrqNdngzU!Fbh>vz+f8lXqz|%G^A85dti%T@D)7I6N^9vNHu5pCEwzz>0!_p?1Y88HP~gZZ%sXeGx_hL#Xod?G^uMApLLvOSzCh_3oljwAJDHG!htr<fJI{k=xpu+*o6>sM17U*0M^uE4XGTQiwmthLJLwYN-2M@fSLW+iWL5kd0R`5XG3|2wc{{pL;R14zZup_&QC2s|6<>5F6|_+d|fs)<Gu~PTAIWIY<u%fLE+k;z!URy;qjn-*d(@DxyqqMjW|va>thfia3{w1ZP0OTT@nL0mLMMFis~j2ifRQ@jQE2E>R;+fW={eJH6Jxt`mw`&^PaEKrd8|DB|e9$1hIHScFUk^mpcGL2&fv+)-@{v8gS+?>o;)`4WJ94<cM&r{!QM5B0!V<!ZsS}L@oGDVWD;U52(Kpi+z@EWlWRad2^`VW{1uGzp-Utx~f%iu1Km)Am8nlBLmd?w#N^mRA4}}by7%5WJ$re=b3-fp`*?JOM=z9^dS>oSlO<+yR{@QY|e7RynkG@VLT)JdK%>HAZtdI<tB-vtCjWnUIMU_UVp%eWeBJ$HJirI?MS5UOqlYq^uBG;NmZ5j=eX^2!69~o3*BT6JWUR8XXQNLX_s3eQ&xqVA!OHOl2WI9x6Bx5{vRn4dsQ&9mVDM<bPjfPUl61)B`=aV1J73L9dx;>=#s7La5geZVWBH-HVV$6dU3Xh22M1?asESD;{nbus^<CL^hLspo3d0ALZ!IJDD$2S;*K*!J6puG5}uN%Ud1efrup7N=wf!VMPnrI?fc;d4jOyao_SOyF1K@{RvkLj3n4)3p8y1Cgy*dpt|S3%@GQ0JVgyaHb^vWM4HuNJicE2GgTKI|MxKkW`4~Yex7bw6>lv(pvv%74jUsBf97mTyS_1Yr5CH5E-c9{^Bpt4Va!GH50ibQ1<4^2LT}l0?W{~UJo_AqPKv@e}jm+(Cy#JG|w3ml6%gnjoOL61Y%oM_jw3JJYa?K_cq{A&?#4y|2-f#CXw#mB>xlBgJKef|6-f2!@XZ7<8S@7Gza<<cdK$%}T*J}Uc=6=4{{@X24N`A~_5QKTXCk;;w%A88DIUa$ZdE4+!`c7*2xns`sVHq2~(2_YaSYoV_&)hZVWDp^1)9sBpIMas32XzFmoHew*1QcA($yoJ-IO8SDQw3mA{3R1NtjJdg$nO&=BgJnFNMboXwaOk5^y&yIrF2YxZlp`<ndVDrE@$0C<mM;1j=2yVP=F6I)ces34sNX?g3oV+ycL62p_B+Z8!BqgE3<N&RjSIW-_EncAr7)6BnRA{;O~Bja{M^0mse!CP9?)<rcOZN1<X5$y42`=fuIcZ>RG!Pd7G!3l3!qkz&(hI(#Y~lwiag?>ZdXZEvO@-nR-e4454ZD0NvVOMlMd^Fnpo|6wtNcm1V;6Pp^CDALQk1RBYLpQ4x$9XPQWJipi}vDk4d4jWBbH1tGXlZ^dg$2n&M<s46!E)>?9rijM$RSffQ_j`BURR`_Nr%mW^uzD^Ve<)eQRD@jD;%l6a*UKD*Em_JR*)Gk}R`^vgw5(g6IQjIR6<YFOpXoS#Cyu&XqXTguqkmX>O@tFrZoZuStS4fnL=zD*>eSsSaSoV=O41}?ns5b^~*<YT3is#6t+r?@ZRcQU1UKO>h`!kHU2Kz(p$-tI34r<fy@{s~bp>Hgvu-JlPIgqL`$ytBKu0DZaNnrpzfE^_ro=T*e<ktFaY|nLuHux04Uo)F-Z%9u!d;M(#m?i+lq|OQ*Jv6KxucK0}{1qfmCwh@t?zeu1gnyT1j6y!@(**jemiK2o$Fz@{WaQQkkoK^1;08~MR4}#g96}vnkn16ARqEum8*xoDrgEp2B=m~TOdQ(ZGn&LpTJfadG33CxMe!I()1Mg_ot^^(l_c9s{Lma1AVjq_BGs#sT2U*^3mBzTj>XA!_@9q!cMz)Cnou%)Kv9ZG+uh#F;9xXb3J7-U;9LA=Jqtt(l2ZI?zcvSVuOFu+u6{d$rYv+_4Ga;W)E00<7oyMU`(z%Jbu;Y>E|e9F3iHNd`9R(Qpp~{ACsaQTD$>&P_B*13vh8=P2Y`bsqk;wyqYu#*N<A2&EeW9YYZGfXygLfyhoM^x{zuDDVUO-3qC$a813Xb02aFYNa24xS<ErH*^SO^zY%X<oBzpAL3`S)3msp!sUxcG@D{zPs<qnN#4yM;>p3TimM5Tbw;D|>^FpX~gFf`qfc#tIz$YcTB5<|WeJ^54rC1(R84=PY41d4ET#G{f^0k&pE)K&zf^l>On@}Q-)2+wzVI&;1u+4GL7_Zyo5V5ts<Nr?lQ4&#D9FK72#DYl19Z+K`if8|~J8w^6V?jP3!kQ#CW>kE7IN)MS(!@g@W3}u1il_J)E9cH95<{AV+e!52E6r$FKX=Ew9@Zt$bWn8Eir8(|KkHZuAs8U!3TM*IuV}ML7d16#_R^y%3h9J_wOl3}J^9|NRMz1E87<9lveIkd1T%X~&)nCC$=SdAxIH&8*tOZp8u@<4sW_)Q=kNFaz#so+rzB03XfbOP`g1$x4SAEBru{){kAk4?M;#9C0?f#v;bBUo109<Z({+zfHP>@I!QQmv}J1d3T3X|zNw7MKVJw*f)bK8zPT?&WTvyYG{HNUl(3n~D+tDZao;xE9Fz(#uqsvysG<NCdOPPT?Wqahq<=eSmQN+3~NLebbe4Kx8ad+y0%x*#ZbX!y9#2LNjS6P78PbaYBbb-%FSaji0nh-WOS3}^7yIHi*Np!#%l4!x_OM(Kt)?aB43q2O&1+?U}2KNHu&+I9zn$v{`<UBfr>iuH?l-R&c$5O_>UmQY{31|xH_y>u{g%NFNz8vaE;5#-!rvN%c=2oVv|n{9ahUu14VqbCq&2g4+8j#}6G<*HJctCTujV)l9lt+XOoDh5x%#csbL^s^<+0yk(!^o$(>f9<g^kl}~FMlgaVnOm3{qQ^VRJYw&w#4VOI%hgfLnFpeF!%&=l6X;sG0)D$)_EjN&N6Rlu&JGZ89x_B6)FW0DB#P_=GBh#rOV;oQYr{Gc-_m0%1R$8{8R4mf5+KIo6BqNuWvTNoKt!K0|3&dtV_4DzIbMr`#b6V+tydycQ7giz<pr?EUNCcB1Qpk!Abp)IYEoyQCq8Vu6I&H1aomSv@6=`v6Jnr8h70tT{JYFW)U+77;3I;og*^Pdqr!6ghagHYFKHw{EQhj-h&xH3#)(wg6qII-`&%QP-nJ<72`dJoV<93#dJ619*QmDHBaU$f)vd3J4v_QAGBO7eZOmqz1L}Chk6M%Xo^Om1ao-c6rKqxXK{oLu_E|Z^E)bww7%uA|W-ZtRtSxlG?M|sajixLDt)oW8=R9ZY#jIy}$g(^eg+n02R{(L;)qhl`$(dLQ1(_%1f-vqt45<UUU1H<s?%cj5%s0Ehha!f5qVQDucJq{2qQP4&Hodden!&LGam`4sR@pj*b!TingNx{vgJSr&n%8Xd#B&O0uA|uM@Nty@!AK_HHaPkpWqmr$gW)dZJpnkPPVXfsc>O8Om1GH9?Ts|&`Bm$g!fOW_^z9Qec=Y1og>>Nhl{o-h`RJ=Yg`_5K^E->=GL`-fG{vzf4I?kXfA8-#@{cGR9Q2+yki?T{*b6H1Y6JXIXe-R2qz+uTtoy|8x|-NAbY7;RR$kH4u7tva%a{{lD#zzr7}vLCZJgwvJSSk^25Ke*#kMx)k=nuGB71&SfG|h*8UfA#gF{u|gi`C|;7Tbn*3MiF+^z??1pZYUnvaPhLFY-w04*n=3ALLg$!Z9@m3;x0>@P_OF<7-S$!1vWFJ&GG0_ytjNN%D;f7Af(2nrDH)-8}9Tj!Ns_?~S!_UvOJdlgKL4CClk&TW3QJuENEj=fJV&$9Fou_>Mx@UClLu{b2nD+(YeC_1k%YVlFB8y+XXCaV-LD?B4+o~WGNXWcQN#0UU?D^A1biR&f>4a#osuTwahmIuL;$Q@3X;CxXe>}5+r`eE}$4tyRyf?GFbQ4!&nK4lXZlkepU^A_&m8)n)fJs#qee7kbWMP-Me3b*h7_T**p1NeDyi>}w+b~3Ys3_FywOOsc+i`d+0L#7_{U+>Rn-L;XnhT*l%K_-S<X)ZCX*IK%hKn67#MF{C+V_fNQRaRCzYF0j2bwCyrh(Pfw&&U}LJ77O{EX-Y3UKq@p3J+@U7_Yx8+!vjgpim@}je)rh&-IBn7_&M){$+`i5NNX<k{V)N&r0!Kl&KJ?Mli~WFy$aq(|<OLU#ZvyptY3j9*Ss58OVfe;|0EC=wjD8DePW))Rw`=Y)GK|K;O{;wZO=G9&NH8^`3o}pOa^$v3E7|MQs8#eB>U;JpOOOrBO%D)M67A1hzFs-}q5<7+O9J1-?!2V$#wuafHcO#+6|SOghs;S#sP%!a0-6<t&IDl=R$|e8_OID>4(u)_8nMkW+~5D8ReyWBi~~0e%Ub4e2h^(AAFPlryp3+-j0xLLNUpcwgvm*TIo!Nq2m#p+<ZA`0-dLr)aN&xdR8mo}<rH0?BjnUNNU?9GJ;jwV4Wl`c3+Iy9@=>N_alRjkb)DcYO>cfafa+w3JPs>K9>HehODjT5iL0FKd9_{tZeqj58HFpxtGVVWvyU#+YI40z|ALq#a*e?|_T)t;obr{}Dhfv{#$!aL$jO*Y+p8h!i|YT@uIHbFJ;XJMQEOFBXG(^NuK}c>$e{lj0i9L@qaToQ1^Ix2uAVUVlqayR$9@Rcg>dUx4q<PcHB@YuLSWl^ZvsDhp%wE5Lp*65=1<g#mH}3k~9rTu3^gy(L!>6Xo(cgD^-I<RUjAOfC$IH$yJGODk7yUt<{}E*W$lOmmRe|ArkRH5hN$;-j#*aVWEC5h!LxM!oPLHobx;$XIC~OJf_HS|ESy>T9~q1+$$}{}6?$=~lRGuCcI0<_N{}l@d+HrJ0Sib-rFOXU?hb`n!UZnVDWU;PrkBkPCG}>OC=O37h`_!rN5^^d4Zs-VbKim@L%&e*BnL8H;F|ey{D(u+>h~{0YXQuXUW$=J50|jwu@1PnDAIy~_Vu>29fV6=W2jDXRz^#@~h^^4_R3xUsh5!zx}Kn^_YRjJCw;4AB_ZZuu0Nuu>JXcWCvF@peAGkC-Qp*%HPHn7lX@k3J|C=_#Nc0?Ba*RGf@{HQu{1O2>~M?FcoCH!2%cEsSJ4$7!v@FM_la1!3{P6fuil1+GWiP37XBMP^%?qfV$|SJYL5$u@b`Q?HBg?tF22h+yeZ_Yk<41xY-Za`%L>*7TZ<zE1S}L}!z}UpWk3NEMxF>A-6ao~w|iDs&qKi-GYx1xPO_%>84BrH>%v6-jlYSv2J|^%p;%A2<siaM9l|<m_C8DAsfvpx9@_^D5H|M7x~15cSnYN^*lt>Qv=ab1JMXZk=M%BLk+mPW%Cn@MGF6bgCMH$*M8-q<M4zqsM~2c+7*{8_Wg6+=SVPHRi<*VW1S@EhcJoPXx7ye*3dtzu9iSVz^u$Ixq~dNg<hbIghfl%(0l`$0}lEh}50bM@@1%jeaIMooU;gi>|u_7=6N_Sj*4+P1<h!YK}*CU%>C1@pE0EAmx{_$Ee-L#;L6s9Dq{sxfWEzd@(Jr?GGrPJR7lN2+I*M;GjJOd4;XL&BfvqNaVRO+-Hxu^VJ_k{|xlA;Qw8{*SPeC`c`uQ1h1#woXEg`IWl2zu+c;F#taXP>zxE@v-bE}fldTCz5KE|=yAixkiLY(#`#c^&6YVPWRKeyFGzfy5d(A{@n-VZ9JwvDekkH0G4O=Hg#f&DB(iR~uhV3mKXD#pDeu!cawL)E+@bx5&mj;TM^gm<j5@;lS5DNUsDih;@r9)RqYPX70517S9peWqqMBLH3+q~GCzUH$7oj1Zhjzv%UDF9M=mw-T3k82g1Y8Kv7uy8E4o@fp5BK>p4)%N{zS`CU%5>TWcS<!FPoV8nAsdy}ve-@gKN*mqa^+3P5C`YjPDm<BlF(-2kkM_=Pii}fs<Rmtyw4tL%8#+$Q9{HXz>^*@s6#>`R4rCgCDfwRbIN*h68)u7g69*y(s>_OH2I6a(K4pgHfJp_P2i|WNKF>L-5-0aKs}=qiMBW;?$vp`0D62aX=zopwS;;z_LTiSPmO3r6FoOW$GneSv|g)cRJd1g+Y;grpR+2<5?VS1`CR=gG|>m!Vua(6M0QQhot%wDWWs;n#v|{OFh~HcZXKi)kw^eCHjl%mtMra00X<qtevIg+$RD`bFPf7LKE`;64~d_1kd~B48-&!c8>)`eS?tJ4Te}>ZQ5_ECtxh1pSa-^8;l^n7rM$HcmIjh_?2`w?=V>QKHXwhMOL6g`DgzUDygPTbKvuw#`Fi=}%PP+ty(YSYgD~b-c7Ldy*~EH9uySqstw^(j22WL$Nt}bL@S<h^J8kKq!G@njHfaN}jrC_Cgfk)<23*K4wzG#556}tvZ!m#P3-r{$3Z+AT>?tagx@p!86Bl@YDm^wd#wO~?VaEUgR-zXY&N816BU}Im<m-zFl*;Or_3yj`FPJ1Hdzi0-lb4gg?d=;g(`MDgy3E^@62uO*a#4UrX6iS4pM+5mTFD?E0bs+elasNxlsfYJiF@Boqb7N3H}PpZSR=WeK&m^0k8aXPHmVw%jpM+>F6l<x#^kapq&#E42j>mV<xeG!7P0v5X=NRk7-W)|p?+tHfQ-NPDTTLh8r*t0?xs>7dYZ;inUiHbB~ej#40hJDy$a#(BIdeD2Wn3hDl_kCcFjyIEl)l|fqx65yjpe!`Dob$wd0e&kqK)S)(TZmfj!fMlesf3mC^Jq@+WC--NxH%YG;0;IxR&&g5X2zKQ*x_`5?Z4q}EsqN8=cTuFpZi6(uq+`&cT7^*9V=cD`gnsMp3f>-o2?{;43S*gofx*^Rnk3Zq6Q#be~_5UF3qB(;NyY$cBU@&Yhg!8IGKKAshfDbYwuD*1mQ+@LF}!yFJ=6f2t@-8Enp^2QjA5LE^Ov$L!y*<3HDkqqKz>1v6>mmR9jZc$~&M}-dQsLC-Yf#Pf|R%Q~VjUyBEz|4m-(>wi0RX-A1h*ivqU&T&|HG`s$FSQaZEMk`uzGiGihr6WhtAS~EYRc?1YBcP|oL|pyAj$>{_cyXqB|(#v9?K4$$ByU!H2s2{H~Rib!_*_Ga~tR#9w|t+m<KI&T~85-eF&WFi|88sb`bB<<Qs<Xqqqe*@P-R9hLo`yz4%Z{L<$nT2r83QJTbzedtn9}u|({Mh6D2*>2Qp<8zb=KKXtN1N4XCGB#Raf8Z4(@J#%oTGb~_pbobwT9xv#2%ZInzpc;nieq?96#1y(d3$j`~rJfkm8MHhN3^Mgmu-Ifo_qJ*dE$3D_lFsRv=gL2=!A_g7pG3NLI!;RR;G`OSo?&a@az$G>yrgwEC&`O=dX@<>{lascHJUia5m!sgbQA}{k%mk>kvr-R*HtYvw&PAehOJ$z7SC>tgsTRA%0b%7+!T6CBv=M<45jLFCF46GjZZ`)=)n+xU-nh#rnKU|wu<_H=-nWOFF%P~RDi}?M3-9!#^ehn&6yThWu6kxs&GznMof4NlLl(CXK|=l%(-@@eHmP}Jw;cR`rK4KlsLkb?fSA`hM0t;m&#dk?V}NAY`_N2X9`8Wvs{UxoPjo~_9J!MC4d+~Jy&3o8;A?hf}0o@G>4p#r9=+WtjqIcWL_Y+%>@RW6Q8<B2al^z)Pa8LhbT!1o}7<nAkcTWK^%UFoV;icn3%J+$xpH)Psp$bn9=~)wc;RE96D~-Yu^+Dr7vUilfr`5t|N#v>TD)=XJGL`;^s*1P0W?tMwaPcBy7T`#1q}zdjoJSR=TjUCa|%Tr#$umu_!$7RVceqhf0y(;jK{Q%5OxGqqbF(ITE<ZADYVq!0K&%N<bayNUU9{wyX5fu+o>f%%;wwNP9DQpHGeZG0=$!XP4X$oh%eA{C_9w3t=4nYpCO@u;b7id6W$6avGydq*@!mA(Vo!SqA>lsgo)O`xAQjMmZ&1eylNWE1Cv16Hs3WF0wWlK!RhSQ6S;l75d_^XadKtQTbQ%)^8n|Q%F_cBfbX(OxQXUCD1(KPo#EGqe!RNTjY5UB|VR3PJC&m2?}e-b3vOjZm!64pDu1qf6}K&Pg?H#n>7{#8JYdvwzhfPZ<n57eyHwsKY)V#%SOj)R!jRC`aB0s*3PCrdihsf!;ppQV?HTO$0^jja6X71@C4hZ$HKu}x;q~<1TbkdMqe4%Io$v(Ih<w87GwqcfolFh%9oF(j56XX6$?|y6e_g2-6MeFbu_P`9-dJ)*cv9+xeoQweOxxxQvJX8z~Q<6s7)c}kmx5OOONQT&MGc!y-IAl-+#nSk%dNwuMep@WN$gSJ&Dr;#r>yQvUOlwPqt+5wC7(|lnM~!%_vYLI>DtwJ<U=C+aFteWz8=_$qWRH$Ul2DE#t37?3{sxb>y==Mak)4EcBd#`N4INnoss+miVdC=M&tJm36}yQ`ocJeF@W9IYgka7{sUPkwL%G<=Ak8wcAB58H7;`^+(B7Pe&SkOj0GsigU3GD-m*2O#py<xwCJ}%5H!C_3Wq_4HXzdeXx8G6fky_pAgTKaoo4<jHV2qRkhuWqyeqFb)=*^`QSIt`w-11;8stynMvcoW|1S1V?2-pEKT7yHumL6#mdKZeCjSDfp4t7dC=(SCD;auqca;7(Z11h1Ti3}#;{uRi|O$}6M#tVU4zcxKFokDm;$g*Dpxo;f{eWir?z*vwlQul$8?jSzG`(h&=T@0Cs}~Cb|5ET3@tAQvRP$VsXo5PDyXl_OPyQ(&-3rSvF+|>n9e#@v`q1uNs&nCNcX>y`mrfRMM~+hwrgm#F$N|5WBPQ?wP)k3DyV}TaD9Y`HFKxOj+VauaF&WlUO*uOthXRz*uTfvH{S(rB)_@6H=20-Vnri+Fnhr0-B`Ju5*s_HMr3HgJa^qw<N=jeU~vaO+jf$m_5@P(&X25Yl`^+?pb77BZ@dT4UwAMI*f@Dl38ZYC&u0<4%jF+}OEs7OeFjW;hM%B-T!;mvAxOr1wl5d0&}5zmLn$^|XX{3+U?Px-i=!t6Dv_4jmZ68$|N8mkx!OMTA%!0jdHLBJrhy%QoWdNw6bNwTXu!on=5z_;w2x9mZH8xwC2}SXWhPxI&R)@MwxCvv*~A7QV5Re$IHMR1jr^Ul?w%Q!SXjb|*EyWW3EUgIw16SHs4HRcvR*huc<g$$OfQ*44eF)7O#V#yF27Jmk=WpY6Z6N8(>PXAfsdx_1Q#X0LQJ$;S55b4Eem@~wzneSIi6QG(%Chbc`6y>Y`Q_lBi$6?H+`cqnoG^Ri`Y#;W{T(iYUS>kW2V%~AaxtVDH-oIuC*%dg04r*xC;x9*L^<CGZ8Argt+nUD|&_<Wb<<BnypAId|Ra^O|MVUz6g55YV>G_z9t39aWCb<#FgFbWaneL^W!=^?d|VoM`~Z2s`QQP-4yfhiE~)M>@Wr?z!kiirLn)Nd9#^}fFeHalv>W6B8?~9mEiA+GbL3Cnz~V}7dmCFNSQ@%CBo3Ky^^}3v3r{J=6FarI55rSeKq4<u@SkE+63Ewqi(83iu>Q_Aw)T&mnAl1xLielko>Q&o%|U8d)><}gpnH+{O^3=v}UH5tqY;gk?)PS`F#InQaB5*64LdG{GaQ;)61ww6FcnD#S_8Q&Zk`e4gb^yH>9TznODk!8<8}0sPK_<>wum=bn{DNa8qFBooRMU!E63&fjXt8m`kzBCrZg(?gfWxYfFm}%B33N{#^g<R;9d0^!zaz_n&rLV;X6bwgqJO_%(U?D1N`t!_`q~HeFygV6_|4j^ICf@EYq%10Np=i0cNA0=*XZ-1EPobgeo5V=na(iEOaoBY<t#ZF_?WvZ>tti>R^HZDkC5qDF!gaFC4?e!6W5&>!^0oih=%xPbXb9EIvlpy}7VqjuxxH!cgfhv`I2m3l+mZ2KUA`grsc#c5Oo6!nt~CcYe*8`cPNJ78Ih;j_tIf8>D$J16o=g`WKZ0xM|&0{F0#jX<@~f8;DrTK1^vN_@X9ENb=?aN6Eg;p#JqJ<mo3DJIIjLf1(ZIAMhoK7o+G_DDQdQwrbSwOaC#(9RahFsxBxrB}9-v{h}10(3E1HPv6h>`7*!gdyv>;XrBJu#~k_dYK(gZwYZHkP7)iL%4!Y(nVbV$YBB3TR@CgVFK*J0ITU8L@`o|{C7ce;(K`#A|<LJNh)lP(6|-BzmEQ_a^SsC^kK!Vk$a>IUpDF+3_X64L9*<*CK%tIsh2aG){bnUZ4`QHmhY)=FOJC9Jm73eC0iC4qxxn73DHHfn>Vh|a+WcPk4SsuJD+Q=XRdhJfH>=3k)u*ZX(LMXZZx)}7$jI4i1oUKu8lcNj>^?#B)@XN>+T`jto5KH@ZF2hrhh}Eez^3wV#VHb>al;x*dgW<AaaG7LT$%zK6O!AF0?wiNT2`I@8J)<ISvCN>2r`}%|}bJL}IwyH=nR2?T7rxh)OGhdsjlOH<0RyGpPS6u^37}SVJ8;C8{S35;0b;)s&3-0y{;*6X}U2aMczr3Xc<k9^8CLp<k>bl8nLlxym46#84_DNAo>&AO@)>)sCbC$rME~WXA1DmrfA`7UBiqa2++?4_Yx0+QB!Jl&PY^S(mn_R`sM>lo+<f2#kOVsw{IF`w{2MvB_XaSc@)C^wHqr;TI$RS<uG3w)d*`bx`iB`6*iI14qe~njAF(sCr&s0(y}IJu7l^m!~Rhm2typ8ws+9m{4qiHFM_)WhjMEg@jf&EZLnQLq549FYOp1eiL2$#I7n(0rOoxtj8AyI$N%(6ShMfgJZ1@9w!OL-;^LHHD$3v;HeIVh{xX#RZO^MDN(^KbLv3!;<yQ3U-EF?bM8N7Ql}^UWG-#Pi$5}QbJ<zi_Bdzc*Cw<{yEb@$woK@JavKx-n3WN(c#xO|R*_})2>^JYin2aYIL6#N;N2zOi>x3K?wFF<D*_TvGyuMd=_jih*`K213t|k=SQ+xYzK+`F-?^5efarNY8pnF(q6-Hui09rPyeLCBu!EYQ>_^2mnFxKXg$eq=4g;Wvgj=|%w4*sdZia-8B227ww2(rDfh!|&L(-ynLtL7k0<WfXDn)FL3tfS$JnL9J<J*v6v0@pBa+)63Yualpq@1Z8M)IbyT!#c>n+-*Q!+k|&S*tblMA^;c=K4z$(S^{*bkPhAJq(dg)<l|?Zbymf_OMbO0U`PzrQ|^njSP@Ze=1PV3fjhb_}A9fNxBg)II&&y9PZRtci8AOC>U4?Y1pB~a7B+_!W}ZVMy{AZLqyJ)SXK~#f+MMWn3(UepxY4nP3=K0`EMNqTp=rzv9E7aZ}#Oo&G8>Uf~(|~j^y`GEhPl6==>ZZYU}DoPnO|d37y)A<mZ=083*=qOR$ZG<FyzG<98*-GD%JX5q?Dh^0&OSpB~%<<I+*cg7M1r$EnWbB7u0<{07wGX}<68r{GLJp4Xd?!GuNSvqmF{^df1H*J2%FqA|U6+nDw3Hjg%jkK#bZNmNU$D1C?0#w=3{iMCB^2jp_Ue3^tJz?FOn*i`5pjki8nD{dubk!H>4cu&aODzhLgN8KalXX#_v(oqeeAEhm`)TzB7Pov6z@<I6W1KZM5gqh%-6n&<OPUVgs#o;(<4>sv;QuBT+K`;`-cTeOX)K3N#F#zG}`{SlS<XL`PO6U5~9Y1EFB3IQ+sb;;-Y-za@D*6Da_Y6z91R>rWj&_oB3VonKoV#&wV!Xx6G#N5btufdqr3y>TNis5LmbfUvElP4XGhCg*kpS_v#zXKiNJ!uM430Us2$^!|w7grT5qnPOhn5uLwW2;f)3(wpa9#mg(uNxWe2F5b4pdX5qZ!*c-cQbxGjN;Dr?_Qha5BUN1!`$4h^1w}#SJoi1};n6eVn-j$InIive<N%{r|Xp<#_Jr0st{|0xVp9Lp+YS*E|UeoR$>aN(Fbx`NjVy)-K3{4-?0$q;hrQjkZI%b7WP9z9T)B8$}Hhap>1LdWmVHY4h%US~wN#akWh+!~#x0ws)JfP*cBZoQgj2MKnP>;9s#8s2(K~zdv09*Pu<H6Gp39-w|Kz5&VBussf{E*_HR#kXn}gPy5{eSbzU#*v_~*R-j%5OMnN9gk+a2yt>1@kq!rDOdM|Z(Ra(;7xo-^6KACT!KK)F1rkppAl|D^(9YO&Yt{YwvEIUrN_Z&ii!7J_q`>uA<%jWyQ*MS<2jYX=d!Qa%!sLk+2dgmTCeT?|f`Ac$S9o*Z;BtNPJ&eFe$U(@s<xQ8$x@_MvOcg)^BM~VQq^qGuLT%H9H9-Fn6bvvrgj`7RrFv&yRgQqc*jmrEd>^~<q?isFf$qmgL&TMHGf{C9<&+S45O{QB5ktD@)OR@{JTehmAGyILa=hj1IBd){bGo^4S`rle`43TAP%x)&)j;{zPkr!bw8X`{Q2BTROrsP->664=JKZ;{6vj)7Vm#Sp(wjv_7ucdcs~8?v>rGz}^}5HxE%D{{915Q35GGL5uj2sYse1DG_lOIb_HMW$5_m|h*v=+70vsX|W5*hY;p!6$E7wMb1%f@YVNQGmK!J8wL1v|9R3H~+BNGzwyib}?bk0EdMLr|WW!S9K>4pKX|1-rmL8Wdohtvy+yM#}cLC7om6Cgxd7f?(OrZqAMzZB=ap-Bid@lmMm6F^K2n->nVNdyHuV8|>;2R}a1OyQ1eYh{HW?#L|~ne;iweQIu-Y!&}*il+hR<KeM#X07EsqBzb*DQ=mR#=5hI|8QWOi8}?fJVi;4tM0G2C@jn{x|8^o>HiI|V{=BE?U&>R&wx?lh;a%m7aW^o0P0gzPI6-MF)BIYAk)Q^XCFJ<IW{PMt0?cPM6+r45y4dPEkHYmS%TkLy#Gld;||%SCk^T4=*`Hz(ni--<mcr4HXdXS19(Lai(x=NYsA^vcj2)zSqvhV>Xs|e&>qC2`w^Ze#wF#3wuWDu0EiMEcbcq}843qJ{j1?WrX&|`WXHY3vTs~ERR(4jZp{J4gZ?w&jEHRDL7*_RP_{emZ!5dd0`FrC7aibAGYwc{WQA2;yQuA)Oa&)e4c>3y?d2HjDm4O_=lTLOWmMgZ<;sf=>F9rcf1XteFQ^UiW_mLh1!!teX~_OywL{|nL!ncQAq~FpA%7^Y`TYVzX6Ly&^@4I=&UH}{TOkKh7NfdT7&#m7cB)^1MZ``W2PwjZoyO%VS1h1)l7n<5ET`%H7j{Xv1;8dWTC1ru(1$&K-thj2%D(lOOXv`Q;R@MY!^RFSb0rAaBb;EzD@AnI+qm#nMI_LmJTw=0mX(5?**e9SmVn&m0N(b-F;lraqy=WTxBD@4F{!0hhTg_YQ`+&W42>e9`0pkK)@`DOJcN<r)Ok##4l$6$8Y>1U;Y~Q@V*xQ?)1;&OimiUzg2>C-axnsYDvvQ4rmn^Mih6cs%q18+6S30Tt>DF!slsmGO@cQYN*)_#4h!X25X=dEihZt=Zq#wn1y_{g8<AC{;g?}4enHilpGDQ-hDa4ErM(OQq>K_@AGTjBS!LX`1J<_{bo;qD&7jCT_mY#g`6t&^?2^~+9KO0ZJ%@8s9hH{H?;knR*fT5&_*M`N!ahQgvhuL^){Bk`?%!z?oyr48Xak=n*d~s;g{*~dii1lv>M)JTlcInCZwOf1>}#;<ph=`2<<UXCd^HJnQN>ZAYPdi(ilISiPY?kI0Q+-r6eRFBr7aBk;@=`_*_vb@jN*l@yQ$PlQ?U}|B{fW56~M{AI%opOhTicdn?GBIt}NtAU5;$2V2rwhg;Mo#XYRyN)GEp#XkQ6Au_H218Rtz3Kw%px_P#DVs#difhpyP3c^{}gMU_nb!SyNf#^9vPAYeG<kAx}3IssJ&@i7?_X1A2xXo$H!wDg@>ulmhU5_4tU3=vz@q=|&;KQ#j3ouDtei^$c^6bZ>kw3CtwSHMf5C+B3ch-4m=!bc|1M@?>exNd^tCHbDc@gttH&|r$S;|3IE5<kDRa6a<jsDz^u`VI6*DkdJjeM$mPSYC*D82jx?e+As@O=xK)Wh2*VJT?i2j9u)57YMare;d$}-NXv<K?+T#a011g;p;T0?Udswm=}nJxVl)?{<=NT%>&ZZC^oM63t22Jp?+ZWF)ejDOQ*`U5EpqJ=Q$1SMNq{aAJv%WzBj)>C}J`O%%U9vsss5P40NzIqd!+j_%yIAr20dc?jrd^fuNt{z^`}=(Aq^sMrm+{vk}#nACzAKb2P9|{v0?%?y09_fp=_IC$3lODa~+y=n#&)O3VLJ(AJxKUs5@xUQU&aiV$2de+(X46}gQio;#p4|4sjTnt5ySB-!ow5`&$SM~JPPnpmBoC;SOi_s#S!1xEwhUe&3e+mTtK)yx(63grz=EL({)Kj1#C(W5jncU7Lum99A_J`hD95a%xWtn?0w3$fnc`-Fn1Z^g2UIjkb~rpo{)8Z$(ou`zxfpCI&xwf~!dIw97$!kXLSDJFsZ_}un}2e{x0B5B4{NeU~wtb$vLUL@={<0FjqLem0tap&{9=dT>HRQz9oZwSZ3oYP68i_MdM%GucX&IG@>*U_4t&0>w^f(o_h<XVcb9;&k7c0LN<2A`-X?%Q~F8UkwtWLDo#v6{zUcYPIf(~2NsNVj`>Yi6_|-N?~a?V{+rMdUE!uP0=x0^tAWHE0Lnw_dbcBhMqU?Ju=nky`*hVVSVuIAxZ_ON2&=A=?;2l8a%$DgolhTKE(Ofa!%x9iXDf*SeJ{tjQV8`u}eTT4RIthtE%817$8(ns>M>mC{`eR32TG*2tlQi@nH`ER+B}(POBCr^x>d!IaMvNSE|Q$S%K@j)@m5ENAnm#+57a*z;dWaj^>dQoN9t-HeFBc6d|8t@sjGCl)@9&6j0^aJ7@cV?S<#;eCBmxwkP!G$<-}vNj=JE-57+U+Pp8PJ)_EcjcJC^g;Y|d+XPI5q?q3i8Z!+InV&dOQ8jA^#GU;VA!dJ_S{0Qez5DOD4_~<?Q!yu<k|04qu_E9Y0u|E$_yB}1AAbU)nXJOSNNwX_Y(EU4xkf~kT|(sji1*1HZ)6FJdv@2fP&`IDRUOr3miSk<?5`Gl__WyZN(4~Xa&}H<Iqe|^)z9NEyib~RCG2yNk9E}zWwM~R|;)ojT9o^2@zp96QsA+3c<X8xoV`bKJ2D4-ZRQi?vwvNH*uy@CUg;|?hl^72~>kf|5rkRptTdrgKufYdFt4Z6npe~wi#&Od>5`HT>+^KDIrD7)U6l-EMl3g!b!t`*NH^(q(<Q6HLHSv6MALRI~YW{9lN`Qgf=n<V=~l})1PdNcuKLPs6!(JjFeeKTF(icDJ9KD_}i=adSo(q%h4ZVo5mHLo!oi%8%beEL7)cMvb$}!8PRnT!X`ge#(%UlNf#ll;hXxHQNC37tQO=eSz+VA!aEF_pT+Z0E|A_F0gu#6z`d2VaNyx*(YvNvR0nBNr(C=T6>lnF{v9ok3`r%0sN{+~`Re!2$Q@r3KuBJoRnA*EmVF_SuJ=N+D_;J`*0H#KNt>~%=F#LA(l}?yD4FU+{R%LVK%5?IF~l*D|Db`L_Uw2!>+rzGQ^tUi9>Gb2KdbYFc-rCAI0=@zQx#x?XqYy9^kG8;XNlrX5lkS|^OzK;Mv`O)=0~SqWUgl*UK5raQ-y4j!hlGGTpd1lX$L_b`VB`Yr8gTa%339FIZW%{D)he7E{aM)Os53zPEHJr3PnM&I+wxjQ%fC^CB~uWL{TAxw^D*)Ulwjss&Y8}cvs`7rIrqftvL|;5!9lQgwg~oW~EFarT2&AQd&-30C=ua5^>7~Z9bkKm{11I#M_VI9oM9GSw!kD0U^PtGpdaW2vCViTqsv>7Xe;|<}tu_>eTlzwzN5^S%h3f*yy*0;x+bxLUNnq62r3D)!U>(QL-Qk%-z!S{d3IK)#EH8Ud%ut_EnIB+U#%ws4+v{c0)N_2f(`c?wcq)CPe5PWA_$8(RhV~r!9|CYO1~%Kl2VS!n1#w#K$na@zLBap)=}@R#Ufn3=L+DSjUf<8}|C9s$%37O_28EBzP~r`Mdi!$Mxi=G`B)q#o0=~j-kGXi(cEcCj^%hTNAjUs}~KrEWzoi1AE8&zw{Hk_Cq#4CBQ}BBxT38hCzY}WGV^ZqFNa+YVefKCzlPjUH5YPS@u`%VNc>FF8{O6qB~^zL|(HiJ~-3EYIX^wXMF3e4jJ|Oq|43{p+hD*?w}3lkZDx-a3e@L6Sa&<zk6G18Copi_65%#&?rR562!q6$w25~10rPzOU*K3c0s4tzgY!TNs(|1a}QF&c8NpyCM7GLt^cMv4CI};hRk^aUjF4`h!Gn2CqQEb%bBj3PL?O~ZeQ6m$(8`!fkZc?OV0G*C~YnZZ5XVAY7~NSGKErLQ=J3-%x|n=7S`@`PsTkUh4mTaxJWloU3wPFoN+v6XQr=E0<Zmg17B_rIXZf|T4V>G{}>+2)y%YK7hY;~m(tm&-vV!9TQVK^-{=y|x0t6*L-0hv({9?@heCd<4^Ylx$sl|Yea0}9e<c<-I~ljIxaCb^-!u5IkURJwATIbwqs2A&<C3*U_-=_$#2@p)d<g-3w`(>T@HO}tt~L04C{@C4+=yjd2<<%7qKN_m!MM*RuHf!H`0f2)JP7_7=%-Tj!4(9Bni3DeTL`6&!_<8-B)buzE?c-^+CAmCAm2#CqXU;V-~MqVzM9Ldw~)$X=fu0$?xF!gFPf>o6A&LD$_%&bInv=dX0nkDOG~wpE~UQTzR2{bp3{Wh*VX8?NAZ*Pp%<1B!fL+^LKJi@tAZ<2vQ9Rz9=ee~Ct2r^6VR1&eaL3zX91%7(pu`qk)2woHc=_uQ79vOh=eJfY!zc4;FH}WBSLz>PYnF>89|S5CMqz?n~X8R*Smor3`Lrhf1@23aT=8}BFN2QM^33$Na>exq(dz5Cm2CRyRBBn^^X876`Qm?vx6`kte%=Ab1eOtG=HdN!r}Y|>VgN}&F(yZ2Dlza>Iu_2x<4G(czfU(w2GGPRYuzo0A!m)_!4aclHgwK{ZWlueq4So%&Jfs`-7yz_pL-pmO{!zHyesULTDiD$M;s21kYk8#oVEr-kqg6UdmiW+7vrZ;zl3%2himF&!=T^VjWd$e9Y@L`{3CTUzGvDfwJoEOj3wC64aG-7FsYzINSCDc{n#knapa7;9*?W)e<<CGjpESyiJwem<9=Q*Rr9utes#F6M+k%L+M*cj`?44%`?MT%#QL`2%kKrZ3+SNFKJ*fi1$>5YyiMPm|`DDSL#6BX}t?ji{D0hBX70ZtAsX=M-i+jNC;Lh733M?1OX@57KlnDYn~E&Od`Y__aAh&7qb*E+mJ?yMJ%r8OpD#<#zrDxKs{>+calL6<}M7ads9K_<d=lcQdKdS#JkQk3!<h|?d-TmH<&Rqso2naj1M`YW$yeGuxQ^NU`F{W(l=m;bU+er=%M)p)6EwEMZg0rp$N=Y-~Gs^IBFELc~{J>?x#RbP5~&+vKV80uFPq&cR4^hQ5+le4_GM<M@sX7bqJ!%jS`x6KRmBbYNx?<k4%vmq47GUYskIkL)}N_Zz}s{Jbto|T&jonDgl9y;O(&gFw`@;j5-F&JzA98<Ri1H)iak_oXx@Dg{+~X(tgm<t{<Qc50ggYoNreY&bUNKWBsH6Y`eu8f#w&Oxt8vao9j&2bVF?oB1sS_D;XnNCpd-|l;B$CU?HI=vqvtC$4~8ocAGOZsXtXPwYw`J)*&{-jiuC3y5>wW3|<P1aYv{<3JV@@<}~74ei*vtUV@(;pbjB)6GfKv-R_mY7b|)B+Xgf~gEZNsFbi9O)(k$321__8LfyvveE<GYSh!yK=xMC^zY8&THOZv5PJCTHH|h$Qh&$LV@?@o3mSooT-uonJAfs~ZIhMH(ysz1xh@|03gh$w0ccue5lB$Lbcu&V&)amqnH^;;4PEmLxxnL^J!jen}Q2r1zpmlS93^=n2lm&s~fgB~f6_y5wU0n$OAx1<NN!cs&)>bl6Gv5mP>|dw)k}zD*@62sCBg=pA1j9Cew`_YWpzXJ^&!2Op7|}f+3JpM*KDJrZ=F<3TBRF@zijdElUN<G-g6Td=w029Ao%4Y>F5)oGG04Z$x(C_71|dTP^HY4Li77+m1Rk$+Fr9GMVq7751rnoW6h#933VraIR82XXKZ@OV4hnei-Z;}X4PFcv8bOC-8R_0g*uGAjzbIEK&r_6a2_hyPN7WQqi|RY#JxkgQuQfVSb5N#hjpC`i(T=qG4J#i5S&iji^Q=EXhUPYu=WqZ6=H{x?jXR`-VhQ8O)*vt?1I6pE1RwalLXU@HtT8BCPiYf5#sJjTI@`smKz-)fH*FFQ61X)5{{h$o@Z=TGJ}>*2aWLNS3+4(wpQVr?Ic`OZv=p*?_cnhUnNzJbq1@`a!D>J4g4`qsa)XO-Cy$1#z2LB7zQ?3zBR|XxD;Aeyf+IbYfYU>$l|-=D|83W~&etRCFnDiX<zNpbyE<Pk(yAUrGEQG%i+S-UKnJ~Jy@70e8O}dtLT@uaZF&{Tk&IbvH>ldo2x?+oR~NmR8hDGF1z^GoCU-YC9bEby8;Wye&imr*(NGYDBiS;@G0yeZO;UEid~gwtz_!Riw80s`lS;d<xD1A>L&?hUaf4HrvX*JSftK-Gt{U-LDqgTSxN*YxKV0^6SH00)?nuWP;4s%6aBFdn$$6qfG@|dL(Q&BS>7@*@nWIGe0CgL-mRyZxHz_}Y;N>-1a{7dryMm`9QMHJ0VloIxanwxUtl5&k4!?}5i%S!o?;tc3M#})U(#~J9Du6Kd7D8iRX?$>Cqs_|3-1uO_jVpBM?55sjHut(a^#~&HX;H28)<bL!g1Tns1=nnUsRh>L<T=gd`p`-srJou#vC~n56@?(^;)t!LQ;>q7k3imd2FZOJB9(46b)~Q<H~wS`3?}bBuk8o(wj(I|v^xsVn;lwBmkEY?v)UhFhzx^o6uswo#+-;o7ne6w?v6S1?^y$|e3Ss7Eu>@_d)_3=7M-8c{#^cO^4i6gI(#NAVD}sKxaiX|V~n<$*8CQK7k1=%5X(uV7W($QKtO0AI+3{hHuDM9x<>QoRMxsaP9KVbA#aUN89CXcBG0;R2$)cgv#!V5><(FK)^$Z)-4}t&`3~RA-;<Qk0-T)A`Wr_?J!F+_h~Tq-Qi!e|DUiv4DtuvMDHbM1Z4+ZO(%PX*bh|8rk;F~1BmaT4Rn02=P4?qmxMepFl;%C1-7NKu*U7Vy#p=i{l`cglRvB$K%wzArSOCrf++N>*i*RmCR6}*_(v?6NW3k;Bh}K)=R2H(G#l_G#R?N=X;lQ+STnWJGS+g9maa8<Q?Nf1lc9mTKn53J~H=~Fn%r;R9lqeQCW2+=0SVC+}g>fA@%;hP&vT+So?oODt^knd&r<~U;bN?^L$6L7TA&JpmP!3!ToN}>=#r_aLt*TqoJd`Bco=Ud$RX(3(!27v~QE;}eHrY}1sojZ>%$|Lmqvc^Hkg*u)z)|J0X>Rw_=e=?6&s19`ek1O8S)GWjp#>jcb@E&j`#bUm<#dL{P*UMH3OA1Y0XiKXA)*>iM$7Ig{1F^<Qw9O9O^DM@C4?Q8kWO$aniT*Jkq#S>`KPLXmh0|a*Bn9Fbn$u}lwDgzmpVcjdaMo{F6qaRB-sp&ga_#Xwtcc>WPU;g7mY6a3<K#ZvAlaJokh_Z6ZZ83E!1=Nw}0xf&){*zhz~)vqI79+0<?*SZ6sb4VZUs^(k`6}Kob1|w=CAB>;~(du_5YkT=85+9_wBa99-@3B4DB_n;%YLAL2u7s9h2?Y(zZkkeyawWm{E(OlMt=9Qb}06kfUH5n4S)?G-OBzfuv7giCH#$%jsFtYT4u93SR~ca$;^&7NuSEuq;3!HV_#g%!US(Io{f1}>#vGwtCowSq#F9TxmNpny4@eI?U!JOf%^o?^_U`>H%IU^6r8k2E#Kzy-q&16pb-J;P2e4WHpuAF>uNmIha@nfaHlc-Rwgt*~SS`#?tNK#lEURbz(%$d+UX4}ZTgG5c+rhUDBm5HTi!CbjBToZb1kCbyw9*-x3Rg9H%?*EDQ>;{PlWE^yB;5C7a*4Sqy=_CJZL&LmtnswI@=<51N!0?c&a)P5HeP4=6Y{a_xp-!0*}7Eas2I}RtDMLg#wnM!f2Sm;>HvkDYUWEv3lu#6cld~~a|OZmUe|I9x-|3+zMKx~+^f=qP6-!kCaJ>!>h$I|RWzaA~puir?hOQvHhwp`HU?w1b?IWnNXw0xf*lSp`yUQ0hst>TKI#S!9FfOy#Suvv!XgLRChpHA|Fcfy)goJ-MVP~a=ivWZ!%SXnu6IFrfHa?|_p`fwF}#1Us6F*k9QH6Lx(1l8GnoQaX36e*MJ+feHsa$`w)8O}1Xe*B~l575|Tf;#M^XIq$8v<FviaWrN&O7{YVg9P;4A~Q7-1uq>r!jbX7>m=Sz_6~eL%2W}D?ZCC9)y;JA!N%IH)kpBM{p`|Wq_Ij$iZ20F#VflE{t9Oca4RWQIg_a|!wjCfj1M^rU>OSCm`}(2d0#qEuwWqU>{d0*>_V++u+<VZ1R%5!U8fLH)bD&kbJE6$TRv-3R185D0@0hd|JlO%Hm-7X16BwC)wm;&jMnCiWTIS>DjMXO1{l{-0yQSwflF5=^h;$YqgT~NaMqQH8k3~Fdh^K*>qs5jMx+2%gLG4<u3d!2nt*g5HG}b&ArLsaVaKnw`54s>!2SoRe1>}4FHGU*35q-nGi0SO+?Sz+5#&AJQ23&Rx5e+k55I(Zh^P4vMT6Ayw4${R#JovVFPD!LIP4Rwz%OqGL;FZUZ`Rk4=B?AP${63ZmwA=TtW6_-?7MPiY)8mWG@JG4ebW+tvYmk&=9o7beO7m(2j$@xR;SSeaf5evMOs7!CjPb?HRY~_@abF#$JWM}Xy{jD?hFlRghwGH?oDue&Y3JiuY4AhSxc$`itGL4Oo;S6Ml~3oEKoeKAco|D;-eGc;Z34_yv;MOSCr7H3)6K@y6;zxriJz<y%h5=fnaV@3uI&Z8(eC6fcHJy<CKS*RB#<omBWkBbZ8j`XKIood3ULfJqO9*a$XobK@|C-5@EEg(shk-M<8jjiKGZqp$ZL4tT$uVy~9O1*~hx${mtA_@K*AZN05Kw*;t#MK+j62Q6KnRPP4HDQ_m@4XU!hfkOT79{Tf(o^FY*6M=++yl~PwuIAE!mIM8P5j!NSNKp6Z91bks?Aq5N1Fn;xMrT`RYYs*QJ?h=ZEb&FXdD)|lTFFThZ3Z7C>W<b?fzJty91W#fmX4U(BP{d3<+8UW;yesgo4o=fCYV34iUav{y+9T<AA$QI#V(P2D5G^lOmIYk~Rv7esM#<-hMucVPvlXp=h`+WGjFAk1AZQ3~%+#S>X{GgV?SDV|hJhnw{BI9#RTnwYUTGdQm`ECpFY*^A3%n`6TNB0G3Fw`i!41@z(YNS2xfnK0m`ask_Ga9nB`1*a<t~MRMy7q!H=#CRBuo7tm)U+xIb9mQEkK+YW<8)(Ra~Bo(NH;U){tV?{s?;xBq=ve=ZwvQk97uFA!6keZ!kD$&|aHuKerBkG>CP_-h&j!%r-xR-w>g7O9^0+NbYZ`$FTKd?z0W&G;+b;pRFRg7b-tZIHg1mji3~%Pt;j|$$j<;68`Oe3+Jkr)2)pO9>1ehOgh+cA@SLD%L2}o#r?{=haP><)wj&a0o;eZ#|MxJY3k^ADl324<AMSN&w17qHw=i+2t*F5FVbUX<7}7p6EYI;T4S^k_f_j}WWj05Y+~w69sQ+0cjUdY*ZzRyc;bH`w*so_0x#T6sNp$o{~K|awvM!Bdi-l#^jAMyD|uyO=iJr*Sd^VQKp%(Wc;PncLL$f6-%el9gq;1)b_r1X-IBWj5BMc8`yFb0d2jdgo_vkmFp?Xpw<*D`--@F1>mzEG%I*!-!fD#WiAoz_*>uUvVb;xHpP<xt(fOeLwD_$|0syVySa1Yg+*Hjcmm9wiH}P@!h=E`MXEcl^*B*T2x5sKfhJlyCLZi}eEYTRrX6Qb8_(5vlu%{e#prts-x?00t7nMjzLThttsN0E26Xn>J3ZU-zOx{X85InqUbWE^aWxu>U=1((-;2+3!<K2y?(=Ybq)ex4rt%m&COXz4Mlb1()$F@)YBc8yJ1c!I-cXE-QZx5C@I?pbWyEn+bqO#ihpz3y@s2G+QB+dqDsufSRLTw}ilzOksaNgr>QLR0|Z@&~#V3!j_B_O^7sy)oKbs?}xW3#Prh6eVi**}8G;bPVSsau(ekyW&46p;z@Z4Zv)5u!9+;F%7r<a{kKKiMLpBDyRW#?hNb=)n$uxIpbd<G`pkPg8Q$Vn9wnv_!KjCH+flN6Y4PD71X5$zpKP17wWum5>+VL+To2p0Du2E}~bAK{AWE*#f40^pG8DZ;)=%ofqnlDryNZ%)UXDN6`R{TSixefb2bJyZ-)-#Bki1*MlRR%NODdz`JDHN<InnK&4*D3KYNQ$y<PP3~h4-@j-zqph#dO#r>hPXRxw3I)gYLrt}6L8%W2*6I!aJV~GG}&3XeDEP-o2g{lVNR~3*D%vOJip^U(rO7Q^Afmm<@QS-B562O(Q5Ux_vS_1!p03=DNG~56HYA#=w>#z=UI)^k_!3Yhni*`V;vZo|tF5DMa#-6_$Lsgj{QKZe9+zWp+U|mq?oHPe#RuuM=7f}IU+<s^Nj49xDM*3diUJwYN&*}8;+dBsP%@fWf-U2KD?<MB?tQ7^pZrLcRt29a;eEQY{MmnM9PjtEk>1Zu*!znFTT<DdT_T}!0g;sGk|3{LC!oZM~bo3iSosNm-W#rB5g#OR*$pYbQ$7&%|XqLmmkqos^P+^plQjYzU5BalhCG@<eWdj8CD?M_96m-$rDPxygWM?2QsPh4!_`>|{)mklyJ5BR7G-05YJ%xWjlG_gJf2+LeHGsJM$WYiUz>I?+(p<dpMT|j%C={EcCmbKb7Op&H5D2J5x_qyH3j`HzZGSBoc(kOgmzxZiNor<qatAp_fN@>XE$~Fq5!HYZUvX$qo$#qVB(nhshzv4s9l~ZR^T<@k`x!{Sy0mxWM8ORYN~`nIs>J3^Pj97DB2e^xKkuhWa-_QQu!YqEgUxVv(BLYq$%PJK2ctrzm7B~SS_BR;NQc0UzoTf_h7^&_O6(`=Rp$(N%mDfB(c2js`T448>AWwkrU<`OVtZwJRvuJ}cnOe`<YH*<?@^zD+wJ>>z0nzK+*Aiq6RtNUOnRvz*qe%;Pbcvs7?RgPA?f0BK);9CSVbCTVh5uZ3;wjK#L-95yI>fl8+1|5H8QUx4l~gfhc=f1Ns660Q24q%U#LK?#w<zvw&i^IP_c3PnN1)b1D$+$7G?`_oQ&W0!_&a^1DFSp_fbRAdNP*|!~2JwH0zJAe|nRzRlrY+skkF(Gc`jLKkB6Jv^iLDz6Oc0io&qPa&Abzc^P*bBq?nMgrra5e)m;Rn*9?&f0W>8)rAN8=cju3YGv!dWPp=tHiDgS*&`%c$e2idCV?(YKpgN*4P)4etDZjKp0ou2@a}C|FunlO6L6HCLac%@P5s=F!s*>e{k1eL^$)+_zoEk*dkA`{h1p&QlB`I!kvy7%T>(~=q|7y%8c2}Js^bvC>=NEi2{BD@EZ}L_9j~XcU-?N3cNQ&fuYwFcSqPeiq=hPGLj}Z4JWO@$g{P79#4}Iye5A-f0LDc7B+6(rHZWep0+#+8rTH@KE!A!;Ec<!eB(}C!^6vI;&gb46r0M}xxyc}|vjrF1wxN-Cv<iR?V@%L=k=+y;`_*n5?qL{CmSXYJY=_T8{BbDCRMeFKraGl6P>(t=Gcz+4#l`|sP*9L`!1XFJJpf^5?E7_@WJ)QeNGo@?dB39S3Br#6odBQ!Ql%rww5+P7nOb;rJ^M3B!aTrGd5=l@?<0c<<Uw+oEw`>^mY%LXe=pg+?Y35z@98E}5YCM_IZEb^^;62)?b118(jAo>dODNVLIY<@KgsqIyEk8F)68yt4?X0bzHaHwt~=M&h1N=xoakiEZ9YHmHGv_QXpjk*ckdNy5p;ixE)t476-DysW|CSClkCpMvRSkc9fTbbl6MEaXUetM1Hz{E@wBItsRE${XcYoss(5G**c>KJGij!#S^ko?zLUq)DS}6_;x3Dj=p<+?1zcx8X)tT|ZL7>cFW7sv^RjhFQI+L~d8}QGQu^MF6M7gC1VDh1C9TIaOon~(OS?1%CC)v$Q=JXAxn4AnE2LR6Qw;g8f6Mljz15+hl)Tc1MGO@Um0V8}__#^{*e1DIkLzIi(0;4|-e<ZuF^~?mfRYjV7w~dcm&>DyqnjmJo2tSMXGL&8EP<+NQ=wWajs)Uh1Scg9%*bO=wPbdy*H%i^FU8gJGM7{=BczZ<Z8(j<qqQ<qJw6DUCQ#LjH>2+@G?GO8mds5H*#1pi(y#bPdKBHakt9W~lI8!HZzOJV!#r&;?*G#26gylX4ss*`7XE9YZ7KeN#+cgLEhfvA7fZ?Q<o%!G#!PLT?7A`L6gidgZ4<nK9$1%gZFKjsFdBAM-+tUomxlz!B}0&L-Y%C5=Xx6vvgB#s397*Sc<=>m<-!v+jhen@myI3!epBu5=g65-)qaZdj-EQGNA<H-_ld(7v(yu?S5`=%)0cPI9+ghTH4eC-L>U+$Y!WZYPs<I4m8`>Bqen?=!(b336q6670+C3~QY5FqKF(^9X?jKxJ^tTg3~$KR(nvVf(#X9-0y$qqw5QU<_})+ylG$t|a<{a%C{vD_Kt{C>j@($iOk7<FI3r6_yz&)ZR6Yy(e4XtnEjYa(jVP?cpm-D;yBL-KVjkHheH4ghglSdj{ItJx87LVF0Pn7Whe#Z=rcFuWYB=NKZ^e~bMbEiV<$f5QO5Ma+%0@^;|9HneCsb{I5B%_fM?|OWMdvd?(A_i<2%=``jv|XM=^wcqTQD(gM7anl=P?V0I-1=4uZ-^|VKm%TY@W59k9)Ri+}O4G76DCVq4;&^hnIFZV`?}f$6y)?a*KJkiIdk=`{bOJyV^|nR+tx3()&!pwH-lFbF}8GvScj0QWZudWts;A8}t?b#F2gi8_>Zp@L7xgSGr*@TJb^*_XM9J?4mh-WP=-CjV&Qmxn?6SV{Ir9XM9jor{lH}hubWaD#6TE^9yX7AyEv>dl4}=+T#>Om%Ap3z9%Rpb$ifMHRJRFt+4dLWl+QvaU%j0n<O<L*7zkd`T9nss8Po{y5TeiP#28WrDr^bYbTE*^1(9KCRFcy&<^Z8;s8cpv=LQUcujyTWw)ej>n|;0u>W>;|BIUJg^M`h=d+>TO)0g9B1Zgc6EA@I!0%5Iqj^}XWyIQr+LmC8SXyYOdAxXR)bCu9bG0wi;6P4&>nUz^vNrzxLRSF|5!ESmlNZ*D)k?Qt%ow_Pl~g;`BFk)nox(Qix-Q|ErzhU!ao<P*va`CbrHTeN8YY@Rul+S2&OQBCo^fY4lABJ#(wdUY+jE1G5PD}6(2WCu`tdAQo8-dXejs5f8myn29un1Q@FpVP$%<Pg9bWrfN}tjvGc%grSNd{EixXIKpf74`9FZNBc#z-qc>SH$Mn*Q4XX$8RoziLR8PY*EA0+V&FQ~Is+Q@v0*4A)#>~C?fTH$o?>S{*{v)tsbCd#ZRu^L-C@e;bN8Nk28qjvctI_PkmlVta{X@F#XCkz*@VKizz&zJ|Na&-QQn-TF4{{w2)C+1aC<d{wxvj&xh!Y4hvyzHNvXHRI9BL-yVg)%l8sM3}lz7rQqzUhhJMGu?y@{BVwefA++nVn9fH$+#JHrg&btFUYj?C9!Rn6a~Ds&?^--U9IgX{e8FT;oH!^P$q_Gkv%LDk*!ITDWUx3Rd6HY@!ir>tTRm+LlR$yzZSp7>-w3Y&lfFL*Lal^r(ID@5`@l+}C=+ddkc(@YS_KOJCPG2YWv{Z3@DNf<V_b0@@;HBS@DQ))YTPSimbVe5a&v+G=lP{1FOLh5(FQ%Z!G-91%#R&gS9$t2RsRYPKa_X!{Es;X5Itt~+phOZxeQs6vsphHs;UIAk8CrBWUC-WB5SRLr+X!y(oNaIVg}6m0j!(pO!h+vZgqh20>qBfJNrF{lw6iyB$&R}qE9?#uXGoo^Hk$Q%RlMh_)Hr6l<2USBKVzmj^v2hD;4OLy4T4BfPc1dY-;y*#jU5XBs<4K_W=MtwBqA+Oz1U(AdC^zOq7?9aSVhxpH}Zqg-g{e;C=iHlGyKu6B9I^{wNK-l1DRSzQ~-j?0LT++Fjr%lyPwOFlJw~JzCVxZ_VpJu06xjw(Cf*b{&{pp8CO|#FFpv^P<w7<bC{S=wu!LcENGTY5eh01(Ud_a3=ixn}M&={*xqt^lIYm6_K(UrtN-Uh(qUA4$)VUTr4$dRs1dm{y=T81-NQb~%A`oZu_dJ68LzR^fru%pMb_d{>&`fKU_rwkJFk<d5j6I3oCF2ftKhkQemBM<5S3lUZiEtqL+(l~+oVOq*R@3!!n<4VbaOlwZp7crB@lhZaRImviYjFVQ2Ia9Gw@ir`B`O)nKRA;tO>t=*e{*7<I{<Q7${lFnZ*&PrDzHEcE`S^W%>y#uQrLFqLSKu?{lOZzrZsK#U29`T)ktrqZ@u{6HlcV#facI6jBY7Ih#?rt$<Gq_WXz?dux#lyyXy^;}7cRGLcz-6YS--5a4rny+3bnmsj+5=t@V#6f#rPoy7yQI6hn6k>oOj@5>Q#mWT`vlW+5MjdQMsd7W^p;3=%TNl<g!*9e&iXeEfPBF%N76HnXWg>ax0V*m>CpvSczlEZ+-=3R!zE|m3zQhMeVa<_zv4A5d}ORC=Fvf$iJFkwntK<l+r5A=*cc+Lu(6dYqLEm`MGSMjWyK7XL>hxr+}xy=UTnX;vKw*(YOPQLD=-whH((efLhEs`CdhC-JY8eF|!&@a@ZP_X@g4AgpV{C^~p|f8eQ9cDUy-D3D@?hFLR&}Jm=Rq^TK26`jIDUB>R7!`LAfLS~W+gG=jCv;*7dud>?X^Oc+Ajrb6IpPX6sh7Y77D#6Htf!V4l<BHE4NkWtG<l5k|)2eg>4>E=_;u4a|)VMEtJbaLEF4TOz=f&dM`do1Y%)W2-AD%#*fI_w&FQ59OK!BI0309*Ws{+a4I{WVt*B;HxUJvDd_)2z1LSu0+w1dVGk-s!%PWo}LQO;RDTS3^Wtefvdz09%^BY-fRa7~}`BMm43$S+T60oa=dVOGZ?{5IvB(`;u=T)wWTvtd02=HP?6*T9V*)PKUxw4=EXcx}1)Dz3Bp^82%&$n_&;OenI)D5%oneL{RvNsHPwn?;V$?mDAt&$X@JNgmQ|ZU75bl`W1oPqazSWE=4^FfGQ#?L^UAPD-*`kdlJEbz}2F*x6==kGPuHzUnsdlBcD1jF1@s-oORS=l8#;%Wh0Jj$koK`h`~2YEpX!Sky>ZorlgJp4@e`t-_(p-T~ya1cb8Br3q{y2GYEQggg4qdwKnoVy0?F&`>*<@fcRWaRZ9UIno}e4r=wc?sceyDA<ZvK6N^Zr2Gz~`E+11(fd%RC0}UFQ6kJB<9Fd=H!ef2vv6Im4nXc0L1d2jmhj~ZRqEI=Wk(9B>WeBLOy2BpG(<E!hVmEaz*!>lQ;nsmfJ)<f8T!L?xJn?Y-+SLJHLW_>@K+&q<EmzlJnYz-&PO5)dwiP8{66jL`Q+oZypaGh*qiXk<WXNj@gsAkn{pk`0sIDL#V`|Q9Xmo)X98s_5!yQ;31ys1Jb~t2_qkCNv&Be0%<?(@8T;@cC2WzpO5R&uaE-8`urgV8Xfbh8ndJL0P(KIDX$tS(O00F}mdHb>2k>tDm*uOEiE*3dYVxXp6J$(&Dpx_Q!Sk+Ew!x^%&73QUcwaFkw4R0|~(zjy|3fV)tatDdyouhqpXp1PTYfxw&C^|RwE_pb9LGjI@rQcpF+9x-<h7*s!llqM>Atd9*4P3)fmeDjTO?Wy{cX=j+78)_(O77M7_+Fj)t#|~j#020~_daqj_tI^h1~VN-6Cd7IK-rdC5FcYjy=YYELIvSi8Q4PJ-N7)2QlTM54!Cx=oU>UTbpm^;qeMzRWuTilC~Am5w8842+Ss028ID^cHbidirVHZDuQy%D^p8Ya!@Py!iLcR+%t<5F+en+>0C*&MrwdD1RR@*v=WcQ5y$q_iG5t_7fTeB8JpRj&-z>8;GjG*TRFbc&{#+kHN-1cqWAPrqxeIF!ZkK4TLsA5Ki-_v*@KQNHLOtvz>$0bmCvaZX15+gl=Q$`5056~x;)BIvV2EF<e+39e&?G@+D`;}oKB~*rHuH<-QFhqvh6fU;Fqrky>$QerfEIn+zWovCBfmtawnEV_*+0(XN&G2F3JhMo$<IPYN-%1NH7;J%ou3ejJ9{)t2BH7oQG5twsHsyVYoZacyvJdBLPwDc!y(8N-rA4Ueted5Tp){`sndIp<lbFvxlO$3MdPZcCpZfbn|I2yvJilz*vQo6O4UHkG=kncPS^+%9XI>*SPfIeE8B5kD4Yy^iC|%&ac@lVddeg5SOB6S0e2x(zrjhVV^#MtzN##`131vfY-J5unVOc@_!18@hu9C~NdgmO|Gb+H8-ucbICZv#(YSHkn^rp;>oP&xEcQOkzWb!{q00*<?$%ZNR>Z5eKd9YDvfCl6$w)CRj??a4GYSbK3lTDd_c2<-{>XIS9oi`7If4}sS81@ER&BC&qc5Grn8t+>`BAgcil*NAp(s7uHfx$dfhRR&FYSgd<#`&?DL&XV>4G#5&G^DRve6LEk<dbP6~F-HF9+dv_v48fS*BHooaq0i78`v%=c}!a&R-LPV7Akgh0xC89$ByQ<y2YfN0ra@D2VAz%9ojkfNVG<eR9mwF+hfVPn|n6XM0}y_HB0T?BpT6@=h3|i=fHbA43SSa87x<gP_N050M&cTpP+XzQK`C2XG62p;zWXa8&L(Fef-{KmU28yAsZhwqF?BC1*lbY@M3fB&>nkdE_?f{8X{mF4DwpQV@+o-Sdk1=m$LBFPbZr$DP*DI#0<V)4j5Qg+(rqBRcX9t^hg$2M|buxy<r>u)_L^ormZ=#|{)XUD^qzQspA5X@9}gx;UmeF91b;f8<VB7a=856?cUi_xY_edIM8LsmD}iC9!$GL=tUUo#&ZfHMXnFl&DStrfEjApv6qej~OB}hBHAt54X2%wa|L+VuN1R?q5<e0L<FfjVNFd*+A%dFMXQ#2@gWKXvl!0Kvj^=NCkwLc|m0%N8tn=us7Y;p*$Td7Q=^OEFR|hhSB}F`2XkhxaSUV*ZPbSZaHJ*Lu~K2zMh7sERIB*EF82^Rx2tuP8Yq`lIR#0Vv#9adlzcX%5i%R8?^NKt~BSg(JPb0DCLtKa97ZwcEBP+E0=%IqnG@lokal7q_YkWWOpc&zn0rIxp76s=Hv<pb}Ws(?O$^<Ki|^Wd_b@~myOf44evsB+zi(GrWMoq4e37nc|-Lvo^Kh-Bk%YqNt5?n5(MKxq-IdDjsrswQUeReI1I5dNRW4vU5jE|*Fy!|D9kXX)LZS!6MTCr^ej1V#Z$vs4=wlb&C>mZN>4X90zGnZgURh*O{I~zd~(}QMFd5SAs&2kUE9QjJBeFeI@6?UU{j`*jZyL%I8x^}mOzqnAK4s0yj>iwu=4|yCe3l_GzSSc|GkB<Dg;PA@pQ*$R{Lh4V}jJ5U#R*6jyx02vaUU(!N}S_M6gpb{11jtlxd&HZ1k-~GdG^HxnL;JR3_Wuha7Nn*;RjzDH(M!%7|<sVNsY1TaL7xAtfAwHc&eBz6N=Ou{Ef%({>B4V&qK=?VR3H9w<mNs*LXYd5gr5XQQeEk;Mzs;&VFhQmuj#af1ux@`7BRS@AZD0NX_{JvR*ePQ3GNa)_~<gDTgM-7GI>sH4T?bTTL5hN_+(TUvcm6|g+3Sn7+xBUTB90Z@j55lG5W;XBE#L(pK6D0EuD?cP4d>h;98A)GBz@^F`N5&~qN0{Zc2C_5l+oDKj`0-XvE4Im5>1cA2_KM*6JYXOI3@!2_s51zW({A2Ik>y7S}Nv4!iN*U#je10M!zyJ^y40-}@0(An-GSQ`H*vSNRyZ#3{HZ)Wcn{)5N`Hn>zlzp{^EBPvC5oXkm@NZ)oQLg_f5l0lu^_V|MeR;D{CU4D-x54b8bj+_Rxz?bmof-P-X1z2vuV-f@SxFTT)%YT+vF8u%k6pyda#~o`CKO8V*~hnzZf|k+R4waFiARPEsy#B4IhGz7nNyS6r)G<Eq{?I+!kU^-nUk=cz5x|QgW!Qka<ow=d#XYB=Jq45=`CMliUM~E06n6e?dVwKH(g`P-t~IC#_ZwYnH=iceepm8xXtXb2MusK5GP@=LYgLIIeD1^_%}hn6`Y`VoAl}j_gLpLT?Jw6om78W8Af|r{&9!vtU$TwlJx1$1y;5cq!q}9&I_EVh7M%`JuX%Q&f9EUjal;xN#={!KeLza%nds@)MlxVE&noP#IVa>7haCVgbL)QRWM2`&s24bWCi3Yg%NUbX)x5~B4nY4%fh%g5nNmxj1a`Q;05H_>Mxllag@GG*+w1RYjpD5+_o(p(0sfw4m1uZM&s6wV(^>O%;ym0J<~S+klR7fAYiUuDc#(2!^;nw>FeM??KkH@t#7$hn+nFktOunUrCq^j<IMwKN<C(H49v)I&B)+abcdn79gL3(-MfsHmtBNJw}y{bCqL#jw`+uid#Q3cmvV$W+gqtA?wM3;V{y=^z^V^CK-d9U=7Aki_GOFBPU5a?;G|t9j+0Jqz=@8E<HZg7`s5_G3Q0B#3=38V4Q;oYHL*WK4y;NA<j>T{+UokKHVA6ISO3(II_ce299F|TSRyzayv>Wz3Z{jHbz?)NdN>iSy5RSGl2>a%HGY+za}JBD4jhY&X?n`G15VfbJ+($tAZ4sIe{!iMTeZrnl}Y-zJgzUBtu1mCie^gDgI<0!vigX+3JqejF}%+)Zn=#gF8_ze(@zxfv)txQ^jP^w`qZ^E8ABc6UFEC454mTR@#oq)<TTZMIHQ?UQ{y?X+;a5p?4^98k1;>%%}_4CWpA4<zvgEp=-kWN+^asyl4`TQ4Th|I%=?iXU!QmH_^-X@Z)Hzzxh|jQWoRHApiHN%>!T31c_SfGS;}7VD{b3DhGfRApUq~o>X`jH3}^^rh`iU^-8^d8w0m;=%DUN39ovSf69<DQDlaB$)_^I~asv&J!y8B3rZYhg+HP*=aqA@Cr#%~WEY+d&pId6WI;9)4i@r78?q-yX{Zc}NNJ1inYNkuqf>0R>OF<=&LLX2#64p5m1e2hkfJDZ$1UwQH;hssG>XfdZQ<idimnbeh?77KJN`D|pf=Bz3l&qQQ#F^C9jr1c(_i?(CLdxs>ye4DJaFbpcl3e5<mwE58H{akm`DAlpnjp#Q%+fK1l<CJqO4I}0s{G8-%b&+FTx8a)YmW>UpUs+N>G7Cr#Bm}C5s?Uwn21mgU3YlIVTWp{8b`)t(xKrY0|N(gNHETXV*v&P$N7LH>eDmQ)PX>K$_bGVE4hhyTp&k74u>N`rKwnzCV~$g4Q8q4qM@ObIvC*a@Z30!9EuGRcOsNfu%dIPkyke`H#khnU_f$l2nKHi9YhBtlGwXWZSQJx>7_O^w+20XuisSZoVnc3oiZ-#uKu%iNC4xEpi6(z|7zUvYXpRJm)aD|l`-o`551~0TvUDRU3IGZUG--F()s9Yl+qY?CBBViH(NLTvXz+*RqHRR^JmezY+jc=hKki=w%_^KZQ@Ft3kXbPV*zQZ9Wx2czBa6EdA5RH$>hUkgG3p(#Iw9Q<d}KG89T0<pZ%HIWe^v3?-|gQc?9*SEV6cmM3gV(&3hzKG{QDaL3f$b2I;G-TUBk3Fvff{eSEkn$z<3*;yzuo+80zuGku^kiM#TmdFk|y2qVxgI}C_{)swL@{ZJEU=*X<f`>pd4g3);X%TR!!noKSh35JPM7k&PRNPTRd2S+5cc3Y#s%x0d=Y*(YmkZ9vHguu2=sxJF8d*3b{OS{fEXBGxL4nZEd_S4il-Rs?*R#TgsyPt%ZIr&%hp->=)ey4A}j-nG3we(2trs+-l%L}>3)x9lcCGOUJ{z1*5f67C@?k=TP-1p7~h~l94vA9b`CKfDMu%I+>K$Z%nV#0)q35{ligwQ=z@cWpMthE|wDkem*VnRm(=nNzS7O1gU9A$a9SkwY>;9xOXEGj%Swm23wu~e|A4+adl08J>M&vvcuvMKwfGa*SxJQi&qEKCxKq<~M(srm8r=c$YzUr$HFA=NV<KKIo?lj}j_Rs&9mWD-dxv_2^}wb9ADwe#0IoYSGoc9S2czmG<_(qqbh*{fA1(T^<(s;$aa<yocjEZ5a0f^a*B;JYkEmtHkhqM&BxOlgX<*DB$xDX3$N!IALb$T*HNo76U4s!Qyi&#t}?<F`cd$6a-&k075Q=zHRSdY?9_+s2IaaOO8W4I<$|MC?|J+q>^Dnw>;(i53~E8&%&x1RWVz@R>+3f<XamGI1g}5vU7=4g$1l@NgVd4i(Ix0*MphVnJ{afuw>9C~yM!;LuPRr=k>iJTQ2uisL8`hXEoSh{%QGae){nid8-`8=4LQ6cG_nYwJuDfB*pkSWHMr2LzyOQTdr3`p)$iNfIUE=RH5#Seryu=SOn?)WI#o24VKtn60X+Cp+Kgues!pgVZT!({`@Ez3wd8KFpfVxJjq9_im(*I?il{(V5Ds5=HmfXg_0SmZJ7LlB-i)A-iTLx28@}YuoLt+p@{1aX0+EskV`g6E?vUQ7VIhyO-?+yx_183lsoQ;KHWrN4hDavSdSMgHyqAplsd^F5~Xj{2hh`_;(_iAU+E6dyhFOCs$8*wMF&r%E=a!WHa^#;+Zpi&-z=}e^cRE;>cOUOyQ7A(HA$Z88XX7!v;iz6f7f53W(-TnIso=OVT4ft1VR-X1G%~xugxsJp1iMFTpAS)AYBTo!RW#y2VVtA=jT=<E6_=N%=IY$5)lLW1HHzR`0-IIE_XV6}1doKGYm;Noo>Se|@AULD5D&MH@j+%ttq^qS2-$(5zmqVyQOG(#!-_OTa<mGBI&ES%IwrGXW>n!eCTWW+#>6b^(c;%Ru}@6HUcgYU4ytLsoXr&hE@xA19~h<5u0fXLsG&vvHhFVpN5u9VEmo+>A@kWBh^5SeIjwiCGs6i-rk_o(PK8vA3dzO03K|Z|cecRr8-c=Ui*LboX}3v~lyCGuK^^-*4vJQoUVCIyKa>cW2GsW4W3TG%`4*k(Jt7L}hcq(5E<MdY4T(nHyJJZCr7#wsXf;BDF;4lr|Tg9jp{~taQc^^a2x602C09jO6ivKp+zJq|^8T74p?GS8NkH$n&X7r~!4PJ+pXsuW{ne8$j@ffl@9|r>lTS5ZNzL?JBIJ;1lF39wtb_#PcvT3I+P`v4*5qNFuQtqoV0vg}!qz=XhN_()l54G>_UPCnp}T^qiTzFRv7%v0MV~RITvrobp7uTa&uL&5ZpSNVNDc`y`vvf;|DWoBzywAn>1>fS3e48^Pl#vLF<!nZDZ#vh={>T+Y|@-tSosCPNLZBK7v_rF6C^Xf+&h1Q8oCTE+wU_qx3r>+K8Nijw~fz6N5^nl>vh@XA)mc}ISNfop_{AQVBO$T;+ff1TaVQX-d#T^M!6+Y4d7IPLo?X)zn=e<p@i1`ZAmCqQeMDuPR-L2dHE=CV?eIgInCJ2_L~78VIRSJ4Gn8>ma20m6o{M@yZ|wFf=iNK$ckg!x@iCGfb2wS^eZNOIhR1mejyT(+*!3YE$d7Ib~&a~%?aHA_MRig~uctYYnjRxi%@UAkJ;oa~??q2QnNEr5g0to*|6_glV$V5*#s|D8?gSw8Ua4l#oecHBkB3BVAU{F9`xm)`g;KnGSiEhf<RuraSZ{%2RRX!uOv4992_KE?&>!#tI1SY=&nipiTc&zSHGzG(7<G%;?o0wz^kt(O%af;bF`62oM1s;7n31GML?s1Xooc(}7m-0G;o)~xt1?jO44Ft7wQ6A~o3+#&!-wA=0gHRpJ-4IyWlmvVSw_wbaOkJ5&R`khR$%^q;IPUI0%?qgs#=)LtsR>4x0s)*&5nQ?}MmX|zuu$zqk8P5?QfjmaaPB=@s>|9jc@Mk0~m}JKZ^W7vXI7ItvHZui7LY;QSLmI&!*D1M3w~kOvr(sd<@j)#d3+M?bp>ZcO<iiTz+idK_;kl8aEUQSf8*~P1{w!6`Oiu<06=dej9=|0X?2;nNZ`8WT;9`LXdNic@U1i=8sU4I`7SXzSy1f$l)cCV#+_18NdLR{pR+gm%5a28a_L%`1tvL2CB!>)UN^Bb=6X6>PEWl2QWa~D6b;a}}680}D6_tg)0$@i!P-EgdaQ5-0;I3z!Q_Vf42r^PTyR|AV#SREW+lQBWr=*6m3gVkbaLzduOF%N9HU^%0EoOh1x0G37Lv^BO5!PW`ck@8~8XNE%`kAxSZ^_j@&z&;TF1nsYTScrfnA>6RqjD8bw#=U8b9RST-E&Rep;IMOL}x9ELSRvHOs$nE*Z>6pvtCH9AObklf8ANwQ5B5iHkw9*-ZX0fAT#g?<VwwvVY4rfmhwcw*N=A^$X~IXvKGLIinRIqB>P;6_H%AT+?SB>uekbGilhpPEE3F@rLXh${f})u^|8Fzp(8lI_*rDbrhui`|7bq0q`SXA^{v!#37T*CP)0fjrGMYcTLJrls+uQbMIq<FRMB~&`^Xe%wOCB(t2m?M2E~R{eaDyV=JgW(o6O2Q<8o74e2V|v=w54?+ej*K8YcF{K-$Cxeh%SL?vvOp@Cx!A3}}2um`xBzQ-J+hx0Mz>K%SqJ$E!FKKah4}`jOr)n7_%ssCKDnv47ofnSsNe^m(;y)cDZxq3rS(XhkC%_IMy49Kf)NBGQROi-S<?E+1@;6CLLb!85`N!UivHcnoV55L$KPh|KiA+yS3ea~wogbsgmlQ2paD*yH-n{7tNlEI?>|q;5~3ySm(O=IbxhW}Fr~mtcN6+0)ml!R_+pjHz6nGB=rS`4+zZF6=iY42Z{I%l5C|6Q%{Xqck^5-#EMt{a`*vf`pEe2NRu`Yb;rpqSN9*1-mH*on`YwB>4<-Q^JO^3n7$|Jp;t&-~B#>dv-K?i<NkL{Wl^i%$Uc!l1=K(esk#5ftIVmbP!G!fzpfGxHIuKwr|%7gbIrh6$6|=<=cgz%6zw<vje}CUDqW-q4we=E=UDGR-Z-lRocX2y6*P5i3TK7K&V^BFqJ!j4-C*4yp-RxA_M^nCEc^XdNGbffk=W*)^|Sbch_;tOu*V=_^?}Rx`X0j<O3(%^kzA`=Z%Volmg&EbGHt+vT-J%@(dSiwtJ~%Uj=Hp*VHhi-SCaYR0vdH4_uZ-#2)Bg@s`8K!1yk2p^v1<bhF5<gt-W4FJ7ieTB6P|>d^K;i&k=6byc?816S9Q;UL3Hs%#HvWHm6gC<-*#9=Iy=1n=V>P)W}$AxZIU{&&gX-_QC?Ngom#I=-x=)9>mRTb7KzOKnz)naPzbkqNzy)JG|$0D<!`{A^Uh*^$r~%h|zV&+Zz{le$K;`dg;6V_{Sa1jPLTc0ox<5%dDruG{Px2{QM5Mp=+>1RVv(^4$|4|Nb=!p_zI>M|MZJd|30OJVTRx{j<)tKTwVPTo@xGQ8k-(d2CQ|V3_Gid<QK4!Zxc|CG#F@Zw14>j(ilQLqT|2J;orxLCWjj#R9kBX{15$^jq`^jJJlw))82PNS$am;w*$dLaAlIg9x#s8L>&2mOJ|EK<~~Zw%1hrzUjq1B!2908EkFCE&gzvk%{eaUdC)<@vSv-2q@exgAg_0)h=v9L9h0Qh#5fBgH&nJyk%9b)L9Mgl69nEXjI9{IYN-8YSQ@i<1i$HNKU{$1kFcWnc-m$-Na5dfu||4H1HyY4zimAE@?ucqQ*mIaDlt$Yh(e{y|<2+g|Eo%qCt8Oija^=nY*n!uS%4)!BH(Uw{<nT%0FPKEWgdBlrCijdOxFIxcFOSDhKU#s4|9u33FZ6n$TRH&Ul;CBR?fj561=mNmC3;Cx5R%iYyrzX<(XU+?aejQXtHj3EZf0LV*HG?cxg<=1(rdLZoXR$7wJj44sFN(ysoLN%F^K*GG_$bgKhIu3ti`&0?LQsyI;oaCSFzQ!t*~rFQiyLt(QnBWpnrA9+8F`9G`+s4VmeqwWs8j{m6Hz{J$co{03|3m)wz<%7sqF(HB>Bh^e>4!HKETn^}3uResC$~9#nN5ysn0{zp7xW8h->l4e9W-Q{y8%pb<^0e%DXyW>x@$$iN5W>fje|2CBnZG#{%YTd_S2{kQ7E&lO0%_n<&&LpezmJ73Cc7L8s5N=Uv7R$vk1J#1JLBbqUt&)eRZ`iQRTZE@fH$i2DBu{9r;zaGeDy=$ZkLWB^EG8={O;kqbK#zbsM3Rrx|)8IM_wCMyfVkLp4_R&Ab-#Uo6!yC-ja$Lh?HMPnXcdQR>X)X+JS*7MzWrgZ3Avi#kjV@O(EFn>&*ZRqHB9UUclyN^_DSEno;^MVLLo9*NGNd+~C#2Qo!_bKi}Hu#^>HaC<KA%|BL{qQZGDGo)I01V1&iMhh11tP*F6S?>X0R$_Tn~C-?WO)yfI_exnS(=(h6b`grdJV7jpaPW%kpobFum{t#7|jq79+4fX3$tL1;LZjmoER-1y<_Hl-kUM$H-|0?&OmQ-`E`Cn6(5Md;FLG3X#PoZr<fJBTaKg6)Oj|hET8+?GE1C2PE>jA6^Pd9*hyjaO(9NYy2;<Tbxao~ObkeB!^h`1<+?^ZuuD%?huv?CyZMWCFen{)96C_-M?%LM%q>^NtisW#yxoNR&C>@@*grW&9V)FGlw!Nv;p7~^N240|l%2tyQ!B5DWzk(C&5!KbXHVYT%&`Rbc20tC)zJA`;zTg&U06`h#OT~(2Bq3hz5OK$bRFQ5?av2F=abE6#Z<b8Y$fWc*0p3dnENxo76Bv_YYPYtVRZkP2|7DZqdZaZ7R<%5XOz->u-Ob;9`;|3aC9KShdU=52YE=fllSbaF+4!yLUrWWyw6xvt;*=$(e8jCAkAlTzxG4y+FA%9X?Uz|egM@1FSG{~_B3+wbT`NpniGI0AwpxQRLEf|Gk1eG<4Ib`AXANC_Zg!`5NUzIL3vl(+4qgDV_@@b&5Q2u+|Lert~*T)U<MCyuzfkRvWD<#MNE#jdDXfIsie=S(or9TQGdL15mN`q7R4=J~1qfD?0oWCDk!N%M41ge70@L~P}swMUm%hYv=6{z1lUH6;&vG@zLsF*2!&S7Yy^(Q;yB-s4|4TkxlEet7#3%*zS*+G-X1c)@gJHBAZ-wplcEs-0%vu5a!6|jS*lZ%PKCScqy1qXt0`AX)6lxuCi1U7`m#|^*$_3Z?L6@=}HZf*2u%FFzB!t|bpR=P6{yl1*YOfDD}4V(6B8ZF+6(4!naLNYQ!u=5u}1@kz0SG27`>(lxpwTEor`k{v=HZQWbR|+Ls&L;8ABlt5RHaA8u+5wUvPt%h26T~kRNRT_UEIfZE`O_u&X2^`56j;R5wp|<6rW-0!YA^UriUInJv7D3#`$6xIF=(m`Hz@y^XB_n={BEZR$tJqYYC-Tf@WE64WsDt@<1Wj0PTq<{#x1Vf{#`X5t~jG(PbVJF*3Ah7WuECy!nrs}d5<x~Pl!tS5BOYuKQSOdpoO!$^WlYr^6A6JB1+$2oubdT1WPj#{<DO4=<`JdKc52Vh`hFrTY@ZqDHYZq8OEq;zJMb!VhJU0wuaK)5OK+`o6tstcsC0ZK0IwYSXM2#iwNKeRd~ArzzmoFbUU~jzuIqjMZH*FXddOXSUln0C;g}Y&i02(z`<)Y>GBsW;E}Q`Tq_VSTCx)@xSSA(2m2f#ZdiemZEtn>l|dgqG;ilQ2T=}LMQ#K6iIbeZtiXf0+;Nao**ZJ2eEpVkwitrEC&A+FIxi#S5kjm4*>nYq-EY_?d80nX$Uz^8*$ct0Bb$R$Am8xfCYkwl$O)W6#~b`~P3lph;jmH!6^l_H<c@G58k|*;BX=^Cgz0QfXVj(95DV@zdp*Ox{!|JeXJEOGV1^v?75*5_Gj7OEbOU9l5g(ju{}pIj1+Zd?4=)JlS4+#2YrsEnHqAS4^cI-PPDJTpCUD1Z$iuRN4{UH<v%wm5=l|z-t@r+(`=@uN=Ir3d`M{%lGCU0csuIcD>X@rT+#}h6;;>ntvyCQ5WU2~8rVn>2d~Di<&Mb_<C?p>=lzPPE0RaHVv^o>$wWI>fu!=55%?3eDpDa)l3geS%PThKsrEv|gevV^{{XV|j>P_KsD6;XC;N|=nkNh*qXNd?)JVIFyiq>Oqz|}=&{1(v^J(B{fY=O^DR3$KEMHe+cA3%4<I_2Un4sMxfmeLtmDAABP62;J;lO|JKCypSk&r`<&nvI)6=7ZQmSLdpL^%-0(212O?cI#KpYW9xukC|e>o|F@(5-07rt%ykHR&fH=Vhp_}&sWKW1kVV{#^@jtbZ<dlmt(3sv3Rw3iL2tDOpX;l6sg6t#Z$wT_-$>!eLe>cWtAmwuYJS9BHL6J=^~e_K0IUt#*s$smR0F6Dlp?6Rg8eYL-NXHz|U15a{%a$H#muR54e_n57q{jo&Uj1U}g*qeM5KU?BG%)YZM^*5h_MOP=T{tN+`~Gzi1GaK#}ovldi4mpGLqm#QxC+oVqYIM|Y(x?%Jr?o81pQQs2v?oq#r#9nIbPFxL}L5y2i1cM3Zz9l%UFxgQ)!%7|M9-1>(%|E#i_kvI<KGVwIS(UCe@F@PetDosbz6PoF9MVVZ#?h;}>YLgZMM-syeqn#5D7o<BVd9cXX4kq4#68jL?{AzkY7<^tg&Jq);`>-<uP`*%PL;tap?FPgNt;*i8rIUk!F3;-$?!({f9$Rxsf~0vgs6=Qe;Cra@>RMH{#mpwk*@Yd_SQBO5h?hpC@KUtKfag}sK-P2}Pbfxsa09L!`}d>1#*rrF{VmF7CXx;`nQ#1`#`6`82FR#Ejy|_GS|8V~^5pZq*27X7E<_H;=sXyb=`!Jo8&t)HJ+*~2h*h>+#IbTYZR7W%nDgtD>DV>QMpGDBkpJjc3P4-!KBK^hCbDf|U3YvMH0^<4lS{ONIb8Y@>Rwkitj|9Qs;P(OJ<u=t?;`|R2h*z<(-NYchREsp>S@oI_Xzs0gl3`i;!2l~_Mya=-2fgg);m^<disE1tJH-mv~t<ztj8eX!}~Hfvi+ld?`U!_5*k?Bidrd~x)}KpcEYG*WET^05#i>|(R8QC7r=*H;RVUUE53ewNby!8YU5-$fAgs^q}sSUeMqt*x(zF)8ju{QnqCrDa;;$`KaUmK07+B)v48O^&z~(CkFnSJe^f=r3`<c>+dCIng)y3AfcI|btQZ-Uv7uW8*mI9%$u)xl_rf#-dOu`46In)(RieN`8ft6Xc5GjG5QsH^UXJ1(Y1$FuO*yAK*5fKN3y*uZNcQx#zw&P+A5K5<^uo!OA&i4lGD7l!0rB6)Tsc92)LwK~;gtk)L?1|yV5+dYv_k4&5C;P?age5QD`Mcp*>f&rGuBQ=JzwEB4J6W4Kbj@XPXOfiITHamkCQh3pX5lh*AispfQ%S{u`3`FOhDwb1tkgT5S0{KSOizkRwqH|U_RDcT0LYFjzsfrCqEIDBt<EDgxo;kZv%lYz8sT6@+SBnDNO_4vpm<r<M%OlHw8OqVvS@@NtOlpoz|lAAq0nfl1OW{hC;T$v>Msu$GL_UqE%lhTII<t&$KMxBU5LHs)IOB;5o)|mCrI!S^*#q1RFsRZy%x-8qM=}7JRpSY`i)N?vk(GN<cfs`M;s+nT;4=BwkV1gr=-FUPY(_fp=scHtWU}%pgy|x_!}Dcc-?=YefQc?RI2M=C9-Ba7r6);ox9sBgjj=Slsub1NYNQv$^!baeAF{b$EJ-7y<vkSEGHfPV2~n=6$O~^uF_JstWhHU0zM~X6q;vr4+Sw28O+$m2_d2<W+x+NX8^b3t8D&A>m%nqZ+9M+gUZ8f#BlfbTMSUcyfmHe;l(gOMq7H%kKf8d<#u-Zx3xKR=anv#;}SWNd$BjiOwBKgAh-KG|-S@k&hOpz4Yr+EJkwAVu{J9pR`M^rcPQp*sgFHKd?ge`sS0&FX_`+s%Y;StHZ}i*CtW(%WKGA{{rQmnEbiPuzP_Hc0Afb_bIn6P)vw9_m~b9;1P5I+G~<9W)W6_T(hQB1KtUCE`REvx|<VXV({s`F8VXrZ$NSGP7H7KuLG#!M*tV=b2&i-VyC6+62MV-hNjE7xGNXxwQ4f{F+pOPl7!96T>DTo=~$>rjy#y09V7PaNhGZzC5{ms7U|Z1E#`faU%}>hzbOL)o83;M7(%DJv^Pb}gmPWu_l7m5Py677JwDMwNb;10sd$v-6^BHldQKBYHC=9Nx+aep@w>*wwUbs!j-m*+YVp5#mER|ng#cVWl&?S(<bfl%-eH~2Nr+F`Fe5~hP**MAbSKh0PLHE{EUsuEwiWf8Chk?~>M`f@VSy~8{MTQ-uVsbn;7(N~nB_%1DxPzkdFV+x_#rl?)jd!}*{L*URE?n1s+7yBfVF5dY}#Q_O}`E8Q?E{`<Ei~#6FYn=73SjbH?1W+vvcI10I6DV%X=F9Nq`1W1G^=$Si0x(QrNR}cNjHH#~yb&QQ{=;Irb51Ao)Ai6GKG#(1hJ45?elw?v!_EDm{C5YiE5p{z1qgVLlWXWC$vzS{yhl7ci=|Zy!M=a$qQFDKYv|<`Mx&^J>*&DF;J_(t$`P<4ew4DV|ru^-Wkqa7Qa#AZU*%GD0798r$kjkd+8yh({lwkTyujQMr;p<@!+{t7L!H?mts8Eq|1YR49jA)SmM1KPi2|H!?}3C8*Tf%Kr$X%0<adL#Xf}VJYQ%I#>2Noza|Z0nl>*4|5ho74HHYgpTD;#}tssvtfCxRrzMOBs(QSJHfaDZ;K%8up<0N4}G2e*09CX$U*5`D*i{ig!-k~Eg)l$k8y4WUw6Zk0b+0|ez+{9;ljYRPR8HWs%0)qr7PVdPy*icnZ)&7D5YlPy3C*elbM|Vh+h0ia9q5pj~o|GjWLWl=HTb}K{UA3pZkY0hzs(YFO(jc+8u64!%P5GXbi)db7`zt6QD_iEf~P1oaALL^`?UtQCW?yc5(vFF3JwTXwFDQi=J8pAXO9&-0s+5or3#FGONDAWj3@QC@3}tP$3S@R)45q_&;}_UT<(q*7skqfSK<XMv<^MUF?6`OG;|9^qv6V^j6y4mUr>@(q|YGYFn_;ZkCqA>G*+ufjiL*lLmv(Cb;hfev2hYyildGXgbS}KwekpYH$-=`A1A0Y6b-J+#rTwGa0i;HnZrizgK{%ju$GhEi@VvWEbVVYlc!KA`(iln2GgPWlt{a_7*=$Oa`;bMYBiiqbka3Z|wNSd*({I_@<$G_UOd;9*c{gG15&xc>|pt7LQd&djiKsH&J{r{OLV)lwi^l{ooMFOUfUogd9b4J)oH6r;+vfu1i00M$`o8Kbq##n@L~X4SEPXQhDo950FUVK{f({{+*u4H7XLeD2S%G57&9~477HyBAW$clNf?*t$p)<$nR8hc45NCbPt=+w%~xIxNX7htF4~W5rbIW;$5<GyHuZ%JnZDCJxr1t9C7ydWY>#iju6-*iR%*_6|RpwI5CfB>vz)wmEIH(4?FfexMWvgd)J=|n;*Yxav{vwy4j*v$nq-H6D1AI7zyZ7FDKA^@UHzinTar=iLq;YpPN#>$zNu3eQ>|%Kv>84Y`)W@^uuo$OIF0hj*Wv+V$k6fRhc#>^nWBKa0$CMF&Hl(uv?Uo41st8X)qH?NBEo56)=0@0Y!skVUjeAVIUDM!{yWk)<`q*EwH#;0cgqAKW-Q!iopEm9P)62*hme83s=C~*Ud{l*$^(YFDD`E9N_59RGrS0?9@{;Fv5WGAP_u%e(O5&`(si6)96qAn)LhvkD*};@T5;$`c}7_b?Up>n1A1ka0d4RJPdTyBu}#?G@+wYO6JR^<WhIrpsmKACMH<?9?636sb?m#S%D8zluf51%a0Zb%&?wz+Iv`f7uwGvo=bB8jbQ?5=TWq;S&os4@Vkfbv#esqRcx!XrPt9uMi!m;BGhhHTrUzxIAF7nKAb^H1DaG>K8Rf~O|vU+NV?I+*PKY*X!Nq?`xoTcg_;xL4$;QBJm7fB{mz5n`g6Ig>FaJu021u;gN!nRp+dCbU?^TRO6v57lk}*F0+xRKp~fMoHhYrU!U%X`emiKRq3%T`>C?k02k$sGEepJp3_Uk3huVSiyizIEhawr(NZ6}x@0LQnU=R&6%049@5`hL}vO6Y^EB4<Rid@=Uc@q(Qhpzqs7s#DJF==$zsmPO~;OKianCVt<dT4!Q&Wd`fi;7$e?hCDt<WXQ*a!a3{lA>xvc}hcabOoI24VY@b1wDGrMCDL!kOZ&H4wpp5Q&6{7CHF;ELX>%btE4Cniyi@orf3y*Ob4oX@R@?$0n|AydyO@t<);qD4kDV}u0U9TG3yGlua1Xgj)JOoa$-bF*JU7!?0P-F14PwBgx5#ND$ojQDg=?QVc{&?2~~Cb&wPfJQ~sH44toF0r+)a3+*oP)#URHn_|Jo)jQ#aCD4(wofUfz%^J2)E!UwY`dAC)i6>a9QCyPm&Ie0=?VhJ998RUuTI}(gyz(U+=0rGWWVgylx@*FPEYLN2Ac?_;rUUQN`x!Cl~Uk&Z+MC4R$AZw5uD*`qAeoG+{HJ9OGZhG^j8CWPR3eKVPFEEKXA>@w<R~fmU%*y8FGk_`wO!v27y`nGtqwOPPN5~7g=>`vN?<!qOyF4G2swi5J{pk`4EdW&og=FM@->$_F0$q@tD3Vm_#pldQDdONbvK*6vQ|Ry^tBe|Dy#O>1>UN}y3K`+Prt1SlP_h(rm;hwleDO>y7iE>;sm*+8n_y5&`^ps{6vZ%7R41Gd8nxRnG1VJmt&t^ek@wJ7srtnh(7I*swSO7Q$l#e|(C`=_OweebjZHO98((Lp4Ccz)$(-WqcXUCi@;@?+vQ}4zpuYb}4ff`{kf&rk{QJb%JxK|eRwXdXHX<qeT<{mb*AqcgOscG=?E8NQGZ3Ik{xHTnec^f|3l&5gZk3C|h6Da9&9Spf5L9nnFcdX|=bR=4z^Ag!>6#RWG_uU=y{leeBOzn;*I_NSFZM%<M&>FYO7Vw)a=svsv;ilT&dVm&NkDIW><&cS+P`TQ+XF<OtP1VNjY0|QjDQzN&QtNPQuN*8*F;B-;@pltQ0PJX#e^fo#ygsNt2AjCJj$JhH@?+&m<t@Wx66p~n)JA_ovseG!l>G02IK8;Y@g&m!RSle1>~V9&ad&a%wxqqz%MiYi#C3f_-g?0wnic8Mt?oI-&aUh9;3lH>g3AU@wMOp2M2Lyq<TuqWbxuH_<qf$Y^A5QY$C=AzXZDp!VyoImclG;_Auj*_dc@qzA8Ec9jXIW;Kev6mLN(PklBu6Sqf=ML(9P$;xtyGg0cj{nIFl#D8A~_KgWn(a!;q;kh0C6-!Jag<R){I&VKSp_9MIPu&ay4aL4V!lKhdj&~UPfcxBv7BqJ4-rzM`F@KRBWQ;)ldyl%=J`X+B;^B-feQ+1~|aKj{lsRF)}QpX|8*uk!GqkLQADuJp`X*D-Bz8rmL8D=-68Re_suyCfsZEkAh%+X9ctvnqGsKWCci9B>Avm6QFk0X)7&TRte>!@2wlY0S6XK?^dPQ=Gf%(11cCBj2|`%#Pp4phMKJn&izWpU>LOnAbgM#arIu^o!r1ucjs){Jg%5{nWqt>zZXGXMWHZ|8X+juPXo_KIn9g>d8wr;mcq`(M~GHMpf67IrDQ0=r~+h?E}`G{!Mg<3hZ-Ul2g_EHsYTMdMgmBHBDL;}q17ih$IzSp0|bL(-}V;{<Kc0sEV#X0#&1pSPp`6lYUJ1nd;l@N^-Iv$_MzhJ<9N2;wo1F5jEts^q@djaV=w4C2UQM{?IgaIgIhUpjz&@f)k$SFj&d5>~Li3pwa<=F~Am@@o@`ugIq%G=~_*7uY0Ug8-urqquWc(dXC9ge}R;^>JWQ1ByXbT}?Oe9Szrr*wI7czhQrV;45?}`&=83PGg%@AzMzNqU2$aNog@$a@9ETHuJGqzLmT!8U)sWgx68q<(4=(c+UQ|m<@xGwYOQFKL9|j(d@!wLENINY4<?tZ?TFEMg?SQBX&|1n@(`0CZknrRpUmBbdhzH<iWmkg>q~1w&J#uTK0fEr~m@XD5{n#;%s;5x{6zatel!R1XE_?w|6FQA<nMJTz>}oyh{=&cHo7~eRF2|t5cobva21!^NUx?ASG*$fXm={kMl8^ck9W6$Hr4I(}QJ)C!xAz+az`nP{*vXff%-O2ipyM;#z5Dp+*tqLx=uW^Ubc<a}zatheV|6<oXB?p_4-2_oY?q++%Nf87(~ugm0E5<cHxJSn~kjt#kP|$oysNe;-R_=hpVW8=fk|;c~SE-hoTdG6Zn76O*&qNWKDVdBvqwXRpRctKFLM0u|KNq#IVr)tW`}O0T-*<IOZixDC*;T9|TcBEV{&djdz>URvj83_cynt>(iV!Dp+asbrKD4G~kUD?!?QCz%vimyVI_fALCuF<oMPhEqy|!d2~oZUF;w?pa7JH6E=vCq}2k2?$7WbR$)_Vgnn}_1%n^Qwp#&mRo5mq!-{vcMjT{BmT#T6~AYmZyUnTVASSpLBAYVvK8?<D9yCkZrW#pLKqlejz9&XYnWfuOz6hY#ouf)h``?e9cX}lE2B+A&)m%52?`%fBQ56TtILq)>T8^?_zPnKn`H4Hw=Y!TJfoLivz@NCTG_dH3T}829UyGAfovdTcxL)j>&e=V=FPM&J>P{qZQ{lWuKSTLqtdGGm~sw#^Auk_LHm*^2==dNB(RPq>)GErim;OOXP8n7cqDpV7eBby|Jv0_30Wp4gj`jysl=$YAWm{w>OpIP?799{unz}qgKzO1z9XLPSnExsG_3=h5nrAuBR}wk1W$a8zF)gBRHRx0JlRfEU9Pqeb>dR1iw+a9Gwuf7Fy=6#)QfVO8T5?gQAGsF_4=Jni+h{#q-U6_ON(UMGy2MC6wVKSH}eT1YKG=}W5SPTX`jleFeCGxn%q6d&<Q*t*M2F_xtcoUsB)hXfUZ~()MXx7sqwZlM5fnoUI+JAgU!q$QU0egq`I*n_6kL0zi1xjoE`dpncev7A_hY|QHx9T194j7m5<<bq%ds;aDQ#j)Z#DVa?<s+r8MR;f8P!!2B-6(k#?j)yO?8^qcqg0o)flBeDV%rOqF%xx?|*PT!5q<+xp5Fb)k}JmYguTPN*^D^(jfrN}4I5?@jT8V}j=*rbkiPTju$RHl%dnub}>|5c_pXCL495r4s9B_@vD|fH2|xQYF|tP1Ai^GKRzUX>sEbPE0+`l(Q10@7^ar>`i#k46b;Zn>;RCUD?V$tuy93%A~7U^4rq5WY)rbd|GAYkev#CGn(t|IJY>@yfVz!{9=xNnKbtur+VgH&oo}}{5bWa-FLpztMfaiY0iJI4I*DX=kiuC&$i3UOY^8Yj8S;1N%PGDy5u}JQ}E7V0u$KKutt?5`Mndwisf*U1ee(RY#Oc<hJ%7WY-L=`?1^n>7%}I^YJl?CHZ7^gt;$1qs7Q-lhF}s3bxE@(z3)v!6fw~m_c9$^$XdW<HnS#wEc8P8b*WV#2J;Pf34LdG85b~-!%GJ(F|88C__hgzgu;bxJD$u-xb(2T?bLV4ia1&{(Z*2mS||q9L7~Xpk5gxfxTX|kfzCKbC8B{x7&T9#7yK#<r=$m0AL<)Eqly9&o|rU}#R#3qYxJ$={;G%<Y_Nj=-T!TaFDz=~jmEAVpkUG?;r<q&{wvpPyBfm=X}|yzn<EgP{Mct<!$uQ9;IRUIgI(U>%G^^*JBYO#>{B*vpvz@GRsw<4UcHMeDuY=(4LC6{jr&b)?o?$zm`vn%MWX#tR@pLzejH9R*Q}@^qJWAsw@m3gz57ydgVLG(13s^F_*33T$bBUHf<eFzepi3KS)yWKz$H{LTqv<7>hN?b)Z86(ckWQ`8XDGi>aKNt9V&I#-s~rAlX9$1OSM~JQ4C~hE_4{gj_0a96Q*xp94oioY##0<O}rw{^Qg?zM-fA3QS6LgV4U2=7pi!-gK6ce>VurZf0F_Yxzz;>Yelk1C&a|9$RKJTxEQ!K3PSq8U}-rIPM>0AoDf=B`H4F|5ktil>8vDNj^Y4K<~rtrOo$F?xLE-SY5zq)$pSl)KoJ<jVYy6!2wU>N>vZ&=t~P<ibvVvRqY<cJG>~B?h%LyQXmkStHzFtlYcQh;dP`+unAx<oai<<+e>1XBz`<Rw?z~a*L`&q&_kborOcj$}q#QVjxHl%~=6lmWvA@}8@^u~-5JkbrdDXeA<Qj9OPWQ&+vjMaehw&Hgi+-2?+K!v35c`b{7RUlie28kqzyvw0vQh1sF1=MaNBnT6Pjxm^oPsV<bTWdAWE6=}(ST97P^xwjw<+O2P#6b2RF<41bc{nx^G$rV!Nbb9?j$TlT^xGOEgZe5JIS+B^@R%@R;zB5_e4WK)ANXxHlWz4CyV$iVI~y*vd3C)z?jU6TX@X%Fjv@Uz-yk&gw1CmC}{<4(q{&VEU!V&*at!Y8(ALYeBQa$bO+gVhEA*Q3HTd>+|OWKWSmZnjtp6HvaJkzzFrI~WLAToM~FBF^PYAm@k8T2!CN7M(VocmIDA-|6sR26c;wys^9_;Q4{@Y<;v2{LuRUuyf{^M1F`fT92@+|BU$0&wBy1o##!};0?-SC!%AIpHupR7T!%yVZg1iBb)X1$A+aXv|M2&(WXnn%DHHemdqhDMYSH)FSB#xKR{7&V9!@6B71<62jc7Yd_c^(rvY#zmiLaZ+!nqkXsF@N%X8>rs`#^0g=+qXw-?F^YR2aX8Q;etr`n2ne)t8qGxF@i~<7*)?jhpJ^SaEaL@Pl0(>!-Or$Epj~c+<1j#uG7NCb<BW~3U0|o^vx@W)IMhM=UN1m_nYBclb0Ph+QvpFok5zcR%;GMF3${ilCW=PE5CTghwg-OqCFFvO6Nyapmc>OtuTX@Gn5XW35tqP1Ps|u0{)(VtO_h}=?OpV<3L6Ysw1^TFdu47>`fN^C8v-%QvDf83X&?WO;@X`>6ddY=T4{f1?u)^YedTY8I99Ea!lsn68rxSfIfsS4nQF?Rjr+#Zp8sofNj|Wfk_;+ljjL8+5l)bX+DhjQQvf6J#oYfc+Z6>qr3i!-SN=4gca0W{<Ik}>$(m%q@u$CuJrRw)@koCD@p));6E!CNnx38$`;liV%S`aq7@C4Iougs^nqx1Fl<$*7%~e?0#p-_c3=JpC!~kNHFySKM+bk@Rp_o3qCYGBw!yZVWQ!O5ha&4Z%Yh)>`hEv#e8hWxCY-80wE06YaCXE|>flBxTmo^w2a9v5zBP-=b;w_D_5{QOT^Zp@*1*9;N`d0-pvf%r5QN|A4_IpSs1dPlo=Qe@q6cSF>G1tP&!mBNh+ZM_Vv7XqKa`4^cmRn61u#<4=9k3i$49_@>&~ddKrn{;P}VEK8f3Rek$cNbcS?HU_AK}4s{UN3iQcL^s0{A4S<D=|ZLdc=KeJ5(Hq!NKw2syca_Mf|MvL|T?Vgimbv4n+b6s}9dKn5KGy%oBodK^O5O6#~7J7Y_@kBx%9%8nCQq=ke;+^17o)1soVcsQoCrWXjw!epsqK$V@Rva-^Ok)GN$*^dB3&bH&MDDyni(X|E{z+<Y!t^E;+q}YO>rl<SCu~nI=py%_dOS~1A@~x2MP36fTgAUj2oF%H4eb*VpVlQIR)v)cJsS2AneHpyEi#Bgd&uN^U;-5~y#@QXdy#dtUzr+8?!~0*@hxs>wg`~^N9Y1scLQ+!Yg}1<1swjt9+31ixmV>q#RW^P7*I$gpYF^aFTeKmu(@=D>P=(`rWTSymvn_u^!t{&d9hm82zZXjzLRcB=g!ru-Fvvv8PU*_!*WOm!anl%ghX_dCTs-mDqX}3j0&s@7%oX?6#j5B8JVcaJyqtA0h5hJqhUi(AU@G^TX_v;1s!%jqcTYOQhG=#erQ00kq<VIuo=*5_GI(kgz^p`MXH@)NzAqP(^*_R<Dw2y2!b~^E&^Acuz4Paftv}>BSQlC3fd?qq|YiFz$(+Gr~b*+Ut&vJm6)Pna6{N&!7@3g16I8!5RKsH;zqiM%C7c<{T!R|0~^<)4Dj_l^&<lJyn7rIU)H*_c{!|<5$Phm;4RBLqm=5gG?&nnVN>rssKi}Y_X_H*jqin4$3Peec8dFs;ayr%O6ROJBi5tQO_rTsj`c55>eza5&dT0%G%bAFpfKv3)49^cJE#eAv=G%}7(9<45NmZv$$ex?xuHPilNwNFn`TrQj+EU)g#~x{JZP?z&a=;4Bz=bsq2FbPj&gAkyzIOn?BkvAAaDlH)L42bUjpF}`q2ic0#@LZO=y{P)3r>60s)>D*vAdlb}A8Ec5@i?T;1+r&R$&F(WBp1oLdYt@^AD14l$#|stZh1F{{I$ie6V@ed#OVf%1=dN#N^Q4ntf(R%b4SE_2!0;#Akg_9CL!__vn}<IC+J(McO%wSt=!k5|y=tV=p7d22saWg^1j+N!Z(4x)7aN!cKecl;Ub7V+&qj_SaXIRN5@BWw*L9Hk~xLi@AzSyGijC{@)4%L_x{ZuUKgqUiq|6x6Uce%)!%nYOtyry{ZmLkxDRM?QZc5)f`BigAOU=3N|-`tpKTh?C8nB6AEpFa^p}C6yrfnCh9%Y8e39F#p$T2<`pN4s#j;U2j>5X_JV&mCkmVDtp)SwG&@n)m5iZqhOj_sBJtI?TA9imK9gcD7lr0oLpwC!5_u*BRuS>zcUoZZa27<!*0Djg>}2+$!OT4$Pw$;F(Qa$4(qIgUiFNaH8M3={(Du$jO+D8U9L0Fnws|&m+~WpXLXDZHK;5|MW5a0=`|<>BIvA@m9dib%Y%`~;4+y+?W~DjAWS|-`!zRpIjugZo6BT+jH7OPG=`r5&`H8Id?&*dD25ELQ~WY16lEIX5{y25xPm0zqGd!D-q@n7$uVpV7Z6x3nxP|2y8Zart{d5OkO?{fd1R6OLE2Ck8L*I{nbb3`Ny?tb^N=ZH$LmAq(@~>BZBL{Hlm1(K(H{`e@hPh)xZs2J!F2}jR$po(<%T*ig!i?nz#A>Ie;6~-T}$p(MPR!^v05^jPjg`*+;gmlG?Ha}eyQm|zT%JOr$u<NlE3C1=YjG~X!{d)vE%k9EIx~mic;8`kGGIBKnznzxQS;57w#;tl9Td=H3i0}dPnth0+=n&5ju`wkYOa<=ea}&)_Zg(ru*(O4g_A@KXr|Pi9q2PEhdjvxYBs`u_T#G@q2J%RdN9tWD0gB1NQq(#r^Pa^=Q8*OAT3MRo_n%mh-})NT?5#hW}ZNbWwUop>l}Ss-Bx2U~lV$OZUVghBbvpw$7<x@G#Ny-nM%(y;;Z3?5AKvdm0R^2?+7h5XzP4=YWC3+Yb(HSYFGAJieGoE;I$Lpue#!%YOfmPS#POmcf=#pUQ5qW@Y<@RnCse?1qMRpBO8ju0(^rI#6QfcPA~|3#n7bBmi76>6YMhmy*?kgkE~FH{So8iLIMBDp2!r#g*8jEwG7%M-(^FeOqdBBqcwk0u<go?tE+n)QjntM)TYj5M(<^<buQqNMU7hP@Wk@rWRrQSi~k+_bh}b*_?&8Nkug1U1Qx4!J8v6;>&B=EzQ=@ZYTJZdbPc}uX#G0EZDMg^GND#@&c`r4pCGg$$>ZBVJ^bqqes<fX6=tRygiZtWF(#({#0)wFH`2imYhK)42amkoh&t#9t*cYVZs~5Xa|4PmQIyJ07Z@-XP6}<l^O7pAMCi&X$lLplEP0DZTUy5|Dd6mu@MEAs+K7n@jYhes;d%IM7pfpzl^EW(%Zh%ellg0d->V+%3qXj_&jojN=uW-(`y+Ig^B|a>}~eDQ()Z~ux(yqG%Q%@r_c!-C0`>M8QaP7Jz>z?lzPr*(YQiG@YlH7dP+I-&OsLnULprE@p+IuEtLK4`(YIYrx8+WA)q)!ys=J5Ld)ii|74nb`^n+yz93H<aiIDB%H7bjXSEeEUU={*cT;3fZ+_#Ays>c=Ve9gHL?=+8NP5Nop<D9qV*{<Yr&xi!YwrS2^XBeVP!kD50_DFE@5l|Vb1H-H7M|+&Jp~+hE=X_$H%#}v9o0Uw$FkSuDRyvDM#KF}Iwmf^2kJNit_46!)w%lLG9%URa_KF~14=M6M{R?48atqn>Mi<~H!VL-1=ROWf(B^QD5btPUP?v}>7MR7{cJks0$mcXYg~Ry*q?}<%kwoa6w`?d!0`Nr#=t3{RIt1+p+5tVQjQJwFAq3k$2&L0M;TE4&d8a*Kt4g-Zx;|*&1~j^gJTj5ufM$F=K5<21063bZNBPtit7Rs3wHo<z(5p-$%es_^q0e{5v-JE$ZTdN|F=k}FU8&?4-JP01a{3v`FaP67KkLye6FX&`$>=vU@czQ4f$D#+5$o5pfyi)IWlBv@gxlTs&gxYib>(v67KnXv-sS&tk!%$?<-0$=Gyw7hFrCP664xK1f_cQ+pQqF<<skumm|QfmSIkowlN{kB8blLuOU=X`zM+_C`^rTGs|$HXcT3kpdcUzD9Dt@XUA_%^co+XMp7zZTJN2S{1-r<s>TH4)+w3fcqPOik|&GiD$<u$hi)y7ewNq9$jQ!;Mqkdt<8{jc_lHb<riLPrSJ!+2z7c9)Ys9B)RfRJFE^b-j!-n&)WOwvshX(*TNqtR*+2R&d2=Y;ZU-{ZW$ke=?V`~2I=&F5pQ8P2DuzFX90#nM%V7=TJ^HHV14UKb3((=aZlE2=O{dAUGZw>o=v_-|!9SR#KRsWFKk9Qgo6hF~p0OYQQlo_>gj_9Th3l}q?TI4ifaq575KEy<PM85gRc4ui{)ad^RUb=y+xxQlPYh<gd!mfl@S^-U51q?k+bBs9lmW}$rqKJ=SywsTi-P^O4EmtDT5vQRg&ACsz42V#_G_?l9zPo*KL9wPtkLY0U26u%J>()iB55y(GJ?+pyz5^@}$gy)XgRS8-{G7It{S`JwFzJY(ANYDrce#F>H%y|D-(yle?z&76+7a`~NJ`!le!F&wf&Ppr7Try6FGZ~X>uxu1uk8UBNq{vxmP$KK3Uu)cD>F_bei9O35>Dr{>{YG-35w7UG1ndYzcT&SM+(x&!}4X{F9%W1&WrgiCu{_>MwOemi!dpuac7bUvg2ZR-_1uSrW1$o>3kev`Imq!eee0WME`tr-KPlhXMVcS$AvDUj|Q4sjfaYKs5SJJyNmzztxAot5|X5A(|VL=B9x4uwvgsAi@_N#sPOCTM}Ika1ztY)GJ`18FV+K7f8@UC8xUDOXxYVnfuAI`Dwjz`=zU4KlA>xAkw81=&6LYU5pIeKusU!o!I`5d@IA^&kE>@m@{#N&Igz@b%Z$dejS1W-`?$u<R+_L=HU-CMuH*BVy8`lZ#)XEEDW1Jhcf<Xa4n0of%r10$S%V^)AU>-&3sLdUH0Y=cpY$-RC^x#|H3G1z=m>GU4dIZ}5Mh!~5<!!PFmsP;=1ofF2;Z0)Od59>ECQ9$>tDk#SbZXC!gvu}QtduC)-esI;5ly_^3u%OJag*!fW{|qz|HdkeU!^5Z%DV>YgV17QrWTTxwld&ezxk#**wyUEnWZwP^M-@jxzUJL`kE(HG;1Ql=!~@1qMa>>I)BhoZLaUWr;H}Yg32tjYkYu`~6)(v^EoZ1@BRdK>|+vOaOgf^I=8LYMwX_Fx5SG#}^jTcG}-;uHD?pPYnrrTcZ8^PM(Ak9i#;n7<;e7!*UX;^5`u$AiYv!^7j(LefmxjhOEr({7E2$Le7SXXD;ouLmN7#^)Q1FF`Oo23q;Wpms2rm*ZK)elM$j-&c9`0Y52ia1hrCfC?5wQ$?0>0aD_$^4z1qKX;&1RvoNNbnlbdo{xl~-ryg(meyR(P3BKRfrOK0Kz#11;x56a9khvD-Wc9WK?9@Ivs~T424skllBvy}f$KYZP$yw7xE^v_F<lS3LDu$ydJ<~6@xjR3DetQ`&sUf%f`T<<KW)}&6C;#sUso`QbTf}%w<^6~ef$I_h0breohJ!r->&;=srO|Sbc*pE_#eo&)H(M8~1S?XM0DvF-F415x&^g;UWv4htrS2*LV9}#|ctTMFKSBMILg|le{qL1MJq<?7`5rNxX0R5VQL*%x5jWmrk)5(nb@L<U?@_uTWqh#4iT%%V-{Pz@8U!3n>kxAaGVYw@3Di4aL3?kg*wzN4$m=B+!YuyPh!vMak6a?gq*{6BEDC!c*QIQ-sFIv&GdJZc#Y>Z7ONjk5uJ-k>|3)L}Dq_lus*rm0Y7%=xKq5tMgAX30MhU{C-cgjqM1-HD_f{}%y{wYu6Xksm`tFp00-^s;LE!K}76P?<v&%6*(NC1W1IxpqF758776yD+1RrI*n&v)n6wCu*V1)~|>SmoVN=o5!Ah+n^-_jGeWue1H)P};tP7YZR(6E?t6Rn@RwrOtDKs)xdlOgy4QjP|i>?Be7)5aT+piQX!KGg86gK!HMPdH996l{qa#NJ%2E2RL?n8^xbxF!H)U6RlSu}=3R3V^wydTEN*a_usZSy)6Nv?^_EB1?EOs3?{;zw$O%#~skpFqvP8MYJPzL_S{+Kdf7a#G`y1<>8oXH8~s|WpEHA_s$pv<?u#LNbPPfSqGIkEhejdmZS~kp(lReAtCgP@}ZE!#Tp{TJrWZwzfKpbX>=eG4dCmcwwEsbR-}>M2J)FO>J|Bb4d<?4<Vcw|Bpqk!L6tHkmG>Rj)G#Qp1rd9pB2<Nw(yr8dyzIVNBVN#i?lHdJ3X{>35B+TV|D6EElLiF$I6X*uB~jZDl|)2V&?Elk!Yq*&+Mn!Hoz19fA}j><b&)!syw-SlvU-|J;afq==a?z9BjRg8+S)nbT}trZ_V0|<_nDjh+i)4HE@c|4MmN<jPx@yaE<BEL{atvJ@uhpV1kUS`Lv{XitP-%Z`ZFHE8m$3@8^kZ<m!o4Kd=e#wWq1X#(!*2XT<LZN3j%kX7Ic6eOs6;US8$Tu{Bi$v$qd~JnC!^-lWhGmHL|gt4K=G8{Eb;rD<j`6So35!2M&sa`2iT&jP|*1BsJ9}?g%A^R|t&%Xri0;y4EjD=FP=CITI*o)Kum19a$R|ACs4=iE1Yxu8<WnmOXsgWkh-OCWeWc>Cu|xbrj2IQOJ;e&Ga-(oJ8knR<Z#x6&Zbft}n%}#ZNMb9Kb?qSUhU?_#io#BN%MxlXHAEa-zuT+*h`~c|({L+kC0^V~xjQi(1Gjjujiy79<)_EJrCnaI%_$SR@4Luul=V_^K%3c5%n50kqsdcl#DMJ4T@~$hS#u1rFpF`2DBvv{+1_&KFWg?OiS7EQA)pO^a(g)TL+-Cdv?$(^7m}-=*_!H_tD&JOhmJOChNam)P4qebNzAz+`T3N=y9jNSvrw&TanvAh8)Y&Pi)Q&r<MV^W~urf2@I#t%slT`=fBhwtV4*$5!b(i?ag?jD3qQl*@N3fQACGcWf1KC&S^2VD+Sv5ZEhrpuO@`f*tkkk*@73a@1posw8RalUnMSsN6|X_wUTKr{9VqOb}L54R^q`nK!5a%!64O;+UddWB2&11_DFKI4rI>tj5IinIH(K;fExnYOsLsA6ns6LAU7C$T?D?6=hz?Zo3oUE9wKkDg6%-P*|F4hh-=WL1=*kq*jMspnMiWB=1|EVe=UxhfnGC7Q88(<7md|sLRhEfIDd)gzWKV=VMdEx>pTx-0>}Pyz#gORb?VTsKaRHtlABT1reNUjOHpZXv@T^2%*B@&}gzDeVHp|_m)_mqs5HC19fm(lWuO5{}O7e1l2joi4zKJ5X}U9AhRxzr0I*G^d)ut0g`Q8aNE^~V!*7p$br4(3>5(PV^>E-lBI5mz&7|Mh@<i(Fj#?^itb!Ms+<|{bD6(YGv7|z@n&TPYuaAGLh9Rb$$9PDZyspQAAc)4!It#X)PE9C&s!R%lRER0w7%W|I!Pv<k9b){NORCYRHpx>!xxHdNVU@~&V^LaPsiWae^I^o0*lEC%@|abg_95f8)jd9)I3(o|FKADfCR;OZb96k9#c{3r_-i@7;T$-UxcxyQ}(9<8&lYL!l3Y`)si5ZQDNq+qs`IaTM9I+U8g4!T2QDSisl$FC+B~OCO}#Ca0yXZ${~;F*>LUH8;SK~?$n&E!s~WmcGxzT*L%}sHxNsGh(nXz7$Ck>OeO$gVZ2T@T~X-sfoT!ot%)cQTj3uIgg)-0)BqX5_se&xcBd>a7{Hd)mj%T0-G`XN0Yq2ILno+fCG24bGSnJp5CE=RWR`=rH05jtT_V6h)v=B*Q<_WzUdSQrwg~5bHWI)vTKcU-WiR{pO6b|9=vzUNA)t^gpelh!K(p_|(i2IRb%Bf|7aGIk5E#^fDOa@d<uu(U7O4|)eJWTwJ6+sc(xIe33leBVuWC#;402+Q`lr}n*KXPMAR&@qwBk;Z2|ln;`aVihk2222|J<sSr9QVZ`E38sfI#Fscx=DK?Wg+XI>h3^V9P>_P!j6r9+#HZDWWNu+}zugQp@TnG3y><FyU&h0!@iDu4RQW;G!8p&dVUq+$AjHinXq|Ay&zaiyk5L&AAyS7@30VLG3(@Dy593EQdoC?6gE09w<qGcFoj!oSzjb9i!(dAsxVo5r_a?NYWPE^7!v@MgO8EA}~=`ci%R_J(B>9N(A(iG^z3h5Qy-k%wY1-(%Y#eK071FgsQXvggpd_r8;{Va{!OD#}HN2ay4%eUmR<Myk2=mB~}3#_i-X(6boVvf+9iXnD@f%lExYVK+jp#a0e>yS|hzJbzt!N$E%6LC{h6Od_gt0ePS04qggZ$X>uzz5or(~#487<gxiY<KZPX9L=1xa5o{U9?PnEF2>LCyRQ~IEo{F8P67hIgKic{am2}MiQqbp5bo<(S6VbepbSwj6y*?n9$u2R>EP0IwrD(E1Xi;P1H;Gp)d%+=2{i(>jp(h;QQPH?k?lpKWZ8eZV0vNfvq*JHNc1gQ>@#B(iec~IjB&qpis(^H$vM=P9@(o(9<SS%|)B<AfxomARfZEQ%R9BM$GvZdNs;GxUV<e6z8)na4ec34jh8)bfN|zpF2C>~D@PRjOQ&w$~l_cPl_%VTz(o{FJOOszueOUXwbVs4H!2q%Wka-GvEjPQ0TbvIow$43OUOU~bsh?7^&01)w|HgG?oRY&<S1(F@{y&!X870il*Lcp0q!Y3@WZl5ZdoC(I!4_CW(w7kXS~VtY)4AXk$Ef;-p*K85raj(M8%w~3Dz`1D9ndOf=9Q_YHTzjq#q+CBk{=yQ9Akk2urJO7p3lyhy+i!!HVwUro0&Tgobczx9x6Q5`<b1ELNPl!wL_ty+0r&g($OJd*CC$Zo%(t{1qi;V6pIkVjQSJ6z$}vTYX*bwXM9)!wnA_cbp^@uux!bsGDYmniuLH91`O=MZPpEdD~6|#nwU9o<8~Q}WNeC!#zG+l6sVNk!z0fE(;gRl-1}qVA3I9Op3WCn!@%y3fL)}1o<dvx7<}1PP7nW_NT`&*v2Mx&8KdrAKN%WFP=>|$f`OSJI&A4`de+>(Fm^RVHeAzfe;K6m%hRq83q(S*iT`I!o<s}Am^-!mwyWC_`yvkAUdnQ;JToMe__o!tc{Co>28+h`|3iGRzG?+o`XG|~I|rQCfrLi}#Lm#4`!qwcXhnJzu7cJ>=dzw`<yz@D%$DY2%BCc32V{vpm7iy2@nyIxAmKsJy&ZSQ^t=m^sCt8wJXY;{3ASi&ezAeavP9!)9TH#31{H>YnMi$N!vk?$EA8<1xPe+bVDX7n<xZ&f!9!7iW0{Vl39YLg*t<G7ga0fan<PY#t4j@k*psXA2WQa^<Xmu{Ci`QA?fP{9VKjV0y&urq5t7Gr*lMNGbQ|P@#!hg*Sn*&eiP>7)BsA_X)Y8e(4d=>-?9MzI<^f<pJ$65yKKx4mV?3h7LpW#yQfM#vmYoRnf6dmCD8(QBhh2kPK1y9%Xxx+|@c1U_4TNl|YahDy#K;-8iY4&Psz7s=tVQz38C_0N5^>`-J8A`S_P$+ri8#*Bea|Z?7L$+wlNel!;~?`*Z!0Cs-EF;na{e}9#Azm-{r}CKNh>ERZ3iNnG|2^y%AEO;A?GaXKnVsZJdmStZZYF^WZ|Jx)=4xj3CD57!N;&;=I_Ki50pFt=hMpqY08_7JDzq=_de+|%rx`jDr_&55P2o~!Cpw&ht(I<VWPW+OT~@2No7>_XG3S$9!I;hjJyxdmckbCf5r<YQ`)+z1sg2aG#nxfJ!knP?1gslbeogvI@$N|O;ChXy%&=+o}_nTj5S}LTPLsG3ZJEq;7*QIw!o2vmyA|Fd^qT3)bAc-(Tb|w_#sMh1uqBm2vE_>v{mY*e8$Gt7aVIRVG;w~jNlbD&GMf+Lc9gdvlZbQ1pR%4A#ZRzr=EpV){~966~uQ*f+#=c3leYidCkhs!Q*tBkTnu7hyPYehIAs#w{}8#OxT~oi0EPIxdzND?99Z?FviY>1RjF(UJ{n!6&nN404W>nGlEiiwlc6>xXU2>fgmZc!hzDZQke;gpYK3tYmBEAt?4JT#gHc~P`fgq^v5oYR$kX0$M#U|J#Z`Km`tpjNs#>RN#(173_BCf$FiUfEPl1So$3f#m}bUD>nkt)tKkX=c<~^gp!^9FjvB$i;m!4H2ZL-9{}6U@^vc4wN|~V<3@G}oZnDSq^+na#<nePIZqvy0+K%|aYzpiQ527%VD$i~@bbb+w(YHnH|4?Djasjkfi{&+bf;p0wP%<=4OP*SXByEu7@wsQj*^uLZa@e<~T&)Y>@2+@NdCRGjgrU$0^ttfsBxTlswn;gfE?8!*5{h~-kxl+UKBNsOVzM|+4rwAKtcQ2*lt4vFe;cn?2OonP_5!<~3I+r^10bWGvQ}WSf)9ppaEEdD&c(By0B^<ta_f$^cn(bPAb0JEr>P;bUh<PZk#7=BSaJm7^VuyCt43gyf(l*X)vyi<P1A768KgowwcY=%o)>-s1#SS`Sq*M>Y2bn&;MR7<D<$9LkThhtJu1B+P70je=U5KEFk0OHmpK!_N`(<6dc0ch`|NrzG19*qfx#=ZuGw<*I`<mpP(+p@j}V!%){SM^@#~?pHR?ij$?`N1Y9TY8!_9rK7O%NR6~R1oWmvPsiy9#!b}>W)6#+r;J=7737g$BQ2_O)y>+!!q*pX;oy3}@y{I9HE$Fzb+Y@1<42N|_3${QotCW_@+i&YO6!lgei2UhZgN53qu+@x~neLWs&5<*8QxU9CQ@P~3@kYJc6+gNSFJ`HsL+iIVSwt|5#Xy5FTL(}6zRwhcUndt#6v1GHaft7GQ(DK~~0}3<s*Ch0D9+1;R=K~1kds`sv>zUWs=psz-sm+6RNYhMVE{DBtIBnq)o7N8t@dd6r(UG>d@V;aea|kR#6>EW4mH7LWLV@Ih2rNqh=I)d<Fp+b>fGtCWWUfS?%AvTqyKpp`soO3+t!YxH>CL)KI}&}(tgY-VZk1JIMk)JXKn?{1gaC&Chyb0-$q0!Nj&&QSWWV##G5n*H;_Q#<7b5JZWRer3|3gx5R1Af{#eCnB{8K3@LE45Ga?~el>F@6^{Xjv&<8f5J91C^@=f%(Y|F*2FdCdJ;`;HuJhw7|4BfYFO3SNQ&*|HcFzv=Jq{wUd>t{$cTA&@XSL3ZZV#mqe$m-6redNA~_jB$l!=BPH)X5fPtzt}J7HAYmHWwhhCZe@1mrtB2Rbz0I0Cf;{Fo0I+R`RJ%0-Rn*c;o9dvsdaMOv<nGJi%7|n|0OR#O>CGvlywIhP0{u+ys+HSWVp`3i~qC+kz-r<c3N{K#`k%jq%>o$j#6mEXZ{twC{CCy8-C||LDMF51MU`-5<LtLLi;fKsh;X-+S5rgh(6EbzD*-F#|2c1co0pM&3+W+7EP8AOjNZwtu{d?Sn&EiNv+Dr%Foumqh*%M(cK%`X*Z=^ZT_wZnaq`~4ZfLD|4nmU`O0iMwoTNLv)q}%2BSw7#&sFoe6b5-d_8mir!rhZw3Q30r_{%)a&K@G4fHF7hH=IL7)GEY{`EHSNQ~^xryP6L-n}@Cg_Y$PJkX>EGnV1WuN5Y+)l??Jm|wBZiw<8Ft`-|bn^CV&V{BAe6{GROEWl~BpXS5Dy9-FRsSR?rqi;|vM_k=mIn~BdpWB+E9A#q<<%aX+8HAH=ja9;S<krZew@R8*l0FPacNvcAsC3)*3IKC3030+x9FGa)@o+qtMCqJ;L;*%lh|)vI;^r`M95RFf2@1gs${=D5P{0Tj%{Uljd2o?UUx7hp<5IZEqaK?kxg|sq?4!E6Vp0nu5(RdFdueOl9zohCevA9QHWd*pO$;p8Bv|{}U6Rb0Jxhz3(0j_<F-omovy}F%TcYRVzE?H1Wc}mLAY<t4?JEtfKnaR9Ii{yFzUT{;FVxEUyG{K8(xhr_u;ODeC;t%AovjhN;lrA#`eor+(flFi;USl+*J`@NG#+H-2gBoH;nD2zNpr2jmf@aD78~7e4LquFuO0-=BY+SbAOzV5{hM9wJ81AwAf$&$+%R5m0_=$I2-%goLamBgwA}2q;`)1~H#kn&jKApo4Mmj%v~`B6^KJ}l^UANiYy*-ZT3ND-+S8!vwAK~giR;Hh+H4RTt^3dLgZKUKfub`y#cS!u7?N~pRllLwKK=t{jSHEcCDBH4#eH$D+cb&3wCS$;1r;<KHd>L`5Wp##dqUyLq<-!F5yud08}HexzrMocC7ie@Zf8Zj%Y!AqjPX?@&sbe3F5-g1NO5iTrs-F3fCk3R9u@?re~TkxhyNVoZ4ZU%{9PQ5#|S~W0$yb%s}PNx3`s_H1jD%&BQA=>i)^S#w?G&KSQi$J0#l(9PV@jSeDh4y%Re9$TFR%-OA53n{)V}zRW3q%NzgFfnAUB?$hg0Fste>pmLh=Rl=v{u)hBza4)I0!U9_;88G}_+q1(qnRsij}Ry`A#Nt!~O;`DypS!`sK1K|vCU!?-GC&Lb!GXI;7dSn*Hy1fWqO0T4rDyBTb2oT?N$TA|R&KZP*E!3CMPDR9qZWnMsK%1Jlh8X;P8~U;pnRiYq<J1+KY(U;|0hZLF!o$xv{2V2m$94uK&~8TEM6(cIJbEJ#_gr7nJFr|G>=6VAe7}zl+`5?sP-5{SiC-}=O4oIn-7PncSIp+&3Qsgmq@@gK!miq*>8r~!=MgifyhMJTb#Rv)ojrpo3DaGdGRc(sQlnpo5J}uTR8wk7$6~y37Dv&7pK#0D!Gj^1vPOY&p^~oph;zSm)tiCAk3f51b;s>^V|su{E<pA0tj2SnG?bHCz1n`1#E~{xADk%NX$S*{Rw5WO^Ff)@5VUj%O+Q6%*>3=IStPhZcwh50nw3aOm#`>(d`{K)hqsF=#_r3iNMFuF)04Cf?E5%*wfcp0nvy5azB~NuZRkXgrUdyAjkii;m^L2x>yotR9Y$G6PwZH;giVD45b2aFYHKHkdZK#fK15<!v)m|~J-DljE)2CXU5q|^)ZyU~tM3@jEFR2WK#9G6-S)1sM8Oo@5_pX`2iA<B0cw!E{eeUAKA{%g`tnm6CjH1u3@9~U4ORu%-W)qULpOJDodKhUG{xXJ!n>bAK|f=zk^$^#Z0kNHf~FCgD06HiHsw~}>z3>BTBdsGF_1Q0Rs69GwJ#1Dc(tRi{YYtE;}G4Pk3YqtbKs$c;iRGt3h)^UD*;wcmTFZv4lGOO;|yCV-G9<i!evhBbJbvZGctp|hW<XPjlixS<`{1<E0ZMq$ci_(1mokdzsK3wJ9Y@-ZH$AcHT>^<T*>=?BqLlX>;e9K(hr<e{^8;xts^A29iXe)kzLk{ERZb#u-BhW>VN9Kau4|Qk?JR!G&qL?Zu}V44x45Q*t``*TJa0I3;v>~l{7Q5bYvl^SSZS>po}J+WhR$r(4l7W-6U!iyj&lun1R`lGK&m|y@w%#Otkrn91dd6$TWSVJmO^Y3EV<g<Pv;CoO7CEY`yj3L<23kCTZh$zHaC1%OtoH_1#u$?UMA4NYTRyhzC%`u@h0;Zb&x}j84fN2K!sD<Kj%qrcpli(jfVsb>%x6$nD~}pWU(gGt-33xG0i}r?R)u@Ug7CC8=j(49Sf5L?k|T&Fn`Kr4JC%g$3l;kFa|}Rf5LwaZHFW0t7pk^%B&oK%xHnUX4D2E?U2cJ?=G9JftdJW=KC|fI9VIP_qsDl8W??04Dg0hcCc@)@HV|WC1E|oimI8htyu*8Ypl;(zFg1c`*Rv8mHQbkyDUc*(sUCdayRNAbShGtW8OFEu-|1PMj-eDVI?Ynz9cq4O!sxZRiL6c-ca#rLPpPSyi0(uNtd*rS--k+IZcMMDOCvSH75M4i^IDkkQOi!Cjj5V7r#CYp`*H*5pG6$Am8;`_>dMXj=G5v?V2VR52-YLpJ1O{Lpkq>)vjcijxYU5wYxSg2M5WUeCIi3(}N;0MU!Lu;DCKFSSLi<3G=A3*u*^$GMj>&?ESiJw{T*pxQH-a4&2I80zUMdTTwUro$#6`j0oH+!5KM&%`K4G!k<OO+i7MfyC$S3mA2y*7%i-i@N(551^8e6ouWH<gt~o-?nJgDwnzq)@X#DUu;tC)0V(Rdek~Okc1U{Z-!t!NAfe9KqpdQNsGn41bCxsOK5Kj<KHq*Udcf%w!EIIFpe;O5t?n4X>0DN#gNl@%71X%Hv?%lrz~c_$COO58X%R@Srk<U)WxwWSX(zM78u%~{v(<hDkCnyE{4;Th?wWS9)uCLbnr5D4ve28>Ph^};rGNFY4ho@(tg*@c`E+Boq^p-b-F`uw#70+6OJOlopEDMa|HAnGPBBFTX&0T{K<JimgAynoq5Y%2Nav@0asUyDT-<dbzexwQ{r|wFtQpVxgiJE5(==T<tU916`2Frxf1g><Vy1V$Tla-d#MKBhDQ}_nyv%sX1Op9dyF~VL-a;0`q^I^*_`aRt`?c#rhTglS_#m(uXO-&gGg&ySMbwnpo<>WtD^L5Qk_P#NAimegzV+Sy|u|EDPo~Av7rVUbGmJAg?hFf2!-h1x0{x}r>qYl(oR$n{*x#UY9txkT8G&-{2QZVUZcO%i3@V;gmi7yGdFI&&5l@Z%I+oof8g<Bo+78#;$WR47JUkLo4}2eS)>$UlcQ5FP_r=}fUSA@Pe0{Tg}I+nW7`$|;(t_u9GdKr$y51GR;DZO)Vr}*fiZ}`PG!b4oKvz2zCrrZl>Q8bs)DS!c70O*Kb}c+kakWybg1yX?~`T<$0>ChF?y%<9ku`sl&+>lo(2S>cbAdgg*Oh|rgy3H^v*z&!|U6yX0=z77EaztAH5{79sgPD;KK0bPi#!1A66GA*L~suisE=S$+1$3`ILZ<cms{?wNfZxZ@?WbwoD?1B^qq<2`EbB;ODW#;tW>hoqVN*3`SnTJ+QZq9uUIHVF-?!X08m*KpTAJ%m_=8uX6V9OG5rVhbSsWA0i0pa)|V@uN-1&pOSb`VK=_?1KKMhG%sxp0*B1DhW<ln9cvW!ZSp08DVrk1yKN#Y1c=ECiITK-gLp(SZ-Rk->Y<`J8?7Q1n&{n63tJ_+V&!;24dU*tP{b81=T%6xII0sdKJ)9tx~4|JLlYt?-!@u)-up3S147W!eHoVOAsDTNZ4NTb2qF2kqfO+tOEGf^$CPF-n)>juort%zj#{x?k)$w|uGCH<#8682cuD0hnh1l%s-xJ3#1=Kw++&vqI4Pekr-;ukT5j%kcZ)q9+|9L1oGUrl&r*s`4ai<(2XR83$(w_Epo`xHIkt}J{6g*CCij2Z8Ll6m58W(aPK1RPnQtU!p>A-3t<xWKD8M=9nnEGw$BO>uS%3vO#$6Gs3cJ!q5G1uHj<(IXaRZSbq>={0%Na*|e4tZY5f<1pky#_9SaoG}QqsiYgQ^m!zDK8AF~CMgIYn-;mTes>5Fm;N`JbA{QVfy54V`6hl5KMw{Qt-VHHO(5OdiHom)Q(BFVbYyC@-ck?KDJ<-RmbDlYMl#wWs6u_5dc@b`cL!J!al292X4}3VSD~L&xdm%uM7)$q8taA*vG&kSIY?lE6@Z=RH*IjGxqLxK(nxF4~_e>M%(Wt3yTlx<sTpf5Zbp(!swccO7vb6!iFB)AbXH8cAmpW@0Qh<VJf26NANaMW&4*NYo2JkpZR35_Ps_%eQ?V5v9Jxg~HQ`w&K6zFj@Qgc;CdqQ9d?4y^#t73#n(K2G59%H+bkZHEOjJ*fAQ#Xye~B5rQZIq~Xgd;QFrMX{7w6kO&j}L`qXr4iKUi5|?Ch1s(gr4C&$ch_uxgS3-N@CU@U7q;p!bkgyzPV>q}wcv2~N2?p|-HBhYQs_4k(ab09dJ6@$!EedzWPfu>V0OJA6#;pnzWsnikK<)_kh-|Z;r4x3s%f_0XFAZ}!Lk>b~7mr#BDgekM86v8=h5+qQdaiu6$be1VxFLBGA~K*JPC%HTsmg>nRm2`wli3rT98|76j-J)UZ~+*YCeOsX3qv*|oO}RF4_=e#k1h9z3M&Zv!?>$H^@s5yB1HB)@;IPzri6f*i;-_w4E%2s8f>gQOF$>%_Bs^4`Hwf3_7IPM7G<0A$B~9dVsw&RdvM!7z%oKs(#f{qB=L*#@iAt8Qq?eplrcJpL9Rg4y_5APLfi%3pT>f3atCuMu!IXA+d01(V<MKURj5$a!hW9em+3Mj38RTXbuL0=qlAfJ7mUefcxK3*jfM_p))#7!DoB9A{8@;xX0pGC;)MFLLaH}JRc&(^dJQ7fgq!&2{p)3Xv<22u5|Htxr6=79r%TMImij@VgZ9<L#Y&Z>&W}|P2uQAiKbTvSk2O$%M*I1aMuM{;noq6mjcV)D++OJ>8REuoLXK-MLBl;LgyBGX8mfK?O-u}+x^~D(Y(TYe$x>=z>xh$3lt_#gHt3O(dVD!F41yW?oWC?k6_~<P9!t`jP3*aV0$i)LA^5m>6gQ8B2}M}a>DE}Xdei}ABF+cOWO+RR>11aD)PtkXiRE3ep21G@2#^LR&e6H^1+-wdx(F{@!C%lr&XJ>S(F$fmAn{tUv#IZb2rp)=LH?)%Q{Hf|3AO5pfT0yDdgCpL0nq-Ru|FwQ@%+Gu62SzBgH3fjOnFyyoQ>e&kR%_MJOueH$Jmz0yur~F6!V(gSNxdG3-;}*CLGfdiAbNij2jOk4GS(F1zh$Kg1Pi8xsf{43CKXQ6S7gi6q%R{cd+ZN?<D%x$Ap!;jdyX52}9fQG?5}P>Jur3<04GUaxth!%3{euSXLa%z!eh?;UAZfx!*l*P;Bsz%P`F1ao(zn$c>EzKZTsU?XXFjzD81qoG<1_$?O%8ca##0Tsx9Yn9=GDym_G+n9+wage}2#nagKU_=o%?Y3|ol8-6N0E*{n8*9xw$uu_!efOE|=_W{Tb<-a>)13=i<=s8iuS`cX_Kz4-4XYh+`euZ9N>k%Q+1BHkU5)zS)<SwtQP?)W*YSYbg+ky1LQVHH67J8f{tsU75NoplTDO6-yupI0l0aZ6HXXnB<cX?on+b`vSkw*p({gbc5<d6cC(+G(Vb=p<DA*Bbfw@bO6^9Jp>nT$vY)7m3k?q-EFh#D}~p9(pDt?2j8ayjO_Gr8>(OFeLg6@qWq#LD``Aa);&`v<7)M$|`S4@ymAS^Yv}tr;{L!6w0DVd<(*X8q5E-FPs7LZ64C+CcOpoe{+8({i{Sy6!Osc8MB30!rj~-6)N{STjfd*s6geTbYAefpb2o4nx1@^*G-x{1Lcj5y3E+O!ngZqgw0B&%}e!Q^!Bd1FBn4xfmr5Kz&=jp(Jg2+<fShvPIYzGZg>1R$_CrW5<fv45w;~WkI^3W>XIKVwH^CuA<DSIB*)qIb#fXgn;^^cxQO+p8~*m*B+iPeVK$dr)hS=h**5{LrN>YG@>s3$`T*lrO}A>Tuv)S;d(CDX8WVSt%A2PqcVat&@zy3hJ~E2;Cx2t4w+E`dy}|Mh7G-i1KzcfQpZVWIO}ury;c9)_6itG++=#9m1)ga4@s^fk`7>kCNgh1AVnZ0G;Yd@u{T1a03kzcwvXD6e9L<WQe9*ZVt&hS64lQ8`#O@p3n+9_#e!VE8vv8DC7UYey~w*|5E2yub8Khp`g#*_n7-1@??8QV4iE)~{kfR(LKQ^xoB(K|l#CGR0c(I{4q90_7S^3%o|M1;xwPEb(O1NMUD}@n=nN|eADDpYnu2w)7YDWAIrEBw;2Su3@FE(#CiYMkGOEW;Zl+}=L{DgN5dQj3Qlr})587PJFc>1EYY~9^&ouVWt#Ufij~V*4i|!VL2_SdIO%2F!*xp_gi;VK&3nkC9aoWv>T2*}-*ec)2rOmN#2d@O|?E#=Na#3cxyEZn-DxHBG6-i{~<&=%%jMsyrr4@WdgLuI<eLyKIJ7`94seC4~M#$={fQqK$&KZ=}xRyEi^U_QWv7_u!XO!)~M92na(T?e%VUUyK*GGV~j+lkjj!d)+G{@1=c5_YOpw!W%lT=Qb+-r`M^B<@l{ZgTj3Bw=rQa(RFnsAi*fI!Ox<~*3S5LQFi>Z9C1M{|KHz}nl@Nj74G<4Oj^xRj~d6gP)yc)cdug3c+y;fWbqSm1FQ;{%;Uyvzd*t~ocgtIqfFW?yUx#*@U)E&`4bn@m0B@B89$&;z?X(|=>0zYP)&qC6~OT`H#hsCm+J^AT$_{I5=Q{~isI_Fn_Zys~{(6dV-oFZUgHz>6k;g#;?&L^)aq>h(Gpj*_fYnPx6&D9>))y)`W3;y8)t)O7ys3-=NzHXqH#drMaR!kRVYDAltKPdDIvKeX6{$@bOh+K-xjy)t}(P%}l^x&aHw0MNfn-c`v(2rQGV11`yXY@g&=m*TJ0YgCwT8v{Q2DTkvZB=!3eDS1|0LD!oZIs>nyUrVxuhB5v{7AmlK7D$abCz|xmJD{-UA%kHxB(ZUg;s(S9VKJ{6#PI&;yKwGbXc1}`P_*aL)mp~blg68H&SMc1>5r`Pg;CgY58?IoX@!Y4%7+G_tbXA3ER`7dv73!d`5Y8-pPav{SSV!+jnHbGBhO*G2YpO4zoFNQC_cQL{@sNwmNqu@0;SCdT_48zoaV8kp&eRucw#ZKGbdjsN9JmUav%TYl!W)+hi#Y3_1d2!93*g#IXv_71a{NnGHOAkmd|9QRw6ox!sTZxw2iRC#JLF2PhI4W3kv}$@NlsfHCKY0R-wXBQ6N}ch3nyiz5OvubBVKOFs1kOF>M{rE=uP2%~woM#Z5uJrN>qhH%00zIbz2mtO-vch7KEdM`;j0Jm$pDa^w>ntjq*54+AozR^IA;@<Km_v?R9BJoGfvWZ6#diB(Q^aWY}*_urMj{1G+PnXjp*wrDP~l3t$Z{;fF)Wz$(Lp_ZP*b)HL(ISjq!eCUJbDY9Y`%o!i0ugKXfM>A}8ghh3=mmc-aNB@3o36*(frw6TYrD`P1VlYApF@Kk85z|XakK1>UF!Y)=bP1J3oO_3B!YcLi+0BS>9J9a-hPiqSG`!JdMx;b3m)xI-Qlr+MOS5=083Xi+o<!UO^WZ5M%}NspMGXK@fgWo@0t7k26uJ@2A~Sj(V?i!*-&H^_znzIEuSJCc>3+vz`Pw*XLMk-aM^Lh3P>*@M>ej%2aGArpVR?&0hT)tnR+TTt^ll*vl|V$qk&JcX0iai|Q(jlf1i_O2TIP<OAa7kkv-%Lwy-i}2%`cUk98I{BI!I>>B<Lm#x1i#QAxk)NNJHil0-M)c^tC;{YkhA_ygazLI=i(s=_JvOi?%LIP>t<S0he^0I)ue#!tAtmipH{fqG%7~>s)Nu_jRpPC|6{ytI$80J>axdMJck1`zNOX6?e|ZDT#5>ZJ0r`RMH^wH;Rx7VhAHN;}4El%1Ysu{wz^PH@ngu38A!SNm>-9rMc~T&z5yuT#yI~>KK*-n$&U5Ui+L==r9+*siYWMN3TG)eeCRRqeGNA%$tb!L#zt-A&c-_hv2Y>SZcN_7Ic$(Tv|8s0f=L3>9^kXK)&*_Bm(e7FZ>Xxun{fdEfA}nxySScq^VnJm;ZVlv+T;c-9Qxxv7CdAF}}*>N-RM$dZKW1ZCq<@becgLq_q?<wm_x0=?c%D!bVX!d`m%i&(~uEb!JQ;Y@J2py-lW7RJmkbE5t10gY*vOKkku%aX0rauFZ3tn&(;&O!}^Srhv{#6>J|X)kBVE-gHuNb||E-t&jsb66VER>}E?DhlL_?eqmo&9G>78);d!Om;FU+R_L!Au<LfwW}vgzxHhls7P@8wi$0|u(>pOKf(wl&TtS=&3%ghzJKU;dA*u$b38pWdz9Z6_$N83E-3k#8%d-9lNi&F05Jd-)u5DAYC~Ykwj3{*$1~M!L<*k?E-CYiJGfY0gxn$~=`_II9PT!2Tx%XMx%JvDIo$B3O6o+l51fE@dl^WBA4GhS9eo!16p?(*MPRZwwbbfmZoAB#fPuN6pGxhP@PCP+w;RsuclLmDz96=J`izuAUhzdi%^LM{x=xpy*Zy$^jL)nUlAPL|01O`9p%5ZODE)5^u9Hn)7NF0&H_#D87S~Ivpj10A+0uLWLi&!$_w|9eLcI&u0UmP(NDZ69&9%I(0k#>Ot01sg6GYSZ*D*WSeSw`}YJ|*R<y~Jd_;F20$w?2dSkk3-XLp+;r;lgAD3uldrdIyl2$_?kgXOg&wI^}db2l4>rMJDxGOI>S`)G@pNfRES$;90^T<w=BsA@fauW&n&6B+TRU$GsG~&+Pl5#x5P_MbwQJpt?gHW5R|X&FOYmQ;`<mD#k|713)uoYKR8y+yC^duN~>4@ik*IHXIlhYmWE@tqV+GfovHv-NPH}NbnIpNjbn87#?`6nI=A%AUu#~6dwrnc7asaiblFpo7_o0R_F}UfoXks6AFWrA`g($dRL2=FST=$(4oYIHL?0PDMw<{>OVKRWHcHw*NC8?v2<i=_RY?6?|m`);ET$cOvn~|xspOCAX221NRLNIRKQQ}gA%k1GZCVND+Oi3SSH*FG(k>?5du<0)J%5aL+i5cnwbMN|3r0C(6|9M`aL->UdX)a8$|m!q0Fy;s}<^C9YP$K?S-dwoF`XQl0gGG>w8znH9tIrYw5xnaE803Q)~=;);j^xVgE;mi}6t@0XUKEcv0!)o!Y~lbMSyqAVNtD+eBz?I}SEM*(KvMoSu#TRB(Uwr_cAnC?~BN0kSke;8Hut(9#jfVqq+8Qh<Mk7vL~EScGSSSg!&I?<y&JfhUc}!n2yGZH{@u@qe$GycN$x^N7d=)teHyaz|Krj2N-0OSxWX0b9aeV`&y(zO0U5%Tp3Xsj|Qc@gw-K)-ln}s|R(n6fjKZl;|3AHnNO?y8AyNRaDUNyy{oEdop^ivjL%5NFgUVUqpKhLkWzzE$<i)xKN#xXe5xa7gLEVd`hpbPtNOM9TcRqp3UiLKIW8y<bS9SP)xMB?i(;zFscdAb5lrXQ~%TiSUVf+tOZ{1mc{(cq0+Y0n2Aj^adr$QvRU4GTF^n#u6Bjwp1_NMrLmR=IIJP4_7vM=M~Wp|sc^@fSJBH3q9j8z46_e1qh;3+ars7i1<t_tzMDcIP>>G!=Gm8FSp2EiO(LV)PGvqtdP6Vh=26^<Wz4V#mU=EmuoC$%IIH=<%End$MnrnTR_VI4nq&`2qh6Ey#B!j-F*FxJY*1g%4p?Dg8D+<aB#Gx4#HIxRnL^1U>%`#34BbR!32Pa)6oj3DtSV*jGvx(<hKNy#w(If2uKBS5u5~ee?9NYffhjucDbMFlPmO2rdGG+3vR8&(>;VrUVi-cIK*apL7YO%S$5(VR`mf6W?b(iNSOKmf-b}|X5beH0DOKv(hHQm*s**aIYqb;qXH*w(Ki!6-52kOj1?Sln19qq9;<JkeIUv)3^NS`APn!%N$Y(9+qcWEfXtk_!z5pKa-02*Sy1K8v#4#%nYqkSX19QjXCW|4O6Yn3UJrs<Z<NfqK{gnSoV9atw#5xr|V_2Mx8)+#pSs#Qqk!+uL=aG3Iwd2QU#ZWTRS$kLt@oYElw5P91n)bYG^{y|_00lP2XP|1ny~Y8a!NkX=jP~!H-b~97$K>*}q-set8Q|m6x3`@U$=W|+FhH5R2%o=)eA<!}s1(qY#>EcA?Nl$-Dqm4HTa$j(TZGhblE%mhzZCui6txIz0ZbNU8Av(ui=kIUSr4|qD%0~Qs(}cy#znPq*hUEnbib^ysI@TE#btq8YytZ2RBh+eVmMu2NoU2?h<(;bU6zSNP)HEGC!s+NrB{WxL<7NcJGvlMbL&Ky(7yLlL`7$MWH)gVoTGbHuu}Nc#H{^bZ++2?i>Ix^&tp+f$GP+Oomnw@b)gD&0$PpvPEe4*QHfT&Krm+wkYB+^Kmz~q$yl^@W;}(s4u%K%SOh0}28cT@jQPHJuFg#{!b&o&Z^hDlpE`n4YV-ZbJ+P8=iQ;H`fWUGCNmQOl!UyMlzu{-ob9l0XAz1Q^cdGFy{Gfo9ng>;#6(PP_&kX=bfjC)8%Q{R8%w+d`GO<!lVgV}TyS?uKuH+wHCeayv4*ge;W87e`j@~=kyKxEM_REJ3($v1j0&U0lVpos(QHUmdo%-z>Wm&u#LWTNCtWz8oefVHAt$=yjg9QTpFo1EcR=ua8wuCCj;Xc@w7kIhE;>F-|uMy$|k%c~`D3chHxO1H#QAntX^u_ieZ%32oGbEC~gm^1m2S`eu2hd>p=U4W!s+a;9>w?4je9E2OUfg)OEI1uOJtVag1)|-uWR)41-nY>^jZzb*NPMt;e-rHPhkMzZA>^ohs}N5`eN2(o<MaA3Sw~2;8Kn#l94A{Y7t1|e*$w96SgSPLg`Yd}C{1$g?s7|H?jWLe3Xes{64ruBv5OgMnY&|UL8+HVM{+!1iK@M$Pc9m*-?7_Gx#@zdazmJ@ynTW)YBgZGXdpiQL+5Ucwj^4#Z*Of?b{MTWDYTvEw&#X1EmYYPPgolI<%C=8#O+lz&(tBVBg4JC(U<yTDqJZ7INP43Pes!gZuB+&`BoZp7nS9uce-QB5+FB9ZP&Z5iEq}{Sri^VSHw)~5fEx&{>Vk}0SAz}r|5Q+iACI>i6WyQ;m%gTGR9Qt(#4Q#>){|`zB7~mo*h?!w?Az)6J2+F{}<bC=Cb9q43wif3JTm-lnZ5yY?m|o(C!}<J!q6|nMbo->z2LH_dQlW@M<`FDJkxiw9ktHLG?dYaV9gKFXLjKi&Uv6{?H8*;zUA<oM7PHki2Xb@jrL>rPdEg5U26%RinWZ!2bszjx6w9W>{X+!JJrZ5kZ1qZhCn^&U*vK&G#yX)>2O}w&QlC!aQ}47&M;X`yW~hmBK$_;Gk)O@boz2<4uFq_n+}FT0E>3^Qtw*i?nvm6Q<;B#s!J-zylxPlYj{RTUI*OJj{uI_1rN4$nh|}J%r`oJ-r5`sF_J4Y5{5z)IpoR@Dp#NFzw-|+4O@B#zs;0AN5?5vDFp*vr!<xw~LY_x$E^t*8ir67GE4Ye>L(*nskBMinxN~U?$;cr{VLG1TIJGDM3AZQAYusoy=c=s8KI+>%VgPTMsl5y*oS&<Bna|xc<U^%}ziqi?H8giQyRudg~rI4}=y6=K;y=3o>4@Dvxyk@;06-P0V5@`$FWdV<I9FUbR<4ZG7%oJ>U^kXkCCqs}Mf%w->B%`h;5doeSrKml+5;Q-OMRiM_OoO|eCtgm#qlttBUrUI}rAT}{6-^o2#9icq&0fP1*Hy&i%ctLL$3M1Ne5T$Jo`qYRm_sO~7N07=0!2vumf^N8a_E6|XEq;T1iPxm_+G%1t{E|oM~167c_1ml)?Vx}D(9Jz4;v9{W{<@%DJTLIaOOfz|t9ut1q*N%p0X(`nv(0pQy7A0k1y69(0Up+(-G2rVTF?X;m5Q;S2xk~7H-vB)T;V!*<`@f75`8XO|j!Kb8&Oay+OV<WAsjja0m%t6+;m*5KAm`>SL6Z+y3unLy_8kbbp3`5ub$~f$)X}-Y=e9tnA%Q(kHr(x22yabMfDfEEv3Pi|l{Nh0S1{gL(E?yKCvsl&<F$n$F*?`=6j`aI1h;DNd___pq?%tWm;-(dILrsG#|hG)3iumPSW_+uBpkYyE9Z@hJqI|N&Mvt%RrWiEP_*_da_073F9qC~2oC5SJ9{xRo$H{PrcPko`e*9&0Lh6XRyD3potCTqU#wjMCKbB|klkbgC^;tBy!NBMt%KbzuZ)*>M4m`sAHloT3E*e;G1OgJ%BK}ZvT{d@U%`-kZ}tqc5+I)upH!(X20-KT`TF(YjI;X;LgYPW3705WAn}z5{Ll)25Atss`+2h2D0gB*0ojKCMx3bIZX-v`oetwkJ>;7k{wN`;0b6N7v<7i;uf3bh9-DdXsl(~&x0bSeM%?`9AL7hCy5_Jp1T2NMQv^^ozXZ7u@xD?1VH>y83~CC}m2I8(LlE|Vag&Jbp?_#C=e{mc4H&lcD(8Lvh4Lq*bD-XF0RNw06%KLV2M)VM!YmJlFxNBGkvH+X0uqXJR+i^DcIRVT4KVUl`dy-Vee}5ixZnFsk`<zFNY8EAWZ6X)_(TiAd}Ye2&{qFRp+Xd1BuINAyy-ZkdVla#lDXN+*RrgF5SWaT7yBrN5kUn5x%%!HI~Mc}UeT~=>T6<WHo2y#=eWFW{8NM~uPFvfT-;G|!VOY}ZRM;I3!6oIGGuEI8$5)9##$B7q&YB^o{fmE-QTs6yYJd%0V@6dT|~kd%Bp%I-BFdb{Ehhv=>vl1ymwcK{?FHVyfj_}+KpA9-@XEUk@6h@1mm5P4cbe~eOvBg?b8Tc&{3b{R0IA;g43K}qWg*)o~t^oS-lj6##G|>zJlR>gSE%q9Ijw}UEy+g-`a~3E4**?)MK~*z0Ir<_K^4cul+ric)|#|vnZvu5@qN2U)chSOTbExYyQAX?9ws@G@@g(E|<Yy{JqnOQ~lM_Hba`aH4?va-p5lLr-+YH1ZSY*en-&y_75JWiniqONqHiiNNqUze=Ra1Fi6>$@|xFcs{3s7!vjB0S)MvHYm<!=Y7t#!L?;Yd$TtM;Bp_Mu_Cp(OUIG7yZP7h`ya2r$mNj6A@FAh$88ndq279b65P3Sy+J6+N{is^KN)5-9xxj;^!V_@x!hyJaWRgjyl%^+ZyFzUX000#LDvkh;0J8uf+Z|gYboe$?Tem&^F+-TyQQu4Gp8H?(^H+DbqeF(y>f*nCnQ{F)TT_+lK8OKQQJ^YT5fZA1@7KGk+WGx4y6VS&*41wAW_A8nV?vMo>(FsWW{;8GH?q2YzTYtFWBA^oIyv3X4C!Tb3Q=jLHmy6j`wqF}Lt6|VrrYXvTdr4b(`$lfa)@zw1pGWZ_NpJe${7-}mBWbYd(MOl9menIRC_yW{`M<E(bH6Z-}enYx`xTUZ)1D^OO6nx!*}iFgs)NF2ag{nA`n_79n8I*&aY0PLg@Yxc79an82?{%=BUxV2=l#;?El{K``)<wsMPihx#Nu4?9ah|f1CUczWvqQm<nGrD|D$v#f%1GwU9wDESQ7@%BqfgIgamvtFw%Ha(W;I+2G``5)u|6p<67>VgltZ5|f5x+NtYenETXjJFRtX+xAkeX_Hv4Wh~^<yc`y?FdZQ%SV<%8=wUQUDUn_@m`u$U#jPm7U>z;iWk3?*Ts_o)#adx~umVgd0xXR+(l#<MO*uiilm>YHaB8WHHWZdUf+tf}u#qs*28RHNMsmv5$q8!|s00iQRD(#={r8>_LdYK<T<>+|*9#+OzDExhD~Hr7;=<ACsF^`$BL~8#0c;^#w***4#!}i{6NZ6YoD>|~5ANrY$<&SQ;~h`-eoxbkrzY90?yd=27Y$43Z1v1#^st}yYu80^xe?Ycm*h$*Cn6!2Cz*l;iPcI%HQ|sd(J0Y4`P{gCuD4Iy?^d$XNEiY`>DpSi%_XTth4q@en=!lhN?X#jzOI}Ez%=b-b0?<<OdZTiz`(X?*G1ymKb?S}*+Jb6g|fV(J2pczB9fFODYOO&qzmX|x3EGyt%w3IS>Bbd7S9~nw_(NmeB648BhF6QWae!OPd0SwpbMCsEHQvtv^I(%yijj1-!UWv;wcBHB_%s7k2V$T->QiT5}(~@k6=B-mXYZf^WucEe9LEK;W#3(FQKLyC!;0hzo!D8I_*fE>ajf)HZE@*?;*w8TVpg%7tLX=EjCSBJ=qZ-w2Riodo6(?=%;p|D1FXsZ&>&&@k8;EmbEHVX_tS)ELBS2AfdFYptaE6rzFriRdHg<>mMYcC5>VKBPBI;189=w$#&E`!O<jYFDm<q;hIy|J+J1jA@oVPVlungH#4|crj2AJT#HW%VARqYR1G&f>{n3sPihVPH&b3Z^TD{4MBEZoF;)j1zc*ID#{qRGziSalo;Yoxn6M7DhXdd>(lILtlZ2QTAfF8h^Nenqb+k#+I0kT8N;z$aMuf;kisCP<gAhb)K8CHp#;0@ieBsB_OIGWX&k-oZm5OP&lcjHpc6};sPrF1$u?~<BGG#NfMn~R;A+x<mF)o-Ht#69-nSfpqIX$z383GsR<=`@)dHR2J!zJ`c7)lt=1ju0(hTV|MF)_TSFTFsHZKqNi_4hr{q6Og8WM~3+1`_M8kfZXP7$Rnykl~C%7=2$_dKacOsle?OJd5pQ5ATAFcA83Zz<?TNHGysN_3BFJDJjX=>WK`@WX12qM@L^fyOO~rb;<B|LoZCb`}AC6GUN3(F*QIpbay%e`27N~d)bYYT$lXcUaR4^Uf8Ki8T_UUW<kJ~F}3B^7|SHjRp@l&Ym~Z3b{BmkJ&gs+q=F#85hDVWi~i{on*Ta0at}bOaKjuQgbJ8!x}pnupP|R67QRF;sO*PL(m%UVG%Aq_5#igMkh%Q0*SmKYxNY<kfX`7~kd;x_?QK^oT+%V{C^xeX8w}!cr7=`k>p|VnZk`^d8J2ivD@oGsZn=@mMh4a$LXHP?tSKW6&W~=+ZzwVNERZrbi(<|B;W_<M2oiKe8!M>N3be4YOr`+v1!j!`jZFm{1gr${&?<1>qT#E{xV*6E@7NZEKC$K0LBLk})D#O4*7Jxr{j@BP`oH#g40=3RS1W_qRK1y}h`%Gp1DW4(g$M0y)*~wFL3i9pROdbBgTes|Rt*Ho-@CP0ih8UBg?`g5_nJQ`JmO*TtXB#$2KVG<2Aq5#aO#B{Cvbp7L}dl&m&b=!V3WoS$(!;qMiL)v#MKGAtZH&y5Z_6G(*_EaWst_%u%*DG7MFr3J+puRJ%g}aYmSkT{*<t<;SkHV2mK{51~%!>l@>8XHEWka##B@MO``I<hVo5S&Fe<kowwQQZPy~i_doZhNCvUSO8S@Nb@Yrtr(e@mwp2Gav-~Pi=Nnr)oHLU!X?&^Cp*JvA7Ay{Sl2A1)X7{3-m>dO6^r22D3mf2sh9mk+xnz?8T18M)YP?=0!&WuF5SNc5cqqv<g=PEuOvW@Jjgqm00u6UgkNCx!y(UU&Lqfobb@EMN|I3okW5_OyMtp@En!X_cUJa>#|1YTTEoSm92`wjAVuV5By!?%gnY%=Dd|d~gf}#50-hiZM=xmZ#g9Zs#fUsb)>4ykXBW0bv%Nu|<6c%;bq~iv$hdO9t1DdlD{fQ&$r!qHC!yjWp;H-DjuFC5hmN7X!aU9}G@pNjx-rx`$nhkx%o&I1ZbJW;1-vj`X)AW|9s85vS87Q$?ht7Ta&!K5|Hak<ULoMTg+oB!tvQpDGd}z>A6nYFS4yVtO5^a!pUsKRODD<I|RIq*})t9lp+^$qx?t|&<>u@vx2UjsU=OA=ANge_WemSC$C0d5Et0rSSbRM#w@AZSN50*2D|IaPv;>3YZ8M1hneKSJ{1RR0_g6eaJn*`S^{Of?c9c9iGSgiwnT3x0*F3`mZifXpOR$efY%VGqX<T`C*C8J&=wq&?orsQ5M`Y~lU`HQfaG_=DtiLMKMXsO~S${^hUOx6!@E!TDa`_@`^rNT1(0w(@L@sH@khxX3LyNOHkgcu~CAJF<cOc?$8wU&AL`FxplcgeN3WAZ~5G)n>^3u~iIlTi5BHaTtxix+g-GfF{e_M(xACo0ixCDjK7oaS8Dsi{?2O!0Ed2m~dOmACv=q5uqyo^Ro%pr6i=g(Gf!3)r4;M~1_2h4-22mOQQ<7x)$&u0h1Q!cqkW4PhjMA8ZJ%18o0tQxQ@P@AwE1T#GGs)6m-mHOB1kC7jZ%^AU&$x;&jm@NNMkW=gXOb0ACpV^X1D2));RSPFbov4@vT7#YckE;FNt=2=Mq9%pfx^E<y}U5akX8A+J-*;E)7uc1q#y8?j6WpZ9Kaa2&Xbdhq~2^&_Yy`zeqwH7{XiJ`ZSiPQ7Yt&|epxY^NV*&Fym>kruWnz6^?>(0hpTThdXEn^;Is_h(QztX=|=ggzDf44NriZb&O7JxS&>AX5#s2k!xK?Deaa3@gC;KqEq{*D@vA`lJ8f~r89(p9H(TR8<YvupPI*t4gcpvA;tdOV_lUx3xwg5uoB+tElAYYV7b_KH}k2IR1szwURUt$fvAcXLoH9_BdWS9bUa*il3id%<kUk;<V4cy+@4#7$6h{CFg~;N>p$&@S+!d*2FT=?A$}mV75lD?#|Kj74e3&f3{wT7(r7rlW9enPB&VPo)K_FHDyzXZS;S01cVDFSRJ!J`nAFrq<k4%X*1v(^_9-CyUd{vY3!%&p}$a!O65ZIA+>o1Mu6>$NeX{p*7-=G3_c<Jnql_scBbiYuc<rHZ9nX6pn}XM^cpL6S7T18@h5w6CA_aJ1IdekdJ)w_!Bt?{z+@vxFJJ~O8Hi5;*zO9>P5)YyuwX=sng$n<D%D?4xb!d`2mY=zVB>>-E0$O^&ShnNBfkD6W!*;)oUedpQtaFPnumA384W&A6hS@*?j%zrI2eMdO+n5y$Yd)$$(w8iB$d6_PRZbXgWlM8#`<5ymqe%c<J1GGXvlnl9gSzZ;_S9L53j(>hZ+sNn!y{$GE-jtf+f0Wl#(C7{NpHDA+Fa<IS+kN5!y>>dRoP)^w+%#RVKTpfGBt9u+F^Xnp4%B3Rp?;nn1fRInt3BSI@tqB-pc^p+n0T^0GzQ^6DX+*OJ!uCmU?sFJQXRQd}F`Fp`ey&{-QBhqoLCFF-FeMK-V1q)Gkoczli)l;YikxR5hYQp)a51KB|wpr=v@~EX^O;K17uTSlark(1yu7Bi|%^6MxUtg=9x9m-u)!bFZZvtw^vt~)MRb{BrsBipCYB4YB%f2J}iQ{&yk_PsScO8iVBStW_m~G_dWa}7cA&-Mdsic;9kn>(Q;G5~RT(85fA44axN7l_k!#Pd%C3J|Je9-hiz<sBsg)@^qrxmwAXig8AQBb~VQ3qHMeMfy^dcHl=pU>2EMHu=_pJQ5AzC%H4y{mEU%M{-d5{|t7l6v~gLi><uiiE8S;3TW!PYCBBiX=Do;}qZ{Q%;XBuVl8CCBNGp^~~1e1}b6rS^ezo0=F1;xi%4}=jpz<Vf6x^43&W$ISW^PlM03qBm8?;f+yUb*K&h$c)8lmmzGOP3FVM@jtc$YqOQD!P`DBi;$B+Ed6p^tE-<z2Z@CgC>f9K#_BRv8Rh8Yl9vtNdP$l>KBDGQmQkw;Xi6aZn6QvO|Jn%);4<eKkNKx{tH6)c;D%{3$;i_Zm@MzCAL5xNXS1{IGQJQh0vD?7XJW&!9O!C6-D717_-z}_Lnql%H8|T&L`!baTGCR<B3@d0yache*oN%ML`{e17W=%09Y3OOo0}GUCXvtbEV8k$<A%uQPA~Ni8olN<N<LQkB9fHBB-Vw)xCRYcQ;DlSMfgm2qdIn3`MFX|9fDz+_md5(S8UEoX!6?WjsG`dt3uzMJ#IFqSjmI0H!rpZHlAtVKorD#i^N#wHG5#X$d5$^+eCPlh(*M_#*TcsOu63%wOut~3EkXS~UyL;9V06K>@Twa7@f??-&RlUJe5W(rK8xa^y-Zgx8~^BHA#h>K4X7kLxa)cnK-LFPq`+&KZI0H_$N57Rp+WoJ9YRK7PqQB#;n&?g#{w?jpPUm`NQB@!x37QDQ~IY@*Br_qHkm4?hQKOdz%uGU_$JjUFFdAnkn6C)lRRzSdVE8GjnL%w!rQwzx}R3qW1mnz#KGvVpfbArvU0vRm~FR!pO}pBMIJ$4u0Lri8XEeHYY~Mh-&64HF97|e`Wqr_zQWdu!BvwQG0gnpY2XNmN#6`lKVxGY@Gq-v8Dt6=<e%zaE`iZg_-V+%&;Tr$%vKyec{HgTsjsQg*D<72wTyWl`8P%7GNc*14069}nk-0))}AR8=1XFaatADGHh%#T3SR}BrhB1L#W5B=G&xKI>cy0vJD<^_;jhq%l%TVx$*@I}Ys~1mcG;LVsyKGv44~<XbJNZ{86cMK<vsuL&y%q==8~$x?Vn3TlQ&EPi^`0zwqBQrsCdt9_r7CavI-iU9c<mZnjq%D7@_t|uPkZSQ$Fl0%L<(@T77)zwPhN$Og?OtCN!~y^Q;cs9QC?i?>55D11v1`P%<zQu-i5#T?hrLX=5n%T9e|?&px#e0JcPTb;yTy7nO!Cf6mEo-Sx|c;%D;N|IdewoKHXUzCDt|bKUM+B>L}sLMoOOM=GV^!X>|i;4eS`3+gG!UNM<p*?-+vu4MwPd}?0Mr^4=<w0DqU!dGeXoCN$KDB>&wVC%vPZW$9pT!y)f;|Rw!U5SH#gyZm!lZx3)b&@^|rk2S+{l?nE4itwMg}wtmGOPfR@=f+(HtpI3pV^+7cmT;Dj*R3R6AntSQHplY^chtecScE-a<y~$vcMLtd`k<VTo&ciu2a||da$~QgF4(*Jo?;5l}P1s&vcKeG%|E*&%mpBVnFO?G}T(A4v+(hfY-@YC3#{(VfMFzXJC}(4JSe~0{Upg6zuDaz}MT0FN=o#O(jMBaFzQt!5S*AM`Y#h32M*sLm=G@nbN!s_6yMbL+a6DBxTW(^JlK1k=+p?ZjwSvd&(V`J4`Q3zU!vvxQXvsHcUH}3vjsA;(`}kA?~g4>;qpZAbC6fhi;7lNQW%;W^TsjxDj}Q*F}O;a2y^@g}58eH4h$rfWuVv1Ii}NHAld1h^P%{d*(~y+^ud7UGmFM9!!!4y)W1orESmJ16u9>YA1c30(+5FjjWpU9s#WEB~o_xrk#=BI}uUlknFE0iUM54xk3Xn162buLP}y;CKX{ku!jf!L`WGiE9h5P$(39QN8<qne6UFZD2nm`MUB8&;MkBcam7sObZ}58BFy4}Bs_RPS!A9F6vRAm1UZ}J#avb4HVFmXES80JRr)L}$#@wI8RJz>s(`&ab$c0gd8EOZ!)>y4Yc4CFb;W0CBBax=HC_vs^e0G4F(WQukg)FMaIg>ey>F_nSLgh=6c-d3&f&aZp*{(H9ABO8rdddRFP4$v*SQ^06oovL$xKEzQrYw)9LXvl1qC@_KNq1x`1<*iFhZia99QFheGuzf9vV|V4~ab_3IH2R1<SRx=5Q?B{(jxfO<#Q!7GxY3B9G*})$&K<5ofTVCKbUM#u6bJQ4~c{6b1+t6!md4Sa8R})ahhMyvKJ(0rz)_%8{6mNJ=L&sU6`IlLJ1Zq-rASl++j@XM074_s0?O0Un=Qpk}}U`!U7zr``>MN%SdE?FU4fj{FHZrH44bO4tddl+RQFCLmEkS@;ofD!?%US$zNypt9j)CJ>T90vC&=5VD62yv6rVR{%#x$3E1c{~J&zK=D{^xADB#(l;_39;Z2>`}`1GfP%|r8URD#fT03K0Wc5)A*lb6D_BgB6$&1}VuHog;poUZeS-`dpz*0p3Z=zZYK<I%3@%VOWrr$Qh#miHeFb<XoJrj_1tiVVzFHp)0aFnhBZ|V%fD9%GY(~&M&I)@*+SJDB@Z0Op2)|lbC4}A4PCGkFpHs??U#X;0T3P8goNc`}owDDy%a87H+UU|}tdL6oIpur}j9PcuZEdv@{?q8THuSI7(l{ZE5KeE~?@rxL2&G4-rj@f!_#K<lhAv^x{#f0%zfangDQLYPeza5i+bZQtJO5#0VC7}{xDqHPDonVtJJ=h|p8t^!Ev2H3fA>R|u-m?c8BvErJ6$?`8NJF`zolFG{U2Sv$4aZEJgx2Th*=10ole`v8Dng3zhv0LDcdRaS?5pJz_|LHF5Nb@ZE0)?X-j|Wu_bk^wta8uZu=>He@P{b&zbh^d?_8ad&_^H7mjz@E#JDsTB)_(ZM*-yzN4}sOZgFXa8#(E0O3uzkAn6YO~8C_2W@GTW3xmKtniz+eHAl|-u*VT2{K;m*bT<maK89z_lxsAj8}EaAFYJaqlNKh(n`&r_w!iW&|_t7_<(IQ+cO=`S6!FgqrzD6$JrBw%Q*Y5_$}5M<D__6^G3$<-efeHWI%UdX)cXsnw84*I3CByO_wsGPXzzfd^VbF9x)+N8JlKDrAZ_tlFsPxP0eBiWt$x#Yn)!$>ua7CTTYg<MM|l4NxL9lGo56Mkel1aR0YMO<^~`1m5x?TFXgj*H|qLR1=UJsQt>L!1_S4Vg8!u>bL<+_(3TR$*4jbG3QF+O_>4y75i33jZ`TfNTWbBce_Z@r4#})6v)so&SAQU%i~Crd=6{xdZk+L1{kc9}Ae;`%Z(9rYHN8@eMlo7Td-{|;;Wt+br~TQJes^U#8@{ZtMjNT+`YzpFI&4d)w^u5q*OygJ8li<T${Kq_#g;R=_1bk(ru;Y?M(a-}Y$+>c|GU<XKP99ZB#ER=_L?}ZB1KQjjP7k8Dv87+m<#AQ&^wbsx|IqtH%}GG^f0&|B95KADhZbIFYHb@?}Y{#pG%P2gt7VxM)pjcRymBjt|~V9u61FPd3S@s2OD*COt(XF4#-iRp}mknLek9$pfnTLmk_mbTH(*g9@l}e2IU3k1+@mK*w^Ktx*sOM;DQXd3&9@|_uTlK|FYj#`>R$C(j4~1bHdbB&ZS!KJSLvMm;qDOGO`DUZ=BMBI3CkG2n3oQ1d=l{1W}mXD^GUosop1bASWmP3(DTx8P;}j(ofP99maI{o#L?&o4hccYDzcj&%c=4*`TW2%gMxRsW7l?Xq5%e2R<W7#xdpyrGwoLhGleMgX{TxbhJAF0@A;y+sd_S3C*jkKWlR&O4F!~4T6y#BAAN{mK;vI9T%EJ0s-n))N~~j#dDvef`J8=MiH_A`Oqs$(n<pe8#=@_1Wp<o0_ld|@KF~uNE<?R#G{fA>+8Ys_+lhaa$!Oj?qVa<xHSwGVM4qSq9h+0g#izs`dpa9G+CzkDvLWk3lX%@T3<Ift@E_eTBY#4MSpg(q$Rt1<k;V|za>0Z1eyrB8xm3O!~waHMz8zFk{&;;Ef;DKP75V`*<8rOikDTXR3=Nf8G~#WMbSG<9NodK3nrmSt0G;ltg-+Cs-|_X(8aQ@5XQP#m=jeb36;N=a4pViP9(w7yf1Fi(%jgAy#sfLc|#r!-$U-f_#T8T_l(fxhC&@c|Ge3+AeU+qVc<5IOh6Y4gn=nQTIDQ&R2FPVhXYlj2@Xv#XhIT&E)z^3;R;cRuc$JK*v}?D=l0<U`Tzj}-Rj<m!RumEw&rHpS?zL|^r`U^<CGR-?=y}5HN_N<;`LZyc|;c^dd!7jDkfUL&sZ!V5U7D5m89D=IJk57U431L$ULz7yk*nIv+;N)PR6a;NZE|n<3ffA;BMfIu*uy_?898dQ$6+&%Pfi8<Y(E`Hr}q`hB-_Vs<JDS(yc42F4sC7Cg_+O>_8cx2ZG_c3Z@Pg1qxRO1qzpFau<~bN5T7}KL{By?rJbogYCFe0RR{aQb`XyHNBqZfl%)VXBXdhTcr9hi9{5~6cI%;RV=Jwj5)?S9A;flYZX**FAtRpCTF$k>bN>4*Sr+IkSJJd7BX;H6?SxdJT4C|<SzUd=VeWVfpKwBSsL!=^J&&~9++#8OB8w&NMl?L7>loo(?NNY`ZQYkO|6u$c3^WI3Ex^7yr3pxinBae6k-q7hH|y)TALA+5hKDCT|}@nM1ZeZ++Ul@HA~;DRP7A?VnpDJ2&^H(<aRTCtO>VjVyxy?Sr;h%V$5Z>7E%q@PgaKgHkS)ikTJQKKlxaCt^9L(I;A(}gIVr}Z`Q<8VexBDH1cU8Z{s}=OPUZnYc^U}V5RD)RHlZN4bn~Wea60;kmHfYM`YQ}S=K5L&0!|D!L32ubS>{)uHe>0*i7B!NE<56_?9YI_VFp<yPe%EnL_?}pL3+V-=F?VD<Pzi+$gme->?4akbYl1Ez9k@9@4sB+iQaZ2dlBgB4JIUY#7WMq)Q>B5Aty%>i_H>PnFb`)cIW7vrss^S5m)a`P@!^iHLsbaMrGGO6M%-@7IT~)DD`gl0J-vIf-P%@ed|(9>%xw*`-8MNJuBUw47{8XYY^7PSP!>)u{4ZEJ{R)N<A#Qn?z3pjj@dmiPOP^DvW|v6L@rKb!+vuXthn|;P%rUSSt6^!N;a^H*K>SwdY&GKGJna#9f|Dz$Cay4z<}#Bl`h?qusa3XdE@VX+u#GQ=o8V%ChWoCDS|@kiN34y0~S{qe<g_NI&EA0O6>*Di2Nzc7b>9DAMpbm?va3pO%3Fv(zvhk6I&>2504UDh`#2l#Wdt49h^q8H|w+l17HfpEQxo-Au!QfpKv$-RpsaJyaG{c(N*cls{lla$D16IE%E5>^*xEE+xydEE`?8BD_~*+FZABZEDrkJ{8FQXnLaA;5|ndLv=Nkf&~Z?E-+Y_Kw)74V~|)8g*1uVdwXt;O83^LCJISzFy6`ZNYOV?2*X~`pDbr*_@no=nQmn3O+-VoHBg76+x8fLTDWJ6EX^hHL<GeH2#z&0EQkf6QObE|L*UsN;3Z*C?N3%uoTlkR>6oTT*2#Ph(=<^~m=0sSm|*XV@!(OaTR}+gQ{S6u6(Z9hwP1C{%U^X+x`pq~roJn8YvvDbTYWBG;N7^fyI^%iRMMqYp9levP)zp&Me|&mrL~Z|A*+H2S)q%I<{}Tji7DcVpadIiK;_Sev3k?y(&txK`;P9KhRfJ5rCA$%JLTnFXlpQ^J@)6X25+jgSfM;)zrN;Mm3MsKyvywPV+oXi-s$hz65ni$h<4WYwo>a6?k>@`Lg?YMFNaOGTKk_)kN62mt%Q9_Y?ag+nKq0R5l;T-vqD&5lhRsArKqqsI4CB3f=a}9EoM3%__aNkgnxyMl=9a}y-Ie<GD=YJ{0%I&RC$|CyGZZC7v3Zz0PgAm_TYg?#8QirCu@^z%360EBElrCONa)iJIZ<Bjo2G;O+LiMlGUJ<@G?kq%{3?i#wjax7n`65d*Fr)7@_-&^3B(MJ^vRzF6MSHn9Gr-)-)Yg+mKOB866|Du(;GDa%uA0WMqS=+vq>yjf@~vaJvw=g71dpvok78!30_!#~yb*R=ZleL?5~sOJh#Pk=<;x;WTMtu|DtymLikn!5?n-W}3~2LopS(AZ~{@-i3z7fwR%uWEq(UMFt8GK1LKu^H77hwHOjjj7XGeghCmo1BW^|$8E?mPR7LL35`n>(lDqJtR$%9*U2rK0RRB>0n<PL92^qJB=T@H7z&akPxL)xf{D{g5GB+&A&^2qM4=Ef%s65|0SpLWAOQdXdqblDHt!*?EdVP_u9}nv3qRm5Ybdz40OOkYVK#AM)qhJEW+rk^{;-~Q*7`l(Nv8E-M`XSdp`!|8T3b9(6%xYD{X7w~^a+)2`vQ68$?c4UXaNJ=$kyAsLaiBpVzV+EiIdLHGW!*=ohWWU*%F9kI6UnaYlGJVu7o5ogV4qBS%J#ts-$LQ>x*p;UwX9wmFSQ{<pWb^8Rkd~lf58K0bi-V_aYRdl?gX(En$qes5Wv}kGDRC(ZHK?kk?9QkWZ{;CU1spl_xzpP^xwsrQ!S(^ojtZQ=E<G?f6&KV*sSXTVK>q7zG#~1!EKSHJ~O&j#@dV=2mSS9%yY~3!41!eTs{swSR@9ik#;x^l_y)dQ~Q@sx;O}st^C9##{k-B|>r$ZDN$WZ=@XHHc*;h-DAq3^GWQ@s~0#V+iH|H2@vbU1p3^S6pbIxNlbqak`}y$EiR2{M^&E?S=m8C;@5b{e%inl<Ydm6k**LuV|`n3n1V&Ub=n;3P5ks{@5T!?9EdOjP!1k!rBl!56q!mVC`(0zaMd3noJh{7bjJOAoh1v1hf^nS8u<KI6#fh@(FXY-w7`2*=+&iHQSN`~ioIhc1T7NQ6-DFWA{qV~sE<AbWHzv*+{t~eByTuMj8HdEtXO9qB@N6h4|x{eb}qszP=Iok3vL6dM8eNeYIOil=cq$&IEn$eD`>jA&9r#rb_cz+ahgw}HezJ1mN|2rt(nb}9_|o(s206KsR_^l7(y05j3YjDHo$QBOw_!?Nt2-duT(b@uLNRt)(uUgm8`FzRi(ICj(|8bAB*KD;c_ZBF6Z-{6NR@T%zEMSnJ8ZnQ+q5`!g`r9gU}6RT!A1WBUP{EBk?x%p-^JEj5(4roZ9}I6t~IvJV_o9o;YErs>g4aP`50uD<2EIH}X$?Gn&Vti-&S+=}dAC$GKzqbl9x?z_FfK4ybFl+<tgPpwWb$aX^Hy-}GZAb%-Mn(9J6Sf8>pO2{NkQe+Ut>Nc;%FiHr@!uo%f1%)2<;@dYr~KSuxnOa-j*H5Q9`EaasB#e_D+sO}g5se)3@5!xS^8V0n<>T?d;g*y#v8lZD@?uJEph0A6uy_dfQ?75&p&T1J2JfQivG#UpXq^m)ol0=A7v5|<MN?C9TJ3;7^V8ydZ%fVW6q9Sw1o_Fq+lN-d4b9$c9Y^90u6vrvT#XI-ePMvCo2Z(8xVE1F1QAA6sF!ct#E(lXnwPrj&2u}L`XU7~U5w1Tz-lHXh<PN#T;R3Ea??(7W-)Fd{K!U?$v632fM^6Jq?=`<;l=<sNptms}AR1d023TZM4`THD^FaBtu!m_|A5SHJK;x+U9P3QS7>ez;!(akgL&~5Yxc0)(`aj=ZxP(XG<L$~?<Q4ffk4beE-bRHD=kbjhRafBAsvi-T?42LJoRfR|k6hCS(p%4kmlear1?r84$EbHJt$H9%aQU%_-FQ;SS4)0?Fv6?gV$Mxd6{gsv!U?PgQg)?n9To!xLJ}We0TH;PCK6`1J#ClHMv#6|`{g=+!&zH+-&J_LD0fo+Zk1SEfS+pT)h7Ra#h5LY3TlP&suv35`JT<JBL$kCSCpfgG4O&dj6)akkoPN+IuZ<Ue+f0_SIl15%<t?@1sxQ6rGD^6%QIPBok{w-)&Hd#Vm<@=h}+%8;dyS7y5ty9-<2^s?|D?&{sy>3U1XKtdcEq2Sqi;RQo=G~QCKd!8$I&aSIQ2s%zW(N>&~Q0xz1RHQK=cmCp!iy3dpd+3R;C(IJ(ef`e(e>65bWQJvvXl6xYm)<G(ByyjL+5>VH8RT|puQK|ndZL3(qLao&i5a#COgZ+rqGA&K`zPT@oF^B<0MU#e#GuhI+1=<U^-#voB^h5L%2#8T7*G|&b$XTXZr0Vju#Lvz(ch)My^pxk^c;7x>3!|jA_-*i^dHvLTmQTT5$fn_v4VK~q-D`_eK{6?z?d_Vy(!9M15V8=_3)X`NBZeh>KJ8<Y$3wPf{alZ^eh{lBa&Fi0mgJ?T(<>Q^#SO)_#-Z3nXa|P79rF~Ajhv>fMBng7GNygqYpxl0B@cIfsO&z~H`4}L7Y#$tW>-iM~HG5hm(!tfx$y6*KHw|Dot+w(iRb0;?kqI=<DGXRf2QDbl$|2tp+J?i_jWsAxsC7sQasU4ZC^deZi9U@!sUPFf(+@Q{;*3hnC0)KnskHe5-wW@uudRC_7HtnWlQ2i<kKML>n0;Dst)6VVxKX1*f;FLHE_aw$OdVgmT7veccBz$@eO}wsc#K~J_#&C70rXT0IU?j+J>11Tpy0GLMLjG|&?zchtoCs@=N(5_<rQp{OtbeKh}0xGlItHuQ3=fK_p~>m$nQRf(A5Wqez>pp>YQ3HbM6r_K89hjF_suh)J9a~)TXJg`+NWVwA)OJ`x&(s{QyLMXy+@cQECwRGmkxm00U>HC;L8nGGu#&z@y_&nMKF72;4uEug^QkZjG34BVZL!Vf9N`<bsQw$@e+-Ozf2FRh6t`&ZwJ$oiyopk~*)uI~#F@0Sb5427t`19Fu_Z*D#5Pb9xdA3bU7Qg|TiD^uE@CQEN6alHm1t0tZ^F<~z~P->FYv!~B&qvh@E9u&{;uZXkt|t5m{6ELkA@Vs}GEdO2wa*Po960WAw!P9V?r4EFw_+Xnlw=-wX<R|BQjXw=0br1J(XCoVn>cIJ~{u^GtTD%}K|Hv*r<dz|=`TD2}NxGMK9;?HX#E5z{%1)f(C5^DNDxu`nv)psBUF#<)U(=u!w`pGK`);b#M8_2_#?gH0%l6F(&z?W?))Tn%{-Ip>JNhK3kaGzkdo0&KNQuBh8`78K)laV8>!+fz8M#*Ye3Ec6z7_&+(Bp5n<OU3+XBttjkd*HqoW%;HfE6#(&CNj?fNLgp)^&&MlgD`FT+!FLkGjR3jaU2$`L>gSADZw|Kg)e)1SCvb~Gzvl=rO1msIT4E|IgICiX;uXRF{%)X!OZOovl!`I0%!w$v{wBYd1qG*chiVoNWF3DrPv1IK*IZtJ_8ra+9(sve<fgOHGwJvvC0=x(A0Q#@9l>JyLY&kC!QWR9FHh#t}bk&7^9r_m0EIsK)jBg?=rnO=Y$Qyv<lqEqiHj5`tm^u?HjS3;rVcOw+O>aAKTSqsMbWtq6I9vZm(Kf1wD`^TR>r{LtK*|UEn3-fXI1l6Ldrq=N~?h&+x21f|OZGTkN2`${MJxeyP1|9DhxJm^E`^V)`@%h`rsd=}~t4&=C$|*^&V%9yJHm(b2vOgYtal$rPw8j{^uHtf<Nm>xr-fA~zVX)tj&GL1iYvhNO(K))~c_@+(bw^E<bK>rkyheVfvThuHNgq^RvY02c~uui8MPpv%a>Zm@X172aE$fDrP!M`Ga`3l<EuIsDv5SSU^@vf{;ep$4T>>Hr+Inox$H_R_6)n_ETY>&nE-o2Y+699J@ljKZ2&FwVV{dy_(&r*LGyjrct#=a$3?azldkfSPdyCXgnk;)K}i2HjeNbQ%G{QF4x8Hl6Ngm5k1QyfN3qhDeXK17|ArFeOd2t)U*b83BG|Q{W+KtT;%m$_t@`n1i0ssHi<soPC_&5}u`s2lB@mB43L=hNRUH@`Pb1h+N}JuO1b-!qD+~wr4HDxn0l4AhF+Ip1>OqVjhVkhRN72Fdg24nKMBVa?Be*K+HvM>ktd9(n!kgkW<Kym84LY2majhZ>XmoA0;=DUYW5nxu|<NC2&8gTPj=F#~Hj>Zt-o~$S}EL>6IPEgFXyBhzY7q(WsC!9sy|Oo)Mls9Yz`73_h-g4J2o~_=#EAJQs}=&cjLCpH}1-t2@ZtggOLLU*kLT4v@~AX-PCTNsebSAh&_l04e1Jgzm2Lm|dOp13eqD4_^vxhjwgG*+AgyLk;RpH`a<{&lnQLOPdL52?xj|e8Ks!6|X)LY&;_ePR8pEvLgA?)yEoPE^?mA2n$!!C>gnz{yVsV2niHLe$f08Kj^<!8~nWEzd%WijGMv)`I_2S@YXXbiqO;J_=#X9i>DrlG8Y~xsoLaDae?-ZuPA&1NMHiF7#Bs0_#J0!+kn5o5V(y?J2C|rKfIEPbUvH!e!q!7@yO~t8=IeBApa=c<|GP!XfcWM51|OAuooaUq28zYXygzNlCNQ=rA{?~hHIAtpxhzRk^Zfu&`)YFpV)S5mB*^qu5!=BoHqo-pITaS>O_y0`cZnOujl+J&DgA>Q=_LHf3*S(4#HcH9=PDI%5RIPon&V}v%1~OP2?|GQ?OGfd>?RdC<bRQnb_nC0lc1JH-Y%)fQW_$&1<g@qyf)fxJ2vcYv?9T+hAi=^AlA2z~fq@yq=`f^NZb$2AsL*IB4`2&zO|VbJ&`Rw~;HwLS3ti-C2xakRv8KbE`w<{=-eD^-!AHttiX8=&LhlJ%`86gJ=NOJw}j}P0a&PDZ|RE$Y`ZJkn;Ef64VWzwzo`py<!SsXxo9Ln3h68NYMBd|9(HAdR9#lR3OM5d~@$wTrW!`I2w1VgM;`hXRYOj;F)Fm1$*%)#hDOEJrrDNv@3(EmUXqZ3MmwIB6qifOv#7f^#BO#4T?CsR(33*enn*!?gKN0YU0c!?i1=mn8<*a8|WLjk99T@($~NEj@H+E-QVQ}VZ&&^K;R3Ksqn|_W~vt$86UhB#B+lQ68#E+xF8@NMVw7^q_VEE2vNEh)u|h|izu$8F4i6&DNB^Y?IX{4{m>PQWDX7VVgaGMhk#=Tw4-9E@U7cbOY_40X$~{!n1w+-n(H3It)(g(<FxV(%U7kl5~IU+Nfz19PI)}+ddx!)qoirgDz;x_2{-Nj4Z_`2{O6<$xIrV&#FI=uggRmDJ6?voPA$kAP3teHC}WGzQr#y@F{<4FA3b=?{iB;0Mz`i@)&7NM6GyaoP-4CzW(m;1%^4JQzdPUtz%=_3V4Q=+Ac+`R$svkxZ@926D!GpQ5$`XB4^nW_Iwn1!FUe1!_!(Dfwh1p5C}C#f%3H{oa3Dg!yGJRiK1bNel4%7Jf<pPh9f-@@QhyjhY-1dUekYe%i@sj(_~4L!CyY|+>E!@~e~SfY?DnN#_=v4&TI0n)GcZW5(*WLm$fSlqch+_SNkZRF&A-g8)>6hS5}O)Q;oaZUaKa32H<R|lJHTgcp!$zKf)WttLLXAX@Jh1>X<prD?0n@OM|M;=^TUzvw8b!#2~TsRw6SEQKuncZXdzn}5f&cww+OLn$oD3e5|A$<iwhtd3y=nWab^d5pSsjf!Rdba($5{$AguB0A*huDLE;n3SHKu6D3vQ#Ay%~4X09$ZHA|Hm%t1Fu?;>^DBXXEN<e90a0wGXme#`8xMw~NcnA86^=rh?H&yyXqNQ}_<NFjsA2P1%E7|{!|W9!F7REX6@bZrFtWS5%uipsfGnsP32xhq+3`p2{BcN_R-ZnL_%<?CTC*<5sc@56)AAfe?}8^~nTrg^saY7o+~G>v~Y{|WK))OXb-9Zs-pR~Lagdg!8IICDW0HOmlPx@vrsa&5;>_d+y^kn^qU)v0`N!nx&J31=_h<(ZH;Ap)j%oh8gSdfk?;!6up2Bk{sf3II(n;tZPFIUV9BThezyM_bt8ivwh98gBmMG}})3_J&h!4SMS|Wnh!4%}FsW*@3&J24*i^;QB|nKt-?rv6G3_x<ydAC%-J1glC6r7owuvToemLCFocV=;)*uU$g5hwI1jyRwIW2`y~=#zV@uv5HtN2Iu{4;Y&~7I;d2w7RID0B4Wow!z|e+(xx$jbR~SV+SNIvh{rU;wLW5{o7brgVA#FQgi(W({pQoT~C}y7WHAX+*0L5_`(JV+I(2qr3*0q>&$^Gh5=W9DG2|fUsGU}3QD$EMm#vzh@RFX&4qZ!^>8r9SOwz%N$>#$=1q6dxiqEd&vOGsD+m|IU#O_Hf;i`1H(mLd4LIfwa|L~w=#MOt(XU(1TfLrGmRsQ|daH7;5X&0<_`{tK;Isru${Ld-)yaZ6n%tgf5GNq>!urtsEPQKl~2F6k9P#6QU)qTX*0zdKM?F90t!LwR<NF6)yH>o+7T*a;B;zjxNRs#WbuaT_9&LEK{b58+56EYEOy$(G>bE#|b`(=f<DD;PA~nq`+73<CD4$Ki5c<gxr2RiRo8yfP|n*s#e)Sl#iIVqF$!N;ki7^Am&3n7=O}0gWMM9WSJaEE{NKU*oi3kQaLm_*5F;Q<ACaqc@34`MoSP8spWQ8ALF2RQ0&lcu+n#XPP^d{M*U+g!>Xa9PQ&KQYY0#fyTJ0Mtrp5CcVOTevsrSS+pP@e>25>x<aHNN)wmiOYsZYzS)4vxf!+%6h`L+d$}s|UXIdyAESzjajzl}>o4oYkSSGkO>EQu%Argvx@ND!CEd?H#3Sl6pF5B68XlZZ*KT6y(nAV2!p*g5OLq5npg4p3V{q;2%iuk0dVzXXD&F%#+eo|v4bXl8;NatlYEwjX^LG_%+|(wfHx6~`dRF}IRo|&!H`IzJ;RWmkvPxlOwto}C>j(zm0&=DGR43F4@$z^t;QJU($<#`RJU0vIu<4FNH1Z}jrT?O&X78V~DYAi$AXUwW&r(bH&P=WtCz?64QRIxFUr!I(_lGwqMWBjB$-ysOoCvu}ot&fM)UIWGK%J&sQ^RScM(()VxKg7<&iJ_f-8UCx`)hfB1eIK|lDcmx)OLaYs;H{`fm<o-iCooFlm?m--nh6JJKznJhC299qh^|NGzJtrQf0Z+n~jRUoatGe=rL7W=&AfHTrdBpCKxi)I|pxyt|O8SkD(Y^37H`pv8>+6b`QujsW&5pO#My5Zc~406bE1odZ@CFoYK0`hPB_kHfU(wG0&wF!BCFQh>JgG^p@dHd10RtuAVi|-cVo`zk=!PCJ-c};oBN0<6K_*$*#z~ltElT8GwYF-tB3087Uze^RA1v%ZpeC6F_V1d89*-!k|C;r@X@E=xxh4nlZH*cm1z8<M33MDHj2aZ<Zg4>;PLpVK|9Z%#;-*`Xhdn^5r9grCkE^b&opg#eoCR1eS7>@Tb8O0Fe}os>1j7&zY}l0|wn)*j#4?86xj4HP?2R?QM67QZxPL=-CYMb9Y&qB$kr98~|65sSrrYzwUyem=cvJAv-cLbae9%b`jK!nsYU#5l#)iM>idSpU{0B#O`bdp;1;g3n{L5L&y_q?ttaVt~4vUDMrfVfG!Wn=)qz3DnNbqq(jD7w9~XaEewc`)nI}Z;*_Pv%dc}~y_D=M904e1ng$i=E~k&@*{)p#0UBcPsx}BgQR9Vf>zI{GaeL>m{{@c0oI?H)pnW)e#sO}U_1hTSVrO$vHRs_iztxJ!=YS&tTN|@{7V4yU+bB@cOz>8evMy&L{W|8C03rqDB>DSE-`JN}HU*D~-&3=&pbV5bJ=Ut7hQZFm@kAmIRn3vc5zuN^-nrl+Pww)j4}DML4Dd<OKy}sleaTNi@ny{RjMTrS4&x=NQf3=`@jGLtGalK<vD}LxVs7HSk9q%$&GX+9aMu!VgFhMJ6$4z05c5E8_^}E4<TKrJITRKFbo8c%b)2mIGNR*q%z(-K76J6a*P|<tlckJaSV5fZ`Mbjna^db(gr`uXx&(c_7*_tif*t4a%*;}~5>rPEI%rN(AdW*XvFti^sCyIJR;+nYLMRTbH|Y6fZyK#dzJ%^NM>!g&Qb!T>`grRHmI`*jr31Y5P#>lx4|1(fuk(19&FF90bhTH~L{E+5*Qg2L9AY;HAbICf4Ysq8;$2hy1t)^i%J(!Ig$a_{LdYc!y9}JT$_rUD%Ak@Q<R#1Krwst%T2TGBQDpR!^M@V^U+P2>xt~5oPNeisAdJs1`amfgPG3?KU;oUksuRqJr%&#f9*ywn%KKys3y*#0iLaUBna8DGo@>fI`W)TDm$!s*+o}y4zg2yCQ9Bzfv?y#$vahPLQOVgnPBi`8THGHyVHG&iRmy6=)LiEpdle1pH`t1o)b-SIsz)a3tpphL6x_@3MeLtJ)%3(*q&_bpoxk)X)~L{^Y9nPHs41)NdrF;!g}VG_97hr_02e_r;cYZ>za)DUWtmzeHj)tq!xak=wS^zROt}DyG8EecjGr;W_R?Y%{OX68$B_mF;ulALH8j-gS>m{(>GjPw(DV^~dqSSa*4teQ(XFBWbq@ZSV45`HhRUN#`2>Tg^~f|@A`{9oGF{{D7_*vU2DT2$&WstVK-6u4cTY1phC>ddIE7UKDeDHaO)w$Z1j&**IhPUcNIl+T7xO@wMb?*A?))HQ7Nqn<dwx6yDo}QsWhhjU*Wmm1m=pjFPDeHK|B@OThv`@HTh6%;z2xa7lY(^1c5$wR#Bq1nClwu>$DiWtt|u<BDHci;tWwQ)>u1P(Z*|RcYytzZiT=KgIFnlv)c<;Y|6(TQ3#mSg%1D?qLES!n_6kqf*xnn%^X3Xo+XjxT3TvRfT4QPMS2JUHY;zNPXj%Hwq_^%!FfN&8<t=6PNGmi(v*ZY2)7F?}t5Bjx5vD42vgBdT-++dvLREgqs=bpf)ZVc-$ey4eln!nSwt^Kyj|a4i0-gUEmgGG>H;&beUxIBXU!}unoqlxAXQ)52tY5O8iNtR0aQ!v2PJiHWh?%eYJG56X)RRuvlv?Beg~zFPL*#*=7lIz1Ibb$rWABaJ4aH*0rYS)%Wh3Yld3#{@@5+Y9zg+D9MYyHMg-5wwZD*p!#wf?155?hqFSmF<7|Jewj}~WsD@_v6_dAiQRPI)wDzIQDkxbpE3Rm4pN(2?g;Uher0psLt)~6Wj4gOKV1qO9tOW^H+;PnhW6bMt&7PI5eGI7Bb70aUkJW?Rq66GT|ZSG#-v|-Y9YbYJ;!|Rh53+mo9W)e+dXv|bL>||<oiz<9#y@N{Y*ZegaVh;L4i`RgZ*}&-r7mT7DG+-K1_}80mKAxYFAUYI*LvYnkr^vq;B2*8knnZl!ji(sedeR3H5%ro9VG-zDfuYB%@_L8y0M8%4;LV>2&QV0)cq_RvoGSeB6HGQCvc@$?P$WcnK7;RR`vwd(K}k30c9yUWnxa@3*Js2UD5$Nk8;WpM8n;Hg22{;Iqt_9&MgeTvx%sV!|6C@RB~G{wTciGtsVc;rOL}@JmH#Ehp0@C^=~j$TS;SnGlTMBtZ<YzgEHz}IU(Ky*_WwOn@MgzKjor2<a|OgnUI2T6zi}IJZRd>d78w#5tqD3JVUBe(TE;_(Y7S!y?$jorXTLWF(~Nd66J%K?;;%*YO?t<|hhvkS$iTox(r7^>yZUk9=Z3ZQ0+}dL4lhJ@W3ebXW+2+(KNn7z0)a!#)nAUg!%M@$>|NPPMNc=6ixoi`Dpz^~fpn>?w)Wt~h$jCI{>`m?&*Z?SJywjqKq_gZ+Boocwq34kJgaY&rMTFc78gQt$VxLVY&?AN?f};?tV*uXl9h;TN4cUMAlmSP6&hvuipdpg#WJoN>FYR`2tjC+isH3&yvjox(LrJb>xx>p);d|uuv07v$f9|*ZNbiE@8Pj<88yJxs7SvFq2eNR#(glztJx*_b5-h7G#)ouZ`ZXZO2~bbfBvZHfYdTR8*%&;*u*_lRMLe<hdd<jK1pT;^p99}aBJ!ZvVR}JIG`K~^bhmj1M7Er>%J=`*w9wcLS#8lM?nVa{#g;A{I1^E00tFg;M{Jf0P#bf*nghhV_<S!Iev{LBuM*7#TM&+$aqH${xD0k354SKGU^v}^m&!vL0wZ@6fNAyi<`|dW&<F{WpZzY9w{pwY<}MDK=IZ=VyVIm+j_!8(jA==9xv+R+tlj*TCuMexr?zK&auK+r>VZ#BH+L_kS(DT_=ro4OK1bcEzvBjGyBkD(N3{N`zO-4Jp6DxfP8#>VpLUn<S?%ZSlI$_MO@yHuoGHQq~nV=iPrZ)UQ~t2XZ7t}iv3xJXtI;Y>&?F4_i`|A1+ktii^V-b@QR|(2@8^QwOJgdi{p;woWk3Y&1QVK!+Z73!6<|`tK==1<SSK2EnW|R1NA~Y@Fowhvw>&IG>Ed>e%%m13s!3W4;kQY)4(t)AB=>(e*pLqLr}1))>gs(f-(;W{|@WxgIc;HI<$lC{CdX;Rm@$TP(udl4qxK{Dv-%RRamO`BWQCwiwsBMFYOT&cyaY@PNXkgQHJ7C0*l!=N<Uf%uX=vtS`msIy(l{ly1hx7&aU9)tw2L|leo9lfZ#)=L54)f7tZ~YrPxqxD-L9zc&kpOK6>NPG`O;=frS!nU|%%WoeC^gWQEN7l+fJ3D)!;PUavW@Zj5c%p#v*gX`Q+I;F-7*Qq0c>61D=oz$9c(xjMZr?-m8^#Spn%GP!U!jsK}YKX)KST@<6+6V;Z*!|9n<wubUE6S|9s<k11uWx#F|M}uzS!8}91ww0U6F$#JXFg>h<$f%US)C9GS9c4`VtVO5$adG5N;GZrilmU4Xho4{(X<Y*Zi^`s=;!Bts24-n<Y&G{HdIOToRrCn$aR2LcRY3@avqV##b}2<Pj_56^s)<c_7^eJ0^st3XoCL_Q)QJqX<!B)yD-xf?U>~^>bd13cw_pZwYg?FF5qLJ?^@irHL*e}4jA`|g<y(QR!e^dk&CS_hzfRl|=Ufff!$M5h8)D_tlO1?oIPT%`NiXnu%%>yARj5qa2@{xfp{^7JT)oQT4-<%>7t(rzF1I-wKcsOY9+GZnjGLg2JbSVFz0Dgf$3BAZ1rrPvUTqk@3Yz{GuC(vM*U0UI?e0Xs)x;o0YPWl7l#n_4gns~_mmu5c4UOKx=7hJoP@CpN`&U_TiO<^$j5%y*pXrZ7NI52%gFjfm)dsD&DIr^>uR{8Et@ykLmgI#KCZI|UaJ#l>W!tOKuRl%dojno>_0pbyRGF{*Z12#UuXHL@M~~EZAVJCMiAEHG<F<>!`AW6|pGZAa7L!Z^Mdi+l$N?KwnF096gp*b7P1#~l1vjGc+zQa6a0n$Rc8x0n<5EHDQB;D@5c7VJ4=kv)BpV|Xs6)8M5UQyZrXpvlC+>d;>hQVDXGAKWk1I!1CgZsM*v2TxFm3Bn@To~F1)%OgZ{X?Ltjul1p7X)}%@&)saSGYNuT3P^Ik^OGENV2vbXOr>+>rVI@EvE%(_&;QmV_`R=7WZhgG;+z&VVr$$#p~Uf*~42W<;`ey;+GkD!y`kU6wA%k;EPf!eN<RYA+mtD7klG`MN4){5G8;xQ41H3<MwZF~1nZJ9FQ?A?U{E>{81a`&19|(t~d6mgnd(A>Jwq3Dx=kRe66SqkYTQq?Lej@_2!W4u`Zs#e|CW(fY)k_#O=WJHKVs`DN9+cZb-KJNy2niqmW3PA3EzUxtjIV$NAhOZ8z;&p8R`jps`1r$+SIdYslzM1rY8xjLrR6sy>^AR|`cXJY-C0<}ZJr&nv`m>ih2-HIvNn`O9}{w9<$7px%L!OP2kk~$RQ9;GUY{BryP3%oB7C&RV7ehUzj$e~f|_so`LA@|j%V6@wYUa|JR*`QVsFydDooGf%>_129<f@9`RpFlpEC>UWWHyq^JF7W)Jz))rWqg|2P9=q;PF}!~wquq6O$Ab=XSJr0!5n*+R0I+A3ukzL4#k_hpm=L?<wI@-0k=hSN29bhriMzVo3D7{$3%5EO+CoJ#+?URwusC9mrBfF!l8&XNYM?6Le~QAV1Cxh<ON)Y98y+hp?sYzYuthchv?2qXLdsb@UqUCv9c)&7*JJW5e(ZC0AEHI>zrJWL0he+M&!L~F+V@R`B@(w&iXxJR0aRY$q9&D-nRlf&jh6|m8o4^y0o+An0y8DR<*9?Qti1+nyPkD_RlG<a_k2Jj_$-u@y|mPqE|%xn_cK)@E15GKzY|n#bV`jHdqGri`M^Ujp>os&z}CytM*32<XtJJ|5C8~c-e*Lk*~Oj7g(LAE8s^5J{|zn7{ZHy;f!$z8TB&V--B|5JpHzX8hd+cnE)-tP6O06Qi?EqW99qr?6dDokBLo543m;L%7>%V6q7aiQdvg!cpefBcJUh&QQfZCdH1M-7ep9u&jg0omG5S3s(f9ROQ~aOJ!dA4?5`y|Mor&F{9%Nmd=Tg&<6odZ~^Mx0gIj`Z%;84l&t=aht)&@0B^x^Gwr<HxlhPf-?K=aBo^`;^ekI0<!XHzp3QFydC?DP(IjN3+GS5k-7W|~y~47<1ebF%t}u`hHb77>L4$#xvQF*5_>CL=1}z3=En<y8<Um_#UMID)Z^%MO8N|KCcntc8mZ-F07;3<Lo^gQd<o5@8-f3`y5!vQBJ#YIDvuWDY0$L_&OmUr~tpPfLcy7pu>3c37kpavE?xZYtasDsqMrn0^(mXFYdljh10Ub87O6E19HwHM3WYzv^57%FU3c+g%U{*?t2q$F@oB%UB2IpogG1K)W{)yQO>C2vPKKUWRF@tO1rHU^K!(;Z$7uVlC<ltkj~Il)=pYT>G#3V+|mU@wqxKA!e6)wxneamGarkpaVDO6q?$K`9dH|6ns~=inC8$K;nYcSa@KdkPDT{pSa`cNE||Nb8s5Pk7Qsn{8)!GSwKUV>JPd_jv3T{-$ra8LW^UC4_qHKq<P+9`*&^%rq?P<uZ|h1&4o4a+`kzZ$LND6uw=vORS#g^nF9<;sbFM#>hGVT^n$wV|1pu`2U)cO37{h_!JwCJ9W`JUr?M$)6e_XO_mU*v^fu>OD8Gv>k|5~O`%j8{Tz72Zt+$Fl0t|Jq{f1PFH+n#Oj97Y6$~8D*KetO9A%&58{ly<5%WiZ?tfxe&TzY72B?v_SB?UYmV8a)v@8!ekVzp#v8-J@ND^OrcKf7z6dqm2mTzbb^8Z8pzNco@i>Q?H)*9lkk-;wq*C(Sx+4~;Z%{`ugzkYAPfkfj4^8v>d{-qAn^I{gkT@qtkT6nTr~5(#L@Eg>9t`?tCo=|_(*g8M+dQ$Z~%C_)0_z8<mD_L>}b%>bwd%HqC0U|=@YJNk5?cl7o(O7VC#p~sbucfXK;l;v7gq5LEtQ4a%!1N%%hH_(xAZ5!in>8^QwL?00$Ve5&8*&Rg2tyQs`K|qb0^N`*gG$x0KUO5z?`R97AnubRdXt>EJFcksc@MvT*9cn)Hw0D@!W-&Bf+a(<**$3qI-Wq0m7D>RMwRW<gUs=IO>4V;OG@Z(LML!f0L21ISn2n1AZRfNJ{gw26h}W>9`ZQt`j*sGDJQgkmWbvPDCs?v*2%x@9hMc}P{lD{>pO|3EIXjaWN!3Du<I}0Znq*wr-~YVn^&;#hRocSbjX3=6pWd#YXkZnvr0Qw1_tDY>A~7fOSnO=9d!`a<&d<{uKP&GDUmPc4^y!O?zzP;&p)p+b&U)W28&L_-b6QL8qt2{lQJ@l^Iq7&^6Z&yEASppMJQgz$jya)wF>;P9#hV2c20t)BO)`nuGP<2&@9}r0r82S;>7d&?@%Uc`M(@C<;lD}MtN($Kst8D)HcS>ETtIBGFMoib{fj$o%J|+FX{i+cz~r%Z2j&6Adj_fWjz;d(vc`hV%YVqO-StE0LCc!<a+UvwRL$h6)gCB8herl@Y`k@E83gtC%o6RQ219NGCAAQU<Cq6oAa;2y+MV<3fx|~FjfulmQn}ksTcMA*RecCtE%Bcd@6^47(bFi+a2g;H{%nqFh0v%mcI-+bY0RlyhuB|XV9lw^%2BAO<tw4*vq&->Sa1WA4F2a;8o5%@iox`K(+vsM;>X-+ASJguSS3*UzPfgB1g&2_DqbEFc#<Z7s?s_hjEF`k6se3&mn8w(zMu+;QX7WgnQu{0po?Cx)H(&i5MwHF{Ah|0;W^j^m!W7ev2$y8k6YFR(dH!JW7VRj-nrQ*fmwBsKeP?y#-HVE60d~js1*g<;O#MjgqQZq*0kwIJzqKac2BxcPb^k`IL<|z*@V{0y$KEa{<PlI?7-PQEgOV($Sw#a;vl&oMQfHkoZGJa-5l*{0aB(5@i;g!^<dPU?+~s-i_!M4J_I!^Q^N0hE(97aNSH*s?8*O_TDO^9Gl&v!*@L5~HKmGe947uITsY(;JfL+#N<TeX2_@$*{B`r0kdi-FJBUTNi{^<<7!Z_nsddwTRXxEJmNn+`B6IRf%ld?myWRN;wn)ITJ0s*DM={Q|@6X6a!}&tXO>G35sa;AaPbOI-#OF#Wm_jMn!C2pcvl&DfyP}IQyBW=Tj&0suJR_2(_<Fd`L<g(W_7afFD{(LuLk%1z@%4fiS17F4<3dIUDtmwxX%xUWUNJ~B%U6!2`MPUi(Y{&y>_C}UG^L;*v4`WA0Uvr49`iSnQ;y`~$fDmdh`NRG+ti(o?B9Ow+i9teBuLB31X5K6C8Q<mBnv$s6ipn7f<E~GV~G}AbQL0WK<o1^@;AHUalK75j`{kDrRu|1$~<r5C-6CMI|fT;cqHn3Ku2LE1W&M$rs_WfrIs#lK&b9v?^42<RtALj%u&Zot=##plZ-ZOmefYMJ(uM42tj)4{g1B9Yf;5!wxQ6`kM|`_dh%q+_-aXGpJU`jsfff+k?rrX(j&LQC7h_Vw4Heoh?F?=ouqmpATzDJm^##043nH38cU5_;y+L`V^1p%3BdB~XSgjpa2s+L86<SeEF$-HXs$Ax!*Lgt#>P5|41eehXbrYkgs=Gkl`I8J1YjBMUX%p8TzS%97#5!?LgeA9!lqFlBv|gh#2b_WJsFUr(A7h~8w=VU5^^LHe=@+@l8XY34-g3_hiXGX2^k}ljMU;NiEA1xX^M~c{T6ZlX-9ayzXedUjRi(HUPCV)o3$9IKAun0ODV8D7A7Emuw9sF5Hcp+SM-f)H#UUW+NAc1kunl~)eP-yA*2+b`6X?4DEJmMg5UU3Sh(o9W<aDKc2W3=R{p^!E>^bWuW}Tr$0WOaNjdGGB+Nm_7z~3OgS^PJKWqetgB!W~xfTOsBKJT_`zJ6`dq2jkq5C<J%CN(PSFcyBi?Ot?5qeL6br*`T2?wiiq{&3X02Nr33S7g)4500V!AY2c=HP{n;qbYye?fQ`xe2GnXEhipVvsn?6u_~7g3j<r5lwJKI(eEH$@g+XdCi`vuu%2Cd6Bl+B<9UsI~qPHI(u&tU{7(><*;#&&eDu(?8h7<TD_V&m{z&t1mQi_5Sdx{hikUiKBmV|wv|SiB$*eZ!}ySzSaMgoOix3G3Zf84!?%781@YHyMGdZ5d98tU*X90Fl+;$CTWtZIV<zi;8+}4I>;dcb>Z@x7WNb-hm%M%G$S#im5cmy@YMcm%wl@OYY-wpr9XVP;Kqh<BXa~oGw=_vQOAoY!02$$Od-RYz?vb2ozqOeeE{=Tc5XnG5$>fV)eH~(z6P2GPGnnN+GpMRDTwYrgDo-<}!;_T#iqpK)8cOLkT4#6w2B%<rR!C|qDoT4dSN?R-RFms)w<fQrJ`=`o9Fvi^1F@Ti-XP`h^A8|)P^X=nSdNx})~l?1dSd05gTyu^YZHXD4*1w$L<%W{EM%j;-9g8!=y+Cn1Kog`hH%Y8YK<hp$MmmTk;q1QQA!$?#tmOXP3iz7DPjXm1O&OYPHtxoNq=FDzMPJ2_&rD2!q_f9qk8y0eSB@H&mVwF3gU$1uIzUEd(!?D673u88(lzTwaQpxH3Hc6Mgnk_XeBneGY^T4n!1RB(fsSrePtX(_f2`8j17VBOJ9?N3v<&Zy;pFdtDtE*qJ4p|DTovR@nK$<SexhzChNHPi8bhi_bGYLUj4zXvsqOy|CDA*6wEv;h}yx2n`6SL&SE3rua<ELec-z*kWKw7Qa?iF4282m8+}#Zs(^f^6%AH>L*&Pp8Skt)RvSSHK1$XmSj1%nNzCg2by`fwwB`{jLuP~ViI#mEe2pv4u&?tmD2n2lSMj>Rd533Wsi(hnh*>_kW$SRh;d~MKb#Qq*!RVI5$oY8oP)xaQ*&rm(<1ny-d<ELBcbiT6p>#)2aS%{yU9r<7ii?ExK364?M79ST@1`Q+?BTRbgxaoy8DnzRM;U`;Ql@{=yaaIlML8f{z$Mexj1>oNb2Z>~l>4E=PtiH#_8{6C&YGM%yYD#{zu3{*-@GLwyK=VqNZ!n(0sNW)wcKnCOQ03MlHXH60SjN!VWWQ#@K6wbnv!N=ZbfK1G8u9FU_ydCa~hfx+O)Zjic)q4{KMA+IDIAAO}OQsAuFhx7Cs%)E@RP{d=~>ursxY0VQVB{O;TGuRmiK1?67!lvIuw>>CcTR^PN6Ti~H72#NXHgRxYLumslwQN?GKY$+bNPIE=_%l533aMx(fS0;0O08vzF#mEPQ{|9<E&Y0zBxrtOR@TP3~d3*GTq6R0N@PMUbYxgO*m+Dm+}k1Z9Z1I&O&lVEIN-y#D=M~~hiew9PA{!AJ8mO^;IH^Kq1p;E3UxrtSbxd`{eyWxExzxP<t2R->4UBcXbSahB6o-X(k!b@&Tfr1?8ZbT9GtkXJO6T9v>!_SV01_kku3NQ17{W4%VbG1fvMOr1lw~zu{vKelS_}{HV(6aA1HZcr0fwKW#-kT08<n0d^y^V7dsue#b1B@v>2Rs|5$DOzO|L_o9eM5E^3AJ3V+}0NIsiFvDC9elc^;-2?E1xrzaIdX}L}r=#9XXScr4{$z&H;ctkTOZm!Ahx_Eu}cq+YqxJOTL#Mp@Vz}Jk7-+40z->FAOa0oFHx1i|k7l*bk)al>)<5$_Lzp3nKqLm5u{=!iGW&%R`=SL0tfm14NFH?>P%&d^`#Px(VgE1XED`d68DXjJO@Y1xw)wxhG32XR;pc&WOk%A{!*r&~eO`-EsopTMmmAFQpLV(j0E;!lu3-G0OhqH$=I0=Gj5jtE4@V7>}!Ggd~F|!NPXkr;WzpyOQCHV9u@EmR_Ae<_v-eAc*E463H+$8!wi)HC*B(1du5j!;8XR`9UVrNv;GYm_Q<Qk5ukHB*aTOq>08W>-~n)E&IMG0OIo;mt)>@36MmHl(>iIP~8W+KjA9B-CbJi<-veNm*~=%U4%Ua5=@1a)Yq-%_D*;0N{kzz!?|CBZ~J)&wA<bg;Gt_2JX9E(vj4jD(+L6A%KW7>l(#0HYqx|OCoj*oogqj=!mI#1#f@l~)a({3D4#x?H+eDq7qlf_wRMgg==RNlmsZYt+JlK|BV|{^qy@s+yefIKW5hxw8w>8Nk}CNpgv%CD3W^RrA^;ZZ3b%yb7kkyRkT7!C@HZ6>XI{9DiU-Zpo@7+EaTyki2x6%J*;s%W3g%k{OVJ5@DcdjJY1&q@QQ&}nQDP~IL1SNmAP0Q@Uk9nzq=-sP`}LLI72|MM5RpZZMjqDFpupoHfQx68vL35Hr4XQ?iSymvuF}!hhipJANuD=%$IbVhhrgxK_k0of*40Z3(qXqi$kBMm|3{DK4J-n9kcrJ33cVe#B$H~)Z_qOu^h5vehv^yo)oQtIMp4J0jLCc8kF9iG-y_1U`K`gMo<SMk|E4DJfebSGDa#|{DA*qg<@dY7>19Q8KzE2h>u|6X<^a$Uan<-RAP`U)5g5cSF!zNPbU&goZs<5bd;@lx{M^cFRgJ|Jq8k#_EV@iLsK5jh=28#wbvBTW=I1Z;O4jYpZ28leaj#Kd0jdN<G^rFPp|j_INM}a2!I|Y8S>h>;@EN=%Gdb%W1VegX?w-l`6uJ}yL5^HUkkG{92N99nmVZjG8HvT=D~Eg>(NL`83Grj_SSO^qc7W>_byP2A)@(v&mm48Aj{QJ~giz||)|>ZXm)|g;tFK8wdxId5YO!-15mR-Bmwg3Vb%X|4X>y6*f~i^H#%4ukugB|R3SJj$`;fy#(grmm{A=~Do+)onPk}4#hQsAFL0TtG1eLfxkfOQK!!6J-{ZoShqJ*>k?CO0?nxWIoElR(rV2z1+arL^GlvH4zjI`aqdwD!$p9(v-2F^0?zxj+-S^`QBVWi?lF0DCN_S!zLI*iuGQYdd*0{8z%E}<6;@hjYeGa8T1(053ua8I6{wK5U=AsG^qzu}^}L2&2<<HCqd*RgJx-(bWc#o$OwXr%6<_AP=7*os&&$x40eKCDWO4HZJP9R#{U^7yAqDW!T3p5w*>OFLx3!1Kf#9R_>^>oQ0&#NbK&u!{%~PQeQrd3-%8{7uY_ui8Bmc<C_IFHjaF{!W`~Vj0U4$Qb=xsNYvp*Q1<H{%bNs()5Lrgj(|pKc|1n#_)kZO}gk(BjYpPWU-8*TMrPT$k*6P%o7aM3Ar>3-~-0#iw9P2&{{2_EkS%$k=356Ua;mN{_VkMFM3R}GXbOY-lwb<4ag1*v$q1((=8h~Xs|>3b^0KQZgtdfptD0BVxfz!YGa}vaSajWo7bWyITf&#Ub%1}>N#@9!5QC>e9%T=V_*d*TtM$N<>*J$q{r1fu<99GuruMfv$&$q?zSenUdrpw=0K}WEX7S-Q?+=ATg@{go0Fa`2hf>y^@;@2in0)qZz`eG?xJzH5)C^=OMTR~`$eD^4z9BK`7|2=EodnFK>9xNt)Ix@n`C6Y8E~1`>AbPcX(*z})kp<KEeCUkCve0J6N?yW_C#}lubx&KkJ=)i0_8Rgor#UmA3Q3htNjXwkYUV*s%W1g_4^1Vgk2K9>84OnwA2*gENa3w{)2s`iHYgB8z=<v#RAs~YvQW=)@;QlNQ)vykK>t?!;x*k4rcX%OvWk8EW~kbEv{Jsl+e9_Vb`2IX#886mZvZxya_;R`FS29!5#%Bc=VQ{!>Nct1mcoiKc>TGRjvUtwxiUBi^$gnlvig5<lq!sMD(NzT3WCOV72BqagT+Jzabl=DzHk5bP8zN1eN~5=q-f6y`cNTv3AOo0joe$ihOFi0EXKx;wd`?R6r>nl1Wixrn>7ai)T7-An@abmnauW=L5$X%0OfZe`i#E!j0-g$UXHXgMX|4GvB^KcB0($M?;}prE2rj6|T507oaiD7ZnZW7B)0d4oF*FXKsnh1Ek%VH<eeg6`?``1YI@kjKA?PaJUvT@b^lcg8%PV&^si7Z59jWu{SaWC>s{QG}v$FU;|KJsCZA<=W*e`$CJ_TaDN3x7kE)Z{oZ?ywnBE1jPPEIr8eJ{AqIHPcMabp6WENv^d43by|%8*AOWEWu0&kzwO{VJy~TsHccFi_HzZ5hUiONfNwpWPAQ*|Vx6@vcaX)#|Jm$o+x83+^uQ-TaWXrgt*HefYld$Bj99U7ack8WEOH`<Rd^<D&17=JA>+TJ+ECHR52?<GDJ&c}DtisS9t|c~d5{c89d{Qn&QlV>z0vL@O5@Zw2aDh}jGw&7me-y=fl=+Jw@+3@)K-l7uQBMyIlUus&QVK{~k!3vXIf^L1a}IYs9}Sh|>mx3S24WCO417gAU$Nd4TRUI$Hwfdj-{T`A^vwQju4Rhcp4w}PK#<FZC<#*Am`G(m^pVP@Lt3f0%A#Fj=2A!>KmQ!-m{VzN{)ASbOk+Z|x1k*H6IBcioPPCMA2XW%CJapNV<?wiA!5)CMf@BqWGt}^<-G}l;>jw{C6?$HD9fk>Z~^Y=p#ybE)B;0;)x}nU7yZrR);l(C<^+2vf}@wNL482H?|g6bczRkt3YRd>_L&z_;B?m+bn~CdA~~OWcBZW_wC#sK%~k3f&7Tbgc=n0?zUJB!=O6b<|G?b%lQoxXVBo%hJ<lMHWtZPzQUfvFeW|HD_;dHA=((Z?Z&OTYm0Y&~yQY|zO#wSjORtweZlhGj_uO4;e`S4+-f7S>40e<FC-gp8hyjdDaUfxy0au8L+BgG-alos9`(9OR_#_qygY;_#vhtt)v~db%q*#Ss(v)gg=@XUW7DBx@3&e&Sf_me5C4ADn33{nQecC6xVUBO$+e(zN!I|W<Wj>7{wDYdMpW=k1U0X)lC6$}8DLT85)f1=|l~<U=I)UApqz0yQuSX8cdAqh<nyy{c8|=GLrDl3zY~1M%^!%4R#(|lB1jY0S(nmrPi)CRap-47M7XNzq1M@=GTh`_?fO_`IZsB4>%%DyEa-YEE69Y;UVzDh-1duIvL|*s=F{fV2&>~bA<l|CAr`Z05Bw+e1A&$t$tF1A+hPaMkwG6M!7`5?^X5t|X6V-nz&8x!5@Qc<mn9cypTOKk>)C|6Gz$=&f9u6?9tP7qbn#DYgWV(>9uM^Ry#l?rbE7s__Kj9zM;)CHb_!U!(N3o|lhJf@zezTGh&Sk2_x5d~`33}5Km+qfgAf*gms1@Z<BM^t9`h<Kb4CU101^acUr(Bk2JxaSSXJ&eoUGOO&sPrx`69{cD3MVY<w^H?taxNhbn79U{Vn6^-3O>-6@#*{%RCTJ^|Mm~7!N;BZe5D!{l$Sz|4h9w=!B?Rp-#xMo=&VDA;4zj5TRm43%5(6=SI@-@6)%fn%TwDPcl)nMWumzwfIrQp8T|R&&x30XTaepMAYe4xHwzRW5%9EF!#RQ8pPMViPe#h^7dEpZ9xPr|MPhEtT5zo?lmOQNP_qCOnRzQY4jg$tL~?;X(F3h#n&TCp#uxfwR{!ts;Hi%m%xoKZpP8?ttDrR^(ON7j^#)a3MlP6$5i~(iNCb^RwFL9tqv26(mGOPU{M1J9>y(1g*gA+Lm46RXJ)>cjlk3h^?Vu#GG^O$*$cKOK+;^9sJNZ)Tx3bd$oyvgfq3Of$ul4ZS%csM<s~FZ9JA<ac!i|)ZvjD{`1P;g=aROPkf<lg4YeH{M(w*Sz5Bv}mp;&no=nS~r=E74CpP0^b+d9k@B4<npUdJRsxR-&rD_hKHuGG8sjZVVp{eZ#Z5<r7+EyS&8HV1*FT!8uWNmU;ImGL@f_)Ab}Wg#|s>yY&ekKn>RU=}but}X|Lr@tXq=sXOM-*E@k>ytV>@>wx^thB%Dd0UP^$eleXtS2X)WoPpEz%jbFQ{3ChZo0}gs8lmlj$AUESPRp=7UwX5;FrKB0Dc!L32l}W3CmuNegVwaA?=ejuN{%=qpZJ;k7Q8G&wa}67OT+H<Gk{PhhfdXA+BQymkD@egL|aMg|UZ@SyhOEd;3(K50AF}{f1gUe4xU~+6;8wwga%*f9m!`fN`Y7@q<d1?IulY+_QDl94Kv?Y~G<1LV#$Rs$TE8!5yBrx%4QnfZMreEfG?hp5@Uj!V(`;a+E10AR)F@sfmA%_86y#m$Qu(LEot~CXDdMJmlB9d&lb@4Q~gyg=rW&+i-kOagxkDmiT2^TqD<dKB%blU@`{KXGfc2GLYx6;^HU*XL1fYl<txBKn1>tdm@S_5r0Hx&$ssh;XRvX$1a^<U@GeKMnauLS#jAKc1aMVJm>!~2*%gXrD)SXyjXyQO74W<nnnFXyVCKl^I8kPn~NzfXr9+ejQ<Y>hOD5MC@Y!^ompcw5dA4jMj98VOz#Hko}enQJi~dbB24tptA$EiM24jARBTMA==wk-d$cI|VsdO?W0JAGwi@$~5wJKo$|L&c9L7+DPCWWUk6Xe;eN_>i&o<tNLy|^fMN4{eh!eKu-8=19IPAq3Q$x1hucBs-5vCKIcuc0_;ag5m{pc&-6R8cm{Y{OG3KoF8n@jZ>BThja>;E@8=2mS;yK~e-X#W|>&3s87aB<p0Xj0~*n*4Ol6(KZp5|>#9gHj~z>ku%|nF1a%54E$^)bFW4{>!CmGreN9fzTnBEkK6Ft*U#)W%&IH_(G6k&MP>#n_2nDN7fszMXp~5ZJw>4^cPc?KWCHHg~PJ*Fpx7KVk)^2xsDpMV7@#01Z~hN7(3~50d^s90zt^ZfZ5Dg+SW-BPj;na^7H446;6DzdT)c(ru&^ICzK|52p3lW9vPgoaS?|-#RyFg))__*L;N=y-|jApSCFrv09!_-#uIG#rBi8;g#%6me^~G%>dgV$BUnYJA_?J;5V@6WDAK^KonxL>QdaNuQ}@5jV<AUly?Pxt{!aZs*@ilE^PTph`6IP4S8J~P=$k6`^z5!4=ff%#KcGs52<fp7HQD%#>Tc9pwPgSRirq3P+>V4GWA}o=X6wPDtv*00_{;VlQ0|ffroI}8OkUO|ABlfXp1*1a4zFu~3~S#Rj^dIbaiZ{zIq`$+IIr=op--N4CgP=rKq-aO(A&>B{c3cq%l^>UR{ab<?hM`N2hSlN<$9;5u^mjG?A0OcSiei~Fdl{b`w*W<?boEZ$KqyKfY+3)btiMMD%}nJr4yiD2j0C;WE}6olLh7|!n!>$7vXD<s2oFf5ZOzmK>j8#GEU^}8Pdr>a-)Z_y{f4Xte$C-*%eg(3>h1xigMePJ)Qsv<%-VtGnkR@bS~UZ@>VLNAPmkkef>)l;~Fse5sElY0&MVVKi2p9=$i3@_q$RxD~a9LTbUFxNGv||z8EHI3T0~49h^^W!w25s)};(vqXhK`o}Xq9_wfV#6P0z$$Fjx|y!vXR`u6E@j<JD2iQBNshjC)(G=(HK>~<-lB0DsRC=sHLzYNT1BF^Bs!Pz!{+tBPg)A87`G<|VlGI+&{=UvsE$E|D1(^2^RIPE^78HOWXhfIAf7&b<i@6?w>YkCyMzEI1P#YQLf?$Gz3#33)OmK7bB(P+wo4N^buDU_TjTB%v*_JqcZ^c!gkJA^SIa_whUIzN6wKuvbzj}oO}xHoxzexv=Nzzz)jEJ3kL0&sqU478HteZh`Q#=I^M9lU(f`i0i%A4#BC%A$4xyq#CPGwm_q(X+hnRwQT~hOFQl>XXTMGdDo!<*2cF`3VMO;)1{KKM8dhuWh7<?^s5tgQU(gACK(igzwgG?w;Pd^A6ezIE_2Y6WVZ(0UQWVWml`9N%^q;PrRfElPm^snSyYOVwXqnsic}A5U1D8ZkhJw<=#1grTl=3)58R!Mnc@?EyBeWA%i)5pZGB(Tw0;%szAz^8VQ|wY%bR~as5)XZ`nN%mA{t=5srWO5R@@I0?oo<M2KI}hVXV88Jh0Wj|bKMlPZ&87r`b5=X(L*l+*HHl+*bBOrc3nDwU&L2oAI34H|5L{Sy@w)r!Pk4Af0P1)F4X?ENzltMk0r>+|@Bfl*aqx)j<aL=Y&SySdB3e$y5zQ%E4_jmXqYrY#>={2khz=9w%UiEV(GMn0EJv;ya_GL8{|L(p?tpSD$p@_?$+<?LlE!Q4o~h?h=ZD|mbhb`!EiXe=DQTnF+)5YhY`DF&uy?>$?`xhqEi%figTKU|#5XPG$;HzvB~Tf2hk#Bn+&8qz2=;SUOnZ~h6%gX?yi*#F#FgizVSEiInQAXzni6t+RO{div~cvbn5lT93;@U+2-59sxJA8J2bUMII#MdoEe5f?z|pd9|FCjy!%y4}&24zb%eC9@P?#5KSd;#jN1VY2?7MHfY6K8g+n6>+QZG~dLFMgW?f%TV-hk0heV-uV+f@`Sjeq<@nigsfu|$y?M}Gwk}N{j~~IvZ=nO^lA=MnSXHMTSm4k#)>?D_iZ^=mF!>qoQSl!JuM|gIDp{n83_TU3d}{vte&`BrmlBHj-{iPeW%O7#YXH(m*s~O^o%PBSBfDiT4Ex@Z?uY1CO+X+S>it~Soil1dJ6vLNl&CW;L4#n$aRv6%h`r5R#2I;<d|-Xkj#jp#pq`qiaaYg==$Xc*svL;D)>>1OSW)KDJ>6iI}4Zvf%)4|6L|o*O28ZFU=UG)cM;9!JoYzv4_}Y+yg7Shoxj^(;kmvdj3O>9x&=SNh5hS!fs(b>gh)gyb$ZdWnt48wI1~e49*}E2`)jZA;~*^<R1z)F&7u!Bu;xn5-;P&seRx(&3;GI@uwM&aM+PzAmxJOG&Pe!7p6qtf1>;&_m_h<%s2awwrhI%fRUpLGlC=MC|MRC?>Grz=+iBjFaoW}MKO&zP0;2Cvt8M0&IG`a#ELh9-cd4f*px#r;cv=%cH6<l0A<iv1)|}Tn5SGlD5XZv<N4?^oXHvq<k;%CQ7C`sabsq1Y4kd!|yhjHD_thTJ(+&4BYq4n->H?gp4DS3jne~7Qcuoi7VTuXI01U}gwG=r^w00X=y|=!Zx8@QVC%1f)pL<5|yetK(H+EXK`zQKA)z5i+DvQ54HK_N|m8zNlRc!sl=C8+ht}oBQK_F3QeN9>>r7s}_a>goZuZ;y*aZo)N((+6f=CaK$Or84WbgP=uXIf>%Q7#O{y9MZ4tzVGxh>+`wc(9-?XiWrbZMw*^4a4BW?Cz`jP6QA?{c55PQI_~Ir%;1rX+9nr+2;V@pQo{^S8JS&jie^F_zpMKQBj0?53RFA3C5`KM6ylLEr#5x1m*0|^nE6fdy2c-ck!|qS+@p}g6!5A8U?NMr3IFND(?CQjL69{G;0CtC8R#H*4kK=2$|K3ej9?Z_Uc~RYVs{aR^Kcr`Fpkjm=B4=^iUqpA8a*nhoM<iqDo^@axkQ+T}ZAl33b6Bu3K1@-v!d^3aV*!@gJ`zrf2i1Kvb(@APyISLKd8Y4o{`t)f1Emz83Gr15d0x_5{6>K^?Vfqi%czxpfT8KQT~Gs*-P4z`IsEXXy8Fl%p92$Jn|#>=5)ZtQTkxLlYy!7fc9l7SwHejIt4G)@vHsxKVe~uK6KMPm~!%UgO=-R<>F;s#%tBy6k;Il>74pF68x?{!tOw#gR8~-lF4(C@O|l$ezBS0cxs7R%B`XO3+yRPo;94Fkl~%)h7lvjUZ|<*}JlViZl=SnT*(8z+nAJkly4y@d{@nYlpz2V|Gacoq-+u$y6C1YsyD+hcw35XzmDnXnw_<(XMO@4Ag5>MeC)D%4FgR6tA=Lzu*cdL86zCW*d>0rjT6Dq9$IM`#2l|+vMmRYbWsa+`q^}qidCj*1QB@r5`URAM<^cXZ#$_&M*`{5O;?H;*`d^U(X|v2!hNI@{vGRBFNU12oga(j|4eY<F|9ZbJoT=87U+KyE?E6zw6_qi69vtdJ9T|;3oHc&z%G~U<!dn5EXndwX$CbO0m$rsNy8~3u$(FD+xO=2mDY+mdk_B9%Xs9k|z_RidCUdH|X9VLC=VF^QNy^dfi17UB)~IC)p>XS0YRs<+H>dOd(zeufSTtN+%4bGmKD}+6^EAkZpw1)}&LRsDD!1?D@(MEl|o-Z{`9$A!fTK*D%MSNAPQy<j2TyPlCc~=Zm9CK{GAe6PeS<FUyaXR73?)I5b}&(680QhrB}Ew#7co)YWOW*oG|1HmJ^_f}+?R7phh?E;LS$JM)(u*T^<e8BJkz<b+N%=LBnDCJ}kv+Ji&vtGHhwSD*eK5D;`B5WNCz6XwxPx)dyFNmj-h9`Ozw3+*oOKwmMq%7Ai-22F_CgvmYk7fQsa{E>05*Hx}$cv2z+E({)pC(Xh%Oo8zG5Gsd??|@3QI+`@44@1cJVHnyoFr)Dba)g9jTdyeYCMFH!j@TJMVVad*BMhBthAE`&R;%Cyu!VDtp$l4mU9-PBGZZCk8~7aHp~D<qkU&M>`~lGQK44~-bXW(q9=q&ibK9)ltTY-6*$^}1s}Vl@U&nC2;$XFBf<L2@bUmk)e`Iiy9U4~77_2BuIii9zqH*SiF2(65b5o_1`D;Fuk|Ty&XkYQpn5Yefw0al7@%(>IffvK&j^EsLGn1nIE*F?_=$k`xM|E+>3mD9KM0Uso%T})EfUqys){F^T++?Na4g<J;wH$e%*s#GN+wV!x)jiJiqLz2pI`=}Ov_rGXN@gOg;j;oG-=_yKZ4AG3nc#upVjpicaN>VD=tlKmxa5@ddrc>_-0v2FLJK4Fepc~w5Zy?}zJLO>CfCS);dz$hKt`9Hs)=h^?}IyFvIcC<5aMwc4~g5ItZd4tZKRL!4&Hu5fryP-?1)zJ@l&IhWu+b448x+00@Md(-IIdUdZgDgQ-s+@Lpqz>aIK*fHr|E{Ty+2OH}3KaI0&NKilp{75qrbyYQ<WX)br*Azd6lv3ws1!K<J0;fSK6s5j#Cjk3JXvE1r_vANY^kd~M1)5x+FwVda)j7?Vh-5xET&45;!En;#b3@qXt7pNvrC;XZ5h3_56ZztKh{10!d5dR{#E%^Y4nbJ8eMIKNGkegIIjOh6*QV3_UxJ3U`w{Gu63xfM=%t^}y84=>pm%dB&5RXlP7rABlgPl+FmSS*AvP0$EZ7t6D<&S>#I`4Db44H1a<b;JIMQ=fe`2m%ia@am<Lg73PbQ6L=yK;+U{8JjhzsU>h7M-++04Xc(qbb?X}s9@$5Si)?4c4344604orYbFC2dY16#N}^W?*kF7h)b$xbG+5*hy*c$DQhP=@Wr^d2uw3@AW}We|=&E6i;JMV8E?HYE&XW{9dP-x+hNYzj?UujlpIomNCHD!<H^b>tJV;Gw$37>g3~;^#P_}GkQU?7@q0)fPrEWAfVX9KD98M)auPx?%NxOn*x#mPhmS@e7OR@afet2B4bc%R+Va~WHN(G`}0;SQeR8G?ZD2rvU;aEJ!ShR980!Sksf(R-ofVlkIZyZygc?aQC7~v;=w!z~PI~!W?ydR^wfuT1-5(s1U8Bg0HlF3cx2~;gu<XqDI4~mvHe-(`pJ>!V#!o1cd1iXmG#RD)RSINS~<OuXwQ=s~C0Tpc{Xi6<bFGGR$6J(%;^7NbuM%SGUtn&YZ1QZRMV7*P#>F4dJaAdc5>YvtSdK0_=VTxfC-mGWduB6pqFKbieH$S7G@SW<5AY$z5w7oegU_{|Ej3L5&@ZWSdGw1HPH62iaEWWBX$v3;1Kb-VvY8-`#IaCZpJq^u_UF0q8cOgFraj5%BiP`_ic`y=6NH*R>S3LvCX#lGgV8Z|2dRH@h;ld?Z>yI7N<Pnox%rNZulBkUqHw0Be8KR=tmbpmS0!wn>-^*A9D-00$A1!y@ivrNb8I1yk!Emu<M6O*49=g{86gu!#>(Uu`V<m+}r&dO;R8@>sPm$`LMQQ?>x;9Mvw*JAHI#5|Ptl2hxXf2uk{TXy?dvz*~c>E`p0XO2|AJ2geTp7*(uK_GU2~qT#s>Swwtq(1EJto}<spJjNWBdIAvCh!eQvDQKLEh&bqQjq2YB)_%Z<IrTvu7zVFWYXyLA2rFeZo;nXM817u)h)n#yJFeGNSKo#i6qF$&)tI7zSA^d5QEeb6N@dw0eEDSRwv2S;ERyFrqp<3uzkF&ESN{6cOS69YTk{SQEo(k(U}6-t}v+ir0>j&tK4%xw4_aXytT)1tyW<k<OEln@$u9eL?72^1>+Zm8+G=(L)Y~S(E8w#I`m={NubI8GS}XT7{!1PMjj$Z63NM9WU~$b4P=_Nirp4{enu<rn4A|5(U>jZa!i8jf+yAW%?Fsm>3Cc)B|*{Mfl(>fz?&c_G(KPT=Hj}5LBxJpJ2d6U)oQ|-_9*n^U9PyQA3rrXL&uYWF33#kjuu$PT!VPmNWpAP1Qrwmys~c*0H$FvmscKlF;}ASGkLG+!nULL%ZSzV?gKmc_F@gNI@13nMps0k>mhV!wad~i%UU9g?2?(*+1KbIK;kBV$zN?;3zTzqIN~~*KGj9g{4aqz)&V4dBejlEzUw#L}PoTEL2V8L6B`GU~$%7<w<^AHcd6k)9cYNq3=Z!F}XfCsHBDw+@DgsKzE|i-RzSoAu&)0_$>dUPB<VljzkbSou)OH@|)vG{HGcq7$~?;u#7RmPAPj%sQIGwc?}buD3mzSx(C&R)|K4PbepU6p{*AFBoiEGK*D5|-8L?GqoUL~x0FRpVE@?;_qQgiJ}E^-FksJlJP6=F2u?)!I)meR0_$KvL;BByi1d*d!L*@EHe#@ef41AiH#3oyE$r}~h~}XnU3psgb`P~TCGYOTyEBtEl)JrDBd5HRYk1e}44DDp#G;WfB`{P$^pw(9<3tk^I*hY!xu#+tSqmqJ=aEuu?h#~KKb92s+ce2Q5JXY)l)=jXl^LboSH$I01D)}o!RC9S5>Qr}lq>L?W7|7wYdPI9|L$`ZE8!T@VS3kcrk~*c3jjgC?0&QSK5=773`k&MalKlFzRFD$qt}xsM|+H%PP7TT-GeqpfhZ=hz(@B1L@}2QC~!2i1PbR<qCnv+qPy>FoV0ngbz=|kpNc!r+5Ld!T~uX|Z<e@WdQ7H+h=il(EnO9%H@k_PAjSaTx7On%^o5b(*@28*Xesy`scYuW+tsV-p5S0C0}=S<FNNqDMPAFmU$dVcl$zl;k$kX^-TE0{%rES;Qm@S$rau-nuzP$BRoB?DnC&rHLu$UyS1S=q5wCGyU8QcrRBThwJnZJ9MxcrJGQCR7wS(p4{Nc%M`Mee=^iyaQpgWm1H@`!RE>pR|F)1gt;3`MQy)uIA{kEe|bgB^af?lANJYj?swrL?2xW-?+wxzH((Y&+ueq8x3K`y-z_KQ9h4eH~O^1h+*1Mj%=OTX6+C*Xst{RQRB&W~`S7~rD2+6G@9_x~dpJa{Jso!}Z)-;L64Kk+$pXD<>*{g6@Te;Ynj2MdJ6wYg~(3X9I0=(%{JCcVJR#dCv?c$>JVYMKY(>`3Sz77Ugc0v$jr#q|gvQWc)l@eGOY{{vhZIf;RBwasbAl7hGjYijA7i)|DJaDy_Uq6Qr*WfH=*ed6lO%xxgOjNUtU0h()3V>M#1uycJTh@@!98BYX<q!k^ZpTr`f#Tk0;0J%}G&twaZ+3R!7AX5=)mhM_Iciu_>vjTFgAjUR-sIjc#eB5(YzPe)q4hEH!52DLx3V{@K@@-5@Ep|I$c}05RRrB;Gv^FP<x9C^GS4<`_Wp&CO5;|Wx;ec9m=}nQfXhq-Lg7FIobO2~JID#ZB<Hmc6Q|Eu7rUb|jbw0!(Kp5+!V_rAq;8|u04+1^0<G)^us2$;6HE$Zx2CIGhZ`S-TqVP!?22SfNf>a2EcHh<$R+bqrI>3&71RXmB)CX%rgIKFg-``*Fbw_$V$)8@=b+Wrq^s<QPaZP8;z-ThN7({F@uzLpHO9TcJ%=7}u_K}W@4BF|_uo_BZ5NJHE)Fb3h8<*fl`P{%*!G?>*-tQZ@E~DlDI|jnV7*;Uht+kJs%=3{<LW?>a$R5Ka@=#O7a1I?W<yud>+`kgu2syv8*y!p9VD97?(uC|#GiQZ5R=_CY3Q!laoVq$Q^k|{;lDx^${*)?Y%w(Kpx8Wd9f3XV>qj_4lhi?#x#RB=beB})Kr|+}zJZc-yIp&P+nj=7;xF$m~r)>;>wm=BNED%3Eu`mMKfX9b63D%*_T3!};Y1HYL|05-By!XE@2Vn3rCZ@usUWMQqmO+E?`4Vc3Gm8NnYVg-1>ildNm0agdmezoKyqcdU0f+^vUy21gnT;<&Xj#o;Xirh+?Dp!r&1vu4`-q2g!_nD#NM<1H8oJgATdJ_e(!0yI^C2yA6FHWf(LrrSC^4I|;-r1}o|tuED6{mRn7X=%4;kE6dvJ+!#Q90kcp&g$Ba^z692ON@hPAXX&MiLnj1;dT5dDXC40~`Wxt_<r6PL6I(3R-4Wd2;RhM0L(_uno1+#uHCbE(E<1M1&+17LBoSlt;MxV(h_t&^nmIn0<qpNYxTV7i`~<At6I5&yA)^!H!BA0ESC<W5QY$fMby^LI6&QMZa0F%(wKq`^=`j9dX@<E-6pBQRNGF|y2}%CHr_8#B>yX3@r}w%g>GWu1*haCh&BCn0U=vA4*q`UYb`IC)=jPj<cqL3nTg*uyA|Rf4RdK{!{<Ok)^?XDEjM2dr#1BR>>OHURo03g!+qGRVoXI29@e>K^5{uQs#7-9;;hiseE`ABIcevFroIG@P!+#)Aou4FNwqYaQ%l&q3MneSc)$0sz)WlIA^Dc4ePq!=pWpYT8py*FSS(6SFr(w5Ix9QKd)rRP)%njXd?UGIeH|&B}0=z)>jk^apYOpBUGUDw=%9h1a?ut69CK7H%er3d#IdIk)faD$fh1izGEc46$DD5%2yoK6pts;Dc7@SYAcjE4?O<2v!jH!0bwhmV?w&F?j{b0V(0TK47fqj4H9_7h<iqhl3@dZ=z?MpJ>#3w)5p<Msg>3TxX<oM(+`t%f>)TxEwiKBTw7mt8Q*(w1Jtak`k3eF%6d%!brU0%v{K7>MIri18KIKgYH=Nm_dKU20(=TatKMn%s^H!DJcO1=OF>KS-`%K*Vrqs_#c$;dyK%LXu_>V$$v(^1l+~ad^glnYnQZ$$B<*&;N%?BVXc2NT#cq{4Pnk?rWUJCzM?bdqGT>H`nf$p#JiqcKt5+I(-`i0VlrCi;hU}Y3VLvx8A`H`enb3-TLJdao7GO!gvk8Om`91A1(lWw770EE<bR3iF|PYD$g5e^SE7_r?<LkdtGxdrp0%$H@5?Tm(Jhbw4GZuw0B~I|vmF`K40fW$m77WPe@n!QbG~+KR|rm={xmsdBN4ynU^*c!VDKd3G*b1y<;G1X+{xB{E!-?+kzfN}bwQH|Q0(c1Q#D@NTj$JU$oWc3K7W5T$?4(Km$)%o5P$|RbDseOcpieHU_iXufJAwJoDWyd)1PFGYiPM4-#XE8AkzPoM-A~sz=*Rk?&hh5GuRu)@TQqESne{|Wqmj!Ss!&*kq0rbD`?Pqb<wzWF{_*zkbCGW*dy%+#ExC1bW9Nx>hyCdtu#~m=y0fYvxYkp#_0<kNR`V-n4f!L<b}@6ZON{)Q%XTeY5b?xUU$I?THX6vKp;=P8G5Ip%pCrt6v{k7n%d)TV}7?DE`3S{p6QM;{SfewrJKd*(IMx$*k`&Wk)(S`4r1G@WXC-PB{$2evL&B|b44*A_?ed6ib3Nie27j#cKs|z406_56%ZntML(d@7?&<5x_E07Gal{-IT1P--+2;jS0Y;?-oV!*vaeiljT4=DXn|XfXE}rlE>kXbw2We2=g5b>EO8G&sSRV^+|_%LdrxHBpv_qzq~NZ*jU9o6`c)>5$+Se|XTqSi%^yl^$oI#t)BQ6Ex-qzWw(FU9(j_)x*q)0O|DwQ3tFDG4ui4fzIQ!7sUfgEZf`vmq7)_>$UF24KrjH3?i1{1eehLY9MDujnaW`B2K_<%Bn;*J>n6J)c;i~$k^8<&--tmO826#j*xEa>Q2oLG)B{8())N&j;4I&POCo9zHwFj2*DtK+|5h`yxt>9QJ>68Nn>qQ=ZYj317%NMG>(Etj5@i&YAsJvt%dqa3tglCClRp=0Cbu(cxZ0Kai10;vVLJxH_gMUV<ok}i@ZSpbZkhsaN4N1~7=+xDjA&Weu(->b9qfo#eBHU({AbSkkz0tuN@a#Kxd>`2+Jv}PT%6<~UV^Jp;K+_tl&}N9}y&K*F*CaJv6iq9qp;??(xZzVSUYj=Ndif~6qJUPl-G+<zJxM%3qL{s=V|mf!=_pX$%Rx<`d<y_*L<7`?K_8SYdARO%1t{rV`wBK4^7ZLqu5J5rS7ADjZ<+JtGVYJp3~AU{^&5d{53KjI7<H>-Cx=vqs{wO?l@bfvv!XL!6w-LUu^lHZ7XvP)bfK@(8`@lhW-bfctU7F9dCMNcZ%j_uED3t@c`Xe+Gy%xYw?0veT{{tTLw<zJ-g8@6O+ufU52}Yzb_~pMgMz-SMWm&w9%4HYUE}pPx6X+)qH|fDkHmR9Dr2Gri5)c?@P}-OIwai;=K!{eVS?ipba!TMaY5*FcO&+>M~Il$ex~Lx&Sv(n<ALTnMR*{r#@s4}8Cs5vH@XhmVgoSdch~gZtVAZNw#kz5dE4y9lnPhHgr88k<{XP|Ac=Axqu9;R8=@*G4Na`s1W;oM$noV36<6J|+6(eEzXA<nA&#Re@FOMG9YM$)q~reiPQZTc%^{7dcezQPhLOv1fB-|Ok7yn}+szd4i<6x6qP<Q;^7sxT1Xi^1`AiQRxPcnQdH2;lZ%G=R<ev2QO>E8(yN2uYOgyTz6#_X;MDVVYH%R21XT&1#)GSpLjVW%gHndL7qLJ7dm<J(?858*z<21D8XY7Vo(NW2aoKruo7%PX8^6SL8N#V#ly?*@947Z>jFI?8!9-n1vFVM!$>oG22Qj4*7_Xl9h1e-52!Cw2`bM(zl2R6*$?e}Wn4T7G7r1~O<ZA>kMP!|P$!NZM+wsnOTF|aNI)BqgF*BqyJDM%aD14=1ZB!=--M-;*T;t=yrwuMe4bqIgHkVeYA_cO@(Z!n+?3WStSxg?qzSd5%80v+10EAL+~*R?eL!kLKaYSy<)jX-U5PCTSlB(G%SZ@P7R=O`;QlM{LvQ=}rs<x=~e8YI_T1B<NK6#J4@CNiB>G!vYa{s#q-tQDvKWh6Dc{iuasQ=h}cR_mzkVQYtxT>)1(0R+~H>ynJqeEUyTMG~DYRV1hF_epri*CdDmC0)*!6E2?6bqx?qzaoS_$=Jp9zpPRTD(i-#pso-?ganJ!gmovKhV^6Hu80j0S`_3YmBfux89U%6BH;{I#DIcAWcX^Kb_zvU3#cYy8&ELgw_q9pm}{8t&PYqhTI(nr!-ZT4-0gSBt@$BKPq-rB#&L^?yG(PEU=;DmtrT`w3~go%9c5QEeuPU@pfxk?62_Xiq2E+F7ew$d3!nR`bpJp}jA+_CS_W!G_Rk(CbuaZqw$!ypqvZ@?*36jFmX(cwumF)Sc_=<MK(W72Vgf*Owh0zN1ciy2CkoLsCQuI#**`fY)k;>yT`vRpRXHLi1!8>6Dg{Ud1byluYa(x!rHwh)s+CNi$hJ)|St=_fm2d}P7Yu1$(lm4;gcZJiVE4I!T}o!}K2^hO<YxAOdOoV)3jS>GToG}9FR>Y<^8+n}9S|Y>S?f=1ht(Gk%}HHxO#*uS9+{{lS7BCwT(dY}uy-GNM{_wb#hvI0Z{uT;L2<zIh!c{t=Nviq$XWPZ4y<mVJ$#q0$^La|ROFsO1-K||x!qCrFv#N<GcK7S{Mb4PEL@eAC4yG;_{qe+Oj51(o=HYK(eU`Qx6jlbqg)31a;vVVzTbLv!H~t)ES9<Og~(er5vOZRG2dQJuRw;0{gncG?>-DnhGvJzxfEjKV%!!o{9`RfgqoC={7SKG5BtT{WoKL8Nn*u~U7+?qqq%>tX%v{@ki>@+DFQAxXb?{a4|qO<NKyL}1~C49iT?H=0NL7|E%F=RbBaJtkU@no!x^F;n7JamF)-Yq9%-d%Lpo5R;1qa2jbY;~3xwO5>mmi`JMX=X%*e;ls<A$hdEux=pgNk+HiLo_U6(UCl^|(qC(!keJgOMPFC4e!)X><~RZ6QCk3MW&PX*ky0f~StkjvzeBsdqwtbev)NemO`hpysA%9Tw2>u$HvtX+SnC?F33?J1<T#q1|K<;ynt3<~r}?dULz&1&cizZ=bt7p=hzR)N~?GIA4+0}Fn)x+0BCf*EMz1y3tupdPN!LqlZdY=XMjiS<z8s1aL7i}r5+y@>##hg~GRDLEoss`JUg=}0t7#$cU(DTJ@v62Ji(kaMQ&6R~rWlZX2Y&P-^5Tuzj1faI*6bFM2-57a`c3)j&o1I#*LP0$&pCJi<UtkIoDDRT7WOE!6uafM`ks4@Dp1Xw+^$^7)|cQqf4<SO5mmQnOFt`ly;7a;Z+JKX!|7Z|jpP(-wz%u?3N>`f+>=jy`3>{|M?-v48W39||(7*#>&Hg<V3NizXgeIN)GG`BeCU_U_o*zbuRF`Hcet)Hh=*mauAt50%FZ`qOA(gNMce1z>GTx94)retu0=VSPxgm7sB_pQWW7BoN1I>p!&*zP>G2qFc5V~nOLS5yTu0v84#!NU91fJZAv`NNjl1Ub$AC!NNkuk`Vm{Ty&Xbwb!zAh1a2+8kSee%<td(#5c2vXNp{2DW=cEs{t{b-1ttSeRdVt|HY%*u~&IG%X~&W+aP1+gdUr8G0n3t^L3v%_Y!lv#98Xe)ee}0{{A~esAKA_qKD5QYIK;pH`JiaFI94M8RmQa@E(N8~%yz;=g1l9W=Rl`>zuQCH-d@H_Y3Oqe;fb&R80g4yMrsnC6u&vUvCEuk}~O4stF=MlNOj)WD`&0r(-92Ug!59MbUqu{WUYb`O$rLD-A@Zj?N^)}qoopO7};!u1wQX1}+X)DU8q`JDLjnNVtyzCS2)p1&M_D-+{u7k3E^6W1l|-y_dQnqc0KJ)T}SDFmn;13%^T*}<V7d6vmjum9{i!|ZzmToHmSO71)W-C=PDkIQ4;vs5Irs%(Qy_97?3lPT6!Ca;pG3aF<&@gHgmJ^s2NAHaoIKb`+j=k}*625TuTclhbD2DChYc#91xlDwYlLtc|tbgjIyWY7*tDAT`w+WCqPb?bO;)<)3YFvlDO06W%ILOOCiV5k1j)WeeYW&^<WtpCJh)a0V@mH^!&EqdeE?pxXyUrxDV1)<$6yn!rR)tY04l%KSFW?QKh<AGldP@+k+o4jsMwN~Mycf~&x1|=$-rG5ySgz9BszJPU+CxcJ3UjMljvxpq(h7)fU(_w9pdNF0Y(~j!Ksk)<tv6H#}5T8BMbJJ;r^z)_~n`{o2f$3O!XDor0MUCb+nj!F%d1=Z0QV_PhyXNnS6165lk)KR;g*;Kw1W7xZK@N#YmnFQDpNP>I`>a^jt5~BJ>Gk|i%^<z`v9SbWaIb5SO|&GS=JtT<cgAq|^Zpc+z@)XSn2IgUM{BF<=Q@VuOBL~hxo2I09bDN58h-lVUR`VCN`CVpwEzqbnGxeoz(H0@Du`_A0I=HF<<=pyy;5uGRG2sS$1jNn$hBl9WJ|pJub>xeNq@n`T9sHooi0&^n3BnNz8{561mC6IVr{ber!*o%jHtuSG!WDz(7g;991aRr7tFMpq%4cLN$i1`UK(4go^}?aU^zS(^p-ksJ3I)Q)P&8lklOp7LU!&ZI!b!3asXj4%-@BSkSO0Wo~rJ}jD~?^ywNkmBshBlYU~6bfXp#Xr0DpAaJNo4i!Y{F(eX`oo=!vL6N}&`Ygw7eX1l#TJf^VyA#3EXNwkF%=H8kooRR5696gR*Cu+yQPzM}fG@yWIB*(81ElwM)TDss{$=Qnze|zeY{ZCji)k>G9OqrAUzxTHT0ARK{x;BeEB91EDB}<h}FM@J!g)_W$qqW!VQ={}?rSXqQy9mrb$~@tkFbsz!E;+II!fnA2+tXQ~;XDF~DwCHJ$`H=;zuG5X$EwHuM>4)>Ic}+E>6HegH!}iC6OajF8HsXwaG?OxOLzxymnsS)veg4XfkrCZT>YSPQZ8G-CA<u2?z8hQ%90}@nFxtk^5-guL>n^t+nC3y*g#3$5&nou?c!y2*;~t^B(WMll1cy?7e4Rby|tqyD`@6jo69L;91x-hsxpTPs7AnZ5$X82lHEs7#11gQ4cv^s<~Aouhhm@k{x&-_gi9`9azeYyl+xcFlmXEFMWqn(qdFigXb^;Fr%0|0YuhP51xX8TAJ8~jZ{1Cc(t_v`$4{XkK<nP@juIi=l!ze_fapSY<?b`7)C;-6Oe@l@!qlXNj8YPh@HKihFh^K?d?cJ=NX1x#EmXq4mNaj$9B$Kbp2saxYG1BfmFtc8_ec|Wk2orZ&UK)-&DeuC{Qe2Hguza`C!d_b2<<G3z>nOykoYj53YqMlf{ObKN}u+4-X;MDT{4!Mk3bqg2Km}0duXfjl}@{3g<HTtE|7BIiNODR6Hy86TiEYVrrTThz`O`AUHYH;JU7K=N~vB>Tn{>Nhj882cB~stS=bYJS^_lwACdA-M7WIss~Nvr0JHaTve{>`=8pcz`#JIH+8Fb<mdQ(=sKEte5Q72D79uI!V%+T_5(2V{9eDa^sM224mQ5nasi{OTtiL6@o7_NWnmiJQVFg(Be?*t5-JupPy)p=njOqVGS@1;pN!p_&c4Oad-{=&ToS*WG5Z#?L-i;@gX*e32Y)rLMp?jK>fB_eB+<)GGUV@SuAI^sX5lwi|DpUCWjphG{e{~lH(FyzcUtz{6hPsas2Dta~B_liWVsA6KZH(g1xfgur&_~9@Jj%@qZW8ePg8Zj$G|9fXWOEe`kd<UW6kDd6Xz1Rl)&LAx1#CFD=aoaiRlDs}Nq|e{IVlc(xL!(xDH4$0vz^Y5W&-PJ3}@v;yTNk2PL@VJGdwyOD3FGM!K8>+cnx{axO8E?1X5s5$UnbX99s+t^R3bc(Y5}hHJ(jS!i3R&kbykmpWnI+k|^F(hn@1&1?dZ~IzS?cI7OBvx8iKR;a$7VGN}bbu?YzAhE6Ux&Q#UFS>$$+DW1D+yBv54T7%lp)7D68G3Ck<9eHOLm~K~TZ)K?is_}c{(S<G~H8sLOU`%zC;*B(IV?y|y<LXW1J_0a}0<ijH8z#sa=vo(gjzKsJ7RODu&MtFmi|mc#rJJ*hVi=$Dn2EQ*jmHDl3O$NnJs(p<R$Nb4+5w?QPhg;&207}!yQcJxk!kIUgfS&}6-Q2saUa^#fZ^477&xdM+AZfuUmm`HjUPG$Zw632r^5J110XMb|9A!sVXzH+9soIGJ|v(>m7dmoHb0SYA~~}ki_2?O0Zbzeo?j}CNHMc-rI3~f2^E2%FFFLp5xi%JVlimzkE8TPS(!lb26JwV^A}H2mJv669)Bs`$J5uYXuK(3n1jfKlK3FMARG4cEHf5$0OH^)`&?m)^TjJD-&Rw@uDi7B8EDhV>cD$#_Ser40rdlfqJqd-{C0qq*|h0mAfpxuplAxNQB1}~pp*&jIc<H0HKy&&Lp8Cs`(!}7>AsF6zTzHfYQ{=NfW*sXm*d(JZx|$8v)rb`<MMLWc%)ac5Vb&L^1KdGJw>+8m@a=iu_Vv#_}Za}&Jb5BT*tKqodU!Uvxj)4l&w&F0%+^#hA528qtr>is$c2Cs4@ZFes*yJ%>1W{g{JKz2|)-2H21-0bV#_bWcUBNbR6F7f2b28LiN!)(DJvT<)?Bh7^MCa)AIlBnV(pZvmZ#R0~9eWEc%8jFow3m5G9j^uR<zTn{rCIgglwPpYkYK|DY)H#_6Zx$HQ7tRo<Ao2}6m$A<KUdm}GEljOPZ-Wz+r-;?qEL6vl)2YXpGV8OSLjSSlmr?$m`XJZ=m;7x}~4{xV$9;&ib`Z|3jtx2DtM>g1UrJ@Vu77{utAmB}bpz>Ek#JQeSlPX@cyG9&B~kmdO1w_G={*NJFOfx)B@Lex32Gq8F&$no0<ykMo@z=WM1sTLHQvJ8RU-NxT(c3Y~dg{OOqXk@o3(nPY7qV$c+J7o|)9B!4e{Je&T3c(-jB@c0CUE49ia2pg%8_w1c`E5ffOQ{r%X3js1LLAlYj7JLs+-LWnnMDS5mlFkE>(#gZz_!tOjyJBj*P0>FcuJ>i?RWYW^<{ZhV;*<LoJ|iJ3>;0*3X~sfMQAlgc)TBkCc>j{v$V(3l=Lj|uba*jzYpPSwJ9WC|IK8ea%Xw5LW?~UZ>ffduv;ViXO_Sih0-`aKlCnKWE9}^qe~Mau{S-cZ+UuPShh5KZEE@IZzHA)!wq9~v%M?eESlP(Rin6_BD$s3KLroO!{d{%d7zHmavak@9ZGLKWR6fyc*ViGBk2U=zYujy5OfYi9R$kwI4wr-PKMM0@QSbT#A?2l5VBKLx!%LKEienEmS0*x8(|MMFmyB+4I5((oksB)&VuCT!10k%$|Pk<vU_LS%jJIJu=vg}(8>bA0<Qu(r}^Pcnyq4*uOBjY<S`ffn3f}v;ZxbpcC-VuAEj6{3wS<+LLU#e0t+hW{OAu)H7!(7w1HmLoaV&lq^j8DF{|pq=OTf{a(q<G*|}7g%jGhsW+Oqlpn(7w7?Mv#1EnnS)6??Ud&9FOqyD;~Ba+$A98C|bGwD0NAeE$5#o{ri1*#&01N*2{m;gd`0W?9T3y8-<4WK=q3K(XgVom_z!A>d_Bour$##(jZ*xipg_i`aA1Zq;4%;~@}rwa#mpo}~wMe-VaiF6zAZ;OL)K55wuuq~rNhzSLJN8aC0!nSX&0v+20JOl=KfC9cdb8@l(j0woVA1)<fYX26n4A4M(%fJIKfCGFkD(@YF5oC~YtpE<VHe#BHXz&xJcz_Eq`$TPpDNH_*olBG*hyVmdt_a*OwU-Ly^i4EDM;wv^4UllRB7hKgK_Gw$0}PXi14~g7HFw>G)^V!eEdVMubS%W{if67;nLNtxRsbulB6$;v#7QcYC?TSY5h|Ey_!9_-iKDbh_HWcODc2>;AYlp2o`dm8e#hLB-(7nWgZ@1oOppM2C;dIkj{Rxv7`pDq+*)hUSwI>XJA&V&gxu@xqsMRm=6nGoBTC2&-?`iMi?Z>1XZf0R*$~3a0p;1f|L5J$wT}EA!`Wgx2VIlXBmC(6Z^D*NzT?O*%GX-Yhwj?(lO3mXuQlgdgR#3o$dX$}m;C(VJ9CTOmbNtc?b_da>5;oVZx`J;Y;O0M`8~wo{xQmL-Y~-WZC{k}{d0y9a@<(tTVUjfup6?=|JXiC_p;r^mohr;XXlU7y~r))QkM4m#RubsBwNKqv<y`M3<ev}jK#%f;4d{Q+b7wt3KE-i;D;^7w6tC7^s02Uj`{q+GSZ~lE;61^eQTN`I2?{v)pU?B>EefJVvBpDv06=rDeXpB2=4kl_Meo<COh#Uf@C2$n4lm+gDhh78bcnr#?Uo>=RCfauxUo{L5}<l%Kr9Vbg;?z@VjM%{=6ZC{m(HX!hduLUxeJzW&exMWn_=7LFn$kJ%7*MUTiO$Lw5hKWpgi~^C;b2gfICy=P03r5_)sbv26DqY;XNAO4qSr16`)eX7fWWY<9vV+^cL(AW%oKj59SXRA8N%fpsv6XU4`-97OCy1>%7uK}kbOiAe~}4~Ypv8H*$~{6RDb_YQ8H5_only5m9vlu<sI1!N;SZ1930p%5=ujlz}r=I?3c7p=lCE_MW4JLHcq*V}8Cu02PrE$r7Yk4j~I1ucbD)%0hi(g~Rx4b1MwNrZ!JLc&6zV8TxDAgkcbeRF@^+^p|6cLx$YCP*+b+FgpGsHHq6Ci!G3Y?ExN&hFG1QVY(<?AA=$5rKsZ%nwQ$$(_=ibN7O_bH^~PK$$Kjq3_nrP+WBXz}*();8^DNh%`Z+Z+xK9`CpTd?n1L^HIX!-i2F3Q-!#6L>dm!?4Xs>bKvB-+wQ6D2l+i!A^PC=j$i}iZ&up$YqSf2*b;~8_-qws^wg?m7S)wUqi9%2#5{Yyrc0U#BE|Ja6A+V9s=gzH9%lE`<ZlaoyfLdvK6==YqZem+0%m!j%VIgTWK(|g2{o1(JIC6uLW#)%qN?~@DqCS8C2}$OjB4v|&h4S(>m{lYb3PVt&Q@l0T?i`f746>8B%)7~UmY6WQX)bJNk~e7?MP^@Vzisl`wc5^Qf>MZxVmm;Qm9CC@M5_r$GFEL6b!@1rsUFi~MnssH7+I+Bn4`tOs89_5tV+|IqYn>^3bm-P$dJIms2a=(*oWki`6$Lq2NDMo4k%y}Rh6oY9eGGE9V!sN?MM@F)C5wb&MJjryP92TN1zY)9yH7gWeLs>v*JJI5z)Ug@iR&4o@Kc18FrqHXr;WdK{7i*nvrPZ-Ri|?rJc>HWjUMq_R>vIH9y)WeP=DiEKAhMU~TKw*xbqB>ehmKCEezELrLglSZP&5``UewuxM6y-91);lmboKKopp@u~quk%<TKfu_d<BN3R5D!^%FGgk#h$$9zq~G7byG1Bi&Zo{1ycn3>BYv-ASZ2bXb~NJKFmK%<Y*W?cB8wN$I!GR8gj7xE2#Ozx(qZXWmIg8GS<-7X|DFHpoFuN@vB{t?ynwKP0S^CKaJCbrl@ugcPo5$O<a3bwE$3n<ot4HP1cN1@AXP?QI>y6r-PLVZ;&hBQ<GszjGZt`6*i>*4}4Cnf`jcanT<)V1hyX)aA>>bh%kmL%zO7QYrXlKZIv`b!n9dS9}y=gp(#Et_A*o*#?P$Yr>#Z_PobjQCBFa~-bzDdm@Liv4VMv-$YUxnVOoR7KVYQeB$;KrRg#&BtMj?>%T%JE&~RCY3eDlz@2j7Xt&rh#@0_g5t3X(gZ{+NATyKqVJ<Kt6%z>6)Wc#md#xcERz^cXlwGHb6hIluRUYuU{ut%_2UX>(0v&$bl>_eO7EI~yC9y$U~Zjs91aHa+}^O`zv)>F2gbSO2^00#e&YObPK;+V4qfc_(%Z(@mK#03ldzZF?ConK8QQL_a$Dv1GbX{kxR8C}+(KW=6^iXsYe@Pqe>TtII7I(1&C+iZqP4n|85s3-3=6I`M8^q3e-LZO7cf+#(P*ZuYW<1pn*4k|%n)lnbaN&;E_6To^WsuzwH4$&3{wv8<d~f4`98!fNR@JMCXME0nsdo~X7bA=YIHNS6UW{dM%;Ob2O-fc@?RLqNBOEbpHiix;;oYzekfFgTma@M6yiw78xN`*)b4V(TIO|u(JHlTLk}T`P-s<`w`0j<`0sSERtMRzIHK3aLxwlZ0b&7|Dq)(Fq<t0O!Ocl6sM=~pu};5iU)-Cf#o+O>eC(!YdX|b&hAtI=1TYZ6FpkMU_r=3b*Ov#=zlvFk!psf^wvz#)76{Au?F9&*jK`%hR+qLA-OJ?)NfJ+O<wh8z+;7osd~;%xO3>J)oa$ttcBzm4Fo!^<G+i)VfL)l^yzIQd!-F$Nt5IDr@`!Z<l@WU>soM&MCoyRPfvoDLg7C}cpv0SsT{pb}!q`Gyz1yWRR@r1RR$X$?E8<$Jrn##Ys0J)afS41E+GM<T0fS{R48(Jj@jBY3b-6ey3`=0DNOd(tbdgwhAlA_^M^l4(F4!E|v~(!gU_E=%P)iglv`I3#9<*etFyVnykda^$Xyv0P@u3ViIhE!bCMKw`bfUcG{_xzR6bd7d=o~Elh<P}i3gdVtNawOK(#kTYq)}Cy4W*e5A_|TT=bD^P#YcQQGP>$uZRT~YXqt*qYy|~j*#wqh*oCt(Hz2^Kl}3oUjno;luieCaJg`W!f>b6@6ve?xmdhnDmCDPZl92jao4a=tFcD^?>=p;(s#-@p=pVV*z2_Pr3Y|tqmU<w4J&-`sr|+uehmh?lzUA^gmB;h)zm;2j4E42y2(!=ui-a;X20iQ8V_y#WkBwC?5;Nq%ud=-?-3@VL{n5Q|Sj*nOKwPvU2*|2t$7+0pqU(r5BrH5b+m5L)8W@ck!mM6fnS@>?h`ZE-*#4~6<XHSDIVO3f(QfE>S}Gk<jx0jcpp>6$KX`0wkj(De5qgXN@O6`{)8tS~`v}w+KPXAwwm2^x<FIR2)j7<by4|n=02LcX9vfPgk$-;D+MhE+-Axx9Sp#Wi{Gbsnr~16A+~PT>jWO=%y{-Kgu34xAd1|E*00000gFpZn93&eF#L;Ll7G`lIC?6C8$dbto#R<cOs4zrT6wF|Z1JWSi01yyhph*Dz3y=b>ZW3+q)@Cvmw%@Q8eJ!&==!yFJR1snGIJM=F*G=q(SSFQ%diWs}j|h)Ab7J|{In{#C+IC*Bcmc7B(+>$k)o_D6>*J7$!U$5nJ(35%N(WGYGL5QGkbtea#%vN$F$IV$FhSPLAs9elSNrfO(7G|5h8&JhAm9juA=*98miA0rMvXAbJ@X?f>EcD2uy&4xKez5pf!WRo1bFX@!eYdKGI&HM2x$TWZq+_6*4EFu)`G1lxa5?_)cMrVZxbpGvNKwK%A8D;yxnd^5Hk>-W!bV5pc>6&?}dKj_pg?3n!|gp;R4j^%bpD&UOR><QilM|OAKdLne)&+NOj)q#i;SRtb_5>q2q&9Zj0MF9gKADgMJ>koT>eDAPyZpYzuWdo4o*;ql|+Jz?#q%ZD9igVXL>_C=6fyR|g0R>Fn#(5M=5v^C9p8Om0^hEyE!PT8kc@W(YWS5b2)M5%Hvg(OBu8B+4FgAe<Z@=&liTcmn__K<rsSAmm>xQgZj>nBM!~?5$`c<DYAQ03@ix-=(?&=yr(28)Rc$99Io*X){D52`ZXXnH_f3keNp=yYC5!m#%y(QaPQV%|ZbF98ycZ>iru@TY+u8<un`D1UB37){?Oc1VUJ6Io!8=+&ovd4$Zbtic-MyP@p6bCc97^Vcw$=Cw02C2L9H8UP>LeihK-07{p2Vc<<?-ux9V*Wzj!mUan(|u{7D@mF@JAfi6)cTg-(Bw$qwVVN8$cjxKJZa`a0PcS{;AGc5F+!7D$rv`!3oILyIHiFCW_klsI;_oP~noxsNxzzpPq_N3LTj^Z8RHRKx|9at>f@;l6^ciJMma~*%yRgaaWvS%jZUfjnCo%dd0n)9C~+_1iv@Xg)Z;WY1Z1YjrUD)3HtsL=BzV=0a$sEh*sird4$F`wTwDD<A!Iq5%7Qe;C=XQ?2@YYy@)j}@W_>Zv@K2Xj)8rCR>AO4&XEn|>qoP!pRnoxFfh77DbRxaD?8-yN)WP9Ybe^SR)7H6r<Ckl~%9lb6~MrOFTSKpDaVjC9fM`R2m9aWCfA@(qmF9uqWY_=2wrAhX8$fL6`*&N<KtzY&~}E_VB?u1PV~a@b~&9fUUro7^~QvVu0m$kR;8Q5k{SSRi2Fc8;!M(D<KhTc!0KPlIm!qWdCW0;1(TGgs_kQu82m#o*Zvph8L$f@v4Wl+@k*?4t+@lR(VE>{!(XvpbR866P^xR-$ES{0s@<60C~MT_y4&gBM(^r{L-COfWDWWu+5qB?IXb|3X!!HJa{DZubz|)0cvX_|=3_WNc-oK9143-n9|aW{2bXDpqW&Cg~UOr`<!MV7+hiy4Fos0s$Qq{Mnr;)NJ>r3gtdS)c`N%J|ie6jT$?pPRLaD!L4_NysRil(HLWcrZ#dg|H9sMLF(OM4X#a)$sSQOg?3#<yMlURGe^DzV*wRuRqUhHTTs%wuq{`Rvshvs0qv;&D={D|Dy6i$LJf3R&KB=V>0B%=Ia+^0{OVeMJ+S@zp&&iW&i5D!l=PsiFw*ru3J~&GlV13i-eonX!2=gCAzb(hOufcJm@ZXFF5O3(T7oUn=LE1Lm`Jsg+|}h%IYM<Ev(ED9mfHJrG7zmJO5rF$RSy;2RfwLj3n#`?;O>Wk$~#xp^$a@!X!xzCs4<ob?sQ8*|2`O*hDYqVcCPmP8l-@u6`sGIgZfvufrlGlP7yct&RRjYsTs*nzz$gFh4bin<(9X%z>lzBg8;A+)v1shdk6P1L24lN59>*CPHr%;8+|>0#>P69m{zyANUd!>wxHgIp_dDbvsxCste+*)T_~+<<Fpp+)8g}OghlcM7)RwiZ1SO61@UGe>@j;(@2)LF7}pp>=f3h$+fDiQ*zSOp#=hto=_FB3v2d5BiZE@`fH-j&+K_X_%>+9cw6%SA9v;H@$<)+UZ@ocMCQ_=ELfMc*1v27c1uuv)AlTXsYe>(Wp7Ap71%iogTwa2hBnkllE(?^a*-L|gzFY`AMfx=y1fI}z$ET?&>wI!Jw7!+De$IIoLx&cxL`N2W%YI!NP+rlNNLmV5&_yYNoXdK8JhO#j%_E9Yq`w({jW6S%yg7sdK(Q@&{xkO>mp4G&Tzp$ZhcU9bBvh6GL&;{`d`-LSeI8QIFTroKw%H`@Obv*7yK~tdzLc0);9SRgvW89lSdKJ+7i3%}yK4FHT*QxI;LBIM;#G^;#eu8f_$%%0xjb$dc~f$eMfnZI3JB?BZJ<*t8|X3+aUn)E=TeE!xeRo)|A#5sg}{jX9H|U9>igFJ?D!UCC=+9a`me(cb+zIZ#UZjQr;ZR2O^q>?1ABNnPlysU?rL?PW;D}j!11d-(6M@Dqzgsl^ZKZ?3aA+WC~(%UJA|r^COEmw8jkVW1TmTnK8WW8R2x4951l1<0CP3RWM82Woxo(vBrOqsUP=+uwJK+F@e=Sn#`u4D8MU-lw=0%iN^6y%s9R_;p0*3+8w;!0+sYx=fj&JcMlg);p(yjzpsAk1zYKa3hg9TcfaIR{B%6$xsChOMZWB~FGOi??kB;jMxR~6(uw-3V!eowKSK)ZjZlrqlFVU1RbgO+)$xCBMm`$gdxAF1nwG^SANFUpN;pfjo=gd<^0&OeindACY#IhhLtfPpOoM{>!Iwh9&<dXgK-*E4{vZ@08PsAm`EV>0r0y~uq3LN^7B}zMmk+f567YAG-YMsSMHp50;J4MD?L;zi+z0q8Y#e|gXoeNqW-KIR1Suy%N_ZT=fgXD~VQ7XM2dgi~AS4`6b&k;>J`q2n8deke{?+gu7m@Crrny)aqEb-|v;md71@bN;UJP%}X?Ce>DBkZ+VdDhrX0!lA|cK3<AkzEY8fh|pvbY^76QyW($GsPhU7#j*1c~Rbw)Dy2^_;I+g4S|bDqUgC-N{qi%GoAw)pN!<W$I*ZZ7|B0spO^gz)=a5zoMqYq)`B+H7c*qMPwK@?qLvGvxWLUOnX2<rW+-QJA9x2hwMw}$au?5pd?B-{ppTWSpg=i+NnW!d$Lu}_lz?rtxsS-x?h#7M-}a5rW~J58ljD*$+5l^9Ybf7Gh3`up=>McTL$N-?ckM%GYt!-2WZ%f!%+=jNR)708+kj=Bd;0-4_3M_o52;4!!Em((9uzvk%zgBdXeb?P%G_sP?C-0En)?_Zg(E}^t}#&L!n;>F&`n3P8d{p`CnS1}L{(ghxzf}0ZB{a%pOqAoCO*zJ$daVNC~_1?{K&!T3N2MRY$6uStcy8lZUt2iqeY#)Ya+Obebh5y`F*~Kr`R&BX+Q;X7*%45Ub{|aMIlz&O)K(|6}4Ml#sy#9c6N-zL}?xD2;(hy)GYP>D%dk)obPU4a?^NQgq68qp#FP>Lc@<Bu~R_N`3B#VqI7xMv$JXKsS=$=v`3<N5XL8MtOUP{QsIRMa@pTYgsRIFm+=zJok$K(@dq--VZj0vfq+4Y<U0R$RREE}9)(7<qWNE4Iux_U)M|tpN5<A<DhdznIbRs$y{?=P5-MwX%D9Fx-Yi<wcX<?A{WHeaay{I@#HTa48>y<vS7van1U^V`Iw&8%ZP5(_3Ql%M7YYWmW@e!z<EC_@Mk~mI1GN7P5i3aSWfTS$l2Z9JON;?M)l-FJ@G~_ME3<z;i@8_@6-v{QM&?Te8}7>YZyCN>`Cu0X-))L{cc832c6<$Ccm?K#7FBB(!_^@w7N;$lQ6Qg{eawdBYdC|=#TeN?%kqG&V$Oenm*@ke$?PPImgd#Tc;<JyQbz<)aCRCV?F7p^gWx5UXmYDkh@XMSYtHx%_g%weB5p0$|JRm<IFUqS39fCMkm}ni)B&)X=iH9#8K)Y+u>c{-$z>Sv>@AvEn%J<Do5I25CpLJj3#552tO%x@&*P)m`Z1AjExpY0RF2x8OtfyEm7)B7opD#>k2!m0Ex^sCw!b#~Y4iX#2|>Z<qcnu~luglD*~8giyv*sq{o9>#ya;gC*}1Jfk$zNp@&-|L%Xca_aQv=5>SiXlCVu~Sd2Rs?>84>`-jkrHWkm<Iu)XwIsr#2KqmCXg*Z~dWG-9Bl+PJIRr(GYgbt`!C^2)_$Xq2ciw~2_;CcVDF(YTpml7a^%%bTMKFP17s!=2%Xn;?0Y+Xw3+C}ss-UAtoB!+4stb5iND_Y^kP`Z{o7S3ukXlR@hfU0EE`2FKLe1z!m}N-3)ms@JfargDd&j*L>V*O4v1S~_Z9&$+x2D$Q!-Rfa@i>0`PC9L!=x5!W(VfIW`Wuci+JtwHg;8Mh<Sd7f<_`f#E5ZmGkMh6Dg5`|V+YkG&=}XIi2P{+0vC!{w_F?Fs`@#I<B(2p3Kq_DbSZti&#Cz{3=4(#_ef>ZcWTQ$SUt4#9|WEP*g!S|mq6I{_HZ4_B+TGTOcw-iW01(=dQS$rQ7!2yt-T7KazAI;fbaPxp0lwvsTRa5Q(R6-A-^zngx*^Tdt^WUz6L{q(KQTs&Xhf|<#Ln|vfGY2BX`VW&~j$ZyQ5{O@%)eg=Tjk}>3vq9zcDxG#Va485x0bMy~L3vb$cCg{!)4MndrCmHa;pf3YX$1hpswyeS3Q@TaIg)6WZMR)ITd}i@oo94oE^Fudr_6Z|$PL{P~9uj=_BswYba|p)RCo7>3M~0_ZG$7N`g2JDlL=s;;%%nv)T{XnD^v~pVwB}0n?%+}XU9${5ufB&|0G5s+Co%pCYtj(7)UwQ56g(R2zZFF^;tc!gx}gEO46Rf5KKhgdSRaZv;}8L)M`H_ck|hPqH4XlUB#mxN{3TbYLC`Di>Zx>JBwk(PfeT9ksE7u<^6#}wlNy*8!|;X~Y%O!UK)mx%AQuX-UO5OBNI&!I%2o$iH88+|>D5AJ&hZZGilyL50OE3-Efay-<{Rr6PBO`Nxnlto53-Y8-0a~_FCg5p4EMPbr1H_XespQJddIp^rwPWepXkA%U)~4PDUnNa_g(Y<)-KZoKBZhxk`AQn!^bB<Vwp)6B&5vVhBR|WJf5q^>8(CM<Va-w39O!A55aK;gnp+0#v@E+e-~~nB5?vyJ`1c~CjQ^>qLsO|e1d@O0ZD#w1Q3B7Q+tI%5?t6MoaQ_Ks`L-)2^U<WN*M!5-SI==CIsR@H3!Bn(-B);EgY?=H;y#;7VhLSOQ;zgSw8)!ttn@#6ai2DyuQ5NjJdI)uAfHXT`E3^u4Aq)BOCrYVc)+4ou0}|Z5vEOpRdruY5L<K;WAhu5c>X3PbNikBMP{!iI{`d9V4kL5714|6S#Y~hnLFRsVQB?V&oWC&LA<*L(@;i)FOgy3{9Zz7FYzD5d9NCKw){pH8W8<d^Uvnt|D_shs&f>va0kkvPdiQI95nIW_adHva+D0GS9g&I=QIXdVIQlxCoEyR0bW9-_(wxLzlD~O=siqtKsEJJH3<5i}V}~5Z6|lPx$sQFs$5*gS-X|E}JaHexaS!-o9QDXW#813Z`?EE@p=)YZ`<qJJb*IT4#qF)trO}L@J4%b}`C?0k)2iFa6|jmsgZ!I!dGw(>e4;noGGEHQB{Ao(=RWE6jr}3rQF0f4S@;X?Y;kpQ$p2#z&T8A0Z;VN9(@?Kn!$185D8n;FDRAmsPvW9F>-82zqWhYVE!y<F{o?{?Vhsc`K#^^3ug{ChEV$1pW9J#9MdWVa$OZk8k9`ul^%m2M7G}AAFQxSxZdt@I~qq5o_v~oKW_E_}@p$B35k*lI(Ym{75lpUcRW**s1%j8@bA@B3Ts&*t`tu*eTkOAFPe@kV&)T)e2mDbnQ$y8e4(NZn*)~?}Crl!L4xPR{Tyh_2Jpb8-xDr00iM1n%NMPKRkZ<cBlmUrjgpU7>LJRyH_Bpj)F-)2K4zVxT0U)wTlB@Dg+f3d#8v$T;Su;2ibm&F`<TvL0Ox7^{oQ{+2V@H*N1!oXGM}f?fLzcCAyNZg)h|O3ZU0lrU9{@!lxY>iPSRI?lxQq-!tFLD*)BX)pYRz8^AC=MfU$?JxExslc~_2c?`3l#1c?(6RcZFPX+L-37s9KE=U_N!=+0ME-Wa;{|#`ITj^v#(=?2(hNF`}%jY=kR9EmsbjA?ORv5hPQCf?SQM4{z?akfzQ&iU;FzYz(rauQOUV`bUY0SXvO$<@ISbNw>ofzO!A88%u5V%Bf--z6L-z}R?F#K_vFB;aja%0e(2Lt32&#{GWb0ON5>p0mmW*Ja4knrh0><#R06Sp2Lcdd4M%dk2wad{)l&60^zqE8CV(#E+rKo(>)L#6((w^`+{9^t2;zn_d#c$4qx#PKTOOO@y`1gkQuoK!7VsBAhsx%cGe9Uc;4Jbp0#DPp4;${M*bdKNlrtr^Sh|5cr0B?3@WMBh&zmUr5*Gjd=Y^FK3{CXmRH_He?iZ+XOb8Sht`G;hFHgR5W>WgDmjXa4wVPB)hRgxv644}(dX&uqrB@0$V5_t$Fgt1O7+7tr+kpf~vifcmWsyJ?b;Hv_I|q-*q~QZ{wLThGjeZ*2`d_lApiq{r~ag!dk5Tk`MM?=7M{IE%%kB6_)TP-P%0ysu2Eavv~FFXdJ%<V+L}*ow<MXyAR+<Nh`@$Jyio%^XRwV*abTY9&0rBKO4$^t&@`cm=i+&uy1;E-zlnmIvt8on#UT(f_{zPVO}vSx3#BQXI86Aplh1P$q<PT6jlf;VY$)_a&OLh(m-PO7OWZoM#0>O!mSi@e<rtuD#8{oQ0HZ-iQ!IkRnywU?KZ~@(0@<dD8mih@zF#c{F|;ags4gGVS#X`Lj!B-58WA&}y%YPhfo!E5)4Xm3nRP52+zB2}3l@j{Bd%T8L%WM}Z4~n1MCa!@xrkc@NKuAQJ-^&xM0hb(ROD!gh@$)RRKh>&Af*svGUK6xszi#qwGnE^&fZP&gwL(wWEL7mEiyQ(PZd{MH%3Z{>-8U(pBl5Sc|$&pF@yd_Y)AO#c7{A`*>%jd12dfKVQ3X9%dIeVAreRzpuYdTjO3M^|PUB|ZJei-f%dvtPLpbFg$B#AZEeG1)aB4}66%@=CaIR}cC*%`QS$D|bf;J})1Mib~$)3d*rwJT+38ey$7FRsX=cmb9{!C)5)H=?^boEbbOcgr>tA=a$$*eZ1J4R~qZ3vGR9SfY%amZgm1qKL{v!@neBSCnGVI{}5$Wxq+Y)Bofu+B4x6z*hXSFT&fh(`sWu;%<j=!=%wa_cr*;Kk}ShTs|0YwYqIo?n4GQPq!eaeRG7icV7=<9oAjKOZ=g26vBaVW7#_9k$#~^AgHO^Z2_Hy==iKP^$z(}6Qd9%MQd}nZ>)A_A%b<k<I22Wx-;EsD1|Zi7vP2`wEJUajqkkVZP0XeWs5-V|wZ#z^M;E=_%tHyAGdI3a8h5M`yQ#JW4iHN;QVMX?@b-dMfMWSSXc4DOtTj`TD~bnLq=>xkdJQ}2{YEO8t_u2MlxO^*lBGdqX+O!{5YsK|T<#|<$)vF39fRiHKwddOyG=M;!w4rzoL^YM3bl;-1xYDxl;A0+Xy*2{2Rq3WS2+n9U0(eFGNNC{gCkG8S~EPOs4Mtug40q;di5%?h(!Hv!9}$o+hlx<cL`uzm2%&^H;kH?#?b>5FuqnrQ=3hb%D@7ezzW#}yNlNw7_BUV2vvgos&Mg}FT799_~X5g40x|8jizh;6g|$H`ZRfSbpU)yO0Ena*K&_!u<7x+a!`AnRffm*k6xh3!+_co`fu-JvE3J3aT0;GKklEr<d2#2B98;F^}aju_OGvQTlrKrBh<+AcqT#GKPC5_BrHTWI+KGuk`Fb(vFPJ3UAp9&`=zo<7onM5U>l@zNtyNLFFD}uGy=bUa~hdm+MM$gNMy|mfV8tGzPZG-{*W9x%UckQprHTw|Ia0zGb5RL>h)x!2R0kUNDGo%+=hE|<Kwmz^Cm_;YNKNOITzpem?Rv!OB?Vm6QfC>X}|#d@pRvnL-LZTI=j-iHgqv$Asn1ut<UOc^(5b~70K4Z8N-f<m>jvwVpJ;hscQeCk!$zL(YvwRg3r~Ou@LiLFpt(F_8#`>WTfn<9EQE2+Qx!kEb-LwB371wEWU{p5bA+1BfslIoAG$Rer(#Hs=f$#p_3IFtP~&=qlOgu$su7-K<M~zGh54a$H<qncln91#9X4GEI78R9An_Svm9Zx2<!)}#}2>Ro$|jVMhQ%z;ZNz$cWdB%3#Jxaimr?y9kr0UVuQF%zZ&Ix{-$Ym(4)BaqbopCr<$;t<*dDMNe~6TyRs@5%J!z%&4}kwAG5$~%sw-^T-67|=lSv(prS~8NT)f8s2zuC=tEcn3h4nmBdIk%cufp#d$$D<W)7FbhdLG?a9HB^PC8+wc}350G362q53l}irdWdbr{Y#ad5w@8wCOrBlTg70f2HZhhJ0LV^w1<u{wuH|Mi@<jpmge1buIGrOAIr^hMijF!Y3SbgH@D}GrMgMgu|`=MR(dfHfw|&K$PW+8l5$rMw2PLPjL!W0>bHu@Te39yL?B(m;o+cLvPQwTg_jKjRS;&z8Oaly}mVgq_;q(u6waDBtq-lOQ9&OFo~C2soBu@dQZh9K372OPWxO`NF7^OJ)$D8p@p2f+HDY+{!$x42NY;e(n|?@m1GajF|qeFCi@{MT#|HmK&#=02l-*|9{RriHAjuO>x>6nZt+m4pVT{I<v!3ALBNhlxJYp=jcI(s-3^=e@J*0PaCe0|eU;ltAaNXo6&l#)c2zC`l;+0#z~N$NBt?x^YQz&gHVNK>z^<9t7mK_sKY;E|1LQxoit*8y%DE$<zwpW`1qCT&bI|fTO;<Rex|I8zNUJUCDX4I3Dj(#I5%H1vs(~n_Fd|}Lm5kX}l1RI;mnIWr)Em|%qJ9z#NB5GiCKoaA@crhNeA|>>wag#c8HMM?Rk!!rj7#c=lI0uB;>}C+kv;Cnp4}I`Zh*nIhpFxSk3i5-KPGv<JT7`Cf-=}$J~v<o!gdS$800cRy@#FMTWgp&Mac-~Pd^CHdu&)~*;B;2yfA}j({8$F^8V|vLG>(d3WLMwyF42h_;>X}Ejgefjh>#b)o@L}jkVXFqTmv4AF`_JItv;90V%9!=Vd}G%(^CrLM`Pr4p}eM0V~W*6FNXv)QV5S#JLUNJo`ZcLoKtt-mlh(1zJayk#LQ}OkiP`Y%GYok{dPgi7XHUW?=IMs!igwUU_^RMJ${I=ccZbH4vctwmd$(!SMRviV(u)Gy^tob5{AOq-t>&18^m!WKmxu6A6367-2K}`P(OLyRRK#jF4K4M*ZoNqd%-b<dYF-0q?zbwbb>%4sY{lm7T}=1I#lv-v1c<#$#s7cGJjKWbxq)F`%!U%P`QZsEAV5zGWmp88oI9EyOB_!%8(>$=}_Ji)L0+mrZrtBLE{JfS~;v@{n3-$5sUDnPLx9T@Rbi($MO#L&FLY9Ftx>?D|S~f4Ed<x0<ChUG-j7iDDu6RTPH|jXRAVHUkPn@=Ez_hJ^alBhD;0>1~C*$Y2GN^F*J9&a;zKm~WOFXnLSZEPvT;w;<zG|K(CCyP=H>E<miIsoO%p)Bi8YR-LMMm-wAJwZM@J#&)KnYL4vl&gfS&9+<5t0OW}dYJbsEr2olp0_`{7a5Y}kYs7y@h@+4D1rsp|`XZ?5ro72sekU=NI0Eb?seXYFZeVKh12vEXOVu2QSaKv@Ib^ROj=ZEHnZq+%3Pwsv_SGB3xWj<YSi*26e56k7uv!mXkDys(k-O-UpMY=Ycu*DxAjoV*nm9m7V3d(!VdrcR4nJi7WY4owu7pGiJvxcuKy6TPLLed9v6Nt=56~-opluo|0R=Y_R2S0}z>vG`mJKq42-tu`j52?3^i-=iFk_hIWK4^SL;c>t|BED`g@t7-!B~IY-D1J>o6YPCo}{bP+fFR-Mmo_wp4@PD>7^j)b|n}r^bJ{sN)9(wvxUOlcNB}D3GAt!x(?>)U<YMMhOfE+yD{}*5H7WKb%m=~D8$F_KueoJ0LqA|6dYB)jzXr;TG(!8Ht9QRx~fL49YlfVH@p+g$v{p`+RkeVZ{j44I6W$>CUXn3*5n~TC~fZt1^9Rmw;%6z#N2dfMkLvbl1+=!&^;SkqPj9w3i0QIwMtkUb&OTnIluv(xu0j1T6QA>&GG|8_t+s1BRvUO+sRSFkFKG%3%P8UjGpjsC9#U`OwFuL$c$Vt0XAW#NjwQR=QmPTiy@sIoYBa_78oJGK}_{{Pt_j72WJN#(`wH-YeB<u!D!17=i*r`o`my#gTcfT<QH3;&HL&b7SZ~qa|Xt@jH?wN_3)v_w}TI#OK=vJEh6s4Vm+_22-D3ULl8oMMOWk)*wR-_G=4%fM^r*VYg6!e2L2e5M_TYuRqO~3J%d3qg)erjwKVWy_J#&1p9o{{uGf|Qr5S2Gd3^|$#!K6k9SDSZgG1vks}W$=kz+unT=`Bt5s0dN4z+mL{AlA)aQ8!Zf!s0uTn@O%WFpa2^1Zt6fl6vb={g><Cs9!8+TBb_Vt*#qmx4|fAqy2?7h%lwv4Jb%v>|uE<v~ob4NV>Cb<{{Zl-s7zP7A2wbbz331{+^Cm|aN0z@uft<2y+J;ynFu&6)Uz^FZq(aXhLt+KzFo_-(eaDO<fhcu~Tx;2T!bMj0xxE;D!ouExUsLVbDl@M@mf{sIqdH?t}`9cwFD8PJ-)nJ6$kCCKy1I{0(lz(<!!=F}w?B6BHAKCAlbccWNN3D5G)frOro<y=**^EF-Hik<;=>)?knE-AsU#5W=Em@kbl2{+;gesj23%(ESPVKm?#K$O9_n=#4Y>9QL|#;tX}uzQhBAW^%HLR4TdfU>%fPow28U}fyq@R84=F9O5hF!$4<90`2TBqb_(RWV8OU7|zq*IT-aI5r-zjjXyXlQ@7DXls7+<@;b62Uhv$Ck)Iy`qI~Vl`~$^M9}m;N?qq&4$_<+#Q$DQRBeV?%I+JFztGN?g3|ofG%U9E)MiJtA7Gs51x3LQBFlX@Cka=*oLxLig(fx(cibiG-7+|K5ed(*;=s)iRi1#}p3a8|n<erze#~RyH1pv^?#+eF<n|Nhx>MIS`A=rxjx)@^00Zm&Vnwf(qs+1w&0VWANAowBGSv3hC;JTfQ)AVnu#HSA_fmG@`kBfRc^zc$`pwck%9p6LESq}ehywO^L-7Mu*OR8kC46@jS|X6iotfF3)(kbalXIT46T>~m*^x9kkY;M0g)bCYqw61$7^9FPl3la<aq){zja<zsGuEuBY7v2vxq|R?GrENsK`({D+K#bSEl+W-?n%rHb3Li}hb*CDq|;ddj-`io((akwa;&5sxZ-`tV=3a~kU!-#PtUo6uW<&TavrKSXXd2{RrE}>jA`}@CVIjZw_x+AQo$O->m<mY9Jzmq{^cRCC^AQt$0j-yfpg7PASw0mVJ~iHT3z+v)a;D}S1=%W*r^m8fnm%<a2o7r*QY55h%(9C{C?<~W9FRkHn^-25-cylz&rKl^wzDMHVTp7!Qhi&;(*vnd3wTJl7<4RoL>4@P=NTNR?I-DslhFg@hQ3TEg}PigD{D}RR`gHG0Z?zY2)(`Oc{e_`=FNj1_N`02+s@%MvoYe=KI*Uzb$Nj(WBSjCa4z&%yL#m8m~KQEs==kOOT_L#stP<vT%tF&{#1dE<)F^<&r4YkvvvVU`r6gzqRzL+6SKsZqfBeh*0uL%UJP|sFTOLs~5(}BOIpb>ycIGo7nzJHu_Kk!#&P(Wlr)y)rlNwSfy<`R=tmq`kZS<(&DbmQ|i=>orfe~#jMyorgu;Wjdlywr@1I43~>tl2~|XjZJMCB=8CM+5{P4C9sbUupZ?&pO4iHqHumImYF|46#RHZ#H4HQ1sWV$tf1Spa3jte<BmO7E$rQCz2%W#a){R`10aj5;_@kYDyq6J%NO^=6Ce`)kem}Y@5bvpIf#aQGT5OSr+??<Cb6bEWUj95_?Co_^gV8kiW?j&$6<u^(e(gAEmWo8?_KCT17#Ifo)GMx}|M*0Z!s+&Psxr>Sl>uIejuHgtIx(=|W)UWd(!RKb<!Vy_fM}NVk(`hJ#0K`1?N{;~_Tef!%C$qgCk*St3c@jYoMOgCSH7$0AQuk@lREiV3t-fR-r8tIs26J`B89gj-O_O)WSJoqHe(HS*SbSyw+9J!b8;YD5=|$GTY@qR>#FBJaKwd(Jh(+!Wye5lT&&12JjE!QzUyB%1WBmKvK{GIqfqU}MBMka2{`>N*I`;DN_=!Tz;9={?w=L|s^L^#&|3vcw)w$J^(69Ona>GP2W=AftVu>pJjJ8%|Ij)_zBmZ2*2Jue4a5`Yh=FDkxp4Pcw+tE$EpCD64)HZtQ^r{(i1H3z$?giM^y~ukRX{hU32|ynxN)H%7KhuFXJ{mVbRCZQ222qvyb+|N*8ynEfPM}UCKy!QXsu1D0Q}7NWZ9S1?vFjQS#i#+U6{6_ee5~#JT8IAwmo&P7-i?@vflY*<%ycw`=%@@O-F0+GM|1BX?elaKL_=3iN2O`U?!F3B`(w?cAgdE9L#*3%*0+(<hJJ5L;(l$n%oKWm^upVs1i%h+aPNf7nii3Cj>gI1%!)H&4P*2AwAH5U%V34jW6FNVppg@h*!q_sVn1y{7SDEn-h}dh&5-I5|^nPM%SJJnLJtbRCgyI@+HH%2|O5WWq?d+1mXyGMTnRZ9p|5<Zd7{KONrzhTc4#aMv)8~V=R2kw6t?Su{FuDC#c5x8ea>yB^=nm+ami>4rH&*<Yul)6#ajg=POmE4S9i-v!#v!uN%SSoK3X-61Zd{w1EChC=&LiQtB?`6csh?Zk$=qFNBXq9x$rF!i(rvC!%LRy0ZPZa<&sTi6y4YmQ#!5v04ajYA%ionR@}10%pX0H>zrWd&L~_3Zb0seNtw&U;8hpLVQ&RH88E|NZ$}`<0I8f!8f=#_MrmFic}-v1jaF8c?pa+S=&C(sQ?x$Pw~404zt;S{Y@;&IzEHJ@<EZ=l;kGdDc3kulyj8IB<DE`2xd*99L;-5Fj!8iZX}e#Eb;<SDttD6;-zVzmHL#m=P0qt%I~fEL5Vh#{J@B|QRpVaPun7D&|R?eMFftb=Ty)^UvHs{xqI`lbVXmp;+6F#Um2<bl9H`-<AM{n*I+@@VqO|_hYSK$jDpcnQ4dI6sHy%^f|mTkga5ez?lf%9y>Y#A(S+#a-{l!L=Fc`7ZGqEl5`dvGEGYoBMw6px8kh4XwO!P~%R~;*(YSQkD84^4?3E#`p8k|1z9}fu;oZ>q2MutZ>;;&abzcO;Hy99KTnMmqgYdy?{!l!9LV?!YI|jB@t@!iQ)$Q++&0K&s1Ud)^@xMdrngDHwWbF1^KLjHAHn>(Ir6A@<-*r=Im-)MOApoo0_y_-VK$vK>XF&s&&g-x?jHki!0#KCj;M5fJBxdZqfm0vM#sTJgUQ`+1V>06Bo6?0eo!}voHcBY;#&Yi9swntya?xlh_%Qp%W~N2r2RAd$E{YcBwk>{^m;!XzntWn7PX7C!skN1ARn@^$=dkm%B>)>B`Ob9s?eG8SU51vXN=2=G^r)-<YC^{mp#p6cby&zGlVt`=H!)v3NNcxh-hrC{+T{EiM5t`6i!VAk;!F^Hp#W0DG9SnCO8drO92YDnQ{TC2B(6iA!pg50l;Df6sh5K<oLOf;t-jFjqORfAbWQ$Sy@`p^ykjd06EpmacbnUu=7CryK@1Qj>Zv7IBQOvS+sPzBJZ;cCT#$znQPa>2Pf=)=49Js4;>A3$oCado0eYy4EMWp)!wuw=Wx?jhWpBn68hcuN>OD)9KN~ALt_ixxKqArcVW(?*jfwvG<s-LL#d>_2aHKA2n#}wsO9aIj1+^J}tPfHe_FAh#$l14_i&(pQ=d#Gx$jw1WBR2}pE-|FZg^@5c(zED9d(l9dVl&Q8>&=-kaU^=(aA}LaLn3%>;`~%6wt%=*nNFfXU+S3QOMUAa^p{(boM@y)RQo*^v)zF^Uo2nvpd91x=-E8R@i2w!^8i~3cLxBys2T1>;BGP(sl5Op+*#KZ7Kq8^+!EPs#Wy~cT2d99X~6Izb85^<6ru*i*aDH&5Idr?HkMC&fOkx?cu;=FG<#9JZJSTb0#7J?%6mg@eV)-ToFBN91daNUjSiD+Pa$HxEiHf}UO(OZV0vT%)6J|-bQj6MHK=C=#%<BX2z1q~0qs51n0yPVPHzW80a}vt!E12Jr-2U&df1Ymvj1GH0365T0SfuttFQ=D7G;1n?=E<s--YfumkfN5wet`wFH`c^26raUu+fv>i!7p#9|ZG#aJr0os3*$($nEWUjNkOus>k`#nM=OT;z!!1ok5~>yNXxxZ$gzXr7hreRm<wN!5uo0D-oE7fP7P&DRTOz6ij^&8IzF1WZ(<!IUcOLO#K1?>R;unec#xkZ$LBLfDlODmHX_B@-?-=cKj`=G$Pcvm=i4IR2`vx2cbQdar+P08@(3vbe+0WCII#`L8Qt^;&@y_+(0C=eZNfzcEIk<XLEg@V9+xlfenwVc_#Gi6poXZ=SvyFwhVDCScUSRnZzCJNlW_noK1Lv$r~a*4Rcs4ai)uq^lU@lT1YGJK9U3=b;ps_XJ-q31yuAu_<h`?cZ<&UBWZbGDSmQV_FoU!&9vJXA-dmlI4|SgW8W}>FPNlZrZtkpE<AZvM0y6qYSOelB-pTvm>ivO&o-MloqpQs<0*3gDx8>3xz^;2!pugSB!GH!r)FT%a^#OIX|iaCQDtT>af#6~N38jVkQu|pR9vu94pK$5@}pnk7>B^=+?7u6#X=djA#Os^g;xAgV>-k2?krYc8T;THF|kqT-5`YP?|DFHSYcxl0dz2F9fjH{I>Vk=s>VB<jJ*mw{@G1AQ`WsUqR})*QNbH`=Djsi8daB9%O5qw;<-rw1RamFU$}PoU-GF2?supN-A2M-6bXN`$GM_cIQ}13bkE`eJ>UwB2G0D$*s%w~0e7imX60G~$j=zH2eVIDzO_V2sgWpA!aT_1z}w`pRG6Gvgnvv?It%Q{>LvgtbMyTFtfE{udqTv1t2HeWZATcC80_qB4W<i9md<xjW3J15ju%s3rU@S72VfY@umAr01F}<77O0bx`A;fTGw%OMu_cPy0DFCxbH(Gfs%eNxjz#BoLGkhvf+-7qKfQIVahd6jvQ=W*R@m_HJ9f-%(c<#_00)AI8KVjn?LfQRcDPqOy(7HA^|xKHGb*hCzJc#Od-;F0Q)nqfsGJ_zmKCs6&$|~#JN#YqJgN%-lmADp{QvzZ8Vm-UVl*QQX3i=R1k>HKq`2SjM@TFW2;OgX0K)m)Jyf@2585&9CfixrD?JCBQh~AnSZD4W%c&(srmQWdH^UHr*Xh=!=R~1H)sZS{jfzqr8ll)Mn9g1v%KT7KEyw6|=Rkp-n99YC7<vpWO6_{-yxc@M99x(+&Rg((y&7O8SlkwQvfZHERp;$YFCoECOuQD;XouGy%_I@upfE_6L^&VbQ7fW@VRLG8ndY5F1+#<zaH=&0m~{LWR%$f9vF?w+vjW&?-Z-q@EYToTTZHG2;3d?78sbJC&gI0wKAX7f68>Tbf`MCq-cGd>r(00!$GV^xti%`;B|XmS8jtqC`B3XR@TSC%ni!d5(6ay^bv0r4l7Nqj(xJ|Gw1Ty+_x}e$+>t!h?KY#Hs-(aMJl3&<!By>^4W<a4_iaf}t!~xC#(vQ&8aGyhIdR6>^=$cDbzDED+awzm9=c`?K~g<8>cstBtZktCI|s?>7!*oGrZ>ozW1=ubZ6@PXvxD&qObQ2`bw6`G?Z8ctLgc^D3BE`hgi8AHx1oxr3Q|Y6Aw8lfNN1=@5&DviVMN~1@fBxuTHiu@*rJ_FBF?vJk$lZYv@<YE^1gb7(}UEX+y$C-y=TDtB$0Zi#SApK3nJc97vx<L*mB=7Xdjwm)?#INY8@2K66=X{l0v=CO@)t_7$F58Hf-c;$d|~{+e}jJlJzt}ic$mZs$pK}qdeg9xQAr&N_IkestMo#v8;TkZ3>PW<pB6l&-ajk62`M8QQ=la{AEF|a65G^JRvebBr}y;sAI4bz!t+k@USY_D&oY&6cky(xtCYiQr*YIk~D0R+>e~z#~wzbM-;lCu-<4PK*!K*S*97Ee5EIH2XurotP`~t%KrvKBsd{N0;pr^(tOckfB|J2R+@*2Q*5OM@)a|72>}0X6~Vk>3Fx{r4`wrjWC-WX(i&u#aeG8r5z-StxP7;~_k<HXQ1r;TUk2zoW6A)vm7p14F|0ucZ7QNE#xY*`(HBRv<Vr2Jx+8O+28y5*trc@_^2v^={=+u4U|d15-Z9iq;g)X*QOxH|2$rPXDwHOHWn(N4&&g~-T<sb=_GpK_C9HNL44LVAdjCPCmwK{zfRf;&wTL$1Nc!dVV`XxR;$dhD0}O8n0AYeRW*!j07Lhr|Vm8fQ_zwb$7+@SeakyBC`T<o_!Y21f{|q7)24om~Eaf9=y%Q=i@m~fCVjy0YV2E!iYtEl&d$xqmQYJyg$-cD%g{VZz`XXXlp1`8Ykgn_nA7;pXuRox_DcLWu-DvZtdow2zT3;20*ewqS=)M5z6kBc;0y*~^>=!P4&Vnpjp?8KRlrP6yJqVj;ni?6K=$OR@jde-Fv>XM8#EdK!&<}AM4P2s!#<dI~w9znJMj^EmL<?SMnC0~s<xlyozKAw#!7uJ*{+1@u&duYXzV~4NDBa*NjombNMeRb#9`z_>!G;Q`8^oVZ&yD8daLqm%ixN(0K?V%x$Wp3ZA?#`Py*f7#b1KoZ`=`iY(%8z!muQx!qikwJcXxq)OtyTqD0)$GllYNH^flA58NkD_j0fawoZsFMZA5)Tj}<xO0E&@w2BNOEvT<o*m(OTx$FMpE<XPu0%qJ$fJ)6%c|7HE~SfXZ3=gPCJc^=FTFGFR?rQC0HKX4`bp8?)~uj=Y&iAj95MHuO0um89(uM0wwNz1#Hnf{3_G@gPFvd-ufw09qAf0C>C_c!+`Hj*+Q?Z+R!2PK%LrswoJNNu#&BBRY6U7I`wNY+UIh5;!thFK>q$d28s6HrMA2NDGK#=h{VT#rTvj3V`s%u1vW1@L&-p5R@gHe|JeE&sUofc3rBsRdN$^#n)JM5cnrBmVX)?(eLQ#BO)#Z#?a5`|H2<g;1F95k37hb(M-=3P1$PT?2yyk-`Tt(JW&;u`LfDTcZd5glQPN8&6~C&z%qKwbngr5aklTVxolPG}`70aJn+phdGFK+On3IRz+Nz9<dbCKv07E4%^g9%wQUKG&`8Y{Grj;Uo`pHoVw1^AT|0y>n=(L_=IUWQbLxfJaq5Dq`^wigsK2?Ny6jJ>bCdlPsCg;?UNEzrd^I^6YG)M2h3ACADGfdCleEWmy&{mE7ip{e_kHUa-+Xy*=Favb3#%3mjB|9O!^oXK47o(CnV9M+E+ma@sffyIE7wX%H_H#(7BsF9yQSU+GKU|XfgQc;W#N9vO?~6|Cq3Fjd1dYq_Mh(4Xm&|yv|%}ahVudRp$JLhoR9%W+am3c-2`j=D;Q^xGaVpvCQK{t5$N@f0M7{HR44KI7BPjytoY%CCw&0H#rI&tF|-HYA=WcU9ZX(`S>8u^l<ani-ffx?XrB$%ifm!*_<3K4O&snjx&{=g*l8j83Z?sbR9>0N1E?j3*Sj@0z77fP-R%I<9)~tmj7gPq42}UuR{d4o5CU>Qc55zUI*#($~>>Rw8%1toF(QM&-s7Uzi%Ed#U1Tty^|IS;{kv}U*?wr;Er4t2g1((@$T(-UWhx;@XqD1gL`96hG(|x2R!P)1E=VQT!_D4`h(@tt2-+e=#(a0IF?ln`^g+834v^i320q1%=%D&5Y|^uIYECc)}>?<f=~CzxWpqz{kLQ}#PmNO6NRZK<IsLTP;Jy=4cU+ZPY$HE1X6Cc*iYUVfX!ha@kYKAq+5Q6(BEV`7O~bp-+zg9%<Zs{)OhO^k5N0rq3e*>xGdF_Suvi#%JZg^S7Z6kK(GUUM=K#(LM?Z=WwiV^9c;J|B!7e@$3rY1Z%u+zfVgcq8Wq^MHYc%$yP&vS+&=!sph#1NT#KPPXpP`!!j4t6FjLQ2k$TQ&fPx%tLLLx9aMh((hX}|zfezA_O#T>i5;xS-xWBhi2;}q$B?QS|R?vWf@>>X(#MfS+z5kz^G^F4t=%~gc?fg55BYMubSSV$;1^Z+H_y%K{0xV{G1ZZV|2F|AJ!j)4t%M+sV3WD#9wR8wR?!(Kpkr)QxcOaE6!^bcNOlDc6g!Q9FwZ{ODz<cmACY6bq&#R($$*;`AB`<=5?Wv!KJB5q*45!G98_j4!<5PW9)NxD^KT5UKHqu(YiMpOBIHSnE4m#$tb7%v*S8me^tOvXygt}}`cTV|%LI;#6=od6%$+9M~Bu!G`MLn>bnUx-+wis*<xn#ytvey(9q=*4&F{F$1g=IG5<a{Ah^y3@V??wGBTH*9l-&&|$wK0w`4NZEYQ&6~gZEi_1L|7gSoV$F1r+%Dgsue&Yy|Rep4_ib2eqdT)x)&P|#`s{k1v}uuN%1TUa<Zrc%zNAav|9x=N#~>f@Sim!K!TErR%1Upxc4l-1H#8Y8P2NAaWt79?DWB<cmS1NRI$uM9v%sk!Gq%{^LVL(E?eZ9+5vccW%jd5O069u-@<CL$+v748aVOGf@B4!WQkfeP72A0tIF(1fLStI+)HNRm&t!5h?ZkFNbFM}yrqm29!q7VQ%Uc^<h2Qh4H^Yoos@2H3B-YPP;2KvQN$G-iDoSp%9k1|(6`^PE_&Uo5)j3|Bbd=qZ_7ZkDAe(OXT`@ZzLJd~mh!(UKESJ0C9sgQ-JR=omK}+SLlr6zR*;zTOoKaw&c)q5z=yz4*ObUE$~$!$@;)aHXZ+f5$SG1Y;zKes=^YLq5FhB;W-DZBK>??O|8;Jh;C_SwTJ6)hga%sB<>3XG{5A6sU1o)yLo3!eYw)Pm_h2Mauu0SNglg+w&_I$M^^=P^fA-AXb0{BKJHg!O$jW9C2!PEhMNB1FflB+ANCw>{lm+1&i81))GjaeJNaJrISA$u7jR~JHguTrMsu0T>W1$;IxqVx%%8n2QT4W_C!$6{W--B4G8a?)ny2!u~|BG;O9Lx})O(qvH5I$8~$3xzRVsY)+Ih=vmig?Qi^%mDbV3UtQnzOwYaOl`quyZyc{^#3FG0j!}MLdbun?M;YNKz;3T00MNuPbrlw{!t&6iZ-OzY-PX>lEoKUX{UYKVnPJ`m|*lHy^~%A(vk5b51{l5F5QY1o;uVJcz!%;vTvRRFSTT*sBAOPr<?Id>HAIxz@h;m<UaEnw%2aB`F@<>1anIYygzQNVYAu6ycS(C^1=V9)V@lI;%`Fz%+6$<10B$OSJ#kMPgLcz{q6c;QRt>Moc{6MBl#U;}Y8WKvZ}Y_*6b&185r6Fx<y7w<W@qrLNRFP7tL}(_r8{=?iV*sE<l97?C|By2gK_4%UUB3&T{lY6Wdp-0XJ{10F=`#T_d$odp+>SA!B~!s)NgPH-+S$#WN-+4@siUUYUXOXo<9W-cIJ=(PqaKZ}<B-CfKQ!%w5`vcD&;MRG;>e$}14xA589N>?RN`M}{ohqB8sos6=I4n)l?5I`pqok>Y@1H^1<MM?1fX5k1XhE;$<V3ob5xwM4&=m&J~9?qS()evFYvGC<h>CcE)WHo&i^l%CZqu)2Y-mkhW4UV?ZRG%RBUtiLBU&WsWASC2TrJ&`tAyiw>9~i1oH7A7r6n`Fh7|WA!*Rx_manh4oXM}gPYd<X67NM9P{VUnfw1>2Ip>N?Eh5}*1a3e{)xw|_Y2;Fd4kF7w_tPK-c4%Z8&vg8>%2$@AdB#<GH9DdYg&3~HOMEF>Ci@G3!xh;Z7NP^ZQp^)3$+2t2h=#bD5Ef~T^=1*fWlpZOU6wz;k+n5Zt&K&jEO_YvJ6gNG3Y07)jSN|PtwN9<T8HV!7><bi*KcHd-s25hwwYG5d2Yzb&;7x4FYK>eHK_27y=p^&}hL2v?<39C{ff`w+#{=5qbOcr>73r|PYpi_i6-F7GLV|E}Uju+fYmmrP9!O-++S-l^D&>v;0piRzio)X$aj$u~-k;ObtZofRBTgU&FrsL-)cx%5ai9<-PvR|>GDf7NQs0V<V_F+i7gk@r8RTNVc2_S<`+76aExQPDHR#mI<=}IzB?R121pD%zLJeN~vgzo^3Ey20v9VU*$ja!s_YSR6-}5E>Fj)`^%JD!}3o{B79M&fCDa*>Dq7gw@nW6GC16QQwf5_nn`J+Usv|9Lzz{(+=*Fy0cx8X5XrQ8e$MJn|0(Sz`~Yh4D`X*W&TnH>EP%8+G-1&u76HIlpfMX&?L)3Asum3SvYNHF7r5!toGlr5>>!BEt1?k#WDIV(rZ4NafofL@I*<9R~*=`luWNH>9E5lcCEWUN}m=*RQ8i}Y$w3M<g-wi#CPYbNN~{!o?D94Efv-#_ly|1y2TS$Pkf)<N_8=nFytD=^BtD3)rtu=qmNt)L*{#%M|Fi(1oXF<h_-*5{ckPkqWG{PfWV)Fnb2`2F-XEu{;5S8E$5_BtRIvwV#m2$vsl19Jrx%;-AQ`<-efXMd>kcMV9v|Gs{-;T8VbB@AvxsjdVg<qg1^Jw|bEyOvY!hvqRG>VTt0Cf|WTRCRb7ESeQD%Kh$~lklH8w$AfRT5d<8mYrl(@w5ZWN5u_sej*anCxT*nyG)`bvYrAh5Ga-$;e(j6eY9cm{eD8UxrqzDK`v??_Zt@_1G0YBb*yONzek6S%&=Wg13crcKegw^%U@Ca`ZJ5;Sh&5W`n(iZ5@0!kcCqZ~v{b}A0|k=$j|rW0;Z)z8ZdX7A@NGC`hTPf!j=Ydzu#p$M<LdUPc-Qrvp9qNGz~#;w0mu03m8OJCPX)sX#98Y0iN}erdxjY=j*{k+V=0ptkKx_9eTMC*j03mLX3^3NGn|&_s`5S5<f<0{Q;aLD7M1#)Z-q+d#UFu_SD4RNdJpdYrrF+eyJSQ<%91d_JamzmVX{3qQAvSkx>itRhy`;H+6xC&vWMm`t$?29!6EA)tKx(Uz_5;10x7b^)G|e$9URfXneI?7d>jLPjB)jU9z$_M5QVCD*J0`S!cJ6pa}dBrECuFM(1tB|OKC(RxQ+WL>C?onkjhSrZd;-BZ{s}7h`6RhAu{XX{Vp8$xBPv>r<(ZsI@i#;y2j(dc+wP16emjZ-g`T6fLjd*s*W{?cY|x>bu_|>z~Tc~&0%})syrb1gzCs?RRjD>hT^x-bsUu7mRQ$cU|55zI8<`9=JvZ0km|DlNa{>%a-1yp#)R`7tIneIV*&X?vYm)Z%@aG!X4B)}FwQ>>E8`*!G>X|^)TDo}iA;=LK9qY5D-quh1C5h8sCzC8e|(@hyh2)6EkX?b?t0}36=Bq6GM+gQQEBhGzok5PKk*QU`|?ncaqD|YtW5CaQ%5F_W#WEy(LkN~M*?VygpU-u^Uo(u@BO+!n|bsBO&*w(x7szw$NOP$<0L6t)Sl#hUTp5}M-~H$I&We_c?34st1ZUGKoe!**Y4Aa1^fNoucA-vmn`CIsVwKZ=nt)fU3+xaYXTNzshTnydw;8e%Ins_Xib<>frg9q4P)9QhDsx#TWF4Pm;K`%fl*T)d>z8_m(vlJ=3vKgEtC`ZUZ;b80kY`4L^5GNujyV;tpQ?_hc)=TfYdAwSCa4o8Gy8}s0@&WIb{(0Pi3G{mK;zRp{A>-OUNM3ijHn-k6$IoU#{95RnwGZV6O<aWXTLsnn28$5+Js48XTGV3rGsE*<a;QtblUQ2}S^trlVJM6pVDrM?Gfe^BQ@qg!pDOYl$g^7tJ{M?E{5JM<2TBLXpc$j<@AFc?xQiQH#vmFO4$0XelC$)KWIh4|M+>6aEDq$nQAjX*C6<%b85fa+G8w#x+pA)j#XaKu*;vHC!+;Aj>3YyFCX`0@=M+H)l0%E5D@lPJ<In%lmg)kuDhCQsd3zI#W=;ZeLT?8@KsR;gi2ViK$60b5z&pwZm1KlNcPWOj8D(`!UdUqV>{&K8RK-<#P`p`AI`Iq=H0*j$olHdZ8JjFdW<JpLbY8Oq*r{;Vj8y^h>PYZdthbA9iYR2NAR&LZZ?x-4ym#rfnDCjc;MXh7&WT&sx2DMnZ3w12-L@G{$IK!~7EC&4ZawnmKoMSV@}iE*h?O>q_dYderx>qBg7bTbgn{Do<IlwUsGTh|ef^t7#*(z4D<dVl1d~YPJ%wB00flu;YAtl^_@Y>ll_6EC4G`GNG%R5R5j>qONx6{^u&1bwPI&>Z<-hLGJ$%mAI%aU21o*JJ_b!d`1e*NHD^d|8k7m1^^^Py{ke2Ckv|$O_k^AxM#mvzuTyBdlg|Ng!=<|5@@Y}jgDLCC5%Q3@+`z;TC*U4<QIc7fR^e)eVLEOp;ceW+?i%Ts()w;wCtY%%7Xj|!}s+<ix~Sb1|w<r0&61klYW>!X%v^GnEjJYAlRto7w-LQFbwCA%*7i7xyMvqU3bXicV>=3>#hqKhXOCoSq(fc+w}akJ4WZ>K+I$NPuN&L&e$|iFiq8RNl~jk5^|waGib(MJrovDyZwqt*DPKIQK}&>R3dChsCVA8C#Q(%T@foXc;WI4X68<Mt<<^J?h7}prSzuYl4MRS&@<p2&Wh@V@uTN%9?o2<{*jHLxZi+BTTi|R^`3&29V-tL0GN2C*n}e~-q+)P+l(BHH&afnwTmYPU<??(F6D4xRtd#mJ5OD(ws6J6^uuwl7QJ9}9F*0qY*B)_Uoh_HxL;mm3m7<#-=iIDLllX^Q6PkHH87wXuhofXcz;yhx+E*r|2!w@?<oqVY_P^B@;=Be776gX$eH+lD2n(GS{WC48FeQ<+@;8i03EL+Bm>(p@gjK#_?piTscd=~CWmNUa>!UHie4MFsjR4ViJknQiP9@;mpb$KUD9$;OslWw12Yj2xH;_41CkXNL$u2Yu+E|ai-4~vhID;MCn`kicfW52FxWr`!K}<R`kHl!6qD4aZjMW+h#7)HorfHMoaya_>8JI=OrK!>P*z$6u+?UxJ>l%IL`NbEV=<Tm(1q^CNhtJ2tOqUNP}KnQai52%jfwzCd&9`Un0mBf>w)Auap@y2qnq}iT=Zb*`KC_V)mtU0JDnt+hRNTPlB9p&ACT1@cHm#Kui$@zpNd08R%+w!s@Dy{KP*zAjqRZ!7L{EsGQc9@m*~Jp+1kyQlt6UUn{Mxc^bX@(St!_P3D%RX`9`C5{wa<dZJkZac9}Zoj#52)!G*Gt`n=tLZDti@P3XGhW^HzDvnfw|h|%VfT{Y7V+gD#P4%EfpJnNaX6IP;1xqz^z;wTuvvC`qWYi{O<m2Mx#R+tzHtUMEAqh|(1<%uW}hosZG-;IbCtuL;+IDHTVZM%zmf_>85|G1|O$UI~YbFCW&8NnPadi`F3U)6zF%5~8E`??VN1|0~L3%<O4ev3Px&;=U%!sFhMn^w^LSh?FlL)JY1kfk*S*bWl`D@CoMk%9fAfFqZs{#C6~9d(^QUBYa5cOIx6d!+<!J5)2OwMBPy-N6y3)KN0EX_0#IffbBXYLd=aRnmvu!q1oyX@Hre$sl7;P$aF@g2GP8MV8FjHTls^?OV#3sMT~zf!=dAmKq#Y{8x2p*Uu}FLK~4iKUho1GyDT)L3$|@O8Suv*M&re9yai`*x*?I>2Xvg@RYUo;$R?=E5$>l<bCBR0%+Z2#|8N`3~;30<yzr4mLs2Pt#eJYaPSha4Y!iGf;5@rQ_f~T8iUQ#5|h{5>N*kQNtJ=yX)D^DO;WKO?)dVbeQK^b?O(vHEmXcys6{W;CB01q75-?L%d+j41L+1J!j@e+no}IFU&&i@G>r-fUo?r-WErKiQG`h!F9GF@@50|en)DYjAJCIv>^z<OeryzacC4tOnwB4r2bP&2SN}?HFlGeo@XE-12L%?Z$#FDW`vEE@5m}z&C7^rmO}ms;r*CY+!4_APaiHHHqL@1uqGX{eyHUZD&WU@2Ymb8BqWRR{gqJM$dAU=KSn&L>#z#a{uch|}yy@P}!EDFT3!yi<u-IJrM;XNcAn{=b2u}Fir!8eNEn)eaF`&p(g1rn)A<MkSD+eR@GV_V*Rv?>)*5VRQ;6g0m!&^yTov}HD?4T4Dd0a&CG;rxd*sY@XKhg{@2I6_2-X@)znFHi8)ej<sPG%yne$OzYBSz955S}z6Og|(nz(C`hsW{@`V=2lRvmaQIr(ym~^iI_ORZMGav@Pf{FR+Xu;5rZL%|IT3;LU!A^b<yV9}d0`cO6>y=!34riweO>sPZler_s)Px2q<0Ut}B``UT+)2ysh-2Be)DqgoE);;Sr$B(B&J{_#ks-Ykl*f5v>;7T_v~CX#;U%YWqj+?Fr<KPoQ(nl1DrX><Y@bC?tJyCOg+EkJ=YG<w+*>Da5D6U2$v;-7;m6&_EVNa6{aIS5K9=XknzBJCDLAn<W~!)5iVCx8Ei#2Ph#9!<XgLuU{;3|lrRz?Pi`+TnIl;#I~i-+928R{1J8UrgL2R=!wXFqgaO6oZY1I4~fsvNi1rkip9c#I#;#Y{Kx0zGlS{pqVt0Yw38c5)oo1s4N68!V6;$o*A_;hw3`*)`l}@2=xz`chde!QR!CwL1qzR$STX|L;$PFY@qZOnA~^OkijTBe~jG(1eseUpUBt41abe0$GjCYig#c4n8SzDt`)yA)}ZG;9LEppf>L%FkTx%*5k4G)e6|s*3OhZMixdhw8tsqn@L6!aL&1I6=AWpndvg@keOez-?L{bvx-O}%O~%yc71D1x>4aWswmC<HQJ75nqK-CKKy|%Sqs&IU#&u8Cz?pblMgq7XEFNP0_I`H4wprC1g$P}$Q;R{R!L{DB5CsFckgu5R;E2~{s6dh*j{!6&!N`A0o{zF;QJus=F7LLiL1j1#>tUT!?}#|(kNao$8C&_Y#-p3{T+Oa2{f1}^4fU(6M18n~<XGJr8KzWrbLEIboE+%=NQnByJh?U~zQfSRZNNCmQlvw+RMwK9sTr~o6AMh@aC4OqB6F6d&x9MWjyO=LjKN}s0?4G_o?kH{4Miv&8#cscqT3|qWJJW;%UJzr0GGeH)!ZPX8KQ6Rd^-Io8Y&v<yY~66lTGnyU&YR?*Q*h_Sdj<O?L0;Yd4)nuUNy&UlDCJ!!TM^45uhW~*rSb47$~sC1loyc94_J%g$C_orpZBsQT`R9VkzLgXQ?NXKg;pySzGq~(Q^^&n;NFV1lhGB#f|qm<B15#4!ZK~nN<JokY&h_a~}r6N7L>q9A`MOKj*m?x^W^g(c*f4*1cZ40qR<nDhni35w0=th`fkG^p>xbsO5p1t|BP}us-;mrL3tZ*$0a~RVGlJZgs~`*19o2d5gXpkn1%Zs-j}4(75dXy09joV!``oL&AAnvV-UV#`fsz;&43@mo}-kM<4?%05^aHf9*Y>#|2t5X+a+~)a=+(K}7C`9B9rMKx-0{xBw6sLl;LmvT0b7ayyd5(-i;ECjV!oQD+j1+2bM(pQ5Wx_j|1WQ!>o5S8~rhDhKW#xxrxJP7Qa%fcS?j$r{5e@S65~{=y@7zE?x?DzD+ypq^q3j66tU3vDEC+4x@W&;BMH?}F~WvtnI9tutE_XdkrCi(k?&NF1$+63d(QCH&;r*mOBSRqrV4b{m|5V=+15e<tf6b7B8!teL{wD$^!t$5po`-{Y_n;puQQxZKO}N<UaT1=MKyXhAma7!0qv1`2yK3ms>ZJcHq6F4B<ayl912wjC2D;b?F_6{G?Jt<y&$X;NkPyxqi@|5w0Rd869=r=T_(!;IBWMItQsaJ{JeF$Tm@^o8+N5)K;~2ni)aXy^C!+B!{$_EZgDmtWyWiQ=buW9fAwD&9>&x(!@1s0Q5VWrLBjYGOjPHawnNaI{h6k;$5bi>*4R481(f&hRU!ss)Y&7Ayy=u49T{RBIlUJi+)9W4H_{Us2Ppt4rz2j>7uiX5>b|z5fB0nN#;a5c67h)Tz{<a2k(PsSynE7q(oY%g+JLUee7=)eYe!I3jYgt~!a;$B4qHlWtu!8()Nu?*6-)c0n9BIy#|q*?Hs;ZSXlWWM2h^vvsLNuZ-bjzxsX@pWTT;cxm5O+1D#+C`~O~7|d8~Quc(u1jkL8ggIzo7$YX2MNKTeHyi*w=)JUW<nwJfQcd}aur*%z&xO@-zs(gQ^>C%k1+1$lslor$lhCM+%7l-eq%MAG*Lc|tX%eaQ=IzDAW=}=e_FqsBGZ;=-pSWwPe0C#9*2C#+t5)XlFzyoNB@b&pECK#!-!dtiSNIPUXqkHdpmjY%i~`GR;L_>48aBJDtPNDW+HUP_0F*}7C91Q{aW6a2&vF&K{XkbKWlmE0@#r23J<^dmDO9$MbP_D+S?;GX<3VvAV<-D*I_@UuK!x*4xBE2p94|JblZ%Y>B&e`3ios4W(F}k9Q{b^RDP>NqGs4YE%<f<P)VkL4j8I^Bt&9ArwlHyy>6VcTO86mIpM704re+CFN?iv5ks{CPC)F~7ZVWCQa7M=`n-*PkCN1n#8|%44XPTsd4K|)pA9q7(T3G@z%9P0(j1qP;IUSTgdgUjzs4HwvG->RV@-SfeE54pZyv8~9Up2}jE+Bl}#<{mUG2@jNKp9*LNgCaaF+d8+-VzjMjJRPEcZ3VAKE($aG0~l#$f1axE1V~x@tBDFJ9C`}tj~R?8#)lp`@!Z_9ivFRGQMEP6u&bX@iNUnouUts@0FeCa_`R(o^hQB9<Gd~<Z?0Z@xSiinMBZN5EsyMCpTJ!$`uCD{d!w;^7d4crO<caubh}v_|;6o>)68=<aFH!nxy2_CX~-|6h8qcxf{774FYphmf>LsOf}M4-|=S4)om8$=N)ZG^nOykiJa}O{6b+pXAZ3ME&HBOCK~5>&^<h7UwusJNl#Mk>X3m*4oWd4J(JTKlHdmCq7$PTXDt=ekXq2ZP}qMH`0v%X^cEWkcw#SOxWf@I+1oSsgbeplgLy!{nu@+RI@hTQ`ZTR_STn1~-2)!cm3JC6v!u;$Tb?s<ov9gr1u4fOcxpC$a-IaI^r9YyH2FHZ7HFVJD!M#-tu70(gh-)Sl^u0pv!MXo=%SwK1i^Z;N+)ccZsTM0FVly^4uif$I-G}FFzf^fe15Gel!UCyPYT@#E_KGctdRc>g5c_DB@*l5IuN7N2<!yiUwHC?ul)UXW&u3aYy?>{!^pFI%9nV}Om>|7;VGumnb!NZuuMk(!SiKU4$Rf)>A13NM0LW9oqptbvE^md&s|hw8fJ;-5*Qf2QJ3J<O|*~3s8-DbniAQET*l)~@U-}@Kg*!BB#v3~B5^ONphw!#&iWHX{OL<OLFX@3_M;Lb&_F8-FIS=&w`IQk@oV4cMBmKc2S6{Ed;#r6DZKY78ewGUxpyw&2)jNJRPgB?UZK*NljM4tuU5>N5}X_|^_7L<e|`msK{~R>Te#hMeiYjofTD}BCe<dX*QPfvTfIvbcP24p9Lx%FXIs!jQJM6(!?D&Ys<iL1&OJ=+&xdYOD-@D|uq6uJ3JFqig(f@u2quavjVKYqSiwMM3w6nX<v(UiAXkY3LB&8Xnh$pTM^i<8r<3{pP|pf~G{t7~ELv6aqd{T^IrOyZQzb1Y8?B<-6}bh!$?Y+o@0%?D2u+7&lYBJyDtFR8Lv_`FzL=nNG+UpT0QMR0Bt%H7--N?ROyU}-9m-_Xy*zJF!Fs8bHw|ioxR>C)6%~bV31&bK&LY1_-c~p*7=jNXcdJq+{ez7BGYY|KWmS2z<iMq$<szb*r56Z0&fgYJY1FN6scXIq9*ks(uOFVK@M$gOt9!YBr(`X+GAxE+V%P-fB|d=WV~K?s>6kAepxJ_b6H8i%JC0)l>t22>n`&BV+eHLNrAx>to`)S+-?DQAnc>VAeJJz@5REg-FT-q5xO@y3@`Qn#WHWYr3>-6{Lv>s<i<ceKhp{gCEe>9{UD4_hskgie=Ki_uHN=$U%Wmf9WT61hqlK1m=d&~WA1LM1yyg#s<;dFRiXfoKkL{)i0(Ckiv8)iq->imxtn|4mQSigT5W%X(Zy`uRKGjI2^FCn{)v_nbY4A7{5wXsf2QwZ(dcAwKNuU#>49VnNPKTmUKoDooMC$826*Y4WwphMmB<J;vw1jLMF2NUxw?%^Sr~tQj4Fe157?`z>1Gh&;>Cn(ET1d@p*cbVP2G`lkONi~sJq~beeZ0<ZDomB{>`v2fdyCBRVs}qXE@U(0f-R!WOBKXC_iTY9$ZY|Yr@0z{8q`b`sBl`(1inqTmRA1@*2v=kWwFEql<KTs^e`3_1tOR9VML~w7<CaNIJ*H<6$yB<TJY?zF0WhD2>|6AladeLYZ&1tm~lv9^1&E+hZE(!c7<1!wY(o4F4HI+*>J^j={RW0BL$^SL1GjgovOZoh-!<)t8z96aW}|NmBhd})*vY6m{IqdF*QH<(9wKrK{<*cN~M{}<Rv{tF;Cfknt!z)a5(_z@v>$zh`F>C5a1JAl~aQb3U8;(pk?P@PXT|O=9Lj+L*vTjyh<IMKfOF#CJTG1hjI97I6*P;uATG}%C2!(Jau2pCVP=LBHm^vMrQtCRlH6V?d2WO!`l%x1$ZXiWacysi=;E|HZJy>n;p9kGbFKvsy!~-3VVmUKhIWLA*sVg+7TlpRygRh@ZEELN81tr$j`ZJ!3bG>(NSOFUr5Vpymr~t*LQJ|wRM78!AaAWVaM<sV!d)O(A}bLH)lZy?l9<WF}8b7@z6zu1rVw+gOysmvo=GqQY@8AZTIB-w&0O639{R(t>55>=A}SGn^k!s0b(5t_do^K3(T&tEZ-gE$sg&Runu-#yvws;tJekml@8tkor&C51?m#!g?(X%v0Q!9A)$}3*$X8R=wT-AJq$!z2+fthz8wUO5#LkumttM(uSG|yj6w7`gVD%WpxN3%WY+8RK^zQUNu^_KxZ%guxGcz{Fcjq?f!f24<immTj5Oys3guL|yDSo#%B?m37-K)V57id7Nzh$Z54?UOeCa=I)XpR{(~d(KQ@e_--p0v7sTcs5#z&WWv)~!76y25b^qbF~IJNeU1z++GkAV9mWFiZi6E6HR(4=^bFvO7h1Xrv$T&wh5HwzH4Hs>Ikf6=Jg{4>~WMPnGeTqUmsFRvmdb2uZL;z9+mL8}aj02lelCFJ;O7%j9J81FwK0-vu_+(h`WoKMs;$*8-y-P42IJ8sl=<`wrpdu<h_v{m`BQK&2jlVLT41B*|T4f(nKgv3Y*^-&BC=DmwQp~-r2(-{gk_Yh)U?9rHS>hGvXb$ax_6=m7hyAEQ?q?WYRq-sX#_hH_=abBksv+=v=d0$*OaF`zdhP3plOV}tg;s3!i;UVxv-4I?K&w<v-F(lQGi;!=!iA}tO9wX!aXFLQ`U~pBf&+;lb4PHYPbOd4SK5)flLvncIvHEyNZp*E}a-<k#SoolVT;GGmknf&(5ljePxbRhxmKd|s08|Ox-;vIdg~pFgev|_af9uFKqgnArf{E`H6!K+co8^jynUZlrT0jS{stl85SfS1eYO8!dw-A^Aik_qhI4URuLSpu8N8~C9m@RKf7+wL`J+D9v-3X(+>LsBX@7L?Cu=HY~dq`6?7CV<1Bk>CZ=0^NW$XOJ&)95R!lFfFG(--k4LH3Mzmg-VSb@@UjHEB5U4kE<M2rZbG@v<ECIX+)Fkdy%Lc7&ZGZ|m0q$n(VIM?+$UhTHUQfeC%sOYDzoBZM7TthC{lM8AkCe){dBzkx`%2;<oiq&dkw4YU<U=R!%=dS2D7wdIZ5XmQj%e}gNH1}fw*;@DRZ7_bm}m0xVO=wZOJ4F@D$<s#NL#(4*|GQ<dN`IpxUO=NRd1&}dG>0pqg{hTcwQ{5wHY4xNJ7vDL4oo#3B83ryvw5K^pDxoMLbX2UX+R4L$G^0$sxL0ia(=>5SiG_74n!X|9>HN%2$M?g%yMD@>tw7Uj+rhI^{`Cx8FF^XJscffB-|7?6%KQimOtQQ;ClA4(3WW)<3ro<72g$JZj0M+S%?M`wSKLU1dwJ5(B}9&L_~4XIloy?S5a@(3*Tq;QF(Y`qS4OJnyPU_+qr4ZfZ5BVak&EnFvu!ryQ!IQ+GPBnCchGC&6$V!-UnAQnn}Iq1I1wJ~DIv!s4wwT?AsV*K*d_;~wLA$q`(d)M$WWbxm>Ciu1_}&Ot{g?6n5`MB(8VoC6ary`nyho6?(-}2dNN+bD(_5AD4)XRArBcFop}-{F3LgwDjR4FLu5NbGD!}nlCCN)6_2Y3n51)k+7L%_ds}S9GS^r`v@=+=5l&loZ2UTJ6gVgeJ#IK>Y2Tpy^A#~TY5)z%r~fs?m@|Y=upy1V3L7HyI>;FK5*Gkg9Elg$5Er_DQy$<MY*Ptx!i`NfM0XvhGEW~+O3{Yg<${R#6Cu6-6Flr(IKpg5YL0eEP9~}GA8J;_-2C%F%#IBv$wttf2wDdce?DNl4Td$xlqBo|btLUHsv-C$tRV*q&4CD9TL%2<a|nT;Tstv?fYP^^u%Fd|6Pxjij$REDhp^Jo(OzGy8xDz-e<<t$hC|x&LKF{D(Ofu$SIttb&=}>kv`MIbB(ya&fo#~-L+l03OOD4@Jw(+E{J|2SrHiZo-=c8<h-T&$6ZxAa*N%X#V}`(~2t)ctEe>G_Vf~K{QHy&~5c%O){iN?6tunRNAy&ZDNv^fn<L0`!X=+_S{zpuuWx_2+mva}bG)|#`jD{BXM-r-s>tx~q8yZVo1H1O4>_t93^HyLR!Lp;C0>b*9nU*}5%t00kya_ucm|73i=VS4!A0Xf9N?_gmiuM&+Z?$A4xnelpCStUF9?l>kfdhjyO?3wm)lGgT<=OhTg@8ez>Af8YJ6*=LSaL}MM;X<PqElE5=6%Nzh|(bBR$teZW+-jA3hSddGm>%s@RJZ_b0wifwk2#i=1bl=5LS{-ZdF@AvEc`HqruLt{VrD!y?KINa+#(&&Y+dbPqb=)ldtEOQ~)Jmx&M4|8x*Zf{*Y)%0%+qacBP{R%l_D946{TIdA@NLSK}R$BY=P|pZ`{AUoLsU8&#nLr69;Oe&E|h&z`oj-g%^YI#he%M@02AW}b;OJP1rPQcmv(!S>A3{=!rr!A%(3IaC~kno^aao(h2n9pqQU&YbgWi+I-Fv9%>z%<*b)XZUFr2{gWExf5k#8AR)|2x9=o=_YMeQ4T|-sn>#ibznd28tW9$H_KFJQG1@hDoVW2V%QV{&q}k%4$><L<riE_z&B%rYWkIs>Qf54nEU(ITcZnEv_jFne2U9?s4%}~aGcnB@~PT8gGQ9{(UKkJ<>x33;tTJ)H<|u_#&@(Ys4zY?Mc#v;bf)R*50mZBO{AVXMwmlo-|8P~Vt=x6+zj*P%(uryO-F<#5?7E$+YxkVX3yv7G3#o7J;c=GBXF!d!BZRDu(t<;XU|;(ZDEYfjUcR77mj4QFsRKI6~S9+SH)d|pa;!}n&Q%;f2$>vC0R`(FH5;V)F~!hOWP_|?+loK)S75b^Q!xuXyAISgqkX}aR^28B`__)k*#n?h#u#*9hEc~jDoZ&4GB^0<aqM&{$VKZjZeIE$@*Qaw8B9vcX?8f&v90iXU1{Gv;^{JUC=QW&$pEc0>Xzc0lG5mJUw6$Yq^OwH^ytII3Up+{zU@J8Cg8?fn{SQEsX-Jb9C}VkZSo^jV1>i=wl|iRo+r_#TJq}<k;dfB$R;5_1I(9!lo;Jl1f{j-CdBNT&npp1ey-z-a^PJ!^a&|;9ItUk3yjEnE^y_5lZ2trud0rBmjGR>4L{~%w<=@OG4t^QLj(AWWXIZzg4-rDo}soyx07q(ETPQ#hPD(oBs|z)>`YmDhWMpJ?q+s3S|QT^Pv&iM9k&OyaEpBWs&3w3+D6)d99e~OItjw2aFC{{=@i2pcic;h7#S~G(DwA9#e0#J#kLUOy%08Cq#nX29CC|@u0B<M^%)n4}y^=2+@F(XEjVcI@7r@zH(3|i|F-fL#$@%(j8GB3;fSh&~rk)fG%qO6o8#>7{;=<<cv&BQ+(ruFBVMQYwoKIcrr|+p5D+d#dTE2$gS3?<rrqpAQxH-sP;5P1gtp)Vs$g6aJ-|fVO#!nbcG6qxK82!%m-+To2n<FaT?+4>9+3t@ZP{$P$6a!jfQ*paw#yjf4YkPThUJ$LM~V|X`(psS=H@>J^DqZI`y<64&MX5Q{b@_)66m%;AC0&2499*0a`v2Ml6vzi=*i<OeHz5IBJM&H`AJsbX(O`b~h3h-*NcbzCNQKi&%ztbq@fO_sue15xD>AvkhTNBXlE{1L>h7e+32kNs9~CcDo7>!Q0YwL%jIS%@TJc2)DZbOy|g@lfJWl{{3vh$R<=RC$=1Y2<e}aXX?0*IFZ}TPXB=G7Z_^9828b<k6t-!rLe|m`5g%cH*@Bt0j0%45Nt)Hq&fN$8@r{%7QJ5waX&DDwKrLIz#pLe4+79{dVhO@;a&*ITU&cFy7r=1vd`SXM?hg8p-3~uU%`o#l&h7DaC(C%`=&U>fDJDY$YZeUg$SDG7k%u`X+CmMQ!6!R6vsqO;WACyNs)pSy+9=CBj5^qOQ~u@IJSidBNPNcz+Gy>uwUdjBnPW&pdk;s%vPTnDzledQ5v*;;GBDsj60xzhtpvcKyzLa8fdvt6`<VOcL95DIWj1r`G-LD<=mopK0R<rg!diSkIER(p5y1ZRjK%vwRV(aZ_mpnu1tM(ltXJ20^etq@bMN8q1veq9VRV8WA76-!&Ofz(*D5-@`5Ya!G{cDu+Vj0KAKacDyAU5TSY6fJAXLY{haVBk}+%?_I~4wPH&Em`jCfY@V|01?jh_w&~KT?dV<|z4UT0E?Is)~w$u+><hf=Z?Ox49V%`TT1Nt#{5nANA18va0QaTjMHb+X=A==OG+_M&Cz%7usQVIdHaW~%G+IJjP{v?lZyo!C|J9!nH=0ph5i{zz`aD;>q2BY1Cl>}c}oszoG`nI57{7skYf>y_9w?=(e{0V)l^Efp#?dUwaNQ6*ImRjMlEY5R-AzTt}Pa=l5tS1~P(NSLd!Ky9EIY_UZJ9hK;dT^Kr+`%R;uw+k3A%j#`C*(SBaHyTMy&Np)?*%`Um1C;!5kJ9X%;ls`iB>ZOf}0$Zem-y5>j6|IO)6kqg+J}Z^q&8q^9dP#F**}+%oW*Ml%d&pNx#BULdiNUdDR60<=(+jJ$^&`%&KcOcFy%GvQ|gmixA4Z^Vh+9DC3<#gYm{+7ePRpqFCLmUT)bB@(DTO!#K>%|K}s&Ztxt&m(j49-zZD0_Y{%dARh?@zH!+s(W|DHEszj*qvw#t5&$RoBX~YP$6h~6yzq3vLb^0GGs5{=-H;ykZo1y9Y&GrndldnC;V=}YUHI7xKK4~IFh<!H>hH&;t8PIIruxW{ywqqW1TdS+P&dKRaMwA|F0v3EaJ{vE&(jNH-phrwfp8D~Cxq21egs@(`gZ;YIbtM;r~n+8H6@2(@K#VS)j_}EFb=@%e>nohMeSbNDAi=;r_)tf%MnTT06+;SUP`#oUa%RN#ydz4VZvpixX?|%9O99Tdd$ym?-<4}X3z<5G|X7kN{{SCg?%Ur7bGH3z2B<bH51c3p#cH&&Y~0AJDfvU=%27;0*5+HUakGKM?b^)yk{62voFm3(|it-GYKNwj9%cQf!zX=4HfFkcLdJvjE7Zbcr0<_FCQqIj12CaI2J~(guf&c4qIr*b5jNcY-Iw<4oa)5d2N-9$#)@{tag~{5#0v({I7|>@Bv8tH#0<}hdL+g80AIa?0nu?i-<$+9v94dHd_A<38e5e0`_#*R`}pUrFFJlFBrUx<iocnFLW4%M?nW26yjUzX@de?*F#X5Y8+5=;`Zy-Y&O@hPWQTA_fH%__&FIb^zjYU$3PLotJhJ%k_8)`U{_HONmkgeg-YP~3Jj|+3NClUrnfoCsMfZH3gDtHOWU`Ae0Us{ozv18eMC|Iju)uq!WPK_>CjK!c`0N9+Ix1bFx<ZIT}=civ-gHFZk$_T%HnumZcsxN%))lCykW3YYtk9SfiowB5$ZDYwqknXGsPJDnHK>@hld7vpV|3%=_SMHs#rI#CGZrMZjiJpFmSZ;$}3!hhRL7}(4YiWrN~1`01M-=Y)d1-be<A0Cm7PmJ5wvwJ_MZ_8U&CEXG+h(<SLBs6^<-dqjW68dU<}b$8#ev#eEQ?Z<V)22{^-~D_JJ3H`Tfty;Pn?rY-jUXmW;gYG7eIj0AfuyR%bpgo$E|cynz?kc|djIYLA1==&51R~)3-blb-ZE0Kj78_wkWC*Hw!@VvQ4*}EWO>P*$s8TTEEiyL19aws&865f19nDgL|*}~fn*E7|t-*BjYY^Y$X+2NoW<raG8IFj)Q@};dD-yVg-1sRd7B&z(^jl<u~>TLAOwbC-^&N7=I(<al{8>~kZ-(%hmo?BNHR&!|L6X~=XCpLvugolBqirNUHL-L1V5`GA+Oafq2q#SaS^f+!xxV(gsH8=y-TG9?#f%{@9OfAJcw5_C*#K8^fXky9zkJ*CxH!j0chl#e9T-Jp2bReAX7Kf!fib#!nGdBZ{xx-|YqSne1j=f^)PfaIqNN>hgZ0(ffoJlZpwEGqTmyO#-ht}>A>APlz{XhR4{6r%s0s5=k#Q?0?izW?`)I4K2(WRmkszH>Aaz|b*Cw2lem7=l}m0P>L7KCM25+*FsdESDf%Nsx<m1qBSs+K9&1SLazql08(bv_L?g>a!+ZSRAFVqkzUK5FRFGH{r(^8^nD{%i4;mD>K>3l(Y($tFojozD^j51d9(Kx_5=zSJcET0Wpzn?HL8?zITiPw>)T9CcSX&l2>Mlt2bMkP0eB%eK-%V9()wI8dsmaH!peV%Lf3g)f0-|NLAaO8G1pW6<m>XEq|2w!wpe&3>=W?4*ZljLmiA=%@J5YH;U`$JfXDm-_TnsW%<!rel^ihhIe6Ncz!Is?u&*;r>WoAWtYzWH}+psqkB1#L|-sSfOS045I`LD27htD8WafeDzV(+aslk;m!uxVBZ8(lPK>ha3>@O+&{jU;>S$Hjy>6E7<_2-@cG1L66t+LrrRe*!?W*1ibu&e+eOs;@^~o4IbOn?WukKiCgg2OJUJSAGps>h5PXn$0OHF&<b~$6-S4}%+cG(h*A2w(3n8}rx=ZZsX4tMGn;M7}u}&e~y5<?O-v16URz7>!@^!Xp>ZYL_zGt<@J+`#yWYvCBV7i~>-mPs`A_xHT5w-$5lEno;XA`4mje?BU5W#IN$i-<H%C7FR?u`JAg|!!3J~evRzreqqQ6P5%bIt}<vqM5KR|qjwHFN=e$;Hr5Nn^&?{4=X{<*;?p90{O}txqb-KJ(Cvh1riH9~#(yfB3T1a#4G)b%n0Y$e~!D1Tll-X^}l8Ika2mRkl}xx(TU)OuBxCcxq!t7gC6?l9gltI1yJJ?+kb(eHlH&(B%tcWb?Ec{sSqS=*unF7b{x}^avHKNb@?LDZ)a}G_IM>NMtJ?N6v+81xtrHd{DOMmF6}iX2MlQ)9*4qjWm?i6$z~m60uoJLGP8qMi6m+_J_YDm&&QJuyD76u6t07V8KhOyf0GGsXwrF&x_&ssEjr=c2EG6?RL2F>WM%kcvP$tykqYtQH+#NbtNwlCz+^l2$s$xw|oQF;^Bmq61xHIO`F$3Ut6j&{>amc8}I`*Yc@wk&oOjrGky2ZT?lJ>xm#);aD>yw!C)K3(#`2^#yj4DhUMy&&%*AlPgrh^`ev9!@|Xv@E)9tc2?dLRGPHI~>4U*;SZ$K5<mAxZyr-9E`H|cII8I)VA4##6$*3exa)Pm+4G3~`oVeauu5&<)Z=`U2l!Fr?R1c!5gA9=(H!7g1CCMBmRD9s!fsPhwVW}bExn%BFn=ZQT5)$SE;}}ggJ+9r06$m9M5g~-!CoRW<xO;s%_oUu@g;7y`>b)o<WW{!^yt&3)P5a$B3`a{M*XOcbx9A1}%E0vCyJ^UpXCJ?dMj3!!>P-cDlqy8@TXblpC)YbgxET?OG-J`kfPXhZy5^dm(8F@)4sD?!j8Hpq;7_IJeD`Ga!_}dTr&R6SL?I8z;OjAKM3KgW3=ds*=|d;v^VN%!6QYNBY7*~mAD^&IYzP&u`XE~54w<b2vz^uLWZj3_rpJ>(WJwHn3uy}NdqF63=d~vhxmAb-)PT5%$H?*3#U$)*f`cUS*L}BQWV8)_xS}mp9#apFy!FKdFC;Gy)~HQaxX!E{E1V=Ts5u1tC_@9F#C^&hF7L;rguY=z&fjC<(8o+n`fZ0%eL;ZgVi{s($tp(k#Y;0Vx>=`ea3{oqkQwe4UDa<mCM4;C5iaDJHyPSXe{WEJ+$ob#tlJjSKOW#6Z)B$hI5Cc3!0&Q02=`~fbn?Vga2te=JvbfA%Rfcm2Ay>g(Rx&6-F%pWvlL*!HEhNJL#cu+w(smxa^uh9!ID8P+{Tf74-ub>^$wHdVWuov%727i8s&S?6d6SrMXr5zn?f|N0sV?|%W6Fk1G+KV&+9i?HdkL=WjU$Pl^6d=NgGAj#>oq%2+?duj#NZLTIB6tv}XWd`2v^K!6@rwFM8n#pJ%K~QnI-Z_gm&f4$ex8JRes1Prd~d#8<?v{uAGN^iNQFmB$I>60Rc&fq)SiX5i#yB>T*m=mYX-1Ra-MA*}mT%*-dNy%;|SKx4;wgek+OSXBY;Cv%mpvT>=vbIiv7rvb%EglDT_t89sJVizU{7uQo48jXJJVWl9Xjv+FJOOYNHpIv16M|e1gwi?9l@x<fU*!1oXL*cZ_KH>2=T~Tx${E-0#(s;2aqg9MAbDsbFVh!DA6p?Nisn$u1UxZe<Jx%^D*goN+aifQCuK|Uo`?SFN(2}F8bj0Y{JO<7bQa9p?nFNK+7YVHS*7Q|uimrLNnABvD<>Kzr!j+&s;Z}W$0SaQYaO`F6*H%~i2{GY%)rq~&q8_37m|BboAv!FGKi@gwsWCYWAc_01KpzzrSX4(l#&%O4_sps?hB4omGO1vFxy2Kl^{iqkJrRO}ldHHMEkrWy!lT;)os^aLlLzFKe&s@o+QUl5T0&f*-rJ<Qy)P}olwk->uL7TANGJs!T+_Brq)Ie5;I4ri-L245OO0gD4N$f8^yb?-v4W`BNcl|u#xob2lnbeukdeItS>|qVI2v;fsEA1IT!?ag4M{(#Z_t{+LVaGoT}|fDyH=;nvTRDJU?_#0q5$BN9Xzbng-L}*&Gl=_8yh&M>1KZwJ9;V7hm!d#38ZKT6o{}ow^bGkBx|c(@=cy7nuF_#7DT8Mph~RTZ$>*xo55Mk9?dOxlIe~fv`U;c3VH2w4%eYbn+UKMAOS7^R0Mz?k^0h!VZ*PJU#^YP3#$&_1s|O#OD(?B6H!b8Z^oW6z?tzhI1qG=E0CGNFd<SnLz|;me9v|7HKQUhx{Z&rAU1e_=d7Bb?eB2yJq2<;jnxQppq(3WecD(%*IWDi<nnpq?qa6|r~c?WF9zKN;}}W&i5cQ*>`LAPr;Q7(CE1+)AHKE@?jZ=O?YtfxA|cl6&4Dsc0Kz@%;p*X7q{tjtxU%n|M<&3@LR>;7roCts3;Cf~SQQKO-x`mEuN~gPS_ZKGEPE|Vu)v+lw}=Xl*$3M4#OS=)2_qBo5Tha@IQH1!smou^CSvG!ng0Ro#r6th`z$mZA?E=MIn9dCb9x09?<i>pyLP~%l0#h!%HpCE$d>|(C#O)I*6hA(75JWCUANvtwi9N?6ZGyWPTXOy&@)btbb$W7Lh1`^tp%1dhMoX3*A;mTz}z}ibG6eM5vH~yD0RjGXBbK^vZt4a+#&+xV&#x16;Dy#UWCVkyDa2}FCdvVIk1N4o5DVBH1cwSkC}_&Zwz?*TFw`i-S#^pLAUCGBGzDLZNzR@oa$1f<^U<pd?43_hD{*8Dg2aX;K#$1OO9bojtMtzzD6b`2JwZ+^sJpD2t5N$ILWbBBngN`0FK>ZwZrVBC~Y_0fC6jtMR#bq1C%6<P@Kvvi}m$DP7MXwb#(S{ED7<CtnwV4((V<sm~D1Nb%yU?vPNxr65gIDOWJ;$-y&@gFTqf!F%rKl$HG1%!!lcm`WZGBJg`>f3&)i9S*yRB9~V7#pYyQqk(xjtjbtR-mmJ5#Yl#s}?WGQ=IBl5*5AL`HLSlxI;lclNI*KM3&eRg#b(Q^_LZk>Gn?r5|Fln9WT*XEsJm&a=n!_E`7))$(dYCQ-4MK{1aEjW+G*U~p<m~qbW#IRk%Fd(Ts9J#pPPa+%601n#2J1`H>R6*Ct-rRLBaYS-uLoZ!#5EOmOv4M;Q~ZY0<K*!F10-%1LuL+xaC3_jW_%r%MzK|QgVuD(vw_TeHi&Ql4=O~chH%pu8wl*{F6LOKkCT%O%GMNzhfKHWlPgkc3QD7ez~_=T*Sx`p<1n)uODJp7Ip6%CqOMQi)8aG`MrcQuest(PCl-Fv;0pYy*)Ohy=P7+Hi7Z3uCeXPBTvc~A4~Fj&U3nCbFeepBA2Ou>9nyACQVT5>ywoQ{7NC3(HHB~+6tz&F3nP3oy<b02XcnCLN8A>oM+D^QG~QZ`@Xb53VMgmR#lSOy3YxPVVPrLhyb5&;DV8HJCldH^(?S!o3N6R%{K=q`2dN%mq+%4N2|R+%WiIF>o&M$=s<iM`dOjG&CLbZQe9t;=4l6QGy0n|7#b3?WY%t#7fW&TFdhmvaV^JHcit9SeT4^ErtoKn@dg29ac=lES8rc46GmT;R?~KZYsPD`I*3qe51W+q^=7v$fch}A0?y>AvipnP_@u=WAK(6KrBQkY;%#{<_b%_BN4Nhp!jD$**yhdlNR<OJZlPB|H%E&{Zzm#b(dd9Q@%v_zB%p5rgUUGO4&%bRq!@hLT<y4sP2Bh)Gp)da@o5Aj!3JO2o8f>9I03m_GG;dcrB>vAwK@WFpWIN{k@KJ&y4q<jKT|eB7`zM^P?TZ|yX<}CB&C$vwFTVL{0ywBRnHt}=Q1a`f)%*y~UrPL_o84CgEY%OyX_}X=f>^)&)}cssa#X@cD%wIG;MKQsk|&#}b%WkA`zn_Rd5F2gmrbjP$|b`+2=DG*{+5C(mk4Irti%g*(0GIUMqA@tw`{4tdCdept>q@tIR?`zQ=xaqZx4MC0Bcz1u3!<7V~=Kmuj@#gh9gIzmtXzJPdmRA2q;6|ck*_dXFd0o4PB?J9C;l!!<;WMfgmiv!nlExiFC<#bwT+=a)SOGN%bc5w0c3X)QXb<?CgEGr(;}g^|D?`EXvM)SPJ;k146{<I)e}%QjACfJ%RsyeC+t3%Fz)hO)+)ovHn7quSIaa*OQ(r0hNneC6GE~#@)U}Uz0|$=y4irz`K~AX2@_ss1|q_(t$z6M}+HuY&%gtjaU~)>le=Oc#;js=I)`ZH@Kuhn%DU7pUGEMJAlqc7Go*Hoe$P^c`AY#<^qsXHcrLH2bS{F$2Kit%_?9vjd1V2lQ;2BG2eF0+rN!2oGuDgkxa^2^QuU%IEj*vX6=k=qh!8QtVms^ZsDsYzgI#r#I{IP9&EPGpjfdGhqT&w#1x6>L5lvK)g@iL5vc1QQTRkwJ1v7o0v-1sl>@j7m;QFdKc}h!#y!~2$2`qJ!->RP11kF{EJN^2hNulJl0^eajyt|4>hbCEJu)-(i@KTuufPkYrE1(*W1SJ0oA8bGd^PPSN(j3*ZQ3cRvNs_)bw3yuhX;!a0j&bE0@4DLTG}A*Q`ed$^&o3yF>*xkMQ>wURrQ=^II3<^3!-+>rIWN4Uo2Ddj$lp|lIgO$>(4cf-7ei)S_kzl2!OQF@}))ZGMo!XcHkCH52u1OZ5(Vi(~S0CY89diXd~KXIdFH)IVo^pR2DSH;WWT-$RI#_kYTWySS-`Bc>zG*3ImXyx5v_=DC6J(hK0+dLRreWm>U#YX*b+PP5Lox)PlBInMGwXQN!rsN)ypAm<%Frk0Y8XVpSLnvl(0EWX0~fq4dd`4fWBFgawO=8FJF!zk@I~?{EJ)=+4EMVPW;UmD0WY_n6t@{oBzJm)~Q56c^okoHV7Iq)3-riN4MIVz=zKNFv28Yneos-|zn7%J+`j@=;`r5=-Uxt%MR6RwQ2W*BoqcLUFwkx=UhQmlkFRj&Lb)r35;B->_r*t+?0jO(fDHp**BiB<z;)mw(%P7K*!nGWN6V_e%U_XPLN^ILO~$*!=!tJMZP5v?R(3MdHvEUyEd)w}c&ATAstJNY~=KXI{6vt>0@=LU~D~tmVnCyoL*%%L<H8^7_5^_`7{Y5+%`Ld%YJr`A>Nhij)#&xX*VYiIuo59ZEjF_KMra?p}0nzCx185hFXhb&@4n*C-PV3yboc<n7d4kVq(u)dSN3D<n;bYD1Q>)DbLwYpqBhGSW(GN*@~ELTOcXnix~v#f>(um29e%!D)J4N~c|~u|g3U+n({XUN>xxd4toM<YK7wwPvoFxnw{{4Z2{E&n{ZzVmd7L{fT%D0;8hA1Z}3&In9dM#AXH4hz!cx#6-m>K}eivwVD_hb4(OCW*dM2B3<hn8&svubAm3~6i1quu2Z037@rg<^s7tM49j<JE-d2Qyp0TjTvldU%VMcT1_OcU1Zfcn-&1qss-x5F<2(3Xw*Na8y*Dp(ZOuIR*f(lcI`7CdbWBZqSdj!b&HYp$16d*XL<nfK2L%%_Oh2FLqp`Fx>iVQ>#xx0?7)X~DSu;}#BJ68=fpvCGJ+5uW_`daSrSE=!uAfK8x(%7npbXXPOyf~qQ=yum*cv8=ZYvjsY3itNd)R<tWH=noW<!DDaNOgPzv5$x-KJn~etZEJE1oxQ*uEEXNZb7d39Qfr_Sa))J{fn;A)K`ssGBI+6iisI0>21yfk0g_W+b@HR!!5rdrDogd{tC0v9Pd!%(WL<RRxP#!;Emnim2co?NK#Eq)EGvlIWVp(-cf#PxPotdU+>HyPflRJQ9YYp^lm#N_`g9x_4W}yp-fw8(Ud0O15T^(L%3v*5b(`a!xWW+<V2xSX6wlP3*h%qo~->G8N@6e`9FOBo;=Kc;4}$_oV9$nrcaw+@X|JpnjrMr?)tsNS9U-wNdHR!6;=F=sO}kQH-fiH?MS4RqC<5)(pMrG{K6}bRwmCVsO`Bvu@5kOWExLwW$t3O;z-mbK}arXIQu>4ytXG>8u#X3pUL)U;jOm8mNq9+OXo-T)1k1o>Kqp*fL{P6(h{2s@r|)LW(eTrtcRQ5mk>$wOvf?GdCU%1P+asF6Eejqe<y=i)_qDLDTxI4@vtYqpBtlhtnE7L`bNx;80<~p*1%@Z~c7%A8gFum?v~|V^ApoNB1d?Ksz01%WrBH0^%byeSe|m*iwuyidvn0qE@48Z>{M(jd1<@e@946&9TWC^7iHxW$T6d)`>|UnI&W+6QvX;BuGoR@wwOQ-o^!x{_pOJ1f9-;$@8PXJv)t0K5mlwWPz`qlBA0zjigADJdr2Te9VstCUmAL&B=mgu~_2ks69$`YylE3bRNDj_AriML>L>3hv$voE@%%AE^HKIoQNi6Y&ILoGtydK?{s%MoegSZL(--iQ-^F{Ipn2aGa;JO{80DMfC<g1!KR0el@WqypaBcg0R=3`0vPb10S}mKB7sba1jv-I9yY250BBG`%-@eOuM=bZs2VZq&z#@I5C~I(`wk0Imh%M)WI)&bMIa(3ijGA>7gn!ku@AtYtgEFK%z_*Cn!p_+za2V->iwiMk61;3P<{BpxUbPyM`N{KLgFnZ6OQ6AcumUg=C2_aBUK?Od$3-x7v$DxJicv0q6xMvHWgb<S#)$XNh7X`JFLN<RY`y(*o4FaEnlit#ca8oI0caKSWZP$&o~i~heU(~XaZLe5)!MOL7jCvOM1mBXP8bYa|RAKKm(=RYmlYn5y`AM%XUlxvc3!q8E8Y=$Fae&@htW>L}II2=8fMx0T$TjmyI>R2ETPQvPEQXPHF>v3*%E2d0p@1M6F%Z&aS#8$qgU*EL_(t3<a&_QQ(au3KK==8*7F_J~459r_=f7)<rtsKQ*#<bWH74B>&Rls{%pdV9qG28kC!Zr4>u#gGlb4>n1mwjYrodNPjIu*bUt~zJAR7)|;!ZDEl9?jPE(<o_p}!Irk#$*N`P|RBB^lkeFb^?5kU)VX}27M5<#}AMNGqv5%im)VSIuNN|pKF?)nm+xeFt`pfmtT~x?^K$1WZ0tcv1M3N>gi6v>I3pfxu5l7@pA@BeQ1OOB+5d{cjl7JMV7BrXn(OJ)>M0G@I^>LwQW>U&3$bzT~U8>pOk?<O8m>(CNDAG#+1JdHa1=f0aka!?X50=IIl&y<{4{nsQ7)9+ec{m*&&WtX7xv-16lR#^my_d0O2CHW4z$zkQVldLw`Iwj@<KpR5mPaWj=Ee+Nm=l9(nt{1yHN|xGR!pO-7prt_PB5X`{-lE)C4ABKYmd%PLidl|>-b%>j4$>+*X)w{*Exsm-2L)n$MB<j?!CA$E{BB<`}5cDt^c}*{J5X_pM1x!UG{VG`JZ2YbdT;qfA9DErAuCZt04~CHAjWWFFF|G$Jgw*-~Hv{7yBdJe)+uZ-uc~QKbI}{WAu&=!hi5d?#Js`b~`D#_whm?(7!o|bdjBV-QMq8cE5M<NeJILlyILn_JdKb!xtq#$C24NZpe+{b0^(%P{!YVa$9;sj#5VU<q!%j9ent_AQS#k`g<9>c_-x2eOwSa$@~6MN{8=(gYw@c+~1cEGIO~PItJ?=M+ZH|#ju%~mwadT-L_NH5g+uC|L*n12acb_Sa9#QPHm{i(_|8nKw%IdG;BQBco1RG2o%O(T2nC^2l5n=&J7?K`BX&S(Xli_9vclAeSn7RKj4D!D45VZnW=$-j9)aEaF@7ZR63nBF`+K57~jW;#6;<b%?Az!tUMUra`UK0Gh!dbFe-v6+ZIW$nM!nZtd0sZVc3LfNIFGm5D^+Icl}tGYe;zzUeG<m*0<i5IsV%YId9J|NZO*AZ|t6EdsS9Oa?NwHAgqlCF)k;k1j>p)iAx<MD<zc#+Os18)#~2+_j7k_`JLda<=>H+kzBPw0L1iIi+~D(;WJ6{@#FYjFG=LM(8c(_?jW60U{55)qs1Mjt13g?zvNNex_2Lvx>r@&6$jTYx<?S@_0WZ248b_U^pRm`<8*BD#!q^}c&n*iOLt`$<L1Vx+SlvqT_r(rm_O<jqO*C(R!#6>oeu+JAB`!33dANz@>m2|{SYbV|J`iDGdsM~deKG^hqEpm&O&6Kfl;`VC^WVRgp>iLk*M@HS+<e@1fT%pU;rE-k_n{YXfP7VvM^7?JtTsNQ_2p;Xt6p-7DFnCg&1+b83Pyq0RkAAO#`f!-Sd&~e>-}`VmU;Zv<fAL0l>LF00Y~o%Q>?F9*f|G*_aIk%8I@y5CRydc?Bu4bkANUhY*x4Dt|S=<XE9D62A;pl{)ySc@c{1C#!+EvA=}U&fSAXiVBV!Lo$Aq-ToI0;dVz`Sjft2B-^@nmz7f4J4{L}{mgDu;xCjIlA2(?(T0+!1_CM~P5O_?=J=?~(vs##2<5DQcp8K$tLft@{FvE$wOql{TG|Ho7UA{zPe|RnfI}Ih6`0m;_R#=B<wv1zfod%cN24kT$?J-631MiTw4Tt~0BE(?9}rkCj?l|J1YH2wAG0nwPV1<$Z+Dv{2LI>tfrl-gXI@*aiwPnZTm?#J8WBpQRsU^|RuoAuII9w<9y$c=6iH|woX|_Zl9nm*q^&8J0SVms(V(q~scE`0A$*`mTL~H~!M3);#Y#l%Z4;!|Ebfxp+CIw?TF`3OeP_l7S)*U@^CNfxd#uPLOi=>bos`dzZo)KWGFd(v(5?7PFzp}SFWb){6VU?<KapQ8=A*TO^T!n`3XCpJ<?4X_>(-X)o99WHBj!4Y7Q)l9xMP+5_ft%M9@qcO*;?nVDbtJ2?m8{d70=F%wPJ{A`5S-d3{}GGZd3S0iHAetV0>n5H)S*#V}idFOlGMtMnBO=t4cvXd&<y&DE8HmDB;fDg7_n{+s2GGSivF91wPS87{CImZKc9fLK?kRAr!Tl&%Nkw@%>NtqhiHBY3EOmq~x;f12BKkDJu8Wsmne3olvI#Szd}NJ(xVh-8NFGr9b++pxvnc>F3=ixZFCykPzJ3QmJ)l7<Z}`YpSaJ8ma+DU2#<nI6*FFw8Uxtk1d=Xm3)2jI1aqu-RTP0NSp6YIdr)4u1H<|9pJqr(d-^?-8P|E1tE(NSFS8_p>TD}PZbR&HZd1Ag}*xd`%-lwt5(%(NUpD%;0cf|RF)upEWHu&Prn%d6ZyAR!XSoP53<9-AB2CN)NdiD71Laywi#;Whz2ZucXo|0KN6Qp8$^hw*C0x$>J11?zdjm1Hh}sEU=pfA-v@GXrjC+Y#|`;=99ojw!+bS{cmVU#U}UmxjIheUo`w}Z(LR=LQAw3<&*};GAWGI|V^x;KYeW=T|9Vw*9JiDWt6hosj7Z|<k)GfZ_Wf<?3cNuO)rM8f0b*T=!@MmQ4JsM}sR)Fo6ftu_vNM#kU@<Mpt09co^p+Tz>!R-I-|p1N_NFLNKcKzPwEC})Z}5q@nS%y#=nC>017frcRIUjE45qXmL;t?o1R>mu{K(@m=;9=`RvB)NHfy+DTL?a-{5~ZU@QNQK?2p6X9{?#*#}Vi)RqMG0EE5>veM%!->ubX!`XYVT#nWis@W}+Gj4;GV?VG59KDEKjibnB3=6<qpmT6qcDzqh~{w=S@$(3>>no^<j57{=H{&cJ-KzOmoWm)0@=AS&|-A|+Is=pswMd%+F^5LG%`KyBxqF4sl%k~Odp$VA@&}(KY7<97ng3)<3&+pKauPr21jWMmy$#fk9A3(c&cZ!h|7V$nmQ$2B;7q>$2N!UlW)bbbwy7$!qTVSWYBEW9EBa)!zI_yxEN}#*eE-#*pNi*Ni*Hc11&ih6c_pX}ePjZ7#)-%QFo|WbxTN`H=r9t>%rU^_FA(MC22grIw^wvuEj8YNhA`VbLEKeF|y`6+R1keylo1bhg%5=F%x)50@lqM$87>$&1aVfRJ#`ek?#Nw9?BBsYwSa6-eh_~D-g0~bTf9wnVW002baWtO^nH4K<H(84Up9g%>bjK;*2};(*Gm{eNpTW}~%rF{M6y`w$V2jo@U;ga*cWZtRV)K!kC@iza=(V{u+oMS8mUZ5B`-u+=c?_V3sZudzZ4`$i@ZE7ITrEzEf&d)3N`gl6Kj1r29=_ZiCf^$+oSb&y3K`1`QT|U2Kms(`%a34=JbnhP7m{6&&G81XmQK_vd)sqKOz4HiM^~;K^6Q}w1E?2gV(g4@?T7gG>2qR|B3Jsh>#a^M4z>DE2VMs7hW;&QCw84w-cx(Pdl8)AM0CPwdwN%3qir}`nv5s(kmaUWoxz`1xk_vSc@qVfU08c4Ib7g_kjkeqQWW!%qD!qlrfg4NRiR-8#}PIz?M!=FFXt;#8L1aF>lY)MbCYv?bpD1Dv)v!~F{!o7b^^_4%)vt)G}&${(|^&R6R8zs*h~SfxU{$nL(7oOC$OW+=8uG0;=eit6WYWsS7#{f*oFu8^O-)5YXLoNFkQyVSogcmPKdL|>Q4p!Wf21ezy4izzaqE|8~;$B3jeg!J0eb{)mzULwpM7u0*#(?iJl*~ns^Q8=KwWst%Z)%3w{lTrxYSIS0hF3EZs-c6nH01YIilGzFgth8EF5_<hKATtFaQI_rn5AJ9yIp5Gp#u`$M(YoS->|vmIMv>)S)R)p1*5x55h|J>5^Zzk($a15SXl>UI`TKMq>6-QnC;C{?!vXmyv$_YQSuydQCnbYsZRwX`EgIFN8tIodG;_QhaVNh9#TX=^`eV%UR-hMz>ORSPf*A-SzBd#tFD#m+|yHvQ6s{<iz*<(M&g%ak|@4W%<Br`TTgWXOe}Bvi)x8%sv-3@E`;yjq#qzJl)ZgudpCf~)Bw@}c|UC^IMgNiPNs+f$DI?tAkRne%5jDLujp)-P~rdKEyGntljh0H-rucIVWx&R0m0i0M~tOzXBk3HfMFHTGE8+F*~sw~2IfFq=Fyi+U2AvA5U@8UQ=Ct94tB`5_bC3~PfcmbsT(WuCYfMZrw5wv-L_TP+^=bA0_N!PJWT%@velt3nxy4xI*|yQ|22YzNV!8?591m;plb8FlO@thpGbEk+-yoj#d{>}z<l*{L>;x<r8Ro#SfawrbMa(2{EongRO;R2Ok%*I%stc-w{Ztkm|aChfyq62b(ENQdn&pg;vf7<8t^!GK4hLJ0C4<qmKFU%M18zKr6epn@VwW=f6)!cK~*GJJQ^SSV`|Jp**|XZ3k-@z%5&;WVo??QQ!2?MqZ@nkmlEE%nnS=cR<wbp@+tNf{0uGD9LM-ufnID*19!Q#b7)4yR)Ung}9Wkv!$!Q|U2qOsmnT{>haH=hoSxMnaj1;(xREFe1*N^=o>w5i+avJsb_SxUCsS36CQ$nSK7t4Y0@0iMerd*;|dc00{GamSk*y=?JpHV&$$CAh9A3C=JoBi_vu0yh5R_Ug7UV>)DL{qptXE!{=1aH#-MmI45*5E)ukdL$h?x&FWVfirZAhek)KLT~Qn>?jmwt!wIATM!<^36C?qo@-4tBV(G{(FfUmZ&SgDhYILrhHVPPeREB~Use)iUe|Lui2*tDYVYyJW-k@NoPMuv%e#&&j#dre)I0EXRf;d`?)+<ZpoSJa5QP=La^b(SA=xM<wQLIGlwji+y4bhiVY?c(mlfh1Z>`~z>)lV6*3#t)2b`DRGm|&m<5edHyD^mJ@EVL*EOOm5FZmMr3Rd*^LCQn8wDQ{+9bbY1;cc8c^c4_w}D{AEsn(TuB(^lUPL!GnBDOygyIWw;*rbF6hBQ?HV13HSSGikmVHzRf7tzlFF)p*waLtDV5-RB*{P0$1~$jm0llJ`<rk6xTn73}Nu>A)PfJ^EjxkDADFO;k>Ru|zZm6PT}3o208aH1bsyPj+FK&^Q)651TO%WKXLa4{=85p**<7L8%PwxkF!L19K!#FRaWjJuvk98F}@dd(J9mGK61#bwnG>HMiT(bMf8TPDQ2OPPcDW!Az#kx;f2+4kT;D$GScnu7}&1Azl}4A!bN28cfc^0p0PFkGPNrZwSjrVDY?Ko;sgslLo<(m%2cK=;++sR;Xx<=&Ggj_?SGjYyjVH%jw6$+znbcn;Qoy5xY~~&nJ7)%`bpHO$nytq<`VII8D16C&0J+)*kBe!w~`93?veT0F2H=nXbj9hLtiN6ylC^t`M}}YR`and%8p+rUnCj-<A4v3Hr=fV$XeD?>Kl*VEbC~xsTlAanF5IL+CysE_7e?;s2|?Q-y=LrnF9^y)o(uMSwtks(a+ut%2T0xr{h0`jpp35EpQ6^C8}?al<)8Rq&F_lmrT0|4_tB3MnUY*_H9>0aLr;PO}#0NAVO~R0E&RDZfZO0I5bKO%2AGXNascSu4NK+1y+2za}Y7_TZSe7sIPpx4AG%H>|df2nW1EO}8V+Nt*I^VMuj6=&=FoAu4=^_R$LEYxl*#NQDJFLM6W)LsT%4vHOH>9v5QdjAp#Q0HwB9;;Em{B#nYan$TgOwvsjSGDeT=UZ0$(6(gJ6B0A9HabrIQ=rMsz;x&py-T2<et*5v(A953@twUyKx3Kn7B2t<<fBKC^cH!n!G>QebssZp-KvRh=kcPqUKR)x1{tUdC2LnC=|4=L-Fk7V__1Te@HkpKw{T_jn=9tgDKev(-o9n_hE%N9%H5jes$=U0Zs-z#W11;oM8w<es+@!DTLk-;ki7$WXXO%$JLE7G|YWW5Lw-4^hiC=JFAGN!v!5&`k-s-%~eym2}M29+L+K>nDJ)H-2ngF32iISGidla#fx*V+GN2M9asFytAWB!~n1vZ|z_)x(>j7~yBj#?UyL^oPRpqzxRDELQ7-w?(;;zmd}do40I|D)-`>)3If;Bim~Ed785IM4!Y38k@J`9KT=1#hDA9fjb{y)1;vj#qT!n^t3%P#N_??trgQ+Fu=OH9QiBDOGfUxhF-a63Lcg&=wOWCa7aN8ax1Sy!*?OkPGkY0TJr!In)NwCet!PZ+yn$Tf<2}RptqPh|xHu@PhI-0^P;5G=~}iJwV_-KW#Mh8R=cm&!z9T<^^u}X6%aSfN-F?A=DiH{&N5qnXi+TA~$Ar^<!c{P{Tx7Q%Zl&uBk?xa;71PZ6q4ys<rwjNF!{tB@P-KAJ+0B452oVdR^>@8nCaV<&(+XFm=3tCXB0)<TLF$3x&57%*PsTjoYz(bBQ2`PD2A=3B+D7n+WAvPC-ngXqEl=UhuCyx{so|AI^w2(^I<m7SD-b32NF&8MEg?6Cvn6VB!Uf7lJclX>up}R9CJYxvJ`95RNUrW<fY#oKz_#z&pAEGqbBX{9?A1ejTu#(Xl&UFoNnvXjB546o6OVP4tk0>_iTUEp!mN$E<%7cXO>s-orA9QD#5+D9iv!B)t!>=*xjNL4#)HwJR*8=$!v!sJ9!r5d|v+jg4g@vgIi5Ma)E*NdHlbBa;z{oY$>qWu5>a^MIwUgrb2y@&)8c)$%Z9TAPV@NCUpHjrn0dFPI0bE)AzHt#cr27$Dx|(Zv_<5>@s|Nb3h(Sw{i72HNHfElI(=kJbb?G3KtIlF7h6!-JW}rl~Z%P7(lZpKG&UHU%l`B!U)aMgy|Y4I5No;QjAhKcC5vSj02l{t|PRe}n`@*?Y-~-^V)_4!jJO{GjJ;Di^ahJ#+`S*L%ns?=}W3w8{)_;>-8+cj_~%&zvbzS>RR?<Iq&uM->qtv`YYtYF8jbI}*}!!LasB%f*b2qJ4*(3k=#BLc)xJ87CN9QdHxxWF|43UMsl|j@d;C%-6yrl?K&EosY~O9&h+NhMf+(qfa)*lg>=nzX0^SDY2cs*fhVWHpfNMMKwMSc1f@5FZYt&w{6R$Hw1y>i`{OdvD@TWcQw^oYA3r4Pc^E!w=u%31*$$}H*pZjR}vv`fCcF;@gU8&u-)hRl-pXf-5m<_GME?*Ar9XStO;f<cesK^N6IFzH6k%CpXqN>o@07v8N_VT%Zb>K2X^P(hUFEw3$4dwv%i?^{vXC7fNXE25mJ65RZ)rdQ!JI%GTOCIEm=Dah71vHm%XT)1klY-rh5`paH>UlykYF>?VO<J`Go7Y@`1*k<HZOTf3hEWzI71Dp9nxAZOpn9C`k%!TrXNJj#sixys;`VexW{jqdtltOrO4zhz;fth-wCUhz(Gp3Ywweu+<qUD0%LU#u~^76g_>B-kinA|4n`KDkJb9_`8&$UmEvb&q$#Vz0LAePnL3TMR_pt-Z<*Xj1p`&)31jZFG4E{js~-N+f5ko-JZse#qe)!Y1407WEp{p{Lylaf}`<hNgW}3p;tyP<6}U`8xO1hLF6hy(oQ@_8AuMKqR>1UboI=X>sNy1YUrf`*kH<EJjBH7WUEO|tU3AmPr;C%JMBa1t8=XKf_=r=rMi7tgMbX@wk$5-a`pFjZ!)|F2Y_Z6P@{0>M6cvaoa9pmcRI;f<2m`69bkBzn_Vf3fFKBkR`+WVCi-`pwWek58ksf#?<tF>Bpuj;oC%3E1{^m(@G2ODb(nt^t!@W1!ANP^5Y)oo<9D?j%cDD0T;V^TW=%%1CFKezS?YVWjvFOFW!;O3ju6H102C{zoR2Q{RXSwmGpJtoTenE_YX;hp!)@7(#yMlzSe(ucV*B@`eSq(dUhRLZdd`&mNF`8{DB04G`fNsD20jDM0PT+m%PCVMFd(e1TBMwgEVUoQ!;QGBbtNId(|-XkzETJ6pC|#Dz+uaxz(g^|A#+=&g?z{D{rEafy79C|qW+m!3XmlOcL6xIb5NmjN&l5z8~~j#IfVsmdd^x(aARz$nW83-Y0mIPZWJNvrNh>Bm59O$IJX!M*>S>aQ?pDquFQNha}K?*hKTzC(=;t1pVdeB<3u2W#_`jd>PC@UbKqtMKYS;K4=Ekf4ek7!;U)G4qf)k5d#n0GtV*ED-DtrTwiu_i0Za_}7oVwu0F(ZGS5XZs>PwEsH*3l$8i033FsLF^P*R~YmUf`~8Zf&*0{L7*ilXz|SSBV0Hh=6zXebMLLqQYcRYUFV*6}2fI^RqR5a`oSWE4h)7epm~au-n_)Q&K7I~t-7fba<SsJ{d#0ET1Pwl4sI?YG@o8aXO6L5P@&%*4!3XYiQzTjR_AdD$rIZ%x2^?M)^IA;4CHG88r%>YCYHkCRz=#h_qO>J$Ej2_iUm+G=lk3MrBjYU>Dy=Mk)Y4*#*+{O+x5ChCdwkTm)Gk#N5-8^OGGNIj~^fAghkqm0;P8_0YS5hsiv>0c~B!9fC*DNlBi2G@xsA#Vc8D!Oi@Kpp0EU0;t2r$ftd%r)@~h50R(1rMZUa*Rf^Xk<&M^MR!A+q9>K<%La))%r)-b~1xoZ~*2D?b8nqywaX<<UHy;7$&&cy5sCRGU>7bN>s4cE#Q(FHt?WsrPy!OeO09^EM+ECo0tAO6M@W3<LA23vN}fXpei=w<!)R3(y~8ch2r680bW8j2FKqLwl?HHmGya9gX%b|7g4!PUy?e(JvqF74Q>bI9aCpVKn_2A8=6A>`-<{s1U(3eVFUm4{My}}vJlzpgt3wATMV5+Bo<L`sF%HzctXsUXndV~Gnf+C6lN`kaUKoD&WA&UE}^!lM+k(KUJEcWb)Avsq35cbtnHo0aFeYia>-kGDz-*=)Y2GTC<i!~p8*8HQ4|zc1$D#F)_{pDW`Y&$s#0XJhqHs?Qu2S$OM=YXG2Gk*0t)sUfMD*~+{-TS@I|!!ho|K^sDjE#ZL?ezAZ<A??pdHuxN6vWT=E_+_VR06)}#xWSs|(2L1)eNl@Q#LY))FjqEm1T(b^y8vk@*NtK&%+O_$MR2ZHdOBVrzZc&QI@=fAy2*+|{t3&hfzx9ZXrd@S$yj*Bq$tF+_h=2g~lU?EDgG2>wbUzuAyxaP@L6&^9GI)&{%%S%DV7GpLOc9eVi)rp*vLwD^d6&sC2WMy|Gqf+sSFG(c7r*ee}7<y*_gC1cIS-aH({UruZZS2+%B(kYBEZapgR`knX+n)JDx9-|Lj~UPmh|xmnub2bJYeB>VDrTASE17GmZKV6^aJy<BWl8EAbyo2I&#6@A5L9@8gH=;`ND+9uCvBC+ky`CL{ybuFIa2l#H1MdApl5u*{Cxi)_DHO-MsuXN3Oxc5%*L`-MEFYm$oEK}pcScHO(T#zs}|!{ICoL{&&QYjXyM}b@_C-=6lWGTwa01!E2l;a9Z{(ss43e(;zgl1b<##{17&*+LzgpCN*c;SUda_{U;&aid%`<sYXLS-ul6_KZi(+EA&5lJWnqc(ZVOpFa9`@ec*P@z$MwQ=RjYOC7{7*EYIon@S>V!>7kLvBL-F7m##%%2ak$gtD|~iqi)>Ky)ui6{OyShF6kC&f>?wzo2q{_TKouz9h{UD3y;~SETqS6p^WWQbsRW#gg(R<x_tA@yz)|g?12&Y3OI~t4ydagP!blJmx{E#+O;PD#_bZnV{sQX-FXqepg28t{Se+>W2HmZHFU4zQsF(+Dm10iZdB0ZcOKzAd980W-$?vj<RafMnb)^Pd$Lr$oj0`!xE{iFC2h9DUP|g&ycj->Ri_G#}9?P~DJ=i<k1O(CqqD&OmM}uPJN1nfSKrWYTSk3yv^#xR);pxKg07wr_fb<ShDR{9gFQ}L0mDX^bY0(~o)0FX9^r9ZPMyNIz*)n1AK|Zl%WEivu)fU#!bzak~G+)<~^Cylq)u8v(+lO+^;CgzMz>}ENuj^?`;9OC*u}G}<Px-@C4RR4!wHe%!Z<kpx2BZ~zSwc;Np%ymdwmBpfzTApDRO5plg3vwrZjxHc?KPhrRcvR}5C6*(ec+Gi5Y}5h%Mu{iq@P#VCIKwWwi;yBR<~w$(LbP6QC_B&)eH3Q3HRe<@$0P3JEQ!QQK>CIs2)irLlcfz__iZpN+|SnFTqc?TH+7a!J82_%6(9`WhUBqAC0|t3NRp)L_-27Bg07{bH$vVJVORjte6h5<lft-j9kD$@__gf-KBie(mmfqrw4b*IjHfutG`M1fg{`!Tz^0}EiEr7^VMVg(X6^19==$JO;iJK!Uo$}0sl%RSUVi*@=YDeqLbIDoft&Q+zB;&)F0#!-Ln+6s!X1Py3MTN?mJpRnkid$VD{^(({$`s@5xij{VO|pYMxBL?nKfGUaC}dV33KzLK$i-Fq4Dp-@<GSA=jDb?TDsvc!7(z3ywPxQuOjZl!W2dSO|(wj`b=5!LV2I`f@{kN1uzw=L~MM7=tz*;(0%S`$;^_j?zt@6rR7gCFODfjT#CmuOeg3;&q<@G<5B0477?>>H%ifasyKkG+q(*E`E>9#Xq8yt(hQ7a&mF1ORGg5h;DM*xgj9E#!u@)kgJfXmk8_SRK(sBofg~{?K5$1{Z}D0HB`FX5N?jXic!EsP~LM);tQP10^=OV{xe1*PqDLP?bUq}+&U6-r<RNGKH13qiH78{o`ZP4E+C8nu)Nx4;;xdNf+pX*)CTW3?g+J&xuCpy-$(_d5^z_xc7YF!M&)ya=qS7ljY%+<qkqU-5fsxRyNU9;%<@-9)17`R7xPF+0esNXxgDR3<MjLhEgFT;BKz9%supFyXUt-z!9zWQzJ?9ov{E@o=Dma@MgY?-<?(9|vK)n1!X0R&%{y~<+7fjx)x6!bDF81su&7=)w)%{fm_Ho?0GHBGv6z4TkZcu(!oH=g&GAiyHwCP)E@9x$8Kyp;V;jg^9LNc0f(Ha*`lIi9<7xd$Y3xBoJ)`^j`Vkf&NG}C8S<-s*VM%DCqT0Fw)4g%E{XQ#AJnY3SwqwUMCn-5Y??j<!$ubm&kE<+j3ncDo#OdCG0ZM9L>%bofAFCR5=+ByAv&2(NQ>0GN(8I}R>)wZM@c_Ks<8DaoWK)G_EZ<{M@YM$OekmU|o5Uqk_DiT12SqpHd$AWalN=J<$ZkiP;^QOo(XB9-fM_Af+RFI^>dz2gqX6$uXsH@ODZm{si-!%NLI9yozJ2f!Oa%}*OKK+v-0D0o{a)-?yIuxtIVN725ae8gXk6IOpfEa~El76{*DRzfM}-t;kh<16&XAh|9b4Ki-bZ_iZGkanqf-YP2?ErbIZ~<J!up*ANccOsv;sMW9+wtlfgv<kLLo#1Wk_0bVmA8waw__ecPv4O#l!VVdOH^{p4MGrCGCPZz1vX?6=tNotL@!OxJG83(4Pwl=sO4^9l3XR5isYN2Nj!5oD9U1$L9Cck5Ff{#7UqPENzY^Y%9~7Ftvx9=AZ}Gom=Fef9>a(_#=(oj1poJo6)LO=41ulh<d_!;1&tK6`-e@C<i62$Os7r$9s`%6(|Eb)DxUoEC1KP9^~|_5|l-@4(Jiu4O;E;D}MaOulRYCGK2w%J#+@tQvYLViz^^;Ka$=%z~}?A7nz#V2|)cTMvJhW%qA4jrTQ^@h(jxJ9E*f61Xjq(kP?t%l4A#(1^Ra+$&}g5re49H3g8te(koz+pc7NDys*2eeNe<2?;(Dh2p3`d7A^MS%`6L;1`sUIxsm*suPR6)ql2+^-kvFYJNAia^z4HbH8_waohgE5F5NZ_b!OZjpbl054)5ymN@0?6N**32u2s(cn#Qvm{RMmXj)pOW-W<hV;g+MaEtA}Qihj}cT|*M5F|MuGJrOLtVI`8L`9aBE+}4+XX#1<eQZ&UIvdoivkydNX*njB4*ElW*^JnB)1EpI$6C#amGB!^kruLv!w)|5jYU}ug()DRG*w0Z>%}AFL(bPLcHMZ#^ePqlwdKQb49tD-!+w11t*dxDGa(Iv?eE(rOA}@eJgHIPO7usImxA{l6#~)^DZk96hOKE$WoZjzLhS7CCWl~wN0zF1oc6Nz|I5E;Tdz^Y=(Di_zCVrN3q~(B9Pe}+D`jt<$5Qn6$&1&J1Z7o#Br;lKr_k=zrLRpHj?tm}!6-$&$9<-x~TK`xkSNJ)o8j2pF5w+W|)7qMRNp~w`PJBk_a{$-9%@OoFk%VAI`;cSnfjy&8aQ`@djj@qHn8z5Vg$-h}DX9QpFB1)Nmt9d0MzX^#Sn*L{rG`LfR~HG+h}~yHL{Dh&;r*Dq{w}4k(E>+8f7cgoQ_-EN0zxT+to@WhvI7vmu+&&o`8qDND?GxXMo59GkuYcRosjBYp}8Ed>6Ja4b=lKM4B5QTI>F_wJ-BOr7Ko9)P#FrpIYT^cWTgy3w8iYq`<3S))R_;F4cL^#!k~6i+i$D(U{NQUoc^2vpbd^s>iOWbz%4u{qpK_%O+Tm5FbtI9kB(acpVArWIlG6P+SuewDSOY<Qfip363?F1bw?X7@)g$oN_wcX_dc-6gH4C9`<pML#W}qme>Pn}NErg5qN$*Z=G9>|k{+VS3k#Dsp>&})+dlZ&5&yiQL#5%?1g+QQB@kq>X6lh9-Vt2rJMReaf*46$rKe{*AIfz7C*VsCC}2GzmfZu_tC71h`}0N$3kHzW@C2M$zF~1kH{(ov(52H&CUO)t`7zlkPvnEZnP;{rO|>s(%g;QIKNau(BW@jL)Sd%W<k<7UJM<)JpWKmHk&H@2g?i?Li@vtdec+rg@dQocKPWEhblZYN`t@xOg<hpf=s_h@9XxheNvwY#!`w~+R@~Mu?piS-L^bU^0i@FvBB<3PN~J55Ci`0L%sI!9<WQ$P-sTUDAQm~9KhS8md2g;9$Q)&pzrC(_@tXulN6mI9rexR1=<tlogU$>7Y&>lbgcDu>6M;4!&sVr3N(Q#p>w6bwxFOCTnf<5N7C;4-UuWZk`o?qjrPmpI`*SVJxnf!i58CAiyal4&plU%}*6Zbh*B%7(%8vfjakg9b(6fQxaX-`GGsi#-a7VHn{tlYGJfHhdV@`aukW#>R3T%+Z6hF3effXBywd(C;LQzdgoKWiB%eX@*y5_?tR6mu40+d3}Z9vRZ5+~b(lx&M)t2vB3t0C}pvKW(|kHDIR*R%OfWq~7d76UNm(&y$M2upb&$+Q|6$~tG(Guc4{I0{J`LM3!UtX#LoV0<KJn;<-sOE}DOl?6XpECjG)-Iv)cSEJ$ptp%7&bh4{0xBX3duq`UxhJ@g?$pkrGpp%;0Y`M$rfh(`v=7BN{w<hLv<L0w#nG~)=Dk;Sh@~TcI4pD9b=p_#$3y5*mz(lWvCMr;Ucc^X6Ee(rUe*mp$J2t9FE@2d~)aWNByYQe^*_ybaptgrW-03qECT#qU0__*}NJc^jcGl6GHq}u1CFcFhqWeNY<M*pAy{QoQ2#}3K3dP*vxqLh)S5);y_Vxh4s%sGedj{6Ik{G=*8&6*-r2PK~7r3=srKpc+jvZb_;bW$Z(U)?{tPTP^md8R67WecR74I_WNO3oso4+y<*mqqZ9~OTg3%dn4+AB&-POW9-%_@wPXppj{-DONU*9HSWm&$g<0|htmMS~WkGE({n3g&=loF5|4e|5EI;<SVO3cR<NQ~Z#~NT3fDo;sx7%Lzs2ylfnp<G>u5*zPBUn`fDGpNurBDRV-0VK-7bH{5O%E#X}k_-y2cw<-zh00(wyR`-Be`FP<S&vWp2Dq%{&s{ASVC9{@$J7czra`Pk3`&}{LxOB+7GJMPbaDYdY4c)x-D|35z>O#A|nPvQnLNeiQfF~>=Dc|p~!|=CmL-+m%ZP^uY`tBy%Wk|4SK}2N2{A(H|Pksv=c+e^0^UlB)D1e6dg8fy_A{3~+k{%zUzQF}IH~2;um=lX7<f8P$cD6oeOgZ0jO_T(xLw~BtO}eVG{;^p7Dl^j|MpZ1yU)Jb$n}%K1<W{_kQo~6Tf5U!1v_f<COTvw&97_{+HT@;bNuF;$#F#wnqLAwmh23z9vlGRskZ!o3Lp(*+fof;~oENHRQU?GW%q?$!-v*YgW_QN{NiblrCS#1UajRt~1jK47qTH{n#>q0{kC)1C$~bTwc;arx&58lQ!<jg{qrytYhbiQg(3n<(x#<gmLB(Sc^#+_WU@Jh~W+B2kLyQfqM=Q!B|2dEDc(|4;c<k|NX<?sg_=)RvBM(Uaghe~2W(Z|OVVW<eCITrFI%)*L<cmWKS?h$D&P6zzPeO`F0G(nqC_F2mRSDMB4Fy=UZWvcPDV@sdXPEe7%5TB4(BomfpxZEtaS+kTYH~#rd)yX=p7-Gbb!L*87*9ccPROTw#YDM-a*}bykc3O=&2TOSkcp~9P{;~F3!Iz*QfddhajoFsApBWwb_(L10)8^I4KgeZL&RWn|JCSPwT;PNj+kqGMkDyv3I%Gnf_yGG&IF5U-@e7j3fj~~cuDhwf(<iOzKV1#{JtfYr<^bKAm@6FU{Ecvqu=~H{Q?&;rjLVNT<o8wWP&B=1XEnS1iJjLCJ}Z4Nv(RSZ6SPc`;ciH1^aguG;4^h`vFZYBoua}RA#=3vWATiA0Pj@WY&z++Nb|b6G}gnhd@c9kQ}#e@wwQsQd6(p^3qb)$zzEV%Ig#|B7NN0k{|+vcsn*m%63)l$&ZT!;81sY27-vZlUd97>@2t$by$_5?C{C!_w8_l&W}yG*5Hh%qoMzo=2e9^U;(dk-RTdJsnDn@<c9O{G!>OPaToS1TCf6eUcq0%<5_$KIU&|RcPvhIvXq)PTXO1~LzW+aYRat1N`?W51wiv|fj~}J&rr)9Q)0;IgUlNuPR^~E6>2~g>f?lmFM&9L@?I?2^N+C3M)s^?*ug{umcA(N$=8oKXQ6~#?IO$e5ANmtxdX(E6+^LPG2223bpzz-OuI_*wA!gl8$32nNaV^ePKH?yi7v)-Lj|Yo3o5(CtBzJMD{h%*A`F#l`H?~UIFcD1VSeT-{t+<f#YqxKZN!=g4E*Ap1nCW9Ihy&F4~c?jiARzG+Tsfrs0}L+!x%snZB94Y>H6U^qj!)Fp1zN6)f&ZX$ly{yTeNczJI(F8x_}yidpqROZUxJ6wF-cy5>8r?5CP18J;8a%$O#9i<e}7dufWp~mMqlS<{8URz)K)4HCdy>>|W&*`1VwLwEQuzuO+Q4jL`hk*srz7sQx0TuU7+B!c)=p^~yuMN~fWtSFtRjXKVvgm{&unR6F3M1W&wO;gelo3CYed>3&;w`(e6WYh6*Cz}+6@eLp9L>sJb9kDARoCc|0<a~k8+*fM~6;^7pB23EYWnUxFhFE&B7$K44ruqEz+uyS&^JwCcu;YF}Ytk0IXOG~+Gq>k3d*B-GNVci~sbZv6u%$}Xi3ZzL=c+DTQR_HcGhfuTvKr~9?B=X*-Hy$Mw#%7C+3W;d6)MhL<QnSr_)Q9;yalapfLmIvcO^je&)qmJ4xJGuYL~X4`3}f^S4;c#70+taOlQ+_CMy|D-kRoJl2azTQ#Er%ub4vmUT|wZ&6OA?4wVN8B0>giHkU;R&CBSkW@J)sTknMGubqFbUh@xV@h(IhnK@acYqRSQv!)gMsF0WtdQobA?XdJVS$MRSERt~g*&otdUvCO{+KIh#r47Vy+B8xr`0fM-Ku5+gDD&Qj=_^Xqrc3T$1pHWq1oJ*q}m+fJ5n-{qRUI3SoDnQuKTq@XpsnvWRFyV;&=f=Z+7WPnrr$@eWqkBjkbnZ8iWbaDcE}~iT<}i@R)%al(h<8%$H*kg^hVFUsh&<O2x2S4mk);t8!(}K~7R@sT%C+Relp;?B76E$i!UH%HOL-RjbZZfwm+5H*(6I#W+%Iz$wZF&RJQ<}Y(^3+RkunD8f*uZ1?B?jVSQ*|-O{{qh^2xBh6wT69Z>P>tkXl>wawW>?HlXXhf9(--h)CUXw5x8g%CTc{?QNH#@KPMUl;7Xn&1b|BHQw{3jwL~ZFL$c@rc|ru%BPC=v3pIs8E<a~BR~W5jm{Z5O#pryND$Qo>ZS^+XkZ~X{TE6LJ%;X~vQ;q+z=Hr5zINwuj`%!wU$Gw0%B5@XRaBeV19I!ONMSJP7H*3<jj_K1wgZ~<yXE&?I0XL5U(9O8EdCu6au0coQ#R><eW^f_di*^eV9}9x%mR-S;d5F^shnlEhGc7aYNQ17g_W<hhod`8G%OFfVly$0JzZVkF=Zpr=VeKJZ*UZxdjhrTIMr4M;_UlMbgrzDh4Iwh9!OHHDNG+17hqr%)fyPOKrtc&YgKG-#7PXfhQfdCs+0A-`R~gFw+&*7MA-{4FD5rlChL`(pn?`K7xA7p)XyV@C3XWA;Z>oR0z<V$To=56#VBdF#J-<XO%UP4uV|VBZf-Iip^nTip^A_38589L!|ccR{VD1%s)%0BZ3(ETt)|b?TY3g|kh|BBc`F;sVp8&gtbFz1m>XIxsVMK;XqbTP$EwZ{C&;06{isWG!Ze|vhwA8Y@BG~fCeIQg_b$Frcffhy&#B`GWIOWDnk-`i&%v>JgEH^;5&)6vNEZ@T<Oy1)kQk#`+?@fU)7&^2>Ja_T9pQiatqVs6T2o_~vtKe;%S;=fGL4WTJEKt7sy#`A{lE{;G>%~IUa~SR@wZP;ZtusMJy4D=?U?Q}(9S4YYr`AaxdaW(bsm}O=FBuAztq+y9Xo#mwU5`pAFSA(yf<-UfmKyRnUxzkS*Ckg_|JLfEWg|7@pOd`x0jh&vu<u}*1-tluR*Q$zl(&(ueMm(ktF5waAbCw)VE?>n<&k=#0^H+Q5WaudY>p7a|%TEh7$&XDUCgjtj7KC*%7JmxYUJ!FB>WXR>`AZH;oD`?s(q)Hf{FKcR!!4`Pxe~taWL~KrvwE8|hpaQl^0%wN1Se0^AS4D*|Q`qyI!B*5ZE>TDFH`&gcmal!{$aBhLl)1ekTf!HgX8WzFoVfy)y}JBlk@4kMGCX7zd`V5&=$g%393p8Ew$WTc*=Xl%m9CtbB!GbZwKO&hD{Jl}MS`7%-uW9(KweXvu9az8JKe8_~yrM=j-ntn8Px{Ze@`Ez7xhD8#}Kl^A+GTr@hhYx5$j@xjWXC6P2q=lS}_Y#rpPLM|P@i_y&!hD|d0IIrL&XkV?<_tR%29fX0Uo(>$2sEe6eJzINq-9i(<W)G;l9m2Ay1Rqe2^0ODdJQbAQ)pYUMa=UfH~KF*JqnTk?^9DGrNYpLtqaJk1SnnDZmKPbLmZ1?-OjpKps3W;284PZ(3UtRL@PbtDl>-5d_P0n1EiJ3-_QsS!~ELpn?W9hPNIXI>GyG4QpevUN%TOJxV0RZP?7)PtwSwzaF;%|5f6lV|8grgp9^<|<iRyMBjl6i14&9jE+_C3a6+lY7r2REDni;-5ztfC6$qo(J49Lv$jVV{q>mJtkY@h|^?7}Sxi1h)V#~n5*oZUkGzT8dRLp4IR5PSnlxNKE%DJCWQg1!!djuuW$CcEcCzus=p`oKoz&Aj&NU3UuWe1)o`$DA9?8scSGwPniMigdWek);Di=WCP%UJ=L(&hMMtqzSph#+J&LmXKq=d-FJJ?~|=B!FR6NLhi!f-0h@5UvLS!oMg7=%^qZo3P^n(R;$9Z;gHL39l^y4jZshB#|v$50u>kVwb72-lK@H=P<Ej@mdz$7*nZi4vkNyByc`NX4G4^sB@b_KeNJr$H{RFzt2LK@7W~dhdbxu1Y6S@VqZZ9ZAmj%l@K*)xsx0VG-?gVze<JUSI0tXj8F-04eAupfC}rG;*irilOSyUWZXnV47(0Adm#_H!{Ix|LV|m+1=CYX5Jur_azsyn8@qeu@P`9nHQ1^Kn9hFJrgYbhQN_)-ssR)5AnD~JAtr~fB8`rr60BD`#JHjQ1*z$v35_65HMOfBvmv(B=?|wt-XD!*lvkje>fYpx8!F=xHoWVmREL=v18=tDKygyewjt@I1>oS_Wm3IEqKiwbM4L8vzYcLjB*L<DSa-`yCSyZ@F<0%%r|iKs6blU5DoOA27w#6j&HJg!RAXU~HRX^0_@1m+IsA6^8|rTrARXmC)-Rl>wBQyIq766xj!dftB>9n$xUAbF5}GCuD`JE4UmPGZ-3*4s@@k-b8xcssFoCfJK*`nW8Y^dz&W1ie{N3MjPt?)V3gIpUTYnTAD)%7o*_KD;`>L_*K`3O~$rE;kl3aK#C06b`b_~0ZO8>k%Bf0Q(Q8h6q^gC{fMU)hSul%F%)mOaECWCW*8W|EwB)r$z@)d%r9XjlxIJ%hw8^}8r7(AYYvPT1XJ5!s))Y^eUo^+O`q!7c;DPi}d1(<W;_{S!`NFX4RHZlo7t_BwNLcHp<S9Yk|wam5!k(=xZFj~L24}ZSZ-Zuk>Qlh*43K*{dzs<>NYJ09bT##m@1t<<3ALi1`D<I8}pLz96S91$e20yOvM%aXwAW%j6wgJC4te1!YdHpP|`AK9#K&LKPk$X!@c}0J!Z}nU41MNM4Qv?z|Fw{7$!4t0(NRsNbnhStUC`n-^Umsi{K@A6CXi1IB+mB5Fd5a}Y*GdQzNJ#H-$fU~V6M`91UbDIX9GT_#b!2BF1jSNLv=y=*S?Ib#jxAaN%waj@Dq`h`T;o+&Eoy-f7186cyID?>Wh)<Bu?hVnW$Bh$SdMM>a#FRv7;P6tnvZ#CfyFInMB+wxl_nKLuTBTw6<tMXMIYyRdTQGvQttG+xe-bBgm{d!dUG;hoFLzFkW~mojj7FLEa-VO_xag~L4{%E?iSEUOspEGMg*i%So=H3ny7S~L_MW4l><+F<|LMKq#j-`z>vS2h>N=%QJXpdqmhxPHrYhZVlNw;vdUah)*`7w#<yjpH7Vax2fCHPO|*fmS=Nb8`u~oWq{%u-X>8|<Z$l+&tvf{+bVG2&fp!D-Gq-Y$c4zp8)2*adL92y=IJ8rsQCcq2%1bdN{xnk_eq(A>iE3Ld2P)QbdTjW)nra>IvnlmBMrQt~+gGnhMJpsU@Kk64>Fw0U-c3sfxK+0P_+Chjpq7aMPciD1D5jy;*?7__Vbi!>0xPQIT=+0I(ZnjaoNY4*2h|r|++p45qkDX#djG@`E`#SO3iJQ4s1G&8=tawW)r9qUuf0v{4f1EZDNFR}!A#1+#L2#LizxY9b+eLB58N1Na9tWGk)XjZMfP3xU93qn12uae5}3Ja7vT>Ar0t~!n@k0&FRT3SxdRpA%;5D=Xq110n<e1nN^eTaZTnfhr>F#m%?g3%g+<7UDyw+t8hyGw(80kY<ojn%r_Vsaxow`avh#^RU;d|m+Qs+;*CT&Bp=QRX;QvSI3kzfqkRWA?3&Xt8D1hr`lC<CIo(*Llcf*hV4dcmN%y#&g*0;<2bpFM_L@&MreOD&X*{zs3Vu%PttWUh8ts-~4b&1b~Fb;A(0R`I{u-5mE^gR7nuUPd^33+w<^YnNaO1^}#^#3Lf4CQ!^Nqkfs1G%3+6~{Dn^no${^GIB`ZpOkD=3|S9yZA(FR-p`p)E$$eI|mB|(bwofdV1%T1?|y0Rn5oP<Sc&2Pf7gkqBYas1U5kwyYdVVY~EBWmr3dnAJZ4Ih=&^vy<mL?DoxexT**b&!0`r^5KA5e3(~$GUW9(Sm(@H*=6Na@49BuL)TenGr(d<}E&Ft52sIc*32vE!Xy7}L3&fIT;5-ZGcHTIZ>!x;8u5vu>6?z)_wq*Xu-?}d20ZL=dFZ5ChAZ@q|OAA2V3HENCJpY4sMj!8k$1@EG+pz~7aSk#4q*$dhFnGiw%k*3tw0_7O`2aB)*QrwqnMmrsM*UxulVn2TY@s&#@m(a2Q@<Xy`MBO;<`33~&MH~65r+;M?`x*^0SP>kYcS(0G3HDYvIzhFt|DdMGlEMT<ldgpk$)2bx0?=&<Z*%P^{Qlba@4CPjUSQ|ALloiNE14T?D#5JI{iAmY|mQilEGXF_^xHs0%+^%LaI4aL~Y&ZSA{aSJ_=uD5EtyL=vPKDS$#P}%lh}*M>zvUYW_gDgA9ig06@w4Wc;_dLJ6E-lc^UYQV?MV&h$XM!e=EEAyNE%$JDSdmr&yGEiiRv3C?!QgaPQt-~Zu9^Fa3kr&*v4ZW`yEd1-aAssWYo?ber|Kgjj~M0pLdN8d}$HzztZXJ5kZmtzN!s($zCERh`1eP2+zI)bRLvQ^%_jVw4fCr?hRW9G=anuxmJoQeXbcooXo_j6eTz7|DJV9(^qg#86z1fz<0J=RC&C*Iu#4n#FDo}?c)AaFshLTPj=(m3zr61EAmwXVHRAanykF+)vt#XoL>OAjOFxUEm?+|?~x81J~6D&liO5eN)CA?B-yFOBxju)2^4Fqr<M3|I)=i4=ub0!%kbiYcXH*-n}|!qs?)MKdTaJ_PwAXeYsC)dvg<cpF?)>Wk<l;kIYV^nFZrzDEzj!pWD92GqcXMX$iEF_tqAK(~gvI=0z+|InL*Q97Y<hUl)dl7HEcweW{7>`?E1>%dPHdu=k9Zi5H|2QyA8LzyKJn-ZvprdIaN)+sEQG$(PTyP7+vLX{AjyEf5DjG>BrVPg5A;U&bSS<AZHtluth+>i?W7A3K>HeRJ`8HjLNdZzg9?}a=N4s(RZuyK+Az$1^yQ30|>&IA3AS^E9c<v8s#YT%%Tx2f|L%Pap~IXDaT6lxegmRO2H4R~I2gH_<egqd4uPA@kvlGe}j;&2d-LE}WqdD!)o@)3stM*T$5_`9rr-LuMgu3L^m$e1d8^7xTY9rJx^0(M9T0Inkw>#}x9BXR*}W5m31_o<SpP<N#?C`s78%ZRJ1HuUKV&L!iSe`^PY^BLuqThS{}sM>1YHVsLUh~_t^(c7Y@1keY}r&ytPrm8-a?21D|L#{4|pxli5lc$Dq0y&XyDM16>uA!SA%D)Hw+JVG$EW&w~SyGQ!W<_b>@WCL_!L>Rk$(as_?z1lg2i_3Wp!R8w!DXjmQ=?e#F3z!bWY4C4{Xu{LuK?m~-AS^6(}Zcj<ENtlcT{L9Dfn|jd!j&uZsb4=sr>>5jTIME2s0CQ=HERaVz6r5k#)r}N<)g!2OFReebeC(d&RxfRNSbj{qccPmVD9c%wvc`C0RR!@2_1Z&yFoccf~;S;gFivMN!vpNacGB7rkW6$O;rL!{5+Q^Rl{H%$Szaq2I|BI}i$76ykf`tcn><m4*S37%^W>_R?Yy3yF;{k+Kt$1)37yE<A45`m0NE_wprRdF>E%URRPtiqi-H*RIAoaxExM`6Z9hOPJ1gA8g2i8lLHJqMGSP$*<`EYv`#Ig@q+HE7hNmrOgT}edBzE-i!3$tfL(L0-}cErm2HaK*kqcYvgh~6&L<LXR-BzbBenGiHf_J0vwY=8hN`r01<#NfrWqQ4K?9p5~H&!<5=}{9EOyUPvW!4)(Pv@A7%u#i|s%NlIndbLkF`#V-7|ARZS1)_Ad}s-6{p?))M92b^}}56Y)zEWf+J4#ui$IwNP9Ym=bVwyA2HTgfG<OvnK?DgV1k=VMat;Bo*!E9p|}kqETvz$yth~M@me{{GLKmw8$&ne2UJ0g{8=+oO0tM>l_6~GOf1^Eiu8Ch|gBg-b5Ey(lcMG;hB?ROn1-daW;L$re(+*?C>{S;P@X)f#Tb(Px?9AeSR}<mytcXxz}Izu(CmR$>%e%f3E6amenq=6>o*hwkmd*hSlbw_*e#QyTMX9(ma)Zn9qquSD`v=@4<w0u{&ZRdJrYVK9<eKRq=4)GCXM#4~g~~B_*wa;eyMK1@KqzY?I1$qp_Y?pj{2PjV_RWgQN>*{3Xve3r3CgT}e9itMz@;n$;$)6@%8Bo)lOtB%%!2N`$XJX@{pR?yZKC=|lS|x`}(p(ZP?I`dz<Ew3x{so0us4l(2l{lEsR--5sn?KSlSySwn0i8!JM`=HnU(kzs?x74*R1w6np*-^XG!Fl`R1FiMA`?p#p-Fmy32J~j(2eCu)xAOhu%f?vOd@$A)tsQCMMVmv;CHomkEF=&|{M)C8M+?F&E=@wDr`xuW-1EIh}a!3P$FrQ_7zH!IWpw)HC0Inx|^jLsbQbs?8UDO%iI0OXZ`|x@{(s2p^pcGZs9LVOl@ytn_zR51ui|!dYO?Ojv+kG&vQVyqJUbtKsE^3ZA?p)plh;eH=1>l@}1@0WUK6F^C6(_tt{IhKlOgYoTfE#ow@8}UMRZg~g>wWBkU-Gh{g+$8D@~>_i7U`UM0O@j!e1)F$tOZ~^ZIp~!xn#!HQ}YYM4t)U3@kR&%19E+$-8SF4sX1u~RQ#W3$uV^hndJ*?YM$zutaH2fYcBDjlq!VaogRhjViA03SC5|&PoLgADPs346P^2jdHD=~bjQ5XBiXpg+41z#jA&!B>=dhckp2KA-DsS#KFZ<wPqKzfM~jQO4x9W7N1fV2s#eais3Y)zY`0$`@Q*8CdPBt8>tD^Wn8*a|F;A1Oxc_~K608A$V*ChL9$9Avhto_DSu^z>5bWa|=;~x3ul&~hVV>V)?ON-VOCp*X(lWXZU@C8!lmBgEq{)QJ&1nLsJ27gN((~u7X4xmB?%WZ&zv9PL4hj&8&_)ce6q_w%rpXiRzwSHrrCz(2S=h`;G??+fi!sS?1q>1$a4ZC&cIp<2^nqFH+(D#TtXv=B&#|GLfelL^-HEPlh8}c!-d7cu4hFK{TMKuxonfjUqSasvpmZ2yYN|rVyFX~cOE-|F0km^ipy%BETIj*n&*}@q9WM_iY)5yxHb9+-#4=L-R@a@<q8GjLJ3pn#6K#^v{_PN9oCJ>1&fZAOJdki6PeIEUAgFCn$igmt>eQ;I^WEq9bZLfSI`+QZ3(Qz{x&rfKdvA@B*oe=A-Jh%qqu}}wE8><$i;8Ee!AbD+dN?75)`&%9SW=WWydjY#qD4kFJR{gimKG#7?2^AMDhYa|`jz6Zh_F4$UC6G@sV=is!zrK985|wA<^h{|P?Cb`lCKsnSkhyY7f8qr>P#_ac7dtJGRz{h4CbA%9E&D&SG-un44mQ1C5Y!@hGt#o9~F)#4#%AyHXhBOe_BqoAPu$jDA=M}6tOIUDRHFGG=`=I`b~eSX=l+%o^mudwD(%zv_LVHmvCRrNWg6p=vtQ9rtYwun=(bYB9gl1`kjq})y48IGeU?xMqf_3Vo?}GZ*nd6t@2RETpUuia46Jb<1st?W91E+lOL!0j+<}YZK48fu^$5X-_5)?L^`umNzK5s1sG!H>FrP5B2aVvdQqr3M41eK%ax?p_x_(<+l^W}{Rb(pE+(PX9h-Ly_(~vuE6vD5NrxD$O%ts|tnwGHIpLsd1owb`5`ioZXRDb;>e&eUyqJYICtZ;|b44MD;&t%%wvPjq*vW=D9j`XLBe_~{0@s<df-ZX;uaOGan+cL;D(WX1?gGOtYSZE~&`NuZ7LSNU#ZPXZ(QxJ5m4%jZsoSTK&3v*ES2eOvc6e9~4#HMUeFns+vs`rIwitX-CA@@YHbNd05CvzCWxPgsR9x}SL=q7Xz0wSH7rZnIx7q`sVP++DbfGY!7dJIEx9Sq#OE9|W$})h+;<)d^Cfq&PyoK*Q*!bRd3xe1^^DFUgVY=ty0j%R+OfaSJ@PUo-8z?NXP(bj4m}MkfECq?2*9i~hU;yC>TW3f96v1<{%4z@V0`js;!>qUI=CZur8H2Tpm}q9vPlR%=>v_H{`TJ7;wrMnd2E1a%qfz0O9LOLu1|M+R7iQ~bjdG;ZQoG<+Zu`K8Isyv%iXsrP<4?Gg4v7}{yQq7^PpV3iU@>I%26L1I$nyFY!o^;~cvx2Vb%b*!$^H_E<(*j#zO;)X0x5*68mQPenBt4QXS_CO#%hBBHVn6;(>sGA5tg!<Ojjn6h|BnbT;(aY^;Sa(kIQ;~%*KPPq##z6hl}<CF<G-9xM%(sQS;+1oc>z@yAsz~j>Pdfw*@4X>s)m;72y|X(yYT4GXGKJx;)V6Fel@L%2afT8DVTD<HkyyfvE68|L>V4bh0r_H=Yb+1rZz-`h<?a|KO+zV_a^%$*#oZ=hGQd6m796JaOkQNlpgQ7|<@AzWQM&MthxHXEU~F3>fQWFeNI~voM-B+R6oi^w1T$WEK-9(fxdhfCfrKKOP1ygACbsc(5x~s<1YCY<Ce-Wl)P8JbVizTz;5+XsDtfkFiI@edw@RK}l)-fCe9*L2@#SZvMB>5hjX0F5|wZ(@0rmlbClRFu>9M8ZvsJmzjsSWN_BLO5jRC&l<Umwl$IaN$=0yvZGqFLNHu6_H6Kj$5KJQHc|Piz{txNGxwG%Ey{0K%rE*W{p%tLo9RsZ_w5OT2H6#{)#P49t_tGP;4=E~4l#U6W<Rm|6|7qxj~{#R7}`&y=|vto=)`W8McE)VEeb1}lzEoean&usq7we3N;w+L?PhbEfIVYeF5%p<zCt4^puL0u%faBup)29?VWBfF7Wy-Bp-O<NX(~pF>ghJ39VdY5<D}Jtob)Ji5~?>&BI`49HjFLn*G^<HFMuV5C5g`g#uv>c^G3scgerw>EP2UoY{}Z}22z184vWIiO_a`YmQ$mmrUpFRpoQ2YjYtpqGM+1{K@0btO{+JWs8jNZ#!A#{uMp?kXg@2cpf3g~8#QsDp%KFPQqoTI!)ktglxkmf#0@H4sc@8~vX<lUk6uF?dJ%ipjW;dGvzT&3EgF!mx3rv;S`?};kh++D+e#$O7J6t727P#XhwdNCtb#DO&JLB)KCnF8;H}7)4KW<bGOq;KfSZc;(X=<(%zX*Ylxi_DfIqu?t~8hkno8RJF&p?1{5Z$MjJRUs!;XK(`FW%~`pjb@*Ob`LtX!%ZL8lva?h=y5w}5M_L%NQ{2m%tu9BLGf02SK4$fOq$Kj>rt?Bh?5Ab~Wj*6Nmuj-!N2nnT05P~uFpM<GGOV#PmMr37S!6(8We3x=>u6(77<mk!o`HZYRr8Az@K7u?YhDv+nzV|iH;Q24AvfGf(40z*hKcDARor_L{1^tqNM%kr!97p4>DO~V>M*%>BH+h`&_kE0(ahkvoEBZuMeKLbOotHwk;2Fgpet=D0)=?Ejek7EmR^C4Cj;m9KWq7zX=%x-p|Q9MX+dvlzWABiIgYuGq=`zp<X@bl{)cIpYGkA)zDalEP}p{=4!N>`xW4I-mb>sAOAxXY+mUsw+q4$w_;fmr~7@4%J@@8;ti$Qp6h#Im0ASy9JAEH#H<YJ;j?rI5nbQT1qY6GS0LBAbm$N3Tqr={7ktp5>PstW^m=T#i!lzP?Q@R~{oB89jMQ#A#-D;_qZJ;jE#g7)}u_Wj>sqW)eZti+;daE1FntjYdxCn|v0|6pZgy5Yvh#d(9qRto57NW`TEj9a9U6SLykzQy5<$SLyvaTza_ZVfRhD{OXPYSUF_&9!@Uzq$ZTW+W2hU+3Ofzd!u*ayR$ts#f%;g8Xlwfsd<PQScT%3dHNQRZ0Nz_1y3C@H_8uSY$%rq!`dMI5aYA&2mIUQXtY@am0C~){U?it*Z2+!T#KB;h_BSWhiFr4<>(Iql9Kp<6KBV8s@~<qaI+N$qw)ha^fbCsT!{_m;Ig~^`P9qZbD=P}=rAdOt;=Y3dZ9hx+-u?{2OCDsMUrG6%!IBc?e_1P0s&mV^28WIacNz5sAp{qTLh+gnfevgVm%S`22W=zuL<F}OrFM(byfWi9oXO11K6d=*6IhUaU8bI8^;AmO`IiRtbO-U@4K$Cn#30mUKWURCw<F>W|xd*c!P_L%($nCpMLnl_4)}wX+mMfKQ-96v+GSL7Lqz0+sT7@ZqPL#%gHj(>K%RJ5g|{K%@xyy@Q9IL6k`2~ZXehd|HMDHq;<RdR3WWR@^wuqYnc3@LAKDMB7aKN0f~9@NuLgO<xd((Fx?OtSslhBM9<!T_-;<+TLR(isL<$%P0K4O^iEa*ss@)EUVV0h{}A1toR{sgc8MGjC7$lHJ9Bqr=7K$SV(jMP^Y$Epzbis3liGF0NwY4zsB@1w%J{n??$o^|(V72nIZ&PuRyqrMwq#q%zgbBhb7UP!5+K$mp6tX}Doz@`EW<Q60c)~@yxGW1R5?jW>4gg1QNpw!<wwC?m*{VS7E4TAK#(${<JvLL6Q#~ZnOKz3AtHV-b{-Ic!b_T!m|zpCQ74qJ=E5q<aqBGWWv+o2aaLm6(h{d!Se?Q+JaGi#VNYp?<Hk0mq>22E#+Rdn*CGCg1a^$0<NKAkZ5u&DMV$(6WLC%Th*sAq+LRGmL6eZ$YglStkiaiEG&!6$&tBN1J=vu9y06=*p|@ifnz@jBfP(+GE7#L7k!Hgx-r0D=bm82=K1HdWm%K7$pFZehWYn_BP>cWVPCQ6q4uSL9V;aS*r0SGv%JnQo?uY;2*`ZJCH>9KP(*s6-@{iZxf!&vnam4D4l{vfyuC81KPO|P^xb-qw`HX%U-*Vg;Jg#o&vfA)HoP_d}uLp>O3+NjQj3?#t>uU><x{L*uOB<G4BqFc^K$itDvA<WKWtGK2t~yzUO}umdQ_EIagkT4u;$g93vXXbu%cdBlBdx~VjHwIeiq?11@!^>FU@lv-lDI2U8#N`NRNMPT=#n;GJNGQ7?TA*h=0pzR(Ipv=Db1#}GcAM;>0iIC8^Ix~guN~L$1Be(2GCD03F^o=4J?Tm))=Er5de%f+=AYWEW+3)sd45nv27HMEQ1uRSS^q6!>9h)B<ObbisjyZ*%|oZz<sBIsAR8H6t_b@P>SHDRWe)$7U+(S(*ERcaW|)age%_aNK}DfG!Tn*JnOkX@|q*t2N3y(2$0HaP2~PsgG~6PF;J^>dvJ9f;66OI?671c87NLT6Pu!bkGQRuAPHSr+usINf`$bpgQ)Ev6-$sousFFbkX7HR_0lUFByPq(Q?4Cw(0-3sl>uR?KYcP~{Xu%aEQS@3v|FICF5S;z6PTp}Pmcz^8?E+2z5ebY4DtAtW-0MXI-1J58k|DdN(47%bhiOi$Ue$<=bwH+Z42ZWnR5aVBHM5qL?KMPAD2aKTx>y0bAKIGT+f()ky>##Rz8gHiVUuI`nNyNNh}dKsumx*FwImAmLWd3sy(?f4a8@(4&O6cnaz9XRiqWFZ5!-Q0gh33J+vc_6ke=E-pS7gTs-GM4xoA4V|_;O^l_IMk=#{CF;BF0!oz$*_yF+}<%=91Ju70)&7ZN|ra{Qe0F6&XvB#^3@0|SU`bMr!K8gATvg!lcfms(H)3R~!rDO&j{kEh#ZziaTW5I*hd<;olma7Oh+3c1=@|!2R)>(k)o<@b{OHOliCK@^+Z<TnSQn=+(qFs%LS~6dM4h<7bta~vuqy>+bUbnMt0>{5p#YnTXoq}xXQqFu`nRCQ<vv2(o3u)tL6oLomz=J>w35G*BIKUA%*V<CwSMMTER$o=Q0K5ut6rv&<)%yT3CcaAaC|x3oe>#2B9zbBE#Tz04?&NMd#yCQUv@4-v=WvsP;WZaHDk47(Pf?rkuYl#eD`OYjvj9X!1yUqlRb0o-9-^Ypq-YE$BxWcQ$-w+K1B*9O(P<WJqQ%4W)w^Zq-V>m!vp*9lFG5flH1We!N^p2Q$b#YA<AMSw%Sn$@F7;&EhK%d9lT;g(@rKB?wrK4`-$-r1SmK6^(VJ&Ac-vONvTPBz0r{;w{J}Sy?Yh-}f2)_doTXnSQd&RBL?c<vomMNFLID}_`S0k;iUBpe9+Y{uE0L!?PZl9ssEwKnk+N)P`V?eyg6k<KJcK`)*j_lasj|G1J~MrEc()Z!^=Ydp-yB&APT<0A_tC7k0x5(C1*aAGcy7bw1wZ`bcF@7+Dkz3^&UVJP^FwvL-%_)WhN%{nk6h&KM|Eeu76~}orn(jQBcT*hT=)M!rs)35PC9FN?eL=;G_GDhXS9x#3`-a*82p#oA=$nSVR)y`Uz!YM-vn)=FmTza%nk%9;wfl!c81r)7#``2ytWddaRjXY<PWgth0I27#%^b%PM!@6>c7#BOEg^r(?N+Vyez?&Q(V?J3uFr&Tmg<isSU6#Xfl@@e`<+b3vG`F?usb^3fm6m1=ba!b>B$kxY=ZeL#kG!&vKN4e*_KQvJO_GLd*P7yL`<E5ylkQb2PkBMEd+O!74GOP)s)9byi>h4RuplkIGpDWb(wr1w`ev9~gWr|Lltw5G!Oi^Y3~zR#+eTS`DI`ze>YxgTRFLkVXktL68kY=A^D+Q5?}%$2Ul=JKfWWJqdzid0y==W7A-T7HX^^AX@<7d<#E1Ltr&{h02m_QsP`QW%|epVOm&lZ1!56hcf29I&dK@K=6o5Q>j6i46Q*&hrq9>L~M&Hp|03wQ{%WYAcYF$>Doi_YoURB6}J_h<2jUb@FLu=b=+ahS;h)*8L2~2s`v55qBH+0FEBbHLOY^X85YDvf)y@T)hiyB#Y_@1;StcE{G<9PQmBFZ;-yg$m@!pp!IvOk$N27XQwVUtl-1ci+~fRh*_nd8sdR8p`;mCdx`5ZNKIBcbPD<^s3ld(Rwz^z!bY{wU?}^k@!32ky1c7ryTbcn>eQy+on8Nti1?jsE-8l@)R(9cO4btPJD)K{U^aG}p2S(2<U4APgy9JN=3ZI-|PyHQvQZmwq%zp(b>J$TL52@%b?iPR!O2#efj13)cXp9`SOyto10-oaZvjiT<{pCY=!zOjnsWoTpYp#u0lD4cs=4L^8E&^gO5<M+9_FYUI1M>y5Ld`wDgfVrQT=gnaEoR);vfKb;2WX`?jEV{_g=l4&cWMOLN4tMW+luGP8U96-u7X=94?qlo-ASuEP+NpRSX)7uk$>g0yBoeDUhs~7{5wl!sp7HUmk?x91pVfnz)^LjUloG`pLTtDvV?{LXqN7j8*&8DZ)YWMx>mbb5vK^LJ3#ux@NpkGulyTSF_Z+OYgmMJC-9X8RCgjSHL*Dhe`fCXCi80aZl_1r*Dg5jIt~I%`^9E$gi#8}i}gqv6Jjr~G-Ha4v1cYeK=Z$E61+^}8qph^HiQ83Wsg%hH+|Ns0+{p%G$!(Sr)P!~$oH=&PY<zayQ!$!cNmP~tv;zJZFt|S?T9N(fbk3%aKJ?AJF%^RFW}EDmhXUEuUKDS?m9j}%1A*E05{R61#)_5Psp!|=7{D`zJ7~97NscCFK;<`DfVGdl#hSqX@eeG^8o699tQY%UtceAXNXApu>RS8FOW7pVUtIj^;yr9B$Pf8i;O|_j?0D>075?L_2_5-djNx`@1KwvU!6r($eMpIM;}k9JAy_`ROYv{zc}4SzalSl@>91X+qys_Ot*pfvQb0l(>&zTTAuJnYD_NqNGzIN_;uy2_Z~(_&D@DJXxg#XEIa^)-~+tH6k~XX&xYpoo-i%mZFp*tX3}XC@PW!mq#5HdD=TtZSX%<IsRI`a$dHc$!nYMmozx|lIRekhlw%-+yiE9_D6A*|jT9x!OT<7BlCIV&?pq|A$}j^IySGwcOgO7D>EQ{c>Y9XnOH>O!|845y=g>~0Ito+uwQ6dIRk6mil-2;u6u5?EE%F5J0eb8K&pjrK<c?irp35CrGc3=eT@b7bVmi-CA-JXl_Tk(T<~1nhBk=P`O6^=g)I*=gi*Rc992yZU6Oo$pC-I;OwWBtLOphkuXWO$VJoy?|;N$irqa2vLI3)1(sfrOOzvUqY2&8aamMj^`$qalU9+b>E*=y&icikC(PG3CaXNnpuq04_`xja8$P>{c+y{kMTQZz_4C2ZwAp1tQ_XWNUmHo5K`iv|ai!nnK_sVR_vQ_Ooh&-X+$+^#>(9cg3Zp$sib-22iI^z^SL7;IIO9Ny0dt9EQ6IS!4E2h8^vdr_1fep5~=cYPFf8t5~uXlIqV6@yn=hJK?Dkc?XRidrl9&yZLGsI&C<Q9a!z;nG^ls|+Eik7J_(7=s|h$aslP0Ff{kAl5un9i;b`k0MK%U7152Y)32G1!O3CAS?Iqw)>FK|7U#3{l83e5QzhPDDGGa>Kb1y9BxVa;93w)-vdF42#SKald@(eEJ=Lh@UKoRhC;)5WdZrHFxdMOG%a|t+U`0<gDX!5x=l0PX~kxiQ45buMyqCA5HKEo4{mga?(y}yBnA#JJ(A+p6_5!XIuKYB287|SP`AcOymyDtNMET990)!l*{JjBx^EE^H%O6T^Z={AYOT9gj-pW!SZ()@orTulvIYKzAdhtOuYG1(O&=j~w|3fs_xBF&n|%(QOZZciryX>-C1^u>K}1)R#9vImluh8TKKPXQVW77#!8QAy0aOMl?fFg3JS#PJq}Hh3CzEu<=;-egG$`IVI8*6)NxXUrySoCA<Vm^;Xxz&5Dd-Z2VkewAD8bfXga!q*KiKM0e%7%stzq52bo<m>YZBp2HVf~Tz@*|EWrn@l47I}AWIp7)m!`0bVW3G5S65(4R)^kE_FBc4Ex34erraP@HCJCf7Y!8R=V?owNK7nE&rsNMFiXf>lUt35{5kj)lLC@}nweI%N(%pkUIMf{;C$<O&2u+>aM`pU2dVRvcw1CCL~lz|b6%MT!<VVa&1Ks0ksg7Mc{#<L4HEnkF;?zoW@<0eUfT$Iv5;LXm2|MmvXb+%bBx@nR~eL#jjoHcv~tBza^>j1VsDvF9j3FhthGxj*to=r!|Wh~Q;|1izXi|#zCcRhK!P{6jctwb>upor*q;!eq`HzTH?aT$eP3+LYx#q|>Ra|sQ!6%#$kd#>Wf{ds-;v4(R7f`}D5;Wg*2f&~j6)?7`7AhUgfF#Hp&ri2L;HmxpBmiqQu=)0;@-2{2}YOLk#Z0@tlCT{G@EUh^bC8$y{ow-!X-EktYusH`;G_{b)Yp<M?OmE11a_a?$Tz?c5=rRc1S}$f1Wnt2)Wfs>s?8c_v14fXx>#$T%MZ=)}1|FCBDeo31WB*C1nWK(|fl!R59+K8i3N^QQN@5B?0V04ah0SyrP28!tR5y4S)(%L%b2T(7jV$2JGV!HewBy*oRl8=Gamz+43QrT~^gOJ4f<m3rv|@KtGVq5QB){bZ)4rs2RJByT9qwveF<?z%8p*_4@^Nd)<Kes!`K?!Fs9C@m{A!&$U}3yeuex+am3QmD3$G`o(9B65b+6RUp18JcR1m6w)e648pZ`l+Y2zj9eMig!tO;Q;Sm!?0h;Hb7|YCK2mKPFEB7#w2k9skpx{6I1pmZx<SMZkzI_QV^W%MQbX1ICeJjXtBhma?yM;!k`?5ZIr?Y)t08YIc?!3$X?h|#B{iCj)86et4PAc+KXD+t?A>VQ$oLM<#KBwzBTKdxqHTbJp1fTU9cuHGDRt6mTSIa1wYF9aPoR_py@BP%ctG`+J$jjtO2lWm`(CDuz`xTU3jUKldL1wwv`_?fKeF_iI2t-ezOjHUZi||dlwXQnH7?(Fjz?L5t?YGjzU#0dlX1~%-5SY{lSs+4NPVxU_c|(+FIO;guU~uQ9eh;IcQCHah9)M*y=n1T%>pR67p4P&Vtt-(NDs)sya5^6?n|GmhFy>D?WPxsx&C5qn)p;F7-gf0^MIpy`{ZgIyU3*X&wzQ#ZSpef17FWFMhEl+RVy3_%x?={+y_9iS-c&Bb$y%<k4*+}Ai$!eMmH{IP&Fc_DZcs9as3ebh+lB=dIWjeC>%A9*I!|I)CyB|_LLn7Knz}MxR=@nC)F`qQ-(RQC1l`UaFDWbGw^_^kBEl3GU#i_Sv)0&nEYo;yLsAZ-x@GmCCQK0#cImPUu6m!wz;FTm2G_=r1FLs;SCOY0_xGY`fmuxrQUuw(Um5j(!dMY5VOad76f@c;p(Yx(+sd^9X})hHzuQ3a<6We9K?5hU*y_=Qy-(Mrn7|AjsweCQJc++*wkWDp=jb-3d^t)@d_dMscB<e!U~D9D>ZN&DWBHmo0>CKQn#^j#3FEX>6bW~a$WJ;C|X|#Brfjx=H(WE9SS)<F`PIKcdPR3)^+TMnj)^zYh_VGhCfzO0J>A@vRNHXGbFJ}Jyv!QZ)y9FURDMTA3k}z*@is@BG)h?A^u)Ao#wK9EW4>lhJo1yaD62RUu881IJiy22pwtm%2f=Gy_=@yh;HAe&_|J7OdC7NZI&1XQ-fqCo0e)2cU8&4Rwg}t=R2mvWhgKhq8u)jBQL)1U?KQvPDRmWUFcpHiXcbg3$zkfs7{@#(dCX#5E<E-`MIc6TLHik!fhW4&{((w*7el?3l}b6=#(GUt8{LXP9A1ce2Uxv*s*Dhc_`TP0h<0-AH#pW9b_2Rj#VgWx@=DDYmBK91B5JWD}TETia1(&6447btH{;sTSf$tbof^RW>6sv{(EA#0iBk!a8#$KqqQbRgPJ{u2ps_wco~US4TWd8BL~YFV@~YrI%((+!9<s06DYi3*;^-8W?3#Zvh=#*)~=RvCfCp(gnwAS(r=7Ld&WA|ok%`8Azyf%bbh9Zj)0o&1h8hOqw7d@m6GMuEY#!jgD>ISzJ&R6llplH1#(r`imFN_3pFG){fM={_mUtQaY*}fE<KYc+*uSTupo=G$NVDYRXrityV^(&GU)9<S&yv^NEEEVR<Pn(4Mx^Jc7{On)V$6J1<^NRqlkBR+vb5aL|GPOm9W37ZBFR<3BVz;6e3Nkn#32ZDOak#xnWME*l~B}IsUBxWa!9+pDXN-7Y|KtwpDOEvVPln{P8EN<jk7+^xWy}fh=_?@vWSx>Z18NVsT|2<%hk@^f)Mqx0V+8As{1Y5fQMM*2s-dy*!uCY!kRA51Ch#{a8lAw7c0{5eA4~bp4s%r=!9=?=F%c8C+L6p>}s}iUGA3$w7m?OlF61IFeea_V`G$6%GheB)D`ftLMh7-B{T|flsgSKov7}Ra(+zAn5ehd)tY)ngO*XK#x!wC1lDWz#Ns~lAMW&I6%rLU-SCBtWw=ZuCZ$y*^jt40=BJ~SAs>Bc3xrTVTNlBngg<)24dzcvPlAx=ylfG>tJC)l68&;P)!XDl`27f?_8_Nq@Ojc+}J*lXQ>T8qKrr;BHkjM^Q`xjv=p5*%j~4gptU5dEn>;3P*pqod&hpJn)=OVv=WfTlWWmg`YB>KyS)f{1on{iJwd_&)qK$+<9h?CAR24zlOSr{T2I&;lNd}VQ!-5o`zQUHUiXOfHTYz6J6`$T8alvNz#^3y$k}IW$CQr_HEmL;;WljR372o9<UHpS9owL>BZ;G6^faC>i-$rXqrOUrHo8E>x9&VT@i9<}|9#MMf9rfEIZf_c1#<$>Ogqz63$LUOQC*Qjr!|l&YHji5qHMJKu*1bJTw&aHeBx{?jmOHk8Y|>L&99Md0QSn-!wX}kcDnU0vEtIbq6}=!1bmhNDupx;8GxyvkOLTdk+ElZFG;BOu84?45rIMmb`|sh=>Y5ix-?;EURb=wGw1=S#}HOa6yXtd15Ma48f&HtWX$O>Rfh<^#a$49fM!38E1&(1bq7vpj8!iv+J}XaNJi4oz5}d?!)K&3r?w3&hRuWzOe#P?C?bNbf(H?M5E+jzvZ7K9R6S7ie8Nod!*0l;4Kne{#$gPhpaHAZ>fSrlYjlfD^_fEK!pG8tM<c2DAOnE_18BhSv*5|p3|?RKAIhW_k-C|L@KL=6ON^)_9O~sJ0Rj*xE`kOg?8X3-ol$&;@G7ZjX6OqS$MCSNi#*baD8vIt(4ek`277;mGT{ir|CUDRi#HQ4W<OJeDDNS)b2&OQHEc~NgycKuGl4wtt|Rm;&9hUzkkk?5SVTBNH%umufl#5JFt-4}DR4&q#gibKUcbecl=C2+t4YK|&QWU@V@;fJ`dRFVsXJstBPt&c4yY7vzvvMke>9ek(oh%k0tfITuamv1EGmY?+Kb!}C}MgR?n1V#l(A~<y}cL%2Zh8aHgN%yAaYnJap?TeMN)m)QZX?PxwL-mG)+oNPYut31h=4ueSsYa9#+s1v1%TiiP7H{Y<Jh4_-}ni;xK*U3Be!+2QS#)@xc-HWR>O8OBhCnGJ_+mS-$B|8oYX(PAX-dK-D3v&M22I9-%p96|pdI5$;%+nK#TuVH%A<QmYeti0+QK9ErbT`<9T1vA6|8gtI(%3G?@gk|3C;GL8kmA~NmhA+p8~9TeFN`>=+Jtn<XkuQdb16U?EjWa_rK&<YmM{je}NKpDlBNMpF=;D=y$l?g-8T772T>{3g3M38jexWmW|WLi()G!8#7aTC-Dl}~KJN`x`K5W&D;)`apq&mt@|UvBYd>Opy!{Fm(mYATLQkQPxz_6E)oAKwXdh!iTACyW}4v@nd$f)A<V`T33~tvG1Y5;n)29@dB<cYxDcj5kO6nWyh>4K4&l3S35n!^oxK?<`);Sa<B8dM(%n`m#+t{bzj7=a7$y2mr1=61xEK2~Q>pi?~6B_f~39do%9v3DSk!sOOXqDCIC@2D|zgy)aa59D1LXq>C{aC&~+-h)7b15{MF^TZ<=cXZnX#N1m86pW;QfN>rTLNN`6<K+0#g<Ahbye<{evGENb(x1wOrlZNydN<dwdqPtIHraNO|$NvRcqL77DCMv3|5wRjL?4IS!o&=N#PDn&hCN4PIg|AY@tnKF_<L9Y2uHzww*LFxmF9^mYDACtpu7@wI12>z+tOIk@2_R4uDh6ZIR8%w(8G5Z@w1jp?bR(2v)A3qq;5bl>a`egwrqnK4-;h-_f9|Uzs^P9SXR6r1bwSYMYV=QrMevJ;z<7u4^LGXF*N^475(#j2;kcAFj=r-?-W2R0Z(Z$ka>(Bn=r61is)wk9)R@uLN};Ov8ga0!>v|Y*TFaP2B)2Fsnv#<OOOQxIXwfEcp3+96yul(J)@itc3yk)h8g6}EdArw0IGQsEX=dr_yaVzRI<U`bS<U}T3qIiJ5Jm&q=vGhKQ_Oyo9d6Z|dG4vy0H}T!Z`0oh0JbFkbRG|-kKklpO+VAcIVRMM|J?pfg}7g<fi0xy?@cJYaa1bjEQ$k10rdqE=sTDcDra#ZqQA66rl>~N+A#t&3wUgVcH1SoiB?gYqhMgM%GOCRVWxKVhB8|p56u*J%=_O?-`__nSLMua_|>wuTV*r6cU_XmS(Jz&=^+0fM9u5Z70hRjv1~31gu91atL7Xn+M+Rau!RusnZa*I4Nvk~q|5$B+|i>nD1wc^$LJ4Q(JoHBbCNrmMljIo)rhL6tHsZhhyEa$?idX;lAvKCM(;5@B9DafgSsRvI5+$$ZxK~wg?<?H<5w9&zneLg2ZEVFY0oPGM3pR1j`zW<Z$ZXAxgzQ~J1W7b9#l&V+(S)&aASvQqLdK_LO5K)Dp8dKDy@PzNkv!YIoOGY_nue6Re5<dv_;7kPD_jhg{NmrX(F0$_qEB=)^?v3&vCGQQDItP4WQ^6^LW^z=kk`M=u>%yd*A?CnKQk38YM_iQAlCxKxcHQla)F`pQU&mh6+5nn`uIm5U4(>s#|Rx-3R@(s9kMh3GBnqb8vw4WMIo`PlMBju6t1dd(S|VoRjCTfTGQROEqgrd6gm1=pzld_aRy^2nJXal4F+#QbD8qv1|@CB$;yD48Bg*=CAzb#-ibUYYk=x$thYd{n4OeCI-<_bUidnuzI7Yjr&|wI6E#e-3inV^_DcR+e<EBK2za3`{RfrP<FZ(J3+scq9sfb?}25k(MVc+bHZ1jSkE|lv{G5jfOi3`2Y%g$5(DiYD|G`{i-F%HjM*>st~K~JPsyE#|4KtyH~E5fpiLFJv06et;WE*6wsM`YOYD>aM;)!L9&_a<#<b1R9O@TDtN8H>GY9uYe*RN#LGHJj9AIw+HZz9g0AOfunE*|Tw;Bm-$<>H0S3>@i%72Hd<=;IsOhM8jSRDyLiqiV8d}55N{%ptuUV~@#+2NbuHn)U&%?Sn%Ue97#^AZ?$?RQ|c!6_J=wzYL&<7O}zz)4>eoqN{84gD^GJfg}U3&k<B<JBHY%ToRum8eqS0KF2cWWpr|FVym>6-#T7s4K0?FipDPBmPL;iSR%rRujBupu$s#{zkEnMD$u3Fj026N@b20Ey5+*QUx|!D^8XEy_Zl{YU!8y01C;+i(n7)q6r@;+V9SoSPIL-@;%ytD$#o^0Pj+41#n?%sn__N3bg~lXdH37v{;%^h(Droz~?+Yak86DM^l+1vKzIoVs?<+OlOyl(^a2`5z#yqVdPUuuE`=YfBCRV?4bg7M3+D{s!`hg0JZq@FJWPHAKr{{uf0<n0s5)&J||uD>f2S`%ME`MS8WdTFlp$XD#%duCXe@r?xDT*XM$Zka(X`u`<6PX$=*i!h*V@8OxT;r+ykLMW67j-{i#rWe4Cxj%1iSyr+>vy&vX9|w05*1$+u_?=m3nO*<aEY_Y6dNaq<DuZox~`(|HJ<dl&wH9u=DV3m$8XiF@oVcxoHjjOw2q+rKbqrvcwYC@COsMHe*#)bWk2Qw05HFxdif`9DxX9b6wwq(cYR8#@4p&Kq#aQql~UaP$I!O6GA;HzfeTpvWlvo-}*^1Ab*3!IK{EW<(PKU_ttsg+7^HE{h*b>7ya9C6%;6Qc+Kj5W9~*PZ7XMHu*k=;FW%d%(@xV?MeAHIm0b0xeZecxFLLIgwny_z?~Kub-pht@V1D!czqcIU(}9Bl>;a{6VCG;X?y_w09|@JCG|q${uI`hMURBPdd-Ye$JW8gz;KMG&dGXhx;GY3FdrZF!%R58mAv8wz_0pZo!lWIneJ*95Ef1r-`vfcBS{NbeA?VWM8Q8ECFzqXTizi0T_nyU8D;S2H(3j;OGGkh=^u2g4OE$Pm`^{X;zx$(8?L3&Zi%Hbvy{q*y@bG^z0`C#e2<CSTsOX+j2wSMI#!-9uA!7wD^EX{u@J7}K)xvyW~0%;0<gq5zH)>M@6SIOW{2o3L;$!6GDt@mj+`jPh%XC9gM4uBQ1`6-U1wRsA^&uvhU5HOEuCM!S@-UG>-Oukrl2RGm~Ol)gBRqYgg==p))WVvM7`{BwrioWJy`Bz1f^bAwkXrG`3&*S|7XSfY)1QylX+m8?OxrFFUuPtTFM5@d(omX2zb7D&FvN8I-u0?z;11&SO+40Qmzhg*OtnnP1o3;P|#ho(kzJsZ3*-+7r%YHewzag^cmt`+h~-4lBf2KZaz*%Tf82t>9teg1LEA7%};2Ye|v4S^W2Eu!2hM&04L~?0d?&?Ra?;As0h>HY!zPR{UN35E#?B=|INCwB-|cTT<+yS%`<RD6dMk*xG9oEG*pZ?>pj~;!{I7Xy%L|QF!PRo-jY9M(J4s2^}Y<WBvh!C%)r%(h=P@3`?CId<@fQS8w?v{?@T{whBnVT>ya&5WdLsfJCX2Ml2(f0RT2M+pp9YvUH}I)0l4}D9N`K3k|=QT<4Chk|0jD&Co}3GoD7lfPe%N!hnNK($}TxuCZ?zFJ*1<ICGIg(&Mc!A{gA{LmY`1a9@9=h03`nPFC2w*9LO^&PF6W9Z@Q!XOh3<}>?teu2&b%ef1(ai-xNYNqBLol=}h)VdCMXt&9TtCp649YJ~YW@FegO`fn}KVzV;NH;8XbSAW)umsA;liNeeqdfXoM0LnEbz#6<lmP<uRErX!+jxAw<CQEH`QB@wT7lqYb2<Mj<=w}7|Sb$;C=c?OEq{z0TX1Wa3`hEjOBIY$1!aZ;d)6`*sL6|H17*<j>||9O^O5)+2s*rfb~SOe(Ra-f|05Nq%Q-cK#tlDc}o6{C%d^&7z^^@9KV{L<dUT?N^bZs4fS?i8kSpWO-~ueIN?4~-*_Pz!~RbE&{<S$eT5_~@7YhB3`+oU#Y-)Cj0jDb-G>RV<KM-M1?Zc#iuZA#sZo<yo{yfe_{lR$&G9+@!4Ow%Msjf#twsej0Dt*&$Q<{)49sP;=QeR>_(3X#oH$);)O=ITb{AuPW9g+0PIlRoPlb2^s0}&|;Nb!R0iQ@m(2Lem0d`dp)G=2MH$ec!@}_TEy!`^ww8F;fE-gz=&af<|axrg6-yOV&E$fNxHz2_?G^W5n)cD%D$<R+LyH6<+_wU9@L&$(7ap#GO`4jCT&||PJ>zYn-co4loc^i-f@&WxIY1^*znhDtr!g^u-i{t+_OZ}V{jC3)TY}{jlP1Lb_N4>mA9ZO{gMH5<=<B_=L=tiWI9bQ<>`x=&D|AhJ1IHdkbj-u?WoMfe0tCdM%EMK<b(ys>bA&E2jR~JE913~&}@+wzZ>L=sR(1LK16f_<0Lm=drY1f6V<68p6wOJBbdvov0g@+3cii#$DQ>M(LA@n-}=n9dUqgVw$?A*9T`yu@&*p;!H{DZdFL7p&f&<hd(p|}{PDVDCpU_pS=m%64lnwWp9Q<UBUh0p9fW(<5MIGAw*$D+G3F2;^my?KV)J)eVw5u=bL<4}dOK>dVnh(+fQ8CTrQ^-4u4|!RIVqL}Rk>x!SUR~Q36|8JvNOb+#ZQba(3>Je-&gmU>XTdjyN5Qs&FXBWn`cJfaE?#~`~`%9C3HaN52$|Xv@ABq&q&V9r>WfHYX{E)x)#<SQEC}d4|7K5fmxi`Y%}CiHWGIE55JFEsj7k4Sin-7rh^S8S+3lI=p8%ovDm2U%Y9_vD|uFJR^^<+-3lcN2ytOU`ZSm`{jrki?dDH2sKTf1>SrqVl~X)aU4gh9BY?t3isMSLs^|`Bk2UyT@aeZXx6sJXC@#Nc?EheZ18+j=XPl!9ggUf8QO`M47QWo5n|z<MU}DH+K`nsY+H!Qp)blq<q>8(f$vUCvbX#=7;ckKCY!<Sg7FLDkR(lE%dbOR@_}ShYI=m{nAy_Q*>+uTWe%Xr^O0ww1M~P5n!iQW~3*%TV?*7?F$Sp}EWBy6Mg-qB9IFaOi{zU|7!CJA#MG3~+@N%_o`}Y7~6k(ykjhjA_J!P2SUxwy`RDocK$spI)=eA1yaA|ShN$TO!%|8@~sKtGA4Q=Kb(p-4?S};j*Q{IaZkeyLtAc$%(p&6+QDgrq@gv%0^6sltFl@u@9<q%hg++;L*5`Dz9vhEiXpW8&c5V_iWbzyU=C&Z{9teMRu>EA_;kba<QCrm;@CEM=$CK0bOE<zPj0?Mns5C9u9u;ybat68dYqkdSQav=m-?UT!dw(EM@I7w3a&X@iD5|J<+d`&>Et!Wfk_Dg(HBfsV80TSwUr9yI`X(J=O1y<EOlnS`cZxh65+zgnzCDx-ZnmDmj8YsgyYv6JS;;GVL&@o36NFVAR_}b3res})biI-S3tFU$jv`%)#=kmiw=wxKuxr&-1vTC8pw|_@(*%XT|OHq%qSkKUyf}sPxNCJq#g)>dUbvkg6MTaLk^7#`3tUmjQR_@`J0-lw=Q*J0$5#acuL9`F_UzFmr|98NRn1$B+JF{JXvTLAakUY55Z^nF;leSTNt2o4voLgmU&g)&31V=4u9>9u7u-1>ahPTBH(q8>T?7J*~Sf`zd0mqF+Z!diIA#v#I&r~)tQ29&jNZj+<6ER$9EHsT)aWwr0vx!^51`D6tEfV*BlWx?I5AJ}s;fluX#PukwknPsyHj_qN41$)V$fy-GX9>{F5gIBprn<9EGd&C7R`6@Fzcexfgmtyv*+dQG#sJ!(L=+)Fb*2N{4t8(mt1LO^vTp#;NSRVfQkJn<)IAwn#vC9AA^{!&907HSOH;j9Ssl%bD*T!#ZSs+QG;@$0mewk!=A3&tIZ-#PZ*ynFo=3@Q+gw6(jhKhLBp%ApS+%@)UGChiEA$DmqJ&6FmLif3SH!6zp_wACTG7U)X58{$RQ^U(TH4lV6&(6EC6ghSOgf-aXfApfy`SopMO0~Z@dqK=_Lr=qR%m3E$<V}v)Vv;KQVbF$i$rF>_tT3xazaZ-<RYHDr!Yu|TAsF2Oi3i?b`cH96{6@UCd)Qe;^~XC=uBt~BjyCo{CuynGD4>jvlKxi<Y&2@{<yL|K|?NATh#f&G@JA8p`5To%W(7M6HEWgYDwBMl~jpV>}i&H@iaB>B_wt}2RXcD{(&V#3{I6oof^(!((c7_x`@f04M}YY-F&2Tk@{?ec%LX!Qq5T;cbd*9&ZsJThF@4Slkno;qe$!NKKTmywCA|)aZLPAdtu`a8coJ^j6WwE8LGr-Ws=1!Pq1ant9&ZvbS6Yp-1MKScEpup7oU@E>@wA>rnaAwi8#pUC40*mk)M{@)(S5amU+dIR?CBep<#J^Mu=QDcVQi_4@qlPBQx&B5r!&W&LX;$m)%OqVV_y`4r9qNjB3<OXPK2J3=+k0HHkQgwaT1+5}BEC(aP~RLVqI)F@wD3lMp$xnT&V36kpXz-;q}TILU@4Ir@gjvkfNVm(3+XG(*p;BQ%Rio_$&(GgT5Jbnc@mT2<OgQWyIgZ$>dmC2n4lCqygK$Y`R*XM|DY%4@ud9vQUR)hZHaIwq>bEFDiIUYg2c@==0P!}=%4O;!Gyuy|#$*>f89j7R1ALVA=O$5wP?{8ut?{yi_(Oi^j<sp6Q%tGJ9YQ#4ki_WG1?!c`B$u%V7a$hw4yglgNA84S`YQ%z)Fi`S%`=5m+M6Rl`M#?Mq8gZt}#4O>$E#KlCR=|wvd?5Pqjn~J2kCCVL9nf3A|>V<|TTrs>#L_`=<(m&DCkw{-Gx;!qMrr60zCK{Wj5xp&aU65wnvn0XEf`KhfTBVI^rPC`!uczXRwJh_rlB?*Smx42!SEDUbnPTcgE)y26MPbQtY=$OUuvBVrr_`L}zN~+!o}!3PX_n$-@%}}sNHnR4NFqdCM->@X%SljGH+Rx-T1SiToefzrv2jE^1~3G`;Hfmwgo>C3k%tI0VZ~tpAkaX8!vzW~K)~Tb0|pT=m;enLNNB)-)DVG#kYIp#Xpk}=B#;#vL>?-LhE4~3kmwvN)v(4qOaKcG6Lfo+1bQHVgTpi|h|n<Mzy=8xCTw5<!b1fM5*Fcs35y3z0xVRxAcBOb2MDEy3L4Cz^1wrdmSUvp;5yLa(cu7x3=GI1gA6FlVGb4=Bm@BvC_vc20e~<EXdr>kO_Bu|0DytwRd-;RvFAgr5iQ`b0E7=HOdvr75GYUpi^6GwlHd^-f<Ev;SYV+Z9M*v_FgVNw56D1%JY2Xyfx!U-9L`p!+>kqJDk?&${R``2O3^hVgQhYHsxUsIs;eezx3XxecLjx|kMo*ipf@VoZ^^B!SaGo?uC*=G%85(*_eHARRZ8bf<e9WyBJ;5DA`C9oY-Zu18D##fGl<?uVii$49!3X-8hXaBC)HnqOe>D~bhN@R&7GZ4ki?ljW-^@xs`~F@9V4oUu&C4xE-TCldH|DD0Spuei2*@L7)FAUv9bpg!N-!G7YU1p2GM{RECpgI1VSO6LBIkc000mGL`gGzfLQy(-a#DS-UNjBt<Uxdy@?66o@KiEv~<NJQ?9rcBfiLaA8;+d46Oe4K`3m3BNV;wOS|a;M~5in9v^c(kmHLd)c&?dlueGuLl`WNmKlz`szJ`W)N{kxR+1oxC99yN<=xp329X*Gsysgw$%%WE$$NMoQ_(RBEKqJHv|?!0Ofo5$!mQCm)yCl&^%c-vBDgdZp!86C`dA!{FU#d{GA}X)3*=qmXcVb{FdQ_i3;IxAr8ykYX3P&%fhLd`@~LA`cc4BDWs=@ajrG6Fr_`4e>DD7XoOK7C1{$mvZU@!v2Sm^(bRRRpeHZa?V4aCpqo^`YD%72UkjpMB;-}6#hQagB9?I53)j<?t(#6u7bvBfW5J_X;iq$ay$b-u0HO#&b7)?@3X<ENJvs|EH!iIH?It0$o1P|5nO7hTVTEWkB+}X0<9Ir|CKp8igI|6T2bJgU#9Ayc9X!#zkrZzN3OZG(4-@zVu%|w^qJSX}gxE79=XZUx!m(m-`i?>~wv60Tf_`^<9giw`rtU4<LFt!sA{@@3BItF~EkY(S7fFytZ@o?+MxGyFtGyV38Hk1U6MOH)RuJ5_S38myv;81(WiGV%Z8M)wei9M1&O8Gait9E3(4V;Au(QsO04%nYU%a0efFWd_-#aYB!G0+6?mtg(t$N@8ts5)nC@@U68Ucq`NX(+{sat(nULz6#*ShKX4TtRQ*k^g5@xMABPS@*AtjE_GFU@<|4YclV?KpSo)N8VI?Bru>3WP99@ldKwI-z3cfduYM^g~35UJMOq{CEV;S;4&=V1(a)Tyt6c{VSV)YxwY*H$U+5$?9g55k%4S;21%@fEldD<|C~9NRPL+l_3i!-s7CSh<E!ME;=&bfg9z)1M_wD~e+A2+uSXj(oe`a08~1qFEsN_Uc4sIe5`rtFoh{K})YOw$Z|%FaFsF&=2tn|fZ|{n0Rhf1M%GHd9Ia;y%PMkqZzzvECX4z8G?NMN?q#vwRl9Ow`Zc>|B3s~7Kt4zh38WT1>Hlf$z^~VPNj-&<c)5)>g6r~Jk|J}RjnnhB&U}V?qCRt(=<-AxnVi#9s%6-K&ejDQm;4ezk=3w^m+;-j9>+3n<aaY{Pm+A;vX~zO;mg<zt-pS}5A<3_mz0WqTG9fRnOt3N(nfnq9KL*7N&%w6aCQ-5udR_F8AgqW{<TMeGH<e~)L87B?H%qv&O~~}w2%NzWE0d;|X32r0Z1)~U%9Xb~F&yPi)W$;MAD362mhML7$t)zG39zx86zGFxvY0DKmH2>Mwxuz$3jBxe=N!d`(z5aG?>i}#C;5hYyji2zVc6NqA-6U<;GY2KYKvwbzH#0+qpL%u%)@S(k|0T`bZ@|RE>)yfsCroY8fKqe!lmqzW-)rH0q>qdJ=l{a<WFg$arH`qA9_eE6}+==BX_Y>&-EUV@K<`iXkGd`vhvNX1&bPIm{~>R5m;FV=m;!@XyvvhUeH)=hYim*3%GI@$ePKry1OD%y+M|u2o(^Z-E!CqJ~O%dD#5Z`6Uux1On`V2glQE=`McG-X2LO?g#9SsqUCA5rCGuUg@bUY?)!m;ZYowd(itY9T}5ekofro69sP!kDVI4CE~wW`GtFtL4~eD34bzrhPuWgy({UCY`TziTdbh<OK4+B9b(pYb^GgI)x<*T4aT}qNh9kKVjlhQe`WX*;_wyFecnh26m;uhb1y{`>elW+-*MfMs5`P25kwB3qlI6+;EbrrE0K-cWauKZHn*{~p;!4uHM9UsOGU)y0<x91L2hJ^dV1X3-2HG+uaM;B0uyE<}UaZ0hYE=`P3ZmT(2x;vj_g3F|yv&N2q6|yKT+zodqd8`_hlInbqil%KQ9SyEYErt{>cpCnG6(6eJGw*W<>gNpfroyu+fGtsm62(HB3}n{KU^>ouE@%nynTxG?Jxwy2`{v#Yq1#r`G0YWv+-uTg?ra3&*i;-V7+ibyW$oA-;x<w2Er8F8Khr7z{-LI<MK9^#aC1<0_kU`q#b3NBR~oqs9k$5=-Yv%n+#;y6<kh4pYKmmgS=7kN{g$_OohuPFcX*2*s9r-HH&fvnT^lO=M|QmvcMaabQQM;5$~DOh2vKudcBe7Adx~YWby8K6XoX+oT3v9sGZIZqW+DO2K`4#Z{N&)-uN|6fftO1(Zd>bOYTC@aHw<oeXZ^?Tb#6Z<F=gI0X!Oh4l0YBznQ_{m2wuoC3M6sD&%2|GDsXA>Kh0nSu*zh)szB`WEs7c49j$yh%liad<7$_^4LM^uSB=9kJ=(qtvjLv*@$fmpMup9Cn2z^lEk}I=2g`9P+~hRYvVPpI1)8x;3fg+0i5YDP0#d>EljleYHBVA8BF=lC3tR#L-fQFZqk21Q*Gxs77lX*VA@J545F*`VUvST0Raq1$Gw=>;obPbDCJ%4beMq@8$hcsAivh&<?7qBk-^b&d<IIJyj}$GvEcNiw^@|B8#4Ly`d%c@Cdw_c)<&5ggDmz%I};s}OpPR{MQ$WYG;MaxrUexaSOP@n7&_TR4JWD1Wr0kPciOL}^rD-&@;J37qJa;db<{0pmlF$VqKF9W*n~W5J8Gmw^CpcmW-et?zX*mr-`NS2Pb*;rg^sa8R#CQUGDR@AI_Kx|9WM?#vyB`CCMKnKfk0PRfmxbc{j<kA&NEvSe_#cwkx3PQdTw%w$ZBNBmvTg!J6iY~(ljvn#~y{%LZv5ngVgS(v_=bKR5hZrO&xgEBjW-T`iwE|tfR0DH-T8_>AhQ&TEd~=S4NuYT0fiU;yoVYQGj`8qnnQk@v`1;dXcvct-JHdLQdfz%1P1Il#?mutw25jL)dkQgH6V7diAF#btry{Pc35FZf<+$t}BAEsLrM`GVr0@R)9j#>)QY4lHQgTbkfurRP+7C)W#tX!KnhVLOA7)<=(@{_ohLA4u%?(y#wNCpYD?o!p+>D)XeifP$cO{dHxCiyEV{-525^a`N6HwAPr7G*EV>yODK&GL?m;p#cW5g6@sIx2Knvi!JP3+yX~2f_|`*dR??jMpTFz^R?<;1kRn-oE)>2cY<&&Qq%_kgxojiXRRM;g#~ZAM&(WNS1s5486SA{(tz#+LkR6fyb>)1?)i^DvG@8yT26l6Ts+8S7OMx|w6P(y@iljqi@LxChj}WxN=w6Lk$}ZsWBpn6m{4F9t<3XF2!V+nbjbtec&FE8y7WNUI05mG#XPn=9YgiKi#qzSFO_FXQ?yM5VgeoA?j|)ob^Jr}QIPFnxfJ&RvsKMz=YND#ycP-J}WP7lYUc@V22lbKsG>Ft6uhWHd-x4Ntr*7Tl>F3nW+XCF-$tir^gxt>u=OkOW-$%q`4KRRO!y(8GM34wqRFs0NLya)#Hfc&S1Q_J=JO+T3m1tDsv)wA}8P~IhrFb+tU!yBX@OrvP>M~6_3P}Th6L~Dki{(?rh##+4D9UMG?*7N{infE->NCM5$?*Rz<(z<2T(&;HMR(xXaa3wQHTO$H8keM_tU^q9OnbuC21Uu0L<*2JrknZm0imoEXqXER@dCjaX_z*8Zpkf1#=-}=*uWWtN#|?ThZ({1L=PBqRy;811*c>HYMfYIcIGN9x9#8)pOU63bvv8Ig9C@>SP)R3!vL=N_RIz&^Lf4i6}PHxc~^gHlIUf~ynP6PwP%o^;`x_>Jb31|#Gvs3jbb=87Q4j+9R`MrVvsY%Utbz>l6F$jxFwBt>-WS{3>WD@8njTMZ>;zN|2G}4bB)bGM5<H(Td5uXxO#OKqWvXS1g8a)|7olU;61UK)<30&-InF;c?KYt2}V~qmnScb-CynbBpvW8U81y8775noC-<wVG{oy`#|RDA>;Fhrk4On^DURhPjW}fH;~LU`4|Kxfg+P!mAcM6A{YXm{K{R9G2{Jz=AaN2*Q5?vR&k3l<c(Pj0$1+)~jBXhI%@YaKvtbNZBoeA1)eLEJQ~;v_6hcJT_5-PlCXt40aBV08z$n;5?=!rg{tr#O_PwA)B--x0pU#Entt4_y2`n&RY^zXSfAGiQP!#wj%}zFp=hqw#UoHT&RIXODZa59H^p|mZ2uji~+#ui-4MX>t{SXHD!gUUEs>?f~aI!K<YZ3mQEu&UlzaB6cdUwLpiHN$fsO_!)Nj|0oa)nHRtEd``vP#_<)dKZ{yr5xcgY>!DKA%xQ(}YyMJ~@G|(a#R*5bgXjZVh3tdInDV-s?nz;OJW*uwFBdUAph>T@w!oke2ND2BMypS!f^$LG&F&$M*5mG)~hC2Rlitmmb9N(Q{|LL_|i5Kt;`(JaZeP+sw~CYty@jbaAVOaRw>Sj3+pkzIG??a!c+EWu&V)z0i;SY%CbKHR+`<vMpgdk0g6V?sA*~+u|KsByQ~Kc%}4hpqWcK_0ck|+(+I*IWaKagS`H$2New7;8zfhfOK#oRedaKXp_4dpwD4e)!gf;<-XgRfvNy%ii`_c)euIU(bXuaI@LbNtJqXwi7zAWb9Sbp)jlH8f(@YJUM+(QxP^n%mT`7N!$aE+-}nDfh&1SLvvBxR`^DN-_#Oju<g}7_X7>;)i^OdNe4#b_79nDCJ%y86nc<)-ke*DdK^1Gpbt)=w4Qm+yh+yiUV^mo`$Vhq|iDp0sX`45^6-ck*oq~*xe#6p5RmV$2cK1uiQZ9F@8F8x1sbOW&Z<or@bsvCN)(HqiR!|WOb@6;eTw6NiX7gpZEl`;POwksi^Ugj3r_(ppZA!ieC2C#<l4<5CqLr@i5`IA$%{Da@w9-ufbpUA-rAOsoKE`XtX*<6*evW}>w3i|Rj>7j6QNYcF&q$xfb0C}+k%Z$YK)y#(c|c7c%jgA}cpfX*V`Qn#IKXR|1IK+PVN~>`6ENQ0T;)ywje-Qhf55)WTW}$E&zgK_#KE__EdE_X7=fmF_5JWRgK#4n&eo?gsaZ!WYdPvud$#tS{9SdsG$&@BR0jnZo!&MY0=ex6=t93ef%xbU>JXR}EMh@(PS>SFP^<w%t%ILDeSWYNi=$KcQ-Z8+_H<FdI*aI^G=>iW&=-rQ^4Two1KV&o8!6I{nGdjsH~?m4u4R+HUgA(qc@`<a^rE^f2CGJ{QL!|X&GPZDbK4^#duB}k)1gHkH1(iygz5`&V*Qc6i3gPjqV#k8mLYXsfxXFgxN~z9Vx#MF;?(##;$Hw@#9OAZidR!uzu{LJN%CchHC0Pw2T4)mLZ=Y6NCx^+n^WK=ROmxO&HuIt35=^XTDWx1ky5ZaXdqInSWL=mETvnF>tjm=KXMq{U0PXxIqz^JLWj&|R>_OB$jjRAETe=9t5ykLqg6Y~bC9<D)iHsGjgG2h;z-C~f)J9>g{QsqFFl5%+C6`0CQ1ml+(PrUgJ)rA*P=^l3T$uPe*?XDJdS<@aVCZ-r*R@WbCbo{B;z~3EHuZ+i<sJ(Wd5E@2Huiy@P`nC+b@z70dYGIf|x{=?tY@+sdGBAeQTW1d(k-@&+iA|Q8vmcE-+0W@SgN#!%N-Qf~z-nK}zyijPv~y4_0Dr{16sS4zTgPnj$-y_oU*NLv&+y`6Et8N!YYPn!Gry<-5I@PD@M<-n)NCV-148PR~0t?Y$oji{KlKX}(h_a(BcG9ig;wI=@(lco4sy(F!OxP$-4H$q>plqB?Qdql5fH|10iheBsI)9CqhAAFu%H3;LL}vx4bN7aToSUkL=>E5U*ee?jg!RU}4(n4l?0A9WA(_VRD{?sx{ZhrO(7$P6}^70I4o$-x@6kL`rJUH0nMJGQ6V0a2wwwpeyOV7(Q8rLFz=s@EZ}{Ml>oH2=RI>o2mB6m0)xUq?DOH!Q0axPTlbgnLkq1z|WMK@e%ep&($(*AMXbk&|j<_p9({^uQpzEWjR-J=f?&h@Wne1@`uFU<<OmaxCcPX$v67EUxL4YXY?%y^^q7jZtve8y~?d_%t>vrXXx8(O=frQnxG#=u3`put3nVwBxzfYd-aGT!smxTF<Z!R7-(JW}!Q)f@-i=D#MJp`^5e08hYUqFICZg`w(dq*tq#bmrSyjQfiANMQHtd*3fKL+)K7tn3PSVKt>y4mv4T0|36s!+DIg3I0Fip*G)gW8-fPy257EB0rfDEE@X)8N2Y=<cS+h+Xe185yn;H;ZuBasv-1Q6FMCiCIprn1IO!kAPOw_eke=>iV<Bn{Y7@(MtLeHn;8v+&U1LXAN22PIlfh2@Kq6pkPa&rUyh_>yWv#x2^xM(c(TGeM`s2MT5qa0+0vHvMW?~6n_u9)})x-?t?1WYp^YXA_fie#~1WQ-YHFADx1mfGmln6JhBau~7LN(NyiL4lY4Lre9?vo&m9I0jdu+7r1Ia?7LRs^!E(f$#PG|_>BqOi>@ZF^-R$Y@rnX1**Gx-?~2q|3+P`^qwVIpaZkUD1)g$^QPZYXt2Oqc=rbX=oq(s}~I;BCJI%FeXe<t(m13)1S??N0#hZ1B(8TEk*!O<8-O&Wt^VfuPOo8{vjQ-?t73X8ulA;+qOTnm9UTf=>i^T4@dMDAc}2fh%=`_>y}c=BvaCtGVQ%;Am!5k<@F&1lmg-czyiGt9X@v_-Q@idcm23M=i5(4jTWRE7QE=skews<zHc|RbBx{)CQQ$zJGYbUQ|t$)X6Ghm86)fm<pihq^1mancgMTkJs8^rVRRGR&Za*)=O*V8GKfUp^C+2F@|&Q1h(K8he;K=VD$T;%`^VV&przNPmW9!n$K;BxwsC2<rrJisYcblefbZYZy~c&l&@b=Zk8IF98W}ZvI?nO)T^JWm%kD73cc;p@FY4Mru1!;pu5F-K*hf?~piuqFY4}$<eP}S%fIi;c;{{2*D}c76J9OSwLt{0O1*TbcktMb&q^jEO&hD?FKk1sC;L}KaF`g_ZKaHUGdxmO>BtLI|kN@4l*UVT-uHn)>bPk<IJU~c@jO98f$76TX$L^n=3f$@KzdvS<F3yaKoH%}Lg#8%!y-Vmm{y!L9TVI}_`|j)5Nj}#uI_$tqa8DRm4iFbOKtM=9WdcG%<R>(l(@F4K1w1v#*rxJ7_z=P1%?(RkBdQy1WpeJ!tM2-J!)^>dPA@XQ2}0<OCHyBJ<omzK*j%XcN0N+CwhXVa_~1)^mkym>A3_+LgO<k{y=>;a8<77yGJkZJ{!Vh_*d5vNMUUJ)HEj46GJMXytkAjBciY)tk5l47RaF)ArVC1J{5!@Q91EdES}+$lc*LQRj#OBlqtG~ohE2dAnj8yh6sD&MHpx%Q`0>GJ$S&pcocNP0ACEPE=>|no%Kk_*)&tx9)bJVlM>3XtjxfGEyJibr1jX%~n_38^a~WMDU~C85%_gCtO`-vX#G}vN?d(B@@wI%&mgZfA0Fe&!*vAq_NBZ)d6TUYrL@gfgZFWEAf;7C1S`{@j%u1&@tA~c&l^UMCy$hAccKo}?p#g=%)wC@*>@p=qxPZb0-i@#qbhd**@^0d-VVnyMyDp%rV#zBd2%1<Hr=k}rQ+Yoxsud1};uqsou1dr>%P!Y!D>g$*Bu&OeRqaKU$vhQGMN*;Ds!S{{Ae;-v+$FZwnRTJ7p`fW>0W>|NOOZr%Ty%7-r9;xOTY*qo#+*}LM2OwTW^`6H6766enGV)Slf%(Uwq;echFKU37p%F`!~}<Aq5+0&hLeeji3`MHYb!e`yDfQ3+C@_>MzT1ZwKA2YS*;`$n`knU46CpVr&X<$$!vpm?3G~+=4^>lp^{mOL@f?$IVd_ULEcF?I=tIq3{qz=D4q_rvjN3&`x!A!2?rALL6~;JEH7$8ZB%T)7ID}GU4p?l8m}AA4DGoF`8|*i9I^v`c=n54SOZU}mL5n1lfl8k0Rcc2dOSB0u`I9vnI<&p{nghRbMblfpa~y)=Iu9>N=PZWb&em#GKg5RhBA;$Oa?`Q=B%LTsPxbmfv}N>NCuSUx+u$Tbj;Wo^jfs83-Mq{HBjUd)7K>5Rs(6P=G?G_R<X{SW9R0AdP{&*i^6)6q5x_D2yy@j0$2_f0}Kr?o?DeXAFKlkMJXhpUDtI%uIrf*4hmr^+@><7QjMa3o(zbF#;U5mwJz<_D614|R&)@s8vDTU8szXm0YLx}4j4<V1yl3bLjr_@cZirM=Jy7HkO80*hO%fN3w4fv_@z<;kvu9ufCB}TfpF`YLECLacQ?x&jJXsu)4uMyy>F2R3c>eW<er?jzTWpbzPpApAPkC(_Q)P1=z?S%WNy|&Veo9=7w6-e9RJXU!P{El=Coi=0k}=0C?e?m7r&*{sozD#czetLhwtqqSN@xLpZiM4(Lv|>-GdRjd)Y1J^U2>N+b4EYZ0ORb7u|yna%6w`B!myS*<{M}p8LXg&aNNd<I87v4{E;qxt=a)m>56@kFvGqbwQf$lFNmNb0NBB^bC+)mOg<K<xD2IHm2?qMc$G>G%Ji4$!R_s8jr?Q*`VK`7z^c8CT9K$r0in@y;6Z_WlqV|7zmOy%7&kX?kY#7ZkxV$5(t|7G*O5(gG^7-z+kgahm3tsR<@1Yf-D-1?z(BGmf%-l%Or>1QV@iBT4m=KEE<n$P_1Dw6Hb(RuqA6^NvvtXEESugsC<pBMI~!r)qTo7u0AP4qQp6b6MhCo((@Aihy2tD)DypFRE9l?GTG#7-EW~wT(r`g>&VSWs0^h2+r%9EsUu0BLlU)q*)7M{E1iT}YDP&28T&W0ETF`0`q!x$N_eu^f8-DI#GJZi47zNo3|m0T-aL6MW+B6@j0MaEeG7Y8Z_AdVm2jD}RPIvVX62An^;?cIODOHr;Vg5EEHp?S9UjdNYbTLwY+8{0lq}}A7tV50gY~A>(J`sZWoD>Qfn9^96{t}zP)34DNa)7)&dIu$*GbLs=*8jK5;);pF5es+5aVnt7`qPssnyeA<~W%=^<0J+=4N9tHy==Yf3ckzzRtX!iCGwn14yZ`MI-|B;M`a&=2W(h15pW2t&$8AO@?MQs?5F|4%4tp+`gK@IBQAQ<XrahU)Ugyh(kH1MMS~jWNvg=RxLbvnkGg8G#eKe5YDADS2?mXNqkJw$4Q!Z-<;$dyg{avgdKAeNyRh`BQ-#qhGCcr-`p{Yr0-Z2HCUudnl3s+>3*x1F&`I8Jv=*ARZWVbDrJ8VB%&x&YO6hz_nn=NH5*QL&J==dQcwmaW2YoZ5Qtd}Lz@@FS_$H8g+*do7Lr!i*{ZHKT(m-|taQmGn!{<0#8<0a6^Un7+K{<OG-q<=<ZCAe2`WLtu1eA+Fbj)GtfFvGh%rv3BI$InP@phjLIjCc8oa9l3`l_oP+$TOkf1@<0uacCU|tcAE+1S#j^KG5<v(~6gp7C*WWeKr{w9Zq42pE^;Nbyu?+zdF9>fiNR5UCM2#^0Ba0GmC=wPBO5Y9yiC4>Xl01Q}wEg{_D2R1q?5Z?|S;imWirNb2A7l1oWlY@*89_Fbu8fKC3p6tLe1mu6ft^ph&U9tnS1fX>AFmM0_4zK{G1Sg2_1R!twql0uHvXe*JI{?wZ#%~J97lDrWxy1Z7b1@7xCz(sq%{HLuMTuYYdm@ylUCLti+l(xaO{*YPW$89Rlt;To&Ly(DL7AO51|uz;#)ibHSxllSwI|zS7ScCn!5S3W7cmW1qv*G#tT$%0h_zaT^}fw#m72t}O;e%TU?Uu+pKI)=*3HsL1cTHhB-p}GOjp20VlKi6rx$^D+5YYe9RxZOs6cyWr&6i3inSYz%kF-7aApLJ(&~P+REN4iGXu1l%)C65r$rXZ1mW7f=mR1X>s*ALF*bvTZ+gz}`&r4mbKySh#B+W8hy0GAyc?6)npC5#f8580LmuT02FNW&3!P60!b4=foFrhvbK#pIbx{B0^0m6Z3LK&e3d{jT016NQ0|Wq~8;L;EZ8qPW$7T-SxmEccCAl**Pv$*hf%-kS@ZB-{lc<*%dMYR?&LB7WkoI)mWt*l3WBc>J`}f|HH~DI}hMZ)gxk<0zC6)b=Y8CjBt1~A=vNq-@*|%`xyMC_ebkE~%3SJ<MH*nZ<cbme53_lZER!AA5c#x@~D747%^nCMq1<hguTEIJ2=`6oUnJQF>4cZimJCw>wlV5Y~!S)|kJXO=Af~|tDHB^r5AUSdBL6^&=n(i57Eg38n92WgrGYd_TSfKQ>lN?*d66hVIoR4QKmCE~^FlCN&W65+Dn)>^6IP+saE^}7flgs5o$$&6uB4QJz8W`vDY-~OwV{*N?9PHfWfEotkJUE;U3#ELhq!*ep6Ho->KmZ^fkck5Vc{mzPLLANWebj-+l+BIB2_&VEI0Zx$%qYT$BLf8hFc1hB0B{Cl02Fwnlg!@P79Py<x;Q7{^SY-eAf36fc^hFrE-9bKqmvUVxR!t~X2MFvZ0tj3!WznwyzeF(Q6Rx0!%r3@r(A4Sig7=p^q6p;JXuKqJ&H@-nW4Q}SV~t>#e1TlAQQw~SS6OZ5HOrzQEl9A;P+C9zcawTnKzlQFDfq^n8XyAai03_m54jSlQL&Oq{FC}CAfs0>>tnXNWqp4v&)os>tFzzRZLS$11mG4rQYIK`yWL~a}h94f=9@)$=8wsv|eT+O<5!Ayxi2JXZH?{UajluI|dhtu$j<q{h;x&z{!-$ZH`O=$Mm!nJsz9GzjuIUPXc;8n|6Sq-7cdh#bqJTz(Sf1G~_nr3?zjVKh~RQZSHrukyk_<zvCw(7qi`J#535An!}Id>Jf5{1&z)coDSO2u_{6Sdb}=VS&{LyxlHi^t=PN#%&x(!UcMr8!oEw@dYiGTfpN!uKDMT;Ju=Gd;t1lH-}tK*O0TuA+-iUHTDqtLI+vOw@NM|fJ*n&#;Mx5!V&}M(W<7qx^x|KIyP$xga8&|w4Mk5Fu>xR3Uf#vexeAEF!M1vxM}%7oeWUaL<xgbByf%4qSeIRtAk%<%M;EhQ7dg+?bOjSlPn{_gK^p&U?O5KDkX+*4k4&}RVyK^6b7UO=#LH+uui2iCj(QGNklx#hLXa9rrAHcXt)1hx8u+86JhYXwcy0%;F+q|-^@qI>g`88>h(`hbVJtklcUN^cM{BQ?lg+P4vt)hh&BTg0&<J9u{Y&LGNZ6bDSMSJvv-F~-SphkSPy1KcXMuE5q-RuPXUrrA%9QQfnpa7@1~1cZIsN|H)>QWS8N45T0=Padt@s}H-tQ|3P*;4u@|e`6?Cjvtx)(`~j-0gwbJ3DRe!xF6?Uis^@2Jm3ahEXr@Zv`$OneO5Pf?fL6{8uwu($sR3i3uHPKc_y9y#r!JK0vI$<s-}O5;L&93x<gcP#z~yJIs-Fqo+DkT4U&P5{>J*is^%+wB}!y)f+Tv6*ZE#mV4DrLX<K>I5A40}byv<*|j2Q*jCcEKB&y;;^@j48Q>jC%=-V=8|sM^})nEmFFwi9(cfcM-<Se(*%E-&$*ITPaHM-9M`E;`{3*zh%|%YDfszYhzkEH>$Om|=m2{PdZ$EG>fN=XMjb>xAivPye1a**9KJZ=suq+mF%4P$QW_;VRHtCGc-6ssbgoU$2p@8Nv%xaH7|J&-H8!DE;kxNwsTG@*b)jl@q2ljGm-<w)MjHI~|Cncm7=wK%t_}c574^FUMN;WCRGzu3!eg*45%4+~skDuHU0}@7FFfKE^wYr@@6fwv2Q7iP%qE_xkOP(|6UP%E*B3S}e}_!{C;fOKCWtTWKG-YL<EF$>P$|4qBW6hzT`mIBmtRO}pmCR4`K3t?%03wd-kryWQ!+~^IiMV(dKPcU$;6~p0)2%EAs1jN5O6KtjfP}4`IzzsxPun}Fu9Pt&(q_b^dPPi$=9-5&2*P|Ph5he)sjYq$0fZiNG*XHcl2u2Q)I9wA<TS$oM(5taEOpmnWgRK7KKY#O<c7c5F1os$Y%k%iNU2hG`ZRcDQ_;=48WB3-<z~hRVZ06kVYuM1gKfc8${L+8v1KVWesDP51DiF8SW(K&GZgh;dn}%dBCBTU^EgPL{=?SRF+ZGx@XZVd{?TmA&DUv&F)aleo?T2Of*P!j<oXN(##rll)(>VlQsBF_}?H0arH>MxFvb2RxjNZB+!>?hw{%Vum~C+UTDsnr>Itp1SFGRRCI{luR1}=P7VE+%2i*pu_<gE0YP$U1tniID%I2XXQl7r|Dq5v;IJt!0H9{?$)m1nQozGoASZxr@zUmj)qr-%yZav2@!SH}#tZsgfD#r~wj*eGa3`{1-*k_U+6x1#vQ9WB&0H}2>w3OpWP&_EqFOnLnDY(lgAY@52Nm5+1x+~N&Y&LYACuD(NMlaSi>ey#8KJ!lk}bZGSpfOdap|mBxWm%&!6?%E?}k(NPlH(Ra<66yGNX2i9tCB$*@RDz79Bg01h=2<RH8huZW6gDX4;`R6dkZfFOUf~L>0r>aNrW#Bcom<m}Yz?45Esg`xUc}SYoZfgrYG*<%%5tP<LlEb9q`vUv9*v-3IuCn_0FQywdaJ$NCd31bsMCEm;T0F&p>!>h>G}5gG#G?Bv0uoX$^?Ep>H){vbegn3_^xh1r3p(P?pPl46S{!@|QoV5(WsVdW);(lyn<q-+&`Mor6(Oj%bM1Wx(tw}?^l)4MYb?*P6)=WvgveDe;slN9=Skcs6l&@Pi*MZNhK1Mf1J=M3@2QHUB4e<E<+*hwM1f+2G3!;kt({Jr6m0{%LlzyH^H=Ub^wZMHj>V0!aV%E1s(QlzmG=OCE&bgU9Lo}+k<WQ9nZdp9Ms<)=HSp^E>!exQ^U$|iiw^}WzhbAJLsF9dSN@)6XXaR)9^@c10U-JC}%ysP{@@Kogo6R)*yKjJK;6PUZp%Hb-vL|TBcrTK|jV#X7-GEs(WyZPl}qisKGftJ+hISxU?vcQwiQS8p>D7t|SxZ<9{+M1KwhWMZ{CMTXfvR-z`^oBlKC1R@8MWw1a=yMHIYKoPdimq@M5wP1q>-%8lBEu|`jFg<@Mw{|R@3=%zt7Fj$cN}ZYP7%BmJHj=xy`y&71{giOJQTs`#Al7`KU<7VA&e8^Y@->~D{~?jrxNA_r4Xbs=2cbauGkzT4{@^pF_$p?SHhJ@*c*g}A#IabaQKKzh!F|YPW?>X9on+W3qRFztN_?elf$~&bcPNc`jC-kT|V;X5+@d~db?EV31Pd$BKJ$2-^hl|dBta1B&RH~dJYOjsh8&|F&>s9)_6v;7pZa<j!pvHOY&O!-(OuU&jbTeL!G`Pq%Jq+N|Z8n`3n6j0QP$+l6@_b4p&Of)3;#ynv9s@_~sTHgc}{E5}ycNt&V#IW1pj2NRUI4EYIpDG`jsk52yB5kqTdMXLiQmk#KA&ST?9;zH5nZY<={Eb+`S2`#+cZ{rTCqnP}!MXbcf;g!36DEFomUlM)a*df(fNs+x}_xQFkn8kwO@EC3<rc}l2rTF!H#d}O}wsyPBCp;hcAlt?vWwK`^&5ZK;pSk~`_5)G9OA^>P3hH7--gH{A3gBFBG+P;x36v2|57QorL(}2oNSOfrx?IRT=vCjgcYKgO5(v?XG6s4>viytdryS<s7bdPves3%kVS)tA=Sp3tb{oV;DHGrTFGtWzw&`t{3gWs+`zQ$%17evIh2(^MZE#%jnA>XrL=aE&JxqFe!OxZdnrr~JpT(gV94`;u(Ps@OneyY=}O!d}*8euP-yWKh(32JZ=G@?=Dc|W^-c`|5KJ-LHCFXdqds=Nbyyju-giD^1RvaCkSpTi~l9$=J`4B;+7*6ADux^hQkA7L}+A&Der;$L>1+Ot&k{b+j95Pa+Tg~a8k{oX8v+Kl~#ay;c^PPmU+;sMq&Ui*<;?2y8lSGeaV!qS6l#YZ%NB3#Zmx&6`{9FXy6GYuV48d4UIIRdgz{>o=0Z9^kQqrO79a*fsl9+Zo5yRzXG(oBEFXX1I}iJJPLCw)j&pm>@ffcqpUz*9hCDHiH%o&!+k!yWk7e{ej-BHn}JjM3$nTMWTJ$r|fPUdvk&eU@Xg8u)?I36v0zQ<o{&76vbtI%&IvJ)zIX$?TBxb@md!0y#MFjKI*+%*YBojT8?(*kn|P%_Qk5Kap0p_$Y{{uhhyOzpyH1F+nWQxl3b^6ojxetdVf-Fr94>OvYv-;i9m2jw>>Oy2#!3Yg6MXUoCD*HiNF@+>0SwQ4-X+QAZ5_F%4IlEBqR_z@>>}6cpEv@N^1?&;1^vDWbt0$sv;i^esXIPLxKvTQV`-DJ`QloLG$M2N~(mZ={J-{IqLaT|QLdPz2&xV3B8Nq4p7OpV|~cwAuF7y8uI&@|ILuzlVvb#^WX)W)KjhFhQ`<*kT<zuGee8E<+15)^JXVAo}C&GFD&>#0oXQgyLuWVvvTK0AVf=hcdG-kC`MA+QGzFa~=fMQ#_F$T+pU;IaL@AO-ErJ4n#S;N*Ppsizc>A6%RV{NANtuseE}5y>TFQ`+YeIwk-Xv<iE3Z%=SmQAdq+;ThJ(9&1eYPi$B4RhF8<gTD!2BK@GJ&BFh~^m_T&7UmBEJINAFlNX-Pb5ljm~3NgDmZCLj+^kD$)eqw`PnR)pvkYTzb2wFKGuRtnPEPzc~WC?*ct82CYtWxfML@rPA)Z?YPN5?Z7b3{oRtyI?Qe0D?`>L|cU-IxzRa3s~BaTB@5+s4w*ANlVx3D=Xj2)7^=L`X~(qw+!Mu5j4P8&Zf@shL884*f$5`GgVcJ@_RkuvwGk)46V{?Cfcm%!khJsQRYL60~&I=bIQn=&OxRht9&ylWuPmw+m`JR}AEujJxY_VOQr_`t4f&b<cIL4|AO~`$M&E4-qTC{LfBLHnZk-f>o$^Fv9$H08`{b{_<~{&}G9yZNoEsdQ4pGMX9!I_fk1=<-1Vo>g{-@wUyEeH%yyHxHp@g#4c(zk@M=MF%vli@`T@nrzK(Fh|d}`VL!|G1%*HTylH5ee{!H_a)$EzctGd-YbF?Fj=*+$wt_(O<NU^iSTa=sI|NaGnw!D4Y|8(q=;t>yxMCclj2_K1E6>wxTIDXVf{~d!TW`{cO9&x3?OxP%*p{QTaAs($(p^D$B~%=L^xhTF7?z50gl9MPP_=niyztwZy1z#9I&f&%q4-(E^t32tK*7~h&Blh$FT!l`$g=Mo^14-pnV<ZKT7#<&P5C|6$rKTB2aoLYBHhl%b6$1Uajg3eE;KFtRX_kR_rEj8H=qiaai+Kg=uzOY6cyF7gHVg}dQ}%NB8&)t^e<Bls`Eg1;wA{p)x#8t!~$m|Ucx(l!Nr6BkLK^wssbH{cgXKDGA}2VLL^F8KgWo$AEyZ_x4n)3$)7rfoo=9t7Y2Y(=yVx(#z!8*!?Yc2sATf_57W6pc{%Cx^=F_rm_DsB$9*iuR8ww6_%Atn$(qMr7`&BSqhhEA_s?Zi^*30vXz`2{>x)Gl<f+by1&RP1BFi7AIR2O0%PGU5*7%1E&$z0C{T@7i9Rd#qPOvhU_V20=1a6dcxv{(wL_J^9lPWG6tBJA`Hy4nDRk+(>Ke-DIffPemDXX+vLX&Tc{>X*Ur{+R#Cz;B(WL{RkQq}+z-XjS`skUiU)O&*-QCL7Ao1Bqp>s9^`j#5MPSFe!>Rc5foIu%eqr`FtdI@ksPJg!0{5`90_ASZ5bj71{L)w-=f0pOdpE^r~&_JEqaM0zYXygJ=@cOx-H%0Bkll`@Vi`#rS64PU426Eb;ycRs=I33s6v$O@;CSbQtrm-=T_Go*LSiA~e2L$oUoh!O<u+<@|Z!qnlZU=ugDJodQ`bxVU$GLz}Bt31h?O9OK&Fdhifknso{7=1)VtBzX&m5_@qnX{YBC%L6x=&CY*gkwGCM*o${$gqS@1UXKjOIAL6TbftW^|c8}-!hV&?T!Gui|5pknN7=8ORiX80nJEm43u3AcX5{tx_mSK#+$LHj9D}Nqu?**T@3e?Mz1>~xC$ASB*emiwd%?Hg6T7hLydw-@<9n_tGO<Lp3^cW1crB`wj;x}(YJKLL8%+NJ8$a&OK4KXhD0rVsjpBg*;`HcNRAYJ2l2iz$tiAP1sX0bJ8u<?&49*L5dlE8=z`~vy}RcpI!f~6nToRVph%GZH)?)_hTt$+U+<Sg4(2d}1#zy}fE<H7X6LO=_=lVoy%unxXtL-9JAh)_YbYKXCh~7<Vv~6_!GZA9KD=E$CPC#O5H&^m9}dQ4^#uO3k*Q`v+oEpQI05c{OPU^{(JI)QoFhQo6nJ#&h6kxc@!nD3Ap~O48(!ZnoHrI9kO_MMRjn*?Ff(xFckIkH^>kp&An5MW)CevO7xb(X7oCQM>8r!7+k|$v>sqkevfLKfow1Ig73XSTv?x7Sx2jY-u~=%jXx2;RhLGZgv&DL?#-I$VQ)`@-ZTUmaFZoHGz45z^y8;#;bp&D4n)66juuC9ptFvrkY}*q;Lck(-&qs_+?=OKhezYfJnM8>wNZuG_3DMk4Hb6?6_z0lmm*Q1BlROTCWSd%yV@tqK{|JXW%r>+JtZ5R~q9|&Mu9J(l7)G|`*PY20J`%~2{(cD0l)1fyPI^NfoWDe^_-I%vbfjbe2}c`teT^grs;|2aKlmOHQ{W@~FgW>_R`dq)pp`%>NQASSM_!|_3cNSJB=#D8**4qSw_Zc=(oA^M3lK%KG?5B+L_I5@GuJ{hqYeT7!n*$97eH8pO%B@3Rn~H5k0QlUm+$$6CUuhF2S&g_b7Xpf^;W=S62qi9CC9%M3oDfj2{t4KqYg;&EtMXGXl6@23qRt$wES)9z`*!}oM(uPhnxdiIuRDZDOUhfut5$Ry2$0Xb{&oZM#a*B(F+~K*JMsb*84DQp+cgWe*E)Dti<m=!Lcwql8bX0rGt{_WYAo6?qQ-WBa%grECr~EP9=(8iVf+sQlcz%9vAF9NAtCt$KO{E{Eg7j<@J^$vrJdI)U?}J3LZGR`HjO!ycmf(x<}_$kI7Zf#6fQZ7S-Y!cahLVOj9{4_%`D~w*LW!uG{{x83%I2!I&uv>_5a|R*pjR<#HovmQy;>>=-F@z<%4Dd}`pq(g@2vYC~GS-2=L$Wu_Rii9nV&bX@ca_>qjx2nw5`^&wGX(!yx>9h4XqzX^8wWWs;785R4ItvYnigf~wd|1;Bu<=KERor-0Y{h<6coV2tIg{;5kE2g5boI!F=tR9`#QygS+`Gy77m-h0{kmBh%_~0nMx*0wckr)x=DjQ1nzTd>v&5jgnZP3)9=O#2a-ou2oV;Jhp*BIFZbLG+!hPl>$A1^UtKtDQ6(-A}Khe4RVoD;!0zUy$vN5PSvRV(`&c|Y|2Ib5f$*aRUTYLTNwnOA~HzDRnqb2Q~d(Eul9GKfh|H8p!cirD)2z;a!wt(j-V2h2<^gJ>uhM?`YwlE~tY)Upf1B3l9sxV0;>_!a8nIJrb1C;^;(<u3%m&QHJI`>i!AvT`^Gf*j`?H|di`2|0We_*p2_^nRsks%$jX;3BW=9U%_~$R2B?wQsD{#$!QK8>)9wPS_3{uI~tE`-__;9%Q&M;bz$bxp~qyt#dGhI6?^_!gkmMk9_vA%Y3xkl|>kT5OH{o=lKOtyd?j%oREHcZ!6XF8N{EOH?`}b2os!F96rW(;L6y}F0itPgiTaiM#U)PxUkM0w?5_RPRRA!oT?d5L#m&@b}m~7p<7oQw}FL5ZgAFLmAwJp8>@Rk$Y*XJK|UacXO0FMqOQhDds3<6KWJnl*T__<M|8k4DN+)bot`_pOz^|SfFT!`j+YC`5`e~J=zS3MgZ&R?Uqgk!FlDz-xoEBIB|yXVC7!m;M~~7-QS-UNwn2Duq>pqX?TnS@728cS`%6^fvn%lfSQI045;FXiIw?=>V}+vyNDYqJ0Ez6dS7+Is_(v|C(oi@aYOWfI>g_G6?ZSn&=^b1W+~^TPZydJLA~KE>R3$1hIYd`(@!Js`4!LflSeb2bT;A>r5Xv}W;P6a(pLVU~C)H&@9ZaVx*Q53i^S2E~&_(M{sWp`f4pz~tZ$CNS{Fd^JKB`sefeiT)EvKBvtLIM~g1LFZtIbio=eKns_3*sm!+fw?(5&D8#){j5Jkx0GqYtVKNfWBpvLh#x|K-=c{HAcN#{<j_xNX>HfC4BVN{nqpZGY_azWeMWd-)4;j#-In$R@BI`wkapT3*1ec`~*pC+68@m0psg^E|&z`HWMDW~aoDy4of42X4*hGy*eDUz-Vnb-I?!=XHJ9FeE6?hASy#su$DvU+wA(->7`cVfe7F4>EB#X&XGql;4^7xIjn;na&p(^`*$<#f@PpDKfDpL~Kcg)!R^nSH^|Auy^H!bB{1CV3CQj34s|;YeZ2xLTg6>9IefvXa)QQDKzu(t2zTT+YAIMD0GDFUm#k&V*O|)l2d`sQx&<2!fu|gt}~;rsn!fU<M_)ku6Owbp}Us>j&UYQY~D~27dV{pzC<?H;t_faDb)xJ4Kpi9C0QoEG8_`2%}aXSUY~h;UI7C2dJ<K=I{})20_oIB`Zg}|IXIB4jJBmcIz_Kd{7xLC_X|T4II8N1F+DKZF<wLDD@Fa1Np2k-{-?C4vdK!rSNEa;84zZ7zpc*1$sE<pl*~LCp8RwgldvQK<69#0J7Xr21bMjZ@%@!rA?qkvteFk0CdgMATh2;KYVDywFJ@YOG?4IJ?;g755e~l@1+)RRa-tI}$agl0qovpA90Nom%nt*7mA83V0J#ghiXa=zjoy+-chJh@cdKs?SE=?5J6vt>(q8GQ&Q>WrS7+0zaY2C$-sj@&^#xrs^ssUxsbk{dZ(WCEouG@{BN3UYJ!z%HVmuYBn^ofTLA`rEVyIM#Mku#xG;~e>lSM3fWaDz($<Oid1;`c!brgt--;Rb`?a?zv$xx<6BK7E{9}%#K{P9qlRFyWW_+7b3(?k`r_))bAcr)_J#$82)Q4bxaG~wf!@_Dd;GWtWiI1M<*LY`%Z%DIU5tnVLef6h0Bac3e6OPGZv$m|q3V@1rLSv`9zf#siaE60;eHf@W@dY@F{D)AH~0<If-?8A)32R57)E)|7bi8KxwQ=sdFTmgP-j0b`@oWkwUHi7w;JhXK%UP4lFN(KxcIHegKKve6GNbqRkcQZmxiJn`BeAzZeu_}IjE+=Wv=xX%E9Sni7vK+fnEXZt)h3mpu5oI3Clg5!}GUAS%eBD6S*d@x=LLQiMq10<$Q0M}h`_R64NBi7FO1pZ&qKfz2kIE-8D>O#?v^OXP>EIUBz`TibH}T9VNO1gJRoAJ1I62pH!OKKP!6l!sUR8??hKsRB5OmDPStJJ1!dOG6sH^9=^B`aq*--#EI`tR+)u5gBi|Migp+j+1H^TT1*PL>Up*J-`w*CC3s*t-eUIHHEIh0%Ap~h1MH3_aXCFR00YAwm;jGw?CL!ELtENd`m^lm?fi)9EY*A`-P7^46gb3b5C>LICtK&O8rHT#sdvdD8^s%u-hjx%#!nCT+`c16)Qcv3TPMNUf2e2oCQFfNUbc)?ULgRhax^-a6W^WHq@!KRrG`%GM_XUC-y$`L3R6b(ac!4XzlSG-pB6N?%ot=I^1p$Km+br7G4sAi3dL{y949Eyl)agNAVe&1;9v>BH~AP^Qaa~c6r6)Q)Ls6K*=5!LR+<${KXDtge>)*#$xBC3NJQDr-zQWKU(f_qEYSluM?S58JXa*3{EwH`j`UsQ8Xis}=2QAO&@wCbtQ%WA55iV^Hl=E$RQHJ)>=P`Wt==KHp5Qgz~v8M*(fTR{B4B>;A1YT~Ul9|@W)?M;QqPHrTUYLF62pley7A&F6|&)dT;gS1wCyq*e?l1etUt)fSJeyT_;$__X>rRs(P5NUAsDs1aT$yb)kEMZdvItC8>W^zDMYJxeQ2CF_!6Op;nAoIHrC_f10v_@Cj<x)-gp7#BEyL~KB*~YyUA@j)^DbiIIF;S<yg<=R0N${Gn|0cEG_UCkNRsQPter7>EB?*r10ZcS<228Fme*kX1Jfn)10kjzoR)!NN-E=+7se$mL%r73Ljw9{UR)szR&){DtFcR_Wl0f(pzui?sSMtFac;>?gJJ&&;UKi4k7%8@4RjrJ~ODNA@eI)F8m-La62I(S*6n;TnliGe>?ZPcn`_q5RDeih()V;$f)fBDY3!|V2%v?;>XBTQgF4%&obDx!WrA13B_dS;{#@&KdJFT`}5q}>iPB06b#jw^9Wk7zMum0%SdX=ttG*QZUe{4yloB>l+pq#4G=Q`LE&t9LK%PQ{`vZr5QuD1jFJD)Q!8|j~doLI(jg2`(#$-cvERp;aXhNq;`kq<g3H@a$W?~|Sj+&(H*k{CJ%feRL5?SGxUl|F4q1|A@%@s4oXHtkW($UCll@;L=Pa8ptjccO7!6y~If>r;<0c?t-ZX-SNOB)L0=L`ka3c~|yEd5A6CERM6ycJI>|Q@cxkp>ylV0exbBVO5!O?&|bLgfI8R5DqqnPa3LW8}ni^Ap2hNC?n8Y@m?~&B=sg)OoUB1Iz)`EK}rXJb1#N5+Mr1!x*c<QPm!C>^M))p3w(6d=Z3fNX>3||9>?++@ccKb_ICWca7jtT8N@bB-4=~b3U{P@sJ_3Am5_SS=-;04eOB;XegB0P&}Du3NaKUYJ5gkRa-x6&qRF7AwO!gdPi9%uc;7RSagrNWlHxezWA2gkSe95~QGCo22c)LBpjihb`;Q!!zj&H8q<x{r+s=SOxM6V<L5vh@Q#=%8+-m{0zK8mFRm(t7&PZuxN(Dl&^qPH&$cGx!YckAYEZdS0LUqV=NHIRKCJr6asb!LZ^AgV^)(?cnU3U9L_pq=e<+Usl<OxG&Ear}pM;+96h31i$uCy8^{+sbckb{|PT~?;3=FrCh1`a}WD?)A40+;g!;f|)jLnHyzxAY7<ggfDUbqY`TAi6sKPVD2N5B1mEr@9n<lxK1aBS9?;u^OuF8a%dmswZKC{(YhDA%UIUTzlE`f2w9}qF(zeP`jEKk56c=rNf$l>Wh|>a&R`|?!GP}<XYbwr)dI9J+4<24a$Zr<R!<L5(Ux~TPgz`F*3T{N%zV5cZ$RjiAshgBf2YnB8h6NlQ?SInDok!w>}Ccpd$nFyFRM|K%fc4fW8y^<;NJeg|wdjlIv;EZIL)r1q{d5PLa_;vtiVG4G;OH^nW!{(tVWwZY*u*60D}-$F>^KAYuAJ27DWKx-6~;GTB9OD`3nph*N1S+FW~uryZn-MeL+>2NXqj)=TISA<DM;(yl}P$)g5R=XU$p$+}A{6}VB#nW#zbWv&)S)|t$iiP8krJsnH5&iu@PO%<=`Qrx6k={2_*9Tf$#<qi3r>q1z5^dr5{!#gxHX@GZ5u?^M@Ha%ty@(D-L6kync#9Yw}7mayvY;f+1TOq!)BYMT68&w7cPqzBf^T)~TJr-DxzJ4F0ehTh4q_bHl97Q_1E&ljN#s~EuE}*l{Q}QqIDahKxed9C0>>%Ml$&YY|I{!GMV+z8YcmPzeS^J|A!bCm(RP9hOi3V->7BHBoi`k<GmV_U$^uf(^koMcTr^9(JCQSwKEmjhUHDZD;Go@t-xbNRV?@GE_@fml+nne01(CfS_j@B1$S<<?2t`kk{k?WE+hI>{T>Vstvbo3>VP{-nWQ!5YLjT}lfnlU%eMVt!{Z!c_$p8s+xGUBp<@hKeH)H>NcfSL&@7@sgoCTjNy;~V6?u3(Dj$|id!2wLru;)d@f#)yG_lj<%5@zgF4^fMwK^|boKnk5E%9bI`?@v=w5#&KkkvM3WF30$h?K%98BfBM1y=v>B@Ls%=VKm?@-y<^9SNzyRS3cOH3y7-kQ$fNbZ=qlYsTUIYx-;v6rCV424iq%-?Xu1IWnQ$+|$)~z%2G(hNuc%UmQ&{|2EwSbCmpbf<yV4pvKd>f8+^p~ofIL)vs!)>nY#CsOT`+4jb3N(@DR@i)IyO)*N6f=vOti-|WYUopoR00;2Y}YWJi)8;{V?7=9k-&UwgO#%e=|fuI;K)BnyZ&z)>r~-&Tz5Z<6~-#Cnfi&s^b|fS}8!Mmgw&6XZ94L@MahwG_ezpQGt&VfY36F;s{rV$u<Pbob4~mBKU`-3LSiq$l<Z@YL~6#ozVrH+@57?aRu4PiQNw+)W3SvX7xm0pG0><4}go%PJX)A-x^K-H|+-g%)v)iK(ZmaJc87m%%mSadvMFe$kWao$#`g5@)CPKK@^7VF`aS>&y4+qNVXK`{}@OLd=0?|xz`9}kJwXV^vq%k4^xs*o20u3ujpmR+E?v6nnLu@fT};-1A28pBW$`2w_2p~gEw^V4Ub>)SyosNmelc8?uSos70U_}zLZTo9#>caACv+&vQ``?#s}~#;PYuvrfqu6I``CJA@aga-3UUHS<3^$xy(iXR3%UDxfXNN&gRcCfGXnd20>lgLcQyLEKVTj{=l2qPQjp)P0jrxF`pcMB2Nm%I!7U-gRmE;Vo=r{m*^3oG1{PTDvIjnxd3eOPmvlK$DW)5*ph%)pf$@Bb_qVZsAwD^a?d|0-w5KRyfE%k0|T%mOcHPUNNJ5!n*NE&Yoy;%hglv7UGGT1v0kv|A)xuW6)`OgaSuL=z7)sY)@Z|9*x)}B@h1=sq$_2tzDX~#mgWvtYcacywx_Q|20`Y{{Re3M<w}nrNfW?-3FGK6YuF?<bbg~%#D-7CdNLStoi#2pT!}@3%V1s=)QCbFIX74qm6?FLP1%*fDw~L8U8e)?8^|AETor+0<Ene_P%+PU6}XKwl^FC`b9}9#e4Q<4dOo4X(Duv?jTs&`rO#bQ;3d1TX4<Z8QXaoBNPo_l@sK*l13vNe@zirIp%yiYP>1VvRzY+A^QGa!^;vD}&uCQ3H`GvmE=jmwZikrSwME?PN+iC@qi23P7moPG{pi|+FoA`K^M~;CmbWfDRYYF^3a%2io8mx(@fwt^?i)qCp~!Y7P8G}Oz<2o63q?nlnU<YKNZ0Go=oS_nbyYoliQdj;%ISoj9QrXDrCz)@$R@ifW$p3HLa0Nko7r+nCK(;xS+ZOo*drrvF6S`yPj4@w7Y|ox$@j9&UVD=}b~pUJ3TYoqt;}>^WE>+GY))Y*EiCn}1S9m!phCS57QaQvx=2OsD%)o8x2AL<)@B87`t>PO?`s6m<kp26h_chhBh$E5y71_+ka>27hm6iijEc?>Az#-B9a4Db2;!ZFm}f@b-q$BBo-9g5-4XF73-94Y_hbk$JT_8MzUp9YK_lY&!}C6Y^H#Qw?Q5ETQ7vhTip0VrJ`Bv}vOWNauby85=o>=dWJ~>;Td4m&wZh3DFYlg{m!yUZPdA+S*TTC8WN`X?7J1xL&XKB-ebMP!N`Q5fhB%#bdK%H5#|kVl&X#7hw^}g~Km!~MT%x-9{nLZwJ(GN_#3{!`P`<}Ry5`qkP24+3Mhd{Ar{ADZ0FEFh4G}gT7o#!$F+$yVM&%i;Nckr?w!nG0b88_hg<0LD43s;zG#2%ZsegmT_ln?!<P`C=GkUW2B5%_>m~LP?VoO$%Y!Q8G3cmu7ge^&HkrkC;hPCL}{HV9tR!Q3kRMhkayX)jo!mFY!M4i`h+pfzB!W9rOo*Zx4zY$HZL)g+j0)le$$Dh35W#yJ*Ss?e|VSgluZL>d?gF3Jt!ZHrs0Z2$#>IIc(aWI=NHjcu96h#(oU!IrnGW*CZ4Spd^{PO`znv8SCef5|3(RpLUQ!J&y6S1x$;%DSDZG7K}Xt;5lBfwfEwATI+r#*6f;CHeBK%i&=e-9X9>QPA^N;zy!lC=@!q1<>!-{Ys5$Q2gE__m;aiHr={1l)6*`ANh{Gc_Z?C%9Ea*fT^~TBjNJ=(5De6;hr?(9ej|TmYV%T)m1qBm~<m`24?9wL}vS!s_`P0&r=fF^lGHlg$wx$T(?A@zI$RP~$VtC+|&K*jAxC+5N;ce<z|-f3}>v$E1c&)3!8u!*YVDLp9`+Lwpt+cDYr=Xy}bb3+_n#Yct~QbccnyKohg3ODo`Lo;n%dhVPThkjV%Scc<yTMqrq#A%Z&C3P@%>(3}`KV(xwA%pbS<q18d5LhQg<!kY;~HTTr?`s^HrWm|MSz8`6k@M%L3jIcx?5NC`v`At!$D?r2uMkrn}^$u?EKe+HLJ~Jcj-h`260AX--#Oj$A{s-HLjzQA?3EfEysXr8R%{a}zu&70j*~jt&1mf7Fur+O5b762RGR}NvsH2fH3`@>K>eOKY;a+HF$RVRKV;{diZbAevs9rcC5USMA8cJ<rkM_S?5}a0X&)P#v>$nC12_+wGY0UvJ()@ELNGBb!hR;bs$cEV|^z)G+LkQOuWE&o#Fnde~Yo&HPH=i1hjludM2&*mI6%GQo>aq@$@CJ+l$fUzPSw`0Jiou>*O6QnJ-}?+=V5DJyXgVv)&P&VP)Ln8l(||8*?FF>!&(nVKB$BjV(h94$`JjK&?tm7D95az@8Yp>RIZj>f`={@xonPuZ6xOkB3!@LUMCP+ITinYB+eb@CTdZ@hFx+6pQWP7`{w_O{O+RG^6}uLXy{MPo?ZI9!UEXv(XwCb`r$<XDPHdGHItPY@K*GQ<Qp=-<!2%CC(cOU#TA2$m;zPwaV0)|#Z)nkNJr4SxbyN>TZUjl$gZ<#gPw2F`<}Y29j&C2D-WWs^)+_2e$7NJ)^HyH+d2g8_1hzou;w_oE8(BbLZ|asSmKqxyJsecj*RS8YB$ly+8V0?%$2%*@h)W8rj8k|+L2Usd0ZL{R;f|jbOgfJdY$-nAd%$O%f?3$Y+C}N2o)l3fl?|eV%z{2%1)4B2cwEfa{EPs1P;?-k^55co^$C&LfJDrgp1NZIM`QdmCJRY4i{iO5q%JF3PcIOv5$y+P{POH&+aS&v-|qEn1P%SRj7|LZoR59-4C|Q&h%V%750C>z9e!3By+WkX-9p}E%k)#kG7kHtK3<PPn|Ka(8k!A*gqcU%)`VtloTSF(?Jg%TCy5Ho=SuV(uF-g<_eCeapkVn)iQ&#h&6L7&XFSTW*ydnPXZW~^qfoq0q_^kH7Et+s92Fu7id9GMq_Zo>@tIaxZ>zM1Cd7IK&wxNi@m^%oHl_#>xRMw{9!%j`UIMrG9PNJDj%@voC<-yQT+z`-f6o?R`jQH7KF{8Z45WmjJksKZKnNvfyK9I&KbZ^BJZ6Z7H}jNs-_(Q95Y{j=ZH-Blu<gR2ss+wknSJxcsB=JMj1p&2>SON$FI|?lhSNOmQ<OgV2*On;=Yp^^M!QNGwmEv2eZdwaP{l-1i$f<}(&ENCQw8*ib=~nWHo!6vNRbiAEm?)$dQ%RLTIV@vM#1#8r)50Emeio@QoHBE8gYGO)OjRHMpj}nJ9O(p5zE_|7Z%^A$tC`)?aIm^+AUqBO3XR?17U2tyQ{<k89UCt-qPUBfl9>QsFw?<IwcOc7FYj$^%VWGSLbpT{*&4t%G-r5l4T1(VQq~jP-ZETD7I10p?9q*<fx~{UTdf%c@%_lmF}MBm`HL}I4Z50bYWUCn}T-FV)!GRmn=JV%T;<c)=W*kt}*_kGTsXVQ_`wtQw=r%95;$q8l0Yb4L)$;+zyR1f?raaGSHy-?H0B=-@*`<t2E+YrRBVI(NY-fj4ek0aaVWBP}zjtd08~XA0_Z43jG0^6%(j$YjG}`l5IZRV2I@WC(Kjn=22A$Gs`b6mI>~u-YnjGYO&Z1>R)=EIY5YNDJOY%10{GPDX3R+3#%48Q6IHp8D9>iMd%sl)$bZerx1jGe}$VIN=?bQ)-RZg)I;}GH;{xHwE&Vts;{RKvMc(kxTFsZlS6&RN!D;zicS*u7zU@*`$|y=0g`5PsnU6<Z!?ZDR3Pn+sH}|ZKW;ac2!DFHTj=>-Ira>#yNMkOe4I1i6eB{YX6|!pd&|O<rUQLWAV=jLi(j>W!|ho%i&-Ss!Cby(259CtsiTK_aV~-6c!oNmW^t~Ovji22jKnff-00_4RL`X}47<Z!N)7OZ7D>^4{Mdo91*K?CA#1ifmUNe)uBF+Yq2XSbA=~UNzIb_k9Zb7#nAvUzRDpC}1*-)R7k^GC=)p82w$FQ4U1)9;4Ni$)a|Oig3Wf!JNeZ$CZAz1=Lslj-ljD{uEu#P>(nhIohc+Tl;{7A?eS2M%KsJG&=8SQE{M=7dVLw%$Ms%*0SaU@pXr;04x>VPR`KcOm;>u-GS^5(DdcOa02GV<oQ;Qx$8{N2lq!Dp;V|kl({)bgH(7!Fu>PiL5eeBHB=u5y7XQQL=Aj7yf8+hKutV^51&?Sole~u2ub=KWf&pIjHj=@|)#?|X6J5~q^zrNS%)N?1gd>1+4H^pTvGKooauh@s3E>4XYM9kuL_b<$$V7I6{mxD(I`f2;u0bsa9mdhUc+zX~nCu&hSt=1}6WoFMK%K?>;SVh@Hz$54V3;K+YnMj;TOTJDl^e%@pU9=hm-9@NC;g&d3OSWYj$#xtRnwYk*g3g;%n*a0s%zbCq=rN%1LV?r#6tx0v6Im)IB<(3QtWYOC>^Fw@n=<+%5h<T1OiuGSfMN^rUEU~xvzc#t#|fs`pyZq+L1@eJ*$byTj<0|$o%=aqyt7P&4icX06}E}81%!iQMJqH%{#YrXV9Wz#W#ZxIU~G@UoW%h_DWN2fOgNSbQBZS5y*|#E!QvTe&K!{DfGQPOk<c(ygRzlIm;S0>{%jGg4yvYLaB--=Ajr2n4V+Pm=Mu0B3M}AWd-M`GudiZ@xun}UULfrJzGt89X}L{9j!im%``vNV^uzowFwr!ug|qK(4&RcxNYaR!fn*E`-M;zP^o6VG7w*@d=#VHIZqDJ`GGq9oE05|{l`b*|rrPPknkaS=-Zjb)+>c_xqQwT=%=6L1kp6iQv}A^M6j+RSthx5pgS18&dWgns(t|LmV6ivhIJ>6hIF>`D5SgWu9-ng5JGkS(9K>lCSt%bob>f^$S5nT7@p)2BXM!tIct@g!5*lw9H##Iv^ydOCs`V&$Ub0j;)adXhM!0~TaanIQfZSGj7;z_Y8T&Alno!+|JxkhycKfY=Jd4m_c?}3JDGUc&h^Z)gUJUP5V^&ymOfOX)42nrh0}c<R9#LHosz7%;DIOm=>19p+@=eFWXQlB+^)#5Yj`1^4Rf)w88t|`>DqOEC!3n=ae3vSI!z6~igh!GD5Di*S{3!Z)LD+Gsb56Rud1A-1Rpp@WhCq5NfObw{R!%P15v4*{S(V7#crtFN#f})4Og8KV-JYt_VZJ(rpOth+o3r`ih?bJ|U2d+z{XdBXgeu{FNBQ%3^Kv{w?O~zON-V{gme=#sr`Se8e#EQ~e8&gP#LWyrY*F?|=~(z)hWs=@$O~vnA9sr3s@lYvUpaYFlW`ARC^c^q^%BM=3n^~LEjJ=I+^yx=*oFGT8c=a=7m6UqYWNKUc47!)q!!dCw~6)s@p`Mj9`j*bKXA2-ko~c=-W!TbNU`g>;XMw)*#*)YgB_1qd|p{;L{VOpKt%&@p7>;uX(YMN{LK|sUxr%}d^m2{^nn~)L)&(tQQmrhGbKxL!;PU;9|G=uI)@n9)&@NKV>aY67!S&&DdQPcd!zeGyqFx$K9e9byKFh^_>k)<i^GsW-z^ib>b6jHlA}lnNdy$d>y?iBn2`2u1A7pDFh_Qy$XwmQU2eLPfs`JbBDSFbaq=MO=#P2R^eM}XF<hMM)@B7p9*vLEgLtcAE$qM$X0?`Tt}l};a;`c@X*x|5OB(9hvLk5N;c3LMzR)31n2Yw&?UhV(@S-(!4p+YR2Er0)tt>ksmXUGi;+HD<I|Ap<-6F|`jRi<Y%*VQbEZ22=!Gh0Tpv9WfC1=a&{Dg6NRRjbN&<vOP0)?KVjV;w}EpgmhF|2V~@sz!64&YCoo3F85&+^-e+r}HKii6?>(t`(Tm6EVMo9h7nM)L<)>I&24RZVMwM|pNJN#H>+5++ntuFuT^y!p5N^)nJp3R{;S=1PySM{>FWyb$d$zsi}{G>vBq61yFZ%$&!sQS=AEJ_Q#FThh&#D1Wz*e?X$!BhOgaUmzLx(k_JYfU#K4LS)9?Yik}ynRJ4o1iprtPr&ideBAI-)IfNH)g6L|;g}#Nk<WE$0L2-oKOxItmX3BGr3)Ros$$7=JW;16DeWEEACv`3m@&VP|7sgTy2@ZaHM!}1lbot;ZK~3G>+4rmJ|d<EVFL7t9my0zyEVG5VJiBXF-}F_99peqW_zQ(#XdDgTrFST`PG@DMMEw4wo!yUu@~K&u}%Q!u<~|~1fMbv4CMKCPBqIfE*u^8xiw^Yly~(Jaj@im*Fze<D_=;G-<OBDu^^x_Ez?1lAyIofn;dIb#@WONaj{P)5eU^4FfPfmB*WeeYAmtEsH0lIB#W&f;s|0B+d4p@*9|<EfjHaI-qXi51wco`bkz63NHl1OD3?fSj0VX&jirD|GzoG*xoDV5pY$ofZ?+Z`Wc^}bI#gW!WI8PV5sMC!nKX)*b{7Z=V0QK-F%rkN$^5rSkgNgK-gkR4Dt%xNDGs1+hbaj=4cSh)?5C{5GDjpTqGU@qJ)Q9M1WOlE;Xs6CEZ%1(W@QypAb5aQGI8%DTu*;=Pg$Ehj`k`Z8&#(LG1kEBobku*gC!`<+JKIqjV}SfDUXw0X)CR-TR3(oYJ~wy>$`@COd5Tnx&8lo6Kc_8?~MA0B-s56TStW#^Vv{xxvLEk5;?<Me`Y!ce!<cQ{O|~kDXtb%LaN|2)Dt<vh|<MUlx<%F;}t+u?;C=`Ma?eIgc!v}uHeC%7yFVCZKVg&tP?`cGydx^#2LIHK&aM+H6TNJaC}w%Qv_5p1(O|Sj+4{u!vs}6c(xx=RZdXlj(CXrwx6JC8&NC@Y7WEY&23W<6M!lxmQS}+hoUPi6*)4A(12BqI59mIZP${fjy39K&ipNtpDK|&8WqFG{y9~VX5LwTRLnqnN3^XK%p*8>-;)?(c~D!jzzYp2oIoLvh8Fw*Np@xcKn}rU&QK`AI4hYtVCkz#MG|J&5Im9_y_EeuL7AdINUe)}&4@~s6^OW6TYj*rNInZzR?GU|IY|8!tCI^m4u%uW(0He>Vid2UeY(bqCYqm&xzBFu=7h$)3O5xu9{io0e}D0H^np7Y)d<?C_^Da!wn<<GZH}j^k^Fef`N5zyLl2;Ww%da`Pb@$fhHsP39UwQKA5-C)Xaa>Blo+W?Y{(|Z+~k>FUIOv0GDli;GNwdZ8efnS;SAG8c6zFp+&jxlMrffBrXW^e>Z$e@Voo)k$Jg&#h$Wm`-!xfAnm_)dm$9G1_`?r}i~WBl7s9;rfReyg&KW+f@s%1*g(>!3wXU%Dx9~#9U~2wFu9?VyW(P-WXLlluBsbA<B&E#pWE>OEbzn0u0&Fe^Hesnfx$sLM|3!k{x{<L4l$*;)ui`um+W;Ol+9y#`s5J$GLx|5Rj{h#=Ls*Q`Nwbz2)3RD`KkF3vkKdUq(6+(onY`<j2p2#^wt<=Hh&1pl2EBm|1Ih>FON|xNeftC45vQF4P3+ZSCQWrZ=)$tIW-{s#WiB0^gF)7`9ZAA1?w(tRM|!+mL2@%kN)jHpCJhff%E-1#{e+iEyj)7PGJ+HPe$i_j3=HODBiwkDhj}xp)>$FE%LRopXJvy5!dR-6;6~fa8G=PIO0~YNQapDB5JOCU5?mF5EzgA6@>|PN+jFHQpiGiOFR=G1I@wxtR^@k=uigI)IM$C<hOgF7e+w}P-xFyB8Ig?jz1n~wS*)FzHN@lk#9p!FN*b7!gd=O%2tbqmwn&$sZyY#7Io~4du2LxiKEUq?Yh=;`<@m={T1J27si|T5NBvpFq4RF!q>);Huopgut>%{jqR^VpCcpQ^q>oE(l&zR5{rSv}acLgVWH$;H(77vKQ)t3usDdkBS(4{Y+BI^N-I2he(v%GIew30=dECfXb*p*1lZmHk--PnP!Z8elHw%`(48Q7aNa*eyb0jBtEH<Ui&uIuVLnH#D{}>FBpMdR(t*eGDKxLEDA~s1z_q^(cJ=#ucA6sLe<Csh^R>XJoh}0@WThY$rR(~&?I@fLDS*M6g6g>!w^_xvkUAMo8b(or9Y@@OsICPo(A84r?L}IN6*GaILIm>(69(%<aVVwhZLASCeeSj_?B6?GnbLAcNy5<3BZ1xb@ain%uDv)<*I0zH+wc(LFl#}%$A)zCU3dxvcb#;&!o3eb@6s-+w+#DE~1$qG?T01O3Pnv<v+ULqxCs#39GkukI|JFZ0J_iy2jd+a!<rb^!tGV1lOA*^JS?3|f`h;Rra8=$9G0=~le-Y0dCSXfQ4G;2E=(F0Ja6%V`#wyI!(dSf70+dFE>?@vSnB4Tgy?jct1gGXF^P)@RVF@Ar{#%KEz;GAUxLIAIGJRe6OM)9Ya2+-UWT;pa6mWoFaNY3`4U4^F1t5m%Z1`DS-kn3s_@KXPdq3*u8rsslZTRS_bnzo}HcVAPL>$kgL8AGCeo-#c$4ZKh+g2}?jDCEHbzwNck?qO2a2X7uXQk8(DIAl)ldA-)3n`Z4Nk;M!b9=>~MVx^px4b>R5ufg>bYgdcd?KhC1vd|lb7A~v)<G_LB^7IH%Al5x<NuOivINnvCvEs@#>#&+bNU^PgkVs1QfMx%R1Ozfo$|*|FHd^Z2HG+)jUrN-{X&xBA^+Kx@K`GSr2emG5S5V8S#}8VglgzsdjRO7*C%_)ZKn=n1hGRB-12|B%q*sF;)d#(6ak}RYjK-Q94MtNqLA3JN^BqyyGn?)DM*J|V6|I9U@0VjznYP|s#SJGry4KuDT>Y1pCY$06da2g_uk(L@tUJPa9n$yX8v`Wh@TLYjDG|C2olHv>uFRR`Law`Q<;(fTUz&RqoRvI@Y(8eekW)Z%f#8sfWBoNeOQ&n^!QP$Mkaa>PT1+9f_w&nc}LpFfV+dSA>Eu*>{lR`Yg<QYQfsahgwh`0<xtaSrR$$8qZ!j3qX{;8tRyR#y17@G>V+1yy|Li&->ZMmcp-IH8C?~H4D<GkQV>I9K8mv;=RqMGa^RW}?(oR4fyRItIHHXpqF)IEqka6d1#r{tP&7kmI{>pADzeq#f#p;PGuhdTG{xtQQM8!eC!Q=Q+fa-w5x*1RL*p5sXF+=PG2R<k`87lqSS(EkI;%5*A+;J}Y>taOa-2x*8DhmDG=`g~f@(cC9BDebh>z<6KyeFlpJ_N{Mz6n1J9QX&MB0Z`_*0S74JS~xhCvc#Lb8MGWWVzhWM>pHvr%JO%)XGpB8be#ArF%Has~@hUDTyz3piV_oznv}Xin*L<F`E8(?_!sQvyeKj!Vc%1@_lLI-zzGwshd_^z$Z4ogAb!^Cp&dI2M#Q5l{%Ci`?9KLxOH|sw7Bv7pDd;C?>g6p44!6nJ~$?Q@y#+R$YhPCLr9V(<JvS@U8YW?z>pXo2G{bFx@`QRpRSuS{u5~ARAa4v0II%bf%y6)4fn|{0kZmzecrVm+7>GEkXH8DY6vPuA3CQb2v~wb$3)m+geWWa1oFfA3JANt6sXY|A!ldtF)sX7m`ERNyuQmqcG?XzOJakU5446<|tkKL*56Lyvk{=U;LW{(P=CsPr|`yBntx8ENI0Ndj{2tOc@{&vQ}A-3-KO~sV&c{4FB1*{s&-lLh~fNDdaj4*CDM&Sh;nAP2mNTUrA&kr!#53Sp%_TAB{bvaFJIPenctAa?`M0Q8|TV;@t7Bp?%u_i4Z1?ENjvlo({<$=IP@Ik@0N2C75Z+Jg{z&v-P_WHE$Y;Tp*z*Un8mdV-A_k0h5bztlT&)apJ2v-OHqc8gH_c@omsCPPdlXMeApBGzUgDX-r)xqkYr+Rr{!$VC_2u>8JQ<p$KlMInOe8W!C$kf(NM8l&d#pzJ#12nnfMd?s*nxM-XrHP<uk+F?z*G92U7u3)-X%Ty7_1ufQ0XWXo@q2{qMPnhwRNUdw9J8-v<PK)t1u<vmMk;?MY%;nNwQ9sahkuxIeCbi7oNak__zA9dndS9JMyT9>xYZwx@St8uNerN-vcDjwyEs`l7=V&>>Nz+QYvI1OvWv%E?SfjPD_SpPb)QDRLLCSy`{I2)963aj-N%0SD-T;3w{#DF&ld}bG8s5N2P136^iz}}H44M28mQvbP>7L4SZ_&s-t1%o0cx%vod3d(vP9u8P^f)F|mIwPY2%If%xkEoc8=j_HXZYJQSN*p|s{pv1Y$wSToGvq+w-~vzOHc}c~cZFz6c@9%KM#!TJtiXiQeae;C;p)}ADu4nDD-XprWLxLP@hCE)vapBr3CJOL5r?ccKKcxAwug)B()@3U#*}ayx109P^Y|uuFz6Y{QY+=FVhA3DL;m;bmJ3x~afBsQw^}OXpF|;fx0IUAD{pAYqkrWsE0;ydVPBbVzz=-O&Ds$<@!S-1QU8=td7OBXF{m~NpRvLb_as5`T%O(x1e%B#RXg)*QZs>-g<z@>jCCF^HiR6)g_IO{k>Yh5Vym@lsACmNojemsj)?i}t_?B6_EX)(xzvves=6hKwB2(`XD}{o*Nww9pE7C1DrgquJa2oKBM_X-fz`&)=Y?ON>oM=69G3-%->}yVuwxwS)ZiWa8m>*SFvG@g$pCY@s$@g|ybUzRIv%6SQiZNCD&g-Z()J%ktE+H3yR&@$?KPn~n#7@d4RgXsIq&>F6UEYHzC>NI%~iSF6e~oHesJ>+ZT^p+jL(Grl(Gl3jwpiKiUV24U`eCZ1?d+IEzmL@?2T%Rh)|=j6UFdh7*|EoVJwR>cviIjG1emr712bCWdUUrHk7w@`konY7bpb*Ryt(K<@+9IK8ND)v<ah(jQNB_ewmJhz|6%^k2V>Oxd$m7ahNUf&-$x+JY3#+JnX`lHVZm$qcyx^7ZcxedT9uuoCL((bwH$ljuY9KETyYCXQO1Y7&ud6n|o6t)Jb|w78n>QbLnvSwc3r7nP%oEIplzKfZ!AFBphERrh8I;=%{KCjc%j$OA3Rb_X2mahVakU8$hZz+ucx5cuYu~x1gikF~J?-C<S{QQa2E;B-9J;Hopx_8NRRMThD!jBB?>t&=Vqrp(c2t?3QNLNYOIwX?>=+AUHcM-9>Dvw-gTsV()``L>=oon7IsOatyEdz-%0^m%}%6Rh7;*?HGhv3uWowON*E=Y;|YQ5G3#sZi7UY{9Z}ph?H-ys^@DD0c?>w>QZWf=%K3tAu(@4ChV6A<iJP5<v=JiHQ{SVAF$4y@A3FwExnbiJW|BujVZ#S!+u{uXM6EQkbDP{b#2O-#57;?J8V-ti|izsp6=ZR2)rQVC#?+TpRM;EWng5S7+FnAo17Non^&qn(9*s(?PaNq#1)>Q8niBatqe4*DlFm-x&57*e+EE{yM`ysjSerb5E1QTUqcDnBImYVg9ia90>&+pP|-rdj1!B0ty;qBu@ms3aFE1NAno#0I)q|Vq*rP?Ci%T-rtf6`oU|`2oh8xTRJND}EWG#{!P-`s352n=W$yh|V^-%NOkKfJi&_?TmIup}Z)ytk60t4-uY}1IWjaX8z4jmO@w$-U3~*rwaCKYEj$9(mz<GyV8q+HLs<3Ks?XRSvOxzcm2tus!Ch~&8Q?=YH^;#A0A7@c;&~vTv+i<Uq)(X~s-eLdAcSgH<b6PF>_AAz|GV_2wc3xpvb;P|UBg2K=rc}dQ6;LDZH6XJ2Zy}AX4V{FeeH9T?sDXXL^AydE^kE%f<Q(pX4UUM6P&*%S{XFiDYWWfUbty#5*LGe<CQi`Rybc5Wkd9o5Pc=}0ZGs{+{d*Akt@1w<fnGp-B*(ca@sv|}6sK)}hku4<9kkK|Cniwdc&L)0pcB+d$Chgi72!=wK^!T}u4<{U#tx;9*wecS7409|#G8oePr){;1`iTDE2;+G4-yu2Pj#~I>YJ(CHkPZi4t2hoV54xSQ7cG=_FfpG=X-+uR07je<>CTIv;*Y4h#huxkprI}jPs-d75B_^Ua0O20$L<D(oWs?(m4i`f!iz;Vu5X!C~xSPePe>D?;!Xw5;CO63(#aELSDSIzvPT|DRAaul68*Xa6eq3=3qnMrX}&7Dx4+ECUtqR1y*3jl4pO7c-*36gxv&5vyE22n7COp^&JN?_8sS^m9n|lq)fiYheCP;XG(x~wo5hK0Q{!}3O7(#$|YGiJq)!@V~-``h6!6jmBh+K`A2lJDd&OIG%=XB-z$?+VGd0QMMGl-DmhyCEb*w=!XFaM4rQ!aYuk;bInv}otl$3;SW*X#Gr04F!_HBADpz@SnHctxt_2x=hC_>7?8NU?Q42F<IBJ-%3*fg5$mom$@T_A3jV#Qu*69@nILHm{MS@%>cg#fVXG*1dMI0=Bk&8=h88ggs0%#@r&=furYvr2TG9rBNd106YOjwSm2D2c_Szo49BFjJrv>ipfa=rt-y6r9IR?1@mtS|*wudB>%(`LuL!B<Asu|NDr3;*21c#ukFwYT0+_gj?%)#=P6vl(Fj*7i_*&U)>kEkIuAyU8E)hM#8aty>KAfEa`y%VC2HLjF)mM<k=LF9?OG_V<CAnMl(@gJx&V95L_K)Y|I9ANT+E6LE(ZOZ1tM&1YJ>Sr5`P_|J#y#$B<}-o}`@!2r**3W=g}H~BQ#V#M11Fut=X!6WWkpLTcSb$du`AnEM^@b`z_M>t~pngq)SPl99S+|fjS<o@vd)BNKo{BDqIKmfbK<{QC)76j+D9BB4f99X99$CA85e|xP2Yu6<Qm%#A**nZ9nJ-nm_sdTCCT@VHtYeAVcq7oz0VaH1!OTo!N+&k0<pmT0nkOUhf#!9)89a*(%QvG`q3jy8o=KL(G*$S^*kvHpU4Tu@~G&*)jo4KN$1DRj02<lJZ(pQ%T);pv<feqj%kZ*O^%sJ_TMvyhmAp(wwH6FE_>atM*ACZCLD$^gC^pqY+rE1c^6rh2D+;s35-HUy2?3q}i;t%tb>9HejTD;mj{<U^YBd^Cu>l#XF#5{&wrrs^$F}c!fKzD0DzKw$jCXDo_T%^H`$E4>CyznY<c@fE<j4eh=!wSaVxOLDhIg||;!gc$)!%&)3-~`eR2T%+19HldYUA@4Hye5Y*rwA|!=&1gpi@ayMK~%had_hqAV{!HHrrv%I5cIjo$ZtZp_Mc4rmXqKExF1D}YxCBLcg4a<J3&9fc-budqJ^rY%O}znrqmn(b<%6k6-jR10%&O?3j*iRC^qv(1o|}yMk{uc1e(e8W?Qk??Ou{`Nq21?SI_Gk3$5WPColcbu&8#jZhKhwUoG3|{HFj2b{B$mmVj8|=b6_wxjRI33?OS_0g0d)l`78uY01l+T|N99mbSZpYXmBaNLTnDhz`LTdY)k%N?o|9@so<(Fyq>{3HTE=3vKJDDyBRR3s3bW?G9Ha0O$Ot*kl*aid}2MO7fW!bF3UjMPALCB(((rLyloTRuyM`z(pY0KJ-991-(f3;bd^-H_6x+Si$Jw$|k^U>=}0<)D?a-53j;g753s+BGs#iLei_3%;o+DgP35Um9j->SnB0GLop5B>spT;<zUAOYzz@JMvTCK!dwuGnl6qL-^Id}`xplSC`-4?v!*AWWuz&=<3+%lJm|QXhrH&{Yz^&aVlGU!qKaO27Jrm=l;cOFyek0AkMdO(v+FA#wWGEsid?D|n#ul*Zzp7rkA@<x&#C3ADNq)pU95T7mfhj}EX|ghzy-C|Y^|LYDsZ8TsFk50h%L_Ja7RT{3-k~_NDoXH&pLT?po1DUTG8QjELg#@vIdfNjM|y7K!<4(u|XKUg7YfGqKrV}1FH}R-Iz27Ez(O=Crc<l-5S}b(ai9jq>pgQ0IN8jxIep8FT750S0xis$L!aw3M~XSxA?&gwryxRrLgzVH3&uax;WEShy=`|m{2p@E5I>I?Y8PGD#x3vj-3!_5K-I_-i;yS)G!pAXH7>X83|SJQh;3r2UzM#mKUlLeIGWf%tg93ZdqM6!!f16OXIF8=F+k)zp^8jr`<u8!}Z={zL|1Is)u<sPgYbkXSsGJU6>T&9bn}||Cu`oU+&U~a$vKj6myaJ4|<dh=p>=ejy}jtAZ1}oZgecJ<%?HBQh9+o>3+;fwE&%zO>y4fqvL|@tF1>=HSm1FZ&`@Ji7yFOk)?Oe7)w{8ogu|{(Xau=qA=E44^K*xOzue@rT2$`id~yC)N6O)j3mm-)eZ^5ol(G4U;v^Ovl)5yR<5+xJ%dS5Ziv(3LYnfRr9G-((r#Z;vy53dY^W!&vY2GE@ps>(oE2_PFlP{hYA+&Mq=?8>C^1GEp&N?}ZznB$rNLdBCCDW7Hew5&-emA`QbtHK0cNsdK^)fYH&__^5$e=M1O*QDIBvJ*AA_Dp0$j&CkS$=%&3gIbEF*YSVJ>yuE`-Mh&l1FW9zvzd!~v;;Z+W*EU{U;}<TVOk0S)!Q@0%fZ*D_JI9zaT~!`^p|v7*)9h(76M-7HJnd}#J|Ie^#Yr#!Vc&Ow%coeSdtU#AU99sh3ga=PcP(9PfJ4JG@XA%=#DH$t>`v1*qvaIe@u!g(5VpnP9*)y^_ciisGHw7z`Dw4HWx<01fwYOr-}jDzLRn|tXf!uXL*h?p?=^<h7OH~?l8gieiBD@=k~J*MFTCImx9B)CD1&=GPT?YS-CUr<#MDIkv1Cx%g;obsDN=A}mnBQ%UcC{)4#-`&Avvx$DK+|tR3uJX9wDW5RbP!78t8FXv!ejqD{u8~7Zv+Acj5}Y-xGm<ifG@y(osDh?>u@hnP=iUJZ5wFDi_7yHdmR1KF<h1Pk7ndr^aDs-13g|;?pWgqdiCZtX(iu4icb3Dhi<6zTdaV?Q!~ZN+O*UMM^1@YxV0;!JAS0nvK!{XvYcP1x?bjV+^a5N%_e%jZySVn1u5E(TZp#Nvw%X=#4OXa3qI6g5T0h%o@6ZJ8KqW#1q7*$NWncUpI^D!5Pqf)YIl{X_edzp0>Xbk5HO4%0#x?@*fPF%&&l%ttAlRcSd0m=%=9#iV(~EkY3E5@zh*o5hJX0UmCiC{Fa2lAhJPo6qb|~<iuLy9pJZPL0)T;s*>9r>#W}F(x<!&J^!A=+y+0p^HNOdA)H#)Xe2r6LCqmTC-$10~Ky@ip(n82Pwj}9@6G4PE$&TO*)vf+kps}~f>vg5mnAGtw<3sEdts-_CNg^R3_8Frdgl2*isIf;fTgtHhFqRFF7ULnI^CZk@=o1T{Q86h~fC7mcjB4rjSfdFD>W0r^+Bi1N|J8}9Y*F*#y8Jm?_C<w-viLj;sBr>5JtjhTDEUf7rS3(3nr;@%aD%>47eO_+lI;~e0UE1`rIF}tjbXhF;HJSW;FbMJpyNZ2++yNgUR?&e%m4|}QS<vRcPE3=fyMIMS$1^7i0_j0rT6s&5>GiF<>N>?f0UBRs3$u7_D=$ShS!!t))IicXB0Q{v?Z;SK{JJKHI!UGXlY(DYIUrIHH-!EHW;O&~dz-EO8wNPl2#`ZgYf+-OTyJrcel#HeXEtb&lctiWrGV;AKnyIbtYqwtq%f+K3<XS#g<)#94jRdb*s_}zBX%EqP-Sw^4@-ra>ufuCaCw5;NRq$9eFI?x@J$|60KWIgKPU(qa5FDeo`Bp3znp9js(dPf=la7QQEIj|u@{H#F2&3nSXpC)D^B~u3Q&*J3GPHfbgaYb=t@dZL>YF<JS|AI>8Xl%V`bX)-6pAS)9QpuuMbj*TLF|<iYZJ)Ve>EW&idIyAQlQO8aB*KL}Os!A+g(##?A%8r!S5EUwNneKJ{!4XZzr^dV$QR(VbDPnMXFC19DuP&2nW8V@0ZkFz1hS$5%o>KRZcKveRq^{;R=XJ2tja?U=)+#G&IKG^xFC&IE<<+W}euA;}!E6#1n#Pr6ZF?-kX}ofub_SCgxonGe#AAB%^yx_Nch91F`WnM7S`#SqZyG8fQ=5F>}rwp8`}UVn_5q~)I`y4VN7$$*DAdV}pgB%lK%PJPryf7o;$xGp>)tSPoK0nI@ym1Pc5iBsO9J;zF{j&@5Fc4lh`5z%APzg+pE(lu~G0gQoNa_FL&lC#O%Rt2C~q&g)M<asSH76Di*Hik%xN7;Ip?Ifm5l+3q$xIw-J`sa%6Ds@SL9*9wQ*DXHPxPe9sCxlplP^!=!_&OhNKP?_f6uM&Hud3>(eg?8=azL%e>t|5k1k&?cv4I|5KDqGsyT!gi&z_iKz_Zc7oGg!|R=ekEEgNJKU|_)1O|f*uKrb{P$hvkp7z9hg+$FuI!tHM01070}xB=vitfRRd@29k5&gnoOugJdNaE6akD|WqwW4vy^4tiGPGWJAhRsl8%%l(tG3$Hv7B}x;EErKz1VC^}eyDB@v=!F$S1C|*XJs1JuT)SER^43gX>TF;;XY<;s3gB;~cw{T`1bm%|4^t3LeHo;5Jx7a=3rwap^Ek7`mIap14e!+JkS_H{DED!(r}DfWayMoIMv5N6%2s*E=<p*Uy&)Zl2QXPm{8tWOqBVEq90*HFCgJDbQfo2w$^JSxB;5|(iin0QTe+(WJTZZZwY+RDRjaWMly_op3O`QWC-I~D1E3z(RzI=19R?VnD=XT@DTK0Y6lSou7_itn+P%cE08B?Rv~WdJX_rWlCLB1S6(vzxoZ5M;UV>wj{-v4SJBH1g1=b~0Of)_xXN#jfE73d)&<zUe6xBx8;rw-at=&uKahJE)G{VTj+9InfRS|Z$n#P`MsNR1=Dvjc<`GhDV`Ta~E#tefTrVN9#$+=eEB(j{{yp)N(D$et&H{|7cp>0_ojRVqr4-y+{$|y#f@;Z6{XAWcFenm`UYv-Mz&XcDHC_!$#7vpiD`-*q>7M|z34$~8R_wX5N*qfNx#tSoSX!6aWSoIIh5VSqHxz~aQ_xV0EHJ4x`rITHeDU(O03c1hLGp*h5Btq$CNqpEYhGg1*ZwRNsvfpkYf>iBR$;J-k6YgiwBUfMKC(btn0)ZgYbM5@-DG}W%X8`8k#Agcp%k8g%cWGg;#8$tR>*hwgb{qyoPt9U>WVd_)9<*JSmP8w!O8jZ_2Wh}S!B>evKeT~)A%rt@;5eRj^Jy(5??tEE5o8BJyb*{Cv28fxqKWr6C;!*A9L{AAcTx<Ta6eigD6CQA^PhAUgpXtGB0?oOQ9i}O42x>ZjKPdE?VtJJk6MC&wr&O4xI4Gmj?><5=_1^?yur+YnA^0nV=+zvqu2m!uYX+(7*&N5_H^p4?e)V|U60vaTT)$Ceo=T-_6PAOGcDR0{1}83n47!Yn}_wbrCQaJo7w`_@dspjE(sAjoZ|R37?0%Y=y6<~riOQWKEr=E=BSZX)gm6mZlR<^a4%=pceuL7UC-!szoh2?Ly9=OdRwGgQUO1(VVb;h%6Au(1g!a^)u8<m7S%pJpwmm4uItZGrXr0R1ej51QgalvmI<ymq>4U{cst)KbxyUJr&DP!eO0-37`2I19~%+b7uznoKZBJqAPG#i;AV)C%=_QQOSrl}p?vE-yawQKlqW}hA0L%nDP*5UAbOs4uk*MIo1>t-=I_JRD!mD9J6D^+{X1oZ7=VQ#GG!ytL23qHo%wYes)6~TF^n|5Plw)|&Y$$`GiWyQ-(ieG4%d#f;M$<4G0ey?LCkF{<6pf*Ph)GjWBAM0wkf|HbbG~AfNfa>gyB11$nYSo#x96bLqJEXK8M08Ym2Joj%SQne1A%)gDJNn;7~X+e=RvuVJtViu2kibxQqg?TcGk$b4!pw=+v!#LLpxbIBgavD4S~f<XLqmC?4%IZG*60u2{ZILYdL%j0YkfgF(koDi~`#Zfe3fvOUS64U8Ewg5J)jVKXpgcje%%NJ6^F3cx<;={m<QaGJH>=*+NA_mu;{y;#EXvP;bPlX!W=WQvL#E2r7Uq<Dvsqym|q?%#%TyNr!C7Q^^Q=#dH^GOsDunNQJ}bcc>*Eq=Q43rc;iq=Od=t6)Cjh#?PQ5b4Uy?#D8SFLaIyU&rw6@E#h*YXe{FgxX?F|64Ua6wYs`34C-663Li21&$Afzc0NU;W@yLh7Isk5vaBPJP@%ADDVi|$B@RSuVC75k#DLE{nb<Y8#(f)=IAu(jbql0OFWk`#E#m;{;vCUA3{w#&?Di3F%s_Mz7F9x<Rl2p1Lh+hB6`?t3#npX1fq7qi?Z11)>{fEEcxY(pMZ!-j^$%*J~ad=NJqK?OjgdBrxOi{F??5)bs|DBydxiWV9RZhczc*QL!b4xOsfTNl7VU33#{^YTL4I~1`)W;?^D(?x25+}U%206`8t{YZ;dcfI2dHqjb&O}k_sSX7X|)?sr(*STDX36pQ-WM>x89*g!r0>;Vet@nk)vbyeMrGV+ASNE@WhMsuAsh?{%tJvpZ@oLpyWYl6N!P)=jN`Rs37Zh@v|`#;;Cf?A<LU;K718oQMxA1ckxGM5ze}2@mKcDIUG&|6}MIdB(K~91SF75Z9GSA4D8>O8JSnUb$qNH=GJU8o<HA^<N<--<dP+6^OqY$BG$zKmtRM1<Wxsndy0<#urh=pkY2BQVA5|KEg16x-D7(>?v%i2w%(q|KIPEMy?$io$sFv&Oshv-p3thow=1x$5xxi`<HR!Jk_Vwg{oQ_FyDn{`)8UL+CI9I|1X=u&6gp|v75{?=B7C><JgXbRtT36KO^q`-xhPF)n}kNyZCYO`@UnQi%>>3w+tSL*mVJ7Zxg40hjN17_C65U8shhMq?-vR;+mf&2ATS!c0|Gdb2}ZM`+f|7IOHhod&H_K)XKhd%EjycV}mzc5?WkFvbDoKy6Usni3i!|EG;gTXV*+o&3a~(%(z?Jq(!x>F-b8Tu*qh^ff<s+AQ??eAx7aX+yIDvnm4CwMyYaw%O5zE(mqh2kUG<x@=Lh&jvo3a10&-+h0O)ooy*t~<+&ciG8lH%x``ei2`!738nlzmJb!<G@)Xq@mo{+FC(0v>Q3N%$lvqav>)Qg%ejOyRUf({`in8SL@}GxUDj@2K0T;^aD6(gM=q^uw4DahV+s{6Q%INDOV5k81bK0;!q@I=a_(4TX0{+8V3#2*NapQrht}wUMO!P+(Dc2##3_Da6Pi8(%&$Z$o0ol=zs%8cREV!L0ocU1J@}=4wvH|AAv)f3Hb)_lk!RwR4YA&0%VY2=<(=8DbXzR*<!<oC@pY;+u7AX}=ez!_OYFqzXWnglM|297zfwlCS9EU~>PbkWHi;U&ZG+Z#zVF4gr{ML9D@k+P+q39vCGE8$lJ&BvyLz6DbWPl5Hqc`1l>AuLrJehq>(p0yZV3ZNeq<L_d?6w~4eZZjR%gBJv6`?Spde)HGO5cL}OhTVvX^TXD&0!IMQ}{C>9~L(F@AtB}QGrP19Ih4N1olsHg^zn%AQ$o0S<aLLQ#h`AMEXtj3Ad}l?}6YD*=OsB)4)}o7B<1BxiE7KpD;^PYq^=WZ8Dr0G70zLtq<yBNAziWVxCY&Un7=fYR*7l!n@6Hs2nZyfPvD}HmC9~tGMa(D3*qV#i6tkFi&?)pe|_9MdafLpvge2^PHNFv}*1DwB>OhtYOdgM&mv<As7Wy0?0VG4yH2TrFlz<eh;{^dZP4izaKvOfE1!{Q$f3lBQrYzSQay)-p|{D%O5!CN1g327Dkh60hu`=k)X>gCo|7(7+AC*xa47RU`Kh4gO`cQTDo6*b`RXJCh|!bnE6A5HQr8flLKKmQKk4GyB{#)oiulBQ^e*qpLm2_!Rj(vjDxl>K;DoKmJ<cbPq*JBToH}69p7kWqFVuYKX8la21`@>Oa}#=bgmA0F?PSC^tS~TPzj?eLOvLlpLa-ztlvd*SEmJFDhO=JYDB)hU5A&?I3!@CLFd0p%_qy0H0rnVWp9c|{?;!FTuyH?fH9~I#qTZ3ULo`0`Mkn}y3JD2*t({(x|wClLUkcgzGaPtQ^9z&lB1Qqc5=mv1t)Z8@*3<u0k&<FGZ1+?06-gS+npKcC)J!_+hapR6r0{?d1C=OcCkrR17UPwZz-jeGL=Ri9bUs#RVxBOhX9QLf&jAbN=0NsTOLe?Pz!9XC#;!$1Hm|>=#M>SyYkQXCw-s(nv>zoN#nJ(sAtIL&iNe|>s5^G#B#BeQ0a>YIu{nh23ug~5j&<+s>q>rdzvR(S^BK^DsS%w9i>UKO1Pw=j(Pt+c|3hG4Yf-~mzwULlO->O%hM<BC>y*M$6TGFQR=j^4z@!sV#kT^2FtZK+8M<<H*dT3uLuetB0vOC1FDF6h!m=uNTGfLWx$<U^1M7rBxjtQ$x1@sznDx*%Or&n<-63hF8egoCFcUIDd!bRF7|2_Ssa>~4EhvR&Dpv`)U58ISiPTDrIvPZ1j(35r@LXZ`SpI^ivojXbP&Fn4qQL`JLe0{kxEOR1D0PwdZ#-D!@jPTo$I7AGay?xkB{(TJe_iQ$ox_+{|$>`Sn<^`I5b3NeHPNp#4|sfy%ay}MXM~+>t^lD)h{f1a?tnrX>Mlp-WXSh9v-~DVCnd{f?Ub0&-Ki0YxO`hlpa@Hy1CyNW&GRowBMxKT6fRB)&87MPAAafdNs|~3JeYb0uZQ9g%U}aZY%A272iLbbBc9}aXh_`?7U}SFgRpjxOV@)%FiqBOuufRx~@AUtO)ik&O7iR0WK`U?2xVjAWlmo8W!lJ-E2;LGyVD_-``s}Pdh)!%D)C79dU8a7&h_EoW-<$leWI<-upYYSF8WkUvsh4g!S>x4v!G1v|Da9f&yaz01ONV#e|Z%TtL|Z#(3Zd#6Ss_nWc&CperP1IASCa86W@{06+o|0DjTV*qWnWX=Jx@`|xKD`(m2wV4DV`);a999<Qgwd$tIpMxSZvXP*x}!cTRKRs8svI?thGHn|jKPy+-J$Vd6lL?Bv90=I!t5btJ*(&Q{bqpfD%_`@OCnwVSOF9{~8^sLpgUhmAFf**YKdMOtPQw4k?-J1ftzUAU4s^~!gA)zG#FG%YFlCalWf1P%B_*((G>gwTLaMLg)@1&@C%;E{rLxxUQ&BGwtWyFKg)rLa6DV;lh5DG#;j-RPr_7&TGXXm6yyCe7YC#mV@(vY~RVVJ8!z%`(dHOwI06a@i%2~w;UN5`$k$ed}|r3Yl+K4ifsj_k+MF9e(kyM>_xQ9xcH1(z#${P9XQhLah!t(!TW$(Q3%@pq8?4y~LPT8`ObB=887jqm&#5tyY(a@Au5lFjXK8Oy0O%4%7bO{_dmMKzX;hno?_(Ao4%JOxGdS6sZudy5IxP|X-gh+*{9UvYMr^%SXf7qwxz040NfgO+wH%y5h4GLt2)FI<XPtFQ!x!)LDRmciwtLZ!^*j$(Zwl?Z{aTcz9cjaDq@U#sfTkT4C!mZ|r$C}{Qu()QO<QeS_V(@eGPFIFIcg&Zd2L)yy?ly#!4RIx<D9QtsS!?gAx8$_whqzPd%t_b7_M99p(fQy|No+K;r0w(wZ)Jnn%N;)@}c-B48(yrkU4HYlakj^Z6q=Di#!fjqsa~L&qa+sr84ngiOht6oFe$JH-!8zKM(G7IU2I}xfN7^hs6o!U6#zqzx17HKzok^{P`<^Q_kU=hFo1XL(%2+@9+HsbVuPJKr-Xzsp84IlnWmvC_Or>27Ozdg$;tF@#w}J}^Nd|dkfKxRlZso<44(C~E#DK1T01e8E^h4*K2%vjVBA&C_#Yozb^Z@wM^jSw6qTi+7&Wm1;ujyE#$%<d2aA==or{}T=)afZR``6G0uc0j78ks78(eA^5(`@RqVP33A&7Z#+66|J5gEqK)#wsQlET&imuvxK@$P3cy;7wzl=Wyd$DhtBN#uM@-<6Jb;$R;^YqcoZB>&snn9j%=y8v2~0BSwv6tQjFGT0}JMv}n|U)<Na4BQvhGN)wp5GtM(IxrRsX#l8GH&U##LjU$P_7Dm<BHW*|{NTm#v)05ypxJhCoMDh-6co>p*as)*b0#*ea45iLI+DhRUG^N8t-CDR)&><Mck`fXT#f>eC6drEZ(zCm}De3G|)i?o!JlDaPKu>EBfge@pwP`Pk@ZwknuvrtN>2tU}R|uaBu?=&hQ+V}#Y)sp-0oGL51gDNH=6tmY?|FTfXT{gTuAI{$yST{<)p6Q?##?7w7;0uQJw}^0U+TeeO!HM^3&G6&=9G|}q#xgIL~@tYn^qkO-Vb?&GzQ^qc3y&0wJ1G&unzDdp0)W3`PqMeg96!wKPpZ&4Zlsj)H55`x|2Q&o}bi(+Frv1+~cjrCWH|it!A|g7x}ttf0Z^?_Je9<d{cC=dMO$@ke9{813bW~UJyRHdw($_Ur=xS&%B~#&ecpXOWODP5|eqJNe*CqK_yiE?^ij17pF3N9w@|Eh;9rECXl{1e&}Ek0lL<{A9=z|e05G?wVC3=RL37#rKOm1aQz;7`{_&#n<({KEsoE__l3`+Wz>7km<WgRyyre8EC$#N;#Uf~X)ZJB8&AisYRY2wA;K?dmx*ZXY{Rh+K-awHYM)WM%y-Qg0qFz51P48o1HNzg*hB+T9j57ni%6@{x%TnN^Ns@SDhFbusVw_UQCj|6B^kVn1)$*0pb9JGvaplbi0dp`iuMX91*R8;OP#yN4{ZV)*FM=zOt~&}%nwae^KTR?cdY4W=W2BX9|0BCXMW1T%P@raD`qyAk0O7NkA}7m07Jd2_+vr{-04UhE)2KYqeln!xD`8vLFT~nNvk|H9vO&k;4ljay(m_4Es;^bR0n9jXX8{0P#8sf4Oo{E^dF;7WpzcaLD8OUVwEo8wSl($cw2iq!BB4_;&&zPtPvJ81eHN*Y17ktvxsc~w&#Hhv|k*b+C57cJ__@R0|)C%wX1K$3IA%Vr;{Bh>KaF8{NV#2##8gCVk>2L<`5=+Wv9gZm{yVE<;SERQG?+`Nr#>HKVseWdnJ<Z(NYJ8P&U4@TGU*1040}^Bw%jR7>Y+CitOTgEHQ1`tX;7*laBd%gd>>Q3N#zrKW6n|E1y8~%sp<V#gArgi~&V2N2fCY*VaZ6@GT52e1Ttb0YOyigg}4I@B`ov^Rf7Ys`81?UEq_-F2%<{iYB|x%6NGNO^Y-!JU85m{W>+3?ze_%s!m{A7=X3_8igj%xo0c9ob>py`0zj`U_Bg#Rs^P8GYLSdW+aCaxa5>y22`|YZeS;(^k#jC$vE^f33*LPnmH%@fMhUOne7)4nAFXYB^ye`W7YpJvhNQ3CS-)d0oK)zcZ%x|8N-vf1KnSWb7leF#Z#g&^&1197vX>)lg@~Ux_Y@A3feSZ_R|T_4C>tjb<d(|PJV-w2@+S;<C<5x87GdI%xAbjdg#VkS}pBpUAnbSv{5CDC`r*TGAU>wX%p_#a{mw8GKPpW=FdTU5eJ~w1n#UE$2;=cOM~tyW2#H^_sC@IU{6NOU#bH=?PsyiG!}h?uh14^9<FO$LavKK)_ae`1U<dBm`S~-ghe1{_8O2*+$c+O9kavOjf002+F1n6cht5g!+bAxjejQ~v|20?Pg$nez8E$f$>y086PCOheFT!<9V1v5m<k`Gl^BaPVGrj|6&+Qjn!3?OdIj+k#3ySB91#0c%ENHzbt%HkTn7#s6D+S#9C;F9T+hOB6=SS&QgwVY(}uUEjlgG#W{u9Cym`Z@PObm~0tZ1=q%8|m3N&ItCNAH@)DrIXDAH;N!7UEe?8(3x4EzWmQ>B?$n$?*Z#C9jd4`WEY+qiIB1|VD3kK_m_CSySwJTLW^?T?HVnuU^IOhuqpz)_AKg+qL0H1G}VC+Fo)V#)JQIHMiYc4`p;?cXF@0nEFZVe=c5chlO#%6%a>=#>4Ta1#a9z--m2U(lPno5R<MDL;#$51@(j3Xx2Jne9YI0}pzK^#!V^Em<z^Kece|P)irs|Hver#Xa~CQcX)H`bx5xtlCeG$MVhs1QNlw8**^ITlM>2JuN*N+K+|Qr96F(=9yx0KcGNqBH~|*EAaJ}rN$A+&C+sm<z$&xdj+=s5)5|KkSrLX+6N*ZXGVXPPuV7vt7;VWun{}Q>i3%djlH4t{9Ze&iY$YpDBqS`gtrm%t;SZri`8DsPM4s;N$qKNC*+ZrzfBmHZ|<M~1Heua+`!6#k1A2*Hm)oQX#P@_F(|TvkmtWz8<I=;K>aa`RFmeAcd^}L?xtfHUgFshyNyiJEZ_G7h{yjD-A8YvUn@|jM5wLLWV;E8XMC=>g-m)cGEOZL_ROLq(5cx}1dmG1?q5$56NR%}u-Oh*FzbZAgwvB6iNG8*AS89tGCAahE{aD4V&g<{=gEeqgh2}iSOLtnU@zlfA0PdGfMo>}G+#8AIIdmURgtzB+ycYIbfaFu1h(+HsxLZDyMta6vKYw^z8e)QBSKBcnS98ziEqn9n#6yI>5@Syzb4P90;?U>4&J>dXn2>;ZSkT1`w9Gd#Ohxc2rMONn-zi8E~2HV7fF+P!>G92zh$*Cs?R)oXfoL|)-H_a?ezLG$jAz*J3U^Iz%wNwy}V_6PK3G+*sxr!sPXXx-rN9t1y0DVI*^~=O>Wqof6u=+gVPY1Ym8g%yU~u5f-_T>V>KOY0wVDjxfB)v*_kFNJm5SSADHiv2gOw4IF(XftG4}2xwybB@oj4@jkcpynIGf`E;U{TF5Sz;NQvfs0w}B)zFB}$#<B_%^#TD?1HTNk=va*%^88F9!T^FAS>WZ=qb__$s*?Ti%K*SX(a=6P^VzX$^PT76TJcm1GzXyifI1u+AuTipL!7pR&m9M{DP0xXwSf822wYC~`<;P`B<=FwdDXgBh4Mo`o;}1y<UM51am&?z6n}DO6U{CFuXqn4ql;Wxc@ibkxsx4MdA3kDCAmHlX(q>T^-Hj0G!uZnlW&ei1B_Rofbnb~!-O2Ju6J}tYS%Z;HULA`md?cb>h%n~Y)}(_Su(D&q=1cqt<C_@5nGYO5fTCs9u<i);ehb;FAi5$M!m+QtEwvkV8Cu+G>qUpiYw>-X<RA1h5L;GuoA7r5@w6}^$nK>+5rgzT#y6&?~cUg@1c12k7!mwK%h3}7alTpHs(IC&yX-P0{#fBWwD80!jOkaLJo5iPMiy7SB$v#9&1z-{gT)V^fKK7vSN700~C9-z|6o@g?Ip1x4K-!l}n$QOLP<JkK;Sc`6C&{GdYGacM{m+gqLa2*OIcbre=^zT_OWyBZQZ`0q)20tKt^)%MY6uy?3V!feXir>T+Q)qe@~kc)z+r>M!zhd++_hQSRzRLF6`IF%$oHItE}}?T2JRtyK4<7C6W-yzs#41Kmt#Mp2`OrumZ$M~;iKmt-g|>5jstHo-K3lMUgAJ1YNwd{u934B0hLT(jGa5sG!qY}E`L-u^pi&K@4BfvbzDogBx@n={EvqpMpu{b<`of>uONvBV+B(0i|mZ1}FY*0LI#>mS#^r5A|2gy@#RD0;+ZUqE;3fo*@1hc6x6ZaY`*_E1cd4^LuXvMZc3GE!5x!W!huaRCSG&{`8$N&=mM+_)u-#Hn_tI-D!tl>U&Q>~7k}p%LvO&%xbH$#m1h);)P-Hf#iNl|?lr7Q5byM=Ka+fPB-4fKz(n#ib?lf7v9Of|OhMQ71u3e{|XwDJlHM0(}{7fOf3BDt#VW^Wm`}cL98n=e4s(j~MWrw#^%JE<}-*3QSeX%?Ns>VQ?mKM=uN(j<uL(J3DmyWS>v9#@urCF}Q#V=(Y$u)-iiGf(kvCcze9wCR%v{Q;&a)z)Knx7P+AiyhEmg5s#=jUt8py#t)OlLg5>ZC2idF2+ZMCQ~<N3*h7<=D0X14&W5dR0;3FKzTzn#jE~0eSiSDOrAzR)&C(j;uv3wzHF>ogf9h&SkEPDaqmm=7(eq9Ei$k^w8pt_fQyiUfsY0#GwG|Lo<6?l>r(nw*z{@4t6a?wu<8sX|VPhxE>}sj%OS%XEe){G*94Vt*6Nda(&^DB^tqG;g<LCFj{jcVuq4My8@5|S^P6v=Vr*rdeJ2%<dB<6h;GHcZatgG_y7rt^~xbMmnGz1x8q?0aPVjEzGcvbv2w5z+`VeO`&AYZ}Y$zA)8OGgE$&B)e*KAi{RRD|5Jbu)t$W~^yACS9jMyM1|bzi`an@AjTD+O;$nNVhpDe{uTpjx0}G+q(_W4|u@vnTV}XW5H|e0FAA?HFVZ1lYfINr+GSzU^NuqxiQpr>x@Q$rr@R>^1Z=)p1IeY5t2+As8gM=`OTDp0AkB0A7y9$Qg*C25$(g^Cyg*4L&08BQG8(KB&3Iq4bTl$1%M|7*n7It1@$z|!$jg+TawK3h73s@(u<#of<P)9@w^QH6d3*I7e`fyKGmL8_PmHoAP+MgWKVIG2~~7`v&0PB6$eA#m4MLDH%uq%Xj*!-7BBj5Pa1Q<1h&ahV<L`n8oN0gWL$ues4oMbOk#v!;<I0ZwP_XiubCc`zL|mNYh+|!yg*1A`mvNC<uraaTkU-kb}>MchiU8slcjUI!%LPpS+b;~ysA?;#0rzpH=p28AJA!pV7GBKrY<!T2MvwKk#1Z(L$e?pKFn{se4P)N&-vWj1><AsL}C9TN)qr0#8buUDyGpF!1OYnBY9qnVuoWxkG3-bKxDp9V*Aue5YDFd-)8N?V9|}JWpzsyyO?&77*%d}WE$3?%3-%HhS^+<nAN^~gY_xN|Bd^0h1(9sgN~VN?B;y}>{us*4{>oqjcb5aqWI=;N#akA%I=}L+NXY4A6TNp{~(;k$vs$$<NtjTzyi(t2HNGF))?Jzvm_Cmh028%yAK*-BogBOxn(nm4{<9aXgR}Hh|Po<ZZ97w#3X;DMxbcl>LjB5+QP50mnf_vJweSO<1-aa+$Ye9?~xPBG9%Hh*C3Pw;&IdYd8UQ9C6!zz0ytNEzzw{)0BWvmr_)Cn;0OGc)I_AVnh;p~_nVA<?-tHE6uZVu7qbG&_yfe?q7u3wPnICkb0gGlt=`{4>ZTCFBc)Vp%e^+jFb5Dca9gvovQtYPhuRr!<%`^zlF&+s+5;x2$YiB+UCC5#X8oq~<!2$5IU!c%O+{=-!gDVKtfpTj#|T3Np4jpxf|<nCZd~Zdx7mC+X|B{lVfxYJLWv@;0VQdPpt-AGu31433%bID<Pfp=XWfEnJBC8KnW3EY<*SG6^;-TZ-2ttDV;-<?HBlmYqMT9KzQ1+EEOmJ+7__4yqMH>}sqYV;z?37uiug#fg|zmu(uDrZQ7KwES_Pr1;luU|cX`V+Vo(SBB0g3@(v$c3iL+?kP=~1Rs|&-K0BuC=KRpjF1YN2OaAc>vyYaNBH<h(X3+WHy(IdDQe0+e0A|-C7<g_?WFj4<K&k_Uq9rHThfkaM$^5o|o2+t5Qx{|~Q&@9TSizO4F<tkf?c@%kw+r@5Evw0dd!A%*3NCADWDHFC<7y?|>)Jim2gk=kMyHJr3Aw{(KP>nY7E0g(fXCjDPZ52v}CWTs2iYZtdz`&5q8&=@ZSj}}3*J%8^a3{{V$mzGPd%MIPj=*zZ<HBap#9p)n{_A681wB6?EQ0lN5}hRQ3tg5Fdw<H=rEhfc6rSn>=5+B(02Dq_d_XMaV|8ihAW9!!6>7G?3Eoj0?MFfkcO4KEa5OawetH$E!jtrVT>w$y>ouIG0J?K+P5*pG)!|d9n)b8(mZab*`iZM(fBAt^+&KUa@=Hl7u(6ply*u>U-WqLW<hze=5s||OM>g&?F?2@2>XzIBN2Eu#_uFqcfam*Yxd*g~cB?M`nv&h=^96#SDnX8`zvM0zAkBX5zWVLDW5y++ld!8C69$V$CZZJ2)?E&~K!+Mac!R8q*F54-G0?fPliaE`$+A?bCz#;xAf~k0*RTNb0-mX}tWmh{vSeT#$34;<xOSNi1ES-RO>Un?|2QX8y<aalC+)>LyHWQbF1nB=YGpQX<Jv)c+tZzUMDhh!+`Eh)Zo4#`dK?y&F?uAJh~C=&K~5$z<q711)2zT&`FH-%*<Z!slok)*FC?5cO_NkAovkoKZG88kd3?=po|)9K3Ak}x0PF=UDEM-lxv#P4&ytL<Y4O_BDDtWrgxpj6WeYJtXxRmO$S1>3ZN(_3-}ykVgK>bi`OzjxOWjzQbo#h}Y@cQoS^cX6KIA;pvhwR_-<(}{0}|JW$O0Q`_53KV>h~_5ClZKs;&afE!*U)wG37YcNO+DTrIS95gn<^6c-9_^6W{lo%pOiSsG539uzI)wcwzHxC;zV|xgw8{p_e1nkeVQ1xJd5N2$8u)n&E5=*qfjeSVRsvRuc^1aEZ<WtIe}w%MuC?N+F#SD)t<02~ob2s^flM&ZZ)>p+CY29#u}#Mzr-LmXl0;qm4TsWYiN72rH*>Peu_oMsf1!pk>g1bNuGiaDW$F@hCa(Z+1)YDq8@j7G+==3F1ghPfojiYOr)Uhp{)esvYE_6U+IyWomMV$fb<h#Os=tk>%2_CIZp^rx-+XA*w@oVd2e~){{kr&DK>&$ePJ}lgY75#C{WH^HoT^$=8Oe9|D^5?`PHV<@I=n<|bu1SZ0Tb2!Fs->nQHS2(sYAjT*P_me9ENo3{`Idn#wXCNF@n47f|92|jB1IT6or;Nz$2qwfcym#pdcnRK|=4PQ5N4&~FuEUqmTO*~fLbUj>N*pC8y!JXn33Yp9jB;Sn)yjYzt25PM6v}UM^t(6iAU}a+Pr0*1&C=bsMfhk|N1x#$CI5|9C!XK)n6vE21-4%hcARa-fwqacE@T+-ONue$eaL;tSNlzum7SzIf&|8(BdQD>s!JQK$M8GTns&1L>P0ukP1e*>k&VC>@nMoe~MF8evJ~_U;>#U)Fp^#A}EuDWj9dQ}MAZ?$v$;t#C`W~^_RHk#$nyXE4i)SGpra(9GhE(re{;tLNZUp-FNK0RSbAg2+4$9}fHTXUOt+_!NB9>)Tm2K5yDP5GS%2cV@(HdqF{|(ch+uu<tFaw~3{oZe0DM9l}h-Uy*W!~YB|JE47iV83^u|$3ds9S74=q&*f$x`}>OXIYQ@djB+IxBb=bx|`tZ2(PXK?isyQY#r@$Y)uW00FOLyDiK+BVd7w>lc6>F&cOOw(!QzonXFfrl&m&Gs8V@FY3-NFn8(r`5P{w{hb+<X@f)c9wkkwj!<E{*T5j~)}MALd|}ki=&Nd4*A5-h1X*7b=9GNezZI-LtYVy^$vIK&uehy~be-`T(N#94`qE%|4goOjJglg+m;}i7A%a=>xf&_y`A|$n;kr0W4U3QBL~&2kn>io}A-X%hdikOp>C)Kh@D^(k>1wYa<O{DQc<64(UJCw^45w)hKnVq}Y7%V|`HOjH-&ut|=%4m&{gZwUKZ%GujvB3MK+8VUA_B4{adx-Lic$x<17yZ#X1To3)2=FC(XUI{1V}B0O$hEzP)$<pWtS8m{qw>j-Yf{9{!P;8E=`3Ad@Zo^pZ7Fgr2lOmLq(o?wY5lUx}KqFsj#I*1uH;`gIOT)@?C0z&W@FdR<$o1x$8h#xWOmfukO+Cg&>R(|8O*%S>Fu$({`?g8_>2fV`%{@?I=o`N9U@Cf6YVSN1KfX81d=0<4g!V>4V-roff4sJ;5sX<v{hS90|gYWVR84wBn6JNw>i_Mx<g_tiDCeWL8lAF1WF7?5#F&#_{{&jB@lSVHHkIi0RqDwqPIFStJ112bF5SoHo8~jgUfxT+zjw-3XsTW#r9kU)4kJxd?Iwu?x<Z!ka(v(r?r**H+5&BY5`P&}%c?fW5JI{}sB({I9f>+lkjh_>@n@Na=;}y0zq~o*knt8IJN&Fu9MM1qN9Jl<h@MVh3!3m*zC!>m&dMgSA_Kxs?a}5~ZTc)+IFBdXNzw7H>r3L=^x};Bg`;s2j)h`j-pYHjdCkuXd$A`y;0xB&fUceoy2utpS%LQeJ^r0F$em0JX@ZdoMGXQoc~vXsIc~EAT~JB!zGVLY(}T9KZv)i$WFkqbMx(V;vaHD-irqQdfNHzk_23h_Sp1WaPcB#XgooH#CM{^iuN#CMGCV=t-IP`Q^o3)xO2~73H6?nQIdr+UfHG#LzV5gp_qMjT)Yt8LMO;h$Ar2By-?yCO)8EJIPP@c8-dbMwpI@%jjl;RzqRg(1td!|D7QlQk;j9;Z@dCBT<Hf9_&E&(k#P->mW%mZA&8~%nghD+2yVLw3i2Oj1+<}W2}?{(WU4lZkU*{1COEE9U0$s&_K>ZxDM-~A`ST}5E9E|jDY5jl%_7SKt{U3YV%HhfoE+f=uet&PO|KFQM5nejW|{=v?bL?h%VYa;Fb&Ikdl~g?Inz0XRozOx7EV;EY#bk_)>q~ZT_8Io1W*AmE*KG&euN-AtJ*naCkn7HcD<|qzNOfflH6_RsK~P^Hkj1HFkoB`P_)0C$E2%ri8I*7{WhZbKDuibc-1npf%?{g1)$U)F&<Jx40Fk1G~|zu@MQQ1*2Jc4cS}9mjUiM9|}9Hix$yFED^Y_@lQ=H5lZl>k1U%Jv37I|tUP#x*-jV%4f6>u`&<4R;oP4~hKcTuc*ia<(}uGmuj<=}J}bFJS;}<f9tz<Trxx1pShc&T!G@5@gS>OQiXLdcSs2hlO?#o>_HW`xeQ@BjABPr<A>sjObW;WnC2on=QM$zZeeXogy>S&@J{W`)cS)oRgogzp8>@CFAYD=53`pR<TkG-bxs9IJu)PCMGFL=fT$_-3azySjNbykXgtXki9}4J|Zn@2!6aY^Yh=>3JbVBPzzsMBh9b+MVa|fv`_m;lS<ZmSCJBK<lu5sqJ3(gSGHV?GN0d*?2In5@#9uSY}7*Yu-8q}F=>?b(>0ZU6=K%hfWFLz0YWbEUJ#YQqPLyS7H>?qD}!34vqID34KeG%jGg|Mgb;GMVuX+<c?0uT2_c6sBGvY7#r4C_P$kUx5Zvemampe)l}jM-SarCb<qlHEDJ(}<z<mPCZm1CA?J{ursHG~-#2_}CcL3+Q`q{dsd`%F~i{jT?vzb^A6@Yew|cIV-B(|2`AK@9yOHEBnP4_u;cAJ&pi1G$=!Ovq*mXu9}zqt=eT~n&_e0M@Y#c95mn#DDJXL)B9Q_$pD%e!vn4?(UHZa25t;YzvpRQC|M+f@<$x>0l_g-tv!CrZ3OV%v2o;p+DQsGMZR1fO8OH7DSQm4Q$`ic-bP^XAdWvMRvBdAOXp-$#~<Z|bu%ElZ7OkxX()=6S(^(97UJo@(ULml5!BxH2>iPJ+g?%RvdW_%$&;wA1|K<jbI@|B!aLN(mDqv%Z0IqaC3`H}jL>-fkE8xdBP_Rt*{~qYRLE!X7>Aeoir#W)mtaZ(NVw;cQNUIkw3^G%58>K2k8S>|_Syq&vckKzOR+>MrCNnV{y^7-xxrov7nuqin_IocPSK#!-(}w9x21;BHHkzv*;q9djiSI<EZK>gP=P`l-jorliH;ff-QNeOVL6L$*nbEOaEG<Q>Yd}e5hYO6>T%S}g@|_>UFFQQyH=7Bk~!B?SyhXv3)07?a;hNA8=(mf<!oErF?SBE{z~PE#%B?Tun!a<PAEA{Az|XLi<Tn%+LSwO)$EyXnK9l8_p$s_rl<siGTp(!mR2Gj83(Nb*b7xIg&7p?-=31~3K-2V6hz<{0=(RP%nKFQcH*>V$DZ@7O?C1-)Z|w!26LUJ`0oJZF5s*XJ3m%rBeS&hS7;;${nW89arjsKJj~d%8?r%2&Z&MyS7fELk`wo0XB30<%jk}$aBnyBlh%B&P$~*Kk=|wP(mSpjts^|W)O?_SQ5gZ2#sn+E&0ktjlK>EK0YO7+tgF^%shf5w-Lkn^qj{6r^RATh>>65Z?&mFLk_~(Sh}f|6I9uVsV5{F9f&t>?Gm+aRq=OXP^J$xMBebWl)ailj7BUq@A9!Ndd%*zAL_3&%vCvL05NukopU6-2Yh06z9nFpqk?NhD5}Q~~J1ep#GpJf$1TUcDFM~+(N3T2UcAL^7xs|_c>Ge_D0AzaK?A49s*Dky6raa)uYSM)}7?JNo5BJ#_yp&y*`tN&Km(3mn;GYM!%MwHUP|c^5g#a-cH>M&M9LtJ&<k9HWQv?u?p%lChaWO3C#VgAv8|R?EOw&SAR+ctqyf<=0<|!Xn4;in-sKnWU-I!5W50f7q(9f!E$mV9CP4x{G`wXYz&a`J9R<jJRCu|OHAb5(U)POeMQ;xoFAioU9pC!+W5LpU@umM$kPT}@AD>E7?tL8<wcUXTS&iyuOh@ma`DyhR3IVZjd`KuERUL~B*^PqdSA>E9=qL-wnZMaa@UAKsVa`Hc3Sr@^VmD%YSRp!&_Y&=&Dh=17GEZQQ(nCAt(allvUkv)K>vSrpkF`nAaGVV*_Um=U*htg;AO#mU8xiSjpt%z4C$~G_~7?p`}@J$r~+Cc<u(HS;-Nt?#Lc(My)k=_PY!9pIM=Gp=fWxJIT#cMfJCcxO*kX0<GQwcLvH&nA#-KEw-H;K%fP0@AC)B&O(j~{6LN8-mq`5LMM+OJc#S2oV@pLrCai;Ax5l?LpAXY4Sbcgc}_GW=q*8*Qs?Om2L<mUXhDkiOf9=;9v=0gvzP^w&UsQG%SG??4_pCo=o?e5*k{?DxqKG{R~tg`V}S*yDWVtr9$mlqOP6ctWul?EDmfMn&cGg<8k`)8&*PSkl=d0-h4cBPbj%i^bPMtnTSN4_Jxl1SLlwc$Up3#z#pYM`sH?v_z<GVW1sfjCj89FxU;pE{2A_v44^&Pqqb!si$r8T+?0VE|3@iHVEot>cW*S<toi&6*X<%pr<!#u5Z6nOkiqyjYn>?m3=nnJ&RD+K2^8>CbKO{lU1huh;j01V+a70?t0+2sgb)9?c@g@z$DVV!)HVqC@umVT>bu;W}Xs06<WB@D`zy^>tY@mUT&Qw|MWiz{HiZ8HAfs_xeW?O(ri5-n@St%p6cv`ls3On7|g-G7h<;HqK$eBte-1bbxCh#WOOe%0Y9=Spk1XIz8jy<6y7CLV4z<wnOYvZ$HBN4G>Jg}3u&ZD6q|N~oN~wBY$agVXrO@(0CT$SY<s>|ngxxYO+c6!oYjTmYBK?e`L^&d$ul-$^7n-dh><!f2lncoE;`CSL%JLj%l;MLNr}WbH^P=gw&81Erc}VE?LJLwCT<L4<2jd&2ElXP?q<~B1wUQzu{mYLk&QDFF-6~t9<7nh$23ud1f4o<T1ylF1NxDq8buIqqYeN70069vHr7;NKJY;3)QcaTj`{FN#N8*m5gWn?C7<bNnemF+-NTxhK#LBmJds<<BvYi_JKJu+lI^N$Dgbb&0i6MY0sm6wF_}s84v0eS<4JUk0*~>k|HI+{h65u;RQnzi)f0}VtUmLZZ?ejOZ6+H|0{R|Dn2ZI*Ue`<i(R#86fz-1V7!_sw?rw)m=v^}GYgHHHMx&8TkYYis=GV<M7&siapUST8W9q#p{f6cz4u%8$Ddnd~o+qOS<}1(haAYHSf0S8?dEMn-qwii2y<Dal_AhBw;l}DBg!Pnd69()FgEP&nbIVVeqO4gWr98?NdJ3Ij_>yTqp=hk^*Z-(8Fx?VH<uY7lo5urE1$`(_nqQD+-A|ZSRYv1^&0?+n{saTl>$*@hMlRKSyj*)NcR<&4>3}*Q6@bI>XO0B6(cE%4oXUghn<iu8Gp{ObcK=OqL@We*rAPL>DOao4B?Ei5u*a|p)<W0_iU;}!fiR#>hQG)C8~Y-}&p5l^i~F3Pj2(iXYSLwA^cbjGY$^LD$#~BHZs+?=+JA_^0FzM;ng}Im&_HmJg4Uz5Sgy6KPBKJHU+H*+5``!K(K<2{jpIKu*rk97OlJcH0v!cxwu8T{@({|;@Qetg@)jEc7DuF^vtv7ePznn{VFXt}LYQDXB!|U^2luRmwwz>!kKIz~JDCFwiG2~*G11{$w(^USxpG3MbNYNH=N7Zp+vP2meG=7_kM|{!#EXLRICWI8E4bi7#ex8j@#G?(?x`VD$F{mEgK2HE1V$)lQ<8NJ9Mh8VDcd>Z-T>3jHGQs4L?>mzyrn<2e56c;+fX8N!Tfdc;M`|GU>i-sew}-dy-e(GSRhI)yXXhRwg!Rpsvnw_c0n!6vMkFs1hegIIeXA#388oPlMN;I=0TUMkK1~4J|HEl5K0*2S+G5#+d-m&E0mD0WRmMs%hf5NJ|7^`lAVFF*4jKrjG*S!8k2t7()wDOCj6iqXUH9YYL`^%kjzs?B=I{wKwjh|0Oi{S)|=akaxQm7#7MDktIy_*%O7NPpUp6CXH9OHxJq2s%Dm^x_-om7YO`iJtmz#&k|%QXU<jke2l?a5U41M`<1^y2ABhC3D*9RF;7{ar`$UjS_;p<)Bx%EXn~ic*IqSiJ<KZJ+8Ff6XCq?;54BHKj0u{K^vmT%HkPwIJ+`3Dm{Du4WS|`tL=cw9>D6rs!_I@O+3No%-*S*b?3ej9b*d{;O9C~JVcbxIb86mTww|PyP$Fopc5kwsvAYDhQef=rXX2aLM96W~Y9QBh@y6q@;N(tfat~m5f?kn`p#VAzUCyx;MT*moePp?-Jw<DO=GLHZu=z83|xtTYF{(pBpp3;ai6q5cT`-JWpkZe~`5#z9JAi)a_6?(rGD!`C2zSfrRZ+7(9S{%C{jC^GZ;Q1I#TSHYohK#8qAG9h?YFg`Ydgma@aJwN!<!WGJboLE}JZ>+Z=kZMSUAHX+jV`HR1-IHWNR3I_>FymN%gdqnG<(86(xRfzTAqLxxc5BHOd|r`o6qNrLTJgVocck+sgty2Uznwy^0_4)!wKij8{O)tlVy9dxV>2Wb8PoL_o@<ARj5xKfP@j9%aZ`DlD4S_CF}sGpE|N}a`qtaeEp$#Wo1={L!qQsQXL(v-qE&n9w^j;R6BPSkL~U@>?^e5V?=7vN3k=I$@9GYlxgzyxO?@wP*OCRdYV8JY(O=XM0w4Vl1Qb@gu~_Xn$oFonsHi8byT}UPM?ru{>VN-e2Dhr--I*aB3+sWRjfo8j7tb}T^>V4-!6>wy1q#r&;~<g(>^ZM0PTHXT-O!)s738+)n*mzGRW&()ZDXJUbIlfZ9z`+`ZK`FFnwy^rYJy5WV$gb3is*u6d{{R|5+_fFww*Kld`g4M;idR-`L=YqJLy3N-8*Gr&D3T-B5O^A{5J~OrA?o@_P<hC&f5|i@s$aOi-62kftY;G9rUPW7=r(_ke&U#2;x$!<(ufy<k*czo=8PD*50H-DQ02X^%!Jy^_{@Jgp9AKcA3&JN7=-o)Xo2$?JRKZ~@|?p@f6<{Q1R#xNsg1O6KM#<-8zE*m}}cdN;f#p{IDmo)d=FSuhWalkWeakT&(^sy9<kdN96z5{c4GXH2N!S89f`!0;9=Ar=^zwN<YpQo1Vj6mN?-RV+w!s4#1_ldT@BRl@ru<q4tSs6={)Zv+H$FaQ)5A`pn<;dnS6&axO$`vLR-hY^#Wh?fP<0rMy@#qo?Y3|L@*0T>w&3^V}VL|6tBxSSMJkjy<zhQ%c-L4sCq!)k%3TG`;~;EB_zE>=eZ#?NBODai2YpwkR-8V1A+|KLVG5A#tpo=QlqgV&jz?vA6YCB2U>!NW6Erv4fx6eSa}(r*+Wz^CMr4W+zyMbwRn5vyjsbnlEmlglPC(_iWhDQHL|JJ!3Va*32m99&hNcK^7GnDF2p>u$|#^!(jW?SuG{5?|=>#cC;vBs}F$B$z7Z;Vy3^@gJwSFKpa7-`=)Yb%2?+xeNTx)DFpf2~G|@qXMn8J4fAYHDlJW)fyh<lP1>rq8Dl_q+BHXFD|+LY)J>}Npeir(^ZXv7cgNl;7iRIgVID*V_c(g03S|cY7@z4Sw*<(xV(+C`XfZmx@yRsWhX<DM`c{B7QC~yd<Kn0EgWn^Tp(SPrUp?p@DQTb3K8Ks_stQ7Qb1IMM`wfCiKcb+!q|n^L*oj~cBB)USUO3D`-VZL?d|`PVPiTpqvXN_sH2{7?CiNcN$=5)fC=jdb;{uxQ$CPTdNsW3c*U2V_OY=Kv-l*hL~W=C37ro(+<$bflngD$kHMNVNh>?ivHPH|IR)dppCp=4ZlgcsNs7$?D(Q0g$dE+K=1djoYH|wZD8ZQ{f)(8yrxz0Rc|ZAy>8*2h0KZAT{tN-$Dq_Mil$(S0z4*Ja?EwT3h^zS41scBMVw@*XZ0nZdG+zDJ6HMgzL;R<ks7Cbyr)U8ofWi@=+r^{neg)N9?##*n1S_;Xg|A%HaY^0{UzGh?O4d<E0Q_LV(vkEZuiTtEe-~AYa)5#vvvkz6(G_^9e|*>~{y5Rgmh-@3y5+>jH1GB9IHHpw$d<;JHxF<x;-o}t$A_B%?=p~U#HnKIE<o-~p=+auL~4~LN~<niVCNHxc4WA|U9+G3<s#LZ@fFT3u{3DYDud|U1b&R#g+Ih5;ztIq5~ZE-7N)CC9lgSMD6`lNour6H;!?)Os06pJL*-Pq#d-4H5JPUB>LdMS8>j<0)e8fl<O0arXbSwN2Gv0|s?-3-dNfjyB3nkuY9kCB&afZ#C(keN9sBkKZC%TRruy`eR2eO(dJqFV8e(mr6$ms~O59Amc`*Q&P7}E_lVg(d$X0R7LMV8tdP@5jkmh;CcpO;Lnhl8>q<E|)R5-vw=VMk6y>O-VFyzUz5J4BQwMJi;GI<y@MbktgWRmtsrT11C=1T=SAy~m^YCN+T7`#pVy1uAyW$KQmxM(67i6m(RYByFGi&Nm&YJ7=Bxi%t`=fU#sMypIb`~G!<5m+w0Jmz64kjXE^chS(xLH?RW3d1%DLqI#SSk05@5QNWGXfNcY`!C9^^B6WiIMCtaVVxT(`XMAoNJGKvSzIX;*0MbSrXr5ULK6Unrs!Y8+4yjYruiFs6A}aqzq?Imz3)EU!6M5K>H024P?p$CGe|8fgloxn94=Hc^7OJsL`9KgC-T;WifWLG&?HKk3Vu4yfcuTbj%7B+fY8)XEDY=@=WxTq;E@`2HuiMkNvfdZfK^hhfLt6SScQh%u1?+OtR<=t-mYZ@m4Kj}PdVj@!g*4@T^^10N9jGL<`1`l{eC;!-&PhcV$MAm%>W6(MyQZ~NVFIeq2mgDLae>BZfi`I!GtPOg6Z}eN00KMg>)gVlKPz7q0v0G;T|chlUny9hRKh?*Ku0z+6WiVSz=h)8b2Yn<%kjV?M}z59$yN$l=wDlXue^8)kqx|1<`7AXCcGjky4TzKS?nx!nca!VD3jCrw621E2|P*t><GUg}rie-GUHV#<uT{3LLv4ipE_?SCqET&7~cO_{*lPKiX^x97)8;V6`XNQGh&?0jv0enIY^s8df<)$!=$+l2T%=&z^E%e1AxKV(_r>9wfnG<e_pb?+~+pfzNefy5xTq<dTC>c;#tfjs=ZfXe1<4Ew@<_>sAw<9PxkbMz`|1T++jQaE_jg$D6fbEg7~#swV{V)r$TxDSLglpWH!3+JU#HpX54{HK3xwdZrK<p_EpD^r`jc`VO4d1~S*VIVNCrX$ZvU0aKQ!U^+#u6@oQU4rksove5mDxiHO2<4IPN6Qx98#XP+F_>Yhk(^2`p!UpWP8gDC`j$$Jyz;2sQzS!Ot$;*4!nbdU9J3t2LYJrdMviJmDSHMRe-)Vq|Z^gk<pYR6`^>?DS_d=P|<GN|LVbO2@i!lyZyy8-%>||y+9Xx13-s){!m<o*<32n`YS-O4NogvT3Y!yFk3Epg@)V(vc>bS7eN$==rZ;*^Dehwl*sAVr;ykI+Fqvtt)_~{-5X#RnKaF2r~v1zoLasbmYmxmV2*@MFA=M5Vn8CC1I6UiU~O!oF>Xk}5rZxPuuK+Q&?pDkUm-A^;SiY=o(u8)=aA9pEN#A+Q?u21RrxZiqJR#hSb?h);T>S04IvbXEl10U&9>c6otobF~ltca?V-4bl`QYSGlfZjV}X?t89M(Nw`61ChL)yGHi>?OeL7#=1PWhzC058l{WiCD0jSY-0Ne^FIWf~VPmuRW`6Crr9r%Co=qz=J5wz;ZE3KiwAX14bG#rI!VsFQbUzTt#vMPhk|SlO%LZ)NqeF_=ie36T5LoR!1si1K=)o`z_L17i%o)j7x3=-*U1ze-u;}{N)UWr<(-e72-@~M_A&AnqAcsKw#wIYi#d*$xv)11p1lL#+$ij*t(hab9WF<han9&ywuX;&~NCL2=S0I0B;Rqq^etm<`64gKeRzu+Sg9;Wm^U3944?>Q9%lYDVgG6k11rgI8u-ge4kU<<a7r0v&9e9pU|&JtqRU<SG!HW$SNBr`>)097STTEg{XO^X-($;HJQIKUv8pey2HmlQ2)^hz%BWAfX?K`iA8f-H!W}ow99`rscOkbhvC+!nnup~MFfG3z(lUw8zd=-j;PbfUmn9Vzh>pUg*+xzVI4;cvx6*2zctN&(>F~i+fo@~7iMnBXh`8d$sFRO^OHW>+cDq9jMq9eFTLM~cNwV55UQHjINI94B2lmrO31<|RaRe|$6sdGV*QMTutj{yhC7F(2hEIB1n*1?ko9ttpE&ez2fAtxf!GH@VN6Qt3RZScV^dIqX>_0Pl(E|?$NFaBVDV7t{i7^KM+sy-qh~ZbJ?{;4=nn_TF+;T(kl@P!Z1p9b(D~U{)#qOlzA54?pO(aG+Fgov<S%eo1zRXBu}9-DPw;2z3UXJmv4Vfp6k1d*#dKT8OYoZ{6#-=@cnQS@S+F0NhpfA<c94)(k}LcXdpZ-k&OhW;)!j4IN-xZv6zP5z{^%PEDW6gxZ((KvQLM<JOk)LRh9*~Mp)fbDdY7)210?!tE>PMq8xm0?zq<K1BL?=YDK_uPqm`AGr|kvikjkvoy%SU?3PYnfd<S!40DzC?tkX9?%0ana4}SvcZDDTKS)_FIZsL3c@tS|8N5*cYsx*>L)vQaHq!*d`B%KRT&DGI9AlVA1=NgANet=asIak(^9HOf2@pVqzPR&)D4<^td*dvWWxyP-jKj_joH8-|ggG{AjShh?Jh)F_P5N~$m0h`9QltGCq5NnDBv^JDwGL=F^5;>*z{%?o0Mzv-SOEkj!)BiQDjcPXV)i`*y=6!Jj!6zV5T#FKZk~(cs$5jaYG2CEhT`0`}=O!9W9gbFjko7m>tb*#kmDW9%JZD38ho(=)oiNd|1bCN5yMtiSXT=%>cJ1Smm+(Lqf!Hw;?PW%~{c>ora^Z^9Hr%aF1caz6Lts8!xHTq3yNRmYu8a>msl^ahYC)Tf(#__z{Al<h<v}2%-*Ncr#Kgr>R;{~3cr_LPOwNfVV+Mr%0WZ=+TYss63r_CsGdh6&QR^G!a89oMq1F*ldrF81p?+2K>#+M}UY`)kMb^OyqD13t{&f!DW$1@LGOfPLcH4iIo9_zAk&ueaoTZN(YS8#z;iKu`UNXKx23R}rqF#}vjA*eeH9e(4vt;b~?9BecxxSR@`WykeZQ&-E|BrmE<!s|2n=;6^(6E73G++=Wj)uuK$WG<hB4^#}>|gtV3_H++J8@smU9~7o*LiVEM8(5p%LL=!DW@os_;d*`LocJ;_~D+)x-QZJhwEs!lFV^<i|*l`Z}688u6by?QmYH0Z!*Et_C)S48n7QA={Aq`mw;$>3L0XDMcoL)gVIvG0{#1kw1+MC0p=Vvpeba~^GaPsqak{w3hawCDNG02Nk6N>rX<ot&%!n3q<iF2VND>g(x#l1E7hd|(O&Sc;DT9n;PA0-Lj}{yrSSC%`gbj>V24?v6erlu%Ws<DLz-2zHd+>amz?PYuz5m0D0C&Y0wC4jm-D2jlTBt+U}b%7$D=Jk-~_8i(|B$l2?lC|*x`X1@*^N2xXD1!9rl_;#EBr$XC?q$>0zoRne9h=ut^kf^Ow~(BX;#vIw91Si@9HSJTK-l>S^qZN&mN|*ot~&yg*OY25B*)-ZE$m-)Pr8qKMhmi=6CVXqIC}{-^>Lfsyf!DZ(J0`c=nKm|l-SvO5_>C)1DQ<5zZp7MvF|s_1@4fifA$s<E(jlCLP(izp%ii<f_a7c2#VE&w0C(bdz>Rxk|~xH}yO>LJ*LMtHkj(6j|IeUEL6xpo#O0B8i#{t_(Trd8%=1SuZZb*D1=c!UZ3o6O)27kKK+O5y>>e5e-PsnhMDbWA*QqZj%*e7Rj}K&zKj<;5G$L)g!+ugz7y(EKVJO0^EOS(4+(RpfL5icOKn%kYL)d9R7)9a<RIiULH8=~?dev@>t!krSO%+HeE-a06~WQ@{%~{LVW`{X>2f1S4Cf2A4rU0wFiyl5|my<MF#|6M%ivQaS*rMgC}qF3LQhR;%{#FSrG+G$(Z<o)Ax!4EAEzVJ^lFb2=(<5hi8DR`n7>+$7}JiZBdji?Xp<VE#nzIVt`iWONF&+S0{JATb1RI5nUVR1~3ryWXm6X?o;SS3s7I#peUEk4$`2w%b69`)39OfLQo?291L!5{J_>tHnehb=p~fm^A9X3Qx1bO;{)HVN4iQ47Py?^6rbEJ<1|6$V+i*l)e<9=apJ~8rVA%yXTgNf1d-<;GaK$=q%K=8Gr{{%KDWAfL~iu?){M5j3l{i?Xg-!QNni3l1wS1*~}kybQSKlcmTax@^iT)`80=oE@Q=aVdMWz`@bfHpuB%{zF^Q%qtEv@=2_UDdT;~@9tM;I9Ya`1C`(QAOrjwSGeg2@kIs?H(O1fi&}Z9XESR_)<fT{$M$*XnYjXql4ZvtkDV$*q;{tBefBcG@teQ(PDG31cCClrDlARP6(tnK-PH<Rsz{LwYq<0030lbuS0;d-d*qBbnhe3nQySv*!yYD~*?M^0Hg)^4(dikv+m_HIhK-N4@#ZyC>Qq8iXM_&%B6F%y(Bw%+>3Ks%P3N)B}o6t4%-q2`=SfxBUmv}LLxf-9+c)JIg0^_k?rO;F*F7-yuHX|-0IA=^cE@p_!mc3>R)IN_A$G42o7bvMXI!>VT2@$^kg`m@+tZerBK#?%BsPMJLc70HRG;TiQ3u&U|*DYTBUzl4Z0-&{y`A~XsEIR8i=&&txy71{)LAvY~1gR1UMoy>Is6M(r-d8|{Cjb_4lMNlpTXJfVOtImS6mtC6t*0|Z`W~E~Z6YQE62VqHk}1y4w}$*utVseWI6f~Dc}jo_Jc5UPh?LEG<BU+fReyOA6FRA){O~Nj-z+~C$J&R6=}IK8Dl8r2KtxHUU9f67Nj^3dS9~P|VCqimtsSRi#9dn}`Gn;nXy?V#qDd?FV^OR{68C~z;^Z1^yC<(wdhy)GOBh@qTmx%v4l{PfR62Yd)iRu(;us~7^DZBePsEGDvm<b|KC+VVe+QUuU@Nc#mJjkXNmXBF@Gf-%E{&u7Qv=)LNG>=Okk`QBYjD+QJW>d}8Wp7A(zPHm)gBB7g54nmKvbwjI`%VjLC|F51wwF>3A7v}Ug3OkurJh%2+3pwK0)jksi7<*wRsh;)-z<+Q=|lPvxc`tBdTQK9usQ<flW##Hi)>KHM!Q@gHqVq4bRXlw3sNy>oKP0X$oH)Oe^l0K+I$Oo4f?(SL08U2;%C0r?|aF3;)K2ZAEp1Ai{`EJ&^t9fheM!CnTF(&NtwkvZLn}S>wct+%s&~8#G?4=3BlCob_5}_|mR#E_qYbd*%o$0<-sNTcMD1)E>#HxNrbpZvs}K!<V2({`9vSX5_636Xb;udX+t+M3eVkZ|DYVT==Let}d~V<OU#{_wY{DF+v4u%D?s+Hk++-H>MT9N0v4SM)z#;sDW=DzSrjvy5ZG7%nBF-yJ4g`7I07?cu8{7_B|5ub=g%A6a1FE|Izp<|8Uz5W}Mkm+T3i}8CN*T5=&V#0_<;QZpfidK4l$t3B5>3!s9Zeuzbt@Y4SGD^cD@KemH&}RBDC>aDl$ZkrRY3o2D7D80k%Dqo5(sThJdh(P$<h>fmRLe6M^eK2v~>f9=1kD6<4$P&8W@_YF$#Fy%RTFd=$+Y3a!5PcdWMM=GxGu)LKgS_efE{elD#R+5uvj)^5?<7qqeI3mM;kn!<zddFb=us{Z&ABon8BF_)!0nLKl0{bF%Ysv`e(n5BvBKmcF{o;PWIk>q~O}gDE5k-;o@0p?a0lZ$8?E*?6GZro+8gca{C1RMXI1!0(TfJ)6aSJ#QRd9{R(RG^1aQwWow}-{)6VbPZ(9W|H!9h?sexB;Kezh#_t9H#pzYG~cx$5E4DE%l_UXMUHR0JEbdihy=N}1diY45oG|8;U2TMiU<vtQu_Mj-XlS%Y1-E@u}xA7nb;p&ZkoZxa&F(pr~dt~$MNoknE?=E{wr38-9k4OSM6h=sBWFq?$EB?jt(a{o~{0MJHy)mbv~eN#5*5KbXNHZeAXl^fL!v8XfW-DbLoV8?liLYi;odT9v5bF<%LN=+2jD$sT)F>djmB)n&A=RwJ=gkz@yi)`al7AQ;}h1KGitdpnQW9=iBL|6v|ySYR(@{WzG<BG#z{pX-1?=0-PG;SsmJwar-QDG=D*fu(!kAHaG>H6f2OZV`2!uxTkP4<m~A2KMzaw$~%7vV~h)gVC0eiUQqy>3ECAJGk8iFq@5Yenbw$;f=*K)RoC(Oj?4jM@>DaZx@{9wjk->!A+6G}kHH1E=bgpVwNd%lYo|o#2)I{TmCoTJgL_;5`#gl(V-jWlg=5Da#@kz5#<HnEnH?cwq-Jzr~o9flAK`c-YRUnipA5b|xL8=j0i>0CzMlG<`rIS$x?Y7J<IY5y^arq>7Up!4ln9+06w_8<Oeim`t|<c+~NxbD+F$JTqA~=^z@6{7eqqPvHHlhOavk`R|25O7&W}Y1C243l|2nk|*)hh|80gnDs;1O#<HLO*S4mZhU!|`c4i#VYPt?lL3ASR&NXJPKbGhx?<4YObVPcSUph)wdrSD%BjgP6e3jXXH&Kw33lN|beAs)8!dD)OcEl>Z=q6J@68CRBQ#Z-*xFjldXK&c^wB&k>nB5Wbj`!<W3cRoED{9_yO{Sn(aKYLam&qxS&efY%_i{I6-#{sjSbbA+e-4zd%b2;x26VQQem0qYo0OqZb3<nuI-mOFv<s76pu>yceBI~Ok^ZoCi6QI6;Htx#UyPb2;aSFqFXkg1=U!aQMkPkReI(z$FcNRnY{`Q7_me16$|<+yovg-lW>{-%i=J9<#tkgbKs~>Fq{P;py!kX+rMoY+-;`tqlU~&)nUM$D@*SOEH_N$09_HMhC~uxl{0TgtwC<Y&wn^0n-VYo=@1+E!30R?vmT~IxME6Gx}G}q_tzKVdf<emQ@<yJ=+!`!E8vhH)&mX>)<&3{+h2v&k=J#x@l{I$KpfTmsgeFH#dDBizOYmzl)fL8q)S*eq#h!&@&6kdBf0Nf<a$52)3lsV1g$<YYEhC>N2(KBtR}0XO639K?hKn&{hNUOoRim`7Vvn&2I@IzC?7*P2POIEm_vv-J>q$1Tto*#ZZ9ZxYXDmDwUO3@>Dn{}cYA$FK}v_%2?}b7E$@ZGC}wLuwvbR>)6W(<LTIPNOAi~MkLRRmk#_5-*Xy2{7X-9SnagSvEA(NK-}&OQ(GXjwfTTUB=0EKcyGp3u!_aYh{)JGJp;H}jWSJ4Q<NET*3FmJ^zmu8T$D%f^KJ%GG3zapP9nPc4_iE}NOPPZhzi=W(Jy#RrBAl0~PMUG4h*t}2MF(M#0Yx<)^unQ(r{Kd$o#TrZQ3SaJ57*<UPDQ&DLmL=tBIP8l?G9llt3y#nPSAsdIuZ%H*Xw5x?`K%}>{wc`pW`?Hv99{8#2{L{m~V0wsIWbhru<k}con6gt2U=)KMW_4uF({E$9u(a(`7IT$)t!g2`L~UfQ6xS>|olm$5*679r#rQ%gkf~Y$f5Q9^wd9jJu`V3#_PMn&tkuuri$Sp5-vx@w#NX_NnDu{n%9hk7dIwjCCv4d=&<zlPec4Iio~>>j){${cebEdu+%y{c;b2RG5ZoEwyclWz!p=v&0{m*8+p%?=G>Sz<wD^uKge_cIg^FY}_V)@d7)CsHa%A_I!n-T5ltcT708-GvmK?)>0RC&DAYQ-+&@%7E_kE-X!#&2*q>cmc?LOMeuZNdS}2B$VWVfHG@gx0SqIS-BaF4qVqHuwO7UPdL6b+3NnPhbB@|gFmIH>t%fI47zqP+i+$cQDL)U2g&#j-r^@la+il^&aynq#?-&+KoH&p64O@E?ECn4yj-`5A)(@m#SkgED16jE4%`3}FY@{X8(3`y%`hN@BbVJ;kZ2vs%RR{RPyl1)mnhXNdeqoYrC=6BPDM0<&hU3R*pSA}42+tl@z?I?HGev`2pij*Y8{yu%T*mYm?a)%tGe{aRJB-jH#l$jC-FrpaQ;r*LY*6BM^q^hlaCAmBUuHKg+UvYCVaE>@K+rKtR~gqO;h%zlR}ZCg4|=@AbI|r*CKhIWiftS!PUD{dKVUMm;NGFSRjd1~LU#$B<#U6ut}rXT3xV^LX~|B7QgAvJj4X_r7Zn4HK<nKW8{40NGULRfAGZK=M`RVZv-DACJf4*NXEyGqmNDR0WO52MeugFaPnEnXqH2_^>IzLMTIEpWko}M-PI!2Nd#pSX?z+Fpa|V-Dk`ctA4|3wl?A={aDA+EpR%F6^N@0>zpCmWK`6@?KT)z8uLfGe-AA7tc0(Cyf<+H#-ULbXoR+N8Cwnkts)1YlwYf+|?PD;nOzA}I(9r@j;Mh69WQe^`quQ4l1-%(J~N&lvMOgw_-)E7sn)Wt?as%!Vh2KD!Yc+IR;fyZfI0#r-yYD$6_aGauL%q9`qg~GScj<fD80mrsO=bSckxu(EMCU!Blb@tJ-7*=b>T~uVHQ>~kk_>p{@Das851z61ZHUM6j3A7{<hF{4!X4JV@ehtO_<einAMz*FL=zjK0i|o>5x7P4p4V@P=w@k?+1|Vvq8=vfneVgQDZY;kbPW%W0-QZGJvnM?)A9&P+2|;ZT?>;xiG9$;-?^rT53+l~soYJ30iVGS_Env(>Df-ZO6;2AriM$zb0$VtBgDkS30^isZr-<6u1nwxl3v3Wr@ARr*Ae>YTIEf#`$fsYV;H*Tp7vX)WMF|AK!+I1$j<qEoIA^V(+j@%=v>r-VW?=<4utUzPA)NFDgm~Npf0HV;aTqDd^h3g{Bk7g8478xg#SuSnP{W96{jKuNP0%C$<uq?@XxHcSWbY@m#0E+zVyy=0JopOj6t`mIS!*$`xsr*vB9h-W<1e(TIvoikyg@5`96v$%b>BRCr!#7h6;fnBMWjF;B_=m8BU@lUy#LWZWUrNuY5fcBQ5KP@<vYW6_|ean13{!DD6@eUEn9|mEubgdIxthhGo9p?8>pi&lKL5lF?+xbhUUnnw`}qKZLByj6Q|u4eH7jja@p9c>Y~Dh5nDo;*_mgCo9)09`0vJNBVIk5aji>>HWg-F0y-YN10!V{w^QRq^OW=uAs&Jtpfba-)?%sQUXj^Gr%`}~9rbU8FvO|fE_82=4{MxzS29m0sh-jWSDlg}Ga5E2iPTAnsbyNquO2X#8CBCl8&GJAccv=a*qH8r>F1FUkb_jMV60YWl|!zJ$N(tBRY-x!54SE+(7O}x7i?bba-gI=3_O_!MC4f3D6pZxsUBFa$wXpoe7TMZ!yI65gBO?&=LN-fqUqa0(?3}L_~ubcigz2&O<%B<V4Atv>E&~BxE>YHOBQno{NtJ>=(ib{wNYb-nx2JL@^!NY#SP~;W5V!3uB2APIK)qQmhK`~^sJ6D_Y*OzV`(q;jg?((*-`()K#?d(+dDAF4<_L=<PZRu6EO}zrmv^<hqP)Ppc|5Yt>r^7&aGEY?fB}Nxq%MmS^Ha3D+Nq_mlY+%VELio-lKna)~E28mL4AoFz=kHe#gKb&}h^kC$U2HTWVV3I<7x?;*^a*k(Vc1a>9Ob{0E>hk}3mF(2KYA&fwJGrAOZ=zkhAYi(Dy+^ImSB>JETbp-d&L{e{{oFnblI8T=Eufm876e+(BHlRtSol{psYfsW){n(S%#__I>MabejwRr`>K?19O>0pZs*gpfrsxX*Si;On)OEtYj%3q}W3m|6@U+evtsVBWZ{Y^qwIVisz$IyGKX^tQVU!wG0XDjhl4P72N$hk*AQ^8(3sE)EI^TGgO|Iew35sqM3P<ug%_mR@I<DqA4V*4m*_#BzC4TT+Ooi6f@@UG|Y}vE>TvEi99UHMmY4gsDiyK+_E9o9O0iTs>#3k7%`3T{u<H<&@37ed2~WAUS0&_AO0LMy0w>`|N>ES`@Rls>`^SvyF(+h<bhNPt;BQ&Js()OQm1jYt2Be&STr|b=qDdhj#L8N~;Flec~c<E-Lh_G98uSxLX0`RnXbjj1xm;p~F32IJh!vAhgn^byP0Gz=$jxGf`^ge?81c7~845x_`ni4y(9LMJ6JE<I*6k9(9RgXbc-5SzgEc07<)<WM~UpBtVidDp80*bQmODXE^-`;^#$z-W={03!W7fP){uI;ndnoY1c(0icu^wxvSK*84V9z0=qO`^FFrChZ|7Z-}0$tru%so$P?Zv)f3UQUi}Z1zB3>q6pq9)Q~)bHj*+=@LZi+x-kCejXNkD`_Qu|$l~GQ?qpNc__GG<1$c;oxfOru<g<vI*v5nnJ>)b>FCPGz87;{7-J$&<jc0er&g9Swb*xu`SYBqFqqBf~Ut0p;76iAQf_PN%(okMgLMb;~Z1}fw$rAZ+1AJuxI+*g}atS*V^sk~t3pH>9%{2_)|H-?_xpAn0F)w(AOtx|6=K!+LC06CL$fnj45W=uG`qI&{N0*xn4fVT>tYpX#5ljopB?brBxK$9Hy+f}L#9&<$(&^(zWFfZYMMNVK3YGDtWhc{Kh-Sfp7tprJJiaAQdmFohB<F1URPh^aaPk69I4o%zYBQq9anQ9c^C}zKF)kA(61|0<*X;s}z<|{hjMtYq<%D}-9tC~`Ar{ujDru6C>Jp3u!nmw?(ij51J<=h>LHUbTTnLz;|xSVdbLl3#a6ucTkIul2n1QjttgOLHOIDxGZAZ1sqSb#i?i?K3+zy{%Fax~=?^dG;el0+UK*Z|sJ$Anh%|MHoa)qB~>UVRMa#wk!WC=Urb?E9wxYm}@s&}fYVWmhZg&pcu+v%68DdmJZN*5r6aYCsv8Y_u@R=5$MQCn4KM26T_KKYDkM0OqN!h)i5DoZ&_GG66MKPINAoFY2RKG;-l~G)TG60Wx-S+OPYSf0&HMCI!6DrO0R6xX}i+;bw;fioR`D4d{n)*TRGPjdn9Mz$db%n2fB^>u5<j9^dizF^UZ#?w%TSTeD5l1mQ2X!oZ?c8v)bMJo~&>m4E0@NM{`DMGIzf^uztW>Ft7r*eYD=!NPanq3Zh|B|s|0oid!$<8N<{IwvMy7WP4laT}6Fztj}^s*eqf{oqF9a;w^g8@?4^yH@-sUmY~ckx6a*%lPAL|C@j?naj3$Wn^nv4Ik1QnSp@uQ?MJp-vrjEC-15Nun^N-c5f!xFz-y+dd9@<-N)l;bk(>0A~Hq20Z>II7A0VPItBp@h>87Oui9??H}KM1@icU@TZc4BCf;ctGC;mNJc|b2G~z{uN6UIf%>%0xH;z&=5yDoH00Wm)@zBwP@wWL100y6(*9$gQ;U(9ppdG6MWaAahG~zi^*vXXL>fH-yNcx;q{DLx`lxGIsJfziI@NH?hJv#Sw7cc{t8NT2f;#3;IQ=J{NETCR+dLN!{cd57vB5%`1&}p>fTaV-;KT{0r)=Y@5`+SxQ8N1#XuT}|(0!5YPBn?Xn#0R~?ef0q|Xza4KUINYv=k!3Ou1k32(VK-Ns5w@;0ypYswCa(DPhj{_2xzwF7NOJvs0ayd*Aj*vo=tiT^#e=Ou1*rS_p5cWazjxOTM!jq(h23MuM$?3J3{aBtx-Fa9r3f2`uy2^Rk|Ma+7Y`1gD9%|GpxlTtQ^7feCE_2$%`dBWxl>O6cqtTHTNJ&g4~QQb4d514c!NWNo-PksTVGKJf@}H9*jn~Pv*$OeZ(cp{|k=RL!e5+oaB-?qICle;XnvtOeQi_*Mq0;>qTC&e7xC)m&}G1kRwq$uMddi`bA-y<zmQ9NG9$`x5X_vVsp!gQ(aP#8f$35w2nNnUkPI1w0wvaUnWz=8(?dQ*5U6To)ozM9cDI)u{2RmRko&GA`8|$)VGUH$_x)=t>Q(AQfDFXc&yXaq;Wmi0b3H6R+kW|6J-n~tH*|u2o_(=Z8c^V(g01Wf&>Xmy6l7*CD`Cn9-7p3K=^nxXv>*p;NnRf4vlGP_}tqSDw@>7m~d%96P3IqtsJ>_Oiw{-Vy8%6fe=1skMW98ZpO3@jW08z3H=FLsQSgi(K1eY71%v7TPR&PRA`<zO#E&qd$<051#g~}F<4ke5J_JawyhLPMqz`ZIT^BvHn!$5f_UrooAaUzR*V(9h|T}+Ty*ILJ)l{*Vbet$>>8~3E^r%dZkA8^Aoox7E&;!D3j}JYlBUWji)T>1%d6Za33pi_<YjnHNJpg5JTr&#s0@`%?#hD3tzp*+opOwrBs{ZXjD|+WJj@ZK9kNwhiKYOHH&({;We6HM*>XR2RU5^744nsK`N+(DUI57iDIe7o>W8RF|FD7|<hGVY5+(z>%fJ1Od8wf<pT;h|@g&DH&HEV{CqgeZH%TdjKe}SejENc(@#L7@o2ga8fMBuQ*tZS(z>1Q~A9bTAu-?z=?8k`8j9?9kG}jTrd-u>N+xd>DKcGW#lGGkTDZwJ%S$piX<f$9ugVEJLRM3<49#Lxzx}+a8cI+1hlHJ-cJlLB7&#h$Oeku5c1Erd6{tXO!m~n6PM^h7zNFEsV?`E==tVNUo5v^2jBKa7c@XQ(I4)koUjFdkR=x#1>oFI1wmwJ#-kC?BE>c@EUm^}8H&)khzhit)}K7^pwZrK_}*wXct88IV~*aGa!zJ@P}?;t?N6x60UlL&QyEEI!8(h%LZ0}&RKWrL|HUKlRzu$1T#?jgtLl!g5HIClup5u#`~M)a2{dyCeRWC_Y4gq);#1!c;HbCRImBdU#lxPk+qoW1#UQ)ot5Bex`|^3jy~*WSM*2+lGFd@$wjs<0xG03KwTozu96_N)eeO<!CEGBENa$<luw57@e{7L(5Q!udeP2z9sr*<JH~?iq;}#l_tYMC*8q^%q|Ld<y3QT!3RUZNBZV^xe#&?m||&{$<|~KEz?SvdeM9sh9A|LrP-fbx606t(L18YIU@v41Pbkq4cer!XX;AlK$9gU#-##9vAW8O@hbkJY;@trsc1*5cQi_V`S4Pga(Nvit2QATNjc=m(Hku^AJehsPVBg_WNo8%H(7N!#1w`mz<0-CB-qy0uIlp|0<~4<Ee3UYdmU2k_&E%SqOy8HbcGKxwK1#rI-@2MOm`0{M|2P#xrx!0ykf+)p2@N=VIx8Y26DyGhhx5V>!DYFk(@#e|qn$D5{SpTT*<>Br2+xhzb}v-?GOqq_9%y-i5&}BMNqDuzFJFRzY&ox-iI<HU>W0-bUa7$ES#<`@S|xM^rqV2pnB2x)FyE;MW=O1teg5yo6_3+pA9fxQSGibx3xJcSndD&Yt}QJ*X{h6Km@fv!-_zHH(H~GNHbGJ`-zKDjX{n)=N^Plct~sfv_$<v<92;&hXvwFLPbwfjBH+!S8r@t0^oLI?M638sM_<D-^T~XvmlqwT$?X913O`6DcH>M)*&^-9ds8;v`f!&O}U)kBs&_r4jcF5Ou<$8n!g!gs}*eCIwE~DXt;v35T6h&iOJmAC^GcWlzi{U4gO2=S5T`q@ydk{z!xjcJcwtFj?>7Z`Vz)b%7G$gF&G}lOgEYbI7p`$`R{6C$Wg-OuRXQ`!!NR4p##u8olw<mwH87$G92=!d_K7jEE47K+fY+_SnUYg0!J`O*g4AUCH3TqWi1x<eAAsr<Q@BB#Y%Vi8Uu&#Rm&ui+GPr+o0Kyl|w}^jPeQ~@@VEo2uT_;0%CQkdonxO$oe~#hRxPcOW&-kXZV;nTdU&J^iL*H`bJ(Ah_tkk?PQ2Vy{-)t5}LdGJ{>DD-5j|b$fv{2h*XbG7cVz2Q^*VFy=IRMgu~s1Tu`4YUA69G;k!wmHch^FN^)CAy1ZvfymaY!2UV^hBmzDz(Y7<82a3orYTXUDEaN^m$%snmY(Nl9rZ)>YNS@hYs8Jxs?VA_yu{~Qow>RUwc2(>{VF~$%^Po)8Z4LCSYM|1RJ!%ydUHFiMYY0M#Q?gqQwWugpvBzkk(u6i`^7H;f5Y~G{8AA2mSuCQNy(!Q#k0vld3~x&Zi;;He8e~ff^p;fWjB(K<kW9(s6=F+*!wGtMBvx<7(Ct6F*{)NF#dE2Lzqb3+&IV_4NySJ?N{I27Q7K$9&>eEeA4n`*Ea)F{?+qUNA!?J_Bt>VYk&8;-x5nn!{~!Set>VG=g5(cD8{Ec1u~uUSGiBSRTlWS?G^$Sdmv>7mA?l-SD*>q<wSqo@ynxBVMyq532ogL~H+hFF4@3!_^co27DCwn>X*wsFZD;X~^;mkC&6$UsBn+cli0ZPjjBw1!!R<nz8AuH4G&2~SP}wc4f<28Zam}|k5VNHy6BO+7hUWgsU53*QuGwTm2?#*2r{k|zYM3H01)$uv3#cPuSyU`|xg%#}YnVl{pl*$HI8OFGJOH|-Nmm)D9m0E>txAlmCOK`fH7W7qy9UG*KoYj*GVH755xNLqmEKsi2LD`>!heA*sZe2HM&Y>)TZPpS(jHY~nzqaRqMjTt7h>v{=rq@1d76+C)MF|19(R0DaA1Or`40cgNYPg7HIn5a*%L@aL9YBG@Ekqb6HY&&aCVfh9fARYxhdZ@Cj_bhRraHO$mxSlONp4?U5wBiW#Lgb^j5fajjgPowi)euhyjV-2Bl)<^TPTUUr^kDR&1D>_QF)^L6a2PnE#xnuq5Ak5X|9UbaKUCuey!NKMG!_rJXA=(tdCYhQ+OrA=C~Vz5D;#U8|8QbVxKc+9r6&Vcw~<Y7Ij3L9rYv@mZ*Ek76g!)0s?G1IhN-BXfIGLQDp4?awPw-6_u|s9t4{pTQ)gp}-YPq8VSJWLY2A08-&7dBb|mSKUh-o`N78;iTwiRDrTY)t&;iF$xwsrov%?UXME%IA{n!RAmRsT^$?@&>DxxJfiW%LSac{(a}2Jrh%h2WL;kK<Llp?`O>bj38dRsp=82_u|UFWrQEOs5ZUA+2|@q)&;;$yPOftwi9NDHb<AQYea$ZL2}N4KY(XkXT183E)n6`5=iT&a!z`FbT{@)Vo)J{$3g1go0ywtvrs4H{NX6}{Ff2s8hw0h=@?k;_lzE!68Luz(Pnh4(ZBGn2;C9XB(UJzSLIvZ%Yae$_u)g>fvX$?}00bm>;T0Fb)2A~IfLd{wZ3Y4gcvCV%AvMKPq=(+7+BF2h<zKPK5+2%EsDjVLgTuCgcxi!dC}@)wPS4Ttbib6FBm)%7p3bi?YV-K4J6nT>k6bvDM?X<q50jrlAPHT7QV&ij<;Q#i05N@sYckrK2_p+=&khK3iiEe@?ABVOWQNR~4tMzjzAIn!H9_cEW4u(AvrGPyfH4_Tw9n4(T8Abe(;_hXVyY!M9mbI`$qRzpD#S|(;TQ-V|Jbaz>oP6Fdqw>d(3BLPk%(Co(TFVz*KP>LC7~*0RMS>$pCl0@^)ga>u+tkDhypIis7%U4z<%<U1<JLYXg^&iu0k_T2oP;irD5zs?n}F;fxMVV)X+RKjPtBtAXNdmZ_~kj-tkz$PtBlZB#6bFA$XRwd8}-etFrLdoCF^8mO%-qGIC1xpbUM?*wA?=0v5fxkM#140p0~**(HLarQ~%*gSea_;SB*4{M+pinNgL&7*+^1_|=#YA?RTOb(YgW?1v8wxh_V3G9A5P^m~QUur9rf30Z#?*az}|-p6?dPx`ebAuR(6A*<`;t@Mlq8xyF<HTM>rdg(nR#P4RddT6rVLT(ou*<=?aZY8eM$bi7cJg%N9_;xI2cLs|TRwOqGK{ign6qMAh5Fdh;Qc9S7KE92|9>rO4l_<M#-5G%x7ksMW+WWJIAJ>)l3CCyNB&mzql#8nYi_i=x9iG3r1(V4XaGdz$WxWJUf&|HJSHZY~ObXy-0%%~eI8gXKW-ypU;J}b`-2S3ers60j`l3;`TQpjiI9-mBNp`F#1}Gs!kENRNvjkB{0Uu}UrPkYMX#`(`ADG%Ml@&_%bd6^C?N9YYaTZVN2t%k{<1#6cFv%6muSdXFZ95EfVS(CUcRn^e1v~!y6x^Fn9Ile^tVc}>gXm^%;@!ZRVVQ2XJ~$ITma$~}j|770I9oPaa~~w49Z2?_f%ZlzF@=HEyM5+54aASV8V-1(Em(eUF#{%@M1KF8({51;AeuHi7)Sv(;wgN%CiC34ei2Obh*~Q=vjq!k<|J-7u$HBg=6+!0^4w+hdSstLiZ?oH8g4lo_vw@)LDoYkC4vrp^tKctBGR@*$z{8%#$j(uDt?-8ORPQKcEVDHHc+?jwzwR}nW-icUV4e=tuHF9I@gRUcR6gZpic?IKFIeAuJqP*3D;`AlWWMueCmQ28WE%H|6HRZwb_h(|9scw4GD52Dmp7p0E$s-P2pkv0ZVK8F3uYf4HKg8l1YyJ#Z=X05WB*tv5uoEtZo=@p9v!vTS;x!EbTy*9;+49+tfnT%7mJXp1S>LxvGtcHH018((_McoB3SHSceV=DPx<{|MnL5zYTy}B2UfK730_<`+5;&v*IpqQx#W(@ix&nokkKsSBNS&;wq4{eiN_s_rz-`NPAd}Eo+-IF;CgUb9yq<I#+hleQLwdV$+ju)J|;=95J4+c+w3{WiflwIMK_fWoPu|-Y${Bx2l>4u;L+2cBqzQaoY*4)ctni%`>LrhP~jf>|9GUQ)kpw&*T~%OM<&lj(6!8Gj;dU2hLN4_9k0&b_G&9vTRB_Lr=$3vOf@dZ@9stNDWO+B0iAJ1qI}%-z65|oUyRcX_)}Q;Hr~4XZJl`Yb2XR4kr1K6gaEDsYvmar<NHDb{M~?_9*=M!ldXJDps(3DHgtmVeTi{(`>=)RF*a=mY~iuHf#vsbqPtJ4qs9!Ohs!8mMv)YoRj3I((+-ZI)p_zta`R*<H{b9snpnRP}7Qi&u~$TF*5aEDe4<`s}#a8SK8#RI#naGL{qLJ?<_>-c;#TSBFZ{e4KLy5hnE#fc%eFYjp2+KHG@2wu19T~3X^<X@bDmZNL5zAmX1!(xpGq|@oSBf2au2s!=C4<IJBL7oM29Y*ygD+q$0g)1JV6nwx3@FMZ*zVoX9L6oj1#lalu`1FVn4a7?z6z-?%Om<BHV9;#zrUHXw10?=QqPGQ*XED^(3#<72?p_lO`BSr(R<tyd0mnG$haGa#IX<?p!rS3k(}C<f|oPvw3dmnnh5zU;0YkMv7sEjTV^COE}abE;cY+~MGaBBcl<nJxfR(LkAa*eqE)`z?iOjDNt}W<d@JOH!mDh=dt&%h7RfCYHcn0R;asCuM^vg*x<-5~TN0Pxu3-6G(&<V;OGOKTzc@dgxfOxV85VR@kYlc6e%0g5nxqV2T0`VWarr3i~dqc>6RHcB$3-jCmJxyC~ko)Fas#1hqT_WZB<YEyUz!dmkJs-!m2t?{$EL{k)6|B$22&5~LJUzYY2J5-+6Zr=N2STY?>5nQHvBe*lHRfM@?y4?68}jKB*J^e*nFu;V@s8`1gIK*C9wSV2CpoA!@Ibd|HV+8MUTf5R3*@)O$L1u}AL`PxtD=yT%kA>(g}w>@!r7$p#oW?`uNkFMXDC|!K*k!eHmTg3E{GjKKY(7scfQPSpjhIp!}Ox5)9k8VB^#@&uu#{jYgO->!KWQyFqdMI#-Hh1x&S!e2z;(XS5E=?wn3leZh=o?qm$;pTF)wJ2H)D1wM?(m@m++dE{$*YlpYZcp!qiMlac&Q1E3TB_6I}$jB8PjB^+%oL3ee;F5^r{+s5=j5WA@h+8qwtGq!|`w=#yKeZ+(G%eiNwh(DukO?*>P2ruNdHX*saMg5QgVGydi#oN2iD4yDsvFSPnn#EH)mAjA8_4=^=12UpN5>guV(F_Toy`<4;>|h`TYkD2Zf5jAi8$bSOA6Ni@<!7NaX@E`ymMX0}bRxJAtzA^z9t!Wjyc?7&G{`7jq7$3?zTc=u)m9`Nqu5L1vO?G$AL@NWGFtbqy6n=eATt4<Tn9TmgMGPmF39@hYY!;EVu*3biSE`KVTy}q8>KHyrX=E`DGN8b@;f%)m#s28VNZVv-(H%4VzWI6H7g9`VE7Kf@vx15qdgqNWq(IH}T0fFBp=~0*=eT@1-Eo#Xl)rkB-l0STOudk5{1gR3Lzi-F65JUWISug|-{9VFX)2jGkcZjhS7sYpnC2JK3iSlCTNS?Iz<bgaw!00#n1si_34hlUl>YwP6U6WT^KmA?Qy2f~d#*up_*vPMo_MQ+N{=R<>UebfFQXu+iRK}c%?ShxniLa4y{q~VL%%I`4&56S(mJ$MPVTlN>j;GJ&e=PB;X%mGNPl4kuu9&6O)ZNRUBb4N7*9=4B!<37GvjY@EKy<7H7w`A0DZBlaVZvM(uN>7|$lfrpCiGt?XNyUAjsBT)cH^Tsk?`_uqJ8eL@{M?XhTK;perhqYkcmCw=(T)#X#lspXimac-c408Fr`35opj8#aFJjvZ}oBcd%e^l-RBf%SFBK8^o)3+I0a69tmIz^z{oT1bnMu$c?VtBilo87qGt|2Znj8lci22IfSkFS?<2wB-UExHe&;GjA#p|*i%SNuSLzBXU8rKb#QV_Z%pR9Vgs`g609#s?{(v&)WNK;X2O&oAeuGMHYkhddE)U$Wn}vt@5Ro?;{`n%01sg!TYzv)59q2&?*E_V2D4v$?ok~a>Wg0`mTBiD!`61hm?vpg!+Y3nA<P)djz6`dxEdlb3_hZJv6_&+7&z%->PkWWmd(VmE{Wf#>$9Q+s7Kdwk7tMt4(tI6aWEX6_g@jt@C>%6)=ND(k?`A0s+e(USFR)MKY*kyA>k9T7#hN&CMrt59@x}Z^&-fjk)dtuC5Z)86LvC)Fo))&OYXXk}K=3cGIuwFO4-dE43z-pX_UzRQx#%}3jf7`2@HI=<qo9qOv1VzQa=jHn@03BKOG6&K0cVXC#rM>^LKE!rREzlQAz1%GJq^pXg)ahwhJ<bo55M<U6<1S4EjNPUaLLvmvFepG_p;EqNwn@D<y;*|(a_R@L1W+pcDSBfLsaPDDB|)Uz&z|Rpu+-bxuCK%L6WS_p#yqi-X@(e<J0QEc|bGpn1XJcz_3T!+1u`0@kx+*Z>mrC5qK>AQpYA`yXizFMHmApL^lSy&^9L58*_+HYyK$o2hJA!l~D~fC1E%p3AX`a7}eiK-P-@dc!B&4%`46Eo@4ajwi1P*g-beyO!v7TXumtUi4i4i)tF;(+5{g6_AZJ6lo`CHz1xU1wPfyPL+)K}o3+xobD3l`{nC?HG0sc0g&0_;pWhsH?;fH<n>6a`R}yU=38}^&;#2VywUVB_TyBJ)IAAU&aH~hO$MIut<*QSxmpKV3cm^D?J11$gK5&plzC48qf@8g;iZJ;#mW}ww91CF21R$A+kKpzb3D<ed0c5DXEs6YICI5OU5KN-<RWgavFOw)%#Q+YiwFcvw$%v*pl@Y7A#xaSQPwC%~Vgm1h`H2m<>G1J$n*Nsi+>ngmoJsU+gzh=b)3=cnzOmDm4>NUE2{xx06WQ`$&VGPP^nAXE$a?j_WW-o#zBJk57-re&t4D`#lV`9tKA?bw6Dws#(X-3NF{I4cZ4M(iM_@2~39A-YJFsC})n6jo*lxHzRIJrk<250pSiU4$Jz`yuJ9`hl&iS*9@0Mt=v6zo<j^o<s2zzHn%$0#KO}m^D0Z}0sI-1PDT7rC|XP=m}jIcIxJSHRYe6$RDR>AuF!tro>Od?J&ZB{8&EnO_W>3-@aoXV4>@g32cJo}J4q-|8}#may@R|C2-lh7bE)ey?MZD8L}NHk4DQ6Ku|O*_v4Gx0U`x1I0VGp)7?C}E}s8vx8*^?KUct>Z`>ITdt}6Sz%@9=SDpK;ti8P>(__H1prK4uylt$(!B}zy=;Yv2A2zcCWg;yOZqT$K<rTpjg3eWSPTfjde}8evcOXxiCN2D}|l}n~_DJr31m^X2j!I)PzCCPq8AWQ7vB)5^D80DwrU!M54-eQ))>5$)4M*tllfapq*1J$X|mu73n6Wosb+6WE*an7pal4y=+1{OA&^vEnLGtMmLH%zj3AXx_+*7z%N2=#HNhGQ5%ihAe*vMz8%h)1pG}?B(W(T-QaMaB?5$5?^{lpbwxSv8{%(FDo@wiYgAUvWX+`RX0Z<tlP!=kQ^M(>^+%c@62ygYrPCH}CAjcv`-!N@J(~`9&zddFD#)&ykkDP3)MZ&uP(NTr?no{qt>TP3l_5-c8;)46hF4Cs@p)&Zd__U#P1GWsT;BLqHsCZExH*W$8cz*E>jIGHn$}b3%D&euu`2qMi?5U6{e32sV!9`dC4HZZKvf1t%@KsykqVHy5!tjfFsGF7)hZm#`IKvrI#$Jr9CKrU|JOI2xW;yky`mm)t*Kr}iNrpGPPl-UTM!PeBDSHpSVh?U3#>OVgsWsHan_$lgO&$hKczJx=ERu;ZXofbc4d}hIJ4z4G@7wX0C2f>__+H~M`(Q_Fcz{b;l>c?PI1}4<c%9axnn$d+^#Qo?}za)kzeK9Ma(;jz`;`_NZzgm<yn?19Y%!;uzc}pAC{=jE~Yv;BogTdPNo^S806p$)^enLTnwlXc9;VSv#4Heji9QZJP%k+p=hW#WJ?pd^Lld{ebq2LbVGFB@rE!&&ZHw;3{YH$?(P<pt(h@IAlZNU$1A$RAOt#Obf17ABYI>%J2Pc**%2<rNQpClb%}s*eU&JbRv8ECGB(L8!Ic${h)uW2jRl_fq?2Ol{@J_+L}^xOE-(_{wbH+jb|fb5W&9&r%I(?85wiIJh55=%*6C)+Kpo$T)qys};DM+zu<KDeM&$gD{cMO(<_o*mJHrmMvg*Y~6i^}}W~oUHIQ(Vlh|c6CA(LbI6iOM4O0RT4<lr>P@ND~k4;eUf9b9B!9c!iKZkcHET6SkdWr_s5&6Z`OL}uAE(-AfGPD&YI1d$F=Rte~A-0*8^y^{Vn4S&(nNUPIcC-~w)K!-9cnN&&#4!@TS2^_QxG^f;$;OLrq>+dB95g$YY%Z#%a_wp-K6@_X^4!~gJ;m@yP40OX)6kadZnHkqeA`M181c;qqtYNZt;+@OKyv~DG=a!fZ=9$*{Vs^sEnyPgATlfOsMmQfj?i;5@{`~joRhw_aKx3jzfIZ26lHum*%hy3ApBF+2R{3&wk+H{xPRoA{GO8g6V_$5{hyOu`63x0|zU`*QKVNX6(k7=D>K#f`R5PQ`CdIeCGoU~`Vi40%M<y#_{R1Y|^?Sus;;ip@a-!}9U8vNz>!Z;O=e#f+LEXu+29#salmZa;Xc9VHYdV<$i`-D=pmg3%D(sF~UI<Ir`Ic$37I5<F?Zu#u4B}KLWWsitR4%P0ykXBwYY6EDd=`-eCcwvmh!Bl?@2N}cbC-1K8Lp2d1)NA&G|V*mjos3HCe^?y;+ZwnCL`8?BD_|8hn(Y;wW@WM((#wCZ~ZtnK1S8pG1NbJt8f-Mu<cgmyRMNWO<?c#&KVXupC24!5buRt%aOVi4iE<bYxW=z%`I;n9H_K&)9HoF6+_-5+oc`n+fdz+)L+@$$c;53msYi+m~6i00=<a3I#UINwfdax=5FiIL(+9NG{W1Ho>69`MgNcO7J?Gs`6*mJrtD)z3U!^HzC&~N<^z*mP_n~G7k{%PMML3I2AUlm!uQYAv1IxnoRqNkCaQ!Yo#x{9qAlcq@10d`qg8Od40S76U1V(r2?f6>arL$zhnE{ns}ggs+wsphW>RHxTr@~~Ssqk63)mfIlt!WnHY$|CL|~Mp3xs)gY<}c$bt+gC$^Xd$OQ6VN2m9g-=Lrr6peBSY*rFVP2V*Z;Sp&hzMb(H7pK1Mh)vUnhy8x$<d4PR<5(lAzL?Xhk<vdU1*z86%`HRgmjf|{80sWYm4DlM8`wGqsdZTrksl548gj0D#Ve6`!$;FS2psfWZ7Tth)`A8K)fo~j!j@_V`u>*^E7q?3aK7cGD=FK^<o>9o)+$bFh<~pxA4H6OBe&oZ*4SAk1q6Z-V*rxIV1oT-mvSRRBZ_;;${+soaW&$6OaC4Et<Pg1|xkXVbq$qBVPlnz>=^p%eS)CW9u|$AM_t*!h@ystH3@+q%HecqJvZe6#YYm0ciicK<vP(?*XVoy%FQnFXH$@R`)~&ykM=-gKz~sw*w?4Y3N8=?S<io(`gE-D>7<l;Kz%4OmCcLv^OnsiAGUPH|->kpVE?fnWOjnYm+qeFzw{LR;{8^c$Z+Ba`oYj!6VpiS=oKQ%YXFAp)WK$4@-&y-tz(VPMUdRMW_)GPB0>lhwAgbSL?j$%mes3e~h(31?c`XTHj*f6q*fMvGXfYqUc$KRX6+hER695_JtUX;cf=crGbT8vHIBR?d4ut==?Mqp*ILU~yQTiwR`!c7trM_8$(G;|nS7(K_Ub1G>)`4PSehae@qxQ!gCr7>EidLMa+SZWL{}@mR@)pg+IOHQh=mJUxJ0+)Dvz|6&)HONfG6|09%P;L<q{|W7n&iF1W?10PPk}VA;AzH>LcQ+Wn#qQ4JVr8OpI*1C;iEj(e$9_1I&Pg(f=cA}Jh9F&+9UMF#`5}|8X1Qvm`zQWMTZ6QDS`3~rHm|y*)%1kccvvpU~Iw-iZYUa_<;`Lv7zA&cQmUQF!sKcV_wmy$a1HKa$)~opwNdnWK{*RVYf?_)@}*f*4|6VwqE-U!zMve=+q%Q#c;eKOe#9xgM8=L)I0rCg&0PeAHAHMyjOxo8h{i^1Shn`YphAO|JJ6q&n$WHA^DvoE!f+>rS+w;>XJl{+A@>DFox`eHb`I!Ow9{57?fzQEAGD(w(3QJnduXnxzid(hbgXxmOeMBUeY-fjt>`M^v<sfAhYz8zMa79`?$2}LKJ#=Fp{L#p-Vpnqwd3ilUPmhqXnPaq;CWq@l=N-Yh9aZjw{0RSd(~Nu)FqD)2kfECNVtCBQc}3qbIm_Vz@lz`=&OOqRBFML6q#k0f-1>Yp7%M8S5*{CiSx1NF`edwk0^HmtboX11^rlo|n>xI(Fxg>c%2KsF>yCRa^7Lnc#eJIJN_8m$NwuJ$e?5>kDTA&p>H}i)mY0O3>Z~X^Ck4l>D;N&&g5Pm`>&`s3X>EP4pyZYwjK;_6<A%*>Oj8tECT$722uO%JwCdg>zU9$z~%&A2}9#&X6FJgHig48Uy4lYuH!sl`FHZxrk*ptx99;ys2B9wOu?14(d|bOUs(!sv<Smdx|I=A~0kTxq8@u>v!r!wHd6dVegf0jc?O{ryz(1NPv$$SZJsxDry+DXKm8;w2a*9g&NJ&M>q4z-`ZaUuF1=*w-&~apDw$mCDVw5=#IrKK-9<fqCkuvl$b#v;^dJl>^%(#v6DM0Wxt{k5q!TvHj|8+h@+uYv{5YK&STQZ#`^J~nw-KWbG$-<3G8++j?<-TJ<oimZZ>+drG=!1AbIZF8D0cZQh&9-E##Ws<}X4x)iL3Xv|;Ga=3O=I$*(#BY63rb02Y>o(t5m&*kUzhS_r1Hu5uz$g5?QS2xkx)RP@*>dvFxW-qZ61l&H5Ds5)Mr(55;2CJjp<9+tBSmO|jG1p{=-WDoV%e_=2wDaur2%Xzz;%9SyKa_Y~2$6?aiBE?Jbw!Wa@4D$S)tnS7ZGHs{BeD0M!Ct1gta!ob0f<a9J%Q8~?EClc#xhTzD0DL8f^m;mSTmyQ=v{!n-?!PMCJ=x%jQs8;B0rd`>*QK;6YD``1+lu-&8^KBnA152DNzi7@AzdMNkxKA)9fw+)@BanwBig!7mK-uKeLxW9$4;_ZG9DpMLEsyK&XGt0LE))XEH)5s6aWls$>wyb-6K%023<;}7UP8e{s0IxZa}ufY;~v^<Br0z0Whe<2S~%XkGA<))ziP$Y{+2&83l}KFf+6uSUzg6@T%K70(@+)(o3)xBf~~&gBZ-L>907PieXOPun?yKJwOF}Dp^eyTBmtlYt<H+^uri$PwqK(atk2_Ib;*Gg`ZhSlQ>nTdU$B{6gzd$<0OSc<IAib!*fYIB5OS|Tg}QLu2@#G-aY|S2NPmA4PkQ|-3s>lHb6sk5h3KzW*={?oj5OCJ{Lg0PFK-cR~+h9(9t33n`08g3Qih#hR&Av$Ly8Rtm)z=rj8eD4yHP7@=Fl6>lriT>0m(z@$kf<7rF}RMh;_}!$J1-q(ftB{9}m-(UG!eV~=AvFnR11FhE;(KvvuPR(d1Y;UQp8w<E}*)fe-<au_O57<Pi8pW=H}08!TBt%N91z0}wPX^HU#9r7(cx&461;<inbz-Z+sZKqwMkCoy9!>Iw5`zcG8y)AqJHK49kV8$Pt=I#m%&$$5Vz5Aa<kv*E(@@n<~FvFwFjI-@$2(!S92yMI1Z0LeBZN)+8?GlQqZiX)_XpWh`LQl~khB{cfq^6R<B%SPktpfpBBjD%SJ`B&cG6D~+N^*jR;)g5Q3w->f&35{h9LtzuO*S+B{QeKCQD3vY+Njqe;eFohB#%0I4~DIWhjUO!EEng4Ob(R6(~vFR3ufdb`NvSPFd3P8gpSxt`Ak;gx3Y`i*Dw(V%4zIMq^<SgvRVU&A9B`GBjqv<X)rZ{bO_%>lC)l|TTB%SbhcZNCZO8~4Fs&C&NoQlE@Y8E)<z8x<lh9BYM!bCLdr4MWV@(^L0*tZ*IRq>%Wpb}-}USRxaArs12_}|Oo2&6F0y1=%G301p-3EqSO}$U^dLDW4L*}raq4=GSh|Rs?f=vZFGJQd?P7`|Q(4Q<cL)GF9*m^V)P!D=l{%VY7$h|C?MR7BOXo;8g&n#TLx_yIvkD+tQiR}MP{MzQf|jm^D~r_T@`zs7knk5AD|&?lP}Fq-WMphz$P!<?P{=1Qt(t)_x!K#|e^~kL`N{ZtC@ue4dD3CHH>h=QD%w51+f-q(jd~QTPJSd#)RLq#tLguB>?t4x@)3_XK#LJF{HZmkRV7~`ntr7Y1$L1Mn)29KlCV+1emD?lHdcPQY>V%HZ9>;dF@C@H7ViKr%jv<iy1<~-@mOuXHw4w>cfW)!IK$DE0<AiqH;QC9z1^PgT0;YwLVmj2UfELT>4?0S*o_LXz(gTS7%D3ZsFvyVE&kOTv<t=45Q7%4Qfa-{<R*vn%~kY;1z!3~1F&R^4{PTsZKhTqj<ZW!2UhkQaE)O8V6@PU2yT+gZUe=}jKyH_xHVW&r{4+vi~?&cGS2QfU)^FgyYPl5j>}Mz<DTodjI$6?M{&~B#kchWWWbD)$nahe!QBVPepN8Mllb2>@y<D&`>IQW7&$GDS3o74*X6@Bm~AB{a!_(iuodesB4EhKrl%tI^(@wsjDmv?suu+&`Ls;9B!yX6?HO1F76}yASjS;G#cO59YF}=G)#sOz7L-E0ShV%<H0F}m?f^RWHxa3DbA~@?%w5L1<Xk{T>$S*aZFsKGno<<8us0%F97)0L++}fuox!?|pEZQqbDN-ronXQ6z%eI(G>$T4d)TX<dZ|>*rII)UjHQ9>D%R0y1=RC6FbKm0(u?%bca~RWM|asKI9+C1W_PDZz+9dz@j=Fl`DC_47|4%HwArhtJIt+{=04-=SJ-S7j{Qd1Wl%hm19bl!y0;I;nS;t6M&elp0&|DC1J5cy4f$IkLtQ(utH|?C2{cfBMZPEYJ=I#p8B1}vMtUiWGFAyS$YPKH=pHfTb5I&WJ54A2O^rq>yC7CnF@sj1L-+`_^p9rFVx4KA=R@gum-#}oi4Getnei2{+pY@WAo%KJC>a_rS4}FRb6oy}=Ojo38_6-G&BcuN{BZ<4j}Q-#{a`s61{149F_av55=f~9R0_$M-OR+NYRc^2YlBYQp0{~2HC8b}01>QF`vd|sVN8vZ-y}<mJr})>5M_G9-$Nx>>+XNEhnoqUy{VY4j={KSJzv)+#>&OgIVmUJCdElE&<ST~3_uh6d%tH2a0C(HD=)xt<HGo0qy>$4v?AU78OIWx4C=bH3Y>9?_s*z5)OOuYJc=^_F6@nru+ES`NNF4dwv`mJZ~tvg*=JSl26or+s(W`BK3}Y5I7r5Q?MsxW#zK9VsIzXBLSW<-nP~pK$3zG;w8+s$I_r8@?$_|vPhX#&g?!0Qes5~^GBACp#DrJRRP2l8hzhF~rVO(c#@S;pWb>}b$oo`pH<M8vg}H6ymlRfN+TB4>N)#=<o8G^9L_p{HhUC0ilqmTTL;0H!QWS5YJ;XYTtj8ZmTHL|?jO8stCyq#4Rc}^J+nEDqQ&A`KSp@G77+b;uUXYT9X$fF13=}Yo$IHp7Ac69<BLY#tsX9`y%=G*uq*62%1c$k}c&10Ub}6B&)i#!T=6><PvndnDIH?0+)cMWFsL-5mlGxqaGKXB5@^e)rrK<p$>pj)NQGJ+h6+9?69jj@YHi$<S^Fw$4tkUWu_9eZxvZkPIn!5`<F%7!#Ef8#KG7_381cCGgqdh-xx7W&N9irlCM5ZV;Z9^QoUe}nR7uLB7<%1;RkY+fP$nLq7S$=r-c5Y=-sYk{ctvt{n8%v8JcPlxiQ;Vj%m6%Tx7B1Q*n(WM0OHmJKPTwMeFk{z9%t>&KHiSz?@<(8!3JL?69YExZ$5JxUA|2*k)<TDit1u|fJc22YRL@bij#QC#=rDKn0`=W!!i5VfQratQbseU5KaR-)9nh@`)L|(lVANorDr(V`=o&~(DpVJ#AopdDXcvUunw<&wL^oVoWT}tL^SoMjQnZM<YHh_ybLb-+Lrf!y8q@6dqN)r=@Ew!vl+g7-y?v_rT4E3FogJg8QX@Dary$ZQ=I0VP9QVQn`?`m44qI{S_++O{oGT@2#$rbm%0lWF(K7vHnsjq5{L5yu$Q-!n8K&+LAKI~ZXzja6N#x{j9o^}rT^xlGeKI~1`h^j&`esW^d0n$J<&v3IK8A4ysC0#Lm){U!bR>!v_7qm|Dh+hrzWXqj)rPr@8}s)FD44iWUy@#uin->n0`!mRZ_4jB|5<%T;CLwmih}Gr+l6mugKbOQw$2#MA3wy#K{KDY2UI~CnbZ2^Rlu?T=6U8BTijHGK1s0iT<QgA)iWfcB$^=-J3-^TW{g$m_}*}AjMR>`G`Ceo)siM1wL4Al@xED+z0`SdgOGJe0QW7*5t^_WwC_I3F3onMxzekq<mcn!?fNSttaq++nCJw6X#>x}fLOmn;<EaV+o%G1Nh2X~XvgmGCkFX5X68eewd1pYiu=Ce5#%!1i6HFFiKr2(v;&(&eU85+t^*9ifTFjZ>6X)_5I|MGkn@n_gYF>b#Up~YW?Yw;x?%W@V^xhUjU6pteb3tUXjN^ce%-a0>-K;3RfDf%r<v%hn6dC63v?-g^GGMPqIp23WFTWSB7(PwhK|Ed@@Qz6Mvj=Gg!=2G$?gEq_Z?DyoKRP!s1KH5+>m6sv)&fBg*3;Y563Hvn-OteTBgKeb88FeFW9d^;)#_+rcqC16hGkK1ztO-0;#c-{tn9JuJ_2I`~|KuZ+kdOi4`R9{S3hwj5FvArv8mIr<@6l4Vz?!c?yj|g`jw9c&dlXS}bOcW$sV1441)sBoQ<*BVN&5fimkoDzYocU7l8gzJuLkE9Nro2_afos8U2(f=og#MizLZwmXonk$mT>M1*Qw6+Y8*R~L+DEq%N+w2-!uF7`ah|3tSGIXy>>!lC_@V+v288-XCm)yJXDZlJ{gzrnIi2j%@3i3mVBM+&}vIGKs6nww$V(u9lXA@{Ob%Y{1Bm}<!$Z;P9_irwdetb!tv9gN*ga`x;i)-}LRUoO<Y>t{_IZl81?9Fb~I%n(!_>v?<xTXob&fLLj|Z2Q1}njR;_jK2HeJw<PIs{1PdThJvWg)P={)FPR$Cyu^;8hSUPR|B$Rp-1#ZVU&L<RscMRH#N7D+>G3|mSLyqH6rxv-N^k{Nmj2^g^GC9YG^-$5<&@MmZ@nvOoVmzO-2qa%u8$~B71b8^}JnA$zf>>L?qWji6N8|2L)IECe}b){j%KM+0aU^ox9fx!*S`G%e|yaMX_bn!QLR7?M-#tNfFg2$@S`0t<i;fmP;ky*=VQjHnP&kZBDreWwx8v?biejD8@0m63KwK1W6b;pA4~HtpQ4-(>RzejZHzXqFaR2f%rV>%f&rq4VGmoFC{=>J3iEh<fTgsMl=cu7aQcJ@O6NMrnS;#=UH7<Qp`TG5(67+XZa&>IwU-(*am2c=&?ad!mhE_8(0zfkDMnZIRJIMOiCaN4&X6n<B_@wc%YCA;l)GAj5B7}#HdCnb>Q?WVWQqmj40#99k_|a$|I{?c}!GG-x5$7VV>l2w9Em15@|OA;8m)D-#;j%Vp|jot}gp_BaJ~8nR(NRi{GlzpADh@OBVVFBY`PAtp#rXMW4uVY-DbzdUdsf99;&SZ01BqaF;B6#|p5rzGH+te1iXrmG^kA6H15SxjC56NPOY!{eAoZf;dwd6B)j&D<TC{LU@ulzp_Dag&)!MqHT=25K)BfEjEds?xUGz!9#_(21H7}({L75xjHB@kTe1rqB0FZrK9+Z7$brbi)KN^Lj0IPxG{eE9&e!bfdmTbOE6WGI2bjPruI)y^Io>tqIqC<shP3l(8Xs(YfGhpFi3+moJo;xkCJh|!VSajK0V)C)njvSPMsqML_`R5zw?taJrfCc#7)QLb6L}%xX@~R)4Y(M?Y!45vjaEJ*4U=+Kq7LZ{j37!_`TD9g5p>0r#rHE;3!^0i=P?(1H0)aF6M!xnTE}Y8IB)CxU>Pxg8`~ZKn^(ok*Wh6v{fu+e^qRJuqQC*UVzwctO5#cMNs}@#a^jrqya6g>X6(@DP>A2Qu6r~{Z^r>3JMh=)Bx20*#IRh^h4^hx6%+&zW!xUR9<SRq>?q0YGzCKr_mvWk}42YptGivq0#Xvuq}bu7!-ku0|BtVssvyHwCn+f=CL?DmD2!Vwr<m-bk=IA;cE=T`Y{Z{o>Gntne<FZNJt2zwp2+yfxscF%F{9avy^eEv%`PRmaCz(a4IN_%hqhF@nJGjS}wAzwaTj|4^F)2NqMg8BR=RUY4P1@lndvpq^*{m%qug`WS73E#N1;btYZ_yE?C7bLZs%}5$Mg%WtVqMe@0?7S%$i{OkIsQWeV_V=}XVB)PDLnnKUNoA6<GXpYHRs!`QJ;ZTk5UMNxi|r{~D0QY@J?@+2!4h=?b(T2%y`(}v~V?w&T(+1QW>^l=%ZM_+AQbW+EH(Eob%?(St~6nqq%D=lYOV766zWIt_WJCT%;HUhCngAoY3pzv?IkPB!e(@ZH1mN#W9C_dz-a5bx+%|E@DR~5AR8c-oSNDUw;lo%=#;&+A_RV5@mUf>lQdV+vE!bFHDBb`ucV%!NILa>ytS;DmyWD3|UFHrvtG!tVyu@^ji&&L5<9h9$~)`2y$TyJ!Dai+o%YjfJhq$?pI7j}`1B3L7;E3@u8c_$|pO9Yg<aW+C94ysmb-B!x1t+m$Pi$?$K2>Ur07DwL&WgT4y5=PnYC~W5tISD&P5j0DrY6mzria2is14BdO((yi=RyE550TGe>YmBQ;N5<wM|F$N=+3@A2Mp|k$`J#*iv8BtW`%69ja_N*j*_p)Ys*CC}A)Ni<tR(L)4WIOPkukAcm|Wz~r)_+^p{<5o*N_WeK#>TeRjrUn8I~yI`4|8tATi)<*kmfrm<-#kWFE$(prm-9j8HnLPiNz8PEH*e2&``tz-0!!P1jI}w6t~*WQZ1QIudjs<O<qwVrOGjML1`n&vK^HY1?XTYA;kOvm6RltJ}JbV6tp2pY4=oah3N5_(E=nVXji(+(}8v$zCCxrNdh~(UywEt)^AWsva3eXO<mVI<ID~CbP$Ny6(TRVL!i%IGaa&_vnpR+xvIie>r`%Z6V&1H-GF^O=j6o7iP`g-6jn;oRnKkcM|8gvSMlp!dtZlCZ~b2pQDzn`W}%gtW=suO#%oA0HZ(v6c~~SCBk?#6p4~BOmlu)tJM?7?Ax8i>x?&a{msIaw3^!Ph>Fs<BG|~_G|E0VXW}O~jh9CUKEm@CuNuMa^Oq5y9C!KBnIu%Ddc?UK6KZni1eM9|1|OGB57gjEP#2&R`E0d=+z=>ha+6lF+pQg4^&5PA3fDO<1~M^G9*t;=Bol7cDCh*sw<C`UT_rP6ILp`X*FXjUe@JH8*7*!U*_?P8jN35{$3=5TVu@X~g|t9nY609a1Uxusf|`JgXs2#(c(y#a9}NytOyNvneLnx`!Jvb;19j}YTaki19#PR%EVovGg4?i@jSzG^BUy2NB_PS%cY1R3&hpoJAiQ~#Yt1F`ESafF5AQte5?5OXA%h}8+;jTa`wgi@a6=g9^wZ40^uc7PbyG_HH=~}&MOWaPc+Tr(6S)i+SDmmEIe|DX#?O*z^mKwa+O^?hsGqK>#E@oW%n-&-;A$f^lU_YxtRt;74)cibehy*FVe~T<Y@hPfst(|fPdqe_1hA*MG;Ix%69)?Fv;Wr^$S*O0k4+LDcK01)?vsm;*p)yojNUf!U^52M=}5|wUK0M#ub(0*3opsz?2c!t3=HJLs(aNhl!7E5G0Z!oj9_#;(MMT6FKhwU22`9-HvOHW%L*e)Eq&Q8XwosP`Y{`71Vk+!{J8yRU2h4~+Tx2N#}7JIT8JK2v!Jo5{1>`_?R_6?FPY5E(x?T?FLh%^+ji1`lh^vzkUb}GE+pKlI1!5a_SKO7^2{T}XciXFdf%Kh{jm#$`pMI{?LP6Vho+?|uPx~%t`^$<6B<6URa`csH2;myu&R*w9vZ(&nkl_9!xxy=Q>EkGM<tZ9l6_AuR5<0N@Qeu%s(OGb?aVKYf5lU%l{hq=?jz7|&nCP0OB{Xn(LP!g9A0QG05<baue7PhG<U&a?<mI(HyOtU$eFA<>#t%kE7x=WM|4X|))~WT7RvE#>7j~3{H~#8D8xxp4GvIA$i&zf+hd4DIJrFIbN1R>a)k!D+BGM4Ep8_3L0Z`Pk=z)gsF*5wJb+M>w#VSWl0}{s?Vy+w9mvkp-as|!=mT+W>;>j$UtFB0!9$yvXt1}G8p@-rB4JK)<#+O(KtV#N(`L`lLi3YLX*ud)sAz={HlmhODzQmTC00t6ACPVAk$x>%4E-!q?o)%UOGJep)*hQYbixTwYS)xP1wl4w`_-C<IEdB+3l4YKvv`+~0_P^%fK?@!Tp?Y4bl*jg9m9c;oQQdMuR28C>(a8QawTKfl?{zPlHeeLQwN5vpfEh;h2sbrrQ&bIx1R+GX?RfWHgepzMCjMvDZ{d-%eMTRDM!n%8Q48Qa45lNdmUZjj#sp}P3P$(EGyJMsk?|zLAcIDq2i{FV1SbOzpWLe6%c@uzzaB~h}JR@UWODc>eSMANnbG9a{#H`VFuLmTf9NQW$Z#;3IGV={~H9?g$Euc6ZD70_QzH!4O+_4Q=p-_qd6g--`fq6;jrdI)}bv6*#U}4vIA!NSFFHS5M3Lo+rAjRzh>=fin;D|LQ-UM_ebmNV&7^{@C>4{N&?&wnDdGO7B*5twVZE0*cY?<Nkvx$1o^)Ibw$<}SqO^p;L#^HwE7%IvEw~N_jNBev9k&xK(iGvdKzU)O7uL7yvdW@e&n)77BetjdR|HtIH1L_p70{y@9t3*7Z6D&F!XC*OwrQt;T0UsensW=FpJN9jIqO5l7#@=whGb-v*Pw33uHMTm7ah)gC=TqeKD!@icZO&J?=YHodPh3rv>l|(xqZe^)u@|kyFTofdSPYhFlKMG-s3ZW$>Mhl>leF6~MEXo*`k3XAr$wVFszw%eAV@3;>iI`bzszW6VzYnb0oWlSzQUMnan{0|iETQz@!_ktICL=X*JN_G2{dI`o?1INvzSA`u8JqMc!#mElGWwp`_L_5n2sXI_NhdAGA;kllnc_(zWEP8%RgsQKP3Q0*_~cJJrIDN$_S!;XH;B%}-n;5Wn7U>hDNaj6dgiP0f*HHnv1bj(Qp4|!wd*^;B_dGH*3SjK@j<_jP%`rhfr7L)-%hp;-`D{Xx)ZHc#dDsebQDo0>?)(ilz^LmnNC}ZZ_dX|ET5-pwt)-clfFrODdw&5l=86+@%xY$9w2u6OAY#d<@Ul_h;*0Ep?jzBQx1tWDHpPBnuoD5(Ny-Oc>7T&XFM16u;jP0O=vv0tQ`hAW_NE&E^iKw0B3{AJi|IP8ZH>s2*=*H_n7i!`T{w{*E>~n&vj$gzT|EevAG*jh%qG~ikiabw>Yja^B*vDUmm%3*H<|L{FR6&t#oW=)#Qh{`g^rH5cGJP^Rh9osCmd@~HOeipiP_e}#x33Ex-b4kw#0ZfjGr&jT<Hmz89R`1jZGy(LcIMBKjGV5-kNVx%`BomKBKYupM*q@z>S`6_38Lf+*9Dl1qp`Xv%mbe9t~B4g-xXGN07ep{)Mvo&Z3<6tu^OkP;7`f8!lHO7Z$6zR{ivZpWI*Z0t$uL{Tg>XXY7AFHFUmmbJE93<CeZ$Z#OI5fJ`B_zs=X38vsmg!_>iW6Le;4zrTP+`NIeRLmMzWj6(-u5^5{>28RW4U;^`ouNvyYD1Nq1Fqvj{^=EfOia#Y>twq9zT-8Z_!qk;1=_SrcmQ4DH8h+U!aRufcWhTj(9Mfo+`26>dXg)__65y}VHPRq%1C@mbL;#RKC>k5vTc~Avxi2wA==|(I`{zk$T?tmvv*=hzk6|Loe8`&9>h%%ntFEk&iXcQi2uF4Kxy){M;$PKroaC8c@)K!iUF+fRd8m6&9eL}l<(uI2-v9i;Zwg7{g$^`C`yWRCLLbHwvn~5VU9Hgr6V(*tQ`rBu}5)Wp5J5l~3AX8uB+*N}TB|bav_N;V0@R2nGw(#KNEd0h|RWZjvRx6ONzBXrfn4+9M1vpd&D53$jg(bDeR~v?kGO}Ge#GnGT3cUI`oJV^TOG1rtB3PrN_`*<>1M)kOZC%;UmA+PZvFq%dqU9=0pd(1P?Tf?qMB1|mV@EI~BjG4k26nIj36#NFnT0-l6y!a^NE_+ffhPt6IRXh|2}q&PHU8w$9?e31t5H6rFhkgUQX<_Ov~2Np&rWE7|5)O8Qs|B>ajc2`(fZcX{!U8*a&Fzcj0)p>U*Om!mTm_?*;RWGk9dDuc*vwVY|;kw!Y)}$1g%<Nv`mzW02YZ%O;*%bivEvYeqdl(z%ARS3WK>zgcNDsHuvuaVIy=w8t2~*#DD%IJ=F8~mGGN|{F6Y>iMXJy<kd5Lh-KZgVqHCQ0_P+}bv15|++0?SJv~Udnk}A<7MS0QaV{*Wkq{?7u(pN9;3R!mJf`4ZT0hu{XubjFJPIW9%MO2a3ycq%Q{ww3Y?$St-3l-_eQ?g$hUqmX3My%AX$>E$e_LX4<(2D_JaYb*)R6T}jJo@13$baJDcPvRrJ%Ac$)M{k-9|pu*JO6NxboG9oc%&VqfQ{VMyVbb@&hGj8FZ^KeVO_?;e@U;!gklWMH5?X>phR!UM>PSc(fjy?<LBn<tMXPemue3^(Du9+PX=jeZv5&nT_UA_KqFZWAT4-JO?y=yaeBnwi1#PuhcVjiA!-Fs|%Hfh+#-(aEqepdHZZvTfr1mY9`cTZUltJfX*O#a`f!)<G&Xu#asl9-iDN*)ivhR5nMiqq>@gUpm?zVX0sNib|2{WS6>9s79i#hOE+EDdD^^UHbj=@K<~v4-+VGXygQYg?l)<)h<>rZsSe%Uy#?oG?7qscc~n6MTB`;ZC5H878y(Bv<w$130NQLc-NFR&v!ojY_@_D3c+{DxDAwp|rbg}vpG2K-P+sIb;GZ^DQ_w}51ow#dV0oUNGCO?Mh<3wtUrH`5&R`qBT^!?UEdgY&%gH<h2ok|wPce+P30UMZWFoX)X-<+J*Q7*g0@^yI7M0JfFC}x4DTT&$aLI@!l&PK(h>5gT?F)-_R2|!I9@e8$PmuLjmeZ5VTrWR>&mtrkd~e0cG+{|iFL0}E%9X4hfy=zG)Kk%CAe{)l3H`EIuI0=yE$8wJO*wqQ)lkvtveW90G=Ln$Lq^V_B9S}`?w3wiSUR_5A-=FexO{0+%+aE=mH>Zm@^hGH2Z<wU>l0JsURuk5C!CwQR>*H#B`H+qpL&0t@knP~ZCgRM2OLqQVqxz9G8}9s?`j~Z5(w&SI{*lJ$5F~q3dD^&;RX!v;qEkMp65o?8-S%35c=;0_^1$B&-9Iog);fOe$Iif|74>zDrO+I65bf3(PLITJrzXe9c@v;AoY16DTr$GvQ`po^YTh_x6Lz?D0zJ_9R6(Cn%z`OhRHnjzt)gy44_2QXA6Mxjv<iX=@oK*>A0Nrvz2PzI&Pw<-SxQJvv+KH9bQ}{(D&mZ*n3=(!I4*pbDi)ye(-xNH+tq_y(f)n_>~b}`q1E6C5wS`Yw$$Y5xqhnWqv=Mm*a^S4fGACXA&9M;$W5XxiP`+7!V8P9Cu-`vbd8j_8o7*4F)L8yo+d4H`Tax{Aw-oKz}!H5CS^e2Qz?WY8Wvv|5SCnF$T~WC`z#906?3;eWQqq5WDv3NhFei4tv+tFFsz*&mG_gi3m6oB&!z6PUlo4uS&90`1(68y7{}z(D>4(tb?M&Qv~!|eKU9|tB)bBaSr3k8B695%Ett-v;4LkwzY8V=HCbzA)f<d2D73cdRlsary80jPv6VfjMt|hA7OCCfoTrzt<w)lHBhu;PauJ2;P?nw*f==3%*byvTnmoc6Q=|=r6CLu0`Wi-dil*?C`>QSjs%KIbPM;nF+S&Jc;ZIj(PB=N!992mqbf~W$)36=7TV!-oahJ@wb@M__&W9RYWWV=@;R0g<UGIw;8<$hh>Y7GM7$Xn9eS#lmX0EEEdUmLUpGj^oYecQuhN@b1%LbYO#RUi+Lu*bziRj8&>W#`Ux3;<><+SZ=e53ql;{N*uCNZJ*WBbUlo)Bnr?+5A;2Fu$NfT?0D+*>#O;%^CGzs!RJq%oD>wQSD-Sr*D9-UXBCec9Eo^wF;DR_)cYG@1*20CkGrNF7Ql0l)qj4_1uO%Zy5eB`#iuNt!HpK8!$QXEF>nWd-!eRGO+9-#kXxsHj%^zF5GjwoDjYwQus2~GZq5Kc4mSZtiPUBUERUQAJDLQG^Z-D9g+7D$f=$xJ$9Z`;l9T$6k&5g8Ucpb^bXjJ+79w$hy^XKP!*IIfMciUQs^lTqhBbDm+F>T}9v*B4e5F$&(!9+HGM?sagv+R8F_dn&>|eH?_mr6OV^KD?X1;o(~_OQm_^F=vU-%U$}f#N{mKWD}l#!di?0F5TRAt@*83s^fmd<u9v%9~TJayoY9gdj_CE@Tfa%8B)+`r1Il6MFp3lJ+A%PN_R>*1{?>(@~G32PXwV|RPB?1pFzM&v{d2+@%Ysk1|%gu#3gh1LIA=L8z6+I1eDyT0Us}$7XZ{z;{P+&9a3Ra(#81F@K(KeoDlBUg$;_xqC6-6Ju4Z!_=AKVGVKiA0}Z(9QhjBQa4aZ8P@}qq5jJ_wq7pcF6<Dl6?Hs-0j?7doOSHC`<}JRF{AZ2ahDLqQt(7K3j8MnJ`1?^-KLDw%Nk%fJdQyPDRIm10J3!QMLxlG5a(~$>DP)as*$L${`D*yM9L7X3V1qZKItA^ZexdX{;LDgmC`(0UtbGm|FS=$4DAz%Idw*f-g-8UDPnvtIHTuR-dH@JKSGosk9AZ&he<Cvqje}NA5dk)WkW3R@)Z+U<3Q{+a#(hiDcpCMU2!&Jubag{G50Nmz#M%ARa+z=erS)N0SDCq-_?Pl@-gYFs<#><hpd849ev>Y*KcftRxy)SW*qkDhdOW~sDWofw^VQ9<UzP#1cQ-|8io1cr@J*9q-}}U2@>xgX%h>>LoMQd=7(N^)EkRe;b78EL3ZH!>Tu&)=-XyF{3JWBm#>j4o5u*i$m93HQE>qEhQzTC;TI)q~S52d*i%>!iS9Hr|%!nlu;Ez3@X$e<r4fBGLrJNvxLp3F^CdxHJE5V|&7j~~482rV<S6VYXfpsFAD4u?I>28YlPdlJxJwL;Ni9<-pZ+|IR?yd+t;bgVrd(Jd%{b&%9kdjieLvKm#$K;haHw@G<qDXIwM>unOCdVFzQMOU()3;}Y*9F3JmKea1GBPV+WgNT$h_qMmDQHv_`j^5crZ{6y?mH4JvrY&%!8lCs0OHOa4;`y6Xi2L+V{Fih*ru#UFLgyt+1gWgT%xtOE3a*7w!r2$b{Bu0fCJA)F=#e;%2ajXi6JVD+pq>BnaplW9u5a%+Q}8D-tb}XgS&d%9z(;*WuC2qoVxC=?B!U}*0iV13VngP!8V<cBo4|CNkM@uoH#J(pX&v-WXkCpTMnNj>+G*ZDGyH`00hA=<C8E|hSZsdI(<H8sN?T(oO@=KJu&J1aAn*SoR>Lb6YTNw13NsC(qDUh5=ji~CqMi$w@ID45U3!W%G9hN8?$+UT5|PNw{JtYgV|ypQ1b>o+%^Qck<cZzD##c|0{fXBV`}^2Rl_U8FHY%T`z*%cZo7M0RvGQ>^bLB*FHp^twL&ynLVv&QCm<T7Q`I=Kl-&lfzJH-`{kTn<(2pD7@8xWO+F(tE9C^jY0v76a-8m(Hu2x0B<0q^!!5TSTxFcIMw?O#}2T|*AL<_kuP@>#c@ua&F<hVR%5qGcbKG_N{f;T9~`9FvLpA)>jO_i$XaBkjx!t?^3&UXsw_1TJFx&!hrF0-Oy(Sy4qJ2duMNTi(hphuXIyAh-a7Q{!GQ}~`dV@%=kt+7sqBeMB=1RQ^~d(b0<<@Og4lgfh?B#?;vG2DS<gQmZCm;uEnI<FN8gz)=BhN~dMLc9QjcC0KsBa)doF(%m6I$w%*>-Rnd3@Q$Abp=}uIFu#^3@46b)p9oYaFrGw5<TS!A^XFYxtm-32B&9MiCR+GWJNIG4-NlXr@qiJt($%lcwsZMxM47;dVWuiUNeR6QI%vjJHu`s*Mc_(W_bp@DH%vfH489I4bK7?@iNZwzr|hBSIxOB$`<h2(7SF<({@`v2vf?|cAFmf5xn4(UN6sodA&e9%<H1bd$Db7%==8=suFjM91hAB_1DlsMhYmW@{xuZo(ytz=ch5uNVsLcm#y&(>KAs}XfG-9Qy52L4(PD^uh2G;KUEqTLzen@U)!C)uj&91WNkk-F1I(6xw^}<Z6D*Yb*E|Wf{>rp0p{ZE?uaY>ql>DDfWfrml{IK36VM~i&52A&6c>FX$Vscx#Px>Sn!|!%-l)v0oc~IxwO;V-X`cVJ)ezOE7fINSb-r`jC@lPw<C7W?$#xZq<yRmN9*B|^AlZ7m>##v?%3?e1CCij$7ojQ70JE4XzaYlwf(+`idOUZ3wLN?-_|kr@dT8TcCbqiPt7>G0j~K$W7xdisekRQ-M!}PKHDVRJrf4?#`dsO>vM^H=@mz>djtD~GdQw7kA(MhTN^OARg}G_UAsBR!5)Z~H|Ll<O1T^YtIbZ3fbVH=z7-IDfA3#b9EuSv|-c<~bIi8w;$mlxVT>Ppa(~D&{Xr|H{IQL88$36s)CJsoUD89TY7uY9koC_4#=eL7RUcB^n(;kC2M9q~C>@%h?V#qekY*-hJd4|C_Pq=|W$ewgJUl9bh4UCKTJ`4*EQ-nl>t9oo0^DiHege?<ITBjri=3WXfuHzd)L}6RW14$e-oXx&(R2L(DST9TG%!W&(O71}~BIpZSTq}Y+ni#fhoaXBYE*D_nL}2Uzw+}eH2;DAI>4f$VjmxmOVAFs&XCL}#SvOr_Q#44}l+TQRc|4BzDUy5MU^tJ!sRWQz)xoZg@TNA+NyZMJ@h&kuXt!$^Z)^L`*FRT)Cj32l0Ds6W(i_S(W0M~xK}dnAX6>zspm|q{IKUxQ{i-R$&xdVHw?uB!wwX*6-uSfJww-U@OwKF>g|Qr7MF}T9j93gi>LIL7B}^*``<GPurl<mgF=qI{7p>Q(`)QbmSuH&>*z6eI_d$mLmpVfKR4Rs*b@wgiBzk#}d*}<w+)58!wTZi|M1Q0h2lPjoq|`LRyey@qf1J;2O1JIA9*o@7^q#4GqiokW=8}bs_1prShjQMSjz(WRVJgn#W;A$Yhgw@GEXz2|%tP7@mx>d-CR??ac)Z)-3cw8k?*bnygyu~zLKx|%dQqFcu{T_2FPrOOc1qdgPm3k4*}}sXb1m9Yw7kR^tl|Y^I*@C^a(Zaw!ck}o8^Wq*xu9HwCZmEUM>U+?#LKF{v-G)6x5I6p6$wYTnln-K9gT<46O{Gs5w8T!KNKND`I@dd6I2lDDgZ9ZO48Ce_@Y$<bF_r4R*gBW@jFY+P<p8<XB)U}AJte*8#ouVemxw;ZS8T7IE!*cVY(cWR+QQgCKm$~0uVLDu!*2ovvkg!t?^!3o?ZC<yD*%%AMA<$ibB8Q^c99Nm)IMBQt%Z$@o^9un2_nI?ou@sZwF`&cgi|1<-r{d5;OUDz#x!@jOtIAbZ}5%qD*~kIoU(0i=7offtH3;8UkWt%W<Tk^TK6qaNcd{>547Ig1%%u0{G<FWuGFteJ3x0LK<nGa3&ev_O!RIqOsnmY;^P$8?bEm`%mVwkYV0_T$?9^l*2`eZwo8ELeRn|q>soi89m27U)$kH)8&?)4<xOvo$F@N;2<~}wt?S9w~o@9qz85Apg-no{WK?>x&=9NIUu@=Iza9AwL4==yPYrR$uO_=2vF-u0}P<OWCDxbOfGmepZy5nfV0a0Vd#6kw0~^5^@)9;hJyZY=!Pq}1u*!;RC~z<1!aFDoc{XR7dIj(bo=Q2Wli;p9NM{Q7!0d0CBZf&&?4(SKhrP*ku0>kolFV>w6+PkG@fyd%6`(UP4x)0XmZ<Aj_J7){q3w?h=(AHB=$IJW>{X=j;(fRU1J&2yUy`^d*K+1D-#oJMFdqOS2;D+#DNW8_;8m03(T8Hzr+^DV0L<F>oE!y6ZcF)kzeuA1$-D@qAJlZhJ<LAhQ9F8N?W@zuDrLw!%T*9elN<u?D)cDLO|NwHnM~UFz+$dLamV^%B8!wC3UUu3<iFN5{vCvlsz0<jCb8^2$n-;SpRIcsM5{LNaij2N_^U}tJMHdLd46<yMgC}(g`-s*nXWK6)0=Kgk#_nTk4{BNE*$4;Md5Lt`#<Fh&z4*0xt^j>O~S#p==~ssK{SFj{^E8N;YC68e<sO2qy|eQ}286gc0BGk+$I86u%`K&hFEcY>kG&dw@}&O=4{+MQdsUes9Kxq5!vlri@Ju9zF-Gaxtr_Pi$SkF~-<Lxh++Zaq(N8fss-LR0-7!U~WMN6G3|sq29#4m~5$xT$YnM4ta~-NY6(B?UNw3g-Qw&b0}LV|B^Wgei-iy9Kt*^*GoM>kvmDz2hcE!FHU<N6h?sk<JWXos_K1#4S`Lf_8$qKW=|n_Wmkt-<nbdR{Rn-yPpE^M{Thw>tfGDzHhzHdAu<BqUbqsdCj*>_k85}G>yW5K+qmipDiq2d#+q)4Dbn#R;An^`afMl++7u9{kEHXjehb0#KrZzc8F+_J4wxU$0pzP6bvN~>KArLx8SJ!Ygw#5rR%K1Nq*=5V7erq<_<IwG(PD%DdEB7x2Y_Yny;^kzPDymY#uVIod8>6W%REI%&<LTmRR#gXPlJSJpZVHUL}HvF=Snpq41J6k_I4lXvs_m=#HV^6?sJ?{9e!6$eUv!-#G)Xv0~mEf;m>w7<N-{}`q=3@Og%qO`Tz(D0k6Z(0}LsRJ2gLNEcTgq>yFWI48$-6txmIEv?<6^Hx0U1h4{A*g^q#*4cDvT#QY%*$h5(&9n)S8(u^~-{N1`=F9XZurp2O)=9eJiN!nVKwVenb#A&bUPf9qNj#L_BJU!y9=N<s@v=#K;TSJE7*6#O~_yFIEZvi6$VzKQy@)b^jG24hMGZGh^Gn#=a2~t)#$ss|$L#KklIXK#)Advnz`5->~4fvF5;IKXNUi~Bmk4yE*89Pr4#3O_eU*y*#PTDM7uG9SmF$We=ge&Yz!}Vfy&}Dee#H<&r>TZJrK0pX1mH0tJ#3+nQ>grY$rjP~>&9q>xW#=&;8nccqp&^S)VO;Ep?0Q+jWg})+e!!H}I$Zj2Sh>}bHO1~~C+n}pg|>KuHn@2T!NUwcr?9js6O?39GcNc$pz^?CiFoEBRrd20eBULPw|+LCh2t8lFvr~u3k1xc%Q4{<4OzZ`x2@4R0P-aDK8KE$*jGXR?VInEolf(UPa_-)oY#uEv>-$>*Hjv_ubgfdjK+FyrAU~4ZI+Zi($3UmX6t?d-=DY5K_;7)ki(rjE7@?obmmAxZ4e{w1u8dID+}i#=E$19-%!Y7L1=MZ4K6cdPD8xl1h!fSeo~7OA<^oE?^BU#3?F3WrHp7Q;dGNY35jB^`%vg+2ufO-8$tv=OgD_Ce>~5y7HzS!YcptLuW#fGfz#g7ew?rHnS)#ShbS9cB#voCHjpz75TZpH1U>BnyX+s>CBVbdSHe*_`MD0UTw!Fh?GzZ1k(aR+|65Sd%cihC-{B9Q(ra2Clxi~omz8^NW<b-*bpaf<Nq*AoD@9H2;dn#??Pc+OtdkTtmIZ^43ppYAV!9h}XCIX#sPfbNt<D8GrI}L)#ATC<Jr>CA0VGVdn}~$VFyNe1Ud|fZ*zaznea1a8@u*+=of=5a_*Si&R*E+RC*V^4GplePj_W++*P2k#?=a5KqX&S`OKs?-@iOx3bwJ$059|o*=B{ZPS?YzqUf@ZU?PzrQr?4ihy;qzzHbSg*K<buQ88PL_a5=yZTXNr2LvQIaNWTH^JGCijx<19%A`=hmagh8KfXhqGE~?QcMXx_IW0-4)eMo-=K07!P4UW~qwNsCcghFWOk$K-N6CW65a-9bnG@!m;Sh=0zA>Q6U?a<6Ywl(xLiZi`xg$oI-=0F+u%qAXI+S%@vmKP9Y2g`RRHJtHS^l8kF@rL1YkgNz3);G3?GT|xBB-|D8oOyQUeu)rRFNFi)oW5>0Vb-(E0}uqOHud*HLKoD0^zkD;oh);gc>><_Dc*8Vy-fqk$2<pAX(?*Da>{DOeZt;QR=dBaU)!LC3*@ZKHyh~eMIqQDB;-99S9jTv!3BlVbEvGrEc6lZ8pU6)19|AAK&;2JZZkoL)5_@GJ~De7fW4~troHK6t%zU=DWdQL06B@_t%!s~X4AY>pk|;EOX-IWn;VN10PfM})suVtuJGDE9soX>fZUxIym;}O;SOE`zkSv?Kk3Wrc1ywluq)iX?iL4h2m(j}M1$+=TpFJn&`I#UIzm+Dd6SmiBY#ZW0q0TyZ!x`8C}-Mg_*e$P$FFPWO}j)>2E_w*iBkqDYgO|j@k*p;xRGkvpP=%FjW+RXfjb@98w291O;z8Ke<b*rf}2}I=uu*`$R1N-kv{OUtnjRDMK|uwRp|m804yI&q4aI}>gpE$1G{INQVuyKr?)rmjIySfv5k3s#u2K)Z1(O`2gp<Kc<Gj3lv(Lwv}iB2uh-6geQ0;U#5AGr0a9S?CXJ`YM7a+&m0lV!C!hfZgm?7t@65Az5FX{bv3&n8ehjI)IF$D<1=f6D!fruZ8=C#?hT`!3VQ4YVj#T=HEMnnOJs!(JBLgB+oKR^v$iPu$1|W@eR=)|JmJsFC9hjzWvO|gtU}d7Fl6m;)v!v8m1i+HKwLkj~Kd{f?FTH!T0H#$F=lp+C639RB@r`t(b9|61^u8d^HH^B#0RF?`Es9<i{?Xpqq*I?#jgB%(s^%Hyv+t1{y5n?jhX=ey;^@HB*QJk4>E8Ug*wGN$pRRm%8D$TYCI+?_#X{2ebpMcuOO6r<uN18!_yTS%jX($q%5At|$nfkwGmJzBK|Skm{gdNPyTG%e<HXXIk1-SG65<vETN-3GjKFMC^2=nv>gH1C7Rq*QK~erobd~t*)kdu@4$@M@p`YORyj6?r^6{Wc7sAKe5+cY-HAQsOjf^m>y7oCmCW3WVN|mqtAwrga3ec}c|Cavzw3d*g;$keLJl$ipOwP64dyZVaGn0BwNI~Gh2O@CZqLD6Sg8|n=dn?yPd{e!a&f@;n+6f^11tr%M2`##z-Eq%?ljzTr1I-611p$w7TZjR_Dk+`N$?~>q*k%Sn6v%iTE<P^Wm_#U!ZaYw?J}snas9A0R+TVgoV^XedP<LsoH<mWBVv`3)+LvYqZ`VmKKcfPFMwK`ythiUhlmlse;~LG-85Fr$j<2kv>{sZxYiyhGXHrs>1!=@CeT(6?6uj62hHeK|ineuku`rtHZzgSs*z8+BgGV4^QE^j>)VRo!UoRz&t-8a;D2j>`W{wK_=RwY=&EeN>oW3cw-8Q~E+EzCCV`fe^(Cu>mKHcG5n?;bw==E0yoqqW?P+F2C7ol5q_y`dPM3MB(>kxED8sF5EYTW@MG@-xw=*%|^IH(R7hi?{|ACL*<+$3gYa+Eusoyb6|YJYSHM?7gMrbNAv3TzQG6_9omGf3{>onl$IuSknn-A3vd(4emFB5Grje}ZZf(6s~b%d>vQX9PG!Su@KV(J-qZis&DR>1OKTeG|rkrBkVimrCJ!djz;{(D(ss7{v_kW0EGLM-R}LHw<{<B00LT+4*tS8&HrC;oakj@5b?{Ag=~ttp>)1-$oYY+_Npz4{#1H0K^hgge^0Yj&3KG3jViM=`#f36es`|AA6(2fYK96HVg?0n9W)Va#bV=0iKwIiK`so|D}HpapW&ivl)ebJULqA>U<oQAQi-h%P-NZtomzsZ^-QgX`)XDt|&#DlN=xI3cEM3j;9rr(+1v1|Dp)HeDQ@CW>U+z#7Mr^6)J^HRf2X%nkpUwScN*15FhdGCUcUkhn7CDa%siWfc|;aAFP^BZlBn#QYTo)(ZpxcA3*P%R-A6IIG&cE;-i%aj7xy|1PVbt5n4dj167zbW`)WEWCai1{!4{S+Ic301Je!2862pu1~MWC*m!0(FHV$lHtVdv%Wd3ja0Wu3#neIwx@lb<3pO{}y1gtnzIn=q3!xeQW0*-SbS*8_!C4dA7FTFL!{E0tZVk7~3@KeON<Zmxph7CiLOusVU}uwKQ}?^gv6y#y{X}GpEOWCfJq4gsm<2NTQxE1&aK1m;tn$9kmF83>Z|mQh2dZnO?swji|GRt-|E6Rqyg)=zew$`0Foz=Cjqfu)=aKS-Z^7RPtKJ!spK5v}E#mGUET5U-NTT#lc*%|23TB!`1sP_a1`%KGF+g)@vI_uX35S(bVEx3LK#0TP`WdScu6kO;p^;h1Y@JI61fWd5xg^m`@Yg%`c3H0J&0u5(7w>~V_kZY1rMJ}^;eOKOo0|S(6Y?t(kE%UJ)8D^VWM#6{KKw1N?j3>v5tV?~h_-6>7YI0obnl^ob&dLNNzaXP9r#}@vE=x`D{9rb^}2@0JK{J6DIbn=;8mpjxe?d~-C`9hgcDK^02g*yi=-?kBg^kuAWVFn;M0SMojurK&3m@SfP?-jt_^mkoX@Pv6C(dEro?I^U`ogO8Og?GeYFbyj}I1}yec?$v}qh7AQ3z}roSBD|K86|eDmZQ-|1*>1Y)@$3z`K-XVx<yN}uX<Ll;C3-Q>+ne*T<(1wicdm|<i$KQ8xi75y9~DM%nf==rC95u3je7T&NqJ|b|KjE}lQ!(BDaZZZht3<JSg_k9(^T2dbnf{Cz9q^H9>!7<2{O+0A-6qIGCgov-NMcov|G-ktPunKk%Hpygo2)B|N0vl$c1u9GD_E^RGNFmy``|C~WjjRSB-`cwkj5K1pRkH=4!<zZJQg3_cRVG3zFR@-3{PCRnIunZDrjxaqGm>1Y+l3de7m>(gV#z%>NKhKK>%PqT@)Xmw6Is6Nfs=aI;%JR84W|i2U_G3u=hqrX!8D2!j{p-b(SUG=2H3I-*yrV7Hg=Yu;0DF&!+MDWg76LW=|Qn#6A+3BQX#z2vavQF6suJAgyQNwPN7)(qKe|KLz2h=@bxXnL=o11?Hdvhpbf=U5kcJ@n}CmD>#k!D-SDNtlZ%03MEyITpcwB4Tn8*CMziXB4o-~hO`aGLefA)l^M7fFkPRhnItswRq1`4tijn;$v<KvqWe5rlJuN2H$yW$=jDq^>7+;f(Fy}u4u;{yPsP=V?ocvHRhqaDT?ODgzy<fyQA0$VN$eKUMg<AB>JSm^PVo05^b5*5M`@y&pBZfMKH*(&4a%(QVFE&LDMchb8*=P6l>aJ8GG8e@-{NTihd|O1|6N{jirL|_-i_x2L3DHxAS(sl4;WWS<J3EV!Lj_9=q{XOKaDY+9PQkn~UUmfH`WJ@Fw4=XAW6HsQg~2KA7+1$m+m+{AH9$rImbRKR=iCM#EfPb8*&HJQ2-W&*sKk;oQ^^RSF^=};m#t|Y-S{3upp~wZ`)jd`w9uZ+i9OMU-KY^pbdVgj9Zskyq8mnh6-_q5kgI@81wYEFpsA)vllij^!<Jn{M-BKEgZ0*{+Lxc5@G2FrECAM&P!p5*!K+7C%<j3<-&_2z3oGs<i*PV<m$FI>;tYjsJ2l4rNO-Kri1fMFs?r9Octu;<S?dG|8wByai_NmN#*P?<xiQANGA&kNM1^7gvo?q3a5_A95Y{iq!A&3iYjSMXw5k2pyTDZT5cZ4)blEP%r&*G8^F|)=eJb~s35>}R*BZ>GiP9h!{3lOkiKzAYr0`!x*KRu#6}q9+mB~XtlP9RqGbNW6YR0KMg$1`!iy$tz%=ls_IR=!?Ac7pmZqf0HP#AJ4Rtt4{0vWy7L>V9+4t2sS3^u80E7hDYaL>>AqsvDoP8vMMI_&QQvTigv`vgMcx`Bz%SkCGWb2nq+&?x@gG6WH%TmaHaB^+Se0WkWq#VDTy?%4HaD8hJ8+BR+RXWBYif+ZMNX<N~|O7R_Vkl|k#ijh)LK{bqmO#e$~l!zw;@y`A)+3$Qm|C4=+1Tmloy>qDub_!91mKXphC_YBP{yOMe{{4IRnO=b*=x2)^y?a0h_?3O`Z_z@{9{~RTm9=nZe+u>pg=n{x1`3R4i)0swXz1VLIR1o6yfc1nH40zg+pS=HMqitAdPt971&5(z>4pHQJ7%Q<@Z*!(+Y#`~guBQux7+FpC$7zN=RLOU_J`_l5@w=Q1qy`^4S>%u1ju~LcU0)LGit%?Of93h1w*SriwH?{<&)YgR(_p!=NW8SZU(Kn3&`Yaw49oiGhndZTZb?XE3NJ(m(1Qw@$k3{M=1XEN$~V$qa5Re;{7&j*KDG@Jb?e*+A*rs#066*eA@c1i95G9|71WK1QlpvVUd{?4s8^}VhJXt1%ZK&sU0L42xd|qjT?pg`(2lU9G4xKq$B2JpRoneJ;`C<nZy)Y&D=7#li%VvN0Ha$HD%7!i8HCEyq5*DP|!HLgZL)z4}^r##C|6Qj_=To_EuW8bIllh!Yi&R`kH`(7y0c#xB7o6<wAim^Tt#^muN%LdOrTQuxQ|E-JBd>N!>BM;&NnU`%jt%tv*m1G`{~MCWYN*QrJ8;FOt57Luj<Lp`zV<TVg7(<9x6UzDl7RbVGoHzLp0)o)0zH*jo)224^&-F!$-!b3UTSA<Wn#Ge>CY9*#r5R=l|5P~Wy`Cc`OUHbNop$b^;lK%E=DTE;`pCxsty&qjAfXu9j(3PTHa@7>IQO51&Zo6GCn2vMfAxm0GDmj$Kes_EEE<6*xG6BCRRzxav5yazs~^bzZ{lRYrUQLuq_x+}R34OuNT`aRk4^IUdQ`d$y?<2cer>i1vrfzJ0hKxTV3AQmS;t$>~qD6YvAnGX_f$g(|uT!?~lXihIDWQcmI<IT!TKWil|*3Bv%$7mf=tR|bT>B|emuYn>h^f4!+xPSx)zrUyt8y9FR19oq`JJaK080@J6xf0HZk{PpeI~JC!)4Wf9fx?736kTpE&f6?oG_3J=0rLcy5_h0B#Dtr;1GPdg(z*#0bgMMF$J9`y5|hTe-&l!3A8{xfBi1(s@_9NrQn&7cGe0?@ethvT$@Qbo7Psk|W%IzEuZ2Yzj@hN1iOe<}?CxO5<hl*6iXqa~z9I0SuWC&%Q$P~bR*r?7ScMHxUc#ZvOA}V)g%)n>PRbNe(>tIP&$h_m@~~xmOG4!#PTguXg?y+qbWw9Nw5h>sW0#agY$T%lqyNx7Bq1qET=;4M`Z4&vka=Xe6NETk)r4c$0IScz229`%wMZ!wJLb>CZV?xssWQicSBTDS=8~TZ)Q4jH?RK<Wo5fn*Ri%OAhb^V6X9Nk#R^34LrmwZz9udFriGwq)FRSsKa%?DkQ2|<w_7Oa!z5I;<MK-Z5ht-FZ^gMBeG(^450pirD2*W@-958KTmcgl*00tKzKKmOaHx_{N6~Dk4+9o!CQ%ORER)el`;i*B+8=5zHb;Bvc<LPv=q)E$m*nv_pj<6BR^HH{Gva6qAIcTthUS23~s~`!`s|W4+f&jtY*74XR^+~DeV_8Jsdr>cmNq#KTXhRn%%A@q`AO(er{<cgKpw_jNYTDSHx(YKF4c`kfQEXs$NY_fv>d`#c&b&w%ouEzi9ZACfkcHR9w&FK~ZBeL|k|wp%pkNY1d9Ypo44787(+Cl!Ip^3i%?R1J_&ospa-k9biyFeB$Lq1)aj8#;FKXG;Yr=RcxC{6Cc$Gp0sKgj&=vYQMf`Q{PZPVnMhd1G&dyLHg{;{E1jMiKveh;;!&iW(w+Ht>rLQ95;iLFii+JT2s&;c2YS}Uyr11$)yiK4)QfYIPHGPvK-=iM2Zp#MAcJWMDY82LlG&m)F2=~X;TC-cJHLdOMhpYtoU$;AQet1T^}HQZ90-Yq05c~~(J7Sn<AO@0U4?;WnN#r(C|lG%(+0n&N;iabWKjLvXNT<`+mZ-$seC&PuVgEutvOB0Fw%l14F7#_Zel53`%l&>x)l&<Ot@s2prA?7Ll0&<ZRYW!`GI1SSwN{zZeVO=fNC;L`EDHb@_Psc9b&Kz97q(1v0d3Q`%!su>#PiOz1x1dca*+PLjCk$=^NP`QvcQINzlTI8@Tl^be+B#_uxL+N3gSRP*?h^qZjSj9yf&qb3A?GxDJ{W0}y?HSMVw1e>+S0LUM_Z?xvCMan@%!gDAbYq3MmMRCtoxS+^Juc#vHL=@etht(mg$|;M6h+;1MDEKkWk>~TYw*<wcGQBXPGAE!BHy~y<}GdtuPlTbpg}wA>U2tfos|WmvI+j4#~3aX6V^&Z}LoeZf#uiVY#m4SyTIt`hU_&EdTh&cVB38s#c1r_!cFm)6+HJ0=5T+*Yfew(nJ;Y)tqXuhANu_69-dwpheU<1W78k{w=vnObSnfuJqyG`kd5lj;M^epzf^H?4PL@8CZ?T<{BgCh!lSn;9Xf??u?Ib>Tp<GH9Y_fYKC@3sWPoO4-3}&*O3^wE#l$YzZ;Jq`p?6_{ZfOI-0Z~n>(5`dxZh?4hRVhzR+22<k3p2GVa!z<H3S)M;(lRyX6;5Ij)DBDBrk6@(IrIynlp@cco~B5*1#K1W~4P?b)x?VEo)&_RY2NOEuSTe%7W))l)W_i#DStMQeU9<loi1#T0a&ZMq8Awg)y-47(s;P%=nOmK%=+n@aKjeL#k<jX0RaB$pEiKgO;Tg^|>@$R~uS>ZMpX&EHU7rTCFw=!w>^+`2!(}>hC3Q^|}wWPgE3q0718T)eQ<v-eM@6_TlXrDp;VCaQ-ZSM3mZ&>6dft59J-@ZJj9t`KGwiYuE@KMpj=(NsY1qr9loGo@Q&ndfrt*!x3&V<|}}Z+E6I{)UTZPBsfH|VGANOFvwER%EFZQ?Zcir2Fb7@ZqF#>>J}6xHBCEBsF3|=x-Qvf%71q)Z$3d<2XG`j(bB_WnUVlErPJw4=Mn`nQrm~AJEwVNK@Hkr$)VtO)qKM&nC)GoCv^sgn5$BjzF}O>O-_iE9RJS<WuSM3=NdUz23Ij0+lW;;OQm(d5%P^seH1!v71@w4VXN(A<mKGEP-_%M%?8Fko0Qq-IlQ-kIUOXHidz?ckhuj8LKO#*tU#B;!R)6BhXoNlvrMJ-!|bK7+34Xtd83a8(}6Lt?lca~u`p;29T7#V=DWIn?4eBgDOVQV(f~=kF?4X_JGr3>1Irs0%d`;UDd##a0BbD>)<Bh;EC1BMO2b>WSOl@K-24=g0YZ%=hE+$5ygjJq!13q-gkY$-*_EQhAc(rbZUE_MYy?C13kTqkC$VmPA9)rDb=CCN^=s_fJRe}%pivFUAOZ1IF{mL=MU8v~LlMCkcU6T)HJJyj%=Z?dNM47j{14_3^30^XRV>e~g)Ca)Iu*+0N^5lkEB{K5^IL*@GJ&GP1DG=16M}nL=(19c)#JgelvwAwG>c-M=d7jZ#Ot@t)qk?^p%deMZYNqOfEuwH)fL(dtDz{zz%z&O#L>0%zFL%;ofL8F5mK}`%(W5E11Zm>urMMQ_&c#uhM~_weK{pE<Fz^INfUto&9Mmx_Gc$|H;cN&uKnL4U_n!@ZrA4vRIvsuk2!c>9744CuH!!mz|d%nf%whyQT=TK*Eor4Iv15^eblkPG&p<5kGZrZbtl@-QVMI8z5k{`YDSe{3U6v$x|&&QhPrMD*$N##26pue!bHSj@W|vDxiT_5y!fW>Z~r0_aZ|-`TtQvO46Kp-9z$r2--$ZDP>WMT(of2MXjKA$&xfxg`UBi908&UA8=$KLzkd54`*1S6yp~d?BwNZP4ZkbsQm^3wi+l?$nE#A@-LkFIY|6>2{eGJ1GGY{L6{RdKKqLT!9H7ZE6pZPy1ngRRH_z{Now@H<&8DuI8Trx39=93w%>nu+z?<Ky?hR3dQi3JC(q=X7XA`w#4@#^kNF}PD_aoy6|Id5&&7{_-vw;<d!eV4wG4+(+nnI=;qC%IoBAAH;j=BOW#k+lanD0sLTMUXP@`=;P!tzIa#g;0cTU5d3=n**=zGvo0s=^BXM(K3a8v7@@H?ja@8Khz$rOD$RB`WD1u-U1>9xC4Bk*|9U(eCvK6FodgXYtl(>moLrxGsMlPN@rHko=b+*HKHIx9`E{wq87t1m=R`)_ultJ3)e#`cUQ3tK_$;OY!|N8-R$wv;ro%_>eJg|M@m{{Q|oM0BHU?FP55K6@;d>g&k|l_*~IAy~+*TYX0LWi(hosJV68$D}wmrysNim4ZZ-^3;<{n!youdMRmMQR5T>VRnE34WM@&P(BvbSt&aLgco02cF<9|e5#^`mB$2EnAUs){ynNByP^URVLc36vd#Km`6^q9>O%jV#dj$kR;DkE5enAb%*^$`^kxu@PGuut89kpiD6hIA@r6<*F-X4GltED5AZqwtL>@BXr2PH$i7+~Fj?&Lzd(s6w=zmA762w8~0yvdr)AcQpE*nNGMZFto?BgG40=6?r-W+e{1-(-kF3&EEl4iSv4hsAvP99K{+SHJlb{KgoBV@NG;%nEnZRMDd*ui_Milp1oa&Z>NlcITmut`cU*#tM;IIn<oT4srFWTWiJ;zh_$EiIRsNr=Yu^1)=e>cnfM*|FoO?VppSMpKkNiy76gwBTgHFb-G+1Dzcks08`Q3(fiMN1{1v435QDgE$);5VF298)NCy`jB0ZNa>SC=SgV45N5Hm)Xm|LLmg@>3%TuHS1n1M9^M@Y+C|u=8|E=&%BnQij&SJ{6t_7R9daCb$szI@@185<S34ap^V59|10Id#E+T$?7YN2FPU-L?A-X*T{En?eXQeV8KVZ!>AOMh+9nry9u=BTakl6`>7#ta7QLv!@-NTWZON!}KSP_c;|WT`=I3RupuPV@Q(5c<P;V}rCESP#yS_gXi}xFj1x1%PJ~{E(U0)5D}Jc)<<praO1NBF5II)E<4KD|=FO8aii7t@HMLQ0%b5lvw&NcU6uRJsvTg{MhM#E+~z&X%rsN^X95^yI<ywYv|Sp2^Oq+6|<s0{hT$#K=Gt${w*+^v(7HV;?5A*C&K%Rv?g$CviaZnkRBJK#%Zwj=Ta_QWX3;$5gV`OovOaCUn;u(S^|qWiX|2>H*FQ5{g}re>ZN+^jLL`FJDF9Rut7@dy~=gdYCU<>SJmYrWJ?~z`_A=LMw&^!&R=Pph^{{UePqE3xXiMgXCtI4Dwc$2?qLnNHTLumpH~D6vISdQJ_t7KR@plye$^@(Gx<>!YVRw6^!J4DR~CRSCxYyKcT(5Y5jJxcS1Z_~Ux`q?>BhG&Z<4^+3i3VyT@*6MPao-nJ<j#Wy|Oi<Z=3anW<EmQe6)z8MoJ94Y+-qQAppQsn@{wui0{vLa_WoWm;FDnFh##&iK+}q+dEHGE)jO#s{-K%p($)SqBL+=5-f)MI+6>G!&ZHmgxlSI(POwCL><%y7G$M#73Gi^p&r;{sdalqAmVa|bK~8IWxlD37wcQ>D$A)jsgNYZ<5YE?oFZM@ToyDRxp)K2>dV&9@aU!~th!<Q6G_bbc^PmU*0v-L0K27sqdOO_*cYgI-KI~DNGkW*>=higYT~Vp=0X2x3Rbmvx<{l?hz%b{Lm}Wsp4`hP@;pX^yk}I20`rL+J-w}klhZ!aHd>8Z^02}roYJ#a8CtTt=ZTpF+Um!$1~t}#t+*h!#;Qm-0KD)q)GtR(a`U7pCZ=#hBrpIbRx=WysSWMV3J`M8%AHBFwDGGdVl4nJ04@M!3PPaa0GbAJJnvsS;=yBPcCNPs{D4r=R1bo`iFY&6!D6d*2HW>(WeO|rO)}5*9>c3EPo1M0$419$pV>hl)e|lI8?v$r>P$mcX&g&ulF1=wWJP&*X#v$&{RVVB`Jh!kn<^awzUcJ$Qt<KUb<AhU-cUfnZgaZ5GAtovBd4U0XJttO=F;?3gBoqMwa&!z&(c<{4I2k3Pf`CaNxn;yF5#zKf*gitBmCV~tf6OuCa5yy&?cqj(m(`ZfEHzORx%<Yf_h?zNKR86A_)i~iV!3q0wOR1LlhAa5fKq%%>f`bSm~nA72$57K$=8Yxjk)FG@FlMvqUM=Q^@G1M_gI&q0-bO^c#qw3|k9y#`kL0l`d+%HZHRnL1_%Hy4lz#u###R*b*G8tX4FJ$d6++h+C)z8rVKUbG6Itklgs2zqi9twG2CQRopt&NDp+y9BC-y&W{w7w;IUbJ$XAbghD=ALPKgVt*_Hg__R*R4++as;Rw#!CQRQgM~BMVr$ww!N?+lqrEF=9tI5SFWE}od7Z-q3f*ulJxOtI!&ogawk71fGEACP#+gw5hO$dM$r4&(vgH44+AKcDL(KXYi%Ij1Q-I9ZLm?dk(_gr7<%r~pou2NuFG#gQV9EGzeTKiA9)b+VA`(oxf+t)%IbU%O67X`pQk)2a8wn-}San*`JL*p>aRazp7iMb>i#4X@*L|144#P5ew(?!2Qnwg%~t;Y~@RN}y<C=76Hnm<C>@UEpaJGGad)`nyR*%3T**FBQ2=HTLMN%}}#rm7y_VRF)Uw=e=;Jc3!T>=x+x5M&>i4X{}!j(r4*2(pni+*PjGo9Nb<NZje;q3mx3$ZbTOq$KBk>ATm2!Uw=>QYO22%pB?mf<q@a3c;dCH@Mz|dt!*)aii8%k|%?WP*H!hJ|-7RJ}4RZ##3~%pI;Jc=YHC*=LuQNoDiRkMMyosm7PXiaU^UA*+NA=pYg$mx{iVf0b@`r!Vc}FTu0xvAt599q+v1E|3dU?V%8mYic|IMq&r2JP;jsS!GGx8!cB(wyEK;JB8CHur%#0FOd6mpcapz}*ej{h)Sz!(G9UAu%PJQNW@DHB0)RXhQi1KH=5>{N7uBMNUm*H?Q8o#3okJnm!wD#~A85Or{&o_siQ@zJ9orL~0q}A!GDuJ`83#k8Nqo$NA*IfPncu62VA7No9Y@iy5QyaqZJ0g&@R68_mim44ZD;e;!2LK@j4-L=Q#-8sF&Lay)(ek=Aw*X$Z>&Q%@o@ahXAZu%`Mf{@9kt~L*NaRU((B_H=_dvz-13|J@q{+Sn(M7M<O)TSJT*BPJ^_h!#0c<vHeyzt_teD-gXkV7@sku0wjXrG$-uZ?Go~{1H3S$vIQpU!JX$Rs$Iju9i<7EW4903a5ppQoj{5~jzm*Ganur1$#?aDL&06C~+gQ>hPlVe$w{vijXk4|p`OE#;GRWrO;^A39&f&0nwq#*2<1|=hydj<EsbF@PhiwQH=!fs-6Ins|EwrJCTt?9iXpOyb39bqufpqU;LORD6_u1TIlxP@bmwYN~2@`855mo}MKIhQ&vgjnvU3k!&_YhjD%Aq+TI+OdeOGOk2<WodA>5GY(6-M3;QbaPow6jkL8E<A00RBl$k*8wuYCu_XapG0W8funs`ZQk|jL+Q0ATX-;c1D_II|R$DO*oHP4&b~%j*fOi^^+-`-a{yt2Dq7ggQ(`}mcgJXeO29j?e6#$=qOfhvO(^?X9jUuO0#FyCU&8z-DGZCvo?>E1Dtu;E@9)HPwXH_1iN;VOIOZ^A{2AdaVqM!>4kaJYc`q=DUJa?VDu(q184pb(oBkK$u~#|(b8#azK-KoRZIhdVtY(k#q-Z#qtZXVXX80{J`7`il)6UyjDU<Ut$Vrm6aCQ_SPWQ*d!BSYHVDN`0zhr-APZO$L$!yV(DlhhQjRkM;|UMlvH+GohaFH&k~UBYpfmq}mq13RAzGJQxoKw!T32GlEL&@T0CfO!0OaW`5J0mOR#m@XzJUQl17*ZCs;gX;x$mxM#$82~giXwxf-1$Wa0?b@pI2OLo#KCCMK@i4Vwo5&s+d+`GL8LSAGuPj=naS%Gt}V<hXvnQ9Xy_~IjWuRojIeCYqNtzx6bcZL^3rkf;gh`wxqaHU(c<B=6YiyhK*GN?2+%*A$q1_>=EPR*dfu-l*``W+}Uer_BVb}uDf*<2Q6cv&ynew2?}MKV$U~xD1+4whaZ0F$)_&Mg62ksdczt<lCQ1apjot|W6*_HWa-$QiB{y94o8N6g*PP}^0Z~8cbiI^rljz0WrfMp`z?RGRl+)5sC5y=%&FbSOvOxbx_vVyp6+PZv&(qusOM+ebNMWe*RrnPE2AVbL-s1x-Xh5;*~okS%~+Aml59P%lNEV7BAmKccrw<XR!%uXs)X@aH%$K#l_5^UdZR>qk<6cwt953@ya-Xn&(W%rvTa%g5gaH;U~nh|3{c?V(PAOOgN20v0zd|Yk$`|ac(CAZMIH<c1Q-@@fP#er1`rrHP{_3C98M4<W~z=(^B=2-W58ex4IVv~%i@=)uNp<WxbLe<SlskN6rn)941KESs2aSQPGky`-o-AH7U9%rGDRO2q(O{+;-aLlDpn04y~)qAns%&|DlIZ}H}aUB0f?2TR8~$~0f7VnL&5+I3ZDw2v7lfW#0D9p2h<=)6c3jK4#Nroawud51ciVgAOIo&FhE3N3<*#G<46t<0X~=a|5=?``zNe;o}Q4_!z`P2tHfoH1wMyC!f(oAj&%e}Fdh5vCb;8v)VBxUed-0;&ktSBR0m+)Axme^{+1G2YE1KCY10YK@gmDc032rD3pImhV|Otrhvd36d>^{qY&J0%Nz@Lqhi1TTFAwKqt=r3^tT5p1<!PwgA<W7%nu^F)*bur$jz|5SaPmA2xxQ0B`+&6swCBjRwk&JKhZSx7f!A6+icseK;h<#&slWiLYK|3I05z?xdCOlaadoEyh+HL+S6LY;XKnNDoEz%UhArJzw|doENv(;2l*sdr!V5w3Q9T)EYOI{&b}tTC$c^v2rjjJo?|P|Val1o1GnZ_n&`Ys-eHx07UJ1;?9YdD?ru8Gkh&Ms!?*~qJp2j|lf3-F{?em{v;q)K1o==OQ<Q189eWJp2!0!0jo|&h5+X+~>4qmci_Bpg1bTmw1#hfaRcrk_M@jNDK7_qYe<0CC)7L=#t9^l#?ZAu3lhogw0q|Jy~Zy`Wz1{6x=ME&l^RWyi4Gib%=<MC%mgD9sWx<Xl23!kE4&&od_IeTPT)@~oO4Uja$uU@=m3jg6(7Cr*X7y(^#d72}bejJu2%FFj!=j=Zowa{?+Yua}CCA=~lRPlp8=&$;1(2Y`>U)~wRU*v;>fRVQJi)&v*#-g~Q(_D<&I=6;2b-lemw3Yjl)2g)V(=DpW<I;7JpRvv{$cENG8E(yBo4s;p5Eh!KL-Yp}-a&fpG`S4)=LQ83g|eS+m@0zC@ApYgPXwbcNtJs`+pQ-i9MxQhMg?n?P=p)tY-IqsARAFNoCc!&D8a|@h*oTapB;;m+yfjDwe-JuCm1_h!pRS%pud6n7oqODP$0dXz`iXB1al79Wi1TChMaSJSqjchc)iLhdw@;rNi|2aObv11!0iWGe2Pu9S4tV`=P-*jrZ<a0rc~hxHrAEKWndnLO3=Uv)B?GL`OD!_E}@zd<B2!uXQ}%r-Ao?c%bPg>=1*ry>a*#I@Yw>E-fb0D=rsxXusK?c#ekAhb^wKA%N~hYlY;Rv+J=N6595uz8SGn<8#%Pli`QffMxDy4v^hv}RD5bkNw+kCD9q*;3_)kM&CU)65Vw(oVYc&d3;1B~oC^xnR#wtGH~TKmVZtV)#l#ECdE0hyUJF~Mn3R!hg*tuAMWh)pl{fzNLv*I5X24-G;%`HZ{=o|VOE0=<CS=N56-LcfD_`Z2Ku{freaJdY2utQu^bbdrlbgOY`Vr`K9`W~daJ5TO1{lCjj~ge$Am=CnsQoyGb4)5psTrm3PM|B1PONGw#K0sF2f}(e0!82)QnrcKiS^rPaL=mO-f(y1my0-4yr;Y`8c}{X^?M+CS9ZoX&~HDkA_YH3vMbr`Qek1_$le(1MZ;$XF*4Q4fdvTrLcbXdnwBNYd{>*U${$&Gnj+2oTe6?V^p@d!C%+<@27gIcA(p$;xMA$~E9=IyByQQ9xM|lL)`)l?B8xcjEv2-pZB0)`_lvB3;}$UY#9xcjE*Bt74WRsDKKR@7v*8hvEJp1yAUQqyZNM<!VdQ~C^pjEmLpuL8Nmwv(Zgg<iH$Dtjt=CZ`ty7>ni|P{oj79`xLkx%bVTy<_*yWG53lq7`$hG7rKe#hv2bF-Kgbj?i)>C~y!;ZkG4<26)nzNj5@sF5_3I@Pf<*zNetoz&jq2ja*5W%?oxJDG{+ij$E+oST(X>y9{Yo`F7ae;5h;i&&m0lgX7Xod@n;E2}bio;Y+@|JZ$Ao}}J)Msu;4GyZtA#Iz<6pq(P6yu^OArAK1xB+;}jT_`0{EL&yJL(46m0-n<xaXG`QJ&vI?)9u^3+4%#whFHT7ol!oKMI_$frc(`4RZ9#05XTZ&XrZ{&aj197=e!AsztlK_%$sGhOV!`a6XLho7X`oE-JUkLN?4<Am|mDgK646Gy8?+r5V1PMGR#r_IS%*y2+0)4Uq40lO4gn1_u$PdztmT05eg^oa8Aq5DsdmKR*$>@YQ4D1bn0Nwy-#FS;d?W{#nubQWIi8TMcIw+T<?ym6YbCHepsFE~N~oIJ@qBwb%wv03#KlAa5vxkpKze&bz+;c7P);dQ!jLx^-+ku8)q62P)NK>Wi{Keu*IE3i4!>Pg+LY>VhApZw^E3o1M)3r_n-kuD5Qwq~u%@h~YM5$#H16pJDFGUe;2kzsmw(F0Ob%Qnh@y@x_Sb$B`<M17GDB<)<|J5=u5U@Zm;s#)<A-`!*8A5^sk8j?tNta%_(aYOM%Hn9L>-ptl+~<`mkwids`T$2?c*9NSnuA?3FDc#dgP!FDx?)$%!$(jlHzbg=qmv}H_cUd4-iPhZk3qyZV}^^<6V7kA_%e1a{z>MgBXb-5WrtE)xh$D$?;u&r@}sPd_k$c@=TvnE0hm>`J9&;93YWo@p1?JA|Fwi?1#Y6iMSv9z(l_a0_`c3drCS@%L@TPER5KIHKca+IjW8(VL?@Ic*8yCvPK^GrF>UFt6eS{MYSgq@jK6ub3=Y{ZW&;1+EG*EFL`<@PE;%$fIrsO_Jz+Z3N`J`jWY=O<gK9U_K9_>5t|>>f(4nyhmOlbEn}ClP3`L+@BXs1!{|*s7g6it^00_evf)tVP6jX1`kUg9l89!_4;Gw98sZBJUSEjdb;c7+_bPpdP7XJ#-Xe+kBV!wi7rmuB(0#j5$_42g$apaFEY=*4xzCm$MV9;{`u#d9EF6>^it|HN%S5QvbIrsgqZbCoA?33T~*Gk$rmxPTK_zfBOK`F5zm0c-y`Lf?#!#|KpTEs!hNjxy5(^*$#Z=mgBm}lA{7NqY%Qn_+8|Zw<MqArTZv-_8`8|+HN}xDi<%{Y!)G(p+ZKe3bSt3&t;+40@d#enr-Mo45Dn^Etik_X{V+-g$8q4Fdm~yYDdj7!lq=aZ*Y-3PV397gQPL5Z1k$2VrxztRY!`7(_5j~a1O~+BOTzKC!oi&_U(VMiPQB&{-Aq&QFslI5&3|&s6DYZPx1D$?SUg4{C4Kh^oR`#D<yzUpz=r%i1O6tR=`olSwz`M(;n3S%_jGeN=nI@?{Rh=VFl2%gHAGE6XyKU&5Yb)BSZs_$|8)a*N8_jnyk^jd{`CLOViI2UY>wrXQ}82l#~ITjOeIleC1Kj-863xw2>)8x7JXHCHyl$9RGDz`v<5%#vgTJ9_S;&GX^@1W_j>3Z7eQMl&%HPu${R(nr<QLBjqgXaw?d`aF7ZdyKN=3oJRG^fApG-N;eqX*6Sz@#^0K`%zduM^;3zO_S3Q+y7XUzn^NbX2<idHUTKnnWMfO@?3n<02kLksuswIgUxjwOo&7+HmqC;`byPFnw(_F4iNv$lhuGB=g9sgEAcz9VjiK(_HKf~OTU>3oENv3yNT<O1qvqV+_>QaFBGisc^}7<0g&<h!rRRk{8~$2_Je;8M&rEluE;4~_gS5tx2zhk!H!IMz86J(1C`Ii@!8$>f1<_u(lfEHlic~cD;6iXs7ci|L$dcHyj<MxkDZr@-e6y7t#}d%n6G-9VsOm&m%1V)scj(iV_Emb<Wv~^0S~x(~^2euyJe<n)m-cRsx`~CpQq=v*b3=d;P3{or=g^ozbZ1!~eRWcde>PVleB6Baz|Q-Cat*D=eL*Aej?5+;iEsv4r;#A*tSt?C*ackkY#r+}5Z_1TE<lYNE#QVcF3o1|*<I73wkDiNzDejZ3hSR;-XA`m`S*NaX;k8BJ0f!^&3c>p@^abV5!WgC#$t#=Y_E18_DwAZ!Yp`SL7x0)<-ckh2Mk3$`F;EcmS(`SP{~4=ED3%GALxL^TWITymT$SEn{~ZH*+5Fg$4(B8gQP6$YLxJgu>^Oe0uv0S)mFh_Vau0EQ|gw`A#il<M$-(s!Y)V@2*ie*mQ&>m&Ux>t>flSEd-XjSNK4D2=gn&#tx={WY_M~g{%>{yv?8Y~nk&_zof6(1Ox`fucB?(8<oRX4QX8z$$PdBj#HL#cju49q?T~Rw_eB-?S=_)qwGm#HZ&^*%21h=dV>AdDu4#I8s4{yLm$pMkDr}}l(~XkRKGq%)?nZ?8iK-3SM;~fqrM@0yruls;l`t8Kb<UwgRp|O1<D>N@DV7Bx{Tfnxgjl2b6bBRGX9gH?)EXe~>Oo9z5;I8ZB6a)Ae{;4}QY#xsKBqQ~GVeN|6hc$%$B>fS&hc>%hBTgx2e06alEafl>r+WT_aO%!w1`O*j0g94+dE9Nf}y0xZX|vZ0=`$3u+<}gKN+N2+YVA{A6TZFrJ4ja=AEVAe3j0po?4kP)!XaB>FC#S9)EmZKE75(Spv$_ZFs~*<U2JOjRm;|NTJ1`udUB1gYP>Ts(_i;-xu`vN8GYI`UnHc7A>=03ChHLL4ner@bWP{q3eg052Rru@S`u8<uJlP-pI?RPqHgvXzIdA)<FdYFSAAd%-E6J#G&Rp8;r{J;rsHL``T*SdG2)tsNu9vM!90%tT(HbyI_O2$wI=9vX7f9EtdvjlyK6!QS*pvM8uB^vGK6HVNWltF)lb!p{Be5b~IKi>q&2qVNgEI0<n&VAMAiHAa8n{)9q=sgC~S8G2#Lv0pW{<$|W-zU6T?^`)hzZz@`_J%3bOWi_id<V<4diMQQPcHj22Z0NM~<HH$=4Y(y&j@aAQ^@?`>Aqz;gnL|re}k{;&W7uxX_Uy$JXCn<k?8?oCjEY@a3{dIV@=?Jat79y{;>WAak=Ue2nwHjtC$2tPlNjYQQiWkXyEg$@p4O1J9Sf%ne1`4F*9%IIsZrra%!8k777l#BqfDTx@p`Bw1+>hHysF_4jD>&OT>H)5vdcwgan8T9cBcPQpP&l;DeVM(#33EPgaU4(`)W4E1ts_8FsS4f$4l5y4WQ+P1`l@}ME7+Y}Y$<taAPcG!(}~QVuZ?|l_JSe3d<rhE5l^L29Ld@PCuiqiBx4`<{=k&k(iKjv<?L1UmhZPlpM;z_7nN&B6Xc<<ZqU<cavtK>c(@xRyc?)w^@mf}E@3VXO#epYC&MX4y<6=Jk(!!ApuWmx^hIFqoq<b7%Bwc%3c4ft(iAIo1-63aKb*!w_grB84G|0!bJv^td>4Q360HAXp_N@5O?QNW(@WA3604T76Jr&if=p0J8g?1gl(vbFSn@tl@ctIxP_b4*!`Ln*>I7kpc8&-0Sc$)S`jpSBEbr8uE(Uh(zCcC?#Ln_>T(qbrq9>6z+#pfDgMoZY$-4u<(zEn8vrj(2TqiW9SB8_-pz)s%6BCk>tiDRdwWeMv0>nAaGL^lOTfP9vv`fRYoZ5&W9fm_N1~BvW_QJ3B73%{#0GLT)lSu<Dch1V5fEjHG)*Z}**|?06vpFL~G?v2|Rm~U-acYUAs@()U2x{Nu*IiK1HtkUBTLPH96;O^Vs~zx2PY~XYmw@oPN$mP}r9CfYxekDyjNV#)Z+Ck)48DDyJ<oIV6^q#NBJ>qB{PL1Z-Je7{KO$f!Eu1{-AW-WFU8?}mplyA0A|hK15sDXWJZ4!O0x=A~bC=O1)c&BRLo+C~As+3|TgzzAjdOSB+Xi~A7~s#r7L2e_qnra#4oy4NOb}1s8#ww*99(}2nq5KO{uEFeB@-Yl8^3@L{fFyGh-W}9s1~?&P{--9-I%*?P|b0{1fMWnNt%$FFSsYWZR@k{isM_5ALIY<4e+d|jk<O^eMj8tJ0s%*N3adZaxKW7L{nNR0D2K(z0}x{G&Z!8pH!Y}Xc@+8dH|L=cs1`%&vFze->3IuTLdu>BfoCpWxERJ$P<jjwdwqn@Vldvy)5(BglvnH^u>qwL62c5O3$HW<1x)4F06!+mYiyB)A9!`k4@fZcY?hQWQ-CO>bG@053b7U({K^oW5Kf45(aFsB5?fyp53L4FO`$O!DR1Jrhvm=x|7)Lz+|!yQI8>WrTs$4V2chYf1tyRM{K>aP_n=91T?21zfA>od&>%ux3{Z^=UUnd5p{j>Ro23yc-`O&3>u}Rd#5RdoI#3A`C4O5Wao!O?U=RJn*5&)4E7c4rk00ha%y~R`;Uk`SVfCjg<|GHc9F!Ju?*F1T}x?WxeyT`akvnd499$hS%I@YgAJ5uEK87)M`jZGKVH;x8cDTYoKmVB$1^ziBhnDQy&+8f>9zSSj9v)s5T3}Swj^2<{U!cbn}PGRQHL9-|3s^-w*_&D8xR@h1=Fk;R-uZYRoeXnzi(5gN>6<vFqvd5;MZ-MUF!hxWo<SzFsl`N#cYLAzBO#f=6(p;_I%V?0Z0d?R3>R3%0uyD8xgVb;?f>#-jLaz*8}I9S3bOqCHS-eGYfBqky{3RJ}#r6D78AP_!o~H!gEBwH`i6@iq@UN1d-ai()VJhB(AA`0PaWwiB0eY$9XtQ1yOwvFd3al1KT-+MqIX9S9C*Ax|7rD3>EM>{Z6*hH^xo^_u1IpCE}FRwB8zN6+zb7eDJEz6Hw19RWk!MuJ;^V(4dIsamFA}?RzZ|7`FjG(LEC}s*9M2lar#V#_5-(1eMoVTALiQSY_wf-x$Z;J66Jm(Soarrn^eLxrL4BXz2g?tLar&yC6pwF(>e02*f+k8rRKulG;+~i>){hswi5Z-YF-zD5QgynT-<^v~9?{9smFU",563585),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",53570},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
light.filter={hour=13,rain=rain}applyDay(true)assert(math.abs(light.rain-rain)<.005,"actual weather not applied")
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
guard("pedsindex64",function()
local oldQuality,oldAuto,oldPed,oldEnabled=G.quality,G.automatic,G.pedestrians,flow.enabled
G.automatic=false G.pedestrians=1 flow.enabled=false
local current,checks,totalCalls,totalVisits,totalFull,totalMs,maxLive=nil,0,0,0,0,0,0
local counts={}
G._peds64=function(n,k,ms,selected,budget)
checks+=1 assert(selected<=budget,"crowd budget exceeded")maxLive=math.max(maxLive,selected)
if current then current[#current+1]=ms totalCalls+=1 totalVisits+=k totalFull+=n totalMs+=ms end
end
local spots={{-640,1300,"sixth"},{170,1900,"fifth"},{-2010,2200,"west"},{1840,2600,"third"},{810,4200,"uptown"},{2908,0,"shore"},{-1400,-170,"park"}}
for _,q in ipairs({1,4,1})do
G.quality=q flow.quality=q
for _,p in ipairs(spots)do
place({x=R.origin+p[1],y=0,z=p[2],yaw=0})frames(15,1/30,5)
current={}local beforeVisits,beforeFull=totalVisits,totalFull
for k=1,150 do
local x=R.origin+p[1]+math.floor(k/50)*21 local z=p[2]+math.floor(k/30)*12
crowds({x=x,z=z,speed=k>100 and 170 or 0,yaw=v.yaw or 0,serial=v.serial},1/30,k>100)
if k%30==0 then task.wait()end
end
local c=current current=nil table.sort(c)local sum=0 for _,ms in ipairs(c)do sum+=ms end
assert(#c>=10,"not enough real crowd refreshes")
report("PEDSINDEX64 timing",p[3],"q",q,"calls",#c,"visits",totalVisits-beforeVisits,"full",totalFull-beforeFull,
string.format("mean %.5f ms median %.5f p95 %.5f peak %.5f",sum/#c,c[math.ceil(#c*.5)],c[math.ceil(#c*.95)],c[#c]))
end
end
assert(checks>100 and maxLive>=5,"crowd selection fixture not exercised")
report("PEDSINDEX64 total","calls",totalCalls,"visits",totalVisits,"old full visits",totalFull,
string.format("mean %.5f ms visits saved %.1f%%",totalMs/totalCalls,100*(1-totalVisits/totalFull)),"checks",checks,"max live",maxLive)
G._peds64=nil G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto G.pedestrians=oldPed flow.enabled=oldEnabled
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
