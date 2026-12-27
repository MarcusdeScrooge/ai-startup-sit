local PART={start=true,route=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpwP%40MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2YU*a4fKU>)HB;{m||(qn@_AQZLqK8AfF>N9zfI9A)VvFXX}&X+Z!5=!*?&da%3!|~7_e{JR;97zsZvD=qkH(z3#xgPjBr+NMNvHkh<ijrd~?rs%5+k82!@WKjRqPH>)CMRl!66KjD&g!fG@00$?6z#gyCsf2fLZ2`t1t#~bB%mOEI(tu&6H)A>5JRnv$?YfLC_A6m>I3}-5ngBy>uEYlzhW){H^K?g7!abZ$I&~00E47t1jPrg7h6nohijLedQg|~!}!7jkP-t<P^vxfM+G&Uh6f|mcp--$biSTd1+bA7ASpO3UX+HT)6YX<Nuf${XNQ*Tb~kyq(#i!7N~}EG%ClD<?0Ot2WX_bg**?`yz0cpRz89DBu~+)x`)+57%d@|GQYcDNL{_eq%R?z2hWG08ZebpM2{v@4c5fg|=g!3xCG+J-U$Hf5p6|<)Cp(`X{_xiNna?qH`c15X8eW2CzetLm(p!I(M~$Pj)VOv$vSjLD?-KVpyWB($DPB_f%FAh6eYkJkreJlG;8r;af>Pvr+*j|6OuVfhxj{nP>fWD&8{9Af?X88g(daAj%yosKgAduhC1s}Izy=aP_^+>2vejy3ObIko_^n)unIig3*%p~H+Q5Mm0v%wUA!oXPG?_sXv;n7w`$kWJVq~+qi^}wPKvK*!%S%#`4TqD0WUIKzw(Y+fhiC1;*mmK<5|%(AiDn!oWocPFz)}{A9gtCgywa`b<SKx|1520NWp_EZm|{7i)eCK<h%R;qXoEZ(F92kkXyO<(klrQK{sz%t*@TyT7*N2plvKN<QX#hs>`^+GdRmFM<jHMnm9%r(=}M{8RHT)*QFFxr*GjOBL}`~~=5loou>7o>OL_WuJkt|_=SMLssXlX)$lQIN$&jE#zG?*lNC7PvMnE=hxYs#>WZbx5BSz~BDYNG|kjz54`cCXgqKO*AP`In%G}1{q)Lz!T70+(PJTrn~1c6PK?eK~|DhGdJ`U64HXJ=Tp^xChWlZ;J3u+!c3>Roo40`hQz<g0^CP}Z3sP$+vk+loJX*ZTEny%t|xy;6EB_UQlBn0hs1T3zGY-Fqvxb!BS|AVI(c=VOF(;)DU48Kz_afFL;Oc0Z}@<zgjFYM#vXu)m%5X!TAOz=#d9gRlPKaXq}utvG+Jnt~mQ>+a+%HTT;}yKHC*NKUR9zk9}V=0Nbf&fjTktG`F4)#|{(-;lY}uQy|M%MvTl{R0smI0idlb9W|cqvnUASlky>yV6@dU#dON!`<s@ZS_3*8eeQ}=T&z(XR348dH65=&aam}uk)(sy}HioYjef5dfIbqX|-2VOl|JIR@eCRYmHsk?(wys>3^+Q;|_ndwfn!+yWaiBHfw)Xuj}yi>R8{7(ivj2mcl|z@ZbZk16ivD!I89682cUC<k(8urS&Z)lh~LR5?Y}>gguA(i78<^E5`&uP$UwGFxuJbC{A*@qP>8TfMEb&d&A`AYRQ(kw<wlanKAX%J;9NTh3dJ{ORjkS#TdKqp4gGZ`I%LrrV2$wk=;f0uWhy9Sy3U8C?rZzm9U0G<m2~y9cvVn&?B$b*IG|zx!*ytP^=f0Xhv_Y25T-s`k)tZC%(wh>uhdqXKz>at$#mTd@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngT)&=QiFDpf|cJL1V=pL8KzESU*()rN_~!hjIZa$Yo}aprKYeXH^8X5=sZ^P}F1Vi7}LFRbBc?ESF%;!MZ!rmdD{JiDo!u2$FgJ*sCeC!_sV4X5K+PNvst`X2vpH`npZj<a9K)n6HWH8zvI^ZF~>qPwqkk6}syS_$NGH@0f>^>pS*$QC~}Jo9bAwfN9%G+KL|@8*Ap@7t-dCxhpCUX8BzC*^FsT6^(q9q(s1wf9{&>8&v8d`@B*huMH_3|N7AWI4a*O?x|+9gAm;-dJ2K_EU>L|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV$QrgZ>Szm%Q0#vt(wbin+(mN?h5SkqinC?oMxWL|Cx6Cr}u0;sgREC=xIr1%3P)YsYE*7*_TP1PYjz*EA7PvR8(Q)KaaxOR?^B?E;iBtaR7OF(U#106<UxlRy9%77z%;;b1@>5h&C21F~@y1_s>l#fHB|0EJ^sfJFKv!Uc9#WR;nd65cs_p=$_#y<QhusdvQ|g{=on7x@6Bn!dx0{1LCE3|acnrVKIpdQ%j%%_*I#6}I>v=wxQ#f@4sfgil=^b$O}-EAzl(Edjj1dU~ns=QzAD?Lh?Ej1sX)N{RFwfr7np<MKP*zRR9{k6L-5=_?5VLqL|Rov{aW*qu9)3PhUro;WMQ2WD`KNptf^oG18u0jJn|ZwPAH6-4dfA*N<WXQ-7KQ0m_lrH>Vbiw_#Q9f>?62wuJd+NR4Ehh~*u3oV+@iMAIOr<|K!5nFceDG5}#A;TgBGn*~c_K&Xt)t+O^^~wFEPq1iFk7NDa@;vtl!!a{csHvz+hU2MD&@1Q9T%uG)jiSV+NL9()-4sv2#H|BfErpO6na&UzFz$v;RmxdjzT}jo8~rL>168==H&-o!d`~Ccc5j!FU3frcAd9&RJ^KK`_5J#Vbr-qI(X8cYZzZdF4f>#k5+EvY|NN>;Y}8o^Nx*R@ZXi|ZP&~LnMsHxWP_&Ht?l&rjLHy(FEF=wC;qIi#6oi6@?8|`gTb(UtuzzH}oLzWAzg}UvG=bPVj+#Ce?jnv+79^CIh9eEJmh8KpW>e5}9I-8lfR(@}b9nbM&3@^qGjzy8$cHN`Hbq_JI{@so1q7ZaHNjLYTgsBT<+GAPa#HI$XcCx{?!~_9Xkr)~*Baq@Z|VuBTuHmA8wvj?AMV6Kc(vgbq@^=ZCP-X>DEt>vfX~54S~?Ydi!->HZVHTYMxXj8mNUJlDu^cP(%aotYdGd%>S0B7xr2Q3Y`>2SE4uj@o#_PZa(L7xq1*J6uhJog`&6E?gK}NpxQvKGyOk-iBxlUF>ewzy7rer$%fBCQb96SZ(3xifO}-NVJ*yY5LKt=&Tt<2Q=KdEWn>+c0<^BSj5NFN>0jaqXqUXY9Ul1vBkI;|fS~)b@n+AcF!{dmx$5AU#D1<baHt<V$vxFzfgQJu5{vZjB>BMZ^&v0`ouxIYr^KC19Afc51Ua@hj59uX{l?IJi!g4{RZ4V;~c;6179yz)K{M~8=74(#Q3XRV`BW4w+(El`%03Uclv8OU4k@vo-TqnkZX((?UM04@1cek#7^do#dh9+`J7fiE@2%{Cv`vqb`KA-gv7RsTy*gOcioy!Qt$Raw2`Dt;7dPd^}>`#FHeH}8*^s>rD933&(G*-c9@IQQqIIu?(y(i|?mfr3V^_t4{p(SEIr@}xieZZs{P*|tM_Y0Dz2SfBbfwta{LOvU5y}2H@bf)@CZ=xfz$g7uWkjOKmE?E98*dCk0B1BbVd7CU6S}!#`MkGhWr>$E=SWxM^Q@mqH76j@=1G?=9b9~vjo-cE44?y(HmA!7Gp1FTuM#<uo`SF5-@Hn~I=~I&K3DR>1kX@f2ojqzmPP^BFx_@*IFG6&(4UXOKL|Z269UGAtez3rkn%coR%(~Z0H6d{L?VS*QJ6}mni4qhC{M&Q~vycOrWK$H9gLkgM8+;y=Q<Y~lj+z3-U*??dN-rgQP;1*doq6Y@)L^~+ai%l8@g0oBKH76n?C+I4rKW&w&b~xCzV+a}zH+xls9aU<g-2?^G!~VT*RTfJexnn?WMH@2tk|PLZ1Er{nbzrm`Thxqgf0sE^AUVoY>v;lcVt0y(|g}EM_r=fgP!P=1A1USO;`blc>TK|*G4zQXane+riAzIM%uuej||-EZ#`~*wLgtghvkGG%!$!Mh3yl^uj)NW^Jf<EiAUTjOAOr@(O`g$7x$`YEE7weX4Bs116Z_O!}KMZMC3E#b>C)71S_FZ1bHYC_6%uTITD~SFN72%KE_>NAMkdVA<)e=myfbl(=4sn_B9n{igshw+E6F<c}hl1!gCioLh)L(?<v9=d!c##$dPPuL$Q`OU4LA~djT>={Ve(_hP@wZ*zJ_3r~Y}IZ=4|fk~5kcY9aSwGU<ud^BN-S8l(O8`+P3)Q57?Yq^jy5MhA_n2<);7?R>x*9gjQR*D2`mZMpFFK+WV%r<H)5>T%DUKkr*$gmaAh`bXu0mO^av7mth$ql6dBgO+>?<8z1)L+j1yKMVCGQlJpX6f>ENh+~aFz{9z6a1GsutQ(Lb!xfzhC?qWzON<dBEW`{5&y#TD?|VwD^OUnIX)Xn!hbeqQ+q9e#+I<c>F3;^c@-$|cL0^A<nPUHk76C1{i{J=vciMfpi6P=~Tw(k47wS|R@tY>=(^xu-8dcy4*03;bv!YT&22$a3EU{-E&0{#(1A80l144qaEDCK>s%(wozhp#dS|Hmm462wkg#f>YbRm;6h_`i*5pb{R_wLQLrJV39T`A==ae|gp{1>o|V_4t?KKU=$&drsfKdbrbSfWtq4EJ~4swfWcrmO*Pik7HHD@u8;_!ulPwJ*}HhSi-?42eh9Jg~(%+Q%t+^k^!DNOc+Mh@uxs)}2D0wLW!yxcgR&BZ}cMGxbAO*r%%|nrYGBcBqjt^!pX}nb6HD{Z>#wH|v=@{XqS6BB2AlejzeV1x`o8(C3z4xRbvL<>~8zKPD-<`V8jn-;i^CQe%kh92hvfM-@|HFQqkPr@*c|;~hPbj9|OwJ27<L$6~kykfUa%ffSEzu^GKgm)~lh0chf-W_=UGuT@W&5keoZVkXn$F@`uSZ>ra*ELCHnTU@M$RKLMQI0A+wB=rl+Rc0+zvQ7G}<LgXHP55knQzSvmxh(PTXNj%Cw^?0w`y#|b2X69(tZb+B*0VG+L0Duu#R`la8;3TT{f`~Zi#-un?M4TttE||hmpX&xjSgkuPeG)-1biD;zDaqkM<)Imjy+`^chs0lzk;<;u=(c%AQ<6_51&Nz6bMDI!<DfLs7uwhhk)N1fE-o?^<t+F0?Ek)A~I@1SMBz;M&!^E@jgmTXg*8^OP)){9y$`0LO0S-257@>*Pf2(y|9u-K4_R~S^fS?QxO@(HVK}`$4tnfvAi~5i<vYQYof~Hlhu0W9=ho?+Vy<KelZ($Y)K`$j+-OCU%_-1u3UL)Gg$Z&F!KRRje73@(;(DXhSCV(Ax^cvlM?=dQKiR`RC!EOwSr?XfR2>56V>Xn9ZjD11aOa@Il7b4S^i!G-Ci|XQZ7vBF#sr#gAz{cZ6`p3{6BbMvCvZSeGF#<C{8$au1N6UyrS1bfcT-R!in-agK7n7Pfe9|_NdqJU8jAnWp?A<xA)&vaMUi3?F0IW!0v=3&5|`YpVtkcclsN<*8!*n{nmsVI8~x4W?L$wh6GXQl6j6}OK~*l<kZa=(k@5-&8bUln3<{r#6QRxXqOG}k)Ga{WR#&hbD*x1*Lw@=4T2H{_8`ReKtE)=V3i(ga+zs$y+q6z-oO2QwsYgpg;FSMCNK}7q2MrFJB6+oh^{)U;4oyxkRscXt{7cZMjqPVJ`rv5UL7Mk+xa7bb#@#G2L}!Mn*}q*)2YOgi!gB9zLSLZ4fZ^7DdZho9WXa(Zyrg5Pz3PPKpqh8ZZ;yW#5(RD=4#nG;O2`(PF*K;%dHHL$jtJgUH{Ak7C-H4{&KKiT$tTeVWghV<g7azzWzTbsdL)S)cs}yZ?b`O4x5eTC{V`1Yndhx<K@#JgrxNT(N`(Id!eBt%%IFU9gqP`(V~YKD;4Ko$>&lZo966AmztECH<L0GYx_*`$%!K<;_>|uoLUa&V^)V>TT0=jrnaWB6vTRKDTtCxj9f42y0)zwmU`yT<}cd$<kXG7<@y0{T$BR6bvwSH(xI+>M6hR5AkfXppE-6-gqV=W$P#LGATbjP<RfdZi2N5Iu<t{o`xKx<qcw+T8geHE8@*2u<iHiwP(WFl4LbiC+c!_Jd&K-Poyvv&e!|3f&4)bQ8gA>ac~B}~eS#$UJpweE8^Ax}HIPj3*7i|J#sFEs8sGh>(=ovS5uD0Y5}W~oZGl{xbMv4ZlVUg|AixJn2cEG&)5XymedY&n`qh6AKs&E5#WSpjKM<B;?*qi)|6c%Vu}Q_`{Q3Q;So$<3lxhm%RqxThRYZU_6YDFBi5k_u`$Neg3i(4>nkNb~zNbz64>Kd-fa>Lnd3qG(4YaOUgp`r-36fQS3*T#;B@4*L4U0{<$?I^7(uevv%NSa2IA@1vbL>D2{P{|sKq$A?)Es1?Hw=Yal}szHmCx|p{Ws{piaJ)RHi~C;VgcehSNOz<ujF6|uI1t8T3=Fgk8$xUj$KNTDdNqHM5L4aO#r2T6a$t~HI_erfMO=|yUy_WAW5h9o+K}+H_1((ueV<r_m^bOl?BFXSm%S<e`uup+MLBl4p~-NKq_epYC#~sD{39S0Yv^n4!P{pkBiQ$tL~IgDe+2&Jr*16qzN`yOe%wG<U$aa;QH`!#}AuW`KNgRt0vyE5=B-XXHuTrF$C;mufyY7EZ@)(^Z2psQJ>FHOg%E-A>o1iqJ#!!r&Nk^7Jwq)rxjbo)l6LVanh*>hspQjZ0BcdO=->5X=Fe|rh{<q>&Wb)aLP0H!eo%}41H6qgNU~lP+l9{vq?zbl~+1lH)ODV_WdWHi<MWGOeFfDaCdy8s+~M^Mb_DW^XFTFxfA_}3Pq3+lB4b-Aq78#?2%(J1-9O%fNc=1^mb=1aNI{*(`Mwl*lBF^XSO@lY4(3c5pJ^RQ*RTUs%R4{*?bdCCo|m#M5wENdmeRBwh8?CGoL(|>X(or!NA!X0v?~eA%V*i67~U|&Cx*DrFQEm@Vrv2U^p#`xGdub3zt*|8$pKT!Y3v)QhFG$i6fRMJJ}k9oMQJ!Czy;6G>H(i1bpbCBQ@BZs2|!itZ_^%6(YQSA1-WeqiO2}Z(ciS5|E(*VvqI~Gd=eSSxo|MpbobG_TI3YCquTsSmYf2MbNq+>N{LjN#UFnFl5@qDKP8}^LmWjW=hqSgnusIMFzY&k%Ij1(>doh2b;fPD}+E(#Fs-WOPuMhKz_Sc0<X?;c}zekZkEf-K2i0`jA>bPB{~OLxe!IK0e0wJAbi#y8PEY$ST5*GE;3RRR~B}gNbcjP%7SYHH(hutdXwyrzjex-hSj=N6UO`P+@TEt)qeSD0K}va-^i@AFkcD)iDIQ4=9TpN31p@Y3T6cK`Vi><V3SF4R)Ovp{dAosa_v6rSg!qim%^B}BF2woVt5+Up~-&$iXpd+5sH6S?={aQG2~Yo55bNI`wl*0rjoBmRJR4AqBz9j-iQzlvt)xy3w`%R3V)5~xkM~XjGF*R6-H@pOxf{2#)$kX{E5B(SY6+q1zUu_Eak26i>p&aa#k6urBw5*QWVuTwvC7hpOo-5)7VG^0nz|PW$dTDt}$U>FZ|jpG-go>7YoWIRMEd@7K4hM8vJ+TB}+-wUfFAGg_JW#1lf?<C}5nL<PSoruYHfq8p|*SLtl7};b~I-mKE{PlUdkt&u}HfW!7+or31IdIO1ePa}>`-#5nY$onR;dLbX}{zA=`GNJ<_sXz7>#Er|diR>j<j%|bs5FQeeh3P@Lrf4?$@0f-XGC)L^NlcRSGs0<nOTDRW8DJcCFO0>Mqtzz%91I((6#}AA)3cX^9#pJMvv65a3HS>WBm06g1mnp(0UQ|SBb!KdwXz^QDi~tJVh9-)o>q-I;poGQ_NT&7?PI3D8lT0lyQ8p1GJwXXHK8mjLECc<16Gt;B50|Bw%qIC=pU<5yOxxVI3^Frc7=frn6i?Kx9(*;yi$ITN9R}+;&4(Z9mLEOB*gYYG%=mf>g}#`0fK?<OW5mrXBJA7xUwrfDSq(4&G)uYuFP=G7zo{=pp2-bF=h0(=cEvE%vhq=(t++PHjV%dbc6;|dNrS-{=lWS>Y8hV9MP~16D+=?}vj<YE;q8_2CA$OnEi&I*EW``7KbgsNsd9#-wa0}6aL<f!f=McstTg6&-p369wM3fqq4jh&Y2bbKk;H1NvtP>c%5qZ?l3cpPtkAMcwtgC~if*nTuP@waM8*_O>no$jtcSKaJ2iuC#rP{;AXY00EC@KLk+cCWbXcpEc3-^PDBu?Wcz%x>2i{9V^p!7&v8jCF8f_X9<2<<3kGY|&lkJwgr~amhOY|T0t{XETvMXuTe?KYa1TaPV983!DZg*_LJwU+|A;ocU2yUN_7%EaIO>~R!ymWmdI+RLAdSf_2RAA3Eb%v7$AP^sR8SdPHey{ISs%z>V6h#)XUN7i!-n^y)aSjYXcJii3^}S(yMWYmPg0;^y0O&h8Mi7A0G4(GJs2jTM0;a1q9$SG~Dsvnz(XR9|j)yEF70L<<$iO<w_9@<3`6~x_7hRuR#BF`gEBBCZ1-BZMJbIuk2qvEK(h}>Y14q_myG8#?cFF$*8)R7~MwXG#mze2Z8f3WOuW%+WA^2aIE9vJELx)>T)baWxg&E?Ss!EEQIZ1(AAr9q+`X5##oNo}-F9Uc`hKmaZ5Jd0+r%8`1;)#QAB!YC!sEI24!4|$eK%MH^w?1HTK$H8J?R;+C9Vq>#62$C8+mEq$k+y)cWh9&51C;Z=tD3xLr^Fx79td-15R_@w8t|tOBCdOc`>h8f)X>o;pvE&Qe36b>@pU*O@Sw{f*_Evz-E+2JAQRAXr13|Guw2tg^K@f$KyO!^)||cDZn6yB>32N3VMc&djR_+nvK6!t9QRhs24aI;@B6%}0&Rf#P%5kbl&b@>Jz9ZK=Z*En2#7Par~mN_o(`giqW^W@sN}L`&pzADD&<1oK<ykuY%~dx+zf2Rn5ZYl2U*yc`o81}>F#2}OE&<dxW}swWpMwct0s)V?+f#%Rz?&i`fV|ISGUf`cz!iyYFq`7K5;MQ0=ktFR8z+gfNaQy@cT&gUv?O5W;VC93MYm-g-ly+V-i0*%rtvKyxG=QpxNNI+jsCCLmOHrDZy-`W94_KlonM)YI;cWT?6Up==TrW`~QK@6|-Q+P5F%ENX=>5-CUAgZ2eLe71&nsI}-^67nZ-3iXMoTnPFGfQ)3W^uGAA&$-E0uRgIKu=(X{hpwlp9#d%51&A=tK0xEKZ*U%gK8p%0vQ?)zCrzW5<{&=V8p_W|Cm|Li732-ngt*cCj1@GauA!OBR+j2~k15{$j)|_J_L0JmreQ7}?ii_KfZDX+2bSmytu45Ha(NgAdB*)muN;U(RGXVW46oQiK3?3mkc6Rth2=r}4*hqQGNGEQxSkygsGh=M8{Qda<^{ZJ^4dzww2MKaIrZ1LPEtvrK7s3Y%YXm{0^pLxYYZxX`n$c;N_}1&s9k35GK~Sh!2;mfFs(CIN2j>kaOA!QX9YrM9Pv%XpM_dAcu&#oIwjXSQuttJKd!3%}8{WLRQTS|bBP5mC<yz%r!M;xEIJ5w!WtA&aKkHA6)B`{h0n(^L^M?>|!Yg5NqjdY0gws%YC#}lp%14k_N8sTG!^Pp)0I^*DeNRQ1Gv-Hrx6vGY6ZMXOo?5HkPGFcJi=tx8MB`igBQ)`Gkyy6j>M}iXPih5W0}l>DhB3DFi7}k%z;*pdTsCv*Y2i>1XkpXcZiaZR8d>zm3c!w(SxM3#cKt)USone`8pP#b;DKzO00*i~a_zWoTtg_3AhIib3irZ0U-&$Vf8PsEOiEw}c`T3Bop40o^^(X4;FcsA9Cn6=d?1s4zvzYr>oF4-vTeylmNoeBO={oY<jNP5&N((&?ZnWu!N>ze5bjULpEkSB5`W_5AM)Z7{jrtl<DiVlCKq;yd_+8K<f+Xr@3j|^BI<&yg^~V2W*ol_Xfr0`$0x)x-O~*h3q@d_^N34TW;M$W>+fzxega&W6G|GrJSX8psdVr!Z!V5boMZR5uf%ew#W_;r;Mt1<_tK8LDO^!e9BDdLqEP^G4H9BpX;UfTVb!RaAkZ#30hK*Ag?QCDZ1TD#aBfpuTBR<4dz~BSpX*VR{a?xuWWblo3HW8BbiUdj1da-wUNji-rp6(g0F9do@{p**b3f}~Ean=>h>9G6__{1(NhgK@;C(lyCZ|Mqhcy<Vdc}}q;8w57(}*C+ya@~~!~m^Bo}_Ix?z&=jJH0GoU^dNG2;(phZI*Bn)Rr7}`<I<RweEaB|1M*cU^1p*v5}yHv8ER42!AwgH9l5CNpMC;QYRiOB!>|m-qSWhuAyMPp**x|M>@=U=){)@R}WZIB7vXMOgP$8EAr<-Bn``e`^Sa1qXNB=OciZ(qpXc9Bt+vqMic=f?l2~*zyVRn^efVulpY@C`S(Xtf0zo(DjjLkE4r1QrAxEo))n@<YR01jk+~vRKWd%8iU%e&+>a(wKY4-)uufbDg7mm<_~0E$Cq8}pvpS%#YeE1?cadV^m+uJN&-V49Zo=nbg|1su$qR%#Zt;Vk@Yvon_@-%%2jocQTLNblrJxogHGL*d5k!n&r~LQu<Cd!ktWB>>6L;Z$tn1r#cT91g-v0F=?Ire~dMY0~%e%L+k;=x4qDzEoX?q|vu69A=?HS1cS5Iv0-M*}thWnIQ*dd>WHb4IB*c%hEwQj$al(^V_Q}qqbyfO^^d+==5AqeA)3%6j-3!2aXHxCs36%jci%F&qsc%1oH91Q}%-UP0jJ{=LEC7=KSS5dz;#1l9_*4Wv`(q%nM@e+Z~n#q^)_P`}Gz68RjWw1Vw;_227>Z<u(m<Rf^N|JTBuB{w0GaY+HiP?U9eM71zeH6BH9c-<FKVJGQ9yo+5DM+7!*aY`UD4}85Z5N-lM6srD@$zgEEB7~l2Gs{)C8yr1#PhuS0(1E%-oqYkxilNcI3dF7fwePN6}q%>16CbQ{9+J|GeW1ZrJrgtsS&(rKsDs{E;*(JsYdL&9GWxcM!vP3A`yI;8%2)%2%7GN$5FT0DD&fEWz|{x(5PWf`?tz^py~XdG8(BS4z4R&h|qY%{K)ZLXjVz>pRJPNA6zA4wFS5w(P2rW3ZNeW*OhP`23MB&Ze{Zhz6AdTdPOR_jq_04I#_p7OT+-Ye6Oo>$=4xEBKxu*Ad(}HCuIQmPAtcp&01mX%$}BP7cS1mGxdA#ni9eL6}*>h_o@rA1z#y{Hgg!znR!@97;ExZab(p+9GHAmJN6#?%{8iAPE1^-a>Z)hH@uKRulCOj)#=+Uu%7v-5z|>8LL-K)vy4l;kL(+)?5xo0a5~nnh~sj6l13-BEPR~|uvc5MB^L#UN$BL-Kqx0)siW~31`5qqWcU4FmxKqz)=Y9dXt5~>jngtyS7LR;3+l|y8jxJdzmN!(ATx<xonI)$TLQp1*KblCv_Gmv(r>%Zkp11}2>9)Zx!<V_&!6-E>u6h#2EojBjwmHN{&^?GN>^l(Io}q4f~aQCiqMEenyr!anjd0SN*Rd7gA2D}36vbf?W8Bq0S#>(DUj&BIZ%;M5~;=dLDMkqi&%#bwjYoKJVF#JsJMfQbYlj@$82hFm2O4HmOmwU#;DKW3v=s)h$!t1V{}H_k#T#O5I+IbIy*;UT~WYT$liYEKr{eh-jzkgZ}d8FvpE$HAEr60B|Zo?r|^`mJ?S01k~8rN#L1d<5w57{0avN`{l&hvfCaQsA7aS1!(~1H6r=IO*hNS|)hndbCSKCly-52MQUSeu@@?g+J{agbB(2{xRIAIk5cdRIhHJ!IuEhKkR<;(8;Q06m2Fd^QsF|6Pogzuw+xpMPmVq7gP_`wqw>l4ajIQ`(=|8-L%z6erL*|V%)yiqi%mIK9om&QRGjIUp23K-Q->mbw#Q(h)(mySD;E*v0$||t=ju;)6L%lc#;p!#QlNa0Ti?b2wR+p5-<ipE45ZmvpkDU<u5Bn1&Km1<paue$8{$@B2A641qg3Bf~`yOb=-4<NS*9HBjAzR|zA2^{gFOkX0c*SV!1N>3dri1kZEBHpv#im2JQdxZ|;|UCnvJ2>ylRt}!2(t#2<Kjy5GQE540MX5%C(4w*f)I=-0z;q69Gz)~qt;FN2<OrJseI4Jief6CzqWF-@~5wpdLBygn`pQ)y>G$A1U?)dY@?Y{8yYchd*XGP&(q}2mh0v%#8W2$vJvq4LxOcpZ31Q$C>lv#zwvE6;30F-w3otEAcxiHG@{Wl)}LHsG;(^H+sm>OsC9+wWCVsfhPi{JCnTf*`90($jhW&*OMIh7*%v}z_ntItqhGw~TttVCOaW}*GKsEf(U)+5j&TWL<~oH86!cipQ-q%ctfrqpwCjm>TUv*~4BpAQQ@D2pBF`eK{i`<Fvad<ezh**za5qVEFyGFQ=uf?wgO>4Hv;jJ4uT?RG@LLQ~w&`TJgYx=9!s`FZaDOaz|J6YKhzW?^dZr=a(la(GiZo|LwsH^I?6CvMg6ik^bnO6BJHrb5Wyt&Iv)2JwV6GmWu6#O@`c0@anWYnMPMts#yJ<36LZ|x@h(XQ8w?8lp&1$^?Yb3+w3CJ0?nJwZO3%GJHfh|0x^!;eN+Yp<3#Yi48DL>S)Mxt6FNyAVIa+P(*vIuBqyb?!iVp<knG{zcKvXwf!>Wx;q!Q4!Z!2__d4hUkGkVC1WIQQR`oh0eR5ZITzs!zx7e(*v!W68Ezcjf<b8|l0CTb@gy*_6bxOKnfKjI%!6Z0N-g)K3$=cj|jwvyN?M>K0_nilQDfm}G41r&zDfuMP)Q)^DT|+Pw-Z^lBqN#2RhBOk|*1DEOu_f=cng9Oh+Tb+W}?8FUjyXX!>=Wbkxpp<CC?FgD!%?aDK=GHB?DSo#6n>dmiDILL2`$AF1n*#=~rq!<o>cBgF48QBE>AD-LVR+dk>FIVZHg+*cGyIMZ&YT=sVW@k?WnoDCg0fWD#G}4om*`<DiAs0c1uwzl1$sk_s_95Gf#HoUuC5Og*peH_!49Dn{am&(ac$PR)A(x%yt_#uSpKpUP*$rA{7*4AV##f&kB$SBvDW@Teq+Q_lKA5gWiq&rrej*50&GR72ncHzSEo!UHh$cSO3>r5hC2r9v!56^Z(2|rPXF|VeqQr#q_&dcprstf|N(M11U+?lKsnnee=0b+zP4G=?0oT^_oGmOm%U9H~3n&y!TZHC21k|TIF|qRwU2?K`Gg@<TJQ`gqQesB?_#CI`bS+jW$D<c?BTVM-YHDQOI}>k1X#hN655Np*>CccND(sX7g53(ko0elRt-PGe28j&p{u9DVuCSKVc|X2QM%NSm?j^OZ!cP+Y6pPjB+Ei~kENI5~wskCuy!;7MbMqO7_z2{g!|UemXWPT-dJp!D*2Tp^-*mh%u%f@4%k2CD8ta~8(@Gy{)m80Yz+76uv<?Y3P#BnjZ28ckJ|;Df3qwt9x~J>|BQk~^C$D&RyhBfJ#N0l%J5K+FWQ)fm&*{5tTHLRT9o>!LqSYnG;aZAN`^!BV5%5u)?0F1MgL01sRni9<cdyUDMD)x}R#nz0A2EA|M`nHv9y_eN3s_S>_M&isX_vI4zkSJX-OAW<PC8+V7?@NJY@QSAzy=i63X4G;&?8whL_5IErfsHor<%u_bgFc8d-ht<Pvcg(uL^X%{3~+G&ZWADEEN*o2ZOG+GwCg!e`7)I@rArui!p5gJ{}0yLMeePzJpLWM+wMesHWM=VrZOmtZaDi&@l7YaL0sj0VG@oX<-Yq2Zi%4=NbXyu6ae9{QB9>E(<RiJMx0=62q~Q%vxrp@3}TWELJ;mBhvvXK*4o6j9-b`Zkm{-i{I9%jKz#14kLp0`74k4k};LoQQ=TaWVtdL^<f#<gIIZDE#NXCU)w*vu?Lw5BF{kHy;t8eZmb;~TWyMZoB=h<mUdoTag0>xLQ6ou*u|(c$D{InQl~d0>m@RK;SAbKcq7=pi}pgVT%0T51=)-KxAz|8$a?XnswtNDI(G~2eysQNUchrkZs@&AmySca^q8MlGx<XJ1Xb&4g*o|h*6A+$tZ0E%6I#lJ|AG_aME`v3H-RO-i6=k<J2#7@(-%rskda%dVU?2u;lKnPw*DuHk@u!Rk4mm00FkYJD*{-MD3I%9hAUCZ$JRzB<Rk3L+rItWNwlC)+ZA6B--#snMQTeUeyHioDrT4D4kjnU&*dD_yPX(k1i&}6TI%X4NE#(v2^>S*bhb61?Q^x9Ur6JsBY&wNb6g?JQ*%WIa<C5X{kM=zhOjl{pVpIb3rpfYE?PC}Hd3(hao_hF?4f$f4gmZLC*MV#FiOFg8OxJVn^DZF{MJSojZNx671A+zxq4kM!6%Pfjvsy~sAk^<@-Ca=nOB4*Az8Gi{%&m*e3vc80XXG}-|s!Fi069noy&JSZlUCjOd&BXke4K5%%koLy1?^Pd2Ke-2ga_TxwvhRB9jB^GfNom!`&FM+vgV}l6V-@mxROpjEkpu?jMzF$vaLw@QR<M3R#!`)sOaKkV$IEVP{F&Gp-Ka@23SV;!CMz88xNdwLq`BGIuOdb&fpYop5)#76^^L?7!Y63W4=ZuK!BgOGeCR*!q#Q+R_tvp27;MZKLB=7t@SsctGBkda}qP1*J%kE<z$}%ly41q*<D}2@`IPLcfs1%kaZa*2VXcA^iiNfMf@om?3zJ9JCpZ=3WQEW;-*DdpI4ikrK{8LBV^$9~i&YR}&qWwc1b7E=koWd|THHLl-c`aR@JAJ%0dI$jFWT(0m=8Q(Xg{;WaDfjL+fP@c0uA2aTSYhcFZBI2RgS-atK&f#gn4FL0iaoXtPnAB;1e0~KKl)2bczK%o2*QJ9xpuLr^npdeHsCzVsyNXk-rYsKVT9EizuuevIXGEXA<H*_jPj(vpzkSfYOHyVtVS&fnd`yAdTVDJE+Di@NZhU{KjNf}TNoOSsq*ksty--$op&(ygC{q{LIc!xr88@q&pD0ov^f5+cj_Fme0Tn+Luv{YD-(}RSB+yl2pE1|=OPQ^&=P1orXsFf*<Dn5aabc?zTIbeQcOpz*kCcMPY8L?#gLUR_T+N{d4a0g_CTzf0TOVXTRCa1aKZ((khdIT~CD-G-Fhp}=u6CZoBDwN(pE^aD3-x{!B@G0`T1aY&mRBx-+(9+D@VML})(;jrfz|)Ex(v(6Fg-4=p*c4c)Q-lslTYr?SyL~4{IW;T!Or}uq7nC#d)=l`oLRTB380zmIsvC4GJf!~!e}PzlTF=x=Jq~^zE99|C$8jG?6fc3P|LX%o!0z4w>p^vao&TWc+k}DT`t`hEL!ViLC7P7>i5xEfMJk1eWX<feZ$8SJo>OItk1Pd?6#!1T(!ki)&AnN(vCmFga(}@0pjs%CYH8^mbyI7D7<*c+ReYb~kUF)vbZ)@65j`Ya$BqKJk~MD1$D_BmXhe*jH5*BY2+q7Ej0{ZB^Og->XWhZFrvOA|>P;SGVcGwoG+VUw|HTDeecryH5Lln@*18RjRxObcjBXudN~_z4)h>mD_C3GqM~l+J-B^_=-H7?EpZn8xodpjU)00P!C6JTfVw2_40gWgF8n1k$Y#AG!$X&+><Hw7926LzwC%e`MXCmi0Zg4ntV${g0_dg6fcjWE0)y6V6eHM3%;>s<+XYt5da|zd8dq*vDta0Te8Xd*YeqeU~(CTWC0AL;M*qu+rE$Km6znffPtcx&eO$Gwv*FvkaUri<tvWvmd^tkJgIu;s&l{JFJop>Cb%*fyT;s^$7VKZXHUz-aVAmb1m#&XziF5I~$qi|}AMqvKVEwY2|!N<cgHQ7BK=b?Y~>vAY<Tk7AmR_exzu{ee?6u@pz+|lt~;XPH_xwz;X#K6~0kA15_Hp;{3b(;K43|8f2SMjl3Y`O*AH3g?PC+cMOqOn=0n1vPbIqOaa{M;4ezlDfghX|1DM@s`1P&cfUwFo;Tw;u&kA=ha%XFPw}n^ac4@(toEj)h-wGeaM1)Nd0ltK7T*Cvz33)5t7B0mEyPMDbRf32cEs;WRugl^`zx8sxw-0l=4Bc!w*0NYIXJHuhdwWdvCi{vjGBo?K6-^C<`rc_wT8wza3sypdI-&=N4$m8iUx!N$GJCd5ZMn%+P;>j(CnP6@dGG#;f{5aexueS2L(j!925*pxdwbUAZ5Eb(qVR5poJ)GsHnc)bkyx^EmfW`6=L9^2YT1H*KCnTK0&25o11gir|rp1;`c!UYug%FqMh%|O)%IcW&z8X~%GiF@Cdsk!Rnxj@QZ4jv$N!&JSSDr{G8-1L}<%b=C?e$977YZ}5qJfO(K@kk>{pHxM<45+A9wg+$+=B*KA<7OMvmDI8|8p%@hs-fA#l)*BwpGPWx>DgO0?s>6w%KZlxjsT5@JF~P^Dfp~@Y;mv(6F*Q83Wp)SqZI|IlXS_!dLwe8ml4bVegm;F&%0gN!-db6TXFId7VK`jh@i#1pbjQV@x#e5kd9BbO2P%)=Kzk%mZs>MW~J>JYAR+Z5jk}^yvQ81Jhp!RYGFtu85L58aX#i=H0mo!69<ni>r37@u83I?VeSH&s=ig$olL77yzN-qU0)_e`;!0i#{g^dr+F3bISxNWQ8~pnnF3DwUw+U+1^_be>TZ-1#VjA>A0AO;{^WXi!fEf{r<*{zsS^tA&w&$ZRi)+jAZf+;6Vd@!YC<F>g8DA@eil6A<Mx%)Z?xGaO$xiw+9G$vuj=W<8<`hw9Cnv#mJl<W3Em4T<&Na8Diz|i*e3G5{40Mae#%gxGLe3QNsN&#5P3mSfr%#p3rT9k(i!3^SICIwe;pE3CWf^RtHW0UO8G!D6|02!y{r<5t4iHLjmnC9N?>wBFsGh&fn2!07KGd-^qQ37he=Y}LXiN6+IAsNR3{)199CSbOK|30fwq8j7fj*tuh}~rdjAb=(B*M?-#A19dfRU;C#w{Fd~x*)-!fzvb+IHh!VqxeUD7*^ZS81S*J?I`LYp}Unm-ZY>7y^Z=2nq=vu2jh>RQ85^2(+icfXjI%`9jKgqs!Q`X^P{zB8o59#6U=>g#xUnc!$3M74=r0}Ma_SU0P)7*JNzkJCPc_aXVfNjoZRccN*dB>FCk+NGn5P5yb}k|Ixoku@@<yVSm?7pJVgtsI6gtxzK|Bfx@CpK|!d1A-7`eh=P~$vR5I^h&-6;tr+wR8weD@JzD&qZ1o}R)vlVW!_(b!b)Tf2WzVb8U*CX56+OD2pi%YNaXEt5zFdRtC<uWQ1iK)+j{HDmO}wO`AVKTx&Mg8$ZI99P-n~G<@j`$_Ufnhhtl4)Y;Qx5J3sonaOtnQmxo<Rohbr{dtL0FZd6`rOmTO@T~g_^0{0-n6Ag4-WWX9N9kMmXHr`=*5A<<(2&gZefx|PwdDXY+mw&-&lDj*s#2BvX&u1ujjbSseRFo22J_@rMt@k6s!cMAG5na(z6U$EF-j|T_sv#O@*XUq8dCeCLYfk5bR(?@-CHwoEJTB5n=2R5G#zrE!pmk^$6ge`&auqCaAO@i;`<NdUKE>QUohLU$y>|mPZr7tPht9s>XPCYo5~vG+KPh#O^LoHRL@y)gSRRJ<+vF)?(E-jv)YGC#lbBDz;ZbUbn=X%a6K(8y>7Vph%79RFbXD(>FayI``ADQ}ph-Xl^#N<X(DF^ZLOKE!1{sNsKHo(eV(k9*KX!Dr*WA&6mEm3m`5-ns$Ab^}PBB^F#`pDFXwQ^1Igk|vN1$6Z^6OZzxb&Y5i~dG#6B+ezx`9Hr^aF&v-GcY5GIlhBj|9iG<FMwE^f1<LShSMQj)dON5~Hzu`8|@bE*m7$v3%$qK!&b9Oqn8JhGe$I?e^FCq<%__&m{`6aY;aafZkiJ4B>nIrAF*k#>eW%5CR)Gj(VV2M~;mQA%S4@@X(5fv$!trQzfP*3*+oc=iKU-11^iGLo;hQH3*mP?2J>dBesS`{a-aY@irhmUss6AAo_<EKZ}T{P#*I8!O|5GD5HJ^JxK%kLRy36S>jI1^((GbvBwSx>9QV}97ln?<LuRk@f8EPCd5vY9q4Vxg0|o+l9=?qU5)Sm(N-alY*kG`MZpj=zY0pB%)Ne(4#h;ArWR<XcFeQMD0BcEq{rrMuYQJ}nGM83KYM>6-JLggrwuAsSO*<q%E{X=Ry$ElYOcw_0QtNHY&H<}*~bdIgdrw@{D`?vVt0!5<|!}!BTM|<MStMZ=gx{r7?@_1vRSaY^ZCUSup%yAm?FnR*a|A1K6Z)&gN2y+E@MxIyE9Xc;sn|?x{z_UEnvqb;5<zxzqGbA18j)OR-wgW!gPeteV0&WnyNE9Ku(o*k~Z1oFrw{aFPfKu7AMuL11^#j$()h%rcdwofYDJyWU9F^-4(9;oI8T`Xlw@!?*&Vt!T4!qSNz1w;1{xpd(F4NxEa~<aRmhaU{QRlHi;R*sbOA5Wp6^nr+}7l5{*|zMWJ#Q*7W2XrX@fu{qcbgBPt+QJ?@&kn717Gr$Z9hxCga5$p@hda}3MHGLPEwFGk4kxP3Sqf+pWaXS4QhP9m@^HIlv*^i7`^8S6v|qpvumN^ZGBv5g$oq*GK_LOG#Pt1)k~c2-6zbQ`y%{EBFcW}x?xL;<!93J<Eugr>zy2}f81$2AuW*G_%G<c9~Q#7xlWXD%j!B;QIsW$@fy6y&9bxrsCeJ4pAMN*#t<b)jVatV;qThf#+fB3w2)GWnl`0K}F>8;KnK2+D+U+0W>(NK&*%314Y$aU!q6+06lhreP>F6F2;}glUCbair8ca^szKd0Qoa-)_}NaB;Y~oy&5Lt4w<u$-!tyGHrx%1@#mtQ0^)`kcj>FKUk?56icOVj}#Hj^oPUy=9muI1ik@Tum=7j=~Z;4gXLBqBSBJ2Kkq}BScm&XV|*1)B(*+^6e&WKx&Z*dtr53c#QOF-Zx~d#+&mGNY$>1;eP$z-e>1wRO2H8IISMz{k}Y<*qs67#FUVHX%h!rP-P2(Uf7}ct>o4U76z5XW?(6r6E^Vt`D*VBcK)F4X#v_e5&F83z?OXkj?NXqmWCyfd!0Uv{{Wk06;ziYMA!#R+hi}6Yg)M|H7vy~^Fb2_pjnOnfc0}xwpB%^21GHWo*LedR5SY_LCD0#gE8!sN^94G4OauiHH4AC@nNuMknJr|A5LvzqXC`0P<tCDH8bMIF<ENCROD)pQt3nR}I730_Zq|%_z~-j1b-YGNTA-4AEI>&TqbwtT<XBMaQ<B21g>#J3kR*!bLKa^X!ZV7hj?!{31m7dgPsgs+2E<$e3V&D@Iv|nL0RW7iI)m1Q5k%kw+^C1u*Gc*BfB6rECfMd5&esYpJ)s!oGAU(BDW%9SH?{2>ZFK-tS6~7{0Yd?20cyFkW2kK#+i1UQ=!_$`=B?9<kKsStb_;rE1o_WEr>wCV-We|=TAZ(frOacg;LRJ??&WOeEn^9?5kxN##vILSIP20;7OGC=!9e`lZ{ES(>vFvTOy2WDg}%$-B(Lr^W5-}zsL5XCu|DI%Ug++L8c&1S1YJ~LZJcS2^7h8=XOCXZ>1DPplwfJM?l2(A;-Q$s{E)L5FvD>T?S<WObD?`@zpf0|?6r30%x-pnopP>*b%1Y(F`@EIupZ=aAm?kWMuwY^`2mwf$om~q!?*69as>-i%B{lPc8&4XVlSDh#%8-6TPX4^WHCZ4%hSa-`>MFDpL1CA?=WhH<c8t)nx<9g5VBVu?8dsOstJrH(Mis$`VK0C@wxdK)5z}~8~C8+abr=#4x6!8jE+X{sQqnUzIDFYXj;_C*-Cw*L?ZRJbf%FG+iqG}oyOLxJgw6KO`v7~WO?-%ie`Ep<gStg0Rhnfz<`9QEL8c_!gK)x!UnlDQ^vmSYbB0VK#XPUv`&YU<kxM>kO#>$p|}I?vn1oCWb(e)v0_9d&tUah>6W)2cho$U|LMDX?$CW1x^>^D(S2u(8oe8Qo-8`Zx>9ds)=Tv(p%L?^44Ikz<|=cT-80&0c%#X$pNPtP_r~g2S4q-Swa4FOZwj3?%{X*+7Y4`rDE0W7me|!z%QHByS&#4eT%SADH?K8ELj$>YVzopbH#>0+TVYqoW@hX2H8vTWXQ=s2_I~+QUF^+9Zx6bL)A(ySz)9ph$>}v0Ce-UBCU>^^TO{|zseNDnEo0caC+Lk^_bp1rDdecDVgC%TXr_|?tMIMzYP5|q`S>M^{{az$txwyU-5d1QpW3i7tPsVpZG_SC!3ZUbuFsplyXDg#)^Aa5aa#dGh3*^nf3pV}SFcsb;;N9fk2ffmClbb07C;Sz!GTe2$>rg|@O(lW06LuTkV1l=``w*(TPsqu3U6@#S?Ts$N=ka@Tz1-)YZ&*tA4RILIJ{sHVse4v-~O%XZe1ZLMF0mAkKuy>gUCp0jL~^>-ReH(MrXBBV0-EwyXJR6Bn60R0E!kLQWS+P_nQ&Ek2l_S?GSC7zb|XWwSafg-KTTL3JP=W`&Qp-G6xh)`|Yod1(c{-izyFvz&ZB70ZEnN0dv4E2bS%tGcb_A)UzMIj1WQ$a}R8l<tmIcJ%25>WYlOh5?v2QEb(Hp?7~JQ4Rl13Ce0X+^iD5~^3c5;b7*1WMKTdt(!_dUR8>+kVrpt#Mxy>6i7XQlqnx`c(KQ;GL}_wK?kQ&EB4bP{&vJo+yHbKJU;Mtc|91O#%C9ju$QjPt)sfo7Bm3K?Q<R5JVK2CbQbN}hl#j23=^PpiI2;`vQx|xhG8_domFoe51Ozf09GeacA-ycFeVEh5M92#xGEF(<Rbds7greb^E@^TfluJKtk}492`=HvZZkGR+%+duLQvw8&00SEd983&02qXXyt_=;~#6*(Vht#0CXZ0{j{bMq8?X_Yc<cXMm^Vr%s=eYe|3me>I-<AtW$1FzbHA{*@L?Q6vyg9})@{N;(BoxY&CRg`V2ipeQT_z+$8Hdi=X@hKu$`8gu79}mnQIm%+7KRI^fyal0=xJ|x%F3ojqxjkdlTE@lhf0xba7kSfh*51~AeJKRL$M4C@mLwj;@iB}(yr@+l3ad3K1iewNJls1M}|JKeX@O~5fH{C5sBy$iFEYGeRY>w>B`$>|JQaantu7y>IIPzmSAJ?bDb{=^xOt&=5H6Zt=M$An{tnItfW>8J}Ux20^>jcAQ}>hBO-}NpoVcE`vEn(H?DB*Q8)<<Z6l?JlVFyZLgci;Ld%0LgzOovGp_c5r0+XXJUr!2LLZI^`Vr8Mz_4*uPP_5Q5dUZ&G&qY5Dblor+$pq;ga*@{yfS@9`y8GN%FUK!JItD|OIpdir1a#+ISYT25Ez^!&Rmkg0uRwP3b`WfG2%v;o_gZgKjPC=u6<X$cD1W}SKzP%Kp4i<rv^)#+YHTPNr_Ip#;f!Wj$;gQB3dGJ;-C2aOix$Od6%Tc5HHuG#$jYdV7<h(8j(^gN|)`YIRDio@6YUszm6t%1nP#b1026nzX{fN6Su*Can}ZMA0mf-Qv9(c(F2siDf(#V{i0QAHk>e>q@2i~VQ8IOV>AfbUsAMU=^wD8$XZ;78uofz&Qak^q6=M;1-U8lG8vSVxTgKBfr*GHte842-EU-ZK^y8QBx$+GgJ9Owf2fM|>CH^eyFF2r8HR=krPe&V-C7F43PM>qkuq%d3b6tb?cfS-h0rF`iLvZd7m&9iEg&5((QEWYl(Ty6m5v)EKA7F<C1#m6yb?8Dc}ma0Zhjzbgv4TNIE_xlT2hx~P{@d(>7)suhd@9K6<`$7Z6Sj{7QE>Ezs}+}*FJ+!%8i%Vch@agSijiS-mik|^|1#kU>TwzTE7qmA1Z^xjZx2#`DE)rrWuk|53uWi5m}k{ZeRWPKeEy`T~qRKI{=rhh5quU39jf!+p;=UgpL?Mx4gGe>?0dK@@Q0Y8dxRUP-IIDq1OB*D?VxwjG6&JG#2QeS(j^KGHh8Z>MLQBhb^0|u|t~-zVZ+ql((X#9_BtWfiJo=6A!!mL~K;V?arCbBpa4eUhmobIeTMnU|fRG5Kb(i8o4Sah^ymRI@QGooGy=OlqP!^rhJu?fTbpM!@cAY`5XO6M>5D4!r#?M8fG1hJAOA1AtoGt35Mq!{lk2Y>syrN|N8(hRDC!AJ|qt^|6V)fAsngv511YQ9{4FR<-QAeWVfJ1A))k`ZuqQq-OZhWzndQaI&V{859nJO{ra3P_`Q}ZyD$QOBvh)Yom^8T$WmMu-d(qIT1$2U0TFrcE39q@MR@TOl(D=u2m6iR7GyNHKhjaA_(xPPEfB+5^dYZ`q0V0#*w-nWlLrvJceru+ImZpsZXVy;4U}3fM_$i}II7ytj#tIx)Sk3>;-1RlN;_y4Bp4|=rrkx@WVRljb7~qEb-VROr+#_v6y`o|5ViFugH97Cxpf>ldRh$@Fe|;ZbD>s?R)2G@*?FT{OHF*uSB@kfZZ6E;7YjRV@Y*jS-N(G{ITyNP_#32xT*GV0KYID2WWI;iams30RPb%u36X+91t<!7KR#e&PDhWefI*u&749?0Rr<`Hup4a3B@h+So&QCeb`B-G<lP=We@Wes5YSdHOF6<Ic|Br$y~-=v>)fTL)_N&v?yPQ&mhjuqk_UZ2EJ*J5vf)huSxQ|MX?+&}1Yph^gP>=6fw)Oes=@+%JB^f*8sz!$^S0{%EE-w?kJoEx_De57)xP*sr%?~j{zfmnK|IgI3Yoi}*HaxDUsb6{>abL$CwUsQJjZ{1R1rOfe|H>h9qZU8TB}!INoOp+D;|o_mcC1yyrN(4OEcc~eEYvlXGlu}z1(U(WhZt$7(-D-qT=u(y2L=Da$EIh^_f0#k9e%Q*ZUeQsh^CHxEESK0`4|S2r3Y>?PXA&0&*>1j2!THa>hIMRpyb~a_C3gwmw9OQ~>-<6I|h%$vgTM%E+#l(}Py^s|cfIL~`SMS>;&gHH+Y1Dnk1BE6q=pts?;pvV(%<{io&qB?Iui(pSfNA?mJbn!Rh=zt;7ykWu1AT28bGp4itfF_@QThAY8Q$@otvJ#&;???5d<kd7x{Bjp?qM#649s<pTswzqhVjCVdZMm?E9v{;26ZdH^mhq?nL@UjcniIY~X5it61H3Wv-Lr?^grBZeVR~OG8L;pQP6(lkvk2$XrmBiv$i7R=Ozrwl<^9#C^qB>prLfF+O++ts^=b&0u9Qb?K7mz~)<aX~l!VfSPf?v>3LrzaAMI92DxLK<ifKrDtoswIj|Eck>`xLxz(b#h#P8ij0=L5y<5&Vy8jFi(PBHrviMwzHJ<sC>dSs1(UsN)UpzR=5y(g4@&Blsy7RrtmeZZ^(5SsCZx@3V$+rwbpaFiR=~Tx?0^y+f_bGVXf-lXt}8(y)97P^#I{hx^ljjd+%qCSzoFcjr+|0|LR8s@=(M40%EN`{<Ti%1`qg+!3!6{yp|-<+C5F93f<wa6m<YhHE(ToZ}X(EnNS1L5w=hN{Kwll6o5=+_Eq%eqnh%4_ZZTw?ORG$qp*MF<TQhLCPZ058qLW5wtNy`@T;62w4TVCVF87{fuH$J;U54^SCSA8)W86T?WhXx9xM#W>{|)J&aPt<sbPdcq?k3CX&PXeHnK>5;lHeIFq>1;-rZr-X%4hwHSb7I-er8kEror;6*%y{5jRo>qGU;_42*exm|M|&AM$370e$D)x)3~KogDcQ9=VVyzgZ0=DA^1t4V?c@WhE5LJ=9IPto4SR_)k}I0oQ^5yL`H)rku6DQJ&@DB;5Oh*T;>g8*2TFZp|Y!?F}cmqd<^dYh*yH`o<1LfX9v>(Zh#XZe~+SUnwa&DpVp1Fi0sqTJgaigL4e;M6WAY_xB76-x6~bpAjijJ^*3QY^j7Fw1DFDiC!PPM0K=ex?GSI+n%Ex&Wyu^c-!9>Oq2!F2p+&<5RcB(avR25gwBkj`6(TQI^Y?a0fU!x_C=ANK-Pf>ZI3bkNc8_Uj-)g{T9$lwNA8&gBV(@0RRbCVvh7R@B65qg9v}rCbKtPD##={&a&8llC%;i+OwG0*aX^Vh!BMP?j*O(jS!fks5cVq*ABZv8#>5Ie-A_)8+07s@iYY5g1z10xXy1Iudh8sywaoiRH9w?FknZ56NaCv{Sf1Xmej3NnxZefu1ff;9Q3>XMT9^O>$N1%3?jrYf@J=phu1sT%9$%sJr}O-LBfN!kl1oV1saP?Ru(rjR6O35LQ`Wt)dvLyC}K9?m5QmmCT+E@<NkQ~qyU)#T%2!|>dS(-eOy&>Rp?BBNv7+Al`Q`Jsv1f<yVBnl`5n)3#7aPgy2=hUI!%=VspQv!15yc$tpKUSTCC-dN(@(KKPrh9sd%rXBG;yrl4>Oy#w4kTijvAp)uv3M{^WwA1KGZ4s<vt;XZRuP_=oe2VI_Cvrdm2GOH*Ae`Uodnv%MMAOl7IV*cw$i9v6M<ep{t|(ObXw8Tgmz4AYa6-6=y<L0@&_Ks2gXL_U`kFU8~`tW={PnREK`J)u2ucAMHfat}3_fXbl}J|LFJ>l7?d@oQQ%@<X~W20?N|5WO=uT>-{i3G^ubN*9W1LTVTgW21de>rkboD#C}P{R5osn+G^=?Q|Sl>flS_l#DJFvj#Wvjjv*2mmmMMEp`h1t{yym0K<fGmWFYwxa#smPLSzTHYo51XRz4-UDM>zCJt3~FX%Cp#OHcqhucYw<&3;Hacddvg#@k*2;PFeW%`8^x?f5jg{cFbELKQ@0h_)}dAJR~pOn7k_m;HL-^%{%z&K<o6A!v_Hy+Nlt_0!_qYeI6`7YJ!zFY`jdGQg`?(4o_L&2*T8>{sKobU5B7_I^x_n$Nw+Joa^4E0^4>Z<)Y%z}s@+RD;}av5;isGOF-rJ_-E7$M*A#@&sD<i^F~X;Fb$0fPx#7kVV}q#yz7Ib>f}a2it3%(;#r3=7Q)nS|~m-Q)wzW)UlXah$cRXpJRE%RxJZ(@`pt?fGDtGa|vs>JEY&<@serLOZn-pcZMnoVb7}NS$^BlyCs>VkAXJdmzgoNgE8W4XhkU`U!LX9a!n;LXq#{j8Rk*bDt_aO?paN#rj6Z8!pos?o|XmspRL_cO@@7O;Q}VtV{4=286vCypZU2jeLk+kByI|RRv149zB<H0J+7T$HO$N+^hQ>Wht1w`Y0|z1UR+~b}|v$Fo3HxCXNS|DS0r&dP-+TBGD<$Hg*%jjaWFuncb+^Ux_@Gp4SWzB&dQRypJw_-rN!<PnjNV3;&&=7cBb@-vl?PLExmKU<s$9*|Af3_6d^&+cXhCSt>NLRA2aFRTn2*qC_%j;3$$8p(V<*_Pl|D?h_B-i$)i}rT779iF@vZoG~?$s{`4^T?s$<$qPs=h9XP9yti+i*(!1SE^e_Shjj7Y_Fv0^^{a!;@MiZRly3Z-DF&v&V;l0Zg?lAEp*J7iDPk5`k&e$t4^FaBW#TQUG&x!toW+5QgFw#8YGh0(4tWO2&fzpzhqd;RYDI5^Xrr%Q2@Bvs5pEFN_?d~+Ocgj%dyE0a99X!<$q|(r^gdRysfWR+wgeDqCW>-_wRyL20Wu5$OuBn-?>60b=}H;^;B7SndeI!6)8g@&t8YF0k>=8#eZ6sjS=@{_Hg?x6)^zz-QFx2}v;(Ce6&mo9An!Z<;oqq!X$XFF*^A*J+4Ld4{F#*r3Rk;i;$IFRsdu-v9kvrqjM%&n%S|UM05dA1`G4t?CWdOq>dXk5pP=reMsa>(w3MG^zZFS?<?nLQ@(0*+&}Zr?(pi)Fw7XX<l09`RY$@IzpnS%^4d$`-j6x@Iltw3&*d?ejpDlv=^p4kT!mUm|=f|6KqE~or#J&}+$V|CW@;tvk;%sUbnEm~K<<9~>3b7F-?Z?1O=fBsAyx=dW64#6cBhnY@vM7--ruc)SN0cmnPrx&%DEZ1gL&7Y93v*1kVV^S*;OdR0aC9|Oqiuvhrv+18@w^pMrvhZ4YfAl)8250mhTU?ie`Tx!bkWU786aRYvKq}wiqCn*HTuy0HF4l<LUS+^={-QFdHdu`jGqQBdJD8!fR?_$y`T!pfA}$mF#{|8vHEzZ0wV;*I$tI-T_C<4M`@HxsuF{Rr4ApG`PA&unU@s|3aRb_751_U0sbbjj-uGfEgqJ~Gsj>=H_>nlh{-4(mng&?S*RBSt(c2QwIg6gX=kc7CK3sinUa&4op<ZRT$@4Eyao=o0i$i&l|j;;MJQ?2s>=m<^9MEu|H@9P8-?w48Q=?n2`{=-x$6U&BG}L7`ea|%T&UoxQh=T@2W5^QSoW3pbC+R>vKk1SQW&1dBl-ALfC^JJ>J#JP;AjJ%P2zhP;$UN-lG<$4;M%1V#hbVppT4}|fg@ZP6Nf;`{dxse`$@Yj=oI5kUzn4}dP{6!>H=8W#3?i3`M?NKaSQ#WB^Y9%z=eA<PMi@Y;msA8BQm2v0s9`BoBF|;G&&#I8pAO^R@*Z2A?rg$%(6!Qa(*n54T>i;YD!Ft3ZM`}tk_7U6yWb)9T76ABHzi_k7XoSkBtX_2~GF`uKK(sl3+uttZ%AdQ7HGtxx_Y!=0JI?NKGqA6er3BW{)$;i|iR#>8nbKfjA6vWeHzduxc2wxN0#m5{I;{Ap$9cTl@fpWPr`x5JK}LhixKUl$TIi2q&WD1!T-7mfoP&u@4n*?N<hGj57un>o<iw*rXxp6%l94^`MY<bJq+J0KUCMzJR&{=7oK;8SAaUB7dqbii_+jZRx-}a;ibdh0lxDU<h(pLc10D8tBqW);t}_2|*`U6%W&|NEzkV+sNPu0S?%|It5((uRTfVBLm9z3-4<H|1X_}Vgl%YwTM^B2wMd2xE<}(4k=N8eO~}nm9TtpJl{Kw$#n$KcUwu#D6%99Hk5t+FmS<EBXIG#G7e=A#H_)q4p~V?BISd;pLD9B5S*9|ZJJAAn{tI=cu~nIhcG?~n7WXK0k?Bjaxc+kP2I#{Da`Q4u6cM$vP+erp>x)O%s$2`du-f7YA8M>H`LDmU*ylgc-0M8E0r$v_ro{@a#YKR4#~K=Db?yM@tvwwgEOmv7$9N28@q+?EpE;psTZcy0<z;fB#V_C5FYsWZ!(622d0Y%C3+|3J{C4VBs$$2QeHsgwzb)CH~RaSAx9p5;N8m4r2-2*<NI)<QnnSrgZ=)ei7Pe`PI^%CD8#!n`R_R~rHSmP&k@LRKLrcFVl6OW?98`9M$?4nPBpME?F~&kb@<ea;_gMIxSnmqiN!=2gpx<kL7L3**`!34p?(Kq;K#9?v-m5W#9#zuvzLG@R}v%mX^ky~qIp4WvBHK6=>45CXGY4Ox<D|wERc^}X~BikTR?H3i%Ci<A_NmmjRAgwp`b7%B0>%<3Z|67pt&0?%y4u%x9~1xy3HIMYpxE{LG~lT?lHePdf&VJ_?l#tiB3{+a_gpx>%kVG@TQP<<juMRR`Abd2$h2qs4NhZa%}BPY^NTFUKvl9X0LD61`Ph19PkJohb9@LNngkvrSdmC6i`(f1j+q4Fn)2fk?o*JKs5<;QcTK)7p-QUxh?YUg1r$xN+4EWX@Cp?5^^udQCS708)r!MCUh%ir}+VREwsN|gYWv?JH267B00hWqI=i9vl=JP9Mgt>Xrt{>=#a@A{&i#VFQx00N`Mvj8gNamFT@}nFy|=-8-G|f5_ME@WfO(~%AB&YE-V<3yO-t<16nHNo8oX;v)M6sqb^{~5z$`(A-RS~1GIK6#X;#fS6Jfh#2=aem1Pw5q?U#Y%L#{I#0uUm_nnTuAzC1d9yl;@Dh%V@*OOPBDZ$u2;;nVaDY;Vi5S{GdG&H9PK%WRdi-iNJ=vEt*c5nS#Pl>O;#~yQCtsP+37a*S-ft7Q`Sk}4%HCw)M?Agu0hN)&ar}_pz2j_zjHB1rt3ngG5n(Es_w+k3N6>1ZkRG;27HOy;}<1lw9W1Ob9?ia}-H?UdLhSude8T<>?!2|!3lnqLq09^IG3dG154Gv9f)!z(L;7Mtcq3>w(I!iRX(3)!5$u9ipI?_tLz#Awj$N<6WESPwod5r$KP<e4c`H-jh2eV!&#J=1^>Fs+vx`v7OS{fDH>y`WllM#jXF}%BvJacEuGs<^+RdAuV!=b@5@v(ch;8DzG6HgrwH(|J<V@OmItBk$6PFE#u`SqU{>-|evfkE@;rVYgkd^S6Wbx~&v#LNWehux?EAE-z5!_ZpL>WlfN+%XCioy>EJkG+)OP9n;n_}8?lr!s@E$86{|GrG`+=s{UrCy{VnkssCCWn$ym-U|SMcT!oJQmt#T(=CecA37=ZK_Al7#yc1HWuN?Ew}XvKgY{`g{FPt;)P*Ne42|(xBahmKGbgxxy0<)t2;A)98$dUbgZg^M%w7);=<x|;o&HpiJb%{Rm8gHdVvWPv*+o$}x={Ny5?=_8By{DBSGj?%xw`PfpkDjp0QstZR0ra6k=lu-_bD-klKH531oajlBCuGxO!8mxw4ld+rjqY}vghauV{*2C$!C=dfP=6URtCBiERU11XFD}+i>ubh&Zx%e)2h`*#wHgF?RJ*0m5me6z=7*I5vD<4-(B&tI42Pt>p$y<aU5d+$H2E^4sVP}*PBYlM#jE!V8EQ%Qek#Qlb@@3WFFQ5Q1RdjSki>5pMo^*atqWNvFM{{9igQKg%A{a49hkUtLQ7tnJ#{*qpJs*5alIhXd8-(vTTfyhT&}0NEoF`<*Jrr_$=6_h{d)d5veH*<>tc`Ib8=RVo)jD1bAq{z|18^kc^Uua6H^bEX_%j{wBZLbqpr+b+l(hYiv+bLD9LZC;r(*$k@Tgg5S3ebyK4xYo|X&!sVa}5A)GEW+r973@tVM^<^`?;ywM+y&vWh`C^)!6IF?Kt{vTP9LaxFlrX`OVGpS8LuDYeDeZ3?)W6%o>*KGO$>=kXa;YN%ub!(=Zqg35fTao%40u|Loa=w78ne6d$Je?hec!VtFD|*rXF)x3e>Gt$8D`@5yG<e#wLH6U0YZqab{?vlS?2^$MZhehTBQTt55X=<ay08fJ!})Mq<JXsk(GKEvDywy3eX9G8`-_!T0UfM%Kr|w&1_?sv;j#cvVZvl@PevBBj4t~&;udu%OpuAB;(D=$D#|=o^g%Q0{QJ3N?3gG(TXrPN0+#jRD-s=AX5?C%~E25x_+F{=l=GvL4scjzqzklDP7IYw1g)S`1enH)AAUun*h=cZ^Y$r{G7kYbz=|JQ4_Yp*0_2;SE%}2530JJ{ks)E`VIZAb~Xr^=;u}~Kers}2NQj6O)Ah^anpC}HPS%9**+jQ?C&%|s3<oF_qC1L!GvM%D)*_Ayzol2LC&RlDh515>8aUcY(fUbei7=wC=71w3A|>4Pix?@(Vh@(kS@!ljtEWIZfGTBMe1i!j^C8j{BBYF{!y&2K|ur29Q>fh^5XBZYZ+($N*Ce}`>=?Pqm88ozaL@wlZa?*_-X66`sEG=>;AeOd+mT>eUeNrW0mpSKI37kC(cZbQhiQG!s48Y?Zd~z{R`M31Rn@Gu>Pc;zb?R;IV}K}$Wyi+Vjrd#{-(;ay<CDkQ2v8*mgUq&a^K`x>#Y~WAT6}R{udcySxnju-`H^Vhfr~K-2@z3C$ErsciCC;FF4vl77w6)5sKD>-goU}9R}!e5S;x{6NqE)VXzAiFI9DvcWK_%nJ5U%w83UGwGf&n_AY8ivRB>$3e+G&J1S0M@xc-f{rW#taCL!Wz)?wYdg{fmGOO4M-cW5@O|wo5JOw@m*YQVzmArQH-x4~O*1)AhSfObYc`)wV(2uXx{>Pde;@ZcxjRUaI?2W^2Z5pEslq%bQwl-R#erPyZsvhuZ7-W8+Us|sCn=l$h74N2Y!L29-D%e=AH)Ph3ixFV0FoY=IGs=MuU0bp3eqh%MXzirlL_fqoHOG9D+Pg{44K(E>EGS5nL0T`|5^XDP5#B449*D$3RFI6r&OUag#v(zxg`SXXO4?7gx$7eVd9%o1)}rt&*|uN9u%i2OoYA_^N^yk`yR{IcLc|4Ni!DAq?jIhhnx|k&)y;G&aVY*{bnrWDsF;8#*6px$bi?jR&<?wLguJ8(UD>bGyPufNknRy_Te^iD3_TOTwKE=i=?UF?IXIiw@>7o8LCiMi^{|Q_Ty8LKcE@3dSsXz~Z9XQdK7_#p_hQ1(*8D))^Kgl^+A-$zjlB6eYs~3B3RxsZEO*T5A(@azOF6*hF&e@9ms7!@hDu$6FOBdU$&<oiQMBEeDVE%{P5V)N*)Tp6*8J&P)o89yP~QcyotX-coRMT~^$~>#zK(?qF(5C3rh;6{xU~2tFhVHCFZ!%<4UKxS<@=iJ)fgO{u^0hx_#!%ttAws9#WG$JnTGXzwOM|JTtcdNGGF@Dkm8I~o8A>6)NM!2DAnXFcTjz9TFjADl7p<nT|{(m#<nU-4E#gt$lJIUK8$ixg@AXPJppkDfS(E65Z@{#4kV`;r2y*YeEBvsCC(s(mW(a>Owfuj4p8t3CoYx$l!B#KW4T_)IGT@@KRI}2y19B()-HlqQvS<gIhq0M#egO$ZkfEGs0%+{&~X%)B($r(#IkjdtWYO^y_C!-7bjmyxy{5u3{(m{6J|~h@cvN-`ls%Mheq-z*?EF%3k-rN3>pkm*&0^=H|V6UaC_uq8!{ql3@dA9?|XdT#Ii`KoEvvyi<XCJdl~lWFjqt&#-+d_ORVHS<wVxqih%Qw)Wqbt5*w6zMwhNF6UIB|^tZEV^mF7uN#12rxTE_+qaTEL=_3oAJvg6*8&%I;(BoW1{mk9rAK@QZ&$lH|ODN^<ytLYVXa`K<wYI8R-i{ctp{yi74Z?jk8wt0hj%lt#q4{~6fF&4DP?M4IdwrE{kuW%k?Gsqew8&9yWSM!SB<@_(!G)Y?^pcP{7sttWpda%2_4S|$09v3%ZeTN2ME?5A0P4!N$hEn(<%Z>5qZAHz`^^UwFS8)|q9vHBM2BF>!2?8Kk3l-2VS~m}WK^De5}q&0ELQ)8@mHbO{yDulxe042-c}PXOFXGX9z`L89)YcnDPl6}XwdvHaVdr{b}jQg4L6(dkP`7=XCVwXA_otJ-N9X}iB2j6UuK^xf@LaT9ay%_Cm$;9?05sl;co9eCnDKNvf(QUK<w?=lBm~nfPX9;Xn|v&c0g#FWr05q+sZ3Z5}cEh&OxLi)Oy$K5kCba10rgIkyOScHxj7ve&vpy%T2T;uczmN1^=u~eSY*kyT0UfoLXK^4~`a|@;)old)2QP1|rgyWGBI^hJ5x`3r}9dB~85M7=k?ln>(n?<>KC#9V$l8B2s-2)H>2`Dv-MwV3V-PQHW->@+Z@I4TBCDOj;f{`Ds}E>eDl!FEU`6ufRgrMyrQO#cSk<V!KDc0IzY-Zj-yaQS0z5n&X6fUd(xCM?k;qgqVN#gkE9uJQ3=VfYnajbLp!BB|Ipcsq!QBMl)M+k0o(Y*mw!QvWb}Qv4mJpJap``^@%u-&alI!<W=l$+WdXl9<!K?miVz;4F&?2WK$kYRNeEs1U$;z^ErZne2=V!`*vFwO<0aX1UimB;%#-_aav_v9r<Trjk)Xy-2^`<+191H>IfPIqCrZyh#Lp!J*XJLe??vH155eDfwHVDwA9We6&v6%z7~#U@*ZTn2j~ksuSbt+QNsYC$!LI->9@ct6OeH%MuUvY@E!fp&pE5=K@U72xH-V85EV-&M$?aEtA<gsw)>mr__EbSWBRAJ23*6g9eFzRDM`G#wrB(tUBrDg)WjNzGvii7cB7&CCC^43>~8&^5MtSsdQ-);u+!<a{1qD-jY6<<U3<*juV0(mVEkoJW=Wqz#?6Woxym|)&s7IeMbYLOJ+e3EQ090}LJuErsvRT)bxqOg0L-ZbSo$4vPrJbVF!7JOM{={~)`^AiAM#A<oxoGQw{O?9kjj8!t@Ze~(ziJ~J^H?B%9`O`t^)6_Z$|ek!pA~)5kQLCKfY%V>&CbgsO%*e#0c&(fMmFY3G!5z)>YPxZQ<q{Q_Kmti>l~wz?JbL1?exbk7->B9Yw8@Hw;?8cC(<tsD=y=`%_X1S`u9~HPmuJDKS&}^N=qbEoM)Eao&;}riO0$*(2^Y27iK-Po^2n@G7`VqoI3vpN|<u+R&nUQg)CqkL}qJEC}Nrs$@JF*wVdi>MmuR1|>CH`UaqdKJ`Mld56hlaWAjn25KO0d6TdF?v<7S;gAnZxsYeM8%UnA&tTQzoXYIDRXdve_kazbv#D!igHJ_0U!2lu($B_NbA?UP%X9Yhaw#{mLQxA?-18#_#jRMv=Q<jSooz$yOLBe?uVat7E4DS)mgaQAt~0A}?8!6#|EeilPFTmSXLPW(7mQe>V+&D+G-(D_I+Sy%p+yl;B~b!D;<glB;k^@KnEo7Vc=;+O!R*7_us$*71`PN5uwm{a_j*2AYyWb=`wK@GVglv@!mM6cOq${Ufx|wusGC|2Lz6+7(&}lf7<7R_yf78fIsA~HcH>G{AKT!C2%F58bYGA(oXN#o#EUzkb;84iuIf5n&{zQT3I8S|>)suEEoax8iAoH67RihjQag+MuWJ`L1tt9jk;Mv9?o12nBipC5by1c_*be(;cEX6(*F8qD04fI1jzYHk&Z27&IPmWl9+8JK8?nA}?dyf)iDR?r4O4?T?ksJ0A212nD@yUtpASJIh2K>oQMK?=bZ^EOZy#gt+l8Hq2HCP-bc*uIYE;_<cn;X@yc0EBWafdiB>a}Qm`#AY^?nyHb}Kt>m2>1j^Wd0$wqfsDw*^>Ytvdj2@Mr=qNc&J{3q#oJRSvt}w^!AAT;&6Pc$kU2yHFLC&-f<C4Vl4iLf;N=r5V6@w!S=s=@=!y<U~qFt(d6AoH}3QW)yd}P|rn&EI0UPHu~g5yJXQTL_%C}ZL`loaP*fG&*X(hbBn(y%ANkLm@~J6;=^{$vhJ>g+qoeb`n}`T9_2aKq9pN7l6pQWk<0FnP=j5tS5Ss={SWA)e0|j!Lo?6<hy_j!YB2Z04&-++$IJZ9&h@OY;m;>gu@Kcx%9l^r0HuNxtN@Cgry{#xQviWjwjapWLW9T1u$q8j5$?iPwa;jMPE`(=gH39Ss7Ep+o|m{l5UM8kduz<MD#=3Ut@4bx#`@vv3#9>aTnE`9ma_AqKhu7gNQcTYLc3TP5%gQ9QGm2<k4RJ&>ym}<a?cW6%_v8GmdB?I;_i(oQE81R1?Mllq*3%P7G02@hS$6Z=V9~3=S<?hWYWyYzJdEt<P8$_x-vO7sViYDu+r~{@g<K2e2mC;^zw||^5X{>evNCfB8a}SFd(sq;kJQdv|?kfN}eP9V?3mwGe!VZXi;+jmPbkg5MFanIe_L2-x;9t0c<wjMg{EidDL&f9=bm133eD3B7cd}z@N1iIc+T6Q9BWnRm|&j0JCoDG@yG|+j61ymExXh3?f6d!#mACVB*G%bsc_IEn9wa;$$j6kd!2QSYR*xozv4$9Y=u*=We3OBBqNkl%j`oiqEvPs`n|ZCs58#dw!6MH=<N1LSamgYEPge%Uke8x|50LB3JRcVgnj84w_S9(aY!Yt7&jFOq<P;=p;bDU_`i-K&(I@zZfncvKorLS?y2Blo?ixEgZ2{-$VBr`a9s#G`GKOH-Oq>B-rR14)fYS|6n`jvc-3aVh7>`1IhF8dyIwM8K3Hm|BHXxs}d7u1?XZc_25bN^&bBWzIqU?Q}s}E8?q50Oj!Y1)R-hc5Nm8Y06-A{;0nFW#>cu~;Y5}3mw^I^;W!Lj0scxB2t+~~Q&0!Q@1>^XIR}|iN-3oz*cC>-qYVH6RKX1o0yF|h0weddAYvmy0B%O}j@Zfji|S0jms$ID@moV#cB$h5eJU^}DokS44ySGZ)Nk9n*SY`Au0F9!7oKY|&zjx;tPPPr8+|i9NIX6?nelY4YxCeTX|--&Rc8L%XLp~ezquPS8ikZ}H>t8foXSH00Ul6eTIRWZ-*vlpZ_S%hBOzrz8_=i9)!=5jJu{g)GE`*kS+YNGcBb<Qdn6?0^+-@un3v>JmY&_1r`SH9@j5j&G(_9gaf_h3RI8OYzq5Peueayw)cWe7>#ZAFoXP@|%Wv`KUVryDZ_It#_${P=l|UYg>e^6Lcra;M%@2=TYp-m(n~$@lhKM}TqLTPXoXrP=;mKG&o9mj0*jSfk;rUc5DVfP&9@DHfP3K<CXU4y`4D6wh0p2QYi2)2OjupX_btbA)!aPzKQVv@Y^?Q>sQ5Bo1_hb8~x+8w(wtn`X{GD4{X8J!nUT5B#j1ZfsF&W7{m#ac*jdUu3C^DC4qV46r`sv?$_x*A6SM2Q8Z1=5o=J9{q%IXX|XE$Bd>^`4bmHBil=`o+2I=e!X@nj-QU~syncH_?MZ^m8s#n$$-wLS8)b|Zd2S~T-`{WrC7vhM4}Lg#m9tm*p{LMm)1Ay^-&ueXqHT2MsCb5$1A1+=+b9!f++aU)K=s>#_nKX1~-&&KZWc;0P4@mf=VSN*mDn*7p6Sd5J40^+~4c8uGPxhX-L3Gh~{*_S3f5!J;-{~q3#Ake@vE427tsw|0XQ)xh)T|B3-FqZ|I*l;`-sG@jnznI@9Aq}7kj1|G!bgBps^WLT{)K&A#PAOqzKpBolB7*0V>pU^TW^CXo!s1`?TU+DO@DoZCR;Pl~kWtngd!-A{g}H!CqWevX-8Q7ywL}Uj1wI-mR-u#%A<?CfLYX=#N-?EGnCdZ`j7|5DBV;776Y(Fnu|A0g^M>LhUGgl~hu4|k8Z&D<=ah{KA)%5I5dtPGg~9`Wi|by)(+3E3M{7?=){q>@u^bcdIGPKD1`1x^)|B)Am^W4Ca&U+yXdg1R<iTJtF^AjQtoYr_xcu8MVsev86-L#uE{cj&Oy<%q*!;NDd$S+$KX~GSwb$9-8g5Hr-(D}fRXI^LDr_o=_pe%JCrhvA-L~IxiYf_Ox~#7>(=47WzHNVfkMq{m_n6;NG(aRygp}b_7Z_EiSvIp_<8@!+_NB<-1DmVDaMd)J*_x@!{#LR5C;Dr%;6XtH(-Rv_by@GN{rcJa%?5->T7xF62<w6u)C;C=HohiyE_;=^uHJK-v$EZ8{p}6&BYi3^Pp9Ir*Tr_*I8m>8qvju$AfO@TG(iT_WwWFQaV(3=s<^*xHtp{1RNd^55=79)!iu;&poz-jGndzFCm(w^AKy>s&!4{yU?5FY*QTm6^)G(fyfwX9)6CUA13W4O70LnUx;WCMnR+P)q7xDe6axiC#>J7~F@Zo50?`qGNdO-S6HEfAWN<DC8J9+a!$koUN5cjw2nGra8AyhN3W$gy1>_>Jz$zRbBo)(#!@+|@RM8O8sGwBsl-ru`_IqP?f2*#lvDD7J)vcsM2&88zsCl>SaC2WhSF>&7g>=(bRMw?Z8L{~Ez1ODB30re~PPy(>fT6YNG}99|9zU^_F(2VKBqd2@E)3opJTkH)-fU&-d*`)Xzhue6It{rH+DrFh`)&X3iJPSd)<?+u4^j7fC)~tc)l5`qp8xlC)0-`8&F_^o8jB^SF@F`aPG#H6y7f{ePRH-1VQ#tqf0<=&>uE}zP6bjiPbr<>7+0s<PsQ}Z!p64BQ;L7nG*CR?cu=G=GBN@(GBS-!Bd^Jq#Sm%m4OnG;?#7yxFWaB#1rJUKg%i++6Cq@QK+}W;;kba<fNB$Fct&SDU&e7{?BOo!skXi%Lqm4INU>{2im~HI3Moc01spPzgM-3@$bR<$930#lKfP@@9*V}ujJ<^8F%K}3#L>)COn!A)oPYM-a%uoM2~NeOlc<eYWlL4d?PTl(5pl`tP*f7D%)dhxDz=bwHB=jrC&HTGPUqDv@xZi;Rq0tQ{#t9(WqM%plrP_$YQx!(?^(kdT=s4EY$z2(G@B$raaD9uFPpN+BgEq?w>ko6<Kb*RnYF#ye?TA5wPOB;XyoSQyTtKS+|IAH^T=LSqNt!~sDLoxX%7M8ek@z_Z(#HS$<MmFn)!#AtIC*}jr`f0@2UQ~-hSVFr{CM0EjLpYJ2!t-AJZ|NH924R`&n^H+-<F$n3{O{d%dmw`hPld`YyNLM!lBL+3q!4@4t5&9X0X$^%3uU6E|_adCKSPrumcSy(eb7`@Y-c)6?u;-t?CEx$lkl`FKN8>VtC7V8r3x8+14@cFRb*T1FuFl#Nt6EG$nLLR8>@UT?*-f?8c<D$jMPz!Can&%Xv$6dh~zswyCSHe3;)@hnAUu8jm}|8kS5I`|P9*dgV)37Aw8U?vS0t`(BR=|`ftFrOF~5+4clu`V<j8bBW@7nIp_IwM^f4WhKECOnr^Nz)azk{=%&6fbjT)Cj>yKp7>X5EP09U47?7UPo-($J_Kg8{X|AcjC9E+)%llArZf!c4}H!6*bfUn=-WfAv0!XV>2(x-8KuALa_=vff$V**u$v9@&GX!m26Z>1gKajs)1<or~u(np+N;kQ6eUS@DQn35G}0^6g6Te6dWv!5=|&0iaMDb9LmUpQWRFnkpl(lq+)S+(2j?FV9P^lSU4OWN*;KE5a58zq#Af+Zdj;92v$K0)xkKJl%i>J!IBRq763ey`Ve(g80!ETg*=QxAWlLaPDU44iN&N6x-f+vOh!}4auQ+;;m86zvA_-(L7Zr?%85e=014CeK_yT@K^ak_4ko|}b<z=f7(tvooQy`(hRA>s#9gBRCl<Cr5+d5DC=!I|5C&jUIS1F}K!SjVg$0;{NW~=*AvV<b5T&G05Wxf&SV|P2u8(!7<Z;fIDKh~80@JbpBqR-qV^WDENTH<i0Ys!rl8BH+7TJ;_8OV$>3Wy902mnS10007AfMhqsG#3P4EpGq#-8J>sO~Wk^al*IPK88T#US4qMQBju2IX@cQ?Y$AqLncvWmEfGmqX@GXroM?dtYsH|8xU4%p1`T?vt+0*efFp$k)>T<ULDce4hLWR5r}0^8{L+H<#;bMpfy{A?$G2J(c&nHi1Xd4F|(vL;AO}tN!AgYRyRBWr~)i^{Q9;@0iq4gm`%UI&JqcT3$-e4dKH{49lnxM0}Mp*8`AvCh4>U0Vl&b(h>^Cws^=aNyj#ttidwx_NND)#qwU+$HV$C0JfhEZ2)K4uhQzI)(bW33{y$Wmms;koVjI9Ei@g-p^c%R{hfX`e)7&b%nba+sBp~L-y#Wt2b4&zh^T`j`=sgzzM0Fewspl5T2t$$5mlXDRkp>8E;)5P)x9kLj-^T||K!@Kj^;^M4k+onoV#=ITB;(m6{#ZiZhaNU=W*(+`EW)4m+fsw@fZIQZ_19ErlJGgPZi>(=*f~PV29fW)^3n5B*np}e4B?=gPZsLr{;C)d!1InbPtky!?|N4fZQig1;WA9}#JNzE_+f02aU(V2ao*zI{nxI{#cZ~g<ve17FyIU<etV?m37p=3mQ)J{E&EJW&ysPJSsPaU(yTbi5ejdZV+XSjipwyhg*sl6#=ILrC>M`?U<-nKJH)P3FZcHMRJ38@No}eH8-Kvca^8_4s9Cr@v2S;Q_4b2Gs!bZgnn~w<fh!xL`T9GKAy?A08qEL*f$UfKP=OD8_c4!Opu07;kTTx4zGgibbE<I##`?(49G|#!x-~~yTge_b9W<}H!g)N%^e|J?-kx}8#qc(4(hc}=rBOEhQQH?ofX#@I-BJtmh~)xl6}BLjK|O0u$QCs1`gKq+RJ3ELh;#z+lsZ=K`Q~Mx`OEK!?A-;bG^CO}j##34bDdnaeO%dOiMHKjd7m79QhGBOJ|mHokc-Lfo@#x2F;6cD*=TDidsM)p5|&0^*^cW1s~8R>^Fe<VVX`%2ED`Q)l0<-u0#e)AD;Vb)0rT6>1HL9wf`HHvAD&3oi-t=>Glh&nbF#Sv(&hk%G+t9u)k3F`n8Id5`2Bh%WgjGQB`jRT7nO<4-R?qLIC=XU)~XBAx>KGSAAF7{igR+&7y#jtfONv1cNjvjDn!Mjvh8Ale{L38O3~i79(RIXPo!#b&aM{URMCdEj$m0SpOW*P6DsNZ@0BKD#4<m=M|Hw&Wr%utchKShCRAM@4h%O2t3Sk>^;SHNUAvg7ddTd-ZKxuPc4?S7{fnR*S|E-3_)hEY2vd1AHB-RlDQHrN+$KD*qPt$~D3y_96r^S&a49ZMvsl-c#y~y{Sp>*+80t)hNQj&5csKlD2l5MJGe``4QAhHx%kL`v!6K_nK6#%3Q4{hl5n^foxly@@I2x7d5etJB1_L4@$of+~aP^yvwcn!XOk$*bgW$XJJq1T>%5Klt9#2cZXn$3yb}ip#dcvc4kr~Qn?EV&C>;~ByNx0s?gBm0Qva^e@-Ns3??!N%ZRf%R+()J>9x=XaC(?^Ot{e5hu+uDSf26*2)r0vimdwUyi``~Y>&;c>fT~h3#aSt?>noo51h6})`G9)U6KDUlG>E|XzLXso)YQ^JOGuy2E&QcdS-i?$nbd!yoLy!ekASFwxrnKucAlm?vT7-Amg|j5a|6T^>afd9aYFQ0t76`W-og#&Yz|vi{!Gc2GoHea#o{XTTYDl+Lvef5y6y|N{9nk2|Yqp>TnB=e{4-7_37sSv{2R4Spc<lZy-vEl3xJ%<Bk65$F19vm(I&F-Ui{xGlOjgN<rQj?b&b|cM1nX&bJ6gNwg-XWLEkBw*Qjntp*3uKax`TDgJ^g-^GO!o1Bz#}dA_&-tC`KBvl31n{767*MHX@Vj*MS128XIbt2222BoD>i)2254$NHtc9<GV52i9i3J*Q|eiK1gK^Nt$BrG7v>QCxJ$>_ei)F&o_yfZC(yj5qy%2pJJ<>l)#6VziWW{^tw>eV@{}_r=ViU-TZS|z%D_fpxs&PnI64n;<bl4&BWzknGA&!jtL%L9jTiUOzi|v2!9MWk_DSU-*+|b+Yvmgu4&>vQ!%Ls^XxWb+-3bg2Et_R@Rl2z(1nP}g9Rb@x2g~cG!2#E;ff-l3Zmy!j)C79X5#OCnxm%v-}@L|6ZNP?7@#w2lpjc3(^eOz1;T47X`cCYvi2T;{g<a;>Z01|)+F}FwqODq%o?nff*Y9kh9))B$GlGZ1iHW(a7x)GET|;~+SOxH=7t)`s{XTCwxFL_{ipx*La$D#FoV%mpFS1@QT}G2G%bpao=MlR+$CO)y8Z0*LuoK24p#eU0w5PkESzLm`>z3SHLKXBDY^+tDX<Cd>!+lB2a8n3)fxC%JKbDLts15pA)D3Z`u`5Ey(ogSP1G5AB$k=Wp1wldW%lgq;#h}IbfLA>we>>fwU71XdV`Q~(b#or<Z(-_%zG{_c7NAQ0a3X#`}fVgJE=!Fh}NiLU|4Z@s|nf0+%khQ?!rP<E+kH|6#&LgCT$ofF{4Z@$bc4KIG!ekXL4W{_)n*2n!;_q-R)(~5s+FgADzH$OEzPM7@lh8%SBY0mE*_ePVdV|K^JI?BP$@aW3_Y!6HQSSIx^xlQ9+|NA1^}!lGDZTKo}tIAPBxq!C-k;c4#ze1mZj}dfXfe&Ru0$WR%yys7UlpXta+oEC_7txz>>x9W~A1lsiasp4apOgy~3)5nTNZQaDruSj{YB!PFBFAG{g*rfLxXJ>xoBV6#Q^BS6(rk>#KuqORDt9C)+z#aeF4(V3%VSha4s(`7zSmqAS_XBIT9QUs_yU_$sz?(cBq2!ud&TRCWScmz6<YJ)$<e@hL-z?(l%Pf9dmtIJ3hdc1;F6Vf)3+{caVx{gd(F8b?RaYO30a;<qKL?NcIUhDJAh#CLzFi;Ux72w5XwAot|6TLH1@B5Lz2u@m+)WudjdDE<SF-s-Zq}g-aLiucfq!Ng&Ppf(pn#n_eWYMBA63?=Dxtp<j9)2H3w(IM#&_%vxB8Gr#PQEQ5f|u%!Iis_`US604YUWmP0?;l6pBe-1k@>~+I=5hOV?tN(4rSenQ;DR^uX$>qTYTWw-#}6)w_f?Rfn+#?N|m;POd}~YtX*oLh{2_P7>>ANoThk5rh#20h4mkA0FT&~5FTIsqEH{gmygDi&?hX5C9@2Q-q5`EpHGl|bKQgmoH2Q*ZkWeX5mr)fd7vdiMwEc8V#WmoW&q!cPT{z&7fBH^@RI*PdRMBH>UYXX4rSw&1;%d`o?cIBYP*L52U`~C1ITP~MpHTyVAvXyPUeIpX%>2soun+R=hl*F5uu3yI}Wb8`R5^ihQHsd**UR(00^*)U{*w-33*>IanbGog3e?{4dXb2=H`dgdDu~=)-T0(gOySN%ErGYV<sGoZg^ieSwpdi)djKkr+b9V#3=2tWL$GO6A|a)5mCqdhWyO2T7ABvi$px)glX&{a<8}{tY}XF#Nowx>s*sqY;E&nkNn~|j30e5e$U9jPl3Hm4XT2aX<niJ`)y392d3g)g=LX%aBa7W*UyuB9=B88T2&p>nYgJ4e>uARGUbcww!f4|#wbcQat-#IUzZnzY-^|ivnn=`ZH_SY8e$qp6<a1HbUHCGuWfN8`SypVJ=-nRu%GodMO!QiM`LRF1nO*H8S{KRy8yt!M=?87=3bSNgqkG^`ibZ`6NWxffAsW&{)0v<;48%QkPYB<?#-zXS}#!pVI1u@W<bLz!&c=QDQms;+CYgJvVvuy;Yxkp4R)Zw)>NUH2PzWW;Q-i?H70MugJFoSJTsd6(?&;<tDZm5R00EUg2$1bAXZexpAxlMrn0hT&dj}x%G3wU5B<r0;>RChxu6k{&^Exxfg{KD#mr>z-BO3qw=6%U2^HX@zujsqGt~KLewk!CS+=~7=%N#O=S1cP*Phc66I<a+=S@(~oP{t@jOgFG+hT#+4PF$Y;smFfwxuE`{R*P3<68~Q;*efYPc-`s(%i|=`;0yo`P#*<sO+%6LMt4=v;%@PxT``4KgS8*LjACd-1`nW9MJJH6R%?U?OqfMATT8eC?Khf+?yJ8|D`Ds0P=|>$3^r8TL{49d0^LH08LMvkXBJCrc!_-D>Ja9%dKt8Xn0gI84x-l5VC*L1FF%zOswwr^Ie|HZ*IkhA0w)j=R|mTfGUAdn@v4m(e3`sW?}eFIbw90?vgjrtNkm3UpxEB;Xn!Zjbjjhkg$9Fcm~e3@<xo|lOSZEq0bOut(0I&Z(T#tRL_k23%PZpixT+h(bpX2cHm!Akl{YjKlH7iYw#PQ2idKzTXqTmKT9ts<7lGkRlX^PtNuwjs#L2{jUl}t1Mk+S@du#RQ&@|5hSuEYZ+0nQ6Km^|!PH9g+;G&_6gOg48VH(Y0RgBC{Etp3!8o+sOmWVxG^WMb7AUf$t9)7*+3&>PIe+sTKq((ziyE`gqdJVj!B<?sI&wdu|KgVxd0me?cSW%v*aTj8FfKxZ4)Fdg3q@~Jwm4N=Yg3>-)g^S}>=Lq_5(to^$@tix)|Qh*AhC_@;{<Pme;;Ubep{`Ja8y|@+8~7P#LAnK64edBCm4~DXkKR0gy7T=b0OK<F4ZuW!vwtvbXC2tgyM#x;udp*Z^idgc_@4J(%~+6P0c;h(OPS)C~XoA*{9ZPX{48n4nX<Q7(0J(pE7L-XXe*ZlVQGJN|!K+%(pT^!d;m;<i9N=u>mweM9?S4IvEO3qudT94S278cM)DA=T@Amv?6pOnRCRT#T?<5m&Pq|{cPPAc}F~?CT@xS7-7%&EnbvEAL1e90$<G{E%;xTqI?DLTnbmo0wI%#6*4-8$u8*FWmJAsmNi=PXYfe_)W_)1;KCgQBF`|?@zvzfcx4gL_4$l9sc7!z!c+3`f;TcLa+&A`;sU+m+_*SeS88KBU^E`p<h4fC!JVnbIqS;x(RM9cdp)J!L7e*q*@W-HaAvFf(y*5`XlxU`BQ3cN6QRdtZ+|&@Mj*o1T$>Re7LV}CfZmN<h=h8zK3&bRa9pw#S{zz<8J#$bUs^7`4$GYTX3EWlB%13ygkZl5ndAC4(Gagnr~8OTyjOA(47U;gTZqW`#TV5qcKT;{Io@Bu;&^;G7lbE5E6c_qKPP8>aiUVfv9dhd3-xuFKdR-G%SMX&8QoQqk^eS)hUrp*L!7h&%_n7ntgAW%P|xtTk3SPQz51j+(iraDve?IYX`{g16?WzF*iO0t%&vJH0;hcx0YzK6p;?>HZu!jgPvHy8lM?))Bx+NiJvFoR1|EjbL~4N|Cz6}?)_1acbe{k}CxIg8&2mYwhgwc3Oyyrlu0HjUaU%JL$+6HQ$lT3kjoFurU!V}>8IGj(0ZBAomkyDmG-a0Zq+V#TsYmfNAB=br=|X`1DSo(UpK-vV=Xm6hg)?yf*;;iR^Mn4)KJeh-U(Tz~AT}=jY-TTgb#Nk2mi=p*SZYTI3Q}M=IM8d|D;u%S)NqsX0%m_8xM`$@+K$1+geF+j+r{42nn}a=u%hDbDkO`n{6vBMcz_#(B4vipWdKrdiM(GiEi6bDG#867e*Y1wICe%T!D8vQ#Z1gJYvUP_DL3f$2@t+Y%q??augkVq3C+T5(8^|{xlWBRgO^tD>m1MJ1Ig{UJuw(du9|o4@Dg#X#NQnjL)nJe+9iEftb#4HlE^cN<aBBNQw>AFqyCd2zmu}+1cu#)I%DRVUYYN;tx^QXR?MGZlcMw@IZlV`1){WFMh7xiO)i+i?5k>H(cpRe4RasJKacp&H5R5)ESSCvi+yQ3Ij~rX5nIa->5>xi;@fMhUx3MP!IRU?6#%%MOl6-flQ6OmgRuXD3&O?O2!w;Kok@I247n?VgK%uIg-H%&wL)7e*47uQ-L}mRLsk@>m*W1AHI6EuzhD!)5V7bBliK=X00ErSGvsuaVbwufqXq4I>bvfh0M13{^3iIa1Cn8`L7uoLyK}0nQtYdBEPCBT0@o%<QBaq2LKZ-R8js<smq3z0{(+hOJm&Q&J?dnhgn83b?%Kc6pPC~N+u=bAZ9+55p)`o4CQ9vy$!*Q0=C^B@y2#s2MH;$;d$%~FZ#KbIlK$E2iNg&VFyD>ljLY)pMnM(EJ(GEDV4y8cBF=n<(?v&|Vg$Y2k}kw=ltsL$-PtMz2mh}n2~tB0hbX3C8#AgKyie8hP4V(tk9x78)m{Ypn63Y1hYkuBNdwfWqWGx6%{vgBaEsmDE!G&IV1|(OLoA@l?{33VHML*@5lMOq1he>2WgHt^=S#dS7OfC2oosO#K?hY+wGC(XKPZ~SpH#0kob<{T@Op+_|7ZEQ$lvrMZPOgII`UvT5*oNFXw1kvr<=(nhb<t+7-cU%b?3m6eCnd0AKpS)OX_DuzRp-n!U~g8RBdD$=Y%Gk9@|IyIW=0(sJdFx)MFgUZKsT_6m0)Q=yYLIMj>q)c_{X#rhihgMEv?d$dAfMK^Ax>JVs8+o*86M(E_jq#ZylS%a&a$*W*J@NG3_$Z!{%jD4CJ5`w8RePnGw1{-xq7v*qtF*tu@S<#>RwJ(amLP|NLe%&SCUXie9eV+NY%@0K{P46=e5No@qyP$mx*tW=bskWLK}uzVR4QLvkgAX`rc<g$K$v+Xqa0A~jM*U>$dL&#MJ)HS-DHp|VgEmeTu0T1i7fa`f6<k3yHjfFLYoF#Gb3=a~{x89%M1W{uY81_^u@j$6l!8)pHaiPh-(Uzpul>l<UP*-0lD~2a(y4Lt!PbC1-H`KlcvxQ;~C`5!?`h<po!djgb5d~o4K1?CEuji;6QT5QXA1O6Z;mS1V94)&I+?ABL^$^URYAc%e#7vhVuZ!{5w9xOES?UTFleHguAhx%e6ah&aUNbWw<-X8r^+2Kdn1hX@S8Wc-$Xm{LG*RL^m%090Vg&pj>dcFu^mZqKn0ug%BwUK!$qj=!uk#IRi@iAd+X7aR7WZfo?icQqXp1RMR8|aw;&uyr(~z}tSH=d-tQ~i3iDC*cY!utz_8$|yW4c0dc?Z<F{VWfkxn2x*H*PmQQB7L|Czgp*_{Ze_c?`<i%LV<%v+umVB>v<5q-Vvg?~#^_e{5-W{&RvqO?tS@uj2m&SQEBl+D6XH2^c)Z1lh{bz^v`daA2nRdqQH1<t&)SW5rEn#ifL>b8CWFX<3?p^Di^MicK0sUzs3GHx((dJ7FJ?m$T}pV{kWy^JIO2FxMU9M5?1jHg#g=BMB5~!cq9f`xFe9iJ)4Jai_>64Grr7%g|O{-8>X0pf>9mA@!I9uFtmZ2%Fd_VFHN(!zb_r-9BZqlDMR7J)cC-3R2A)sTrr>$82t~_lZUV0Zan{HNT|CVFqX*S)!<<c({3w+{ih_s^`Tua@OGi5T<fQQfdD#=E|2h{zbBuxL?~9(YEjRnMg9ay>m<n$va!?1qOW{7`sPuiD13F$OqtP2!I12N*$pWA$o{U4#^e?b6jUF)AtV-QAhCaMbCQjA81l4X7tq6EjclcD0l2gHJe3%NV&SswI;r|6Er|9VP|3aL0Rqplwx!Zeqw*SSW|lQMILU%aYBRLHf>s-8*&@I)^JH5`MxQ>1OR6w(2m<gR+C0@ve7*V@J80w>jI-+LS+a6W`#OrE-K}`wSa|SNF=l(C)~Nu#R^gj@d1C;W5$5o&9Bjmst}^yG_Q(8OV3e}!dSgp1P4_t@{$e2REfJ^WMHYPeXwmI%l=0Rg%qt1R>4e<_OaxIxnu4yFp;wd`*KAz_y04gJ?DS$v`u$yGh?&x;6L+W`xrcyKL=GQQUOpCCXPJ}>Id0y4cF}bi$9>*I8sVFj1SNO&*veMF4di;>c&jZ7EHIK4bssmU7*i=7xX}4Dd=-I6TN3DGD%?g@HTA#af~mgYy)u^WoBkp)#*9v5gf}y_Ue{pBA}<sMhMt7nD0v)=x$i-dmibt9F*+{^<A^KcPX_Vb?vp(-~O#cimN_h&&^0WrjZU|?!iFYz2mV-Ih5I8BB92leiH0Y(bhlziAi%1gCS&@*Ief*YkKQ7fVnI$;+Le7ke!RKhWoT1wy7)-sZ+~sjy%n?S(<+J=N)pkG!9(83|-jvFmIp4Rxv^9Jv=8wGg~G-#OE+-K-?41yVeEiwY)`n2<1j;3<MxgfwkcB(yw00Im*-zfPnuU@pXtfSXeq2T)P6?0}(5dmY{9Jn=V#=m*>#xuCx#xzWDD@`wiQf+Y!?VcrAr&3~||w!$keFRK}*p7}$o!3!ju<05k-u{U+>a$78o5F5KqQClZgl?PzmjP&qShq3`b||KMjq8D108=1G~_mPqT`#_ZEg(a=fD7qa%uwodb|y1jen{B?Fvju-XCV)C@)7#f(GCTU}i{Whs6jb7Sie(Y6%hLanPv58Ni_xMlad!16orW(x9x>B!dL!4A>Z81a0*sF<w;qfymOV>m98Uu&9V`HH)L6U&r6CuwZW{6TSydG~AQP>?kG&SEYKw9)7`hn0`ufWS!4||HJ??yU4#6XdggOwzwZLP?o+760&gvohR!7f4cVlGtEI&5<?Mn2Qr=H~F0UGZW!3EP2#L~S0sxc~DWkXc>sK5u6_YfN>Bs%F=~$`(MAUa%2J*y|<F^ihXZh)l0K2)6r(u-g!=<wC|g(p=UrvnFarRw&H|@nru%dcgzyee4kkh)fQ5fCXWu;0o&!u38}Mp!=%|Hz{XTA*TgDQ%8p<j|E%Zh<y9c7MJwZ-KamR1DtNAThH6ZbUf*GG~({6YG^kUg&5ZQv?qUS_WheA_Wm$6lpFbZjs13(f$u|;r4sNl;_PF1Qrosrh;157(6K)ohq;gBCRJSNPNVqAD1NC{e|kY_TcUAN=8GGY{LhpL-k`?%sF^RbL<y&FtdYI#Y3!nKpj9_e)DjJp;4hH5CaIjIy&BwZPj<&}?20lse3Eh71D0Z`x`7XLBW6C$)F$8zdD$`w+ekUzpqF~Cu(@dE!L>EQ!u;6rdZ-4TFZ?x{z~1E~A>*a4!`~IHY1=faAx-x^i|T@68S4$Q^u8==>p%hK`qzm7dp8QW0?D-P_@t*>ibktVoE1J^1-LaxrKP)Lp!og2s+!$aK{MdkoX2M_u2Y|_weSp9TARQi?DX}R1fA8UC}yl7DX1)rj;t&eBm09Tzt!MQHow{$!wbgD!S%^^>dVswKlaxg+Gv9=@DXsj@Kd?Q?4xnus=Me@=EEf+Y@_lcQT1vKK<QloC0CR)3qZ<TZFean=HP<kCy|gxEBI{9<|1R&17cYL{Ej4NN(xV)SPJ>zMDo!i+X)wSFP5-mzjf)yS|?U+e~o`M_zU+}jb=S-`)^MGXcr>Lym)VRB(&;vMZPZBA`r4$i4&4<4su_a-HHx3F<1fslq8@lRy1JdkuryZ#j1_gS<?r^?<x@vFkg7I^#Y7+$gr>cH6_;=&<b$`xqt^+m@P~zR^9c=4_3HqJVmZ`j`dX<*ecnIKv2~cx46psAwS923mCdoJ-GTD=3mYW2n^tTE^fC-QGzdan|U`D5x6h#)FF!ITvH0T??r?ZsJPUC1-(U~8u8RD3-ybzWr_~8qQ39BUL!exLtq_9gs6`DSHIJZ2<8Xtx*|3Caf~e;ABWtzJ*m95OczeU1INvMCiLh;%yIUSuyAp&)(@i7%}LDB?%R-KWxrv&WzIKCO9fYy<|0WDEIq`e5!|8nsCUZwE1P}@^}sv%O`;{}r7zKigfuG@IDY9k-z3Jdg24V}IjTC>(+JL?6a>EwE~#=NLtbAI>kJ1t7ev+?$HIfYJbVdI7kIVLeQDk5;@}6ED1sk!<g0x#6G|DvBI;A;7WpyTLz}WwM=)Lkz|<JUIyB+rs9ELTyM~_aSV^y?yH<IItp;wD$jXOQ<{gw`ne6(^5rD(vX&taw$OiP|7rR+@rv4^BZak%?bA=PGs*U%tdgDTL5<no)GQ7K0wb`?Ha#Y$Lz`@fIt2{!yYu&0<HSZ>FKH(Y+eEw`#3XI8X6kmaV@0EamG~`InNpAL695bR?-6t6%l>9l156OfNrk6faO-S&C`eCfqVNN+fft!1h_;~s3?>j8*XAK|G{glGW9jIDLl%G<<te7Zh6{Csh@E^89Ji}oaHAPF)nyrQfA#l$BCQyDzpy(QZerDOp*{4-$L3_&$%Ab1Y_K~^4PSRqVcAgEV4l7GV#u@B_xZ&q^t**zl1L)e5tEceP2O|3wGq&HzdYMKcu1dQa7L@ORxm}|cExk#lhdPSpja|cRpmBm|f($vYb8Tj)ywb$V_Sn%hCXLkrij_j(1Zb;;SDW5h&L6&Psn_>%>+Km9!Hal#^HA;!W-;KOLfu`}5;xGFB5hmxZhMACWIv{&gZM9|&bu6br>x-V+_KkLGPT8JHsiQ|7X3$vyN4Or&4<*$IL(#KR#}*b*vs8)sLEB~{Ubbu@f~E{+aCd$$?sKOvs5NOQ4w5Y!zc1Ij1x}>5$C>8m@xkuhsO(w9w#yn4UJPX;fYrCIt*{wQ<_unZ;8sHoBLGk8w~<NLtK8Bn}t8oO5I^sB+$-vE3sARkH=FkBG}sr2KzyVfLJdj!8=kE{7Z9%6vXYNJW^p?w17$TJ{JP8*dY15)A1(F#+p@7*WPwsFMhSE(j_sOW!jp?3MhBAnAD2y6w#P7$3Ra&jRos!@jzc~a`Zkd<>bSf({paLW~fzRbT&Iiqw*GQ-5N-zIB!$ivSFLu8;8OLgKJ(pLZ9J6#9w~-HdKH`R0pT6?7Jd<<x09$&oT<?9iK-K45%vqOrJ2TT!By=cVpAgcD?;MGeY)khJ#g06Zd1{$QyF%?<b^rp<s+q9B0tc2Q1{GyK<#wDURv{&UrP0&fL5$dz0U8zDutt;0Sc!i~faGVUH8;Qf%SV=krO`uXjVp6$WjO$pUEda+MN<++5>4_SyXL#FB-$htt%6^ZK<p+?^zuZpWv*TWOc%A1M&IwIY7B<Qfu=ZPG+1F(Mh|HNw_>1~WLqZz&F0-J)}o+!)*R)Fft)GUGN-6GJP0$J!Jm3}knLw=m%2fv+q9tWy;|LBL!gHB*(#GpY3|`PjT2(x+wFCdAhINEZooBT2T2GjV0}Jrh7a2UreRYwnEUb8RgF$hC5KHbK@nc41+J(cdCdOL2;wE|^b+3J8b3t3{iVgk+J%2oo#^u|t}OGmtt1e1ZVVQ%DI6pe5;POTv|a9RN5di~x!NlmPW7G<=W7DWf%PKhszYp%0Y1x;orGY2BcGnTEb9eTgzkzQL0@{ifcn$U8#h7m`a1t^}o*sVf$@?G?g7;WFNbq1R#fu4Fn$J`PnkWXdat`Gu4DMK7YxR72P~vF@{GUbuBCXJ$(BFWln;8)j(ZXnMk^r-r%-7=KK30;O%lZ5dE$t4C;D6h{sZFaIQk4|;GN{7bM%dAkyZmsKdJjmAwfZoaf^FYr?9@L3NnvJ{+qQAH`pJuR+CRPNmigS_vkAT6@UU#V1;hIyr~EfTww5W~cjMBj##w8;m9DDvZo?x<<lk_ChA9yj^UTf1R&eNEd3&%dwYB^h2PRq^`$7yNO60dcBn(!==i@8eZ`Q%wd*8x~>tV+2yVz4B^2ZB91^3=I-?L#@WiY6#S^a40sxsrhFdO2wURCM3!oCM0nCFY162iheQ^Sp**sf$;H%Ko6^f4rep5*-*R|#2&R8>P-X@5ri2-aB(m@us`p}2Qzhuhymgw{KUODP+MKOmtreNfjeDS7*Us32x)vpywffg-hyEo;g<KxJkg;ErW?oumx|!|u~|b9d(bjUoqL!D#%C2j&|V`#keXF0s@cS|%*ZAa?j?wjk;qzhi3V{s`+=5q!DmX7K`uq9x0VpXJH8Ou0QBcP;ol^PDC32}9n#A3^uj~peI+7rs5IF1N`NdL3J0{T<fBj~6I?K&#bhm>zdQu7Mfe~>Vs(IsL6B^qpidovc!m#TcG=32n1{NkLz-fp2b0nWP>5kPloUy;nxq560Aq6ekdeGHBr+m$K~fmTKBayEc;Np`bP2)0Fo!jUO!r@KH1d(6x?i|)KIz5P18||up;h0D@+F2+bAH;qxHBdYV0p4C7t=tkVPVNPn`fo&C`S>V_3bQG5Iqi%FJ56gNRw;9%%bXO@H0s?-Z2<kYTNGn86+8aQwXueF`yGEuiF!!1(?-O;fRvqk^RBqOeJwO_(9n2Ur5y1q2*qS;1naNa>LDt<X!H=w1RAHjyl@0ps(;s;^A4lx%#A)A#is&^e#dE!Z)5E$yi3DvW*euuMDoc1#|(G<!EVwIx_)XtaMaZ=4#s%=@{ojb;BHkU7GJJ2z5QX;9gE;%^!P1@zDo~cN5iOWw!y@M!=17%TodI!zk<o2vX>0nfwPLWK4rt7#2f@uQ2Uj{ad351n2h8qiBcRiUO<JoR&%9gUl0sd{@d9zn&tCLg_ZlL(%Z{(!D21{nLWd8n42k(<;~bara14&$^l_NdmYMSngeQtC~pv`{!-wb7c*c)xjx3;g}Pd+xwrkQQ~uAy(A8S<^G^($BFB93yjW#z8b@MTpGoF$aFM@+kjpC)))K7-A8fC!Q#6b{5Pk>FLrBi!15)`Iesrb%wr`ak!jR7OUTkyv?AtsQV}~x%WETZZsX-Ql}p<2`<#lwfj|_)PVd5N+zt7Veumw&D`HgHwCHUYAT1AH#VXUc4;fVZZ8=>YHr(Da0s`+(k&K}*huEECbth1*!2&Y4S|y*A$J2k>%0|8j@gea!PH7n%p~$=AQ}t85&3W+LlX|&x9f3}2NH^V~lqq;bY_kYF5cE!mf75ldMSww&doIYwCjpTLRY3Ncf@^zdCkTXu-LfR29#CA^yI$d$5&ofo88YI-^x#B8QCOn-Fv`(PWl~iIB!+jqk!I-?7?lgc4aVDnFyJ2qCyd2?-_YS=C@i$_+wku|NhR<_1de3+?yQD_#BBhE1NUNTTXYJGNAkbxS5`}Uf^Hdqy9$W_<?<Enf8{$B0|}huozh636vqyi?pF2VplsiKW_#H}kI{pplOjN?zinOdK8+<$uI&8Xq!m%Nzv4dLYTtW~3}g6e42X0c$yOqeiaLI_BROWE8HfW&GXQ-a1@Q&%xAH4PoDjhi*Z91-?+#PR#7K}#)4#|1Sdaz+lkK=gs7-t8B-IQs9xUhYWKDR2H)ZV33|$7%!JcmfLa`V?Lg6N_qN^$DZuh<;gLPA!05}LLX37}Ux)lPb@eXCjl}|-JRROd+dmCZjOfB2=dqzm<SZaW7I&XB0%x$C=hP%BO+?W07S8eF5g*aq74=Dk3;G0mHGfU!(rr`pe+Gk$6S*4HPSXoI1rW=)#e~ogNP~zj%(ZOVX0@39KIO4oMeF>Qs4wH8N6l86W$)$;A<$l7Sl?5*Vgh3^o1Mi0W;9TfOGPQ$_E`aScAV^q$0KI79-#kz8EC-Lh@A`pNte%T&d4zpfnUIhu{pPS0_g;x63!0|Xfh2wc(d7j=;@nBx_=kYE>6YY(XQQywuP_e>)BLO)YO^@FTR{Vy8rr|`g|x?TJ)$&Qj@^eUURenTA95fph;BO}wg_Xz1foe<r<w?k0!1~)$ep3er-g+V8jiFE*Boc*v?&Jl>h_?a5mrF!jM=VIQz3Tyjt_$YJ3EY!c{i-%8l$_#E<_|VHMawYzAKJmVQ3YQ!9Q4M{IUy!+l3#5yMNyg7qNs+iWu&mh@`PXL_NBLhZy9$c+1{DT`d0FCewfRiuS*xd+Pt%WYGlr_5dI%rGy)~iGrv49pf<uZ>u|u(XUkDpH*wiRJ<+CjCg(fJPNjh9=4p&3wIYiAg3#Z85bFBh#qk<5Wc@#R37%5-W`6sVt4Et_u2aP|F81xAQZAf=S+jo8WRq}13Nbe`MR+|SZsl%tyEdldtvNZFYRu<>lfyF>~!SyEW545mHW=k+ZRILYhN{m>tvU+9=5g!Y1kv{T6_FMX;uRq-ttxXc<2AHI#Z3P$!ncYds;I&?X&*xpRzu(T(B@Wv|04+P3B{@T*OGL6|^<b5!7snnKN`awsiA^LAtqgL4H`qk^sN*)*ExN76=`xYvK_gzqtdiB<TgTNgEs#UL;qybVhisZ#PJE@92>xpUI|u#`6gsnHtJMS=$bsKZhN7dMEy3R+v)%R50MlvwgL}e=~b+!mvx?DN9@ewp1bt8W?)Ma^o{;j~5lxwQU1X0EL-{<GmM>*wr22TvCWJd!SP|T>tSq4dGO+^Rv&`(ZinO6Y}M~xL~Q$kw0VmLeXuAV8c(Ad>6s;YxF+P`0ftHWue2up{c_SiJ1k=7aYX85Xc^N-(Wp7)$4REl?9h{C`Q@?HW^+g0|_ODE`N4kKnZQHN=I#AI%kue$5LJSe#t7~K#0&z1poL%i0Z=$WL;|C+M;u7)}Y9haQ+g1kEVJnF()}ik~x=O@3>l^=Ejw5{e-NixXcN4K;MQf$d7*ZiwVNPKTLrxivtbXHc4S=^2y}FR3+~r1aG>DzO+<7Oh*t*+DeUU1R5pf+Xc;yeUFOia4)1ccM*Esr?+F`gPdarI{N_mv*I`kOO__H^C<f19P9gVi*<$C*5`&8qcdY(C^ZsIC`*}|l5<jFwndYw*bK>v&qtnr1sLCAK;AjCt?nQ-5h8$U7&<t86O?QC9<K!CEc9L0_cwZe4b*98Sm+774-DP>4hE$R;nz9vs~12ap;klfkOX8dEpplO;}3xlcg+F=?QaL>affEfHq7eGk8?bgg$kNJwUPrY<w2s%J%-fb#>WUTsUFWa(6Nu~)+te_1lksGy*v-naW7J7OYMs^TY`Kqcz47G40e8K_sO}1z_&a~WS$}K7g-M?z-55yP&Xj$6i)$$QMp`Sf8G72GiTvH`PV{Yl}=r2k>9%18~(~@kooboB3^lwIL*3$EUS~XyU>knDqPhrT1`X|83g>4P|j&%ioY0<ieB0Ng<7yyFEafn%V9_SI-j&7%j2P7n|oGUau#iBQRr52&MvD+bs10Nx?8;nvdkZch#hZ0Dd1IJT)rnBCzmla8ce%Z`C@O=y%MehjkwISqDDWa#c1l72IEhS_VXCuRXm8Ehzdid51$<LPTOsZ(3E{Yc?xawtvJ1;(?%n%V<a9<$lA3buC(&-cTG9i79g)Z9Zx=wtFz-e|A&6abBxEe+37Mr92W=qcQ~G7G?8*!fk{&k=|4&rI~eFD#&WUyP{%&o$8^+^qO^pvRsp8+hzLWAwko<>tJN?D-g<Q)tcTftU@|_fztdn6<}#$Q+l^$<NL4TYE)yAB#<D`seZ)2!E7|fwS~jd&5=1mwoC#EM$Ak4PtnKJtRxO^|a#~!r%66@UP}LW|5J)}xo2M+7;rN-kQ{2tDKAt7d|53_ITF5k7?K&>s<JtqSttIk>8^KIr^RvV<5+<MZwbPFmi9W8KocKDC8<lB^j%Ts_{BQ~${Wduy>H$9c<z52i_o;Ou<;EFmYHTgqc$KBCrKQWj?XDn~Bc?jo&y&Y@w|9qkC9W!W>L8)sDFUXq4nu?sWNj|a|GFA2Ba1!(d}RVW{p&b%#=d%Vs*_4>$S{5ZCH%w$xncYe>x(FcATiIiYf0qEtNw=u4D;3uG|~0*O4NjURUf-h1xy!;9XQI-rumH}5s<F2+JAK}96v}~UBOjs1A+-o^=(h6Qz7V|3tc^=Llwy8%F-=JDQ#TDORaJKG$pDU7w_887*6n7<t>p87#7!(b=L>fA2#c*2QJJhq3lHfDN}H|_Vu&frZpXp66A<fF=fPp!lwYVXso#CL<NH+>t7^h#j5h5OmhYz5#Lq2@6sPSzeb9&#n6O>DAr(d6k3NaQ*z>(X-DBhb1VunQ?$z&C{rv|+l}uaM$UC<>;bayCnVjLx!J(%h9%6cb}~(h6vx;^fpmrrHZ)#v`-(rf?>Zs3)SJ4B?e$^J3G_#Bn%4p5s*1pz?X0&L!5LrflSkSqcUZSt22eMhl-XwA;MP}Dvy>U^Q0RmrSN+@tIl3hy({rGP%N>R1Xp%V_&{{WIV$gDT`M3QD3hfQnAW<(v#AeSzzqtI&P261#GIb3_O$iG>BWiRcS4sC7DI=j&ibR34&v#}4tihb0J)t}ZLZE5u;Rln>%>Nr6XO3P49MNp7rVdsI{R(2;DhZ;`83h1r1N^*1H~fi}l1*lW6AJmayKl}xk>bEY2+j8NLaP|3ML<Iky~!YBAo2pG*)my7KR0TnoTb!uAaiXKZ&5YlT^{H13zD`?`sNmkn{mN&WBNF^+~^CO9Seh;h!03b^DEFzS9_6K@aV%;)nrvWc~)#3$ANIZW+o8YG}JWjdRf{tUl4w`xa0Sj)AO#zOUP81r!FEWo#~DUg>>3XcTA<VE{Bnck=FlP^1ty(`?4I}?YY-%1mSnF-II(sSR1Ptxa5M<1b;XP^2V5S7*&c#g^9h3Ty&CRf#A6N0#FySCSJbx*}}xGY(x(`xaRR6YsWT%L8WeN$eqsD+a#OdP+c`pVQl|sOTG?Q;qFU^%r!MyN(C{&FX5|ryIg!eOYfp1o}Z)jnieobo5Md6LBG}lM=bECfl5H#VuQ-%w7}D=(4;_h%j{1oVt`5n0cZXBWFO2+0Qa<CUjSeLTmZplbeM2bdhKTuA)c7<)u)W$YZ();7hV+;7xj&`eZw1}5CXu`AGmNgbT%r&{0$P?D1{64^Nc|@fYM*Yh^Q;MpkaoA<U?z(UF-uWMb^dGp=$^Z3!~XG`7BH#LgR?t^Ouy|CPP{lxDbSd$$goI1_m7_Y%vkfLa>Q$D8h+PR}qge$`FV{W8=aKAxMcHtdXD;pJ)hWa3GEd)ToO$l?6A*Ac5}JA`_Mn6S1|eflw8NkC5Ul2ZL;*2+<%DC&u&nD6<_R*e`D(c*Pqb$V)Pe9qZ*POIU)7u@2`9n^5H;7=$0bS8#V%zGWfQaY&kBKK!9_+&**9Ks6$;ePC2FEEC?l2vo!*zOaf;hS={wj{Q`l5SR6R1gr6oG|CzrlAt0ui9Cd#nBmaNgC7l^n>CoE7njFAf7}Ye;J`RH=S1PmF+sY~RG?(sZW>M>FjqF)iv~|@V8oyKxG*~~Jd6-D^*iC3K$$B(h&<R5BLRcms3Ht2ZxSH_gvCgZrjnjgYf`Xekc_l(W=yOk>HUWPFy>T`6klBrR%Dp5py-~>e_S*`rp+MwY!(Q}JZ}d&^-*168mwA9%7|P~t~t0eMmK_p=K+14^R0qz#sh~ZP0I`_Gi7m`=D*BNNK2qDwxq`A`6Yu4N<YmeWt!k9JX+3I-Mpx=4dTFIBac3Slai!;)cCJjF@s>RmCNV(JUgt?h~+CyiQQ<~FTi4EwZVM}$fZy&{y0VO^^5@fVT(o8U`9RZ)PAx%;5n!Dj7^L8>O$L9TvZcDSF9}v8q_g@)yU0=6E9i$E!@XiDCH^$YjJ<+-RMM0<{G(c!0kmkt8(K%rMckscK}6;^%mq&RCONmoFQ*y+`0wF42Cm@o=<drrEd?F#giYia%*EfERi7vHNG;5a}Yc^mnYPgo!G>#TfkEu{z_h={?@>op9Td8fqvRUtpAax^<;tvT7F<oz?cV1OJxGUZ@^Xa4wa;I$w`cg5B<S7U9$`6J+L>-+ZhK|lR_*M%f5ni#qf%@y1kpa%K<6r8~eB0VrAZz)smS8MKYWv_30A)h!t{X1yX@_a&edf8GU)#^Hgvd$J#t;Q$SQ8_*0bJ=O6EKZZ2CN7Ns%Aeg8vS<!OCtCRrPb7oz#ems44@J<-J5_dbZW-3^jB&dhE7N&>Y3on0{IU9v{S(#1B0)V02bQ^9gh%2MDS)-7#k!J^R=PPGW40<{t`EA|BZH8O!Z>3)fzP54$I*IDdw0p&ZTske6WTzGgnfX%ZV6tjhgl#Y;wKLl0Dqo+>~x9`OjBU<Iv55UyzSQ`Ye$UeQNEZjVdX81<C4xWu3R%+)rYMU4JfFx{6&oVH3?7fU3@{yxO+A~RH*_Dh;m<(Gz-?gK}vP0fOkhG67$YvmxMC&jMud?huZ{LMPY%?SzuGSRNh!YaPio&)x=op<i-d5sQEOG6|{BPp(DvB)q_a7#9vHLQ7!wEmSJ>`)*Mu(s0`3DR{rURWbtvrdI?i>>ZYXBO7mLkW^-t@mspDwSlo)=;Rx1v~1Qi@s2@Fx9BOd>9Ze-$^i!(dZ3wuHlLB2wf6=`n7y>Vg<yMCp3?mb8(BiKaCs4DF*V<6J`slzOXIjg{Ogx)6f3pF?G`FlR~GA@t9I1J{}05k7C=h-7luL$Ow6-l_c;MTNDvkm%1ZXbD7yC*9AHI*jWxO2t}YA7-~+x+NCxM3K>wBb9L%iK(vZX(rD^*x8mSCWiAXp$F8<Wcfo!jO&u#MM60y7OSR*BS>z4ld3OaVupj_pPLTEE{0J9*mJ10K)j(Ddqhw8b~(NgIW_u=P@MZT=%zamlKI~Zg!pJC{5k<dr_#BO{ljtx7~V-7gj6L!9Qv(8+KnD-AFA$&PE+gnUK@_S8`m^Uf}!`O1RTgbf2+emNnj~^iLJN0$P?uA7NM~x9_-eb!;RJxusOHe@t<r;UbKHY9wL(_v7NX_bZQ~D@ei_Kl;UxcmR9Monw=EPszfSEfZ)S%G2gNoNOto5b3oNiR-8TeUb!0bUC?NOJH<1Qm}Yx%&MKn$l#$HhpfiUW7gf=gFV6|9+caqQ!eSW0{@fs+UP7)q1+J3<gR`n;!XmTz(pGS8O+<0-_5^=)$}G!fM&s|49dIAX-R#Q*gUtSQeG>rRAY8%Y_&fnq$W_LVm&8c+<lrlnG)%?R{mc5EO1{r^VIit!K*e~mKh+0`Am#D;rje?5D(MFV?U-d$QuI(OUU}8KBgPx<!YC*^gY_+=QHnH0g0YGLKVc#Ky26aD!;~Wcn5UgyXAqZ$Bi<BxV3JBTb6J_3t(b~PS+f3v94d<^o`^%VwF&89+_r@C0yYHlpwWAXuP<jqm-x_z>Qpsl+W)MF496_!z%flw`;t(RRhubZ6l9#g+&Neh)Oid6eZFx9L~;El^ktLmpwGqL_BY(hBD@fr@_IN)WOTQrlcB60(5M2Rq+1zbNliEGoCE$J_gxeUppis>@DlZSDbDYGK#itIs1zdfQUC(uwEkXa*eAR|f$4MwzNNh>hW^^&u^R3%0MOb9eG3E16LkRr2d}o;XQG_UjLzy~_ks<Ls#gc#kLMgQs7u^q*t)i(VRx(+gn-$BG=vuJHS-JJYYzZhHdq&VoY?T8E2lN*gRfG!vj!l&5~b0oNJnvU&hNm=RrLR)hYX|Lq7M-A7Tf<}0Zu%HxC3Y%z92nq?~|N8qDa^j+uJI_DMQ-)29EZ~_<BgiHJv!Aj$3z?k&6*?{GA94HJM+|P^=^gJTk}l$9^c3uH6@o;lw@q2$iSkfD(jkQCMQ=cXD~e26_*rPvv0Iqd?o}o-mTOBWr(du6%&6b%uP?9gEpwJFZx?Tl+uhkO@45m#$0x0ENJ|riAJi-7Qiih=%7o8OQm+Nv5qYA}cH&Pk8udb|+O&UI<UaWFRT86P*Lv<1|LU`W?r!HdK$O^wO0tbhRm|s@F%%>(J0ur55WzD4=nfv)OlrN#9vMjMH=pPpmo8v5W@{DIS*!VM!V!mh8S_+N`=@cMhe0WKc#4=U#LcNW~p25f0<^>CycrX7_hXhh57cY4Ftcj4Kpyf1`{Fc|3aU$9h!g?T^W!&{Hum5db%uoB;&XCYtD0205#m89$mbtzcInuVrK_0A{359)L}T0~<mCjBE@5>f-{iaR8c>GD(?|3|TIN&g}t207L*m04+{mm#F3#exT9!s8MwBccC@NYQNGf6Ytb0PJP_2UH#riYvk>Fr91uWRAihhvQ5!1bCc}g9X6d+6skKN60-Z*19zPp)_m1`S}Dn}=Q29EtTmrG$}-;3p+jz}SWY9f!)DU2ootq|F`-Yb-S5qm(Z`7ZD2DPYiqyUGjm1*AhQ7I90dh80`x_XZB)h8;dm-ZuO>0cLk-Bcn+7&-{du+>!y(HJ>s(SR(m`V2Q+{;B&GFf(Fz1VDq^|SUyC}!yoy$=is0S^ld3JwPb3DPzIBO~IVp`e@)5Fx0zuz)BCFbT1;MYKyN9r0~illjb9jLuh0&8l}%UPg8_OCi-h$F4IziI{PEu1RY(yw^<RXAObxsIfJ+Gt2?OjDR?!9D|BzlRQx*%wdB>L?lU)v}XcWFOY&laN_pMWZKiillV)rz-7(Bbk!GpkVicY0S$W?p=92DR<8{F@gww-aoytgR#5&h4!Kmf<v?>n$>gJi04S}Vp5%KiC;*M8&ir!58FN)6_!QM2pi(K~Q*Kz$`|xSXFV{B@Cb1x4M>v#neoB`xqNX=dlHQo3C+qOEKnJ=TlyFH4vPAD3&q<-DO@5wRJcSGD|9awlst&RJHAKa8FjAhM8rblQ;a7Ums-92vNU7UGxrOcbcU7lx`ja+&j>_*z*OaJXn{L4^O-d8B&L3Eq5MT0MTVL$%A2c!LVLA6JjpY%pNwh2QE(e075jHZn$5`(i&n?g)MiB`Zm^r07Ry%ir)6LP#;~)Lolm)#*zp<g%NTM^Pf-CFvNj5?gxcx*gWMf)11PXD_p*sZMxG*x)GVQMR2_~|1Kn6+HiZ!=+=n^}7`rA4zEf^$7UCCycNKmOGN4Q-ks9kK+5gb1pZP95{XJ8PvE21NoXU?s{5Bw2#(|n``sSIy>`K9LbD_ZY1?fZ-ekX<G^Ye{Uws&HQpdI-WFc~-!%Bv^wUh*RlCTyfH*=;v$v34tE$d~jTgp-RYx5$wx!!0PCSr!v;E!6w`d9abhH6>zKnT39&Qun9(W$GLIW@y;Dj)F@>`!1%|Fqr7?ya3nYf2Dk~$Ae?_${!6ST9t+~RA6TR12%e}jZ`*$vTSQDXsJb$Kc<M*()w&4)qWt6SAnw5w4`bV8QWcH4&O6591Ah!vNA0LZQlUXGZA)FfaG)x6F0`!+7t~Fw8ArL1=`=Mr3Gf1Jtc<0j{-FrRtRR`rX?MM{)0Y1V!3Bs1Bj^Ya1@kem=q!hxQx4G^ft7pL5R(}}&`)gy7bnkngJ$}eq-L*sqe2Z!G)gHR;n01<u{on_n}lF5T8=DG;smHqazEPdL;Qj(Lz(1(v_$Zjczjz?(Eb*Lmb~dPNw&|C8bG0Oz{Y3*U@r8!27Z*2DlD?pX3_$V13B)g^mOG%tUyKi84As-2P*+2ujYLbLV_v{%4SGHq^6Zg(PXp~*y#%pSl_8OrfwD{&1u-ZytJ)s&wvQ)i|&oY*EG)RZSQeVc^8XybI%}@Wq?ue|AzIx>J1aP>YAUJBO(mLyCl+HE76q`P8f#Y6kx*R9f&ApS<K2d*a<Oii$nP*7DFBZjCWh6VEpl4l0vp5=e`O`hGtW?c=Gx+ZXb=nGaXy`>yny5+JfC9vGkx5RHP2erh;Vsil)GBD7fdZhiRqA$%Dt$jQQPn>5sKVuxKK&W}lg-qsVX-1R~7g4I*f<5lsR;L}@VZ7`F#FoNGaTYY})FQIdPYn=H0It?lYF4%pV(1MDvVR+2#|Kz9xS?FI*Olm$kjvC|2_aRx$lija7#(I!bsNlWdOy^@5ULAY}PGXOXMHvptxjJlwju~_PNeX;8&t=Eff$E#kb>e2_6)uGP+H{Ed?s+*p{-PxfTGUZ$nWaDF;3%M3Zsl5VS0^4oE7EFJ}xb%twkxR@$LS7NOwk|><6pEwb*LB|DUVUEzka2}7dI?J#kg%$%1E0|1J=>^aEFGMk40q3jp2VE1eIyn~C-kfxIBLqFvDw>(9F713@je`iU*dBC>I$SczrS`f9?`iOT@sIj?A^l>f!O!ZHno2@4c&W-U%*2N=%eLT{11L!yVQ?rorvoak*1&x^1GPo5P|Qgu{N95F$e*|P@GdpAwmS59@5Zg$wU${LnI?9EGiU+Icu$$%3uz!k|2TjL^JxWWFrIe>Qz{E<%tO{))sg@*BGZ+2gtckU4m;xNmxtF++eY>06;!zWSYV`6_CtBP8$o@+heng_UtQTswEEhO1Z~Q`b2?7w!SHECB&<6NTC~N?c=z_Kv4WN=an@dbtmdEYh)zkHW5fN4O~@CVqHP8s-M<%zNZyCJvqADFDm$MWF7a6vpXqzTt*+ko%5rOdcbh997hEs@_iTxq5yF7K`bGh2bO^B?nxKbE4QP;AOI{b3Ov`fjzt289H0-o<cYUI?oj%U*!#z092Qd;@F1}cSzJbseS!WWKnyzCtKGU^1L5j>KUwxr$(D9C$TpoI9vC|5lh@fHyeq&E_Bx!QHYi9V{Vzr7Ji|69W${kX&k{MBI|~O6R7;u?i-z(XxbL{aWt6iQ2%%$FD|Z13YR}H-JcS^R!^fo&Akni3xZWx3lMro(>{m}kT_A~dV(9^4$Z!WxCwCz`>>=0M-XDMwgI`KWDV<Iud2`5^S_B$XqJZPb5Zg){NNEt@{RNc^B|T9z(!Jl1DBMxE9E{U`bJnd}z(_Xlf!M;C6zF3?JAYAW7HMt=rjBfGvcu=F)S4-+dU820<+q*E9@F&hi(p7C-o(jPl6Y4gDm(6=(1<p^rqv^AD@>4T>fja|Y^AML9kX~c4p<z<#UPtyWAULyb&RCZ{uE^$)$4JH)PdJPGRCU&kw4hhmpBYgBvV@6VIo2iPWas7#>*SGok>SD$-<0#q~x@W_BFc&?4F<*hD+y}F4=Oq=?x<C`Oc|AtUn$QNrq)+JwWwkkg(<rq{Gyp$PkM4C}if}$&fqBSzSx@P7O=z0Wq3$bm>&zJl<+Skj=oCCS^W^j7$N81ULMEkZ~biGl+zQSlvL9C@-s}R2C+R=9V2!%%9K3Mwz)$SShHa0&#kT54tr?dyvw|rC3NS6)D)x=15PTK2hOYsZyr<2@ecBDl3tbr-3WZgE)V|<zrPzU)99~CG?<cT$%emkQzV&&r<FCbEK`O`wb``U~RY-eE2Th9~%7kgt0L^odb+gk3HWAc;avQ9~YYb$+1RxwsEdjtT5nRO3>UVtF|5vR#IK4!X_p}@2#eY&Iw`PB<=<u$iImyXou^!zQ8T%t>LOfof-dZ-~p%(2q9<ArDH!lMMarnE?TNm6UpxVd!I>$jm1Mr|5}PSEMNC&$Jri1Dmx@(t0;AQD{l4!aEpgC2jK@Zqh^g<F>R>R|2+>tq{Jz3@EQPIg!hKD$^$1h%eAY+-#5t>V#;_7GWx*}6A1(*a*Q#IrBTl$4(`KH$&mX)2YRz9mjJ*_LJD}`@-Kz4e(=s!U?NhZ_Cq>&6&1|-dzsH#Z0<vrJ<70?6vXS&*b2+VIBR={h}J68u4@oihk`HB(Jxk15%|$S?G88~h0y#3Sb;P}h&Cn<uZX&By%jkZl_B(H-58IsM_pL&B2dsuJrPzA&t(WcGU0J>Y;(*&$_~vYKbx>$Z=9>H&uKD_aTO7HuAKg)hvRu#L1{yIr>LU+3ermfEpt40w*qV(lzK>aUZsw|Ra-`0D+!y8l~+_-2l}W5Y4jw$syX_gcv8wcV6z+Uf~3j;n$N%`JP>PW+js^*!Gh600}72oGJ1L|f<4j{VfxsnwNZwWfWo`oKR%x@#*R9xmsWOfE^WyzXWwJ4syYRL3UC5H0yzTlZCq*`(|B7Fr+{IJ75Xw^Jf=&t1V{oDVg-uIY<!qTm?3gRPf9Npj#DJc?F-kiWr{;l4bBGonX>jUif$B&dUUiC4>6eWD|?xkMGM5-(jY8c*jSb}u~;k?i)*-q<${xQ#^PnqHzG0$zhq#>C>+0X#v}ayQLe8yxy}(5BE2yq@ytU?*~75R0x?U3<ALrw{~=A6NoR~OOZKBiMlzz%@f0Zf8&#zS`BKlArJOZ6LqvErWenpA&cp;HvJD(WB1j|>1rS{cq}P||>kkef$ZcT3?FI+eMh+ezk$369(jjno2JQr4AW`Ymm{3MDn$V@M;T;r``Qntzrb2P4-g{m_*EoE>>b=Q(nukd$xPcmoNxX9AqoE?QI04{7V|dm+SfPcIBZOZ|dnJypd~EH%<3R-rhU_}+1W07!>4wC_038Z4-06R%(qf38S=yWT>AeqKLXfaP#PKxxi|34>Km>>bu*J|&<E8i!fIK)j27so&lu^YovL0D^A0{+~UfyV0D9%|YOnA`X#{VkmWNB)nNu{h;IwnLGcu>(f>73HO1n5R`I*0(FN*Xkv>9Qe$0g(mXv5|jLj=OJi&N*j!uV!QMjaO9LI6%`iu0!}zu=OSAgR~Kj&{z2oCOk+Q>SL%%=>Kix`N-<7vrj6#%2vjK3QWVqjtip1zc-i;6k;hrk$tEQY=fzQ0g;CZ4IUteK#&TdP(T6(FaU|FwU~l~0|8m#d`z*$5D*D|t#k)7s*wX4{JX=AAm}Bq0HN@h-pHdFsnh|&!vYQ*5dITKelM<1;iOdBD2gBg?gmUVLckA-4oA^d>Jrzs#DxnwTcdM%eM3V-650#jZ<QwSRi8XL<Fi-3i7BKM*XS7)H=*nx_bM`G&X`{}6cf$HcTM|G)4x%gIFn4H<<S^gXrof0kr-=315>%oeocJL87`E?ap{?FDlC-KPo39qcWESLd=EwYRL1<e;#8b;qbsKO1+b<H%B9DOEXgsl*~~}9Fj*h(M(8ikMyzG+Bcg<T)!BzjA`YTXQ=Y!G=bZ!{u4+%^X)g1y^7@;5k&^nUw48BxiIqFv<q{uC-E4?LIkzXnWoV{}+i1qt*i9T3+4$&*#Q%JDCMJ$$N2FTM=b`AL_Abu<xh=yv_t9Oe6wxx~Ghx>Yh~XF(|Jq6wE~$iWoYY?Li-z;>Vp_dFnsGK~EAo^q9=pW#LfqC1RXKlC(VH*4;u8{TlCbb7vG9tD<q`=4IYu0%BNHm*O1~#{wLO%m5>(=L_M{HlN?o`198LSiCcRE5Rvck{P+Z>3e|K#txS7#M2($E@&4il=ELd~4<c89qyPRD=H-09a3^6j@;NGs%`0kDG9Ig^1lqFtu#%7}^KAyKjhtzXdW<IDXQ;ca~rm-YB(>#Z1UUvHFYoRBDB7HE-d)62Eyq=+AMhmlNNgU4bNE%&d8cl{>JlBnZ;n(|R%Cm|5z$Rce;h43!MZRFPU{7#>$w**?jw@&R@~<n#%cA(iRk384lwB^nTyLnyr3$oBs#Ff6D2j52KD|tX7)yd-HTNp^)+n~VMWKg}m;PM|iVKznz=I+~$EnxRo;SAkY!s>MIx7uD`R&j>su8|rfs+Zvz4q|)>D)%vYR*Xo?0@e1Q1s@o{OFwa>pb_;WisTZ*XeuRUd*07YqXq!jwjCI_i3YtY-}zzo=<zxUoP*QrZPTUR%O`JwO`0ltnBE|ntHbg2n(49ivk36OAInY@uk`h2o}eOMnj{7q50w{^+PV(GaDUykAO7BN~6^GVRPHCaiKs58`hWJgY67Na??m5rUBqW#8{vRxxCM}jER^Lx`x2uWbkGA0ZevJ2nu#*+3TkKijj+~!QAoIHi{4BRa6`}P712A<=&Ck`O&ZE*%WA9j*1P8iwG)XIm6t^l4=WeU73?B%jG8Cj1%Ko#x9KprAH*gW_hG=slapwok^xv);J@4X!4^t9HR`Ia$~)i@^m3-CK)oA8Cm&P)qYhKiv{$R<N^g!9;H!r(y#uK`-Q>*)hxkLq5N3FZjcVrf8;xCt~TN)Wi+ZVM?|Ehfke#~49MTb7yMFSqdtv(f(HM`4Hfvtq;t+n))ULOZZmPis#l$j4Kp^~CUf{()RB#E;&$%N_$Yoh`^Q+Aqj**>Ho}Xu<|JsPx>2;w%15TDScQWAzBwO?6FSJjvAQ>1SK6wa_1XDPqnRZeImXdK5|>D|?Tz1ZZan8_={=1PPv9i_I8mXJr;S;ny$e;uWyLLrjdncyB<C!#KVxM7MQcA=+z~`$RHLLpBk7<Txqyhj%)05U4)I^t==YLcAXn$pZo2Nrv0Wq*21a{2Q&hJ{BSV}fIa+Reqn9Nc8*uIKPS0}AQIlbsx#C2llu(^gw}x0IJ6KQR63dmP-#8@@v8Bruu89+8n%Y(x-8`T<&(Nj{ryQPxgM-u9M3YS*Hi6kan>>ql3uigXvS22Y$yh#F85tDDQJ7aTVcdjqc>ZOGkmsB0_bppcQ>Ny8W_&k4Fdl{hG3;g81bLLxT+tzC4lqKXgF_nS5sv8x!h;9nk<xWt&de@vzK2O3ErHg1WMs??W_W}<aCsIm+#OPWWE}I*$x4#$D=4d{Wd&XPN=o=umie#ix~^;T&iY-caw4DwII(PU)+D(yT+W)APt1LqGF<MHU!J9^>a6mxiqjNDQ4(lXrq|ZwvdoiA4%0kX<<*l_kg61wOwg@qO*zXrmZ>T*YuN-Rh*8u;xkb5Ta%+O3CZ;zrxh6Z*#6-0W%fv}u=97kbB5`Z}(-0m^SK&cxc^*JP`zFnysq(3UIm6wyH~9o*2oJo%0~#&O3_Kn$lVur=vmkbnp6v2?GS?4leK^wQChJa612dk{XeO5~j5h(AQp%fNc79e2Tb|;(8AaFkwi(s;?01thN*U4kkN!^?o4@zuJ9r`2jw2`|dhZ~{u3=YuZ_5yLOa|M8baAAt&jsb;@sGD&Jm;{g>A!=heH?Pf!FJ72@_T7#rBCZ~G)52l*O#`0=D*e-H3zj?vlPuN!9*B-c26Z2NoYYWl#!@JwQHqW6F>pOKmaTvk_tsK@j#E0B-b9)Ba0QwPz0516lE!?j3NvS2nYZG0000006JJ|UmrgRKmPO4cTE|VhBmOXPR~Cn8hf!e8vq7R3U}58!&*61gFa9W4if6*RRflm?XMNzwh+p}2vWB1Krdp7C~XrTtL)U~Clg|)##><jDl}UWE`2%EfEM0T-uN@V{pqa6@r{0mpg9n7-o6dK4=N#%6&)4A)c0EukwC3K3^HD#LL9+)EcQoZkw$KlxVD5I3_y4X-26wRVe@YoZn|-|>9I8L4AO0cA)d;KUd)5rG3n6gk`81|I)b5S6F8XHzj#8}Q@om4>z+3JZ+qi|py`J51A_i^1bf=Td&LP7*gI$4X%i6n6TV#ZoOI@EXN(ccfDUev-fpGy?*yNFU@JLG+>KSH47jP9xJUbu*^+zLnQH)^-%HseLrzK+M!i6W|BRfo->HD`16pZgrkkYo+TsXZ2-XoK)P+UxG)5$|n#z*>p?HrQb}a?TM?Rm^rN5HzsE~^)#^DM^o93f69Z4H%>i^XC%wHqEa4JAJZ$g9w3Iw6xCvDcCOSpujMZ(>h9Q%_~2Dj}63OmiX?eIoui)B-105{2zG9i+4U=d(4$=Rkz7ywLm=aYgmm0NgHO#mZ~>=zi(!x&>}95A*7hIZ`v6|b!3u$LPmi>4=^d4?uNf^c{rE4pR&vPH?kT=#t{)FhzCcpBY$cPcLu#YFPd3NojEU!9Hwq^qR(vhOm5*-Qv&4L={BRv}sB!T0xstE-F!zQF%rQ=OD9quQSr6d~{hg^X$K==S35pfk8?w^MX@nBs1;jJnZue#LxB6Fq_+x5Pu*mkp}Tf2c%GPEurL#V)|T2^z+fo)HQR%t!cleK8~<UsJ-u;-&9RYZT@*CAE111SP5h4Vz_`_o4nor@ekfte!9h7=eRFr$8zG5zB(4ndY2Nd1|^d-)r#r!V&h}u+kB35e$#(-Qmg;)TZ3%xSr;ikdpp-6Myg00;qbGF1l4-_i{!4VAHQS=2HpkZ!@lty6+3Vdp94jXiZ&l3&zkzZ;xSA)_wpn^w?@=jFlG5A{lXX;v8c{@$L6g0MUqq(>YC8nZwEyjouN~W2!LqZt8WG>WZ;slr-z%dV@+YT5ZS*(%r+&{BZnzt>|p*Bf53=31FNX&@uv8gj%fLSQ(hJc-x6VFZ_ASmNx|RZ(%cPjGfZleSI04<Obw5Sfw2wNDL)9VX87JEr7#V9VAs_1o<;@DGO-Ga3{7uKVcAnwl<Mr;?3rUC7sm7Vnfr*xre`KY36wNvzeMy0zi4Zf76o*c7ZQ+=iWD|{2vp8sXEFNY(X?1@sl>~qbunjvX6R3=N^L9f70TPqG#)b&!Mn1IZrmzl2Z%x!9^WC=}64Ja{mGbv1p+7o0)N04VBXrTFrY01Z33lJ~vGxh&*AyXOCy;=mkRw{7#KnBj0geV*tn#A3&BS=1Gw2(O^jVt!+l)i6~$1&}z8x{CS~VtT{osmIa*{`QZ}XW?ZV7JE8?FtPkoKwODYEuIQ6olAi9y80y;D!~NSdtbD}JO^c8Ok_NZ4z#94g+V5lh1*ac~9`AnLgynL6(uVu=6UvtkB3OMe$lMC20(dW$7Z8gZ0cc;Qf1$qNQi!?w!1re#g-48pIay9f9U0;g#c_i|DGvUa>WS*T3nG01)hL;amqJL6KH7{?SEh+UvyL4zJ*zC>tGW!&N&=9xmIV%mWS62&*+V#bMQclDO58}>u70Pr#1Zyu=ddmW%1o3_2l20dq7yib|Ft3oW4r|1D>+LX*7xYmLf>y9qW6~8VY!DWV<&rKtO03e5?BYD@|YXK{~bXV-_k60Uv~dT^0xXlX4o!Kt>=E$Ocm9~Y)}_(y9CD-_+cgl7Z^_-$PV88f1|yvT3*7;K*BTG-kQ!GL)B0yeXmun!+T<1D>5d0F_;o;Fe6~MnSIAz+laH$7G5jrD+16+6+zK!Jjg0d>BN5TK4ViuW`Ir_A*D9SS$gY!kQp2~0SMB0v)2q+(RE>h#P#q;`oibIhlFj0K0JER6E(Iu6GR(gIaUR`qN=<#3&>tM7+hHkF^YJS=qW6Zkk2@$VNQqnYb<wkqPH*?`BQ!DlUg=m_3_pIB%zQbGnFTW6!)q35NxBsV<nJryhpsS3Nn0g#4olJtLrFrb;G(I2O+defV4N=fH<g0ur35)!xjd^jYPupfLW+(i?)QW`V5m!G6;s67Y~m=PhT7&ASaRfO4Q(CQ6JpfN7!zn^W(<c5E~y63wAPGIKiOM_Kwq~sHrtLv>Oy(zFO6-80o3i7(*TKATu%U6q|?tYm*gc-|5<>`7|!)w;$i(p4sZcEXCEt7BI+NTF(IXiWqJZf0T`8#<=o(CCz*d;m7pCMD@H1Hu*!^?q5y(>`HqBK5o?!&q;-oEL5z<uG(Smd64p!EUn##;{61j{LIkA@v-j(NAD-ZfiGlHr%&W7Rs}am%^sQk<jMw#Wn=VoBVQK69$ldnNrU)F1C?Egu1FaQDH73Lt@6&`y+JrwwHW?uP=O42hGcXtx}5JpC=_eg7Br{3<~eDzGP`MvqLfol(reX;-FVHomv_s8F={M%SK;%yz~Hm4&;A_^tQT#I+|#>Biv$M?xt$eoJ}B9*9l+U4{N~7hUDCOkpmSr={SlG=SgVBdm&am|Ku24#pro$r$sj|TH>75aWFVWxJu+<>8L_J*tW~=W#dr71Hmcq{ZJbGmQmEP=3xo!}hHkUfjn;}mpDAaHH*7gKgrzK%RVbRO$6U3CdukCvi9j7^oH$|~xb?2$0u=booXXCj)V@kaxMiQ8U6M)Uz>gKg0n;1H&ZBWHI9;jEBCPI<6deqoi$6p*v`tv?V&Z|=Xi2davo`|0d}GAa@r7Mgz!&<%Z4_Im;r%LIW!h~~9W-q;0~t>k5-@i5c}mS~|3S8k1T=yw`vYya9}qGm7=1})Qxx3KBPXKu%K457Fq7h%je2V*CRCPKnZXWN5%<f<3#fiI*bnIn2A_PK!PJ^JnvM(FaSNRWt(PgA)jQazPa^_1Da3~N$n5ot9K<61uV(GJz^DY+wq`>d3MFbRHWZJ^u-_aF6{54?k8M07t5c8wFqIKYxmndx>_$qt3dQt*SoE3EBx6%dcaAl`PF+zIwUbCZJ9vPCAnjB=&3ram8nBm5PD~$B*?T}hg$cLUR8gdvBH^w5NWcj33xhPBDum>4kqigfV<mI<qea3gX-<<+w1+XS#rxmG^>~(DLKR*9dO6UB&D}=N&0?PDDzJhF$jh6FyrKf#RxQ9t`je+rqTTS*t?sB?=aA)j{}e<|v>aEgDtzYkP5R!_ICPU$TVZ2NA;w`R=}v+5LdBC^td{ijWEiLDCAJ8ktAjnJS!&5W)o^GMQ!ED~nreCSNv^kVA9r@x$hzVq2sZJ-g)wo9-FIsoB|;u$<3tS%Q#Tt@Q9-zCh%nG9iIE77{yGMj@C(3WG?Is!(XX=Q%<kGN*!#nnV|eBnepb@2DH5h$lk^u&=?6xvRVlh@7GvgkmAu3k<K8(IFlj@B6?rfOO@9LSgvOxkF94Jknd`Ef5ZMGeT*s;P9wx4udIK`ogFo~HTN;L-CdM5$F(RAr&ULw}zKaP~pfkZmmK5{a-F+*h5ez}}I%90~q@58D{Y7aBb|_P0oXxvwcaFcHFUrs&rKyhce3~9D0IQr~+N)#BvZC2(6Gy0qi-WVK6M*Q0Mjoq7ZyCnC(^i%EZ+nfaY6>$R0_%nq)#8i*!ECK}*0%JeRER*P%DxLYf2;$Zbvi(fpk|)RrC`=36%Y;CO1MU?29uS}mmt295Hgzu#$&Fhy77BC!Ml}AAfb&1Dp$2RlcVT$h$pjo{KE6{HhIjy3oVc)&_3+BO+JK_hMWx?$0~^q=wfuVU;#d<-en~QJnGXYuS33#(J>?#0@*Wwkrc+FcVe$rL}>A$G}}ANd$S@B?k$=fOwTJqH;BN`JGP3-ZS1xnobCSaB@zI0>Jkb}cEg3g$nC<I81x-$z_9k^-`n3|HfVkYW1vW6K?0Blbw5rF+gi{aR2-_Vgf}6u7j@vAV8GbiT&rJx;Ld`StB;^wN+6m)!z7MCLGw;q{+<hYOODt)=eHmEL{G)RC4wMViB(%^I|k0>f&~Yvl-s9r0Mv#UJ0`nmg(zb=rVKY@ZquM1sI;v=r1#k2DE{UFB6<zw{QxU*x@e-B`pnQ+=He>6b9@$GSK0}Wz=36=;HB$0X0>@hU600k;nWkV<IL|7=sQ8vfhV7q<4Ax%x4h7a2%4bgABnefBYXgX;TTPgcj?1>&=b*c_jGEr#;XV=+7LwJCpfRuv^tWxXyeH0P?#C;vBv_8e%0p57(|9A@D2qfF>bVgWKnVpCfqbx^+yE1davk#W<aQn=ThTZo?p;`n$^N^=>&MhG5b%oj8?1v5Q0~vk8bQ@J3fno;fTZRWF7<>T}h54_%iarI$qNuf&D$OEF^TEP6nF+H3LR%n!F&$<Y|&wYixS;aHgIxRi@B6IS+uW!e!2yvtIGcTfAYC`2yk5jk=yeK)}!vd`vUsK0ObpM_6P@6JyxBtRlrFsK?vX*F*C1ENI3ZgEq9M@+>yTW}6^611q$8d?>Gdp;cl*78ZR#5=A$nhiCIz$*Ez-s;|&g4p8$>?$j<1hB}gB-tm}c@{wIIsHoY9+~0g2nz0-LIPHp&OGwUhism*Pwg}u=Z*E1Sof-&-b#n9EHnm@|7+^6{48~J67&qW&C`*zMSH}kh5wfmG@OTu6w>6wqL?R?mWQk*T!=&<%H+)HmI?7;H!AWoR`0@fw&~0Bu5+KMailArAk`nyt&*6~h1h1l3W;nnvQeX>FbA-%(*Ex!(!!$M*aC_SlP{3IWWzRLT+m;!mH+C99*B94ju}(KykJNs>ZdgC1jD7s%`&x^4x9UzP*3;2c*U)0>1IOwn0g}xm_msL@%SZmmdFOkY%Stn+4ERMa7}|yEP8m*Rnjsdq{Cyr>cMoMbHLu(k?6y`QqCtDu|Je^$yq&Z^O5=@tBVl)C-&?4Iv8O7r`A&?&9(Bvt_X1b@;?H2>OB?}Lu<18jA0s(55Da+qPY#N~8I9@V%?PRWaD=b>ku`DK__1<y_{@{nGyegWzq}(BfG{Ogd!!cY`lt*M!X$-3+dBvp1_Kp6QiK*Ou*-afC>fi6faJDNUpX=7R9u#!*m>=(9E#Wt7Wh+Zl{_aww1YvR*{LP^6KJW{xug^KSGkGUr3+h;FJ7NvU>k>_Dn(-A5k1lZ(7AaO8%fTPcu`FFzfwC!F^1?;nGUb&WV~t;xL^o412ot;=C8(dxq=Gu=O;)GKU@FCA&msU3BzH)7QO~<w{i=cc&KPOjRy~b7jV(_^q6k*d5S?STG@U6!AUdNU=D|Pp-)k*)tsh&1AXNfFMm!O1dT-i&`W-G3U-C`19;u7y0_`tfh7=_i=M(M*L_gy_S<ImiA9d6GlqgyXQaq~EirH)8&6hSkyutmEx8S_x#XVe*z@Da%8EmHn^-4tJ1!}sHqsg!oDLBF8KLT*9x%%SzFfXmdQ#8(SQi48;PnGWmAN=*b*^6HnYa>6sxH*wh{^IeQz>aY^-$tovAk&l)&=B}=bF%;S}7}zDn}NC4q=jp6Qr<<qEb6QxJ}YQz2-xK>W|ddv#in*p$~DAvlw%&8~|kv*+yjOugC(qMyb|5#;98m{JL?d2?{It#`dY>cp8@ps^UPcq!*?@1XaoQVRBcwEleluF{Yo??qcAw9Yon|oM6Ia@Xfj_>F2`GA?m(oscj*VolF6ZwI)5PtT&8ck~4nl+1%_Yc#&C%L$Q^1(0sH%#R8^ybd1T94$}xEr_z+UEuRz!gHS%`5byr~!O)W*G+t*liuNrgNWY_iT6Jfc?sR(XyOfd+S(u(|I%F~wF5q2V8By&PRW6iBIU#4L$g3_x9-700`NW&z!BfN^p)jTuCATKvo3PdcXC<-i>#H@r&_~Vz>pReG+t&wR7)^c>%@sHOii0*|H{Jai(S_GSct6g^SS&M}maGrMY5p;t?SQL=rNBW5hEkbky^){~Cn(S@=HUAJF7E5q0L`G{7($?sR0!U;q;C1%%OGY~2bZOYhZRQ<kX|?mms@Kt4>99U31G%Bu$@3*D(fL&Vacyt$qqGmHp{a}_mKtxiPNlZgqtW)sebikg}g0+EO$$fOe1%GlHCWstCyc9yPejz3)G1a9Q|Ogg_(?3;uB*HKv^<m7ejr{xE<meT}}~Jn935w`Z}w%MLc)24R2YgWH<ux)zGzrQWt%5N^?`@wzWJqm4a9o4Pz%Mf#TicUwg+sI%k!*?QMThC8qUzTG2w*om6#hrKgbX3G-lh6tHDGX@-Mrh?Uzbh?AXMmR$ddLBUL~&b#X)lv`s)I_wc6O|J$5<2Xp{K>(NeaY8vkl%2|r9pO33P0&PmjW(NkBziwd&v4$$<Xl17FoCc#rEIa^XjhzFxdJa))jtlzt~ms(-f>dRcj@H~DLJWnqu$fiFjo`{RgBrfeJqk(yy*-{k?>*<__Wjj#kYrBDekm%FdgOd+j>dtYmUdZ<`x=I)J5k9A44-<vztvFNb&)b;!8Wv3!Bqt!WOt7>SU2KMgc7y?$}JqytN>}N$0n)Nn%Pz%$*GSL&X=p4Lr#<j>=Ab4&xX;*TDM7t^sFR+9*d_fel(f%xnfxx`VyL3J-RFIUe6etU0U}O1Zn2$`x8I@Q5ss`4-KPOyJ{EJT<c-;3nZq|68ofWPgS_!WJ%F?!OW>cK@S&Z~rkuArd#7kQ9{Reu1T#U>Ya`_k25-Tug_>+uZiWqFCr&K4{DR52l|?WGH&tbYMHBx^+hs{K5SW#w2eBAr-(>r843O0WH-zSv8ao!Gw=6<_teO9zk4*(6*zl8sMultR0y$o<2v4o}f%9ZDR!nTmAP0j1`|4FMAGaN4B&SZU%ey+$p6pk~wp)a$AMzFQAjJ$XlBnN%kMf+R94E=CP^E6hS~6yEme$a*IBKsj6CkfL_EhBkBZC$!H+|gl4!@@UBdav1S`Kfez4lFzr_)$Deoa_ANq|*`E%jtXyC6L6C2JB?(T8buLtS3*{e$V;F7nM~f4TD^84nu`e#bgVbPJ3uzdmv4>rp`_aDYEnnNt>;U{gy`^hQLNW<sJDo%NL7aGao5&`xRb_F>Jg*{0Nh>5Ib*4aWW0<&nLxS#mg}#HD^Ikn&`n1y<rQG-unrU*!ir&$mvDp1Tz^G}_INN0?E>M)0yJg3D9HYuaFxlkxI%V{OwcDBvYN~B3H|W3>2K;cb6eINQ34MHNx<CqJ;xJWr{k~0X@fTnZTio3(k;NSPBt3cCV#7~JnR87#Ku;53#<8@qX9&ITlBA~U?|!-x8>Ve~RShzUXi<*9v`g#FrfFeVRhAVrF2EEVule43-B4vm*-@y{86U<7V}41zzg?Lg9KEQi@IS)X2&bUsenrKae>%J$>LI?zfq>UkhO;6=+;C{cl&L6)m++GAGz-uhXLH5b*vnCY`$R;2x25ZR!18~o$IEIEDq~8Gl?}_Db_O@wRmz0B*zc)4xF2q7!O&a`bdmi^3TS8-b>t}`$xWP*>Tl3x9kry@^pOG*X8iqD_I<<;qck>lc=|YaOJSo3sCxG19e;|k{pL(V&RexWoEK9`D9ZslK#8B?$RqvUgV8e;Du)&QOHQT+?bw8!y|8Ma$P?If_>QqA9-4G_Z}u5aM>dQ>(q#pcCsr2l<Bc-`z)|p<_**y~ms+Aio7%3&HaoKqk|R5eYkL?@NePY6ywZVV*6C6c8G#((9(hX~r4l5QFH$f4xULH~`k@viQLC3fbsk5CrZTj(5#X%@8gA@8`BlOKVb}w;$Qe$;DL<DXw|>ANa68BlqIgs>uqF;Mx#1OFMTM#`fufEnyBz9^(Bd>!S-0G-24m`<-3{`oBHZt1xl<5E>0`v=5?9@vA@Zqk0^=m|8dikY3hB)dCE7=x3L&(tinF|a5h94}&IT`ga>^2ig9LChg@{{I4c}XBrXS3<j+D~qqSQmH?00Abq=!dgqk6v?0c?S<XrS3Mn8ELYNGgx2AE<Iq_9lz-2s~Ul@0Hj!HjqWtpO<)~=@4CAvwu+)Gw|GV2oKJJD&&tZ08PK>jYH;*9P|tDyY9=V)ze^?3e?mvOA?J7cSpc55X7}^XUR8u<gfFKkb*A`9(9Yeu^R(yyzyofcboSBLi)}nALR;ugh?4Q)YIR=^vT4rp<6m9{3m3vQKoKvA=J$^$+?5cDWpJS#>`_JIPq#(vLM$@y3hAU=%>CxibV@_#o%E@G)BB=*5d`rFBq}W6#N?V1@l7^wHeoxk9oGxGwK`_SmkQGIfYZkoZ+wa{ot*+DzeC;@(CC+R3NY^_PSc+ZGEWcF5d12{nBXFEdMW`KlWXoej-EqB)vsU-Ebm7dE`N0_wocbg_e^<pT|1@QMxL>odr0e>7XNRoVeYde<HE41ZntXyanwiS|!wYPDP&lcyDW4+qlfej}m=_W|b=fqM8&-NiJry62awLC&R1a%7HQ&@+@)&4FP#zXsjI6EV7gOM;lPk>|Xp|_Zdr~QV|~XnfRXpFs^Cqm2%hK>SoLL`Gb<Pj$}q{kcR#Dh>*Z#Z4M?s*O(SXgt}&~e2Tt|jOEdha$_;iHSw0h(oQDqw6xdmSx*^iY^CJhtEfqG*m^3?q~bwtK0iZ1CO}c6<`jkT72w3Sra!=bdv&NXthx!}yfgVQi*=|zU9jG^{|ne30b$9BVhcUqL_;phXFLjj8mMr_e8wU}?7?e<cO%YD2RMaQV}K`mA3x{B`X<pa{FP>9GnUs-=?NWNK+?$^R<uOHwkhO{Y`GjPXF+N8>8sa$>`yc?W2iv@j(#}=1TDbI=<pS_Ua|p^q9f<ip$$S9Togd13}8-OWE>YyT%9|Axd$jP$?@9M4Gqnw*)j8cV#cGOElNYJsv+?k%F`_dCS~pyRCgQe38M*2X8_vZC>O2SOdm5JcB{^w^vaGS%9UU3k^KeWNBQg~LisSBHn-oc>qF(SNP1I#J9jfRa4yb*J!2@*T1P${DKZr^@eztB!vdT~4r(6$H9|hVCcSpqEI35qd8C1^k^F+@A#oD3rQMN3CBOj)%5bva+C5ae6oI0CT-^yAbcs6P@NG388aaGW8DrTf%;x(jl;qhImN%{4MYT&l6~W46-FnsM=aiE8DchdTR(&|S`)}^W1Xgz3ak!qRa-9Wa;tVy><Q>$aSW}6?GiCv0VPSwT0okmqzF_Bl&!jthxDpLu3$FzE5X%CEE9!f8H=s9r3v~O?GctRVxsw8@DF_|}Qu;y&0Upc2RCPbpB%Msb5^jp&$-GC&16ckh|06ZdPr*|m*Zder1G7Moz;5lwM9$X-Tn+zPQQ@TG-T`IAR}%XuR@-wHC28W2IBg{$FeGZT<Kch0+fO1#nk~hL6xzGtkPJP@c^rLyWF3TG)s$|1QP5f3;gyDKQDcpO;l8u@nGU%<rm!jUAjb0T0x>uqDbvWMKx3o@v^i=;&b1H^LXMh5MEgH2;3;lc?^a|074pV_7swwe?53U8St6B~4CzF)P-q`w1gm>vp<j-0)W`9|B~7xWvORI18oUBSNoX~Dd!d%0H$^ar>~t|ONOX#!?N2Jyg<pB@G1iTOyWNZM9p&huQD<z^3rwI)?q?)A#<jQdWjNYqH~Ah^s2wug?XjY_@dqA`F-|s1290|)>q`oajmtauC2zFV$NrsudgQZb&l>f4Ff_m=>@Dq1_f!>nNhD~(ET{|EY`;0o!bvCB^qS6^F2WjjE8A5oHiaty17z}NB<xbJex9_ZXI}RTQ;5wa{^+dA>74{_OZRx!v4hDiQB2v`wC~L0kNg{>a#UUiHMzcrrg1?z2e+@h5inih3!X^p>^Lcub^u>PvbuuwI4iy=K{u+rr^JR#zQfw&4RE6mUz$Na8x&gzK&w1|@dA&@r|jcl5m#CgKc=~2WMC5U&>^m+O>AQ`*J#GS-Yo;s+b41|2pjhvNMg}8KssNspoTzx4G0fsfwvd49F=c`%5=1(eqt=XQG#p$Pn22;tu@f1YJcZG_3gVGI=l<p=p{rW4Tp8xKl55RMK0PGcntFw!=X{t%c9oCtazTgp>c9J%}6Q$1=O(fpW>IH+RI_TTz^IicrA!dFQJY8A=!{LFQkCQi6WJ_PM8N65NrThPepGG6-%#sC(!NtVVO@-So@}i+BU!8G3n!|r4pKX=snj_E(w9Ag@58@3Nc#hhXQMR7-|oxMYxww%vgnp@3zxn9b)z~Q;rZ1Axdr9olo0!YG4nq&+(enCS&R35Z!>8$(~vdt1Ngy<{pGDe0Ml@4o6N2H;QHnQGqaA9bl6LG2aG%ctz=fK@+cmb84A-AMVT}PS^No5TUMfZ!m2BSq6p_eB+I5NsRAAj>hv%rmxpMUXbi?kW1NW_w{9MoG{%6<HYA7s3v(zvKEorPD7K_7#%dg$2l+i>(A4NVZjUYY$*H`6=Ryspvu#LiPZlabv*$J5(SJJ+^qGa&82|0U18vRLD&&yiJ#vH&29={-pChr0AQ;oKgIP!s*j?4=Rx;?X3m${8P6#k311_tFz++b%Q2=@X~G0yBR&sW1m+npf^}iTH9`ijV{~`Pf{V!;h=c%BwXr`~j75ah1Of{5Wgx+s1FC#u&?y^>aZx@34Rew6D=`;95_#x#k`b))fLw!e0nZ*4j>WbEmE!4M1_h2mSJdMz1yEzU3=yta2I$JPbsxQhnX~BR$5Uc)G~@C4XXZ{absFH$8yHUsS@*{OZ5E~hGVshvz4_zT?ZDwK?3<sy+>f~9m&v3Tb;n03u-y<C!5t#r1-%5i7@i<y4e4Llo@KN*%x%^|Ee(_;A})DAQt)0M&arGZZD*`rTK)oy5}o3!`*$YJaRA1Z-)|XdP(Jn3JR+IFecaDQ{cJx3l_|B=0gq$NbvgBsv8scz%IBA{5VxKo8#2O7@eHt4Zz}R%hSLuert(`vCJ^x)RDF(QAC0}6i4+iXDtS8S!wYrn5_CD(svy>eGL7io5!wTT-ZzQMIj{F@cPQ?Q6gqWyyz0rBKrL&11?U0exP?Pfn!1Hqqk!B4Zh7{1yFT1&su#5c1*}PLYZN9^20+<4p4@?^q3egGBuIuQ6Al|y4#@S8nvao^oqOW1I`(14ATms7o*S|U+Pyp>Z52Qztf0(H09L5DoNRDtq-jndV4N?%yUSNr^F?tt(D**jk8~K(ZM8x`bftv&Om#yc9Y>unIr6`_7W+Q&TNz|z$}N}fIcTXoNNCEPrb7b}FM33>I)j#$nHb_m0rl^c5Lt4!-qpwb+>&7w1fL9O5MmXVmBGjkOUx`7NGxBbpg|=5gV(qF58caBGS}0RJd#A~vMRbhvO@oh@fw^67g%8Qfw4y2;84YsrM<?nYxbSV8PLm#m?*rqse4aF6_)=vMNo(;vQexc0vIA%V}>+n9Q**FK`#QGn6GvOxXjK9Frz+>Rbh4lq|cPakhL5*(jL?XfGEO)Wtn00MjhKaX^?o9g+>~~qUF_cU0(5YYA(V)?A7u)i(pgoLA<>g#NH(4Qf|jn7(6snvQj&%H7TWy4Q4ju-%1ra?;2_qjk>m#AZhLIvo9mk3Dzqhm!bw?-KM2m45Q_gTy1PUmI~s7Fk2c2l<dM;xA^ee?o*td%!tACXgQ}fIm<~tK;z8jjF!d_GgC0H2zP%PA4^FW%ZNOYj2!HZ90vo;MnlY(2!+=UJ0dj^5?UMxiS)`9Mc(4{>h$@6LvsPPsenb>LT4B7B-qlNsups52t*yof7z2a<jOD$hR=5Osyim)%PVF<=j_(yhFRjV1`17C?$2OSzEpBGl{Iv4J+ay&_{>45Np*OWNlZBj$yPZi)MyZ6sK%CDEyUQ)Zy8M_n0D9#Ve{C!%i0Fvi>$f;BGW<K)<x1Ks9a=VPhWFEn@t}OGfet7`h+P6ATl-H9x06XGI)N)u#fsr!Io^R9K#7?L5+fzGFL{$m{>Y-r5=J8AE?j1GHrg9MBs*taLQmOcCO@%K-W~wBZ$ly?2}u4doV@MxN}~QbpV_>%i#?;8OBl}ENu?-oio&+0AKmCL;!32OT3FzTF3WF?7N*ve9tye43@-rfQPVBgOiq_EeSOGx*<gx7|m8AaN3VZ`7vI`CpHnk(-wFh#*@CfUdIRscr4=okQ-}sDF$qr2xTX6+F}oxQ7GQp=IaE8A<b7eFyb9S@FiPFe#p}oUzn2E#5W+#MjisFtg|V{6}4O@%wEMESfLL!BPd=^*GSbCU!dM2ogUPqR(oQ_FX8P7LVv434uy7B-a<hJ0I(CBssm=mTDu4XW#(8UU`>4Y>)Deq)r&PDj8%*Qz$WGuiy2B^W(t4qrOSUhd~CVF=&S1ePb6l}Kq@r@s;08p_Y`_?lZY5Wg{3lBV{u|}lvbbMV5v8yFQbV=Yea$S8`{wumI2X+yRkcWCh`3#@i3`~xQ=IbFEbg&55vEwgxXIIO7^0!r&v(eX4m!yO1W3sHc1t+8*=q8J+9T6RN6=}i7uMlA@fCu0FeTbK#{Q5|EbEU|4V1)x;=Q(mp)?_%gxpCF#7_fNkv=5$1In%U>I`)i}ymL6oOqfsN-H!0-lfY=^E%;R*bAO1tx3d(wlmaY~UiYXl19XAHxn2q#+cnu`b;$KLg;Q4OmvnULu(xa+nZ?qz}y!x$nXjMNSAp)b;2+A~%&eOz4m|`?{4$CnbCHQ!;UabfkR;tG;nPfxu=}!87*Y8ye?U$#vEYr?PEh2Tz`_U8>v!U`f1wA}}lULyyY5l@>VG%c6;4JvqVS(OX*TlR+CHT6+$zZupPL-WPt1y>!enmGQTc7w%rFahH83Vz3C%76+ka2sqmB8&1IvEUgnndJma3yrI)ak9LqTTsg6qpt!6I^72zkBvmQ|Wc`3WViIxW2olLA+88(hm%p~@fWEw67(O~L5xUXYutsvkwi2b3+}<af-sq3d7HI=tk~nLyc~6%vMN7T3)`v93Y15{sX%bY>S!naXsRQI*xDl!sid>W;f^Jv@Z6b53>;2%9B><cOa)AQq8^M()XMneGwL7mfj+aWdjSBwm2;86Jqyr+%I6j98ID%36lFz^(raH_|BM(^`FAqCfoYhcjnQittv7luTy4b8Wy+g!P?_LFkI8Uc~TaxfUDp#*dZfAU%xkH$Kjs_#i^kD;B`lJsW<FRnkXEL;mIl?2ygZm$ei~BEQyqf&Ih;w~PnzM_B^5eiylqwKGSlxD@G>!`Xxd9kZXovX_py)s!jK)dpgCA)|dYY3rJM;)^uDKe|QI4!q%BXDweMptG0!qlvAzKAQ@#_DW(Zf0+0FCbkj5a&|Pzdz~O}zMnF%kG)()nqJ5STC)Ppcc_xRFCUW9z;PvM%G1sXl3P?9-%9ok7e)uI?5J#|CUFQDm^J5_Wkj-hy?@j%JTE^8Uk3{o(c@jE<Pe0qv8%9kGA&3_6V4xmQ>?DYU>pS{aPdL^~wW`pa6UT;MPuMh7A^sC?VJ6^juX3k1VKNSuKC#KfHI%_=B@9E=71+41c#TksVmR_gFv%>UherbMr0)?HTD2MD-&IPYnaO$TIPYyxg6tGhuu8b-5;%IV))3~UT@DxECH9)un{TJ#Md_^>9lf&9`Wy4K{7LT^Ze5ZJ7iSnn_JCCeC!$<PlHXfPl9S>WHSRS)ReI!(4*09JExvUtJ_Y_dX2Qv5mZR%5P3s+?Y~Gnk7=aWZiq<(Q2tgyfr$7(QVEw34)ghj&bwx_E*$w%F7gbOz)0TDgn)SCd`h{D!YNm42;?1<;!`<uXYmCCIdgr?nERLXbg9$um@`-m}D_?gz9XBA_RFU;LHkO3V6@J^V*Gg|%Tx0VLHUkF>^lL^i=tKvdw9=D<-GN>4iS__xZV71W6^9(JLo+a)4PCUzsDE}!09n|QUJ@<-KQ$}SAFU~$sgO@}ACoLZZuPzo4Hsh<#0HY9b@b_^pFjmZ&maJMjLG~<X8r4;ok1YLPWK~F@R$aJ9y20UnSum0^$*q?&9PuAfunO4Qq$_|)K9~W=uSUzf0XfQ(N9vPf#GeO|f3P&i3ZwhakKTl<-C2+laOrd9LhS{()Jx$hwSnLqd0KI}6&(c?6=7I<_Q;~|GbB$ioO{Wh{|5C>gDtE#VHm^cfW2e}zw|kWdHaJL7IRH4tNpmVeI&)Qk;u84HWZebzi1>#!t{`^+#&|hfx<s`mnTP`yAe#^i2i2R(iywh|cS<w)lNFPmN{JnO2vN`Hp@!}wgFKkv=#q?*^dUgqQac;9*>qZeO@-;5fUG$}ia>aw*Cu$|!v$~ZEr)GyvJcpSaLgD0EZ)e1Rx?ksER+9rInSUBpj!b2zI9bpd)jb{axlNjA#h8SEjt2kQ?t&_@r4J2fcw&lO@EcgO>jbP?8hcA*h5{H_?mxdPxn-YG9SZNewuBY12Kf7ks1^7&N1Ywp=T*Z0|fBd`<@SbwCejh+t~Oj;@mH~Ysu_orEAAb<EeW-U@K%cMPjW!KmWNgTkvbqN`87Rq`VftJb+u_cWnRbhI_M0nrxP@Cn1#gO}{Npowjl_p@#uiNfqMkQF(`v=VHwY&RhAQF*~fQWbD~RV4C0fdIzsLZ#K1Wgz;7e&6RKjIBN(wEhw;Tlg-@bIi4|aQjhodZ3c5&Q--oYA6gR?T9W~?T%8d`wH+bij9wrKIME~6IIs<Kho`<P|C)8GZY<TnFV(hP5l&rdp*h;g`PCWCpM>n&n9=QwR+?qf4EC;ahGL8Nfp(j4A}395se!m}+;GSGzU{M&=QC+_QJ-&nu9WbGKX{<Z9H&=&PCjhP$ZJ}2yUK<=(@GPeA@6a@^5Fhjw0PApRjn5PsVjo{4jbAbmPCr&h^XHF>MOG{_Tc{g)QBeCRQjF@=+ATE3PZn=n!g&iI44<0TiW~vpbH%rAg*Gdb_YTR-NS-Iq11gwqT=(xhgb>yBIU`{WN@X(Bt-klU^kO;cb3pmDv(0F2uQ=Ekt&!*Vd{MI>oAfOoLm5}@%F&#c1y(%oq<Nh0#<V#rc75bw25hKj^m9ja1X-G^iDpcNnVr25R{dDaSwr&R<&oeu(vUdn8%;+>z(K|x$$w1`Sa~jsr!aEl;s4LV)jdP`5I|<=3>hwaYb)a*@}(p#r;%M=2xQq42RIHa`=2y#^L+^QL=vf<?ONZ2l$?3*HyA)?*6i82`^mz_LKg~O?tR*7RB-t?nJ<zLcW~_Ud?)*byV}Nj_`FbCV&k{CGx(LDNzF(%5lq<w%a7ddmbtim^ra0tSZ=BMaJe2b@VWqBt;s?t`3<%%?Ywe42;Ngd#G{l`1y;Rl@T&runKtN@!DAHw6@xQq3_u18iQsehdd|Qlc9GutVT%>=5Z$x#b%I<L4GhA;R6@q3Zmt^RBhexBNL%YDMd^bAF)!m4<(#WOmeMF1UjuNMsxmj71CL-T#sHNH!?1b;A&8LxOuk06htf1o@yT!#_h!O@Z9=-nwn3mPJ*Z?O3*Q*-*9E00k|43&VwH8{UGR^z<ha`wY4Kn|FFti5GTXHn)Eo}#xM#b#;JkTw$ntTin1y+rZ>rj%Sdw4FANT4R;RGBA7XRJWIbX>+kn_XJbVFa3!mWGBMH-B>v5YQDK8Re^uwyr*e4Z<wBV{lZ#%+EVdFC9pKU$I{Fn}Yx7$(4{45LhE+FD|5Xn-NEox2%GsWTLC)iQ05A$YF30|hHD`L(i-GhRps<G`aS*CWG$O6iB49HuIHg`?t)xOz_gv~4p;^qc5B3f8?#1ETT<j4VPu)H5EzzR(pz~LX7O^LOSP9qF)mwr^)?|qa!B15~oD<TqZR7VXBnp{^=z)%!`^8wKT0|KxAmVT^+D%@0=zQ>p{xDV1Fb90dqs%+jn;lZ2FO47ae&L8xDA02$6ie&1lz|GWz$x#AuLE*WKxvook>yK-KmAI|yX4xvCX|n-P@de{K9Sp#pFCjMBxc89O5E3#sePK-&0S8WNKA%$PnidQR3lF7^FY;@+ET4Rl*X_dhe(>o&2VLyva({PWH^YAqzJA!&<L<kXl6&89+a2!4mU3B2=+8YVBSTBK@|#8{BTRS(7k>%(!+tV4cDxTt`5zy<kI%Jy7^8ys%QSQnKKKgGMRzZy`+{>1+Y^BCNp~kbzKagZ_iqEl;)KkN4bKbKv7tJNMwCTqc%@S+TR<X0Vlkp3o91eYXj?uIo(0C)v_?U>m~>=-rYXio(wPC^!fk7?j-Q8Nx;_~oj>ocCtY%D^ifDK+)2X7aFKe;RXtFg&AP_ieO=htUCqz4zTAdHISd&0lN{co*mQF}X69vI4Q*IoSG&vXrnkEHN6Tros9hvJJhAVD!V()v7fI_ASlV5b2D5N<@6dtP8WogiWG&kmEcBV}SKu2^jaZo+EU(uM8%Hx5Q&zFk@yfmm<gT^#D=&;v{ni1k_P~J8#7`EIneW5%81Wdh1>mwc)<jTb-#xtR=IU~47^}$2}5$C!{-lh<>5f%kUj<DZ9l+FueC?@v3W$5;;j14K=>$d+n2jRyA42cYdWv_J6Nte%80l|ZUt8j=6!RrajQ9*)%!A+WV{)M=p84OIZ6WALjkyCU6pj3>sQ6eafz=gp;0#I6Fmq(=}A@RT<!7wX0sEr~TVj=-345}of!+!Tx_PglhvwQJD$d8|&zlJf&2&KDyes{1R%J(bTC5-=Y`9;YO<#YF%d%siY-5m2iH~YVj{*NE8Z~Kl6_Sl@?-^Km+{QODg$NT!RD~!;glkmO6@3!3U9BffG|8tUIgs(+!(4C8rJ@&VCD7E2!_r`VK<rw)nN91l$c_YJBc5iD@2|q4BZ?8Q_qNRS{=15$3IY>0j2?_^I16P&Ho0y5=Om@4XFdeZQQu6_unCUi2xzc%|@$vBqxyV-iw%N~>Sh@I#aT_loePR9~;cQS$8G2!^U2ruDFemn0M;OX7>e$&9ghV1y(}8Z6+uskmf9{bPVglm;f`tPO82w^=ejeZZw}jo#p;YhZ;>v!gF20tI--|FZSWk$9O&wHi`A|;)g8`VUJSnBOWz-eZUFH#0-WWEfER^xhE^X@<IB3iRe(==WISX^E;yXvtLo=@NBvsfX60M4+MIBo#*EJz%c-+np&%{(EX|S*~kxr9#DbtH0flROlu30c-nyAu5*A-EE2vmFz1WFnT0tHGYgF?biAck%n0m1Yz8FgehCeDP0#(^=V>`w2pWq@!zK3en!4+;&%a%f0EIQIx;EQ>X!Q)N`HHKU?UizgGKAV>(}D{!B{5wW5I?q?nIKe*@d?EAQnbAR3+WAl21>}K~1;Wumk-M?nooPqFp$HS5A_!HfFe0P?#o_lZT3mI=_e%CHjQSts^HN3IiB_wz(OIrLOwz%`$est`9nP0|xKdg?3?D`cv$<h;jqrdzI_%ieGkRj-KCesg}Yv#Amapw%1y&{3~76fYPdfhu~+`skDvCBy3Ovd$oV08RQ<}?KTdpr4`dH-=OAN~XEw~!Dwlkqsqn>qSMuc)Y4s94zT_J@gybN|R$&PTp|y%Eu2CnQV~5)v8-3J&i-PXs}SksUvV%<S>)<;8%|JTNerJg=CTuq$v99l>%n6O*?N6O(rfo0-sPC<qjgh=_R5WFj;U83_dun#==&$vRLhFwjsE;T;h)4sW{y5`sLp10q48UNKAqM?VuphN4jBcAJyW=i;+df&O&RofH+S(TA9sg@pnW6$^}+0|AVOh6Qgbm=no!DG7na$OZ{#Vni%-l5jRa0dpD+&<HVz0T0+`!Dn8d?u^+PF^oo&G!nItlIkVkJ&R4wn`@Q@X>8riE8oEBQ*UZn73-bgPMDn=n~T`kvMlR0eak@#v$^oLD92c=)<h!roNdh0skFz!V+R~?U}YCcw6M~pD$zcbPsCJOjZlX)Ig|nyh&zO)!6+LbldHt>DdG4im<-%_s&-~chb<%{BA(s=21rPhWMo7~M4Cv4G9hxm8r8Qs+1}q)vEN^g>sYEIW33xiSH1^S#nRp|AVw(!r6%ufDtR?g7N!x7!nAhhs_KW4CKNm!9~=~AZB_q|*FiOG#Ce$qlvGk^Y55diDB7)JVUL=m&~)7{Sa+l*#>qA@)HK_?V(Z58gW-_<2WB$0m^$zbNqEl=HgjIKKbDZY{iR3A(Svz_D2#Mev2b5Rv+{5@E0U6waf1y}p(dI$M6|g8A&A|XUgVuxOUfl`b<B>A$e`uOI1EPAH_td8rFc=FyRq{(W!;je?vsm9cPGk+KV>X3Tezy2zUqV1t*6+`oHj2vjmf;iSS&7_$}3}3U0157Mwt6(S=MR`urzBRt!YwO%Cf8pW3I}WYpNnZzfmGA%Qrr^R5CGB3Zqbfgfi@!O3G6Un3Fkev{^}8z@*I;rXkgYP%<}K-m)wZMN6iU!xWT}sALv9P9g#V1tjBP7$hDMh(scRG|i$cjehjPiqXfAgOmU%7Lp=ThGR6t3<3%W49E-&h6xD9Jn?O|;W-%nC|Vn4P)_89ma4G+J~df-KY0QO!CnN$!U_9QemOzVT(E@|mn!!4(K3}?Qv|coa;6g0PjbYIT5JNX#$}I6FP}2(kKpJc7fGwcHCcBK3rwsJeTkm$Y`|m0;(#zW)WNc}GDm=>RqYOk^Tr<i#!Yor0U<!eoClzy<)sQ+Lnw|=3~;)d3tcNkn3HP%Dx;Vr%%Eu@g`|)dr%R7`GKah+580e4Xx;Te#aRzL&)6rKL%{5Q+dAR!iET1lMaGYB?l)hQ|2&LQV@Awc!Q`!;qEw65r7hAI2eW|W^EI82uD0Oup)*7En&Ybr3U4$0%2M`Y+S!i;I)*aMEs&djb_Vo`V!|uTE~O87OAv_j5T-g?NjZ*%=vfGb>3GYN9405{5cAFd_Ij{P%9k_30~;UrdB#hWc{#@J<c^&S6mzRj;%V6wQZZ$?dhb=^7*LO7xp#~!OjAlDh?&b<-*(snq6IIn3ijTox)CE?`o<VKeQDG}#hUB0(C;4?^}@aB&J-p_2COyb#qBcVs$os4A43fMY{`@W3bjTP`6AC$6r8m2D-*<XEGw;jW@5lo!u?RYTxSQ;sR<z*P4aZjRjWjd$3Sti=8%GKQNmD~e!RFJ<NVLXWPt-Fum497Kcx*%JdqVe;shNe;WRFy*j|3x*iG!FOR`>}rHebo`OBCqqvDyjB!P6)`k>t$LCwnR2Dic`=M(EBXDR9XO3C<^*CZX@DvqJzS9egvJgB~YFKVTvKKLOJq(rL8!PDCnu4Uae>u3JBT>X|g4*IG@c2p--qXHxhrKOVg`Y6r7iRQ3PYXala%$ELc)yMKkP7~x4dBwLwRu3hRO?Tu24y`0liP{-a*((9eY_Z6v8%bqWwPbLpO4*(*m}o@lvn7^BRad9@6U7rh;@gVL6LAeMN~V<J$Pu)(^wn7+@XAu%_se;?O?eL}fd5pugGT*A_98uI@g&KgiELQUPXH7{@H5^;d&=@p5`j%-7t<aAd880p)!%UTx!;?VH(DnkZm}mwY#P}ZBshu4e(JLqqOk~eN)paZx4<lytdF;nEO2}635?GNU*XUwd<hN%t95l}X{DtacCaqXyxcA!<~~Qa@XQS{t|$j>*}YHJ=2E3<%zv#Vsz46#Y}LhB_Y%9}rvv&6t;EHm;Z^+%dy1b=8bL*50{|8?D!R9Ur?mNDET#DIf-`~dW!Hm~a*ZA;#(?;oMGJ3x0AJ4C;d1}p3gUYzdjkQ6$}~p$OcQ5>aQv!5JafW%2SBFe2T~BCMCgqnm5@3h^C18R(SdGIih9y-h)t|T98#dN=?t~H%7q&wXOZt_RSK{h7m(zU7&`RS6TxfHJxIQy8EMqNSERkrxn;`IgMyX?SB{ViJc7sy8bxr8PS`R++|@r|w>O17I|11<a49>vxtl5bun3x+Xe(ieppi;hZ??b|RxUHwm9mEbC}}I_0BJJ?+UciRh-(r)Mts2&hAkP+%TSOIWS{|wC;zh=KRs`h(UoB2|1G)=R4KKqU{DG4T)T4PM-2}ky<hLS9?|Q0vy#xG6c>JHTXbEIwcW%UF+V9ziScx(7<uQ{68v9c@F<HRcVX3}c@+(|x@J<8=jyGXzXBlJSt0$moMHk42W(RZGX5R~J6RIbt*j#!!fO6!HN0af!BrB7qWGW$z8s|u94Z(EO#TIYiWC{-f?Os5#E&cRTy>F*X_WU~R0Ta5r6SquzY0(61*QO2L^>-1TtgW^nLtOWNJu`aPJ<A5`1Sj`Ks6h#uuU~Sx{9EE!%#&BT#avl^|+Xk#CWPm3ZvfO8<#GOlVv`7gIl@=mZ%_E2Gnn_*Z`^xOF1C7)oIypK38j#Vm*#CPk5SE`k?UM^qwFcaMjC-fuh(<ek3jgG(k!)K5mwYD^eE7iMd#OK;Hf3K4QZ#=H5N^Fm8kE+wpAAfv1bDOpfj$?-fqw9ztz41?ximX>O9$jVm@sj_17f8Er8($#U5Ua$B6BOmY{(?F*&p2{9nG?Ptt?w|t}}?4v={s`uRkOhmrm6SE9=Q;@HC@n%@dJtT#Dk%)u*w{1tuoHmyogh8>aZI=8}-#HI%XAq0|&%OB+zxB-|9SD|Elpl8Ok(HC95gRj9K71?I1EY)XX@jefk!$F>;J&BILv_9nP4@m+m~m;f2zJY`S`E-7I62CsI6RGKBQ_rMuhgE3M3TK%d9Cwp>H^@Ndg)wYfHiQl)QM*1+~<NRO}bw!5P?p%_ybOUhrkt63RRM`QerIUK2>R#^gp3zZy&(jtSTXj+6C|=(|nDt);w@=L_BNmv<gcR(Kqr5_z)H@{YFzvY;~HUkEG0W)7)w5BTN<7RCFzISsFbNx#n%07&-y|jK#6%=-Iq*`<(=&e956}l4gvFoPqMjn`@PV(OLwIZRQ_!{?K$Y8cBMQ4??@Py!$hOYy|W8PF$Ncdw>E;Jp?o|wlXpg2sFoCcCm@TsxC2-Yo4CcsxeQdtX3Az=)mZvUabu1{-*S3=I34_5qG2rTpv_-0_`chNgX{fT`h!>N~uJx#jXUgfoeV8wy0F2R%!8-pCpPE?VD7&&5dW|Nku)DOg6!)*n)`;dbDJKETI6J?GJD3{eLtJo9V&(Vu9|A)#FE|bo^&WUs0rn$hMn+qBZj^&_^{2Hf3Wag7A-F=v8y$2!(9Q{<au8QSuCpOv~5D=<fu+up#HD9Du395P(5@)62@b6afy4IGJmq_;NN#^F%M<7bHdm;;0>#77mnO8eU=0-I{X|HRt1trv5Eqn<4#unWH{SvF?{R8iV&~ejJ)J?PHaZLDx(^q)?o7@KnDQe$4h00i{-rllOBXGrDEN<Mr23&Z5}v*>ZG`$IteV5;q?E-p3(u>`VBxvQzi=chNhZc~E6H=mA>va!PP@!zc&~cVy;+B|d%dwfV3b%a5;b!uwK?pu}Q<Np>g7zE5R=irg|)_#+k}I$TDD60VIEeBOtT?EP>j*_6ptjnFEIs3$O`=s0L`n-)Wgzk1gHJ9AY?P%N?Lt=!W}l6|YkAZ?52v6cp_ua6TGjia5G0COy;z+VLHshm40hJ~s!5sdxFb=$2>;ndQred{A4qWz_7_=tq|M}<JYvv#Ly#)b{8u|=F15McZ>z<7B;%+(R@;0AKv@<|v=bLzNv()!GVcZS}KHaYPg1>cQS{K-gW!4d(HB34^zf?&hOlDml>p_Mc-`Aht^5KmNSs>a#8h!J?<*HX<`wNn^2GE8Noyb}?%7mMt>gfTW%US!KW9GK4%Kyv~3_2#oC^h^4LsgaYW2a3kl^V<_iONR@kJZeeY%C!=aS@-tJ<iiH|iTIy=f3)PsgUftN!F>Uzb*y-#$+XO91*(i+4VG;lzqiVO5;%eS;Sri;=16g;&DcVO^SRa;s4r%GR}74roZ{y}N!U9?P_oo-T3&|T-iUZgNQ$qPyABYrzapcy-ZEdLj66?K!LyY6+%1?6BLB>8{GdKwgHx$OD?TM*Oo=Pb3T;KQMnV*zY4G2`vfP=S)4-i2Ub;l4^z~P$wIUCuL?e1_w{6mW%IiH?xCE&Lg@c+Fr85Wr*5d!oJth2!`@xj`fUA{dbn`&+Jii%a-oU^4ih((b;)C=*#FrT##OIl;#bpg7Wg{Qg+_K_WM=hi>HlKK%S~b6bCmRU{sS$`bOeE@3=k=VK7RCEnlUw@yH-4J7c<Cly+tJukBV7}dcu<VTaZ0}O7bdpAsIMi0`@-F_dF6HMgi~T&&DC#u(?7p}dm30)A6kQ7X>dbjK8-`(ax}553PM0i<M$VJje{uWLc~>xi9HL2s*&sH08uyq5sr|1G<1nmM!9@Q08M7x_C~c{rfiay5Sk;IYERB|FMgVF!H9Rk;Rcc?<Qk*P<Axd#+O*4{SYj5PI#?T(D!F?-IZ^J(lpG*NKR|pco>V>uF2KH;PpuMwi7_8ZTDb3pC|VQdL*AHgy{ff28=2x|H|q-iW0Kd6jqNM6;SjZPdw*N_d$7_(`wvPG(-|Dvzp!RDJ~~oRk=WOju{=;w2>TmobQolv#;mAjCIp-g5KuWMT8*~|T-={k)XaDpdIMUVa@z!e`YWg>sq6i20+!(6w|+wNbynB~rVUJJAZlF+93pC4dBYgNm7`D{Ke#)t&LxA6<-Dbj7?Z;T5e&1&(>Wm(>H~=qrz6IY91ur+h$<0%z*}m988+Qi=6m^RiPxGoT9puH>ngzy8H0sl(^hp5y#S*WS=7uofaH>R+U7a!U^d1ZA=s$MfGqCl(xh#GqD!IGubZpTPsUr%kn%2Qh`p;t7=u-ST(i0UP)2ZD&f#{vR&5*=HtTc`IQuwye7VZ&h2G!42?bScZ&?Vwl-@fW8p}Mz`L)riL(+-7*<!fgX&(>x1Cq!fZ^!h9Dl58><5o>dmAA&Gtt<X!TDu$2CF@lr6kc~*h4FG@5`%!wY&P&i<GvJP<r;zgkYhCo`9r+3<?T}<?)#MTE6^*O7<KxE>|mUHukVBZn=&|c0Rq}yErAqY2F>fh>pycbh`L49OD7-hWjFTq(6jCL;3F<i6GMGu+64%S0pYzj@+0N`I~6bpi9eBP^1A}q7)bN*av2Lpi8?$Q=7{geG**^UhYTd}k<2y&37RjQg<|oLTDAiCDi!*x6o%fsO>r{Z1-ZfTLTFrFFA(8mG#9IkD-wENWQS(5bYc)?Mcfcz#aXq9VxJ}j>@~C@C#(SZ*0>Sr2p{0#=_yAE8;w=shYx(|!IG?INYelJE^j80;oC2e{Awfzi&4nxH$Ir_!;x^I`@u#<9p(V?lj+9YYy0ekc7T)Td7^JJ;@3zVIwx=ZrJYBV5FA6ot)jPPLPaWN_zxmmGiF8<^+J+FS$Ca-);h-r+dHl@CmS~QOsB-Xy=K~c(S#kARv29XsVGjgSmh?qSe<=l*E9z%R~DAwItIh+H{S4l``*OKmIT|$A!|(J=KnA;hKM6Gi0aaT@uuJTBvhZo_sSRtU@0#m)7WirUF{mItg;pPt@TB|c2ootpnO#UimGZ)9bG%Mn7UeQ=XjUeIk-B-LQLsnaC;C&xxg)Fa940Qh%V@@QG!Xi>Iv;d!7|b`_ddb#sN-i^k59$rEcC|ZY(>p7wy*Cr<j9hB&h6Y$PXA=MZd>|{Q24plPQx;tF-w-e7Qe*+S~Ud+-uL@^-S#!)%onie7Ao_=Y2+vAANj;9le~aq?q<Y}73S>}&nlrqD2*n~C8kqom-;02q(cH=?pu`uh??0K7R)W4dt?VV*LSVHL+Ik^DF?%vI8!6rp5C6GlhWtNX=3F{@9Lg_cq`H)O83fMH-c5LibFVKlw)>7PZ^YNd&vU7)UO5?_0;3F^teuv!Y|q;LU(|GnHUga2iO&)!zA*y86c8}wlsqY%anaIuoAose&&&eT<x1lxe05%G{SH$`-M&!;Eo(nB&9L3eU3{2P)3Mt&o)0#-22Y;X!h?*jYem*soC8Q72d3KomhqK>@CL5@3HM=>6ghs(*z*mmmr|E?j(Q1n}-NLU@JIyW~$8;?w<kx&E$<H0}MR!a@&3$(kgS56%#Q>a^}!(J$QYCDT@^EFHA{?mic&-0>WghBcDe+Z(<gew?NkQNFvlMbm-bxA^Hm=3ocbOJdWheg5#p^z?A0x{`9Ozth!@8#dA%hJs~n@f1~m<oHQt=I7W9JN-qb}Bg!7=?o8ch3Br_>HKaNFGiqQZIn58vzL~vCJ*Wqv2d4{6#Yft9v3hvvvM-J&OBZd>r(UW`GY}nrgCyBokR(s(UCDDeT>o!06ONMc*TaJ`#sw+zeIU<xy*JSB@qNXqe4)gHp00}eK{@?R<VKQh!w(~9&|jnvxqCL5kuEaHrMR3qEDbTvX+NMGM6x5J_0d3UFPKPYofjhRWat-{CppML-a#x6>4yD62Q|0gL^CGMb>mprkG)PRHI-s3Ej%PEYw`tQxg}E3y2t((i9VXj-IsEx#K5*PKI<1td<t&yAe(Qd(HngJY|RhVKF5^<6NE&Pys%1|cT?tmjFA7IgHeQ*ne;e1N`r_5I`0JAk3>t+E=pDGz6sxPbeb1o!_HP2TVWP4#KgTF%Sh{X78jCd>+(0}85UxFhA-k!Ty}xY^@+|rv>5P(Eh+3LxkYIXznr~LTM$SEtNvki7dFKBtntLYVyPLkZxl+u0Z~wr=(NtrS(iv)nQ|vC;eE7`1(hn>><}Rx7Q$;YAI#b6jK2IomIMn>RI3pKEv0OSLJ;Z~?xyg9R7QR|yZj=Kcj^fpUj3pSk?lW)B$Pcbe`hkXbouBN_9YKZFUi>V>PV|Xkp6crF2!nlID;NfCu+5m(3OZ>AH%%`!2UjM?Zsksh`w(q#iGa29zPq0v46W$%0!j`s{-x;rzUkGwtIb@$@Vl3>)p_N=XG8NkJCDzIEFP7``;TWlb9*8i2=Ek*t(JIE+@Y%g5k3J$b$P}H`-6E_=7t+AhjwceiIU&<TpaXZ)@V<ex7na55hpD4bd;whDb?3Dpr$K*Y^T~B%8+UF%}VAeKh$)Qj`;LRPsvtLw=>B+`mT{e2w<CI@kHEVnHisQWtDH)sYnYy+~K(Ffas4hacL(<@k1Nggs{=9{i>x8{l;wPxL`WY==H_(?+yRk_1?J#0o<BLES=?=QJH=Kqoutkdz1T$4oV9DIRLOuSxr))bMaB-fJBJOR-?s;rn|PQGN87TE=057)pI`!j8?>$qLW&Lu5R%9$M`-^lar!WO2-BDv{7uri>CYs0Y7--MT>Bjx990WKWwFP70lgDRDe1MBWyiIPYi$-(tt$+YYL5iBKyv?DGQ?<dFO|Oo7_`PUnqSYsd`=&Y&}+0Nr2hAp8)M4o4bueFLU-uAlH#Nuug!j(sDA@U11_c+o6sb>^%6&W;d&K`jTqxd|`44NKb|Z*ZktIt`E5kq}T;l4*j^I0Lu-_ZE}S5seL!-ZXALlEfB=|IAy!kqML*d=0$SGck%PhwX`SG^b)Zp9XC`rH=6T5i6Zsojr@GUjdKZihlvt2?k%fV5rcQO3rD*^4@^>Q@FbGJzGBo`k&Jl7pcLREK5gh+nrZrKf_OYm?PmqUEhU*fT0@O85f@Fp(Lz-%;4zq#jV6cR^&B`r=BDnfS?Hi^6va*B9n%-7tC37;_;scqfB7$WVEe|imhbDO4I8MoFgeTU3utOT8chJqzMe@r`ZmpEUq;5(`ciWp(&rYGvwypFkH?d@QtiT_{zmc*!*7-8!vq1Tk)M=l1{@P=n}D+%MQZ~N3La)*pxi|z6mLlfOPIct0Z_`7-R7JJ#CB(t#5oofw+eZs(1AMjWt-3T<6@C$kz`I&fG*_jvAbwX0Y^N@@mEKEf}lJ2}&@xfOsY~30KbJ#W1nj<!VfbZ%C(e60SRVJc!>OSjoGf@$NM?a^jmkR!BU?h3}V9;W6_I-p&xe20r$+(%bC=2&0v!{;4BH@_?2j{9R@a6DR1<1)u@?JgPLJJVk9Y4e{Bo5plf|j+waAo)nm!A{Hz+Aj2o82SyxxI5`u-7lpF7x7$4lFq{r3wJ=v{Px4wsNMOoGdg%?${>0Kfe3SD#YKmgvF=kK2)Cr(5;?*IcKwR*bn#j;i@qWuXO-&N!g*!nHfexXJUJ93y`U=a+`6NC)Q04f+rM-ai9k!QG$~IyR2(FtwU4!}(XbF7Y!D4#+$fYot7wR<yh3vF(E9(;&kzA2Z6ssURthu|GeftMXBDI4NrN+b?dZWcY)!OidPn57lY4z8fTwE&CHzjHy2%WKv^0>6g%c6IM=CB>wGsS|u-)zWng0~{Usu_wOh(JUF_CWJ30G_i_Y_2H5wpYHd9yo9x!s(NO((eTFDMoAtGMk6tO9OmMrd}dE8moNaR-%NMUkvI}!Ct713T(v?J@?^$Ui8w>pQ`gWmIz0CtNV5_1paKkQCE(}kkjt>Dy6ZIaVPh#Omt<e>%hjeGRMa67(?M5D*^F$w$ObGipUAB;4T(O)h3J(R|IwrH7#d7Di{24Irj5@3KrrG&}mvEK~h!Vm|UHR6lGDywB3m68T1`X7h=h^+2(A6RYTju6l%k%Y%|G8jTcu)D1+K%S=CO_teD0R{0joXq77<v+gvYMO+^739x$D%>KM>3_dYin%sHpHcN{c$aE1wU7l`9_R${u!e%u1}O%DJEA6ulWQVhUdFk|kytD0z<1Hh!5+(OmYrc@N}c(YZnlG+wL5)xz;kYR7Z#7L`{xGN1W{jQ9O=K1A9;u1L_90AfINZ778R9`rua76>!H(bG`Gv)*WOQlUU>OsGIEXOF(Yp8rX;(hg{5hZ);#mbIqTC1Tg?%AaE*4Jr9$-el5R`>DnTb?urX;ASMl~k##^FGz#BtvBRe^a8(mLK?<T<wy^QM!!vDX%Z7dJh>Vm{<(ll!%Lqm|6#<YK95%UqZw5yKhIdViqrQVCBh1*q2ld`sv{+gB@C!vNb*=Og6X8os&Ia`Q*>&NI|(agY9XELlE5(BFZBo|K$5pt-R$0sNlCpx}Iz~&!8Z9Yt_cJfrwLaMtVa5TD+N}jUIYNPX!EC40f`uA{EprnMi_kzds(6SQ^G_(Fp#fNzkt3;ywhZY#zxG?-J0^p5v`i#4DbDF@U9}NYI@W1nI8#+<_n848SMS1hAl@DrAuQ{iW~(^Nn|b5Oxu9WJ?!ZBx~{jOyEZo0k{CX=}~kwTW&D3aO58U3J%>m7d;=3t<eB&V?M+2TtC`Orr-_#RN`4!RymOG#{Q*yXjVNqdNww!Q}PTjGbC94E&n(*6~7>SOsAEt3twh!w$opx_&KT5faP>~x$`fRfK9ycQc-J#?ng8cM-XAbvU^eiB#Yt4>0K@EF$<J92!R7lpfsZb@N9sqUT+@QFhEME6jTpjj(|{x|AzY!A3%mu*oo%|p(QB3K3l~VyO1#S%8W7t_n`+3YsaPa>0Bsw3CnXH*@3SLAtIheH}m1@HR{$EB+)B$-6t#(Fh<6om6>KU<824c;~>uqCDP*(tWSDib0W|BHtzSuB$0Mrf47ws=aq8E&Bh({8Q8IVZ^wp9gsPbzwXeO?+&5krua0l{8UYNadj|y2<@BAt5R@~=AC*A@0U^KDc1STX2@>jjmY&r^++gTk?teF~e~EMbAWR%Pza8ABc4d|kDzv@`9<BjKLN&6G&;NWjArDS{_1}}x+9v8Ism0EiS^)HWV*#mh%d1emuuu@8B5Mfn9M?C9-2ud-cLc$tEN;ya?O*RLFv3EqdQKM%E~>ms-(5m=By~c4M1*-A-THAt#Gr1HhJYRD%9x>#CbY(ycqB-nbUAgF0XHS3-0dhMECyQ}<Nwl5E22It#uRHZSZ%cxe*t?>E;GYzH^f%tj?`zQ`aE)I8dg}z<KMl1-P*Qvp-K_(wCz{lcTA0)=Nuj9G8fsnPY=Y1REx!e6o{FZC<lGw)pyh?Oz_!Y>pB5=Z3;fW*jKEh?zBP(EF@Kgx{qT*G!yoLj11B2S)G#Je+Pq)Q{YyJ`4i;%DDDkHjBCxc%<x!vWkNVgPNn@+U{qz#6wHu0tDgM0c<Bn{X-Q)=WTSga3Dz?zAh)$Un(Sp|#L*CT9r2--xZry$BOg_nJNKGxqAlqTwhR-(nSb3QQnT2kh6Wl7;W-wmDKzl(nZJZ<#bRRvD}y}>L9lL$?Dz)MsprizaIA3KePbCh?H#_9Qj#6u<i6EV6C?H&n5;lVdsFEvs?szFvZ@|C_M+c34LJgvZBZcoC1nO2*jn<W3TdxHVNF0{s|W(BnOw*nzy;juN0Buh(GiO0-v1XK)}RFsyEeKJ!htehMEfsEVx<O6gh#SvwEsuRUeo5Z62YUZ9!5UYAd$^Qy{j}cB^}X#f>GBc4RJ@GgSdmBvsF!O@>=5Y=}69(k7V?1;%m6nF6Cu%Sh8zdu^S8r3T^z_lsty+Rtn(Lp@4P$W7ktPaT;^~tu^nOOrEVvH{z7>y*o}6i1EC~2s1`<Z^eLZEmPap1-g}K-JgO!K|G_c#a7N7_s^3yPEfn?Igo~dJ&2|G)$Nfz5CVES-BdK?nm_^fat0Ef34)s+B{0F61uj=NGkGXr^%t!A)>er`iSf<dT5z_(ELOxcvMX-bSt$#!&1;5kw7$;Ug#6pa1T9L8d~&rUe6qtTpYS<;RN}u>2qG^qJJg7qT3rLv;F!Co_i+;0oVZ~YtDtj#xvHWU<G%}H0&NLTO2#tGUnar=Djo=0%4_e9Mh(M%BgeZ)BdZ#8=gIppajKK(o+i`JtJSrg{ElaptZWu>-D8E&XwaA{p`>gZ88|z-odq}JO6UxDe|!b~n3AWf7R!car-1JhB;H{QP(gRi_(J{7*WlU@gK-ytyU!C3a+shG39D+}g}*FIs@PUAb96lu<%4ouuUqGd*_X_vWQvqOyp~erS*UiLS0%&PE`tx70v?;wT73;(-is!Ht9IHHXwRO--ebg)Z1r*lX|uiJ7wNKfC<VGw>uyXs!!A+SHYMbz@Y5&n6fZj1yR2HCMC-@2{s+*+%vywlA^{@Xu6|O=)&jnrKqt#$P5}f@YI6<#64)lo*x8#*e1DTJr6+}~b64*ut}yYTt%OBv<9!P?>z~UkE~4)DEw8Y{+xNIIS@o!zF8-ng3e7`iW7!#%reMBN#0KV10#ykDL0aNTuCS4bE(g6~*G%S}KSb&(?L=ViIv3~Wcg~t*(SP-$162~b4-Z+~(*f*BQVOg7xSRYd*P~Ie&c&YbOijjP=(wZ{)QMKnG5J@=*RxIVJWv0`5D94liBR{94UFV?>ch_tHkn=qj_VsuB9+UZ>~bcvMnlKHWkp0AYd2)4Yz@%H1f+kZ4J+DMO>WqXjGVPr>?<DXY4W0y+bu+)Bpn8soWoKy%Qum7dXS9JyMz0fKibJgC2~G!e7c;0QmP{p-`>>gX2h=Q9D`2kcO>_uh~@5oeiXIo1yU<~5AU$C=K2IMMc9yAijxRn_coKVlmK67m^v5)1efs$LeRO>rrRox<uPAgrz*fKRRVpW*dg<GfDGSBK2sC76ga~*VacvU<m4;7wz5GzuKyA;RUE)Phs-%brxyNv!Z$LKHw;SBR@^nZN-#UA24YhlYjXa&os(n+b=*Cua2!LzH_o6LZ|9xeOF|R8n7E90el1f-|9gy##Z7W)6|57ql<%bPJ?{K*kI99n9^7(ZK3SvnZMIkpQqaT$O8`eg!<*;@j48<n!ZJ!&p0PwyE}CuPU{FXBx`GLhVK|SXg|m;Uhevo00m~+arydx9VBktJF(m%mU52qkVUWIK@L=t;`i{4URyMmBEYgUx!e8J#>sKLYv-MMX{J&fct@AZXQpgIy@)hJnerjJ{;2-|vznUQnmmsj!Knc-~n|x`=OdV4ctAjSY?*ToYudSLwNfRkaDmQJckOZqS3!RM;<2uswP`xQIqYO8PssjM1kE796%zG>X_zT-`^K9vQkm7<yk{rJ+@}x0W={P!qrN>0R4n(B9@l^}FdJfv;0sk3bO{zGTw|HnW<$FtV$d?R)eK%2h4J}3QV5v(VR-|YAhx(ewJnb3Cv={^u;=h<aHljv_mjaTmM_qK4Wu=827`|kj478WF9xpY1Z@s1Z8k!qP*g>R0@hl686;{It%k;B@Vc39VYGTlP9|LG0O#(%bFX#js$`?HHuGpY)!<xpOWZ7wVUt1yhEV$1Yp<<gl5Ig`Fr*VNn?BY`Syilr}T~ssvW-eLrb7efiEh!2l>N$1)25JGdjxmP4r{K0tFm!VG1VX;}9pfi94{B-RBSyu<gCKSOl~``PHd45ze#kfO@hXPbV6j!K^%ixq00)u|vnv?GO`Rv}gaG55J9A~X2{s@}O6ZCyv?+^;EStd$Lwn;udz^kN;&T=pBAI{$z{5*DBI^7$bbW}9EhH^t(6wX!I2t-=xY%Vzrj6cgA*y4kg7z{BcafszP@G{8K5C0>-0!i+5=O6etem6{VUux|W6WIn3&{8uPC%aKj4=Tb;tj(K69uuDDtm>79Zzg4pmRI()2Zu^93rz$>(WCq3H;8;KQ+i=ExvbRiZ()--sXlZLv~%~2)cL~ru5aFvjh9%G?0|MkvJJ3NC_gxJu`Lt;aMBa13?F>9^DiPSD+Y?u<O{$iDL2PBK7W`5tSQ}fccXuegWrjtRKaDB30J=stvq%SJJSi+njLS^k30sJ!H5ea#4M^Al3iEUG%L#H-4b|+K<exmHlA;eq@O2KN<4d$OIqsgPI+sZ4Hb2%6`T7o|^y2Q6P!y4B8YYJp{-AoR!A5UtAEtUdSqigd<p(OL^gi!zaK^pGq4*MH&MLw+#HPXL}k5^~&ofsT_w`m)lSSuKaQ5G|{{*Dg<TipgiPt(D4}>0bA&wMk*otBPcWGUeLwO>~(XWMsbj4ASCz-3H3!Pdl6(0vCo`P#$N`R+J1ovRRD004yNIa0!`szl%2P-U%|)U6QH*X)<v~J^rl#Q@O<FfXx>HDge`HVp{)LJ-m-RDg%!;0v<jZSZhm}W^F~6@o}@@C@A~4#A1KKOa|45ycB!wcM1c~(p%I8Ld7@FcUU79@mKHVTo!b$B=-5<0xb_@7W4C5ADoKn*EngOGiE7S;+v!Pwf3{K!7^6+nQ9606>2feOuEXD{B*MvA5y4~`FQBWW1*2;<FkcLbH)MiRcfis!3O%i2463f(ZB&KAUR9KLA?NzU+^Tf=?PVZ`PMhWIF(>Uvy<n|sHg|$GSBV1h_wcUBcvIsih7!3wbtjr9kuX5?%p-0R6>nx>D_LE_k5K5)@lgEaz3MIq6nos@qLz9p05*UMau8k&z}zQQjR7s1Bnt4QMo)Xi$%E#J6A!CWk1vKxH-)i~2G;CCC$l;`N|wp+jgqY%5)?eoyEM){!$+apg(w(UK&_KRJR`NsEmE4Cc`7<zWUv0U+;v15Ni%&M8n%lvC-QvML?#$9KttdiT5raY)&R{`gzss5xUtn4JKs?%Ft<FYv0Dn&x=<VtK*`>0ksiiCudXVL0;8r1!NivHx|;%D@VFn9oA8byama?16*JL>k_XNM+?E9?>FvNq57yIdsELGuL=ALp&Ac-Kh)(p^T}EFT|0+!*qkFKxc*>@(T1RMe%)J>69f?X?qXmn#ZnvOce->!!@w7JarWSX~EkDXDg(}y0hWl+*u$sNGWWJ1ABKif5<+msgH?}n;U&o>VCz`+Q5CEnmc5Kp774Iw+d)$}Dz?e}X|DR7r75uum`yZ=ZXEtvV%z=TYdXpyZJ!pNp++uSdY<P)W`E2fxL6PO3Si^tgq8dqxM#1C)y@oqXh6IPa+jI3qyf`Q2$fU6)b%g}TK%$A6D`R~SL_PnO6k*W|F3UnW-7C2Lvm}8wy=Q3}-O!|=Lc-*Kc9(6n;P#a`0^!Unagf%xcHBw{)J!eZ?7_@^N;rwwmT4h&7+vR>&s)k<elc80s|<3LkZ*1F+BhRDn6VnsKsn&{7L3WjuSl!po?`LAO6sM$iSrIY)x<(yJ3VskN{`I)V!F(72dVT~7Eb2rk;h#sj~B7_#^Jnc<{WnQ*zG|rnojg%Q8S!+5Y3ZHpzJ-QQjbi}%DG%wFV37xgW&bhB{H`LHCHI${kOuJn%dp2B;lPBS-n*zQP1gSN$3+@{&~<I=;W3csk#+inFHkT9G5ZJ7^XP5-*<bVv5gEa28BEHp_>>BWm@97g5<)cfioy_r~kaB)S}-=JJegCm-~<|OGx&ZDqbtjv2JCUJ)*;lwN0Sn7|ruMz$mcoi+<WQ+c%s_c~K4oCBK4PU6G4=kmG>z?>mwZZj)$Ux4|LtNh_~H+rY-bxQgP?uPF42+BBMtv4ddG{rSLQDzXD3t>`%5@_QuN)Ajy|59zKSF2CYBg~tRx?(Mg2A;0MtwIsheTn^PkM8{IqNdsRU5&yE}L_qCOZ)Jh#bF1mup)54(Zn}AiR!Ao2_166?aWk8qiYXlN{k<7Jb3vL2xvMA&Ns}brKH(0!11C<utsc~-#&T_2XL>}5H2vj;*D^Tjf_dJMLZ^%lra4g?%f{c~8qCC-de@0Avo#Kuh}LR9K=w@JWK3Wyu<)MHvPZJOeS%!%S7dB#(;nnmS0lqHNJ&4<OXn$=Ajd2IgtJCp)@v!LruTlWQAI7eZQoEpW4%v-TA-R@%7y?lLoVH+dRY>f8{1VXbV(0vAJOv{Mp&2ovdAjgBXv*Rt$FMk?H-z!SKESDdFscUk{K6lJ@kont7jUqYgj>BGsnqhGr34CxF#+Z>^PZ(Wo_+T5FInSvzXHWd_w}hXxRnCNlwt(ig=thMIjxy4;}?ektWj~0yfm3j~!v#KnN-+xNiwSAsKfUI#h$I?|{CeB{6ojLns9loE=gn^ikS&^{g&ZXSEO=Y-}ELi%Z&LEI0+lH0k(bw38dQpXO9I?q)o&$Fp2IDd>v<WM?zXSx<u}2b{*g{_k#6Tr1qL&TLoAjuuKXbiARRZxN{-S_6aIs6v2nS$7AU>J0I1YZk6lU>7b1)0&yEe@ss7kXHZ^70d{TMdrN($ei%hO+>%&VShI`V)sL3rxIIIm<DH%q4Tc|Eh%O44d!ud<%{f>Nvy30Z#kDV*LkUgGP!pHaSX#kZ#FB_kY|PniZwF1A_Y_Iki6uVx%0r5-#;=SlmN8vx~LbmSybM^&0C=0yfPAg@V$hgbM410WTzm>tguxhY%zMW6KE#!Dwfrd$=I#m^AFiALz?)LQW}<cR%9`USnz7$VKS=ViDN|CKf-0b+9e3Uw{qWa9@8B+Q}cte*^7xx5$_o7azT%)$409U4;Fqg0n;knb|K!RPFAdz!HYNj;V|O+cksUQc`hlqv2yjz?XBXC!Cxkuw2&i<B=o$qHOe^sT3|Ri9-+`%{PMS_^gsb0UCNS>^}hayJi;n}*=qkBprvOrwduM<x5}_lbd!?9Ppel41~DSDJg0H2GHiqQGuUQcF+YIhGBcu$>I0f~3#tToBj-CWCwSX~Z|8u?GKpjq9ud7J1?ZG!&!bWcNV8MxBYG0y%~w?~KN7SIOuF8sPw-7|8Ar7Xh~gpj?}0M536oNqE+L%Dcz>njL|F3PI~=@fhKK%IOig{9=y!jwxTeXC&NIH`HRv_@3bj{8HSMz0z75nap>k#J9CDS0mL-4Q5O+rDGb8zQ3y>+~GsRraPsPumNKM{kt&W56@7`Sy(4uTrLD>-NAcxSL&*zbH8B(ydrB-gM63Mvr#4LrH(Z=@VLV;@Hi3x8URthUBFXr7Dk2BfK9-20}Qq%9G#crUh^m%xIlW0oBujMHQJ;XTyW{4^UA{X??%Df+GH?9TUth5W(r?U2PnuVX3XlAC`*!P8?5xAz{NSywR0))dCxwt)+4IdP4&^svwm)&US+bA_l&yg*cpGupJ9xj}c%p9~A9^+XWnQ6?|O<6u*BrNNNk58%sExK_C7F|2^=vv}Q*EVQZ^R)@rg-l1)zatoZ6(9Br6HPvp;t@Q~A-+g;S<%gucjTlN-BJHZ&u*f4Ua#uQqySoA1pCxPjYUF@Ih|p)#Gh-^y?22}>`B<8r^3J^Lu_$16a}=+FuHKR2vB$0Yvy(i>6I6(#Ina8&D$QAH>Q5mX*1C)n~({BKu~w<b_bFU#W#cbA6c>#lT9E-c!T6x!={uo$&BT+8OH-L#(Qp901auBN3af+J_RTMC2rawDbYe-9)Qr%wUB)2F)!%fM|WR}qk~LG)0^POut5O;sdF-7(h<_|NZaCvf7^8ai<tlABe=RD3L>Sw`GSmGa~SCQF^s?aSRtVh*GugABy1GzXd!wLvyT)~?o=j{p7veTQgI8Zkfp(l6X7`*F46#40ZiUp3BtDIAsC1)WYxe7NW|^x4jGMrqlNL2zKi%kWds%nUxyJ8iX8%W=c-MxS#!@_bb__b|6A$XB&>+*XPvS`EBbO=?@eg3n{A0hn>6)K^v=8z{Gz&Cc_y`-Q{__0oi8f}NM+*EW?28|q{=MK9JLr@d_$Swujz_BLrjwZDPnorbdCKA6thw9P_;eMXA~S|bHtL!AP(-oum?UJ0q3U?-^_8MD<_mvLKfWRu_OBGUix33YC=skK1lo#ge3Wt29l#3;;=jwOCB`lKPOTy&9Ek*=lTH4we&%45rXKZo2A8BS_Y-h$8+yL*P`PltL4aQ!E`K5g-r1egZ;CJvJ#UGe~QE~s8jHY=c2j1ptHxRAdc=kJ_~K^MgTTeNg)8Y8_or5FkxVWr+Ek`%wCKO{m-R!lO}t7hyMSsO8@~s06YLe0QGL6(n7PDy&GaIAtvfm6t|#zq}_sW@^5)o#C&J(%ue=9dGb3Xtu-)c$jmuoRB&O_H5(d+lSxY))OYX!zHJp(t+~!I=UjFz_DZlczwh`@y}9-#)Dt+jw>5%wYa3_Rvkp7g*LL2azOC(WH;z*v=4Pu^aJWMR9@40@gw-Ip4TK&-sDoI<y122}gn6b*&txcoQZc;G``TiBURxi-LtPGjmX&kP(<zwYViBbr9Q#MGzW^Xzo-cM7{lFZQ80nh$EeGYDRT;X->ZxB{UkOcdgi~{V#RdQ($)TS97coy7VM+)c9U`#DkpRp8oXH_ekE&`)KLLXbyu!suX*V-^UnrY!^JQGf0iY*p=>z*5@n1yOumO^q;SJE)P><o`HrE%)<Skk|ypS^Bb^6TBq&&um)Xql9X7kW1JC(vDjv+7$iJNk>tnb}qE<DP2zRta{sGTo{a#%oIjKS>P3@DT=YUKf`j0v~qsJ!n$4yd<+VYGrjhOxqS7e(A*?DI=2f;PZONos~NQ5XN4I)4fdZr{k%gLPH4Z3hUU#m@fGz2K?O>X7J(4i#xNgQ)L|KLP9e2oFHNofy9UXzr&#oo5NX%XMapA$8ZP<vyxK$B2D*nhFVGLSKg`g@nYpxnm)AgSs|ZL*t@Txp|lq{69lt{{IM`1lC{x2vXpMVyw0c0^dDZ89R!>H;mEJhgBx~iG2Oi6aQ-mL@wwMRL+kLSpdle_x+M_6uppU(o!RG73I=k3`BVUqHi#|OTt@YjeJfK-XnJ+E+cvct5wPQ;^b^cb%upOuYEkzG6ScbzO7Vc<{YmFQ}UC4oXLI*VqXiM6ItLnw)LjfiBfA@om9uyj6<9X=!nIQYo0!y0U<IOIfKLr_;NFO@KkBwc$6=CuXES54+%6i*}Ai<MVYFx9oee-m@<ln^SzcM=8sVCmsjr@iQ6W5O)u7}qroxMYTZ--9qr^)4(E7eWPGRHc6`s1zP#)jU$qgVxhB9R1t{PmzI^xa7ZFOR%n@@EAZ9elx>B_sjQp}^@{;dCfmhgs=8QuEcg{<3cJBs<U7LAOhk?;Si?*YAbSKI5N4%-fu;$fAi!G|fI)V1s8IQTwl1^PEY1vWtd~{K$BkDQWPxy(oK;r{dToJ9SYQB<3Re`ZkZ3wka7ke4afbN%R{XnNMNT;`Fi-4%-LP%$@z?oNsP*Rhl;!!viq<ao!m|K88nmpN|L&9axkCgmO47Son-&_u&YsiWDKOWR$%$e;D1gk^+G1i{oy?q|YJn9*S%7<*R5T{Klc634-Dqb!!5}S^6IbA&w&`iH_KR!!W$X`bf(e$Xn940o$(yed;+GbA#B8T;}^&p%oX!4ZlDQA>FNM8s(ZE41aiY&5tGMFL~dDU{WQ}+F*f~j8yh()<L`bu2e9vIpY2ufnw*>$6g*2#lyIdZR4yK38XH9xk_u%jKSD<j6ry&zz=-i3y~*3t3+y_;U^Emp_DsvrpJdO;$;u$o&!{x!zcLbt&^ahwP{#`6;_celVcHf(uXW>O=eie^cFQ@}(m--wENejkypo9vYw%RXV&oFlU=Dpgd*D|F9`(=6=;EgPTRbvNNl6_V1f_xW6rD|E-UqYFq$lJ`2#RXE}SEI^aTo>kJ)+#e#l$Wa%#Wz^6ILogRpic^?3u6xHOZS@B#QOgKStr{REC#kAxOGtPpIOSWPy$p8o0?m*w4=HUu6qo?C(Tfictw5KDHNH&g0z^>9U7a?WMK{i)GY2{xiCW{??_K&}Xw=RwA9Bm~vYj_*RrD_h`<{E)@;*kCms8CS%uw+kQf4sDrutG!DV7#|XC7!D)|*?=t+jJ-4C7L!ldD4UbjKB(Ihe#sCNmcWf(=oe#+K#MIvOOt<RX}oZ-2$XmYRaN>+VX0O3~TxE>5nB-(Fulz#*-4hjC_1r%*>TTYnTIjKK9YKv|*AuQtNOv?N2v3~Dcb&}xTMQhcYiWcO$l-(*d#5)jT9;EPMa^|!-OnVdUQb>IVr%A^1Kj<(|}V;FL=Bf+G_nr#E*O*=ZGW_jTw$~<0D-J3j-oK#xizce}Fm{obg2)BA6C)&BRSD|E{&F9oiNw9af**iFB^ZIW{nnYVYFlY^Z67GSUyD+*A1gq-iu0aIB&!BTpMtL+yV9ch)qsk&%Or?BKVdyRYyc^WXLlBMK#S$Z?k!6njmQg|Tq95xSvk<&ZFDD*iWjm$Wm|@*v;vCtX*A+uD#?rWrH=k;w&@+LKmc~<13@TGkTa8riJ8GNXdGp#-s*$XSENDk#M!1?*=ljgM@M`;03DHH3;@xRP(w~?O|1Yp}tMXeToGY)rF8)>D!QY~cV@ciyMwnh);?az^W^`a(Q1-;T=wRM$9r)+(fpN+CoI_WBl4y%x15dALPDrnyag;j4IloT4;DyFpc8k_i1h8e)5-^ipRCcGG+8FamM{%KVU3$Yil(vj$dgY&bcf_gH$ui4WRg;L|D~T={S0Rp;iXfpTLbs!MX-!A4W4=T1R1Vi7J3Z&}dj{mM5UK7#i-djpK{$Dl5J_uI9(<LcG$x#==VV#jX+)gWZEGeIJ65?5W<hCWW4);ACrW`RDk50FkL0(2WKAP|HWP#)>>SlS0Vg(z2S9a1eERh%fMVhvu5u2Y3fol-0@JY_#qJh}XCGBUgsQ+b1TSPS3pqEd<bru#94KW)dUv^21mz%R%qN~{Ax_Kz#}2<q8CKD+Wy~JuzX!^dLtDaTX|l;S5<ZT3`xDz*pGxeA`dblWr0_=9#kZ@#;=pYOB1{v|ey9ZrtNibUF$S-|y=-R7W1c=QN?OCE7c#M1kzOJ-#0C$FQ1S>{wmQ9~4}IBgv6(-|c9BF47A6Ts!IU1+%0>kdlMV{JM*#NpcpNZQp$*NQk({NQ@gk(RuoAhsCAX;-+i)0Yu!M>LZUAKf9jtiBK-XOK0w>0!n32H|fw)YuYtFlI?bWs@u{+)q<ZOsUl!(8tT8R%s?ZJ?gqz_4%JBE^)Tp4rkCTCLP+|B*$#D1hZ!$hjd6vWz1$b=(4N&`UvgurAH@KFv1ia^Cd9pEOP8yG14C<qQ8MPvZsfnlHo1V|7JbO4kGZi;CLcyMeC2n3m#bIiO>rT^kJdslQbbCba-<@7lzSl<6A%SH-{q`<&148o{WR3!Ewj)pKQE`DKE1&9{w%V=h*873Cd)Jx`nBrB8aWL8DxsVVFDuJU9v;XNj!D%<N=yB^7ugo8C*)s<hjL*F|?i9s;|zA?={-ksC+Z>FyxZ=QQg?#u+qML1Je@8oCqW0sQ*i?8JkS+D4J5~p@mPV=x(s?+L7ArdZHM<*Aav%U+hce#1xnygn(ljK62=Y6($p52aTyXO5pTZT8=o#8u&m7bw#1~ze_Y(4WTu{>5(teI;sE<;sVlyo>QyW7_}9gU1rRyF+DA?93`aLls4`>lWU8rK{lB@*I!%40oImh+vV6<JccM`lI4*s00uO7m~TELy4QtV5*UjASR7?ZV%FL#HwYgABY<v?Mz%9Oc;JevGV%&cMO{)dq6%&=an^?7{7w-9Tm3K|uCfONe6t#0s88&M>YRnir5=NfAx5OF<7^lC0nKSynI_EjGWcn&mlt3=uYqBKd=X4eueXF4?XX2TH$$D-i&5+9N{1O6`v&v-vnuC?I43DCypugaZI1{}9I!fOq^$>jXGKEaLVrq6a2I{g?bTK>Du%ZF*%WtG>vvhlXuHX6w{4C_i)k@R?Tm-W;>#0Hcu=LH0*H-2+lh1_f24uur+-CqI5=hf9ykj$~uF>;W77*R==fyg%*)w2)ZaLIMb40hCg?>wW#Z4`xNR#%WYZ60PW@b(s2JnoH@yF)68I0NT+%3jAT-pBr1&uXcc%0FcA%LYU5xJg%0@A^{m9@}b>rcOQ;rsVK-8f-;;D{Qr4cN)t$g;Z2*Rzw8us-LwCnP?H1xrRyzcQ(lw*>|D(yUY;RS?2L?Sj7mf2^7hao6J|MsENze?UaNJ$;!!$sLPS>LGF&Bxl9Jl}E&RbAx%n8a2j*cLn~-8*e?{O)ZS18(QPWFEMr)Ay0xcnOBi8V~Kva=#@c4AmKhzGBh@$`Ax2ELg&%mRpS|QluR0~jBP%;dfqBdb<y*^HS`=qxz*Gpjm_Mhl6`?cshCSYBmhPR_ZhL%b+aR6~5fI$|*e2t^FCV7hfjiT~2=yF;VO5;j{k%Fw~5QU}Yh0iLm0hH5BNW%KVS8O^4;quJ?BVGjV5eOlgi@i0;Q_lc3X(ERULcIx}$UMk)$be1&nt>0{eAx+v{{)F>V$!iE+&)~GWc#|qs7r(EV^A5%(Yu3$&}K#l=>rZ~<OUd<8tC;6JK7ZtJ4z!5`+OgI54l^Hq_a4Q!2?N&Hy59op5=S5R&)Iu`ug`Y?sZu-4`R30QW*;wr(;@u=G$xP{DKK7dOD!qAdSXG@?)P8wBq%KUtKgK=h*6WCWC|zg0^|wgdI-Mham{yTX?2?;_pz1_iE^S(p~3>P}gV|%_3yOa|GEfj-iM0Ji%<TWv?Vh(?5bKeI6-A!{1Br)0Se!c|q(Q;XMW1PY+T*{zv5){uWtwTk72|o#X+=O1#(tRHvsI8;r%^gCO!A%PC<6J!2s|A(D139+cC%2lCA5q8R)p@klqcLj>XGTeN1St?q;C1IIq`O!AHtJM>tcJHhq0KH8^dFY9;eOUjujAivdV)^{p-F0X73IgVs$FSK?J|0zjVgz`gQE-O@o`@qpaP~8{KR$xXMA%O}Z6fH2oHQ}O=X0=3cCb|;>BOR#pIYRi5<4L3($7GjR{D6oo<$_@W|LHlzH$Hi#t%r#a)5Hpr8HmHNV7T`ojZy+H;<%I=Du;;`UTLjxrs-ba0MIVk)}^Rys;)er6N+g6@pj#fEf~@j&d^d*WmVvxcWF%CW{?#1ICz8k5t6!@NQywXvIvI`y^|`~=8npA58(|ig0`i*B#v1S<fEYumd{Tq&)tH2U2ZB!QdDkC3BqNI%TE?qR&^idbwgW}ME?LA-328|;6*svV)UiRQkY>j-Mz=NPm4d%xp{~18LTRiRd}j(>j)Gi-9{+6sqd6N#WDupK%%^%jICJfc%8dgbX$@m(fS`N?LQ(rCqe791eKk^Z1z9W_+4|v$AUyP56`QqecuTe=f_`T;h5%zV@DIR*HjbhELKTR0lH9u$zH>1EdM+j7`M_A)uo1pGC7i3Wyui*32B=RL*WVv`;8ki8)764Z%l$mSL|lA5@y@s>`Fb99a6v>;6?#ScJo~$Y_3K#{zzf+$I^{{&VXZSxa;u}*bmz#xzf^yzM(mAovEld>5v{}SaeR(On8_3O7g#Tt@v;ahR{nBp)l%K#GYziII0je`iRw8qhgnK-R7Ecx)dyR&yN1w>a>ZVu?TV$%oSmYOBzzes)oTkFSxkl#j{Os+Kvv^(EQAhYD$s6*tCw<_NG`y6v^MIPk?q{@FzV?(j>a9+HDtfm`aFnnY1D!2hxaJjSf7WJASkwBXhdc49C0;wt-pS)2n*38#C*IFD$DHCf=%HuXzvv7j6P9!qQ7~g4WnXprIn6)Hf1q^{X%;?`d~GtP2^-9OM;PFs9@Sf-?P&T{!RIz$~j45$2LSFMEXOkv}YNpfMqD>3H66TLs6sYO~mAbkC=?(LNvs2mY`om8hije3Za?em71J6%GudB(q@ut33Qc<V=?pe}YcS_e=_^mTZQF7GeqK*Iz}fqgxagY!T#RoMLMILJp6^Ulhj!^)7UgpN|(paouLdXn<W{!fMrNjSM_%-stR%qjVYQqOgm8j=^>KG+RTf7*X7m(!m*?RwJ&nutM%L`G(700HsU?6wH#>0rbcKs?xL<7;q~}a*$vc2n94hq@*Y8T@ew9wEq8p-gyCV0dfId==}1qah?I>T%cU+tFywk9*U$v4QCL;M5u(3k199ULs_sEV+p0&E<(b24JBM7ie~59*T@xr@XLoDLa&mQb>lAKYL76KcNC|DwV3`PL|Uo2nfa7k!DiKM;=zyoFwYVN7>+6=jMfGPt-_SA?(y3~7Yn&il84a*T>&mW+14fI8Citgp<)`yN&svC009PYjS3J7KoigdP?IoNmQdmK(D|TGnrHfYY)2nv1H|p0V8`Am8s1z+9v1Od$t@#UW->C`qtTG~6#BWyh(h0r3p2jsVuyZ)1A{+^f<_^M2w_A^zSv_nuF$=wxjz-#&9zhPAijw7=Ft$05>zMz_3)_$JFF5`Kf)r5MSP#}CYOM;i_kU{Ji}RGf&XHV;Ui2jX)n_VGsLKKu=D6rLU5bMcy>90JZK1R$ej?x;d&L&QDg3pD%-$?La6e97#3lUV2ur}1P&-VTNpmpYeLWINtxjiL@R>GmqkN$k1o~;Uc^Nr`m<t&h-jGRQ7`RH<tZrG4sJ1$FG0V#(BPD!e)hw=n@yEt8Zp7vGeu>(wrCB{be@sN!ptFBLr}~r(MnJ_)rEr7Pbe4Cxh2%IU!#~cM1mq^D?^8b=JUV;l8g4xz$6e62$hU5(k8t7OiMU=l+tOGpX^|(Ayg<La=RlV62iSk{zl-WBO{9)ZrUZTPsaIXjypKaw%|08htPOO!r0K%BW><4OiX+uDsx7zS0ijV-Rw5&huJn*U1o(kIs^&JD$CibK#<1hu`rjwP>(2UB%&OmvGGNaVb+Y$v{ML*!>}+;?E1xD``BncqJ-ikA!rGq^a=zefnu2dL1E#{MPdg9w|(4XAZO|%YG9PMMb`TcV1VZxq0E6-sLX~lxUBtcX}Cd|`fx&X29puPf?bqnLnKUJAhgJ~{`yDFQCUn(piEv?I0|7b?(X6Z2ZnG26xav%fEb50)KoAy%$0rRV$$LzvmF+KvIqDQUT~&EEJQtX+(k6?A3tKjtgTruc904?!QsP4As%e#eN#4J=w)<<%}ga+u{3uQv%h`B!MQNVa^$l8AI+QvA&-SUe)uiKBgP>^T6+NqP>A?Jq#xVj#A)CpQ5h=#X!_72!&uCrG92PC@GIfjdyG5?^%!M+CWphul|pC;4}lS(g|j33A0iC55FAQ91g#G}PUu*a$HowLDu=k_JA$){#_T><I-^MZzg!>{Ld<<kBv>ltObCTGXab2iMu7yGk(e~89GgfXMhkn431Lz5B5{%lAr?bT$jAv{<>i!xI!C`@co}X5-y?log!oHPZ8a9$@N>_{LEQ{3H<Uq65x)s>^Jx}y3=>{FR1YFF8IoS12rlbTL^Ry%!%<e3P+AkF9ED`DpbQ`4RG7kc3<fn={vuwwA`R2ipgd^7@E3u?%)$+FBPg2S$Y(Ab-{mNRGUp=@@oy~5Rz4vJ33JhLaTU`C217m~<)+ClLL0ESSP}YR!Aw0$8TD8b26h<eE=-t|$l1k&+lgY>VT>2tQdTPRzpn68B@%-lzM1H3nIP<DBmbpi9pYg;nX>tNRbK-bqcAjvq9bUH0#`v?^oIsV2k9aST#h1duqqL9RV%{hX+@VMK1i2GFeAM%@c(3r+?$95B&Kn6pBh^m#H_CVs2xTo7!k_0;ME94c-VtXZal=y5(|PRWFoSX^46djPwU2Htu-))%IpoBXaw@ZC1;3|woC*O7ZXCeW;MikW}`3-Yu;fg7$!ms932rBf%hcb#hV*E5GM2+q$&h45gU)MxCi-MXr3YozvUYNQMp2So`YU4<^l5XZo-6rPNNf>Z9+3?qZql~tec)N>;k`wL}NZ;_!3d5;ei4lR5XyYk9k&e<%X!39hqrpNC*Z^zL`75Y9d4%<m~hP=i8A;gfJ6#^DqKKgtZ|1{8N9zPC67!35rujsV#4}1&U6ngiFrO-Xv3|2{1??h{9>0igHytM1zge2@9pua1;)VViO$;K|=sA1VAt(LqrG&005*}V9*pm&6TcaKr*VfkKOe?@V8sS`-5gIWhP(H9On#McP(4>gm!U{tTA8mhv-ii!~<-eFFAj#+v=4(r;znF9?xfa`D&zoA^Av&@Rfj3Qe{v-9WyC3C)P31mA$=THH{g7jV4Rlstb8eNO}=@I$}%)6+82Q)vOu*a?JfvrPFT_fBySnbG89z>jH>2KH%iWB@&hvo8GD3d82ySeIU480DdR5*6^n)?lP@|I}Xq61zs3HX3R+3XhX@KNpiW^uYUrcIpB5PSN(WK3821=eGg^m9;Yz=RfQ>lVp13?O$H^3z>>6-btlnfSnoOd7+fMG=pnI~bM?-Di!Zl<=c0*BbZS{*!fyZsv-dT?Yg8}4oNAy1Y`xkIqFu_yScHjJfR15Dcz5M{>ly`~iCBp((=vTU;FfQJY#=+YH<=h`bg-^0TiwuUp=Eya7&`GTX9yhTYg`T@)t($=3-2*$*B$jNY6OgHu8oxCkj=$9?rtjZ%rDO)*z!|5JEjHZ*sOY)3NVDSv$7`07*`cuO;x$X5Pu3w0^+1qT1?2z1jkKFcnreBNiLYt)#ya2q37a4%a&_dUE9Tj<e88_O~xlcjg|J00RVJ>FsPQhW)gUVY{vaYxM|p|<%(AsP*x^9@$dc8`Z-3)xDEv!_lUnDfoOh*-tRR4O`De@lhnR-N6;aP#R2D?d2W7Qs)#fw)X{>5b>#Aqe=GyUej)o;*Ac?R1nouEJ2Y&t_@;9aBaeJ<J(34Y7P*Yvyl9yaaj{zaER&Z`c+m8n^><Z+TP{S%nMcMxW3hHGfWomx#(I`Bx8cWP^}fyXF!fmGoX|ymJ5__e4BmPCIAn`5NU7K0&kD;1*Sns5Fec!Au_BH;lLIsB^apboWcLN(HZr<CB&Dsk8Vi73`I<L5IaD2ZbGyriGsC!4l*UrYFlaVePS5~QEzm!=@fKQut|rYDAH=aC)8Xc?@h;XH-0TluCu2GKE}MdC5u_H3fJVIeiZeiv8bPY=WD-=NbM$(uN;cj+#QtSD5xlR_;Ru*_hoNWAAkT2wpO35dS|SFBax?cF^H{pV;5*GZ)H0<~GrV&T#8iZRltgFC*lPumwSfr{(ZE961Xxs`SJT;YeE-5XYK1g40wC}Lv!FHL30T0g%5c6%$FMz=drYZoixr%si;Ad&7Lky~0azsU<lxkw8IQ&7z4H6xaLISF5-^+kB=kXBIFDR*K*7o-QO-k?Yo7Opnpa(F>1gtRYCp49wbo#gRPw06>pX-mi&tR8q>O|VI1>*@DG?3G9zkS~%oSt|MX9Z2M?JTjPUq6cZ<IfBlo`~6#~qyLr0+=X-A#v@>W4$s*Ki5j6@6tp>d8H~-6m+USbikjTZ3(KvV4Xz4<}Er&!7^>lI+}O^B@#jP0hWqq~1_%a$ulzwsOsYF|SC^gHjH3^SsdAIPyebY4y=c<}5bf$gCYF{uN7p5&0H$vaFHpmRq-lJ#6)OEh^Fpg~LT6)!m~?DDG}~ude9%i)|8{$s2_O)6(5^uu;W&m&czVzl@GZffqY1Nm0HRmLWb~5<sPp)$EiAO!M!_Z3Z~`u{YLaat1*3Q|X+rvkQmA{3Ir;x<PHU=Fq*`D4Az)ixKZ+qRTA02{%xMS>uOadLF_~c9zR$u;z!^2x^NTx!g?0%DhQd={eY;V_&O%AhTO&&AD~~|HXyN09N+0fth*`>s{Q9(nPhA7QA>76aLfNLw061(sWBj>q<D>%MP-Tt;q)54p9OP9k;xje1B%!FIpY%KVyBmjQc3yI15?4J)NcX#5MZHmgc)5rs}+}UTUSp2H-3pjY6&KU<3e?o`rHq`_qlAU*_*}D~W80@yzmp_E31^C^9osQ&cSNU5381wwZ=Lj}sw4DNS_AGeu&`%q8Z%Qr~ag5xx=>V2o3@JR+wS{wCgBP^jWlNIk4c(L>&;4DSN0^l)m2O6>0>IQ=%Ek}FJq^To<%g!=}0qZnlm{Wp05z0510hR0+{e+LPbGko^$1i-YmCjx}v4g>H3Rurmecbbx95%HjPzvn)o<N%<Jo$ml1?wjMgzJ7T1li<xcsVh?{;$iT8oeD5dHF?xTlDr6~KiTWaH0ViqG#(0Kk36qjtcx+`Z--nnH=e@CHX}rs2}$px&A|BTBU@gV$m%;_w>udf8tf5d)&5^>jFJ0oVaJ5s?2q^7{WG+prs}|}0trErl}lV9R9>Ox#T<;tk|(bvF*;HoEXJ`vS#KHFCx(dRmhMR@Ji=&wO%=7bf7>C|@iy}ZX0Te^V~!SVd(=sVR`0fw@?=DI_iy>rJ0Nd~S6{UIKXR$xXOcJ|c5FryW2~xl#8dO}aRKy}{V)da_q;(@;=eR;lM-0wI0(?fp>l6&Zpyd9Xkh}O;z}^V&!@oEO)p-835=<aAaJ=$gtYIff9Pv%2k)*sL~7~yRc9{^`Nyi>|98PU+IsBRFTJGn0{r~sJMKHsXQk^-qk2WbtexFaTnP88mu`7czSvaw)NVt-2x^h_Wh2Oq@}^){{P#gTXi8UyUY_*3oG4O!lF<b2{6WB9m?hj}U<7|<W?%PuG9Z5)&G_G%^%Xy)z!Wp3wm)xiG*RW(N)$hnLIP7nZf*}^iry>@r6$lOyBg6vYX1Qh+H`ld7OYoMJ4VOC8Cf#05Nv%Qb{3~A<Od4=>W`rP<FNs|bME*-tLf+Tg2_>Z{gBY`LD4dc|G!|ZG3{3P!0*U}vZEgi>SY0Z_;}<a6k=13)Hh46{O|rg7vniD5~^gSHej{JKX4<=`s4LjSMCI3gml+zlOTZB$U}A--}@qqM)Z_zw)u$oebo-m%U9kaCA*6>0B94d_tNi>{-Oxw#-&sPbhHR=0@Ve$m4K;sz_b1A3HZCYRjBMW$m5jmSO}C%d{W%HO_2XrcDQn?$Q1DAba@Db5fqYRzQTGX&FQzjm7RP|EGY#y;Wi;A{BGkyktjqOafQbTKFG`yIj>qzD}Zi_0#yCmseEM;z_LFU<L_)OGZ?sD%d{Tw074CJxuMOipWx`N9A)UYS7HvXtE*$#-;bGOmZkC$_hYIQb8e!Eu1H-M&e01QU@>4$|M3hE6;5IY!2i}g-hl0q{cRsctK%q56U-!<ON_T%ANmgfL2YXrG?@iMmWD)$3{YfYKt;x>n)(j#)^6!%326qtEC!zaLTaQ71-<@C+x(fDdD2$Dr1&5v)!OEH21})VTBG31=sGsWj2(6ZdTsQF@s7wJmXCl(b}|>{JW=gyoAJUFh&ExZ-oSML(GT*4wBaGnT?#)8m?5=Jt|WUO$e--irj$Rg)LlC@kASqXIx<i$n^D4ey{P%%sIj)E2D_D@K`BzOum%nQbm7cAg*!SJYX~pGjst<+wEgd1ds!}Fjn1nHDS!Q&vu8{{b7|RUq#1ol%IAdi9fE$Ux`07!R95on67yDmW%>!vhfp8Qr%YP=5qYhs03-9s*`_{)Fp;v<*$&md2G5a36?n2PLR)!K^q18m!u%fa<?AfXn_Zf|GA!L25%C-@1CRhYuaLq~_nv~R<>BdS*+Ogzjc1yU!ty^jS45A85txaW%btiK>{+@&RBC1u-7UiUU5n^tOJyx|2!z#eQ(Gp(>DWSb7_h%q0DAOpnYNzz4^=Z}J<~Y82`kYv;4bH=?nzGaUbM0RDvSq(a;D29ZRG3DecrvbVTQZTq$2?+>IM(%3V=@Q?q)Eg1XLdbHAp6xY;t8;%#-P~N`ANu8-lVNfuIiVLY6lv2#8w@o+RgI6IYx#s!QGoF51Smpa6+S-n{doY{Vj-H=8aaqVq06@Y9NsJ&{aZ&?p|3T^_lL)8Q&9%*M)QJn~PYk<_a@n5u{-F?aTGx``m3kt;KZo6Go1E1=Cj^_IVLEzYx%5#&RP$1QUWTKCF8q~E?Uy~ljVnJsq8K?;Wxh%G^i$qC`Q7mw~sF+_O)!{=ogO`{E2)Vf_y#Z!L_649G8REa>Awk4nU&<LCRnbRyvw|{14<#Y+x$zFJ(M)nmoLt4D|*P3+rCgA#DB9++inK6TSa2e+4o&W#noNmWME|O9(Z+&w>H0aONHPWGAy~xU|xKf~wQzd_XxQ)E$e1w&^X&#Et$5O*ai-7Tq6&iJnZGLvAnCr;ArCyI3c_58*m@x|r#ce$>?Jsfc@DT%yLU*Pw(K*iO=kgG;w4@)`?Hjl27rMKC^@H;Y>^wIctUC2<nI4(J!ZSV-pVNj7W>JGtGvDPwZ*$1J*!-s1IM`_cPNsF&#!P!1QkZ4{x%BS`^IE6-47H#!mgjW*5ks~xY9-qU;%>E`Q_J8-IcGD2pJ269uFsA=actQ1ExbC)A3U!AK`>%V-3Y534*o<ANh+dGt;=UqQ^-}WmL+5NCj#?CPc&*afhemKlxl%GebBe?jqlLY1CydsTHR?(vrJscz<O8to@~&kT=5IdO_vsi0rf?63SG`FZZp?Q4yK^>is5X8D3Zh>YEiu+)I8Wsj2c^MBAuVn*vb;CTV`X3o{HQyzQ(Am7+`pd+xe4Fq$3xp5sf5rl1Jk_%gzgzJ=xDv7s29J;URwQ$1aCJ{?~?Zp(a++CD6A{n|GQhG_mae!WV32`3xVu0D-10a$FKh7pIep-A=UV<KrVarJG|{TiC8xL?CG<xrh@N^mnbk70U68*Nq$Y36}dU4BxyODfWrKKTYv`kWU}I#GS>a{8TSfoTA;ZeiTZwGBz>qubfc52`mqlWL9w^?d924>)dXp<x|huw&*fX@Csj0IcT#B<hOp{W-HG%oy*c)0A{c{qW}}y5FhSq@t3B{Mky{b>JrdK1C=k>3*`);qTDY;n{TP%1YEBy79|j2P^i+%I$Ggkm!XS{3C(0Wap4NOQ;e-y@HMhl=FGIaRx9O$X6`sKOqoa6C#&i4<>vfz6^PwlW<w2LaF`(=u{1?tS#>2a%R<akl8Z1JBHIn84zh3qY|YtEyez{j=K*=no>k0uP=>)U#a0cXY0;+6cTzh(_2kA11&2DW_^*3a!Vl3rq&;~#o9RsnL@He*8FO`9fY{Vd7W(9Ws+v)rc^=*;(cMK^LW^%odGLx?|LCSymJ$@Tk62nPqw>`M5A$E<qVJW$C9q3uGh{qwFG^WG>B%;gQaaPqIo=TyXy&#eT|AGrn67T`S?*=FeI8OR8(xs#_wt*zS=(2gK)N@dG&!2I2~b|5#AiV)?OAP2_=i{QvST~o&b9^TBeFb;B?3`oGq3)^nTLNO6JhMa>}>EYSSuz8sJw`H3fAHbd-5f4osQG=M!?TA(p0nSbo|feJtEo}!$`TOQ62zvWyOA?abKz{8rwygZkDKAqNX&HKncXyI^xxul+ja;$y_MJ?A68JmxvCPBYOkE<|2T0zkr~7V1RX3J3sRZz0w<CO9*5AiTnGRSV97!JBop?vwT=&f_RuPV`Z*FvaAgtaA_d`87f~Y1>zLx3l(lgB+++OMO6?If*wPgE?h2hhqf3vW()VQAJyUzJe3Xt>;e&NAw1}Im_wzf_0Bm8k65WyGe~(jc`I2qo&!Adb#3{{xakRB2peB4vgeg)*p)AJ6p9<8@Y(m`wrVT-te{ZQlr>dV_5AB=xA1c-E&ktCaLAj})IF)~Vhvr>K?CGO(u_7@J<MIoOpK%{4dnr}BA$D%8K-=KaxpXPQ|SI6I1|7%?D#9lAY*?}S$9u#0-~%_Hpk(mhgs=xv)60?#_$*{a(_zfY5zkle$9d@%oz9j^`C_g2r^*5j0^U`@J^DFt_Zp*O9|x)Y$MKNmb}zz-~m2=gFb=o{gyfJ_)~v=7qwaDbu6A;*Qyx!Zu>$VrA8-h9)~(P_zCT~?a|**z-kE_wOn8X<!FtRX*v}6!Tp;~D@_vrX4fu-g$N<U2vDm8;o}mo!(+(KkORL7e!fDH#n}Hu=^1htcF{_VRRwSNPvF;Eq{tO9cU<3L6?nq6Rb?~pcQ;IdJY#7gtRHuF^@mJA?ZYwYA*aXi)5j%V^7mA|*`}f^iRMo=5G3MgX<Q-fd7zt)u(4bT$<VmQ8PhuavbDyM1Bx45@wc;+jsGJf$nHNaU<70wy9E2L=6+(Cd%0&SG{HA$)eQg_?yCV(WCh@?HSm>JFWNaZD!-XyS<`@?3&Tv{?2^%M<puiiQVh&-@|VWIhMg}7m@TN^A|7l<y)NH&mi8@sldBr|A|P+o5RZHkvn-oHYXc@DxZDgG9b2`+4b<QKOL}_jOZUvq3`w&Z_@IZVe=tz<$%h?<8uMS%pz)W@etzg5VYqI5R1YS=BLOriAV+Zd?2F_z0OoRO8*opS1H2Q|B_m_6b@;*^nWRi9NlCKo{{I&OSpZuAUI1s9_>Fs^GI4)MN1Rm%U$QiI8cY?dxl;uN7pBMeVW2A0G1i{zH|Pb;KMJylixXi`znLM&Cw4?0@^x13mUC=NgP!VHDeENFFX}&xa7u0*n_B5Yn@1foDLPQejOV4=Jw(1%H9~LqBh20v^hn$+${-4h`1G{FO3en6+!YE<S2EEu)Uc<qr!}(boG}+u8e@^)N1ZhhEO0x_W?60Bb!J3Ao9nF_kyN-T{v}z$uU1n;D$!J7i4x$N%T%)ldUZpmM!7FJnGBV+s=sMQ+Bt@{k{jDliphk6E}r5^cc>-VqN)rZKZHC~G?huD*wKtbx`S!1<t61xSR=Fk%*@B|B;*X0hWambF{~`H5(r#I7z76dDokK7Ab|k~1qd7@9FTD6fdLfo!Qmha<N$yIg#e6Tp}~c66r&6?9NBQ8gys^Fp-pPaj9*A5W9*Da?<*x~XvmnGOykz4L=`a&|EoA<H!sbn7_^n1ve^4V@)OCTx6G0mQf52JID(U?vMM>QF+y7c1fnR$Qb;-JiXOtSM2m8iQN}0&ks%S0Ktv=G2?~;=AcYRN6&rI5t({`QbO1!)Myf&9S;17C3Vv;PaFkN#7s^Rs<RLY9YFxAD2{>FVF1kI+(keIP8=hwJmR5}aDCLRdlq=bz38!z6b5-;r!niw9Afbh(q@9y4%o!Bh3T6v3Ni6)ldGl=NEop(C0qHrQDXbSc1SqAr0rnk%s&tvt6}*!qxO(a6o5~|dA_g;X<ulV|NB+9+#03yIUU#0mXa{nnQl{?&f@a(B&}yOR=Xx*?HVNpv>jg}k=pyVA2Sy}GLI5`E<hTd$7FETKmfv%2E0O~pZWF!*ZF{S5u3Ag&L4V$~z%0v$BS%*#uJUi4P4&hTFL0m&MEdPdXRCZP=kyAYuLD?hYZQQ$9N`)&u1(!wiF0Ix*Ij#}*%9eSE7-qUzCQy!aQHNeDPX^^m_{$UArF9!9ybN#0b(K*t~9fmX1+7frT23wIG&PLL!p+u-ys_AcUn-RiF7rsFDLN^q$bBdH%NY;Yl`Tn3@_}65ZuIEsC2_C_NL~U8-z>29d;ia`ANfoLf>h%(c7|dSMp&|9Zs2_$2?v$96T@$I<4@BZKpW-PiZ-9ieW7(SiH`)2+joASc&imZ7OpJ_3L4Z-~1%arY&urUlBa=2O|`6W6Sc1eb>|+%I;8YK!428+pSlzx%IolrhV{ZR{niCw{5a&uNnpOL=Q@Z_5vt1w6L$wpBh;djD-A$xURo7*KS<V7w6KJQ<>Z5SH%7g{0K87?*!o#YEJN5Ae}M-m=UUyUWlyoB;RN7$>A&R&o}^i0fYl+O=eC(VfP2!mF5ry*OL&Vea9Y3j3T+<+OXaso7HQcouv-AChz!f17%gpS29!1I(vWwA+pd1kPn2rq|*3MN@cCS2YE;AVm2ONe%Hs$1>fEU?sSTT_O~V2vD5#cSNv#kXFT2>-!(Vi1Y{r3{oENGlpZGnS3!Q<X~FUcSsknj$AiJW)6P!LVoAzFgAd^6U!hA}$W}E_i5T?X1+uVTq3wMR6~oW0tTM+;=p6>pCSn0Qu1*cvY?m1`Q#@B|K71Y`6JE{9gIPVO1}`7?VF67&`|o;gOE?r#)VH!QUeixWlqBMv8YmR`s3Fu7T<Y`kXlK^n2kB{awU;%|oq>W)$^f87HB3Q8_?rR=Vupm;ieL2bS7+EtI`-qMe`>NfxIl6GbDjRJ(Wx#y+AAyw(8y=?r%JSjBUP=K2U)M#qvdNSstVZvmql&U5E4wSXsbl65KXJ8DS4&;p;pJCNFF$|p4}7o=Iod6450<k**hSaR0Q>t_syP#rv<#ghzMkL(h1f`7L&=44u>rq!)=4cv@O!Y&FpEqPB(z4iJy2*FeFH(&=W(1KNpI0(Qp{?ZloiCY=iaWMv6FHD(<%F-q*g!b~N9XSe`Zq4M0(-tCbxkFvB9g9p^yii=2Gz)*i}u5>ioO@mn9fR#G@(y^q0b1DNcN+c1Y&J)Rf<fcnr<?XhhZ8uEf*4s*6}dLxSLd#X>1RdxzcvC8sSf_a3a@O-zlr^CH}d;w(Yv=eok=j4Z^ad%jzcZ*eek6sV-^@raSMO-l!+`|pguxj%p2b6iT1b;5j_ZT8ZBc|ZzA8JmNfxN=p?~Ie*$Y??;)8D93MJ1>Le3Vpzi-dUf7tA{VR+K^@0Jj^J;8L(Q;quRA2p)(1RJ+a9+TLRiNrFTA|LH%JH~>2UGytd(^Vil7M?q8c!>6z;{#);S$KAJmf>0bL-S@SprB8Ws=sr~CDSxTxbaJ8;fBM*Y-hC>amO9-(o6^}1hLt)u{e9j$x#?hmv5=eUlN_&-c%uaEAp!_NvzrehnkQGHj`fHL06C@DE_ri#y|9D)0$4*rz!6i)ZD}d#Xv@?=yE?{~_Pie2$+^Y#uf>xKLEP;Xd)xYNyIO0zD}Gw-1;hWo9T#<h#zLtEUWa`$lfi#&7B3kze3)Tuljv2>8x^i;ZOPCIClXMSvqb_Wsmih{!$P851-vf190|;l0fLmM;=MIVjlyuU7=$5N5ClOG#0cT69&&&*2xBNjGRzT&2q8p7L_`7+5ebqcNudMaca@f0s3H|_9_BO;S?jfC;|5XC5>8zKTkj89*XmpuhxR$z%2Y_x#%1a_;rO6ezTru;g(>c(<$m2+--S0g0Zn=S5m<-DKpRoJeT7S9&BoR5tK{lb(YSx3e2Z$U+~O(Ql0jH=iybnP$(<czW*V>US1g|9^qi)^s{wB9so{bhc$NMKCUTmiSqko`5f#sdkf}+dV>_<7rLKjp9l^;p9aRx7GR{pdd(Q`Hx4&(+z2VJmQ|hZ(uZ3stbLQmTp3~&m7a3;GI!9)G2Sw>HYB6p`mkZvFq{284leNC3v3Xc;+Slg{rnv2Y^I%me^;^~DP)J-9*W&B?DbY(%^x)>kL8QFO#Qgz%qyMR`o>S^S|Fie~m3kSPwyWM6f48rvFPt{9`x9+l;F2m}g)jzF&#!~;N&4-wgkU4iMj~S~n(o6_iqnhSv9@f2>s|R(pR1Z4p_Zxr@w2dGK7OxB7Hk?Q>Pbyal&4S*I<%qx(aG#;rX8?*Tc;NHx!$@%i?>(pFQ%t!gJYp5r-2>s8`{QkA$TQz+m0c&TZzFjm805ik_`}>Jq&|_`f(dEDZ*RJn&8&Y`eM?{O{_cUn}dg3&0bE9JF&e{q&M++$d~GrWy#~?f+LO`H;M;|<jVE2(Rq%qX#&VR9jVp4X~lrCH7b3;X8>egq>PBH2c|rrNE11U7f8O+yw|`))@&on<UJD&-5!RyO#4zRBs-l|IsSGao77K{^NI<}ov3fo=Oli?Dnw&llc78#gmbz%QQS^c1DA0mr>g|`fp10O;!sw3Ko$er)%$F^0?z4S?|&{b3HwHmmIUCvePqYDa*&jYzI20sdAB*-?WjnIh$J*=$p~5Kj6nEtca(1|c@}&l$aXqx?eMpT{rL4$q1^R)?%O?Br6A3zN3vh}M1h0VWtB<Iq@gT2H4t76CYTto>x!q@sN9J$$_LNaClS~+&lWP3?kmE^`YTN@*>y(gDVSm-4o%}Y5w>NY&O`(nQvNFu+UxXKlJRBsB~L1<P|Q1npn|ZlCW!lCrpiIGW(e0y*G~?`3fhwZ?O9K>C+5aOEHLzc8ilsiM6da@)x=(;v+hPy9zKr5rjmYC{IC!<i)cc2-sh#qn`|=dC0wuFZ^ryB-H?+VI0EM~Y27856_b}LzzV6z1PQvWuwy?DfaErcfE?k0wFt80mz5Fiy85A$!W(xa(!wW@Hm?!R<SFv@^5};dF!Rzt-#nl@pDDXtStwSIldLArFO!%D?RF1^SO8@~D83OYNCWg#xI_0~O+}F`!~@iExa^;+oN|aYdm!W~bk_XxklkawYDA<a-T401)JWNbWi2v450<g=VaL>F$y+N6XR;LBJd_p8x9!-%_O2>s7#Yal;P9$Kg=mEX=6KIL@iv%B<=E>n5yCGXYY<ejKds9ons_)@ey9a{A%Th*%_EKYxy;iLWq=o2<<Ir^Zm}l>Y(6p*Gz+h4QsVW+k(G>iVUU}!5>Bk^$X4`L8h)b#X*K6s>k?{CBq3L0n&aFx*P6|v9i>`!!Sw{&k?mWMVTzD1oPz*y_h%$b&<D<e3Vis_l8dho&0OBgKT7~0wfRi^u44S73(m^*<3k~ExEv7I;GRYcC>0cbZ1AUI(waPMY(XD?(}tr&%E3(EnFw(;0G`JG00hIHjb}mVLW!G*v->J1VGQ~esQY3NPE$QmK*SBG>8k1HXsiGaXG6yfcm>wwo<|X$3=T_v79bfc&V0E4xfuSSN$(#NUh={(lR=N5kri|vUj~b*eG|dt7(Y%OBynjUSLS=-ZmqNSTD<J?s}9@2I447l@2DcjevQfN>`1+G#8|Q99>N*G&e<!Ryl$wwY<>(sIqX*UWjW;ofmm{+olkK6eZP*BRc-Kg=*V1P?1zf(46Ct|dL0A$#7)GRTVkv{;m7Xk`0x}W2!kLazaf$vweghxGNg9Hp9R>)XnYO4Z-kgmO!DD%41N{-#8MFlg)<;bKKQgo3<IZNQ`9iP=Ea=@<3$EL7`<miI7;k`n9nXRP!T5CQ$N}HFp{%t7i42Eukv9L($X-{wGU1oL^8S*baZ(D<|>6D@YXhn#R^+|i~64@3(M6%o#zIKM6Omk6yg@}3@k0e3x5EA0CoU>5_!V4Rrm!mRm$Mp6pUh>=Xq+16V5@+TIR7+W6u<|mobruRO|}U5-m~XrB+K?jw$M6nxZJGymUzv(=bH6>Qd?@)Jv!`FxC@B!%$mULXoO8y=0a2t@p+jTc@HJhPr^!NY%OQW|+OL>K*rtqyD5u1}f%TK-hu|gb=s;ZE?T1_ie+&Z78{Yo%dnS_^S6_f6QW-2!#P+&4%fsND_KA#ZbdC8||To9x|=#Z^n0YWDXZaO@~^<A``y;<3oEqu<YS@yw`N&(6DSv(OU?hpN^X{p-;@|bTOGo3>$1~!DOA$a>+QOg-lqO3z?qY3DJ{tv`O>V0^P;_`}f}0R`cf<Z)@+X0W8jXrV7k_N|UzJhL0<({De*N2l(DC<M^z*0@tI_-uC*<P@JEBejCP~XV2_y_=2~~VD|7o;J@Q=2Y%jj4;~!Cs9XL6cmLk+H|{6Zx$iLylDiMv?_Qg}p0oGfId`usTQ3KeF&J4YCjtL$;KldB599lPUF6M|1z?m`Ns+Pjnq3R`RlI@tH~)U?I?vla>sIfK2H(1W_R4mw{30oYb(QWtQC)RF&mhkJy&Gr@w<IetUK#{#nHhNPJ`cTYGn_5=)s6GGI?CM!8ZZOLk@VjF%6etHYno<-D5wJ~i$;=y8tD@;5F8*9$3qfnBpS((?BE+iQ38T+5D`N<4n=s3Fan7oA|)asB9bIYh654-Vw%{vN%v4oKitEW|7d8p=Bz&%{s90~MC|Vn_SJDHm!rQL2}Q!XdFxc9mcPdux^{C4J<@p+6>+ehBI=H@-oA(Q>m>lOi!O_f2dM#SLg+%CU>f!<s2m|xc`SEEB~w4@&hoH0l6?4CKru74g>*UKC?TVpE7#SzN>`+rZW13e?X6yuQ>$oE#))WM89bB&f)$hledmI(hJa~bPikKAsjNljrD4x$Lb<bPlZc%Sm(yf2JzJQMRvj7s_3|}`U+)8oZU-p*-e5*8$L{|kzGnJ9#yid}NhXbGPA7mNUZ}zOdGIUgY_M!OZf`IMFM=XNcQ&HJ`9(yOVhWM{dv#--Rm56NXDz(FT9T)oNsb|CqVzx@^x5KJZ1T--2?+78p?JQmz2Mj-i&{jNZ7qrxDWVc!YCNAW$R4beG`7a)!K>T6#8f^Qq+FP#Y72=-l59M=#a+1+7-#x>cyW2b*B$JYV}KP=QHr!+Kh0&{B}&4@!3s|td$8;l&Xr%SRv<Oj2Te$Y5|7$`0Lmvl0#yYTZFF0=8ZOcF7Az;JzB_;xZoP#r>q>SN6Fyb#G}g(?szP+hjb^*wkU-!bI8#-n66gkTy%li}ya3YgnoT0s?T~H<pQTzkfUr2JLhTdG49Nd?Vq(qw(@U_scR544<2K={QL#Bo$~tIZG2ly6Oa0O>M%ulqN|d@>jVXzG+6;%vw>ZMA&n~4mj@$(a-qP;Z%=3e(8*4}2SxbF*1wkz6w2O<L-g)6a*Zh^aL<&P02*J>vcdu$x0>ea(|I{+J1i|k_jJxVEc$-9lKPq9KM&=1ibq=A@7(q4(?iZ^Vl0aUNWX_VL{0c!Aia^;>vfM%aP(-0fAfeo>GuvR@PV4sBGVpP&RCNo4d7T|QOB)oqCYz)x)j_s8Fue-n)$5GochB;=L<Hen4fZj|<ZqcsaRpi*bqov8QA-fbDmy$4$x<~vTuOzSS|RIBr(FgZwupF;7k%4=G{v}QiTcaw+>eTBkCeTydjLL_mjxNU(2N0#9P%C4V{W-+E{Fq7Ic9KzG`Tlc>^nygRew+&u?f}~VG|ju%me=uL$fASI}*Jso{hmPB#UM$Mriq@f)$ZIlypR+&Cuw@Y}`syalscn-8ewx_P=+bi;_7K8wg`M5iLs~1ePvO*^U!MA}fh)8x1E@|KWBkU{u|CKp#_QssOohd`=iVOTYsJi{>7%%a<gKKEYCvFD5c6rs&l?#K?93XAW(`ZrIVhs59e@{M~Cg<MVHk80xs%jS@Y+sTbK8`pp<X$bN^$%MJ*Vuza-bA*7>fj9m+epbkD&RpaxnA#PsnPl1(`=G)Lx<Z9rv?td%rI2y$LKnzhJb3crzx*v=3e%$!-_ygg=20jd0KZdJ<^#ej9+B)A*B#%uHif%=0U<9gD)*G5~W^|TC5{naf8o6ojD2eCvw2eT<ntY1TPn58*r{(a(Az-a;dIZYgHW;g0bSqSjZaMvstIJL@ce+E&cueVwn}>T?pEW;!QaYX?8TUk15Y7XCK!Fv7Vd$YVRNsLURC=x4B1Y!P$sl1nf)cEZ@N+9BXpKjIcH?C1xOi5onk4()h#fg;^uj<WDNvj$P`?+(Q!{~D{V!#~;92IEhRR9fx!v)#D3VVa9Md2r(d)ZCFgtg~!7pR$n=PP_RvHVXgat|~Wrxag3COLan&|CH8<C()%HeXsNeeNvzt}ukm)9=GQET<gIWb!J^soqQig=u<kwwz|5ZUi)BI|`%8*!y#mi!T)&=E%)YP)D9ri_p0q@|zN75PAg^rW=|ASz~FF-DF+uy7V0WlBjEKSaDR?&gPTPL1!V9d*AiDVtj;_2$<!2^roik*@M^|MVy*InWz23Z=NTfO92|K9+BC&O7Sq-815~Nl7m=5N+%KZf4#JB^#`c_#6fWye?0~WJQbjpVB+EunHaI+}(vLCf?n$dDT4zCZ;|ce-DT-R$I;e{^;x613B-PW%qcqd|Y}&_6mA4nZPn;{_N0ehJyHcEpehCJXuz)=ZOO<|4w>6q}JI3WSZOh#RgGGa}GP2!D%#mnTWO%u;j0iz4J!v5*NLsXHXqfS~<mNLx~XCBNT#aoMeW#nl)(Wa1lv0I5tBwzM->-C>`o|T$}!#+MdMY&BPKn8?SL2Xx-cNv^m7MHHpkYUXt!_Bu>#(w9BaNib<@LB>j>ltf+~~MeeJFVx^@Dx%|IE`!@EWn8%-<Jjj?*BK89aPz7#WL&qkw%<~>)L?BNr!O$PMffp)+r)+prS1lPC3rh*Aj|GW*^*w@Kp9pa}-Z!Wlxak|0l&)aYW*jz$kIDy-a~+Eel!yD*MF>GxdM62wl}Al3XNK`CRUZMhNKEh`9qep76or|d{h9#7hhRhT(vEBLd))7$zYYrU3x0TB$~F(VHgoY<qDJn<$eTPHVoOuCDgWw6tG+SQ46$fWPY{&a1S|H^KSwomG#yyTDSzFZX87hpD5B7VWHsZx&e%#LiQg9!iO2NAN?S!)2;VD2;1F9a;L%1$cfhq5;zoVpTC?JM3%gt;=`Y&OPG%olpBNSFGi6FD&tB>HThn<mCKk>Up<s~|niu4ygiO;rAF8pQ`YZMLJPJpGL0KSq^f<P|eAE@*pJI}fCa@9K>YfsGu&jMds2D#Aak`!a+DNHuy*u17M{yTyPm5f;ouW$X%?gQ5xemHWge*lyCbNTVEo*)6ab0L+PYSJ$N~OU?pdAn>$>1!mtN{ygfw(ihP+AsRE^gR=il8sde*gR2*<<eG2L3m7<JCoTN>tj6q^ObPP+%&_AC#X{rbzPEjs8fo+mS4DFs`l<kZqrm5QKJDo`CCR`w#bN!M-3uY8M^Q;au#H&<zD6$WoPH3GTctomzjwxixPiZkYuo<WSgMc)LEE>lYPw7!X)!Dzim_@LN06>JUK<mY9d7huA)(=>t2zFT4mR2*Aju{MUlQ5D}JmD$?r=l>mg@EwCxu?%QL^N#vfS!H-`!RwgFT5Vfej>ea!2k@bq%RG)!42TEpd`l9BCqS@n?V`U4ICr1VjO{HiSP<W>4IrF2~+mp4fY$HQ^g^>(_oB$&UgJ~o4@2q<_D0wmceljOF;Z~OC*U%jw%b|DB?#{6xHPTOodJLmYjQ2QWJd$nB-etV}B4-bziPZl2TtgQal9J9p;W!?;S6RFfVWU}8mI$fl6m-Z1qqb5mjeCG(bL8;ZrLUs%j(qlzP$RiYQh1q#bno%t{E%IaaG`8*ucHSsXii1`(Iq`?DgQaGlBO?9nRYs)4l?NVamqCFyM%~8PSIrO&ty(_8d2_ZV6*{!N*4*vmM#ewN&Fo2_;Dy;uvc?<*gSPS%}+xseC^JKuk+CGWcOH24e%fr&xvAuV$fQf9U%zU5>IkL&}3w%%AIK8I!&ZKiL6lf(4-%L8%!<KR%fd<lZ|S6b4BFuoiT@^U1W%lr7C@=gH#udjWaCitafAsfj2+;DrrC8l|59AAb0<-s11!7(}gH=+NRnQ(e=<E4M%B+%?m=yFqZ}5FMl-G=%d6@+n)J4!S?N;?;x7l!4`fpgUbLE6~?j=Xe`Jm@|Nc}+m#WqApZr`<Kh6wgz<Uo{%ei{QxEBy+Er0jID>s{{omjohJmOhn=yB*akFUEili=t1eqV<CkAl$;n`Ab%OsB9AC7vq_D1}LPjtfyopx(OmsCc@X(N(b#{@$88U8S|sxahwp_b9iNAOKKa40<vWqZKw3-3%XL;txVhti*~@O<XK(TJVRaG1(9MIUcPK_<2W1kb84V9gQr-Lzc#8A!tcyfT)*z6r-Ll<zu*m1a5qnP)ooEjcoV2SD5wAA_%EHT|d-8Zhjs+sKD+=vxk;=4_6?lD6VIib!7hf_p1fBYx$4(FC0`9^sb=h$>+jTF6OBgtN?>GM?kpPnZyZ&}p9BsczT<6WGW0T?wxYwNEo0Iu+3b7&_8Kd0&2btLHq0VcOClDg3i07Uv)@ze_CW=Q;7bFpqbHT8H{nye7OhxRGAMs1t>IZMH#GU<g{?4ceJ|wojrzek;hJs&q~w;9CkD?S-eWW(I(x-*z#0;%8$BnmLq)$;|=xC%X6tK2Bk|k<Bkv#+1A7#G)Maw~E77^wI}VjbXT7UwGz5As2GH2V!;r`qD#Q|M~?57D@PGJ=zC+crdmhP>^&o`m#JW;zsi<LnUZcO29Hxsg&#+2W5xz!F>s2oVW--{6owZL>JXdM_v3zqf9<<@Sn`t{NIDR42yzaMp)B~CnKEE0ZO>o9xu?UZgRu)V6)OMe2}7hy+B<vbO=PHNS~ZJW}y`k5s}(si6msL#sjYKV({V#0tEuU0kHugYFA5I!$G;s##s&m!$IRhh_(K{G*s84k#wQr%*kf@=1*sy3YRq|LO47m%w+q^brtnlT3ll8&&uOrwQz{g2nPs#*!%|v1-za$V`K=2SP&Hs+@SF!YEvMO3h>fqYVyuS4Tiq#)g$_QzmHX5yXflLsHqUi{=LF=a<W4X*?fu?6zsfEA2Bhpl`6WGo;;CCv-n)CK-#LKg93?&2y9ej&VC_OwNnDwV#Hz;8<|SxCMhv2XuDKuR0yR~9=6GD){l>k_OXG1aT~Y5xhAc1T0=>GsN3p9D$+OO3Ri><G&1sNX(&uMI7$$-1G$ZwYI6>P_n%dmAtaY96bT0pCKeS{=u4Bqp{Ya?vLmWo({afZG@=+N=QtHWsM;35Sr+X9ebTcK(&o)8%)D&yK9&9|=f-7pWelOnNx(4CG^avDfhqygS#VPN#n=*HFs(@#%!6r|kcQ;I#RZV2?TS=}144-|q5`C8jiSOOMIjcbQC0yD)P=Jmr<rW42E0)1;x3Sc2oW%#3Px0EhjAYb7D;O;CK6Oe6DeY#FjO<~VDLaN;f_KrXr};$2@plcWPpcVs%=toC2KVkw{A6+aBvPR2^lo-z`;sKnIzB>>NE#vE6BN({+pYACF&N-F%ptyX%AA9CUSzog9!$hOa)~~QkmDEDx#nn5zA;AcPTC|Dqez+(4-BYsTNhLf;^Yu;_#uYKAVkq^ofLt?aow}w>31n*(O^>Otx^jj~6pzZ+UlKaw<E<wNkeiwa*hW_V~^Wn_qpAJvDnNuU2)ASSM5Xo6MOAv&8oL<1=TPsF>}FJ(XiOULHm)TPqc!Iu&U=*q=racav*`tLxcnlBso9>of_s(c~No%!7*5ZAMKc(UCYbMOv2<LK@C}>y{WCyd!rus&+Gdh;UGfK{FRyKUa6MI$KRnjQ6NYnPT6GjjDe7`>4-$SNFp7u8db31ZMgl-HooSP}TM0Cu=JFbI<VaF&wZK!>!e2#n!IyGbu0r|6{gT;}Tk?v!7(CQu67_@8-2CbJL$$0p+DC+>oJfQD((;e|7CDoO97kR$;MGTmu@<e=CUnM@8C=V3xScmi8umR$TTh$H;MH@G+o)hc3sbHjaL#m{NBgEA(ioT*eqVT)HYZ+sa^!tkP8FhMU+GN4*a@DH-?Onry_2BgYmuWMpEj4iPi0_G@ZXkY;*Tk<*lTv@5v^6+A3>ECEK&<627$DFnn($8i*b2`%J68iI6T>r`t>T1x?qf^i)k7YxTnB_q04kN^=TEnO~6(k(buN@@?NOKvV(g;rODiJgfnDYDMz1?^($jrsh3{;IEbSC=o%{Ka>FwtxPvbTM7iQ+Dz(rVKHfF$9A-Q?}G<g@aPimCBwEn1~YHjPYY9RrRf+L)B*Z&)mM5j3IKbWZIv~>;2i;%gvmbVs&BUKK>H7LioDfXKmko|M$#RWbC@~Q(y6$6R&)b<K*=1i96fnj!7LAM)*hhu2AsuWBW4C&fLB)W;BpJYkkJ;54)W0O2p+}nR-3rE^Gdo63NslL>1GSGK44~*6LB{n93A$qHrLF*mc6?a(j8{=?WA?H2bb*sg263OPg22nwr%_nEzVLnJ!!kvQ#K2sW0<+xtYFqw=%_Nn`~D*-Q7{U*+S)hWy+kTW-^UO8S&ZTBd@g0))#$wpEFalGjCm`2V}uE<@52Oz5ULVb^FRq+*QfR+mPWvy6b6OiMZI%*SD9B{E2GY0*y>F0y0+a$O;FjaKB5-pkTdrp;E?`iZNYTMcS#HWdQReF3jT%8GimCm=H@cs$IHrRRi@i5&ta#w;)6i&H}~)g~e$WEKvozU^IIz&{~?y@YS;s@K#gFfbxkNWdwqtC4wUoMjFgS$TSovb1S1lCRkWlIJy3cQRUyN>PGc>%#7Fl*TVt>lKh;x;-$3rR;8*;tMU`Ik)yf9z~LN)i~56z104jk0#*UxS|TIj9B{9Zt=7|gL=;&h&BD;Ek|Sx7^RPewdAgk0v4>EiT*kBKJcdI*DwJ->$Y_~k_S)!FDnc9(O6NJ4coAddA<3xTKS2PX-NbyL&IfWtWlzQx(HDRPKqLW387M79145Eh7n`j)5SEGwhhf5L8rlF&;6!MGx<GKzni7yUv0&n1fd&~$M2G`TtSB`>sdGRo&!;PTEKllLnkY(8CK$0;v=uU3izOjmH%WU{t*Sv6CU?OvTu7-~LUezjiITdYE;I<G?*vRGNPv${Niv*RoamK}!L7`8t2sb(gR~E#0>pv$);e12K;3i|5*O9RJ`qy;vwEQPIL^~B9uA&#540*RIvTO8#{`MuKoKSLV&OoSNxN9Mo3v)qCKZ|l{iW!FNsJmnfS$CgWjHvRW!)tx2byfFcqp;~N*9f~a4s?wz-aJvG)VeH&p8wewyTMs3!!wmDCi|fdNOhzW<_T;DIhet050i*tpfpuyaotyg9762NKR?e$f>B<cu3FA)!b|qbwCvmRPhLuou~wsnqtQR0P|1)92^o&BocW<B*;OO>j89v%F@b><ir3i8j>L)1dTKZAW#561_mQQKmaX#H3|4g8y9D)phhP!Uv&k^-axQw6D?gDU`FPnx8(8Xg(z_yskKWluuG--pPBO_rLWNNqx*8B@fru-ZiCW7?wz&&;h31U<<Vle*>}XKUlGzsM$BbGqU=!Rxv+}Gin0#P@-}R8{eo-9!Ma|TWf3z@8^67Q!j$AY*SWFhACbbeDc%-bih0VHfAeZC&ysC)9__o&EEuF;dE{uytF|4xn|>EXTARmZy8sY6xD*yvqM^pt6mpZ$3OH5dz&`r^hr=0H^4fvmt-Gfap|C)}o9uQ5LjiEJ>Qt3U+uGtdbSqW`?o27Mmy_*ltS)&Lo9$bU2TuEeAMC3uG_~@gOS?_&dGZQvLP$oi;L&th9Gp)WFm}M`+}VJ+^uI>-eIl{_a+WNDc=88woDrLSYRjjI3eXJLJRn{Ka<Js-Z+8HE4&YpE75x$&BgxQlDOhk#O)=)d%ZJZHrP~%4L6sC3vJ0Q(NG4Lwb)s*g%g5!z6NKuB#dIbb#s@jkK{MQ<Dr3_W&xVjlM6YP?GTQtSl7s~eFk9U30&+W@+<X9Uy|ez+2zs(Pe_JTb<C3m<iQ~q^!`Ra)AgR8*iXG0hyP7;KF~)AkI;{AYSmG)-i_$773taoIsTF<=H!eej-SIagS}v!>)0Bl~C!c-8^AY}a?W(q5gw1n&66vaKty=7z(l^P9xLOQa*?<a;_rR?*z~!i~Jle>8frdzjo{HP>*WijAYoD0V;RRJlw5lOw^nA$M$5=N)W1&%NO-Y<S!k*!J1?3P}Ejy~~RKalBl`=CE0ubZ}Nr}J%;53cN7jS<?qyH!J62WPWEUddT=t}H+yj+K^{@0jtA*eZe(Czam{x85gD7F1vJx#bYCDdqhPTg&tgR@``?Ij6S;6dyj=~)$=yoPh;ii;>E{GJt58ZIJ=1_Z!GcnvP=TSQ790%X>qwzL5^@9SIEQEIwe8bf!5heveZo<nSr^jOQhdz%SKr_a=djM1D3(a)USzB{bDkW$u?S!?0*RPoe#bW3jtdnK3B1t|jXTuDMjk!UsdV#45U^#j|PE4UHKXAeUaE@!!Tq%u?vsf#eNe`3);x2OG+rlZsR5)10r6sVUa^q&K%)zyH7gecWMr^kyaz1_AHd7(9nCIaAAndd?B!$u4-t}-KHJyo+A=o0D`!!&F!oinXa9a0Irwa|}*$MR}}A)$sKY71}}fZ&W(A#V{D%^%dOh!gKWn0fLcAhtoKx)#69RM)<b8G+S+N#KA_g(9+_7B2g<qAlNkR4*ckvRa&Sez5BGCM|a>c#pCNc*WXe!hNsBn3DL_)fKHBijt0eOtwWXv2k9S=@py>S02O*ryK=|=33`*+vgi$w`Sj31`Mo%kQCTh+GUa5cxa2NWLASncQ+&~9|nuZ9IzE{JeocOBG?2j1DFzdVibAM4fu!?a!qZ)gyaL?GSnrP9b0o|jr@xuG)UPT<U@|_D4K1<244(=5t3a`IiD;OUZEgI+qi+7B#!Rz@7stTzq!0RT{loq2vM>Xb;_~vR@hmgU*>j`-ig<V?Ufh(d{oX}I>vA%+oT`=Lxwme)Cfa@q}xe=cK$~1e}p_gt-qz|$__wf*2rWfIb~(}!gTcTS+$k`4g2FG-T$QnF+VGwhMbKBf()|T_T#d)XQ3lX(UKN|CKPquNOp$1ffR7_Ss>&|sF9z7?Wo#~g6BhItnW6EE_S-PjZ{bIUE~T0MQMXlVv!txsq10?t}J&Rf33V^9RVH|Zd7AH{BHJ#%W_7ORL|-!-Am*Frx<L@55=RVvbJ0ylh4ut5)-{vTDYdUZasz_mLlVoh|t5(<r~v>6Wu1Vgg}iVKs^+StvM0j@ouFWPVe1B=E12p`#eHaMh{^5)I5^wUEiXxMn<Dy2&4=3EI)P|s5oHLk);LI-SdpJO*hawB}`n;Qp%ODKoRRpGDW`X|0cVqcMSM{X;a{1<=)T(B`N}3Y1X8DEA?QVYF@$w{-;xapUY+qP5&HOT~;{J@58&RJ^($F=<z=}Hs4rW-`$?dj@Ry}f}!O?O(;%prTG7QN*d7Z@v`ZZg2bk+3*sK|AiEO+930F^6Dkb?sO}5TYLA}EKG0og4Ty=;J83fj7WeZdWbCOw^*;M(eI4l_oc$IZ`Ru23(rCvf#GpQ7T`{U&73S?VEq6$8M_IQtv!Dp%asUdBV>B`v)<ah+3rkeKogoIH{jV~j-Yz#G${$)|*vEKrM~<0nbU(<)6q5A6t`z?nW$Rcrii3^v5h;1t*u_1Pkm~6ZG4bUf!k;o!ZLwz25vectHa^{($swcw41vQrm`s0n)=$|IREL>k4cQ-2o|*>Oh?s@xNmx%oF(H<)eL;`-IW!4nTDtd4*AZSp?7^;wuj^D^S`f%g-t#~2#dDMLWu&qXw5j$OP8|OGBlO1pt~~-Ex;WPCNA#CRHc&e#`9p^w3fc+!s$yIGJ=)p%D-?xO<x=rfeA&CLO^Ejw6yCPWgQb&5uXHYmO$6X%lEuVz%M&41M<cOn?6C2nSK2yO=NfwPD!>f8R@ESNltPb{JS<pp?fxo9DB4K}_d?j?Yaku3>V<ln>z4=5UE!IWJD!=hy~=IcW~h}rQQNV4K!*&Pze(u;BB<hx;rt{wBqR~q#S<Y}#7jl2Vbv7}9d>Kd!EHfAzWMqH5qtSiN~@tmQId-6N=>c7#D#QN!y@W?8R)?A4aqk<I7?`c04OkRgr1&JJOF%b<^Dyp;r?r6p`3ZB-EJ9C42MT88mG-A;>)_tvG|X_)6aVM{bz&N?G|%y5WqX=gKYFUV$w)79y_xlZA%NwYEN@}YD(tdIiJ%{CZ1%(@F-v5ddJ0IWKroTUloyxqFCA$wt>30YxJn{W$yMN9K+w3&fH8QfdI8mE=>gi4w_uZ1MHj8i(b>7;i@R(QH~{?9l~QGU^X3~JXzgwgE!n<=hA$N{yW($k-ac#Q(*EiO7WW$;xwd)U@f#oez|C;cqcDhrIqll<{4aBCRFh3LD2gjS51ZPXNhZ~)Z<vCWjUbHb1%(w+8Rb#FXpZ?NC_<*YeX72xwnj?99^SU&Ekz4;UFW0+5Lnj{%yJ!EHe3mwDOzAl1Du``X%o#zKOkU2>PLvQH0Kx83}ok#&~3e3qVNRRBd5PT$@EuD3()Mbcdxwn0Zn}IK`+ZfnS9|=@!nl5IZog`OE<SP-7-Ne29oexvKntAurS_Zlo(JeF_0Gzwv^iOd&mi>n;5AsBPUVE#3_(q%21RK2Uj{ASpa)9wfriU1d%l9eKd8F4EMjrxgo)JmVDJ(1^Hz6`lzPht{Yo@44XjS&Jn=uvb^KAT$Z^U&@)+<=0QEn+lC(zsJWv+gv}dl5c|<wcU-8ba`yrLq?+Zv|?$(Wz)Xup$fyS5PJt4zzf!4fRpdk{}E3RxZ{6}C?!|_dd|m6Z2P54L`qASwg99TY?c#wMBFVnCC*PFOA~9Rp8Fi!>8xU_;d2LcI6K_DL-Nf-ow&A}vDONFSrd*yxQJ8_hH~IXgN#TI{K6loHb?`Z$CS@oIg$`0>K(g9TdE2)b4vm%_BGE;a}YPt0ES03zt8joYeXj^+s>T1`T7dcF7AXAL53GEeDQl1G>n~z!GARc$`u}hZqB&p<QWDi)x1-6$$`>bF;y@K8$G8X3fV%Yt&&wsqV#shtYb|DZf}zG=q{zo()v^X?nsS{l<hUu5PrXmMrNVMZ(*&N-O~VL&(%#pGx&D8uX95ziA=P?=;CjJSFzV*(`uWcPdV97(V-mFT07{T&JGUMzEL!s{{-gy=JYc5$oV^mJpY}-;J5R*E9e^a!eRja7)}-7eOkSVV(2G4C$IWuc;b26kJ4KF&e$Q3Os~{OGQAKR;s6%Rqxzzaq7Ojr!k{P24&bdNnXmzbwf@n!x$J}9i(_OCyanm1yN6EO4OhTOYOTo#0^|e)XUCVK>fI055&Nlb=oS5t0u=8P^CaPM;f0;B!QBD+s#^D3R0wXZj}D}64m%aFb$jSj^7+UZ1^W#Gl_VAW7X4QVG*L&_(-Xr8khGX6i_+h`PA4mQv`j3xuJOCnlO5b|c(VtMI@~+P4nRAP9<Zl&Mk9t@^9Houu0bx;-?M~G0btYs2oi3w#tI?1C2N=R;_d$OsSDGf{9`{mY;oBI>ii8mOBQnY1|%6ei37tqu%rtsvZIdx>;o-S=-CN|fe*+ZNB%0yw(Di~qC@N-1@{!nlXSh-B%^DeENR2fTVD2a1vv(FEQR$?)FltqP!v8Bd$2$6-g_rI+{`9m1%vx~4XTNHsWN4CfIoD+WI~KycG45y+WO}0#YXa8U_l&ojPZtzuy08=U@xg^97>$0YfQ}_yDl=M{ZDb7v7Ey<d-p}F8i}ie?m!+!0uF<_)c~k-@Vlf}l84vd9SBF+p#`3uqy__ofCKCi3&hGtof&p%NSvw2PH2(<Ac))gRqalshmPb998Sljg2lexFtl6hVfo7-;ldOwnNBQDwo^o-DgWJGUEnjB&rb{VqcOVYv-O=U;kKsQD;`q3P?0(Xh+qa6e!gR3?F?MYPf_0WD{_E8?Wg#z{h~c-@Nk`+&_@SsOzLWLJrmy&TsVj#Cp_BWq!AlMnX#3vS~Ac-iI5&W^GeDHg~9&Jzxeqtk)8Z2J*vWSb4uyC4~W5q3<aPViLTN-Tr799NGrj4Jtt!i=9HC*fwUmQ%9IFbnh9UE*2rHYM-A9?g|iKvZj24%mZ#a+x>aDp-lvip#Trj`Cz;rFsQ$5dp|E<qnSD`!#iXC8XDP8d8P)0S*X+LPtIXx3ukFdU;tpcopRalpCgm7ePTHCyK)Yb`RqaId^tdc7o3JUapPNt7dIu){tI{M5FEtHCoR6|)`ow;CTY_f?vMQixw6E{BAd0>OS}XDtc0YQUgtd|f9;GTIJlm+H7`e%fXD3LfGez5hjc_^CRT{D@TEx57EYB+6xx!(_nyT0~{4;?RyzBulnlSGZT?gl4f!Uy<N3M@vc2^Z2MiD5~C}tTZnZBe7zhK-zlq)2mhZV0XH9T#N_O4V<oJN9&jppJ$%1V5w1j8|fWpCL&LNi5uLsJM7!Vz*scWkJU?mC~%u<x<nGeis+=>@J|`5=37DsbsYwezx4Uyl#TlQ;HIL_7B}bdF@ezoLFiZ-~_M@DLT(j-RngKgkj6D^&Bg3?26_J^b1c4xmsO000wwO3$C~81M(_RrM!swiTUjF+|C4vyC|GlP~oPLEVLh-&u3B>5`&UL$SgSpAQgj>2YeM(rx{a`1Jx#N@}9qX$3n79nV${w(k?sQi9SDUiRk?sr|>!0mcyLeHxy^33plU{E|9PzSVF~Qau$!(O;pXsk|AbI`2Y*sX{mZqw<Og*n*6wrlN;tDT~IQgj8%#kHe4V_2B4{M0d&XaU8+ZdWGecIb)abXwy-Fjl%4RluTTFqR)iS5Cn=#ixXu7qmaomvRhcyCzvJ8i%B7`<*b++lATPbTGrWxO1M-}L|;X8Ma*(IVXFc>9`rER3<~rGqp-C=_&%a|K^Ck(5Ud!>Gb<L7pfrTZa{q$?4%zDe#nz8|Yg=R}L!^X2I;-9^vqEgsslnZ@{MCb8j9`GnHcf%Yrca9uis_rF%?H(;kkdyXHxy~tj?if<iyxZnz%>iJ_ujZhXw3!EG+bV48IdY35Zn+ysACqFWA+GX60MTnJD1A*%E(IDLe9JSd&%nGP8OYGq(wY$)u;7s9?MF%j>JZa)XGA$qccM}2azj#0U*Ext3iL796#+L{~~Mxlb9W!VTtGf7?KKfR~J5s!nF#sPhjBRQO0Ig2QEtARFcn%B2cMf3(xFn$S(UT_&X{CvS?+@4)#km29$XP19^;Skzd@hUZ;|n&R?Z0^xhhmsA)o}jeYvu*SMH6YB795aL|2HTp8ofBiKp`|K#!bKGbu=czX+P<!piUHm-Dtb^gX9l(~;~NX{<^<;+hT4!MCr6@Jj6!Q$IzK=)D$55wk(^V=kUaEFotM-61sfp&%ep|oxDd$RP#dx4~Wu20gZ>4&#PFU4rsntGA#&LJ7CF2VhE%m-U#MG>(A#3c`3(l>S#|GRYXAjjaK>*zkYZ2futTxUxSwz)#t($yGFyYC<Jj-f*8<sVZ>3}%Qa+~<FdPP7Sf=dXlwIN<6o7ASo^sGze&Tif2oO%oPb(wbpfzz4_n8o06Kcl=yzFr=^I<~x+rQy!IAUV%|qZ?4(Ad1z7+=$7dMbO6#-_@3bU?1YImZJ>9;N(L8wZcC_KEW<*eFAH)03t#6iR)cHD4L3XkP@AzCPkVs6aEp8byz>AqM<!yHZ>w>|gc<QhQ4&Gn5Tg!mCw_{|d8cgrUaY#i;mKa+i3fkYJc?}}u}{Fg<uS;)RHRKlAz7MUVV$5{SNm^2B%HxKVzHpJcyglW2|4$S&`cC?Boh-n-|ni=G*)Dpw~9MDM<W~y4utLe3+caG?XdwdDI@V{WY4Zl4r>Gfj?q_=Lo}ujVD%MF)yOWJQk8Y;Cq5|LUMUynP=J}kWMRt}8!TZ*UwA%VqPQQ7w}>b(lJ2zV^#{3V;WPKwtk0Fqo*tvBT<V|gE!-(70xl4mD&D^)5z+ebwLPyc+RL0INaGMkGB7fB=BIGNJRTk=+9{MhoUCkW>7oAc2Et*@iC|<C^&1JNM*-1;o((~!x+f_q2;$qXpXg)c9QGAo0{6(R<W2<?R4b4gjxGE$S$2U=RucxD()lvS*|l$zB^Q}n7PYzdP-9545N+21i1s3%%eG&=T7AQOSX&=YKbJJ8ZH2hs`cu5iSJ2v4zTM3PHa|2CO7<K3-^W_cv4%C)j;>);$_la6S#dF-FM8KpC`gR3ozl@q{YTZj>Vv9PKLxv0N5^!e%FZZz4xRkenL$7|o9d0Ho;bRFsPdOEdra3<@U0up2NHm}-Wb_5R#qZTLo=DeYSoPt3&|=mYZ=Iq0G`>dfwhOQWI$m?L(;!<tLD7%ZvE0|qYKwLZ6nQ}xGuTe%F;jQB2rjFo}|p~ixTg>daQNovg%drqFS-cTjO-64SPH43F)*e3OxRj#BO_r0KqMWOJ};+EiV)VPK*#3cb{c0UxaenNd&1ghOAKJ@wx%WG^hXr;#qS+Or2mjziJ(%-681(F7(}x4R2L2!Qxu-x$-|dJI?nM;JD69@}vN-+5*(Tr1cAdlzj-(^1~@?CG1cu@2!1Hmu_hOXLhGHiK@;1NtO<0AL|{2Q#3?{eY~+i*p<g4_er&^r&_HT7F(+|&r%)=zLJxlK>BKBtet~Bg|B-n=t&)kql9)HBiY3<h(fI)Gu>B=^Q#%ZoTQV5>Y$RjGCe>Phj1_<{#x-&7R!QQ)YqX8Pw}@E^FN8$HehE643b$n2k~->?#kz|`_ES1RFddWXx-@~%RU0T$04c@+D62GaWo(qFGFU;-+f5XRk5=C98pm%s(&s71ykLr>ZOLR!c=9>kr6D0NCCeD7PE{WVN!kycrKA^ERTbrGTSzP<*XnUtlZ(NPx{3t8m9ThKzI=$MW-MuX;+1n<GirSMB&*(r|?<|<i;@!MEUFwJ)1e51p0c0?iFaU7VKrS^ZMEryV}S1RE!tz$-R(UETv=MPs7UeGA#|%<cQ@yz=y>kS1!>A)@BiqMJ;M$vQgNB2KdWrJHV-{JYn&-HOTGc3X#Gfb_{uIe>+o_<05qW`%&jbKu>Mh<(b+Mth(E#AT#D~#Vopa!t2Z;X);}&s8%LCm1=F+k)%^~yzpaPoo9e~vrY-J#ZSd4&r<b|*<_Sn^AbqkP^bei>K2iL?ehf)%vz40jp^6lrpRznpU6=L!-f?E*oX_)JTRh7bxI`9sF0ar3nx4@)P&lp+^!_?b_A2~4!s&2HE4OOhElMJ^{{q~L6<p#Tv)Z~-I||3*&9cZk(NDczI--wDX=cWEtZZbE)-d$+MRK9N}u@V^z8%Pfu7k_L>U5Y-7%mY8OhQ&mpPq+4VRi0Mz9g{5Jrw;U3^PxQ81FACDk4y8;!+*6(goswm_P$@u9hDo<Z7N%wticB5M=9FOFb5!Y63(c4XsABs-w#@OwfKM2t}hw~UEpuG7#w<_)$^2O*u*NpW@9ogNZ^O7HKHuxXF)PP?{~W!4s&t#PiQt{Z8h(qa6NLP|D*ildB+vFUjh13IkBpC%GyAYqM#%7YO*)0Hrne=I(<Z@v{;Cl#KQrh!fa(6IUE8D7;y0@p%gZ$x>Rgg#0V0zUXw5hd^hSlAp^IQc+Nt<7o+Ego5Rj};pr5}5)LfwqzW8T<po`(EMFBcztJy^|aZ01@fuL#uNxk%(9It2!Oh;}gEq$~2$nc7H-W%^KJ5ZxV#Nj%~P<Jl0~-y)y@bJNhJb-UD$dwUs?Mx}Xse{S^g1<22+&q02I8e}j=EdbnMC9iYD>PhXf?$up!?<DT!33{PyGw;fIMSB`xkPNnmGLm3EHyiC76Gl<Shavr3q66IjlKwG!|Pvv<FVxh)hK9-7E5YhKtPNpC?&vuhbZ-&;jaG{Cyh&!0aj1JIqYn0&Lm}1RX%N`cvCG*ZuQ3;0;a`o|88d+s(iHk!E{iSiLk@hT6SrE&^Kx$gkS<!r6DLddwEUH7^)?Z@Z09!Cdyeig|)#aDj7vgzoNO*fRLV2RZ9lQ9OzRQ*Y#9X0rFaSv}19Flk2)-#&0m#C?M?A08rvd+Am99L{Q$(Rcip5v7#1ti<PlI$SUUlKOD}DJFtJ@MiB<B7*A!%Q@bpFyR)DWZ+7VlNs6HOdOrkvndW*8{ynAPKfCte$6;0d&`+{|FSp{eAz1B|A%q{%JYS4X7eqnh6oNTg;v_(aM{HLTXlA=^f^hg5Y0zT<T;BFt<>6~fiimVisj=R}d92JPsmR&qi5&uw-V8wd!NFem{DMhG!58<AY7_gj?kjrx&pyyRt=ElI;v$|NQh9fT|=PMnBc1_El5VL)%yHdtiBJwN^y>bYNq<k)TC#pabBuMJ^i89v%Je(p($@cQTOt&`KhIku(zAXjQ<k^X7m04*MU)m!a`R#$1WPQEm5NY*mEDoy3sd-5r*DPd|U!Vr<Yu!W48!yDv;?E9TvAjZxGomQ6It#UH7yHjrr%K)cUYyMZWgD`LhM*JwsNdU*rhnfccnUzJ<1}gbu*n_Nz_6>bDfAI#e%M*$Oo#A_SbgLcM8Yzf8-u(zCBROQ>tH`5i{dFx>R|IELEZvs|0mx!9zC>%poKb3%g;r$;RjJz{bGDXM!EltvX(D668=4#-TH~E2hYIp3=<Bb7gen$L2XQysLm8P-K*q1hscTmiZ3NUj2@((>N}~&|$=he<f&NG&?+_x}aY9lR*<4pn4}IdI#Bj;yGS1|K#sX+-)^yRI3a1@gRJKWsc~j2jSaMB&Lxe=>MPUy#clh0mFoPE@D}1#B|MDsfoKM_5xEI4-T>y*#3g%M~dKI?e&Vtg5UF7F;uZNY8^yxB>dr9eQmP%$bg=bKx3)Y4%-@5BF=K$J$6(<Whmui|C*f>hqWV9`Arz$Lj-n#NJ=Ro4v%RO=p;ww)nN@dE1DKQuf#1AcZKYQ(2@bf?X+@|iq8N|{m<TNWvOhHOyluC*YfKktF-3g%$pff=o+1?>Xo*<L&vi{FJ4p5s`(~7FAqJCjmivlYsqb7R1y*M-&L+N=CBho1XzhR>45E}t8)mhVCTwcS}t2;_e)*o!Uk^#a;EP5bnqXy_a+<59EYr3$(1Zy|7pHwVHR}H6XLF|uM>M#sg2JP8jOscW~xW*}fbtyl~Gs+p+<u2n8A5)}Wim1R2<e2}6oj&52l*UE$buHW~B3iXSi68n8el+ecNa1M_$D|Rx&{2V?FCri<$v^gvXr-!<AGSn5T5tKzEi#&N54k3uI{<1!b;cdm6RQ$z^?D%p;v~bR1}7fiAd0oH7Jm>te)1o73F;hAWWddx%fi_GWuWD{-~VYa@Br?UEUdy0;n75Psw^Ku$#kA)HBr{08hV7PmRBL&w~V(4h2qxHB7v=#PMbtSg(f2DnlUI@VW)cUvX(e$+kgFa_1_H0X<Q7Zx(4$}kDA#b5{Q1%NQ*GWUcLmK!o8AZ!%x~mQ?IJRl)mR|&W2IQ*~?`e6#|vT9QBB|510K=M0(gdFTasOAS2Q#Q6)VzvkdWJGKIGJq!6_aq<iU{WW=XB3Bt9(3M-^f6p|NLmL3=9a-Lc`Z-*<)22Ey*8BNH3`-U|W2g{CSE5#<KK%2_&s~<gzyzp|xj|PVfsi<DvH)*OpX-o;ePti`CDFCx+u9+L`pWJRw#fG|6Tk8J<X^U1dr=?}@Q7P*-6h1zxmZccns`Pwnb#A-{8F5Js@ZT5{kJxXsGd08eY$Kl`nlp28k~~Vc5)D!rkDucsImfTotC4hgUgSiMUl#}BGY6Jcrb0`bKPfFB<?>^UhTyQHXxQ2?y|t$X&N*UFjfO2HN=F0oM^_JivM7iMawHe&Hg%G_%VlxS)Bg2FY75y-VdeU<zSid|+|<tnLKA1(HUeBbm!mK<oxwXw=4O7NVC@==9`Frw!kO+@0AF?SxLf$PHS?j16ww4Dp23>IsW=9!&s;rPNv|5OzX=~r)b#c+|A14)V)oxxCnAgj15Gn!>yq+9`BTs|WtO=L7DxpN*$3MBM`JT#AGt}c!xv3<YI9yaN$~e9vScPj%GvNm2(Mm?qL{jr2Qp8#H^y$nk$uqY4NaE9K}}F#*AYG&n~;)p_=pq?x=7d*k!n+J$k0Th^r+#^{)bTPDb6BBkerp}{`hK|)?eO;#xXu|Nic;4|Ax|**R;+lF9<v8--fQr$I~m6Cr_Lpw-3Js9!z37!z2q>cR>@Z)y;zmXgw(U?Cam8X;CSl=^Q}_1a=|fNNgF^7cRy(txvTvP0Gl4g8pW4Fp&}pU$rZhSd*SbU#(Lt%&!ec>pTlw%9>hSj|<e_sw%Rq77cipIw)CIbVfMa^1=M0a`E<W(KTB;%~VXYtxWJ*h;2?T#(LF(tk_5!{EI6DpCgc;#Xx~*_o3H3lLF|4(<`QaqW(;h4&|b}_foNliCw9fsUMo0lE4g%#VfyeKL|%MOuR~<WESrqe{aI#>fa{2lTY)lkPM)N-q%i0qhHxUvpONvsddtKrsUY~k^>$;Ix;iY6!C9winrij9mhixQ|SYlt#)!b1)z`3b)D0Lx8%*f!~Ke+%InY;MA1lu1J#UX-=5c7ws`N`HTVnCkXu{QcsET_7KO6xzKmnJRs(l*VgCGb`||hQZJ!;$hIRPLB@e%&eo^x)2B4NVK%#%x2t;~>z8YT(GR>5&%VFjgwJA2o&}qlU)JUAjaFjUg8F5KbChCPpJ5(EJ%zW_4)>ynSL`I~#I)k0NpZ;a(w3g6UGSmHG?3$Uj)K?3<W8w3T+w`RNq%Y56K<E%7zzRmE!~=b~nV9lbbMYID7M`idU>MjG+f&wD$0)0EX@g}s&W~YdJv0U4PyIfRTM#};#p5L2GdY1LL@#H1FM00H##g;Af>=h-LBfDqIx?`CGENacTq$Hulns%QA9ANz-;zw$UHDP4ipbamIa9j1{SsQnH&FWM9Hrmk>4|2m*^8ky5}py`05DN)<O|gp2tavfTDJs8FVq7zl+GCBXVdw<1|$8d-ec18oDf|aERi?O!$jTlvqr%`Jv-d;@^{dMG5oC`=tJI`>XZ1IdW;((T)c5-tSoBU5WH-h&ru{fRx^-zAuzo6uN4+u-Y@okS&?|oz|#;5fFy4`?HX1YPZBsVPEU)phzSN8B+peL?|$V?>m)+zn(0Z#LN=wEYu&ZzOkTmKijEUQnH`jb_#vy}t}@hj+Xi=>S#wOb3KWmB-l84Z{sU020>6tuTeUxET!7-fDPee-X#Np8oAFj}WQJld!Vtq@B=K8Wl@mDBys8(TZM&R~fMnh_s_o$O%vKT%$yrson#Y%fj~VcnNFq-pX<4aXx+Z`G31&hXdap(KM(sY<gh>xKImr<6OHTx7d!95Y{Ab0M!B8soH99L2C);D#ukSKo#MkJOG1=uBrM-p*Ms`on*(o7?ID2K@OAbx-GY%X|FoJ%@IqcwxDOJ~7x`TRd`~_ndU#sSrufc~51tDzQ%Y0N3U_9c)p!FjJu<Xe3NGV2T2P7bUnM>Y?XR(1peGk>8kv=Z1ak4qcLGWo2<Z}*6i+ngDuloLB-b)Mu3Dn~aYzo8@>n3IU*AE2{DbRv=9m3w@0$L`y#p<?&?ZJw9STa44<OAAqN&C|a(hk5KM!q3~;0UvctZaHzX37ZyC>}05adZhfs+>_NaxkP~y@1;iZuyw_D3_914d)O1chnCg&i!7m@c>WMJVA7d-oG-4zitQsDSj#iU5uUP_yO@9p!b69S_Av7h9r2%&B@s22oM_JtKgRW>INPlNlBEENi>cCCTw)-i)1XX_%EiCBrahneu0@bi|8F$th&JW5@bXOWm(#Wl{pP1)*>I?O@h`WO6Wr3z5l1kr_40jf~4z98n1-RWb?3i03s2Et^KYl{nqP;sFH%UX%SffW*bT@?#7w*LtQRLrbOiKJBsjGdgSX#68w}DW(N`#V|ao<KNdKlqWKukaTYFh@p?=kEH&GZ&B@?*Dhm6f)G}^9iBvGXv|?F2t5K{a*!KzxMsj_><M|po3$!Ur?$G6fd_}6>4_=B<54x0ziHHGFCIJE%i)%i(bu4S<NfV~l97RLKGNXN*V@QpB_<9y$)TQ55`DkdOq6C(*zXa1w-p=ebwU6j+qo8L&(nyW^Bot=zOK%FxYLjLY#N<GcMjUwkB)a`nTmQ&y8HJL(n-C=^p^~smjD{haI6XI_)gm_Gl(kBMa6apXV-b{Vp%BxSmE=4|p)1eNgzQ^fJ0m(v-jLg1%1=HJG2?#n50J~QCQA-HJllsfw1GB%bfBUy1`u*#j214ECmEx9@yRmt)L8>npb95Uo?<jt9jMc`H6Imwui_;FRkTXU3lryisW8JD@+)(BHK7csv^rr}iAv$O&CK!aER52udw(xFpB9bw{6-tCE*nI7oh*E4dm<{HW+th=8l0i!7;UmH0+|@#kw8)(dLh~cdFW|Wgw=Wl@_MRrbHPZiZ+A!9@an<7t0zbLRB73H2i1v8Ak&*#k7w6q^%TMpBzkIrh#vUAaue%9gR#;R{Cla7T=BIH)*pt0?Y<r>vi!bz$In2+gqn&wKhHCuMvdXDW`@q}B;JsQ9MKkh6r%2|<#F@Vg+>@gCb$1O>}*(;?{~k`J}RJDGL(@kNrNlbAGZ9u9Z(FlcF)ka4J8o1vGY?v%0O7=Qvr9D%Lh*2PL*@fvFEpA(RN(bBy>P=pkF_k;-%Rt!n+|8B{FW~k|F?$Z3!-DRw8f)LHILXF(W3_zbxQ8*PbYF-M&LmFix8v0>eT6@*&`kDKBm8aL-d}Gj#w}u}+#`$!6IZJW#yufrg$1wdrR!21gcVHZ!SI7y^n644*LuMIQ*Nz(;%~1dAw22u%EfKH}<$K~7UvA}}Ne+~tW!j*}%jrO#sc$@lY4;@RqOQK3*gc=1}L-GOEI8IEg%le?}Sv@Uu?Va|@pY3g?C<^qBscNrJJ;FcFnR#o|wE>mzBoln{ly7O5<QP5?788d`foYL?bY6J<~id$RsnpMqbxH3EUrS^kSU=ugiMpVZAw|7VuzkGxQ=5z=R>qL|r@Zm$|nXAJlLP2YesE{yEKC+jkX^)H@8X2Pglph@MNaxcYJ=xbHBuao`M_DEa-ZKX)VEUrMGnX!{p%MlBK&RwRa|N25)B3OY{Z`IZ4(St>S=moIqg$4;|C@Ny13X!o=)(bX=}HM;naT~7?TGXLLuIeSg?Vz_a(9UJZaQ+7R$O`&1jCmzA5tR4DTJp4F9}2oyddHn=Gvm>15jE8>Vh_`^zd4WDB6JO3l1f~yc2Vn)fT9{%z9zl=%t7>o>C#(Is|;4k-`^GWK}%4QU&&F3}pk*0&7Ex$jW`}z5YUG)3a&}{^qcAB8hL@HsFV+Oez7h&uOKffV{Wa?wn13_TmEN+Jw9)YbJT97dkiJWpGVj%q0}<fH_!Vcp_WxsSD3zGbAI7T^AB#_g}QRebIyhNS{6xc;5#l$(`kfDCQOosFd-KG8zGvN1zFN$jOf*)IDjquS6JbHL*s*{T;Wm{mgsWK!&A{i%%<%*q`~T=?*KT5^a6{urMLq@SNf*F`#nT;TO74l<9G&u~S8Mq?0#}-OB_73qDUf^|`$?MwPP3>ZfM+%CbB`Wh{YKz1*2_C3@mKw|8STa~+CX^(!im;dz7>&vwF?H-tGsTzQ^Cz)qr^Mqt5p!ADYad1)l{s(*hhRjPEs2U|yw4-3K?jzg!&N^PInd1$+InAi{)#Qln9q*;1I8UmZs1<QusEHEMKUa;kaLx%x~hJpmpYtR|CSEEC96NR!EUT}wfV!}1e+v~*;4gcbqTHSqd%ueZcq$z<?JWkq+S)@czch0Dx)TU5_%RjCje?j%*FKaV6X__*C8Z2QF;WD=Yt?P&f>A`AJ5U~}OdHO(Ju`muNHGCQcFrz{x6p4RUOh7mOvvIzXdkO4-uq)u*!m&t3gAwtakAYaLe&yi(i%I$kz-e+ZZ-P+No#eDByHtgffkGlkWuy^f=A({)JU`iVe@{Vpv_*Yh5t9yRL*PkD{#k0aykeNX<uW}E{ex=vxoIviX)y39?M1rpL~G5|a!}CO3!DKQLX-eT9D-{F+l}n+R}R)`GmmpJx9Excn5hc`RLrkk>fcm(G3>^#R-of+A}Xn%zm}jLQC9?Z4HZWV9d$Tpy;DQE_2GE@iCeHIDxQHLNm}WB;IX3v8%LD+xHsrnYggp=K88(F7=na<YI9p11<%GDyl?44>S6_GsHiL2T<uY5SWP->kkA!v;O}<Aog|$0)9NRZeaHSmJh7-@g8MsgN6NHDhU4AlW-CbmZ1!1c3ez@x4;Q6&?d~R|^m>ml)cg-JwiPb{Y8pu`8(91ddRNK+in1Jwk%}&BTkk)JS{KaW%|DAHt}^{d@}wW1B<`u5D`4Vfx9Tq=z-97M$ZMJqyw2qm0)INVY+gxk8ztyw%6NJjCXK`di!e=?lj1}}KCZAp<@lAf)QjR)Mf`%+pZ*yv=|Hm7CZ??l`LMrQilZ~%S5|(B-mfLRCDhTzxKz3n#jl3O?ViWjE8K77*cBQ5kFB(5OD;$|nC#{jp`KuG%~q>cTCrs4?Cw8eW>(p&ir}gA7#6=w6uBZ`scq^Es7(Cl4~$9yOmUk57e*iWAu2Vys4Hl#Ez<ug3$=I_9A1CPtL8dgEKx^6waIhQa1=7?Go4uX*o-rgx4M6ns${Y4yND-_QqMXfDbp+k;p)IT)f|MYktw6s36VIF2Ia>S)*`Feh7vloUITBOh?FV;-MUEGsMb`<Av?7W|GH$rb^(n$o+sAq1fr{gc`lk{j0sB<kZ<fMvaJ+-EfDpcO4ON0La|e+pJq?xlg=%_)-*m2Fj9KOM_76kO!nyh;mQ8{;oYg9CA_EIDz5Yb*j=xrCSxi^r&tQ|WKaO~;tNJmE)`*Z&6+NSQ`eYk8_F0ZUfN{^8az7MuW-X%rqKi}7c@K*MQn|D(L=vB%i$?`fMQq^Dd~g;ki%q#41NtzZjsV%VFU4V3XTkfvtp7Q44qk1c<;Ed_(I33v;u>ybecH|MU6-4F+tTI!!*f8z@t(%sqPw|T9=5tNjW}g1b2mL^MP=|oFRNYi1e80sZu>WF4~EkT6@njBh#2L6bb=}6?;rJ3({>F-%q)MTR8jzG76xw_=#4@ae4+}9trI$BM+v8@BOwmvY1-UB)z!%|3TU^gEt|<Zl7sjHUMDRtf_djWhi^HG3^OyWWP3~`~}Pytm_8vP){(`rQoH?o~FY)Qw~8#iSCg2yk!GXa}sY3#CJqjd<nc|{?Y=Z*k9L;TlK(A5t?<E=D66UCs3LYsq+ve<CG}B9%y3W91fY-M3S#S?Dn5l&%_b{D@bnwRz|HRu{%u+5#WAy&C7hweuJ|K?C<y>UzzYf%Ab_;Hs$@_rbUgjUxA*)pn>3&t@azET<^KmieVuA1cWUyJCtSl)`H9sP7*Vq2wf0?t1&u+Ya0WbfZ1D>fdKRQwr00Lo~SeA;a6r0qkaI?6|wk$z`|q!na!xb^e)0^w*Tvc5ngUX1-5Lg#t4v=*4d=J)hJ(p7tMD9M)@^~1U+(P-mga=<tfn(CbEJRP4BF<#O8}6BJ=E;!_@`ow6B@^_#HP3j$kRS3w9O3<N_@G<Ya+_If#`mErIR?^g*Drr5(MbIpEnGD}&C%>eI(R+JhZ_#5Lvf0wh`H91UI0{&P9)ZhlP(8=@x!#OTcnA`(5eVa!r8L-U{IOZ9wQN^mF^v=B|>j#n72W$E>nWUcmzem|129VOKRSOE0BoIk-n4)yqmq9NF|&}f&$%Fy$-DHP5j3AAs)U|C7*2j}29I7~EoMuCfK2{QkN+c1U;HcM8H7ba~UCH^CqfE5lv=q&h}2G$W4?6^-(c@q6@^tqH|&@r=J91Qzw_BWk3bjVdV^$!4tFA?5>#7uQ2lN4GiACcK(g243Pd#njRUpY4iE<;Amx)_hFN&cUPLXLWmyC&j4C(XKukx}*;5^fUlvGiP5!QBgsF%~x_90$+4S?)sGK%*G~45b8Gz(q_%FiGQdz`#H|C*v>xQy?2XVl03Yz(4Sb4jeJH_6LHmcesc4X(^pLUEHCJM8txbE-#ZzDWw$o<xYFcvM?nG0~Jt869u{idjzinMD;;PMHr98BlS@BDWn^UiWqYaAgch%okT`$mH$_rMxC7bx}2qN?JA!~=F8yGjCZkFGj;slSaVsEDeJxm^1KWn%w<wQyk%zF?ayY+2;X}RkcPBjAw|738bClCI98wD@F*MZP_Kt6)`pZ=6-3TqL-L}hY)BiC;#3W7NQ@y5v`}qJU6%u-(k<vhJ1J002_gH&HYkZLvQ?lM+C-a-4yvyQic+#PE+{l0aL?=aoL>RP6Ov&`HZm$uY`P_!gup`6rcwmQ3~;=ZY(yYra&R^x$l-7}Y%PGJ$%BT1#65>jg$;b50@ah*D3u`?LOdWQEDsNf1rH1omDxxvC=^4Ls`D^{&cu5Vsl?nC)cZtIq#9#SBSTr$?0?K<hLxU3vQf`LW$-E0=y6bujD+);($%~$6b7ozE(FJ;v4Kwq>ZMD$tz;fj6tM{vPuoh$M(0U7k&xzJnvIdwm8djVJ`4i}R5pi)A@d}NkaQSoqC-c{#Qp{$2*~g<WWWchXEI?7@<sV1#ZiMI&*z|?%FGjiAmcqq$V?d>mw7S+P!p5{5l<2!0}%tV_6URu1<047P>2bzypAMAktiD(C3;Ssp;8JZXWsOs=wBj(n~RGFHXhhecok4`;E6DcqdE|FAa(6;0=iTX?CSxhD%2i|B$kL#1W9j$ViPGOMVJz5B#rPqeW@PkkwA&bS`nPrfs@6NDCkive^Ho2=1C?n^DMYg5*ZQ<Vv*OOBv{7cJdQ*vip*TE^Q4eOoJ1lam=R%2((xn`iK-(c9W*i+7#S5TDH9Z!c`SoDF%fyd038MsIl(e7Cy?RG46;l}CItm%X5eEHEaIhvH3*TgmtkEz9EedYPK5J>L?#%56HCQJ0iMj;s0hK3hv8YgX8@T<hPN`U-Rbf>zn4ayNn#(%y!C8wG}8cDCG|3_%zF|M5VSV8C9!nn%vcstSI$;-kSo8fwJW4G3mX@3S<6>vt<Uva>p)+QjAQ^9D$3ZjuT3OF#?!!DL?TSWBFcF;<nNI0^~RVJHGkLNEiUWd*59`@N`)lzWK~B*3>xd--ST}<-R)(z2^2)sWYUpjWMsHRVwo}Ke0_os`;E!nNh_*uP1q?nex9H<ch2HydDb2*OgbM-{@-`vfMPwZMJZG;@W2IrpWFp48BPUKs7yqL;w4xPRK^943K<9<>w*HpgV3Ro6j<nNI4(Y>i;9f}O@#%;WI?AB@?LTN&C=PHN?VqbE3CiU@}*n0a=-61O%}u~xBK_YU*1(Bn^8nnbRtLr6J!+0yo}0FOh`b0M1@RXz^5ZYF@X}9&1NG30UR3~`y4bfkCXv{3K=prkxURNpv3|vD3l3QnHR|gT!3JsQIiKqR7QvjBg-Oz!}BPxjUo|=R+>hn0Y%S|;&r>)Mk3omF>8Bsxw|6eoINaF7e%dJbot*|K#pUt88v%kplkqP$(eKLEM)YQJ`NHQ5s*Y87LgG3V0bGv7V6QAB;NBZB#_OrSQZ(iP)YQZ^gQlmB#DUzk*EanI3prO*it5Bl**9V#@X>m3Bh7x!2p^}IbD&5Tc9s%OQGggGdD{e8eQl@gGL>S-D*#T4hh!C18R#IiH&|pxY<e>LDaV8>!A%&hD{G>d7%$xw=xhrl&KKGtL<865>KQam6Cc4?SMKScaJAssPI%oXd0sbWl%s170cG$FWdG^fAza_*)`{!U$?F6dP~lAc8>j5oBFS2X6h%us_VKwYj3^Gtv3n_87gc<rU>ivI%}B`RFiFP%*k3)&lkavl9b@R1QSbTOkf8UT1xvrYklry+&TuBIC#*&=s>Wsz-%f7h&)$u7QQ6A{r4iMIv^l$Q0Y7tW($fI$CI(pl^0*|Abxqi2^Ka7SO9@R0|uALGCiyb4I)!Z3+4gS&0J65ga&FQYM(K8n6Tago`cfe$k#)Pu}{E@JWl|fi2zVdl;tyDWY01J1ez(pFG(EOqd;gQO3%VVb#PU~!GZL!_o$7AVvj8krY0h5J$RDGkV3_!GqSHHGI!M@%C!^O!1uXSDTX4=JkcjbF;_5vN1?+@f}K|y=`$NNDVmm&25P*_6M_#F^iSro4g=KCFy8m>5KQ2*SF7*V%F=dPO}8?*g1I!RrP_9_vug^oF`0S1^yp=|8f)v?QW@*N1a$6Fh~HsE7FL&Sv~D4nv-NM<x}586s@m&Pr9LZTJ6kRmi@N*8u2`iuNR7-@zW>s=f6}SazTLIes!A*W?YXQf6NXpj@<m-UC#nu$zy+L5mj)P^7)U0%(Bewz947Dk;y^C)<<%`!Ym=o_S}qB4pl41_w9v52;XF~dt88jx?3P<a#qVruGjr;e-j?P{<)xdb_chnH&#!c#c5E0Mc=^+y`Z`u!7wdBBDi_7p#$X(?sa>pAqt@@qwapWOeu2D!auuk}^YG_l%SCgcwr8F!6-J$iDJosrbTdMB^8a?rl#N@3xgQuacUQ6Sf21o9E-O=IA47<{xW)aYf}x|7|0}jG_SLu{=Xy6yu5xkj7vHwr?lheTDjw+I<}K-R^6e(bxt@xQ8;IyypNZGYeVMnVYI7F1*}Ah=b6f1Yad(rKd)L-islWNkY*j_4%T_mS?TfgIy&yGdfN{`3gJjV$Psz(MHe8yU>xzt9dE<6QeNFYn+<#@U{H0Pya)Ww~IwpE0O>Z=zIuuwTqe1o(*9i@fa%xoEC%)u9Vl0dTMn{5!%HYpa1@TO|Q_mBrVvSM>K&H##k@R}?+R&})CgDXS#hwGiBjH&}87v(h3bVw#oTPb_QEjM7{9X;3_9Y>~r|^;RR4Zst)SXFj>`4j*A0+WqN>2x02Iep!(<lPbpk77vHqe)D<b#SiC_p_92q8rzos<}EXjH(5lINfl1cW3tDCxlld>a(0!=XY#BLXK9M08W$_O>9(QUzov<XDFi!uwrPb|77B3`{dqdYUit)u2E?B8p>Q@geoRg~mqo5)n@U#*>(QuBU>FaQ>oGtT3^LJZb!7DncF*Kmrqp08U^600e-90M1ED@;soFlA<V552I!`yot=STvQz<2N=YNQ&gYii8KlXVlju##1IG%3>q2Bi%eJ^J`As6gWO(60!bPg>^-RHco`f-C`*`t4+>3$9RMQ=CpwU`k$D>vocB192Z)FIiU^zu<YZ72Nf7Zk5pRQ=l_26NrP1^F!`{YOpGGw(#!Bhs@NBxIA^lQ~C*v`%j3_DrPx5#uoenE&G$D1Ugg%$=>{@p<l{uX)zg;Wc)Sm}GeTlWq#?@@Cy>i)fd)?$NsxGBwFYC=R`b}=FyX#vyI3BXMxK8B2mKhy=^}N2d$}4NGF?7vT$Vsg4V{vn9kw*YYl;R4jsjs$H;i>HVyOT0k)Yinzzo~`4)i)W$dF?Ed(<0e7P1YJMlpp+&r&hsK9B0MzS-Dr&Uc?%6&4`2wxwVJBvXy~)Vpk&yb6^8yBtc}Z+hOY1namB9+Gg%m^;ZriE-{kOt?O@qFj^^no<&5)VjeCRrJ0ITg42$&Uf;!SVfOB7OLsAJ?X@4aHD8@D73FNZBrq5yIuRk>IuyqTZ(=~lC?+zj>2B`)H7^erwe<64^VNg_2?P)1M-=1iIIp;GHvi;ED&Rz^*`#zF#g2IwhI2*LU>T*f+73+}+vJ}t6}D)Ujj8a3FX`>63K^q6EgL$peKdCXU=4QrlAgAQe~=dHaN4epN{GL`t><?&Zl-JZYk7HgdTW;rQ{kMbFpFCh149{AVqmbtIE{o^&eg`uHEjw5?zfiiUQ2EpF{d7i_Sw3nFt+Kifs|>)oSmk3e(S~(GXLdsSEqD*42VG+=~-Yj=I%v*mv8ruG57jCwL|t@&rNOYcQd&=J9C%NCelmQTl7F2J8-2BtRPVnsL@AxAsD>dS^i`v>~+?PU?cJ(A{-QQp5!2r5{DB#4uvA264>cvlp;jJs>*(;T=^Jx2ZDq}l&(mckeSk?f-y-`T5}^V5GSrBck8z7_8MSdT7VHAmgOeY7pSCns_~o1MXC}lVmTfMshaafM#!spoo=Vuk}F$b<~CI`Y)->R#ZLO{M&-VeX+*hq)6^_BXn-6XP)bl65I+QPa6Ac;jY&54+*Z3i|B9#t9oOgJXeih5>T|FaT|B({_yTq)ICiEG*s3>*_3~|~89CI<Rt<heyi{=`W7bI6uw#`jUJvg&s^j-7^yjvgu4K8nl9$u<0k!ICh<>A9&NPAoePwiE8(L*%j*b2t8oGy?gYp8zUeF7VvIB&w+6$-`FfZUvOiWC$i*T|9X`6d}w`EAVY^yDV5$)>w27yHH5@G^o>;o1o-h)UGNdUnD1Q;HrE*d%@);sCCE)5TjkP2smBF=_RNJbKhL9-nw0z`}?_Mt3kETkttBy|zx$HP99#S=*vOr;A4jwm0I&WEz_-h~SeUIvs1xljj45D^K%pg1nn+dCvcSnx6yHr(^!p@EFea$td^(^1;`DGCoF@KsYm*-X5U*U^EBu{YI?m}atd2m-Qs8xPgy&A>;7%?0!4vDDLHAjCIYr+(`vw}1ZRT-U0}l>ZqzPqxaw-);V@GM3t0wpPY2J$XO7-?7Gx@2S1-{GToBuIBRpH^$A?WvXlY&vc!(|0Zkpj`=&!e^=Ixx~*-Q+uiePTgSLL)>e77u~c^FtYLHO?!RVp`~R+Aw|Vnyzs#H+<LBndtFOMPtU2c0uIj#ZRb6i8t~<?rZtuR#mVZChRa2kUot1U-P3LB<%yo>PX-c}uRDa#0-E4HXblKu`a^6L!nCj^;R-;IDW@>xYl*E2atGIi+ONEo|LxIX=b|0J(2ia>Xa$1Bg*SnSTi4-R?)S`@D8Hxb=9sVW;Ytv&x_l_2wvUSRjovK=Otw=pdJyL~IBnJ=;el&Fa+lZjJ*LE)jqA_L7>2v@3Z0#2Hw63c!VPkKL-=Cd+tMaDsJD}Fp3a7?%z2dAfVyo))_RXRaKR%@Hj6R+w@nY%D9P2tx3{2;mYa7OciBY55=CY!yoT<C&OT}FnvtHY$Zti5)SVi|ix9M`q%W*ed-sN`e%!^ka(s25+%dIQ<Wsc-nV&}8^3D-q^%K5sTceD5dr&<2u%*I+$9H^z|VnCcuqjc!O@#yBwS6ly%)pFy<fU;Zids}ABCcd<8``pqirq12o?Y~mti#NCV+^EjRuC-muy=ZO|IZc~3_LX<{_}m_hY>QP@@k7CFr7FcIvdVV)GPs@G=hDs02DksIh!p6YjkleXTWfc7TaMI1M>P2EGbqo`mehTjaqCLA7`m*%hvB){Eq7IjlJ%ukVO3BlL6k27i6lMnK!R+JpQUQ;ZQAGT3#Yd?KGisxlkzlg0s@(MniDk;kYh>F2E{Nl>QwCXcc#ho-HD0s=iW_R#h<GpX2HHwLOp-KLJ1-qkTf8PZ~%<t5@CYP`$;fo1cpa3^70IMWmVRP<ee6y54x@`b$j1+QsxLS|L}}iUu+t^Cg-FAWK!APi7Vl&%F>V$e}ef)(Z%yrX@dsYL+ytbk<189i3kM_UV`^9ZgKyfnE%1qx5oS{4;Bkgtn!m<nAa&?R+#U@VqAS{T4_@|XA@74VNAD65W(6~+5v<qMG|T6+B<*h=_sd_%e0>^G1FVHnIhx6Xq#32M$K1pKGczvqZHg;ow{~a6`QeHYln+pr4j{9+%_n6*{~no?vAdUQ^#6UwzTHSm?he9Uv(GrH#4Ugav)w*wl-Z>*#55P#n&~%-FB1M<x00QYh_te3uD-_`HjGZAXe&OXd#XEd6ZIiiCoHRniK_#TkHHNEKfTrW~X+%nw2wh1!|jV10~w9XRfq#gO=oLB?@F}Zaz6z-dXzcn4b3HZt4n#xxZ8Q;F_he$yIi;IA(I6oMri;v4?ig73aQ9Qw3vxt;8E$L=QT)?XUZdGxA<^t9;>_Yut>_s_A!Ybm83crFE_@rPuvuS8x3ns6ocrDLJ>SZmIgOj4+^v%Z1AQ#Z}r~sDOBAHfj}H;>Y<qjiPaI?EONm6~gVf*<JhAT9to+r2&Hn3<L`U1{gq?Fqj7r9z4KAurP@5;K2e13oH$=KmjC@2_u2Q0?UKR01Y%yX)s~100IIaNDR<`fn;JJK{7!Cg9s0%36^Prg9i>^EDWYg1f)O(8cZ5IXrO`00W1;*FslKJBmk31!T^F~l3*gR>&30DckN%@S%Z1$Vu-_heYwMKfAGf6w;i;}e9Udn`JVmU&ACA_chy?r%t$3kv)ZVnmPt-T1Ox;CXaJ)?02mw;i3AdXJRA<wEKq&~qKVVW&!faBIUW*0AtVhX$QVEZ00S@>0Du6^63Da+p9S`PNa(}wwwHtVOZ%jus!09O@aXfFwUIS=Yk|jo4rh{X1dE6?zLv(?n8LA4GT+shW$67E?+mO%ny`49euX8Gcq%ubDO@80T0_1SKnfw90{{<v1KjN_mz*Qux{s>;6f$hU0nqo#bw0!{S!H^CksJ#~vB9`|Z}yD=r7gFvTosLB3nlm=Rt!fzOAl|OM;@-y63OF?J^a6-q^QX4^qr%2u>uY@_Ou70$%Ze6mG$D#5E^AGup%!p=`@-`GZyZGps^{5)@{Cau;V)%wfRe6llSP2$v(v2JfnA3B6y*`a5ky3ttU_-VKUQzm^d2F-OCuX6s+jj7FOua5mAdT68n{&Yw{9qO(f~z3ta`gJdB33<=-H;i?4yL*C4IZOe*1pP^=dCc0BcO(h<*~Nqr1UvKaUYQ(zy~X9Baqg#?ajA%B)J=$OAwS!kN&%&5KLVE#TNvGOKplRE=*gnQ9hwI<rb6}W&j>K?cC$Y!E3BeiEGfrN=4dKR)4Lf_Ii!Ti@&^+fFdw5-^4q#&G0v$BfHvkp@@mkV)V^OT*u)tf{FzN;&_nFnJgMao4ENlKm%>zm`n_Mu+jRk0-!rkHVEYpaf`?&Pudm2ZQa2%&{nU$(GDCffkHJc1$yKb=)KscH%z7?l+`IlB@-ZFtrb-L-ubglAo-I^Z^1U}S38Bp7@pTA15@nJsF3j&{r6EzjTpoOVb8@Do(YiUdBWPX=`Tm531uxF3F)E5;#PL(E|f(gvzxv8hBFn7H!Y=NR=wkZdvunX|AX#+2Q%88Q1=5XDV!uuiKud7JL7pzoeDg$lY8^ZpQUX283^Q^9T@?WC05d7~t)VghRatHfJ9DlEONL81?FX=Gs2tF5JG5FZwf<5NkoF!b)hdo~{HI_fNtm*AC}BO}3f3WG$G;8El8cOWS74AUuMr%7m?3ph96(%k)?kQ_1`8x+79ULkiSnGm9xS!Gdxn%v)1O$%9u<=;D7RKF=Y4UF*Il*vou9bnw)K#P?X%08x2OQmkw`U{S5)#!=T%v{T8qQgB?Y98tsd9Ir}$;<||=tnNXHh_~dGSoEbOO>sNCFEUY2|R)PJhF7ik!`718c)(Ss#W4DPrckw#&1^s?EdgY$e6?NqTD8C=mBMz*UY(iP;$`Abqhy_?gciH{ou32?ujYQ00k0Q?<pig{iW$T7qWs=JY`dx6As`T8JLbBb)ilA5xexWR`?Ivr+o2qTQPa;++F;OZoz>#s)!^$0^@?hxxS5mfaai?ccU`t5$-EZ@n}`}0Plxun>j4B$wS-+H%kuQ*QB;~hk30C**$Gi8<?;RjxBu#fj*9rOG*I&8&O}wZk`Q`qXmSJOK^V{*h;P8zTq`K4Xh8xk2iDKK}PNR0pL^sZ0M{P;tWB?w(JyZ!WCDdpMZV1A0XRyulIXB*yiHz)wJO=aD#`*7MoAsdhh=Ux7@83NE3kYe8Lk53A|NhiZ_tyJS^NjgrD!y36R?lZ<wVC2d({@qq>Rc(Km)~SwULKfZiScdwZ&gi9p<m^=OQ9oX}y(#*PMc>+7D|t8qdg7;FM&b-crUDKG%k!tSR&{4Gh|Gttk=-|)B{hO#Vb8hDDISr0^wi|JqLp+u5I%uoaUY`I_ZgEQWffsY}PbYzm)Dh{9b=@A!-i9fllQiHlX6UzoNnqIHskiMZCRV?oSw+?qf8>lL<XvM!+IBn6$xup0J?=U<|RDqtTFKg*Qba03NzG*=eH!%c7tSqsM!?^9SYNxBLO&<6AGN(f$jrN5u1o7442i$q^{s01G<j9d>Pz}{&oQt&@KHK4UN1j37Ymf>q-GW&E@wOjQX9-%FUs_ZJ=#jgk(0)pxuubkaQZ0dmdv)_;(V7L^Iy6c%`D7laN>GKJjEoX6dQoCxr?mhEY=En8Ym<cBeB{88#A()qGho`bb176U*Aj*q)AybA8BenAQa)Wae7}b*ZFYxfM>%gn8UX~8U7R-I@r&hE$5FJ%mdUU->L8wj1aNd#n~aBmYPd!t6XpRGiG}@D)Xw66NMXfWSfk%d!HjU+9t{7kVD4xW!@iK(`(^&IKyF<hyvfp>b-rPwz)kqzO_GOg$+6oYTfE@AtI#{kacPg~$@?p&sosDaghOpsV>&670BMQRh|Rgh$Arwwt}K{4LpVZd(tNWPyP)&l32D`3o~LXQNqXiZ@YzQnQV<GN?`tHi7r$~yLA%S>keX5L#J`$BAlZ3X;vvu-5?PJ;55<%VS?3zxVki!=^h70aTSdAZTp+};(W+bk%2QBi8vnthlMycqC)^?sm$-k=jsW<WXC|slCFz3?)}q}&A_ep65e{Zb=jVbilWYsPXSIh>tVja-7VXNOrgS487CCabH~*$6N=72KelKqi@U-uN$@j8((HYX#f5ijonMkEGelmli!BNJ8mQ&T@Hbw%K_JR+=<}kVo<9Pjrj0#W>h^2jCU$2e+chODaXm5^j;w%P~4`SLI5@<xfbnz6VM!sdKS5$<@04GZByu(JF1ZE5W@Csk22L$LUkG6i)SB4n^B?DV?g0|yJ6s@581n-XVsj$%*=Jo{@kFwKt#2*bl2~MaqqHID1v3Hu6(lAP8@eSQ53=f_R_K40H;!$H1(|mo=v}%<+4V*T<Gpb}E#|Zuk;Y4lRN)l1@;+cKt^{>8N2VN9G(A~}T%wVBlomiZ(r{>bFw(_f47D+rJy$lc6b4WehB$M;$`()1B-1C`1vFbM<DL*B#lB;2<jkB05RckiR@c!sx=GS=eW%vU+|6Pb^u<Hc&Qi4m(W~z=K)RzTchCE8V97X1&=M!K|m6?JtpkR_-7s*|I7Bj~Ob^?PigM$lFE+vF89JnFhP*QU+xh$?E+17+9_dR*EmeV@kAgYEo6DUJ;Oe*F`J0$e&3By3h-`#rU9;yPFWh95$A*OnAFWcX2+i6hpQs$x>Mj6eJrp!V?-IywD)oz#V<!0<0o%1PuPut$$`16qZ^P?hp+V;u~S&kIyJtIHc&U<^wR+-`@V=>zl4INW!XO{I4Mb#na8_go9vld7HsEYbS79hD5<rOA^dTUlR04Y^_R<&g1kDqOh6D=Is6yf;P<o6Jra)YeHSy0XTI~Mr}Uj~moN`$v$4W}=FqCc7RYq!v#twfdryUzy$1`RJ3u(|@vyl&NRfx?I)7OfuPh(`eyUKR$oNQ@5jMq#8H0d(({-sZldX1Q1`ZgJ^A0RO(fBi&r6bR?<#5pW-%0J<a_DWv_n?i3EIR^=&q6uoeDZGL`q-gN<%N?>L^hE;V_)|}1=RgbtF53hD?aLM!xW-;R0(fM}<I*KMQ;rIQ;;lg<AJHu|K@6_2L*%NPx6AvpG!t=w`L>fiBv8sxS%0mdt2d<|uI7R?JQ#Z1RLn<}Z3P2>W=;iDdg$eWA*i2|rpallzt|X#2@(H8R;jV=Ky8auw@s6OVx+QaK5$lKu$Bl9cueLaze(D{Jb(T(A`VaoK1!qNXJ*YjG*5aa4m*DPubninNG<<K@O0&h?EH)&t-`eZbQ@46Fgg8R+6q8DZO`9a9!s#T$po!IbkA4k)kT+3~<I(~)t>ZdK-P2EgqKobc@_&SeVJm4ziS#j7+a4bUX?j9^HyV~B7o-3lV{pSc7NBAH#!0<e={puauf9)(fsaUy8dXvN+HX*zbCcByC8@JJjU5ml0?n8l%oOP-1ppq_ad<*eujgoa3j_k1b~lHL*j6<2^RQuTDirz7KO<idv~Y6~$RB%=Ca5@xn749rXzea)!=!cRxur6_(s@-$(5_Jx79fzA=l&6+-N9P3_X|xZPQdgSEO1T4Af3D|^T`#>Sb<_tK*CbVM?-lwP}r#Q&^xarbo;tK5D35!@HNgV@%#H*s!}3d-K<`013+ziU5>*TL;36KA>gYie7}1uc*LtYxFaK(kIKa3^7oP8CcJ!Tqz9V3vruieYej17|M(ko7b6FRD~Vir3IJGAP-H1~2Pe@fX;LJu$O?zg?Uf%D3nBW%b@~>*OkvONVk=SSTSGz$;ei(ryckY9-daOp-*oF9)dwaec+?)6yFFHu&ka1>-$}^%qX!0nCz<}gH4-!JX>%?AngZ0oO}~|fMd(XAc#l-$(Lpa|8fW4bq$ylcsFc?GF8dx@h7piVz<&PqK&#FTgt6E1UqyPdD5o$yKbPeM>HDH9XR|q~yGEwReH2-#V*(bZAwX2e8mNxqNE>Y>sQ&bay~ETD#xDsD5LP6sTN)QejWtOD755R9J`bapDWpC|;=$Bi_bVNu&A674@MGW))*mm8j`3hESKJm)SkZIfc{HIkt9byFW?SQ?Lj;t=P}==+L(!2JDKQ``ebd53=@Rog@E;=ZWir)V1N?92A6vSnXW{q!=sHS#^^guYPQPqKtDu_5?j(d;r(~oU@B?9^w^$;=?QaImX^RDH{2Tet;9quNF107i_el)EDPgdA-0w$M;k>`NAUBjR$=;yvcOhYk4`McO3_;~-gR8;x9Ovey(XvU|!Un9qun4i)3fRBS)Y!<&G`Y=T-dZ<;JqF@6W{Ig9!g<T&BO>F6$;BMqbI<X|%sBeOIAc3TQN+u6oPiG)rxWO^bTpzwX^b$f2$p6O*jQ)qk12h3P~tb(4PkFJ)s_H)=CV(Hw+R{bgPHfWYN;0vg&=>aROC_}#dY}-+BUXa2!DIW;T(6fM27#%ZSoka`5Lluqy?fsoqy#(Hj0V~2f3fwg7G6`6lLC(>x^3@_;_?!`MJ0nu@q0uTj>7Gf5<Tr7a$?=n3FcE#EWTF|H#pLPh8S%|3q!t7R3P|I@q~0)?wle<y>dhIk>0lb5k|XlZ5&_8+F5^Z=H2U_=5q6o86=K6x}m%Dd3X?1OThh7lw#BU6RE)zWgh(Ha|1an=@(qjo&~-?;Vok2m|f$9;EN&e!S?h_B8IXK63$b_%2nN3dk*_pG(|8nU1J2_(p^;zN+Jddnw)H^`K<GNFI@7-6R92_5cB={u@0E@MvyUvWH<-;;Fbegd4K(yLo&rO!Z8LTb^eXH|S(kkOh&l7{-iu1WMkbu@**?l&xM$ItXcKR-`KLp%WRf0;O~Z$F(TzI7Z4gU*rUDVtQB16Mo-(krLxgE;Wo<uimb68;VpiAtwn%f@%n%5K?uLXQ`7pgT=#^KG(wzH8`}g+RacpTVw1N`D9mzYIw-fB83N6^5%d`z<_aklCl;QW`wDeY!{5~rYSh=vV#R_Uo1obRrNc0RSC)3FK>k+!b`5GqiaRvKmyajf@x@bL)5Glf-M9E6|-mmkx!`Eaw~2rt{m6{XJK)p*_O#ny>t&1Hlt2Y&yggzQuDK^#RmY1ax}1Ca)A#6sO#b8tJ<P81fo`AEY3E2kE!G2r9BA=DDIm58o42_!HfVKDUvzGEHD;V)MGiu(E%qxE>2j)#uHQ{*XUAnokrL6mL$QYq7K0c0JiwOT1?H)L23hQoFXUuJ<E3;98lD#T^q}I5^12ZoMwcQX^>0}Y%KexVlSv{uz(d1Dt8(O%x_$ZiHVb<p=SKqXnAt>N(^?kd?&u6a6KL*)8bnqyEk6+?7=NL1q%>t)nmyTXr*8L_7%Fi!BkTt1c-L-%|=IC!xQWWtKG~Q^T0H$m~+t-0N5FXN5yZWNmV&&?ibY{U1irA0=(jAViYDBZ%k^IrfN`*>Tv)Ya;i9%-wK3^h8jA$lmp9<X&XTlK%+l*b~}Kn=@w&fZn}AG?;X;6#$Ezr1JN6K2vCYgDwCV-j+l0J8jLcF@BXHU_=Y(DpRw#tXuBOsn<TGbiMUH65_A`y;vFpIP#AS`llHjuy(Y<?9VqrXq<IlI&U3?Te8QzH$!)0~5nXP94f=remeAo((Iw^Otoe12&Hio8+7-Ds24XkAC-d|$QI<9Axg5oj>f>?43d~+KbRzH)Q&cRq;^LMC1jXb8X=PbdgFdW}x!^6J!g*ML2Vj1t*8psJUU2V(0V`I`*Zj~s--XOG%{9lbl7j3tVuYXT-s<5{#RJ?;B;{-aKcW+zO&v(iUft#e_2k7isOLyI6t3$f))`<E7zW1Un49=q)<JL`5<)`MegeOBS03*A(fdLm2wwkEjln7KX^;f+Scg0zGrDDtXoCRx?slDveQXC8^_nM|4AAQ1%ko(6f72u2zIcYBrqfzF{S)*rK?2zo{~_#xWO6=9+~Je72FPJnZ6k>R=zEwNWCH@u*)l#g3?9Ljq`VDjtq&wj5ms1=IDXQJ0KZQT(1WUuf<VUkCQRDK0_TZHLRd|G(Oc3aXoEyb%?s|!OyaK|E_pr-NL~9`+7+jGIQa5(uYX-T+ph;<?Et_m+G4Qy5~Cv;dh9`MEaP84J-<Y|EL_sI;_kob@1uko55a+V)LkX<XE+jF`&+iu06pINN`^Q6k~d3x^z><}K~I%NiAyfFHX-c2w{zb#-_6Lag;6v2GP0?ABDQ>W&!fpwcu5N?iFSq&*Dru<-_J<PV@RIV`isaAXu*=L4ee00dEy+j7v!u6w~bc4H?Y<NdbaJgiAU?+0oL#%fJ-pvmG`gXK%HXrzEy18wmn$04-G$#)@|Ng*dBehpj=)9hV@!Sltqjvh5DQ&qs?dfm>MfG!e<JE&<^gP4oe%2fb^qi_<?Pbk8W)z^wCtHVK{rI{NOdQ9l1=<^JI-YsC6J~Y+e+KJh#h}<tB-*;sU4_%ceqMeW;BZa1Ij06+dAgcdF6n@k=zODlD=_I__>hZOXL*ow{@XCduEH*YD}qa4ea{PyG$Mnj&^P7xY#tnLrB>lg>G!6fydlNgm`3;^1yNy2HqzhtY#2KUl<cyQ3($;gV4}VGTM+%qeqZGb9j$r8OZ&$g`PvXj$5cYwA;l%Lyj(0}N)VfKSlhRf<RRJE(pYvd<#AJb>rR=~1A`;PRw5(1Cf=s9=&%NyMT`!Ak44q%X|{izBd2xbm08gdCm{CXnUCZc!6SK*35b|JOlhlYmA1cNVInp?R>nA@8lR0pbba4a7YfqYiW|Jl~ZstCMWNsn2=IGkIX+YY*XV2um3PPC-%wY+}N&Vd5%C@F$yN7POl6J$4cb8_JwfUiA~MM+-5hv&85j-Z<D1kL*uKR@xA;VOk`%r4n=^wD&Y*+wTYb+u8_^760bO@H)s>!8O%cv3}oW)5933MAGD2vYYJ|VH(y1B`yz{O-<Ofkl$(=qGDsqLk>K+5%{v-hWXI~1db$UHsZ!y>|XedK*9KP!8eyIJ#pf#zFVTQEs6Kd;&fUiEan%7`k<%QUtnXWTI+wftym&*V@WFw&DUF4{`uC)G~WSM82Z%z3mo%aaG>F0WW*p-G_M<zW|2Kl%q!y?kubSI&YB)iYa+HdS2^g8vW0#DlqNzq@@;E?{0?|VeZi>v&7IiF;f)9{-Hw$1S$VVS1C~qxX<JyM@t6&?32B*|>W-_>Xgpwoj(EW|0>{0oZfMGOPs{QMC}D_4MK~<f{OjEa*{qXODNz_6a4gDtpYl};`CTx=Bd7O(-Oe98r@O&k?<GihGbClZ;qIEFEW$Bx?nxm!aj7#mBJNy3MySIlPIuD93G`Mm{OFaV0wt!zN%AD+W&_IBX2YMw8{XoJZ>RSs3Ye3I>EmGueajVPXw%hI$O9KzLaobws-jr^<r8>O)dQ^x>+avLC<g-1!1{>x8P`-EH3^u{e}CpsB!k_2=t?SGar30k@Qv*m_|}Ahzw>(uJz9(PB0_Ca3bR+Z$Z<Cj)0!asHTH>1coq_pm9&V?lEn#ZRf#Kns}Sal_eBQO{TR4*B&M}V$UQFu_qVJz=LRR)3MwE@;;q&9#<13E`Gi}l3aCW10uZbIBmz=GE-x){7^IJ@9Nmx-dr057<Al-eSQ;bq3={eQg7Xi+jz7TZ#EW>%^z{QkQsJ>K6Em5Ma6tKbU}{YFT7dILr+LCOaOHQC#86eK^`O*t7pcb0|0nE)q=c`af%F5Kg6Yhw#LHa{4&WAD2?}U@O#|)b^*o7jTW*0N7?((i{E5{8K)8xuO>odUfgh#VA#mv=6jwI0+8bm0MbJ>z0dy-bRsGF_hn|x0E&C#zD!>bBkn$~9hWTJ+lDgnCa_Gekx1AS)c~3=^$vvaW2J=XE1bhJ5eOFA+$(jcFJZubAVuz)1gX}_*g-dV&@;o?1`m|=soV+P+8YQ88>fu_dZu+9_V>bw=6w&3rFhMsnY#9PLumz+S*=*PHsCniLOD}(H%4)S0ti8GEI0ndbBOoLSiZ^&XCq$3jkW`MofSr{@<P#II&C0!*&aARe-E<|pa|HhtqA9weEnfnA?v@KH%6@hWIY(4C*2&d|m0d>;5xrhMK`;`+ci*{zA_`29fEkq2dxz2tAR1g<rR>ZJK#>c9c@lgIjkY9Qe6-PI#Ca}JE1B&)X|K6t-R8m%Hv_dtfS3W=Sc(K^#H%XPY%I0Nm$OnxE*g!km!Y?Qc>m~wt!=ZU&J>oJYwOmx+1ePzC3(J<h;d>l;{cN*$^-bI>eM}hfv-t~lNYed6#=+VZr)otrD-e_=6iyY7D>8j%QO^mo-5{BdxSCHn$q-<T}M&jjFpZ)L$y9)dPV^4yX#aBE}-z~#AEdAin6+l__7+RWStS2t_g`JnAF59e^=GZ=lXqY?*08s8ehOpClHnWLrbI_^kOf->BGeW23@Jm)^&MR$aVe)=D7+Sp!8HR1x_KY#O(t#Ein;;qplR;m;n!XJ@ECU9t_r0IDnyN%R2>v5<1)k&QQo_$Sd~pYd2?wkvT|(ZSLcQPF44&x!3CgRY58PTxxFx&l(l;_d=Z!Vx5F#WJ~s%6187Zto}r`o;w8>A)97ZC&c6)zKOS~<s`J1%9AdwZ4&p0fWH2h-vE@2w6#RaTFzC%RR#Uyr!-0etLWK_A3q4M0cZ7<<%gcbbPB{91Kt7u`?*o;`{0QTaGuNso$$PUwAXoVJfkEBF@;cND~U(T>HI8QLPWD9cA%jdC2_(nt$vKUUW_7fXT5>ivm_hxahn26tA;gdP(C?u1v03*5csjj?|+Qfj=R?-CRBf}!~+)bu5>h>q20>!p<0t{E!f*5>NkwJ;0o@hww%*7up|M04}yFp9UaE8SvxFH3G9QzLixzVP=S_!gMh{J`#Uxgv-js&#I1X481%9+neimJjw4Qj(lQ|ue5_fl30#~Am~uSNb<qo~AqlEbDhrywDbBdhch$$C7D!HL`~$Y(s-+G59m1Qq<%Wz+#8v(zAEpj=@^f=JM`ErkX=E=;T(yzIud1o$Y1r>ubEp@qzxj`60Ba_Pm#OhKB+d4H@W8fR@fD7yEvz{3-7zR24Hl_%o67!1wPPl+FgIqPevufa6muo4@$KZjO13W_6*NhKH_yFL9rNBNNvGjL=A{M&>U8Ie!4;w}G+OCfR5+a2G(j3$sazP^&H5{l6QtuhJlE6wyPI=*yP6KG0YEd&=>}g?44GPjk~Sof)Y~d-C~c(!o!RL54aqzYj+i$*9G*l<dA^22cTLiVKhCQsnFX4ECMH#TMS(>P3E&P3kE{FJA@SFXBIugb_&HygqaC8wNGkN0J*dCQi;l2_xof^dTxq@9`KRW`LjlycaGV+?1fQmg?v_36^kG-+_L-)#8)dXmz?g8lzlqTj;xXBeA_?(gE8Q_)YDl9L${-{o4#~h=E4j|12+9}`tEW*eb#WcK<h@4)88#;v>VIak9Fny<B@S23dxEECz$*>tkW8QSlln0Ed`6V?k&48-9zlq>6d>XS(9XdrPo1Z_@RAZ`fOA54G_~MnT-kz$GgxEdN=_nq9-?19fXhy`R>AUSd7_}8G$sP^#PX!)iwm)XM4Sum$1vS?Wm>{ty#}iUv<n;y$AAC3UlUSV_H*($=E5}<!2S^269)AX$ON}@i~sPRP_Fg478XVYB3<OS{#;1->u$gJ?NAACBKmz@jl?>SPOE-DtMephgBp&CkT`1izInOYHP5lccZxu(mxx2@4@Z?jD6Mzd&6bcSkTA%S2<z|W4By{ij?d5g?BKaTFwEy|;#KkEGNy1Sr=Hh4rXr|Jm<e0lx=~v=QU>v=aHjhor|s7Z%p60*Q8|JB^9##s@*@4m)1UXSQ3!#DjFtPzF8YDDrlAj#0h=dxYoXzAP16BOBolII6}h0Y4Y0z2<Rr}h;Na$ZV^$jHUNSm#v%i@QktYfgvQP}uCa0kkzb-6_T39g8OgX$98-fmptH*AgSbwl+_A05B<D81waSf^f>weQ(vmxnXW#eaYncwdni73ZUfHMwdq(2_NV9EOiqzKqR-z;*o<f}*ubQQoQ8Zn9DGCQZzMKyNEvFzp&kc(+(Y=^dNR}pl)ZzS2uG3qu$sfn#f{%^dLeH*GFR3J(|d-o#nHn?XLg4nf*P@=#@2)%XNMV*?ex^q2C3d!PGwYEhk&9n>TS}Du|X}R##uI{%xk*1nA=jua>Sh2wPbY%js7-AWlpEx*R5EJscn#A)dhn9%2u~wB4YNG)BL9_T2FqXMXZ;WHtS*WYZ=tbB_d0fGxt-4_M3_MvXv~UEoYrZO?tl$fTAoy5n1kU$QN%sa>TFIrnwM4Y1R4CL@o>BF7-%X5u07W9Tg60Jldt_T@dJ}Ck<-OQDJ_sz^z-yQ)zp8dLhby4UhE2ta{Y={N(dp7mN8dxTQY%hwVRMogiO8g1(=LGwF(j4CN@Q`dUsg7jNs+teovu0Bn;{Jo2ltkSb}kZinUAeFZjYj%H{z~~W8xL*A8Y{b32`67w^5mC#MI8448Q<F2n_azvX7FgymPqP(vo*Bn!jB+)+QH=?0!BdtBgQYJ&4x}oLaiTUBFTwMZFM@E8TZO5;?Hs^C0MF9vUvRj&Sry89X_C7M(<Z1O{qr1P)tZeAU;SRC7e}pkB%_IUa>R@PJo{t8J!pK!-jYfDct#p{N^EdPVI_8ys>o=|DW&xO~JlmMdBBrz$WJYxnq$i>(}8!`Rc$Sx_GP&Yd4>A=p?tz-VIOAslMvqnj8=+8sC(g7g2}lI?;dGcoYi91b4QA;BldtKdu(-#iNzR(A$%Ega#JE~QC=7Df3wb2Si3iHi8<9q2t-sqDsxp&>sk_3ft`KIgd4eH6U{Z{~|L7L<Qne%)r!O-s_mq(5?JDo3LXYhFbr3(VT1bYONBVwn_%dwW@bsS07uI*+{jkYovQUjQ<&M{{6`4nrWKi(oiL-v>V@0uGSqw%OGLx5%?^El&^afa(+LvGt4V@RNsd_BSVPMlNF=<$+C{wpR0+WEg8kT3SgQ^K~7<6DAU;_)*X?kgl7R=jle{q$`-Fx&Uw5<#*E6nw^;&CSg2r9`s#wlBJ)lFL?w<Q)H3=IO$sX%COabfc9c*NS9zwhstOtW*&(ZwVbG}l)I&L%P7+DHq6VBEmj-GCbE;`F|hVA|5Z=WbHzmM|4PS=Gx*r>Sf9~;J4MY(WcY(CjhUvjqtM`>NcY>@Fr|=d8iSMofp>^g2X01jDH3;S48sCTEvBRQ*0zYIMKnZiz}dP~M=~|6ySZGwkTI)YLH!o$gjSw_6aW@ZQ5a|DcM*it=)Hdi!ZxxXf-a&D_ueOaQ*k~p&yt)u8j+Mez-YgYsrIr%gKkwIPL@B~V0zNrgpW^iJmdb-v#ho3o$5r}tiy_pnQ?6xL28vIbFA>aYP45}OlUcv*eJsVofNDfufrYWoiTAG7htf$z%?4=1PTosUGdwn&em(_-4kbo57M&Y>YB9Ac@dVqtwg7PhnyPCRVbGQFCn=ChbjbZhcZT5NGR5Gk-dw*=9<hZdp7%R<pMr`WYc*bby7dam#Q$)$HRjJTK+N%KPVn+J?q2;ey~&1h7l)oBxF*|ff$+F!5|_%R;1jxs;tu0n~KVr5`xz-&F56zmi+vJ=lA@S8`w{YsK7UsUrii~VI<uSF?HYP!x6v_3P5EJZHSMbjv%p{$0};>giFPS+ij=6v8^Gja#tRfi*S^i(u*5xpF%*-7nI@Lft2{%W?}LX7Im=bkfG(FD-FV^#Dpf4QqkG)Wxsvhj8+3&f@slfD^#546P$(d09%SQaM3cTDRnI+lboN_g134d;<jW05@n8`S0*M=<FqJ*q`dkcV81jI&C|2?Ow9yI3!hDMY4wYEBFw+;Eu!Pn*`JdRj<7j$R8k|5LpdfrJiQ7ccR)PGhH#zNw1YsOlVY$Reqwc3jGAI`MX_Mg_tB3<+w%aL82t`7SWkSe=zvUpmR13a(RK+&WfBndIk)ba?$)1$0xl8tG5%d!30b53galsw`uE!S$F6u-U07ZKNba5$thfgMb>gn44r@OkSJ;?P67fCVyc|)H%8qLQvQp~~Ck2t6yAxrE0`|lOziMAdOq?=m>0L{auVnZqD=Ng`Ima_SArMNwLZz5P1Th#~AT0#x<g@^jV)A|Vhe<7CuD!@`>pw%DI2HY=PezPR@<{ge&vr%8J?xv1tvM!COjD?s5b3y4e`mHDRtWTBKTMm8FY`->C@(dix5ij%rd>F;J<VM7+-zsG)BHv-k~VMUQRY`i_pEkqgx+Le%(CpViAqYaYhxpIP&sfjl>aUU<~~yZpaByfPVFvMacb@H*5A5H9S?J<vQFBZuKriJxkMQpv<HO)N5@Q{iV-c9%l5eu)y;W=uAt~}+t#=LISoG!J=YioN;h98R=QPM9tss}5T=`kML;nQP7I6I?s#0jfvHPF(pHrA4>|wDV#hoAX@-k2xUK76So|SKfDXnHrm5Ya{n2)VkRp^G3Y(FAUCR6)Ll3xyu}U2=6UL$bu}RAkH45h4g+c>%K~g3MREO-4hK~{ng@D!u@Ty|S0+bAwHe{0uJ=zcn<^WP7J<|xTB4Ij5td;x8Hdp&GlPs#UZA&E<`68*^0$T*M_tc`3$*aclF0=59zqxz74_{87zxv{$`0JEzDTW)}=}4BapY1YPN<C_n(0{vUN`|*-1HO$np^|XrVmC^%ebF~7vZIH^phpmG0O-t311U6!Il%zG{vVXwr|+UfMV#0Qxrw71qn@k&wd;RXu-80KAsVRY*3`%kO0Meu;LSk8APt`-T7%0L|HR4Iczf`lO<Sr{L7O;uSy}iScassb0-N5ehVqk#fR|)i=deQq`)Kyg!rxnv?;S2hGHBV;+%+NM`6K@PGAR~OmhR&>Z1@rbzLzU0aSTHZ(CK4_#@^@Sp@aj$<A|uP8Brw+K(1dtUX{fxNNJOQxn&^)1b{_SXkAQlGwQ7gf|y(myKariuwF45=|L2n$1$di8n1?e1%gzW-s9R2m@{Oe2ub=iVvkC{yTmEtj|F5I1o&Xm|Gh6L{@PI{9DkB*OnAL1QjZB~pxN<u)&eOn!pG(cxnDytxkS$FP^mN4P_#QUnUow@$jT#$4u#+u7D6hun3#bLu{Kw+hpz96qUXK!@ZoRec@5G66GK)@fmWzYkm-t%3E$)E%sj8qt|kqhg!!mi+#B%K_0Ugc-Qy=u1&^Tv$EVU)D%2OS)dC@e2O_6>o#yoTf9zr-ZW@$c)UuS&=B*Y3L$KwO-2|@h%}8w1ykMPFc228n)0Wpoi@ILT-v|eS9%C?`fDGZ0Hqrm%_-=QYSC16-XHOmTXu;;gmJM|{sgpOn@k;Eez8&}qO1#GQE5~8;jFon7AbI-bkOE7+ey3EnH>ed5VzLcEE_?CgNs~ztP$y@MrsY3+oG-5QoMU&}&Kfd$B$CN)aYRhL{I70~K$Qe?W<mrFGht}4jb>-(njE1?%R8bYP%C>r-jl_XuPKqe5KTaw_l4%?mahc4#pu047F);kk`=6BpDLs#Nz*!qenM$mFz1|27)`oPfW>b&DglW|aje1><ce;4JhLzg5fre}A>(U%)}bi{CxClFGDYQ)2nD?YP3Nc{yd(E2=l@wI9xQQhqECAS<)2(dq;;0|JfNgHrUfhN{^?;_iNSC0G9K$r$?uH{h9R~-bb5V6-cT}R8vf^d8qHNG=XP+dLfKK+Tm`9Up6D(a0tE&&(XA>7B@Bp?SRr^}9Qn!Fr<DHbiaIesZWA$4ffIjbw-3umIU8Q7O03a?{&lkXnYk=Mgy~5UuL3rF?Xf1sVa$!?JT^farfa)o7|9iap{qOrne9&(BcRT|T`%SbF=n*0q-FEyNSv4U1akpDB>H#`(7VU^CdggDy}6<8KhlJY7mr?yQ@6A*mS$mRi1=$3T8_FiJ%Ru|k1q?DCDSbx_vs)zgnv3~L8CT`P)+8>S`K6h)yimuI_HK`fw{{H{s=@bIbvWV2M67RkET>mz{2CrQQAfz(90UC^&%HOwGhDK3xV$#0_I&J0;Exq86T$vp+v^)dXQaF!*^`@r%xH9EI+kMaHb|{Ge(ih`+0&W<b5HNqp<oqI0)8gvhbA^cfeyA8<5#f5(~#vLHQTssNkc~0EzThaE|+^N-LyBJrRlu+=EJME1?)(=ZTN3mf2WT3Lc%@n<fr?WuH-k4eS2B;f7PAHR`4Zi1CuxBELZ2ZRpI~$>JXrYV_h<YB6Ih&tU8d0vj*RM6+Ff*AT$V^cr1;jgLvKwqR&%^zB~g0_6oFn7KpbZ6sb!q;|YM%C)m?F%-bdqpI=wUdEbbOsh3^z_gA)?0_Tj*9Un>$)+eJjvDMQB%?BjZrSmy0uM~pf{v%E49_T!m@y~@%>!Gw0!^0>NUsNeMdEVCP-6g21*Kr(PbYV<P!W7gGS1w~QmOY8d8WzFyQ~ygXwaKZ3T)VGVBL`il@GuDRT=j=l2Nb7wpfq65Q=$+CklXhd3Um5)!@2CQr~7#!3xZ~MMd{%c848RAZat}e3NWr30IvUGXR`~k`>!jN=yKnX>3|JC&1TB0FG%(CXiFPYLhJ>%GsE_dH*ZxPa4?@7%46-9c%uEAr#pN`$b)701;S^NNu^fE_>FgsG3kSCw#8%^JXAs^zy1PYd4?7x?=H}RS~#4w<9#hU37>|(x|60hK1NQX#_)Dm@W<*v=Jf%=#?<Dt}LD~bGnz$si%bIz!0nzmkCx@s+_A{EzuLL>MxBft?2z%sD??=upww`9=&cho$BJV)`M<+eMYG><W_9-7e4CU3IlW#hAXN<XJd6$^2erra_|@P`K@2Q3n2Kp%_!zNBPIlV7DRqc^9N+Zk{K8XQJ=`*)!7uJliYdO1J)>vjgQWT02nX-`bNh~d{mtUVL(QT^-^hvUKWDBbZeUg?#yjTKwff+GF24cr9XfER2|F|T>khYq|qC@O8%p=5Ta6UFBPgO1JyMkKp?FFACWZ|KLB3;HgvN^YXvI=q#^NHTolbhGI)QefT4E;bN=H(hj6uQe-{CCkOoZ+{{~$HQ#T&(U)=wlG^cuB{@q|p(<w{npzr@_%u72Huk|Jt@!<PbJbr&l|JOELxNvpv&B7A8oX1n(Hjai-Uz3tNzx*LO3=1{MJUHZH>~$z#_|r#EF}K6)xfT}m_2*sg)WZ_^3RDPRco32UVPXb-^E5;fx`Y=J#X<57af=EluDlf=Py<wr0)*!xxuq;vHGHNmQUx{)cZySrLdpfxT+>f-(d(;Zgd{=%N@3@*Mb!m;@Op*SkU9oLJIjFQmZHauwJkL0M}E@r{-YP!%^jgo3_FJM7Zvm>mywEp&`!R6f+eIAFE<#6-O{>-Gs;kHE{avM;(!^dQ68hVJBpQxy+m|$L#IagMX4?tu*=h^lzO+7xnH!w=(w5H^Ri`@X5@d&b$f|M+9DuhJw3-OBmWia4tl)!)s$P9>|ys9o!lkhG=?8b3wSRLhz1dBT@cVXCoq8;y$6v%1Yr~dzq>>v5@-E~P|GoO@Nr61>OQWWx}&M{2w%7<2WtUzmMXN7;d*1C(BM38OF36Y+2XUn*W{;Y9@VTuTruM<NmW(_=W{rO7VHsy2`o46_ZXso>fJ1m3-i1k2{uImyo@%{B+A#;ZX9EhDT`aVi;pPp<gv`QxC_9K!!fr7YF5`R1s-9i34A)y;6?x+7g?t@&l&hbo1dB@VWy+gq_>}^;8>_zNyb|6fZ4OF6TEG;WokrT*hVKXr){Hny$$~w>n}@56nRK;076Ob+CYLSR1)#S;25S1f|>h^0><mKlbGDKQSkkefc9rH)-!vQ2JtBYB(j~aFOmq;*e$4e3p*J5{alFcS^tDkPvL+r<qw}>w0BR8^1wW#O^<CiYae3I)YDtCy_^APx>jQ{NJ(zms`s8k%h9!t0DM8-66P@XEX6IMd0Y>Ok>Bvb2A)%Wtaqc-ez4@s5SZ`)vW#PZHH%(7v$qJo$HdE3r1<(~iYOpcK!2%@UtDxE^iG&J@;X2dCrNMzI<L-4_>XnV3<1_r>C+pjL=H`mlpi!H!Brz%`2NimYZ9r?vBqd^k}N(*b^31x_9;^7r8uAu5;f@9AxMJ(bZ&>dP*t2oZ1KZlKTn!2hm0<e|A<DZc@po*T0?p9iKItvH~(LofTwyV18~O$Evr^WbN>f<N-=~KwpFBXxI8~St0^=X$;oyJfZgrz8Sf|iyTCYs(!fmfc06Yn*&e_JarrzZq)F@ECaE1aWVVhJ;{dEY3hHB~{0J0;w5@iO_?jK52+K`BWfU;|T12d!d*zG*j=2_^9CW=FsSa1igasQAaDjk$TSJ=Pvb(E0IK>HKW{i(dJ(-bJ39_9$q4oftC3~t*04xOBm#1F>B#Cmk*7J`+C>|&*o9t%IE@74@;pXEB27(JLk}k;}Z(XJ>H1dDBT<-K_*0z;i%e|K+ek5cN8o|es`jtf#16IK7UO2E=Vu;GD_}s>!x;CEOKJ+IBTA{$^(LuU{VY0aEYZ>6NivM0|9-${cyQr5UFQDsmQX7m3Ciu-K&^yaPqehteyQw@pugc?W3UoyKaMDuf&z4*RS1Mqelx8>VNi3{Q;J&S7!)T^SP6?h(Ag}ac)s6utPZM1H<^S?di{k*Rgxwb&w38)SGOJ##HdhDRVv~D9l_+M9`&r@U(6b5-gGD+2;*EjQQbdLL{@_v;AOC3>COnEF$-p=6vJN2DpaC04E`>3v%4$g?v?O*kCh0eIp~!w>%Xjz_vU+LHlofnC>`w{3Y>+2jhFU4*0GE0ZNbKKAJ+K*ejNn?z{aDA8+)Of`L5pinA80vl6%y^Ofq-t*IE_w1;c!hFfWF=v>#PAh_I={)U*2@TH4YT=$L^J$0bW{GU>9{b>31S_EHT3v+Y4>30D|(kg|Bywt+0sW&JxvhUWVC^=-6oyKuu=iF^_`p&MJ5CjzQ`2FjDBjs`>?oF;GtuIan03jIvgmK}P{IP~*b@NqDqP!!TEQIa&o3CQ}2*lMHb|=1hMQ?i3~*8dyaJ5$!(9Ko(4nK{QNz=bJ5AZS&L)pXuUb+2;%<qj`V6GG2V9?-5*gy`Tp*<IBhGN$r>Iurp-qS{@|QorJ*N#bN~SK-(ImKhBX=Ku@#fXh)1}CzQTvnBi|E3V(@MpUv@rzC@l_##Q%v3R(}1+gf4J?sv{@((>^^oI3D3r?Fw;n;1t8PaJDqJkTLUcQ>Bvax<43y1LjTU=3XiV`G(>Rk&-m_dx#>@a8b0ipfN@6|03Shib2d_JgiZZWXq;1b)Ro;OXs3V3d&pH-g)`gh5=r9zJ)5ozRooJn|3gojZ}_FK|4iK$}v*Vg{V1D(V1ab<MI7=hLtDDdIZl)2hHLyu%1|Y)r{vy?TH`Sjy$T1F+y*MLi==L40Je<_pxUZj<)wz-CcS&fAHBB=-WNh&0x7FN{wbwc!_Rjg3aDUT*JsW#O~}2mqGR<*=Nki=icd3b~74ohi=BpU{-#uGT&p+WEHFa3_wVa<qOBVwl#z$+0Y5Cdbm1;Z5bZa=#{!ypS3cR!z^~$Y++~6-=+OmWfAWv&hco){GhsK$ju9x&g7#kCXf9-&UpxO@7r1Ec3*GeI#qAV}k1yNgxIh^xCV5CWJIAX<0a!<OVU&j<_xUlsJ6jbyV!`;6R{#h_5^A%+a|W$}n5ev|dq8p1N@$f<7y2L@wjmw4f8UpdrMDyc`%AH>o5qJ(SUB(z8qM1${M0($=?%MXWwNcEOX;{gJAFN0j3$KJk1<{ShB$`f_5$ulR933o+6hh5t0itz5|;0ytE)aaqXkdI1OGj7<gH4^B)=kL(c@eSRNL5+PN?zJhbgG^jBbkhadEODo(M$wJ7+g3nO^&M^{5m$VX4T&P!jXumq1!IZLHGxY1^ooAnnLJU+;sAfu-ZfqF>^mGi}rMoDBjhnFPD_n4(nWRmIK}q4bvla`&m!wu?G0^qU<l68aQ`J9=Hx1Asgd{i40-iO*Uux0L(AG|IHSa64v{u8!Z2FPBJ48dXYyh1tDLsXny%~s*+|p<-Uh^jG|4wTUr;k=)B}J-ffSnl;x@cn*{ly(Fuy6+*$PMIPRRQ6+I;%P7h{zql#zQOT&B`1of+CA#t+*xd>qlDAkO+s``l49(Ng3!S$B1#ed;|GX+}?OCkK&~!$sPw$`uh&%^YBj+X*fLhn-d=h3gHjxBkmx!_lWsfYA4@J<L&;W)I5dwgws(_8E2!m<qeYfooa*R>2;N1fL;PqTL=uM#>ZK!HiC5{7+oMzD2rXoDsj6AqG|7MLAzwl>a&S21dD_rtGIuh@R6H4*$6>bZDmX_<DkxGC{Uj%q1bA7jAIquf1Cxu2BF|YR^~S3`u||CRio(?(CPP&T=eh3hH?J=k=4R??-j#t{dxEZC)kkypc;%=PYT>_{AGigE9~vXT+^w^C&4ivEsiw(7coRJuXLs+8lLnusMS8+Z-ccHbWap`Z$!Mk1k#YMuH0q~?B<-`2pUb2_Jij_=4#&eo_7;Q-8z^t2<n5f7SHq*mUqxf1Qis*o`23ENnWNbvuHs?wB)ZlK>&l!qlK2|unac`9`kEOcL-YHByp8Tskhpy{*n~a(+&xNNfl6Q=h8nC`)qm91H<g(jXAH3ELK(xSzd}pG}TmW?56%%#k%io-9=G9DXDSz@Fdb7Ko|4+Ilo&92ldO_-4{}}@>tSa@15wZd2xuU1GAvf&Z%jh4Y(>5Kvu+^#-&2U+G$0P7Y`=Jwtj5iUru>1TH41D13U|d6l^-Jy7Lx^#rGG&AdUS-aq?OPr9xMgDXVl<c@sbpnxET54tYq-23tLIj1p6+<843Z7RAlD-Sj<<a8+O9kaIZG$4>HGZ!684AvIPCL2dIduk)l*pREP`Vm=TY6%m<8S*nrxOXyTcU7tY?)2GhT3q*S`mpC18T?-~zY0B}mfL=FgZA1P{={fDY+!&eu&U26R4pX71s~)q=+iZ24hQ->th3wR^>-*p3`~teWnRk*+P7VXDHmRbT@=82QFBDeL-R%n4v5}xB@jAd63dNZ(;5vCfmE5(Z(f+-7LcF3zXs|`~5ac;gsXJzZEGo!w5{J=Kih4-nJd6cp#9P1vYpO|c3%kq`oh!N<NtALK+5nSaOcm~yz=4SRb~3Z1W@M{;(A;b|0g8Zh?wR;5FinZRNpu{JTU|({Jf-gnJFZzxF32;8m@{ngqg<8e6pY0D5YeGef+V+>QloQ`+!3mXo3($zSF*{E2o@45aQYROR{T%igX~rUa7b0HX7H={+aDASn(rvRT?QT=!g-)px@wjD!rOuB-{d{57hH0nx$_(po(ng1DXM^#E(tQMR2iQ-ndJ>?ky5*j1NBih7B@PM6;O6l3UQ9-ZpcOEYYnc!lwEI)G`l)rqk)J9*0-NQhcMPo3#cnDm}l~KqTvpdnR7oyV!FsFeUuQv2u<#ot@MrHK#K1gwmr7D>v7!e5J*iWLdc~pCunXbw6^FLBCjDnzE$D@gI24M$^Mz<%H$mU{aJraODfzCgfXcwtgg3EMkyL4zA9iKUz7A;?1{b_+Yzp6hCNz3Tre<X7IWKBPV+F7@sg?D8erxxmeaioh4l!Dxfd&#ty1q1Mjz{O`U(GnEkkBuU4V!7M1Nq8)<kLbwW)j>;z6c0sts0)y?}1!a7@iV@B-_3Os?YCCWvgsqzx|1|Ly<^{L^@o{Vo`&g$i_CBPLWFbpar6NxT=V$*Mlo<9<Rt1V73yL!srh^i4I~R8XhI?lg#Ze$u)?U8QcOWO=H4ZVOyv#YfmW;<1dRYIFUaN#?_-F<U`F_tCw;sC{n_$Z4Q&-N63_01cTV0JMF9Qqzo%%A|o}k87hK7;{8PQNN3(#A?M)f|?<4FrBGuQnA<2+7T)%NPvIh%_fv}&a=@DcgJfQ8ed8|z)n`&E2=pz-I^3S^jvkMk_+qfL?aV>Shud(b#DP`(>&V`P6kUmU1~1|+dUXZH@qkr>!xsS^1(<>Q%qev@b0Ju3erw>??-<$SY~U*i?=nc2why2-7pC0ltO;W3&eFsnnb1Vz^W-JMaaw3b}iK1yn_3opi^)Qa#A2QeiJ!ACzzvQMD^k@kox~hAa*VHAb@SJAKb4<kVO&`94aaM#M+Y_tkAIxAU#^pA%9qjwvAxNoIYt4L#ttL-n>MIIkpU*YwuLM0>+h$QRMD#+BUetfD1$e>c<HgY$zA!IH)s<#Stuo&n5i~!j8clA0L+>JGx8Cd(Q0JXk}w0%{JHBRmOneR4hC!ZJ-)lN!RaFALG0Vz1wFq5a(gL*dbVZ0oQ7ntU8TA4C`2aDq8XJ?)Zk{VYZSMdKc@IV2;TwBM8>C6YnG{ygL*oK}E9Yx>d3R6eP?UDg$nZv)_`7(3MDF{(VUs^jK5+G+@G6irq%l)vU)hE0SABO?Z-shQty&Y2I2S`BBIIjf?<aN5mwr?3iJ8b}8;-HLJtUFTZ&rH%JfIVvVy(iSIBUnTW!N5)ytZ2MgTK(2^&R_;;Y2fZ!Ajbp;FF<6B>j`I}I=JcHiEUySqGw-{6LiCYFGkZ{?efP+MZ#EpyPaCIbgo=nW->_HniY?GaY(VEPw#87e*8a6{HZS9D#`GE^12&Wli<Y*t4s!*<n1>R0_735r~lpIP3w~pS*77UtUn$bhM%@~&CKfwYKLWWQ_Gtnu`O}^2B=+(C$phVk-ktY+5s|5aQ4h|r24^o_C3O#56)~Z(FO4$Pf2HM3a-2<K;NOB6yq_m1j*FIELc?OtqutTpxpFri6pRM@D!@1sC4_Et+n{aj#6^tUfG-K!!SETK-+y=t<w+;Q-tk{mimclM;>fs6jmzVMcRY^AQtQQCLlk9E~;Y_vCL<_7X(hg%ikSHMlGZLW1Pg>F|SGG6rH=)=yL&C#eC;roU?xV_>HW_>~pJ%{#%=-ZCyXy!FNKlRLX|cr(Y_%@h56|wS9s^(=Ei$qJ<AmMAgZM(eJocGwmQ~Z%7FK?SPOiEHpCZLNTu<wBua3i-g*+oVWqlBmnsUaIdn}VxZU;PIVMZT;s9tHv+-qq;k{)GZosC;j00~Jst=o8AM872YyYuCZPXj(KCVEw=^CD?NJdMs5OX$k-h*M(E0Kx`#5qAK><tZxb=NuxeV?&$>cb?K6?J3lvoo!lHs;0kk3y4Q+%|a+bI<Lv*x^Q92Uj*5BmZ6~)C8tGPVRbz-#q^p;TiP9s60P^kew%xvxV&8bfqTz5+s;eHIB%makOI^mz_O|(1lM!-wxQZz^QTHUUTK(pbklc-17(-1ARDj;F#L%)Ds$tr>^*Z-TqTXGTo9py+J%R=hZ{^lkP5W^sN1+tl9|Ul49P7NcUI^FXackhNY7{BzoV@Vd|ZIDEEVB^#3Jy9g^El*g;B{pxNK)zwI#T(&Bt1b;}<Go1MB^OJpX`xEepaCb@}Vr_U=u*PS5B`zdTzcA$?}Dd0KQ$ki8=+i&roYNj7s8kh0)xj$<}R8w9P!39n;Wv+G_5&UltG|Dvu`lRY(wxCR36ot3IZ8&t}a_?S?*`C~*k)I!lUY&d`g1z_^oDXh;`F+<@)=v>i;MnPWrYKvo^{bF0hr4G#Ti<ueaV#EX4v=Rk8H@QS4JjsbrrYgnZp}KeT?`SK6jM&uPccavUZ0d15)gS`NHAs&RS(!|}5_$(0T1gH`_$yLZTB5G4{)1vNM!(TQU}Dr(P_mYa-~z<kUW8^1!;D7hK3g;9w^yji$3Vp*qW^ca5GPhmLw5qWDV(8kqPf<J&kzP~509;wXhm>0Op3zb%r%Ik5f(VRLC-nW(p0hD#VDCy9XK@J>P;DI|IrUY=x4I#hz$;=@ZGyFTzcu_9mR08;D1N$zfRj#k8ovg$~|8RQlP=EV+#rjR;)G7b+-DL4>bX<5*0^t`A@u`LD_&}Iz;!>t_`zg&QGUuR1gd@F9_+df8=;i#R=d3sLs_5t4i@w?gFW+Gi>-6-t_=n;;yX~D_bk-+n^=WCFRWKrLuof4-m>2*TUHOCBc-RoMaX&DL|yPi$QU<y<o0Ts1h2$nMjV$4onOVChSm2)u7nV=Sk2Z#2^Fp_Cm<;=s$D%SX$IZ`Os^5q>Y4z58i(3QQ+TGOv;r!LH+Kerf5hG`D}26)+o+iD{hN6$KlKGTdy#j_^}$KaR5<KZ1h2Zz0rQ~YoZ|g7^)EF@bE(RK3af4Bh{FH?V3%2NiUA^|CltU|LifuU;UUqAYow0LYa^ZvPE>h?9%8W!F9jHkK;#Fu%CN^wJ6%#;da%F!#;O!npLoR^(S_KB+)`zxA|ACS9spQXMa^>kT4&?MRTk81mfJosmxX}HWJ1(V9dA5fSthMU&3F-ADWCrh;484LY%O+Wmem?r$m?Q3bmNa?^#$?3&>8~lY8UKpPnEkxos#eb`#iQOBd!GvZp%xkP%FzvHkNp9>2@Vmk_ZAgqMfMU2`p&o@cNcn{er-z$S+rWc8-tkbm#VCJORnxdwR1<^Xl~!&v*>otp|MPeehTF5&o?h0eXjqOF6+>dd0c`GY{8J#RGsA=CRSgGStj{g}X4xB<DrzsFBIFV6BkpRJqxj@ZKQ;)H2FD^kZ#*Aa=)09h<4EqWY+ZkfpQObrWn(K*DooITE0g>4$5Ig5FJBkF)bMJg5Qd&ER~Du_MqPn6Yh4TbIrZ=Nx0p>2Grpz;Zl2+u~!YoY8ISvHgeZ|ZoGq8xJQry`>oI5Cbj9zI6^rLiQW6Ei#tZj&E!ul=xYfquNd0QH}*x9{z*mx#RPXhi6w{FvFn&AJyV<peVf9@~|{Lq7Zr<3Z9({Obu%wbdXBuc&RrV{fP|zX3Ba>-=HdlZ?44AOkzaH^5;lXQ4BxRqkwy`w$IpvMQHkkQ#AER|Si07+1$tj5yez6qicmy(yOhqjUmY#+0N4%8!XO2evYs(Ww^<8AJ!P<=DgQ8Ac4Xg~z{5_aO=bIJu7_<5G2WTZE#W_f)xuL~zZ?&=_k7a@OmFQ2s{z>m>$-x_Q@zt85d&Hle75tJ_iN^EI=h-*(huC}ODi#iXpCRk%`L5(s8`9|b*KufM-f$B!7(b_7<7ddK84REj8KJ>qZ`V@c!8v!$67XYm*aRO#m)%(w?QCoUXU5JpS6-TXr<azjw9Qws9>2ys8Wf7UrZwEAw4LUC%&Mj<z%wWV(kwbl-KwoSC)`VqZfJ|B+KD?0fK`cChB)75a+xk<Fa_*kR+lDUa(3}=UNt*xTk!P_5q%!f-}sGy%ErZ3^mf6%Aa@QNO$X|GCURt8Yp$_O<6;i3gfItMHbbL};=5a39eo;3>H*0ajQf#$u0e*~|_GU~NLj2eAXOkh}wPq3UMbhN=z_8r%`MSMt#XTB|!ffJhnw@^KjR`+xzUR~gTr(*kXFopBbQtRPIsQ}a;Y5O$l^1BUApjfMUMH2h)Ot?d;pCUOO`>kD&2gs6vJ-kf?;Zr+!P9I<}j<OY1TU;+DR*X`?1n1J~7KpP@dSF8%6uFm;rNai1kbXMDr3HJUJGs<!Vw4Cmc%mCc+(7wI@)<;)s$$YY#t->~5DVfRS;3yq3`2v2OTFG|Lqf#m%j7(m0_b8-s)T(Pi*MM-<rx^iCew+F?Iz76W)V*6pkng!DJY6oLs7DFk-5V)aY@(2F>RkxfBb5Oeb?b{nL#ZRSIrlbUiJ!%I9)thCK0&=SCV2GvERu(hd#Of_!q+gvNq;L<s$Xr!tT0)@7U#(_o2Se<WH{GpUH{3zsd=<x<r2IT+xbr3GWa7=W-+ye#fs;AA|ujR+V-}O??^xN4=Wq!BndpX?p!^QkrtbpyE~azPNK+WI10`(6m?wU=g+x!*Xr*$P9iO{6TW(q*zf`;i76zKmHc!$XKUDUDBrCFK-QvhB)D|$rrjOj>M$%@OR^f|KEr5)%m7~eT%Ec=VUQ?ud}0^MlbIkOHc|fN)s|gkVp+KlFkC*RmB%W#Cr%<0(E>etTNtXdu$Emp%=_~*vB#Reg!}Dsb*3?u7#Y!7;PuyH(*0u7L6hII49h^gt*9NE~Qo%k<!C}@K$}p7H^B^Mok%=Zez7CxSfa}WLY>-x>I3^5N$;E8sO~S33PFr#jVw!!XOzT7E*2wSVOt{>8P+sV3Y#O@*N1sst9!`v0wFRAW_0iCg>aTq3Hk|w1$Ty-%yn#Ne0h7^)a)v-OzEj8}t-&-YBJE-TCnsu~O`y@@E%QDb)59KoLaZojs@z4{1aSj75x3@aFRsBZ_WVm_wfL90Rp3OCctixTr6S0^1H@E-4Qch%dv+w~{yhL8Y9)PB8?H!qZrYq1IC)C`Hy;r5)!=^|?6dK4K4H%kGG}HO|?1f}KCnlNDSJu+FF%m~&*B_Tyh)KqegzuNQ%!tS^`jP8?r!;Lx;hw8%`?ip50zC`=WYl*)s>eG8BpQw&46&YX^SX55@`dn*x80)m~P%U%KjQKw-0=M_QOh~J>&F-t+z4yB~;cAAMK?mF=82c+cxJ4!r>X*45YU<<=|IWdpyHhaQSp#!93h8=r<1#_O7D*Jt0=oFkgj|MI!S4K)r)7d)jZhU~jpYdk1kCvd&CPBjIm$H1~-w%A!2iC(sRlkW)hiCXfm;r${8hSVmdGTs}QFf9@>dG62NuH;>0em?I?Ze;Q4_rmOqqeR-DOnB`6=n?ypXq=rPJL^FytdyT`0LZ>n<H@(6t?fueHI+tTb}{Lw&CsNxLRoIs(@g`y-Oc-d7luf?vF>LR~7)4vP)QU@9}=`DX0ftD+@x3{>G01@$NQtqq|AUFV^4zgkwH|(%k4wihE}qyAMHc;PdxXDCxJX`ktZzKM6yr!xeCM<fGw_R>O~NnbKfHy|JXJBlN}cNUq=@Q%?01UX~U+I6bspJmtPeDN!{d4;PJ{@coGO&E*vXE+-gW7)xk*vd#0LS-}g@%;_%aZ?7;*AafP`b{Djyc2(8Oq>-F|{G4vr!D))#GD~FGeat`6GreKu?auRVr(DdC?li}BfuPRy6ICVHCAnA)PryujW`aU&K{0E9&$SzE3#YWpLO^d+wP`#AXRYM+8}l{=)eP9knkQOIz-}(p40zGv1oN5q!ku?Xu$2YWg2idyv`zP$=CC73I_?NZ=EJDgg|TjVCfF^rLTmXbG40>lPw1#oIWngr@<IkCoE3~_1B|-r3)1Z!kOMfBgc?>eq(;+Ha0p9V1A1s=-)F=t0p7StZj?92of!9)gGjQ;?!Oqdx9frP&jCa7VN(5^1L$1pX+;d*$ryr+pf&vp%{pQH)G9{_MTM+z%RWsq3xT^HPkJKxfotL#1QT&!wOWfDtqwS4Weqz9p-eD$pc-=6We~H3)Sh6`X(vQAml8WQod|z?5oe?u-48!t@UjD%Dcag;GsRu!oI2BTEOq_n{q{pEmIe4%j`HTSL0i-mb01&-vZ3TWaZ0gwsx(ZeIzs|H-!Ix>kRd7Rp^Time^3n>SP5e^4@R<5Jly~i!5nPF-5PWyTxN*gfbRuZI&OXAUYP+LEIZF?>=xN#m9G^0CFHMIjW$c9s%wLGKkErYi3;+8Z}HBL1mN`8IX<bVxj|%F(4iMJIY9J!y*BseBsiKu%33*U;y44#Gv>(6S2d5m`aYvKPMwo<z+kC)d{~IWm`J=(?b;3jt2E8iy-(LaGJCh<P$gxi+0)!zU&6&KlpIPEY~SsP89QL3`V$lCI%|%`iaDH5c(NRggi=ffF4|o@l+Qi0rMBl*DEHna?3y;5{S_%UoC$R1KP5Mop4F0-#A##=1cLsDem90fLI7^}yhNYk;}zDl;@Eod->&r)E{3{?p-N<#K|d`-wrL3xQ-e1w_Kie~wM-a4vcV^}MSUH&;*b{0@RipZ=hQ2y%4Go;?1pV$YTL5kA{hxlJr^sJ4C>zt>QMp#MU<7j9x4?;4NmKcsWsK|gs`=i1X`kI`APzF_di)`=;u)`0l{Ga`|jE;xkK%5ke&A0O(}mfD815v;)!#s#2%`(<jx!keZNw9O-KV8Mc?2y1SiT3Dm-)La10HOl%oQT<3WWfA+^5z$=QWsy<9z+H{9ML>ZiKiw0<-9&(32SvGUb&k=m_^i2UA0kl`WBFB+fBe%1VNX`w1all83?+!HK(nngQg=joEyjvxMn>n|J_J|Qd&qD5xPFc`!=f}0f=dK0CNP9<84<*kbU_py49Tqp3>5<3(;B@K+A5;x6L32Y*o1?{vrnGiRmxy))_y_0!MYpb<!cGKs_;OxEJ#MNUs7h`Dd$T;+pz7!mYQuYX_7MkL6N%zw*ZhG2Ah#4d~=Wu<6Nt|&HW~;C}SZ2+F4;v4rMY&#8J$$&tB1xes9$0m9(s1Sg6+W~SG03k6-6!HGPozYFxeWJ#YdG#n4C^Qx98t9IB(c_r56C|KWfMcF3=Rh+q_Uv&`al;>bN9{3nOOLJR8xtc_VLM*48BQ4Nqk8?5oIYht2G<mk%&&rWPHtt5{4)oe;xR3$?nNHvE9Ogqc|TlYsTgeQB7vo%ondnRAo4|8dqqU5af-jQgy~1RK{TPye=b=CgX#q%HhN!^r|?+U6q4HiXOCNq`7^iPuljNDN74zg8xtfu|28DFqY2E@7^I#iS!a_n;8$($Tx1y*vWm3l?swZH?__2<)Wu&Dhc8X)%Dy3-b!Z{r0;Zd_2%cH5#2hAzoU7AY`Mnt_}0cnOhBO8=LE)_ltmj5?^)8(adxHwnBkT<m~5+4C7nC4q%`jWjv(Yv0W$?!T^nV-^`Q7{fB209w;ceL+G*b~Gmg4H9t@P9denK&gBd{m&_mY**`JN+4GrRRk=9S@R0Bc2XSRJPfIFgiV3asZ23p04a!_;!3b8N$!&Zml{wWzz>yu?M2c>$3@EX}~9>P~mc(iX3TTCUA&lfzX!$S?&$%aipyZ;wl3E^K#m_2vsg%^)0-eV)3ceB%D4DfAXE1^M}j$)X9m(`y;j%NdyueD;n7$8b)Yago#D(<5mp>Ct_Rc;W4F4e$>7Jnw=^#srliX^T);QECN?ypjpN)G`3#d<zvkxDxo@~h#u%6|_JzC$>nLS6NIDak6LnKtv`IYI{5m`X<N7TRi-)ZiP36~b&HOg0HBi-l?ekNbwb5hLv@aIi}3GZA$Fz5QfMMcv+cSy^yTHQn(=evdH=Yf{8fZCT&1ZVKRj{tZ!my&`Idi**)oE^w+@p7@O7^Pg+7<F@-@+0&B~wk)zjNn*6x+fpmo0>-Y6+Zj$L4c;&%qJPy}4=&*tpN)jEGw9MdAt)yzEpayB9IuKQIy~vcCIH~oEv|sT!S$>xBCs$lZ>#gej=bIETT+mBs^Cn`PwGWf=rJ;f>QeVNdR{gzWTtq^Ud@LR=@a1KGS3jekQ>UoLW#$(o-zE=^d%av<o^tkLr%nuxCsvd>TKf5n-v1{dvku{rP-Lx=+}r|_gmyYG?TJZTcLb&TU~LBxY<;Dg<JZYjq{441X#~2VH$rS$_y5PY{PvB;9%vF&xl$=Y~>^kKbdpKn+P#-3&_W1UTS3QLlyb~Y@V`i#Gh-Y5!67kDQ@hPjxZakdg84sH`f0`8`vv8;P45bck$GIEbQ)vg)8vApUT>>4l7>yd@&bv2G>~ixyhkCgRZt#wA?M{(}z3OkNSauxJ`tDB^fN3C{!x07cYdnKS^0L3l4unHN^8*o2wEnJq<KH-}Bgfq7MJ01r+#*XbzPU+WG@vf-4C8!w7U!iYR_#YZ<I!Mp98*>b+BQ?=^Z}r43n&uH-=4!l}lD1aOJm!5SRAUtuYBi&I2bCWIe-hp~5<7K?iaiJ()NYgAI7@~2@6Ow(N3qkbQ-^cV0tWI@z5qqKZw@18@oy$A#=&c8S`7d=9C?d_vuO`fqA+RrC{9gL_rMYA8xI50c`P9V;gYesqsLxX280$)iA@fU(~+Y6R-NgzU9Pa|4n<-pr~7D3b?%NGVb08h$onj&&#Fj7Oz3d^^u*yZfSq5L#2l85{+K#W-NC|7{XKV0ZbKj}Wk5x-Z(Wg!_Spbo*&e&lTR*neE|m=NyWBt)1kvva(EFhoq#1>^1$dSP6*0)KE!N*XtMMH(px&KFFEpr=R&GbBjTb9?c)O@}yKagYk$(?Xdh8(OZoajdHwWZaY(UY#nZ%{Ic#@=WJ$UhI6>ejJ$&)+vA3cqbiK;c~KSjCHw|#^xr{z#{gJYWo4UA`rZK2r4v6BkAGEQ^wgyilyFz`hicI*FL)KFot;C!)5@~>A}!+Xt9dv|6n2_vwIhZN34ZTA(Z|W8lY;KP9B~iM7GLBi!P;*qnHMU4;7;7;52PNJx?y%Ie3^KFk7g5^=tQu51#6c1-qH3!v@7A2D&+Q)#KCP;BY)QqXPFHQlFOkjhu{wd2O5scr2sBGTRwqc$PU>!e)yqc9qDqS|B;B>$BNw=bIzgV49;<fhq%O7INAxXBI}vskLJE@D3P3f!J6v(#!i(DSJD+v6&q@U28@kOVG*;MgOb#P|18H&v-dr^J9e3;xfWML%Ya54lILt;Q|T#Q!TKSypUQbAzS6b^|Crj*g=WtYun-9(ipxRR;si4jRR`IXVro&b9DiAcG^(eq}?;R7=x()W55ATO%?$R0e5#|P;D}*HWn6_f(4Hj5^@=vQia7SIcEV(lC%KNo|zhLKtr)-tmkAj)*E`p3Z8>uvZTSB0quzA+MrAchjp0kE|4~x@tsZd=+y<SXTaG*-*RL3nmwjVW6dD@DB%PEaG|upjkskVA_KTMnd-`=p_xysZXd+2BGD@;_~B@lf7tw```ovHRH=xe9pf$L?ckqKNa(8_TEXOi@&h=@JKS9c`2|+N<8P@iDT;~BVD~b1#WEq=p@fULaPDzaMQdC+oEKEOVttNEt!U$9oQBIGoJ}${3U=LWk^wJ;_6cVq$n1RP000X^GjfrV&7o02Ka!;36A3c+R&duMA{mVkyr{y?3`I1RXr&==c8Z;6t2rrNxFg{OA*V4Klv8MEJb*`NdN?c5@T|3UL36V>ha)D-h2oy=h7hPP0fl2*rb3{tZbXP;LtmVJ(@_}N!BUf>KUAn3vAS@sKOKC(`%|$XmdMt8gl#EN0hhW4q_Spu7;bs$82{?1?4QVcgeL<O;l=)3YoGSV?1J-SlSynq2PQC@UU7)mF$)%(4ARp}$VLisxrFos+7f=@)W*oQ1nYkRppfzLneX#u8EN1*cj0(x<jRT?bvx;^Aly{nnSBVP8UJTJyVdb1L*%<O$LJz=WLO^4JQF`mG9U!x>{;ZaWC7D4#VXd}v=2f#e8nOP`1Lrgm5s1Hq?aDTjHD(Lx_+sm#Du}aEWF~<0=G!;{uNDBuHa`xJ0z@(gnahLg87~7pr3~0(Fj;Mx_`jPBCe>oW7$JoaznO+htUxnI=JT);N55<mE73{o$TA=E>KJ}>Pl4cE+40XLiy8g#xRkSEV0n<T<q&}9LYiIPLX?S@Jp}@gIrqjua<&#Go+vnO5-aS5T7!8qIMCT!W#H_=(wC+(Wq|jaP9L-2Gnqd)SbBHp#MabMf~>(2rWYRMc)OYoV4*MVk@O(I{jI;Fs5bt_@{H;(gsXfVboJ;4##gFZM)<NtAQerfM=SB1$0X#_fkn<0Og_eQ!vGrsn8U`1vr&Mu+Keanfd|^MVGG>&R>cs5O3~Fc$QuXixY@md26CDQK^ADGZ;<6I*&u7`9ZMA>MI|d$5pM0w;Y=zqWo`5%0P`vSf0lS)*kRm8a!QnQ;at4`8q=}Zg>QT0vkm+P;Vy+VHTiFY|a~9#OX{&h&iLG7a3<rBlW`P^CH4B23C*WsRk7h#OL#hjr9ZnL1QTRsb{D>Roe%x4o`5!C)COBv`-lubH$ch$j+q9sJB?sBV3Gm94+$ucqd|OHuV7TLl$3uS3|j*-=E$jgVm_e40?MkCDfX&<o$auWrK1xj3Uu?(<W$f8C69VQ9z_{8>g>k2UI@X)ilPE>;$;b7vb)U!8Xl~x}+A6UQdbRz(~;K1;3hhLCp&*n)hV8i<*<3w+c0W;H)qA>3Ewrm4w0=j-j%)6NbXb4}gAKv?QUkziOcgrFFpOu_{32)R;&-o^iID4%Emp(yt1C%^0)-Wr1>;3#iP88&8^mtafQ_)Zi(+np96?Z1As4dzkfuqvY5=p1jwF8-lw+WJh`^#SV)2ds2SrCg#~2VWjIVk}Zb!S|j7heC$_In-W66@ASN4Cr*(9U_8dV=&*PxpHb)#rf#BKNyudC1Y8gm27yzC;9cruUUh#k`C2Rdnt+{7HRam>DZ;j<zPtK52a#ny$3RswS>x|~(ipja9APKLB>fuZPq^LkuUOU$EP7hA44ltDgzU!>pU**t48AZ`X}IgYcgfzcB4W7Llj(4Xq}S!5T8#g;mQGxW(R&Otdl$}RMKqcY=(;YMr>{9$d{p#%T;H0rM#lUl^*(58p@@2R?97rH`0iRtTNMZ=W(%)p`Gmq?Y#Pw`FZ(!;@FxNgdYcddk#Wm9EGeJ9ov7&UuBMSWW}lp9l?|dRd#ZC@OVbe%%ZAyy$vE#LR09GtfCO$7rY0lsL8IHTKdPuuGww}%TfinEfX8_!mm7LNjPxNK1pJ>Ou%gYH)qZ8Q2z5j;N&{|B$+Co0Oc`*Sb*ZZm!Urm<y{T<(45|bwoOnR}*n3+cngXC&67`{PL7!w;Jj0&#Y(`YGF(l3OFIkMZu;?G4(i!u96n?*|A4au{Y{SPiclXCnCxNvW3U~ldf1$Vc*!g5i$1@jB{)9x4cJv=dM5+R8xDxvW!9&>Kx;K9l2)Zzci7q<VzCsZ~DbtpEchR;=IcswoW(XnC189ms98jsl{$z`h;2StjRipu0_tEl2iD@3*iXwanpA$Yu@>ZVy|2!I{o)OwT;j-qS;C0jQIKvP;%;#*j>I1u}f`tBzCSO_oOP`Q#J~(k2#L-x!f6!e65*J=FVU@Y`0_y&zdHtx<xAQwwIen@Yd)KiQo89dIOkiiq!+7=2x?*siKqm@g>V7AyG6})lJnb;4w=KG;gWX;o_4P)T!fK$~ENxn5QcM>#Jg2x44x!=8b!=rx;&!Rk@@C&LA&OX$r9c5wR#MA;CWkoe24ZQ*coCh7QTjYyz`%_+l=|GM!+vE%b4$hivc~z|@-lK9(NKR)6t*eS>`btc`D{iniTARn^pcUR@2<?j`Y$CzRV|r`&7#4`g9?lV|IPlA63RU_2jso<PWQ8S!?WM{?kHekj?l<hVWEF%!j9U>)5Z-|X)yBuWf#K=v^9iEH;q`uV6zaA<U}Fg()Td|K|LnUqi9a#73r2)uZZ_=AT#*b1SRfUo%BO`m3~rQv5#lV=CEPdprF4(|4Wi`r*HvTT0wz(jU;F(dCP{yx)(|s@8XthVQnP|c1z^a+sksrw>AZG?ucfdM(ZMO1xHKQXz|Sw_$la{MW$mr&&9jbu=cOYcl3-HF<^P1i-3$3TcN3G=urrO{)N1o+BDskE*L$<LM&wCFYW|DgUexm+5!XJ1cP^2QZJ^u7_690y!?VM8qzgZMeVr3S)il>VAdG{n@#^rU>&wHn-v&VXgbn^*_V)t?1QHem@i?OMaAJE3xY%+*n)$^Uso=<%W^$E_Gx!qQKcMNDe$*P^tBAP!7(i6^E0<+`S#K;IX8@e&)&%zJlYDSt-OS&P9O!fh{K_8Hj}Sfv^SKBFW{J&w^YAj?5;+*oUI<-e70-)aM#7gBZqKXMZJbLx5R~k^4^1Hg4}=z^3b+qLHAZYc9xz{#>2gVUa8gmm8s=hXW5Z7jgGBzDFGV-1zDiUev~Ni^y!rGJljW)`C|z9AAP6>!Q4B^NvcrF5~0tacxYRwMv)dudnsv+x6&)U%~XtMAL%pun|&Vu_!7ic{)pm|ZE%EXZX~*ohs20=1|8z4Oht20n0A;lI16jO6BP`@?3JE&t-=U?M%opOcrZ>%Ev~(5`B3IuJxqKjS(hi6*a!xG8)A}C@wP{SjmiS?&xBg-Bo|7njhKXU$;v+eofcR{gPx{WHRo_hcY9ei4tEcjHIW+v;2j1?YwWs7^^kMBmT?p#Jgu51J9|c3^+erd^=1Z4qElOgMSpiB=IkTgkPeFbO2YJ^kL)4fOqz~KOZN^rB@CF+ZZj@Y@__dz5P^bzKp0kLeH;A)Mm(k{oj2WIF)m8PXL>aWQih35ek^;Dt;GeQ1oSGr+PE69D7mj~3qjo6Ox6jXo}NYq^@XkOk~`^;u;;bkFY-Dzx%*88y8lQmJ%s<}*j;&w0zXC`t|Vr_XKE|G=kp8Ha|kmM3_7q?cbSk0?0tVIu6>yF^8YtJm=wAIvUSCC=N4ufBFTCiF*T9)hdQy0^$Y2gz61`%;D!#xHc&1B3mn(0IJa-mfT)l1ei>wO!DET^M)O`rDa4`*0fsgR&D%DhAqbA{ALgUX3rbw0RmQsf4LEvUIt*WeRZWz52DCG1=mi=uQL3rkGp*96x1>Knsu**6PO#ZWW!rQ#;(pe?gckDd8Q@5p#H8lgkhXGVrFNTM8w5nd+*V}}KF63}zA5-g0mv1~ArDZa(*Dkp^blkO8#$z0XL9&g$wR)xW;fXn879HCFNr)Ze)JN+q-n@2!*5>;Ow6mbR{)3U%}?>8#_Uq_Fi9gjCp+R&k4(1}EUd6WkyT*qFXUPJ<F%%36p<2YQA_n{=_QcQFsu#h<Xa5zG9)GmyF9R>e`NZmq4WE4y(q<Y%#unV%H*ZCFUg}Z(<I_Op--rT>jbj}lM$bjv+zC`{{e<%#bwfEQ(@CuJQyM1;H;BeX9WYpnMManBL6f#GRip%A52nu+(Q0Io^kV)t~8x|6B07<>?vIFo`0nt3pg73TYh}qdOVr-kUxw~1(s&{8HFSUs>?oQh&((>x8N4P)t)<rb_#iNatmV3=Da7+wVe7tL>i(O*kB74XBvMd&@dmWYgwH3#4TmwbP{toh&@Nsqg{GzC1Cu)Mj^U^V#D}lM(D&$7t-X0N4Kx~VFs~=50HCxtcoI}yO=IK5F1PdAj^X1m$vdXsE^I)A73+*Ch^hzAyCsVX<d4?`=cplxsr=h(Js$=Ua?g4MtH3i5fj1Nw7~?ZZ-=^Gqi6j1F{KL^*iH`91714yjBRK6FRmP1L2MEbS>co;hXNcd4vDu+Uh7AV2C@~*w&9{xO5Vw1uo?U|6+tQ=XV2fAD*3*%8fEQP`<lA`Jm$RQ9*{`uL`s#c&jDGoECa!rm;slk>V-C~Ohb{ZY-dN0L#0k<=vrpQSX0^ieAla6tf(`9SMZqoR;Vn|wSwsYex0gO-ytW;w7=;_CJ4q`@b{T0x0{wg0c<mgg98>7t+c6llN4L<NOM#@(9Z?d^9Cf5AZ@Me^rY>-d!w9JxQf*EbvNkjw7E{Ybab0m6`i=V9|lNrkifXVD{^>{T|-pn&~F%%HDn+s32wLk(>0a_ZtWfu<=550dbiM2+oQyr;sy>?AKK^EY(5Ni8-#sYS^fh-m`;>?sA0|sj#j6GRNl~M46QD%g_WnYAS9o*Su;mGbhO`cWDZ~ShT;yO(KR6zkzOen!u)$eQbm(KsU94vI?SW=q1L^VoDOcNBY9jd-C!I33!eklgjqqf!?p!nks=`O!_z3~_*~jX-r_+482K>FgqFo&ytupu%MPc(hCX@xY-}QuG!vP{2iTF<r}pm^mMgeo0fG<X_nF%!T(7NDTNC`+@YyV$st!OPPbX%yX?kiej}mr#rC?i$Bz2XNu#tyIqkXU`o#Jd;i57nu&K$;V5to*|J>De2>VtK5HYI}g`YmLzO_jt*2qE%w!{@|+?-!4m4iP*|C@Yyzw^0lolzykMDGYwewupax$%qd)=_NA{Lz&>z_jun(mx!>rh3zPQAn@V$l(A$p3MXxI!!hyhT$sLl#!@_!WS58ir}O{mj)g=yp;w$xA|Ls5aZ}ZX3b6`VbI?$mGdnjZdX`Zh;pwr_P-YytuRr+!V8dSac4G-_k+n^p7gU}I#|mXrJOR3Qk4|Fy8RLcqzyG(|qV`QGc53xD*H$34A1PG1QD4Gui*;6pYEIN|ldtzUkSlyqc1x#I($o@CkAhm$3>XYb7bBQ28L}(+lmG4(kpK*b@wdwU9>DiU%#P-mYt3U$S%YyRt06yDh75r61^6BP)mqS3F<>Ow8JXUK(E9^G^|B<DzyX#7`Ez0AbW*|DMCblS2AY%JWpZTX5M}KKl<Zs+(P$qNd<-O<Zz}YyKF7F7o#C4jn_Br+qPfLy>NMhPr_^KJu)1mvSPTTWLTm<?vpA>13CmS|uvRIKNfp*?Ssc_;z(Js4A(fY$Lc$trNW_U_r<_#>ATM>l0C<_B$$af7izD_f05o&Jvm|j;!C+%+II|AesC%|o%)Y&^!Wrp0FC4Y7>_EUFf*#>|$Xc+to~xf*jBl{F>3IC~@fEgK9R839Yx3Ut`FW$RWW5S}!Bn!!pN29i)yZ3`g{lRRi9qVZmvgE`uY|(k;RSR&@I=8_4Cy}vYtqTE-;>;fI>>gTU^{ESe(6Ol8_()Y-YCU$+2b>kB4-j;kG8KG#t$o>gsf*SZZGAgA!_+2hoJqRg_hms<GOf|D!@IOtqEa*gt{J{-9%`%N-6}T-{35IVP%Ik>%FvQXkWM=n;n1oEcL@{zd(Qo2V@Cy4ibo7g|BQ@`NAv~0~#_lbR00zd5%gi!mkSjte?qJl#u4!ylL9shQzgl?#1_+W-V)Kw%QJ->2?6qNWfwIqHBD*`u5Gbnh7Y#<OTqU+$~237_fMrCp#$;6lL#u+Zx&^l<)cr;JpR^q^Y*b+UH-%e_P^L35mYh>2O5FeCP_&`FN-#@|jw$sr3a5QeejYdPR-7aeb0yU~lQ;gXY3^436sNX92u!IEmWpak}C<k#-)ey?%T09~<u{ig_7LDq_1DhRwbHYf4zcc~O8yunhb;2Su3hnuEQOJrS?cf)#n4EaDxIdl=EjDIP4qm_@L+5nUD3IMZQF{|l{m$N58a1~z7YtI<H>w(tYYm_iEPFnEBFbPy#Uq`BNLe+af8U#?ox&MoO^qD6h(8J!sUr;-`*d;tW#{cGB-b*M|m1tD`U_KYwWv_C<qp2uX4xzsHMr3bh3)F~^5xeo*xhu|l_h>Dzah^HbskGS!r5UZ9@BaRN*rNS-ZtHBz;cOo3k48H*S!lrt!VigWA#-(5bUuR!gVnZby;F$N8*nCdS`<BS106gXhmZ5JCpy1*W$$xs0fb~LEL$CfM<#EhR`YUc`ZmH1sX?2czCcYeYsUujba!nA-f}RNd)GD-ZXNfN>Kv#~Fm<?Jn&mN~6l!mdOKxoO;9)Lh^4{j`&snK2v6c*>`%`M_l#;qtVVyJ^Qni_tU@Dr^Q=kh6e(3J1cdhd$u@l*wbub<Ni5U?NIK>I<AZ|NBzJ+%8rhzv1^Xb$|N>F6nh<~@=xgm*SoT0Y1N_+zjjPIQ&KTX@BY(GtBpqL$Xkw7_Ho_teK{UHR#8)RzJ<NW+&Hp4|(?<d2OVPd!IZz__p?t$Y;}BO9_if789j4E>mEe%=sv47h?jR`hUG-MZR{cuXgrZhh<wm+cKi3lw*Yz2RLETmf!$Ml~LBjrr4GTw{qK{O4ftxf)`)55tX5<WZ5g03jy*l|~O^3>~$~wR~TW0i=Ng9XP&IAF2~!3JdUvw6t5u&BA1aF4x6h`6?EO$&V}^%?Rvdzp@b`ZvH~GP(j-qQgEz?^@<*ceG1z$#`yBP&UUH&^oJrjYFQvQ_0E~>0GpPu*^RO$G@u*0%4)EVnHR&L2QV`vZ9<eo|4@7kK10uLS^*<b?1&A3o)u2084Eq0c+V`Qxs{XUK1vW96cw~B7$wJ`+T$gKeX{bWXvhiNDAHM&ij?n57@#4~La17@AK+E9HMIc4g*w~@)XED3^NJ0(?~<f9thz!r=QEg}8S^!Gy#(4s%SY6pYou2B!F0f9e-3UzbkFa#xbKC0-%s#6B@ypasd(yzZ#NhvA+HXZf+I2z>i3O-gwo$K#WwUvfyK4}JIAr;LdRITQa^XFobPa6K_WjFA@>|+YSc|<@e_<{9V>&}%R5#(cnhwwg@<P_j28!H<^_gF(`6Lk%j!VCH8+R=Sta(Xh{mE>?vcGJu_IIgki`=Kg`K<5`^jtj+R6Bha$Xl$ZfNK-u^IivaG^CL3{qFSVBI)Bg(+#whn66?Mn6SV<+Ui_l``mX+B(}F0mri~=V2Jx>XV$Q6v>a@OI){}J3u*D!nPor4@-g3bd)}v+)b40;B}g)+lG)&kh(`w#1D;DYsTw)1}3*hE2EWY<OL60gP|(2#qzJP&Ap`f2GvSi%t9UpCscc{kIeuFabU!Qt6LjcA9X9EGz^J3!crT2`e8SiDNPwHWU=M>A-_C+LM~^YX4ezTgZ<b3ahjwv9F<3*`z1f{5x8ZiskkbN-ORsc$>FAytQ!3P@egW+XjpPbhBj7p!m0*&BYVMV<Db>G>8q`IFeqA|XEX{O9OMR=Lj*73!gcx=iYR#eZVmJ^Ujom@P*D8rJ!W;>?c#k?KYMmTqFZiiiFiN)^Ii|Tv*+)t&capcqx+v(9<NnCWM-t~udJScKOpKZJnOrz?A`9i21u67`m-KHmwu=P+xWF^T=mtYT`IqHh$N{*GdG5Igh}bAI$TxVb-5Mt$QR-&GWN4s0-8Df2^GS*t!y$Bzb$0%05Uw_8%XUtSjhoTFx8xcU>AMz4>lx&Uo*HsP7tU&5tHy#Ob}$V3H8N+;PdZ(5J0G(Pt!>!1hjT&tUk`zHsE&+z2@*@?P)E(9B{bLKZL{jx(ENaW!jzNWpoXmoIEu&dPZ#r{M_J-?uDAE#nvq2&~}BDt<cHNi*NcBF1#3)J0XE5l)vb+MtEVqR-yCb;Y{MM6af6n{^QL}tt>VqOV3{Tm8`hu&nau1MFkUO8(M#jF7hb$M0g@vk$v)MBZu4hYr|Fn9F;l?*Ov;#h&B?510i=L04tV$>ukU{&qP^~aT|wsE;Hk5a<n_K(anp!9%3F%GfKt;3+?V)+cNhBB5BZ0o2CB2JzU6uM?03HI(D=}*CTows-7=%z`jxtVapKCDSP8fB%Tngc*;V<hP28z&e8OpGlvEks=oEf>5c7+6^PgAggc8h(ru7Rth0%k!_5pi^foeKC2vhmV>W~!ZOw&pPsVt6?W;T*7(dRx6&-5d@*Vobt)AZyf?NFnLmjPSdO6#K?L=gjoPpmf?3|N3*#1}M$j4Iz@QrNz2TMuCZNe)^d(Y>EX~IJjETi_AFZIF&$$7@3)^tY#(s-Cl;@NvH5cG_s?gPvXK<?=Py~ZmwjJi60HQjSp5~E4dyWS@bWxnjKYorcck6P%fUV~GVg(kOz^_3)_zR^zKOjoSLjm>9SO7p$Ec&V4wGX5Ajcj9asyD|P}Wlm2hf9NrA?VPQ;jfrMj`45cXT<_!+68G1LQ9vGge*=HFdF-wKi7YBAN^lGmsOq(GnpepBN=JM^IEHf&IW0N+#M~efEB6^K&0Cq3GG3yWn~)+YS8Rz|%tV&f#_p-<w0kbn$D2e=jm{>HI$cG|)^#6b+3^m)8;uZ&JpgCo$wsWIwbc+HRd2oD6P4FAS<-+fe2@Z`s1MzG-b6U5f{cw+weqs7k%n?GZJkJ!KtV)Ug_o)b28z>GIJSOMHQNy2<ph!+`+~qZao=4iiAGj=Q@N#^&gc&|YSB`Ln>5HqX!Qs*xb_gfJ3TEw<U5}RF|lGw7XBW(<qoOh=Ng@mqBAW_KQe8zG3PI4<bsxd_lPgL;Q;E$PQGWmot357IF9XxDgcFjze=>=(+eKuC5%iTQozDJmREUX%Yx@F%zPv1_<QEY<&>`4-5Q^%jOw1M5~DoGmV{I!6Mis?6FkTYHob?j&KPt8mFR{r$}*bqnSzCMkINfEgD`^5&JcOG(kC=a<R8<|g`PcSl9D6il7+OF-jyLhJHZ7e(tqRh_Qh1(hGHXc!-U$JMonuKr{yi3PC$NqN|VROK?4~xQiNW5UwD=5z#PY@D$Vj6wnr-AO*yl5oweI-NzD%IGFHp!kBmeBsA4xxX*yQhuSz>$7*x0XlFv<~B<<}4HOY=u2W#sO+<!6B0A*)H`B~3T0F?;`l<m#u@Vv)y$Ym<{ORx4=tX&dv`qq5!;Jeu(a8%|J@Noe7zf7lt`~IiXKppJ3pwSckpIjo4>y=?_!iFVKFOi(opI<8UC4q2Ywb<p1hJ(Z^D8t94>%`BK1haA3r*YRt`Kks^16tscp-aHK;omEbS{&1Z=0|2}Zb-40BM+M)4ojd}&_x=_1!%`C8$eafLo=!>VNGfL$BZoPLzx=pFK4Zmqp~z?AkDU0v3O>-#chBl5__>IdNheImBRq&d9W`|enJ<mM%*|e$>vlKjs@NFM41o`s_hXd`cOH+;^!)6%tmYq8`5#KR}$OLdqky}r2QXxOjI+D7@fNX^Ob1Qz_M}7co%U9hK_HsUR9wFTdw{<?@CpjLQNyar40f7zkpp{%O|HR*R*QvzBT5Y1)7uWpXu+Dv;j9!*?h`jG#jFD^UI<T#U;le?xm}nvlh`DrIj_mQQXo@^}#esRg>@`zGM|OF~A6NInWCcx)(JS?EX1owRF#)y~s;$vM5w6&FzFVi_Jp#YX-5(4h2JVy+j0F*OIRvkep}~G4x+S=gbcPvgZ>An`e6nkcieGv7$YnNPoVByy3ZGiKe#cjYDk~Cdh)mQJuw{vW7@(*mq1C9LzZ1^p}trcX_Xe&*6Sj8XV~Nq$|V~j`+h`i?kr6+0>HA-9-bCsua{3b+q<6B)nEI-1Y*bfoqRxcEgz)-Kvmc-dV1jYoC*#WR(CNFL-acCKTPHKsiW(>;@7x$mrLhz~@jTFuM!AkXZ)*1AbpY8b}X37XT}3t%l?p+&Lg)u)5${VM>39F%L#q#Rp(a*bZSU$RSzUZs>Mq7~Af1i`v%b^|VY1^44gt?Kz2JrvAm4hTBIs`QLN>zOzXIJbO+6P}EuUzMg!RZ6i?zbCxWjQXp21oPZI3dpGmBOhou)fz9Kd&ZKsZI~k*ij=}$0u&%3_x(bX-0xKO+LxBNt0G5w__AJg#Qs-J&Ai+|y9-81Dw<%Pf6o3L?f--Ge;;Ae;!b+MsS?QZ&XBdM89(!f%>kxw(*@%;_(@(lq9JbhTqTCitogKy^WW`uypUqQls};fPn(Bn%lu%I{XO{8RV@g3F%7b3}=kb8p^i2LEnah^!Vt>wjP^)h8kBHjlIBMo5F(g*69`Cj-Et@99&hAKGh)D5t7S+r!Pt;6?SSf)tn>3eeqSO5I@1di`?~}Ms9?RYcUE+)Qlc`#G8exi`|M|M$Cds!h2%uYVB<7@}^4m#`n7X%xAuA5bz>30go0=^^zy6(+GsYttfLwkssa!c?`uuN#Ew2&zEDMe)LS2G6wY4j)Nnd78IL<*i)1zf+MP^FmiY4k)qs1lTbb`Bpg<R2C!qGzSErJK+v=%m+tWPSuF^XPc6Gwu4N%rsbe5=G>;*h*44LC8411f(xi`!He=x@S+r;oF&&oN7k`L&k%V@VQEa72ZGU$Od9;^%1}CCuoaCG^G>%V}a*1FyD5X_;sO0?2WNB>t<&Hh=`7?58n|1O)(xtDtm)91`RGC00iuS!hb(WRXGkcH6c9%eLnc!H-<W@llB53lC4U9UT&B8@Gfq97HKqSJnij99w(bwPMpi4l;*@pl1GzW;|~Sa^OB^ZlyAFW7oY%gYuYHmj~F;Sa)L<;#*Z_K;vdk;qB&meSS<m${_vuP}?|NzI0lY7GcnA2eY#fCaNi%A3nQr8k^ZW@p^qcyn?*Ke*KKG14uLq0;~y_nnHW@|0|DSKDiXgerza;e0E72c49EX35@5u2rWvT8?t^@zsyKfO)ObVWtcXS?aWL&IqpOk@v-TwY;CQuB%|K!g(e_RHY0#+4xQ?OHIF<6(2V7G1u++bmv2B!$Cq`A3Wj<lK_ZHK*O%Q)dHNe$jm?m`Aztus`8NIT%cG6~%TwY;ihJY_JK}|Zw)qc%g_FuO8p5v_D)n*O{3#vQ7arRX<$|su#?lRs_%_*mNdAYqZG!OME!{S`7-Ru94y(HDkvXAchD{pWNFSBrffd_`ak*+o!89Q;l=zXtM-7c4rJ9kp1l^{zF}<l0Pt{b)o?WUCW1^gpFOf9V@7kMv3v;Kun$XDaR^E^Z-}oPgL2-|G+Ml*ZGnJ^8jtmD7Aw-kMNA##GJ(4RP&8dUvn3{5<y!RJiDLR)%F@ib9P7wY?*ct8^(}-gtxaT4$N(tZTZs}V&yCmWlTqv9~Q9&yVZ4v#75fS`~nuGZ_dRL@6y^_K1jhjANa+J%WyB7ff<{j=pDS|U^_<4NLK+Kj1K7EF4XL7nQo@SgeEVqY>OwGIGc<dz_8A%{y1&D6#Ybb^H%j(@2ZG&p&klm<+E$z?C72hz3KwP03G@lZX=OPfKwaiP!tEGppQZ4xx-SZC01R1~=7HS0z!~@Ret@cZdBu_$uQ)re#CeUtZtyn5KK*KdDOUWD71oZU9ywi|7UVaOWerh+d>r<=1>>s0@k!=;{-dsx3q|N~(i_Ka4?L4Ns8P{kn!R_I18~uT;%kstV^D-A&+ctdYvBe0vH|o&Q$Bgt4EoU(w)sEj6jX>lh;kt$UNb~~79MHSPf5xy9k$h+4SSm?`9Nl_SLPs_f)7-q2ii`<TX@CRddzUcu4(1Z`ZL971A6VEXrv~$Z0m^q%!PVX9)OkDr;3_@FZKopf!npjORU0K+O-j~}exx`*mQKvM2%r_8VttgM-G_n*(UjG3PAdfiyVHE0RhY29<Ya<1@8D;6MU;j!E|ha+s}$d)t)hL5vI{fl%w-c0ok`5y?mZK@{Bof<!I2(-(EEe;z?W(`XR>W&2&x^xGX;kp`tlWp03e<EWek5q`<{W6qEt8+VAcjGclKx+`6l_%e_&RaWb|cVN3!IwW54Yk(9`;YSig`kykOHy@8op@s0TNQ`J)(mj4`KM0*!g8VNYR$Nxb~O528e)wGzu#8qF?lX(+M_ecmlm0qKGGJnVQC(UTFa^kTCEFudx1WX&!ey)Hgrc}}TdIX$Gsrs1wRS~iXQM>WQffk1k8uIhyFpzTAUPX<OGX_sj|npkGAv8cPn9=~m=d{Q0c^hwTITbiljokz;4gg=&(rVoVhLxDI7MyfS2l5c_vU@A!Xq}WX>eJr3dqO!NAoI}16?NGKkGIZ4libPI5Z;60ph_cLq62cQP*UON&h-TZo6#r8B8dcF{N%h1$=B9bY*syyz!@QiIhP73Q93c~9G==Yl+UJ1QLy(#lB?Z$kOD9+^|GNWc1rKs9P*w{=i3RdyRrCdLl(A_q{?rRXzO(`>x*Q9>Oz3%rIi1bqQ0--@@+6%wi=hvSwE&K3@lxOb<$vz%uAh;0y{RJQ58?}vUOF}ob6RDQs2P(>H*FQpMi!xy?1FgYq`_Em1+IQ|zDC$xj9@B3fn*`%nq<)oUzrwsRqDT8(B>&Y*SmU>Y|u=&i9HuV80R&ecfhS-V=mYaVLUT7Q#P&vS+eFo)C`!1;g;l4l7#{k;oIc(<j9AErCrz_q%GLMt@cAFRsFpk0&2;>u<;h^d|U}d`0lefA+j-{#V8|@Z7l8JLFJ%lW{PUi^*#L_Tb`^X^DR$6{9{u{!8MD2ZfBi=ylGBg?21FMi$YOL5rDO_FobH9@tWk^#1%ILgjhhtNzZ1rjr2@62S3>HxlAY-G8@;hG9zBTx`^_zqmDnFegH_Cs6PqTBB-RL%<32kAzghGGUJL$X$%qpK8WefszjRycw+X4huQgoX^jqW7p-O#psNUCMN~>odU$Ygx7C*_5+|HQgJpUPf115v=!0CC8o8?Z$4ZLJs;Zc|11O%^&g4>IS?$nnF{KS>3j3e6uh%cGvU&G^`LHU1zm`6yRv`t^J@Idik!{vAXMPc*&cbNuV%RIBHar=yPu`(oEZtMev2TWZW7EJS^4RH+^jt6rK|QN?0@eDS1Y`C^(kv(%@f}&`aXi5X05e(2@m~xnpT3NZ5o9D>x+vW=szx;HYeSB7YiK>%XnW)?R>6khFp5pIDrO{*R*3~RE(iHZat0L$2J~(C!1O*I7(Z2-7mj!lhfne3hPa%!;u=U+N-WXH3WUw$n6>JJZ^^&G3imfssOHTa<$WsL@J$X>&XsCFA?7D@FUVvCAFN<viG){FJeEzg&rhvx`R>ik5K2D5Z>2jEpExJ!=d!{?AO=WFx`HrY5TSffJatm(svDec1F=I<hYkAf0cH;g9$ACXy&ga!PT3;`!N;>Y0Rj0O0<iRSLNkR)8$5HIbF#Tg_c<&B?*58Kyges;$ZlhgXt#rGL4eEyL>#dF80ZtZh5fRzwN}PLz^N$WhCYNumU;Uu8c<+roZ*VZ$7En`vZ39~E-$Em7Vl0-;>F|)5|FY@J&9t)GQXl=3xNG%A<QEuu4D+i`m2{&RZ@jx@sUAnhi7ddaz=bf_0lH5iW^L@3ixy74y-+GS0LvYJm{aFbX@CO+?NFUwgpN)5NT%A1^@s60stcb09>P{9SaMM)~iN0@*wcL9uW0{x+6QwALxpU|F^H>yLU<{W#sp!C8Y|+0sv4TI1p9@l>}o1&-EsRw0=LpaL!18g16<~{7t%yVc(-LC#c0v!_&Kvo_h}F^2_JH&vAN74p46|tOHB>MOBq9sk7~S{rc^zYi$iOZ4Adl)!!u;X^_|R_4*cd@((8e@5C`c`0&{(1Q+h}w-mCw(#PCPn^iN{wIzNqZM$#&-+sLb<DRu9eCogX)a~*!JC1D2q_SI?E@7tG>1O#cr>UEpDN$r5Ze#>9nGy+hrakCZRYzU=e?h0~+@Gda_Zo!19*?1{iPeE(r_JoCpVIG>UaKa2ozFeLW5~MCI))7UIkiKHa!bH~96((r*boVXp5MzUjDqT--LgOekv!MVzg^-*<lDtg#Kse*-_^(K+O^efzS`+LpGM3edab;b!D0}J@MNNz44qTg->~01h7ghdD+K$tvvU{AKey@Ua-D;~$VwnMvc0e0T)L+Jyvza)kXZmjW&sdn79fDk0w!WbGqBTU-`4zpoxHkI6v4~(qNE)8^SaQmfYSs8mgQcXC(D}a+T>O843h`pN1!uw`?IoZ*WP-v{}f;%UKQ74zf@XIm0PUZAQ6a*<ZEXC@9pZ-*M^jiJJmb!g9&YY26x{IxgjE`5b0HAYTtjW>$~q_1-?HKu`2C_AGPLA+J1j5PWVP@h+P&c_|q>myl*2{U2Ss(_Y2*+ef-{9tAh`cP#6>fFu(wVQ2+)QP~ZRx5d<tCVK4^p00JflcmU#nMB77in|2|fOx)%_^`3MA1V8}B#H|D}KwrA*UE^LRfjpPYoBzFDbN=b>qRR!oh3s>?Z@*o{FWS9Mp>pTmz6U?zJaP1tdADv-udm{F)*g_h0zshMsf+bjx^J4ltS<t5raYgkru*#de#;KH0^K7NU1hNMdkmpOApWbl5?L7U8+L-Zm{gGB9CVOO>8li0D!GYz)h0^cfXdc`qE@>3#>6`a+8egRmlf62HTE)W4492opPvF@$&-9Te@Lz>=l|1pypqSSvm=hPlhf%#W>@!~gS4gwp`<1H>i`1*3=jqZ6cVPwcdPwU=e;bL`gyxV>gw(52UXYiL5MPcZW-hrhvGlebNSu+?#x;9MizcU*55xw+cuW)WekK--xA6;UT)6o3?VWW`F`Ki`?v17c+`vN<oyCE5QvN<UTcO(CX;tAX-G@>89qaZ{(Fa@pmhw}At;3Jy$Q>GXL!8+=|*0%{1|UzIa9ha+>YJuYQOev9a9IHL=>|qDdc1phC)qbOM1d^lb3UfAHJ3Zr{ok61w~>KbcjMt{U8Wh@pJC!x4LD>ZFv{F2XRWX16>X<zY<C0pW!Nf{xF(Y?=hZlzb32Ax3${56hoJ!ys6qo%GQs!SsRH5v}u<}jrS8568{wY8qCMqBaFL##4&B1oHp_`)@{$-Q41c{>F+-~=-!;1fa{x}!>3S>s>Z#o_aQ4YKM0pD?@r16>bR<d!|M8+!Vi`FUT@nTiykr<RZr?4?6`RP>YE&lLNSvS3#pM*ASs}$z)F>oCz60Uh?b#?Mn!>)#7bOc>dGu_wb?aROU2<EAc&>{A*Bb|U;Kj)QWyHPwKze8RteXmv0|g6;}mAUryM?X_cTYk?;baU8kYEY7akIU3{Rr05ncz)TyEPE1qKWX7m0kHCqWhq@AI%gLIgyTupmOl1@SdanarAq8bC_(NDUyXK|T=$i5Y=N2sIZ0q=eWedGq4nz`NNz6tOjmrJ6;Nnl#Bu$_P1uQPJVSGLcyp2LwTUo&^aM8Vj0T0`MdWF(v>tJEZQ03Ihq1(q^;SsKo)44H_te1w{sp)PW?{;*gDKBMXZKF?oYzmsX-+P$blqL_}8y6-ouOI5@=AIvt>k3P(hy)*=*AD&zA!o`-`sM#sbP3b8D{@9x$;3k}bT4M-5B_S6yMBR&-E^*fND#|J&}jTH+@5Hf5_BD@j9VAa7O*x;`|R(vcxol1<G$zsXGNSWdT#i$%lAJIai7E}N-rhL*OAr~5AN(&=4cyc9Hmy1JHI+Y1ZrIa8^#?ru8XownA9*&Ma91Lv|v<Q-u3Rxnjlc~|k=hDCe5%IopLY%-V7+4?&G!Gb{A~p2&Nw@XoZL5$^VSACt{_6YZlYRE(mhfw*=_AbYCfM5BhD`MNvv2AP;j*(+=lmXnEO&FiPPsX|Ue*^@g;1E^bH8=Of{Ma4vzxem3!5hBDDSOAiA0`0$nMwi`<I%TMrqbPgQ|Rih_n0fpS5pgPFJ61i6?R;+@2$At&99CwLp5$)G*&l`I1{o&KlGbPE8X4Mg9xy0vRC^knwTx5Ar1Mop%$0B0cE(?mI9T{Sb&lCac{LIPupW`DfoRbuE9~6Y5PU?}boSj-US_&FVa&f#<$Kq-GRuF23$Q%$NG9E;EfpoJ65B+eU(Pm+s@a=YByf3CGi|4~cKKo{NG2`GYuphUz4aAG`kZw$HuoeNSE8w(7R?b^5B?bQf^${}<&x`@QmZw>rD4|I3%Sv(u$D??+Nz;J%E9Z}&RXRXZiYYZd{BNO2tSgUdGIIT#ER<mD!#t-pwqL?r#%%rFo}qryZ-j7YbQ3??z<F(k9~*MRtAzUkCi`^UV!xx2q@)flqJkH?oircGi&Zm@`^?$O<*h#0ZZz(m~299hS&tL)ZSS650Lx;uC42N%-p8L*+U>If@qZY+o--hzE_+V+u%Qn=Ylzy6x)T8{AouBHmJC}kUYdmF(%9O`1TIGu>osj%M2>QI!hR8l75s15`LA%dVFOS?$_HhB`q&nxLO<x=14)oq5>eGB(nd&2L%8}L<b)l_ZkJaLEsMm@|z7$6>Dco5hi6X{;V)&(Ki=l1%seG+vGIa%U$A#UAW0Rg%CnN+=99q!Xj*sOP(rZa`tJ^R;g(;KAQFDra2IgS(5MRUJMOm3K4D3eJFMXTyDbjr=%>5@3a*`Gpo*xjq(%U7MEOlDS$U>q||Co+?PNfZg}=mKGjB9KSviA>6PRl()F$^DM0OU;C;sTG5FqTNrmEo9OP(d{g^FNA@c*V)@S7{yLSLRJ?7Rh>Jf>@sW%vsaTW-Hf5rhazHSOF^HjSFSVv=ZBB2LfB2C`mDMb4!jPVl$F`4Oh9GoyPthq-c`7AMM$m8+y1)SDcG0t0c3aP@65Tz-a}kk+lUGvf+sZy18YMG3|YQo1BT#>6P_3oP=KTW5X!UdXPQ6(7<iKiah<Y0b?)T+>{UR7^Y6mv9zN~Q!h2Dn+Mu8i9a;lJN0h>pg%SthZ^zw|iBA|HZJl91b==xt`=*aVKn__dl8TFE*>*pD*cd}@zV9)8ca1$Mae1A9DohmiRpE2LkpDGRhzc-Z7K{3X=Wkoif19qanKieQ8`Q-Q^BIr7xhsPJZRxjfOF#e&6UG7zNE!f@-K#pd?m2_s<9+(e+oAJTmoP+{^D=#w?be}4_q}&4sk7H6lzy5{d!@JgGlLX#=u%1$lSzVm{)f(xhB&wLmkG1Y-dHnJd+xpduyQE}4jP2{4pQURMn#P20cTIRpP(nqe!1+FZqDETF0c2he7)JcSu^*C&Y%j62QaepB?Y9C!^R%p9ux`p9VDSh=!`3t=TwV>%;fk16n$%OHyApKep@(^I7wvRi1}BCL|*nQwVxWZMo2YlHPMB7%i^ZhDAiahaW$!$rn(Mi-OWgvwOG=<|AozsGqo-U+j$2v_mB5fWg0Rs=$=E(<l1y4P7XrNSC1+Wx4lzPMBD21+Vq^Jt2P4#LT+DvhLC08Z%&b%VRj-6Mm4_(q);^BLQnX3HB^4l1k_K`jKxxkUQ-2|!p5yq?<T)$F{3X1C+HCenHghRo70Ds_Zp}5DolGFUACz*g_^A@vE0B!97Or)x+Vz_2m~&K5*Oi!Legt0QokhHJ@>fXm%G<JPIhfsn>onTH!DRWpo&+*KYx*T-pv3T_LDG~D8>0-1kxBF5{Bm-zH9HpXGpv3*PH}})dv(DU?Ad+q5j&#R`y)zE+2HN&8zKl|C{pT_1NEg=j6|&JNDEb80e{Kdyg=@4ih<X{I2f%p}#8kn&#HyDi{aRF6WX-tJ%CTm*_ddfC1!X?UFm_?7x{X+{%yX?rwfWv0&STtXUB$XGK2fhbU}jVQ`Ug{a6w*Ld2XTr^154#)^u{rokasJdgABCV>o;MxitXF8l|ZBQmT-sk`NpU^^)Qf*>V-w%RYX+4QgU8pv_cJQUN!N4ga4K6uirJonmrPE$6f?6c~faOhiAe1KSMyUetyn;1}{)DI=dT%_^+Nq!MBN{YRI{iMXq6vRszdV`NtYoHWj*`q=qX(Dopp-5T$^jIMt2;mSA5R-~^pZm?(`6?<Z6e8LSVZ<$iwkX-R>+2xPn=kRFM6wfSy8I&wIZ01dLWCe8DT#oRCMG7J$1V)!5+gjsRZUk-@0-bgXqME+f#N}*$CeHg4LCQ|p*>2dL<mmb>o;!xSbt@YhkST2k!}|hJyZS9;p$dO$+Ia-3R?Xd(aH|QPaw;L=SdLCsGlxtLqP=@|1|UN2V7N|tR>5fn(@ERW#>r#9BDaTkaAF9S?Mv?rqF_j(F70saYALne)RAVpJ%%INDRdXK`dI}YE|zX?Ce3!%8^OwU1j2e<aInGMu#!+B&d-btcd4fp=MWBi5goUj0i@AQXpiqK{0wisHoLP1!@`9G>-`pj0fDHlj>*yNf=o6B{okbLP502bwNCM5XH^+NRQ^KR7H(P6s<jVq-Kwl|7d1m$zoAZ6gR44c`KKt^I)m4WJ(HB&#EG$hliCFvE%vhXc8W<2TdhYqlpiXMx)WJ>_BiJo<)h%ftXMj1(l^4$AyMw>z<ZbtkzMS6rq(eEXIxlwcz4OnbLxFfufg?h+0$@P$r9|@zH2Bn&%>Ob@$=0KwRM2GmAeM5!;T<W7DJpQF$ah1+m#MOYa0zYAh>~zjHvW)U5HUUN`b_O12DVJXobYRbVN-jvA|kG~SN%40=3q0!s@+HUG1&$C~4`!|60TATq6WjI-GuT5GL&WY5vDu-G`FOhZr^)Qh9qx)ohmqywi)mX)z+EbCb;5t@gw3ZFqJI`&9RvG}meIXajJ1Y<BBi3towL$-FLLsF&^Y^q!riccmhX`&DSU8<u@2lPBovvv$Zik+=5`)r4Xr-3Ivv4RP1EjYvw>BvJMWKfDe#}v3M85)<WC_zRbQBbgmFr2nb3evYPI-Cbg<D*wW4kU$#vAH<F2WPJx7O2oej|UNOWpk}T$2z2ihS)iQBe2S1%9OGxgviwr5hPxGsHzt&-%gDPmI1w$$25x2csdfI<25=fE_gVc2r1#HUiyuRDAPn<xY5bB8g(4!k(ld)2hjvbLWC$HDZ~e!+~j7ZirQ<{34)MuZ@dmZH?gycu9F-{L44Nk_ux<@MYc{S;y{X%jl{5Uu!jYPT3F=6B}N1+HWdUME(&rws7%+KQ-&Iwx;vuu94QzP7{#7YA3_E~rlox@3@kPfBPDGNTJ6EsLtN@1BOcZ!J}eTHVHG$mbUK}6PQ(_qoM<gdIgwhTW_h-=w$n+gl5*Cr;+$X;aayn?*Ru3!V<JxQv_VkJ5*%jc&1S<8k~_&!wbdXvAeAz$Ok*NikntNTmvUegEJ%o1p%z>=$zf9jMTw(_>`}8rk4y2fh!Iiaa<GVK(4b`lMg<E2RZ#&sY-TE1c^r{*A>kskK?IpL+Hd60uuPdIX1Z%R9(ynnM?ouAG*~fK@L+)oOO>@M9Rw<pk&<iQyAc&o^F1^w$OmUt5IrzDi6hoPEsM5XXo#^A5s_gn#@JlzLfuRzuS?Ac$qZGgVKOQdVq9prBn1nI#^a(%O-k~)tW2q5u~b%-M-IKo;XLl1;+N37G9`=T-~=&K&C{?DC!{8y1A-pvNUKG~X#Rkq^k@b-AY=8S(&@a$AXqdi%+omOf!emZIH+i#O9N?vG8I@X76+sY=gExQkziLjF~&|OwXvL3&LuT{G)J7!c@g@!Kq|qeM$qDg01C8MNj4C1kZJ9SU=ix_2ErhVE629-F}g#J<*?9@4FJFn4>k=GC?pgc5{ME=MMS1U;5~|_pwMV48jD;_3IDb3vdXB$)+x>_0ss^Nvp@hG9ForC;dnHfCwiQCAGE>96U+}q#3(fylL9NoGSn!70LcIhKp+4R0D=edm^)9K(2}-6P9vcW5=RGGPw}Jxn!%M#xow9M4yU5u$&zXhhlZ-a>HcKYbw*%I^ytA^X!;U6HfcWAG}&Ju!I!jjY*uf@{nE5kwC;EnJqYuO%I+-$aF79$J~89Vs`kIVud9<HVCouS9k-RwUKNG(2Y3WK@vtc%U#D|#Kb6r$d5B3`$wCkw&7^qG2(pid8A?ss$%2Ug$){G%XnDjIQGklUcf^Q)^!C70aFi`iz=*&Ex%eg|>Zs7G0Wud*(+(;bGT7VBa1KV37ggK>-v?3jpqh8(`ZajV!A6&;Ahn!R>N#vl4`hi^Om~zH&~mhwEh$k$N1hp={u{&?^B#{d@e~_8RmF{rhhs*k!0d=)|GhVglx>8p6LdRJ(I!Ou7**G^`6-PYDSeY1ayppOk6L7clPDbG@ZI0<BgaO4ulQG?e^x0SX~~tlns)+G4qG2zPVPNxgvIQQ(C(0fcoG{~)^vfLu;ofQJ26`U3^x3*qOIbc%(<jyrC2tG<*!!E{wJOo3-D%Dyir#g(XHgEFi^I1-o2gdmBks_7yQU7k@um+`$zDA%E=^2V!qaFEY^RXJILC=lt_?}+PJCM9hB9P&pu~c)C-rQ9?B2ZrTKRR`mV`4apF*fBhiE8C7U8q#XSuvI?!P&G>EzH0qqGcH@ZQ{Ryc1j)c0*C76@IX5J8sLa5J5ThOJfGtFgJHw>oU#ac29;Spu0%WKkPwF*s`~b+v@B7WrgFrWBF`%|eoX@(Hwj{V_cjR=kfgK}9{^l^iY&{^is%)(qL}#bWV64%3VdCi9>#=}Yl$2#`pbQR#jGnzjZwd%AB0lU{!6_lsLfDOM)|Sg2x{V>eukRTMO3_(ie{3Wu{xl|u>K1Et*D{?6p!eT+W_iwi_{5>JB)U8;QBt*yO2p|HY*Ez2y$^R2aKx7A}sT?n%aqP35MPIJBBpDj0ml@D-sEd(zl6ge}c_FV0a!WOItFm9O@3GV~b#z9Vpi~I1AF#gl{toG~_*@9ms@1{hFK=gY{bFa&6sVH)Kz@uygt;msy^(-~|#F57E=0UFTtpS7?<~zD?HD}U~sr{HiBf&(`rlKXoW_UX8ttj&v7Wi7+nG!FbzUhC*>J41ukz_>aY4JvU+m!hy58Pd}Y36+|*H6f*e%m9+>xOwX6@le&=uu_+tD00$qU_<6T!j@kqkQAx|6czr`!&<cWT!u-I~ik8PpD`VsQuL*^vf$E5BTYpM2cclQUQm}oqsExps$0K_&O4i3vCD)XbV-^$0?dPZs?mpK`CyrByI8oHXW<T$1E&Ur7c;yMM2><PEY4~EVnG$+gjegiJsbmr`iv-*5JksW?BTcx)1XPuLs_snNwn2K($!lZAls1tdrLu<vzfEV!iF(G9|8UuUCp*jIk#+uRV~LlkPJ*N||7nE^*a4gvaJ8BxQtlWVKS1b_@^$hHy&Df}DkesZ8N6tM4gbWK4#v4#35WfAsm|S<q8@v0MX#<PgHwqV#Y<tkRC|%#Kj)%k^FTnozq?1z-YkvjReQ88^CcVGS&N7WRMJiL~Y`N_{!}e!$Z4r<Hs7g<Fy$EivXa?09z!?)jZje3SA|N5&%k)aC^1jwHpmTW9~ByZ@JH5rCNpUbt~XU_;8C)8A)RCRT%qqbaL*jEg`7F>ekzmYvwSQma8Yiz1086TKaEB=JxD+(iAc?45s|+v8>A{cT3kQHC_<HKX~x)Bf+Jm3|Tq4ms4L7I}h6=FFU4?^do5YI-u8&5|j>y}B8wY$wNrfu|mNRMp!XUTP_KWx8Q%Qk~g}jrK%K6mO&q5#Cy=%vP*L@6{h|j*Z42D(`e|_?72VT3rXHrmF4{e{U8G3uY?q{op(ON}XIKI6@u1?}w*%G<7z;N<N;Rnqq0UETk3W3Mj+ylZDK5l|)z*j~(WUubWPYhs{N3O2*3op8~tFf8^WKX&_5rTP}2uE$UEy^!)%QTI(fzMN)E}+C~Q#zYTOW&|1$nJ9_W=7h5w7Vd4gE2-9?51TbQN+AD0(3-+t|_uztHJT;?=X&9xA&UYn(RJ@_l(R!#b{^O;glO!W6(0h#sgpW6UBE*@iW-8poevaH`!xs_A@c~|lDws)RnX%VnsMGBR*B1*{qqGKd%(m9Ph%vdU=RP!aJwd$a%8Tx0L%XgE|2!fvu#uqsl;cbB>)d>~3fS^rw2h_;<cUMe7Lo%I9fG^TsB01m*&u+rJ>nmy$Eb(buDxz%&CoMwL_p&<_;H!tSNqESG(raTC>{X&7aynmS+4J5rP;07NU~X(XMkSfA6O2p2b+oMX`lo?bq2iNHVoWfAGnO#HD$v>q26U}6=Fxw&ujML4w81dL<6rerB8ZRW6*?dDX9rFxDBFzs-Lp=Tej}X9wXogjG*qPq?E3JN-5>2(!gLo!{#M17f=n)o%f_1RNRlk%(H$)e%Z<nhm?#ZBP!ZeB7TjXV9b0^a*s@S8A(1kLF;Jq>Eh~H9z>7Y^dP#fe_Pz}Qzxlh;MDZitquTY(1~(6TMjbTD2z|mnB5nu8#QfM@_Kp`M~Uy;hk#qm@#mwb26K*~UM7#Co}FcFv5Z9-X*^Ic&v%KN_khS>^$KKtid4ulxj)fA`btR^xC(1vN-6b}E^+zDsX!9LvgXrt{HPLi7REzc9kEmG$(Nl)-Dz#t&wnU1JFnE%^r{VttokY|n!;0|=)N+D-}y*Pu1u9&(^dbTp^emGqW`mc#WRh~wgH39g1qTGFPGAtrYsDkfd1bIW+Z>eD${$mccTltG<_6XxXfP}MEzdHoze;F9jsc@WSM*el)t$ePa`5*$C~gU2Sx7Nu@B4(w|sHJ?OrDh$X&=qJ(FF(>b8&;#+nJuRwv_m`!8e4be0X_W(tD|Ke_suZVe26m}{tVN=)4;Ge$)6zYq#9Q#`?QY<19bK06It{EzO)ng*C4Hre9f7Ni~DEIW8uVN_qx^?O_4Z?XL9=G~i;$T<4t%E^vi!z_DeygbOu?g2_81AAV1m9C9d0(>I^1@e%%3EG6#+o(;!^IAAnVpH0elxl|YY8<9gCi>K|ZKA6<#xA8(tW?rVZ4nIfUgpFJj_<U0B=4@-dU&NT!MX?Ah^8d?FOCA~iHH1(_JHiO)oHW7w^VML&ukYq|GWHFTTw2eWDd6#k72Yi`7XB%E9;)bTbgD;K~jL)ha)FF;mWPY2u+DLL+bc#B~{q$*qvL${Qi|uoKvO%8%I?a<wp&<evAzF)S|&tYrnDy)7ojcYc{1U@`n`(4jeGBlrdIdNe$8tJiMv}peYngW|>t=(uN_X@EM*Kl6}b1Z{d9tdX9}*y@%nYv2Rzs=Kt$5ypS;XU1gpEFXWglG{vPAx97$D%^?>{Ahgsz9B$c&6MseI|3cwu|EFg{311b_GLUg6M>%<!m+xRm!1UnLJQk4G6R`EGc0)+Zf`RNkCCSXB<X*m?$GbQg*x2_{`_!RJ$}zet$UwM;MPD3kf-Tq9jCz!?wkjo;lfe!)E#k+@4>C2CCmXAnLX5vdtk&`&#hN0-oX2;vcdLqZFsx$FNyf{|8n~IV_&uB!6x%3O67H;PU9!Q~oB$J8wF#{9N1iPQMs}04SG<AuS#x8iJ;$8nV(Ysyn4VvjR25C?9TWv1y6WECKK9|8SLj}JT1}|eM9-Ai$%fb0PSm!IyimBIjIjNYB)fJd5$t<_DotIOYlpYP!ZcarBEX03Y;SV+Ri@o(lVjZfz#N%9NZ{DxMg7zj+np*Kzv7?Hwgan>dW`HGtkqXP(ZUQh@=2i!*=02cd&|CPH;TDv%#&I4ya$m)1VUxs_7Eb)ZnB^SXUp^13#c_7e}X$|l(|^WtsPcbyXa=kP6>f_N^aZvcSV5bN+(Nu4>HkUOSBwQ?S$l<cHzRa`5dUvdVkndg<de<q|{@kH-z{`o~>%8yapmd*T9In1^Lp+o3#O&^cLU_7RV$`Sv-&@<yh#2L-mkhfocyqymryzfi9u1TiIv+0F(65_-FViP>qm+4qVQ$7sg@XdGP;MVEm)A1Xn)-%)+66iBt4V>&`=M;l_ip1tBPqd1;P+qxd0bl&Y5~$Upm=<fR!6NrQ*MAxa6fL_DpQ&;m{nfm%XovyV9fR{DzpE&yE#?X$CSr9X3l?n`Vza|Y`j6W%iTs%24#T!q0OH|J(J0@)iiMQQ$fdO$z$`bgn$V>-g2;0hm)JTj6Ju1l$yB?(ORzNGU6<H)e=8lrf2M=7eoO4q6lC$0?zunjV%_)t?q3<~(D8}EfYJ`QgkeM_WABGSJr!mC6$>HEkAk8+jqQ1wF(7Vj-7t&Z;qwWImle&sgX5X4fpM;ew+l@6o1{&fNb5$rJ)8YY$rVW<Qo<%rmisW{0>NK=}vxivdT<)s=x@?5K{gm-nUQM(x+I9uTl3?kcdw8ph~CQwtTE9qKX$qv^c18fDS&6(Rl_mDr#CkZ8j15KSZFzxj%Dm*224HIfeyMJF9h&{?cz{7)J0wR99NMyl0$-oxr24>|zQTFdHKCOrU=X2=~!UZvkFdJ4s!fZUXEW@K3ua(p;E?%6#vE{)iap!{Z{4jh%!nNXOgGnwcDp)FJ#Cwx`)z&N#UU)X_P$$FWQFV6~OKB0P3^_O7p~(}_Dhsp4t{L>KrSO%iJe%%&G5?YrM=|~IJ<8Mxp_jgibV3VY5(a|Gd0}pfQnXAx^0j@6`6lEuV$AA(Q@*LtXN*7(UNoqn3fMwLIDF1L94WiHvy(tP-nD0674n+zDRT$D3bn7*3AefI@PXx?G7*2O{>ZJMEDH&{dA@58Uk;K#<nTMrk}T>rs$Y-uacv`IfNq1K1ezekZ+s`>T{}^GI+e+9E>_3s2u4eH8r2Wi=GTHYh;6>VC86P{e$%rq)Cn0>3Y<^-BGZGuUQP;A$<AqictoP3*FPFbP@uUo#WY`*x`lKc<hKE!)i@Yz`x!TS3l4mE{Suf09>l&IOk~waz;9F;IvqNBDNz>2=^o%TihH~uCG1Xf#EqSvp;z%a+!BFb$JebGe|$>=ic57rm#vH0=i$sKWJlh1%<g(t{P#yF-X7^j7exyW;6%u8j$0u2O)?eeX_o=!nn&Y>Z3%piHXhtE0mWg>!$JiOLRvFnmlNmlu-|WcR=No2Y9@S25Gzerkq#7vyyx0oeH{m`A*|?)zLvmZRD#Vk$QG*hj}zdl4-CT_;s<I>9z58Zh+-<|*B3n14_NOeWb?U$OW>iB`aHeB5N4LD{^22Q^`TV#1IxoF2nfP;!+I*#DYWF1Qv`~w1~>ycicXf)F^tjhFVq=aX-)wth|(#Sbyq1bp9_l}j5wAK%y9_`#Vka4z2y+^&ry;2_3~+?R6;H$^-45WDu0}k5}k8;KvUAI#%clj00+OW38beSuspZjig|WKW7*~|nN~L?6O6MJ8>xv$8cYT3=iOyhW}3kKUKzEp?3|`6VI_hNMNHP4ur@o6`k{hSn&H*%M=qz>1bhM}5iXj;BBc65cLuJdc8bgZ74pcI13!!_(9*W^H5r2qoe|OgUaAWV1cS=nDr=;gf<=ALS+Wu|Ot}y%0%+6bDVvw}C8d-Kb&$%Q(-N0s&{(NL#R_}r4H@$`7(`2k{g(vE6=4kJoepHUmBDCT6~PqUomi-(q*-d^`|_COR3-yi@%)l2sAgoKp7eQoltSfTOqwd~xx-rvzri+Zbg(kC=ey9sDn}ih7A_Crdl&wy5Bh?qPN8WtlhIoCl84k@!u;f1O4O77vOb}}`ilhf_)+JuWM6r`=1rzS6Q|&to=&SM5I9r_>Lf2enS3hz0@$Gug7o5^c&*okCC32gsXo3>eQ*bX?gq*=j$ipq3DarafCSSFiAq+*#>1oA7yLkUt(R`oM^AbRS~<i`5F^ix2+0K#upWTS3=KU0g_rLDw;+d=b$X}UWM#bN9hik)GT~u=ZLJN#P+@`v*0^7yY{x**a6dbZKkVwi#>yQwWs%D7wal%}5|H$mQEE%GpYVmO!j9ook=uSXGRs>pgZ~iVVcc$SNUo2Mb!4cJ+Vs;zy|lwRAT;Ot^qt3uX1f5>)^!mnj;DL@enjLAf2MxdY+bf2e0^+d@vQZ@tss7cOe-OQqivn*#kC#napQN1g8kztJ|x?FryzA1oEc{V{9TlX6u*LUAIO`-Y=Lr6{2>6Kj|{;JX{((GHm0STBDv=rdI#zT6c%WADQ{t;+8ka9ijFzYRo0z5;1Srxoz>bfQ^#9+7mN>)dEqWV(T9A7jv`1C$P&RYJ?c69NWis&OX)Fnbas=Q{H|n^=4c52X%-y(!XOs}eRjfSDcU`BHmbR(eEhtfo5U8X#}Zc(5s?O}Y1_&A2e*2g*_OVNYq$Hqq1rljnOH+im;n;LM_N_0>03W#2?!D<Cc(A%Q<Ll-GW*=AIo2}fNRG=B(#)J5KW$4?_^8e#lc|x5+H%Bts6;s}tqV{VK&FxEPQ|@Kb@dG(cRp``q-fhkNBAA6zyha{lEgDVP()#HE60qmqhtX;z1y4xb;8ER9*yY7gQOx0qb|)$qQeEyjvdPta4cL?sxx@Sg2NpM#9`(Ns2L#+3>pSZL$oyTSL5Xk&JLN;Ly}6<N5Wnr9pu#IL=pBKlezh^VLF+*Q$)U4z*@VCu?#+3#6@~eje9r#dfze7GLiWiB`LzjrYLBm_Y&(b)o}r@W;&|Ztli(%9I*H6aC+0x$l(tR!Xbab;#u7Haq@qC461S{I#v;?jkrLnON8CxWB8WTcf?}As>FtP>}QybjD}@lrCpRZG8(@3X(V>Q2#W=cg#p63MO3R}*Eb?wa1WxB7a;9y@W29To?q8{A*Q1#w0X>`mkMNLp2hJg?H#BKssmP+TWN^%ho~tjeX;lG=c3iM7(nOz`*uL!EN>-G!^^&&>`S&Q+%U9q+6iZE$7fmb;Uk(0Rh}EF)L5=;%iOCnI+FNzZh=qtYi(!MW#nV`wycnG>B#seyvmpl$o6E)eXm3MqL9YGWWBerptS;3=fv&kkTr9B`5a0EuO8C2|J1bS==Ba;kD<ylqQKoRrt)*D1=qy2V4TF5O+MDM0OV&8K>z+D@rup&Jz2GJK2UdS%^lL6@R^*I!$VIBQJqoLOU_Q8N1}NIHx^DgL!FDreC)81u6HQXsmLoK#PtEo4<@YrPYAcB<c90DyKJI`+)NK6f2IFzyttaBqK=LPZb6Xq1G}>EuuQXZD9z-NRt;ThOjt5It!d;g_8Y`TNV{0tYCp}B9W1OXcVmF*%AIr@71w}jD7zFcE8+pN|D}ofcn1ZPq%z#RYDXjRUz~xztEOiqKHS+BFCC%iiq>Gd#VS}f{;ovQBgyM^FJ>WMTTakBUC!jU_SVPu*W(L1f!$wwhIrlxBikS{xmC#p)z!ZFpFr2b><02pLR8oZe#%Wa`2{d3zvE*G42=^FS)5{PABh4?hucB6#Dm=71__H8wtdOg5(N_WAUro1xvqhYkU&K=mcsn6tkwCb3nlOY)7H7tbZ!w{)F^gGE9RKkdB@m{P%$No2@6Od?=K^ff{JP@0v=FjIE4fyjar{qf@d5j0B8rBXZ9dIQ0k0#Ln~e`oMQd!;2>CY-Q561g2CTvn18E)wv~EeJ+<I98%CH5pZ-7S?yUz4flEQ(u>CTH)|SxfT$chO%(7RrnwIqB>lu0)pfs*Q@3L#wW2%b_k0p#8849I7;`Rilk$6WEygvAA{1(EwG<e-;S&oFd<WHHSt|8Pt*SL~iu40HRCFP<3t~UcK_iy@6Rw}c=GEhUOFt_+L77_<}=1c!17=j%}GYfTh$Az_;bd@cgF`?hWP}Z)_Wk(jig;QSPR!RY7;GSg1fe;u6HF=TB1K|#H95B92vM+ZBCUy>(F@jyie)4aju|!&N)!C);!QZq`B<~_E<UmLeuWil-NQ;0(S!}UyQE@qly!Z3PPU<o_CdCpz?d8*7s%l!*s@;H~jKdxkXm-Jz{w;!LMv)Hlj(bK%*()Y@wme7)BY}*sQMlVQb#lle$#&&7+(A9D38#G$Lu~L9`5Fkkji^%>GMNLg%X;xAfu#nf#SGx(6(&PLEm&Q@fHo3E9D;CZOYN+*H{LNXzgVnsvp}R8J7+XC(*QhwZx?vD*T3G+=s)<JV7RNVZ?N4~;TW#7VMi09%#|S4PKlh(F8KzKmL0K(E;Dp2EkB=&q(z9k45G7WuNL6XoSg*k+#Uqtc)#jM4UzmrX7pLnsO0QkMh_>a>j^?85`UvYyCdpZQ9<f>Y8ONv1Ffi}%}t`A<-eVi!&@;fK~+jKke5T<)bX|7-H(Eh0dGIt0U|7*O*=-b_DCjFj-v(bL7^@{3|{tc2R<~Et+Ha1@J5qAKK=nm`ZmK`;rWYHvd?@C>2U4Y+?dD(`YL%<O<xLDm=xnkM>rwdS<JSJmJR@jSuKQ^9UlTgTd!h>e3+Hh@#-e%)}(f#83^sO*yW+X+k*$`Uq+-cP0|2^*6&qL_~O2}eP(w&1@e;lk40_sTPFS<Q2;=N`b^e`+ybs{(ll_R{Fk0k1cRudV79_fopzjUAA}*nUWat@SXD6<rV=E=7F90%CXP8tIFd?}RMc7k{+e}QLx)<*Rl>0n$iIBeHH1NZ&0z$GsJ#;!5o0!?*%eUP)Id1*!8c{RK<jAPX0*&Gqb@0e9!2iO>urDT(3a>@nx2|^=q7t0%CzK*nO|cX!`?eQjTt1@j9Llt*T~=z152<@K;^c?+!UI9D`c?WI0}uu2KdEm?Itq47Fn5qCHbQyVqS$8?1>aGLews;rl<3&0z^@;UkBSO%fJh{CREmdKBV<a5L#rb*jEMu^w&#D?1(ci_?;Rkr{Z64{Z;qW3~U!Z8k?MWFwhj8ewS@!t#*6*eKsH;8gL6-;P3k?IObIcW5Y>NVRKbmBek=rjxp&8V5e^&V%^j7AviQD8YRxsOI`I8DYqEzlPx;jS!@>0EB7p9gZbNc3}kL>QgCRv$Xl*MMWx@MY&-OdW~6hMt#hWTwA_rItqah$YgBGR9ag03riT9%U#-85BuiZ7q_^Y0EKqC^#=h0YbY)ozS#R;Ui2Ie7P3kaX>x^aXiP{4-Vc@w%8kA*|Sp>f9WI|7Jmg2##8!~?ULO}?x@>dU6*3bQnc&Z4-%)^6KtyL-y6-A>PO?r(jgMhm&Cz}QT)?%z1Ic5)FFGD~sj8CnVooKk}8qewsI;DMz{>*?^FHaJ3kN10*a3OIt*cv1G*A2-*`<eT&;l{_EOh`Z*5B^N!YE>U&!-I@+$Ov3HI-eDhEj9b;b4V^pzX0U5JW7J7YsC~EEgf>k3!~K}7~H=i8GQU*9g8Nug`BdVb;v=1kHtOIj^S3wN*hlhZQVMK64dZdfhb7BIF{ZjNH9Rp{@w6)V@*Wc599wcb%5b=_IQo*v#Sr*jDS0RpaCP-AUsEp17e5oN~fnAFAZRYeLt-<L<yBhUKrGQvPuqH%*CD3uVV#ws^}Fktd0&#t~pqT7mIIj;akm{)q5$O;uX;#YubSRq{>ywx#ptp1j3+VzqSDQ6(JNu0$hWVsDSc@c(!==Kxvye15d|rz#x%AtYr=kuqwo(m#WG1F$+=+znuzMd@qtD3nCjtdVg^cbmh1huaiB#!1SsQ=!PQFBQunq#OBC;AXRpkHN+9o8cMy?il`T-bx5p#ha@;x!Ubb~Qqb%79$ok*^ek$^X#4m@!>T16Wwpqr3jmHv@z}0b=nSPTw?+B(M8xHAeCpHFQOp}8Yo%m{!@`kf94d#nu#6;b3P<+uc10=9s=r&cyxmZsV=s5^X{CAY+gDWMMx;eEa-x(HJA(14_+m%;aBBdpgXdbMET><~34ODwF#yr4hEfe01Nwe?8zfTz#RjO&P*gd_xE|JEa_>Y!96qFTYEki7DPhJ;`zx~ZhT6jm>A2^4FxBTcd2ISy>{ETx{#gwTV%?z;98>r0gm!Y9*^?YiQ`MfiFYAwcIKq$%dB!G;wT{t?R}dw)Lk=rBQ$xW)<0=8}dev-7uym$3aw-cw1I!$7t9CnIJJ<9a3BIqVPK8rvBRAd<WdV~xfaYQ9%y6v^p<sel(6ImoM@pqQy`ecMyZt^YztAtsu6z&Ukw-v^k(MQ#8a1fZEK&aifu0Yh{V!wD6Y~E#p&5+cUypNa%1x3@m(Jl1=NHe}^a*8tkS}5Oh4_Ku9{pzEc(XekaG?6`h5J_WlPWhDr45Cx#o8sUUUtjE?oAh%a{VXcBW}2fVQ3H?(i7YJME)G319a*XF7|B*u<LD;vo?%ZT!Q2Fy{(F~kW|5=C;lLq%!S{4J4dtWsIM>2UQv0~_EQ;Z8%dpSVmo{IF1*g{!AGIx>^nY<25d$qnYlhlJaEJvk=%<5;wNuLAuoWC8egQZS#$~QM8<(;^H%i0gk}rKmF6^)d`^v;c!2mW#nZpL>(>2C$1&gclpIb?{O6IQ?eV^R`ly99urY;Q0C<-9Q*!G%mtKC{!%#*#O`14Q|0%KopqQW4pJk=8Ij|WLK;L|WAmL&w(C<y>(CE6D{O~UYtGSGo>p~Om-6mIhJ&3`9RV2S_G<2peH;;Z3h5SF~owDkP-mrvduLLWQ46Qxkf+G|L2c2|*TH~IDq)Y;E2vZ(mBUilh3~dg8j;P1L&y@OEky)A`3{2pO%hYW$nt7vuGH+NWJeG7lg_OJjKV_(b5pIAH&4vOl1G-SpY}rIZ9V**#MtPTna=Mw@LHDgX^7Xr3+m)F98E2$`QLzHj!@tMwZh5)*_1ZyU*5^_yk)aZoT8|C|8jwD?3Q#tB&S1?G(N-~)kzbfF*m{~p<*%A3{Qa8>yHNL&cJ}ugPBCm4TfNjZp-4sV!AJFNhIT->j?3rvf-UCDITzz!LRB)QbR?wfp*epbi{`e{StwS^S09g)rhI|fPZiGDb(FORoP<vrS$_tswv#x(aE?!l^bKpI{mz+#p1UpnXVBXU@z8!J6XSU?y8Dn~WO#D8xQqJ}6qjD2FO*gSx%eo;PnSDyvXgB83HY$yeBBqB65+?j(J_)P1fw$4x`<kKbPc=zyU%?d$GANQl++X+yjBTw&}>N|5<?PxE6=wj{AE;tc2V)Ra2dR6|Jo^UR*-pE*szX!sQ|%BfwsnX{BIWnM37*|Q5ZYzFDuQrbU>zhX;=c&Zx%4R89r}8p`rlnT7sulY|xVQr`WfB->h(P9&)!|BrsFJ0(~S#?>E(aD{lE$nt;Lh&Op<+Oz_+lfM&d!L@K3ri3(A*uKDB~4xXcS%q%2Wu?W;RLprL<e_cQ{w^zaXAi1(6eTIWVOy+C)##%W$045Ei04Ia^s0xKZ_a&)9b?U1qriauJK{)zi9VX;*Q~%31d2KdbFflMe{payByLb&YxJ>+C=J^&1xK~crDGvEC!`Xd$n1*!<{-Q)91YW{Q#0*&0t8v5mIM8kfSOg|dwjQ>U*<~x%_6mUpN*F#|e>nWabm4H<P%aTmgId2;LXm>^=1)tK#P_6g+MKDeuPXK8Tp5P}qz!9fcn9!-QJn+x+ms90C$MmjTx}Zc)byXxx6_FyXIKDTLd|{0v1OP$lRA1*cuCk){poLOj}Y^@%*<Zk*{DJ?j~w?wNR*;Jfzv}hpe2n`Sr<_Vx4afghdqnLn`pkK(I~EL2$$_5e4m?~(T>Kp9Dxs(KQS=~Jd;X(!AgP&iJbww#hfCLV2Zj8q;dq4rswk{(lR<g%Ga|Nv*eJua!j})z^~s@f<4^KN$D>gqBN*3J>lb3e8o&2hb;g@UfZMt0ZO8VK@t3qy&HO;YbfdG_VogyOydu1fo%Em=j7&9dr@YZona(Qk@6={C)+y2RW=NZ0*5yQ8Nr`Uw+UsxlFG)SZJDWh_di(V$Bb;E*Z%bmbFVzn>M19UuYZYp$l*4)kFwDe05p`59jD5%G9c&mx=?Jbw!IWec03k;TCl50cbE2ww!_RwhiQAxxF9z5r$9N4I3z?cC^~Sr3>uUk(0m^!EPsJ-PR>jXgwu>_c?W);Cze)Wre74eIpq^ii%Ij?Ok#3Iu_c)RejAHH)Jn=6M95Eo^4}BC0QoBII%MAU5ed+pN(SLWgaXRp&mI^-&q23c-5ao+H%jsKeh>gE!81ASWN*6|{CP@#s5Evau)2_8Jr(Bdh`|QF>NH$3uT`&ZEwXY-Se=%%QM*$llb4T=I)-HDWs7kgs4@SQu8mv<9sbX0k;>-^IRMxjNx(dwTtW3Ioom8&BEUE>CiAmZrB_!7zeZb<5g``DbWU3E8X=W{bCW>6F-x?EM<8R`R9*G1hGZghS5jG#a0;BL)wnwGn3Iy^j5rfL$F&xwShNgZZSDFgrPKf1O6AjucJf;&+x`Lxi&Oz^PH?~W0*c)Rd%8FhC33G%J~_i@*bWpBWJduGpMFekb2cgZIw}GQXa=0F#Y`Q2GLl7!;MG#Hd3to?I7jif{pBC(-H?9G#**+i7X?ITA$a}2RHvY!p)_z_y`xx&dpMeRa}lhS(x!|T75V-m<&3DsHLiB5=A_m=pYo|Nl8s>xBAd@jmMwQ|#|{5P$pGd2`Q1U<A)tz?0snwBDARyv?xD?PyIt3v4O|xm(;qEG2){Zi{W3y@q8Z1JnN7<VXx3d`(|YERl5Xqgylsz`map5azQI-)n(A>uE%C#>d|UHmTTFMhwKAMr?Ukdfe#DHdi?XB^zjnUX;fPK)*GbO2jC<Pp5^=FyM#brVh5<L@DZgl;)M%hP$tA8rwx!*WPRYbM(4R>=aw^_XcnqGp9qh1ZfhuQag%%P}>zj|wUF-lxSQM1<54K6q_U6ZQ8Csx`5n5p6X9T_VnK?9cT3><KkcMF#k%MzfP#$?pV-(*dZlL!?d>UjgxPRYKe6wI7^(gm{x<xTZIM%>x)6pq<^+jX(t6oYrOA6X{5XEBaY3Fh?ja|esa->JsaVucrFY|3EnrEI0zw^PgoPFbPm^m4g)Sw^(^PsK36U5RdA~3ULx@xu;VSLoQkm@6XqAL5YPjs|>`c<9Vf*E%evY=m(;K2ny5w5C1Q%gh`&<#8p1bo7F)sAejoK3f49UUY1Tw0Iy0MI7^BvwrC?$X&>mv_>Whuy#)I$9uXU7E3kJ>adjuM1OMBW53Sn+h-la5VN|jj-on#n4VvFOrq)!^ISWMz}dS+bTI>a#Vqww0i*O12V_Ab`Nf|#8WKa@Q2BAhWigoZL?vN@?|7=dLHNMHgRJ0r|ajH@W8v!EHd<b2E%REjc><6V|m=h_X}WW9TNMX4tLCvR;~Euc%o|*OD*j}R3cN1SF3$3?o$GwzA7;zGF97UQs5@k%dvuwl|<du30UxxtnXWg?9v?j1(tkoi#onr=@Knsu4*XVY~*HuO(Q){yT)$goq>!v@vJ#7tf7*4&P(^^c)n4lH=y!zZsx)+0v@`^BZfAFx{}$lCIeb<>m~VuyDv6y@hFEG-soCDL85MeFB;0aiox9{?RQPP8g+U4O-GXIf%Q{OAKF2nNF}04Cr?t7pXAoWIbirUGZFQAzOw(yeuf9U+i7nDdx6t><iZ{WzFLyU*9plA0OG)07g@tF#463u|0t1vlM$42NnF2JtkoZfBDLH&Nl)H1KY|FBjZUCd7l3s55z?{^j;q`})uXsCc?Wh=s^KezMn>JEZyqS}yi{?)jYs<~E8uugCVcuw|3|k(>*|xIQfrAD9c8phDCn~gVDUaCpf>yatcMNC0T9%Om!>12K}7FDg2vFWD7vKw>aZYz3&f}k>y7<vHtHP_Aw0FS`y9EMsj3&28kdb+NV}#@ZVPPv5OM^BhCRzJy4M@FaZhi-YtAZ8GYK2bqy2q9S&p;*s(Cv>&mQd)Q`zsI+HXH<x19eX62t0@4N9W2=Ut*9tG_FoWd(W-vr=?5Wfh4!$|~oGt*n%7dpg<zKK)+a#{P`%>U<IYg%H?a&OXQ5fU@naixAkvSP0XMMjY7<jmt-hE(5*qs8y$RJkv#|q*kqH``OZ_I%9xM>|m2n0f|%CMZ9w=2NC%>*@<8JSL3p<nzQt{fDOO#+iE2X?3q3irRtJiQ1ty7iL|jlQyMq9nc<q11d-iB`S5MIQ%a$hdqAC7#OA!s<(kvfh1Bb?@Sox?z-a_T@3fW-&9K<vK2)p@z+$LN&(cv7f-+bUgS~s^!>VnzB7p@z5g}FQY9kKvLKTJ1J8SN0N(n&JXrElVCv2{E|F#M)!OwQ*fr&_rwS1u#fXx6pTF_@eifX8^4)~8kP);Zm!twoJ)D4@0;PsAw6JekfMNiOZh6&gHB-t2bMrU@_-glxXHNR#lxRJ3`OJJW=u%VcdXl<W8AFtI$0L{{KH^}zpgCO%_<uu+ro8@sR)tenM!H$zi3svMRqyVHRL=x2;1%yc2E~6T!`|8-#)UE^<xWQmdG<@^NpL__e7IiP<d_NJWR?NO=Ne&UloyrsP>+5Br8He{+Za#sje3et@13K!xLwPp{<dV_H2OrEZvo7-+(=g;n2aTdNVdT>$C0&5sN>pDEDrrH2dja4eVFS=?Ng!tM`uM?m0V@YRH50l=+gnq`7qG%Dc+1$j(^A=DYTZ(^c5<@>?BKYuhDBKiZ;sb?^{YK@9e=;#0i_V6wjL*gK{47>jsMZaOM>A84he{3p;anr(YxFh;;?lR+axRjgefJm-=;2jTk5r=pU}GtSj(HK1jBG<&W7a6zIgKs6K#J$?6zH3+W^-I`U}*om<ZQv-&=yMZe}2u>CJl3&Q~n#mYHE`Zv+5)uESwOlNEn`o+jkTgiba<l})YaEQ0>q1?>#|7qR9@qKlYb$T*-=R!7$7T`bnhk*-e8hY{Rh9jM7UvqDP_5P0rn9sMTc1#{t`6xubO%VO>-7s(>Pn;>3D7-MHHY?weTI4w9INJ8u$pL8(X63+1hwcz9s<`J~S4{h<fpi*mPwM4VCVcW0_h;c^i*1eNix+YU7V*uBW@+}~>Bpw^VIuZT)9q~ZO$?Nu87BG3g+kW>n-HV5ciB7d2=7`*%!~4qzN%|o<K3zH|bqmfz=eb09gIZh|%h#&^UAe`9V%L#Ki{uyCzNA}Ani+Np00d3nf&$cb(|<Jlmy5N9-vC@V=Zom=wqVYIB~K8*XB1+?jhsD>z+qWkDe3NSi>ZlAfdgVMyU7ewWQcsnU}a9BPb@hxF^FP!!bwEW%fFn821pCVXEVH~?y<43AX4}r>1-=dG3(Zlrc;WYhrnaSdHj@mK<HwkBrCLDmcNLoNcvqz&DLWfn>_7L4TYw@PE~m?ypwI!A6MC%^kkJ)6Nc8ca_c5R?5G_>rK!~O%8-MQ%M!f+1L->H?=I2Bi}s<sMq0qqGu2=dZF`BVH4&#jp!U0S6M;k!<Yztg(x{%_lf}7z#e2PDDW$^_45gpO6Lyzxr<~q!-qm>{kk9}Y^&$VmU9Xd+zh~1<wEU}o^wvZumV9rL4Go661|lGp6^%kqD{?au&cqlRGEQc`YALK>HZ>rH5fAt%z%8B^*1BW1aI6FpvGIPBI_ypx*{A@lg2KxCBcKR(B+msR&C2VtZy;K|TZ;sRI4-tQEty}_=}@T}x>Nh{SGLD4KG5K7?=fZ=(Xsx}=oOAwM$X&vLtOxbV-iv1b|L}wkkVU$eE12g%VcepoNSShAfGT%o1k&YPCbR4M2yBAEs;PpN&whcXDoZ~{7%}frW9%jsM&J`Po|o~F*$<^?*7CSF?-9mI;r{-)VDS=v)0gDt2+>xokf$*zm$&iSG5I<HeCZMvh?-*8S8`(5vm4v1Y~jWC*bH?nX6CKBJ=uJ1rLx0KlwGGR_<$!L1$7p{H6)}PMS?M^!JrSr#?hM0c@-xy%7yR<`fFJK3<rUnDetfy#GDu@(tx7%Y(8Avrg`=PqQ&W7+X5wMTb6rDpY?V{S;8*`&gZdP<C=b=%eWnaGxX)<i;pjHQZK7V1j&A3qZrnBzOTS=agu=8fQY*V5L1?4El3k%^{o<51?KAF&iMH&vgy<G@h8-d@i)`;+~n*+{~yqoB`{dNFW^^ukVMyG-~Y#?HQY;b6kF)t{!ts0Lhv@2r!#3g>&1Lq&F+#cJ1U3MegffS~M{x=Q`2^`BZ@{IelaxzK^7a*6uX_x(L{;Icq|yRoRksSx|1tH7y*bU6nK5C_ShUqG0R~4ww1`9|xONA8na{@>&+<Rezc<9kW+%*k{jga*7DePtJc_nR8>+{W9mGCjk`fO1;Cj`_&~9C_DCQO9uB$ESLjTR6@d&XdT8e&kwfF<Nl3JZTw_V5E8$dOu{7~DiKL(?ht?lSSZx^ShdO$4bR_7;Fg5bz||pc6iMG$R8UH<4^qT}Koxx{QN?Qs6z`W&TCBW-YITW&8r6fs1sGT@hMZ;)B3+A`&+CE(F*h1gH$~_`Nv3a7(ck2s#X_igUvV!GTX`swmT`@jJ}M^Ca0%2Vo2#+M0whF_EiJx;gOY_OKCLp0F91l9<xE&duJm3keiZ*LQk@-O&0g*bH-RxCQf`q1-b~r7oP%D8H_`a+tnV@Qx{uI7$o6YDI+dvwoOTCq{{HlF{O*&K^qpd1NnVK%f5dD-H<41RAYehX1^^S0%7@(HCPDV6Gci55S**hV6Qia(;F{vU4M7AzT#jI0-@^dxoz`<O+U~t+KG#o&xhJjoU>O&kQ6P$>u%dmT3W2(uoK1D4P|{|*FuT2|lafa*cgL*+8yC6>vtw#8D$Lb#(%Vt)*l#Tcq9&{xQZ1NOctQ|w5&zb<L<v0*=92gIH>mS@g|U*^sqWz`-rs$a+h3B|CA0X63VxB-@5(S!Sf_Udvyt_EAmRtNdZ%xaI0i+zb5FZ4n@&AAQv9)x8%=4vFAx=8j?k&1+&4xA-NCtYj!ws?CkT*{#j<Q0x{`wDI361m9~#r1_Y*i%9K!IYIZr2bf5MrR)#IBK>{F*(Fd-JIdPJx(8Z3`NU-?Z;8OYgPd9#)+zE=rfr5vlBa0C-%w$uU;eR@MD@c;5j?i;%Gm=WjykjGn=^ti}kx7<PaBcpuNIrRy+@*W6IUn{J&f(5V}5R`~2e6_H`I6KW>=nNd!7!PR`@g0mPdS4Ffd8RmP$9$w(WHUY9P4^SX@WcFMqg!+!3zT>P(pX64R5Z0piL}p8h5m|6R?6bL%LtzW@!sQbgceJ6fhW;ft&P4{$&>1=;xd<*q3m?fj>#qhM2TwhXww-5yEw7*p2=W%^88xruShCU1GdFb`Yr~8wKG(yW0Rm7hIw)IL?sSP%+MG!?;le@ON2ieXIlzKe%6{Q0f8i^qAASxq_r{x5r6W2olu}nKxiv)Z|`P?))Z^g;)bQf7}1@IsiW@D?Y=F<>}Mkk4`obn|B`_8!V!W2YXK`sl695upXfQLJ|3D|#R$)PkD~PaU`g*4QS1|pquFkWm|IFY-Bf56?;mDG7G8g?S%BzO1e}ZF&rsvUQ2|gtlVV4!POjNeK;~AJ2CwvNQ<R3Q1<KYX7>r!0DP$R~pzui#>V(HBquyl@Sk;8^b>J)_t}k<pWBoM#A~xIf#RKU{WD^(C8SB2tYbU((c^5=0C<2mPwDy;z_J+XwWO9+k7?qtN|BE>slk5Fs^?tAi`KG+c!{6|b(F%lpKbPcEXCyrgomv53I6(MHi14L`i_(hM^ZGt8os7zdp;luW)c?=f^8QdYw&jL`?@par19z(0wx(EE*pXW_Dl_=7ar2{<%T|U~$;$%s(5|&ON^tW75fM5O<wntTe%OHyFZ{w6%EDB3Gj%QF0LCK(S|>EU(`Jp+dkO$L7N~2uT$PPGZCIFgcLMH;J^mp1=5|Zxq<tTO4Qw!<cJ*DFsC|~DwV<dCdp?y1fl4v0iCvS0Kj;3Gzgm}b#M>~DA}tgV;>>+BKBTBti(OK;3ddPWBM+iyK_uE)zPjJ<{M6qlH`W6;_j9!|c$^vPdYeI2Vfk^uR9`c&{h;fU<2%{|)e64G9&sb=Pe^GqjzxBjPl3f;5biA4EWIq<LcAu5D5OL}yud9`9g>;Uf`FM(@MOZmt|J+is&A06=p|chi}mx5v3BoQ1%oIIFJ1&|)M}EFiTyd`n<I2u5gL%lc&$ro4-|!3@A`SC%BVreLgb9bLD74i2X$)GQ$4)$=%E6T2w^Pvh4`{^<bo907d&Z;25mOzAHVL5uVX0+?h|`{hNPlHcY)dKlf-#bPq?{s+ir~)tr>a!4=445RVkZ;21TQBIdN<C<R3UDRq{mlse_<Yt+r@<6?24-VCr}GjmuHik`v2a9ao))a6TUuanb!s$GbpLTQEQ-Pp8~N-j+<bynV<&gl#ox+G?d0gOWIPjzxfsVR)8U6jewhX`iRMH00Fa9#4BE|1#O`CkTz6!*csJ=9+IU*75+K(Cdcdw&H5c!Fc{k^QW4IKp!j38_m;pq6)C{kU}n#aNnr@Va>iy)%X8@U_yitiK!BkV;+GzbYo-3yJjXWPtU9=<N(Ea283q+ENV7Ot?yd_xKLs4bZo{fl8lPVVVbB~-G9Bbry0YJ3<h$qkuG{o4^M?tGMSMg(k}Ig!LY!b^8~6lSK`FEq>;Bg-Uw096#+S@Gem-zJxY5k*(byyDp}hOB~O8G0J93jntNFY;t|rp_F((jfrl_clUM7#`P|pWV$E`>LaO@80Q|_J4um*oEN~o@=z78lFdJ+fmz8wuMWc{UGKCV=i*i|zRja^tA>qZ^1YTv~_i3UO!CM7QqiYIgu>1Cp|A(L$G3iIM_LkHlWA_>r#S+c4ERO%z)6;C5B4>=r6J>+taEw(`zaUy2@2HW+8WHqS#2R0V(+Rq;X?g$qdoY6(ncWR0?vG+cu@qrKc<59_@j-?4{ThlcXpfU8!kvEJ&RRRZ_5P+qQSNVpfVTtYmP@QtvMcv8A&LJ*PFGGF3{P()JL=P_>3%a2w;QYGj5x;_kk{2cygx+CV8~9ukV47LnOz1V4}g!jNk$jIN(l-WhBDNB9!O0Rtm(6;ByE7=oCS^1=yRE~|L9sJTLFHpxe`cnP^_3HeOuFswsjZy)g^~^oEeY&>C_O^+4U?Q^@@mN&e_P&pJ6+8hZeJJZAYZJ=eFKb`48<#;-Mp>NCax(L6|az=<YgdWE<zK0@3g&{pZ_<#^|)jFdZo~Fr4QcIl0*%-sq*02WJQ%<p)dC-QwbCKc&;^_mP$jENSO?%pf$wz)YNqRf$lQD?B!?$6^I4Futn=e!3`ISZU<=3OQ@G*s_MJ5cXUTyJltAz{NUVl#jIfsEi~Fmvm&dOfj?l8YOUZeUissQ>5~Zg9g5j3MZ@CmAz%z8Tx@{<0u$2IssDjVZYwLd*tL%c=Tl#r@IWuP^v?zOPM4oy6fe+c;@L?B$s_5G{PqV<6@MWtU_4*e2TDej|DEdDg%1fq+jPEi%h)*PtX`${FZLkPo1yU$;-1EhrJJt3t_RJ?<H{f&~tY)gzaMIUTrh>#IK~njpN4!Vs3`_FLdCy6D~g7(#b%DKB03dJBFHCao?QW5l^z$*#P=U$Ryq4{>BmLB?EeK9Q-MjLQ?tp3Ro&B^&7)MpM$QBhkAx7?%#*oy8gj11q)&a<)$3UWkllh17Ig|&NZSP56P|-@e6nHY{ThHqCN#xEC(chEI3;lZ|<@b^f&PKMr+lQnu5}FIOUoCfS{{ZS_lIqY4_#XlV7Dn4pef%R`MfNq^l!lLJXs;@qdg<|N0$-1(yr)On(TT3HtAoN*$p{MuuMa!3XZMXVJY}GX!Ml&4h`Ka%c23jzKtnEGx!<%Q-24_HtPI%YZ7r_nHMGq3JUjV)(|>YVyMwj*?#gG#k%YG>F%Wr`+R4iGbDnqvF5?mBGD<qqjIf4djvzM1Ts*Atp_cIH~sXNySMG3m7FBxcy6_W&aI^#3NrWITj~U*d$2cO~zR`!=w}4)7XH^1OMs7I>Vt6!VA5+qQ+Zs_+M^f(@Y}*;os!f(aeHiSlW#d%p#TRybeMov?C_hmJ=o~$=j#W4AHlh<7>0d^^~D{RQXrTY~u-XY_qC&RyA1w+7EHnz|vI%yPLVxrqp%>K;!%2b3S&O(p=$@=lVC-6miNo+C&!jb&=EB^c-sit_1fxz1NAVADOI_!lNg-8FcL88jGwh@7-W_V#X8{h8tC;=+!i3FoNw7r!H=yNp&!MyUWP|?7sf7pzvPoskWC_FuCk&#eEL*0!!MO-vSL+(<l#plupr@1X&iKx{+04IQ>$<O&26ctk>Zw+W4z8^Q`l8A6j>a&?*I3e$qg|D#BFgRNc{7z~R#6sO~$b?B;#bvTQFfq_fq;c*52BWoJ^0$IsWdrv!!-sw&G>Aq@uK_4$Zg;vyMrWG;6gSXoAe!mYB!yy@hcxXxQDkai{kNBFN5xoW;`?SEeY=Ope~D;ytaT@sXl!iIvBNTQtTyv|cK-nb<~9<hd6jT(F6HoOP4DsKQKLDB4NfXG0}#|LN0UJbJzBAQIdIZf`)R=x2$oubBS*a~1FOf}D=jol;+5V#8%6>R&so*jl|H{)_i9OT$vL3jqDF{}>(HUIzlvIe#{7R7o>$U7#jVo@-J&lU7BjL&7mI}&sakb(c4VqYpAXd5hgS$fILAof}(dx8uy`$*{OMCE!Qyj@`!oHTMM+h7=$$$F#G&*?!6f8r##CQl=ugM8Crrzt~#+qS+N&?urV@qiBXHllyJm!z=oH#H$Vm%@Xs%|ns#(E0{+wX5NYdQ!ld^`D}-YX@X?POz3-vDGD(Qd}*PITN-vSq`!IN=&~?43BMVqh|rxAY)^tt726`pdNm*QL$9cvRWW8cmZk{ZFPo);?hGZJNayRpMu+}VR>$xZMFKDtrecXA%KhXo3<`y)U!F^EreXuhC)F4=M1HRI$ioi(oe9Xn20Kjdd-mzU+~fW5gEN*KJbDxe#@8U3V$=R!2Sm?DQ(=GFm^|MUIgEdbCgOTiaQ}*u9bSiFvM_KB|AV-`D*Zp-`-Vez(axPK1<&v!EsF|B!&Qv0?W5Es55HZJeiPNutq7Ur@5KyV6VTDXy1h!x_DcPqWgz4b4!Ovz-@7}?o>dooy93!dx&*_56D4o7t|9Uva$DW3hTuc8Q4wxA^9fY?msen^{DClzZ&o488>I~$h|cN!=ej>7!=SpYB|v`Z+3neB75YcvIb6$3o<NtH}pw2!%X#OXWFs&NPfCoC^B!9lWGZBD}&D`Z;%gpGpnjw4jd$h+Zt^(-4FMwFeA&b1ibPp>%ieQ(a6Pm&;#hM44^<H#74YqZBMtG)UhI@t2y}0Bg9xvf2gy)PJl@dIn9yTnAmIqBx9O&LAXa-K#!p~N1`J!I*ECa>Pzf`IWzI)VDA|-bUzeHOf&{Uc`yV{@R6zo5WeyZ+8AJCc=AZ1<tbKHsXgD&Ofhl5>}wvH-ZFLxO)~r?>3$!>(R+$tC+kYirzlI;)9XK(YZUnFl()FfhyZy|=>tXw_JfWGt`srI@xaN#Q4NmvGJb57IuC2oAjCcT46PmMk&L%Z>InLzG?+t};{V&l`h;s#u~VN@8p`v=U?r!|<08rt?Z(=Hc#q!G)3S~ZV}{)yxcoq)DI4AbH=^yQzRwC57fu)@`T@p4AtjEYsLaPo?~`FvXP(Gm*FdE;%e>#@sCwzTm23npR+XK)C`gEc<gH<$-<AM#2`R-?5Q|tvth2FG&DtMzXj&m+&IHtJ^@(EFUIS(OjG)=SgF|C&%WPsU<#SwcXPp`Q#hA$$%wQ~xl1wU+Y_8Lt+d7RfZsL)vvdqmgfL#0vK}2(hH|93=Xy!u05PS!!yuDPDfKrkJN6B#(UFjk{fU!M`)UA&^?))7e9bFxWGQ_S<re^c^zGXrEVr^S7B%?B6DdrwljBC%)vSK|Kig9l@tCB;)1E(5*%AAaIhuu!0_75_nRfq5jt|^n7FU;LQnix{GHTa2UfrIBP3p(mP9-MFxF(&wJF{D6CD32*y307InU(S~~<8~5U2B;>Z_KU$D6helEeB|zrA%-id+?0Z?%HNw-I6;$XNDc1Mmo3xEL4M-i*ccfP+0v=$w^H_kn})UvQD-mrlt+X$Kjqod)O%j(I&uY87YOa$x$r&Lw&F@XC6o}0JE~{3fty`e&85^8RI(lx>&_uf9nSHB{6<H&0~?e+EYREmDn^5Ntv-kIaOJc^hEVx{f6`z*x9)hqo3>~$ZX=Iz3O>ftEFBDBps2NYVrJwmmyF&{$hp6sQ<?QuhgW7`Z6v@gec)zUiLUopg4+p%>0|Ch%c`k1YGOSVFbv^B5#uqWI-S4Qujz3&*oXsWk&pDXJO~-w!M~NZycIcCiR|<Z!-<}(Wg~LCP#}V?h?XYqaM3T{u%L`%S40tb0c>?bqxq(p>i{XCLn?H5U}~qZ!%q2I+W&tL>d)rI3PYJ;K0KoNkcMW|b3_WhH!848(e(INqdqc0Nx%&V7-Su}XSHjaYHaL_T>hriyZz9e5s3m2o*Q>T*`Q<DCTlAK<!9r-Mi0*(ezPG1P^tt{C?-cvm$&VT<6RU`cw|+y#<s8<&SXBd-K4B-+Z-T0-XEJJf=@sZluaYx@U|0tlB@dzzESpPk#^3IRv#cL;R?gu$%tbjp2RHo{9obpB>X%@iosZFvpPy0?^17m{E=5TAw#cwaIH1~n5yG?Y}<gJRujZi_njf4T(PHM?()y6dFxr5&uWZO_)BykCU|Rk$#puVxTjBBAI0}3Zg^C@JQyUi<YuPt4BRi!^B)p;ZN~Pn5r=ckNa@XHagf+ks$y8`2D!b<vCKrd9}3Lk0tmYXHPf}$Qq+4)b{_M6=v}RxcBAKuo~G^WWKFt`f^u{tCl`JtQ7oe)>>e}Li?M(0w%^8gz`*)zKe7ekR6gy0<)MO+OBzdQr40K=hqZ;P^{s%9NejaSum%P;a49x9Uh#p#A}+mqoVCfIS7}++_lzrZ0}jS>ypNIV(a2t_(8K@YInc16dk<cm^AsX@*A9xCiPmMo<58PFH2!=;xk15OD}tVRFgT44=|N^KK*ES{)K(~a!wx^<DW8d|=F!0O079?>qq6bj4XJb^A6<`zd2|75v&;_<n>$I<>`3Fy+0czEU<=do`?JhdRtRxg__~Lc8&O{GFA=JY6#i_D@e=j;wF5qLTz7=l`l+6D*X85eiK|u^$!Q@8(kwgYj9&&2?!O>^<U$?;U1hLVY<VN~*sOhqp($Y`7ls$1-9^iv+#!oC+<vhKA)@aB_tHau1EIp8%>nW8LS;!tS^KL_mV{;#F>?-my1B8blrEgStIJbjOC1T*NWwE|AE517O8-LMYj;arcpI!an2>C{*z+6;cWV(Lj?FFz$W{+9>+fti)n7MDJoFmw&HZq=nG4fso@Bt{#UJy<o>T;X9cys@PjR}UVS4+u<=S@gqA-m*h#6HhOORHRIqV0bm|_P}A}9iKJU*oM@#!~tb_*ULt4@_QUC8&fXi~v4Gm|V$`&ENRz$u0=(qsY4rS>IUG@nQNnb#_Cj5$HcxO152coE#e7g>`^w$wio!&w<paiHkttRDL>4$m$HUht-!^Q@RlWPysx84=;UbfW<I(sQ`5i?li!Rftt1Cc^+C*>-6Sp;dWAj5i70;uj?Y!w#(m)lO5$g_<Ksl*`F<8>mIkVhwMjFM8`7HYX+W+uHY0O4NQ9;^H8e%}PsZwQq4JHC?JMMry2ds7>#10V}aHxrB)$#Wkm68U$kBuj}-+n?u2}8X60H>)hG@R-p_qRH+~z&$dD{WOHV;<vfJ8*;p3T<r8dG-B0@<Zu)Nb@rn_B24u!D0Y`j$GMBJC(o1m|tmG}Q*b%2F$I5{L#jLF4#1NB}iZzf$oPZCA>_aqql9aIsE18UOiyiQIu#**2E`!E3WKnkF_U~scl*IjD<uxc#rU7NDW+NXTI9vERw!rU0lTs%2t`mnQ%?;lL^z3@dzSpPhDY0<AEWK{W<xDvJ!pD0@nbzK4L}fJjv_OXP<!J8nFlFT%WGrLPZ2YOzlG0v$o5f(Xp-CrTf5TM#lkms=USX5OJ`Rb1+izilAy7*8IEFFhn4vJ$?QH#rx`dl$9uVZ>nZs-27AS|VYN=2zvo^167*`!DGK)yUQq^kJr(5w<%I?72WB>M(<0pr$M_qhlNkGkZUU&G>D*wLWT)5kZ?`G^-YyIZ70OE+_z8sY#MoPRx=cQa3(-QdXO0RS3YqAc2Ec%O<89BH#1p`e<bF%<xn^kxj{&nQ0l*DdzX;aK*=4Gg}Kkc%MG`jWu;ItIz*_~q$L7#HDLDlzqMeXRkE#-ev&TGz>RJ%K{QPi{6<v`0`{uP=~Q(Cpu)p6|gd+VU0tVU&1(cif3htB&|uMDYUTR}o{4he~I?<p{P)GHrsgzpI+LU9*4L$4NyQ??^F(?zC#Lg|4(cy{~8cr+4PqDsqo46XKAa1(#k?z^{i4zrAJA|ensZ`2>S>HwOzyAjZF>#Q{Ne#JYlP)y=29)DT%)Q317NH&G>Go?~op%k-a5XngrOu6~@&iUiS-S}#2_qze+3|EV$j2AJ&doJ_J?s-m=4tSK`Ts>g?tcdT5UWU0LxKf9te$I99FNaVo6td(h6_zUUP6#&37&VdkU*|6v^}`?7^DGai#`yk&Crh<kw0eshaHrCx%&{Gua}|~J9=?o~VT;#B+<9h%9-@TK*|PlG-$xkhm;wRjs-@hJ;Be!$Kc2{|&GkV`-gec2`yu?vV<|Yqrout1a*X*Ha4wFz?8p)6Rr^gcd?>?OMfbtL#GD5y>*@OEfb|ZnF|iIGh`|aa<l-7NuN;X^4Snl>GSzmWfPuGbKDavljNo-g0_Un9e@Y8GNaZ2#NH&k4iz0ei@N^c$G<h;2OzrR}YrlSyzR;AJQ~0vI0L!d8JtY0x1`ncU!@*;^>Y_{!`Vz;?*#`}iw@p8(mA8xS%-qJrBfvWae?dGMe8H&17$B9lRaOzxe?aLhs%^&`WG2~WH!z(p)}N{?Z^^=P$l@idMO;HXtPY^b2T*5GOHos7q=jCjJc<|h1CtltjaPDNf4^?_h664J)=j*K5VX-_0<}Kc+2rk&5eCA%K|cu5Q6?kPV4j<L;TGv6QQqfD5}0EiJHSX4N6N!~!Nw#OGIrTHXruPYO&cg|_Z`F)rf2{&!_wXb7ExqMsgn5nh8|BY%E|hhHMywws4C34wiuz)B{Ob3S+mg-J%R_o@xm~3%-oa2Nds8Dl)6Kc>>i|&$6**=BG39X<OwFZ_UP$7%74BlCoys_-oV8OoIRqp;lM#rztDlz2g{EWG5!SwW#D}H^OU66UHFg+c>IU31u?49I|-~z%qCFo*v*YCifJ#rGX{N`j<SpY9y3j|1I+7%pkAs1bU#8Pdjnjp`P$_M@*^BX%QzxD%UDvyAkK)zI~fl;CUfU1<I&uNU5*wh*dg*<=FAd%xGfPX$1qW|5-~`)78Jz|VKLe+Ph=sV=m#C)cZWpjte;itdJ1bbfAfmg^pYRTfoahCv}N9ew1b{o2x{KFE}mXc6=ekx5hUY>@Gv<s!$WbK_F@RK4Z#hpA}-={;&bVAuGtKO+c1|puni_weEKhO6S_{0PQggbsHI`g3ayFR1v{(6uG1z4&NWiVpd+R;@7O_~5h;42Q=T__Y}AJ>d5PexY|`se_7PYbSZ@98jj(|(B%^dtE~-P3;94qO%CfH?Z<c686swn72y4lRYnoE&e1~W*j5B4xn9bm=!H9MFquvXk+8m4~I*}RAYN{(Lq2^yxd@F5Jae`V53}t`?d7Y9lIR!{VdQwkN)LN@?YP7&*5#m_hfrc+mrx%qpkE{ZMDmKBFPzS2w(#iDrTU(5^6-PGGD$-yU>>RpAm7eCnq7l~`0l6G4k^v0Ha8>d%Zbp~U4lDds`nH$Sr2$0VIb-M(hD@;!)tv-5X#$uUhG^`4w|M!2_ZCq0ezsr&Arqh~$tEVIrTUOqS8ypV%8^o&gvFdACHRm&6srrhso*NZA6&Lv*M-B0qn=bnU3DA%gU&Z9jpA;<L?V<k6Y{D4nvWz&;-&P?MEJ^HD%1E<>Gq|P-7gid0QT$Q0Lq|b0{DM=2!PP%`BJ@+a%aeVkmua$+T|IA8=Zg)P5wku9_OVZ-<E9Dh8|~Nvhn-<Riu27F9H)3;0S{+_<94!!vd~Y6RG<Xlotm2y`W<6FVMG<SrzykaQ}>+uX##8JTnOFnuaESuU7R)xG|4sBpCy;m)yPo;%Rz=sS4dd{Lm5Ta$KN4vwmZC+n7_gN(3j*!D_Q<u`-=YI!pcaC-t}@pTx}$kC+Z0ad4`s!q7~iM(@+#(Sf>`ASB}79bA1`CF*;!CU%^RK>i`;<Vfdu;Y*zICLp$4k~Qcy(~OYUYSMyCgBvCpt07D5pB5jCo}tx#oA4Ez1i!39Ne55dON@CV1>wLkgkc75T7dHajba1eGRHrBG3CLAbYK~6KgvzMoi;D$#VM|_fEXEhjj#f4=>TE#H0!Dt^%2^Gk>V*toCsOag<c9oo=5mf>~rBd=_m^2@$u)vy*LKO)CHoFKoHnweuxoT{pF~j{Qp}pPTARla|tQajadIX_w0knxWJE4{}Y>OXfJf*X&rp3t+@pDxhF4z#He+yWC(<O8j@sts=s*}1AsPaGqHzA=g(GG1hrwM=hSOQzSio_+J7|=Q{^q)aV0Ej*Ju;KnD7NLGD-Piv0`dHgX-TD71KL$ENjtP*6N#+N6#(}%A3yrd%v>2J4wgJ!HC9s1?l0jtXLX_Aavvnpiw$NYLfk%3D5MIi{*haREQb|eeC8=ct#l%{m24`$oy}$jZckT3qAp?jr9}%M)nqh)D#hj`;yjh+H=I@1Pp}ji(}Vm8@34dG7{(nsS6t=@C4?<_sCm@_1H920$P}7=|{?LRz0mXRq&krU%<<3Y~(d&Ylb@0Un{ZO;nfydJ-k1+IG?{dsXrG#^w&+kM0R=<z+masUWCR~!}S_^>KT368$b{j5iqr6l9YepDU?so(am8>Dm5r1S|d9$|7wb#r0Ba89NYg>Ly+L1tHS=Ign3swG!o}Ap(_#ymOk7sn%d<U+n47X;mW|kJg-aq#Or)@_TQ`W&|^Jg`g&|TZ+5`kIFGwM&M^pQk7hy-8>ldfE@o(VDky{JusO5qG!00F3xjWcaViQt&(*6^e?et-G{mNP`<WZtXfy+6e$%M{Zv*(_9eG8cH;wYmGvM7I$-bL~O#mfVYTk|W@oB$~Za8C+MX*kffT^=yT}x;qW}t7>K<QQ2FvMz+DHaokhj|k)(9QH{K$4;HMMnHJ_L)(1L8+A_*1Agb_rjOKR68_PnBp}4PH)ta${SOvLb(8OhnE5}d-<{3A420|-uu5}c91w^&Lm2W6^H(4_VMFX#@x~Em=}7vR2w<i2wjv40t8FpB5-GiH>!N)(a`zDX&=0>ShH!QrsEtv_s~Y92#c#@x|H|@%esoPEmuY(%Xmdf=`Lx}D58N8vns}&3nDDlDEi7B8E9tR43B{5YVGPjS~EY8&|JB`5SO9&7L@vK5v#8<F|GmOUY=P^8GYb1w@4mn$)JIN0+0i!m^u7%uvzLt>uK8%7)x=?gv1yMx^IijdZ6j~$V)b#c?G&4F|%HNfefq=Vv#^5>|iGY4+~@nl%#@1OTS|Dq5H7g#}PVf&o^|#RX)ICLZ7oqp>FB_>U=~0Qi=HGy+MtFi<O6yk>_3<q`Y?N!a1gDvJb+r*F#I{$yiH!XFd%IOnVBKDs5BseX>XSPV3J04W);{pZ^fW**&38?5cDuo~E*U2wI)8(CH?_g_i`Jy_n?txU^TZBgt>Zt6Bc2e2V&j(`{P2_>vLvMfWn}Q(gEaM>C|jjhKtxXmnmVTYHUX=6CF2%4VK2?UaY3#;Nz}T?kyk3n9p*9A+h;tWp=!lD`70!B0W*7WHvkePv^e<{_Q%&AkD6q--mht>&wKMyKQe8QkW_?=U&Lx{?VzkX_a$)b)1Qj}xQnh<ZwvNldLX^k9v^{(wkwO;0jMidT(tXwMU2oZv-)6wn-;Z9Bdo9@)~Qgr~wfqVTf!&z$twYg&{vpThJiR4RYpgStivFp>-%Pm0lxB!<$ytcPvx+0+nomHA9>+5m%49tPLKT^4H3Sw)`8(+=d9HP~!`Qjr6zk!G=ImpbG)w4^hx;ZFz{Z-KmTj<+=;6@kN2d@sU%Fd+@9{G{quDyKZIiA&xSLd+hjBI!q^OG~p?n7%kd{W;JJ0FP;ZoTP(-yQ_$GGU_M2CPX4BXYr|cUE+cEdfl}js2C0VMK1!zod>X@iz0P`lHgNqz}@cR+O6nJO2BLh{YF<`8aXVF640|mKPm`Z7Y+VheM!$mFo;eGPt!jUr}8Nn+CzVXGD@Ji%Uu6LN~#|qW?i-`%8Jd6V4yOI;SDPM3#a{jaW6BR2BB*~qBJzrmPE`?7CK7f)7zI!AesQV?-SxLI%5KBQc!5pE?^UXsa_gTMHhnV@<l~w@u_r>>BhQk)uQ5g?CF=_cn+K*D(dEwnpkf{n&iObS_U#=(+;W(FG0R30N}VJS%bA1v1BLVnCpzeWiUgC*?kuVm_J<cz8ncvn}a|wSY#EJZXO`5B9chS^nvO&Rm5`7D|M(J6Tqnhn!!@Z$q$34hH{%LKT-6#X{EQRL=aFrGCK!9%caP&v_G!W2deAAxA?G+6MeTJGjOaS>UpS^*%?~%p&mv?u{z)yg(7K{vn*~qY0H#<p4t-3YzG{uUQje`VG%)+!n!*az~<?Jg+>o3q&e|fqv-)qUPA_)fp7sm#)DZ}<tBy?ms5ynJ5k>15Nrf5cq8FQa}69F>N%9s%OA*SSS@bTXYvmR!~<Bh;9b&!N9Wc2zB!iniZaU}$!>Zk4@U1>uE0_?cc)2+`MC}@5<j;8cibB@naO-}pQE!bcXn!CMvoOfMafj8y4}WuYFr6daWBI3eGQ0iDcY99#J0dqIB|TqXWSvy5(BKOvB@sbiS9y2<OMW(bQ1<OFMUY)7ViR7QEpT?byDe(O3D+{bngOT9O|JWjh_f>;3aDs`SDs<wcFhvy6tteAkz_@_Ej)ME;Y6(#Z*^m<QVZ>rbHba@AQUmY2WHZqn1{8D6lJAJ`sv9D#XFQAzKK)D695aOU@>Q4i?@22@7~YTyR<b3-*IwGoQ&;a;w&Ub8~4`Su5R_$A``xK4WXsY(_k)jizG=vlWi4^%OoNqEy<S<I2sC2Fi|8Y3y=be3dNAmu0<G9uH5OTPpmVTiw(8Ja1ajc%-1P>6YJTgP%{=XiDr&#Iea*_7RyDatQ&_qgv2WqFAazuBqu@E?~s_vxavnKKD#XvPhyj8OhZDK!GtBh`kw<pI^ZrJO?z1yaKXYzBgY36o$JRvaXc4nejbJvM;f`9L{tZ<@AUyHUpcU@Se+u#{xH*IQ19D(5z9vz@25L;)MFsc|=yGFroHs-S%5S(r#*IP|Ie~X~az*T_l~w7HfEw%4yCDtFxGVq~beZz@<&9D7KJgeEOlm^M}}5<U9#`52FxfZ)nKoG#30Ww~CB0`pGD%@_WB$(jd{y^p=Pr9Z>2#CxHgWM+!eEqEI?Xcf`-ng3N8?)$E7c?vU?%QfR<z^ZnA(9Z!<_{=tI$wn4n2AVyaR1ZB)XldAas8VUHfg%OJh{dNy~`aDs#_30fbe`GDpCOlJj?hq2x0F~E)e1|jjTvC)xrxq7FzfKrYW5y{1@Jfd?T~&uv2L8(QsA=z%r7^nQwQ3(m>H*Pk&R$b<xb$iccf7G^XL}3UL=Nb|;8+aFmN``BLK_q_HIzWEM>K=1D6l~$<22yZMFsT9I+<e$8^CSr9GGyvw}eJs$w=!%<OV>F34@Vjo8VxMNoo4|UF$INassO+hF&m!48hZq*t}uPrb?0b?i^cN_*||@u=eA<1-iFvbO%@oKc_#az0O*~GOPsj%U+J*$A%hikkSWBB%V`8Z|7OgENRO!iOB-Goah{>4K+dMN#6RIumFkUWl*h})Xtqz*<y_a0n^cAT)HmffMQ>^|5=tCe{_T?PF&Ga3*-&9z8S~7ia>?>=C?C)0i5WGnFgO<ycwE*{1#E8-6o$M8}4l${eCZ7qq|f!?p)ly$Kx%9z~iRZ(^D1A!uG@dp{#ou3urh;|GWpbD^izG%E9TE#u$8evi6Q!n1?G~Hm6*nq9ti{7@9#ob>ja|$k)efxdSlJ6xDjFCO-$4fM#`5Oqub=Q))FOsY8I!;QBBc@&xg<meTeat`<gUpZopA-8+TscGAU@!W9OwB2Ujq*r3GkQ&VE`A+$!N%6!WUt%>JGF%Uah5fAhYiR!sSk|l_+Tbgd014t<2FpUK~ATCmDX~>&n;<}Z$vYc=slCe#<HZP{EiT}~6%=FPzGGEbjbO6yOFPKkk`9<>8@A;_|4ty}48XrG2w*h>{L>hC6DPWd|HK{uln)&iTd+_dC!3R9yISAq}RAA3DpD5G*`AL2`0EKGhr?!~KzGE8x0rt^lQ~9|^3aD~9oUn#30g1JkRRr7g1mP|cPjCnotjzp2wGytP1Wr@cdNB{s6q^XXGdEex|9?;80e$!D8(2IUd8fkiK*Bx5_im;&3ipKl{w{cybj8B0OwDS{Zpp!JPo4^-<_>(5zj33-M9Sc@VEw9cPWq3uex530<Q7-q-U9sF#j)^I7H(iH1DU8CgHOnw0mv#lJ!^q%Lmbvxo`tghMJXp8T_r;jBF^n>K+Emn%CoU{1gEvhfAPaJtp!(P(r*~$q#(M+xj6a6kPpv^2!c~rQpV~~T&aT5$vkHys!}IpiJS1YbK?>AJE4U=YFhz55XeXL)hqr+NWCNFV;O<gp;jM7`cDY4G-@4V0j}E%1q1t)-~qIO+SvJp6Whd~E}6?bCd9cKtbl}=S4Phe=(s~`67QUy)z|~Lqz3jIvVngEM59i53q>^MYv1VP(>{`KYNp>hj`=DtFtsHVA|A?VOtEXhBLF!x9F(IsD7%FA=~^R(`y!cS(hx&iuzl$LMXF9~26#Qv_n_-Hsh{=!*TZ=Q#XNF6`O|FR!lr=+TRB5mf>O^x3z(;lb(Hq$k59I+2A*-=d(T=G%C`KNw^hB-8g6taVMiKA@f{e#OSIDcHiCT=%3xpeYuv6=OCdHrWh6Kxr?3S5762>m+=7T&7i&y|EOeA3bRX>ZAMFew)-@h0Tp<OjdW0cLP~^bn!|wmap*Gm6mj(ey_eC}(4jL+=x;h?C<!O1IDUDMpT;{D_J;<7!x*(2!#0&2^U(Jm$cpOGG*3dQIs1;=N(Y;6i9z^J+)}zlK8ytBSb7kjqAuNj36Hf;BmbZ^UuTz1cHAL4EQ0jimi?GI2cH!s#4<N@?)n{p2`laFO>v1kqT{DrTw=7W!rBk+>qo;Yx@SE9UhMcL{GCSilyca*c2ddsci_U>P1#U1mbuAk0fF`C@n8qZa_*yY3V-2CR!?68ckcdFL9M{{xdb}LVi6$$|agcwUvoYJ%@uFfC1(-3*&|~E^GerCx9jIV@o=#tJcgz;GBM>(&M2+^6LFWIcZDY)%Wp?cV6ZN83_FCffmUco};pEO4-3?w)l77ujx66P6%YHbX3A2tZk?;A$9;oZtl=6n=vt--#T@-oVU=BSHQKSRA(+liZY_@~t^nlKSwnX97dnN^adlcKy#GgZ&gg<*P#n1!LYF`dc7Dn-zOEM}(@zFj!p2Q?`9n7HKoF<mQXqxxZcR`k=mz*&C<qo<4_W1u+WJYbMf(G0`!pttPnSl@ml3N(ZGDWJOVft90;O7UrnTY=sD0=*}p7{yC=>MN-aPaD$^RhD#-lx_}q-1g6p-l8{+(2Mz12*l@jN=#QRZD}}1umJu$km8rrYLsFg-b1j(*neP+I9i_57-Ix-nQga%B-g<bh!X)DYwL$@)3)oZZj)~*4@k}S~bYBH520`iubmo#zwiE>t&_Ut`z3Uq$2ew55wnvp3o^0+0fy6qro~`BInL+Dyc+Qj_0%l1L9FTD#FXLM}_%yD<BT+x|A<Iu_~H(h*ab&xABPbB=EX+QFF({g4F;_)Ymzd>ky6{JMAu79ut0VS&DWdl@rj0f+Wi@Ej5em+a1>1k~l;hjsRk~AfrxASX|+jLt4QpF^lyn;a>SwPEj`EgUz<F(i}`5!_Jh2O;O99pq?y%z+fz5Z&nrzDn)CIss~Bf#sOGYY<y8vLSN|kdVCoT-xXtjeHil+7JtUv|9=TZTp95M9%fX~i=+|KzoZC<FeZms+6dKN;O;mtZ`CS9aZAxbcT8p}@3UgU^N)2QdKgm6mXZdd>=P>j^|m3FQ@4?)LTT<)4WoX4xkri94_dB=Q;QZvwNNONqh=IkhC@K~Fbe}zj>iNth^H220f6js%z)x48xIIu0_RvsuzpvXxc)X3N3gB_MbQ?H0A`#HYkurF0VgnrPMfxkihh{l2^u{lAy!rh8yiZt5Pel7r;(w>Y~WHkTF4L?G^246r&o;TP3yaIG&*hfNHl0&#((jd6L|H-&#yfuHXLm<O4s7_h*MY==eChz9Cd1A1ku=wLm4-VZ6;ZnhXt3qwXRrkc5>i`?7#K57VerTNM1Pc8Iz+t$M0LCb2gks5EiB36y|mUP}HIlET<D)q@^ZwYw+d9&B~;C0uDy`(P(iKtQzjgiseIJQeJCwG(bzLVZV49y!nwhhGo$m(X+qZ_A7C0*A++w@Q<qCN-1|t!eiy^2}H3KYLC7Kz)${GpqJtF>J44)X=vwQluhG1L`vESER8|VCz~9IpateAiVr2E%S-#HqHJLkz-MK<+ENYs<e_uXago&~g0{f}=m^xQOjl_oh5JY=LC}Zo@#6=7#g7onkweOXgtApb<u_rT+TyAZe`SS>C`Jc-#nSpWJ5CpW+3)HLq;`)`O@0hX;(VLMqBEe|P%kt<1wS&|n5}J99J+rGnl3c~eKm<Mwt-!eXws4Te=Rd^CeiCpxDv=e14STd8BYu8w`fHA+!cRh)Pai!fjTJb!^Sookn);d9cRbwAF7ECpoO=tBs-Owx^1X*HE%{Sk|USIWu<5w%j`|-+u#JQI2fDH;Q5{>ke-_oo^-*;WJEy^yv7;uBo6~si>sOv0fGkc@v$j(_vsu32NM=9j*;%Y$u)J`Ui`3((vkdxA7*{9;QCB^J!c(jeGV$Rc#dmceWc&8l$8B|G~}UCz+!qX5Fpj;D9m-)a1RLf|2aVqq7EYNBN2qN;0)q;O(gN|=5_F0wtO#i0<j65aL>bq(jzz16fb5a(bX2YOJiURw^&*Yb3cp?Xc^j~A>ee^9S53!2<7Yc4EGIFQV`4daX6l)^<xb2*V}g@vZgzlo3oPV*(J{>IiyuL>*Fk`+@wBIvTdu*ma`J|r5#C%8Q}`3VNaCH#s!U#s1B9bO<<#B8)?-xp;<wR`LXr4UfP{o!7e0(YhPx?wCP4_YpyG0GrkK%y`0Eazob_F*b9YqiU@Njyb%#EXkXePB9eB7KRe6)mMo_$#m1DLihax)-Hq%pwi<RJ9CTnVtebYF!zW|WFYeg7VX^rbC#>mHM?f!xIPz{G-E7CmiZGV+QK0&w&1}bu;x1gyUC>dK!ghS1|I@|DafF!^+|?Gj)8S|^fpkijKvim{k$eKoS>-@rgrcS*z0m5oV%P0h3A`rFa9bBIQ=Oor0-iy&-@9pezM^JoPMI@kecOKwQRlr+W=mk}M<m7{^%E=|FZGWGY3YhXBMO`oDc)GrQyAVZtM^2)D$%@@HkC04n#~$&{oHmJp9-0&L5ykk`y5xD$?IgRe6dyf&zb@nePmh8Nq$i{7<Q2`)23Rybv5VM@!W)SsTfg!>`7km_f^Ju$%nCr#{N~|n#fn<=}?=-Wq+ve?7!`4xgKtgoCfO1&b{bjfeipbQo>TR)AA_u5xu*fF<_Y$4e*w@US*qRN+2|Vd|?oWI2Y2^612pLbq&(P5>o0pi930wB(XCA3Ds%==W+4eCeWW4YI7&huo&~8c}+M0$hf)P-v<-KupWT-#*zSh&>rT9Vufl-j~g9q>N*~TgI>Ok#kpIte0QMONcBrJ_dX-QxxvWyanuN9G6`K1M}Ro+WmvXp61cu8@wjGY4-gEl;l^(Jl$j8qD<nA5BDIH*xC8|fj{f`+U}YtKgiK--@0x|+qS!=1pG7bzNMiOPl5v~YnyAo}i@0bSn^(=5GgAd?%gT^y<rBTBEh^{lm5W4!Hrq``sm#D(-Nb%2P#SoeE{*Tn-s%1(9-<CA`xoQDXfv<fJ7|g=K?ASLp?r~dR#`0S2#+ggb74W>90aRf2g9vtU;9ZF?hatQ7+j_gKoC>2+36=$i$rj9L=Df1|3_UpWNWJqII)?>9h{hcV|^lyhox9>>OZ+6?BmAlcR4xnh-f)$JLhyU_3uUYW-+MUnAYZWopxa;tRTCC`!PHGfWVsd3wF@8QPEQ5&IB!iYeLKt-kz#&Wtv3NZTd6mWpsRaTBw5+R;VmBz<&b!o=fzrab#}gU2JI7Mi+R)S(2XglB>#U<vqso8&&>oW%6>x8iW&v7^>*&>LSJ;U^`gDGP;J4;x1XE3*F?EYhzSCaOcp~H9{(lxp*tUZ$aCxOP85TKjj(MAqCF4DC+N2f)}~dYl@TDo4iNmP?I+(<Qy&@RVqwXcR3i-oSsz++2j8cEL*|);=3*}KxwS^l)H=vNn*%lc>|PM70B*O1hYAOJpnfo9Gp!rqJ>l3$)@1GKC|X@(^qDJkXW{)&u&^pda#TSiPgZPD+>E2mB<#8>+V_4gxj1Yantraid-F3bd^fbp-wbha8eL94YK2yGKGaq{yad(S%BKIihDCFd39@zA`83p@cj-3d4@f&=9^4+FNr(MtV35CqE#mf$9F9BjiS-<!-=U2<RyQK9KXLZxGPv9kA^K_yr%K#nG8khpTu4oDT%t>z_gZh>dNlo+2)l8jaz9k$+AeDUZXV!FP7xL2dN#>tUAH9QZ=B{HCd><mV>Y(S;d}!3qu&gEf|;{xaSo}E$wlnW<!n?G=c^p$>b&k$p9H1!8RL*HTh@;HtfcX@l(g;q6YMoU@Gfjz2HJmX$Lq(^4cx-PGO3xT7)%M!5txueG6G!uH@rg?+CatmS7YyLc)>uS(4en_nF4cFn3n~fv~M~vZ%S56(I}S!LeWdT~WOc0Xo3EGAqPX<zDW4s(DdR_aUdaJFQW%y-M_aI_ZKCXI^lZ60=Ccb=tjK+iXHmlFV>Jn7wxz$Db;tg?xum-so{MJtqp=grR`4f88uLI;pl`TkWYH+*4?`6Y=RJsU;wfG&be))6_V1)`FNDT5c_IXlXR{DFDz^!sn;)Nhn7T@Pi{%$Bs%)!MZ)nsTDfvPUEy7vT{m3^aHSeCtdojD3nN|N^jQ80gTv}!r#Xy8Q=nSIR$G{LI=Q84+Nb>T4dya;JpB#Jwt~5_Uc!5>tWyLGfdXPzuv|D<^X+f07|}+z!}wGGoH*dc5UhEc%Q*2p*l6At{fA2XA!xa?B^7>1hz?l#S5q!9)(#<wT3Tom2O?i=To4JYYjSAKb2GD2g(pBfQI~-`w;l>?)9*%o%5r}0A$TI{;ea__5+OlLqnYM;}u{dU!DTlg(cdT{LJ>Bkln=_#{w`Sddh7FAN3F8Y={4PT@Zp>-6euC!V}GXT=TyInMo<(ajk;;;6a{}tTIB}@f-2}-wq-)czLcQr8w?2uPv;B;-!G#kQ<A2&>n1!GQdu1=poLi=puQPsy4=QKot=nPkbIV{FK41YGDkP+&geJr->@wNfg{5n=WcWi6F7$gQs{37<rn@F>6I<hC7$&fHg*J+Y<2XkM&D)l-?HFtpMyY@D7=iA@MIa31`f2uQ7LoItscdKmfKpkF^u1JWzB9bCy3>R(7Z8y^Z?O$IrX<aD?AVkeP1!gez=V1ryVv=yE~<NZ@g!DkTA}qG%H9RbMUah_x>g_vo)A^0c92O($F@y`gV%F`;VG65iym-otL>kgQB{GO>)|rdn<2Oj4aEO#nYT%f-Li3jqLiss3;wDM}Z16!Td0sMrRjKk=Gv@Y}Nwsfg4Ohs2&>uBI{65Zf6@SOW_TH^brE6Y-UC&URc_0k9fQK$vwaQkvr=VRbKXOd0>#MWa`ifu<V?D=25Qy22_0;uE!jbZ}N_4ChPT>81@6!T3YE{m5Zr;+9)yL<as#3}Dd_O+j?hz4KmZkPu5>&giyOCT(-K*{!~$0j}~2TZFMkh$dFnw5@H>wy=QNXI;JaADVesV9eC+H)54Yuw9cog`aLgg3WXts_AO`%392A*k(Rbc&pTt<zAzl=&lsXvML+N%t3FWY0&S3t;&u-ggse(Q7n7t#Kgggel%v2a{&f+Y*W}U_ge1Z2ta#HO&Yx4U^xTNUcTJP?O0sdWObF5aYHBfttw$lXK&;Y!$RsXfm3B%l?$gd@H|@@boj@BSHiY<rd%aRJ<Oi7%r$X(UG_x@Oa?j|a~mf_(4z<^yGHi{ayEd(dZ6Oo`;k$d>6fI#VgH!KL~{OxI0sP10ha%q1~g6)PZiT^$(dPpV99V)29C~+riR_AVcntRHDv67OL;qR?eV<3Yyy$6c^+D)lHZ4yPZn-Gn5TR7$m0tdyqS=t|NV2(>X?K-(3OZp45n9_i*2R>Re^rtZfa^f4j}PfoEW?XYg{QCfFV&>aOv&&sq=3nMUXYeCe7}ee45vcU`pH*KE<`gnn(qLBdxxiB&oRls+HHuJ6iJRPZNFBlq1-;Op|?8ty<q_CSFiQjA>*L-X#OPV-9KkqzAkP`n~J=nYvKf&(iTrslAE+(L_Yb*cGDS)+j#BUX1Kal_6;10@F9D?2i_J3Uctsughl@@a-g)AD4g`+`Mei0$d>gT5o*krF=~d=wVvF(B@c^J`d(VN*-eH0vh}!`<h3ra6@Jv8fX0A!e?83L`UEviNX~yFxykiwfhIZRWn36Mrr~%JQP^xrh4&X#PKIC41mdu=IRYylk1Dae`x@SD~G)^dYT2elUvwTjO^lwAF^}A)_yC!HSjlTEIUId#Al{Lwa>;O79hJ5D(Hzzc=bdM?x;>cArL9GiarEr!AWsDrxg)))ml&U?|;fXfxki{`$!mCgRL&ER`C9-63vGSvxfHq0q%psI>}zCAL4ZGrhWKMZ9+57>9(Aga*GD~Uaz;0@Flw%_chaQTsC0RyMc^t|Fz;4)T-4Gf-nw)gQg=ZS+vQ#tA%bLIP_HW%<e11M}-(sG<?j&L(i?8NoTGBxT|<$Cbw-sgPd1tV#L+P()%Y{29^0ih6u2p7{)=*65-ip#zmW7;`dFkz1muvLfdiOr?zeoLbz!!=picKX<H)J$jTlN==~bGnA+;+#}oD?kVU{B4_<^>#4CJ7s+-bNL2zAB%Vr5b!j<c1DBPq9=$<73&&}cDaoIM&Dl^Gf17DNP6L32s%!08o<hEe2jn!uqwyeW1HE>o$m4j`iu`~M3dwJ2>zhnZ&zRx*J&Dy?^3OEQdP88zMe?$^ZnpGSyICf1Ov50^gO-^`2=`yvRe%dC1B+oT%%jhm(D6D6nbe+`tq%;D4K-OnyaE%}9(wZj1NY6aZ)IS=)RJUUvO4u9&(ss4g?`G_$BM<?(ZIu@VFr!3vkG86e`6kfUf@kj7QFc7z%=a*(pxnX?|IW4s`e0cSvk9y}>l-APsH=-EIFwZ?E6lm5|9L((i=|}4N6FAPc8K><4}%EK7cPMdcoCG98Eft`Nu$CqG5NHhfv)6GZrX+pVyegT<n84qYUo_A3=%*jwgk{5F*F<A!mND?<m(8>Z72aX%To@Tt5P_r`mA!>6Iun=LA%5nGr$1nsb;)@pE*ny;_}u$!^^}wZx+q7VaK~c&KMxe_4*<RS`5F{4khSC{&?X>{CF!G2;%+nH4(gutpIsCImH3iGdLZv*}on0e?u8T%7|Rs+q3Q`32?85j;^aL4FB-WCC+SEO})^&j5Ct~f4`O}*2QCuOrNI**8tzp0}%$MXo|(-ISqNXkCSl{Z7H$|D%NE%8#GN;V?!`jW^_UL2Z3T1g}v{sxN#S7){?r6NU)~uuPE<)>rHoro&>dNiLm_#B_+=6XCTA$?iC%{odpiD_+BiaR=cuLP!EU3DysRCf$8D@vfD?WCwbZMu7!PWV*gMrv;XRNyRk`e8cHGeNXLowQQmaeKbShy?jtjY)6t#|NdvjuNLsNgPMi>(iR1n1lSz9?wJMH>lueTiV+gVymq-%M#S7;Uj%!HJ6>-Rc8}5_EW9B5NWclQ4h_RvS<clJs?4-4c9H_$=SyP!-%4OS+kMCY9dhu(xf4E>)0Oloqp7<!1F0#YJ%4UVCw6R9n#q@nMgUC4Z2`uu<M^LH<51l1X^FsFZe0!yiB2LSB{gM+xX2GQ6`#xP>k2Om;fkg14L*ulgrQluio?;;FZJU+>`rQn8i!de*#rT7}4Kj#8r^AwzOm4m)G3h20DJ<~^ggIwmwDO66ZG*4JkGs&P<&)vCmtV9+;NZvme+TeV1YA?_37we;Ol1Q62gFTI&=E6G20M(uU)z;`XK{r_3^9o@Bywr^Zkw<Bfq$FT%(Gf(F17-Z8QZW`;M_W*5Dk&^<*O~h0OA__k0c%$6%Ir<&OoD@SCwQKQD7>|9tL7pQbkaai)%<FTp?x_0K#_7Y2CkHN!JG8r`h341``Z-Cnm@typj9k%U)^q0F8g^N*kIIwr<!*2;ce^J9R7KC(l)vvcld$4Mp`<VA6}Yr!Nu{be}o1ml%+s?C0-~u&OuF8Nr2j0Nu&Yf^~S68+a?Of%7UrLaK%H3N)2IG8-2AA*2wr-NiWZlzLyqJwEjv6JHHptD*qvj4CkBTz7#jg?X0Abz4iHxrqQe^=uU=1<rF4*ZLCy+5CKQR^tM9M7ySWrbhm*r*(I=j}EsEzT3+bn!QaBeIt8bBce!h(L4e1>z20WVr739*fP({amxeVi3z1kZ{zk_Z&iyUw&n<SP%=7+^OQ_%M!`*rL&0ey@v?Wkl!n$6>exS;+#o%#(m%gzP$8y$0FKYg&`k#bcU`(?^)1xpwM9)%1MEv%H8OzJtn701WUZS>I>+GJFq(Meh7VMH9>23SIj3{1aDXpjg-$D7OGr9cY@CRx^>KtBNMo^K=v+m1gukziX3ZmmqlVCv{F)>>Kf<YDeEw(c@w^j?eYMY0{G_D}DB6}AdLvYt^?E8?^J$>i)7C)Um|s40Nf8%ILp$s3cUDc<=d*nFfb=rsnZBGxu;gl5t350Rz~zl^5t=E8!X0Q2hu>0?vtt%^2t~v_iv*QdWYy+d$f*`8Axg3D(;XNL7x`7u?8k-MVYdaqA8bH^Z>&pwpQaE5Unb)B(<Je{5A~J+h#uxrWa-jGmd$sX#F?n(DSigNmtPMvEE>(hbmk%nbbWREEhVZ>aEK*Ue&ddlJt2IcI(&fOvguihL>(ydl7xocKvmS;NunL+l{<cMX}y#!nZqVVRvrxj-I}>m9GrE3R2;zOut|CxyZiFm@-EwIAuwh6cHn8{X!J{0n+cfV?<OdW0EiAH9cs!R?3Ml6lF|@t3ai4Z+1ciSiXMH@;15cb?|_C;Z$1khe3R8w!AK0rx?J{@+uR08*_f2qHSXBhKs;ySa@j<!ftec_m@z*(Zo;rhngEF)PSPxbB0qM;sMsWq3v79Oq!q3M`cQ;!njBrc@7op9hl??CmJ8`a<vBhPpaDaF6l~n&mIJZ8R2*q}ySG2H9&!eCLp?T*JqtrZwhE3UZ9sEKxDxV!u-0L*XS=5rj=tXrP;9t60<R~P^?`YbM7^p;yiA68+u8XW@yj1(xi)Oq8ED&RDOb8*EVms|dPD@T_B4P=U$iiXFhVvjSAbmalllJD`&ru~a7V5tBxvX8IQ+|UxaZq(enqHslTZ#gu|V0AN#coZzSB9TU$dZB?1Mk7YeM;dM~vgrMCxa-O*+t|*sjls=gzoQG#1ByA;UmCl?miqe^z}J@3E=eHD@bGUe0GC8u2TKFI?z)DE*lcP@lrVV9Q{66v;AS{-fY4<tA$2e3l==pQs<f^73;*);{zNj@?93XRE@;7~RS;P;gTOD>7h|jB(D3kSPZF>75|N=`&S$Fm#T{C>GE&$UBB{)_eBs$X$w2l$36YO!yk1N+;3aD$*Z$tJsid>Qc^*oszvfy*@8C<&*qKE@~dJ0cCW~Vmb|S`Cbjd%*vg^Pvj7Vnn+4=g10aLlE`l!L3HdIxpK|PbgdMW00YKNF__K|30d12{$R@#36|XM-hx2mb;$Kfx#1AuuWsEsm!7f@AFOCQ{)O;Lm^d;Xb{M9WkH`S+aVI4BEMB2bvjt&{X+>O!itUAJWm8-7HMf2c0DNbIoa%k-+i*((k$>QMO{h9StA)GjQ^;%LjM{q?EResl-?;`rKq?4m;8%34>po|J3W~6z;R{E||GuWj#|pg*iM(})#RoiS{0>;|W{_>V8ay2JYTE-{)>7UBu|dz4jmrIxWwy8n=E{=fIslQD93T!ES}+vAx@Q1(jrs9;kw5@*M6<OvS(4rC()J*6wfLnk^h|~u7^Zg8GFPd@!?~Dwici2Pr%}HFG`}}hPgP5j0BI`Hl!kdt(6eFSt8%-OV7F$S#6-hJK2f&quoO?C19R1=WK^B=mn0n>sm0dVQsZ?CgU@nXAv1vX5u(?%Yjvt{2HVu=Zsw;6%2rNwqUn)E-a}#ioR+i<gz+V!g~H$Em+2-@94U`9v^mjQmHR1SSF-1f|6(PEY7rBvY+7KFLpaX38rim_7qH4f-fQN;osTixrpyv*Qi%#yfHD523I~d{BGn|Ggl}juO;_z}42?lW&s3Y3UFJv?%ePm|3VGM^>*R|CkVh+F@d<rUxQlk;VJR?V?raF!1So(e#+`|ui9SZvA_PEoZJR>bn8^K^`Tz$eR6EtfwgKJ7?$qMsShQHU$W6L(?CDfLzU4-4yIZHfO24#g2X!=@Be}1;LN%YG39N0C$IVc{Fvn`z-5%yVXDNZ)0-26B{F;!hMJ*O%zpn<(!#s{NI4x2Vae3MdG(EQf&xd?!xp>bkxf*OvM-;md$iN-|{Z6st|0&E>H&gmG4u-IAK-V+_)V)7Vuqr0Vo`oXv;|v{bOEvUstBP$l-TrW9OxIGQiCju*O-Lu_Xq4B@0fNp*JZ-5N4g({QEfLrvj@L@adWgH|v#GJd$&g*`)Pv?zNh!Fdo|Vz^8o9Oj4^tgYpw}Htcmpn}(jt9?B6-3wGGuP-JKg}|LX*v~!S~XBZs?l21VfLMB%A}ze%0yd2(*e?kn&cgG2`I*IF_#G?7AnceH|~C)D}Gh4ESzguvW?k{G^z0#_e1ZjK~{(yh1i#KaJoVGh!D9Lhw&O)$ga7=G6Jk!7-DRIGPz4SE<o=4+@ZY@xaH?NZH?!u~Cr`$?xz7&Va^Pg~>qn=wV=_<1)(Uyqk*gtijyoAif~+3kUJw8i_b6BmY}Pv>FnITsy*QG^IODU{7yOVXbhQaF|TeHc%NT_<FhNfrahAjTTU;`r0oJdg(&-VP)wklMI%(94)1d_rx)o)+R%PmuD>1RMjFuu8{dM&06c^<Y&zOcgTR%LDkGE<VTW&UBnAj0^|QFEr)Sem1LDI5o<aKVrfx_1f1KvHESI00P4E(s8lZy+3c@$lwSpfa&a3vMoEBPTwG0nvgR)v9%3AvK?(~OGW!%6h>QvPD$&~qE#7q2T4Y7j{BIF>c6B!^J~wq20aNV#c&Yy)=z5Dwt~QYox;$VuZ$pNU05Xa{uRGs*+&jY05TxsG8h{_V%Y*MCuRC>zJc?$dYSxGJ@vC7>NFE_13k<eH=L~RgN!Bon-4y5a(o*}%IVL)6vQ;$y=cqa^n*QDIEMW$i(pDhmCz%`A;r|amP?gN7Fnhj__0qIFkgw?zMvl$E?bB7vf}}=YCOcUp1z|!&3g9H+X@IfrK2-<XmPUx8oqIx|I86XcQOkuZVJJEhGsj|`(QJ^%R^;*w*1rSprkoOR(ONWe$WCh&w>TIG6U=M|;%abD7y+b$g92_A*o`S&SlKkD*akZO$@UU1oE_nG<(H-3|B&~vlb@FFclSe>6Y{l%kg8k5O5t$UlXZn}uv;<Q<JCErW9UMnQ8DPBj`|al-3d1Oz}itTh<<$?;AS;3Bwue?jZ0dmS>np6h-Q$jBB+?!0|GjZJl^SqEhUD)hO<JpQ>@8ZA0KTt0Ex_DZKeay{|F}-Vb&tKaxx|^IBM29r!q~TPZ%Rpv0xQ~1<Lj+ni2V&<dSB_O2FsYTLz&Ma*+4_dv)8y5KcwmcdUV~uw6fca7afi3Y|M_4<-sHjc|vPIoVAd)w(>X5>6`-=?M`)l{iBpbpmCX=ZnoRERgA8v~(Hf^0f+dwgi$aAjraR%hH_b>uyAbRt`!53rl$_r}K|cE_p6cs+x!T_NP}|`I{p5tERKyp#ZK;zOjBXkr7K?9Y4WjOFj(Wu>nN>09r!W3n>6=iXH`wU^omcBi&8I&<(j;QSKxAVQ0(OXJwNFdqXxwCG-D3bqOG@0Ji|L0E^j(K(IEQw{8{ir(IB110#DBV0x>`l*(n76_A0Br+!iRDZG}V9PBHP#{;j3iL0Geb^i161n$6zZoJ(AkSa-9jex-Z5NquH@s+%7Bz(Mz15N!Wg|(3xhXH0+`drm#`xBwnbvfJZ@<~vLVvjq7&qp)iH9|2?_@MQwTysL_*+~0|{+MH|Fgo9+NkH@$f!a7wf@!&n3S^g)LXYq1$gJOX+P3Vc?PD#`qOzT4O#^uszxW5cH;7pGQ~ec&jn?fu%d=1#i9~9PM53G8Yo|T-jt4mSmnCL~BsEtO!x7W)wS*;%4qft)H$V&!+u%R}YFKzC=YE%POQ2)Qg{uY1yD%74BVx-_L=pA4@~8tH#$X>|WzY!iqZ3*%9HyNXnA`ZQ#j+q>B<UYWmBdJrv?6;R)x=CqyALK@*4y7Ujis~Gs;w*=gxN`<VhS8Pk7+la!<#1P9GND+mJHOPi6=TWe)TVkYF-JR9WI}!fowH?HWt8orU!7fB85O8(PZOfX0Gb;5RM+wooFc^Pbhr46-3eWc6icgG>(}5Ox8N|b)cmXVrxaGaj@l<Jv#?yhtWFZh^aDSMywM$V|qm~Gv-?cbHYow!?Bunj;_|0j+iqh%=b9DgYHH(V`FeQs0WJ-6r<oOtk50>{?5r-M@RjcCWpp0*Pu#;yA+StTRdKiz|~?^b0XL~mdH;J(xZu3z(@pT&uZvlB^)7m`41X|`wz;5vPjs}fhu%vrWO`O>u;Pl5}BrrEDiw<W?mGE#X?bTUnRigp5mgXPE%()W0h&-=KlwgJ(gUy+dR;-R+LSJ5P`*_LuzsqMNMuiu_oel_Dq%E{P|<%$Z_|T3R{~nZj3dy=goP$&G*w1kCz>%uwlIsjyz^qM(4<WTcou<x2@Mc8huXu2lODSb|MiOu$}>nZLHK-%4q=rqc8v<9*~H{@o+RI(bOq*9}DB~(n$520U_o-q#B*1r>_i6^)y%Z&>Z&`Vpn^D;a5Qh)O)WLTfZk>bhu?&frpny6^cmxDIBqzv*RMcUa8VhO<}{ockSljmhNcO$X~kwTbFoGqHFn50$QN8L>`ZHU9v`1@7&`Anwfh<;kI!r`{mqlmzn?Em!gNC;MIE*1W9=`@l|JP+{HKrm8$!Xtv~e+sN*P2)}rXhVvJY4Cor!j^HXg-IPA*lHv8=Ih>|SiA2_m!%4`UzRP3~JapH>NA47>OQn(O8dS!ydEF+9Kg~>}fxsLcNKZJ8O45X~!$P}ndY?`X|((LnpPt@xb%u$bz$xwK@NX4|D)_awJYA1cpOc8FPuKKZKf^-0{O^4()E}&o1zkrx7QdGR_hgbn)A$#5#V!=Q0(nopJvjmsG$?5aszY~FuHA%A;aVu$S6g+CQdYaV}m>j9x(#_TyiBVV^0MICobmCCxoM=BQ&Wz83FgT-~KUmAP!<8RdzDqT~ha|K#^^DyXCF;E{k|tYIj#seV!~;uK29ymYePq8=q=*hJuL#^Ks}<VF*WSVZp-YkJ6%Ps4=i`DwZ9&ZQT{?2Urr2!4a_2WHq0|JBlERI~c#aHZ1QZ~mH>A}EiYVdHAr1$qHF-fq++?BYuBhfxK)BF4l#jd!oJ9y9mSzBp>hVlCVh9cbQI{6`;vI%3lPq<bEj|{O7w#79{iGRL;8aBc8Q=Ib|AzCec{9M_A<zgzoQhIVAS%>by{qq7D6|DG-4ESHNRrI)EN@CK+o@&7A9Ph|J`lrK=N_Ml360U`Qihpt<*7Z)>$04kL|G4kJ1HMAWiGq*J{!!z&es-s5HqObAiHe5{v!iMtVyL*9nFp<Ie28am9T-S{=-nn#pBNZ7?Jx?T%1$SguIYU;Q|1HUlq0YHF0#`H2<VRcKRzpVMU2Jw$ZwF#@K>Pe$|o079KR9OXVvUC;{5r&gkA=Yo?TfqVZw`izUot(X=5^dLf<|kON30?Kx=NS$LfNjym2Fcku;(j9`2MUlMH<U0nBFltt<`p)a>fVt14Qari_XOwLt%4_v{V$D;H=o=2rGhfmK1MJf_FWv7P|)W5(>Smu(&b5E63LTkkyX0a!nU2d!>zs`DzqVeEr(TJH^D7Dlgnh9;H7w!Djnxn0|G%O8*FZxQ#T|+d#g*H%Cn+W+nv`ReVYN2(DJFb*2n9yJ%xbp220xxAoEKC-we=5H^xaBULJH@cdl@((GLBK#dhHt3`A>+>&eN-KK37zJMeVL*n+vB5usNP3KCl$2i2~SyxiXtri*}pdGRRfGR4G5LLK>J8bMNh_^ClRg_c1FUG02R|G>qd}PDi|1=n?Q5i)ky6fO3XWpbPF~NUm9f=f_%Z-z==KU!*+}dXBu>Fn8&RGHBqVhC4p!?_+l48G=|FcYsz^o4l#`dAJ<of9*$8lzB=Y1eD#@pm8Q2yIu`cFv3U^Eac>$oREGc(t<C-RV<_#8^!{BEixNi=e)weTZ-x74L|oqkqM0=6uK{6EIiCV>(r_45^6Rwqhy60RH=`e-kB_|KM+#$OW>~xE${x6u`-+WHFjk%-fXWq}j<y{npo#1DR~ZU|hJ{k}&Ge+NHyi9U*U4OSIn~b2ZhD$X_3<<+PqO+b@Ni#}UyFk3W&YhPxFcjr>^_ByYI(Rsw;O$&7_uCaOP0moh1aH;Ox#`w<CFV<EeH$`*ifu54hHh&F)X%!$gg23Ox`AolITgVcPtR15|e!J2Q}+H#9CK!CwoQrMu60e0+CMAuV+{E@%wVf;8`IA&m<$MpoXN5DNGrF*PnkGa)|6ojvF!wk1kF8k=O!b^X-%u-mYu&1H%vp{Db!#-wwF!405F(=j#ZX63KGoqi)AInvRFH*LVD~t{6xa*)Xd9m?fQuRp^InLh+)RnkyP2lX&$-zUmaz0dGg_i(r~Q>$il1^V#~TguV*2**vsOHV`1rCsRYDZ^e0YZsx4gs-h^4Rk-~ZjgaIV2OP|oRTV(VaX?j>h0#cn{lFlm(8d7^mR?M4C;9R9P&tqbaZnU=1|E+zT?q;z3P<#yXVi$>$TeUIqO`VJD3R};p7{1(HoBvN$bv<!Vde82w#(aDf<Rs8B$9`EfvQVAz!;#tq&}>x?Vo0_B_)^?!Ax-Xec}0Z$;mbFf9s@@H{Os~o%>uakC(-zQ;8TvMUWi`Wwf<&DC3P_1($bHE^NTIuxX8{+M$vQsm~c~p0XRyWacP08n`tYA#?hq?`XK$5J0-;n!T{oua2naGDfC;*u(+yD{!i_q;m50mqj4zk$mt(vNcgID7?Jwk?K=p@6$RH$ko?d(-#XoiD9<7ZNd6=VQ__;|0bo=^&n86*gKZFYlR5+3g?znhnRl!qnag8eZJYBC2FOZ2qGZYq^@uvCN5{A`5}xgRAH89M9sqO;LYH8^GXmL0v<Yb`n90`^x<9W#$gzd!FX2my<UL){vXb)Gw8TESsny5dy}cLDc@DB4<*`2rM+IDKcd9JL7J)+)Y_N3$i271>M@wbhTIufEcto!n;|1VePci{=y-Ad50hDtKgKM)R*u0Zyw3Qy`91v?<b$6v0Oc25w*KX352C)`1~l=vbviBh6bDXr9DRQo_d4AE@_DlsDppH@_IZ%KeY{AIPAPfo4zG}>t@H1!Mb#0F?q+M-)MA<Rwls#MX_`^273ejCwBr4jfZI?~(Z-6DMWJu=GDN|U&J})MBTlut>kW}QtnceJ_a4AhPSfp2fB?O~t(Q1CIVvF8Q%XE-nzBsO8DyRHp}dVWogyoux8RGzt5#BH2BrtX;@)(`dHX-i<1UlBr{+%-fTl)Rfzf?p=5zRoIa<V(clj$ZWEDt&VgNrp+BIkP0vDA7tN_&_5^LOG`CO*dF<|76;VV$Q4#HRP>4Q+WM>5Kn(MdYuDNZN~qjqzwA4vZ4BmlVBWvS&*m1d$#f7HYD*4SfW5ci4_`VDdnQBS6v2&C3N(aLkH4hcAaDE-?P_Npdf5Lt}p%*bg)18$)Ah!?|1brBiA3Fc9MfN_Bj%^S*y1*;+MghHOrP+YcD1j05(>$;ZI7*t49M8s)=Bx3*@AmoQWFx2J=Ub`g42knVT;bz?;Bd_KxpZ8v)z9K!-;74@^`yjJ-IMnUPS4b(DDHG0@%D*j6dg>TXn3^G#eyjyc9(&4OI*ajY8_te1W9%VCtuJdX)dSBHq~HowNK_pub6d#w#ThL{V774R4jPoDn@~_pnz+r_(<B%W73w8k9+q7COq$7fO+*RKz}EeTX#+2~pB`m{VxweKKdH?JJSGwJ3w6Qr@;)ueTb;=AJAP05!1t5^Q3`z}j^7W?@{4~DA-f3ytihv%iPbErud<VFy0y%qfDdOi+5q&z^)5BwdjVTZs`90MUjG_BxxdYQJO)E($W=lb01B6%T;Ihv?`m!pk1;RtLuHooraY{b>4pW23H;#>f*8&BoQ%q2zC(GWuVd>om-o(ijz(0oZq#=%aikf<>8~!oN<^xgb<qI8ywea{oz}tFS3Nqh;p#J~3QoGkl_YH23W0|@Q|P-$e1@T5eW@`)w@o!GMrVpYZwf;TgnPC#e<$1HJmqA&oq+>zxIe=qIzGSRj?!)`Aj@P})K1E<z|*xo6AiFFJ0xZeH%m->!HJY@Cg(!gh2RUDpUfa_9p-Md1w-7IGJz;L@8Vdbm@2$uIpu^Rho_&trESw;_DRg_W>;IRq8w?qC-9jw)&Fcb3H6GE3An%Fi$ew$gL!FV>6-2c40OQl!_4t0(@`SzpDy`&ornSEHh_$OU+c6%pXvm9yZsZ<0jl?I3SB;w*yR=$GkkV1)4MjC(^}`X>2IKc%AtmG64|b5bQ}C`d7WgWqH_0<vW0>ybH7oK<W>B{N(pD$QiPop>6fPGTI<7+m1aljpQJbTN^}N@iX*XD!FCl3#zh^ja}`t!W_<LR|NhIRZj#zrf#=l@_prBH&;sW<p9pt5*cgUMEdP~gt?Lh%E^0p(bugQBd-kak5k7cVrKm(3h*yAmK>3OC_5xFHcpfoTk=X@e#yJKf>CzVU$Yz~FUsIMtzq)-Nvs@k|HbZr;5)0rv_rK>cNL#|b#83XJqq^<4iq7ayR`gs~fNp+U;DC8^;@c)z5SQG6U}82(q_6&ND`}*Y&}gZ*E_q7jegzVc^NL;bm5-C)YQI+ObhO|nVngSK1CfB3W<PY-j%Y$gJ`kN^A3#n{{>pF@`N`sGL$n&`wv)xZ)B3=xb_ilf8Xt-w3X%TJ0ch6!b(*>qNb&75-<Z3ONQfL->Ah-E4{HHYh6|V<YveVuZT6&+sNrERROP3ECKx|f+_4mu;UYAmg~2o7C_*QsoA7-TMPS`<o;VZ?28}7cMA6CRYPG+su<oxA@JbqG%9eeCDWb!LoWi*Jcs$c|C55y>L=Ad<khu()bdVN3iQwO`O*FF1UgskL>0eRW`w()#`_#f1g;=OheR)jSFs?U_c^;qb%Yx41qlr6I49~AyajjUP5U=v6(lMHh`5%{AkVo}2MpkFsLC(;9WDFTk)J`>Bfi7eq)=)rldDoHGTU5cOdV-#e&bE`?UKMV;I|2fV_B~yX-km+g>j*62axVPM0>>McsCVDy&hh32jn*1LpZ-@0p0><`ky`pK5nK$6zLRDN{2Lco?thH^Ls2BPu}`uwL?pM1ALYG27G%g5i5iau7);<c78>uEG%As%N>om$r%4f!yT<aJ+g#x4sYTR#E!UrkY<2EFJkItLInY2OR2@<6eGKmBLd_Ph$lagN9@4YRYhf&m{e*tTH-i#~H-$D~rm_RK)&(yH77`wHBwh`nG?Y-zumhbMt5I;qI*5Q)5g&~K8w$b}BFhwJHi3s-yI@EUB2Ot7lEaW77>8T&QUTTBZonL%{rEVDU*ildW)?8{J-^_slC(R4=9T3lAx-mcNF_A%GTOv^5voV0F@V*68xLBV;lGUuNoW&h4I5VLG7W`i*0EM?5T|ee1CScu-_TZZ#R0Wa^qOH9+7Ov}n)3#cMNPVI_)3!|3KK+=W_TH;Sa$+<L_mIR>GuTpaL%<OzFEWRcQyn6FL<qxE7cR{cPXfsU^`w7>seJWr7QbVy0h>w0mYz1p-i|-RYkPOFG=Ch$A4KB<x0Mm=CB3a*Q9R+0#?(($~v0xUZFRr$`?9W*{H}b2i2zpN!lll`hZc;Gcd-eyu|~!j5IB}gNUT5StU&$wSMok>^1iWs!k<xM(`l~CT^v59g{^@dY{dH(ayQE`jd@a*}t^X`QSaIa?{=7Anq^dCaSb(u_JTi;Ewq@jS!88F8zw$+_m+wrSr-bA8d6keQro**S&d&I`UAmjGJW2rhF!Lr0HOdI1i+0Rga13nxvfrOTHF)@Ycku?vKhpWoAi&8}^sL;CKvRTxFHpPzHk^85v_QPfOvkiT1z!;dqZg2jg4&jNp&xF^+>EanC4GVZ8fbxmFhGgLprkWj@j2Mo6(3AjXIy9PsyDrrBy00C9t~50zygOTFJ=o?9L<GYL6t6{^YR*93xF_AECsC_d#;0cTkfj#@i2htgmsKVphouZvUKWEuLJ0(dZ?(`bHOl*&-BGF^1`v(pUnwa!q@5#%t$K|Rf23dyxpV&aaVqdG|K0+5Y4glmu6fJs3sLYD<h=ENcK0gnxLK>rg#u5|DCaEUd94~gSUTz0FM4C8X_C*oMEbDP*D<{UM)`p_X(AOuS~el6G*2QINKe!6@oCAq!fP;#4&6qQ?Zz@R4!ZMokU=eBqo#*M}`b!1~#Qmz`cX1*H9Oe2t<&Q;(=hLq&k>JrxccLqB!+Oxd`@76T<<Y;5r?KPlDBf$s*HNMJ(k4hB6uMZ6&7Q$nnJjp0T1U()>5(F$Ut|S>KOF=Q25^0?%Mp0ZtzwW`xfdMTXvttjUI#5{MM6r3lK0wZyvn7uJA`;OVc?F*wNkq#MhGEU#;zrosAy$D;^a!-6F?@Fuod)?XqUdSyAj(hJ3C6H6?=KcjtS{r#2^rhV`vlH-2)IOMOXN^piv9G148pU0%g|umTQ+1X^WyeJJ*Y6DmIczvy-vzBUbQ(2e4>qk5GMbEtg1bTAI~!)K9qVd06a^+{<4phW^3edqt0I_={SP&{FkH(t_F^#gxYN7H+-XNhRX!2xCw~^7&9WZF?~J<4PAx=(=6z<p=pv*3JjzhOuH|*UcubmQlb<b`o`pzo+_EvhOhDM^~j$1?$o_xp>@qmQQKfMWDuE9pAP?QFFG|ZE0qUxvJy%t(9G~$!5@^B*KCVjj+4s%HUV-_%lk|t<>UdpD9EDFcK(+tG|E5#qc4_&C4z1Q6y7P_XkuEi%}wl+j1E`}Wz^q{@#9G^*9jRu8hq3w`JhMBDqRxEcWNAmsdnZoHayyPdS6fSQT&p|Hf|(xhLR_X?ms6Qowr=v+4pnj%)UG-WM0%U@C)M`2{#13RKw?w6`UNsC6I15K;*A7r_f)}4RGFKJlMNioZYhk1E>@ks(s+Dr;5K%u~LPKx}oKxuzETVVh3!rPK=TdtgXbFLS{0b<Kbo6@@1jXZ7ML!v-^f}u#$@^VH!+FwqIy03MWBs%YS`<rokB||5mBm62xT6#-}ln4qB^sQ+%?9*piLV4b+M)oKKN!WKAIo+}-!7@Z~qGKT@>1IHE5NvjAD1vMe!3#V~p|B~yt6)>j04AZdBi|0*l4e&)?$Ws!!wu96M>A>aPg?h&-z3FbN|>uUr|nf4Dv7iZTKPq|BeZVlS;v)mAY_(IW@TjX>9NT*rS6!ID>#`B)~Gs1V*O-lC(eb9&QqmAOR&Ye_9H=FdQ+fa5$o)B1C#(y;8FD}MV4tF-yz$J0lA!Gq@)uf(XC>l>Ag^W|A)K<)YYIbXFO}l1P9cc8n4u^xqn02LN&k9uBm}tZt#w4Y|ei2ASSy)J%xp7g&+CL-m$x;x}TxB8H3>MW%uBdJN)ASnUit7;tB^uMOB7Zr14#BtFR<>mHeu?+W9(SoYCp4ExJ0OD6Sk;fL8X}fp2c&xFVG|8*Ls&ZUpV#t-+5p1~lsbsX)H)!j>zKI`b@?ZZ-R`F+7It0%Eb46WNOyRfU8XMx%1v|nmhd^qY~ltyEMP$-Q9zYuSkZvx)CH;4QiY?Lb!G9)k)7#DdZ42TWIn-J=Pr@w$vQX87lX|d%djP@v-~T!OHCe$*~G$Q2RWy;GB5lldzNf!67z?H7X-rps(;EfUu0z6H1uziD$+gszYf_~k+YD)A=`=T^|vJ~D<IId;k0~FJ3Vx?X)8hHsauR68hJkymmMra2nN`TT3~AydSZHT#n%44*q}ao1{hkt3RUEsUbB&%#|(y#bP`-moN!PsvOBU{3#8Y^G+si4@U}(4A&By8he`!2EbL_61Y36fXUhS)l~o^0b2sK@em3CwmPR)dqn{P9C_o9kBLu(@&8c&Z!B<`UCj~5smT8Z^=B6Lklf2CHtPWoz=K-#+C(w*7uh&S$!@O$WvrA^Vdd>MTjI}t>OHQsf^^SN(=wEl9H43WJvk8g)I(LO-Ph+<&4Y7{7V@7mCV+Nxa$<5hcJhnA;6X4wyK^CyYY3BH~N5h(iZ~Rk-5iX(QQyBjV#N$Y{cVM1hfJx{lQx3<Yin%4I%I=o{up*OfU0|pXaz(dGz=5>=uS8iZUb1Vfht0XD0E5*2DpN}lfENOTLD{CnKGz(G?ks)gFR?S%`clNr96joF3t@~NjgyE@H_N&@g0a8CGynQCwo!1<{^bT%z(kBV;a&u_EY;-B5N8V3zs{%aLdL@ZK-563(?t3#o{QZoQdz-%`|3ooFznKEwW9xqIjSe7O|5k|ldj0Bjoyv;xqB`WKLm*J2M;eLFZqs}rcnjDhmc4@+O$9g%)F$>I0O&{-BWl~3I++pjb06(6jG?aYP>cHy-;yD2mj_Rpk)To=;YlVy&jYKvh#2}w4tyucE`uP+WVM@rL~wEc73{}i_ql7%E<zI+rrf6MJWKk`5ox5s>F%h1SpZbdO$byg;D|6q#GLxr~QbyX)uXx)g!7vNq&H#YNCPZXHLuf9TOT=_)jiVvlfo))*&KOGW0Xv6Wlh~NqB6giTZVh&)SGS4<pui0-tW3oarfkyUE_^RLBlEjcy2iq=HSp|MsqA1El|7{bnO6l;SWIC6i)xMU;|O`;T)u+3U3Fd&n4H?1fkz*QdCN7&2~Nt-KS$<y|02h!%zLqpm(_P+&ul<+K&AHnL68H$*?(QvR=8Z>}y$W2;k{a!R0;*c&dVwbOO5oMx9LRtqVR?Xu<9mgTlg`bGCRy@Tw&5Af8ilka{6<&HE-i;2R}ul@!ybCTSpepHpzxeBm7(p+?tX|~r$zb^;t+txpd%v_)#BcUk9EsBI);TQoFcDD0TklII`@pA-}AX}vGcSq?L4XK_n01`eu&_CTPxT7nlN16+rE_q7AH8;Ccp6C_(SCho|Zzkl0qW9ITw|gjMk(Bym_IFYnXHqZ3O+BRO_QJVv?~ge3>RS8UuVdXxbHdd4UHJT>a>Z8+!OY9Ibx__uz0?AYu-ywuyj5R4V@W+2YdL4KD7bYgYKC~JX|6~!WlXQP2nqU`AtCObk?OxTfP&)oI8hY;7L`8Zd!cf<KNAd>0d_iFPT>PKq?<YI3@`8s>zFTg)EAm0n>t3z0Wd`mxH9MPEPz?jO8Ix9#01XaY6o~K;&5_wV9rl}t=T5`aDMeNd0)>pF@ncA!GM*tzL@D+V~<|+;Kfp7Xh{XUggS@`79#Nyt8Yd~G``&Ea((b%%OS>B>EM}VKWf#mMm96)DT9oebOm=9a_Mf3f%3;bL18$Drc2XC=fWU9j$O!8=CzX<m}Mpz)rsWQ`R&-IzH~&Gi?nlZ4tzyka@ZqFHOn~OqolIwOoY1(%1c?7#nwA|;1j%srA@O%WXg?QSzrL*sKb-6YrZTC_ua~XuD?f;xS6!=&NBtG*D7h#c|_GowzQOim>FzFyEE-PY}+c8SeqEf>rf=jMlU^0fFrAgU!Fxtj@Oe6VWycePn_y2OO9|mCU1*WNM2l`?Z57;c9G>IaH*mXqkFY02yh=mMYC7!4gPSX6xfLeHzuD>d^d{3gv2k{2o1#AC5wWEJf>5X*1~8vkhDW!_5fN_ava|<fHUFJ+-1cGhug?3eP@&h=P!s{g^`OI0dvS><x|<amovF_h=>LKq7x}{;>>`JFaP3`b<HG`o5lGa_>w~h2tn0EDEvO6P_%%qW(<t%*IEDI=%Wrq^+(W@k+SF*K8*9L*m=*7b>+oJ=%i?+lTPI>Sg|I~CcSh&m=dr7@^>O)f{2u$I_E9nLOn%9v74b1K15LBcmvVQaG66fd*J~aLViwb%_?dn<(ubDOLFI(4Ris{xpWI6HRoUtmi9t;RD+cJX*~{1QCpWVG(f1C=M0H#05~gsN&HjqXERn_YV~s@nwRM(d-#U+5n=;4bZI}Z${s62HP6m!jq+3r^Kfs05eSuGxaUx_2ZVG3S{(^9NAOIjrUNXF9#;qWltyKd;pWiF(CU+TJ~k1u)h1>uBHE$!>(Po+j##yksiJfPzFWl^Qc9UpN|90Sw6~F^c9?<Z9k!wY-2yKIQUjBP&X~v8^g}h}t*S^f<Uz|I%`2pFOfV`~(9qC`GSo`nG%|0Z3&M|o<34Z9WovBeAKdS8_4P}Ro-fZ-x5_zSB)!<qJD7s7>*vcxb;~B1V<#K)p))JzK2cg@fMLN0VtytE4QU2XEINJ;(XA?>(Bp=!4q=lW+rgF3$!;#0x8J^O5&mnh8*jV!O-9$g{2uzo`0TPZC$S6$x*$~zImvOPX2<KGbJ5+uvwYB@t~-n}?nYMm5;|v(6xdyAgs<UyyK;g8h7f#q`Oh2mNx1L1fA=7}HvH$@dBX^ciOYe8Myv3^Z5&8RM!UBjwkd&{Ws+%4%E0KX#lfLbkJhAlPge4a%j{4-CoQ<8tpW%a=t8JOEfeCS4D(@t@lnBnhK8zzmBA1aBycJuI-V#r=d=Jb=Or^Cf`|nVE)2;7k@>(Lu1GVp%0TR#dQI#dSJ5ZuAmu)8F6BU=;DKz@Rty?2$Y7Dd#=%%CepH7nq2wpMiydjc$GpuRnC9l~|L8*8vw3X)+PyKhTD%W#)w%l*M!Jshv+vwJf0=#ntfB5m^81i~TOR+vL$77ywmmhL(7xDoGMRWLs;JQa;(PAcxqfb?wz@F{T{geD|E)dpvNwJk+J9{r<AeLs-@@hQk5IQ+uKOPGd_)QLSw{VS?k)S{$IjB<$M@uRzjZG{-p@*Ir{2*;-FEKUJqO=|FC)9dcV6F@VSZ=muPd4Vd1R07-bUvjLw2wqlp`4qgv|T?+j~DJAO73t9DH_n8J|CmGRp6M3*EK1_WE;>-Lb;>(3w3xxa?dmbduf0UW|;dD_3rdEj#|U$J}mxbsa(&bs=n5qW&<#?(O%GBga!RIl6Q6evf-Mu(@Rpoalo!^f*iq;^r5<w_CsD*j7W)=gtr*LP9n_%Z|=1TT1Z3f8Ncm<H9+Tsm!U<n)G3cka#AYFr6@+G!Z6p*#HIX6SQWdk?_tTgT;d@qC#?IT7HO(c&-j+V^uT~5<n^+jYq{Zq2lsvJfKT+gj^IJ84%6Yp-@2qxpHkLSX6)@O;ChXJUC!FNM5^@F7wf7SU?{hl8Q$Mj}MW~W%;OF9vBLhjb~H2a880~Jg$w42Q*UY$Vk9+G94bgHr#(l1q9=v3Grk)7atTP8VwMQ1p-N@EkjFsDjna!(%qcFh_Iu;cyuOGlR)4Bb<hDfF(I)H64J!PB)R4wQdF`bS{)kIF|ga~xB=d(ZhFqG_t-(38sb32MO9bgD*@)H+fN;fqKuB5vrgQfzFxSoCr&>AciDe*lCy=Yby3JtvH@ARSu~=*#Jw=w+OILfW?o;|yYg-8^JVTQqb1#2b$?O4Au^TJSM5H|GP?*@<zt<&!bpMj3BUI=a>OEfqhnZn$Vg?#5;P+JCncjRtIkX+I#-heb73!n`?mYV)-14>WV6am#p7}=AX%UR-3*=M^7i*fZ+-YN`u84GrC7Kunf+q|aDP(aTzs&(uMS7@!gh)=#o8g#aMw2i9py^r`|-JwBnLEa#3pa|VOtf5y9sc+toq(1<b}S^Ute>3NJm07I%iiXL6ZYG$Pq+LW76uab6q|-cS<TJq#4*Yg#TW3Ukem{WFh#h`@QZARZ6IA={vW&H#1O30+1}E3epBik~B<oTm7*<e{l3w)vFkMuTrB!Z|kC77-<wPTSvkP>9CD79aW7+W723g5sO?DQBVtw&?+!AaIXPt5okm)%nKAMK#=f<{tqZ7C?q5xL@38Z!`Pon1%{D-i%pS}+za7c<fU+0|Hf?-H+_szngN%3)Km!|YPWYcAs&J$i=scs?Ikn&YgE<y(;Gj))-*Wd*XlP_4;$R7_u`Y0#Pq<djY+C95F5MEG8kY?%EnJ~V@4A;FPIlxFs-SYkz~-RZZNia!JH7eiHHb0tLZ~g@yUP~b1vm53&m}UCaPjl4<lcS)xx|@7Ak3OPD>?3BSOWtZ<__DD&wt{@r<czQcT0K$*{_3t{C;17wup)bfyMxo9odR+BNa6wM(O6!MyCEI$0)Sp5~zuQ_Yp(T=bQ(7rJx#&&4Qtp+71ArE~PSQaQv2AMf(_i?M&DeCzn_N<8=8J%U{)<Ket>mL??LOKe>DU?<wQBfLHKzJxoU`1h|Nc!W#P<Q1b3e!Fd#T9-?!38Qsp>*zH@7pqJUjMhRfj45*X9)t{6M&6Pcg$%#}2R~VQ%lFt8#&{t@g9XX;#g6d#Kga=XmyaQLbnrEXyWNuC<H+q>hX0yto}4Jg_KiyFU?+_yk%mel7V32jmtA^u`-t>)WjB5o)wP3O5?aUGVVk%4ZY9vivjRiLqfYf9J`zX~GDs4Ig$NB2QU%fl%0(=)a~s?k1ujqG00D|KV<aRUDe7Qwq~FTlgkVlm?Bm3R&cuSmx|INhStKT$LdFP+brS3m+!P!gHp&P!VS<QJSO|`GAIkX)wKf~gMaGCp<w)vG27;M3EkXmy>?(V2CYvFu>0p3iK~zb0udT-w+o0~<U1BamX>ze;um^02kRC`7h#;VVhmRmFKqnjE#i%AQ0aY3}w;vn$<JVYb&Wt9aHty#WsfqqSs0KDLVE|}nz?h2^v)Hqy2dhB?=k`)X2#6+#6RA#+SccAGtR&;>wn4Fr7NTuL%mTxJT$YV$g<UEfMFj~K5)*_BfYac^ac;pG5-?1_FyY}rCl)4vFt?hQX++bB;CN`1<y3(-5Fk)BvKiS-%E$)LRBd!@Jb-kHnEaU?``>N{<vRA*(tbNT$Bb#qR>%_|OH4}EulsCG7^HLA5y)kB?75VWF&Ot*?j}lugADmaxlUS+!G{sB>qsM}5qk~aZby6%A`nxVJLc>VnKO#^Std&>SBw&wB4dD|s=aYp2itgXe^6Qts3L($ut@<7z%-=Fk&$3P0GNxAQ4bD_q}K&&0tlvK^P$lX%mqn5E*J?Ut$-+r1VRvUWgr9@JXfY;9R#^RBP5mQJTxMei^sL8sHms_<Ke)BU^W#Cj_v61f!Sa_1mIDr;JGGHK*5Fx*1^TlsenF}4!q9Ua0()TG(;c)gbxr9PsfO+QsIC?G#5Y@2#~>WGGsOyuXtP<3+F;XgLCP)^oJ)x`^5Nx@q7p9@{zKGfsxF}HNkN=(_~oy@uI|-XEkXqoON-bSOt+&jjE<)Y2t)7%8A}T2Vb^p7oofD`28K58A|uNQCEMNwX?#Q9t+L$6%8suM9E4LV<aS#BHwO%twUiEWnP#TvpCxEa4yeuT^&V|I#rO5P3vn%(0UYe>RrJF)J-QM3einSD*FbNO*&x{w$sB~G`(a>G%_4e#{^V`gNQk|L>9{~Z}hU8zy4ll4JEUOXykTwNV2^*YILTFCKJgmJLb&Iq)cq*1@i*cD5SjcH1f7J!~}VJywfC!C`?^!M=MmN{hq0}m2x)-5)!sme2oHPYmtmh4We0Z8(6?$W;W@!2@)~OSm@EEVH1WlCwsc8AsTM0Qnw=Z;!eL2qb9~8OwD|4tx0uSti9<52qTZhE-bc~Hjn4=gJ2dYV=D$2)&&VjN1BTskB?HQQcSn8bGXh?`o<rF%{01b6Z-bJ{c9ebZrc`_`jgAvYe#($WH}o8*sdXr>)b=A|Js`;V#+oiDKdXt3yj`5jvSCk-QjyuAGir8;h=?44$v+0H@LmK?U?t$KR<i*c+_K&=;Y9$gQV$9m<1ecddnb8IUL5XZ&R7D%(f_tFr?31iG39A=fj>qkxtb)rwMJT5bD28h%x==a6{M{ltF3XxF*Uhrin<Jk;R;<7K*{~Fpnps(PXm9jHW&_Hc>j$>7`TQ2oAMI%B+<6Q;a!d6SFQN_Ogl@s!ApEmu{!TmTmaA7nE!FnqpH&WxO&G)0#T;yG2u_A{5W0(}JL?S%Gwvf3S18s5vXsMLo%s;i9Qne%E77YmQ9Hh&uT6U$dvMixElVnWlTVjDmrfM)cZfH7V-R3Gv`WRTZsRv32u!CX?1YoX3<lDXsE&JdJJIL`@dOC&c8mpQ^A<F5Ru7H7}KkGeLA7W<#dP<#MW`iHb5j%nSV~1G`Yl23ImUji4?~hi)dy+LY*qfh?1X71HRXTWb?_L}~7<G~^tMKBq|~&J1xTJVlr(dg(kmAQuZ4HC541)dgGSCN){?+dllhy-?OQH43K0sN~lOIvW81005Iv02m-B6iLM4XfzlFS(@nwB%%luOb|unFf|&8hz!DvGYS+C82|zV0T2MHmCb>$sHM8cFoY{lqtFn(1TA{ytwJ#VA2SU(I+8-{T{lgQisLD%ZYEp4G^cc6N<Yics>>dN3$?dfECR_jlG{jL)xmZG|3r-Eib@?MNU`i3VcfWc!KaH+leh7F>Vv!O+0BLgoC~+V7WYH(hmpktw1WIg@w=gPL=wuS+@Pq>Ch2Kxo`4VfBL4~4Ns~%!XnH()yensXbVBXP_gF1QUii@P^Ok#UtvTeK>EE~!2K)g^{}gbOK_Rn6h+?o!Oy0FP0Jc0a;Y}A6O$O|D;ZHb1!uV4vZZv0D_<X}3WNz?6`*K8sx>~o*O}P@=D{A>8+HSJ6P~RoS<R*R=<0-m2jM~JG4F7wlNkC(e)CJnsE&$jvApu6U1-3(;n`6ol$TkVAKjmcW$~;}WSDS<KFJFtI4nEb@!jb*LXW$+AWMFiAHGcS@fjt`YFO6HG2?|N~EMeGGuc95jA7~n?5M~${ASm+<0HdFPs#69=GPl_L6_IwF@2ARcX5~+5NDz7lPzeH$;{J3IZ3-ywRnKGcN~oSsYzZ`USKq7cJfR^Hi`a0TQ2!26g;wnG(Nkc(wdgS=H<*B(1<aZ?{UD)B6qQRZ+$ZhI8FU~D6x59pT6^-CEZ#U_A2CJhBr7wdW*b%c1Ob_f7}Qz3IsZ_HBk#9>HqM2{bxDbHS23w%4bDu|t=;N669dU)`>qu-AKg4B_kLCcKw&NNgVrRCuB}Ej3nTMX-?M($gFebZ(_bWDGj=x4oE9hq<iYZ-6YNpcE?|FSA?@k8WESZPf|kx9g3rBB*`Q)U&#+0zlv@aA>yH}wBs5|4{WVu^rhz+)rXK<by88{3uo^4A$+#<~5b~JEkCO$eeUx!=>n|OBCPrV{WS-+dulg+#`kRga{Dg%tR#o1CW#rOUSpSDe$$%%fYNv_d_xTW~^Rg!v{b@xrJ~Lipq76MQ;&QIy>9xI%>wl!cXaEE_P&Eut3@yLkUMHbFdFVu&%?0jOFhlvRp`rb(Xglyws8NK@T-ZXWnXhmsrG-;AY6F0<-H44Mjl07=fHWijy@C+Sypg^kGbR=hM41t5Y1W>gqrbB?=ce6ls*Sd|L*a{!&^b~h!QK9S29#ln+2P<Y#9a2_wUx&We!xk<Eq#6rxAhB-;Rb2jHhw&^U!vgF9ltYjB5BK~yvzi3!>!vl+`CD@RiF?);fY&mXDgXz4<%$PJzdhoKkNv>|K%IU;->URoY{K3-8E;(+uYnKM#S|?JdroPGX^p5Qa>)ZvS$X4GYu-`^4IK~=}sf@bS_0!7tiJgs#5^!#EAeQIBIRzJ)kN(=hodh2fPh*iIP5|nXt*;8d~yBTnwGvVjwn2FPOG#m2UgAu4aa`;!BUg$g&jKaFdyt1NERd?xH!t`q^r;x!&kIuir5F-nH}7keY;n-2>R`x&QB9>+A3nI1fQXLpU#zo9~fVw?^|gDq;LSagxoeT~PPc4Y*Bh<Rl7Z&FhgB2{>}xaxO#n!)4A$tYJ2JGX(M1U@4}N!%Km6>v<+}cwP|UCp;}!J0&U-GP{(9JuoyhqXGy4BAMI|_*-Gfby>#I9_NL84_u@s^Z|9-cCFf(o4LM8PSPLfyCVksY~K$I_0bh}L(7j8QbJ3p5f<cGmkpPN5S=>gJ*Ssk<b=JJdT|MDt-kNif%8eF*m)~6xFM@)?ZA4T%f<H4-quDXuLs{^{)UbB8Ltsd7`caWH41(xu*K%Lz?Q4~m?~M8)AKA_K;LxY;fAt6<~ePb2k@yuhALYHYnL)cHC>_+@crlIM3lt41B{^I==Y9W9zTxR@0@B*t(aneZh&FIsY`&8*OHi|Nl)0?8n~bs<gE$VwsU*$@>x;0Ab^slK?n>23-}ER|EB^E-dWU9hyY&Oo4N6}1@J!3={_(IP{4A0vQ$wMie!j;O&S5phG=IVx`qx3FEjf9sGiy^TIK1W+0RP(Zyiu~JX*lm*s`{|+|Q7w^C5<tC_&{H%^T1$D_lw`Qx`q1r5%bZU|Niaj$w^zwMT)JE9B(+;6IvAz_aj}7$b)Iter$~RbBPC>?+{1@OxF#Ss9=zCT}5jpnlC~exQLqi#2ZCn5WTFztb$h#(dP#ir=uGbP>RBHV4x9Y4|QSH`#(fD-b!tE4V>e;fO{B?xSd<xB070%W(cl9c@;TF72fK*%u<Vmo9F>!foKc!Yaakc@gq@cibA<ZW4r5ZYj4^xw|CruKObRQqKoaV&GFr=Jux}6^h=-qRzLel8XCpSV={Sf3dfa)J`g=!IFB%WE!EnWg5u`){+W|X^r`aN75CiaqbUNAm4OSQVQdq#zakt%_b%V^~R)fu?{=Jngy_~>P1?P(co+{KDzVP2p$~Ll<e$8>M?h_hQjTt>eL&#D~PP<+Fn$&3lvGjRu+?`CcZoBW$bB}E&AxE_qQ>(@j(p*(X&dRpTkOcR;^7#LAwdVrD^EtZOfutygqu{`ZF|o1vo~j@m`)>DSN#`>y6l_H9KM8=*w85(Ql`5hd={ynlBPt$Ox>YkjXCU1IR|E{?v5xeze=<82e#fYs`t@Cx9dJit`7KM{xtxD^}!v^@NAl;GTq%q4<;<aSy!e^?3~0N*HEWL{$@_ATnh`+Nc~f;u=qj{bmVR#F$-E2+2CT^^ET=h+RncR;gZc7pck$MP2Q2&P<unJk5rVF!UBlERxdPiswMsH`yf~r!<k0|6*h-LqYX|?b@$U(tU@WkB)Z=AEEWEisM4YC#_h#dntl|Wsq?7@T{5MCLSG!c<g*W5mWhNc9sl+_@G>bCp-Q_#50OIoOs+`(TsF<Pl9@6a-}Oo#@`XG?!t2uJ(Hocxf`&KE;a=HMxx49j$P@^;RbGDrpjmHy-#AkFYeNX*mrV_$)f(1RO=94fG{lCv4oP$Ib;JYeFR&mK3p-Nu3At!d-J3x*usHHs&T)5mv{(?gH)^D_coYG6-+9TL~Z<o3x>8bk?`XeGby$%>ZHiTx#5J6)c%w8;oQ<2XnBJ&7vjgQLT)lL4vZ%q&K};V#g5^L%VbKt6ZZ^a1wuCqG2=44ihG>;R3c01D4}R@K(^EnmyN`JS~DEL3J5!vV4n4eD7A(=6~5O&@&d#y5Tw)Z-cnaPwhZ11JfrmF_i=?Ehq9mimdW_3z>|Qh(Hj-#*Mh`cGdlBv%q;8<=GYzN4N6hWni7X*pZ8OZpB`N+I@QS_@<;5d@9(C*K&~Q{{^;tKs|eo2>FLq>{^iQ-91*=lPYbHEB-r<;n~DzXeayzfC#NpWlIxn`U&(xp;z-ShgZI!kxw^r^NLHE;gktkY2ah)JZZOfDAd`}1iRG^La+3YrZIVdhH7}Rn4hz1SETu?3Xb?B_q2gS&E^88Hd>krWIy%3;#?HS0fa$4}0+BHhLpjBpy;eR51=(!7(6mXwR^-E3kl3&0gk~fHRN|g67_WkZS`&E}2@#_l5|bNaW#+)84=7#w#LH6%$zV075L0A%u;8YU6@yIKgApP~dt7R;dO57Yeo&>kywlM5qRvrkQQj(+61-hwc68MCBb)9EA9am8M=gX(<M98E!Grinl`(kaa{+mi$;M@%QI;a}g$nCP>@^n5NhrrWAH_huSpT$h_QdnPPl$d@P7*6uW6ICe0!Ft<fw&2|8HrgdZxRGNjV#+$hTNBJEUg|63R}p=P!^suzD&HFE!|NEO%Q&0+8r4C6trED*?U;)yH4+Us#8A1p<R<?Iq8A7t2eJmIVNErEr8>ncK{ij^}}0x|A0fN0NNCbTXM>Ke%y2QkcSwX0pcIB5+>GtC?^)VajPE7NmWK}cTM%^f6>}FKAF#R^$#oPt6uS)B>&^r>S6w&ak$n$wED=h4s1A$R*(wMH!+Aj7T0>quY!-xS-2hkvqGXPgVEuW8j9`FL)9W2$tk7}?F+;1rNw^lMUZgR3c97<jmF9~CoD&Zycan|N`x|01ylg=qc<=kpy6XB7+T@^Jd`5kwwj%gal8T8M^8jdI4N7y>i%X2`g&i4bK&e%OzPOaot0*t#St2kcAG3-Qg&Q`t?Xz-pcTfG<?km%oGMX3HjGC<;A=S#kkoi1!KJ7nowiBwNgaa<@xpeXgBE~oMeuIvcN!2<Tnjj-p0K<SijQ-3@SF|#=U_F~);5W_-k+hNgVMLq)LOPZo&)Q~GyjB_h|fm69rSBU$bF&C)NqVTdDgkO&Mhv9cnz0gD|i}ttpwI(8x`Izd_sbCUKsV%N#)_MiJQNKl|@kpo>u=TqZ3f}aaltl*vgILl!E|BaHsSsdGagPa66Ty!I)6mrs0B;E3{7+yYWhH1cMhUzMSOVxmPtsN9{7<!><ZDAYG;~@||bi8kN}d?;8j$=7TDY?`zJX_jIGI<2=dpIa7<84&j{IGP6K}<8-lt)G@(Ta-tzy+zQFV|C7%sTDlCUT(Y5EB>B;DgdO!4%ClSqnBjhEPb~6mT1O6|xr7`-We*-O+P;`tu$dZNB)b=E!(!<Q=wCGyqcOrru#hAehVM{Wi#o8(Oewt9G3Jz$_T}E~+W^wOVuLOb&9L$6Yfb2u+oX}0hHn0x)o9My<Tcg{b#<8!JNMM6#);@k{~5`>+95U{osb0(TD`H?6*+Tl7~?i0dpo<6&?v?(J0O(ncNv}`Sg1cObjf3|!=HFIn31af!@+{7Du67}MKGxFxtgzBz>3GMr&_M?JJG`HYHx*kzF^rIWm<l%)kL{gla*a||AN)kTvH4LqZrE^$wzgzfU}Tt$#OZlVlI1y4FnfpWN;L>gtyK#jIatju9uYwaA}=ix|Nbox|jPiSX(<ZeA{Mme2!w$+BxYoOQncge!)N6($D9~uT@g!!Djk#WQPz3kT1H=e@8PgGPZBAaKrvA<4N%$kpjcOEty+vM^X7yp+fXk$z!yXhl0I7ajbQ#i@OmPboB+RRqP(vT`G-s#0SRXqhheK4=lwef|P{|Dg2)qdvHx{r8z{0SzH89hJr;-Z5GZiT~;}W_Gu=U20<@W92)y$t0^L1-P1?@pU~+5L5LAsN8kQv3BvZ0sWms3Ga80xaE>}O7Z2!l{#88+Un8Eg2U%>XNzySW*?oF7UVF_}2Xc&;+{4p8)c3TrTmX;=i<5p!hPchR09NjOVul8$GThMlqp|z`vH=AB!bP8FpUwUI($a`XDXjG>)IP{w`$ZELFN^_TFV~z#byHXQMR){iD*0@t3F%~|2ot5)GVQ{0FeIT6Gk|mUgp&KhgdNE;75BbUo=qD&-2>-fjCHqyzL!=TvdX?#M?lU_=FWM1Ze^Ugi7`(LQoj8BKhF4l5J<2f*Pk*_3XJ3{m&;&N%jm0h&osYa9u>RSswvD+U{%6z&zNJu5tZ}*!s;i#NMAnG0rZAUI6lQ$riPRSB4e#Q%ETIWX24ag2h6NX;t~^7kq?A80@+cYVh%t!jtPa=cF<<ZF^LZiy2A?TosRNli!v6mVK3Wex6E15cl`i;0b$<(G7nU~Na8)DySU{ImU=S2aXaK6Z=8rz-%;|A6ik;VG#VJkZ;Rk5%D~J2umBA@?g34{VF7e5rIx8Us1~1RLV~vm7CYVw!-yGkoovXNoWp4o5Q3;(*RUt)Q)fkzp<HQ=Ij9PE6NGkRC?CM1)Vu|6DO_5Bghs29ONMfBKerenwC{DI^P6|Qz3M(4BaC>{%fX{tQjxK*B~hH|!GBi#L(kc1)I;HJtDA`=#lQ?k@VjAY4aD5OBlZ%&Ze>8xNb;%M9y1Q=zB4_(=)w9ZCSdYAjoH+7z!Gz(A@OjN>gz2!!UDGqi@S4xcYO!Y=mWYx;9au<@2etP#m##`E&WM)W8}$>ZmOmOcBQh{$EWA)_6EWo+FWwW)=!QDjl3Z^@E+IT_SY6Jm-odFf%5<PK`Lwr5rk|t_?jCbuDwNs=`z|KXYw8z@#B3FoZ_t-1vis}&o)2X=yGJc#M)7zR9UC2VO!OvD6H9j9@0KhGdtj7D(O`tv!*h?>9!SN2(=$72G7+GbW?vp7B#HVF_sQTP+!ry0IvnsutSa30@7DvKU5ISWx1tPKwu0JHlZsg&yki<Ny#e`Sj~fEosKfm%(sJt%#cp~CxT0^!&SgCt=iJHpnhz}dgz5=ld#}5q=bDK4^)e(Fg`T%GYEOU$Z!k(QG8dVm4j~-S9mJX*m>aBJfXZG8{pnMZqWa#;N}mdo0ndfuA5OXDtD_}4pj*4P|&|bXX^b^k;Qr*|JtjOW{(rwC)gM_^CG_m=vjGzG+6}M-)RxYZ}@)NHh=gn%fP7v(nw=BhTfRf9F7(&>-z~$s<2om!^v>vS&eMrEYHSzdI?qNCtGO;C3^mL=k$iSK5`>+-KeKeQK}{8Mjy-DK3oHOL!=WI31KW9#fo50O=W`W`!<%JY@mpfB-S^j9*WHjZ}ijkQm6lfc+Cgo5yZ-hA6`rw>-Is1T4{lh$gX-j7Xh^(BoHDSq_OZqQj}tWUa-zFD;UZHiX3dy*HaCXYYx6nFdbS!Z0f=NH#!gqqw!%Xr?osg2pVK@S<7By@Sp@Ge3FWEG_6~ISy;xN)i$!Qt?Zt7OYKdFWwo+{EUb2{gQq<2*C}U)HqqR3t1lpF%vU~Kq3XZ9uO$!a6<6jHMhS^apLu`LDDnhUZX&P4<Lo1Z*bo(9AnFDn<1Yb}{<jRrOPk@KYU?_JTV7Z&<AD7BI%kdE^h}(GvwymI#9rrI3l7O=f`I<7-j{D$>S5(knn^WIS6^&n9j9Hgxklhv(mWL>xAWH*hG1>YVudzR8%oDmM<g+Z#DY4A8(FrlN};It^N}-)MvE{@$t>244{a+1uOWj4{{(g!7(lmj&?*IxXKN|9VuercEw(bqGMzc9GRAL99|i?6cTN(*n$FCdeWSW-@YnIX3mAIXn244IdmkgGH?u+0f88Wyz7ZKRXsXm2EHXZ{o2%alQD(ww#Hoi?WybB0+MJj!lEBLPKpWtm`?qK+NW9_gZsii?Qu$?CZlA!%68U2a=g?UW^z2jtsS=uMBvA#C0YJt&LU*zob<v5?aY&PoNWVNp*P*6zF=6Q39A)ZM*F3}>4kC_6|Bf$1m>rU)6u4U2Cor%1Rtwzn8Gx3pMo4Gb^dL}BYj$$u-y+&;u!wO8rmU^J&1Vgm5`&}@7PCv!XQjE*B@>hd%W0T+FiT$Xq>OX@B3BoEjN}3$Ie$_5Ff@5W-v33-W9!eeiWX4}yDen&QOvz1(V8>ON(*V*CX6-QS>5S&&{tzx_-qc_4;y-_5D?X%5oF`;f|THWV-j}P%mle@2xn~dFIjEnakgUp(nv~u{rf(qTwbycNM(f1<kcVVcMx6CLpJ!y`XnLk@c4~pS}X_B!EkOkx-oo(QyG9F6|u<+0R4ub!vl4Ip*W~egFz6xrJFM1<h1(iws9p(*tfL9WzEoe8r}<a{4Xv+Anq81rv@b=V!*WlHCR4aIM$xIk#F;gUb<k<j9LWin+ol%pSuo>GiQP?7_R<7kC@4B)p@l-qen@rBKo)YPM(>*zW!kk!yGzjw{Tzt=+Z9z;7&2_m5LvWUbdtjh%`^|zC1Aa%t@@}E{i#UmYPpWrTPsoXQn~e^0GSu{{^4zc%$vW2S}LXzre=%Lt3Lh#z>f2Phgfx^o=Wi_t8lmu^JtaAGd&rR&A(jVj`O`dc<esLKw)2wiMHp4+f`l%mAn4Nbq_<7}FG`AEef-m6%7@b>o%R7(~_zD|rOKjnK3^z<PhJg!b6TWMesWe*}zmpplD@T=it?9QQ2W<CM1u$k(I&&VLaJFSmVf+VY#ZHujjWfD}Td4-uw6UqOV3OMKX{R-$UuIA+6P0<J_G;WFYw7({q{M4`in2PDqs+L2k@K;I09VY)VR#{FA~<komGf|qK1;|-<Pm5Hb|AFR3}$n!uM(m#6}gfx{^>aiS2#}n{w65BKvNJ(R2ElSk)+J+t{qvSNnQf{r?c{sh1XBS42sRL;u6d9O&F375;f{P>=@Pe1}eBIm?G3-wGitP>j((m_v_X@)zE)`}RgZx<VLE0%*r@tF^^Z+Jm8s^4t8?HiVE4;p4l+U%f6#OvK+hAo}c6vv;T+@Y2c?FXCAJ;zgFPm0V)ZklC(0J9-61o?<j1`Zp9`S|nQ#!O7+>AT2`jwG$2_*goV3T_7jj5T@KOs^AW6#+-ccnAyx2WwSnKr<Ku3{}X=-b#L4Y56$zWJ29O2-zBS^aw@fZVc~;%_j}<X|Ew@PN!Tnq`@NCT1=qF^IG<;pxL;9E&M}Lg?KS@94Dg0vs(=*}P7GG9b6>@#9yN?tqG4#dXk<ATrF_s2>FVMD$R-V~ck>@@CAbD#4LIFlhk_;5$-r!jsU2Yns=12WSszv=#J@IXTdf?1OWRee%IsofTUv-s}E>Tl>)AJPIA3yJ?DiQtK;SZqg{qK8t|4S<cWY?MWed<1G+m`FNUUZi-#$d%KH@h%Ft4^$H2Af>}#&*gaiCPjDzZ)>37HW4NawVtCn9OPt7z<51YBD^DXEiikiJh?l<an8dvG@~DFH`l^n6ERuym{`inTZ5<O|;W8bTBK;XNObPUyQWo@q41Pma@I}J~;u;stvKBQ5o-_s);b0X5bcL@PYpbnXFeUcWX9>=U5S4JJ2vdU#Pu4RXKe|qm1kd)HSksVHz@!ipC~<)!rDO(91wj!ALMr{8ZYv`UB_%Rg9;!So7_A&?94#}$s1JC?CsK;)%S6&P^tZydM>X$5C-YH7aNJCig2G5ESSSUQ#%ViiO1#wUc{or9|F#7yi3Y$U>LzV!m5U)2QMdr3{l*J%_-3ZSE5Rc-E`<Yo8IQFsSOGcE91?OMn{XYS^hIZkLU&5>c#9<$5HG8ZVgiN@v_^ght&tYzxRfWd#B>52;r9)K2no+e*q}(<V+eN|-x*RdMLqgAuUb4gwr<p9+a&H?xS>oHWkg>rQ5y{<yS6YZ-^G2Mutdq7`Xh0~HY-9ZK@m{9SBH@e;<f?&#01M>4G>|Tr6`kU4ndhSdEfeaWunL3RZ5(gLQ^5ZZycoY&Au?`4!{D6`B=`F8?{_+p&mvymW~zQXedN5yABl-V;5|nKDW{|ggTPLUg@}@14qVmNm#k({{ataTXz*8!Pirf;W1k;hbxX3D5j3aoZJVAL0h^dzbnTh$~_Y$WWB{Cqe#El7wDq39l!z6MX)4aDkdE{h6>7)NfabLJfQ;qV7{#G9j)UPF|5o`W<f8fW<e&_a8x99`KSnb8VD`-FjEPdWKlcuHbi2PlmTpYl#^shd>$xAoNyaT&;Z^1+7KOzS-cZr<8@WCDLbd~AG=wKj=UpwlsR?+a>HimhFiAl4W2F8=)xnt@rEu>v**LY@6{C04-y>w&@e-^cA{$O{7PuEPTXb`UU-soi9kIOL3^P*6vPPyLgqNN?<XcCCdLk>wM5ZPCpUtm!eaxVeZ_Hm4}Mx6;~+{pT(BE?py0k`2V+{^o!-rGv#^u7OhsLG8LXE_W-WD;1C}%SRN7?Uq~*yw1jB418as9;rIA?J82WT>P=`fNBfHY>{YFSSp?3ZPoIloISb1t<$Z0Sn1xL7R*6_vLOuI8|qM8{}SpP(Hsqp@DWpvfg<t3(Fp<1N6L1K{$(k}PR9(RD~Y)!X8l}njcbs`KC6fdFJ<fh{lN@HZq?$?rkH#=ASA>QMhj--hBFwc`sMchM&Lqo>x$uv~(-@YeOB2Hcy@=srS$3;<g$6s?Io6|tQzFc9vv*fG0049a&_Lej8E~NHy$-2U7a?ZLLHpjf2V+?GsVkOVRD@s+M+5>#*;6wODI;j#yrb>{?fh*j!C#e)Eo}J8q>q(ZyblioWBOUbfx33_~|JlO^V=2Ge%9DQl=52J(-=8;P(-4Th6f~$$f~!g@XEcj_q?pa?tiH=CV_oSnP5!nT=s}B@%mYGh$U!xhp1g_=HQsv$49yVb03vCz!0SWi=LZl)9ilNg0pz@Pl1sK_Gi!Z*l3ndP;3y3;g6K;}{P|~5S|enw?Me7lDCuyMQqv35C7>i!wW1sp>~>q{AcXA1u5!V1X5v)sSQGvlwcLq(417Gk8({MVT(MhNlAzwUKEDZF&G3a=ZQP^8`yEdwO!%DWY}Xh%A&&a#qu@@i3Y{mnH5AwBtv!g*QBbh$uO0<lQ50i=V?)s8Y+^q#H}tguziL~7j8%Co{Kb0sRl$EZUm*2vMu5eo1t5%)>4R+K+_Ajk=J?cFKh3pBg}WmbgWiOOEEF~|j~0EWA#}aj%>a&wkj%|wX|;g^su65N-q1&-eMjmiP__r8{iwv~LtO&Ou0`UUIQw;g2%XqeB26VUd(6nT%=(T@9Nz0q%;r+j4y%E}wy^!pg}pjD6as}~vpI;4jmNTxeEQ?acRNUx62c|ZUGyGOpj3d0TqN}`b@VtYP=va4R+ig7sUp9j$g@L<i1kI_l&UP!w~4-qO<m?A=qbpUmga7~A$DNaP&v~K)=fSAy_lxa1C+E}5^_U(@!#%#bX<Ekln)j?moaWm@&@4W^SuO6DEVme-TzoRt#Bvt<~^+N<4kJ`IyX|6^ii;Jo^6e(l1{N%e#L3bI7E4tBu)l_AUegteGv58S+uJn;vjutYEsBY_}zt2-KM6Y{;E)zuVeZ6;~)dd!eT5ANB97$-7o&hy2i}J$Y3q8Cz;R%yp};PV?<C2QH!bfG?n@}hi<qa$Q}fH>wV(T981M4ktf_QvJ2U0FaL<7K0U7n)sP}m<5{?Jm3(^$DdPM~7T|k{O_PGae3PWf|1X4UDZo!)VEB`SB~)8`m0;eFu+~sgD@$Os>gohM35O*V-GzQ2_jgqk?DLr<omqFp0fcBkU1tH4EnBg^<d{3}<Tx;|KttCW8eHK=|9jj^dIqV&z%B)mZSU)Al3z7hBd`Pl+r&XVB92@Z+E(09wNJOxTq;^pWy2xQ1zjr$S~>(pD7B7e5bcP6g>FGRUcU~&D<Gq<YP;_rO}Tcruejq(*<6h^4}BQh*Dm8uBAl+b(JA?Wun4{>CfH;Kn4hM24wiEc%;woFmb<!E<0jc=b|Nd{-;Cv?&Y=oeD_+L>tl?iqemj09=Y>7(gzHk6=S`VgQ~uTIQ~-#dWjYb_<nwvGt?L(LtPD;+@}{dM8A}$$oy5;5^EzBDJFZ`HhqNcE9qU-Ag6v`-t{7{(^Z%Hcm9Sk;ZXXNv=2VA*vNecB_2!{q0k04biMWDbp(Gf{lk77Sv^_?u8%l&)9jwR4X7$Qw&8Vzdj?j@gP1Wc`4_*N&L`Y<Raphqp+kcFl$w*$Bg^g7*+^JvFA2pMy<qTzO_4&AumVVS;E4fSMnwhRn``h3TFcmQC*13qSlKpfUN#_&V5sWH1|K=?xm29-A%>i>_w6Y<iY?AWuW0Yr&CB=AD3zVdb=SlA0FLx~?!i!aSP!7<TzZICie8^@rq)u6~e^P&%8?D&L6EeIiZV(|JzuLE6dd<QmqW7#;l8E?1NcHxjl-Gp_3qc6o`BCyOsItZE`M^BAKr;x(OEMAd8&VaRhrV=Hbk%>#riO<#>pNvy&(|MoZeZ@)jB1Sn6xR)Rmne7z;(N{SRiO9e^TA~4JljdMUE;}s0C9BYB%P#W7@}#H^mEJ*11W?^*H?%Rl1p@dU-MmR&vy`JC2B71qNOd4{Rm<`x_dal%oIIUXB`RgXwp9l(kKNY=Z+~g4<&PuV#TY))ZzYa&KE^y_xBYwBfKP-Fu)VW8;)T4I(KS|1_~PQd>p-rU^%r!hGJ+Ixtb-|_WPypl{0f26aIf$b(7dP?IRpG;-jb<lHKIKx>aSEcjq-VsO{6oNGi$R@{`h}2p_1RS&L7EkqBtzLnJR~^QoM9QC7hD;Vaf8c4$G%?ApPET-8h;yE>)wupF0mY@dL)?&}zy){>#Vb?XFB2ZEsG$9eqM9y3966ouU5x&a9nXT-?nu}SDL?0`j-pr=_l)w{R-{0p{7BT}!3D{fL-bYgx*1a(#sNoDnX=;}f3Gwrp%6AfX9RBz1;N9ji~jZdwOTqXf<W`rEvY=5~jWZRX---bK37Zg#3JOMK%j4RM<fQK<WQI0grtnt0z0wFsBF)+=!Vs(@$+0BH)8+#Z^(hd9M6ts}NZSoaWvMD50p$owE!=M*l%C-U>d-%5JNwptI42&3b?O*i)v9k)UQ>GB#g=2_@5xFWo9|ykfAZULG-ff0Z2teFH+>%{;plE~VMF%6Ze2O_>8m5GwNJ>mhJ~X)$UiXIt=@!XheI;cE62Meoi(_m2K#_j{JRSQo17>O<X@mn}=-UfiK7SSEmuzW_VJfX&GJ47EC8t8As)#|*t}AUkLZ{Uva9g51aJVc8N>5Bce8w10FmdFkn_ZfAZC!eb1eO&4BhI{jtAZxel>1*WaZsraIdDmIMm0g;$?j6Fpb}6f3uU1uNPSl<sxHCQFb$<vPM0ffRhL)74v<^ox@g*Fwaer28uqfg)E+9X<0>Kr>S%<UHNacD({y=w)mecT$j?LnYg?bM<P*?uAQR8q%-e(Js&as*vJ*XGMp23=U8#>S#30kN1(+3%g<0sy6dHBr7UmV%*KZtnkotgT;b@L#&ANpucDe~vu8kS!<!6I6dS2h-BXB3?b!@7+b_3~D_*{>{AGp5UR_W1vF{escER*A*|NC-g+Q4^x*=(1B0K6KGzM+`S%rp^&GyknhYl9!6d8sQ92WrT?S;i4p{*jeqYw{$B*Vmz*7qebRO1xlftH&l$gu>JNbapz)pLr8jutXOPcR+Z&xx;2LP%nfE={*FDRv-|b8=?j&(F21}Fi(lYM%O;kTN8KYPOR9&(w<D99$bzGi%yzbEc^?%AIxS3N@9e~VZdelS3XTk7jlVX!_%SNjmpMWmWBGT(pR>wv)x8^i%JGI;VVOpoI*oa+-eOxDyOTtf+-rtQP~pF?W~Sw`4m3OdwC1#bGYMhynoD(=nykmJMGcpmF-l;e!+pO7TXbmVyGA;w^jewW;8D8yID?&j;#Gc$5B^fQit9yz7$aunR=t*%Ja&a)5bCa=WR8?!)zQyycDq=`0EpfRC(w8!>M?18B5+w4I4SdB$Q|fBSL>ugn}_w>?#rzB%qC?qk-e%(n=(->i1H9>5Kt(!0^%#(JFx*F;Z@3`o`}9<E+5gZRVgZA*hW;bXUJdv_72}Fi#@^d<ON64@)x>3qYW|L_Jt_VB1hmU+SGa#kvLI@B1G?Ocb>Dixs-2JAh9I8cVY3Yl}qZ^^XyMk{3D3HG;Bv^h_UlFlS#>G5XZc-E5qXaGZwb^TE?FbqZ}3)sP1*C%Vl+4<IPDy;gu&B<W7p7t~w5UYx8!8$|PA48GyKVwf|dS!!e}Y#2SzY^Hpo4+sA0PT)~%6m4$x)U{|AFVP-1L_ecgaQe)@+X@RQfSpXH+^4`;Od{)d-EN73Orf|}!Xa7E2ctnFyEu9ie8<LOx6oB8ToLM`oL6VgklT_N&9cER3b-i-V)*=_|F1$TtTmR<s%T>UVOdC21Hog?t1ITrht<Ksghqn7kQ5-?Hf2`ANVyBSyjJaz>l@3fw2>wYO*+$hK`yzOA>Ov!gy7cqS-&GvYR`$TS_1qt${kd*=c}S+<eKnU@t$Gt+myu-7^VYe`64C?zP&5qXiszpN!C6$CLyL(N2|yrxu=PM-4zgic4YBm^{pCZkEpbpC9KIf!ZaB0b-IYU%uNCRd4!4b5f&44>JzY7oIr^vO_@ST6$k}UmNg8Bc)^)mkXKM)QcwW{-D>_Yxn#m&tp#hi1c7$m&Sv@ULfvS+%40MF7R+f%{CR;qdxb0&S^8X1nwL+L%5XpeI!ZUsW~k0uvpSlqq0U)!XB5eQ@>FQ$kQald3&lPUbD;&G7i>Ye4`u+R+8;w1i!=FUSgZKN%L?7romI&+A=E$PgvFIM1_b0DOd{{F%xSjS$T?F8eg|fD@@oVMFrP;aV0Qq>P!oa|`*)r~T31)>uoH`B_QcLrgPzd|RHwqI97@-=a|s(<vjOwL@cbNRfwW<d7?b9iDs!2v<8PKnI6<7^vgL2YmCdX+;n>r$E!gQ(3GY!|C*U@Kl0`~5;VkTZgN67Jggx@TFoDpqR7jJ$mLJxU8X>VP8)ivEr1KgAaETC<YCkIn0Z8o|*mGB_+R*fiPe0!M5_Q&WoYaQLOfHyUCU<S;nOdXZP$I920z8a6M$lDF(ZxpyC@Bwk)#i~I?z|y=bcO$X$3x0*50ep3eJlOfqn|@^wP8_m9cA<cP;HjX%+MFAJg(mxY6|s#sXE9$0CrEkB}prVZ7+>n;pv-lXqkk=_%s2e{o=gcBw&{1$u+y`CCeAUaVplnC#Kuuppf?O&+5hyKguW!4rD@keOjSy9DQ0FAFtk;f-N7}Dai2TKSk1q+u&*f=!}=exoX#75P0VQK)Z=duw+H~dZIir*{G}m*spMqo+p4~dMr#}DF^zQ5m59TDcq7HG>Q*o$#&Kd)X#7UQ6{YZ5~!8lT`WPTZZXI3ji$=U<8(ckl?8n$IVUlJTVdl9{vnzGp6Bh-M8t^*ZT62~leaY^s0$;U!k*Efc=Wc$DTze2$}HhMg9aPvCI-s%CdG5~(&)^&@&YZC4K0-4+0g(fIwrdH1ehi$qKN7?k(m&SWAOZ6RtC5(zlp5BY-H9H?UX~V^DNjmSA(ekaW$KRKN$AtXt4{u)c`l%NXoY<QdTmQlux}*%&vO)Pl>%AGDq>*?%%|~G{dY*UX@BkNaLq4i4(iBQcMpwH^p?RFf!Blb%g@kJ-RK1NJEK3qCN3_8xGlSR<7ZsCjSAGC<Prj1S3*q&2w2syAExS6yOw9G#e)EB>)rPq%fclFKC|a1QljgXV1Vh-*@jDYlx**U*zSS8WPmOXty=JQITr~%Dp|zBQ*Wluzj|N7O`~UPRo%oG}YwoMpuqJ$|5)x*<(@g91{K?Sx@}a3xJNHO5CHmNn0pyA@^uwV&lEi3L=vmL1G&g!}GLCU4$}+vj&7a7%!UBz@oMyOun)OncIcO>+<dNHI*kV*<3l+mAof5O;kLlMQ~dS6g2{2Ct;wJ6Mj2w+{y5Z#$nQ8_ZtdVnM9F2J}fVmvsyoIBqn;X3|55m6jt1!UmU;gdc^`QveH^SDn9ao&w7+h7(35=%8B0Vdvg@H6(#=U0~BsD<%H=g_|nLGiDzFTuuASNwG@WI|IKqkMNXaU&mckc5P&e{4zCzOMu^6!?5JEhk;783C<K@llx!G{;OLS_XG3FHncEfIT3&TW5KvWx4HKJ-gi|*1Rx3J*aBJUnuM{ZpI1X<|TmVe~3}v#vh&q$()GP_(vc6kBn&7Wj;mFE8p>f+CU<j_uKJV|5r5z%i9kxwFZkysdM(?89pXM02rvUh9%^ozJFgc#v=y!(!WOqmIVrq4&<Ss;kJzLWw-I<HX**FRziNsfUL3`V1>ULUvAOS5|;@*QE72tLAr!h*XdjOw0(3<gTedrM_!u%zQy-pTRP$$pDC>f2pX?LsZ5ysExew2qs)r<%&RRW;bHQ!9K2%O<_84bL#7wC5hiumyCyH+v`r=o(L!UXgZWtV(LWMLsqN`N9Exg~{RN1ZXu1>*r}EWz=4>G5vwoWE``Fks<kOsslcDGE;wi01IQDrJ2kxdWABN=C!JM}$MDnH8-;^3{e%=6<p_QCvI%2}FV}!hL-|V%1PcBp_`*-JCJ<jgh{Dr@Ds@of~9!=h@g{7hI_jMgR*>ZfJ@_sEq)pIkDn@eL8Lj{cNx(V<6_h!xpd6OGaz4u_(f-q`1OS=rBm&%abqGlY({O<0QrvcnIjR@`3E3ReE0zR&bu|V)&n1y^K3Pw-DZF+9w<+evL~M+A+p#b{DiLWqa~~ibn6&T#Mv%Yjbzm_WOlv<8nON@pk}1ct2arN9<1=zq!#!P0BHoa(o34nu>3aFt!1fO&K3<Btq;1t~aQ(E<yVf_B+HV>1X(UkU0e$L6<%;%2XUfCDgOI2`}vrdQL2y2O@G1Y*Jm>w3?O<zd6t0YNMDyNizr!V(KE?Nx6#eceA)BiAL^AK)6LovOzDs9!slA#SAMQK2v;~Cx;f5p_1NH`F!Fw`9se1<Y)!p%!H9aKK#H$rxB!sDle_c2aljS&qkg0<ccgr)qX+MFO_u*zXJ$?Ye7MCS$YdE{W5;@p46<;Dj%Pj-=9xShvsPzh&V<_=uPf?W&FQqU?4+9Xe31UBq)Ukk@7$dt>f-dM~%<|bA9D(fARo`lK1q@bwPTdP~AEHpuDGK1n9^I%*DOL$n>KopTqk5lwOoitdw&ATp<wl5sR3ioSI`NeNiUUfvg5IETL#L8{$&3gmm3LZ#88={22fgGl3_vteLB7g|7Qbcbd{-!;A->|NWP@aA_dUy@NMVl<UhDo->(-tvAB)cZRTHgsux(<Bt0aw<G+<?>Yn8gwW1gAGZjDD_)9R*u)+^x|m}SDdu$J;AT{M%i<ZDJi)HafJ(KhgV8!J!QhnfA>?s$I$nmI2sO@n$Y@tu$<%QA9EhO1roZ1613mhVX>^+?5IKh3gn4kxY|GfPDj5kpjfa|rA|JR^nN-c~6a-K~XAROvU<8!zQyECMs%eY$H2^@l!pz1;CC$UUUYW7OF41-PMoK$#o$qSE%%+J}@|ohn*Q@PL>OqHM2H@7lNKA{vw$)LxNH(~{^HO)m0@CV8sYn*GW}F3pf)-oBgSRp2Fs<~duwW3Uvg9Y@{v<e9kH(1Ka<(|>Z3ga|zXnkN&sH#Bu2D=VQUJvByPqgnH$(meCs|?OcG&j(G7P@dj5=R)5F<1*gk@%^^-{owyO7a8;hO<+J9ax{c3cqC=`=0t>7ozLn`y+sT$H^F@l5-lig~ob3k0#XjDP>0k^Fm8BDEw$L4{}X%1)IkB_1v~)m2UQu*g^l4WbMxH5}kS2SEn&OsnnCh?!oA&a2&Gos<V1#wT1%|8t=|5Rus<(7N}v)cqVrs$;9k8WCE$E?>~IjKlia;nrgVgbK}Lh>|ZrnsaDWB=3W!1n~q=J|ll!#ag_AwN*N|cncZ1P4nFKceP(yE5<t--xyoJu!Rb4Qk}ydF`#-2zCSD}T<e)f@c;)l$OgU=Q7%+zSyfv@;`mHD4NpSDm*d6?A#X1yrx+6VyxYlhG*y;MVL@k)ZNVt)OSE+Xp;H_ByKA{xKfw`;%t}P&3J%3^6*%EyW>O~3_UP<hf#!wUdY_8*++-1aQer>>+uaSdVKVZQEjQVgOS|E%Wyd(N@7IUgy#MgeDo8?SBVhG~I<p9~8+o3+OrxhA6lh|}cn<UX>L&|%SGamIQF((WE*J$s%N<>|%{!U!DhXY3(a|r|_X>c+A4ofk0-r)S2o;hrs(>SVPNEE{zNS}HuCBmSsay&r$B!jhQI>iZ84G1vF67s}hZ`El+NeX8IFUw5MVgfvpS`&)zC)$*Bf^O&q$-^6lX=5ucvH9$i9zX~js@+y!z8Oi_)C~MeU)KENG%OmCO}x-p{X3qw%i7~(<`Q+^zUDii%(np#E!CV=_WhX3>RHG9<dD8rnnLWJt#Irl6KByP@crrh9dL&s32lSNJ4SB7yARi76^xMZ~&+gkSshq0G2GV!;43r7=o6rk)(&f=x|UNkP$mTHz(7x<cAfIPLGH4Tp%A7Ppg!JBJ#h=ynC#?N4t={#w@8FPO!bvQ)gi!B3)coDs${e5#MUi)4EU=gfoF4hR*O44=lA#x1YmmP|AcCopc3)5NSFS;<q`v(zLch2-}*h5LLhxZZrPm|H*PSF~Ek)g@qAdl$gTPFeoksyZ7SIdstnBTRa+u46C%K-ta}NE9wSPYMM(3W-ehNwo)71vrd<SxFt_EC6&bjV{p0`A{OOoNLaL#S2j^v@+LY#vcdT?@aN8y!y)VYZW|(5`1Od*@XQLhAx)~g(WGT;0G-QZl;Ath5jtF@6rXg$<5o59uh|lWES0vcljpYB2N%aOgdObG&v{&U2$NO6XWTc1RNsbevu8fmVL$8fcWIPL)nb~o%V_drudmRS3%Ev4f;zVpfu~ecHqck7n4Wke6mKDqEO><Nb{{P{J%5fuATZ!AdjJHBs<n)mcn7v{A2#iHNQms=*yG^PgplJUWTmPXc|e8O`Ju=@IhsFA!WrrDLJ`!_-A|z;WQwo};eWJXJqR0x@@9<^@fk^>{P;PGTFXSU&*4yqXevepVggvx%swM=QRjKdNEh90dK@G3CD^#oRy98Js*>uIip)w64#0M19sBekeZ+8_br4<3QX(W!ji>@ACM-t3iG2&e1tS1I0atI7Uxc5RJI>6E$YEo%b7TR?Kv%a<ps*ILL~-OQCY@#PQdcuJDWgrZ2>Y22;V3&l)cll0pw<a<*~w=Q`%)p96MxE1Np}4gJjbR<_0dNzB+=#wRk`Gf&JhsdwM?u{8014h2^^(fc7#nyB9D@r;wJa%3mJyI@Z{_|<JAC$uQY2Bsp2ka>!3m|2!K8=#0oF`f&H81Q&Ilmn-PK=mHmH~Q%+n?pnkG^a;t;w^R@L%T=uSg>F*Gsw;a72--NWq{o^ZUhFw)%(Y%?rBqKAk>~#*J9ki4+`&qT9y66Nf-mc0b=AJGthe&0kyUSviECi$<k<>%-=r_>V5><2Lx+19E;rKi2@e`uyrNo2^V49M2_p&T~jES?o2k3%=o4~cRrz)5>`>|MggFJYu7||-p3OOFlV`awo#K|4D?kE&4vRA`KXY8=3tV;*ct1;m-d3A6=(-&U^sxzk7O6truxS$k!un&rN_KWL{7uJnL<JRW2Lwmjvpj>DlRVbQuZh1$gN7PfOSqZ&i|6@@~o}oG(YJwW?ZGGOp2OTS%WZ~RXk7^_-{g}%oXtnySzKKliyzscG%?1m_;G8=GPLGr>C*JzMMt5$&>rZlzP6{2ChlK^R>!HwUbNr`$35uuQa_+5le<rP$n#X(&dY#}r<V`hh51d52iu%bOQRJ(TM1G6v7#3wz;P6@vvBwY=4fNoC^!m~LaXWh)YLK-@D$t>ea-=q$w5Y*&3qY;4X8`Hd)Si38DgL0D-OGTX2M7<})#Pc0fiEVqLLjT_knN{7-UNAl{xuK*X2X9s_470ZgAJbER=$kp0B!n>MzK%ug3v2PB=oW*M&-Y);K?x|4m_A};p_HR41H{slhA@+@y$4e6(5=Kd?Z1zLPZaIgu{t6aSv|~&)XJ*m@*(7Tc8I6fDo3B!yd7gE2)_{?{>%N3K9vuvn(Bw{XGQA$C^2jZ~;+P6P4J%wwd)O5S=Z8mK<tbm*L2;Gqa9DT;eL*CAn6Vv#$VZ7S$)nc9bHp-t>@by@XE<4@qO!@79(qWOY9XqV+CnFU&!|j!;IdgR!LM;@<q!R5x<rDCVktuH=h@Si`oKcwzn1ySxTMgSSMj{WLCgHXTWTK%`~pF!KRyz@LcoScE-<sMrh&fJA2Ch4jM56;2Se3DOh1%NHw}p$ytqq_}L2nv5CwTse2lVol}7^nX`Bz_dp^juY@7)c>`;|BrbvXiX^K503iA#E=H0ShH~4?L>Q)V(~ph;#mwj`cD#imLThd`^_;!#<}S2Wr>)m=SpmcqWqd6NhW{ErT2pvv?pz3DE|4W<0{HJ80a^v3lNi_%$WTdjq+=J8dFHV#$ohk^`lHsHIV*J=F*xETk@hf-{Z<!G*O~P@JEYMYJnRi(Ty<LDkY7O(9D8}IhoD@;`a}qs#NETIZ@deya0dn1_@Y#)_FJDNkx0E0kuqm&|oKfj6k<RjM#0?&tQWsOTkptU4p_LxC2vy&}qqe-h2*u5X@Sx9$FKe?<Oc;-i+Rk$Ro95ne#dea*Rq7g*TzfuRWi2vV7?TJgJEUeX@i{3@ACI^usGVU5RUE9LlJ(0l}avbT%QAil350i?5d@$Yk4ga~372_#kQD=Slm}6BzVIyZY*dwciR%h@jG==?NesQg<fJr+m-1aG1$GKw`07M4T?~wwJoX)udYFj}r<C>D@PwH5TLdA%ZgMqLZWh7MJpt97(q$N6?8Pny*qwuxXQ*+%FGHskE%I!W=O?Jm?taBV}M;{q)pIC562U)0R!(rsfU)%s^?RXH+SAaZe(lP7sS!W^GPuWg**o`1UMOz*l?08>rqEvQG4>@;FYYj;4p3#oNldYmV@J?V8sffGao(-O4Hoi&A+%7eSZ`M4_tg4i@ilA+t2jnL0rZE81jGMDal85PKe%V?Fj6I_I>k-x&>(_WgXs^9ae-X%w<Th10%#qsQ1@LdE7qZ3tgP?@z`Zx&=qEJ6;-ojLD>oEzKX5TD&cQjKSgy&-O*EmwLcq{y+>n&v?EAE1ft|_-QJkDM_{;)^RVm-DB4Ega>&|Qsp;8sGi2QV_V~ae3j3W%%FP(c5g*Y!FxsC&NEB66B+;&1H`sgp!0I()$Q_D8Hh<m2-t22;<jlLXuo#hmXCI5sEtGnE~xeSA;tDWZkk}##krm_i}Z9)YU@bNY1TqBLtU)_2^GJ_;}~Dvs|>o-2HiF7*LK-*sds(a0uyHfWsjUFSwW;3J|7D=3Y$zSaN}T4t6P^D(5qxpQ>~#ewbDqP<KQ@G;jMXY-9ftkHpKqeMI772{*Zr9IOqDW(R5i9iv=vjRc&a?I%ux=T@+hy$pk|-x)oKLd~m7$KAwA)c?l-SXbC7wKGx|^yM*EQmj?gUQ9pLfIeq9A<U2yOKah<!0V?n(to{Cd6zV(1`v&`RN|*i$Y~X$T!BW*!_2!*7S@ErCTzBM_37*=MW{|j2?;M;Inz#~XMKKAUBDOx8pe|OaCc?=EW)Kv|Tv@*-uOM^7KxgtHbYA>d$na#i{Du>=fb5ZfLt*7Ds7%Wx;Mykav6c{<zXqA#AZD^-c9CrloFRF1MWyW{^?9c>QknAs4pr?6)VxnvlJF3*!cic)ilo?Bs(J_y2u-X8JWAo$l?2GJ=7njMYQhxMEATwH<=FV$DkQI^HCSRW3d9`(?v44cPN1wcASPR@Oo+(QaYzdMelM9gC@eGP0#4apO9ph$*l}>7>JSnD2PYkt*B~Kf+t5DEt2uMy>F3{sLg73LDAq0`qJ&}zDpNAPV(q|th&zKvF;WSm#cR!#7S*nhh{h->^RQSuDnO#y!%UHhsmq)}dP%ZXnRH)Y^9vJTsD!T9gVj5Hc^Z(O77&jm1im$~6R8;{H#C9a2!b6n9R}QoS8|Bnk#aoSdP`j|PrK36zAom@drbVo%37$+kfy3_#7k;8k=GS*oU7o^;uk)#sie(GDly5@{=y-HEeEL+NtH%c=b|=I`c8<S-2%)lm2qRHt`)fN%2VL1=cybs>YcB-^mg?TQY@|_n<{B_+)X+yQ6|YJrFz6lCvq^YIPVpXDQ&@I^yN+(7D|d=xLa>hT5|jigo)Z;97X0%Zpe)(6r0B@)XjdfTGbetrj!b0rIJRiXq|c`RF|uKLE!ep|Hx-zLC-H!ek+g;sY9^cOz|e+SK?(@8M=_jEN=~Cwe=B3OE5ubP-T4a*f!JNrSrkUuaQoz(3CR2351=OBFtpYY)t=sW=HzKQI_^%N^>Hb3;F9;`^gWaYOMTzAeU|Hk&_Joei<ThYj<?uveVMNmTZ2zf{PdyJ62K}xfM9N$mH6pu1ufGnKH2#75IRL&Byr&;*y7{Zr<qUhRC-06Qgl-f;3tNGIa@HJxq*y4r6Y8B@m@k_b&{E-1~ygvpmY8<B4LGSl|sGumfbcCzuns(Msi5n0YP~bij?7i_?Rv6+z!)WD)`!)+J>z$1VpQoWZ0J<socH!Hd1zn`M%myAnMI?Qlou2)2IAaj*tb`d!E$AgRpk40kjxC{|&O%OJ|OX{@(-J&3RzKH1%yn=0GjqVR0*ozf;$!Xq|FHQZ;aU0k-|-H1uOOoYD}dvO$ECCiBYTK^<BVfA5cr4=D1zCbS9pneJG$M)YLaDeVU$Sk6o-i|&$2`;ZBSP-UWUoLOl_Daa5yM1yPtJHCr1M?wr%I$eHz*7yShN*iX@l*#T9OoY@)rtfB$A*03n#AKNnO1fRy-0-Ft|BZAI-)X%2j|DB@{8miRxX!6j;)l3x%kGZ9S(7<UEEmjxdAGf*gOqKCP6-1QqH5ze#k2P<Zq%f0FH@881TbBG7S$pM5naf%~YFLP^F3wcf%0c5f5pH#TM~3fhoc{I$=~{<?JG|Q418G)wG}k8W(>%{IDbz29d;kHj%_SeMM#q@vI#Fxl0km?c%H_iEkyW;R29P+1GVRriX1O@f0LhDKug9#$>%oa)pte)sUS^;I^hkQtlZ)mUg*z-N~b=K7~rCQ1Dd9EZ*nBU@Jj66+w(|QtPy<G&LM*nOU%Dct3)uq`KfBT0f{Uv23vh;p2%htQtc{*H)AA<;)!XkTV`i7m3{56Slyf@re$>vDs${*3x!^DoY-ch-4fPAyKlg`8=u%Kg|K0yRGM-sX0!pRRC4Po!NvNM__&*%uNy0p(cdwsS|VKoY2)ozk-B~ZQ$ZeAODz328=*EDwCF&Zm%6a5X+GtWsdy}1^1lUS6JEK{<G#a?#VD%EX%MbY{!ZZFG?U|T4awMzv|F<Mr&}8<(IkcwOqis38I~zg(l2SZs-VeMh6i~JiKy-pKOm-5%_Ck!1_+s*7r$$rR^9+D%4-wDH57ArYg=!gQ}UvIU|6deA(41{*KnEy!`f9+bJ_flG6(jR)!H3@%>4-*bGjhrPM|>7~#iE4C>yXWGb`kO)0iM#cU=}NQ^V(T_Z2?RSnl)UXS-5U8>!l9$2sybONG*0LVjLFDlWyoRA#MP!_u<?LK3jhXcCnTlc_*$fD<j*3i#(B#ER#Yvb0U&RW9XLJ|}h1Obv#ybOsqH#mVmvYu+6&Fk|ZJisY|+_scoPSxF$fW!r~?|gfhfX2L?1MMtqMsy=5BfaXLg>^_pX5K*KM!7rctU^m%a@1$W6Hz5{#s4;`AoVzs=#u;|uc@ZTNU~Id+{o@j;-;9lp6l_-EPqJ-?`$w4_5++qGztP3<#p-1FJxk?Q4m$8d2Cu<$FBxJ9EkXaM2#=o6<fM>xy%E#wifx`Ws9X@+M+QH6lH1EA8^ON$_;`PCabXa8_i6`18BcgHlL%zqsz01n4Ov$m+B!KJo$h+!#ZN7YK~>c{jXsD+-O4tEhh|W)%;UYo+D3*lIGE0;cS=|`V#tNcUI6@Bg+u(#SY^`mY(HSxQBpCev6{YRoH3oz{f&x^Q~KWN*lj7*+9tCm8ipkT-}}cw6p&shrs76L*=H|5`FUuKr=A?_*LcxZ4KoDO%axh-aKWU=QX+eP_p!q-Jr^(0?1#up&d{l593`~C3J!i=k(sT(;S5xcAek!oy3mu?PW`AUoD66mD8|o)Qw1TK6*$ymDp}`CZw|SUJ=<uBtrff8Km?%9ydpaRpr={LkbI(NW)!W$N~>Z5yk|dG`@TdOk^XXV5Edr7}@Z6nuwoobGH(yRC%omN^2tZ+<;Pg9Nhs{hAb2yC+_!f&AzDAV(ET#Z_~rA^j4Fh7<3}u@bpTSm+9qJ%25U{3-=Dq%n(z3-3qhUF;wTC!OB|hj4~WL)Lix8MU4<E?%tvd$xBX(G9(F$%1tQC7zC+d_uLzkuOnOSp)e3di3H995H7K8mbSVW)DSj<&zp%svpVFm6onGht;+4Sc$lW!$tsTdDSsUrrqKejm1-eA8cWKQw_Sg*Sh|xqfzzh5$t0#9!c?y9Kmg3ICS|lOiU&D=KuVRrQ^YEF?Vpu9Ayw{9^Sfv|i|p9fDUmD=uA-?I3_)h0Q^d%P5ddvPnUZ+ivhoQjAp_TOQq`zq57O{wx9qyFcz;jZsrq&kacVrp8{UA{np{9vLL8cq=e6WD=bix51iT!#^+0|vgEG_=<q}x>4dJ^)cyUWGhJrb!_;+dJSGe7(tq*e%+>T%GznvWCu&aMsAp;Y8`+S-&o972#(0CtvN1@c=yuJdvZo|zHz8$FP$weF=sq&Wq7G=zM@AX&~W5T&Wg2nehGJfUBefST^C#!LEQXW>-is3w~D)+p+V{A*UEfTEEb|jY;h?<>hGS4p;@wJ0fL`~cibg<7H(*Liv8l2UnQ(8(-VVniaVfFGFa-PvqF&}ALBmi0u&ZwQvv6asX+h;`(e$oLQr+hjzTK>4sR2Lr>iu;r_b<u=T-D|kD#DG)UITIjC!ww0JQBYOx&Snyvo~ug+ve-dzg`)z40#34`SRoqJY+6uo3K6}KK#G;z7C0)l)MwHxuZkJ(e;tQLZY`AP9GM(x03UQ>%UrqK#{T&pV01lJFU*A&!zUc4>wUFy1}+d2!9#G650P|5#uy!@OpectQ34zue4D+*y9t{}aSFp(1BU@nM{#%_WG`43hv42FXR*kicXuvDlECYThhe(2Yvj!aZAgpGi;~@=B5W4zJ%}|Tqix-K>9bB=OV-$_SjioNOc9Hb4{kL8ny^S-+Af$0eHmMRgz+=uV-#@15M3+z^^`DzNT2T%-dfj-K+iygtv$uh3^<Hmk)*=n>NC9FuNmXK<{;eZ)c;*FFXlb*LnKX*){H>AH2{U~KwWTv&O}fW1tKXFM4@TqN1<qOz;}WhYvQT*ig3;ieY5JO>$kM@<6>xJ^ZfN(6bd;9K9404OhQ$qvVmU$JK!v;L!negG{pJz?m_=b;suYAQj*?qLKpxV$8W)pEzq1bga`#Ky?wkCtRy*HJ87zFjK&_UrQE9@!jC`$gHTU;NU;$FE;}bsDc}%T5$ODFfG)bQ04VupSM2;T%e3`%i(epFG~hvwe9^IM#DaVY?GY%n-q~^Ern+R25%HJv*CL(Ux=yoteD-9^8W4gS$vv&h60M(=2~)Op6#<ng73s)=xGMs}oPf&iv3{4~%gz~W0QN0Kt~x2!J0WvObrdRU?G<ByVcq#Q!vM9<)SsyF?a8^~TT`eg+S=YK|3R_I4V!epYz!V#3t^Hbw0EeX362nP%7iaz!TlVr4%t3fnS$M-%@r644C6UTi=o?~9@9hZqOXRUY45~o#BH3woQp*sU-v3lWaz^WW7(51Jgms&BbX91UWrzaFxu{wcOIyr3jK}o0vpND(3I}`8~aDOwGY$nmBqXM7GgLM*Hrzi+?Fi0nJ){7S~-tBu~T%ALPt;UP(!E}x*eThzxM$PA}=E#T`yO3%~ELKn1jlE!t0$BJp}0vKj5-va^jPfKvp{>9xgx_9(|m5HI@kzoW7FXH@x;_uJRb6eeCzTw-P!JDPJBvYMGVIm><vz6%{%u1$f~{S>U+%T!xf)mj4p<W&+9nr7;8bar|nEut`%|Pfj{PsL>0q^8rpBb-qw6m)GOt5l<lMBcRaofEqCnlA)XHzJqfl*oaTmj0{DOo=;%|7SWYrc>UOOK}pTXFvg5DTxh7zc*pZ1atZWG=j_fULb0k!MxA&7*&#WG+_SRSlW={hMPOJ>WBZ%;xH`G2YvETazBvox1iYg;6Flj=_U$zbL3#3Ti2yP|%W$!jACK!1f)W!)ccxAX2oFcQA&HZ^E_m4)QvHn19UwT{=|SqO3N1YzA8F=k3P!fL4)9|`2Nu|wm(!BGbn+ijcUmZ0sxRzQy+d@3GTrRX_ON12bA1;Yfez{9GOZ}CGCO4858SM>bK0%LeVUb~N#Of}$94_*bdv)n^G!ZkbPbPyxY3i~|B2F~2?b1_J|NJUH_UiSg%NcI@6OL4{ZWhCe{ME@L$e+Nw6*u9O1Sms@sP%+pl?LqW&3K9WSqkR#=~9$UkRnH@eh-el>?@N5fNR^BQ2^~E=6mIl1SDHnu<xUvjvOC-Bbu#N^wo5fE4ExkXu*IgJEn-AEODA0cV-zgc}xddLpfUY}zS2>=;M@z{S6<`z^)Jt=m-(eN!A7_qRiiBci`G5J6HR7vQU5Jr}wfO{_~xxUR2Q;EwLP<*P()MzGqtO5$e8B!jJ#PHGg{SPrXEn%W2^Z!GiE$`K3G<Z09c7&OUI38;TzrKB#ruZF$cr8iX?IF~VSwph-SY8f8(o=K96(o%XCNwv(L(vpT<)20Z6?o;O~CIwovcrv5by}kBvD1C^VHuCUzs1~Vp$Ssp$PK1cHwSVL8n*`If&-IxG3M@0R6V18RBsuH!%#*PRZ!bRtAHFK384D8GaKbzYQpe?q#Erfb7UV8zTICE1*Lc;b%5o4X7_W=s#+v+CDY7bMU8Gf$_y}g%Jl?ip=IuWN4GWb`XzN%9dPU$A(pPc=9)k|K%W)V&ng6W@aBHOymWB3$#|yQwqjvAo<yznty@G;X9*WQ-sYHMx-g;51k%9;!nP!ANjb9E)PN2;u8IOv1%xF$k)~uIvvm?WWdM3YEu^C*c7M@QADhmtnJj0scZF;Nm9dRc*F9_raD~A<UB9Xz}Dv`JYT^q4=gPU*|4}7{a<FpbDJDeYHU$@rRKyHbvySs!zA5<S1WW7%K<-T9h2i|+GavPVH>VK!Eu~0H(_B%mk8Ws+y#Jt{k=xf<->s`!{-u(KYE3s}H5|MfMRKOSxw0J>ClE>`=3^-yrh+2~3Chnq@^^DD^ML$g44T6#xU03L3H#f{#03@$0`1WFerbIN^j}9?#)iUUnUo&@Aol7ud%S@!iZu%~rM53cA-5E-5krh!u{jF1Di;h+XdO~M4s5OMZ<fr?~@se5sODGN4I@uIfEa0oM?;4Y+Hi4qeiVOnhl=b4nizyPo&|3`|1F#KdylVJ(m?`1*oRF8Hb{ZB{R|yfz9vddOP(s2Rgfy+N!>@weSt!v&bgVH0g+#-{a8i&fF9pe$2A^s-{86P>WRWKjh$%)&wSDjzt=|LP@`$A?Cw&L&H63Ck^tA_(UT;#R#vMFUSPh}&Py(9gG#lgHcFtOXoOtA(#kE`9%ozJL{$;#OvRJ53HGl62)v2~MDM$dPw1YxXOLWGNl4%onqjMYcvWtkx$=K{)Mh{@1nUNrEmNK@yhYMnh*UI^daHo>xDj7iNwevU&$kGV^lM0i7Y$1JkR|5)g;DJxr>DmJpdQTUD$7aN&d!sG%Lh#Hdz(`lBh+RU+G_gxV#y1go^^{{_a`#3^<ZyNYjk&Q%lSi7|l$_)bq5s*0!&TbujZ6ccBls+_;ecd_#4i4P{TjoA{OnvIq)?4mcKj51W?V-ZD4eXe_ByQNaiUn24|PqG;l&UE+1B_X5jAdG;Ufawtl*+&gRM)hZNrd21xv^|t^@)R?qPvE^E9C(=qb<7dvB-G_m}TPUQ0N8FGvx=ZT$9_zfGf83gP(>Pjf=m;lYQJcZbv0Ikj`9IMJXpPv}UT0u`E4&H5?3@Yj8Hc>3>u)=}dx`EZP!dY<dsq4bZxv`QvkpDXOh*o%Y`X{bR;iNL2%oA9Ik1hd7vyit+M3=t&AID|#hmmUu%SQy`2kq)btN`|0A7_WWGyGz(1_pt#*1Gp;JUyJpg%;sPx)uKs#zCsVyP(i<zRh8;h0NS`Ahbm&nU#`p4^_opLDWd5?r41Jp8dKvxqrO$Bx_1S`$`}+SC1Tka4H9g$;Kp-D)g)l8Q9{8nZfKbcJVs}G@(l0abVR-3XcXdr$ov%$*z{Uf(mlhdG@hecn5;(5LmGuRVcUS&#eIFr@w_s(ND4gL7+x)o>=KFb4LWR5@=S4KA&6oXn&Ta5U<)2D9yr&=r%@2LbZc8cq72}m)(V>dX)NkxVto3V>X_c)u<r5-m|Ts7lkZ+b+0F$FT;~D3pTDi-x#stNd4!IG&<z%%5%6F@g0|_{`?JV5(zqaA4zHUz!k=tP&qQ*7kn2^^-gKWz)uq6#@N{Go;FpKf5_Nivogz&ab^)9aw(~o+7*Z(Hv2x#t;~rY8H8fFMW#}qJ&{4T{i9;ZR%2mR1?jPuwPKG5c-UzUPs=yg++~20pZ%+lsk0fFT^1@^=X>VFgQs;LaC5?BfJm1cMMm8H_)0{v`O`o$$#^GXWXFB=(%Lwh_zxALrFCki#&c&4j&zak&VD|@e?s!s<gmHk=bSYRm*GU9KY+-;hpCSI%gDTp%6~sEB2!-+T#!(g-Y{<J3xR?2`xL*DxvZa^ftG9WX9_L41cK7ozVYBNDtY-Rwt34{P!?m^^)<FR6L@le~X2={NST}>s>rSxgs|plE>IZAul<*Pq>>spy`)h>@H_cl~^&(wZEa1B?>K}IyPWr&u`{9QYfCklB$kop)Z`}mw{ivLqIL1Y9C?ktfvdf>noKaq@Y2()5Kf);Ixb)mc<Cjnw_;C?qHO=43W7&Y1A(4P^@(K{gIdI@W+C7cv<{xyWTTmq3@tS-f4^!_F>DBxNP!J*Lc~KKig!6SXa~igQjSAf3@)g~$9I<_mUljcH+m34q7ccuJ$fhgW5W}#|YIVMR)HAX5f_g2X)yOMim<rs$@JR??(~_zcVXz1jeq|t>h>iwL+$z2l4%(cz=59de1nFa}G{#w}q=jZ1uq&hICR*bqQchGr+K>*PdSDi#gv=3-2xo1_+;6_%Fc5N3fy0H^SHXrk2bynd;e5<_u_>ww&C`7ccx1!D9cCApKkC$CosE5P<)nCpm_SA^sCp#Kb0g?AKdt=BUmWWT*=uHOJ148OQ032;heW;^yrh$ApZxt7SDN2p<x_0FQzrc6DzX#y_4+7NI)_=Qe3pS_UUkpNHh)G#dQ#epMl&0DSBqBC1U!QCFl4h*>j|dR1iMY$%tsCSnu=$O)JvJW(A32yqC2Vv*~&M;QyJAdLksY?4l-ccU#7N}Q-*B2Ww4}PTzO<!0|6b{q@g6r;3-j<Pzx^ExoTYL?WR_&rG0_??MO?KW7+0Qq*6D~$tfJxfqng52BHY&h@~mg18noqJf+Q!WO0Rez9`qsMNjFIwzL$Yaj2^&y9N=c*m6&CpTunD8(%K)p924%?W46EE!Ns!9H^uB?~c-8<DF^l%^#bSpA6W6B<}yLzv|)Lqj1K^1RZ7+JmxU{pUa3fWjLs}5NWpHXI|;gP!M-X*GrEYrcl1D&pX4MXf45X5$-X2qhVAsX|we}+nVOO`CcULcu6v4KuUCps_E<WxfwVJ=a^$C8pI^J*ZKi$Erc>Zm#QywGK%<-<N02Fzy@nGmYBsLApN}%Ki)Fyb6l5Yf<d1fz0FxA6)EG^oq7~Dox)L4z1#s>;YdVCHW`;kx_E{ZcqbcqD4!pVnz357P;B`Wwrk|f(I$Tm#A;K2`x&e1`B6VluiH*#@VO8X#<b9e<|hOrzIz1Y)}Zdpw$PD{DfA5rW|sXcSH4GP)d+WdqI_x8=Wo&^#^s>C7HH2@b!jK%7^@cJrX5?L5ZWX`&BwRoj#f~=IYy*qt>QZ$=wx6;E<sI%%+kjlttXw$ri=9E(#VmvZYzKapUtMpIMRG%u0zvWM*p1Od|8^}D+BL<4U>Zx@)woQ?_gNv`3fl1lvch8_Dq~SPJY})Qwr0{LimAk4pcCaU52AJVKY9^KmzIBV<V8a=5zth=6uri-`UqrCXW+5yNAWO>~{v&p_!1@BhZ)rO}euCw{*fzu05@Eu62;GzwE2W7C8Eqx@s|~8Av<UROvnwc+&^gjbH*PA9-BcB@5dgDz~oD^>Rc|Hm%KtZq*t*1B7IB<XMa>laTwZB(#YjZ~@IGud&8G`PYeF0VaSSSe3V7NM}o^e{naxivPsMe`r=!NM%nNsg9}|i;Qs7L_2*ISj1KCyFnQe{uQ2A<fKRiw?=}Msf65-l!Bs7j!<US_s521Y}*HDdfRYBV2jI}ETj4=-?6?gt!T7=<$JbZ6`*FR#l!62Zg?w;#qwuV>?<r(MR(uug)QA;f?qn9QPUC|-xf9!8za%Goo&o6umr=|%XoIb03fOzF-Zi!1lFL2+52I;C^0jw&ZPd;1nVU;VM}Uju5?`+^s%FYQz~-Cw~%ASnHS>SY;!W;`D2SwB$et#4>=zwQH<_>289V^dES5hH&TIC+AOUfJCa~AO3w71zfyq<jJs|%LFh0%%Kox4>7cY|&JxOVOXo{M{*jLiyfsaBcvuYVy4%A5<`8Nf6XmdK^uAAC(DbNZ--k%LZ(zjjdg%X>J|U2uAuP2~P{AbD905vIVLLlgR!^Blpkx-FBfdRT0;W<vg`;V}8c7B#(1r_<V;+gQWm2mg`431QrUXO-jeXWMam`jy(6x646Q#=3rE-}wVYIn`&t5YEc9CS~craf@Y)Y66^yD>`j!WlKB=s3v-|92B<bTJE8|er^ZDUQX*Ej}B`Jwsqi=M?3*P|~O7Nbi>J$9H$5C7Yf{S>2xD%q??UYTWqHV>=OkkN{cOpd^gJ;=3&LU@6zFA?gq|Cb-9#Gl&S2z=;=@?`NMSr;ral;|?mcs2rlPd(k+s-aV8Xdg}v5_J*fR08WK_fim-R6f59swWtE$aVM$ajrlAA~D0`E=S>ll@)m};hsG^E9Yz4ghz@)Llf5NOLg(g7w-=s@C@GAD;4R#Ia~4E+U$&=*BN3Fc2yCqM80&ki0mi$UiGd%+~nnqtxpBW>!F#vV932K#Tk{gQ10Sl(LGzjx1DdsTFSKL6@!)5a7y^t5iEUNv5UaJrsu;-ehd)9)REn8tZYJqn1gJq(nUQo7OSk7XSU5vK^7`J%GPtJVR<?<i!vI$Cjx>g5}Dqm;F^#(ZOzjIr}!yMw*ABAy;r7y<M~65Z$P68mRcvNAs*^W&zI3TYKH%Hc*C{9%564g2bB3f4uJ}4!fj4Wjt8^Q=E9#SG^1Qj+gVi<^FX~LN}MGX<m=ik6Z1@LtZ1l4&dAa(kEa)cRK)D;xXN@Xjk5PT<|T!@gC=nhyfe|!GGTHCpkgBj0c<A&oZa+wqJUe6%4m$G3@LLZD;uEsy_Bu>3td$)ST|%>n%Gr2a<e7+JJF2BxBHPOG2)1hYJG+CvGPzzXpZ3t_2}UYxDdXuR%pV|$Cp9}f?;-u6_-IHp6s~e3NYB!Yx6p}8kfTNPeTzjWfvUDhv}&XVCe60>N>j+9Q4(XiRlvAVbkTQ>dycplXG2Q9x1v`I0%SMK|f@T?NHS=7Qt`4ZS8MPl?TbqDs})4hrbW(;HHkE5DfViS^F)(eKLT*0R+#b15jR^tyxa5q~8Dw&dZu_U4#ibwNT~1^0n(8D7s_5v-<90F(iRYnj@j<jX$Yw4JD6*v<+F;iz#Zr#RVnV!CQr3114B2Jwzg9mUjh4brqIgJA0F6?guP@Aj<aazEN%2&FWRbiw*gO*1vQtq+Ls@B<d=4_CB+$*MM@j)}Fh=R&Y-Si;}+O#-5%uEcl8Y8tOoBAVeL=>Rx7+1#x1(;zQpOwPcRPqjWF**w4NA-#vs;J~-|^#9SDHc_#oAarfub6+RT0@*i0lfnh<_<0k%M!9vco%yUGw(U+qjFw+y{eKO;4nJCi&5t&6gK6vneJ@GLOV;yGD%*v7V0p=jXRVWS={GlE>2+Hs~&rn5H?2XI#GOXaHl$yFR$9oJvq}5vDc{kFIm8Na|6u?pv54zT9ddH0_J_0oy!?ghsc)@vK!r?cJ!JWJkCGzVXhf>JiH!Ik43OuRc%zx{ND%T39v2u`@UCz#e1trUK^R58a1b>PT(7!;l-p3*tnX=mr?>$)ENdIrzWkrevggFbfCp=PN^LX^8qPIN|TlS87`eqP1N?G|m2{LKG7U!z%eaBuyJ$jKSTxGvV8yfB|arBTu0vrs^02f>kr9$b~605jMd&s7ys?&ya=L3;b^h)!*!?K}@VT9f+Z0l1HUPXiLq8N&ha8vsEgNmQsVG%>#yc7F@Devtr;Vbr%R;jq==%!1qq@<dJj#3v|7EHA&FNrO<;W8sTl+0l1Gc1y)>vPiOmDH>!zc6PYiPj|)>|?vYZ`SlmC~Fa>%b+6TlM68!HBBCAMQltSR1%!J1(MW8l~mjCvR^<E+*VmMdd$?xP(m6<TB61BYZcug_svHAm%1#ESKd$!EEXk>p{NPGgfllq)@SqnC|A?>aXuw<dJDqzWY9^G5M+s#T;L$!jZyNBsoBoMA717pq#nZ2RoZ}wXuGRImy90z{-lNc(L;l&jn3LrX(@uxvwTImt}Lg;L<;g9D>N{LpbRpITL2X9`${BrtPLn|L(um-<iON{!m%yVUY%D&0*|{qix$zN!}q%D*Rm~(<Jj@_Z644AHk}w&t~3KUFmgm;jFtHTk89?4`m}vRKxx*VOo7|lu4T+K05TdB_0_$y9D#~D(K#L?6G1xyIx$0k8FN$*=m4;qYz7^ARt?ab&;w4-l(jihorvzEK$}})Qsz*3A0Q4%(Cq98M$xMwbx`0oOYRku_#?!6=t<=jw2_D<(s&&zCVc}%3Yr4_d=nOb@Mz#nK+aDB{H+68+vq4v;E*_NFw7x_8D^M)eUNs7KhRSBHs<GADI5D{6`Kov%-3FXOaraa-?&RuBPdA+>mHT?yoUEGD!aRTXG(9G2nl#FNPrA8IKs>eU;?26YXT$sz334kN9>?p6Uy$(l~tGWQX$c#GL`@N$<*Gr>xp}xyLz_bXS+G3>V2bbNc1X&D*RDe`1Aeq;>V>rO;ZCvC3JVXI^m=ah9>O|50?*}zm$?v*ID5SxvO<6Js;im@QfZOe0Mk7+I+-l9Z-d+HVv!%4W-oSe=IeGGeddYwoaFA<=jlWG278tqd&FP+xmP5DGDds%T8P0zxw?mCga<-UgPr)KkD)!1vjMKSP5+kCj|*fXhXW%RPuB?;MZqXdJ;yiq*s-q;Op2RMnIQ-7MdCUFhYBp4LU52M(*?Q%l7hZMv3aIqg<o=^nM9@(o)KY12M6h;;WJFG1fZvh$0|x$x-|st5mnl{pxwQsGIM-sH$pLCQ@H=Z0EK_w>uxFQsU|pC6~!lsxkeNb@(YO)Q66Kx1DPdi%3*e+K?P@6Rj<&G}YL$p5F8xG?7l8tHDSNr*pmL%0Bn{NMqBV&2%>koV=?yE1On2tGkm{?0eH)s>pZlFGvC*M0_xS#O6bz!%>ffC_~B^A!THAsby>Vn#A6umzvkj61gc<MH^qnU?d$;Ji2$pd)6<_-Hgo&-0YQ<-br^NimIyjpiQ%+?pEq<(E}gdL5Nu_bBrr|kFb_FR7y4R*nX!iHI_;#<7eLe>{>Nce;QkNS(Wa>>P1P(v98fb7vKLo&Xo{F%lSB`P{UTK#Ah<%@3YZ08mkexR5L)4O4q$K?jxPv<v7K1qPUGBLm|Q<@4{M0E-jUIjnp0Fh(y)%a7MnP+qd4{C8`l-kbr|}V?>YOXcU*lLDqX;ph|Q4ame`|IrtPgq1(=tOe)<f6gLU=-ri%D@G%c&q!QJGIM_K*6{7|9t_49VZ!r%-vj7Rlc~GzMoy+f+^5lVbc(dZm#dIOasw-DQWC0=g7ci(Q=N5d}pU-Dj*et7x<GZYn^vh*Oa;eHS0v~LVuul5Kqx-s@#%YiujhviRU2y<|uZ^V}Gj3vSR{*JcAyFJk33)oCa1h{=2i4uT`%-<oLEHtpJ#GOes`8*-)pDvbDi$&6>XJg7(qLN@bYO#Zl~_0-EYeg|uKSecQYxKJEM0L46+!$H$||Yq-RR9z&gUsOA9lX;AmID`spvHJbARr))B2ZhElY#?w`TuCj<H{-ij?%vhx*(Xt&I>5_7<Q)rVg!K6$6|ga>+!xxn!JYGug_2_2{2a6scKuWpj;JUazdQ0N+~s{!Kz!G7<6^aRqIe42?ihkGw2#(jr0#WOVD<%Xa#@LaTc5t2t}S%Ky@y$dBRvvFd<hv<W4Y@NEeehnn9V09AMOtA!O0Yg?#d!m2Ho^g$PD%}hLNg0}eN@gV^b8??Fw5<&z>6@dJA5Dy@*AtXeIcd(vRbmd_1P{VbZItCbAwTBg*VnQamBKI-%M->AG87yi9K6OQx)SeNS-00YNm4o^M0~mn{)CVg!Ag~~E#GpaPhq*yD_~31Hz+eFa3LLChVFMQ#m^wNhM~7AM!JHL@U;{<N1ti>Hx-Dxc%_x`-Ols<6x<9cWjbN(#gBXT+H0p42;gb^#e>@o}Bji$@Tu@}pCfIX~2^1KX5sQfxOv?(dtcXxpvVKg~CleVZRJuoe#M)n2O3Ship%Sk%;;hi`M}M!?t9zeL)ZhI6EB}({FkN{=LN+5lKsW*%;=yEu{ZFmC(%yM;;MGXaI8G-geFD--ARQqg6bMqNE$)`{ijNfP+kHc(CnaWH4PY2MHZdGKc&<s}$tV%(tKw7Xb@lOJw~E-4RuLMutdd5nzirj=o=Rxz%YM-`;==(GCDMvVx5w>xII;tdq#Q2s#K5tf8##eP!im+p6;6rbFsH;F&Od+ET~#SJB?J#0bO~1_B#SK)FXI0->d`%E?kI_FixO7IEa(LXin`UM{@bFUP~Euo3?zF!Q<a=>TMsffrmfDb%`m$RbD_q1@cVV8s4BiJ7c4X_By<@QXkuT+_~<|UHzj;;ayarOWuXOi7&M=3AYzQMGhYNv7-vtO^;-&#E^D*T`(5u@$M_R|jXyt_d+&X@9tN%m1&CgtZf4bx)kUXHwlk%z8OyAO)!DqOqXyd{Y<V}3YD_o(Ulu!LWtNF%?5gqM-Mf0r*WQL|lMSK6rjlp<j@PIzJ;o?sK11o=%)Z2N_`JPKh~K3lIUw9vszEj4vqlwv^Z%jwb8N7_D1k++u(M+2hx(LW6By&<*mP{j3g1?@ur~V!l^t6<w?>T7wdb;!w2uF|r~KR86n5Q&(2;J2t19LC!`{zt5sK7LWKlxZoou0w!!R~oCL1?D2$s$IUP-;{?>_HL7-NJRxvBo1>m?eEMvzRD@O`m0w0Uu$=UT9j*?YhQYi-);*v%-0jf8>$ktTAXU=It5N;7Xtsrjg(nkCUKq&xhb4zv7zutT|gu36ZwBKa%FTT6p4P^*wI#j!_9DqvWqi}IGS-OD7GQMsF|vA!-X+4Wyl90;?zCf(8MHQFiJ(<kZ;!V%!8b4or*Q_pE(Ptz$Av0P2`o!eeEYLYm*cw{0QWulCzy%a53={644+@g7#Ieo?n-`!7qCL<G$7?UiTm>|g%3`=v_bj<-9$fa3WSU@E7ftr(m7y$JHT_DX5c#9fGFVG@D8U#zxKrj`Mquc@Rfcc~bmGAFE)Y#y7kq{yd*of$j<_IAoa%h8$#82Vk65UNfUjthP)F8L%JLvZ#f$2alh@+}_K{^@j{Fz8J;y1gZ6WECpCq!7*X)0i%-1V9VGk;&?edQf>_vJoEakJ&TFzUfPP->LQotsAcE_ZiGIxiuT&X1}lxfi9)hhZ2tA{$`NDu%%l8WRmh$6U8Pw;TIwX&z6rY%H4hd-C+i6f>abqY-FMEW~j<E28()HBIt<uO3sOGUyz$)ig)KPAMBmY82|D=XccM*{m0-*1k&FpoCu~ZQ8ygoO7Bi3#U&T<9jKeZkj{^vUw^;qFA(IS)BSjvf;FidfyYy`PTFN$Cf;Y+UVY2;deft?-mb*v@`$R=L1VV)UrH2{h_;CktB9LHo7U_b^f2kUG<D8=y*i^sD%1BbzhE!rFxE$Q+}WsnJsN3wls=r;n0G^=Qj8GT<Y|-;V1Lq89BHv)+ROaozZ4IBJ<?r6ulp6s{0~MO}&y4YCMfot|sMbm;{-!{jIf|X_xzbI^|xP7BeMy#4-2f^Jas<0{hE=*#FJ@!o`Xw-)BlxSDqnp^W*N3ikq{m$+%Y)EUtUf?^2g9A5){lJWt9ys{dd!@d_1;E0e)~v(o*RIl1oU%{=Iso82mE?nw$RSa^v30;xf$MEQy(1r!OBFaR7HkO<`AcrX}@hG`n9AEaT(Qwk7-2!rKtOp2%=oN>evM+_(f141yPNdh>f(2NJ0%<JQTN#onb$XX(szefaKaW=!fJ+qi^7<xQX|4|_)?w)R@F+ROYEVve?ovMOsVbd4b`)Ud6&7aI4UG#Qit&q#qfhLSXhd|1|iP=?C#grVmFi>6AO)9Cd-|TAA@`02lm|5&9p~V2{5&eEpKBsLGxDqMQESlEPC0am<V?i?7$los#ziF4c86ct|A-edq=XWWD6(2r?lziTWi;<N_YY`xC5n`ARrgrg>^#eo1YHE#IVaN>2%cpSon4{t(Nels~$H~@f_fwHB&o)cl84_a8U>H7SL>qU>0F^|i#&t*qRsjWohH<-hx5rlKd1>o$T9q;kuF^M{CUV(jNzQ@k&($EU#)#L_6s%rIdQ&lm2{ZLoz$`l_x_P^$3AJbP+Z266DCts8RTi;Jl0OsL@-o!ej7Iyk{hao9XCm!ZGKg`L3p<oa7<|b3V(Ko7)4XY$8I?%+r({2akoJkl7n%h!5*-2cU$y29?Tn9hGuW%J*?oy;uJNlOSJBkd!N#6l$bSKgJq)5}2TV%g>k<5A4|zLbS?C^q7n3r-J&fJs^>=mn=whopgOCxd$SA1CFB1nMq`pimUJ6Xzvc6{=fH?>DJQ3m8EzyLb^WVKsA~IRv?ITFhEPSnKY*LVmpa4!i6%<yIk(f3A;BoFSDc5{NR)lAW?3|E(W%WTuE$}q7scum+01NT1{KY7LfhD_O&SY#R&lB6Fwx*50J?t1GgOX5|3-s)}-H+yQhyS+!EKq$Z<DjL6{OaB^&0$+@9+Ad-7&7SJoK!dy3$24-zgIlMQ$|Me$0Q~=k4v6Uf3LG5W~ldzr&3-70w%`G*FoEkti9DqhP~cb+W~vb#e;;5JTfQya@}ft&JC!Eke0#`LpXfb{%i2=XtDSd5eTfR36<?d&|LBgqYrcDRxdW@idPV2m}dQ=v18#~X2i1J0rSFxaEd6>AgZ9T&l1))sLDr!jBlTw%Eq}_s1)ihKDJ{}7tv3ld-?bP-6_Uo-`W)90tB>Qx`i9p?oouqwjdCLbtX8;Yo$95W#*t;8>u`ic}#S|89SJx994y=OpN`=J%JFYj~%~(3nTkK&UB*b;c(v0h*sO92{hgq%c9&kNEXbXI*H3LTIEz=R^QrH+ZzRIR?}mih*e4BK=p{!_8!?U+gpc_LHyiegcT@Wy^sgdcGE)qWO4dw*Rqc{p|LrWx!9+?^gwA`nHT~Wt4;4b154)G^?pL+q2mEhk*zS<9q>E^A>w69VqIzy6QV*+!Q8?D(f-mE3h7En-vqf;@v6293^e@2r_2HH9$Szh#=IZ0u3NP1cJra4Y@dS%u+^VzyO7TkWN(wg3|#SU1F+*=eCdnvX`0*f7iws7qS)1_GTb<Zv2E!jLpk`gM{~Wb=8`8Tky-}}`?YoKEXR{Z)}$=t*uwZP_fiYT7=}H>5_$31vMmBw+6@$tn4lr1MlL}~ZOl{^A3DhLvXsc{kV&V$mi$pK96kn2)cx-40p>zsq}qWB8fTqwf6VqHiAS3i5HN}Xn_W2hdl(+e2#f?z(qYs&MlMJM+fo}659D|FachvG?){;wN0R<jaUorYvlcxmjUoz?t>+F^hb_404MBFV2xo}SI=SMBq?KZTMubX7p`RuN1(vce+rV!Kq|^j6pQCtk4{(2`0!Hn(aD#{YYXy-0QIvH5GPJ5JKv0RtQVAP4Pk@kP3Ya>fGFiM18aakLjH%-KvvhF7T?+|r7DFgFm|)&XiJ)EX=7<@3Yn!@m&|dRHo-5ywEdN1@M?;c_Ie}v+gh=dez_~-L?BbR$(r@?}t*83rVx$J(zkyP;;)-_qjT+l^+al=JU)N=pyMS?PtG4K>3&u8Y53_{M<*7d-hgn9ALq`3dZ`EZ?3sJXS;`dI`=4rumG=j)nK?>`i)v|g*KB5+@mwEnnyo}Y<xOvzvYvh4-d=z(y-`ox`Oh=`=Vcm~PCdu_wedfK%l+4j_)9q4FaIrdeRsK$HM=xaK)oc+_E0v-|C^beLW8V-lq9U{fq)^Vo;2Q>a2SaJeO*Mrb0)PNtkoo`$gw%Lp8Qv2k*^6)}`h8J3Vh1x7bB-xBp^N$Oq2x_q{nZ+v)fcQc?{UN%HB%6c81UzY&Db@2I+)0(UkP`U?0nLWH&p4FtDRm5-fD6SjdhpSH`z3Dr6ITJeV0K<C&xHQCLckQHfYKsOwlA0g~+Q!-HN<{+FPcd*tP7b9^{}dnkQAxSY5h#RR{sIZ=_85Iy4Lo91#)V1+(K`H9l`tMALmx?BL)nB7WZIr(rFaPzFNNO@+X7LMjX42?gJ@a4&tzgGCw$30?{#ZeK*?4(2(IxbooPKaLKCgd#ay7F!`L&AVs15H^~HE4<?iCX$$-t-Dc~d}xlGwE$Z5fw=-iLg&8va8d~QLFY`!kAFhf7OJ%kM+(9b(*h4hU;Metvg9H!;-TYPXyR5!XYMELARO^~ir~a&(a@qnjIL|UxIJ=NFfq~3V5E8kP)B?a05n^ab(n$+XNwct2!ps&ox(B54PDi%bBWq=Gx3?ewH2nzE;xejmY7qI9$%|3UgbA9CJb$jBIFiTb@UD&5sfr$75%{154u1sVVpcl3KzM#2zHB{HH&cTBru$YLMMF4W)20Uk{Oj9J$j|M+Up(uBj~6-(rY}`enqkYetC*Fpc5d+s#9{2f>8{(4!~x2m?w+rebIZ%zhBydP|B1i9|uHSd?C@Q&yBI8qW>SY<9YU?vZ_Fc8w=}(TY0$IQ8GFFfc1){1<gG^B-7)sH-nsC`tY}Hk2tDzu}Gjew{cLfaqZp<#5XLuJvnH$9P&b)b4n3%o85@j>~w0eQCCrdt~GV7I<T*xp^ax00;0t=2vxB4C#FQ&S|OiEqlE$sj@VQN7@@07(T$H61-JD|=jNlYs8A*g^Zl~ZyyL_$Po;1Uef<q5tumDEKb)Dqh0R-dgxv?+OoALzayH8os{_Wnh8^2djLA}b2i?#sRbQavas!o~x7BKu5-;zRzvX^F&P_hw9X%2L?Vt9r;xP^u0zM|{_7~$)tnj)t?ofsZ-Dr{JMg2k(w($X(L_$AnnU@yr10!2Pp=TJhNICK>m;oiG96hlvsCiBJs-~+$r<N6r3d{-)7;df*OR2&DV9kQD8i8M6PQVCmVz>DVo@$opaEfdoy+!YT5T}nvcM%Aln}%<d<g+^Z{Rr!B#68LB+S9DK5cqcE$zbvSx!L^%fx(v4`)xCpYDO7!agQS607T_GrkBn<6_Hr~Gts#9VVKf`g?C7)`!WQ@3WIUYf8D(?yF5EEE)5HxmP_~bRZA^({frF0ZX^+V&|n%Ev+$a~=h1C}(Rl140wHSbdkLYS7!Ct=Tldf^Hp`VG*u0g2K^{H+s2+i$@qC*c1_cnRRfm4N72urg<cPhL?96x($nCkre_JUJ{o|}zm|X$n{b9%E<qF)lTJryAkZvM0^~TL_MODoih;}RQB9nG1sQ^DRjXn7B_@nS6lL9n99H1b+++*|ej-;|rK^>uC-_LU7XmCo~vBf=Z7Do4c+MQI1qFkJXxDOK}?6R<FeL5s9^z`<c;e|DmKqnt;6-YOFn~<AoAA|lU+Peu}2$&Z}67q?IaChU&2juxtHARw6Qbg~mbdrX{OSRg3%Ha!rzO)!i;c|nA1aJ0KWH1W3I*gs84YVTET^sDz*E8{x8F<nJ`l{-zv3HKYDdWJXU-y7IF_hrlmr&<q_6x0=VD0q%tZ{{+#nWMd8N>}GlC@p+G@3C>iFAq{sCI)dRJeyT?WXk#I20(K2m8dn*o-t{Ukn7TRbIsl+ge<@g?IM@A*9RD{e$v+TY1w!&*z5e1>_-OE#%$xUDk=UJZdQ|))K2vtfQh%a63%lH<(Oyv-FES@!6ttCk5)A!92JYp7D|&UNDZpiicjvvgz_~s(bysGgav$^>B0K_Xty|ZKe@7BRG>~Zv@BC9IKcQiKciQ%z_rq2qpNro=Kdgabl#tb@_THv>UOL9ol^(u^t2PMux_XqV<bMr|LS6#W{D0)t%zU0!8mv!*@za`&o!ej#y4kU}hvxju`n-8!Kt)E{EpHf-7SFBPT6nZv`r4?g9OmAr;0!BQ87gWnjaklR=<bPf?!Ptgxg%EO=T~H>+%n#LA_<mqC5sK0M7yaY$4Hhclfjp3hLQW>a_bBCN0a#+0{zmP*){lny*o7ti%ZoM>^!?}xi;^c4O>P=fTi(Ar{eQszh#Cp}z5eW84cf-C~uoCpY8573E#%((ouYB^-kUu$S@Pc0y~(BPcK^+hQ*&GrD=b}BU1A*iJS7J3!(5)Swpd7zu8q`UMa#$Hh8)x9i`Y1|w`%28h&FYp4N>zT#_?1K5JscOPr;)R+hzkp)^FwpOY+6$>5J<dBq+zv?gIA@V}TNBVjXt81YJeP+Pk9mmh<05!DOX?81UXa~@o;ZrQI*80#DJi%<<YhYbTO@7#FxEab3hL-}NtA}R?i*A~j{Xrz{i5ve=efG*)!N#^Q9FSQFaOqPxjw}V5}TrWvfTM&aqZUanwK{1M781I)>KfStm*RDd_*F)Lu^A;pvJUn>;PEvtu+pzgJI(ZOqkqVG;JGMY9LZ<T=IK5h)(dDl<GO|E9yIA6sB?5L5Z=Akn<S4;5T|6Xy6E}jG}G+#z4-whiouZpC7)FqjS{8H2P1X?yJ$89O)OV!p~uBGR$j^m-`RCRCFNX=Z1u=H94j85dF*f*hQib+QTF}Nl`wWas9!zmIgI)NsC`7C(Hu5;obQs?^`L*yX^8f7_&&2FKtn_K-`<Ceton`N%d_hr~pX?MO-qGsSS;85bQ2CLT$)tEYcP^Z)LnGO5-9{SQK68?yDEBQ|4ZvF+5@9($<0H1n5w>Fg8dJ;AM9}PWKPuKIQtVB?Gre!+0zum;&4A?Q}aY{=;mqw$1(WKSJ*hWpt19Igrpv&yyiqR1@*F?(W-%OL7w?wLouMzj&gQ0R_-?w_bQ_I#=I69wD~zBRsCKmh!LbGr$GjZ0GJ>9PH9ESt0;Z!(77@F3hEBRbQ=Rv%m|=%a?3=JBa=C)vl?~v%{py<qx>qwaZ0R-!jXy<sIQ8zApEn>iC}ibZ3%VSc1AXkc%udq6m3KTG!bpl=}gY>MVYg$8#T|`SvU9j+uD`10Hl=N58EEK77*r6x!sXsYWYKbNrw2$&rGF8u6S!4;1!?Q~NE+7EGhV&ZM@eH26^9TeEyF#zmV(Hz|XAU@C8TZYZdA?N3sF<L?LN+M`b$T4&^AAmv0{)+WdhQs54HN8KWy&LP}Ml=nIv?tRm+hL=yB{Y)MyWFN)&GHGvN7ylOdIH{ck;t-7;V=C6qeq|lN4wUQXJq;#XPW9k@mMR|rKfeh5eJ|Y&Vmw>mKr&QagQ6Ue!}3lKMt*s*QAjTHXprg`ymNaj*DVnEAf|x#(Ayoov9%yvWH9n~pYHur>y#nlCv7eCjE|)7&StV3a0<9TylyM&ezCmHA<8#zL_JDrs-cFsOaRL<z6xq^Pt~s?<CFHv^0yUw1=TSa3&+)xiXg_eYq&yeQ8o&RmqvKfiGUnqjOe94f3&Q*KC#98Cr;>C_*yoaTluw$DyvV%gwHY-KW84Lu13K!iyWWEO~ICk5k{uwz_eyJ(!lCyVaw?&EYX@TA~)(lPmN(xr5=RIR&MbUsy@RRr;*e#2w!B=z2czO{QK1sg-k?y%#|kq0a{k<qbNv`q}_FC<Tp#=P&*QT`S;iCcFokI<Hjq!Jex)Wju%;vndvB(Un<aWz}YCUUuRV#C*L5<<NzMfqVz9Y<>!6&Dk)j0Z6QPq&1bQ|tD=0BWldpys3de%DcX0oOhLTD|L=A3;W|5(>^jX4H~{WPbxXSj5!P!v=rs@1xHSEK3ekEgtYYmnKZK!FN4tk>f{NsX&;@CvpHW<>oIj|z|Gml(-O9*s!UWZ14V(x<#_m4^Ve1^P8|Qiu0JJ1YT98v<3Q~b{ZG>`p*M`S*m-RGV|3Ned5XzpfebNl#&zaN@;C2`6#TeKT@~oif3uPFSga<F+`2et-N4sHjb5VKB0>0V-y)}O^Z2Zqa=?iTlRPZw*VB&BTL6_1Z4kG#bb{S+sxRq|a-CPyYn`LO^vF`Tswy+%k#~t;z6E@Y1xggt8o@vB=ZrQ&2xASeVg6}B%vvcA4t-IbCohuqD4v^u(lr%xRw)E2Freq2YB}pwR{OuLrOOv8axoBr7gc-dS;RBJV9QAuwGSYw=F-y}}JdRF{LtZN18qzZ%)gB1mm(h83Cj}zT#*s8gMem!#@reyPY(=4v?YrK<D2cDiishO|R8=??QfS;aLFBK;GP5DB?T6~gC)LNAX~$@ZeLTD=@S*yj2uN3T>_zXph3Bd9jBgBGxfv?Fp>te_;_EzUF6%B^z7>Z|?14Xl=Jl_v-|`2mL?#;jj4{C)9Eyg1sKAhg41QgILMI=u$z<G-qm{>j<=(k_Ax-l3K+K<mv4OPmZ$gT~W1J`sA2x(H)SETTL1xi6k%`eqw5Xuh6!uf5dWn+=_9*6W!G_{k_K?63u`saX3Ah8wZOdKzbioi#N9FT?)dR&gaw7}(|8=0hQrbRL>Qn4Wcj=tmv;4)XgG8V_gH$<y!s=k$LXJJ#rJlRtK6ww8q{sPdoUfDuV|kNmlO3F2`azKE!*H}3oxyJSdu#RFx6T5t54xtd_9U1r;l(Xdgx%#e=sAbn+@(`!AOKy8a4>cOB5IiK-Y@<sV-?K5MS*%~-&P!g4+ap4r`2ECN|X^%^WG;RgpBZv+tS&rA-9C2{paawYTo}j_6%je3A+1##VmoqHca^M2YC;YheP>nEWSpHseO-bmBsgtLNh6cFy&Fe?3@0GihOMw>op%1FV89lN5j&udO?^um4@%65}|;J8bp!jE<?|r<LFde4<*zG3_LmTfWI;h94*Rh7e|Cs_RXu!QOq)MYM2DpVH`&KC6ww1K&6DStcYHD`_NrGK5BFPG}v1MeAN!k-l^@2Rn-tCqVMis=Ho1L>9}|P?&@R2cQdX>^{=c9=jaii1AW3{YZuimU0llq5f%y2!r?|G#ZoS9tFwb43Q>0FkLYM^5Orbjab0AzlYBSgNBL=cB&PzB5y<;Hye#q~qe7{^$bJ2iEd)$GD&Ul&mkhIICg2wkF+M_0WP8dJsFEEuN)jA))Ky^86dv-Bx43lUN&pxl#ThFQIEHfo?>O_47l&S6Lej$1fxBr~WSKxZvZ9!QQ4QhIfu&IdF@TQc?pv{<K!JD!lj4q992GVG(AAqxiiG@D%e_V?!E;VEYD3g-@s}H=K~{FJW}nJ?1cS4G2V|^Y5$JpKh$heR7z{g*KBx9-f3Swvc7Iuf-rvqDA70cZ9c);U`t(Mx*$^ofc=r7;embN5uDEj3Zf2t`l`(aKT;Ju780NuQ;02<ra#E`9RfxsEov;Jr&@Xa88HZ%|vXd8wSfbWX$M+m@z~~ri*J=qtJ#fd}`*T~f+X5R86K0gM2X*D{QU=MFt$}c8B~TYZu|5tM%qT#rD7jcUN;CbBX0l^ODUvh=f0uu;`jAg1lhWzwka@*TYioHVET<kC8y7>jA0)6c1O`xLy4aVH!{iqVuY(?O{Fid1t-!AmDoQ!&)AqE=C+(S94PdGd(PXY;v`TbEAcgV(6HYx)?Ku%=UCj$gM{LK3_wTd^RDJ-Ay^Yw{Fef*fcLS)%vYoU^;JG@VTb#OZ%z5S~Fu3r)Kq53n1svc>qu7#0xMUZXSvV%oMB?!X<$mp3pmL^3eB99#eR7QFnN1qtt;GHA6^Zr_MHQ}QJdj>*GXc{;;MXp+c5;|D$a3Rl2b=554od;>H-dOOay!8sxC#eD3C<ZGl42>E=m=Zvo&$CP!`pcnZRkVs?dAgqp}D?UE_fhbb!C*D;Cj66;UVpxg?H;V2+DO6--MfrpyJ;+dEFvqN6X&hwPwN{Z#}N>S|*x}XAKExX&S2znim*0>nv?k#5WHexfX<ed6&SkXRFnyULP5rzU3L``FCP(LDszF=TJ{seHWEdgiUAoA2zFltwJLKG;#5qGJ){d939aYOP2zowwlbZd21*<f`GeJ44n+Nc9I|=1!Lya(MCl&$&wpb(f!L?Mg*@B9`*O)Knk<%pKlR|eTr1RmcTdEPVl_&acQ(qSpQ1;u1FAzSA&5m4S{un+1PGiZC1shf&&Zz$8rbAPf${DC*wgP$bN;?v%#WfODb#&(Xyw(`pbr)Ye$ae?-bGO*$zsq!|dZ7k;uZN6=UcNTSK^F5*(DDiyK<60pV3<y-T-Wl?ALhp;1ASz*~~3h)+=qC&p7wM3t%_Nam;FYDvimFlqxlsI9CZkFEpyTiwVgkf23ZAJ8g=<H1Lepw<#h{E^Z9hb4);aZ`ASuT^}6slXW<sCGe>rktw%x*5k*hz2@9PJjF-4$Jr{M60*)7hx#Sw~~?k63F6E?u4rYEWyyzLwbTRpx3|(S*3*y-x-GNP=~(_C@22;*bW=Uqs$1be3#Ajv?6I}y}WCwRL1;*+oD3f^C$)GCp8-a#?a|3?UhsvR%GI~lOCpqObtK}Q=pL-vbbOqJE7|Oxh_4`vd6D5Mi8}blqw|t)X}NG+Kv;@6|eWzF%8vg9_G6xP~8CMD5mozaYAY{1px#c8EXXqe(~pFxC)PX(O-kDt3q`Lu>664o~)Mm{!Ly|BDmpq{5+~{cDzT-2Q!CpYidcDau{O&C{M40-a^jATjh?%IGazmnbIlG;X5bqv8lahsG_e4J&!TU{$k$GhE%XG0hxO-&<cjLd_Wg8YbO+XR7^!>x|vT6EXG(bVKpRpOyG7G!g>GwrpJX3*O7OfbaqELUW6_9SHsyJH{{mSZHt8rDkkg%bby8mxe(u;sBTvWHznD+Lb|~`!x$kYJrNDqLgoS4D6>cI7?Rfvtw<R`)&+70fo8w)Nul9`Rm-*f5JacLZbUVRyTLL6n-J}sZ^cp=MS}r*loS_9%7Nxu2s*qc@a;mZJc@T4xBVggE^&-}JlRD@5boh`$FT$4@G&fL&iMEY?2r6LcAnPmAx0o)Sv2NOH3V8fF_8T!E0^3<<CWA!#~r#i__#x}mMI-r<t-t{2YF|g0>aYVfq%{Hch~T1n2w~}$6THv8KQlE_+9Ny3v^ZilEnM8ovzTwJ*VsYLL0hAkbI!OA_H+c_po`}nx#MVX!FRoU5y<-n)^=NZ~#Q-A{#Qy@Sw&Z<2p{~@GN$3vQcywg%<q@KxQyXjJxTkZFLhd1&YFHE*q1H*Rnd?e-k%oT02nx?+*1PCyvt{Ae>ngPKswx&OLcA`+k@NcgC)cK0*HVauO`S4w}t-{UGK<U(#w`kUy2CW)8Oe8pbeqzXiEwEJ-a9<cvUm21KY$`j3EVz6aHuX0x57vVR=cEkkPL45IwSLL27pY5aF)@))tp8KV0k?f+0|ZlRJgMt?cU^~8$vk4guuaWyZ8BXw`*Io(2oc}`HZ75AzGMTZ2p`ZsC|rUHjYC_Ns%&9n8=^rF489x|zk`+OBYM+qcV+Zv-LrgC>Kp%HfA)9+eEAG+8DenF>|X4^k`E;$bH4iN?O)+VPJ5+na?b=hY1o+r{_-C8m2TU^G4M#(Ee{DC*@0+{NTa*#`VrvTURm_s<%waTnoNm<e4lY@8Q(4^01!XSNxKutk1MGhs+Sk8~g8^@JBIP#z;U|eR&%lgSYUk}_d)yLI-b<c+{BNVw{W+e-UDdTI$wQ4|R)<Uu29VcNQ23bpBeVs#&t`laT_1+rjp<ygC&2YinpxXc(Km5KcFA!BYaXCdc$XVpSZeUhm90%|JL4OA-{oAGQc@+x6L3F`;NNB?yQ@fqNI6~!($QdL{WpCdZ#oNQ&`bHFx;g_t<FY*Ab-~iU%`Wjltn3YAI-P@#8D}6253477m6=)*Y7he)VVw8>(c*#YJBM91`$b~rQ0CuT&SYXMOE|#Ox)6YD%jOJZKJG#<LV?z>Cke?0}!L4~FcK<7<=&CNuz6?Pxi`P+49F3P)oW=WwC4sZ4`W-$4NA>%LS!lVI?tn&bhO=oZ9Q8PXo(GqZpLBuYBJj=Q&h|c9uP;iaQWiF>{k<0iMPGOBZQszo73Nz(UKFSj+{xM-E;)55(CVQIh$Ow4`|mtlrAQsnF%CcfER3R%o%)?7_V-Lp&K~gLh}lbxaWRta+|LEnmNCky&Wrgzzq5eule$Kq16(K#MeA=a^F+Gre)hou46cqI0ohc@cwz(XKJ5{aY<jYTUqNzJN=`CqEktI<dWo#Iy~U0(;xkNmq~SPD2KiirSKff2t@FgpR-^XK#YEvyEr%VxgT!ranVAwku8M9%O<?y{w6WdLy4#Ji=x^H2L3N74{p9*zRG5NwGQ7Z-E9`9jf+zKn3<vZvZPn6>G~<*_h2ncjmS+s6m|4GT^{}GKz>j!f08Qq?Tn`Bs2q?D2^=&8$m!Wj41!gXBq5QL4S*q>usdbPFH!x?MZ@A{g3=F2uir|B)O}PtPnOrnJ3fggxkyfJ@upIL|m!2`%v7bMTIO6?DU}fF@v4Oz&`lB_-3Z-<i+Ht`KnZrm9o`}t~J+UdC2W?BCVI=0(f=tn=<hdBNY07fYw#`TWK9N#U(DNeqv$4PiFm2|viZNI0Nra0MC{jt*i!Db~)x%RZvoF%@;Uj;y@NuM{ts1mH(;u&GCQjojl7ET)^k{L3f{Q_}{WHEP<a&yAJ}>T2`E`STCVYLnaN;#MhF2fh&kDh)6uTCDFw{DL1gK?0#C!D!5z(j4xRaIy%-vArceXPl9zg&Y!r&9AewCnc*J8k%ti^mVa_!AuOJvnTrZ@XLdm>Z3%jzRiG?AC>D!WA?S3sm^m>`|D>Sx-Vmfa%T4WpATUiIKv6mS^yc4>l3D`i1x8Tuw_Dh5}vT&Ef0IcbEJAW%At3`Z*ydP9i8?9<x*UCbBd<0rmbrbEqfwjO1^l91|!tVt1!5L!x-no^;Nmii*WA*OcQ@~mW@huc<@7l-kOgYb*#OVf#Ymw0cf=w*kG+4{NM(Sp<c?Ed$Hmcgi!aI^ccf-JQeT?@l+82`^;5-+U4OygMFm0yP|?qSg;2-4uFkLRH@il=ZX@6_7=X2__)7=>^J4z&ItJkSn$UIbXaYu|Lvsus6p2&VI!5g!sh=rX?KyS^OL{IL8WZ>4_Xkz)>&@hTe%fs2K2dwdn&AtCvv)S|a>6FA9ld@Bh0HXC?V=(XB1vaU>qSm3f%O29IO_TFrCx;5rtYjulMW(W*Hj#8pC0zFK%e6^V{0OcZ<eWpW1fNAH@4iv{6=|;D*1V>8?8~uFd*4W&>E}q94PU(ue=}#)Bo-rj60~TVZg$b?YVEd#AOu;i=VK=UZhE;OJ<;87wk0Q&U(|8#9qz(z~=c?{n!O|liX2eT=vq6bdu#pUr=TabsIYp=Ri-9VZ20FXFDhZ%0$h?fR{j^L}Xa5zBYxY5@%4t!Rx7D9}$VN_z@Lz2+xdjrZ3EhGqb`YG>dYc<7f~FN6DCdQj?Q3H0C{%|U{q*BpC3F6k?=g8Xu8v60!U7juXk&fR4Hvjc|9esKN_*~UDg!2TxyZ!98BW4hKh?X_gM>^sQ!?-6-=_+;shqdP5A5P&U?&ZheJ9flVH5$<+?M0jI1lB4i<+s$?lf#vHWYOy3z=J|L1M&cZ8Ot<g=N7wh+vR$dROaX_O<N4Rs&O#sd5aU0D_NoT<nq!-xE;|K~l|}R(68Sg$6ZK0!n`+*Y4B;A5y#0p52@z&?{r1LEo+Ihb@0VyI?7;&ji3`Kj8u>cYmBBXez>BCGkCBmj)ueh|0FuHTNrpX3<|dpRIEWBQTBcZ4;3}3M*B2IEEsaVG2H9*u_Das24L_<y(}R+zqk|W@X_>4t51jZ*$K;$C2-T;+s4)THiH`>`kXx#vp*F$xFrj&n&N7cR-tFkh9_w3ViNT=|Ye>LNv?j!!%XyjZ}7~=`Abip+%qtCgrOt7;Ha*0;s<_ADE@@Ix=_4+Ivjet$z{%onaHn`KJcxPw%^Zke%F<ud9b<#I?aa;s%tlY+=P2ye-2|;IBzJJf6>_-XvjGP8w)Y#uz7D^fBlK?tjnsCv@CKmc+1#C4LfeW!|I!MV-J@CH|;|`hh!bvnPy^$fV7?elud@yyq@XWi9%x6Q57zUwwFf_WD1OSKvSh8L9^Cx@O~m9b6G+ZCzXhUFd>u9MR=fyO2%j5vbW8ZX-22(U#v7?Xk}616mGkvCnE)(P{R3V}GdM0&Lg*H`WiPYhgefWD#f+0eVg5X8`r?_lSeV3XBZ4PVS^c*otK=J2ap4_^@{M(rLjheO!V8EAyv7R!h>K&2bjyVTy}ftvK3NPt%?qlxRV+WRkd`DX5%prE}iS>kmIT4*~H|$A<CaokY6L(yaEF__xhx>Y)-(rf!=kI3&2>!pY2uAN>I+r<~6`P}VCFaFP12-{k^Y*s=sGUM|p|A1UIzD!@vX+|^$#3iin_>{ysW2PDqn&o~Pc1d3XMnyuL3Y+OoVPgmRu3eJIlaW(-Bj5)$_HbU9D0-SAB&4G{oJ*7gvuv7wIrRcs<#-Hq`=gqEX@Qa}_)-Y84ca|Z#d2f-z1U^U87|D41e&~XujlHpI8r74Q<HJfD3>`#;FWG9*SM{8I(v~@HZolOlls2nSG=Zpy`Dv30@+g%nGC$)6uLO+pGjCp#Tm{)_>+$1k7!EL}{|6pIfDz2pWalK%#s^}Kp5nVa9!S#Q3JDizg98gHdyYTsUD8Ubnq5mqrG>kd!~|r7u)l=aq%Zs5q==SB9cC_``!Ey^>NKZ8P=uDU^z^NnT~|R}$!y<9ebI>3KD<BlYch5GQ=snARdI?sqo2nB4cQKs)17|h%KS>YR{QVG{lu^RXS77RTQIvp+2Zxoji3NI|EW_`!V&l?Y{P%)d{o0%M-9^l_Sx{~Kft+Q37V_XIMgf&L#b$+?(ewIA+`)Y$R_|LZv+1o(7_!}IQb|1GafD;D>#edBbm6du|NYO`8{<1=&fPFRh8#FH!0I`s&aXjyfLOrrJ1IekD3;{2k+)_Tpw;B_%p!47;5Gg8cYi={R)b`Q5HXjMBgcFcXoAAm`mo9ZPxcF^vt*avGl3e<*Eg@tNu1k0gWfPe+fs%gHyG9=6VZsyu-f(n@dgA7u3rDHqTlJP-r9E#PJIR37CWUokk9Zm^C+sp)ZxuYl%2g*VLn=aTtt>g6<Q^Ld1()FL2nI=zs!Uulvf2WO?B09uz=%nI;uAGNuRwbIh5pr8$T1!5hs;R#YSGHN_VMrPGd>f)bjR!4j&<L#JO$Dq`s~zzl12(x9=sC)4}Al?sm{;?vj5;zAj8BuFahMI&YV^Z<;aC%?*Hcfi_zP;_4ww=)SM39(f3i!gM-Xd81OwA0`4&6l(NBRpq$n`OS}U^^$kUi=jibzJ*?e+)w@hH6=|AR7k2*c@#%hO_LKr$WVZ6w@uYsuxx0{+gmnE#v-#C|bkhRr`{y<!V*6A@zNvK#I}t#CrBw&{>jEW=wL1KVz*^AlRWWKo1~CNdr%1S53mTIySbl<a`F-EBK4f*4r!7+0`_EyI7^E04%9rLPv&%i{llmq?O-g#?y&jWY3dazag>b^1eo)YLJaUSJf)~>F2ce(J~pC&v{V#?36pVQ;?=}&7EV}0ob`dbgdE}xpqTOcfnNlk&=Wi)tUYI{JjxTyd?Wm3O<e;oO~r7DQWPt9o*A2I9*9{TzS9CF$V(bv_`zEaVf1$!o@(v9u-BI1)|?z(U*OY*leu;F&w0b_9PwN9z6{)TU#0kc53ch{7~2iWDAlaeN(z<2e%F#ry#BtY(dNMa9sz62!iw$pn4adPyW3&Kgq-|5JknF<XybbV4#;L`eK0fv2D?WqNhQr4J~I`1aC0wRc;>#a0X?x)8K}?Vr?I(@<KAnCtA0ct~SJ=f7Smbx@~}*X%}kakvQR0EkLH9C#rC|vLNlJLPIs?CwP(>@p#v~QdbhJXLMmOF7rvm9@w&raGqO%8z}kjqNs%Z`l7MHoLHg}2FIKyjN~jB{SMA>(;YPjdGY`(Dq!O<Tv@^N|F|n2AjnEE2tY#emEK4_dOIa@>r8}VFu*txk7B<u+C~efd<#mM^PN#Rj|%mUsTsiLwqSrIn)!8@SjgbMIk;78>>+ap^x5G_diV0iA5rjLz`ZWs;4#pth)*+yB25Lb*9;#+WjJ1`$NDCO89k4g;vHy8!YGIC(`BQNSh_8wO`@GR3n@DVh<pEJ*o{7FiJ)LuB8q<e55RITc0i{jv{`frEe*0z=5!U-U_G_K>QxDLhi23qa){6Md74{Ql}Cz()WE>&f9srC%6AUm63TLbFAeaRZ*yo&h>(a+sQ3-gwJRv7TU`3ccO)~GnwOo39oSQx1{OiPf3kOmWN1Tx;~U5QA)XEtRHW+5D^z^vb`4zNv5yWwEf3P$N;WdX@2E*o=xE6vuPC)aYb9%}|HZ&_A@Mg6a9~+l1U``Gg5%({J!f01pN*{!q)o1$*AsY`kx(-BP7gT1jXlH3l7<Hg(^Egb^soP<s|m}w?KwIHR(0Qh>T#$til}BRL?CDSSDiF{_CY|db&h&hL5<RfINNpgTuDE#U}He5;cB@>cEKVnKeO1gnGLB4%@KAZ`w*1nx>Md4vX8r~$$VpQE%;?i#clk9Z#X|u4aP77j%W%5vJh4AUA)^1WGF(TV&KS50Y4nC2G>L6^rq&k1aw};_PiKcu?nqZM9+a)UEx9KXUi7KYS0+bH--lM`{K(18Am7};$JjjZsGlTd2q4g;qO<eL$Rc7S4U2IJYd3_d*b$+%FxOkaKIH*FvA3ER73@G8n`g>K<(@B9tESIPh_XBp(*PtyjFjJvapViHYwJ2CxTi#5@RL29hw~{Q_KTGJ{@5J3b>8=Z{>l;y?J2fc+Cpt)J=@uWgww4vgnOE7QoIOgqe#sC@V$5$6{kqz#F3?!C`ew2CA@%pbVF?JNo7@pT-<nOCYr5{$(y04Z+YgIHRfB<3r&cVU}w@{_TQ%ub%O1JkYy{im?KMP7#Gmm3=kVnhiza>CHt@Ojv;+5)08kep8?jy5?$|6>$qQsLJ}Pcz_&Z7H9K0)5Z)z*0XL-ETb02M^cTMH{m;=K;_`C3mg;gyU&{cH_reXVYr@yDC~lbv$hZpZnuEy(@>TW=ovLC`@?gvUhX<u5GKo?QHW*+-#);{l>Q?!4V2O}QIP5ESwhH%W6uicvWr3d+!1~2v3#>T$BGyl>A&OAw~bR`i3VY{xal20>I~His_KlmTIKx*)}>?X8M6qtoY%d_BeTwCC!X72W*r68e2=pP;26n-g29pZQGN=Mo(=B8!6yI)YyBNp!Gkl9IXacFMQo3`-LG|>^jP=m8@^tU89?6-UigKh|K$L{T2Oq0r;rKB`8uhHDJf}|LQ@2JX_EUMs+51Kp8Z9MoP+#P1j?DTh5fzGt}5_eVWcpJ5p^IBXscVZSPhQ;e0Qhv0~fwFK;hZm<*4w<?f#b7>swm}ry3{E3dpK7G_Qkt)^j;YJ1|_3%&%-1=3Lj1?is>300)jD)sh(8GaJT?xeDRjf1yj@RGNccWP&58VbV50-3b`^brUYP8pLj0FR$ph9wOnxV0B_smP_n!nt33Y+t7bQaucQhtqq`uz=*K4ZX5Z{IIqmbMNC^@?;cAY4qs}F*zT@^D*O?9Sl%cUd*4|(>!pX%CjPwGyF&Z=$oS@Qp`uRE$9cb~#Y@R%cpN&MY+t+#c^u3PQCUE0gn9>ozcsGF=W^`E^$6uv^e<5;NxO%(lk81(mtt~J9O1J4TK-^MA;$+8K3%Pwa;}K<v+c53b>mBZzx-6g@ZB1iq{r=Cjc>(Fsd(9WsKRk>!acVv{^a<)*rH9fw<wt@;=K<4<VrJFE{izrv`MClIZwsU2i>)kwua)hjgpCBtQjrQHqlxK;y~6lnRqbIWMByCaI5^ReAFCku!fc_fDowRRh`Hg-R)rhCb)*XYKS_BRw`7_o?pB!Md9{IV)8eUjF|Xx1D?wzp5-G}+<1S&P70vSy-RAqK9wrxcTtf-KvcrG6T!=gZu$OME0(2V7J!aWlJrnqOUgJVB!?>CR)%(5vJ>a*(nDKDKGu8##RIm^NUY5yuVujGUDSK`IUz2Owbb6-%+uPW*)W0o4e;@I(=Lt5awd+&+7Z|lj6N(z(d|k3`YrJN{?V%iao{$Qv1AM88bowH31tDf_r!HA!LeSzI5h6(LVRTGV%?NLKHO#VDTSukBi#W-YxQDj{R8}R^$aJwOczjhPEM|DJ?0Ha)~kq*Q`lU{G19@212RE;3_y)w4eaq-5@)re2ZICBg*`FPBn6TO);sAn)busCbL}%J0m_>Ue7le@rZ8yvTpMlWmot5rC4hY?2tdTHUe}Kjef%!2#<bj@<X+|qJ^O~m=93pGOhCKK0*aZwyT+Ks+~pZDXGrb7$o%}9inc<wc>ZvJGRa>3i^F+qpkLePzxP$}yt?EZXS!M2Ip=ZbS-e=PY@4*A(B}m>@R2k=aEVd0nPVYpR)eW3AH51#g1ySRbWWwY-Q=1{HE+xX0jwdEJD2BivnB~S3-njW*7|R&97P1+(*K2pH-TQxbk&ugE>E)&fapgTkrQlkVNkp*<ie|yx-xtX@b+-Mf&GA!9US~u`!LA3yRq3G%O{SZ%v-GP7)U47%Ma1tpFBZHYI;NtvvX?UzSxztK{h=ZCzc@ECn`^(LSyES2|hB1P=v3Wd)|{S9#ks_{R@LRXYlA3GE%0xwO0b6_ges1`w0z4iOC_~2eBJesx9u76ZWPt8%$=7q2wQGS{2fWraXIXBF|e*o#szNjCieMI&%)sYXcye@#a)%d)}*l=6%{(m8&tDN0EmM{|#x%yO4g+uBn3`R?*N!%^Ip;G<G8Ar7`Swwx>7_EB=_VDC(h&x3l}22yf!(mP(wU*sG_Q_Jc%`o*1@^p^8H#?M(Emle!a8G@kuX$E;aATCz!LBa#(z*wiDx2zE?th{pp@1Y2$uz7E<rb)9k+ur(@2F;Ij(Q5Ov+)AWp>I-C>obs>L#vRLRta4-T30zbI&p$KC+>ouQ!;pq2G%qBfPau@`VDjL($jIA8}Rw3=HEHI|`zh3hOkm697YrYPPyyS}SljSaM(R9%`aKCdK(G#{X+`!nEvxj(Gte4qvhR^op%uQy9%|7rVx~pxcoDU$WQ?;qeTxuEI5XDrET$lnAG011a4<R%lpsFDOR*lmq50U(fjMf9=kqma(U``Bk6UIuc@fSNC2B!#fF;Sv>BDh7^+n?$6n+@_6lWBRlz%a-rJ!RVCJmSnCV{OW>twJKBsLNDe7s+WmdZTl~ZaXy>EpZ8a{L>gmFQ4q1H2c8SL>{sKZpb$~65>Fc`!3~eqxO#tJoqtb0PW(k7IOz^0asqLK6pGCW5iA<mdj$m!RQDKimg4R3qPMg*jeeg&jfS#t?#-ent-=3pZ2^HtLh?DtF{7cMfdnP%BF<j#J_-eqo?_enW-Dsm;@?ybMZ9zT!!KFPG{R<{)WGM!V?|G^hM=K8|-M8F>PO@AtgFH1%-KJZSpVSwGC_CnqmNJ;Kl3(06c0xA}+MAk;$1i=nXO}@BbWmEs=%YnNC$t6%dR}Qv_%RX)XOBBkDnmBDdOjK;r&Urm_8~ll+K^fdLko%w_n(Jgxka=1{QqqEmLecIGlJ`hytg#zF!WrI8iB2Z_bkj|rk4QpJEz?kq44gv}R*6|SL{>4-MkDb+2WfTT~wBlonLx;Dkj$-n_A5y?Y_VmP53V_PCgX8R8(kZ2n`scm>vo%6WP`~0U!{1|hi5^DVbfcJn291ABx-D0gOq24+@*{(+?n+uIne#Y>%<-_qnBQEhb17k{MQ`XYb1iqSNsQd77{JGvLkS8bG(IQdex6au}Kf`OutX7p)OUpL{sygcP)cS`rmm@NaDfjwF>ksve{=Bxe9ZBSHfGUA3p{L2V&oxWgihlPN<LB~DLzkxPcm{(irt-HpW_X`WKuW7Z)-#mcL<0I_^A=2nMp2s+P(Uu^n{__p`UBkk&UE;J4+{^mGx1Xl@kxn`<&Lhr*Eeud#}2l%8_J<)dqh9-?n?(^b(%C5qB7brrIpq}^58n|r^`k4<a0RW_LT6r;))Nm8fdh4x^q?wbT>Y7en65OUlW->$V6A+NyjS9?ti#5w_C4vtpiIPx-N5|#Zy|3ICjVbFV(Qy9!L+v*+5BT_@)7n3I5o`<09vWfjx!ANrv@goOB}72__V@K>3%hl4s~Up3ifrQ%zZ60x>Mv(P4+i6`~#w>rfn{a(eS_Vhnh=>;kY2-{l`bseINKzs(+ad8B^X!(`%^^i0B}2WgU-9!pbEWnNQCJROh784en`s*Bmh6b*PVC4<Zz^O~kkdO=Q8){%b(?tS5;E{T_2+K1pEipg!pR$V1hbVMVWPt|a497L&aS&g{KQ?0EaamRiGows@}-|7Tf0UW)^l`H+0p`RRuj+~x?JNw!r6nwqu0K#&KnUgk5G}-YgOJ4OU@h0dgUsKO^Iz-k5F4&RMUXqHK%zVe}I){^JJ^6?j{8Nnb(6|{vMxu4nq7?g1u%+qgD^xiJ7W@qkN6fTTMw7SU3rS<@7H_YGoOvsQwB!Q`ONZ89)C8H3gFzXj{jio&<5(84r9sv!ib-BJ*`?&}ac%6_70raXuZ@AJXLt?#BShHnuFc1^18U?wf10Nh*Rev!LH$aO86Zq#AU*1rqX*cwtx3TR<GC66$~=MA#QzKEhRsp;=736~SljGqB|EGz!M|vUs0<LSVq!&P5LTSVGKig}i)9sG7pQi-jmnNUDs;j`Ro);2>a(#}mPw0k9Qi>!MtoMH-txz<p6Q~}t(auLie61AgCbl?k$owypp+9nX^hq3uD%tkylK5_n(E-eXatN}UnTHe7RL*xHom8leUo=}YB!r>C+hz||ANdvD)5t&Ni(UxcH#Sn)H^QigAzK9un_2YNS^FT=>~gju*rq)`=;;VyJbh<jnEjQl#x~Ye7Be+{qkM}#gY^*4P~uxVFn<z&INCbjzP7vbTAt4h|zk=8|oBJM=Bp;5@s!44VEK$?*edVX4)_kbXT*N055EJj1O;WUDZojfA(fW4o9G*Hn2CI#XWJSGmUwjAL{LiWp$F|?wxFuw;Zam$jzyl=Zc`TAc&lXe-eA%=?L`UadR~scq#~Dr+9*RU}<%9Ckfa&`&mX&`i1Z~9mF_lvje3YJAOXr4u>*$A}iBZTycQ&Mn{z{3ulDV)@)o75mp0fOgB2r-ct0I?kodl3<tXEvi2C^ai2)-PzH|xf8nbzS}4T)o|;osA3Q4zU;iZXxd9q6v@mTP5|K~DH)k>-o&rQHtdce4zM1eGNrPn+&*HGN8anui_IbF!Jw?RXNORMr4l(L0L(a=KGxTJEUfX9m^cX#pqfQ$*V8#?o4*H5fIWwTBfLY!4p#Y)+nLYT@w*?n*m&lVW&>$uw3+Egp$Ufs(B5i<pG*|Os3-YaOAULdrSp?puABIVWd9rX~Lofl|9&wm3Jmir*F!jtXF<&Dm^TgmM!IUR(N-M6+MRtI98vC|?<mWP0$+T9`?mAIGy4HcYvt@~o`h1K^Z^B%G$sjUW1#Z(<_jX>(y(bRxVx<Q5rFktrIf}<#T?Y>VUJDfq?$P=<2!xeB9(HZ|I9W!TBE!EiddA$#6MR*xv_vV$RUqgZQs$m7)jc2EWg5rjMBIm$dp641FM{4iY+e#Cbn;l3?N2yl#|5xdS;HuYVBd%4RC+QaA<ZbV?o@-Y5kg6>v$9QY)8e%*2>AiSwJ>4u{$q{ZQZyrUHK0Cva#8+ba|uomr$7RzbInJdg)lfij{0BCh30iUr#Mx8jj$gSSfcJwP+)YzCrIr~cp`0L2$k~?AbK9noG_#06BKzV=fs6E+~Fzbl3(oBUr5*Csa6KRdZ>L1G6I}Ew06*-g<blC`4`=p{{Y_km$^Px6X=neF9glG&Zd|2(p){mn2pMN9w`oo6l&#G{)pdnf=#Sv!NDTC6Cd>cZ!{WnuTBU#M_`F;oORPKWPQ3%#dt(j+&Ys-srgn##ySfrR|hMsM*tzVp=FGExKG)jQUJLJY}1YI<IGg6?tj+;hd2JCDuql;K_7^8KS4hXs~9<WP59|>3BKJ|%7+f$9#YwqeVbF~NlOnDL2PFE)?wpnvL*MED0x|+M5Dnrr|^&H93g#40ZUnIf8^pT^tlM#@*Nu@|LoB%&|j_L#EykEKUCmb6Hf;l+Tt1cgDVK)^?Y7t+o4kmOb%`+c|!kJ2%hVXkLghlM1WZgVyEGeK+oRg*l>fD+QlOo1W^oiqGVN1MjHJ=Qj<flS+Sc|BEP9(1%R_&XJ7c-VIS?+qgN{pm5GJ=Ug?nu@Z~5QAu;1IvTyqt4R)SDHFOwhHE-RorLa2rezq3(q4N{4uw$rs$%e%?1SW{$Bax)mg>mC8@Ei54R6QGX?oUV%j@8Q@G!?xB+bnR5^hQOyJ4!A=Y>4QWxM`A^9(QYkfz)0;Xtfs)E06^+0rqWG4_=PoBY5zk6T4zg!X@SW)K4fXP#q^9Kd#axEy>z^732*9Ezf~DvC34aKG4T1sISoNZ?0xhzKOBz#21&cI6-u+BpTDBNMKHhzcKJ-5Q^GUYGrM62*SpUH;EU}C(5-q>6E6R$UCA^2p!PO-N`Z_y^7&%29eCCLIyT(a~XrTA7hgq32eLK=Gy&n^74zBy%WNUnxczo<u*qc?4TNap$+rgbx$F7kHPwB&+l<FqXcfxR8^QiilZy#++KDkyk~Lay<mUigNuMf$$OJHh~RwQifF0&eieM_>icOKxF0jb1SQFZ6_B<(8SmM>TziGUJP))|eY9@Y`(3w*P^J+_$rY$aDhFI%$wdC==i%mRZKh`mA}umBH1B~LhWBxda(HvxU-3r+2R7zIOt~jsMwn%#O(JriGy9Y|a7{Y5wM=sj(l#~|4?v*4v~R%4!yr*^>0Ao#PPN3c5{9}y_&h_PblWAVq|jSk35u63%pt;K!Yk)`NfEMB0n26b%NTgMM>UFo1`nOMe(W#CJwge5lwyYrQBqBlp@q2WCI3h{K(=IODiAi#Gr|~LSR;vdMMlD=3va@t-Vp}Uyk$j+>-)W*(3D`NNY$5GLOJQmq@^UO?mjp#@uqkMRpDIFL5{cj*yR`uu9+F$+Qd9WpLdVeGrAyxcSDy_iNqegadn0Dx)jw*p)M>{kC^CflJXiiSuRjq?Pe=GJElLkZ{Z1(WjDdJ`P!*UheFs*5&zJgtA)y*VvrJ`?!Q?n{T|KvW<mhwk!xpap}s>W<dCktT8T4VH2w@>qxjd>Wo`ETp;L;wExg|9_0YUB&B}2+csY31Y>5tM@ur=H^s06d!{6s_x{vqq7kZOQUhic|ZChVfx1X>0Yh|ClDE>xws0*t|x;Wx*JFx9#Q_MEz0pLhJlDqyO{+3bIafS<I>IMCO2!GY91*7Z6gwe|<f++<~L-_lAt>JAOOWS0LNqAfL*8maWBa_1Rnboc1_ng7a%$Rq=SR(}jv2*_OF#TZC#3~>tC0p?fZmVkfHfEj6dZG3j`+QiH@+Q$6uISKLv|YDPWSq3kIJ*t(;^lqew*($uzm;a@0u!Y}-EyV|{$rHNI5gvXI7mRp4SrFZMYrd^8BIwm&oPpgQNtLqUJB+0a?Z6awUR$}sIDIsHFveGkYP{d!XIS_vT;sNZCfAo$Gy077UC8cQ2&pk^t=gO`ZeKH-EQ$a%_jF8I1yk`-UKyI52D|)Ba~QlR@3wdIQ5g{II*03m1smDu)&&IEIq>=_>oE$Tw&Msik>?MXk0c0i1A^88lktqdE~;Hhyz8lb$nkW7ph<A(;0YIx2j_k8=j68WJQ&GnOG+kcP|Pj7NREeq%FZNh4Sd@)2^^Bp^Pn*saRjaN>gkNDpuuVh3aQ<<HpB>#goY5gf;8={ixEdHz~_idKoevZ%J_{(1rZPm|MJc5+<%A;6ToET-09R-~tli0Zr)<wC*US`KN;9G<|6ck-;l9Nh$zG2*iqjn~nvkaxi+KNI-Chd+sqBsjSbt4|=SIfwk=ULl}B{cEbZVu>;;xn^92Etb6->SsW4WPndFCwx}$%_Vd{mBm@?tZh6#$t_)d8PDEzY-2vuotqZSZJj6xbL!y-+xg1e~bmQAX#~@A705<7XcWoqTatT-6BAI0s-$jGLXAKM;!cTI9wytj9deqIvd=ib2g)E>QH*Y$U3kxh%AdB;_i&Ee%tHYi7d~=8o{?Pa1Feqp~H(8cJu_Pw)hl_pnZ!IA{<OUhRw-VgkBvikFOHbSb_*b9%Am&qRs7dUhD&eJjvFch)arDgD8xlUIp751feKt^tW`g`Mk;8-xjs;O)yxPKbtGtWmgBZIdx`$+9;B9(-B=-d`9g3l6ToUQ%6*aObUjUWsC`e0Ci5Aete?z3qDk_{oX;fZqV5~)xVJn0{)9gXX8p$|72Wh4!qeDI{#_^LwgX4<+qw1fBnR(4!sG5kOE$Qd+Xe&G%#iKTIZG<J&qpgJQB6zi@Xx6Ths#t`FgUMeyv7ME^vV~wqvXj416OnLgSzRW^Mv4r>WR>LEF)A>a=z}Nhs$dn_`|+(FDi{E<oLo*A2XUN?MIrE*DHyk=0QsXS<zoVG>J}ogxIk11z?P*%mu_LxSJM`G+vYljheiH!|M5s=dP1DC(ptP+k=dTx!M(PCI3w>iAsMx^v<7HpLi1ZUGq#U$S>twtl4<d-o>|d@z@wvxDo-($S;zqwHu2o+gEDZ(EG@4H=Cq;#pG_!~tk%Q+B(7Bu(@^)ykdJG=Uz@4ps1yZ=p7+%_xMx<NaA-jk?!CZ^GQfekM+YH(tZb8A(Z_Ofz{lAz81-m8z!i*k^akX{QRtMxU-d$ZGUyImG$;L%RyEpi{In5xb3Fr6#Kf|UAGlZ&j3s#7Rt5npoPm_EVZGiMwiRo+Bi&)sE)^?GNU)@@P|G+x>&26uIN;CHeFg8UQ;M=xgnfTAB16+n5P8&ErfF$5(lp(E)}&JrQE6HvRSKd3!F&3H5%tX6Hck(#+Hk;LZkYw0w`)H~=B3o-i%#PS0|6n8r&GLGbh>-J!}F~-9P>elU>hcuzyXNkNTviP-ckuvX`GIx^CNNkTR#OZPK7eTuLq*d_LWL=<R9n3N=Qrd`2M3T1(!-RXpRsjExk=G8|E!Sfwl-F`PW^BP`$_st4)bxgS~_2JR<IqoLm?Y7bu(KhrBcbJvb=FB_dfcP+maO#hFy;5e8VLfj;t7@fDX8&?}F$^X3y-t7zq{v33Z(cG>YJL+JfX_7!9sPhW2HNZaF43{*j)0^t;iJSA0;FYO|{wk-fUF89lxG&o8)ryzQLitg69uX=5njW0*!pLu|H`)jyvj|Lkd3gRL@k4S9r3{)S`=<>vz+#<n_zo@C7Tpy`?dL8IJ%lPlEi9YdGP7&aaBC4H)8jf^_blg4GA;`p8yEi|G(Q82k24GnG{@eo}O7S~J@7x4Sjf-PX5m-{D)Ej*vTP|sO$~8a`y(~U(;+`y>Kab0F(0yz{pu!<<T0Y=~<rp%6t&#7Oxr~_T6y>7hIw+n1B_MJ<i(6-@mXPqTIYxwdA=J$7f!oiOfQ$e-(C%g~3)`CWLnijdEeMIwGA&V#Zng&)X*(0jN8U##syk3=SuI)ytuZgTU#>o5*|sMvqeQ<D3zVu$TX3U(g(q&AU$o0CXeQ#!Bsf1ON|h<52VC_Jm@8-Crq=q0CkY_J&^PvR6<-@GNx*~-zGW&|7fM{Hf9~zJ4L(X-GSZ<-kj2|<mCdDA88QraByY5pNwh3{apV#cZPW1X^0aVPzT=`zCkzWHL1!;L>D6+GWt7T9Mu=#RcBaH)EKoh-iprnM0B5f_AiAK*HtBeB-w{eoRS`x`>~s!Cucb#U<{xiq{^=k6GX}M|H$kATf<=G_isb5Y7EDvatdR~6LrjXO>@kStP8ar!+Yz@^{J~9;^9l)1EENxv&gQ|`%s15qnptnck4l!5%%qdMenRFd*fLac-^relD>{yY5a>W{mSOV5wFA2_gg$k;tG?I}-51^vYy`|PInci_S;crVxpY&2$~duaAZ8c<VE95N0BL7DP*2+=*+}^Qln3q$k3%jkd@<hvd3z(zHf(5xAisp%81GC2#eklCqXEg}Oe3PWjB-k)8w6#bv5X;yTIxHJ5SC2DrFvYEx*KD+a$K<68sR$ba&2{D{dh-!Mtc?~G5G<pt|*@MbH2pot8|7Oc!?tlLj@;^Ra@gXb1RIeg?9ngt!5ep4Hv9(eWVZ`SNBa{h<cr^VuJW$>A5?es7TPF$x^F<V6WHH^2HIc2?9D?cM>c?xoT%6IV#){*TzO0_sD+p3meeJvMhoj(sV(5NI+eC9zkY+HdUZ-E8}h6a8am)Et-;ytX78h*x4{lSJVvy?+khrNrFk$WDa-S4tLS{eDepnqJITKqIDJJ@4=mcL9M4rPU?pCQ2=o~Bd|{v85>p+cp4^zlwH7JCpvZe{7~PAAE>NvaG%06v*qZ}>df_FxtwejW}*?7BP+icUJb8A*4pJ6BF<9kiG&|%Wrs`tNvG8R@I)>aF(Sz@)PeP;zJ@)SJP*H`{@*)0HXBXZUQ2H93?R{ss1ttWf@3obfclinNsdf5MrB4E@En(N^r1t5V~38nnx3vonoa8;!=_i=1`Q_632*M|pN>44qb=Tsv<NRCZwBv`W_JDcN*(chD@Jw^Bvjz=6o$~VC+N(iHx`#(YYrZ%avXZBPCQJqA7}nkDk%r-aQRgbfGXoSBonSO)Dh)#dDZ(k;N;Se41sqJbB$Y3b?mso6Wngx)88zjMGyfGG7e(}s2y1TPU222u+PTS=m1xRYQVxHD->~)MXhZJ6})RT#6JFR0moRE(`fi(*9(mGPIbP@6-GqT{N?<rJoglSp}PoVX>~4g(A1)m$Nu0Twt>kHyT4>)%6c)1F;I~Bd$2&JgT3l=2u(bzo1tQ0d=IjWL)CM6)h<tW3tsU5h(L4?po7a^zRH6)E1(I34-zFRSEu)eC6p$`g-g#Ut0D5r2P7a`|8|bbw(spo=qOLZ0<-BwwLV{l<fyL$f?x+LPvu^=*`TOOCA(mBXiOUu>#!-Z^NFt$EZ;61Ui++2wA42w1T$IN{Yd9At)(5JY_nKX-*HtcJrVp_?WPOXHcR6#AX&-jgg8&fpFKgvY#~4KCgV!6OcM2%^12&bO>b-=3QTQ@7!$rr8Rdmp1hHO@dUi98uMD1uu=3Mhu+5~d!r}mjgE$*)waqi-)^ijH;0b*nZm5&_=rr>(Dr!KLq<v}3%diwr%<SxEk!fZ_Yzwv1uv7qIL5Z(J=U&ULn$@%o>#LP!`<b|>polg1l8q)8AXgE6$t(A~r;s>2hojdLm1<8)Zn^8RXXJ}kLlDi<ctVkaee1&33tbBCSu4PmhAau%OzzclHNTAIw&lpwXXR=^nBcshqb4v72p+LfDXR)Z0s@-$n)ZBoG-*Lw#nWlk>}NF)LxmDgD*_G>@aK<PkRoqNg8uP07>lU0H3`2Nr3=^URcU*xVkN3e8kwe4pdx?383~Ymcn3)~f2KEdWrwBex=d98h`Qqo<?8d@=*;`4)p|w{sJ?MxM`Z4df;Sy3!j=N-{a@BQvT6hlU9mIsJ`8<d?Mr=~>r=47;N+Sr;D@&#8KflrEe<L2F^ajdlTBpwz+A%c^qqgh{${ii^N4OnfGq~iyqn#>1cAU$gcT*fbk$Uegqp**6jQ}Sz)Rl~E6-V4GKWfGl?f7{Cck<jHxc9|InVMQZ#N-;U#7LQ2M(A?)??`pE6DGUi5FBW4d_e4Pjvm^sT|(3yhL$r2+uX*3i#Cjw$~EE53Xx?U=;ot#MnnI5K6-7wx0#$uoYZ`R7|SL`prPLthY-IaX4N_bE~*k>*5DiI=u&U9yV;F`0k3;vbZ`XlY!|ET8g_Yoo2NVCMg_O<Mgy~rK<UHlq^piMZ9oY#K{;k{nG<<2a0pRTVw4;`&1!WMSm7V^@n`inPf(RAe;n)(R&`DwOLyk-Q5hs(bzsXD9Zs8J~C>m9OkV&s+9Tx&21N3gsnW6_LY~=SI1N3UazFkx6Q2`smxGkph`tW2wgFMgbr<r-nJ4g`QkKlrawB3PmW_rMs#b%z%S$ppLtkRX!t!Z{PPs@%}$rX7NFbsYQnos7p?ER(GBI`YHdnHve&aXxc8g0l`O3e$n$WeVdq3-L_q=eWlI=b1dcQk5rOeeqagA-&jR#AR#L3ejksBP8G>qT2>BA<9=(A-{!J)7A=-E~oqc*@lw^Ftyt~f}8FXb1mtjuH@|5AOc+2XFeEqsV<=Av+W)WSS_+0QLmVzwbe>3oHWo}q>yXS~z38kNU8f(v4q+6>UZLHatYw8L#t3??vQiOh>YL?E~13nIXqVTwH?b&G#^hS?)`WlSYd`Y@1r=Xiw)Fd|g3gb_^kqt3Kj)rR&#kdC|haEpW;i(Fg>pzy@-wki!*LECv`LSbvEx)3%;4tT7^2X&U%@%JB8h{O{W<kkk48y8~7@silQyhv#A1tLh+;Oj^zOYOsM_RM=e{esS(_k2b@dK05%iWb*w*iY^1Xe9MkF-i_-_YSRFEUsbO3|K}4;9W+EPt|?hUJOuOAEo{%&+zLY~3>MvURJkO7ws1L8_#1Zg_kfujXa9A&s!L-c%VYV2L{uFP6q;+Oom3+9~$f?*M|~JsMQGw=rhgCzWVgZ6aQ9#W){Xb!sLjna-wLdQ4#MBYwKQ_3PW>zW6c38r!`bXo=(9p#?2)0GtQV?bKd-T_ILKuj_9uArW;oaK4r**dKOVkTQwTXL+e{28`Eiy_NI;F-oK!T;JLCvVP<f&^i8+h+nVfNo#)VSVApmtq)4>|5h?5eBDOapm5LwdmwRTtXdyeUR4Ou9anYy4%2BB`&SdFxM6(mNJX(}&`YLY<EkG8>zY+8)}F%fWkps{Jz*%d?$0pyYNv*hBnbOb#(ORP$vpA?=LTnjGSjZs)`!*Rmk_HU2LF{*3`*m0@?s=pk>oJDZpHaMk?jNR8{cp%iYlWiD`mEpD76L*F&y!dRZPn;Ak=V?Kyn_LcE!b$;)J<^dTGOEZn;6hu*gPPV>B8{q4OsjBc4(#3G2{^-5KAX3}0lOQ>0;1zLDr&h1f^=!5hjpBYrckXeQZCr^k%W%r<^4WhiBT4a&+Ux^d>(MKryQJ5>hRn>qOw93bSyQkX5jQ1`c%?<-M9=zzhGB8^|j^P!4LZw5SY-vaB8p1hh*8lJ~wJ*8BbbikfErRjUbi@Kuuzv+3L$*Cy3(pa!&SQa-^x@bGWgfMtqCA}@jf)FHF_0t!CmBeQNF<ZkoX!BTU7)_=Unxt7Wka0vIq5#9<(V>SrTsVDm4(hNk&x!YZ9XtGkvkWfj2+k9{!|1@sf(pKN24krkxPZhUhC$0RAC4!O-iuqH>5>Xn2rz{-10+ZT`r%hE^34Yj%0$CDSEVvZeLw&}ZVvA2+k?Od>xK*#b<`V2q#<Tp{|NMZ;)6HHt^lDB$b^Auk^X`bLW>hyZy)>b+hz$_6`z1|nsLEiT-g)bmuMNbt~xtSd6#g}%$9oBt>F=S1m$a7LMxvZqdBXP-yVqUQdNyE#GhLZjyUdZHb+7d46IIYqJdp_m21)}Ad!=nU`nvA8RbU%1o-Nl3$t?E^?;9|ZyDOoI`tg3m?m_Q7ReD2KqS{hytYrEfb){LkWhu}#x$wOlq?ADLqO5*?KviY^_YK`+%F(yN(CN8Lv}U@HMXm_Wy6|lB&>_wz95B18szxK@ZLCNC!Ut@Kpj!ksDH-u#VEl$WpJBqFz=KYTUfTE!5X16&>KnD*18>lXhmkn5733Ub)>4o@D>eyFPU;R=h5ujbY%`IuT*(=J&V6%L~kXvUW|>u*ggF)zB61C+-j<q5e;MNl<xqY$H>2!5<$B_HX9{iUA{@oifzq<1QP_DL%)Su0btbim(C}b1(sa*b^944E3UF9DNS5_vk%oB?tMfYt}7BavyH-ai34SP>%##VS$&deqdR6mZaVG|K^Tx%#QFdsu{p$929w_bzO@X^OgMef*#kBTQJn-)B1U--7FL>&0di4efn8eAZ}o2$0aY+0%eJ`Hkg#>&5L%?P{Aa6NY9~WpL)7*h>amuMxEN)G?*G-;*n)JX<4xh^DG*04(oBLAKn6pi!PDg-Jvk^_7KPx$oY*!BB)E#B6kb`)i6Q5AOPB>?yS2CNB&D$0M9Mgs&FdVWMdK_PukFk*s`kEfL(uPjZ3C`FD=sL7;D<kkR=L)hwAr<pav^ebn$&M(i`k68^n3ZZ1pT*|KmYbSS70Zb1}%Boqt1eY<h|*iF*vF>oP?WCCZQzU+NO^x!h1j&#(Usjzk571;abbWqyo%)SCTQ}<ws$5q}08;-Z;4~!+T&7!+YLJl`tJ=A`}-401P$AWI&Fc?AeSKxLY3PqyI0DgjELNPRe+2#XwnI;@SVELaF~SHMa}NE+P~K7`DlEZ|flBJ<{-852o!~R~(tA=2G<*w(?j8`|gi+(Lm9IW-9JD;sYLK#@qG6boh=vXk=7rF>j<@sZW>YGf9Q#w3qt2n!PTA`>K8DX2FZJ+T|bwrw(IPuQTJUnQyUV-}wH+SsKVW=qjN;lxpSkfau!OS`21or+QVNONoFe^i_N`gjV>|Y6iI9hW*)DB#g7Kt`_-A#)R-oL@~=Hb2eetdV!$2M4HuW(Zr)_Dy}lvq`kvV-Q2BqwZ>S<LM%8jbR@BgT-o4;a8mXjhBST)gIFCDDgws9j_wI*pB!6kh4UXs8v?wi-Ffj0tYi-OwbDAWKa*TtP=KeOQB~$5;6@Xn1lq`E!8(@X`;)Pcs(=@QYDzKRx~${}6fA_waNZ9czHcQevXoLLuGvrs5;_CnKEBUpNj@!h0_GaJ>2+D;F{bRQ9#ime5<ipF-$os}e`YMxemN-&V|M=23<FPTGOS_|wPCC@PA(a|L#Emf)I!S++_JeUsN$Rn%A`2(38Lb{rIvCq%gpWxnRr!6@LR}4`<nQ)726s1HW9cT`joy+a*XHI)O4hS#T+Qo4FY8~Z4<UL|8fVNS-h83_&fnl!Ww&9x>5(iou<2V1NrroH_}$CR8{;-ye?oxNkTSSRnTX&6NKU{TQq`@Y}3T*F^v#~+<(B?-j!0k#)c#zmejc(Cm81@z#JDz0?SbYvXizym>Pey<{Jtcd1R7#mhQ((lD#@pA&8kywYTG%Zct)sQnI1nF&5+)lR5i2m!f@pfC)XT$Zmj$ba)E0p?mQO)6I7Q#lZtmD?-Iq>@1PrA654-ZtLct=B7}Q1bZm3x)`H-u1sW7_3}$PF2_dv52zJE)1#q;_sPx8Mo9)cYA@--yF-G1L~cE<a6Icd=W(z3i71izo7_GcS07Izm+0YEC2sIhsABALtB|^LIUSAU9?i<ak;n|y>X|!xn&x2eLWWRL%Z=!0)DOyr2VJ9SR_uxnEiM;A&L2R~VYkR3OuV17#?sW|R-fsVZhT3D#0dh31I9qi38hiFB)By(SU^gXQP8Dd@zbIpSs!Li)mIhFwDuZ=FaOPOWho8Ht2vj3(Mv%v?!0KXmgVunoaT7T%b+`FODM8q!Vto3T8%HCHjwxg#Uo?CZ7%T{)b&ep3$Xco&A_VBpaACz)XAGIW8XiAfV0boWviQiLC6m{BcE>z+v~cyk+9MtActM&Pgd_TN@nl&P=<*$VIIc9Vypg4^_oRx-!uwRfY#BvHr<aSd3#7zK%n3N)8XK4IUZy>1vy$|kyD`-3y+<l_=Dd-@8;il#?1Cmb^^ykFprEDmd3kNy8Hei0@hW;2qb2yt<IuO+I9F@g`NtUgu+5q$=pL9+1ke|8TR*XT-jTkwvPjSUd@&Ihpu+$IRIDxu4c#nr0ZLZSh$GwCZED|+mr+pOcO=PvA3Hz9R&nU5x;T0L0p+O7|2G2LYgR;i}5*D_!xRl3V7B*dI@(B;|kKsB0ZO}Dw5f+fP=*^WJ(E0B$2+KKmgmr#_bMiw9ap+WjbWVNGV2&=9Pz;MzSSho}%!UAT?<nRqH@q6#a;Wuxv9N)>sJ0fu63!6rPfe9;D+puQ(dWY6OqV^JoMa;ipi3#<>`Xn~P4@-Ip?p6^vuIPK_yw6w&<>{D4|jRlFW!4R_l*8=RyUCp&GepVv+W<@rp5is{6Yi2r|`11i~1Uqte6=9Cv^ja)0<P}p3%1fT52MxwqSBi4vQAbQUy{F&2YO;c>umtd7M<sdgjK}G}b(Mcym2HG*K9=?a=LyGlfG!@e2r{L%#!s74{%56^G8~je|Txt;|X6f9U5%PbBQmsyj<iILn-;Ax4wH>@z1^|S97ePOg|Ce>iwzQx;ZE_5hZW(jKg{a-k2wWOjHx6l;BE2e~5j4q4!p)BR%iDQ}gQht$Pkj;a=$(klFWCYNW6l3Mkc<_;v=M{DyQ;|%Wu^wG7_)oP#)3HhLox;ME5u`^EcD>s$i(^PQwP14ctK0N+F&$Z4R_r<D^_(^e$ug8{m9i=uB7~6GEQ_tN1(-W)G##X)GostAC%A@pj<l$lFP9423Sgvlb{PoPM;7{S5UQ5RFwu!d<G#?9Hj}gyMpAe6Tea2;?k${99Yp%n1uGBF!9M;8c_@Vv#XRnILesZm@x-_u%Y039XfNTF)B0n-JL23qK~v_C@u3LlJKUk5qY_5wqI&NH9495<8m9c638N{hM3rNc>9ZD2*@}>3+EI^5N1b2H;#jS-_8|btt%ZQEQZ$4&zg$J`|lt7K_J^Unm*m2wKH&sNt4k8L!{;GkG7Gc!&e+e;RrxZEKnrNh}7neN#w;@3$T3n06=XfS{WEOw6Zz0zr-Pg{)k2GI+i*clR`J~jrzER{2H-D(_fSM-I_159ec%<Q}mB=8y{>Sij+L*uGk&rSIt{T?s}NbTbl+Ag~SjQm8U9|hEX%+t-}v)Q1s-jg=->*0Ft~lO&z&gZm{O5cjk{tO7(!=P)L`?J3)ttGX%YR-%AvnY&T^-k*>C05LrssU{D(N7b&!M#@E?i`(PwNpX|u#Kq9PWmH#C4;Z?%2vj<x9RA*C=YQj76Y@}lKrIt!pu_9?kg$<*z_%B}IEC{xs8Rtd98x1LW9b0Opb7QQXYiywP;9n{XS<m99${JH{y=-ZK=y$G+;rUouOxOS`{&Rswxr&F%ivXx-nsMhy#Ij_Y;w4|P1<46i0}-rQ8kEAg_w*JT)pM)*CoFe|g<P643NTSlXqEzUngil3>vgfjXvr*I?uMLVF>SGS_(6S<VADJ#B<-Gpvh}ij{$hc%{1PiZEK4no12=`b0d@v|)aIexZgzyRbAo`MmdhG;0_yZ(<83&pBRi3e=I^p@=dvax_#o(1P&&q8kPY@+50|5)K9X_xfRj3NPc}%S#!O;m_bg96U)-)h5SJmO;l>LMqh1(aU$scFf1kRK5CnY~(s%f+8!K#%lr>!fl@5yCRzU?Fp|~Ea<_;J3V`51wLqx)Zk(t^8UouLNP=|z;C!J$-ZAm8YB1FyNB*rA^^|P}=J#uyHGu&^*$cbFGBD^#>f^wpP2-y*-ra2?Hpv4*mT!xZ#+eZ@9JUDtMf!{E`#15CicskMf26;UW89$U5X%tqc_z+*&P_-oJtr77d>JZ8m-Kqqcn01dFnR*w*U%BKcv^qu~I9}xZe!ee>TXHj>heElrGN5baD9>{4SeW717blMkL1Pw&6_oQAum4`(mlUoVw;}y<P$0iB02E^Nu;8Hq1&-;pS$xa29k{yLn%@u}lvd~$Fl5uwAJH}(0vDgSk`#4x?TEFpG<4uR7_z>+NCXrDGgDPVF~zkBL1C&9Ohm?~f|}LEdcY1V%9eT~JT%T@;{H81K_T1s9g0bTcJ`{<bC$g4+Q^2|kUyoM4idyWTw7+=lfAG+pu~kc{BUID)!;;=&Hk6D0)D|YMm0QHt`ItxBfyLXyziI3Xym@zW>3?@7G(QO2*MLOn2aM9XHjnFMx#<jDmauI^SuHkByts)J#P4x5MH`s*rj~i4s1CnnY&uTF9*cvxekaD%iN_{Pna{%q+D)ktlQVKMJ(2D<#aoAtn1rWY4Y4lHt&r`P`0$Z?bjv}8NM;mx1<QWSjleGa8*|xE`DZKx_p401@Lo6zGtdg_Ns9yat&(aVk4XIX%((u54<RuoL%6Q4{yC!pk+9uOfI}8jc*OdX1&;YI=pA(Cfp)_BvAv@r3d<$4d21#-1Ilcqz@FRm%t~@(@W2+v|3bdNoLIK@h-m^mqe#?iwA0yEqHixkibQNtD|_E6a@HtlygOZJ%D?qpOVcB;))ffedXW<``M*Gq!D_$DPQ(gCE`T}UXQbJ;a04wI?U95$?Qm7W<=%);HC?o_;j27Jd-p#utybk22~d(F;i<cZjD3rNf8>o)f3z(;&eW6bIM;>EFXWPRSPT&s8;2X@@##%jYBwkjVJ`THr^okM4LWPqAQoH7477i6d8honL@#U;sD-f8UHVN!3+Qh1amIt2sP=ztGAC)SQzRKT4_qa4dR-L;u<)#!X)LFs;L5hJ+glbA3NG=8$+m#0QF>*LPW>gqJj#+>rmvvK){uX;XVYd@-!Ym4HcTx5nG%Fe!e9chIr2Z6fJ4}cZ-g7hL4uyx?GMXK<;=z5q`xQ=GaI3-s~I$VcrZkho2ED$uH+z7Me!zu@8zfLkJ;L(M*|V{Y^)B&IWzF*nQq~fwQWK8WhT3tg}XsFbw{fE1M7%sV!|ws2%yE;E#nA9I-aWFg5fOhE@ULoe<u{&G))<7#7u)Y{V3%Wdt(BH9uurJw13(@yRF95Z7FwKcR+r>qK1k27e!K*wJe;N~r7RxQ?j0!AqhIJJBgE#rrEjFgKJ1@-Y2Mms%d+eb4eZrKKk0T=zod;36a=w0OXoCNe=@kE@f<AtJb(EQ9ljB285ydW+<Bp*ijn<R=D^2zx4HAt)yHz__D#&PyjTv7&vMMLQrWz31>qk?cJ7G-D^!v+@D80zUYrKP)sPJCiA`fsJaOas3iQ3M|JwB`UuoU{M*r)I<}|juX=l^txJu(k=nugTF3;H<(^%J$^roKsgc=j7Y9k_dpHDgk;0I1+R)~_*>fJ&}T$$Pbs6#2-OGcpqc<SyTrU(&A~pX7p6A0HJBAyEXjXgP6J`oDCq#bH;^LQGhR}N5Yw87=`qzmw!E&eEV%M618aSsedKej5uplwLdA|B;yz*o5lDvkE*gRxGwskmtt|bQPktY#^uJND_}c?o6?RTEdz!~>nFNfKi)<|&{~hrbSC``50kkC#mIFnr$ppdrP^MjooN#yQ0oj|oKzk&RA%cfBg9;<?-E2Z|g)^4^eq1W?EytTrc(DL+(NN?8WmR#QWJ4q8bXP-)OZzkIxp#O{w=!q?3jWraOoiAtrx=5QMS~XFbo;q=Fz4k~_v}4*IA(tGv!lHe2Dj8VLL`OqE%ckSUQT^Bza%~G?faY6Mt6bAdpb^4xI<egMfQn$YoDaXy;tXb`;Njn>*aLpV%Fm)l%A6UwpiFbQ@8T)r!!W+hpXU6A7`~zc5<N0!$DCF9$|_daZSmBmj~ZMz|3=Qz3JdE>oWqZqx1#uF|*fWO(eFn#6UfZHcj<w{ViH>>VZuhI-_Iw`2ijIUG`T=NkgCb7Ue!g@h{MryQww|XZt^3?jlK9O4i7J4W0g~@YWEgY<xL)DL=Neel+(7^*El<x~`D;Ozs<z3nwCHYuV1*rf+@9HWaL1y1MjzvfP1AJh=jL*7R)$-d2bieLso5z(+KqGPVaW2&b8Dnk<EeWyd8i->ez%J|WpR()l1AcX2zA1Tb2{SPm2D;v4CY@l3uKci3m(!_8o!j?rLEu0{OF2N+lVN<fm~M!U2)%yr1evWk6l*#S{WTi^DSd^SHwOl`KFG&&9>$=jc`h})@l69qO)1xR;5oV-pwkTASzb^51W<y2lS_<b2f=`ZBGVFh%j_jfw&Y6zCxMnnGKmxz(1vgOa-VY*LV5|68Sf$#g}owTh0w^c<PGiT?{-FvaGKv``YsJatSRG^71DWdgks=Xswpi)v}<ie|CIMaDrRLdUd`!7W)0LqC`DGKF);v8mDy7aBm9Nkt5A&xz2hq%C0ATTR{s9Txo$SB$rig?15`(O6y!U;28SeDaOQeU9XPhwHxi5??`@#sY*^!$P!*8m?t!%t}Ql--Yv4WI|e`w~_3kLO9Kl1ik1<{e5qrxRHW$a<cPF$Ldo7g&(GeHqi9z7Rrmjxj8_IQw0|nBOAlBJ75H%7!yc{ZXgZ(_!$NR#}Q(P=NgBDhFf-L5u4{z9ja>uQ>%c!ns5tG62FQ6RqUiLmw;kT3JEoSDw5N_{4y1z92ppsD6|Pj8)tbI{ODVUeUR&`UBw)z@r!Gm^c~BfqpC*U^e{&a7hbf@~N;u0A*E?7r~JH!avFk+_sGe&>Uz77Y;T56q6oSMuy-j<)kHG4g!Fls-m$20QS24{6dTkH(MPNufdC4*j1#%43B-2IJtV0xH63Sy9cPs3=q?_CF@>j`BZEG>ZL(Cq|6q>emcU!-)q(Hj3j3?+|F#@h_^}W2Jnq*ykqxPW4~0w*=lYPoAYh&3Mk3mq}3c@s@V|RtDs9R#q?b?BYk_#ANQ{X>}YA=PU$C@QiPY+_GSEu5$#kq|BNIL7%}ij!1WIyc^zN#g55*xga$Z=1P!>i<MKkt<}3$$h8Ma4o>E@!q#XBCp2*+W3jYIzWrJRg>3Spt;}BAvlh+DfFi?sNPv=!^c;oq@OXY?5Hj^@DXxc|D8`-`A5t?GG>#cH!*8p}QBQU_Q05i_1NOSSV7oB(p)fby1BphGa7QT7PCJ;1;bSVdaO9k!S+P<+h@Muk2H%>||Q`F2(V=?3e0hXLAx2Uj1hgJhdh{EBOYDY@t*{la3rpQ2`b%@QpnJ1<?Zsb5x)ulv@3obVZ09iGbwr~RPSn@5MYE{G=&Aev~&XIJL#un&`Tbto=!5D{Ga|%^qhq6|fmA}s(dV!}fNJ}^=-q9;8gcOlxCHu+xs&fZO_&h%M2+|B4yY%Y3)+uDxBmzf*u#K7rEe~8pA9dykJv$`u7w{Qb?)KSO@@TpY_1H3TBQKj?O?vkT%%-Jf4NLmbkISoGAxYx$$KO%xK#@k^*g2}Ti$6_O;#kM%T|dUm4LW=0ZDm)YADI@{#E?r~LSW%h;JvV398~brSQdFoTa4?yD#V)@nN2n4f+Bu+d^1hTn>^|KBFx?nAG`xe!dsJSJ%Rg$*?&{7msP<Ja%B@@6+ocH)Y(*LJCY5>IqD=cfjRCD(so^JB_!Eml{X}{{0=uBBzYPLgd`opyC_w|G$Tp`AWR69eeA;n=JS&i0E4`BmomV}G##CtfT$6s?UC_G{pEVF-~p7C0EYRZDo~F)Ff%hVy<!i-4-X2G9@OioC;T93X6*ZQnPf^SrARAxwyj@L^#oyz0Gj}y0FA*(1mfJ2JJtDMo9jjMxI~&IGer{L^>4efJ_0BuuN1<fhKfp+&m_~bs+MMI;m!5z&!h?SdrZ=QA00#>50c!vmRWkb_WZqM_qN+wUB0KAOhGs|;^ZiqJJwGrYqv}1j7fJ?Zs_TY!GW`-r(}DH-J7p7vs>RoCvi_-xAb=1xvq|6tt5~W0r)MMn;5YDqqwAB@sacdbl*mj6uC~8|6{(9$Vm?K#KE}#ORH1ta8(}kOdcrNosDI)Xd!xq9h=F!R}Y$UEe3(GsZpj-g`H|OB4Mh4Xb{*QC`~hIrlwi`leWH;$CgtCk7C7Lw&{EnG}Z#Hv!67WwJS@#VDHt>%hn`{sw_j8$D;JTn}_6KMi2l2N|v-9(=ZwK$uI2^{S@Wd(NhQYsD9S!K5_VBmihwr$|4!~^yOW)N99v-jRP(Oq6~}*TjwVk(sC=go-`2RDgj_i&U#!3(}(tB4e&nGy$OPJs0IQVp}zqyXLY$&6!Iu%O%^8<LXKx`JQYh-XySxWEg_Fod2r)Ni32kNSyU~V-Oy_*rO+?Mq2*;h39;NrA{<XE@Mx{fRF4p>rl|_`;?3xL3(X`k+Uea^RVD_e4c_Lhw1e3}35f|-42+fQq2{t{!|$1o@@p?v<5$dcW)}Wyu@pZ+V@z%B7L?`6i>2hYLV5qExG_^3C%bNpIYmxoeA@+&pb6GxTpQheER2R-)wdrv)8)~jxMT`4&fDd3;aqQ{B0`ox?K`Uq%n%U1fUR7BqNY*P*X**fW8ZJ8{rwy{Q>q$<kgUUMqc=%w!(b2~5)urB5{XEh#z2e$^#j$-I2GvW3HcA~Xv2nit#JGco}oSCwk2Gs5l{z_gy_18kR!;33OnqJ$B_<Y7>GYA`|F^<NW|oPwFx30N7ip}T7g5Xb7+GO;<PQoK^URoN!rVt370Xtd@kh4B>f_O<*b!%YWQr>2!l>Fm<ihA?1$z=XMz+YUbvi_Pf>LL%8HPScBD=@2*0PuS<^!xs}SW)W{NRbV($Q0AqaEL1`Th40exo#tRH>eN7VKK6--jTc0tzeNxa5b7tyr0uy(M%HO)}W1qIwj|1Iytp76s#V}@HJQmuQ*(br0`JcUJsWnBSEC9X=Y9D~{ln8tk+C1;O|X9vh`o<1`JBq-V8K9xYtFH+g5lpUUBDC%NNZ%Qtpv}}|q<KQB{p9II2aa)cGu7sD7k$hg03r~^H0-n#!_DmQ~7t#pucUTP{g;p2g^Isk#!GsaPqglc<C3Bz5uS5nLh5~fE^V5UI0NjB{_`V0a_FKZG_Td;@G<08LXR&VLmt>!xTRC2!{}4)^3kE;@`T)T0chOuX(B9240)cD3zr%aOm;OhRk3!5q2GJhEob$c~Qyr~8{?q?>b1)iil91<2=Px}-HB=VugK{v_ELQxQ{ZM>3oRc@4&tWi`g096pg2i6Z9exlP?>o9F{Z^1Zj{Np5@wH*X;TLF$u42g;fT1d!PUoE}UNwX&su7rU%WMF-!q{gG``^Y5xig73G~9DDML2=x%$N;|_i980ljoWVR2ges3r-SHGfKxRbcF-PNL|8=L9;b%DImQ$<~@*@H|8CRl#{!Vq}qu?GZl7%)%AV2w+MDW`2UH6qS?Mc@DmaK0m)wYlG!%^MJXJ+iytQxE_J5BT+a0bT&sDAO4ekiFrmQlwGAW4#QXoie7mVISkwU*J#i`5=l{3}{r<^GBmQ)h7jEWSpRaVjiPAAIia3?)CPM(Fm)~DWOm|o)E+y+6Jn830|In`b@{gDZDxeh4URkC=n4D^?_wn##jSBG#)ef?a(57@FW1lV-0NpAv;n~gWuR2?Htd3oEzS^8Cs?Y&lgVveR_Z_jYbMqHUzLH_VOysS``yK9@EAdx50B2<PlHuRP(?ZKja6<!gcq;{T$AP4GdlpZV%&6X<-7G~k^>ds<OT-2)j)+sTWJ_euL7#xq_xhps7E)jLMUs{QkeW=r82NF`>BPoE{`2EC`Dtw`8{d=Vf(-3Rr)6evmtWrSzIS*IepM-g@JZFyu!C{mv2ayk(eUaRmmRZ~ysm1=x=8qLxANnaG***^e<GnK`#W*aVI)JcG59oiFMS^Xx8`DC$~@1#2ZwcZJ;ZPmv4;Qs%F~xpsCgE^&W@|3N=)H%)GNpGPrcj|Qszk85`Tdc8>eDqWdGP{!ji8qzj#)MP19B5Yzdxyq$#sw*ysh?g(NI_mseF7oClG))D`CY3^P@k_~9^t*h3m|%r?&ZkVSl$Xy2Lcu>oezJ|r*hI=O;Xb5Bj2g{DpzU{2dYtB{r5$b-p!CAdaH4L|gU{JBT1AOEgbIE>HNtEwle97~AA7O(WR73U)N1JvdSe<&BbE_tA>_cww>I9!d+DT$r0B*}M`2FX^%^Q&&D7ALk14uCMa5#NE9JtaA--lbTZ)d*+pDBRXwVMoNB&Zui$yWSG}GvQyMhppl8Dsv9?U5mA8*|c}x_?IYlVb@y-=>UAKGhL<a1~Fq(muK6o6-#ed8VHB?I0b_gvoWAXfqf66*4a%QpRx3fK<1s>Aj)V!GPFmsVY21hnGvj`&*GqeppeUDw>77$aVX9x&Iy*AJljNzgWm>YCE2f!dOpZ&sYG(-MQ*>dux@m1-q^<Y(N;ClC18Fs!x!mASVYI;x0g=Ekpkq>I6~CXM4?W3*Or$Y(=^hiH=Q+=?TK_QpE<<n^OmQ<DfX_f!1$m_@d$r<<~&miqvc|=hM$scm!+S=Wq43wh~MRQ>r>z7Sv1(78Q5YGOcp%G3fJhJf_*#2%AA|!5s-%hkoo{ygq~rLrOD|l*QPB<L8BH-40cwqHKG;^0FyQZ_sYGqZR|s5=j?Ak-e@vxwtJ#7YGynNIZ7(1RYP1*_FxZLj7~19H2xD4M%+}8d~X6efr!Giq<?k>;pG6A7D1-P8zqejCXMG&EGWe@-prSzbzM$}*#N0R*4O&zMh={Bq0reDgB|#dAJEFK?DKxHA=BA(2F$xx1Fn(syKw6+0U^De`bNd^nY{)i+VazM=Hvy|YZ$Kdlw(Dx9r_|?acIM#Z5}C!O{C$aG3#W<ZWbUukc8=l&l+mbrvyeg1>5iriEGyX!0J$8^aX(TTHAXKa5gjK$A^%+8HZuQY5da5-`;jR?fdcK_*z8*l`IOrCg{(irck0-(rf7<(dF=JWYbnl*9GlM%N9Cx)0Lp@TnC$F4P?p`NEob6ti)F3H^%~Hv?iSLl~J&OD{WL_bZW~WA_P3GsO(}pxM*d*Y>yG6ltU^_kqy9{52-EauZ`-Y^5(LZHlm?kpJ~HfBnBP`pONNWHhb_&qgfqb+GCSI8#*DBvuhjt>n*<AIzP8FVtOzn>Ci1))(4xQkDch`4<$R*Y2<0AP=qG`>#fyWkN?>%c&INk^XkSv@~2QJ?{t43<`qg;des~+g%Y@976-AT^8F2~#=-~MunLcZ<{`meusI+eB9{1*(lv<u7ts;JFOphzk%S|%KA@J^q8rp6z<O4SW(<uJ#39G7)bwlw<R0(?UNT}5VDg>KuWSPx&|$XJ5LF;)^NpTe3D{zHbjp;5>qPUBAoW=UZu#I%GPu&Bj;)+nnT@P&ysrB*)7+Y7nWX>X;Ta+#?E4n^fNp8_h@Axlg^NFE8Y3xxXSFP_bIh8Z>l0BqRw8Yws6YI6I&5YhtF+0LD$>n>+9pG8r{LTrz{}{NO7Td>Z<)3O!Qq{xh#gqK_JklHYF7jUf<PT<qQ)@zqWKPmQ7}j}Ud~=m+j^W<t}BC-8B4INoV<@faM2N{#!Asi6kin)8~qG0)s;Cqb+1W9_O}OWTQaU8Coe0i-ilg2NcO2i*wPCVi$bFwzijk!QL3_9L%FS;p$nWoc^j*AZK=lSZF0RMK}l%@Aex%-z2lG{;jSO`S|OF~ltH?q@bKo#sdXsKuG@~FET+3R58`ZzLA5??Zg*--csji8N1jD-g_Kf2?H3|pG$<<XGdt$7t_tA765wa*puU-foGiPzOo;9MV8=Pzh`gc`!apHZhtUku;*@e~Bk4Giiv@U1Phn5alOk)ux^X&?+5O`NaIFI!Dn;AuTm*3!g+$;|w9x?zLd^@|@zO@`mQ(AjCSY)dN18wE+qemsrMgifuC)E-$AH4w(OP&+@R2F#3BR|DMU!1PlSok&4Me7(IlYN|fjIG__TqZ`as5}}?K>yhnFVr`)Fn*jB^%rmzqiE9icWZ56yp?OB1rruH8P({SAK(PC}lwJF!`>Jru8ZL<?D{rAyzpwJjNgruNfZSG$SV=j8ilQI<zZ^b0G=};v*d^n1mAC9xJ=Tyv(;I86>alO^r#}dhEfRJ%p_%BCoxl3|tP45S6k9h2nwYV^itLgDV#l#~q5;+gm^TvaZ1xtuqZCMNT#vA4o{s8wa}vg;^HYd^7>BMcp=K8hY2*)mEjc@2AH>W>De$vm7v{tH7H*D{jp*YdStUj3j(Gt$>1DZlj>YQYL3k(S<6AsFLuuyM+ffXL^dJ6zXf#O?G0k0r(Kue;s8&dM(4-#6b~;_@f512GO?8)CzXoq-8(lmMvYd(d-#GL)bV<K&0PIB2Nsip~sVkJKjc&jl*jj-aS-PA+S1F*phor=RJq5@&W||#<jkb=l>oEIs>`Z=UOYiO68|Q&;2i`GG)I@Sj+)Xaly@z?h^Dmu9TzR8KPV~wA)vrum-Rui_aI43F=nG%L$>uu?M9FfD2HD`1b&3nBi*`K;h*Gn%FnqLf~fF-0m_Q>0F>01srx6;W2^nj8`u$Rq8N8xTKH44GaPr@=Kkm-MRG3%Z>9)fWPIElEkZ^{4mKhD~a|^MgR4%rPDl7sGkrf=5%^G%6ft9Hc5)~4rwCNV+g5gs8z(kZ3K_vgmw(t_n$-DT#&bS>KxWSalKx(?B@+|;|X4Vu!!6CQy0sRpghDTrp&HnO+BWHDR2akohWZ?5?z}A^i&N)+8$d|;3sG#?E;~Yg@m8kSpUhJSi4{%7lEq66^RCJi<3p&zx$Ok><%DEAI$@~_i{CXukno?x^J#W<mnNHtuVZO4I2|@{f^Ob3q$MRoHVa?Y*m{CZ?o=tfa@;g$8IVMKJdEMtP2{&g9jus6Z=LfuC(2|N{$%Sw*GVrozZJ=9q#+crw`G!d(Y+j{i+Qow<?%RoLz$rv~pGn`o368a2nsR=%gZu$IL{=Vv6RlZ4o9(7j!(?gHJzlKY|YC!wr#jU&9pEg}#PaP-dQ;5uXQ>;DPDJrh(s!4=&psiRT#csZT^_;_UZ1%-W^QtF}vhL|QlKnF3S5nDz*9<VclL!DMMWR36q3VVT~dd_5-!H1b1c2|QWc0wkul)R1d<ZOfNX-}ySxG9U6SAMP_cj!qK(+z9iQhsv`~kRndY#FeoSe_$ncHmLgu1FG)}Az(fLE6c3`9)!@fI)8BK@`kfx{Ott}<j9GIt!b3at2Nl2sB4oimrm??BI&zL1E5i0HE=55vVbG_HMw&9SZggu=O!F7wO0tpUSJl*jO6UB1u#m>fCw}vSGZnB(5x@K51%UJ9C509mv{wJ@p6$@27rpx)G{{a#})eW-pxDoTvQGE?c0XcxOY+K`;C2wIv<n6t_$l_i4<s~0z6;-NDW+Nkwoy+(M;nyYgF({aG1Hq6nHkkMZ*b1J0M!OT`24&74{{@eZjbR!nXd90vfU7(F3<#6RN$h3O%6M0!$hjk5sVsDfGo2YGa2AP|$(BvADAmaIrb&40Ez$nCKhY?g&Z$Z>q;N;@sZx8DcbY#>z*`C|d;{d?!7hAiywYva42e%dJZ;6dOns8W&iR#Wf&=5ndN6y)_064!emrm@C?NDI>w+;{ke5UXe^~s^z5CMIW3~lo*<JxIn}c!n!l)=1{tR_HEbW#srn#lk7*7V;AP|KF5Lid`p0H0Lx@-24=3$Sn}HrCa|^oW*zwALt6U9UU_}QnU-)l3ppP(Y{F5C1VJ%Kb`2u#>@kGrHGp%pjT&o*?-ZN3`4LMP;l5s69*iAJ)SGct7sR;$dTKaN1NB9&KH1~pMN;8}J?uB=hIVjq{#^H!OeOGK269_^r71<t)Q=8xLE3_;HIkh=!pue1M5lZu%cZXzz;?u&R@g{KeQZC76zmifn*vJiz$ZE|izpp{^-^xgkCqf5J6id}c*4Gr8m>jprqSH!%bO-1hmGyMx0ulsGRc%uN|9RbNOcsDCI!Vy;cEhA0%`)g`p?!O0gRJDm;R#v)wtu=2ngw}DV8f^)=aZZbm<v(G6CJL-+_({94Lv+xo6>g$082OzFNbTe3dhX8MPVyZ7dn(`hOBJqgbxT{6Xr=o8FooF9WlO(lNiP<XVHKc4p|SoAp^5o7c0GNmdf&Lp44|HTLYG?XinUSxyYA+Jr*sJ@fe1(d{#wJyn^J%7zW9D;mli%Zf(k)TH*Q*_e)0nXExrQ}apKPVaz<qCMaMlN@c-$)0KuzPWwIHNE9)Oi|!Y0iZM5*^Z7ezv&uV_O7?`8gr%MnH=icec=EDxXtVV1Dx)|Nmwk9rU6+_TBZR0P0%j|CFtEGz1o3$taF*JelYe<s=urZqdhbJaYv<s>!d)r=#up5js{k?R6kmMbm+W5iE`*r7|?+V9hHm4fb%xDaW!V0%oneJW-r~D8-8%8%~Bs*{$<D*!Y+SVcsUjmDv+B-2~kRUrm7pGnUs&G6b8tJrNK~^3y_5zEDOWpKyYDkFhCH)f)|iytG8U5#8LY0WE*vKuhGeK({0<94QM`IAq_MQC`RMfj)vejr<u>8$$O@4{2{k{pgq7`y-vEh=Z2RZY^Lu+1GV2=1GT>8Qf(+9PRMegRHL*NB}5x<9{5t~al>PvhK8$#2EU>^4E60`cwA`Bzsp#8*+ocnYxsC|@@sC_L=_?7UaDNqr5qv8_EzeNdnVP|Twv7)l@E44mQ}DBWnZ?~>?CeV29z|5#BtKe4mi<4alE)eU!R=BRuRc&fnmX_?N+lU_GhSpMY(|dnfh2;T_4p3LCyE-pBhppy}RnR@ghBZd3^dq!h?v|troX;-(fU6Y2p$sG*maLeo?i7W1%rkKWV_}dcUW(&^>{avDW;_rIu{fDyvc+_qeufwzkMkCYmWl4|@5{$m$t&7aGK7hj8>9<Cfd_;qrS_o_;in_*riACRSEHl0J3qOvX?%tbFzNA;;?C&$V^PX{!0KMl+|Th1bAx%h9{Dck+!s#{8@|L%IBxy=}VuUh}gNbnazs?)6cYAk}7l8w6STnD-+&zCQS`z2<LaPj0y`pXY68@&U^9$+|uYVVgG+7|K%iice|Vk{P#tHk-|=WA^J*P!Qf=-s|md9yM&*Jvn}5-E60hZNpTFv*C%#i^-ZbV7j!-00ZRk#*Eu^Cg?%i&FwsHo#gwpXQPg#KDhknmYS|U>Bj7$Z%wzm86{)Cln^13kO-km*Md+N3QIvHkU}3&I1<)55KMxC0umb267Wb+gnK4!s#CgtPFc$7U7EP`u;(T>DgA*Y2_EfBQnF^I6JJtSH`0$F-N)%l3MsGi^O}tD!cBT*NOF;b+~vK;-n@h3<dcnsX?`TDGfT%5Ql=gbGNK&lR^?|Iz5IC=nKkRWvf<*hS(7X)kGV3A6G@0*B0ORuLOFEZ;V{lP>`)C=<Is>uIygAccz^>rLYxVQ0t^U_;{ip~rzg|Yfk1uA36Ty~a>G<EkfR}o!x4efR4huvpo5MkWU0nt!GcoyV8DZe=f-K|P;`j66Jdmc6`ebcyqW>CgTtgt$VV;)!Qf@kL3BQt#NKskdsmxFFSVJuHR#!U{iaIi%;k2cjLRC0E3P)KI9J=bV;hlLqH{`{d+1ehQT4HR)v4-t)$?Cwqm#zC8*yfz+gNt9b<;0fndwlqI`oU`{8_Xvn^#`;7%G0u_B$WDP27m10fC8ZGCrDW$4nw*UmI4=c$R`rx#Yv9Lqr+3#LIYf$T4#UXY9Cce)eZ-mqA$Ay>CEQ<`LARGG^@pVU#cB&Bl8qO*FzbOhI><(gx|PJ9X=-+RiWz`PRpWn~_Y0?HTv!n$^~zI-2PNbxGWn7PYXEmQL@8kb!pDZQus0Cu3#mp(M`Gky(}ZTgL+gqw)Nwp#YOuG9nuir7ZgV53#Sp!CcmEYZRE-%(I#8Y7`m~ZJdS>*w#taWq)Sx+ohAyt}o7+g#nL4kVmflG__9mdUvPQ)aK^yCn07|{#AV@6Ud?8$<%t?L?<X}>5<$`)0_5}7jloQd)vuM+^zfkgPKGClZSrYT}rLE@0||N#P#E#=drj;F%k?IFkny|IG_y5q+-H^iV2NogoMyNRq*qeh^)03XeuT!STUg^0rU!4!4or}CL_a985$J_mJGE%8a!A`85S2DG|q4`lqBOqhVrOjfCflH0e!Y>b(c-qH=PMdLgKM#QzQ~8;FEJ|emwnoD&xo3)3NZ7>X{Fp`(mKU^`LQ!0S6=^i6RqPpOo8tXrq&NYv-?bIHyCE?Iu4?e;<u<rN@;2vRA82q90onR9lrT$}<Y(S+1*1{NQ#5!Dm^DF1>1ML_y8WdD0VSuT{cXQ&7iv!;z?PTpUN4O=_Di)g^Y%XII~c@mres<F2~XN03ht^!>`p|MWg>3K#$e1p=%9pn%iSaX|(?k_a*u6tE-`$ALgyD0~p0l|#jGP(4uaf(ar{go_2C0R$W(6I3996MzSY1$A*KN`a@cQBf4fQI&@QA{+?j!l_)~hD0%n$0dWNLjXlY1k~C(69phZfB+T~64C(yC|gv1riZ?B{Y8>AiTHWXk2c*2Ym=zz{7CMfKDcGrAIu&bvsG2~Was<*HJAKxkUHgT+Us0@d)-;GeV8?!ag#o2@7+irb)4A@qcfFNBZ|)Pv(bLW%q&IiHIu7TT_L+>C%2|fQES`ntlP55sBts+ds8h#HcHsTD0SK3?q#b1H8{)z0|fvS(6FicOgCjzj&!(ma4t9wl+C-rW!&AGzuQ=Ve^nBZAifFmdyhFOCs$8*wMF&r%E=asWHa^#;+Zpi&-z=}e{<nk;>cOUO!1IQ(HA$Z8L|uuhYS!AQm~9LDIl8rWRhIeElJWo(zDu9m7#_^b(2flpv$x0Ui1>I5im`E%h{RDuB}_l^c!;h$u(ZOtdx{bqk4Q*Sv$6=jcfIe5Dcf$Xo8}aVatb_!;;iE!s@S&^du<S$fsx-^bGOnrd2fBv;>;ft5q!3rdgVqz-kFRL|i5&E+;FnRbVFIq*@^%swuORN^!G%M9y6xexiwn;w-gsqNgD%yJu&2=B<yD)AMnwj{TqAb!*SYaW<(gH2ol9$ilt2<UGb6*o<{K7MUT-f??4@K%NMS*0Hyu1(jHtbKcY+P&NPAbI!G<OLuRlOdB`PIdk3p`2A+iE!Epqq|<^r_U^3Ndn{KIf`tu^DYH^B7?q6$Lx19v>0LJEWDcDNtRz;fbjA_%0uxaH6b_G$#PNVUAQJVY)A#|IV7L2wyStL?U*7Mt?eEhI9SplW%bjf{%g*n!6r?K@Yo*7wuLtH_f)E2mC@p4P_~I|huoGIj;MJXLhU#_O#TMnX*%=$Buojs_I06=KY5_dA=Xr2f(N?o3<zR4#_L0fMv?GWRgOprTra-h#!Ou2rCX{*n<-0;-99iX2EySx7y%UZVYL5bK5|FuW$Z)73B>2DWpuDr-1yH$Ra19u!^j*9R&^EwTFP@^E8fHg^_=ksZn(*o9i~TMhP~r>JeH9QeMtCjiO)+(LeFC?Nk_7xPAyhINg8&YE`a_bSNhA(p<Yu}Vr4Jj-xvVD{Za#rE8gDx-&8hFD*j^-j+bkH>b0=UgoRyo+X?2u4%2YS4n6XF!{uiI&70HfUP|qB9!Jef&*uc}25|a$Zjo_M;0Z0pLs@`pmEY)EDoaOua9`-B`lcB~|k$U&4Q}PxRxUENAk0SOmG=m4a0%?0et-CLX5+&;SCJn?=I8D%B*kZRrc}G4F1Ba;!4;AtH^KZBp{`LAhOA=fneqhv&w-?fUao+a@3D``!zmFL77_d%=CxOQyRtUBM4KkBYWEbd)jKQ7X?gU8%rKrH`9L0-HZFpDe3^z8U7;5W;uRTt<C#w`<8Z@l*Twej|BG&d`JR^_e9;Ap*+Tgd*MjNhF&dE^f<Gt$$1pAjroKd8{g%tg@u~-fMq|l{U6M<x>3dt(}Aa4OCb(-_DyI-gBYUYCj4v2;i=znR>!#i;qgz~tnKu!SFOZTs1wtCwWL;?MQ`eC!q?2b)I<?&T^hef021l&4Cm(j;o_z+&MT+>#z)22|o;rDk5Vm6KjH9is-&7#IUbACNg@qyICXi{Rho)f6GSWz>ZxD|D#Rknk2?86iH3(j*3r?}t1S*B_wI53qgNy8UGmp9vQ2lUm9b8rYb%Xuk&cDcg^CFr=`K&)Sx36in?cIsX};^ICWwiLx+uVge!O{m(bP5Wn<N8ITZ!5g}P>Tj;O0SL$`WXnVOJeS>Nd>y=Hy7SEM`e#kE?qF<xEti=ikGSbm;_a>RqYEBZL?eO<rHfdw@%X?C4?p$N<$Js=vhlr8_pN)v#O`in?vhnR%ME(HHNTLmX9hTSgeqirW*xufZ|j~DCj`)S-QYceKD}YP>>V@*p+OyvN~vhw+HR`+!Oi`ew_}*9K;5(oEh*db#{_U31DljV#8yT8zn??6J;iQ235jsLq!!NYO+wUdo@zzX5ecy`WE2JqZ^1B*8c<`><8b8So55Xs;|#GoSOH<AhPsI=Hp0{hMCY6-y+NbCEM4)vL2v?^3?!M1dm95zy%zsG%+s2zu+F;LYYS4b+TA={zs3Xbi~cU`;GgFCp6yOKX2V<y$yO15GdlVfEvP6-kqS>!6LEHjeo=c(URP&sP+VZE@ilc(vZL*snLj{x2J06d>kDBql(UXd*wJ3BNVdO`n;uMjfXa-z1SsP}3c2QpTCgVgo<9E8?18`@%4~)aU7#fOUAEgp>=oRK-IpQZUsw9C6iF4`S$fZx6}j_vk32m+^^scCFXV88`dI{l`2Z8K|Ai!<l52ne<ge5f&Xz|zfQ)z!D)GL{I}f}+rS(ZBGK!o7bwx)x*;|>w&0;1&a77!=ttfV>dO2N^HLsVzUk_I9nafSZ;?t$iB=-`^tZ<}4<dM85Ls!f)*XIz?av$T|60aa1!GI6efoW)1<uoa25A6X0jZ{0%;!N8ESsRawbn0XNhJ{6?L`A1PnH$U;-&;lMVHZymL|=rmONBtYBWLV!0-rd55z<BYCK9y-F{1m9+#JiF&Kttd2n)gnuedcC)@<x&HO3K{+26S%G^_S;5Yg3jMKVD3pTl5V*Y~K8uy$twM_XCWFu^_4<r6cXY*{qpRPB5pb9m4FzD}vzo-g&Ls(DIW%5>*j2=;fs-?_WQ!D*ueer>BTMcs~`QCeAv!-1kd#Q`KpzAAYT<>9#2kf9!m$sUxkn<A}~Zhrpl%h+y8!VHZN5+VsdKvTk_-$%N4vv$X@7IUxrMr7R>&!T>^=icl+2Wp-9%ngk0NGu_^*w=on6ers^d<1KPO+`f|PMBCwK~P4%+pyVzua?$Vg7Bg}C-J9EaS7Gu%Bf153?W@Ne%{6%$;=|8_hXnuCh(ZyBnGqcGn@!PMWHl^=GW%q2nm=<&|Rp`)9~7L1T+(}$P1pcu!ruUcrZzg3AepjnB9X?@epnb{8sniaEo34BYd4HlE-&1a_p<%mitQ$Lv9UU98blU80o;34Q$eZ?iH^&JQ@aMc}o|1ip;!=tV)>Ig!a}lP0>v11mk0#4s>ZHz^01`fI4uvmYfx2c=No|0bN!D3l>EIt<!;{WpW73r~^G|3lfq<&1PvRJh<tzC*yRFLfggT%4YgroytpR(RaPgI@6iS8QhEM3?NF$6+q$q@1Ko!pA8I+)m+p4i+R^5ht@Sp@!k@S9g8W6AYivYFcXwSgr*lB?fT-LkpYq8GqU+>MYzLDHqV}PzVwHpp)NuPx<KqA=$KCq%avoY4<eiO_L0)Kzw$jg5~aYm%QKpagN01b={po6A#8|XHI?^xo>rK*%JcC94+V^A^_YSLd@1Yx&ViwSkB|nb*NfXvVDcH}5F@Z~#C!5;)U^=o=SfZi4<f|awunvZw7mFVCv|5Nv8|=Od!Cookmj*B6|=RuxA-Qm2@0kiPRo2HJ_CZ|j#k1%8Dvls{_Vmx3VNj+h*$v>XOJ4~lvmMED@9X-pS6xCgu_v3Ip=j!tD2Pfe#E;nh?wmDLy&dE6$?C+*-gO7Zt*k?mIex>(1D3&z&TAQY}9xN8C)RZ`Px%Jboair(cvqsxM*PKg8>o(XXf4^y-|rEJ`So`%+oUEt(pJ?DjUDqg3^_&K-g#S7Z-P{QaQknaBWi)2R;A6T(WlVI45Iyo8Km%D?5)U1&T>(9yD5hh=J5NnKja~CCT{m<gZAfB9swOQ}2H^37l*KUqD!&9E64Frg<Es!BH5Z2360_ek@Z#sgR8tLE6)l2Z+*sZ>l{2>w)T}EB2wH4tzeajRP2MO({cmTlX<*0SS_O*CP2pq>8I7<O_q!4jN4KC$sjD-kWF!=?UXS`XZ?XB5!G$1=mL;f_oXD!=3yx;A+Xl8YY};ibsw*r)k{|;tNyDt$To<zMiftD!03FL!!25*%5Q%IwRv{#&9)+k5+hffIGlHs8o^vv;t-tAHMKX=rW9A;8~NC8h|d2HB3zYD+(|%x#X^%HEz!qV}^C6@)Pb6)A{BZ*_e7&3bhH|WdWjqgOf`xY0vp!P^;Z;-@gWSi<xoSW8u!lja;ZHj3a7#{pO}WEGlX>AbVZtoGn5AKnEAo4bI+@ic<)yzeGu|pGGVDh%)WK+Z1atjS_<aolV6{S>b+)KB?u+_zt3}f_^Zbu3LaCBOA1h`Wj&_`y5@<TM!k43kX{pj~C#>X`?}Xjt2q61H%6k0!;eI;hK4d=*Pk2)dL@fx1JoKXy(7?RP?6I){R@Zzt>qS$9>%wGs8s<vvMwpdp3Z07%QNC4S0jVodxBap$hZ3PG+L%gw1^K3tY_vFEoyu&QT}jRtkc9$w<p85ui4XnlHm&gIz*|{Bs?{BRLO=ZS4XRi2gp}!s4bN^eV+Z0#ph#f~DsOxF<XTK=OWLMUprQ2ngd&O0DD@`u;&L@m3Jwn~CSXes)xd7*$5dfS?OWJxdei-WJ>+dATo>hySzV&3&f6(MdSi!aTDV0#;3RK_`eqbeRH=6&f<ewjCLJEV&3H5Qz$Ehpv!SR&c=;t%YH=Z8kOWt8dK#2ejQpcUtZ8%9#}%>dc+%A|oKzMF^LC;sIX3r|z-#60mxsVBI=+c^C+Z%Sc$^a!N&ls6ePboGYhJu4s0Tg*S^rFH5y)LBOS4p2NVMNP4V)Ib6gFXmlig>zJ7_)Tg+p0qjBhmx?=B-qxF15IrJuV>OXkj(X#VBR)3p%wA#aXKEqAFkQan6_OGawNzoj%-OI{mk^6L?lTL(w@*&j_5pZc6lzaUIXmWn@+kn^8NndjIk9|I%vLa))nzQ0!cxiO0%k(|-(V|D=8XRvr}dL(V$%XzTK^?w#{Q`UT@8@h@bw>1VAV@c)gVe8F!U4)pz`l%uAS`>!MZtr+`P<<x30553a&ZFDhu?^$!^eB*9l6X{u{dP$KS}OEO4XZrueysA=B1Bb;dEVC<`1IW;$Cqj~qGzUg>WKQNWWbX*`x1jSyrq#O5v88AN2wa2Ok4zZjc;a&Zm?2MXixpTrAG*P=xcHWY4#J<tI4(+>o@I$#z(ZuDmlVCp>$dZj}v?xqGFroBx}4wn`UUpp!lEy0SuQw|>?F)~6p_j{ZQ?mBq~r>)7<)4C*U4;h#Gq4!E`ezLdc6t-JXo5ZU}@Y@M@)_A>WydeobrzKrZkd0X&!R@DI$@-bhnJ$?%s4}_<sOi%duxZvUH#9NTUPw$zEqw+ioaBM~LF67|n5&E#RNPsmar`=bd8Y^rdw!Xrf(rh?2Tpybj2)Kaj*ai6ofWwlw<@=N{M>kHTyocrws<@uc;6A49qdkG?P9)i$efASh{}Tx*rNO%(NuN7HSU)4L2W(3(}w_yXurWak3Js>a%LpN&k_*p^Y<V8E&}KXat)dF244BQ6%u~r;keZ#2)M-P0!ql++NQ-2aerR7Ge;zRH>(vs+&dixDNwMQ2;?TH{T7FV*e*Y5V_Hmpz~As7^nzY!x0KTytzBn__s{;H?GF!*hn!`i>n|ICE(Pn{7l^Y(PSO$-rU}H~J_jc?90FF<-p>B=o)mlqOXnFTQLa)a-HiH^*WZp>fnm9v@E~`AIy;lp{6gRiF$5t?!nSyJ!AA&72xSSv*;Ni3!La>#qaww)Qy)FQSDjtQvL{JEe?!BV#Q*D%5*US!75KTD)S*I$!%7M&7UMq1i~vJ)oWDfgcd}HH=xU}jztUK4D(-W5J@b7#R0_^EFiJ-lkwjG#gAbPk#f=-1;Zda#W1VYH6==>oSTVE6BMoq^TG}=!fqzlixOU#ETwt5dK-MEk;PN?>hhYUD$lyA1gEijH??Rqh@3wo^m|nf+oXs!JpsPEMc-kjWm8ZAW|JC82BM}qD-L*caoI=nEstW2%ui43l+PIpYp=yCqig6Ssbuob?3sjBCKhc)7#07$}@hm209aYmo;<34%^GTT7ZoM1Q_z0Lk;@ITA1zs}rrb<i{*`iDE!lI0aEr#<=OoT-np*#acy|GvM-Xe>-)o-eXiKC^rWBBh>sF?E6iHJH+3jyL_xxN>NxJ)$lbOvWiH1-^+4g~w;&lDRKXSvq+bT`SGQJQP#6A5Zp;HuDQ2EDd{(0T&9^eY#by*m9bsMzyP%Jx!;Hto0*YM^t!-2&Ch4E+nwiOFc|XCw&53_cJCZ*j3P*i_qM@u2gPQvpvV2N!-g!@@K6QbR`ZJ7m9~K1XWHDo5U4+A@V9=Cl!<<UvmM!#N;eoHU}dEQ)<fCK(s2k~XZ?z$-2V{nUxjfC_h<hf}9}bOynFPhc6^_hL$T_L$I9bhG_+0pC_X<s|yPRE%Lk17~k2A&~PXt5Yn2E9c2g8t&Z(9szIF_ctDJe}ze!-Bp>mQKKf&Y<>2Gz88~b9&PgMXuLUME+sq32==h<PNAO?!di24y8S(pBoKcR+?s{6e^#%W(b)!b=g4lZrgL!jn2Dm+e0(Ox6SgUDMJa2Z?h?D7X#4N}%?!iSxt%i!XQVqAc~FwE-AueACHB!w`h}!_=zf~?;u6!Q`LO#25dFGb(;U86!iR<!-Ob#v1HNeio#%BI_aQgwid&1!L*_CXgrUVN;9gMWRk5nXQkqTV+VMKiu_iL!C?Ji1@Q#uZ8nd_+@sb@Fj%O4`^SJ5099!6<YTS`n-u*3pnPG_qmJs~<r{noR(EzDqkdMKbjqGP^s|?T2_oT;>ZMfJEN6qk{9n<BuC(inc4Qy)D`FN}TTnF*WmA9E#CNmActA^cSLgdjD@@euv{z}21_Sol5h@nkvTR_#HoCet-5X^>(w&oAFV+jG6nhlTmU-oKhDf3p)d+zsPMb<F&Dim*tU{0$b=J}d!&j{|htzU_sMd`nlz>oaHey{idOhU2WSL5{b4`HkLg=&&=8s^vsYUR0ZnJa?+@!Gq3x$gpvh%KVFfJt2}ya_vQ(=k58$Jl|8`puQPv(FcR1g;PxNk}}t9)CzxTq4fN88Uxgpa-P<&p3gfd@At_D|Q~(bD+k2NlbkW$4K5UR%irry!fMk;YD;mQ5xxP@4EeX8yVwDQRr+R7Z_+`e9Hi{+)%3+!dJ$Xx2Ryx#m<tic?XV^`6CTqXm%<rV<uH+fyF**JGTvNC*R1{ilUbhas8S$C-PLq>4^2XY-z*ezFTD9h1AdUHwu80Blh%yw#*Q8K`b93DTM(p_>HBVtcJhdSyy?Tls-hSNKlm$adFxxc`&)dfQ%fZ5#EbfksMc=n`q9rQ>ka0`Aq|fG^sac3HKY&^g~(q|G=WO<?AGjhJ7kIC5K&v5%Ax-1T4&G6P0k1goWuxnh`6KttWYtHgYf?8!hcsG6zSZ{kF4DM2*={ie(|U;s0$Q7>F;!q|A7e>_;lr!0egiYvG#unC+N?gEMg>nOTyh0sJnmQMo^YLq#XjKv@Gmy=0mIZSvV%S_`73z7*9d<d!!JmhXyTW^<|rJ5P`#<Iu?Gx|PiU5Rt(eJ&5-bqM?B1O*#wuTfTU_ntO!<q8*|@jE;TXP(3qGj8h4}meQflYitV;>U{7^nI~nf4#Wz`XA0fQK>TuAK0C^5<&E9j?Mj%;Z#}YbZZq7%&0uKk$E99OxX;qz)6)yGUwTz@dTlvIczVSLG4_8im)-qN^PPwCeM=xVcMTS;!p+fKUgCP=b|6I&S#7t#Fk;hsfAJ@I1-)pIJCFe(ld-I5P%m;(f2y>0)_<o%(EafP#^1$=H!>Bh#V=u&0xg}F&jg@&74|)=9tx?L?%t)1p%lF%5nfv)w09)YLOda9prcsi%-BME#Ga*JRk0Dt392Qwqn^?(3HvwMcVN44W$KI-Y9O7PWWEre&ND@0X4(#Z3&jRS%`c@P|LYehcEa^%KELV(va@437UEx+QYj|dV~!P6DQF=yt|4yBlC%Oj%}uGXx&kd6{ipuajmlfoq)#tl(R;&w14hzx(xK6V9>@@T0QlU;?}=#;A}#bwn1zDb4lirOT?wc1iZkO!mJ&;hz;AYPEmaZe#zI|E$=6iJZbTq&PGn;vqg_}ef&R5(>`Q)_1>=454+dmyZ@rj2RQIWOgP3Nw`}8+qYs_QA;wZ@4(QHiepim!iM&-RsqA7s@VZh~bhUhSJ3=*p~1_al&KsbtMax0ZzG59=&=bVK-TmYA^@CuXVakp?;ZcFeGZ{464lF(3B<zu`PJCB==qY4&xe;|6Y^?MWdd+F+%^ZB>noKb%3ub$T$hDYMQS{Tf#NssC?RL=Zc0swp%hiSzbpbtP5jPF#`a#~gSvZ@poZN8=*2Gta|p;;md$~K<tr#-`2rlN_9Z-3L;!83P8ex2QGpS66~;BiwMoI>9}<zwl9drBe9(p62-FdZ?v(@mh0d|<7<rN)oHBTalwlus|hHv7@?G38FlbW;h_yX!FPi~V1Q91`)NK+1+-tF&;ySzKJHdHswa;>ZExN#mPQk(zR}9wllhKcuAa&XjnhH<>3nzZUyE5iY#KECzS{a|D8xO!*fQwbSfSXAZhVo<zLs0D;mBgd8Eu1S;L1`dBFY+iL$!JZSl|p@@dkyG7{~f&LTJ7f=r%m6d?drdR&lcK^mnZV#bCfP{_7zjqQi<rGPCwgrZs19zCW5LK`pWDq*SpWab8lxKs%V{^;5#3ea4q3ny?6?oSK0h@|&hkB@SR)mJlMI&#I&PC||yL;^~eP97CTYOAoL%D8Jn+!m=a&cwL@&Oltt~HRq8>#lLXq7%l4_yUZ_0f&%x1p4z$n}6h0kS?h-AnXZCqW%G8hs)z3O3_ba|~TZ_Hpa=MgQmzRbKG2L62TKH?{keA)T544!OZWK5x-Hza~(d2rD<BN;&DnXz|wMWl^3Qx^}7s&;(^?cPCgv<%GWD43MM>!?@|%Kw}{)5(rck;edAM2PG9ToN=Lu2Hy`Thp>^mPspfo^XmHzY`cu$7dQiG;a2Q<+e==m?B_kDeR?q(ujReyQ1obagOU_5H2M|g-~xWn{#y(+LtGlfsD!lS-=^0SuSm)*8rOP5AoJ9^8{7y){xMD6kb$Xrz>8tLnT&a+Y?f|>sRMv*Zed`9LL)QcLPB_lW+-OK;qnKj#$$w4o0H3pFv$NAlZM;mSh(9dr7B+W1$G?!eSZ*LQPbd$J$mEnEiM9#ksf`_GnDo4HCExYn_#d`@NL+BG0{4TbIyruz>wo5y@`W?M_hBMQcSQ%+j@R?(N7wO@doI>N6kE&NtbcAbO@X!ZlFE-HB?p_rVv5nf2UXD8r9)hl(H$7hwJG)BUGE9$PI<DGYmntrhRMwm+#c_c45-Rbf6-mJL7bw%hD9Lze7PwN6uos#5>t?`xc##c~a+eIFp1Nf5fS+HD8IO0U_2Ssn#d-d9KeqbTSVQ)<aWHs?HQZgpK9dyUeaMyHh-gZhpwGpF$X<wRNkzkOedP6Ac)gjhEbzUL){u@B;swG*}M&bY!(XksAQL>0;v?KDdeW%CU|=+1w~Z>4D#{NL0kYj*UxEV%y6pT9J}`=#LO@f4N;JF_^MIV0(1K8v<cs)?g@1J$zQy6~KAng33&?)R0IL!@#32HVe87d=qfsTj1AR8Pt+ppKGW@>VOKV)`xW`ZmS$uz!=xfFo|sX5E?S4oqZ0F^<t_{&y=(ytNBr3zz{)TD1UzVI^zAYqW%x`AN|_B_}_t{0Rx<A_W69P-_5%Bom`Q;XGb`fd%+bZ^`nz(Y6%x~gnO|j*|cctjyuGs_!IopV829NBz%UR0d7`YVTw-E$rSm~_yQBGAEc%mmU11^vx;%d45u-eKsq*M>l!gIQUQK<BYuTWqPXzd>eAC2C>q1HP8<ztmlAzR|51_Y+KXpq^w9v2s4T-}7imb_w8bJ_%;Rfypza@dS>qcDGF+k7M7Y1QaR?6hzjBxJ;HCat9BO*IS`wD<_j!zWnEg>WY&eh$FOAYV{aKPeJ$c2_kAFlu9u?xTFw>17>zJDdtTjXsWhtWfaL5L)v6w3x-(^YO%#}$OCwV!jl#o#*eQTtN)qJ|8!Y`QWh#3v;k`I+a1320Ble`T3FER>W+8DUWC2xmP{D42?PD-9MI$SF9<RCcuXxU{2A>N9oIK)C>j)Qt)p&~ap?hD04{uEet?r_3U?P@im9Ht@J3mKd(y_Rykg+RULRDoB{wntPJkBo%G6hvMdB3E8kLbiE*5+#K=>}3S1Owrzdk1^o6f6r6c44|6RUQ(G+@TtreJl&=;^Ip%50E21_wH|H-c@9=rZN<WfmZVFY*X?>;^BSbDhba4x@F>vGYN`p9VY4Dv=nYx`6((~rlT=?a$1Dh#%n|(XRaIk^=>dK09QZ#EL~BWG+@O3W?YXbB!t-*+nKCci4!NFHWo$WSmKBR}m?j)7Ebqy_zf1~%+ByQ4LTGnNw9eyJtVp8PL79~qxHX8929Yv}0uDRLv^rj<<*bHtB_Ud>Hux?`z7{k#Ji|{R*)^8|WX(2zgaKSACM5r%{A^i@IL8N{unUV^@th|8QUgG>0O%kWY~(0S!e~2B86xB*i)jZBwv0)RjP|!M(yAz0@7`1shCwM+HR?_MxF1qT7eZT*;LOOuryR?f9*YncM}mAZaH>~%cp{@l2`6(UgVJrlqry2jtLd@{h`_#*x#WS;3cpeY%ME>lJL$$!+Ez=1Z@;WTa+9&-B;#D4k8asDOicAdvDV0jtGs&}s#GDdg>GzF*xKKsWpw9E%4-QqK_zH`*~Xq4CzP){DFg22t!qx9{yX5IR0SLvZdnUGLr|jsq$+vzT?mwAJm9f2I+>*AX!2PrL{f9V?k9%t1c8J^RAW;{@l^-tAV9-}!^U^I;q^jyC&&TZ>imTbr~DO_qivTdTxsiuIn}g%=xI~{d@3V9eMsF%yOhSxTeTXS_%eQceb!QhMR~|zI<DTL=)u${{S7GaGeBNBd>P2P3iQVJ-GQiE`y<T~dVp<-70*?;u_y?bkvjoN?NoZJP_nn<HMEgq%eF%T7kX&F*wsROzr(X{k`WDqMXA&9p1-gT`I@1c%VYonlipGsrkhEaFapacO$D}Lv`_M{z-WVH3nrrnr^6T%;ISeE@Jm~Lit?$6>or<)tcH-xM!9Q*JFd{LY$HD$b@*m|`C7JsBZF9rQa#_xWPKA=c!|O#XQgy&#Y9brfC+c=nj;=og@ie42GdN9_x|7XE?{&9eW(U%ffs3$Sh9-3fauODS^+-s7F`=_Nc^!9h$;}Mc77yvqvWb%ehMQxke&{hA%&7ZM_SwyiD#yMy~?CV*?nxn!>+nCh5IRQmDq)}C61F9h?n<fw-=PCVtXX|n4?6M+C?{BWQHk+(l=9y%@cvdo?bht1vlJ@WK_WSm?aMItPgh4L<}4|E*Mmu47YIO^###)zc6)S>ttAEx`hB8Kt~M5+ZYMc;aUbEQDr3lAW^K+e|wOK+&f4_S+7l;^nto1W<mFrgdKrEWMgD(LkXO;yNGy*@rU@a>p%?*x`QKYVXK}ySb!&dHrm}xo5N7(1p@?mFe=pTO*km&<=t?xwEUk$dV9_T;jo0Zt6oM;=ntE&f|GILS@O&0NOH)1?2{Y?y97N%iXsb|#UWDLAl^9IQGZ+`ACBJY!(lBEm8V2;P%5K}P+(bn=Ckl2S@bY*PB7>IHvm_?fl?Ft^QKdeYVTmhQ^RYC*v;?>7n>VGoH`lNFuo{na(A4|S~sG09vCPdi<jh-#AR=Z8@^n@xW(^<5@A7v1V|v#%q~SJ<J73*W9x?_QeGt=P(BV~nvXY_dV>I=?to--V$E^U9EOF1dT1Pbtl<SCtL~+%`3{R~G{n(E$iIM}9|8+`%XY7A-_b2gR1sZ*p)&0;6{%)HQ<C;&7<Z+f`o<$#3krd6(BIwA*1-~|TtuB~Es93W?H%`9=MNY{Ng9vxSTI`OYPtzXJy)#8gHaWkI&&=5)nf^+g~_OSts2{CRb1pLCAqZkY@*y|-&W05a>gF80~Od|85PcQh0k_R(vf(skd=0k24i+?PV|oV7B0JMhSZ-@D(`9swgkMW+#^{=zjn{vax3{~U!z_JEbNux?+1{>E(7i!hs|W>)|03YD^sx9gXMdXP^HzzBzE{!=i9(*cB^u4>~47itu(T*vxw3dhrZZ}nSAUSf^Ofrrlg9^dkqhPlS0E&(yr^QXKzaw77tH_w`JlEV_Yy;1!}}tkvt1>p4s}ZkEN@*HQe7VxXJ*C)mp>v{1cQE0+<`@<gQFhK7qBU<kD(!ug1KQ+!|~lx9V!(`)uTDWJU7$FYXrOE26vGmE>3rR=M$2!D_xe>qb*wO8glkl3sDEk;1&?vn8~t`YVVwf-UP>G~gZ{nN*=m7a<G#LLt7mTVjpDDXKy3Dyl%s11mYevrv<YEn1}jMq)=7=yKwajnrtx#wMWaX)}ITDL`=ow>P&&AHWY~bKoG3_*EuWXMg5d*AOlb28%OywpqTC-MY#^KGXVp(-s7j!ayS&HkFpHK7Ktcp~Jb0X0w?Vf%3j1U?ogjS<WCm%Vt(KTKI4yhR@4{l_6~PeT^$!0sFdy?H?(BRDXB|zxZd3D|fZfxp)|?<DM}<e5&5rz^ME*cND7U(RLQrq;>Ir7ZYj|c@pdxZ~Bx<3tXMcy{)U{De61gm&Ssz9f(E(b=0`t{OhQ$mZZgBl^cRb=Ii?IK|1}fn~9VFmN`RcuOc`#4V~xhxu0b}Ob^H&YacKBW~XgH7EkYYx3e8lUPNkZkzg}=`rl+MmtwR`(AO6Gb%|l)g%J=A+o8-p*v_K9D>atruo^p^-M~L%j;EITX+X1!o<SLvTHsi(>5XZ6Z_7^-2vf~|k!(1l<Gx1m{GfJopM;{un7%hm{xwVejGQVZ66&dG<#X(rBpq_2FJ(1XQ;x!fuO$8}Nz^ZWBEvR5sgH;`G|vOeo^Rlo+4D;6sfLPg9;BwQk^PE>Ldls6#>?=F^%ny&#AdbF=070E5;yz0GdG3X*%JA<d$VOxCCoCc6ClM1&HRtto*|#khgjN?`sFT;S?+|PsCrI-Hu2dy$cw5>8?&7RzD9MDR%`29Gn~*$(=3@e(ygFY^VOS4VkYcN>2wdl4+DIlKQKMyXJ^m3BwCfIy>IUPrsn#Mlng&~14t!S-B3pxOy|Zd^`#oKdDm6^v_K4pa655R5Kc^pnkgGY%<rq)pW#jD)r_q0o0BpbTWHye<E=CPy04+Dws37}=rXnNoY25h9LPQpej~W+ZQ2<(_gxt%*8HwT<FX&_JIs1Upq_15@bEZwAl!F)$E)+Z5Yz0&y%2AtI?d(XKpya<m*-ni@0rBmDW8{{ZGT@DeRtqij1mEoq~R7d5BbTn#ENCWUIYiQ=WOV%5(o#Ek18DQznM6(?f_rT&)9&egK}E(#X|QX9I8lewHj8{LBTv8hxzY&>rsH1E{PB@E)08LYqQBqGqFhi>r!jM4rXioa$L{uvQP6(4$}ZyN@%AY!FL-%vZ5B$cf1BE;Zlk9_tkga+=L4PjL^1Jyvh`V2T%w+_uVl05PbuQVy!d$rV<TsB6Jw<j*VaCJeTwitH!=TRMw$@5U6q*2|?q(@#=l6#Y+|O<h@j&e`9|u8)!?|cmwV$2bE0{$#r-F+CSx*Lsx@L$sAj!5yQ}7(T{ybVc4_~>^oM-yuqRwTwykxv}<ndMm=RATcsPz4_7;Y#({U_MO(~*)zBpa)`fmk=B^CsUy?=ju84rVWi?w)l8VD4Lxn4f;wX@LX1bDJ;J0f@+XoRF{LTyxc$LnL$lh&v_mLn)2NBopo8U{$W)cG{T|$|;P}!FOZwXJ8L(NOj*K?=qgrUpZsR^wsJ7}r<=w{zwo7`e`X0aU+MX|+~=7z*n0eD8Y=Tk;QiIqEB*gPAR2wxHVQ3x;6Q?a45IP44zY*NnROG#8K`!v9+(1o7k4^4qFw^|W~HT1HGCvih7!lkv3V61X$)Cx>17!P1Aj(snt@1JaD2(eR?<?dEuXj??O4GEj0_{!(G@~&v6R7Xo(?o@(q+vrfLjPN>9Kr<Yi%M^&P)ernm$NO3H;ie;+udj9)0|hx6Xom?V3$h{_+(4kr>kQV$hnirw@0l%_w6~UV%0+%QGX(`L+!5T)rN9TZ#L>Q9D7VB{F=>=?`W52dn}lvLx!YlnPd?-7ycDYf1%1vd<Tg^*n4da}8;@NCs8<~1v+FN9e*WsT!stX(jTI^o21_6i^#~&axkzQ(wP&7`niJgXBZxjK6Ha#(6iLzb&>(3j6278gt#DzG;ev=wd4HhYIP6d<k~Gxd7ed-M!QKW2R>rYuuquW2u*RCUq*wkV3kt5jK)7M`;c&P;k)o<Pi51W$(y3Pn?(2Cb)cgv^E_IZ#f{7%8EHh%RiqUXto_Yvd%tDY|1+mg<1&I)^K}hVr(S9v44?>=I!)l6v{JLmURR<3I#h@Y=Fs>!Xi_yb}Z2!1crg*9^h66sU4W5r(Oh8CayOmI(sYH5KC{u19RC_CY_!E6rM$>rH7Jc~dEI(SGj}FZu-?+>V=5yf@1X&*-_UzY*L})YGdUX&yvpkO*8*k$f)+Z!slsmLHa5I=<$)=%dA=Us#V$@2CZ6HHZ>xPIS(ffq+7(}a`?JqKkYuYNR6vxNeeJSFCL!PNsrO80g^ubG!c^;V@HjgPmPlgr{uCQfaQ-AVN8>sIB#`n4aE4ZXf-Hn+j0=^2-Sx6)y&IT7VtD!pX4#0R(45_D}o7%D-+*y{B@L-6bG;wXYrQV0GH{Ru#ky?0hQ9dvRtwC}Q)tTnb>{laxQ7#$sPBnaM^Rg4B+rr4v>9olg!qKVC<(lEZLi~O<g^Pk!)14F0bXgLv@O~uLFt7Ec4QH^4Lpk}`pQs*4z<3SK<8MBI*R2Jvo^Z2$2DTydIz;uH^1#xB?Xu`6atLw^r#FqHpsCE>boG+`e)+g$w$5ptMjiQVjifR&sD02bN^<bQ`+o}{tf9*lOb{8X7N?(FapaXHSjh^<5(nS~Fo8nH{}N7``vgBSn|rmMw#SQVc~%shTz`?!@%5F%0wOOgv>ANs8Vj{kCE<WP_p`Khs<e}J9YDI*q%9VCVdz5Sy~BFBl#H{6VnqX=9IghQJ3w>~F#8}BW`0h}R1;LZZw&xWXtamVc!u1LZhi(j?M5b|a~7M$g0)SuURL0bv(`78hzN*fdWTnhgnCR6P8>aSXa&K5?1~cjL2&Yi4}u)E#Ni%?JB7-jqa<#?n;#F1iosEO13#to%;;E-;sqN%i+TvtP00gRT^=<iahOlZIJD>k?^N=9f2%ulU{ujdMW<LdF5!=MEg;T8QbYmVK(yI1F(CK|UT&?kab9jZug_<_AQ;s)^NOUm%!Ko%7rrwSk4E9=-5vW@RfDd0uQ5k8L-+H#*b%*3B@D3Cb*N|^?FRX7-CP^#d++U@W%;_ASY?XdxuCfWsTG>QA>A?sUJ_3-d;}`m|NQkt&r%O@-TwKnwN%8wgY%t_JbC7JuiTvoQ$FqR^ff+ug|rO#=2WrEE=T{cto@eo7+BQL8x&`J&|@%4_cV3cFg=nz!F+>cOKVNDCz4O^Kx2_Udn8X#7kmjUi$epQPGz%q2oIrB$JysJpH@d9Rx1@@dbIfwHQv{VEHXtZ(jgPzfr(zo^ex!A$cuoZy&IWLauZsw$6;|tZkYh-J%m1xDFy&nsxixlE3o7bIsi#Z$x2m{I&L?$QlTLcW@a-1I`lP=hh5NdPj6_1m5MT{1xZ&sMb~(i$jgRwyMuEC^q+JNIxepA8>t6O&IoTkIgo;MAT*K(N=U>jXhMxZUXTmKfsYSX8FnaXNkRIa_}C1^-rr?q224UUvH}|dTjCL(!;;r-+vZ^RuqqeFlSU6=;)ez77J2^-fbjuZZ3Efr8#k{Mr0Bh~0qGs>90&(A#0jpO32}O}PF!)#KQIB25{R0hYGfvWQ>`uHgk4;P!KM;!I?g|_9@D@>s}#ct451PmEVcpQ)W@3gq_+u9tK3LqsJv@$*uSwEAH1pQ%CK6`Xg^{{;;zRnon@Oln-#-KMROO#qhuA{*&vi1Yjz3eD4QyMLE(4(+<VT-DSiuDoduydt|<Z+!@FTgDcjE88tXk8eVy#=NvyvBsbgM>(`NP-puz2i;TfnKpUg;??VyH}qiv}k*5G-bfm~RJl-S3F6aWQ*jZ`uA^{z)h^*gyKR9J{r;X&i}=xlrDqUiT;xcn}6>|oYc;24oeh*Kbhp_V2%I-r=x33UcHpdT%+DgXqg-1M-iL&7qH9T1?sZ)GvDwz-&Sj9|df*wyVZv-aXN9Z&mh#u3FZaetfizYupytct-zJwvQNHQwvWq~CjO9>9J?bObm&%Q6s`Fx{C8l*(M{9EVkg7*#~11<vN>0`l@DNJVG^C{=KG#v3LOJG<VFTGTtJ$4#79B-=L|S3xajVksKf@(#m~-6D#+KT|nqRX&Gkv87wZh<vGONoWadVXRTgKz@8RFnKcNy1TlKk0|;u2i3L_8+hn6Xh7MNIVB^#6_y<AiborN8T71fWr=Zu9@5QYGWG7;u8n!p1RryZnqW%Tv!#?E;FfA_oP{j&S#$nx%vS9u*#uL?9Ku&nVYObR+ltQiq<X}AF|3lI=kuy9QKM*_qt-T*6=+0Z$Cfn|Urutj2(z)bSf@COsE6A97<{KDjBjjEl0#s<ZGt5_+Q|yaqu3hj&@+yTWFPCaCro?LW(}g6J+6ASGl=W8pe~ml&*->)<xBYn@T^Ru%NkT$vd#zXPkPdYK+<Z$emn+fJy{S*`HNBGF3YBgaxhlHqrbY9T<g{yC~3{iFwRV){xc7i_^AP+1Y9#W8D35G$%rXMpegDIR)~lU^n$=00^uAjYVgy>?r2SlwKXsdffe2kohOu_jJLaPX4gUXLIBEzMaBTpCtYMDg$$=WKI1nEJ&&_iE-Yi)oI~f?qDCFe;s|?6`p;#5fX3qEQ;A0L$Pd1Q@(hDpZ3BXI&S#z>2)9iIBwO_S5GtN-QgXE|a&%Km(2^3LF$?2|@hDheB$HeGQr|l>6*~_#WmaVSe&lq>JA!YL(T|B@kLDB3Fc}<)kOEge01J5yVm*cDn0POEWV5K1o;zyRRHHyu9@TG!akhRUq5lyKEuWNqo*^=i^&W@VbZ2;s4g?<dPnpJRBB5}Mm|de<m<v4nu0E!a{S~-CVsC;Bf^UR^f<0{0cR#=<N9ymvuLdf~)%P8u#>t9K1o#K-`~R#(bP>E$s2h5;g5@Rv>}{2@!O1)l!zRNchvk$bPM89Kd$$}(-Sjh!&5w0Ao00>}1cdz35DH54LxF*-+b@nb++NEk9$(Z+TumLVAZ{!>%zg!zPS&VUOS>hM7;iVM`A+*!l^jP2^Ed<gkByZxsR)3O9JD_pyA$XgkyJz24}kw6-Ks0IrT2S~MoQzsjoT4t5>id>Tb69Qrr{m6g!e_lh15@6Y)cg`l2)Wtc5S&ISt<@<;=(;kBRY)*PI50p{0Ev3@Hsyre2k^2LyJ%v`)3m%o%P@a2e5=Ht6XFG2ivt2yea|<WM1-~I=gdQJi%G^cGKD&yncv~;6W7wx>P4f2;e5|<M|Uw_Sy6~bE}8<vdE=Pv_FNhe2fFoifs1qTlFT^O_^X@@`45!2t<QrsVQ6Ny^Cb-iZJ=h!=Mg-(w0t?LpVha|HhS-B$ciI$y0mq>GTt0vs%NC7drc~tpC8Yn1QypYm63KjQG4cw>n3CtB6sy)4yO>OY}zk)SiqV<vx<B-Rc)5dL@+HsItf;QmU{_PobJ`>N>Yx3e;z843wJ6Kg~vd_fry%PzjKcpttU6=o4Y3J5-IHF-CAjKjOQ%deE4;?dJ#?3bvED+V^=dG%e`H-QzJ5<&=D(U(udmRJ>z{oFrm%aQ<DL``Pvg>a!qE0pZgY{dsOR85}hd9<M$~<nBOHt2Y@wJZy2NVquG_+M<Feqa>YVQ{t8;`e*=F+zWOfuSg!h=e3#hR?_^#zh3)(dpCWQYX(K)YlKRKcON~DI}H+?b97vHuY3ofrIG4&S;iiml+dR8r5N)vqzo#IU`+#%^0(pmJC%_Fpj>*c^MESCEPO70)`83ql7A#|6ZGd)Ky7ytU{6h>y!vW0*JE6ydy3NOEa_DixU2(L<EAfRe<ik#XW?j2`Yss&?=vpo1#AF{hULcO=ox@-IV%{wztzYf-rN+6Rf9U8k@Lr~@%3rHdqAX;8J-Jbh@mpPUVVj?)-Rg|61^<I{>iHsw+l=t?$F|)Llg(B+sBe1=YdbfrIKk#ipEUaw>?mI9a|K69SUoUyq@FoH9ke$EJ>VVu9pdSlb9U9S{8uaw5(LG7X&FUZRW%+7okAn$r}5r<0>?YIV)@luKjx}&%E4~QgQ%mk(FM|K?b4==`<QjtaT&}rl1<qsbIL(tD`8^#>iXk_)e(X#_~LiS9bkBu24mtp6L6TFyTOVp@FNEQ4}HtB^a|pK@&S-MWr?0X2i10$T8;A8+ImyFM!Uu8Z(hGr){FVtE+rSa2CylNIMj|x?CFJEU+3+>^G;4z6{lqYZ3;=6Pfy~4MnuB%RtY2+SNv`bcxzTs%4frvt@;i8^nW0x$=t-4*+)3cAXcq1yzs|>|RH3?3#ks&Ura%r1^h(<bLZ=Gk32obyv0p)BR<~y%>nuUZnuN8ncn46$t7=V!cl)@hr{JTJ?Oi&)CL&rHzwB{*cO#=pQizf5o!rj~l%$^RkOJa>ihm6lVgy&FqCGJUjeA5EI!E`L+ey9m@NnM*l}Z(@9)=_M0JI(-xg7U!|vJMPU+G;N0Uoi;81W(5R0Tf1^y@lf?|^ygeD&D)<CBzBY=a%{y|`fJpS4rWRJ6bXPwFD2mZ)BW~Jj!(HLTa=NHxOB*9NqNS{oeZem=8_RQMFk;Y#pNs2if3++Q^B57dZnv)8T=s7_8EI&JtTk1zyDmp$sbannNEz~kBWn;Ln_muz^`8XW{SXVn65DauD`@3H3?SdfQY)tsgDw)nOtalypQi*YiUs&AA-+>Vf`tFYJH*GZu1sR<qY!Cig?yQfmxG8C@lxQH(;vaBM$Dz#*+n<P+tDC409GtwdEnz*(}}>y1|J$N1IP{qX%s#>7lscVZvof)#}4P=qoWG(q2uSy{Gp;Q)EdqZB;}WNhRU&poQtG;(|UwGBFdgH?VikIB4GlTaw+chPenO-MO|dSa)p5FOcs<*1aD{Xm<f}o_1luL_u`XQJz!E1zAq`Rq^SD}A<zZzX3A+%gxN&}(KQ^;aPm<EevcZd=Lj=Y|B~G#b3)y9WTyHvxCHKG`Tpa^1Etpy%&%j#6p;AAouz2Wxafi6m&Bg$SvaWFfG+H`w~Mux&R}&DMENROA!70~pN>lP$slIs=7u0%&j72IiV(!xW*HJmB0vdM2sC~uQ0~fRVoIql@V;4NYI0421u;_p-pa*b>gJ{i3ktzmwL4m|&PX`Zo_5#})_tp`v#vvM`d&phV;()wpN#FiXS%ieC3T#Z%1TW&sFn1X#j5ycgD34C@sf0aGCD8H3i8*M4UOkj6V9T6#4iL0GZ^TL$MD#4dIb@RE1Aa3xegLHSVrX9Yu6Pr+f3?NzE`*yH8_E6a`erN9RWS>^u#j2WjEVhv9J`_G5TgGTyUpniUUgOhGTtjCu2gjH&iSYXuZP8z;Yj|nC!@pkiFD$IlIKK4Bh#K!J9c>e-e(Mv$MQJah678YB`i?8fG?+5uKL31tPTM$f=mLYx@MiW@Oze$J{bo+VJ2&ORYLNba;i3I>E!IaHS*3Gp*)xDrOYfwFCc58S#C`J^^;0YZ7ltKh=32Tcdx~C6Q-0V6-$ACzMIHuetVPV(Qcbe5`%)C~~Yy331wu%vtB^PK9>4k@>KRMBpIX&AXv9$%S)*&`C=n7Uy2e84K+tz4Rg8?&<S!tyTB&{bl?wGN?RPOloQ3F~2wWjIgg?-Vs1?BFY(Q01z_gic1R00r8G+c32KDK5t|$R;A!bS_BY$07Z$S!N5e>(hxgwaMb0X4e-oAs{1ErrTvMUKk1iV%+}H#&gt(n56)MMacbhV+8MQ^2Qz~4{;KR5ACRsU690bH4Q^)TH9p%v){gCKp0RNuGHr)AU&tupBrQ<h0l=*NQ9Vxw7<*n{xsbSEtq$L`WFq7?GbUS=cV<yq^l^c*1znZlQ>~$C0j1b8DgGYeE5_x?`y~|wlG`PwenuWCrdI~DA_M>`@=Idy0A-Xk-t~?o$qXXANor{DQs>huS*|FP^`Kcw85)OvPzqbaA5sVu?=2<Q=4dfd4xL!OK5FFeZs;+PV&xsG;xz;Ubh-!~2nuUlU@vdFgwdoFkb&ILo<Ar(nZ*{WVMHAd4_!GVHvvnFC7Vd))Tx~2z8Z+I|C`ppT%nm7aAYTHkx!Am2@B$b%BX{g&bl$T7G9HSJLU&w6^geHTIpV_Yo$QYm`R0ox~6McmllXQt25mZ6^C4hy|%VrHm(eWPZn|dTh$&kQOrCusEwsFzV;BTBPn*JOEJHiLp1U`)&V{_KTx)g*`sJr3}O`(gdUFYVsQAq3QzWe{&>r2$n9?~SrE<ht&kdDmSz;4o&=jBshsB{hg`lDqp62`gfd%Rmo7Zl=qP10c-O<?m)iNQi&1bJ&a-LMIkEwp$z8&@`em9*IzH-w(1?`e?mGfjg;8T8B;TuvfES?kyYlXM<$hC)z32zJID9TkB<n~f_DsJ2w*d+)4G#A>eo*#G>9!%VL_}7hXU)qMRw63eKl7=CWR#^N#BlA`<$o!8xIsN}1e7cEWr3C%F#|J4xV3I*WdX8wCDFenxYI=kn&uqnxTU1J<SV8c9aX=~)_+5|@CL>;#PEqmKa_0=dR~t#)$=EpO0OrNW;}aq)CUOQ62Fix>5hT8B}$6k@CvF(4`+pArQH=I1fy{t=>SU+=VQpn=A>}*-~JXLGo&QIq$8(IGQ%ZmWCJyOYSwBkjgdr+j2v8Wp=8^*K`3V|E?~qevhQ`EsR@?&V<<UL3LNa#oIp}lEBmPsF>Rkq&dGVaKpz;Auj<IKNPIw2m8KS*fLxNSSXsCA<p(2@vo`@YYTS(0WNV_BNa#X_^@qQwF@^=*b+d#O#JJ9A^m&>TpI-cw(8d7voncW_31$Z&?lEDrl_bw7dCG|{*>k_!rPYl$*la&awf8k7o-b;#NEcgdPP|}&07Yh*^0!4n)1gI(k`B2=pv~Q><wKkTfz_#6XrY{XetRe#V@kK=a~C-k4qOKKo6`66YO%WR3u#*cRV^qMavlOq3!HYiP>}&<%n&%yW%6y2OWgnb%jbIX08H+$LJB)9W1IFw#$%~c%-n`idgC%6<3v4kZu9pP#AcocOO4lqw!(+=Di0y~V-1%)k<yf>9fcEH`^5`uCJNn+a2!w$*!KaUg?#4$Xjl?^aa5E#St7>?R%bdXfE{BO+N+`x;$e#(>#V3C-5*V>E=zz<(49}Ez9((Ee`Th$coyIx+F7A$xJi1~JnRJ!Pb|yWfiA;ZSqHG{CA>khVV6aE<s_01SbUv24xdNWIs~JCNC{0vp`z;8Wk^N-OL7<)7XKm{^^JdK`j-=^t<<%9%TSPzZ2r-$R%cs?dn6%p=3BP0smvlruJkIGc#1m5(WB`oFKIxsP1y%Q@OVG!PE#Y@`>DA5_>yys^SGj{@(O|e!)V+f?FNJ+;4Y&vDpeG{mLZiEl(r#Gak4>P22R;*5Gjv`#iVe&>%d==%GSuN5<;c~ZD10RlMC3mn(=%fzb-JP=?sF3BQ^d8m`PlyJXZz9;MbWZO39x%=k@?V2)hbd57}!=)MR}%K{imD1Y?3QBYx+1q)L>}NLTqwX#87hyKgXNu_n3&%u?Tqm$=iu+sd0}`QuHZ)83LWry?am>(r-79jsYP(fV2eu*hUueWcnd>as=)RFD7n45lj96PimWX#Y}xei~(e;cZRBx%w~5C6ihOEu2aKoGSZDw1Kg&{#PRD10+~GxuNS8iI@tgpKj^})Y~>Ddl7KWC(B<2mYBNXiKB@kEiXZ`jGCCc8*Q!wzZKFjUY*?{ltv;76~)_tsj5F&Gyy*L@DL+d8buz<vf-BrH`4COH`Lr*h5U9%?64*!ns<@uEWAohjYEuN<40Vem}LTD(|X~b;o{8CtJ9*GV<uD}#`JdyuzMU;sR10p_s-s_CMO-dD1edFP?oIo-NG>|VL?YqhYm{D3f8gX1Js(n6TpewyDWBQGhJ&2DiUB=(uvrY0Y{mud7-`8Eo|riY$RSYnp|B&ofGt*Qc-4u%RdK2q=7=&0JcIQfu`AqZ6wm@by=Vb7n+D-7g&-9Ca-Al6K%S2EaEG|_o+W!cej{a(k54KQL4N|DQ#sC@0{zO;=!i1#oi-{NUCXB0SV*yGK7--Fk5<Tc9uxzR<%&uxtrvb`hEfeanay$yRf&vV#wBTiwC>yVzhWsXe@i|pwvzgwSsx(-i(y!s{_U?-*d){R<kWMCDFJRE5_(lbg|V^5QnltjQHVER~+aUayvs?5!%Y!i~=}J@#>=XJd7$;o;aKHY6z|MK^g`$NWht9nrWPWq6|t$IA8>?L<`;6v?YUhuJ<^&O```9u*g@p$2P%FlORIT0UAkKhJ1koMvatlA+5D^FsQ}JLOaK;Rob^uH3W&0usi0&A8CI<RN2Bcp%L>qc28ch_{?CevP>TGB*ZA-VvS}2r7PMAedfT*Qz=+8>e*)>2IXXVqc_&Yl5GalK46$Ab|M899cUo)Sa0n*E02NkP?g~mh4HKS^!`2wU%2;khNh5seZs(`AE}ISkv~f#C|<qdkH~+mmsHJqD*eY`bv&&<70Gn|FE#p6L>J4W2@+I}6k<rI^O6J^nKr3Ts%2qR#aI&tUlDbjk0-o<OiB)M<fkG_OPg?TGR4M9%Fqy8`mW(Y0=UhTj!vs(nx%sQa(Z35@fd%_60c^Esp`>z#=gww=OeVzhOd|~`mFly%CZO<g^Fx!dIdKFw%e`1sG<)G<&YR3Sy+p^0=ZLE7;<=UtUWjjdY}$fViRt=O@XwDQj&J1umwYIQ@6wdL4MQd0|S2PL51NA9kMYJQ|ew?F8eBO;0{j%cka!8?Zj`~WKTigwXk5kl&lkGN&>hPJ1+6Uf7tBNN*E-;<Q$esCzRumrJX(UTz-5)IPfK8vO>zW7G~fk{sO&<OI7%vJ9r1rbZDn4FF^%;Z2Oko*p*}EA*b3M`-yWEi%3`rdDPNz+y;hWgEi-UzL1d=o4BmoI@>Fjdf}XU!Uqals*oJ_GcFVg@I>g`geV*GELr%Bu5CeZ7+M9Esc)X|WBdi7*!$vObe^CSrmz$pGf?<7d^nb^SmLz~T=)}~&@o)eRi_DBk5bX-8+(OKGy&lK@F2`4=91h9FGFcH@nPpL6qb2{EaeLGOev63;-U$8zc~J}TL{^U`QpwnaQzYR6{)YM{+K^Vh`Val51*3`mEv!_o07x3=&0BKQ^O0&e=wY2Na+!6wZyERgPB$s>okL5xTdJTjL!K5ctRvzMPh@ABV}#nM4QksJheMGVYeXmL$KYp@p80q>ft*vEl6aAXfi0^c#9AAhwsyW@dPq;1|cT^4oIkjWiXNuw%-0As2O&k($d#-iGwzsOgh=8wL)<iSj};hO{v-W$79;A+&ioF%ix-AGzL|3I~b0sNtcPX>P=7VRQ2VxSJCJFavdH^i^kI~Bz_wk;0!*CkSZo2ugLW{Yli^h#(LGkVtTA1bi%q1&Vd5ljUbK&v`y_mkb~e#?PoC9i8poJT53zwk(`)6>S}fHazSV`*?&~n?#%&Q*`N%H_dtw}P+!wwPHSAG+teI1zLon0t4GsIX8hXb<)VHkYYC3__(z((L=;CYg<?RxxWAsh>ZKns9$_mH4x$73+DpE1Cj#|fM=D-RAxDp6H{J$=Qgaq+H3%c%^(JM}O9sls55*7r<1n@q*NDw_aA8(c-ti)=EGN1hao!pX)Cx5ABwdMWaG0rmk4sgACDA}6IgS>CL6$aei$7Q2ZMgbmYj>ZSgG<UA|Lr@g`X{O;9z;Qs$^}ZuoJr1LdX@qX6IM7p*b&(7HKV%W)?wtVlL^oguHp!QkAG6W-}@-L-j6`U>HQ+j<Ra~kks4q3#KV#@#Z@wF55o}2C;BNa?ClfO4A$X?`on_uIh;Z>YHm~<h7K~%gc9R06ZfOA4}R)+l@IK!=%d2I$u;DMFra>xSB5>CJ6P1_Fm(;}9bgk)AtT-h;fz8u?HH;0eb3^Pr{n2osM~{wEUhM_WYHyK)qfX`l^bKahZLIA^)P-!*}mXOY>yys^tNk9z0}l*)b*)iahFa?qiYQcL`k;%?~%|`=0t6t1Z{WF{#PIQ@rLr|>zNgE{WW0>DZrxq$KIcK1Hx;r+eC~Xx5-8Ma1;0urDS%dJT{hs;>RrgsR}jEe?2+us)P+2VF`>izL2sfI3SS}GXxyt5273W8wew>AIK;?XB)Q?9G(s`?WB_570!_Pno5<R;MlV~tO2^T;!=JRQVbQI1??y!On-8Tac6|u#MrK|y_cYpglQe?%K(zpdI-6GumOVM{4I6q0MJ*P(W!itg_uTfSC{ZmoE!cR%Ih7}GJt+I;Sd=dcHS(y)^H9^;ss%sc&@*7t9UdtHW9eNfkE~-@iD6=4H;iXr#6j2Pp63e%!bCKc#s&+sL*Ybp%aAIfcv&M{l`xRYZq=}wcJ7j2?m0+0GCN<T7;Q(XrHQNsqdW;!G>J($wj@j&30q}x4Xi5<t_dYNvD`j_MQt{Cn-y>*)Q8YvcqC*fKZ5niKzdFh(emOBIb0va;PD_@wA~H9)p2^qA2}+KSCYcj7pFZ?AlQ<fYuo<L_K_00fwhO8N%`%%JB&ovdCz5GjbOTcFe_d_|<kiV#hyC_mL(GL@^QhhG@c+BNmEJH{n+~2BQ>E=n8KZbx;U^i_6QFD5O%`>A$?ZC^k~V7r<oQV9EbE%JKqM0(xGP@9PQ4wG5x4tO)T^w%I*kyIjC{JoX37nLMmc7;&wxW8jg`Li7@zs&*q7JUKenjLk3j>AXCP$WP=Emnk#dSdSfZ9=s$WSw@H|TuT9Vua-10k#oR+EklH4o)pwWqwQ7h!l<~`@@#9ncb77Wv)f0AbvBiCBOzPdD%+2lQgTp$6$J)`0EYmI05=3Vq3gLFjgU#gv2N>>>~}sohJTdOH2VVzK?Vu?DS>j1`d=h9N6l1VZsz-*<ezd-N{}h!s880?-``*Q!NNpBf}`^7*syCjFaFN|w`JYUXYSA1qyH;<upO$iYK`==-Y9q(VzOm1kE5n<zQ4cwqhx=&dX)Z$KpM4z?98j1GBMRt>SI;8J2*(`S6JqbiZg8%ehA<f`z8Ixh|02zb{yBW%&y#&oeH^5O&S5k>v}dP``h!;Q9ruZojk&|&wo<u<hE%gDla1?PyUy@07bz8dMN7-G@7FA;)P|8Mhv;m!;Js54v}M9_<DMC<>>poPg0sOS4AsS;xqpWUsOlTmKDGA4RcD;i{j`m-P?jvCKts6(L#)Vs;7FI_H>dB7@y~H-?wR`?f?LlBp^&+WwReKa!(f#45MmuT5X0-z~J?J+DmF#NLqfj_8!f0Il8+;JME^ltIgjPL8G~{#lbh9Q0l*Jt}9;}j>ooPc;qa1X22P>$QoUj!Oa)DFvd4w&i|B#%ZRoz2r3Atxw+Pb$=5)}V4CLW*9Z;cj0La^#$)>HZIB={vOS-2>{WaB;xHywmS^xllRnIth9|#P7-p-f3<G0+ZJik%zARiVHr6ZD7!y?*3(<ICHsEv`?Y9BB@D2bZ8*GD|?dTlT$`Mz0)=tH7)aSOQNsh9yi*m#Hat%UC_r@w=D{@Qp(OV@2j^wOl`}PU|b1(oLG(a4W3FP5$JeWlJntd4jF7se0SSRNg<MSoOGDs>a1xD$p;Y7$rOdpM=cwc7@UuiGC9}W9$lN_yY72|7y8>(85h~+vF)V}#iAl)LFlJY|Q>oy1i*T@@5d6ts(6RzRNUWpK!<bkC<J&)}U(+Z>Ty6M~Y;CYq}&LrhR4zF6=Km}JAy%okZ+m+)dZ;$-YJq|$pyo<eI&)A%U0Z+muECvzKEU%`*bP4C0sZX(k3t8(c(2y)w3Wq%Ec|S=G35f-lVLdGcev5r1GM|s<WlOz1N7FuCF0pUYR5W2}^5a29!P+=GV8UYBFRgOWdxUWZ&sw-<N&mb&i=N|tPkUA&>vf_Ac}r){e`%Nylt8S>v8VW0FU3{Zi&Hs|*{FYj2tu{Kwc?)m%Rf|iXCbb2@Ey;QetGjOp8TQgyDKi#mz$!ML63|w$M7H){4;w%qz&BRWNghPOVjO2q9-b-R+$UU^G~G?5H7=gd}mkt_TbwP7t#?E6{gm?0oc)M)JVAsNbNx(>@geK@p`W`4O*jYhWP0G8RD3-UOYl|yBh<+yrgL_)PSTVR^HyY;3R4~Q+18+^w4-nJtv6yp!+NQfPMeo0OyR(b0z&4<dZHttDhjYr~ZH}(241Hb82L$FfOi@nI?fP&5l?7DisV3%OVnM0dR)qjxSuuQ-8qy(QA%un?TW$|JuT;OAlOrwzCy~$HB6?j4pKy&e#q_7NMmk6#lk)O8qPFZv%g455p6nKZ|p1hyNer-5(0m{3Q+_<Om`70`3YHiU5s5hGa-}B-i;6wf;kbNtTOAH=<1nSa*UZ#*$kJXMHLQz9Bo_Rrvw^7$^_?EGdvu`I~r4W=punOK9PE6TNOzP07B=Q{8bs<S5z==k+0Js!!%t$&4iMShO&y9)rnIg*uIcNdjo}Y;~r7rq{kXPh0?5lh~1p_{WTquam&YH?9M%%&n$lJ+*~#*j|K7G9VnNzC<2XvLJ6%vZkb(;|yAZqYat6ri!xxvI}@CPv#D*p(Pip4Kdi}!JTtJGC(gjG!(hx>i^Vk3vHcoR~+Sg9yigTe1Ge8gMl&l(ot6ekVg0t=>h3ghp9SX$!9;-=a?l^09h8l;rpshM(I|U%iVJSykhzvuCzr=MOrLC6Drjnjnj2m26e<(%1iO<sT|z4)5#vBDGBGU3*F^YJ!;IaDMY=S8NQyTm{^RjXK@`Z(FqB8n|Lsw0IX4f^xDfS`aZaK>VP-z!LIclh`EELcr%>_QVRfnAgq|V&l}|&&EDL80>_a~9v>`Iif;(dqre0^G|vZhOl#GpL-akujn96AH*H1373GqfCkqB43DJb5@$o-ZDR__xR8_h!TSNNtcxb<+ZDjI0<eivbP=J~W4z28t!1OkjfuhM-J{ZP11TPFT9;51#z}Gv(tVGDz;Z+GsI|9(%Qm!-BPG-Ts)O&qmVwq>T)Eb)Lo-6>trOo|j`s_OgfkzhKTRR`}U^YSx`}}pAK8Yp@-c!rbGQ?eAbp#ElLh?EvxDjtdweW;5yGp~9kNjEZsTLu06@uc;iKjj2vsva0q}JJPg5$WmJA#&c`g<bT*BHe@eb5C>(~zHL_mG7@w@KcO+S3}OS{GRmidJ<6jK^oi!@*cPVz|mF!!^#$&G{ZERz(gx#E6?%)j`FwMY1Z#%4v?SikkqI{d}Cft#tcO8cHskQ+By(5N?LiqVLcTfNG<(>uzphgSjOJCi`HA)ypwH{~dCih_SO%6K^A{$Xdf8;VVgI$mxrCWraP^=98Y`EalHtT!i%q$-4veX&BktO(Kg^3jn+8D_Hkex>wEu9(8#5#Owwq{(uYrKy`i7$N{fhV)kfRp<DR>Vs40L9+Hl%G8Kb|vI>)Fa8I&wSqx^VDVdbytb%u{4?xT<>m&m}fui&E$DnZ=(euG6%$YMcKL!s1nT_Ol7QUINGeex7rUY!gDd0pSk<`IuJhv~}c`~^afvVj(e5tEi>m(f!DT+49b^zJoHzCUH#>gLtr&E@ULHE;~N}SfR4U|v)8YF|YuKY#=!CgFu&mG<WY?YAxP-H7Lb$2KVe3mdalFX(0Db3(L!T58o1>lxkhMFPXVFAe&5#CHlk|2SPPC`5kSb=iMOVL&Znd&w7COR0psIa2<h}7s|%PP_Uq|q|swfZm`*@nMRB29w;rtHPTE}#ajRkq;E0$AHh<}3jkT6>{lpfGJoa~$Zl*0QmUG(<nTX}l<q{B)g8C(Fcs316m$OiV51hAB=^D`zg3E(n>iuaI;V#QnDRK?An6m}@DE;x!nH^D+v@s*APW8j?1i1%}U;=<yY6%rlqeJ<0Tsrqkdq%{q#{mJZioV+XBah7PU?UljT16mL2$ytcI^MLen)45%TDaxx-kx?{Gtd+RMuZbu^`{v!zr#p_*vhW{?;Qv%|MUL0V<d1k$2DyJRaJhL{%&)DYLi!0Cr{lDJ67cr#T3?{(~D*%QnJ%w-0joB<;0XhEhAnA@|k6I_jIl@TuO!O|iH=l@kZ@=Q3<E@uhGA}CBF^*9asGt<mr%!)a*?WtlwN5jnn{&?+dQRSufLR-czM!bPdmzcX_ukCLdfxa9m_X0eRSDO|`6}c|sTd)M6voLd^Y$wrsKwz$UWKs=V<JM+X`8kdgIXjfy-)dDY~P|u&YaRP<vm7I#i~;^ud}Fs*075^Cph1qRYZ<rkbn>k?3WQuuq!eD!6KeD)`KwIOA6sK9WIQY-+{^TOm|x_8)=F4*x7FmBb_q+-rx|nGCAFe$F`UoAt)YjEO_6To)zr895e`&z0N_48TH9%CreXB)5sPm_OYVaFgf7Xog{_sTH@Xp5;!HJq8bKgb9!!w<XRR25^2#)b3qX~vd#@LuZmn@LV992Sx`kaIBs}!XwwEINVivraURCFEIrgPVtFO|KTCm=Qr6Y$1Zms13PJP%UV3doAU6bQO#=#k!W-y9552l1C>vS_)woEW$>yQ}bK);HVI=mkNM*78hO;@lFKI<6+Yao4=x*N)T`wlAj~^K(A`Jh@?Sq=ojBQ(t**4lYMvq^k!_pJ&<E)eIk*;TMq`Yb;SgvN}B|SUt9!j3t<G{rMjT0<#3U}jz8%MK9aokK!fDWH#WiEiNS^6dYluwoP{S@}wvgj8dM|E;&q&zbDE8mIm+*)7S+1U2+7sO?!AY&TLDVZL=L4Ikb-wc6n1zFqK^=bV7QAu=&cP@r?=rPBuC)*Sb%4&c1cAxvAxs>?{W2Qx}i>Tc0bqjZY)2Nip-F2eR-K%XnJXNM@Rx31V^vR9WM{gRobM!blxYqdcryJAg*VFNn<DWPZMR5d0G$kqCJtZ-%*MP<{out$e9UL2N&P*aeBO3fCSx{Nzps4k%6=x7C@05ZTifKg!guvQ&^z^9}4ns>|AM2GtAYj2Io|*py{Yhs%K17JoLd0*zh=K@umJl(%)<=k_>Q_l7RJe_b`pIOA4$W(=L5Mihrr}lNuFgiJ`fXOZh_;Cn;c3~4Pon@<eohosn`@v&G&WclEL;y2y;x{f`@@MP`e9(>BqLTmm%D<v(t8*&Fbls5hZd^-i&(n(m1T56jNpr=?4%^z!g#0m@yc-tK_kHzim9Ia(C*mgX2Xn}B!50~!%tn1GQ)7PnuFw^k3{WUmF3)#LN6ytt)bjXdPpb{jdhQXR5C=PVSrb)FWUveh-!g*RI&k#nrO=@6lWKMo1oqGV=n*?xc0GgCC~3CSE~64et{l@0d=C&yy|&9ezj!iI&Jfd;G2`&uhY(ce%d~CcVwg?bd10xkbu#k#KGrd9xId>NzUQcOD#|0zj->q3JiEtS*%J~nxmE?0mK<>GvwUNY=70*K;}5Z&>m@Zic@1@ekStMhzg6hQ|Cz<TYSn?0>eGJ@5HcKb>xh=)mb9!Pz}&79;9P*HkKkr{+4^4g0F6SJHO{;Or_ZJt-&7{)40qM=B#Hst0vT9@MyCE!APx*VE`G?#gv&&+}i`~v_VBYWf`y!D$p((2;_SV&uqt8%JGbd&#X+SNyaHo3rwg4Nz@X9`JMl$n%bY#S#_%#)mmgeRg?-ZBicA4^rDF#jsDl!K&2s6`|V)hURV$Ehl<fpBtDYPCd`Bc-H@KzGnWSb=e|q>XOOZTuW&%AUPPUR+45vRBckYAoJty<XdGW17ED&>e~DsZ<%8zMCukTjA@yw4;L$Pi29JAFt<9kpJ7$7n*<6|?Le>*Q8ql8trq2XVd9g2r5-PzXQkoLw0D)SxxFeGbaqRvX;^ET~3!)b%LVJ)0L-RF^Rjyk|m(SZ6s!j(=RA?^2Bv`Y?U2CHNI_mzYtH*rD+fu58hC5T!k2Gh-c(||yQ7Ewt8IcnB7{UI`Hru*%!Unsnt?8lEZp%RxAaur#QJc#CFEE*KtRDgdt3!GA%GW^#XX*x6Cr`3L#(Cic(h;Qgnb4q$=kZ&A{hpHs%9ZJ8v#Jdj(1CG`%<ZlhvbS*R0W8kCCea^rxrd^#i`XAfUuj%_7)eBg$j>8lk6yGCLSPuN_ZE(!{B2Uv%&FWa0G6TsIz(~#&naEXp^E%jq}`O69H}3PArQ&67s~bzbY@Mda#GngNv}lt=!`j0N;OQO%orW=RVaXXCujYF5dRV0UoXMrxr2AFKus4uz~sC(W<Z?zR-ue4;QNuwp{C0eL6}?ws=YXI;z?LD>;g<S$1}n1?70q<Ua7vfh*SX(27#T00B9!8dc=vVH4Q0U5mf~qxex^+w5UYlqqsj}e3aAteg`xp%*UOSPdGtlK0K@+#P?`l-ncTULZxNIDqw<+RWN{NYa5gr5rI|uVM#&avLS*Fh3yTa`eJT4a?@_di)}*AY44_odoUZrf$%h}`$cAI5`c7VB`2W>s>zL|)PB~<C!v>-P!%@TX9^HT%GqO5nvpMm={r?t3PE`sr1v(l<if|`vOzY4x}b={^J5uCkt1|ujMY><#(^PC@KIQ>ynYwyq&`9K!4d7m(h#g?!FKluPy?su(Yb;TxMm-D5nfY+KQcVgB0t-r566ZzP~qiOUt}T(X3s-nQxB#L$Gs?NtFNWoDth(C<vIDk&JVCZ0ljOU`?rfY1c(c#I;LG!D-K4gJCHiOhu#K3mgN}BuPeV}Y7~6nH5pa>Ac~&)bEzf}o*PM{p)T&mgB-#_CXNEO`v@Txc=oZ89)}W;|Jeymsh{sMu^HUK2?Qj;XUc_X66T5E>w+d5fVLytL`;dL=Snd!^_CvN#i(keF_zrL%L*(8Qcgnt`Nt_^f_0B8jSa_zW!TT+0cmy-xnW0QoWfe(Q@^Xx-;vZMx9avG<?9Of^Q5N_(>i)8!nKkC^p9qSFwjuBvLo0o>GW|4`a4qIGWR#pnP-jD5Rc9C%Lr;$=qk!B0h_4L>%hqlm2lU0_TTv{N>2J^Er^RvfJ_i3pFwom-xaFoYn_->^x#9p#*ReN7s)-W8YqmZt}4>abJ+oUVdM~~CKk3hX{H@L79y&ZL`0#|)1vBNDZ)7Fd2>QI?dI?u9C7>2AAsg1A(sy2Gn(>*1Au%K_q3UI?%t3i0N4$Z{BxeGc8E+y{0Oo3ktMrXA#I9$87p3e{C_L@J><C@^WK@hEfY)7aA1WX7inT|{UR#655`^A$z&Gwh3TJEdVAA~MY1z`1)Jo@#?lo`X8E59yYb)zg`I~IGlS?iIwP3VALTF(U2lFgx<t0$3i{%BZIs?#5Vb}AvTJO}9?b#1?dEh+O+!E9Rd8+{l_W5YMMJ}^Nn#e4h1FVCKa(<H6?yMqo?ECwb<ADdf%<j|+(<~$y=g<A&{w*T2n_#OrmyC~$LOe6^U$iT9}B-00-O507t5IGU5hzW;ZR`g&>06^BxE!l#aNok{u!9mQQ4#OrB8b9ng_HmA$lyny<vMRz7dg_W@JBy{?aNIM=sIDqMRca-DZ1{08@o`<25`M2wIj&pffV(bdm8h?K~Ka5_vy~PjYSOZR+&CD^lvAl$=YSlXq7^q_gLHXSr8lPu5bk`6?Thk&EO6j6##GfAxU4MpkRwG*4uGq*@h1^vBFTnE>)}_YS0r$Qi^yn4gf!&bjx|C4UhpG+IFoZc8^O7`v8i`g4xrC@mA>OVNXFdTvzHn~0P6m0*5{b)n$kC@{$9V(1I?CYpQ#m>;D(!dnlf0deMi<-%CKt_|m@x#B<fOn0*TX0lJDJxV~x;6c2=bWC@OD8*hJv<1)Cc=`iRf0G9<qCwNdF3Ca$^VrEvwQLCq5*i%zT;I^t`1{v`Mi(<98zP&V4UlFpVeH>s^K>&GIrJq?B+~#&GwudJ{==X5qS!Qw8@|xhJR6SPTmbI$A%W@GqKu~;XzeshJx|Yokr7{+?b=rYFs(7!8&Gj3GY_X6jx$sr;+0nNMuW)A$bLY{D?55bZ@olUWQ7KFrhsBi<<9w()|8Ps*z?j%4M{lwGBV0`Un1lsv#8bdm?Ov$>%}HOzmDj_Zbv2&2j~Z{qwO3dx&cKurIRC0nGn^y<+KKsN5U#PnS05Ys*scU787#$rf8m8MuykW!Q@qu6>^47m>XzyiYNk{am{s-oy21N(y^L~-c;q|<}4cuubkV0b}Lju2{W(APaY?b5Aj@jnYR;$?%X7#AouYcAHEU{UlKq21Op>BakY3b?Te==G}z_+#y94fw39fc=^f}dUU#!AQS%NHmk@1S_+KIte?Or>?Y}fcux%eOg|!sz7ynVO1MW-!0{}vN*lef?v9NORI!cmMWv05M;c*jnbI=19FP)R%Ou6&#F5Jt%|M{{u9_y?kgf-$Jr>U3OvthvY|I=*hmu<0=?ng}_4*&a>P%|&F90r_&0ibA?JUb15O!7GyX1OG9H~J(`-z@%kzs8(=N(?m74>=5mP{N0$(c}Shr8nm>lpNq+^nVgaG*|FrWR-%&Z?M!DAJKrCRRg-%KE>d^hGfzop7^YY4Myw3GRB<#THWyVFIXO`oj~KvrSEAOwNDx>g~LrOu9N;+m6tLKbG?W3`Z^iHME&rgI#5=8@HnzRVz!E1mCCfKgMu>WCM&oSO10J*;b@$P=dhg`a7-&hK(886ybVtOfDT)%h640DC1!c9FQfc9!A?gj9U63a+G0e&e7<5$>bn*C`~0t0GQEF3Z11^nul*kaAn|j|-7{aru+kRqBMK`2#0*G>^oWW`aQP7lS)+599}WiSKhbAvAtnGlXBNY=<|=X1q8El5CW57oaIMK;Dg8JRa&cwP;M02&KwJ5fo|2jQb}Ig&;ycJM`;1f4nj+#W9kAn4${L<_4^4`@8)guGN}3Zr%bAp5Y#Hl-{xD!Figv4KCoe=(NTY}iXdc35+F2&a_rx$sR-Mc{^#a~i<l>R=8_Y%PogguvR`S?w(EZXM2_;QuRtdHB9M*ZijxL9%mzfVChk5>1OcRXpN2x2andK-98yu0SuF6Y~ar4n)KgbW2d1l*#3Aj=}5~Uankj^cCUM-91C8fumb&z-mGY!=lRSnK<!?kCXx_x$OiEuDxK?@k>dc0})*2%yJCCa$6KT@UUtt}*t{3aVy>lOXfT-)~G1(9au5Cnq;)SyisODqBMIl>&eC`@ZJdH}M6+<)_~re0<{(=c9Z;{yu)juW@C;gNszc_kdNWyc^Lvv_@L;P~K~$GU+IBt%GXPOj_k7nk*JvDTErL{y}Vb!x~wuc}j?uawD?B`XD)9a@3IbrG`qDuSy`9x5A)Dz{`bpPkhCJ7ZvmZZP0hRa7xlO>I-mO6M(XZeEYP*Y>1d^*tH(%4dq})P+cXh4VBoTHU||_1V5Z;u0;JIs`2)gSoV7Ps8H*m*@+~*ACsVhc*OH8eNeGSD|o6ZUAD*#Zu(e?w`B`2HfS3bBLp${V{{MsiZ-?HwNJkq!^-Z#`_#8DTaVsR%3~lbx%!ql!L-COH#@(eg1pv4a2M><^}0|sN-$kHR<e-Ui&Z&oMY&IW=SzIMz3VJeQb4aV~Z#=n>P{fM}~d*frG$U*V5JlFEu$=1)W|KE`>JoWz@d4m|E}pAz%4e5@C7Kn-U`3HzXOcX`;zzE{?v4XtFulCA6-SEX1->U7!k8EN9aje82gEMi4<WQ=;@}8`r6gQ8P$c(h>t08(JwYvqWZ3aHGf_zEL75`s*<!)|s`1uq$&*?z1UXrO74iHNozc`Arrgd)eM0UZLb3iZ<kFr{>9T2qr~cgIieTAO)*4?C9YVGY>nY&Fn2uTw7reIg&0fb3wf=Q5+T!kRLUC(K(cm7WQnW5>5NNYqNI8x)n4%SJ(_6tCh!+vZsqP4fLr_YWv3ol+jSYM!2txTq(u2T+p6>j$FyY+(z|@k1rkVX=`24`M6+n7UB}iO5_is?TAn~8v~L++ot%Uw2O!^tJExvVOUyF-mVnUJT_3yFv<D6RQ#6X&xC!>jB}e|eU_FQ9{^{h`kII0Fk<d~Ul(7dmTAKl1Y|xLWXC|LE2yB;^ZCMb{&s~e&Gv0|H%SFB)91R>_5`_iAsj7E5Y&Np1Zm25q;TdVDoq2=Z~P}N=Yn2!_Q@zQ6s&v*j?miv!+<B94EF}XrNQ{kF}7I`Rq;AT*Woji7!eh|8)YjhtYqt~iy{KQF&Pv;tm6Wz;;2KZ_IA$q=)Y!+ybByEY=Es_CScvv`geAh#XK(;W@X;nOXjQ>#6lhGsxtV0@)>Ff+_Sk9u7C@zaIaCxcL%Ad!|?ul`t>}NE8p!X$O9oS!q2Ogqh={Fo88X<A9MsDeX1jEPV|R(_>REs0ccLRo3ZELa4D3X1lvQ6SUQfDsFoHWY=;@fEDC?+^t!9rhc@5p*476PV9%ICsPeOKSMFD#j&y~5jaBIHX^d;5(yVs@K^|gYDVjtYYwfxjOM;IFos`?Daakhps4-01I*>;aJ|yMs0$tbMN{~|7hm&;Bp)<HKrgfE@hzt@TdDfj)!(y!evF)vd-iQlF+1<ZUj@fzM{jKCucC?aQqZS4A(2)_HuNjwn)l2?Bz1%XB=eBAjWhxi}@^NtqZ}~`!Hh;oLPy!OcOfQ;W#YiI9`h-=W_i{swC`dh`=C})Iv{F`6GdWN*KvZuC91TXk0h0spLXUo9gJsAG?T`NcSA!wzkWyIY!V^ujKx<UO)6#MCdta!R_w&WI#NZ4xhfkzasEszOeSog(|D(4O!;VS`R14Wy78P3Fk-NBaY|QjYcc^5*x~R_$TO=hIT{2R_>6zO%7F4J>eQY1xa?*+y8fkz~CVY^Qb#CMcjfb?4KEDQD0Ge}@Sepc)uLA7fSv_q5a>|i~0X9=T$Gj@|Po%Lwh^K<)5yXS)bA8}q83EqMuz^jZ%Jsqqu<@O1uwhBmmz4`Px|FOaRV{FuLj=dBMT%&@|I>6jh4OXHl#&|q_hgwDf%e}(svSWK^s3WxVaw?1V;eBEg`9Gt><dYcq5248u;p`!2VK58l@&$;b8|5`T`>fVJTb{Rbyx=`J0E6q($B|Ur67%{^ywB81}^&sPzoL@0UFxs(NoqxDF?h_gMZZmKl_$<@|ksMTW`!{J>8lC21ct{-aOTygSefl6`FYhKLQrVS^_}4hM?I~P#n9_tS^@ecL<}3hU_3r5;em$dr)SC=mjF)q(v_tXW-p&Qw_ui$SFSS?467nY<heo(t6u2j};{h4a+bO;ZB-j{VA}pxfnrGBLC&Hng&=IX*KXglp!=n*DcN@yOuNx`nAs|hh<JnQV0+X>T?qn9!xZ&Y;9d6QF#WTYXOL^P!g~@F?wQ#2K`vVTJ|diy))2<N*U#(gaA-wKvbsW^@^|yKTg3FTuf{1@^de+t+R&meA&}8=^6MqcmSsiD#I4L!NU_V+>j~|+5h(f>0ZnDLJt|e#rZFNrjQ%4V0?&kmfM#DyUR_fNa{%rs0-h!QZQOqs~N$Z(U-fO-kyUErf;l*^Yj5~x|4G8*+YXfAUCYpixy9&O+#UjR~7WBG1tQ_Y+2{J030IR>FgbKrLUgE&sN~vYzH9^9F4?H7Fwz$;vdo;YOR{%|MWTalz$;$XSpsSvHhMQSe)4#=@h1}PsM4ttS;})huIuu!pG)g1TxaRZ6JjxxEt&_BG^tscwTlRZbZ-m1x}E0AQ5ALB?$;Xx`(HXcEwk*h{+JKqxeHf>Ss(Fa9ysbAu?4qdOeIE^wqrYC;Q`*o%}$NVM<A2>=fOMDyg>pVzO=9^b5-pkh*<AV;=m{Gv`wgk-_pXP5qTUDI>X<-I63@ux(L^pC_vZ;+ZuTrIqCnB_x&lvYN$=g&`N0Z+2A(Ksh28+)N9wY2I?s0#~EeStCI<CL}<SL+A&PL3=MzWp!y4!7?{pa3gbUT1SSIU;v_qXDG?u=M<5neJWT*%Ls?bevxl|?#87EJHyW-QcvMIaxtG{1C8ozG+ctaSKlQ-O8BVI7Pvs*<RpmthD6|oBVO@XB0Dn(3u-Gr_d=#1_5d*_eH4AJ0IG{p%(sB#T7?~#ClW&Nl-f9IqYlJbx^zOG4n(osv_L&lB#~iD-q-(ZhGbr@-~}vYaiAKH3Oy)qRVzRhS4C&6wr#r+QlM!|Wl={M9-0C@FKDckT39X!>F6juxGVXG7fggC#i8%e<B)H#S3~bz>K89zz<%P;!OUZ)Zl%8CTQRN2{IZF~d`<oCYUNtIdBO|zomi$gEb{PyYFZ)d<by2&{U|met=6=Xp-$T>qj3ATE$95|9gB;>pQT~q03rx|vZ6e<`nLlvO&I0bWyF_^4pr@F>K<v%?|{Fpl0PcydEltLE#sDQFRKAlnX%3pmf5F7wp-B~PnTKJdFmlq#PC4!mO)k-tSJdTde>34q2CuDEbecDE&Id$@)<%lo^Q$Ksfdp$(gk+j229pdq?mCSgE~jz|B+%VrgS@5-i);;4R`0#j&xn~8M|99iJ~2(4N$Lkr?ER+$0@8I!jR_KSd^gDL!%?V7zjk!-qB|+I<mE~#Xy^$41H6B1I<ro+Eh5||6saYBR=JZ0WODD84AB2TN|MF4efZ@vSmWsb38~D676psSUULI3FqL6_o{}cRl@>P30E1lJ~gtaV)zRE?)EH&RA7DKkG{|c-%4QaqF7!D#F9Ue9phoCEqYhU;)@m3+2S6SQp6~0BNb}-UdRRY0;UqY@N|9VOf0t*6Xr(ognJPH%RsAIA{RUEBODI4&Rb@BB<<u*@eZfWAyKxD5w68Py}1pI(=C*x`=}t`2SxcR$7CIx(Sf_)OVK5xuFL$Hzv^zOAAJ{Lp$7g5&h(YAbs*YN!{CYn9$TAL8pJPS_&mp26Nw*k?GfUFFmp~Ad4ov)JuBcRwmKT?L2C5UJ*&Oc;0eV40SMng<Gp8CcHP0;S8RE#1T$+tb`k0KR_?QRpo6|Io?tw&?TU=ae`Od7_XJ}7L9<Yl{`m;F7J(()#5s7p-IMy0GqR0p4Xe()W=-tEOxwo^(~+%jF=u?2fDa%__y_*Rm@XW*<>|R<Y?uM4p<%Xr2r2mP>GhF9%uGs%l>#Nvnw;nh=j81aQx9kVO+S1e8%nbOnB*GIudc{3&kh9EF8T&>m|&@g_5U1k$rohjBQHTSSYA*hJ{(aq`;Vp^{&N!YWePkEww?>>$kKZ!2^FepOpDwG5bJ*Q0ZpVW4o_=zA9Rh2+Rg8Zq10}1^UKJ2JO$~k8^w9hwb+<9N@n>HXT@qg(((5;p2@(@(jyyykVBnBmPou4k%rpx+`D?fM$p!}4~JIGdm^@Xt#Imm18?U8lFyYHuxL;O>9b3$hj#5jY?)~J9EJJ}GX>fy**$}}r!cE6fhf6qf~^M@=%mMj$MU}38rkmX5r)z%H=2`@EUG<#R&i4BuwNBgdP+)$qJefakW>ll=4*ejK@+V!&!yUhd(xu(2^hDn5;IW(kwBgc{A#P+ak&!m0~2UxtX_Gy@gU4g=N(N!Z79`ldGm?ITKt-!DA>kn>FQw!#DJ-PB)1gH4p5|3oNh*&;~QX9s?`O}-oApP6qKVeNJpX}<j@^dilvJRyINPT{Y&_qix_s>C>V2W%kks`^TPdb#J&Tm{VaW8HyJR-%=pCte2B{GG!nz(6vN%_LwLJ**6%U#CKg}#qF=*X{2j(Shg1NR=7if`H^ys_Ln=Dh2lRQRZ3)U$P<=&E9|W7<PcQ*~RdpB`xE?1+5LNs|K=J!;NtE!>bye;(DmEN&XgXhVk<lzr%u3PnDk|Zv1)fq^ZvrBZS=reGn7DZzp9u~LjP-xgJKcxmM8v8~yRPfxs;_L;bb>;~uZq&`k7P`8e6Nx3k9v?ex&@|7JSpDzGl9*7ysa+~G}FnD{}Lx3zqzzFhU~t{p#{C!aIz9qoe_tR(5^OsM(F(B`eeu9`wSwJ_ZS>p;%{0KJt7N8i~D(abkmsSr(i`%y`3j?w9LOMCz(yu<cKYhj`bfsCgz6o8$`8cTWNKkFYPUQMKW6m(jJ*kSLfwYNb`IHAN|7yTz2(=6<&Y>#@e|7oE$QcC?YgB$_p>%b{e0jbiXpg+m+OW|2ievw1>E%CBQ7Y+!2?w<oWdWF$v{ErE@^IZ~*>dun=c{-=}_rApz5a$7$=f`**kc-BS3D+^l>Qlh;-FcWaceQ8D*>+K$oZOo01cIg_+_S}`Q9tzcFd$whv;VKu9nGThq2{G_pHhL-@PRfaxyEELlpygy`a{@yi^EfEr$Q3`S&#mbg2oGo0jUyNNI`bHp~!tUjK;~7J))#+w@zHML>p*GaER(uOW96bR|HDIhH^|(r~Ku(6l7KgzHMKPrh2|%`?1ggx2f7dR}wUUiT#btqbA>uoagfSl_nFoDC3)b#8<}zO&aGP?|uEMGRd^~Z9og$1gYII(7j?R;EgCO8!yc5EpJ-^&n)h;qpfIu%Dbwy6~m;NJRdm<5W7kk{9txhZGOUX)1;d5^qhWE-hH_mdn0>-*Bp~L%$J=a{}y+ZT&C0;a=0QP&ZE&!Q2{fbL~YOK3S>##6L*2RcZl9WmeO<=2S?t7I<N|{oc{9egVwkcFq5!Jku0FD5;01|rl%4g!z)M6e~3fjYh0!izG-KX!AQ9@Q-U-qaGc1x-1b0JjuzWsmo^?8}uXOt~t@0$-Ds!opY>Z>P{`+*D3X`)1-f`~XlyhCT+UDx-YGw%NU@8xxG_udyF?^GFQKS%l6XLp>lW8~TU7)E}FE#beCYwO#A5wV1})`=TAiQ|*ZA7zhtEUP8VmVF;{N>a-H2_;A8xDB1<Y}Jo5HjL`idE>#K;sQ!jHH7TKZ&k@M%K1LuuCve8Xa7YAf~(sf8NSOnpG$3L$kU@g)Sgmmlpoi*RYEUCKY*Q*fIwi4aCAGn#{PXPSIQWFO4pwod(MA2WB1(o;FJoX&yEivH+<*G{3R3T{KVHf)jPr`{Uc=Ue-iTZDo@>8D%;n>5-`wp9EOQJkFSw{!28K%-ah$c>}|XcV6N$0*OuZ8TB4pAnwk{~#Rw>8t+EP<(!)e8`g!rUaXHK0o0$D^EUfD~XmV~{go1HrEo>EgS&LgZS|!<t6LBaN3cW@m7Oq8gH7<E42`w21Yh@tPdT~3}V6{3~d8`6RB?2pM72-57vVFNq@8tl{Qya@9)Ri(1$&I8HbfQe8u^}MBiEPSpxtg0Op)M{;3?Os);YXDL+A=i>S09A06%!E^%3)zkaa%(6Y5{nU<F-Q8U{XO~G&Vk0GjJ{RK6)F-6f}NJkWpwTqYyJG%RVf&geSRW!g;iRhe#y%jA7qI?dTA4tKrCKKVD`gWvs$wC|BR8sf1oSTz?LGq0FJO=#5?*kk8ZYr9dG<rHVL7G?+#*Mlv=X>?wTCzID&th>8<s2n!>u^X<B)q7;+WuQs#R{U99ih~pf?Y7`*jI9K;v0foQ3qboW?Ga{0dBq_88d&;9GGBDM7j(0$l-eMlH@suv34d3lp6PG2O#_|dz=4|MGFmOnE^jc{wSjc8`!*Tqh0UJ*CLL)O4MA9=f{v}*LF%@gL(l;^0OMWv!sB+M{tO&FtlOw1Wp0K<l`)`Vr6B8Qa`0Xokfs#?K4vsFx(5JWQjlNa8z#h`QY^bTFS7SsBaKrUpb<?}c#98gz;jTPf^DM)uwx<M0AdZR24DP9$$`-GghTc#*f5>ixvf-5?6O82I>!7|qVhKd=bn;kuA>La=0alh*POpm3jO@!(=f0F~y@U#9H#V6;H0AmYt>mDypPaJT7+HEZieS8UDw^LN^aSEG2S^AdYqiHo)$pI=2|DC1y8(${mBbb^rC&^r6Ds}Ic#-7{5s8TafoSa+ekq4K6=LeNqwBPf>8Y@DS>yN)X|UZo#**oxGk5mw%%ncZ&MMMeR9U=81v`N`?SN7Gh1%Zq@Hwi7;vki3RjN`t|0b41ir`><9xCW0v=@&AT6`5JFJ8x85?W^rz(2H-p=*G%{7h$~UMww>XnT1r5zjSGUH4PX9ardc<ci7cCembZnZWjkif}DL1^|8EHozF))~MHQW&MIenvIbwC4^xhD~WCuR5gJo1HLzU-{YWkkM5EY6;Je!LNUo4YR>`SXQX3XpfZ3tZ=BCy!t7OUI_~JKG>%4G_N2fzMC#FdE>h&&B-!%AV}s-9^z(f0<7pzQ_1fnE8FH11Mc(Dp7olArQd?{1pHapGBq&ohVb<t)H>A7mMa9RJmyvUMnQIAzigf9jI{#gsKtEhuZn0B)MprnY-(V=YbE1H}QejL<#T*R7du|-a8$o-FD~_lBfvi|2rxZgQ?#{I0ZiUFpXaRO?azX$Zg`Vg;^rbtV;H^U5Yk@6?kP}`hHp(sv>v1b;c*g{U=j(;-&VO#nkm!lbSH;=yM1M!$X+(^HDmuo{$cEl@yX*KFXB}hsH}QZ#Pq{mt0X)6{1mC%l71zBux#cSK){7PwIfl}drxv7XB-+Z!3u|c%-y}6EbP)1209_<!MTc}x<7b%)1p;~EYDI71efrkwzwS%!4)h535a|aMDw9p&n1N<K^a!pNs@p|H8@@@Jdn$^i51~Q}f149CH--Dy(XN2YO(5~#=iucJGOGB!$@PvU>joYhGdIJACLR|842`tDGY;*f>FcaiNtc|ERN38wO?sKgz&Z|cI6%j+GSVFI!O!7`4#t_q!q@~5tLqNW{TIO-nxklJJoUw9VaP(JIN&QLjRL(N0cVb-1byfnqi>nXRocE>pyQ5!{y~q}+LIu_R@!Qc3lPRzcAI{kERSfcdi=W89lEQPK{i#-nx}~D$f+T7`Z?-Ajm_zZinQsDG>N*s$4sd3=z>*jvhh2^vWVOp&l<G;O^@6wC`lp2d;Hn|gN(sFubTmPPzRj7aN`V)fkl*50DE~zcmXo`m=SqXXrsRPpas$n(}g&aD~9;)L?;9&6#2q%z=&)qTpw{MEH^Pb^1o+Uwrdt08R@IU`x>q+Ydq+kKn-l6|0!9tA*utrj54Nv@jHnMc#Ywks*<l8VLLBnYs0QJ9^d~^a(4{G268`I$Lrl0fnvYrS}s>tDOsLX68tr`{yS$UVG{dNwL@=UY$VtOYdE2*O3ZGEH!-CW995sr6wnuNq=sYsOu4aN0Xm9UDix<!;M1&1cOfo~BY4EgG+_qH{ockjJx4%{?SvKX_(a!>C3_i4X(&g)n{{wg*zdAH<}u_Vqmi+~O`z}h0r!y9-}uw*yOo)I%T>O~u^2VTFPeXUrhk{{EWR$L6u#g)I3y9#mvS~~p+SSh6+p1wo%!JasnNF1qRYQC&=Ux8%BADxU=OuL!UPG}Sp9^981Z8^=!3~)A~Dh1gs#e=59vzg<oya!rg*9f2^;uh18oG(DA6Aq(r=Aj#wI9{oZPp3ixRY^FGIZc&tb`H{x)dZ1-WM`<vYuI0I6ubcqtR?TPrmPAU@#?%){y9_YfO8oV+{vQM-LklnTPH1N9}PFBdAcC4Ly_{T{9XJt)P*Y=^(YNp_er_~ng48W<SLr<yEd=sahi@AZF-9;`Eo=bu}+HxuWFDvrhb?AsZ_M!*0Hh)<qhpAno5mDpH$^J!rwu*SafY0%w=$Jrb=L9^O6_~acUxhX@;B<I|EO73|DYe|^AOvyc1G-Jv(S&Lpw+TGz&qO8ad^{V*k44MqU?E4Y@6367fI9RJH?JR>Ac>W)<9Yr6{w7)9eO(e<tyFoywX!?sfVf*XXa{asKjAYV5B-b8}$V3*);{l>5ERbg=f$-rr0k^5E3p#carM5INjYhvDD!*?lsR)#3Vqg1Zp?0i@Y;wzL3z{U(nc+eyl(`ZmEmSCmMDTWnV&x(&xIEzozk-Lh_V??SO0LaWNDHNF5U*b0R)I0Xx{IL<HUte)IDdXqNm30DedGzQ)fT%6?XBz@BkJ!Z8?^0w1Q$V<t)~&jZVN~RuvoH$9V0OahG6}=PvYFKiaklm1j>Mn7?}$_B%YfD&S>nGS-<l+tpmK9nj<N}zM~4$;t{%}g{uR2xFGj$rbgv4Epb<lO;p47v^(*!@}Y$<aWVA%<8peoyOmPHci8N9v&#m)ll=ipd(G@I%!R)(PUB#mv9T;=G3@!I>=*s};GB7&{i~M|*_0`IEdkklq}$c;DhBty7$#Nw1Cq3lfd=Md|92GK-5;KiFQ_7ON<U8Lh~^Y5WmoR^!k#^}pyP`V^temuEx<_VHnH8v+aMC7+7?wK`vfZm(i}nNuh}(`I*g7bG<UV)n2yPQW#dP{q6kmSg4xzayTcW{I-JYoGpxz|taMxO;ih_M=`r}P-3n`pTW*v~=tOBZ3{uyjqO|a`$P<%UP$?3aqi__N&JCL|%%Y)R7z0(V;13~EHUxHGvMAfFAj)gKuBOFWMg^EQt<{Un^5V1@7!z{RkGU)=7L#dXWteFps8XEH2G;*X;8ruljA`jZ1+0JjpPCkKTGM`!WYhYWrNUTfe=h3JyjiyCsZA@*<g6Gvy{;yxjpWm&IQ|54Xl&D(HuPYK<x{?ROx!B^qnHtS8eRD*?>9ByZ)mg{2!bMqKVM_fpIYANv6~G<vA8Dyue5)p_M-<16zXk~zEAn<+S8qsk0hc2aY4HQQb2ZmQX|2&2Qh-hA9_H`;m?3wJ65NEJ`}f~NYX741MIAE=Sp}D<t4K>Ylh9WBvy8*-#SSq0bPawU{4^cB`pGCj^g%efp|A9WuGpbNQ6OV5!fc^gUztB<i&Rzwa{R!0_aYE#RYgJ@B`P(_*5wD(YlO#XgO_z2_Kg;5{)IH!;_}u7|kgUeOnp>y6W~rPis%$Frd5aOAXkuRQRr)(b|_X@jt7x^hQCdmP+Thjzv{bN@UC}#j>b7WRx&Dw4qRId#<ZQhpl}{Z)&=n*yj5b=cpx-rzn8om`_-brpb$1;XiVKb61kV;V;vkSISKr*xbM3y<ru{vu63U5^4MB=8b0){AMKj%>RfEE8@0=Bu(@*cOB7#Bu20bY&3GSW$Reu=8ID!<z>)%;FP^?w#am%QgX*cA49=ntgvI@!8x3L$!dr@J{0LQY<{OjwK2z@Q<ptHG^YS_Y{54z;sF+5-4o*$JrB_6FVB=*5t4*PpE9l64iG_Wdsmb8Ws7f!gi~L>BwX9Gm;Al-R>D^0X346=nEQGhA;}E)<FD|MN2JFFS8^20l6%<wJpDaB1LQhfs?OVXP(nPN8Bq}v&C4%t1ee#7p$^<cvv6&kJUN8eEZ)1qo_0Mifya|;m8;FQ+*MMxC^qqPRDcOCYS~)|FRMiO@TFFqXZ6y)i(6gnH?D*Sb#BBP_InDCs%ZDF7e)EOdC9edNWbiX)@H#_aAd)GRB6Nw4|7o!gNWt?T9mwG4GG3975>L^?5Z;9@J(%-n4-Y}S1^)1iDul?m>YOE&!s`ZwqA&eLPKsc+sbC8Ig*#CaXy>xlc^-g6asw*VFhg}Zbeas4{nfqpFF(^uSr`3hTaf8XrP2c!C_nhJ#To157U&qWY|Y{GI!vJ#{{N31jGHB#}SW8R~LKS3W@PeAP$rD3?bQ-2a2^2FXNqxrv7k-{PUwZQ0i-_@W&v}ZECpf6<!wc<Qr6Yn@*#0;^mK%K$LU7sSi}04M042sX7Fi1@~Eszb55%S|^Wd39d;=zq#dga{Tp|<%AiCG(bUp-Jz*?9?8%?uDA@}3EnpZi{e6GruD?e$JU7lXtb9N^pYL&>w2P8)(0?Ffft=dIa<As7jdjWgGRkO^pB#SW-U0vFR&+03b@c8GbdKF2*ID**CFU>Ec<Io4kg~^N99!I3~d%Tw2}`BF%rv5jwzkxI{o8G-pyN2y&=GlTc5r3>&VplWkG~vd8wax!}4#aGQHH}GCy0-kXO(kW*nZ?y3$KolEb2bLmy`?qcFWcrPKc4EWFiK5MiBF*#8(@5v<6%hBBUR0YU_Qn;U)R8{;Zqxzw`M6r1{4>NPL1=0W>uV2GgsD)7r5n0YceLCR%+U9;0M<fdB2EyVw4MP(e4EoO$JU%`lF`_%eyipPBU_9*v}6>alZBZ;k7Q-q1SB1$aAnpq}YG(;~(Z0@K;i-r}3P6~n!Gp*XzA=hZobIl5CZme-S@HJrT_P8k`yA&Xc^S=FmjCrnXjd`RZZ0cNrKGzClAyL8jy!Em~T*Y%WZST`n)d_++I}$a!23E|WFhY&p-im1=RlY5XB?_GyS~BYMjxk8vD-Ih1MQ_UxoYm&dvC<{_&MNFYF=3&nhk;=NyEQuLVk)S%9Gi2}+7SnIwp{NMFfKY<Le}X{Hfb$tpi=y$^W6FlAO~gfA!oOq4;z|KukgP85V^B`_igsAc77~~%?c(d!MD);mk^u^E@34)B{@?}W~slgwB@TzsF%;$iilOL4U)!z+#-B#lepLHk0O3E4S*hxR&Z^Y7_u1VvfhJ-Ytm}d{@IShj!6yKOe>e>A5hI?Pk+6Dsss5k6$<?X5`%aEk?Ku$KZbU#Wt`c%j9LK6#2p#MqWlJJVxxgSb*8PN>aa6PO!W%pa)kn0Bo(%_&>glNKJ+@|@}BqMN#oW>w$ZL$#Ze_HK<Z3$V=7G;I`uq|ZDSRXeMZx}```i8^8=bC#WhI4ZiuK2XuJ8TjDMB39B06{o_z5eX8C==z9?;b*1phc|5rQd^Ay;NtZHP{oc9P|Wh#-fyEpBO{N9O(;tR?CilQjMRh$bs12zL)1Me;Rvoq3?-92*bZ`$7zE~AB1#Hvgxx_Dp@5B!mkQes-rx3G~Lxe<=00}A+Hk_1o`)d7kMfwPdwY|xmvVxDw5GLwl2yLcc84<1k#nI{4TF%KL;p5(<`RUtwFw~BRPU6sBHM>L)WL(X`WlPX~EPTgKcT^?yL=5U*A-I~kFXI=4G8VTw2YmN89CH)DKR!oTt7$&THIUJ1p-Zxd(t8;$b3XBR3=Wt%IP+x>Tj;~I4(=MdG7t_G->)ehgib5X3U?d|OsciZYj%1auf`Xi|pNr5TeEs}MC=t<QGI!&CeGuzf9vf3W4~ab_3ILl*h03k8=5Q?B{(jxfO<#Q#7G#+Vkw<dgYWbt_h%;PxB$JZh>{5}4j3|ntC<+4v3yS)<87{bEVd``=Cf?(_n}GZKMCD9SL?j3%9gL*5gjdWB_>7UNk*G6LqlBF878%|jOT-6wd|rX7K?e5Yis?_i`va2bbD~-gh%_Df6mm)raeke!6G|zcsRBq~!h*8!A>dGeBLuSg03ZNm!@)=(6hQ<m6-yyx4;uK3@1L%KOh?B)+@Sv(P$e+&SZ=rRyx7t?Fd2{2oX~xK2Ns~fvY7_BOgLbuP*H#jyg&!_KXQeO36es=16)kFm^zt`tkXHrpaB~n%A`=*OQqJx9cXZY!YMmc!9wi#U+XKtBjHTywkHs2miE>9U<XV|aEvGlLjyFJGT4ludz=;ajI^nZ)8V(*pAmkwuu2HKqn&nkls>1F9lugZrL?lrZ#dg}Z8~MYZI>V2<FwJG&sZUq{&ULt8yL0jvfJ8fCH$w+ZEfgZt)+277$KbAw%?ulgiv~PYFat#gx|3#ZRk?Y{#f0%zfangDQLYPeza5i+bZQtJO5#0V5MdHxDqNTDonVtJJ=h|p8t^!Ev2H3fA>R|u-m?c7*U5qJ6$?`8NJF`zolFG{U2Sv$4aZEJgx2Th*=10ole`v8Dng3w_w=9DcdRaS?5pRz_|LHF5Nb@ZE0)?X-j|Wu_eW7+xM34wx81XmsG;|oN3?Am(pRoxBT~M$-L8U`PLoQO0D&7+x_qL;|p}MOUucoboTzJ>?GZCT8%2t#o|PqsMN!<TegX&=t`p;TP1Q@h2OmGtC(T*?zf>ypz&JAZt`6)#)k97SG!-F?_s>EQ~qcrlpZaNFOybk{=A>Z+J+u0Yr_X@o7tY}aK7rg>>d@yia*Y-DqP0df5mT6Vop4*nFCXKPco87G@wslX)cXsniR_PGA}c7)1{9D|J8grnrtpXF;N+tW(TE3CL)r~=<rSLVgzNIEg@^1UfJtwo)%k9ma|1lsr5*^AYU_`WQ&lS+s2dy#iQm1AM})tR!uMEvwSz|`cnl}3Pxh_D$fQ3=YxX3r6Y6f8r0C162{hgf{qSK@Y;CHM&%J!d=TEQC$Md)_22$+@pCyOv$D)`AOBqafqX3PV{w}QS^l}PKi4M<gwtX9ZEL~4rc<iXC`M~(PoJ_Yh134*Nx!?YoDE-ASfh>9y0@j%+bfmQ>&q%9jnKjvWsN<eV#^ubdhI$VQ+}KcqxGi~wv?5!|6OaxpAu3H5{46rw8>r*$5Eu{X_(Qy?L!rbc*F(6aiBLQgLEksWNw})k?CP@KSVfo?y4qO%D=EX;k+0cWPC2cHesy3ik^wnD*N2UT~`&GeAl|L!MwY{;De1iI;Ptpc?M>xGqe{nOhmdF0hDIq`m$C|EBqPR<2n%5puFI`pw0l5LG0_Apt>I<z~BN5w+q1^5$?J1H~(e7ul8519Hcqyi>HLCs~k(U-g!toe=%UHT1NKZ@Qomj$Mg;Yfu;w6<b<FJvwP*qZavleqz>fd<bOfgdv|RYCH*2@(cw#n-zOdmvB~Swsit(Z{``Bn9S$h>axn2$Dhw(cT4llGfzK#{af~@)(!r?P!7vRDaBw}JkB)W+WFY-}x{X|`me9Pq`m;7iqBM=#*dQ0_A>x98!IHyix8p*KL^7amMNKzCO+5ESC>U5^X%ry~kPp40B&{}pu%Sa-L*S&bA&_qP4IgzugR~)3M|f27VSPO^kMAY&BG)B^;V?Ktja$oL(IvzjAu95rQ5f(5s*i;^OjBi=ue!L?v(PL-ePX`aXsxdsoYr~bXsuEhA<<}FM51gX6v{XqIMl&8ZbO!FG$<}pY+Ry{hC!4o0#StA?FSJOP41L|+=xc6`^S<VKdmhnY7kBfC4AXj$is@4MWIk8N4Ob-Y!^k*J4~7G;FblG(4<9?ELT=p00C9gx>v|zSy$*{SuD(nD3XNAUrV?ZXEi61P-)&5w`gf@?7-fEyTiO84~Op|_h5VvLYBKm$Z|uW4xoSD>{k#=HHo-MBodIt0%2eZkXAVhAe99h(&0drh=M~D45E-kA&UeOMA$+U;wz#^BJ5`qpL6?g1bu)2fo>HscwKDD*4!*Rt6dJ0J~e(~oDyT~eWuaBrZ}Q<NAY?rusEU%5_N^)UoPZgLDBj>rcwccKn(<`B;B^bfrC4D-__T3h|B}K&s(<fY&@QclX0syQa0oDxR4<NxEnYlOma68`!E;bsUCZXW!A)P^0RDe8*kTe!yKk*qEMAxnUro_S#`PA;V?nR++YXF_&g8{*HtieuqaTtIw(-MM3cj)G&l<0AN@hdcyU*AnH+B}pH2k;Tr5Z>J@C{XdOghpq23XkU3}kd5!HuDB$_y$h$fneVqpzq%rVyCFzb3+tDu5=d7xA<IjdDy$JHUZ=AAHxG{IW4kRfAL*wOLvxIDO!v+!S>mo-sF1_nlDX}F)yr&-r|V6H(fQRqn^opCi>EWRdA$K*-s(`e;4wNk>`fz5R!d~0R!f|`gY&hlVUh&@=F$<?ZBZAS2IWXy<gMHmq*4H4jL75CSsa?R2=DOEc|zZnr2BLZuPFuC1KA4|fmnis3NRh9)x=gVcb7SavZPu6!qzm3Jh6lh2;=1)GBUMv5co=)j~`Cyg%;hQC?SXBI)5{-PCh{y4shb2vjoi!Y-DUeciP$*MF$_D8s`95P`O~~<R<0G={<}7Ozh~_Sn<KPBy)2+OB*@9aWVKa4?BW<Wu<6EL&*~h1Z?{;>xWD5D?ea?~cet-Het%R^5a--B@e82kX_tn#~+`cRGkk<X$UK|`aSdA-{2}=@X%V5?ZT?*kuALQdk^q<}1sgc@|+T^QDIJ{R<zh(K{PW}mre(7-5ep5OZfCc^i`tX%{f+nk^FQZ{D5*cy)gGro+@vVGz8Ictd1{<wbeCfCnb7PF7L*jHUp$eN|)dU`0THRW`FIsJrGu(boP^sL{2|hNRyJ?%vs6Af__K~hbBHU%k1Z;wv%y6j9W*XTK2$^=@Mx$kFbkl~SB&IN7%9Lf<WeTQwG9Z0rFUu$|gP^?X;+8d!rj7d{{fy58tPV%jMR{;munW9%M-dIP&oEEGXg)0i1!k#X(DA4>Lek)*yiUb|B9YRuiGyJn$T)*B;)Ar2X<+gvO+@ByrpaVvU|>x5ddRSc$^r{dR%MU!2Mk7TYZ?q^5ltg|&)$SP$+9fVMi;IK?-em^uG_daImFbet9>Yt`_Z&Sv%!0gE{5uADg_G=Bw%2$FrnhY0>%)rA_{2|xA*qk8kO#?O-&S%++e(t>5-yupb&S4#h^b~&c^UZ?`t#N$kv;PhGc7?4oA1`G5)M@&lXvlOJWL%iU$xJZ){i)3qqrm^Uj9AvopX;!k*fnte!Yc(`V8#O_QvW`5dNcs-Q3(#)v_|-Z$gHn^d=gklv@h7t<;P22u-FSG@dH2c=v1?riG2a!cUW%pcsg`dqxgyK!T8!RnHzBulG45dsjYnC^#)=CQO&Yaw?-Rs|8VLKqm$MIL?>lf(nT2sq$?%AXHo^`_0G&#$ib9o@AJm$6?;vrcJw7TO!kXOI2)`z#y0iP9p4@{Ij38hy>TD)0Edd6wDn#}POIz0=>bC%)Mz5$&w)ZKc*F+<l^Lh0w!iUk;mWwf58L5>Fwijj+#%t&v(I(}uAk!pR?fRtPI>Qd%3S6%{r|CR0J-6m%lKYZ24&z_0DOCj2dAq?Er->Q%B+mT{tj=W}4OCCb}unnijRzVIX%0dQ9jum=xBB9>Z|JXw=uQ`WlU5D_M6T|zWC-BHd1Z-l)OuE~eESh5<l5?%&ruDJ#!z&K^4?qU=4U=Q4&0V8yuQNH=Qujl{5$GzOn<#IXF)S9N_Y8y1FDWhj(7Z;bBL@rH!n~c~X>Nfh17H`A|f(5q=fi3uQNIqMG!W2lL<#FtB*JHJ-wM+D&d#N<$WSQ({qYbA?l8W_#H?R~jNgn*+c5kNHj5rii5f{YmFb9T)#(}fZ+hiJ<M@0q-5I#neN%K&HxV0Fp0;t6I*)5s@0049V!$1HW91_SR@^Ca3N|Gdx^gUF9Nt8+u1=KJp8isfZf*EF*am0WE7y!UP0ssJ$uL2<e)`%?nuM9gYEL8GTEEwjZN#!z5g$*A#-EV|#5`r~p3$w|F+y73UYHkv~Xje^3?P;M>qBzkoQg&+M6|rwlLhI3n@iA>Q$SZAE+RD&c_^RLcN}c$rEs`z{wq0i)QL)g|wA#{QdTi)HnstwpO1fkzP?t=T{`~x%K1dA+9rvfbEWFQ6_WPFlG5jXr&s{LfUp7y(m45^quz9!h+9E*l<CRI0aO(r<U=5LD79d55pJo#wSN)%g!DFKL<WId(v{>BZJ!FaxJF?F!clD(+cE>^*RiP>D-3^YI1;)|T-LIL4k)LK%i2O*=&1<jCY1EqQPc$opkw59!UuNG)0*X@Yrz{;vhQQB1?`iNRU?2<$ybu;1HYXeb3{|Ymt9>zC!#A%MAj~|ZFmqsHx(riqW}-5rq1IQ*`d)-$(#oWgBc&S$7nQ!;)&Ew!Fk*2d9OSgp5bhJ(`sA%CTP3I`2S2NQs5CQg3K1bd*Ai#)yq$WeYGbhA4eN`vAuI#Nd%~C?g99WclA}=^>D*d3j!jw{82fZTM4V$Oy!H<{Qbo=<1D~%HGG0X_NtLTLlE*eenVKumSCdIzq?;JM?-pT)(T0W1XZILX=oS*V(e!#2lI0p@NqC6GH8)f4<wXKV6BD!E(@0|5M#KePz^H01h@qS};qej6tRMK21<6rcOeD`lwi(}690UlclUWD7J^_yk*}I`Yx6?Ij2j$=yPJY_Ip|V!_JX&MJUI@2G3E?zDMx`Kkwn{Esh2}6Vc^?Gv536u~aLH$T59I_tQ4y^qy@~|*&{xEftc0})<B%1d6>yTV(m><&K{?YHYe5`==gPyzHDYhIfnpn-b&o1AGaKZ&a@+BcQvv!As(iRntJYa?Ms3DH!ZoAp$B$7g<lLa?cAII{J=@(9l#L@lLDPs)-?hw%f3{|jC;xF*?cu^USyB@)0Wdf6bQlN0Fin8V_ASZ_WFVzE`w!KPXe$H+Vsf*~XruVXxs?<iz6qdC=41JYJiDB)jmv2*=d{qR2+=QGK0L}7i>bX{mM~K05Y@Jkz}e_+N~G(xe59NmJro|+Zu3Esj@GtvlPa}#pDL0EFC|WRzj~7GQsb7z!l%b7_vY(WZyxv;bUjcQtVbl>b(}kiPYp{H+#72%@PLTk&FqKQu_JB54#q8}jXJta9b#Mox?Po$=ew~ky_KrB4<XX|ynTA#bI02SYauzqx@#m?V4P_EiwIzeselo_#bTYu0<AM)IL)S5%p3z7Rd8fyqTDU1_d&LiKIf!exaTl^0G*$J2Uy}(qinY5fycCf9%u{7pq3{``Pr;Wj;I|(Nj?Y|NrV$4p#+zSL3o)^C6ug7t)zUi4PNCRi!Vn4JV9cg+(S;CQ+`IhtILe1;0AOq-u5eS>RgLEKug;N>%W^BQCeVf(^K~LPC5m^noat7I_WE)9kW5ng8mwLkG2~m+xHWWbhskFZ^c(oADWs19T_IV%0Pe}^97*ye*Lzi%;y~$y^SRoqFkVG>LOD=sGy&S26|>;qujRMn@Z*e8nfJIM>idlTnwrm+A&Iv8Yc8c%PcJS&-u*4CI0&vZ&z-SSIMs#xad{*Ho9J%$7%oYwIYh1byF?j?Iinheh(-g1xz2vs-6q)%;DDy)*IuFJl(D2wt+ZqQ-+00<4GQ0EeF$vnmlpDeC!WUxb}|<Cz#%(>~L-CNC{{PlK4{vL_8fefs5SMsdo1pSo%rLFW2D>K5gMos_?j>+`9a`WqNT6hp?SiP5gtDSoT5{7+>X$9~Z{+eO7fx3N$`aCyqM1--S0tLs!8ee^w+-CCNZ;36IaO)xECvzq92ZI?&3!|M(3nF<E*cCdulP|BGpenFHYw=KvxOpLCOyB>$rBuHLD@&l6(XE5NPcA}eO=BrJ+#p>%x`0+x|=C#+m#b6?{-z-;)~DXH7BORddVZJ|<0mDJ6?M`4AjhFO5V&{h0ryw(yPI$vI$r-q76jK%TMmy6%+j|z3<AdRjdTZ15=yk7CWIcx=}lA#8&Z&f*lLRd(N=tNEgL-4sj{=#1(zOGa06_zRY7HzwaKq-a$kf8*iR0(w324!b*K;Zzb&yPcARj-J?hzC$^zT)|YtFXZB<ZT~REAs|FQUp=OZ!u?NIx=BsdJSuw7y!TXsmL40<p7#5=JE5=BjV_)sJF0B<bNExU@=s0*0^6TOcgY7{U)`a!ALYsTzPtzV%EWv3~>z0H(dd8F0?nU-N|xa3wQ~!bR=Vk&2(-L61-{wWK+ivO+MDbZv-!g01=YKK|w5GIO{-k=ve`lkC+Cq8dh6&m8!I7a5RDD&J_mW^bH+Kv~S3_CN|e_udz@C&0jRcBJRuoa8qOOGu5ZT^ZtWPdh(#o4LPHW`Bazhb}E{$<Yr;Y>}yL_eg!MY$|Qo;_G8tS535fLsjHK%^J>(ukYGy)!sQh6`KjZNuA0#PWFob;rOD%7l8q4;LEp&oH1$ul1S3M2)gzX;s|TDm1E`1X3G*Zlc^=IS0yW4Af6M=uOqh2Y<cH}s!s{OkSqW_IE44SZ<afM>D24+=%G_6bbu!(TIon2z-~zJvW=0oN^&CnhYtsf6+%`Ys(QQ=3{S$33;r^NZuJg{Stvey|1H+y^!8|w9lLH?;Yu8>uQgr+S2Akqq2&WEp>TnOTLnG$H3Wxzzuyafot#Ogl@Y}?G`2BAkFNpQcGg6$elZN}9RHv;0!iL9@J)zUu04wEIOGrS0YnY&MzQtSvMTx_#s8LIVbKgZ^!Ogm-<enaDfg8ZS>`wQ~>*Ny{nfA&V6Z-!Lcx_?i)=uGl-IZ`PTl)}}(z_vsU5=f>3Fg56fEf%45`=C48o*yN?3_Qw5b>kr)F_kSG(W`fblxgCWVF-h&U|vYGlAj;=r*vWBIGjz$D>XI{OckoSM_%h;dpI+g*e-xV15-LO5LERi<C@!`wl}u>`GLcu)MgA#CT<|wGM`QWAk9zhFLW@O1t?w9QU>qw;~@_?^g|i31UJsWKUR)JJ4G|s%?SG{t8ODiFG8?a1yLbVp^Rmfje`U#W+?A)eo@WlAE7p)VYSdZPV;U8TIMNnK_=c3B<$s2ou@NxJd2H=u8_QC=Y$o%vl|J_=W{zk+h1?CGdyidKll{J$HF6je<!>Dc2%TvSNK9TzGUZyj7u5qY4HM_PA<c7Sqn<zog+~_0^y8b~b2O_QDy3upvslENvSOA71Y0Gi|Z#>@w%r98(M&31Tw<|41SI*M>)Ur+cuJdpEn=;K^g@;jz6Y9=B}dbcd4(rIv^u5QCtdx{L_tns5=AR$==*nzQD^m_LA_*U@FiC6=2t6#;xvV_SO$+A48~fnl#xua;1dL%YfD6%IRDZ8Ap>T=;$t>C9$Z@n+Kh5OEm*p35_&=#n{Ks@N)Ov~HCnEX#)BqbzN-+KCC}rzsBh_L3H@V(SA(I0&Pb3`lX*98`{OhEN%J;xp-uzCQSu0Q{j`RR)nygtd*g!8lw;^NKH2_7V;yWx%J-8)x-jCFPA(+zNG9sD_~1%o`rs4yTZ?+IbFKD7xKikrPEXBSU7Ot@&2vwl-BxNctYhjKQxYIppMcaerZ<z-5sYir$4zmQLLR7}SbDnRRMNx89`QDk{@b6Yp=Mdc|T~$z=1ZYGR2v_tNc6N^jo4k^MH}`IvmQWGv7JiN*sm`U*fJO>Fjre4~%8rGvp~M4qd2mjP(*xaX8ynay@%1V=akYXc1oqEdG(Y4SiHdgyQjxV6@LCy7R6R$bMtNejXVl4f_a_J}4P<2W5bCslADf3y%~u-L=tRzocy3<Emk8Z@VRY~Tt5C8y{QYvZ<LJs;`BJPPwf%6JgtNJJ4vfb9aHFaoT~M7xlX-T(_R7rR)8q_9e(Np^=4AwSABg}Utf50ifrT-)&hy7Beo&Q#ta?aL|Q@rYolEZ+K@v5a9vm%4qeuN7m#*WnKOF!gA1P;CyY?#;?FCM)lZPWG%Y$~0i`aXV}v0qx>z)rHOHYNUV<a^<mKA*G?(N4zGsLnL*83^dmYZpOBj+(?*oa_j%$23U<tq@3LJ+R43t-EENQERfi?VrV;D24ay7gqA+kejB>|tcG_J<D^i~)<m#{0|d#G$45+U&&Pm`2XwQ^cthnU!r%3LgptUF?M)8r+N!y^kyz4y8@Dc*KoRZr{5`Ub{tH3Fhj$zi7}UUaQb->cSNjT7J!5Wat9iI10VZ|vw4`z9-jyB>o7^c^-pTRZ0l<KSDF6-QE#=rB$F15nfD@R5TV`p8@Br_HS8I_DEAu@TztK2eDV=A9<VO)GCd%L3(SjcxCynC6uL4JG4iUpSP{5CO``2n|m6qCA!*ys8J9p>~k$)>GvIMm`Pt0>Ml*dxFs~#WW+#3SaWR{{kb(D`qfhs){z;iw*&C;uSEDHM$9kl}X2j#5@?|<;usoO$SvDsM=oo@F`Q{PHJDYewi9ymBkmw5B3Ol+nFm0nL-JRm+1frvn(Olz+|(|`vrTw>w#HR~pA#9(8oueqp=&EvYgj5oNGEX3|o0cT`$oCV>3uYfe*IV{wA1YRpPKwaPD-C00O8izAFE=WWU_d`XeLRcKo?UM_*=<D?^`9YGO4yOP(i77}bry6#kQVwOn%4q$2ApQG0349Gk>@iG`zOoAuVp~E|I+nvh2-O(c5tLWPb>;gXxI~aIAVi~ZAuM-DHVA;I4xZ`goVCRaxH8MUUKaQ#)tgXNU2^#7k1K=fmQJ)X3*k+5B9yf9fq~e-;sNjw4C*+$L-v3}{UW^-uIV?0pcBmG!YtG}n8<>c8^}t$-gS}*+02=Jr?jf~M);B|`DAF=*z-$>sqoqCCf^qrQOb0^G5Q8e@|zU`=|MX&igY&7O=U)9k*#zu6H@1~<4}c5U8*}Oq%2j84U{~|rlFY^yj5!j70*E>4*{heeuj#HoNuhFmK}y_zj3prLtKU@X&o4Zi)@wYV+%DK23jR@sd#iq5&$RpSZa(!LJb`0NIN&Hm~G?_ZlwInL?US;->%pqeZ@sdB3X~-I1$m;916L(hUCl32VWRj#y_z!YEE8rRQn)4y7Bn>qfHx*rRI3jj_hU=NVIrpB5ovRIov?iT@1S94?YJVHT#>XZXjKZu~0j5Z-H=Oqc9=Uy+qy#oLsCA&F~5Oa(X~g7#A`7!J`zvr5b!!f?bozyC6Bjbcexr4=Jj?>amkT(+ar6h4F#yILgyl{d+;g#nS8YCRWA{ef{3?VL!bd7zLHiiwDBr9TsKRcFrU3={@SaMuvgWB3NqP*4>7}q((z`){+F0?0=DVqs;B-QZ#!K`_T!`yIa@LaP5LBQ|!V!yl0(IJpd_!5?V$;??A!?G~35%eA{QpeC5#Nc2w2|#DT@M6=5jT|2Xo<SUOT5*0R=QC0i{Y7BBf*D7k82^(;^bhzpU$L6eQ8B6nYTvxE7Zx`ax>>BHUT*N|%9Z~W>h)QXQFEpo_LLm4X{^(e+1E4FWEZkRR1r9$)S;4~CJA~j%W<VHW_uQH&bF|cHQU5zgLkY;M1zW?a&GdVk+C&#-;Ov&=mAj7t#BXCF^@e*W5MZgi|BM(PVZ$t}amzs7(<!LKT(r%{Qp{O^l;MuhJIVdxETHO~scjhJ`q7`}{=0P2kPy`DNWQr38cSiM95Ztgd86uniwD@^Sk?N9;7}(FZ6v4Vb<-#x=v!ID}ZmC=hIzGOuw&S3CA<CRk(#`LMTyA2*Gn-<<_KVdbEii?si0QDMMd=$&ZDiMAn}F&PcxBYsgr*d62B1xq4z*<W^(COQW9(=x4lJ<m%>F3R2HGIJL9bRH9buXnV3P*csk9<l>Wxo>(yJbESW7Q}yw_jGWMaK<5d_8wuWcmJvGB5+%Q5&GFY{$_f`H_JUMC;%HIL3ttAHkMH8MhQT_Tp{C*WO8PGYi!Rd(Xe7EqEhd{E#ifCHnb{cWHCh;1aAt9`!r>QUh5%8n6SpdT+TG=P@ZjpCsXY5E6jnMQoXpA@(Z#jWOHW6@tZRKQdawBsuTI=zt2y8fmRf}<Sje4h?W91B1;WiJ7yDk+9-9Q?AWN^+ulbSPV^9QEX#Eis%6wsrKWXpIqDRBBlm33+q@lIsZ}lLFyvkyx|Se+ZtJtgo<vKH|sOka}Ok3$?1_q4ZJ==1gzt6-Ug6X5pW!_(Bfes;eAJ5cBx4XDR0iTX%El>8}A}3g2eamQmccT(3xt_y-qi(ff_?yMw~~0;E#yDNiNQWexW&hnDMvega=x*7q@0?WZ~k(L)fo(JhDgCJ{DytY5N8eLRi11ov1OWZ*yY8LrQ=YXq4AR_dwHxi4-+ij1ltD=f5(8m2n0v8Gi`_LNGlZD~rBzi=%RE9cJNS8_0jU1ix8(l5&fYzo(SE!aC~PIEhzV)upPwD_HzMC5xfD~QGvdo#lb4vkzrrZyh*2EH-93MDt_m_6Z)2=6}%Wz%Xw*`hm?Y+?`>Ze)`|VIM!BjFNS=1~rbEQd|)a=?Dq-WEfjK!=P_A<T7oBV<V5z$-#b>iXJh?am)v6>CADjgoyRz^<wBL&45kp+%M!H(ragpq4I9*=dqfr#;3_VJ#zWN;dC10rm`<KDP4#(yRNN9-Cw*34PG8o-C-{S?OLA)x<je>*@4|g3?6Gh&l?v9H+ObTz3FD|RXQH*n)JqK>*VOobGuh}OZ~J{pPv0#kUWs}i@`*en+{*28-NQ`aO;VJ&^{tJ{9Zu!80wR023>7jE9O)a;YTSc&C{&@Sv*a&qqL^8ft`nxoUISdEn$y&p<<L8d}a&kGwr^f*6!?g+!TU9JwxF-zcf0fl*4rFM|F7NmWzOznR3zb=RHlEW6k@XhKigK>GpST4v^vd-u^6BsHGChJ*iMzp~|(QdH(|rq%5;Sq^EZp=yKb*dJ{W-8z`M{@ZW5kX{#t5;BzEna;YB?dR|e@Sq)BNs+WhSqAXlW{?DmkB+m2G+N54bL?OINFtn0BF0{_9PbS+9Rc2CZMo5{-O`W^4U!<WPqA=*2WgR?}_5VQDzj**?Xux2eOO3%iqQQv%;mj~wx@uctUt7qsD37uEOAx=xc6L*~4MXF+HPGC1`THmPrT0>>aREsI34f&CCmu3V4nF2**Oe|Qun_eJs<Gc22|*18a`exw3LE^@HDCEgQf4Ch-;WB?RM+?}0_qv>Inudip@P5B7&bB~hre?o#F?z+O9r)C0)cx6-scIxfusqn4IS#olT!e0w}xENc>8Bo*0q`6x-P=M!W4G9E`lbNO!#wMTm@a1MtJRwpl9<4Sl7jE^5chf*&AF%UPFKeBwUy3VU<uz3G*=Z;P%bGEUQ9uXwKDrMyRpGJtfNl8l3L?LeQ~cP;eEoAxJU3<hF=hV$N<p{B&VO2h2#r8ZhDk*<~D3+yXk!z6iXFt<zx3hb95h;TtActDM8j?{n$B-0W=`L5TQClYs;+r~d}Oqb|!3I$|(&nFfhd<HfYF$4XXk3+9>s2*+SHA^)h*d2xK6o^I0g+jwa~4(E=V^YGT+YQ->f0Fj<g8|yy{x$itTv{(!!m?TQs=b31|8}rLpqB#sDF~Hb(S>|Hj#5t*z+=h(X+&gQeOao%a=<#9#MKRV$!vkowL)I%eE|0Xl$@je%CIfn=s3l#s?7mzRF8VUvy_;8VDGTGJb}4fc@8(`K)39kaaw7*rYyCDDp2D2YjLkt?aNJFPv_X3r;h|xeqAx#C6#M{%KH(_Yxi1QlLLW_6!@HEQcQC!<quiure%Anct!Z;A1Z64rE(RbiJ4^03!t-;tAsSQIsqI42y&o0(Z_H%#5N76BZ{pO^aE^`B3#j9aODwv69qQ`@vo$;q$|gmRfdD;+?2d*9K@CNR*-?N85Y!Q0;SuNm;93C%FzbMq9vZ{6tV5hl>GkkVWo|UcGp=No^scFKB$^!YiPO=>5B78d!MJ7?B1~dBxlln6U3-^tYnw2Of(TKT!=n)*19|nNN4;~ELCC~KeW?H=odE%0dw}rYZ?3^p_Dd04qW|-6Q<F-M0lMpP<71Spck`0W_=nFpsydg(EmLwr_i%+y*AFJYv#p#uUqj6g9#byN^0uVhBM}f6LU~K2ZnLbJjW~)5@^(DWZGTZ%CSzX}d!Uj7pCJc((7V|mBgz=SWNk_gbE&z8F~nE2gKx0)J*lgsC9FsHqGc%`iIic=@QLp)LAmsdXsA9TKB|9l5*>8fsB+_F9;lLq``dn;4Fn4MM{OL*QR}UpTq4=n^M3j4DWgmd)5u8_jIAC~p;iwAU*rOOb&j!)D15<$j3>d?_ceY<L%<EVB8;5)Rp_&#fpf&Ykk{9Vfu@mX@S!-5tG7F8rdxw8=^QAT!ZdvH*eH)m_XO38(<9S|L?#zAGPTCt5n*M;3$^;i&Wz<$fqYx~7Ej}*rtb}SIfXqJQr2iD>30xm8px7r!TKVWF(P`8{o#SKFV>g*UG_m<5TrB@>^w~jRK)o+i-Ax@#=!73Fr7p?ZXL4RKjs2#+@>+iZ#mCC^s=KlND8A_wq0@`G2zl+KQVN024&vZb=5+?##q=-z*lO%wNJ==LwkamV^=MEjp+J?u1t=SeEsV+`x|kXFC_W_?M0%_33dB;?v((qLA`7Yap3neel~Cn5wX$tGLEI7U(E?YuN_VlDqm^BsBC>d!Lwu*h(|1&EAMAWx{eN_L|dcF7O^B08<?sv+=a&xrs)|zhN|pX-gGBtw&{-Tm?&fdp>p7;d=)!VdtCh~6c+OTVeN&d*XEeafF)|><U2lW!Rg1`oQe7)j{FzvnKH}PuFhZ6hV)03L&cER$0nqfN_XOTP4NZ(??^axQ#3qudLeB6g%#TmoAe*!Hc*m%*!Xo+A2vOINYMjfKabd${>#7Z{~TLRWO(e~-Z|4{yi_@Umnsgwd%4B$Ge+&=-`L^|aphZpe!tV>O660JqoNk<B>gCGRJ7Ke6eg%>26y1i40zwLe?H8zmiZ3~E-q1pTS7z*><*Tp=Yjm;TFAZ$kVyv!reb+}3ocb|Egm2I%%<%hnvEb`*GqC*J~DknFG1FGNhWp{z9pIL!cH^FZaJ-IDeq`e^;*C2Ax02-R`D7TWVVcM6a-DnK@&_vGyitsRw#g{7|4bC=Q=#~Q<(gJK|0_8m0ZLpo$)h6i%hWKix63_k!gWMDaiOp!d{2S3*dSBD{3BNk{yMS8%POnJX4JvKY`B5$M^A`1V)5toilJBeWd{o4Kodcmd_fiTT+}CJX(%e>%gt`#X$i|;p5g&uTfOjWniqPt0{zKxKqFNOO3XfutX3yn`(G}jQW$9bLaD`Qdz1Vc0m^Dz}CtMJw!}m<$#l8FaI%RO<QwW*jID2s_}o13~$J>xIw_}$*iE+BoM$}AUAGf1E4l@-XcRpG3!Q0q#0t};Fg{!QDEuVpHJ;y_WOHdE)6R8vP{b|Vf?k&z4>=7e>f)jj0}u!B(3~NGK6LhOxv)wKo=7w{P03-ZmcWLF|-CY9DU*Zj3Karx%&HfmAvlQ$KI8X67+Xgaj{*Lp`i5JKtWf8)m9vM4Ab%NV5zxv=9vSK=?}$rAOKGq@EZp{&!*+F87ul$xhXEi%;GAC9I~}1soPU5ig9oohGCN)v}8~jji0gj15q2^SSm}#c`?~%t>^%CBaLV^6G{b*(wlg##;ZIjz&eO*UtJMo!l(}4X89D$7qaN6SPPxGY$+bgsR06<QXBdR5Gos0$L%A*yxKfT8&;*Bl}oMh^&W395riT{`Hc=*`AMzBXCq=xft9`+qmom2WXOjE*pq}~fsl>e4rV5F;K0u#Cy<T9KK&THIB-{8eBS3!$a>d$LWu5ENdi<>-7OUX(%=3KR$|yxMsUMU1&9sgTjT%fJpg{z73J=-Fa%M*RHj7y2MeB20}sq;vv5y*o$>yAjv8J?xu_Smh5j3V@M3wh@Y{%FMxV#qy&+|<o31~3TPof<_<pL9Oxr{-;kiQqgv*OM>5jDSxVB_^X>13!hdNed!Bmj%s04(y-DXSZ(;YEe?WOwA;g)Dg>dZ^AF0`kJp{0v_S~kCs-H#nUJz|IIl|}PR0^XqjTw9#MOMaRvF5~g<Cf;@Akf(FkBrtD#-`0@mAlj@+<V3x{|9d%xy#*9ce#O?GFmT1^=YIm)999-b<Z*GCIj34WvMKm|SX<h@hA<MKWySq1417=?pcbDF%fONWH;{~P)Wkr6I1MlOc06=w%mT!kPa^|7H(y{S%Ll0;;U7HwhaupzfVI4^KfFlA0hYta_@E=*Awb#zC9n5#LVR;WpHqf`B8R^?NQpdi@G>mb#~5$mnZ<4)=GXMN2t-_cnuhDQ&RIg;D8YegoTEQl2xEADqgWA&on8Vq4R*W<&R#2WcUvwx*nxO_R{<yG(jX9uo)pfKXJ^w;dMk&-oCu^YrJk+v2wb?bT7ZQT8DL**Xcz!2)~A3B{K?5Qz@D3PfMs4EV0%2)DgXrRn$j+C;z9Hf5<cU9iy3SKyvan%@N*8mE;uU+n#zdmx=hnyC>m(ft$e{iinq974<~L~`l3@f2W(xCY)zQU3*phpu*;Y=CQcfVi7=lG&*Ro(V)-Z}SU~i!3M8Nk0efMfHm(n7LT2sH?#IWGzm<RR5l~L{NoBq;7m3na5anex{5YEE6J*O4+ZD)NL}^2kS*{<UMV@};SXIPCVK33tCNA9&JA!vBEns2<0STkO2E9SQOt4~M*mdG7+oHOKxT)zU9N5QPX&O1O^DUSWyPz%FRu}(Dn7Pr<?T~9~>U8h%WLJx}u<(%+Sz-4p*zJj1Lgg#n>QB)mq`p|_U^Ok@FBU6zlx4K|f>Y;6;3|59^n{hdz9?4&0WADwarO!5=#^p>LA&#ul@pXW5e?aHPsWX|&fQ)x`d<5uXUDe2_sV%!vM*S0y)Kge*HEhT)~mj*el4+_zTM)5qHDK^+?HSzz`;JiCXFE12dYNzZsx?Bx=^HZqQzG^GR2?o1=fKb+MLtRFQgoV%q^Z#->5B9+>^*w9gaLhoO*oThfDH58z$x62drA#wX#jqXo){RdFL)95{1%kJ}}K!s$%Z|${QppoZq4p-6L_?>XC-j0okpK|9pA1B1G|bI2k5iP#R@$CDyGPL45x+jS1gb(qw0GiJ}_OAf*E2{BRgHBTS7fEpeMC_2}&6&ER@D$_I)RiM0I^a(ghA#t<rH3Ny-Cy5IQUf_C_v`HX1g4R@3yIFoTme%KfTluX7tsrVFUR{d}HFd2xtRx2MHQA_XOyV)XEY}|o3hy=sOJtT(DRR!S965B|KE^em&0({5U%hT~J6}ZHN^6dcx>}Zi=yAn+?&g8mHIlQn9#213Sbv<iG94(@<^twzSl0)BJ1#^-zJLxMN^-H*S$-1tJovgQ#qF}jHqf7)p=7Xdi^lRq6&=+)LaO_gQH}<3tgMo%maHkI%F*#`Kge~fP-U;5HiZOVraMDUxIX%9hu?~lA5O$ixy0SjPNTi22{4Fh1b^TD)%o{=c%N;zgQBBCGINY_Lj9J6upJEeMF#f~}<hhOjz42VdAp8hA6Q3{gw+Jg$RvgE)IAImCpvv$hJV2MfKA?7*_w>=FT#Nsf)@~AshU*%O{K-=01MEVcgqJtrBz3^WJ&I>q^3ZrfEO56UZj#qtdbbbL%c&sDFPtsqMAtV!v1wns{qNe&vbkH~;<>LEPqJKT;8w826C<Xbc0oSTS{p)+g&b|#J~{bN@KAiaqg|o4VT0YlV?2yRh@B(5Q$bh03DTzjh_I?i`;UrBANgtp#o9PA7#`P@buSS<9PKxtsz^a@sViOXB+}TZlUwyl+R-8@?lsS$u#dRM(!U)FN#W8`B~VK3pLjXb;bB+6H|u{|W9JkS@AZK{kgRZjL6HHDL(175C81lzRd@n?*KznPZ1y_N9)hIoU#B!*g;SY{<<OyY{`<yftBCj0B)p_yCn|*;Q9)i}y$}k41m$9L-I=cGntiK9Owg>_x1&0T5UW>mZIik5$6^<0FP?8Sg0Ge4M4m0_sKxs8tbL{cP>_t*<2RE+Z5>GCHzJ6BI7stQ4^&1#u3x!%agn~Q_L|(2GOqs)nD-2$X!ibzTR1Z3L&KA`^eAK4i2t;`Y$gtGNGsCu*U5FK2+1mt-tdR*<3i-?G;NT;{;eTk$hziy6Ela1Y=i<}Jt1oshY^P{A(I0Bb`SSn8#E2e4UfajASr>dn}~i^ly9n>Y$GGMh+g?)4jTWAlKvR8u{%pNt+=U6(?+qI=0Vm><{xU1kOK8<G3Veb&&<D|05s5iTkV{QHQA06Yw-3O#>&*QVcsnqpv%Ds>^llKVr0(pWwDu(lgO<KR}Ofb!vT@l!wklgYO_}g0=qZvlxh0QFcxBE@XU+i&Eq(FpE85sCK=Y=Yj^Yl%d1*MGl@ztLSkSU7i|Cz?&7D=sUrvmT}NLPUV}h#Go-GjUBi%w7>EUrMJFnCYKuMFwhk%zVRB_X+590Tqc+IA&kPRyB@@duAOJp6xP4Y|hUy(I6dqu?9a_U4Si_{t?|MC%B>$S(0vEZ;E9+#^lcyP7oD40OwG(IC6!B$h2O85OrnsY>0mQ7K`|b+~c^Gm+6seqn^a$8MA--@yUi!L=x;4`Sr6g&@bblB9*IloMoQCKaio1llj(V!wDl$sURA=x@j&l}G$;A9PAodk}(;C3JMqM}Y;A$jXQJ|59O3hi^ag~W&A-y?12GwIIF#C6`d6`h5DN7Xq?T%xr>oDx;VFAty>%s?|jup}v*}<hdw|wfgK__@ej6^bA4J>}XXvDDx!h<i#peWP3VDHQo%b`?a*q%am&?xV;uA6^M9Jz?Bc0vDdmV*4_i?)thls%`BDQo&ltf-452|##Ta_yGi#fK!|b@YA~agS&nn`lQ`WlzFwP^+XT)xEh97$YSMDvG#XT<j;NgseNqsIPDRqhS9U9Fq1cQ3|t1Tjd0o>AzUq{mb8S1Ma<i3~2!_x!K0wZ174In2xkh*vIfuze<iiucq=M890*uv$ndmELuCEqrM@Mpv;MI2hBkvM8ntxj*x^`uRcl&E(%0yCcQfvz(nWnzz4pCXxP)YC`pl;ELj=C@m>F@Tg`Ll;YT3%I4PB-i^@vKz_`zI?Bu&)h^Zf1AT6$}bk{0)yQg|*nZ9~QBfm*WF6K#yC~y1Q^Q0(ZTRX~79?uW)he_dx|4nTW9WLAn*!YjSYruayx<){=^^;-t!l?&q&Fxe|u<hmmq&K4*dGL@u1BydeT#KrvxDf@KoDu~N#G7wah?y)3HJ>_dB~0*H4yTJBl8&SF0UdiML6bd;YhckuJ6*7@tkAslO>fa4oeBy?zZIfDX>x9pEwCeP=dB4Hz0`T=D^pRM&0z!$h2lTQEZhQ;@xyK>DkW<er#?^GoPL`AwUgyea4+Rt-cIeIikj%l|CYg;h`r!%@6_h?`rRD??UO6qI3m)2)L9a}VKuRjYPgTpqvHuUEhJc?vCCNZBnqRMJXbbuS15=lT*Be+)6Jj2kLD^GW95s`CTn~xOYkHVoYQl1D|Kd&0tM>x%!9-$G|+n=f<VBg@aN1}-)%zXi;?}c6fe}N0&w|)D#?D$?$D*GHV{8*T8fj2QwbWnv+Cb9P&o!74L_8tp6{PHsUMJ!+Lrl>Z~>RVZvXKZ%9rMJhVi{-q~fKd0E=OzIgSs6*)z`DJNl2)Xoc55pZ<`!fA?nwRxNAo<qrRUQZ>t_R=WWL9sE7-__NWyHRx62GmF|qjSR~Tl)zkwEMOkwN@DU@;B=B}?uHMmIzGT5qnOyvX-yvyu8T0dS|V{K)vfjtRxEbYAE}6k+vf>(3v8oC@jxZDr!lAX5+bp}!1|{yPY6(<KwpDi$7;r3VAVUcfcRw3W)zd66&2I>xf>|F;RkUm;F#RLtrDo2x|;$Fok97iT|$*$KiZ6{N{fJsh>uVxR*g;n5C~6^L8&CF04#zpzj{G|9=+633k!rJu~gQbqp7C1b0imB&OgAC&2Ivq(9#0%nwOTuoJCFdotrHuAI@tBtNnzW&EeOe>sqtuou@rZPx`2SukJb>?msL4Yxgt=z=_Vt50AcDk~nC^rsJSP(Tdg&nq@x&IC%r_9kNd;ndl>yy_)orz|Y`{An^Devmj+I7LP0^MmelNj2&p`YWZ75<qSdnS}0z48vy~$f`kTd$9nufeAX09A{oR(jrEj?XC0+tkAzv<VHUy%6Ymb4X3}Lg1;WbnSD9D(le*UrOC7j7nMJr_LjVK?nAGawU#p%N1>qWV0iQYfvts=^$Iroh*;*v>Ff<Ni9Y-<SwEL$QL14`BO&SR{vl%5!J!z~3M9uanl!Q_$2Z6o=Up5FhyS9s{-4bR!=WT{u99EK6cYR@vTL(_3Z83oBmH0^{20j=jsM_oIIyjHl<I<4RDa~MVxh=#pp0z#m$zx5RS$e`k{Jz=6+0~Fjv{6CP#y;j-fOvW-9Y-{(t~@fvk?p^H5KRc<7q1Nu;@^Y0Z^3Sh#82K}CeTwCOTuMjog}B{o6)?NsE+Fns8_TTl_MdThp(3I8hn2|9@iFU#u=cW$f7>Dugrr3h$5czw*0ST#tx!hN0JH8A^d{fmeIZ<DEXnh0ekvrwpR`AL1lojr+M5h75+|YA<8(hDTp@0?0GNkN(jmm>VH^eUh8-^(+!1l{b*Iv^OFLLnXi`aOj?Y%luEJC7d>7aD>8DMLc+<1mbR2fiAd?#zLSm@ZkJSLm@J{%W9XEVl*Z4I%L0Jh!1lCbXbdd*{R~57X%8V|_CZ3O%pXctB8`l{bVR!_s+hq>QIZcOfOg8sMN+FqC@qp&WGt4^Z)ICB%Jn3@1k)^&LKu7>Q1}e>a)aej6mA1+(9<(uit&1Gbz=drE<zMCohENtD^tXx*#{!k&Y``DC81b^mV&ZKO|7JcQkr6weLpuZJ-t7#H?iw!#n?6rVQA<Di9Ha5<Ky8oz0?6{VPT@m#l8#ECq%~N@`?^r?Pdc8o1au(F_J`rCN(9SUJ^VC(1>4CJo?|lN07g66ZRJsuNlTtt6eM*qN#t77}uCBi&i<O)MGady<AN*lf=l@F&rb_HW@GCX$9NHK;DL=f3B;5pU9nH0sk=?__QA`S|jl}NKn|ogg2&>v5OE6{|J-UzTzK>kS_<Uy3*hSUmyvuO69IWVFpmMgTYB~LQ{J@$6)w;?|(sf`{Bgl>9gK*8Bs`FMhf6Cpr9?L%ZRXDkxWk$OZ62rp`<1!D*RXd4=>VYY7*1CT7ib?NXdRFb?%8Q>L@Sn`LQ(P8vSl#HLKcF)4_E9TuCdJtC5*e;6X*(RR-%ZR8pnUyYzRV{}?RxP=zhI#@><&pb+O8gZ)_w;x{eX8ZNW)Dui`cdpK0se1Xus+#)o0OJ4P@^<_}AOYG~*SJ#rsXfb7%Fm*_UT{Qi9!ws}+&;WRCZ=|%@1Hno`HwxN-RQC612NMUMYF;=CBxq4UGD6z+CLno4BRR-aYa=6m9f|J{ZGS)s8yCL<>caXFl{GvGnE1auRMn6!k5_CdZ)i;2|4?R$(>!a9<Los;e|UfwCrbMC5z5w-fb8+9=jqUtQRWa;C$HzpC(NjEG(ggaZKDspk?gIP9uU!i=sP#f5&ZytDyXt(VxN?Qp^hZ;Cx|l5%db2{7GW0hbR%KA6O6IYg&Om2yOCK9A(n^E8rg-9`JMM7kqzi_xis*G8w71(&;ylFh#|o*h%?HXT$;HEsf8Eyb<r!s&o|1Ja+LWQEnxTQ$CrZoAOI+%Al7y6l5V&8C+XcK(Z0fcqX9%#rIaODB7|L!@c@U<SPqj-<RQVJ>H9mFhkt+WOXefGZ_eK2un_phv@jWAF~=(jVTBul3c?l=n+yDa0el1ZfBd>M*tC>&3dey>>Vw8IAL@7bYdToCkX7*dr<72lAca0g6a+fB*(EIWtS|yTZ@G!k>fh~xbCtW={=p}w{3I5v(pLfP4ivDogu%WxuJRb}coD@JKu~Y&WVj=FRIms&gG5`>0cjdTli@xQAA@%WLy4AtZBQYO%%H9Fk>n9Yak%Fl)(A_H^q51)`k*E;hl_{v4a|4LCG`YdSx)`);S-1$q>5#OxIYhdcnk0fXm`CE&HM*Zo_N}yYro%}CbOy}i&I>E2}#U7*j#Bmky&>PXQIuf8O%t7v%Y({k@Xmq3!o+F>Mu$v>4JMQJ#4JtaiXiC>XFfp4^Bqck%MPp)^NFmA}IdYkN9Mc`~6++6M2}kN{S@IOj`aI98k;m*1Q63iIx1$i!H2{o4yr&vw%&4nAdm&O12U5m7uT@<qst!KqaRk1%g_d`9+j+XZ)W(IDjiMlHC;Z{1dW6xJmuf8SOHBjlpuE-((7o6o_#nP1+>2F_O5vR%i<r&l1b$?ZCg^)Ukv2X@0n%HWdAaFMzo~sa~2M2|pqtCr++qJV4Nr_Ig}n^fnsB%#&BD3o!{eKuWKh6Yvj))+HT}E8mIE$Rt&g9uv@g+B7l3u3{sw52E4$2LpKN4)#$Yxb*4`O34qLgjg(!rpoKVJKm_WX1bsI1~pO+#GuA8K%b^Gtr<w9N-_drgZA!>|IP3D^7QMchenrJ2M`uyC)8(iFN7>6_h><-<HSIC1eexn5xo#g?heBpkNiPFkiEhKR&IVBvz$@8Aj&IEncw??0^Gb0H$MMj*_qQa%AxxYYoidk0n+ZRhppr-g$u*1=H$-e9uonK0iA=E<I+svTX{Yr5M6Ua_7NFYE-&2HCStOb2xDd88|>&>#p>`eIBIZWTMJPpGQk&m>X4;1q}MtJ19gxx5!}OC0hw8(IAf;y<1$uHM1xet%MN%#p(6}<o;NSx+XdDkX{U;`X4K$MzMPZ-k3q@@mJJs~rO(xF1a_E)jepHIx6zKj$U&Z?9HEcP74GAa{h;W1$`<NZ0I2hpczzjW=Y0puaR_Y>Tdi!+di0aMkoQHZNv59WnEAWqT=Xs1%i@;$3CF3!ZtAkM-H*7?|L-?Mx^*zw{nk6LeIc>qGaoUMK|kSAcZbtVY42T$?L}b8+iXkjrXNop<SHNt4uTLtWJo?9O87mzaZ3YY2S<#dU}y9H^rn+}`A*8;BUnY??k-;JqClLBvnuKBKGLPWzeWJ@V~)!w@40+HNpK%$BVyk0A;fiXhA(oLp!NTML83rPX}m6SpWX<U!jjbMLRc%N^L8cLxzE8$MTob)7zprfZ*1^TObVXJ3{CNiF0J=020CS-(qqb7L(cX8g&PMdKel-ha6=M50G^%#pyI1@i<O`6mdzu3)cOaO6R&D<j`KG8(ZEM54-K-u6s?hCIe^Ix;r70g?BOvYqEcjP>)cZ%xp~56e?)<rR*$HS7K(>kvg3BWO=`Yr6Lmge0`tOhRJ{3j(~-Sd8kdH*q<!H9ZDGQ`5S4G0Gesxtdu(rb&9tp-uE4qam39{qBVk`Lgd8yL{}&`j5fP^l_v=f2Ph!KggNPAxw&$>NF9M(6om^aZ%6fHwN?NRFCeL@b*OCt36!HsOk$Si}A8syBI{Yn(9_5SBx32CjNO!vuf>MoV{~ukiai~1NdmW_4;oRtWC3#e3-W{?LqYuqZ92O_w(^kvYGm4%K<$RR0{Z?bg@;&0*TH5f-dK#4Rs|;%b8^}B+*s?qlt=jxyS!us}r&m8TcIeJo>+t)JlO+v6=jtY^H$|fGGy)pLLLk~lA}BPCF~vjYpy-1il>Ap~?gARa)qU=xfwCMlUAn-?jI7I~5Wd3sW)y$H7OieDo@EU3j(?5%Hlh*`R1z$ngciz|L)<g6Z?KlLWHqN|(PwaBY2|-9G)QG%484I^5(**+>N$o+(EN$o4_kV;vEY>6OC;ZiuWgxTh@rhFz1L5&VI5O-!hrnkbiglW!5Bh$QUYRFboz-7aa2O*!UJoFn%^)8RC|!P_2#4?F~t0F98FCa7WWkptQR&&TvH}~fLNYD7dI=4D4ko^Qsi{8-h*Kid>eEuVWSm$^=1rHDhW)oL0HGCRkAg22so?+q4=^;FSmh)q31ioN2$)}39EsPxD2XPc7ypvC1FhL@qz26Q1Zrn6{J#G%jMsi{lRQA3UI`{x5#I-RtYE#!t9G1d-R_9?0LFs)nRBRxe$Ho{##rSx#Tn$;<|8c&S*q_hB!GoWwImeY?i6{hvbN6{G^Na3z9Gg=A+(goR76%mJT=%DP|z=h4Sf;weLmVUUOo_^lQgk#9?7GmP)kHN)B|Nk{6kVCIOwmQF1pZmyVPPV-py&b=a0;t6m`JiP=bM)m?yqlDit%$s=D)AvQrRf6nyI_OC-mpPvDM>bve-Kg;%|hcQ^>8h-7Yy2d$K>0gN>lIB3=N7R~`_=)~0yGU{vX_B$4ij11vCc869Z@uIYMZ?DCD4vL`6RX7lzy~};-~3n^MT>MoTW#5^67%rLerAabF}_DNjp#AG$OJ6edmoc#8}M}yj@fElUuhY0X!#C?>lUF2-MWMZMJ*3`pnz_y@Pb51an3{fKcsb><kWpudbP-O+LLhKNS3_0{K22X<KYr4KLNc<<mfNBN$Ib7u)k;Q9c|)FYZ##aq2ni7x0KzVO>e8sK6NCdsY!_!-_0|VHA^pqgXx)+;uUPG1f<YMzNw;A8VcZWBN|q)y}CTNn<{}`IG9Y_=WVvRplaap0so%m37>+4oKIwN6XxEnBfp_8Gbr*Ql}HCh4F<;Sh~dbBwvPTL`RQ^Xk-E(^9wjoLf;*Bw`jm~3T|Ek7*FHRjEWz}KGH9P_DvXmJq+iCg>Be<X#niCiEHYsP{)0WBi8<48+fW9Mi$$&#uEkY1*N})!kQ%*4|Km(L<=Bv52b1)H%>0yPR>W}))zQoil%(Eau!E{>G(jv)pT`;e-Gq_2PI(3mjy(zq;}C&eVVp{fMxb4?iy}3wS!G}$dtA|`xzO)l==SPt!gh@1@~0<l-O>WD09HA^iOXm}|8-J|s&xI-)UQC(T2Sf}Mn4h)cN2XGRJT(G4Y10->i7!M#WURY5l{Ompx8lq{wD?XOm&8{EX{0cuYjp)v@|Z6j&(SWmVv%~`yH;a380V|G4<4!4F6Wo&wR~$2T?EDrv{}GyLvNpE3t8jT;Ma#mtF*Bz-(x?5RhrUx!g>Y4di1pZ&v;Jt%wJYAm}Q$jK4<7z+qd=z+XYvQH1|~|BXTt&J|ankZF-0fU-dXYJeR$2OCiJh3b34XdV~vd#;Rr>Gf9#T;SCq)GxjVDHXCi-i7zVKD7B3AA8=3(KRfSOcVJ2Vt9zV^_quk4+bbAxVGYI&%f%;?d>YkULn@Ay%<^Y?PYIpO{%@nf@esS!%lkz%Kdho=5-&>UU$P+d)pv-g(>5aUr*;VCa1@{^2tigt{DWGEid5};~OeeAejCAziz-ulV`e^Q6a64tBuq1=~Ng^rdLAhUr6d5!{f@ONR)OB=d~*^gMn-UY!^sHMdrQN|Dy)1pOC+z1g7_E!4_LQUFzw9ExElNmhufC)L4cv&oSRpIak>Ayw6Y>e9Le-fj`VW*uXR6`HIq;;<WQcL-sOGyB!}HxicH==4t-Nt&+WL2*kKdKw3fS4(X^vLLaGybV$Dx#~I=!jO{fFAFmAijLr?GQdHb2S$9RoU=6ojb|6fYNV+en>hEF6IQ&guHnmk(E{%$avrHH9TiuXR!m?}L@I7Fr{v+`kJfg&)djBlA;=7&JOVSP)GE)~0J68IREN+Ma3g{Dg(Jzi$bglW*`@S=ljos54{SE%ZID2P4gn?7IoA0K{JQscV)T2E)eam(M{OMt-?>nwE(Bat!wfmX_W4r`hTfzWyr9Ws+tb&0X687GLxT&!Gl*y6Al((d&lK9WviKCai9=w>C&?dUh=oU>qHJf7M3YWoNrfj0}7!eEZZhIl?K6>3i$1sHb;78F5Lx8wCGXG7&JnIY~4vfYP(2PUAGTaNQy389`B)p?vNf%IubgYb1;UUFhDoCre`4w?1qBRIZ#W8SUkPs{z&%?_n%?j<MzVvC>vKtv7hoSDA<r=n2K11g7(%9*6#<xbaIjoM6HoE0zmyFK-PmaO_i=qva*m+>Fl9XjK;PptZbKah0pGgcCb#WRv6x2-j7@Mf!gR1?-#wl==9~l~)yY+=gVu4z+ODJcXB{+Q%{N;Edl`|cF&}ZyJYnDY;hCLQF#dn`<hdCgWq-v=}wg@a|cvL>$1!6;bme7JU##H=cjY|q`s{5Cc0L0s4jv#GtCTwm5`v@k}^JPX*L#Jql-+=;Nec95yBF5V<vy;JG0a&5okWoIH!4w62Yc=R02OE^l$dmksU8K<u-lB_sA{1JFa>zWznh60Ypi?b{HkgCoIu+v}<5Y(bpex9?PckxcnSwCxCiZ(lYhRnJdjuFLD7x2bMS0Lj*u1}s$(O28PF;RrKkf93%W=_gZNKGarw4M_J_Xd6-v2TI8uO*zL}h(ns^0A9690n9f<-DO1@NaM1AY6R&Pan)r@H9h9&9xDc%iiOm7Ec@Xto<216HbpQH73h_sGupS@#9OL2Dj7dR_IF=P(jqvo2o9FUxl=<2DxVc9mkzL=%Z1KFw8~pn${8<H4xNq6au{oR0KQQIR`GX~`hk1loUYx)nc}RBrzY^or3~yhxdZ-z`~C6D6+q=<^R^0Vo*dO$N+1T6!qX1q2-rwDyd~caa8KP{OYMAJ(i>_bn*oHgcI6yN-UK{zPg=@l!5HQt^*mQ1!oP+5pWjnl#fAWW19CMX^=DLtJy^o2d^`x=v&3C6cVW(~mL@9QP)PqHo}+twI$_+XsuUGZwoiAwO!cpj6w=>8<*Yfq$dW*X&>G2&0!zlDw;vnKQ(PCciDW1SdzREM@7UC@Dg7*pwwip69X&ImSqGV%N}BDkxZD)1g2k;L<D?bOL!oGf>v*Fg22c8zB}Qll+m524eHsl4Nt4yR>gamb@qlyg|NzlBl{sWknM*^Q-QScsNh2@%R%Muc3kp1eKyK{>@uYi16=R7VeE-<KJnxME)IN8=@RT{X5w%cSawYbmYkAtJ!U({Xx%Yas-_6Y(-2xT=9fFlOl}3h`)&9=ZU#Nqc}53Rk3o6v)Lpv#@%a|4U;hZk`@7=d7zSsW@{v2<2*<ez|I~1e6nWP5!yat`L`iR<|Fdsrksq${>rx+iY;W=`oGB`X4$g{cxr-s>fMFaA<VF<$E&^Rl!FfmHiLXa7N2>*&(F1igT0LrV6{QNp_%|AN(--pDOWl3Olm!`Wturq_%_)*trTaOz?q(|_ryXIUb%kM(T)YTbL3wUQVKcCBR#_09#pbC(@h|Oj8G2|g6o`0`db*U$1880Y6iLy_RNO7TX%1H-qZ7(2DdPH(%F6Z_Mjv+{$q&=E@L**s^>?mt_PDt1APj#=_kWd8dh<?A@D(tZwDksSOHkSXT1HPR3_xdAW^<IJukc`(roC`ybMgy`n-*;6PS4}x&u})0?2uak4(WR{<-97S{X0Q0E9ZYHc|g@FKYb!yyk&-V>2ZZni+Lwu~$QFlr0F77K-L-XLfH5&Y#G<qs@QHl*(Y!6aEEuapZ1s0)Kv!TBz(rL`ld%g+g`ct`7))U%AK^1aBK2Pr|cT)yA9v#wKpG83_at10#yM6Vv~5<7T^vswz)shK;QBV5`wsi+4L6)`LTNbV<9K3}XY!RPAE>N7Y;#!qSD?oIx}ye3;XCKkDqaA(dvs{sSXEUIVt?{V5?!k5jO2{eJ<E5iEQvaxQ(s_TL}5DZh_5Dgx~x+^qSKCO`ghMezJLiA|QlXn~RT9TFOJrd$t!Xzg&9`VlIi=}4&yT*6qbd~{4?3ov8(K-E29sU@a`{1AZwlNDI9%^P~aMAnPm0>H0*+B}O*`eW9Nf5T~V(PI^Pc9t_dk&;Z6GDl<_%xB~ogC=Pe8c&*BfQhtBAfO^I;AxAMc00+>6N&T}`gze43+$h)8tr)+w0=j^DX0lX!o~N$Nd~7mIhw;e7@;<2biAP#N`K$RBXoy(`L?MkkRhW|N;V8{dc7Ig#k+?V9~KA%%86oQ7J}%suM2Hj<gs$S1{Ju};v|pPDBUGc6aH7`*l0AmSFe1)->EIA8biTo=%&4RVWf8FYK^ELeY{E?L;-O|doT?322=(ia1Gp{rX8!O?zyOzm_Ptphg*b&+iM6!j8JH81wFL1NdS~0%QEGGkS-}Mscr+2Da$JIJosk_2CJ@Y_>4Z1VI`a4s4E%kXKIg^6PI)lbf~@%PM>UX6UL>m4W0tqp<mD1{VFxmWsl_R!aIx_cRp`q2bWBbGQHDN;R>KHu7?o@tzRY7GarTWe~7=b_G7KM9+;3rK%$x~lNj&-H>rF7Hm5bcuG^DO8xF6*lho#DV%;V{Z{VvN;i}tpw6T{;Ab-a`8OI&(i_(=xa$~ZwT{Y5|t7l@O?h32p3>nm_M1g6*-kS#V<kIH*Veyd(bS`!sG8-pDARNXsVEvmDT^cZ{E6OHj0Yv{}KkN7BbnSQj`MZ(?ztfG@Lv<W7Bo-g;U(6OY*)p}f4$eY3ME#xG)}jns-IVnB4L{8wVdl%$6BQiW%oQgOY=5<p+3nL%jya}4X>a>Tulrl)GKE*1-0jlWqKhpLQI=tKe)SwRBJKgyU}l?CCd!~xOCITXRE<i{u`n4?@#^PSbti8Dn)0+8KEK$zpIMqfhIas_zT6J{=*&CyWh+Rp%-9$Co@5!kX?jKIdjK{(rG=oP87VZH?6N@w#zl(2zlknt)}g&Z<3WG(oWglxKn|At$4lqKPdKc}F1n+tR9eF(MG0}lE)<xQfvHOnDa-+EPT+(9;dmd}F=;Wc>xB-lAZh)7b^6CVE*1c*g#oGaT6U(oCOir(Z^qt(W?&c}zT`M%iy!)inO-g*n9I)|KpHJ1Y4j6lfpNR$dn%6E3u=(xJZIX&SkC5do!zt3PIn4@Bj>BJNn<!08DPZ&QqSxz7MMBwhX58$5HNNj&u<1P=;GLQ%Y169W(h>-HJMw2Jq5XUDr7A`fYbCaIH*Bv+k}r8w?$-SYH0~S)Cu#{16&nMB9=<xGmq6}`z8jz()C-q2cjO;DzbsY9|neT#*x6Za2hd*S6Cwct1(p59Wny|y|`S3P(&ig)xiAn0Nf&3-i=ZkUu!9O(vyb67z=`6*1AETjsE}cg7ig5kdzU;3CNR^wvNnyq~!2CAX^N(|Hm>YNllkB%0>tRTX8oRaj=iGMavXYC%qB(&3v<kb0~7hy}rC2!U5C<NIxLvk^u)`AFjp85=IErrdzJE>SUqlRM4Ki_e(HiNEjJ}(!47WISFRMCs7^?NA{=;eg(IipL6ZN9(V5zcAQ&(1OOw<yi>x(Gx-;@nwUu<g4}3_8bsXVH&P%iF<|}qFfYxd@NT0%c7(kv)QTKewmeCTpRbu!b3q}KO5lh0m6CUrFF~!m0Hxm{yy1ZU@gt;q<1IS5$ysFS3rbPeqz7pD15-7ViLZ+sCG2pzEiReW?nS&TJRDAwN>`cfXCb<%Es`i=VN}GG!qWgIUI1dvOfEwa7kl%FqABNo=s_gK74`m2`qHd!H$vVbHqCJGo0i`pP)R-Y9insjS|9U=fwBzc&@om>CwJd)topuxp<iNfNqY~J<Q^9Yqt-~MCB4gB^i}n6YMHvm6}k0&ZP|B*2N&gGDs@#Va-a$xL^uvIq`nvvX?>PeWNzZ)ugcP+aWLJ|J19l)1`nSj#k)ujO*}3k6_-hwL0Ca~W-DXTD?-wz7!{)}c_<tn%z@*VpMLX~l&Ww>aWBr!#yV{XX}qmr7W(sVL;O+%uyp}CK<AJ`^j%pr9}2R6z|;LI<$3W$kp;h&U#~y<1~+xMn;{astP8urQ-D8~U~3_vsnl5lW#!DUk;LAmzieyQdd#nM%8y!FG3`n81NVg<*`S*%HThtE!1bkCJvH=YPC{|b@gp&COfSd79W5fEHYKv#OBv*94P^?|L56Bv!kSW1&qU7<S4*9TuhTz6u_to3($8@RKGVEw>a_pyFG49XF}LAsSli4BI)Jt{fc2TbW+-dxC>e5JNhQ5Y4LSkES*46wH37I&QbI^Xh9yUFdQAfD$ef=`o*g(U6#tx43TBQ>&LwE6bzjtDME6u?afw$YvL-NE&48Y6c#~PHre@(#;C5w@9Iwf2hL1PT4Zu0Ps;Tx~8<MF)$TWePPW@DG^0~M~CX8FQll47Q{=B$>4T_!i>ittp(0+0ro1VpeRE_NY$WE2b*-3kQ!tv{IJ=d4!`UxnKfnQ_clP1(b0a3A9XGcqQsAwh+R-L^ygz59RJ4UC&oPwpMq)qGSY*`3n_t^r!R#PgtJ0dW3MXVLr3rH^lVVf>vY)=?`AiMj5zPCm4CtNkrBg!({8Y&%-zRh`ViVVSk{>Nf0*42u>u?ayE%e^}{b*wqF?Li7}F#_Wno{g{xQj3*7Awgz4oOLM!q@UtS_MN*|`(US$a3H1Y4qZVX`P!t)2Ts(-8_=;QOECKdp_hB>%o@D0iqvFQnfh(;#oAjwluRX!hlsveCi2E?!!;KYhv}g_-Ue+om|>ycu0$=i!gH{tsU1zHPYET|pzVgb`pacE>SC#BOXnXuH>M}}RQOcOFp%IY2_Or5l>tvymC+MO5iBm=%M4HaUF->=B?AgIDI4Yd2-4{oxMXLbl2n~ySD<w5N6s+lqXnTE(#M#Xd)V3TW0<ac50?`Y#79jCZ57llYK-zKs6|)z*|<UGqOJLnn9OH02#CkK!>r7sQduKv!dZ0tgjdeD30#QaG2Ky7*cp)*Dr$>v6j4-Pt!VgtNd>EkjBIgf5GBlAJR=p$z*kToA+pbEhFKt5u^roLfpRsEd|en{(ZUcVFp$}hJ?{#Z5#SENwMKDC1FeA_`^Z#z9&5@Y`VJ)qE@<J*`KJ8q9rCVF7Z_G*>`v>w7rJDE16ui6`5cIBe}V8Vp^`R>qo)F0j#=Xzlv`s%f{=C5f4Im(>hZsT2HI<tU)I(Lz^^|nCvD89D!p|_T%}oYNFW>>s@#dpy<g9EtO~^35c!cgX%)!&Sp^c)hVcS9U3lL{_rIVTOQ(}UV&bu5ljgDh-(LlyOAl|ZBv{6APk-)YjsvEFx&m2Ku4fu#?<PE#mW#I<oP>A~Ij(7Bdi%4A|LdrTJk;4kdC#=WBrzTlDCBSaTrXI^%Q>^@TI2_(Pnt6JKU|ZkHwuyFv{8u0>%mqceWZo63Wku7%)nuSg{hr`2mofIm$oK7grfM9+NS3#pJ-tyGd(mH2o5pHH0Fjm{xX8Q!6g4Lj5`w4@@X%Q-U^xxWxvT8seB<mSg9hap>RKag}QH54=eMEMc)=&@Tl(%vqc$YQC^@*57m`eFHP@Sk!#U4<?_s5G2BMxM8y?_sUydnggPhK)MzExFRitHcSjES#l61i?>V8(<%7_bT^oXrb#kF#NnWyYiQ!Sc-?5Mh1ZRGq16eW+m*^6NqD^T0LwKQt!{U$TN5}q-N+!fegpI=BrFjC+&{Q8F)(_$TP;qcliRX`|^pY?rNeM%Ldp0&2kRYc?$cy#L>&<-0S#FEnBPa~G^p1rgy_HJoj@=9j78+ad&=}%C%iA@RFEcYmLh6Cf&v&|g0v%p7B&N+D09Ee;W_E3pb>OkE%RY9sjatT=#^gYTDSy5iv9bJh0BKen9*Iowb1Jp2pS8>)gYfjwP;$nggmM?&6e>nYGq-XnzJBtVN~WB@=Ao2ViJk@Wid@DNq@fgj6asiz`KJRs2i|x5)25s06KxVOe7PQd6K3uxXm`9?Aexu{n#_wF<l+p}d?_WTJYn-DYx&#<083uWp$f$`8x0l(J=v<dbxp6%d1<XXTFgrmG}D~oS%ffBRz6gJdH~}_<x98;a}3w_IoqK5LWPVDG!@E|weM9|X!#$i1jAYwE&Ewbp9AVhjqoA@v}OY%uZYDga{##~yI3FBK*7p8xKlHOoD{Zk=`QyzI_+%4rEQoVGXmbe*g)hewds)A^MPBa*U^qSm<*?)zjfA&v+tAi>2kEP<tl=(T|+v+vf)HSDInf2m!t^#<23H_3pEWyHx)_kHxa{(*JamQwy5XLMu<cG<%^v7PeX<W<AWJW+aoqT=WQJp{!!ej-hcC7xcRD7os6g$*<r=ylrScPP@|HZ3I;^wBPMd#q$hpnq%0Zn=ONmZ=NS~xSa_pNNUlMSkn|Xw>F4aYuxx=LK@q+&4d^FenLJ??5xC*^X5)c;iEf2fDA6lQ%2o-ml)k%UW1$x2P^+lJ4fKVm<ve9_G{TS&GjuH@^txC+m1Wh%)MUVK6MzsP#a0RXBc}RnCn5+ZEWo3e+zO!UW=FWHs{oM)UZM7JP{*r@(~Vpv7T>H|y37gJ6i~mYE}%u!*xQAT`nPiJ45_(Uz|bz?kZTgXDd1<|bEdCP9>pLb-__>SYOC4_a=7G+6QUT}hp9W!$6{IwKY~Rsr*vWTTJa&F^urhzqX|o^11wePs*a@ATB1B9G-d{)3+zGEf*bY+vKZS@5^#=XdrcW4GliuA(J56?WAjy|j4GVU$!N9)=iqV`BFZ(DGz!nyBUy@7WZSLBOQloLM;30xG$<7$4O(DEIi;?F765iEYaVzBB-ZW8<FI3^$jU)fjY}X__U%26X|E4KP!&dyiJwaFxPXuixg6+68$u4FMJ@HwSaXc0MP^BLlaYba5){dV{PBl*avOSuZ^VIdMCdTP1QWt8Lla-%dSJ}rDw)t_2nnJnMaI9mnWDJ}ngXSG{4aoh0`6KU8|Rd4bp6=~%$Gm<L*d7Ip|{JlQ=SENiiPc#VE?qcrd7`i@S<*^D7f{^qDtCM>@_ikBQi7;w!BlSNTnEsQahMi0&plKP&<UDC;Xd+V&)8SZcP;`kgr8eB<-`y54TC~)bF9NFz1JXsBF#5l11M7`7Y7}7l&G{OnLl)oChJHn`GlZ1fkB%BSvSUT?%JB!rS#~(l0bFvuiD~WBMgx5(<XNjIXcS2<3*cu8lz)wNn|}7hB2X1z?u<DWHb|LcP{<Z@f4IUg8B%C^NVPwyfIP#q-dnmW-i;;8m$Pb$^FZXmo02MB`{h`T7*W?pXxyA=7HZgjVb6IkR~wtL7uydVyASi659mx1?A1!x4%9KpAik9^CO5uz_0<-v6h-4~Y;wuVGGXW$5JNLS7GWpH(VO1JP|i{va+K+5oGoKr7xEV285!Ggh9^6s43R0{$Em1ry7*192Q#5nPjiLMfCF4k=!#1bH)uy3@#)@*Ml{7?yr~QX-9E2gH)zmmUtMbx38aZ>|;_&z}aK?GsfsRfoPH&3^p>CxoK%5bnzoPFaZs*huTG)Byfiziv>xLJZ6Qf~uI6O%Pan4vJb}{<3!HJTbZHOR~@t6s08%<nj8tN{I|Ngup0WnE^(OVxx(FyztTQ&!Ci6VH9<SQ&_thhi*pqBKvUeZs87ErcBi@A~kJd1*24g?DpbjSA@PzAjPAMfP@;OMluEUU_!MBGq@x0@ydCex^;s4{-_}|XLUdm++6gP(G&7UxrKreOA#w-5ViKqwZ|3cV{c&PGJWjyEt3kh2B2;i9-89*4a3!rB^t}0f~^$v_)DvZ|2fV*Tfn28n&mHW?{XXtfA>pa2r0y*Z^H=P04u@3UgssPAfsP)h0H{sc`cqG+NYBY;0)OLjDSsNqLkZhBg4X_OHGhHCI^whmoC0wk|m<?b_5hv$V9K))W_mDqRR8>xS&lF&eN;PFxeI?k{r2y5*Vq5A!|5N43P5o*9=SD{jcs~u>ZMN=lO6ztl@=#Njgm#4E&p8zEDq*jbQb;PuL$r|4u<_PH1)^_<50aoCuf5%Uh3|gLW#pAK2nn`$K<iIC~`=&ai~Z%2RDz@qR_2b8ZC{lEB}S4Bl^b=@nAe6oKJA=Wh@oq4pc(;p;@j^E}kSz(YDr2G#U49N~0BiP(relVfbRoo}upD@)Bxb;7bILAu(s`t1g4@AtgBgJ*oENG*4n*hWqfFW1;zvsq&XR1%98%#<im)#$<QuSPKlJq7XLp@gQDKeCoJhv$>@Y|bNZ+LA^S_PS}ZKoDf9eU)<W{}q+f?ul}FW`WK$&0wnyI}+}Zrh^suQL!(3Kr6=AG5?>r#Y$KN=`dhRc?3@^zW_j>Z|m-w;GJ-=^bH7%u(%ej0#V9^QZ(v`>u)_rPM@6#fZB6P^Wdx!gg|Pe0aP&&4=4z9egulQ*;1guQ$*?AKNPY#v~?Q~@Lx)CJZJrY1(_LQAZ(Tt!<2?h9f=b}kG9NIgx(YqId^FRur^UIujva@<=Jt2U1)`2CsKFmNw-IQOr6jeB?cDs%?I;sHu~wrpj|7*1QZ&B?Bu(Mj(PkUPt7mPJ5sN00ZsTuqmlO18mX>vZ}G1aWDQAme_yRRi;V|?F=Q2nxl-Zn(Rf_XM@<7w9Lv;Nx~)|$CqovVoK*5!K(~^@N`Q?sUD^D`hg_yIkYh`joPevoKp(M)su!M})uPk=q5^cU=H=@kq+}A6s=zcp#OtQDbrX#sGxtk|@4CsQo-KUi^VmQp9`o)S2k$<8bWZoY*TDy=xgxw!)!TUk5sJYPxT}NV%PINq2nGY*se)ix!!mxO)Zp)b&RnFGB%~j5EWvE!g6eQyA+akrErh}%dlS7ro~W5#;FZ8b@DX7XcR*j`(S!#QB20Y2NM^=2hLw6f0@^9(i8!87hYj<9eV$D=F>!6vZabc!TVc&YopS{nT?E`<6H!r%hFLjBqB@nhJTr3$sQA&l?N;gwE%YdTFR=2tJ_z&<3Hse>1CfxTBQnKTpl@+v&K+nu^$MD7xn_HPt_iGegc{G%E_qSj$}?F3kSK`X`Crsj{{$Z=Ty;`+1Q7>A7Uct^`89<c&7Axm^H7U9F}#~1jR+O|^yjC67*4ndDDmqcQ-;E2%AFFOuZ^%Itx4(4wp+AHZ&~qq0{RnRBXa{mMwSuao&sN&eL)HV!YN%FQXp`b^~3>P`f_TNnZJWTZQ04czp{><m%lRKJ^~x*e)gNcxYw-k$^C)Tf~Y{MC=}oq)sugV_}2_z#}4wz9Rj?tXTK&gohJA1v*l$VwNLW9sq0c%)GFe|MDz%pWZ%HJNBRtS+FsynvfZ0^2v0_Of#O1;!^InRWNBDOmzDwOv@3OYS$$t6G!b0hfTd(Zp^^FfMz))M`R%9tz-bKYO?Yd~BPP>)Bq&itT?E#^Fw5-HTo{}~!I!d>p<QlX3C@KKK2|Kgq5%UtIkq)MJ9NTX;oAxr?7sgIRhF~*nhe>sFnh6VQm9w43K<U?XR$UMK<+ORKwlKg)~mrSB5~9pA6LDc!Jqa0K5j>B13$;yC}DF%=o8P$5Yg$H;tz_6s3Kj&?{O@LK>O_QE-iv($=)!ZMjRS=`T_h%aRcwY-HUxNc%F%6*`8M+e86VJD9pZun()kG01wu^?KC>gHY`PA9!*9$jS##amriPs02DgKOm;Hhi`=QKhS$*MQ|Hk3GQZ96xHIDs!*MpEGfa@optoz3UMG0L!WvF>mxup{wEiY?Ah)AK*o?4jIAz6w>hM(&c{o*W>Aw<nWgwnxTU%!25@)h4Qw`%$>cf1KF)5)e8f%7yTJX;hKK4`uucE&Ht#%AsaAdq>kAIOaX^ql-bm%aDJXwQ~c~yJwcKh6*)9O5_oXQ3yUz`TOgJdDJGdN)L9{F1bNa?FjAb~y}%z=$`F<;4R3o5iGN`n;cR?G`LhdEA@655dmyFr@jYLQX5QM56XR!zmhn5gF={-VuUTiHesTVqtcxz)$8eLpm2qGZe>k5kQc!<S{}tEJ&?^CO;2WXywYXIQ~)#<B<oU%5Ru*#to{L4wySU7rmDaTJ5_YrD}UVft>!hr0=^JT^8-9WZy$T3rVW6KZ6GX=5Q(XalJGUu<73{R-#gRn91u3y?($A-p5k2a0JpRU7+R-yO>Y9W%>d*vV2<+3-gH$h<cUQ$-%~lVbO%k7L7s9Y?ja13)TU-SyXF2V@qVu&4Tu-7xZm0tl>2&TNK|vjp8yo=ty1fEZ#rAGGN09T&HAK?=3?o2Jf8R0OnqPI7K@x2q7jt`%uFvoM%k@Il&Lj#=JSf4~PwovR#(#=7*H2_l>(?h#@v?_>TtPsQ!^hg?~$cWRbckyD|>8YRTs-X0&8#J`E&Z+>vp2Heh9jE$73Ag>-$5LxeW)MaD(s1iGJLZd%3;nUmP3V;Cnb0wvE4#id|Efg&A{WEicD&;GF0L<2GHwn69^Wg{mb%IZrU@9;|k^oth3b#v2AmdDiJkJV>Eaa`V#Vh(_4}FiBap<SG)kyfy*z^IrL8fzK&FSJ2m2nSpEIiyKk8suO-V9^WbX{iPo*4$5)&Va_f#5?);*hvK1rKd~D}cUdESI&jcM@TT;Nd$?Jt}bNHg^)qKHQD?(T5nzLqDrsO%t;3mtamrf)-UR6CPOjcsvj#qK9$aAd6SIw_S-_1Yk5FbXHaU7pY%)Z4_SS^?$gW22@yp;{d=9(ac`Rpjy6(23Kz8&HrU0R$w#Sqe3Zlf_>`b6bm~1fS26F)_}pAh|?<2|2C(Yn=me0JGgK&?IOW9c-4}xAP@m`6ZSWEVQZZ;u$J?sEt&kai}g*5?qA|Ya6vp8ywtV_5Appa&$>YHx&spB{Bf>bIafQ$Dz2fWj-Yj-Bm0*BkWVzM&`c2##yIIz>r_x{9Mx@LRw43bbQgv-L&7EMmLd;N!Kk3o<%&m7)Wz6v4nWRUHNgcr84&w-b^S5*U8qo=jI@GSNklV;c7V~ivtt}Qbimin?1ZTZ7R+8K%>b4xCp+~4l%V53gY4P`L)Yp8tObHx!Z(#T|7NCQPpqd*JJO6e?zZx~g~kP?WJyi87}F0z4q1w{vc4Vq)x~?$Emcdp3*>+odzBL0)5&tP;451aE}TCX193ld(ybT^ewv9hDDba;;fU$Ssx^ZU+$e$ukQ%rpvP7kyFv<Ag>XEbhtL$HbbtSTn#2dODvHu$5`bvZ%4=sKRjF%zp;wp2gqx~qxbpZKzWQpEDk8O&4lUDDg<NH8^hGovG+6f+wZ0r#d>SvrdCcMd$pA<f5fRVv`#NQtiQTO6WkkCX<*DhmzfcDjxXL~L$5II4PS6w|BSzzN9tF;f(?ZpSD09ZKpgz1(|?1;D8<NZj1nAxJ>%V*4aM>J3`JMOU=K}w>mJ!ugNxa6yudai1HI@WWG?41iJZ2*9<t()a-42el^siHzV4lT!F)3D+Ied0=;URvOqug22G-jDLOEfmhjY0CagP<!$`TYGb!SzfO81};#{#ow9zqf+HF>K($%u>d3@QQ^)ah0L_Wpv9k#z9>vR3spj9V)*w6bSk}IZBs3g9^oRp_Ti*w;#JpIn-xKYPUEOdq;!K#BizPT8+*oVZlZH8@a$5ds67%kx%IvPR=&w_kBF#70-A0`RvXij@6~t%xGriMQ8cZnrLj1zaM4W}yf)pOYvEBmBn4^KcH17>d(Clx@{&+ZN7RM#(@~bYm-9DB@R<Nkh(1-@fd*Wz@ZcII7TDq4j{!0Tc~{dzr_t|nmxHbNZy6kN83c~kY(YS|(2dJu`m5+?Ub@xgB8Rk&CILzer4ph%7CK>>Sj^;El<l}fF05lQss&t?P{{5uG>`3OGo28}vX@PncbGC7v+U`~4{T{D;sl_xAoLNs>H5^1o8e>ZcFSjkT`=_7;lM78^2@*gHj4D^UxXrc?ZMtz(Is9(`s@CaC@Q86@`><flaXL|As|B{mjg71Y$!A&-9Y333X(cu78(>UGdJ-f^c^?{du6?d`PlH({KeVu|5|yFUgHQ4g;SYNr7%YK2=MaPK@<rA2K#;+_Kkex0l#g5By8R`gRZCGrkJqT+SLqT&qOYwFcv9Y0HB5{1f_vBH5&|Sp949zr=i;A5vx5NzRFhwgG87OXa#ss#LO@dl7xl0k<S~jUl((1qE2VqBzs{$_6}5hSo0Ar>08}Q7hN66`Hg6GOGAFhW8A;?`(WQD&jt>fahG>py6cvthY9;hZ-<L*4mj5}cAhz+7^@J3xqt-PI-Nr<#IbV@tEXl@Ma!Pz;A$guYGwq9t=@bPi<q(hf6<%9q*RQFacLbPH_bU(qZJ);sOMjYBzM9`7U{Lw|7dUv{xOjPzP0--!{36GR*@c4#uHwwox6V+TP84kG86b!j9aB|+B=}(dTqZ4gWe#}93({!Ic!^M*?)D({srr1L^G~y6G6ay5fA||r6|oydVfaRykVefax57>tU96yz!ZmuJoPB#q0}MR^FbOZZ+!P4XS<03WiSw=cw&fXqOdk{h8WY(_O85>dbzHp>5FIhrK8rjQ~LdTad~r$A+3&Z(HeWx1=|xxSz({dz2BI&lt=GMq4(&JT&?mjQs`0a3sad0=By&ya8@itP2jQiKi-RxbPg@uK%B^g7RISs=eU8a9R}A5s3A5FR25ejl}z*9Kc$LCbhdPNp{~DA%RjyjB?hE$Bws)HbegM+G8p-i1RAnsSEYZf041zg8v+IGNC^27O!yKSUpGyJ*K5s3Wkje@klRoa@ts<A0LHI`qPQXo3ht39tcBwB6oELPEKyC^-JCVS_5*USWxNYJ3Z}L8eRu{gXeMyiDIqK4!&%1RikJ<Ku@Ki9Q^J;^#wRM->JG`6%$P4_Cv5%*8c|W&%={Au7RZaPG0I$!;Zznpu9H%Qb0V<`L+ofVvlW?<?6|(Y0u$NpYY(OtJ2FBEV_F+g_5p$fL;`!0dc*+T{#)Z71I>XE!~<7KBc_7vLC*|87#>>n5SLU@^C%a*WaO)IaZC!^I53knik_3kWQOdDTrD7*8m_ejFevhEtA|;sT$|+KdW0-6_B57hjd2pt`R;_>VGTzp3A_73JBfLjlMlA?@t6Vl(2;_>+t0&!ar~qSw2;675v)J!^Tc*meP`F4gb>%X>+!qW<W6#JW(ByKVFh%g`*1B9%ZVxOMo)4Z8H*N*1CmE*%AMbHY%_9a>v!2`bpv7XojZK?J1nrv_cYhYNf^`ZkCw#d`#n(P376W(s4rm!TUwOSanVyHG5<0cwL0n<6WWO|0zymOuyzgw4Cp4QI&IK*%CELUre~mM*@ji`-?9VojmCujws`dl$4u--6?l2aZjcq4p(5w@h@~vX)x|)H{SwNfH0k}XKxBLP5$jf%4P?O--#4uV-v1do{?SMy&xXSwK1~=9SlyFBoIH5I@(dY7?VA{oakB;cn;S$7DS3(J6WeV;kOSi%0U$g>kOvD<eVsBUHwch`ZR-ovDiJ*t<XeEUF`Nq<+Br@M0%yvX*3M?eBcU}oy=D0Iu|g&tuqd0O5)p1!0y&k_<U*(LRg>0KF_0=k{sIGNvg%5i_=-mbY+bktxFG`qS{6v1X7nQP5JvBRfMM2fC1M}CmW?8n?C00r1fXrb{>&*rhLqCjR3qr@C;H`$8{G~HG^A$eCzcb`a2M{4W-2RMhxx7kGVTiG9<D7HV6nP0Elh%W^V|hV{b!(3uf~Oj2$BVYShz?Wp;)QGsE!u=z5aWXREZ3Bk)Bg>{N?vXZ@-`;QI-xbb-GXpSGR401Ki=^Z0skZ!X$6q^cSA5!$P&3Xjy<ZvpUz&v^<@vK~*)^(ewkhIbbc>1SaGP?g<jm`tB)K5U`hP@+5G@XBn*=dQ++7JwnK|>DSg8J=){uK9mMl^)e0<Zo(^IAe3~tm4O#nMm<mjYdx8#2$b22CLhh!@kHHq#^JqR%Fqzz3nv(o0);hpc{2%h!h_~Oq}NVs!R1&z_y5@JNiL8xN&dy33#xdx8W&BY&zSqRv#_NC9WnaQ+XGx=h)<?XRLAr2^Z=1?0RngC#B>%kte7>+*hIGO{5A-}0Dv=uru|n$HX5<FrXzvu{mPX`lSlb|m)c&r_f{wAVA0$ydscalx#V_2u2-0}vbN-$ivikmlLxa4xC6CKU=aqk13>?hNJ<sB!UI^CS_!BkWeD{B<8`KXBA7EXi!j@o*ghH9A%0sA!1B)}6l?RYt_^MXDGbQ|ieCNBK^X65XSTv8c-=k+DmTqV%Ciim={DsGwaYa8bF7PJWav5o=VtVy)C_9-&v4zas#Qia8z!8wCpqacM!Ul_g*V}1Hm^QZU*k4FzsLr8mh@8td#nkd3^|^u9(ov7+Pa6m)oEw$pplE>y`grc<e4=Km74P%X>u<-QRL+Jy#$lV1d;dBFHe#(gmfW6P3GCi;Z7hi0CK4=-7)c9L;m%79tjK9ea!Fa=9BtBDKXF+PKOb+{Uc=&`Q>%qu3v0FWneZ!yh6|A3}7D4I09VK&-;L?ns%45mC5d$$nu54TlMk!czWUV?%4#r?!e<u3v&#(?dl_#ADX#+w-sY?<qsXcl5l{w2Xx<Jvx>;M=eo(OT#ByGD{C9=`_rEEPrG(L(F0^1@XcZfnmo>*gQ~E@bd^y@Hzw&+)TI1y>i!e}cqr>XfhjeyC^a`gw|I-*=-%O$=Ed$(uI2?<gllaei=SHJSRcyg<eu4vo5c9vSHq2X80`eF*~`3D_|Qr5kFbG&I%sbk!kh1UeVC8HUU-th(5%<aygu?nu66SS?vpu?VvrTvEv$_j7wCQ}e2L60Ls0L<pPPgc6{$B>Pl9-`jGoS7J8KE74mL*Le#Qih!HXDoQ{B?0=gPS!Dnm^HMSg=+EONG@6{U7$Ku9EpzAWKz{C-B`@F`kZbZZ;6h|u$YZrpU}X9y*-HNCD|I%Si9TF|4rf6@Qp&wCk*2Ntef#S=_mj;I}qpZ^U4FLk*c=AP-#=-^=AfB1R$e08k_DfyKyY8LQ*I0!}V1P>A{2@SHT`oJplFILCo(nqb$Q_;WqI(~_}Ak~tYlM#~bV}^bqJRt0rMU094Kiymzo=YY^D}K-e6mZqFg>~2W2NJpqZJ`cd)sWXOpt>?-#hNCFFIZtU$%HK8CX@$azckQRUFR$&U*eG9>RUHZH9V-Q(eTNDAT{#8QKm%x=5TtC%CU!W@p)Idq)=X2e5_KiKn);dyoboFmLUDw)3Ygd)-hO`j8NhSfommmrc;cViRD{#p8i4PlM%r!2V0SmM|XR-Lku<hL;uKMOSFd*@7`N0+@<NWDZP>1Gs4DTRR^ruXp686687F2t!NtnT42Gy$hksCt39bCJBctGsuek1L>X3d?)Mo3nZQ9EVm}K7B4#S2+%3&nqX_z*8)rEAwr4NbPifL)l}0*}`XUf~bbG=T-mnvv&=*NDg5#4RiBBy+!*2vbJu|@*rw}gs|0SQuj#ZoY$3T9?IHnhm(^Ur~zA*yoWQz?V+R1zZe4*~gD+@t9P8Ed`Y0(cr!!DJs-+df&k_emaVo`>i`ay{=CdCo>43;Dx`EvzCA_UpAHs-$XGT^#y`w9fZR`4>rcddmq1y<vG92@|$i_?4C-s@;R3x@e&b2ddI2eZ+Gy&Qr9w-Jyq7NtH$no?f{q9`YB2N32zdEH5ZL$MEie;W=BawL}_CK1E(0O%*9hycug!BU{{Y26?KXc7Z=r$DX-YunMG1IY`D4kkH<(z-hWCG2#GE5f62dPY0X-5voZC_y1DaLR>frNG~>)LU}HTvH^nqI{DpFd9od>T2}fWA>5w{5L=fCkl@Z5Kz}&(Kykd;M}G!Jq4HO)L(|R$`rMD)$#WbKX8~B3UlB`He=Is>H8-*2{U#Y#`5F>0|S68>3(E$G4dhg6*33*dsLVg>HYmecZ&|tbcyx_d|(ZLEagO8>5-{!0i6wu`ME#>(?I%#5P|dWO)N?*$fN&GnK7*{c)0^!I<)`PCoTmWFNMHTy?QLE9N{`w+Z;CxWg1U_Y6-;ne{L3?2$s(UOfwLG^b4tviOn;M%^e{{-pYwj<;IFXMuuGS1g@7$_M`>)w<t>Cc6YbiNJz?(c7W<bR~7xDb~g#1lMl9(R4gFbZSn{D0v?k{4eOcj_$Pl^kUP{dD8nrH(is19)xt;QpQH_z*j@E*d!-|UWU7>3aET;Nqooz(RjViQWY!cx6}qF`7vi_%sQbglrvfOc{c%iy4&j8y8->3*>hb-L>{obEsGYDczYu1ds;{4uTA)fxUlZAhoAx%pw`ml29#DespnPNu&!eoa;PL>^uVXc}t4VfnWqQ!yK<VKHny_UGMbYk^(#R~({Sx4iJ0~9kthC#9CjneU!U+Y@hdEMuWIccop4-!zXj&MLCV4)0rVS;B_hf0%nNj7uK*wbZDAq%Kh1U>!HaDU55~Pi6!rw_{(XszXP;Zsi7TxTV)`H$7mmAC~Y8MbE)BM+^q(q@q9k!UcA&9^5Cj%0^L>sd#Efi~$-hb_qk_{FRS-gNiH>%`<UU)l$<RUkfta<KMw2Q!C&>HG~o?b?hkf{%M@5o!z+qAp3y_IP?s0P~`b6)6Hsj0;e)L{xjDR#_hP$mQ(PG1j`Bgudf%Ce;e8!JJ4iR*r-Kj!@G86Kz9I<}0jEq1hpmnF^&lVQ}97AD@1UCtdIt*o3}_GC`McXI7onFPK)npFeUGRPt~;ac(XjG5-^BMgbYyLtps8Mo1%1KzJ*(V>dUqWyUONb?~5Bl=iFs4&1Qzr+*85R%3~UQGFf0u2Ff8w(m1a>#rzYSPi|HsJX=Klu>iS*(wXOG{VbOd}1KCnpD=xVN9okeUYxIf0>2`p4o3B4&tmv9^UWrf{sRjLX1=jW@*f7kw!kWNu(BW>Wm7=@4I`jwz4RLBy&i5fD5?4ST*U$`&*P!s*o#PvGP{?iJ53Qd8QgyP0qwg6eqHQ7deg%a9P0IyQ>pLhMX_j{x1Q@abakqxuryY6!kR%v_<Kln?nC$a;XKr0wm9x_9jxvJX1}Uk5JUuOv(%FjgFZuD=79aBY1tj3M^31g#U}@*;ou!10)c`oXtu-pN)M;8mxm>#?1jhp)$cbtAzs#6Z`sE5C(ELBzr8cfeAfD^#BVyGwL856jN|>42_|s0!4mNK0%tCJhD9p$cdV@#yo9;2uSNpnwlFgxR+W@b9~14qxuw{6!F94bj7D?X)>2%PN-q?d%L}h4@`UtyppCKX9tk6j|Ctb8A(o3b9=l0UZmvg%nm>7LtO648PkYc@eUhMRDehqaJ`Cm0Fi7R`}c!KwK*l3r`8;2?oY&=hkRuN+^^00z1lytqt@aD*z&$fx?CdYjMO$L|tWpe8=W<h6cfoMJ57T97r~R=14t%jyj!|u1GUytUhcNm<X5+u~d<36Nv6Nrjm@&C|)NiV<)?W-5j6DLhID?wu-tR*puX!=5!k80%I;$ZN8e$1J;oZQrd2o*Rntr*KF8eZE}cbq06dT_;2>D#)z7N!sJgWu)ODeP8Q`uaxMGG17zS(6Z{#WY`|q+VG<JnZvumd<Lus5-&}@ik`VXXkUS_;$NRZ;d9+f1ah7>0vrGncS1BA9^c@5$_Y5sX&`zeP4G8!^EIPz}AV;VLgJsyeF4$Msp|Owts<noqczg;Ij>^|#akY_>Vn5o(u&))_n_Fh&ZxZr*dx94a@I4;JAk6~40;>X+$VL846Mz*(R;CYc)fzJf^TZ`lNJB@>RG6()4e>YCH$m0d4H;YlsoX*+_FOK6Ed1fmdWbl*m5N7!s|}-3$V;Apf(lzhIs{}@iiyfHSj?(at*uhK+bED~Sr4I1gNlg?<_MXn^^>tOnM|!1olC`{g8&y7lh6c%tuQmx6%(EJ$2-hs{rAH|vf)rIRgm_f_MyWf*0h!d15ztRHIc#5LM#;?K(H)CRD|M0K%i;>4FXkYjbfrcfbhT+ON9xAN&)fb+Osko%p6iHXE@VBs44|YtqdHM;xIUdN(rP^Ch^IiP`CmA#y|(?l%~%B{IZI4piscM<oz8b@cRcV(DPluLtuahDB!y@NGS`*nScvi0`)#FfEl2H_IH5?UH}IOaV+m0f)QM>fv*4#z!-vxfcOd2JirC0iY<-;<rMnKOxl46I8-Q$06tgzfXoDx`bV0uB@W7g23#Dn2p~*m5D0*>zygKh09VyiRc2`MK3?@h2EfFJ2Rp>Jcm^#NN~}Ed1k&;>lSrvd;KWjy)M3IIVS<R3PjPUdz{;a!A4@Nzl%2{86E~4rgmOme9y-@foAmGMV1fkEL+bGz?b)H%&`H=GoqO*+2{9s#3ogljluFm^@2Agi|L4x)B4bkNt{Zlo^tt%%XnfRZ=AiNp#{cNu5x$--Mkni=4WWdOR-f{xyN^{ih4i7DF22Y2y1sPSFh1I|LKxqJ@I5)ZpOlWe*VCzc7w5ZcOk*0h$N1Ez>leM@bm+2O!|0rgFD<zLob;c!oO1r-IO&WZ-N`B4>|p3)<m8yLTRNxz^ZlgoX*--x={t8nDU8!KrCecN>^P&GoJq#3fq0v$02&K6u$u}FU*JEzD&t6<V^(B7%HU$-i+b(D7A|IOiM@FZX`6}KeVmNwb^oF$2#?3JmQ@+1Hes%TqTJ;=CHHxU=rGxAy0<9NSb6I~uam{Y;=R>{C`^oC0BUJ8@=)m5VLu3eq?e4s5f2e248cK!1Q8fy5T*E>bS3zlgwH*MK4Vk)FiJAg{ukqf^3nP7yXll3y`_}>?<Pcq|LIi5DP2#e{c%R8)A@W)N{9b1dVJ?E&iC}WbdWyyKB+sL@~Ml^-J}vqD*eF-9c>t+Y=8Z7QrNTQ6J@9jXEkIgI!v{TyOmW+B>HU2JXM2YqJ3&c`?Sf`j18_hfZzy=!^1SmNrO__B#dgv<-sU(q|1g!hvxtvN}g4Ms~=8#a5O|&CDbY+8<Szfu_!VcId;~gfNlPHjB7dPO*n_cCHdN=`}vgp#dZqcyV)Mgj<11Otm`d#t+cGSUnSPoNbP87n0Znl9Aps^7=i>7_`yRqL984rKf~H#=YQ@FB!En45K&_0s;VlkKx&(u!W8&TI@X7|ZXIofC!}^`gi!kt0mTJsNHvux*QwUZY_ZMJTU$$%EmxO)zv`v}C;SH2eMt@ucCKAAO<3qWA9g~2jPldrsJ^u*6UImaL*4k_&iHiw!3VLi7HkWu3OdDjuVzsh{gk__734m$!EPU@KG-Z-D{eUZ<qf*|wX;y0q?r#d5;eL=BZ)yGk(Mvap^0^$(00!uz_Z%u5VBXycSL+J!is26@kGT5IxH-V;ND8piBwcnOc)&!vP(?II`BO=-IEe_&V8gYZ&iH&0hdVzze4GoyruFqKABl2l!|kxP_OuVupL4<iJ5e80yFPN+uen_=!aqP@g|Y-vI@=K@}3_hwy(vXOhmO2k_3B*Bs^iCwJ09ynyc0NAbEUPR$Y(^QXwKlM3g8dKx&CEE++QEL%b7JYbgZeVqz;MDl#q?7Z!s$p@mE!o6uf7bue*oaX_I>c6YKexCAmiWeAq#m#dZHIVYFi`{I9)!5wVZ{BIzVeQYyB)U*y_C)s`DAc!Svt>gJ38-`Ft7$wri`_-&jYd;;vY=&VEZ~i@nRb<uBK58Fc{A9Z>(&xg(uX$&?&jnw|6zkSHrm!2f^R81#_*~$LS7RGvZn$7Dc$po3vqW2osC^=dcJX}H{#7>|f4bSU@f6a0@oZdKsJ4r@ikYLvH?@od<M7}BQ5i&eNE>yNp=8%$qS^pAurY`-5=o*mG*Ky}#2Fda@S5(`kevob=W*m4`;Bs^seV40Q$6L_LFS00Vxrk1u^Ad7{*qmGzB=AbHFTLql)GHTV%D`kCDbFXC0xZdQ6Rw-d`OTmKr7*9qpCn6UVauW8Z~CUIoi>L$Rbr}9?T_}N2>tia5S}QE_fVM)M1^4%^`&_3=Csammx;MYnnE~%f&Y_Cit~O`qL%xdSkS)=+EcnP20t;HB=EQ!Hw(d--FUsN-kCsgdVUxZsnP72@Z9*(+LUH`q8NzyJ?>#U7?7DVQ?sdb!;#~F5ir?0fX10%BZYXSzpvk1hmf=7gA0O84wZ@-zrQI4!tgdNBEVEKi#=?Y~#D81s!WyWd>>4<YdIYM?X48#_}E8Gv}TQ%R0Y~&f+rZ&Q7v~-}`V*51;?TA|Tc@$dE#hN27Vy-m>S%3Ste1210fdDC_Y(#of<ZHNM%ngtOmMe>{Ji^7Q$T%4P>^b7L&Y*!FcxxtDUj-?d3HheMkKAxmcrHk$2J?`R4+7wWvn<B|Q(ylekehu7<rW@y&gFDT$^hn^HCJ<8V5SzIgz1_lO|S+7Hr;iI8Y$hpW>8@fFa9-QUSe&uAWwb+Wp*xGs=SB~nTqVvl}F<Hyup)fGwrahU>Zz#`X=1y2gOo7hZLYk^tt7;Kw*xjg@*>x|bVw{WK>0vx-7%_}SyvvS1n9YU%&!_dm$j0R)i)}Py_-hQZ1)#13s!~%kY-0szfR$PbtjB9rZmVawGcZyVTM!*P8Xc^l3gT*FD*y>#K+-g>$v`)!fh%kbr0M6?a8=FLn)<;2e=cbD61B`lwtx`YfM7ePm3bUl&SbFBG&$-q<tgW+{BJ^@vDQYd1P$iOtIvgstDhd5M<R8iDxfN878R=*t`&elJhj9cRs|)Wtr;wx?di0TEfyke6D1Pi-HsJ;Pal+1?dVv}x6>aH*EsU){ji<W;!H;23tpcX7L&l9EUGduMa95P5*#X}Rh^9ZEG%HSHIb{GjQH7CuM9?USQ>ZHSP~2C2q{Bbe`Nb~)KcwO5GFOUiup*;X<eJzQBM>qJZeJ09(qDmnDF2dY$ol&T3(8mA7#Mmu{`gHcrbA-Rf*5NAv$O!R!SlhGF<z!fjl0oc|cU;li4V(g{gJYu&hp}!l(=+3672jtDexrOPoD6%gb<eDuywMs@o*E!iriJ(X!Suo{d^JAjr3t#>lx>T6Y?b4XY;P0W(!AVwq5Jz!L`Zi^f`tF<6(WOW*q(KAg}<n$kMIJQtYt8X`)63Fcso-Vs>|S5mqb6lv_C!L)H7TI^m%xT*P<(+61~(9{23_hxi*V_!%bmJCfYy3kF67&@PgdE|dSx0{)qi$wWWMsbW?%RF-3`s2UWwD~g;Cow4^x~%HK8X=<zTjG%m#?=wGYb=e1Mx%~2yck<3qu&OTxq6uG@Ajg+&7YGu>Ub(KkDe>W(xc_bB0P<1UG$}R-2lSfL7i)pJNK0S=D&>ns9UOXET&!5%|$s;$9;L8x&}6kc^A6O;zIuT0KmjY34}-NsN~;8dhyqqu?{H?M^-b}pfNAF8$GURs04Xxr4axC004tP02mx38wupmXe<k}I1-c(1R_XN3C@HG!<CRg2&y2OVT=RPAaDQ(1~AYh0NvU<_QtFXrbF&zn#lgCaSg*g(tWvK(zfHq?-l55cm)(vnK7q*_IfaWs8-X$LCw}MJWu%9Lc@9P5*^cIW39A=SbiFx$?ii<$edRR&x|gc*#FM610QTlA>G@Q`<vr488H!Jlfy|;X0D>Ei@cKBr@E9vO&M@k^o8P!XK6%m*otCdaD_qe_ym7Xjt7Le4l3kdm|tsa0KUT7<Aw#MxGwBnVnxlpqSF1cyXY+X1Q4)_&9YdYz9DV&wbvNhiTb}+5gGG14gQcfCC-PqE0uCGye1Sj3kTT*V%O}1>I7$HYcE*%3DF6s6L~<@fI*&t<3vSi1SzmRlxJS012jO%j;cVA@K)W%><KWp`iHEUAZy(rCLpk@{qrf%+L%s%4vkMBYy_O4c8~K)o2*zyAx!I@`4e??@h+IKIRAw|PxnI6vy})0DDR7sV#F^q5YHe8HNgkmsu<VS)@Ql~gO#XJ_>_m#`4rG^b1Fz=XLx?f0!);|-EIXTQ6PM=>9S8`ESfpyg&O8(ubMXP#(T~}(=_N?oDGg&7KSMi#{%0+3~g4KQ{g?36mN#hs4<PK-1sTWW2|Lw8{rHdOdGd6{minQG5*6s4jx@*6Kp!mDqz#mOo9q<oVyjCuz|zECYs`?v|jyV3N8xi&kMp37S;3R5Tu1aZe@-}z@ZkJM0q_W2sj@g(!uG70HA`2rF1_z%O2%HxQ9vUu2F{Y1}GFD^DH2S<X?;ux%;<M?``$$4eV0#hd)5e#L(f-s4k<?=^}9k<fcOJs3w<?VTe&ecFo>rr@FR~nJ3WhYa59dbbKo!hEAZ!HUNH3Ofy~e1RKVz=xJTa(T~Fdo2qd2im}TUL0F+2?oasm@bk8au5BOqC*YY-pg0f;zEHMj-pLXtI9XcLe(OL0#k;qPX9jtXjwIZt_uMgIr67M9@E>ABgk$8(oO}((>|EpJR8+q#Mo9#ZY0dW-(};CP8Gf#kqDT>cOB^b9ELP9puHUz`-a}$I+{8+`bh{Y<+<%z&l(!?D0Ki|s4E|E?Rjbk-WjL*Cq8lw7SZuEa3})23twa{$5<Jm$vz0>W%p$~PyJZu&@4Z4aXA@1BYkd~so3{bTv<}<YB*f>q<DICM(DPAaDGneu8wI@Ed&8hTpMQB!ggvkG+J8n;V27;E(whvr97noUR&)_Vr;>Nf=A<}FwOkC95_&@6^tGVVCI*Q+dBLC*D4;e$yTKuccd$-4i(G`RbTRbRu=0yZ-W+*!^+#De8a$8{`~ZV4`Y+#H06*?U@wKFb@#<g_%UN)6P@Bh0xxU+~QoXYdbmB+^x83#J-qba@rCNX>7(@r*t)P?JC-wTEO&589A992ds0<4S4BTDOMGO-4C)!r&X5negIbV?I-Ah^YsHb(6YHrl^2xT5TvjIx4v`#Qh_Yz4RxgTMQAT61XS(pc_(qn`slDn`TUuGTDhW5{pkgs4<kn>d{C1LOaq4g9(K8Oi|=`opgdeurGe&@og-n7Q+-N`TxnSG2>;t1ZF8jF$_>(s|&o$H8ZXNub4n3G|}5@`N<0YBC~BsJDao7V}Vadi)9(%@~}nVx2lH!eKtnM#9Miqtc&a!Ay$Jas}fWs53DSFL8XLfW%2ik%?HS@>7$tq)Rf7;BTwq?qgi#WS=kSF|gdhn+dTQ$z`nl~z(8t?C6+@8@kf&6$YB>j>y<{a=#-6rqfEp(~aJbR}S6*sSH!(vpkyCq!7+^Xn;F;*V45W_J8qWZ*M{u!4}T=}|zE$I@{@AA8r;-Ugp8pp|fgFR1kr3t?VP%3V4hX+{YMgoqPd9|241WuZ$imC6yUYnFAEw71;a7Z`!4yHN_)2&#gs_^v`U*C{vxWB+D63{>9P1J^UP6A*%5ImP8zDm<oJK=gZu5jF&9&o$s`&jBL^e6KkF^&G3Ox(yKAlCuDD<Ls=Jf4`ZLKn3iG^<OxTmdfo3_g{r77)Xlt3jnKQ?^I1=<EQ&*jT*=Z!#XiJ_YAvsqeq6b*;s1LQ^hULeQVntEhzf?`(-GL(_W%4lVgb-0HsA<oYs-*HGIYpVUa`u#t}ac+c;FKM@(9tCT5T7zgvqTY#O7jb5ndYcT*l_Y<Iv)gRebCIw?pW7KX>#Mwqrq6Hb&2ZOC15Ws;o)n%KTN4{?(FB+%5-TiYNhFH&ozP-#e@A|-ej!3!eM1h#VnH>7h;&3GAuo4^D%E-!|dB#Hn)m&L%<?EPR$-!9xdbuKj=gC}IV<EyEMb>2Dr<k(76KOAm~VWWkuL?3g%2j4CiYFBhgBnt{ykVWxS&gF4#okdKshAqV?h~5m3=1YB0UYmtNA_^8f-!w$XB^S7DE)E%y%K)aim?|Dcp0sM*+?3t*Gl!IimC(0YqnL|!asi@9_q{BlFGM68oNL=}s|l=)maY$ywX;j-u3B0=7pq|y?!O;zhYn;8b$~)3=lgRoUN#vf>RPykqrstA`Gi1X8|WL#2KppKT*wX}UTPpAUIsea|C<!=0$`*+2Woj6-M;ZWJFZI^;&ZI%^w*h!y5RGQLMO7TXdNMlriODW3)_1-J4Uq__hWTmAsVJ>0L#@)bZmV!(sB{zczyIq1yp`NT;QyVJ8Q6xCQ@>lUyknDcr%U&K3Jxds7k*L51qpA0M3;I$iAW&oq)0YBRNO-ITJ-pz3TPk;yPi3cB&UN1X|TvvD|t<D+Ha~mc@AHE)*}=Cl#w!oH=pw5uzAbF}CBg<e`M74W#_bfJhvfo0q}I_q<Q`GG-#?VI~}y*vgR+CH{PL%o%XmbN@n+bsY(l3B9iP<3a0@>dC)EqkCzswu?$0$B;0AX=c7q!K+~@LKnMytnh)KKZVYjMH$JoP0lmN_@^T7!a>*rSzU6#lnm%k%mcei&d-0xy+f3$3iL0(E(vC#EgllMs$@`?X@_i;cFJYaPJyvF;ETw17A&(VDeCHJN@`UA^^x{Yd@UA4retp|Xa%^%#Z>Bq(dW4b;J+Cm_curB4ik$ApDD3o8Wqru2-jSY{4%4bz9La)Xyk>tBIj?uVrxCV2gls4tSyw^76Rl)Ad62o$|C$>CuZdlVh<8fI-%R$pYTRzeE2Xpb8@ATAv0R?xQa(94oyJJP?*I)@`ia0c?yV(qn~YPT|Wszj!h|F{#K>&9NhREk>|Q60j5(V|3Le^oJX)Sr9z!zbL-$1v@u#FkYPfp7cq%i9)IF;Hk(Az|4QAXoX36OdEAsL<=w_zG7};MuO)*%Ca!|^<^+cI&Spa7`nXU6Rw1)KB2TSHC|mwgH$s~dt%jZ-m$lJ`S<BW?ZXFfAE;XTVljIDc^BJ154;{Eo$8nQ=0pDhx=ng7+w%hC^EA!ay2N<efRAqg#8>Kgnt0nnGXfP}5V@{$}=?qb2eT>Ea79w8OXa7l@hQ#2msSpA0ubKdQik=e)!CZ79-m7E0#_LEbU2DtPPyqcbh?q15<6M)LBnL*3n*-7#2Xa?Ltjb}4*e|m#6ri~^RXHRo>aSdr<Q<Wto<7T$`y!Iy!l^-HB9O!MGONhmU@}JvvC<^1IFGE@ZrL0ceBQK+F;1{a>v%`FZt1UPsmE6#&N_qJ=;p<DzP8coj-SU?07#*J;76bY5TICmb#fq4iafp8*+lKBl0qZeNuqe};Ztp_1ip(>-TDV|ZSN%lRhL1^U<u}q^-RjW=a<3x+X6CNKrrdy8uIOF06@VWJwvpDcvn3-OwG1bYJ@Bf-qz$T3jORk`x$J!{+tXXQl|1$xQ0pIEK1aO`4?K<XN-+<J-mU5k2A4kq^c&x7H@3{K4@e*EFZM((G5ciPIk5x3`VhLW}_tQrgWnsD{O#OQ2wbdRy6G8L<|*@;_x&}f&smmrwZ-*Gkq18c^wLcH!fL2kGYOCPP<EOxTl}xD)m<I!LI&&w>k9gQ(1fD_!_|Q9Lx(WmDZj<u0yogk+w9WKyp_0(FnBHNCunhV`Trb<pJA^;c{eLq7R@Zmy<ABnpX!ym*0n89W6w`*=cyR6D;ozx|dL<pRF1peuj>(Y2!KkyM{@VW^1+YKHit~bV-b5Pun(8E@f*xU%$RQ=N7GJTsNJ^4hc!FlCh0_-V$eNz>Zih5)S4pN#LO=;ECs!=g8!!JwE5whexiq>}8f(asuc{D0M5WM9JT^jJq#Zj5UI5@NVuh`)gl;MlfI#6~uZzLqqhQY81bfJsc~=D-0dDz1=C-7fQ~;ep{OwQlWt-ZxBVdT&8m4$M5o^erA$uhW2-tmloh)H|6uvo<xpX9Xc2bqGiQO-9M}vb@X__4%jfP5!+P%#--n0=IW2_TEP=8uUu?~PKg?F8;Cd!>Gd2OjhGpxJ0d7?-rP)hkyJDq;u((IF+mvZeF=tQHvZ~XRU|%a=CL{lOP4LDu$`^dfy;HpcP#KSv_1$c%aArWXszARmDy2hv6@j;Bi?iod>D#&l!|v9$MUP)QG4w<*Nvjm&W)-v1q#F;^R_I5YeK={m?aBv<RksM^kvW*C7ytBI-)i2*!H0@7hvxeG5lyqfOKQO^%fYwYZ61zqA!3*5{D;TuL{wwa)Cm890qr&TVi9stD1@`#4e1K-iIS4*ikA(?NdNCjXI2x=2#fQ01zZchjs!i!4Few{bjT{GJqGk%%=f?p{OZb)`U2>Zc7grDjigosHb}Za<-y9p*Xg?v=>F8{@+a>;dx-k1IOTTjve&<&Rj&k0-l*^!uWhNJZasZq+zDfqLJUsD*W$V-S}Ang_$wTn}b(C(g9z<I1Edxg6+`1n}*u7b(vs=BS;htG2a>RL9{P}nI6S#CF!i;=u?7;_@*ncjiP(lK|YJ|U9BmFXX~eK0$O55P5Ue_GCv72?;V{o`R-5!%cqKi-bF4^<Y=H{@j=g@pCEv*9A=}9AF~?L+H_m;I%MI|(srm)O<m)Lp6`4Qu?xzMA?J1`3i8s3U1{WJ3SJ%>Yye}2Nbd}U>K?!llme|x7eD%xB#}Nh(Bd=#Mvd|X{K;g6-5az2AzRcsOtzBiKp^O~?CQyIDb!qT{3Hdw6UsoZT_0b*Ow$9*%h$LJ8Eh}OUCO?rRQL@5DCKf?3ZxUMbPbCG9W^kZ!oj13d^7hQ$%^&QX#nbSoQ)KLmCT`a3r^DLJ#*9$SO>Mp$h+Bpr%@r?cN^}r0`K&$w>~`QY_+{^AE!xRppodoMZY{B%*FFbbJcf=6W0dT1fEGbl+zcbYlV-?1&JkAEe1%Vz9Dd4D)V@6kHcDh<j9e*{s1tow#lK>fRJ!-!8u|__V;sn62VI#<+G5iW#aD%AC$~oa~KHH5Afs{f&gyFF=8t+lHjscLhX9zKTQ9^o^U}M6_l~b)tw53o)Cx$syXm<nZDTS`ohtmz2Qg$Hjzy(Ttba?WO?sLjdM9$djvey^Z4cUnT^JNb^SC7b}6VJx(v+KMHAt#OZxsBLxc*Ws<!YM`YLdX(xpG%3v<AVqtN$$dNMc^VWI%5nur-|-7&FU`LAyJX@Qq}0TrtFIz{R7JtG_D%0Y;nJoL|0KrAADW9U3@7cmsv1oEFK2Ne7hE+rFHVQDLd@9LJb280Y9Qmbel(IO4Y#IbS$W6U#Oo+}GUD)aoy=(IY`R)vowhKs<k|1#(V{iZ@ubVysPv2l%8tTcWNmG-hCn^)fmX@+xyzyOB0XK~xE7an=-td~u8V}7Aa)7~1ZBF@C^Aqh?A7+1`Gn>Br{DjVky^;+k;jq03)14JriPrCqRj{&wq$d}6ea4;*%G95~`5z~3*Mw-!i6gADo^+_A(6<3&tb*|zs(*JVVMUp*m-rc0iM#U%2V;|jl-lO*}!Ce^WfB_US<e>1Z$jf}Y%$$^#%n<Z!I&ST1B;&WsCi<h?;Jhtn0`m4^awdX*ErR}}F;E@ux>L=e_mFQ9<yV&sybjx3@&_lER76W`cX%=ClP_!P|D0d;dHAa@W$~+OttI5QiTs&4$Fh7IYVgZ_Z>1sPhN7&11Q>LNZ5R*Q$QcTm^EahY=CwPnO>gZa9F0|hq_o_y;`hQQh3&S&@IHQQtQcdl<|>0KcP&A<YWi9TEopiDwQ^_}B%_hSwipnLbD>vKZY_fvKL(`qRoby`UON^~yp({6%G^$oKV0DbXl~hljWMBsi9tD=gY~ToAlP!E$=9cR0k2JDKW*;4y(ONKu!S$waRu<vSB3(DNCCH9af-HLtREYA5xytJMrV>LklRA>fn)$No|EiR$a<(X#wJtIapqAbK{0g7zO6>6CP`_e6+4)Wl)5-juFRJ%afkg;3ZYdA4>xbffHu=G+7F9Qn3m6lxKj<zjiN(@R<^<vlxwLgKF%TRcR4Zlz$bdDJ)qVx-c7Gh-FG?Dfznu+*_v3>cd7Q6Cp9$Qr8Uwz%tCyLX1+DKZr@Qhy*T`lH9#~DZso$DSqTP^Bc5X$-R3Xaso^-;TFkOdG>rD?Kj0gk+GcJIO77Z3y&te@lDM=dOZgI|DS^yInHh|A*F_deG#N#x*xNkvdXLbicE6v06L-z0bF%Cz$ET`50f-fXRq}ByS5$frJi7OU%-bXqEqPo7egLth9ZHqDfqE7?O05|?>i=y_WYqv*QbgAeJC=9au`_mH9P>Xrl}eDvF?~3xtnUoOw-N8xne_jFA%m-g7iAlO1ZPP4YED;&VnXh$u2?}t+P7@RtZq638o;kd@2k9><--vs`-mIz3lRIQ-KuG9@k0XwX-wC>Nu`ve#y&5~#fWN~ii6CD&ZI{?2A%KyZ0qpv7vybNc>;yCSP^cyv0`QDDa5bTsd6tj{fBaEnB`1J4p`e|UMEmJ>Jj%onuFq?5cC`gND1_-KAI^!Vv+llOYl8oHb~p3gnAFpIe!)}h0P;p>++dIX7wLvWF}t>8|e@>r?sQttpz|7I8+PaoUZW^b$q4Nu(?D>!f*)FLkWJa+viyUib-GCNM6FSmCJ}Zq5<Mi+Z$0qk)B9(6tK`ZP?oN@NA|QnX|!mybRK@EK|ExPRGG%{<>>5kEYS+;3bZ;T<Nl%{Q4h)!AyS78@k1(SCUq1I-|hZqV+%3)`shRf5H_&JUl?O3mG|&M(OgRaptx}0tCFH#D!hr2#0M#qy>46)p*kiYmEvA7DpFa?eYR5g1O;V6A;t3;oCe#@W6|}2!*87kctoDd<01OMl9Bld>N)SbFApf7#N-^HXpTh6uMx;!2*AlB_ZR|Crw@~v!7%ifN1*MCT<2nxsg_J<`3YffYT+wkq8Gkh2l-c-mV{leBa!bMMqY8M@CuGfrrD9i)ylw80#GhS;=7Uuxq?!P7f+2;rr#^Hbd_h8u9dAU;|cX(K>DM~7Z$gLQlaVa$GIhTP@fa_=8bZCDXjcm72t&goLilMLk|MVR{WS}(Mge*);~n3RW?V^3EGKO@~JXKR%9a)50@$liR#nG)0lwt8hWWY86K?zxR;i}qG<v$;x$=$2TaZYI3b0ZuPA0%GgzOx>Lnd#wHv4HY%KBm0j6Fpdq!U5O~uVHN}>nS{0}!o|723795Jea<SQ;S`i12+re#>601ij0%rm7N_)HKS6l94iU}LCRQlWom+M3w23dqfDM{A3tWX>XbySxk~CNek5pj6CQB^ao-)JG6Y9Jg3-weW@nxqd3}f6x@CjHG4%@K%NGTqKpeuGzft>HSAanXc;gVzNh`L!}mjs{VeG!69~D)`{dNKuC|ULlT1~u0WM?Eb2BHkA@LRlsKjVh7~sH_PdZG+~A9+aM8f+YZaSnBCSqAqs40Skr7Qa2^=o>$XZ`$MZ@6f5ghGO(mSX`D-y+X3%Y83nUs+&@6w84UCM2Dzdqu}G*u4}DDZI<O>8#olz~-v0t;jl1di7;JzBYtfQ}c$U*Yf6G~s<J@_&$hB$zjXG&;QXQ`2w`*Bfcf?*jN1#dl?<y?Z<o<)){4W$}e|av2`4AAKH~5xb#BlE2l*VmqhcLaYd^^|*iWg1<-3i*lU34))!V<g32i<tnGjj8Hqz<1I;3|A^do5@I1T>r6iKNUqd4jz#akbZx%YJT6^Vy2xgBfx#fnC1vJKtaLedrx&>HR>#uxl5@_z0CsD~0K&<BP396Y^@hoz@1f;t1a0Fz|2OkAIJ=XnN3SOvIACm9jJzQE=XTLIH$HAln)hJTqed0uw{ywe$28&4S=zlfH!)HAI0FWNj1JqzhvZv&|0|VUdMqnl3~P{iPA`*Yb%uG8=hKQ~>*b6~M?}>R)nz3j6&w_>pWl$%y{3WjSWE(9b<3!a`4X5d^ysxm6OtG~briE(-ikM*fM+*!>i8m*6*oI>5>$ltz?TWfox*1P_^%6rZRn{l8nUxwg@(KZs3){R@?bK8a3%;!nBi?}x}*B#v3EI$@L?{IL1p2~b3H)d_p{*;Z1^3u{l^ae?S}DhCBzVr(Ey;(m-)<3zYQ!ggov)ZAX&7Ksv3i^_g?Ma!+f%1g+h-(=l7X`;G<fI+4@;ey$6UIG<R9`7rMOh_hu~TY04RSH@DAQF5bL?(S?LN0Ms=Sts<gZQC1wL|3X-Dh6DT_BS0uWl$kWMo3Ujn<{z%ZpBj=BaJ0ndy~%`?F2cldJ>_on9NNg|?4<<Jqhdr2gO6}FXj9S1n7x8x`<m&n4QX?!K?ajK{cm6w89AFaD{e|(buHfXZ5U==4Ljt@;KLW%`>`y6HX~7w=t!)l#XcDxdu^l(ip!FZx}M)o@X5U9GjaM40>WjF(5ZA2%Y8?}*Z~(WLod&Vs^+W3?*L6fvKe-Z9=;Ixq!*H@(5=`D9kxIBY#|Lrn2f^>y06e9dsAi--%mj7w}o0{qK>VOJWnwX=|T{?B5DvgWw}iQ2ZXdIjmnk1il_(Y5Z-$>GsY_@q)8Gxp!`V5gK*fZ@4jLF)k2L}bOtsqH^p$KU-U$=awG4G$g|HyT*Oq%FdCmm6NXK3I1+XWgujwZPs;5Wh%N{E3J<os$|_aJcynVy>2NVHN#V7X8u<`iktoiBKvYb-#Ud}2pG~)<f%zM?ivK7~<=#=ye|)qGgM#GS7-;xTr3;KxUAKK&r0EuQFQ{-Ml@D=85b=?I)c{H<3<m44dV<_5?58d4L6ZS8YJ_zrA|wum(Y@q#lWQ1wIQ-@YdE1nv`ph5M80q>2-tFx#yB5?ykM|A(gUuw$C=)j)&lC&Q;xG&;VaRqdVToFoMDp^e<;@S85_hq=0e!gHJ?<_bm%Y(@OsH&Y4bUl$K}G&FsxYLt!%CGsMatzpGkEswrn`{0UI)6bcQjKCfR4Vyzkz{&RPSeH2ximhS$^%O*Yv2~a4mV}q=^l;4^ow7XCXtsdlVeA&zQW5u&&9s5Gn>6lPnm$fek<=ppJyqTk#Pyk+1<|WDl5;r!{78+Nd>xg0@fu30ZQ3304e{qV>8%cMp6p7lk`u28kY~^s}kZaZkum92+NL!qio$3>J9bV&lW(8(ts5JBQfZdm!zF#wvLr=_+w;C|*g)E$WNXL`>cgk;64V#rp)pr?n#pBBY|xs9^f!=!X@6d@?#M;DOhNmaDzEa+^opvh#oh7&T+V`j^3PRLg9cHywqFtUa6^1Nyde8Rou<3Q)@0TQ&n^sjM`bj#zbHv{DT%c_;T8-OAMTu&Jbb1OP;h5j2FxJz5Lbv5Ig#ckE&6>tWMSYF{08ZCHtb8<JKJyNptT9}?{BcBbhbR=tnBC~gG5p5g|>a6O}~W>jHF2q{IIA)(^*P%&FRy{%#8wX7gnqv+Vsc>X%B2+MMd&Nr%7#i8B44JS|ak47rBH5_ok)fQ_UbXyDl;D3o_s#D?a62(%d9FANT-p+(mbN@c22mNXw$gj2V@>J5OHi%k^ra3t{82PRnR^mlejc5xADf_6nU=}8kOrdFzD8EUo-^NZY4hLTm)$I_+4a_Z8p%QXnRc-%pNRDK!#M!WjBZqV}bI2v7U}P@ee0Zba>u_m4NGe@B9?2CER_hAs5!6f;0v27CfADdxFiPcsHZogB6AS(bTwuf&ww?{bJPg?}*+*c?ha{0g4<|9)QQH%o5MYURE+yE=2dE1lxQRyefP#Yy)zdTu5aVt;WrNZn0=6I#qvr1$J(cPW5T&x5`p_cdaKAV3A0r7UVPP3lFxFppx7>JsZ8Q6tC+RBiwiAWDkxq1vC)bl*Iyy+YT?vK?olsVxq=TEBXrYqEJE}ln1?g2!#yazKxf3^%nb=M|*qF&N2*b5?>7%O?$|Z|;pfjg`fiikf3e7xUUm;j*Evhx&nur}WsfI?aD6~iODcp%3v*+L^&F3{eSb36`PLEluCR2o2qoE-{D75#3Dto+}TgAH_jBYyWMkJ3#oz<cQch3fe;$fL8G@a)=P$hpG)yAqa9pH$cxqn!7UUwr5jsF2o=dp{&n;z{KtI2`!{2Tkxg@|lVkDf4efpHbx6*XNQtQp&20^S5s3;84znBNEqEry6TYldbETL3cYJVH!lb;QHLjsdZ0^*u~l1YNE$T9t^CeikdlODx{7mhq&)#js#weBcfCXno$CfuUT2YGsjni`4iFz_$@CI15XQj3=>l&#N4;>6VHiXiHE;|Ktt~rI+Be;5Vme9igCMQ}BI;t{0LkE%>NPb|l9#gF!NdEq1K8v@>A#L!&6)2xCyL*A@PyC+Y-whY>6dh1-2P5NLQaqT@QL5kLpXp*yA#%Rp5wkZ=1Ou>8&ZW8+Y4_d~4$x$u4ZrnhwDdDT>6y}EB@N@{!=VxH7LC<MB8?_Nr~e`acy!V-({H>h*hX3Vs)VXJ5hyCFZrl&H`IBEOEprbFL0g-*4=5RNrO<7PmK%LY}26pS#`Cp^8A1SZZ?4wsyX^F1S4%h$uBO`~NiXQ+R~`!Z$D>w^Pj?K1G4CpF6Gk_?$#Lb#+B5+W2LuVmotO!^nr;Bc8$x#$Q5$+CcsoVJPf;i(m$PeSIOPp8(o_Lx&Yt6;>Xg7I0^QGb_#<rGGg?>9*3c7-OT%5=Wa^$plFGHV_4p^Qe6CCq?H5DhJo(zqqzM&rP5gNwy@i?Ej=0`38dG8l3bkPO}`yIIJnSvLf`hq?)<wd?4N3L5r9q$~QATK+<<jE5RNI#?kia2Om`KRwEtftML6_0O+LnrYfapaj1Q4!e+Y?11KIn@ju&6wt!+<~JD*GFbb-sz5&xVrH;k`XUdV+aB5~O>eCDwHoE9n&WKvU(!U?mN6?k`G(gQlJ-(ioLim-d27!GJF)A4j1a9P19mEBxlhd`VY%__I$5cRb;IykYhzUwu#+IVJwq60t{dW%324~US%|Q)L|vnKcubGRK2FTWTu7M^Tf)3{>Qb!43PacpjkYfU{R&mA=&t2Rg(spNV+F&!e0o#Q%>Mex4kLe=KuJ>AB2(r5HA}L7*>Xg12Z_3Vv-*4T%cTZqyHj~DV6SIrIf1H((u6pAZ%|?^u{69h6IMbspY7^|>2r2raP@I^36q189nZ7S+wN+){9mMC6!Jx~Yf|SgY0;sPi#cV+nlV)`A`miH@IBoOwh$xe!7y0cFxILiD6ZF?iJ@Swr$+q$Csagz8WxOW^UzMCJr7%s6|@6aWFPWeiZ~zgq?~5bb4}1T&Yr3GK~+x7ycI~=IpdZw(0;*3Pq^(CY)aL8SmUowLf|tgH+7;<cL;a|>rs)kF^8g$T(hE(lovU>7q?@qZZUW>d&9aFj0mqX&xIqDFlKlU4KUjE$&-MiOaeE*Idsj(a?WHG5NlZomYTrWK>fMS)~$pSg^(Xd@JVmvLQEwxeZX9jNCK*yv-GdH39+Tt(?F>Lf*X=aDUtFmQVIz3Fxic(e&-!wn1NDhBkLcdvdd<BQ!R4~19L$M&p0lO9$=1!lCjTw8`E5&Rj>bgP%pX~<D%hc=8mdWgi6MEA`UK%Df1m<aUH8lV<{spbgmKLuS%>$@-#t#mLTGPYiU@Z5AG_s1^m5PZi0jIpLWIYQHsm^{r~rPj7QR@8Ga)#=QqWBr2+G~48}v8xRp7`fT|O6RA7~Yl~{EUA@zZ-=}3gTE>Edb7VPelfH`}`E|}hloT%C@Et}>tAYmFq;7?+aD7cfEw3-~JO3N&djk$g_)BpbXvf`{4nLFm$^VR-!0uBcjSZWXFV_YZYs_z4ht6NcO5{LM=h&v<HQo*HQ`7$x`u?(h4QbK0!?1M%|SgYa@rkGS$Q_=j<RcX8@cnfxM3L)ccp6TX%%r|X;-gx=5%P_OF%mYUAFT>P6U!&+ELHQr!URWy6%()Wt_AtB|?8;Uga#eLae0M%owa&$?!B_~U5(JJqF?D|u5fMq*zPQ+O|1b(bU`uAqOpdR_1AD0S7WobPa5Or~wIRDF;&dSo!ZB!0F=3Cc_EmK2OzToROY(gM@PbSq%sxe~7i%3M8_tmqv|}h_ts)ZE!<wY7fy2~p3Q~7-GC{axnobf^g7PM;E8c&g|Alz-;1>SM?vL1Lst6)H1u%lV>o05wqEnG&&(gu8fJTi8zwf6BSl2DpVOk<3J_I+gBWJnHpBCe(;WS^qTXssenL$gngzsRPj|ou+ZRF@#lW}l=ijT;D%sLjoIEWcrTVJ}30r%uWfo8LEf$$S;nKh={r2>5&;>%f0X;>xb^^S2RlNL~w*abAHfXjd;#7QyX_Ci4m4g;?ApkV{)I$QE9nQ5#TM>tNeGtiiQ|9m3sB1pBtmkm(?zMAhP*~_a(9zbJraL%i>K1oH%s(rH`mnq~JdkR%7vhK*uzQ2m2la|_GO?jA`ju!dFn$8hvA;JVy4la3#{>oT=2AAduC{&m`&(d-p?|hw*b+0KRHZW_VFb4Aq+zEz69R+z*ElcNZkQLVvm)xHx2y~DI1ddUSf{D^mdZ6XLxM3rX+7|h+5U2tK6-MyMFJnIbLvJ0M6I}bun)YiF$Nd{-)P@0>Usmu`$EN{G$gm*?JWFk5B&G+%+z4HT7#85MA&?t(&(bfEKV$2&EX61SgJTqhOS6I6Z`8IfI?4gpAYbFunr*EQetKI>JjzAeZ<!FEt1`&@hs&I<s=bgGka4!$Jn&r+OwQRv%U{@*dxf@e9~dK{p1h_=gq-}M=Gw-YDcnN%g2@BAba8kWyUIj#+@nd5<t_hqLaoHIz-&3PI{H=%XPG*X<8pCuK^FkLxc|8F&~Gox5pPYLvwbX0X8WB_(o}+1bwLr+n#hC}qOBqlND4mQ3*d(eEL5aw#WcYF6X!31A(b`82}+khu{IVUGh-NX8=T)rtF+B4J@_~1-m6gLJ6erHPdP`y!voJ*m#nHyi=y6Bj=*w~(v8%1o5LC`@VTKjiZi^m`V?5tQN+HL-xT$OGHxb$))8%VqnqxZHY59>+fI{<^nt#fi=rD}Z-6e*VbCKWO1a32Rn{i0Hb?~|rM5~pj!N8)IcrTTV`;=5GVm(!4)$SiJ)Cphk0d5I&GhpQ{|f_n(g^gVM&c!f0HTv-gTS!Kc=rBi3wqilpa9{p1O*Q@nm?CjTuuO~Etn1-B60{^sL!=YXaAWsuM^RDN<)&!NQE;Ul19rv=#}$;7hrzYbruloV?Z43LYSZcgb7{~ZpP_T@K*yY=4?<Df9Jcr{aw_|1+|vfLChfjoffqTyzG#|ZvWDAzY^aDq>4uhVw$rzH<ePHzY`X|vCuhxkdHWn=|y`!G<4~v4lB;M0W2>LMZpP9OEFJo#vougb;33<zzpV9knz20?0&uz-J#P74kBrzi9#<e>kcl7!4D^QjFyYryl)F;Y9W4bAv2ff&QiSXk8Beq0v%Tq91O?Fd;c?PZ6&R$x|2GGEq4xkFf`EK4-Sv<{U5&l3~jD<O7tMqfAvhq5lw+6u^=pSlgY}%SmQAH9|X5s9r%F}01f}B8hB9I%*B75z{QzBzfcjRRtz79z0&wBIxaC-&REG^xhAf&kYeT@7!>+qqKRa0FI?4FX8=M)(8BHSDg%D?HYjSXV}leXW$`a|o7+as14So6j1(o@Q%m$lVE7rflSx6m*`PICkV79)uAwPUQ67;@&y)7z<vg$=4aBGcdMI3$Fv(w|3FMSSp|l_OZ{{f!eOk)#nWaNM8;7T^d3Q=e#L=<GPS<*kiTU~EAqT12dTdEJ(lqmv>}XDw2*qeYZ8(3dA5u)M)>|N`*f-8ayj+dvsL5mQ=CH7l00lQbF$BrAk$^VRS-e_%^+Fv%wYHbmJ2Z!PB;MWdG>d*&BGfQ(UbRl_265-0PJ+z7R2le7eL6nqFF_@_q@+bFg%!);?($m{%e!h&j;VJ*+inJPAeJk7@>as15`bH3h8<&e4VkUWET9SQtZ{?|dS1@DBi&X^!(mc$Ylksy65QP^ggHxsXt*%Ogjo&2)OQxf^4kJ{jERB=rE-`mTDP~Y;>0ZDiQT8;{NQHk8PUSAheMHItshx;dXnqe!RhVOf^XLK)B8WuBhxnBOvK3?#|Yz*5i6YM7J?&ytdkn(_FTv0i;rP?JBSMiL#|?8gAaU)Hz)|4Tlu8v=h6pYcdHMG$>){~iwtHl9I%`lX7l+C=AMJd-1c5}9yjt5DUWRwz?g=O=5Jw)&VBrNJKq=4Ws!k;!t2Kmy>%D#&3##VY?jW($``LcsyB-a63Y*;c#(?}*48q%aLDYm<Xju9+d8>XU>-nA%w3txyU$Az=mH@#4Ixa1ZEer7dBtUl7XbA4Ro3kLurB)in&I%|kL3N>zh?_uoe*r7Xi3u`LPZsvmxsQpV_NJWw+9*j{E@wpYC+GgQ@6|nU_aAGW*H`q$0WpVh$P$h`w77g*!%eq7w?k<{R`q_!vi(XKtEX(QNBF=L{y|@2zEhi2*}Lf>|h^}<h$o=&<lLLAu?$g=vs+;yV!8GHYBbUjq-3umIbnT99a==7{TvAMf!t3%sm3P;9x&6TfUpkCnaU~^<myjJ7p5O`#q<4N$x#H3nTcB4i{#y#!BdJlXnoVXM%1(n$AOl&36&e(Fx^jkCW4BryZf3%GSS$)7L3ij94O!gJ{z=P|uAu10yWQ&=4klNZaz@_2&L8$&=Zv=A{UkO&3$%1Y1*)DqfNwJrcKb2pGWq(iT2O=nWg<DUcW+iwsJmGmz`fVzVogY57K08iiySBy#;#8jxCxGKNb4B@=+-w8Aat&6Av}u@9%Sufn1K>`+eQy5GEMG;I|tc+BlZZw{2V)#a7(M`N+cZqiRd$0O|-z8(IzeewYy1S(3mkpLLC!XNQoxz!aH{l`_^vv>pzxC)?wr~Vsul|VS~TPmMR-1Y!+c%$~jb#BYoa}O@HJ4%$O26;TaO>UJ6rBjQ-jVW$tfelz)!N9z2LjR9dr0Zk*huCkmre&km9Ci}d&d|+<zfQt<764Y}y6)u&C3Rz({V<*ZhR^)^QGb6DJ2eFab#lSwq<VGp!<-abqNolqmvT8LJd&oGhOm%WbheKb6F&-=GS@%Tdwq?anO-ehZRXDkD-XZ(#(Wm{j?AzBLZGB2??4OMcAM*}?P%OU^lcYX8P%tOZ+y6C4>5xh8h{E4gdT?3T7v1S=g7s;bHDrS;WfY=&PUDgKl&(I4F(L~Xhs|}XOalw&?Q+?%+>ElCp-^`@3%$(!uq-UT=&H|?4ar<W6I$xt)`MvIkW(~&dfQMQcKJyOSbrLhN1qFY|Q0RM4`hpk1Ev~Ri;2QLNP3u_PIQiwxOa#j+qIXLjx1tl<P$?!-=mbw(HS(^^3o7%2}G6Z^-+4?dL^b;U4llzCn4HPU&bO0fe6zPAz6eyRH8XOQP37At7BT<(RmmHZ_M;<J86yGj{|U#z_G{hZfesq+3^5X^^dAF+Q4SMFriwiBf%bV1t0MBc4Cam-qlRw1_;Ymkk2@cY;DU@x{&xCboaxbyYBvZb7R{>w>ypiIF{uf1E8en(cw(o7Qz|O-DcY7+H1D_yT-zmtnVnfX@-7B{-jQ1^&7c`wv1L<nsEm+a&x{<zoZsSjUQjEBpdp@T7<hU9DxAS~k>#i~X7_LNlwubacjv@oZ6Cbqp&0>=&CUJ#^X(>8W00fW-aftR0Q+FBQpu7(~*HOjKMu$D_!L+I+<M=8j_qhzo^u*#7GJ&LExZV*LO56MUyJ^h)|WwxP76A}>d{5Cu}J8fSxQ8~TD7CPW?w`ikS8v{Hd~_@bT9qmLI)i&BiN0b$&z<bAE9(}VM$+#?wPAA7|6qLF%@#O$r`97J?;IEbs~tku0^UF4Qip2g}wp*jW4QfP5Bje<a(oAQg75+MZ@HVoC*kPXOE*-Q-El2tT;2_@Aby5U&pb9nIISW9H`OFN;1YD#l})vtWuhR^#&*}^cCOx}Ay^`1RV3UR9d{>moTvLm(@L<sgExSmQ+qGQMn5Wm4E#;_HbD{&GAl!FYlp~K7SRCmX)B;nvB_k*UlxQEf4W(r;StO8nypkwH#Vrk?jU(tyy2s%Or>#W)fy}!X^4mk+UFzZIOnFm>zVn7KC*UamJSjym^G>uUzfM>T~wUeh<0NU=%quC508p64=*al&5+&)T^Kza%ew|8~fJ>hx`ltwxCtbrnD_zX~U+co1iFN0;t1|WK_ag3yR^u<w}+*gHB_bc~l91)bjZN-F@hioPlfw1Kr7*|=WcRck|xbY2PBlFn^!N%XM_Sd9`XpE(EaxyOwSL2`@)3aA^32UCXLT7sW-hWUjrJgJwASL)PER9V#l77d@SXoY)dKeo0fUgaKA{hOR*#ZKfB3h2Ij5D|w{)51f1{lXd94=O(en3@9AkIBxoWaP#fOH0<OZnK^dqE{e{Fi|Q$cFDF{-s4J-}EdAoux#Bij%FR2ue_il=KCJxqXuVDnlEx7ao-%msw|ke(uVC+jc_>e`=CBk=deC7?Qs{G*|cMU8m@sRS4|4-wOY>;B!7RZ-svun$UbXcJv_fJacJeTtvr!Ke*N<5z_KnKJsT|$&E;e)9BE#1R9}bsGvE9le-<%q99uGLc=W6UzBe|YL!d0Z3=$gFY^bO)N(E@4gzxe^_kKQ4%FDqNmo?!l#EngKt^WnLI5DXJ9;E*?he=e(O5s>lniCSm=9x*QHX|0d}pSOkIp2j*}W&CjSAVyM{OMJ>EfE&M2@@@B6|#9gojDg3gLeY5<SLrY)0W>E#m<x8wK2+i5kJ9(ECM>umEDhBm<?ZJ=sY$G0JCxwZo>OC$dxLFB~QY-}L75$<KZLAdjfI(z)_2Yo433!(&yccB$bvI-$6d{m*FcpI<%otHdN<ts9K^@zsBPf%gqX$)xx3y-e*43l4AE0}aj$6tvrbR5;01{d+L?aW^uVneODT--9xoy{5PHx}~<X`;gJsj!~P;FeGNg)rN@^1HEYgzNmHVZJmIMAS@&v*p5BnNu@o?A4rO%Bc7F(KAyn)u*!mW32DfQ3$}F3wTHv^L8tyXo%I16Ee$tSC!YVCqPYI$>NK|9p+9hT-`=nP+AoC2d>7~`)6~^e{8Ahv;B>JX2Sgbsh^kpe@q})13E18rcq80nrEZ`Z(_wc$+$)Ut%taIue!Gd9lyDKqJ;QRAsm7!u*6HtBUCVcGIl9DBT+d1=Av>($OFx6D2&36nCE^5)XXMrAM|ae90)o_>ua#n<WI!PZ<)D-NMCDQRbPEbr7DL6)9Cs8xf5J}T+jb)MRLo9Fus7{`G()UM*Et|eQSHDK;7#U7-`$ra7Oqq|*Zd=Oe8r9aCYQav8F*H?9<~I=AG!X|wIGYV0{BBx6V<*WGKiQItn(U@(vliiJfOU8dZnqMXTU&K)uX52V>!nu&yW?M-~I7CTGj}&2ZoK+`KHS14#AU=vSylj+nPE4@I|o9j4l&$0zF#HfKBF-7ULbU+?qwby5URzPG85nz>640i&iv9+=g;>%_i_}iV(Vfwli31FJgoZOv||V_(;sgaPwb~gtg4=vef5gwMt5cN)DDlTCJvaGRii>6vU{~bn(OsFDAZ|&$pn3?^K-t4_F~2HR0<`A96$M$J<=U_MrFc5Z~KPps0gFNFaY+2f6af{LoxlP(gy6B{~_;O?cG5Ixn8$4txXJNvntPpwnkx;h6)tlb6M9?EJHXdpo@fai>nabDnhY#s$ml&9?n<jyfLUgp?uoMDOPpupIRYREpA_(iRwwE%Gft0^dk}Bb!nM+LsKoFcgfv_SL5xoGFWQDcOYJ(|u%I;>d~qTS^Xzt<J|pVd^<?e7_f{ENWP18Zz=MhbLPSDK}gGvw94{<}i<YqwfT1Ee8RGaONF^tQXJs@7vzycA`jyy!DE0)Xu2rn(3%8E1Pn*#w}yzFz95nu{<&S+=0~5F^J}&mTQpztf-s5DZB@18O_V_(AUS4ByAKlti}041s1%mRIC&$=qn`)GTyOF(k6vb3#bk_BG@<a#v{7JBzIO+ID1*mB}XMN<i}{-YN^yg09jd}h4f_;JI0(O4CXWL?=2PrnZ8moL9&+>G+3Z47N7*k+6yeKs}Pi;(h>@I)U<_9s-0Mg`58x+MA+>n6E6U&Az7wiS%6OvtqgdF$tat+a>9#`g=Sw6ut8&0IMh`42V~kv414%NkUE#)0}aR`6D?BFnzu$3<LQb(c@!U$j>%x3S1onPZ_UFc2Z9sXQ@=WQMi%iIPX8G;8l8^DqxvY-$(SO36l^JNM76v{==$#9Tw-$_wBYvOSP^zpzKtVD40zc{Z`pRab4nHk2q;l-w=W{ZvL?GEO;%wqcwhz0N-Lwb7|0H}#J8oy@bxL(hyf9JSa0FDWj2d*NFh^d!Z!-fi+WMC(&DF%bwztkXB^2iH2Fxkop3SQ+>&GXuzE0XNBIIz-8|1!D}Y3MWe~|9wg&wDpj$+BF5nEt^}%urTBn1Y;#(N>WN`%u^n(wzYX|m8D@T*znQKM>7v(KkvLBsT2N%BsHh|wGTwb|`nYRxc^w&^4;61(2VmXJL7=e-bgXAc?c&V22SL8D_IG9{Ao6~odTEj-ZtyMOYZ|W8oIQ<usWGhU`l2)~p6k-ujmEoK0Tk@Y!BwMt!$zLQy%di_G_9+0oQN{@iOLb+bK=okq8imECM!{B0svBGa=Ri7&wRfNy;wp|pvlavLM+PnE8<JS}j_y?nh}+*0?C7kvWnfzra(usM=400-XQLF0DqlGtAk3;ZTF9^N&N({Aj>W{G3KR%;6ij)hp&fqbqU8NMhp<q_l=z{{^L-loK4)%c{HiD9G+RUEW-F8R4o41%%6Dy^6*5{-@ZUi>`1DR_Kf(YN`*bd&fidXXkc}q)$vj+_2xsThignJ86Se-zi^LRc(zHFH+q$ktkYq>w<YHbn&2#r0$-k^!uv1Q0AuuTd;9!+va|utNQs^bc!16j}L10DVJ^W9M91sT5>r=?ZE32<0F*yvm-ezZ&Z%J${q{dMWZL1E65R!MxQwe8oOM-4b2ycR-hi{`g8+F0|AUpyLGX!W8<dO%%r{>o2$lFXTt}Q!<BM@6R#~7j4;yMg$k}*hgw!#7q9sA06&L+hF%q1hHxr)DtDf8M1CZPpOb@HaQ^C;|fFLFvtdT@;@3B2jwQ9;JYIfbjMYaVx%pad-v7EWvP#3(xC(%3%d=HnA$sg=o~V4>@UFtu0RLstQ?)IvnHIsoSs3r^?7k+3qO?Jpnar|CoUBB3CX;z0w97H@<NL2?*T+2WrNUSOaeCZcb=uZ~)0l|@E|#)~rEFY8+(&YzhiigcHStS$M?*;q4z;LA=#^lcNjs;vT|_Eae++zA_?`^baDiPX6*5~e)sO6?tjEI!)?135xpXd6cjDtW<(SRv7Q<RFEyE`(VquJTwbc&y?Ezk?VEAXJa+B%3L%yvVnjgvb^C{+cs6<?=jk=jhDSiOup{vx2g8GSw(W0T)8A6<qmQa_PN3&n$s^8UdI6XfY^qD8iKY>bkwsp1t4HQliR-*9SV3u?&OC98^>~VY5gCIg#rOB^evUiaDz`3HqxFNAxkQ;uIpT^fz6nsmw>u(7g+BF5-4##BYbsw@7ip)<luilv0w1`$%lRZ(@2u)umLc+!|4Vf!N3WlJ0#KbGic|AxkO+rPqc~Z9RWrs6y48Q2NvTd1PWNPr>KNiiHwMPpX}fV$`n9uw+|=qIx6}V?%EbZSBzCG8~5AXt8Dy^J@^1Zy@l-(LT0<D6IA?y&Sw3UB{vq>>y_rft1i&Cz-ns3h{rSYZGT?cDLphM2ELPKshgHJ(Pt&b19c!a9ZOeHwg&85|summT&&(gcwCl8{8c-h&prXuf$&rpD2a&=pl*hIXU{&Xxq`$3b36DMPOgu;qn6&D-e2Z<y>eBi2gyR9tQiwmJ@eebRz#D!v{-}=XXIOcU8uB_tF#KWqwYf9;cchC#eI+!n?-MW3TX*v56!I&NUuzX-fmJr}%-Hfw8$c?xMOk{%M^v*eDavkFlgdbDlrwVz!byZ=-`ij9w9?bD-{LwPSNhZQffTDK$v6NX79%WQGQ9%xMU6y_wmI`A=3`2Iuu=D=ecvYO?6-JbiF!ArdmK+X^E2Pk@8^P9@RNArGjXOqe6<+Of_^y7#`al8CVS#h5101G4czwv5RD3Jx-6b6H~LtY~C*Sed7MI|El(@;_wzm;A(vEA3jKqO;<V&UH|{#?|l`6QbM<ZABXKd-N_m?zS!iaoSB^cH}00=rZK{UqM0^BpFFszX(YFKmja^3Pie#5R!%LaYS}Cot-81Q!#}4&8_9jI&0;Kxu)q$oY1S$*?69izC9LE8d7!~EaEB~9vOocvBvQ{-XguUCxr#{x}gj!`8yNzc%Q0DX_^q<@b4dx>wnoe;hdeN4%nZv;pk6d4J$ATxG0utD7523)vb^q;>Hw7tBYLIXAxYe3CQIcM4tM{Bj<F<veOkpd%%6{H7%tJeAjOqC-!P!7PWkh9R!shPy<ts4$Rigr#CxoCBd#w=XVV#0sFpwVZ$qoGe`{Xj#6C-#>yK26?=~&y%ol$`VQ@5HrD}njZdBenW*Z}G+6X1V$}RyZBD{h=4u^{GPKN&LoGcis`S$ioR5kZ;^ssJV@>{Ig}U5|mIOTo1rVexX@w6Q8Te=y@%@^GP}&SL$V^<+df9JWUIt{@TNk&Y#dJFk6}jDZtp|8ZZc!;Qt1W-g!|Q(*!m)4%n$`0vUL(Ns2*Ap+q0>|m^9U43YCk5l(}hz^bGlstAHcWakQs7mV>t3chQUT&@Q$n7Q{mm$cYY$1fP<F%YUCW@uQ!<zE+G{PCoi*<-X|UwUv~^<JWxvJf3+nQwmXJ*XZIPlqp}WMH{(T<#LU83f~(5cP@AijF-!5Tl)F)Sa=sNLomYPZ&R=0ZU*$cx``czW&h7FM>8MKV1oQZd#3Yl8T8WAUo@t13kfAS_1JPc%s3HzDe~EZ{ng{T#qZ!2|WB|s0w4zJVXQn1H@_z4g2IusPa@BDs^fCYSMtdKN8<Qwh|2r?GV_-X2;nhI^KVmsBpRx<n!c+<)A|M*~QPQWy3s7wzUG%~V9%LZb`6FUYI$ht~Pw)43R&M#rj5loJ#C5I`H|KJWcfpfpP|=^1<Q?XXmIHJHCTQhr=5~XZmBP_8Cjv<Zx0(y4+g0L#<Qvr)r=0=#mmZ3@Q0X{W)h)5EFEFeFSD{qvXwCNf;u_UAEu7To*yJddd*g-k{i|*f+OdF)L+YG}P4mP8W_hXOe{klXa4SOz5;SFYVRY#yjY(X`E+5K!1TGQZhJnVVnWcN$qkcR`bAE+13lt$#R_^-v389GT@}@RT5K(FG(%(SL;vax;gzHlP$Z(9|k{Ax&<WnU*t+Lqt>d;)>{7nLAl(df&j(|8%n%?_$f!6cr<0KDE25+?sCf55Qfp$nzxhO=*6I)mAh96ms6s6q6hW-V%tykL<7d}kH!h^U^CuZ*V_g+Q6*)M;Rucb!LHPEjfU3T5nS+51G*F^)$Y@GeA1C`f3z4)3ir4kJnOO0c-Ne`7kK(}p<ahtusI|4&y+4x$)@)!6Kmj1zxaxIkez+Ov=enGrraLJypKauKQaH;{~o2PjAynt(oiMvgB0V9AkQd9;L+?+Cy{iiaJC`%3{M(Wd5To3{RXGN@=+PhZC{4X#zNB3$j8TBi|kt|K1&`qE|rUbHEI3P!676>E-68Bf-M<YHV5%8m4f&A#84>}5zA?gznvtx0+JXT(O51h3`*o>7%yZrV+K%*n8bd$^V%cXLgZCuvaYQ?BUlIxd-${AV(0ZLYaP4m0W|3!L#T?dXkjPkTWGOWv466rA*nHJ+3z~1V6^kx9pYL!ARm>7s<^0VBY1Bij_)~lPdn6{NoQc{P&X{PV}E3HHqjM1m@<#C-UpkD`GQ`Hl<`9R^HzrTs8N-nch*GRMjRKiINj$$SsgP#4^>N?kY-9Xz!EA{nr4^I1ONCMAAbPHt@AP`L>Q0j_aPz*Ud?l!^ABBm76rl&w?mSlqXC2%+OY~1{hJ2g1fxLDA*jx+&o3I{pUwhQFOx0bN66*HC3YP@>rLvNSUn+{MGW0b97{)q9W(M%>yD=utUnKgu6^jPijn(<Xq>X%m$R8~>9G--SWPgxb(%Cs%Sr#Gmsja1Cqd0&v9siYeVDv_EaR*RG1Zi3HcN1^UjJX-v(V_3Ox8LaYVLf83(U=(Z?r`Vy3B3BKK3%Y2bu4)t%WCR~^NGRK;q?R(ftZxd^W~5L?Z4qerFUPor0MJ6zI}#KCvM|HYR4|^72X-gx=ZzYYuYx*4a6dqXscEHa$GJsX?va`xeTA62{R%LMxfq8B&{cP?tjW^cwEFec9S^h9SB17fpa}#}mg}z>zJ)AA9%CZOFlH@JU>h<&lEd^diQ>eG*}u981p8Wk!QbBxhV~rmT)e@Rdu;lvj1FP&XUuth4|So3i0#6V)l%rP&BI^2%IFxrAbHOJQ5);$85;}=#Ho^9Qbe}DG8dYDGMllNjJ5$`v0oAFlE8r=Xf?z=&W8<&*v_v#IcW3)6UU1DQMjBlGbfWaD|JF^-@*;IQ_zTDNwQTev>D(Xu3PoO!O?R=9?slVAIiqy+rh%)+fyE(-uwZMj+L(o0GtRPY)lgh@7!_!CI<;4-yTh??Bd%87>mi*MIVHjK*BYM@KaZ;4ZJ@w{BS`05ib!P2eox8BT6vX7mVE<qstH3f&xz77vl%p5k;bK1jrDs77XadYjI*3J|0!GF3HOGf1WG)BZ=ZB>nGzAsSmPw#P@qDawhE?ijJPDR>noFPTh$%Ybo*~jE+~r$p9Nnyhz*uzSOh%E3;mP$su2t9D)ssB4we?lp&H@!kj;7BKFGKr6G3wE}=RCrgaDKftlC|+?mwp0f8FBLg<wfpv$7N9sz<VhTMNhw+}=saDReEGkBIs!K~&r`gC-N6qD4SZjwu=h#7)HU4|TgoFyNH=|_&j>`yR%sFvmdY}MRoJ>fklL`SoQ`7@XU@f7byR_N|V{)0x~P#pp@am+(hL`Be~y~AZ-Oii@W;Q8{MINu{K+MD*^Wb|R^d7w_()>|bhJe?%ohshsFNfLhGACuKRcHm#PuK+&5PmM!GR%+wosuv8wKP*zAj_skLcH><wV&@`amgvAwt+k6UDM9F{H{Ire^v>d4St!;&3D%jd`9Pz79x09kZJnXzcA1*zZdN&P!DXhB`q<llE6u8JOz67nW*v1U#~jaU5Tp5$6*Qk7+E-6A4%EfNyz80t6IP-MasU}m!x6~7vC!eUTW;1@pDqE$R)_dHtUU8$qi143g^4JU4N0fC--n16xi7A?ICb0&ZKsQS5_{6zf3W`y$TLI>bFCW&88I9!di-92Pl16L%5~8E`??VL2K@-M3%=Zaev2ER&;=UX!sFhsoA%KB*twfPLsmW45GpkWR7Zq>MWR;G&X)ZTFd~;``BkM-26dgEUBYj8cTlJuE2RX^J3upv-J-KN<X~)#>pYSJYRCHgffYMqR}zuZ6@Wk7UeCjbw2KkXWF<3DP?Umdp~H5`DNE+>n!M<ywk+kCxYcq>f$RYposFu3{inY~;^)<oLK~SqKZK>g86ZP$LE4y;l79LR*F{wxj{x}k8rxYHxhnERV#-<z4M(8WB;)f^61{R10k>|lM?yXw2}rGX*(_5Uqn=Ma=-eA=3ce52sItVYAk7qil#jC?P1I($#H1v*SBGyrsafEGG!J%XBU3E2I=-lnIhD|ywh}OCOP+6+Ytaj$<Z2V~g+CfpnREM1A>Bm8;B}ggCKo+kS_;=3%^68Ukgh9LCd25&6LH?h%S5@@d(StJX8Q5V8})=4I}hL(kBwT-cEvUH)AFK8z$O#q2ENjRff>;_ywaWTpqwHt*%_KG1?)r`qO_BEb?Mf3-7X2$>DxG&u-X-UIo0=vbmz`RDA`w|ZV>RKTa3%VwRfTDZR+$D;uY@dE_138%XR;&uqBDQ74lApH(k5=m~L?2LeNGRmYXZ*D0>+Iq(1Bb!U>=IyroN~B`SZj1{C>9yqBRVWSPf!<zVDqWj;~83S@K9T3o^jT*!rScyHL@B|IkJ(lEnF9TyQmLsoqV@NEpxlN`g#vU9e(QB|i3<^Xs?)dL8blbM@Wsppv2F*^wlfG5F7rw1MuIH2{7Rh)MGu@vTv*#*1^(lHNadL!!L@1ivu?HBaQOIgN{xz2<2W+0DL@M6D1{zOvLhokR@yAIVo_d!?gqK0r1S9#aN>9q6S`BgK!FS3q@enD*6L0lw31F}wy(JBXVneLUs5?71~|9GHlZx-d(KNFv}g}4f$jHI8L<v%h%w}qAcAJq$h#tZ#O8Ib_SoXv@OuLuyn7NF>?C0;f}I`*jN_;KR3SRO)UF?A=7B=KakAp||tq&r=5Vs{H761X$I(Xx64h`-fBVvQO=-X??pp|c|#{#Z8F7`~mP+TkWw;?LujyF6eZt1LlqK0a>oHn>z>jLU>_ilKRiG6;~MvbF6BkipBy$Fx+#Y!xCYT4Kc$fJQcvU}mRUnIM5oP`LpQ%m>F>J+on14ApJjtqn3~c=6LB@1&KLqW)INgUl$TgjLqjfdN*Nr-3<IU~=D8Ltdind=qvN5E7{>Ss{N8lL-AQ@aC;x3%vXKV-Bx953Sshu||C^;5dF?SDJ*&$h3Je?T~O{2$>pP>x7w@Btqq<%ji7~&Zo?&9~Sf>%>I-~-GN6@eS`HvYA+gF)cKj3HW}MLuOPkkPmlFVgVi~zk0J=u7iP491gcG)0yH+_DXx1e$7kX-F%oKluy`HoxAgfEw#}*D21BS8oLa1k29sdeG8YEGg|vdn9LIJY<DHSp@tBiA!MyMRK|LD$)(HaSs<CCsh=(Jv?bdPj#l@uklz-;Tn8-g%TDn=5)yy&KH?+&pz`M#g=+j|Ij@7M^VT~o8t5rC}NrB#v`KVv)321|2KMX5w1BR0fM5?jfWi1IHHA7M{@q)pJn~Mn{vdgmcC)|MH5eJ5~7#u4zfK1Zb^UF2GP)O+nE<=1K$|ez|7$W9g#^OgK&F{^<<_3-C7Jc!~m(!0TP=Tes>+oHj9AlryDt7&H5Emhjs(BE2=Mh)XbST7+HRHI=#66?9wp2Uu0t7<}J*DvpTL!i$&`#vQVf39M18@uGUoJ!>^xW9wmjcp0rJYR9PdPL_YZu)g5H4bgQ^8bz$fjSUD8YL(t%wjVphw>x3G@#KS%w<%lVT3|XiBZZZH5!;V4ho`CrgxZEspoIZq2tFXV(H%SpbH0-s%$`krOCFZuyWB^?<hNIFdp@>Vw}|%$nMg?Q_#pVM4^|Zg;fFS{V~0Z_!r+l3D|7RV7pVnaf6KT{I~s799T>kdTi{b`agl*dDK4Jg!F~(&p6msA6~lU=olJ>?Hbrw%?xpg&C%yY%S0g1nq7(mDvo{w1z#2D-BUGq&P@O1apz}$Rin2|Ne_$U!K8EU6e4gXNWjljjovP=`qGn!Ah1{jylt*k$A-*4VHwP5YB!CgtxLJhlbb3OPlj~50Ab1Uh&AGyvnOVlEoMp{2+BpwvlYhCVEMH=ELB?3%UEwigjr-Z)WQlV9Gj0eo4OIaI_{Qvka&&lsJcBGvbV@2BWOvx7m3dE1g)&GpB!!3;rww<rdzyIc-vM1hq7}JdSD+J{%4PCwU@X$sTJ{KsQ>h7dzw5#qcU?;IlWg*KszOX9+CIMbdcAYeg_}+f87uIT}n+L4OeFQ2iT;zAC%h>{G{VzjnpSyLf>FRklepN*{sh5MfmVSB|>OZ@@-LU6@lP$*_@xkR%zxKEG=++-Xm=G-@zK`Q<fA?tcn*X;>j*!rkQC?df&oYLpw1G<Z=~M@&Sk!lSf>jsQe5GF_AEVymv0L58Q<g}&mfY7vvbV&Y)ck(k<wO6((%CmLTuGh80!OVp(6swsWgQB;4!j71P|=X?+Ya|-wm1h3X%#P&3qoJ#8UG>w7#Ld+$4A)KCZNeXaj$su$GN5_tmt4?K&m>M+dlvx+}h$%uHcYjw6Y7i&goH#kL?CfHQX84>*HrawA?z$O5jf`Q_KJ$LapS6r}*3w?9-`1-SnKJn>4rb3aDI12rL`Y4UZ@O6!2e@<1BCU(>H3DAUcMpzl<j|HV2~7D~r==?VH-Lk1zo)8N_3&7R-PRSi)ZnXBUT9RiGdo8qr7qsJ>#00LHbp8GdwYRzAX2&4_V=jgFt%i(C(Jb!SKSE3>*4yeRV#Av;CGSoVgWFpivap(-yf6>Rru8k<kxy%taUv{jDpB(;OKO^8n(M*E(R*6+HUP_fSg9wC9Si~X)oE(&th2c^MT%h`<vAB)lvUC45a99VySPV;-pg`xlpDd#_-5NmdTT8qCFjk2-W0$2#{$6IWD;pC;g377^tv3O1ENNas|K#rf_1rQc5fFX6k0>%<i>1rFE@}8Czg`t&6u*IY(s9`IeCjO86mIpL1OrlLw+rZd?bONcY6*r)n9YYz#UMHKT)sjpyfW<}B=`4O}d4Gr1)12070nzT%++P2glOy2>O7eq%y2RtDvFztSZuXbhXjmo)Z3(HG#pg>T*>Ucg-bSI6aR77zq(LEM|I6yTMQp$t;$C!Oea7$61ZZ3zk;>pm|DI)a2&opRp2mt>(Qa`<BBisoAKH6|i3&RpjK>vP}frqe)kd$4(B$0!n`j6c|M+v1Eyyo~dYrszZD^JOQh+_M!OXIv+O_bX#*xLjO#{O`qaCTp^n7!T+v#trL1oeP8gUkBFjcAkXFBGPI6d-Ek5exy_Ixb^^ptX<cKCZ!O`$<ni&n4f^UcjMnkgBH1mU<k6i92;q^@3^Jq=vEtZ-r?3GdPh_bL!@@2uiS;T8U5A~j(yLR$;vt2=^p+7pAVru>47M*Iy5XKvxyD$obj**FmRi>yNQtji%PXia0;5g6Mo+WQ-6smy;T|5nAjH^#w)s(9Nvg~e4xwLpl3kDO9j*${nDw)X?n0KS(5B=-vDINvUT}s7NpI|uWB=%X6OvzO1+LnSaD1}3CL?qF+e>`0P=MdInY2z$`d@hL{>5}vPfx~#vB!5vta<7=%RMh2?F$Fl_6Z1Zs%iEFVlyC9R^j4bT|RG5!fjW@cCK^#vB=!j})TOUCOL?*&zR&1EJN!OG?%gbx({&>3i^n!NSW~FXs2#(E@lL1~9TShF(bdlyC5wHbFdOhi7xA3tR8Yb~%o2z!=Nu9?YxJbF5loa};YCuCmM90{NA3KX*Be>C2MHB{ndA!7jn&n`lRlC#}JcYD&5ztW4#bU~REmKa@dNNqn`Si^n}oL63t+yY(j^^QVt?;)HXl?4L>|Km)fd+*~nppUNonXV$)<h`wQe9~Yf1`Rv+bw;08zYJ`y?=03WpLfExJP{E{kB$RP8sifm&z9cchM1`Zr_*NF0{rROLChf>B)WQw#`B4RD02)|~HA(k)y%y29Y&Bc5YMH1I`j{2Oj>ke1<z@0<ht*oI&}!e0IyWF?pATh8tpG+A#g-^>D+Y9{m7?tIBf?p&bfP2xV+8}5f1o8d%YW`Ift(Np0xSc)Fh2MM6HN{3J5A>IBRxVb(NvnvXVDy_5{>$fzV+vw&(-Cdu(F<Em*8f|Cbq|FgKV<=VKf~UmLt)etK3QQ3Ds3U`eK68(JX#q0@!D~lMu1dWD_n%Qpz>ZhIn65Zey{r7+6tZf(?`ab1%VpD{2bg66Am$%4=kkNUZP;F$5prZ%3t;$`A7L9~6z%&ou02ozqJb%SEheO|J+$&R-}j(6C!$scXIvyg{!Lryri?;nP~$E%$;rP^nsOWmpW$#MA`oNqhkHtr80}(lK9RK(hrmSe0}VcO1vW-M#!WoBGXb+lh$6%HUj4Tn`&q-_kjh#F;<YGKBU+p{Jl|CbRrPh6km~W4I6`47y1+yhGt`%yAu_qoP@y<bys;>yp>v;B`?&tL04H=2gJ|2eH@iP?9%(Ge3t51vq;aTEZQl71;m0l~4IPe==AOANDYUfM0&>HdzSNZzzdF7os+2HFB_0UsXoI?=|$}sv4YyAT8@uQzf0p<De*)pD5dJWTK!$c)mP{L1pSC<zY<%Es6pqle0iN9EAeHIJ+iNXXn4DnH$)u`-+jA*E7-*vTeA0PrUIK5zeCm+|D%&ETUs%`aTZa9vG!VL$PQfHNIir%O^BAW-o6<Y!B{nfMILEw69V{s(iP1nh2X)WDXROd#ZCGn<p1n5e;6dAUK9+D;z;?2UMQmYCvnDW~xAm(|RiK?cQ42B}TB09tY@)eNUeh%lbu$vHmv@h0pb(h~j`q5dqDQ2J;$A2$SW44}Z11E{sk9v~NrbfB0Tzgdf68AcbiTmdI_KDE0~#URBoeetg(WTX7)570b<W&{uU7)H=l_COT!R`T~1)Ev661*$l+pAVXCi1EW-fpp0Wm-RtU9{@_EQ`PLTYD26DNW-gPL@DxQo-S*S?tNp@t1?a|;wF%SAr51nyL;F!qKXp)uo-;#{-G_n^c<ThNthE{%K(5<WD!=_P=YmNq<W9Yf!&l1*is3x!q^0cI52LPz#UFfOjIx)?_&Sz7W@P0KRxfs<U{mji3c4N9D8Mtpd7krrNl31?-niS#Jn9HNqL7}p5Uj#ttl-q?80u7{LYSK!aerckjydLi_ag5|DKmh6&e?1{kM%p^@#PW<X-(N)7uQI*OCYjVIDQp!#nTzwhUYNum6JXw7=^pl7CEI0Q)!EZ>N)De9Tm2I$c!1REaKhW48@vaseEd?r{=c=AB5o`6h;~S1V1FN1vIu<lozsK*THb%FR-xp*`)$(9}E!+N=GsY>m~0?vph?-dfR}%5aDg23B_&gpe}#fSQ~M$*EJ>!#P<jlju2`z^2+{MzJC}!f*j{JwL@<cv7%H)Qmp8jw;+%`4-gx(-<doD%B=`QK`}oHM5sxYRJ6v%!hT%6W<hcazo#-J+#Yruc{rTUz<0u+P=1BG!1$oaxV7{T6YD4X;Cg|GMAON8*ylIGZ~enYZA^kUZMBp!r>fX0M4WV&iUNRXjJe#Lal&xA=q{EA-JGVx*=iLmc=X`#$lfO*KbZlXpu%qi&FHa-AqL<lI1$3bpi0&%vjBlNeNNK+D~jIcpUGyY8ngeADwh^K1}b8r;hbpdyA!|y24%<tqsXV0kYlZ3Y9X4y!2b~uYCeIoE5heYK4F#7P(8;HP7iyN=qR@{x4Qqyy;UHkt5EWbLTEV-8QKCfu=qq-l%MBMC>Xm`Ki-nTT)T)Fx*_j39ldbd2ch!C7?}B<{*H82z0m)ADQj)LxDbN`wE|jKzgd)1tIeC2==HZTOWLWPAdV{scJJ|TCzdXCQyL8u_zw6#oB;`-+xFFIaGoYlX!$KJO!fXVA;wAWF)sF-<Dc+)H&*fctSnw?kQ&;cHwcsN^D8ckmP8vJtKWNa>x>DkK#Ea{g%2vo6+c)E;qI3gL4@Gtg|8K9;NdxiLY3mF9T$%*cYN*Sha0>xn2ww?o)wQITzubNIWOb7StJ$aAI4kzMjf!KGT1D`iY6<-L*;973yt_!SCS&~qk^W<4rbDK1X@7}Yh+6tj><|ZufXVTgxxBzk^sy5f%}kZDc#DFp?N-rocD}T#S0vBBkmFsG+Nwr`+BKVIh}*_h5f4m`y`&D&Ib}zp4gL`uQ-WE2=TH(i{WKlE$4BL&nsLZCBeHLVTZ_@_;o<@oNy_lVKqZTZ@Op!g+AmZ_C;M0W*zue{JVLhAFcY1etUqwfdsb^;)!OYIjOoFv^9dx#YEP6yVR}m$Q!zmeKdRiX6h{soQPb+wXaDSIMH;~i->FCHP2-P7eo3|f35M1GY7?Ga}k;HuS$oT$R4f=AYf?HuOP|xIh%A$wMWhpmX1DFeCO~wyC&Lm%lLu_Pjj$TLaT&)QSqZ{ClAZgfO0d&y;S4BXYbmKc+_!|7Y?$g6EZs%-~aaR;#1ya1A4HF22b+S74B?&ZBn9|Vx2a(D_oIQ3XkkC@#Ky<ISZ=U1Wyp4S%OkrO<c84EcotfMmY9g0T&|t&Xa~9A#!-f$JH4YTZHU`${@tKKVz|p8NuVdGEPO`W$;XjX0?c-W%0X>Tr}5I+olwsg2Si8GHcyq2aPsfaiCI3b!02r46yTY5Fx~44`S2AvvQyrqTtJnZE`SF^Ldc7A0`WnjOjdx8HDfQqrenpc3Z62E5z^_a=QhIfG=z?r*-b%Q+`ZaPX>*q<(*}!eN*}?L~vuHGfx7=MLD!-Wf6_Rh=4jsCdpA$vRRv@x^WdRlXR}0Hp)nD4;D?aTQ6RSUI!0tM7Y)+Ex*n?1P)4Gj~lL7+Bc8?e0vNIbg_kGGQ<~RoHGEJd?Ag$&le)}I>;3G5)T|!907ZLAzpOxjXWSY<WvcA`bw`~i1&Y`>YqONfC7fp<$|dC6EVE%6U;m*I5OElYVO2It|lqRe<)VOnEB_kn34^I$VNY&=(G|h{(Ql98w6{PL6WyC+h?@<tET+z@IsIY%>k*aw%pk2bKHWUEI65%fbzGPgpkz%iXFv8kzP?mhP=|5(O&B(ehg{IKNKaP9z$&MLhc8t70hGEy;@$a7#P86X<MmZnqr%10y$xBLy!xaR~tdXZAhwQ`$2aMOBYoCzeVF9E1DU+Ok_1pjtK#aju{dng$n5#HHA<i6!OV0L@n+qLF9*H^&<z~vJx5?4Y2`(C%IO^9$?q`O%vz|^1n@$mRIN(9nF2T5;z4ZG8$Td9THWKdnco<1ZWU(4fXvFz>CP~xVHiu1j~++6wuc9j9c<-GB;V^<4wpY!8Gx}n~z0GeGK`Iu7qjGub8jUN~<Nylb_uc0&HladE`MKiSSJ$h^$n1O090fT9Vb)xLFiz1e(MfEFiWr_;T3GT=15WXCxwpQE#?zw1+63LT;tF#5KdUfmUcd-Y}ai!4I+tK{PiL>R?L=Qpe57nWvjeBG|1878DzovqxbtzO~=9HA7EKu-lZ0qmC5QLHV(X1~&6`JmL<Z3AiG*m!Q#CrN$ADTG9<VqwFqbY6R@35{@|skwfyoqj;9hBh?Kk>A<jWv-ah57X(@BIRXnIOjQFYTolg1Di6RRt*1kE2|pr1KV!hNNyEdzG|RxLju-sNa^R0i4Pp(1-E@bFBVA2Z8M;#uc~I!TB6{*KUt1Wmrr29slA=04f;(rPW)b;&dw9f3Mpn_pvKTW4%Q)T4RvSe$#It%W7_LtA!*0hq1+XTY$^&YP^H+V17uu&#1M9Qi@7|5{iiwl~YzdHfe-MIxh5Zeb!j8cGJs3&rQWil_bP->1fe2JF?;czkTPyZd+0LLTQ9c@>55xJn7=tA3eF0de{}kd!iWcO@Cm<0~Ly$ZZ743(~@^cgM*Bva(A<vEaxSHBN*}yukJUX|^<4e*ZAa8~%$iM9f;)L1rA$pkg*<TNF>-h+z#-8Ab4PfjIvFNiX7tAb-F}o3j@2Ly-N*7+X*;2_7tr*hCE>7s-FieV~X!*a@GRiZjCc(3mOFKG6!RvWpi`7#Gh8tKnT60`=r6d|`zU)aj6_fxW{QxYOmV9JO>NYozy=`w>NH?NrZAxP?s-m2i`FQ09l&5hQk6yCAt5;h2Ad=ghH1l)*Dv2|vv|<Vd`42AWSc_1#l}QZY3rY}*GVBpOpyTG-<TN*qC@3yqYpa7}70MY|Jo15MTO~QoqC<0Z;*Ivy(p(K@wm-0E=6b6<qIew^lAf-yC1*Hafy;H+$AX1I*YTvPwsNyOB7^cLrN)qBsHrClnWF~~cTj}CZ21EUQNw4nE5k)7g_D}%Cx*2E><!QH9oI8IyM`$ViFYTiK77f5cEkLh<?b3p{fTdd`6XEQo1l<jeur-EJNQgyt@lt8I_~wXYwu%~&5GYcceja{%a<_)6#Q6Gz>^S|E7yW;&-5?Td03}L2OawN|J<_|$t@8j0SaoW1x6m0QE7YVoM@a}Z6QyH_PZ4@8p39RP6h5&l-eDHSx+Qv3x~jpntHmYyWvIUAaR!2>$@QE&6L)inNuhLotZW|>b-z|tEMRci`~$Tp>64iZ264+<_U1DMLl)84;jk@J7;=(L$!$Oh#e!hQm1xg7*&hlXj{OuVT!0?T@r{@WJ<yD&b5YZ^9%MB@*W~NMcOmPpe;zLG~qq#MHi-T-1%L90BfMiViAqn_wdD1c-udnH~w2upE8_Wum)+O%*2hV-v@h!u#`%g)?OUG2lx*6r&LUD<Y9z<W$g{V&&&!eu}2tjMHVfNzQeFCX?dk#Bgr!MIuWCrre@B#(e0QIhOZU#nNAqbGIm$^&;f<ta_gmGq1TReh$)Q^d$Amdqnv4%WKeR6I#t^}S=p3&Ys^QGiGS8CvD<pN9sFm)jUAnIhZ$zva|1?5g4=SVt<cX&aV~ja_kAW6%4Np%FIuX=*+!TZjpn`T6{}SWn(%z&fiXDQ6Ij{}EmneHSA-CA6cs`JmYcTh|0cx!shp<0Xzd2S<MM9_fc%j5n+Wc^5b}QA<%x8=h~CT2y8&N-40vWEKZ>W1lWtOUmCUaB4OaI}4HaV;Bq0#bxa-vsu$<q**ag(g&P7dS3Z+qmgBs*qo|==23JK_-iWz_u?QNT?W5m%N5h_uzQ3GD7gqA*%!(k3qr$j@m=uGztGe~AHOe0ES_JL3K^kuYK{vGH+509FgHZ-8PP~s5f*6%{g-10V{gy6^H)r)Wgf82vvX?z@bl`-R$#*cEV7V#}>*-?(io`6bBW$;xb4pCAl|6Wx=MR-w|T%39sbBI{zeTrjThm(Rehq&Bca3wqVkl`C_o)*YQs<yF;RN{Mzf{N@24<{p;lk<gSVjG8te|hLqnxhFV<dG5lZ-m1=8GFxgTjqqG2DeySYFVSAwFbc~;R{=|W-|{&ufcFJI|Y><|0K8w-MP1cHi)Q5heCnp5v5xat&pGJvmG+=3*;?QN`TqO8$oLoJOFiil1DgxiZyYWJT9Du^aj!3e9T7>zCoDQf@%U7qD2u}9VK<m__o|%%$v^A1+DaJa$S3*I7{>m@@PdP^3XrKNcW-Cn_4k)Sq#J_VO0{5PDc!y>_muAqN^DBmUVq13y?5*5!kK%yCEeHU^7gFge5tRjO?iHCXq|k!J+H?>`}0w4>DvZ%@kAJN&GSEFsCMU>bfKe1X$9}^z#|Tk^?l3Gz@?d5&jg2`*`Gl6pdg=WE4YC3z40eRxXr|Lid$`5(>A|k`E#XD3U%v73Z0@A53MXG1*+N>*;$SWeA?+flD2R$7H;F4Nx}lauMwYC@O2j>ZPj<<4^D^UdG{lTz+8z)&|cBym*zN{ieOd;-CnZdHe8F;8j#$38CspvIU^H-(3z_)c`off5hN{Irj1;<b~1D5`tzu`3^oY)veMgmQ9y>m93^@zt<-~FaJk3+KWHEX5*F?yiEn0ek?&;rD`e^)3l7do}r9p2mqV&4yt-MnnAUW>FOJS0B?Hj-&xuq=E)yv8{+PvkBhMUA{dNQrf(S@5J#g4B8uCCucqW;Ov(!CFr68W5W59V{Fn3Uwm91Bj#3V+FgRUT?;Vx12aK-+mr5lU>Ia*#Tk%f$v17RKfm1~U$|*V`ksi0a>!F14cP!`_j|L1oR_PIJk!ru8a1lWS65DSX6wSny6C{s-xr*q9a|9<bEY78<`@X5v)~%L4QO_rEVz*~F$n1Z4{}kV0@(f4gHlr7OH0UjmWJ3jg`Od(}lj31no?j8L`O7DYCL=(d6PE)$D#cwAj^jJZ@a)KdR8X0O1{;{wW)5vSjft9&u&Z54dqnV6d62^ihww0J{)HJLqN&cwumAMIe|A*t+(5*^Vh<_CXSTb4I0>Z9G%ak$yEYtPpwe{AE+%@rM?CNZlNTbm+;gS|LlloKKblElQnw}`%{-3W+5Y`{JC@(HrIP|R=l&@=*nR5f)hT=fi!e|m^6Dj42+3yyBrsFzA<5(~=uk->zAk)&iwMcxNPE;ylDyhBYI86Gv2EN42$zSnvZHM23>Yb7?|5sqC|XR;Ax--0b|ytSph;)y3d5BPpzDV^%M{%*!i|$kj5&_q#1Yj{B}3S*GH<fjf+lx^IH(@1urMw&QY#vgd}bMAKbRv_b$E0!@7sjyE<|N?Ulm*SwFI8ss11@l3I?NAoOy-MpfK5M;~F$jxhpqx0ATrc_+@FNNarct=H!MnawoNd&RwA8LxTufDMjhIA`Yo*VR@8A;mwb6*t|TS_IMr#CXxt(^;z=#Dgo{BeLFE}9V$|<>PN}z&ji_V@0esir#IN3Zy@0iWB=?}tze?qq|;mtoMxkeiO129cJvhmLKJ7xY`W;Pij~L)jZJ3K{e$a3#CYDEpsZsMjdjA%v$!G;l*Nrr9dZaX_Xig~BTV?<LHoj64A&5Av_F3+d^UPutJUG48AYqra^h#A1LV?cj&C#J@r);8#U%269en4N%<3%pi;(BbBxadcK&nlqn+8iVif{Nl?9Z(w9#(^H;uGmw&58NND*EG!Q$?+T5j66LKbCWdd?r1xDXJX1Njf-gYF%atqZ<4%J6Y0>tiXM-6s9J{YTDLwsNbLnb+m|*%R%GSOfRl+sl7y7#T+O?j4n{;yUoJV9Z4not}{17#OGmxN>S;p{EtMnkmNx}UVuUDvO#jr5I8>?z6FoV;I;vuoOW6IY?DItUq&~3qS2U&{S{5!|K@K1lZIdF=`oxrSZNA+5EY_~53gzxi@;2K5rBy*jon@>gxi(w8<waun<Kj$8Y(fsQ+x`eWl9b~o9TO_W2Lh?n+BU&xX`q=*TGdWFq|+xYIJD{I84=f0s~wAHGIoT30Lg}3KfT36O^RBXJvv1PNOKG<@$HuW)c7{AJ9(Cf4GCfTJPy2ctwwkI#oE23wmZsAa@-6f@wy}^5}oqt9Ty{@ar)g>bIfTXfeGYB+%?WDi>%{J_`vLG#e|Ijf+bo;K6{+KCHRyyobwVe>zh1vpi!pxbw!r*Khr~eNd{@n+|o;F-x1nJ)&hKt!Q!8UbncoKavv26Go_~oLurtP%W?n>9hr0q17qJRqX}Tp%a-{@R3lyY7q7E$Qoievpq4GG?z6ZDpJ}bS&1?3e^E>&6j210Jt=D#Cp2L2xyof?IDAIt*e6Egv+qO|x0Mgu#jX7A^)T%m7hz|a>^(yf@+)PLOoiU8Y0!-X$4EQ|QKS!XhGq`#7u;K8nVj5p!*}-)5nE2&B|P?QL8WM~0%C=|Q|uF2^9%w5a|a76-yT+2ofR8J(+GtpS*_O|TZ(8NHJlVf-OsppkDFBq0?>WTTQQAfMFI6}`si6hA)^&WC|Jvvagr9Lh<15<qp)LP+w8=r+`FDZRghhM$1yNRfCFmwObBp=o}tD;uj3b941G^&jDy)fb5s`$+ZxTd0ceACskUhs9<s9#{lWS}#Q*n`FImlxXYXBC*tLrsigA#jdr&Z!k#;W*rft5__Nak2^%%&E>8BV^9bxoKO7to}NrpZrnw8VefP=Z5AvX*ynm{&+CzxR#^w=JKxl#Ilvz0@S@Woy;FWn*$<a?$)t?!H^TlsHdEo7qDS{U~SWtU%REJG0!9A%XCT^!IzaiY4ANsd8~7qryzW-4q1CQeTD@K18792g4`?q1M!FU2@4a7mH(MQWW62c+(KeK<a<(1u11Dw)IFW*RTiBIE==g<Aq-?8&8o@iE)2umFxpg$lRKl5*shEuc?4oL4Em+j&}0ik_!v{jKe>GNa`w#0~ran@=@Ih31$fwUiF|=Pr3Py$CNg`#G|}hSd*<BJ4K1n_Jz10DxtE<&f}iOF6U|o*o`dX!4j#txJz6LxO?DpaEL`PpQ;{6=pI?O>$bPX@2qYEH<|7$BGm2^HW@~N--+wk(`M3Rl|r}H7EExH+7^E<AV{iUhW`T2o8ffbdbew(YXqULrJSgk&6#Nd!Qp|TJ$s|Q!bhQ71>3weNV!SU>qyVM!>bZjACAiIjVyYf~4goVQw!-=VJG}?yx@9r=S;Ql&siZmv>)du4KPBhx}+_awf00>lb|>@*bF8xSK|<dDh?y&?tM-ONCQ`7FmVh{kA=Gw%dHC|ILVuq!~jZ2E29f(s9<j38d{>?$Cr9hX^H&1N&9#GKeR-AIelQJU!LUG{o>=1z&Hu{>*B4%y?jPmoD#w%N8$6WBoJap~^NH>Tcm5)h4zG75+OYE%F_1E3$0bY6u#rhi}u9^`Keu%!h<Dwfg-PG~9VXB#gH`VgXx$5c1ep@zpp9z?*D9lDO_>QcNA%0YBGhOX-KtgFxQ;D1!k-<Dn~RlNN3!YsV;0C$+x#JB8~}hJS%Vd|)kHd#uU+yb6Vigv657$LKZb7YB}dS;f(%8Zy_CP;~ai>tHZ+v(8z;onQ$<Hrg$16}S0J_>l|6U-S)cvM5}_p#g%S2$`8!H$SB3^tA8wFyI!HVK4*3P#FH8_-_HwZ-XcAzJ-qm!3md-eA+V@$U>h;#p57r#9<d_rhtJRu^H<L6$Dvq$eAC>&AEUFt2ekX9CxWbM3f-YyG_!~+*=eY-(~F5s3RXVmoAa6ebA;Ln)g6G<NUHV9$JEN%<KpIC6>(<S68ymDqVTiv{Ud$5w_vvMJ>W;c9SC&qaiKw_AlBq53qd8WgCc;wX!q!cVg!m>no{U<3nfRoW{W*r6tMd27XGu1qAUGbF06KZ~gp}sJ%MW0J#L$kpv*%hzuGy`Lu_9W+L<<JQ{h&dDjpo{3&MkNoz00o&%uKaUNsJuyI(W01r}DWwY6kR5&|^ey?cIH%f-*>q%Ak(>O77$iWT&ITst9EcP(qNr<;0a)9G1J>1!jW1&QNNP^}xh|loE*4Wr^?+*j%Pn8Yf@fclEgb(tO3<|UGvL_pMF}?`Ak@Jh)zR#$!ZsBCyNqk>~7A;z+{avno!qmr&4sNeGg{Bv2fhf=tgRA3YZ_oS(oy8M%amBi!Zsse8%X}C4DmKB)ytvyK)=t3j<{B<ZPbq;6`V@BxK-0oy2%Oze-QE*oh|<(WMycg781uI}7ZFw@SKvP1Z{evHa2NnuY`KCff-B%u7Iuv3Qik`;ic91%-<2}SysB}FB>3xD#c?_jhJ%x<cs*JGGVP+H+k&5WEAJfv<d}ZtnijRkO2%43*Z|zyM1{RCHHT^82%nxGrx+3>3XIqEMMpFxnr%Z<g99B%kd94_Wg+IOLjRccZ7vCdcvuGcxcu%i7kiKk85qY%h0-Q-&zT+?SB`t6pmx#__4+!M4ptv~4c~-XH{T8=GusnZm(8-|U8&b$hO}2;oWs)^7Sz>+3JvMI``^bJ^rT5Rf7N#Mz~5Js`I{-SZ3kM2&^os@7BeJk>s|Uyo)^u*bw>*#suQ3}pxSRodrF(ZS!R#+2|h`7M-QVQoK?DaZEz0Yp-4dl)(a4UmU*fMK!eD9xx_HYuewF9rKzy$P~3_!1nkyS=tS*nTS_NwF)Vm9%18r*7+0_Zqib9nnHl5=k?t?roO*@uV)ou;Dgv0>c&`Pw%mPGW;f&9|C#8Mnp-oew7%UE!eL$pV9)saZYVS>sHgnzG;*{>xpXT$j)16}0Bd$NxAzsDC=Dq5)v8FXaoAdL-*IvV*Vt{-d=<U1*iG@%s|C<8^o&d}p>*4C|Sf<Flb!}zcLyt&+lZCnjPg}a!B%)Cazz;XUs%ZT9)_Npn?bsH!GSKyBt=FO)3*M=Ci>~n4cHpf{jKZ5u7@3ecF)Ag3gPE#O_Wt*mMD4@2_sSLc=W119`x-P<lw%BxbQ+#p<l>9mE1USRX;>x+aIlLEBu=z+70nW^tGa!)S^O6YA++Z8UEF{__|=u@1rR&oW;|2xo)_#L7AigCq(}!S-!G58aBD5GoH6zUn1!y`V*vKnqj0O;&WJFx9YLTo4>-fHdf|GieaNlpi!Mqgu03>$vEnI0n@fD0wY&9h_yLk>k^@wTzRm69jv+5+`<U63|Hgo~uQf?w*=@fwm~^WiD6!UN)`skUMXK(U)Eqp}tPkWeXz&O!Tx*}w4E%qXa>+l8$uZ%^&GX2llz6=mnVz+CgqCN32_HFfMdCCe3BYMRz<HQk6rI^kbx>fyzGywIW$2b<E)-XuwGS3O?x>;s&Vf!A4*ik)0dr%Z(|1;a<YtRq(ZKL2NY<$BNW$3@Wlh^>^IOvfaS=>)8Y{6ieppyAGAOe}SU&^D@&jvyeBl^lpY`>(@#Ct;?jt;`8vzp!(n!Lxt<GUSJlT_=315N$6_+ge!GlZ4Gf49=GP(?Njz!S~)0<+&U03P8gon7GymQE_04A^VIj7iYgvJv7pysNB8Z#5yZc5FIMZ<t1pPa<Kpo`R^mYhMNK^vG>rpS5pD^)8H!_#e*yo5*6xKsK9s5<Uqnf07=vqUtR3hTjFccM(WY@hmq^t9fvtD6x1KOo1=Vj$CDU}A3Z*^IqMd9tsnkoOuPk2k12@`eZ;z?T3KDoMC$g9ach;)^hrX&bRFW27}SAR+OdKDq8nH9-kZAqZSPnQL>#;S99x5))1|5$BuvR8b9S_q0_F1T$Lu1%Tdt4~Yc>k+=fqX=aNk!t(@lx<sZ>qzH7#0Z*&DmGZ)-L?<#niZCBW0*4H#`1n*YJk^4l1+Uu)k!62ASW6)s4Mh#C&xJ{!4Ek3!3e|2mJ@-BpiXZ~A-89}OjST0_u;IUTiO9e+AO*w8jh?ZZE?*^e42hNtFee85l&FO!e#(erHuezEhl7wFVWd3@(+JK#=QaX#@}UzUUS2eOm7W(2M+rd4KpwM>pW_&rR+e_%bmFgO85@i@xJym9MLl@K_Dj^>s_=FFvsN00K3n@hmClR+8=iZs1dWY<dYC>L{+&eS8uh)}z&g6eE&|X>@3>*q@4M?}xgRLIg%J4$lq@PY90093Pex=S$=`}WW*el;H3}yzZ$`oorG>^?thOj#Wg$Ae_%PCEh<k~EQ9WZSZ&2LLjO~sb93uG^#3kQwKwtm}sC!g+a05~q(V?sVr_o?{OBGZ!-WvX+KV*r7;8)wO=#cn2j-o#t*2wmh`QeWQirD$qD~&&hjo~vvakUo}O?!k{0hS{Zwkmw{M<%$2ahhztg`wm>qSgGSmA|=IrEZC@djTOoS5AMgH40+&<hQ;h)yXU}1u1R|6O>fnvPhnJ(MTKIVs`Ag<jF&9<uChG+c-lEp+WeG``ddLTyr4UFlHq%ctK+tJa04_=MZF;D$k1()b?6#l8&7)t#T{uJ3jW%X92J#`*8(F8aX{Qi}Q6Ip=l=aD81b1Z~qMDm#ly?L-|fyx8>`(qi93_cR#`FoMaeLB_@W1B^3``;9!t0Dy~kG;hfy+&l#%Tt)6ago+WW{QktD&>UqLN|Mn(pW{E{S*<VVQFU>?i-0lkq;UUSGFX+*k-%(_?^{E~@f-{Y&^B(J6vpkq++8>eh+$ErLnN@>Rhi2T@TZA=n6pJpWv35L<`RNH6E(mLZhaeqLQ1MZ^4j64G%EgHL;%NQh53e+`YHjk~w3>g0Xy~<-J3MHPKtvS-D%BV!K=3XMQ5&ohhno}|Z(XY&er8+@W~vr-H3eS5C#p~W*q9r9fZz@1FwxA=1T|pp?%uRhQsqvBB)=aFi^GFOg+u~O0#X9Jfy_JSoUm~*QNY?}!{Fip;{eP6m<1XK3T09>ZvgPQLIEQ8-k~rE!Za|zg@ua4M6$ZEm>LsGsXJsgIk=;qYZkK;1_LpRZc~{^X2DzlHFF)wND@m~EWKuARFhPHbBFS0XEc*XJr@fV6!X*MyZ0J|(VHLp;|9OA7%?oYb7LvnYtOmvro2D)NQvCe^*c$6jXyfL#F>=HmpqBj-t3~g^hc?p<S9&Xh%cYNe-~N4_sA}tM8;TACXXFglE`pU{p1~MkU<AYbC&SGijiMZx*s}1mPD2neCVD-kL>ZJId9IPl9WpFpkyMUyNr+fF>{V0`SzTQ{#yF`NqpRm;_$M1kdGfj@Aocxd*^lsucDktst2DuQz~}v5_)t=aSv`H8;h^KZf?xX+&LC2$*ZD-DNeqLbI7p0oWKYx=gv9T&)J()v5F7u%=n#QlkZ8KgG9=z8?t+LsNy8D%a6`~(wOx(7ysGsr<xlv_IKk}ZN-gA94;)Z#I?%t%v`7{$!Z0`jKF@P2~l+juZ|o5t8RB8g}_7{?TkJ&I))Lesx&XAev1roT$W3sbU{ga&67&JFJnIv7|h;kX`MS{Z9Rk1N^%)G)Olv^#8faMBJZ$ZkZ)PAh{b%^_1q)jSi}VdgV~{(Ql~VjUecNrOC>O-XB4C<x+o&rK&+I+uzEw9urXNy1_0^uYiLZAde7NWQJ*^Ey~;mfVp)Dpn9xU6AZOU;sj;YtQ{y-`1X5Xyv|F)Sfw=?;B5bSB4uVu5P!~qbrP*YZH2>Xa<P`f$LA|P?qGDQ&xeu!**j^1Y(iAIE;XT}gYKTM*-d?O?W1S955TQG<qgpvPJFL35*6DO2izGwaG(U9m?8Mxe8P&~G)L9LtD%K<!tH59%$2hw!RY0v(v*O=3zKflrgG^e_nY#%J{%}uGGWTN)tk-2P*u}la2j3;-Z^%$9TQ+CXRbhJ4q$;`HbRb=&ph<&LiDON=sE)@GacNpTd7M3^8j8}7%rS5HOeG0YQ-%ZSH2HGY+G{DDU6?eK0w#%q-1=rsHTM`8?zAy6jV_(k>S(c~x%26BZ$%9gMlN+oZD=eSwH;2U_qr|awJ0h^)=$;8_)Qj3Wa%$`Z($Kp^`KOlg|s|V)7d!KP-t~^LqbDy($_4aF(K`c*0YiN2L?q+9h(hf03iW^!omZEg$L&C?VkB_3+N#0eylr!d$R=-1Z<Sw)BsS<2N<`T8IFi}5177pAMfZ<j1Gcazh9bIWAkU8;W&+O-~0Dm;v#uRCgZ2yd!ux%OwUzX(Tm*@!VziG2^1oTOUThR=iD4e1rUGF-6sU#a1_j*AO6_urjnDcS)}iv;MZpq>2{=01VvG&17$wuhlB_mX-3mQ!BQxc=p6EnP9E8umceGHjd{z-!R5MQ+<>5i97VaNn2l<ilLClUbXAIWyF!`KI{>CcQArhcteN>;V;Y@RoO#3zs#73<h#~F@gI>dIDjmB)V>mmT3X!B~pwUPZ;`bs}0h)BM1giuZ5xWhI4UM;=vqPe_6nArc>=}Roe*Gj{4UoadI2t?lvnG{+y0yGSMV{_!Qks@m;^~xoB)j27JPi3Wd!Ze>odnMsnk-Okud(y<`Duy!I2_Jnja!8C{7sGh92^pJlj=Q5`JFhZ8q5i~#vrOen>ARaSd9)6eUloErlb6_L*H^k=nnrqI(Oae_}S}kl>S_|jLtRKTyyY!Yt2RI&SA^usFQ}oaFHO?{p*a%EXg<%;>0m2kNW<)^`gfUHLgDd2(2}5x5r1-zaRI5|KvXREh>aV5Q$&}5zwaqRV>=eMhdBdjROv}0nPo@2}l3}3BZI3GywvUst$#yg-m6BaMrzyCWj`aJ}MQaiJ6lw3bGJwp9(b_IuION4fCU-QY48U1vC(?2Qsh=0dX-vBtcNN+3DI!gO6sDt_VS_B6T(#oy~+QUa72#e(PBF<s8ONj73exfs};Av{)jE^C9&FMy11<Y)2<3OpVDt7v{WR5G&&h>oe=q(sia*M%TAhHZ~<hp!m7u9h>6d_<Hd*3Eh*B|9fpg@4Xqmx?&u3{Twqa+jC$VIA(@HECiuRlRX!}Kz0P4IDrfXksyL)smCLEGFIK9uTC~^3%jVaAgXL!-aRFFz>aAK_`5Ovxa@6tcKaGf&;7k??mo6wcF26)ftj3tWj^X>Dp0c{vIdF48OxoZAxRv4W)L0F3(RJ-(P$<to6Ub*`8K+qVD^cAZ`T=Uk-|M|hwM4S{;0Qifdc!f06+fd7!T%Kd&p*Yfi`K9EUcpnO=x-4vL=b8iy0I-Us~yMEC*$gEQ^9>L@GUC5f2#bH+QYu97-Id7q-{X)$M!kj?b}w+B5eTDyJysvHlLkzLUj7&3ihmgViuVjN9adAlV0!xcX4BtSADgPYwYl*XG_ocmJ&^k0m^6|9NC$8l_o4#PnER02RUDks|5Zb#%_RiX9oY7~kW6knJVV9i-$V<(tJR3Pam_m6J4XuYE+?97U;59-6oK4?(oqLpfq~#Oepqiw!><XIry1o`XvlZhi7y<;ASk-fTnpuXE}(>N0KCyXh%JC-abulHge!55roX45>qPtl1HH>;cvx;?({<_eG&IInB~Kh#_dR*~(_K;RwuQSQFo(35_fgAti(h5Ra|ytd3kj7n%wP_pBW&U=R*6WYbz32^L{!G>?gvo1f#(;czr24UI^dW=I^8J?dd^0!;*HO7lY-M1$osXU38sG!_Hn1K|J!7V?1xEW`m1FaQK3FxR1i%nAZzLRbh5sv!Uw5{;Sh>3;6o;y5wJ7geK0|MlkaHpIb<Aisx&lKsA5fek4CyGTT|K(VdJ=fe8>imm_#T~4i5tcrH%E8*WFpFeC0_1(!|9+7(Bfbz71k)Ot2jz((V<?<>VRw=Y;v%oPa-Pu3=v=}FfNZVuiLSNXP$#kCCgg_M5R%ocTK2>mVuqY!g)tt^~&r+9;%c5}Ej{Q}os9yU`+92TKu|G*rZ*3wS9v6vAM}(#%E|>LZ&|e(R%BL3f4D%;l&#>_cV4zcT47Q9uB73oK>1|yg{LIjBbp)b(yi|DUEs_8Ppa9Q{5fRYHLQZI`Ec>+UOd5{t!&*R_{_2Q*Cz$}t-mlJ74l91Zm{ET{@f{I>2h`&-h4?F6+yV_ja`et~swSSN^N0az5M9TbPtW@`*la1aij^4|oTe}zZ>F%6H0kb45Ay<G6Eo0u8^mw1s;q_-*!RzY>^*ot7f_W^!uwm;15MBj#kP*Ex0|#_)9QFDiLCIt+Me#w?ytTRiQz4lUv<-7pd<%vh20_PtZ-KMq+_*e*50Gk@oPWQFw%WzKiB$>9K}P9PUYx)1}p``meL&He~YMnscvyW<oze9<*M}wF_4tpmVGN~_OSz`1^XRv(Z2<f{3VQey5*iYiabRJ(WY!yJ-NU_W)qdE^!B9DI|_Crimhd^uTR9gOerLACiX3KF{REvE@hSre<7D!6aBQKzsr=JBXiOZr@r@Ak)M<^m|j_sj_C*T3&7=~Wq0<LbzbS?h?u6S%}loekdRa6hXI8dXk+v|zfCkaLA%K$ywXF(UVDo{O#^_8?I3SUQ~sD}bf6e*<$3NIiTqgYSt|HTLL~*4-LpkUnuM~PH$B#hd$0;h`A?x8ieUGt>F&J9eAEWfBQf0KpKBF{<`Z({N&s^)OI8vesntEqjqFQb+vi+cL}i>nc87AyxGimxR?(6$IHLg=1uC1MHtO%1X5L)Uq}F5&nZ)(!FXk|T9qF*C3WV{MVLhB_(i!+DkQV|`pSZ_A;AKNTspC8Y6t`F+s53ATC&V&JKlOHZQu8PyBhCis)Jyd}zbI4aHza7)*t9o2cu;ksQmIxq!-?-d=Qv*x2*|mvA|!xt=r|C9OYu>Kob%_Mq;_FqM&mnO5@?#N|3LB-P%ovpz>!3ahW@;jeB~C`qLzm;OUD0Z!^{zJeyrtGW+N=w^gVW@W6|T9aZo)f=F0l$Om6rQKPSe<31_z&VFn;-`LQIS{fj8rsKpAl4nQ)FJfsZKP8Oqwuo)zUy7vlkC)!&xdf|WH#|O7id1!VHPT?HrVq7WOgUDv7=w|R&8QEJo#eUDK8(mZ!tGje|9++T}`VaDtHF|J4z>0wM6_LduYl(SztFRi@*Qxxjoky+6^8^b8T~q~=JbycvH-vhF^<iTumENFX)}1<|$_%Q2t{3$R?l-~eFohf~7WK+fX&!~+NWlWdw?Zu;iK--SzDb$r3wv2+*b_t4;S`uXo#C@%bieiRWK+4hV%Wsg7`EUzQ8=PeGjNDVSQ++J`ggz3vhXZX!AVcHMQtVIo{FW(lbIwX?Cdax&a^1M0Kq7|sBb?Nsmc`!=!1aH3w$q{I){e;vm9ZuWzeRa4(SgYQM2fJ_9*_$qz$*Y8DE9Qhf&o{BP*8#Zq&h40@+6NFiUvS3Vy48gZ4s)N577vDk!SkoI!GI_0Vl?JfATvv0OQGip8RVPk>{ZiXqKntjJfEU$+}cSsup%3oWx91aT>>@i5Z}MawTPm?@Q^xI6TH3+$LP=0)}Pr37}cH^#lvz@knWwkkDTccCL8mebt+I4@kN5b#uuy5Jf1TNNvlowIJrGNCKoe0Vp#KChLGo0}p2nzj-%gp3AfA;kgRIQqMBArHwA2XERU5>h>PemWZ&#6ew>YhsAWAn3+xV~sCe^?r(u83s!O9Q-6Ykgevsf#c=z##QClo#^@b_y*nlD(KS?V9Iv-7YX7tW!0GF2DQ)kPyuBek*XU)B9jzYbp^|GRF{gW<{4~>JKk-D@P18A23-Es7*(EhQowyY^=D7|9PgCf?6dAzRC~wQr?GGLxgKA<*|%VG_C*Lf`!25iFYK9UIZ!I4^-S#z!=F%8)YO*(3cp;*X!|Uej>B@E^0rpc{)W2w@VPa<;0;j~)Okjw{6g0=)Z-?FoTa$zYW5vxDWP+xxq|bf7YgoazE0<yTN@r^R1K0W!z~~gB5q2om2c#1p40)>BsD*KaHZ{q<YIW6F|BmN+%6IEw^yj62jd#v55Zf>r8)~b=3?D36=u-(qiuYvpck;{VjZ%#g`bTvSun!bU7(wHLyTn14DMfDQV~nD@ISkf!oniagHxj3OFgMLEeCN^@5eHUgR_ZhqyxPkCw5r?5);S(dW|^=8Bgc9b?1!op>YBgV8{%I7S{53J82Ll;#bki7dpG5QT}DCT3{s>G!=Y73=AereCRtm!iar72{5Wyg@RxK;+1;TR|gx#J*h)*KWf7wd?tIpcM6`^T>Y7^2%&>OGg`VO=ho9)Q99CQS18AQ5P);+lD=0SD!2g>>^Y{N)uQbNd%U^L@(rs6sz3`xLt~EDqjokm=;Za1Se>K8KQ$Db==dQD40(9J{Y)*V2^2oaC~4W8N)aojmy9*qsI+{IdLT!944Gq7U_$^GA5<HNMkK(I+e*XHM2c2X#FH>UB=|?sZ3s8-awD|fy%x<4|It)zbnF})JVdVp>_@-?97JIUuQcvm`S=1sp-hx1MNxWl;e!mLvKQS*jFq1qD({YzJJl)_PL)na4Igo8mMT0jyHPS!*}df&Ffs`ftJg92SUj*e-XrBX;DV|5fGTn89MNTFv#(`@-ua9*RpUvUj^{!A5VLeKQ3d5~1mBCvZVrtA)j;4t*4dE2!Q4yC#!Fm7c?;O^&5%+=2hsrW9;4=f{GWr+zWLHridQkK*8i3<qqYrY4TJu^y=H51$`wP#w2{8!D$wemK!C6UkZv>(fm+KZ7($(qTwVAY88}}_WhWxjFooXxB9pE{V#PH07CN%NnD-607O`W?N{Jx4&Z#tCQDQG{o=DIIk%E*Ix0RIeE%Rz9x{v1LeyoU9lSHjZi|9m~1n$=~8QlTaJ&rUyV8Rm?BVsDDU~-3jl`Gw3<ocOGIM$dk3&N4$q!O0KyRQPuWLFO{0cKlab-<QX20P&k9#q$&w-OMY0K7wcY_9_RPDGZ70mz|y8TvPIwpc})0LuhHnccZZMg~P9=?7$rmK~4;c|QMRk%cREo!ft9D(QXPu!)s|6l0kPq~$1oLd?Xu@cYBFP$nbDF|P|l>bV9083xWh3YHYoOF+$&itode8EnAukTv+mQs;*zyx;&*u{0#Qw9etIfrEJ0$Dd!kD^^MVA+5W*qC?QoHCUK4jByI)qqT<9^f7lO$V5}x86Nx|o9IfzD;xqS_OaW10Gk3X6Ca4s%*Y@M)35>047`)J>!)urBvN^nw*UN`@XuL-qP$#)#qYCh9s?zTC0`m)WQeoQnv4FPGIUo0>0U04S7yLMDWBi|0e5NPJq<K9f%Rg}^i<ZiRm3z@2m4qk;=^05WQ*?BZ&OFST?oTEJ6ZzFZxn4X+=Ml#kRdH*jEOiwBm1J7mK1REV8OML_JaWK#s%hI_DE$I^~r1^v-fKo{jMz20d$zj#tzq+2@gdD8h9<(3?(-0QdC=fG~8kXy{g^ORYeysy4@nS<rx?cE+b~Uz7%b@&av(S#NJrf?ZTg4D0FXQS!OLzj_`IR0V4TM+yACikozSb0Oc08d$|^aWi{I!#GsW`<yKJWlxko%XU7|ZE3tG4faO{*660{4{^sua=*^ae#|SSca*RCi%)1RUqmW&=9+N<SI@z6Gn20>s-b!bD{kF<TCE9~vBqg2EVeYfk?UoQhb+Z-sqAnDGZUKVLb)do{-BV@^V*zjHjO%$$zJBo~)p#skXio7b*pY!#hgSZ?2Z@-P0eW;oSCWi$U-cNhVs0gI%Nr>e#t(jlgw&rR6v$VuRC-`ecu~z%EwKS)O+hmf4_gI63bLz2t#Rr)wTYg-MK7JjpnseCiklGt^Y|O@!1y(uzMerzCwiOYQ9Tjm-jaGSx_+^GGUv~IdNfynSyZN1)FusndHYOQt!Gagh~*@qY$4#c6|yja3B$Wgg`mJYN<g2Vy<#hKlDlDC<qZhxf7tM9l(eUsQv;+xP!VXJ3`lu4&6l!^<v%Q60c?oNU&LbK>AV%}PAuF6{gWlg?<ZVP`gTsJWKuoU`S0DntwCo-=$2We0PE`SA>R0Y4VD_sFeV?sjSy4Gm!%}1VA}bTv4$?=KX!mIn0f6qS%e@aP-xX&lfk)v_piEG)-I-LweX(oX>QU{J-7%Vkrslp`v+dHhRsa&r)cRsn28Qbf(<1i{Mx^(6<CJsRB0mT=X%y;xgA!nh|Qw!)e`+P0S0O|CIAo>!UK$!1@&=sjq3vB>lri@@3){y^C1K68O&|mM?;RWUT%&?2C-GNq<u_v=dbqvSv_YsKk*o95`^2*(9LW{T?~ANV8C23iEg1xO~dH0#<vA-ZWjC=dxzV9t99)V;1ziRufwM%=l?0u6F6)eB3}v(>wNR4lSV#pdp}bhH|;xGBd?xK7X`~9gQ<Xx?aWt1E@?xc7l-%|Cg-Jq4U+R&32vfInJJFrLFf$MYK@}rymZj6tBe_}0IkK%v%@l+qvp6dW|@*Wnnmb)jU;{x@Q@V=@oXRAlOqBV&;-e*>H68V#SAyY7!x}={5aj1Zm;LxD@nT-Z&hod17%eoOH(RnH&<L?BRQ=N;4S2zSveI1F#G<ritNyQd&x2O#-=ij1~gLugZhRkzElDQmk6Ny8ThzAf;n753R346m=Vi#Npr_ugb`WD#vP3q5;bhnZk<Mlzxm0e0M~r-MLSqcylPbYL%X>DkZ^5fZbuOH0pJ+H#-Lv}1VC^ssCFCx@<`{-jYwUY2^<lb$V_bg>1@Ot-LhWxZOcZX{#H@mv)N>FgaFkI6j0cbP}j^@JsOt<3WFd<sSo7^Ok4|`E5$&H{@=BAwDIN<z<N&JV`gsJTUTWDM2bwB;QdH(UsC{MJ~Lf<Zsfn5rD_3<*d_3+NDxVp7(WtqEWkX51j=Nd%$^39pBG^-P+(Qk#YllF*3)&V7#Bt!Cc=+v-Zvc5TEK(^q<%XZkF;n6KC7dE#Pw|&C6n?csp-<nqzpBg3{{ZB2txaGhe>p?cR8jWbuPyQOHx}?c0JA!c2pIn6=qL!iPTM7uv&^mN8O858Ba*fhjerG{?2Z~OappGw+GfS5-uuAN1MCv>6iNa2_LG@qXo>6NEjS6NnhF`e`4$NBmmR&tX^2<GL1-rl8X2+`2)B;(5Op!4Fa<G@ojiY_wQDeKO-U#Ts6J=V{TY7q?Cn-tS5}cW#7(oE{d0wSA~k(OUb7YvsH+%(LSZ7gjr$M=@RGB(3Yukigv!!@|4^_82hyVcvsiOo<@{FyUF_9a*XKNde;iSO{HS%%cIuA=weg=7v>D0XpW*xo+@Z1hPH>TSj^}<(yBgs`wnFX&94;mfiDR%KJVV9hajLBR67Z(z_Yz*c?Y!k+J6YtXa`j=pVT%lS4E{Q$Kc)t^l3);_=yYm;rde__q|Lak(m`GYPWO3pS}`&P?Amg<gk$4Y3#D#4?7~2Bc${3B#2Cx;b{kgP@f}d9<Q*}47(rR-6(#f27>&MO7qxt>C(pX7~ipG-1t>mJbreiEu&wVm1B~TH-ZwGiXOCi(yNNe7=MGpqOr{rC4<hG&Bi>+J@z66X}+3n_n{RV5Rb^(?npLVOeVernEc-2N+C;VZvh&5haZXTR^$CAG5Bc1v}S<_>8)Wo3TX&pUY>T_Gj;CPogB!RfIAS97MRE%bMHhJL`Fizu8CinR#Qor?#rKc)%=<zDc(4<f+v?#nMEQ{k;sk@{o}#aFj`OA1&v$ll<zpG5x^d#bf+3Sq(P_WDQtdzosjxTi?Dtlq?{glgoYVj=e(G4F=|p?Bz>a2NHt{|!OpA-h#l_ON9kbSM267%#hs;o=Im6)bZuV8<P8>DjTRS?s9w%fwwcD`L2GoKHlPhO*xMLiy*W~n5!CET*GQ`cNBX59#cXfeT)U@N``5W!GAD8_jHS$_I7BbIa4b8xvg^Y3MC1(5`N9QNYk}x-VGXlXYTw|%z@?!q;vnS=l?TUa@y^2sL5Jfn|2f(g6-8f6C*yk06pw9FFLjc^9)OUdl9JshRt1WhNF1n_R%M3$)^D2Ug11RrDrbiB44fA}x#Pu0V6N8r0db|`x+K>t38d1@G!klk-^HwpCK!fdi7S`T{LQOeUd)j9DQWLCXy~Zq<$agry%fiQp<)1Ps}z^wg#6lSUwXre;q>E9=F`<+Rz1f*>pJb!{@lgk?ILn~4Hi>O6Gs2e6LqAReN}gY?U`rU!5(kUU`1pJRP+SSnMR_Iio_C%=zi_MW0x_FbhZ>19#C<B&PCJ!knT1C(nKJYqUp1F^c8KMlm@fB<@QJ&et(-q?;PN0WRXTylu6=_nu#sPvXRGlvxbJOg_vfg<>-1cdE!__8dXns8Y!hRXt{T$coOseqMo+yf-pJ`i^P!shmV^ogIok#Z3fZ6t>P>_0afpKSpv^NpjF3EWdmdq^SA-$8%zpXDui<6yGd#@x5s>TG-f*^E&S9?gbIHOLI7_eR!e|*9{s$^?FMM@j>pJU6I_P5uU<#*MKv(Bd|S|QPrw|%#IGl2?}YeIM#ODli3(jE8CiJqg=GN$)q_GWw#4;p_KH1R2Mc3lw0%ssCK7EFMUn5FI(qC$=a4|9nUPg^4cT1(9#=wQmFN^C18*_qQz$?#Z+ua@OC5kEHV+4#9!eo6#DRCZ9tPP5bLSphe_Y;L+N4a(D;NW+u__V<r=xtrxi)(f_P(=%t(7TTJFKZ|tU8o`f3D*qT2Q>X6JC7wJas7A{gnAV&FEpy7LG8h#*eh;mX<(a`W@GaA0X3v(sd=D2%zjSPd1@DQ3!Z3T_QU-$V6|U^R+#go^I<@!lDMt>vl=ek?L^(apUchh)al>>yr9VBEhW@Ajk*h)ztxl8CS_G)j@T!eJ=V=PQYN58MINu^G*f#N%2uTO3$$e-dZh}q4o&K^icjecpqy%*L_-~l(om&2`p}*IH**w?0E762XU0$#V3-vNQnp>ITOUmPA*1qp+oSeM=0|BoE;3_?=wr~&6UUePF%g5B42-rPTMxf`3!ug%P)w(Tb1Y-!fn*Ag8#rDC~tdAA_V86fpMx~{~11ZtQbtP_60WyZjy`1M9W33PYUsSqT!#ZXIdwxlV1+NQhsw|T=(6l@DuO9)Rt<Te?Ms!^Ot+|woxi@NxW{_+6BHa8t@V(R3gAKv?{@Aj^2^C$|z{f=q85gN=nepOW(9xX_-et2p|tFonZN7{FLX10ZdT~WwI&m&T7#HK4XwF4W9T(R0YiAqz6?cGEJpFx{C#LOXVNUAj{RX5^hQ(t<c#xnG;s`ud3WlyR5;>3`MG=!&d(qVdu+*`oN_m3@qkJLq#Twp>TnwtxfR&q3mU+ur9Yimow}*pW{Wuyf~<bdyEGJ@byQX^~Q1iN@4w=;(bJS<njX~APp-8GO?s}!iUA3Mnxq{1*T`l_5D8cKX9QEz+*dBpji{iQgw(G>MdDzlk!xRCBNmHd*q+)9Xvp3<!c=b1L3{Ys6z{J7N#UTwSJL1#SH0^5Bz=~HH-Ffy~mxE{FOKrhB&Tc5$#tStb*dR*ldE3onyavwK%BN8E?M5@G*H$a07gUYKqv7NS`anT)5amZk?6E(bA^~!%e~2p3n;#fmINsg0cT#2mlKZ>NLmsa0C+!B==EwpMe{NN6D9m9pTGn)l3fMnF)uS3wVzU%?5FzgC;?sdpP2vN)IYdat5hq-Gz*~Pw3b_c5xG`PZ4N{wrxYJ00jHM1DZLClSRn-os?qW?-bAq#uR^GE5_==8m@#05V$BqlFNxnO}{UvsTcD8CbpV*n4qM$VWEhfP+u%e=aSQVP0B(+R>~gR-lc@5$gFrRS?K!G12f=SZa)`+5{`K|YqODoO!y?cU-o27=nbt!6S50S8`Xq$W_qLGh2aDadIG!iLErbUee898j0B)XolauUv}(<qtlmhK9y$-!V&EHqI|Z5LP|^zAuE5y67w9~IvdSqvJ&7mse<tifmYr3av&eqH7<c;#t#%2GA0N~fKR>$}Les<^V*qNY1-!Hoe-p<22r^UvqbJDqGBpPcKov(UZ6P~}PjDiN)cT{aibD(GK<){nq9`=TNG2dh7K{rP3-qrm$)vxTZC*jrv4>ZnkX`|bXj9yW1<Z2yug?XnIS%oaj&KpZZy9DgF37S#s{rU^Z*L@p=}`q4GEx)k^6D`~Z^!;><LN$F3*kVf8_e@H6YRF-Juu^b1$D3hz`m<LMvBdp2zh6jXj(aUCn5E2v_agx5g1A#dRZ%$54Sv19YAtpH~K~BcOprg>X<rS_hkG0hBXZI$ImWX>bCw1*6pvNOOd1BkhMo{@>(r5V^z`2uc31}ScQ>it@zdA{Shf(W5rw<0I>({w=Z9Zs4d~1mK09w(td7-<V13sh}L?Ds=rMi^bz3L=#?!>dI~B>H_Xhtbwz%0lI}s$dH+$;HE*DU2BBZLTy3zvugrN(UM-lZk*y3gzf@K2OYU^1049*m6&SJ$d_a%U?@n@}A=Zerjipmh7IYO5K#V_berP$cTue!5VEqlGTG%0}i?Ui6k_`!!1I{Q2(fe;cr=ctrXYK%?`ido?m5N8FI350Dc^e_cplVn=5+ed{zxKdq9!<(tpy|XXRi6W*?tVv55s4&Fe3B1%zaD^@00nOw$88u31_<*2gQ;N<JlikDK;@Ze@OEh!jlxKlBOU=hd|0W0<kxE1kTc@;*zl$&G<4WJrc3%R4sW#6(%~=0MJOY>v!j4lwIEczS`b|T!~rnj6|rI>HxrE&;c%0+K-KOrO!(~6ZjXI)ftUCSFV0%{G^4yUUR)iCrz{p6vEL$uPVYd5g4moPPBpSp(;#WdcjoZQpsUhEUXdCFd&I>-Wj@LuTcsRX9n<9WF$#dTI6kQW1*b*N!t*O#MN;7WNQ8!=ToHdX*JPsX%SaovduT{z%$qH__e>8!4YSF`vq$5)qoAPjYVQJ)o)7kh0h`2U(*bRNvo7T#S+7TBn=Zzs4EIzt{OY3l4U8tW2OfFa!Q>5(eW5phAN-k=f8J<OGa%LktsCJb5J`0mwc;k;Nh9=~zY*Z*F_IXngJe6eYnu8e`z3`Gu!b~u?&b9M&0TpD@_D0ku;B?Hy^Mjyol`T;)CgTV{p3MM3)54R9rJ`E2=qL&C!%?ttHz~l!t1AEvH#eP!;I3%Op0N<ckqrfmC+}6UKB}5=~1CBYH(5U?ry&ynA`BQK9RKn7quEzf<)5n1yWI72}|fPS*BP=_Hdk7)IJ9Do#e;US*!0_VI?GBh#&zZP?cAzwkJxUD^e$`x5CT$-XV!er@XoD4+Rm60F_^9w8Xu~UJm3uWfQWzuK4_31GG}}Sc)mBF&#RR<>{14_&brvU-6VPEiTOim<V9;RKCJ}qh#>4Uf&#HhGWUN5YIn+wFTfC<kz88plb1Oz4SVW-u~ldSzAmq>VqbvfVXgDH>hJslJ))N0w@lGDR5^vwcl2yd9^uKrPz^D-OqFb>2Y8p051umb!mlr9aA99R%q6M*M#99{3zaS*Nhb&l3UR(VnWduNt~Qw6fkQJ;NLZ$8B&$0^eG&MW*I{;kJT4vGJd-@u|jAbBhQM;c3qA$HeKcq`-Rs-Jj3+|jM%XrqA`y?H=#mkijC=`qsL&&EgmmU)-{lztS(5Xf?kf531JdUAUXR|;VUo%hpk*?z2${P--xiDiJ?ZSQILSvJ(CG_EZOC@9D@d-MMT<=kjw2bfzAtm2yk#*#(Cr6%F!*xv%C<Aga~ik<S&9uo*lSKO05oF+cSaFfpGv>&$5#RL>=2;{H#o~Feu2~x3*><fn~hBK(TfaHq0%TuoMDn|0j1l=AdHr+Mi1h^9NgZ`t}FAHhvcZ?U&j}MtU3A8L@9#D4|#8m{6ZZI~EEf-!F6N&2ro&Ae+-n#oSNl@_|pT$d?D*`x<~%@8u5j4Bll1F?w({p6)JWW&Kx!;L2{5dVEAP=<tG9BWB8o-YKVy+@O7jhoO5=e3!?lAeRvh6nA6p{FTv(@4ACNEW6wmOzpOjrMT3Z)wZW?R_;P-b1^QfE-`_2EKD9<s_-}TC%lCk8a<E-v#ZyiaLwCsek$Q@udX!{M;pkm9J$3D(myUn0__)`L|VO<V-=mlY8+Jjz#M$P-A@R5&oZZ)%txxJL_>DHSCSxZ*f#1&$-Ay<Hp~La5f0h}M0TO8J14X9zu+DB@8EF;Vf;_4g#Q!_ky)Fyo#B2%x%pY;^RAeK>)LpB7^mg2AkZAe7rZCEy!q`u^_$_|B{P1Nkj$qI0t7*t@`w)iVt><PU+>@C?p^`G?{3no3kepDL?<T9b*7R1q)oU3ub1Nap_%vr+oT~@FoX)S2y2xWh;zp{Y82rnV*DNirb=%K(JB2v$XK6Kezdoi_C->9*wC72K{t3-D3-ZTI%#_Fm4PMl6dK)bJJ@B-vclP-Li{!DZtwfCJ+5x2BwTKXu{42D(;LNy<nfY2Xx+mu54oO^-_cHiHR*r~{|#JlNR6^Alw<>2xKO=gD!Sny5_ww-ZD6*6x*ZPaz;$B{ic6J6DKv?Iwi4z3P<<vNQx5TxU(aw*X&1$9#!J--fW|H7Y*JwZ%MY{al<?$MgVgC6fj1!AB8N@plmX6w-!?%J?wJ@1uSYB3BaS{#R6Jar$E4fSF(JdAz3`LjCzl6m@<b<gYR!N&qBomQtcU|Cu{vr*F>#wi)70AJrgQl-n}0OLnPQtt85C|Tpv#ZsiV6i-;2OsCPNPj_^%(2-m=cm;J==ZwSr|4(Y8+(qq??&VQ9W)eH|2c@n7U0eBk(CGr3m?qtVqiJUO6&6F(e>~+5E=!fBR9D2#KtCYk{L-ex-IsE|?3B6NJAW^L4?qrQk1w>Oodb7^22(?lPm6);48+NMfY)S%TozRwz($E10;WI75$Ke)~po_h%gL?h@kI3KmYSsESZp`0bMTP6xN?;o)i@!KvhD2ZQ`n=K@4ArgdN!)a_GE$&Uq5f+_fB0*&0&<Ob$}q()2!SJ*SS6=m9visddQ^$ac10%fLEgTe+ag&71<b;CxGiH{#7Ibc?{gy~VI37!wn6C%k9SwZV4As0JHLF(?4xHQ2!i<MYMUMI~FDePt|2?8c2c5DXJz0KCo8y8i9gZc8z5Q6U>u$FPzS;A)Y;Htv5!~f;?tHTYZ9}CR221S{Umi8BzS5eTDI=rfc^ARFL!A4auH{79Vs#a?AJg8^U+x6%33S7|~6;KnT3@!h&YjNVIOJTc+k~1%d==s@H53nZZ7<6gZfA`!15u8AqP{YnmHe?MTUkVWuI4CCA8bCx@n$2Y(md=<Li*xudEZ)eDRt)=@Z(zBM;$GwWDL4ynSl2E>2KnIL<<DI~Y?%@#<|1ZWX5I~qr?bi0*=e0q7rA(B{Gyax7jPD4ISgF}&*ctIR~M9Ci`R!jbO*Nqvy%t_u1k=?#W)g8IKlwWSB?nC)QbiQWN$<-0vUeMPl80l=#gd~<^!|fCGkjtMO&=G`rfdjFpP11@tQFwJH<X++;ba#1`YRPNwuczHCVXd(PnGzR;S5iMcz)0c-{V6x3^vUa@hg^ta6=J)I-3Ixt=&Zj^~7GR3f#&yH|L>AvP$~QFVq8BjCV+7K^MgGrM%kDR_2ELztX2t(GsV3pQ^a`}Xe^P1T#s>N(VaJvdqPdA%2iS9OjNy(%R=y_^j=QhW^(r62&i-V@U+aA$z4K9Pr$?q|z~A4;}s?byXruHjMMVL5rMU#ZtUN(bxc8f&QOi-9U4cHE^@?ay@s^Lt}+&IL#jkEUXDTcNga5^q3Q3As5>QunH_2v%O}vvF{tR<4@WN9!}PM=TJ7Sci^uZ93x2MwQKaq)F29njb2y&<S~mP%Q;ORO1^a9(J2{9Cb&S-4>HN5*3tbGiq(**^U$o4!d+Bl|Ba71Ycc_7{OkFe|QmG#T`$gMz4m4F?zsbz5?BYLPW;i52~Acxec7)7zDS&y%7WAhLs=lIoE?+5xA5_W45f-P2W2M2YvXEK+Ba6V4V*5=7oUB?sS=HhB8NsqEcW1f>?NM`vcWtG#MkzsSCooJfX^~xpRC#Xw1r><?q8bPAS&f(|+>A;w7`-GVhLwxmA-8SwwjVkodJ(=QiZ7nm)pTpgOs4w;6c*%(W`axrD=UNrb<&dA>;W3@+*2N5Y1vQo+llRx_;VY9rmBvmEv$>}i5mE%^#p_mDp5`fnl;-<8~XY##4cm>|)q!(tPdJ*mwb$3swcd%}pwGZ4fr#5!7JjX(vtHVkXkJmX!iWg$9q21uX?!09dsifN;iXF<=*iyCH`UT*-|(!kx<X3k;+d92Kni9MNiC1Hz{iPaak5S;pJ?segp8`CmboT8Jw3|m-HR?d1m4M)-D+M1IqQI^9&lUsGAA=V2b-E#D<x_!;Pj3wrsTSop8@cOd8zj-~=#X*`6vxUTh0}z-C)qT;bRVVVPGWpo8(Vm63w`~z<3G>bE89GP+J{cTp1_YW?g)R=DkU3rfN|YYI_I_zSqXD?Fg+&d!Gl?TG9UGMn21KQD+<P^pw8DTL>sF@l=;<~$i=Sf*DXDV-5B+Y_{Z$+a|K$I$TJ|S^M}%B^9^>RsIzVjMM^bORW&$j)<sFUWF=wB1yp+m;a%)Ok_ti*+=1Yl3G#9Nq@RTW^bj9Wi9ebj>@Ndd?hv%g-h<D)5H1|+x)0<RVrH!*cg6O3(BMZ|~W_wK1c~clrxVRvP0a0sc<O0h;2&$@>*okv4<O+fRnnfpbcsu6Hw7_8GD<q<>OMWrAa5CX5H!THP0EYnov|%1SifB6(@W!t)y%h35F~rn{2)IB=dy%g98`Ty>I7vhv%>lwqrqZagv7s<6$M}AU@=1-^r`-K1#$QyCF3fEWE@}$^ndmJ~yFq>8Is|91<`xrnE%r1_Kf^#ktEDpXz9qwwVt%aJcJ&B~QbRw3G^c+b%DTRR9{THjuSM#!ggg@~-+?>)JT%OyV>^qxd1vIQF@e4yrxr_D$L9o)38f?r?G&v$EmJ~`5ec|EGhLv$T{B1``q3TXTlB#TM;cmFWmeNqJTA*GI4kADLLv}z!d8!bjs_#JAD+7oLGF3Us$q%0p*=aMA8T2l-1J*-&}V==Gi0p|t2HTt@{wB~QdJVZ89_G!#3mhGf5W-Q^zlb5YsBwOR~*%<D(uWkFgaNucv)!8CFYpE+bM6l!r<G>In=DE)@DsN!Z`1!)t;i05QyCtYjh+@Zyt`I^GW@y#<khTjH{Tyh+gWh<XmsnBF5T4WDy`(gEFNtA)i%O9t&1VJ_|00&6Y14O#+r0(XZEu1r`@J_Wbp1g64bvrdaa{%xSPZYRIoNpzJAi!VD>EBB#w3uM7x>0q}OpTxHBplf+8?CstW)sBp&J!GUVN3wU`hfFv5$1s2T6#FsV6rv|)N3+*U3m=EPi!eRBIT6ncf5DUX^#KG`0CNemlqP|_0niX8N=Q<{`aE&%RbDk|a=6sok!x%c0Pd4M}qr5H)BC9ju;b|`>R&`9)4&Z4ZivE}xzRDs=E}wnkSV_0BynqARsDQ@so@X8pKxv`L<Gq-+!1G6r^YIxKQsK_zJRmk*Ez6pZ1n3L_6IT>tpV#D418VqMAy)UMoYYqUkK}MNH3PLubay1Q-V^<Oe+}#qqG+^ZizxA5Hu{HYJqqgo|JD?-$0N?h&<jW}`IUa!7H&&w;zJDQIB$CeN|PGQJ*eCPHGyMd>7vdf`JChj6?cVHxpX%)O3+NN>3%aHLS4ub+nHX+HxfPmCgns4gq?fyzywhI55aY)iN=IfzzQD-M7wEjPBnDeu1X%<tus{>JbxA;_10A&JV|n>5Ak(uSft{#u96a6%)0n8`t%T~mOz%;v5{6oMAn+rjf^?Nz>Y7dC3?$X2DY6U?>PZiE_O4&n-UUI!{r$x_jCjqb<^EX5_5nOi0Vpe;B}bFb)i4eCHx?;CsLd>gZ6>#$-X*NSaxJKwKE2nxJDFqUqY2|s?D70f@P6_;=8P5vNqtSpCS<0s72f>(~eB4@&(w-3QI_71x{g%Vu4@mQBT*r1A?w7Ts2U^V!Y&rhmPG7tmRf2_ny$&^4};Vmx?5qLBNMBbb)qx5{UOm!bpjUgvFyQx*A`p5*}sQ0-=T=KBG?AV&Yst|DwW+<M{}~7EPw>_e{<BXwJ28g6)>3&{xnvEED!l0ly|~aWWgAQN4gXsZ^Wn>e!vea*%G<Ku-}3i948S6-C)xlKj>#!yzJqwCiBL7gC+ejaM)hQt!donF*Bq817hqh@Oc1boVOm4+p|3@Tzy%=6{#mo7a3$z)dT!0c}`4`Q;;m&jnCLnueR_3@(je`Hjtx6H?PrM?lpj)zp-J%oK@AoqjhBvX*Hib9aSZwXPqNx*;l-T0?y|D{`0#9Q<QD4&)t^Tnmz}z5twAUPj$JBqX>%HQBU5vMZb$dL}G;$GV>{S!is?+=Xggeac3>hU{Q~tdjJBzi@0v-{yrXAC(1z1SNl*^F7%>)$H48Z>Z2!fP_>mmi2Y2Xu)kMMB9+~J2DGSk>uyhg_$iLksx&kPLY*Ue&>K()6HPeiCt+ZpABp&7!p0UFer6aSGjTqv)h#K0}=fZd!oclIw7ouHudD$P$6^jo|W=-`5qFs9!%Y9Pj|w8Q&OyVti(EgM^It+LE)vVGb$Ip;7RRrLapPsv4{f3;LGbo;j3O=hvq<~PvdYB$}jJARDFd6V21`ff*WyiV3YEWXM;y_Q1%!@-U87k!6-Wr>1WCsk)$yBJp|lcG_RZsM;qJB)pG%ng2+As9yJ))FZsl@+0#|$V3D*1ks;X=U?zSgKfLm-e%}nNWQhgzt71F>{5M{xscpQU20<PqEw$p%A!jZvuYh!Z{9M^7znWW+GWckH_s|BJ1c54~ZxiGHz`A4u$m?(s^-stN2oLI{lH<+Cfff}|7u0Vr27~VbkPARK+|zV>18!R>Vh%^t;4kQyP_oa^zCMtIgba=yXwi+!n}$sR&McNhNGqW%Fj?Q@z)!O?iUKQ1dEMa7b7ZLF7dOsENP{JWXe&@K8m8+C8J6k_V21xG*U;ij<Qhp0S5XTeMw}jo-PH1cJX^U{icP>4DPdU60y!4k`}a0|E7&gT$R5+&f=p+d;V_MgFq>4Yd6gA}_UP)yuIOXiryDl<qI9RFn_IzTPcXo;)znS~z`^1RM`eXT?3ip{HbKuP-=}RO2K*>Gryf8fx>!~4nz@ilZbk2?ZlY39gjbVNm7|{+nv+E3h`w^YfSQy9BQ6qtL~Tkbj79{0g~=u&6&Kjp)V=&j)}omq;~O#3OCD*72;Hg}uV~dQ|JF%Z`X7RB+5{J*G|u@E6re&jC7osr9vIv{&=zJF=G?DQ(Ts@$yyf0~qSYc85$+U-sVx_wc$T@h-=6YtNKE%h6d9}KV1cz9D965{riG4oL`o$YBcD8+_rceJXuE}my{lwEraQGkbJG_98jrUs`Cdp!U}hrqr&!_Di3xE_HkPzX;EjVN_$*4!XdWyQS*!5q?5;uR^S=89)o+-OZZW^t`&UPz44x+;%>P59PG<_z|0M5~5(whGo=t)`$XJ_pOVsMYOe%$m6KT0cmH$_D6Cj@+!WdM=b!pV_4b5AM@cYkQD4)Is%3O3vp!phH#2E<Sx0jl|oZ73My?WQQ1KMy#n&$%1D*y2|*+J)2MfZ|B@;&vPP)1A^tAUr+Mc|}fR17lbd{WQQ;($6Z|I7*IGxRu2=5hMCd>8cp|5PjOVygIk<h<@{H{+xEzvjW+1j>Xx5S!w{#NVPtzi~3n%5U|24rNZNnWH~&^JH$uJA9Dn+Xz3MUkxzP%Xf@Nlj!Pf_e@}nM$ju(j+b;*2|M0e;)@Ul4cFNVe9beh_5BDlPdU`f3OS<Q@<R4OTD%G+Uz}Nu|4s+ynVVw?A8m?(T<@pKnc$M3iV8kF5~svwEEd9~KGtp53(*=?Jocc;niOaGKwA)fM<;-NdPieQ^E9DP>6JXj?>G*LzfWkx^<ceLa}kAie_%tOTDd35-1wM&D2w<Map+0wGraL!d*(|1wt?gSixB&J5UjOu>+mc@I`*=9>13YR(v5Jfn+9>3=W_bdS8rLNc|$alC`xi>3NizqcP^+_CMoAx8@Ka@tXwxTQMrmEyl1ATAxS0kN2aeAHXcAJarPxOrNCtad8i7ZYH?(5O_S#jVrO&|e()%$5n(%Oq$3VVCO!?U(p?N50i0!82r)oEuOlDKC*zXQdtN4zIo7DVMfvENkT?_bv-}jXNF3Oj9yJn6@38O=cDA!h)Y*t56Dj&qsD0q&9?78_9{3islnXR!ee`Z{W#72qo(>{zPuS1Dx(n3}nMIJ8`+BqyTR+CUYOxK5<mBp<25a5qjYD=IL))DDviJErbElF4x+(aIBAYxXV8;omE+{#*HHKdW#@rfszUqRQ?5okQ(U_Fx-^{`Kx5AHw23~8vgCG(az9km$l@DZ_-=0DZ{#&!=mm#!|F!+vjAYNq)6_sMr_4!gM(O4>`!`~ZZ>I@+4->tzkL(%_Nhu_D6ju)I}4|CwF9o}1Ib{DG;qyX1jU;bo}wFwXfqX;&ISc=}9c+xpr2%EMVI|#b^orCi#{fX}T`q0&GO?{QqS!UH}4Z~&S$sNRBE~BJo;O?(fQT7}!12kK%A2sA@1IS73d6G=j*9VL|su(Yu-abE};WqFcs(}s1{g^cZ8@Yl&qhrsEb0=BEHi4vdXX*sKHwhH8X{yNkW4^icuu+a{^R#Zy0-{^-t5#D*d`>7Sfx)}Q#K(N;Iwvb?7ioZp?mr6FLU_#hD7-H44lAiiDHSU#=%^!P0M9I%L8C>wAb%Ke5+q86fKdR?%A%(GHMJzL`v5Y*w}H<0NJc|AnxfEPb8vyDr`(RlazIu<YpYksUODX#S~<98Y>R6~S3VZ`v;A01d~~?OirrvW?9{~5*kC#p{)P@^{^~nrmO@w|K>3=c4miM$?ZA$~Cz*6fxx?zM1k&6!;3rW7RcXaTPX!GZ@!gO0n7f{SyR&mG75aXZM4JQbN!L2Y;Z#0T=-P(`MjH+z3J=RSH2_#4%g9s!xs}cn`X8S3XyMGgPh3pH*&5ywQdcZX{=2g5J`u8|q4UL!R%~gA>e{)i0+$zNPNF%D*_=_WpXViUP)kSSGWBZw|9|qxzyf}L>qPr|CwbbldW`E<^Fl~R6=>uwBZ@jzerh5g<^%v9%fupGn(yP%{-(#oyqWG(y-}e)q2v|_(_Q-zSHCv&)fLzW#<RE9?hEHb<VK64SJXkZ=RB2$o0BxkFR{_FWGDeN1LjjJ1Ugf@A6kQwk5D}Wmqih1=KbkWbDcm;NLxzmPK|3&(nFEtAi++T2osC&V(~@F7Xz$d4jey*#SG%AizGQy5uq>pZy}C1<QmW&P4HdtGwpqp4b30tScB|Y=GWhC@be+tcUNyV$p9AtmVn2q4kuu%)l^bX-v@rzNN?^rb~9A?1^mJnD5yNlOoJ)8PK*etZVz=V<BY5{ZG;NjSVnnoI+NIIJcLp$jS8~I0HrLgie6F22tla=+y(o;<e5MmThiVYK1vSXZ(0{mT@ELeZ!KIjlQ2VB4`0SKhNhpFm9>~~Eu9T*C|8sx-V<I>-s`$6CX7lE6GLLeAuGhI7KKyLYJ8~_JFzEdZ1{HJbhC=DY=zJZHNft7y5~q7XcDQQ5s=ib_6o^erZ{Cm9HT23z(4M7g0@omOb5{wF#V{FH67@SG8GH=08E_G^fkt3qnB&GYQ92mM0zkOnH={5qT`UQP-j;_#&29}H0(|)T<}lMB7oiR6nD*H6?Z8D93v?${00z!i2T@rjDJWUHK96*u~r|a_4UHT1<8g_!nep4&$@;BBLl_FCMO7zxI1IP{4!Q<4vGGMriY;SFMz5J&_mNnC(6t029CEU5++SFI}Z6<jJ9eLDMwXc%QOS>HgMt-e!Xddl@LrRLcf$;%*cI_RI@AZIH!9P;ZaKrPbtzdQevFu_jCY6i-79p>wMHJ&>|o8lp7%Q`l!MrV>_A9?#Vb2-?oDG^1HY~-14PLW)3Q2I&7oIGW4~V%#n21^`4N9yLl|wpV-bY>Bn)`v1UA84t92P8D70Oh0U@{be|#nF$ag%mbmocZfKX?E8~`!>KkT>T9#zHJ*kvx>`FgYE{7(rPzSQ~;3{1hH)3%r00*%T!U1wRez@>BCuuka2~s_lv0Z>shBuCt_^aO=Ys+<01?{iEWmRyhT_DXThJO>qOAEHGlN!hwa?<p>8sj(ZZE8}f7}RlROM%7Bt-~;7bKVQ8+u`YR`c^{*?3;8eN=vQ2N6UU@`hDmwx@r7=tkg-p59{P3yjZM}P3%D4`t}b0%}8P!nYu%JS3YG*i1s!}Hq^t8GiQTKtdH1nx(qppV0|2p3i&($5HA$5z}PH!!?!Lca0JRARf~R3<EPakQSo<tz<FYXHty>WF<`PXjO`B+<+dCnQYm7Z_a2YV3_=N)<j@6vGcPkf&^X2tL#vcy&SekoqsIuZgiTBeyZ>LTacKZ4?!xjuLnr+J!ctVtaFEk+W7A1+=dZ2?i|({=o9;Z=ZP#>OxgDZ`t#Da(?vWgEK)II-N=MRkA|tHaD+KaZd)n!aRz%+QQA`OUh`me?o7y<oyd#GoO1a3=uA00Hipk3k%0QHxhp(10td?u?0Ag%6iGy<5v;M$AZB(gRxtw9^XJNTv<v#$Z^F}3r!C#-Zw9T1oCZ}u!>i<<4ZHzlcW?2Ew%u^|cb#V9I=n}v5QU%K|)+0~~aRZ*YtH)X;(I>{|iEc*0CS9*&UcRy)-Eq+Gk&q8^b{zL<MyMfK){DSAIWsaO+45vVa(gNpIKm2W>DYMP)^St+!eOem=|n5%xUP9oe%yAyM4*f-!Mq_d?e))-V*$tH`<SOmAKd?bv=UFiqZmH|%A+!v;&37#8rGejrG)*S1KpDhx?{Q3U6?XA&*`si-6av^%zL$}v!8HVl;nTA*fp}Hq2Ub4vEdlOO6hs*Rue2FBRlVtufLLZ1~UQjUowa}mtqr!G1DY8`%m_(`Vx$Z%M6<KB=|Evws1^CRs#$Y6*%^dP=mTvN6^5z>f8~KT4-1w0_Q+eyoL=66CHdPkI@5Lu<F&R%Y%Weyu>gy+dfQHM+h3}07|!AfT;j<i2XrgIpl_88bA$)WzIgATJ}6qwO94Ue#Z-f30thE>ovF)kr<FvVokYgZqbW@ob*%LmvopUsvaOjP$ya60QE-nGiOSIKVF9_7D&`OE7*Xoy?wQc>Re`k`3|-?aW8xGP8hQ#c3NXz7Vpc*By{2PIP@nUf=W&#6c-_;5vbmw8oYmRUC1Yd--0e84@-(Wg9n9KA|9{JMl)MFnct6MiTau^i=u)a<-ct4S6Z8y=;6CdtJkqPp_=2{b4K2d)p%kVfJur$_0H8DfF(89<OK+FgFK}eJG&rIW0%=xEQ4JX)??B9yVVj43Ys(gjfv(Q2t%(U$79Pvhl9Jbq5w)eZj}}f>`5*yVpX)r6fi8uWHlVDXc{v_15xe%Mrc;CCr=5R6VtOJ5L=*F`Ic}y%Pl@-Ma0d%0(6~Z4pONs$4yP2ucK4f7+hzg1R7c1RjyjameUvHUY#j?+nYDbcxxW&xK|G@CLRj?+v;1Gy{AQkCFT!C-x*TAbvvg3Z`u!ytnMb<n-+a$Cs@tJvltDrYrxo_DkiXgXS|@aIYgZdYs;0aw(mWZU0XphCH<4-sIC#ghmXw@1Mrnd{#F_-H<6AxSo?VS8rjIhcpZd}u8|PK`$_0nte=KPxEW=wvCsE}yD6vYiJ7~FW9V4NjhFj4P)Sb^Hq_F!;lSpi6$*~dm@BqY>*F=5c=XC2*`tzCqW3j1-1_QbK7-xd$7t^;dr{HkmKn{3CIv4@XkfY>^JE)NHd^-vmSu;Vo54X}>fE0-GPx{Qy|{w%Jv|ApWs(>{paxh1pkvuVBTyA<yqiQK;Xto^g6?=5jl%SM01TReq@*q=rtu<8KX9vl`d$LF1T^vtLvcFpyXFs927{`fdygZ`vz-7rD?8sj-Yrn_jBx;l`||^%h)cI&V+RBF5TXPGcZnSby#;*$8uPC5_>DHiT3F`x&Zh{P9-vWeT~DrDcdIgco4&3pm_C;*!6-vBi+$!P=Mv7tx22^Iv;~JIim#w2|5Ajn%UqzV&&boQrdbWj*sM_`Dd%Aq?#fL*QlXC61Ye^F6z%x)u9FU-2>eCiTfdzo7lQyasr5g06bEGG-Mvlpy@c}bY@=(0GDOM#Qi$b^hZ;Jni>d@t5Z@Z|-Z#+ViveQ1Hnx&#nt>tAHc6*H2t^{YaOyevA&ErZjJU{E?wvN=HI(PLtkI8IbC8wB#-;f@Z%-lqGYbek<9ZSK9j`-I4-2r1cwOhoYevs4cDQ9-hOVXp`2`ve>yVwSRqJeBK4?@(lHo&TD!Rl>-{z5l%1Rv21b49*Vw{ccWaDcoo{Wns7>KISCvODS07t9bUgf+@c4{p@&!r(@Xp2SSi5umT<O_(#5pVhT)lW@~#@OV#{)D1)N>VSlRP0dCYG__}DA)Pu`I~e<mRBax>U<YKcS=L>7Yqae3bXIPG*_xhfd`S<T05kwpq2tW#3J0e{18B$P?{i*jdo{^b-NOjypc5g5{<t2oN+SC=KOD=P1Y13T;9Lm)5v+srfcqBB*1a{;bWMfmx<Y3;BH21C6Hyg9~!wVw>1&Q6L6fng;2HTSYRljwufCK9%zN!wYX(>1!iu(*y5dAVw49^SuWfV#IK9?Z4_oYa^s0^>dvnCP&V&XUbXy6&SiA*!!>-Urhb4aX<(h)JAS}zW8gf~Z!n_QL9=zU4EhaHZ&7&O`r*~yj_cMEEY8A}REes=wC-|Gudrvh_mRULd9ToT6Ofh=gympRF6c@kH7wLy#6s6IE)-j!YGw^AlofAlZ^sE6eVkC}ASY53IZ^z8Q+&$}%{IoCBUn3;+Mj}nhxQjca*g>LlVz4+{#23|HaCzax2q*<sZr&O<Z4(7{5Vb3Oq{Al6?o$Ca0?K`A8ABfkuRfcL^Zg<eHU-UjVAgl`NVZ4D$6UxJlY7(3aMi%h9w)d_(ww{&G?c!PIK96mOM%=i14|M7+tA&WvR6q`tc{elk0mCd%DN_FQmWaK156#uB^AboI34KR8b*yG5To(NSgh7Xbv0taC?Vuf;i43gaLBqR0ec11HcU%6!}txdS-|+FAz3PPDMi`+K0=`-8NW`sv1GSU(|_L8dLzyS?zFqf@y{36v<}hr($o19k2EC#ijgq24y<0Dba^m4qr7ur*5pVF_zl=0`~1P=;{!&7NmqZbS;el#Ld14p_e#6Fg<{ybE8KFAr0qi98%FS2{BM}XgCXeooW6k$cThq{~4$y%p`<ifcKUSK~I`|K;ObUxFlf%r8LNZ(gM5S23M>gF#YY650XHX{}h6P1*oZCsD#CyiK(nmQ^^*Iu7#T0`MEVTv=eaqZyO+V22f4A;zWF~(4SEb8?ma{!#8{_8AIr)l|)b^N^@JxwuV{IjYRjH;1rmWoSo|49kInPI@=nQ>}J=AsDcFBHMv>wm^hM<l#K)1KiMn@yZ)uiPCe1&D+nTwBMu-5?U5Lza01eB5E->mw|ZJ;mr-+jcX`0Rp_^s~1_*(FG~Kk7tHE`UHG&n8Dmq74wjG*TYH-8UhOoT4k=9xo(xVw*5S<>0)wCa-T$#B2c41~b-S;xMLZwZ(c%{t#vNrX#$BZ;7Ch{yUPcg&8+5g3a!;|u54n@|O<nS1cp8`oQx{@bar^JatY}A~8>&oJ9no%UKt`*T7sB7VHRc#5tHjCUNiZQiOmzw2go!sa$(vl9|A)`l}haK(o->bXfU~!k(!=1czr&>z|)`o6PWUu!4^G1(y>Ya^dbIs`C@mq`@eYy}c;MHDl%M;fovZ3dX*HS9aT+SdM#^!Nl60VBJk4n$JMf3NK;Zk7@GStElQEsv`s+@N;fUt;37}I#fdx%(Sh(td%KvKI7IDt|O=XwKkz1yic7`X3WLocF;#FYp*2b$gWU8hY>!iB>3;+~{vB$v@{XdLZ{{+@!H+(0ZKizLA`m<b$g+U>t*iV%!s<%uOc;?hQ%P%qw$TZ9qwGOsOw;$%2$10Ex-yb6L_HhCI()>Xtibnd>ZGh>%Ztu=NQG~?(tZvrj|VB%&7<Mv&Da^K0N)g*Ic@UkMDJGGZXH@jpy!z*5F6m(DX>GZ=muh&2TrJ{n79*)Jr-mZ6s*jUPGT*(85T&pF41x}W8tJn95_a%8aH3O#c!9<++Mu>vD14>|w+!1qJr{>(Xq`C=llCO~kOjG?sb26bdjMywymo@XIQWkTdEPv7iiHQc$sBRwaFM3n_!>zf4O%oo7D+{5X*kE`i9j22TD`c?Ruv5wI;fJW+6S8byyd{=;lsMO8ciHa9I05VX#MoWmfs%jX<GUh_G9kOJe3JGe9d#&9yWYQa;$GeBvz@u(Wtj4$p%OmTnE*>u?p!6Om;+TL*}`0%;mP2PE#;)}vJy>m8myo?NK+%jqPkT|iWe%lBL$`)z8~4T#=F10Eoz)Nwjdj$jM@>?6HS>7RV>O}A!0BXI}#wu!q@ne$Y&E!q7!<s?rjxG20F{<GP-9)#7p8Gv_v6X6o6r*Kpe>?VISH7&wZVRl#Bv-BL{L6vJSy~$eqWCIPR$++ewHlDl%Sk+`E$eF4}veXkSHWMFfIyuWNwuf;hi`oyiy8JUctqJhi1aUG3VIlJbGw-5*4D1qArXUwN)!BBhO0ytBFP>4LN~IYnuY7XU1!Pgw0_WZPF{s2%@y6%S^aLpE8ftVZW9xt`MWbA72X*hmMo_pD1sy&)JSYY(J;ls~Zsp>==QU_0`9VwFKFfNLXH>Qk^g6x>rLJ)a>igJ#b3DbH&fG+C)}59dpsvfcqA%mwr#)6Y|>{AN|62Dyw?ZxU@-Xh>W`07!3Pbl>Z+D~DNyBS@DX#|VgbPfpj8M;1lxma62iSW8kLt{vGFjp9g&i8f=|1=CB*drbI0%pv<-a&nEBNTiOM2Cp*O;SKsydR~LF5zLldZD#E*hw!#bQplXmrqwy6g-(j7-!yd@1VKr%ZSGfZuU-aJCuo7{2ota@Kp6Ielaf#YtkL*}3X5w3@-g2gH;TlTakQw@EBFYkW@5_|@|{_KNfIP80;LuRzs?M<Ixxi33|}%_DvGQbIXWS}Y2xg~!w|wpM<pcr1LUEiE60zgFmtLP91YVZay;vnAGzj{?Q<gC51x?9GMmV)TBDOGrPWcZ8>D^fP~;ALZTaugkbI*qcP8oe`yPGDp0dl)g=^12g$QaBEeX4A{|v184FYp=Atb534Q{-V_z??sJ`;I6P__L9C!Yy*sXzB<Jk5hBe-#Hyu)SL#SudrpZ4)WAk*5c|*bQ|SM;-BUBMh<dmA;fXSUcKC<&Ij-YaIkNW(c=|Ey<3Z&*vrmfN~2YrJ45@`_Pf$Ho8NuyE&JMHc)q#mdAgd(p{EKCzV<mCDtOwxBdp#WBv1<=iE&M&LxZGTnw8jGxGMHeCv^%nU}qXM~m+n6C)eApC6$Bwst<9(~dg3N4w1w;pq*^!}-_R$Lj$y0-D!%i!X=QKkgDQ%bk9TnP8|1FZ2lk0x+K_ljK16toRT&os6lPA~-Y47^{oq9(bbW9`J|l`>Hw_A_^;zRf*BQV%B9~#ELUpN+v~}Kb1=7MHAGto@;~GGQ~$1sTG4wemRAZd~v+GmTY+Fo+eD@^QFmoLK<x;<Enf!QE<IUi3l4HzlnPO9R3<QF{#Bwkm|`R^;XWM30(4WH-hHYI|ccd8Ra8TH|87xZZ;Ml!(3$q8cpg!BfMqF9^o3o;kxbPCZa7>Y<1xBWc8}bD1lee$`E0(QL_&a{J{rLkNitSu~?^rxd-^0Rp3I@Q#+|Q9kZLzAng+=*jc(sfw6W}9M{NOBB7|l@I%0I&z0#5_bvbtW`Yz|UOffnCLP<#C&x90dxrBxMN&Qb%|Pi5`V%^VO|*dUT<tDJbMGK@bsp!A@?vuc+Z;cvRDwmAfTWD`d!jLLvfT3I9C}a1ZP<F9$Vjz;d%TT2%$9Z({M%3)>Xv^Y7xmUt4KBA;P+K&_aSgvvzH0EhZo7)=IN!oHm(%!H3EHfmIMPUt=fbE8rF0-eBz}KgNmikT2b*fmb{g{B=1CPXqjqa9I?FO^GNqu|1Q-2Jcrfvaw!QGkPzA}AG}!bt;0dBHDnD(N)y<K3IPT7G-%oJZt4bjhQXGwow}ib(weZ7WHx*qY*G$P+r}lroodPF0!8hUA7svQScOe&X|4|*y0YWNtwmWZyRFF_V%A))KlRvuOxwBgh?;fn@CdJjOi=E}-q=zMt`Zxd8b4Yfp0oPbm`S*3Yv~NNjqcA8N2WuN?sCiC7qkJ<w1;+M~PUUMWS{g&(+E1PZdtOfV$}l2lisB?@WTYLj&v8t1IK}K$;z}e-0HKt@`qqK$O8l+>hqzP`Iwy!Gm*!y8%ApHwu>*JKDS_K;2OEH9Poo8$RB{Yz(xF4jT(o5wK|yIj1Gi8Is~$tk6et_NPUpXd2!d&Sc=JU|{-<D-suYUiJbImd%Qs9fH`WOau1vhMpoPX`f(uA?(|(ZoSWX1|yr#U6U7Abi(UM{s<n_;qZtfu@ZW`|;x)3hPz6u{<7$SCc4e7<va&<iKC@86WI&V(`5^TY%qcS#^UlU@OHH6K`6S%}uLuY7_hM`bddaxexIWuJv$qErFEI62rug(Kvye|j7gN1gDxSPt=gULW;5n(7l21*P`l%KkieA?>7_5CuF!W3OisI4Xr$gwyMg{P8(Yz|(k{#udX1_2gD0BL39WR%MNSFz|&U*rWws6^;HnxBP^LP)UMa#g9)V^PecfD@-c)>Mu{LWzYMv@Txy8EhHIN(%%NWE<nFkefuq0jn&`MR9oM^~&x*3(mHKdrlsSCshQzc1^b6#CB3@;JOm@`m}Sg3U@kFGVGp6Y)edVu}Lt%8yZ0jpz87dGOSw;pLRjI;?Uxg!l89pI<&~&aZ*kFz#H#iIw}Gta+YuBmM`7%mj7lR$6*Vp3-Aas2O}9)@kvn^1kf(B0=QHyQ1~vnwx}}`I{w`@a@+xxg#86Pt<ujPJP@w18-nbcH2FZSIijz*Hi24c*MCiJN0dKBY=cqj(*{lNszy%EyygKT>*vZarnZn)eb`kC&Gr>6H+)DcbS0cj(@C(b(FBqCcy6p#;_d?lf!ars4d6dy|H$-JzyUH$+g;ZR4{Grc2>VaEz{`h0+Z_nMjnlmo8)JS)Wg-k=@4H58Fnw(kVJNWBT54MrgLy9?70GLYi9rCAXfLEk4$ykrEtH2p)$YcMvzSz2e)y*k;1j#^{vCzl?wJZ>=v@d)BF6Xlulrh~DLhl%BdUNvd-MIK`HpJ@W}jlH8Nw2nDxp24xHgN&%H_pG1(0D6YeaYADQ}S2r-dJXKCBKFy?-M%Hc5Cu`&@>S!AKgzmDUdsmjEVm3Xq6=x@(-%=fK5d{f&KyO|i6}rG2KsD53S(N+eDF-LKl@3XA@C${D1d7xaS+{695=D_|%v?31b&P+xi(L@XxN1t@|xT0w?snfq*MU(bI|=2GV!U%y54@uf)Md1ER!_gF?WR*_$BpfnJ~A%GY2Wt&tAUf#j@BD>Qfl5_@u+4o)s+V&=EULerG_su|3y!s#aLZ-%grD4Hn@u*%?WdS9CfI(YmpOlXOAN8$9mK{n#TS=_F^yBv|jluLZgQGoT>ESdNc_C4n`Wnro3pC5=HV`ix{RckHH9R596S8Q4$@PTXO|y$X=)IkL52M1(+y%7(TA|h~us{yM#~QsUuJG{B2KKc5Tbi$J7?dJSIMOHx0?;Lqwr0bu>dk4vu>_*?0xni5H6IL+M(|^GNnIMrTA-v%c{(!4;|IPd3R)E4kS7r4VHgN*?P{%Ry>`aNW*Aa2a4WTr2`(#>5Z)wJS2K{0qFSiL-=>OmoU*f6$1kc@S8d^pE7r(DX$`fRLO@uyOP=^<phqs?nQQ8h+`%HXaB2N(Zp2d$F0kt^P^V3)KZlfr-L+e0UN<pefuA{$QcD&Pwe;z!9k1v>o2G;I(ohq55^s0HywpOG=|LM%(DuB7C!g>ZIKdGU6bCdf_6VEvROPkVzj?*Ax)p9SLraC>WQJ@Z9#rOk*=tp)cO4p6p)VdQ)nwFcq3Z$sxQaeth{;LT-dRo^DKb?(5N>P_<?m_eY#XP^CfC)z1aQ7m7#H>pH7g0&$-J+0zO~kH!~HaPNE-wj&u~rRUYc$L`#)bnh&wci=6^mck*%g<<Itq9j@&NGUKEy$zm$`JA{@n=2IYl8<Qe+6z~SkfG3pET(ItzMsKMiZhSd@<=Z)^8+PzKEr9#SQI<BBPj;4#iI|#xg<E6O^AP#c@#`6sFBq>@<6lBWmeh#tDLKLvgAb&*<fO3Bn5GADhe+G!``3sqYU_8LNQpXli*Ic!>a8l}Hc|kzEhnp1U6a~7MvZjP9NnGP_6(^Q`p~$4NfUH~?tlAUw6;D=@?@}G3SHb~*EQ9VGM^j~#oZXVq{uwt3WFqZ>d);Y$jIi$6z_!ujWWTC{yqiOZwwsU<pnt{i6=yB)4sema4mNO5eMFt24$^h^Z$R976~H<fpM9lVcT5CDBg4Piq95)p1bE9<_Z!lA#Le3nifQM3<Zo{eXgj#?4f{6B4xKybr)ZEJl=UU(LponaSC*t6reB~z;BOji$^0<ZFU%bEzQ^b=gOu`d9b)=EV<)6WoIfeiky%HIzjROx;DEEz8zMpW6s~y%1CS><rf3}F^l@_u?qj3QT#R7DF~WUA*bl^A$^+N(US3$^kLCmNhPp<0L(Rem8ZfD?SDE2fn?Y4rTV)72?_#B}3tFI}9zJ+rN_-J|ZF{YDmMs9hJxs|c6hf>%r|;}nY@f$-b%K~!iq1$%Imb)3xklSW#1|a=mLWwb0l}G8{!6g`WL+*S&stu5d_BUakCx5<u|Jod%-^EOfsSk`2A(UcX1o&Fy5{nBd})u($EOLG<5q&|KHAHojGCT`G{H9FJ}hL1Q$`1?8mW(04`*_xK4T1<*yJu3(CQw;ZJMM1ySda)9g<*YnKVaKuu+UtAhW|8r^;+NdJ8Y-zCeS*;ea>FF5BAvHQbb6?@!uKQeViGVT?hVy)WSMS{C*<^eywNloc4oLu$@iV;KeM!;H!Y2uZgeC~Qfm!^hn5jV~t2d=}@;EmzZfs19S~(fx)bpBlX2rG)&zRjB8P6O0V8BdfuL7-~=`zz(-z>7yv{;bnd&5$@SIP_=EL*>~hnA6Qy5JL%(wJ`j1&YF9XeX7d?WNQDjhg@@RXh!DySQZYzw-j7^p_Fi16ZclC^u<okmq}4>O-Xp^oR#MVoJ%#(Yq4MVbnKGb+dTm34ToOp3gaA2P=CvY(7R3aN4M0IgFep!}1yxds&mK=D9LE~$YG30@ZK|bKo|X^S<&vsqMuFtZurg(GJ@!C4pN#t*(HV!PpXTkp?_N<+YqqUK0io7}8s`_>>~-_tt43V&#rZs@qi8xcI`!QWQO#lQZ~xQAuN>+;#V<Z(h~h1RPyy$g<wGc`n?f0p0|*zwQ9`CaZ;;A}Cd3zhpKdtCEc2<%l}qb!^^w6g-XmkNXxr43g>7_AoI$UewM!yyM0UY@m>+3E3N_Tp`0I>zUC9I^iLU#(kgT99%+bH~uZMU?@{~LL%1uvHx(po623HV!IzqQWU>8U7+IpFrIm*0)PMrHHJX^90Mzp;y(358cU7%D#nNmcjjX@MqueFR~wFGJ>Tnj9P!vm_nC+J0jR1u#g)#qkSoPVnR5apkC(F?(J5QrbN`)JB*lASGigvA1X$Xn5rq^pwf`g9X?6iqr&Z2G9k3BC>+j|LYd>dBGNlSJ7piza)e_jTY?zASawo;d9hbMOnlyMu9&8k+tzbxn)2nmRziDJ<#)iupVPi5~EmdBga5yYD@1DR%uU+s!~I#`MKhFmamqo+YXj83fGQ2O&iv>ylYyKSSVY4^A)MAKcuA0T9rCgL<lgz<;y$#hC!Yz}wqZap*&RV{Dxu9I#hpY|L;m<EW{1nndPDr1c=sN2)@>*CTW*j{^I7w0fwPNA@w5ld|k68Zq2&xL21BM%A$mI>Y?D<rLuF)str<Yv2X1A2AIh8r0R0GM+Mvn31w2><QoKj18FQl2}LUGMW<P2-D69+uqZqcss@id3lG7@P;V9oqIGh{WlolQEv$@(Usv(cj1K}Vw#(2@mH@}tsY#P=8Q!vlc85YWHLg@vAP}WL7bKQqPhX6>WnIn=QXPx7c9qmls2Bqrgo+Rx`~r1me4aI1tEB@rH!n@%5P;$d*FyEu-1>5n%}C>9%EzTCvdd%OB{8(FaI{mt}j&bj=TBuY5)L*_QzL+^upolsXPl+$4_vP@HIMS7G)ItQIQ2;B~O=K=a|lrVwrlhau9dX#)Mup=8@mHJ*{oS=K>KJMoftBlTF`piBHFF3ZG$Mgu^Uf38`ZB=do~X;|(woJE`2maO^v1>Opi{m_oH8yHqz)OKy|PAf^VhOg1d4!J}0Lfvqfh8lLaijE5*NSE7zCm0VM2-?BpRw491CX5EQiC#)cO?hEvqqf;l?)#!Fbr^bxzd^wlVv=yj61mw2I;_8JH`nvx6Hp2U*bf=79zjA#u_Qa7*aX?fFz>d>3=Apgk1C9N!&=mhw8f2IY=RJUF{BG{|sL9m21_(g3RmWVS#WF1$gXl?`RfO!DEwMo)=lfTId8jR{ajR@A(B0D$eu#s@Xsz)mMkeLiNk=IJUL~2Wq40$}qOY9k^29c*lVm>vgm&dNVaO$x9n@bX`{mM+uXV+5yE==r*oJ<<__Tf<t}*KKGvZP=n?AWHyYM{euA%9U(8_Q+ShJvs@c3j^u5YG%Lyto;UjqJp2_?0O9P<(oY*ko*sw%x?YWUD{oVADFOTuhS+U?(V>6sX~vrj>R-9FBiVL{4^Lqf2(YNLF~pr?A`Cz}-@^;&`T1uGuY&BlDrnH%&eqd8LwDzXt96WCG59Hb5)+PFeg!k<xXNkLCHML<+Wh!ku!4=bQl?s~qtBtkscQf?JF{sRHa=zPNoioM6HToW8+|4B{M<FOtrAAh3h|7tz0=Z4mU#Ol(Aw<1i{`Tjbxe96_y5AE!O;$VrlmLiNGAQN_PA`d6xMQ*(J@~mtIIGvq*#(PD-#}5fp>9goWqZ7Zb__N<lvck~rE*#Jtt}BaB)H}D-fSNhuSY|KF6ZAM7N3B#}e1va>bFU~86T6mm=bF}TL}($(2P<Gu^%~GB?Xe8JmHyho_9CwSQ(G5lilR~1t{igZsAewCGch0l|9vu**W$X~a2u<}u5W=Kf!YZ8ZN;1hOJdqtX=cHUehs=B#d?~V&OmCDijwH6))Z3xn2Ds+ToX{HhT5MB@zQp#^*rh4Csrf25Am|p{*NdI$+VQW2;@KipOQkhlg6bw`xvxWgw>h&aulMf7HV(a&r*}T*%(xUMFc{NzNn8pR5FmNzAv*+tWQ=8M|blzM?%02<kEoH%uYhAt)=e>MBD(XwtyBM0G&(+Rj<@d{?mZes2RE|rA#TwR7U<pZB<o$_jsZKPyt5)C3>S}cE%@^_}JcQE-Hx@^N@1r$Ua6#dcR1h#uFv~z12gR#3!@rLYBU`iK$50y-Q?li7pvZ{WK<_S?XNVp2(10xFQq7!nL-CNM}-c%o8#;C$ZQRLt$QAXkmrbBCcsiAM%;UZ+Bg0nzBVpeg9skmc&#0alTrM`GF1{3SIbsW|AQ~nUnGD>tQCICiwb-^6o9sEmoYUB$>I#HF_Z{QmV%A!ogws4dPHj6ERu(EYg>8&0IP)@deRC6&+K}GTKDO*@lfPC6+0AgezF(jH+mTsKW*<na}s&;6YDSzla;U0u3cOJ<Lcg-cwb_6Ufxxns~fCJD?RFc_73inG!v0xNQ&hZjIOw3WV?iJq8%+7c*!AnTvxKT5gCIFhT*|01Y&-zy%H*P(cL=s4#&F6D)uL0TwuLzykw3C_sP-8%~%Fut0SQ#4roMAOZk=;f043XpljL1W=#`oQKyi4;Zi@Kn5FF0AT<K1OTBWK;S{kKnXCx00I<{06g%30HFsWpBCs~fC31B;Q$3BIKhN5Kn4UHTOoY=kwWI7K8_7dZAkJ5q@a0BGIEsu>~i@;WPPQTO-+618+*1KN2<7H>SZOD2O1$`4W1!=aQJv5o*8!ak*cBiBu84_b!+~6uNpbHlUy+oBQXh&+<|{756{>n*3_9!Jw?g1WR~!ZN7Gp?3ZaHsQ>v`mH<HX~POX)%Tn{~fYDxs_(Pmt<@?j)t)XJ+WLuBgWv8=6Q!Z*2`4n!EK;;<j((rKUN-60j7@@j^wXwyCzH5%2ZGoA-Xi5#z@R$WH&!INNBJS;*&2b|7kW~5#CVTKQ)a``lGy3ND7hfG|rs0x4V4sqI`8j_$X%Rz}*>_Ix#E8lz8uXYnv_u^(!#>-pHDO{^jCl7jXkbr`+oG02K#c)Yg%gA?5{}LkAL|a*;h}UX1yvfur-AGDKd*wC3Nf3d<=Hx)bN6G@h9g4Il<U2NIM*)=!PeGsWWE2i`mCD2LOGMSyJ~WT=5|0qEO8Q`<L@ZrHks0~fT0+KjC>>=-TuIJJyfC@$2jk%YAqv@}jS}}9{vzzMM3RWH-K%I8Pc_A7V#IOlojWMP2ddT;!j<C(aKehUqV$@Q94Spu=8Tyc9_W=sGQTWxW>(Led|LJqdXWAT`3G5bQdA>iqLqkm2t9MkTOl6WqI3nNHf&|u7$wsxheAGE%k|4!Cbi@dTTEk1S-1x~QzAS-s`X^*^R$ZV*sEF0cE{c+I?zKtQLZO?saP)MYR;&hp_GY8io^{PYl1uvB#XYHZrUJRNY(t4NkOZAzsVm}>OrMD(#(f0l(FTM#|cTQr^%kFx+T)+OzG7*U=@;*KkYLwzgDJFsIzkD7($TO%#!%7#OY*c*q-J_2$99baXGVz6{2*l9mP^Dvj;tl>zxfP5;ZF2k}M_N`S$nl92)X;%Y^8kw-oiXTzsGG2xDX-4zA3Mqv+K5Tby@Asay8Q`f;QU@rfk4`d9g;FD3FJ5p8hyqTy-7YfK`I+>uhvd}F@d8f$OU-0=!3XYSN>p+5*!N@kX@yHlnonRP5j?@PDslX;+UGBZvh+P0a@VKO3dYci>AaeqnInn@O-FOw5TmZp;`7KKaM97O1}TS^5x?*A6_GEumh;aghJ=2jx6%tlx_m5Iw&r>eXR$)5i)83l2uR8v~#6_Ga~WA{=i+MI*XjMUJ~2yw#jw2ZUVO|k9kM3mE2vs}+-60hx{nciV!NFy|_L!!P_h^~;;F<y&8r*b~Cx)4ibl8~Mg9tO3l-q&ft)yiR1uQe0nhjzEfm7@7ewr?7mDNo3en79Or9;nnVOl!OWGn4@g7={YskZ~l(nK7vD0c1hQmY$jj$YCKg8iu7X9D)Fpvcv!gKtKQ>04kLMVAtlT3b^XQ2t);i(;!^hgOXJu8aGr~hG;l`NiUaEu3V7jMyN&p17-<odRAnGwXv9LEOP`)KG7EsTUc$D3Qn1b!n@TjIA60uL!dG|;M4+KePw5R`38-2JcUf!7=B@7FO8WF@ih)<1*`e;H&HZ<u%b$9h%sSBIIFX2(id_?Gz@S=qvkh4&6kdYG1)3#Q4;7ihR9jFufAb7Z2$Zx)2LCCHg`q=^mVP^M>P~Do2_3oy^ePXQh%RF`(%_(%0t$lT~JP0>)>C~pV2EFRAEw{T3o3hivMxRa+)PNh#_vLx6*Ibd-QQogI^i$&nnCOA-OVSG((t3C_q|5Xi@#)y!wp>WWk~$*40tLg|Ysj2IF7trQHKnjz&AmXM$X9?m>PW1M5>QAB6j_&^8>c$KWVmx}lYJR<duC9sY>3D$1!u8YQgV*zW{M{EY<|v1@%GxJn?oxP;1MLZJT7C+07{SF1s!xcj|HQXd?1<f$wUoUK!H5#qG}9aaQ71JTTB2`*NC)-&4(&=KLW>A%<#I-s@rNuxlZVU-j4E|H0P(2<!ZkLTAEcYNF5=IBO|!*zxEwcb8m3)Rky-(6|N=)mr0lQacgPNDqxPk8yvSScGbgh>P>*T#&>3fhu^Iygm$I@0^?I8Tyyk#t20amNhgCZdXb+UO&!D2Wp~FUhT?5l~vyG@@L0wK$!E1%q1K9Z`od5;qnxu0Q5X<hW2U5t0OjGjl%~H&G2<=$%2?e^@-GwonnOCAeE76mvx*s-zj^P@E(D4axqTT%bBpO4rY*Vr#qqL&dz?2HR{ROS~u9<8oOO1*c4@R)|<Cn)db*|KP>{sYI_ydX#>PJ|X%_)C5fu_EM=(%V$XMzH~}<-|o*b&%Uvk%6QCLbWV8uE)#Njhzt5$c4acaK;Drs*KN`U=_x}hSqDap4$@NU7+*`l2ty}s8ik}JLK`6L8maE>ly#EMynRuf^s7WPhMyd8fQ)Z|t!2+twxM`>QCB=$d=8tYh$^UP>z{pys`UDQfyM#p>$lf<tbph&tf~8>IwUdB==>PWhgO{ov71pz;T_(}Y&MdEH{1eL0Et54QNLy$=ZWF)MI#5e623B;X&nEelwM~E#ZFs?&N$LcR4=K>{(#_|kjF75quq2lKS7*Hz{Y+5yoxKR(HUj^aO|rLt!F5b4t0uW0A~d3p?@vB&Q|S@___g1KVmHjb=OO^-PJx+oMd`;REvkvO*mj(^rmVJ0!u6^vrLqktss$WiR4NRucPhhV>11JcpNm^LDhG;d|kh+Y+3)&DJ{HZWB!~VK<}-{jV#sa+}rN$6yPf<%D*Ltm@I}bO-TJ6ipf9Z%<ys25~MM*@CrHjOQmc7LV6ZiazTTtHpAhYY5G_qqvmAQLzrg)l(z)!uK77I6(D#Roc^>l*hI`~3t&-K6aoCh_`d&<Kq?c}7lUSp6Ft&ISpRzvG0)%t*CmW)Y8?YKGv%`hrz?Y~(^d^dmC~u6=#d(dd`8ErKJD4J+vg%y_k2io_ML{%C`U9CAh~|QEYU$V$g}P3ROha^L|<u+f2m}ExgQWfrE-je?0m2P*@;*jfnnJN+5zCFnwtP-DZ&k0XpEu9G|yb^a4Q;zPn;<h&j8{tHd(-j7*2Vz<Tm+tm<A6%MvXT+Ib+VT6NpapKbsMI|I}H+{pxZ^j53!JqEHLKX^AzXHncq;P`fbd5)GrN@|z(&uLG`B{G%8+5yr@EBB;Dl4Bs+W#~J8;WV9DmKmvNh$d?Y?6Y}%*gWYa&@P6Zc8%j6>-bS^Q%&#|?*EjpW4upuX6iB7yr=s!kZ>_<i%q2BWUp;>Q{r(3o?JVE~meE?<01VBrzlkj-6OQr%=mV5ZZA&QXyy>|z;NQ-u(BMAsA|ol?W3%^U@MIHMUPp{ZE0z5Q?9@WW19=u%a}LncJkJ3lpP#{k7ZCOTZz(GXqyuzJZ)*U2{u|I2OUce$f};xrBN_8S@J#@I0bfzTPc`?D2h`abt>+v<CPaG!0Hpbu6;uR#xyVIKY5b50LnR>^QPkQ9kv&xf(@N%hr+o1?0wJ@YF)e5q(B#Z&R`N?z3_>UP%>|`{k+txY%~2=pNCENP`!^Te7)wv}(#*aKK;H9lheQBmi!E(EhSGP#+K==|t&C)O%YJM^%MLjdV_G>~fG2jR5Kxnk2hl&6F!n214fO~7Mpx2s-vzMbGtL5>5+?`E_IZ6NEg<x1(+j~E|4y5{z@aobg7{vf>myx`;;%f>6j<*_GD!{(I&c=%T?+B&H!gUdwMlP)ZOOz3OT7J89`RYkp3I_ciM>52m*(O|&u$A3as}4qVG7v2KYzYsVFPmj<tb!J+wl~rvcyTFJHoNxw{*If4pAipd4Ez#0f;gp;903>co&RT^#P2Bx}#JJI?E7_-luyPPMWihdnUsk_wKc|hq^~?kFH8!aX_50pgwSL&0Ho(ju-YgsF%%o<i_TZG{<OzdIZ^`qp{7$={>>!hqZgNeiaXz?aI3UG@2pzJ!K2Td$M**4wy%I4eV9*Z$SN#iMw_B;+nt$RPtpN_ZhaP4VPfH`<l@SaUj6^c}B!fb9{r$@dk~Hc*i%Ia8mNof1{KCWVHPCsEBSTl^X7qGoCcLL!o$WfUR!CdEl$3TT&zFkxF6h!L6-`Zp4J?Z?={|dH<K!>M|L?LlI`(iNbcD8!4x7pfUmdC5pLDFSrR|R5XIx-F}~HhXw<c;jiH93(dTAK4bB)f^<p?zW=1cBH4kdN@g?FLKUfSdZ=;wRQo;6p&#QA);rtJyrJjk9r?(%gBO4o{tj0>)~l6}<rO-pmu$<HL0=$TF#(8f0vzsX%l!qnVm^y?8ujEbcd{Z5Qvpb}_+-^kEB8VEP?mAFNn+{_@n12@1iHrzZ`-nQ(Su)n;aPq+M=~vW3u>c(ogYW(J`TiZG$N~<_2PP>-E%{m8`*2R{Rtl$2R~kiXBbn^kY-9#Wfx!T_rcqGN}BjU&xi$nNbTa2OevjI3z=+_MbGU|At<lly90R%AxBNDz>*$20@Sd>kVmzX8gnLETY}n&V9UmlCb}&I36zsgQE;{2oItW2&u!Q=TTmnK9=0=}TP?Mqcu=3#I%TBTp>wRze-omRLaeLjEL;1)>g<l?h!^!NY~?1bI<Y~2c5%MxEle+x8WTD9AKcHatdj}&^;Rs8v}cOS{VfBD_F_3kWG@7L8JKz-N98`d^>3$C!j2?4i1G-R^yPfKW@c{v;iJ;*N7?icaEcI}laZ)T6%~P_7Ax(B?At{HJRUhn?9Pq?&x-6QGQylK6`ISEHz{koEfp1s=W>*o|7suR+4cN>szJs`jB;r|R!Ew2Sq8jyDhzqP!)H0V19Q_Rihed)6zEMFOC>rSPwA@U1TO~$jPLSU`Gr(=!z<Kk_UDp>a3!Ku^dg2hBF$en@Xrp>lo3@VN{gnRQJO&fI^{xhp$y(g$6&<QvruIxs>AM=obRICKc8rYWEQc1F5*p8k4zJS)~IoVkq9HPuP`t%yp5L*&ZDeUF#6Y8Cw7DB)qaV^jc2asP=g9MORe^k(0;EB)_PaHi`IZ{{S%T3CM|p+&<Nv^q3w(Bl)J0Uc6@zo=n&?&Alh-EJKI`<5qx5tv#{A%8Ivr0;l6W`g0cM(nk&!Z7q3m2N>})^QT{;W7VI%E8SkwNLA-V=-BXfN%(31RO<8bTIFC!N2A6#9l*3_W)*Kem=0B|$1tqdV256&*by~=&2YES0w&j5Ou)S>7ejqihLMO{SJh$D(SR9SrB{Kt?+~aSNdl@+Wl@ns-^6CI+HOL$-3P6)Tj9p&|GUtRc=S20YK-^dx5yamC*WMyalgZ4nccEXw5x9{GbII=K(xpZcpgU<f7ovdBe+X@R)M6RmJ~`c+VBt2~Y(}KCsLX(zqE-h0!-i1rqEnRiH?=-9I+f!49!ljFZFV4Rnj^(}tfZJP_5XM}9s-L8g*PWJk4Iu&oSW&Wk5!Fc8+V!7CoBk>{Jg3QiC*n=&tf6qg6^{!e8&^2=R>3^6nmjM&Y*$~Sf94x>5sKcXKuFeLFp_t8D?YR3#EAIcI{uH62R(@Q~^q{5{of2c%fCPmLs?4OKxR!egQ)Md4OGqlm<I>M<tsIqW<*#0aF$i8SJIO#}$}z!)0L$z~tIaJInS?6(myJ-n~*16u#QF#7x|6NzOVz{KT^w+AY9}C3-DcA_v(5HPmiZ7;Ryx6|S8tYV@-A&=HNrEsqLL<!Vzejp~Omj#<^uzFFjUm-_vm@KumD$>+~3zGj@YtccqjiMNF0(m(Bs1H6MZ1eO)|bR^>|t@<xAvH^bYGer86n}QEnO-E6n7I!kmP;@D{$_Wh-Hy1_tanV6(!Q`n-dFDjUiBTp%1nVUs;?_+EL75)FJcvLF{S6$Dg3#?+7MF5gepH=q3&gaS`^8Fg^U=De+_kzI#!J;hoKXSgd_rW-kAXn1*ZL!5w_Vpq17@(Z-B5*Q7i$wJ0YqbFSw41+AG`XEthNK>9&p2cCn?>vT?fGOn<SCz5)qXSicPMm{SM`u{cbZ6C0GF@H}g<6&_71@20K?O+MKl}%1Gm@tTSJtp~O_W2}h+f1>4$#E2%(7LymYi5lJo`m^+!;&J%qHd<~B;@k*@1q}V}wmdM}Z_33TfJWx%+u&QZ{pUNHmy(t#alpsAaLFWXH&JLI%BEMFUOhd~dj!3VKI`aPMV%nc&Mr(Mus)=XGcFOwVaRi&Z06+_4KY1%Yi(-eS5MfrE^UrMal#CD1>Onp)=|1PL<<e%iw<^Sjqz0+2#*RH838dA|KWh~l-P)(#3D3aIj!*Xwu~k{yznb>TjyY~7{}#ZTj0~=?zFgEsVy|=wh7s4K`uz{rLsTk@79vA!28YD;VMCig+pUSoo`f_-xO9NSJ%E(-T=4>~;y53q`GO$gg7YYL-Kd?$$<j*gr5WXDjHqz9he|iLPoq8of&E@Bg<Oh+=kExWa~w!(EJ_S>CtTHf{w_5<WERG;E#3gzG;={&kf$Fo;nxXQx34a9l2}r<N&bA`!SN2pQyo@TDWINTru?0D8QU*VdhHHpejVIzrV?dW|JAkbo?}?pd_lI!-ev7&;Rk*aK4msI`~<NG0FAshQ{t$J4^(TOe-j^};4HwCOyF4}=A=PWS!17@V#{V5sLmys_P(}(6+^GW#S~KA_ISMY#-t6ts{KH$I8pU*SX%P(6C9d_*6Y1Bpgy)P->CPa^tu5%fS~^=X_r^w$X$MSlIw5qY3B`6>rsO36kN5x-;8KmTK~QoL$lh8*b}Hsg3xF>E!v?Ib)}~SHAOOM`{J@niq4-sZ9`$QSgB0wj#bgty>dzjzqZcflvwm_LrL#~JDJ*sYiuRh(Pmng&x{3yl_|?4n|wZEO$nas5jlecu%;D}alc)={nC0*p~G9)>wK|?o(Tb3%kjbEQ9KosFSLqT+^sDoH-D$zMx1HpEI4#*wqGp!E0vf!oBrk;#Cgv%4bwR|PXDbq^3-Rr5VG>i=FY`qy>9Z4PuTCklw35vw5MD%9DeurH{1Av?R!FKTS*~(gL=<EihT<tVsK|j@%q7eTYKExDww8On(0Hr8f>D}I#c1lD8$y58LVnE4_(ouMM$2)equEY!uI`9NPL+Z<EK*|@RYZ{p9KD<@TRD$YTXQ#hL!5%VWO&{YW>6Pf7+U)FmfKYR2>9o+$pNoVoIe!D5-VS<!9vGLfTci7XOpsgsAlE$&tc=w=!XO-8Ry9oqiouYS6Qb9@}jrK^h%3l7+38r-*vxv7`(NkC$f>#!GxLXJrb1UG;mmz(RD@s=5L`>xZa4u?t(M_XL>=>5a&L`UR(-NT=<n2!qMhk{gC){Yz-fU;Ya*DfnbFO%W?n<c2<<9cBtV+6>jq2+W&PQ9>2`f`9$yVrDKUKq{&V^)E>9b>K<RlgX`*Y6G@8v#?`HZ+|ozI#{;PTa}pDjH?h;YrZNiDppQ;&x#)G1CM7@v;mcJg0c(Da_Ln}m)=r`*y*!;`v_h(cxeXQj?+EKO~o68H_KFE7wSF;ha@F*I*bG2BFHvHB4$oJcgS=WOfGHUGlCl&$YhD)T^F^Z%A(6~<GeLazYnfUXf>{i-#2JpH_&WAf&oI2C=A7!&y{YWeW65`G2~y&wYEehry;kna|~VMB(-s6xc54$LDy>wt2m`BM@l9}SNu@LRdKlZ4?w_|Yy^5<1n_VWkn6z+X$Lam;_GW{8PS&l-gS){<?R7)Coo0WA{k+S6SRRoHOWk`Mq!6<_7g(0EOTWcg=CNt!&nl^U|6anI>17o5wdNH%umPc1R_w_<Btr99aA$W?@s0&CgIz)6^?%Ja1-J4+r`xZF+r@%!(KM42CYCKa}$7mW@;uhmyH1){h8(w7y8Dmk-m_|#j_?YnXb&h2R5$l9r7bd0VH_)c%~*AQJ}bm&`;t#iKbc}d(pamx&qY4MxS^9pOTF9)6RT0w#m>VetXi%>$gmkW)|laBSOB7w7K5z%F{Z2$_-2(wu%k!e?EXyv?03~b`ZW1r#U-K1Y-ZLniE+sJ^I_FJD5~7>qQ(|;KTAnjkA6OnHB*wPAP4!#WqT1y67TZ^{iE)G_iojXz3W2^Q#pi*j9aVU;LU5L<b&IL8)D5BMx#47jMb2RIxWS?1BqC-{UG^j?TK_rSP1g3Vd4fNuC`D_;hswD5#h;cJ$94`a=Mt&QKI)aU{c_rmmS#j^p`7*0OmJYd*JE<NaA<z_2%I_FgEGYPogb4%0vJQEnasgaA`zNGTSK_K?kZC$Q$e+VXl)kitTKNzk0UnemSM1;Y$0Y&3b4kd<kd{Qd0yFzx@?la>HYERi2UW|ELIXc7gs7i6PgH-Ian6P2tI-C8y-5_$pXqr<KoQhX2HECcFA8)57$C$t}u?v%deA}MlWzFluOk&9!4{x^wib|JX^2|R0H*WtjM{d&Nu4xUMf=+sEhCw71jZ8&;I#v|ynT(p@pcv)4>P1pi%7lk_P!m=((4syf?VRN!!)MdxNJKa8g4D>y987ef~fa8em-`PyBT<3}Vr!vlZQB&=U5k%W2XB=MV?<(RD`$HWj#a3F5KvTI3@N_O{^0DTE)QeEp*}Fa(D(f>@U7{}U(t?&r-kv~}RknRrt5qrpI}i$XU+F(XiH^0RM!y<by}$!Jf&dGDC=TNQ-~iqL+bzOhCW@<Vd$I2vArqWpY_Nl6<@#d$x@B(Pq#3CdMIxHcBI2Ygs#Fn4q^K)b*fA-QyFOD?pN+^pZP#cO6`Gk8#}~&J$R+JX8`f`z{JBMBy1bwoiMGuY=aEek&K!j##4MRAkLAGF-&S7|y`GInJbc%VJuT#rAIDQV&_Z^HHdBa8ZDsxsoqXwCB=XABxk(i-o~kS?Bh5kh9#GmlGMjQuAq@#%Qv?ay**Tnk*42Lr5_-MtBFk)uS)BG)#@paZ{K0mZcj`km&5T<%(XLamOth+pcFI(Tr1k|P#gX+H{WEUtig0E<Yn#muDb9V>mF9DT!ohJ)j0lNd^KMu_UL!=;s)Vv`szQgV4yQ%E%c<X{X`Pm=JP)hsA&qjBh<D2BqXVP5&L{Fgt(h`3L!^kvi{{E_!hSZQ;2k)%50P4t$td5@usT&9Jr=q=6EotZFFibt%VjJ`#0<9=gGi*8DGO=mOP7tfNRcXrkfxjU6s|IDCi+!R$tNq{lBtt%=_ApqBwSAv9LI>TQFL=^om0QoFWx=*n{vw|nWBnMNtiZ{a5IuU=#SI23MrY&TsjVsC#_l3(<9PTt-da=pQP$>N+*)PrxA^9nt4$Yxu+&Z$Av>}8eOKzYo?(wiN=?TS<G&|Lo>aKW@JoJk;#<9u2Q``d4fZUvvZYoE02lvM2nhCj&915Dc$4NjF2xy5hLzv3Yk{tGh|h%m#<VrC6dVV$fUIFjzLwP%sm;QWyl(tkUAeK#if#IwcU_dMlp>l*W)n57EQ_Cc~q)2&uLCur%J-HXDY9`JjTz6J*;CMG#cf8tTP=a6f$FI_0sv(C2H68nPa|U8HuPm@r+d2qs|l?e!9tDr<(G~cCt&~pm(M<4eB>ytRno!hV{Xrq!;=4V|j)_r&WcYK3wr}-%UMIv{VsK$S9r)R5dfN`Z1!S?JrlADq=a289OZ>8DkQ2G0w^;OIkA$?M5kcrX<d<&cB|D;}`kt9@YI}X~ONgy28SBX0AgwByVNvQzFtLlf0Lz%1OS8;Tkd)DO$@>n;I!r;#C{OVM3M%+Zx7+NVQGs4F|gF<WuXZ#rUNS$#CBKbc#Z>A_=auQ+bVUrsh*p7t13tJe7UFu!T_%nKAWKwG?xHL{x8$J7XdbNoefKVX8=y4RQOKh6SuMhKso$bA<^YKnx;<f|59pH8n{OJpo}EU=90CS#YqN2WO)*;dD-tQ<h&Ym2Qn&>&R%P{Pws!G1R?H<RE$>w;#pV;9vka1kmdQ)1U^i!+C$ZssYYO+#Br3eO}=;H?Rvv=eCE#n^MvfG$MEUc^_PN4;Xh}Y1}4q6JVe6&BMqd^KWK2)^KLwLGO;ZRcju8N(K$!eb547)B$7<G2l{~I9Hmj&{(G9;sb;RcomHPBzhefg#_IiP}GK#S~BglH5sv?!kLg6agh93m3-Ev5QP%R4khGf6OW8I#fw;DreX<Dzu-(H+_he&SeTfCr^uJXcdh&f4qiCHA&N{XInsZiYi&ar3pp^d8Av6{p~Bn4kUa#iTl)v;@E;`Wc)*b$N(n*jbS5&2d6CxjKvE+@dq}g91ZbJD2ujm*FU0H$aVWCAPNXgnfOuWs$-qShM~BMVFxvB%8op?y4i9r#AIe>WTc|}*;T1}NMLC8}ilyKro_%@25*$f;jaO}SyOoDXYr+WCf>Iq3!JO?x=rj>#uyx=-)(bjnG%xce)-&cK-xw>Hb~00)ow&Bm2x{49F}<y70He&UQ}e<PN*pNa9y#b1_eYax$dRj{37T7mvS;!9&N#ads*%bo{tUoO#v-c`pDz`Gu<&SI$E59Za$`Lztc_1kMt`XtacZrmj8!%I+~RcLy@!Sc=>J)zb5b3RGRgq4*v0p5{ay(Nz^^LLOo!p;6pFtmP9B8~JBHo-T8J-U@}?JvZ75KFKJn#%5Ln8LXzi7g;3m(IPtI4^1=PU~dT)BE$!R*)eDEg(gCu-zdsn%xE)P*1L^9IJSH@O&c8A3y{;EF4k`*TJ)cuNlx482csE2m>1FRr1&cIzYB!ib)7-}g04sZ~7x=-Gb-M>Ep+v<HhPtyAv`KO8=Swku32xal)CnG`wX`KI5p71Jrp-}w1P}#BKf8hiwWL;4;@Vle;kf3aO1jIt3L5FHsiJDt1{^Sa%)=>$bBJEhdYJXgls+Mi@0{n>W!A=4Ui0dp2#UF)|th-#;3MenBu5p)ww^$9qtt(Rtxf(1JKN`+twIz+4KqjRZKbrw7jTg>$SiI_xA9t?K=ARUlcy!B_2Voa*ETLaP;eS^K6n{`iq_EVvQ;yPDPgb8EmDq=@hS@iVpYeYSfnhfQcoc=sEJ@5m+=C<#e!X>;%L|%Yf1)umryWMQfu820@#1{bHIe4*1953?e14^o0peY^7VIO@KmzbT9yt4;Ah~$()K~hA;q+#R7C@aRc>7eErjuJTp~Tj_xZ>9U2Jj!`Ku{osopAf2VjP_ww1NH&w$^#S5Shwj0M;0UhNFEpQL|@0A?rZuL}Tr1v<eDdf<qDvg9)HX8gxTGvFLB?uOs!3XD~3zv1v{GJiVf#5uz?%a5X#p6Ha-E)3B8#$8X^~j;)<^z?@;EetBM!{;7nV@R;HW;YvyeRnqYwSxvWw=fg1c1}pOrFZjC{4aP_3c3uq0SYVJF4m=YuX~wi4qm^JzqKBN56>kxG;UO7TX;2lGogRe+Tl4UVeEn6GWY;Vn);l-HV(lQ02Vj28tr<q_H;K^7x2kC5DyHBedhwcfrdD9pChb-{{ckZA&*+yJ2KPu)fpLsma4|6>18kreW^MW_YKELRn<_M7lt$<GBLpc1i{dL9U#Oe?PkiC&w~5aHz3NO$R^FXMQvT5aw8yz-+Wykq2(r%41E6`E@Xk+`?QH>=fFVtyAy8L<kgF+-U0UsVejS`BU3zkHSV}mgAKW$KrlD)EKjhD7M!RaV`uy%f3&Pm^7ZHby=(yJDEe2DZabZP~FE}6qZ2jmsf*?S-x&+k$3`p%qp!tESUGIf@?vXqXh{qN|t2{FdjG)~SsD~BWu1F+&L8_k8L}xJ!{j1QWsBKzbj3#<VH~3UlGKWzB92L*#GL8W>QNdyeU07(7xclL;Go6x1XW|h_eB3%?YgXttikVagMd6Bb^kg$ZKFWq<xk96sTGVQ>9H&+U`|*Pw%2;j-e7w&XeK0<R<siR>cesk+{c6<tBo$XkG0HQ9>jg<l!Y4u}A^`uQtKFha@@Yu`9qZq%5|A*uXM~)wCeVTM!ti$Ho=@(%cZLhiOHla&Wd#bF>R?cWwabU%*XVfF9Z15jr%5y@pEUvj0iJo7k69mMG&~^aETE?uh}^$mp_(8Bff9|5wf59UkfzrWuuZGi=Y}JMx%;R@M3{q&gPIi?bK9lcu*VX==?Mhs;yM$t8O?xZ$%09Jtp|BGOde;TBXux;TR+umuwbrg(se<Q5dho4ORc}@E<e6q#yht|+=!8RgYa$0hD(|LsRRiI724jKM9I_lV07l{ksJkYXutL&AbDU)6}c8QrpZ$qAo?9u-Kz8wXZ;s5<5&P>1+uzkm4Wt}L1Lpl$f;T&->{|%+IARmttHIig!B>r*AWtQ^va-CpQj4a<;E!sT>#n+HlO*U5NK7u0psuk#r(dmj=o)%aREu<A?;zFd%1WbMAL`a`o~kk>nS=z0W;#m0O`}Tn#8)ya7;ZESNKH+ptzcPqZn0m-zwII555_2ATQ;Oz?bNG+7zYI(HmX5L2dbC8>4&aETpR^azapbCz`rY6J1_HcWnYl__>R`m#;(?wz(o7!Ilou+GiQGEl^<v%zp*Z$7f&3sh?bJo8tGc7MW7Qi+oRc3kH2evukdnDcioFB?0y?2bf+`AS!n`SfqBsar@Qa9KX&;6-6Yu2s~M<fE%p~ic~iCg_MO&VjLq3`LbY@hw-^nMh_tu=W%yG9>mmU$cq>@%`uos7;$guFc@!#t4Qp$r64u#2k}+31&gtJ4bwjkvb5c$)bHBPJ8LSY|DN}izBHn>`{&4AYQ_<#$fHJ6otf_B3%uJUN-<@mx*<Rn?6y%PLZ3f?UN4YjFwx<I=i98BMOuNE4%{;Q3nCrGd-_~sE73<C^rvX8&hAx59qJs1<Z0|55zgwXrvmiv<paAm;UY!)MEL;20RUiG=H6=3$AW|kJT#mGOe9<n4tAhi!?HAU&AiL6^Jn9Idv-4WlzNd1PTdS}#HE;Ho+>f~byRr}N`Kt9M2hng^k!7SojYFlHM$iyPgThgv;qKzES70&jaNUde^o{!LHO3O3PeMtpo|Jbc8cS2CeWucPO*yBLLa#m|FIC#imNph;o?~E3b2;yY^_yHWA7TT=$57VKhng<at$%2)s716m(C<@(rqR}d2#i9tbJk`K&Y@*j>a|m%8ovORHeU~1n6tTt7bHga)}9oJs~MB?M?7pghHwv(~)JO<j<y2Xx^spH4#vRt}|0#OX9DbfA9Vy_@_W4*|*ll30Npic1lc$@4N@0IRN!Cwd2YhqDuxS6K?Q_VS=E90u(Ohia`V>QApoUdH{A#e==na8|pnDha2zxz|SNd&v`H~O#$G&R?*(K|K+XnH6EgZja^Iz_pK;PVwS#JXT?7yC*fd`MJj=(V0!i~WFmNB29hP;2oj@9ST`9^f2X9AZ*fjb5DXTNe>Vh3#?^@8nuN4>{nD@--bUbAL*nF)mhU;hY;8L4QwWlbUnFP+pjZ`@xMQ=I)Y=9H`GxGS7&p(t1)?~tuqzE%{D*aYkm~N=-0^{<ukI@m<?od%paV66duBBYqaRIH8>DaCg90q7JK_Z()L!|-QUkUWgINLWc?o9Kuz37CT!yjLmxzMy0%ATD@@0V)8hNF;hQ_aBb-Y=gy+RlMM#xytkhQ6>eNr72=?0s@trlkiNz9+_ff@<Ia0o%@krk~VP@b<Rcm0Xb0VCTOzXmzqAiQ`0d%~@>MsGGhUHu8{vFNK7YP?Fg(9KsAz*A*$5lG7klmm2)RQalD6ddO4bIC%=+3W^_u#};GpaGORyg5KOt)!W~Euhxqr5!<mqZ^H_VU6oR`6%$1372>&I;r6iK~lior@6P*z&k!Uyef;fkNRP|h610W%cLe#N@tN~hZbVbIiTN4+mg*+21ztdMymt@A4FZvU9fZ&bC8&)s0Hu=nr5*ZC?|s;DV!XshyQgMdPt9JY7)Im+5i!a2L0tV!-sY(R6RJG^AARuNqKcxd@6aez*M#wsN(ln4y9iWuf$&6g2!Ev;#LU3S_7Y}YDslTOu=^jaKf%Yo`Pu*@S@Wum9=D}o*zI$Ey*JY^xxX`>%5Z{0YF3~4PpuMy_)o!^*?!O1x8uSu^v`MD3eeNOCLCq0;HV-3MJJuNAOOD)B()EciMjREHAmhc=Z;Z#5Fj14FkR{+5TZ?0rU%28i>p=JAMH1!3pvo@rGqAq?9rxnUbuOX>ViP%X$W0IdP!@@B%0ULIb~~*ZjV3S){n%-2dy|?maKtIIX_u==`~Ut|1&A;zOqDHRtBHopi|T5~@6vukQW33mu#ml_(c>D17Z2JBEGl_?$!cf6z5;UHQ6IUqfYl#}4+>z(iP<7gP-o7BoCa(4Z3G0RxE7Xfmgpo;M0sMj~u;t^ad?T<|laTD>4^siYO@y1(t}YRB*Vm@jZBAMU<<@3q_b{G&sBcM6LQinZ3IDZ&?9hHni1^SIuzUvDpe@4@Dt<#$OQnKf(1TX%-L4!dK!iwhU>Co+84aG51Pey?xe>-x6tdam7aryq4~I3plvG#X7*smGU{hzxhfHe;jjS)v7FK|@QM1z|`9%R329OK=#43#7TxN24$-<!f<2M(FTk+qW_L&Po4d>G<XNg<B-W7}=$jsi4QsB|nF+9fCoTsiH4@(7V?$)8`<lW!KA;z876b*bCx8c8}d`5f`gPIFN{dmTxmR`?n81M}J#!EEet{1%P}QhyG5RPi);e=kt!}V_7)7+hlf3=MnjhRcWZ1VQQ9~Q{xa()z_woZ#Q?nVC3h>3mLv+=PuVRv%Bu+ARqvMJomjKle=zpw<vP^xAG%mS!iWpiO_0Yq6<$eLs}P)E7DkMZd)y%H_08dy4%IBcO2e&pY^p|{OcM|8>M*W#*%kTs_xekEw}3HZ5U?*HOxlhh{AX&&nFv<g-BZ2ppO-&tlyM|`H$;bzP?v~{hVDZPz($R3=E74R@Tjub^=vE9DVHbN#TNb@OkVB2zWr^LiyZF2^Hepdk(tzl4G2p6QEB81vOET(BQHHMhZ#6iC1}wWh0w1M?)a$st$+52e(yK1w;b~h5quLe7_CfN+<Wbz26^%?GpC$mj0w;_l@qG<Hm1a=s3!MQgZV@^Sg{rK74Y${Uc;|@SiipA9Ixc9{i8*zghbClP<ZR<o}m1@;mpF{SZEs9{;`P?~l;=#rPceODMY?+}94fA@8Gf>;f!l7mh|TQ|0k!mC;NbT^fmoO*k1zhFQ>kv(jjl$!KJ0XeYxQ%*hkQLM5XV$*MM$ZX`ZDJ={q)pH=-VhUude63~az=|Doa`Gk-&;z2}w2~sD!kwU2nl~Ez%HOa#|uO$`CbMf4^ni<-=_Vyt}2>tfKI{5ZwU07r%6i?6tg0a|aHc<f9ihid;AXNnz4>_X=tLysKn1kQa6wUX{SvTLHq!kh4<kY!^7|TG~$T-SCGBFmEDVno_#Aij0^$-aPae!n%Svnocq8S<!HWq!8w3j|Oc3PZB>WQsy5^u_hR@2P6u^6p_Hsg)XjSH)r260sq)kg^ftOG!z2Lc`nP(9EKFgU1qrz`G+pbsdNwSfk$)9G{`oenf18kU5)o-$=I7u6_<2(qxaxX`uMdaW+)(kQwp6v{!(3ZDe%g*t4$MGX!T5(WU#P@$AoFgd>*7(6`i1_(**dbh`W8-OJ-l!X&btoC$AcUF`<CJqV`&>#_I9@}_kSnL$CRQFRcRbnn~ZO84sK_IN?{X4iUUGsX@e}>+UBa5g)!h#!aLn-P!GVblR3Zg1@I_Qq4qcc6-v0B9{uL`bFb5=0t0Nh5SBqprs51nINlHI|DX>N}0{{B@)js9}=yEVRr?m5Tq{=wJIBXf-3vR_7SxlTfU9a}zh|J+-+?eXJ#{+8KXiu~`^=dQPxLvQHOH@5r7aprd{Er>)Q0A$vE{l42pCz~AtW7Bs0+upVEN4Q`Wt&9pDw(r|sxXkdK<X#AyB~Xyxv3uFYZ3+3G<aJK&MhGAOi}K0$=*|<i`P1C)A8hhH=;YJS20L`lN!J);0D=5BjJq56<%<pzC>qfoA-7MZO?2~i2zmXhR;RP7s-iKDNk{6mjLzc5RLh8bgHp!C^LCET7u4tb`r^$D#Rv!DM2Q*nac;j=AJivxyB~bsZY`$H+@U%fkIqJ03tiiIU11%P#(~6Iu5lObnk73f*t&>1yu0CrX*E+2DZ}pPy6MG*awH7K(RGpq@>;O56s@%ubN6;Xzy8=9mG3#zcG%91a|08XlNB*$5BZV^d%QjSG3Gqc*i`B&vT!&{)k&2+J-5J=O&z^b(PLNYTGtmW7tp$(TEk%Gn=I-dPt~N7RMUb{3Nl4m@f%aiii}&=Ql}`?tL54Ul(>Fxvd$uDf?TrPA3oP4V!7{(%CMI#7F+zr{Q6qrB#qtNCu&AQWggt#By-FqOVj#}B&%{=rwgAoI?3|HjEe8EZD&?ZylI_uUy}DpR#wbiYG_w7x1279rA(>JPDE>)cLG%mBg3i;2Ij(geXNX?BTtgXr_5C=s#4virlU#2ub#CV-=xsTqq|VTh)f(BElrI|Cz5MyR*(6ds@+!#SGg%t{j4-JCUv>Y3>GY`bI?{LYLrWqiC_^CD??f5WX!tiCf-Un(CT;=vgA!Xmy7de6EXE{Ot5tt>vL(K&+fv>T**`SVVD~m6LX^@YTggIci(?z2a>G9SROn|WhWpLqJM2}SSIFNOkIasl9jw9873SHj&j!8ZS{B<XM0+1-SD(v9<8R%^jx&luCGNKX|pyI1vMw64f;)HhK5C#W#>vcD-6KNprCkoE}yAu;Wm@NXVZe*#Bt}%Nj%c+u|-MNF*lKD7^h(-DI?KF!!V2mZ|#_5TJD%eidZJiBq=yUVfKny7t=wZ6twfRl}0luiqfp@j~)_5nG;tHqIm24e5%QBu4}fU$0mnysK}yWEObuO^oUr+Di*I+R60c-tze0m7L6ud+DzBd6}hYmrJ}K?j$n_6In#DprBjK3re;Mlmk9Pu?##Izoft4!7+|2frq~#;iHc23Bhj!T#ypkEwB~HEY_I_Z3KJx&;=r9o!=W1P4r*{9(a>p&F&b2tnkHDV0fkkapcZ`egF)hM(#&BV3J&W~L>kS;)i_1bq^dlXb(u1i_jy^X;-OHw!#tHvMPeRh9f!fRf@WaJ#Ic~zXp};e$v_oKMN(nSsxq0Ncz7rn>z=mKW);O!NkMU_XfCH9;)p#-6Qx0+p`jKHiH2He<w0o{bIwQsqjeo>@zKSREDffinVHd8&NMxqrHNcs6_~>+4910O>cmro2y7#X-~fa2zDa}#5iXBvE3N3HsPfbSB{)F{9;%O~B6trU(V0RU;QJ#`2!MbD?V%TVJTwHe18LY10tVs;pkEjr!pnyU;Udrg2lV=7gM$SnI)2~);W_UHhj<8(109u%s^X!cKZJ#N4*ecT%JSeGd@nvca16)*#^d<V{XUSPQF(A~Xb2~v!;1|PqA~Cua41sBh6o`%2GVdi%o5Q&_kr7ow+>+)0~R87+=kr=y!hZTbN~bnxB#XECV(sj9<S`sJv;zW*${3IJT{=vxdQPez|wwCyRVrJ!%%aQ=}4GaMkGC)_IV$ISSwX2icxP<syH^9=AqG4OCu2lTHGYplE@rcyRI37i4$%?en8nKCeobR$M$Su^2R1uWJUTA6R8?yc~gpZV^xFDszFrmZThaMML^m(71nZ~5Dvrd8gtpWRSN>aFtvz?tuPX^6|gZe2OoU$CEy*oy<4A)z-Iy$XwdvrDwS5Lbfe;;svR7jIbp#`m%60Xhq^>FL!_C^yg(GFNfwHf&{4gt2S6gIbCB%{&A{Kw?|o-T<El=5>Yx#zjzjmi-WaO6v1zMGHL7yRb!7AdTKmE9wn0gs>lsOKfJ~1Q4JbetoHtr7VwWACSNBuUAXV6aJ&+K90R(UW0X&vMAklOi8{S+)X8pXE*IIW}+|SHF8E=Rs;(w>l+wJyGlusK$6(lOn-nQtE27SC^ld?U??d$IRy?OGob#dd!Nh0vJ>DhZ)ksVU4@?6sS%=w7B+Afsn>r?2C-?cRz^vg`WOT=jh{dlS>Glk4TGtynr+DPIblS5f=A_K(p=QjmyA|qOWJ68GVKBPzs7GPvCW!ev=qSM@OjyagRKg~*woM>Ltyl?#0!gW!cH1*Nta?woZ?4gzn7KzOSe`AKh6bS}}b=~BcvXw;cqUGs;v{I>f&k0+*aBf&KAC2a6g+89yp&gewHOiCA<wCJ|uqcAWCX0$N&jrfZa0`n`=b>)axw(lN=HWOzo(%>qrq%3Rm}a-+azXN3kUA4~hKK6Lp1jHONKDenm`fo^YM$Dosi}Zcl-#5VU0gsHbH&K=$ihr4PetyoSE9u_HeOdMk5!pdA{i4!l1ACspIEAEAzMz{dUuj23aCD)G*@am6QBqJ^H2aF9*~Ix0(m$ZOhO>d(|yFDN0l2Ii<1aS@ra6tD4an=5l0L#00IL*zyJUq7zn-eCSo70AtD?XcK;yFZc3)q<w9v*Ij6%x(L6G7145QO^!sG|<x5NriAPv647_ort-WN=r44ndJDWj@p@RiI=kG{iBH$=O--5-@6%gq{-W)(ia7h8P9@|=Xm1g^v^L!$EC{am<sr8agmB${N%lFhI0s`OIIF=~3%?3HgrgXER0FcHn4RkOtr<dEx`dV2u06+Z%_z98Dnk%lhtZ&KLJW_bZHge>?^O3M{jtB``-IGQK+-Go?b3Xq5?u~SjN7f;{OgxSHlQNM6e9HA{8fj8z7#k3ivXPN>*X^K;EeCcVH_q66hd45ocOkmZ)kUAy$QEFlNR+G}HP)a^hjbFyt+ScIEPos4BoQz1^aRYeEVk1l?9WL`{&;jR;)3-O;c-j|s+i4fbWCW&io^DaMoyGbu*kBfgJc#Ln+Y-QPb?EAj7LURk_9lhrANsyR$Zvlf@|d7G|`0#W=;)t$)pi5PmrfJ=$Y>Gd2T<0!reUOkyjR#*9}Z!3XC{Ufx%Qn6XD63Ga=Gprxz+*LUZ<yy=|m05QI5n%CU6}!j+YwDJ6|0^Uj&K_yhe9$dZ-_n1`t&a1!R@&>UJXR3c=%)iuALX*RMy4UP`fm-5bqi$oZPX&ZgexU;~?-brH)wLs?dw8bxfn8UF5(B>ZjqMl8I#L$iy!-nGWA>hCsO-nT7wo3#0LP6F|Ol;is*V4;t5XWEiGay&mZZ+Y|l}F9N;yU#@y5>$#XAMrEB6Ls=A%DFd#8|>EEp0A_e8W)e4LbMB?F!8!$=qV!B~5oCSrr>wd7lp#0A)r7)LmwSsPkj~4-2Jd?kk7Tvtcs5S196AKZHna__-zux&?B(AD*onx3XlC-!P@GJ?5@Cpfaw3L42TKC3jd?8^MZqr1O9RqDHV)y2{OPYyaBlc;C1VSwo4P9yqM)51*}R#qQ{p+locbE1L$uT*9aH0+n~mFX-vXJ3B#LXdjYQH5d%F<QvBrQ9*MVq*(&nQ%QhxWTb!CHYG=?fmB_i@s>I@CaQt|=VC*vx{9^z=!Xy_cW=1)HV|@-i8KX;4(Oopd&RDj-#V_nL7q3ig0Cg*sW)k^h(i^=Y2S6%h3Sp_tG8~xSwOMS?9?WR&jeT4M?pGy+>@!XGZ`fZSNH3)nujG`V`eLF@xGsUr|O2e&$AzW815WLXl#VN=kS%dqu-7zd4hE*qj}qC*{upm>XDoSU9_#RdO$Qxd*yK&daCE5a+d%(ym;&+9Ur6lY1AbL;ApSCILJRc1$nE8+fAp+j-2)$xob=N<mtt*wgXr`j<GXESP6K8-8mcG4J9h{Q&`EclXuqb3@PEyK|=?CxG*ewjE`&qjb)HW=f{4SF`o|j7XYt8<^RH?Q*qLP_Lkqv;$m;z2jC4ToCuPo29mxB^&!TLk>~4WuW&HGBZ}*rPAC4H&$(4g>9jNn9PR1CeQ-jyo3t~ArzGcZF(~{;LU2Mgq64t}+udSOskyYGHee9>ApE1j`2eOI3;5#16)z}Zf;41hHf~f#kePx_4!Rq((YZGID;~&*@YR;_wISbhmT`mHGp?U`C6a9vh==AC3eDyLUHwx@_DF-5{bL@95*fPY-^v^STGX#UD3U6#p|YI2s-eLK96{N^NU>z1w*{s`<HBRFUq8Laypy}0NDvW-OJ?F33!U-qF|n8+=g`8qTRQapKj}CJkyUTu-GjZlK9>>;1x4YVE@GBi>2hu6emsPf_B3~?jbECaqU=*H`n+3h9woCRCI^&6RnOwZP9-MIf52Rr*)aUoJc8ZgU1NyLCO_~mu;So_eODG5_jyvkqaG%8BB?@l+e~*Uh;$Jo%~@TdP#<E+f&?N^={jC{t-A|a5yCtN7(2(`3Wp#wYA>tZWg>D3%gMW}hW?ByjQT9%cENblLHB76VOO&<n*l7*{`=(OshyE{@@Z^f7=V)ns*!Ki=%K$>D{C0#QIN?OKX0Ar++08~C61@qn|~a72}TpqK_tmSMTJ?lWPcaUgYQZa8v-!|8`T|(l^1;wsEGz~=18I}0u8JQy)xLJsALVU0ACO?5LX(KS+wMXLi7;sq6l)ON>kpk0x#mn!;9nd+bgP163%3P3X~2j^Q#O{4!W!VioWV=du$4?iy#VIT9M|fUzO|WZ@2Gs|F<qg>>h23s{z#PW?$4bxDa@FjmnX*Etaf#7#h$Hd3O`mI-a{O+a*A^7G}c2s&?ER9$Y;329|EuH}ceA5!M*zq|ld#uR=ZFsf^PZfLHf0Bjyx9eTdf-#Y9E%EkhITXA{)FTgBvX0+O4PS=_2doe_YRK?Dyqn+l+Zbllzw6P~nIJ{SeT2;61r(NpZzyS&vdA)5U<S)yRWmX*-%qs3|`l5!fccS<AAt6Yh^$WC!?1ch)q(sK}jErN*QWGJ-6?U7Lw_f0bzG(gl{;r-W$T`aMLAXVBQadsxhX=Z9?CpDd_qmx6mL2jcj{md-830~>h{w#-swzWR&vzDyU;+U<}{6M<_AgV?ZaCW)VRPL0YVv4=4Kz~q%x>bQvU=iPeSKR5c-0@<Iz6b8%egvu+hGQ^Sg#rz#fl;$nJPZAlZIQAO83Yvh=x+?8<VSQ74WCDD>(1eT&F!oXw<{MbQ->7`TcD)`yBcxxuU=*TFHafDja02Qg!>4Mz43E}^h!gd#-t4OmCW~mA_eeu+<gB}^I&hKTHI`xLBaG2Ly7Q6MBPYZC(emj%IT=2Ogf_wsF+3sYj$u-KAmtL#7TAgd3}hLQ_3dd#P!+es2Qc`zzo8@jLl~U&bY=e^21aZ2yWtR7|_VR2`Z@a1J`S9xkr2rsU_y_c$IHul}PKIlj$G<N6b2ps(h58(Qf{b*a)W|1V|(`s>30m@hNyY7ps`_34z20Gexmjuvsw5RVgWGvS}F)juHvGd%dCC?unT4;iA&qT>6@Zi6F%-s7gY(I}X^b{Q3@U<|0eWBo|2!xzT%hW9%R)sF`EY;?PpJe&GmShL3QCV0TeTZ3FBhygV@=alU8a**{r^DsjW99NTC#)GOOjhSOT+1dRh}T=l4{bBAnBpNA~l-?Epmi%^Qdv2X18(v!A{2Kh`xA!HN@G{W}q?GBBw%FC4Me{5mtrhWQctvlNeoz|CpW<?u0qQt9-x&HV0PY$qMCLmYJpx?-kwsWv&Jd#sC(TUT9ilyK4l$IWrlh%0lycAM}9gfc2X-o1l^}m0iPA3H8QKOm4IixNjawQj;x)c@qmnzct{;Yky`VLpzZ`-0^+?tFo#a{WA6(A&ZSOecbU9FaS%3{@_`yZ?#>Ey`j5;D4nhaS$QSCML7TxZW%D^9|(rFz+*#(ozszOgO$#OSX4fdl?rD)jSnmD$nE>x(hOv=NRnOd<%G!A(s-77VbU9CezHX4nW3tC~Jjn;if`6!S!;b1t6e@PBN(@9G=JNJ1;eZ6}d~#r%KFU?H##Xjs;_i*0mx9ViCqKWWv#)d#JjK?c<h@!0^7Rw!E~Idw%(q*(+C4KbvF#5N;+B(cD{AWMm@x80SJ6cnYbSQck1->Cr}YITozy!a=l{j7+}EB5YZt^IZ+*EB7GI*gc0mY8^W)4QxQeY7(+H%73J3pN%71*_;@6D;|j2p)G-WhQhWnOQ;WnEQq9uyd`8O@HWUo9<}3EZ9?>PG|0K9Y}NbLX+*5gpr_#%Lhk3AkSN(Tb56z)heTVgY{BgS)t0?yTa+w_+H7=(UN5iQ~tIu*_RV5z>5elfR>)lfwL<{BKuy<{A)?%WhVYb>C|gPRbQ5_Bn`tk05LlQqn37bKh#(l%9Y10C+dXzmMaf1lkpmg<RY0AMq`Cp7a|Nac=LQj0T<ySrjxxN<M99(znejJL>ot0Jf{d`U;9;*A+^;A4vkNNNac=R4`9Y@8!=Ksd0unsOP3kjBM;Ej$Di~eq;isIg8ba8rT|Y95~o-wXY&poFt7jqKd$N69M@l(jwv2pzGg|paZIN1V)77g0djqgiMGIRnogJ~K^|$^!?tbkV*8{OM%aCQ)=cKSbgr|Phl{X-n_y`Pt(lCX(Bp^VA(c^#`e7zbp7e>dWQ&iY0s2Y}=Hm!8Vm1xp1v>Y9gQNf@K4BXO*T&W<2i;`^G7|0)d+4~L9Z(lX*lKCMJteKQrv5ePj?TSMs})&-8uN;lO&Pv$)P#5+Po6Ek0!Bed=?K5N;ON{dL4qP0JiZ))6VXD<?JTKc^;?FS?v#|#8X#JW=?53-(r=^_sracip74CA>K6p!=_QV5d`B%9ZlBr|vg6ry(7ON|abHWFwBB!Xu78xa&n5`CZUd7idsqxwLF=_&60rVmjJ@SJ7ox|wUB(uyftX7Tz~~~FxtP+Z31E~91X%Cw%cJu_LYLq@YqAMJN2ny_2N&8@sHY0+O+qsRheI=qRqF-$ZqY12rrSYBln6e}@SWf5MBAKY_meJ1!GN^`a{d>$tZaV}0^)-=3cGki{vhL`z4+nigo%Fou+}ci3~Ged+ga{-2s5Yuj9-K7hwHo{g47^h8*y|YNZC%Oe}?rYq5lKy!5tg)l^Memf#jwtLDm)ZNeiTM!(g?9B}>S&VReoEXH^LABU<Go4_;oPcPgIIUZ>Wi(RXT|=d%VbLn-N@6b%ai1b3kt+?!|~d^RrqEKmNsQBqeD7fCIggl<NIVoDW+j#4;myi9@v=CO52&|Pq7QRYa-y@S611txK_eAuoV2|MFUlKDLL`>qP9A_-c$>GMr875-{QryFONwWK>YirWpbU1|nZVPVpBgJ73<#(%pu{B?q^3Z1!*nf+mhJAjD!Y5o_dQ=3_XfMAvMJQ!)EBH$!)p?mqToB6U~VQs@Se7XrP_OeuxZTC{Mxa?gh6&+nX!`dp-3iqeoT>P26g2XJMFcH22!kEc81g7D4r>8G(;OL)?VQD{Cec|<A6C5~b?TQ={@{1u#{V^cz`<)~h<=L~bUSfhU@=+9aL(FHY0vQ7*f6Sjj5AyQ+>HGN&0WL8P8H-2ra)Re+JXX2?tYF09{@7k=_Hw?5oYslDZVAgRU9t&rzBD~hRS6aJp2i~p8iT50IM{V{4#9ADCD7x`)RAw*q-hMLZ>WcDOwDUd2JyJcs)1?f_=1?Kj^OT_`yfzt)BN<7loi~+LzkbSPG3TaJ9u(S7b$jTyYs38700jds>o@Aw<`h>Bma(3ya8%Bb!TiPa0LY(yKq`H;lOBNn_kt$B4ZH=P(({ygX%h|N!%U+bF7#mVX(j%^h<aJEOhJOe&YHab@fKU@TBp(ILyo4;@h?Kf3NY%*^l2AOZac&efFoWZ>=;?g&YIuCpuk9jDRbKsh1+q8!Cx>h`rQqP>P)Nh5U=Fs-{tI%#pqAFI^qCqF5!5B3XB}*#>VdRn$R>!F|9Sy!{P&E?T@}#Zh8Wqf%1Gpg?H_he-Hk6~}wj_Hxg3sI{l9(^FgO;769xuha5_0hQq2av{6g6oI57UGAw@$Ed3$k%x)f!CxhdY<xlNv%-ozoY7tIT@dYcmEcO&C3JsV{39XfVsF0YKFMs)lBroGG1&z`;S+=r<&I=bQTomPh(=<{HaWYe(62TRIYb%4Qq^w}6qA5$=PJ#9PBo^nQ(l`nBj5@vkmwsD200O1V=Uy5{;TIy20@_Kx*&%A0teKD6X_u)Q|aW+-Aw^gq=J-GhIV^Q-Rq$>w{e|wpO6pd-Nngxk2c_gK^OEza`apIw3MG!&57PIu{N!iFqNHAfH1jlD+ZKL)>8-FF>K<dpT|CD)sr=7eKMIn>}p2V+$LbK!NDUY{Wh<%9A0)LS9L5plm(R7`$*m7Udasr-94lX5U#y{Ag!QkPD$RNxbxtFJd%6%c2r(TDz8moeT)%{>~0C{t{GV%qcSZQb6v5305poFU{}a7-052~(fMYeCvQfJGDdOmk7B==e=)>Y8guOoz*T6bNx~P%(i$i43#HF24K)fZ$OqLqTg`6;)H#PSkuszk-#N0586BnzF12pF?u6DuqM-?1HzWrmd%6N1$=>43M|w;-J-GXIA_p1cD^P!F*%2uhHr+Hi6j2AfB^Ra**<(<Ca=#?koM|sxWQjEP*IDLYM+E0X>+6-x$?Y6wSRl?N0O<Ol+SzI8L;ewTMXvxZ>?XTn?E@&f?lsgF!xUiK(vQjFPcTt<dJgY7$COiP6Zl#tf)58vS-pbKZRAulxowf#tU7&o+7gr=Vq@9Zny3&U?iBdDHQl>b_junTXd?oV(Hopsnf?`a559+ekfKZ$pqUmtd?j`!g7vh6GhlIN)zp{34cGkEDP5;weNoy0YPX5pEy%UN46?)~n>(J5LlozF4%(4$u8yiyMq=qYToO=K<wianhsWA&EoDR*_EE2iEgSQPoL}k_2K2^{XYLAke3T;y@YkF{S-~cUuzj6n6B)psqzM7*kRv-{ym|i+*7$`UWXr_FL_y95J*$Us=ejK^3DHOOE-UF(jg+2o(1ICUdX9;PC;j@&?66Gc8fZv5S+jwn-Cd`mwLKl)R(|!FY`KU?#`kMUcqYL1eRS~{;^O>jsKrOa{g9s$@gz)S*s(N{i0yq{fB12DKxt7`_zBp_r_uj)BSEgzdqLvKSst;BGRTPXd`RrIcgWeCZr?5rHJxUvm0nN+%+kbcFdr{bz?EFf!5KdY{0gg+EPj~=nhj~x_6w>7f_oH0u3*0RsA<yQ1Q9Vp95iR^g?ewb>yH>p+9-8=R<SEWlW}81HyE|GB;UmJutYQe*YikrAF#{c6IkBO7=*{bSUi*m*-9<3h$rQ0sDceR*d&VF487~{B8;jn9T<b5aD0u{IWnCO!+H@U64MX=EyPN+<96_VW(Qw!jw$INKAsF%7oFRcXvK(Rah9ck3aV3y^<Sjnd99RKOPxA`o##rvc7wC~3SU1HI=XAU<)|niN|$<bl@|O2j_&*6SP{HJ^4d~I8~I~$pqn`8;mTN8T;n^Wx^vN_P5{2udl=sTDWQFBe;vlb3IQW#(grpkNh||SiDtPr$ygeV^h5`-TcH`^ZPWK3Ac3X5A$8P;w1jpqcS%c+V#wwpSKjit=qKPuurMHKRz~X!OmV4O(Gcw*Y3BZBiqLO%{uIs8=}T7BY2G9}ek}aYq%bT20F((d%hK|Lf|@bXV8|w%{x#P`70lxd!rfz$==;y1l#AZCDrjJ|SH(k0eb1o|N2%auRJDlQh)}B%bL8#&CP=NXk$P1W4L*2!MseeK3$xCLtd@DqP@P~dIW0$?Yi;mjI)(=MqYHX;G;RGSpp&QNL};$UIw<*I9$947WB*Ow4+lSI-KBAxT+TKv&SDAk0wK}~aGorNoSZT=z;{jzViMm?3l0zrv}}FrTvLB*^0VR|6W+yJ7RvbmBsYK(xy6xmcj24JMg@0otr1NBK#dHictHzFMs;7?n?tbs)32xh2F;2DxEur%l=F=<^ojmIB@Q?FSuQo0ex(v!1vDw+BJXp~tFvy19V<)2-r&_%tU*&4D(|GY-}xKW?B<<qlg$#IZaCxp^BsqrXwo)CW%lciP}Lk^8^{C?boQ~PKGN*U;(<Si@@UNZ`BGCHP3dbMA^j*|%hl5{<{v3FsnZh`hP1D^Ih5b=XtBAqK-Pz{3;J6|HBrR4uwL)DbwWvZ-s`tNRkJ@0X)G=6ooo)Uv@RlU-vW)=!7Mpd_MUxjZ0iLfdvg0Q{-7A{KOg7~U5(-FNtil8LE|&I##c&d)d5vfq<CC*COTUdf*;}mLo&H^Z!YBK9U93{{XtL#Tfs5BhSq`6oyb0PqczeI_KYTy?{qmIxs*oA`*URh+xwKaeoz}}YOMUOm?q6^XQC29UCBNQP^8OXB2NgIOP1<o#yWUFo^aFzK%|jnon?o_B=DW%hT`+sc-2TnZ*N&`7Z$X=|L~IFHCY;3oW9CF))Y=qou~-+5#6oDZw0|q$#okbb=?|U5Pg9*t{?`KGwI{4i|9Y8@C1}JohpNl+F)e<wrT`jW4w=Ar&NhxwZHoI&hb{a+-4X?waN@+>0hGl;JmqdeBqF3Y@Tp!bChC!uNG1%&Kr`L4<fc@{V}^ayDf-*8dDs@hbjbdMESME{>kJ3_mz$>5nT)MfE~2!+3=Y<fN41h-H51-seXDapM8EJf5G6GmE<=hT5N~EhYO{aM`xFXjIA^$MpELZR}leFp4S^bixZ;Ra>b8YO_GV*ZOtbX!Rte?UxR7ryyoT;R54~!686lNH-Tfi*VFJ`@am&$*S>YJ<j|kHF?DTX2kgegQTcyda6#Re`itx;RmY_6>Jyaem|!YI44^M-WC%(2?802wyV}CJ*E5u0$AqMbpczk9!KjuYfJecuF6Owd0=|b-q51q(ad!%CAO|Ywd_~fas8PK#OY~rpQyGb;svt!VsGmdK>qcK+r+1!lEVu<;@1ldyr<Vb&app=~@rWi4ACBh*BUi35Ya+2KW8@bx8!MWNRyVpbXo+NbIsM`lKC^gUkpT625>(Y00-E3h=~O89-LuB#asah5T6*gF7U{OkJN=N)k3}$WM55!J>2ZN$yfV+%8}+`JTorWqzS3T+2&+h4-H`*3ZTPMG%Q}-t=BOYRHgo9s^819C&XNS^-x7)EU@|lk<ULQ@_egIgTSvXIW~{TCU;t%sIQ>#m69ucenEB(Qf&BMh_xhUkaE#72pskd}iB4EizKKb^2&&P67$Ax;zZis7!0f~G$z9l0WY}O{^xj08-c}|Lw&{UtRlHB`)M|O}#L8ZEHd2GMI-6Dv5DEzXemQS15Th$p940rC>J!h3t!r<rhaJ^D_{hwTODpTF?^7Y)*fEw~ySv9XhDyh4)aq94K-U?bR%DPzHY2V<=4aZvfSaPgmIBe~+tJ-{I=ax<3}tGNP(LQ?#}OAOf5@dt-HDAleOGR|G?Ae!W^8>iyM+nk_|B@ZUZcZWEqqie>lrvzhInXWxvl1G&a-S*c`Wdr4gCi@{P`v-Tzh0;MN^-cH9PfctoZR?sRs?@xzbZQ;`r}LnJo~x%qJCU9dliXxYqqT_I<MW@Cj#yVMZa>OiG80Q5AJU;s9hD<Ixox&Oqn08P;$n`fTVJkFQjm9utNSqB4sn5Y?YY#7VaBPK;2JMDs3`8@73+SXH_*Cnvee=&A_gjxxzusodQ_7GxUS!ZG12Zw)bXc;iT+jJOq@d<j9m>JmR&ArEJ{Q0C@k6!IT*V`!h_qkRJvmR!BKQEhte=T9avJ2Xc73T;p;)4_Q(gn1KYH@cov9K-Q_Rb9UPa1xv4g5im?!R0w$y%HB2EE;2I1q8c~Wh4d`v$2q;kh^fQc`{+8vMg9P0`nWetJ0q~-?h9#sY3yVZlw4iu0e5(u^%-~HfsMCacQ&)sss_pb0|^Zp=PHpY7)d~QryBa?pl%!8$Y3FhC1zFENh;$(wi9t7s?Pmt`A~!4n_e2bFax|S%yS80!Qjb66{lIzR2`_VQT@{I-5*4VLnIzM=LkqSWV5qxH)lq<^=*ci+#iB;ET%&c!(M~tq<B=Ub4-@3^tA4VTXxJW#hQii5!>Zg8H$wu^*vnYgB%py0=i|z+jCW3qg37)IlsvM756)N<@{|PQ-|)0?rZK%JUlyZ#Kh{6@i3ubEgmxRbxe{5miDwF`{a#_*}x_p}GyUq_T(6CZhT|MpS1flfLN$Xmf8-7d?(E{)EY>N>1W=6x0Js|BGtwNm2DgUQ}1;pY;GL2(p@*VKD+bb{x%UTnEosS(IuR1F60lYf?pi#*B>bb^ioEpbb5{Vv{&daF5I-UVBp&r?kt5bUuh$38V-_0DL6i+cEDzQeCWgJylG(M>u|7QMf%XRU{H+4DU;cZbNNEHaUJLf}x@a>I!9+K|%owfrF|u`F;{Ixtw-|pzEf{qVCclBfIb_QxH0|2085zK*0Ovy7>Bf`&g&Y%)Axc!*v>I)m7wSf=PLcIK&l6=vum~CKa^B=QP}^IIr7&W<fe72`x%}NN2=}57(Ec02m*c5y_STdJ!9J#KfO2{3@Caf$-bTFJ4ITA*I<??VkW&usJ8-Zt*)#AnXjkU8YSdodQI3=7T170z;mclgAM4oVNN_zKqn6*pd%?M9G7x-lJ&^(kIBa`UTFDBL3Xug&U#v&3`>p9Q9h&n(d&}BT;_=jG`Mbv&deb?dyVk-s{l7oO0HcOq5pP`*Xk~8jBasv?_W<`9AJrA{P-BH!Z`@X#40n@FTvVDtTfsLdoO(u@gv%2c~MBa;g^QqL?ROy*}5L)xjy=_<li4Z-+<kG-%+-+CLLJnT%6}5Ut51=?a5Yolm|So*JbizZs$2=&HHBdAjD%_~=fOltv!}SFoUJ{|mjt=cz*(NC7$BcFpj~iIi$irg7z?4|EvBI7#QZQ|;)YVy6+gKJ_({-%WU$C3t-yspR+^N>TxzcLjr2f|%K6Q9DC!_o#=Hn(}!rq(uiO=)2xuSlUz01)g(64$OT6BGt|9O+#?l*2&)QU_q1?%1Y?1e3g6$NzEcH5^)laP7&h>q@XFl)7QABHfWwicSKO$MU>QeE<zS;K^Csue(>OWf=uh^>*zlMdVg%HZ2@mCi<Cqi)7gfR(;_7^k&Ofn#q*_c4N?V)|JzVLpE-|~Q@@k~V^$0w2|@6|COX-lQ<Qg5JUREYmW3|O1E{Rw-UA2Xy5tDTtvKBIh_rNiBD;`~6mL$Ff3#4#w7LL3{3BY+!vDuw%f3)@hcmqpny|D&z;-E46;FI*+^B#p8q+;0C}kk7&dapcO9iH^Z(n+vwZk=AHF?8gEZ(F&q2%K)q$NBtqvi|Are%_Gc?ruSRu2UFT}sNVJG9|L8%`G~!-TOk7PH;RqX43D1=f*eS6cmv|FrQ$%8rR?8|zUjb27#Op$|gbDgue7g`e|A${u--#{&VRc{he>4kY1hbqY`UAbLH+P9*N4KkBcyD_Dx|s6Tfn8tp8IO!b`Y`WQQ7vQfeYrR-U6AORA)3x8qe|5VLde4g`H802cC>^xBjtFILf3REq@awyx33w&L~@U>qzI?#lo_PFw7G)gwqI$rW`N|Z-87=Rpfq!_h!CD|uOpW%@_q$DwdjK+iXp(Kh;okW+_#@H{(-uggc0xk?_`1P?r0E$hZLiU|#C_i1bEtK@?FOl8`-5m+#4b5<ww37)Pj6aM@%<z!il*M#Idb}Lv?~Uc|1ktP^{@ks`1-Y1h+kkK5{40wdLAvrBZoC*i47#f{#xt)z#8Vb1611Iku5hAA`t=e3BL1_jm$U2Oe(KXe>fUZYI}>z?5~8+Bc_=l>lb9=?c07BSHQyzpy0@b>>&zV)IKJYQTxw6MRc>=iqocCGwD3%Rr7naqZa+Sj$?y(^APtaCr`XnYKa(D_v_INWG=R49LGmm1tfJ8mL>s2NE>_&`IEmK#v(ew6pmtXu^ZSG#dy@kDU|&CUMzaFTji_f90!NYgW{W@1@$NyT(FHWW5s>@~Sc0zh@YZ_^Fw;mlxQBJ<p>02xkxM~@ChnUGrqSb3f0zgze`;?P4Ev%De;N#SI0AcA`QGpimp-^d7w&#s_c%0nT_gifzO*mFPZRTqDo`LS9{bcC^y5ocpFHCjtR@j$1$qOw;^^hgE!&I>=W-$mUUHqKjk#x+i29&2gasvm1ZlNko?1C=(8!?`p;?^ffoHDp=JM`V;QX(VB4v(K8OQDNP^%ry19+H_BKU;ScT=GqvOeSQRSqnO;%u@<jG&*F>|zNobB$R38)<hEAdoiLP&#9}0Ya-FP;5IeoT4jNh(q@5ZX8zu{uQYpWYDEb90(Jyo=-m%9K%bzT<U8j3Pj;XV3z0*_arUn*}*Ff{)=g8CS$EBc~_fUOj-SB9Sy}lYo<e`l-P_xr*0SUW=h=***(=&8CWMJdqp)CPT^*S5p|Zwee?GfWhiT8J%D0<W3yTfvGM}-tzcXtG-dEE`@n2#B;twAsL)BEo7g}*oXo3-U&n@lPGd(_{QhOHB-XP!=|@SOZw(U*bvY|)o)hR|(KoY;$FY-Yu}obWu*Z_-gPT*k2UM$7U6S77w%aq>W~J>;EnVH&%J@>)@R}e%!eS?Kxd%=q0E=Z-#}Ty-xY-~Gk!?_HMU(^49m4*}Da&MXa~Dp{JFE-H*Peyf=2VEGoNXV{uD^K(+3M>)3kmCn?ug5vt@w1W&ze{_HpT79%!H5Z4oN|<vjY-8L7P6hI+T`co2Q+nAe#|b(k=FUAkBsCQJ8aFr{wsVBU_Wn|1ppl`Wm7)xz|Rs$L&)rdUCksm`qZwO_H-7ypCkYioLLRIx4!}fYA%F%kUjVLzuU1f93wfr<A|i=Ye<evo>0fcaP{x?uT!P6$`a6->yzPo=_?SAD&t^vSwV?yT{@y;CmbfdfR-=Iv48xDe}N3`WB%ni<Z~)9K`u~*PW}0xE51ypWJ&foD$vd5KmoZ@D%5M26vM)^T69BMKS2aJ#(B;BPJ79BF`fQNRGmz1KNu}F@&t%zqcsBIz&Ko%6WBzHW=9AaikuUV^1PsT`l$%kT69GyYU}IRJ8gLIk|btBLwk!nA*D-fk9moCMi1I!n8(0t3N05B+&0D@+~iNu74!V*dz$^Xw*z-MMeWdx(A<?Uy3pJ(&+OoY)C&6`4c7$q$@JU_kb5!N&X9~H9WhH<;znd;2<+T|0C4?I?*FZjtStfG;q{9+i>U_SbUi3TmuzjJ->0t%Whnxtce8^mpKOtibb_Ha#*u051N4LkxG`qT1V=#5lqLR4g4{{I5~yJ0IGX|p<-|@32+;3DlxFJ%75+C_{uM5qjy3LX7ZWSjF}5JrLnFfd?iawtHZ7hUmi^uq<+r$O-P+#0Y0Jnc)C|sS{7v{)S<zeub}x1`BJ8E^{*7-XJAxIU1}&zUJ|<>G=>dH+5+7>LnIQEL9<mmXWe`^|NP#Br7*%nhz(&WEdMTxF^IhYl%NuuO>u_w@fxQMe=tRV7!2)9P#4RHS9f);4#}enT#MD7N~i14s0`K)xX>O3TVkg&W#}B99r`f^r(V6cxFmc0vI_a-AzmBRQnI;2)ASB+Ds5o_met7n&2LQirgu!}h{Jts$v0NBi$1@d_6`3vC1xM&RSu>vX2&=KHkYxKwoBbAfu;70CP%&J#cyF`T`Hn>m0UB5x2A02%Vq_j`ehN#`&tLN<jO(~q}j8^wP_qJUFvvXA@c&m1CI_W21G}Pkj7Aj4uidOvhq&%%%e}<OxY)CcN|K^)1yKnA@A9I_k0U6ED@=GzUsBM02*=4ExI$pK_^CIFEveFG?p}_B9SSN4@0KAtQG*o)#uFt`o;q|!3utj6O^Go^^;@B%Wym=c~&zBPyIV_#o_%3$RM#<JW=c^XWFX41#0PnOMsP^51faS>IBN3xfEEUoDFBRCn;hAuK}KkxMW+F{*#B~9VNMv#3{b=P`*tf9n`P;1d=#NE(pNWr@wolhz&swO=j3mZeC;jenGkMA>}31j{IF?Y|IFBfNilT>sj_o>CYWKHMad`*Y9T`dqrJBuVFmx?0YDnsMYBmD!VAPHBswDw%}-L8NWeE!mh}g$ck7tgIaV%b~Mt&s36;*FKQ-)&GBUa;kB}s7#-{b*#2Y%6$_FWCmToi--wgf@!m2S@vYqa-Pu=Av-ZHT7Km<8yvGz=+Xvg+S$-HR-5D3bks~B5%_YK*@x2%&Hjf%v^@&$NDesUFA^W*3okk$c(DMNUX&I-IY47jw6QW7PezBAy5cs<|#7~sZw2*ER!FA(Qp19>6v|amuUi8Rug70MEMxd<){P8x#)Pf{AH9735NY<jsL-g?qy|;%G6d|nB@u^T>5cLBY2b_PK<w<fRT{VB>6Qrs|*z`#`t+Vs!(Y?f{1f-NBryfbu@C%+<m)7GtB!FZFxASkP%0m-p!)mvTFI>9)F>ja{9mi1|V4QSF@yQ|+fW>G1-|kIp*Z?d$+5L%0@tv>>LfQ&<5Bi4tOxptS23Z1ZuF#ORaOoVdMeSC()8jYlEI6ggzgp&irZ^{-gC-_Rn1%lI9^XFR&BVn7T^>q_rh83`y#gWXa!3m$$a)}gPB~l|e-)ZPt^iNcK_M1)P?h0gJcoDBNY^Lf_UqlE<6reii};5I1bt)@k&HMRR?BZ$U2N@;l^{e>g5h&ZGx9;3zwi+-Ql=(sHA6UdMn~k-X;CBC`h1KT^-pLtV)pzYYt$@hG77UB-`L2NAE0s;^MoqX=2VNhTaowVn-?98lES<=4`j0t78Cb^EQTC1$~*Q+{_zBq1$L^~_W?$w<gB57H1?eQdji3%7B{KAqV&wxAV9R_tA%JB(j(2o?gS~uJdos1ie<K9JJq~=GGtD0UAea5DG=(%bPBB57SGbh;eit*G61lnRb8kO?4cGnfFf_e(3Z?&=tY*#9<Lbasiks`i5hwz3(er#28bqMWh@`FjKg|t-WGj-^47gDyZ$`iFP=xD)=Ppg{5Jpg2kilfrjTPBnN0%<uPMig;#_fo{j}cux6g-ll4i!Zu_BZCZ|=-b^T9^aa$t*Uo)0`M<gx_;i?e_H=3@Dy?YV+(iKR!<V|ROcQA~@Qu3)+*KJwwAz2T4U9c_zT7lQHxSERr<4;>3Up>nqa|N1+uBgeOnTLAyzFmQ}T_x@P+>HnKv!8rso`GZY^=AY2Cbj?e)RyMwUJl_~tCtL*7cUa4iX7kn|4f5XFCIqm9^5U(axf^9Fus8ZGD=al0A3d~H)Q_KEopdFzgeR7B(Yf83M2Jh>SH>xMLqY!mViT0i$m7O5YkW$1_<DbQF!_MbF9oypL~NJoem$Y1Dnc84LS|pQQ-#%NDtK_r+x&q5cTn`3PHA>x1o!TU1tAe`Oz{>oILtSj0F$9gG&16uDWonHt*1B8*MjXgbfoh9V0#tkUCr($Hi8EIa>l@Zd$N;AdFYeYM@%>DYY&itqE7y*sC2#DXb{xAD4FRk4kTFEFMo>hfy#3l@QrwcoY9sKpI)ks&(=6fJr442C7_`GxzWNMCXPRQUv%IL3RW*EFz(9JObMjAjNOjKCd6|(^TSnKi9$P1(tOT5fwT_D(OU#4CQ0pK89F-~j?eV?dRs-VruQ=-D4qlt>GKpbn$WG{go_6$jK5cO_nwoTnQX?^ixbQtJ}4$CLD1iY2Bt4n5zXgWd-+h^IVkVYyCIN}Pi^I{V$V-@A)1aeM6+$4M!Ik67VyDzo0*2hByq&L=&MqJvWi6Ce2@>(>`Y3DZOB{@bwNa0mWIG2Jnn-|AE*a{?qTS@53w*@JPmk`^OWKv6+~3oMV8{wc9*n5bDb$1^5|H1ycRaV$`2&=LdbbmVQgI?2ML;!IcS_<def)u9#Spz$#tW4?!p>(ePrxeopV7!Vo5u6bAZyyG2!4WzSnd`{MV=Qq-WagMU3h5oUH<3ERUe81R_ZX&JNnr+{}UUQ*U&W3uv*Drn?rW87=DB{jy?5Xcqp60t027g)TZ}3$V}HnmM4%bR-G6Z=Pz|wU+lc&vU)j4oUJ@fwD}Z-Xbt@sj6{Q+D7U8v@P2S?f!+~iLfq%<?1UJ(m-Sxp1nOI_#||m6=u1lRXI)jYI~e6idNkyJndyZ^BUgbi!{C;Qo9({fXwX{UNpJITFF(K&9edJyl%)J7^TxhM*qG@y<lM6gsqh<8jc>ycoOAW0h*-|s1HGKE_%W?A7_X|TFF0q<HrfDESX&>DazdJWNvn<kJaL{8C3W^j~yVSdnt#byMYe9Q8x%f<QAqBTda?|OpT`!T^w{3=i7HZku4{Kevia$gp%E-l2%mAO`uJ;l#6F%nOcB^OxV{`$srYe#l&O>f|)~o%Oq>|EJY^;c?`o$^}hB{STeVLyQJ262z@gS96C<BgS&^t?f*0D3Wa}E?nmftA0YPQtUIA2F7QxnO)+kSHuC|ecDB4aY0A~-Y$%oMvQT3E+iVZJnPgeE4p{i?GeAeaT^%{pha(B3#WRoz42f5baU_UWWO6J6oj||1q9+q%Aen=S85zKtmOwQ>e#en<n@iD7B`P_0TskhbuKU@3c*K3$P~GgSUy5GOh_T(5@lv;M1b}p^0t8IR@gI0gdik4m+l#!bE^CgAN=+H5xkzGmjfTm7U4XNUHpOqA$5gf>Q-YR~Sjqq~(w?|Qha4kMV%*d5jcZ+1M>erP&D(H(tks_$V=JpqgFjbG&A2oWv?2yQyG7S2_^Ho1aS>q}nYt4DbWiwc1k!PW(}f;GP24N}&4@6*as8V$`R-NK(SL$xWkUr@KrHn?=`+a^hx2tb^kyS^TzvY{_!7FLa{$@V!4Mt0YSXjOh;D~B=*9)?C_B0ml+NX@+0}D5a`}LDf|hX0C}cAv?S9yYEm%PxT8QAs?Jn||1H@*i0WRww9cR{t^gzxKiQLJa^qf{qJ4RgMa;w%V$jVl(N2UQKF|mSj!>%pPrZ12%K01-e<}Is^knMf+EVmdLjBpp>SYZ)KrkS=k<kGe~6q2yvuoL|>>BwK*QJcGaPxOt`Z6UUUecGV{`4-0#la-Pc8rJF5ZtOSY@w$}$rihf!gxRva4xre#m=<@u_^jqT-HHZNtZFl-tq_{Ae1-|9isLIl7IOVuHjdm;AqFIP>k8X+**?MnZbhpa$5%*{eGvPxV`akY83hTDr;){>s4!9TjZ6?q1w*iQMZK#!nX%S$Hv5<)JOF`;qt<U2uR#h6%%w5+HNTOFPJ>=37^-UO9Ypu-P620B<EsQTlyVEWZl8S#`0Gt=A~0!r3KlRMx^KgO=(IG_FuBP!;C>Tv)3ikXe>A)4-Bzsk!@(C>k4Y(jX`GCq3R*tLUt4jxaK#nQTM`!7#ib=~+8qpk#LA*(Rb^4Uz*PHJSRcg^gw`8ng!fS^SCZIlynFR~7@=KG1TBSO9l@6oTh|NbdLP#)qq4Q}NP0+^v`Op@YG)T}ClbqXT8PZ}iN2>eq7OP8XqQsGVXUA`AoZkj=^Bl4MZPUanq)h=JVlmaD4`L9ao3@D5;Ui65o2sl=cS~=VMwPgq{O}M%r@(-GstZffek+eVT2hosVFU-h{&Xv(N<$ujDMm)b!=fUL!nE6HJRe12Q!3THRk#q$K*ieen2<K^!e~mHX7CCpvZK$)8p~i-NaVm)5>%#6ju{}R3CyV-7$V^RW(x7=opt9QibAmC3C|E5uFiV_xZ>E@<)<L5N)L`@hDnrRoa251726#DRITJRdtYZ!yvsCNIOC?S7U2)1eZcsRZC<!o{U*!oFknjlRbWC7Nv^jFm6jhXVtx<4KKGFIf7(q+-*e|$IlgkA0^y%NOzu|JcuXVjw3X6dxb;`-g>fqN-C7~M-*znCwm}F?AH(!Id&fDjVIsJ$d?BQf`GTr<6bdbRhl^SD;1?GnF7H5pl(kPFXC*nur74mS|TEvy0ruy9|=8-Hx=jBpeR^g4U;g|PGrIu(SrNrKEK|1UT-bfWB$GC2c}jKs%rYScc3~FI&obw@gBG4=>zF`WXC2>*DI@lC_?=bsMf%nr<E+ejePp8opFV)PHY!o555&LXdw4%D7Q~k*_)4W_TU~j+_hROfpTwd=c<uYY5>hYz=T{5agJG@Vx9rH_o{x!i^q)Y2ommPmkk*^GN_&cIEH-E_Z4=fYKx4gfDj2?Dgnj7Ug)T^62jj#Km)=9apW?J%=9}9%S|aVuAtatF<Vz4Ru@D*`eP9dkTM=)95v_aZC2pr<vN1;FYjCcfE~ouY*DEU0&h~@=c;y;rh!JWM31g5*olUHx1I}I3>{qxTi^cFUXwNlZ?Yz7cIC@yIFLx|<}!O?Nr=TTekKF{UU2RVG6wezgg<IwK6b4EGP)KO?6~a(I@gpA$jmCaLKv4uaUponXT0PKwDcUe+KgoD!@z6B??-9HeD19cj0^MPG`7o15O>ci|Hdi;P`u>P;MrBB5b_>xYD#}#W&%qczq{Pjlq8fZZ&{oYNDzR8I;zYL^qT;0{<puv3<Z-BtQrh+rB%3q3{U_s<U157Kj-mFV<`q-w;e~6yYn?h4+hw0;6fQnx|zY{_hs^rNd$TX$1dI*q~YG`LI)2R+~Q2K%-AM<#ZMHIQXtIE*L3?ZI*y)C5f+OY2xG813&F#xs&63zwk}13-fi^*W*JQE(N3{B#*tp5hlCeT)cu6Jjd{b8Whn~t)=%{Rz+8}K8B8L=ZX#>7(+FD+RzYulna_$)c;rEtyphF@v@(b)$EF6?j43J>&7syUGrO|@Zn;A<#5McE)ld96&SVHC2pg@C-xK9MF<${d+{bTm<nojvFgnj`a;o$DrQwK-#@lq3M?YF0t`|Wrux6!kYR?7E{mOZei-jQ(Ul|9OABiB-d~&Rr9X4|+L^6&4ArUCiX$UUKxF^Ft8Z0caL#SiXz$Dw+R77v_AZBzhqhls`E`Yf1(AitYr4gV@Wn$v{V8b$K4it*0Z47XUlFCUzQ8XbiAYGJmrBCe&#J99}n)9qBF)3U9up}sIZY(<CoHB}6Wfv66WOi_p9*JX{Z~prtNY-0W^gC6V7v<YSDhsG9NQ!FCT~e$JgZHognf(zJacN7}>>7A3$I`WTI1qnq7h{jfMzRVBdmwO<OyoP|*ONuv7SSdT=DeOuMg3{N@3k`9P5#))V2PM!Z3sBN9GK`6x1Uz#b$35wXGI;>{Arg`L}ak(6V2>9sy89;J=7=KM*;)8KV%)7^_hnr-YWNgh>$|e&edh3F{}!P3t12A*x2iUtQArPPeZN95r8ONOrmUmBrtLTL@lTx=v~z8!lDqPz{m+6OvC@n5>ZkDL7H_|<UhlIeIty)8HD=Pa<v9qOb?E1jXgyG+@=C#hautQ6d~}R>H`N^7(%B1)Rl;bh0l5aDXI8j4M=ksEGOJH1tS1Lf_i*$EOaP3wo{RmD~0Y?HOL8-PHD*)%~S(YAF9pYBQw>!5z?3(KJH6XRW$RC>;qubQg=j3oo%c^wB2e66srN6U;$n_bBRNS3barTDCW$-(H(+^oS|KWahBxhILuEI_R_!-LU2kCrk7?yj9w%Ns=LT}yqj`afw$FanqR6C=L>?B@~r>I?5!VOoty&4!EDit7w_~%ocYpdzB;GT6Z3;Mcl(>VnWIr}-I|Jl8&peX{4c%$d;q_q8UidTPHL{WZPJ24-Q#^3P%$2J3>aB6lxMS`?Xoe8#BK?z^?{{xx51V4W9qAkrV(&M4@UCMvC^`@o5bkDOVhp;_mO$pB1?*;*$YyU<1lS3PV4)@dzHLY8&ZpI62sd0cdBt&=CDY$tPyRp$jKRUP1DKp`5Ri4Oz$a-82Bkw03c0SN9;IID1O+=z42)hUnvnPOi9~St3~YPAofOvy#A7SFk{(q_Tp%59w$Q8<b;l+6~i1)r$^*mbA<CBKrC}$j~C*T3r;%YUnK5Uoyln+E4ge^Dem#G4KN9#eUgqntxzC1dVH!X`E(JNG>cJc(Q8MGK-P}-v-aXd{LUN&A{~C7$!SH2P?V-(Q<7niNP{`)(Bs+^s6Ak?)YzFTxOmd7RGTyqua;UeY0BF{mo`6Z=As@^>pH?YxF+4UP$V43fX#KdrH7X*5}P?Tf)KKA((vHa45zEqOn4=U^M+KbA;8`DioeF~z(76*!VS25gfR=a&I-Z1Tu|EiK@6w}Oa)kpcG_O=(})P8RO#C)CC4=YD>5y+U`(ZK?c=L$1zMIGK35_IWzr6M!6iJSlfx)yg{9~J+PiL{$Fw5a@YVYCw*&_Hb)5|sBNbFnR~s-eOFJ{OAAF!o>@{MpqzTfJKyD2iFG#{}i}c{$471H>_AQc?t2AuD2ge+FjZCUSh3IjWcB3!z)NYvD5e}~6+<7-1X-pG<`wORFYm{RE(W&aQk>C4l0`8J~#I353ew}HL12GS3GFSym=w+*T-7{e_lY*<IEb01A;t)B?j=j@RY1$bGZItpm<<XU|i0=13^M(iBzH#S+wKNQbz44l#9>2QKbfH^04oOqtv3TbF&uKU?Luv&^FJW+6egcFLMojKrJdPZ)u}S8&=K^=8aq>|67aE(-!(=?fir&#9{;O<ejCP)|lJvrftZuX79U%fv+9mwVf^1q8a{tp!FCFc8j7pinp;&fxAX{M&`C=2e4q-8Kp!c*a_lmXFItSW<Yh_P20bP*7PNpn#t5oWB5yK7Z+S{>1J++d|E}y>Pm_W$a-eajKr_XOfLPrP{k~E24`ye4T6!TsCTHCNuD?sKH<mHuU?PvwPY+f~+rz>NXRIp@<=_`}_S8#sWn`i*&#X16HX0bXkHkaEp7b!BA9AOBaFl~Yrt@{W9J-t&e_?i0zbf-T{KC^^A1L%a?-whf)NUn}(lf>Si{bfjm@hpoA=l{g=2|N;<!kW;CE**<$3GusVB~~kJyNFJ?=#scrclBQqsN{Wg+7ytb@hF(X0S3x-LqbqO_D+@nF)la#XC--eAqV4wgQ|TiQ9sx4OG~z4M32&C&!4kms!Af__%;qw%}_iKxlkEPCOR&NJoYl`=up;gSU5+v`zC<*m?xZ-xEWFxvw<a93Dy9rjzipxBmw63jAL=Qy_E=YdweKAxv$cRv`PBjQGXQNl#X-Z{wvZ!O7cz@8`hM8Ed|HFyI_(QA}8mQP}5BP*EH+zcdUe9NU%$x8C~rSPfuy`MBZLD^{9p7jADC5q}-2%ByB=d*)`i^Y3PUlUoUr5V574FM@SK>p=4cv-HTpy?WL@p21XWy4U!;@^?+pN4}BALuX?A@ix8~EFen&+Mz^ws#N$=sEduc@A^u50I)T6n*pz^!H2?QIirm$y-+^fBfp=k2eH8dp<WdZEcDCZ)za|Rr#_9vdu}d`TuG2&e4nep1N7s)KgB-9p4Zx8<JnCu;GjhyNt6aAE>mn<k<z2ORf^KLTC%k+_Tb7`QqAVsNKIUp<wr#hG@eWxu&mhX)@hURlX&`-sFee}UI&h0?BREZdyp=YgOzOK5P-<3k{pZSP8gs`)1sh9gJ{1_<+!tuYO^X^FY<0Y$a=^jAP^B({E{EccLGesq5JS|Sm9wGHnILQ7AjS~xR*+#s$lx=$4~&$cH9LiuKmKP0=jnEinjsV&Ksr;3i|epsIT{?TY<Lunkd2Bkmcv7ne+r^C*3(JU?40^sZ3gI9P*#=BmVqn32AINzrT8Fcb1N*Q{sRshCXq+`Q-nRMtT-HnK`Y``tsh%>nW`44)T;niZo#EzR-(-4<nPi&3P&DY`4EDi?T>B{zba^`K_W9GJN(^}J3so|8AUcWYVgGD+X5_PAm-zegCs^Jqe!aDq)Q9NQz<5=Cuq<drqc~?Swl~M%t}lLZtWbGmoE_5_JNd+hE3S%!27jNHgSD&)WS(NF}K69AhL--L*`uM;?Elrbl0geWM;b*JK$<DsY-beMYhX&M#kAvkqfJeq&RD$;5Nlma?h}DEy+c_tCT#_9vX&|>S=Dtm{4Q0p^Mf0vb1%()mWpG=~+Lb2o=Y_AnW3jI=gaBM{K18DHlbNUNP<B&Dfpuh5k_wM@4#Ub^?YM0fEU!=d5agYbnuxT0l6Tc0_GLbqGUoS?D_|4E@2v6}Q~wG`rIsWsG0r-NTX{`tbFOy~@XR8t3FmI5CZ6ki(iBtys`wP;G+=Cm~Z7ck38|+vC_#=7*G>1Dlp`oosf{+yS>Ba@FTLNh`WmZsY6-{KiDD`mtzSlawoK;1=1JWlz`)<7L8+Xfb328aP&*wUEqacP`h^l-B-42n!<%Xi~?ZL;GFAGj)UmIvX!$%oIx=Sh+K8eb9&+4vj>Jkg%)Q$XNcBLuM$#<e~)i7^n5^#A=p%nN+3j%}h$2O{|R5&|-FJ@JkQafssA8Q<o!Y(sVS`)-)oB^Tj9q3VwbK50@%3p_=o3^-e<YIkTGg1;?5*5NDwsQ-@i8p5@qMhBtaBdmi!7xB^=o7EPuFZR!YIO0cpMW(-WXmfye_Vk&dZo+4?zmJo9_quNS%8l6%W3>E{PKlsX%)0x>Y{Qa`9M~OH2=u~7J0{`PjOMI;>>G*bvfXU@d3|!RJXi(WQ-Ji77D|0<rdu+;PcV8VHzj??+!@3x(dL@QjAKCn1|2kZ>VD&XDmpnI|BjrTLYCRZN<44gn@7uW&zYZ)p+eFxFp{(pR4^?wbcO=FF$WGqtKcbQeFZd?pXBIM>posOZKAIhPvSvfM0as3t#^Ru-Wa2?tnLXp?W|8qSKN-gTL|#gXyJv)H-F22c<QmdK4qy(R`Os|xab9+l5N#RHc}9*A7&N98$ge=AJQrKC8k1MWaKMsS+qsI^`rkPIj0^w^d)&Vxa>#gMMyueU)zh0b;sU+&ty{vL<<^GrQ|fuH+(hr`^lZ#*mFcPg#RtLG|6tuRtSTr+L4hiw7lnlgQ2-S#CAN9}6D`s2FVHNjWl<V~S7r-v9sa~-?Tb!4-)7oof5vG>oOtRUvotqOMBs?6B|$o_yxt51ED~6cVsrkcX5v;0!7LTnxD5n0kQ~Bw^b`&w#nUz<sEcdj)hZTgc&7D^h^N|JF~o?KPj!RCsTWnMx+@bY|Iw7jt}9$eiDzXLWuR+X(5&w~Z%0=^5S;vi)z-G>g+R~gq5jc9*ZRh9sPWobhq`g<P$A4U8d?4MUW2Z@f8koG&`_wH0xiudAA7fiqPG#X@%Pht`&%Qs+gdy2S!#cK$)P&B?9c+5EMYsIcV0ddQJ^ciM6R*6t8!cuD;7P|<32r<{(+y2PlW#L*lT*7!y4L<g7{-WI4GvvqYp21uVuRLjjAcqn})YrgW*HfuBy|iN5W(@R*Z~~u|93qCO(nHgsIn%{H@c8Gp4xd6a=Jn7^eUCJ)8MB?BV1FX&D(SW%=hjIud|67sC}pGD>$3LL6~;YsF8rxI*!0DL?VBkTIP{bKX&F_|GmTZztEKR-v3~5_cDqNM(&(WTVi}G;_`pGFjYXre!kLQbaVG^q5GH7JbapbMU)Uo)oj%%!r5_$M^ujS7|2UpvhpmN96*CRHJK@AO!wIFzCIg+_5pFJT;vFX7&zMhJxD3gvY!E39>uo*%9u;*jH3_!)>N_<X{ov+rTR4`_1~Q`hO_?nK=!vLPQN}zqhq)=~I~!ZPR4*=Zd?4GgGDg*_ZkV@jw83pCe>6Yp#QdWiA$AX3FZd0q-ivbu+5^V74irA<qgZ5nf&f@HxY(ZlsMY^oLY6NJPozg)ojthK5y@zV<f2@^?oa(-w$c>1v!L=GDpcaeqMi`N&TWpl0?t({cHLHQ)JmkN>Lbtz7>N3JzJR6&5}2`3gE=7ngwKAyZk`VNU5w^R>=lh2hyXPtw$BoVx(U2O%EP%`yMX;9eO9MzDzyVY9TX(}&+YP1Og}+Si_5HiMD4>}=BDWH&{Dm&SH6MesmwD_B#R0b_C3JP9zMTjZ=nM60uZ@C0pX+3wrmCIE`C^ukCOX(0*Z#DYRsE@3qUi^$4fjOYj)VR>o@2qkhmCi%TbMc>KJ(7qZhd6$R0lk8zK*zzMa@km=?IcQO9&Qz*PV77^aFfzg9_PoL2EQT&(7O5H4%hS5fz7i%@l(GOV_bUIo$LnZ1Fwngnz}0OtJ93GjujcIn0!*d)f^w;my<ACy=&?F9W`ym>7l{T2uoB?J>w&9ymza{lk^Ne?_v}d<k}Gulc?XD%?~Hc!X1Us@yH>0nvCIQSVmAmw#3Sx+jV#~o=A{}9EOweBuP+fK_I8yp+BhwomQ_$py$045+EE`j(0~Deku|tGHEM;<LT>xW_gZwnYT-wauS;3QYOKjRVBiFkl69QJ$HvH&Z>s?+Y;LHz>DmKPT$N8kom2oqm&DCI7*9E0N1M=gB2Z^o)<Fw+P-E;$5syM10koC6er&mTp;XdbDT$HxUQ4Z+hS$O3i0^qfk<a5pn|Ko;`cu$n)u1;C4G~oX>Bj?0mskH}-`bt(HVozJ;z!qC&AU;!mDQTB3i%|A#rg#s{M5j}snWO%5$EV~&d1IuUE~mq3dZrIGRdrEI<NNbGr=elj%jDi_whOQ-Y{*J;m5*4lNea&n0sS_X?GBGIua5%;@!ApBTw{NDp=%<MhfWXV&Zg;$L|uIR*$?!+ot7v4;q{$((}C7t%WKu<I=OgZoDMXgu`wkt{IzFe>=D-40wmepYRU-X|ZgiYEm}fxj-R3m1kh%osC5`+*$uABktu9`(`CsU?vRmKI+AgW5Yy1LUgfm<SipA)UfbCVs;_%+wZeUp<xcsiL}s|A+#K=SW7$rcHs|GvqK@#tes?IDaSN<(CYVZ1eR1x&J13=*06Kboyu39RubbuHn1Qgo&muE7dP>HpY&<28Ll;k>>}%J0W$i;0#5Iku&`+6SmV6H7#HLwB9Yivznuc2kC{^4SrO#~0vE=pTgGJga)P-MA~fZXiBNfi+food7;Pa;0#{g&Q-c8@%C40uKVvkz0q`7!M>+Q}z3TS9{#LTFsJ$?9uh$jl*|bTP+~BJ)FyvQ;{42*w4m7qhcx^)Br}3(?#_Dv0!)ylAe;0c+kERNHw8N?w`d07<ee=(bkD-f)9(W3&(m8Apfo4B=(-C<j>}x6tHG)1cH7C+EXwVD}n?%f8FX|(>>j(Vz_7kGx8ejC8nayV+*$EEfOI+o{^u}GO(%#mXnY#dxcn4{zT{q{NY|pAP{&2UmDVQSe%918_<8^lu8_4x1GpzhUcOx7Xt|q}dlPAGB%kA(BACEt7{u%v|b^J2ObzcC-BJNG+01v^BEC(_VEKY?t_H9Vwr@!|G$>24@ol5S^e#&U`Li;bN$y9+^XHy6vj<sN|O``@z1a)UQmP?a|>wtjCP^X2?S!$slY>>dK)s^g2t7XR#U?5n?`<4^sXE8fg@Q?$%SyF4^m7$-}F^V+Q<=f%N{HDT4M*tuEU1<nCAZkzGgZK&TtwYkB(_JVEvc_#kz_CQ*QE8@L7!^=cWFS7o_rubj>X#I)4onaQZFqgjKO08(JbrL&&n##0x@-dIv3uAnz1j!7#5<<F>M;j(qtYzIkRzas@E&@Fq<(9NyVW?pjf4ayj6=`aq`_Urr1@>W@Tx6&@rKt7-bNC_s^(|hdRCTXnhn^(CHtDfjykFA1pW^PfZJG{x6Wv|Cesx;o*dEzWYvUr1`tk9-?I%4sThp#wH26Tv*@;)v;89CXy+8N+k}9OKN-7QGARiBXcQ5y%>`ob!3(ap=|6<!iCK_@H&xj|6r}%5IV}Ps7ups_veS|UP-x@e=*XeBZ7hN<2;B=91=$UF&`gk<RmBI`4dd;S#@xJLJ;SsXTH9Mrmh>6J-0o!E@^I+C+Pq_=mjuY!T?k280z$>lO<vo?d%*4hOx9!t==#ek6*~LJ#uUuS&Ht0IsJ{CbLGV%>eBpl}J>+8Oc~J3%uHu@gpH%6FxgFjnfD-Ynq%CcQh4LdTaH@~AJKUQ9TKk`3pSS|+nzR;Hl3J9fyj>W%dDB)ilnkPQoUr{^Nx0mAi#;gxVdSw1GEb!s4&V(xM8>|T3qBqaF2SR*XOM+Z_40!S?UJJ^-HWb7s*@tbwpK6yl&2e<FeIUs4~x*G<K_IRm}cVFL5&?1f}IA~7?Eg<5IN7n-z65UFHQ#PVqy0v7V}{x3%kp+nzaPK5=2=<tlNW*6Fn?3$4u6c8NcNs?N+3sDvRQC$T~{mAvXUHQ1K@|kVPGOyXSPst%=l^6KgElpU2yp9^*q|WY)`R5iS7i#1IcF4|03$z$K&8Qj<;mV3e&(I}DXR)G%sgKnr49_ORJealYXxTmmQI2BU;dZ&B%>E{#^Szf=WQGg!4zLhD8lCXC);8n)QLhaP6x5~2_z(3}NJhzT=E%7YfsB`U-v#?OI`EYyh0`c9%pKsUfr94pCRL8=$cpIoX^iuh!9qb)=r1ZKDRfh28P`*Fp<KI^VQ{`R^UvnygsDvy?<wui5T<3X@&6?jyRC}#;f7t^TnxMSUp!Q;p>Y&OT5HbgQyQI@a()0zjU)RiHxk{Ep-Hxrq^Xl?8=e7=d}kidK4uEI2-Wf{M6{tBw?J(k7my`qORWs}vz_BBt+QZ#^EJF&Wu8{!*aYoh;5Dh>a!(fH)lt@%>9@ce^lWlK4hP_&~DY!XPW*t!*+ifhfK)t6L=P$1kNGO4^Ap==X>SkddRNxdM}Vegvf7ye~Q92~+zu%6Zn(PpIj9888>8+Fe$h2_jx>kyul?wOn!A64g%Y6-hm=7J;e-@@0+I}V4uE(L%htM`XU#AHTny}L@YRSh5#$PIA{RLDgSCcdW+Cc-DsKr&{LOyvgx6~b-+Hs&c*;jD1;1Rw(u=#mklMT%&qgA$sZ5t^L1;Gxoja~e!Yvm`#D9~ibE$tHt4GG*kI48Q_fEY#HBP7j6AG@6{UOi-X|i9_kue0Y#!q*d#v3sPaPxlNBRo5cv;Ej()1O+k>AkB$3BW*0GFHy{9<&@Cy7$<)P96I*DOYu9)IetTwR_Z=^-4iKe9Y0sm!S<&EbYMtz?j8~Sf+AwRnjAEDZXJp%(BtWcsyo5pWt`m)=+<bS+x14PA`qanCUZ>ZRVPZ~W>s?IRCEn^4+m29fBNHgkI#(sI%yqGB|B*JR@0d`RB{%*M$dW<jt!+M7-i+s-Es8J<+4v9>RKGr?66jTc8PWgL=xaiqpxk02T)-4<$cTVHz!)5%un{@8nfD8NQ$)VRq4*RA<;gFj8OYLlgd74?6ap3{SUhq^xHr!OxC$+;pJ=`_e;w6?$((YVZI?ke_-Qv7sEK0aF0Ga9^d5Q1*6Tb>xjGG~n1--G=p6S6;FWZDY(d0B?%h{~O9@M>I|6}=cK*jnReLx=MW!0DAhkp9f7Gn3ms{zCoWoqm@m3?8&ZE6n3f<y=7N#aM+oDuO0U<1t1qvV~gc$oFTHNWnUUC0j#|FM&*983KNX#g%nU!l><+KaW15$!*aai*eqf9BftLZJ`f<Vd51pOJfg&r&wB}8&s{OCJriV>R!vbh{EkD#va*p8;kQ_mS=p08sRfjz=0A*63Ba127`DK}ZPW|?`Wryv)j-cp5vGJ14Y)}&eL!^A9UUQ|Dwr7(+JQ3P@L(&sDU>$N->Q7`IMdqz6GlR?W)4GdMcP=2rz>8G^R9=KGVdt^6SEf9i3;N@ZOJ?mVhdHHRz<1mJ;2hL+7aWRefu^pb<EZD)-ux0A?pYnA4^M+$RXyAe%Bz?tH(zS5$6q#Z9XO%Q)88P|MFcoqZy8<<NHv15CJJ@Ch7IN8L$vJDCgSupy0xG1?q6AWmcK&N?$e00oMmRK1zjaNlfTM-1Jb;48{9F~T*g%5EyTLN!#~)!q?>P1&@L;MS^`jo?fVQ&|y=&xNSu}~JmjPXNAkbye&9Ca%@xlC4LfA#?6XY6vgk(V<3fvlwGAG`f4LYq&mR|l98QsjRT@dUhIJEL+A%f~#$5T%Y`-bXKnJuKnYyTt=Y=tUlyiKE+b2mJI4z@F6ZLwYb4z-IK?<X<7t`ceF2HX&b2F&PjdTll!_;(0!TDl}hA(KT3pj>Yh!}mCD{?BL7;=f8-6m&w>lz>PROnu4Zqth^|wnG|BjAp`^vJP6;2=Qe%nRj*{@l+*&w1**prR!`5^gzLV+wPseL$o0y9q<h_Pyr7qp=BfuNS2qXV@K{2S`MKHRp=1mbRlBlN-Eo)dK&k2mx7=hSOIQ?0jGU=3s8^f1i$AUI<R1MRwXS~L>W3|aK&5oJgG_(#Y)5VJd#wGYDE>5UIbJ9rvSDrtrI4U{V*+<v3|-Y`wH0<jaxGlu3{J{II)MxjOPOT)t46kuc9u$?*Qk=*%X>UJ?qS;p<t-HnRg`40VfyyvfM)kN0FpD%&|r4;VS{8$xae0+i494e$wCri;Wdm?FhXId+2brCcs{Zk{B=Ce1O)sx8&Sed;Bt{f81Endlk%vVvMU1D*D}KJ_TvVjs3;E+w8h&euq6tHie4XnT~Y3%tf~$BmrJ)OYPy`>oXJ$9girhW%!^u8Sw0&!}Q&s0(7t%l#kkyKCH$E?v6x=_&Q&ix^%<p-lMTBO_#TAW;2N`ZMR9n%xn$uTJ&T3S1hlnbkR+$0CQm{7P@Ft@_pnfssL0GX=I6n`n;|fi<hiT#DLPWA=|@cJKN+{lKbhF4>?4uxU^E24$y-L>b|rEN$m!7uH(d%vV>CY-qBd^q4fjBbD_|!^}Uy>Ch})MhxUS(d+2)>A<aLUU$?8{0nK0r{&lmMH|PZtQ(kz+9r(rtk%-&w3k&$B?*RtvoQBk3N&tsJz<^nII0i!>NNu~0d7^Ra419pe(>xbIel~Ypn(-J%c|@2F`mwI}oo{FVC{(#?Zk#Q2J9W^rKyIKXLZ}LSMObvVl-(%d>?~1Q<zHmT)Pa`^VII=~lW`hWm=DSsY!vd2g>#MK`@?IoL8|M530%R;w<=(!k<$3BgcI;pOnz8k^Z0{N-u0X=GcI7WM!PU!i&YeO2{O#K*L!rqIqKbq@<yEguX2+lz_8K7tn5-lmI;1Z5`W&cSzeR{!GB*QOtev_fq}d<asqyUm$w&FU+yntL(;*}v56Q{S;f0D$P;D2K1*wJt>tE$p}Z5Mrm*0t`@G*_D*!@gZTDm8+vxxU7Q3QZobo8fLSfVP9tk_jM`Jw$i+MT{SKF#MOuIx|rHR`KEngBD!Kn>lAxlRK;cuL&X~(d+nZUY0#fhfp$hH8p_Y%Zn0fxXzoqOB*>v+B}yw--)c|88DCwe_u5L<Bd_NxesN=;)U8VdMtCY8LnYZxI?FN43H4`aw6Z&QY?Z30rQn<z3(H;M(0y%(o6Wo3$bUKE48$6`RA-Q$RcQaQRwQ&cYRGT3GeXRk(|;(CuWh-{L00HxlR?!`=;POTUt+`^0YNMYjPX%C<EhP~Mk+Zdq7hEU&JOW}T^o}e9_%@sJbQN}o#yllxGp`7Yy5r3O1Z=cm>TD!nWEGCg9->_ZgmT7;$2&c6rrriXNsZP0nsvSru6lT!-D;QkV#R3GLhnTGA+R^otuI?XaHRj*+P!#xs+E>)Krd<~+e|{?`<1V~D4&#8HykjzaH{LL*XiI%hBFs)D!L<1g88Fag3c{cZ?e|^?GYK8IZD&pMX~>fI5hvpaa*Gf@2Z*A#En3RfR`oYhYS*<roF#^vPYj&yA1$ch4p7VeC(Q=J$8WgQVM8K(Bt;g0MKu$K!HgYMnn`=lvs45jwt~ieYhz}+6LMF0BHYNk0nC9|xCvN-;Y=YmnIV}M&N?M9D!0D%)a|V;sApB}jFIQ9Q;w{zN#T+2v+#^&>Y4%kVuWO3ZU)`IA6A8Ru)0NVYBbhQ%wURQB1q^>%Hr1wltQXg@1r_R+sr{c4(W}TL$0f;X+6+vLTM(TSx$rRaMz90JflZEM9-lZ)Z*}tw@9^!1eg%QG<o2>Ya}QoSmj2m0sCPrs@dpqp%(-l)t`JhB#qi5z{b#|CNAhd6WnB|0DV?5JKv+zIe;XYj;4R_ReSBQXC{yt8*#BOmREMaSk}(~`FL!>y(326?>8ckXQO{Ywb9$=8gz=I*}VGpKg7Gy$)1Y1+n#khp2v-t;!k<yuYxN%U8&lhnFNphXUd3DfVv@mimWzZnWHk5-8=z;P1BV|^gc(;XpZ?O{aprf?!9*?p%5Y3k%Dop`umI-Y@F4vk~4PYE~mNP8Xv>oOKqF6$-#hEATVsX93<8~;Dihh5@hUxD1jR~^1g4-QrWVovh4VVJc{q_g!)UFECHg4Bl>H}mlDQirt5A?9*GYq@R|XY5LH!z41`WS?EZv&b#A96Oi{V1#wX9ryFoE(lj$}{>2<}#$t0BUQp<Qe^f4GX8A=7QBEn5g&yK3twc4N!Lq?w4X{I&<N_L+l{)DKYn}-1WCw-f9)!sw<{$S1wYq|G55VjXfP+qpA8h?tXmYAsAHwbge+k+(#$GBKmdbWX$2HIuJ2N5JpIKqcj+$0iBtIiBgtfV`!T+H-S8o!|Aa|JxSI9=$ck<t$NAA(4CH+IiqAil*pDi4q0v*zAR8Ltfqtb=Qdlknf6^iU-KP~+LrG3b+b83Z_3-mnQp6iI%s9RypK-U-w@{5fYx!@DX&uw#gh^tDZ+Smj%5Lu2)n_C{JPTC*9N^dK;C%;nz8?64!#Vt<Ewy0oPxW}+Zr;l_yb;~oluFC0!#$wTWc9$NRXM>xDPK@sToWj|y&x&s0!=2^no89y?6H>gGE;gA9pf|G1WChmjHZxj7*Hq2fGY!E>d-cew?z2&x+UTsO7fy4AhrZvDb;9zdb2%_`XxByIHb0RSBFGH+l0!oW#SGX&bQZ~8rUt1UvI65-Z9Lu!!B{hR-M+bfdqx$`NT2TLJ2U7>N*NLZu9Qc}u>ueh2m9-37kB;i78U=CCE|g8wP-D{rD#cEfY0sFloUMi36!)|(x#0&mM9PTqogb6Fj%V!JTM_UOiMXAJpDqYOV&WlClN(?T?<^@wjd#k&2OGIXYjdtJNEnRk%0nN-0y`Z~i73suWGaY&igel@$l~{3LFQI7EAC>Qv3d`Q8MK4+ogiV%H+3=@@IuU&Dg>d)_#mK0Cd6S9F(nAw?i#f3+TN727?k)w-6y4ZIxN1MpKR<iJJ8)%UeCt5IZnq_n}-X_sL6S%u1!U%TGlb|h1UOPsTSHUw@dyPUBFGlkR0q5fMv{}IWL==i9{cSD~O*_?*7~sQBtil+MJR3agqDAW5PwHMq$3p9u~{X17a_Thr&ZQ;Nkg*a4j3sd-L-rt<&($&jN#E{JBq+;Pkh2TF-qi3_vMzsPa9U&>U%H8*|F#)%+p7>9%%U0!EMmde21#F6a>dC6LvTx%9rSrJ~L49p^G9Z}ET@b*{#w!kK5&+i7T~Mvg!-a+sPQ1!cG)0s3izoTnM3*8~TC=vxZ0Ab~=<Vsyr$<2D>U)C&%bJbQ8`7wmQ}OTG?IGaJQV*v+;u`g<h0Sh{G?4l;8?jP{;HtX{RWjfkE%kA8w8yHZPeTpEDR_Gg~7rGi*Ga5Jrd^0c=L9)3jucbph3Q=W4X`1w$nX~+nEt{-e)4kwJEUxNYo(mz1l#U`2h6IjEDSD)m^yJ{uVY*7Dw_8C^;45^Xmzz$KY4pnz`d9w93g|roz2w3~*RUKp`n7}=va0ZC7m_pHp=?%yuq_nMUtc8Y3FRbtscW2qW3>(0~c?*e{jJ8JlH{7J_{gId0fs<09`?~`vQri`|B?nVM^>6tDek9ZDkQ{nsXssyUwPab=b0dt08Z<0)X-6Nkh{xfje+A%0mZw};^E?Y^`b=;bLTp{I|7-&2C3lg2cXHRY*;gG&Vo?5c_CCR3v>TAv`(j29iy@h6bS!}hb+%Sv+puN65fb{RjVj+QWZHfMhqj*y$rfzDd&a}Vi-D*}g{;L=u#^CZFMOVO;(l3Ylq1L{t3D$ACf3CLs`+ssIQ;vwMa24WgU*$kxc<3dO^lY#(!^O_Mcai8mxnllb713x`jDV-n!dw-lNntjmerc`CurPW%KIrJ93C+F>1m-^dH18JbQg=I-?Si<)*;MGta*I>vo?x$_|P=jS=LQc)4{%4t24Gd_7e-_+1{SSTOI}sQ9uG5IJc?>GQiP5NqN2pU$S~4^0)tXKaPeJ(m}KoyRo34b^_RfXHkQgumTYtXwZ)e=r2|w6UqRYMU(`+E?G`yc|MGiTBr`hh7GWz=tl?qM7Fi$zs~GR+<Q&g%<#<gA+{Tfr?@$>Ff&nm_+#&6%y`3yYhft@n9cehVW+UVtlh>zn*$)2^HIZz%95+wZ?b4NW5JGZ+E(jU7^e^1_H;wg$v6H14SSx8X<p1@$S9w3fd!*tSVzbQ$@1|I2NCtVBX_m50APYZK~|&Z7rLdAB@gEp@fzNI8ZH#Zc*f{fzNi@%$=`@YfdluT3<8GG;U9a8;#bJjlAl*FQZFSmn#)e%5;n8!uuxqh%7?JA@IwHi)h#MAcDJi^3=s+9SjlXU>>!T&n}FfBJ{JhRH=))WubWTQ6@aJQR~t1?9GssA48kvfy2U{#w$v=ec>_`^T~0d$84L#3+qL5nD~(UPuj7HpSPMY(zmqk)3_?ES5PlW#JQ5p$5#$INq1EypSjZEpCOCWUB9gHVNm<@Uk#UMyQ&@mPRUztA4Q%<7f@Qx|oeu6{u=)z{m&kK^B1#B7eJlq%%hH<Rq<|EFPmp)3G>T+`Fie`#0yxSm0EK@H|M>wEnm}opPo1c{13e8bQST-f|9L;9T_}>uBZy}bLgzk#ui<7=7YT^qKt&${L%oYyoGUXCe?^sr3w37*c5N3)Hqm((1kbxDiojsOAc}x?dHpyY5T$phlVk8=cLUY~TIkJUxxvUyt!P`nV#@V_2|K<9UZUnR0feu-(vLRNU!LhW+tRlz*Te_P=!+YE!RmlB!#kfP2+}UR(WwoAShC0H@1Xtgnv^onm&lKDEgZM!qPV?kNpEQD4#E~2GY8|DcbekPsjTByM;gGro`8tM4>ATbTX(RWlt7k9Ch;w9rkJ;4q&WGvLMb3IHddSr!E68MK9sA*;Z~sb6d{7b@G0it=^A>HK1zBy9Y2xr%AMs)^voJ_lKXk*#|zfWzrY`-nN~gEFu<7vOHe1X(~MO`hD|(0tmB16cA-L{6=hFg^=Kktc$m$TE67jriu@;p>@9UZ@;^_;2hIV`1U=HPJYIo{0IiIyC;<lsOeY)Okdvu$h~1KAVZvy^@xhja#c{_xEA?gHpAidvEy8(?IZrIjr}Yug>~QsfEc}JsS?)?kK(;xLBo1t0k6}D#4oeBns$LJzKcLF-(8H7Q94M-W=S75d_LSGAO<ft8r&8EReL6F!HXwW0jsE1w*$g)#S9qG1mgq1rx*^83`)-xyGyz9K_=ac*e6?pNkQX?snU(`nY;m{@A_2)169U;N$~qWW5k9NcpyZlXHK~=go|Vmh81<VPbAP&U05S`&KYR2$cx%^ZVyw0*Wk8ro6c-)Y8Ktuv4L7@eZJ`?LyqJ%`E*23}&M?Do`-K2*QE6H|W*<dmmk1N=_^I1*8u`K_WTgciP%||B<Kjzh`9jD1+F4R#Os}-^n|q|A34&o8s<fYjb!`%*Tqx^GN`kQa1Ho<V4-oeCW9HWA=;gD7h25mwXY+z|_OLRo-l)rgBW?EvO3Ib%P7H@PXEU~o?6^?5Hr)-#CbRHAAi!o#QlJb=wJsDC6W687wwDI=z<=nyauge7*?7r&CnbAH4cX%jQzXfDw(?ldMh8T{b)~dfBOZPWN1G`#PcRR=h<8DfQtZ!j`v|EBR>(HgzQ)w=%azT7W66-GPNAmuWI^6>ImOk{Btpt>B%~Civ2>11T9Y~c0SSO+;!9I;MMneeod(j|DyIn~?_e;=@5h9UC3(atk&Zsg@>=Voxtbi@lAR9-y$hTV)AP0~PxXduMG<Bb5L?Ds3O*{}e3iJlw1@KE&V-mJIP{}}<?kgl$b`8#36}_Wv^*uFG_5_baS(1c1p^JR?V%=4XE3a<qNGD7F`!TRCDdQ}k#K>jjWf;pqz_)dZkTo`S$V+Q^kTrFj}wRuZi_X#GfJAmgf;Oc0vUacHqXgP4y54-BpSiA_3LM<=iSfHZ@h)xaACme7F;+C@hhYKT>B34{0)!<f+CG!;mQS8!>`AB!yyOxGYikQ(JB$OR}#AsEmi#};vBcPOZuui)N$a5BViK=)wun7EgMXVqfDE~mS}+@UG82#4MZOjP&HN88Y$21z@gU2qkHS+ipNVvrKvtg8J0uC6*-0(kgCiUEs;r9hjB5LazioZ5B{`jQdb?MtaG(oGf(J+JCq==_vOh&;$b?R$GTqUvdWZdAn(2o2cM0*8G0w9-R|{NoM!M5k*orOROPoPdm$hinjOu*t>Pa`A-Uvm<LzD3Yw{j;Cy)s<uN23-UaSMXgJkr@Kv1~jRJrtvX``UNAt`(ViLoppm1?yJjC=0&v7@6oy5<5Cv1_{=Q#;Px;I>V>YF(ZPN55M|?LQcxwUjsG5N>f?5f~o<96kZYZIv?s+jRWD593BGqdeRotK4QR%c#=ErdT5ij4YWVuIe=gC~`|FrIe}6y}`?bF8$wK;Q@;PiU5KD;S37l^|iNB&fqM$^aewK+1j>Bj#8%UqtPgG(K-W#IkoR0Sx$=n*CVbie{5gQ4{ETp5|5NK+DegtjC8D&@8wyyYLrxJp0$KdU_|h-vKThaMe{&n*EFjndZ@ZT)%WrQR__+(-d7zr)W(ugauZV5ynm-YSf@}%{o0~TPB)Os)7O%*ba?~S-LZ4DA7hmitzK$Xs!D5*V8o8{T26*(bJI(TRC3;x>u(VlKtzZLbOR-^dk9wNO|ZJ3=vFz^8!Yy1M_Vm#wT+(4cW`DC(>6t6TzQWr>#IJF^ew+=71a|9w>*ori&8YIp;q0g&XxWgHLN53gkp5o`Qbsd%}_qwEvw0=76fAz87xT%0q?h375%6FDw#S{SYCdt{ggJXbf2`a?W?!ORL+{(P^BD5NNDesK0QE`+|G>OhDb4_*Qzo+I7lRY7N#3{Z-jES^S*3GMPZ~<u2zYuV_X1XA`g80I6Jjz?JQHHhlj5*U^@P#w2UI@=a#rDrJo3g(_afaIrk)dpL<yQ4y$V$-9Y6>x0=(gC@952LAMGJfatuEjzmFvrPJ$Hd<QGWE!F3}G4*cp^RAJ>;GmJgQCHdjr`zL}H=a*rcXXcD9}*gs<T@9n9eCIPFlvJA5w8It$~q$&7N(qDP0DNWd@8iPzq>A$Res&xu0}e-UhIvpOkRs~y_14+x<Klmb?gC;4XDIhW;KEWb07c=3<m{elDS|$*#ZV};0MH@36_{6Ne)6+IL~OrSRgV$05AZ61Rwwd9dx}B!$K-=Cv;3CI}EOHi{=B`#=&2RfMNU2Ce?Ho^jiy!jKT#G3F_}Oe_`RK>65gQG(syPl}mvp1?*RARDnW@X3@aHcpo#UZ-SpbZ&j2Z=&hi>AyY+AF`?#YH5`7LYhuK<zJa~En!ztH`e9bRwkS5>tQyGsyogA*M`9eR_IaV(r#HQY^4Q$#R2?}<M1)`Xfql~Pne%c-RD<L4bJjFWm-a1gYK3M^vG?5un0WH6jcqYJ)*x~x23EC!{N9NRLGo7Z$1GyZAe>k|0{qM{SmAW?h!^t^`3!CI{c!x8zFlXsXit)wBR^@QTiMlc!(98}o9jRxgONu7?5+}CPb`LCRzWZ?)8fxOAN)a->inxX@QFIlq10@0smUM)2vUa_^B<M~w3Gz3fssJoH4??hS<*&(uG-y)bF#H!zr9}-OmfomLlb+QpFMRy_|C~v&LvC%@Vz^63S|41g`TJ~2jN6Q;t9Mrtp`}fUVHr!+1&}BFmzR_hx_0v!tkJzV)zKNlZk~4om7~IDQ$&_2kYPsh47}F+d3f>hJyS!Qw<q1w(ZW&Ns;D`3YKhA^US41)~3dwt{()~NGJO+U^*uX*7%aGSUnRRU5&jtN4rbE?VdcGpMQ?*7ymDW1rck7p@XAVyoLvtHTX(Kl>8We8Fh}!2XZD~9Z~(LAn`lBn=AAfvxafzBY^$hOKbR#Og(bd19QnNw{J2Qz0y3@vR*cUd^UA;{4gHGMvKd4(|qxi68W##d(Y)tY)nHrV91n+!C!v~v%_psq_4YBjHv?Df&z|&WT$XpwOD{m7Fm4Z62kgDOHdHAxvn@3ejlrN-MHMW5~Ok^lf6~m?US@(yz%9vXEg?<xyecqLyOcv;ZU>vH7zQbhgrSJDm%aml$;>=3Hdbb^$lfZDGOCpk&qUhjFy|2JY?hbRDd)g?#QJNd8Qnh=^F60)AN&L_*8%qN&2*#u!305%`q+m9BA>@aHK=67HLRfRz1={y{3FC<Wh4u`Z+mN(kzFu{x63KwNjVo%J=LX?T`@-I^}pfEMWa942=(CF$;`*f8EyAoLUJS2-E5`-p5Tg-=L>Zvi|sfC*Ta)NKxze=DXI);<hTpXuYz)@_?%s(XZY?RY&zIija_OkXObpRAa(cUJSd?oRxwf%<2cAw00q>E$;EreTx!jI;(e#q=ilofJ{xFVRRDcF1gI?lzMy(jwRa2&@~Eh_9Z($UlxHNet?31+%|Z{qIm0_C-67zL?1X!L@yhr7Oz_j=5OX3+)U}pq25|7u{1qQiq%{&iG_fCAQJ%Iw9%Lx9iFAqC!B2DEMFSuVj@mq$$4fk!?eAh%!zc1cBZ<J;@rGrBuGrn2plonv|K0mL>*up=*b3GvKDrl@ahzBp25jA2fa$~<)0kZ<9;w1>FTwx_r`|p2Fu0Q<XuirJ|@CVGKLVXJM7=Xl;6oFiogh12RI5yo#t&zg<nvUj^K4m;rKuYF&Hl;WFU(aEsM-L!mj;@yKn<R?AoPq3WS%^!Je=l*&vR7eCE~B-oo(WUI4NgALR8pvprV`5Dc*`b0<@PSA5(&ZP|d^^lbvH4kD6#h5gtI-IT}2SEsI^(`|Nf$D7u1{h!@hCrsEzXE93*7cA|0V=3~-R|gpf3DVE0wIFGE1kZ@(F3mSZK3;i$<rOj-gvjiC2fJ#~+faNR5L2Eu<O}e#4PgZpvg<Xdydl%@HU+4|85d}0J`0GR(S?M)z(niuvBf5Y7aOg9wG-a(#czKLWdzHDS&Gw#=51OAl%m)HW?77G=L0*`3woEkHx?uE1(nAC=8=qWju?Vj3VLrlG4S*F<^XR?Euq?f2g+={I6Jd5fufm($T92|0*SOP>I^Olle)(HF&4VTmvIWAO^>6=y5d+VEnbv!^?y{>FMDd33AWd2Fg_!^P4RggN4;!~334bkJ-7UZg##NCKdvC2HRo(<5WA{Vrr(EXjoB{KO%$@VV;z7tOPWjbjO()9HKRMyX95c@J*=F3U-+DfT~qxy(T6FbcB4V<fsp4NBOst0ph#0$);Tq58PQ5I^DYRK!<~{UM967i6JsM|0H#v9tF086>K86`%N{=l4dz^@+078;M$s`kG<o->QBm%)rZ1hV)iHWRBFvuoMF=lEgpRh!Y*0Rm#2_CfZB08ry=}rDLTSd%DsdWMxS}2{I<UmnyHgLcUJOs#c<PbJxNxtA@$lvatCDLCjZ#rvK%t&3v|6xWlG<yaT-4Bi1U)6I2XYOgeW3}$mk@9R_dh1ESG?5Ql#yA9pEa^TJ;HggDy@3@7zkn;6zqAhgLV_XsoJyd!*^?*f8cn&1iQc=ogfe?>kP7EO5N_*Q9MixM46hbD!x?KZzhO2SB6cTjj<JpxBN=#sX8bMsNOIW{6|a!ORrl*B3gR)7)t9uqZWNtN0#I^lGK`;cnI#;MG;zDpc2#Mn{6r<=*LP^AAvxYRe{c9JKn55n)M0zA~VZfwm963oiS+X<>1r<@YUJ?0=f#v2w#vS7ob9&P3F)~8?FQAVWf+XnYZ^e+od(GrKKcz07VbiEi;}&fuTr43D3IcvcFTK(>+y~;_5_73(8LrAi8M+o4ak@mLne5FFp=rqOFIW(5ejcJ(KX3l^OF;T3iD2%ixS=%`GGmQP8YEV=_0rv_p<5Npa4tAJ#ir!J-J5kvi!qkgcAgxytg#PO5<sC$yl@4(p)tb>f<V4DU&_CP5yrODWCpuD#O6wAL7Cj0krG8T*XXsH>ejQ4r631D`|y+)VE_s~Ztj#>p>BwWaz~Nr1gdYn(W-{+{>%!iH|b(i~~0xb&t~`Kc;lrX*QW$aX<1NgLl!>;6x;E#ngTiafXL#U7y3gd2-8j_C+$FAZ&ctW;X`6-ExQlReoWf1L-GY2WESqgM0_SRrQN|8U*K3B?zIthOFk69o1eIg=VsnGyk?X*3{~xMY^7cFb<D8#532v~vN?ci_V#hWEWt#?FZzEL!T;OBr}`U%VTR(dLOSCOTeec?2S#JO-mKC<_1FiVKUScTeFr*^Wv}rLhsKy@`0q<dYc-42bP1<!3nLH3`C`u9F9ii8HT8BhQd9t_$I~idm>~bRGAQiN>2>Mc}rCAFngOZ)RXrELRQzLF0p}6hRNu8;vkQ4xjsBf)T=c5NXkb;1-8!24>)F2F`@fXwpn8{lLr&#@O}Z%@}6hkiJ-3E=V)h#B(G@3tIrpnAZfEtw6>K&4ubHru4v3z}JqG!r^><4bTSmv(@EWV&wBfIMfdEcWMv;>)$iBe3+-1JM%*??*iJp%6%+1UyS)XaTCQFfoB!iFN{yDoB!1L3O~DHjnKqH79yFfnXT?&w@j=#?D(moc4Lv*|E$Gemn~gx|JjoS6F1=tOI0n&>1&_GTD4gn70fFO2vmYiH=Km?-SF>!)Ku{3r5}2_A?5x|_8CQDKdb;sz!Bd9m-Cw}3$7zzoh9$&m6PJU@D+0WCGGQQL;^HI<sXPlo0+RQKK1=37p#Huh(`Rty4~yc8;_{;ylw3=x<v-Z8Q(^`NNpn?w;J{NE*E>RosQcKr{B};#HWlG+BU(?07yXr2A-YtrNGLGk4S>!+FjWWX#LWVF$rW$A<zF>lafoNK%FuBLz6O*cagg{)(yZgQR0Rn4viF{IU(-{h)2&Sx^HRZtyZ8nBh=@f+Pewq;c+fwg}iz%J`NEHshI^wAhX%91dlq&?*Ek}5QVQR7+^=Zm{r$`glD9NoxlK;HImw3nS}E~mwpEVv2mmK`Bg(}!e9l%tWa?6un=*uh#&o0V10vWnvau9a@X#<%BL+GH}YZP*=UwGL9ekc>x&N9c$)WEC5+3#`J-ax7a=gbmXBVn`P%}PCiM?tE*Wup>EszDu-Z`#gIC-WUf%Q^5FfXGvxTpYsLSip1XhA#GYPQTIhhpDH>4Tg5GzKy(z3dVY68zO%}@61mJ4(9b~<0CFtWb(PH8So;F*||{%+|$<w9LY_9oW~l`uYiHx<Ahz-hak59H?Og&TIh@BQy3{53>}iN`iIZnV>k;EeF{RZVxBfZLWLkHP{YJJS*L4LBmkn{yfDK`~W6?@`LbDz6_@E(C4~(PppZ!gi!83r!}$^~TFiC2={IlsMcc%!Cz@q+S5@#(L_FyMQSQzcn<%SO)v_`~f0{01=IN!ON+rE*3{f$@2Jh3gA7_dLQU~Hrw?bI?vy<;!<lgM@)4QbvPa&hc%{7oHh=hy9X(ku3_2$fGKF?moxFZoWX>Ig#2q>vaVr;a?+2d4|zo71KDYAx!OXcL$20Du#4{&$Aq9)JFX9pPdPeQ$^I?PEc~S;wU4pP`55kgsqUCC!RE{IO}uF7cmWICoi${bz{BlLM=PX|`c~ft6p)LTmS~}go(q>fYO-5P<|>O7&@nL9nG8CjJ(3(kLO_MbwkV@Jz)j!9rG=HV*Cb|DbuvvDFq@2q9VS7sa<+bemqI?c^B54QM1@#qwxqw_;dWa)_%VnDZ2&*otJtJH4DbGtniU1a(FXFuaYkjEKvMe?!ej<nsd|-LY*Lk6FT>=|VRpiayMi?;MpVA7jEaDLNy5UptXjal7~C4?L{(Y<H!!n`A^_`B7>42M((RZ_6otCr`19s~n~dUBId05t32f(tmwM6trEDcr1xuw)lBt*x^5t#<_jB?q@7?!}3-628yQ4zDSCfl8Rxv=M7Hq~Le_rYH7rArOe18B_zUu{ya2vRo&Hi^v25?jDPCwA1+j`;x92}xtcp&Hl-Avb`sKEo%u1Sg`r$x!e@eWrk$A~SOP%T->X7NWmD&>FtRWBHf+cir3Ft-~4nsrTT)f^n&_&amX4<3wx%Q{l?91D^nXE9Yl7gfmrDBHyqtw^3~+5O0%dyg)%;YxAs>?+1RxohCw3xrxiR+hn7Jn|+okYEk((xBCf5WaMwcH5=p?vrA=269pYldD35v4NVx6o!U;Fc)yK&exi_Qc|jX<_aKTB!p{1s$*Xnvh)`(K)Poihk9#gVdU*%l}y(iwvO+SjV&!eLn+h*T<nLvsI(RsFyxD9&89f#SX@D}`OBtgzNNh4M{zJE{Y+`wrKH9ip8US>0li*%wE*(~noqz6-5t+G-qy;GUcmt5<S=j1TzDhR5(rgkb}J~mh9OPD7o8m}S=KJh?WE|o&%PO|kt52b#2_3ha7QOpz%k?T`{~|XI_>d_&CcM2r5?GmfL9!<dNQHleuqr!?2pZyLR*YDjenKJzY&$AF0EpEDCTe#6_nY#*dvoFoE_M=cwRd-K~Q!wU$K3D4jgfw&#c~gZ)pkqZHwt1Hq}}26r5K(%TImS5wSF~@(?-F4(zvzk}Kh@QUkf3*lF|5xU^iCa;;uet8FpB=oDHrQ#j>%HZMWi{ZTGGm+;xiWOh;2TaYeZ0D^rphJ(kbP?I5dR?vr%l~F=&^Oy&3U&pJN08mYNS)Zjex=uH;oYN^yx1EOBYKeI#7jk1|0oHzf>Q|@oVz_^8N;LEssnd%<P+}Qih3Hz0H?*s}=wR)pU#Fs=sFS+}j!U-%zh)><M*o_h;<N#|jdd%66wO!z9g}WNf%UF<YJcIMy>xp-(%H3(T!6T_TmDq_gN-brHr3q*(hqn5Isg}2p=0lAzyTU1yESyvE8BkqDE)Xk9Ah0Q&bYDI^~8)Gmzf~FP4XSX%$zy0oDoE(s@2a;*obE8Kw#eGlb(J(e=1ARn|k(PFdRU542ET&r=mZwa@NyBHwNgws)FxHf&D!%>E?PW`&6R!Ehvd-c_Tv-8R@0>D#24KG(PVNIR$9{`K418qCr1lbv*^*5RlhQC*M=U%UF%BFH<t_?25zCcO@Wt=o{(2I+}VOt;LTX-veVV^qp;TtTEZ9oJPgK1OhF<U|o#BC&OMsFbwRMh+-PW{ezpwB(yW|*qH$q!>^a5!LMt>D1_s1v!^Q}VHZ1^e2m6E(5X?<4lmn{;FBfAfU7#oDppv{R{anLfq+iC1*(m!>36AV-_X!3?r~${8JIc<@uytc<!h4Ce9rp4UHX13Jq!C+tR(>tsTfMOb6;At?H3=7=SY*+B8cG_iP3g~3W!WOlsNsl5`+oU;rFaP9xOUBYC+W!X;)0UfJe2%T_z0cyz;r)qTwYMTf=H`x51Vu$<MKy?+RZH28E74SLo(T0{B=V_7O4SM2l<CRC0V%c1g+tM{W1?e%BXpSjSk;;Xf*z=Hvlb+~Xf#)}j;5`=&0kon4GdakC^5pM?g7Ji9&(;YfJm&D^dth~L~+Mzy?m*Tf>_7EUi8H)8DnuTi|{*=i|b_8RxAolC@189Z&~F!QNfqw5n+!uOKIms|<a&TB9r2hC~I`N<|VQ6*!!L;zeX28tU~qX30h07`!x1;NkxmI<Pi8fsFns^8BU{a%$EXDH&$Hy64BjqwMhgIm>dL35TM-JC|$Zd31XO46n<gh#Jb1Ic|pDq(sQ^k`d}vLL5SorPKyZ8;Trg^~qjiQ1@45Yc3%NBYbpteNPh6WY&0&79_@N>qy3kfd{89IVDyZI0E3SUs^@6A>{<u06hxCK}k(IGI8zrs2jh;-W#3YlE94fS?PjCtkDqeyX{Z37H~d_ut^_(rAZ5>Y3r5be%64*&sjmb9D#2LcIAc+`>>IjR~zr+k9K=vRT5*vo>h7hVYxIRCj$DIe}zucPfGiw1qV9L!b$bGuKiiaKsWORKthvC)nkMX$+taR+#wQ1_?C|<R_k^389v)@5>eDyb;>ywf}tyTuZt|Gr+-aad*RM(Qhh@CT(dvsHaB`FZhWE7nzZG5yn}-sgG&>?<q@;$cN0U{|-cQ>dcdzw=TSokkPpwBUxrqqHeZKgqDMBt@0>=x@{M`MVkF-)C4z$D`*Jxxu#m!?1UlUpr$B|%_3B%K!=5lgm@`~?G1HkFTc{?hf5RT&J|E0bf{7&9wlA{o0^^k$soW2Zmp{ECV{oAKMQy285cQ?>$)dPhr{6749vT*A5GSagut`kid2l?0gj4*UOZ7O0>13-0+Hqi&MxIf8&4r&ea4&)Q#!fu?cWF28y_1>aR(yz^;HeC2`<Dt%+V^R#Gva`<NwW5v*D+z&>EhkdAcrME#j{s%+{a%oNA(+FH{}AE2`-Tx5r9Sn5#cwDM}|QaG^VAfrIpPdIU~3Yom7#daQS=jgb5b<6A~#_+ZDzbr6^_Bha%&THqqm<n6XL4i1F!ZMNKlC~BeAm%lc$jOh~vLr}$+E9#HvmkN-kP`fX5qxLc5N@z>iOJZ`cm^0HWowBEkju-OlR*0=2`#b`VI#ggZLs=6yw`QOOrPLQD;5(2hZH8|U8RAsR=+tRq-1o&-AQ3)~Kn{d=;|OD><3UQDPlSIcPR{dR&zzI?mO6X0MIj_~K}}SAwq9|ahjx*tlX*Gv1!3+lGJcSE{5Ulm#wg?U2saUh`p`i<d16WeNQYC%fvpK4{8ib$ihGpic)%_sOoELjUhO%X!c4gF^h5eFCBJ#IQqm?U<Kh687d@che>9t1lh(H<DSe?uVw0!HYc-^~2hbW@_yDD4NBt(BJbktmBa(iA^SqJ9VcF(Un<PPXU}5Iz;}QWSO<-hotPY5mV_eJV*HJ*HbX_dyU!w^VNU62rQQ&Xfi+Em+K-GzuL5Cd6-R#f=<5)9429CYXc?J>)jbGyb`)%{R+;c*C7;?&)luWQ!;YRR^&v%^s-<!mOJV-(>_tmgkf`IBG6|@8*cbL$`vN6LRqn*Hu9CR^LFn|k}C<{nwo>g1sP{7@a(M|x@bAAh-@&#03^fPrfWr)xGQBL4cIa@ZOy(clWlI{)t-}%@^Jw%{KIj4K-h%iq|o<|3@p!^NNZ@h+iUc!mT;(1TDn}-+N0yx1a56h@9M>0H_F%E;J<Z}M<OmRK8P#xqVB3AkMVQQK~<Vr?u;_aH1$a1Au6N|9^GYk^BOsYe-u;9%)O2>l3X5(rggk;FxGVT}%4!^0g*(#j80c!*5R|(CB_gr=4@*du0bHlP6p4o{a;uo-Q9m?G%0#)$gG6mtkDKxgq%{vH6o{BVB{}u$Xu;0be1k+kKoak=Y`;Mt@knji4OVIT5Cml|t4TYI+hl1&1nyoDr1w6KIDj+Vez(*x~jZPE`0MqCaOx}$TUX(sB8ZA}~XiZSX%1H?g9hL}jvUZAGl;`u)dCI?A6GpR9Tmz3CdtE4L0%3gZenpT`5OyeI8w@VD@oHKW`ElisOOM#aq_1+d1+~1L<*lWs{;jbUN|)0VqCOS?(Qd)^nmGpKb;jZB2Y~pP%rhL_BVetVcQ{_z^#cKTD7=FNN^t1BjOmCAGE8mzw3@6~c+h|N&8G6jMJ28ef_^+Bc$fn4i=AA(aJjZt?Uy7#wg)}>0?*|l3~|?deoNv*1oX-c$`WviQB^rt&qZmYTveG$0a<H;llXU-I&ObQsi7H2N|;@6^F#^yr-V2L@LA?P{!+BYC|ltG10>er*H_SD#IwBdAgL_np13+r<1jv-rF2x;+`Y@?(*pz0&)kVg-jr%TaXRZsUP2G>5)Ruk-no|xDn7bEcqBCLb8f2|2iysavO+!WGt9K_d0kX9yL8+o=^rh)loZy?S*8t%@Ea6qZi=Bo=w1V-gSQ^A!?}ggd`1PT?WT6<24!M>Pnc8ktfXqWs(-~`ioWL@u)m70R?;;i7!g<*Q+<E1AcsgP?P#((X?+RM?nBzTaBMYV(sQf$jY8I9zBMdB#j@h8rW<k~B!u9<t@KVsSfopnHQx=@g0@GmfRk%pE5l8@)x4DDB~el{1po*I<Ekav<oSygZZl_ff6x!w_xz`J&iy2Ac?dNE)xe#7M5qG1NaDP=(iN!=bd%cTnghAmLLYXuU(w%_vKo*a7>*<OGC_Jt*UOSpJnzqw$FW&jfchiJx4Q)lH}FG&ov-Jqy-oj{cnpa;)!&w$l<0Z^rWs+PRw%Hc6p^z4z$@-j9&`t+%(beqY(#jzl2r>b;X1nqImiPW7;%7OHf8;0_;K60S{(1U8H=Um4QMAQX&x_^8vb|>!H)zRLCoY&x5UW>`=Sr}j%gT_igyAZa$iUWtFB4FAE~sCfGfb8SS2wHK4U~6yJEpXRpzsTzVBGe=|<dYi!*NG6;2#S;S&DgazZ4}4rfdD!NSG>ARc9@c5~XSZCi!Z>|hlw$8|&cvMQs{yu_+?HP3$|r{Rtq@o8>e8<$Q|TUjflJcHocZ%wbma9QmCy_-|$D${+%Ms7o0kLOb!xfqKVg5%asPl+^#wor3SDMiZteikIiB8b?&$w}In6FfEtjIR?fh8Kd}(1cqY=<6s2ShgV~*Va}>g2iiNS0@$%;Hiw4xd7a_qPGvZkllQQ*1eyv)Hgm3`qcv6RrmKq4oMBbAhmbI4?6?7{uk6nCf)fm!z1OX8$^qy3}}IG#C=i-7ZBpsx3mEMk-I2OsS(9VsUHJqWL|;UM@3zUD2W~%-$0B7Rge<)8YcFkz_}eUyw@qti!fiPslarV?Q5Kuz*GBZ@#&~)w#^hzF3^h42@pe*E5lQk$uvOlOwEWN$RR@Fz+VQyU5R)q_b$nYFov}h2^wKED!$Qw1x1DgWkc)Qa2jnw`lM(d%7%xnCnu3Y2M(|U$^9jUJ+60>kegjdMwkvP@++6OI@3OX)Q3R`CGlj{M#XfY(=<ap$l5)ImUVRc4o^c9(&jp>2Y@uiSADpb$(RGpBQGwsW}%Ms1FIdnZ5yztA)!BLzB$=4w2NZ@2q@wdd!emZA0oPF?-5t^9~EZ~y0w?Ef}KCDU3ynb$FneR<ImUpVEF9Mc1?L6OE!noo_HRsFasa?tH2RlRkVSemXRJtK@B>a?**WIjh!m)Q5*BagXr8m(UVWSO3{SjG@QggsIlp)Fx|v#0rxdMAHc!dob?${=>c!c>u8;0)?)<0qg5q&yduL}<I7NNhuFdj>&iQ~Mq>nIob_i@>w*$Ib8CFfLF_NO(OnTdZMQ*;fOh!=NBS+kM(plSwTbAq5wqCMJ+1M$;w@}Ta^o7eEK9kr+`}P!C~EUP8!Nku6l_3*MUW1++t&l_Uk?K>RCpH;uKgzIsQm&y%RA8Wctt$eMmOca@$i<ohte(6-`Mr1G0wT)UBLh^W+YK3Xz+4~P_T-eK$;^0w}%8jw6)$q&u#m>aqYc%lAnmS8`*?ZbRD_lf#gChWh!zjd?+OkzGXGHxBz%eKuA2KnEclZ;LcK%cGQ71*c~)wiMLF1CSR7|<s3oCn1z&^Dt1PemN>9Dj-+^(O<6X8*I{`K&%jBPqQRXxXzhZV9<W%72Z$SrdRQttEMp}{jH3WRH^ktH>5k%jD@?F?wVB7F*tZWZT?kvi3`j#TP$?>+gnPJWx69iTDVr)F>F`WM0BNlEC0on3Vw61HqxKg&v~-2hN3xg4Hs1@&UT#Dn9y(i*^2bO!r5(?L1VY8AUP507%jNqhBOHvZX{<$LsoS>&TBD|?30Z}D8~LUX+PL${uXZnJ--nMsNpS?R@JAWKn?>{wxoRHd@A_Su(?po+exOQn;ZOpcfZ8r<G`;64g$zslFC^hg83<XH-ChlhtO`#Xgc?dRh=0VvfTC`!skQfPnT<f$J4kL0BI`%Nrl^{Wl@))%AT=L@@03x6v9}2f)e_yWH46sWV(FawO!tF(VO<=^dYc69FsP#Zy=0S=phb+|w~wTnJi?;4J@8)#@S#^7xvI!02=nMxML?2_XcjbF>hm3TadEryea^?9Gw)7iFC#Kuy~E>=J`pvaV1~8<lNO>fYR2JFeWkP9>C%8w4+(dYBriy6GmBao<U+XCjb0mqYMb~#iCMu4b}4R2y;ZC5G#}BmQ*N+V;c}(~XK>5Y*dcnT#=Gtu@;1C4MJJJnCL4=}PEnA0i3K=?C!|v#!GmmsYRR$6efR4EYDP}|8}_(FgQ#J#SXSoPdPE5<)#DvCa|x2%wpTeb>(;`}2zk!+Z`Reac0n2`ptJ?TJThpaOAp)hcf8%56@pTEdGc8VAm@Vu5D|)|R0>SR>poHhyf$S?)8-xNTV@(~!o6AkqZCPk(M@+DVatMuC!<pC|B6BdrGtaQJ>jQhBLMUCi#j4G_PPmQ1ant$wdFG{^0E0mYg>^#4{EZ|?Z0%V*^|`&SZXy37MqXU*vKp<{S%7L<<ndzCBlEQ1|E8B+RcHvN%m9+MLlxmM#+o&C^Jffq{`?nr7*Ya@q=r0SZFBff=KUr+EqTT+oU7Bx6~5Qyr^UW7GQ(5VM#9S$s_<l2Th>A_R!Vxlj&x$lx{sYW~0N&>@ip3dv>kvnDtvHrXd4Ak|So&na<X9pt~h>H^hLGCr#vZY0HCx3t6(w4G-<<lKMp;*^S7G8Wm4$UoUY0GvOea9~Ro_8G`==gO~1!agA#^JJ2i;>Qe>8Mxq|e>B5SvMT4pzi{P<~@8vX;RMAUh-L9hqO#bi#U3$H08vv4C!Cu|Y`PF9E9Wf7h`kFN0m1g8iwZmyz_8%3Nh5m&Yw#(+-0KVr8hh^P})4chVmxDem%8hA11pms4MDj3toRka({3v&?C6yTBc`;@Ag^fSZWtvVcerHvdwx{eE5ly}+e^ZYvuX|JgZB{p16xNgV=Lf=P#X~YH<Icu^qlJCXqqs@hwud{*B-g`i9vDO@iA9v14e6<%Z}8-ovEXmYL*hObYlN@`1K(qM3OU6ZjRaSMwcESj-<|W0jT*8j<9k)=v_YPZ?*d8d1k8UY)Mv#?on=T%YDLkd1*HwU&~t|g#7c1Tk6(#wjhF81Dj8KK-_&e3R~qD<Yc|x{GQyarRK2C~+4RUR9!=p=$;81JTI&Bt{MAw%d?<Y)-xA=`%#|h3+p4csiaG`-f>N272Nu={K$7&%hBLzihiFT%FM7M6Erzyz-l;I=NnWcJqHN{Lh=N<T%a9*iTc6qox>kZjMGe4grh6^2ASE&KX8Wg&nS+67;t@Oz{#g3a=+TC=KoO_O`j5l8$Y%ygx~Pt-UY!B6d^Qb(>rge4Pl;civN`P<!&Ju?Xj#W63TdT{DqYp1{{-w_|9>sydlLQl`3~fvb0T-Q2W<7!Lw}!4wj)-xi}DP6xE|#z0ws9bN-=e@gn7sEw&te*Oe#Lk7s`tJ=i5_){zA=W1^k}uj%L%k#8qDlqutYe9<C&!dz2i_VNbRhjE^$0`ZQbXp(H}}w1IXuEamg94x?|QA7>iki~C7ukt~=&A~}7Y=UP=UyKI60#UQBMlsK+*(h$)^NmPmC4LW^Lb5Hx7S`H@C>%M8scJ}!X?^)!U?^AV?H<WEr?yYL=XV{aajiCXcod4;*9L4w5N3>J&*)J^o0t%9#8bknb+Z_D=|G%4R8(L+44-d=~y<?1a%!g<AyKiRpvRPErew%s!86zDDHb9wrEg5ZDO>QZZOqoq6NoOdRg{mr06(y<xoB@CV+Hxo~r<Bc0Mu~posZh&Jfqzk8UcT}fVtD}L0S%36CkREg1J^QEGn?6rVwFM5P%@eXl)0fxRxz;{Hl;bC<!saAQO;6m6qGS{cNe%md}Ua6RR>`PgPBaPVnr<Psk>n$G#a;^i(OrAikYR!fti!$qIo|l?OBmH93jbNRvhNEBqO~~C|jv}9dym968v2(qL|w>!%j?E)wi&+0AbC_Mia*K38Od7*17FjnV>DQKw9AnR%xF((NW5!uPmCB%Em^YIzy_Ai@StTxeRx)5r^YZ^@M0on7JOzx;bfDRT&3oVpfZyxs!sSDTZAYg%V6L6JFS2+ZzuyT^rBFqXKleo|_Y)aYSx48jVK9sX(Y^gvmT+HdQ4lvpc6p2h={#Lo~?NvEg6dNV{6at_*FqrA<w{(4vo~F~OcWJ)Vnalkv>$bD>*+V15auJ2PDV<_H}`Pb!kGl@K>jL6^1}O){ot&fU#)rbII&L<W~kHxUUZY!HdyAoVOrWwBsuS*2uznC8Xi;gc$yres7Pn@7|!Loy9hAjD;}VFH1V0<>;*KpQGQ)&uygun`qXa8)FQ5h&P?*ijME;eR{9Ef>2V_gfl&WqW`Tu`F>Lj|HYj*Jdb@8|8B<r%q>bZZ&H^x~9dlEKy$RyknCIoS+^~9~Nv2Fu+i`Ai&gma*~ew<dNxPU0tPtwAOp_;EU3!$-agTX~|wjcmLWs(6ob19V{bJNm(?0R!c|9DBOk-*>#!N)xo)$eb6`}Nt^531X;{ucLM`3YTKoq4;w`hNK-WgBkg*kZQHhO+t1t9x9x3uWXJd3w@JxVplA4fT;+C)rGy|(R^OAf2wTrzqWd9&qAx0+-^mpBCy%RgLUlYuq7{AfY>{i~Ej2VKIr+w<9k;l$OOt%CnmlOc`?bS4`AaH&#BLcS6F5ISL>Oukc#)TZeQ&p5l-rvS5K{f?`qF#hwucD+rT2sDTNF7wuo2f<+q>lK*`rIT-k9yM<U7<z9M}+~--8PIb?3Fc>R8f7N8{SgWTI6U+F9-Bj)XnxK(9wUhG80##9?tJqZ(D+cr**bLDOMEx)J(d%VkBIqZXFyq?aSbxp*r%`;a3@jQmsQ)?re`!p(?XWlQ((sN8}oxF7|8XA_o%2sf^`q(DR;--~2(jQ(+?yF274VMO}-NMe+T!`T-t37`)Sh|VR|vUf&A(jWV;2i(uUA?FyQTZeIFjFEQtszZ7DZ^2itHlgZ2J&Z*D2qizC*mnZgC6Ly3m++nk<Bs0jyElC1oVyD$sSOxEpZE;><@?V((OpHs%fE<&31aZ4@10+;03$-kt{(qcIyAMl8oKj?jb#P2oEJ@fLp5^0zEqMBq6$h%TKjOC&PBA}y1$FY-MB#b{rmZF++G~!aHRgOTZKQdpoO>mGsKNaTKWGDUq|fU`y_qRI?<w_xq0jW1IPSOZVC~=EcvB`M)1jMlo}$!sgu;BU)_?+$Zy4$=)k@A!na&yN9Vxx)%^LjU1m2`C90y(pE`i}Br3Nj0isG;r})L^0Z?=5UY9JCz47an?48P2)>dU5`X;`S`uJ#lht{L(Frn6?{5u&ILZg`4?rx+_3Z<A(B1O=Ipl6YZGkYi57`OW>c2N>UnS7c&({n&ElvJ4*juS|wjKbl%*eR9zCJCk0)JD}m;?()X?g{(l2M^GO%<17!xTGuEpn@0Bg>ii@*fk|Cly@JbSR`#c{FRKvMJ5WlssSPn!N4%=Goc8Iu&CONV%_$7or5CBR!58IQ?*-9<Gs%YSQ+F?4eb*J=!nc6<3iuEu1_$MsdTdC66FH%<vGU6dcJ`;0C1C?gQEk2--#PIsh)(JO@;AxKigGFsE)Hj;g?`+=8vqCAS}T_GulF!o^DGbk#?XJjZ9)=T4?#%0RhXWC!`+@ELA&tVO+2?R5@9lc=&#h^B*BM$2kgP{3=?L!%>H>|D^NF*S`*Zxz(ja`C<{9K5?-4VBv4VLE`7P*bf#CgkS9T<`^aRdeRoh*ZA%j<ufbq&!v2ybruc8;^P0DpN~4la`n9_C-H;qJdr5PJVQPWbE9Tdg~Y7z7^#rx)~I5a#Q3Vzth`si>7qi!0@Y<LcRP`*oS~|yL|TV)1O#(102CG?5QyX9csLvmvlvkO0rcR;5|f;WmqpHDGAS;F0Sz+@SYUtw7$6u7Gz0+oq@&Ad4^hZO-|yylWiq>G@^96}rX+2l94EAsyj&@2@rt7tOMJ0sjvcib#Oh(}usS|b-K8w`XQ57&L5~-kG(>lCsFO(G75SZQK?Ivwpz@!ym&=MwoG2cne(3K5Uu!h^WW+q9qYun^M%(K@+pxHC(1Ps2pD}?;+Cc>c?`cwHTtZ194E8qu%AOjV4PG!$98Pud7qKi<7KKbfwlNJlK}iTO-~>PnZtcW9Aw>sOQez#C%ItLPIGS40dvpo-o~hFP*Fd0XL8z*!<Lm)FrO){~<vpfE-Q0|@Hfx*q&a6yYwO5#ay>DoVArITp+8~uPqf~<Ls=~C><1X8j)b6ppS!Sazq@k$~B0@@FqQe)_Qt~3<={k{Q?J&<o-bguLci_Iv;Ew)X+7{4(0kj>N=XbPs>GL%>IdlvOw9@W$>gMlrUL&r#dX#6DSbvFLjjRxX)MmW6WQ=F)2Qlc;3SCbvYOY=ofKvm$+CSt-6Ezy+3WTeE@PMfeTRzJY!dS=2ZJgD=L2KqzL+&gi8InV&jB=F<I9n%bk1Pw#!M5T8)kULf7*)d$A!+>-5j*F;98oCUL`7tDR+gRcZdWgKAH42rS7@%|myktECl%bcelmT2e*_serrJOyM@)cX+mS;-KDS7EkIQ?Spngzw8lLgr0JY1j;h>IJaKL<yjd85)O!B(c5j{u__l?5+$I*%gLnZhzoIGLDPA2Mec#2?74pRF`(l8Wq^p66`c?S7QK8BwPSvs7t%~g4yuI7ah%qBR~kh;%paFT=s{oF|bnW8>dNA{cK>X%U9t=K6nL+!~t+#BXHwmq-_F>w`*r9eZvFUA=HN_sgZPGj=_IKf2e_rpKB)M`{W<OVGu0V&J@y3IT8-LHtHWmO;>K)yl)r0_M2I+n>h??u_%OUbrn1n4n6ELutb$0+xsI6l{^C>Vg3k(7=aL%TxVjgNJuis>A88PaT6B(^9HjHbMv7VmU61nH&m^~wX>lb@*2n(^VW;9Xqg?szIVbr;y1Ar(=Ca9tmw+1NFmtNHo&g3S!qw-fi17hL4FW?aF!<%1Gnw#Xp5J%N*!LV<|bM7Cj_tHiFu?uF^Xrl?*a0m}0Bj8BrcX>lpDG3uGSgG0?W+v1$OH=aUno}rQcSR1Gd&a?yrK>7mc+GtAWPmQcWHDGFhPLyb*ogzo2<em{87%JG0a+CWg@X5YCb+%$;LR|YaCRJ#dsCu0Nz9eF8hzcYfmL%MadR~l-OQ-iP&0Khr9kSJAWg(P$samalXiIbGVmuyN(s~1lDoZ@(9V(olq4U?(L%XiDJ_qu8Scvk9*b1h(O1U6UHbpba2$|FyFKN#!OdnFh9x1Hgy&BJi0tUYdzwQv!x9%0}LTUHR#YB>xf!YTMV_6RT78+mh_;W|-(0Q=jooJ1TXPdunXf4{Mmo+>D2QvAE*tHsZ%c-pChjC<EhzQ~%i#b1u4)^d$ta~AgZl4fooyf3xACfvB4`R5Hsvkm9i!_w8p2ZbEVlB(YVk)9#EHocrXomUMy^9Y|YC^oZHvmC?@w>Zpiu-OT-W9X_lCJNLLfM-CFq7?4xw?#e$M#T?eIhn%L{myDJCVF5R5C9Wq3J1Qa`@CZm)tK6Sj%iSJE#P*c6scm@emaYgA6r}+1MvA$TLBb16C7NlH6iOa4NaDEjx98wU+26yxor#ROX{xDdqHw!pWa<TZl%Rq4Z8~0Ud7h^M3nKRF_`7D0c1{G!qNKp7J4o&*&Bt(dr7d(OBYc>DKU;!CO^l1k?E%M?>3(_SA(!OX~kIfJW=I;eKvd2WRd_3?@GZ32{d3+$mg4W{L5)wLc*an=2}4*`2;fRda9PQmQ&@sriPos?lRyR8Jc}JBybZMoNV+emsg<gl8}Q59aO!a$1pMtq)25YHE+w6vir%YY~K4v7P#k3BHlBTr^7|MNyjm94zg);jdxZ=+Ukzq)QPK3>JHmLjlK`4EDkchJNUBG#-qU?cC1pNJ<G{oy|&$@crpB6SIfnJ;=ij$wLQNzCkJw3mlP&>DT`&*-H+q@Cp+Pb4F<Fr(q|VW;ur<c9%?e-ogH{sg&1M-^-u$@Jk$*CgU-XW>HIq*YNkyF<*VxKXA%kP5VhQX!v$O^d#$C$FBx!G{Dg*gpE*2z@qqUyP@B~^3s6-b*RCl`83;1NBI(zU@BRK6G1Fdj#}O`An2|{bYZ&EcqOYD5=F>iMKQdN{|Ct`DaqSk;RSY5fJRn|FvW%+V3!g;AUoZT<mKz@ywwENJ3yZ4YN3Mfa`p+jR-i{7Uub|V+=?TTf$;Ya>aSQ}uTh!facyb$STx80DhwE~uydJFc2dlT9awZQFX3%m5cGwK3x$i(-`zel%<7)ggo+=PG`@*Moz>sG+;Omzn4Zv~Js`PN{M<r<P|aRYzNvQtLC?D)`RUdJ(D(zNaGyb2VAH6Oa)8}27eH)^(@pLB-iB~Og4X)w6e$%2O#JpXu(CeRFYL22JZ99PpS3&rwx6cAiY`WbPakXahjJ<Ry=q>noS~HG?0W0Htnv^6g%PtmRId)D&EDr&TI)z>z5gZ`0Nu@bSP|{A>?XU-iyvZMkQ;W!QoXo3DbhFJ61B(~J=(8$ijc}!3cPI+g-puK8@yRoB0|`JSj3vie(_9I08fL!*Y;@J*#nhw*=K)irU#KN1Iq$ZJKYYmUrA`h^i7_fFCrJiS&HO@PGR(|lQrp>=-@6ofDe^&w!Lu>sg96j16X|OhAdLQPHQasj7zx@JjP@%|0n<!n#dVIPB+=(%*UCr9btD5RIg$nfV#*nZb4E0a#tCYu=|;z=})<4u(FxvcXvobht)gW*p&sx!Qaqb2~lZf0IM}6k-EMFokOm4eWyWKov*FN*NF;l6(+FwNCk-%rsSK04N=Jc;-?@d`99}Klhc;QqkkW&0imy(S~s2Bvh7w~$f}eb_jd)eo27kD3ZjyubWO(UgYkLc(QcwebcbIHsDz;tuw3%5g3ct(iA6QGZd&6I=;?nonb$IplA+(|nMMxoizopXfsI^$IP3y4ACjiszx=*u-aIQivG#$g?TMo`sDljGFE#lGwwtz=ZD|6L2s1BgG{o?qWDIfgwMmca?U-$2#uFXdq{wt1-Ml6lrjMG}$J%PZA~CTM%244oRpuwoV-n0R>iSuZu(|l!fICmk?aa0+LNq3zkoBdSpF}I+4o<B-G=CYw)R>h1wXy7tu_<+c(a%GHwuB3;aQWuP#NwgF`bRmMj^<>YKF{bXJ)Z=05IG#|V+Q1ApkgnFmFi1o(|Lba)$_6>d<#XhyqCm^6OW1N{4cPVf}NC>$)hWXC-?*E3g_C|nBY0rlt_?EF}3I6CD<!T#Zj^o{M%xKVB!ZBLe|}x4ia9;xx!OoPsc~s`8B=DIdZ?ZLId!Umb;wAc=YWd<+BIUg;|Ssi*bJ_(;)Su(B$e!Xv~e<b?IskfTXYH;z0&xLn3P8SJz)9#BiUr#pYdkw94k?bf>^n(w)`ocEajZxn~rG?_fR*GVt-ARekd#!YJ4D;ZH!lEmY3tB&d$&)tzrJb@zW4k+J`&DpjRZ#dHa?{L)s}NGk!V*(TZt-dy1{rE!SOjHOzVbLBh9A)W*U->S>))LgasfIS@od5QVS4DOBk1CV@EGd9aL_*8m^<uf&)m?WSD@n%Pc+*JFejP|HZtSRCXxIr(I=}<{SV)NPir4%ywo6PD!qG9Bp{@1b4RI{PLi@s|~KkvB^zQ;gut#J5BVrj5CuBPyvP{(3)lr%n0{AegU99fGycF2fh1=amnT6Y(O^0cI1s(m8wj7Q5Jpj;Z;9Yl*h%WKfF8y`bn-_x;3V#f^gC^ORSm-~v9%&v%GLr(u9K)^~Fp3TU`dxM_soH!BOElA=C!uhh2GTLOGf+_F3N5Q#M9)t<{4Tk$pOkNyo)wuhFS2F>S$vIVE%z(Tz;6-FH>n~$*!S}s=`hfH6Y1L2;XYtw}*g67oPYF>Y)URrO)i<-u%M#TrvJ638Of<db-^$^;gnoD;)5^7M$Mhj`^Ie!638ToeS^7kw24$5iE>s1O2GIYpqk#ZkR5_u!kdKt@>M12POL~rLoi{HW;Y$h3=Lmk?7H*jN_a>Dr!;S}#%9y$Zwg$A{FUc{k1sc}?bt(hJopl}-eq{pr!$8mZ9DOk~H@iUzvp=Sc9JVei1AI;n>WW4PTpqlPcHtPHlNDN|JsqwQZY6Q?HXdDK;=b;0LLSXStE0JGATl|CpW738e1J27aJM;mjHv|M)GKI+7#8UfTMx>H;uT2mA1Vx++|Pz{G>BTs2$@%E4H|Xom0Gteq-~K@Xu^J0tC<pyCI$>)j?>-ArAm=NV4S;h)^n*Y5{Q=4UzN&W5dp);zYP_tE0>YnE9l>~tb!e8i6S)lIxqh-35^`9s1sWjO{;UJSHtEhH7N9v)e4YSe}A0ArIU`#sEEp1*3w2>K-7u6gy)C?Gl_QB^I_`)b^YC-0_Y29LU!0KiHHn=yw6N2y3*dNB_G-k<iX|}a5EdXXhxXoOgdr1S?F`WB04XAPM)XJ8DIQw4YCz=4w9QZTbsmUxf)&2J05A*8^^$~t9LPzztBt;)AJ!AZ~!*OyQqXgfa*~lM=Bj3fuym?pepGfdDpE(1X7*nXH<*(-3y8f$faUQ>;#uFlovY%tXRC%2WYVrgcbtQ`$p$ZKl{maFQ)E{p1B{eQHD-W?c&ms{rVKU6~oaiPHojBNIMguoK34FVi8f?U)Md;Q0NgR{ckes9bENcE-N_#d@gt`SD?x5p(HQ~<x<i0b?9=tM7>ro&&!MV$f4OYTwgn0UXJ<I6H0+P(7u!7vZ}~V0g725FN@&~)$x)T9ey}4uC)$08!fW1>M3yE0Y*-Zq`jdnFw+fqIvMN>HGSuu$n&j!<OpU+uM0*)KO!K%PYH>l+~M(ilFfmA(q-vD#YG&U9g5C8Kvk=D+z;@U`^ZfqB9=U!nh5sN*I}*+Kyo%p;u57=MGf>4qQ6PeuN65AW<RpA2?O)Tk>?EaZjind?ip{lLcu#^b~yEABdA1k0C(N0+t~ET>8@~={>7&qWIqdhRJ3g%HV0|O1i-Rz#SEGUPbAUPGqcA;@O7@Uc$oBcp^D^LfgZt$n=mE;bfva|_|!X$pgl5?^ArwWHIkT%*z-yYp9cO;lHGIDgYI)cY=F<7Aet8J+6~l$E#v%31?bn7LwG+dH>V;STMM$}C`!Uwvm`XnXg0;ej&d=(O%I^Y%lur5B%hulpG&Ud%QgNZ(H@5oLQtN#oKH6Bs0rfxsp}bSPyH@}qz?lMLdOUeBEwc~J(Ge6VCIl;+Nu6-x!6j%iCEdTbPoW_!H$ZBU_+YMzcx2v-vA8sEP*rp09<I7*dOn56VqG|yH5gePqN%!Ft9u0qFt|1oCJr|9iF_9==5%u>4m?N6*vWvl}(h%_!N!7=8fHLpp-cfL7>Sb;e`wEdA$@}5)89M5Wv_xPnA={C~jk^>k&B)C<z~PZv}8yXR8Z8B!vm4mrQ6FS~oPeldV!-O%AUUzvRW}8<9MLY=(i2S1ES9x1|oFCh~5}c+MF&9bZJZWi_m*1!|+P5{FSn=p59jxCKrQ-i8R@e<6s|K~^SoeIQtvji~U~V(BobFeh$4sg+K&gsYu2{x1|(iEU`@fNzs(J{Gn33*c-EeO&ld<Dl|)4nZol1S5%iJgU!w^!F8LzU+bp&&f6n%_=!3(#*};A{DoRXG^#<gVXw^!#0`80Ei$Fk6?<U=37Gv7i;bS3Xahii4+iog5%&}9wKEk+!!K6Y}FLb!h%j>C{H^}Z#$NcK8Y_={z%>{uymt9L`HR8M6HpK9AhY!@P!XH>IVER9j9c%y|xhegd0Q9P6)3@lYDN&qE3p0+9T~Y#We`y5>};AMY#2M7`(P`g9hFlhMSBjd3+AlGHf!%F`JU}8REz=>lNMF5h7`Qs!&<}4!mnDbnL*QgS;IWf|nWOmpVC@#<7spfT*ZZ297w$%YFEYz6mt^D+Iob3d3;jS`edZ4}b#!?GPy-x?Hqqq0j{_w-U(lO&29_czT61;%ocz!l<h!BQOH7Q<oabd%VDFzgka@pn#Ctks%mf0gVXA!hoG9lSEBQMrT&W{lMhPa*C9~K$jDzS!gjsjMrG0x-n9CaR9BjX97PSD{1o5`dy888X$<vl%3l4l3Vzv5w;cH4T51KHmyVUpAVvl((m9k8Jur;%VkHOD=P1am7y~-U2m{>t(s{0E@&18nc-P>eM-y0VqKUcJBicYr&nc{=O}d~r;gxvwB7_tL-%x&jQrVeH(LI-DjdiQHT0@9jS>Z$^m>C&tZ|a!SaJ2i&CLziw7iFFtImf?UQ=M%YpB`WXEFz^;2l}IARg|SfJY6qd04McEp$Vp{$UNkP<z9O=2$>MVechC0lr~KGOvoOw4FG%y8SzgU$Y0U9TMTp%+lsYSddZVBzuKgnh`*ClXF80b<%w6*Gum*O%mppAwB9_-KWXjJgv7dm^#++=Rw6Iv<D~mk7Jx5T-)^f4vSB3KpW+6e_n$AQWI%2L5B`5qyBg2Q~4Nabo|agSf!sO0P><aZ`@xfz2hVg;UgYG(o0K0NtB9q#ucWNzH_Vm#k+Mgl4#5%fUujK9B@25AycRAI8Fe^0tcA}ywf{Q{9(2HW&Q|Q8;BenK~bANRexC0ZZMUrzTd1Y>$0LnIlfNienu}uau36GyU`p<A4w21Y4HO9UY2nJ+>GomTxdY!{7XtEnafv1qQ%{pYFAr}86m1LXIrBklF7hRqO8io;_+e8xA@!9vlEd>P<VbO@1cHQ!uH*}=7Av$8Gc;#STqVaO0CzU3Faz-j99%Ni%(f0x24lNuHNSvlExekR7=>e7yzh-dg)l&s$NIgVI!z9&u}P*Z_vjPiKBb1OA%LnU$|nBKxA<hg>Vq4vbu(>FBn}wS)CY7!Zr}qbwP9fQ49dkO1$cV8Th^_1#}3<5eA!h<MG@E+6}Sa1$ejRxf@vbd5RI|Td}+}_Tjm2+hYnS3hN$dJ8w2_G*3dOXDk-dV;+pgP9BSTi=<pkm>7js#1L6Do4d#KBT9)l3rME96lC<&8%4L^hXI9XLA{PxXt{=NCdPpN2B9&=P*gf+R5u@YX>hY|=8fxac(moth^xu=D;GZmS%y_EH1*rT%_ggULCFOaBc}J+L>?be8NP1wMsjNf1-p9RV(N3ae0oK5r_e~*F_dw!f1t`p;(aU5(qDR-Q#K{1!j509^<C%r?oueh8};)yR<&B@yawU7CLABmexjC|u9PViBNys{nIo+J17&%!S^mDlF?$4+;|kcloza|kWKWn(MnV_LM|A=60)3i3CKq-)WGD3k8p|P)K@&*@Cl`u&qEy+y3zh^X6OA*OTm|~5<Nd~Ic;E10l4AI=V({mqAJ_+h_p91jcRS?=3t_$L?aEF6w38P?7|f`i#J@)HC+`}yx3W1<co&%L12VU1@-TIh90|f|FB0Y#{B7Oc((F!%qY8B;zrC3hI&ZLg;(TfoZ?Kf5$sm7ZEYi<bY%5`P;XquMZv|g0biybkK+Eq<Nm{ej2&x>~R+=E%T2rfzz8dt=94qTb8FqBFLt<h=?FKH=Nf@@6_X^R>Q+{#FO@mskb6t-n0Mw3}LOQG%YF^k%;hp#BW@ESB0x;#xvZZRCar$lvNsa#YJ91#d1Hmu8Zu@ul#E+e1GhG|ycbYvO0C>YxY=K4iifNMh47&vj#oAWko<LLqHt&IB314Nt6})%ElILrD<f`zb>O%(MD*bl|htZ+!WVdtRwL0B!7T%)gZV2{ns~F*K3()z^$V(Lq2Nz2$y&PEXRw~DGMMDkAzk5}v|7vEZ+(@_oA$G{7bT=t=y0#MT>O~%=)TLrd2x^i#+12X{as9xtq*GHlcBl?OwAH~Om%FDN-K+zcOPijmZIjn(v+;#X1NIeF^VE26mV$YZ=1f?4B(%9Hm85G}bx;ptX;MxcSTMPtTx1vjxYO&LPl#4m7PVlWQn#y9S*+fwqQ>O`;>iq~E&ZEk{hUhIoel7K9tY~FUk@Z>pMwZ_c)XJk@jCLnGd@QrU~Vsnx;p?7>+7%7glT1(hPyo;Yv2P+)tLvXXUhv??kJ{W5?TT&%+luL*ft<F0=aCwfUfRerb~cZr@vmO!@RK7vQsYF(dW=_P1Nt}mdyign*@?lVy2<AOXDg%We!8f<@}2_CPRlbz>)Jt)RO7TloL+EKK%A(YU9gPw>r<sjy7MGX?A9_3}3g2MtNio>HCFAAnI94(8_UM`fk#!p~AmfAU`??Sq4<tc_0XvC_KfSoYVkc{zU1>9X!l7?(bCcP7HBF>lG>7p6}SOb+YbMG;)GWB>yFmaC)gagP4AX<+J130{uA(0wC(@Y~_s6VvBf_%|S8PLxJ*RO@UXj6q>fFlwDvr&gputm^)}I#-A>fNeB~lqDioTZUOk<rDJoajl;eM9qQE72-sXEF<@JRoAeO3S3&ERviq-M1=Gy?<Fb|E8}FILY{%ge>3T^mr{2e=;(w&K!9x43*rZTl+)l3W=aTyq8LcDKHn%|oxy{hu+Z4zx4^m+mri0(M<(ExkfQlskYF--{6k>OYh64FzD7n_E0kOM!FvG?M@fRcPJg1&w*tF;V9M#^8ICt>P+zkhQ{hy`Iv1@L(#M%L6%^pcv!1X5Ee<F_Oh%1YMY?bv1YkH^76Ht$MfNGXX<H<OT)^<<%kVEI`bku%|;r2SvHo19*&*U66G(p}dqqka`j2Q{Lbc<nq%jAs%cnH77Mq`!RbhopGiRF~Q*u7&hmRNC4_l<tmaIi#TjCL#`Yrh`|uwiN6{135kT{)8=D~*%JM6-VOsL(HZ(4>uYXGi<zlU^NVrDwSTLx$pd{4`P;CQSi_0gto-BWv40e|i0B2(kmTl5i@n43a)oGzkmzk=wD6`quStY{qE$jM0H-(gd=@Wj)w|Ei+tu@2R~e>d;chIX5N`+UJL(^KQ*2%Qc~moVR**d`p=h8bayta9#dKQ;@Lap@91e9dA7bZ5P!^Fz=(Qjaw|EW|4oxZ`RUUP<24Mh24FE)$D`X@;O7eD$FMDlEZl$TC!|Psbv}nMl1v6McaUEAYZ)2<n}s@%!qgS(H3A@5!wCiT^V(QfF~so%SPVRazgkumcTj3p|B)@OC@iJC>14R2$56fqe^Tz<a9_B7rH07i&#g(J@zqqPCZ$r^vV_5kcq6kTGN#b1xs+XR3;M#C6mPH=ee2OS2<V}@?GC21mvB$w8u+OQ0D_(KI<zS0aBN1MKQosY6Q?&^VucqSNn732=2J-m8;xI2k?z1wV;?^prk{x5VH`{ci<(R%x(aR>ELJ%WyKNTUu;ZHb<NV)AS$pAA3SSH;BmG}fGz3i&2*p_3`kME5l4h(rmP3racCtg;|T1~DW=Vw%oNzyiCv^@vmN>@>(v?uENWKii0EcO{kXf$G;?#00<1xN+y56v1}zDK;a6RbnOH7Py2kE)qVO<Ik*z7cb^lJLMJ8ynd23kIY|b+?hos~I!z60(=bo&@mQ8Z#Y^*yFC&~peGi@oT*}FZg9~f#92w~eGj(~Y)G9!m5?^v0-4eE_{oRXR<#m!YpZDG(xVfb!(6;2GtiGmq$W?MLg+bqPO?l*RdQ^e>iG<O8v<8APxcebKwARI#sIPMQ(PLo%p;6%mY1;hIeL@^A4zdy`Rj_DHbIA=l7ZR_I+Q4fVH^Qxi-*kR-46Ha^tLKIzw-_%ZRoMWm=`l0f6B%o54373Oh91>>%HB1w&FROe*IP~&8Ak7mGEu4DZ@BQ&9QI=AD*ja;gqF#a2=T@BX41%(2GvxrTnB=$01B9%kN}Yrq-XIM=?w=qyyYI=oV;MEb0MfaiqDicA-#7)Hk$o8+UV8KqvL{N%tbdUQltq-(a-E?Ze(ba5N)XuuDRMvyi!D#P7W;%#FpKGAmYd{n&jAuf8hHj{V}5XlDESM5Et{+PHZCsC#A#-mA4P8o8B6Kvp(Db=i0Por+<|A*&aP_;)4Gu!BOWWVWnIxVO+|e!fhZ1km66Fl?o=N|lR#&PCJzDO4;jT+3%}H4hId)D6U158j{Ubn9mFXTE^Kd&>S{>5D~e}=Y$42pTAdQW88|%Yh%95oh%qgjUwvgP^A^*tGoS#(JF_p_V=-O*(*G(Uw1-rvU~;L>q(d&Xkx|Hqa}k`$#aizycv}?I77e`G)g$FP3|le}i4|B@qrhg06WCa;p^e1(d~F>ShB;eXgBKtl<OK!pL>#t-wtukH@t>#_6>l}3o8BQT$uxDd*2`ylcg-xmMOJrE`9~5<hymu7-Jo&~c|8l=BB9wMi%ZS{#(dMQLdm>{k%)hh>=KJy=vf^-z8npDu=f`}V`USz>{#0{5b`XfH6Gx{4<4WhIYbe7hyw=zudk)`AGGQX(9K4_e)1tM&uxUJw$If?uz@+u^MHq>R!W<Cl2stYnEPSw-h<Tctb{`_RaicfH}9Oh{7yqBfSw}0oWyCGY-#+&#<>0rBmp)84P08b<jnoz5F9`qASn}wv<ff8O@&j*me_rxOsch#p|Y|+4uR@?9vn{dp`b|k{0ki_0MsfFW<V2&2;9M|>oHuECI5eSA~~s?2bW1JG+E4u^=HL`<AP=581|uG*$a@n6U1kt8iI~u^q+>gfOrHeeR{XLM-LtJU}~`fvy*^|jl3DYGEB8V97(9D>C}j(XqRp?3|q$q`E=yipOi3X91rie%nNGkT%su;JSy89<~ZvFq@G}VmH9-CT1ui_s+>ULT5DIZ;rHbodr6_IVMnU|cTv3O#EutO`!8=}4b_@D7EzIkjHVgTm(EROTs?iP-)Oy8<#oE9%PAATz0VD_L2^pYjxBFZMkRKiiP@u1T8Oe2sH@qRvw(<2A?ouKHq@y4oo$u`&njKq;|L*Fhe$WB)3m)b9a{g$ORL`QzQiJN9xL=ZGW`U@QCopD3)k!ejuT+Yf_gvSrutr%NtmZi2r3s9mC+0E?jpr%uaq$dKGRznfs>41oL_Oi>L&sej)Os1-RhFYP*b+gvb=8g0SQAtNk$9XG(Zw;R04=0<ew~EXD<C5$Md3MZw@Aig{8%4_9s^PGSn(l+9eYiW)!PJ?i%ab^}|EJ0=uTq+&=E3!VP%aAwg%U&HYRk2ng?#=3O-5ul{OEzZei63P%?)cz_)j$4Jd4A-~QssphcZvm{o08?57_MJlCW(A5hV_AKolq(Y)4N;DBaeZ!JR|Nh8J)47SHC8SldS%HYuK76Bpb_Oj8qXmTn*d6b9;yHBmwKl2#&n7vMEeMN|^IYrwO)aqjMN%l%FA!udO7kHu9d-7J+De^OEFg&4mGYwLlU9V%sYXn~H^zaheiknFg?!I9RHfc6kX8lkHyOjo1#7n}%y2wVMK=UYf{>mx9^Vb0Q>wux9M1tq;UjJEVMlU^Y=S93@QxJB(EI{PIA;mYikz4h)Pg_Ie6s1bcAtwiP!d$8)p3;O=&lRAjFB1T9_q*FMUtozIWTS;8EINLUT~wJ6miyzw&MoLo9g%sdaCwb0$qgwr_-w>q_hHTtZLGnE@i?3mb$I3Nrw;LPWHe7S>bd+F>=@KWDrOwnEf3f9H;4KL25eZlY+7_VQ1n}B-kG#sKXGP6(^b+5sK`J)C!Ol<I*M*5CRUk>H$r;f&K?dDx}C`1G|Iv>X^_n*DpWtGQ5}V+fg4Qx^W6OgW@GYhwuI=0vsi~%N8B5(d&v5_AQTA-QVuTaew5b+iUXQNkx_IIvXt%vKiF${3I@{;Aq#8+%0jJmB9SlR>T2Ejx&60FOvX_l^dOl{Y5Qn#a1rF2@TSxIe-yFi28LW`G-k}*`%=Wxs;!#?I^T?P`H^wxTkO1K>*Pjm+^j3b<sXUbNqxKu&+ol`t4xmV(}dWJw^?P`0lBv+7#Y&nji+n5C*JTwNd2_XKkOaRr$C0gp|i|ywQS5MmOpArF0i8L|uhK4;I4e4pj#JHw!{mRFp9~?dt8BNJL_W#bNJJ^s^x?=r@*auin}KkjvY6V^_Kz-0+hB^<>2}#p<0=J4|}XU&arP?dt@b&Rn<5R+6oyXC`-Ep$(K~B-PCDUA<UCle`TT2ue)H>|Qy^hAz`+>m5^|-rY5xhIrrhG?7{G4S@Wc*p-0A%nd>^fIjweJ;}Ru$pNx1#nWIWyXTT58S|%!Ap`R6urFF#)5woyC@$*>G(T4{v+<>5q6N2#R1RE_;%7${#*0h^zzmG+a1(3<!m_T0;s~hZ!N!|3)3xWUl9NGrE5=?x0qJuh@(bX$p`0D~#39{w!S71LQ`PCwU0`E^h2h(Oh+}C0P3!FFN&)bK1M1=F@)wONU;~x5A|34#c0C#y^5es>NM=G{X5sUskT>g%A+dUp6gZ+ZA8A;!Cq4i!TuDA)K%<bg^#<YWa~1)`yn4+equVSkLCtHYs|Zm~x>c`de1yV}8-`|kTZFP5U`I$cyOwP9{A{?#aHuQIxq9B@zt{X?WkZoeY)Mpzq!Wv$zOIQ>?u6dnTchSsw&c&!>+@%PRr)=;XGiR429Yv%{II-nSUD1M&N($6$<r&GGE>|dmJ<zc?l;XcnH<wKqszFYdm)<cgI^0aki66bEqZy;B4`<mM%ZBH<>8LQ#en}?jn++}N+O=*lCYw6KMgM+<d`uiGF8WdC!*XrzHGU)*+R=(!*a-xjDEleymS3VVVXoSBrhbB=}5P)>FBV#GU`^B5=a<JV8Om_gxIg{X5id(h!tNZBf=XP8;927?;qY4xFa3rN`0~Lubi4%lQfax);s{T3xSjwd1Sruj-OI`F7U{!=c`Gx1?~Z>CDyub6qzf^MBr%;4=2$Q4$Ez!hb%-0g;XZUxUIN^KxR~-L1Q@((G7qQkZG8#Gs}XA2sGdugVyjrwC*LExrH%t)PhhdNlIFw>DuEyuWMpUB6*b%K8KHSgG1JgTN^r<GQv>$6RlA79t%hCo%GgV_k?Ys^m9-#GjG`NyPfadsP8KSc`_S2!Lsp4)w0vJ(v)nU4f=OwNHUtf&r_ycTMJzmu_JO4Zp8{>pZ^0FeMmu%LU7!$?xPJy8eM#sa5iFWmS8^ExF?!Ez;C4jff%Z!Aacs$ELD&7DtAl5T^0~&8D1x(rBi5KUO-vV43)5MT|wj4k}cPqGe=Ak&TKJ812|R;qXcQ^c2sYoDV%j36?U`(5?ST70+_DEMq@BGXM8N5J#(2}0LcZZDm8uEL&V8t*ytbB4vJh7CU!FC-`+Lc0nvwBBRptwa^0E6*cq9!K9QQCN-1NRvSJV!`@D(Ri)gY>s8vFjV1W;e<(p!_ifQMHx)n(jx}Vd@$5_gYNQ6YMuS4TI_Rwf%_g&&2&2c|T^F72W!GiZ&dpKJ1<e1R{Bj!K9pihs2=&Yi>&kt4XxD5lPbZw>{d|UiZuR7ptR`3fiN~LW6p$~f&c)f8;Q*a*91L5}H_vA7!i(n2!td-tG9x*tNGiNM0P(rSxH2%P2ZXV${L4g@uaFEMCQdk#NE#qlr@>ojdayPmhf&+ID6Czn#PHTW*u=W*tVumfTE||`K8^0dkQ^1cYD68huGj-4s3eW`NAu7z%Gx14P<I@!N7%uHH<dZ7l?rr!GTGOA8^9lhvB8p;XL_`+qTeQ4Mmhc5ah5gMDpR^1(C-J;TurN9wZPCRj=Iq(i4O8)bwI53Y_@gO%y9u)=K^&YhKxHVes0zFx31ES1)@jKa(hX|3YewTL(2S9&PL_VyvDC1)T0lA5%fzQYBh+~Ni`}&vTF)3*6jy0G9qP|puyEnQ@!vlW;0zp_y!p0Q(|40Fbq8(fy3xMf`yu-K3a(xnPFTW69#V#h*Wtjzyjm_i)aucaYWTh8hM-#~5e|*oN*0|fWu5pdcyz&Ufdmge^{nbOuq|bsg-YKfj-yxO8X6?pDebrG>^h$j-5Vo_n}@{mMgqs4NT^qfR;IKKjPtm%SaNg5q@-UcZ^J|e@`X;=9$pi2Ydlbj#3;C_bVUlcsfU`mb7Gf@PcbX(gtDiuEEK}VR6ld@@tIvctK&57@kRIl65b0LGvG{S#=^TFXkt;YYZ`B>DBO>VSW+Hg85K30h)NVW-|XYzDz~eo!EoUzK?H+6l5n@$t25zBM82}^^LUSK4jwEYVKf!!Yu7rW<->`uXjaiy9749d&iF4N`P?IMJhL#6bVkHYWUC}3*@K8hg0n$>R;KAe4Q<Odr}JX%<Se%rb%;R=!S$P)SbQl>q#u}4k|Lrs1@8!u9*Uu7#KptTcgJ6!>mr@zuwXQQ(UProVYREl9A8VmJHxl=ph2K%U{=I30>|w3m}Ly4d9O6$$$Fy%nTHUME4<M?hCSlnG2|(Y$gc~c69(0=y%{GQR8QI!IIEovQ>dpLzLatfi`0B{P&JohCo9PWrchlH(YPR;kCL^cDD&OPxJR~RWfxzro1Ux-)P@fRzX~DaThAUK$2urSfb^Ugt&cPH=7?2mWD9|l8dzv_;i;+W6$zBawVi5tP1#|Dp)ms4o5YyMSu@6@&Fq?9Z^p0(fo~AKt+L4dl85Y@3<Rhwc4?A)PMGyRSlmE@*D7seY$IYhRFPqny@04kTP?zwG~_CYFG=x`30Z^ucS;p@OlvItzN@4DG4VBw6uXp9CK2%)d7YrNYa`;x5aE7Z^AOT5ciC{d;m34n=5i&UHZ&tTFgn0@#jB7E_^_s$4TO=q3!z7S47%#*LmzjOgl(GD0Enb$9bx63NqOl~whJoKmoY3SjzrsZLJtg)VLZ5duq>l7H%VNr=2SqSR;IixgpoYFlUbv{Ah&}r;7fS6dUI~Z$?&QYhQc5DM_16by9y34tXh3f$+@+P(pkBX1T_Sae<<0x9BMI(t43$E+>#FM_2k!Ph7hgSzI;CQBC>cyGddyAG9FDJ$VS>02#XOO(xu22#PpVg=|kf-CXn1BUZcepD2LO3d0<v=C#~CQcGI9vAv@1mn}6+8Pg6HI$4h#rl-fd^zl<a0(u3K?CH+8R<btGs$XafuSk2i?@+LW*S%F-%Uf&v6$IecM9k3QpyBDM*gcTAtqKdUVjtME`ZQ8guLPeu`gMWDxyliJX%3WEQYO~hv6BBNhtZ%GJ4nUAAdEKTb$npTXw#g;~H60}+ovIMW7PDO!-;~GFD><Bb;FN@6y@jX}GM3|0Hra+<2r~hRcb&~hz6m_Lg(<M7`6Mp*_6B11bjk!JUEWo6<J|RYYQr`AGn7CL5NsQm_DU^L1g458xB60cB(}>R1>ZVo8`(8xF$-$skv@Zyxyu7qd@)H(25PnOo*-6<S<YWh1GOeGetffwm~wg|(_AKfm5fKH1$60+T5EvYHF5ecAd+(_3~&mU-LO@xnm~F{HD=R2a=)=o5lK-~Ht8~Ur7=%kq#PYty4>iF1{6#@Az+q(G*f(<RYXl))gv(l5|Pa-|9*%QkHy0gCX`b`<t~SofWR{3yPCFOE<lyX(LPj!no~jDOPfPEsDpRyXae-gt#yrZh6dY=B6^51MsEX|Sk=5>?PFQ+-_xyF24w()UFyMfD$z0j9aOlW?@S2hq!++kWv_Sf#^k3et&`H=m0)6ia0|ntR>&x|!@8;auy)^bq|6nPN{n|CJPI=J^m1yYVD#Wp4i#loNNtY{f6kjtCjWtCOYD(qa#KR;o^Gw@hp3(}OC~6CWjdCYJkDHgaAieeoLnUtt&dlPR7jP)dFbr*P7(*HAUsPrM)XsufGnayr{HFcf~${IaS+n$aWe*!E&ad9+u@+AZH<8#;}8j7GX6*?EN|H{S|?*aIBKJ6<uz@${)L$@X^l<byFCgeb8Q&QFT7@!V><w$4i`y+`_HqRpnY|6NB5D2krkC=7K785d5%ve(t;coJPyx_N_ysDNWrWXjn6(J|56LmAr-$ef*PmreGR1@$EMlbUf(yMsIEtmrHVV7{Knc3(d3{ZPvgx*V5xs6UxiloWY4X)cwNR^(jXXCFwO&QNxW(8Yp{^(eD5tlK(Y(37#6%at#ts@fW!P?Ai#+?^)nQb+%6&y@BOP?V*oC{i9I&r&_<0a3?VW&Y^(X@7HmUV4!59{wH*87Ww0dq0=x92_WE+p<4fP!dT96r!kK*b!*D%pP@D#mo99VUa6%b4<`DpoX$RbEqXpvj;pX$~IwuD$1mC6wEtTdOm*#Y?iyrXZdC_+TLUE1pJXFqZtluY$X&a`=o@7@Hnt*Iz!p65;edOtUN90ak5F}-&T1rUNpy2oi(!F40t}f9l_Z*-pA$&&S<52|urCQjWpL&(-dLbiRTd}~CM9c~<N3{W+-biQ#T!bPhsT=|O4OkW!Z#g0R=}KIM=~7>}etv2%Y!`yRT+egzB0HjnyT~w<S-)zj3gEuY%@45STm}Cv2JHY)Ear1+Q}XPwvsJvZfUCJ}c#N3`os?mbQ?Uot5lY5+=bc?U;&tlC70=l8F6bgJ5r`-yFFFn4LWTi(2%zQPZU>M2p$s{*La5$f8bX9v4P&CSYy&Ymd@dnZ+vra*>iw;sQHU|?pv#z0@y~$Sl)tBan^%6kuf-<xprCGCt<K&`Z!FkY$^=(+8sAiu-XjpdTW8gut$Pc3<i5x*yC8fkk(~x@1UAZ}nJj{@duq5dn5B|L8e0%#=LAdvq;7@RLu@I5gvs9VNqOwCLxg-<F3OP?K{Cwxlb}gmxj$<yxGt~HJ?wEul2+7aT3qC?$X4^zQTHv?FqsqrQ;1KV^xfGMN2i>)3dUGu(eRgff(Dd}`-I<vra?^v(h51_b`+&DV;wz$ZCSEfL7{R<f{OqN%(1m);4U!gkykc9aUh1k?}1hKX=SGTI`ClpaQpU#vZ9!k+Gs1EjqE(R)Zz&SVWjJ+xZEXdllZawbsF$hAqW#HPtYBhz{dum5Z<4kvU{UUOiz+LdTg0;KDrqJzdL(oBhzgPgL6K{l9FscL|kP$wwI05+~<pET*SW4puO%%Obu}2-9AT71Cd~_1_Oy`jx0Z20ENjbkzYd0Y3fb^#@+M|+N7Y~Plccm$P{^VzX(u&wpuG7nt}x$;UsSIRf|$haX;|6JczPxJhEqyqKuwe4YzDfI+VzKnblLKV9?PEy)6LHfwV2tW!z4>ec0Q=mM7-hV%x1-g|MhX8<@GfElI}|OiGhxFTL=*^(BK<rw3#0U3P|?)2BpGALJc?EBEOrgA1Fqa_PXu$hzDKc!<sPe-@x4HSmn%-+t&angp@QMQ24EKrtb$vAnKdfB~DnTlPjokVf>~2a#i6G68jIbypapqvQBZs~bjoGhy`GO8lEO1B4u<{oar6){+oaoe-0~p#$!>P<3%)4S&bB%>ViAD4#sBKXjN?Wo)e!zP(BO?>gW%VN)}4#kggWeKABysknjL)Y_`Sh%zbHpb-M-O6v=b&=(tt{*jk~BWyM*=sav)m!%zMm{Zxq2YIs4I#+1XZ`yEp+w`O(dPHpx)EE<^l<CG!r7(N;DACI&$Yu2A5?mr<v+A3NKIfrNHnNsnaZ9XODgA!pEoV%nf^2_Wd0m2NCc>zz`UxK$OWC_nHSP*ABG~W}o5D!7^CqKoc9Et+X6+P*3<XCuNy9)osbL0-B4udui1>g67r>C8+Agu+b4G4Pr=0@yjf-=tt=;zqMxAVy4?NE|THvgbO+_lMJhf>o7-0N_Iz-{`A11|9s2F(UOYZPJTz5YStY)h>r?R(6v8;8L0b)Zs*XgVRb-0_BFcp1Uu<S*vr-cP$Y;l&!sGh@e4y%^hX1TKV-$$x-H>j+)V^15@V)T*v-+}suO_dbDm@9#DS4C7Ka{d$=$UDo1ISzGjq=>S7Qo~Co^1};sCA_2xUZW~Aikd+ZO;@9~1r7PFE;u1LpLtXgqownu=TxJVk@Z#N<gY&=xnUovt2nVv-pODd0I^N13=`;DwSmHYFaOVPjUtsd6V3vc51mc&#kjsMIMyKREC9<zwbQspS;o~{%;MTOXNI4+-s>jB6_BAw!By-ET!C@GmG_9CEG(;vH(N;za(Sf*Ty1Wh-sJCi{?!xYktqf$WY6b5&t>gE<zJ?y9S_<YaGjbg<q({rsyU5OQ@nU^0^g)4%orO$sMP?Ncz7?>JNvDMX`p}ax3b_j2usK%#c@PN>|=DbHxm=EmkNr0Bzbv$-Z>)ufCcH*(-VIE>0}nMqOlC8s18*6iZmWy7EkitffLszPzat*UQpKg3yiyfq}V71OTxarEMPdzgr<MnL!;Xb+b)U~G4(+<#zCzP0if(}APe#G*<MwL$~P8Eke3~xVL#s;1HS_>M*`Kx)DJD+-Z#DU+0f?%g)IT^E9e?O%@Uw$U=)gf0E12oI7T4iB=(A#6zsV1hm9D%cOc;$O)Nn^*G>B?BCrahw#pl}>A(Gp0Mru-`~n#vseET7bfkBZBO#Nu#9M|q--{=}ie}-bJH4*oKS~$D_Hu1QF>zvdq{~)~Z3rWtWzzK8c7`CP=?`nl<KOu=lKT!TLWI!<0J%;ZSe9a!UOg1JiMG1<q**pK#B)CCJY`KLhX~1V$mtta)WM{H^WU_OS*Z#@w(jtup50)L+Nrhy5Uvs0w4$}2hC;mwEdpkrpX)t&l9eXt<++HA<&7QUvR&QvNf7d-hs+mxd>Q<ue8)dXEYBh7bB9GbCo(6m7$e;3@4z)yzM`Gu;Ym$?Vi;Z);SKo#9Gw<Ql>Hhh#02?Vxu|&56cZzv#fQKk`OXQT5&9~Lst-&uHrQ-wTJFXmMCl@fVt|#;14A*&oJZdtvXEBLyc*0bMW(F-d1wiodz~%{p-?3bc=RHN>9pY`<Qv7$H~)lz)}4TuLO{~aQ4)an=K7Bsn80lBMM$lRR06M~uE*{0?Ki>W8ohFu>2YEWP-y1js2W>!omAUDS?iQuSuC`)O`<F)JRNfWW-5jDFwk4$mDfa4U(dWV8477}XcM}{O%jMh2s9)QA|^8+@EbWj3OwA6QJ;;9az&(q$RD8UhYx!7H*(Qbs)Vucn>{SVaK9}(qSON-LDVe2ntP_ZQmnlD`M$tNztTdYtN_=R9j*8Ga72b+^pi4Y!w;)N>*qx=ExM3v6u7PBUQ_j5V>Cg7VeJGX^82E_Cj^GS&z^HH;c=M&5dCBW8#ggo>GgGLYZR`xeJl<$sGqhuaTw0ELBL#?AY!ZIg}V74i+I%nqDG3RFpG;jY)NSK>hk9eB~a{W!;s}L<@Lbt07b1Z6>Guc{kE&hZj-XAur0<bFYY^JZ!E1Eo$bl^#Uujczl}J%F(ghTGH{z{K$oq2V~NlpA63s!E$Ej@Vvm{>CSSdl*_L^l)A-7}Q&kLHDTS!>k994irQ~uay-4DJFLjW9PLbh?m0A{tks~Nh1)^6f`8Sxzch)x@JFaZr!IZV+nYy1kfyYPW?TYP=5S|ni!|V5b1Ptpvu*lc%Tjhu>&gg<}$pD5zT|>1CS&UUZ9NLClae0mqQxz^?Ys-Qkm`0jRQJQ{`#0YLsQ0;B84_CkHfiHGb{4fh5cB93AWaP12!-*Gap>Ht*olv<34y_}K=h8u^2x&W+W=L3isnBJ9X4%nw*#Otku#z!V;8eVj9c^xlsyxen)IPZSX)!dp(>m=buj2EbbK-12<Xr!_-`#AXYt4wDS>An_uR)9~zm0d2Rtpq`V})JH;%xjT^2@M)sF?SHMn~30wRN?wm|mkQe>0mt8iEU7%um$F=h0nlfi1w3J>s6><`(g3?UuPFFdqQqf1g7`VS9A<aK~QAkXW&2OJ2xDev{H8Je$D3W?451+Cvv>mh@7VwIZlE6$rXC<S8l~)?{9MJG&?}fh+%5P*zTehj!8nr&?Pe9RN#l(9MDAd%s9=HKEn&A{g2iw*H9iKuzXe?XpUVxdsl=O$cSDU0NVCQ2aNC>wp8CigO%AihmC%g*}F+e<1D`G)oh*NxHc@yg$5cj)*mUy8Ac}q63fVG29cjJCvQ#wfjwc5{rAw`ZNqZ0p#m<T-mpqzErau0|1C{MqU@%MC7V5r_;A~9)-qm*@8bas*z9<3iFY$4G?9uer@DR^-qi!$hx8V<`3@)qh1YGA~STjq{V-_clUvIyrY{x2;8E^966^g;RD(`UkqRt!TIdnhM*}(W?eS!wB;783ynLEy+-GkUPcuQY>Bp$fpzBi%>kqCA!@xz17`h7D(0II3G5-p7UdE8?1js5CtRt66Uu<021Y%OAJ*3WHCnaIU+}=w#5QZvNOSao<0<lGrA`nWzL_e*uiRKRz#bbxz&+D%V-g<0?Yaf$;1M2()%><3PV}z+9sMDg#OAAH5~E)x5v+;<98v2#=Bmkv-7%FBtGC86iJnjC-?(BhuaEi3hR~GrLO_}Z%Y9l)M)1);`nBd3AkD?Mk@&x{V+aogbrx~<N7E)!%Y&I-0GC+!d=WAA>wyUvV*z$))WtE(GSXL%4xy5FTAMLUfbCAEmW*Au%LTc#WYji?;SWdPHok=6j8qP6(1OyJh^-hJ9`(Dla!I@vX4Jr!M7NLFs&Xgt!Q^v3|3$jB7dDps@y(UCjgD5&%!vAdYSC0mBPoAc3qwboalV!yqk8BK{f|*?BL}KvB*u@_K+h_xecw19u8c{<a-q#C=XIrv#iP?t-Ne%pwT!)ET9fx5a))Re6~|Z^@XpmhS6C7Xgb-s0mGx!oix8Skv!tkx?7Zm}aX?!XMg6Vt%g9VqtOA->tdj-+lT*2#o~0I%)4YcvfqNg~kyldzG&bc6dQhm2X7}61r*LQT^i6#zQeeV3!A7>s;Z>IyJCPmyNKZSeCkbv$mZ5&uT-TKC_iDk53v(oGQRqytNm*1{dJsIWM?B87CJdtd6vsM^Dj(Gwp;3>c^aO#RAheR3qC@-=dvobtl}izZXHL+A{340kBCJzpGKV1`PvPRaNR4vi?+h|i>fwV^VbJ|!v^)HU;8SX0tEHs_ZZ*_Kx)gahY9pZ;WRLLSt5}~&@NWP^5}W4HZ@&GBM1(Nw4GUYca;Sv*h9Hbd1?XCQ3c#wGtbNbjEW!;jc?IIilu|v4`r|+3192>_j9wmF9WK1)eyn4%C?@KQX3aKXl|0vFNI;-Wj=lU76g*fFIwTj{MRCT4%I^~%4M$22#VgONvCz4DzM^{aCKoN7us7-|L)h{RtO?@(0?q}YU4ZWA+PkNO%l>K>b5)!vSKgE1;yM!wd^&LLoPEC$f$U6Jm?QG+2!J5Ho<dsCeNxI7m{qCgwwA+@jaEyE4W?tr`0G!cJd912rK7}mtu0;(h{VnYy>bO7w@3&sX>3E<vWkB5FK2IH<W~t!VyJ%>4K^Nptx79G=o4oPxY5Lu+?5%QVa^uI+-S!xG2rs~;d{TM4%20b99oF8g!iNRJB7vnfH!Umo!9Z0ad&;NzyHO<eEkaaE;8+e2aW+nVo!Ull)19Mt~x3(f#rx#`*1*YcA(aYdE!PtC_Tx*#ZV@1ur5c6<zfJXu&NwT$XV!WQv@ab<afYTg;GP+Ll#Zs=Es}UR8|e@(+%ij!5e-;q=p)yRso75Wp}fnYt74sNbCNqG2XMN1tI=JBK(~QQsj}v+f`f^2afPHwomx?w@U+l*H=TKgvvfpBLl=|o(HWs{Mgi-SS;|fPq-9XuFdB4F$(oc^MUa<x4Hg(j3F^8D#IVCO1XQj_>i3sILr&cpiZ~^8r1n#@*Wf+80-*f1G`4z+6eC-_0xxVWWEUYdS|7GD*In-gbnIux|M>x!3|tiPSIIhTrjtiPa(1qo%B8rL~cllTF<=yr;s;i*4{-1eON0kZ5Er>j{P}#id0b8Ew(J%y_sc$OGnhs?=WS6>qLqXWov_W#0?);i-<I3)9`(krd6G6cY<FN1OS#{Axs52Fhw5op`x?PKz_>73{F~8Z-O_4xcJbTg?*fDafDxit0-V0Jpcnh4}T&u#-JNU%aZb9|ID~vB+>xR6M-mxz=vUPXXso$`^_E9ac-`WnP+`i2q}s00YRnfzJ&#38@qm7T(NO#YV+Uk*EUEchRy`MfIK9=NuD)NkEkw{e5l9+tn%K{)!o30?aMF?WL9Gh#{No~hx>y-C4zIseA`Xwf4<;C)h2H*0Bw`TsAe`en~-mNw}3)>L_enKhniLb>jPre^?S`!2UuU3<frZhS}5AL<D=yb=L#@sL0$c_c9UbktpgC)Xc9;vXsVlm-tt4H5Om%RFYFFwUc@Hse7|Y4266Jr?Zx<~4C0C=IKsXdH7KoR@L^^KZwN5}eD;xGCcwv`ix7=_?_HMGBVg##8`_U037kkc59WCM#*)51Pu4&Z@yi;j#n4(y5$dYF<DBEewW{6iAo9MiZ}D*~KSpZoGVDKlt9TYOu&u4i_tr?3CUCv>kuxkTp9hYy16n~YZb)5X1jq>>^qwTdam!od4|vzPDSyq`i|xpf?Xt%C!cTWJ@2_kza^sTZ()yGrR&cMmRxeQ(!c-aIR-Y4Ax!Yo+kaR^4jqps;GcXuw8HHoJ6;J}ie#nuJh5B?OrOPu;$e}sA^WexXDB0tri`!WsMbkf(0}ZPVd;K#XSb}*#a3$<u6IE44r$2LB&KCCGd-JGmwijG4Ox;SVFEWxrLcxxdxT~!lhX)R@RrMXQP4mwnEp=!LD;joECU;r-54#c>CD>@vCw}o@3NuPO3WV9K*sSMpm^WDH=YO%pQmaV42Rl^;%0%P=sNqo-Y#0t&|6q@;tbyd@Rn^E2n`!U!WvsyAyX;d)eSj%`iGvIT$r0hP<s>I^ykMi6V;ABw1qRu&a6)C6#CYvnPZcBzdZcw4Y>IqQ4=0PEutCs)N&12tK|>2lEG2;bd?Xoi!Z&6>$5AMD(cY53iy2Ew7l4b1S$8X7RTi>QJ4*fIwoa6sW=J&Oek5q*3VEJ!21bwnq*HlG1hk+TVKR8lXVUkY{^RLQGj$)3aFoa-31s_c9<!_}q!=;BCc}+`LJoc`uFi|Av9t!2n1}{=^2}c)476}Jn*^CdsinmBJAp!u6|Y*0@=Hv@voP9Bf5pJyZl5B;uv@=74+ZjPz_Bm;4SsYlK;z}eX1Tx)4+@btF7WQZfm_+k1bS!S82EXnkkP<+ebfKSTyYfuD_!Y9w{LG*Z{M5_9Kp&s-|hnqS=P3;irKso$nGI@oay5nqD?_0c1L$4{(7OgypSP5!q4jWAd{9j1C7G1Hj>~b<-I}Hj-7L->a`^MIGMGI9?;yWm*x1-zE`<R6b4KKx&Wv@XN~535r`zOb9h;@!FlyNaNPYD7L=w-<`e}n)=U4yO|Y=4ZPef_0kk`<mDSl@EqmDpu*Fuyi@#O25WQP~j<bd0*mYhU_uA$y*?-R`<ou462|UE2K<G&&f;%CgmZWD5pXiz#bD890`rk{d8ENJS?I3wiuo+gkb4ef#D|kBaBT`R)TPHGFH>Qyc+o$Mu7x<VSYyV-eM2}miWJD!GJx`nwMvJl%WA(j$k4DCF3g)BcV$o@V^pqfZ6e%MG@f0=Xq;`Et?=Uv)f=AiNKUSfG<FR4leRnibj5hYt3OBF#t6;fPLjhs`QGo12{BBjjU_<Vu3fpc8M>FpwkhY$}Hw-sHf^+Ibaf+dH14b&kfCo3^*F<*u_i8ZUX?`&|IlLPLjhu!Ei(pR_#OtNz0so=hZJ$`O<wJ4|$t~De{+39km2{C?-))oWzX1XwLK|41W2Rt*UJJ^eURS5TG_{&vfkpeQW}aCMQ<D@!!;on<@+?WDDaeJ2FfQlUy`M=vMBk3+_1#?<IUWlAc^FB`>(KF^gMItJz{ys(_|g97VbV7)*Lo^pleHq}>c$o0nfA)CF4$dps%b!uV|y{Y=24i@x}Ya`A~D>*@_k<$O37!LJ3*A}`hZ6SzBSZvsW;ZQH7514(@Q0L1=}l@(@U77i2=+;GUp}6Lmjj8NP+q%<g8dY1*Ti`#Q|`>*i~hFRqNS*Lq9u<to84+HZwqBP_|FoD<w$m;;}?D(v<wd)6dDYu!%?JE$$JnWli)Xi8XiC68kn!z$4rxbbHWu#%g%#w7q>fV&U9)L;frYr$;zeA~!WiJYYEeMBM;cmNhJ+_Xw3)VJ=dcN{iB%7jG68huFZ91JHcw)~7|sa8<GnHl89E0uh)&h#Wrbfa@>eqR>p$)spl|s|Vw0z#1Mz11vCa54K75L`^L@ZLdv=ZCW9>aS2AHdKdq@W?DNVHuUSV^KF3P|8zS>^<DQw^p0{CpxwvzB2LB!;hZ55aq>Wv>z>9S*~h1jvX5w_2&CT-n@IvmgrT8iv@uJ(&t*QF<43NV+?h@0JcS(-*txzq&YM2;2QnkN#^}*W8$xD+Hgg$a;39pK`qloX&z1Hz#f6Ae`h*8*qqDCz@2U+bzv?-tNy`b0fZ;5Z-s5dUEmkYm(lnI?Y7-$VSbVE$<bn`H#l}u~3P+*Co^@Y9UA-HDs-xryjjfYp((oDL;WwKAWwNer7@)q4OIUoB3L}t8l}z2V9Ceq|MhzAy2mbuT{Ybhgg1Kv6fs_ZnLB@C|S-*!uro|L&--c4VN!HP@T<6ZWI8(&HoXw>?YYcdg))rtF5U`T-dOZM09K2rf2P?gdd!eVhr+aY4aPYkOfqI9r^<CN&G3G7yO+kIrj9}u0kAscVBxrigm0r+Y$fo?e@}QQ<tAFYDEA5uUL~fcHJS#+(<DE=4#^e1d@cCt+%M~tx1z41d9SYDGF${(ktr^codIUVH0ZXY>#k`2WU!7BuU1T-fuCCHw$x+~F(k)&1ARQQz(Ke^BdZe{i44rGBzrd0PlR~T5v7<93u^N+}z+`j4dbD~r88-Abv|wgRf5q^u12f}BCOHSp63ySU$^KbrS@RQGt489-k9M3ga*y35w{T*RbDrQ@_*p<2zonMyeY;jGx2r?&;S{_aAAI!)wKvRr)>{79s#7+&qN<YhtO%IBVMh>yr`zazVNch91EPBf&O@6Wcw=`4d6n|HPV@`9%Co*=Bd<bN9Wvh>A3<2@(QT2ESCCPn5Ps=m8m0;_)^ve)*yNWWZr3N~%kRN<9z^QI0V*^W(v3L=H-|&i>q&J-68Oi#BRnImAO0TKaM1GTt6+e-?f|W}>+SSPuzN!8o|PlGp~dM)dZkNKpdi@^hPx=zs|A9eaa*BMqE)DIUefaW3p(~&C@Z%tk;RdmCL!L+H`qvb^WTt91bkNGll#|8mz7upE7agLQh}L#Z-%=!6rS@+srMCsbcMrcWouT+g3t_%GBZB34_EU7S|UvAJ|o)&gtQe0qQy!mPP+AO{?Rxl{mP%B;Q%#+btz0GIp8?2|6B(GD?{KPaECBj+sfGgT9xJmABsO$W-qYLlQ-+>+deLH$J}gYJoEcM6-MtGc5`T33&s@sQ72;R<UJX-b`{RaA+b!I4>BK72EQRgycej<Nh%$~)74}o>k&F4lk%Ax;<xey!EP}T#*ot(y#}mpdReVWHy+Y%rCR4`4;f?%fG7vwcfz*bA+*R21s2#%>{dY02R-CMN1a^;%x!0pU(g0SL>S%#8-9_h6@{IH(WJSk1^!Huv=+jf=hxE+h~Hl2qjTFGiUgcy2Dru~hA)z6+Lx#4ZGlJx23ZKDZG4biPTHQaR_)YPj+h3ObnIW*3;kr4kj8C_`Xorp?sl*MXP$}-HEOmj<rGkw+8Ja6_;${TOB>+)YdRgetxOD!xl#nUEF?m3X;nJEL(z|Rg}ZrDXC?BkYj|9-CKYo-0$3|D(Ha?56~@NDhLFcoJCM%ko7}9n?B8|%LLN7MEtD4aSUDvyJUCp~8wu@R_iW0txlr7f0ui}5v#dV41?B#K-75u}!2ClGhYc}89*3&$jIHFWr0I8bP+%*WKw6%6B`GOtnTOkgW+Psf%LcmLuf@x1K!)G1HRBz^%Q6gD><=N>cl=*d^;99B`OQ{=g5w~%upp&QkBv4kocJ0+yH>A($RR%ktyj?LJZ(ky!fB%dVDMweSZ;ddF{&5he~UTwLUwuaWXAi(Yh7E9liXnH{7Mylje!^N(g1YX@dwc{jW@aKzvAo;)-Wsb23sS&GZ<}uld6Gaa%4J@>%w9%W}On4r0?$Zaz^j<2^nXIoOj(~!(4dF3CCq;$#M5|T((+>sH?bX>f+mo0g_>cJY=x0x8S~mV|RHRz>_FGHStdQVBJ+!1IL8<jdVaYbv{d58qCOWIdV{Am|z>xUn0VgF;PDm?CT-Xr4#`L->Y8KdGf_D;h%(mVUahWA44SftZ!?>EQ;4&+iGj<!K(L5NqbJA9)>^fun#lsr4E@KS+8jP1B2lX5OWu{TyhR3h<ojDF~E&cw$Ao|Le0f-9ARhY_7GYN>-K!s5OLNbK{`9Z{pJA27lzAt3J}Z-UUBM0Ma3*Ai4$zh4Lhzvr%o#d1B(MgJ_e9plt<qU##=h-lx?qcSyeMnI7Rx%d9oA_vI^ys;V;5KOqXa=TrJ&Ev2J?xYhItm-Yy*b8eyNYc%~28=yS;4I*cbARMr}auMen@dvXV!Ch9bl-wIjlTHdZA|2rk{km@TMHBs*oYY%5^!QoZf%vRG_CH<f|Zvg~)u6dr*X}EV(Jpp1h8msJT;-QKcv;u>}PN=~NE;9t{%x&!mr6Y}e7e+~_*cg`?u$cXJXh05vuhc`y=)DeVQqlF-<ga3<SaT~GC3jsAY0p1LK<Ws=fGQ7ylW{PyKonyMu_u9)dI6P_l-bQh{HUhP{=GJ!gzb5olc{YN(*!)h8ktYvfGWn+X8TQYLa`2_1qd`jFnrN~ff$W_GW#bpr^$RVd_6THis$S0fZ1{3XHK?AvI&g@?tzK|5SjhGVwM6NH3ayM7U0NtVU&-Ikj8i$Q)t8sbe2#nW?tX~B`PBNgKS$jJN+;80ROOeWMtVw0wHB_Ah0c|%f9(<hfOrAIUJ{cDaGcV&G>vV%P>-cCbh36H|d3zU>0ZHIW<AU|2QK5?_UWSkZCcGHnPw)PtU!E7aK8sZ5E<ScHZ99^6-0|uc(Aql_<n7#}O4&EVvBYRv5@*FTm#A=p*kFa=R>JGvaY7n3NQ5p(nQ}Md=Y)dpC`?mxv(B^UcqBvjA4zBi!ek5HEz)LVLzli>x;vPqfB^`_<<cN=zJ?x2j%!Gh4;GV#8V|{Idx395Cw6c3KLNL}-m5DHJFMj7pvJq`(N}X)H}uz>#~9AhqN9NkmgL#&d^B+k#9EceizNjB2yWUgmz?#Iq^KruSF_y{Pj8j8TD-Hwh|iZ8;LT^hM?BGUZpn*%0;=MSc6OZcX!`%mA#W!E6u@UCfX25KZODN9+aLYNekt*p#W4p=KJ?p;RDv;FFOcv=C(Mp@mj?a2J?v%sO?7r_zC<)b^#@P$OMqhPPPfl*=Efh(nHcC=t_hE7$qqL9=r!YNde?XS7BFiN#o24Y^ynDV<t)x?92hG-UvOSZ^dd-D)Ym0nJ4%t`IXeo5Y#~sc>VsWSoBlHB>?Up)dlw{&ZVPMpC3ro_Be;8ngV2xIi#vKqNlO13@WbGx14RFTB4SH6+4?b^m#V#nh=(OOJF~pryK1f%_Tf30O4P=dW5+AGHFxlXlkil;plFuIQ5Q&Dj~JPHu)vH%|4D0kTRfixe%>R&lI2c~d&w7l>&jsK!J9Mbx&z-rr$5J8gD-ki<`wxt5sV6KC6LsuT)NP#r|(#SptH3=>|s5K31P4)<0lVI<kh%yVKy&81eULRk>u4`rpFY=my+fPdK`EYA<TeTHy-0)~R>9hT*8oQj;BU$<m=O&3R-Lib{01#E2D=C7}|#E;iCjZ}u3smn(vXAF_9=+5E|kq1siPiBv51+QcPE}C-R+C0>-i*VzAkMR=|5cMUbljOnV-LwFaWBOmxceQ@DlvzFAm;pr!=d$fmv@?Up%2Ask48A{p1nD4^Ph0`2Af1?7{c<MY^#3M3^ATHIqCubRVdsHP1*q3EhM_i^K@v1U({s(3Rp0pD;ctxHj<qy%t7_E}B^|Xpn&9$&Tajex=fRbbb=d^&Ta??-^fD;HeU!#N+wJCxR?Y1X?2EYaUycBrv`#ePd;r~t1r3J8<_`H~(RUmI6cCd};<~^tKA6mKq|O-r(@NHk+WvdhcjZTr3t$@rVRTN!(V@~G*d%3h?w0f(FpSQM-d3l|Oqa52D(XValjI|)LC)wP;!w?A@0Vf>&^LTlHSCg(6|Z{F+O>BTZl!*Uuz1_ny}GC|TVto$YSlz{xg`s5sla(aC&Z#zL8dK`Xfz^`w?spK`X<?EXqQHAPZ5Ut%cRLp7wG$f)G<zQS7hmfg<-6aWWiW(`=o-hXJt=E7{*=~agRc#Zz2)|2Kp}HuD9{Tx*^l5Gm$I^cv)BbeT7qFDI-y~I_81BN7gMbD$5q_;n*csP>t_z1ZM`t02-3|H(s1_Akz%kB%AfffB$I>MWErS5%kbbICCuHon#q<4&I}x=EO|MMRP@Fj?1Xeu8>-u&M3MPZ1h&l3)n-JXyKwtydni&3Aqd^+eWFoOS(p^B3D@m)i9^<nH=aZIGFYLPHE6Xx+q4myCnZ3y`@O_*;SN>_E*#>5C>ocr9-sYV+p%~4g!1(-ZmZ6=*KAQu##g`aL41xtX1{g4C9z4oWu{gmt}$8(xKE+OZGu0=EP0xK38NF6p`Fu$R3fir>`*A1iSunqyAG*G{bOX^1$7QP<vvAK=N4611;F9qt*goO49|={|(XfSUx!P&oRVP&{n7Wy#f#h7NH=>YAr_$l0Q8?*4MwLVk4Fskmo4$NH_&$rio%jtw8v-xgF(Z1c$W@H*K#Gv5(b8$-YVw*SbfT%Nu1Q_oXPwkuqi}>eH8su+D5Ux?!Pw;_sca$J1O_x(HLYm&SlYP+2HHKo4=yamC!kD#X=a%iZA=T3NJnFNKmfs=m35mg6!V8<RS?7G#~hsZBd6Z2Ba5B)vW`x*%cxsN|z3Ep!JXH~MVw)Cw2!7#`6b#faIgF?tu00W}GdP%Eb~6omZ&oCCXLFjHE|1#d^QJV<RzjT0TYxF@W^GHm6g#3f{oWBZV@#FKpytt5bW402QWJ3zwHS_uZgtSzgo*+(SAz_x!{{s`L+3E>K;0a_9_Y|s+!X{;3tt04ao!AnU_x*abYln_7wBAZ!CL`wk=1>{0V@ldk#IN8}45;jU5xMn3x`ms3>rMtKTKe1SO<h3gg_-g5B9i<WQNm3jw4Zul)>gE!-N-yx&fC47A&scDAvTw)H7^K>wo6flSO3nQ_2<X4$@JFTuHsNXe=hrX#!lG6q*M`bgS9_BqGT^Rj?tTVW>0&!p4$Ji&8@m%R_&-6l$5Wb6ItZR44(4+i$c)s-ZzG7aP$r`XrUI0K0UAnF4mseEY8zO9AJ}hWH;w(F9CE}JWoIFQ%BhXvJI^4V|I+mK#}zXya|smLn|4ODpO32{0gN$*bBuA-0N4Q80M3`kXxn;dL2*63SZZlss=ZXFQofxs+DPpJ&=qB0W~8xNTQwOP9!`Od2~4k)2wV>YME{Etpb6kM2pHU^;s8;P15n}HRXM3_?q(jLYntY-X`1%d_Vm~yNFpL4Vi7QzI@8EKML0k&YU6YMH>H!UY#ATQ#w?E%%UmT4O6NVg6ILvg!nR-++veN_FA0Pb5N=Ex%j%dgZZdAZly*{%6<!hFiq>wXo3v~cw^VyyiNI2;nnuyCcJV<k7KcRX{oY1-S@E~f%4OS1R%f}XPzT>Jb4ltTjV_}oJ3M<!-}3jjjMJx+eDw8a$(AIElD=n?vYCx8lteGf17u@LrEUV!M)e>wllY_A;18(7k#tTuWvc6@$iv|C&+<xlckb>|gcRP(xGgLyUCQNbNy1QnASNL$)M*X}p^io=>1Tf*lupRTjZ7SHvkBkM{MgrR<V)(S_gCrMsoUu!8&E+z&=wj%*hn#46Xtt{I#DAe<h;-;Hh2XQd4!1&lTKSBz0AoIK7?pWp|=E!E6^0tn_jT;H(1M@^8{b;@Lpk;u;3r9qye|`B7Kg;52{f0+?w)PZMiX|>K=(-A0L)xiJVj+D9ggnI>FNk!%j+Wm)ZDmGPmN_Wn0Df-s?=!@UK3je+C147E((1S$;s{r2fxFmj^(PMo;L3t3VJO;0emW5DW|r4T=YLJnnKC20c7LBKddD6vvZ+`Pk2XnX!6&%BB!!Vs17+C<DQCD(PE(wi|!Sw$iTsNM@BN3W`!=tPW?rBL65JA(imLLV{h8Q0Q04@r2Ev?tY%%4@zG|kdsjAULsLO1^R3_2098v4KkP>jj|fwW}gKoT-h|{Yuj|iq{M`yBvhg)aWoqcb0T>*k9Z*_z_Sd17{8y7i0#!R$N(|Gcob-2?AyU)re-5`MZAYuSiMn3>iAY{Vyk4@s#hxA`}lStm2G2;!)~gucR@ISw%dQ2CQ%FCJB^H-*b4D5O>=g_u?u_5akr|joE@j^raqg>=1Wc0ZaG<6=IPPDUxG3n$9&1*U8lO2@00&&m8q`#G?S$FPq&p(wVV1|j+?i1_tB+2R@*JAlp?Yx(`)3^qxo_UM(+}-|IMoVk^_+ztVFsuPXY)C0HZJf6c~~SCBk?#6p4~7OmluP7Zp7FD<eURSKgHS8!|E>AgbUTHmH-#z}gufgdsG*e^)*(bneuU@f)&lwbH=;^C9C~X6-=`*|*D%pBcj;7HzsKd1{%uV^8FAMV(WEQ#AeEoY|k)G+rJ8_>bqWPBnu2=P$E)a(vU5ViKoX`XSx{Bcu$46wW3S3_k8<J-?wyf~r9W__I|mF)dKm>l$Q<ZnyS-)vxgJg<aR07=Xq^@HV2IoJ_d+r1FxNZ?A|6_Ss;d0Q-KkU;P=N{eUt{S?6N_Wohv;sA30r;YD*i;$ORJ5~u>*)dJcX1P<^9EH$S`1f_28$+T~9KMDp3P0>@)|D5;ep-u;9*L3XMf=C^CJXFyv7FsJnjN2)bQCM@lNw*1or6>u{OE^LL&N9|{K&`ng3;)a*kR+*!inm>M4A)u@g9nAr#p$cq`+KfMaB+-b_0xkdD~K{-^QPmz2&0BfI9K4Yc#_wF6R{sK4mx2c5(M%67@w4NwPzv=+Ew$HLO<QBZ1dr&Oz%ci;A)a3nqKX**O68chgrdQ{{*nXu>G0pG*Q{png_6xPyB)hgR-Llnr;rsiSq^ZxnML#5|?oS2n`7jxciPr_sMNV>}oa_Mh}*FFz6rY%r2z>-hlse`KOR<MUv!lcE^EGW&;w<(!J_GN`cXj7yy@%iC}ck&_`K{7xo-$11TpoSNS^^sTIZ|we+PMG#NZ}eqFYp2sj8l_`&^W-RKjF+u}=7hfh8>TL=NHrb1zT`ER$F?cF@s(ZQZWtx?6xF98Ne+bU_mu~F+=xIN2pE_BnXxXKlsXRML@MVUuxwAm><%LEY9=*KRE;^$oB_WQ`MAeyG8&bC~VrdnuNPa=3f;A**uQhzqSz?DMBd1!1oY1ZqN8K8i-o+_z#O)H^^w9?mep&%&dbZ1P!HrfMRX=jFL{Hw-6xx_)}bRU6odn4K9hvJB|`{vR1ao9KC0>C=&D@yY`rtOz`e#bgSFv;+?0g=h75r5hSqrINfm8ScgWF0`9;!ut!nto6#<9CC!03%MiIye9hLVm!;*xZJ=oynCJceB^tC~FvU<ziaKwJ@7(BGQt|k2b{^M+H5}<ADk_u{~x6mRQK8hycY~*g$p|_68VCN1wB6VJ~if_UU3h4H~wI$#mLCsX`uQ8wqpnE5DPx(+$!?oz(XHBQrlakd~vELxqYP!ggpmd5FN&gj~f~IZ^Y7Jz~^W8dDMf<dHPk>Wrw0q4{I8nZi0DaP8VwsGyt;(q64$hJ#E^u$aOQdq(IIGUAlUHpo>Xm@7EtN21>YvST%{?Gw@7QJh1(UJG9q4;MMszfz^q$1@5NAnO3f3M+=3TKI*KQG@(j{HwE-kUkIMZU4o6iwlj$J2EW$yKK|9VSdE)8amvQoI?rNwpXSr+{s1D%5<Jfa<W4Ilh8#p4TK|Zg#vmVKLSj+|J_PUOB^Ih;ucU!5e-BH%rdOAAgZP3lD?qOp1&jl`%<7g|9OJ|N@Ev7QK(x6AirsGU3h)iPv|1-&>u6VG<Q=@1_g#DkmiIy`+Zc948fNVjTS9iAP00N$z(9waa{qwf#?cJ-8N<P4wkjca?E4S93-_ScYL(IB>Pq$if0g*s-(OffeTmEw6Ie(oXQ#UK?5<Xp7gjXK+pGmoT$ipl!YJ#1y?=!ly}cG6g#IwbdT-@uy0lc0;FA7M*cfY!$+@uQ9*eU(2oggj4A`%OT?vYDD-ENuCI7j_)~Tiss+cT9T@uGiz$vad<s$%vnpA6JwNcgpQ`LI#%3De%2R=s05jYkB!Mi}QRxXzXKaXG4qr?dUy(`TZr}P^ty4CP%e1glF<mNFmoCf}kH{$=F@XN{N0r0#M8E=ysk<<L%UC`j#9J9av>E8Yj8D;%6DF0~xLm9D%rLa(-%;BC+Kgw(a3*sFFER-W$Q9aDI8Xq^F_oLz6j_2kd_F4&z<$gbx(+61IQqx5jb!FR3#-|qv&NkNfcu3Q9ehA1;q(`wb|&sD54c)$24Atm8K=|85(HlJ1*$Egx!vvgOVu&9CuVxT2kMz|1<cK`JILliH!k&gH6*(0TusMi<$$@(e=on%BHJJ`J&&Jzge5uf)cFDcO3ik<{Q+g@La50~_X=1i)U5a|o@xfNNaqn4AvFUpYneSsCfc7lpq?dFqL0O+Pe06Z-t2inw`SkeOs5jKAYAOiUX78TzK!!NAubHhEXyXC122G$c|o+!<4@)+i{S*!Ve--kHJR#c8&Q8@7E>=2T=osmqkjD(65IoAnn@C;nnBOEGJj_g?k!Tv(&2cWCxx2Ug1_Q&2H>1;)nUwWMW+f7BF%!SU#J@U5W3Hk5ZYX32r}`W`gL8IJaPS0c~y|j8y7@LbR;03k>;@d^-rHnfgy<ri>1hXDHv3bAruFo$kG*UU2iCWmk2>5X&m5l`?&5fUx&dZu}vC!*1Y^V{E_?B*T)+-c9^lqQ?Y;3JYlhPNzJq(d7?2n!IcB7qKT}Miv0jj)>pSQ@8818-iOI#l)4P~y$$0DE>hvNJp3t3S6D%pGVNm$q+dm-6&X<O6VorQ?G|Sp8;Rkn|BJFl1%YS+LITw<NOn$bQ(^!chdw6;XV6O>3|`PRQ0Qm&l!R6SD^kyQXo;zrmL&>oCQkaZd<MC1Zh1P4Y!a&u&@lh5e$@C$rnxbPG8v%z-1$OEu={TG@HpsvsrYz~*NPoJ2$61;bt}3`T=3g^evxF&w&EX^vvBU*I^^>KHbpp@1EnQvR9xZeyjQ^yGb>U78%Cds58bFGf^KwL;X}<sQzkn_4s~n!pGF3TB%%y50St|gR2+rJJF2n^s-YVr39{NPQI1%l0rbPet^lXZ#tm~WpgtblUg_VS_ft8;O3#CiT65CSXsbnZFDGltGYc|-=Sblv{OY@J`yq_}((G5mgK^(((JulMgqB#mY7|EmXaBf;C_MxGY!$(lMt+<H{8+5E&@sA-0OZT8aatTBC8zfQ2TY!dSP)vct1jsQ^F{taWOeL(Q0ZK1%y>xuXv0b%Vbz=-YIG4|7>Z?|R8HKkIomm&zZ)->oxM}E&7_IQ2-08soS>da8!Rf>5!%5>_==H%{cb=aW}sGPSO(VxWRI}YLi%>V>WM(0K*B{sC={aDpK!ECL#c0m%7-L<3A+F|(!Hi$w)p$mIT2PemIR!fvn5O7X<|#XzNfRlgp+{Ft)s44h4D=-aO~)%+Xg#!y*-HMzQ274cqv|1Xam2nhnpV(*A}l@CJ%=b6hvcB<J9*=t4A*nJOj(B!d#mZ&M$D+SEzEMZxCio7cW7}Z7luMFQr30e_jdiEaYwp^Z?ieb)~JI;f6fzE-lv8ttW8CB&w@fnabvJ6NU8p<o;~&JhYPjmnOHcp=yO#gTah!YAq-6uy~#?<x=y*PH4-GG|mMey{~-FM<FmiT6>APP1qRxhxVUqZh9j!!z7q!93`gN^`aLasuWw*;>y?Ul01b?ObVB^jTrTbATMp!$!uy&;!^NzKN-;V6lx<M{XsIZTsVBkQV#(0piyTkw-l)!T=IjJUkn;*RQiPaI*o*``@(h?ZCi-#{OdiR?olodfbeLYneX*trsdbLSpJ{j?a?L21C{X9R=b%2)`^Ygg?h)n&|~rIa-1kMy-x}5B?TQMCtkUkx)iNAkG6$+OvC_@8A6LLk{jLGYuknuR4O&9#dIH-)8K9py&l^vne0ExFU9nNcHto<bP)k_Q^Z{zL{jt#6W$N@2g|iEDKgO9%jSy!$^xb};&bQNbzXX}n9)dxaUjIm;pd-BzjI6_cYB+336{QiZIweRp2dRm54+>-*Sx6LSJuYCMa2?j*~Yl~cXO86(1tc^tXuK`dBD;QBL15*6?<9V*-~LWsVp_}j__e!hlBH?&jbExV|5QM+9Y6ucn_BI^wiwpvnJXXrgKs%y*L_e0H5L*U7`eVWL<{lA>f>dfj`9<u}#3<lW`xQg_Y*?7I2dlrJvDMxj@uFxb^*;JEe3sT!V8XT9BCa^*~H0Ta^~~*Yk92Kpd<nm5b^Ae=etCEi-fZ0mem0kZG@+SJxy6HQT_gt7$Kdcm#&!jZ#ll&pCA>sHW>jmLVj<I63*W(8u8mxmS-)T07k{*Z~wm+!P`WMU5m=a32kH)z`Q!E2qa767yW7n@6+eUIP5$>`gD8c;Y=#TluJqd$Dizcp5iZS>^n;Wk^DqtyJU-#UtJMwCDvHYQZspY6_dVk9t%yc@(q$?H~qbw*#!#J5HaGRv<3Q3AY8Kz^%?DqeqFT_be<u63~C&;G>FcJyX)CSls0AtT_ilmpdE$Q85WIOL*f&1wAIf^Qj;S@75Oa4^ox_k|L-!FKNYMo0n4BxNY96Sb2T0a9m`|_S#g79VRuT|Fzl_JU~fZpDi}Zd;H-6&kJ&X=HtZJ&(=$Mb=-!cch_s%v-fs+<wtRm5%cFE>Ys2)kRz}5&vin6{NRmF-RPQ!EuJJ*gOLd6g++r`Fj?d>x5fvu?)(`+dhyPaFUJ#2^z(O2(MV*pWrJ19p2dKjG4d?M9GBf7$hecPKJPxrZm@osd7aTF6_xu&`@mYE;MCo?!xrd<5X=DU)3A`h*-%xG9%F#+6f42|)c!mdTm(hbG_Y%_O`U=kDC>7!Pm<A#aPA;>kcgl;L6W{ub~>aYX-JZtV%PIF&dsUI?Bkbn{*!2VTBORPbTVFhVJWLmA+GTp#)Vl1^9Sw3Bua;eZP{dYp4bz55E&snfzf)*LVxJ(y&s|)+G(Dq%h)&enZ!q!LdAEf1MZ8{P?8Ro(y=FspJrhHh%MN7Jh}AeZw{_iM(v5u1tz5->@I<Lfe5Gw<PQqd3m_Q;^#16U^|>)6xv@IXMtJD^CltXw(gj15Chcucu*1WAHhCco*RG?McvELr0a8(|&*2)G9LtiNjp3mumRbTm;du=aHO55;1SLp2qW-uR;0NE=3M66^-JKm&KqmgdE8m`_d=x{wv8vnp+I_j5v6SsAN;`+4B3pO6*2k2R*yF%2(V-;G`+0#96Reo^7HlNEW;r^|V$!$@(#$EiLAINw=?&CO9zwR>uj<-G-C->5ybg7VkfXMW11eYGF=kMMVTds8j3O%qO}$A51+`_2?W%9u*3148ef2$M$VLD3DII!oh*|~)f!gF0sfv{0{)?46CPMu9*M2{W;G9vT7{Sc_By_~Nbj_<_rreQ&DdOeDnluwMk-<D3Tj91qx;sc_r!!uov-~<W$$t=}u-NGw(abySH8!=C$t7|+Z7cLy8)M<iNO_ZvI+t(Hn5!w0K)LKR!wMqW25*NWNeFL6*ECm)Q08$jQdI0?T;wejks$Gbz4>nsmjJU4%^4nRNbI?=S9PUe=TuGx@Q^1=W~?)%TP13J-+?V2A4OdLUj?M&5<xk7!0ghVQF={}Dj-{ijC6`#p0?&`+fu&Awf3wCNGY8G;^0so_3QM;bTk>!eS%SAW;iJ<55kW;h|+i+Nr{i(k~_SRG+~Ib2w`dhvh0W8;|=Q{19ikA{)Foe@!gd40bd$MsTZ%jg&T)e;~1JPkn-<+H3@GfK~jZG+fc_uL%zCHM7<zn5l6(sf!8HOPR|+N!t6c-78^VF_9NV!JXI?X`qfPHCl8SKn}*b-p|)^qtra3hsN-S0_b4kI;C$C4<BqAGE6`u6mw&Atjs<W-LVK`rfB9PqS%0|fjq}-3HN;sCbfQ?W!Sy$yf?!a3aeB_<%a|%C|D!S{T!XQTh*$#pNKhQwv#a$&yasSd+C0kd_zO^D_z*mUx--<+V<Ag^Xl4{n4s=XW4E(^K863Kz9rpnROsYe!_?C3&1?u0Bc#=8j77amXm}mkA?&$f;1^fl()`!Wu3czxvpS-8Dup{_(%<Gx+s60QMth>p_=b}+2+gxVASu{?eN<ALQv`nsI%jxmvSVKia?cL2MD#gu3^OL4Y>GwV{BX-s~@#Q$c+n`v#MGPO{^NIwjJ0lo{reZ4}Da%u=i8m=P6Wa$#`7yvPG0<trwzBp6-N7o_a*D)>3)`{iSyXrUb`kc-!HF(6Y#1?c0@$&aHZ4(VEe*Svvy>)cK2#xh^+cH<8Xhd*_9CYW`o_Q9z9Krq6R#85(D0Gomgd|VA(Z>ddVGev7H6H1d;Ze1oXZ-P=Kged^PF*7nb91IlL1Z1ZpD(?k4Z;w&JO%Eq7d&j4$X4fChh$TqwGrIP)}imX9cqI#Sy@u%V;5CggE#sh;FLjEzytw`cWk(rZUDJn<E)4v-}7`!Z?820rWI?0#K~FK})I>|FdDk#42S$c&R&M3c;SbT@(7^1GwHQ^9<gRR`=}{W}Iy{AA@E$Q@+=QREDY2K*JggXwB^Q*l>Utg`G?T_3($j4<@U}1&so$gZbLk-jwBcWnCgfTgRTZDKrbzg|unl<l3N`T@KbQa7qF1{<#ofe^ajSu^4{RfzI4m6fbxT1Te{XS*nDo46e@1)g?J(L+vD%k8>k!*+T|LhwGq2-tEgJm|*|%A4t8|l>SQTlbpnyIN8Vt%Qjc3lZFb`R9+>UGOEo1lq6T*cl#2$HD=55fSNP_<J}MdM#3qn#ZJbr6WFVIj;Y%hP2;Yty%?$vCUinSb{pN(vhrweN3J#W{RL9lWGySGB^D{$zBi(wKh>xrOUP{=>&GDqPmkNM3H|s3K2r|@RL#&-$dP+&?66R`%fe9pO3Nx#9zPE?CdekIiyjI^a|Z<8<0EPX8&E^;3)d)<Gd^if1u@){GlShHpCX%J_3m~-*Z1en|8s)3yp&QE9nP(vWlWE=)A@SjzMM_>r8{7MK|OO2OG&uXw{yqtqK#ZAV3ZCs28|?(FhqP9ChhjrGE53@ZfEN(JCrSX=YKm#yJt3LEayi7VXi!gi3FHnef&DSZv5l#wK4qn>BDSwK9Kv4S-5^>xXCQQqmGpgVgwN;R7?<eqfIrrl<h9*I}Za?H$doWvKpi*Z7Ucj$jrKaHnIEaEW|8&>J!5Mhg{Kau73bWVpd6~q-JErY2X@K^0iKS!D3ohOXTiyky*Zo*;bWsZ@F%rEnS9k$zAQZx&>Sd!d#l=1Ng6`w355*!jOSIIWX3XJI9L@YfkSp-*Y1y|Ep1(x=~i_hSVTTHM-dCec%W21*guaJpJYM0<&S5OCs+@sWFvDH%hgN-4W^VMK-^$aUo_A+??`{lwg2kkggk;hI>ZB8T-9<#&fq{63<3%p-O(#_)UgWhh08}wnKb4rO_Nxkna7vc0x{7+lV!5`}SGAz1hk3)%Vi=51(|`J3@@4d@kN<E<4XgwEst!2SwZ&pp7RbXn0IOj65e31j8ugCQU|cxaY<7R-M(rg5bxbGmj<z{Zi{Q!Hr~|kD+}a)s!!ieK)81*=eJ~;J@V4Fpy{4-L+VL<vb7@<sVD3Y3r`T2Hlif?X+i>DVAM=rVI~eF{%H8*rSUpq+8YtErm`FZ-y`ZtW}SPJR&j6wWM7omk<=jTc3jGvhJt8tYVxsbXO~=a`RMQ@~khJCYFUcR1q&s#0Vk?IoFdyCoE4=#YS1i?7XD4Lb(>h2~wiNsQ70`;=+Q))i38Or~lkq5OhM^4Z{bBDuwpUmw<vQUWhr4V!+FEoi2y}!ey%B`JPYUwDL;VrIWT#!9j}z(us#J*OYG?J2uCq2cH%9;FlLK&2wYL;7y|DIK|&HrWZ5hhG{lzF;|{pew`=0ZxA9$x|_cM1KXBP@m?ecZq+HMi14wnS8{u?N62r{B<r5^|2(b6;`n&uF9JZ1Jg$T-;Y`7Oqk0jE59_6N&MjnxYQG1@k#k?zR;>tw-NdlVLN#B<a#;cpoCCc-;MUwCiLlYdNylUV&`gHKSMvp2_UuFGZlS*l|8g&ct?-#K+Q;MYPm#jsY1MfI21l$&H685g1UI!YPBOO78SjYkfp)vXcw2klIr`@cZ^A#wGyGlLqH8GE4x0>6lDG&=ePwS=9nHJqJ_83*cGtQLK_9lGx((l)w9Vu@DB`1K+x8Q9Gr3RS9fmo)iVvJ9#)txVAt5j+)nn8ou-}F2^LjiOF_e)Bd{KxtU15(Bh}F{bd9!0vz7OrJzN7>_nWV<nJG;NZz*ICsIH7(h-7Cq%wV@eVn4W~f8K8+^B&D7R^CE(d!(q8zQ$lSgzFFd)(tGl5Ppw_Ym`i2?c7|@>ERyraW;FVPgy}<*n_w?T79efme_2NNY!J~m+(<~^b@r;g>|}8>f&h=uyT0IX^Yk>bN?u^~0+6U=lUKuarZKI<a8k<VKP_gyW)X}n#<gh2CwM9E$i)cs>cAkd$Thr?t3t6ZY=u=feh~=^n%oiiJ*qu+6Mt0!gevE<+zvODRV0w#YIH==JhWRyPf*UcM`H_||0qKC=QUl*Ou!LlD8M6>4bsxWTA@8O=4f5B+JHH&_;aOjq5!DYv-K!vf0C?38!!cE#HDX!w^mh;m=HxfVQx7|iwIR5_$|5>J<txt2rg=^LpsqrSMV0HJPX=g!rE<uGg#_A1q!MQ%B#+XMB+03R3KmJ2=bsFAht};yGxHN($8RX>?!6v8V@)%PW149fyzL}*}FesKgaQfiOTwrah-?y_hl=9SXvsQH0b3_*O5pIFSp7b%6Yfh(-ol<2Yn6o2!PA8E8-OC_D;P78gHciiV4Y9+0!1cMfRo7%9G3&5u0q7-GB0N_rk<mZ|#&3Qf8JOJ`)(^)r1xbk#1za#O?Xw&)Rw?<=yJ`JQu1qZLW`v29)63+lE{l?NXGGt{$XL2c124^=C*>tPn)oMVUw;N)I(PVW-TN_7~rE&M<%V2zq+HG6u^0nGj+&Lll_iv%(7?(AhsAF!ViV+9Akk9Tj#%t%Y9f(4bfRi)`D8>?X&>EyT?uqW<~`95<^fyz%ku#hQr~IpMR?Sr~RQsfUe9(nQpIC#NX{qAk2<J6#imLW?<adOUp_#eQO|ty_e?XpF3;R?%A|$hb3CAs&tZURdj>Y^Z3i@wPSrb1gAG?jn84>;=qN5NP<X(H4}Ku;mmEF8OP0A?GZ=4Dfj({XeK0Q?TRE))!CQnz#o8Du2Z<2s2@QN{Tr4l8KfMXy_OB6xAAb@%5q`Rm>_W=SNfgt;aV#C8VW6Y^NmzhWQT@cV~?RQ7+ZXE|hBpXE5?PoI`BqqTu1!g1kd!Lwy_y!}2F)3zj}!MuH@xf8x=3U2O?K5)xis+!H)Cj{2{0=Wy3qPMKR9O@1?v+a$HUg9vE|14E6pWLdBgh3N77Az)DznqK6PVq_!8RGs~bkrC8yqHqiwk&tt@Mn91vdfMEJV+^qVZng#YKmP;SQ1qAnV=HS4KLLyb-TKvt38<+ti2hM*egwGvHBfB&;PWJ4wTf9u)nV(>u47z=$IYXPyzSps8Jm<UR3@CyN6al!brjkQAIc#-kb_HQI7)HUJ5gHnhO7PxXfG$BETjc4F=yLC`IpSu@B`!<tP<Fnd0y&~MD9d?tAhsHojC3PARPgg%af(Mk`n$4YyqSawWo;bY4(}L4--1X3XdNN%|{?rQ0PN!;R~-<bjE5qQ`+uR4NoI!Sb9m4u%8ZaBAAEmH1Q!(<z=JM695$@TR+weOKTC}xxfVwL)YeDftsfPoIc*mq5G)?tpmB#-(^56IQgM}JmZh&e#O3tqxxvUUkzZZJtb1>2(<Q@aH%g)E-u)-a$xRFzzU2FUb1_G@gLQexd+us6*y%WOqnT_^^#a?%uKTnW&X;7^sR&Bo}UJsZpgsDl!#$CT{%~Jn%MPm#ITon{LY$35z9ZCe7MPRNEL!tHHoOz@Q^)~_8q`@8Jy1f&~zUrTJE%+bOUH(o`{fc1r?2$XU>C0(l)-p{QhvX&+V;|qv1di0|;n0&3d^kNFRDN&|eqoZy(n=3XF8C_l%eMl!TBygIn8QdwJO)&(I>f>0B@4#U#=tplbO;AcC3<wIY;pA|Mc_nXl0+JDPr}UW}pjh*-}(9O7wn#J#t=48!%+@2y$@-)f8kMl_T~)#)f5PUtb)z*c6I5Hzv^gA`y^R=AxFAp;$b1uM<j(RPJ!{3pw4{oxL{E7h=id(gbta6$9+?4NUTo)-6r&j<$c>$ynUY^Sc%-8@K#NG<{(?1L0oVXgWy3Kfy81gw<Z27hsY5Hgk6BH+Y`1efB|t>_sb4IIt1@YbZyV=psiJ+;g{c6nhi*byhfvWjIRW>#YEdQ^L4^eq)~t3^F$ceQiTN{frOc#}K0xjBjk0*_N2X;&sFC#h-n`a4kB#iGfn<qo?HMvntR`(EC9U_OiJ8mqcYw%a}km{gZ|`LNzyh7i-YM)C>{mL#8q&O5QM8@%{8AKs~*9%DZDJ`bE%u)4HHdYDtF$IU(*-7bKO^}I`&y7W4p9Dih_s>#ghrIh6RWCMcno0jMiHFrJPaDMs0k+z4hrv?jDj;vM|%0t{pGkveSP!k2Aq4gMAW~Q8nc)@YD`Wo=$Br`>_)eF(5qSP2LNab~z(Ny8#CI`uhVlMPI#%9Q0WHYB02=h)iM9hMn%<y12v0K+>LPqA_$YG-;+{}MW4dFAdws2p#-8TrlRzd_h^ACzsltBfktub}g!15pHt#YNa%1N&45J(L$m+Ybs6;fQoT71!gZC*7)_3#}FdP>J|c|5c>&vRM1elsUcD^FTD&`ADLv#*ny90z#BJMHDoi(@A#09Y2VJ}%^s1e)ph;LeUJr)AiuL$^9#;W%ebRtWnh7lSO2zX!P%)$U*tF2R6PPI);?+rwU;`4=!FgA<Q?3A(n8RYI*ANQ##LPC&8wvrOTh5LZQXuSugQKV<xYhZ6M9L)|b!;{}_M>rA+X2eTvW3cmJfq-CUjy~&fh+ojQ=p28|Xk6!1cvEi(BSlKNB%gB(YkIMnlY{{mz3zgBwApO?e*Tkk8Y0GS0<6hjLM8W(kfLZi0+n%FM+F$3e#&E?Bkw|ATe70;PIvuNpU8f!s5(<#en|a@~Cx#g{1UwJ)Z9qMEVR1XexObEKwDX@Ut>5QqCeHL_of8t;k^|-KlZ&`nY3JB0UoSz(4$IpT;wQvI^~u$aSq#_YZdrj6*7s2!YSmL}7TvM<xp{UZzeIqgmx7Z+n>J>am~&a?0Skgw+x)%ApeZ$5{rG{Hbr$8r*tt9Cgs9w8Z*~J^FyPOrG!QjWIc1FIKGCFMqTMgo?}R}E76@4;8yYwQfkNOTJNS1nGwuSQfg3{eCrJ4sK=di_n8cro1I6eBMH0ZX#xOzO(8@?>pFMeJ!GkKkMR}RUS~1`+DXj1VM)-qap$Kn96f?V2pp>p|mFi3#er!A`05H&)*C+S*Na3||Jb(r=0WQTTSnXwXhP$-ncKfU;K~js=YL<j~Zr3kB+MN${tl^R7|H<kvR$6l#P?Z38b;M%kIiYrwkNh9D1Flj54=_EWP|jD4dsGj>z{l3kJE;T`42nl}iIV|TP&o4=g~vP>t{gP`AF1*N!2R}}ggYIC8v|(7Y}9wW$qQUa-OQ~$>1txLy2zB^NIQ5rS9nmi;)=U-iFAPl0L=%Jj^4L?b)JP#!|vIql;2K)(A%?|Q7k=Ktf0R>mkiaAm)!2XgM%n|B)(-6WtP#JTBx1cmj!2+kz2Q8Dm2;m09~<mJL8eeL||8(N{<H2+4Fz`+MO!=JAy0)2#*EdSSGV?Jwr!b9N_&+!QFh{+Cfm!4ISF;1{C;yKh!GDj!v3KUSZ*q(*;Ymkq#o`l2B<B)a7WZ0Vwf0s}m4B?VNJzIHn9YnU<6Vu=0SX2lDX76R*_Yz<NpE&b_@I3W(1EBVJv!fYGWTbN(AE3G{v7zqLBj@qG|0WM7brY+!VSA;1I6SEAk#{_%X1BcUI=M#l>!67sL-A@|4_y5n?j!UNVJKhQzb*Re;YZr|d$*hv@KKU4YaX=IQ8CI*HD#X>IcvVVx&B}Y~SVK!EI%mt=qL~M^lox{3eYVhn1gc*re2F2xY=H$3{yW)AG<I=H<Nn<8hA;et-Tk6DY=&jjh<d;@~hPf2MmdJLk1yTObb@tr%)yBWB3(``0pr1@pp|wVKxl_;ukno9b5wW6+!jM4I(O@msjrMt@Oa%0-lqyC3Ly#>09OyTv{w<mLX{8}YMK~>^Ovqzd*T;1WRBw)YXBt+KkV5+d->|^ByOA!Qf&o_#?QN)w#H4zC&En#!wX>J<8%M4wbuG?aR1ae|W1>HMd}w*;kH3=46FMK*c8ze%paC(9r$)QSrol+WQ`Kz;0_s!Ao`w!YJwT^hP{B%P*#;FARd^#}zbfkXu!emJqVV>T4Dl&cu)<st2fJ0^ike_S8h>7+t~!HkH{~!j>y-Tpb=j2NCg3xW6h*8wLebjdg^d$0<^e;d0*cyhy|GxBTzZi?8lpt@Enb6%%R8dDA3$nqD(A<Qk}@~YPO}w-#R=0&)o$}3+u?@rYu=w;D+OZ%<~iCb^ZRKt=l5sravDFqaIUQcCNi{qWI;Euup6jON#fm{tv&yahyx0*b`xs|TCc{J_ZO;ra`eplk3D+I8)hu3LqA+MP0bIOM>(4dt@|1!qFN`?(5kkK3i29&w3NtQFO=wCq=gDdiN|}%9fGHrHQZP3M67C)8U*yCi&#W$`sZJ=ngmYeZ+>}_AN3jGtfDB(GDk$1D~P1@260n1dmOO|Bg@jw)Tm0Og19|u{2N-o$OT5>i`JM&{OHxtn)msFC-QsD+i36nco#J&%dvQuQ2K5>iuT7PK`7AZt)bYFO}Sm!R{4W`!Xf}qN)@4FmgJ*7ys}$+DS1W43{GWFz~Tex=umQf!VQEWbJ??5jRNfyNrJu>|2qMVZ1`vO&!M!zBC0j-#e!!km(k7#!Hi1>vEg!Lgp^e;IPVQ*N!Ak(`hpd&2p%5#2(GYuejIqNK{*{z>G3Cyu*>%zh+!tRd?n8Gy^e72$dm)LL;J1t3BW3EH3>OT5jUAr_#Rq}1S{!XPXmhYs=vIdY?Xatx4J>Fj-!d|NPi%sb6P@t&}p55P{l_!y)ybhaHoRY)ub%7g-P>XsBn5Jn5A~Pw13j>0Td2QHz23rK)xEn2si-fDcZbPQR-*2y#6k4aE}3RIea!zSs{N-TXh_5Zfw(Cz%uowI~(p;n{DsJ){2FGrnL{w`q;J<MhO`PoJ-PSYCDf55@}KVT^AY^Qnt+Fb65jCnOv57yxSZ;5~r6ZB6_f8n-(KRe@<Z*27qZEVs`@N{=`$2M>1DhB539I`mIk>U9Gy`IY$1!;CqCd8oTfUc9f=jHd8_VlsdN?o>4lF+9rGs|D9G{@p^$}<`yZR-9Np2#*ZV_(mw?zx1Beb*##=dI{UOmd~t^X8ZZMS0F1Rctet}OQy2gtZiuBawjx~R0ZI;rW+nePmprmlWGd!<L@!wjY^HTN(LOmyV%!#a<|Foh(@Ruut2fSW(qx;O5~C9GE4PniKXySvzK*ss8NNKIEu!unVh0bCfL9uA)oT_AID>S5qJcFD_HId$zFbH0(l0S}DB!^;)VT$64Uu5tIH_LnG(W%#QTg+5$i~;=7R!MXg6IRsbh%DFmMF+v_bd<+Uzh*%kWtPa+7jhGsWAlDl9kE@J9EkFkoV-_2MR=DwO9Gi5$BAg`kj1h&<F?>Mo3<@pJTLh43VA)9??R;l*_N}X9pAfWcKfL+;$H^S&#*Qk`bLlvAN5ZAiJS!%m>({6ia?a&Oik~*7jQR%6>ks^hXutI;W%{1%|=%5&Oc;?<Xus;6?ceFHg@n2eeX~-2@lLFb0B+j){*L2EN`ZgtZZv=nEX)*$!vhnTXK7Du|~U5+X*ofVw%rG-f|>u!_hbY*JwO3f)S|k=kJ5QiYWw_E^h(q?^;W_2p*-FSka0-<m=jY-z+aOwE=+hc)ySqWN^_x=9D=Zer~j0RA}@P!)<JnJ;T(XCwiqZWmv?ZX%h-geUiElb|$M*L^AU<uMj%CpzA)Cnxo;!O_xO8b}iY!rC=a&tGc{1y8^x9swqru>s*{4Y_9*vd_!mZ(KOJ!1#%!hxHPy3c~l%lYZhdFZL4=q(X3`Wu<ZICzkkX|HR!m{-22S#R|o8ha^R+@b%4Yq6n3J?WZpwoejmi5j?&-_5dHlyRKs+qwqokk^Hm6Nctb2b{HuQIILF=V^7t&haASdAv%ohiam&Ma<be)ARZ-dKmcIyXvc2O!&nOM@c|o>g$D)4&lTV5<PCu^Mz#K6j9mjrnC&0oR%ETmNP95GKz?Xp$qL4JeS$I8;9(dsa1t5D*3BQM5VW$sC(XOBn1oK)&6K9pem-8qc&<*dLC#Z(sHBV9m;In_5nmQk_AmX9xGOcY&G9h8eaK-X-xdY<L?P%+%v$tLV(cqizVuXN7G@@3I1NO{hfTzYTETub6)~O&UZ2RY2OmvFzK%dy|An=g^@VjbtXTcmL%4Ds;>zH(M0p;@90-_UVO5*isI?AKs^;NHm`zuOf^er#fXe-djVhIp-aWLLe%Yq;=o;+X8`|eO8PLYbSPcDSPVh|h>kT3iLx;z(?R`p$McriTt7v7)fLvt;Rc5HHvQIUoo6KJnaIoxRFKWQc*e$nSRet=;MD(ewWnoXc1c#VJD_+xFiI_J#-M<BYg;;TSNASeRT`npyb~6;J?bHhQBjRuw<BsAksY;ww))j3L^LFq{H(>F-i)C|bjgZ8JfiT8ucUr6fi3(%;XKgFya3VQ(5b-a_ahg6#5#(OePt$^1uY{?rmG+Ew;j&$)r+Jc;bVlv+eX9001V%89CkxD`DW*Xl{3ripn^DKQ7(^9hTmZrfB^+Se0Wf?SCX`JAckFsI6k)ulW>#8MqphPQSOP+tb=Jli|7#`eKnNSbjbk~~N-`>^SrW>f`DT#>r6~N_?q=&RY!@7Dy(+^D_~2idj9{x#Rcy)u2t_53Qn0-ae$T#r@26RS2p)Aa<o^R65HJmVeUDdqIspi<W11U(>r}AGNKC!GI8kswdn|t_B;x&LIfO;LGk$F~g~^-JQzIE#^0EJknG9|9<F^Ji2Epb@LGH<_$Y%hN@IjX^OL55!B(43S6~3Ns*Uj27`r3xm+XlbA9R87|n<9kbm@UNPM@wF8{=qL3oaejjGOHyV4S}9B@L00jKL>Y{P!ol!C=xvM0epTE0PlaNcx8c|$%~aUt%jg27+Q)XA`;M*Ytvq7@8(p=XArU6%<c27ACphgaylqyM8bNH1_2M0YjuLXWHylU!{bgJLh;b1gwvZbS;jNP`;t8yWE0rcG5)*LVpQiR)|o<xX=_hSOmFA^2Oen<gO7>5MP^nwbSZ{KNK9HZC_qqB+mftHVo7;K2^#e$a$O2~F1w(ej<`KMqcBAGZpgs1HeBeBKg*eky=^;3VXc{J1U*wfWVI*0mjwvnBjaps@pCen2nnOPekT!~^Pw9pez0oK*4+4%S6q|Bnh*jn`0ajd^}kLEM}amYj;Vek8IGdW^mK23(ZHkX<|MF^Iszt&mywZeIW-O1-lH^VvtJ@6h0)EVur@XypFSXm(9CGVo!$H{F%@5aU=YTyQs@i1#p0l^&x8KKhuSFjRyPVCiKY~|$kuvcNAzYLCblq<BeYTv$GKiBE~Gist8E&{a0=dyQ1Cl4VWquO=ZvqGVV-?TQ3u?!(VY?6;1ai56~XR(?0HY=w(oCqY`u#>%9Li5%GmR=5WHMvK=zXNtop)yh7O4=-a=t|h0iH##yagl56p2CoVT6s`e=u$3k!|Np8WVqF1spyt6}l6j=+&x{J(ra{(Ishvm!Rj#R=6dWsee+aWX~v3JG`HvZX&xUO~z5)5~%hqTb7)zw#2w`c8MdB}-c|;)j5%iIr<6^aaXk;9Bo~?vl|i5W&IUUev&iOR$xJF*gD^6Z(P`><xmQiHnFN8MBiO0hWu?yf67c@x%&>E=LY-+ss=$?ESmI-xNWKJB1Bp<tFYNt<WQ~ZdwQc3lXKk)FAE>)8h?fEKTWSP}GzW#9co5V4S2Wad%<MPx7cgMR}NL5uEeMZNgI7JecQeF%jH|S&W@+hCdu^%V5}Z-KMn4cF@(cAz0SeZA~v@C+pN!jD-NK!e&rjV4+Ju6A$u2>)qBJ;S`vnJ1`&5R+WL*upE3#!u}ye-D(|?M5sizsJSP!!RKpWr;;-^66yU>c<3G^k~{}4{9OS3Nqk@YJW}q&9>=AcaBh8GbvxL>1j101kutG6{!Hxpa~sPkUoChw=iD}K3WlE&7UM6aqpR91gt%+$2_QdgVO{-Zkv6spHB?V`t=*(VT=^${Plvw9M-$4iee$&o*fv^&;31&pJO*4|=`A6wUY%s<i6tZ>>UItQj7|jx479@yk}+l(T8ar^aB<_aKRuHm^WZ%B3-q#WV#*ui6(aOB=qe|I8jar2yjv=A?jG*Ad-p(^)V2c?C>i5u8DVb|WR)f}`!+3y20Q573*|`+B;miZ(TFeHAzs%y_Dm8nDK#aQx#*iO>b)|_fn};^=<*^%N^cRQuux%a(@6r&x)*h@O>|LLvE_E)C=jR0%IpsLRLSKZvgg`K842?X+eF`yf%*?wd|hlSelyq>sah$?R#y*-t1&0F?1s#Msg6I53r!)BK26X(AsZh*0=!w^G%IO=MKSf5Jytw!*$MGwEt`669Z$t~{k^`dQkZ~~SmTUH@+b!}a6A%=Gg<S{pG4>$k@?TRHD?xEnv0~2hla#df3&eibi*G5$*^x@Yty#&zabhrAR43AqE(Kk;m<XzC~y!cT78BG_mcR!yDJm)e}^8031tE!XUMk}#c-2e^}}?s=-e%=To8a9^g<h5+)ch31x2)h3u?2wjYQQRHpat3Iw8Kv<6!UJVJutByEa?0<k*BOou^*pF^c8d8E%q=ZUO#gY*2JEoaj1ulc8T4kqGf?w?X;v@IM=22afc+x?D*-Q76Q!QldjBrXUoM%T%aQx3Ri3Oou2n>hj|yv{anzTNI~Q;Ho|yKmK;+BL8XO*$)}I1COmnccXtgum5@bEb5;v6iD}BKok{jxgh)uBUA@?;&{N~Iq}t%NqdcES9iB2n=+42c$(_z2zn&gB&)WYqtP$HNDJ`h5i>ZOq}$Gxj-3bEI^B%Tw1bRoKjQ?n!n82@NPU1BeQB0QSJaN(RhISRUuCr{??gC)P1glr2YH1?0YAe64A_U&9z*!uCo$h0wPLxr&KkJFTvX};-ru-;Tcd|&w}(dCF2pvHWdR##Pi4E{>E*dqTl10ex<0dCZ5Ty&lUBn0eU4!v&$gyo@nX2Qc4C~C)_{B19ynb~+?SR{swh))s^J=>jHZz|gt`MCQCBrc^0D===q~V~@U#=9k7CR4N!>$4#mWlm;-!$^QN8FAs1fO0V+4yb@mKQRl|A2(vG%4O5x-T{17t<b<TFYgXwA7<u<rkQ3<EbH9<u#=n|PM?HH<M<Y1&Gg<b(A6$N9_p?zgYNz}|S&#v^O`F_==N)wyb;g&@~We6O&WS-+8#BR8@t(bJEb=rj_L92kyvcv*q)IDyxnpwjBLy(8#v8|$m;6Ofryk7wQM@pK-CvO<H3_>JhhlnVebWt+q#){i9wffc0-V+`boi=gdtZmdLNr6Jm}^Y=oJLDS?%Kd_2kR)9Iwpat3<^-dbsiuzL5z8te*;Q@QFR5OI32dEXt`B4$6bnwzq)vOQW6FCYU0Q0Tb>IUSKw~hekz~MClwd?ofIA0b(B1`Qdm*yDzLwO-ZSm&CtePdp6Hem=F!&^#6tVR!j!yu~7!&!i0Ww8s^a5TLb(v?+6ZD&g77?-nqOdeLT)di~>H)Q|k-(gqr?E|e&2{N{b-ZKgh;${Ss$Z4mCsun-m^*yxt`X8fZzjq_;2B0RSDJfZAS|M#s?{#`IxkT}ewE4r7?kvB(;4__A60bbFS6p`rHt{IaQ=Gve!kU+g^CND0lL-)1&gRdk9OxbDbB&5CgV4azG`V~^Yoc|82)&3peRVo*$=JXyVN2x{;|1tls0|9EHUf;jg_PuTQ@tmEQ4ac7g_{rjV7LW7iYl&~tTir&6E1CihDCVzLs_TxL;rH!Y}}-p9KMeR*MTv3?v%*Q6k#wA9g6~9Q@GN7ES-$-(L)x|*U}`S4IS+EootE1z(RzD!CR=(lye0NXtpAPRX}6S{l7$kHRZLmSVS`&Yc2$l!BUMR2DBpvpN**Iz~uD+0%xeXyDNxd&<5C`mjKc|*a!yD77mb+716@@LGu_8>T2er>#x|f`Rl@rpiyn0?E#jl;;JD}`;AN+LlF@-?y90j4Va8rnSw3iBJ<u}`6SFCE}3aLtyo@kds(!Ub?TFY#s})gVEC1u27~;q#pJ|=2S8$KCWP^7(&dmFEBnDLlNi-?X@=9hKdj~I#Os^RU-`*`;EM5nVW(UZfJ(7i>Z<HvKq$(+?fKcLb99Y{$(Ez0rbEnn@hN5;<_L&>NavYgE@%-O|1#FwFqENCMy3ZDYi-<m`UK#k=Gbn6{o^UyEvCM^J^vpNgdpeDlYb5Zq0|`VG1u4^)DSqnYx$2DFf<#F5K{Bps{fk6HQrG{cSZ489d*ol+0Fg&X|8QaU6O8EN@1^>_uKT4no}hh$nf%)t`^_-(D1!LwgMTHzzelhXyOc)egaf30MZB>8L;atI9KvI4OhCWCT2=jrj(Lqg&9<FBu0k5cRy}o33qlyyHCw-tGTY;`}}TIn?4GHIYAPVB!D<DbQrc=7Y0StP=Qq?->vNY-CngF^RDK$clXD}zh>-rT+YUp`C$Cch)#dEIpKK%f+M`rW;N|+5;dv>B0d42NB`>~BB2W<3!UeG!j_hg0B|OB$sRCiaYB$z{Jh^=J`+COvu`Ci3||;feoPr4+ls&E_^r7y)ldlfP2<W8hveE7P&DuMY3HmV#kLsqsKL{nMv6~=@1Jne^|GSQGXEoT(tOX{Dyhmf_}lhM)RgU?h|;0~#uAW<K~Iy%JxWx}I$*L>gFUFd$HQ6oSgqOX5f*wRkgnyeQBBaUS)bMRlRHH=#=z9C;MP$q(Oyo(=T^sfpx9Sv!)^PFV|0Q9BKV<d|Eol#t4om)b2jV|wXi5Axpa_;^6~Q`UixBm#bCK52_B;wEyadLeM?@fGI3y0c}krdEY|$(sTjZLvONKvC{~U6bH4{P$a=WYTp0jxB%43vOXXC&P4qS7%vFwIBV=d6r_j`@nXL%<NRo(dVKIRIt0>+R$s}J^S|eOmyI4-{ZHm(zDj{B2<)$pT|HI+|k0#WGslC!bfH<MH?phF)%<N@$0;w_o$IKKav0Gh}Xb}Qc0A0A<ynPmr9!O6sAy~s>?=94VkV*z4hB0>(zvP0wq62=+{K`0lB4i;Xd6T_2gYe$`P4{aR^TI3EIV&$jnU^{sSoJXCd{Bv(7QC*a9O4mT9$r(a8&_1FR$t~*aD*`k;*cuem>+l4{?MaVT@|MyveV>RsjYkr+8v&KTUE@bEio)-<w|oN%W?ITs`iW_O3$!);yZo)GzIZ}7UVRR#Xbnq{G%&({H{h(eVWSY>_(%J8*!Zw<Vm|e6o)sS0fvh1C|>6CEF*Za$#Dpl3~*2NW1M;C4V!3LEviji<wM+#hJBUU`#`prMLSAQxU|<cmZvxjGoMd^JqdnPqA;FYm$zc8iG%<zfW>ZUU6b<6lvDfx)skW<kHN(;6YM4so{+>~f&&~1X>Z%;p!JYVea=^6)0eo_r-*HXU47A&h9&D)CZB7Ab+WZENvB2XC3_Ew6*IU|9~#1|wx7^?*LmAMp(2Lmppb^a)HpeJbeftCBlL%G8yo(1(>yv4NzEF%_L80qH9gNHBtm8)Ku?3RI3OC<jr_&+3&vK6QYZ3_UD=az(#@Q$z0O-LgJMymL1Hn#K&wkuXFQ?^i(||1xhQI!(L-SXH8xlM+YL&gxQ3@jc(Q=9SG6qqliQgfhW?#=z`y0Cb5?R0N^T*6eRSTRZcR|uR^})3q4l^KHI6}(>z1;?r5QUaa@ZI(Zy>d?tW(itrzIT0QCww#xoM*TWxyo&nYFZN2O%Fi@tLpMgtgG;y|=mZtl5)CyivI*LgiE+?sKj{Wh<DYmo1ir6H#xZM2^f;z@041SN2n?X(34c&OMx#TQg4oaBW41pgUlT;e&X??kNLD!B-YU?52Awg7&^5lm5C8{^A1A10sTT?oOF>b>L>snrH=E<5zO3q;7mG=}pfV+m?J8yG3z~<<rCUV2|?)(kpwh`nEk^n#{-3F-%K1ilxNBWUrMc3MBx<tz@!lMP>cOPFB5Oz3icb1)ujDoTz6=&b?z!<(|T>eO4e06WYU;Bl-q~Re}Y(uM>0cILP{=+Yh{M&nrgdPK<zsumJdAt`+Yk=H)@$m(aLUEQhWg5RCD>VPt`K>;?4}yz2bGUsOmwzTGGZPY%9b?pzkiJM=y0SnkUV*|v1kRIR#!_|r+u>UkM|8`csf4uI~Ztw#6pU$HN2dYwe!lOyuySz)J|c<W#u6mJ>9#THMeh!hgDk#jW^0^7)wn|vbAMJFxzG?gCU8+ND%dTXI&+RfV9qftxlbxREFF8~%-H4~tz*zL~>5Hfc6PAQWFgj*Gi0WbhD04)F=F(R@~F%TRQC;(^#!|TqUebv>qEqTs4>H&kWEOW#7X+^I^u2>un6-A!6PB8%nu?>W<!^nulfd@0sc`c&HZjOY6vs`IYdu5WjRgHfkosL1971A-n)ocelkbx=zEEaMbe(2K>;@J((*u~J0Yt4K-mW88E$1~aC7s==9OW66=QAh9EOwzO{0ricdTEv2^;0+DBT)L#qihQcMLz-a1mDr8&XTropR+#5FA?RQzw8)h@-3@{xs50f!B&FpNK?GrNmSk~QG9n^!dSakN4pST=2?!yI5F;c+U<8IJA`*y*kQ8eUuA8w@87s}Xm01>|D797-DvvJ;VUWrjFo5vPv4#!*y0E{BKwBu5rmU;|lPwKR^D%7hC}oKXnQz|bD+>#%u|h(>4Kb{-uuxZgua-CI($uTdrI-<vg!if&g!KXGRKv!WjIoMiMR!Qcjn&{*p>k^2)(g$wE}R$cP``Pdp<ifq?1(*KYgUnV?kg(|rZb!$L75(EAb<BH(##MFxoZgx+INM&&7B}`h>}qfthvGg{rU#2uUAKi%Ic=oRiBrBkf_*g0gOvOgR?#xe$1`}fYNRp32{ok0Mvdabh^_q`ek5ui^$eip>1*~-bKYq)Z$=sQqdhPw7&Y`Nk9{IS&t5qODSk14Zw+B$2HWOcIrqeyeOKjUq99uJtCU2Pu<iZcwfFy^W5HcAr6Mm-|M2r;GT$HDA>D6DkZpT#Vn!O*w|GJ6h(|_BYLtF;-aOIw4TLJj#CqCzX6V!o+_x1A#kZA!=}g@;NCRfMDgNXOFni2x`ft`Gg9mbo`&n{o~!2K;%G_2FfO1<9^YYdQt-8OBJtFQ?W`;z6k#L3%JM9Z!gif+_9jZhOJq9wPs#QrNk)vQdz7%fFRc2M2YU^mja)otp40>SLMI(+=WHb9-2a1nx`>%(qfVft{y!WEMt_bu1|+4?#0<Rdy8;FfujS&Sirb{}1bJpoh?$HP((1~UQB&?5(QK4%`yyW`_%K0TIzhyfF{pCGp5qeH5o>uVWI{TfE++7Q9KD*|@Q&nQW_QvZ78WSDEkICzh<8CiLr5+qg1E|}`=TO=Kq#w@YI6toZzBAPu1zs^!Ioi~j6Qw2SOy!5`zt4`xR?j#!Mf2ZADyVa9zK)!(nZoF=yZ;RAPOgDq1r%4Ik9e4r+Be)ZZe-pvVfBf;E#f6k<kQ1g5WWZ4Jle4#e6TtgHfccXcV}Hg;0Snmxd|vw=jw63A%t#C-pR`@7G4D9%ItSry3Ufna-W&*^6HX1B)&wZ)}h5@xb?2Q+UT-@KvB?OMc5*uD+RK@Ym5Zl37elJpG%yctVe5O~|b`bQEroJgb~*pMd{8Vg%4VJAhCv;S?+qp4B~0N|9a%1}v(^WH7nJGwEtwnU=N(lV3IhAFXA?F)&;f;6#cQOR+jqgdBjjIlln)wxY&eJ+knvF}-vhvko~Dk4u_FdU!bJb~-Ny4N{Anf4#qP-Z#%Zp3jAR4u?fxr!5R7MT1pD#PN9wS!RccZ9{WFKPWe!Xa(`N(}r5|9Yr^wHum<qT=hay<KD%6bdJa9vl(S7(a>*4@~MN1O{}3>EDl(G+|cy;=mgF-(&)_)CgdAsvK+mi$wRYCr2qsnDIz@Ri<ivAN1g`h99clr8FE6lH?ydJ|D-yQM_uu1bhw!~5UXVk082O@HD6I)&w$4uFyOZ_^OkWt1iRVxk;kmnIKvm8Mx$z>lU<y#Ae6xYZaO%CsAhP`Jiq8zC1ftY%O48m+m+0HncKy)PkbYVlo_*${AohB(R8R8!A8pIW)`<W_>&_bQy=PfciH3;)Z>zfqd9f71k2mbVIJkO9md2E2PGdcTFKbhVy*~#Op0ogw`~&ARnpdcokpXoa0R4_?HRO+=QhK8gaCOwyV6|5;m)L!xZZ9x$`xCjOvt63`a@q}0l-3ykM&WVu>f}dh8<8%k~UBYpfmq}mq13RAzGJQxoKw!T32GlEL&@S0CfOz0JkDfXMq5krLd~{1@jFI7#b)eCQ)7Gs?6_-X53X&N!Y~9DX3E13b&A=WMTGs#l_Ys{ufqs)Ac8oiQ%G(X%!~Z*zfg`E5(Z5fQT_e9j<U#@Qu~M;~ATy+UeezGa9)zJ6Lq<{C-vGon&fS1aU;=ZAo#ZzMfkL&GiDbVvl^c4$(7}9x*<S9ipL^%iiGJ*=uO_H-1sByLA)?UE75|N2X^cD3ooAJ>T%53|2cFe)y#)_o>UWpt+Hu-mr#|<ZG)pXcq107<AzkSvq!Sq7`|j!;#@%;Y|sLJZ)L&-E1mtDk;2MSz+?@e#;*NV|EJbbfMNo6f>uGAM+Ha+c#t4>5g_iyNsufdVZ!om(SvOE$jO2Zk16InIU@>Yj2Tclx*a^{${MmEXmgMI$4pYBf_bBg(qYEY2}nNq)Hf%b;HCXDnp!x^+t*KBAGuUSL@7*c@d)cIa+m6wjB{1C`e#%C<F{p;Nj6?A;N=&g#ZFT285A-fIN7x;BG}83=9Mq7I1)qg#rc;7&uVKwCEg85X4N?(dTIXV-;}>7>uF8qsMYt{E|>#HHvm|-&d8exaox`LV<c2`c%(RHFzZkZ90)DOnMi)Oj?9fqsbI~Sda!W`iYB@zN%O?g!Cpq%WB%OQmVAb(A~%Zh>WOYHZEHOA^`wX!T<~kp9-U~pkNuq2F>LG)WFA;j+TTD!%CsCC|C%C1z;c`01yBe9wIpe1t5gQKzD}#K9?8&S<zYhBUY@Po{-#OrkQrzie-=+d_+O|Oeu>Y(UC}SJoMjvijLd8Z%=dgsT64A0Cc%$LS}Ubi_V_#wv_1Au!I|yHXQ{VFS0NTAYb;qP(ye&_Lrt}NUn>x7DN}#W-AXI5-;pIC=c1~aqV2%b$iU0@de&q!iGu$!mN}=QxVMy8+q@M(?0g(PoAd}4|D2gs4)Bh?IpWbg=DSdu_A##Ok-6lMku2wanM$(RA4|4jmFZOh?>?`-tsRXZouhmJEvsiRk<zbu;RGeQWEM=^S0KOO1<h$ryd80pyPR`u@{2MP(2A52dy}P+r2fjkb1{=&Bhc)Kk6mr!;OCJ%wIBEK`&)8>(d<lF2ceTPR%>{o92v+YkCuuOFuA|^LnkS_*dMrW6FPu<?{ci`+Zu3hit#B9_%K3cXkamD**G(4Lbo#(ZNf`?>>ieb4SB)p<FWF6EBA2JRWRB4I@_DTzqGjGK*D{+ygq%(T4R-<8V$hlr%KavReq?%xGDu{G{Lg{)z^bbA!r?KHk?10Elw@M^{+o)k66i_Bi1WsB#}!?n;`*%mXB?&@0B-GPQU36~2#v!b?#6T%OMkrr+PLo#nE7Amr@-HWBi%T+O31QMs(-3ux^@A7&GjGw7zZmX=4`Fn#8O145CugtE0GBI8^|(fORc*}AcYv=%<!AF9avlj9Q9Fw!lm$K#T7k)Pqru}dQYYH&r5RuO9E&LCJQ@E_>!pzx06+G#94oMad$fOx@n|1ec&?0&y>IX$rmza&*^QNLTtm~iy#xpbkk{qYXnD5I5+^1^I1)h-)I_Jbgw#UoB*cX>5gjO2c56{}tT!)`)>SxQcRmIgTj&wAtGGQB+z5j4R(f~M7l98k4NW5On!L;B_f2SE0};wgJfnDV9Oy&11kT!q;AL7$%y63vWR%4la1B6_nDLbm!v!N%0nC=4dXh6Bbb0yT=IO@29~<q{lJ@&NG$4NHoh@lC;^c>37ETK?%Q?<AX6fKLcuh}{-v?XN?qH^|YLZ(chn&r=sBwk(Iov^4Ce(ZFAPIE*Lr=GnK<-aZUKukV^MNV@`7<xG5Of%DYxO*%;eqTtJPWdE>@P#z4y-{w0>_S?fPF|e1WM6%(nwES>xvW7SZpG{(mS=aGA^fqwT!m|u9%HWu}0;coj+zbMh_g4EMIdke}^kFi^wV{ju5ED(M_g9))3C33iRdUsiuhJ<HSC5k)vT75Ah2s<n!!haPUy-IF34oYK-})vv?HkKL6ELsG5y;r)IF$gcO`^<Dew3uYjJ~@wB9$m3Ru3a$Xb=db+P)ltAUO^xKbGvoLfdGpWYsKaxF!^#M4S=Cr+hFPGv34gJ#^lc0oofV+mFLZLC%qEtn9uPmisueEMq-sFl9(Z##o0;uCBkZHd}+HhGe*2b;V`fD|KCEZod88={+%SlYEiSvDm+X3Ssu8MiOJSUfH;x260i4$xrL;u$bUYoXmkl9l=baZ`XQK+b^=nI&Nj$qg2=^GkyW$$pgwOm;*72_%l@@*@(!1#xIXVzdsrCDU9`zh*wfBZ)o|yKM9Ls&Jhj{j~sttGsJaClf4)KorV5||6z&%VTfUW6sGtO8!O19U6>a9?A9cF@`H3{98m8>l0#v{wE*f*ZP?N6>w{HP$HaT*Q~aZ*qIw3%qw?4CUY7J+zP~t81Vo1~)2<Owde1g0e)~*$cAEI3e%Yy!XI$fZ%X$5OT~v=v8VwHuV<e)*25}*k!#zxNL0EqXQS^Zhqz*zg?T}hoWNNPMOB9EtD1q-5+qhAnmm4MXuJDU#<;8^n*=_?uj<|E;geZdFh4p&W<5GahOWXHXK?M?I8XQB;69dO7%#0}dJOUZBuN!5h*gdd4D~w18v#PdEfIyj+1;)}>ATb{=o)PL!6nI9W*C89{9{|b=+QBrL&&;LPyflw@d&IUb#mb(6!|UJ<(~$F>Z88PyYv&+QrI!i71=JRmOtCgauyCJxdRmECZ=VELF<@g<9=I0g!|EM)*w50|m&y=x&T5!dA%oHHul$=UvyZL9wJenY#lbpC)jAy94)798r{54=CngZ#jGdpqe0J@TBfizt^t<T*+IW8b<{fV@sWzyOIt4Nm1bGx>w(*d(AmYXzPp20hwso&M*<n5;F65D(bkpFH^T|LM0o)R*2f=>XT;C17Hb9?SHkSNq;{~5;DJqOF8_6Gz=Z0l`l~GZC$ZW4jv$24W9+G1ay4137lYcJZ@gZ=GCRCMUdq75OjaI_MJ_)tnx^Ko*yh#;>tl+vn7p8O6Xn@38ScdI6=}pzw)mF^O=U6&`_#x5N)U2`CdjL%y%jILcr1@C`GScfO(Eu&3R-VuVo9vGHUw7arXHZbziq@88B8^=#*bRo|(_SJEvc;o@riNrRAb!q$!))wqZhq|wrMb4+z(&&ybxg7MW776TW{UPoEm5d@|Gh0Q=vw~$@DX#A(!n?Yvan?Cw8MAgI)5HcB;a-pEs&sO#?FKm1!($5HiAiZu0^}T;b(57vVhJY#_fIfY2#|xrG;NKzrg%RMnB1XqcL3AGZqD<_E5U072Pb+gOT+$s_c4QxQ+#^m107|0;W>|RD-!@YT`GK6-Vq;_Un-!tidz`RJO0SP5DBO_a#DON)JE20e0mH;+Hz!i;ftzO>Ez{y$4|9{_Iz4%t6_62oF#5>yV!nO=X?E6FZ^eUGVkG<=Vr>27)U;469rSkt0i8N#(YJzSvD@TX4nAjG^96f7*0l_O~@aaT7j?5J+iaK@c(};y-^SAfgFaLz0<}AY0&9iR4r*bL4RBVs?)pES8Jh8<pgDy!Jf;N)JXgdh>0!M$N;8fF>d2MJgoSK%Qi?cBI3o(oi9>pj(9=#3Sn0U1J5*k6SeLkI)Urf9Bz;B;dcw2o03%QAmoU&S@jR6-e5)io>t!5x0D?WqYJ9IWiJW{r(PB7%A90nW1%H?Hm7M@~7L6{1Er}{&41iAejJ7Uwfk39Q5`w?WrQvuoLG{?~xi5rYC@iuOfga5boCI1jEn9wR(t?&U)r&L9)ERsX&fMJw8zKIz1umT0rxCVa_Ps%=8v}LNw;6bHcD17WRm>$r{a@!m6C1w5<d&<x^^s$`oCoq;%=bmySLom7)FI{o|gZjdCM&wgh#{z~>5l;UA{$dO+1i{Kt;<1Aaw#cK{!2mX?<ljKwF3($$0ptA2I|pe-cZNCmPkVFIogu2X>=wLQxxrv=^Q$NRHoMT6142anP+{H>YG9A=YTAH{p4sq`U2cl{-5QyLo7EV|Om3-vsZ6>W)>trIBkz?@zPu%{jItH>QMwcnoNO^y<zj;h4VATQfCv3Q;T5d52B$Xu>WCQu-`EYy9T&O;%$#ntYXr4W83bpfnpguEXT^Y*B2E4(u<ExSvcg_u~Xg6Gvgd;Yc3JOI#$RZ=@@7Lms;0Z0RqK6z~Prz$MB9gn<mBlRu5@t$C9K|C(}P9Fm^x6xkQdm;B<M$HKb?~;30$K>VB2yn-@-NYw1P6D9!)G2(}YEt5x@(O6iJ2dnV_-fzv0oXieEf6wc{1Gtm1*aPM%TqT;-C`k}E$Z{R{mGljJ2P&-iYWAU5IJT!exW)Euz$8Y2tM$AYQfId`*DAJpl|hh$2<IQQfxeD5F$lwS!W<=X4pweNJTYIa312e-36fdLjkVH{laWko(o|*b88}$<eS@AMu2{~%frCMGfsX)NE?+@ZCyzYqgfv{xx90(9pJh?zp;dKh`DNqxW5_hAnrZicirp%k9_x<Hh`_EHGUQTAo2`I6e@`?rh(w^&j+q8A<JqVsB$HDENk640~aNb;A5v3$3{}uY&E<2&R7EG`rZXTwW^vOR^j*p)|5aA#cz)ONwnuk7i4=0jKGhO(?VI^%o+BaRr$XZ$%wx9hqSb-^sBz)(ICp9#O!pKQQKuF@>VodMazbDQ>Pq^0VXqtn_{&mN*<?(M;p&@cP|eqQ$qm}VmX2x5}eZCs80Sfw%t!v=$3`W_og<0Q^hJ7tp<!`n(!S$%^up)z|=tnjOn3&{mCfWwTJcHu&932)JFekV{NRgB7!uU1&5-N0z+A+4wU2wWWJktl)fa^p&()(K5CDUW(uFeG7%_dBqPoz1LXT3L<~(XK{6d=)4uQlGnPfIO8!+ASX|Vg8-Y_uYq1-Kl%P517CRVXJQ+_eg|s3Zp8DFcC4#xL9e8psETJG7xy04pamfk>Z#8y_@l!fLNC7@~<l_y7)Z(_^^7a8n=;kMrAZ2d*^~+<J^EFee55{0lT{zwKI-bW5!7bsdQBg;O7Oo9o@ez5d2D)P*X^;+UF^RSHY055rMFWwUNohhp?`Fi=yCZucwrq(uYjHtwuNIUC`wv|{z%PCM4EBKnY{V05OV%4k=FRQt^5{u6B@Fp4EM^_FQP4_TWRw{@x=kL8zSEr{cLf0cHj}8fxN+uqK?l@u=93YwHSY$Q1<LI-%G<?Az-{>qm@Dnv12B|6_rTQ@<QmfPBLO;|AaB^|g$l<77gSJ{*Kxb`YGrcmXkZw?+p(a*<3S`lVx!xeOU~)~TlLEmvYHqvfw_%*e4&!ij7E1-iR1k>=yhMy9U$dy^@gQ3prK<R3xd42fC(WK_>!1&$b1E6L9`TxqZD{XU?S^9fbvN7z?H;DSzVI~%(Hg0<1wElY5b21p8R`e6~72C-x00q3YsSmS|=>jjl8H1C)iJUk+W+ZI_jUbwQG}U#(a)Y67n=W<D%fEo{O~=mB07m^Oo%y6W73Tm-rqtEuJp|4vel@OVymc4>;Tdk!YEiIV*q+A36n^pDKle)mav<WWXqh?0X4^8gl<)-rr<G9*-QgRLAaCy_t1@!C0!X_c-4*uY9sa=R$C4U+?aD$t7l@=LNDvJprD&3uml;2*^Ae^xS>mt{PF2MqiMw9yqy|&YkRj92N$q%#f~^Yb~IgDoswfwGt$B&AAw^b3~8_#*6CAg^kHWY5Cl`sY}#D1;#l}yta?&957`ET+hR)Fp@sfc`P*&DNql}W?V*KVt0C$W`{LVx{wf$+-pKHbv<mrGNup7qS7j`B!&ng7V~dmev%iL`3Y9PSbT2R#w9u;g6Soxlf*t&$gsADQ2FGdWH`G7P+_U=-v;U_+X>bRDwd%&j7wjlJ`z@I&P!q174X8R&r2S1d8YyNK}WwYcH!~Q!KN&I#|4KXlT?jN!wnMUZ~e%3B;Gv$y`HVUEBk!|PIXdTdSy77TN*w6FtPk8Nr_iUUkt@7rGQGoSthf$b4x>@w02oL#D)$KfJIR~wpM4pk|BK63NSLTmkBdTPBLkrbv;<Yoh0LyfL;=ogzgqoq9kOSh^7-b!_y7{L!jDBX$1{}HwaShoxWYDYs*Lx;!A*=y&*8wmD>{V^qw?Kj)#UK-6Z$-cf~(1o7}sF-j3b_es5cQZwo&CzB~<QWOAjBKAM4FT5@pq7n96SrCwhaPK4hDPRI+d2EzA2E%f6=Znk71q!Ai<!~!_vX&7JYUFM0Qh!1Ky*r0R`@z_5fv|M|Ryz4vPY}m7%Kt}_kfDb#s%UPcCP}{l5UG+R{Ip}j`a1Sh~dWD_%b4PJUMu4?!gafqWZ?4}EACp|jE#T@PJJI8}|D~^Wjp2e_J}$bFG%593aLL;3t7qMz#-}bn3I6Y!UB{jd>Uit*GUC?$jA|DgSsMW88n!)ILTQu$C`9~nR%7+hSZQz8f;QLCH37E60SxEB$a&kv$`SVSe(f@CiNnBwoaVyub{w3SE0_b<g81Rl?~c`aQ<<I#IWAJNiVt6_9;1#ZDf7oBSHE*ySZ*SnKh+u(<qw)T_G+K(1UnLbZIr0;Z#KG>T$OoF!|l0;1j|TEp0&lg;JP?Gp-mO~1wVRTf!YAf;f22hCn*(!Nw<%#9#|Ho-FnDic^uHyK!1!kZ#`yIvhVODV@{HM3wiH*OBZTnZ&zX2wVV|qV12<=)=)<0-Kq;@M<fSoQKLC>wiH>wwRSL3`G-WIo3&OH_{$pL>Fd%@l@5K-sqyLTS0bWj9v8F9JLhjWO2wNS0IL436UlFZkPd+HT_cy6M!H(7&|6uP4U`Ei+Ysi(XcA^!Uep5}Ni||l2~m#Ncgpx{G!RaZA%0lWN#<7sy=*ig<d{jIB!E$9U;O3%11D~yCN?nSLkwAOYvxQhF9Oc1aal2xk18dr@a!L${*g})UZztJ&&lxpk5*}R^#!z+mD&*DS-t1Sv!!wQ$g!ax`ViK(Z>kLEBptC*DR%pG8^wz~(8tDg{AI}+dObqkyl6(?Sdz117g_j`Fd`Y0f@>TFLaBGz8Rqs$BRu}-x8OSJu4t9)n1GVK8*MA5O5vEu3xIi=;u(Z5IHIqIxS+p3W|EP&v^P03XtcyeOm%mt&_s6{IYWP(lkdp}dUNba?Vb(YyF^4HO&_=Bs-m@ZN(vq%eY)54hw7I>4Q`zy6rv2_^BjB-1pi)@1*)RWPo9T!Mx9U(aN1OqrE#>Vl%N(emR2l7mg}-wc~=x%{*D3FVc6uVqVZi)4{uo$9UXd${wnvXr(K89^O+OQsDW5As6ZPP0RR91",563357),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",14554},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",151880},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",90051},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("route",function()
local spots={{"6 Ave / Rockefeller",-640+4.6,1300,0},{"Broadway / Times Sq",-1380+8,2010,0},{"5 Ave / 42 St ring",170+4.6,3250,math.pi},{"Central Park S",-600,20,math.pi/2},{"3 Ave corner south",1840-4.6,4060,math.pi},{"FDR",2740,2200,math.pi}}
local turned,passed,all=0,0,0 local clk_ local tracks={}
local realUpdate=flow.update local trafficMs,trafficFrames=0,0
flow.update=function(self,...)local before=os.clock()local a,b=realUpdate(self,...)trafficMs+=os.clock()-before trafficFrames+=1 return a,b end
local defects,worstWait=0,0
local maxGenerated,maxStock,maxVisible,limitAt,maxRays,maxPark=0,0,0,0,0,0
local reserved,boarded,completed=0,0,0
local reserve,board,cancel=G.taxiReserve,G.taxiBoard,G.taxiCancel
if reserve then G.taxiReserve=function(...)local t=reserve(...)if t then reserved+=1 end return t end end
if board then G.taxiBoard=function(...)boarded+=1 return board(...)end end
if cancel then G.taxiCancel=function(t)if t and t.done then completed+=1 end return cancel(t)end end
for iq,q in ipairs(spots)do if _G.ONLY and _G.ONLY~=iq then continue end
place({x=R.origin+q[2],y=0,z=q[3],yaw=q[4]})frames(120)local first_ do local r5,no=0,0 for _,a in ipairs(flow.cars)do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end end first_=string.format("%d (no body %d)",r5,no)end
local last,evil={},{}local pops,lost,jumps,spins,shown,near,overlap,worstStill=0,0,0,0,0,0,0,0 local on={}local text={}local still={}local side={}local n=0 local cost,top=0,0
for i=1,30*55 do
local c0=os.clock()frames(1,1/30)local c1=os.clock()-c0 G.skew=(G.skew or 0)+1/30-math.max(0,os.clock()-(clk_ or os.clock()))clk_=os.clock()cost+=c1 top=math.max(top,c1)if i%30==0 then task.wait()end
if flow._visibleRetireBudget then
local n,cap,fixed=flow._visibleRetireBudget()maxGenerated=math.max(maxGenerated,n)limitAt=cap maxRays=math.max(maxRays,flow.looks or 0)
local active,pool=0,0 for _,b in ipairs(flow.cars)do if b.obj and b.kind~=9 then active+=1 end end for _,bin in pairs(flow.pool)do pool+=#bin end
local parking=flow._epochParking and flow._epochParking()or 0 local stock=active+pool+parking
maxStock=math.max(maxStock,stock)maxVisible=math.max(maxVisible,active)maxPark=math.max(maxPark,parking)
if fixed then assert(n<=cap and stock<=cap+((function()if flow.pool[40]then return 1 end for _,q in ipairs(flow.cars)do if q.cash then return 1 end end return 0 end)())and(flow.looks or 0)<=8,string.format("ordinary traffic budget exceeded generated=%d active=%d pool=%d parked=%d rays=%d cap=%d",n,active,pool,parking,flow.looks or 0,cap))end
if flow._epochState then local _,_,_,epochFixed=flow._epochState()if epochFixed then assert(n>=stock and n-stock<=1,string.format("ordinary generation count n=%d stock=%d",n,stock))end end
end
local cam=camera.CFrame shown=0
for _,a in ipairs(flow.cars)do
local L=last[a]
if a.obj then shown+=1 end
local d=math.sqrt((a.x-v.x)^2+(a.z-v.z)^2)
if L then
if(L.obj~=nil)~=(a.obj~=nil)and i>45 then 
local x,z=L.x,L.z if a.obj then x,z=a.x,a.z end local dd=math.sqrt((x-v.x)^2+(z-v.z)^2)local p=cam:PointToObjectSpace(Vector3.new(x,3,z))local seen=p.Z<-10 and math.abs(p.X)<-p.Z*1.25
if seen and dd<400 then local rp=RaycastParams.new()rp.FilterDescendantsInstances={vehicles}local h=workspace:Raycast(cam.Position,Vector3.new(x,4.5,z)-cam.Position,rp)if not h then if a.obj then pops+=1 else lost+=1 end if#text<4 then text[#text+1]=string.format("%s %.0f studs in front t %.0f",a.obj and "CAME"or "WENT",dd,i/30)end end end
end
if a.obj and L.obj==a.obj then
local step=math.sqrt((a.x-L.x)^2+(a.z-L.z)^2)if step>math.max(2.2,math.abs(a.velocity)/30*2.2)then jumps+=1 if#text<6 then text[#text+1]=string.format("JUMP %.1f at v %.0f curve %s left %.0f",step,a.velocity,tostring(a.curve~=nil),a.s or 0)end end
local dy=math.abs((a.yaw-L.yaw+math.pi)%(2*math.pi)-math.pi)if dy>.13 then spins+=1 if#text<8 then text[#text+1]=string.format("SPIN %.2f v %.0f curve %s",dy,a.velocity,tostring(a.curve~=nil))end end
if a.curve and not side[a.curve]and a.curve~=nil then side[a.curve]=true if a.way~=0 then turned+=1 else passed+=1 end end
if L.e~=a.e and a.on==nil then end
if a.velocity<.5 then still[a]=(still[a]or 0)+1/30 if still[a]>worstStill then worstStill=still[a]end else still[a]=0 end
end
end
if a.obj and a.curve and i%4==0 then local q_=a.node tracks[#tracks+1]=string.format("T%d,%d,%.1f,%.1f,%.2f",q_.id,a.id,a.x-R.origin,a.z,a.yaw)end
last[a]={x=a.x,z=a.z,yaw=a.yaw,obj=a.obj,e=a.e}
end
if i%15==0 then for x,a in ipairs(flow.cars)do if a.obj then for y=x+1,#flow.cars do local b=flow.cars[y]if b.obj then local dx,dz=a.x-b.x,a.z-b.z if dx*dx+dz*dz<30^2 then
local f,r=dx*math.sin(a.yaw)-dz*math.cos(a.yaw),dx*math.cos(a.yaw)+dz*math.sin(a.yaw)if math.abs(f)<13.2 and math.abs(r)<5.8 and math.abs(math.cos(a.yaw-b.yaw))>.9 or dx*dx+dz*dz<6.6^2 then overlap+=1 if not evil[a]and#text<10 then evil[a]=true text[#text+1]=string.format("TOUCH f %.0f r %.1f v %.0f %.0f curves %s %s pass %s %s left %.0f %.0f sig %s",f,r,a.velocity,b.velocity,tostring(a.curve~=nil),tostring(b.curve~=nil),tostring(a.pass~=nil),tostring(b.pass~=nil),a.e.len,b.e.len,tostring(a.node.signal~=nil))text[#text+1]=string.format("  cars %d/%d lane %.1f->%.1f / %.1f->%.1f signs %d/%d round %s/%s taxi %s/%s",a.id,b.id,a.lane,a.desired,b.lane,b.desired,a.sign,b.sign,tostring(a.round~=nil),tostring(b.round~=nil),tostring(a.taxi~=nil),tostring(b.taxi~=nil))end end end end end end end end
end
all+=pops+lost defects+=pops+lost+jumps+spins+overlap worstWait=math.max(worstWait,worstStill)
do local r5,r8,no=0,0,0 for _,a in ipairs(flow.cars)do local d=(a.x-v.x)^2+(a.z-v.z)^2 if d<500^2 then r5+=1 if not a.obj then no+=1 end end if d<1000^2 then r8+=1 end end
local pool=0 for _,l in pairs(flow.pool)do pool+=#l end report(string.format("     within 500: %d (no body %d) within 1000: %d, spare bodies %d, at the start %s",r5,no,r8,pool,first_))
local worst_,wt=nil,8 for a,t_ in pairs(still)do if a.obj and t_>wt then worst_,wt=a,t_ end end
if worst_ then local a=worst_ local w={}for _,q in ipairs(G.people or{})do local d=math.sqrt((q.X-a.x)^2+(q.Z-a.z)^2)if d<70 then w[#w+1]=string.format("PERSON %.0f %.0f %.0f",q.X-R.origin,q.Y,q.Z)end end for _,b in ipairs(flow.cars)do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)if b~=a and d<60 then w[#w+1]=string.format("CAR at %.0f %.0f v %.0f",b.x-R.origin,b.z,b.velocity)end end for _,b in ipairs(flow.things or{})do local d=math.sqrt((b.x-a.x)^2+(b.z-a.z)^2)if d<60 then w[#w+1]="THING"end end report("      around it",table.concat(w,"; "))end
if worst_ then local a=worst_ local b=a.whom report(string.format("     WAITS %.0f s: way %d pass %s why %s follow goal %.1f wreck %s blocked %s node %d %d sig %s at %.0f %.0f left %.0f lane %.1f held %s | for: %s",wt,a.way,tostring(a.pass~=nil),tostring(a.why),a.goal or -1,tostring(a.wreck),tostring(a.blocked and flow.time-a.blocked<1),a.node.id,a.node.x-R.origin,tostring(a.node.signal~=nil),a.x-R.origin,a.z,a.sign>0 and a.e.s0+a.e.len-a.s or a.s-a.e.s0,a.lane,tostring(a.waited),b and string.format("at %.0f %.0f way %d v %.0f curve %s pass %s goal %.1f why %s wreck %s",b.x-R.origin,b.z,b.way,b.velocity,tostring(b.curve~=nil),tostring(b.pass~=nil),b.goal or -1,tostring(b.why),tostring(b.wreck))or "-"))end end
report(string.format("%-20s bodies %d reach %.2f | came %d went %d in the picture | jumps %d spins %d touching %d | longest wait %.0f s | frame %.2f ms worst %.1f",q[1],shown,flow.reach or 0,pops,lost,jumps,spins,overlap,worstStill,cost/(30*55)*1000,top*1000))for _,t in ipairs(text)do report("    ",t)end
end
for i=1,#tracks,12 do print("[PLAY] TRK "..table.concat(tracks," ",i,math.min(#tracks,i+11)))end
flow.update=realUpdate G.taxiReserve=reserve G.taxiBoard=board G.taxiCancel=cancel
report("VISIBLERETIRE64 route max generated",maxGenerated,"active+pool+parked",maxStock,"visible",maxVisible,"parked",maxPark,"sight rays",maxRays,"budget",limitAt)
report("natural taxi pickups: attempts",reserved,"stopped",boarded,"completed",completed)
report("turned at junctions",turned,"other curves",passed,"came or went in the picture",all)
report(string.format("route traffic update %.3f ms/frame; %d frames; defects %d; longest wait %.1f s",trafficMs/math.max(1,trafficFrames)*1000,trafficFrames,defects,worstWait))
assert(trafficFrames>0 and defects==0 and worstWait<=48,"R60 route acceptance limits exceeded")
local mn,mx=1e9,0 for _,e in ipairs(chase.net.edges)do local d=(e.count[1]+e.count[-1])/e.len*300 mn=math.min(mn,d)mx=math.max(mx,d)end report(string.format("cars per 300 studs of road: from %.1f to %.1f, cars %d",mn,mx,#flow.cars))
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
