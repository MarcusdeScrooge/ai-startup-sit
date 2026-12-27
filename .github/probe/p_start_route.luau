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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpzqHg0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X(*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915cs&m(Q_%Hp=ua`Zq^Qz~)y3XorbH%lK+H-4ZwO3P2ZSKBS*ZA{mja}F7@wK1nf2~;K4u7?^`@ht?-u=fmYkyU*>+tmISl^D)8Dg`R!a_{&-~+A$S*zU}1V_?NVeEHklVdAsm)5tKOk!hNNN9!j5cVAAC#HnytQ->rHz*Q`MA%2QhT<fbE7}Vf2^a<dwl_>(u9j?xdy8U;l^IiC-4h(iSg4*Gz2u7LUyQN)?ui{qoS#`0YN}8~6xm%=|Jqgyo)r}mi9(_jRS9c2L_U7M*Re)H2|e;^eXaFm_d6&SiuJ-0&FIb5V9llD&I9S!>7W;IC%(wh>uk2Ox2sj(5N~={YLD5%liG}}|M#=S_aa*KUy@r)F}8DiPo8uV<XW%prWCZGN4oSJKlYpD2rVI*sZwQByCa?~);H3Hbg^V6&{Z2I4hsW9Jj;2}jK-P6x%REbvzw8>^v{oaD~d%7dFhKY9p^oo@$9B@x_aNEaxN#MH=S#b|F@g#7;8A1Y4OK(Y&D#YV>y{#%VmFM@YUE%=h-`I(cRa&$1tS;tpswp+X3boa;6JNlNlsI8*qBKZwxCLJkRrLbiF?*XXDl0i)ZV2Kf9^D*R$&;y%k2C&q)m9FdMLq0V^<%Ea&&UX>aGUWAUuf8;fhj@cgO8pZ^=TUaoI(7b$W1Q<7S<q@@0q^Ir^qroYv?S<7}ioAH*vURy7<cXqNqr!Ah}I?J=Wv8eTEt=2zl7g1|kFSeP(o82~zbJrX>w%l{9=7?j>(e^Y`o4xM3wo>1drB%D@iGN;AGp-gt1DNCTb-OcL))!8ZdMDLba~TB+kJsP5dioga?iI0UURx}(v+29pvtA*x_)1EACU}urrOs)43(@v=7p~$Rf005e-s;%-j_sQ%N43jEZqntf>A{>X9g`>5sbS=%)^?ms*rhXeD<lidRcMDc8i_s@%m4LCqG6aEQM8AY!jv64wumC9jz-z3^m!cJJWQp0MvK(8iTO(hPK_DgE;=viQeL);SCCVB>2y#kdOfhit}U`&nt9N_q4knC+iaH1%v3S=*jb4ydoz+j;lbVMZH@>F7WV`S15TVkpaew%2Be^mUt{e!tsle6K7l|1)AE`oB1-nkFp*lSb$2P&ovz)k^j6Q8YR~g<_qtkJJ&(S|7hBtT)m@Y+tc178HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1M41$vlaI25=)UQI$v~Sp1*<^Ln6_Y2qI7K6s_z=-+apAn<qXmb#x>M<q!aAq*W2_O_F7rNpsyHmglg+KXpbsw84)RYwVxWGWi@kM$+Qix!oe8Wyq2A3x&Nl+=um-L;DD>foqQ7qMzuU%O?!IX2!`aO<_6fgmsuXS7_?gxyDhTPTY#<Xz24}<|)CfD3XL6`KZSq5!3~0*;ZJTY&L1)1TwIOrT(L{=f{kRrJMX(sHwf2d^hkFfg;?_0^#0dS7Q4rXXaF}mutw6Ksh@*aWC)n5|5eF(5{h6n9cP7ED6XIayQF@neOiJlEW$j|1;26Y%tgzqRc(8<MGnWrFWv0lV<+O=zM=TS0clxArujaDYJ2inypR;=7lCQ2iH#DzmHXRX_rfl38tUM^>}k!2TAX0qfSGFC3GnWhiU1#lh~<*kt86AMLupOxHFFF3@)}X#Bl|!c7VhD4g)iK;Q&vordt*J!qYOh`K%;JoK#&000eH*al4ZpMi~|t#X>mmoq9skUea!LBf&q4;+<F!UTuJEwsZ!R*^CP$3jab1;eU{4OQ)9Z;tWpGkb><%bEoDc1WnviMbe^b>6SL=b&PqKow%Z^{W#xxHqaBpmB>tX(9lHTGd!wF)PelR_Xly~o;ATNp%1>V-3_F4w^I5R%Mx&Va$J+r1+P%*;+v1wIU18o^yQgA6VM4r&)UUmVbm-SeX_g`$^XU3hHXB5xnId4%rWpl2;Q@b(TT887gmV;AoJt6RtCLxNW-J$;5c&ab<_$K3IPnJ4P2nSnc!LSU}Gh{I!Mah`hnHAvE5W&`+?*A{8ltBNG9dE(>)gLgZTksp`ja=pD+|5+m8_)UbzE^$6~SoQoCA#LOnIyqBFzSj9JAA0<MHgf}b>@=uy<{$onm1Mk39_G?bv?rMYm{V`Eo0`ceBHLlZfr3udiJq|u6s9OE%^uGe~m_2$()cs-zeZfQhA#E9atK5@82KP2n|v=fN^zYfPUz4`@Gig(O5jAr;b@L#+`H1MM-y}SBmPIN`l>eaJ@LnFi@rP@F&`pk?4kg!XO%vWTLU+f5$gT6c;K`wS<-IyJ>b)??&c0vQ5!Ku$iqS2>DU66k5!XOE=l5nfT@`kW0z3(?Qj#`R_rmeMzusZ9zqhiUBEQmZ+13E7u=6Kn-MmKY<9^ewqm3!THqPdsfjMCzi`Nf8V@Ho5K{a@hyIWlv{lyRSn7`SRfPTy+*1^V=kcS$^13yvL+tz$as9jAzmg0bgiPZCQ;`nL8F+Z2nqAT+OscDF*s_mC3Z5?a2g<7v(Zh_qsi*}ykT;CrlFls>CyG)kO4Lt19@8^jmoOnAd;htO2Ir-D_!VCNt-r|0pH)PD3N|Lylm#-@e<bjPni9P>zd>^$>MMTmS#Z>2|KK{NcSlF>8~M*UV#G}FK`=&ancLBQexFyETQfpF0m4r9qkY+|JAQRR$HYq!LL@X~v}S&q8tS`)aWEd})Gpgaiyknr`{XGR@s5Cw<;Gaje1y9dz{UOqmHUKjJoq}}=$qYg%scTgvc_GQ~M-frc4s7#4l(9b1_wJbflLBjn3Gy?M7qJhk&b(&3e8H6}0+lG0!Fn-Bq75lDD5ecA#P%rSKMA5UR7wt^Iz`jtD%{UteeO&<BA;v&A)LfoKR}HhYV%yhLlqrIhRck|?*yb<!F$o`S><GoX4hN?QXY7UMHDO1x#f?8(o^<_18Sf>?81<d%JDBo*pdpmgo`%osdy;j8^h?B8Zj^=G#K@p0erJk+tZUpetnU*!vPo4OFp{E*LmC|-P7#0~I=u5CD`|c2bbn8%lUD?Tdm=rPTTlN43EkN}b&lS5fpOoF?`z4L1ucg-Du8)pW*B|6T>P^HJIu{PytsJpPXFnsFA0G{;KZ0|E|OVmM5!gv%|UDEZoxo;6&bDwn9$H_Whx1j5TOt=6?~M!ZND5;V_gLozR3E_L_IFz31Q<Rl>sa?)A$~t?S+Sd(%cn&@=uJnKdA|>1Z)CjytdW$)+Zj9&trx5@iMGqDTQPknA|3CS!t?kDO*~J)e)T%Az4R7Z_tF?JRXtZh70yrs*nCe<FY8!q*U1&h3(0Nq;8VMPbf*U3YMcJ7m30nX8^L=KSk_b5q6%NOG7zg(R59bZ^ULqkTIPg8{MJ4H+l58;6J)sla7|>A;F|!bvNk$b;D8u-_2Py-V_m0k60A)T-!5VwRsOoOPW%5NI4`vGV-7;!_q#H>g(YsRUq#&y2&9gvZOm18J7afk^s+Ju>=VO0Vg%Z3^184NHo;bKv*G-%`o48xDT~1mnJxY!W`<Sz3DUR=P`_CNN@~IuN8R`3VENdjiK%w7nLBdPv+S4k~J6@G=J01@tK@Kw?|~?5Uxriq5YKBFuW!)d(V;fMlyo!nwQMbd2gEGlAlM7nO0#~WWr|lGu`-W>42bxCx&&%4E-fv&};w-%iXBVp1c`uu$t*zBL*?<4q0(oBBJ`+7Jdi}LP+Q>?3dhFB+X<p_3o!*sbnJOZS1iGDd(`Z<IQ#U|L-trnr$x%g~Y$f3;CIn(_74{Wes3E2z6^lKQRtvr1c&9J3D$;d}=c)sBT$vliqX&mp2;9f-QvzI}-j)Joy`@caQf2P#z0PHBM2QScVDSB7)VwyN7TLAs&7RsV5K@)hwC}RGco>#=QXs&k*FPBA~xQeNbU<^9_-;iJf1#xGf@wp3{q1XrTG<tVkj@8K2mlR0=IvLpea<zFR|td>ctSj&q>{s$;(UUm!_9wD|y79u`fbCN1O|fUDbdv6jmz5hGjIa+NAZPD?3hCq|dq&}Mrop>(PoX?#UQvuGZr!63{3cmfO`tliaK4zSTu`#L!b{f{J~`m2<Xd|TBU_pHhjys9TSh9MlRG@YofCf6$X6m9@_>CMqO8O`#;NznbO(dEd(P-_xE10{InV()7MH1NNH6V?<ZT|&a(A`sKbQ^%5#ug+I+G6e)a6e><RT^CSZAnVjpxipW-9=CVe#P*Iv4=ptR%LWH3&$DBcP8rzkkjxfaHFUk)a53+{v2m?>wW6a@-b5>f8baA*1!|_aj5tZrI&z7@BPT=Nj|I9q^~aoRiO4zRDnt20&S0=@;Cc4+erezgT@(cMI%VdQaJwPVP|#lk-3Rqwpbc8yni0!zTlXiT_RyvE_v@)g&OOwkvf_Y244RGs!rD{7)IdntVudb(rA8E4HPy<fMa7&)+ZzGV4DQq#(5N0ZX-o&h6+9qzzdu=QH3%h@!+r^4GX}1aaL!=Y309mx&~kkJoMZcPh6^HPWEBt^cQ+gm2MRoQ55qdP5{!LBhE$Q0-drtBBWGs8n3sQc0=u7{J-*S{Z!T=utT0Q@XO?}X4PXBWmeh%SXOh0Nf%CmD{nKV`;SrHR;965J$k?(e2o_d$>FSy4*<eH%lVxQ`lsd8yPCeC+4Xn$VM*{Lkpq+{f2Ip%^b)$iL9#%GrF$KrtDFoH7uvKh{VMMPEUawi<D<QZ3rWNyURV#*vO@n-Y_^5`v8{vsop2=VE>B*=qf6MvyFI_(hZPoa`p`bY4yN6&VNTH#Sl(=$49d4RC55se64WMGCRUvS!yTTA$Cf}x^tG<^26CztmifAaE0Bv#GU#KTmfQB+(5kBDjYuUbYg3%+f$6z=Y^!vfK!Z8$cRBNp+y4%92fIE=lgcdQ>P=o^f=+;;=z#AJ!9T@<+3E9TtOIFte2S`{<riyry(7a`ua{t2x+0PBLA>0TA^9BsDV(t>hxiK1#AoPRhN`!RYp8n8NKkp_j!_$b0h(b64?gD4@WAoPfM@!MCDWTNOP;b4D{;l=}t(90`ECvsA<CYgij!@_w>e4R#&-f;7;<KC?`36)ZSj^F*7-L9%hW4kDjLb(`15(Ul=PW5eH@#;J!e3seE21#e&mp96k&8qn7l+dVlZfXZ+5}6vw&nyMoGm~Wpf9B^b+J&2Yn|t$z_0I#%C|!N)4c_tZAdFWf_lP<h%w#pYvSV^GDdCn2DTC}XUSK(<vz)@r@rJ*uYxBMyYj@ZD9k5l*)^sQ^7JH^L}N?5>7V&zJvP&EUrFrPFmaQ^*|>Orz9W3W=tO5^NM)A+qLQZmg#!7lVC#@CATqDy7<HZcxX5PR;g+<n@=Uw%9T}@ofV~2+Q7Hr~8!|Nr%!tb!TEJj&N1-zqHt>|2B8K)b&FmR16R<9Qj!V+gbH|==M~t-~>3jAP66B&S5pUNo_&2bQv??^RKvyw;qS-I5ViJ>kmqwCsSelF7cqv`0hig<;BdaMgZAJIK=7bjor$oUQB7-Eg_l;scM7*_p@*2tjnT7HNftA;9T?p7y<^My;ZW(pPQ9~a9rh{;m^7E%Ye*f7wJiQGtYvNzg;gYP5bU>XU3m<Am*r5`IxXLanF33(3SBECxyn|M|X8tPuG7J7K8#jfa{d#r`eG2fuGMJt}(-t+X@Rnbl(fddK{s^#JwPS35<>)k=983cK77atjZ|jWEn-z64BBCW8k3*6g$;*RSC-X^MH-Lkt{>zmMKg5-V_07q((={fM(AAm<#c7JX->j+05QU_6JAJ}!KJ=uMkP_7Snv&ZBWg?$TXJJ9|k)9Ff;oAhUNf}LBHn>gdL9>14vX42iU+nbWPEYj;X&({X`?lxC-8=`__TrPrF&H3L<mE4Lpi75CMZqI;66f%q@7kL%g14|`S90Ic{FO41MO0ccwNRrt(?mLcO7Cci<q)5bRxEL5xE@=ac@-vot{*l43G7o|f`4OW7Tn15(v@m_u=2o2h701^8vO7adkREH7w$~ZLu3?OMTRWeZJ+8Gqb1v@%@il2QU`vL6#|z7?8J1dSDLVhcl)kF46Ii57X_fD;!T8>MZ=%X085UwLqPAOL^lALB`TZMpdrP;@UV-hIOhtWztgEG^w$MDf~UW%gEkdMmKWWHF8;)8w8Z8=`A`cItBe+RoK9|2{03uRIXvekB=leSv|2_#o~af+958bjMkGR_IVQ{>wrL{Mn7Phx_h5;=aP;VcAQkTXk)z7u{|8F&Q}qw5^v4Q%`#Mk~{D>H|g;5+BYa(fFSe{n>q?P_#$GAgCNaLo=R%oyo5($uq6E%|q+jaR0<8W&XyRZSf9$ikrHYSz+o?XnOa@B#qyYFeGRB_8(3ndaxTP{yUVgr1GY#u+03jD>H6@00cI5gySiY$&1CpKrs+pUZpo=b)UI#$6a7kUm9U*o<mdkif8XkARh8#Ni65<qUv@>}P?1RN>$fL;T9{%`q30HP}9CVCceT{x5lXHJ;OTD*3)F$~}^@m#5TUY}Hfh5L%K0j>4YyPa*+y~0E%>(~m+LOML^IvRIDz_RE8G`}|xjo={av?ezXxL)DHneUDxeBws^vRW7AW{JezS@$fV;Aw0Emikt_hXhIt>_A$p9?Vt+!!b$9^O0o}sM7Ne(Q!>fk#U-y4yZc|mrW;mo{x=;1)RgZe?07s7uL9VJJVLH0<_^b@yHXnxD|?tmkAI0hSqfQ9w*aXE)xlH3=79=%B^4SZbrt7I-oDBksGNvUJ#4_->+tnv%Xn)Sj@OtMU|BNt*R%E{MMB0`Y0o2Z!)fXxhAlh7R^KQ@4VaiiUZ1az~(N(2NKxyPBG&U8GGbl+KPE|aAZBVY$G+voLOTVIc%zIf>VML{5+_VY8*l+or@5N2>C*HWJiX$?@t2ul9*kaZb5oER7(T^NV46+eHw~*9WQgXI&-ODOu@eqK5Ldz98q*1R8fOd?Xjohl&F<JBBG>S8vyNoXvZ2>Ln+d_dl0J@eV^Ym5<u430Z9a51AW?+&OnYRM8O8*1;DmIGW>ZIYUE@`zTY|1k)%sV41gGJ&@S5M`_v3J73JU1h=fbx*b(rNFZB|>Vr>s}n!YhyULI@1ReBrsj-#3hTaABP=BBHr^%Rx(nv=+|KbMt?PUk_uvo4`7`zRmkA9DV{Q5w^J0{)MgC5CF~`?$w=&cc^D=fU-!fEefo>$8`Pp}6|egr(7?O_%=ML#bpWH*plg@b<*WA2`n)g76on!HpyDzuUhW%VsIkC~M~IH&`(3Er}{|{=`5g4RAVRr<-4L81@uIF!H1dK)=>v+5#XQR(bFRe^1V_;xF4`q{Thnibe{oZxde@<$#+j6EgNDL|Z7pB6gnbrzmH2Pidgn^!oTBdMkQTIRNZycnu-sO$X#4Yw?UvSsXa4Ph|@3+tzz>CFUmIaE@$BWcaDRuv+I*M7p1zXYdGGqWXCQCDNHaziZ3aq3|oz%5n)+#bG_pdH8Khd3m3@5gUrvH&W(jIXph1i%SFxKA?h_Nf15Y6MA+eM6AtajDEVq)|AkIpz4~vxMOiZll?K<n10>)QTmN2#3YKgO|y8BrjD{DT)W@qDCeEW;#}2FflGXc33^v1mgU(RT$7;zuX{rMy=Nyn<h;UUrALN+BeBHz`(@&o%c1B$!F$a1&eh7I7vylGLvzR93-mMm9odeQb;lz6=G|LQ!d%QR0cSaD&Axz2O+)%WmsmT7nM@2wZFx0G^R*7CkiV$FBn~jyPCqH3l&Ii8%m6dt87Ql6-xAErBF$`Uf=a`32!iYrlkn&%ar1_!=13mD_4?0sVndG!JRxv!X@ucEgYL`a7gJqXxQ^|(RYvk5M=H(MWO{+OL;p)ol4!4QjRE%R*ZdC8uEC~jRS08>dQ;Y*yL_jDI;jLeDLpK&4@2Bj!w}|-2WJa-V$oBe5pzF6@Y&(eW?>or7MTgO4RQNgIN$fyL+g_WO_+9UXO0>|U2P>!6(;F5gr^Su|4o+1P1s#KxIPNzr%4_8nW<goc=KkZnIfrz*))Hrfkfo;l6PtAL1@ne8{>X3BXNqCF0qsx_OYteP`JaI)UXGIji8y%jiK%V+*us1R>Rju{Ma8+<%n&#r8zvQ1ogqyD@BrRo1dB~8e>WHhAC-XXBt)b_Pq^7R>|I$V^kiX5<?#B96J_D)-B)nCL$4B-09g?x~-<rVn^W}rj=Mm6YTgL8tPy5hd@Vj)Grb&M=4N^Edn~{B#9P5zim{Tv_DOXV)u(df!QfQd`#PEZm`aGHlgdV8vJaaPVp!)W>jE*)AQ>C)s=Fn@%qMmS4q;yA-YL?Mf48uy7jiZ1LNcX0;`lCzkTY$Oss<m^A4idHH!oQflA#Ijc<pgkR|@njw}_Cpuv%ODlV{*DVaIsmXbS=FIpwzcYI%$p_AB0<g$nh8hyo0fG?=)(s_rQVAN%Eh#1Hn>yEAgJShM*wYA#_6yE?O-#5#gUl8~k;ORrgT6_>G34shE-+;Kdlr}_?>;Dm~!sq1rk@Yr`$2UBEN{#KwzS+Sb`dVhcj0SP?5Igk7=Gx%FnvQ1bDo|yD-pmw+(;foeEG>EzDc;Ncscv6(-gBu|u;^nMy`n_*Rdt7S#-1oc`*~p319|gnd0PycF&d9N!_vD|Hr)&wxXoW0nVDLq!L>|JN`tgrh0%(&otFB{#^H@py;1rsa>v1;npzHD1X5Ck*z}ESSc*a;l>1OPY3MAL95E)m-spf0t1}reP-DwSB5gRUyQy-47St~jHJ6JLnioS8lkr9~5m?+;f7H*J@%U8Bd5J4qWM|N)DlNe=LC4QnQtpObiEmomDhb%WQxhR*-!Mu_gdbo=mFl5;2C$1BKX~CT6X^YsoEYt{-7@n8mJfw~x)&7JS`Qyo>TywxchFMq8^aV!@<0#+P^iv`d1ivldS#e}DZD#oVIGGCOwBD+jY|?72aR7$xW{(%&2|fka<EZRDJF%0Zk8y93tOs(*Hxzt3XS&64Cw5=Nd$uagH!HT3de7n`>N^!8sD>H1iMs%GVx;>nk-P${fNJKq}q4)20)`mGmH{Lxl}*!2H^0fgC5fDSm0{i%)(s<I<S#9AXLjWR^&)9Omx>p)_7Lw)RB!Qc2pQ=B$(|h!xRx%Ds=*4OA)5EiZgrKj-zgw(yrID7#L3@6^?1JhcQ<q3F#>h*a4=eP#ykvZSPx~7_7%SOtBM`|A<FZa~2`Yx-LK=V?0}?A;wC0bc;5r-b(dyK$1GCv_di_?}~d`S>PH9*&E71YgR<StcR(5iE#CRH6;@GDb0kVomwJ)4kBrB47h(<xDhFk8wpp@#y83uIYL4P-Xp#&Fq#e{q9zQ8LQcO$NRv`SQQp6Qr1gi{vaHpSCcUCt=~-Hu6>D9w-&JEgIudzQ1nHx;8MHhoDZ{z+k@dqT7~;#sIsiw5b;b{#k@WHO*`K8Yg^d#gsI<FOCVu)O<o>Cz7waZ|4l8=SHJdy`+(8>9_=JbIJ;QHJYaS#=x^D?K7br!g7-`WnS&B=<$htDGhrg}dqj+t%Qku9Q|FJH9*4+V$gX!(3hqQm&KlW63%vtW<#zra?FN*FEUQ62pp>eef8gI`?2E2G;gYWib#WdWf#KI2!G`0EhU&r2<h^=+|t)#@o^qZ=8aORa^?cbGWvkyUFXI#03_b6yW1Km4N;ID{C5K)KB1jYNzzY=H=K=dXw-Gu1~4J`pe5L`z6<^i6-`LPbpE`~1aQHqra$gG*XC~wbPGE?OcDlNmdfgzr5dQi5__sqPL|3#9V!*yxpkZsek4@lOw#y1xdYSM>dQ`f-OD$wK6XYo~WsFH%{6v-wy&VmaK%Uip6t&0|G3KuWWB(ZXTb8Izz5LR-+tx7yXIzKQMKk*9eRhFx>b&LlhtP<HdbJe3u8#rK<aN@TPah#`g3Mc(k`$>)MMFT(~cWQ|-El6&}4&~62Fc*Ta?L1Op#>i0Q2q$Q^E<_x4n}xDJK9*OVzYonCbK1J=>;uiD$C=ScGUEJN(J};$hs;OL?}lcT)c$Oh4FADZGPW(i%MlQkG*kfX5nx>jS72~uiSJT2@8C=DUm#bcqT4tN#j%5RceNx8z{~f#ELXl3xg@f;{eUfb0=O;@;BUrgyxEQwMrQUjXJ@!LHat_k_f9Af{9M70W~*17h!;F2aWgRk!5yA}g@9Nke-%SkUBrRpBgMM+*xg*S%H_z#RYF&+_IyJM8T4xZ%ut=)U;*p7j~X$J^`UfP*j|sY1p3H6z{*Antqr?l{fap*=O@{8P=osGL;-uXku51vaF~Qnt}R44`I0&szhR)zY$3bP?X@I(K+a?m;eqy>g3vrIGj%0KH@u+E%&Y;)rThhjPziFA=+*IsQoJPq#yS0_)u8>MS|t6p;|$r~Hb($IJu&Zv%IN+%{Xb3{@_-=dZ086f*)flIvP@KpOqly^;U_3+_N*KV5lGXTq?Y+1Ql+$sNIVGfR(yey<2ab~#2nDL){zE@TkBI5F-js;t`jr^*4+{6@Q0=WIqV~pkpdKVppkC0glx>F3#rn5bUgi2D$ls|8Qie7P6&(AUNEBrG`kUQ?-SxXK&`WL4AvC|jfKeHcMe7aAoi{VQVd3K0WX_DW$<Buvs&zf;4(^_vec8_fL3xchCpnFS**epj2=izMc-c>YYVP|_Vgi!Z98<*^ABLOeyq6&0jPS7kZ$ste%*`OryLc~p>xhvuKWgr^+Qtin}}+4>lfmmX^Xof*yBooe_~}T;s_3guVG03o*pMNQo>Utsasp|`N+~3V->^}MD~{BIFHel8<zivm(bKxl4s1kk!D*tjhRUR2$?y{Xzl<GfZX6Er{tS`o=g0{_d@>DA`h$@gDzPGHs7Jck-8KsVisIIBAz^+J-9fAkzsX7Q6wLZTn8fi&N{mjL;tXEq4D9i)uNk_*Y4wj^U$#>J0DzjNwe;->a*L&TBceMe;N`J-|fK#8*>s(pv+W)?skCRN^N@0KfJ;>T2|~ELQ5(O7a32XXp~J5ubk-FsVF$>QyiCBG!LV@TnC76&VHiI=@o>~h!Pj}xy<OC&T!DWDZg+Jy`Rc&dZZ9j_xWonpOvrmI;ZzgO5KWvDKmWwI#%G*@n{>(l(M1maa&j3=6oJPTIpOjZy}v>5@?Ttm_H=g*3>36t5Bg#^7@T$qXQmli>6&EqyjmtMyC)B%VU1zzN4}0W4T_Modmt>zs^E1R58pQBt0P^1*qR6KGK*d*jer~YIM91dUfwdV;g<u&0->U=*SGhHnK@{O^cocL+gx_kWc1SsGv+AD|XuWNmMnx2t->>Znvd5JZA9jj63CfSK#ujQ0-rr`Idc!9Q_+6^aptpBnSEL3}OFj&m6Rj*P<CvCoQ!VLkO?M5N6v>hC4{FUlLdUw+#1pvHPzL)X$gz(Q{`S!X7=t)1pW#p|iPr$U_`^kPRq*PKIk|F|{)<uwR_K-=BLOj6!nt=)}sWBcb1fI+R&D<mS{N^st*UlM!^fmOyOOQ+yk{!vI$6ZL1_CNS+Kj!=lL%f03h?gQ?rX52f!#+g*g%+#5!6fK7a14mASQ2uWH6^8-tnb}U6fv&55lSv%9R_$p(pr;;tNv#Z2tC0fkE)EH!dfp0*txr7}|5yf-=9r{VCCf0;~%&THHeiw%qdN`Ks&AQG1%Y91UNgva>6q-#<B)gP3`D8ll!%ag^|3Kk1(R)wN!8Oa+PNwchmaORNF|$d=#eRzOs+`<#P+|R2DtWuE!jWD*<cC<G4HAhAR0{>)R7OxK9+$(s?5j?;*eil=!ssmBsEQ1pE-iHHni<B1ySra`LRJP1bR$kb2wT0`_UQ-wJ@FVd@he|I@{#nzfz$4r&9Ea|!vDi{t!>TnDfe@g4z#dfY<yPBr_?PRQQXY*G-7jU%o8y9vy?`9vNF5WZ}4Oh=n&2vwKN&Tt6e*>v79(n(6i*(nve9vr;+Ixoic7&QX0=PQmW<JS+31Ou>9iNAg0}5R}VvLwL$xmxxqjL`95VcWO->92<`*uw@BIg4fan2Xw{q#L@Bc!_f^Z=ni<igr<y^+-AL&zIw;s;*e~=XrRSE=Hzk^wFrU9qHpkSQBb&@1M&;>U`b#RWlfg{Lpu7o^H5TC7ZoTt`McuL#RdxY|g(=0*ct>#glqV*3-=RxR7TSo`D#zod(@F?tvL3VJB062g3gvrxK{KMs{H|6VnZsrx)zBOOPtO6KAr0jiqO}a0)Inog;XTuG4yKhm=c@I{jU7KBjO0FpIa=?Bx5+qt!VisR*G>Ek7C%L?T3sEgnivae8Q+_ZMWdI$QEINAd5BLzo;<v6&v_g7u!iozkkLwbaoCrRk}Op8dv~3kU!-H*cQ(zmk!HH8?HjO<1*xth;RXr^c95+fI@G|Wu5oIpyOl@D&SFr0*lY5KXNNoVG>w=GBl(*29!QpWJo&tS%BIEry4ca&7%pnH<T$LQ2(|XOM-dMnt-+q}z!WI==mRBxpmq295KKh#+=Nwio${gCGkxUZ*Wk6oO1pqG`mq-a7npQOOPbr4{?@OIE$5;WridX)<-q1Su?}o-Rk5%b#sN8yJVTTcylgtnbbhMgSd(6tmTu3i9sMzGmA+Deqmz0??&MsWk;sx_;r%gmJss1(!t+loh&fWoo85?cBl_ckaat%L(BeCAovRc<ne1wsox}`{>d)$i*H0S$xEd~u5N?5l8&I09FuR~|-sfB+J?>gpX_LO6O|7x;lJFz1>n>?L7SOC+O8OjY1Hxh@htOoYQUxekB!_WVq9#QPvqa-VdlvVir=VrT&^{l>pr$eg5<4y(DvB&)ibnWY2Kqs4omdxKCg<z-ACKrkW&)8vkauILZxTP(jtW*QqnT-dnqZ@yw_8p!3P7kR)erDuRF=c2d_n5;3dwp;%-(Q>_Fmo&+vlRasw>CGmGMIMlK<_E1v|2So~bGn<-Jb3m3CR_{dq6ooRKs1-lYZN5bt};z|{=C&^=w%dfLLAyqtBqmOU#vVAb@Ja>jqD$vE#nJNH{ai7#Lin8CiB1=96}niXViR$BPy<al&oo`9|Q6U4}}>3~P2stDlZ*58U1Y)KU8I+<ijRPwRikqP^;cI9f@ep3>yEBwtB-;nQw6RaY&*GN3o^d}XwPMQak6X7Rw4(ZQMuxA9~4P7jC`4vQsvbO^F5H~v7GHCm}E$1WNxJr>fZm1krAm+ijy5SsTC*%HGN;q?Dt=UIvNVtb5asC%=n{^xMXmq&8I}Nr_J*@)(eT-A?qHY;waSWVg$fzxpSqXn@BaB8Pbs!4qn7rJ+j+fAr$8E<CKNM86?*iGEP5+Wtge4)_x<h}rz6!?67PSn7^2F#jA6DkM5PXN_yDhg+GDoIR*%ru6k}>Y7`>HPRc&NNS8|oWl2WYNK8zji&V4KWp4DsP&j3_Nr)Rj^^%t&^^<$lKHQ;_$M%8le55f8lPXQ_pZ?SGv|dkM%SwfL~IB*ht52kZ6I3X9-UYJEhF)9!MjS1p+pmMJ<%l<-WryC?+$<F9aD`vQf7GL!4S>h@?7`$%l_!L-`m2~<zdN~$fQ<Eo2knrVDM-a<cFkaGo~$S4<~B5%u_y=A0X8r_81ZjMa9@Wac1!%o)Kz>y*053fKn44SwhXo~=}sgBB8Pw{43DUEwL9Wam*&OlAU_5&U(eyhDwbZpXOKSi4$wIkr=t{um2;L>pjZhRqs99787ja|@u8=X^K<DTKQE9Okk;d=1+69orto|#9m3w4Yi8r|JMJ)VK2PR}lIo|Bx7f4D!7Gad$-!xpB>8TM45{0>o=lzgw}+6AECS1~7*Q`Shza(Zi}^;{f?opi6dDvUC3BKj9}>O+qG0uP8)lsPsXjE-1=l0()xye44q6u&AJk_3kA9$HlyP&+#7qNv$q@Tu>UeZJq+xflI*adP;FE^r&0ga=OW23miI-dk2)v~^sL<fCa-SfHZ^S%uuINAs<(vj?3jsP=ZI$PGk#Fbpbu0*QBv78^1!zhO)xRhBHg+^;iYW_qD1%TsMr;8=(wWCdTn72r#9TrktCxzTT7YBu%AWDHggb=`}x@|TH&eX=TKy+9(~RB+x1SS0WX<aJ4~+_9|QR=v>@jJd;#O&f9#eZ#<qg&(8=MG(cu6y5L<SlOcp%|ctcl&rAbKaFy5Hpxt;P|z2&Fyzfm*uO$mo1z%n*T1he=s@sL{t><cv5Xqe)Ji=LY&=%Tu}Y_~zEPB3^6CGp14F>--T~V|b%E9ULD#p0fz|r-ykJkCS%W1iDdmeCKK~3V#fW6h?6Yrvlr=q5Wr`nJ28$H{oS@R!*w@XyS+lp#PFi}OF!!KZD3fY?=^b^a)*cyos#=?QF2xZtow#&fi0>mdWIo4)0-};N4$H@bx3_3VjGHtYFc1-vXO<)xgh0=;4P+nP!Lm((kxaKY`BK8N`J>WomgfJ93%dHeeL*3xKHqKYRv4|?L`E20I@*-2E+4C13J2|be$@{xN{hR(CR4f*vwJ`1r|lA#H!g-t9z9ARU%SOdmfM3JQHJzhc}=lp{4|l<j<Lf>iF^jExiU_su8*8Vi)XuFa_aD)QC9COc|K3!!Mz2IWd`!O{1)9Qx4>u7$eQL7uD<q;S>&p5NJ{h_#h$(4cK+4Y1t9^$I_0T4Ux*{=*<}4<vcjqhFj`Fp0OO}ZtF!p}OcZ2ef~4tn)ggZ@Ishv#0t*uH_-Zoa-~6H&46MOM)QCTKE|fsVA$TC;z~5YebKOScsV$43{+*j(huLGFhs{K?dpgcT{?)I`QQEeeKWMG=jdcMyMllq?be-7I@m}FQRoc6_=-b7>4NB7P)ejr>Ve~qU{E-Z;a-*C0>@Ie?2M#p_XFE@F!nV;Eu5*Zmbuc;WZx;OA7vg_HL|KOjmgGmP0u*RBtfcyd9g^RN0!fhT44OBdKhK*~Qor&Y%2#}gU-6vr&oxT6i3-bHy#Nq#6{yk3EJ6XpYm-E=R-6gOfj{AVIJJraFF{)5#4-V(OD?3s6*)v`$2B*0pV{RFSs?y-8YYsgPp9=M2m<&aEBw5*r`EhtRU*(5f3BOTyqCd-Jj@3CM>(3_L^-1e226()u>Uj~q_rT(XMuToT~>}sm1eW4KD<{sZ#nEz?zj~;$yC%cC$M<E4Eefm4jglTN-dt>+Cc-;Gy*Y?S2zmVo;DkyG6g)p*sg*LC-~~12g2J>wGndCAe?1{KB*D+hF`97)$Mat%D5byfz&mry_ZYguIjugF)%K}_tJRHa6^kdhJ$W^EQkA%LP?WUMNS)3QLRJ^ATZ2pppeFyZA>ev$JS_)rR$OgVh=$!%LINNul1#EZ^3a7=awlqKUjDHH2Q94SzCqTvG{3=gCR}$M9C-&hWPGQ6r|3QB?tG$$V4kgEdTor#Kt`8c403UK3{Id%S%|W*mf0z7IZ@;?35x1r^0~vpJXKo7r4)<9+fRk(K5|S+cVUZm|-IF)a7uIIcR)r;rvyDA(1jFs*m}6%&%(PSE3>g_FLF50dHIplQP1r1u#`bTUl3<RylavxwgB$Op5j;|K*Pg&gNI+RlIW?W)P)vT0Js_o%G-BpbSL-$KF=EDJP1#e9%8UW|8?*>){Efg@2!J0%e7cDzrZbPNY?pmfM4*7vX<K2TZ96fhiH}yU_nx@EIS)SI)oDW}7@I?8s@0oDsjQrUUQ9UbthiyO3FW%xoffFQ}9|lDn!@h|^-5$oKN^{GIqIRfS4T!VM}hMz&n!O+^Jbo(3%BD<XC`#I1B8quc*AB&e4d)*k#0UkxbbixyU_QsVcXNFbuPbVoEQ7x&e`<PO2U(%J>0;mTSNB6rYhQi=m6NpTHD0zhi*Lf)%DKoZ?vTpO35&AWoNfOIXG;?iHUcQ(}i8`_Z1<MO_7h(z?Z-&#&qDf;;G>KDFc$WZEH$!d%tAj`X~XByku(6EkGYy^fja-KAQLWZYDUv|yCD)(m1JfGFJhNIw>Ut6wzK~FYAz|IRd8`$+vs<M4&NQXV%bj8)z;qo#u!9bR319=7*JOLnYR%JDykfxuaeK@T_@qw3i6x!}c^F~edU503pjuwl2vBnKWo^~TcWV-HB>l|I2QtDPY41DTCf#i$;3zqtn!5a?<LX`PEa6u+(C=Jgm`7#JMlLAsrqDjHC&GL^<Y!q5`Ix3vCzd8jpkuwg~ULI)>kdYra!+0WWh&iyyw@1QKtB<WRA#us(6K`(ot=l`t26W()Jk;du5sM+Om9j#eEyK&=(_QS<kJ=wfduQ3Y4Iy{_=y&17zUp2NyK-`x01)BpVq>^TS#^={b`y8xQz;63fPz0ZaJ{?$t93f$${5=WhvMC^(m6w*9`y_ykPnxomZdZQLWD`^?tl`;fYzUtL&0r~&%jbvPVoCEY-+UXM}!@BQjJEaMH?-bj!k!8Ldsta0i0c;gJJA7HegqCx{g}eO^KDj?{EIUjQ%nwqkv{?76Jr8hjxj`u_G*B%>oH92u-$+@=(ze%-z#zazoU6H)P{>J^FIU><fN|>FXhZx+MNesq;6l2OUK6G=h%hVQ9Who+1`G;4DNvF<LZ<`4k)*rFOXK@>n;~#+H}<Nq?mbh&4x7^&SZmFr1Z-M9v191XWNUu;vRb*TgHNGgM)ak>B(gPNbp7?r;BNM^}2yef?J%?p2Tvbffby`h@QklK^gfU$2GsOi7aiSyAu^^eQ6Xjs=TL|MjrwZ{#+SQ4gn^D`ZPQNXXkQaL-y}$9DNha7;T6Yb{9!Ywd(ZXW{Hm==tnp^kpyiI|*;HSR)<Fhu#5X%<99GDFS9oW?S5Dcb!j)2gdlEpb#ySB;*IU-D<@Uz87C=<X>fEtbPnD*vRA1fv%e7+-MLY2u8bySv(xVbU8X%Vrr~&?ml$Rt$z{VvP~VPv*y_#Uv`IfPHqiRWnlFGD$$8=1L^sqqNohwKeTvTM8pc^LBAa=bqPQj<w~BDG|U0g3OvscP1;?*;;n)`u8@!h=|TKB%H$nwuP9AjF%UEncACrpZ#!&gOJ{+^B(2+3`TpN66#`_dDicH$4C&cbNIGS%^?M{JCE^5X0cBEmo_&Tw=is0{DsOZ3Gvv%{sTR7~J1Q~mytzAWQMj^V*bx&hZ%?q=@nSM_O$;8$$1Py9k*JUSsIUWum=5ws;5~u0Q>>e(obsPp@^2UYL6<&pR!m}GYNM3Rg4UgzU%Y@7LD0e!ISyfKP;vU$Q5={r#LRbDd@}5v*>V&oXxGt&jI-?mJ5B-TX)^iJ+N2o(LsYg3F%%Q5BZT&~get?T&g{Tin&m00<dVaPX&-o_c@Nr~DP|71l}Qn&LCQ5bJ=-Hh#|V)rX2yJ%x!z~)NcN+#ooIM35`{*?Uzc6+Cte0$$Rh4F-$LVN<jIdKB=Cbw<4IaX%&1)@^D@G{6A_C9w27DaxH1YBm9w*^k?%Do0Rrig4|xnIfKcsmcj!gE!Qp-#oWN%JP}fO(5Gom9TrQSL)RuoSLSo15NBIym`!+h8wRiIpfo-{w^rfI~`@G25EMgda;}8|Og^pq^xwNO5rotB53ymTTev`DbGE$+dxJC6VB3(2Cy^kacz->^t=#megIxQj`0S%73+@QF2a!V&a9hjOjP4myZxe+J%R_!UnXZE5DFEzj?5*gT0?KN%nFkaQg77Dj6S+*=r9ejwev*<{~|3n4wvn<*ua_C1;CX8c0W7;A~(LGA|O1n%H=?!If4j(j3Lm`+b;oDG5E7*!BOI^{;me%EED#`nHRYcOq;r8lWl6fs+&DltPrXUGvBbyb%r_Mn6N#T(M?BCskMa7^vlD=i4h$L1#93GZq49F7r21tQ5pckoEF;@kbTOp1FF)AE+ANIs5ZWS8iZ9Gxh`X^~r5dv}pGy=CuZZ#R}tH->3s6aXM1ioZd2bHy$jZ%J{=u#^MXX=A2+*l*C*ySRND{8+WxTKd)E0T3jhd=zd4QLJCl?_OoOU2#S-y^&%ta_>NM<s#6_E0L1H1sr|r6#uL^~1JH!IF|a*m46e6e{=FtQU_KSGNV@ol+id4T}|`5WZxP@l;@dL;*HN)d0m2qf30co=VS9c+sYlMmi+2&_gAwKm1nCK{DqHboQ7~;xTO&TI4giLO{ALY#BjN-VM)0UfAVLq$L_bS-b-WDN7eE5{*}N9sxK82Ioqy5&Q7vrYi0Jj*?PDCDrU9B`Hi<Mt!7NpsS}O`CW^1oKhi473D&fzNo}As;Z9C;$8^eBhj6XT~i61S^>&?ycIbhanu0-jGj7HhlC?S3WM-KgXp7yW?;S2<MXDAeJDO7GaIR_Z?Bh9rj$~Ov~m;KzCl(8Ky?KsJ^?ZTWdYDBYZk*B<6%UL^LbdxJQNRa-ne!zXEARX%Z-g2dTlV~WIn@LmyWVfb*c;o;@5uj4(?u;>kT0Co*ydoT@ELCb+;Ki2IE3a_9~C{85j0KcTdzj4YLWl=&Ow}%~9Uo*!`T*t2sT)wuKWY?bh7|L{U5xbC@5)Igqm$5W{he_QLMCxzN3{Ul+zCUu$Q^>}L1ZDd%Qb2l$2+3YCX~^&p1>^EIo%a1=5%V6q5#pMliyt-Gh}L4iuSRk+)(F}_;tB~#UGw%f6V9p5;%!a-S{EWX)S#clnZ!<m1FQ8OgBirZ_NR-r@4K6y}8MPL+(PI6w=cTgFO&&|)6Mt*0ofe&ULHx@JOuo-);bToQL?Qi??t@F($)1o?Oz9YnJ0Oqlc^7idvd2lkC41_UbU)z1&%ME%A8UPTGE|rBUpIVqMR3L1STQg<s+rAd!*aXB_wodDGI6;2hwhU!}OcRMK;66h#T0$o8iyiBwL-Gt(ua!=D`*BCjQ~961yXVk-8M<}fr_p_9j2gWge4Z>i$huN*WY$adC!rDZrwp0dZ>}<j*&U-@hBuo0`iYqIzI$VJtg9gDsoLYmX_vhzbk-E((AixW9P6Xh<7--CS2r!k;CyC1zUOm&?o{8r)*MX+a__`ybv$l1;u^NX_Q+;t>+>}mjLkF5{3d(9{HiYYW}~+UUE?%=Ee9BhoFh5C=E8(}jl|^6Hh*{IzBsk->%V0TTlWOLaqB*kiBrhB8TQBUiDD-CzY5<fZ${e)laF8Pzgq6>7;4+bHrnqRI^)>9b$anJ{Ab&4LGO$k|Cr4lWL&*gA&RR));>-^u^f>uuCf4Xpo)S@wIP>BLB;b4B>>RjgohFm{M_&EwA)&dqE&c<`_D?Z-%3i-L+7&7wp_!w-~A|3g~j0oix86w694vZO?T@GK_vn>n0O2y3>Z2-T4RjPo9kBhF*iD^RRY^n_t-VR3mqvyOaoA~_)wxGY`Ncz@O`}TwrhuI+x&f5C$0s&i|#&2T*e6rbM5<9-)1lc5KQ~+uLKJyQMDFR9;$$I48jADDgy-efL#wL+gE33FoCIOKYke@gcs%>*ec6a7ioI_T5QRv(P$*PAbe1wMP!+UjX)ge2qZ<CFCOWgS{Rj~dpYLNx<rd4BC@23)xxMMBxJ<Y)Uu33{XG&{A|ggPcU7Wm^f8H2<dWRe%g9B(h)mvv3hqh?wtUGNvz7WriA3s6=}aFTw%xR{I*qMWd0M9fnm~;J$nxqj62<g7$Xy}1v9S>rLV8hL`!J__k&xG=W14cxYr-ZViA2LSUDD(}B$s~LBu%6Zr$Mz>-6;PpnWYO7Oa}~10th5H@L+1NF(6G!0ElpHXaFN3lEgG52hBaJhf(Sulc8&`69ODh#PplT*3LP{?e|*P;3oUF97j54F;cHlQp6$RfEMS?FO-jOoFE{fP^L7wx~CYhZLr;8I5LEB=&YSO$d;(oU@T-&(t;c{dDvoMuv{EuXiSKn_LQfrY-%)$uURhHCTw%46vzgb)Fpu!)g}gF*}*;(!!Qnyg^?(}&3h^Bx-=-s<!3_!MEY!WbVF)nNF&=P+h_XNU`!H$h%QkFgZ{X$?ouZ`dAscY+U_LNFMnFS(DA_%Y%G4R^Cf|v+d$3y?V`37n=W@#juo~(ZEJRK&|80M!>(8%iecLbBjr;GC5x`lo4-5d(;wFFT&z${aq9u0LiY{(KaX>)#8&$~D+UA!<3Io)8WD*jB8g0%hH)VK0hpk2x8-7bB-gWvVWf-%UdOewNDFO%%bKM)uehOylG$u$=bJl9V(B{$DA02RG<w@Zp{D3)RUr>t<WMJ#cPuGt0Oc}88`?p?cU6Lo^H(RC6X|Cdt>?~&2E}$5isoE;1X?Vz9QRPeo*q}Usu`2aqC{lDE+t<^1}2EtG&ry@8bgb1tA0!S?OaeiM-fFyR2Q~TxSARttC604Gt7LruM9~Bx)Q~_NY5s;h#{DQP|_|^4wGFOR)9nCU+G<;)I|DW?3(HV@?E4gBz#PCjlL3fRIeSxLkGo&vv)$}E%S#@qUK{y$vCZ>JETeBQb-*})2Uo@*02l;Cu3-uGy%j}$cY05poAP&$lQwsDw=bdwf*hdreG4eeg#hcIu(}J7rVmytKe?s{dgKk!!?X{9wJ~5HR14KsyE0!&1#_0gfx}>*l=K^R?2(Bi=P~@t=gt<l>kBu;9#rJU%olrb$60hR)<pIBLjF=?<IhJl0%O?jY^&dRLeF@<tZSHn!jMpM<ap}G60go0{Sy6@=c(OS$vY>n&-6PMW<<OOQ(VVOT-7|wdf<rxMNV%MJ>(H!Ui+ZxD}06J2M#L!%VX8y*Pi)?~NQ1mvB5J5=&I0Rj&qZbP&rSJG>y$<q<VC;0D8#ta8#|sq@})FL`9rN(bo)`}w7`x|$2PtzDCj$qys0hRP4Y@SR(KK-b}Yi=z1d9_qyDOsBz@<c-X~mkx5>O1gid;D`Q1J_lU6&sHrNmX&m2R2>st+%>MSI`WWr(_-B2OiC$&t%zg&y6V#I8*^nBK;Z9$T4nN6YkmkhiptXaDEHoLzE3MWBImxx>iVDv8$Uq>YkD)2r}3ME4dwR78choSmiCeYWjKF5#A_y1IpYEUa<wP%0HJV*9~eRQoTl34(R<rKJgxiW^`5w8RrzdvQJ|pgX$Vj5i7i}dhh{+nB1voNy$FP6>yc>BiQ&+0w-$W*7tfYp{>KebSwBDEv^bFfV<AUKtJ(t7rI&B7^k35EKhCu}uheR}nm_r<vEqR)WDDLvp@s^6`(>p1nAbh%0(TVuXpo!n1#;n!1^Iy*0Fj*K539M|PUsK}azIgacsYP!*&MyG>II+cREVEJq9S+3!fu!;7eZ7Ng#l2AV~(K&hdkTk=f7$D5dzWbVK0Xcl2<^4(4#!VdEI-dxtXg;nm?(r$0Xz$TG2rlh-F1se>dJ1A`94+C{FF706~ttu~;!p9uW8BNtIc^cBc8#s98M!zHN39hIxZlZS}ndXTR(KNbQ9`H5+y7Ip63@3&e9wq>wr5v3jaQX{v;Zqzg+`QtsDDOYQj2j{>UA_!oz(-LZ_>1gU!M{_G&bcky<SEorrs36k8`?`Vd%JZ;A-V|%rJKyP=AC)26ykHt|~ktiL!h%P^n=-gNRSADH7T_YZ&?zOQ7OX?>hTsDQy&w#sz5rPVcY<o2*Pl4RXFGddLojT)``zZ6kv>5tHGhg3f;#Prw)dW*WX8s<&rBbKt`1GJx@+-n<5s}>Zx>h;M`pF{tOJ$ip{zUUrW$Q=>gY4i{dih>@cgf&BsPx6*n+Vyf%(L*?)~~glOKg<5kbo66Dlg(GiHzi>lj6#-kuv(5NzWDKt#@2Y7o_72*ziE>fs?Zv59KXthiz_LE90JzjZ;r%F+A3#&s&wE<)Qva35@&`h2o@DYb1>RQw@P3^AHp~->HzJ<orV2$@I%fQ4Z~GbZN&^;t;X8CUGerm4CbIVf?~BafDM#AC)ybgqPUonmbgf8X3QZeFNo?k6e8{htL4?GVnVZHKX1tqLhIJrZqL112E`PCRbAZ?SEo=>b?YCurzo^iXEcv*?3Cd_5%JxIyQBhT#P-j%OE4_PrU;yOdDbs4()h?-3R*eU>YEG_VJ#}MHMcH!i|l9CsW25{QRL}(sl301#C$K0M{5fe5qaOW!d#A@bZ^}xil%hLzrr=!Q=jPz$T8$3#2A9S-X?D@o<P>$X|H5>jz$t>OUIEEhU$ECigyUg=vv>MEl@prAHGo%p7|8r$L(tJ>@XV*Ot})NfBetEmI)FET!C945wTS%UpP_-lJA5w!0wq?6el8-<a?In`ENV=!LIo0*QMQqkjBFzJy!{hAG+D2bHv9tIn|GCbM}oPA4);DlXe1c`W4~pt1D3h#p4k*YiRa3SJZyUkJ)%cfY~iHVFf-Ck{#YF%t2Fkys`lXH|^)qc}+w-H)nxVc^vqQhhmP==Guc=6cz^*4+Nc)^gppsEVc!25U=FAG${7c*G$5Io5YLclFpds_h_4rk0|_8R7Pn-Y05gWK=sgMFIy9!Z-oIe|4f(d=_-%K$>vp%2P@ewm}4zWm-PIzM)A9&?Uj6nBT(Flo-6)CowM^#dSQ@{h57D8CFj~T<z>U8h~DRp(){45v|PpI&fMC6E@mMu#2J5Gdh1D5k}wffGCz;Wmt3+Gzy6}0;kB5gkFw<SvA%Ig}sB+1agit?fewMM=#i#6ysJO<LG5Gr~r>a3uk!K@K06<NMHk;AJKThHli&aO?KI9jKx(+Bd_cf@P5l^rA8-|je`VQEQbIAS9*^3HEn#vp9YVAXk!ab6cv6+9~W8mA7)RABb~Vz?l%I>*&_&oy)$RuYe1-2QQSKc^M8(--VGO`#oXE@h=v{R-}pMjYJ1*oFk0v4mID>vBZBy7J}Qac{S6?Kz(9+yYHx^fp;gq>eyGG3daDwCRgU!@zap}cgY|j|Y=#K&7D1W)!pryEY9r<fRGtex_W;qe0#J;&A%?~<Eh~x*jW!PMO4g_uPu+=v8i?2oLRy9NzLRNL%TRw@d|HAD|1HmhS%t-p#z3f0W>)K_0w>+|Z6u36sjP$&jZQ?z#YTs790?tu0vuvTjm}afyQ;Z`;B{4l1Dm?4u@Y#Zs~SO+ajt42z$)DptHeMfPOM@T34_C`;!CXJ(qB|8rayUbV?njYxN5BS$r=6$JI?R@VpysD*GV?5YEsXai8h4O)ogBtY#v$PF=Cm$%*O>kq~TC+UyRo8d8hs_B*nm4%5ZWR1&~4CN&p%K6_LUw-Ai$K{VUpN2ik0I`Iyd@hTp2~pB$4KN{aNY-69rq0egxdKo{0F8ugK`ODjooEzqTz`%*A5H#kCH!`jM3xzIWc*l4to!zxs1`I$H=Y5xEZ8g~Is&^uknwrVw#Iw^Kf(X5f(i?gfR*zIRtP0F2sAFPKDA4G7V+@ayzA1}CVkp*TeiVht9(F}JGp=FvpRIa02MHE5^CGy#y*kN{3XE`JP-Q0Rcdod|<1A@1eaEZ?Fr0-j4!a(X!CyeNoWWbwn6ccaE`zM-k`@N0a0g&=EJTtVQn$SzqcSePGtv^Bh!E}Qk#r=I+`D~ZME3Z7%)P0$ESSWZo)kgJA0P;zU6>43mqtPpILL1<0_@TU1DO$BM4_k~4M7<e$AuJ=F5yfdOyr49e9zfX~>#aQEg<UzZc?H!kYcZP8`r;47nkWpwJ%{WR5u8#&HhR|)2*cu*;ZmdWpc~XUn_GxgT&y!K%k_at(d58I@#shiV)J~QMvX{N-P%F8e=YxwNZcMR1)}ZYmJ<t51xTlom?jiZt`K?bOdrG&6vzg%ivg8^5<Wpbp=T!j-P8GHV4&2N(#{uxr%y$ia#^e6umA=-g0c%JIV{!j{;lL=r|FCBn0#4LoB+;l0|!uSM<omK<^%It>8b)GqDbRpUtKp?C-FF?Wqay7PfOJ@q(7E(m#7X~MmWcW3J(~a!o=eN%S;}m*pt(ccqB+paY1i^a0_0RAa0E$L}${QwEvY+0$Eyf2#=@V*Nr}e<jF&3JK|qw&<l{g#K-&_&g46}RIu3jQfuzMjD5<){Oy_oP!<XsQPmb+E!pu2w<vo~OFD|Y1!(DM)&>`-i2KSTIp7iDH;=y|O>xVen1{6%8hyBSahJglc=7^Mi?_;xukiG(Fk{ViFN;O)!Xcep);-roWXURFd)|yX7Ns3Ody2+s^Vm+mv~wOwBX&0dJiweH%S99OVS|%as`z*dmnX*=0cKg?vd|B#j1I_z!Vv#}oIIQglJIL8Cb8g0a0T?<^<jZMD1{rG8$O#P!n=}3k_~Gy2nQ6waU#<%>)qd$ynPso)y@D>WC|%2nmF+bJ0MfYiKeUL<zYi@H(jj(0KSzbKrf2p`SrHG@;4XYf6`o9v(p<2ko8;9XB+R9Vvm%69L4Xv_d-x+voZre3Fv(XKP)g6mrenWH+wN0l9evR*FQ5eL3>SY#ykmv)p|#U*5kILi4=#IV7Y;~vL+ld-t#DkDbTTk8A10aXvyOkV4oN~`m@Y$MRKs*yIfSh0elX+j(dv0Q02Yl?h}b@Pu&Pvibn@XpMk%U0qj4bbi^E`(Mc_K3pLI=kDxxiBXe7GtC<}Mf<{jKzGb8AYe^k36E|{?x9>+BM$HP@@B7dE%z%$B7Exa38kcm=@3kOrxP+k0oHuad7$bGaQVMzLf@s``l4Np)bEZfto#`_q#wI{w_7U#QN^>bt+2~7-rfzZ?iXhPFAaYkMUrLJf>KfEasRCuj9_FQCd!Fi75~~hfbTKJ|45W-~<Iz%pa{d{tK2)9!oHv`$9BeRn4-==peEH(Z!zz>Jf;1JNDm;H*tb*+FftF#kz$$*M9vrI1-Gq_O7l}a_5ZMl+Da({*v9YqO5O$8;1e?V1Rji8g(_I?QUMfPHv`Q*F7Bjhp8l&;dMi`+<G!X&<8p`q|H*x!A`8A=n8W~~ibc})*+LR3^V`8@B#51GkU7eWKX0lVyl>0Z}UR8@Q5Zki~b^WxOzOXESqZI$&ELnB#XgdN2d_Z7DvMVlwebBauKNp?CvG<xYDyV=IA~Oc0j^k&`J`#UM8Rnua13{!TtrbWlKgvbkORRPiH9$F7ZD`_i5iYYc2n`fZK9dY?VCx!)cYW3;r@wvx6O}mvU$DG?UqKmY)Km){0C@AQIhzqOiBcFq^-E}Ro)R857<*hop$~1zNUQ?7z{3oz8I$<GQJXnFP!>Jdb}jWps9Fm*)*b&q{5RK%#z9{%XR4$jZ169HSQ6`^EJ1T`$?zy-QyxMRMuep_{{0&eq4_Do5b5RPLj)_gdQ_YcralU)uZBb{hr>GjW<|*2Ksh-*VHAiQrmTyj>5oJ~MX?F2=Rs}~6+7k4nzapyCfqI|xFC!n730&-uWh?9pf-RaCxmdD9~hR9Fy1>SE}!JrCb>od5}E47xjU~w3aVmoI<zkKRq?2O9Pm{d&V;fI$CpRJab*5qLI>D>p_g~4w-Oc2`ikZZG)GlmPSA0(HV!%PCmC|T$QF3ZRXkeex}v=QP1Qu8KtANgui&frm!+`gcuI!cJsGbQO^u4X62bnBGdu~JY6cc?9is?sVnQ`j;>%F7_dfSm+-Z1t09&M*K=PXaaECKOJgX-?3WzoCBBk;xzz7b_;)&~P4=Ki*JluR3qOe@ROxy##^JWe%mCt1xFcTwYMXYMlR?3PLGUxqgoEzL7MFr3mTr9bXK@0;M;hj<|<4J(4D_F3_O6NG&i!SkW{3P3P06^j+g3RX*hQo$I)Q8A$vJ_`>*disk_$Z^JM19Jj=K`ooc=spO=b*1p1LAV=X@=n|OW1T(6S<UhlCDB;EkqL#iJy&3R`^e5bgDBhk^0srv$G{-tprI3n~%qplS9DwkeU}R(fbkOWD<0u!KcA-<^?jze$$43cf%79axm+k*;u$nEJjBepU4M74`U%8obNe}onpgpg0Y{EJ>J+Rr>4{KxQKg7hCrfEIr#XMZv_K?%zSlv*EW2#Dg>e0($Jn&2|2$g&i-<W>w`{&SWJlKlsrlft#KrQXH4xGYIh*!ej3X;i=R@H2<~1sTM5W|B|ie6s@z(r9rnf+D{Q!c-e1a*W~IQX3Urdoa#=$b5!|ai$5zL?h^(R_0&xCRnDY}D6ckbt5q>}*FtIEQgxetC+z;3H7TE%n^f`c7liJ}LWEs+#6LeU2pWN#YUz_ZpP$Cs%Ud}W#Kc-F!)E22C_12wY4gRf$nsR-C3Myh^j@AzJz35`NfAdt)4E5IRfPuZff(q3!3W*Sz-iP>AEPlhodsU@*gwqcX>lbb|0vwc#rY1orUrpiY;;Lm$Z=LT8>;Uqw1e^Rq2M8n-;qAg(9d2l>d4}ir;ahBWsvDBQME*N8_`cs=^4qs!a-*gox^>+<I~f7ZF>P1^ci0}O3R%yAuN{keQoqh?2DowGxC?4LAq+A>bB<z&`A6g@Nk<vivVrIV?1-w>!UF?JdvQkGfXhOvQJn1Zo1J&p>Vo7PhyDsUaXnBP(6wMH7D|`Gl%>v$2K8KmFs)ISAZfUzW_Sok)@Y(d@bRcO#f7r$i3djPiV&V{J$cuek_OHq-db^<mi}l9dC?Y5Lvfl6By;kkS}3H7YM)bkcWYXEPkfC%HaH5)cpwJJ5Xxa0Kq;3;cdaN;r{|l;9^Ma(_%DP5N)PboaDEVLQ;Z-ZQ4;K<sd{_yvOI&MqxNBw^68DHhPehg5ax%wj8t#zdLmD7L%Zc#Rb8<YSA+2$HsOB>=a7~Y;LBMoAz+Y|h}gXT4fli;YLzAp^c`ToV~NBaL{+7o?1n$AYgwoZya8o|%#qR^g2|U`%k;;Km9Zr>4|$A#Fz8PsQ<ywde|-<9cY=D!;&HWNgQ$G8K{B|H$+dea*ZW&K(|EUk%M`s`T{L(j9*c7eK1FUuaVjBkGz1oE7N!DWmA$VkRV5|1ug{Tzg=d@{80gy+;&51zw_ROY3wEl2j7?bln422lBQ<n>7+J5htOVne8lz*;$t<V%_(}=(eBX?Ybrm=MDl`ywnWkPdqKkA99i)E~F`0BU2@YEuYuEsHnjvH5Pf{OO9CbZAef#+Kp(9fN^z=Xxkauza^@%?WO0;naSfA#IzX%3YzU&f3P%~b6@@Q+gBZcy($$B2*0);>NhUt?SiUE5zNN0AHb>Fl=5`k{Tg82J~WnuoiCodeoabevM;iY9zBk`f%fmm10c$FLI7FS6h3iN7rtLuCA?#3@Zm%dOYdZVH<hRkNfN2s&(AptY{?&SSX1N3oTD%rmE{X~&vM$GCj;jU%@a29*R`k+Oj<uDn44#vjXF|GB>*?EK{VwJK<!5Fy^^>$|Y_Xw#w-=kQkAPvy=R|s#ubKa}7O|gEa;s{;U83+#Qh+9HozSzn3$h7<wOw2DA7sUUayt$T#%0mPIaT{D!&r~3pNRh>jw$N2Wo+4+wqcl%Z8i~S>nr;aT9c7oG@nTLD42m#G-`s@5_JgPlL&vCO7(%OB!YHp)T0cFE56M1-Y4*2?Sj}KKHJ=@k*7e1CgUa}3!@~*&4z4j0$++x`{eU(y!kk>`Jo(j@$6%hTqdUWR<AZ`u$Btb+|IhA1f*q_Aw7+#wH#bUhEB!|#+z(Lr7;CJ<Iw<?y&{BV)XFJm??&+1@*AZ5bFU8?GQRUiG)zLxYD*KUxgaIB5c?f+UmVub2L~q-o{?QKJ8+67<*8hb(#vK!Q)m)`=qjs<bG*!rAKyrBmT|Y`ynR&E7e$*v<{~a@VXz7c5Rwt7CR}&`5U?z3Hb0tEt<y#YPL`Hr^-BM>}JwJeI5_wtGDjgtxICjysqsb4N!!|vY%|m&Htf{kz!#>cYfldapjqQUZ0>a}x{%2_0#2eooACfxRb<imQoKzJU`Npq$9~y1nrb*JtH$P5(N16au2kZq4B)4FQpyG*-Xo9(MbhSlRde!dgm=@t`wx1>|^^*i8`<sFd26HMuj>i6F-fMc(9{kCb!+hdSLTz}p1(0vIV15Ui)9D@8nXTmxeZl%#_c}Knpx<<95Y#p9+im2f-{*I=q(hJ>olezrI_30@Aki3eQh{7FZ~d6hv4;ea?bW<tKa3LuIyyN;W7o_Mrn>}>a+o^Vg;yCL-~!Q83CIKL<c1Fj8#++-tI+6;V!P%ag6miKrh|=c{26JB=z1h|Ml@r0N0l)vsPJBP@=j?rhs$EwA!iL1HBEhI%iB1S%N(z|o;?1qDo8wnk8L`FY+`~3;)oEyK{Z>;Ps|_cuWcB(ZmR9r>x_oW6W?+K{+T)M84Xinw$M;0>1S$BW@fI~K0hw3(1;xh_~6jVD~+1@>j<LIV*!1MJZ0|n`6;{bY-&9L31;hn@(d{F1E*HqePh8|Z<&n((ia_;Gm&x1+|h2`zK*qN3at#T8;%1OJ;k!tP9)1Ag-c&t#RQ5E!fCzfVAqnYVZ9ayz)&CchB)>f2D|X^QdLJim*Lba`G9~K8CE#hiz4Vl@5=T{eh5)Wftoe6FSCIe`GX1*{lGseym&#r;nAYBiYmjeGF7er-dx$$4IHHl+%+Gs%dx-Y$~<T?cUhh1L1p6@wz@Vvc5&}x^yjaY{{!hO!uqkd*R4tfdqY%u`^FB2s;YMFy!|YpDK^6_#Rq&5%=aJYSFJ1l=910w<Gc9W;3i6e7Hlk&6`5<#LIpk`4Pun<fpeqNy)Crec=%c&ntM`XdKcBtO%rgZEDf=<qqvfZ1vN=!Ang~fq-{Z2PkXtf4o<PadMU%OnZV1E01vA6F`DC9yJ>$>Q`ZMsAuf_ZDn)@V8O(l@5rFr{0HY0`mF^XZU~N}Mg_I8P7CW6D3lCdCHKW=}6_M%AarK?f=zwI{fSXuR)b8+hU^1{Lmj`&0y7_7e9WlS|5neHKfO-)kCB4fSvz%#kU08-*Y(ocM4xZ9$xs>DSvZ~FAe%Or$mx!2OJG59q7VA)uHaHVeAA&KVw3v`;6Mi6^ZaFY2{suZq!*BUZALzt93TD|YxDs@thD<O<8y(2<q>PAoX;bB=h8rybAdPYwDWQN`l+|tn&Xnx1Z%}PY+i-VKcH!s0o?ez?7m&fw$YA84($8@zDtdU0uNUHxO%(`gB(032#m5UzoOl^ywAnRw>ebBs_o*Kj@Gy<71SOw~h-X~ozbZ*=cuB$vJM?v-{9MT8SVgX<(&vHjGxFKgRD^-_4M161=E6Kxbsf`Mqex2*L5C_3Z4?;ks3-;MU#@0v7g|i#=#44_)@_0dAR-XqOz?(yu5#O&IYnqo<r`F&Uy&&h62hxwNTJUMK!#0zf=wcGN9j*JoShm%^#aDheT@9c$kOqR*ORjL0vww18devJDF9sze3G)p%*BPcOzDs;&B5p5s|1!V8+LvR^>pi?$_TkN^JQ>#8Xm!*utGL5GxXr^4^W_Wbtim40Dr#44Y;JhFc6KQ+4whG<MzL+ySz5rcmCUm5%Jfsat`*|^Y<o^l{Dw<bSG$Gd7QMjVIQt?MG#_C3Y@y&%KcK!WSuR8I1V#Um>mCUbJ=HX?b<bAv2;pbJBvm?Mh-OPS>^&4r0CMrMTk;;Ji&nn&gZz93c5?T9IVt2d6)S|#Dje)s|nQ?%K4p;_OqYffXI2BRW*yZvqm;_n#50saJw2eVNt1@6bpfH{_Q4wJ4O){@+4keKjbY!3`t^RDr*@nbgI4BC7-B^UF&qrAVRb_N=DA*<zye7?HtT}4K(QlA^VsCR6!NtbuDBAGiAfMHUzeOWK7zKXNM}KMykbdEF$p27w-M3Q@rHJc4%miQ9Z%0L7c-e#?hb(Lsf|u8+l<|tB|!%PTyoVVbc^X)`XiTo^6qFrDWibAl1A@?14L)R0m8%#gxa+OTL-G?J=Hfi74572opS!qa|T?>ZCu>c7^B5z~_n&nZm3qmrOX5o#LI1-vE8MlY7mHMfS4nzm>=!&aLyL?-jlNF9)}};MgoXuuXHc-~mGIV*%6vXME}&<Y}X_4Lj}>iCIV*RXX2vO=U*A5kbNB19R3va6%S&mp#xKJhDRO*FoR6^`%Y^>F0BLh;ZQn??Wb@SNy{86KM-T!HH|L=Ckhs;xToAi?G7fF%z~mY{H;2!;2>@hp5<{m8JR`)Cx^Iq(GQv&_)6*N86UwYoiS0HH<n$I_Xv1I=!-l)#r;tKV-n4S8#OJ=DY`Pi=B`cx_5Pgsb7nr1u1uvQH$`x|BkZlDeTEsCPYm4<tRkTyICobP0ER|#u%)c-=1Ty5dR=o&5N5KDJGi66)P;s;loZ2_!ZB^d5<;6di>O~%fcgKzYY!|EJZE~f8*AlO8d#odR**}b!8%D(&U-40HUgU=1bt(S+EmElIDBEEqZT!)ue)j=oGB{X)9il^JGq8>%b8^3t=!9%+XD19g(`bG_#A5#(f&F2Nw)rdDVll5tdfe{{D^!*a@U%Ww@o>7^{K+1>x)XS&r=~+K1_881?#n)DDFM5Ri-km)0H}hM544V6htvdnS(u0DO+vZ4Y+J14c*!5k;xkIWac<NWE&<lC|08G~WxhE(YnhW<3ZQZrzcomQX_U!}Ui>K-BKzhodFd5;zm4f@Jg=3SROo*T6>8|3O{`RjE^`P>VX9+{&Lap~);j+xYFr%>8;WDh<Sc2WM7$moi~cG7+tqQ~q2P5LF&$?(rjQWA0^cc2c_b(Wcr#HW1eo<qkleN~{@LGIz8KgclQ^xO+q_Y;K)c82>TJwz3T})qe|jPdBMBDE3>AIV)qEb7&(lOA~D<9q1;o-Ss<owwLI!+%CcpQS;q@`mk=TO9hqfM1xqNtp-qtOO~Ktb+FoJ)28ZNZ)u7p0jsF$3KLxUj#TLX(t6A)^WSOMB6&lgo!2&D8Vqa*!Qp+XO2JE_tEPlnz9=ORX^$U9mBYpD8Q{)y@~zhREuVYv-A3^dO7n9()0wLuK^{_RJkRU%IiQFMYLVlV-JGW%f3^q~cq|A13|T2`^I4tdN15q_sOdc2!bL%`UH~t{p$JesdMn6PM4(sh%on|Tsoj8a<Ofe=&{OUYCZw!cFz;|iWmes4yvM$Iz@E=pqhn*u|55k%x=I{WvTfL~!lZKQxj1iWiesS=wS_qDeG!MTTdd}}vJS<M+W>Z~vOfsbU_cHwwuEcj!*l}glO<601b93^6(+iZ39NYwnqix!NX`vq-{y57z(WWv6&eWwk|#n=BW69SBi=gV#3r!e+AF)nqrkeD9?K<Qy)m_7GneOeh)B_|wR{!W(1EFFCkf{Z#@TV+h@kDte;08Va8#uhhCx+OrDW<gR_49<5H6S+WFCIcr>o<{)yHmdv4TnRCAtgJ9M0zQ7W4m(>^k8YsZY92Ei@J?7!|+C?z(BiUc=di*D~VAmPInJhs4f8|J&LGPI*CpKxDmw)H%~cxybq+zJ8R16Q13EzC*AJ@s7&~mO-6Rw9Cl(STVdR2`%_n3Mi1Lxvg60QGEA>r~t6>^dM8`Htr5F{BbbBSSrf@XOa(jlfv6og00%{6g{mAl<&Z%c*%tw=7UV5v<CigWdzg~jSnB}z`nDaE%(7hk|fZF=`lWm0qdO$sC16yYn8kA&+|}%eQf+@wYLQTwbE_%Zg43ARY?1&F>50%cU6Al-n9$bI;`-5d^|jb|4pDOno)l1dc(?O7oo3*s}c=>yw%?vz%_xB|BxaiqZUrYV$PpWaWjBBQ7Gr4gVmebGbrTdRIzl?S0WiMthU*|0l@bci)HRYlext`6zTqdOU%WsQ1QA{<XL%_#@F7I4E@wgNss2*Yf+YXnWVNykw|3sN7P#v@>Pjq)aeE8CBj*9MkN@i07L+%k{ZlIWe5Jd*m3cH^SiDqYWR6$R8*{jk&=uNUO>s<gjWD<=lSRu+AI_#Bij`Wb8%3t()=|LSit@1lFd`<Z%Neye`FqQ9O)?qlZ;DDAOzWQlFkSE77ttKzUAH)_mVv%eG$}NPU|2y#IkmD`Omx`hSNt?O3E%4$L@aBZ4}h2?kysfrTS!{yWO)J_fg8J&(;BXlDG>XK~!2H%0T|2N$M#sEtU#Mz419O-Fd=h^M4R?4I;186LqjW6dBLNT^A&e2o>cv%ZxV;VSJ@SAP-BV7(JNWw)(LFcvtf}ncu%Cp&-BlW#hBQ^=-uBXmpQFmR!gKcs_VRAEW?OP*l<Y1kMu#$h_<LGk}aUNEsmD1LRYZ5d~b$^A_F!tnR(U6Lir^MEDYs^q;mF<1|TWaqYne`KL$efMH!Q(Ezmhi_2p5^s#=9+ont%Oz)g|foU~{SReOut86*{yDn4p1FvS-gR;H6*g2;$(*^~~mak@vN-;0qQwlI<P+z3BRkTkYeF7)z)$>4HHXY?zUxgk$hTjSf3A=-C)_qgG0lAXuib@cM@<2Tbi%K|8nn(kYVR5!7eP{sK#aXyV1Ac{kxx{4xl_X%)b#iBAmNu~y*8WJe`V4(z@b8Qiq`Chxd>`tMIcTqMn9OVU{DUvnOO{zCh#iFzbadYL@6i@(XnMpjK5f1cw@PfBF=%zK^aZKh)@yvO`07D)Pt^}aW!Z`fWDHn(;jGZl3_vep2%$7`6E#4aI8tDj6-B)Bd_hduemzR}F0Jv44YuvJPOUZ*P`(M**EtfKq&BiF(K_L0R^O<oZX5cvRmg6k5-`i$xnM+8QSn*#qvV=6@HtEb<_{nTw)vB9oj%&DYX=zU0C2_P6l}-z396Fiy_Nrc`$$;!v8c|cr+-2Mq^WlvpP9bd8_Zk*n%Gn&KM-qdIsiZs0N@I}%*MyMVBtiS$<#wN0t8TCxB?u5$QX)^HYUCd;`dTh@|=TADW#NB66^}2-q8jC0IJ{y9s)Z8M*{!Nu0F9!7@cb|&zjx;tPPPr8+|iBN<Kg|ndwYi*XF@x(rVqls?7Yi&+a}`e{)x4G!ilCZc=4^I8{f2gwCfiE%V&I@4DT)x8_Z$k&rT;&Bs&aYH%~%o|#M?87i{&EZLtoJJVUj9SMnfI}#NY<|X-*rDr$hDYnmNyv_}djnH;=+#;wh)oSI<@9f_A>+QKZwZ4Andh3Q3r@Fx8@>{&Q*Wdlk8*`sF{tM|}rBCOgx;7OS9ZXtQ^TXrT+AG`c=HqOsA|X$_s3bfRXXC+SbTXEUB4T4*)<wrtsib5kgLzD|)-;`aHJ=&(-ZHR*Kn8fLv?T^GusBu(Q#LVC6DI5<g(2mz6;Z!88532pnR-9Af2up;XKw3f|H<FEwPmLNv*UH<?a2tSg&LEQymPrMq}E8M(x)PGbtu|i?yH~vy?5UqH-E*>Zq4I%-&$uL|F^BI&aiWK(^bvx^Ql#tPq&gD<H@PBEi{=<CIUqUr(0?_?#%vX+;v}UZ9iMvBR^|5;`gIPGmqDQQyVAizFsVJes{*2zE44<!h#Zl<&paO3+bl)L`-z9>Y}=QHkYeIjf5y}#EDlmIUDEaO}hBm*!>;PyX_}lYwGW+-&Vb+<<6bD57j5t>Gg6vQ5*~_+F;vLvcr_dZ0s477H*$`{Y@BRt`vL5pA3fPb8#W<rctUs8%zTwfubW(T_5WrFIASrwW%~8&Mux;SeVQDP;5Az>r+*{wqMNe6ZQ=s3yc-P+Dudt9p=4F8>p-1mz`3|$b2%KjzomcCD(akhRxW(Q^du;;<xt3rQs)(D69z!PD4gnbL^EcIv3^=GKKCpDR$eCV%HKWq!a*Ypjd@cN~A=WLJDP?NKuL@6~a`H*<@_Gha4dzft`r|xQ+EoHkdaR9_f;2xjwwk{MMLR+c~FjR1g7~n1m2GVJQ?I_+MQ28=gJ@s6AS{fMgBXksaGn03JtkfzVLF>)V=g{vY$E%G{2QPyyP9j4gFA7);FJwl*t%_cAX3_K%$0q*9epO;}fjMJgt9X%}pM-08j9kN6-=@xa>a>~9UXrLb?Wm))wIs2deFmBjm3EwhuQ*Yj@M?>Ix11T9_GSDI-SPZr;{zrM$L>*{;V?<gA~5+_2+a4L+9YNA;-vti?PUng!~jvPL)xhf1-O@o=OnX2q>72AKJzcvdW6gDtTvC&kQ_1@aApS|B~0H~z(hr)`mE_gw`VCrV$YhvfJSDEYTJ-0b4+wIoh-Y`9q$KvWtR2=rY*lrsq>NRiF{6iB2Hl&;;$Y8o`mh>Nvb#Yl0_qWZa-MyWvn=N93`0-p=5m)C!QC)oI@|x}BWAEnU`|14o^S1#EB#P?VR8^+_#ZQ~JrZ;Pvx!PyIM}?7lS`e|3kbs-fyd!q<{-Qe5?`770UHsNimR*|Yd^{Ez6cr}1YKPOdf9kjG-Rs<!W`Y9-0aQoB1}O*z3Jh6@#)L{ph#@89DzU&S9UmnYlc&Ssqa;+>7}=<xq*3jZ+nVq8dt-KgtFEfC)Xu%tt)xQ;q-QCpdAICvb6-7Ivuz`Wbkkc@)}>M*vH0}8*QU-1TXTF)x$abep|$BW(-S!!Ke3fDAK^D8CP`&34Bi_|Lb4>@Y-Q_v=e1qGWa+{>6}bS~OZQ^?ZU63xo23U92*~>nQTKZ%+{9hgP*`Z5|Mzv%n=Nb2@0BzfizTKpe-*P%W!uZT^-?8{$M2<KZn^(|nPqP4X-X3lRY=7=rF4E{T%B?~6;luk8`~;RDgI5<Q1O7%!I26H2}uYE$wV@dye3~ZBc#DMV3qZ`8*5g+Y=5Q~J~$o}L>~_)0?7J&rUEvk;{sv>s!gcj8m;ks8rPw*hr6t&+WLwN4cYx7#jYJG#*QB;q!`5%aL~|>4hjz=``rh0bZ~3@^tR!2DjFj*c9V|BJitg2M>9_``PF4{{@HuWsUhSfI2M<QL~X<>TdG=aCu3*Gh)dQ)MJ2Jy{2OGUVhcG}L$&#IA}k8-bY5MP4@|pQm7e9|ueCN^<_9KE`SQ)FHk=Llo;9q&W#4wshEicfvq=&am&HWtWm67)h<tqIR!87$I-JcXv$i*T&&Tt*R?J_KjoiF^mpGk@+xfM2CfUnM6&4i@77!>p?IB>?k7a9q4vd~AzqAoHBh$Hj_%E#;<Mv~2%Fkv3ywz&<C5lc&g@Mt(hxaB3G_cGHExxJx*_-dF{=43O-+ZUv+ng;oQx!Wme^npTF`YFzU-$c2aZ226t(};fc=~(2t^N9cI&%6hx86p*me1MlHCyk$cN-lw@%!}=?|c(CalLuU=j^8WljprBX1n{o+vL;J>|WmVmiW2vjraMOLsANaa?pUp;oci~I52h#NxE7{Ao!G#R6Hy!MGPS-a6qrO;#onhFfvu=x_~~}^RGWu#e}tbRTdCD8?Gd1I!jTRYa{Xb%T1=5_y`T`kn-FFPAUnolLib|3rXVCBUN0O&kPI+kM!|a7@7<XACHv#$!sP%BV8E{qO_?fI+s*Q(-pOnARrwSFLP$x5XneD88xC16p961edk18M{L{2+w?pe-t8iH;<u*UP`RBU5x=2!YFbzoHPio_GPL_4GiGLEGcU^BHVc(Pu?iDGj7AUaVdP<XfEbNTI4ULrR4f$LAT)hcfcU7;paP?)5DP(kj8rU$mR1Lf8Zi+C2MeP@6UvC9M3aL<8GTTS!YVm(pg@T#7KaD*c-RNFJmiMO<bfv$0S>rKs=-GlhlNUnU=_4b9;|~&DVir2EctL^0pLR^kdQ}(F^`au$iqkkLL~Aa8eL!}mXiwT!UTFa8BHLI2*e1&kp(8Qzz!Heh&EV7<NyL-!gPU92~<!}M%2iI2_T|G9-xO2gy=yu8ciG_14a;cjRJ@)jH5&(#8FWt2+<%6;G}X6uFIhWfei}_FozL~D-=R(xB(JMNueNu2`;dhC_r5m$^qxPIMSt=dMO7XQHceLp`t?L;!NnAKqwJ`@Ce`}0MCR1P6DWCaIOg&0grR2l(EjItup}t0@JbpBqR+<V?v1}NFlZI0YoH>l1Pvx2HB7z8OMw=3Wy8{3;;$50007QVhmb)R^uheC~cO3Rr5ClK%E0DY2f;%i2>4$&e%#Hz|azsiJG>uZ$g#vDh-E|0u-#i_<?fZ;t9_ROiZ)ru@WOawfg6c5xmvRQio^WD?!lEm2JtaeVPDZYt_;7^anWbNv1ljqtRgfv7WzH!IQ-0u6_-GWyC&3wP_lLY%iXAf|t2fcOkoLH6Z{>`&fe&0+2B^*xt-d?1S|ve2U6B9`MaAv<Ok0X_xf&_;3vt9L<M3*Z$ZYh`z4{27@YHW%N?b7-JUv{o<H8|IXdB34)`Bw~t0xk{Lt4^^gUxJz@I=p$d5pPNP|q(NTh&1g;`tr|^y^X&5pB>dMDROm79MqBVpJ=Pp@jm%D<hAOZh7-8{epq<lPmTIpuP3f#+_QWM`okw6D<US{UpQjH$VW|`j;Gg<SMT9)pJAhhf=AZVlwO$b=C%8Wi+I=r7{&~BHCqsy{d?t3#OA`c|IEsS7r@whY0pIdHuVJ$jr$f7(_<twouChsBE*paMff9I*q0pPqMJ+XNN&TlIlePO<ZN8J>lJFNddspL2n8`dm3?;Lot8A2_)g8(Ki2dW8K@Fn=+YA^N2uzjCj^jxkzU~A_9Px>a0W6ai#1hiN~JJ#uqOVkxP?DDm%k<np#Wh=t*6hGgW&fxgice3oO9+QM{5nT$>#9!4v0%+LD$j2>sa8NArrr_I{S%$&{{K;*QX_vG!mi|IcL6svDh@$@&)7{PEdFKDJi7LMf8bTnI`*9+a1jiS-8oT!j%u=-IX3G2M@Q2cy!*D-yrZfg7mDf~ZTZ@f)hG0rh(o-ZsKF;m5&}wX4v!{M{AaxD>D}c$XhOtzx+oWEhDXwrE=?|JzG&PFWUl@3qNeL%HgA<rca#%EA8FG4|3^$g|v4A$mIHYAwv{j#-D&ioUJL*r@J1M&<h%vSBQod0>)E;<C1eG(}p9er+go~S!dd%R5e4>!&nr@PUmnx*|cH@U*BCF6}giA>%3+!xJOd-W=HZ159)N$f6$8*qHd^*K?%+xLyY{<m<G}w0@OT%BGmw^Nj%cT7_0gt!4hggIgprZgdrtGqCkk#a<=0Utu7R|HmzOl)*OGdQZ(p4E+Kf}xiUK}RTFvY09ce)ui$p>tEt_2xSL8e3Gaqxg|()KQ{^ih(xBQ>!Aq8QR1jYZ;;1-e$rI)Svq%nx0&jO^@j?=jCkm0yAYwvh$+q;8R4mt9rq+ly!id9*%*Mh)Z}F-dIy<xmP%3mTp&7Q4r-6ob~0eq2<=D*YP?s)Ex~o5YavF@oQed%}*`9JpONdjvd&(f%q{?OUkN^bC(mL^hVSvEwby-wog>Bw;WE4=RufkP#Pk>b7$lt^XNhSmktBNlzB>guC||5f29C=I&uwx@RC`nBdjg5ecT&?Cs^9?Ss1&LJwqLcS!+=#y!w@#Ghyl6?RiqWe~Msy=NW0p`Y`LgkdN4-r_O*j&2k1?X=E4p1;ou_6#%4fDjj|{9l$Zdbn#eAkzSAT7a__h7(Dwe>et;;tnY(Xj%I+3p}?toZ6y?!;&kt;eujd7j}hWMuwb4iO9t&xx?r@1@jq{4Ty6{*R|BGpR~9mK;cR762t<JAvQ+D<|+-$V*qta+~u_3R#ai+A=L)-I(hlEOQll`!nTSJPC<zsPG*U00oTuU@LGP1ihA6%HU@kkHn4Jn%YM_BxDO2~UtFId5j<A0<u9<vPxp4v)L5h1T3qgig&fmDo65;G_kcW(dKspd>p<dIOlssK1EQ6EM2wf3JUamB(4Rk!oiUFlAFQwdCC#6Yt^It3viCirq}U^u?3-MjZAuSw2tKV2Pnmcp1=#<9e>CXM_`20hWG1NAu%PmsZT%A;V3((_fObdwl;&k_;=ad<+{8s=*$Bl5M+hE69qIda1@dAkEEtO$$(o+v(D%#N-FcjuQ%%f3r<&w})9C0}-?B!J$$7GNm9;BMOd-UD1748-z346k^TQkP0PzrD&ib5sg(2JzGWqd78BNpM4|WVwh-#=sU>4W4{;zYrsgV|D1J7&SY5)15SQ{_^_^+kF%mVKj*<|?RJdHsmv$p+8B@AqPW9X0R*RSJ>kdFTh)J}ARG?+OBN2~ABdMk~{swvt0wAi1a4ysRjlvj6un1R;?OaBTb(RZ`a7><QNkE2UOZWS;3+~#$9VCgX=6t~G32#}1bkrrhx<+1gOo-u82D=Gz<C~yZ(@N<&0gpjFn)ai!Vv1xQOHN!|X`pGUiaCcyKFrx_$gJ=p#C1RPQJl%rRWv06o(g6x#FVs%ZwJCt%s*vt-xCb5~oiVCt<a+C;?EGF9EdT3H*QL5;hR55jI;lyVotmk_Tv+io{DkDk?47~BHb$Y!ID)PDVFJ@aP-`D>k1C^``j$%!XynU`)5HMI4i=7{ba5uh5d5LNHCo#`P|Jam6O_ByMpm)HW4C^}M5S4dU(dyfkG^Ds;S#<cB2|P;OZt*%>Qe#i<+2sjn~dN~n5!;@F2D>#OyVmV^SK5f%kj1yqwy!;9hITTVMr+VQOhEj+zpJf;OfMEXNHRkSWE_6?78SjY6geIX`Aq5u1A(jM{14G_-~-$#JOjMvJ|CpkBazZW@r>qgUGL}xw8VRA+q`b>OxGGj&>3KiUsCCgry(rj3&ru{sFlXd$Dais~lDtx!s0a&|sA!qV|$1VlufW$&rH`g5#@4kg?hdTz3+OZ4Ayg4FCon9e{d#--yu#PU70LF`=7cflLyiY-H(mZ=tp50N*k<l&qDD%nS4lafKCHn_edD0ALcyswkoY4D*bY^=qN1X;R93Z&{MTJXRugw~J42nrSFz<4h?u8_<|2Z5{~x3DMcts6vEh4CEu}*%n^?h_qTC3=7|O^>O+q<UCw_g~3kjaPMl7Ll1DDaa}(r8TJ?7g~{QyeFgt1TDO?7DKa%?^_X7k7VI!4JO#H{=FRIWnw9!gK`nlZZ){x#Q0#pEHLs1ujAc+&sY@6+H6=x~BR2#d`Cy6D5hsb$G%@KuKr5v1{^JASscrF#`APgT+Dzi~YkDYr*s@px%c3X^k|GWy9CB6{O$fjl<`-oL^s!WGmDJVqYw551CU_~(AVNS=EsiuT5Kh-iIYQQ>^FDx{H&t(-rQ(tTANV<i@w|oW%+$tgTc^Mq)CF3rYqr9u)Mp6Cw8pfOIjNU?gof&&DZAEdza?5kXd=m;P?vjt1i8@J|Mv<=P7DA5g6%FnG!Yd-_7%)+u^iaine?e4)F^4Fr<k@4P>Rb2B};6uE(=ih`qzdam&Hnl>0gyW>5gQsADd;QNyL$i(#E9K>pxs0R@NoqXw1(V4gHwa=fk=Hxg-vl#t8xAKaLzlo+Cg+UK(rXB7Vj;n_nO07oRHm(MRLUkQn|%-epix->8ht3gDBySuKKqLY!6DiyY@ybIbXLVN!!|kC*eJD$&g3GgbUw-;^*+V{v4&L^*oWsB%Ic#Mb$R^D-+NscO)#$`fQeML|AHNeR-%O0Fb4C$3ZLOq^#FXde>5pcZQWYu=C1lrYLQF*xJFUUp2z3_k8IKq7#@%I<}^SLLIEWQ&A;%Q{k`;S1<PuP^j}F<Q61LNyK{0FLL_`SPwy7kU=Lr8>iPHb#ScZIL}$Mq2r8hA;z7r7h^M=JRg6tc0wr|IOB=s&@nj05I-fatVwV4Y|r^nA{(AFOziaxd2V2HQ*kciS&f>q6$H_s4I@klalRb$K}69U0_=1Pwo>O8xpebjvxtb_lz9MIj-p#Tqa1U^=@a)I4Mn37$5z*4Z?B{PPyWnlgz*cmj~HB$^mxH*cW&;bvk3>pK|F$2)db5uq3Jq9St|P2;iQt8_6Q<?`-p`X@Ne#h+`Z1R-<toloymFWS@blJ6W-x&PSc!zN{JXUF%pV8SR;NP^boXSa{*naRTom;HpJBphFI6^pyPVB_e)H6nz9tm=dT}GbI?zokqR%fGhq0phaCEV0y>a0x&!ercN8+&Y7xsGO}7dE39qrt(~O#5aUV&kAzG{0-G1a+fPErHG-E3tnK@OHU}bkw#>i{txT}!;Ro3!!r3wPL>069t(%=njmnXD>2+7rQbVV|f@#s0pDqp*e{SrceU*fP#?KjAurY60Wcvhp1r7NORn^Mv*!1feiUvc>xKpyPI9~*TPbYq5p4*@P$_aV)6V;(_$Xr8YU<9Q4Y$>vf`~TS(IRz(8^nB%t3cz|zzKu#^8s!-}5ky0NjY5M0rrD!)icxCKfBt5d0%YPy9q2Z%B+X4r#vZvR-bzzr;ZG0-#Xfs<A5V`%!od_(kCir<u-x#OB_03Mu*fbaqW<$YzX5=f7hBwzrJl`Uv~7!(s>)*)#quw5X@=O^-62~PKN!Le>ydG>Epb5N-?AX|HU(wKig%lWVyUjL8=)4k?euEk7r~7~{^YToAOV3gcb7YObNV?!6ZFe#O{190LeYjH3nv!rofH&~5`4&rj7{^hnkLjjrMMbx*;d7cu@olYO(3mGeJ%Pn6v5V&t$wSv=h+ju+n3gKL40bEkd8501K96fG*CC?yjDRyZFK-*j;iGO1G=<VLoR6>n=_d=e_9fhNOl}2BZStKUnBn&4EatV!jX=j$me8~BpO(8wloy#ZFm=yjfkif5tUcOTqPVEF$gn9Amr_ETd#gc7bBs?Lk?^;K|4mEVB8k(dHxT9O1U6bvrY?w)1|<!fGd}RhFO3iB_hO(f?*OC`f-_*@5E&d$UF{jX(*L#5j4zjgaG3i+4{27dbC?v`uZC$@g^c`-6RW%OdjhE4+W<$-JrG*R5Ca2j&7OS=n0;^XEjl+5&qyHR|BYZ27L^uWw<V!^2MrULnNEaeJ7l>id`y0)MgD^R_{nnZW-_Iu@Z~Jh@L@>@Nv>+A{Rg;>lDy{k@yRtiPn#Pb6`o94TYLR9V{b=v-mq<#1|b^f8VV4+K^duT!+xlcfp3bv5K_B&qID6yAU!<PUGQe#Q%a^84I?ex5eK38Lm<`3;3VMF<OGELg=T!IdbYW1wT$YmGqapqxy1x9r{NFya?I|V?X)2ig{$<4PW}Yq;;szc0i#dVZFOcho~nF-n`oO69=l#J|lL*F<%xeJ}(~%3~=tQJRAGhEgkdbgF}*?&p4pDTW(Ob3Gde0aUTq~S|0tvACyE-1*YfGOvb<?_Zg7dkaLmb)Bg2N-$j2h^79rb(j-GJ@lfc*Dg9}GPwVQb4S^<7KJFcfK6*_utiqdIF1|fm1ZVgUwZ^2QZC(~OozhHE`ki`#&ZbJllMG-)NTkaJ^yTrxYWoBP7Fx#(hU}<;r^MFaIMlJEZ>Hvx4gX7C0|ptr^k<ko@2ex&d4l=1!NyVx2oxk};9!{7s##WubsXUqiX@EZfl#fH=DA8{78CZt%WoHZTQzMC?O`p>{VFyVS@em(=kWkG2rmyBuFD9O-VzzVqIR)hu6#ZpaasLA$l%y%LwUpkZ0jr`kXx_KhzzSiyF!8RFKuqt1^Z#7ePBosPP$ffPMT+G(2W6m!CvR_JP#!I;`WKzSc)FQbobW9BPafFSPbqFE@_uton#8OC=rqAA(GdnrJSk`0=C1SRP}9^Rj3$td(ycdo%HN{yKQ@7S!|8`VOkWcx8wvJt{;x;LyQi^UA5(43d5@6`$U61dRo7EAT0~A(Q+&{SFtean6ThTyzszc<VSoZKch}c$b)aMvwjgK--SFmYp%lJ{A5CXMi|0~J`8^PpWc8t&XznJOzBK0IWgW&khIAe$`+JDR<<TiDT8l)l-fnx(6Z11<x~jwZ`C-|`OFCdxC?5-05K_wDh9xKo!$`s;B2cn+7>OmeNVEZbP3SC=)y8O?-@uc%sbo@M%-bityPL)wGQmI;~C(3%tuN9zs}A=FHoZpTtD0=<K<7A&r~^9o6?cx1PXNvL7{QIk#tlZvhWTkw2&_}zY<DASbFEWMvP3|U#bG1im7z`tEsS47`S(?Z}!auR42vXyq;LN!BQi<u~~4LaOWwS!?<_C0YnC9Y1*Qh#O%3nj}wi2wL8Vt@J*%2o*MO9o(5pis}+K3c+BCNnQOO>s&t2`a=EGLUizY5>^-^Hf&NQ`p4rmDC{5CX%BH9ZWvO|0g0J0TcDw~#1E|alvF;(ZW*@t|x76+w3>5Kj&v!88dW01xfNSfB<%mTw0lAYaet@8ynES<{kN$%RlK7C0)W(YJtVsO+u&WjL2^nWiKiX896Vf3Lwkl~Uvr5K{f9JTGOmdY4^!KB<jIVkQMAB1iT>9KBl;5O>py<*wK22zGQikg1rjty7XVdfgwGW5UdIZ%fOGVX_p4`OE^h-hQ51tn<JHTk{O~XSuEwy5iBBTng2tvK6d<t1Gp5dY7MZujxe~N#DEl`<m^Iz84p>yq+ZbDi<b?2_JAw%bk@Y@e4cYm0&uf$)PQkfj7#Sq4!R&=ljg{?a@?SXD@7csAp3b7wwd5IO#97ZGKoWP0|5G}O}Sb{PnsQ3wD;z^xQNRaMjAVzU(KK7G|a68iy{!MGgPXiVWdjHfNJJ-#t_Np;-y(`RcU;73ue+>`ov4&^yXwcEU-lp3c-i-G7qCGke&Xw&)Q6`C2)T7TyTmnGZrmgH$$Oxg<zj3sc&8td0pcq_V)V<1|f^1WyUh_(@P*iK*wQt2S#||Q@MT4qELC>ZV7YPcWo2Eq}F{bA@l~;}JrH&L_(Q$Pcw2+J5Gi)ZP(t6k-dTN2@L;CFU5aGr002Q<bCIfYajApIJo>{SfCfR`Gi+9NkaJd@VMpacVKjye`b``cs&Sgv2j`EjCXE%46mZE^*hvUiFC*|EqHD;xLla8bq54qhli$uQM-eQxAKwEJsVt+qMggc#1-L@yhX`*g2m}94PZ<1729N}odZ?wnMEoB5I!)C?}fBq$+$3<5%D&GL{ke@x^6I+YXb`y5TEUKAo;B9FUh5z#4-^8F%Ai?0|c*dXCmw|u0!`aD56gIk(VPbng=KE8BT5@o8dxiZAkWMs;DVJ=86OitRN#kKB1hc|?(#c~he)?ij$ytnn+f0qw#AQmjgJ{B5yll+X^RK(eifsr)AWR-dHC2x|oXn3bBTXs2Gic9%TUm@iP<Dqgk$t2li9azaO@gpAp*nn<(<6g}%*IxC6qCr@53S>Xv9wi7*Q#t0ke)SVNS&8Iw{qL^%jRQBm;hpu<CCO<{!E#XR4k0P9!(Pt1u46RcxGkuWAIz-<)M+v0TVr-@*0A1%>xb0$T4aL>e&s_B5|N1?M<*47j|WUDu{JZ66D{H82#mSzRs+>;ca+C2&M0rC-U3fHXc(m^G;}bK~kU1jN?eoGOYI=`6M3=i{Ri8QU~fqWEkQbOtKAC4%b<&payQ|`Vp*b)Y!n&2bHPZD9vfQMKQ+N=h7Xi?1?H6IoW7)4YtK~f*FW0>MYVZ6sY~-**&iDPY6#gvXCi!0gD^pa%m{bPMcO{fo;P-5-u4i-wnj~L*a}E+ktl8SxKRv=l~p4yd%r%6<rg8PzZz+MWN+A7ZsLoJwrlRC3aGgXYSni#Q=apXllWLU1L})^Sk<@zzL#^mn-AIrFW=EQ>mVbsBbGfW6P$*p~S5y6{S^AJ-xQ@d;d{4BEq|oBEqUiFIjQ~IhA%8i^)0Ma=JX9`-<2kFY_VzxtA$&?{U9*@SpjxeK4BiPc&7kv;b%d6G$Eioq+sW!&iI%#2-Mbf|N2I<2w|9=SPsFlh<i-cVig31w1Xu4(Wgv81ZLj7j!{F6a@KiCbVZNxKdzr@iteGacr-nY>2*=GDUb+c{!Hx2-+K!%)2csV$j)T;|A<fn(uQoklirYXVidXH7%M1^$k@>lqK$1bZW1%d8M<e7l-}CN;mV#m}c6-f(<s{-D}Mz%LcPCiUfOK`pLe3Ds%ohKu@|t491Y5TSJ+rtRdEO5FWq0mkHG+krM|Efi9<c(N<j`35k}~k4_qAqcr-(kY&kP7IAb1GIS){|9p1}Tg7sq_wa@g&7J7vE+~vq`Qnx{?}!yd$?_6xnj(^v#-XH~qHqMImu7ZBoFg~#0et!InD0aMY09Ek|GIMHo>>8Tu<X4mR-Q%ryEIqGW|h|Hpc(oOvH99gcSk_Ez-zia!4M#S9O~+CQ<<jM@jxLoG(em3x2z#V@SFEzda8~Yap1P{cEIzvVypcf@YN;b3VnYx%nOCnkYQNyE?3HgbVWecHcQ`Oin2W;zF=nHZHuyIbo25K_jRwp32)%VPV#ut7@9&&V^mN_dz+dl&%CyZpV;ep4Ub?P1Gm7U@w`tHdS+E-d$rimx<b9W4)KoA8a+c$+^aE^;jT08rKc~BS0BBLYGX8*P+tLY6m-=eEC{q2b{_9lP&g<(G(X-}O3mCNpiH5G-oWdZ9_EVZ#zxv{#5hwamyx8NZDlBr$~TF5a>#k{vD_E*8g5m)G7R!$$lQ2?O{w-KyPm}w3EMFmHBvWregBspkV##+c}vcG)_8HGRq?K|kZshHzPt(~m)F<A^t6ZNFETH6u;SejwYOns%k58h)W6JM23gfKt#F(T+^YY;dci~geZ0dL5ZzRp0Shaq5HR5qdRd^dpu4X;ID5~)V@?Y{tNX|&rv*{n;QbbzZBW%$bKCx?4sf`KZuM##+VP;*tx<PHRm0HmcVZar$e-e;wSV7~$CJbKOb*9yW$e+l4E7&xT0}p#_&mO0VQr`*e72b;L9fbe)aO2K%aL&fclzTeT;^0~a&H5aZHbcRPl=mPQii3>P1Rue#XgP9ViOL&i$qq~Q!7BhRjW-PlqGsyf-OSEafbUybv3@pGFkC5<MQ2{#)-(Szox~~>qcJCjhpo{Q=1THNXwQfY{ld{qh9KDg&VP70M}y&3t8@sS12_AR1X+oQRuF@C=)Msf&Q*=U49`_{%OmGc$63JWri1+wW*b~dv6pd+Fw}(=nTV+Yka0df#7@CZFE}D?X3FoYSFFxR9aFU0}C1GtDi?~RTS;9soP?oajmkHSc|1n(0T;+0a#y=Bxu;0x?;WVl_YS=^bln!$pJK2`z0MPWApdsF)(t<7`Q$VoWHzWv2E(RvFR+_l^X&3-!c`{nC%iuzQRt$$@zd#3XrH=-jJSJ1th)vFvAoDc?Dn<fzL0c&>ZAppV7`v*GgSm7Z}m0N;Y?^(aDpFYDszMA=Ust*iSM~Xv5&bW(Fpy?5kS(ekR1)O)jQ%HWS7Fm9JT$Uj=X=0IY>bE%JtZQ6w~*bVbhB;}Hn3JB|}Fa1LURbZaG~o9K4}!JhZa70dcUQi2^{xPmnmf$-rEJl5572M9oTV@w5rfVj}F>NbVb9%p4XfLOpsTGdvEk*mgfd5O)VD;QQTZ%e3KQ*3RuqPD2I<t@}?oyboi^@1dAo^4!_kxe7!#d-$7ZLXhNjIZy@rOjL>6_L;`0P7GzQm(NJXy`@68h{8{L<!wTq0({0S$*_Nipw;Fv=Bb+x$cH)n82$Yplzt?!Gc|p;0GoRRlB$}Ic<ys7vCbGvw7n1VmVKosxlEcMO59;DV`VFr^eEPz4G?KPFo?pM?1^rYeOH09g(>hQGZPzQOeviVM=nSdTsm5=aDlQ=I=!PN7MuN<Tr`dpc#Irq=YnRE71AUN9>^)R~-S-hUAD@uE#>0e~2+8HaNekYwo<lGL|6+SQbP|tDFlD7WTvv*qZR#KmFRe?c(A6ma{t$$%vtTF_V6eu+YXrZKq;P5@2rGiIahs46s+?ARQnHa^YRD*Df4De$0axhEl9_VL&NkB_rs(H}MOUQpTrzHhADbr&<T353ue2>_u6YNhhVq=L1O9Dz44MsH)fddbn|kI|&AiXt@=*C0iOwJhOOhrAhGIzbZdZnzbmZtJq2Fng6W8&F2GNrCVkno%klN-TCo)-*^3^kt2O}mf2}_j9_H7yUbXi3~XAQ$)G%Oy(CO!|NJkv^2suX?aE#o@ZYn(>Cfj7WMP>pWH_ttT^25YUsZ_(Ki>l&#ibRigiNX<@32U@G?FQB6WubcDQcK1f<;MxB6veWMb{iAlu0?et<(<}0gB+{DA{4#XXM~xh6|LQ^<arfTtQM~KPxGS;n%c_=)$d?TCX9RH-(`-g8HgF|NDlp{WD54SE3b{pw$AVcm20W>`f}Z#8LEE?6@W?dMC(<Wk^ZAw-~$F;-?h`V}}?xg{wkSaOQy_fN?Tvo%xP)cv!F{%pa9|M$fixdQi&i!GkaKk79d@Uw4N~j>Fw4$hU3mHW`{J_IYz1r~iUlz02)8SO)J7qP;>3uyS02GUSeC!FOZasq_Pt`C1K}-$uRpdm3xsdYL_1RIWPcAFpMI&m+V=sTWY6^mOt#A8G23idO_3{&HT^ym(*pICqHxGW6FBy!ld|vqa_4UmSP_&rdb3xA1n2UY#<7&*uHv9RFem)0EsD$eVYZX80Vf#NAazfa;vT5=@2om_73m(B8P<7at;ABDgZ~z7vl!diAc9L5}8;#~r2~a+UA7x}am7GT=MU+d5mOvw}qT*6bU-t4tLk2~G}EM@QF*$W#jiXLGk7#M~W|eJ?fFtgABZe)9aI_YRk{1ERU!xz9BuC-g@*e^8pQx6tlZP&$N}KDFqLZ92g?<h2McGuH~m4yRZC2HLl|VYuQIxcoZb3ymp%q<epMQVj0!@>og0Pgc*|2*>6M;C;JUUk#Vn&&kQKwHJ7}nYCD=>lJ6;#87aFb9V}2G04S{0EymUc^<l$do^=$wI$G=#|Saz_H9)*csBE0_=pN)V5C@eJxrAKIEzWK-9OQnOe(wti9yak?t3^akUopQS**x)8+Yi_CM-EFor=RX@eTOQQyXbmN-6iiC3Cw8bV)|u;>>O8GvOurA)#g_P5ct+cMPuWVy#Ir`?YqLe8>u)BDZ<x+m@*YS$hSHdx4r9TH$xBq*yS<T{B+NV0BLmrD3f4qiTr<Hi*uheg_+LYcR@UsW(bTmafeS8^niu!RkiLeVd?)Qylg~pnjQgJ&@9(GO)DNYl2*BErHpNOmPImjggG9MNFOI8oRqZ-_l#a9qO);c1seJBj|C8F=t{&@!nXJjm`NO_OUw&v|G^1o~#1Yloh8D0$P4>A>5YX0%x^f5DR~tQIB)oROnkVLCgTYuB6Qx<pjDyo~?I*xWaNaq_J+{=AC<2B~d13a`cJQiNAi%*3!ex+J_{q|1wt6XF|Gsbd;inN9odF6O){Hzr;vgFVa8~Hx43W&#hfb=Tt>k4%;xN$~xvm1J(jqEGo(mEq}&n3OyEQV0Uc;QCg54$GFB;K}4cF{)t_9%?fjo17v{!x={!T44@_HY0Jn>&JF;a6NvzZ0FVG-a#vSp5f5oy&b~}TUv<8)W4AXr<V_!;-mSKq)b^m{(t<0T^fGnD;<mj49YlA0A7+lu=)02VAbD)2x|Aoc9OjpWya#&`H9R$h_=eGVSm9k3(NH%No+N*SJNB^Bqaqgb95U9SQjH15pTka=v?XuLfJ$4Pp}b~ta$#w1SHwz6Y_l%`?<y*&WqEJoy?2)F2)opp{_2@Umbh>)swM@wpT!kn<=(w4$os~`%_58Zl}c4<m{;oBBC$K67D7A;`<Bwp-p&P0+he1-F->Vpg5%sc@9mwpc0<hdHEqv*e_!$4Mn^-c`1<`L_<;qqsX`$=jL$zlj%u$zq2Y0spTw+L`w5M;5c)#9RI6CXY6#Q}nqo}wY5s}Lq~cD*45i5(h7!2_gLN>W*oRDr1iAAekez=B^bmE>*~AQEVy0aYFwR;HbqoWNL6}$wE)K#D?9Ut9gPA&z3;;i}hqxDqDWb02ON{77Vez@HjI6sWP#Ryn`A!=QI)V#RhFgwT!l9WO)3eL}Hraz7TnGOWEYjVsWFfPoWZ<T-I<cAvaad*~LWb@oAZ4VjmbkD%T!sBGOEiMdbl!qoVyCy3K-tYl2rB{o7oPA(NDxh8mjySa=(^7lPT~6s88}oL>^eGt1W$zn+EwzHOhSfRj8<#kFAqU%k&)7>14IkBt$~6*H3RX?9>~Ncq8s6a>Mcmx5TxbD7&d9dE3aaoy=laPg@%W`sDo;1od<)`2w;d|IFkfPirS<D!yrRq?2wW~W=Ld2<ieydi~&>^P?H%H>yAP~pB+fff;bK>k~Zhq>@{PS$rw!{TUMFwbu4=<d?k3i1y)x>(rOXUU4qs~kY&$2?L}&g$#vKk!@Mh+TesMsRb^vYqM!Gypa~zHiYz|Zl45-<?n7F5BE!0pe--4pI=O^hYHW@Dz9Ayg2b_26s$o^w_$+MuX0+u&0Ric~?`Q<^^yLooAqujb!$BBOKL?GOdOj?*Qe=_O{AV8gO|I<st7@DMNuf{XXMK2Uz_ouql0_c+B=b-dz82s6d1SA>kXz#y@Xr+3r%T+(kSq&3zYmaTt(-{aUcEI>q%8X98v3whqDo-!zozi*K+bI7XW=LjbB<HurGS-xkl!)D6@`VMq^vL3@YpX+Z=VK^XZ$u^zSv_XFLCReeF}^5$z7TodEx7O0BhW`l4>2lu^;9rCN;w{3Re4=bVaGcaXfjhyS35WsFNdb*aZEOlBb%Jd-xFOk9n&%>+0r^8nPvU@a>t6HYzQywrj1u<qKiu4cnI-RHa+kUBVkS?J_Wy^2bi*aJY&H1^mZ4I;I7fZNR<D3$EnjM`u(2C$Vh6&=a>K?BbN<vw>vz{!h25hdg}c^Ffw+d2?NWgtH-)FaB0$^bv@xB75NS9p8VCu8S7Q23hW*Ad7-TB8^sI>NN$2<v}J;3`w(<A&fmZgcZC#;CaUUV*{fw@<jje=0g!1L5r}lQG8|5s4^xEn0T+wGBL2ZH3B%Gvm^Qd91^@3i}(FQhuNWD2xCUWrvW9Es}vE`I2HzGvlcaJ6Alh_uVrm<OQ?z^^Hx7VwE-pKRtMj1mB^*LB&E$SaZ?~Bf$hIfHzJNwvHQ^Wq(mIl!_D`?MiJ=Ir3^l4570?$q=Uabb^?>jvLDv8BFccTPai6y-%*Y;V=HClR1%J;GW$s-pTA6!$TOe~ga=3q1%3X4*eI1-_=w?Ai5`h*cxbl&#8fD3fJ@#0yvMpDkYb1d?$CUo@$kq?TntVuo6rBG8s!6TjFC|@bQz4)Ki>`rVxfS9?oEfHTQF3$Vfg0=>uQO1Iqy_rkdbEHq#CHlc7%?CPZB(20b2@r8^Ld*mOc6{52P$Y)S!5s*Y!W<)~|(ZKwb=P%ihMTBxKgV9kM$gm7qT4O#-<fOYT|7aF-OgX9C)+z{d~tR}u&vhDw3Y@^YUrKX&RO-gcb8^};h)e3+ibgr-G@H6DK&a@5CURH9#PE4rOui6fQrFch}KScdnYwXkJrYCRcR9^z??NVxu*c+upQc~<cV4qiF!Iu2~H`Wb_-N6^q=At4})`e9rA-T~9Aw+CBdNZr0yh2BA!;bolmH-)>VSI8}7lgQSuQ67%}|124MWO4GTpnZ5@Xjdp$+G}tEQW{*Cu!mYy*@1)cKM-?7$dd3Oge`G`xTFAoO`xOwNzEK`1+ns_hy}J44h9Bi-dVofl!yIxJFlUIDlq(YZkOkf5Q7%|VRBrw!>pXKVXD_yK-=t2_M!1?6dY=PxS|Qea=;)DV^P`{hQZO{7Xw7!N4`abf4?F+UngP&35dw&VD}K6d@o=j`?veRe{6vIPhS20r~1<VpA|C`D5W%mPHF!IrJII=tAosV=fMk!1uz@FO8P%!-QX3k$sdRZ{m(POZO~)j6na%9(d$LSiX`JKKVYI)MFtX8tJO@s-#o+k4GV+4Z{HK@+xZL5x5*Szi1!&`ADK`b)X^w6DDtziK}|HIrRh^y!TlU=*4q%?di9gK9{$&UJ^5T#pv--Rk?jM(0<~{1)pWA=Ru4s6gc|%2%zKe8OPax&3h(qg*?9L=;E+?zMAfzKDwoz-H0oI^n^Rf0Etk;@PUT4724xcNmd6ci@`JV_t(iAlJ97>-5nQ@8Pe>mwy^^2MSOAKqBz1>e+_p?Vm~A|ok^S~AR<m$2)WprObr-SsD|045l~)PUBIdZ<5|pSWJj2;3-9Z%vm$KZ4-cF(&D|-pLKzvM%{jSK$^})WH<Nw~(HbdB65|>>r*;`5C#YqeSUok07X)g|ly6UFz7A6lKZ!Z*JH`t4F)-@*EAfRG$zmM=V;-`E~A2)-Iu6iy{_?6(Gg2l+?{F&Yth>F7m)9~mVy9k!U!#@)z=<X0H3*r|BPSx#jtS$h)_#oCrgq+dtE$9Jp-w%{@mISz=Vsh9_$cD87NN#cW%m{ZMK>T`z>M0ESbw2z&E*UuYN-ifHZ6x^eaO^IERhvzrR1uARW8uur5-CCqMqk7yYPGkxppoK`6y|~T4w{A<efG)nzLoFf7LYm)p!j7A%kfCEJ3$ok4={Lv>!Q#7SW=jRd;&CSO7!!Icek5NUo=og5<@_Ov|I}j!5NdI>^`NVy4Pahi?z(y(S*o!^+7QS<3%uxu70q6SecIEmPLQZ9RGMc$MQbv#YkDD=wpUmh#AdKDy>AUi@Qt+$)J>Ci`QOl!y>ut3lQ)r!Ny*UPAO-`3p%Klg~+rTdZ#nr1l>B>^K1bxE&3q#jfOhE9<`+RES3cC%Q(~yAOWy|@cSIN$i-9Gs+HG0*??Th6WROL(GQ{HNprCYv2C#Fx}&nB7PU6>Y;%kXxdO|d{vVD6^fdeP5ktdy<I6(KsIuoeO4+tN>a|x;0%Z%jZkgZhC@xK!xAxc7Dtn(Aw5qnLsJi9aD>-4|ah;2{=J;?_4)NiLVK9Jk4z`hEiYL(ss&4IAP<L<n;xe3+thH3_rt^NS(YN*Wqj4G-)-?K>75#e2S!dlm7OBe`CCo-9FSoG^uBL0m4}nced}r}^_h&&Mp%XVvL9IeF7dY{E=f)9~yD8<nW&xn!q)Mv+*$C}SC?l&*9xGd<*cp-j-)%<(!i*570?XCVnaV3DYPnN?=1ehk1em=3g3P^*y%JxA8n}OEg@ivy7bA5o3^ttlNXN%0u7U==3t8BZK5X;fJJxPGp0bS2$qQt=)#>SNpDMNBHY2rR(kv_++g2!#E!LFvo}0WNDV{NG+{GQ=#n<giJJ(qyn+-3k{Ns|42@&gYtfo^gEvPk_lTJdg*wa9RGWIFHpXFG1dl`>%`YK<bE>-%epebQy;Xa8Qw^eGhu~>;ZKz1w&f1G?ptLo&cG`_JtaWX@v${c!a`JPAccBWTl*6pK64d$uS`<D!c6kmuLT-Xnh;>M@vz4_*JL8}JOzV$7#TlKiwAmrxD-rw3i{D}va<$w$lcE?;=XI{nTVbc$9_~He~?b2shhxX-MJ_xq;MU`-yMgqS-i`9GqqFIl>>ak?x<EO-l`V*>AM_XciYIwA6>RcNsns6DE3Yz-NSkC0TUATQ^O83%Kn-&qfl93gbb!@>QZS<ks9@Jg>fcST3d+d0GWZGco4;a;BMbLZBuwl41yys$kpi6xKsOY_3%nlgov38-;EU%>-O0Kmv0>f=7#?K7M5#wL7KDuLwk$EJ33?XA)6?6zNeDPqmi0IBM4ik#2<5Z#Goa`Ta>!e0s2AV_DA@eqUe*2spn-E+*zEYG1lo*^s+kR4C0rIC9Qte1%sh3cF>2d%nZMni*uj?$D6Ezq|-m%cgL9l6!TVf9|MAOoAtk2xF8dEnE*Jm3bfgmX;d%pVY<+(^*8ziG2IUstO4-L@gk%Lx}-!CeWWB>{O%cogH1wNE$4wOh}s7mony1{2(B<^p$Oo;r7>kLGtd(lNtXB;KclZt8Ii?-*B3?XNEie)|B%no7oT#-f(%EcWa`FzdR?d1}De?DRNb+WAVj}0ljBz!R2vBR5Mbm#qGu$;#3a+SN+6N^lsAFioHuRO7w3kx=~xak^Od)b%q6p+!OZOt5Dy%eiLYjX9Q7?_Tt=dZKq)W{IE-=gL6N$UFG*bbMQU*%9DVk+=lHwKm95^Nbs>j(f@+fakOodpN6c9gym88b&DxN1dbb+k_ji{BtJsVhjN87YVXT{L>~L&;_Tr<4}syk{RMH*6?5+i`3mT{rU;2@gN67l$H#r>ki)E43rRU3Ejk1?Pwaz~2yd-u=5a!HPQD9s(c=z?-`FfZY}d_W>C{@ibs}mD3$ULyN9^5a1FS1ftolbPauPwMu?V16XM$Z+pPP)ab0p&LtuEsW!3Zau!mq&~sPz2yEFn3&I>rg$ywt$YJx}AWIMPQd$h<|5a_xN+Nk8+K_<*;`GeuDimtVY4O@Isb|p@wrg-NZAH+NT@3=4^`3z)AsC&@4iSYkZA_m}B|OWvWDc12{2Ce9;^ALL(8?a}%~BAuEf$^CC)d3ZHHHf#sE*TPMeuOksLm+BMW%Sb)0;~pX%2`tx38MIPGYk1`zPB-tmZi?v5spjd$M+Ec`?-OB0}4Aj$Ski3Cz(ob82=cjE24IZWG2>+Sn`xX=!|<2!<=xk?YAdq(S<8*U$XH+p<vr6w1B$2n%{QEs$A(k*=s0RJI%(FV6%<FRP{q#A;^KsKq=a!gUrd`>p`BjhdrCcT45=bDx1*e^}6P5yVj7y&=f}WsMV^H!6S<CwW|bRZRm)6&*xQ$Spq4ewjk=?+~@MIO1Ogf^Jg;;%c%f)Ra!(>cwQ|x7${X20LV7ZSSC!Ju*rbx<B8+8sMooh|wmIb%so7#7h8I^j}~AUjSVIj*7#J`ZC(S;UyOWz|tQU;cn<eObqikNNCx~g6hK)3lan9{2)g}-6Ck1S=jc_+R+B%1L#De!LdW5!6CvZYzg^92qA;#2J*n27#u!hq9I^BXva=pJWRv*iHaWr;)xK%urU+a@YAS>N5(D$;!s8`XobK{a*7_T5l-TV4WSDT#AKLax;Um1!Q~bt(EVCuXbHTCt%ztKQ$^t;n--S2AQ2-5F)@dbg>;Vg6GMuJA$#@d7(Ci>0(LM_S!fBaF*=(s#88z7F33K6ui(aA`IZP&W3$bp_wZ9)EaDUH7p9V7?E|B3v<w|@Fid0!A0aCG78t+77VD=Ph1iJQ@0WCo2${_iVG#mK2)QrQ&@j$nLIgtsi-`trbMSJ;=jW}!1&8sA`9hOTm=mNC^Asi-w=oT$4+vKxYzG@0S_32g%wrM44x?ubK~ujIK4B8B_8{_L3rE->p$*6Lc}&7~U=Y6?5x9#lLy&h{h;^)Y0fXMC5*#US0wDqf#YmLql3Y@2Qn+Xmj5Kj(OpKCrAV9fvM3<PS4)=mOW)B<jmw>u-=>nXnNV`6>gP*(Dy00tLlXfL%-hlC(k$Iley46~sEd)fUIZMx(4FqFUD!_{0&0riLS<)?4shv;)By)CPD(m28ElD#Ma&M8mFVY5`OaDa4C8~c-6sPO){-fyQJdj~l9RRCctKS)JW)E}^>bk+Lb5)i%7DdUeg~4M9Zw#>a!b#*oxbR%GQ)B1^HFo<rpEBwzZn)xa-O{{LDBu_9n?cq3w>{k^(^nutfsF;?9>ulP5<t}kYL)X)ts>8yl2=pRJecm9Rv~48J;}9;IEUJzVhJz%zR)0sKyJb9w5iV=5VdcdY&(ku0|zU7*@;0x8CI71Aqggp6*Y{FQ*&Jmap(aVaoO;BSn$}#s$6KdfYf@KOO$l-74HUaE*3q&qyZF1|EJ^1i1n=z>6qFoNAn3noyrP!67AuAPb<+@yrBlqow==FNyzrc*`0>2B}@8mT(-;aQ9FNS6_j(rD+PgM-PCsGFFH)2bc=}0tX7BzgC5^s^AgBO<4D9d-&>$ui?I(Kb}m&4@qee%V@S=P(ji+?F(bWBY0NSF@v6!N^x_&a_!F)h(YZ@M7bIbPO%K2)a(Z1lH<2Mo&3B^f0A^xX`8dCZZRpg;mv|_JoIw`FI%NEi2O5OYrHzeEbuwba<Yl#P*M}18ue^8qqy&_ynS=O`7Pncb$Yrg(pDZLV8<}vtI;s#PPEG(L3j5KZ@#u#2wq0IP*lQ1MY%xA}RfPAy{xC*~9W&zur=IL~C=WUC34A)wf1x;19DL1g<$dWn<Y-rLF9@+{Ne(v$q*vOcNqGzC(IED)^~iFYQe&;*HxpdqNpV3qx4apHFgcek=E6Zu#72rhREV3bx{N@WP&(&)%l61FqRrZhSi7QC)Mpfd124x_+mM@lFPs4EqEJs*;H{+WM*nlj#YHA4fWH_>kN_QfDA8)myO%GksL(SPV*c|*qy>WSm6+#94dZs>(#$TgKC=kU@DmH?L<7K*04i%4AHT0#F)L>}>noQaGY0SV-UCW=W#OX}3Kc@{Dnpq@7L)N#I7?=H^SMJ|7!QZ;7n}6`iOs5kDIC@<0N$X6Jvcdj8;4i7A~m~<(w_rZxYCU~1^n-bh1d<eeBDh%2S?|VnTLNcW7wEDhU_J>8Z=XDU3QNdK2+%^AWgt{dQ~|3j=ZH|6$ap28+fmIK5T|7u)tFG8d_^Qaueip7O`;89O2Dj4)<E;zy@TuxqWu*c+q3U@eDHAkfq1rFjNz{!0-M9V=LaGbY86tTkQlUTY*$Apuilg(Y(@TKt{;+&;3+aTruQad*vAr5T#){CK=C+G>!QMK5Of9;3G-N!8AvIT;$i+T*wKt)iki*D?$4*`^<D-rbEg(1Fqcyzp_j;p)A3?QY&??I->}3yYts|8kY4IqwDX5o$HA0#^CTWA8-Cc0Q^Px1yB3D0;ZNL)?O@el4Od5PAV3dDyy3-8*5h*dF~GzNHwsEiek@HM<W81|LYrDGU}xyKnN~mBcqnk6Ida+SA#nWcoT7Wo3ekf#1}NaNuvNhECw_PfpD$hGp{U6IqQQdc2a8wVl<p-Qy0`G>r^&ht69@(VMLyn%^N(Z+nG2h4umZ?q=0dIF@qS`uJNF3VzOm;XGZ<YCk-n|Rof;=&ydeT%=!)_(FtmiG>&W!9^xHEX!#48g9o~v%n%FthC+&gt87BX0?aONF2ugy>{g$!H>~c<p(KCSy(M3SGAN+92bNE_vO+{n#MyZb`#-eBDOA4(uKu16>+Mpuzd(fAPf@m%JM^>wLUEM;)xxkRxS)sWJOu)Fiy6bO>eTow_c8!@Wz^Xs59LB#O2UCeTZ<J@*3ArORmN|jipGvBQ3Q?$hBy@_PB*mf?WEcGQi~?QEGNw+ntHt&1=czQ5QPb>TOOEf*uYivnq%p!L+#80=x+#Uohq{|PTslluw)zk59xP=(X<c_2;uJ2lVJx=q)u+J(Vo^9^cmxE_NhmzlMjfs+bZGwL)u&e2YO^|J@DgTCj>_0^0~_6qF*xZOf*A1&#$!<3qrye=GguN4<*sv`wJU5zJ@+rU}%u81p8ZdO9lN{E^nJC_F>?uIFv$^xDEf4p=qOf&HU!31^lc#$v4Qca9Paak{)eB{Gtw;z>Im>I+6jvF*Zm_8alm%1qS#8vEvwzL&wc<+-b6u2#Sg?60@}y-HEEFQG`Qf7$@9!Sf|bC$uzcG{r+S8TYisRJ=Q7>aB-9z+IvSlF%;I-B8zPxgtK!=w>h{1Lf<Thi!->KNfaMoEV=`0ih)+aq$gSukKM~KH7hR`zax=$lTj9>!kwJCc`5;73EGS|y_~M3IJ^HVoy1yar1ewJF|Ig3qm72T)NS?Jp~E2J+s(<LP+xIxA~XavS_VF-h&E1JwQvP$1^nb?T*<BypXYvZ@R|IXv<dY$%=TkoukkB5Lq0+(%qxroL!Vs*q#xb9QN7H}*R+f}{xkA!&i;F_f=H8#c!Q5_vD`OpSl4#LQK)Wx+pQvM+{?ZIV@pXls?+LLb#pNM0Xq&f@JWp&zB7PC3_JyUEs|%SNUe?-UjpFGPtm7z^Hlz@v6zTdC;+DAM-RXia{um#Y*`VxdE<Wo0zv>q06_p90Vek_dM04g@aBby>+G?NTn!_9N9?F6IY0qGiZ!E<aa|?k!QsBB?>Ub0j0jECF+;c@rw}=1mw5E_^6^>j0SbUs0Ab34VQJ_9o)W!Vct+ocXxVOhp`D8WOBD{Ih;d=)Ycv^7#Zc3;Q8$q(pmIPkFNk2ok%L1Q$ajZ{8j6BNFba)v+@?K@TyqQBro}x8_lB7Tv8AWv4r}mmL?)ExAwCEHR^#w3G!)cCS3HNXhH8{&>TWTKYJqdHaK5Qqz%&no__Ps`lMrjr@AjzMz_?hR>He8H3eV+1)D)7DRv*^V67j1G+++Jx!TTc|z6iW#a|l$H<RQ#NbI27c-IS6Lf$yxrF~&0np^Sh)qZov&YSRHl+A0B8wF;*{>h`9q^8IT~NqE@D7P)mZOCs@j5Q`cj)jS2{61(dUg4iEeZv9F<JV0no?1tV2f%HJKMn=yV@H)q_1N6#D#18{6r-(;S-u-D;aRf{7xB8}7Aay7pX*dRw@Ga%fD=T+NV26fN`xz;;VM;ZmW4!0!*u%enn36O~%i6xkL`A29vE-<Te4D^7v)N;AgW0jLl+d1W%?O;J4<pZr_-ra(*i>qLULLyzrA;3IYuql$j(CEhS;fTSN8U|)HMMxc@OH|?Xnsf0L~K(ZXS~=?Zkl?jiM>|E_j~B!4nA&HSipX|hL<8vr8BXPM@gDL|2SVY^})_};@VH@rEDk(zRW-D(|)*>v6l@u2{*J<bP?WwMgFxT-bsxnlCJv{^B;tFT|6;k--d?p4+KY6^)8Uc<nS=S1G;hu|7!nNq$cL^@nqJLf^)>>Jjwi)zqdxRC+L)#!zS!>m3nq@1He<6=qqY05>Xq^rn4rjO0VC~&AAPXM^zWU^NKjJL9pIuS5P15&&_RFQ_4|IS&a|nPW5SmxsUn2*$j=PJI61Q#5|H%;8b4M>8#l!Km-B-3xgfIC=3h(TloO=AbR3s3GBEj9x>$zf^=%9qSz(IoA2qzaLnF>8x<uCHcB}b!=ZhH{+yV#5|e)?GnTqb+_3sj_M>wjy7mDXQj#a7Js~ks(5rvYCthT-<mHY@%u9|}U`3k)iuM9veh=$%@lmE_VR2CFnwo4JOnOhpO4pMBysM>+R{vjzS!OC2)nnu?wa4oir6mU&2#+*^rXBq%F>C+^&Sad%CC-r5(Qh?Q5t<LOG>7_DmN>9xN5lOII2R4Co)I<&f9(mEe>p(d@W4p-k6*u5(}GvGRCAj-0m8)J1(O@qh_0NT@LE4fU;^WfLlk!^Ud0GAVF;~JD9e*%NX-Bvvd{>o7$+f-o_!!=bP6OxLsRz19J_|(qj&M2^^|W5X$fij*DSGnP-ibvC*nZ`OuwELfG*G*-nzU+O|DvxH5p&x*}snq^J36){we#0**9VzmlBAO{ck{|u@Mplf@*3omBSK&L%Y^)w=}>rA|*k;)$d}#s-UZ%IFMHLi~HJPegP6ch<Xs|lE)(=|7^~%j{pH}LU7njG2r}pXwZ4;^ap6L9ABdR;o_;yAt|HJiKz9+qXO?pt2Ay#AmmB%vXJ&nF}kFgUUoppzu+q7$Tg0~GX{}~AF!Kr1A_C0hlTtdZoab#4nM$~5#K%tr+}qBY~vr)w?Tkioy+cgLGBPhj4%ME(n2UObsNIef1TWrVi^&~PK=4Lol%mst)C(EDm97h&4inTqCse2kby8b05t$O09U2CC@vjw&P7=41^buRU)OZ-;t^?04qhV9`Q}K}NW;NEPji9)zs_ou^HF}7au^R<GMJ>SWB0>`BN9<e9{<+;>nG1M0TvZ#suVEP0p>N?JwDDU?pU2ea`WFf|K{U;i}TfVw)5Ccz965tBV_{9`vo(ZK&8=n84NwsQvvMht61~r`!CuOK&5{ARDsK3z!Yn9oiq89)1b*piH<nTzXNIL6R3++XEWy?XVuBg)6~d-9}Qz?O^lp#nM#i5z+cnqDU$!eMu`6nq>@5?lX1{%tB^XfT!HYYp*EW=Ye5JBVJOTYgAgIaNqXYgXvjp;Fhe9GDNK#RFb8u4w0T~JllhusU_t7KVIc}MH-|4oBt5Voqjyh`yk4;u4Fpwh5%F3&snuH0bf^M7Xcr{04t|fucEsR6o>?rW_RPD?IOMsE0`{r;iykpdwCHD7^qRqmcjRQL3FT<9RD<|*g0IWasZW~Ej!;$zD}wW&Ivt3RMl&x(i+X`=5N`3#io_GswW1ad>#6=?a$k!2J5b(n!c{!GM-?)ST~cWbP%tDrWBe3?TpYFp4*~+uqTF?KVIv6<A!L8*RaDkYtRt5c5PqQX092wbWW_yjS_AZhv(w<DgtYxL$w*QT!_0i^$4t}b2r{T`B{C_=slyNJ0|W1ERImqM84>~ND1Gtd$lsi^?Iv`QEny&7IFm|pEw;E}RLvqN*TUqH;SfD6Ev+U?X<e6d@}l&%W#TfC!onca<02$Z>PjMG^6=XX4$?*MU2H`?;EQDri4L7|v4NPhtmNSuQx-qVOi>NuBAadk7w|DsO8e8r>!`=a;rbG91Ib_r?H_;4T3-m5=0elAyubus2to4s;>N@`Y%|lJXygbpYLSxlC)>v8R*>$=Ff&|uo;{IGmYbS3Mc&OhRn7Is07Q{t*`FSNeV&mp^@gOw6yU?)!rCg(z^lWMJIZNeo(fD!L-T?yo4u3TS-&gZsHGh{PQD<>d`8G1HHboX;qMe83h}yOR8R_pH3*aMW#ve(j!D|cW8X~H_wBKvZ+;Y3kd@F)7ar}yYaLH}wDlMh7^<6!Q`nxy$jLm2pu*o%`IO`cA6+pkv!V*G8CO{c;dq09k5#3;s$&aEltI^V<>UKBH2|ibrRDo`L0k_aWuv@?+YtN?Vo?BeXz0N^HI+F>4lIyr_I!$msNWuSTwsoqTh>!z;}ok{ali{g(3nnEEj=7=CSmyVCKjf*T6?pc&r9LZ{RVrS!(k|BS<G+|z^%AN#T8dNGo;zT2tc$6IA;#O<7wnfl`bV$v{dR-2;2L|K9iQVa|7ipaOf1fOv;ak18`j0FghU?P^#HmA*mnGXgqv540bRtY60bHZsTS8Z1Tj&V4T2CO9ALbXy}ORJaA!VDUUw<f0I~4Aet61LkIYQO9B~043G!Is$`mqi~B$-@ph}w*8nT#lK>EtkQxMCekqo%AGqZ6Hb$zw{lFbw#R#bXDv!GsGhHE4PEr7`3uP<3H{+~2oFp2oOk=4*_$)Bq!AF0dsAAKjK_MPsP!2%z4~e5RMW@Rr4=;+ZZdANLC(00uGH<L%7@{uFvk24>%};|V;Ak32Bgc512Hk`i$ho0e@6Qx#@2`xqi#c`TVoF8SY?hHfZnS((OOShho~C1A_jmQGK&)a5<E?_CgkFQt9Y5^GS`B3JP7ZE1Kwx!k9WalJn7ftmRCB;r=Ao2#fZdfl#gB|f%8ldA)|h(@H`A7sG1{Dw7CGS_3r@eWZ%FYgh)I6JEC%?0DBw*Af?w=gX!$h0E(%2u)YIVD*AM`$Jw2nc7i`6Ova^#jmdfiw%2g2JQ{f;!VPUY|d72Wsz7g}>!IXAzAnm@bV~A+!M2YG##|n6SECNY8Oy9!`S)%*qov=qfxht%BD&Or(<GK&e7Pk^a<z~1l@_g9N!EX3f5wt3Ur~33?UA|@+jLiXB(C{TY0BeZb7ywwXVC@gUVh<Y`fo~lcj;5Oh@V`wun_!W-uFbTVo%6f^nX;Ewc5g0i$t@?t52XJe{f82B0z(2k0uSoa908KRgh-*PG8-SJ5oU-S(Ua0l#p9OAa{IzHY}xWuRfDsEhN!GPjG|jrJvv&-Lkw>G%HAes5d$&DG>8fk9ShSc7z_r3aSg{vJUMSHUiN$=BBSuk24;-n@hfjU!vA08`g)Y>98n?C8#fZ)Jmi!;49hSO!$de9=)UtG6P1~C#t8FdKXRlbB?=usfug@vbz+b|^^AGSnUga_giol9VNBtnP#}_R;2<JFA`vM7=}I8I{zPAQa1cRm0}F05IJj1F-~frdbYSTaI6MO<0E3B2r^bX*n$nCeeGKoQk<1ylWI7j$%;df26X+a=&o_Cm@*d}5k_qfU4#Xrrc_zfEBC=QkK%y-?Yagr-W63eXucf^bOIJR&_TTY<0tQ2NomK)QLV3C|F)hG{f(&>1U#YYf;%D<dz4xKZhX@Nq98aaccuoikK!7*^TMG;|UWy+9h(m*8fN1(lDODUL>ynk%K|<5$<&~z5;+$22ga-|7{I8Nyn5I^mRLXiKo(>6-1s+W3oODiUKSFdRIUPWFs1gQ^Xu4#8U_fMncWmUJ)#L7+oO8}u-plD=yyKIqbsD1S8rLIyC)oNE)InMa$LOp42MG=mhWa?FGWvfTc|x+f>+F>ZpJZ#}K!t{3V#ft>;@=z01`4qgBFQ?`2DZUez<`K@ga!_gLn26pOei1$0~mlv)ml8E!GVCRa6YEkVhBhCzgD_~Db>gU4gS61N>TI@RDeu)Ot0k9j8xk2;IM!L2ZaB`lHZH#Q#dJ=R+1usfNvx*ji5Ri9w<Oa!0)Wc6L!7}Bpf;Ce*id5)F-a(35g3jTcdM%Jp)5W650#jZ=EXeRj)ib<Fi-3i7BKM*XS7+H>2z#_bM`G&X`|26qIJ;yQY1p>EAe2o=T<>^Jolhv~j86NR73jp_#bMeo;Q=3z-V@xb)0B6`1Pjr_SrQyHt`gzK^1PDr0_q@hVQb(G}DC0$5Z<<<etCmgE@ebmpUCn5>U?WAvG4Bi6F^5plx4>g>ZM5f{;?El_6~^lpL<H)+rXYHsuJ^7@;5v6>pXw7hYci4%9cOeR8<y4ewpa&AzD%ivHIx6+KQv8y;tvhmRsi68p>P%4gPN32>;=%eVQ_A<^Nx-G*!_t9PJ6wxv!G-1~Zh~XF(|JqI!E~$)eoYY?LjK=ftVp_dlnsGK~EApHy9#32^#BIG%mGe6jdh>-}oFb{<goQ_mg;!iGmq-}MG2$#8kw76=`aP+u?cqe7pc1ze`lJrpN?o`198LQ|u}QBpiWNs#9~PH8^WR;a3U;RS5yCvZr!!&a0SnfgE!nX&=q_j1(2bwTCqs-)Gq|^_G`@S|JBMooNrj15vyv1a&)cEH>bYw(9~G4;#yBwJSdyG^p2IjVKMnP@5tK!dLKyZWpVu!`%xGcuEQ!MxAW5U^jKj&Wi|4vAF#LMITzN*x4~zmcienbz7WsnFf-S*;W+Q<SI<B1M%fGG|FU#VT>w?L!DZ5;Dx$abuPZwz8beTA;s;bHzI`uXUYAgwc)!e(-Tc!9qE;){I+>-bN3{0fZ844r+?gWK|WdZP@$nbgUb+qS=tvxG6>blNLM^Sz|beC#`Z((4iVsWoM{CqmMlC_$1QUUv)yM7eCIV?ZAr~N+9y>y!kx#@NKUbh#sXU`ffZ=mCfv-o{l=_4DPi;XALp7fc_yQis)50_0c?CIKX<SbTp^k+@ITLeUfjRQsj0=lIInWOkqZO4Pf@xkHHIB96UI8ObM%l6Dh$KE3#jj_@=^?lgfGHhfl(7}fFr}tnx1CiV`QiyQ?kcb*g6eE`x`j#~jGeXx87M={gEI)wB?g>%B?ks!Vm0vM(kvW(@-r7nLvb>6m1II~GHMZPa@;X2I^*q}Gt;<odfpHO0Wh`fyKUr3dsje$~@&t2Dr@R@b#<PrF8Vyd5NQTYwI3ZJ^=?p%VOs%YOM)=_5XK^@68MfuddO>CCV&YUTY&27{@~=tzHMw9cqMt}4EYR{St*VoL^`G1`6ppCo2#y-%#}YP!bdWwI-(hpL5x*&;QiVApA~6jnYQ|th{w|jAOM#90RQd@R{2wz^;2V?9IWJjHEZ@4$#0{Ig>TGP7vFSRQ!{4NqY<v^9b9cr^@w3^##=;!M^OCU<UYs>IK`)alMeD45WSoj!s_5^V^P@PSiyj=Sd((BLt;$)So&Qvtd9spY9Bm|V$yD3k_$}wgbAF!Q)A(=&R-}&<3YR=>%oFWNOd>8XZZ&N5<Jl`YXNmn8CHpU0`_bZ-A{wO{Ck-k|7tQ#9UlbjdqN@Q-XKjf8x<<d5EEBmpp?1@CKaMRUnJ_RK)VZp<K^htIw8_zO+bg|1+1P+<e|LJ8bB>%0)6Eqr8l{ZtoVqo{Ho3ui5|?1EEd9nQfru?#u5eDQJQUTo(&**^&H05!Re06#8X6j&#wwhw0<j9r?pftov|BjKRh9)eo6W{@%F4*7G_KOT3QFTBO#}4rLWDryT)%JGqM~v&Cp6=``GN5;42WSb%P7dJ9OsG+IctCs0vjCCDvxkYLk|xi3`kDbbv-l7yotSsNggeM)_Y`R%nW9DggcOV6)@Z#Q+{k*^U%r3B;8M-oIoun(6ygP34fAh{_DD~>!Q4~es`KY5wHTBSVlREl3W)qXU)tf=1x%;E_cc=&(mbm+2vuEr>m-}B+$B0uPw@Dn<t?h#(}VjPoQi9t6EVB1>Kq!m9vdwo5=-cEu$a>v8tjfw<?!VZc(a=LOlxQocvT2s%jaSij%y|D-Cl+;?{hqA0A9c;X!M89#BF1D$OHm;?xA@40qce<y4d(9yo;uG+LS&cs$-F%QhTmK`b*tS>^#{t{>L=aHP#q)}<f^ZhXVxP;RG7<4u63)bgm8pPv=OmZ|t|O40SbZA$e$`%TU$r9|UD`aflC{@#=C;Eh~6mZA*ly@MFLhF$HwEl1Eb8Elj(^GI2t3(E!MA8);Q&S8_L|1P2y^2i?t+cjs&@1>oUKCREuD81-kU)nO7|60G)T-0jKlQgqLBVqX2J)N8+p%pb--=fjO$4>#2v8Ys)Yn{m^fC9rn04ySsN@X(XKu?n-*B-<}i&cwI<fPar%2HApMHm<W5D)+W00000OJ6DtXxv)@I=96;pNii&TG5XXv;+N(x5Gf9g9J&0qodDYD(Ds*B$C&kTE@4j5Fq@I$$tSBJ0rI!uE@RzQv-vJo1Y@m@Nf;o2R7~#JtqAngK&-T0V3%<ig{BtCVhxs(uc1}UtlI`0u|=<X@U@*HFUF4J*bVRw>{tp)0F%C$ecgDz}~U&#5fxQW16!tuL(~0goO*0l8*JYV=!Vb!@+a<_jD1rD;e1y2ui||_uZAW2d=6n*3-gd#^hdha&5u$uu_J;khgN-EEUKcpHY1Fp8^PZKx^&#bW_@g+q$76KrDjPxkw6X#_%(%i7)Fv3H-RVTq_|-+;e`q6h<;0DdYmh_*}tgQ%7E|YiUER{!cNR@@q~vP6gQivk(cWKm-e}*#=0vgoh9tli;q&*;Gn6bZ=Xr#;s*;R^C5t@oI_%P=&lvcE33X6>&C`4AykH0f26IwW-Wfxuqvn(lFx7et^+EjOm)jVaJvLXxY|Yp}1+SeV8GMOa0{YL}=kZKfH!x#mZ*;swioRb>BS#l|XrnJMwC;P7z~vJSPuUNQ=VvtS1*iQa#0YJi3T+Pzd3g;pa4TeUg<a_%ctpZ<TRJ7WfAyspHXQ=Gx~S;|eGtm!Z~9Z14R!ZN{s59gD6FQ;;*u3uH|fkeH8h7LOpzE!mZJ)Cok}SH!QADn;2+u_JJAn!p&lGh)WTvpTM<lZa%?*H3s><RBb1<O%a!k|Iw4Q;7QOVK&3(`<j&K08OHZeG;bH>Eqxr5hxKRV%a%Us3rL-e@*v<BNeV>ctk}SD*nO>0-aT|JScgBFwBkQuBX&oIEnsV5bsG^tctIITwCRV{-5OE&|A3%GBOPMNyg);@~-H+?BdC&p&2u%YZMySn=XuoP6coxJv`bOBzcONAM!yb24AU1u>FP$i484qI#3p7^+Bpu1CrBvfW56Im<(t1u7r_{VzoL>Z<gJpT^qF^bvhpYe1zwL6g}ttpKf}10vZRax6F*Uzn1e?Faxvx-ga`+T|d9<zJ@UTd-{x;o3~U@Z;*u{;R$}(svOHV5krf}u&OM|1t1u-1xaQM#l~HnumW>3%!@7OPu(T}Urj`r__Hx$5k9qeus!zj*?+8}HUl1aYvxuerC_yxzky}K%UvJoXlG7p@+Y#-RE9nX9w6hN_(@KC_$y6qke<<`&WXN$f^oIavfWQb2wj@!kS(H}QyKQbMjhVis0Mx+-T)@1oK?u1Y`E|YCC(IL%?k!RVhS%mH%%jmJYm3NkLPUk!XXKKr$%gp@0_ERDCEUQm}SJ<RP8D?Xs7tooDzE?p00I-JQ%!u9#9r*Owg{S&{HNqBy=|yOEqM!mp};Mgi1%I7u@x$Zjwu^rm-@XJES|hH5<9dAND$Q1@o&21+PA~Mh>m^zZz@k%m)ncHLRQ1Uq>dop<h1-_{t-KZ7hPUUZN_v_agkBV#PZ!?~VUQNwQo#F}`nQe-NQisFBNQMMIvDPYdkW!wMA{6!uU(g}gU1q@z&fu69TxP}-41m=WsAFfo2^x?>ixq~&<*mf=T80Lj*}x4=+R%~U0O=!0GnZpnlV8<6b6)PXKhx&68zthPXz^wR0(uCX6v1PAcHl%yDfnt)zTV##E69=%Y|`&EiD-$Hd)_lRZe<Zq1i&g)D9>u_@(aC`W%BSPYPsl_hK>>o(pUcbr=+XJrk+|TN@!avOn>PiAqnZJV{#zC-wT<7U+^S&PK*TI#^B?!X?dU`8slg2TG0EWl-KE(!3KhV1)XM&uV5Ch+21yYz98|;yZTU`nwYeiN?xW;G*6eWv?7eiCd#ouc)zcpmc>ZF8BsR(kGi(L;g+?yjULH^YYJZCO8Z)hMhJxs`K0J;8<K+h5Zh@KSUo|!{~sE}BWPys>=Dxv0c$yW=*A#1U*h@m<?gyj+P{pV24*)ab=2%htt9!5j{gqM9n%LY|_Oxd68MJ2IJ#X=#&UE)0u-6#lI2|<s?pBFPh#;T6^Q9H44jMAlVu*>2gq;fZs_Ngfl$2R%ag&=0wJv6*QNVNJB=M-(RC817#TdzuuI#TnZpD|GCi$hEyB~o8e4Z;b#gZn)K?~P9$-E0kWm>IzVIEbMq7%=Mbn5_Obm8&m)!-8gZ%e#w<IkloQ)WvaRw#S{rwCi_avea3eHe01U4aj-@#|GSI$XK>Xc$%061{s!)+~2(bhL_GCC44bsko;aRnO|#|BHEdvKFfk<{~=-auh@<?Q{1U0=RdvY)*+Lw6f3T4eb^r^+STk!tK@JVUV$$(G?wvw#=T&@{lur>%SGy35mdzv4MkEpShcXYvZ}GH20iT^mW4q_*KmfUg?`ckPg!Pp=by5VE)A>4JEQal#=**a{@0eUYuFhQ(6un_OZh`VSYK{IKAla^#G%gYp)m?hrkY1z)Jn0&1dW8fy$Bp5=E^%+J}(ri9~ydgk7$x|VOqpA{l!{nI9QC;S&8z+&dzL2$_6PhM=9&N&J6@2KPJVEh?sxXB^5rrEQSQS#uW=n)V!YX8ggU-YCnc#Mw=0Is%p`8pVt$tZ@cyKb$6vUK;b<7I1`wFAlaWe2u;71!iU-IuG~S#EzX-=OgYa#MOK?oghqy^fNNg|6^xKYV7wXU7Kw1A=B(@j;=CoN&JI!1rz0Z_u+O)yW)eBzIR$$l=}o!kf0Gbss++P12jNBL2ZPnc&!P_624eb@c)WBBq)3a!8_r(mF+A`1qP!|V3+;BB*%s*V{*z{LDmUZ@4Z)cKG?O$EV3U2e^CP$F!R<xjt)xmZYq+Zq$Qcq$U$k<m{_ZCf$EcTbPLgDgNO5p>zJ~$AN~EmJV*}<8e>vR&EgTjsJ?XsJlSSt|b%RSpYaw?WSVcf<fyri~9!Gt70(Fy~tnwZ)y?)@q=cB)?tla?`b%cAFtN<ZVuQtnu;+Ty6N{MkHLJod=#(NWWDgppb-DfJ!s#aq+Qq5~9)(5DgPnJ#&nqu`nSa|AG3?-?nM9^WU*%}7~6LmJ`1JF|6y<c+r_`Jz32xL}7xRt(&7R@Z&at(+&1}h90N>gM?NUk^8=pZddGHH7>Eu5;%VGadz?B*JH|36$GN7<!U4dAby^KIbVO_I4I<_cW}0(iW<d~T6fDv(~*LYt&fc}OKW8-7~o9Tk@xf)VrAK{SfpalM_44^!VH*ISK7H&HdZH$D||EOv|F6u3WBJlVx;N!^qTql(^Y3v9YN)FX<eh19KTJ)toTav0IAmM2KMb0hA2XNL`0trLc*6Q2Ya6Sv%bw?<TY`zju16W}xz(#8q^BA((0L-dpwV>rsJF(8Hi6`rF}BGkCsDl5NK@V#EX2_qa|nrC=tC1q`yF!-9%UsNR|9I^JIXfLyZne(fp3w|;6PHzF0?;UK#K^$my+~12O0n1f^swBxgoSlNGPmtP%CuZR?-HOQ@&vU>lufq;kv6X~Cu2iT|=7cwqmghw?F&!X`X$G=jJyLHn8z+tK$e-5<BCV&AjLhgd3PHX_naao6d`<UL^o8!C7<M*I<PPZW{Ain4Jq^2!GPX2snw2)$0{C2<f%V`3TpkqCScjC#FzTiDP>COw=h!NR0RFgGeON9QU<Cta>&7!|ivmgo7zC<BVTjvf9m83tGp`7;<h@=B<B*Vm>Bx$NYmjTeT4}Hef>{tk@RQAWygj`#ex=hS1BD5SwE?}Ngf@m8`6GrnFx!$xFfS7(Pqufl2Wcbi4w*a4L(tP=v$NwkM0E8nMw<v02=}q4t(XCi+WF)O&bNaO+k&Z)3Io`8g|R*-4;3$hun#4=eD{z$LtEerrh$ekUdFgVH2(7_Rl049NG*uiu9yvg4%oW71W6=lZ2V=(ZX{Ng?lFE1+AkNZld5I|>9@xQeTgKc0Jf_8c_JOA1+at4NY%k)69VqC4uexXm;%jJ^$Q0kA4uuDM<AsHisxqlz!B(kUV-Jir$}$Th`-_d-;rN?J|5^rka!i!YpY?$z|mZA!SR%G>8V^tZMbAdU>7Thf?3Yk6*JJNX#nd~iuEb!y-!epzeOv;uSR+BfEFADG*PFY84e>@Tt#e-^Z3_=md+#cu)ryJA|E6}HxDf9fmm4F;q>S@8$JTvPS6~<xX%lY<lxWO7aAsl&8T@v!t{598-aiy*mv<JeRywrBO30WPHk3r6`=$hg2?y*ceIpNCNmdR9N8NREdZ$P@r2=7wKN&SXLy#rLt!LF8olByS}Vbjn<gwCb-*v(7k!fqD9Y>o`xxWd1gcOgTAN$C#|}Au|3uTMu=)!j1d0^VjV`w4vzRf8II2Y5gD$}g$-x0%0={|1>n{^nJqH%mr18^f#O7Kvpi58l7lfHSBbm7eo>vpj6aY%f)H8$P0RT}r2)E|RE8c&L9GH~V35;{Ot2_w^j9CXC>n-FD<pau55Sed6JbT@$P*~{wcmsaD%~M;8<=h2mL;J{{#r0ThCom_lo~q*xm0DfsaV&^v(KR^YB}bRhXii^Z8mn19)iRYC%+8KZrG(TFyQD~UJi$!9FbhW&2i_^CoDY*`W=MeDc17eACg*9R;eqouq8IB)>!zs_JcO;A+!QxPZI*y;?2oj>^ij^J8~6_@L-mNO`9X;YO-=kgE`v}94QH1~dkM%|R?BYKth}PWF9UuZU$!hX(OZp8ULZAe+cA-J37$$o;2BVs5@xm9d`L`ITUC|m9^fw?um#e*xlH96|Kf=>caaNP-nK$0c?M6}F{f0~mQU%uyj0M;i)$&Yk&m{8a-UiEP0A_y-nbD<S(<ipUn#V))5xlO+F}NX#OfXatj&V^`<hzIJbzz!-(!%AQ!~RGOp#tNROHq5H>2`DITlJhU5awMJ7pQv+`B#8?Ny)xg9X{cvmdT_M`>r4@{YShf-q%2ZUKVPNtLVlPCtWvb<3>o1*~?&&tMYOI8s-5(=J;-Ms8>z40yoLyA=ZnjqS~w5q{g^i12ZwermUgV%_NQZ=dWk-w-U{zep&6VoF5xq%98gfiuE}Bl?84KM2$h2I_XC2rX7;m$iyH8Q0=I=eDc<bVAIjxU9Zd>9q$tYGKPPt*0E6Fjvx1B16cbQbg1z)RNb~L?^<oLY4b61e+aS%vr@~9|vF6RAS<W9<xQ+d4ec8X@J>)ImYvQQ@gI1v+q*1w6>x-z+zH(U<lX+G;lfQue6U~9SQN{6Y>wYt$)*?O^BUi<uFhZzUADmc*{0;RB8Fk2ai2Tu+vQRSWNR_mcb^pvVlQ^lOZr54u@`r+@h<so2GJuTbc<hf2uJEuti|k%YZuf><W~C`?@DV?~FR-Ba@g*mqMVf<D%AKw&&}K8H#x2gbxd_vlxF3JmH`<CIvAgEs%@7<u;5)pM0vOXRhP570;7ZQDx$`fhqkhsWncW4u1TzW~%od@Y4b+SALm9tey$AE=pU1G#3}Q=JMO>*Sa}p@=dZ_QrbhOw#h|)r`qsTM2Y&u@}LRW3&`sjY=V1grJ^{ljO-CQm~k3TgTe<@rF2f<wxDD6xQBFpCn=+60!mA)J~W8$I_I^bpqn+y8wsPos0m;iwXJO#V{YmCwJV_}D6HVCRj3}~rCcVc#sP|!UU)$URi^E;EUx0Kr%vzJnBG#`#fW9Q6QzrBVg!@vmUUOJA9Nv=s5{}QMu0>*`8hOp?wHgGx0Qn|W&YHr<7R;HBEL`$<y+oC8&O1xbut06I;LJa>LVDc2!O-we~bV%kyO)p8esoKfKRre@kyr9H#3=#_);zE%sb13)9HDCt(5e%)0qB7*nSjN!9%$opmxg%ER>*fWX_C{*J$=X$it0!!TZHir-%n3VC)qYx830r6l!1VN?zIaSGT)}gIom$JLp=a)(68dg7;)USFHAmXK%(1-TfTVBfPHiKE{r*jRrl%R{su1@FT<80eu9^nDd~9B|Bz4B4r;ARA5_d<8<{M-Rn^aDnZpUgajd}5k!D#xar=TK}_#UE>odZD+U=LJ>^6$<!k;P)`CgN%ZydAFrC9h)@y_X1inVe&KrJmz=x3TT@4~9zPP&0KT(>f5^iPX6JP@Q<MydcyYKv*xhuYNAGty<J1s{SXd8(n`oLa;xm2(G=j(Zpm}JQkgmiFq-^aVZ93hY}B_)Vu)mH~gUhc*d^koIH!NkLjA$m`TUHRm!=G~bQ;`8iX1+lR;44k9{(7SGP!;O91O~22EH{>=xpyob#WeaJ^lkCKmo&u65@PXk`z?ROW793<cc5`1r<lN-?Ze7U$g>m|Q@3uM&*diM-V;AenUJU>~6IZtb0$kGLgm+$|ODY$_lZO-*AwRu4&cF2?(EDbaq53Wwb9H7Z2_(~%X2X8dRB<rns;gy{BpitG$N>Q4ASJ!uC1-e!<ka*=pHF*X-cqa;V^WJWgiMlq^O6vZ&nrK$wbWX~7Y>&^?(EdTchB|rCrIp2I3DumHXNec9R<g5<S||Yt(`Jg^6@0unsy`>t4hG+H9$oqXE8Bu11$~Y+6>*iCF+4o=XX?-1f?Seav7A;nQt*4^khIF6`p1e<S~3U1FM&=fu3b4F^;sbnnnRnoD3p{V`AeP9>e}9R^NtL<FDA1y1SRk^<6FShAeRNHNcQcpye<<^-?{+O~N!~StNtWUW01F7Li=;dAdBt!AE;S|0#ts_Y0ti5b(eOLHixU5GVtmcq*3MO@NEHqCSm9`R*qY@0NQHq&^8@DD?EGWH6@qbww1sgZqw*$&Cgb6~@G*GGZ4Z)Z95xi70o2xsNE%)hB+ejJS@_wt=o14_0UNT^VIO0cVSzkWL6~V<7>z3hoIQUVI`Xdya^MZOKzeREqXSCtGDgrsv+}I)&*cK$Wl9+tVC9ZN4QzDh(*;VHKB2umCEyK}3~*YbXSdszUzJy*bN_jff^G=744gvfvWr+nJu5p6vl49hmfh)vq9Lj$X0(TVk?|HX3BIa?FwsImdKLQp@eqIr!u)kOm3|wrZ1;E!r_$I59qneF%VORNJ(wq+vMYGISp9mZhw-eQo#9f8~R-EmhjHlgUNfY37p;LFFMKk!gXgjERf!*_U)ZtpJi##sd9C4RLvK37%gDeFfBRdokpiX^_W;<i@#cX2M;Tct^w;%jSPjO~bTtazCl)hoU2QSB_J0iYjBl#LxX<igyRAZfgdqHQR>GppWZv`B87F5n-_t^!svlh7ktFAwcf>gq!&Av(GM?n7dmdXF2srdiQp4k}id^<`Q&({vkMy<I=|65OAL@NiB8Q*>q_#47RDN8dN3{p;V1vjMu460SQBtSQn(ZfOK$t>5cU|yeg}<FH)t;eN!>U`la*pcR_k<h^9u$rwzjsoC1v-DiwaGeAqei2X_xc;Y3r(P81ALz+sK)SaJ}X;YHo^GosgS1Kl&gOD2Jf?#Qrv`0LcbK7HwqX7%DE1GJjZ21`$S$_>UUs0u|i^s66C4Yvb~@wxGKk*|_CiD*|DSsLNfO@vPMmFU`zDp{BLXrL2Of8$aJ{b3F>G60kF^aC7iVV9DqI=guye7fH**&rgzOSMRx*HuX_<!Cmb@XMFTi@pcJcnOu&!y2877gGaNY<JF{U#%nZIBWWC$2Jp;OohAO&KVygcgFy8SySZlIJ5tO)0hC<C^$^~E1b?ty;b2%T};O!8`ww35fqNqJ<z0tvPM>(WxxsRbeHp*P==6<ytRN*0g~mHsh4n3*o7PYQumOW)jf?Jw4*a{Y_(?Lc`txQI`(dUeq!MmMqn6`g;(L3+%qRzKadDq0<z-BFsj?4DL{1BI3=K@LcN~z1t-L=4q+lxk-ID9Y^tl-JGf^OgK$C+hWlym7Ic;RMq+8|n>UGsd@S5-Jc_*NmB`w?d$UBT_L8T<u{5jZEU#aTC^Jj*_hpx3!=!Ss1zb%bWP5(V_n({L2cs=Mq%^w76Va;q9ohil;W6K&-p@vBLFX&a(Dw{s@Ec1cl|u>-RQ{7a_hNJ84u`0Fh3A<J1UUBgB{|X?MCRI@U)$PD9QPby<YB4H`0|Gr(=Qt1*u517J_B;T<1&MK!qY7Zhnn1yy^(i?5pe<HbdkB)vW_bAYSrRIZ~|IKd{J$jV$cjL-i+e2@~QzLq7%rcV!@rNC|Q$w{)?yXGI6OG%VC9L2@NdCGDTq=y19-tceY9jiTKT&d5^&$-YiQD<jP+6sl5>h*Y8EK=vFQjJg(@)NDSSvZGxx;I5skBA7ft9i1<{W5$*Yyk{0?fpBF+4Qz0>@$jTUmz-xSec5AN67F1Ml0)`G1%{9eR%d{1GU&=Y0wL49}G?41b=F6v#dsnBQpdtNDZw;n26i`r(c$8Rr(VvZjttS!Y_YQy-T{jM80WRGnl&uXFZij_W$wFGl8hMQwA?!(`gc{7Lms2?2OIuMld9yJAzhA5AaYba<r|!}R>u6Tya#>B20sfB#o7Rj?7Cm8|fP5&8-3Dql#sc`GRTYhv5`X-nl(luK&>i%l|IZK=MeR!cY|mbO^MZW-a158n+K!w2LGxWIB+HsM2Q8m#af|X#u$YVUA}=pv`CDxHEzt8%G)rOWCbP9I9jyDLQBJyT#q4jgQ<S9UJ*8#-;K4V~!3GEs2&EBsio$ROlw#ZRAO5hNK~;&ZZUS`Pp+C&hx+5RMc5ko$1?)$VuwkMqLyx(lQ4B@c4v9YvRXC#!W07g_U^T*f5NBrv9Kx#6!4tiYpL1fpljsrtyQh8_%lW8mPX|ZDcx-kRTvlN=6ruB4Yz({pZW?X++UY(J5lxw4${Tj0TMsosg|RY+&5rt?EMxTPh%&s?HX*#TfbmkG_3{WA)cF$^1)aa>0(75b{&V%Fht|OCzImE$^<ZnmO~5wP$eX3ody64UxkUuM(Z*O|ty$BZf=)ilnbt_Ak9kMNs<|e;Xk#b3z@PTi{-f(NeQy)7D;UqAgO%P5nCDq0y)nO?!%UVp7l*QwGNik_Bjb*goC<QWSwzBF0gfa0W;%VbkoR8-8NLh_P6)&~Qb}ixyTKEXg^49;s>#6ta17xyY!s|HT&f!jp=c0~I}Q$XBC&9=SHg$J)bCoxNF3GPloAd_LN>YOO>cFG;1XCRU0toc9_QR&r4W9)wx?sB@67Igo%<_6_l`G?J?A>EcL)cpK<yuy0Y(zoxISQ&A;D5uIpIxE+$&2KdERF{DG(iwrvdEib@mP!u)wXNBF<(+^xobAoj>plAF`SKQ2;%GpmtjdTnMek7cuEt4o$V?q*GXOQw%?LgH$kpRMuo0)8+iMO%-rWhJlndOaBuPYBMLo6E&c1_{ANCiWT?$D&ugG$VYJt&&g0yKZiu+k$?b{=(Uan|I<Ex5=qiDU@lTDQ4NRm=t0g0=<_4%5dEqp^vV}~&cY6FXqgKn*6<px0hrUo$enr$ftFiDa&LDMPw+_HMlLxSYgm(*vmWG33wf{5VMwGS$j3z>U5C!!3Jp{u88X6&{vqIV+ON*zQx&U3hmyO6tdNsn={86D^%@SVk7+K9Nw$b>aqcI>D+-s4S2N%j8UngX+$ZNw69yVZpcC3g>Z7{%YZ-e+AC%VHmt@W3MwdX;j&Z&i0mbD0O1Q^_dMhOlL9G^(GeCuWA)TumD|$Kpz~PYK<eHK}YHN<Jq)?o3fcISTwp)Fy&FOEBeAf05QJ)8613ZJhMQ-6vszR3lh9(Sya;VMLMy)RRe2GjC;;ebgvvIkyU4&v&hyXA^X8uUREA{H<No;!Jb#E~37+(V23#(P$Np+j7$ID^bl58S@>Uf(Ld$<09|E($tBoGFZ6oWPn3F<m{`pP>42GNq_nY50~W=5$G#C?RUD@X`Q=0?frs!SqKNQFFnhoix2@3z^Rsn$GoP+cJa^_lurQZ18#8IDgPu2f0<h;qfaf$a=Rhv1jC7{KPiYDUR=w+!m9PXyX&KkiQoiwSIi^rT`zZ3J=@O&~fX-oU1Fbk2y))6v>UnX!1I1g`;{(!3P9#&V0Qy*l@4vF~o~@Lp`Amym+=57+Ib)N6?xIdxy;_+;7)9;PZ2i`pCW(({~TjK{$=qq67*P{SU7f-{PWehxcx{){q^S&ljxuykyFI7jNdkQzl!jB?C%!aIm4g#{Ek6{RxBd(4iXD!1wP%dKQT#6<~t`^tvr8jmG_Oe`MnGhau&DnyY!`-wLpSXyfO0<|qY^l6Y<5ZZ=xpK$kCb2{*j&^92-&6r2P5t~*Kj~<)W<Hb30B;hrgceyeP_-yiAqha+4UJ#9fKngz%$1dO-i|Gc1S^g^!bftsWBp_DGd<}0xem7{MZ=g=4Q@`T`OsMH%IOQUAbGXum4F(I&5R7kZl#T50owCsay2+I3rH7m)JE*yIyGr_fHsX_~TSh02&ll>TE2My#)B)5!RT-nW&OC&0;D2T2;V`_suzF*UpCUgBwi(7f^&p|Azp0NUKxQSxuyKrAZy?t;v~3ml-#!EY0g3oIEmYgh-SGy!wnGOtM<N%OA7Tp12yq@5W;9>(vY&WPjU%&F=R%e+1YgK8rA#KQ8#cf5xX(@x@Iu=UwuF6SWEsG_OP_TC=s-}3(ND)4gLTy@bSN-ZVC)9cY_P!Ps|+h;yBe48BV02VWxf*s1-vz}ciY^{E&<5((2eJTt?>5D7KjzPt{^DL85Dt@Whrq96Wg5R>f%6GPW%;89&|r}OT6?G;6{6%&Oe?P0Z6E3`MuV$w~&$>w_&q5BP8`tC7sS+RKEv;bAd{8=F1U?J7Ss6W6>avkW$5MVdU!Y_zu}iKp(3IDMcxH;UrmBhhgSehle!qJHNZ+v8+OW?aLX!%CuJo_|p3UTK4G_^X`-RmV+fQWqx97rGer!Nw5fh5BS6Wz98|vC#Xc$N~SLgd;aCr$3Q9%-ufe{j#=MWMrTMQGeuIsje1Ry`7$_IQtV=mkrsl8^Ppy9T271wq7-1+6@WYyI30VvMK7i*ok+IWk3~(HMRaxq_CW9kPS9m>+j}W3iu*+hPE{VSd~%>r!?PX%Isg(^z(GoJw*=O>Fq(i~o(qMxCoD|pzgpIUesa$mh^G`Akh_#8-)uBMqiK0Pgns$MVJXWcj3Q#<(V}D*lla4h128rsGZ54hO!fd2$Fq)mC`Ag9l#L<u6+dT`jg>}fpF4uL$Peo73XoNBqSy@@-0pUBTZ~jsO(7axq9M4c;%r$*l(SHd3Kj<o#rlEkgT$Hg%hEl4S}Jb^nlin1h+WjHMpR*ENYS*~Ar~kDa8B1S8W7NNr*A#seA<$k6f~a<aIkQ=3rc~+jv!_YfNPmwW=Ml5{vp<%`|a*!tP^bTQah3&@YyKM9kiqW(|@~9gbPAq)ZkbnZlIuI%fen$*=+XC<QPCOR4kS)+3=;OVkmY^oZ{<>DzYdD8G!}D*HA;u8HbPn#J)d4CMK>E0kBLI1=VOKN4L-{btyT@X`wBVjvOZnS08ok@K_c-dSmy|7c~+*%VZ<cRVasAD6?0VLd}9<SHG%#J~-Hv?5MZCCY77$p2#ifR0R(W=_<8-X-#sEvEybr{98-`jaNxAuDRB>MoU_oKiz6Xj6{D`y{4!jN-M;46GOwClC>NA1XBTgdCVR+zEah9)@{6g+aAiY0~GNnJ>utLmSQ>WC;hm)oYBV_Vmjj2D@yL);-hKcVv9(1#4Uq~Ax9H|P4wvcIw5)CpoFA2nuG!a!5Oc<VhdYYFOLtOxPBJEFnzEPSh#oLN(ft-o@)oYhfdUiv@6zm`>X`BV0`CS=ebiQeyCE$>ufGqM&AW5#;Q;#Tlt(#j#=ehb6$hi*4L^{0p9@-`mYY}7@3&28T?ZhK#dwPuWD?8t_2Aldk@3igrObkDLo#Wb{W{9*B7juMMXP^TVqhVhRRk9KI=Ufi8=Ox@`_2HWnVJ^VUpv<oh60vUWU!57*l!w{M*tXMKTm&Iw&Zrl({_0M#seJh~xS;<n+Nc`zpHm^|_y0i^GY8@&kDNfd%2swXH!bXE3<j5dL6xJ@5`mJ?;pwca|$Z;54#n1yRnu<@d}W0|L16r3znFj4pBOtSpc3y{ykSk=ULkpxXZ#_CN_{N=+xa<CG<$SYkqzX(uhHGH}{IlJd*FWF;nYeP<pdoV>@1>V*zhV85_pzc2U3#9s`xGH8@p@~M7xG9l<z$!7HghWnfUCne(xL2#aIQQ{%HuSb|ev88h03!4y*p%S^K_AA)xD9k2|I|!Z*gNz_zRi*_5sJ>nX<@$TDL9G@Wj^E7v2Fw24A`*noTzSiCWL;OFU~hVi7?f+hFB&M7bCm!t@w?Bbj6zZ`hzV;}VFqAE%+`K&sBD=id^r-YwbSycdsDLy((c@_n7IW|$)qIPXR{3p^dKtEI)WX5%&NxX6gD{R1N*_U?gQ`1W`))m2i4ce!Ea0kxGU~PHL2!$c2vNXm{xKfukIRwH26CVKj$YEJ2@!Qqdpm9O<k{Edk&PwGHqim)xluMRiHGoVDi>e1nY<u=gTq+(k|?xA}O#0in)7jrYeu*UsyAn+5;hdPB*zNH%J|&><hH<YusRby7Hd|aW*$lg49N(z<OP4yA>N5@T)+mh$!EJV5AdMc(hhV*wmJ010RZAR7PFXG3+)#=1L)mz}TMo$pfD?V9N6QKba4a69`@;ee0LV38~Of<kq{Pt_PHeoRNW>;-&ofuiI&&k1|e)l#M57$n*<a_00kk>TFg|JoiU*I0v_i(?#YHmF>YhcrE7S?kOCwk;G$t2R#9Qc2wL}a>ZEhgK&lQ5QHd?9=@VXhQ9sLwWl}ghF3@S1o2~pqLY$caK4Q~A@;P5>w<sM3`NX$kq)hSK<iGukqROZCY>PX`D?cOMhc}ca?Z&iO2k1z-Lhrul{;UN?4U>^<3#aDtH}E!IMI+eW&j36{MC8~BI3dk0P=*1txa!Z8c7mHe-yFw`hD1-#&_Sg$Q-`pjbBer)pYSGUi}8GtJW0fz;nGyAaN0RVGK{C&QW>c9$a+?axsA!x*1XCbI!Z`4M??20-y(2_7i}0s8<%82G+vI?n>=|tR}8p{`+&wj$aiV9`0twZ5k?_$RBl`1P;b%_~4l-^O(kX`OZ6E83m-4li24z1ugfx!l<h09lC>h_f-(hc`>cGEG-AZQkk8yojJ?Q4a@Z4Xe^6|A2z1PD7nco21_G%ld!9?Cp^av{6mRf+<F<`Yvc#SiK|1>mR&ScKdQ;GqyS;TLZ%PY>nL-W8(o2}I*e`t>Koy~JnqyV@jGr*t~tKhp<USIS{=3y@rXaoMrkAEMyh0yfrPa=1Qi&ZnE;d_J**(^q3v$KLbGEIh42TX2@!w1=K|k%I-_c6!i4!frv@KVkV+0{M*RCJGDL}|==yZ*7>*luZUceG*t$DVg$)?(qsW3}Ane*$aRuhfK+F#`lI0Ia_2->iG!n<42kt}qe8kY_c}ZdH<}_icV4*dC*~&mh16)gT@n6<f$b}ixWmL>y!(AIZ^NP(78Y2LSbij3iY)ZtuE(<Fmf;o(r{n@wM@ig!jR+_@%Ts!}LcBU<_W!_7u3y%?SN66|)q?@c{U~IzNlByS&bTmsBno8NfSBz@x=`fuH!$GKS?6~ka02g5mb_0^6$)2?djuPJx)yucJl33DTNKWDyieJO7FbGRM;Ipt%Lm53lYwKrbxnNjT;&kOv8Q5fnmZ<o2CZbQSMT5Ae5*?Z`c>;=wU24!W4iG6T$u-<U0cfSZgAI2~oV#X%t+Vvh1JGIH_6LF&{5P3hp81cj55!WjS{V?Qv@tOKBp!%~hZjPrsY0&xQU)2euJ=4eOzZ?u<rH8^Z(tOq>9TV4k{|ykm3p^fp#+G2OYWt{`F=Jv{Ues(^Z%@I7fMW;c+3UWZ9{5*ZXWBQrrR))#S%j#SSKGd*KU8c@blNzUyjrhth0F2(oAa=-Lz(+C1wTK%Cb$!d^TKrk}PWza!2C`iFCAZEHq<8*+|Nz6gaA!W9KJ6P3VqP1Opy4xwrpz5A3!<3eNIqF&V4EX=OFd{?!$9=U8Di%5x1O=TLZ@n~FH_U4bKx#J6K?8jWXP)F-;$HKtf&s=nFAGY$3KvyoVnXz;iK;U>&O;eG)HIi{Qt@v}xG>ZaF+TL0h2aL*l695w|Zi;n-_uIjy(2`05d$Qb}Q0i}lzA&oiEM{!*>&b-c7enk7j8mS;xfMdKI_t->DlPtx71Gr5^8-nUs%ggNko?_Ij`#TD_;M5Zjev3-aX&6J<km(+z)#yy)MLH3nPAQ(Pwb{m6A57x(@{lZ6A?+YM-FA^f#)p^1-s0RM3Bve1_QyLAco^fW#d})q>ggnlb@E;=pAD)DbnBM2xRr`dFAo=o2N$bU2JWILWxE1uwai&OU(l78b6*PD^aGo~sfPv5%#m`Dy@SgvKlC*A`h?4{;KM4)&)nS7h^8XdaHH`T<3N4_T5Du9OF*QjIr-g36QSR38*i^xSNd&t&8)plXcD$IHgQJ>WP0XGV63er<sUz0+kOpL&O)ypl-Ev%2B2*G4(GSsjBi%1o6Yp&BtYN3A#aPad(OuubZ_A*cnSb}R9Rt!xmbgYFk2FAboAH7+-SQ9IdfmVq+w+)u1zh|!qPRBx#A}nXOlusKC4Qb04tj$V{3eq1i|}bd4h9y-#`<aLu=MTYc_y{yJlo-VRezKF@Gd3nY@I^28@Z_NxJs`H&Wlc8w)1*1>l^<sgoBp8Fg|HKco4Vfb9!vG&wa%GqiNw-esQQS5!BNM65U@UXVvMAl7$1+%XBylS?C=fGs(?=@^}6Pk0{>o)(#7=7}$m#Dz3QX2CSAvMps=DTffiJx-6j!3U5BUNxDjW|jY#ieS(+M?2Xxkp?#+YGi=@N>`~RH)2N(o{pXBcUb|Y98Fx6ZY<gH*BO&@KyLIy%|VcS(ai+p(+#rNQG|7WSaUdXbw4B{?tCx^QPM9`rc6!-V#*ka*{?@-Grf0V6DFjxwM-WQ)cTN2KrD*n=aMD}w-RZ{MD#ve*p_f<AwEl#XgxM%x4UH`xJE-eNHc*~{scfb2@sq9gk8GM05t(ov)U)e`dKaMd&ZCTo5F~B`D4D`EnU+df7zHc%NUhf&$6LePGI)U-ffp3E{*ptb~OoB^x4W*?u=rroEl<IO|-x85Gqs-pG2h{z7IP}sKnm_IKKY)ZocgLN><<QPivOI!qv}y(zo2CW4h#2?AAP<2+dQ--dWJAS?B3TH4~*HL;&Lk!3HTgUU;&_>|lF2x5%Q68dCV@Lq!5J7j`Fw!+dK3u~k5f9tD$L7>%U*!3_uiQfbD)Msi#pYO1{{e=$%|!Ub0YK}I~t87rHXg<-$S_bN$|X+s7gz==mh(fx*{M?(%KJPwI^HmC)!KNO9U!G+2eXpuy!Za1ot&7w+4B0}zu$oUuuPUnLnxz#2DS?lJ07eGyh^eI@brk4nhd`lyEgef#`9$7HuZ;G^^`l5wucH#~2_xqoY25;)npbm<XJj`fTTv<vM-pY&8ptkitO>Yh}uU{H%;OL^{vuYBEQx2f89(&!GUQfg`HCDC$Gyzp<rHW(gP1gQ0B9L?wgL{VMLcjZm*nl&cM_?dE;CE2VUvO*T%RYN##B^=F-DZ}G3qQd>L>e^v%pfTh)RpKZr+evaY{tYlfGE}<*Fo*Rc4t{ZWkK%+M0^e+Nvg6{&245jLx%n&JEQ7i*NiT~>{PoW<~*iBteiAIw%;XN?LUvxK)a5*^NX_PiB4dTf{Ky7nSMdkdQjs;3$qB*mCG}VZU!@XmGl9^9Gf$3C4Xl?-g_mfYmQ7PVD-$aA4ZPm>HsZ$5+w}sWr@xbrp+%l1_A&jA*R{P>D{wFEC+%Cb(7mHXWaNrvAKmW+$&L;JDSrN`mOL%rX)x&;*bVg^|g<<OV0t(nC4vp{g`&@9)EX^uz(u_jX~1{C8vU1>6m7ppzF*{3sLFGnq$DUEB7|*c#3f*a#9qRk(*gG?8^blu*4rMzzR(pz~RqR_q%KVG{PYB+ILNQX`dkBw-GHZNlIjk)KNo&Cf8LIFcbwK`vKAc`~f6JkzAQ5urn1iGfn_F6UFEOE_IApnZqW<%2*`;G(ij50;(uXwvhEM>C735-K=R*?Z7bY$O!^~Lp6-stZtT#C6p1>0bntQ@th6@V9%Bjb2XVdOq~mmmfXmJQ3!&h<K917!^g+$H0Po&1qV-SLZQ>hG$|M`3lFD`FY;@+ET4Rl*X_dhe(*sT`?=iTUD(a=--E9ow)MFCZsg?NH{5oIyRoHQmJ<4NPs+&9(yjca(a8ug&*0*(f<NphqhrVWpp^gdvHSR3%ZD*0c)v_TC*gyi;9PX~Qo1iV_prSJj8D2d>G553P`-Z{9+&51Vsv<N*an6wMbfCQ>cTCZQrQ9#5D|(H1?e<f6GXcbG5}g&o=$5L6OLrVLPSw9wvtW@035fi!8(2*2Fet&5P3jXrE)c6$`s^+gPBqkb#2*;X-vMRh6e<XUXxwy<N46frPrrJFV-awo}S8Qq$O&CV3jGij9Ho)tP)X_imC~KGv`Le^zFhHw@I=0JwrqvR0PT`N>P*2oEj1ws+OtJph0P3%+CB!oezKyi6e1fJ-JW0m=cTQft1e{3k9?^uv!D<;KN?6YDS2!L3!J>T-b8Ew50+G5HQtLS`XncL8e%IUO<w{G-m_{sXmBEK=PPOC2!QI!Wfwi3d$?O0=?2jCtW_@1OyKWZo(n50ba)}$Ak?7gQGO-{0nhGGZdg=W7r!gl23F_CN#87ASO-0RKYv~RC;124$5h>d0^Nu%#3Oyh>jRYfU2T8$>^}(y_NkgI{EBgd=T>E=jX3sj50#$ZlB*B?1%FGN_Gk3KU{uM@<aLDz2@HU6nZzuywA=4@1y_Y$Gc&{9-H&~ySV?JpFhd`cwawug%LV*625o%-In{EgDuMDe@-%t@U`d-x^oe-$Nshsr8eB}-nj0&93wx^h};b-Z)CX2?rke7;m76Y?X?F*^wjU$42kPZ4x0uC%>~J#Sl+zMi$}8CR(08k-LRSu7{yGtOUjmVE;>3w9{@NO*{t6-`<W6coSzrBqiFeP3-geO2Sb9gP)moymPUX{vFECBsVW*9JKK7cN=hB*cDeoip!??@nGHl#96+#eprN8)jL*;Gd;gZO`#F^A{ajqx57ouj((!u{Mg|M=!1(y6gH0V+T`^Tp0D}RTqdY04cSWNurn?M8vb-^DOxZUxX<xs<L0=y5gQwokRhVBC->DIOG++NO{YV*6xT!LI?>VLn?t65{>~KaDi&5vjAH4bOB;9-O{6YWs(ZLt4Q7~j0iPA_W6U6BuRPjA1Y!dXOkx(EoG8qyiL{&GAfPi|CXl!IMC{M(N#(^=N>{9QtS$KFjI$HDw4hfCKW?XCxIOiB;u8Z~MV_8_P)ncN}izO7R43rRr;wx~E;fV>jp>@pv;2sFHFXTeb{ds?k&Fc`do82#j->ms}|C(WQ2EykbkVmrPP;~3@-Cgo}?!BQeWW1UAUAxT0#QTTU@WytB!GNwyUi>1y_`{%m`_ZxcWquj&?YJ5uvg=pyBuh~AjW7QJzRWy4WGH%`$@IhLn)xk!+&RN$pTJDsibO44uX|^W`@jA<b{XlM$++H*ijE=4o`#}-ZzumV??bNT!+(JN7BF!$8IZfYnWJy?iHV7YiG|&6e~6Gc_m7_Sgyh@T3lSYQ219K&8_h<-!}|{uMbKen$B!X1gM52=D-38J7#K*NPee%A6}U}9uv|@q<gG)5<lVw%A~YHa1p*rghzCsuLgSFxD1gvp9uP>@L1ICHh7kzgh@f$J+aHe+<hdV@jfA?zE)5<HQ3f*AWHPtgl!QVY&`t&V(?NGiOsGcRz|1Tx5QvyqV9Xp8DjpgZys2PPC6H-q2?0e2hKOfgKqz#IcrZkl1V@gr-#?Vj31lQ9_Pu53_N|N!C*13{|2YTYM@+>gGhrFdn`@O7X>8riDc`{9Q*U}*7VD+pQkR_=9Zqa~UDx%R{^ekG>2SQS$}g3xH4^DP+ZgCWX%Gd+4mjYz%1k1$!cHdDO$$*%5Er9QX?i9EOdjqK+69|nct}jAjL=9%NWo;_##8k(M?PE;2>}811}GpRq9P$78UoTlK9dNN`@OKfP09BDHjDlKdfdiV9T{ugsJim;gNjmVZx<1(6oOWg_eP!Eq9zMeh$mrQyK_}F#7YqfppA}<iL$n;f5+RX8ZhFt%mZ3FDXg^oiY*iEMyaq@&C+PPZXDJft9fy<%}YhiHchd0V;QP&$iCw;nO;mCcz$5svxCi^m+g-w<ZgfIQF7#993BZ8szIr6TS(L5a5k-ymXvXW9aW=7n)8Fy;fN6QhkB8hYCS2B=(RC7HYAZn%aJh#A?lrH9*|1BsL$Ql`J1xt$WwR9MX0;fq{E*w7MUw-SxleR;px_~nK^A<ZWoieb*WHTJg<CFbxpCp3SsW!bzQ41pwg^?yeJ7}tLwTXjJYaft}BWF{WgKPyyJ6EBTOf3BH=O0FcWoBrdq(1Osb>JPTB$}ZKg2&uqK3&xv}!sb%`cALTNZquJJ5U7)2tjl4eC6S1Kmcgm3|JJ3BxTQ&psaqS8o8Nt#KSnj%<(l(MLF7CTBJ0s;jj^I;ey9ubH{B7rc>qAX4Q^x}#UNRWf104WxdB1(v3G{X!61PBIT1cN~W0#V56pNX%^EZW5I1PllR21-skxJ<5<U1pZp5Q}=7W=nv7wnGVjD^H#ZR2XfUJI=Gla{GN|U*RLd<xP3sVFybJ!xoMZ37tNM^<vdy2s_z*h=;N~!6VIDc)@b>h08_D?CdO;`9}dgug8JNG8u}V6K1sSX&j;5PJAIPo7~BRW5Pn~B9Y=mA_hpQxTst5AYW>IKs`rLW96^GRKX?3go-n{Wd2d4Y2e6pnD=#sj*Z@H-<`0@qYl4=*a|QoEI=SAK{}QLNn4owMD1@{=YQtB45nxtgz-oULU-L)u`3Kw_hhSGl~Wj|w1z$z0^pJ|Ewyfyu;!7c2__Mh^4qzQzN&W{aPk3UsU)>TpczNmD>S~@lA5pa=tVFk=g?6VzP*PG(P-IVU&trjuIB#}y%0%ETYk#Bcl{;Gc?saCIXib*m$M}1m4Sfo=frZW^IjAv^HViGt#WWS(52@>Jks)8*%j9F1E^vEOs%$BnZ}^sP}$^cFFk^Bj)bUHSs4ya*k>g3HqxYI?sW%*n#PDhLM+wnv<U42MJ%$M^1->o6gp)~bsm;0FB7l5m{IiME7U0p#=mPm4tY&OTCbt5dCZNO_x23R+{e%|JfbMZCCZ^CKl8~87pzN7KQFj4W#}*-WuqVKUP4>^kP^S57;#B7h15a3A^$s(M%0MJ2SA|3M}ftA%9*|-?L<yRz&7ZcWqoMAEYXR=7`z{DX!+Hi;YD3{+ST8E!IP(=+(0T(?iDvBX}y{FEui4yWKM9<A)G1sgA`~{B0*u@B~-`HS`@&bsLv82(24Xj#q6`3cO+ybo2%Se<<9TeS&X__g#h)2W|AbNN(Tq($>lC~1CnsnMj9R-8yQ%X5w*gdP%<^(N-hM$BM`QNb_cFe6Bb7ZVg3)UTf;n0X4-syT;oo<a!2J87J;=Bib@zNG~!c6#Fm?dm1AZGQ1<KqCF?&2C~r1F0{u4&Kuw~G*yWZV!>PmN2PU{B%!e9*1}8=SU$HZ_m{EpQBE|oYbTxWlQg5Ci*>;b;X$wF)JVEt-KG1>WujgHqd5>~&L7Xj}|1!*;%dEVd#TF$7-Js#~W&mffUWp-cP&7$%rK{pK_c-K@l%nVtb_HR(8)?NdiK*qC5*_@{HeN7+=Xt;c%l0T|zr@n2<{zx#9hMRvzV9f~2Z_1ABfEHODJlT>-xfRJawE&g<p6+dtic4;+2N9Ig^=P)y0a6t2_gEwg2Qs4Y>cg9$Whn{c}N*TKBgj|8tFa_Lh|7^;OlZ`+qkmURqN=o<$4KErG35%FR|#ivLm5&(wOy=E&=<87~Hd*{<*|=ibjWY9~<Fuv|$8Rszk3Gv)k%k>=)b>NQp9H#~GjxTa)_I!COBb(jidM3^fSB+R73|llb}b^asJ`EVn1)i0hbdP3#rWUjPyMQJU^E$P!~4vOb+>2M#h_VrBAd51cXIa<L$;DP2@Q0-|6he|!Y_a8f-N9z<*t*+Dvi;lL~53F9R12ENZpx}ZV>Nr=A3_}kQnJb^u$cU~2CpToqY?LJLc-*>L_)fYs;WGf*zepM$B$coMFNFGS)ei9~(C2JFrX+}EdZ{-XE2I%7(vEsK%OtPK;)Pi_q(He7fJ50333^Z_dSzR!CX}#}r2_C%$T_v|yRpC_U&7sLAkEKA`jcb6@VvVbVE}N6%pk;uk;k9J_W01Yt<9Q^)^C~|&p9)<b%%d;CD}1^Jp2PIg(n1%#F3pAP7m*RTWhNQWmhKSdVp2tw6qywk6YWVxEl9_!Xz+6>xEtF^h=^U-I*EO+XTG7Y0Y{i+yqcE6a25i-y#^kI1*tz!3WlvFDRj)5>}w8siuwo&%2)DTn^`5}sO_aW3{J#KsQ$#_zRSmYre-su44tH5Tm|IK$PoF1^2SrnD&@DeWPRIQ66*ZA>E<|+jN%vyt=n!h2gTYn$rF4HHXG~#4fGVt(fe*+u|o*dq;uKVZaM4r)Ku=_cu>EKjgnwB$grBDBM9}%GMMXM6+|;8`-=tK)m-30K>@)at6-P9gm1d25M~k5i(ZQ2d#*Zl))=g!Rozo%<y&`>;wyS33A@=H&-RH4N+g=vf|WBN6Ag0QbX062<#ZFuaD6H~PMC(Ni15Yc?Tq=xr%|GUvSeQ~q=w4zPk=IEidle$T7KLV@Jj?mj8*GZ4ILB8@svGt@qU8yJkf&-<Hxt|OttW{6RjGG`Dh3_z_95B>+*?y54AqpwPe1WnWb!^qw$L&V^`rVv6YrJ1S}2y0`}&BbBVVe@THG_%Zr*Be?QE3pQYdbOVDZjJ;a%3&soB;LT=FWjSo!<k8Pc57J=V8{|Vx$b=fR=PQe_sY{;0(b&j*J-(CGv4czX>(NN-62S8A52t4o-=e=D?!Aus)=QR(?)eQ)MD!u#)gnb_hq??fC_+UV&4-MsffQ%c!SB3D=vf`seCkR~2>;%9;@<Dyr5(02fY(wN<qK6VK#T1G>h8oHLP^nm#)Ki?$GK?q#NR`MZ(6}uGh7Z^Nj2y6bFVb3C)+4H1YF)%O<5|dR3wo@Z2HWJvLC(yCuGOxEET}Ml;q0k=wkdYy$!HF^xyW7Djj`YgjjfGUF(T>yA=kVI3Hgr-)IWu65z<8o7rUT~NEtTZ_-Bx`@&JkZv!&tT5y0b<ATCu^aj&fP#8SbDv>6?8=-wFI?W&m6u1p3BqT=>efx<Vg@kXxRM6X#Z$1e?l`C-FN$Wqjg(s}tIlkgi;m9fe}A?;+FAEke$^VGIbnS61>>|kE!HAYjMwI!UnYVeEaQ!4ba_wS~$NofpcV{7S~kEcOLxFjsiOX(6lxo3P3_u|0i23U{hy8=2>$#D42A|gSj0sag&@~$g$&j>II5-$zn+xFgI-+~34;L3FgI49=x<SUp_A%t@j(HR`mfjsLFKxqhKDgl$Qvc^%WlnyDt7<M~~*pHAGuYTxGFtAPwkhJ>Sd|7%ay<hb<Dc`&sN;(K?nBr<h9l3zJQq`YG<;vJXT-_*)hj{&oi2h*196&WUW_vOM3n1s|MNdi9AMDo34wxi|==I;WY4t8a?1*6#B-Vw4;<iOJ2Z-0c|LOf={GHp!l(oQIk$iIVPV$VFxg_A7z=ewOAH~#zZXY5G7$27>TYb?2dmD|Te1%tF-&RLSjvGCf;EacO_EI&Uj~L`e4|I5tDDTg!RR+6s$-x3Q)92Rv>4ZtZW8xj=%q~5$IcX<@0?v@C?47?Y+4YQGm*86(<~GYPVX5*{we+jG{U%xcV^;5{gk@@n{%uy8>#fWraL79fom8uq2uNP6;;j&3VD%Zc@mykVfW-XPtzLWFRkxo+{c5-3D{+xQT^<I=K^D>mWe>vgHX_plv!yfb(QEw0dIp`k1W$0FKBkm|iDp!?%>rWaEgm+O!9uaWsZ`}f?gC7X<{Fy5&9{dMZ!402LhCt-177y5b(44y7A=uw!6J;MvPg(etjJ{bn#MLwCzLTat2KXR%A7xzY*&8_7gVC#B5c{&L(nEV3MkD?lHrgA`Zx>uC<uX$*f%7L5s0D+_BZhE7%ZC5@JksX82kV@Aed8<#X~nJlB-pA$&BHY0j43xJq3Vr2>cWF^nN!1i>h*PKVf(ESeOsHjcm}H7Yhc_cUy*V$Mff4fGz+(9W&>Z;F=b2;v=ldL1ZKc^V<~5k5wvxRujiE#+@8svEI~SaX;&&YQm9rX*K?R>eq<_Hw{l!;`bFXA|U6O=>#Zq)Ip^HU{W-#nX~=e$?>$U=iY(F7;}UVLQh^ZAsA0H>#torg{&Vvp{1X_w@wb9Ep148QANoA(s=M7byP#~;5LAS<$GEbA5`?)X*`(m@s;saldBLie%}@p%pn$2mhdbW_m;I|v-gH5Pb(cUf;pwb!aY=PufeB;$HHBLRRn#C*5Y1WHO*B>j8cDYfIKyAZ_v%qD;h3*_qM8H@5UGd#LIx5@be{o`M};i`AP~1qS9fjc4EuhG#q$p^*LiOtv@s+_~m%w)qNLaU4N`YX2321U9U-?xR(Ls`kwS3(E&@<qw14b+AfmpOBc{LTj?rLt}hek`^dBl=n6aP{c|e>n7ei=utC5`xv9$6758B!jfJ13t?)}~LZW8=z`LpX(7bZQO7dPP)?_6~DnrLyEFTz-Q;E~4ypblEL6yr12bui9@B)l0G^nl$GQMTDi(%ju$+lOLM>ByXF}n4{=nw?qtXijQQDXoATxin-SOE`cb0jjCC&w3dX~-HfVXGtoM}*T;mwermy8onMyUi2xp8wz@sHq2$N$`3Zj}NQ<k(~Z^hVt<r24&@E&&J)<nWmG$`*eR^>$_0@8VQZgNgnNJCyNqs#~QI!3{niQIHpfi`nVm!;5azEl~ky1zRu8>Tnj?YJBczUt~RDhlY?eGX-Z+yv=qKZ7%2w{P|TKCgPZ?Y3VnXtYi>;U73s0Xyo~W~er18tU-qdlbK3}(ZhGxN|3qvIy^*C(^&czYsj@1RM;1>4=$#!0@G7s<3@A|K?%FjiR(S*9t9RWjH#rDQf+DH{e4@_M6S|hxVtiO^x$rKATzxCb=ALSaP4plJgs_35Wv6f}Tp8dk)rU!t^&r>-g)#zpZWOBEMF;P!CmM6o<x)H8B!>DjyMg`Gr;CzXn!{}4&GO_O+_qjba_230r`0z=<QTMOb?%~WdahptiJKR^p#97H<qPg|6;bd|T2gM5pg_cT1$k#Os?Mm1>C9gf*$i06=7<gTOCmgPOX{PG69myb>-Xdcb0xFKgnRDz=ENN3(AqVy4vfVkCyu_VYW8OI>kD69X^>uYCXBr*PfkYzs!)*)Q5whab|N$)bO;rc(oER7bx|dgH1GZAW!$kaBhFRop{?{_G<T`*O0#j+pkX30J9t-;7f6Gt!&d4bCWmG;EOh}ZM6@R?jD3E1-cEC==6A(=s!DICG90*m*-{RtBIhuYGG}~RC)NPqCB$rH`@=Muzn#IX+3T|!<>t{GS-@hdIvLPaxr!OxJB8>!a$(D!UnT$_A#lPuokDfnN$7?u#|hSbD=2qnu*?+tpMpu6S%4;SOs$@0_06!NU*ISMFJO+iHV4IeaOWGkEfR5mM^8F3_){AwU=#z)_~b=;6Dm^~7ZSF1B~p=vmp01^lV3o2eNCaezDAEr6>lz%P9*GkFwQl_sub(ZoYbK&=9M{vn+l5Zu0c_QY41-?V1b!Om_2*AJtZI62vf)EO2+Ir*4S1an#WrG)zmKSr9K?Jk?xp@luYl%eelvm|D2Lb!?dAe?UI!&E!uXg)JwL|i=5J9)^p`sg!{mBNNuBFCl4kUA>_$t!^!A+XF|VHBjNdYKfNQL>f`yL3JXqW_j`1sO0|HkV3^1FyfkZ{HkS-@xXw2$4KLVHJ)r0eg$$~3Q^0NSflue1^U~Kc^M~Ifd)P>US7U^F!}G<1+*>$?88hKZ$XMu%y`T~`Ra`4%_9Zzp4KZEKMNQ>OJOY9SeVYQfmd;lp0A?j|R$B#ruWo%I8~QAl8bSVCmNU|Q4(f*r3=#3V@HDBt=H2=EAp?FgMKM}tc5$kgmbE051CuVsQLb9MDyrD{a(wEdclLxmLdkNU@<sG2)8lo&$H;53?<8`oo#Vq9Eac-8-yxR>Ergns$!`^#A7)}^DW)e*i$5Ild1T?gK$}XS4rN&ycF77^+X)?INg`$_6vTfQDJY`^sSa2~-dcb<<!D@s_r&!WI#tH<Ax0;}?PKOZWZE$Tefi_;2^hetnjrxGvV4c`Ak^>E4Tx;A80SP0Ime{;#0fb(XCcp!#R7%@oPHLJJ>|$U+R=^oCHcTB<xf@{iNzvKhVK$rimaB6j2d}K=rqW@doOzZ=i3K(`941TwZ*1G=_b_DipRky3OA0~b9#ZQW^Hm-#kivm6&0h+HGlbpUAGA84VU@;;(SA%kaU(}6l=-))Qx<Q;VCjg2}D<N&`}{5ot9-IyS0Bq3l7;0m!qWoA1nUvPYwui3JjY?I;Xp9k9t#?y`k@iDo=(!N|7Vgi*%D;GT>C4Jkbd}F~Y-bVn+BX6I^tf+$`alNjWNcCC)EjuJP{1bBz7~eNxru3{l1KCd2YV)(Uk*eOQ06>*+8M1lr*Yb=s+X%b7v%t}qQk_pO!2+OH-;Hj(x{jAnf!y1uu<d^{o=E&rf#qQ9fC;c~(MqLgonrKv<W?nSotIubicnjnse;9<w5=8>m~jw76(dhn$YMzn${?f;pnHvCOnl8<({QPTEdYwhc{kjzA*aU?SkvN~HDsStx&_!TruJtC-DMbQQGsmEJQ>4cy=;Yo^oQG_~=lNIBo)P<pvv>>H~WYCz%c}%7t?5K4DYSMR-+SS()H5fRfi5cbVH^C0~LyQ+V1m!Btm^PrF7GEVf=x1EpBc<H8;@*M;Sv7X%TRqNh5`jWsf(!%Pop~3Qv;7l{ZKeE#tF|*cpu+*w6`uk9z1gxY2J9pHn<Tqw=y{|x+Yc5o5PaXUUn<xPc<E;6hg6T*6J=VS1;@U^5NlsK!qksMadziyTBb${adj(?0%A)GKJA{N;xgZy;|ac(=P{7{)Sal=`pXFZylFG#28Ouw0Rr40(AK~iR`jsUKu5-WOGX3S>GH}5v=amh4SP+jl<sM|Af9PO$**{DNR9+FfZ*VFM=&8W#j=JKsLM!v=DC1M`HzA}pmh;9luRiId!5fYl0^WTM_2uqSR6!hO6Yc~_3+DLRHptIX;c}S!vA)Lf81w-D<V|>W8M!Fkl_zE@hd>+h(5PHU+-TcG|+3V6FYO+HmM+>y}NNr-7FuVHcpwvTQUSnf{BGU1|Q$k#>l9=202QPdoMwL|LNnM21{5g9-xz;F<iq5o7|g>4X30T?dUKirK3To`jrTPk{GQb7=$LVlk<ofPpnT_p*rIm<#SUAc83s8!`lZUc?(3m-;WL9`2GDAVvKPq`ejtGOVEsI{uJFPVQ(uRK)$Fv0$CmJCqGh-YgwLY65>QzF7^xB4YSga<auAW=|*95*P2yc2@Nyxu20IiPAM{#CFJv6cBZl34b~F?28z;8OU=7k1)wE|sLg^>(o0@6K|(MEbH2T&uqSrOmmOsIjtU#G%AZ*cG1VGq2>R-vQxq%$NSqjZIt<6e)T|aa^ZEI&hv!3t9+!g0$g)D|etsbi8z^kxgR6UiA|$*&mCCkg3>Zn8J$Zxc64(&{-lbwJ`qGzLncw?0jskt!2`kN;0g-Md!4f-K_R!n{QT=^DisWqyW4_1a(E3Q3eHKdYg{>^%LDIIoMseAqbce;%00A~*)bd1bE6F1EZkoe&pJ(G8;zvl4O90;Zz?%3VKZpUJ1i*-<SOB8U%B5TxfVHBepEHo_MnT?ZAD&+xNFRS<le}PF;)qG4Ej``HLZVyw16c`2Vj@1UOMP_>VALimCav5vf0?Q`#eNE8f9W7xNB4WW!57O|iIVDsLKbLBshrRW3t;n1rC9dMIIhzK=9Q^2{#Y!CcL)T4w%H)}4Rk~{C1L&{ld8oN4_tA8Ig7BIaZWA}_tNbf=g*eq5zsqW^rfLHP?Ox!h=>DGfM>;rsu@%}w%uh3hO^z#<2aYLhw0gd>e+_8vy>*Ekj@8^7n!P6hcPj2^!e8yg6ta*?v^KCnidr+Xpm+);>)p~zwYJ7Yw%u9g__UMn!%Z4lDi#^;MR%ut2qz4kGCCm#BHq51-fN^U*PmQby|T$`51nj0eG&H*nW7!{;Z<>AmkmAmK9dDx5jD&229YM1&MxoiHRb7b?3$<WFveB@T2i=OSo{KX~JVgK(tr94W)x&q6Uj~jdn&$zq==nap_>FY-+@_=z~Noc=dsmO-i!%Aw*o8<Q=VV>5fwP;=|P4mqMaEsR1dJ#ltRAWmgWp9Sd}mlR?J!`!a3YkK&u+RS2&bB~2{Q_<EN*ZsKtjWEjC6NL)mnsdWUa4@_DAIS+2$<~ya;RCuWahf21?euQecn7&mR=Fs+&w>d(>?zzX*e9-|qPOd}$7`K@WG+rn_f}dL=QP#5jgWs2`8ka9Xy%8?px^YWx21TG-6Br*a_NLSsu|TzG)ut)qe(0%01>krbFu1k^sGwCDAqmj;Pw<?_qcDI*v-Dvhfodgm&J;kU%Sa7uF8GgoJ`jwaw2|p4+Ah6H0;^1cRJUFalKdRCaSf5jSb_{ye@BWJ%Z?Ms{ene=z{LxN<)#FaJd>d?v%l7Z;!ZHx!)bAbp}EX-qka4pjk>E|dfowBw*^AKq%Ps1f5g{GVd&glGFW`N`-cC-jf1=0CK(po(kLt?@7YLZi?9z^N;3sN{t<YLv&yCl9kQmw`F^M9oT%1-wZ6Qx-Y+V;X<qnQtu+?_51bH3yO+U+!}zAhiuJ_v;Vqk(pH8ezz^P3v7o!8XFyQk5dp!a$l9iYhgdPNqfJuh`hQkqiK%!A&3CRkfEEu>fTH)?xoUk*M87n5QB2W8uf6CtJ+)8#7Kr&1_lUDJ(8n3IC^^k-bJpsKW<tyIqGZ@i3X6hdXm}ovD7!$qY;KmE(ao}>HPX?fL4$ti(?%~KJiL_8Aw-xUHmD!MqLWuoSR$`}bXAYO7znKsIuFa+iD~4E-XVS(RWnx?^56WEuR7ip<g3qNNEqmN*07WJWXPacDI?%v~CEnJ(-PnKbzYdr5a@+=!35V?8K+b;h%FFW<Qzs?|Ev{?Ri}xe-5?*rdXAq>WhRsw$ik)OOQZlRaKgrRufXCbz|4Fzrs<>0>C*B_J%@iqPfHd?hn3;r#OV5a4(~m!ooP8^m`a;YlOt<Pp7j{SND|9YK?8x~QsVAa(c+blCX7Gz?589j%8J5K$LCW!$aS8p8eUp5R$BEEeQ1<lx4E9_c?Y#oDFeIa8+f^a<7d@J6jrd?lwPO5{0GSHIBk$7K$$&ic1>7YI9Ht6Y-vCs4S6uxGR6GH|#W*o?nS~>LINV5eY`8|1@U>hySQ2?Yk`~A>D2=!N0N|kM7j&v#yB*ReFa#m}Qy+AbI1JGOs9#WL{<I?2={0`NpzJsrY!wbZ28DR(3UhwCJFSHTuaYj$RlXJB)Mn2acJ}OB6~?FPs{EJstYAAqF-BQ7xBwOr4Z8v)w~Vo&r>ss#HN$QYK(bUH9JZp`TeK`HQ5k3>rC<5W0EF=9J9$Up(o*M1W;Wm?Ez;JI2<aoP!AF&izYQP^(o6%!{P*#!52&Q#Y0sd5zJXQk*f^rwTsx(pGrgtMt_GAwys5xEbg<?vq_L)@sZx+@J;tdS|D$>3sA#oA0%;d1b8T(cCr&J;JjdHPVHsP+&dC%@C=AE|R`ro6GaZx=N;38Ya2R3ulJZ(Nfk@(9a-f<e0For9>on1?lY@!(XtI4XUuPB)U7i>I{0y>z3oGZPEq5U4>q+MzT{4kf79GU?1a6z@V4eFU188Fa+9k3?ElY+XM*%}v20<jiL<{3F6+r>kRkldx3-?ow;uFFkYvK|$tc9myw~5?sg}tn~cu3c8MTlU|HzGHT_jq9jQ4FlYsx8oI1Mq<J2V(b!tlxf*;cG{gXRiKv?Is<18Bci`c-SvhP~X?dn+IAzTGJ%ue|VF;PG6HjVi;@ZcBgE-B|_(l45D)Z<v}MXA9FdD<b5A~-3!(^A|qlU7=$p#S$6gTtAiO%Filk*H<LG;yC@IF<V#VVmWj_P$iqjK3t%?!Sw#ksw<eg};w39*H8_^q7N$UF{~O2K=W+^&T`ozf@>lzOVw*r0;b*c=hH;dWR6x-KPbqf+TGOgWm~iC06=`HugXVcEJzGvqw)it=wOF+owU|YMqq_C201-^^7ieCVKB2H=8%a0|y73l-#hM@=Oi|P7`JpwQa4dEX8W3@Ce4t+^{XgTw3hs;i3q8Y3W~c_Thf!ZAj@u!Oyh$`lt9)h|e_Ow-z*_9WM#UqOeedh(sk;G<n^`NVUMp>;<g-BS7*9*@gKGv8UX?UoVYk8q46PT<J9n$}stj2_lX#hW%Jh2dnmfUL_oi2KbSQ^v&Ej1cb4D&9i*{zoPc@@sB;;R5wp(3TBm@YJb7~&Y2Zgg7|4&e{{BJq+a}8UuZ-C|#bDdTS(BcL*p1?oQ8m8bldYJ9r4^v(=W=k0gn=M*KNRZGEf$rO4+g8w;>9S9BuP@#o<nol@qa06GV;!E3ze)#%%p#UoicEJmNZ*Kjfd0aqEoDEI&3Bi=%NW!C9x$G|Bs0n%N?lz$3os|o6u7O8;h`C-qCVvSjs(Dmv=%Yw*e}WaVV#cwbBam@n!q3bzRt|mRDWCxm!`l=X$?uEP3^G8^R$EI8AyZlgpwG?=@w!`2$Y`WcU<_!LjQaV3qV7I!({=v%nFQW?bQfS5q(PRhGvwF1l^dt&Xdq473Xh}8)K*`=X#dyRGxTR`tq@L1Mx>m5_z01s61`(&98i<=A-`3#NMVbcIsZx9G0O3B+ur<SQpRtkV9{bVuONX^*V&nbUtc&5~TU`Nt-;;SO-NvLJ$AdS`z~Sx*}l6IrGW*wO`yy2_wpRAT{ARvB6(Fh!AAYI_pD4TNUQZRO$*qrC30wcxG?=G2jAD5*E|WZAVUd5pFwFw3k35&{fFzN3uUrU5X<i&0!pemUEb<!uW~|;D((^lxT=%SO7RUx{QV%UhGf!i4T-~)98&INKutSN0VgQDCDisB|~a~Vz^+5i&~orBcFVXI_3y&krmG|Vq2L@pkDY&V<8EPF^ekASB}$-^{d7dM!FlOsiXqxX}j9#IQthGDU%mS2g;m0p2g{$1a1C*RTL6<3qk-BWh9Cn8w3?$=U^7nXQBrV5oEw9lcS_F!+eija>0&MtxnaDtt50^9fJzN-|Wv~PSXnH62VNuKhM`~`WWRO`+QA$o!XNrg(&p@tMP#N`Ki1+e*N2D-uf??f@|#uGKp4)&nC)c^cYaFV6_c;Z}|9GHw}fyYN5n_zigr^Vr<x16lxwSuZzZkrm6B9H3YdP0u<1A97ro79;FcTgxco8Ge_5t<OQHIc?hQ%v<HFUoxn&_UhtxIa*=Y2&sW~x1!)5a@V)_#(Z`?O0zRJ+W6F|b9IOTKuuLZ~t)(;zst)dnYdH5*sH1+5XT>&6Gb8XN3ZVsyHCc@^7FEP($KOG9yNEy-td0Vu42QoOz;43+5=>eB7Bjq)F-;qhZmz6V$pD7Y$y7H_Xf!%6Net-o-<P70G14J;m3Hy~x`l|m+%&2w7*)uorc}$_T^l(dCXQfvn`|6hM986WQgL#7IXTY>bv)fxaf;QBGLh~IEMbbM44~=m{Z$643~CH95WgqRYlZRAS>z*`eQ{xY%W?BX9T5*$spvW!GP}RJ$rkL6q?M<!zrr}4*O0%3TuX-AlV3y7jlKSgri5Y0e-Lkx8!HZwF;$(IOv_!-gdZgVV`VVd!wie0WRIkMT|H_+9wQi3026e5Tmp|KzD@z9=YLFBW~)tRR?@w$H!keWFhxLILx|b<<hGgJD*Q#B8m;iiF?=ju+*@)K;3Ys^u&LsaM2wo!EE8kpBr&#UH#^%jOnuRT`W3)eSLXyTI*IbK77CB>F4mgw7{sb1zNHVI^R$p&i4tR9<_1icEl9FlH_5OiPUsJtbWLJw>w~uoO|ax3T@GxB2l5`-lJ{`qf&P%DMd~x=E<a2qu4fYFO0f)|Lc%XlAcPDsY$&1K1dfG6$9hXJ>wzpr@Ue6}tP&ad(Eat9l>7@6W3P{F8D(3xt{*Vf?w<3xv}lwSUl|#g{VVW~Z#(YFe0?^hTQxPh_3=F);{PYA{5C4Q8`UGhgD;zO;CK^I;bxz3bPScGrIwJUzkTvb`3YI_*OfUK(<q$06#X_{2d0&y86@ucGzcoXF(9}B!_Io7riO>u<H4TDy9etE8}`Emsc*X`5jThy*@!!NM(fZ*XPyA(=d;X%CdMFuC<eTU30)fH=G2Xw;O&_ZZj}@!FY0y-$Ait@aB?0F^~e<Z1rR8ce}EJ;Eh#eO{a#IN@?v})LT{fS?bb@q7R9%+|Lp=jF}}U|G~YP|K^0_<ZKkdn{_^VVs|x<?^!S{_bWVC}z#Vl^&;CeFR5^Nux29xjIZDKrRx50%3_+RVbd}Vvd)iS?&2d(pNc{_C0Hjd?su=-4*?Oc%K)C3#sJ@?8VLn}0*~-HdxH%jc%HYzuG)nE{C*PEd`HBncUh;2~fE7nE4f%vO7DlNsTUYzo3^OE&r_w<zY|wUy1vD^1cvD~%wR`U*d{)Jty{+2)akY(uQO`jMdeVBZVXINW(%U&pz|B>8TJaa~`<SB!2F^o{f|~V&aku{%l_i8|p-#;tQoOei6=EL?chO=eB^RI4o)J{FML<t4JPC?dVZYtjzO?O#EII_%{i)KacWcon$|u@E>wg_za#G9{t+0A~X1@#|^o-OwQw*i8jYks(Q=jn~;ko}=j@X6f&(OIBde#=FR<MD`ri+9KR}%-t=;rBaP^BU)E5>|p96DP_OdW1F*+0hLcM`kkL0D%<$5G3{4nk|RMonQiLL9e5F><|;UV11ek_~q1-h56_1*Y~=pQOYr<~`9yQaGQHK}3=v6&u#K?e3%j+NdJ|tv2PEd3W<`f!%&*OK&WMeqjH=0YT9f@G8NAYiXPrNU1cZqmM4?^;RRF{-xgxy>d&Q@3~Oqtw4dH*AYHI&64S1TR}F_SZ6w;gQlr`BBAL)szMyk!mgVjwXJLOnspQ#N?W##icT0k<Tp{5$UE?GoD({5m4~bobr>V8%>xWfUyTk~!MHM%2=X|bf%M^wW_su5*p&$ABAiL;?9CU!C#nunYKW=FD2W6oL!6MK9v@;)(T!@G_o)Hfu@JbfVGGFOLESid_fdv%at2j<^ot2>*R7B?SPs$Dq0+d7&LQ+4^~VfZZ6%d~Cb&saK8NyV71&EDcMA!|rV0e*>23D%MPXIG;!~-D0cMlVW09>F-jOY+CLcDf&xhKBmfQ9kaB(!11elpL_@O>b`>=>VsCeOI5A;_n^~wu=SIIy&)I*58N36i=IMm`R=WY8>{*%swG5R}lKF)wg1sm*^_jzK`y9@?(s9M{DLj*(s%Yn4e@s?qj10+T(Sklc{O9MrFQ$Fb|v13<s*Pp#2$3-I&eHe<fVAmO1QOf#jg<{r!$!Lna10VHDJ5q%9T}i!dMSwEq9Ki>N)c}O62jJI4Vzzgy;;OpfnuKk&s-65O;uMOl(LC<AL_urzhF$j=U@rEvt!Y0Qpf?C$I=_zQ0Oo4`-XgE8K6XMzM?2p<RPwmxds?8zx|^P!HdS`0xXUlBa-GRMFENLEo~r1Y(*11SY{3O}pKQbyp*q^RgME=Z(3l=(EvjlADS!sEAIKhlLSCts@+6<D&-`LFsn_Dntszy&xEZ8N%v@vE2lDI$xuy`PUa$o$YUf_5fj>({=<J@QLueV3hC~w1|A}OMi;4rO#E~1BSFlV1=eq8d(n>E`sBs804M@VN<SomG*t?I?A=7TD>2lGaD`Ex7RpRQk?Fh`1eAwEmG=tc%)oYAN%dJ3(N}$C;gO#MEx?1rLq*fjdz4-et<7%ap9(n!|>YK#?GIv52rp!a43B00?MZDs~S-*13IU}msN~#(vow%vuA)L4%XO3N<rbS348X5h8W08rAnhlcvfU40YY_l{vS60gVPf(gI6>V37_?^=3ORG$3j}gn}-Rz3yv&KD;U1b#McduNL2$(OAAk^BJBtD8C?iP}{jm)MBQ+J3YOR)qBRpMs_x56f^Hz;ySkG-7KV(}q<BXNZ<_py0eSm&5pJuA*jwmfY?#=)EBilD|Ajt4p5ZLq17K^nNWZ=SgNVgdw_e&t(Tk%)Q_?|?e*JCYF8CeiY=Q^5N~<YplnU<SZAiQ?^7wDpKuGnx;$gJA91`9OKXW(V$D6LCQOOHD$(>wOM0r8VEQ%*~+)4+4JB+iz37empN~OMf>67WIjUp019gCBA|X|CHxXLG38n3ITQJ-kM{3BV_&!x_LFM7*ft_`8e7OXAwOW7rglEHm&oe0*vN3@uCAsXCzF0!e=3yq#S?SGx?%g=GsEc$c2W~3|1(wb?C?y^90C+P8l6c)1o$_OgY0fO5R4*{1XM{S`jU=`Vzm|DH`DklfY)BP@3{{kL1@l1xArf<iN4_+XUZN?}<@(XM!>?=jl8_npFJ9xEw32*HEaMei_UWV=TEXaLd3Wyx#$}h?-(rfUq#h0^w;+T^=$w&X`o2QV%jeBIuP&Mwk0~kyYX&<(|sr^0)-r{Xb3Opa<)Es)x4*gFV>0C6u#Q4{~C=VksK!CzZ|Srsod6%-0=ko6Id`9(FF~h0EWm%4rg-YoU_yEDglkPGH>%5s#CikSD!w2nS2aUTF`h8@k%ZR%R`r6Mi_jWt~7l3V#b7dLg)%h!)TW3|Q@ujs(A)9U|a-6v{C{ld{Kib%BRUH_{r8M(iY7Fl~QoD)U#`$yu-;iE1~2X3|!qz_Q?TN)?C7-fo!V6%3x}JH35fjNP!fb9=7NtYb_&EnH+6XG5sHMQwHr4(!OCLjr19Z;Bz+XTI8HE?noTFjNiJGb6z&FpsVyumTXM3?m?n%IgU5XdbGK$jx$wL){>S-Ph`oO5AD8{5z9}0DkRMNvY>IL9w&rEHaFeSR@`ga$eG0@luJ$vcn2$BXEl1wo43hHkV=QVhy4CuL3l7EWh>z-1*_A>>qg}6cGS-52+XE*#+Jq_7+Pxw~nM|aI4X<?Y5CDT+SDJR=|aT7k-T1bDbt#C>d6R+k&m%YjN(vf;9f}sQwOUHnf<-JK!~8U^3XiiDG2mKjLJ){Uzvvdb#Xx9?XuBDI7-m>kEfWQEv?N^1DYC$Kcf`Jxe1q0h1$ayHnq!9$#$TAV}c;aC+hZM((?@(UxlJxG0u|KwqS96;u`cC7_vx8ks#q%OP8!jnkZ0l{0Szg@wg0=KDDhROpae-Zz%{m4?V8({s$m%G?1hRc80Ou1j>|kr^dHQ$oz-s@x$*L=lqKG{!1JhQqZ53(8ybW5U!r6V(_{K$Ezj831n_a#rL7%X_Hpq%p~}?2YCl6sx2lRNd)$Tx%__yL}0w+XdbPU$x>Rsg_&G`+E)q-xz3J)Vdf^NTfbI@T)jsT1roZ{&P{@oRpjpli3@F0~@_54q(^Gi;q{y2KYV+nncoh2E3Gnp3$UH&t_Eli<;8?p%i0Oj?A5dsnW0o<j=C=&Q0|<lHH-`vl&U?m`l~E*vwWb<(sT~aem&eyUQW8+^8z}7$P7)<ei%^gr$as2-nrrN@Z19A~z8=@1|z#_<FfOb(*weG7ATIg%xa<@otRgOn?E_7R1K>_;=P~9_T9iJY~#DG<WgW=rlnO@sI%fP@bH~MIGA={g2v>i^)=pkb)JgtOcEF;o~8?nyK!cg^_s#yeYUXPJe~~*UvFz+>B*I1%<csP7;h|H>3JCTFp}0PR&WF@^fRHOTDDh2ET*{N47+E8}nTpL<{u@%Tk;9dE5II<{UUh*Ki+QbIYXbJnec6Mj^@}(<0yTsH?9QgI{5>O<c5?4v!m#FCt)QI=AvJNs7n?hwa4hH&JERJN0G6o)-LUf9g<U5xcOS_A^^@*y1GW7~;K$6ZVWy2@8=;;~p8i*zICtMkMU)>Q0`@%g*t+Vg@JPm$8Rz+oP-^$e$3{Ot6+slm{Sy%Rl>zK=X_G(qaCP5jn-gKg3KFn0&^pn6fECG}&f68^;soTM`(k^`Vi0Vg&2E^nw{gDB?|1=OK;Y%fpBrsRD^i4_F1kegvXR5ITTybe$3~jPED_k~$|jCW8<WkA}UI53sH07lggK-hyk7BqCCPHs8s}_3dGQKZgCgU{<^ejChGtPa2Fmi1w8)vil4`7^iO{^+xYZ4H-uvl^2>L;sl`c@g@!M9>C(wJ}|yZUX<;Hg+v3G=s>Pp9|F<?F?!*?8@rCRTh?J&{1qG7Su7LaoG)$sXWe*W(34GD<li;FfwUD_-E4R;wPs)5>-~&Quj!0XXj5Bnt=_v=lDlx0E7Zi6bIM$*J@aM90jV%uUWWCTPO>7QIZ%*Rxi?5A{OP)uvpm!6bUjs`?yj+K0>%8~U98?C#f;LTG>+IV>*VJB*EdI|BmBHFVv9LM1!W}7N~ngr1$9I}-Am@n!Gu!v!u1kuDwqV0(m-jbsyOV%VkvOPeAaY{3-i<j3{f8%89iMnkA@(?bhFlRMa!_B0ZFIl>2@CERAxD%*Pq6&sj(^k@hX6piS~f9-8qw(19d`?x4oDElJpUBDg@Adv8xUivh?xW%a1Se=sTdNz-R+I>gnlDO2A&!o{eb#N$SqJ#8PC3E(8F|>7cVad7=Rul#SU|jO4BG^${+)u>oboMj>r~e7!PDn;&wBeH+)e@n^@ji6agNbc_I2y{shQSmluRs0q^8Pi-1B{2CA%;|JN4xhbjSzI=-Z5XKk|G5i9x0Kfo@0HsoiVi*~N4ULf&HZfXnG_hVmKnVtfbt7Y2?-)P()ntZ#X-psEx3ZeGr^535S?X$@EOYTHTgU8|reluftxF$h|1Tg=otO*H4gs}ECk!n&wGl=q2o%d}sdx>nHLBJcxUhKdvPqHWtrGj7K1!^F@l5Z-R8@!qn$@97rBbFEz+@=a0je%8EG$+96IrTx6o~-jqk14HRUit`Gl5h+-iNdyksb+2gq>Q}GHJRWM->iP>wa}_?_QZDHcym|r7*3B%%y{2>|$E4TA0t{rkr)UV_PjWt%C^DI#mZ8hiY9e6`6{J;;lSa8(~UDNEPOZT&8*gl;)Hv!B{XoX--N3oJbfGg5U$dybKccNFow$p{SRU0s$gZr~+B<i9D}_#B=IYBZL^4SR;~wOzFK46*8Sj006A23IQo0S*vh)aFzlW?4nb#i3~+D5hz(D!#?Z8KA$Q81HfU!*>KjyfwNf`j>Cop!zMVFODP)qfEv^o89KNcHt)B#imknSR!#2ZTz9`VUR`c&jahk<GuNG6>$cVJ&DEyN+nW2aIri(S)6d6MXLjD^ZvN|ynd(BG#QYCO^velC&~IePYE3n+YO*U=b9C8ALdRVWmgfE5&cwI<tE&6&UT0+YoK(b@E6Zu;%1U<!7G}P(ExM;mhWqKBy&bx&pUKXRti5^nyVbhw@f(}-)P|0~i0PX1YE4eVVoYRA!A=4Qb@_cAZZChsUS4$0%jvioThr<Cf41xOZQ0ISw|?JU&c^n3$nCprb8p|6{_HkW6P<I;WxsQd$!@#x9UZ!}dS*JyPgIxKj;&vf-L8&z-{WzfP^g78#O?XGNAI|1h5x+cx|-{@&>G}OAT=GOH%*a}7@+%lc!D0h`B~P_=61y^NW92lMI%z7d5H$A3EE2bs;+!#OUND(bK-raW=Ma;xaZ=9s1XwWqO(fhED6w`i=$23b+IR)Rt($jIj%ud87E}Z|GSIN?C1^T|56cf@NA%o_gPqrraJ-al4O{T8g#a-OjF}0)D;Xg2=A65%ptkooy{ZVG~gv@QSj1Yt@ssWAg4Ag1y=H^sRJk>nV^LJ;_~(&1@bx|%+8z=8RIoFf(k-Xyk1TH)|eprDiK!!p*k#|C>=yL^5GhQfZHoXoZAT${<9Jhzw{%_w}NKiQtgw&23gv&J`|MkenfVV1Z~dikQT)u{M~?cRpZZ7V^13QVh>SdjqjeM-qY@0Hq9;;(ZEB)#2PC8q&>U;UTm50j_Av~CofUIHL5|{t)#o#wv4j?Enwx~;^BD(5nT8>peIin4T|KI=oBdyzZhO3WhDjOTAgOku;T%ZHXkJRm<YYw;<Vpl&&I$TXedm9pWL_Mwc&`zRiA(_{neHmi_x14HX5qqgvowMjwFHTA2)OfyXk);>{wfnEycyLBz8Uc_yhOJ!8?WmMmxq|#hABCyX6P+5(38suWJEX);`@@7g==eAS=JG-zjw{B!7o?GEGB;7*V)%e{IQ(%JvfS6IKw{Q)3r`r4;`pvaKR1AKce}_PYO7OBgh%X-J)}<G;rGmJiL|$8V2jEb1Zv#FxeT`jIZCSW0PI;Xu>&QCd6%o{~b-zhBA)nW7@@7LGWAiq9ywff=2W{wRt%Bt+BY#6r<}WTI)K?TPp@@Z|1I0v{qDiqXxn(+w6nAR<Ot)<@uMvVaWRTrqc(mJ+R+NFS|PJJ^<ldmCO+GV>w`l~NDqFrVR-jmieSqM%qusAPy}u*yxH6@?2?fBTPu>nLi=+@Kc@ErV1RSk7qYE^n=gFhCTGr+A<F2@n+&yA*G;fYBY&<DHCwP3Td0-9sd#<&dgxzeK52I7Hi^2#b#?rGK*^PnTN-$#v$&DnW{DK}y~$&%N!)=o^5KfK(W;5nUBX>p~IIr6Il)_Y_b#j=_f``!=0X^U>rp->eojw1s)9O|^xwCsi1s<hH(3o*^t_R17J|6_l~hB^SMdyXdo4=rw3*#QGl<_a8~lgi0k@hr)ot817%!7=t-HV+l}=n5V`m^VL)|x`Zb!wo-GL$WuWJHWhW<S(S7*pu-7F7B#GI`FGktz)HWU{vd<|<A!Mso+Ek_3OC<F(HE@Fjpt;xCX)Tc=u{kCo5*~Xv{oefO7W2$81}v(kD`*ia~cJP-_iIe-n##obYRaJ6fOeqx~Aldl*I9!Z2O=Sn&7YVf4xZx16YPt7bi{1ORK3QM_bnyAFjDL3NZ<X5uGDdQ<(~;72u3MacGS;KR}_;jJHZLsB$|0TdT(=g3uz+S;`d=$v+Kk#cEN(yHm8xL+;rEnYPXVOR{}tU(J+qK{pNhwHk_+M9ci0pakdwi$3Y$mnIRiYP&(|cpyaBa;->_fwX7)ql4GrjxRSPKDP<YsFJsV?34*cuKG8wF^4W_W?2n6p;rwXndiE>;0avNl`gH8XbqtPRg2)P)G5{!>cYhP&T#tS+soKskd9`-JRx5MmeDhIVdKMTrL16$%BzlEHuFOwKaaeD;2>{YJ@49rGp4a}DmK5`{rPO?3W#Lv4==04iTd+;2kX6UoNg{05u)6(V4KbMeKOyim+|}wIx6XNZB#As4GWdT5-_E|3h|>HhzmTb6iL4@wHu+-@!>!H<H7MR+|3XC3&AFDb153c70_W?b&8R}S@oNm9ZiZ416|NuEOorDqgb<*lVc=wO9~E8l8!|<Lt%OD*7*j&UKmRG4JgL?j4YSUCTaPyFvJ5uE48FXbPoC}BHY*jPaE?FsMx^6SisHo2;m8$UF{i#GRC_0<!emd!yMhq5#+T6-O*Y}k%R*h{w&!`zJB((8{-!q&dyi#EH-i-ZPyzct_v42`y>Jn@{1aDKziVW`&m?;HKfU^`yoFdA>21ysnu=a=SusWQuII@hJ?iR!%V`9icF0^1@A`RnCn5LDwMYG3DMKe&eC>oJ3gz^&|@7n+B#IWH-|sz)AtpZuK&zq_>^N7c$PY>gmU+Cc6CEi(@M&Hz{i(Sb$3D)HN}L{4gm^rfVa)pqfY|?tutA55%y-5f(a-;9xzwx2!aBT!R!bmh-1ZY%p{=21)0qq9&?m1#wCWROxF{O`lU<$mnsk`(3`3*e-SbbWDeXrYxpR-8#LRdRKo0+q|TPVVd(`7gUS4zO|?G2<?rS}7dsH+dHqU$>NpX$8=TpM;oe@flyi-Dg5Q=-8ArzrlcJ21dbbJv3TI^#JRq{cbF8jSa|G=Tw;QRBuNen8^#J;jpWZx6bOsR_sM%3z0-C*<0z8Pcx&hUKp2UnCnnglVgL4s&s80=RRF1dmm!|ka{`p?Oh=oJEugi+N2gA1qp$ZJ-bU8AFZ><Pd*Ml6n^57x-Z=?8-?c{ee5_4tD;kAk+W<c3g^|e#!Umkw=&l)A>XT*F2NGq!3xKxb?#segJ)sl^>U@criGsnZlJ4ae^4tFzm{ab*kfx#HBM|RhybqvWIhybc!Zp|Z)Ochpnb>is7^ColeC7m#osk5%`m+GQbM}+6tp75HgipFPLp&>Fyr6W}2RYlQ-sw^QG*4RoklY74mIXfLmkxtjoHd?4Ph>&Hlq*(X}p;D7a#bc;c;A<etGq(UcGN&YYN7A&V4WB6#B3Ptt*tz^dSJD%+`}pjLF$Zrm*SKFgf?C2Y^?h;4Jb?w)icW`EG^dTVy1YLP^%ZAn0_!fM>~3xm5U^k2EWV{H^t+B_&?IGp*)uk0)i~k-eu5u3A`kMjnUQb`L&DeR!`v9jP`nUq!Xk|>t6F3!$v}-;vM$TTKmo9Ss%Bs^G8T!zHBj~%_P|h%0A8{WPO<53v@RYj%aM7FDi**8Su0~tfj(NF#FoQiL6Zb`LEUPpRBeqK;W5=NVQL21T$KSpVk1NhI101<^rxD<YIF(O9lulX<m7kS*6J!)VWT-uhfivlRm%+MZx1S=i=k67kL(j7Rw;WZvEc4YodPn+W$G2j*b&`{Vzx`8LgM3-cipARV7*e>X?aRlSc3uq@cRPrq%Nk_uL~pbJ_%r8X3ryO`4S_eTqLOrq%unAiy^$*W`8RUx@W-oB-+bDCEgiH)3jv9<a9=*4K)ec3?K(*wbx}X9*4vO=3zvw`-CWi&hgda;SWe~*sB+jE(Qwf`m4_7mBNj)bw+U)Mxtfdz6CFRR2xOaE(f_~EwU{bG%NRI(tOY6)bg4mf_bUJ%nzuzojYw1f>%0J3MZfvd<z~}XAPWG&1XIJAbJt%Kqo8W{B&CvYIDfX$~$H*XAB#Ph3_+#i%8T6QOPCRzQMibe?dKEmC<dCXLZuK@h%?ji>qESJ-{tmNfYi_o6e_BGFuZbI5Pr2(Ey2s_PN?lC-!En?TjtFMt*7~mf9KI>LtOWK7)Tf-9~7bqdGAY-MeoZC(-0tQ575nfP7hZVK%j$NHLHH*A@pl9aXc%fp@h-hv}Fhe6Y;lIlaA-C&D6?f-d*eknk!hD<|>=Zj-aixujAk5eV@!N^nl$)>>qk3fiUkAz6f|TXP0#m(Mp>V$+FqSBpTcEbg*^xX>_;+nu{1%i=3q7%{4C2$)hOeyWYz24Ia(9WMjchM|@d1hzr0thSN5Xg~P7hVrBDN&|ej31a0`u`#Ey!_<7NbY8y=IS-g|`(yq{0!E7jI^<~ZpcpS+z39}cQtuph$bhF=#Uzw65Lp9*#!PrMh0)FP_d+G@1AvA8it%r#5$^Jd!TcZVtFCa_zylo}>PhBbji`A?%(5K-7cs)%&ebg2zqz{w>mudh-*yw|w*>)$m>w8><jWe)S}8<ZumE_9&Zb~p1@%q-Sho8=`vR{yuWeiOk)TW#RBgb5yD0ijCe%=uW8#Nfee0YU=+{(fMCXtff9;sCy*jy~-1RgQZNHKaOPC?-VVOt-KBMy)FfXmSC^={yf~^K1IkFq%RJ?H{@I6A)CaQ4YhxrLnEF1*tDm!4V{W}9AxpGco$u&FdvDMxdd18VJ+u#|9YBr)5)xn}vl3o!d`JF|-WzU&rq?@LLNMy=U9Ull)ig*vG6lgYneKDM@IQ1%5fZJr6Dh9?<#rW;6eRwuLk|cNtoZH})<z+d{&5qoT=Uu>4R<G|awiUUY@{FnBXR3;0HuRv|*Ca!2`Ni0i<xTfsYRjQ@|0G?Ici%meh2?+P6?y7`JT=D=>_{Qwu8Z1LGbFBN@I^Qt(C0)S35$*D6$S>}oJ7~`!LgV>FG5-zN-utBP|-#reTEHsDBI*zv4BZKdYaKF*@YWWoJEo68;s`iOwA{4e`lNGt~e<8HaDFGtf43>6z1L$gWHVK$Z=txEb~q_=chp=0t5Uhe(!yfK$N-01)mpOcyzPn^R8(VX1zF*RNzPii5FNp_52oVPt~p=xmV(u>Ee6SDqFpYyr>0?uTNFsoIGwoSXBCrxE}O)D6NLGow;>~WW?f8jUM~PnAM~apbp#z)N6TgVapfyBT5FsT*}1(ks`rKl7H1hF)xfI(@3?UkU_@_j(Bf}JSS#1u^FLtp~GjV9Q8UwPHc`GKFPSw6u>n$$!rf9ddN9=^9B3IoHjY5V9^ROZ`&0`EnNRy5mX%T3J4Qb16QML<%D(A3;HKJK0}a9HWRQUfxb=U`*BXhS{6bDQoMhQftY`pe}yxj91?m0fH;_%QG5L=$Eg^83n2j=uewWA%ugidnr{s2A(ir8z6t+pd_3(LCL+Mfv7D1dJ9SXZ!y+z!CQc!3t?e3kT{;PYT4WZO=G`KjvY@+|EG#D84lUrcz^JHT?)}s;0j3*%afhHU8L<#L*I)B98jQ#QD$%4D8-O>JbkG>HBGfVF0_YvkQ7L6gDJ4?2(ggJrc>!$!aRF7na*y8@-E8PY5qgwV$R*(B6Wel{xr#Ppw<uE$vSI)m1R!w0r6hro0t$dGK$#F@f-I)!lz92b`H)X!uIlTuJ^h#j5N>~kJ$on9@#+snMIRG+tI&gqm}*oP2h-^ggP7FxI#E%H5`8ONRQaBhJ@RuL41bV>lnezEQ9=uSvrnyDqI*y3ehJ&vWhdD|J_+g7rx8XP%18|5<5L!PtgAm`qRnQ$S9zmTK<y^lj)bc?ODy;=3@UzNGNblXoiSrdIuEHcT~Z9U`jl%IPdqfj9dXNXc>~arPTe1+Y=aw#k<tTUY+|0UjE$Cp1DVzq#m{=F=vh4(rx02uNPIC#QMykzYdQL=X;CTeg2HC_0Rve}U2RBM&&dh-P990>hUw!WDw&Fr*cF`f5&Y~GR%W!K5e=mj$F~ZGGbVSg6=P-xkwGC154OyoL>1&%6stqDxJe^xCRzIZk$vTOQkguRA>YIwRh$9prpzP85DDb*?lUdKl21vkPWg!)wltzdBBI+ZDxw(oQuKF%qZXA|*y1KT&E=!9zMAI_M{OHUM)ZizTNGnQsxFb${YA}$?@Yz4k?W-sD^^##&H7<>I;@;5Y|vQB))oYHN<ND^1*0yZSV~AJ9+I*1&5&c(oRMlLF%%YKG1lzzlfU+}l6nb+D4b9XO+%z!f}v1Q81+A7OsqNy*&*S!pPLM_CY_KpIHhf(^?m^c;ChQlbMO)svvG#g+TW&*I}}r1tdTmysD!a$H|5zOipdv<Cfe3t{!!*BZE7k=qn9O?M3jZQyLrdK7>@+|;SNkW)~G4N@R%$6(#fQSr!HDQJvPo$fX)T!!oG5r*w#f7YDnV@Vbnw^iatuYxh~SevME!P(snZx=cPz-DWTBpT>DaVnLqsUBai5%WNF>F)3~xv6zMIQlg6^C{xL)?)m+tl(k)@L(yivhm;IP$AqhC1%21T74GFD8;}I5vUmDNer|3bH&nTAH#N$}GA`y*v1ZPGTXN&efCW>2xqm;+c@}kFzmWA}$IK)=PF&FVY!&*to>^_%TBMJF`xgaHC=6*&LrczlIBhiLb5F$@Wpr9(6iHs_qjbutT_Ba)>sd*CNgeqb-MX8~Y6|wSk(ndN@zhb<MTf%pVeB6xir;ysx*>J_zT`z}pRkXNK2Aw4QYJ{s#W-`a9@#ax^5Ygla^)fQyvL2b4#=U+#W#ts5rJ~A`5!!4>#mAg7Cb1odAq|VanU^k6$8>c_57}`1O^~SCxFPNgNorX1suRn1Su#Va^Akw;cQ$5AuLwg?7kW;vcrz!O>CciGGt-#Nqr9|N6;DFK_HdgL@hRjt7adk9l%IX^?rM{YOB?A-4O`b_DyD0btmCTARrFcZJS1y`OszC6g~Tb{$gui~azm|~qOSc?GPMrTkf>~_=%JB%Jy;-gl06!Xf|+2X<V1<A0%8$9L{6VjMLjY2e_|5d8xaLGlk#+*bhb83t*-o2JBlh45oz1-(ixd}>_HQE9#b>TLP!mbh*na(HDt<@b!D=aH5j8*dt)`7Abwovj45eTO^|R?F|x}njVV{HBqqh0_gG{YH6sg-o{3HHo)CBP=7t9`qTdjyM3|acd3=R?(Cb9=B%$~%z70&pC5q=c<mILg(BoZ2jel0BHLI;gY9cF{64#sMrYnkF@H^3T>Lnash-9SkAi)o18f5Kdo|U=c#+1w!RW&*k!;sNeb<bF-iD`$dy}ti^TS7DuHF7r>Cm1u91?}}${feFRNSG8dCyi8_-fo-iSPW?gd>U^!(=m&wXO26OO!}8UvoLE*ttUIE#MZF*cuCBMjovqDBSudpXROMBsx&THWbSBYe|wRKb>fg^(P{f%GP4$jJ{x;{@mtJi#v+GWTL1=Ri2NYx%eHXBYH%VXWt9Gs$%`&3&SoAd1By<lq)YD3-Xvp|2{1??h~jaeYGPzNWP=S7N(-gqa1;)Uf)gQ$q#*zX00dAnG(;dE2;IbaX4{JmD*IEP#DibHW_w@0CD293tb9;3fGZ%cDy&>v6AzKnBXL?cEhg!T4aWn+Ce9CDB!7A7iglvq)APlkCDFI6V3E{8@{W*TOjde84K(UUt`*P;U{Lttn~7o@<omQYg0f+;EhEX0PFc})h0+a9E1HUW6*d%f;3NJ9tI&D%dOyS?gl)gXTeHd6omBT%X%1*D%yWzMQd<BqZx-#Csx222s*lB#SPx_$e_cYjouJ!#dxw69S9Nr9ZREA4+MVRJJ0chNdx{1xL^QYJFK}KP6CRhANBpk*cAW8;m3a)&XEfH{1;`p}xKl~`Ge!AWAiI<JOhG&rC{690c0$!SwmA7bm=F0glT&Ju^i|jUM|@v7e{S!^T>S6Rota9^JHufPpWPHe)uw>1RC#zSVMY%Z&!zbfPd=5wIKsMIKDvh7ojW0vj3dn!&2_qC)iNp?8*7&Z{AB=KU9ULy@O3y#Ij)|y(p&q(nqn-Ny-Si$H`*VrQDj9|zJf<Da3IJUJNdm-?IHl0symI}oUf-Z(}&~Y1at&gv#ZcE2aso5>#)fce+>`=l(?A+q<O^6;ISmlA%B%p%?u#tUc*#m`{1w62H4BYAw>f#PnJ02e-i*HJv+S4c3SkWDw36SYP@IA1-c)T;6z{<dzDF{jsCl4L+)X#>!JK|=H}r<g%*<y&@64@XL!J=QD<#e407cT8k;NJqss^j8egb`#$S6=nl1((;gOjK1J8H~a}lqOaizQE!M&_z{bLx%B<71t2+BMXTwcUJ;6z!IsB*6rAhD?ml=(EyMKSj@7|WQ@a@wL7H{HRdM*>0q5%rB%j|P%WqE*zb#I&2<RcDYptu29(;Gw^$b5vI@ZaYk9AhYZjd>mcYWIcR_XPyPiUT<Xx<f>WmX466V0y4GTBT4O5tewHEOZ<Axn`RyhoPJj}12TAlHFTspxo#w<l|WN|c;dA73n-URxfb$j=w#3_+1WO63q!5zflX9|6OL|0Qc1sR>OgfjHoPe4nPA&Q9pj2Z>(g@6bVy4@uPq~UqOlBEk%9(xOi$^Q8kSASm}G$RFRTB0EztSjP1M{td5;+@vvMZ7A%>uru-&5OVP-@|R@I@VOeu5`Y>v$7Q-yIVFpsWTxv{L2k<3|!SQT}y6gvx=sIunEc?W)L>zCcvu~KFx3%MPNq5Dg#K{zxLv}s&xivMCBFQ?l`Q?Eg~OA1{#>j>R~7r@1YIdc=ZKJ%$GTeB0<D~9-GjaTsYhXS`a56c7REte<H%tTR%*8OVF7!hBV=>*a*n-GD^r<T^{dt5dBXR96?>6`(*{E)5-KqUh|U|Lt;lmPOC3T0WRKsSDSq2J9{l5i7QGYdxAV-Jj@R+K^05j*W2fd0O=$O~VcO5nqB%*wPsySih{kMkZD-;e$y4ibQ8Ql}mnK~7o;OMDl;N#aw^+ObV#o4s>UiU&CAp@0k(^PrQkxvj%u*QUP&C*=bN_KmP!Bua=Ar)w*FnbDjEzb;AT4w52i_<*~6v!J&JAP8}?1;7OiPE*!8o63^f-~R4CJDt{30T7fuZxKA&u;Uva{qQ0z;LTi8QwivZ$6Z?T*bs%Zdk#0!J!+?)gVvLW+Bw>#424u{J?Z$HVhp%%hkQD8JXg*(TQcPdDQb3`^|I!p9!Hl+J{N>;zZBT~`v`(~fA?*)#QprRV*(QPVe)wmGPDU(?7;iOs-O$;y^cVrpHQ=CVsCSk=YR_nW~z@m`{568Z%(ey4njf)+cVYED<ZO{Xhr&e=|cj1n-|<<YE;}~MUiYCl5%HOkD`*wLWElPYk7rth@2Pi1kmo8(52oQU<wCN#|Eix6Jp0<FWD`r3XpmTnWcX}*A3mktL$mg=<s<4c-=n(B<{#Xib5{vZ0tobv;Uy;6>aaPFGgVkkgt!nyXcWZS_Y2K+2GaHi&MgpdSCp+*h}XA;#q+I=&?>^z5eVMUn<W5Ki|DO-YIB5o@O&yy&X0>y}s7!>isLFiz1tNSK~XigeBmD+C+WXY+j?>zw8#_KJ^dVz9?>EC7PaaHGxkwRV|(WF8G5rfOa6fHrHsq>z+smqIgF~pJsFQ;<u5PV&)9)&k~N7-uZ;c{KuA%NF&56yqTux=%smF+5F$tU~a1PkFi2C>{M%m<JDfit=_`O_6QbotdA{D#&kWbfkL|aQ&9e)ZWG;^Z2UylG(oLxMj?`YH75Fy;<C+u2C$|y?HxXQcSHwG^aBW;%-dUh32G7AzHEc?gazjOkLf;BJjV<9Ia!G}_P_AI+sM5B%O&B;xeFSP^C+}QBm-YLNnj@EK9@z;R^>LUMa3<>>MzbiiyM&wAq#=`y^qyY=|7bIatP&(Cf5O|5(N=u-~-H#fVjHDvvUF2LUs!bs4NJ`7b)F0NtBFEirU15@BcsPa8)(e6ks=W-63!l^ao?E!1@QSlk&Y4lXA_*egf6l(?r&R($^c7QN$QwfyYUFZp=%6UWJx-02dq9Vf;%bzOwVPrT<p>V_A!{8MxC83e8mjU6Tyb_~zNq&7Bs4GNPkb79H1x&pqkyJP{C<rOq~PX{x?-E?0?8&g;6~=9p`M8DM7T;~gPt%L(-0f0bUiq1GdtNE8FDCR*A(Fe7{}al3>yln!t|wb^Y@Vta!d&zB!lz|;ob(I#!`9pK$`O9LlJlhm`A`E3?bNiS6V^-s5-&-wC<Tm22Do<yn@ozNL~Tl;ky<u+t22DRXNv%M%5&>u>Bl0P7*06%ate|Vmp?`tdSu75E;VK4_?A0)s+I32TL3RJ#3Ffbr8rR=EWxmOcD*Nw6ka9%P&yNo&lkXV^E(6^ihXS{B~_u$?_-kxfaH<v`{q9EEH5oXf`O!72kbO6W@{vb%Q4fgENe;M$y+)XtqwI*W!GTNN<lBPywvD9KS8h;>Ld(xLz`Uy(`8QKd~-Mb*>WShkdl_n3N$`n2=aU|*MwL1kkW+x{!D?17EIZK^PREu3Hjuc&ht96Ci{gY}$kv0+RaX{u?YoK|l)%4BnaqrK>bGZy;17xN`T1wozMk?eXh|Sa%z70Pf)8=u@;Nn~?Hy)BwrXO!wCx%df(mk5DnIVi@1iZU;>(%Z7=-wd!UhGV59iFRg3zcGkf3*M<(mOI(dSVHHoH5k(PYH?n8?9mca!SWN)g^BWEDL0!aPKQ8j!bVlqCK&DcRYq^BhJ%Y1hD9Z75-J&LR!cAeD8G&vS-Qxwp>!f%5pNAOj4C>gBf<{$}+e@K3HBXTTcZbE<AW@#Lq$>{so6J`4RNlLj;2Yo<}nKPOxLdC7vOk22!JYBU~m=g(^nwBAE*b5UsyS0lKMx?u{4Jk$dL!<SINIJ0BU3UUdeTe-sz%MIKC58DY$Tc{p*R&==$ijp6H_JbY{;i3XOu?rhp6Y-I5AA^q``xel$OGAOeFG&6}{?!}qly2*tUViQPqLZU~;OHYe0;a8TAa>L8Bq@JYFq$+ed@+IRTHU?Si=Fn79T5KsE&O1U%yiKjyEb986nH6BVetZC`K;<GkmYP9iyr*lL9+y+l67FhXLtvTfTk$X~vH2<gzrHvv{X#Di`CwjddO%{(U)42ufW^eg0@*!5@J{@Bd^Q>zq0G7Om0vxhH}OGkz>?h80EjgM>cFx*f15Umnz`v*&lvCk0ymho3Y*hWePG;Alkf1TSs4ZCnZ8op`GjXdJ=}^gzlF}{xPUgmoQ=j$XHaP;#jt_ot>^8|S`3zAZuj8(J}EMP5t*9570(fJL1s)>VVbIgO%Kp^EF2bQ?d$R6#1-VpJKIofogO&Ubseyz<nay|(%PwE5G6<?^LiLw_Kqr*jl1F(#ZFN$_UZ{2!_K2X%lA+4K>d<tg3O4<9{;fW32Q-~Ge4Uih@CAU?P(?DChk8B=3t&S)r?|QmNO`s&G?a_-*tN5S=Wm~Hja5DIs45rLTC?MdgXIkU_`mPAv9cF+FDUlG0{Z2Tr%#^;=4Hk1Pzy7%2`5DL==Ux>8wMt9kiJ$r*5SKJL86R%c9R$sQgEtIUFZAoUC3k33=<2^G~HnXBSDH8mVuRxrZ}52~oJvvM*U(mz-B6LwqkE0}Fu;7j?o#L9A>jp)dYz-YM~7V%6_spX9|^7Cy2%WRf;0;gU|aIN2jM=dDGFkL``ISjV%P8@p!Y1=GBYBF^NX|FxR0xN9wMH?)2kET?ZWeBByRymTRpMFI4Ktjxuej4Vp-Dtg%>6#aQMC1RkJoo9`YynC@Gu>4e#DYeDNG|$PVxxr3L@Ub(2MQ=BR6)sG{ptV9H=!M^Ap`#?7`_duuW~})e4ojLLo``EvKhA0!;a#LR8s|pg8DAhB1lYKtM>9uXZ>bwWzJe@PB~ZB#RB3`;^i{=*LK8_nC>kDnK}&Rr7h&+%Ro0@+8GpM5i`6&Y+-nUp1*5QM@Xe){Yvkut8gzR;p#<}Salp3FDEW?ML6yqTo0zdCclK!rF*BSFLc=B5x(%+yScVJD1Dt7lmY#28ios}NO<Ny5U4*)Lr1k_*$h9SOr1ZE@JBFpKU#3t<yFLLmchV;i!9mY8rhzTDIJ=#q_(Z{}9z^;2c@>^Sjf>iZ-rFp5@a9MVIi~NB5)>EXU)l?!0`m$F8D8>li9wT=j+R)rxjcp`O2;LsXEvg=pOn+Nvm@5*8ETP2IuHG(%Zqo<_c9(X5K?a)kJz7S5W)Oe+wjaIz04<L9`%t#DGE`Ammp^Kt+pfmCKc=5u`kZfj+Jr{Pp;iT8d$1e&7aPhmp_sHEq1^<Hz*byLr^|c9z&jT(_-zId=*}I$I^1+;9HF$u-A$?0@wjUm8Vq74nvoDtP!nmu(~BgM9SJ&>Bl9)QIp$0wV~Dlu2#B?j?A&zLVvJV|Ls1seXdLP0fMlQ0LWhsLHou44yAVX?h^XqH^8+a?0R|!`k64B3A7#$1C<FmG8$kQSuJIr)mR(f2CxpmQ+Xs5<VPXNU7;OOtSthLRU(%mNEWme;d0g;1cT8r+pZ^KoCOtP%0-0J!+>OX4aXNg2b_i)wF1Kk3W{E-2{K4Zt_dd&klLrb<xc3Pc{INcyfV-k+$Ch)4eGe`)0_hT-fOH7g78v5@j_45@2kxG(_89D=g>F&pWjf3H^<6)Qd`CQp{8*KIP0VtZT@;}-8z{FY1|My1AIqp*<N#L`SQ9l1K8JVe=2wrs7Tmx^Eanue@oehQ+EPTjcw+|VWD4;>_RG5ffjz>X5po>!u!W<#Cv}?05X?MAx7PYsQ=<P5EXOvGA`N&^E;`ObfksGPbQS}i};+!fBWXk;pmYtk-trpbmo5Xmv@}Ong6TWqP~u^N$pyr3_OT^F}T#eGGE2nMp^vml5Irj{|&HOy^RRB7%g%%seE*ne*DywO{;M&3;)utMGg}UA=SvpRZii%h_@~Ul--|_4itWPplFkz-%;tYybJzkB^Ey4%6rK|?acVvuBa`c`X^U`3@(3FvULA~`6A;jBb8r$t#P2g;FNM-$D|QCt;qkiEZOC+l8NT_ihe4K|B`Ul#(@y9qObNKyAgqXq6@;KiJ?A);=|?F3e;tda7`6&2K-$xBVHAKx3zri{AKM)K-}~%PVNf5YAk2Vt%Aj*Z5D{Xq4D$@9$>@%09aE=mvjk>o+G94H`Ap<TW|7tg#@-%8U3<ezzHwKVB#hJjSQSOLO}o*Mg5B6HR_Z*-W7khe~p{m0b&>dkpLT34eO#ivz9VxBLfv9#@x(|riGb}3>-&%PBg$Zr)ZhokduAE`9KHMK{Vji4Q#yyIrEj!P?7Ft1S6BlGrZCG1=J;glK^cL;DjJ(FdWKdfzzCtE?xG2p^Ax;g+K9mPFt60QKNeTRe5XGG(3R2!Os;(?AJ{ICrXNu9^<65330mkzr0P0!R>HAA)X2*Ik4bX{~pQ<XY7)#5*;*cFah-WeGsq$4z5~!jvY?|uu%6_#sYAb{i}5%prVi^vdeLDJgD_gymfTCa(+(Twh{jut>`o(@w?#7`szIcLft3PqdcIO=d{{;N063Fp!G$NowG>S`lFkf8cGvNmX+eG{}nMi!u7?5qDjgFO8;M`{oc;_=>)=$#PTCG69vE<pDc#f|4TV=Or(nzqpF{1{d-i8^MLaaxS8mFmzg3kU|IJsfj@%xJJuL1UpwmO_T9N6if>5u6poMjBAfi(cX+&|F_{?FTZrS_e`{Le6iD>BX@&Gh;KX10^3^}k-3gc^-G`-x@)!HBKUXWxqsnhPBg55or4)0B;>qPhvn?BjwK4bh8efMxo^)<^0;Dqlr}krD0Ac`R03NBFx-26GTMW938k0hFc2nbaBvWj0$_qD@r4s$GOZ=olA`Cyis_AU1Aa=E)|J1RLd6Xw6t^Qsr9|1Tcoza?NaA+wBo|F91;ph-K2?duU(HoZ1jJQ(E#OG>B9u*^%><D`Tcq*i(&{RxN!b3qq4^w42gtf&rHE4-BkxYy?7iD8iN&b^J4f~B^B)ybE9`Ux<pkF0+Wznok5=9hzd`Y=OUeckBoT9EiI2?KjNjFV)6D7dr!V=Msg{lUf67q+nlB$muAyb4|as@3M$|cH}32!F)ZLq6J0M5uAH?PzlZK$&}x8M4tdSaYrt|6>3m7<9C01SX4f!Hjott%BXqI3}#wMu5zQC=h}#|u-nh~Xj0UD}j~LKLeEF99{24m}lK)BrAVdFn!dp{jgn8s$=r#tfabszjcDtvEg+B}G^QbV4SZ7@A)s(*3kEk*I2*n_}Zn(NmtSSef6kO5hRKqgp97mW)}`|C2B*i&5wZP((Dkf|M6BSxqpt-=~6;xRN40Kf=IFigJ`egct&mQDj5{5eY?tNK#Ocqyw;+;mlz(P-(+=Xb+Zy_<=9P7AveJU=|Oe7C~cz2(%J0l)FIY5Zl$o%m(=Bm`yR-y}csd=?^YZe8<-GO6(K)WO=q|wJo=paTBapVJGX~zy`R}ja&Rz>Oj85s68OonCA~Ynf7`qwP}{==UYZP$BU4!__%JK+Wc<pPHwD+EoV0~i0cveLF7k^NnQ`hZLS^8m_V9N1Ta%HK`-s=|0wTzH1EO}#-H(oe1W7zpw)Ix2(U{bxhvC<XzDS4)4qFy5|2+VuPM~$NM-u4c>JOR!jmrv-Y8ZryON3G<e&$%6EO(+fFdAF`co={Qpj4R43-|Tw{N^`{BD{u7oy#}coaZPXi_b~V>|sH^lF_}S$>Z<=XcF_Wpm_tLOFM=`OG(`5Nwtm1WK^{MOIHPbbM*z-sWU)Y_Z;ucL3kK)_?2~C)ujbU%_CYUbcSyD})uEL)N-AE5z;?k6MW)+JsRu-u~3lY*zmDni%0+jrF2D)U9y3ojm(`7zZys??b<)e$mhXrwXJTMh)u4xTLi%QD9_0wR{u)EQP}-2hY#Trj=O>FR<3AZ$ICNbcS$+y#m0;YOp{>Jn;k)WSA0*6#u^b2P(n?5c`Ru&1|Y=a)Hh7&msSJpwIPP*WOrQSyW8N-{&t4SA!O@VY2Q5{PN8~lL{Fu#e9GW1VEWub=xIsg#oQLLJ@DG2<YbXV15pqLCNlGeZAREcSdOeWb^$tnIwz)NcLwWGhGE>fe|V9dDDTXL6_ijNN<E;f#HCnkuz@60;|DkLL-cRF7XkiPOv2;CuEkT$Uff&P%v%GaR@j!r>8MOZfpwMs^V8mw-5Wu*U^kO!}oHT(N>Ux4(-@=o_UG*sZ1blzR0F;FX2ezb^Ob4f+O(Ybs@*e*gms?HUP2IxE=WJZpO&E2&fxx6J?{!!kVY9M+yTg)B7H9!4zdbVITk;Qi}?(<Q>9a?4&n=v5clbngFu(+9~tWW5N%y>+Zsk4t}iFyY=;QY|;D_yy1!x?}r<_!|65;@|5M14Z+U^mXFb&n^p||m_?7H4AEa<sz2kzu*j%yCSnU(CL|mX2B8vYy=6GEABjOr`{WnT)g8;I+W6w#aD?5CXnfEts?4Yh8gHDT?7x;__k>os4=BuM`$y={0>}Ycp)U!FGPTuA9XQtXcJ<`56Jv!kQu+NzWe1XZMp@EkewyTHZmtkA6$Zrh4%z+~;87+^+M^4aoiOG_azOxvc<_dqdtYSDu%yDgnkjd(kl}p#b6vB5GwSO`4<Ar+6D1OpE7|Xg-#Kc1`1{Y!v;aLWv_IufZBChX?rSCoKmuO$t?G)A_~Z*ErJ{6skq(YP@Hx0gJ~QY&_XSWti;V@#P*c`){I?1d4_2g*`QZYT$d3ViH0uHgnPFjJ9*O1)%!Pikm30(!CbcL}1JBfn%ui}j`GmIuXx;ljz{5~4z&=y^6@VlWtx+H<8xRjBHhncU-~r)%ce}cExc^LOL15|FGRF*0&~VGQzqn_dTb|6K8J#Rw26`%qw9u;GIfh6)#zBG~4DNL)30Rq&fn;_}_H$LAg@OUleGq|MIjpi{o!Fc&Og#V=-BcX_ogB?Plhj9M+DvDX$O4-(?UsfA9wGhzU;V!lKmbqxRRHXgS(jtCT>tnHMrLnsX6=_Qy=9!=(S54+>;LEEjvTi?dVfz=-;FFg^5ppPp~HV?=II}&<O#c(Veh`fmK`951VbBr=$%E&Fp8e&;i4`Ve}2m{g$j|8OG^SRSg4Fb(f~0Q@ANpm_?V;c=sjqGFQ8I!Tyk+}Q|e@mhi+cx7i~gc31Ry#oING$KMayL!u^HrFv9gHDwLPnXis(7-aK%k@EijtQRu@WIt5m@!B&7x#~|oxlS3&LSQ+3L4?{zl-dnaJyP#+pm<gcgyL9+FRb3b4m@q&R%u9tNopk{lfv^#{7p&U`7YQMtiEx0&Wgf?aGL1SV>3bYIbgW^OJEyZk-%rE1J>`2(7(bq=x^k|z{BM=rtt#iUZ1;Tr)m8POGDBU@CxVoyGR>4pQYs7wQXzyPQIZ2W4l~ARau0HNGzn8AL_*9Fhln9XBoGNC5D}3eBS})|?a8Dld8g@krM^^ID^Q%Jh1_A}=-%S-V6L3F+d2nzO%%Ys(~(NeX{{_6lcI7Cq8PA`7fIcSw8?-TDnt{AJKB)c$cSEa6RAEMTu%Ri&~V#DnalJ~Y9Go@iz>(e7)T@WXLNH#8O!;GZ)xW;{Q8dsTV9Cc`+SdZ?k6YebtmdpOBoUjt5pQdx1#FBp$dFJDl*$O^VxI-w9~7%zX!-jv0rVpMX2a@l)JH&ua#0+lD_s?cYBY^g$m(_NU@RTIYK_oa0t$kj^8wvWedJ9(t0{fVTiDXUHg`<;M@#V)8F=Bmnr1gbJ$?K-{D}C7{N$Q<6stT8x^nCOfVQ&)k3A}QMnVvEd@LaT_XUcd1l2(bl*jrnNOX%GhAn|&xiRJaY%3+@W7|c)ggs}4xxV~D*oCymQ?#P10?+wbtW8i)};c`!aA<^(N6t`<f1UjDy5vPU=_3%3bYqJqP?UWPb7in_@9B$Hb$bdd^$3*SJC|2xrq=TM}rOLJgSxOkzg#20U4Bh7*cD(_OPE2{+dlQVqRiKPDUimIp;|Wmd-0b>9l&GkZzhN2|bk!E<X>t=ZcBI2I1ju5rm;$R)J`jME1kO8yCPBiO(Tz9`V@C1KK@imBU;x^D2tIc|})6Q+CYBDl*A&k`VE+WD@hfT>el{3q&jkIU7s`srEb-fN6iMC{d)}^8igG;Qo**r?JIS3J7@%J8RVB!E|vQ*F{7Dx=}=cDahI5mbIwtd2kKj!^VI%OBA%Sgp&ot@LGmxK6S<$wz0~Y&PZt(pS+{s3(>j<%(ZFWc|$NU6mqYpklcUqQ~*JN@zd^@Nqrp7Es6?&UguybMzhJ6fe3Il7y(CoR)MCv8H>HyG0CNA&NgtbIU-&sIer52!oWVkPZA@;3}Us&ukjuo{H*4n^i-kd;1iN;HF^~6n$uuiQ<oWwt&nlSc5?M9bU1}Ebi)v%TL8HPC)_Q>!B+g{a>?aaMKgC?`6t2+RA)aEK~-QMwd^#$PWz#7C0q_8@VR|%0UQcp9}1XM3UMlt1*<T~%eCP!BIP!#?`(v)P5?ZQ{{eP}JyM+tr74uS2hL8%l6YAtN`VzF3n4Swj1I_fvoIku^&HIL;GkM1Y|8Gz<e~X1=*RS6$=v~xIp6eG{Lk(1x5r88+)CiJMyzt3(FJ-;Atv)$n7-P{2tGXh{lh^LC)G2nzQ@b06{Ox^fMj;mVedD~lc9`tUg^bt5$!j06s2-PVUFeRBWw}p1RPBWHxvSqkGr2PMDWbE2;qmuH8I(Et-SsFGFbpy-K*gv<FzR8FWnh>!5rhA%r6g1F<X}TcjXBNfU4bx0?H#|gN)7%k?6b)2Jgy{fDM0^$u=P4YtZwJI5mh#{@gJ5*ZPS~1y|)|K+}5qC9D{nVT^@<)yx;jo^sBv0O+$3`zYkQ3Ovhrffh_cC7or#VI*hb1*@@|!Fg#B8f8G33k0W6fJV_<jeXzizp83eV9f%Ma3eL9b<RY^Imy5FdqysQKB1g|9XDCebh$ZCU}b^ud|#<hxgkyI(43-bksygDvUO|PonUutn!jQYVX%jE5#o%R$0-^l4+gAY$}&|Jeo!{g2DZFG&mubah7_b1P;|;U_y2!_z9ME$N9!xCf-A%bNSOt}Gn;o%gr(3dy8=x1#sQ+=%2^B>nB+(HZ!3akI3QXrct4jaE+{3+y9;Pr=pw|7U5KQfF#sEFa<bAJ&&)^@HJT#t+RYNHpz7^ITR?(t6>F|qg4lusYed+jV3vu>M=n!$fvY%SHhtO;XJJz9K?1<D$~vqcDkr%c(=5#-Gh8mjRb+t`uL##FYM4@BmPeg)*a7Xkv`FLKVID1Z`Ij~(DzKp2g-_y}DIjuRffh#GKf;i6i?|*~-@pMt94K4~Kx`T@Um}e`kNw;<&haE}Lo3DwR!LZ(b3twcUsv<T<z&WmO^y!l3rqpeh`7{G+0)k%W`Q?m`dBKR=!&BxugHKmz`utSvBJCt=8F70%P%%GL$m^e%0OY<$puuR>Yf}>38fndM0WtTsDLQI(98p}&rI*0mqJx1-8b-W*P?!XD7Nw&OCk}n*>PzeilQhQ!F4lv0D1s$09gon7KR}B=_1X+u<*J-mzong2XxM-b7az^k>aOzoR6jvhTD{yZ@qUk*gC|p>(UX8gdsgoJ2iVl(l_p$gRV)MLq^|^fc@Yu0RZ=<&DNmEg%TYC!m6lAZ=B8u5+XrY!R?aqr9=2RYvh?I<Is>bXdQi-e*v@N7$)gUW7nc{t$${bES5Me70bH}BPvpyH3V(M0e+Z8bQAq)Jf5x7(PD&bn$gTnmf5C6meFQ6H>BCL@bk?DdR#(xB!B5W7Cv!J3p}FeNDSoLn23SC@B1{y13rkv68G_gpkD~mEt^af+&;n%>^|KlWhU$bn5x%WcET2>?mxi)l<#C!)aSPZ{6dixzd*KcZS^%jgY;Z|j2AprmsU2a+B(M6`{db15vCNj(^msqJ+)5{CUOO}T1`}S9p6Y=YyBfc@dgSc7wR2&j#(^RF0re7h*IPtv|oOCg$G4%@wHhcmSgMAf1e-{#VH2l$Rcf7wBsNyr^+u1(|Iw?m8_Y{@&ZrQl0-?)7<$)_u->4P^*nE~*MI-sJE{^_ZtsTnwh{o8DdlNc+-GQwPFhms$cB41*V7(yt*u<;=VTwQFD~|`*6sXc|NN`!y%a^ig(#>qD~mQsp+;*HF%TdklgEP+aVQ!@U~10?Loou9Y!nhhLJ&nfM-XvjM1({F8BvfVNrnT8sFc3L5W!*;cf=O@B_E6gd~p=)HmdbT5;>h9W))j;6th0TlJcOkGxC_FU6UsQ8thA~oxHQQ?!yy-nA&OgKR&(d#eZ(*RbH|lh5``QqaEG79>)l{N{;_+*}DWmaw4Wyb;x;}=zu?Ho~NNR#7w@2YTFn=E8!mXD*>5zUXUthX$3<<K`-7+iA6Hd;CCpxq<B)cZno1ldbiVU`m6@{7+}Koyk)Uq$9K|(ty~i&X@%-wTOH)%^D)}nZ|8SSye@fFenx`jHOJhyOxd><eMTMb3lMxI2-{P30ET3le0rEqg<G{k2(2Ag6?CAGW6!*3YZFo+#=ZS%GSPBG&c8k4;+6LS0DdAZYI>o32K>0@Q(O^U3BiQW1~jFXAchAiU~JQO4k)TjVmV?YScbMmOh2g!sQ(GjSrZT)A>Zt0FL^eBS2Kzc+GRCii|Y^d9npX=v>Rf!ex(VZ;5{Ye+(5(we)K{kN*4W?MwphFvMdo-u883(@J`zjS(BJ=H2j^qep_4%Q1uA_w;rpx0d+?76hnL#C?3EMI((O1^O7Kav<XGN=43*NqUZAPAlLn0KeVBU0SK*7Y^EFezXrW?!dn7FQ=-#&VDFKWy~s}HU!#zZI|3S-cLhX)<#XZzg}P(o)zKnPIyCA)jgNCXzGSo)1C*e1ZX-yMI|H9^|0}>JXdv!KDMTTi`=Jx+ek$huwDaWgN5wN6_&jR;qz(z|N1O(~HKn0-7#>6@dW6jBms1rCFsMsRqO+2gz=6Qimo|bQ0eDXFwHAot2UAt#i4uzTwCGGYz;LUZm_QkF1!MJG{_~2FEvFi|qW=lAK_c{wN4dT@<>4MC)Aa{PUV~;9;~qa1+Ihww&^1wESiJ0n>N_Wf>0c}SiSa#@Sh!G+Kn5}prQJ#b;>x2z-FPi_WimTeP2$xq!;YM8^kJYYlqzHusImp=shO{3_Jc4H04u1a`DAiv?ijwN*ea*N@EWbkj5>J_BH*2IvI>apN(*{oHNsY@u2i8)=}<XQg4~LICVF4DT5=+jV#3cOy<UAUHVoF0ZbzJ`HJ9d`SVFx&t|3}+#7vD^`yzyhICnJ&h1#`8?1Jk|hl=m{h@%Y(yJ#?TED&bW(mLus<U=8u(mHvF>LV`?BPT98oN*mx3?-_*Mx6nEQw9}I9p+m*3S|tKnIUL)wQEufDArKKuEgTh^ysGvwQ?jYl-6r;j!7I%vQ1??-q9J*WrN2icY2v$!`-WVGc!{t8@9m3=Uf-?`rs@R6Rp{Q8u!#<ROnD_i=(Kp+AThvR^se1F^Kq4FoX!>u#_#qpT15$IB0@X{F<#<3QCU-UP03(7~F}i2Rd}Dp&$UBOcYVjpg#Bp%F+2be<xlKX`$JDGEHp!XKz4AlfsT>voxAbCW5<3Sq;|6c7Fr#5{_EZ1rz})1UW^ML`f3iql=3QpX9(>Z8)$kL?W7I@bHF+N@HjjksNA}ur?j}aD$2mJEKf)l3(Kxv{JC?AvyTF#f^L_UV?8(uBQN96iifTi-~GV3;Pn^R3vs9#(Gu;X*H+@F8qh01vkETOvz885=iW+l=2e<8Dwsy(9tHd9N=zc#6VC{f{FgfkuNn2u-g!(t|BusPAn0s5DTPz^<sjWKk;`ulQ%pNxXBY-Qma}Lo6du|W)*v&=sIFCh|KmMiy$Oj^sXkn-+oQUoj~Fj6MfhvGF2i-OR=*;l>ajsO_lmHU$xeP8pGGg_P_2TX&q?&OLg$P&?--^KSSn_p!V&?JTV0#WI{V^L-hKMRwZ!dIls`Ko=%jWge-e%x#KwK7#&z?Qa;<9#_%sgDAdi7VM(LC&KRYmq5s3=!m-vclkHKm!ncEXcVep=Y}&};Zp(L7Zq%_3bJkFArIuI{J5BrA$!KQ#ck#hcOf{xj-p_<TQJp7?4COq*{ubegnSjzwmN^CcV(9C!xMqLmJsrI>^aVnUHQ2t`%igob^juO#Jw3s(lSQE)?=Q|kg_@(#?)oe{W4QXc-C+&pD867DVdVO9ike?<Hapa2`OrloWE?T_a2;e!GS9uo>!Fb}q|lmFDjY5Xi~(Uj87zCnGsKAt#Gm^`jT377I7ojd0*5E;s-J$B<T;HS*kMD?Qm&jYgaph;jv7f02S!CyLYbH{jVa#x?2m-LE+x)Aa|ShHZTo*00=B!d>I*lUG=Lui`^pW=b=I!J9kxb0sLGrh9ibTb(t?!>I<<-l;Zc=qyOk7_hM|nRXi^=w_^;?kxG#1zmBWv=`z@cTI+W&DgO!QLW}4#{`|pL9e4-YHH05y)3j9QP(o~?YGk0euoLwwRaaV7Tzmm=TXQn?B;aIt=5<}E<(yB{q9#QrdWBVBd1UUN3<ClXpL|C%NZ^p_Je%v`UaNzLbghLTA=53A;RNSaAKwNZr&b3AZ8%P)@vc?2k8hl~#kF4ZE-2&F0oX4%K+^+#}e9X0P_^b}gf(A~5h{{P@8wTDZzIa|%)keAnz(<h{Mkfj3=LgGDo+s2g_rmwaX}*ZgNB4$~u_?Kv8ZUs5|Lg5iGL6jv>Ep=3q=s3|=RIWhu^>sykJ7ewE%PM$0+k4LKFFOcxAp??z84JACPhPHb{YoW?f?i5GtAUSGHuPg0&P9%A?2@=vm2wkl2@Ed2K;u7Hh7`5hTy<yFyR7{E&gOS;Sxj)RUa(dOC2-t(<}*3?zu4NJcSQ=eppk7JI%mzqV><+G+Yxyo#OT4X<I>>3{9zWA-XV#Cbm-|>$|;c=Z6>uQ%7%g##?g%sHUz^fx`a7xpj6_LR^-rzJK~x%@4@Nu&*;#BO`$S?6mA;_I%UvE!7B=d&Db5&z(EHS$P@u+8&0uzXhRPuYsBu^djp_1j@hs!6c>ci0<4m^NsU1yDwi(G#i60^ujdW0a$R1<sh`LG$-ZFn`*YpCSsxCF)Iwk0f|XNbK88cSpfJD(tToAb*q3b0I=5c9b6AAXgnF5+Zj_gu~5Nie4#FG6p~L2I=zq9N@H96e*8Xh)Dks1zb{B4>rw1kY;8mvsg)&i2_BfHm_RlU*B=yB8p2<1@dc<MH$F5Cyy%ESc-iUB(w$W@f<0Go|Mc?}oNIzNVr*`Q6SEw$$n6#~XD`%%c9sVN4UQ?^5wll6V`Mmlmhs5zD>#m!e8Moe%3KSy&kmbnWs&I~0N*W)WxsdSh>@pf#epZ8NJ*dWOAIjeurYpt){1`+p}TTCx5cVxwI%HS2|58j+7hu)bNOf}vm7N=w#>^Eu+9X3?julAyZn(;QNDXjV2-wyBD~A@fvzd(6rzcI=*S4{{rO?bJm-hQv>Jh=NMd26oReKRmRKIob5i=k+}Q|yA5K-gWP7b+$=rmc5`{l(yHPGMZCcC+?T`z9WJVZ9k235^I?D|hzC{@&!QH?5dV_Tv3p;qiK?6xqbDLqNX4(BIgZKyWrf~1b=Hn|v;^BH?(WiyP;&@RAQvq0t{qGkDo;ha7ZH(OmlwBS@Qx$AC`hxD$h<Wt9+{~gS=-Uu_WVadp%Y4cWYo75=6Ou^@r_7Xq;?0bS^L#j1Q38b|IPMJpkly0Kr4gcI;qs=JG#}iYO6J`CTOrjqrabNzYwq!X_q%?fO2~WjkVx~8OPQLr8^p0sIPDE=e-X0y>jW_2?eiDPjK8K0JZkU4s-RN@8H%)}FmBp1dqkw~a|e8qn$kSLVjb%L0lD?<DO=dnfSjPd%FJr2Si(FH`s^aRRk?WOjc^bSy+xip_~dB!eL2TqFD{myj!jR~v>N)@o-SN4(Y(s{feEx`6iZDrYCM65lOXt@F|vz)Q>~*z_ayn{@W;#HR^!6TS$mT)?e^MM)k8MOd2Ke{>RRUPO-@d3>^a@V=0k9E0_Vt$chJi^OjzTl6!F2k0VXtjhy~$WcN<{;X}eDYVTu&~(+t*8*1W5fL*eYAya}$?Px+US=i$2sLyUM;K>GuTWdF1Ko_n=iHqYMD$NEE4l&jwI-$i&&v!ln{*c8<ciA(AQtinE1kIl<ITwPL$A@C9>Mxr0h47e|bl&}zT$1B+cId+|!IbIcMhgy0+s-DH!JdTPb>(ew4=*-R`-c2Y6f@(vXA=TLpCFo$+QNvi(`}Wq|`M13iemroz)yG0)JPo9!*$@bhi;yc@G%YZ(-61fK*{t&4CM7+9USco}7I^C~Dez6HZSI!mbbcTvE~`KspM!5#^$ttY)C2)!(gEtWh#o4?QY8li&2RCP^q|rfFruncRox-2xJ5Q4B_+A_5=qE<j{~moV({V#0to`Y0jdET5*1n@L7@|yKOs?o*Ry7fOyLxZLPLThKAuEv>g2HiUfN7e-nsa}(3ib>MSt)2F%Y(kuC9%mN|Ef}L9UaN9g@iAQ{2E{=Y{%+iHWUL(XI64dB|uRpR3hLTXmEuU{O(ljf%|KFNLahS|D4jSPUaXB}3&dDM1)$yHsja2&G~sw#jZ*6O)i;64KFeA!oq3rZt%4hq|rKgGTzQxWW~o1Fft)W*Q6^5s?-E?M`l^rrMmN;QeP6CJM`?494OCgv&;TD)glZA<=APL>6)+%D86ak|}6KDNxRFssa?Mwg)(CqkYgPJqsai-n_!RZ16sn{wn9jWprf>p~xWsanUqK!$Sd81JZGDQu@W%2&AO6CZ(i2DJ=yhB5mO4aMHA0k@9d(Fws?LoHVUrfRLmJB?C3gN&rD|I4g3R%eIO@4%Il01hP<}LI;%55oNUNI0uWRH5eBQDx-@ODNr4%xs*VZ0Jw06p$xQ>fZ+m!F>*ODu}igGTCQcS=Hk|^rWOzGK_;OB4G<ozbeKzowos>GpsgV1R{C#l`n9NMGRIh0TBborO}fYn1rRP2q+}{6QIg8M{!|eLO{L%|X<7~gfxlR4B74<Dyj(E3mj*(CM{{CeRb7G-1Ao%R6xThjZuj--RLf{IhU!iv^Fe_$ixx~aI8C9^Nzw<9oXU=It<>#B?em0;J-#!;=2u^2Pt9J+t5uyN*2xt9CUfS2*<ySB@tHGCRLpk8p31QsFApo0t(6K<or*pl>`yC*yU8`e)%9#O$<(^5b()2C8(q%9NP(b{y3MGmB{~*~#z^Z@Lg>S}Z`~5agLmZ4M%8Yn6BQClL1^Y;>*wlDR%ffpiSZs)DO2n_u~F4ee;@VP?&@Bc-j(rcqrgnxq`T3T6{@;^{A5jqf9@*$dk_rPg1EK1tk~KWekOhX|6{gT;})7qXFthOrR39<-_2`P=B7Wh1m&eNIKo3eqs)ry{^}0o91_iBAd3y-G<-b&tswR$8fmwJS>i5R+MDoMaoMvXD<`6Y&jJS}x+0(2MEaRxO5Js=(4(btxnt#U>8jjpOQmCFm8L2;+{CUp>V3#b$++*<Wg}i(Ikq^$BNJnFh?r@$UsI!kG}E(+oTjCuUCV)hlyE3n16Ho&T1yZK<-}3PaTI_H4dqT6fJDO9sn)c#mQd8LwzNhBb1EU1If{-4jSDH(`uqA&UC&3-g^DvTo9UZBop~x;)|f~kF_AEn?Jw6=)MvSIiMc<kl7}^H|NLF)V!EcM?Brui8Fn-yN(XbMY^hZZ3B{l*l|3gg5iPnI<Ht^_>RUyJs?G49xqUMkL*!n`v_F;C`?Ir`n>jPZs>8~e{3ULs@O8V-+P?e#@0qR0*mdQnzT!70Uil}-$?4k{cecwNlR7Gl@DKByfx*j<?aMq{<@SA1<pbHX)@R&4vCG-6#N}R@dOhPVYyO$?kf{@jDyB1K2w_01)uYfcl_}<g;Xn+r>je^$+sjK&uW0sN%~BhcSC=-ghBY;-d0_r)F=x7PDJYYHfk}Ot&&$p9y}OkuKHFrw+Uf3&+RYX!_bXH8EH#sTJj#gA79V+~ZMMGX%ln*}nw@#;DodaZwkaPI6YcGHrmWjnZsM*=PTmL)2hv?n>q^AMh`zqPbmUJ|+a@$J%?ij^xg#q)py7Tb%>#q=+J#CPS1QJIWff_sayCQClekhIkMQvGKS@E!B%|7;D_1{IKNImk6ETmbahKxaqT(eA3r!mFnQBp`D#&voNF+>@)n^m(j((9avE7;K^7h9^H``>Zh{+Z%_wizS>@Dxk%Ox8rC&|y5D_%-_Z&j+wv?@PQ8%3H+5F*ZDAW@(2uwev27hoC`t}Q$&P6GED*=jw_M??>crDY(R)p9INawaAS$kXM_kv)VG<~*J~=Tk(~Bm>hC9v)5Qn7uYS85$_g38wQLOuUFOa+G9L@4sLGXg4t*sPlmwQQ4#7is&0)19->)Nd-!a`GAn+6vt+34n;=e!hyJO+J{C!7dR2Rpf~_<w5H{xT^P8SnBYJKQ-Sh86EjrG1*Oh8$#_0p(UW;nFVjR(f|9^WCZny8;bt-k@w!>st7=sZ>TtOZ-l0QE-4>$z4o#F)2i2iLD18%PiU0w8bXt<(#o|S;Yzl5=wp+~u%?;8%3XPKu@2!orHiEk8KoS>K$UYTP`?GqW^f=DbQc4~?=^kiRZgjMgS&sw~#(^SCCdq~akz5)Hhr3H_F6{!+B<L?iBq@neBMQ)yb~P0dk(OC^3(A2m+cX}GjDQkHqc|K64+$L(o)HI0pXfOUv%z*X@pB=RE*A#9JV{SR&cm$etR@D8E+>E_kzgBX0Ff5~A%<X3+#Sm)O&U2G8X*(u*}0mVt)dY~1A;P28m8k$Mo3abLNYv}YXuFcaB1n1&cLZ+Qv0Ata#NSBLaQsn#LmQ(6j|r<f_5?W#(aK1f7MsJtIL;W{^GlTl%A**ma1Oc06OD902~|=N(2&lL?oy|I@bq;;tJBrjReK;EE-Zl9R!Uu2pB+M00>58009A2QWUuM4pXD1HN3Kf2)j5WMns!SH&nkKnuT-vhJcRnAF`_&h!M8N2`;6p{#DhY(F!9@%=Fd5<H|<l;P?f%^7veiaQ0|Z@E2(D8+z)G#E*K4%DQ?SM~@Ov1*KJ;r=#bZsd9|9fC+0JlInJ13nBL5uPnfYK-RL_b?tUfZbWG#GvN|~JYtl{7l2*V7>NP5kS?@QB43a@iZO=F><kzJ3K1_<A*uiM<y#1%4r=B0d6NGNa}FN0zay7Q&Rhu^YR-X#*14yD=^`vsC`dind6u4uz{!g^C7M_XR>JRDLA|gNVQBFBt3<)z*}Y1H@FAd19crcxxO`jRe0NzJ<kFbl6%rn?(V87%oM6S;t!=DK2vu29_i=>Oi4e5r$oK8S;=xX|g*>(Dh_22@oo7Ls@N1aP6snOTD4Z+aR49mVb1zyL%3A*-D|7`1j>PUUxHq48oFe?PURX_p$qH(hd+Fn+|8xf9+CZ`+o!f&rp9Oq#AcdDRYE=zN<-w_@qD%6oEx>NI&}kw=mR0_^DQodygS?1M(X6NQZ3e`J2MT13wwL6l6^2bJVQwvyJK(m~+5i}+Aq#2?jDiw&B(ISF<${?6WEF9hJqe4Ee8|-{m7&&!hr!piCu62y1pyK`&{M%c_LGv!9;`siray^`2+*uni=3aHdhJK6+saO(O8>Kxo2)>-*T>W+0(F&K+l}&AN8X-oTanN^iD`N@V8Qsu@<n}43CU4hlX3N@JYjbW-82J+FP~5?s4Ms8xZN--s~wZs!6H4~P@;UyEdl1(YVosdTofRJUUL}`OXMj~<RfF~$EJ{L<pt9+KlzqXj&jBInNx;iVilnU#tvaM7B`zvZwoX6$JrN;_8zy;N={S?g&*y92JSbBaYu5Wl}P0G;vrML=XLQArKwY=KpUaL?kgl^{BP2YyiNv3fVttfLf`Ee4^_oYuJ$Re<g`&EU=~zS#{t86_`4Ib@8Pum+SCvPKq~@Fk`+)2uu2-_@WY?3r3##(8DFLMUn&(-vPx;l+jt5xz}>1b^4B)_9nXrEl8|VjoSR6pV%!S+=!DOW%qI015-8}>YB!#q4@1U!Z3FUR=hd@CwU_VQU1?He2PP$!%t0*WXnLN2{hRP-lq;z>kYy2r5)`PhoBeQ`n$cnSnfo<IGddo1J=^j_``D?hF4ti48B4$hK`;3fUBpqFk74g}+IS@vJqo%!q*_qYWJ;^HzN58HqoTL9>t!KBtN-B?!2M)iRntbBM>x*Z0hB%Ej>ZbFi@X=ns?oXxPK4jZg~<R^L^Jx4C0KRWGB&DBmunReo><Q#<!Wv~j`htjN4WmSM~<g=G06rpMCH!C!$m2VsDO4yS(7DOd<j-VD-<S3Kk)ne_%%^<5a5WcE)@>i_u;8(Jb-}_J>(yejls;>%x{5Z2a4_x!qBQhO#<v^Wn%Var5e!9ciG{W0)*zS0z^3QkQ2;Fy2FAqwR(O)D`sI7^zsqj!o>MRl(4R?&Csc^JP{%0p7h!JtR|R|<O*>1Ty*5Mp0cr`o!%0Ip?zCBqFyV^t7%%^klK#E+|u8KMDb?}_KssAW!_m2l2pBxP<X9Fq(eKQDwuk@f`_buKbw0#BFBrZmekmVUp|B|rN5p^A;Jr|fHJB$JPRM2gT*FXREE?vGks{K4HzOEGt(#0Y*`0O`Es)H$=_@VA!oqYemIAGp8K?ml&yg3EOxBr{SiQ@Y5r!8S?4cdeS5@-aNyGhD)Grs4U{b>0W*6d{G4ckjSh=YZ&|beml=>J`4$l;#>+P}N<j*t!m-ApX&-B_GN^ZD2-2g&SkyS;dU=R|c0dWYx*DR`PvCR%TiN%}g3gbqD7>^Ol}h4EbjN6_-e17ub}o<TpF}F8^LsWC8RV1!iL;h7LhJ{P98gMO^L&P>nBgO&=*7zqGfc=;@M>l94wyPDDlrqwDr<nUV+d1)U`XI27q9A$dYkuc3toK#w3IrIMz@{YZQ8cgDpb^#Nj;!d4VqKKbpU~{;w@`PlITctBUH}~AaQ~sMKEYvDGna&W}&0reu!|p_)#JD5CoJ)J13(&6*rMOSo4f~<gorC>cwR;!QCy(H(N|5)E=dkU?Rh@Kqnpmd|B=Ohh|&-b-}*ykT&0*V?=RyQ!YP>G#5}!1I)X@e_=N|+dl3@g@}E(=;fsY_=HOd9KvyuPEli)=fI`Yw3b;ddB{(V@L6SOJyDX0^D-EC#9kOT$2k{SpmqdN<xKS{)=dIiTitU#dbE03wSCBVk&8hthciQ<(i)IU%Z)IHCI@DKJz(_ZHSNo7fiiBvSYjwZ;HEvyC;*P<r#m+Awwod@&7<i%WQ!)Q3nP0AiV$uos`5nYhV79|3w<QIg>48g$OzYWCU8>+WgN={p}lbs1o+4OgF?cyBuRW*I9A&t89>`voo1BVnxB3plMET2iF`KT2q6gFvlnOo{3DCBjq)4ewv(YO0Hj+WZMuP91mr0+l5d*mMnb#j_bphE)5uoh@sU#&3fU|(U)U5I7n70M03p~_&Gca|Z5GWajwGc@V^ccdnJ0PSFhxSieIKeu%V6FjtV&#S*8_fF+NkufUBp+<RRs^Kx-eLABMnq~j|?);hegIFAVO8^Te#&@+s3Z+a~xE}^1lu8u<|5DitylJ;K-;km*{zP5&**)q?lwvi6MYwh3_XvBX9;IJd;}YvlXwr$%XK&7R#bQVGQU)wiuwe%X;REnV-&eD(s737oU|WSo&F)#0}=ac6W5rBd}Q!GEv#s>ZA_Wr&ZK5I-|J|X$Ks}*J@yZpYIs|5sf6`j&zLBDi`?T%rwj6`(;bSEi3o6;P%mNt`&KJNTNFv$#6neFl!W^`|-GcSj9Hsxr13cJ7l~=<4vuaxQvjowh%m=3&+5_K!Y9(@4(LyGRhhF4L)!!NCm=C%QqXjfQ3%X5WB&%gazbfnIcuZ-aLWwz;B|dQ4Xp+4IkWZ3~_``JM-dJ_7y4nIV?*I8(we#;J09~Z`dU^{52?)Ytb!8o^jt6AF=vX)28YI{*-x5Nx?ARNPy1BkwMy)TK-y+D>zr|oNZBYd%e>mKJKvP>Q7G^Y-(gi<TYhm`29ROIfNr~3kx#46Z}8h)=hk!!AImig$}WFnP{n}*zM}5YPP0rmdqL2Z^?e(AEpT0*Aaa>)jE{!TdCdsr}G>(C#R*jt%7-yZ|W%wf1O9+hAwd^76Wi#jFcq*X$5i=!%ujwTlM90;(4VX)LIKzvlJdpC$8^c`Vb41fFYPi97G*OeL&@tW1C8GfMLAFttkWw{W*TPq6fX3hI$Sx3l=y#iW0LM?ia(~y5%AWqX-C+A75itZGS|^-)Fob<onS@q&M!z=@rG%3p*JAFa!KcXy>14g+Q$C_<+hBHt4{{)$uQ-ha{sGC~zCFqcLrYJC$J&MQgdP9xS*9iP|37mNM)O%(9Xai+2IvwQHvK7{jH85_>?U!!&2?eA{u)HnfEEC1N;`_e{HCUGk*<36#2V!Rifwc5{or=@H>8S&ym~59BY;FV+C%CmWwYp35#fhriZQcAUX>3DCGDBC2qMP2E<TiG9RwADYmlXZ{ifI>uQz;3rtNO<Xb%F;ehQC{QT7tn0%A8agA+<P3k#dorJ^U<|5`%n(|t89caIL-;)MV6V34-m5n<GaCSFG`M?ecr_#p#;k(V3vrtzw>HXplV-oQ-kV2-wG^<x>N)5sW1fwzUM4kQuUgd%OPtHrm^b`5yO*T>CUFt7!{D2z`tqxP#8oWrkP2xBPT1WV08nomJJW3mgX_Ec8b{e<DLgu)0%J-+2=o~~h=vEtp={8Qm@y)|<IMJtP__+TwL6?1u!TE(UWaQ07W@BeXt%t=a(p9(|0r0iJ<6PHxe=$QjJ&-RfuBnLpO%x422h+&(pTUxE}m+}@RgWFMP5-0sO4Fv_l|+J7r5qpqCBy$^auXj@eCgQMUm1t)^$eFOdaq|>U!t=Of)38q!y*P@n|yiCutO=6-rsrVxW2n6+L>Un|BZ%VeU+B`VU`dyTsEU)r)ccO6gJ`o0)~IVIXoO3Z{v>PRJ(m)sPcyPUcJgl-@)RdHS$2#yFCe=S%IzZd>cHU$$}0)Rv|g_9AY%`#dCWxi5)Nsf43Kqk@(0Cw7&pUu-}?tR9C3ArN5obC9TQIwU;}=LGfZet-29aZu7%5vioOD>4et*Dqa=a<p4c2hGu1j{@`6?NFb16iTg6!8BaIY`??G2SpsH(!?hWHitz#ceXQKW<UI8fEuD(l~Ncjvk%IUt6y%f6%_^7kKRPW)}8>YR28z3mBc6(ZgSM@)J|6`^Z=lwLP1@N64^B@<6TSLv%+_-PiCyAS8Tz5W<dfkquxRavVAY>?JpZHFMNLR^-=J<s{X_1Lye1KhGh}--JtLX;}nEep$mFg_O3X?b78cfs1n3!TzFW!E%OhpL<aS+4J;(QWewvD7Mu~n0>TxJ2r7U^i5yw3^I8h~o%LS82!u&5Q2hl6vcC}3RXUz6%vNgAc<J^8kwX#DhB}6RKnV6%wBPC*Z0UJ?yy6nYGgit^+@XF^)s7a5-gP}8uLE#x#RgEY7yuFy;H&4ib&T*pdYSnX4{H?~qKUNc+XW-l`efYxwo`YbvY)WoY#yX&4HUaB)aN5zSeQ;N;kvDZ5yV2lNuW%WHD0i<x8wQHf$hB^S~5|x^0I&QkivZI=U|k0UWmohqHqV(oqyGN{H=y-P4yfaihdP}Ol9RL)w3>iME%(PkI5+}umu@kPX&wqmkX^89jQ1JJe3rf;nU-cYIDi!<M{lR&Vdkr=NW~BN7InIHcHYUKoyjHf{Q6^2m%<SB@SINqxs3YY1f|W8_b%?Goa9?bCx28HcxVTA?tFON_>stO1=wq9ltlY{-Ho}9w=}>ni#kWiLgD+KuL(g^@XrrvZg01&)&FUB9)MnEZz?Wa)_p{Q1n0U1<=L18G<<kf?AEx%r$45APtP{s<EEa#sLE{wuusW2z^?|ptRUbjT@+dgkT$CvZ04<ln9MmxzHh;15L0%y!Xamp=zE!4Tj{Ul!(-Af<1(|D;>MQ9Q&n7TbxzWZo8-yUKwY~n$5jip_iop?cBIlZYbh8sUB5dTPzC!a3o$-r0On|A~-Yk97L|HGC&tzH4b;0d?GY+{xsOh=Pf()hK1ljHN+BVsxC<p1)&YIg24bAq6|hVLAxm6s3~_9rJ;7?7P_&qnP2u;isPtc$f6J9yX*(~7%=6P1o9NovA(#_dR4xk9lMosqP^`*DyL~X8vD|-uW1Ekkk05senL0TDCvyqCx6Q!gUExi`&{RSknP2<l@lA>w=wfVtkJ$6&&GWOBRR_HD`(DPxW~;Cs$gNQ8lb)*2KXwqQ80%5YQMeD2cwrO@X8S;{bsKFfB3h}yyq=n99}T4pNk13Xxg}KK{nBvMW=jZduK@7s+HV7I`dV)vdkLt53-Jj-}5bEE$-!XFy1jZV;$u>6>?K~jY(%42OAQ?s6=TSPC{=YEOw#76z0cJxCJu=6PDi3O)JVMa$`fn$+XDRU3dD59ab=4QAFFGOr~3le0a@9Eaijq#c*=7#C3d0Z0w|udb3)TLsA}$SuDT?tT#l>%si-J65B0b1x!q&WFO7L%7BE4X<DmyTa_{ro!*w1Ef%JP0H%e!{fkHEx9c+(vBn%v2FT6$ex7zzT{uF10=yf6%eyu)-NkC8#GsGZu_!0QV*gPSZyTQ?*LkN@bF)^ou)$_8=>q2~-pog<<FjAGy@wd~aI+XyCc~tRy-qnnQe7k7KJKVN#sc*9bs_PP&&_gHC^AJ<Kal+AW_!A%p*da11`id_bl!(>alQ!KLTl5%tKQ>X;wvK&+sG7<><%t>2LAi2>{)gU4T$f<PBk-K)>&0M^>{u|Wbd&r6Qp3zd<k`1B{u3~2b}PgE)lj2#$OZhVO-zovFkJBqAt$iZ|^=gIeTuXtm`teoQ{QCC-uq&^-$0EwMi6NYrb|8tC4ycNmA9CM<eMms6FvhxK%~LqnCEPWe+d!qP7L7KPZ6E(jOvBY@$v;Larz<co5to$k5n>Rthfo5bGzB<v0gI<I7-=>Xw|WfPU2qVAHWpx{Qo2(9P-;K?`-h?l{->+xW;wrs4%tE;!VfpfAMun#iKP_)>-L2VARPF(1Mm|C4W;(1BZ_JQ&g`n)8*Pyp{HLZ`J09)>z5HCjR?a!#UPKV{N8O6qNyp9UpQbHPd?cVRFqMg?JKnrAXXSm+*jB<HTsylQOYY>1gm$Ei-B_$6R%4i9x_K8~22}Z1mr^sDekZdYEnr@Rc)M7hptl(`97ItY(kXhAJ5ftA$$-3w^>UY8jZL1kcPhm9<A-GWcjlgU`2|j&dqqx_*aHb{7s#+V;#J4wt-Nszg~QiBRZ6zFP#^HydMk^=x$B%i1XR1y!_6eU0q{5Bo6c)_mGgLFo;$#cpeHK!6srS?39{+XM>g44MfUb4tlvp4oAVmZqox4w+^2^15lp#7UqU6s$JG+*a$HU#UBYytA_)l=58$4evzQg2fQ>ncF{8G|tTwhjk52a>xQ+3>s>{ROc5cWuFE{@M}`op<28(o?D|#SK1^ATb5OAf~)Q4lQ0fZbf|X_s?gAm{PCu#fkGZTxev}VOVtF0u^3#f0Y2SFZ7ewe5JxFh#)1Ouwe_{c!Xv5oIO=>CvdK<?VfV^$G86EMwRnl~TTeQoP(6EcJtT#TA`b`K@}Cc$$*?RC40{~^M8Q3{pD#>^O#^m4z_>Ew-Vi@X(M$dtmS0=bOa%vBgSI=JWauN0@Hk}qpqjY<7t1g4^YY(px7=sp#3`bdA6ir=(C?qQrl6QRoxDoWwQE)x@nFO>1BU<@!V6jEh)69z2t2?57>kX;d--C_Ur8fC98A#g1@8M17LBO=n?V>S3q@^Vmz2DIUFmr_m05tNIsNd`E0EDKOo$Tk55?{2rdRYG9=c40$oeTSyUzD(%m3@OsHbrgnM;xZ_KOug&P!;>>C3#d^(;q>@+cp|i*&U|6KgGk0DNlQCsP|GFv#sM`#Hka{_tTq-(Q0oCr?7z7y@ycTYEb&Z*kV{gkRulD+2!17@y13P@vM?-uKu#U(051c_*)Db&}#~vWsdo@Ts(!jc!F^#pMN!Z0kJ3;%*B9Fe;oCk?}0sInKaG=~0ppi5seMlTnX&TuctQdfHlsMx;zT`Sx50caVur8Jc_8ga8@1V2xKs(7nwm@?;7b$t>YPMR|y<oxszTT5tC)^7S}|VbVm)`*$cMBNobQ&kVXqCP;>=P5-UQt;@OLXsu`Ccb*St6I1G~MU-Lg5{%Ozi!KXi5G&~`D=>Zaf$&7nWf4_|KtXo=wF@Iz*2ZNZPsFKDO>Yo!XgtKsaV%rr@~{*vOi%{1(NIWZnQ6sZ>Xnfajk#D+QHwQ1Cl`yB8luQ@W$%l8AdZ#<txAj;ScgOhU^;kD8wGJU{^97uq@(LBXc9oFTW3Z{?Dh6>F7B=Y3P7j#eLgIzue+IDg9){@f3Y@>YYeiR1yKoS{Fp&{Hv-^M@)x)C+KFL*Sc^}^B?$1l#-jJZzDS4FGMBPjuxeF@DH51ejE6Mhy7!>bqs=qc??eP5DU4kaWu^%|79}KZ@I3@d=m5B|IYasD51gSjwbj3P&Df8upa=1bDWD2kY6t-E4}|YSgsUfEMWjWa^u`vHwVxATTY`6Tdeyo4KS+;j_{K`6xje@I$Mpl#UpL<*X73uX;VI4LKq4n+A_*S$Nk6;?Oek1XWO1xOBgoG8)RN;BOLaqSa^L=_Nyzcgv?g};_1=(w45BI;Vr}y`?;xl?X*zF*H6g#kO&?C(=KF#fm{q*2cs*tiup`M~^H|A?2P0ISI&yv!FIiXz)dq7=DrV-0zE^sZ54j#lo1*lPXx&qbPo_t7$<%M8q371#25$KjqrlqznIFrTcfFK(nC_74jK>Pj!dGLtB3ghbja-e4v;?dK5hngt(>lzGveT>UE`ic=eaN2v-bLK7MGnPOieFhty?lJln3uA`8?O=YXI9*dE<WjF$6_uF7u5!%)abQV&cOsB&m!js>A8F4b*1k#j2LP;4^CT(+AD=vyj^SaqFwZxNT>6w9QdWHpL}r!n<FP8*n1~?woxw3Um9r*L36^YsQNz9^fL0B6RE7d!O4%o-3OlV+2}IAsf{;k1}+_%Uw%Ho{9a3Mw|T3oh;+jk`gnod-fYK35}+DB=@ndTqs~LBQGph2Z453ZwQhlMC9|d9CFPC9C)|Q|YpI$HNq>1YoW-UB03lpVKpM=$nXZi}AXJJi%59@|tsC}vCZ~>3Gs@Xs(*O?Q&S`K?EH49QHSgc`&7I9G8SS4R4+?eeXNdH49q>X4P7jZVFr7plZ9~mRK_t9HfH(cw3&4(LT7JlNy0c4PTknE$UwhVD%|ofRkXZ+wTecu8DO#1Ls??9-m{xExbvA>G2pHISa|%Nq{Auj*&UPTiOa-D=MweDW_1UdOzl=44(<+$>p58%UA|6uwXyv34&gq9fXzs^YRwEla@}FrB$Qpe<w1fTD4FJm%B?jZ1_l#Amslply3;EV16tYIP#lD}(V-oroD`lxNI!RNnFP#)1#Ndn)#fa=fDJ^SURbQ$iR0k(nU68>rA3WMbJehAeFgMZAbqd~8>P)e3lNRz;<aUZkB{vQQe?~^QpeB@S_tBCZNbw{{p@^x*CU~W60kfpKAepp7vTDbTNmYn*&YL0h$($W&q{PcSzYku}owH_mmxC!wv_p@wn~^b3t=ZHRt?qq@pqAcK?7?u3iW@r46gX=Ot;XO*ynccIiu;NQ#nP7zs3Bk$pHdm>1{)ia7u59eRK8j61*}9%CzE+x?|*)9sU&Hp5LQ9ely%JQvF_&cZh-bY#i4x8^-hDdjhCJYjbm{iA|-}NtSepeVW`G@oTxV{zH&=3PNuA#lElbV{P2*2vzMR-B|F8BSn3O`L8Dd)PqSc#Gq6vFPNY%*Aly{b9T3_SJmaVd*voTe6v+B63*bHC)Y!D1tsq+k^%oSkTv|bb)U3y=f0M)5O3y-sLq0_WrZuWXqV*rEcsC!#sc6_%he54keVA<s86a}RPzAz-8gL@M8HhSW^C1^tkV*4<ox*Hn!#J}o!2b@GYQ|u25bpi8I6ESUTS&pJ%cotQIXUbu?=#N!K|*SSC=0d$dZv4k>?3|H2^~fsP2nvdtZ|YjAzkSaP;h@?odN*Ci~<qtT$VWh#aYrCL7UGAZJ>I^VRuGbE5lZ}Wx%GTA;W@aT7XKbK63}h)R1(q&N>h`aYEs;-xE(bglO%Yg%QNgPbH7Wga^(JGbH@QH)cfr^{8cc_J2_ZhyYU1&0F0M5#Cfdqbwh?Z|c2grB42$82UF=En6W?w@kJObmm6SM8a&zIwek@%9B{owMbAzFjh`pTT7tG-qiYW_k$S_lyec)x@N#Pidee?LM=v7Nek|bFur6xg(`i`d7Z4JsR!}-G}$w1b7OnRS>``pF5ZgAoMyzs9%Y>oo3t8U7GIKtA&<{JVNH5~vOHs}X@&NpSxLCwQ2)|-c*KW73Bs`B7VdXl%pZTQOiyp;Qa`nnwUZ)@Ba#_nMk&jGzR=9z!S~{_DaI2?K-!SOs|1ZoZUJu1mPWi8(k~<3_c*FO?HKT7rWQ_|Q~+XWNEx#B|86&1#b(-Kw$$W<hmBU^Q?+Ghs}$CD7Jj;@vNeZXO7uL8baQYIyy8;B*?-poCE~th$BP-BMvEX1Db5`FNn+OXDZ&_)h4C|lKyLgsdaI{{Aw>?6Gxy>Kc+YDrHBq<J?UVA4OhQkJ(b9n(jSO1~)8j?d;Q0^s{1|R2Cv~)|e{@Cfr?5c8TnF?bo1#vzyIcd)aU!la^ll;D6tb%`a~OTD$u#|38dN#kUnA7oxmF0_HAJ4@#Zxw@65dELJ>c7`lro)<06o>kakAlAYu&|&{3996rNNp=RE!MWZ>_dk{Z<Wqy-5&F1b=(d4iu)!libp2Hq0C!!<k~<)=22#uz{c>MVz^4ED%#9<QZsWj<04!I)-CjFD`l1(am!mCFk$Aa4iImi=61AldQV#pJIB|Pe`=a=y1OgIrc!dH^ewf2q3_aT_^rrYC>L;DI=v2<~B)Fq^zC2;X`JV($ix+`kyF>r#KUsbmOsD@W-z)6v0KFXom4goB=FPf~J%UrV5*KNkiAs!nU6(B0H->3GielK;TePpum(*J4^ySbqzGJRy$q^_1T%|GgJO%7!bLEmjg}~*tQGb#$@ED!xS;jv_7p3Y{`Yk6M&mff+=H^eA%y*%9{G@zi&{;V-;OE%JZD^Qn6`tJuXUrSJxh^01XIYYP=?}h7F+?mJhu^`RZ`rqWetk^hzx^L-WyVwR(DT@$ssQ+u2C{^Dq7re1O3}i=j-S?T%jmOG?CfrdOy8i|Ugm6f{h3?_pyR3k(z^Qy<!T8uEgW67PHOq#+z)$X_d)lKZl!oY90CtDj6Z9-n5Xkb6K$d{H|=tiRWTP;=taQSn&bp@$>>T74sM^k5RNridC#HoVjG?FAp2Ake2)R$EdzmFYfc>w?pL9#=x)9r-J+l~abc$QL829;lH>d)T~?a0|Sz!$3fgo?N<<#%3vN_$;&{Jz>z2D`8x!>*G%(H%b2F+-5fbFu4qA5y4-?q<_izCINrOS(hZz1Cv5Jd~Xpx3NpayKWBTeA_^Ycwa{shS*Vt{6sU9~EM@kJ@{H-VXI-c^q8KW{$EdLg%n*%mq^or72vYjjk$!d)qtZV&efM1dYD<ATle-IiUcpTcwda*{0Yh$w{1T|(H^=cP_0aGwUj>QZ&}flN;Ta6nCP$jaesuw%%uCZM%jx`>IBCFYAie9yv%Lk;rhz>C<NNj#P_^iA%J-5HoyEA?t3G)3$Ymy}Lwm<FHgm&0A~;uy`XN$7{r>2hyOl5I39G@B-dkObwIY{J)3wR;&sc3rmP`krIxY**uy7gJxS#m9QGO5^kvQzam>59Il<H(32!SS0JJ-jK$-jZH8oz_>`lDX>s-+1b8t8^Zwl(LA{>T{3E${Eyp_rHLoFAj{x9FWCsn-;M#DvtxZH|QT#?G(2sL}rTj5wb=m*jpOn?-fN2JW9uE58CdG5ci#;=#aESQdb`Hl8@Q6d6wlI3K4cFj{)O`9h>rnpiKl8*t}1GJ4;l2c`e@xb?z~d2x~CvPzW)C_`R5xI7Rsl``)^q8G=FVmvnnjJI<dZl!(2J=XpMaIXRr6=ADt1JZE;YvuL??2Yd*XrdxB?%7Vo5{1<aF(lJyi?wVy5j^2k!j@{=7b^nmyp5nR2=+5uW?-FsT;(x%CK6GY0S-mdA0bJ=rGBH*!DJF_ggokA?c^H>eXPDF&fJumArRf3NN9VW6Dj0=MbfD?vez5h9YV+Vfacc(7_C-sTm}vB=teuep@xa?#W^t(OrJJSGpA#gCOx5bj((Wl&lnBMJ~4H7jZDiB=hhg?c=j2xIp#9(0k4n?8+loex)1n`CVFW9$N<a<xqYP6OxgJuP?*eRAmWAEz+=}#m1v}dOW>UBOCNMMEqX1-VA3K>AoAMpzxKVpKp??5J^|T+-NZi^`PAu92q}d%a7Tx5Ixd#ME?{vJ+XC<G;_nJjfstS*NNRF>0<ZLkxx>&m<PscV7Lgr7k7}%(4rt`zaw={U%TcA%njoi0O6vuby0`&jqWE0ONbCH|(oZvX)Zg=le_F2*2v6Kj5YC)G0uDOyM}{Gv;wMv3bkl<42OP@)jX(_78dS{6IT0wKos8;?fEt6Z7W(8@^mt%)O0Y&Ixi<p%TOjHI$yhP?KfaP=MKA>X0--j`=N;)#UAYIaWJIU3DBgy(>V}f2BG2z?LuwL%q>%X7{!#LI_cVEey!8cWS43{*L|Ekekceb!Cp9%c0{9_nPr(aXL~8(3riI0=^}Ii#kORe(hy*`}5_xM*`C5{cK}qFlAkiX*16ba%U_K-dA44$C!bukwCJ02Ec}E6M2D7JvydP!xZf#0zf~ij7A0xMX#afMfN8kv`i<Ni$)7`U>j1q-DUA~G{sxUtoP;xy$Oqo1IK@g=QAV?au_yFOKH!~TUvTB_tLSn&;<{XZp$w)}+S*fGKcDJLWA&Nvvn3R1TOgDWy*K2B@)N7*<n+5zpHqs{{z0Ig`Q@YhAXD6_OQ-%F<5auUwb`fovUT*szO15oElpKaaZkLpILNw`mWTnL%Y@&m;Y6fwFt8Hx&<di}M)7DSIc?<<9q@St5x7cgOCQBZc+X%u>LLjigegduW%C6j!9GE@ZA0OI4qCYy&sf!^8qA>;(ZZs$v!+Y_`QuNhJ2~_|aZY+7aXeK<+?rf(Vl}cWvUxc%2l^s_mzW!3#dR^p4EqlzG45;)v`QVAl=C{oZ_Dn2{(&TynAXI!8_k9LJ8xAa+pu7$TK8QULA(m#IRKEh8`S}<@v@QosjPsGG+=tqTMsgl1lZvovuR>lA8#mXE^!Dve!wIh*^<6y=a+WDA!<JAXqz=j6Q!5VT-TF=@_(Gy*LPqrbf90m3kws&rO#Sz|k6iK94bCGB2jl!46<OoH8OH~NxQa0qTYR2O;EhznS$&3X#u9J3;4idIK85I<-+buybXN_U;i22#K|M=I%k|yoXqOj|AQ`IfO7ec?Dvzywlmz!fRmME^-tm;KoO(P3b6JUH5@DSlLkSGF(^GXWXnNxGc()ykhlK7A4f#Ez%y{vje0X5ULg?Xbza#=2T7zO98%PAfAc#L(5D~zs`pbeIPQVlS?pOB;{10I4R}fVoC4L2hnR1woo&K;-O#uh)&hZ(CCF{?Q)dmvf9`N?88QwT}u5W3jv6;~a46cBqf$1>wdhDsdEBw2stU&CYtibnJ<<0su34;KwI^`}811h|HLV2PsCWXB6^%1g?KaM5hC~z+tpHtjyu)S_EqzCIs#32_bND8tqP4$U<7Ew@7ml**Jc6p`A+OJPZn*Cy0Y6x3echXl-KXti8I-4IlM7+ibss!%ILA73o)e#y7l|6fvey~p8miVe9Uhn>WIV3C2hA?P(9<D+?V#*yD{m@nA^f-xNEelU0B$XvU-pe+%t+LadhV1_@ybv&QXl<oEY0x4Vnt<i+2O9+Mn*u9f<njX37BLl}(g1!wr&KL-Fn1ka=dbu(Xyz)5O)yhtC7Dqi9bL+tq-0byc(T$<g#+gFl}hI_l@Tk!0A~I}rLob4VRCJu?$FxVh-7p=3>ZiT!<V5CQsTuaBm?qfdKxX%M#MSHwU_1t?pg)<gSI{B;l+y8YRbISG$YCoCr09yvU_-*mB2O@J4=R4Mcmu^0l0RfY%U&fp?Gek3T$f(Wf7-I)P@#Ol&kA|J!(T#_-ah%&EfhVotMlv;D#$%NdlgoldhlKz4go8IcN{(#m8j!g2rgp4ExX?I=83G5=>$iA|9QAim}9!BJ1a=;h}M(+G33-7al>kBDEQh(`cv5_IPseKB9%1I}3bJwij(xdG?P2ode6exQWH2^~bs6#uUt#q8j#^P)h+lJx=7e&I{N8S>+IqpH_>K>%66D5vRb3GoNEqz_4h@NN}2D=ydF^g$ul->1j?=t)e2*i2%p+WrGAAnvop!onI58O3{SCXR=#QS)M>8hyXgj#3oFzFoieQabw+eFce4i8KKQkc_fJObiyb$gb(qr@{Eo6nH1tQ>cVy9xTK5nqDENIe~(#K+eASP+DAMw8AKQ?hmhv8+IQyip$&Cly&yI8^{<tYw(k+c5Nu8tEaH8$+(eRlA(xX06%9ay@)E%4sn4XnTpapMl-;0^13T;s6Rv6aZoPnW{EOXcMf<{qowEH%(}bgftW1M}1T+wG&at5ercnFKE3O)OL6zIjm>H;>Cbpmkn=r9(nb?@tb+toxuo@J^wZd|)4~<up#o=UtPi+u0s!{?bxn@QB=|()E=H_gFVGTfcC%ju8mWgIq(r^b^8NJr8bUeiJlSmRUO>fjNV2Zi}Pq+95E23m@B*M`QECR=TV+qL1Cwcd8k-$e=&^Jyo(SSJ!sHFMl7PF0&Nu|X!(4!Ci)RE5v=7NI;6U~w@;`b+7i|CefL1)%}1~3qj0vh3vdL+1R<bnT5u*YV7yxhV<S>$<MNia}Nes-z54R(uRdml&!x7Vb)5DEQdftHE7BH6X4IL^kX^B~luPN}U=$H1Sw%so-@1|}qFm37F*j*{Lu-p!wapku*Z5jFNURFWcz1l*U`fZ#6~7U`VZVTa~g@Pf22)}jx?0kAsN^z&M6wKxEVHU{nl7PM@vgX-*K=U2q*gc?(^Kh7N~hcY}wcPunp=mB`skF`6P`tvopXxp`UnUG@io*k_T8rnZO<^a_8CAFqoc0<d?MAYGVWnmfsi%WE<;y*PCUzj7}pYKI1HGLT6NsB#64^vw&VESOUDkvjvGI@Q7Q<^P!%;kgxe|9?EyxeaaDRnblcrp%?{lr9|&{>!b(PTq%SAs(2eIhp{qd1!)CZhE`e^hq9n8!rpX)6`}x8KX+=zRC3m|s%%i%V?@ncO+7H<qU^)i61`=M#ID_lr9hBD3h&sy>S3Vs{gh-9Q`aX$aieYK2NG(?-N@8|mllEPFAbJQcTr=a=*#zZtZ$O`roR>bLr_qI>{Tz*Dq^sgHP=e{G1`$<A(F>W@ySazNg2-n;vHy|#cQilC%+c{5Bn9vSPI4y=3J!c4<$?B8}xTI?2GqzM~S&yPqiYnE~0%72}z3?bym)WmC8BnC-?dUyuwF#3nHRpUjkK|Sn}l!}AE^l6q~%PP$X5}nk1eLf)W0@|JRuSw<*q8tKlt_CwG!ZNv%Z!9PJTS*~W1>!pu@63d<*s0K`d8vHTI?EuLMt~!zmE+>WlU4{Ld%k~ou>C!AZPj;y_uRLF6zl+c(UlapF_p!NrA{~*xPW?oVie_<vcRud)>32CHHWsLz;x2XUREf9-*NQ{DBblNO}^#A(KC^cZGqc(U~02}JSF{5ObC%uEvSKWOim!R)c{>xq>vOg9CJ?cNQ!W_)FdZb2NpZtx2-M@&^aTmJV91EW)nhDYcM?~w%~5WCaF;1S5XafzQ(8Q6OqrAqX><FT47?s*jg|P2q?>Tw2twBhj`J{xgoUoni;uf!l2;-5}N5TXz8(&i{DRX1iTvT2J#McRs7UNkv2U86)yqDE29D#LI8!jwzZtCX4)=p^C3an-ocxSz<9T59vh%|*(`{7voe%Dbx(U5*CUvGDNDc_$kufq8tTcTx>VFu*^@fFv&zBfaM=i?f01RDoSZzA<L(_Xj^_Z6<HAQk-~O~+o>UaXi_jb`w8^XoJ%J)NkwgtqxMhhF;(;~^rxG&ZHIf_whTDHYdM0834pe&UEH~vgk=?2H=p5#^`?*XP>=!1RD6?Il<0}$xQhvTRZ`1I9o8~sosQ!)OaaO{TY_$N2e66*TtN=h-cNDh7ZYaxnt;I5fDKUA-3EiIpGNUCDwl)Su0_I>f2?9)*ZH-<92vKLrgRfZ}COHDAR+Pg35eo|(2sc;$o4W|#$R6lF802%CD`3lLHF-c*HndsxbRand!!&=PL9VSypv#df9lzdroZ_w<%n%zZx}N<&iEuBH*hF^CfksDYy4Otd{C>}ZBhVDrKUUHFaR%C*oXiXXk8G9Jx!?c*LC_)=hKgI$98k@%oOK@f=MW5X9_%<4*G$NJBC^bhdb*tU&*jun9*zVy+$P+?=)H@f6g{?&OI0aF^PAnp*8c4h96n5B!~wYD()f7UZEuOKrcCkskxaW$QYVH5g25*G$J>`+4~pm<Yp#XBbyIwY9%7lorx>PS@%|Lcs-1oy2%e)p5&1K0TV{8r`Nz1u8!nJ1u(G_;Y2lIepCAO%dBC8v0NDt?jz~dr>?CR?|9nE8P^kyTGi#B9!FkOhVfCgCkXoz$0WJ6v@6JZdf|g8X^6~kIIzOfhHwBkwg~aofI3jl?A2sV*=Ohc&|7-~9)!XHowEnGHJOCUmW2x<83<>T-=5HdoIbk`(`bWWgK-!f*VK_9dq&Do+=5Go;9L5X*LE}?u$-g|qkIg?200l4j+qr!;7|I9PU)_Kf32Q#??_bQ!d#v4DyNyK;4-S_aCVKEJ<yTafFGBjY$pT{YrcIp~NR8){%$D?jnua|ND*ma86S=ecn1PhKvjG-&ij#pBaGl1LLBB>EC0^(Ha_H);c10|8(?~I+38s0nH{y!|*s?2Y@Forjr&EsU&Ly@5fnvAkQS%~~G9Z~(nl6%wma|_e!D7`fUN_&7zmbp6iwv21`HRCa^?~ok34p&(HDU%MsUH$^Gro%v+UF)Cdx4O?1DX&olR<)d@bf8y!?K;+4#gn6n2(IV8H$RQUj(&kFrv}ltN-b=SF9<WDfafN_4e+CJqCDAni2wO&$&-}6A%BFfY8qx3eOkXFF>_;k&5UGEl6%*Z5stl&iDD0=fNVR(Hh=QuDXpMrizF$H5X>&+CoE;M1wuKjlOd6W1QjCF$MzyX@_E(90Qn$_7s^1fi#zsF42#D!KykAsiExF*JWDWR@kxmyCtAv6x07(0f(6khpN&z+3h<y7`fC)ZwV?*Q0Z3CBCfZTHtR}9#VkKnrEp+yHmfS~@-SN6FF%2d4~$M#l_=;W;Up@`9(XC4e#bUR#O6PwlgDRyzZ^jEI4Nb>N1qw$7f1n=H8WMOSB;4$5BVAQ8CR741_zAA0!rWXCqN);Mr{BL01RLPAre(M0)UX4uYi8zH+MEMf&QsQTjneyq?S9q>Z-_Hqy6;$`R?xSosr+0HU*#ILx2z<P#ApzcmiMo9QdN2A6@=KaOage2VIEL3Xg_{k9z(2<lp&~(oaulK}iBkFym<CbebrGb2|?gqUcF4Vml@6SY@b6IO&Vg`@KRqtA!1ptWbW1*I}4L{-($O+1(f&SL?KHLI?j4N*Et>Xb^FuQAr#QXG#?q-+Ok#*=Pr_$_Ixq@{)h+8qt2FvBpL}oz_lfPwJx%DjL!wG-|CAHX7h3BXIH-Bo4r!A=VkOl%7x<iM}uuL0ztcgTNdO78H~Okh^e^a3y>&twBYlvAD1yazR2<fsx2u8U<8Us7{HUl}@C~i9}9d^eB0<N(v)IQkNfPoiGxKO!@&vX=|O7N~u;7L1z(5R8d=K2WJs=DW)!#2@FUavS9S8E|#uP8jWTG0~Q{O4z(HwqPbr`Zb*%83!Qnu@_1O9sr&wbh71}EHzttSS#w7&;{aLL!h<Y|q?gbR>rAXh#t~ZRsHWl)!ZE&_)H;NYv7Hf=sqY>PpYkx)YAbqUUwvmXf~d(I7qQJ}ZQBZGmw!Pj5fw;Ll!-#TFs^e<hSxi*+;ubULgO+nL-pk)cDb!(FV!j*c_DqfxRDdJ=)p$?szbq?K|vb*vzklDXetbNe{A0|(9HCNkGh|zbuva7+XwS-(%^XZVY(<jmG}%aQP@;P^K3(F=#oG71w-m41ihnWKnG1Q!f8W{)=^WO6Gagb9fc0gS6Pe~d*eFspXsya1l^{AVo5|`B!sM&W1%zr-j70~&=wvG3uavlOuI0S2mXv0_8$Cby}Bt@@P5%n!+vU)x?qewkY7MtM82WIhKOPt`fYHXh)gE4KGN!>yN7O0clBFJD<h>f29JwL-JL=xtIOEV`rhl9I?a=5tmC-2fM6q6pN{+R%sEN79>;fhi{F4*h)24tK0M9CI6BM8(_WlFo%yHk=R3&6Zrya@r9URweCjwo(82A&ey{<@Ny9Xps(-pQF_&ED!ljeJt}E}Iu{M}k8BX$WC@vaFN@?R6D(KU13)pyo#dXOONpK6d*m$DeY&M(c9*C^r0AoS27gAAp8iPdhqBP7N!U%yNDmV~GssLd~OlhRdg<rFCbsGYU<wjuNVx(@8aIwaizIQv+1OB_L_gT+?Z81s17s6Cu{$~pU!FMQWb05Ex(M|9~vj##4i`DUTuWFL+-AC#++ztLfjj>lj;y!i$@Kjf-qL7T$y~~c^J8yn>ejgqjz)m3-gIW#|QuX@1ZO@MGEo+Au$ha99eJ5Ux#(UtG`E48-o!ImX;mb~~C<Es@m_S81m8BLX09zgo5m#D((~Z$j&PW0U0e-0qcT<?$sx=ldm;D~>+MlnPx!Zh`er>GQ3e}nm7ch7*Xe?ZcZVfE<;5J-MT}^N0ycOCyL&WJKwEs`EPOLreX6*IUuIHj*KQ-3g8q<D(b^kiAX;r$?a4uqVKkYUWPm7;d_jnNMN|vVXq&1Z{z36_p@;GjDHx=iLySrQ6CK2-PMihmb6TK&Wu2k{nPskx1YGQ&T@%&-AG<6@<Zm~od45%Jh-14aFmVSMm>PLm#FPC=b^nDR8;=1$_2ubf|xC?7Dy^GsKn-z*09qPtJ!a~5Ju16x&p^I@dcL_j68P`$rrF836dX?^@6{*1csOy$zgNX<rzwym*)V-C64Dw~9u05Y0JssQA-B$jxT<PY7F+%G9)J`mPDy2&&BXzGz*$_gH&er+z>o-~Hbnf#1+dh0w(x-C5Zul+T#Ek?VASmFFVA~iY9-WO%+r2}F^ZP}~lSVmXe|`Vyo~>2lo>%wn<I%x2vX4c=hLMn2xVkh2h3QwN`4t?~NAF1Hj6{mV+7FXwVWOG<;f%TNGemtnEw9C%BZiqmzh9DcmFv^CkR_dPqsH$-Al8KXym6jG)+5Fiqq7aOJ~n%vy{mK%jGV3__2pg@F3SdVF)7_2_AP%r`c9S0-d5E&<3S?*o<$H2z7p(udb;=cYJLz0ctIMXMN;MMwWmYTx1|eVhJa|z!ELppujkP|5Q$1BqAd;)l7578Qa3%^JHX+#fOGN-UGr*s*b?KtySMv(*>n!RxQN&S*6%v;s+o?5)k?%|FmWr5>TXfkD0+o$zbPV*cGN)Qq9j5Q2C(3Q3i^Tu01bdNfVGXKg@KtHV~khqcj>qm>P{&CkO+i_?r1*#ue2D3FCg55NcRpwfG|4L<le|KxqUINL(`GoN}5^+L+9NH5}%s^A>w0e3L7q%=poP%x8>6t4|P43&Al52x&U#NSYTu64b_;)A>wW#uBJ84A>uMWTWhX&H8cLju!CRxhjfqyeYQ@k?mLTfV|30QOyM@rdQ?>vKR&ax&sY9huQOWt5WatmJ|B!1I(H>5{#Q@TCe~y!UJrPGdd-8`dlqux2;ga3#TkVkYlUy0NssRJ-HfeLIoU7B{bqpVix9Sa^1Y39Qc!${@%?>#c<;r!85hsG2i}^)y$%+~97|XI6MV>7>yuxj^cQJmKm&q<&P0_#lX=ic2#Btg*h!>#w6NYAHGd#7K#){x5}%uxvshH-ol|B37oxi9w*rQ$&>&ENga-*cphPAS2d+W_QH1*B!NG%+&q_;IR7ilK#IU|MAr;(x;6nHzWYg7&->VdEv~B=ZBY@_{Kd*1Xe)ahR6v&7{tWAQv`+#`a-EJnsRm1N<Ahh-FVoitNeGc^45;+&)O82z|35xUxR<^i9_%q`9RpjYg-92-h*i(x|)gSz30|BmuDmtmF%9vK&9q$he_15XmrB<kK^HdjgU-h6nm=|H4Qij^Wx^$AOq>?8TM&P@3oG5vq$Y%FXp@TD8%I&f}KG1cLgwGv)6wasqFMhogq(k>ptagG`z=sbqI4j)E2WO=(-&rdm{eKCqvww{rTh2J4OeX)6Bl|m=>}MraRtk->Mm{2;RZdHt{O6a{DyPH9lE_1J?l4k*zI)?ef(SC0FG5k^fXD->@o<6-n_Jr+VV!O>SvFyGk~&iwnNSIJC-r8kF?#f_a6q`(EGDIuK!5t8brybqSLxJ2caKQwle%~3AKh!1g!SD)TD?j>{U1$iM|5*J{_h9=d>7x@w-U;?eEIM&+bKgA89tL=WyDg=is*Tvqh@m0fHiBy>Ml+w@2;QLH~l#`tJwSIcTOL2LNGFGm2(nt8mS~k>EOjTr<F`%t&x;Cur7&6V8sYo%AD9rkziEJv(|6<E>1@y?dY!BNW@Agwob}~6h=8MroteBp=wQ?xOGXAw$ahy^benZsMHr3I-3Cz01bmM02~}B5{V=dfjCXGDAM-?LP?WK52VCEJs?scAp{Kt${0W*00S@>K!5<hMDp1jqj%8A6V<p@Ur+t&rEyyz6MXaqX=}AS57?v*u>Hl@upmjSmDVawF&7U$M6Ew5&vopX%Na&p1Q*zbE*jlfMP?PwoMk_deIC@TjOa2U9*t#e;p$X1w9v*V^~s__P+neOX9;*3S_w=uqs1|qdTqoY^w-02&+vNa>3~OG@Oo#xN%Br}59COjf?#(9PV*2&4zhY;IS}VNt<>Ip9VFbU!U}J}1j>6%$pT(I2p5|2a!&_X?5$$O$TJ~6qOJLC_Qbb({B=NRwN5nGi2+9U0>(so<<0jCUyauA54Hv~^VKO|=b?pfS|I~~t)H+#)egL26VHnB#jDSRX~m!5NMBcrT?*~|UQoIdwz#*}p9(QJWC%q*OBauC>55Aj9m?FVL68?hs0f>_7vjjLa)K5>FQ|s*Mq{6l`KQ;67jiu3p~>(eF{dvS_4KbM`vh%%tuU6UVt_fO_0ge%v56^Qjz|OTOvxu<G^w;w_-^KMG0^<o8~jLWXrikV_NCz9UK+$_ogL_yqg~4|OQ6YHv0hI-$Up>XsBT9tb0~#Dr|O_Fj19gVn3kh2z`h(clipo&FX$PN=xu!u4~W$VZWKHr!#`4m)e%$piaihQ(R$c7o4y>BuyVEhj{Zh*M&a(waYa?~A)p7r+PJUH?*h-f+RE=k=k3fKdkyauk$xXfvLRKreZ{oOGz#%Cps69#-bJ{<HVY+zhdO8gTvkaSz0yiJvwJ=8(6+iugW<8k;q3S7ou@ykzc@&s=;X9aH(mfr=KYv~!3)F#HcW&?t!~4CR!JLmhLS3B=Oz|f1||QR#r^1^+-pNTrfQ=wItw6Lh>;we1tV&<zf?vuqOFbMX5O_Sbu6pJY`P<PU_=%FM*;t4D3+k6z8P?kT-<0FuT>uAcBia|uSX}Wk^<cH-4?_Mtxg=R#Hfd+|MZAho(O)|SGqU`%WAG@#BvAHsNpTWQ)CYOp`~dPEvN)O#&{tIGIB@K-f<1Sf&}`>`FUiQZ;(M6N}Ri;{dg(#+XEq#(mo9N!26hN6o&vkWg->=Ffpt84?B43{V^}z+NJl%c)OnzE>EGN;}jQk>e$G7(UGJd=YSx^diCKM_=v!f76L%3u`<u8y|?Z@)8pd`!(!K-5;whvXr(<bLYJ;gzij8DZ_x%_VgXzU$vDJmRN-CBCdw}j^C^Di0R31C#F5r+jIHSKaVH3VwO<sKQ{97VF@uIyKc!fNrym<j=;wnD=KP!^s8;>1%%R=d=iyRLu(be0Gc0k6lz<)mOG#??f}kFg50rLaj4Q?KSX0^<G!w;uHiQj5NSivq)V=`74O98`Zu<T1>DSF+jFL!K;?5etUB12%T$nNy7ZL~=$>h%$@1~XdCYU`7R1!)Z!|02b=S(ZfC@9=KPB;fRyl7cwX+dOQ33}oKVgu<zeJ#&DIM1UV`C6<u4t?lHan)Q(QEgAYqQwwuhn&E)fYiw8?q6cRTOp!AYv_5?P8GUv$kK@1(1aw0X)2n%$sR(*-tE2J#gXq6VK~fVB#j5qjQjfe-)(|}0OjrW4M`PpTSBb&4s;d;oJD2ad49BeYv$8Ku8Kbp_o3P#SIAu#TE+6k!@#Vn2kHgXAny$nZ;Tv37vT_uWlSp<Z$U~p01B?n0I-`*zE%J@G)x(&O9LgBLZHyZr%g<dN5?%d?&k;C;jW6rc8@DNcH=OnX|2VN_LYmAy_qg@rpJ}7RBi^uvC@=kqrSYfN&S3g6ZBivQ-Q9Sz-%g@ZpupnPc`+{8RYMt0^OaEj=@|ebwqS+S3yCQV(A0dSJ{G3=TnJx=q<<&Gpo*X57%v`xTIIFEHkdPzcq)VZv7#D>gcQf7dd_b-?sI{&dAAO=2hjCRR>PlCwfCa7w%TOVspGrl1aQ11O-KF_64RT`F|&Oy&QT#@$LxN)!<rHSr1L#&6Z->OyHt|4Ek~yEu*NnVKj#XhH?vfIBShRSs-*>X2*3!_bG{>%U%t@O&zR~+;SX<3%;FMORDGn0f^3?loRI>@a5ho-vy?W?VF6vBe>EF#91wEXr{XN)npeu1I+Wpl^^A7dG2f^?+p=){1imF;*>U=f}1O`61e<cXnc8@jF@2IxNzvpG;K~l1Q~cY55N&q)gVE#bZ>1TV$iMu>){xET!`j@&PU3w)CPk$QvW8Ton=_hfv}eo(T)q<vZR@HF7+o1bcy3VdV-Z1@R3p|4hK@9Y}dD|oTbEhDHd9l&y}|@v-&;v`8Y4EmRi3~wr&ykhTDf8L<<?+mKRVDHkc<ecow}eNOt9ewy5z)M{4{NZkM|*0UH*N;5NlqHEdV4!J|0tHrS*_o@dC?o)9$2ld4T>3z15QH>a%vhLzp{A>a3D%#{gx_=lN*sg+sWAJJWA@v5%-Dx<A7O5jbvq1Gnp^H$o{*r?7LGl<US;SYhKDxP~ocp9YGk9Mbe9{}&anw)NKl&Z@n<DROZw9FbSj92XZ>7V--To+o4b^&p<=i>q8nH1zJWm92Ph=&M&UmaR4925Ffhcj;eVS2D$;N%dEa*|}zmc}Nn_IB)aClIBZg|c8^`wY+pUNNDA)CG)ui~3%;P0J$0hXOx*mVO+a=t9eD$urf=sr=V;<Z+<r{M7h*x=Q<)k|C(B+!lR}b&RlCuSb88s`dOk!z_Lyf^4aQ^SAy26aKvwLZptqal_(k0VrjTfM_QI?w4vhtVzT69`{H=<Yg;K;#?Z7Yz4ZXY@5O1U@cNth*H_mnh>%T2$_E(BK**b@pkM0cUMKVD5R*UV8=Z!7V4TyH%Ntw^jx8!k}K@=v?LSjsBd56x+nK&-E2R*Q`1EimpVLyEgqeq8%8>rajQKy@oyww6H~kg4rn9;b!ew!`w@~6*}5^}#h*#5SeF>fZc&7^-6(-VgUdRj=eMa4VAWVeL+J99N=bG%X@JE`<Y^=YODT}9rTOCVY~bE`_@2iYNbO&UFL}!qEU@Zp4d<m&bMat;>!iY-7~3SHl!Yw&HP07e$X6?gWFxFIC%aljnEkMJo+8l>$CgH(>pj(`fPN)Y>A5#r+djO)KmrRL`f=h<8AZ`89*!18dgM~!w~&5{up2Vx&d252?zJnGo?FUo9A<nVveNf<-6Lo|Rl|p+1PqRA?WX<IC#kRUb=Pd-;k0uX_$k$Z;940Y+Y%!f!F245!<aZ<ck;S;;<xe*m6Eg+@eY3Z#wVj`Czl{)0VXJbpo-0RMJa&-h4-Ect0vsOXWx^HiM}Oa@qN`E5aJE#-^YZ*FuPS!cU=5zv>=zG=6RHe_SNz!X~$X?|Kn=@yG(CiCqyI@C^7xn*)ZT^zZC%Iuh?9XH!vL7dVve1)T^;FvUG%{5>j-tfgRRQijwM;81+E$I^s|bY6XAc<9n)n<cFaJ`B`%lPBX6L-qNjjEn3cGz!QF}29Hq+-8MGMdF)838M8X`y{9!0%_dMaqg5<d(U+3@*$^3yZ<{G1`vWHj2+tlvmBVaY>P5L8P<T6~)*$6VrsO%H!Fcp$z`?)+(~KJ0O^k66`5&%KKpG&-5t?8o4#LFyud^i<_$2{ev~9)taKg5yU|wy)a0>VEk1Lq?Bi^9@;g#|#dl;O7wg*d>K!XQ5odP|Vjbe&_GA>q2Mz(y=mRComL)jq?u9n9mGTvIRR=bQVJRgXTji%K%<>)5JNV8&z9AQ$j>i?;&*v_IhLojQc;o=Ave)6PhOSZk%BR%Ys>}U|kOp&LFGS(8UPGrSM%pzbQl9|N_z1%C;pf~!TP;kv?!f&tX{%L*pQD{v21&f*cKj86+nc(81>If=Ga1HKhJ;4q9t}U9+PyVAGIWTV*8F`Dh3HzZ3SA?{A47Tm2u=>{4`~4X@P<4rPK%Uh^-7N-sdaPtB0vdtJ8XY8=<Qy&=TTNHu54d{OSyci>vNEi3ugT-nlqZ8?dTm8TC#=e!yv^&P3sTIBo|SJ@65r$Elsl|C2airfxQM-%gsxCWz$z9haSKd?xB~^AkhzhbHg|*y8|;aQ0Vv%Oo<eQ3GfAt|YC0h|=X$jKE+j0;<h6rbQFd+#20@2s;W{);aT*0EKQ3x|nC5E<*Ud);qAz~6Z)0i%&#SCI@bZj1+SRlemEWk}KY-c-SSG84<->fwr>R!F`a=_rO`2z)^y=IGKp|Juk`16)7*Irj)Yc&F&OLJvP7_tA{Q2m3b{Xy-@q>xT@^UICDwd{7VuHAcpQ_a&(iIZm83QRc0kjDI&(qfdzDnR$mWppmB8fMF1@M`9%1vpp19lay5;pLw&5K&D`vrV>LAZZ}QGam1R`)Oo7^U?uJNjdMq37o*;ta0MkUlrr&QeGxFs=nCo65J`-!`-r5Z~bZg=5B6t5X0C2QTZg{Y8EVPIOC|D53VwkUfP#d`!4EQ>ES_94fe$E7l$!kBqPf)WW}Y1sno`0>TxuBePkp`k^SS&^h>qpF*uX%8MhC{UYR-7#*~+`V%wC^~WQusc#DWWb#WSSjh<@Q#VEau%LI}c-O1T7?IYV0HNNa*)-)?(jXelHP{+mg0f1#8huAxT7ejn+$&OgEmWp$*@L3jMZ_CI;9(S6QL+|@;0}nLUbNyG20<FNeRepGZ?CvNp8*vQ5FOajvN)Nv4`&R(O>l<BkjRa;=%6t0A*<Rn(U}6TVd3b_nQJ?aMkUbRgPt4djhU=^uZj)52f?BHwr&zyKO6nf^goklPwen8EAHlf>%EX}H&YC87x;*%59_p3{ShSVQfcRdKNOVjdRAnBQ^ji0xu%jY`dJeo#NvH4%zswD(kn5v2nnD;YE#4P1SHoJeN?cTq1T-G+)Cqu!y8t7)2U8doi$cxOGp$rrn5NkF`DaHdI>|fmRDA-N^8PCsgjg)kC%G+1p^?<V_dJ)`6UIDJUOduS9^ej)~=c2`i`Dmtx*jiKmd~jo`shPI1=nClNzbO&!<+nCf*=(@%AF<@qhpu)N@IqHo-!#;hHvzcYNmRw}uc5SYoG~5i?MLz1S4(%VCH!hS1s<-_?q9(Pmfq#rrlom?ndm56WP`SX49wv1Lf;K>|+lqacYZY31+;kRtCKi1~PM%>Th?6RZi0ulO&F8<T$~!&Kk@hAtpU8q7l3Zw84*<h$%5H(EinJzNjw2e}7G|6rXf+Ox1-mdnF_N3Y2~*lP7i_RJ)=ruXrfQ>H8+Z`4yjHZq8;$7fO5Dk60|J>^v1)!3Q~Ee#0IPh((*;Mgw7T$O_cA`w!r+o=#IcDJ<2HoY*>X}Us1-a`BeQ)vOt#69HRaQmVYgp-+#;$nybwiuQna?a*7W}g~@O*DTWTgM}$sTyWptO4-l$raYErOpE=R)wY}9rG~I(cCP>lsyd3JFLkoui4iCCgvOv-MzrO9ZTm@0oJG5Qa4LDxn@7j?YsDKAeDMq6ga02D9Ii+L%>ORf7PQ=!T{h0`y$sMtMLc<X^o4sjPJwl=H<w|Y+<aL=HnrH40zq0m?5BpB_+5gR!|s3D9IqOw(4t#Dv`4%`|8-HXSCM>{jW!vGN>4mvAzdse53;CCGh057Oz3djUlDUvR2C$n9G!<E}`L;NOJ|w4#={hfZ$UnoRph`-u(q-Sb(?3(ZwU3i-|NjLt@M^q*rVF>zejo<Q6E#><AG03}#E8i+Guo*DO{HnsgisxEa~`Y*KVKBeJ9OGIFRco@IHUzQpS|k+pbe5cxOAjD0va>B_48wV*kFc!4B3u6&=7jkGDCI4b$jnVc$JOa#{l4ewIDOS>aAa_?7JYug!4k4%kBoIIH-l|Uj=?qZ&!255{a0Uhvu6bTM&y!Jp&LkKXy4QRt-4~JMlv9*ADG-Kk=8n6_Ef2@jMRqjhI6phBBajVA$6F(Wk(u^Z#XPgzHNn;;As31UY#0BE0B%?+r%c(r8G7Qx4n)zjJJM1zvd5b*orOcOAn6WPjlVyaT9Stv?e~_QTqd0#%G7=);zd;%5RZy))@vKI)WWj8-2s0^U@fb-cd~=V%Xb2cBE*xJX%tYbs1r`}86V&aQ>fA+=)gL~2mW|6=-5<nI9LD((kt?F;;y8yAV23<QEn1*UXFf1Yw;Q?FS@Olt+dc87D-Wn|r<gh8<JfM?=sMf6oE^)oEtHy^w<+8O4WT4xd!PNTFXNH_>Q7yM1vsX+S0Uti1ITP;R2UiIqLtFx1T4S24$Um|ba$G@i~=w!Lbam4d5Y+3fsa^a{k7tmmOsH0P%h;OmLw5B5@)IUo;%kEA4GAfzog{i05afQROi=fVY-q_HgI86u?ZYZVR-1M_Yk~PJo1m+P8{g{ZY(EYsd#1|v8_B4D3C&+$g59mYYgOgvQw~!lT*=7YUkmm<V{d0d#P%=^<rSfuM|vgGwo*{aTe;fd1$=IaM>mtmiD$J0h&2Oq6N{5LOI^FSd?rr*wI~RyFv0_SsN(5SYx?`O!-KK><c0vS=qPSJlXMtJ7c}Ip+V&LW#@S?=O<*#Do(!3j(2U)l`|Nhr{u)NFw;;H0}`$~)R~X_6nx^sP<mFDYXfgrY|UM<uGW;)X}`eXj?IBv=2^<gk?xBm7iI;<3>Hr!k%%0?RW`9@?04XvrBCMc`;eg%GP&?xX&L&w!p?kkee80}`_Qq^B%ag#&txmzUl%DB<Vsw9_g9hc$o<*%TwXE3(QyXqg9~7SHnyErsb3>-CN4%jpsBBu@X8;#1bVI*&b^B5i=teX9O5hHO^bI9EHri^T8?y&ozb8J86<os<%&WRE^6egir=E!baM*W&6^|oa(GBF#J?U}f1%srNDMI#X%9a<_<cyVI<c$0Z@q7PG0PD5Q994{=Q{5q1SPzJdqQR$vFt*hbn<+>SN!m+c)!6TQg<E0Du_9@f@~ZfhNn0WC^%+E*YYvnYm>#%+O`stiFHC+!506rU^ltPHv#0OxIl7rNkCoJksjj0+iy!-AWeK}YE0-@gjH?9ibp7cWs#XO2ZhB=w!zU0lWSlnh!wY`vsb5RIT-;6DRT#aXHfy^Rmc+fUV&xljuo<k2qi9IB>uQGl&K^m02{vDbkGECfNy}jS(K!xl0823F*ym>L6>nI;)ZK3E2S;nx$zhIQrw_2Qx_8}v^y902qMqDKPU(f(jyI>#lolZ=3I&arW+c~;p=zaMD2Dd#1Lbbq|5#V_hFMuFr$L`Wxju_@`eFa1rbn+vD&D*#$gN%J3p$ZNKsXvGZJb=6^*VI>><L~rK*6&In$b8?5B8AfU6HXMa_8oTg|<F{38<(rSYt85d^*ZA}xbc{^KTmz*`*R%qU;67_>)WM1Xx)p1SQAw;eUzG6Zer8hCEwCc=KJL^2{9?66+;f-^*2fi2px3MwPm0v%&miqCe)PT#mRNrkvu*q4ov67>Hlf#p;Kj6@DK4HM#j9?`&Dg!LDWO^FEO<GmEjsn}HL_Yu)iXf8YMx%BFXsZVWt7m#<Z0R|_H|4l0`fnB?cgfCng{)AXR(C7ouV<PpiiSUWn`hzfJ#AJkcRSv1*FTW&k;3IndABIoPvuMMo6)0*C7rrHnBdu3EBt980BNi26H4?659akJ+tC@_g-_!N~qx_?BbQ7#^-`2e+94J;<fl+B@^KwrujJgmY7%SZ+KONeqVXOP_5oy^xz=3ok-1r{1-#G;}ftSYuRngS=NgzJYJU;3X_x@@Oo>LsV4V31_XHw8R1A=?Cdjreww?nO;FV)(M-j_-AQ-@=Z?o6TU7gE<J$uhAvk@pLlrcUX_QZODwV6~izC=Yg>9o)UG#5L#MyOyY<$b3r2uK4}PmL~Ka!^R0p>a!)ZpMB(mh+Xi0K6AQAIvF;}63AQy*4%}T)J(?8#KyF<HJ`(H9o$yaTfM~PwU0kT^olUJ)b6O*?TL%ZNY~)_X(5QJexle3b_Ery6Eo1%u9_>*C#bH*`^~t~t#Hb%xC-b`RU4{9aG#spemQT`BW(die}|&M0ozTgCkG4`CrHnP7iPXoBCo6!EZ9eX=Qe-eRK~7F(s48#XAXl{7y6fG-38MOgjhSLl!br6ez&8R%#ju)%!?7I&6yZS4;X8;5~RD~#|_y}7uur)krPdT;E+7+-squ@y}#Jk!uRDkZYSQJclGvK1`)=lH_v07{Ei#@W{#`!K~AM_-ZFD0r>*jSBrFLTwC41cZGVz|>I<WU|Atxx%6^vI6im7v^g4F<0cElv1oLurw%T%z1_Hje_Qeh=a1rc1(09Bx0AhY#j|sB8+JR8PQ6iwGXa0{O#ko+r1nCEaF9$&Lq@9>FU5s`ns56ukqU+ZhDna6ESzvPIh~Kgv5JXLc`zZC+Mi}S0UW$CCDrP$B3<>8+zvPEOB1))PKoYl2hSXPJ!W+Hp+KB@KB*Hl$*>yL%$eqk^p@7c{R68!UamUz%4_2DT4ImU*c9l<xHK9+e*yOO5h^2*np6|h=Ly3aqgTCUuk0d|gr*llHf^x%!Ye8=>h!-HPTD>-F&pCx?#(4E}^3HMQl!wqrOs}do`RbEF*OWR(=zy`X((q<&^J#K;9b<d`Bx4#Z*3<ooOi^f>2BA6ZnbYj4!Mx`NfG+48R0G|2v4w#hI8%Mj2?aPyLgO;00H7l-b+iXk$1J!wm(EcXdgiaSy;JqScS<nr*iiZlVsCg7=xjLogjkZP<q~Pl$Qp2h;)IA}L-d0MB;a{@fuhYT@V5fydeHH1TPj=(ohKq*$TChp&5hi!`NbH4y<ve2VOg<_!}w$W>bNbcciaj>+EC+>Uh9)nuVk#w1K{8)Z1YUo7V|9<xG?x!l$UrQ9xpIr2`*4XUjwG2+<?|<TTiC6rgAf!t#!N|Olm4$IX73#$%BP{7U5!eK?96P<u1$peP2yO+ABMy6^NpbC=E((X1Ch^l<{15{72|fD?!eLZLv{$hWA5bP<Bx<J)sI)(BOkV571~6)M-*v9fqN$&Q7yT0+X4ZBU!{HRacqTaBB(RQ8JCh^ObLrB-@e`#bkrYaH7vI4j<CK+i~S=!75Cb_3!@Tb9@{<VLSM%RM^&&J^%X5@3%6lN_4(oYlYNeZGhuUH84^-n@w440^3^4OC0~lV)c>^o$z8M7!*8<7DV5ZZi2@V-9%OBT0j)uFAQKYGq>uU6`OQh^^d?apQ3{eH~l8A5d*v!L!=|k0ZYtauqDa|?@-f&>7J6#%|6{{JES6Jka2FfH5acrV}H$7t#BNcKQr+|?oCfy#M(Vj-0+Yx(RBE-o;P!#<iM{w$`(01BZ8w6y~z`;P$*iIix3sTb|(h9%os->?K)0a$4~^PAE3^;4m1PGuOy(LvuP2cz-hj|)_4@NUpcZ>&67R0SeI!(evu!KC@RDXW`|}~54FjJv$G>VHbkI7?ITtPP*SqnxG6@ox|p&&h!It@54cwmr<|>dTvS#qKz3~iH*1C8F4l=uCxq$s%wrd4@DXMWiLh3bKN1f9ZK$bynBPBybr~s4@Ab(~B6#vo(Uo_E7!d4}feb^^ImPxr1kn;0YTL}9kqTdIe@;Xej8`fV8r^C(zc0y@o(m-?d#EvUNBv4?H<P~n=E@x5zJ|Iv>sW~9on*_N(BlC%i<p3xYO4u2<{-csf*4~Nh~9Z7qrpu7;_$W2WG0_?29wgI7#t>GQV}y%TXpP=3^_rG+@13qB0P2gkhJsAFq@yiKgJl)KDA}%Q3nNplFnEE1@$!>-wXocbBWfl>I?&cymMju0s-H|pu(6wy9R!YDNLYSjt{+-%gUCsSmtyGl&~^c%z;vQhHgam<DKwT;fe+?0<x~e@qF=ta(ImfZ?e(yZWC~Al>n)wytL<lUQOfqXKrj7{cfHxCNBI4#u+ri=xC4mBTfCw#_<S-c@kF?7dN7WzxIO;LCHO85V|&Ms{%?C{Zi$)XyqI;E)zg&+$3>T3|IS`@y1PkZ9D~hELQkgj+C6ULtkA$OZ@^Q@f{9^3JcY4qb`RNgxbth&Jjk!HkNGQKeX8__n>Z^?aUzP-QFbh6^ru;Y>FG6MvO$Q$|+{r2a2dS^mdRf6}dgkWx3)CX)yi8)ovh*X2OjldeQDzWeTEe|JHY(YzdX&4&5ePZ5*%5lOjf0eU+U|^VUgNQhJ(%eL+?X$p&rBwzq<<N$k9_Jg0=O0b?*@hSf4JmUtg=jEQMA$kSkoLK0z0fVO~Z*uj`N8tA1FfZ!F}mO;uQJwJ-*F1*6qs`W6_t~iJG4&s@bJsa~iyoeckNAkkH^Zs1VtJ;MQL{C|*`Ow{bIu0(A3rT?R;G?^g5cbtY!>^w&arnyoGkA5#HOz=q^rAuiO<d3>4=`;u=RPn#8|<=1HS_9zyWtOaDKnM|!L;J)n6`}(Nws&frN2h4vJi`8$I8;epbdk}v@VYhp2KfP!3UpXwFvE%lN<O+s5_P+#E1j}GJL72vJWNP2XI2l|Dd45Lt-dOve6ONskRa~l4u;R>pS3jVTj@@7(u{^oOf}ye=LPv(!w?Ld_T3?fDW6;@=GxT9)ojN`U&e$pC?sYJG9*G<<pHjR+aj_fG{R9!;%gzm<bi;t{~8#%j0CpCJWZQEe`RAK%!HrnX-c>J^y-rLBu0Yf+<D8U>!rFgr@$0li(O0|7>=bmNd_A>@7pPm~qxNrGytgYj`rA7HLBn(c>NUDn&z@kXJ2{#8?C9_bWq+-G_>2mC5#L&S7jI-n7u|Ab~xNagEBs(?bqZ90%LYKkBam?*4*LhjF4tAxhg(1~qY%<BRNDaR9=hxzZ!pYkx9K)#;5Ly`5x2m?fejse=T$iX*}W;si0cG(e=s3mOc+kk^k=e0dd|!yOE!(*=>h^%&7CCk?zUV$nhkn)xEM2a~4yrqwKs3q~x(4zZLK<gQgN4xf!i>Uz9U4aNvk*yb8=X(NJqr*6tG-gv)M!4;fg0{9Xf2cDeS9T1Jnq!U8a%?}5-{hizVgQ3erQW^DTawT?mE3j;8ZY6OC21p|<!MQ{U5^|L5E{7B(WdK}y5B<OiEPis+eJ)+~VUy>&C=PN3g7M~MeXW#2;cO#vGcnV-(jm<El8?3N@Ga$ZkB8QA)s>roF=*wQW&qBT1|K3meA*+~D}ez2<g9|k?vpDIqq5gcHCSVfrWyXTym{2sqX9KyJ;`yPMIS?_LyIpf{P4*rcHU?hCd69Fh*!#C;TVU^NOp|IAjv9^6be;N24)%tjuZrd0#~)Y;*7aO=U^LtO4-(~xyRT${`6Fz3${U`t^gNKSm^+%t3prZ;U}Y~X;triXPULnyLlaM^tIIx(E*KimRW2t+JVNcIAP5y166j@|AFKaL7z>=c1i=i!4y=M1}F=zA(PX_6tEbjoWRetB{-Nm%JEI%2wu>hn(mI%ja}-X!dkn24vJRzR4HoYv)}Y|d-CD<=*J*zBuf(-4Bh+pIA#u}3N9w`uMZCQ|7g%cMZ$U)NiUNJ!p2KDEvpWHRAXrBurkf&EgaB~oK;J*%)?0LtZT#i0{iIlhQ@jSJo&wwG($vV2&V3sceS-tGj3QE1q+;7NXGJE^q|G{@z82A1io%Y%~iDF&xcXNo08V>CPd9}JO{yJQ^O}y8Whicc}xi#br}D(7i~7s+nVV4tF<g@V(sB00q~}8$T2MqXhx&`53GN}lu01af`g{7n8Mm*stPR-Yd)K~g6MG-DT*?KI*ytDVWyX^-F_LAq>^iisNM0X!}19QS*(C)JOc>L4<tth0^aHJ=9dQ5zNPL`RGMs7y?3DN!-UhJEiMw_-0Vpeov?DaEhun3_b_!x5oM-$4j6|#+iGeQ2BO)S0hx{7$mS$$z&+}%e_Egob}N-cPDa)C7-l<7B+%`*;ElQx$+%#y;tM?&lxQGAmPQz1UvaX%$z74`9*q}-h=$Ri9HE8afj7d>!zqXst|nLP%FW_CteA{16erv0L@fV;0LPF+1>?5TBtpc87UA?SL-k|_na!yF(ET}{>c|<!bc6pMNjZZkA6pm^;!{!spz0dLowdWmF!c)_@|x#%|8rJPC^8*|UZm$*%4zTA8BRYoy@U-paGX(jZIXDM&R@1=fb<+f(5HZmONb_ayVO!>i_!9)c=|&?kv2X|rgAPWBkf%i7&$M1T%boH8m9wU-X&ZZYe?LT$87z-CGL2G#=A5z=oWjg^quj<U7p-BAVzZmo5+VT1IR&sP1GYg2#Z<(G$V~q)WI4Jqx$WkSUpTL(%Qp?RiU233WJ7OA|-K4+#&($dm1Oc;{9cJ{aU$RDOyVl;TN#On;J&6kAi^IKLNfLVH*V>Y7nBw7f}b?jQQZulyqWI2MsBji2EHJI-98O57S%{CaNwjKLPed-P5trJ@q^mvCwfYndsAuv}VUo2YEa3zr9C+FXYrumw}xSq!60YxTLeApTZ8LZjzlzn);dOcp{36s*c=YgXeaEt5YnQDcy2e{zUzX_!|=teueP5Lx4wJlfY8uK$=T$^KoHPaW0eNpHMi?7LKy3S11j5j^C8+%Saab43{RU#ZCxNA2&&!N+ppCl!?|)b{a>fpUHwZP~FD!C(1xJT~ASpw_i`6<wc_u$CM>_1ig}7C!V}CO)P>g2(wn@8BCmob(V%m-&cWz)mJ|_A6Kxd_S$XEiNYb4Yyv4*_!y5Jtnv3M*?5+IQx<LdJFP~W+(ZN?09I8w(CAKr5E^hKHrF0a$mt4Oc<|AWi{fV>5&FW@yqjUE605ZDFoOaR-ttJ|+}h25aEvI(+btsRtXqRd+S7BTGU`(4RnI%_^2f`~NN3U)>LFgzQ~Vh7I9R->@zAhYHuD4wByX}m#eUsG-4E|*0c^mZfn~jxo@C+n@-DrxsZzPxuBh797L#hZ3{$0rt>|ZN<4&$K4fF+fjf`m^dIH?{MHu{IVwZYXMPk~AX{ohwrW)Q<f#0TGtc8UM2IOMXO-+OzA_Wb83`nH<pKL?BEZN}a9K%CRl?<PbA7FlmPqC;?AG>ojN!ke5JgW*ReT@kKf@eJH)&up_gwv|@uRj~1pD_g4=LBW$_0~ckd{(<gZ`8_SQYI)*L!4q>nM_!ws#w}@Q%}6qhMT>G0lWh_t_LG!_hsp9bc+z|jf~OtE^ab|)U84DIxgo|A$bY;z(DuFVb@N=02W{6{c}X~o1aB=P7))bVV7%lwc-{;kpq=O6~C6|WCr>$Fv+VG#?1YnPVaIZe`>DPX(rNu*Fb3j9}M6tNzjy&-dWtdRF1GO)tMrM`Aga6@e3?#_6nf{lMClNv^MAziO-VQHUZ>eDjK-!Ms&#%!wOQkN4Dv3=cE_xQLSBnxwcJVf6#ld%$^cwzK%xoE>T_~4B*!sSA5ZsV@KVro)w&Eo}{i9!Y=f%AEh~BsRrM5Lum_+!H!Mg(kwqDn2T4J6DI}}e-JuB0P^n{5s)!{tIhuR(?5ucvh8ZJSYY;veya>5x?D<iwzf2BC*m^9gPR5JA|2Wv%s33Vk%BZCq+!s2Zfjl&HR*lgI|2U1DR^{0b?!s<gY`oo8sya}0$^=cO2u;Gg>OfrC@pk*YQ@roF=fy)^G5K>hzCTNTg`TTV~{*h(c%GNmwju6PynDGG1RxHW%__&`G@LP6f>fr0~0ngc*z1~Bt-wj?Sfp~G5(wOv|}DR-#5HNX7T9wSrk|kFMvl2QSp-6Z(YW#5bMG*NsvdVZvAmY;1p#;KCv$fjKYSuwe|p|PZ!2(aM5Ai750Ttu)3-jo1CijxXsBGL->Fmv?<#-5K3M4!$%{7Z=N_+0mJO>qpcPt#-lJ9_4^QpCd|z*5uoVkLxN3fM)<Rr%bKC&*G-BO9z!tAuG*}s5B#7Ck~vzMe9iYS)*;{Y;Pf>Z#I2~xio3=b_fmEsOKK6O<=&!s-7M30<U3J0?HdyN(y<-w$qxWbTC?Z2c+^ub+@B}s5QRx~KcQ7weK1atB%TZ?jc)2#-mAm32C1O11azybjm1opap}r)j4Rb3H21iZMU^CDmO?G>uH8Z80;@_2lyPb${q1L!5>q#jP-D;KbRS;eM{;<!Hm+C#?<pOY`th4v2H=;x{`We!rvy$zoIOz_;gcTtf_=?rJ9<j8mu{t(lVmyPN*!Q-XEJcrkh!E;G{8JyWBu|U)d4p_(bEOM_9*ZOKl=oDww-VX1zmGWy^a-@)=Luzd#k)i#-Mf+W?on7BCq1^gb+PVmsYXMtOFAKC}bb|V<&i|9*g0LfD_roh~>lv=pF#b40)`%;s-P+{j5EsJkKk(v%<MKEHt|e4A}I4NmR}hM&8`@!Qx&qlAVgP*s#<$K$GH~w~{UX{*H8qq3FKeSp+CVXhEAD(f&0W$l{i9w8Vi+*(@EAcz+c#9jZABygP5Jf1$jiZ)e2V$ZK5!GJY9CrKTU7LQwTDocC?hRGl@$SN;QWki}nJ6MzP{_Wg?qW8DP9{M=M8@VXdhVtDz%0$)_7i=2w0y4kV>mjpo3DFmC@e-_RZR+*V9JEzcu(2KAyR}I+*tniyJNuG*C!{Z_aQ6B6B4mwZ!N$G>-T6%QB?q=EM9O)`JHX!pS6>ftgEXI?xvt$DkpmRcRM9uBo(>fjP2LVXDQ|M2`1&fHol)qN^X<X<x{J|@bpUKm!{};bj(<YDWfj4*6HNKGA#byWxY8$9bQiCY1aiA!Z1GqviyuNxgEZOsWM;$v$CzPq<-aun&HJ5v;qt;nK;+E0*bRd$lrJ#WSn(R_iVUJJei#MiIbXi}9K;O|{stL`#^WxjeLQVtv41k6?iv%cVp_J9#)+jQ)5)jPCVfK-tv%dxV0Eml0jPyq>FByX+OirIj(0CM&xG-u6s)7h@hQc7hl=)g%gG%JedUFK5!S&ve;cn5h*u)JStlDpT*U>}Ua}Y4`Pj)X)j1Maq@NI~>Mnzx?1qg8#h%FP$wM$<pK-z4w&L!D;BpzU1x~Vk4^i(<I@_JsA4mbAab-5e1_zokfu=U?#b-QrI?o4MAw^ltLowTu}dRk)IikgAv>C~qioWIp3<{6Q0{Ds5)!x@BF1niyQom7zN8t{rJ5~kZ|%`-()^5p!FoB$F7APh0H9@zQ;gRWWZ0)GFOecRISOhlRlE5ZaNGl#tBa&d1c0lkXXHqZ<Xik7u)2Po5|jEOQuPah_e7C^5T#Ib~^uxGRAGIZ>I>uoB~(8IM>2=Upod(SBf`3L!bNjwCf&sK5I=YHt^5GJ4)bO5S;S>mR^_ubG>dt%bd6W{o2DRgYGt!s%pw>;BugQ>S@Kci0!fy|S1f-Z)qVQ?FTV#^_yAQ%7Xy2<Ug!e8qgZde9hE;x;P<%rYk8VR=4f@kP6p=I9&FWZmf<Y8(Q^WuSPL@Ti_k3mbX3xuI{d#uHRa6#^n-o9xB`h9U~?wLaL5i8#hkYJ2yBSYDsQNcbfy^QYzpF=Hq4+-$imP|7JY%Hzcuw0L)YX$+i7v8WHLfJuNG;afjQUF`>WiAKU_JnV^NqQy|#b^s@(|a2J&XkWdu`;>@@VKT(TAILA7k)$sYSL}Uo8teMrKU+yYh&<TQ<0zIxEiVZ%GX2(=foV$<#RGsD{uk0gPmn#1THcZ{0_C|FN$>~lvhiFv>*}EpBPjP>m)3OxQi0IHZtQ`aDL>qkq8leR4hul{!*p-h(d2E&r1|k^)w4SS?J3v!F6B;V20)!c9!9XdT@XNtKf}vRVs{EiwAFD4@Np6apf@ZEz<-*Y3fhY<F=fq`0%_vjjQ6{d&X4ZF4oZCn*hbmW65~Mq5hPAK)=>B_4!`~v&~_nZy6YyS|>&I)4n7-lz@H86uBNspTOgNJKLxf?kP&i{S`_)TUzg+Wt{r7MjFo-sKs`QYc&1>)K5O_${3u!#qyOYH;K()`#z&72`x8lC4l|lgeA0sVpjRpj?h8I6sqTj*lqRwAfH%+g3?nR2Nw*_CVn~|9u26VE5DHZON;z3)dv;_kb{{JkuZb(A;9#F8-88wFlf?hxeUggsHrAKerzfNAdIp?xQH|s+Qx(}?}-9f#dFI3nDT}z>6OUTG+%r59NSr1d{--%A~rn{8Suc4LxBK9O5%wo{mN~l!AAuXX}CyB(s**TR)a##CL_(qIpud(cYR+$cDe4=zQhhqKBjAOKSKn3!f$2jb8M7cVk~Yt2ITV3G^43h!mudjcK+u$IH=Qax;QM&Ybq?A?^<w+6m<dcW<6xzLXveIA}}4AUuQrJp~sz)H>VmDCJ5(R0Nd;o#ZODz1WquC0|SeiQ|{EWN!zmE;x(!s=!XUFd0UcCkh)Y_yFvTBy<x}$K2r*O-Q?a@E%BtEkAze`*lBkbY;cg&6HfQ1Wdje?7n$k~t>R}o^dEd;g4^HUe~mR^pWS1K@pVh!>=vHYHV=7IK>MzW2>U#c%|D}VW8$n<mXSfwh!f=!Y8ct}ra5eoiY{75Zn`+K2y2=Pj^tw=)=ZUIoNj%I(BW&w$lh5odg`PiD(QeB6~7Tkx@fYCTn2~M9Ht~Ks$Fsz82Qc4NFK_?^Vw#`f+bLi>`@TRY_><BRp^!r>RgH<D(ANG&oC&EPCg`=iKHRMi=TB_V#3K;=;JWEttB!@Gl;wRfGqL^)c(nZVsce15WGhG_IDfmb(7rYHIZI>Hk-$(+5&|6bStBt##Qa-sAGLsk+zjdqA4heo;)Nql7WrWsb||bYNwZf&4GsxaS4sL$0-Svdicn$t{}8m@j_GERK<_PDMWtO;<?x1h1uBbz`;WdvXb~}4Pnyx?6-wYT=q+bOfu$67C%hVOSTgpV1kO=<JCkuGs51=<Wc-&;qlyo$I@e*=0xYDHuQX)sb1X_qzo)6J(Tw;4gIS*rj2q7ys|)v+|-lDO$nR8#maomFh(-xPTXkgxuraMwa5KX?iRT(75o64#9rp?$7*QBv`qmeC?eyV<;AAh47$sR4#4&U#hC~HdQc5X^_qfliX1SPO2Fwn*w%9Y&-AyxJgfO?PHbn8@A5d{VRPwqRl}xYz!D0b1+|Y1Sb9poB4GYAWFGPd?d}%cz&?kuIF$VtgYS=!z0JI%;m2-;J)^m-h9p*okN`Fg@R#_hwYESwXhg;{IsHeZ_oIO7f+UrS155fz`oda}N%>HNPV|-vnrgkPcx2R4l!XXrjPnQ4*c5Ml)Ha+HRe(_6OfFK=^Hhngi1_)V>as<OC}Me6=rIwP-ZKTPFNRy~n!%A-oE~`MM6FNgDn&8r%9;`s2Q4$;aM3EHk|SqISVI_Qa^irLqv!y8SJzsA6>+S{)f~e(Fz>QU>tgJd<VF=F8$`mMs{kOe)6HVM_C_3Tx9j_2fu+Yb#11jl2<Jj(!Lm75?A&4y18S4zA@}iRT21-)uu)ghy^HywjsnOE6bK<=&wuA~gKFMYt3}O>k$E7z@H2J5fnEvVLHz=nIs_%WfDHK$6Pm_koZ6EVU=nC|vv}dOWW#oI8;g56ozH_Zde$GDPZ2%D)s&6w{c*yIbC7>z^V{QflYqMa$)Sf0Y&Fm;{RSfbN%cFAMQaY2AfK*>Su^n&V&)s+^AiBWNf6!PfI2N52HJzXZDq_aHcQQcHarj@&yi9B&RGSb_wdW_s}mUUVh~PKw#RX$wC4olz1?*Ii`6ul03}2sw;l$`!2M6$dXPhWp8;#aM(=8OIL&*rNW+PO=0Ddc)9J)Mztr@ha3S{qAcAL(B4B9Zd9rMdA~Mp}^|pxHXteL(6(O63f4Hl*>h4otNk1(1EBQxJ>~uKdaz0cf(}6vZ2_Y?!OVt(z3ld}se8=t>sNarcOqE9a@!9BtLKwtK`*S!RYwJX?>v0NkohykqfIHci<wP5=(*ArEUvXu-j11Ji#xzM{ZoMdyAz~gz)Pp`IF3rIzWrv6lX}^k0CX2uf2o}a7SQz6RAjZ;rwV|uJYMe2??mt17={U6OBz;Ax+a%{*hX7&X<gNL2L#8e(cwLy~0Lur7kuS<Yf|bpe%Pgr6OFCfFq7Ziu3*+q5qzpWN6_0>^ovhZ9`Gw1Ymbn*3V&t;$hr1-_>6&A<a*~3&-HMhvvzuYQLoojcdSq*&0-g?&s%YOMjtv&>Xo*S05~Q8|y+z;EPy+ZyeAC<EHz2rc`f(~&k$5qvMb>@&bJYSL)UYHh1BSr*a~SX5MWCYiF=<%4zH^{}%_FBD{DMLBN8PJeP81kFO&0p|YL;=SI_`5sMy)4)09&cwGdNji5@tcU3O%7JG)QN}m!+RS7bND?tr$d)7g?ZsQ_6PZ)t+p8wg<B<N9567DygD6U9&>G!#LBF7B{K3jkM-+<rpIDzH{M?3@7EAmfqWUd*D|AvF_&>l)-v|8`Nv!@Pl;*v<=&S778IA9?iM*XqYoauDwT?g_vhkEs!6qfKj6lk#AQCKJ-_m7+}!J;I^zmW(6*rp{pA6839P6rr7a|HE7So@S45AhyJwOsg(`(birjRx}U9BG18Tt^q1Ca7xn{Jb1{NsL*Qn0$6kh`$ksg~GBFVGbYBO9$a8NN+d}MMyxv_UzXGguM)e`$8vgEHT!Yb9eC)^`bR1fp0>h0NA8^DfAd!0aSR<%0hUc2;TCOF>M(G^~9bMmP1=U?Lj0K1$?ei_HU|ADF3>EBGJ}~HRs?mgxMua=r@_cy&opUGo$>`1j`;YYuSkdEvgWr~&aa{SXGg)e;-LNQqEeo7Y-2#&x;HHHQcv@MLVBz*#dEKrr<i(o)0n&URExmH!Hq`X@(k!v*SHMX$NMZxL=M59;&Qk4(&pAtJwQ@q$kCLO2kq{LlMu{dEqIijuwN{Fi9l0}KRJvw{obqr9F(EV>I#v7i1DI=eQBplzSi<e2Rz5H=hAZLrQ>4FT@#T=x%tk->#taQ!PfnYNd_-z=E^3u%n4W+3<iRJR&-^}~`vJWCe$38}EyJIs;@S)6Zd5oSuOcLgBQlSu%^w2^r@yI+&g#(yW;Ql<#Bu4u^1*b!e%2tES9X2_5$v3@?>V$bQCG=gB-jVJD>T~+ZtVSVX)X=DkEuh9Uj$|h7z%|^G86(;!U2UfmyAG3C2p$7dC}(Wk$Oui78(wyh6yZhVY}#q8OcqT1j;QlzKf^gYiyW|8TK(;-kBTXbigjuY||I=xEd>ge*~N6r%0pY7fSs~QaW@%XB)$Z@oY0X40C$*d0{Fg`R&ss?!M<PRSuS{EdVpTWIZ*X^1vW>zTmp?IZdd0{Pzixj)D~Q^V4b*^7?jRa&us%k%>~gX21^^syQt-;tIFlOIl*}f%M9(v0`xI+e?376mUuoj1XPj+8FkuZlzj<B{A78wJ6U)%BxO=a=`)*4Uy0AtM`ZGQu?KJJ>?wi#p@{(fON8=_i&j1vMxFnS9hAxn|x8t(y*^2;S|;SgbzIkdaIzBm_BB>#Q>*gHJ*24OJ8UZREnvd*tHsrBI}z*Bhle5ga8{ta0YH&lzy(rJ<43KfI#(Y{%om2hqt^VdH1xXxP`oRPmv`6;t)$@KQB<g=bcn{$9+{^uPcGM>oddSg~~_Tj41P!iw_vcS=q~;-8h%M)O{`kq>!CmQV$}){A%ttRxFJx$ZC=q%`fj$lC;*$HE4S^_<o850@U3yw*tyIM2AEvT`)^nFsE@aw>wL}O-9-cq7n~4LqoptS>I9r4)|}A<~);hso%EnZ#w^ig9~zkT;1utgt=xylN~sOkyHbz&)+w8C_XP06#a~I?Om)sxUkLLdsMw9RjfV!i*Fe?r1UR^<9glO|6!eW4~?NZ<&RE|WKmtCwnKUeM$_~(Xlm&;%i1)&BJ-Iv^Q6_AxZ(agXO4$u(rokBpw_6P7_YT`eqGLN=xzatudEKSxvZ7#XR@?Sj~{PgO$^mq;|MCas`k*H9CQ(5krm-Q(aPP^N~vrIl+#AB3WHOrL%V)eDAwCZR6J0}BQZ?@wM}Qkz<ECRr46?-JPv^zHxLPLnjK<x)$0-S6b-O4QUAdk<Jvq~zYs}|*4Zqd2N2=ne@S@G3hyBa&yDA_J=FGIvJLynH$uB1qSF&SeC0gBSSgn>R<Tr=SL5U0omPhu6;6Ngsi_-Zj1{=SAq?Y<Tcq1Hl~`dDGgH}nlIg8L;F|Y>PPcXlB(1;);!YT&b4yowH2WAnBP;p}A9NKm#I1k6>0s_Az>ylgVz4>;EQ^BhES%w@R^1WYJNW4XwU}$Bj_{3E>ePx#&O5(rNrRqGQ9ALj381A;wMy0tk!+QwL#}g2e$W`qQR41B5eV9lRO=F(6&zygaJ{rr>Q`@_3~HjYED57Y!guWx$CBT(?JRo7Snzu0&sns`mxcVw2<zA4_Ix9_z2&Yf!;*Plfm-anlz6GV(>y}nJl<E<4X80Lu(IV7IJEcFxpo3kU80$-CjO@;aH=nPZH~KXs7sLd-G9s<F`p{+LVQI<`Scb6bWvS0oP`y#Kk5DtXvRPeBA7)W#sW8pyvhBQPrp@bb%~d#=-N^go2e~vH?~OZs`MH**SF^~c2&wFVY8)4R*qN^+NNGxmL<$_e4r6JV-J8rAYtsvVQtkPq^d^X_oUrACpZ=0iCISm&+0>0F>jJ+so2g&O1!+>K%}7zQCla;8dOjbuENV4nSs*NiUQWps%C!zyevVA;x7n^6MDPNN>Z9_ZA!7c>vDUL&91hT0SK$?QL7aIdb<zu52?pILVgLeKsu}_Es+Gjj*!8d2)#xFG1$rftOHEjUe0;&j<=v?-B`tfZV;e4MlRp;ZD&X=mKcuJLv@V8maG!v{j}Brd;TLwhZK5nkHroid8vDKZ_IqNN2+kganZ-AcE^h2)TX+rtE5mK1Q#I{Nf&+~cY-NoXH#J2D>iDq9VRxRjw+&=sZy|C_ptefP$InN@yuz215)MAB<R6wUDu=cOyk*KT(aMK>7g3Zxp8rU5$A8?E-}K(Z761WNhO%p0M?V$c`q+JT?#o|DQy$q15IP}q$qnCKmS!4f;p(eRT|rBxE_YlPv`sAt>N5WL6UeR<!miCAJLM*R|*O&rOB%{bgJMNU{yWz%c3{2<lCzRYEL@c4xX*cL-&|S=4F>&`7oLf7b@!y7~;+6@V&=pAq`ZBWxZN~C3-2yQSs5evro^?K}hVB5Fbb6{boAd=X=;Lu63~E3W8qXKW>X4`>zag38R!?Xhm{nhxT;cOOoQZ*W#};8mbZxP|lf4BRSJa$;Rlie+6PnCtF%Mec-_#PnQ5mpEq6&3jw>2ra!W%EMjoCRvtF%9F}ONpaKu12+)GEacn&|4-HsV;$Ee}$9Y*>mq%*SuS8po^Im7-;F~RgVugil^V`7qobsa2qSKwd6dlW;&jY1#vN5_gDdMItCN~#)a6{28t*{A}JV_rR&yg}G^FPl6ac)*qyknd*9Fn*vKaz<xN&H{&X;IDAa69TY=^bd&DQ$Bfyfq6F6M_d=UqSKDC09?Nr&CoeT3O3L8@@pFACf%h<EOK2t6KoneOu2I16*g!KWeZjX(MUT^Rt#lG#evAa!YH2ic8}<1dL8!rx(%i%n;bBnc&3}=#4=mFY(>SXUU>!I+qYc=Abob#our$X!$$E4(OiV_S!8O#;l04G!Y5?6`P9ixf!kaflG|{^l~M5$fTfzAvx}7bLgKAo%1(Vh~c{jfQ9Tnz`%WgObYXSBIYIz8Ykd5CE>M^rktQzOu#hsC3F@r)Ec6WLblFICVY;ao8I9l^8R~USU>J`N96q9lQ%vzxs5JJF4SwA!c$A~lv@F4OHsIsvC=vW+~S36=++Y;m9ZYVw;#_z6s$v(7H1i4%X=krWmkFYD(1Z<NYHk10TK{}**7F?{;QQkd1RDG;H(P;L0?MzOZVo27}y2|2`nl}t>*UH>Lv(d@CO)MUP`~mxXKH&YKLM<ZAQb!=OD2V34-%AAZd54wP$Ol>uEm<HfRM`*g1*NraWQ{liSP@`5$%ldv}upfb4n1K|!_Xi}(7P+j^ip=&Vpsr2u^znJpuIux;kkpomanfpy^aKa+wPcM`J6+w}6vR98W>g9<Dop_ZzqtB63cES8Uu@lef;U~?@lFaY%k{uK1kr3IB<p(_BGC+0y*JZwcrmMJkO34IgDQDU{|$*PP&aGcS&nsfTT^UQ0?Sq_U%3b*~~?7-a#S#{;Mtow#W|14~*shT%Pi3v^H;5pJhS_<l_Jg7DPd@n&N4`$aK!x`}|_Gsn<y9zN6T2b4UN0q5VG%4<_XVQarQ(is2`Sv2l5lSNKCREc?o`~BGu}}!oY{FFy=sv+8UO9+l$JT^9@+gV5XpX*Uo|V4E*T`BF{U6qK69N9ZptMWE2@Ff1?Kk|jHg!A-`_}no0DPkn9HbYfz7CnF^GqTdSiSsasxC*;`aCLxbG}AIU;c_1VS0phyS3L^r7t5+IAoz*!f2yj;g%9V$HI83Rpk;_SK|CwNvA26Adh(VCNP6^Fa+x(>yZj?Mp2#L#BpH0^yND--D)tGIBsp~6V9)lg4h6c5pj<P&P*`kX=|443A2ru|JLF^h9vt0$12|YmB%kNe^2{p!qE3vg<f^B%p*E6thzKxCW%%RKu9R0k6&3g<R!?0`Hlw!8vp`7p3=2*sLA^?RvjS|uuQ?_LI(MDTXq18w&!8PBV9+0Q3&tX15b>L4v8~0?r(iKNM8n3R;5rNZ|&(>Eyj=zlFXKnef|tzJZ}(m(t<OEq@r(&H@HlqJVsif1U9s-6Bvl5R=gUJth7&zJ36n=g(W0qFd!dzA61J>r#xjR%-!vPau(vJm|{2FQyj9lnXmM(*VP{?Oe?gtf*6o6(KBc$BnZ`jDo3qfp3L#`4W+E#!%!r2mqgl5?3lUzErZrFl)UNT@cUUEQwjio9-+l7foYSJ#VG4_L^Qg{&c>#g+ByPDwR$r>+Iybdi~zy_I#m&Ce12-J8KO5EF_-(7XM^UnFXM_rjC#NuQ5~|qm#J^AG4EL!Te+B1Ms&P@3vzI_-9O{ChUG8f*2FzhAa<;|-<!Y=?HMzYW@&_KG1PDb$BRJ!*%vfyYs-Z)L!8;~srbHagw_8z1y>&Uh)BT|ECv}tJ8(_~w~{&OG7Uu;;ZTiKfm`k7+UTL`JIZ7gFcj<Iu#XxBB2~x8LIzD=+VI{~<)vy#k-d^qh@rrr;Fn}I^e*+YLMsMx*gN&@AgAPwLVP37I1C0o`m~?fo*N!Wt93*;AObNbj}aoNTk}P9@ergK0%Od`4dLInfaS^j8gB;X*hRt4iSyNPhe9KkiI4z`P$(tfH-58Y9qe+lU%a7EXOe{m8*Q<q6(eW;mDfxB*MduHm|k@q!ErN&t`p@lsCyB3z+klnP`Wf5$C)n(KGtl>@aci5Ez6AyV`#>CfaMfaM0w7DkEJ(J^pOOq3_vQgxs`W#uc<e1Xd8qxjO<=gx7~lfuJ{&^1MJRfpIm)GU?P!9Yx|ZeUTv(sm1-kjWzU<8S@MVPS*S%Ah7aJ)t(H^-N*;~`hjW%f63{fXwxm?zJOj4{mR}jx_BefE<I&8Ww!CH6pBl~7@u~Gb_Knic2>oPu2N`-{)X}|@Y|a_i;A^LvH?C0`!QI<wm-Y_}_~m2W=ie^m`=pr1W7s@%*<RE`Q8M+grDxeAqkq3NYQf`2LQf?%4(gWUbU;rp{$#^S)Z|+o*I!Z}3<={&=@r>XOy_xJp^O=WXoV>~_A`m}<daLbVpdy=|G<(zxZ2)_0F+M-1sCK7r}LmWfO~F?>t03B9>!gDRwcpN>QlY`=$_)xvGiWf2>`7Sy6t-z`a3Axl73ak)kZ1s<Gsx13BiQflk@JZd22sIReNdZaG^L<wjli`8>`bYn=25ebKz~Sa3&&mySGf3?(;?F1c&edMB~5RgNdt#3zx;6AyXZoObU)X^qtcS0zge^K@1DC`rdIgBM+Pl<?4L!>-(VE_9pshG%%~1y!*0MM^(AjV-@hu>1ll-`d`R%c)8N`mv=7({CzLf_OOQO>*we85j8z!AL#U8694|+2jv;IwGz|iV`dXu8Wq7p5A9ZNKyqn#h>ta)X+Ct9Za2?N!$aQ>6V~;P*To2Y=9D^>xrVfWFx(aHoRgz}B*hr~2xMR93Nuv=+O`VWje!wC%CpAzk7YSF_H?(Xyq9~G&nZ9-7Rf30Uz^f?_eV{Y^v42Z_JJ5a6zHf{Qmt7k`3k9EEhvT00j<%{kL3VDREYKzVAI-YO@VilU`|_$NTdey#2vzoGTtK50`3qSy9{LuYpNrGA}*B~BeNDudM(y8H#;k}j=Gl)=7)INtiXi+flSCz)j_DLQUHzkz-+>l6hXpTPOvufcY2c*)XlX(vWN@i%g3RS>C5&g1JhLexgtm*=|-%oIh^rYA#(tmdLoD8sp8T+NEU$DTay=ScYa{;QVa#kBkmkaKRdjLqafu(g$}XYIxio}pgs|9F))XMX=*YXIYKAdO7X}ZhK|J*hJ2O0Mzp!Mji#~OY$4;CRNCxAFfA%e<Ud;?^~Y<q(|ZyPpue~gvKrZpTTjnBSg5cu!tF;1J+Esm8^Ztxtq}q>qs*U0OL8j7%KmI9Zf1GH&B~EyA;t~d1~X8h{jf;YlDE18wZ|{a-vT8cSB|Kkd=|<?U!bNKC29=B+-4eRmj8@ZRC~HU5Q2Z(-C8Qt@&x3bkZQW4X1Q`eH!|K$8-#3EBLnQ(YaCEqVOXkr#%m1crrX>QczyxVkZv)n?bS0G5BkH7FMcZ0kON#X97w!u&mu9$R~;xi{jfi7`g%fGD^iMlX64<GQM&#pSY{TjG#@2oFtC}J>P6`X^u!?ZjjixmwDu9qOG`7_={A#CNem?cJUk$fTc1kZ5GSzX%E(O%$<2~5^cF4wdPw!+!b;VY1<08>B`6-pj{lOvvLxkE#FQ31Q$If|bFVYbT-)XU%I_lu{zlIssG8Ez75b-x5l7WDzP~`W&Z6>GW1ZK`Hio&+XRe`PmTsh6A32nba1R<9WDXwjLz1+>b0O&QS_@Fqr%Zr>z923O$`uEaxxS9K+5p_#o^sF>L#)(`v0;IigbR)`o5t#hv%X~QD0&Txq77<C>SEK39}c1P4O%v`tW`w;(gk=<@SKed1Wfd8NX;}Ks{ImFo*a&*N4S2u$qk!n2CHzWQYqU+!#WVB$B_Z36JvR@>AD*jq}Y;ia1>$cD8o10QaRmi0I66jhF=ttm5wikiy;ygy5gw~(XKGH`p5?~oI^<b1mRWEObh^?d^oKN6X`VIU?LrZ{&EKS6XPzEWK`X7?6S7qOdU2@Y7cN}pg910T=z0zr8qGhGgv9liXaHc<q*`;Q$U(2)wIDA<D5j#RYJ>QnRB;QG}6?EB9yEU_C~uMWC8*x{9n<kmgJjHTmXz%(bm|EW%rwk@7wF~7+IL?<J5p6zi|c){vDG+V2Ph~I5%H6(PwNs#($p48R#HGiptW&h;RNw!BDpy6CsS>yc|^(c5<qh_p4+@$KpVN;)Y>uAj}@|jrSt9-^YBzBo171CHbsZ+OW~=m@y2^S(>juD%<Ni?(sl&r~O~G=NPta!K$GNy)?*~xR2gQe2-65OFO7dW&U7bO7%1j_uwREqu~en<wl?uLiLrRCCGh5yz%&Vvj#1yjMVu)ILB{^X=EH`Kp~MzsN%|{3gkiMmF5c@0|M{?uFZhqz3ycZV@`*@Gy~Bq$qlZ9vAK`=2`irSEnq2{ei-e8pymP-Sx4usyn9FTL6|-jS+w%1X2;%x-;a{9D%pG2RCAFl%z~b1$ky6`+~lo*yQmyQqwfoFICX`fR|($K%{>t!h1<NTmDAV)V9!<OR+-S;Cys-*0<!OEyu{p3R$XI^NVZG2Z*m?y*ayB_ATMlWMUYFIo7!096>Ux%S)QtDR9fu1t#oMVs?N^%ioe$yS}c1j!P`BOC0k8W^#?MZHRhqq^0Gw5YevQ$6?X(4EJ^amJ5W0Z@>XEo?Ec8$`jOj!MIlj>g*kBfjAuyc=7WonFj`D?5e8OFX2#BS(6_$j)0!{_Yjsp4oq^Cn&nGd9X81*sO*YJ9LmZjJR&8|g6M))m56RdS5Lj$zzuR#;b{yshzI!?ApN6O>o0+%8LB5yNnp5{~9QllG?;wzz%chEtLaI|HFXSCdzXKe$@GtSWvYX{ue<dW~0V?H0B{?vOC^?WM3=9kmz<|6LwpnD=$MC@()ZTseMi<o=&1tcJu+~}wzyQh2%*>Simq<c(@SqzE@=`fL0!so{0+0<6*UPmNw_RO9qy-m7@90?O@-@*rmTEF0n)s*&yD;#|3n|#9)ktd<XB+l4Z+N$8F~3F?CS6;q7RTB+WJ0AXqM2;S=IhDWwUt73>+;m8dQ=|FB1$x#%_?4KQGwMp8gh|IRApP^hobGB>1R#@h17r=BB&G;5L0R})L^H<EMQ<@VCX~WDF!E3SNV1-lm1$DG8|1NDsRR^<9`$oungG%1`E$aVFAR20<a(g1_wSwQp%9vz^qLOlTks?0fLW6ubD<q;_`9L1%9yPg?Yft8fST+Iu;8~<UE{|(VRzQc_a&w#>rUdWKd``;Q?{+NEn_+gN6d02<+k`!x8}tEFeBUq>c>aWeyV}FnAQeuz~q1l?NF#)By}2mrKIlCourQ!W=CNOlV*{9~ln^4wja3BWAPkZsj{2BIdz^#-q^zv3Vh?*T5qJjf}-l2bCh11|OW)d+3XP+V1M7m%oU&P~De3-%4D*{(0_*YaRAqFE0J#)AZZ*U#)A-hnxQFzEUw0FInBamp0?y;di<(%*SQVTf6)h`}4Uou3f`i>{MNTSI5p@+P^wc6MG#hKd-jc#Y}g+{&e?W$82uC_SD7tOI@2!6CF7ZSO4N&M)bu*{L8z%bZuu&U8$aa$cTro$gH@wIgfSM;`+^%{GKb@7kZ-aUh4Nht7CRDCim$j>%X!mHnJz)-63Z7t0OWdqp#)OT%X((Fhp=+0|W%2=$gFx4#HAIuD0r}ZsdC)J_L=N*nJ^NXXkgW>4bE#H%inO`4+SBEU!B~3%9)SR<Bt=t+1Oy9Z{m!i}+mAJAOaS>cw~vjwRFH4(Pa)0?cA$POJkom}?+r>=-XbS9p0@$hLQ?Z7JodZX&WL&&ILOUzcDwHYIfMv0#xQDV512;a$?3@OZ(s$*GiWzg4SD)%KWb*|+0XvYQhjN`!iy>ViY<;$rc^%^`Jo*xluQuwNB06i~}<^RwekDif5f>m<(`Kpbe`93m~f%X7q>*X*Yd2f#*ic<tP8Bz@IX9M5P7L35!K>zu@;X#AD8UQZp8L@L4NmJ;biC&$Z&$(9;N`Xo45d$dw`sKs_!IS+QlD^4<(jZSq*$EYv2ig>EEy!(Ausfurpd;gje>0v}m!V=`*K(%xn9Qu^EIF!^&Y+c{jwpRLJ>D|Zw^l4|aJ~`8*ul$@?E002h!G+CYeLUXt-d4v{ed3pi(6KoOvltEMvB1%)yJ`GPeBXbqcl3q!O*t(}Oujtq<*5NNv-09UMgw9M;-Wh4=JCMB!P4=t3y_3i7JMe2j}N@d>pUVO)<vlYHb6WU78J=g9*5%MoQ;j<*_fE%3%q#ja!~*)d_WWtm#0(rEZs{4$bv|y8V7;9b0QX43$hc7mlhdj5#Oh~n0?#Ng9Z=-lTgWZdCX>5a{Lhj*J!>$yl9Jz6mY3Ip;C)wLxzuMf#<UOczsKwjB<Tm+GV@Z=9biXHAcrNZr2jCx`hylc^l7?=D>k<bTBs|ZD8~<prhlN5EMt~{-VWMNeUxFjZs7UydZ^~qLkfVV6i$Umcqlr2?#{{w?98Aa!HTT1WLa@3gi;og{J1;<SHi5rtQM8x>cp;%*DYCoUl|@d#ExI(N=9&FGYrDLP!D;pArfGB+_G-nT;L)@mDvhq?>Q4La;409Wj-vudYwaHW*FArSkrwm7d8r;bhFfpW7Fi8ttMgM!6a#N>PbMYCJ708AelzD3c5}8HprRzBq-NASf{)d6ldW1F29#NJ(g4)hg;W3_!|VC^6A!DBr1*Y%>@vZ7Ws@NgklpW{5TNm+ZtT3+03#+DHOLl*R0iU-_2wf<8(}!W4)ZdP!=fS7qNd`uB#Qh$CI4quFFM5&M<Pj_Iw}@TPsDW_*9^s=1~{-^C__wa=Y=#y`g~-IbAhJ;N-v^!A+pLu6Oid@u<9l%@B{N1YlX4;?HTDbd!^NAJ1xgoWalb4F6?L-%!+zrA}A)fq?}R8%MtBoz%RB0v-hga{BIP$EbwBtU?`pa2FE2`Uf(0)Z$KDi}y0Km$B@5IKmbU=YE82#^6BR6wAL2@nJ(R7ijTAs~Sm6ae7>ilhRXNU#Yga1h}D!h;790TM_9ih3Y{1P}p1Dk4B22t|VaD(zPO?T*Z97By9cN|}wt$%@~0xx%f_xzA|axm~vFIp4Z&vr44JoO&I-YtVsgBR?JVL3dW)ttDP}d-`k4&4+%1$j(`ElDz90&(mJaRKD2J@z`?7?^%cSWw@XxSLNN2<Ld8ajCaVqqxg6zUF~l80S1ziUQp~9#>(25w@G_k`KWGtm=;l~COuAyI1Au}L*c<<9uge<*&re5s@%;93cYakqwBizTik9IO2$NYtd(1-v+JWTChla;f!RyO#l%R@!j~NJYBgI-n|$BilC5|+yVrO`+EKNR8DI6QB${Bp9*5mCp33Hk*jcmo*?$pY;)Tp<C(%!oq8yi@UER~~6=7B|8`Yz#*KJJA)O}@DrHRg1Hg=M!iwW`64d>Ts+Ma8248}BkQ197&-j;A>!_cjFoh!ZTwNBb#`uLKA(R*y}t;0r#ZEjYr++R~_t8*~7ed^q)YZs)G-cHwbJS}A1<!$#U(h2u#_-UlQ)?eK3!!^z5&$Erj#$Fydzng1EIIfi<V$w(jZFPth{7lpB;}gLr^nMES?j%0l50zt9!C0>~m-Vz4cUL>LK@1CFF@KLB@%gQ@riRR^OBdCBa$u^(9uB^=?Mro`IYoEW1$6<L1<gGVKpdxm1{Peu`nuH14W;YtM30x(p457(H}O~=48{XSWc4hSW1+zOx(Sp>%kG*zv^{oSmOakIU|-kGJj<khnVMx``QAlx^>t(xSR4R(0Fgid1u~HkVa@wosGh}#NK(^Rd>@XAs8~5oC@EOMWbDJ-bVdkOAE0=}m6Dv+*f^eE!~!0mbh~?&j(Lg{1kRa9*hQQsBl2KE35%`Aa39NnxU;~!umGTdXTkGOSn?8Q_Jvfv!pplCdsLA~6k3r(-vN|as5EsdrLijzBtZxBKmZsT6ba=4c{ChoftuDG6e7yg%a0?(P$i&gppJ6L5k&|F20#D+06+jFP#olNiPZf@zBvwTUv>i?jjc3c;EeILmc^0kPL8v_!ZuD5!5w<_nMgDOW>d&bABz0((@V95s;1n)z_ON*X;(I>jcEt!uE9qEJQWXBXHKIHP^PvuiMp>q3uVnrvq+7Pz-I9Kz~eB0)*V*>vw~f+jw+3HgNqoyA2Yy$^~0KSy;0Q0hD{tsAwrB+>^*4~pJjg0{6jsF!fr=HbGkT&Old?tqkliQuehmaqN5th+lWl@KCh(-74%8+{Q=<20A1kwtlhr4R3*EGi;@Hv0?Nv(q@Fy=u3qg~=tFcG8KCGj6O5E%q``4`DrrB49u?%LBgeWVhfm}Mx>A#4q-Cct<TZ)AG@jfXK7x8wcZ?3Y)p{@BWWe>&{j}@kuroGZ03Tkdudd_@1tPP`9s%m1Z&M2`3mG=t(Y6qyO%Y#Ug6F1OUP`$^$K(UePOgyo33*$pzG=%&aK5NU@sb*SEus^7*mJ2V)X2y+Z|eMJmcyctEQEyvPLH}#6r``vuIK=WyMiTX3Hceu+*y_6Q=v1Sg>GbBiCa9{yP-^P($8!44+bG!!_iI|Z@!+c5zoc51_yQN7ET<x%fm!ghR-s(C$-TGAWC2i*^iM}AeyeZz$y5+Q}$L)umL4Vr0+k}_0ja3>?X&W{SV%m23E&yI_}s*?-CWYi34#|8Iddtj0}Y{>TT!%&2vrJjY<xW5LVUqqs0p!d=3@HS}1&qai8T`*}Sh<ZEZu`tqIvZ%%nEZs%6lu8+zbmPoRL^Hn1$;`DtiC>ADK(u7+F$_UGH{V-1k}k@{$`J`O)=#KpYvwd)1Ina))JQqwxW4!g2Mi3kD5bB|5-b4@3^K5U=;dw8;eB=9)l+Lz6@S6{UM1W`_2yQC>R@RH%FkX(0FvCs`vITV}v9zIgL@&eLb#P4NpDu$NfbX2Pmz3;}cF6;VMUe()x|K3dbB#{qy;s(t}j`M&l3F|ee>AIFYs;ZqPf?+PuqqaAAUos4=QP_3$V`Ia{g^v7){0+0)ODN%@wt%bnnR_5Iv`qXZ5K1I6iTN{-j2(o!J}ToqVWSvwiy<FNzc>u_>4`2>&_BgeX+!Zk%Ox`js9q`RFz1GWDo6eTw|DLWd!XveqVm1~dfJl6dDQXYu9yZ%R4|{Y)8A1c1iEAU(upk+J2iqNtSnzdE!8F&Pt(=2%E#?KeJQDt#&T&Bf^4byhC8p>WI~vx969(H{GwV>=dz@R|6=&rVzcl)8*=4RdSd-JSOW4oO8{T<3piBJ9k~*PK&O-s+oYJ0ngI#Z)+ry$$KZ17>wJ6iiMv2$Ocmxat`PyVjmvYY0+?lhMxW0n3IChm15=yhice#}cys5<Q!S1s!wj4Iu1Jh08C#W4YYn&TmlZjYA)=<NvLHm#!;9TAn?Uk^;;Of49T_ebu+c~2vkMDwW0co%Yc$?q-VsUYz+Zbdi~l5rHEm&{{(^!TWk!4IJH1P|qpHomsIc$ltH%PQy7YOIxjpMi2qVQ9!3=Yfgn%U%-Z<G(7u#8nKDHcR^%xV;-!aL4=h<)!Rm{e;Y$;WwC22<NvMpvSWD|A)g1Mu@AwiSdH|z9mJnx2(snO|0$tKw;XL14o^>~?rjJtY=iUe};FvkH@rhNS!bE}L0)l>nvkw-U#jqc<`brodFRW3+X*NKNAoH3I~b@Of|%Jv*Uz`}Gu<-+A?SfOG62MV3aT_8pdfk6Clf3qE7@G+gCqWCERvIlF6z(8VDEBgeF0!r~y{>vn!8Qkl*F?d!aqrRnm^-MdK>W76LIpF);lu;TZks<c)?ct_<519mmO^ePZZ~fOE06hyJoy|yQzan5QU$oVoMKh$e;zMpk7)^!Qy#9Ws0=oy~)jn9R*T(oe-1RuRyJOVoEDY*{nC^|hNaA*I)F7!bUzS!CmFAenDbmiHwo${tx5DpvkLsL7Sh&iW<VP(x%uG}ACpOt=`?jM!1>6#R1O}a=1+6f*%_|Je?nxGZ+wlprp;AB@h6>`KX<kdiC~xT7yiu?Z79Z?kq=7<F1H==6p5C;!C_Lp)8*?62CU1_B70G3yitZ+fs0Vo_7I|{3HR-_Pibiygd^vi|S%?*j$nB|Dx_v6YJ!&EnAK_GfJfy1MBt!W`eKH4Y#`>vJ9Qyi6qMH&X$t4G!aTZ|wYW>J5#*Q=oe~qhNhSl+Bz6;R<J4m{h8aak*t19wy^0NA~$nl8BsTe}^e1VK9*ARpuNf2ykV7@bCGBXvhX3d~h;Kzb`N(tqM0~lB#)ZB^|#oE;~HV|7m?33sAF>kzK(>1gK_YD1FQn4j%kx)fXbPhsdcMJOa3YE1PAVUlpLCll;r`@MRS)}EQ%!s}=LycTaL5DH5f7SkX&2lp-j-=(&rpMU+e*E+ixBpRr^ZfR77;YRH>OI%Lcjm2D$@WRvk+IZT7qdI1wMQhwilTT$jyE)0Q)d+oI2>a2XDdKRywpQUMEkATlmVn=?F*$P>mom^j3(M%WTS!8L*rUEI`tU@3|~PW=<itMqIdx)7LZtI$!@e@9P0jL=P%rfincy_X`uaQ7%(8bn84}+67v^T+XaL#LoH$s&=DC0v|Cw_*&<Vbo{iE-HG=NkE$Nw?e(I&{wTPBW$4>BXWk*JSq1qt5`QxM;l>#XC>>fn?bu&xcmaNM5<S%*^cD4C;=zLZKEE18C^*G4XMPtn!M`j%0rKRv{y93Hh&rk{p$6}oydeBjFY7W0IUYubVk7hG$r1ag0c8Gf71>(js6GILBaGUL@Zg*EkP*Hyf1<mkv;2CySpq{CaS@b3QO*Qn8NGzf_rbJ<QcWx|)Cgs1taJ(fTdILVa6gu#bP@b%vqMO&27xlJeq~|g_C&Lj-eqo*#$J9^V61AVDJxdqezy9K^xT+B~l1txTR4NTz>W=e45M7#iTevF1GH*r=3EDrM`t<kRB#OBop$OWf!eP^6iH&s13A$+FY2BmWJ_z#ryygf|z?L&CAI{hCmp^o%doI6Aft`{}VxdrdY;JMNhdRlhP?v3GjwC|TJP#}gqC$E@xIRo#v>x|6Mv$t0Lt!veq(+-qQh@0TDPVKsm-@OZ*+K6iXo}O>gz)?r06<$?zB`I>oBHLgEDzPx>}9A3m|Adt9&rq*g(99jHO3c&7%v2Y#AvTQgMvoF`&OQ4uib^)u-DzWk*NSE+OO0MRt43o1+XOMNq^)Z+prk-zGX9*5<r?`rLL<nq$O_-pDdsmUk(PPBP^A)s3|N1g-2DM^X8iD-q(E(1RAaZuEbfj+<#}Om^bH&&4L$OVAQtBa~uF;oI88mF@_P*ntIoLT<ixzX@Wau4fF9sJVJgSUoNSa52p3Nif0N{?z%QoZGG~5W9EhRfY4VWS3(#7>?|nt6g!BMXp|H?lC76jkI#oHe;f<)_{4?e7JfWoU+!Y7UFWNXgcNcI^RGPlU{vCBg$KUabq|u$%S_m~gV2$CT(so|inqR)aQmYNJ%2HIZbS}=m+WcPS-w&MYEGG+?LbHROFMXp#2-e5?}Ckk<rZ#JxW<x8YdX4p51FE5BokzwKX;&!=iY&7wy=dFO(*inH0{q^Is5m$Nmnz}Ftv7q4Qw+te>b+g_T;Z{1;g7EQyOVgTgk$o9<ay6Y;e1fV1e*rvX(8tt&Bx|fSx|*<MYnt+CrkvNRX@s#3=Wt&Gs!5|Hl9ctUrC4;DW+wu9PgJplRr8?jb^{x=oJ7Bad;@6#?bwDQ56;bK%I_hZxQ)ty^IZb;&G3vJ?><F`0a7fUDVMk8Pgmf%#1{j2<O6&C~~+G%p+QDk$LE8WO_JDl93+qJi-A*g+8?-FE=ykHvB`KN<NW@Q*7{ma2;h{uBrD0%5S--S01Q;e1Rdq0UP|$)sK1!6IQv7h=5i7{>GX!`1Zj9N#G|yJc~*%?50Dp$buP1?*BMLu}+5&;ZO~AQ~azBnE<S%mNt=K<mDV7y|Dnm|>2Zx#!KtmY}{UFk{<LG!JqfRKkZta{_suj)o*r8ZHa~0-M<;HTg0aXWBmZC;)rtR<LU|)y@Eqb6KbUwk$QC!R*7eYP^^Hg&<~AsTgLu0t@#=w{5&#=)3n$fwOlrQ0x3x#zc)~==SA?R||4~1^ShNE;#A~j^vu#f)NxML!Nn;y-?#i!iO4QW&IVy5gX$Byp^WU{DNpFCFu`o#kSfkj(0Zk^pBv|d#ELy<)0L_R;g4jqWcQ7W}QPEU+U}3*TW(z0iWvgyd2cWno&2B`9!WW@;%f;6m}2RuXR?4O9RYZa00wSztcnHbP^Qj;HtUOl<dVogUqDFBz}7pz4J(p69o$5t#sc>MjfMU+zoo>(sBK+lr+W6)r(Kw_eP_m2&P|=<VzdqI7wvEeNGP!-6GZY49F%2ch@fg5BfJ+Ch%xzR^o4%7U8KL9FiQeaIkrNG^PqnhKrVu6@=(Jax6ipr<@7abpj=E*;W-BmI0S;k`8JOq4}6ZK5)yxPoT78aOjJ|v||vh`QoJTCjPEimiGJJWlChcxpcT@{T;Z@6^pc{A&Vq*OWP1)4bu1|ugNBJGTy_6%G<z(Z*csyde~4F)mUhYBx_ekclgZGFu4at<kf)s0K@A1T(h#}(n3V1B(*+Hhe3%3mJcT&sv7>ist~iD&fA@ca4)Ou>a8LumcRs|V499!JT;<Fb{f^U7*YGr^&!3GhP<7z(BVmEp*W)6ro?Qqd_5`*tU^q$i%b{c@-w!@Cjtpp^me~wg%88mwa!fzMi)4=p;rhH$7H<BROMvV(u)W1yK6!R<cQo0Ga}qbv2)6Sa4J4mj}-$BM>q+zIAMlON>D9Y525Cw^jM!+l6H=RI!w<Lbb|M4qHErO)Gn^Z8N2zvOuozafLx=7Q!HaJra_FgpAjOZVF!7*vD8lEdZAIlnob}TE*b|C+qh6iG$!RjO+7YRNlN!>$#%+hCpN4I+vtsCCw$9=-5U+!*n{`+m{T{E*<AyT{LAKjg$oCm{MOiVwR6@rI>-u7f<LmlnPo8mZR9fN!mL2tMFGy#7DveS<runOEENejy9VfB=m>_9HYsvroX;}i^N1G!*g&pwn|w?lq<5B~!=*o1hArC&vH>&~vV6A#ahq;&gL9KCuc^4Ide7Voc5GtbNR%Micy*aETgwPySE9jGviQ(9Mapgn)&Fs0-8r%Amo%2hD@YbsZv?P*;kmnm0y(rxeT{@AbY57qp80yl>`?nfnm5^9RpS%Avik1O;}N@;TY#88@^2e-cy}E~-Z9Ou&1|Nh?yUOBy&>CG1W)GUVbQGaB&|r~eE2bS1N$4_y6HquiO5vUzv8MC3&_Qi6C{&u!3P^yi#Gw(1r8}Df~hXO1F$V{QMIcRtUXFu^Tl_<6*BL|H8)rw13%}47-99gVfAom>L_W6C_Zffm<YAm)F|YTs#9JN8+k~Bt{r)Jp;Iogt^qbfM-_sO(TOLr4l2|kNj``wOZ3<K%7b`Mz9%}Zb;%%=A5OtEMgoy%H;TOSUxDs+gS5W8oy^5{)PqU7=J`JZWHr8|J=9xo#|U^|JcDKzHcKbg1OE~nwd{(C2&>3V&XTMv%#tU8bV?O|Bw~PJvu>l=fPiPVe2E%chq0^beverbgETf^6}Te!CyFhHS4$3Xo^Lo16ef|!0`SyG0*sXUqMwW=2!ur1&5NH4PDH<YFM0MfAQeg3u*<O8xB5<4zPz}d#$P^ct21C$!5o6qWe{y66#I=D%QMe+Z`PsY799OG`jy4=+%*U(L~(sZ!r{uL7PD;8{~(b-p@ui4<n6RRdRkhk&=aepz><p}n2@sf{)(Fhye4H9KPnkttqt)6u?5ff0JA?GM#B4(@&hi$q(HdugiQNj;HGT**7^kWujf|xIk<vejuU-BVn$Hj6s@bV@p>T9meckgO8)lpN&5i3VD5hK9m<BjRLtHd8-Ll)Qzmus!(pAioAJiRg9<d~H4Rz+3a(Pbpi}7CEEypA%tEO}Gb1>rfH&>t3{+%kLk?hai;O>{PZIsD>}Eb%7B$R9@6-XjR>P6CuZ=US9nNv`$?u4$)CEb==eB&ZY?Aycj-q;Db1T${7qU_I=OE8t@e}cJ2YB9(BTQpdsUjOiFV9laY+Wnh>t_3Rvi#e68o(?v%|RF5bUIiz3%A?(=<8@4fsRp3vi684f+!RveyA+4<Ev$MhjAsJO%GlCP@L%oLQ!BFm-@m9F6bZ$r_f|GS|*l7*MxZG*+_8+RN8qklTqX@%q4z++im*!1RJ$V7BoMp>i3oPKw>4gKX<?T1wICs`l_$b=bJ`5NpeCW7DWnHK(#NuXD-+{UT)fp=fqdR@jf&5EGIcd&9VgKS8~Jg+D>jH0F1ZTP#uAr2dRd<>&6D8N+2~5cY2Kat7AEvD_`}ja^6x?a?CSf+u<(~;Bt)9fdDs8S__*f6*kPug9ID2IYEL(ENL;8&|?GU=f?Fv?^9wCbCV`O9@2qxjWD}pkXX{~dtH;PtUNQ<F}I!x1e@Ql{kJR;N|gaIjOMw<u`;f!ZczQses>RJWKv3XS+ZN*xMLa?FSXB)x+azES|GXtQ8eDzd=LgVZ`f4!XI+xi{S`+t8IV9@E=DIn#-hUZ=Yk3(OL@5SxVKDr)v9y~L~?#mO)C1wQoTQ)Z4tC4Q>_UfZnKn)^@0S`5J0`?YQSEdOsG1*nnIslzd%-dFG4h2f-+)ogXR&cNecn66H}5wRV3Jb$vhs!wPs+Fxe7q{&}a#kbRtHxngMJTz;k}D8oSe6xUC$~h!D6kr2PL!Hmmfjq!UXgZl%17cG@Q7otw&tsL&|cKt)`<;b{cHV^ud5qFu7d@_HzV$m4h%YA^qaZiL^gQ&LJ&%mhw5g@dOQQ3e01jO6+D?PRy+gO{zl0ruw!T;42@GG(~s<mi|1d7Y3cM7z1v*CY@}7nq7rhX|*G=BffARcZWi%Ba8_Q{qKCNr~5#Qncat-iWTZRO6HP{EY%F(J-OHoGMgiPns4`UD+St0&vtic%*7u9T+PFUhrd}^<f>|Gp594-~%?OM?N{<<WVSQn4ZvQ4r3YY(4a6K=!$TXy18%2#9+0$I(}{FC6F^2XS-6hL6m6c?WRW}ibZQ8yw~6=lFqYL(5=fvG+-7-lm&iVDXvPJGxlC>()}37dC*UbQ($}7!!jnTZ@D3sY^w_h<-Aq&dly}+A9TW{R|PzjRsiv<iWB2W$UPP*&JgKi>Ch5IXv6$GZ;a5^9ZL!V&aCSL?B9O?bo>GOreMn4?C%GtO@*E8GG&vwSOC;H0;bn=uZ3{lJensX0~3B)$^=y<TF>WP_j$Ey{y=Omq$_;IJV-yB80b!`N(9^GP=H%>D?zH`%Rhjw$@7%YZGj4WH7+4q<Z}fF0Ow@CvRI&X7(Yt2K%h7XR5)$0us8np3!!PN<1$v79)I&8nVu5kmf@q>RM_Iw$mJFQhxsIAk`jEzdU_Uuy5)s{yr-hX<R02=!{Q)g0og%J*e#BGB2IuT5;lD5d&1JC5om46!truZ@?7NKX!Vw|IVorTv9>}&r;+QY&dHp%PtR~%X++ff61t_r&lU=ffb{Y=duV)Xv&qDC3yxhsO*g8w|7bb_2J%n~FoJ?wp2yRK<$?t0+r^!;>a6+DQ1%T2jYW+CW*vCyM^$pcn;Rr=Kbis?G{x7&<iohN#`Lp+@Cj{FWaqa&ti9^OP9%AGZ5bif?7L@f;J*YWY+>wrdPh;3;WVh!5ny~y=FtuTfD+JTjW(nTJiqB?YV({C4w<1mVJeq=wz=qq8$Tt{8R7!1!+PS3kW^)a8=}@9I_n|HxuS8>0)f*%yFlmIN^chMiH0>9ZNqY#5YA|e2J0;WF;0Xs4)5g1?En~4qHY=(d>V;x))>D$0Q@Q{&l@03(ln|Ch|WD-D?k^$bj={%;)<!Y$1b)xNO6%?(gfRaW5rj4QRR<VrwUa2e#d+jr(cM5;;{>NMMahonXHDDTxUc&XlId0vM3y9oK>|u*U!La<lq0&_@XOy0#WWC%^`(sFQx#R9~zK`G=gpRsmoBI@MePc&sF^Zx2a-w!Y7zpJ|Vvtqb2EVB-SWgM4s{7tp_eO!;8UI3<uCSTaK?lY(NLSz?nMu5ix5ohwSD!F`hvxjQszI=%#?TCazv%<EnJDcL5Ium1n(x#W1lf!a~)bYp+(usgqF6F`Qy<$fmxU9qnA(-h^bDInUZl1>YsLO>Uktu=IEO%~!UOTFX&v(X6EwD(K?;#Hu8uFg*+T<A<OcjE<(Y{E#tpQF{X};PK^OlN#c_txxo_^AIlhgy;1W@j9Hvb5S}7LkJUVD%H^z%a4ppKxyO<J0MPgB`Wx)o?_Xxy4BhGEuPBL0vBdkN@&QX1aPQ^_Ncvla@Y%Gw6a#V+CJaEz-wij;}TQCKcLY77HKi+Xkg@Au-9r<va7)>kF4=9puq*Po33&WEkKpb`TNIYPbIRwfp<GB`N-mdJwW-WuipTPfJ4HP?e{HgG1&WaPGrEn^&j}MQOuAXwwNn_MJY~*U>j>bcp%PG8B8r_=wJko^`w#_C?NoSYYLmW=$V?i6AFkWruqRpa&@-h86DzK-0}&-7rFXP^1+$YUBTQO%#ph5a*XVsI9nT`>Y_HuPZQ7kRw|@k<ew2tvmLrt)hx(?)-f}EfSOkPvs$WX5>ehM0AC2OM!;>>c8O}oPGYw<@<G3dxsMxj(V+NtcHSp@O8gZDvdv9yFSH2r-e^Qr&X74&GYNG%@crNlbqj$h*CsQ3K(v^ko=7T4Lyb1u3pF)0iU;NO)Npr`i+)xM?nF?<>>Rp5zl$LijL4*d<dnK*f7_(3h%Qr%7Cu24lfwan5f6tqNhyDzC9(P_z~Rqn^-L_#5X{c(Vy`Gd-H?FYLH%*HK|6#vQeKYI>QBDGX|+Si45wIT_7r4T`8vZALOJstJf-zW9K)Xmi43T3aPBusNImTUx?6m;(+jNH!DFsUBpNBV>veHD*MqrBa7<QEB+<{#|AA%8K2M>K1{C^`%$){>X|AN3We=#~B~~BpTq1FuA<27(3Q|~3c#A*GM0A|e)0^-v1NQ{HnxhsQSP6Nb6qLeba!y8+_dOcPb)J$ClT|>^3n+r4U%p4?Sh%SeW!!Nha$I#1&A7gWW@j)f;YtP(R!)JgeNrwHL#wz&GY+Moun-dg-b6dnbJv9}<ULM5_X{+Qec3MI<2u8t0bPy*!SP@JUfx8cmOUtWJae&51-xejkMW^ii#2!CHu3kt6I!)?gs_-QV(Dsj>$5>(W_Npl-#$vjCi?E1G$i&2$Eq;ysdt(tq@$yddVb%GMGGekmY8SBrjsS28sQUC?((5_z3fg3<XsvjL%=p?I4rAjfC}Cx3eE*0U#{0CUeU*30i{ye<arGOwK|PLB5cu;O`V3Lx(~EgAr0}kt$zJ+wJDlv!V<{OFL=8quk1fke~O2#$|eOeR(>eE!2T^8v%a4UpHSPfA=Ace{0VHrobbwH<N{{Hu>X0K<V+mFjOM%&MVc93GLh);zrhNTH^ugG(G24fCw3@-ky)@hbD*E-bEqUXL=L8@pMDD>`oN+g;OteFx>P{FGgKMY7c1=WP5h;QEg(H*{z31+MY%-+JcW=)jbg(K5qRH#gn%vc%>s!f-&|4XtB{gt7$v4)_9&I^t8p++xSPuk7rWEgj*?|NkDw+aKdB?{2&5T(Mf?f!-@se?1@9g~1fp2>4l+`T!9DU3BCblJL?I;R=&irKf;V(^XBUemAxp+;?Kh_oBd=eprbPl79U-mOJA~ZVHE-UWK_7Tx>Js1tWrBk-mNPa5IiQ<C9OShMiJj@MTq2^yT1J-Wt}^w9`|_)>S?2P6Xk3dYrKVOk1z`aN92!EuYKWaYI87>aC<N0>kSeNx@(ZX!fL`h-JmQ~*?hTN&T-Tlb(w#@u;jJT)QAKSBjsyL8Mj};!=D`;4Ut4F!#@bAZy~mC}0@G~i8gFf0Q19At#=p_FVTSRh^WNMOaWmbuC$Z`+3*N$lSYm32Hk!>x0@<lB)eIY%#YMkH*=TG<F1&XVIa&wU6GsdB^%w0N4~jFyp{V?LMZwKOVCl$2ZqmOpK<^Vv>o&Xfhq(m&?xX=05lXScYai7}c`I?XPm=ek$a1^rpuJZ}+Wq*}R5C)MdH~F;@<@$WT{22q%26~AS2`j>aXA?OdC=t<vxdjk5f%ag0u!b2q7ze*MqF*picO})!hOxQl@An8!lzbkjt6?X2pB(c)oeOPe(%2ll#r&Yiw&64i?vSK28V*3&e+o-pCX8{oF4F!TKr9dy+_Car)p9RX*{Vo&&#oIubCplLU>D%0Zm*@TbBY~u89Fy@8bw6Sou?zs0xx?fq}QS1@Db22_8N#2F~2;)k8Vt>1wp~jtIwSDHH9?iq7rK-y!cfD&m-TV8qGlUz-|3bKr0*H*)^d=7^uKDSEBiz!zsF6!>ubC4k|dmL!%NjTCk19meYKY)2+=du*gXU|Np|QYGfTJL@m2La<p6uV~(V`vOnlPq_hk9Lx=>j9^0sz@#r*FMW{PZ!pBRxtrgKA~sPz`Bhs7xDISWQK$aq!sb3V)@{rFt#G?JuXSat*~!voam=mjEQT<3TEh+tj`8{Itn^O_I0RlnXxwQs)uM<5UjEpbK{e@*B+fzaqIWF)e7&F}IF3Xnp@XBWEWZR>EeBvec4X=DZ28C++F9l|wW1cc+Bjyn__l0~4PysGiEis}Q@M#fa%7yL{d#ZS6MwuyRH=WZc_tc9Z<y3)L55Ceqf8HdzlxZQRAsEtAUL?p+ncZ=$u<2g<#^bunx_VC#?n%n8yy(B#3)!yo9wqWvkn@0NCT5Hcn2IwY*-sgIrT#Se7=Ir4eJDR-h&i&n6RQ?!&q~10<Y-3_Y71w7$L&@M4w^r(_srB9~jJ1WZW1cDI@@H^M`^p+YyGQ7l<RC5!wLy<(Y`ipLRV1x%46-8lJAqt!P`y&}-n#RSa1iTg8GgEb?9ux9wp^Xxvd5abpaA3RYlmfg2NsIPoKw?4V$rX$R)bDJ~mb0S2MPh)n3+Cuc?&qy@&+MYGi5BS3o-iH_q3_G<k*Q8oaULUN@KHVBvw6-P!Sp}2{Qc1Ki=aWYlf*m0rd%hQ~Zk-*H4#6BEzDqP|XiwEhcB*rx7hIq(&_Jj-k_+Asoh}-W>Wff;YyvpssBQiNwM89F#^BI(Kri|fICi^+XZWn*O;Q2H^g+co%aFxoY@}!BQ9|`Do{ZnmxK0F#I&@;sTnF8@S)e#K4`H3B#!f#54pSRP3u&o<Ez|#)PxxfG?s>>YqpQ0genDMYkAmz5VS(-SU^%yLoPq0u(UuEKeXd>&TR2?>quy|jNMyqKqK@ghF5EZwa30^=v5G_?22+=YirAA>&ChJe?JKHpl`dBhqBr5JbuS^`G_GnR%p}blf<fSx|#M1+DF*OsC7FgzSX+?>YO`FQPH|~U`L4Wd#7&+qn$N{8A)P!J|^jCTbi%dB2xG^Dl=(U61cG75kuR_Yw{+Nzpe?>H=lorT=0JrBKH0k{vPzn?LxYA)${8w!=tYB@&s+CDLg<oW&ZX&wZ6$+3@)T!|A7A%5`VkW8as<3CUB`q9_NtV0i_0So-`|$b}{MS0So^)6j0|4Q|LrJ#!>G%>ujOY+u18_gJE_@WEF_!l?7*xgg6*Q@bfokG3P(ybueXEjA|F@!kNCw(As}zCId!MM(x#A`UjS3I_ky@G-Xf2a(XycaXBIw$Sh+7{r<eaG(gZgxh(j|{%pZ{zhCC--{3|X6F0%bRJ5qJ^8o78uvujhpnFA@sp*5z)6bcnvx{2ptJ|Hrg@+BOEpMgQAZ(@63g;hMDB#)l1KX|^M?eOv5yLk5&(X+2R1L0wZf@}knae8KGOVo>$r1^^q_?BN7z0f|$&9>4hcD0LJ*F_jX;=5*wJg<B=cAa9j5lmLu0Iwl5H40dTywqm<cTc1bCJZBHlwXHXVADK6sImhYde{`iIDjZJ0!E_T61eC_(gy7Ndu<Fugn7*`W%}Z${=<-h#p|sJWX80e2O|<@k#ScS7`vG$8q_rESKiX~xQNz+xQ)Xm)NcsN9TL`WJi!wT5zH+Dvsa;!!>I&xFO`)N*kRX#kb%*RHMss3`nt*`~uvWz&4-g4l+VD$C)6oXoU=GwbwPhN~iK1|H?rDDcm_t8_WQ>Yz>rx3!KDeRVnU;P=A0X#xTB@-O$Z&sgaE6cfts<v42wz-s{+h0jjp53>m~aZHX1n5+@E$dg{IBGhUgIaZ0iS>k1j^WC%7(sW2%>qo6=NQ102JbhgD4ytPVo2-`^P1>vR9?V`%dBt`9CO|Z}_GDwOy&~={1v5jpnWB#%~A#CAaAQfMM(~NVeo$+L6od^t76>J3YpiVH>&=MVrCzx7Nisl1v7mbT%EHYRVuF;Wm=-gu{+(<fG@DgumC-sUITC9%%Xa#XKS7c^&+%(_Jj0(!7s{s{ZAFp_f%sYB>xw(v8W08rq4;q4N!b=OgpF&_|U}0IC0ac;zhylG66;a@PU_1Q=F=40()plj5y&AzGXd7;X(i!(1{N;R6A2{$a=)sv$XaCCRR$kLcQ&&B;j7d6NDyfl8&n0^%U#k7Y7}3kYD+|E@1+d+it`987U+O!!G7uV^NKkgK>nK1P(^{m1AEk*@_xIPu0Tgw$g+lxUq<K-3+qWu<Qfd4!n5&S6C@PR<a9Slh+e!#H(MNqG-5_#mjf{h`(ZOCj@9ps*qnB!PY3ZI4ywxOv5wH<>tz=hs-py@Rhx4gFS9m)zm0pls+sYEnAsiTVQK|96PuL9#@>!f*!i4>VxH-LzXT=CTyd=E{o!AYx0$ZgO7VTaG5x`eV8NnZeZ-u$N!a5?>$bFMtDmfH62i&==Ra7SsRZAh$wHOuXW5vZof}q0NUJ4=E3+xo0@!l^BJ6Cit2I{G#{Yrm-o)%H=mUAU%3WfzDWePUi8=5egJA32<PTo2^u5LK6!`pBRH9GbNA1pUYFIc4S*pg`7Q}K<qLl;^oWw)j0$@N$zL<L)C;C7;?9TXh?dMBQE)OZ*(A3q@Rz!;d=5VbYw+1cnG>)q|{=|7rQ7kG`PWH%Uybj2)4+l8dA$qwiaQ(Q`%>lbI!E-CLIOA;{P)$fi=jHf6x`dl}UR%31%z_`LQ@Wplc24Q&WOVI<t6-0(+Exdh5EAG%NP(=&#CoD?35^CGK_axf-MW5UbF0XX(T&s!hPO-~lz&^aVd@pzbjX9;+fJwo$<y5Dowmn?BYXO887U{G4W>xk8t7cU-H-a|t(e$1sf&l_5j$6NB1#tC~$R0ir0Z5SWZ3ad46>)jd7P_MEn}GEzpA&#e+!_n2PoEOrJ^mf&_hj9pff5D||R1t&-vOBZNAF$*<#$?>#gBf(57Pq0q+r%Mq~hq9eB&YUrhY%f={c_qk{N_#>v0YAbxp6_LsCf`@&?rNsMIrD_P<D&d?Eyn39?~bMQ?F=FJnr-V~b*4u~&&2X`)4Enyu!tSdCP(zsS-bdJqsT~;xzUe+F34rr&Y?}m0_#<|8o(bBG?Xd}c09dVHdW3B7N>BbfMQ~+C|CDgLp9IH<*`}_r1OP<lQ9H#Rw4q3Q;`Y(jS8g?EtBsw`#~jAoQWWVcC0E>H6a&M^YYF{k&uJ|fT);z5%?}y?HwE%{%F#{l`q!dvFr<w`7ep(T++ZijOKXYqhTKstH?Rzd{kTWtWol4fQre3a<Y~1jn}#9OIOR}jA<MX|HcZ19uT|KyY~iDxBG6m!8Y}yZmonEPZB-yi)|)#Bl>c)_-{fDS#qu^W}M<HEDIum4GL%8+b-8Nr0Hc!+%Ch!$D}?{FjORcv|q@le2)Ohd>#1$vahWwqh4!{wX;9p67bl0wfubd*?hj9mT4Rtu>+t(Vx7e^K0ELTvL4t`NM_A}F3s%~5sbhiEhvJNmbDD=(-VWv&qipmDcWrIie!7hT9MR033dq3TM(@je_GHB_C8{%N&Ox7*;4rXL_Ux5)3sF;TsnIHXBIXa?Y-vZd*ym>CaK=~Tw{1E(ktM@D44>5!xKQjyx1L-vud!mB6DxE3}?N*QSs4Jn$bcmt3GWuJ>SCGSc+8#$_&5^q1?qbB`+obwHg_%`3Z3PO8}T=D^G%}D74AuFLG9$5V`-I?03!P4JHMbOJ16FG2Hcyu=lCl1Bh&KBohnGb-BI@iL}8#;{;b?&NYn)(Uq#p;JmRD>sXfRS0B;a9Xmn^4p&QHx<>QVGB=7{jaJxW!H{xS&_<{cfbEp#hh#Lu%<5h~&o^03hGA4IF4@|dq@0UfH3*YD)xRED^5`|Qk_(g996xF_fp0vgFzD>F??LBxrH0cCnGhQiivsn=ffd@X;R>dny#Ys6^3$fGasUXkAB$jA7wqvTo>6>WBPL4dEW&?Hj|<3tg_^GtMmUjysk4c!8+y=T56>u*Hone=z?ixQ%>0g*s8FQ<B7qxa)=SL}&DMgxG|?6cR+v`<Kwi42(<&w3B?12YV*FYFuq3iB)UDk)aQ|zw^1_iUpHHfR23j;AG(cJdFiPt!`T-dFLCMW2wq8R(2CEQ7aM@T?&-o7(Yu++3=l>s6fnzGqcX&ewp=@e66zCdU>Bd9im$Y00a(wiKfks?pcgj#l%1*cqiNtN<*=cs6wK8*$;`h7s|Fpwp7$#S{Szzvkdt3_K4rnOyKdFc3_dlYG!a_agFvBncU>$NQTfMv~=JMLoOOZfd8}6buFf4(jK!?~1k9jz}CT6hQJPm3>H+)@C0whfjykG#_%G>e*HKEifSnym=Tgtwx#)Y}dY`}*8oZ{^1{9LecHEl-@s=i9_N+OU$sJz<GS2?B|>lUmUa<jl`^$Bz6S@am(x<Ugp;*T5eFRn!vq$3oj*fCwasEAj2D-|z}cB=CPi^kqtg0Kk2OHvrvc(B?$Laeg%0~WeQ8DDJ!C`_tOWz*3Oj2e*@p|aIro}VBg>Rlnvg)s@c5mHv$i!Br4$iKiW@uH2iHAhC)^m3()lU*d<h*mY_TPCQk%ghSs65t8|Pp75UHJ7BgWMyN1c$7u&1`_&!88Ct0W{5-#tN*af!b~lkHW8IB%_XUnl2QhTX4AN6B~@&~%_WHFpaDyM7xAu0X2m#uxd}<pjH_9tZqH0vD#~UI;&M3b0QSgVsjTdFete>T5^w#G>f9KtEN=?`3(YWE$(8R@Zk%zF>D*R+kB@@x<j-eY%mToa!-TgkR9Dyj4Z^e2qkKIPabpyJ34sR;&w2dgn~#yIUb>^vq+(u0aQdm`L`HmerCEPR7D(J`+-PN9ByJ~&(T%ovOTbNxC6-N4G&m$92=QyK(F&l$K^H%T8^{nxFav-8!Bju(7!wpW3c24kpc~|4(S6Tirb`Bo0COJw5;jbMwouAjyx`?GKp{w+{Y8iu3OV#@{@Rd7!+XXQ#q;7(!+&~ENRLgrXLw+3IWxe-TB;^T%6W4_y|)5=u4@MYi!!>U8bR^wid*;nXfec||KP%dGg}-jyJeZ5J-GnNCgOkr<I-VIM)97FN(8<b^Kumt-^P+b7qTc|tWE{4JR9CkxMXM=fCLA!X#t3?HcIG6+A~W45>ycC?Fb?%CJ?F$MoSRcIT=!XJH&oT3K@2pVP_;O2lh_sBQQ=PEG?}DFCgv)moh}EAchX@@E5|4%S6mSOq<6`b8-0a_4!abDw8K9KKUf78OkL|sM}-sJ%UeER}u{-Ul6WRZ>;J!k@rwsP66qPyly1<qgnTYGMilNA^~aIQ8CdT^Y_kimZU*Y=Y4!_7vjx^i?!uDP6)TA`+D;4+Y)R^8zT=eXcR^aq{I*ug0zixL%1eJz09(rmyVvMA3fr0XSqM~Ll0N}CXKEUB@ImVwiMVgVj>5dwl%kMULa_d3672+R>o+E6b`&uO=0EL4Mhy_=onSR09qkk{d?r4fF$YI&_W(JLJ4qKc4gf)sDBOL#MZ_(1OZ*7{x0c`nGNPH20F~S-0k_mu`L+7F2r9(92sR!G+3Io|K*Fo7gpBX>m5+}69gS-4(xGGt#w3=AfwZvwNeM9LqE)IjAT(;Q)VD$&EEG3@c{YhT$Ji02BR3K2DHW?n#i*W|Io83;B*9mU!2)O4T17jn+~01KP?r$bo>!v%N5|rSlFIYc!q(h;<`BC*)G^HA@VqZ;fKMG(mYl`%y%-@am~iglM{FU&}@VaI@n!z%R{n8U5GXyCAO53JIWs@Cf@tBR^~vYiVvq8ng1*;#Dl>g5LO&qY{LgQn;Ea8qZtlPLN4)O4hE66p>etYGAmKatU?WisJTYJ;ZltLoS*=-6AtW6Cd>$Xd+7iO!r;PjDFz0YQnAZZejCXf+Pg3V;uucox&Iq78BVn4L9#S+`z<Oxq((KlaMfn1(dxAfd(~EgWj_c(;B`d#&QZO_dGiV$DB!4$mO~(zUYnPfn>GDMAj~dO!5A?yZD9ie5Zpp~yV9+gMa9lO-4v>ru^-{+Qx<+8Godz*>gdiI?4SeVetCEm^k7B(;KLYkP7<*R1X+eJtTbaxm35%Te}H5>woOA4Aiy-Pg36z%A@fNF#GooXo>=LoBOLm>>I`1mcgpB3H~@oazJQ;H0+Q9brgjKr&c5+|+hH<V?rSUG#6$E^fGck=fuP1?<OB62++};&8P;_@2$+5+0nfYGj^Mp;hz9$|dDaUofp0l_oRMwGp>HZv{zj$t{UpVc1x%a-D!%bbHt=qUa?HRpvWZ+CC|^lc^4XkP=tJn{0&-LV1r)9z(0`^K@GUDMB4wi`a+4t>ST>Qp7Z(~^1fK+W1g@3#;G8>OnvYYb-yfyhZk4~wD|s^!wUecNmz10Hx+_0x$~0e`=sw#OKbx|pk*@EyohZ{_Zi^5bIt_124c%WYF%=b4!a&W_w*hDnEs|pmd)G8oM`74KaxJxWe<sfM%sG!D|H#d>DM4*Z-fc`z$<>jbGtoWcH(zh-Hr1hR-8%M7+>VmV6+9#lWW(fGLUFFqIch4SoZ8^NJfKJ@&n=Z(JHxz<iF13M3XMjWTs42SabudwT9dIgenJZYdREN|A%ZZOY^9Qk>srgk&W_*PItnP=(QQ&}EBCgBx%f8?{)XC`#7&e!u@hzWbk?x3bjNEfctB&pgT{ggG!_(~vEbrmG(T)h-d0X@f5z2}5;Vahdnn~X?eJ`fc(CargG<yrc`Le!+E~St;t!Q~&L^%PnA<nEapPuOQTGfo(5iaTFOO7;TB;UpCX-AgZQ=7S_kY#=^o&T@mNA>tQn*M?f9U3%ZkYmdNs&AiCT?|JxUZ?Li|XxZ(CQb^rb<@l5aaD6W$$0_f;%LB7N#L%J$XZfw>qF^D`m~lTwT+qzut^-Hunz&0s#dScsvqNKmh_CV3<H~0Oj#8zySy<4>%xc;PH@9l1;FtNi_n9N>lXD<_afJ00NInQ;K_V9i=L7Y*`mY@(p(t-8p*J+OfMq7>s+B=r`3@=Qe3fGHXkxy0zDT=abfHq0iOKsgYP))p{=$c{C%)Wz1;PBW%tRT{nLN=SwwyXJT_?WPV)<YjNEZh}3*+^Z!a9CX)7u*8*K0@9a1^)C?*I(VA<L#8#EgVnGdvRcS!U9bB&HABa_IxWk3F2)NmCyGN#2c0Sg1?BS4YrmsUtmhu#5*DiU~%tiN4Z>yBwXXHs+WL#|NZnv}jHwkBA&QX|>t_?gOc#u3Crt=mtkFr-WkxTr|Fi^I7eg1vbcamKFP1n<&gW-<p8#;4(_v*!~6LroK?RS?XQ??eZn|U(InF66~by=_WItqMO@AUr7vEfh^UWK1z#T(-wBoqi)FkT6zQgL0J6qYb$eVwn9I81-<3hL3ej=MrS_y3iJ>izH=`KL~tqWf#rA?l?v(k!=as+#=FnYNWpQkke-P)f(qL>UZqflT4bI>n7zQyb|hve=Xw<H5kdOmZzrmx=$0fYp9$pU&BI-7;N`w!NewcqL>cA>&G+OnjZH{B{RjME{R(WlvnC;VjbRjnqDvq?)BthlGqHuMufjL>>)pi{$Wrv0>p<;*O!u9RA{lGTrHuwvusb>448RmHBc<J($pzuI`hcY;)br!3(F^np``_P>xh=SsAOl&E0+HqKuk3rRGtmGa;PK&Tr|Q@iWaxH<{|MyV}i8>_&G>mnlvq&b#OoQ$5|qs#2*lQ`@J8B<|{{|DjFXy<KIJ$yOnNl*{ZYaH<Tl*Hp|jg)Y~-mGe=F6B%kM)hk07*zfQ+FIba&|EP`pWb9SIAOb6Nkt1J*K1ipfL;hFo+;wyCLaE;Vak#u+ZE(rNJv=2hC#w>PsLPZo3=kd|Fc#==IMQ>utU4whSg4>#79MPX@4<VPNu!A_pa_rJL{bDvq;X7?<l%$@o!ejvNcb!bTt$q8#HxnFf$<o_h;kEQ;3iejl5hjO$fzeVak<b$7swOAb2u6*U~qWA3nPFdS$J=NhgTvoM_3>T7AhqT4GoRFNO&+pgoF@14}wGLJQjM9KnF;n2@@W?)Ddu7iW0^H16?Ym;&n=}KxC|ogv3jXQR3OifK*^&tRf$!@Hre2M+CC^9wY+sq=+u9-rcl08X_FgTc83cu}{c*k%z&ay@BK&1+KKdjOa<uJt$Kqt1kmV6SCCfm~+iY^db$8j^#bYbh%)9Buvloyr&?akvCzZ8k7L|5<2i=0UIJ-!pq}DaA1^HVK5M7=~yl()p=4%4@Gl{cr-*n5iAi%CnJzYvI^J)$iaLrkJG{A&_M?#!iA#3Ti=CuVP!x-j0QFiFp!bhwRVM>wyrW|z)#11GEvu5uc&Y9GG(7zCWkV*njB-VEUDzTFK5~6oNjN+*89ICy3Cqu%VquBSQle9Qv$K;jp~dm9#~X{cUz_Dt7Dm5gZPgU#ANdMZkub{_fNcQqc+-nxm0}s#8GwUi#g|Nsp;UA_5zi%%y$w++9vKw9gw^+vBQrNJ}yhC7kikpiKPS&)P8^-fR91~e31=*$y45YRgnTCO+2vRsjcb~j|aO%(vpfMv&2>UxhL++`7xuYfB8cFg=$ucT-DasUBa8KD;D_Xj3V)ZSk|7WsyqC|pQ*cYGTBB+*SpjqJ*iP@<l8roC{Q(uEFcc%j956Y$bnH6o(dBEl9s+M8>Q`Ur++j3_R9L7olQAYxwW?ROl7GDv~Kt2$nUwz%-P$W?T??9krRfo=19tY(5;V1E3-nf6*pCZZ!`c3NO2_WL_>DrA&+%Q@~HS=+COQO357j*SLVs&Q<(>O71-24lSvEl57_S@>0hnbvKRAT&CR;IUs<tr>o?+PUB8l9L~b2ecE4_#Dqcl{Lk3#T-HEpK)ZC`6sTm=qU3V`tey0*%{&4Ja6;C!7ufqe#;vZ;alQN%75@LBp$+e$lM!N59IL%~P7nMt)X0H=y1fn)HB2EY5bS#VYZT9mlE|#Q$II2@YRe&m}=fXCyomHOF*4suY+m~vX|E#I}z^SiJos%p3-n>9-E@z@9)80zE05a+`DtVCf<l!ZbNiMKGJI;uLqQ30;mp&z%y2Z8dR7unBW`F=Sy}7fUekwX%tjZF5Ay%6&e{PD+n7MAck5b!rL2a<^4a}g%YWiq2DIZ8v{koRR%Ued2mh|?g+jh*X3{|;DSDYXXYNA)M_GwsNAmSsFASjL@jB^Z{NFIVOFy&fJ<#fNXqLXksJMd`zkbt4tDl59C)b*hM5WCcEdf4kkI9MCfw{H%0AHQ9{EjCLM53+KDN-Tx{WqM*{`p>VPjgv9Al06`i%yu_nZng0_a`v*~?{GcML9dg65>1u3%+@U-RM#<e$hy&IshQWhmJSSPb4BWL{D>peUhTf_erY<#Y?JAm89gLcB{b#cuE=tcOF6SIXS%BCB8)ajoV&{X%-k91C#2xEd$sp!jjeYI3}ZUU0w$0=Y_hYk&&Byg*vI|5;COEU3MdIkAbctN$^jBk;42$EZMpf`%ed&sN<l@htGaLQ9Nd3d-N?v{U|@I>EaHJD39%6BC{41?ZJ8;Rt~^MX_B#G-%ebF8OGi>X{ah@R49rEBGJm>bYu&Qe|CQd2EeBd)o(D*V3WIv4`{wG_pC!X10K&RlvM(B4nJ)S(c0TVWD&sPj(Yix_{5tE-2Ldcg=T<gA0S}eO0SZt!aJkJho749F*#Ff}kDA-H=4{Htg!Sr5U&u}Sfl~jyt(3i<RUr5iTXKZW-M;Hlu3bwhxlHqQ?_SrI^m6ORlu_Phn}~^hH)~Hs7%2%7m~-e75?fA(jQ5fQy^T&ixkiWlsM`?CTEDyMYO^YQR%FeKSGT)<NQTD)86PnomD;ftaTdWqr`{e42D)Brx%gsUBp{}?6duT#!?MG=29eIxRVa<}w)JJ)vn7*9cBRx4+s*gnCejVGp<dV1q#Ko+i{<GCbHg$f(u<iNX``15ws%*@%N7%7)VkwV^T>ZH4ZGdQwQrZ0I$1_(Q*$oSvmuK+W!@MVkg|GB-x52MA0V7tZe3p|(T8=`7^&AGl*uUGpEwAJM5nIN{YLC^AG&zhky3NHSfFRA981TRRbo|KSL|uBCHLfd(%kOa3@2;p4&tA27^}*#X9%M#bEQk<ObcCy%%n+jKeaPikf?K%HrYu^(lZ4qk1V)-`{iz3W^KQ?jp-(@=9Y5a#NYr@ty=K!pLlEL2gi=zLZy-rz5Wvkdyr5bzP0mCR(HM<ZphD?1qMwA7#dJu((IA_%pK=8s_TaDS|+b1H&oyKjeh&zdsBbIZrh1PGOiO#<_%?5B`&bi);pWCyY^JgS&JOal92$Zaxj{tiM&w;1NlxMKya&zTk7U|+Z9u0Irmqps-i;}kz<N(6EmP(%s>k4l61T-8=A(E$O1l!hn0*85cFkaSTrKqZHB|qTANYa0|bMBU<jwq-|<#x7K0Kq!>9t~L_tdJD`Flg4Gs3>n+Jl~MAX{62(|>NQgEcVe0%oaG9g<C^;N7F{Wzz36VKx0hL{vn69fn-u|LVJ2Icd1;Qj^(CH4O7NNIPeXQN!#5gbx1f=UWqk&KL7Kuzrf<$9ielfvOBnu3C&lA+B}ofjEDBO`-hlB~{6nm#0Z6n)j!Cec;=w2l;tR(fUBUP+&6;YENFq)Y&jE-o&fh(?(V=4~+XG!r{Bd8-C}f?Y5j5*QQt{TNDIL|9Zz3GQdXvVjGiwVASC(1a$F*-3e1Ase5bt;osb^E8;zfH^?|5&@|MM5u7$fGSuLAl+xf!9oB|p5<w->|7V7$=lfG#UkMmk7Q%1kkY&58~!d1M{*BB{HdD`$|?772d`$1I8BAPSi1aL<!k*JwLwxpBt>nbM?o^UMCn&2%O|3E5C#+K?}FumIy5oy9KKRBlJ<H3JnLOt#HqYNw%0$r3ZhBLTWQ_{T!l=eN9S?jNRLC35LGzVgg(5T%kuJZMjjQ9iiD`3LH4}YOu?cwBbJA06x&2DR6HnbgbpSo!b5>@QMb@=SSA@j+CYjP3KXEH_>mN0ohsGaG=#y}CnO{BiX`+1uggl8i+Z4^p*ok3FuHUmE*Te0Nj=I}Wgs*$5n;ybOkhUiM1)zOuqHMZ#LebSI5wNjCc+K{hr$<>EL=DpiVKxdPF;BIYlz^b-AUJkh;<Yvy(dZ-&3dn60dXX#2OExrDLsfV59AgW7VN1B52guGKF4OW**G>3HB}=L2fPD(`MPxEQK1ach-j)<C@c;OuP8J$c42dJDY1nasl7ocqQuL=Q$0K2Z^EUIenggqeKM?+o*}jhpG`9)`FbMn!n!;Zulr{7i#aVjoDMI90#l@IaTM7EV~nwW>mi*96Eq-@h98&f;fV7n#k57x#srjDROu3FE}KjAmrKRQ@z8X>-1FLsq@~uI(A6NFOoU=R9uA8Ok4FSDW(+}zluISYQg!O{9B4@u1_3fs3?V`uhr_{(+j5UeU(NN>*5$|&5e{@b$J5|KiyHcQnDE3U&OIbVep?8q3m^F+PW39l2`CH<6DE(A3^4<2<&6%9!paw6RZjzn!ST?*NVth!&yb7D$Das=3Kt=3j5&x(q=pDa3_1YK^%ACpEFA?#Y_WmGzeuKfC~D>8Fo9mcYWbDW1`dvng$H?uPV^o)IGhcT!ciQhJ6u4RE)cU09b}qNr*R@_byA=JU3e^P097Q0=YRt>P$NPGv1i5Usi5g*s}dYFUPt4#4su)u&o`N0BODCGK-TF%oJVocAw4EQ)<nZ2CrrQz%zFV$(69s`5rI)|Q9>a$)>^L1$Fds&CEthfsK}^obm<i|6*MfV0|Q}##`8!i*?J-tS<%Fc)C5*cL>ezLAw8O<fkeZ0I-L$K2il8L4x|^A94IdkyEwEHX{VD^rQ}4aY7qksXmP?`P%lw_I$S&qK3N5|Yr)yw=UJ?VhQ?OF?chGeB31$NsDvrfI9xyv@VSG+NJ%UW8Z11_P!BK~stJ0aw2-@Ph_@d{OV2UkRlIzW#Dt0n3?n==hyqX<8IOdb#)1|H<Z(7EY#>H}+)4-L3Q0uh%9UwXY7{|!MIMQxp6F#nh~CqH!U2|*EKy|X1dxG`lp1qZt;leRKjEMOMmUiM(1Zq$PFiS1P|+nBHblH<sn9IVV(&fHIMt<74dQCU#0_vCsS-PUWH7wf5P?Yy6DS-am<?`_f)30k!jvqRi$zm4B*BUtj-%VFbqlN!rZgczHa)v?<A`W@7jT2WpvVKr^F$JoqNg6LDeRLXydH>qXl__KooB1UC7;ST7$-R%rmQd$ESm?j0A3!A2A9jFgOm{r$AS2?Q-Nx7-g})6rh{@YIhe#U!XWQL=PNRTd9nh<oPa$H0t7Hm3NA2_pkd5Wv7Sp^C0Wm<Ra<KD_qw|+NF>n^fe`>$2?`n!7%<@TA_jOANk#=?3*aAvF)%h8%Vq*<CUpLcc@>wvt!$`>E;GXB6065*C7C~ysieXwN$u!ztK?yMwYRwivg4@4wkb|j1OO-kvoHW08WIlV;dnG0PxL(TKD6P;(+ki9#7HR~Q(+lIGSn!d0LcIhKp+4R07^#|x&l%YR3N%!ZTscG-t%=>49f`Zt~rb+vHi=M4%!K_94#k5W(%Ng!w(m>q~2*bmxZet*TvBIY>L_aiRZK6y;v1lbfwsNI(gbKWfSLJrjxx2mZ3GxZ?6*h6WGT8(+?0hL5U|6Y0b#R%B0+rSR+rGuPu_yO-S6qJ03aYI72{R;Ii_ebWtste+L-uqB$y5yi0gfJ(!;P#28iYQ;?bqI^0Rah{?U1p5k(48-NhS_4Z=QUT%DT+EpYHMEKgB=|tHuRkfXIEJ*rU=WdSkaFiT0kjb?9+Nc)6S$y%NMWwaiNGf-)Bh7A;eg+P(dVRtA36`(lX@hc|uO%FL24Btz7i;$P^%CMX;-y}sft<((=*uiAjsRiyXf*Iy-vrIkfNoErgh0g3PyN<$ODV<bqyP(543oZ;i@=J4CK_I5c0skm*-+(BeD^>xx1zsmJ+L3chl0f;k>%YaptOam+`4ZoLoYR~x8lJvON@LY{*mqW*c&c9&;^n9agfnG4*cSludprzoXmxI3&DHdc}sY%<VInO*Zmkb6Ge*sfql!t?8n8?`pEYFlXO<Y<~&)~uO_Tb>2W}`ZA&vRWm}0Xa-#2mZJMfx_QYr`HGX-Ornw0-t|-=^Fyk$sys?^@-A`mEVbJ+95v$41(!Ux0mwOk*xYG@M8$WaA<;ORrZWz6?H6GG(ltvBeWpK+g|6Cx8iz5WS@9f$RSru=4od3FEUrm*fw}L=wYJX?N3W}aSob-pZ!Vi1jAt8o}yL|f<;4*zx2h(xG_||DCGG`(`<_7&<l@$;0VoS=p*hEnZ!-n$DmQHZqGeCTu+JcAfhj_My-lgMIEsm?0o3>CYzgSY3EghR$YzWE4mnpSzFWnO$ciT%(_c@kva1osT+rNmN=0b|v3ANT>g*(jj1hu)(ss?WlFSD6G!n#ki=-_QhAJZ(AXCdW8z<vq5?cHJ}xNQ%!?70}VCvaZkk^jf#t`SN}!!8};s*i-HYAGbufO%v!E=r>wh&P6CUvfbX-NDp*;V!Q2DYe5UL&8(wg5qy|eolI+lty1p&_UvY@P+t1e1fTTW_4mmx%OrDRwz|cT{tO_e^}au(4C{rFIGfTi)Dr#hV8f&RF)fjIVwM(-I!GA9<S||BuGo#a{_&wI|g_9&S<tt{ib7Ik?z7d0lFi}>pM5v|KaZcBw90HCIV|r)ey9<a>t|Zvyq9F(8T}B>X5?r>WO&>a?~xc(@Iujb&enj1`@S&)RFTE@tcYI&9Zm<TF>KcD*f#)qoaMA1Mo!ht4Y;9dQkeg4^EWSquk|*RpyJKlimniKeYEGh>ZZ#!M&Ojs3aSX33F#8WK{jMHC}#Q7DT#X(TOXw^O5!-nka&mGR$Rbsg|u+lHO|`&4Y}_=c&At-SDqGue7=n#F|RoMf{zeFD%&9o%e(9^eY8&m2a#%RNfTN-_ZnZdTa9WVl{=nO-n#iP;XF%`M(sI`PU@Eka)y0SGwMGqR$wfn!}7&FE~!E<HiH9r-1_*hHaUndsWm0@}vKQpV48K@O71fbxAt9ak(+jHG<aq)9mPX=Wk_A5rj!HxFJ%eu~I<upp;jDn7-bx2D?WPMB&4X&YK3$HcH>M4pQn3t)}%T&E9hnPfpShtiWSA9ta;#>WNsUw3_>HWc@i*dmFxSkmHEPs-Xge$bOE4Ct{p#J+3c7T#dFGXU1f>c3j6KEIp^e&{Y-U&m6bgkSC2JUpVp+0WpmPEg&6VieKm6!&ShfKh-w6%s?J3G)o|t5YZ7l5R8ZRQvLP^1ndzVLF*X1NbDLtQlZ1KhV}r|(t;#Q46oWx=PwIn5X0gDsCsc_$sfS=UD9fM+#5NY6>$c*PnZkKk#w*XxgJ7FV7D{S;;Pob3$lUBV7tOsEEFnU7F8j31pRy@CGOyk(?v533lsXMXORU>Xd(rYFq7y(v@i86_kLpQp59~h8MzmV{S=_p6}~B@I8_>S&S$i|By9p}gSnTE)Q>3o`vTco#4j5eG?0?Gq$w&w7*X8s-l81~aZcIfE1B@u={dM$)NkwO;`FSHh@~-UL@eI_Hn`!ZPtso{RqHKG9Wczc7Uf(k1>)8ye6ZQf)t6D%KPy=B_j+?ViTxahU?<G+FQ=y_EZ3D@HleuFpJhL>to^weRS?V*Ug9P;ATp<3rL8_Cfj#rF$2So^N>b%hVZ}@-`aP8=9z1f?NjO{9Y)!}OE6*;5@klnqr=0R7Mp41m&f7PD9h#lg*w(xY22B(9K3iJCQ;qK4GU(!b#8OW1mF(!MQ=*H_=>Tp25xZKM7RhWThOk0=DLERJa*FmW9i+f{-(c3B{g9>WJhpe0g<Y_FD66CZz9xq5K<%B<wACwGwa(<5d;^oexi{8DL%Y(S@HhoR(#K#Q!)vR2JmJ<s!3>DKP>;@%T~c)rB$dZP4QH!O7QM7zhRJl6+zX0dgS4Lv|7q>H48Aef;OL6Zy6k5>N%9prg-@WE+hJB>FfN~+@wNRAc95M0z6<Lt@NnU)J;!|IH7tl!BhXd#R`nnB{I>GYn}ZAC=nXX|FZCc>48ow<_>+dCjf@QMaShf&!(Tn~jm{K^xP_Z6je6?y#VwqbrOEasg&EAe@`<Swpidq6&^Ym%WlNdvlqxAq&;%pyUiRe#<~yxAlJ}!*4ZX6#VBLf5kD(O!7q@}v!9(7P_DvM1>a?`>dO6zGjdkA5`&OQ$tyY&-j)U*|iebA3HU=|zy>(3DBu&$^An8l(w~<57eC61ahGt=#A!vSEtSW45-D#m=!oSiM=kylHdZ6s0!qkxX9~i^2YSF!v*guc#w086+!cHmK|FCsIJp+dBBpo$;sk_91pR3vgqCx=(dtKp{HVjc_&G2Fo$A_H5EzCFJtFUp)dudJ@!+q5a-hU&zIuZs0s9e|M6*hVsRs^-;pS-wd`^w@W0xj6Z#9fRy0Z<9cUlw+1{dk!4Agv2&89aB=eoo4lpmdRYKxc?c^Ll>JB3Ar>%#uSOd!RUp3Mu*1`p<_hCk#vMyIN<ephM=E-0gP|TGGNUlrh1AyQ^4z=j*Oolk16T2MZYSW0(iIn?jV0RZby_<`BPYg^RFeA7attXB#kCkq0TN*gKN(mt`3?^H3yzV+EB?l&TLd*R{sZFl@_uS!@?VtjD9N<-lDXgqdk<>NVTkhPUUmfUK<ej^R@FHy?dP)4c=Ab&Kxr?e~g(y{!z-1)WCF^ELBL$y%~8`r6^MZOadSH>eZ*e)7bwogIUHSD{E#FmmlIcUY*9PcF0ju$}E8i(kd`n>L-s9m416b0v5jx4fu-xw75YvXLwP;jA^-spCLph(Wi^M{nZRL`k7P{4wu2$Sv}sqb&BKF;8r7^9)4NmI(fRt08@lh4O;d&KAk<6d-7M=+O@Dc<$O^mDP)m`0S)VXeXuCnty2oJgGa0-V2$@1})J}6t|N`=Qs!<Ue7188utC6{7e<E`L<Gz<-aNLjjpX40C|nMuC6f=i3tX!6PGKlG-<2A9W0eedR%;IPs&BQ7Y^tlgEiVcwBuFD;sLk>1~+;S{LLnJr}6jtQ8c%t1s#V8v6rR8qIt0S9W*?pVG>6_0vJa^{~)vI8-Ax{ZP7&9V~apwAoDsDf1^_2KTBILg+Tt+ParQrx#bJVw{Vows}j*wEjb4`aRjyGsic0aw)_O}3LHdT$(SD);!1nX#Tt)w3;G^b(U{PaAg!f}LcWUs+#FxG-yCFx2`QTLl+|PZL-t`Ehr61HSc)KIW^rV3GQSSUTbA@iy7-bx6D%Ra8mu8*Uw7mj4VJr2E1ZUHC;%O(VT;dnN+=kDF9`M?E8|P@Jke($GcqC_UlC$ub|;;mY%p4`HwJxw+ot2cr9yHJTvGEIluxrPH$;M1;<HFolT*d=Xn<d!0Rkv{%mIT5VnP`z$-Ep|`eUq3x0ceRT)VCr4^p|SK@-n)OO@~s$FeRr6GyWJ-#`n&9*%)mi^l_XuDVCpc$J{IP8MLxoVL*14poP|@i0haM{s7Xv!>Hl-=d!>v9VZ1Lpt_%GXkYY8Ax|{aI@h;*OEjQ!;=iSC#}G&9Hq+s(Z#1J?@v8Z{54*%Lxk5}{b<c5UHd((O_z2la&fUpq~|S<r9_z*jN!v5)eGwio{ji$wVHyZ)kR2~&Qy1`5cD=!Ney-O438>4XR(Tki3;|)G&(e{fL0DLTNIo@e=b+6)DmpERtvK)^B$rJkZ;(fPGElhCemB_L`fJeDrcp+Njf2O@Zi-(UYsx?#}92j5Hv+h<yDM9x^ede)yV-<p#sFsi3?+8*Rt$0h~stb?W>AB^F77fVOOF2**XC!dl^3PqDv;?Z`B{V6|{>0VQ-GJ+LxDuzXv(=##y|uy4}v#qX}Gl&vu}Ddnmylh;}i)0cCF|LO)t$^6-n5eL6xQ++A1H&$IH6N(OYE@2`w-pkn%FQWu;gGE_?6r`?%pMO`nnLcd|>2!V4Vf}?93p(L;%Rx$;<T|wPK#Eo{_z|?At7S#1K9{TkKGQI#3_!S-`C^SsNWTY5>SLr#ioUkgs+9GUs4<sAndpvi^WT!d7rbjF4gZLbNiNKHM7c0~s&ul>HSk#|wg~ebwsHPt>@@PAt>3Tjo<s%f6M_O<fg&YnzCH0##E0ATAOc|bbd-OUhZ;ltXLEr<)c+lPhDj+lk=L_T`(#%*cPHYF@{)FyXrX#rPf5;}my3}4pMo<(IoAZk7bHdZ6y`pXPT7DLz((T<rw%@mwoZy+h8x1cWKL{~-Ji*ow6jM3AzU`@g%(^$2&1WCD#01rIXYBiid|8(GpY_t#45cd9SRQnOs3Tn0;wgyR52i&-5#_Wbu-05GZZ4_IER2@qLYxt-d4WrTDE+_OBqjEIVr1+v{2g={j?2>&^H${YTf^KDT8&IsFL#pCLNGF^$KhDf@(Wdn=oH<5O-Z3?vGULdsN;3%A4gRK|8nN7lM|>lmOXFrR0@+!fOU}A2o!GVnH0VG@cL1i_4WOGWlV%+c$%&RE3-Kiud~j=%-M0>3l(-WXQfkLx~(=6<|9is3<eGtLHGyVFsw?b%s}b#$WnG+$K15EY4@5;%ZAQHv@I`X!XoTJrOA~9Qk}s<zh|{j3L0N8#C8DM1bfm(AyJa@szQ`VC8xBcvop9>ij%Sh6!oCT{24>h^24^0ZgL;0gtDs#Ro=?XLtdq`l~{?V>WpNnTFt&Zs+`L7fvi3)#XVGt4Dd$!{5PerInW-Bm-dwV*7^!yyEi(T8`=|5=%DUVN4uwnYxv&HzrCQB_Am!D0cSG!<z7~yB3hWg#ic~q(qD%R3cRLBc#R*G31jZou4~>33Yut6_$IkiX9dEq7et*T%8&L>r9l8gGD7gO?un0k9p&N}VPz}e`<M#uu@TfjIkV$Oi78=sS~p2BO&1AmWn?dTRLcu~Uhekiw&}u2Pgp@-F_G5i^%WucVS;4`;Ci8f=il%$c5o}hp|XD8>5@cgFLwdG(4!uP*nC@ShG6-aU;+i{mvuW0C}Q~3&dDA||L?UDflX~)3h@=pA<d$b9(0u22lnawf>ba&oGJjaUu}WBWyiqc26z~^!5f3>_DYQw#o_S&w5%6ew(d-mu0FkLs!5Y7W1x`ahmr43UI0t}^zZU_;;nqkrs~I8i&0vG*B;_W$-5E~X0&&6y-?NB$Tz-rQSf4Hj1QKZ`pH)jfWg5UW%~u?klIyH<^uU@qY6>ooj(M}fsr8(A#IEczy^9;Qw)I%#O(mwfGP<pxzJmf=m|t3L8)TSHkG(j13aRvxSLv=2I>%|7wP!$Ht)^_fcy|hAwdYzlr0gQrBUVP4?7G(Exb4oyoh#W<KTD2uhJZ`^e<+i;H?gFvGqyY9oto|(6cz2`^4KnyP{Ae(_$=PkcdcMpwc{@sCyo(H_LYBqr3LrZz`+(;FgJPN31Zw3423Sb(O~Drz{Pz$fOZ#DhNf%3X{yiF*ZjPBOb|NcoOV+{rCwT6U9UIJTkeyqNZq_UJnsbV5El=lm*B_GV!T&uu$v1!OPX;4Yw)Uxah!Z2ijPe?`0(j<|7c%J8r!(0(PFX0158`Hb$JV(YL33$*e#`HldLU`IQjh0wQBw%T)#o7q>b?;@;HW+`_F=yP|4Fh%<wR4blK5jfkoNdM(L^%;=J&3Hgz*7m*Hl>TXbkeT#`bhnz4S$*w7Mny|p{iw7i-fBKpl7iehje8;c_k$DA5pu)yVprGWaOSXSiM+j`sjH+G}yuS@I2%xQF>6wl}haU?JNBn{{X0h+%^S`k%geixDtzYOD5edmHFU-YS@y~$N7kV*Z_zT=r>^OK*nUkH+>P%QlWxoII(lB(y5hj!Ni06ek3tFpVjwlf?&-bQV6d?3x@IVgIfZt&ELQJD6#PgVIR2r1RJj<d}+BK+y8aeACLs0GcLpYF>a<+&4r$3dp2#{z0`)+z|S5w7L)z_Gwy!|D=$d+qclM{|<$9iqWqm65qgFLTQsqF`l4snLIdL;4mTnL}et$NS&Wn^am?M)#Q)R7UAxGQ5IK(@D0?z^!BtZ$2ftwi2J!`2G;ZXwsAL)y&o$#NkLylP0>@1<$)>FFt25kuK#9E7_nOofwF+pLM_#ki<3n|rJk0qFk!fM>V`IWN-hiDcCx-AFwegF=kOgwHu+W#Cv;RObRZ3uoHrF`VZotr!)ZOX;GWkA1;N6C8>#PtQvZaDs4=h@sf+gPoe6+%U3sOU#*Yok88m8~wkl7FX-|@3EpFB?$8WUt9_xEKynck?B0lsu4<Cge5$uwaMHCL4z1MX%|HO2*`OdEJRS{ZWJzY*@JE)!x~T$WjKWgA_YOxm*+8_cT9kiOu~Ct?V<z!8D_<se|pw&!=25k(qS50(Gr+j0|m>Y@9N(rOI~dCV*Y!zaR_>Amz#YnW~KiA7d)aT_WSF>5Kj=HEjHjuZsm6YdWAOsQ;aO6n1KXH=zMmToI)Bde*w707yW`{Q{(hQVinCyBYB5;;}?+a_n>3AK|(Zzjp5m<z=4EF=)n!v;A`+BBw*3#rMdnqf3G4r!(BGQ$T}x9CAK)4s3=a+N_ota-7%7xf2NbgNdzPS`(oi1G@}oSz$8>KLP7$k%-Qf(0ymB=DN-ZPGrJNtCw0cUp%o1mPPHC*a8M||EpC8d!6<As6?(s**OPk_&#WM{jpv*TLjNZUX4j>!z=dYg*e2(pwafJ2TxSBkvTRrOQ^@-M>V?n-+8Ec~_cP3TLDU5&JQm)=e3I!p+|Gw-i|#0YCx|8uS|WC+4ZbC`%n_k3wk7m<VF**^s8>>lsu&haX|||@YYx!Ly?uT6l}azLOxMsUq&Pm!xWwU|Y4HCXhG2)f(?Z_e>cY-R2j`Zq65B@!l(lg;>Ijr?;h|SJ94X)ra1Xn95om>j+RCKzRExtL35qZO?8}AFmO00G%%rPWWMf+BYa*@qQ+BC*_&0H9$;+aZ4<IzxYnyxn(V}Q53%<ZDvVRV0<o!h5Nk}HgnpsXydrkkTK{aPhXvsQh#bJ*l>b_vs^+Q3EK&8%$2L9|o?Mua-hIo+TA%T&zD%_FUdvcW`3Hr(na8S`~!mEAaK#KULeBBP-UNKS^KFtB^$`1RF#L`pKB0=EgX%Rp{?bjW$faW$_C_=Eb+Sq}%_XaU9cNf;^Q6PRp-86!jhc}<^H<o&k>v`YLErTF7!I+`1dtia9aQIyZgF^~#$*I86sK{SuXJi6Mn;yr+<rugUS%a2E(m%wV0i_1$zzgu*l4FrfItLp0SXuS58i>A=A@z4@gv9K=MGpss7Xw#JB$AOxyCcC_v4niH=^1oR<67;cohQ22TG5@8lcX3YfpALWCohLx>I|{p+=q4{gUK}n!Wq`r-WsD>e<Y(V2Sh=8J<u7%kC)9;hmT+?tFm@Tc)rQMkH0s`;cW)G@H{-J*pG-4xn$ef+*pwd##LGXO`l3unB~HSj&Lm7SyZ-*038Gnv$hB^J0=8zZoP^je3;e5<8>wI)<o?@6#(rs-Q}V38+gXrzl=iTOicfWHttn2`r>f8eOAtR3h<I|k3~fCTc-3q+5zl<`fSRG69ca9qI2LyX%{r17=vg_!Q8xez1Y~>I%HBpXNPp-Sk)PJrqWl!oh}?PavXE(aHQ=f%cu3~9!@BL%~5NWRgz;Rgq|Eu1|)tuoT3Pps6EMO<i&A9(3K97*?|Ddhg-{bf!5Q4jRrC!FuI%x;Evqu-^=}ZLG90_)N|DJ(0%@xlmN`vdVY;XhP?;#G#&<Bvm6*=v++Vla6VyC0T9Cy|D@0~S7@pIL{u+({r-!WFefp>_F0*(y#tQm!@)vca38N=M5<lNE=LbGgon03uYP_GD+BL&O{1&;d`K%SLI23cYF`-&=&#=?u>)sZ@E+ArP6ezk`_J{>41)AN`ktIf(9mR^ey45at#*t5{x^^hU2qFb!0&yVIp)y?W5aP#;r#Ws#%eRVj<I5iV%u#XqP`FGAxKPCI4a)hC9QgjE?W$pn=J~uvj74-*z%c7lKI<JxY^v;RD97Mlefc$hJb$Gw^>jxnh|WfZ1pl#PjUi1+eV-*kEq-tcUbMKuUgE-e);}3FxcBFCrg6=vO}>!!1XCGrUS_x#EsP>KDb|PbyA0vU2rUGLsTEA2`$g9>mc1t1||?TClhLyvr!Cb9g6|>UKE6&DIXeKSyJ~iwwgU>cMlIJvsO9np`r|D=T35L8J*Z|$zLt_w-#G{;Blo*vRMRj@jkT%WuhTKcYRj-pcCgQ8u1Jbd49r>d&buaNe#k8GXpWyZ^V$0{+~G?Hb8v00R?%t@flxgu2!&vFn}kch=`1tBX~-YbtyiaNEdgB1Hd7XlSk2BU6))5(9%gNUI?-v!OJ^yBx`xH>uAv=+>q0UnUy>z@3v4uMKdzRxd~e+q#>}kqr?gcm8F6-G{@lWbP1$%*q<EqJTi#{lEYMQTm@mcDUY@B8SE;-N)ezzpIt!7HK4=mryzDjTuFYS#--6$)a<8?L2yfw%Qu5MR<7jeLZK7t(i4JfLOs<TL2<52QaD)V6>BP>o;OZt*2*QA#fz_@rL_UAY06imb3GHSNu@8vemep9rvm8D5c}gLIjQ!k$mYz$fbxdr2`a~M+QIup1(Z3M-s*}+fK`+0#Vkl@{OH{AU%rr#EQl}=>5av)nU(Qk#m@EN2~#+IU?voiS7s=0l21qW%c-)YIVz6$*H8vgE3$gguR~)0H=f|E2~QhypFwZid*Q-2*|VrAw)tB}4XY}2q>4*Vi2*q1N~OD6y|b|`xd#-gC*mQ8%c=dGjv{X-Yn56uJlRLCIP48^SsBT?(U0sA+vTG;OU2zPKHt`YroDV}o_5u>a;X|YA}u)V6P1@p35<Tk7dzYM0Rwys%p@wUJlzORq?l8EQHUlrlv<)up*QXQCYg#-Y)JVG&C4+ydOC&412qytNlSWE4#np+gc&aPR}h}JnqPp&$(QpW8{g#8*feRHR^5``4QObLb%zELNZqXyTIFr#R&umVRr}<=-5-Z@gmEwA8AS<e9jO<uCJJCQIqY$!284sQE#a%{RkSH_=|FG1RTgLsFkQfD?RIYMrs=s?Fu0yN6=g$8D!(CA!Xbme!;`5q^R+rUVFimJZvo0%DYf);3v*!X2J@)+Lc1utf<25`9x*3IT9$BX)u1l3Lj9A=S|gZJrTt=8g!9j-Z7_d-JrS`<G-(7~x;Gt85Iv{iPH5qS&UP6Y;zJ5}bl|}w&GvZEx9VL8_fE+G)zZQ!9wv6Rh*7rA*bTd1&shN4`p?+Mfx`0!Tp-udjqKiM^>fULpc7ZPGG;?SsqaqUZR)(@Djc`3uKIhy<ANWVU`DVb7fZ9^9Ev1$&ADuQ#l&l3Ke>?6NQ1vww6jUN@CIflWV}{%-%Hyy@G?1&Y4Kq6fduYDax*xH4}r;>yr4rYzKFMu=n_W~$%QZG0VJ0uG@C$nk6Wc$3TWP30>r0XJmlS7uI_&o$J_-^ai^N_mq$*d$I6xXF`sMv#uWAv;9SPLB(dvUW8*m7VwQA7(nOa2V`NslsukwWcWojza|ck}FGjeBqAVPxtaAvk4rT17i^AqEZZFUQ!o8qag6<ET4RDp%yA<Sts_jJ6ZxWin=cp5<PQ*>oi1rFwfuu4uD%>A{*5Iy57nm^axR8{c=Y}%iL21A$;5@_Q0+xt+fQ1NCbyb>r5QJB~!djrBPUbxC?oj6Qv<xH{A`yjcx_<8?G#8AUHME<3_i8*-w26v36j4_jB_W9x>}pE$c<<E6xBd0HG-9%Rj2?wfg%L3B@$vU%%gg51-vn(^eHcxA3!0#GJ)#s~L;CtEz!$1H4r-oYT1BcE<6wfsy3)REZB+#MUEfsT1-`y(m4D~t9%k|%N>91zK;jO5K3d*p=m>-xT%NZV?<S<`=mI|~G=s^8lRWQmYWM?#X#330@<eTU{4h9aN)s62RGpt)FRwM=Nk3_Z_4lD^yM+tPWSFu{2Xv!*jv9i)mXr<X83w(1CLW=8vLl`bp}T)sjO-tWdFA4Eg2~cLqQcr@GZ)`j_?dg<9nf;^uj)Q*PE|OO`7VLTI5bAmMPkqowVqMwj*gk`jraAP$04=Xvn9<To7bviwz>)_SYl$rva0!xp1(!`)Gi)x3xC0@7+<?Xt`?%)b+Wx_e|!4?rc^L@oR<&V(ExB0-f?te3HXbqc_4Jjj97?DfZ=U@qb^|<2}(ee6<te!dBuh@_53vU;qQZtoFZX!`-Kk%5G>6MWa#V+uF2z;L)8};V6y3dC^sMLw5n(^DWQm-&XA~huJx<Uv}5Oi)R@e2gB2_1`VyY=I{c{<6j2)%;SV1vq;xoNXu@PZq1aff@z~AeeiUIc2tKM%oZ`Oh)f*<x6VGfz4UvK)L#&d76b1D=_$F`IrYixHB*_0fe(o19$21on|E;#Lg@WSB$!rTkY-SR=Pba3~NWmeL=!8&uSh1W6%LW>w98Cl5Fu;YwWMh`RRWgf<&Kg2VYM{=;4f>mcyl55PNzF}(STJaiKgtb(bb}s<&&h315~1O#4g0F%Se#3~m?-TWEtGVCJd6TsVB$@=<oyKxdwkTUF-(>I8JTsecyf*e&~>Z1OC2XhBWG5Ko<vm=^U9k3cH9Uw{>xVE1;d*)lpRw1A`R+t-Y0Z&s0D<@E-URKpm9s$LU|C}lw2j6;We6hZ%yL7T#3_pw=>++sLC<#!Kx>&g8hR|iPF1cn2;8k!b8l72D8sXb>m)+Zesh2SVo*hCx)|pn!zl3V8Sd+t_Ua#yp*5@7dffiD}62vs`C>*){0Mrl&9JPAcmJV{XhUp*F0p0|KU5^G^<V2`ME<|Bc{gx;OUXA>*DuP;}@s-1G5+~O)Zg#E_dsOwX85>gbf{#0|Y;2-6n7uC@b1mzGN)az_;M6A9JZmNc&gQ3%_|2jRc`(r2ScBLIiDy+oNq=DWsuHJo8qZD+5xm`sHG41@EPRb;o<~AM9~W2X|?u(Kb#A>F~*e#)Yt%Vvv&OXi$X+5D^+caPHMeJKskg%Wr{IlQTgELQvjRXYW1_%@tWG(l7ehoV&@W;#Yv&v|w@;+kTk<{2D<<d_bHzNc(qy@-MUZUPIDfgXa%F!ul*Kq!2zs6t^CJA%O|n9N5+AT|&$G?-ZY52O&ZU-rc27_O`d+SES?*rm?%2=tA=E2VmY7IS?SN&q62zTlG9^v6fRt>-4D65#DyP0et?bV<bD5Ta1c8%`h)_p~+=&;Xj2Iv3ahb41n#S17`E&3O$~}x%RaK3C2faMxU)>rZ0#5YqTLpQxOqn5VZxx2znFHH`V(avrKz<FqyDT)lcZsW`;FqBk{Gc-Tp-<>uT1Uhde-*xHHjhTx-PgN1O89Z9B742L0!j44;0nSKo?R?Z->7R0VLxj{BV};LdIIr;OunQoXKwSIczK@}K~1c9h`os>K93=UdU)P?1nPM*ziIOik#2k}RqXud0*HYeF{;nS#ICfBuQy4N2E*EINO4#~?aC@7e#OIvovNN&R_+5yhOi$Ci0Fxpu9_H08?pNr{NmGNNFtrP{%mlgjP|mp@x1)5ZRd%_pPM@lB0^&PWB;0OkDS+;y_kP`Iil{D4F%b7lwcN`y<b1Fe${yb`0Oj}(;%B6TF;6O#%kK#nRa!&WdhtUl?&w#nf*x^08<wv1ZZFx}?*219LVn#n@E#1Cxvwq%p-bnR^QO5xl}FOIVI5ifEVWkppGyTV!%5uI3HN1XZc4>b5Oi2_9@b-nus18z-_16#IDw_))lw?UPY%Dn|TWrK5AI}>B%RLM}73Z7~>n6%C+wZ_b9p(LP^WoDKT?EubN6x8A$JZ7Bj;bXEQv;fIjkszYS1diL5pwgVd@d&y>8dfq!f)hbO?T7_Or=}ooU}Q_@wPr6}{d-&Soj$4dK-Z82qJV^O-H@-%mDBP1Mi2O_3L-g4EMyBMifh)>H05TNyMr-uVvla)GQ-3Xrs$z*ok;}zNG8;>kB$R`<z#TO1_j~41F`~7K!XpApy3kLV)~szbW*b@)nf^YqV@d)(Y;ZGwwOSWSgTbjf_@1E4+ebFqN*maS_Hy`Zr~9iL4@(Gb{C7yY!VggIx+gsrIlAB01XLHGR5>Zi{8_^ys<tqe9f2Pq&#Wsk`_zZ1AZcL4Q6T~G1HjORHp&U(U|kB@h?{^RJNnSkgR(@6mcPFjH8h=wxz>w<EX~jq9iN0qjQ^IO%d7S4<JiCLO(>?s)yudZanaSoY_^V#PRGe`8>Ha0v$xN0MRQ62LG~Ny0Kd-VIpkW1o_!n9f{3`!{yINpHTd=bE20LOU>XeCZ+j~SJz*o^(h`ieMOED8Q|^mCFUk1DySW%IOXVM8Zl^9*0<R|_H~Y-0!x0gJ&Y44@30|y_hBeq3i74kL?b=CHjLfrV}yjh|9mw+7m$+p;QjNk@xD>648ZM?xY>tYgg11NM}`$BvXWVC-7G_QyF~_r&tGha(v^a#urYbSAki5Be=3h*BU^Ca*}Q7{MY=jH9HAst+$yPTUcAHG5KRzBCvQs)Sy|eUKfwFq#U~p$z7PLFQ3e8dy=m_T>^0)_IE4K@c!ea7qN#}$fC~fbFOJr*hgBLq{t;%mDA6EqxtxA6v`cmzcx$<dllr`=`v@H@1D!yHE|BPfj(-d7n^`wK{X201@(#~!uLj;1ShZ|%c?aQ(H|Fgc-3oejS%L5anebJ<Zh!PqSgt;aA`_PW=%|k^&4Qox2=ab(0@&H+&+^`&jAGF=ylOfEl!)kEDX1r{hoaj7P=|35IAgj$K5Xo#`cBP=Wz0N6qo>Nxn`&WU?x@$rzgrv4<Z57>hVU7%4Du|y<gx~F%`xACzk=7Fj+am&Pv+kDiw#4w6P(ME?Ci8YKgD{ppH26Qb|CYgPhc3G^`L|tmb_UsWaM`w=39$W!)&Rp=Di{*Mp@W-cdMLMi4XlP&WFdgcOz<uUD-<1zZ3$KD23gjH#Ob%;E2L)E?s;!j|hL0u5teD&3S;X2E3x;k<!o{<G?F6`t?~FL!7O*%{MHi2EflL6hZHt(BYS#6QlK|U-e!VM(Zr2E@0h`_=Q@@?sEiwPz2fxJ$wuzHE174<3@g$zGfxrW`{>0w=I`UL~6O5`~<?-oJ3n(bA-B}u?~&-|LK6~B4GATJAvT{%MSNp!`1a6=3M%>G6j0d16M}WzBCzD(6cQTtoaiGQr{a;LG~?Qx!idn8ljj{l1@$06aBpjTfFXH)a7D-_RJpu5qUucux<fa3?N2}U<F2_cNW&6{{e_X977?H0sU^3ivtpwk76|I1Emn(EgH=b?%E$aHm1&)4qY|&P84BS`tJw)x{3MI+mZ?vEWS}%8CkQ3_1Xw`IWgs7PT*-xeqL-I#+${CQM^h!W`|tQGZR;#3VYQS0MUm?Je}D<i2v;}iWPOfI{EfZwF(4oaxm(S+y3}11A;3@-OJp&Ap}b+W>H!!hu~VSat--qy-Z}L@?-w?=f}#Z0(8DcN9h=qCu8aT4C=q;!IWm!Wxg?0oepRaOJ@t!H?1TI1lTQey$6&&9+03H01oapK*S~p#B5R7zt9VqSe@b1se80sG}RITD+!OcEUlfE*e(O>mQ-u!BTGDw%El-x8mR{6culL{<l}ayuXTAKCb(p(aWaq;Aw1PIGJ2s>v~<8BWRY0tj7oxYPi+e*`=P|P))pWnl_vZ3%mZJUUfY6rJ#>S0T{B@Y43*_<c;5yWZ#uAV>=bzSZgq747@DASqjHIfjJ-XwB^da=1cE86c~;o@qRXMI!y*8G%0?jc1p6>z*XUweFM4fwB1-Q>-BT;5__YG+BTwH7c%~UJ(M7r!GR;pc3D@j-7Xq?;oXg2MqI_$xuGA0@S)o-2Xgqf^%)g2CfVn$W?RJgl;^6X1N3saJ2DcXyrP%#v7$yXZO>@hK5fi(|M+sbaxo`&2JvceNdjw6}r?rS&wA8DzTJ|*6utk>vwK}7fb?<by9%eYm7{T>Zw*}OY*0GUMCjzg2QcfFk61iQJshqqY?{|rjE@LDyQE0stbHwoH@WJw7aU3PVrb}^Aw=nV0MJ^HSpcZUq+*&mjE4Qviu}c?eS?yA`FYU&%<_x<O0D<XS&<gdAhK`N<yJc<RbpRJW_#!&HA((U6*AoN?j6!TClCwt;I4nggC9P|_1vGIf)d4Zet}e?G8G73>QJGV?*IcKv4B~{Gur;C?`4<$W0j=ZeYys~nGHnzr2nVm{JCoZgX4)QU>CCdz2MDJO2|rH?c(}kQ$%5P~`3I070JLj-W$T4x-KO1Bpm^5xslIJR<<zZO)vA7z4zDu)tJiXsU)Yhzr#*G3^jn?pheU}XmwVGeiN3oRi>I;=Z5MrEQGf9UoAvDdUTeDB{ziTaFG|NGY9K$;xfh6%Nl(}3{$bM-o>9s~OXJkM(NFAJzAZbwb#Qmc!zJNpEUHW<3fI?8mVM8rJJXPuHfgts=v}I)NmMi#5e`J$LRNGxJ#CF=GJ%OPcwn5&%&i@<u+->aCq_JCqMTcV0q*OLDbFzqoUz~G256u;ZDg_nw+{-D_lkfb@gWQmh$Ji5W#52kHM7<V3IQv&T3ctoXr_a)fYg?^%CFrAL-@d#XC7BjJfdUDGo>pWaTz(c<+pTU6RHVvAa|Dp;zC((h5hkAtS*ziRWh4Q!i9XopsY>s5i`L|%0R<XgJV%NIt<u2c?=fr{07`5PY)9FKTYvpPxM;dG3SR1X8p1UG22U6WvaTA=a)881=p~+R(BdQTQ<#KUnFtoFNp<AgSrMJSobL6v*H8-QYstHfu`9fRs!6=aHXUcu~T24cmhLEj9-7ozO~j^l}zU0mkYShxY?<}<X=f(=mRAb!l+8o8v!skr=Z08_<niBG@kVx@PA{MF9;7A1gc4ad}?=nT8jyy($WbpI`H`$MLCMaM}U(5*XnwOvL6dVOK*oTeNsgjU{7hbLHAyQ5$5Apz&C0q!3&6gPDDfLI1{0itC(R-<eq(P4qu!`X?<ae9}OWLt1rOQSYz79=bVKXl+C0NWJaw@3|Q?%0wweK^uGQBBYCH9FVQcZ+2n`K>JhaBklL183lJHWLe3tQq&cg}_vBO%Lh1j$Ei|w?U1nSW`P8LkIQ+=Kx{nlB7VxY55eV2w0BgpnRT&}aGAViTaxENydYbdSQ68uezF_QMpBDW^RtKb2-<Ftw3RxDNR`-%G9Y|7w$ZZ^Na$X`-JyicDWzO-X`^%iiB{eJ9LcL?K`%ytmFb8vq)(!fZSi^j;yI8^#aNSs-&-bgI=lmO+^t=)h4H6+wCKD<pSdU=dq9LFUSO|_buE@pI4bPXBz_^6iz!k`DI7y34i&9Fz2Pwlra*E)XsFE=S#jDRKEi><6Q@g}XU-)ssq73(TQ%*CBw6_KbM9n9C!Gek#4al1!bf6^DH>u1wna+Y0)VZ(G7pO^IuLRDx7P!yVkQ%T8?__iD?TJr`Z?O%GGI6|TnZl>F!}xLn-OryL*Ws4lF5;GA^CHzy#I)t*ssK4LhD4$be8S3<DJ$pd%j72RT&8s>$A<e6I-YF5KSl>^Z~=GRrq}IHq>m{*$%D6(zp!K=vDsHI>%N-^7O72BXm$X|M4fnubO1!L1$B$7@9p5*J7&V@bS@kdIkJ5h4y2V=@d^G4KpL&}oJ`v#Ha<lQrPG|ARWw)zk2xYpODS^nS~yhTZq8^@9w`*vKwr}DebnjPQQ_UdN;rWFJu|D2)IqD}Y7M$bl-WA3xf^!^>t@vEWj`PmqOFKBDluJz9>BchJ(@Qjd|n2u(4|u?Hl?V0p;!8n%)TTvP_+IRVI5X>ox&Q3E12z53j_^6RI7Jda|6fV*qwWt3ehCdqS50%`_^bm^HT#+nWu_Q75uw0Dz^#EqED}Ce6qo{j4T`BTGJo(HplVM@c7V}_JE(Mnc|o%eVU^(g5wd)nA9GB+C8AE-TDcEP`MyNo$+qbsQbY$ZpuL1-nE$Z)CzoKkXGtg?U<94;IgF#@aFsbQv=BtQ{*NgMXOvtkBm~R&yo&G7J=msDIV}cXgax0!0YP)lJDJuzZDq&dP@%_0>@X2$91}E{e{KXagEZDUqq4t4vG76Jez+wX6?|AW{5J=<HwXeQ5k+%Pab574rE1%9#R?$>7PF5QcC2x+{DFS5&ddJ#Jh|XFn~N{4%gnYlq>KgoE6OwdzA>N0xL}B5;Mw+?CqFrSzJD%n$R@0Q?-ke3B@%73{UnINFOVbRVte-hJq3NKCC;Fg^G4~vtgK?k%z@b-4qOsnHfad9<$W&C$mZW=@iUb^D;1agR5?;)}Pl_Unr-K-$VZe+H4fsN*_ZW(bAft&05^ZUF%1hR529P9g<&*YjgW-L}H;#g2TV$#JzAx8?d&3Cdt&R`1=!&gF2|=^Bi^e)E~x|Y8@=m1Vxnm#L+a{JrO5Q!Da#rMB@FriRi@(0%M9F`r!f76o2+=pghU~RFG0^#j2B>opp_tAgP;t^)*F7xtO4cUV;&JrG^%kAqZ{m^k9upoFdfI2Z05X@O~GZrDpmvcNf-A?k9>fsxN-yJ&EP);%NrZ+`K@qbUz;lGYX0z<Qb|vNdmCOl99qwBsykffw1*r4ze_R`3-baSPY~*8{_%kTJULayAGfN$)(sydT5$%p&vNF^h$`iB*R7N#OtZ`J`kOZjtxU)Vj86Rv)S_VBSUs_LvhfZI(1DF0hA5SXJKJCr)U&X;KRnxN8_KZjOe15_vN84Wbp{pHi&i+y8Y#b<>m&_g$}pvg}0T3`gSu(#f$^(MhI6<IB}<qI!^c|0Ms#1H+6YKn>%e)7}56w?h4HKQ~Rv$mI_r*JOYc+&>QXAcSrvAENNna616+|0yDpr3$2L;r`JCx`A`3~QRlX|ogziZ4H2p>e=|R%C{~N9q=pub>q;X=P0!-NwzIanB(VpoZIt6pL<a8QvT^V@vDNjqg{neZ!hk9F*V@{llp{wl+Jiw0e9Rv5BJ58*=?%v+#*LAhBDg^9EH&VLnbJaRCW?qrQZ#<xhY@>8rprPASYzd65_mV6Oi0y@jj$L)wutg|5-+26o3Dbwfeg=lWJIl1oRT^J9O;|7I<4>xp2(<<rL_fUNv(Ipys>W9;PenV4*8(yN9S2LRp%7ETzLeb0wqEy3$#LfyByhtwEE&kdXho2755L+deZCI+69M1BR|8E_@cW=Ci%3~{M1EnE@8I&#7AsKp5Ni*Vz4U7^Y5TY_%0_(TRkZbe5cBn=zjDdup6uA9EZgmMNKe$-6i4qC~Mbw;bz6L!6RHFM<qFQ_t^0UoS!Thgp+4VUC!H**SWk4<sTwn&9k<WXoaREZkl6SK<f<8f<;l8kje`7wbD)A%~@x8e7KZcKlI(tNE(g~%QbJz&D~mTdQ6y*-wl8JBFcz}JbxA2Qx#djjf)rp>XA-_A21LI@(X5hQq_2{W^z;YknkT&5V0AetCr*#aG?I$*x7M^GpozflV}Q~qPPSD&g!3~v(3^V`K@3aRBUxZ*f9%&Mn#)2Q;SygUoTBOBZ-e(rW%8hc(3vJQ{jM2j-e35(J}%xEG;J`QCQ7&ia1xf<25|q&@1ScKn_lZFbp=QYAq^j3OPg!Yg?VfZs2RmtZlJoC<}YMb{lM$+YUy+ZANJNWWAj@_XS^OUk)v&N<1(C1F$Id80X9_9JfFhMuZTv@d}5r;%&Y7FY=aYM520ODGN$od0br$yx2(KEejRT;FKaCDoCrLsxETKU{ugQ&@F;wys;C_*ppC8jNPk36id3#GPwNKo}P?t>OVszZj`%_!!fR=VnGaVyrZ&@HT38sI%|$a-V~J5=E?kTXK)2lXu2CRSAXCT=|atfaHUfb&Q}$-_cMsXqP-~3X!rNL{i{~Abs=peMC@;~!8AwB^>?w(FcC*HHxl1|D_FfYcua4^?Wq5+U;T6ucR!X^D`Kpe7q6=a3vdLj!H_B5q(WJagF6pGM*u&#(a|L<zcdD{)|gwL$D&FS+|l{e#4teNZws0LXuphy|9`C78+*P@T?s9jH7g90UZ!=T2f7PxT_)5?QO09pI#q}|V-Xrs<Zf}y-i-{nGi<c)pl6n84Q4fT$JU#H|Bx$TJk)2@6`*MN2vRzU?x;qMxbK|B5Dy!r19kgwL#HhTtG_Zmvq~4kC)fQOjkYRN;S8ZQab#UiTU@O7Q<u%Zk959jKb_|r4MK|z4B%9(v`JMi-`cnsTNP`AQ5`M<>7s0Gr4iLv@Lsc(%Nn&S-y=S3ne|))7u#`dKeENAE~e~Xc#+vY#mrV}T7#RoNgh!x^VZ}XwDo<=mK@2#TzZAj8U>mqqEOA)50KIi`w@O`?a3P9k(FKSbr}$!REJWRasyNpuI^QCaS*sj2KuVem`|w2#XMbk1wj2gyRi6=g+IAk0L5kcuh`)YnR=;DkVG!%0&Z5e^FVvP?imQ<1T~aH^Ak$$=Ys`KRrIW5hA^?nomOlXM);L=xclL8N6n4){^g<lY7PB|uKF-gF`ReqvW}sqPTnq@yI}(@LL5N337N!oxT|pkePZHgZ;`*A;t>{nR^d-2b<h;v>64>%@-m_)#0~0ki|Aj^rC=NQpj?qd`AH<pen2;3khw<T;5~LN*uQWm&Nh6{knBOfrf3nw&2nbZ*I46m&$F5a7Hny)2<0mGro+t+_BTWol|KbMAPG?~2Pg8Yi-y8c7tu<P!biGmVrGnCbcX-ax%4;xgwS%ig$(*zs|R=T`<_!NCK$%Z;KdOzgEjUnQ<rN;fQ$v1u$U-dj2?p+q~yoeE(Y9ICe1c)i11%V0L2%pS+F#sKAV;dc|7enKQzM;-Wg9bosUJ^yk3;bJ$jTV7rj6CLwit}sBKAIuL0`lTvT^@s4!h3u_*=<F)!~~oHVfPRf5Kj2a+fIuVF|$0pyaCGLb+cL2BO2%EAfjon4-+ws3jSP$#e%DjT7@(3?Y0-b&9q`T&?3ElRNJrmK$p76b#nU}6GGQn}G}5SpL@F5xzmxbc$6ODfG3eP>B2uvlGBp@K)1P{qtAo?y8)t8VAm5(udM5LZtvUA?lq${TN4ZATz9zE?iySEpCa^%!{`5pYcvr+leRvA93tZEd0FvNYgo8llo#ov8Sc$yg~oE|8mHzE-Y<XzNPe9j@18j6`8vag>T)OHu|kZI2|?;-Ji|nM3hiUk*TS>VJbJqG4H`UcSaBmr^M1V>m2WQV4JsO}H8iSm+}ZwaTQDH4oKwt8(3`hAe7apoYZ8!c*FgXPjls>Slo9y|08;abwSu1}F80r1wwNF+C&B9V}Zl`b62yNX=v!d0j}S2GiRUj?V9>CN7jdU(>zHFifbbTo0v<F!;3Re{_laXsD676skaAnNSMP*3x_z(Gfbi$?Cj?leDP`IIjO%&8zmZtzqvwY>vL3#lexO)+JcN1XLBIoD#FDjuW4%$>X*XdBiJfCpC5f*Z>UaRk`;Q2Me+{0oV^khtG~BT8-Cx`*3Aq=2W#?t$MQ~_Y^f2Wc`DM)J0^EHa43vIN&ZsP&D+hLFF3wi=NMu;MehhP2LPZ$M_xsI<$ZBMIM*}Y>P6V{O_1>(qc=9#4FUwa2=OTcqLtLfcZ{(Ao~FEK#*XUvh>ZF!P&KrzX};d<O9&vNzc&$8oI$TIF07ec)>7El5s}$oYT)P{Gmzk<4;B~akQz+P7p)D@NM@Ej8sHLUVv`e8`0X*m!ycgkDL4QoYw<eKSm+rsrIeyYVW`kB~Jl=^`AOE(GDPcJbFXL#Fl+bQCyvtIdieLq#XwFH%Px*w#T+qR?irHJmY4i18$vpU>iS~zgUXgB%(mzAx$%u7Q{-Z(CQ(@C-FPEpk3RlyE5K%ZM9Fz*7l#@5VHmQVHr@T>atPATL@#+1}GqA=PaMVXyOztl2CYnC$A}yBIQjhUGUodks!SrABuuTA{!L^={exO=CT3w)g>CtAK3o7sJ0-4@98tDDd6HxAeC$JK4Ix%xGbd2B|iT)ctp5!XE0(@Bn98514(db(g{fb0P2B-8|vX{79WL1a1i*TH0ajt=*HIdUnJUwVUnKJmV$SF<l5Z|B$C5z-(MgpaA~x0g0EeQb?pb_Slll36CX&w8@RUa#a%eq&1OozY3A-nGpl>l^c7u=BC<6%|9RvdG8h3W0}liR8|V?;I8I38jJon7d-Aif1`)(29~OMr`Xmj*%;3*{kg<4ce!2-O5I4##X9-p)Ljfmm5+3rVRfSs)T#dtR6>T-`$M>pYAWNJkUU|AlhOnGM<l^D<fOMA@SP@i8Bi^*Of!LMlI1|!UJAB#@V(e$X)7c(VQ3D}4%?PWeNbg!DW5RP)sF_<J5kv90xFZoYi7`lUk=Vu3J(9`!^K7LM{|k~B69z?P3!|N2zN!V%_(u)ec*1nZ_Q>55p;%(65p|-O_|b-eY5-|^8|9LCchIF}{T_ys{t~|))|H%3ftk*y*Y7gRD6rQlZ*rXx8S<d-K|%-iBaIBM5k<)Rfp3JPEJu5(=lJe)Xx2<Z$UOS(tsM~}8MRES3Hp3CtVx)jAID;SZbbB`sn5W_<+EoXNT<&-@sAPh=IlTVAFZ=S*3p5QV}_-CTz<@G>V~(#ucBqB0MF8o3nvvN`T{ZmLni)ZG_0r6JBwjdS!Z+V)F#rJNu+Obc0}oBKsMT`GG@cBdk{Z@<mgbcZ!<TvgfzEQP{;=~JHnWaovLVUsf(r^1#@cLyQWW+TkG9dw)X_t@?*I8KwD-+=EKK@;UeqIHZ4ZYoU8)G!pM$Eg@kgQUe4BOn{iqmjlwdQhttN`D<X;J2)r?;h0)BV4ny(|TzQ*Ylb~#@180OL*;hG{9-#6)6L7zeJlXu69XeVHqTj@>F;nyO_ddT-zu2p-n8c_o$P}xF73a3+sH}K^3%!r6<yLY?7tE;!{F;+--eJcx)b@cCv??UL#5C{C?Ney)Qd6B(+bgfzi{lPC%c4i!2L>lD5u~KQQiU04ClZ-zR!S<%{E34wXSBDAVytw1YCka;LLuS~HW#lNVU00#%OyZya)C?vJJm`=kg$?8lza48i%aF8p}sf%LOO4gbvOPkue{xJ@YYFu+BM(FhzRrZXce5I6=PitR}hQ^!fJ0Ll<hT8T&ZCnIGcfS$FtT8+^kVCmlCF^nDsbjb(luj5q#8hRP6M9ii6TqY2+Pn#OTI*x+ik1Ca06vpDHeRA`RALa{JBeM1TgxZS@%EyxUmJ(m@>qMP1GlGhg0vR+M+*LIE~6m044adS$+%jf9iZZ*G>7=x&cCSRFx_Fy>B>Dnr#y6KkgemJl8*84in9r?cz*6&`nbjv63J`KTW0gOIp8Ho4NyTan5t7+t(!Sg5D9Y%RE(4aDe*c+1F-H~QsF3J#IUiy^_m#}>ILw{M#11}GRhBo4;|6L|{z?abd2pZ|l9!))w>FqGNn!y}3hXlMpK<0#;J@dPf2W~qNQ=_B)z1YFF(AlsB9wq4t^{YIsZ)t5@WZyLIzO%z<#qj4xG8x#w4vNktR-gi?QoadSEZ#Ei$0zsf!F}WAGyzQwt1FSqVk=3di+uX3>4B%mNF=}nw6aeYXegj7~=mVp*Y?>5@w}If3!|o06iMAhs$UDQ>`k+z?OB(KCI$)RBD&(~LZy(bW@aLJ?5{9|W%4+I}OTFe}LteRb`n;|l*Ej$tR6Xjp?F~PzE{LbzcZTS>rk<X;OXR72)U$W~&=|AoFIl*l;Ev%X=gE{}M}1m<6mCo;w4?H4F!^-I&8^>BbHAa_f3d)8+tR~IHl`yX?QcfIL81$&%7;f7gm{<hInT>=^KXnxM%eY#%+&#<R^MYPJm#k%Q?+sm8r?5?8ke|}70fjX%CULuT<VJOTt+9tJ$|ki6MoWdzajiO1LfELSQUx4pLR_1lXgeR#EPJF5QhCTu(s?<%=SR1<c7HctX-q(Txv_0S9Z9dC{^zsmu@m>R$7)J`^Ximfr0S=>}}liXk?sJ=;8nI9OxF<zL<*xate{^+Clbag>_k@@d(w2$u7R(-Js*vi$Tvl2%JWY>fv9jPZ%{gY8s2ZA;XS%s%D}v^Jv&S;2!KySJ`#)hM2aw?<hsXY<g*qZRUp!aJdAD*#$$w+32(vR4dEnTd>RlBZPPdzV76D9nog*FBDaFJ^n2ENHM5v^6l(q4to=^<R6~X?->5QeY=kgqn#F#gl5?-XFM&?aK6iD8W-gm=!%lJV%s-Rk4?K}4owN8zp$MM?PXg2<Q-XT^5@r8!V>Ehq?aDj8GRK7srHvYE-Fh}W$i8U;1PPS!^}DG>E_m^a=CEwt^r+%K6NBqA=})feF(H?8vGY>SGrpvWoEEuenOJ%VyEX&xDr+pq5!)fXsaSTzpu09R0o4d@sQVW?*oU!&Flt8*W^GJFZFvS_9G?q>sb5e|BKfZjnLb#Eyrp@7bSJXgZQbUSq7?_-C{pj;_*9rnSc^har^YEw~w>Q<8XL|tU6-BbYb81qR9@HnVd~<I;?VC-%ib=ktP*cE>$ey&it5RYc8vpW7r5vlAq%(hikaQZe~r|-cpmEm~3T;F~j;`&Uys#CiLv%i1D`xJ9mh=0u)xcukI0@OSg4OF&qA7Hbtv*pv0Kfh`extHMU(RLkJT`#A}m~;V()(2${#2hC&S0jtqpu>mXh9h0CrRFJfR}gJ;nf%sK~vPfFBSS|2GTMt=)&O_0l;fW@_zZ-J7YE*%ylbgXnJ59d%G>)JE95~iHudXO^BFLvLr&-nbCg@C;VnFapUeC+>BAqC(PsSMxkRxD=7c7F7$Jmis?DJrNdAgovQXRAWMeJa_<O(S9h<mE6yjPb35kgz<^i{h}_<Sm9_19zaD;Xy<cV_3bBA(QbE>wAlo{!!rOLt|`WDPs{;vJK-lXTZ5Z4=cvF*czYAqD+Es@4VT182b%K+`2@WEGYERjpDJyF~hHO1%4k)N}1Gi9Wk0PV2UlcL$0SxdVR`9$;SDzOmUk+eumR8V(f9`M(f%lDqHB&DmG2OM|0;1Q>NOGZW&O`Mpti^l$7vowuaV*CI$if4C>-L;g5snTH6@=I2?j?zlDhlfnKx6QOA_qSB0st)9N476iz(zkU$*I2d_$7Ks&tBDrC80?NHh9Ts@>HF(L^}RFwywZibVTHI=!)<myijF$eTvyZGRefX?h}3-Y7Y@%zTKX7>%>C$Y!VjGAFV;1RR@CN3^oNxYQjDRV)rq9BWuUXSWsWE~iMXiF9xope4lgQlG3W<6<lR(QwkHS$g2kKN#j8_f#g)lfe^t)z;iFI@fLD=LVw`)B}~pThl4)%5ks+c~}M+h@>h*PKwPo_AoTIJ~XP(U-lH6+xk<3~NQ!*YDb+*70Zw7g<c5y%9xFo$D(bBUFO09SO+|A{GYSgUIM)pMIDGo)h+k;&U}?4;TDa9)t0wi@<wg>d_hD8L?gVz9h7jO6DFYE#O17o$t#U-~w?D^P6vi7!E<ltW0nP5R}&4i9rZ9Uuo!ci+5gajQ3lRL|Lxs!^?CyHig-J%5b=XD&}Pn%}Elp-0$xlc;MT+snmmR%LB|nq81G`E@p)7T;^q(XHS!gs3E>NK0rCy6TKEK+jB#*QkO^l+;8x&7f~ySFlI|cmS*a`3mdL6Gm$yG4pgY?PeJnXEgnvf`G14ESLC-~Iu|$Kq;5)?qbi)96$s`>6pSkaPp^&qdg>E;^$AE$%QCk=Rv28L5@^a*i>(a7<A$q%RIyr{i;R{M@2VsCK(>=_F>px2g&(W>k(tMHE{vlDWiqLyy+Sfr)U=XD)*Hb@uE&-&{`_<5;T?3D*bX0vvm)?&@#vhKYE0*!ukL@+Y`Y)}8`>Q-c${{F0N!yTcC8y3tpdZRSd+&qMWe3efj(65tOYS7JW&d=cNEInN}r;S{}kk@aalXSu2h}=UjI}WJdpSp;T5{-jLb*+66DNTT}_U+?LDa_W)#~w+3v^!ig&8GNPe=0V6euBf=b&e>y4S;K<U`k?&FQ~l8l-0G4C%HBB4`{?80(7ayP3*J0KqR4xm}bU5BalsVNr7;$I{QiWf)zrWe?acX!;srw_ehMXsH7lhZ8^T6bW9txwF^EbNux07R~-;ZGDG6NG74!galzw@4R(wo0bt7<S?gQZPt)K40*Tq?#<!>|?a)ef6dd`?A{(Vs$B+^r^78yFf~SnNo@*+P<Mvlgn4q{<<c9@ETRDxmFS*bb2kvttV?(z|13>2ADxOat`Rbwm4}ND(FXdyOP~)Pd-o=hNtYnUyeNMQbdm)OUL_ztkDu9aDzAV7@<|c)*3$fC>kwwu=>pMt0cz3KtU2Ht^PbgEbbRR0f?D5NBp6YR4JTTT9PG&8#{JB!wdqk3XHrIU#5n#iz1I1+>`_6C0nSM#sHlTF=THbg%)Ca)m9ssKF5h##+k&kP@XFK;EV*ilX1c^nK7?24&<i6a<sN&2N%E0iKE!VK_b-Ag^6Jk${IngpeS9K45I}-5t{i#6?8;a91{InpF*WhAxNr7$ty~=>;B^gmciDiETJZ(oINois5SSxkiDRu$_i4?+esRq#x}+9hYV`u+cwB%;Tl*sIE&-N=fmk-W-u+>kmP@0%et)i<lpcXRK*#cVoJ<-)I-4(ni8`PJFDtlr`ZP1Wjc^SP28E+jDv~@zvvO>x;N`DW*@dD(ylMFDY?t=6J-evS~;sX7{OZzNmERDpbnd^YbkOmb+6yHEbope0ADI3=$8@gG?D3AHkU4puE>Cq)MrzJu?f&fu?wK3=3vxxim;c}luA@U?O#)QSK5YiLZ`r}xUdHeI(IfXwGj#MMNhFvd!TU&^vr8QD4{S11ibi8?kas8aTx>^7z9_&9jM5qp^GuOv=~1sd|&~ggpMm^XH2wNdYVX!JGgcekc;F-e&3KDs|O!+E!{*rq1j%E(_X4T8ieErj6sPEred$E2WH@`DF8Lxp0GMjk@E-M+eINW+C?p!eMzleaFbQ0%{b(G#ndU@<p{5-#!Tl(p)h1%6k7x(s^HrHA6!gb*Hz$*Q5mW>?lBt?e&Sb%Zt<kAA`;3}6OvF*^O2{gc&WPCJCd=NT48)CHv3ZC?w6ubhJEDW^fGQk0_tCS8o=#?`BL4ZPiP2wfH3`&?IKQLG?<i2ME)QtHqNUe-`;9e-X5o6vT^o*sz@OdTNp+t_Ad;+?ezwShrwU5hF<rlQC=9+ySok+Afay~voP>E@ctPvgY$%KxF86=H7#lMFnE<7PcfutZW;J+FFBN(M8NY4`<0o2Sl7`8CfPUT&^mzG?Kw_LDI7R?8C4TRVU_6u>8voXKVc+_b0p3(Jiv(f$ieA?m7$q~G<vUoM+nrt2wT>>18oUblveM_LbkJRu;CB6B}Y0A7rqpfH|-?DlB|l`Og3&_D@zM9INY$1sWHh^|3%_+G(K9)w~4;kB$s96lysis&L}1{QrHX}W433i5E+@D1FMSm8F5O$LrO+0st1+<yD2=$w}11FU087&3#63&)Dly`TOy!3o@SVQQInsInDPuK5hs=f8ljim<#{<@Ntp}ROh2bza%+DPotr~8Vz=cgP6rIb4~H{ClVNSt*vKayjB}aI;#`W2ml9OK(p~)$Sr+}#(9dGC3Uop@j?_J@+L|ff9^mAEml(Cwc!utfx7m_x&%&E0jR4T}n;m<IK7Y2pBBTu~C8u8J<ZDiMR_CXc7$|QEJfHcZ-Uc@ZjESyu<4G!27z9&D9#o%Tp(4HWf3>Zdwe4Yr4W%g#!l$$U-cR1|PNrkyU;({e0bn>fE0$Uz2-Oi7AyYn8sg~743eOC~-Hk7qH(XyZzmWkrWTW(tK4Ai{B-2-0?59#+OD+DjZOdf9!*(2o)IJEr#mmib+6R@pBLZfRyV+~+4clHi9SIzU)CEpuJb}By<K-=G_1KJ=fM)$!8kzFKtDaKcgS^H5kKlqEyz&~G#ifxEP!HJcq_bJZ8}CoO#t)E`)St6E2-r-zSXO!zV14PQY~<rAt$PigdWN6ujTShJ*cdz+HYNVpJmsbb`*uw2nBsz1>mfVbzc_^_sN3I!$vFB95hPrc6|g^=;qR3WP?C5FXuO21(l&Q1QrB~gUH|#?yRb4aKWxE&E;@fcsP{TQq_zGQeaPDmD?1usfdAbd#}kA@OfxADn?zW?(KNQ5E)-61*dViH;bNVFtl_f%IDr92aJ3zsyr3EsUFZqge#X?6Uz$N!zv;w)(+T|X<-9_~n`Zdt8SHLQUf&Jb?uU}QD(@z-__V5yZalEa2%%2Gz*JMcx;bbgnISl8MF0J27#7y%6q_!Fr`-g$)E)F_8q3hAAS33BeM~F55V#deoUT&(_sGk@st`0iu}m6&L;vC#$WIbn=~`kq#*F}(u@k_JVtL~_@BME!I|LmvqZ>+%|Diu3xbb6M#_zj!%(o*6RZM(yinu71l7nU9l5A%;HhpMnV!VK9gME3MxU%U;%_G=&?nOeRXxC+B;+7y3ta`{XTP{Q6H}N@D#9i2;QC#aFX4U+qFcH@NQM9}p9=MrxgO26VF74`LRA6W!Ia#;vi_3@jmaTlZn5tJvjEf`TCf-^-8U36zw;T^-!7xI)7!ZA_m>tn_d@OZs<!M`sFc#*}#_JdgO+Oczi{SeC$Vr>eNd>wZFmr!?fe%*LEwQOgu&@)WhqYn|prnF@M8D!1MHf-U#}WOtrxv=Q8y{eWqR(xpP^ants^UZcQmOvsy;+Tdi<^hzljjx&q|7#HvvV{y+3&%?BUy0qWFM<y;EzrQU@$cb$TN^@HrX@hl53*vq@~4yp5HRYuzPGz>=|`yJPBs^Z?*DoJEEK9@3<sD)5V(a;|i@>A%f$=N=^0$t5dXfIOWh9)|cK8f2})=&&NV4IqE}iZS*NZLZkMOvz2T-+1P1^g_U`nwNpNtnm635+CoGMQ>H^Mg*!ihMoMK_OFqO}^*<5H+YXPWN}nBXw3Kw3n0wpK&u?3aRWV->8L8C+<Xo8_-_GPT(3PC<^4n#N(XX)sH7*!cA?hi)OhZ~fuLmvyW3<C_HQlNfQz13ap?yaDZNXv!g+VhiOJ;l}uCe7g3zfn;0)7Sc&*HkB)+<W7NQG$-$Si+LgG7xKTA<+p*Y~ZX1d!52twy#&vZ=4;&ixGAumS_>2nHN-mm=&U46FuE;i>8Q1s`lEL8&l+^=Pw**rjd+9$MU)V)G}wOj}@gHwW(;kp$pv6nP8g9(WKI#dA`%mCC8(`|MKpgekL|RZhrJeI(8A72Xy{<a~}#0dVq2pc^?T{_Y@HCq(&4-h_x^%XvEnRF^uSy|8!fXevfScloQoIrV@Vx~LAFAT{_@C%D_GtlhS37U(lun)uOG7F`v~qfGS-)Q^e=*X4x&tXIpY2j-MBWA$_saq0#N_Iv0bRcZ+|0GT`l$P&%dfczaao%~qO2nHA58QvgdUlXlbHs>;@&>*BMNE8`?+A{RiEYM+WT)KUU1ZoP9!#^>9(a9#TW&q|V?V>U9mnuryK6@ctYhFYo8GA_wd1|cVRV_-t$1b?Mj^}xbD2{G!y@_=WQY#Nk!_sOaHagHOywsCTfxbTA%2uY$zYanPz&ONaEQ1+D%zmXXu*|OF@#W~&+As)-m_=5wmhb?{2K7WrJ{*d+p&!VDN*xZw0&vQLX3$e|lwxwzw&~`|C#rmIYUpit69g3d49mfXx)f1L(w<fN_;Q(JGzk4^B>tPv48%0#Y#wSX+d*qSGgrTO)?_#q6js-7*2fKsw#@720d0br@}M}Xx5G_as1kbuUC)UGuuXll(6|~3QH%I&a(V!8Hqpm7kV&xPcrfEuDPs8O?-VgD@ylDQiH+b=P6(hHLIa^jJ#So{@&}p@s~xl{NBM`@@c2}Fp-V=1Y-t)yD+lvlGlv?a%?--r0qwnO6gow7*P4XLU)M=RI%33sJH62-GZ{K}(7EkMuq)(+`v}F)DNRBZx3qZXi~Df<u1c8a3kK(wtF1dsWSdHb8;%dxjNiptVjXoHz3c`bVJ>`GqM+f@A7fB|g+_|6I4Phy@(YJk_eyVDs(UeM_U^U1P*f_?l#4nC+OlRiKi-Hfy7lwPdsF8Uq%(2~nFQl|{k~19@#@7!j`-&?gM7m+PH(J6`!*7qooRJ5k}0!GCW2xzR#~=hKm;LRWqEtn+S!CKf=aiLuz(?m3y$SW!A#J=%qK|8(n_1(TKA<YOTYWFeCXWaV|+BtX5AUX;W~!M8bXvwG^Iddib=0D4&3@xpm#Y5O;wJ+uaZZ+TC-c`gW>;P!9tmTc)MFn*ma9Mw%Q0lSO0PMuJL)wrcP5x(3-4Smng_W{s@qcsRc7-8b1~HLPweG0)|z8Y-G~<bI%}AAW6KFQ6KsVWP`!LTz5k0>U((8b0DM0D=xDQT(~tH!zk5|W2JmAUj4x*&xz%6;w-A;oE~ww&67SAGI-(gSO_K)&;H^tv|;LTaf)o!=23sgM`Z03_O(M+w}LB3S<l$(OnEJu%xd}w2NGKZSU;wce}=8;It%MZQho<yS=!7C6&G2?_bD`Z4~o5e=Sg^Z$j_O*kwvz%1;+0pF2#e<AEr%?2V4)42DP7!Ziyg3KnmwUC>mHD^3b4&MC4?z5s~~XGTT5`v#(>j)jqRHJw<l*_v0^f{21u-2ea|22HS~(q_9HZlriIyph|a-5t<(yCRC^{Ul+|omfD}*XxX=n#_WMty>o{&fvs`%wwCWODv(P`*?hg}LfIcdBWlh#WguP%kOrvgk;2GdnTo3Hosz+{x109uqm@{(2+nz55{M{C2}FcwEK+{&=$go#dnj=>A&xRXjJpyBaVx~*VDEXFHC9yLAd?(TJ9Uu&eVR!YxWot)**g14IJX)-!rD@x^-*#EJjRK6WqO0@*JL=FehAe%uvt!^seQu&)KEutjPl*$Va$S6;=OyLi#lvudb30Ou?YpbryJckRzh1rGJHWtN!VB^0n@UV5BW((4JWg#fF&`?Z_?X!8MjsdWtqds0&=H+jzqAUAonCM^UhOg%jqTf7HMtgKA-K_`hvx3-xDvVEnui&U&7(3R*yfr2$ZZiY(DhlW~OhZiM)!OP|y19j4yz(yKJTbUi@r^UW%(O+aS#-!Nq`k3r4@+k*(2Ds;X~(Zu5A&<u>pT-}O{L1>{hmVP`43Ux)%a6j4I4i|x+iQtm89&fvI^Z#ruS3w=J&n-|nc3lvL9qKv8;bVl8Be-629Sm5f%4kAX0;NByoin`Iz>}d13QGY$91}G6YglrAY8lzzm#MfwtO)&$wFoIXz6<8j)Q&8IeIeb!HG3X`oT#Y0ZsQ-RoN>rcR;8c3zTYhFu6mArw7$>V#Y2T1t&lRK33B=z0X}38*pYqQ%ev1c0A;o^}7<3EQ4S9FuiF->DC`89Re9Ckj9<A<_KCnu$7fqW1aD4JY{3NKq$p8CBgi3*o#o(#u^FyN*aM+l%Z7!L@Q1ihiHT*)RFAx0B_*Hd2FbSTskZW;TWO^<%weu{K{3`;5j`A~x%p<sBy2v5<=-y-bSw>{2Mjg%?!<Wm8jln8Bv*}567om|rf=sQ9ZJUZMtfC@wzH0Kz4NSdF5xhN5BA)%<SMUKH>(_@^j1d8+!t#NH_m1zqqV+%bWbpoqBbH>6k7=gnX5en+V7En{s-~s}J`8`A(PN;rE!pL|>M$oghqUUa3I@4Fr*In${*BU^Kb7^f8_SrQsQmd5WbME#Wk-~?Kq?>(NS0@}sBcpWmrlN9l1`*eI|^vIHClNxrcLhyH}fTagr)1im7bb6#yKfS6>!#1{v(?6xsT?Hiky|19ZIq&7&VyZEWRqMM3z{ecpcpH4eX}^`aq($0!tu(5|OJ{^(m8@j+F1RMy<nj&r|as5wXPmI_3b<wGagrdsg9rn4zz+Q-TxPfI%HIw*JP+m9&#U1Tj_yu_4E}!zL1MKqG792Usbp_M5%hzhsGQPI(UlG-lAg+Te2^+P5aAUpo%GDX&i2T!dJMqcl+IXn|>iXc7nD=#6tNVfu6}iQzs-CiMvE(iSXD^!}8p8<Z7(Li(g=<0b{}dQ0^1&w%15;GdkFHCvcB(6A|QBurdMcen&BR>y#ueVUq2epy3TbKafJdP+T6Ugoz|STtKVxFvp(#=ZOwme)(%?|w6`KK3#gO8(kl!JDPWCUZ?Rhu+<o`M(9WgilvVT-U{Vha?Xv$rkzs_jRELj}Xgv-4%#3g=o5kr6fRdVD`NwkbfBSw+5F6>7@H|CIyg=E&APC8e+9&jZUzPShd>B+aVled7YXnj%)D_>%^}N8{tpJUrKbgHqS7M0{+C00Fsfh4tWwO+3<6UDx(Uw!Vs*U?A04;g?(gtoeDIeNm`gd|L(WKs_mu2%a`{5!a81>VCHt<X7v4jyU%5gYo@mJwj(m32E%qkd%kNKB>r2>nnlfC=wrDC@uC^;!Ou64_Z$|cI0oim-QGs~P{p*~&{%2~UzsH3*CurR9JV`v+c0pK!)zO<!^@#DO-Y40DvFQmHfGy8o)oU4+<kTxda#^k#&X@=?IYtOaVn>~W1OV+GNQQ!<7hh%2wxvgZ1g)&Mi=s7qEdS0<w_jH(tb7Tp?G<r-@ywkX{<ZwwiBph@inA0<f~|}_&qo6fxMnIDR1(Bvu3-piz4sV=1@i=>U3a1dx4{h4F)(fy}m5yEyPQ0v=p?JM=}0f{8<$x{5ji_h7Lg2`sI4E@C)mUG84g=4Xt6_vy_?Rm<;u1oKFOxX%6tdi~H<e`c+?;IOsyq;{#ifHMyax7;yclGqc2I20|N1E?GIn6qkdBZm~d|UjS%yA^uCVh}6$I^G*Ck(Lc3;g4Dgx%Wfe&y<0D>$>OXJ<-@x%0MWV)*u%sAj$gj3mX@;%q%?sMQX@{8Q0(asm$r@5o<g5?p_l&wv%;j=mO+&=(^HwAa$xP$Epeih>&0`oX{A9cZ)Pg12J^dS7Mw)oyzS+)(QoL$#Mna1&pbIDOFf^%@PpA)H$~zZI_zyU@MfvXxuO14Qqrj{o(S-E1P>XG4HpjAttvV4>QdS8j#a$hVW7z8*T(M_k$~aa1u{M+LKp)Lt-k&^*8v=ItW>+`d`!qXMg3cmR8GeU1p$#^vehgq=I)Sjr3=x56I>AF&it_Ohg*g^!6^t8>sZ1Yx22pCImDZ_wvEv_7*O>Urw%sd6nla+SqS^8QDDzdmIZwvtBv@lHF(Dtu*SehV?|47@#EV#uNw4KG~`9%@`aRp9A*Cxr51H%MhuJ?T0s_Mj!^!RLPCU>9ItXm5PR+x$gw<ns!R+n#qtScilrnyFeaaNR~){@$R}HN8u+kTEDv;BYhpwF!0l*Q<VvY)ob);BP;vCg!5vY&h+d}~#xeoL++uV%<cA}sF*1n@G9<^ubi)WB>^dLAKs@Efi?EHqK2{p6QOXsU(u$W6+y*_3%N9!iZ<K^N_5gAdsoxO4jpv#d|BPWJa{MI|mr_GfH;2|t^i+W{!$UK(v7>zSB7+wYj<rdLyKHPWzjOKM=lr0T;uqEYJ&kjs@TxSvd2J#A;$*{?IT<%cWPOcMVpk#V5l8kxpd8sc0=pff)O<)bqW&_CtT2j(*9-_EmTz*~4ZY^f<P=zZx_D3SBSq|xI3W5Jc@*kHdgSr~v^Xin*sUYZNJQGvo#4xDH!IWC1RM<IN8{o=yK1<TodSS$NqlQt1_Dc(jQuV%eTR$$0ZV9i4$uA}v|q%qg-WTQ%zpN;D%kxiN7nGjIC}yYY=y?r*H^ePXFcdepI#!PDLswYS}?Mr1zuT7+8s-m=<`Wc2N=l$bLt<%3(<IK8l5OJv<Wy|*&11^VN$uZUUaBrwN=m{e6aTgb<d~o&5eTMq)(8-VH17`gTJ2p@pEMBa!OJ*fKahU%BivV^5grm66j><MPC%SewH0)j$cMv)jRQyP&<PRLjsxQXR!bu=;j0q4S3;4MlNQHu8Jq}-^16Xwux60tBdW}N)qiGr2f@q#!eQ!z!A7a?YE%fDlOygkbWLVCb_(*+N^Tmk`gG0YH*mehC{-+(2MA7)RRIwJr8IxdRGz*sHPKMRATd{4MtMp5@xb8lwg^-(RwX?0{2so4SzUt=NF{0O}UXSFsv|Q(Sg@2hPUJyhnnf8RwqD=#XmmQARWBC!-B!?-^JlQlOL&eV<i|YY$J6fK;;j!KTz}l)6hK&$682#p1yw$7??%cZ@@~69U<jscowjzX%r|x#T@u@-6Jd+1lw6m&|f1J5#f;_!r5GwgO!sHboZc0eBpA+CrTi8OFLRi;lc+ax3s%T#y#D!Mf9vOUWUscX~EnyWBYtH8T`mXA|kimlA`&EP`;ARlW(xAgE2CX1DG`J5F-<RRevYaH6YS~IV_>iF0($#6|K5)YiCL2rqGcRCR=ryTu#*2Ql;Mv7+2uB_~PKjV$g_3sZmL(L?=p^NUIhO)deL^$I~BJNAge$Od%nt`8?C4%|LbjbKS>>`e-5Q*~JU}%4=oUGa{{1qi^nH&e86S-qH@?khFkqvs3Q3WHnvs8K#t{*caBQCV_{s)vyb}paXMZ-LzXdye4S>;?6Xiz0HRVL99MC4tfE{k<%B_Cw2@_g%L(t1<@BD&=0%$4+>k%TyCM$Na5-DG{@6L$Z<rG6x8BkT<nnOKY)4imjX~aqmh99-`VRxfJ>r=kwRacZ`sxFuml;Au4h|YCv#6Qh5-*t?Vm6-<h~4(Y)<hA+Vj?vJWS^mNXi_#_06cppZ^IK?5n#+gQs-4(!<%D>lJT6YI7Kv%Su1dXH{Z^l$OAl124@=vTAMnU7ymKpAfT*o#Q-v-4W}AFJF!=g~*yEpG_=Sj6r@8Iv6&QFjq>oaOkS$*m1H6=Tpy7fRssD@OPGs^D+)&FUS9@qMi1y*zKU1?__^Y2l`pwFLBdN8$24+@uqvX#R3*L1o^q8=B#B_=0kduo-w2{V>W<M;yTGTZQmv|ynJEsA#whst+l(v%|do`N1!ghIEk`*ra!R}0mWvuKs|avxfTos8Cr8EbfFlnLHQ<J8HSeL&h7^rqIB1!d&W|MCG3%MNp(YArSC+CyLK%<!l6LE&9u1#ROXwzZKV7XwJei4;NUWHMmS8N%r0Kn91$SW{(?w0jtTBRg*C2v*#jtm{TLGPN|`YWLWP9*RHF8<XqG>L1TLdLLKA$?kNBj>p1Ee3-YQEJ+*_Xp1$lnSloiW)ps@;xauK(rk@BkfE{m1WV<EE(Rz5{<>Zj8D&9EsnXw|&Q`ji<&Q`hfj8*2c!{h-HQ+X(J&nnP4hXJ4B67{4v=-f<ukdY$QBI4T0kr;z_h>1JG+*ToD_m4l$|I!I^@fWbZ~2T}k!g!j%I+#b?uHgWk*QH~PsWv2C6!T;iwLsGrfkrSKMwyP7<H#VB!cu<Pvrv8;H!b07c;gp@@3la0O#*3bAn*JwbZxaT!%e1yn*Etu4A{S(r(vKO#4=5T{A5fVtb=4q69mNZ!a$CkMPn!i&c$>t_t@*8F;u#+(F4S4UBq|%UjDXwsD$%c<A~}`!!Uk+@beIiiUG)SIxhoM?XJRakQRHvy=9ep$Ae>ON<_Zp1*EsqEvxB8C+iU18?h<pl;!R$<R0it<_d#7<AuQ5(hqwCO7Bp$P`<XdFRGxnrQjA=Uq9%7GCXsuD#ubX1GVdFE)4c7MLv!&Yu8!&5&BB;A^eixRj{l$Fx5Dr*{<y>~<qUa`-^-*ViEWqV<{#H2Pj(Xxoy`^XUeu9bbTqwOEST(0ZiD;SF-H;`-8BmwOxXc_Hf|LcfE{xtR&zRCkxEBTN_&w!x}tX`{DxI>jmP(>^Xj0rD%C!YIbCqcNkRH4$j+~C3S)u%sRBCo0v^k%t!7s7)yXu93GIFBci$M~V|&h<Z|d$IIPW0Hhc0S3(@w;X@7!D;#i8S05>t1OS$-sQeBjEM3N<^61Q10;GSN)qwoj;t)QJ*%_MjwcIfrQ#-Kl@yQQ4;52Vt<%HiocpJ8eaZ9K3YN|EJU*c2;$gWanT&XBNTDytae#OtR`HfdoV7%<cSopys%F<%rVgI5KJ=M*<q*kC2puCPHEf85Xq7Bx_B!F#{L6v9kIp_HxMvJuIEdai~q|p=Z(oF6(;j6}!`d?y9OhYc9aokY?0ER^C_grBUx-_%Y5Iio=oUzkHTlZkU0NMwu~peSv_mtt>BUe$a}L0c||M5C3;nf4%^`x<r{3G`Mmv_dV4wYX?0+-n6{Lr&nU;^G`QR+#tb`MeF|wG1CIvWV15@U9#j23-{hOj=!sv#`QZ4*rdlqdXC9I3WGvr`MRe!;+WbZYV9d@xTl_5VdB#OQaeB%xrQnKl%|I4Ead~<M!Thwq9xSSrv*S$xtyQsCE_bR@CQezf}N6FRqIwN&$j%i3)E@hadKi{=%>nlCA#~qC}2#Y5_{I@0ZiDJ!rsT{9qa>RzZ^O#S%_;>4~AqQ+5&e#%J~amn~#?LJ?gV}M*!ag5+<6$zsAKuYJlQ40Chh?;4If*b1Cc@yHd1vjGw_Mp**#^t{gK;brI1{_F;-!9`-i?7N7$vsWV;a=Oe&YasHZ)as>*z)*w>#Q`sUpp)76#D9MkR4}oRxUI)9{JwI9oAZ_mUw~$AUADMYQ)PBk*zCb?mrE-B?h|s>uli4)(QKYN@X)RWvi|V5=!Z?%R$GmF>)xEtab<E(g-N$YEUo<j_Cp_+7aGxBIr@B=JN4n9*#s7PfiXL2<D+xFq_y0r-YpMJPxOvFVV!e|Lz_uLYCND~gGb*MX-_pX8j>Rq6`!6Ew5-cvExRB|L!OBVwoakvnn0JyBevq|Gm6p&+g8ATqm;(NInn7b+qxAgT!vX76>;NU;2_Eh$&58K7I7h~xn8iA29^S&q#8Wt<bfYcB1nS^E<k50QpxPia*3Kk(V2mNmUFKYU7@eXaS?yROKgz-Co5Ou8U^AWE30E|=3MSQ}$PB*$B>3^~e0M=nL1D`0RX7or)Ebz?&F(J+iAX~SE~gVGy`yjPn5Kd$Fy6GHUc+v*A&rjPG4ZG2CN48aCV%{hcg3b)p<41^W%me7!lfGFLe@|+v?JGb(F0~11pIrUl{e{UA9Q6rk2o{VmUFewP~%`{Y}cS7VBYbK;hyQQWGA-ciWP+Q>b_*wMQ3S*)643Lg`>cDmYaCzOtwp7V632_)9RG949Ffe1JVg(r9tLP6O`+=B*75Rx_wRJG#9t{9Cce%l8C-V7n*|fQ)=gtXh41}u$+Kxxs<f+Q3G7nk_MFI8n%&fpP)?)TFH-A!clDz?4DKW71fUKF#%)VxARzBrN?$hc8Z+8MLcZge5lZ?6)0<pD`vJCXSX`x1W|pB2GSK$7tOhBBr^}ai8g=^3|kz30+Baz`y$cv(20+O6Z&WjSk8qHli1Z3Z1g%F(JVfb1|9c9yAX8Mm%#w4mOV0A?P$$`q5FL+25<G)Q#@i$kvhL~s{N}1;*>^_XGI64{<+{ZY<Iwv`#+(FdE+b->zv-jz5p0D7@e(?#u=CQD0676(M3(pE=#Q6aNm2XKdOuWEq6GNUn?>3p34Q#0h)1uexK8hJt^XB(Oa#3GHVblC`Ucv=rL+)1UfZBJCuqc$tJp#vjf)_&%19Yw6x80Gj%HRS$MhR;J&a`xi=r+;$pQo15(!Cr<&TBN#FyjiAalMdX<dWW(p(~$N_g#GwN~R<I~ba;9HR8MzaA228HG5x2MmXx0tjL8E|Y8*<BO;yrvUU;#k4^Hm%r<QZ#tf>f4h<?e;62yvC=ar9wSTj;p3nOTI;b?B_t$`utf!0uD4nBa1K&8NjPkNm+p(u=Vf7%GC{N0hN6V$B&;5CqAPlV#ON`$b)Z};#1|t_GGk#{c;zWR-#IXX#wm&6IRJOm{q`hC+X`Gq{N)+MYR>>!sj3Oq&t7Z*Miv|p81ci*P7n)V1!b#(g!b;gFhSBJg$TrJ@x@moe5Dn+gcSJVO&YnynwaZo<`^uKYXkjHp(2S1+LSrz`8fpb3Yg^K+$Uen9NzO-svj4zIsiUCL*p-+QZNjQ-C{m228~a7RU4?I}~y4Q|X}rpJHSA7D_8Vcd7J!DrgU}jr{OyPx!iGbazS*f<pI{8af{W@OToeE~3MHxoWPb`7=M|j=<3%l%XsPpFy=MwlH{?J{rvjK(jV}83V0Q_8oh#bgPI8H3OZ#)1o1@bM`IgC9z+7x*y5|C`8F_r+b;HIWikL>BT_C7A_CDO6tZm1cIJIN+&5oB?~c`H1*L@2zQx+53?r~_^3{zFb&T?@$jX^O6%Y?n0FPQk;$zFXpos-O-#9NEWqRf3t~;9$oLf2QN#GdESWhw&0LoGOa0zNyVtMzRA~8XYi;WeV2hh-fg$3OJZ)WKQ>-i`K*FxGi!xi?eLT%yf)+u4s({t8(ix)NE<Gm%S0{BvmI@<`d^tlYPO1#=S)%$}>le=wv;i<>#*G?a3vZs9z<h-588?R7C>TIkePN1*bx84ExQdv3@L2MWqn|J@ub}*kI$&(<oJ7^^M;obO2Vovjh;4R8<a4CCnFEH)H(5hP1hAvYi8mA_rPR~@F#$->t!|qS-35Ug==RCeg{n_RD`*4AVFo~~v8S%2lPrv^m{T%!PXpM>B^0uc%@HqcS5xub{CPS89FWVc@(uu|D)Q^-MvD197i)oOF6+)a0&r$!R7UIE0vP|!mj>=&WfQY$>2GvY5-hJvLl^YS)Rl!gW2v7%f40SlykVg*(r3GfC$Hp81e8mLz$3f}*~*NDq?+6|!LJ%w-k^bmbCfr248}32N8{uLa}z<_tZ&x{?g&{@Xc!slAKp?RK84hEB*d-o0iDUK4w_3UuT+0lf!lLb!JVU}#~Lzlfb%S}UqH?rrUv4w27HT4#5*)lG^$~vY*EfIn&sM;?gaaRzu69@vc*}vu$_Lq64eA~{_C13bjMaC+&DQ^!1`I3R<7AMhxvz4#wo~17u&e9?$Ou9KVC<-R2D`<D2^ZZZdh$z#(E5of$(2nOH~@=v5riCrU%ymPUwLa2Ie$|O+eY^xS*C$;Ut?PvT-Zc!84NuO=PhlIb3Gche9U|dj`zjx2}MC7nH{ev$RN}rqS0t@7(K6gNF7DTDM%;{?lW!=kzm>{`AQegYB++f><B-q7g27WTEhRY@t?BLzfH!hd;gE2z@@Pr-FB}_W9xbhZ>vx7xRtl2AgSUK+SU<wpbH*)A#*@-k`=2!5P{}_~J_%NU0l$irt&xME03x_bXe)+5xgv>2<1Xnnf5x5cDWhk}xh_H%F#lLt?IuOb)}!MTr|TCxT|kr+5w0hWaJn7BUK$){uuw51eJqiY%A&6L5S?_sXIdS;N(W32>Ebs?yzvkL&3o2``UYX(N7RmoWCtk0RU7Cobe)5JBn2r266K9*w>paj!H|#Nj)yjp&4MDwu@$zE8~SvC0yckjP(j_)a=nYQRgLYz*YQZIcq9waqhb5u(K5Xnb&0e49aaI&7DcP&^nUO}ZVDk0t)CmVJgXd!OjnHt2=)aTEKrG|?XR(q2;r4k&8>9~xeY8`sb=$+Hx|G%~<{9?0Yb16jdyuo~F)brtzHytqQn5YrgTS4)TQwD~$;_!p5HH9s4TdB-)F=^Z-)+*wNtkKtkSc334Cuxnf8j@a{%!Xb}l3+RF~SV;!Q6u9LAg@OD^s%TZ@LL5@j3&d>!AjGZFt~;A6R&7mw8WX<6XuA8}^nf^oCvt^+Su5q7a{nKt!hfk_H;teOAv0*j6EX#P^73?%R33LgqWs*xnxrG{GvuhG-3=$*5(5<~o&5bFqzoE5qn7Y4ue-PXmt99CSlo|W;=E2YtjhI#Vo9Zs%!Z|b<tZC$ca=_9ckCB5#=nBg;^)F^EfgS}nLLJ@(p_LHD$g>9+18RXH-SJ-o-GZfFllJxS|dV0iauZeRRn>%*Xd}ZwUNIO)VhJ~xWnE1cf09O54v5kISitIWY60qKhT_-Pq1|bv;6|d%v<)VX328g_kVnrF{SIGwy)JlY~2WUC^X~4e(syt80IDmK)j4`_CmLK$x4wBYUQ9Yxj`~nrC(34L3K>~V6HFI&`lQrY+r)Udi>NSs6|ao1MGWSH7a=htl^sU3|d!TIyi7Gi_y#}x705_D1N7Za!%&Bz5t)_BAuAKma=tlQJmbW0XV`u;Ir62ba;y_fWOBjYOO~GDJr4b`sE0iA3@nL0ryV~{Jchtea&XC_;gQcCGJ*E2M}7C#=?bD<8C0)V@1JT%zqtVq^FBSo^~eVEmrNtH#88~gV4*2+j>LosSNA%J}fK*1((Ec>6)ou;m!vh4!xy=S??_86L!da1_?S;k!6!x$i^<zN0b8I2Yg^)EArc**%~s=4!a#Ne>s7~wy|y#A5E$T(rm(SAd}&FzpIr1FkR23%hKb=)t~RuT?i@7C{EGeOU(xcEE1E&^x%pMbg`A*w<JfMXo<yV{H}soJRwv-ANl}4WqnzSkn}t9pM*w(6&WetNva6T%E2$li>iwwK^Sd|Hfr(M1@!)ro#H^OK~ZsBS;fZ3<2WkjTkv#v#I`6K%C~(<RSs*vq)MMI3|k;bVGek1C@C+a?1`@I1Fb9TU<+(Ps_IK+JRs`PF$SNVXz2kIFZC{1=%}8oSOg>WkgUyrrrc<4koZP+r~dH^#0GNB#PwP`H3|mP$Pf((=(t0MO)N2Z1Xz;hP#68NBgTjzh0M&B6(g-kA8;`x1YnXCz<#l<nwDLRnRZ)EBYM8#6OkG)%!6Q)CbxWzC8p03hA6$Q!FuBvbQ#WL<18r*DX>-GM_~h6A>m4@12S5N#jfPWwodf25g>-b#R)vTRE7*@)Diir>cpZY#FGK!Pya7Bo263Xtd29==2AE5euKGjMDdD<x_sCmh1F>J5JdK}xmy7`W1o!FS1)Us9~K|<G$7D!sN={p<nSEcE<_a}+-*cTXvu=rOmB(MjCpIUF}>S@nfoAq7)2jjL43!Mafxkei1;S0GO452nZ$EJxb+%~qkJK&KzNu5npugqUKN7aB=3c@6~te;^H7fCmBSYhbUjM`%wVgM?ZCoia2|@p0;K|?;h%gH6+54W4B2MXk1%=2aY42Zy$z0U%GB8&_wj4D5*UcQDFUh7Mu|pQIP?Jt807zCf{?U7cfrKa`ISD$K<A*#n8mF3?%9#O4I^>V$0>U8HHef>^uAwAo$P*570=WuIa@Zx=I%s%UN}me{2{xj2}%Z(i=3ep2THLjK$Tg!Klq8hibxbmNlx$<20#$GnMV*2yT&Qpbt+t|^G%(BepUu!^Fvx|+Y%FO85RPa%d1<ESG)$aaw#?ZT)ZoX6Vj1WQs0fuoyWiV@Vm*qjOzx5F?NwMpgl1m#Lnl%DkfkM+&*$d15u<uihXP<kiKRh4#MPnwdB+=kD&}VTcH0JIqzVy3e;P;tWR^kCTkRO5APEBD@+${04k&cEibvEn$h~XPX)zWUQDo2Jo`dE60@r5!5klVt;stR4)|bSjhhEnC+*%%*V99VUu{X#%34bQxY}TQ%SM#Hk4580e~po+l&)ilbkPAe$efc<fXAK<*%zFK_e271%(>0<-ekR8vrEB)1g+?2Gt@HzH&B?`Ny=fR5D({c=IH_9q?{)G2HgDKp?V%KX+Nc@aLEp4x`LKjkFU$^&IP+Q-y{{CF8D;bq+?gS%?A=~zp|-1>0Oc*I$DR-VJ*fhPmj-bh(ZT9^%0oL)wo@$!Y~d9(|!F<vv?~ldZJkXOMIbR`kYT%#+~s69SW7-y}IZoC_I$YG_;Y?AS)kA!VuY~j-TfnhB}%FCH}M^)*(@6{2kdIK`+SSAgwFH;Eqkk@cEf#_n{K?T)<eAQw0pg8j)(EPQod)n2*)I)$iWVoCD;~RGpZe111)Tw^xi(@w3&|`Nh)Aqmp3psWK<w!R@5a-gC)+$1P~{ptv<LJ|=!D`-qUVWTru!jR_>5Ni#signI{nPSmd(c%ND<7b_iKi@c)d7^^*1_O@LAZY|d7cZLIQcoXXACr2_EcmHcX#1mLuO&--!fC|pm<+45Oc<E9~-%2q(X!tuB6sjS3-pWCP=M|4LI87;;EZ1WO-p`Na(O&!l^9ki}A{%i>fx8d`WjcV)DUcz3*5*nAj;77;;oX<p;fMii?~e<hs|otcLLvQlq7MD3h5&4paTBE5e>mHeac#7cfSGba(#af@_PUukh%+KhTb3F!!Is#F0pq9pS~XdZb{EVxHPZNwWP_c0p!qE6CDpKDGEtTVNiF4J>P8O8xYHSLfanf8f5NFqRt6)h*T%agZ@|3J<keundug3ocAYMXv}X#bXL;W*EIPV6t>Pu5aH!gv^E~;Sp6I!0-BazDgJu>rsb^s0!MzV+O1U+^5+7%FR3%%8yaB71$oW90k;Nf_bU4nGfBtFx`w_4q&2I)LW{!uWRrE3|k1V&K0QVdZBpi)9{q10E@Qg_R-P=I*#~67e8Qwj44J>(FM#0Xz2V!K8nVTiV1JY07SPZxcu|$pizk;I_A*_&VNEo!I{-&wx^qMlQl?)M%SW8+xPzG~fZyw#S%FTUqjw&^z#{V8L8dV>Igx<3HVD-z4rJU@>7#bs+lr@qv1D7)W<a*)?E_#DnH=R%)WA>qktcW^@!LLFV9XVq~yoePrP6%oFN0>mIsUcfh+;o2Nr9~8pI}bdo*RQ(+CNw2eFuX8v8DVfJf24`$@HWtp68yB_*opu(4Po{@#JDEY6jJV6_6;)-p(yB8B1IpBqo&xk%nBy?wV_nARotvVtl4e{Jl(EwuJ1mGw&f)YDUl4i2|8=M6b!?FFpBKmZBvcjhsQ4(^zyd_fFE3wgZD*VOVrK9DC$T$-Hnp)i_nPiHTql&40eak8F1K=X6kFZ`BR>yr5X%!Oi$;tZIlnkQFkvI_q*pHp{bY@R?NwN$PKW7uN8hs)d8w7<$a&zB6V?)kNXM#rOoW^)0OsugtYI6od_#XCNG)*aFQFFhgf%ss)MbNMo5vId!kTyO~9n6^}>}X6dj0}BfQQiMktM)hFRIL+b*X>W3-k*4*A&PY%LB}yd!5e!wj0;2PQ`8ZlFL^0*ZrkE^KQW1GIqye6lKpYxlJ{MEPY&;NPr!@RQ%kx7Ym;T9^5>1+dzOu&Q=AHj^KP@9U`8?(rf!7y9XfzfpYXpI-gRC+_rJ`oQ0z;Euk&3}AwqxG3gS?8iJ>r_s4`l86S$R<Wp<-~j<ejyy6i#I_|yppjQww$rraEC3%J3l53Hpg+^-82{)sjA&$~Y&4mS3yv2Ho)b(H);o-m5m@k$U;)ow&ACNBa=GLowKAT9247<jd7EfdZq6q{M$!8nqorcC>%$QaAsn?Jc3<#=DcngD(c#!su!tk@;xLJ4Pl!lB8Ca>wwG$~6u{k~8*!;pMi3vt))-aR3RiI`|z;FRM5RzLoZOC3)d1q(=kSfSRS`arce?;k$i9yAb1lM;yy|T|=HMu!8vko2#5pD4XCf|wY*#Ane(m3{(X33%u%<RIl;KAO@VjEcC{XTutR(64ZaXlVulC`3>0O>vpm?U#z5z)pI(pYs6j>TyzK8=>4^RXzam~_a3iYMqU(usnzcxRM;Bcg(q73>tW5Yi0*IQL6-_eQy7j(`ImRlg-9(qI`t$u89S`o3f}`1&DDtlbei<}Mzy%^48z*yC!UfOWQz$sZnAVOo8<Z5thRxC(7g9_O)Z{%cr@Qr=j)b9g6KU|Wmt(BU>Y>x+A~UYr=DM%hXak;f*T#-~t&a3>Qq>>>fd&DZRRoghD=`Mg*4tp6b-{)|7&iViQB7xYZ3%roHx5*}un7sDsv+(lxDvS9O%%}|wf8cZ$EMl7rJp~=H?(+)|GGNZ%b<sN7Vm;SBdT|o`JcN1Gh9I16A1YYN0_VGmDGD18XkOFxuNf-EGNs&Ly!vxF+ms(s1A$3+5hcMG_z;HNioKX?O#Qb?kVz$QDMkxm7fYq7XYH75`fS?3vFg<QJkp!Y4<kX(+frNTJ^h9$kguv4`+4+mAdLrz98}6_DNJThOZ8fAyRk}0bTyF@B&0}`*m~WEZ(XOtVh|l@6Xf$sGs$3mDM$k-(s0{${(baG?F@$0WZg9#*LStaxurK~wNqa#58^kM0W+V{L_KopxWBl8;2=2Or@9y5TQ&LNkhzOrrsu|?!SL)5T1FZue1k_{ENa@}YLI?jvrclDzky%3je>&sGope(8UTpdN{_X3JEdAM6PAK2~XO!*yv?Wu2p06u(!fo2L-F);-*e<$1?(glFQqFBDABXHiIpur(B9uNgoRI4C-`&3${dGn<Zug*J9loLHVS<o9kF)>va}QFVu4~tiNMeFMhfd#ofArBvMhWA;=lo{N>ake0Zmpz^s30JYw2`)vwh;%?Kr}W!SIux<TOXkjy@)7D7*9BDv(`m@HN@mxs~;d8(C0ahaxz^nFUaE4Vd4sV+jV7{_1U1<*j)w!^7(*3RI5A<GE@bjtQsYp&n-!F=dwp%-daQW2YXFw4N4{w#{9wQCK8zB?HH7yKp;?tY961|zoi<@SEsJJ+FeUFRXx*9(Dn4roBQ;s>Pc3u!OD_}R@+u~bWq}U?Nx2G&wE{}ZSpv0jMY+YV%9#USV^xRlWGF;s63M?^@_wFdy?5q%w$x?m4QIK45RKwKZymOlUPRmjK+Y~h$}Y4Jc0lL!s;~tjh=-<Du}fz2xiLfRojV9vKF%k%lc-yos10F5!Sb)!&<v;a?+xkNQ}9J8xo_MRF~59wzFEhwW9f~rTBc;l<yE|ziO0SiHi2d27}z|)SUb};@>5{s@B`WoDq7TJgNlfLvjyL#6fwMW2!)0ZU555PQ{jFGMbDwQPadT9qUjnt1PNzE#j8nhAdd<KVq9L79UHNAavU-szv?S?hls4TtQqt9?fc0tJJ6Z#CToToUY5M%v7<gq)KhY#@4o%UCQOc8@fbmMeHix>~r3(H+9mONhP9TEF2R|ha}U>wKvNfM=eOmhB`p15DF!fQFX8^P_>>aN+%_XRNYNV^hvAYPb?^!Ov`jgRC7uDd^#>6mrD(C30<Pg<-%N&e1tN)piFC(lL%?eT{SrE>y=Ze&3z!Emf;9V9;lVoM$V`-RVL$luS};h_E^+BB0`#8R*h;MT+K8K5C)w~9};j2{epNxTH6jTavK#?8OT<UWeo({kgDh7gR{&Tw-lOR>$1jZ%~FQVO)<EHE*Hj;$V!t`TheV)HTYb$t-}V6T{9f4`9>QTqSjtNoBiAppD><GHs*d38Ydu0((RmtgY~qhPu$;C6IRW~{+*OGk1X-7cHO6QsvCrK5-XE1p`6f&U$gMI?f21jC1H<PZ7lh*WNMW($)2$zKZX;BvE9ToHluS{>6J7^N5v_DEvwcVTyEDWsrnf)RSVLH6%r*x8{t#wEx+T#jnChIY$kRmzyC`5i5!5XOJFS{^7h}>ej3656J1ScH?*JqAVBzf|GWAyI9o_U--fUMT`r|^y;}JGmSf#e5lIkXh%Q7OqA21J*?#-c7kY<gBSl53$q1M3eEF`Ky_O8KvRgAq^Ra2oFq>TrCPTttGORIX%)(;W2yQ|J4LCMvj(t2^LDgX40)&Z&^5KIDii(K|2on2&;>r0s)`SW?5LQiMO#QWld3sMY?!lhzBzGHIn-)X%6eo$2VD5A9xk?~(6G_{~=11ucQg{F8Ch9e;?>s^}m*E(&s~06IV#6I3<BSwUViQtCt2U&FvPd?1vf(foT-3=1l<G!hkyb<05Fu(MQI*jqe|k<%S3}eaj431{bfu(D#e@!qyr{J&o+y($iAj@HO;ED$$(PdJ)fNhITr0);z<^BC#dejHD2&(@25df2b!r*hs!K}aRGT_gV>cBJo0{S6YG0lPcTqrg?!shHDlyXXTl+cPcBVJIqpYZYJa8MLdVRRa#f1zR85ztnbp&08B}TSAJUZ;z@m+iRcDnrzfAD8-e2_YWt^s{|j`|OhMR7iUj<z1{f)!FXy+<AO4;|U45t~Z!zcg`<!3Btpq;{%@4K0RCZL&j;C@U0-{^Z-2($O~`%cha(b5Gs-#fH>P38Rb8c|VTO(aG=IBb4tR(4RWTQN#G`Zipk+M9<lqCG&iS@SR5aa{FISI=iPYg;etUPYeD}cgpx=jNO#NLIoiS{V9arb0d`<BSXkh`tOr4^7B6_fq}w7MuxlafHUk7g7FwuP`Vm@93^6LF2cCjboJo_W`9-@_b<}a<81erG&0Tb)jA6xY(zsSWGPkB*;eT=xahdxAR}WJLxtfI3KTRGCN>-vs<ncs)T&{r5CH_lgR26108%4b#KqQ9DT}0Q-AihaotiH(%ZcG!4Fn1vP$!`&1`QZsv?-nDqN@q#wo^$xMv&(wsxf*$zf_(-?+4-JkiY7FItcf@p7U+x9l^c)3_BIdZ^}+XevTh49pU?i-ec4w3_X0+PYB_A)Vb?dF_cip={6FHyoF7;@L-%VK0EV^+>z_;8In(*$J!9O_tV?odF)U_xKGX*WkdS0W&3kD<@R&h44;S7F{xbWbUw$0FLG@E=+WOP_rn<@?e}7HoYK3~)Or6+p4*R~A4irkN=T>wNBG{~(c%u@<-=|24&zV%`5b#r$}C+v%N@Z+ugkko(up97upx>nGDvWkh%AUSOw8JJ<_&j^0vgf7119gSfk2yxZ7wtsZ0ci`Fr6Bl6dE>>3=_>Afk~rGP<#cQ5*5u8{u2Hwe7<xO&s1Ro)-1H-!{d(CK#Q$18H@&<tkHEAZR%^0M@7oG2+qUOz5Xv#Tm4uJ2ZIX`jH1r*Rne)|VHy5^)OgBB;^{D&13E}V526RK2MizrPCx-0*?{*2C4tDtYQWrZHu&h#HA}4)44Zm(r!%L>LKv|c*g&KK;5~!ZcuuWqv63RH1`U{7gJKA%9}U~B5VZ}PzUYX~_}s?i%v$0$Sj*5V9=lf4n7|bmC}5cQ5P+sZN5hZ7F(_0}p@Iq#5gW-c0fgFA)sQ?G3C#twP9^G-k$gUsC*#S~Nr#U_ZE$Qvd{&Z>9(seY-(yLe{pX7szISGCZ6AFry@K?pQQ98dhF(b(P=5L((01n*pVHWxoE@uYY2v`rrN>E|X~j)KDZ%-%Wo=oDPsVPJ86!X>b=^5?<p8Obv5pjp@+zm=1R~AG;9_@Q&u$!TBjP{Gs4*XlLYruj0vMoeX!nC<VgUhY9Ko`e50q#x4OIn?3P+{`vmF%;(ROH5B8Vy;3yMGpKCTReU<2o}a5PJg>*E1gkuMk!OXG57CQO)ML51_7@=?iH7(O(|1(>VSA;HDEz_}_=KtTry&9W=lSf7qXy<fBO6h!!NkPrcc4i66whX-R>n$HJD!$$)FEESCe7B*Nin71w$hN981kfG7w(0Co32(B|{M}-49J{lcLHyH3(JQsz}ZvP1$CWD~>-@^tB4=xD{bXgwl0P%3HO(j!Vm<b9U%*EnVn2_OoG~S1gtKwquz+4*(6Dp)zSEd4n3lJiT3J(<yP<-5!Egeh-<<r3dS(ghg9Uz;F(qUbfiUljf$ygT5)B|(5HZ(XN4hx0K#&SWF*9Jq#VR=+8m=BI+W6@Co!en@0C=fs!*Dfo{u{hubl=q%nDj?1kmCGg)xd;RvSO*<o3W}(8n20DSq=?;nL@cDktT=Y=W1#yrI|KghvK0BN7~O%Z`{4kD=PrkQN5Fk<zqs5O!+4C}H}W4hzLq^-g!cooyFoZPdZ#$m%tDlq%!lHRlEI+H?5pB$AKZBWIpuTjZ~1ze-%7aNH1^y0?fxR273J9bAOA@#6x~R5M@_r)l)W_iMttR@!2F2E7<W2r60hf1+KjN!b?KDy@lXis#IjAPXQ|VCr|O4_MvF{#?DyhyE<=M6eZDkf{cOzzA`39!J(usZy&rsV{#z*FWH81kcPm=9Q}^$XfNU6<z&xXT{;rLNddv4y^U0S3<jL-D2)s#~Hh;qjor<CcJa5(_u^Y-)RbX}}fV+JI8V-e%!EvC)VIz<T=_qOq1gaAnyIpjf37b?6wQ7}SHyq8yk*@187A^03bY$9FxX(RV#i{ZBv%o@bW+TBi6QXXi4LZ3^+DMDEmLebqw;Gm^42$N&F~Ky!0c-paQYef<>Go!jKKJp#*WaF`?*FljyK+Px^!@9(^BaamA`!Q<Yig!Wq}DY=4Y8P&(>s?uvE7r@&%5X?RS=u_WYL?oCTd@VKE<ZipOb(<t*IH^<kPwWc_b%sRqO^JH16J{g|2!qZx}6~U6>|a)Y{_q?gz$SMeSFt#n}>U)+VX72o+PK>q^?KReSHYgOrR@RbI7q98UBoY1N0pMP&i{tjF=>Tsm8^JGE`+{IcIC{mjQEU)#wn16_0nqx;F*uH9_=k#>u4-`prYTC*WIA3rH)GeapC#`liH+O`ZQn(lBmMKZ|jQ{%z*U&cruFa=MrtSak4a=Sw(`*rtY_kIAO!v>ebSxyDo>fwS5BFrYTm`wxmp-Hjbqpe2M9B#~56qNcX+t@|asU5Y>%I<U;^bXs)TdPE|kFJypV<yzvLa6a4<>RnTQp$%bvJHbo!J^7A)VhmdFEowA2`!7%W>r=fdTY{TQ+YKumP>f(?VMC<+rz1~Z%t~I1#6H}a|1;!Z4W7Tjas)3Ft)|SkK>z~v{^bYi$tv?j)l)LiCT~eN7`CRCaPLMc><%{Xk1gRmUK-JByG^ZSQOY@)v9{x#Ir2p!uT4TGz$+u3`eRAWw%L1B6;@8ELA7V*(!-rnkZ|n>NyT45^;{Bi9T_4;wTP><66c^lT=N<N+jL~C(Ac-ZTF<9Syc^7(nyj`tn^0(xt>ZClco(3)ncKvp;_#tLx{vHF<lsr%}7&~3E52hP$E_pS_Ub1m0=t+s$HoKF}L|uk~Y%RkS5|1t4It|zDOP#8Lmm97?h|>I*RKgbp-6#8dG)EWldwZHVbPUci9fs7IR@R&u=<k%jc&s@|@ILexwva`aXX)T@N$L=-m!qob$n^G&Xzeo`@Xbzl8I~!qGr}k0>T0ln<KXeLsnRKVQR%=cj-X#s}dgo_->5D=Q^@-0s>+<626(aGUBjd)3g@ta`a{?&G?U*vlBDblG%zhg23a00$hv>hvFlKV8c?HAryC5dFsari>4x<iNhC(WSr1GCG&t?@^D@8Fy@#Fgku-HEhoJ8?A$mIFGOmg|HTS%`V%Y{&UyC7H-q$9P(U#EI%aF?0rGIcNKE76sQ!~_%#y&0001!PyiSpCKCzd@n|@lW>J{w1LQ%-lgkf9^k69>Pca$9LXI$?z`y_$00<HQ`V<;Wz>Wnb$eJ`Eof024Q_j=pI;}I<QW#Xxqs%d%tV{(x&iKc5mpZ#kx+C2(lux1|Q8^IR$_Jf4-GP+|7utck5MW(uhc2xc57B}%p1L(w)6UvVGC{p7(#&r!(Q@@4zXK>X#6n?)qz&h9QjLl*6Y)2qU)umNQPHtLq*gOX7w4vhWWzn8lkN%PSZZJ0XSN_dhFxNef;)l+rlAE7qws6cvA_}DBq04TgyFJD1N0<(HF|Co<2RGE^$tz{CkX1j2MTS?rET5%ikU)_=<$OPL6wj4DcbsPp)W%81<dD}9muMoMYuoa*ha755O%JLI}lQKwvX)z;!y(I<hJ8v5fD8$Q`B>1TdV(Xc?oiHyoNCwm2!z|Pqoo&1o*Fgqco#|_i*sa7=RR%d*mZ0q3Lu*DW1&*2UoCF1+L*jQYUQd+FlqYj-TCshL9b<!h5KJduG(^JRG}SOGP^64oUz~iwb-<6-!hYgfnGK*b1VE5KFe#p3Py9+8Q#aT>#a_*xUhA#_r)cSPswK_r3s^VGi8k>>6TkhBT>_2mU;;XPkTUl@Q&@KMbNfV}#p4P|3FGf?Kou9dL89EpJ~d3w=d*?z8C5S_rOC2qAY{x*I!i;WX1RZ?1xL30}KnF9iP=@p;n?G5@%O6@%b4Jt1$0IfO=pxtNH{8+RB3?wO_@Tp8QbFCC51ST6aRVNhT0c&7bAVk2ZZzqUGcR0rJ!2-l$2G4KJToPnMq4Rq*jfUZ9ClW``R0@tpkw1JBS9S9lkD_z*rwv%*QUTfqpk%o)<7{qU&l6`bCQKO*Nv*W(Xum{|xo=u5D-@P4Y<oh~sP-c<DNwa$_ujj&~Hui=QKdNIdXeflUBaz*Y1oTJEqog!R@e|Q<UI90Cx7~o7)TUS{DwS`K>??rfxCOd6=pQCHX|V>|>di#%uPp|d&K;@(=gGrNsNTXLVo5lBF!D+?B&2mIXnUs{nmNk|0TUSmu`gUj0qZixVF{Fr)goPVr6d7EYXFSfRv>}xN=~jG*xkvSfHtcQhEN@=ndG4bF7-E|g;dlZN1@VA)|*G?4|~tLw;OT-ld@VdvGS+BFUhBSQmK#)mLbC?%Vs+`a*ps~drREbMN4&yxrB|fT*Ee$IwBAA8wH7ebjvs&(k*NHF$`H?zOtORTyOf0AxmE%vzjE!;`tQQP!(J=+oiuHLYGK`ZvRg?0dV3uUA54D_j^NQnU!N~y9qV(Ev6JpH|VkiG77NslzL23)D!w`4c`=l+&cm9cW&R0K8w=@i-6M9or1xk;3gaNS67^o52w0B2_SbzGmE)kfcFO=T?6KyHZ1=+^Gr3KN`{;ZN|SJG$SR6OUmX%3HZz*QLA2760`HE*^qiA3>OivT(H_cxxz;8Zf5udO7D?OeZ><QU<p68O*K1g18q+5ewS#j5hM?&v2-e82*e;M(Ag8?tAL@J*4Tnd=s0i0*01~p>d)5D1$A-_$*<)#9l`3B*fJ?GB2nKzYftl$up>Z=#dYZB*o+ise=C7t!WVHP>RnNZ}KWKz(I7Mx9#4G@9G8vL+!KGR;uIyDH35rC#&FU?=AgiDh3M3c9Q!HPiDMJO~tkW+=*lPb*F45VqiM(M8#+^^wE#@}n`+iG_$9n=lda8wQEvSJ~Gd`GP-%CAGaP&arb6&xc%HFmiODfyO?4Tu;LSRcuSU%I(ctq1!i`^x~kBQ0AGatE%P9tNMkdk_{s-#+}pT-R}RbQ=4s_4w5OoJ3VkZR&!{n$ThIe|d6oB7e@vk`1N)aP4mY<}b1vb7^-g2s;C=njDkFxPok1v*fa5GRUE_L#W$R4++Qm3B()c0I)FxsA-MDKa*z1o|Ajd2VeOYYLH_o-R$}2Dq(>ZY6#6JNqzb^nc)Zp{#ibd`gV=FkYA4J~iM;6-Pgfg?5Zv-aEEQh-<Bp_=gi%VT1{G(b}LzGWw^m>hA|zb5iezU<fiNfS-Ae$Q5@#_#Q<IFb`P~eAiPHo&)DXN`C$iXhcrixVPuAznHM=u7|KDAc~TyAZa6hu$0U^4fIPCu!ttY4zfC}cG5m7SP<DC6W8mKYFUg&kw#UtrH($M&B%tq(CBj{CNQOumtH{3j_xo`RND8z|5C}7rA0<V?pg>anF8mvJ(TzJkdD^36%Q9rP#W*N+o~Y2G?9%yJX4G)5>K>1Ja)f?KtcYvUJ-*qeE1jPkvW(|`njSmBpwy9oEgmBV?lc)JpwF*=!FqQbm8Pv$DHh$Z4X#S>Fk}pI^c39TVs93ax-7>XXOWB)c2TQ-gtHm<9zat!J+;&+qxq!3Ndr;SkfdThqMruZs|r9o-1B>06&z>!g$h2v~c_<Rd(9KFL`i;gD<z<CmvV_3#MO@tnaa-1#zuR82$7M*+pA(e_k_j8004)HsHxnKDWc&ZQl3(LOi_{g_}ga10zKI(;|K9+c6E|vXK%?Qa?jvff#ZjhI)oa-BYqp^;(Mb2^FwEd`rFaxWMeYHp8<jOgGxZ8Q+nZu-n*GaeF?i7wB)nA|Vsrf31qVWu07MFlMAAlAmkQ;X;!KW2(KsPzZ2wc*D)OT1fDd#-lN7GklIQBqp1@>Eep{b>Q^aFDz9<sCVe5PGOaZOdC`6ZPe5U$W>_WkFR2NmBX84Lp`+jzd+>9ftyw_H=??(vweSYwdml=$38544(d9S19uDmpjciM*DOEWc#o@D?*@k;&Dgvq<g0%Nd9)~IJ4ed~d84E#7S$0~*W<G&$Z!%HrfMFa#PCfUY(`pudZF%*BXzm>vP>uu?f_e-qa*7YcFYR^L^-Pzw4986nkxo7Y$bsV?sD5bqEG^U#Srrg5<=R}FqlMQSl<(ZdsQ*3wW<3e=|<F%aB}0lOf9?gH1*Q6AK^o;hU<P0anqLv7I_ajz<tUzve-e&J4cFrC}O3;2Q@$gd@q`A${e*6cv<1B;H@;=Mz&D-XS3e$QFxbh@9u$VgneH^@fjcD92Bn;4*hP)u~o(oDNy`hC~6eOUS$IAh~1d#QAmEn^>SNy&z|yqLfB(6RI!dVriGa*D>`l|fsNM9<;<dg6IGzEDT{E4WEyOnXtNMvu*F79xR{%X&4g@j36OcvOL56lz#-bFUFQ`M(vjtK?3D9U;ret3Uz#-IBnuqSdd<YZu^Ibg0bGBcWaPpu^1X-j2PB*d(4pX$lheWzbWgmeE(Bu)2z|j47;6{1Tn=aIMm=&MNftp!=B=y!MUdf+IbVcVVOFq9uNXW@sHfLz!91hG@Wy9oInA<jHX3CdkqW}UG3a-!ZduHF1)o<SCC|6|OdwZmVPx=WiduV%0c<IX<Q!95`$lRf(}H2|a**(A1q6@m-5TYBtu04aJZj{CDJy)al2}2+kFH}zAj6OHXEfQfIg}=!iPbwHD^DMgs-cKi>s8XyEC-w|wc3D@-x}#uB<tUkK?C-lMWpzWu$)=+rR>OtEwgS!JCMoW$seBgI9yRou1vmM@LxGwpRBx*nHpcmZVr?505Apwq_FMKu_b_gd49J_>{Je<tOX6NJt0v;2(NPm(nT=xd9ZrZ)>?%@y~hHg!;^1;Xf0d!RD^B7pMO-S#7Atu9aOsr%7e37t06G%|MFj4>f2)SFs0o1Ryk;-tprGC8(}nB7(!mBUO4otCx!A~qZ{)C)uKL!sI>p+Lm|2Bn_uJQY~Rf`4MXTKxM`G1wp$h(>``R`z$jDNV`u%9>ys}R%D1tc6y6kez4pp&=LgLe9on_SY5y?jut%m=37(6+#U<(I<r@<5^T7zZ1I+MY5N}CEis&mZ<m@eKVShWn$uWV|_9byQND+cp@)ISj)j(D*+CurH&ACe?g*@8=z?Ew*li6V;*?cq0g1PCRI_IX`X9CGt%|i(1P#MUVngiHG5jK+OMdI}ZqFCf#9ko~uXL`IMB^YZJj9o6PCZdi{K2xs8b3C0p6~JzG<3}_Fu=;SNh<3!(<#{JW+98I-a(>#V>5p&?{HRR?V_jpbqy5`?B~7Z?M%Uf1lT7j%#nh$~B!G~@H;S(*?^~lZ?pybCwXs1Ob?w$Qg!cZfn=?oks?)-V{75@(C7!EET-7!?*m&y1kTu9U2C=DFlaSSu#gh}0q?@cxAiR#-qcOw4Pn3c69W-49xz%vit%j2>dqpU~nk7@*{%Nlw>hLeXUEElRv8Q9kgYKB`%?mOB7yul>LnY7b@PcQBz3A<H0*JN`m}jN5I5y;dC~;e(l1QgpjxSdzad$3~^^(3*IAHM~CUw|L4OkV<JV*jSZkr;6zBG(1_1~{8rHuVDzO;^umZ_zQ;I4t8a!V@`+ws{yRh)YsRv9z6%InPDS2&iH)zRE21sQ$uY=hAerYMSr3+)J_E2*IR_XzWG*hrewAtnBnV=rEat{!L8n8g|5iLolonT)yi%dmqYLf8~RD@2SP5)Qrr*+7q!yV2hf+MG}-*hoZw2&7N`SR7#>`qciy#4}3GGmxXG>cs=s?@y}|h%dj-;e%|B*CZRBmdI7TaN}NL)q!4x1o&9AkN2MLnG2V|pyPG7l;zU7GhwCaEhcAXD&Zy!|26jMT^m5qAGv65!OuBhXKmhYQR<?Sz@qlG@{uoShIrusfF<#!kd7FmgFZ!yp+Mw5=R%MXSrrB2e9E*gTn94?<u3y@v!~Dru+rJghBltw6U%r`v9D^UgLg8GaZzi~54zfX)&Q(x1dQ1$Wweqj9vY`|Vhqq?w=X~V<08EZ2xaNXrKb;S{*5Thh3|N33H=fkbjlZ`N2xa@>tst5&|3IS8FS3y*>WRa2=-*UQ)5LPhu_ZxHIPP&RFX1#Ijqx<;--yl0i{a!kd*84S^Nw<I>#x3KrD2ym>y6DWrF>+6lBAO?Am+{wF8gzSckLhf4UO8@E+W(m?<Ut?h?==dF)m|o(3Q<6{rtMRa)d=zG>JZPscpGA}{dp<|G9w1*7vPBnHO0w}sIfWx?{#Xo1EJ1A)H16ao&ziap`@^hG{TbA`7ufFu`rq{RZcu6n4L9QwD3a+|2dYN?;}MX*S+UOsV<ISGV35`@Xs%kAq{GB<-?U~5|Nka~G>WW8MS&jp6CB)pfX^D-EKUsx|Xrc1mmqvD&8R8${q!7olYBA|tA((~bD?;$g{Rq15>K$wX834dH#m&29tTxnIX&>!x$lYHd1??fY+@G>VDJ*=E|X+ecgCpYzMSc2R%Kos83ejTqP);x4$7Z3UUp6SDlJ{mc}-y<vh{o=BfxpNp4>Z0WB?A2`N7I*sd0pTq3ae+>`Jx;ju&1JCJTI4v0?q9@4`*A65?A+Sr+Ij~nBECd^K!uh?1Yt`Jh~{o{*Nz!si%Pq1nY^rKf$?gjuP6kK4yVbLBeS2qbvZ#VA*lDiDtDH(pH_T}?K|59eVQ1mSqNy9>Usf4RWt2xT0!>Ydja*(9hf)WWSqJil2Zti4$EnG1kaGxdw4C=sSq^E{O5f+yIny-$4l&`0uM7pj^s%@0@1ZZN+Kt{)JjBNp6aOJZR1=6;0!(5{}dSI>WUfcF;^QVgWCVhO%^31-Xyjfhg4>D^}so2ssRsedj?)Fhb3;oefjGZ<>tWFJQh!>GdmY`oCl^FWK!G?$9(rx97OpivCcNvCF-pWBIa&9R7FukNOcI#>Pc69in^9bdMxWCCwQLlF|ce4g<BF+mKVM0PmoQf#ZGxLYw9fjL&L2ory`D@_U0RUueEt?x?rQ>As!$FRV|0Qo-4<1M26=kDXaW)WQ7)Q#T^viFyD918?xMyy@()2748(uDRKC<vON294V(-??=Et~wgiqWg7PaW6JhXMVLsY{qA`ha>X}ji9x&bzQ1O^du^-~`E*w*c6(@msNoZu-_hL3nD^KFNa>Ja=YQaz-zpzV->JdpJR0O^BM#ntIC=VWWFxj=I_yBFLaHC*z(F#a5gwtYlkrM{k!z8lcf_V@_IHj|epGLsJB8KqAD}K;pZo_5yGIE96SlYJIIk8>sT?K`;vV-(&cdVOhp8tuQn!uNEC{rM>BSFkXL0lH;Bz&Jc&#4wy<`PV4iEG0gz-TV=928z6_W_aqQHt2m4@02x9wuV|9W>!`8P&^-GD6DkbzEQZh+={Q`H&fCi@ixobj)Zk`t|refw?jom1m*~7qB3f?_N*GVp5{juTe|CD1h3iu}OnQ8N8W3C^c>;>An!o=#z^z?5S-iZ)1*D-56SZv><w9d3BZgWAA6k&#a;uVJ-|V3|I;{SI7>Z&Ewn%gur0HtU|g~io+POS><BIJsHJqg(K}dbI5Uw$CfpXQDn|YPY4lHGhe;RYUJQw7j-eT^=3@3)-ih*M*?B?puc>R3^v0jvOTby*BVe{5hR@};7<XYL)T<d55O__w?4JeJzWd}Z1)4@b%ORJ($plQLr}Y2C685^pbz|gWZ4q2;eF1Ljt8RGRE_;ybY-Nk3hoC$LTZbSr<;!GiGbx)lgFE16QbiARQX38KsPZRgBk<<;_&z{-g|i=`vjTYh%yvFZM6rUqyUc<xWw59%vP)5zigfn)>Lh~ICpX#ni6mTa|j#{u3T4Ivopqkwd66=dy_1txqFn!)i6XA&^Q}<UNKH~K?5Vfmp&#^f<<zwD}C>!L3u6lrRE^jpV_u8t@g+*aI{zB$Cb~`F)B+-BHZSFXWXf{8FzqDi%?LN&g_*pw3=`g;YdeNDcr>}!Ji=|45>mva`X`Wc=Z%h?y^a?pnii|KZGT{FR5I)vI9FZ!qooiS++dLAn9QOaMDhbkaeQ_%-a^LcRFAb5J&jt764WTsCqtj_0(~{0dn|@4)6{K)kR_uLbr@zMpRGi&Tix@Ero4M3s%+yoq+1Sy5|2p3Ig!D5|H;bNQxL7Z37}=Td*{*J_Dq06N}!y49N_P2O!N9Dp`?tB`}g_!lp=EorF_j$L?u)ZHWX(F{v{8?edqrnSMU~_a2@HMrg2i;OueLTKqr*GJcbanU7uyNhJt0PcXkcz^s@_1m2hZJElv`Ayu~h_Lu9>U|xB7fgrGIWxLRbcVH<J{`OxAqfxmQ*^h~B&el7a{VK|Fm7jf7t|RqEci@A{A!1V-`kL9u0ERy683-E&m~<(T@B6{lQ`sFrcsUeb(FlZUN(IHL+Z%)QXz!l9@(BiUwWdf00DvVlzXJ(x=qri6H?pxfhw=^qWASO__=u~XKS_0~=TA*(#ehuc;;H?&dr)SN_0574ntQp&IEp4h|9=zl`FSu*i@3KSv0FE<X$4~PzyvT&K}0qq=E9)x<VHOonje68Hii<QJp%pA=#=TA%rh?FO(d`Yk7e=FC>l>qdWBj<n)w1%4}zKlQIYMeWe`ZIwo;4a7CPPmi<6?$ltxO5i}jSS+uCY8PC3a@1CZs`-tx}ga<i*ql7N9CCiFHYj~2IbP=84h{ou`_Jbw4?x+E5cd<6sn-|~k%z}p35A2$XwL4kcNjw0EVb|~IYOvs0s3|^npe$%*Ca9g#0GoyTUn<en06K><rxSr^p3SD!bOznrD`tvOY`m>Z)#h>Aux`_0ujb+{eAafnhukhl_?x|q58XU|WLH)`H=W;7rFt8nZeQ>kQIzEbQ1J>Kw`jmp_6<eP6CfWahKdUq=D7v;YT8?7<Oy6=kwT8tmhAI7{61LI`I7Os9&{Sd(WN&<&DH|l1Ju}7?B<qltY8$@`u$d9rLn#~gGu=9}2m?$MR%p@_2C}MLBl6t8gSwO4zsi@vO@drlPF+6=`Y-g8r{AqxJ+kWfX)r;v-#xhk6dF20<rPntD{DH=yhFDa_Sgyv9iNVWqLaIG!`R~P?CiE%4({3h@vXnQ@2r5X$lVJ?;;8k$S#Ck-mwhIH!DY@4VNy(?#KwCdi1&D$ZG4bj?T5Rx6cINcCcqT}#U8n(bcifcN*@d*(rZco;1C^ZXf?cS<Ps;j#=$!qHO1q=b|T_TiSZKU9pA~Pyo^#o#=fI-iIuyUoy$Q8hHO)dM|}4UYqBUbZm1F#osvxWK%jj?mGOm^+y2^4vr=0o4r~|$AK{cD2+*xoB(}9y+zj6X^;&}IheTDSQ`*$X;o<xQ<1?t1$@nMmjge{UOL78|3F!HhPN|W`sDhh|3--}8o~*S6Mw=3GG%V#keT}{*H8h1=!?k<UzbEpn^QC~Va<Fdo7)TA}Lml~?iyFis>F>h4p~DrXl<KD4btO`2>S;I+1%urTVz}nXBf3qJX7z~SjZk<#NqfQTlJG63TqxbAZp?*)S{e4iEo}vHfkh<uz^ZU{kqnLE81b%^a^NjQE(~A#8YK&W)vPs?BeeLoSlFd3kq6V+o(Q+f5F8dEeUu8ti#;dYQ{0`=i5caQP4ifg)v*JAO+x>6!vqYORXz~$Sn}r?idXGwmY<G$fw|;~o|-nf!!~~ajXR^E)|gWb4<eC)(2NDk*&Lt>Ri%hCP$MY&8PW|ozVhH%@K{P&%(7SX_&3s|2^eoU&LgIPbUrHQ<&C<PTU4NtZOX(VUmOjQ`)q5WlK}+>tt`1T0icf2V=oE2(FB(<Dhj{cbL7o4+bFDWkiKAlhnwkQVmB%)=#(fXp~eOkAEHQlaEqw>$B%%!k|yNsra;Ee!1y50_M1CU9!-C<<X9T19=Soaz$3FONRfm>S1w_Ks~#RDMJ?hX+@e+hJ*Jvj3tA&Xnbn1|CFtZLd|p_l8)#EhJJZ;Z>mn<F!PY}bl_i;lpv-2;eKJ9HbeL5!I@BuTeFFQBRfNorkcrEKV@T`tBQ`7(>>6b_&wz&esLNg5IkWM@(^u&Yc%HVHujb!tIA8_iO|Y?ShOmK(iYg-3dUKi9CKtnfvUA;tdIdsugmMI-6RL(7M78^8Hdf405aj}mNIxw%7^M8i-axP{$Ne4r{T@jxPYSt+Px8cr`}z(hfO*&6&BXn}p1H82y8PFy7ofaf>NMh(BIPp?%6?AEldc8B(nmB$c1h*WSm-hESv;Z6e8)m=+^&;MNHJmaf5Dsc24F~3>&_rAF+>nkxO%hD&)mGZ#Mpcl9n$mLi6$t}0noy9pFQWKdplBU?Rv39DF2~dPReX=5b0c;H9^CdATZ>x89Ehv!mi<u?kh~$=%}BtWv_10t}w+4#Ywv-a`Q1>r&QF)-VN>q*jw|`4g!-*N<_Rg;WG64`;tbCBFCJM8uV<|d;oT~3R{clU;RtRXsXpPXP@@t>cO_YtRq;ga~iu+c1*!Z#9$hoN6bgT3SULu9#D`Au7=;YUY~#)`vlt@bns1QCP9!An95AGVuaL~o>izO@}M}&eJ#N}E}OzwmWsMfe!`q^Zbi_<`}r$BS;i-(P*wFQTVvT(MpNr!4BPx>^_sXcc8Vp#*K(`K{kZ66+Q!0%JR}0rQ(f&>!+y`QtR8BLbSG{0cm;`ken`bqhjdJa00kpKNdSf3OmU*0x-!2D80{c47rpSsA6OR!^$6<P-a}B$w>Ozo312rZK`)`yb?KlG<_5YNAy6kG)ufzBW-hhU_|RljURT&OFeCDPi=1zZ(Qc$jLL0VKzD}6T43*xRI*+<actD=0;&Ys~U2EwSFyf(q)SYZAl$kX!D$q`k{h%+S;+NZ<eDrAZD2)UghWeJ1mwixfAZr_Y)iwhWR4N(brK=EDYky}SA+2FXO!TD%P>hnUglu!(k!exy>D<z8&6REiQxglx`}005G$k>I79G=&H$LrJ0Z>Fp%eA;$^MxGhcN!5LdRukhHkzkY+d0%Osgv$Q>3q!!CGmP#_&S~lvDkE)WhLNyRB&5t{YZud`RcT1^M+{$)<8Q|SkAcaqka}bAjUCk4pzjLm$J0>BSK+7$eS2WSBLwM0u8KTa%0sN2h!8&K*<=>1z8UB2mtu4Wyq3ABrz}I`Qb83-(>WSwmvdvSWk(YmNCHfj@u!kB^6g{EVX(h@5QG^!cmelhUC`yLM!C%4dQ;2zOoXqbeW2C>{t#?dh*2px;`H&AHmN>r;hI=O}<AdiJ>t|LD5DKNN)zboYyv)8o(*m<TpAE_W+hrNfMSI#6+<;+z0zN&w_VJhCav)tS0A}!q>`4)Cmh}h&lCkqwV01M=i*h9B>&6F~tXO?J_X8a^rC@Nd|tQt4c;If!0z6vNa-(QlPd!eAg`2&mL5V20<K1z}K=9=h$GUXNmRUhFo6AWWY6-dcHuKaR!x<BFx4^AG)e*tC(xV+sb*u`VzAyz1n<VL6iJnPJ$`W7+|0Tl*l2~YeP*KBqT6xsK_i!>{uT=*#pDjcaUyN{>XS3D{A3Mgip|<cceXp$f1U3(K#F2vVM$cIDK+xF|Q&+&>Q+(-y=VJ{7<?$Z((efV$U|~dZ@~8SXOyNfe35zR*J|imuqeHLsV?sWti!smK<;RVRnIZg=#HXL0x#Q_ZnOPD8fbA0@2FAj)1Trn}^lT-kzGW3+AtQK{O@Cq}FVGAZ|ags9hB6y^dV56o%f#py`=pF*vw%<c+%*&p9(YpP+uZB`_X4kzKhHTSUIXUxq&qb!08}xn;M8{R|v<?Mpdlw7$C+MulO+!sa_YolZdl0PCrxb47-qv%%^5_1$E>@YDk^aS?H{f+M=K;2hZe0$s}(Q<rj5-4i172043SdyPbxCcB<Ifx?ZYWW#NaeJrxGE{cM=8YCsz`ALY$tJOy0=7Qstv?f%^tQ=3f&4_{qk2rpx)mYh#!S7q|#WnLKv^7UZHAvmaYr%rZjAX}m9yiJ>O_L*r<W2+brcsu|S=jTVW_D_#VP)Pv!~D_L@oMHMvz}v1rqwfoTLc1D1$5}uHCT-@Yh8wDJx}{E%qU|Bz1g(NMq~3F?5C6#Yay0JQff+wW$_-e8h7eB#ME#@`2l{dy9{RRSD#rq;Ah?zxoLBq8l)t3d6>Nt`Xza}YDS99`YV42D*gDc7Y)<X5XbMmG0c*T5ABdz97g#$Iz+SrA<Oeer^TQID$*BsX5tH)P<Z3XgtM1Hl+N5zSX`N41R6l@IW~3TDHU#C=T!p@yDto=$OUMxH{9K*C=$5ZG?$-<dXW~zlz|y)D)H}%CmZa|o!S)tU8;6OAz{J+Wrp%#A;es#Bk{sqn*0&5`GRad5zed(;__4UD{`cje`{P#tng;iK&pD#5v0d5|6?Xyj}V!4i9jQ4lDaUh@+?H1nO1aqDDuk$zXvneAjE{3p0L=S<c}krP(>P8@XJ<Yupu8@)*g7BupJ}g7KDvCV{Q{U+QTvJznE1g`MITh<cp()iYiRm`v+^ZErW2->w~PePZq-&lg)c6B_7mr)B+1RK8Z#~pw;I{e%Ox<gd8_#)EQS$FiBcG63PXl#nKNvg|AqNZbuUpsdzbnnXw(6*Yd9;r1pYOeeA>&U>%5rh>_n|U>`H{^C&sp<Vq9ZI?jj48kHjVkYNHIVOO8>U;>ZZI3p{388*>kMXlJ3w)q+VH6t0VW(g~+T2EIkyU)PadY#gQ9hrcuw~u-nO-+9r9N7&9z*H!5>{Df^%g~-H1+a`ewBLHJ4E3_l@j24r)YTJLqxYIEqr1Mq1itU6AlbBQs;VhNL7@rz5qr_Zq$&I0$<X3(`~Is7u9#t07x5tJ4}*_*oNZ45cJ?jM6WYE&EC?ad_1x47#4AF$-fdpo2@WV4hx@doems}Mc0tQ8AoXU6g#qCnY-L%)2kIH%c649_C=t$yjS-50jD&O&LPT=}#Oo!HDov8?#|foe#o<^|B{@kgt18@CelJ3y{HLW8X=*<?k%PgfZyJ0=o>r9?4TB?#qi1?O-Ro(uw|yqH8^()vT7T_PX2C{U;Svx(#g{;NePYByF=jkH-I0G-glUwvwVfs-v83Kfg+^<yO1y%!EcIN8mx<~u_?_&bs~H3yz%G>qwTv>RB&!VJHh2{pc8P{YUO}~rX#I4s%Ddps?_3eug-v)?soRj<v8(Pc+vL6u^DsuJlXxuofj7S$s8*b-8y38&_#sYddz;o3Wm<ppkXX8{jkq+&k#l#dcJPxK{jw;ff_4Mu?ckcUc;LdZHd{W)L<31|L4+>*_K$;nQ612Yan0ec(`Kk3Mh!5S>mZq4Ks@ipR$cn&&+dd4$Exz!bSt7tK_l|vAFf&FDju4@b@Il-u^un~5tVP&4V);6XhW}KfUV*98?MY8NE1^yGsG&hZfGHzPP$@<pu)^cavZzHYpjr|%)kU~`!x(VGaKtLL>NpGdkiazMG@H#PbW^cHOq<BgK|c*8wkAoXtdc2%q!VLN{<7i6~!D@AuL8p3!q5I%M%u}(e0m6IRF>97*^H@FUJhEZuc!EMyrEcbplKX9+@5tO8ATo&ww2Ni+oZo0XvFgQ_><kF*%L3lNAMFg{j$s$_AGVGAb50fwe6Aa%!esCJU(Xm<Ly|Y&Y7n$h|6}YW6#}tr2R<hSFF-o)${XRMMoM;G_~~VKs-=x9nRo<P%4)@|{Pfble)7(^lelo9V=)+Xgw^Hl_SanMb9`B%pgUmnr)Qj~$2N6*&bqg`H&QoQ1IoftYke;5Eyt!lRH-!9_Zr2{-A%MJ)lAYS@h=lfsQ8VKV*YqUgq0@x(}bAc4lH#Y7y_46YjvV`|3UY@Lm<16nH#?F6e=l@m?B)bvdLq4sB6I=pA;WENgd6pB1m4MlG2G(5_h<03Wuzj2{7sBQr$>7^mCRfn}H(E392xIMZH1%DTz68=X)ynb2Xak}68?m&=}m_;p=sNMZ@9INEjO!3a36HjI&l0RP=5UoZ8^`4#$>J2JquKc{#iAA8oJCy3ALQ4SP=9vMQDV0&HG;fnSc8eV3PN6UuTQ?$5^IgooU7y0?<>;||h%LfC3S!y}<hpDeh_C0vLs2T~jsmJ6#x>sHg`gJwU6R51Pp-E=7b%&eOz*jWfl&pe%o*&QsK`OMv@q0Q?S6#AF+mrLMvH9Z`X+pi9c9<zTk12SrK6miGvANfsE$M}#U2uHsWoE2@x#}zP!jX7^4e8#7-~e+5NHj6Pd^Y2nZu2hLWEIP5pxeFV!MrZ{e;ISF#PhGXiuFu4x~b5oopWrtJVTpIhj$oZIl7PO-))<|5DwFA<eV{fM)<`5w+>5B6{Sa*{m$e_&4KaaRyrIj9I>95@iMN(jM$54uy0@59dj^G(eFRKS|+f9st7z1kC;+widwUnH>@}B?JXAj-yrw1CgieoI7qh`F38IQeRU}XxgBl!{TNr0t?DiX;p|2q_eOw@bPw+xqu%+flEO85)_~QuMl2Ji((B{lX8=RCWQv4YWF0%i5Qp{Xdo8^(*!KNs6OaL#u1<N`P0P}`zFk$x&^ZT_&iBc{kvuy&DGA8j}gPDrv40op<RP7M*Yteavs!mZz09KZRP%HF-o=XBxRfi=uhBQ>2NO>_fdn^z%&o2zkEU*p*9`?(jQDN>)6ggg`{LhQ!41?nZ2)USO@^lLmhA{fVWl?(o3s6bN9%LMmumeee>yKk8n_NoSW(?9+ltfT<y1Eqr_|!GasIb(VQ)9G!UaOJ<}kOMRzex4vG_ENMla^&Hvi$niDL3N^ZeOpO8Wxr8_}r1}Gt<iStCFEvH!T&wY#GzlP~q$01QC#eV(h7uKjPvq<@pzDRg70&*nCO3i!H69MyTV1m+DW9Okc7hmVE_L7v$ZyZM(_(9-ndyBz)p388pl0#j`FRHeE+*g{e+HEZ<;n}2z{c6mk`rLuL6-a3z96a*KQ1={g@hn=&xit_vrPxM;db%^yBU$jZcrqg<)Ih|3(7@?{1p_7!DFLK-5=s!cluBM6NrwY$s@UcU{+}d;9|_~|yNSasFgLqd5E3v?SpCxs{QX5;0EZvjhgYi#i2OLHW<k{i@c^}uJ97ZFbm{1xO;;8L417>D`Gtxnd^o#$?-k}{m9BA=SND=pqVMh_vpHFQ0zj3BrtGC`u*@;;q4@-tn?Be$EbDSVb0&K8O^O+Y3H|Q_x=~GYgtRnVzBLMouLEs08jPhtwOcWi_#^IJl!po+tR4pupj;v5-K}tEhR>&_CG&Z+KoQdEbDJHZ+2k162zG-A2iVg(h+_H{Up7Uaa?GqX(H6mGSQ9tM+$M#0y)V;IujsBS$^xsR-1ulw7rhqURtBjF(9npIyKpA(-!!=9%R~pxDfN<TmL=TWAviM@?l4?sPMKKLPh6kSLFZ0<9&_yI?2!S7!%mjp=|)-CE;OX-G7$`?K_L3LQuEmHot|Wqm&r8uy51qsM}&i)A<>+kl+`fH+SDkPr3y$J_sfv<dDrt?9N0ujMg^W?4sIyR-AArOrzZayCS5fx6oKEV&i-@#1YXbGstRz5yPFL$4-*QBw7h8OW0(3P@Nn!|y1!?XnH{_bA~$q|D=qT<r_jyn0E3~wH@4@O1nV9stK_Cv9gh0;4j~qH^*WEq(^TZ?I(nhxF$FP4XRm(q9C9x}vLYCCJLrv}O$-RTwY4EJC181a8*i7RfDPXEf>;bFaSJPfP@p+lO(5mOz)P`V#I>0<4z@7MTyktc=liPf2)xE{b17L^#=5vnBHE@#JOgr|G>};K7z2ZxWx12o-50`Wk15&lSy;C!orBrRw!8%Q)z;c03H+bMktp2uSph(%E!or84eNuksM%sJ_mQ!Jc0`Kiu?Y4#4~H-B;_Smcm4u#8C??;Y(@fd<ODh;AwuuQS!`yUf8OA^o8|vhyPA4)^A`##ufLG`)JU2u|i^d}0RW7M&6tXodq#HSSBpJ=D(vb+&bxLD1pg9O%A`M=3koV9VQlBmY4{n5__T;Gh*4%rq{(|C{ByZV%fa(C@GPz9+_<ZE_7lt8ib!HAc@n0L;2*o%=b#_(&bDV%bZK)?jNyt4P)^!JO$4qw^)r$^az8<&<*9+29K5Wh~gKxLFA-@JogGc7_)Bv!AAgl;GSEJkG=aS2TbCw|@!L{%LbZ?`#^YlAg0#<y9s9`<o@@tE#VHBxVvd@D}I|-Bg+9@p(`fQB>-xm%~Ol@TVGXTHoGF(g0NNH?7ItlPg8stUQ0T6}V<XDnrPONhr5FCFBI4cMqczEU;P^TH1jQXu%Vwp<ii~4*9Iftf{5HF!RV8Pae_$;O(<r#Uypf_XFir^l(ZATL<Xhml<_nWUY5D%V-+SYoly~B{)?9g#orU6<dLJ`Dl5NvR)wYvimK-U}9E(=i{BCU@0#J*gycq^nG1_`^4!4O%;h&+qtkZA|f2dGQW!W6_#p$b|UB8!YTpo=ut9qDFsj*BQWyH^}`Y^!jPKq^A8-H#(Mw%G#os8g(@7Vt!%8N6RyzL*goFNSKZ&iK2+MJO2?haZQulE4eRLBG%L<Nr`_Xi)om3+~2AK+&jZnz;m!kMSZDdQo;F63#{#H723-YR-<O3Op!t|I?FOvq-qjUxN{XcC{fvLTd_G4u_6QWd`dk@|^|K6b(JIn%iyBt}db@`IaBTS8Gx)9_w!hS^ER}6C5S`+0A~kAOSJZbuC6Ef@LVc)Z@_c<@g8cNj?t!MGoZ_{w*`!rq#r+WCJC7Q_4_K8H9jlyNF;wu8J0K-p~VGt-D#kZ&46jq8DvmX{tYA&PsjERK7Ov5Jug((nGBypByZIG_jr>^PxD@FmiSpKltEj8gx+DODxNa1XS{K(rHrEl=ZmUFO+@6scr!{fP-BNr7~l(w}9`<Ae{FeAhEXm_?5Zhe6(~NN?^soF)%`}LLjnK{+$Ds8Y-xfkm{D8J}+460dLKY8;Ck^i5qYMEU!|OCp=$#PYBm~4?*+p&MOAXTigi1iM3;1F%lyjjXHCV&#%bwR3gztq66X=fe`pugaQRFJ2w3CnoNhY8Zaz@>SzRrI?obNxn0p>V?eNEAe5P~N?FE}BR-~(zFfB_@7M&#1Fyed_U%CS%ji_kR6OXqWDbv5h>f)wef*Z8=o#UyLyCXb_FKRv{Kj_uFl{1|$6KFb{0c2zLPkf$1a^r<CnsYJD&B)gsPxZGnO54U1cL)E)w+z6)c{q4bjgPhMxk_kEs6r&I4d-RA&FB{!^v}afSwr;J9BJubT6h2%%T9ajHC&3!kGEAN3&iTiEWUFK;l2YLX{K1IzpyFfOdD*o_!of00#0@M#ZaowOB_20Di8{6a%v)D?98cGm_^L6^Cz6iHThAt_JvRE^F&PRXntYwbQA3sL0KLxRx4)YH8S(7D|>!K9@OLs^Zjl8eM`Ys)a@uXS<*vWSjNzHX<FSF+R-|%z0F(dNQ{!1c&X>VERwbxS8Ii;Fz-5ApE}P8slA0#T1GKz&5||M4_k|`YIeu>w)XAP2@T;1J2Lb(L-nMU2`EcnOoDMJnVfD8ClKA85kyHwL^Z#1$hT2+&ZL_@F2`fBb(-O{9MQbbZuJ9kr~vX#;s-gd;E+a7|wK5@+S&pBa=~pw1n&N;C{u9P_l<XCm=Kq0xI1c;DZZ-8_exltI<j`)e<LFnbWG12LVPFS4{qMA<K8qth~^^iCWDS9Tq16y$eyBcqx8B54i?CsyIi<4qZLMhd{1MRzD3xj5#Y(MG7S}YZ0#t^qEurT9N)0q9x0c(r{hIt0Mc27qhnuENzDInwW3AtYLtPX6_>&FdQ-Nc=xqGxnH>Inuq#^1Edt*y0&;$6whT<6NUh0HgV~MpAO%CE*4(Gz1;C)DCRMlCy$p^7CR-yO&+)bjI%F;yEFuMY>Xbh<!<Z?#}t6}jL@qI6vOmdpvGjSO!D@4g}#Eq)3iW*y6-KSMYsrOf&!qkBg)Fj04!U;Ww$%+hPJgGKSkfQ4;1_X__S4U$(;@4%Npuh5!UQGJc|vZMLQmtjXijd-q$`*mJ?dIOE^)DXcb8VbU>DY%yJTsH3EK>>eO`|+AnZybU?ffqz^#>Kp{3l<ywfSAcy!8A4BLwixri-EBJKJ)r&OexIABkrk?d+v>7o8@(ik;jhS0ovoCwrcq3(6z)L$0-;l*z_)n$kFFKBLR!xR4s5!}JL{+%A5~$oxDTcxNDJ084sGl?Q1Vh6(O_GFLl66?W1ys2R%-m|pDPIiY>faw#E^J<`{vV>2Vv{w{oL!ez9I;1QTI?M`Kf;Mfcx-3#?vrr5Eyyr^gwvYc3fj5xkAwbzDGmq_DmZ{O0^<cq1C|L~jGs!E$%bI|YXp#zDjH`N2ES%25bDVCtnkhX$i7FtKlhRCi<YV)prMgFmy5hx-t)AOtPm&3GCj8)sZU)#5$PcYyToCvdy#fWqNh-y<2yHodWXc}*AzgDPoFmp*C2<H7Y9?Ggy7ns<&tl!-B6mgu244rY$d8UblffdCI0nobui!?F4qzRWt13#uVFS_Z;bEd?)orV2vu}ky4kO6IBn-I;)GD$OH?N=<znWIg`}3+Z|9sY6~w-{=;SI3+0i{wWQf?|PeahBr4-r32gxH~QZY00$Mp%EsmlxK_X#!qvi$W3+i07W`@uRHyxzRb*a#Y#WkigfZ1D`7C0AdtI~!M+_9|Eggm_iAEhUMGaS<+d8N#dj)>W^%xckfoy~Xbv^Ho2?DDpu$@`JDJ@zGqkqN=D8YFI(}v9}YExC^L8FF~bQ3b&Q&C>y6M@9a;y2<2eskr*Lip_N2S?&=RCWEn=-Web7Gqh5WAN&Y|>o5Lm_59yM{dM|bk8Vfm00;^TxBhNwj06&!YlPmX)OT<afEfgY-ZZ*XrF;F<0-TzhFslr%ms7Tk4S<hMvMf>N(RkkMLd~!x=MB{nP6O+kJ^M{PYp-RL{+KqO%nJzBOm#*_1t%^7`5<!(K6_BnT^sjyXdHeKh`dEx{!azXxir<Eyz@UTEm|d{jH0B9#9*+PZ1Y)!e77)~Q?vZAuMr)-%dONG3>+}~~1Vn4>al~hq&hctt+8O&$NvdI<0U85QuZj^#luGg+dHP@WptCa@Rp>zVjI}3;WB<jqV{4=Ourn93*&K<aT;e}<g!k_-qt&{rt977dN6CiGV^ciHquu6k6DF-8<H8q;xe3j9GJsPat6R9XxWkz{D1C+lAQpP8paXbt1Z){Br__##3X`J}_?zOCzRG25>8Xz6GGP0$xn3ogx2s<L-CF3Ipf};0hqK%t_4HXCS@}yMH^WIX{!HC+hg^PxX0Wq&hD9BAy+G6(URicKp8Ct>hHXK&B*yl}0>zKW?2v-)&);upvnm-_rL^5ie8;BwiRU!V?1T=mO}AtInt-&A8OyzIm4bq=fw{BCRWRL?Smb)69O%Qb`70w=C3+IX3RUol$}-xlQ6IPfuNsW8X7@)WP(=iy-H9WU7lT7gt^Y!yb2q)eP$%!g1->wFd|>OdTe)5hVjZU@xBTM{zbQw^JBBH*B4>Dc%e#`^E~G+HBkN7;#{$>W8jYKW+6Kt`vLEm45i%9dZQ&4=kQ%^M%9}SOsIofx>qM-0UiPA;&IWy&z}q^4$48pvDPB>q;WD?O<)?<wPii0b2Zx0|_R!H(oApxr2#V~(<)CKkpkG=Sl|1=;%JnAmusPK^Gmr`WD%vL3iy}`2%(bAIGzhR~DUm~7HFO$tTeLTie5n^y>i%edkC=Yy4L#b|4$+k}b2>R!4L%+K{MH^8yfCEpU^L|Phc4MgE2wjT#P|+Zs%C)fg)b@uxDh)<($v!SXm~)wT6*5IqPMd;jjkfrU7kP*VCRVnG}0+;yRE^^(N}^O(z6GTLaDc6l1t_eymN3@YS#l=<p*SeuDDvHfEgq6yyeRhn5UvteHn6Yu(+$Xm-)73s7%R)w=Hm;06-_8W49hL?UmFo?mYbVbp?rqGC50o$VwdoPhw#YCJ_RItGQ9^wr#Oh6v*F;np@RsU6ka=sx%XtMO-AH?QywtPsdk)G8^tQj$;ZLj^A<3RSFGX0FPK>m&a@AWyoq{5rpbp>t3D%q#Xe=vIDV5jTPU#fGJ$$qFc;`Ze5)h&#}gNEwAqS19WG?%$=7&nZt5%8hy`AA2#CpC0f!lWSEx&HaJ40h9co$O5|vk3Q$Hf<fZhME)-6f*93Vev`f`1IvPaU*2OyB8i=G}{KHb}q{Vu`9&B#-v2v^*kea&|$RYTT+yC;k{}-+>pj@K=2ghjB25GWX<t0r}FUd|&DN_u=<3qfh;YZJXLZ>uH404YbW>__sH}x!87yi=~TMSUvl`-u>{(2U_2r(H_TDDZEN~lh>y!T)L(5wtVOnc#T_OFuyKm6&+kr9kT`kqyaPUhJ_dMF`uZoXBwmg2}BcfN8mQzBc(7A;b1fQ8C#1eaA-HG)GkyI#m-I(x)V+I(tj&v)eLKn5X8@+VD^x6ZZv?2KKbE9=^bC+ZMJ?28Au71za%%S2}}7huuyH?<VbQYZ%N;!G%f(-b|AKRXQzBQCUtuu&8zr;JZg#Gdk2n95<LSF5Go_LaZ`<*b>x?prampaqL3rJf4<h!l_5Q{uUR{ayrYO>8ohpQg@w1^<CMA68~ESSk_e@-+hl`D@$ylu=SgE7C{#`AhwJTZ8OCFO67YLDPiYB3^0w9EErBQcI@!jl}2AC(|5JR3aZ<1nMvEXH&dN)nrb@h|>qA^c<g%jVt-x4M9Kdj^&XrjLTZ3JRV!ieW#;FG?%}S3(zKQVaBZ4rFWstVmKnK@F1wnt;;~VfA^HTN@jb<CQa6!O{E#y%wR}Kv$I@;;GRWCqUh1YOxWDj$~Dy1E6XCqGGD!g98gnA&ywR;;RtiIISQ6>3f@X1^XAQ&wY=%%xJ1Fi(8{eUyeQrJVit#~VHCV@cVN}S6;;8J#FQ8N-e?m?Uj+*qPVDKr!u4Wp=#*($#ThhI>3i8Q%p<a`^H^CW3#Xm=Mvbv)g^I;RZ3yy?-lLCAZ3~3r@AGtO`^l{TFb!?iTa;V?AHiC4o~<g1nBL&9(qVUYUOd0EjGb^p{4_YGE4;4ycwC*jUCdbcP}F&ih^TO$s2+$F##;vkAu7-FOGAbQcC?iZg!eeU9TTo__a(<E_A+y=<PhdW>Q?<$VIWB5;cMRt#ch2ih*!(Q0XEu$rTXL<997)sACGOf12Vxjajs!wj!>$R9_uj4(~J#eLoG`K{u{qSV-z1bZtm$g2Cb^?_X2X8?YMrNt0ztrWnYpgN2Am%Yag?7Xlz^}zQ^2S47d8^-2gzOS*@YFdZ4k-j<Qo|@n28hI{SBxrYMf!)GTh*21GbL0WxTHMRTzcSpi^am1=Y2*5O+VB%s*tD-%?3Yj1`OUZ3;T-^g~)x|d+0#&(A?9Hi=_bCd96f47{$V*6ub%103Jf^3f<?B7yX#e-U(ZBe?sDTTTb+`2s*Pz&e3f&je#CV*%3RlPcA-&g*k9TOj!A~4j6B)${1oNWgqW)-#EUMVkNsB)8oGt0y(-9(t%z!5??X3_d3=6)nM{BDyEaP!6cg=|HJ3pcEL5M&=#912%hMk$&zS!#vg0pmci{xrxxPh;8~j}~b5Kp7;;Su}1x(x5lGNPpdSaJ*^vRfmqZ6ds>$RgMC=*KEV)zWza4KxUe3fL|6qQILRO=6N}-34x3{cr0GuE+7lGgQ?{2ZVk%~#!I;4|K9u*z68vnR+Rx|1S#9bIJD*bU3|`ISUB^AO4)B_2FRSO;~(!-B`I7UU^=YV@Ith3Ln@p%b_9%{0L~3SUH(c5Il#6|nRh3$o`DD}22L@4Ylg_{jzcV%T_MfF=o0hizOGmR{M^Gk&IINQhCvrhvf)l@nlI;twJE8@kLiKy!d#w}LXUov(NcxaHQtF3gBkNB<~ku@cYlZBnZhg%)jJXrFK}*2VF#xOdvZLX9dq_P8BQ3qHcM#8kE#*zXHC+Ubj3z<m9Dh-eZFiWl6cc5Hr=<s5a6-p8fjv+G;D2Olpy*}h1j=e{_v$jXQ=Av=6<j|rAjgn?lA+cf6WoP3o|uEaoxsLr&bT#BwB$zu667fqYpE5B1LJXY_ErSX$v5xucxGvxTIKtdzmxSl6$|cng;bxqhLqnW;vMxn0X_iRt!+~RW)YQPFm<JE$Lpdt*NP}Vq6gsgp(HEp*|DwSAP!q)r#yXbtExgvcB9U9)(pe7rN}`8y!VOM8bn57z-)_^B1$+n9;s;&{%dg@~N+zQZl!ju+3@DGx>g#>A;<{19o<<rD-vxHglj04fL`7JUgVSto-=kWy%4`;TzF^9)fAM``Nf`6{TQvG%{4DmW)M?A1e881%bT~VRTg}HBKd)EZL(Aw4in4#e8vbMcY&-IRCi;gDhStr?Dv|jp+>(j0r$JyqJ4-ZLSe05J9TT6j24nHxD%+m6Y`OQ*tVigZEf~2ar*vKp_Z#qpG(UWT;R~Q53TQr@UpW%sv^BVGBg~rE6lo4iDOl2E##A&a-g?VQiB(7fd4dR(pckui2g<y&YxFgF%(oPeJ|wS=pUuG}3k<Siv+*6H%yNVxi5UA!5P!&u+23s8Ug03U&4#C@6v&t786Et9roG#l4<*hp}eW95<JnF9;PNVS$>k<*HC2whq)TT0PjrH^2oBZ1r&7dF?`c^;T~`5gw|O?db3iz=;*(7K9A!bA>mz8Oaq1Z(|PgDfNIHg6@dG(0iWh-%|}y!-#wMKQBv}jWeUlvK0dU#}JsBCIL}Ocsntf=5PcHtE!v^W>Le>gXj`onM8_6Wi93pXe+~ELjQ6!N3Yn!oo;4#-vIhgGXM6G$r{Z1mUQW}?_LEssj{fN>0_e$hB>m2$HappQ5bE%t=`SeXucYl&tWkYNr-G^({|!DxhXzvojPRRO8i9{S&L4h)nZLY4`2LRXvexOAXA#SCxou-^r4JNL^rH(LtTn_ZeM5pNQBl#5EnSfh<(kNWISYYGJ=qZUK<o6_$D4slKmrl!iHY21ms&)lB1#V6}L-Y^_@}{_Nhd|fdWn;<M%U14IAR(sU1>n^QsO}rSsu7yA(Ye`7UIhC5ZsnriDpOEX(Rz7w(f7ih*EuT>dmh>ue5YpZBLdi=-+ol!CxEf}*tWyV+a9WGOXy6&?;@jNlSP2wHCLBsu!&Ol?7g1C{64PBT2#J^10_B3j*z4`4p+^A^+8;qb~^R!_OhpHLa1Yo&x<+F(UaAJoAmgGK;3>L5!`=CZLfpy%--Dr`I(I{n<r39awsvQP_Pgp(nYHkTToZv(y#Wvryk@5mE7a@u!kkTP&_=)idGvL(wn6P9+V%bGALb3+@>nO;BH#JlT0`3Y9E_Q9-;0UPlor!K)EY_x1r6<q+Gn&MlN{;6_9HSEi2ID%mKX=!UOu`{;j%WIn;=N;N;DN%Zb;nr?P#k4<iZa;%R(?dPrnlJooRD|aDN+Xpvyi^3cJ7l&{a01ksP_H5A4A%Q1@b)p7AekU~r+IYtRxqVS1HzieX)GyO7&;JUpTp|)sO0w<=qe5@Gxqfb$wZ8vbdXJG&PJ$^tTYAR+ElD1_$_R=0;3vyq1qR4d@zGeuoxCY@5wm*KOX|5Ph?s-%a!wh^ocL&x>)85ANEAYyr=`8)(l59375$r*1gO+pd#}Dqj5p{9raD5rBUhila7<L5;@}Eo&=UEoP6X=8kW~oixY!92TCI>hhZ-v07-6j4QKhD)GuWt1gX8<=_#=ZUQ%YKZ?7d2an=SKKFyaB{<@24XvMkVut`|t!Z+GdA|uVbBPEA%=?*al#f}({(ZC|7RYrn4_BJ;}EzI-cn$>IO8<!#fB3ymFt~R#Ji(B5VA-v=(lb@6vAZOU%W@>F(_QB5>G@W~H2yb-aN9`gYD+;CLslv9r^b=J3)8bBoo-D}~ktfMzMSQUpf5;VWxgozKV3U@ksQxu~U`Oz&uDSU<97B~S@J&iOq;zA{5mbKFC;on3{^%fdp7){hxH&7;zXC)JYqzx(ScA5P(}Iu)!$%$&2K&U!)OJht`Y3Qz*<k_m>i1A^Ac+v;XEjZ{^C$MwJ2ur^#PaP7Kg+dWxN0S4&V7Dcj;&XS!@yA?Ce=9facoN9-EN+cH|U*uWE@R`Gzc<3Ht1N!j?SMtaV1?S%zH|WSc@Tz1;~`JyTG{g<<ek(n?L2a5=mj86(wsL=xDbLmq=oThc(5zCKTpIqa4do9sV-3O5qwjGP5sOwVK9DcSLt{`S(gXD~F&ymf{krm!|y2-NU6k+Q44}tJ3HgTspBEl=i$pb%PlS_E@-=!}4KZwjNxNfa2{d>E&>^oRF8pj5Shu3={_gf*m%Peq+pJ(<`eB12$VCxtSRf7uPE6RSE#AY%|DgpBNUlL%#5$&>8fsa@7Y$R<paYeiotfmGxsaZ$q}2uGo)5#F}#N0SJQ#Jb9)*ZI%mn#YavU@>U#V8|GJhxwr)%DE=StRG|PlaOKt(U%4x+l{<2~N?IPt{>1GPs?V@o3~jn0%q+DP@oQtcw_b719*?h9{-oon(s-O!W$IW#HN0zFwyG<jd&7<P9vO<*qnMvL45PJlmZ2*oADWi^ZmW_TTO9MScv-YT+kfx;LaB!N5>U<C!WUwArCT`Zg*h<i=IQj$ydkLFDTWHfAn)qGB_7S*)w;SpyR&<JiJAc%<|kX=eV@ao(05n|UI9C>fyoiN8<>jZFpiI5{vZYUGKsw-d7RqV?c8o*?Ku!?T={({0I2e*Fiv#J!>d|1oU@f8&#^mGZ$a8RT`T7!t6Q+uEcqs^{6tf!J(nW&#@(O?`wSWW_ueY4uog$9HT%>hxnK~m1+O89Z}e0INV**flF*|WHVOl|Y_-B1S_ueE3J}Qgq7E@Kf3%l4#s_G3pMq1HNa|?L9j+@;)Jn@Tp<ihjApv3(QRU;>Y#pbEZkPdFI{;lcwqpqN)ki20K?9ym!=g^%Z!Zjx!a{FB4)`tbnRrE|^6vew1F;cQQz0rq21jnd9bIc*rjviJ6B=Fr>X*5>Vwi&Dj=jHGx#mKZMOjEV@>%s=5xS$(tjP_|Qb<68#}(R7vK!b$ET=iBHQo>Co8mca$d=k&%#V8xXROG#CU^!&k{Ilg1HFH7cjjid8zL6w<u~~77ARkP`NYbT(fq?+qN(#V*yT8Sq%1ALGRk6_1GO1|erT0MXea-KL|1u#1NzJSE^%-JV{Db&eA64jNS0<wglXf8a416wzq0r#FuV=LB29*ct~PwapW_p~24LJN)HYnQSww$;gg8!Y(?LObMFt9W_+D^Vk|GF`0^byYh{9Xsp<rP?V8@6X=j^kWMY!e8_RWQ<yTEBl-(_gHL;vf)H53{fcs%}5Fj-mEe**^)JAhLthXR|DXgvM!-NUh!1ks)n86-r5-oilRSke}7w}5+AE*c8BhfN$(kRCYV#g?Yj#}<1a<#J1N2sQ!@55h*$ql#n@`0sp6B|KebMWC~70Qc7UYf$ljSI~TC7Gf))76%|Hv^1qvzKzRkjG#dcZ4PL5cV{QmY`+;bzkPna&~2&f6sr&4p6b~Fp{kK!(<oTF^|G15Ze^b+poUV>Mly(85>Unv)L@T-xIij<+)x<UUld8|KjYpG%*oaVuUKvOf!n48+P6W5ZN2_{Nu+O=^U*hbP!yGv66`-WJh@lRQf3<?dj!d)BrotCIyb@5Z#d=PD_23{hjW;KKku3X5~NL`j0BQ+j=jbGf@D8<=sUdkDFMN^-Z~;YCm?_3$hOxT3L-NI^s6k<J`7D1@$&^6`QsH$tP=j&+|sQBNNB@dX}p+6HA=>XdxXjU<kL*TbYN(4sgH!rZb)ouOIEJ@rOx2z52Cy1X-XtKI>q==*N9r?vR>EhkhOCkR7d31=2ho*L$4Xf`Hm^Dna{u8x1+~0dbn?Q786oA)CGbj1Iq&dJmKjOz00+7hQitL>;}|-Z@HQ~KrQAV?e?wEN6CVDd8qYVR?++khK5vVAruI}&u4`5kzS=dlv)1G{|>H`{Yc0R$;B1uR={GXB2O;lRI}a}^vTDaI%<7ovOJ-OrAK%{)K@@n<hgaEKsiR&)%}oj9<Z@K5eC_ec9Wly$C%ThqVxLM<sw&`kubE3tkci{Je&yio!}+IM$bj&B|bU4mGY3h4q2XZ%<oxU;u|6N%6ox9r_1~E;*UnTTQ;OvvcSWZ)dkF_b2dKM*ZkhQyW#o42XO!;Ov}2vo(JFcID+U8x~?XlC4_^!T?l8PY6rYPkyHIVpL=vr+es*O0)*?>s!vDeLkg~E+(vN2L+2RlMB=bX+jI;S@i;94bR`%pqTc*<c@}Jr%!Z)R&0hKq3Xl#V$R(s`ukt%&l6`J?(^=@say_b*rb-~9HpiZZo{W<VVuMpYK<E`7pW^7aF#!zQ(uA^2?_LX6O}A$}+=Zw(gCF$Emqx55**_V!Vq<6zmbJBW6K&o&dGt?{(ueb-C1j(6gc>J~0kVVL1SXIe+vcD2Bij;&&-5c&#$%4F;UY(Bh?2-rg;u61xD$xT^V9?=F69O&Qw4D6l!vbG>;WB=rm;PR|AWK(Z{hodrtn!U$D8U4*VhcxwQ%=stML|P8v}QZuHSS`ll$0^4~Qr=5OgC=<j$}v<5`@bi}b{qmT<h*V}W{*)a_Pzr!#_=94sdWOVDhv5(CL>2r@>m1`o<w7y)LP$X56*<g!o;3_zRXoO?hT7Aw<$VW`@yb!XP})#f}ce&u2{rHgTRh;}9@F1q^a-3xW+KqYz|wq#C`Ji5QmFX0QEWjxVk*ZnekW<QarI$)CKabp*$Zs%6nu-*VEMvcV!+lS)90u4Inr-74YBetb^&bKGmo&;$bdz|?aTVNQr(h8%y;~A%hL70J@g=97N#r2V6aB2;IG@QAuQ^)Io>@c?P;_lA;sx&ecWG~_!ltjj}Sp9t4XodS1w8pf`N#{BahhFzSh2WSxbB{|xUJ4P@N#?<<VQ+owgrz<};|HQ%>tr`5-qRMRfLKNAO`a0JlS<D3NN*a~>eN6$NiyvuP~$|lBuCn|M8Zl%+%ZB{aXae;-R#7WpsvjCRmKe9tA&H7A7)b=%*rsd{5D}R`HqMaWf#Jo!^&rfl_F<Az9n+=K)I%V;LyB?F-NI87pb<bVgAYTfH^1oS95aWD!c1iDTPFlY1f4!zmoPFd%zx^BeY>+OLTWxLW`J0W~CEoR<eksC5G*d)L(`Kx89V7M3~=UUFk6gB3#nL9c;!he8o0Q2}s{&MDR_l^Qh%hKzk2FSykGMg6Ie8k|QY21nb`hyQ#9X%2au!iZ9FqBodLJ1L+LSRrOo1uxGTz);SqdQKpqm?06s4(M5OF>e?*-)k$Fod~AOFaq669$KP~LVYO`pKt9#C9EHH8aD<{i$@7F1(UHFvTvvsP>H|S-fTXZdr#2ZMG(b*3NAECf3`(1rabKgLVkV$Fm^`+u!4s8HSxSgld#serg%cO!C`hw{9RL;N&cXyJUcu6F6fR00;*f$I@-kt3>04~O-H&0_qEJ2G0f2H-v>${Y$N)HSD|A`>a+`Fpc!9`#TFGs9UokV3Ks5tF2E^hL)EcFqJ^7f7?C?Ad7f75Y_eAV&egg^b(_)>GDwRb@qDmFtdks{zXrSPBpOSpMA|BC=LdxhOagokB&JkQ>TuuRafPd+LDgKOPnk^-6)iy4GTV4a<Z|TKK7OiA@trx~7`6^Wd_JcB}R6mEb&b19?=AckNXQ!pkED)ax0-etIth-z3_2R|M8$6TxRsps`tTwHGv;R$Sx%Nk3nt1nynk90w1NWz6xsjKl#>Jic59I=FUc(I9?TE~ld@)#7F?YriqOXh2iob4xng_X5$Wus`<aO*64QHUD3@ZS>w)ph`<2AyjD%9#algjfb0`M2vB3XQH3+AgE9p~Xnu+y-Q*Kos6VFyF}9H|7ZDD*Iu&*V+&D~R#uXSr`s6a2YQqGlhQm<U7z<A!Mo45iH*zZl^c^2?m?ahO3@$xFvK*1g;PQa(HQ2_yV!Xn^$QQQ`Vj-GggdJ6ipBK51}#MCOD>$`Q}0uc2#<Ezgyl8$eehhVioGiC`)rfe3-xw~+IrpM>s(8Q-uJ%?zU_tZ9VJCRdNu$r6n;x=5lGpt3tCW|&|=<tq8?I481U0s`D?+FwDEPnOfL>tvy&OSIM7Yt;9$Wm6TI_5e)jkQ17+BQTd6i~F6XlhgtA(5Gb;Ko{wNOQXtE!rr^tMa={rR?5@zxI+|{R_Oi13~SQ!V-#Uwq&8_8Fg%>(oO*_<+<~LgedHHH0yTfjBWwzBR?@yvU>b*`hMV<qPC`csb3%xLIWrIc*!P4Al}V`2#*mfmp-5)Z$d{{_#PbZjG3W$l)#+%!H!vPg8wVb>k#Ecnw_SEQ0Io9nV6cHb06XB3+2Q`RhMZE?*;tQ!h&~q)qDZ_Osq9TL1MYSv`iEdVNhkf~iyon4?A(Jz#u2<Sz}W3Re*WR-+q5bo00eK)eD?1!ZKYUmz`T9;y0_a`IJ^khD}adF0KMv9Gg3Q^RDV&sBNYLc0-M(b4Hzki>AvVUYU_ufaFz9|ZFFF@9W<+6?>H-&=IzSnhpYr$RFn9@Wj8KucoeR(Ek}y;#C$48nNvk<lCBs5mK>~gI_-9sw9=@n<&}+QaM`Xv(i+C3RFb-<IL>_2Y~RVh0*=t}{#(II{tbsC;$L)A@Vs}K3Ug5~^B_MC>6ZvN0a1b1(MiSiXbTq<;~WlW50(NPH>`MJWFgTtZ^YA$$A-T}FTM=cT=z0${=!~{u-~Vb!SGkk%Rv7jv!V8_&dN<Lcg?^$?|Rvw6$QLOI|XiRxb{<HV!%9MMSTLjd5F@gH$cYJreKbc0%?v{O9t-y0X1X{eH95zB4U+w@On0Ykcn^-7{*S@Ke7X)ZO1m(elFDYA<#z}2PTuFG~4i*d^5Q(fBR)sWd+QSxCWIM>p4lK@0l9EMU~Ye7y0V*0<P2}2}FP4Gziyb0Cv1^2M)6LMsw=^M}IitBpg>>vmZn;7G7dsK9k`P;t3rzn!-uyDA8ulWSS6H0rN8Yin-UECBMf#jEMfWB*26v_Z`1q+_{yOVF;vcbq(f-G_jb2dW*T$Xr>tC5H6;eC1%JDYq(YPwqO&Wa{O7fMAJf$P)#r^P7@9k&hun9YeRs?*y)eaiOte7X@KS$rI69f6ZHrhEGH{q;oL=EIq=630osU1{$_2M?jKxu1rQfhL*YU!s$k*Hz16q1H0|Yd*mP@Xi_`T9@NUBxI?NfE=j5p|JJ9)HQBrJdhCp6@A_Li$XXCkY#;*L!zBpEs!g4<CQ%|1KLfyibH;8=Oyi1eBIY$n5ZfV}I@_EDm>{5SV6xp!$_1Yj)x=WkHxy*nv)x2laq(7s-u`E3<k`K6NR|OlT^zrK^SBT%_yj;Qox9&D|)g3jc!Bi7lFujy>IF_n@PKfS|X^@e>N<85x9t<@AxOA1#)!8z&v|MG#zU7jo?URv5hBW)p(Y*~N8;!7<!X4@|0nJr2;NEV3#pd_)$XbkcBs$A>kVJ&*;7?A44G!%3FE>1MXAXS0NN=~z1J7Rye<VdJ!Rr;_&2)MSgtVn)ff|PbJ$dveLHI5A;PoWIW(x4lE}s_oA8a3O^ky^G{xrtv?Is=!I&4B%`riDpOYxXF8Vq6KnR9|t2$NIpw77>3ILhR6n3iYS#gUpFye~xV6||bG^bQwUx}>|?4-GykU&ivzGbdVmm@dR~%pNj~$SS>SJ&3mEk~UBmkvLvYpCCwom#BgLCZC)6lW>grv7*7oqjOk4Ai336<}Xq8U6UcfkKfPtC<knwo3ZpkxB~s}#r_|4W*NeD`4cR`ae9(cr&^UV?un<$p{-M8N^0v4Co3Gm$(vI$^5EnCp`LfLvkv9?Xnu~ap%#j@H-)iAP7E3F3xSx3-r0UmQ&B&`&m(8sQih!iKZ&NrX#{-23F13O@@|bIW^fAw*tDTnP!VT=zepu{JX?)G$4$!@RYU!TLuxz^Eo!;yysdaUpKhyav0rl70@oOb1eG11kUOxTE>?_4jBBNA_%bJxDuM<T<C%3IN7Pt4dz3D~@tA5b&~;}46tLNBki?N`k+}}N)>8d^e)HQJipM8Z02z#MJnmmq*|3ArmgoCafT^@n8thq7dEDR8T>B_YYol-lMjbX}lHmrAC<dh=lg{af__>lmE}C;Vv&=cLEqr2MN;0QRVAVYwSNeWu02XONS{)Ht`Y(XU?o*}{K4R@@?YUOJ1m|)iJ?_RWR;o~&sAfJ<SW_MQ!Q3i1=rw8&NO}Bm&6bq2XQgtRj;;s-4SLzyMRltJ@eE)O!%m)cxl)1Luiem^gTP4olW~n*O8l?W^lH2T{6tmW-T0U-KiiAD=*w0eyG<5diKJduubGSv*9OlB$0piA7of${aa+%sA%RtR>cf5nD0tz>mJCQFRHaradGZWpvB(cH5XbgCh`Of@M?zR!x5+Y8C;KjONZIX&_RrEs9IQsvEVb7d{_aNFvRE|#j6%M`vaG^R7QV1vS0>p@Svf(`%n`Z;j+tXzY_rF0x#yo?7@>^kP8R^)wR0YcVEULp;9>SEu^kDB7gT3bP=Vq=LHlh<h4M=Gra>Q2D&MreHLet5=-Hee&j>ar44&Voj71irrn-~diohbYZi1mOQPyYvZ{fCG&;rR)+8dJuovDb-KJP2_bAheu7GpYvA^Pku)-@{1RC5-CJajr=a>b8)AlO@z#tx5hV3(df0>SQ3OD<9BU883+X8lb!|Mjf}N%=i}-EIf{UrHqWz_r9u%?6bUvCa`z!@}`M|JDIVJ*6ChGPLj<lJ4aaFz)#_GMc{3NV0MQT}xOZ^Vlxvlvd)XZv65vr65+L=0`Vtt+s@rYpabDrSiGsa+zDkXh{Q~C1ym^^heH-e*y#1mM{ssJ;WXJj?DXBBn2>AU&@oYqGlHjEz)_y;s#2s^B7f0`LX@;MgQVS9NRBGY^X~{;dkhxCoR_rl@&;f0oi9rz?n`1eH@lMneK8$vZ$ftRpq$WED$TOND_H@_73K^L%0MBBZ0a7ESj9WDA6DxfXE%AjZ8=Vd+ujGn>M5plCp>Mkwh1fEfvZ6DI7|&mE6ihgXOcbJklLvBhJC+fJf12w96k{{}V6rYT%xwbXM{!u7oOzL%9<k<%=JLnJ@Z}9(Xq0SQ0C0JrG+w9MtU0&aYchBhXZ_Rnl|mjBdkb@CEB#9XOenvn;(4Ad`pA@`A~H%oJx_)IPY$i_7<v3ZJliv(%c@KBr2f+y+y^2#cVl(;Br*|8ZL%8YJ2PF$^1-<6~vZ7{t_UTh(*aEMc_y_I}7p++fIp_ffWi!(x`FR9{pm5q;1dtm2&MUH+-b_NJ{!bS}zu!(=lNY$)amadDnMbczOc%0in9IW@#oz3cfuI$bTHzYce}phLW!+$_4H>SIP!6DDxNh3M#GV{I<%7zIz2%N;ru6~%y9H;9rWNdYNvNz26M6VVpYt|4La+b$1MOG_%^W_DuCU}=f6mo}!7(p&=5Ir!dC<IwUkQwJbuV-5jBld#(E@_BxRn})_P#u8*Sqlz_^(EM1G(e(>qtx0Sda<7=#Ws+xSOLR298L4SAV$xv55gY343jT5BK`22l!wD$yj%n~<IG9&Jgw@YzA_antwS!13LHB6-Lq~C7Fk<g$RcN)fw26Ni0$~Al%TbXqzu^F)A3~=@3JJ@>vU>C}VIu=JUCvg*8DK}`C2NRBN|WLb0b^6}i~M6LgF#c~|AJt}+a`1K_jr&TTqg$QAU6594@T7YXc@EEf@<amn2-p+<lx~M)yBh%CTj%d&?q_h#W|`bosMC?PAw3yt$Z1mPgxZ5=*fBaycm*TOUhZw90#9CU=1Zyh}gzh*Q@1fz`+3}wS(sd!3N`CEeyy-^hPe0z#UXrwi@qyjNt`m0eVr^S@RWZ)3=SU5MFEqFZA@KG$HNYRPkF^3Dd_NcqImus-b`GZqtH(GFa_gPB#7_jl|7Y>_kupS~rB(kyPkp+kKKS?TbG2jX+DLD;{2$?yvqu@I&3hG-W)*Mj+k_NU$Pc8bvJqoy^k2f?ockl@a(AR9S3dS8Vm-b2VU7H=w~OsT{#8PiBhyDW!M-^b~a3LcHODMi8M^XC1i!mnh33%L1GipjL(*y!b=WIS3l&A6G+4#DE%tdKq3cYlPUTggS;ZKn$%mJ@M;%YA>m6*U2kWN<wbHH0Hp#(ffoDbuiE&!3&9>$Z@<x2Mt3cJjhR>uXiWq;HGvKTb~ptnSvqjDic*^1DVFEw*<ay01Hv@e8A1Pf?yNu%X_H)g#nH!7RgZsuQy=t33NmDe*uwMqf&6qSwJ`;d|KGNM{hE1?GYTtJx?!x4S+{OFaOGTj2jw7Q?<Q}t=CY%UL*=r+Fzv23U^l^YVVJFj(`7m`|O`WrS#jMMM<SqVza5%X`^iC120na#(LgCiJ^+^;n^&_?NiWAl>>997-FvNru6p)6&tlHB8D6WXZQJ0-g|dey?7~uN&z!Znl68rs3q`u(1m7HMu8hKu>~i!5j8<2FeddS5(Y@QIai<4b>?JyJ^4j&5OS**M4d%8M*L<?lZ3K11fvr&Z!QUujj`I~@kq$V<Uy&zd0-$ZX8M3x;+OrgiafV^ps{}TOJ;r~^k~5fmT{;^kKE5D3cXZP9-m?(KM<psdki$0T&3$=d?YeS{X@B$(Bpth=pZv9&EI#P3aKI6u{#3*ac>Ng_eQfDKK$^^$@M)1SBJO(v#mW<g}xIP`kqFMsnLV5TpO+INp!n{_*wo$*i^R1#nzPh9jiSsSwNY7#61-X=W!)iI@Vtl;1E{X9r7^hK!DgzX)n7gB8SH;4=0N(gp~zbjoR5%EAXC}{p%jkRaSZwx_3eY_-rAiH~!Q7XwMz#U`5ToW!@ZNL88FTrmkh$n1TGOH)(dSmPw!@A#@JSk^9l^H=USZU&aho>*)a4FPi`ky>A!vCi8&f&Qx!XAx^~mD8bDxFwH7d=mD}slDM4_XOxW^QlAfSv$X%w=6Oo&rk+$@LEDQ@u=`g~0;X@UN|9Qa&zETF1g#l3lX&1!mwc*wRT42BLnQAsKYe8!Q+;GD3Ys$zJ+_m943|R6AK`aaVEUfe!GVn#EO?OCm@GOxrEq-RoJA1{PAStIs+}AD<!DsFxEN@(D`&VY%d|Xt5}ldkN@?M0DtSE5<z>#PdKWzQ(6sQJBBpUG+RJO;u3-Jcw|Dfg0ba$Mz*v+=5dPkowujiMAhhZJQR|QOb*l7}CLuV+TF~R#_aed%GJ>kDx0A6_k0;Y&AXMT?M!=C}3T|l0TkJq{aTr(M*Kj3rvT&iP^ti!}nZ6itdX<+l(t~I$zman`2;^7bB`7f2+-c&RH)jIfpYH2*jZu#h=D>AI9x?5{k)&MU8Kk6{DU$g2n$sPGAg0Q#B6+PXpf90+0sStrt+>#ISOFhHGQ9<2!N-hJQ+YI&hsT41>T|L1vl^WyLDpJisqk3yIUZpZIJ}eOIg;N}Le^TSE?G8!--{#la(|Q#v_IZwrer|`IQod4-@InK>Lb0EQ1iPfL(AJU)(lZPbFaHlWNUim6%9ABuO*9xvguSe*`o_gG;4Xqb$_&O)<%ijQ}YA5Ycg#jQNpREzO+zS5b=B$f}AHQHdNQ}7#fwz)38WJVM$}>92u;LLm(oxBiIj$C_!=|4pm86sfu1>xJ}dbQOzkq;=ekWAG9KHiX;3rn?c|d<tT2%kX{I6Q?BZZu^67*q14A(d;lyr+)lGtN#$jMZE6ZK{;5aJhVx1DX3XIsc%(#}TPP?1A?mgJt~O^@o(1B*9|Mdqv;O#DaOqoxC{jp|2)ZiVd|+q3svp4}6IvdhYYB7DDt_%z1zlF`B+4!b)=AICUsL35<JnIHo<3udhoC{e2febrbupPofS*JqFm2X^<Y2s*O6D?fOlGm_>v$#Se;DLKjSH8{ictGWW>u<%;2%YF?>mtEPByn*h0p`91Rq7oZEQz!?Z&YM*L>Aa#G)P~OP6$1E*L?yw@T2xb5_q%iWQ9)?qTuRnXE$_9+F=8MK#E!NF*Iy3GFPpn*BmJUNepLp)Ni@g@G>xY|btY>;)*x*~yY|ZpS56C2<@guG22(>b!?zeExM&era!r%6}aGnhQ!vp9IdF_TKao)?A)E_XJxdG#c5%%>0CNhm4gv*I96*%pNsb*R8(=M3!14DNRq-q6fWNhgua$!&4#nwm1a^vO9Nfx6lApbyXo>nynHes#<6jamRGg1?M+<2Av-Y5O~R$5i4qo)diKGKez9uI6sBQD%VAfDFlH-=@_=6a)b<6X4_G9<)v`45`$#4#TfiY^-uyI74B3xW_iLjOs6P_rSAUKpk8gdR4+oPWDe~MY^fy4r}L1*b;!<0&=8ek`XJee3@eo(3^5aEHf1#u`t2XR&LR&FHr8Jn(H0tc!PkB}8wwvb6fU91pl-vArV0$iNOkUsXf65$6+i?5Zs<2C=NKI#P%QWdeKF|4PF9Su4)YLp%0fQ0)_#%nx3Iqiz5&*XX=XRU@QI&jO>ws$<7qdnn|N%nsBZ+p37-`8R)F`7h+TUKm`S7JYp`!BCo%v|Y#av0_)cBRld=q)WJV0p$8BE4M~WR9Gb2bYS^59Vef?7@ki0y3oQ9=qMdh9eXeycg)WbEX-K`W2H9f^wo()3Hi@&+XThz`;yP@ep)Q8tmXC?QM`-Aineij<2p6R!^g3LoUKzk^-sB{@F1$CqEy@o8GlE%xzdf{rnCkwR;0rzAqFb6{K0|-<(6o-(=mp`zG^3kt`Gfa+qS(NT4z1J86A!?Z9gTAO)?gQQGx7^9)=w2d_u2D#sPSPD@SMg!i<?z99LtvdrGNxb?l8-5gW&lcm#zn{h-OV50W{Qh0nE1!h7QR1UQeL>o*XAD%LzM6VdO7cQpgd}jyZ7T9i105FPaE6S?Pw`Y#~24q-;rtg;8f}&Xeyt~?B?MQDwb>7@gh<U%rZm<d1s28%u_fF-qqOKVTzUaZV3U`)pC(geJ$SRz)&{lMu0+nGGBpytIy4Tm{X;#D%g3ff;N8{3?nJW!I`*MOaK?hfr2U<7>&^PPnR$OHx5Q)X`LB(*~i}x_W?@~2V+WSz|=;gE5T1h?a>~zENVn}<U+6nP^Nz^hLSHZF>&5sb`nR00|X03hLx@2#4VMb%?Wi~F=HIMII2ylM^?jnFR5r)_t_`M*pfI?g3g@Ws(j%>q!;i1R%hB~yg#!VNaQLLyn0-^sz}NeL6(Kk(yo<3IqjG&xVlJq7&C0kT5HUzy-F?|J!e9H%C72@(L_1fz^%mzGpCQy9cCNef;8Q8WO_Ttb)foOj{T{hGWCFTDLC5<v>g2UkHk{yu`76@0W>k2Y<PLA_4c8$cxW9Lr19%5(H8{iVl=BoT5$dRFpul5fAg#9Ulv$T>keEN`x%Yp6^<!;hweZ6(Pm4Y?tC+z%hgH=3ZgM5cULY5gt&|Vg$p5)uvnW<X3e4v_|0HT=9Q?>2w-*Upl?Ba&j+Z5xWlj*jL4<pmaX80{Xg2V4^SL){5&g;LhG2u=G3duYLvJ}Elu<lP*NF92g#GR!q>j3MK-k+`iy}kHpJbyIwU`Ds2L*QrzjXe0$psJC2P_JI`le27RoVO1)USuP1n-tAfNq=*NNZFGVouR=^&E+_Nj^QX?4H3i%(npUsJf9SNCs!!(Fd=u+>t`N)lu*BYv_+r^P&z4rj=qt#RMECEF;CK4%-Zsbw;$;nJ8GP16stR^rYKQrq{f1eAo5l4Y!jEef?ZP!CZ9Qo6!-c0XOsU2jFG!#(?YU!GY8=UCl-Oak<J8*_=%$x%_fJ!MHxODYTdyO7acALe_y>2w?-dQFVKPil~tPaAAI$C=`-e`G)I0;+o&f707D<%|``>2R3&P)nsF47u{|e<gXd3cOIT`ybG=k#;A>MFq;TqFT<eUI#-ym&g?WjI42X1q81XX6Jo+U#Q!;GK&3#Nh9Kk7pN6R*>J0V;PXq&1Hd3I=e!(cX*IeDMoCC-rFha0XnSQq$<fJ1<H@-e!NuAwL3ul>MdA)0O6mU;zpBJAJxkO$i(wkb0jKG`*B3+An2wCE8_XjQz{rHpp&K%lP4>g@hJ?(?Rb93^1(*XDvM*aw0#YGUqwh685*!15fW#gSck%X3;2o8CKj<UIqc`i`W_dLT@_8xJw2Ta&&7{r?_PeroysF#w3z;+*mPPJM;l4ah`g|~)EH!;9om30f@_Hz0>4e8iGdSn^jIqlUcYmb0s6X)BgH2znLZVuSlqs-~|IK+{ipbl-t1@V7OY<m6VRhmLvq#$upe@v6d3geRR-(;hK`prio`DVXw`<SKv`@uahGMH{v^?R>kh~8OWEPA9ip%?FB`<g0=XY>;+LaAd25Q)Im|*+;*o|LQ5F}(b&IZ<CpekWC57Db!OjowE=a5KKazq<IaN$0eit}E@7Ns(@pgwQ6MvueaX2lqT3CfUg328!5!hG`8T|Dw0XkhVaZdKoYX6Z}HL*7g`rh_r9j+}!Qq4_=_qsf?W)sJ)m-ufcSd)J(!@kO)FFLyE5@+6DXw_AQyLJv3l(8PmzABWi7XdNK?no*qC68$<AawnZ)B}u@xRRJFAi=pqr_7<~XeYrhB$8!}qHuV%AWC~X;_}vL-Pa*Hae%*|l^9)?kvH7ftkp1)P?+|SIB7c>sPNh?pNr?`%7wo#$DMS9O!DP=9Ur#d{H<9xZyFN(YBtSRPW|2o5T_D7w<cVU*d97oSxAgv<c~1%H|AhYbR*N3yXP;=~4KraTp+0W59uN}iTmLxlMLmcx`27`EWjL@nG%qbk*VIYDKpNau#~hDlPmEWjvb}T(26G#;jK6ku`a+lLr0CsV1JNd`*Pj%c50uz3FDwq%XD12laQaT|xx-21KqG-e4ID_MsmgL)XTG$gs7pnylc;wI1zEWEku~x==7?PhGhHcy7D7rI0lDe-A!ls`zlZc-QR$ljqMR$675uWXpktzr+;fF0LNH?Rn7i`p9&nP%ra*72op-2jx1yDs=e#J~O^l6Eqr{f^45aHC6w~3npD8-12W*drLc1~ft9B!!jmM@{572(1^u3_f8v#e8MUlBs#LTDBvZUKt)OVY8zI|<0{{7X>`<R2cBx2)K=gN3`eE0c#y}>o>_WJk<y*esvzpeZ;veb%->k85(zb!Xl*raj(1ZTx(b~shsMtSd5baN#+)1*3D1%1dLRXNDO!gKzR*Zk(|B{&zyEgBwTITE?+T+M;VT23=9`ld(hRTenVD#Z$bzMPzoaT9qH$Wb}b>Z5C*;=G5Y5nhD}2q+0OsA3Z0>&pwEVd4W%sY|p}O)j%{?y|3hx<e~xUR4l7w*XNtDPa25$itGM*pt?Y8mQO{5&mhECVM~D^J8gl!)31#F$Nomqv)EDSi*PMC^qX(^Te~ju+f+zVcmc(H>vifQgnZ$8?OXfrVufKFoi#7k#o<rjpIF}D=98*K0BrtK8ShMP=ddr<SqDwh2j&I8K$2-NTI!HyF|`0>eG+Os0KpC*K1^giaFgp#~az!Q871iDwT=2|IP5Ey1%!YEP?@6MwO2FCWro^L$>5;J?&u&<Mxt?>i*OPk0q+5nkYaSGZ1_sNcono>&jnLTU)^djT4=fBs&dy$~zY1AfR~9)49>p-lxb*AljC5sL*DyEr!M4yN9^#a`Szob3@Q)<cxy<mNGDlwzuV$Zs6;?CYQj+e}UfnV-FsRMij_Xk`ISc?q>WjtjZ%cLp;RlA{SsXL2B49E;3lC)OD?5X`&wRLQb|H<L%sY!BodfRPS~5n4K&f@_K=1dwnMZ0eppv=c>K`VDz|Ezs8xla}i_?$^B(iF%n|G{Hp<*QG)|5wI}z~c|fqwF^Cc4^lxg3bVY)iu^}*apiPJVF}SWydPqv$#}Rl+!Ep<5m?|@yr@}5taY*|~F~vp5VU8dG!>xL$a0zr*N}Qqx`Z!du?pfcMSz%;&4&r?pX}<!^W0}i7n&#htZfmIL+nv!FfDW6+(Di;BEsZqe%YzBL(86Z594f(O`UcO8u~yroI3*JsfJEc_%C=HuI3OgFUNsHl_=rqNhrUSor%oGeQc|Y@tIO=)h5luf=Q<j=qtUQy%OFqiXXa>jL|WEd?GA&0|5gZ4$YuZJ)?JS2g=H5@WIg-+dU|LtWrRNqj~0wp(C<})Xpw)C0Eg~F>MEr#`NFZomiV5|^sOw(YBQv)7aiU*Dh{f8LMH|rz29X{E;l}$21p#$pdRQ87-K^pi$_hlX%)0FgwqXGPM;q9qjy?PX!r}NX-D`B`atw2+fNfYzR#a_mc6a3oq5hGJR7IVIHRB5N3R6Rm-dYjxxb)e=+n|;_sbQ5JKAJRBxxO#%j0#f^G-3S&1^dg7~p~$R!HWfy(Jc1PpGgmZu%&8$<r$$bxZv???Y<LHE^0i(pH)4YdIrtHL>yiaqv&YF6ZDD_vVVh@e;t~$uDaygRwO7V~o8sE!|@iRXWV>p4z@r7~j%;B0NMHSY<5>&uo(tIl+S+tE~ACqD*>bbs}41N#9gQqx*z29vPQSEhhpzH^{kA2@Fi=_2HW5GDjfe5GJcAl@5N*?el#2jZg9Id-_+XZI<v+Yj?`y8o=krO_7T!xf&^=g~}^>@JMA!&7)WpLMXUN7uxM-Ul??-&QO-f2`<iIi)PS;{#rU|VvFEUb+Bp|ByG&$t+RZ0j0Rd|U|IO%{2g*SJWRX8#y_FuN>|gRm^L)IY~f5acI&OFq|33~h@%b+4PrPk=en^87&@Q?0&qzOaG+dl7NT6%b+HUC$^HC-lACX&h|(JS424;k*Zr!lan{@L#G`Qmj%)-`C|94>%SW|OjuBW^<0^zB6Vo_$d8w8^IAteTYXbv$RHngjjy8I4uRR(U*@ZAnBP!;8RGKIgW@v~;sE^nu){H`?)Bl)Zki-(>wB(GkbS5U#h}NNJ6ln_1*ZmMz2E4$U9Se^3P+=j<#HhVKfWnz`e~jZIEx{o2;@|=(qS%bEE+zgz(C|Xo${<$!C#n-vt7po5Q=|mx7scGU@hv7#*ww<Y$QP<r6N``r_z4-&FK;wB<C$)qyo1Og9u%+WgABB?J&4s{mA7n2xXcR~BR(=$g<8>cPFN>3AFm*q0-w%Kfe4fIAgk>kL<gQnx9p{>3t*FFQhHg@$+cB-xDh^o34?Jo<tc}XB)ED6nu<JZe_?nC)0+1St9+9S>C9Bk`Q^|sLAI+`f+=QbKxpxjQc(}-hC^;HTsvO)&Oy9F*i20jX=qV=J_g(09%hk=Z)I4M#mQ@4hO!NgL#Re35Yk`IAJLiTWo6{ikgQxXO+hnXxH@H}ti)vl{Ny;L_P4Q=8?!vBG}7Wc5H|`sC=i`rY=!tUklyHv6Jd#98vzwcN-Q)Ltk^y$MoRP!Gzw)bZLs?BgcDOjZ$28_+r;xhaZJ|^NhB?)aRf{OovzsM{<hFN<0LupOHj<=Mgn>$f3g7l*G!|6t`>KSUb}Nv{ycimP_JX2izGE1E>3z;5?dBi7;W?xt!_5k$X^9d3uKY^6#0!;5ZS&lNwWa+IHkzD_7UUt^z-*=7OG%b-KZ%?VX-<N5<Bo}9VSXXm)lCjOJu6+bIiU>d#mX*x*Y^Y=<Eir9P`OVBY#Au^Y*(K3rmx%R{f_I5ZB;j!#`K5Hl&z9vYC2JY5^^BTtT1ALu_(P=%BP`TlrHO5!p<L4)_dQu>1xtBSn0=BKq<*3oL)i5|D?hB+<J`+)5-+y5jdI;+8jQ_;k_znQss)fh{yPud+e$<O`d#JX*GU<G}~@|4;!_68vM*Y*TEZSMCBNH_vuWX}K|5mMCSpAo5uw;%S!jgU0@De6y$MB>3*Cf9XDG^@5@M<d@<R@XiAyBlrp`ZmpdOC#vZs<3D?GbBiC8{GH8+@Jh=&NlUp}HHq4VD*u#7n3c#9zA*nWpq8!@Xf=g82=cLYd>!2>6AQ0q1(Iz{M92tZ(zsy15Co?f4GW2qH=b3o?35Awq!dIxuUUwW!J@6nikOXma)W4C!j0%W5nz555HDwlA<&iE{*(;bUxvSu>n?NTars3!10s-(-F>8Bh`^F|;OHScoA`Abg3XcOpybc+RxvJ65<YR0?KEws8*?QF<exx(J3c+x=H05`-Oh$%w4+b#;`RlDxi8SS$ZrQ3*sZ~w1Qduk3n+3JHqJp+6^?G5TR1bY5f{&l(HvXSL?2ZtGp^>J2??tp|7>rb7Hq~=Ugg-IGnH~%qU3RzjW|3eKxBNaD1smMPL-iaVvTX|Vt{a^>z`uM6){->4Q1}RiFB|2uR~7t(=4Plq>5OO{q2H<HxRI3aDrbH&K|3?MJq+*MKO*V{=5+=E^%fz!~%A|7TClK!?5aHu}^$cg=2?K-3%?JLKXV47clDc_{H$%osQI}CLHWsq%G>S7A)mZXWxwhFT9Dx)FHm|+YOZppLshk-2@_Y(=*9I-RdWwUGojYvlF&~LPkYAuRuX7&?#UE9IFTD7l9i48sk<q{!hZOu$GxIuXEWyn3I&u(N~AY$c@cxaSJ6T=@A<?e9c|9w07y13uq36VOk63UUJTtoIB!yz5X@fT~#YOJuCItuc9j~-z@yLWn-+v1u!E?pf;aT)nwN^@UGhmauYz@6<02>lH}(QYmbI7o!;19Lr1tE`9-0KOCV-O{W<9IYDk+TY2^F?UL=r%n7(|!UzCh&Le^y?RIpdk?JeK{(I%Kv{x)8^Xe?lJF0#)cZNm??X8(Ng4R^MuKK-zH5Z!syY+z((F6*U+n+*_AuSX$FE<odi>9@@?WF7X{@Axw>=`(gwkgd_n`BMRdcEm|?;l#2xk#kC1YgoTiJ}56_xj6tR?gO1psuNQvvbN$K(8>xXxvy?i7KYk>uHOA`7~*?k0yIwyW-g;ywY%AfMRk*l#0~+%`(dc#detv+({EIuvJldNMx`F4sF{yxH0~%sfEHGG<v<LvNTCgqPind-p=rE$CiME?fCl8v13(E3;Opc$b@a-X%vb$}E1?bbYh!m4+zZghM60w~Qp3WYE<ILl@;b=LBFeU(6et)9fMNtB_5oRQVyys^NIE@WB3h#NLEfaZ*a!>oh-Rk2vRG9;)&<tHKZeD(4NRZ1X&JjQVM?=2={pN=^001b5V@Cul5w};_Mxk0k4-mGHpB2ajOa75SmUqo>0yyG3;Z_AXE*SuoaO4nF?*vzMk+6I$+u_tHb9Q|)hDl%QG~<jX)-C62BVa?YX5dFC%2zAedCsK4}i4BaXv+uhy_{mYQ;?r&$~d98!gJUgu0%FJk`t$%jqj#ZD?W;ZisG%r98E0In9s>nWdB|djhQ(fZ%dkY1)D1w0kV^vIKzaUR%!IvUgY}i=ul}?x1$l1-NV0qV9gga|gUCGR84<s82}kC`ax7LsdxussL3ZO^DQcnq3LgZ_QBt?bSajS6rg78x3SQMUgx13I}6?RP1~dN$um#_&HO1kgWyZuV3jgj8yMx091W?>K_PK@YpM-volv}y1bO9b#4MDE90Zc)nO9vZ*-v%81<E~HyNRnJ5owGGnyxL*<GPEZukx<XL~^k_O^~wVP92d`fc59LQj}RuY^-SRPtfP^2nThTdL_69a6JtgmbU9#7pg~A5JQQu_o<Iv>0xD5lZ4*Orw-$!f{*uBmzp|pTsox3~{|*0#pjO-xEce-=g@=h<K<%?hjjVna;kME@SqAIO%>f?fe&b4R#|YcEcB1H0uDyZv!whkB4QN@Q#7mDl74i?XL)&v!f65R8qr9x&w2T|J~L$`O5jo7xDWUM}g5B-wAbAIO~fXwPuOIW#k1OW4J~I2ZTB+5;cD@e;?jh=(Byfce!}vV9*HnrJ}vPY`Iz^tR0(~hXy4Bg|6@)hQZM-aexwFA1W{i)O2YTx^pqAkK+g_X5NO+3{SmDM(;&JJ@`8|q~jY2vjN&k+kvk`vh_WJ6df>*UzFrF9TCA@Y<Z=OW%1mI9()DwPSU2ZA|mR>PV>M3hNHf+pk}_94~N&vX<mP#1l3Fu(VgWZn7bAJ<|z?XTiS9iZDVHG1n1q~@$GiKR3f^>IBgV>^i94DF=5-N78)^d6fnTru@H8IdFHiLS3r^@#lS4tB4I5rk<q5ICa7x2o+fZP*XLDx;xL3UKZYo>e(Vk8#v!q=SqI5Xz7yiR`$#M%5Wza3@>shMDqJ(qaf<C)@ORt0t|BlcK-Wqj=g9|!CY*>%eJjG{3uM+$XH>@IFRQr<5gRoK?lh0JN@YoJDU<7Dq;cri42cv+ID_9f_P;)P(1x457v%MTlqeJ+Bvq43k@tv5eF2FrV}NA;bn74DK7K+}X9S0gIg5hqhq1dtKCkbwqP$=LoyZR9<c_)vMXZ;z553gvCJStUfVz~pFhoAA&M8f}a6uFi&qRd@@*x$7fDO)>AsmNv_EL{*DByDn_w1D6uWz0WF1ejc!MzIr&ZSdmpXMCm4DViWjEY+9${QFCEK#=ZpV0s}=Ag-vyI0`MFI9h&dS^4_U+OL{Nwn_ilZ$UuQ%-~#n|z^5L(4Y46_d4Lo6*|hsi*znA_1@vDoY9ra6|rFaI~Q<?I+|kT-pFNI@0>x<k_GVQCS{m;84opRBLylt0wd6N)__wpR6sN@omWydjZ#69frY0osXU-V+7=6OHGHH?d=F(06B#jlB=RhVLoT=-ePA8gJIGSGrk;T|I6Ih{iX;wF*O4Gz;-taTNK*#bTGqCNYyc(&&=U>k;<q=X^P415?62lZLs3k2reFP2&LB8V<Hi^K%Wv&yR6676F`0IJ2L1$lKi&|-egNpHzK5f+~5%sD=V-E88QW+;0`=8gz(!Ua3))m*PFQE><0n#p!%s|`1*FQVAC$DoK$oQ=^Q4=23b-IEbl0lBg@}mwr!$@5uNGZ`WD2<;;oM`5g|5Ks){cF!HyYi1G9gx{pa5(GH)Y%k|6H`6~(5|KBkKGz?{<EQKN1Wjiv)v`av)!JBd0Z*DqDCK5A{W9~J)_Nv9)s_W@k01IpUeC`{mxIBhV@A%+=dm;wDkUV=a5{D(yUP<dyhAGmaLp^y36n+?=QYqU1*68(5{`WmdxZ}C8j>Qz*BZ*G|>y=5XI`CyO$8D?;VnHN_Ap8{+G|8Y|0_~`fe+W()@*I8*ZHm<hqdtAQieLZc;mNR<yn`~`BYIUa1Qc6oiHKN*Ztlw;XLn&?QE=wHa%urxsTW3GppPOkp;^aqVmF?8lX4}*IDH><9mz}mkht(NM?4?__T_x;JgS6ixRdQXC<L$<Nv?-hyB_*K^>0(pK!@NM>o>>Wgl&$)%Dn&)el0%SyF7+%lHQJ+$_B365m^|@DBo}&`zw>viF;bs>v{l(XoBbnCT1o+VAtn}6?P~rx#@g3Dq(}#?^r!|Ms}#G;^$Iq#h`HT+QB~!xOvK}=f0NveEz#x9=Z##<Ld9j`lyZ%F$#!%Kga^aR@3E+fNK{qYkQQhYt^D*&Rr1%9n;?uP(#dl*n8$EBmus%<b1#=vGWF?9cXQ&@T-(`aTIsCaO<J)K&hA%ve||#{7(oJr0VXye8y=5>CPW#M1_?<+;~hU_QfnqPe~q(5ZVFXVjcd1IFi%HR8{J#t^3M3h^_!C0iJL)x-%mtQRRtZiarSCR%&x@Dq82Xu#fVufYpm7iEn}rps)@(4H|5t@`v1~1{(N$+8j3%z*?w95cVYFS{yDZantu|y`{Ue?F8Jpu#L-nM5}K6o3$1L8#%e_FB~grmB9*RtZCpq?!OLl?W$oBc7nfaRE<~CLys#FMOG~9(CG8hEB2fiB91>^Q)@^h1NCg574s<Yal;F{gqtWF?nOUpmezU8E2y`MItf8PJ_OR?~uP)L_#3X9|g!FBM5mqW;$NKSOjqcRK@2=eZ-CW;n<h}@BarH)!G9m;10tHp|+KL|e^ZCpgxqVeN2`}3x{BqkXxl~8>_yCY*nXpdy<b(OT9mjEzB9WY&R9s<zLc2DWa!k3Am0tm*>V-tLP)f+-A%$~5JAF{he3>uBmpQ~ufcfJVV4^BYQ?;BbjY`CXt4j*C6c^coKm#1CtHi=d(L|ieeV*c6N~P0@g{!85lAz`@etoKfS2nl#6ZQ)Zh@JjE2ypgxN;Z`YyS=g7X}P~!%i5sat;z0DN`{?EQs18s^|?@594S6pvj7Y-acJej7{CP+L@t>KJC}?DZ6;fBuPyr%k|H(B?z`vO%1R5-t+n3nKGM>PP|qM^P?vp(B#M~Cf8=C_j10VN+nGN%g<PXmLFv_;mA^Lkw<qs2bi1rHXfwDOKYnyOg4IIYydMA+bM32z7#=Iz2xG>|>ZdTeP;0gVS`Wa$Ry%!wK!5}Xt!;&jAQ4gp@a`S50RuRs7%{?MtS1;;JsV*7aKm+(I0h72#UEmD3JIC$ir&Y>Ak_>o$Y4<<(WxuCB=(fJp2LF!Rt#zh6vPHppg`E?U_b)d5rYLVKuiv50SA!7W1=9VgA*`_vBCuzh){va!vl7BSQs448G#2lP&G^tLJp?uGKazq1>>QSm^zuRPs~RonA!~^hG}gy@^Er#CnuQp@nj^8kV|!PagnuVg2BeDaDibNv8-6Zw5+t16%h(c#*WGOv_fM<g}H=F%=v|-xGeJ!8iA}KXN~<X+q>4T-F!OHhSS;a`!(TVx_>)TY)XKHbd+ES<%f(N(t~nMD7!CLR{Q@_A<?8VwK?pQiJLE17WaDN3fihc%gixV&>eL{B3P-6D$V8F=+pZH<;SHuO%nq^KfXI(opI6^LjfQ#GQ*HOY5jmBe|;(~cD9uVbo$X&e}>Xj0%U;|CDO_V^T+LYEY54ddCF-jJTY*r_ef0OlyGF_Z-rB$IE_<k9gchRs$#CHl$+wg2Mt(-2CY&-vYKV01nGW_cyv#=d6YzV#t1897F0q9in`UM+}Wa_Q0$sx8c6nbrc!az*n+V&#<0biwVBplhPhE=KbrS-y{M{oSsBRC%=q{+Ceg(DO9`oabT~gkI60j6r);#KP6JK&E`*d)Lg}Cx<>c9Bb@!sl{^~4jhL?B7Qu>TurOyxM-g{rJ2So@@pl)W}`1)ki_ZyTtZdg{I-LN_ve|6*{cZ~dZ6Y0i$(;a4#L-w;wG$q#!5Z=wT`Jr<g`s$uz?8x-ntnT3(wZEm5@9!=CgER9Irz33VE}>ShjqiwYW9bInklr>b=^J+tuDwYYYY8LBkTrHz?1QLI={1RRc5FPpMz^(XtlXM|ayQ<PQa<)v7JK`ed*k_jxiN*^H)DJn(#^E0O1TX&=+jw*A~6(Mlu+&WF4TFLhRv6~a~T%fjPHF4-i8-;N5;)>YC~`J5{*VBNGnvd`(kTo^YTFOwO}qY*un&JZra({&8QX~$ps1#Cvv%H9u^msX5jqSxYSUNPnckrf;-JS?VVxlQ2p>Z8@W}!dF^n!0b-SsMpA--f@Qj>=9li?MtT{QySW(S>(Y{4?p0-h%j)p;-j}Gt9EKe~y=6x`NlxhUdnJ<!vkKL?gz|O}w)W96FlMBY%0V6NJy12n3<_Q=f>hjMJcK5J63+XeU8TQ%Xa7HapdR3?+Lgh49t0Aaj7*xum}Jsq1?f{TEbe9VaYu9@7iM8$0hLe)a$N#K0b&TcLb#P2s715Lb#MYqB7{S*7cK--0X^!8cp@hJ4f@^?gxuihaFG!tL~KYf2X~AhAvu&oNTk1Tagp!7pstB71LBa&)L-lig1~$sH{?;3ydfP8?&g_DMAA3AA{H167A#0u)@h!QChA?TfidIPMZ8!1(RW`iY?L?o=Y>%ZrbUTSs_w>AT6i0Cr=;@|D(U#B;*xt&+=Lj0VI;3WYgxsxIHFnMqHN4{*>l;ohAqzH;r5P2<9$ya9+_kY1bZ|B&55OW9M6gf`fLr8n!PK>RH!Vz*P7M1N5W1in@D05+9TL^)M?XMP*To${de)B*QZRKvy5{}%f{K$N(ud6#D+~2@Xk{`64gX2mc^;i^BmbaD$eN^^!UfBa1OPyo4rQwd_K-C9vW$9y1&mSs`yaL^7L$v-EGMd+4)%c=KHfc?q1Tb!Vwi;8&N(|L4ll@ugAht!N&Z24m2dQ#gWJsM^P;uW_0*m_dcIXoxF1VWIk<53}jr)O=@a)N}KVB%#)LoZ1$+B?#r8)cJ(r9Jg%i&P0H0YQf!oEch236yN%(8Q|_g4GBeUh8k4y%SLFjIcfdkxm;trJc}vJ327Kt562(<#NR1n8%p_IgmR(JzyTXuh-4lkF_WL`g%7=O2{~c9_(V5x`)deVA8I9IAD_wV)liP3J42+Gr*{!7Jo}`e0j1RJ5OX0y@Ms}yxU2)#GO-{U;@2ul=a>6Get`y>tf(k(jvDKJ=UJ{Z*e3@^^1phJfQUJqRV-wS)2hTN2JQ^b*zN&UA!78Z*s5IG%B?(Xj0h2HQ92$@a#Nl`_7>tH#8mS+YK}b^yP=p8rmZ&^NR1gd~;)pW{l!1X6j5J69d&{6j0LJU?Xi-Ol0uMKDWGEIC2r@(aM)zB}0r3ylO}mIPWf6C&!M)mArvI&S8$~ks-VNEedMMY=WKQciGZ<D&@l?}M7LtkSl*a|st-pnt2wAE3Lr^j!fhfB1LJfqQmE^Y?mtlj(*mmsAqwye$fk@|bzSvofhxq1|MTmSm;z|_XVgI%E1(+cI_TU2&q7;E!xavz+Vl3FEDZiO5T=5F13}a^q*z7kv?^&Vjcg(zepx1{LX^3*yY*UHO302zBU<CJRqq1>cBb5R;QsfFg>LTqaymy2a&`ZVOz<0Y}SO6EGKzLhAgoOUUF$U8Oanf8&cP`D$m1u2rc~<XXqO+Im;2&pOohZ07t}P7+gbWyV{Dek~gfDVtYtzG#@iwE>a9>RzhHf$YVq@ggGK2UfZc%ELqm5ZX^3ibb3RWz6<D3Gk>&Jmp$S~X)r)Gv{9pa1lX_pZeUB7z0A4G;vlex0{^kYcIAFrUvIrDMHSvk}jrO_s1$iS_(Vtk4$nY-8f3BikwkJOXp#e_%Di19Zi?@CgEsW}eI3sVs0#0EsUS64Wu%UD|{$ay7Hxh^Qy@Ke1h2iSgWaSUx@|90@;X2>L)4_V~)jSFI?+F<jA)Ju>Zo)o4xwSOB-j(3qYZJb-k<1TTbMj=j=S!D{zjU^b{Fn=)0QK{XV>osPV9BPR~P-4iqTSvKJp18B715S?POM-<gwcKJDA{>j-3l0N!)PlX<Kn<=5>H})zVr6N74ps3}LzaD|6cIPs)#`W2OM2n$Bf#|byB7yAe<qSi2j=O~b#h!Xs~fQx?N3P%SEO$?hxt#)@F*iNlG&0DXYu&1Ako{F8jyID-$BPkgR}zg&#x*>`n!shbsZL36lpbzEJ$c4cQHD3pL+)&$ZkdOM2xKyJD!MMDGqK#lyejgHz^TV3Vqp@Ohf27D45-B6+ibt`cnjys-cAq9`Cp-fZ<=Gl-rjjS7ot*N;p;_VWaZ|Xw*}{)DsHJ(tFT|V|;B))x@8*gL~{+197tyLIDmY*l$A*C3iiE<Ed+Vy{>7$@k9O{HzQfuS!Gd@<cB%IClrE1;0hs(C04n`X)DsVXy8;y_{l@02Eo>WUJ&CdKoXALciq^LJw{-<3g@l{=-Rehc%%#4TDXTr%5izF$jEsiQjI6O{$DigGNA=g*)Aq{r@MLj_Z&Sbge-=Hl|Kmr|2ZE3i<Op*eLLERL)DmfPQunGfpsJlM{bXb6fi_v>4vi|nK6^J^rSc#xgkpCPjl117R2naE_-EvC(F7Qf(CVlqA>aEQQYktRyCu~K!~WHS!B{Zj!xp6kK@6^%E^6tVJ9FUQC`p)0mX*&cwue#Trt_(&?q|XsHI~8n7YzEk=m_}`I;p7COrLX9w=fkxP*7I`i-hbMB`5Si-sA&^&K7a&Zny+-eiw_q5*IF^heZA*#tz@M1TgY_baE_MZ40_p!eO%FW8hnUnLzK(MX6uWxY&M)@N)oSQX;M+n@;R)cMdY+ZYhCiC#3qDhEVG|Cq`Sp%HK-w_Ga?E0(8-DB#lV?EfqW^jxAjuhnHZc99hCo7f4g7R<>&$m6E+^PHQ_LQb86m+bqfPw~wnX<LFHlEkgQNO_xij?h;g^!QJ^LjiZg5z{1BxJeW3c^-$2!gl3HzF;Rw@3hJHs6P$G?c0_UNV{cI0eR?*FhCqg#q%H{8S=nu*c}O6!r{DvSl0B4$N3$9%9$@cF9v*2It-0hQ|Or^<Q>Eu*v7*$2w+MUHHiCYq93;fKMMvx`ZMHIw*~5GrvdPLJ7!&|nBi7&T{eC!?uacMQ>CH2eRV|CLNV(<XI|T1S9XzQ(9M4i)dg*z0*sGOhO&jQEg?e1VlF1=!CK=J{?+0w1p7$`#8N#KNQu>=Yffah2r6a~j+O+5lc7L>h-_G)7>k(^lOx%%6sA^tM~V(QMB}?gh3%Jz8eEsB&>i#uNDMNi1&Cny0kHy7)rYxQv0-OAL~ZkHSx`zLMaYJZpo=f(wyKQGoAd_2qS=~7+Ka`i0`u!wSeI<;;SI-B@bEFxD{={I?ueXBOMkryd43T+wmTmYO0A2Jgv#Q^UOnn-_n0Z)Fw=YTyBS>8YjCQSURm61l2@~?6l56oBMKDOOl{RvzP%02`BBJE3u^#ded$kn6>n=!J`qF<7dSX#YZ*|4v@%7PK3+z6!8v`qN1LJoGg-L)WrukM6~iz0!Wr+#XYX1n!0Z1!<CF_Ka^w;2AF!AN@<|CqSRSn68SlFGZA&p}>(3r^uU9Jll8w&|u6$mwt5s^%oh*CHeE^l4{JlF?JN(-}?eW#QW-<g|CZahRmqM(7y)^!VhS)x7(K|&wliaZJ5uHR*SZkS;7Wo4<whpU|GW1G0LTPkps-t(L+`3>Pg*ZsfwGN#v7mRRl1bhN~9(9%m!bK|AvT8MASg?hX3^#&seFaa!aH5kHsUYzd75E_6kEiHGj6FB2tR_jc<aF5)*59BzlXJ<YSyAZlZNOS%ao*@;`ULWzmQ>r@CW&e!8KlAIDB@f+0{8|n9XUM*vAzSzboIb6Ws(dpMydNEITS1Nv>5)yiNRzF?GRfU<`gU!4YjZ0H5%yiW$=}ey4ZsVX-=92a0;Jw+QO&CW|t05RI%?DghLTIY}oDG!>VX14?wULtuqXHx&$Oj$e}C#azX|Lq_?ZCuPm-DQnRQd#-)%WVKYG`KumQ63l{Vbh&qSa)v(?lW3yhXoqM&g)Bg{<iO()6IzLYe%jQ6QtC{P?=Bcm(_^Dv&;0HXF!VeP)V48uQ6-3SR&5y`SDjvgzB=r7%o+BL&PH9lUm`~5bB)Fm?q$W`W-)ABEVLHEQ7B<)4gQtc5#$GdgSaS>L%)nMbcPqUKeX8b(@ITRZH+ZGNm|$!tpOoOcK`<XY&5sHKBs@t(M4n<NIS_qmSDUB0eW6RE79$fTZO};Q)1Hb99z<Rb#fWJUtw?p(2E+C7jQnH+owR|Cs*#oK)#E$V_+g~hJ>Vw>FL?EFi=C?dKr1m_)5flAY4H;Mba<jpxgpuNMpL<Esm)H2P6G(49qbDgdN^+p#+6uGk?!FEut%eF04yeg3X2Znh2`FgCE_u?pYX)H4AV0x{}z_#9(qAHm@h6ocWNQCp%>krKvps;<=<d2$wVs`l^MU;Gz6-0Dm!a{SQpP0opxTJJ`>DCGvS$*{E!M`4Xk+Tg;P(7|E9XnAFETrKGID$kETaz)U?ffaWnisSvsEI3>`O()%WaF#(@OT0zqhkpXoJ;lT!?h)wgai3x#$gVzRRwT_@J>`EN{UEGSaEcu&=pyfGq9hv3h-TryB_f0h5O84x(vf##u-BZ`v~Wib}Y5uHE4i>034duTp1_)%V2M-)Q#o6DtaJHRb7MDCW`jZ>Da6Udkp;|mlHsTXKALs}$=)oQC=X4|@pJNZ(t4xwI~4_W7=OeAK$+;S&thch(I+0@GagkE0Xs9*7mPzmoPCDmu@-@4w*mlk&f{1_OH9`Qs8O5hY%tnDIN${e}jFk~dv_{s+a;l-*n+9J+ARyjw`VF6pAYbpYnM65^~7RG6z{+tEyMJY1Pc97ckU6s}WTbsfyv>WoG8j~`4Xlzg1d-TH9d~>+*U4Q>+qBu@+P^FF+>;or=)-DFvh4G`jv<Z5}3vE??A>9Em6rW|=WZ57sDLg`OACT;_X94fFnHr1GZo~F1G!G|XVi66*Meva}vm$i8%JKnibrk7!5aF6qQZRkU3vuwbG1}N=w}1*2#$4AWnF4ejH0aP9{i7vy3EAHt<8|m1Z7H0l_5~hd_rD$K@{1WTY>FNZ>BfZ2ty{0@U)ltNRfI!ZCS8G&rjp0TF^pIWjG(HpjcKB>0kG!Dt5k$;hD}E>VG?)Ic-zS8fk@28o!Qf2bb@Q3RL}9hqJCwJVx_~5P7Df!oY#T~-bT}bMjQc_$*I&I4pL5gs3VN(b>SO%J4e-+?f=WjzdMLYCSi_M&=3Y0gYGqdxo2ih?Ew){ZycD%vO{)ay3KqKUnG94J<OITDdNL8*B@!M(~dirEQ|}aJTTDg`CYB@HkSfzmp6}dw?)DNX-l@q#fPK1+oQ!qszyrzGmz990s{l04a~X0=6rl(z9Bk|Mg5|pRz?>!*|>+wibfahVfDguCb1Vp`Z*gXmg}Iv2QULR9vf_{C-W_^r29zR$1;9ZpTVEiVMO;6>=@fgJAKBBSkr>zEseqa&zk**>vYey99VS{@Xj4=u!-EoclXstN^(<@T2gP@zj)@A0RvjsO=}9!b2<Fy8Df1qLWnz`qTiK<2l(a<i*MIO#%?W>I0E3+<{Hw%z+6@9>Z`>xx0Im@zGR*Eo7hLM_Wug~QT3uMiW7HTx?H&Dx9s<9El2pqY|R0+Iw@z`bS9ZU(x46l<Z`KuD6C&mRwJz_S-&u(+Q*M-kgG*#a{CIqZ*!<*0E6!<(Qj~p4-uNrnKn~us_ly7I|gR_SV&n>BZdi-free-ZojM9Mrw4mF{$+x4Gt9e+AN<dpm=LMlXz(lTq8st=2RXq$FcICe`ZO1ChPZx)_eSPka7!`Cj>d;AH4(9qi(~;cNlT9=2fR<)Yx>mv1?W5zs-b{nwJ{PeB0ECi**<I)v4tPu_){vqfZnL!^%PlaVYWUO$R1<&ahA|D^;`r&3_S%w|%+`5b`X-zh<;ULljdT_T`@#oc!(0jy5~z0+4FJ?*RK)o~t16!Dj*Qink+rV(XK2k;Z8EeLDK5mQ$FBzu{l#eI7O8u4lqAAPMjZULQ&8Mp>S%i<IFWU*DDbWvJAUK@<5gjtLT=Po=LiIpFr{GPG5`f^sp81<!3sO%`JtL0kd0`WnT?Ya>L}iR6jFA<R|n2|F80KCycIQ=Znbcxnfl>+|ameX6s?gjY4kJfcUbps8q>QI0?MrdUhFB%`7xB3cu7kzjYauxIEi?9iGAk(+m*zQz!#v$Yn<?q5R;)kwqMY4qw?7pvHGD-<Y!O!!iXvk}o_@z2|khFq5HBQYSEq#ePf$|p8JrJneURq7<6nn_M`!z;;oi$>&&+qoWN*0&abl8Oa|vth(wopqX=T!XO6xyZnZ(!ab_ZntY74z+%S$np7nDB#;D&n0nF=!Z&zuPVj&r7d$1KVbj0Nj_Yg9VNSt`2kyp`+;t0+92BXzJqr2FgY%xeJ&zeFNGCdp5})cm@47!!A4LKHz9O{8|h~hpTD9zG-C^21&KCh2$}#vHLeLx*iEyM4?)-fj@QuVde8z|k|Zs_6qqVf;kOsOGQ4g>pj7qxZeD*bY7T;B&&gic407i+(x2Lv)a`3{<p}SEP>c%oHI{@*Z{PWF7?VeP3Ul+LY?}q>?SP1d9W=rvRM5<Y9w+>B!J-y(*dAz?ih@A-5G3GvDkqFviT8GM%OZUT=SH3hEJ4Ex%LsbBTQ7IQ+?p{owJj|{Dn{s*<<+j8UxOE%j<U<nwbyUYtmh_I*lNr|rUX+`sJOP2ONaB4DQqYtwRSO5{j)FGi#8CvoiT(N)+`DFB33z4bzlLi0WxBiod!J{J2l3<<ft`t^0Zib(*0oy<|kq(5HTr@)Nm@A^9~1krEJO+TXRZyUjwAiVDl>0vW-y_!gCW*jNU{%9g%HNQ9PlafhT`JAEHq^bIC2Th)u$0@&6!!q*N^_>f|l-OpWIkV<_QfvAj;r0a6shsY0_ym(204I%IMV{DO(Uf0g|Ve=w&<qS4!BLiY#&Xl_vjOcu)dbs-Sa>Uf1E>x~GPJT9MmE8OihZEXc2J_lb0(aQgX1P;I9L}~cY;L}$(#W07JMG-kIc4g628eY@TPbuOhU?kX!*{uy{`D2(w0vLjY$BuvK4h}S!yB?%V7F7MCqXn#iDz>5<`5FN52xXqq8l`kR#rt$0<>YT^+qfJ^o|iVLVU235n{i8`^r=R54ud<x_Lj&TXLjSP^%NK=CKW3?Vty$j2>gd38ycO%-4MXm3OV1p3vvhLr9R<Fl36y(F;b+Lz;e(SMtQwUcG6$~B6>nW>;gpev?+W<j8w*YFl&p#@>FJ9!2};{Ac~V+&$E@}M8vt|Cy`Y~YMCoSTE!tpYq0&#*U@UermL(8RO=M<T7HErz`bqo;^YT83M?Ih;lQ!@OccZQo!sik*NhUjNwZ<1p|GPj;R7nh@ryESz8xIUssWA0NWby{F>94xurnvZ7l{s$E6<%5>psiYR@`|N8VwBeB6x;AD9*AMW!J@Uf>WmE)zBhlG2a{J4(Py#kw!_p`Z1_dVsO9EEAl&pYR944EIJL4MU64hgTC){k#yBefhp!4wbgt!mpKpj9(=dD5OHjb-&YTt{o#CW#8H7xzPj6u>Xs%h)369bHA*;`RmpGERoCh~VaNo^w*4bouMK7{%y?c$);vk<X0Mc=ct?_2U>SiV|B084ePk9WofOHUAHIfwOpnT(QudO;Pnik$1u({kN+*&v<!LIyM-3whfE~plm^6lmWXLWq)wt3CERiCw6^OXu%%Ee&yu`&Jl(&$y@l@dK3X5DOz#UmI(!iiYczoc`6hR80%DMYCR^=!V{(Vwh+|8u6=O>=Bs1=kDkGnb4;d$gvLZkQylUqb`MKoxH-OKAP^PUOlaKwg;MNs5Havlnj=gf@44s4$Td$q@2!}Gkq_b~TsXVv2uwOt1oRwRFVW7kj!EDN+*MU3H`(I!@$xmlZa(FV$xqM#n%)kO?Za}w|c(WjieukKUCKy@bs%RL;HoW`d^+P&<|h##Ejq@RYV$u|L@%N08g<;7i~-p_A+bPL=)c$iT>GwQFQtI`->RtUmj#iP0aMF|jRFr&0qk#VsK)mi#G4QQ_t<t2}Tt3d(AHp5IZDMzP|<>VDT-M!^`wF^HeH=YCFevQS-;9PX(^kCm0hoxVr2{?M#>#vi@N`VGS5GW;BscqPgAK%%*Xh1@_M;mBu+Nz%wH7S%IOgI>d!RO$dEHyn7ExH{T-XGCkP(1)JHa5^-!!+D7@7|^&%Q(`OgXa!?Z*kOxC+C@m!@vOn2C<NE6;6T=8I?#HF+97V&qfnK7ZtOElAB}SAitn?;$zXssE%<x&+KP_k6IsgZ&|m0IJR)x@Wg0*+YOupf#-MOx6^A{ujlfFJ8vdkc8C^0&j`}Q7GVtP<yB=E(m6Nr5St|#h>mKpdqS}bTyLipCPk6CV>cfhUp)59=AxVN$|JKw3oh_&yamzz*+I5`gGRZoA((K}5meld^VThz-e}pC*D7`B@p|I=7NnpVm#m=~K3b;npyTCcvp$w>3Zk&mL$DyL${Fbsd&C>u?CVR`lSp31KY&a3;mDe0{POfX(06HlfUs#J|HJA~u*|$*1Ai||EhySwV@^b0OGX7WRGMWzmb0M+3o;y2fe(=owljg42*zYqM+z%a2Pe1Vie_F~jd&VISkWKE-DONn-+{$R5)~oZwFLa4#)RkO%B8`7gmqJrWyL31vkkVU6bP&naAq3=)@CD)Dl9kz1eS4td`w9JI~g|>L3Sy$P8(31347kw8!g`kOJ6o{){c(dwx=Ay%8pPD9t$2xNKqCh=dggru{FsR6EUp(M5aOY8x*g?saU(p&aYfwTTnO~l?w(QwM?b|R9QGGp87~s3kAU-d`ha8E<~D<cgBP3WX*UOE70FuQbxlqEqeQwV0j#?8A0k^!%X6jeC<CbA?A&n%s;+XK`CUj(=nGq?qZ5>s;=f{lx;&4(*a=T$JYus$7UirZW}IJy?_QQxx_Dy7TIA-?oYrHdrt>R3PMD^25dR8_An%3u$cCJf5v{D+~-3#7Cs)^7hL%^r|aQBvOrDpt_i7)`8V!dp~#+c6?D0}*<g%;%4n%rQt>w<6LTV#m|tXS)|D7bM;;nL32*J?)h*|`OwZ1Sygu2F>P@4p5ad%2Qh&8g4p+)JL#B>tp<e4}-zI_T4~Ppg9r}usPME1MP!>a6OBwj-nmC3le&+4{nu4xstq&mjN2_@xMDUBplapTH28qVc<5>~1Yi~Zl4&%U5OGHu*G94fV$#MoxNKU-vSkPG{_3N5VIprC2ukg(}vKtOnz$YQ89$oBF%=^=c3HRZ!xuXYKE&43E>4Fy931t`+b61(J^Qk(CdMr;^O>Z8P5IalZU>1MNd*MT7@~+R3-6I?evjvR`;%wL(vhcJ%iv?E|COh@^0f~Mtw7es#+YR@ylv~f3={(OsBP2MIN1Iy6*g?{g*#jO!?mt5dPeyNbLDa#KnX&8AI@~tZGL1h3aLBP~ry4Y`rB;F$OFrjj0fj84spLHhCg4i7rI*8+hYMGhgKw#%;A85J%2Im~j&YzWyYK-baQI<3_;n(dYD-*MewAJSvaj_5*A6yzm&$n+T<*j`AYl}H)}Lx|sbHw_c(cFML-(ecdgy7H!UM0rB?P)5@2pcmM4B-7r<wh}8h#ZM^pyM9<r$bEw(rlstKC|7C(Uq4!OyePmF`w|UMLvCp-a<K1pO5m$WCVuo44y0{FffBjl43G+Jo>YaBaguH9DcSml}KzUF<kKx$>6JIKB;$`nycJ=w$;)z*scyRzxqc(hyVZEFf#(j3xN`)!`Cv;)>JSDKwBSy8=0JKL0p}Gt0*zo?%LaLp-DzU}3%(Id*A&g7B=DP3U`hXf~DW8)dQ^lU5@I`ImH)qhj5!VHVc?TjJJ?w|0qy&Iq<)RD{5!pC*{*JE+cSwp;tKUFC7zHl#*!5Y@gB+Q4m3V|!=HiGkoH9=d1hw-1#Som49j`|L?BdaMe8sB%F3SNwN4s(V+@=`1vm=LA)ZxuJCqR3}iYeWO|sKzhi5R{htzoUIr9UfQ4L_|=;(%d}v2G-x6NP&{usEL7Ab;IIRGiQHoM8!cY70D_v>Y||#ClFtCY6A?;ghdJxe!Z0WqS7315b44`Yt)0@5Yi69UC}9xd?S9rVfWC?;o3iA03fxUta|m}`tA<r8`L<19a?o?HO@@RfWTUUJvWBoz^^niJ$H@`DF@drN`ww~o6~k?E96*^0_Q0L3I(FPUb2C`?Vl5n0zR4nL+8`ylNe!%(wICC`d%f6)M%EIucj=Hs*IcvDp!XW|V2q_;Gn~WP*fxOZ!|!I~1)qu`K7Wx9>YNpN?JbOJ;1K^H>w#MF?UwfZ3k4D&I*B~21H+xG@#Qa3O!AhS884->aYQ!G?RDMyUMN8GGq24O<N-c#D>u>o8ikK>o<+ve;v7>efu9V5y(IApH1XFLUx}bHN{0woa?#>ob8W?gAsuvpT?!o*faF$+<y7hE9{^jTc~_woU1`(Uu!t$<r!zxv>%56Bz07@#Ri8^*rtW3=b<~HV<zg0Rx!zRHr#7a3RMP0Fe&R3_UNYVtl<Ca?A5FzoA3=gyZX@|g88_tF*_m1W?gi_$k{H#Qv4P$HR)gU5y2FwQJljt(iz={@0&~rs+H=EG`+WuaJ@f#P^Eb2q&W8(c7zFypVfj<buhFxo-ihD-z^M`3Lw0zkO-}1uT5`iByD)4S<C$^`J>Tm)3+bQSJP=y;Lc5^o<y`j4Kgur5UI8$S>gch^#%RJ?la!nFz~_~wCms0FO$_u5C5_g2fXTR*<TSxc+?h&z!?bu*h~w~upF7OT+e@`HKbYCRS5{oaDja|0Hp5qzxUDiXgNqyM$y1Sd7jX31lpMOcolzF|P1`xC&P=$UlIWT0fU!;plKY;7okU-7ye4M-fL^Apezbbbm}F~~|CVI|T7W%eXzrdhtmu37BT$^NNnY5|A>kiDk8O#+4Rv8?sNZT)!7L`1KbAw5svJJ$4$8s}OpNo{X=ew<r1FaDfdZ!S3$8FqR4<yccaO77Q|0&p^PEtW5q3;Ci5s;A@Rq<ORQ#hjqCFIlCCD#!>A0ifyaul1k-U83gm;TIPPsm48;fRH;;j~3iB7$$7_62q(4g&GM#A-kp$e=gw5+d<D;q#(n$y0Hxy&c2E^t7(N*Zgt^sKrq&-Z6v3AU$&{6*L2h<>))p#4vO{I+Rvc9jSM6DwrZj);U6gS_@HzTn6W6XZ#YO}~=A4H}t{_AMgvuV)RfT7<jxj*(Z2&B>qCWDN<#Wb@*UGKGi*tS)mWtpsxl4vPE(L_P?@APhKzibxVPXe0)`b+wp(7~XdFcZtASXb{?;+fQVEyDVKqiU)alZe-U|m>v)WgBdcq4Y<rcr{%lIaNKvA#4Gi>7tasl-Yx;b?X4_gEt9y3j(^CdGK^~mCx$|zp%A+t#>LB(34-Bj!FX+LpE-_;!sWy67GLsnq`<KZsiZ>nl{L`^BU~)SQd80?;#i_c#ulxvv^)Vk|JQ8>@@_{KO?KgzmPOOPc~^;?rsQSER<rexx+5&7dx)YZhNi*PlD22}Tt!wjGg1KMXMO*F$fOR7Z8>RJ2gk3^>$AzC2oBO_3xntTl8PtkDGSxw`PeY&3}Z-1N`~0|gA##M(bGD>@?QJwISX2REM*jJEX<S-kv<GEeezvf4yXB%{2)=OA4ig7q{}$QrWbQD!CK8S1(-dIQ>&JZtl(s6<Eui5A}Zo{q3O2ENRKiZdx0;9De=m*+PksQso$7`U8`TD!oY4Qa{Vu@2^!#Q`L^f7fvfAF?9-JaxP+d5I}oW+rF7lClB(_ih?ICPYqPKWx@~t{IOQcOdY(Kx^}L6q0l4o@_asz%gW-D@7<6mA!t9R?jjrT~A{Hlo9)&l94)HKCN!<qN=Lqjwgr-M4XFQ$!oIz>5VB-fOPj9;q)0<9V6~PLgLUnctRPKUUkfD=mcedQ9&Za6Hr`gA>1k{5nAF4lB$jV8In6I`exnKBG%5KpvcGx+0-SS~EL8FQeAkxFh_BHW$6vjb~_LO|Hl8O1wLp!`4SH}WpVSx)RskpY#4aGm9|9z0|mHO;E4UrVOBV=M|MzipwACldd0U4#sS;H&huTu?fSL$wYAG-J)*g}D2Ka=T47`p&}+?IDWO9T4Ab(zUlIxQZBGt|2iVazS9L}DCwt>~27$g&z8;3H|2bywTReeLeA{SH&{RM8nI_$tRWJqErq_(GJUwbXS|D|!NJA-X9mnWevsYj+Z2h#_6+Bso7G=%Hk26l&VGo{L7%tXK;0Y693}YxBam;~(oJG}Y~~l3t#$E<>HxWwWg+rT4~2v)va6&HgjR2TbGXZIe;~1C%OB8U_(euYwzOcCq!l)T9ir<y#0EO%22grpCgp4t9mUw_VR5GC24?@kE|98sC})*M_B8@`}TA<)x7DkMh@TBhdCU__eqR)Hrt;?m|2q0k^U!HBDhGMk<P<l71^fXmQo@B;{ilKz`r0qQmYv*TvFzXfk(T?F}Yvb38xFn&CT`^N=~vZ{WKfu$_>euls~%xY*!oTZ71MZiU<#)LmjN@Vo}dc|6RXZxWlVTuW|IqZ=m(^f6Ej+&RnlkLmd2l*C{ZOV9(kqPR(vqS}WkK>Wdh`WNqs*puLc+E)!a{di>_@}4hfKr{N^5}yOAR(5=x{WT2Q1$2NAGE@ynbj`wm)^R?}+LyS9cA*P^b3~Y{*G*(XG0<VZzKte0QA>SO{BPa<0sTh=lAono`O}1Vdh=K3QD^gRacnu8u26zF0g~P(F!y%K5drn`?{NoF6&Rp-os^Ig`J!dqaHgMh&<LRGCDm#weTaoqtZYx+PA$nrHfOOgZz3*Q7vl)Io(2&+$SXi*4@=@m)yjUpmjLV}wLjosIRsQj&9?D#T@vX}H(`Kujc;3ab_ElEWo{c@aHu}PMUt5VPm=@OSvgPe^tW8(!PWeKgH#RZVark&Ow~Y({Ya76tAb0pJf!}jQ?Tp%g20C<nTo_2dbUx2pvzPp)og_h=dVzT6J2qqRB-0~#TjHY@GcL>83<+X4seE1HTQV?I}Qx_jZ=x(l_EW(>~k{dsXY5`ycUzh__<Kk#j^~Y`*#bRw9W~m#`urV@4E?1Z0rH<=1`@(+-AkvQqh4^NSM|zO9-h&o|_Z6#+<a%Q|Z@>5)zGym|{Yi!hzENA~Pm#@b<wdA5-V`H&l?F)_W=Fkpf$1&YaF@u1Maz9?2$=mH<r-#D95!cX548Nsre`T%wIE5YRq;{QJ9WE9u=FYchql;awgRP+TD*K{FdS@Bi>fZ9EyxN;LPaF1u5k3W|`;mXd$zg_(V=f*M@f-kg5}`?%db{8-(DWc*uOjc45CoA#yOXUg{GzJ!HNqj_k4-lbL>3_bUKYWqWMiMXt1CJq<o^@L=C0$@J#y-oKEe8M}257ZmN;dc&H(uezU_}}|uW3WV?^~aWNs>G1V!KPanD{&&Nn-AI%r&8Ej?ZP_<I`^pl$@3Y{oZV{FqNtXFT%yPad{w{S$4z>c`Dfy?w6QFELe={)#O2^$^0!KtH#1EcA8*=s4?fLfaDC!J@N<BJ%usVgG#IRp2@49pQFT9tVB#q(@XW2K-%e)FZPo)RlzsavghPZ73Xw_U_R-(U*3dW_`Y+MQI675ZpSfNEl6N!jz;mgW`U_YYF6LQl8;WbBn|ObLG=ah(UZIiW73g|`VTej)N?PQOWN7MD>o^=k?+dz3d5}b*z`=f^gJ_{^&y_!f<@v9BcCF>*C{)bHm}nr_PG@=r&7nkvH}FGJ{*5r@6sbq}gWkl;N(dDOu~Ahl_xm->B2<?Ls;~w@BQ!2P(3|mnRTR-#zD=DiF3Lf72~$a_f}2I72cRhWEGvKe6Rg24+WYdlZxUe=+ER^4MAgNTby$Va4t&EeFK3;P(2!+fmQ_TA%$(rJ{Ub#bi0ylSY<qzi3Rsp*JN$#Op<+7@Y8_vW;fm)brdz>k7gc)rnp=6X#Q*(9yQcA1?V{e+?X7CU?e`G^QbOM{rnTOJz;ZLyG0AuTY*gC<flMJVJ+L@RDLidTH9^-h+qkt|{XNLVfgf~c+$jEn-m(76@;*&>0ZLF6T6bv7IDSFrTAA8|9*XWob+_aK1xb4@%NvE*>ns)MsamT)`yA3f8Yd(3I$uh+od)?meNxF(x^swefKjf8NUQRb*lq-9x|zzAT9QDkIwQj0fAnC9*Li|UhTb6uDUQVkLbCsi#m^KK3{;YGQa)wqXaa#ctr27xnOqmkuqe3WsG=ZZPW@a!KFfoIW~*MXq2P*oC-GeSD1nG+nx&evQ`^J%_3$=OMUd3#%U(QnaFm>!KXJ&}7Mz&hHArBH^L$$rMjeU%)$bYeE~=ohEskN3FE2bZ63PX445((PErL+|X;4x`%UVXvAf)7$+cymy^Ngf#@K0Z_?O$qW==~Cm){hm}?C?fg&>w<s(fOH{M8zH*K~9ASGF9|Mc??)qq6t(Os>WZ1Cx#b~y^Pn?42boM(K^V-tSn+jmUbkZ<6__jN{_oDYA3+Hq}(&-m*^V78D=0OIbjC6W3%0K_Z>o=JOF177&#1ARxtTL{E{0Gd@cxINTE%rHzJQ(PU*oq6+uNHa9hQq^eT;Zx&15OY0{bbh9A>2YQ0}=1_+Ny*e9mS13PvWcB`HDwjvQ8GQP7uoB54*-RLb6b*Oi6A3;ll5iD5ZBSxZ#C>%SylQ5K}y;q8}{&SeoOc)IR1S?<|RWyEj>h%#*EW=om`?bfA@K?LIBN`Bk?4vsz8DvUC3y%S0u%wi6(Ai;?76XDt19Po8A;vpc&jHMON@D7O3-y^C5_5e9^Hy)aDwQKO0O3BJJfoI_e8jN{Wu5s;8+OcxM<5f9kN8T@Tm*C*Jq4u}pT7NGFe7ey*<siKW5!uv(X{&~duKR?HUx0K;oKtP>OcWQs^EB&G<YQj!4(W!=<wX-fb<j!+{_Ie=a&`=$DTeyq0|`G$`)e;TwC=Zgg<|X4F@jjB50F5mx}{s<>TDke-;VrK-$AKyn6yQxD+zp-YJU+oZp2`7RI0;csuLI*C`J$b5{sG?cC9+dsO$es>iL$QbadnnSz|Dzvbi#<hN^~tpoC|N-~@{#9_p>cL)7~i_|@W7O4GPE%Kd8_%;>#2|t^15H!;{a=?sV%R#?)N?;`W(ls8LGewkyU4)A9Bn9Cg<tKWB8RniNV1WP<aYNRN<Ly8OB{ceB=yvZq<K~!f{YSp~gTDHu=LKbthR_Q9pQS-%9L#mxDndV7()f*oc0}J81Mt_-ngc0t3~chkXp-H+!+&|4lE(uLUnS~d3C&#HiuLh8Bj-m&={IS;l{!#2wFO`=unlQ^kmleZdE^m0*x@e<MM0m)PHsa}TDN$uet>*fr!%y<Sn;3;I{8S9O6Yigd=zmp4_s*VxdgcD*!hpq294I{K~M9V9}H74F<_Czgvw)48+9sx<-!OvyGl@p76p~7U!w3oMstGBj-RlraEMYV+;S&q%waDE8M0e|wWQx@E?qq$(d7*gR!zX+;~jM_H$L?6f^X5J@o_r#T}1qo0ToRorOQHM)i}O2<mv6jlulUjAQB7FBY{(#7P{tZn+<UwGpNG)Y8ZeV|Ez`cv6aURK{B*%PAsDq!pD(~nG5~<34)4gur6>X-e;dRKY~61+J)h=4q}c48_e253*4>%s!wyLB+xf%RJ(}hD0(q_R`h39Lq;J`8hld#8xsRaD{0(Jo5@0ERofB*JrhGcK&JsL@VRU6TVU+X4(Jxeu=P)#HecGzj3^p_)v>16lB%;mn;O;`c5Ky5k65nt))RRLZrKK;k3@2vHBLNw82mc2SxO(75}G!WxnP5%^hdcaM|wlth0ZDf!<zg1_JS|s;5oF}!&WB1b0NR58<Dr}1ND8GA|r&JJoMnpN52OG05co>=1w8=k`p#lk#JSg_Qy>TOQp-;(HAfOY9s)rm|O>{!vHj4Vi`74M!ROg$qHK_bI`2=!5r+)X}OjpcC;xD?^fj>Bfe@-_)tU6Ej#AWejCU2O$Jw|?2`uvINk9zbwTxitGPfs8eJARzp5mdqgx|xX8_|+9XNT^5@vA4av1Apu4c;i99#ms9~FI8e@al-q-}tn6EObkrjKqlfZe(+z`|oA63!VcHaTSpmHj)22Le*;{oyb-QTk7802%}(gl+3~$nWU9VlTYSHU##pvDg?<%(6Q3=_+o+AKf076lG!WkE>>t^pM+(&kJ~$YhOQ%(L8RfLkgOl7ZJ5^DcOd{IisMx#Y>dm!Av45=YUi1z{fFCn7`Fx<!iWe%K-^JZS)Uld`$b_-jm-AcGq3aDAM8b;b8v7)+FcgB~AfbH_fU%fuDC7Q3A)O=8VZmW#Ux|4wBwiH#Yu5Q_S+RAE@HD>InzqvKasTyu5|^wZ}`D<sPKn3sI)SOP$5A>@+6Rz5U<D&zSD&o3_sR+Ny>V<LZ)@V32Q>&vD?XniS%<K^c%Gb-ERwAsjW^A1nhR3uDCUd9~-|44@tKJ_vNcUCFKvj+Y8Iwg(?CBq`i~LQDb|38_E6Y=-Anh^O7e8aLjm*hvetId)79sBTl`@a}-Pa79Zv<iw8xM~~kh3&*ci<^s^^Bv}u|9j1(PLY>Y8*D%bhlRZk*E@iak`U4jnXflxLnB`k`WF-PVxfu1felGf)SQG3K&8$*;Pi@0=ng>2)+|$wsSI(rwYBdD*Lq^}oRCMrEJ}m{lME+p#%CK+)$ykC_b7{jmiiEPjyLZGDlAvTSAUX8uuZ4ZQ<YMm_6^`9l_>=%p=!x-wr*(TVNS9@Pd1<B(xJ*B&ay};~Y<(=mC1a_yd=<HyVcon2N4Vwe_}JhYb;1v%Fec8&Jp!``o(J~qo_S@GH>UDa$f~6<U1tPlo`KUhx%zfF#F%Qr@(nlIVkZ0bH<SR1R}fH{ygCs39_UfiGcA|V(3g!tFLDE*DYl3US@-d>ZZXqM!yB^}yX+vQ9}=1`|Eh#DnytL+=f4i%?(NlkQJjO1oo@R!J&J;7gD!324E)q~f{r`8!i$Zx#5pYrTwY*ZB}pM(gkl|;IW7v$s<Ep4N3SkRP#3IAAysPJ0bWpM=!GxvzBTN>a}5+X`;(CHZ+=O3u>bh9L_j9D(9HdLIphS|wdtxQLR}tUF9Jc4E@Dl<$pxmEAjpMtXX={$^)p>!FN4nkRT|0|pwB~H`tDBrc_fecK$$mr;4vm?s23Zeu3hp30loqmF?^4yh5KVyA|KgwhqPES=b$L?<%O%1e{7V<obK<w*At)Cw1TEuf$Gveb51-az;j5M&$L<sTkmgyv*1rKGA~vgVP6U$zcQ<W?oB7`g~2Qy8MnXVl3!}3RbWCi-MQBWh}>#eW`By|!?h0e2|RdC4FHUdTu+r`{a!7b`suC?a}_9xZz-!F*2$krCGyU(tFw=qi^3`;-K1G_8H^@4@_b~>b#j36vam{z8J8=2m3TWSkDzraM!4m`38cNUD9%0T2k9xN9So8<1b$AA{p#2ADR{?^AB_l<i#IGAOf86HOUFsA${NANa||*0ATAEVzmnX6E>71uN2?-Bl|#Ic#48j@gBi+smQ_0135mUEKI&LS2y`4g+=8JWEV=^7ShspjtiB@pedK172LCw>Af$?pX~~IKj-yq`mnv3*6ARTt9~nr63v+R>!$RDb<0nbIF<3OgkPdv9&%*Qxw>WWNsL5GRv|g--Hq_N;bKnXl3X#n=c+u9?mP<+mEbvqdRoy8I?IDR`*ii+h==q{5O=wjrEibB?lgz3uaS+D~!FYH;F!R*H0vpK0kZ!`Dh&9GyM`37+Fd!xty2k`v#G(DUuHUpEUsY)?FDx(~*d(7!o2{N5XUVZx;Ya>|<nz|SsUIOZrH!5fI^U>$n~QQ$0`~rojq?UjJtobD?rMTZO5b(!&F;52&}>|o++)<n#zu_&m=Qp?cu>o#!Jx1$uhowoPwsoM1BT^%qv0Uj1ap<G-P~0|6iD6KdE96A+?B15JrnISt-wFky_{I}dbL`c3*fEezMj;+gdy%<V5iYrv&Za?jjNsn%Cyr+MUajzaQfc}x43b`6B&gGi)MNskkXEJe8`CB7paPJoqdAhJhE@{-`2ccw5~)^05R}lt3?33^)a$q$dA=zkw51pR3PuGIdViIi@8HCiJuZ6I1;D`%8YI~`^E&-qfo_bwd01QYDpQU_Q59k!4vZYENYqI=?m+z(o4#rU|phdJO%BH$y}oYF{l|ZWGc#3l)Qh%+pmoY0zO;?1qbdE!Z_IXhzx6|9xl_dHd`x|U_61MPla53T1!AV<^N<rf~u0IAwwLT>#it?C`m$ii#v$5VgIQOva8Nw)bl=Ts5O?1tx*Y$cmUOtz#NXdi%@T~OqEa<ou1Fui6-rjMya2Z@-?0rIi)GU{f(0`aWs^*ZfWALrXRJ4@I`)<iv_}r&Ly<yl=xTYfI-mpwWK1e64Daoo2BMfZhPuVQO$Fg8*V@Yxzl>MJ)`Gd%WXIOMqIW^UrQ+HgyeJWrwm2kWQ)-&{nFYcJy$zZ7cmp@DI2}NPY|Hg5y|?EGQ&p#px8VXo9@s%x&*X7LwRHwph|xLX+Ql=8~9w{A;KqqwlF&>Q3NLGjdx9UPU^A4E-n5#G@G=qkh430#<4npE`~Lu-A#dPcJMOLsM$xY4nI?Q4jIqPbMD5A52*%8yx{NT)dF|BPR7H+m6NqDb7^GJ{rKrvPV)YQb|%2}3VcO6Yo>Wb4|+UR^^ph;K7$v*bnx<~hYmJ;iEPapVC)f~q>yhBK^SlXvDmP@o_I|sC>+5Ao)+jNA*)ju`tzqGMm2Y{5GG!f%yRl-XpEVtC(Zr`ysunuo18cJB<76(R?9aTXf%~AHTidE056l&_<Okg`je+f_~k(gG}Ufy61U8+l@f}MWI1rNMi#H1J)QH02gz}eKi*-V)JY{)3rZ~VH>!J|<B=!nvD5JfaNtsMYc!yaIZwB2B#EgSnHz^J*_Yr(+^rNgGg9}o-zVpN&gC}^otBVDZ;@q5*)ZgjZ=s)OHvt7-`y_>jH;t^A`GVq7Y_v^u$PX!RJteu2fK+V7vrP&i^kR3ZO4<5NSwAz6-|T7*rPehcVF&*wQGTM!o5A=AzFICp;N<3PCTE3`QXmY1gJzdC&1JO9re`lnQY{ef4cDpkIjoivkZ{?dl}}B4Iyvb7d(tG<vH&^$#LsCkbwy>!%NnBkVm*Evw_WL(&`-Cqzj}5JBY-OiDuC@dBrvCj5V5JFkz#H#bd1`se8AfCM26BwzZ?O;oZFfXCK1nk#(ddo7p?riux{ub?=T0776sB~M`#LS#jM(lJj619uzQtOMw*tUb29_5SyEcS@l_0!dM97mt*1iGJF0GtIgr0X7B`uX(#CNFJ)rW@F6B-?lGIO<5n>l}qF9ll5-g!unoDU3D~s6Sgs&J|(cvy>!)jpKEt*m~4H^xzF*DXP9E_sD<E)L$swB)Lbw;&g*RkXIKiz7OGmrjz(lRwMb)pS@hd>Gj+vGu8U9(zLKOrtAJ0ZG-HycE_bos`?`?zkw2HucOj3G0Yn?D~8DM_&$FM@L=l|(+Wxkk)rIhN?@(G1|(<!^<?LB>!|L4KWrbfoYhOv2IPrH|zn)58_cqYMR%i|$7C?&5{XPUqn*YgWTh-H-ZghnRs@Y9XzPr<5ngbOxKJ@j-+>z7{JP;oeq}qvhNONy<4L^IUOAYtE4q_LIQ*osQ2S9;a7>ljmnaT+n6^hc9XF;v_MXmOjhC0AN^+lVmrJaA!hkg%3V~Il_<uPh<kR>iVRahTDNfXJNZ&+9Js<BT?1BH}yu_jyAd8QX9)?w4sf(x+Dxr=<gE|#bq!|z%P^)x-CYTU#H@HFbHpw;k*At4y{3B5irb{gCg>k)!CVV=AAu?`H_dBoOmoe8l*u#&B1X93x`f+)BY3pyr;-8UrBBz$teEn%A{ZB)c{O>>|J!0z}uuLek{3x8!DLs;?}O7Y0i`nm8?s?l_r3A5uX!Z%E9G&Gz^&o44Ov%$Wony#M6dhK~e`q@8%K*FUz-cfrZOfI5QA#`k}gHm?sMpI|MV{{fR?h8f@OofT=zE%4eHQk0)3G3#I^pT&>uA6Dk|L7uz?|kZxxzN4;o4x9gzHMm#i_Lx3~>yyN`%dJg6aR!wBGAwZk1jMLNbd*1}6i<JbzXY&ha<%vG_rUB$TI4E>2-rtkSsnGo~IdP(p$tfq<j0YIp@omg!A|Pp8l_WADADBW{CKt{6WHsv-F7sd^Rg`^@xmP2e{SlNxl<_6`LnjPM7C!96`!KNO`8CByB$hKYN7f|+ENtT;@TyJ%@Psn2T9-%JJsnua!B6}W=j#X!uODj^D~dKo&0*9Rkc%uT2B_c|XcS2BMx(wn>>S|W`rQ824(YrCa`LCD%y8pD>*mT1?GBPoNGnp~9$5rN(TjjCTd<xZnG-n)Z-Qb20{YGyl&c~FIz<;drM)y1jF*P`eq@chf{bjxl&^Un_4B1Wnt!YN`VZil05jofHDPJLgg!}wrn0kH2fgI2XklQecuiUA;i!O8(a|sEXPRI$^t9(-{p>;vWCCK1#`f#8SZ7oKCa1IfZAn(pA5je+SO~1u^ib;FQjxG;qTGr$SM&l%w1=)S-or6vgC+yx!lhI%xR0AmHMRf!Bs)CVkLnZR2O%9><fTFSnxK+`!mGtjw;{jWK)l~{PWh0}0PPF()aU#3K)u{HA8v&Oi^!H?{YV@pCnc!+;mqZKgpB9ub;2#hVf!nKe;DG7$`=k^6A`&b$KU<c#icc{uy#Jnv${GR{5s?5c^_6+Ao^ur<|G_frUZf;kg`tL0t?-wywNfJ7nTSkjzLsfA0hP1yBs@iu&P}&B!D=LA=;R;s>=YDOGskk7ArFDX(fr>R6hW4mUs3^Ahz%GzMcg&i=hHYs1K5FJ^@CK@)07HJdXNypV45)DY7;<BR9Co`}I^(C*Qf(@;>zW32596ai-CfnL30CQv5<hY4xJnm{V&<c~+da+qj!LB<y4LqX&(<TZL^?IZ}>M;hq?^Ll6%_64^|fF-(tjo1k85Pak-oDa19%f{X_H^QXfdM=;^e;Z(Ro3y`YSa}*K^1tDHHD20(9{mD15Hm`K~i=gEj;8d%O{purq?56b<WDvTO|H=0;1luk@a%mGEMAu1zFqw;l843RzPv3v0s7r}^YwL$>H%73e^%_0tU3(x-0|gb3Lx!!8%yRCAb->dZ3}<Z<Nk%R*81)`x3?uOvYwjk2FVi@~^FAT;zZlP>5F*JNeG@Bpqp;PEn9Uc;ndh2&ivO4f%WPD?_l6&n@p`VRmj9>%tnlad+@A0r9~$q${%a4W0tP4V&G}H{^LZ?y<EQ;Aa6?f0_hbNT&EXT=B^Oh`vYBPP=kxN>8Yc6+&`KMn1-4#>@+1P80&&z!pc*MCaGA%A{0E;u&a1VPUR5{=kvERMcLCUp%l*&cBQJps9}U=8#EqCxPWvcD%w|}OSTtv1QD)i|=KQ({=O|=d>`DACg2>okKdOh3<FoGB%kD%ciRByGW8ITEJ%MMlOMwQXfx6P3m(?ALh!zv9F!z#GBu8auXYv$j;1J`I)RO|wXpVmDGmTT594M`_-Cj{Lj6#hbxoUU6;nJSMWIZp&Zsyr+P)4kAjCUs^ebWWhM5LyO?kLnEM~&A1J#g%_gH7?>=TOBv4`H6XJgE+EI5Bvvb``8fT+oG!DEqP0@ky<1j$ygQYY1xI{ogZ!L0T`MUH(Lg?XX4FLG+kZbOx+>AWiSBF}AtdJdUzl9g$==Ct-x#@|<!Kf7|K2)4lXtvMMcG%-etd+g9!tEISZG3ao-NGaLoDG(k3#KhVdgom$JSQ=st#H39uQcc!cdLw7@p2|BwB70d4ES0?EWzgHu5G`q7|)f^8DX8^EX#+7wEoFpTcs*N=nF#SwBpmGDY9v_w`^s?yjCI?pN4@?85T9BX7fYmefA|Ucno&oO%=5CgX+4AhE9B~zSmv1v*BBir%86tbH#Q!Y@Oub#0^szT4{d^rvbw0Hi@bPUJbQ^kklYMmxx}8;nZ^$2cS4!xV6jgr}2Dkn*@5J+t6w|3h8kA)3$Xtq5WC)dfAT-!l{h-{KJC_{*@72o3eRa#bP7ar&cDra>vku8HX}ci1-(Seff#Ubz9{whkX4e8Ur9`|(Mh5<~Y3A4m3HkU)Kx#KwD$r|<=YB4QrQ^(TAJM37NyTvnHGq(Qa^pn9kVv2M4@i$_a&wp1;{Y&ZKj&=BTuW}9LI0sO?x#WH#T~)_<0wRL0`0)2<fXTBexq5$JxnL!2jw>_W{U?24+lsWE}jZUKsBKxduZmvC`BWp*amB9v6)2o=SNOjfY{7eDtas(pm|vd5buWtYlOf8>yb-$qEdrR#^U>eU#LDcQD^vFovcnS7CRLyNETc7qIypX;jArAXo-QWtXo17n$q&x)#kxl;^B#|Ax(M3Dy%Wsz*xmX7E1W`W<F(swbz-or-`fw{HDrIa#Dh8(+h3?^{$RP;ZMl-3!IO$lWXFdzaHbZ<5C&fv^65Y{us$n@B@!h>)$7m6ZFfg5GhcNU{WFF2+6JpI_6*-C<omOiUE>$kmeq>oyuCaO+b(3Feu5MPlVmQXUA`F6T9K<S}+RYX2kO6Gl?TIv2U0ysHDpRQ-HpiSVD9oddoW<iqS$&h7nDFcUOzn>#*`L*AeF#>qtq8DBFlq+s(ojyaowI17n)EHEpB1$)jAQ8%Z3l`0+h#o3$QvM7%>fv}rg8*Uwpm6j-tIOhOJmg7(Gm1Cm6&U}3^poG36#qx4&K9?dt1BEHH)%^rsgP4i`B!L-38H7OXj?pp<J9sSVkNCOCjfSQ%?_y)`L#G1jsG#j5%J*FYfR~Ds<;a$cX*J`Ix8fD)|*pzx==Up{nOd(4XhX>manZX{b4}S4=^{xYLGRg#LBxQLIox~ujNr59N^=oQe47qU|q)Sl*jD_F=FkMGm>Ovd;2d&f_c4eYdIAf$Gj%yg07D3b|0)ZI62X)0u#<jaiGgdJjnq<-a6HGL?GTdRr|20~h*KS$WJ{St{etwHq!QfHaFO{1e0Z=_pNWfY22;W5*)^%6KSErIO3Ff_QfkwqGuxC!Zeh!flA^5(P+GsXXWXLAh<N+TefPX|+KCx8=l1{&giuHKFKrhSnb;8yW$B!T(i+AaQWi=g8f}1K<CJ?XRP~`Rna;U&QSxTpMBb%m$#Aw{=*Uug<E0Ozxo|N(l!9%8I;RS&V!(7sHxP2-b3A71q){e&^peqv^U);pPK4xVkuNefUVGpI5{R9Ob_@cZa3YTE+40wmedyF3>Mm(k%6GcGk9}Pe>G561EfA%MKaDy`gTA?A+mt}#tQQi{MEwF#yzQ#*W>tDm>1wGv30xxog11F~rs{DboO=i}QRp`5qu3_Nz*r$}MM0fOS<i_35>8{f%L(4=MFK|I61|_X8CdF-O6X4B$2BnCFb{QDBxKJ!BI+`19qgG*ork1I8y?Wv)i|X0m;S;q|mIO$!8BtM5I9!stC)-TMpK!bjo~l-_`>crP%Nd8Brk@eH!fLr`$#T52Zs*jQ6AGe6FHG_g(TE1&^k?|$IVNu$_3hgl3THRG1@+tEo}-#r>MFfXyTZVAAw7{{Y+7`rs=6a`YsVOKEkpp46iW~Rcy%O0fr<Z<5?T$A-*itTkpI>=zzqhXO!aj&*2lhd-W<RA9Jn@psWg56#8SSR8I}JLT4zpgILR*3vyilHNb~uXk+Ebick|nfaonv}*cg-IM7-pP5GmKrBmeZ51_8pg7?(n^EZE>9M}BlBR$0W}L3f}Xo+^EzVM>|;<O06=@Zm2CJZnk=sJAncoNfT>D=x?z<94khZ}Uv+e{>JjL*k>^MeZ1uhK4qEG{X&Y^&^k_<)T8I0WQ4)V*8@MH13*VTRw!DA9pvi<6S)tmwkf5MJ`Vav^gN7m#*Fqoxm;4JZ;>OoF~=r$w8gUL!_X0{<{<Js^}{jJKgntOaR-Na8IRSn6(O09hpqL**)L~k$etjdjOt0_(yagQ8X7a#LhV{hWvD+%CHhjrJnSKw&ej9Rcrxr@8#@-6E|?_zyyq@^Y#${feW+HiK9|4=*W`+NDX+O2sV<Uvsa8x6JdEmD+bHui`*IywuF{jDl+2nxI!z=H=HCc2xNlLm25YTk+G<4KZN3j+>-PNO`-)O$XO}SiZ*BjRVfzXcc6NfByCsnm?>F7ZvRqkE21x3&T|L`D2k;m>!Omk8rMn&70k@r9p<!>BcB%)5MWbs*$#;FmHodK0S`!XF<@T^PV8~AUJLh0aOOa9HK@CbD2#PLyX}e$K2=<`OVe`^v$s7%n<LvYJOO?@w(+V{1kkO=wIwRDX2LsMYoX!SkK{I;CW~bRm%XQ?Z-XKhE|vO}FXA@&eu)KD3wme%Y=CeH97H98zCgo3?hza9N0Yl%Tz0A$-wByxlMdWAAnoY}gwh-kQQ7f~M}pi6r2uagVXn?u{$q#}BOP_J*xeUxO1v-cN9++;Rh+*91VzW^wO2fzp?Fj+?RH}~POI>AX4$kqD(Rr`<DH!P6S(eXA`ZvtPXU-*`9l-x?txlL<seT;97u#A{#n;sJ9tgBUf~UVqk%SMuNH=Bt}o1S?l(UwySaUjFbRjjKrp0DkRyhgakXviSL_SOBJ93^7INXh7xNBnGCS(QW?P%Z^B?VMk!O+*1c9?fO7KkXW`M<mD5tJlLMLFyGR(S2s-o0|DrF+8?Qzb0*D<r^5n&+MqND0wy>dPO$0JO%fH<AP>Ic+cbI|@z(Gr)3F*W2MCyNM%N=_1MZM|=1tS}xF=Gk+Xpf>8YUl7&xxx#*2)_eM@>h+ol?!;HYb5Q+6^#T~pYQzTOG``-`jw6D~%-rD$BzOm(ar@%rDB+1n#*WxH%v_mhSot=(YZ0u-Nb2IT0SdJ{J2ERYD*{<57};%#(@gTWC`U?)7#f;&;6r3R9x)7biFZ<b2`E*QIVD6_{6c)W41!+KzXV}uT|%*WFwl@e*kzozh9-M`i{E?Lj}UonSbgx&Ot_S|fHCac_4@%w>=t(}peBMp+-G}KB(a#T^+UN5*(#Zr7~l0qe?h$p!&(z_0LE*MtOy-AE$VsIzv@WjEpCAm*nr8Cp-5ZoOKf<A8DnvZ?0?VWW1G98J%Hp!%5Xv5$U!J9*Bo1I{Od1VPU2$uG2%JmK)BTONS`|-IQA8dix>V1Mzam~q1gD?oj|*W8Gzdvyzj{+;|k+lFD>Qe=FP;t(wx^;W9sBgHy&jE0DMIb3vR$TYlE{`dcm<0S*Q=D%9bm@up7>!`w`wJ#wF#Ac9vg~00^=jSDK_PgB%_{<g17up)MCpWL3ViWo}%cDjJUvoX%my3jZom3K3`QLA)^Q3%cXzZx?vJ1r~wK$hyH54j{0^&I)0Cx2WCxgo?phjij2y6XitK@wF%{*_{g3LRQi9<-~#_Inj=OK3-G`|4c8!Zu&U4G-w)7cliDw*xAO^N5d^O(A9sjz>g{P_~0aq%mKe@*#$SgLsL^7Ji!O{qD?hgBr`9M__bdkeTaH`50Zn6Tlbikwot&g#0SJ`To}`Pz$=u8$^lo;SW;6U%ZK71TI6oI%KqA$OX%<j(~7gXf(?$O%!h}tg%V=Nu|(`9Xk%wy<>$L#1JG(<rS*%0vaN`JCo|r5AKvF%u)6eMcmTg8Z}+KGAdi-|aP7vS2ETh!`3yx!-R{lan%t61m<5e?VkaiTj;JgO5@utm2{t)F&k}jmd&;A3U^UW<%ak2#KcWgatOPr32p5m#Z`ZSfG0HOdC-O=wx0nA@stUVi8VApAD03LhoD-O1gkU}N&2VI$08l4Od{nglwj{Ag;g_MV7{O*2K5LQ927gl=B=A@PkkA-k0!hJ+wS=$f9@gfTcKcQl@Sw<O@udhFNl32cA68y{^Co0+IvftP>{O@Rr{8jc!Jc_5h7%$hcaxh&iu<Qi&R#$%xCf$Jyp&{6xD9ZPJvW(%EVLFTrudtyvB5M+PKg2pC?nu&vr_#k^CeM+lsN_Zvd~D!Z8bF2YN4Xl5QYM!JV68s0O!wtw;+L@lvHfwM%yn=W$R`GGkPxM?W<BJS4Eeom((^DsK6or-Ej#Z_<Jw9a(?xfbmfFol|r$qA{KQgm)_O^JHV|1RVyZqAld@vgpSBuYjkhB-G(t8){DE$Q?d^64qf@J^q%Qn=H;AH744J2gTVloRp5`%znfV{Fa|2d<6{&O+pfEk(E)RRYxO&)UiF))B<3f&nPRqhVKd$GKN$i6j%ZL6=WeZKIuf*xu@y~Ku8o(dCy_{JS!7Nog%T#Hgqq~&L)=8)N)k958iqZgFn%dx#|0>vNj&n>GW6tsO%sput&e7(q;R6YE1rt*isj)DhwoOe=&xX~o^-wz?#$te7vD^wo*{{StO22JRJRvcE{&}iNRYdEfUHM3Fw1%m)?_Egn=q>ui`u$awcSE{pqmHOsZnfP@%yrP6LFm2wNhK=N}0|HYoQuyI39QUd5EQwDNX9J_q*<Ufl$O`3>cZR1XKs|IiP1_?L~jAkgNxQmTBq_kVZ<Lg94#?;sKNDVWG9b!HlAy8RkZnU3O5e1kBc8j#@cfMtoG>w*yDpZl6F{X<Hgm?4m0i<tkabr1*Po?sTN`MIDPO0a!u^k^U%kXbIsqkhnAf(wv<BQfXd}M3zXkt6L0zCeM0CcvRt6eBSRn0vR~vx)e-|Zd<4mKDowd$xKIA>MOJmDzWTj&-{Y>v^=-cu<8VP0#~~1oH#@j0YQ(pM4`pbaH9xD?cXa3!b^J=BTHl%nMQpAobZt$=Eeqc+W8WrH;n$@1XL4ZjSK2bt)38q=C$OzFT8KBt{fXt=0a1LvWpeWQj#J;zgZu3tV5bcq>DSBA3Q(hlBMwf7<?nICDxQq8cl2>_EXNr#&@R2#f*;Dd~B9$ydG4fMMX7IeEe9I)6{c8_$K(o2;)A9w38%g2qJ5Gz7?xAKDy(vAe&Zs^`rE*hEDS<8&XA%Qi2zOIUz)@K5}_-QB}XZe+PgC6umW}&2i-QN5%fa@`^(O_`}Y`54xwQTD%Kruo)u9;gVc13||t?I&Sq(`Rk@W6RATI;l0+~NMVirYu5j}y3iFHtY`Cn60&3Sz2d_{V2O+ZOQ7=Ts<lQA9oY7Z?8Kqu&=WgCO+3YvPY)(Xp7d}jbrdxFH7HmFv3{;Lr`}@;|Hl@zO6osE$<cA%xNHL62=CjQqOdoXXmI)hX>7eL+k~rq3_f<{9t`X0pu*f6BeX$jYu0M0@lq?v`O8+P+H!1iHVx>;1i%OJQ{20L;UfCEEf&_;>E(b*I1YvusMP}ydZ5NmM>Q@fdo`J^UuA^Qs7ucoO8SUBoNmF6NDMvPSG6<Xs_X4tLKlhg(9_{=A=g)uN0JGhrksR|_G$(k({JD_Y7u6|50ZT}*TuY4j0(N#l|8Ar5>}STl{6LYbdW2x-c>zY1%_%OE`}SQGg4vN#ENn1A6nx-lJ(A57W+a4_`;(v!JhC;t<%~AzSyiWf(fE#D&xB%|74%c1$4|z@Rr)u_4T`|0G1&uNNHh76@v0;cAjuW7T+jl2do(0GqE+GeJC(^HGd_(j7U*Q9;MpD5N#0;vWl?)1_Vkj5=jm*)~=}dQ=I5mpx)I6!C51Op!CYdU>Qo`=vOvIG^JV+)}gsdgFJmQe7}hfuZGFUMuK}4+8(6`Z>;l-fW^Bal_K3Y`8`Vuq>QdXLD}>+ev0iPhhg(fmC=N3PH^QC3wbGQ%~D^cYf{UFl@>2_T%bWc>L>DiNK2(BN5BKunQnQ-eja!kne{%YHq}A$+9{{+L9XixBmQd7BSjLGLJWEEOv8eGvUK(L1Q3!Fa+T(-jAczogzcS<0E>hFpT#U9U&>~zs{S?EO*DqTWQL+d;V%R1C;MwpcDr!?<`8b+PCOglJ$3l-Vbn6LO&4&I;J?uWLzuESvXU6Pic|`p_ixBCH~3j`g6lN#-U$X5^*b;{B_ktA1M|^YFY46~NXLZzMpxlJNqs;BLk@@cQ|>{|hkk}5le+5-mSqKLTn>ZxCliDhyRMU>5E7xmds6>`-2|qOt%Vl>@L`t;DHGGhI~6eTVO&f;wgVX=P_Gi7HF&gWX0ru)?AG6i_k^>^T;eXG79glq{LBvozcl{DZa*JSCXV2fzBZ0d62!@TaAMWg@IlukS|Aaq7C1_*uNlEj016l(b*^vgxHALIX67<Zm(z)Q6fmvRNLmskq611Ujd)GsKw)#Mb2%}P+l^^bktr+)2F|+F-~KtaO6##rDWh#bP?id6R>|#(32JOF-WH5(u1RKH?E6p_o@C(s8>4zt<qUbA!gH*CvRYwZ3~+cSgSc5-C#OIfcIRkPROoQ%jTSJuHX}x~rgX<|R_YV`L{$MYC_2E(GiCoSqzGKjjgHgDRGChD*1%0t9}H_93rnrBn~(Cov$rOYp{kb`%uK42tOM3A{(k`{cVUmLekHmFvPqK1w(wa5b0o|F!C^2UU^GcmIwg+}P<)+6?dM^x<QhK-AaRMFy}a&l<P%2{Ub4X%nM1-095~}!uk6Ui)hAgST-iD@({Tswtd5)`zK0XR&6%iW4Eo)ZRLiiV$+RD6_KZfMIh7z{#t03B=NvEcqt9x?i&Pl2IRK6jpr(UlhE8`C61FEFLT4%2@NE4h)&C&xY&B%g%Nu4@7ekHEP(Hz#Em+EQg>-6pB6au5K9fue(0U}gAzgx`2S#aAQD_=K1T;n=h?6Ol0-H=a&ToEWZL^?uJ@`iM-6^b(9*~2vc^dy&{2l`Gjh*R$5+^+NyDPj~yTH>3n7er_ob6-4Eq6X+n_W@KAQw)jto=3-^JZdW;Z^A+s9$7$4|U;>fFIkmk0vA1B|RWI3q)Y@W$+nmQ@b^k+)$$1PjV?Ym8yy4GxMnA6Mu5#<6X&R>I+jv*yQ5^$4H1Jh5I4l@$stT)Tc=DVR#|QM^UOozA=@eIFeW|(ScG19*fVOk#mNt;tp~9FYyF%W#C&$frHCYC}<|0AP*&!E)K`iyAT5+Qdz)YZ+N$NBZS70hUgo@1icl(kppW^sott8kKShA?g&N;5XET5dh14fQk1E-U74g?&)6l643nnyjg(jF(<`|qdFeUrE5EK@uMMc*RUax@j4D=}JP6JCC0*TmO3sQ|7fZ{Hur|&LfgG2v0`(zmRz5L^j-1v~U|e=;r`n8^0*FEx)4L%|m7uE|YYEOR=V%cd_WZW0&qqiKAtUiYT7F)%$#~rag0?EskaU%1WyDja%Ag=!4m(WITMaumMkXC%p)To242p8KGOm9GU@5kyy@(hj!C<|@q?;C_T214_4b2f(ZXmXIa4vV}$uj^ea|FbnhNAu9<_=aK{El~Z?mZ&fGTuRQKx8kaUX>8ex!5VycFSwz=k_cRD&sy8boky%RAebcneelrAxJ0<gl&A^k|lYu*cUvD?xtRI>dlzcRfJ8kiArqesb4&rO#ghkES~G6DveLQx@HGF`*2tpA~?@j-OpTqyyKC=yW)kGN5g7^MgWd;!YC7z>=QJ^C5~EFmn1VYa$NVStlDxRp6&uA)pFYz>}4Ww61pgTi^(z0RkW$W<<1zc_WKAFLEWYs!T!|+6=d`rR$U4OV2BcCdRwTD6FvED{sehhC~vo|)_hgBT6qG772}BmbXA!@@15X^!?~q+Fo~vi;vQXu7|Z>Y&Stnuan3fRbg=~ZdYUlWH)zyc1QrlojqR=?`~xZkq_y89sE;I*ptDr@aY|a#nPx_ub;`z$baWFOg{CnZ9v(MB9zxmUDW)!3%mdsPZUx~cMM<a9nGK;5KGC`fI#3Pr0IZ5&x>ZMA@>`?s(hOezT-@dq%Sl@Z3hgdq`2UreNt#{0g^tg$5%B@FMbR5IU2vl>b(K*fVn+<4^r3gOGu@Jl5(7BiszfU}c1H4Y$>mM8uNqH~$t9EYa9br1@Da2zcG*XD;-ac9B6E+u@;$g@ceVV?<#57zEqFmWs5sUmD%|P^Xv4#<(U#Efg84e`7g7hlD1hx-Y$DKuqBFnJz2j!hgqdz=vO(Mgk=iO_1apGp@PZQD&I}e5`eZif(x~~VThJmAGyCe#7fh*98^kTI&9GysIg+b+k*3B=s$u*w=x1Ha1Cu#%|CS#>x8RoGY6pWM1l>ex&OUuj`cZ#QCY9Ud-Dh0jp8P_}HcHLL2czi{&WliYnfJNhg|Z#)CLds%Y5pZ4KbAGQye){Y>&=ZUNf!ZA>^gt4nwEJodrJ>-O>79$G!_<H>?g9<EJ6pTQAY$?ZP!H8JsrtsL#hT%2ez=fp1*A4v2v$em`u(#6}q!9*BLZ_a2;sg{4^e&nFVFl?Rcnblnukuyh~;`{elR6nTs52(p+TgOVkGY|36EvQ$i9_E7*7D;%#K*KAeGJ-|xoDy~Sz!c<%FhT&WM}s)wusP_hMeHiFl5f5r%rj#wAu*@oGsAdG_PFUpCXxk<%WKroCLimwjh^l9UUY}98+uY$P|p95_l1A9`8Cm!rQ+~qP?{IM1(vkX*`)OaNr0B6W4S|*YF>${u<NSQferAR|jfkSc9A;CwAABl(7b8;FTmZbP8#9G4N1jtd%2H&C(jrfZdH^asn$UzPU=^r)nkZmqfH@^1D+>oYr=~X;CBgg{gBAO@A#a`S@>|}0*)XoURcwwsxOfmTH-I9O@e5lXhsW5A3#@2J}B!@Aq=CyKvaVpSfz&fbZewW1K7BYXXxYk)YD4@z~Esh+AHz19<lF#QiK}woCAtSNHrDor^%vR=9bxrt^y6a%IoHimi34x@+5z@)iA?sKGtmyAC@4<FUvtZ@r^3dQY2Sw*J5o#^L>NUUZb*|Gz3A>Ejn^!r+p=7Mir&YA7`{0b@*4lz!`~^@#@8qtKoWE3)P&rTDI!v2vf>J8RT-PCLqc8%J=GN`&RZSaC;a-9>v7Sj#)y-uKhPQ@ND4ATmxNCHBMDbm=%@WA-{a!9v0<cf4!6CDE<#4cN2mA|W_s2>H5$P`p(bOB_uu`^yBjA+V1GlMyx|Vc{Gd^vM_H`F$y?j=px_c+Vu~PES_1;`;5^Exz=-eFn?d3=^)YEBHh6^H;driQn(~2jnK#}^$ln6vt0iMh`A#xX~aw$5lyEw-Naicg96PgV2WW%k0Bk|(8r01PiAPU$SaILgcFL4B5Qfk3J?JLC(4rH`J=vW&+*l=-$4xR4T`$OlPcc%)1=(84$OG|%<1fQ&HvL5U;OCYt+rkt;YySM~h32>CuRShyWLI5LR1miebAn}AvaJxsm8|~nv@0C}GETknIHd^w}cL~Adt@pM45WZ~+$(^3N=vlf$yg?a);m!j4qco9|@Y|1=cf=qkrgQ;jGqtH>($SgL884sa0ifeO!3;^v31&o&pXqf%f7`Te>X$l;CIyQb4)VCfy&CaGvjxjJ@6MO`k-dV%Qv~gD`?(h)VnBI9+!HC~KaajX#d!~qzU~|sCC8A6mZyd?Ng#|wUq|yEq7p=3KP+X4zB=?Z<4fKvxWFC5@5`T)lxhJ)PQlk51Aibw&I|zW*>|FlC*PEii7|7%2xTdXGo*aYW(;BN+?c_Q9)pqmCfU*cK>ECzg!}>a<L&3m=#QJ`Ii0~PRfc!**;>Ue3@n9>q65>6CN;dV&0j3cX8~w0pwEj~HYTy*I(GL;SdEdAa{OBB(OIgZY;AG7B9Du8U$#!5(08Vc;K5BT5o~g`{5NP)PHTJRv;fG?4Y5NKF=w((Zutw@0(y2;D+<;#jD*Fw$;{Ilm2|8lhC4UPi(Jlg+N3C3G|N&y&0X;p!#XL6(Z?ucA|!mj7O~KrJ75YGY?Yq7gqCM+HdgbW50GF(PEHhseNh*3$V-TKhf*3Re%fli%9;kO(GhTFxomA(K$SCd1aP5BNd4xx%3W4Hcdm1S(?*^sR>w9q*?<M@p$JXt`;A#a_nd$phdXq)MvKX~dvl(kGHwJQDBv1G7U_k$z!zQxSd|s+AN%ev1T}v{_QU4nT~nANBAYIkuY)pbtLRckC{mAAg~LVt7;+?=p@Z-s3Ep<omyBE_R9vG`BA{W2u2Rao|C6-jBxAz9elUf4PXG2mz4{Ce-x%={>{jF~4X(i@(XfStjUwut4OrSKlL9EC8RX`{#1zgjy)#lgF^;Q;%gCKBjJ~1O9&dInil+GCRP`Y~%!b+}LBmGGwGLTo1yr_IDadBl#>j#HcR|;iOM=kqI%?YS;{5Ayz$B2>&GS4w#m2gc)5tL@-*d+mgUK~c#9jpLsf4Yp&tJ*-_u?-p+B(8q`nAFRe|vQlqU^lj=M4qgY1lKemYW&y^3rufJzQGpc>xodD1T(7r3Ws+>@fCG$jV2o=cR!JXWb#o{l(2^Sur#8>&4)F$Kr(wM=&8Wz82K%7VDAhutK&}z3@PLjS17wrRhng*z+JB8t59UZY{7Ao@)sk%KHA4Xr4#_N#R;xoKVu1CE5)4{q%6l1*<Ve<j=kZQDZy9<wms^Sso3|R3N|#2(E}<B+>l7MZ`X(Vr#4&MvI3pIsnE|CC;M7+`LsO{nZDR5%U9q`iLwOXgEMLpocF#F?Oi|Z~UJ*f}Mg<zzqni%#9$HPViJHaCv7`q?}r5F2>ixMgG_C<#Zf6=Joc$G`Z4c4f)15C?qX!_iGUe4A&UwdsBqEIB+*AY*h{(jz2dmnS6kNh4ynv-t<&hrmAx(a1Cnc;!rkSY89SzcDYkB>0RV>EN>jwKW8|vOpskC7@H=e&APDlHoxc6l8hqTq+b}6rU%;CP}YMpJk&of)29h^k9blyYv~ymW;P83lw0bhnQ79+&)+3MIk$jJ4a9=)A;-%EJUA<ew|jR7uY@vJB!fG6fu#L%UIU-9m}@l(ylg+av{-3uno{6P;8pSS3x(&x+4{JZgjG(>)Ce_$r!K=v1_f~Sg*L#aOMG5@=Zi4X5q9vaMkbz9Ytpba8P&KD+J4qkZBe9iJ`-~WG`L<q1(R0*j4Uvs(F6I}Zh0FIadgov0*Gro+5x5IZ&1QfE@3O$mYGhO5GA7;)_lW9F0=T{jFkgGAHn%6H|i!yXZ6Ni35%CHIVDLkb%X1s?p))CCS_vbFzV63UzwM1K+XnL+tdtICBUJtQj9Uar(RJJWp^k{xL3t0!f<Pcw(_4>oT18@RLAz*flp~6qYzv4|H{TxKWZh*`af5dEH0N16Zq^5mW5xA4i@*3nm23R@XlMuunHi)>nrn<%j`@e*6u6m%=kzMvS@bp;C-WB=woZV7h5?m0vPRgk_le+7x`e)<D`S9=t@AM!eDi`b?UuL!EkRD3`f((u-DKmWULt4Ai^6%sN$Q0>d#Rw9<G=WQ@NJv-iv?!5-r>Gn4(JZPl_*&SRg}^d~wl<@cbt6KHlP^*DFe>)&=D{SKX&8PgBq6q%p<*t2mgg!UF3sje|=pAK-n@DxA`;CgWW9q;hB_<S4XQ;Y`zHPG0A$lg=R|xSS}1(-%d^sYDQC)$2fa+&L;x%%0%FRH8v{q}Z?VmhVPRI^kk9{iY%EFuM==;!y|RdEPr=r=@3Q0@O@=#;09aC@Fc0a9qEQ+WcMqr8p7P!8}bWvLnDyIZvsXCIAvHmKx|~wDQtU0pKbA+5#4s7N_;_G>rCld{Y2>uC=LDN(l)?o4SQ?5q0{_^iF#lkpNXGCo`(*+pYs`d}2*v3$<$2AQV4Sk8F*^87>wRGc>2688s3eHeX({9qqxx3sHB95-|;^UY3?u1~?1C!A>xw@6%I0%{1biLQky-^+V*AkDvg^5ZOgTct;f-dZQIfKcyUaavvL9Bjd%rd8^XEiI$?jK9|X7O!Xo&bI{<1_TpYB-iSc+<P9>Aj{?XM?3h5^g-jEsP^F%|869YeBV_n?M`xgj!M~-NPzN#IQje9(9KWS<bckOF5Vs7WA26XR?niF+^PH|Qq$p@#4SUW`&5eF@hOB_7I@76eeR4V;jFD(?-!kXV<HOPc(>nUz>%lP_n4b}7PmsQ)+;fo-&9}~B)B2~w*#IZ3a<}hW78-p8D%sg_r^p>5rIaq8kgOGUJMO&00)Ku7=dzd6-9~?p>8D;NG}!w>`>eY)2~U$*{k~lSHhrMg)vx7%?uVzv0bmMsa?G=m#k)*!TLCT7xzC3a0r%Ai!A_Mg{%K~Za>};t(Gs<ldbF*qNA$O~1*d;D5pjlNxYpk|@|M{Lc}nVf;(eAIlV)K7CwFt(aIok9<hd)P<}$Jz=WE*rtmdszOWDYE?tbZ5j#c*WPvLYtY+JUF06`S^WEV3-&ivU9I<bJqplyJJeoLu<|4U!OxBHqWCnK-?z76GVZbJz;uIQ}zh{~W2dXZ=0G}OhErFmGk=;~$Y>tfs|1ozc@K4^?vyf#Y$7?wyZClk8(LG{Nw6o6kf_7V2sAF*_2G<+x58&>keL#v;|ILW}F>8Kd~%hbohQ$YIjf$~h+m%W(Jm^?_iLeiclN(dx*3$N>q+X=-JWm-`Mg6_mj4m2Q$FuaO$Fs@zoqP%>uJ~S@!Z^(V)t*a-}C&&U;5SF-&jQmkAkqV?@%ip}S*nRREJYCxiHup<+(y)7RqX%&e&&~yU@2$Q9v)UHW>hhpb5tSb#jrNjN3x}+LC`f&iJFnJoUh?*-OnU(DxRg>L%BiAKv6TZTcbLh$5ZSn~y{+&;<Mya<E`wQEU=9FKy)uCjQnUw9WDfe45RTatQcS$~*oCY+{)U{N=EBeu{Zb0!(;Fi6e87*f0DC~gi&dMaPI5(EKt39(q6n%du}WCGWxaMNdhWhtF)iq1G6t@k<a4k_>T0t%Q1t}?q9Tl;;EROd1<d<rB&|nr+>!Kmm+Fs8R3kAEKJsc$DIa*wP1oUotOGFUTKbpt^LQZt1V>$NSl|sPxnz$kDW~wbQokjuKwR+T=KvHq*$N8cTY=8Q34t{Q+o5xOpqfWIim*RY(;PfeBOT;#Ya;7Mj{xS6Xbvu80Z~4cL<oSaDlicY8D0@cnSeKC@c^0wt>i+g<{x9yOKW7fXr-iD0)~wM01z;1<N$!ZE<gVkW5dl>hr|;>qh>ZO(wIGGtI?h=G$5`FWB%>|sxo85ENz*(7dp?14MKI4NQa==_Ol<4EEJqR_?_8jNfEa*)5j=xL*M{^9>sTTZz=4TR5)Aq7GZzBTW1%L)+mIBWW$87+9{cc)As@zDeszpw1O?Jqq&3YZ=m2yL0;b2m)sM-+I!;pL(x1Kzz{=X);ESDb?}-O)_1fM!aD~R8w8;p+Y6zgzZ|LoHVj&z3bA~m95PcLlK;My@2~Ts4er2xd&C{UPe`dIG%dV10V7z396sH~FY{}e3s7M0P-@4}RLixDe@p<wXN@uMTlJOK5aIkIhOl9wW+*~PbL7d_;6V+?qS(x?IOcG+kmLy|5TGN{m1_7K5wH*2hACoT03VudTMu3?u9@=`$503XA_<M%qs|uTunCMVibE+S?35~Ly$0a8$e^%wxLEd?9Ss<weIPc~CELciJvR~zS>;UI$Z>C5TDneoDd1anezFqhn7SNb3-^kt%>dnC#)!5O7Z_pZhEQm$e4jm9gt{;Y4!NV@sW=!uDLR`Kyp*L-M-6(~hfME9t{G6}2n)IF{7qY_3a}l_W;DBB9*B!=0?oPGb_n?2j?W;}?UU!qBhtP;dCT$>)NC4<^fo3on~Zi$EP+MhC$Ee`)6wOLe^)YkUK&lpPDZUG{?rnR!yW0nVvHs|Xr`R$QeVCNGbJu><SrU%3%gc*@>%=xP{F(eT90$LYHRt3P~N06o1{D=TKe$Jrm>(m{WJ9!8;J`t-~lx9Tf^9T>KZJD_MeDD>j;l9W|PG#P^QJC91>~cJ)~$Q>a-Ezb5m*3wtU%2P2$C#HzcyW9<Dz~BAQJI$$!HC<yOlygCv3nBjM2MDGwOTPpkmI^45XL04LLIL^|QJN66<RLnQS_0)3f)w9}Rv#;}i9KYhSGc?tfo`<t|8d~iH8@DWgp*l;YH`cX$j*xr0PYH6NyyScwG!h3@9A+b=4uuVFUEF()Jxy}x@AJ{6{yo*9ALr~v(&$*|KCR{kFNj1?#=<{|>9G<5R`9v(-6kFWL;u*3qKWGHmHr2)rr5BSkoU%h#pGDFWZ=R@W+a*5$n6WICE}QjuV7&O-b^3@n^rg%%l)T80Z}qnAY;6z8yYs&}unjn9$Ns7DnL#AZ7Rn~yb|&v=sR35$n1t$LwQU6UyNHMQ;qfPEs?g233_g?eNBq2c5h6`A1t~+nxyhU6Ub!qh)3&xu3yU-{f^OocGmqNYVN?frWMmM7nqViBur3gayTIMmPeka@&XxuB+`Le2Aj5uO4V06d+j)W*=XQv48N3#B9aIvlMXCM1r%yUk6+F6S%-Vdwhgk#pFKLL;gg@yC*)if#i9z4JAJa5M5T=S?km>VnluSQg6)Rar(cfa^GwJPEd#ft%*vjfk!yLT>eCfDHk^ZiTG6S^!I-=vDOW=6^-qLO8a=ll@YyuI1jo3t(vaSd*T%%(1kvj}5FAUxTyqExXd7~>pkJ`g948w49B7)J7IjHW#=7hl&j~&(itD|A}PAR2~{O)dt)wJVQT@H@`nE;vqkK1=~KYfjG{+!zXkQw?$opV{=dbBcYZKm(zb17}Fd(`-S(f_s$+v`8K78+XJ$%w+K&7F0+!c}$OIop5Y-04u?JGv|X#?N9W(FxZVBdhHBz9!lyYBSJ;i~RTXagg>uxjo2-O_an<tBD+BohH#8$?9CN4x0of2R}TlBXSW?Tb=<Z{p<JhzNjKiqT+=>h$<f7LxT<xn29nG%&eCX<mbqI>!r$+dK>eLkl-X_EQQAZWR%g*{~7W=gSF^)Ud~kLpKZHOJ&$8CUshWA4mY290cijYAY{2EFYtotkKO_;erZtr*LK}+1BSnrjBM+}pZ44Kd0ukz<HeCQr_Iju7{g@UgafHkc$eaDDb2cMzkCkrp7XhtQ!)eQAw85k?PWo)?~S^iQJd8)XlW>_X*MfjQ?;w8NJF)yP#afmnz~L?Hc@sd7-nk1rH+y;HO0;EA?j&_`+$;W11rzgQq|?~v?_`!%2zXHr)*6^eKA^SP|nD^l@*e?DOsM(oMXSxdO6=~Xw#^sJJMXDlosEYI<{49+6HonsJp_a{@7~mtF{pV$^S}Dk*?K~$BUq6f^#DgRRyi1!}sF0*6lXgE0e$pIAVUiee775O#kk)&-S;ALxRGBsbJzmi^bBqrUq;6CMaF2il&~a%>bTQObjlAJH4aAj{Pj*u1lBAzNOuDDM`QK(S|f7m(TY<>O5aql9m3+`V4T~BBMITgfoe-11uyA<3d70>Ve7=UDFMCejPxA5!Ec&)<M*<KA!_jsT$`5fyTB45@i8~zO3^~n>R^o!(b337Lp9b@{mLrrAQ7F`2z`ltN<BME8J3)s2z_AW=g<|-+VvhnZvo~hI7{$>|X70%p+4cydB{$q|vdtjkRxubSVhtcLCQP7=Ki!onCH|F>S7@P(>rdnUK}sN3lnI&`q=f8N@@M_3b}lH}qT?*Tiv8HzdLcn#1>Opv0>&C)}26hT>$b2;g$|12xL&%<hhOExM_8%&0Uk!1f6_-(cQ%5%Z}TL=k(r3s-GB(ZLb;e6Xs|&Iggi#s`m~iBL3sFp!W!$UnIBH*>Q3H=wAajzxRoBqpF{Wc1|)UIEu$9mga%W*nQ)S2mi3qRGT33&H%gsjyz!0Rc&I#aADHtq6V}i0R2SHOv?8Q2d|PF~BWpWfO{&^y?<40AiBgnUfe>u%H=B7XAb-Tv*9Mpncq}U@<ejB!ezTuuOxLoZ?I?@NAPcl*}&_3??;!PU%x_BehsWI@@H*qMMghH4u(jxyJ9*X-fn_e`hl#fB!^$k$G$9|I;k~e!6or(M~n`;OBqt{9o-h+>q;gQrmdOo1j<2je585JwBlA14)A8Sxhm>Z2SJc-BK)6KPNnNaHa5lh(VG?`6Uq<|J0Q}FHdG@2)(ED<t6Q2aL*xMET=emEi~de{9W<7*R-~mNE_brmxohH=b~pEXnTHvEdV?v#i}Hk`U%a}Fe^~tg`-uW3B3A?Qx~&>!Lb@;1e8m<TY>S0FtsW2Ue2mr|IPt)=!Q?T-!u(!l)kf4Om;Do^PcC(!R<J@dyyuI_{jgy`1Ea>Y(6%y(~#D~ilgw;$ubA_r+m35MCQnv<#53gHo9}*$llsHK$NdH!g!yCP3tz}+zIV7q9t%rW-r(1ovqiAi0CdPt1x&T#^d5F%$^f8RXpN@Kmrj9q~Vcm-06qx@L@$mVY<N$D53U|iNIYyD_EhGs)>J4UycE|)V4}1WK*v8VB)?KOw>^g9C}6bo}~5;f8S5p$204l(bE{mnp|RoNBU~V`M~{XYI8Clii^9B9ncozji4}PaIFbYVl`KT%6ENQ@s`fW_(~}F8G_5Z9*0bP2}&<3&48BIVr>?3S+}P|cY7Bdp*!J4WxGF{ORnMy_l2r$joVR*IfNTR3lbe(yhGvRUTiCKav>NKSl~swC}mf{_E}x0+vZk`p54QM5qS4sFyK`iyEL-x)ewc=F30%PW#9Pp@7w~KjQFO%`AF1Lecyr~!3=pI4hjH;A>GziJ-S*$eT-@$%slFIE{Yth8{|L9%RZOnUElGgQ_PF#^zLHs^Sr!Q1Tn#_a;i(f@(IV61s0(akjIjtJD(#3D_7$*siQmsw&vZYUfOvhr_EkHYj9{EuIt*&uN~7<IgPYf4Sg5sgI-F`{i*wGoa)a*+)Y1zs-Ul+ernh7psFFdui70#EeU4P%7!Mg78^HNON<p#pqCOD=NLCrah6MfJSc(Tr)tsXVURhcAO}lrS`jH!YH8_UlVuT%b%k9+8W!Axyg`j{DAk8uZ#lfdXWo2wu`&#%a3FHDR8XOYxVY_49kLja0}>vl^I#}F!ZaZbMx-^_o4|OO)~mmvJbcyQQofUE)oG>C1*`E`l?nxk8IO-e(h4f)5F4=Bkaa&L-3|iNArF1qmas|7@o!l)vOV4pXk;>bP{W`OYp^tVzbkEF5-w!!mA;Wzd?uI#i3%U>Z=JHh>Kcq=Pniw&YNy%cF1<@R+GyrvVIRqCX^uN0V)qIp0wqDE^;0cU^y1owZ=^!J0~6Qm-PYM>0~}m?aPMg1DJw6K&zLtca&p26KUOQ8Z)@xIeemMGvLb=6i*mxU`ez~N?iEYYFKcsj*-4v>rPVTwL3`U8g^pNv<urYVNM<QvnUZj-gB=!Ef(`MTGeZfiiHPRP1n|pP8-o~F5I>9110Fj{Fys#UR}I@zPvf~;S&E8lC5cM{OwACqg>-FcCJj87?QJ6j73G;k`Gv^9bL6vu@3P<r?`bqF1I$WnN@xQKgmQY_!#uxXmRkeojz;{C3}YOwJWH~{FO=a^O`h6hCn=5e?MD=C<WQ#S`PYv*RtugfSC4sRX7~FuAiC`IpN)B((+j3*t_-CaBy1Ls<UR3y!|G09FSfgd##>W!+Y9jy$T%Xt2udj}h)NNWHHKz{T1HR8k>?-qvZ&ErzZ+ojDs@bTHW$LnkvX+dJOUC8Jb*V3pA@{R?#*kpp$_QiHLIcuWW|c3%mM^#;W|2FYQj0uygDG&LlVyS!O=>%N@9;~cCqpst)+N{`*!xQHFYh?YeW_sBC__m7x~7YX+F}O1vkRZA4eO(bPvz!fo$i@k~^2=ph7)Sf|T5seEXO-R2`$*;1eO~LfGIYL$?!YLbCr#%K%gHFylX%tRS=BlN25VXW2dx<j16tU}6yHohD*fXIrq|p)nd(G2^A|<<07&Q_{kfO|%%W5y+l%1gd~i#4SatBDxGf1F5|-rnR~cg7p@BJ8Ju8E72R76#;ui88US6)S+wX<sGG)Q4btDda|fgp;<$pia5FxevWj3+39YnxcN4@=17oD8Zj!SX8hIpBn7&EiCVZ&sCIxs<s)A3#)4Dpa#BXceW$EX^S2Ac<#to`7ubk6HFk13hqNC+3+oD*Wr5o7h;(_NqPZVtOnYM$poe9~&$v&3Gdj4y1>^cZ7MZY=VQ?o=i%yvT2`L>W4oHi%%7TofhDI(WK=o@0d;A_uS=)`7)6v83e?R!N4g}RGZNYL8#9gHQj;qm52{#QbFNBpW?eAMEaz{O1jVKJ#`aReVjetR>ixT(J<1ga|#?6kt(qrOU$fm$nrO!*}OhTXneu%7HbEu}b1!6#mnr<z3>H2Jia+j&=AytmP>k?G-%ytgNS6G>u3JI^#V#5+9%Eb>-j!d4?HQZ3<#2n~0OkM%5IW#4|c%5E>h%qo_$lW5bjWXnTL&w|+bY_8pn7iWJUI=x;L9}6|l@Jz3XQkQ9%YoJ;g90+W!9+>TpFMaJ55aMZNS1eBu4RXAL}jQAia&t@ex|gO2jp5%j5)OM+e--hw8Gc$;4$Fju<=9-DcU&gYoMBCV$D1gMqbnnbE%>7dQx;HI`#dz5o;DB*+koc-Mucn@2Kg%2)U-|*I|U^L$w0hXStnhAp1;mRYiwY5RMhVq3azQO!^?JXh@-@5^tsRKdXU(z&`mXi;`>^Q>G7!+{909P$qb`vQsN;<5q-9FSktSg7)Ut%o)n|QKE5dZ_0k+Xc`_jX)N+K)@(ZHB4BTvpbBg1Ty%BaI*s1DPt`MK2h;`N=us&T&l;UNtL7BX(JQYS<fD+In<MB?%B^#;SOx6ja?KIhCB=1_l!_j5L>N5gEV{HnfgQ;L=mnGspsV`Ae-q-ygC+p51?Y_Uv?m%S^;&39sAUArrIWYN%c5-!T^7CboN5wPhuwL2m;eZaH!po#bvO!o(Z@bldjfs(%j?v}X!@o8$9a00zo?S3#Ve`&V#qMkz%~+x!-d*aeyDiTPYsj0d)hdvn?U9@?uxX{0YnIp#QigrU8LZH2u(pk?L+M<o&gR$$dnCrCilr*J586@=Qf!&E;V=palyIcOld4(0+lQ_lajpBq9A1z<7)^-cZjZGKy>bm-jg<rx9V)-Afn)DGzG#u3tjt=fB%!0T;+lQUIb(dv4;#yMkgD(2XifDof$yUKE5n#=v>q^oX6KZR2jN{<0m7`H@EjL8#dm}`W@+Ui$^2NFKKV>sH)loQ)QRbV7FgDkG*J~9b>f?^*1%hgK>Ifj$@+)n8IyTErA@@DDv>$osp72)EP=esE?6V@2mdzeWHy(hALPf@zMr?W-Vz8^!wsT)MtzU(Vw~$|K8M+7>f3{ZQ-VTFK8JNSl#pK%>2J0;M_-^xw|0EVH;7HS204mVUnejZm1hTk3X2!?oK>aBN?=MED$-qsNqJRWDm9f>yOr|V3M($LOI%=Ws*w)Zlx<rWmx&G_JkhYoO0eQAaE%UnMWXJRR@r-H&M6TP_+qL!uCEligxgjDtV>+(P_}c?EfLQSO~1VjX<{UG=9_{EAmyf3)%pJ<_vJuzK}Wd6PQu=4M-QsX$Ag4q(f6_$IRXfsLJ`}7Isjgwu#nA?C52iI9`C*Ba5W)ZF-1Cfmy^^_*Mf_{x6#=@yDb!vpQgN2<l$`o8JP3C?>LGCozCDU<Rzy$k>E=B(P*%$G%H`n-gN%QI{YF6F|8LrUbx}>Ixq-umcG3zR!EtST0f*k(oPJjTbrZ%zKLwqM*mn^1N`%J~5a!YO-g{uN2Q!rc0KmqsBC=v!3Fu)X$7G#_%(SUJTdT+k?`g?}B$PnH|0$9tEE4*F;f3rr198bnj}`^<`I~NNKphQ6i>IN8Ch(C~l_~98m!TJ<Xe|xl_UktK*+xL`Q~6Zd2@j>goThdJK6zZty<CV=kR@^HCXdu1k*eB*-ho*p1Wd@@ge=bL(ZiNfXz`<vy~RYfhr(jFxV{5`!kr{xb8d4FhEiIHmmM2jL2&)ZSZM(u#EXxf>ZZv{MAkHL>a#0QrY9qi=P)U2fP>nK=n0q8;1f-|V&J=HIg<Hvlj%%Vp|wMTVW?c0*Zf>xQf61s^iL`gCi{Ifl1n$$mZgsC$!PoC^rbL8#^+aYuYX7_Gq;N7<{fN~o@}$?@VijJ&5FUJr&Cr^1`%sucu2N_tv3hr}T}SKk>1(LQNn!ie{q*N1w$c>k30B~9grULd)BZ$$w`jj$edxvtq~ynYFp&OI}$HN8_7$%fJy3{Xz-7IHSyR3F70RJ?ikzJSF;&6f2sseF&%HUqsCz3K(Fb@J@4&#cf}vd%bF|BR3fXL(CgN2Oj7<u!n|30;6K4IYe>Pb?*F*;)4&i)J<?A#$lH&=mXlq4Ou<Y?YW|F(s%jKxrh4m$niH!d^cuMMzPOy3@miHpocNiS-BX>$EMxRf*cQMH5YQ2?GQ_2gr<;_{2rx9rIFC1Cg8y0Ok{x-lbGkFtOW$<;F2w46JaVE<mv&j6wjza9?ecFhdlZ%tj41Bqh<y;o<BsL!T;1C>OF9!xq?lRt;XB9ZQ{z&5G&6Fw~ZPHNuk;Du7PPI^+T@4F!<)a7(ib@o_yZHWMfDbjWaV->zxqATCqx45ri58VqWTTqq57H9Ym03bu{Psb2;hC33;8F<Y1rJ+p7qw@inz%TlTAeX2^nvta)6aC$RtAJj&KlfWHB%4f--jf2G5AqB$Pe6z2ycbSkT0Uplk#8f{u|2pi^;E3Hq%uGfi3Jm?LuKjuY+SG3Rdd)XX*E38q{0iwRw|i>Z?S%_jzlOzD9?=5^fQf}4s6j9rp0`sg4&CFwi+b`0pLqj$v2r~ux}KKsJ~9G=9yPY|%XQ(C*Ow?N)B;P=*Y`dL;GP4vCxS9@OOVCT!SDW;Lrs=4{D^Fkg$7nkCn-o-(0|iUk`z|hotU*@5PA+UQZ9KMRy1Mn*=`C8+d3_SF1#GA0xU{hA#UE4aE2l;GT9CC_XH%M0=o3fC_5mHC>;P$0-XvE4Im682vXkQKl%^o5NeEMdyUrXtEXO@f9$=txzQ~$$&^w`kwfmt_hc3VB)}>(0e}K^0)GN4`6_1&Gio#Z+gLKn^}i%yMzLIv`GeG#H@!7GUIu0lrDJ|o$+ZSe?aa_uH*2M_c|ALsWF<{NRO4e*W6vMjAG?T?<;1Y6Q7Dw&vyX2b-Jas?san>V5swWURC{PBb1XeHGN&fBPtC@3q{?I+!kU^-nTxQU-T_rbgWv%sIoha`J=Gq3bNh^Iddt_Cs=%EDKxeeG9UWtS(>1p2U9ZP$%pM+|$)T>@7!O#$ZDs*j;B+8v;$np~O~`Vx(khclfPWM8JHZF^ZV$aW!adfxOjkh|dneUjR+iD8lz-geIww#rx+HzNqk)wz1!)D+p%ViiltYKYfF2mjg7Y@FaW!VmFC>{SUjNKqx-&Nn;ZU2UKDPYJkkP^}e^q!n7ZWUyn>Mj1ojg<3jmZhfQz|0_qtaxk3P#964waQraU#H|I2j?BQ9%sIv(;BFP2wnhSF(*dy4UFBxw&myI-vP@SsZ8_(2T~d9kt*$r<u<o$$O@4{2{l4ph3V~y-K>d=Z2RfHq#fvf!c4*fm+{ksWuafV_6YOHA;J8(Z-tqd@1#~;WJP}!&O6rU(sEL`gSrtE_`(FGFD!85+=Gee7rjOEw8y<B}}-NDwlI9N653im0IGSNwqc<hzb{2H2{wWgdLD&9@vbsySHqy*-6}!4EWG04~~;gc0h`biQ~l$`ugM~Hj7BMi;N3ahzi<nHEUvjh8$SZ<O1?%>SJwneN-C+HQ%d$YDk^*?j{hcSt2M991h;*wde$Mf)^JQ)(ja`s)rQODhz(l7kRZ9RO46aIWr6XYeCyS{F26)+S)Bdlq)NijoZlk|HF-$>e@K@lS?hxs#R8<Owvc?ab4MLZIP2mG*gNm^zxgL)idfYG>Of&@IJ@5<u-n}{2v}qKT*Wba+^2NW91|1Q`gR93^l{M%2$6Ma?k4G&$V^PX{!0KMl+{oh3CL>%h9{DSMrTM#{8@|L%IBxy=}VunxBoJb1!RiulguUs?GW~7_#y)??-Zcecrv}zxJBHl|8xTx_q9up-BiR(<STr=!0$EL|`UM*(?5}ZHw5D%((Tl*=$xFvtOqH4dD&uz25HTQNyO)ljB#`&35Y8HcWkRHat;zF<G+*OqZ4$Xn-8vm~orV1U+cGxt+(YlYF1{Y}Bz-h|Yg*sp;yHZp<$F)^xj@Q8M<+2oRzOi4v-rE?rAPT_`LCoxlnWpu&l;&T%Bz1ce1AG^Q=!kst}~nY5`+>H0ZkDW`Wy;?l#Oo7|-I2a+Oqv@c1?nwd^~NnPDYKZ0~0rz<I>yw1;SGR6xx>6IbLMGkV8_a1xm4vv#gHkD40WOZigm_o|*BO)W}fo@fPM(O3x;}|Y7Yu2^L28_>UO|tZO%$0GRD1rn=f=i%~pd7mHa2RJCcBqD`acDd|ba05!*x*18i$md9knzBAKA?#D^kkYk5~xo(B{E_qH;e}cax~;{I3P?Ki#2H&jOb`AOEr}W6_iql10W)v8>f*|(IMhagpmqXbnZ0rY6i>>4wEhxkX#&+!ONh7=zuVZz3bHWt~QrmYBO_d(6jgYO_k1>%l+Ib<FfARKU;?dFir+t`iuTo<Bne?JV<w`U9nslvu2uQqD#-PlMCo}{SS0x;4n#S&b<ofI~H+J_SG5&>Mj4J^U>L;q%rPBd>hMdwr=`mD>EIc)?ZZT&!TnNye@kT6|2W=zw@!%#Em!_5}?S20@74FW)qfuZCIJ|>;!#s$%jpch%)YpM|pL~F>?lI?6_`z_GfCBNmSUqZ$MY(5Y(eGX6*`LlrQDY#(N}56v8%4L3f$b2I;G-TUBjm7+b!XK0e%xWHM~exKG!twg%PFOaoAt#9dj@taN%ugbcLHZUZ-1JsB(05B1;-9hp^mzjZ!BG8)f+8VfK~4-XYeWaB}pia!5Kq&~LKgM+!O-PS5Fvzccz+tn&GBHB0&C9tiNs>}Y&-nUDK(ylMg*~I~mLy$+V{WP^s_j-4y)zs$Z?k6E;PX1MWBofG>-|1VgljsCREj^OEX?oNC@<Q%$b#E(KiMw^5e^7JiU-HneyGyAR_r22rk~rvnEbdaw0|pEjFenZj5M?5<m@vU&LZb;GA9PO^{5~imYb^_n#RLW|CUhu(-as}$ff@?MQIv=ZMJ*5q5Em2W;zC4YibGKklnWH~(ZB&3poa?Rvt6sZY|6grP)HLK&qdn^3{xZ$G2oMPYJNQZc`D<_*VCy0k?NTbpZl`V<O-m1%YqXUd59ttTA!4g+UVrn+WG4p&goEPyUCB!-$$cd=`rQM?A0op=*JcX)mCL|@@z7Bmg{O0LAaem@Ku(gORt(5QBX5;mbAp#Yn^b`6x1=^a3(xBE{>zjCbdnM>Jq!>v#amJ_$^8NaaY~xBgiKR`kwfo-lt9Kw(%l8eEAMfgG6``5xdpm_U^lkW+zEp;)RClM%6bG5R0k~oC}R<ddao}PS^WAb%mBd%2;d2U|_&{cyOEultPFBS~++)4l0NVW>7)Ifq=0dIEWxp!37jJ0(@{(P#0&S7I-{1Jk-Q-lm`R>64b?!U@#mH4BU87Z1Qo*py?D)AwdGv+By^lBv8Nr7Zei`0s<&oRDPz1zH|LWk|c@vdC!kF)+SNa`H|c|g>cKTL6|)@W~-{|$<FurYcBcYAa%;wwAZ=*_PVoV`!H)d<0f6w-n)@L>NvAmMrSIkM)b4Me#Xo!MeQ|{t5aPeyJjc1rcP07+wH8|vdO4%Gx&Q`Ekiawun8VUsmlg;FIx?$!C@a5C;+g4hE3IHx+$Y_q{F3ybHQ<-Y~Bqn<L=h{-39~v`w)3Rd=ljM9&=JouAc5{i|XB#lPwm>X6%i`GiUgo^|!A7=EAeYk+X)m0wR~9FK${hWRwbr3=$Dmu#7M(B$~Tql3dg+Nssibwp3-P;ZEJ;k~Zk_?6(*F1giv0)8BG-X0vPS7Bl^ZTz_(nmo6(M<<qDhUscwQZEE9My~C2>G#XJ%)G}=OP;<B?sYO`*^^u+gMH~4PErXtxk8YYpqfJwwS-qOYQf->0nF_3?07S%PV&Zbr0-FV<0#2%Bv8blZPAbK%0uniQf%u6inu)X2#)+PWtn8kh-I=#OPEOCqt-5#5?pk{`j<ZRNy3jO)gqDSSamjg%Kd>3=axOA0tCDfiEFn(>MeEqRE2zZEob#rxAW${`*>lddrb~Bkr%W3+&pC751^NAE&Mnp3Riv|mI`;0Y*?TNk^Ff6Tjw!QJTVqr<l?;7}OQv_(l#{t}#nr|Y=W085Y$H-jbWUk=54|cbsy_CvI#vB{ohPjHwXAf;5%dBRQ2-PW502#FfIJ`)^(52y0Tor>!x`?jfzTFtB&Q;}KxhI7f~pBOfz}KpID`_*GcX&7<z>1vzd+EpBIF%;4+d@zDmGCB<GIbDBmQ+Rc9!zF#5BODJKkQ%^TpZT+vJs*TmLgL<S@`MSTF%-LoyH$0~%yWK6x&<6&ag2zvqOf3PQn;&v~LQ%-euH)|nb?>=>--MBly_IKNgY(7>u$Em3lT;*ivKVmu@2aSxS<B-k*tVMW80$|VL8gnXQW6j;aZcdC@=h{A3Q$Clq_kQKU<b(d)Nbe0`TB#Qo(dJBlwT{l0m{Zy9sA-gqjK)QWE4~wuI-Z{u1?8n^*cmf0$yFWw8-`l>;26Th#^BR2G6qe@7!@2A=77YRuEa4cvmyhW%Fobit<*aN+O(A$Ce(@6ip&8AH5EJJyv&LMf{W_201B!+bQeyZIr(tTrN}hIhD{7mjNDs%R7B>h)*g6&4;{HWwK|+*(hKXR3l3V<0Q=66@g`gl;r6J_6=cOox=e=^uu5q(rul~R$Xqy(?+41oRiu<_OnYzL5noTb?r^YDSqQI?6;vkq7ZqyA-f79{?@F0JLKHgkC_n~u3s`yZ}1}0fXKEOwU6)dOybuC7olIVdl<Harihi(aE<fLGQsGnWPdVH3JYDM+BMtpq5kn&ZoA1=*f#YDT2p^{Z}(+%3vn%};vr_BwL#66Ta6A{0w-smh517YZT(x9(EVtP471dnGHA`lN(Nm*#!I-OE6W32v*A;>U-KpiO+idL4Wco*P~1{RpX8?8wAuO){NaB65fJrd=j<SlMZhNRYQ-u;TGCKAA2sH_kRzXC>I7EmJ>)!@M5h=RLb;}i*Zr~=PO59mg!*a2e`h|UwAc{8uBXTghakKi;pG0-bA^fpEl`&x$dFprvKg}v4%-c8tqk?iKd^lJ=&d-79dcpsV*dv15i3tQ@HFv5y>iy7#6Q%|MCF$o(U$<x^#*R|?3`5+w~L8(<@AuLK(W{YQ18XzI#js^MULJ&Z4*9AZ9XdK(s#@`^PUt%xdWCk7s#+YwIbea+^!v4g^kA-=PfImc84#J39a=85<dryFSh;HHEAtB+LoBlxoN%b!4@ynN`dFO4ao~W?;Kwgvq=Wx4NTEs3MfsnBOoMdasRe%2gSL%AhosY_P)+G+^##(f=2Y#q3CQ8PFAkKkZMF;xvms+6Jq6wi_MfGlFDE3oz*}0^U*Vp!MB`f#b<)+f&liO!{_mXASU{WEXO4XB5Emm3ibBJ5HZ%2=cSCGqLz+d}fBHLR|H?eCisI<xe!Q?L>E5w;tfiw_vMtYlP{wDaMqNk$Xo}ve{A3l;O^$?e*Nu%x(WmjlHbBzbsgV20AfQgWg@Fx<r6k@RZe6%^9`<*u&&&VbSo3FS7Gpq$KX_bp3GOxeoM*pmlagcn~wXZTj?LUWstm``-6|)kusG(^WLYacw)#ZOPpJEZ8ahdE~g?W*YM_-57%YrX0rXqMs@MSu~TT=ZkyWh~LKiSME6}^s?Fg3-FMtW63$Kev_N!-;4k^)K|{=nI;iev+wmXHVC?WP#z%$pxdCNn~s5;FrUg!mu<43LE#@cZEF=`<nJtnl3%*a%l_W7OE6yoERK%>iGhP0$qP%5GB<^v$)jm11!F#tK0Ku!m6{%n6yfG7)Z?@7`f{VEHNRZ6F9}4@C8?RygD8<6thLO-4%Bjh=^bfn-KPNPSEC=Lx*+&=|v7`Kcp9z@t#f9`(DOaReKrE9eBi^RWzf9h{qq3C<HAc|fXbU%VZXKcPc!!n3<2s(5&*0v?ohYq*tN-V!=y>D=0_$1U|LwBdeU3`5h0kB_EeB6fm6mn{?ug6oah9G(h>Zh2ePrXo|DWp*X(Yeu_gnUc#UwSsYkTM%@$62R8Ag>^x2SxX)ZGQ7yyf<O<eft^KBc&G)zMH%Rn4h#ZSdj1}glyWl|77v>LY`5feA)%e|;mVobT%GaK$LPCl)`?1@BQwjda4)TluP6lpU~2yLo{g5wJ`N3uT<QErWY;Js)-_6W-x8f2i#0MJV7EUoJd{KrlNS|sJ#){fX5!>C;s@qPxFAe6QO||h{ihHc#~=tUVk!x(7L;Ss%`w>vp6P7+>Y#D|muVb{C{lEn$6Jeoo=nfAci>_$Y_nsvC-1SaRxsX^$j59v6y(C{F$4*&S1$YxVOttrRT|_)zd4@3cw@L427wWX!;^NSx5D<)lO{Vn2sSG6A~xXC^5wtI?H#GacILD2X<wK_TF2g2(AH+(;=8_hgtx=#w?h@fv*0-Ydtr8&MyLrmbYYnddKC^tqyTy}NJ)&;8<MJ((yBoxTSuP4VW_5@bBoklO-hA+1i&zec<kXJ$TH%JAs%Y)Cg92L@icXo21caNfn0*X4NWKp)OaWiF0l7}trifsdmq|n@D&zYG_cSE9SK1ub01p@twcw~SJfPId3`llgTK+r^xG^#!M?9R<7Xg_ySSfz<zO#%D@!t%@IX|q1<%@2kGJ_<@>#y~$aAbS32Q<B<rfL0nkT0qoive*4U=z23WVxVfghy^oL4~GZhQgs@+8+-h~l2dK{5Ek5Lu^W?dX4*JWG0Zz6jEWo_&BQ_WPyUW2`V#WT7AsWq0!P15<`NY*W871V-x+vKCO-bMM-a|HHAOiiPOHP})Iy`zm?1ChWaWQ=OhUVWco5ULf+wrm|pX^r;I60^L5E0|C9OsMj#|#ijsqR5vswz(0)w|5r?To?;o&OhrU-As3lc7AZR(PF#Ovy!;qyj_|PvwGM0__&0Up{1;K6OvmffZ3@QW4h~#v{jdh0*Riz3WXMGUHzpTd)Uzh+wPQ@=o#8d%HQC>%3OgICQe{>S;H@kq6>t`0FcP>q-+Z99+r9haz%n&67J9zixj4KZHKKe;-LBtcjFL*#R;O^U4;{&C%OC2Xa&?1qg{0yf!gRG$y6Pv<N*z=}J1{iGCsy^Ce86c_F@~-1)lgQ7V>3j8Xvf|Uyzjbeie)e~&AaGY*vlT>wXcO^H~6uz6tKQLpX@f8@$(`OIs+i+e<Q%4rX1dvcZhyhFnvJagYwpM6BMnO?>Xz6qI0^fm;U|jYvt(lzCUxnDAU4oGr1Q7c>1vdRQ3!_5biv6e+X5W#dR_k&HD9ltK|<@XUQ)#LQP4umU071Ju75{@hb698-+Gs?q7p*LWC>qs^M`l&w)0U17!!mPu{S&HH4035|99)gGK;-I|8JH=N(91R#?#+jwS{KQZuF2asa;nxR>}8L`<iNud1K^D$GfhA}Am*j|9)sjdN24I3y4KGWq_GcD&PPiaR(7uPsb*cB_EBDN^W!JVZKE7+Rri#`wrF%pOZRVZ=tFLhaB_vN8-@aBgcMt+q`~mH+B2kH9T$_Ys4(zq|ryMTZh|=Tc-ubzQ{ilJ7hm3jm&btU3ao*(faglkX}6JaQTQk6xJlknB|8_Z8=4QxjA)kzfspMbSDN)lpKwMc}z_KrfOWcALY+xB-n`=QmBWx#8~=7t5qwOW#0oN66cMQ;Q%XpElOvDC?1Kf4EfX1t;v4{eE386n~7<>%bw^s3`ep1QqOIZn_`K*qG!Dhi+d2UsDWk0HZJffy&UB11MVoSaM8*aH+-Mt71`QHVZCe$rimz{t&40JARlAVO}-<NpdD1dWaPo=vC`)Q#tHU5NK<F2&}UItAgEJdY=yA@qj>2ISQ4(pL3pUFM<`@`77h{ZoKtueJr?C9iTJNTE|;)MqO8ULH+B=b^l;LbI!mi75C!j9u0L`Kb13%370c)=r9{>;XHEa3H(ZbEr^VmkV)gvK`5&lui<6h66=GHHA8DM2lkh0a&ZA{0*u8{a9}cyr%C*fcdeCgU_)qj<O2;*-yBJ>D}z4KBSwEFZOo(owD&q_r32N#`?R}@$&zT%Fl(Px(Soc973uKN6C)$(6u^K~Fw4oi>TOLnpVmK_d&r&94?R?3^OC*2rmWMlY!W9P!7mfG`7m<Pj35benU)kbLHI&}1izP-Md)WTN4jK2pqSCkLLxkE!Lw%FxS<KT_Coxm6wqg&>q&mNA4K*shNa3FIHi~ujpK{M7k-MsxW|_n3{+|id|=gg!q{O2?pXLv%B{$eajU=WV}r&E&VhBFXd1^$cVm!HbJ^~sK^Jc#cN9&Whp6QGfO5<4ZC8l|?r`ThAJqP-oIb=^MB5G47xejt;4&lOl$P+UK3~@0=Ny0z&uzz9RcOlJBVp-BK1@VSA8;Z@El~Et){qPh5tsbBiI9jCa<eeShfk-&GsJ^Yi-0!4%eMp+m_hjqSf%ddPx%d(NH4;LHbOb29W&f}rhoSTY=3z09gJiXJ^!)+_|kRFvjyTrBrWZPQW=5x+vnhfhGW3W+uNvLS6<8KHgukG66MaM(p{ln9!coS3OtC*Jq~iJtg~aK^>3+jOG8k75_7m`S2IFPLTFMDRaX<(KMdO&Zq%a~srOO%y%y~{o<6?F;2Sc?yz*a%hj1)(ivf?WsWB=D9TqrHameq3)QBg7z}Y4;W+yw7Y4?3Pvo4JgNa8-V>#^Jiyi&-62JUwR<j62z?MLLU<0eeL8^}71c*9&fSAk~iffWZuVo-p7YH4N>1O5?XgS+$g#{#Q&QZM}i0vAY}Je*eWf!NpY7_6ai{zw$8_3GTCdip?X&RP6khC{j=;AvJtRT$Y;+g%-)ABlZYe0}S4^%sH~QB`njI`Pis#pY}8OhXwAW9e{1sV~gA3{ZK@;rSrFrHMcW6TG5XwlQk@5+R$wn3hy=qSkvVjcWnxhB&sw_w6M`Z~90>k&UecFaM44NCxA4W<*%rB9sz9(J}V$9ZO_&x3H$Sne5(u>rVWr3Z3CKx^YqPq5d&&FPGxtRQg0?dS)Q3M5E{<H-xsHh?wGt<G9OYO?oS040l#F-&|I^<X44t!XSVf2)!5BNx!m%+3(YTXNsNlq--vgnAna(AuOGn4G~n^GxRb%uS{kIJR{p1({Y$+e9OQh15<sn#RJMqeg%Y?9NhTfBo)s%lp1ox@9_P8_#7!Ht896D?baC<ZEIV*YNM|D@RtpYJ00O$79aU7^o%d7IRyQBxs}5KK9Opm0mF8j<(S_+ssrkKrhc#t^cgXMo_9F(M7-&<XON;PB7f0uS1eTm2F}tc0VL-wp!*ywpPRFIlZLzMgGRuGvi}hVoPIF1D|e+V?%JqXnB6Zu7T-&xDT(%-9UW`|%(d(%K(L3hxfVP34`4o>mV`!<Y{v%!ZtaAYe^zbHNausOQMj8E?G&DS%tTRdG@@C>c)~PYQMPZUyF`r!+i=H!%Z1@pZs#xrS?O*Jc^1gnauZLl5_|HKegf<ts6N@fvBY#GKI}dLM!!DS(0;KKj)S(2nwf9dWU<h|z2`NE`!E-D>_;0qC94??N>9-c@L5}VJzG_>OJ)<bz?2<ktceocs7)g(@!X*Z4FGW~kjNUj;|TyG4BP;+9Q(^U+`5irwC-=QoB2yH@XBv|0Ni*!*=>NjHOSAv%tq<+x>eqkzQ20RZo|d%;dqb-A#A#|`NZWwu>q$xlh%D@iz{eW&Tbpry@>aJioBiLb=GPMK^O8@t)-wh<JspA$I$X@TbS!&PlJ{z5KJtKRy__ExkU8^kqsC7kMnBk@_9GSTk?I3Mb@VKDr&SuAEzZFJzs9KXHGp7{*`EZD7{mG#mA6w`XU*?b}RN`m2*$;uC@ZTP&F&}mOS>J(Rg}Z=0?^(?)R=I_Y*)Pw*jc_C#j2tx5JK^b&S9G7aI}eyg5&ImiYn@!4+aAd2!(DPY-F(C89JO3FdG6kV;B^m1ED#N}|cIVmE;i2WrZf#HcUb9?6Mgg(4w8i@)J7lU(<MPUANA%F)l0kukCqh0pe3fx$M$zYH+P4W)`9TV-5xiyHJ?s4V%R@W2U~ua)o*Y^RWA%v%W*SgfIbYx}@<z7L{UC+LMNK8&VqNFEh9ooziXi*0y-cZ+P^P5cYyMrz^&L{%@UgBgM}D3T*2B{0DM-&ly#Qv>lOc@-r|+afxm1X)r8I!>cVB_=m8AQJ~^3HKsaP97WShBP_toYZq%zp6lDjm5Dn;T{J=KIniKfc{I`{+CybxjipUAV-A62*#uWQNx9OA1`>45au7Hqb?C%J$*l!e+RQ-?$VN!;~k0qw4LEWBmn?QaV+HC?%#%kh4}s^<<6T-e#HNJ{GOHI7T&3k`NtF(&gy9-EhKSy;CEUNl^0St<N-xmi?vMI;-?wMCO^&58xXDjOHp%8Zh5A&d@l?*p;HOqJi+7{=R-b^M2QE0$TzHhfOx!#yI0UW=vjcX<u&-~%-{}i^(X?gW9+{UcAm+JoloMGv^q4^x>9$9dJ_CW=BZoTmZSiAzSk`R;=iV4d{26<bU4f14ya{*4Ti*{%)>1L4u(MeUg`zP{m+g#KfNaVrB_U+7sjRI(~F3S{`z|b?}2w3M;<`jw-iEa-C$o;xVzisC95|c2dF3#sqGRNMx?Ev7mOq??Ux+#D^gI%hR@2zdmSIqNNv>40^T8`<F8&cOp6@68Q@|qb%j}IXgyy39{`0~5C+uvxLGBd_Xam+tLQw5OR>cq+>u^4#Cw$nhM-uW)xzA8e#M1Uq|s0^LLW<!c11%7C9Q?+f|Vg4tdNv5gOm9|d^$%IO^^jUj9K$dcWQoM4WXuA;L)|#pVc#6FHngc!(C`5<rVrAxno)%Gp+*Nf|7-r%|eV>Kt>=3tSJS$YnrX&pUS0fZEctuK0T;KuL%2Pq^Z-%PK~~KphL_GfNlF|PMkpIX+c9mb18BVOmZ*WRgA`}OUCaUODsLcu*s5Z83pJa3&|yq@TO%>$Zkv$$z7zU#3+tM!ri~tnK#MLBp;1$_JTp4+xjRLA=CZz?ky(6f#2}mVT}pXBKV1YcQkWJ9!#lYyij?#kZ2swX}>YJ%Y{HUpW!T+t+A4H*OKBWs&cDs{}Qi~@7c9bmrLvNm7L;uZSE#7+u@%N@h1$W!mtT-<@r2!VzpzD<0#+a4i1b}TR+gmkCv|RaXu4Qs%DgU{T23FOSm@fv{VeUoa<4EoX(l!mGXm+tYca^0}T_PE<rq1={l`|yR0Bdi#C9y9gwQ)+AvztbjmfJ-LKTwkyEEI7rVP@IqaEdMt;l3*S58@*WgA)FmNNRBZa}zc^xW6pQU5B$6>l{e5V^FCwYf*AALiHzw=4}LdwUc!#4EI@_}=w;Ekpdvb*ae>kIx5fFBaZp}@h0pybosz*)1Hc=Y}qCxyrXPDxvd(UeNpen&c2Xp~avmZK>FyFs}xIkiOlTnVoE!cKrYV&MWo6Hc`WN!V#-t1~B7B3~fhwE&1TGeVB=O#+qbPkk(s{cW@VM#5?NGhHN3`P!lc6k-1f@e3$3V0DyW!Qoc^w9?E{CGUn%@j$|c!M{3LQRS4Rd9ejU&yxVmSrApj5o{1Tgg@O=Tp-W(>tlP%H?5N_(|_&k>k9k`gCMht@EtwWbY@Az_D3Uku5)SnpY1^ZOX0GB`Zqq-qcL5VWKRajy}9`FvXp}h=hr$Je^;-hxFD52Wsg7!yw%r>>zARFwvg+SKmk@ZIYCqOelS6~f{Fc3Toe_?c5_TGz3fB2%VB@PAKD;J$Ai8?dUk4e`5}pyfWYb;$uYO3NtR7WG!X(~0Pu2BmJ#Z$>CU1oHT2r43IOuT&i<~4pvn>YGD<)a6xeaoZX;+#jz~^X?S#ADz8_Ro#CD?uJ{nLz(#2uI>^|RJ<KnFE?=ZqMfnQ*O$>MY||8OrksglooO2Fv_X^JiI;y_A2Avh>+0ZLaW{D)WcbL<~*Zp|lYJkURqVDlFDPrNAgw`f|+8-cu2<6v+Tviu{CI&6bw^9&TjC`=i%L9*E;N0<o!2(}Dy02LaW5f>BZ9h{*cN+9lMa9fWFR!dDT_wXQZAtrmX$u+8P>p)dJ!By-y;yXpcx@t{>sq9gT@!=L15n$|&p2&i}J;aPviFO2z?I%HekNzujbrj>TEqcYF<0VA}CnAr!<{GD%G7l^3xQ=!|(Tulzpr14?q?<{!ae?Vz2~v5^sQT!ocnBf_$p4+jt7`<xU{Q2U<Q}dY=NTf}o<!C*#-1<)*&6%i{}A7)c<;hs!E}Hrqiex2KwW9Q+pm=(N=FJ}6^nQ7<@SS)Wb!DLbJQk@XMM!MQV2&Ai3VYtM?9}jh&8THVLQ$r@>VrW6sylEpafRoX>w_=c=p{t@isqd*AhdR$y%a?^+J|pBqU}SqBJUi;oco!;oz13b8_T2QPV=y_B(D~dP7f+vte*6(^X*|-m`fPh|)WM!~Uv>xf>g|L5ax;rzj;=Y|)=c{Nx3;>coH@fxv5`hBO4`2%W)HmA?ABt1H0h!WETSk_9fo?ZZIlT$)y}3;ZIm*IVFMxiZm`U2E%*sEdIEW*<7|i5ROI=O$Ocv9FtRU9v4)Xjx7@^*KP-i>X4LsbQzAE`)|b<3V6<{sj1S%=cbJJ)qE^=xd4R5fg?64DhQSrS*@lo0XIAN*fLz9pRMj1v)TgQzw6UOOT?YO;tI`rf#I}?4bUOKdQ|E@hg%-!lz>9<YomPrYJI<%90-~B`{+B*l6KkDQZ|ei+M|%^D~YFnv=(czJ@c5)Y<PwfuC;cP_A!V9U;B1r7;HT#7m-f#UMd9A+!6gow?17ZW;iu$}%W+@iWryx9X=m;%h*0b%*}41~(Su(LxPKxC?aSMG&xb<uvBONd39o)%0~~xjD)9`N1@r!B8OxaWF9cG%R)cvy=2G1P_*e{83{eP@7|+*<=K4V!9Cg(NO2glJx1}ln1YxiI*dM7a2GdFSq)7<-Mwu^h1$`YozMcVcacMUocUM8TCFTAG&}B+}Z0VTP6E%4&6c8FuRZO6^{$>gDJ=zPM$RS>{R4mE;zb*k<0=a)-&oiXm(0HiB?5URpJ+hM;=ySXL+xjqe{fqh|)+yzO@XFrDRLRyM-UUmXsP&e%X1p?AIBIo>LH1AX09kt%MQt(4dmSAEt8ztfpvH#c>M!_2Y9)Fao@DPBuP$L-f*3B)$-v6JGmfAj6~|C(>OpvW_@c?aE|C-`zW1yWaJ5Z7f`)hd41G;VIBiYpSWCVRLc9unY;q-maO4kMr!BXDU?fn&<rRWu&nZ8AU~g4)~u3MdeED&A5CfA%9=z2hYowGi4798s)TB71W}dskbcVR5oF-uslZA{xabqYG~wog}24~+7jRUo>U2Q2W8fH&}$F{4a4OX3kY<Q$>camsWT48#)L>gwZW?(`EHyu{3}c$u^}%5n@46W>`J~+9+b30PyqoJ@!7>3ldfOn`T&snmjD7(5g_Vm!8%yJ;EcBK%Ag?+e@z`c+OmRj1==->IIE&)Y5QG4bh-po)##bdjX%pIZwM_xg0q-HsVDm~yCV_l;7AYf2B&gS4Xuf4G@LZ8T4+vWI~8WZ?MxRZAX4ysHg^N8H~c=Utz7m&J_9F-(zXEOmHU0HCQligU6?g>K5pg?ZDQ&@pS4ECxGKQY3Z)8;E%a{70&9OumeIL0DX%5=`kSDe%{I2%I3ax9MH%ooZ{2eWmEQq_QWe(7aL-y$f}lkElN$8qb|Kfxc=+#~u{22uFs({rlx;*(c5~z}#J2>oZHHAyLfQ4M4wNB4oa|wpJALEz#*HzEDBNlm;SDGKN0ozS7ZY6G0%;g(J<mC92#`-@k*8lOEz)$cvF}v<!RFMA3txA;l&0(*GW51<hbTIO2&I_;5rGCqDtVV<TO9_yvDh8Rx3vq=%uf%2a$?nBTem(X=Q4toAc2*Na~1pbj=UxsIjn3uT4|vN?JdHK5C!ju?sZC{5s+BvH@smHS%+~yRQqBX$ibv%#mVX_Lne$)vn*nOJ&cJ+{s}TddbXeisA&Irc5X;kcnyBZ*9*~AG%2daux2%4LEacT6Z&<9b;oT~g`>`joETqAE^q=6cTB3Mh)fnIU4`$_Tx?c4zBDFUP6-(PZt79uSz(c|s%F*A%z5wgV7-^3Gn_!RW)8d<;lvVb4g)f|RxGO^4RX=4u!c|-E3pBjfxQ(-0zQhQm-ZtwqA%d-NE=cu`ST`=yJ4XqGuDflG?cxO&12XVag*NNQCEpgq%CJSsYASmHfM-UiBbv_pGlZX)Z}S&`-}ul<!<^$jM)5Zs_dz-6MS&PRN&_Zd_u~^;mZ`jE=*|P0N_%g>h*kv8v$RseJ2ld6`sMuS5dH#q~oHvR-J0Sp`A(f2noh_wg?FV=^;FX#N-Y_V#<AOX3}TWElD>AQcWpxklrxljbVtRrNjl+L;Uwyj|3ekgseL#yB2Dyx`UYTgjL4In}?tns*T)tkQ$RC(!Hq$gk3HjE;*8a@knpuc_1iCz|!hf*Ftlf?<y3`aZf_OTQP;=mL^40D`^evO70MW?<^?88BHxiyyXoZ0y)n=93}^d!&xGV5FW*WRDLQ#iDmIKU-O3~i=K%SouC6{Wv+T-y|;hfDF5Tarsy_o>QKW|q1(;s;EN6IPMjhZlsvjCZ;Gd!`+;u6;6E^kBMXlFE;Srq=r?=?f#Jn(vvO*|c@RhlMb0jHxQr8~j)~`2CKB8xpOSwZEE?ZoNyZET!ktCW=Hwc;zBvg!pP5PHK%j<nQmy)hKE-!YuCW*qJw*A~UHZXQh*{ad+NwKFazzz85*R82k2wRIg=fi^pJd$6t?C=0Yb_=MA8wOZr9Ci9oN}n(y0x$k!4LJgf%-pyA5GE#>9Jtc)~jiHAhkxZY6?b!WU9JUtU66ExRNEKwY93vMw__Es+Ht<-?^Z2Yj|5@TS=YvfFV>MJj*C*%M~fM8}CcT+kmVTsxku0W5c(17H{FNU8jrw$i#V<CQx_43xWG4MD<tKFuLVgtGx#dqsplI6(ARvA^#qSVKUR#lL!xsr(lx`%T7!}HQoYCZ1PK;tzlpXTjjp9dw;T88I1+tMU*lfdNc-X!m#Hf8hbbTNfr3}7#>2CLWi=c)$c68-qsk#9-f4EmPv%eI4D>p<BqYq{2P24vh}-<rDAYv_}?vDl>tzyTAa70CnysET&3B`X{;q*fVJS{(yFspW29x>n(=`O>T2RGJ>+WMB6)vH4mJ5SCr$3Sb*x6F+|&|aHHkf^PeU)=`5D8Xn(S87VZQO%%4lj3LWoAirt8`W{9Z&RCDNsLC2zbS6<;h#Vm-%$*Wh>6OQ5}gB|7XZ3QL`ZR@D|$vq2o9R@}Ui#H^U+8FZCv20JSSl<??ndyLW@_yID9J?@B)b7BpCn`d_pq2*wkb0$uM%r4nCCk^;!+C6XDoxma(7&Zq?1=%%|Ul~y7M0Me7HmM@8&IbZdB()U;C8SSlW}-ud4>3gWc{$!00vCOaCM$lEF)^G#|Dz2O)sbglsQ=lGbywzfE{=oeAD{yywkjnXFkYZ$F(LN0Y=^4|t;>UVQC*vOXM(Q%rn9KDP#axtkh^T0uRo&wrbIgXCK}PIQ=#?cT}O3MlJ*v>+yfq&Ue{+HBprZF>ZQala~Hu#y=Q7HbiP+kO?H2X0Ymn<f2HgTMcZ&&Je%*DXgk>P9EtkIL(SOz#mU$X;*bzgUsLz%F${x^jDRfLp|(oc4xm0*YV4xJBzC&GfiK1!|0(qoNVDIbK`!d9K(t<uwkgowcAk_zruqVr9D7D58yW@ht?tb{RYlFw_})<bbS%9hIhAmv#HF_P=a_nu66DG+4Kr60BNSKiHA>JGyMnqjkr_9hSJucZbe`A4{%g>gIRXmyyoQ#y7YJXOMD_yB^0G5SZZ9*Bu`fb0!~<$^t3MEjC0_B(&QA)gX94TG?M&9ZP?-Bv$5u)(IP=e~W)jeJzMZ!tz|32bW;vXO2nTdB*u<C3!N*nkZ@e^qe2oi`wBuV}+khG<&1K1SB-@D+w`FhXiJ6`;rRQE6KTHupH_r5!>RloSk7&=p?){<b|AMaHq+}qi8+a(OstiTiVDWFv+Aq~en|I6Urv<=p2>Kc~1zW@f)|s+BXnxH!{j=W$0?qg+ICFoVwmryJonoEwOZQ84)drVZ8X|L;pK~Ty3IW;2#&1NYy{(K==fW#<gf+jSt})Y$efO+qve&cC1rHCW4xIZ=?;Li17igOO+AD*CTX(rU5Xu82e|bJ8>H(L3JZ1lRv+cysV?i8j86q6GGBub~g*^XqmRPZj!kOR@dz}r-<?(QE-toi&6*!Zf)Dqb1{45PTFqoz#e~joogk%-T=#!aS{SfCd-;4O(5KSN^5yhbZ02kVSzue?3Lf9W7kiRZ(&C0>d@JY_Kvb&@rhsojFLCeCHk9WNagQ+R-!rhK<ArdZ~Sl=G%yKO}r!H8+0RJ_)RK}}F7oqL@I(IO5HiLzN|Jfafudnb&-D$!AXmC;(#V=QKUW3yR!0U@%=HWESvddgG!7W4j9#0yTQg8$0_w}C(WdE<@7t{k9fLP7FyHQ@X!*Mzv5`f~2(X3$Lli79{VGoWDugP?G%XnBJPW^fIjkl4<|vRn6*$!!+0blw;4fL0m7>nnQ6EV4#1830QAO<C-0V*iUgqIX4v`de1raspNyEiz=GD59W1tTXGf<PB{5Nv%=RnLPqLw)2!_@1w$fWNPVPX8nF?D*D+eVPN1T6!2Uqodsp#=@@G64z@XW8e}4>W;->jbtT{?b)Rnb9c+_xtj<i@QAiY9yfn8rOfkkY+MaLf+pX%A+o)`wXGu_9(c@w6)ap$jsI#8z%m|n#!|+8X0>Vnl<f{6^o#$Umffcu!6owsWS!9=3u@%Yo+Q*h@ZVjm#8p!g}<H7Y!pll<AW+=FFXCz{%SR$Q;gt?>mL(5!qw=}a;2g+QhP_oUkNFY5#_%~3*u!M-q6cu4h6>O(t{UP;Pd5bQ3PF9ZKszL)+W&;0$)QF}C5X>~L$e5u_O~5Ok*>BCEt%W=hqk1zFM1chEVrA#BQX4EW6TSob1I4qLbRp#=9dS?Ip^NNF|GdGLJ_FQwRmT_wK+em<oq(<}C3R|UJYh88NO6tlD8J~m@YnYZqt3}{ETBO2utbBXB<?gw8<j<Bj~*xmjvLrVE`2;QoQ^0+v7)OFgru=ZIE#i=g$o;xi*1{7{{y}8^FslWW<u8p(r&&jaa&TXjL%qzWy|fMLELbqS4xvCBvO4reZ$I6Uh<x(>t{N=Sb0vioq8M0g6(BO$^@BgoTiLJ+)pLQhB3_5kQiFc6Al62EVOj1APai>ATh=oBp=%*_h8-SK?2X)v6>b`CT<f;tCj*kXOOCY7#EO}iqW?rdyBD^NuRC7pp<9TmS@lrW8lNnUXJx>WFQ7B_(-*nW&aEx5KN+#a2apfrapY*ZhL_FYI6C;1%C18az_x%`T(aVzD|r1%_!EZLxv<M1Hnvc9Jl*~jFocdZw-vS_E?q4O||f1fXq5#v|<?aq?Do&HKZt?a1jh*v^VV+UBs1e6+ww(a;v{Bx!|Pa-byhUkfVNZV>0ikQijdrbwVpi3*5}uau3O$Jk<v3Yyrc5FM(Nh+^g=`Os@d1gy^RtlAUG)=rOCIJ?=`t-%#wc7f2hUWqi66EOgF;RVZM}mgN??9eQoN(KF$-+|89hz*tJ<$?YXF07tNIO#IMf-^&wo_y*)<s))Cn@sLjaO%`fL2RfG?hUp^lTd)}~dMl*61lnoiiJ?;QqXN&oLYHREpj8Z|^JikBl4b!DG-1EL|97xfFOb9BI`_dZmu9U~n%tXLxu&Eei&n^Qjt97&5|Ri>Ed#NuYsLD@APllx(z<zd=h+&EWlkBrW7ix5<KQ0pzXd=dp-cXb5nHQBPG3@Sq$pck^PO%IN2=_lpb-=T)+EhS4L`aqfvxAi@d8=46&-l4zld~v`{po&`eh_-c5hv0MRY14I3TWm)@PkD{Itdg5b~Y0Qz0J~*iBr+`iKmh#L%~*0WpVvg33J*9RmiCGL@;lqLa(j1h@MF1#m)}=<pfOu<}vZUp3Wk97<GVmA)*Pp-I-i{{nKfUa~oeV7bh9c)>^5rwziXuZIpZ2nGu0h{PVWSk_^J2$!7k-sy0mP&q&JEQ5{E@h}d8xPop_%Sq`}@ygyg8*m6{Hwy<WWj$)7%|1^*V_jIo%~ak)|E4RYpi|Mi@%LEQ&=`<T3m30KQcnS#f3(>pF@X389&fF^;uKNFeLu{4O)zq8^erIY@=UBsFL0bzdUP#5*YCu)A{bQZ_u3TGhwj1adPmA`)jZ%w*Ris7{4+?%b@Q+5)T3|r9G0c4Nhb?X&xI;wsO8WE3g|W@@NSqC`3M)}|GC5yZ>@ib%>D&OYpx&;0FHh>M!WxZH>*1_=lHb8>}$}&l+&{1ol(W87N8r4#q}-a<5iJF@&?2D*HOr4R$mO$y@=!UTr69^HLN{>JH2w8B@Ei5JV8a`OCT128E8Wl6Ad9eex<b7=k0=8BSEZUREqWJ|3{p)ubW+DJ{Rtgf#iYdDr6>FAiCrQLPzU3M=I&)SgfyPaUa}Bf%FW47RcxVz*QnM%l#E>`v-`Cq=t!IRTdieF}0q=kO(TNG|MssOTULv=(ZYfg3V8@k`z+X6;7hNCNc6FhRz1_IYRm;{T1DrtA}>?;JGt`tS5)4U=Rq&<hMZ*F^MMXBkdw`K^kzgsw!sFlOj?8<WoAnqssfN84m-Ktc``nhCYw@nCAlIHT&Egjb5$tjr`^41x$Rc0HY$0*FagKq1B2advyc-l7JLxJ6|uqYtJvfxD)~l-3}qCH<L^(F346Zo3#UUCG<sh2`Kq%+ng{$E4y7+I*`WwlYK5zh+E7tY{Ad~2w@>(;7&GJ3s0;Bg17sP!~&Ja?P~UcnDO3hdMq+D>N)w3#PF^1as1n?{m$lT5L2h<a`L*YP45hml3_<^jBK}QlboROt{V3S+q1|QidF|Bi0Eqy@5At(n<>TZpIjq8qS5V|onOZKmq_YZxHxmoUSTvL9OVE=bpz*=>D)Ug3pubo)qMm!hA5DZJ*0tsT%}AzK}kq(t2**}Bv!u4qC$mj?dLt5o{yf<XD(y<#0F-<%K;tQ%Q2V@*Gc$ncVR=C5Vp#W_UQ6G;iCG{39AB5z@<$yId#8CMzI3{h{o@O4%T*25`tBA42`wAJz}0&yvH$fztwtCOpp7IkpBpAYl&3~Ch9Pw?N0^1uEePhSlWTtNBk^+-?Kb{xP&ifF0fMOQZph}*@^KYBGqtiFBgE9??5U<8z8cR^Au0H5btctc2scGgIc~KdIh;vx4|70<A@`gAs^nf(b+93+Wq;J1M;~NL^7goO^v8Z%_#}ZR?BQbG6T@lR~N~HxYk`n82k}MH*ru2ux;q3)1ZBY(`QYH2qi2vn43pZ{vy|3-MAS85j~Wfmf_SV^}Sj{N;9L(F&<!wsi%~cp#Lz{Ih=(C9yD4054y104>vQ(Da8}Mz#^+<)-BgQ+b{JK@5M_E4n2lf6{tozdtO)D@F-Rg1z=kiovEs%D-oH`5VG|i#pe%WC>sV(Qy5>~pe%=|dRrJqYHBB|*^gpttY6QlB9Z~D^K3lr0h={w)_Ugt)wVIN*NVDax;(MI<P&_#FBzVdF)7fXN>p~for>3kpb#ja6X?ogM%E#YNCJav+KX7WCfY$22@U<zU8HSTj-X&@Ch*vAbnS5se)d2K2-l!Z`g)?oGA3SGb=o&NH00m|{cdq-A&Ni?V=a1P3tN-D*c#p-u%0wSXB4(_^0ZxddUTLAIsmPfMK%jLNnK>RA)_NP%~+kBB#%LXCu8?5L+5``qngjukwr)Pj|7E)5<lZpFQO>G4>Ew@8M3yz89}n)R>P2O*QSE=mJWPqFsVB-xrY@^x<4Jcgjt{Dg;Cmggc~@LXghu>`-ojdQhQD3Y;Mj!@;YRf>YF6z=h?EyKdULS(T=#J@J`4Cp@;!0PdPG^cUIQfEVD~@(lx8}6(|o!^^DX!Jv=LvHi9iXGl|b1L|9mF4vtN0%X2mm(AqzcS{Rd8h2u^58y#Ih@tho-nST1`al2j@1{stKxycHa%#E)5fvh^xRgYQC{DN0s6BvVYoLl5BA72;$vvzh75~om?|Jy3r4NsA8OJh3t>>!3+g-7u2)IZ-bCzO7-UR2_Yq9@t)NK@Mu1%wHRb!-S=N|aK;SmEu*gf<bc<$fMtZj&r8LRu+GV|AK+@RCjvP@&4*mN-an2Vs-7O+zbfM{!m;1Gfc;l}%TS;Y}VWA@jSF&f9NzRUYmE@YhJU3X;kco*smCsm{1DAMQ-T+5}Wc3UAk348VwBgh-gXItbToDV|Q!cuHlxjqbHnfJca47;0&J)Um)zisUmdQ&VadgH;GwMJQ5f5&mO0Z34fuQ`CDaSbzvBZV!9Kv}*-4j{t}%4{NtQJA(y2!O!>kb?tiYez>Awuj&$Gst3pmBuiRRQHUgmZo134nTMSf)TMd4zoxf*L<4k2ygGcryb0u_OwE>*f@&EMqQO&IYAO+CZX;nZUJt`B{=`GNP!8b|Is6-Qwy#wF_a{&AF-@mUqSx9AzutHG4{87L(_+Ts4KE2TO*!IYoPt%MRZtOK8Mc4%S0U0Hf~Pte4wTC!EAIS$Q3>%-5=xb*Nd!|9Gcbk9z7W|}DlbqgU}In}0t9M6=!&1><AuuZjKoE}CxKOjjj2(!M}|@B3JS?n<7zZ%=HQ>h>rgOL`nWRlpo3}Qk-L*4I?DXQw~BOoV!3$k-3tj&n*;xIW$uY(6I3%qo_d5uQ~NQvr{xMNuW7vTAUAg(m&x9wy9c{{c@^0fH@ig>QB6tuh;5QvZuHd&sJM3|fxHbdg^$Q);%%qt4gZ3;fQ?<r23JWmj;|NWycK@Faoi~-IH#_R3ZKXnKwaa+*JX(gI4Pkv1w0z__IMdoAHj+PK+4yZ4VX(tnvS{jT*m{dh#C57Nm>V5Af%SjttRA$seszvNr1OBjq=)em?+D*D&5mrr@u%CU7%aEla1R=3Huwd^=x)tgJSod0kEFG882`TbQYFBpx9;r<j#4(p4PBNj^e>E#Sqfea~U~1)5ZfD`|$!ItC`JQs7y>n!)rUM@pb*uZ(!BSXwH>*#p$}hB+4Bw9Wc1!pxqK);{Q*0Vqz+34cW$?$^SM9>WQ#8k%y9D8?jaMwtS^d(FY}ogU59;p+41|Gf^uU?B=~zqNqX8BZmZv{sa_Rt#}eHeAV$3y<$>fYzY+py{)QzxiDKfV98~rT64#f<01NN`Tckekp|w%5b0Jh<m&B37y}u2tED#0XWQ7GXA!#&|D7qSDAf}!pAXXpsHM4a?HWZnQBamWHBjh|D6*ZqKJ^<Pg>IVEV49Vk3Hb}4bF0Qox%8<ypL{i}KD3ub^B&TmNw0448XcBwjbXUY(VD(ImI1ac0}hEyeWrpUQdcn3hmUYIyp@|rZ67z8J=e9Yuw{dOI9y$Ral-?EH7{X@huK0q^#bKDsu9A@L92OQP9)m=uMTy;Oi?q%J!hS8rhrNC%aFfNi<w2GfD1GRNYcvM=F;VQ=Tx};&~{z=e6-oG;=N|t$>M*=`Hz?$F&MuE*9YX529+5RV2@}cF$)Vbk=JE>U?BuS{Dz2$@`!wAl<f|c!Kl~&vCQ;|F7+*E74IMmy2?+<(Y9)u@CrnFaL;3LjJ}iVgB1-a19(+u1{818Mz%nK5XYEvrBvq5?=~PpgVEI5BDwb-TY%DjmqeoLUKiXIN-Xz_TDDwif+Jg1A-x35%>%N9W(HF{YxtROZ}wN{m&3duf)>jY8(3r_?X^=#BP@zj^|I?SL+B&s6BsE2PdHqfEVcR7BboXi%)J@0hlJT3uRR-GE_(qy=vZoZ8u`#gKJ0n!0suNkz(F{`XW2Pj3nVD)9{^i??CwgyTOYZWM#_*cTV4)wT!|Oqx11-Dwl&hT;vF|Sf8^afv7$c4ix6`k_comfKw<Zx<r+Y?Qec?((Sh6h&_xS8;6Ij#eji=;e;>MIuJRQX??bJj2e~7DrVmy;25Xo}x|`N>_z|IG{IrKOk6BDCa6yH0XFm<i$t%I+ua_N!rT$?Zkt)CL8{gkQ^D%l?=Mg_g+$uXJ72)??&6N~Y|9=AQoHtW06-BryDqv~DaU@P2MbP)CL}jiv!<|R}o8-*uzEoy1&*o9!4zI^FZg#4oosyItqq&WTQtt}Le;HSbL9{3Kl2r@$>g(vymukDv?PU$tXo9?~0xN_&K4Ye%EPT@CtfJiLh}QwIsz4&t=(e;&JWYh~gbD<G9;(Z|x|uF1H7~qszGVX5^k8vi?0#>J#bDKmf(he@;3Twr`&j1>IKIz9+Yt02Y{iyc$2-cOv;#Na3iMG4@4PwP(m<8<LX*l@O;6fNjOcb%4$X!kZARk72tcI}E@tZU>t(sj^Cl1;#m2;|1b{Tu&<A>WsN^gJF_%idjv3=R#BPvcoZ2Vu3YoW=>a}~1T#R9G;%mO_3!5(wy|Z~z3E-`puX~8F^xU!QX25)K-yez@(DmBH=PQ{LinyWaRuJkl=SG%et%@L^JcNLxE|8~7a)<d}U>L%g3+*Sd03x0JBrdr$?yI(3Oxs~LQFJ*Clr8u}8(7W*(w5aHXnjU-t@8PnkJ9W0w;*b@i9>w>5khPndcu_&Nj|iioKvY$WSm70a%zr+KlZDJ7rkh_5&l%Ec&z7sRi9d(jRB)L6r5xx*#zd=7=qT_4=}X$5vh7vl^@4xS4(Fd(w%;ea~x)w6B(g{T!43jWg-_GD48_BXwMy;GfLXaT*-!*-P6wJS`OS#`D^%JJ~#oFUe#j5W6!Vhj3Qh=LJ>fLi6}o(0YG5BCN9aB1MD4Na|#@c`~2NqG)f$i$O**m$rXvJf`NKjgK>7|aum|O0AOu;6qlz<iu(y#Ke<Z}XKP@OWvAa}>zrR9c57N|$QjQ}Q!~=Vd(Y34!N)F16nt;djWZJr*2uO0Y5?0kIiqUvW~7E#EF&Y~Br(Cc1L1tTLiKYq80&hyb0MmdTJ54{2?3GI-k2mR?@UE$^>O9O7MLpIrds<ZLQ3&nQk*0Lm5f_=$dh$8NWh<%%7%I*kY3r!jSxhp$np7uN6sj1;nh1s$?=H7lN2t3rq+yA@*Yuc??HpFGB9EEBPwhRRLC#Tc^fYd?(yeDS;n;7LDX8{-D$u;h=o2;#cRR@=x`A?5KLB$VAI`%5JpDn+Xpf;2mV+3^&~9Bun{eNcx1^TDFQSt4u7J@Q$J{$b2b2hy?53G4ua#-0R5eGp@!;wb2Zo>DqjvpJnPWi(nST-F3KMWFR%|k=pVmWH<|*UV`3C0aP95OI+!4Bolf#clzq9n^u~Pt^5!y-{IQ5hXjRbAL>%!rQO7J@e4(|lj+z&y4L-jB3DNuI@GSm0eh}X}fJb2g4I;KoKRq1uaB%217GCuQ-SPH(2+LD0Svr;IjGe1|mW&Bip(la9NGjmz(xFPS#uUEe9(@`)#@vN98Xeq^2J?E@^ip5Hb@s|`!*v!Lb*?^O6S>VB_fUoal8%{rN4iW&=Y6MEtS}vH=h3~*5fsF_5w3_lUd`XczZb)yJI055jmT~i^gQeNzahXbOAEj~@E?eHr8#SeED=#w=xKYola<JV_7^+VCK(kwkQg%ax}c+yXEln?%X{c<d@Ip%6|;wa#C@Pot8(>*mlFP4-aEmXrfkk56kbxMtF8pqC{^_{Q~xl+g-tN7mxiA+VsP0u80Yn<Q2Bl;sZ{uB!;D94jg|mWl=lm>GSx8<3Pec~46kqz>9MbXQgLu)0^x9+C>?O(*U{B-5}YK{{M$czWQOzu%y#6sNoK#YMm7*<Hky^Ax?_Y<k&t@?6Ej(WO9j=(YzB;wM=h^=JT)B<Kf@)*YXXCK6hf!1TMHZ}3UbXqIZqwby&>~N9T|#=5BS5<WUmvDdyo|i>*T)tXhbS_6Hr8rQ_z|$XNt-2Yh+lzV0#*CE2K9zOZtKs*9^Np7n))y!A}{q6~G=fED9>Y>>#B3Cu~M><q?|BIME|=?pLvhcjKxb8*-`kVhu4fh+534)D@eO7Dxk70uCwv@{gRVc%%gBkf#V#++~#fYH`UbAGGkDv3y&D9YfMA$zM$_6%Gt^_~)kYuv!eNcnRsL>QgP;EQA)}TT2Byj8c&<=4l9~&0u_s{e|+?@zP(`6ajd$N+F*Pj#w@}ar)s=&1P;@ONT#)V60Fh&24%6K(SfGhNZ~?p*8SfNy|f}1X;5pQ>1drlSJWzt=;y8_4?9x78?gN4f_@$1j={$3k`w8UVoL-PG-*0!Rk^c71$|uq`mS~9=qWDvAks}Zv11%Dqtz{1HJz=sKvB)_wUS<U)RDid@EzA8hm;6nx(yv=80|@OAuvQcltzDO@y~dGVHAgth_|_!HD-$S3`xU8Wo}S4=KW`pkYKhk{J;3j#3ix9gAP#M12#!PJDF*#s%iu)H3uS0GfAnRjacFRyaq9WcDp@*nGXnVJW>{XKw}cINC8C8S|GWa8K=nfO)(Z<mVJo_bN&}H@-z2h#uFPSD6<O>M)v|6}tfuP+CiFj6fAX*7Bsh1=Vbb5=l19ml0g{Zvo7QYVj$2Lml2|5|SF_T0)eRplBq~IqrhZU9*f2wAKY5X`&!_2&C>mK=+Ib8SENR4E0*m#M=1Z<_x3&c+sxX|5ujS62WZ9CW!OOkznw1%y91%j#Me{k905pg(iQ`Za>Y){MOXDfW7LQ<6;=w_gSN9=N}(uy5g2J6RLa?7|v0e#d#xhFIr#k0G6FBnvZl}C0N;Lrqt&D(uM=Y_vBIPA@Sv9)K5X`?>T1-`~n4LdBP-C(S=hFfK$xA5;VN`wf$it>D~>i-;J@D*;PN4umwc6ZCrj42AWUP-wG_7-oq0{LL;qqf^^1sGFLI$m<>ObreXVaE{#yJAhs)t`hcnOzil)DO4!3qlwfHFd2DCHKRo8>+mm5ZGqVb*+acLuZNoM13Z|d^mmWS2`C|izz^Rx=6NsI8O=*dXHJ@Kki(}19lz>=)9|G|Faa~gbN*&+3xl?VN26%~PEv4-&=g;^0Vt(B%-S{3la9t}fAv-RITB8jBXv>{s!5D{A$7k^M0t_0R=l(Jm$-Kb}FUW48arR;(@i^nBf`(M`s(-I?t!;|m78Lmp3XuS<5PAeO|2=Fak(ybTIZjofQ67I_V;q=S(U=~s=}KY|uu;~h2BULh#lIy1O2e{XfFt%6C3Vyw$m!{yp9H6Q>v#_fkw~gFoFr-S9fb<_gOK#J)mif7R#pBIdJB`+^qmO^L}7!+c9dnmF;1^V77s_a?X(b{fKc}sv3Q)Kl7e;TrWPqRtDcNmrYjl~qGof@l+d^qY#5_2x@6?E0piRai4jA1>WVv}iQM=o7D8i`n?<x<(?FePJ<h07W+-ZNh+e^p7Nz0Ag#;+qOl`*bIg8RUI;s-t0gT9mAfY=XZ8<g%{T}1wX+%N<ba-{aXcM$C39cV?fO<)*3SYqQ$TwxYr3Eb=0=1Y~c;^7GN~1Sapde94z{Z>yM%puoDsN#;z-SW3OdzlDKQoS1GT}qs%P~rZSfgb@s&d(I<#yR)O%LWiLm8%8%Ui>64a+DDzWt#mQLsS@7}(f8&PSiqxnhDO@z8lt9Vugg#HSqQL5Og#vj3Sv;?+BY$Nk71#>w$n3(1XAMVgWS#$Kt~=c(X4zUo(7|M^lM^Up~1J&FE$<J==s59x{3p~dSC?lKVRD%DE!(M+<Y222?h{k}oG!m>ad;!dB6i~xzkr3@C$l?JENa(SsT2@(*CD}0?IGE9s0fJ(r#bORfu6YHSNmnrn16S@g}zxZ#|W;I`_bG#PHexGG-gDF(?1OAE{4A>yI0$fEOZtIYsAF8k;?keO?F)(t#=?go-gb0A`B?1??Y@4!a(~2Ysqzskm%ax|Rp?C=Sb?ZZ_<E7gcc@~l&8?l)u0n##etGMiS7<cR3d+fFQX=MAJ@({0u#(s&nPREqQ-J*X+i3$GOW`|b7AYTG>(JZwwBZn-f$G7L&=M&C>Tuh!9hFKe8{%QUffJa2FmWQs2UuHI2I~9Bh-iv=*-rI%O8fI>us!X+?j#UIw9oIBc(!@~@3}WE%oXYv`jECmLvD}uQUvX>d=Ya`-rI<#Azhpo2l2E9xgia??3gELePeR?SYw#Pk3)iLic|PXgOJl?;4|Nnx0(_W`Qc}+V{H<#ROO&k;LAI{MUKExY7*{3_PqVBZ{h&Dwd!J1r7QiUs5h+bfa@>$ShT?^ZV?ACdApZpA%`MfzT3`rp5z6F#SNvm&3EATDg&+)c<s%G>RI5`}fIsetcH!=UeSQyB%ik)RLOsaQ?yp~l#x^JkFrC3b@rVqwtZSdtxPBVbnsF>#Q!IZOB>Cl|EfPyaBG<%E&RX1w7LvSlYJ9Y?LlT=u7~G!5a_lq#A)eTSC9*X%mehrL$K&`zkMF-m0~wb6lk>F$?$v?hBU8oh?(a-D!(9|2eRnSB(M^{FpKZ5RQa=pi<^*I@1fmj>c;1!oXJyxA8Ykpup@(kQv191bnFzc(*a?HGCVHVPnjU_s!((it@#G2#f7#~Z0WHL&BpC8Ox$Z~p;7!>$E(lmGiB*BlGW#HwDA=+Lmg9ovtsPE?Sa^^7nGl<pLL^s}8bq~~hw#ViB^Wlj;LalZqZ`}x?f`~r_=L(hgwhe@qUkXG!p(GBor%Vp<9@;E=_Ql-Xl*kVFu+vh#ZfrURf6nhMP#Bki~&V<S#tU$DE*c32qYlkAO*lNfyp#?A{_pelZtHV_~^-v3Eiqu>eWJ<^%{Y}H~AO9WIm|<P&dscN3ew?J9Bmf9J8wDl~-nsIq_b^o!78YD~O`^cDBR8kw5pnUr8yJlmdLkK3af->?(SjL$kzgYwVM=+?)#^mvr|3H+NR8Pt<Iu5Ebcw3uIm9G%v&KS=#VS*yixqL;qc8MqzpW!$?~vv!Eqh#SsS|gN(ht@8&#E;t1SKF9cpKZ!+$<pUK>>9m(JZGcV2)UHHG0p`ZT3qJ45*T^+XDKMX~=imw+&)zvU`P1%5y({q#8;DDzvS>JfP9)wJG^i*Nu=Nh&{zz`(Mi^ATA4)Skvc)H?#cfy2oi0(IndPafFQH)LP@9DSXXsG&$9S`B*NtzRmW1+|(*S|WBl#OoP<0h^CZyz_L1S)tuaF5_NdP7>!UMgxF;`+z1N~2D4qdPtRL|H8VeMWP^vw4Q?)CQ-&<qY5r&tuoK6U4fsicuq8%}k>F@;p}YrjXafLH($VZnMeyaD4c>rR1);LX?XE<i|Dt=}uUWpdOtYG{Y%G0s>>`UP$IAI9-w&G1TcXBpJBAu%FH;IM0^D6%NY>Ir~o~+Z9fL60lS-HI6U^Eo%@_D+2QqR*NAk7NAv``t-*J#(a!z3(0nW?EPgb!<Z?o1A~x+?oHiWL1#G_Uf*J19Yp-qerW+*j+y0(UCsmgGyMH1uP?~H1%V#I(J(mFyt(b#Gz3rLpJ5lDUH5ORG8vkY{KUc4&-eJ{J*%=l8IP&^Y#P0u>4?*rjgPTBAYG(UZR|`#hq~C!__hfAkAQ$J7qEM^KtOX0Oaf`iAk)vZ&{OMBU#nz?4>==}4Y}MWUwLc8Xi@-A?i#R_w?H!z1~Q$@JQuc3QWeQ&TaseQ0m~$!p{NKZ65Ss@fHXvb7#2{H1LdS&=t1-HEWo1DXYdK?Ak!5CuV7cPf<g4ouuIfing;+?^%)mF?~sj8yCBq|+0DpaSnM&P&H+J{<N|zkniNH5jSxjX^7BR0RF0Lkp9!5`6#zzQSD`xLEwy<t7x%#isZc|${C~yrVkys@E`W8r!Ps7V)F=h)q1^LM@ec_kkqnQ7S~+x*_-A($o6jlZY~N3rGltl17=45)KbVI;i^5B|YWL=8@U8kQcCp_krIp#zhZ5zHm?=}aF-vxAdt7KOjHqt#v<gHm<j3>)m-~vqYx1#D0IxbG)0D_uBjgDe5OGrxBng5;<$m@>21tM61|pix{zFhxB<3-{T6vL=_x0;Ot)vi3J7m^D5Vi%BFe9*fnD#JVxGd-8K1QB+=oi^5x2fE)!^ayMFz6QtuhAC7pJ+~KO91NJ0!I`3(~s^$Rmst4JD@KI2W2wl#Ppz%WkG2?GYAh$TxtMjI>lW3tl^p1fW0LFONhSDgExBUvY^275eu;J?(!P1w20O|c|BN+Y8ol#Y6#bc?F}QbMgC!}p5cloa-Mq|*_TZ*1HvLwV=YJxCH6+H05r7)nT~lB4eN(}poU&{@<!aX69@N233Pjbk)KK(^E^XA2$QL~;P%pDG*f!>L1sj`a9Uy}W-7W8SR)_1d4&phEuRTI-_Q1x2~OYB2rP7%^P|A0i-r6bOvq3I#qVe)OLrm#DCBQ8<Ni<(Wq0d5c#==+%tIuGV}ma5Eu>PxAL}mexxcw%q??$0nF&#%BX{f-8`_+s2|v7ccF=LZXg(8o?ItJ?giPsoKtI0J|Hybe!VKOjszz)%(~BUeqruJZQVa4v5~0%^0z^syhVGLzK#z07=tF#oBcs^|Odo0ucLoa9M`jx}5x>6uwF3e_gI~6&bt55Lv?px~g`%Wq0O8IAf&hmAh5(LjoRa;{N5}AwQi`)bAkdWXU_T|3oEH5bk~*VeBrX^8eNXaFrKALjAxC|(mj3?!(hCqEJRV2o%ducra9;eJ|8L8>n#bIqweN_*cBsy(Gt$c%W8fut$(F^a_)UL*_eaV8boD6x&wymn2eLD-E@tl8xRi$$(1V~!=L2*GGHX<uX*2Lai(l-Q^cW*5%QD(=T$eJta#ME7<2oH_0}}7Mp3TYr_Iz~IkM4CRcW~|VpVT_JZJI^IWCf(;$^ViMpdvC%9?H4`jizXOcwxDt$#9*675{1NA;-4x?X>1fi|_M3NomGh9i7mJ&-^QVQJgSaHvG=_f~HOAb}r{4Bt8Te+c5g6p6Y4Z(@83bKF{O6O(V621yp)y5KWcMeiY>vO_dK!RJA#+HbECi@cKPTElNnr&(^-9WtPj)-51(vH>F)|{;md@%$2PTzL`@0O><rO%4{~aO|+4-+!?{fqDPj+brIZru?u5-J#+r2E?hdal?SS))W@oFUvLwpe`Sm-93qCfbi}{j1RjZz-T9PbuiCp8hq17-9D@Uz^kBv=Jo&Z4E?Z4yB8>SJ>#XSTW#MYEQM4EJ3N^+?l{GOMFU$g*PNV%a9TeVKK(b9ukh2{<gIYP_>dwlkHlEv>q8w#o59NmQ<r#yLZjDvKcI4KGqqj<$Q<6RmM|bINK`GJ0upo}+taSV43IKC3030+x9FPeF@@PDkWZ|5B>=M#uF`37^klLYN#L#_l!;a)mJd~$!)E<=4Fxo(iyZ1_Juzh7Sq@(j&6Ay`KUkMfbZVY_$65U=01CnB~vV7wL_0@D%>WaS8g407%fgmQB?sMWt2KVm^FlKb_mGNU>m~`2!e(|vV{0Fo%ZA|~Hs77Q3TXAiKX_8tAEcVu~B|zRVk0Nmy04LkrISW@k^@Hw@TNi|FD>c9P*DuUi!oy|CcINu;AFQRzm{En{jFo}%BK{PZ6x~)YRlfosXdnjf;mpALUfg_k_@go2?obfR^oYalGD0{~z(<J0s-&rsA^E6|usP47Q41m=Ap3RF?Sxf;bvw|P5Cl}hc^~Y8Z|sReA0N<Zq~*z9ofHUs{^key`T{QZ68T`f`Bb-&dVqiZR2RyJ>_n);?egIg>XQR1l#zk>0a{qijlpVEp}*sxtN<DxI_r#KCfvk1U(o<EQ`wR8{7t6BXQsfUl*(8(%t{lai)rCmZZ8&1i8czV&Ynj*K>u$JvS38irMNZd`$T5xR97}?asj)P5!kmHdgN@iAq`stvvV5ZuocDD0?9kBM5ZQDC~+AlQAd&CV<`>FOT5+H<RA^cFq%q$&o6u-bKtXp#Uv7_<^!HVIO0PXh_}ThVE*}pQA*Y2a<@!xy<)}>SH_WUA}y^z6UZ_j4Y#^1#U0Th<>mTIP!I0@fVBs8l!WH4E9*?6noZ`nDXvKOBdM&0LM#SeWw{Y8_=E)BIvx!1BWn~Wx=H3$Ug+*Oo#4$}@DpSY<nE|6ykXA|sRZO6T2}Df$AWSKkGFQe3~{8)?*k*H@(n>k5KLr;{Cv=C+7NT;5bJMnAnZ4o)U9Z`;@Q|dJtPql8J)1$K7OQX$v2Ow>R$IH6iKg*hkIDshC)4vyma#mKKiy%8bo&_ueY&m6iv>`2R+WKq9N|_;7FH*d%c61l~iCyXiM035P&Y9a(!Dnk&6<rzV34&mVYjH!#)HTdJ%s8+9SuL&mM9tcm(u))Y*)LS+p%=)4gtUOG~0)%Wer=Ks*G-Bg}zONP_+#lX&CVh1dTQUK%Fi$glNJwQ~oj0!(j?L-<BFJlM|gR-;W{a2$AdJ*dwogv(G5Tcw-WhuzV%l_J!P5E)pwUFte|x>8eAa61cP+*N5{!mz2xZGhB{%(t0}wZ_?XI$ytvCHKIg)NzxxIw+@2H&%G8oP4EKF;-yNpN}%#3bp^#-Ue86%BZUb$j#t2^iBF6QEkL`tuyDh!8}Jd?BmNGT;;+?x6j7iIBs?j@iulMEgF_KpAN}p_I(k2EbKuxpY$^vG5ojUk}^j~g&iP?k|o!hCizKQ0N7oB*yMku`^q)&q{rhYIBoEq2i!@is;NyA19-@i`S;`+I+FeoNoO$=>wsjvsb~($Dv_+0hr*M~MCekp+(MGE3f@s4(3rf;V3`;MG~JsagE+Lc<5nCmXClz~QTl>G=8#tx@H0{8hdA;yh46YC;Y7ok92NKRQXbp!TbaS`!X24bEi96ABT@)BY3u;FTKmMs?Z(XqmZDRfjKS!<v0NOkWoyW%=QK!Gv91&y4HR+l++oMn`q?reGc^<md(SdQ7x>a<cqD0L0$Tp!J#i{+U+>{t@^bP-u)zXitq=-K*qne5pKd~YLr@ot$``Fx1sU}p_hIw_y6D8BkP+I*RhZRSnMlWF=xgx9Y}tllr$mmM04DQ=C@yS=)_!hVWdX)*GIKitTwZ$>GEfkYq=ODKT5C<Pjm%X)0wyosB+FaJp!*MKw~sFij^?J89UFuvj>;K~3l0b+*st|57xdru{h%7&T2fjntaz>2iu175U{$eNZ!MyY2NGcV_q=`SBlAqJ{!xxEqzM$<`?J38*OGV*cCetu3edqp!WUH^ImLUF7GB$VNkK*xcbFPNjhqZ?neIs1+tt?MgkESwTKytHVI~f2fhzEVZAw6o=mi(paN^WUX`r>^o@dra{mfgCd%*>IDi^R<<04S1mxCSg@@zP|O;7sU3u!jLj0n#^!sxwI+hfp)Hdh;Z+e8OV_-4^$`u2l%YTkNvrTn5IHpVe(9wSO2{q#vGmhHCyS`X!gyGLw(LQf;jfz4WS7&e|7P7Wj)DDTZ2SkJ4M$q?x2#wuY%I$za17AzwKk;2&6GB>|Egj(FaP^&PKVa!Wty0UC*+Ni}!>57!UrR^KIpqW!I=Yz+9qFCKR?dUAZI1B0G`3PR8>k8U;F^HRpW{S#)2iPSuXkrnHJD@_CdMnsRwN8b`&+Whzd8YdoER3`(bMV=3f|pJid9REdwn{tQiDg@yLXciyrornQ^Y)va7eWS$ve!AZn4mtvaAl>bX!>}&wC4xKw$=f6%>flL*V4v6pEnM&ZbKV=hiC$T8$w-6Nr2w8Olg@YM@~)WG0Y1gS31L#GESDfQw@$C9^KotAq}Kk56d`=F^;>3F^pJcXFo6=chZ5o3N*n&`&JpKJwOaziv;9``>g2^!B2~UF8WBXf*fU&?Nm3*BxBfV<O)t)R-0@mH5QsGHq5|aPM0gK&}`m;0EqrtyUo@Yll75#iHYp7|0ME3jTU2DmSo#z`^M<5*XTue&XIg`B0cTVGnXc8z#vN}uX;(>Fa~j;C*YvqLV|8VmO2V|_TVOhS)_T`lO=WrsYL@|!qyjYv3`nOGkia#iMICpMcxP<ImBR&On&2cvhrAQPQjZZ=QV>Mb{u9*x;dqe!Z*NO?iD&i)u|vWc)R|R|3@^5j?K;mf)0)Ov4KLH!eOq4VZHC%zXAhVh0@!!h*7F(_q`Fo@9&MPJn_3^&iI`?r^6FZxMqDrlde8F6Z+_ZfbG=NEDxLtU)~?ZH2U&h3gyHnj!RJ-eGMUHN^hT%|7AIdxJ}EH{Y3|TqRo>@1Zs%}QG+!Vh#cfFz_K`lRCy<oXd#_TThIv1-$##~I^r<YDE&>Y42mo&eB_ydN$DST7W77hDn&#LRE%6i@FNcq_o}@^M9#iTVn>AyKI#XsS4eAKnhk=nnPd$MfOvJoBA9Q3EFzRwPDHYCCl=iTaJfBEvXF8Rk0`b(GSDj^Dr#b&_0bzA!uv79$jMx+;4bo!xY64f(Vb<w3dWWR7DnvR`BhCiJd9w9=GLU#ZaMt3cOJ@G3qjlWh0IjXm1t*dbAVz-3X!iL*>^5pPMLu?SDHi6&_}>_vRc`8G~dD^X^xg&X|f_HqLSU?kg8Dh76zMD$735{OKK3{9=U6PS(QF>O8D93?Ph3q!`Qpv4cGoiT?tG5ub0BnfJB9eAf`~KD|55YGx#}@b?Z9MFNn82xp7ZBtNncb(ETEYjZikS$smD86A}R5$9)7)@;GKyp^*INq=oa)z{2DBR@SPTSi^DFN_oV4w;5D!+B%TxXdoz_DX^z3qvHCrz%>(*X@rWc&r_!*O)fs@D1r7KT?C17aQ4WtaRXQg>rih2RXhlItjAKA)9(458w?)3ZRu(DoiTOhMp=U`V+_S*W(nsz6;_So#r&oH#lgsy$1t!NuZxW{o$T#_T4@7{_#qC(%qzq%nl^a$Q|^7oiP_;sgohI-Y?DzMX9L6l1<6;5u@s%#QMFS&sSD{=J=nD<{HrJ~G9$#81L{c&klp=Q+d#NLeg5qPaqkuoGF{E}6Dbf$R}y9sWZjT<d*)iO0=npFF$Y1n08~6ERgS2$Fk5V`!9sL=i}Mi?b7KXMLSQmE^W)Ks&rLplzI!1WCQL{@-x@p}7T(|i*VL~8HM3*J|FO;e)I>2Tdqk^rS6D#R!R;^z%-w$zP*+MNsT`=F#}{dEaw(4eJPdgFFybl#<5JO{=)q0Fh6GEig@n-|8^ig%qKQhWOEBleS#xRyj(`rMC3Tfa-yt4L6}59`j(RX;B^eL+H&!ZI6ts+p200_xU$V_EUpf)SE>qU@#I*R8TImpsHd^XSS_ZI?WMt96;s~gR5_09Uij2zC4eig9oXQw2a{}W8H9Hd>sbY2Pz-<rdxR$vdIk+s$hD&F#5~+#rW)8`*aP9#tvVTpYKW4cHPFQK|50qW$y+4dAB0}Wnkw$|8c1kEPDluMjf|36=nVR@44+${AK)w#C%lxNT7h}k||15%S$_Gc<M`8wFa_ybk{&AlXw!}_a2}m+bQ9iISmytRTQy4L$6OqyjR4$lV?<vHQfcF<m@ITx^@=)N?g%1^XE{we=_P<q#uWGZOANiAY8LEWQN1&wlVpX1mgJG9|$@Y0>!ktZ-4(RHW_##zM!hjI75Dm?gtr6mcWYLAx(oj{YUoKQO5#o<ZeAMh<GCsopba@4k$pwX<{3o2QJ0CRE4`PJ0?@(QSs^m4cS*1iEP8B?9j`M9`qYaeSdkSS@HXCx~h-?p|Yn0}em7B^IN45!3*S;Y<+>h)Sj`gRT_4QjyBLI~v2RZ#TXetaSrNvt(ObI~;31wkpaZ}I=+#CW%ml*-_7n`Xzrbx<XN-Am-D_lSWu1#n|@T+JkE*}doicm(!*s*r?@GEdDbRP(O%j?plQ%ng44vqp&EF-~s9`>wCfG#+-9G#m-K;Y~TEy9B%_%A03U1V@ubcEUP8oZX-8S48a!r!cU$Vb!xl$W@d{7Us)Nq5DX-gu*-0_gt_?@ub^p&#ktMeqUQ%&Cqw_zVjg@Q6H$4cLdngCKixj7`j(H$zedt@4@-Dt?KWzI}eJCRFE*JW*nopo|A8!ouW70ri7~oC$oEY2@^!1VsOILhY&_zDz^`cM#NDpYFc(E`<HRYI&i9xuEUf!9?VKtS_Y)DgaJf=3*Q^avDnxXk^7N1G_@u{`}*RG56i$^v4EYcNy}tc&g~Ah#c~fb*JEzR{@Yo^(si}IzWN@;39UVtjbdH7egHd$~CQ=Vbz8(186jqVQf2Wm!N()!t0TggmZt6b>+jwlj3n%{EPwji+@FFe_&DZb)5sULn*ksN)kZmO9!0D$6C-{odA^}OFsMP1TQR0&(|u^hv}w~hz&7`ydBB$u7*)~uC6$yn<s2<>4o7UC?poFaZ*P+A{Sy_E9*d^h|}WuU<Yg$>t;DCU2x4EA1ZMBp&zK~@xi(N<Rb!dyaUJiDDr7#+Bv!*r3A3ECH&_&JMA<w8O@Vr?dyolXN80nFE>`77215M=r``<a$k5C`j$)#2Jq+#?Q}_#$@+yIyB)@Lo04Qj)EBn@rs6P9zmO_EB#oV5i}9gby1FM%{AbQ?Jno<z?V$jcAUaKFq;e{MxrIXqgJt|KbS|;OU>u_x``Gg=nB=H(<rz7+`FPFeJiXK>Xvla12f7C)iM&`;Y&h$~w(+sBS_|f9a!Pohqac{)#Z{<Y#fx81-`cBg61S9eCFzsjQ1|<O<3Gy_;5>4y2LN#9uG*4XM7L_QsfBv6cq87~apNl-ijBscF#$$G!qibb=w|L;fN{pmJ)(T+F(rnxutp@h5sMEE_qF0P5<$~lR_VYDZ7^o*Qn&zRv~?+Mwl4`3t9TnwBV-VzScbZ#!8fPt2tE_saV?baib*tywV}5tf^-d$Qe&l3oY!;mShdO2Jw6kbl}me~A=8_$Km%++Bz{0+nov6C0r`sx*SO79k;RkW0)*7xME5Lh$XDGZkPPv2Pz*A^-YYv<?^8*B#Gue=ni}L1+~6=tTC&aMJc+EdNJ=n803GYOQa^7ZJo6X2`5ovK-2sZgFg_OxU8s*p>k~j0l)(|&IaCb9J+BNG4*hj?HjnH4e{S2|LFk*)eJCw7;WVQQ;t8%Wq0=Z7V|BPMcup>nA)G5rKKKz0k0$OZ3z^UdSB|aqN;F3Z<sjkuo}yOl2@iK%%zQdTCeAiMoi`Hp*HA}w=2rvKwTs>tL>PeFjJs_hV_~m*QIMHffG_lw&xYe}ZZC6vcwl<GDD?-2^xbO-*jp9QVFbI(HhleLrj<U^X;cqnX6`hX<1qJrhUs~N(ID_K;twdL%8s$oJ1FTAS$oD8Er<@kxpQDmYlO-i=e)Ea!C5ANq>Zv&FA?h2EZQ+Ws0DJw_KFZ7p(AclJ(7tQ1KHu~XdB}LazN`w>7*Q0CS*0N9DCgI<3JbbnLHVoL5&0UWe6EtpAKP&U{(zC7Q%N(hVH6vpyMt<3vkogb&}cE3AmCWF~>rz^2E)F8iK6C*n*y_WS%iIxUh}Ksl<n(3Gy=U4;bv+gw%HT@j7002_`NQKc@%LAvR?;3J3V&(Y`O(<!S#n=AGIi-6LcV#r<B7ZQZDOwh~eyj8^zxXqSPXvB36UnB;(IpK1zd8STH|$)f|}OaLPU$OBXOfD$lE^PoIRVpC;erAdSFn0E_d8y%;ilh{m|;U7r2S2qFrZZ@78u8@WG|B%x{FPjbffbIX?*;F*!TW8&mnn%3c_?A$!v(MQFoQ45l(k^*2JrDt)baKn#l05D2lRURW@n`Zij^r0+zz09yVRnT7f0dvm505KL%*QZoKpgJhB59#<0{_eEQx>nBQ)9@8hS|^%h+@t#!&WsU8$^=D{16-TqYUR3|MZvX+OL11bEtL_I=);wnPsp%X^swej9A1g{gJ7BKMJXK51#e)fC>}M#)m?ntXsj?*dWFH5xZQ;G%E)MG-o(d6(qE^_l$yVoGs5`<L`@1&p1b~5m7t|PX981Ef(%LdOan*p{^&RdJ^8}(T`5Obhxw_Au)@;PCz={in)vR|ETCZI6iE@Tz;?pJ;I=cIp)kWd&jWb7RQkRmBV~4Bb6-Cfr&0Z8$xV^9Y)DjfPNZtR9;vEWIH>?%F$erxM?E_L%ok+DGppcW3aA2Zk$}=?im#8J$+$Y*I7!*Sba|wI8bpOkPEqiT5>Z*_*PtGhpw#%PeC0z6z*;ygJ8=uCrT~f6~T}i&0zH~0BRKDR-Yy>EK>-V6PxQi6PsaKHv9L)X-!r+887v5-c^bkk`S_+3*L(goR3u5pB3p|zpI3X=^|4?#Cy(mPU2wAnRGzs+h^b0ht&&$k^fPoD@e?8R>N1vMpVD(rANK_Sji8LLS-Sd?V$-=VHp{y7)(;bG(WB4i|JLR#}w%x!A^-btQ-|3oYxGufmIsznI02Cz?jvWz!2+&(om%*SRs@Y90h(lk>a-Yqck=*%NPw+^d{U501qCSY1YOdz%`<e&+Add61eXO-q4+5=8~glvmWHm{=1&(HEw5u$!j?t5a@Rlz?vJ~caj#+7zs>vjP&@DKWz>FN6Yf88=fmrq=Iu|T+extXn2cWQi&rX<uuk0?j3q+opKdaCLJs(kA>jjA)wTC1*<;+v1}8PvIVVjyhbzYq+n@hjO6Mj8g2o^Q-*jrL`btt5@K#%-_Nb>;hgoovRUSt6&G!{^i5I{EqKv(A0}vo?N>UNbXn?<v7#DAXG<nhmWTpIMVGJ8cf)3|7ChZtk)f|bi)<(Y-Q{6Qk;>^mSq|j5PCX7I)=Q5ugYu+OnC>^i5)h;*NY#vY9T}<igIiY15-q!jPIpv*GGUjbn_(KEd*lt1tRof+(k-Emhh}NgxgmY+V|X}6h5e$EV%m&e5%%`63*5$-P>yxpq|=Wp67%Z`R9|(PwD(#{6pag3ttniZH}d&OWoyyC-rXZ#?XV<z`=S?aMe1+pHDdFKHh?)j`a-TL-EWuZ?+dhS&B~C0Dh$JNzGMvf<x2uV2+c@{LU-FZmo~JT!PSwLFkoy+rMS!`F?+%qMbzP&9^rL-J(lRsY&e81?;^l&qDD1BE*V!V-z$nXS@8GH_C|T-&Am=Axu<Mu9`r#l>2qy&VJ!EqU<9qHN3)pu-=XqoOJUR63VFzpt~{Gd>1{E@VSz+08^o8f!+mqZ*mEi&+FzHOg*(=LAoNygGw4}!n1^Oo*(2egtL>yJscFY_fI?>xt`e0BofkR}6*nqbcv<6NLdloT*uiQ2aK0Z{elP^kAGY{|)YB1){s)01a@z!Cl*EY$;3~xnmkfgk<yDiqSxgTEXP6A}T>5e=_|JBB!r>lnzdn<$sy7B_s2VVT#bG_i3C}Fvp+;%L+6!df8EEHCNCQPkx8k!poj)su&5ieM8g5cdRqIDz<UK*s;0S$-OAvM3JAxeK3oo4D5ye5l^D{rR-+3}updEDr3@C*=^d?JND+t!4Y3<(pwKO!^9Hchza6Tf$h&9rNo^eqj_b0oe0#b0D4b{c?1;e2DPdu)V6-Vt$mA6a22Nx^)NSna%#wyr)qytBtCi-!9S+3<LdOqg2y#&O1AuQ-vUOfi?MLru1q4R9sz!eaH7Vb5w@enLE6&Tw86J^$iGG%qk19>pxMHqY0lGHsUlC%5#;e%NLNJ>S>QW6G1vso2DT|oJS7_!9tVJ?N`dBT3Eu}jAR5(Ux%I6Ky3%w>2>PLI2qqtNrMPHlPc0BXj#3RkK2?e%=6+>wsR*O+b$pDMT;m1kKP^x9z>7SM<xL;1QX#RMOnds1#w<N5-Rv}pjsq+B1!6UGOnyj?)owO)3lR3`W&xm)OroW`^cxrvfNVv<+gY3(e<{4cfzN$8!pP{Nx37v*@GyZN7&Tpo@l4c8D&L4`UppZ8rRa&LR#!{3)0XL4-I=4nj@BS0WVE@50BQP!_d3=c}MG?>{%<Lf#|I8&FX3UrE8BBlUhM%09M;d_=Vb#I;qYPyMP<b$0C&~(G(FuX7U$>yLua6+`G|B2OLz&hj<7J1=mAm<5lRH76i`Ov*Dou0Qb!?pb33`E2c(kTWBY}VfZDTn`~XB9(NN(sb=Y(GY|KkxLYxO0Nl^2s}-WoU_r%k6hh6d+tO=H>J(-g5*YSF}Ei54JdI4Gc`t0Er-akhz#Q65;G9watuPEM5Tcn8c_G1*ES6*xM;45`$Q}hJ|`LQxJ}M4e_VZ9Ip^h9`uN!1=ZI!;CdNh-^Yjyn|g-pMIf;KscUw^at>aWFW5#c(WX=c;3TXOoKq`9qTPUo>V_yFZ4^{uYsg#lGCM-%zg;R4g5Km+r{$)a(cXv+I5P|B<%#t#IX#9v5XP96w-OJiygCUtBZ0X8Vko;h3m74#ld}>#k|%fWe{(9lk0qrLA&2!Q6%$%4_YHs${6+$_QW&MHuYX<x_>>LOSqnV4Ei1>FQKaqUm_bYQ!qg`WYO*ZyWQ-2@W=yLz;0g2yIF7XwD9$wm)1Ja}>@WoWRw_Kc)m9v{1Cy$1w!!T8nSqZQi0YY4mjY+_cKik!2&K9(Kf$cL41{g#iIK?7_C$6m!Wd50`uxb9tj8umU`dNH(pQQ6)n^q&uo6wHfjF^Is71PNRFga;X~?|uzPTI%IHHG1P&w4M#--;l6-K%GWhSYT27%E6pq@fW?d^$y$PA+a$g;7Sy%hG&KyWZ+6q6DHKr#POc|@+a!gl<qfnB>8i%g{-y}<3x49XLEO^+p`@S))0oibJyS$qVK5^+u-RSF&d;sxHlR`3-A89gZSk9xL*GO>VXh}#p67cILVR;rGA_yiS%M^fn+{kHnZb~KR7WKIw8NP+32M!~sx9r)c<x%k|n$qjfgR0IQo@uq!@1?1lk+CG?z_vbC^To;sMlsmn!qdxIfo*>2wK(OsV#KG{`-ei$NWxxN!-(v!!=88YhC!O-o3D7Jj#`7@aa~z9<6eCm$yY;E!lFN$w?hFLaQF6R*@^&aA4Z0&zhz_*jT}QAHDI(+=o+IlKhyw+N;W+U29$;4jfl=MVNJjghQ<$|kL}D=gAt&)W6CFyfw14qzA{*@<#sw9CUVQd`{A6}`P-Q!+WC1%zH>V7%HGUbkuRs0rxCT-~j?hR2zx3QZltl>pB#Z*+GK6vjE=H={axK{QR5IrUs0LDI=_PL^oSf1d#emV^Tyue~i`$r;M*)#FkrT_O#ctZZlHZ=Ik^Nbtq#P6SpzI`|C(j@ojIYwaRF+^FQM#Z@a~?{VK;BzgMA2vP$d2Z8$<Z`6SlyJ5$Xx#$wl)~YrI%g16hi9hg7f0$GjF=KE}VN(KvQs53JMb#>hA6@5F`Nx6lre>V&Tni8;fISW}}5Vm0<Kj#=*@1F-Z7|ek^;fvs28hW~LP{5}pS`LQqO=pg+MNAS+#9x?2#?uiQY0%4#Ix!YS|D@!2$tyj_AEEI;FK1bIYyP^_A3K-Ee`C8l=m#%ZKLFfE_54lE&>Xg!=WR!RaaLky`!U3!pQ`G>bjsL5*&)u_jDY_Lb6_ipcTU&3OZ`q075Vejq=y<<#4)?<EM;$=otVRyD#E1orphk8z=QyiW@eBd>$Ao=UTpMw-U5f)i9-DK$Wb(Q6R2eU25eLKgJ#NeZ-pLl{Kg#@Z7FGj%J`Ilmh@}W?CiO`3R9Zke%h>gDlJ`*bpA?5HqV2=_(X}*{BjH%05_X?}_DG}T4=El=y_H=;tknBqy*mp|_RVKoeejL4T$Rs!Tm=AXJH^D~za1W0RAy4ERzItlmVv6DWpw9!7bz8ldu`NTvC3sotvGY^yof_$pWs-(7(rJgOs|1oAEq?{lj>QS67h@#Z&8&-*CXZv1N|h|4pw!XPF@+8XqF8s-r59a~E7|-*n_7~-frWwQcYfN$Icf(sU5bfM3&|j?O{*M5{byU-pCy|%81mbapY1s~stO7A2_Y;c{O^Qwa3b8Q?&leS4oDD}>sr6CFRHTjf8e)0OQ|YzU%;ck9^hLE%w05=m%h`jAYXv2Q);`q>t^vCGIch>!+;{<qV@C$wOB85p}l~0NT2g`q&XAQ&c%drM)3w8RDxxqs>q3pHSU8A2YqweOpuCsawj~<Y3oRoZ^xnNVyB+Dj_&jk<w84(3S3iB_DUNWjLB%h-G5Z{-BHP9PR%goyYi#&uDIEOrvztwCFy)l`&BWRDb`~hvm;CUGM?u-tLh~2ldhi-8wiEN35#!v<m<9v_z9y&cRh%rTi7$dJ|vz{`bz)_RPo=>42!Qjn2UuiPmy3U8BJfD{@xgJ{Wj&GE7}u`IksKdneDq7##EeOpC2d-mC`>Fz$JiL!r$YpfVb_WzUzz!qmN;4&C9tTyO3<lJz=_HuV3^TuLj@)012Ju-%X`^w9?$8E1_L60YxiJ=^nylxO;kANNi;$rHzU{lu%|7ec|%FUBFZae?&<?UK|@uvj3#yn#;4gqButb1dwu(1*!gUsh9PCD>CE@AI@K8nFhcid65$1_|8}#?K^z$B#dQVo{hPld(@E@G@V>07OCkjasxB6`!NHWsLVG!P31DAYh2CPzeXgbmKpZ%QKEa8I=*#3&I6vsMENF}O@-_#R^~`|MQ`J&!0aqC*mp!Y_9U7_;(+!vRF3DytA{Csvz8GYfr8$Xa|>#P&(RaS`5$t=56^(0Q4lP}E|G}aMH{ifD*ibN^(oR6Xjej>fxO?ZOgc@G2NC8T<gJGzO{GVI$Etpn8kq*^5r)!UZUiS0EUL#5s~RtORG|vZG0i1O(TKJ&kko1m`C$KmLDQ+oa;f*g#n+!)7#KHt5;HXkdrr<99MD#)Z@J|16Cps#XaKRd_0jZ8FgqGw)l;g~K=X-Jv`AkDcOZ{b?CPO<5Cbaxkyu=od!R_$aaIUz<{JRyDaVU@Z(p#Zl!&9TFvoTQlxqjA#nRmgTU=K^|0M|Z7qRfdDJ*k-%U<%qeBo4ZFyDcZ(n$TpZUiV|Mo?`zy!lFX8pIRiRKwlQLwNh)BKWX)YzrRoqPM19{0+u?)Gxq{X6;Rv{o_seAy+z31oWm-iUj3ykiMd-51Gw3I2ZwbMLx^}T;~Z}L^XOxKv{%dcBCje|5QL56*Nu^G-X(lQqrtCrbM*9iXiOvN>K{bo6zL3hj#W2gCDQc%k%;Q<GDYfPDwI3*|3@lY1e(a>VMA~EL^H+rs%+XmH<eOX*F;3QUAYwx0y7^k6%-sKd?dJwABp2XPPloTH5lltC-dfyzw_Hw7NGNXjVdjGvYld+HC@8RGptwAJn+M&mgtE$L#tgYF{I<A_6^WNq-O1-8BCCWSJ<)u9bpL)&X2`im;6uIbu}Oxfjv{%iM5thNuR<mDVkATrS16_gYqptxS6=X1Y4uQXN?pXYl$5Wbls<v8<f|bk5rG062!zAgDy>Hp=r@-F6z_P5FxHZ5k1{HU<FUCqe9yJ+#J0eU~faVlCZU-#(L2{w#J5ly(Nd9|El6l-&0@fWS!z^I(o;JzDhj9=>}B@kscU+0~P~?CY(ehLmc2H)#V$pL0C-dtD}pq=|kAJzK4;){=RAxWRj}GiB#!JN~3hD1%pdr43`dbSweRA3REBZhHJW&3F;&l~E$*KZ^e+WFWY%EIh{U9s0&DQmg@eO{}^#x1nA^{?;~1MW|sK+!f5FKi*HUCdpbXl>(q1ENYV>X<;bBi%~~|A_ItPzJkKcwnf)2;#%qUM5kGR+j0gk-oqHm)g~RiBeS*o#=HUO1A^!Hsj?6^KVMti6jX#x5+6w496|b54(|jOj(7esXwNS9t(*&i2`5lkM_nza8rpxPV^7`y@6suJ=IFEvcq!2tQ>VT6riS;NkRo3ku1uu5;)=t2?jB00@ZN58JbU@??ewCuNZ#)!?C<Sv9ZZdPmIK&Iz@OijO9ff<R+JtEX9(t9Nkj(XqT$K9%pQLc#ZD>D!mGQw8P@9-{p!od8lFN<Q5{1NJOU;67eUY4|2#!2+AjS`xgXrWhh~!>YAJ|-MB3Yw9ap+eDQBBAun6Q?<x`-EO!knf1>`EBcfw`id^g}m0<!LH89HkW5d42WR^BP$1#a9h-hiQNA41>?O?Dk*kW}S0usc%P9UrP_veC(|TX-ta=K^(V3kbp@jS>}$rjBW!2v!k;AjYIe+X2IZTKEiwWK<G~ju?rP?v2-%hdF2Jet^&CutuY3cT&!LFHJKi`*ridXw+Z={*tXkxST+gyWp<-+|JlJR~cK}<RvQ`VZp#Z?(m*bJXnvXS(zpYvk_b_)dK-w$@H!iBCCUC=X+m^HQ%#<CNmoqZ^R!AoP-3rTMa)+u+R`u8+=mha<CCNZe=PkRUb;TaU5>e=s%{`%D1*^Fzr4@@i|qTpG<pT)tvVTVDBo{iR_(8X5?>@h^SzZVER+~Q|(TN1C;{>1la>UJ;LXczWMJlLmFvh_#NXvL!a{HKm944Uu4>oWqfwZ{SLePJHq+ox5xO=L12=0KQpD1{&SbGsf6)8_+D(L?A@~Cd*869NI%Z_oFPleuOmC0O}V|J<hj$M&HfzH`0aH5`_t(D*aP|>(nzgvVUb~>K93?t|9n3xrD)U6um3Sqrw>FF(vQaemj1Bk$Lah{-`O4Zd&4Owl^ZE#XNb}F=8P?w!U!Sc=KcU#`r>m-*>OgX4FcQQG4?lQNtsH>|0I7qZOAXN$<&*_o3cyk?Jxg9=S1o>`hP#}=6CP-k@1$y@3i~PDJgAc%Ix0LFZulT|04>?WMEvF;4D;^LHmp@*sYa0WK^JJXh<J)z$sr6en}PsUDYI9&A}x?b+^?TX2WH$vM<mllvtK~>xUqS4@Up5e1%{E4{mdJTdhO2Vfb^7S4c9YKl`lGN}B)cX{nD}K??Rc17ILQLq>*%iwzYh8Ubho;6^ZkeZSuBve}s?qfX6Y0wrb6S+;Kig<z8(?7kq}f2yfkU6L;FE@-uOvh6qvjdwHxfGW#sW<AaqCliM&xtrmI)0Wm_dL{YwD0iHN$pjMk-~t#1Mq6Nb1#28OP^>h;DFg%fa^!ApC#BoBR-`P;p5m2#5|J7<5Q(3(4WvgF5Kp7()DjC4$%mRo>gYYb+Or}u7&S`;lgNN<WDhKXVIr^#1^~+w0jrp#cIasQ=}_#)FL<}$Dj|}LqCJ;LXI&U%Q=2+?M99>PdzDTH)(t2yI5;RY_&~Ym&-kR25>EQEqjzNZ-jc%iW~32*d``VNR?Ley0prT35Q6z9d{4HFl1`_~?Cq4_Y@ckwg6GF@#{TIt(slWu_c!(E^B<&Az9?s8Z}{XpMf8e?7B*;DR5TU{z5PWvd0DcQF-|J|P0A5cI_J{}A!WKx<@<LE<NR;<)0=ir3QCJ0gt+k0=P>?CpYi*_x$=89zow7nJA^Ek(iHSk0EP?+7lsKEI3SpIr_NMH`TZU{x5pPBLMh*K%KuO9ggz&~`DSx>JB<>`2zlvz|MzIe>CgFHP~0mDP=bpMC^*Q_&~TwK{k@x+{Y{^gM&?Q9gxu^7-63!MX8L5LaCVdnokAEXg)ugTy#2AKOUe)B&!zAO-;y8!(}=`@TvW=fjw`!olu&cw3Y6ctowpk#O@?m0Pu_~Mc}$hkz`DPylJ4~W?*4vEWo+&#|9kq+j}kumAp8k=G(r9doA%@xJ>olz{2*<Y@$vths5{Te(BnVJK|-N4iCPlpvPht(fsATxBPa@`Comfq=QV?DkW>rxc6lWWMRFe05fj&5mqk_Vzgt+1FV+nX4_&`&$=lZAgOpRyBXJsaVJ^#}V0%}q3>y$vHy(VjQAmhXLnNJfnc4ejh7A=I=3T&~k#_n^OseI49^s1A3xu`z){7OyA($XrRs^b!xWI!BK(<wh9hta%+d8jX)Y)ooP3oGoer#>5th^@YV^)5NR6K6&10;$ct_Wu<jDLYRB9b=<1d<#C`uIQ|yWMl+HuX^6QC^_yrS=NSyt(&HzF>tNg)cgb>8!Vh2Lo(xVLDX&D^8DIF|`8%WvP_|0_%nH;L@Q{7(6HVj3^+D?M`@fu-d_}juL=SJ)e<~#vK6)d^^Xcb7zIt^O_zfb0m|dNebHp^CBiN8you^POBjq8ihiEsZx_vDU*k%I*P>u3@aJIi38qWQ`1XI1Ml(c$;FcwCFIG3`8hu~b<m#V$;1;P)H{qbZYzf3C>AEPaczVMwQY@KMGh0%5TS`OqD>y`0I1K$dXS`x6dk2eC5M4RHaXjKdy)1^AzGXAc{kXO#-;FYcf*D3EZMoDAHIoFU7{3WM68I2e~O499fMLTrE)YTXut=nFkqS{6HL<zE)1DWhYo3}U5`#k#=}E|X*f^?2@)m^4~6Mro;P}%Nnf#x%BYQ!!M01KQCU;E%ThXA$G+uo)FsKlT$Q+GQ{9mUTMxB;W7b&oU1dR6X(+y>&k3tWzjO;PFCs+-4HZ?b91d2ilPJs07)R>G#zn`~FJ{0n9Ywl@Zc262G$dRr)&a6k1Vy0^fq+y-6v}7m@Qr@HySVW2vAf{w_guSw6ckM+Q$bXpZc^1sB)$`otcYa7U~|d1)JtOy2Sa6c%)Bh!bQc_CnGA48AM2z$(sr~PG^RLFY=*f|P)5@<P1B@d0>(6r)D0Tj!60=y9Tnct`^rGKcg5sXSWw=h15%kx(HD^f9U*0EC}yNgNb!*yV}rL_3OIp=t~oG2$gtas*eIyLjun%hK&0usTYP*GF#4>Z@%_K=bN~!gU`!Z%1)L2mtUxv$0|Hn!9FWR;EU>`Gh06C<ga};2+haE%6Vjos0d|ML#DIr~E?*mugZv!=B-2oe@pVTJp#vFwY$5_M9v(DgTpR%NJP^Wkhnt~c;VskCu%IDzGM%5XLHGayAU>8T-&4$GPPid_kU_rq9Lm4|8M@Eu4e(SrQ8wiaP<WrZIo%6kCyEfGY0?0J4<rg~Mz0&j`8Yz!lET=}IUq`8u_22ESx7{oj|(oKEQTnwRb;75(9Z_C-u77t8X*A!RSIIys#yHS+vr|Zvo1{XneYQ)d~7lIkw)%#+G$6ydN`;&q6!i@rcN*z7LA>QTrMCGsDYl8NNNM&p|7hti>;c8VAXZD@oYREiIZ)kHj*sDDpKE0HmDsqBdk(473#2S!b3Uc56h~G+TOEFYMbWPY{M>06QVLJ`|rxiDC=q+57N7K+v~iC&NI<aFAby*)rAXI$b}1*NV+yC4%dZdhwUUDVy>#eNY{2UFu+t3>P4(1tEYJ;vUy@NYpbhmf*K)-L>||Ah&(isrNSDv*tJ;5g;lL-ph2}nSTvBXs!>*m6;iQc_1F!G2i6*f4Vh}bkdTjvCE^NQAL|y!WlhAvv9Uo_9O~!uX;r;Mu&YfhQOH#$%uzXDs<k9eh=;38myo`*r2lVrUb{N~oL1SZpe9<6Yek_IQEfb|M%8Nc9&%8qq74ca2MW)%%jMRFx*C-(S}5*)T{$T128HE7L2A0GD%+@tsdyVzeY|gLF?E;HCqZ27e(qzp`S{ojIw}=w_in%ET#u5=_{|^eQb%~JDi@4PTd|^fr<rgeob#+i6WU%)h{l#@p+YPciJzszU($O=$W;@%b_8Ms?lW(eHH$>MFw)f~msBsVF2*)|ypj%6b~sBcSoZ1o&znZ(eRsWZYW8;N{`B9wpj0Sn5PDne(%IrzRZX4clg8|rS|L1mz^b;FOGQ<I-#B(TNUD5Ky2<AnN%w7!XHq6pX7ruST|7K^QxbN%@0!N-3JUh`7bm;;*Hyjtwmw@W91XiDlo6*tn1tgGI(^@M%3u7Gar-GJi{INkLQ(0vB{iZv6@wM9VoJ|GbE{wrzBIY8T{vw%Z_U(EyAL+A>(DOfaE&3i2O+=cpqtDNM&}P&v*kLZ|Gpu8&}C00tzEP8P|B|%RdpD7Z4+67FFMMq+amKpY8^(VF8X0)x1gkXgEK-HJv@y!1jxm?%BWK5cpahASQ?EKEf&dTTxN8|mV7AItL77;eQOGfin*8+LoAI_L3tTrKPNSf(fbye;wOwfx2J2K2KnQDY*0!`o6<78<CW4k__j4|J7G*a;%(1CZV73W<o~|!*NCS}6ErO#6%0ptHX1l17ur8UvTLvQG?M=xY>gu@yq@G)ARGh))e{wT63rJ!piE`u&i%RI$LdK|Wm$E7`eX5D^7*(v6^GYd)t?IaQ(O9&a6+oCOsmIMYzs9SK}f0O*zq|&=biFJ>XD;#=D8pF`Oh~Yg#jCjv#_HosXAw~Mw=~eW}C+d7wYmDVPw;(o3`1Ens2pWA4%=W#8tOq0jt>d8P2rXNF!=tLZ(%>>1de=FKIJPlD*)u7AecJx)zY;;h3<MWt6oo;~hyL>WIW6bRymxQI^HMc)>d8P906~^UPWR(R|v53%inr>4?lZQE4w)T!->tsr)x4aW=!S4`iD?I59#3BE#M#%|v$9Oq1c@*w~P26_HsH6bBfdjLMwc5!j>D)-)iSO|*{8J98GQN0wz-Hp*bZSFH(YQ?Jd{q?V8xWwnoGQa>85XgV~<QPn_I&AfnNLWK<t7%W_9aIhLER3s-&vdz2swkE&3HK~b0zwN<ViJljE1BI43=!W#T9~opFHd`C1!lm6rGW4y1It!a}L+J6c99dLpEXi6>Tu7L3EeH_Rq?$<hA8X_Z8+pUC{;|aEetMuJNgt08Ns@k6qI-}e>Ec4{2jParHdhV_&V#Cygv49oT0z>B0C}={lm)GJ^LpR(xf*$Lp34=s@$QJGZMq9~(A>7|Wj)HGpd=rS`cMb}<wB|>G%lLwqg`4HT{Tou5}_)zvC&%OS!W?pI2E)21Q6tV^ap3NZ2cXbvYIpOtAXf;>@SJ4J*V+M+=pZhMBj$|@u~qQSsJv+jgTE%(JQJMdT-oE?6h0Tt9adE=g1Y_D5QWi&gQ+8PDz`hyDON^_e46f)vtY<lig)(3b%MkDcg}k=Y%Wy!3+4}I_x;#o3H&-N|_h)afr-?MO(-U=vRA@BLzV^p68Q2Rz*9;Ln+s1ls$i2?!$_UjUEDnEU~!FrhQ1<$7XO9kPVh8377;4BGF13lz3j2RWd1S+-V64($jv4_F`Yt<#~02)`_dVOIRzZ+M^X*HfdM8+N<zj{3)-BNl#=wuS3U!uRFqb(J@z#dxnvUsT~ZaawJk~nh>jX=%C`m=EyWO>LiI;B6V#)(Luy*<Rh?7j3!`gs}mMuYY0h4?yzhIl~;ML^<33cHLEpC<e`eWwB=-(tY)JPr%5W8YQ%O}$%G^k+0V9GGtFkinRc46Bx+|vY;b5EHXFH3){%)^Y`8FCWaQz|T89|4t-+9J6fq)E1|k&7I3G6jp*dHFEaP-o)U^O%i9(tMS*i$R5xQzf<WZ%}q)s$hyFb-8{4}nvP<t=Z_s_pwA(0ANmBnI-OIcnG&leQI{vc)eLsuVIh4z(2@?m8Z2NMt#t7?Tls>%vss*ei0L>5T}svTFTm#b=*sKTW+Tialzsqn-0hvg5khD7>#hc5S^lMt%9J3=2d6#4*i*Nr+g`Jg0`hHaHf1@uvYH0*^*qb?36RP}fgas{#1sI-^KEt&xU004l10>eN67#tDE1oCh+7)p{PP$WNOf(g{h4<*z%A&^2qM4^l`j5uOI0T>v-K!N}OvQ?@{IoPUpcuE_9Qy>HZvQwPh=k07qRY`|huCTu79brE(o)u$<!BZgAh#bY?^5?esIONRQK-}5=#Bu#ADr^7WffG5ZeE5!2$j}weC##CBk@OG}%5<(kO9d@qk!xavyT6EM=NovNZ?wn8Lf1}EUehblB`adoI?W_jmJt%UofQj?P@I_T{(#@M9V9MWAxTv?BX09tBG_Sg#Gcwt7T81$5RzO$WaDUCaZqklUGNk%)=&3C(cTRbYBq6U=K?yo#JBUf4waWmGO&#eSRveSOb91ZGb)|sj;~`$&&^?p$-4_e|09KS!6i>HKa>#IKt;Kd_9|NcC%a<uuoAdMidt3#PHd4(YXkkR4?|3+tod~oo@)&^E)ufU<uEJ6vyR^aGgE;)J=^Y|eJ^m;N#!rwQ)PL!1*wCa`HX@T3GpALgPbZfeQh&U5|F#kyWDW$CrFMM^?l2n-)C$7^P~+o+8&}1oz`mtEC3=S%N@p{8CnT2)x4}yR~V!mn*2v~5$xsx&sE;6el!m7jW%-%=U5P^-}A9>XkT3p%E#rbnRAk1D?)omE^i*?SI5*gJ4=`-!+y%WVag4~3PBR-Sw0fNhCdXT3>Xn1DUT4ggh`z>pHG?O0cMI5aJYK$b}4boV!P@wU-t(6({8NzF1n0RwpWo!!qJ?2g*O_?%$7LHX7+%*)h+Xfmo|cJ!s(1#f*F1kS{;hS0xY`<fbF{xFP)rf_YWb0%}qaA6_c@uCl*(7hH@9nb%6o=`o|Ce&QbvnaE`@di$#z*VeHTn()u_CG*zgPs{}>iRPzK`G6tQ?cHvrK_F?E;ikM?z+H%<(sh4YO0q+!d(CJ#voaSfql{h*{Xrq4+o+S}(4nqm(CwUQOf=@VxqgvU~;Wn7-iK8z^Ge1GRoZR=_JSX;y<ZI%Lr*zG_T)d%gcWQbee9%hs6`?aYGuddV^_$+?EBfgabJi^A$IVG8`s@e?C5ZK>h<vp2An|Z6IZD8l%B?59CGxq8DKJIDR9(4lup^0qk@x=&_sYDcgQ~YN1wxz`6dql~)Pn@{Q}#fkENn>H);m+lL_mY?eZuIYW0Z@<+5tK{uwl$7k1Wo@EctHcEbQ}ZaO3Ug7Wp&zH8dl=5^1Al?L6))b_fenG;@V`X+x)9nez}<4$@NkKn7)Acta=4UeJw6?)dd?h4cpEt7bh5bd4wBf3<{8187X?Bj!u{K;du$DxB~)AZ2gY)<F~K5hw8>7Z4FXY9dr|TYI}hHo)t*jbAQ|Hz4N1zpcV+N4ZD&cT3UYyf{5OAr$JLtpnO3R6v83SJhG&&-bkA94T~lpHUoP1%LN$FA%zxhxE51sgt09bW7-&Us?CM2!Cf8ujoL#lmBsg48>$_BqlAF2>%yAh~={}5*e&}9JAUab|sg`g<T~o7tEt&I|1O<l_G0->y}sv&|>L*l4mR<C}9z?yXKMEzW(X}Yxl9kR=2}0C1A!X@k%8cpZKsvQNVPC6$miQLYxa-pP#X-neb})Ue<X!v-o~pj<0_C`rT2%P!9$|=nB#_3j%`b-Q1f)2W3kJ@JN@{)(i!2BqdfSa`F>`e{zKpfAKaWhDxtehP#)^3M2_@DBSmjlCxbZuvQxsB@^~c2%x%r9Ez=SOf<y2iFNZQp>HOKKyD{1_ocMhp5dt?h&FtS$s2P;2}6*t@dh&jxO*8D@&if>3-(i-2F_f11dguSIt=?!o`gepakmVdoA=AZatKYT-(dDLG{h6SE3fU|ZXFyV0}5mLG**D$4fap8J6`uyC^8{}24-w;v5VWAf>&F>aq#$+laF2apYqFLSWdD?P)Y~Y+Bz5xJ$c6R@yP(j#A>U3rQ-Dr&Q72yd4&O=dS!tU2L<_-#pN}uZY;lo7)gk9h`Zt+m8r3fncs9X$p4U<p6aPs4`(!MF4yIIPo>q<=~<W|{@RJrWzkV@G>Lt=e=OSaq3hGaPV3}0dK|SYB-98k`tsGh`s;Yd)naIWd`_)osqs{n%*Hr{tnUnYTAQa@_YtA$>QP4AVFjl}R_b9Bf*~owX=-1ObMJA4fo&(>$%K11f|}yZBfR}%DU`s*zK-^$W`0L;h}J$ZH0yo0S4XE`=A?lxeHPutY?ith=&hn`R&5$=ahT_40^J5L?$_0hy(OUN@;cpDZDA6TA9D6&tyoPnJw?Vx&$-wuJR}`Igptm;7SOCiS3lGsyIsV5!vVd43fxEPqM;W#+kHpub#y|nArQ8<c19ZncG6V86WBRNb+=)q=~3XkHo%75s+t5e#2ThhoZ*~>pzQSXE3WII9PC>f*haGnAnBe*F>rmSB*Js@O*=gV=6JqxM)Uuq07oor?s8E$RUAopz)~ZG@8fRBGB2k$xU2d7AJ9xeYy!4ySFi3bl5M0PhfDt`BsKc6MkA5f!gSu2a-NOTJZC-$K@x&IBib!(D@H&wa7VFEN6qQtJXhW5BL2J<K7}~KP+)i!0ly{%sLP-eTYU#&5Tig;IxWMjGe5mDaIK@S-1r_!upqGJS7|pN2e)oZ@dM<e?>?6?&j*{Z(i955Ty=Z9uev7e+h4)pn`e&X4oQTy15K;zdf;BK$1%6pLjH-(xAf$f0bA9Ozm@mBD8*MgGMVY<HlexoAW=2TFBhqWg;Dvy7WBerj=Jla?G|kNj$<T~kU!jlZ@s;9smrc33c@`~u|=Ldi{<{TlgGN0R^=~@Drm?c<{buRF;On);qiUYrTz>k=efpw19ELhZbR5h4y(Yy!22701}2uZC=-3Mq+ke8g2arUgd4&YFy#^4i5{BG-lu0p9t3)<Jf3UfkIs!8X>>BF)RNHy;urcDms4<l7huV>iUZ1{NoHQ|`GXFctvh$5;@r%!B53bMY-dmDn~IP{3wY@|)@scQLeWjup~A`zcT9$lfj28ZBDUE9zosUdKBf<R<3aiZsZ7aY1u2MCDg0Z9D$KHB)mvvYIOfCz=xK_^dy`PRI!*cGLO94IOUBMPY7X4dEvQunhWM0n;Li;9EPQ?euPWm)PlPFLZZHNEOu$+Um1GG8k}|HM(?K)v_kr?;xNe256=DOyZDch(l=3Mgz}YzmE-<mZg1wM}h>?LUVA*^tbZ>0}F9cJM)WJ6^G!J!i_}o>nP*_xC#p&-t1f|ox0Vcu<p&*~erdtnOZWV=_Q<Lqtv;S!XS2A$ic1<kRPimvRNf#SGI3V3dDn6#lmVAWlAxn5bLtW8z(!|c5ko_98nmrDmMhv@a{zn+5iF*kp0cNk<821>eI<&$-CY8EiNfR2qUyrSf07E1&;^C#?BqguX7as|+1mn7otv%A#HaTcrFiVv-$R8e}887yTy4BDl2*Xe+at*+%9z}44kyZ0f%31~6q@EAJ#CXFz;XfW^T_ge=hQoG2%5VT~W5QX;W;Y-qF&C$;Lr7YsVI;eQjgTMmm_l6^`X|f3(Om8LMBG?<%WfZbvAyM#uzEC1sVrsvXNY1*q91NH)Op3_&UP9GeN=mlC#g17VSF>_cGv2ZjVXH~j55RwJ^%+BNO->Zv3jw25F06MgqXBVFcJ`|r?cw>T3D)v!hwdCe$Q}fNgaks9R+S6js&Z5A>{->Z*em>MlN*uVFjg7`GB^gA6`*5kjVy7)A8DUYK0C98C^(&wp^?P93W2aSA7t%>OSt+cz_K^#(SdeB7#TV#~>kC#2&z@Mpsd%8*!KZt8kx)1d4QixC@eN=)ad5ZhOa(z;F%R#h)TMPi?FO*E1>uqU~{r6J=71r)7z1>oK8SvdLBTY^Wh;clZw^5CU0@3uKBOJ&v<&pq9Xlx&4-Q`~rL>ypk8`yqWL5eiNB^Q|dgMs~_+{FHsKWDi!=TF&UH}9Tl)(`8cr_TrxQKSY}O-*6yf%HC%rX5#<gYi`;D`B{x$G`NRtQqdXSAyIRX6TGSyxJl<&pQitf?RGrc@7d_{R0$jZ+q1t%gfl@0#fT6&`;(Z2x9lkAwS}Hqx7BcRBZz`_@mjaqP%^$*1439Uzm5EhWkm>c@rVhmGZ4gmwAa(6^(i(8_h0EnWU$Sn}P!bzsCRvPHYkFJ{%7YSjG9q?&OyCUm#t~8c@mfi$q{BMclGVK8Ca9}#h&#(!gL1l}W3fc!#eU><DiPZU-P(SQi@u$A54|4ZlZO=Go(Ts@5pr88R7zjD8yPL52a*-fnFQTn?0X9nvR8*f<ZS(rSkQ7g2&Fdu#VWy+-A;A_1d9nG2u55NF4)a45|6U3>R_S1lCw6RVf4&0wcVioNgXDHS1)SQw8+ZfrDf=?*Fye;PD%u=tTB~Y2zUUTpN8JfnkzerP#@7Sg>L{(9o^8)7;P335lltEb2*R_9RE81glg&wzcVfCy_n(xfOx}^y>sXnysYpB*iDre7*FNV0f_wu0}}le0x3aDjIuYI2(L0|vT#wlmsYG^3R6+WOI^Nw87U(u`b}P*(sa=vSD*))TWvl<E)M~&9fnB7z|Oa(tCl_lr=oGorBhZ0WNXYavcqQ8(2VB_C|r<=yCutXm=hMCWDgrk4@QtW1xkx)R&ggHgGaOGpAnfS`9FCjY^*4r?}=m^6~+_W9-~o6g?G_jxhV#tejAqpXYHIU|EP9zeDvHg?T;pL_>!7qN862@O;ph00n@pfn5B1vnnY4S^WE?=z_ZvhTCTPW5#^$GC65pSm5{<-kt6No>2ld<eVD<|+oIG1{*&rN+^^-OER-&hRteJkOdh@J2xl3T-MzY~>J!3F`kz)nI~B|ZArmR@74;tk(H8qTNkEX9GW2!Xjt}_sUSSj?c3vb9o_s8Jpxl#r$|owM{ThP}oJ9~*uEF!poK0#Sx-+;XkeK>4)AD6*eT!=4lSsp+6Yox=Ca(>oGMXqVyw7;1h3YjiB8Y?NQu<a21M@(8L(TX;<LfJLH@9P~IUr6P(;l^<%q__AJY(rjf!J=e0v*}f{JJ=8zeRjigRVDgLcm^hS-eX&HU)V1d6*pxz|^HsBTgSdZ+@#(13$*EZlYG41bHbU-y6?ZNj0PxJXQqDpE-kXE|yACSO<EzcuXpj|HuLSkSBDwieO+w^9xA3)Gf`tTJ!*5D~Tpgu6pvg6^VJAkB-U6_H;ybSVycuc0_h?gsN6?MD9jU|GQM+Zd3-e(gfLs%N-}`O`kfOK7zu^%m%BwZSkIb$}M=e?@v4^M-u989Rrz;{&8n@)f9pwmZmxh^Pea`Pt8JI(jgU}t=S`3mxf(fhhq>lku3qS%Pq!-E#G#Gv1EvDAq2cBy$qE4mXI|aNW$w2Q#l-hL+FL+4QC1U8@<@ZIM~Fy>QKC|D4(Fo4RHqj=A#a6V$1l>qmvlBlg07a${R(1DqhP+o4;ABosO<O%>uAVxa4Guk!<P~p;6e&j5#o(UXb7G&)R2VpSK8p?4)PtC(&A1)S=6DzOQD!Zt+3Len5+pkNB#pvwanyj}seN41PZm$$8t`yr!7OxmXksy|ce)y)u0A!V?*fQ`9Oo<N(}l*f3Y3;Ct;*d~jtz65O*NJ1(?K+x<rAiVtap2W&}4w4rzfWrt$obT@&t-8NG&7Z944L;@YJBxhagQ|!{KgxdMage4mXATQ@H!9#UcciT9Cv!^OaitW*fx0ZYL^f_Brn4y$**qzAN5xl6>NLCV(1_55yQ+1O=$k`IPX6M`xJnWnU`g-jp-EbqhUc-I2I`L3`RUDm(Z{&rmmWO63p0j_UFAwn=9mNszh?{k3;R)M!bKvQ(anux^kPMcEYuhDyMS%DtFEpt4+wi*!3i}15rbbd8X3=G-69HnKjuY|<d}-FVovPZcBPc}EAZ`GxBeEqCX56uS$!7aw7v>aP9A=PFIZx5te3tz)-~%wJ2gPz<WDwCJs=}w>-ZJVRYGqS+zdGkrDmE3-l#qYn>Jnwnj=wJg0WYR!zgkG5S+)WmV}o?TfJRDMkyGgtFCwPJ@4_V7`g>W=X$%K$X3$}1bk$>a<3aDh9n&gMa_f%i6V4vseeDLERvW|>L+t=30=WkQoU9MC;Dd=#vK&A@yU&!BU6e>JiZ^RUdBYRXezO5IhcN6kei(fP)?89i-*cSeeXy@Y9QSI5STU>@H=j}hG_jDblMZ(M3^oiZ+}M70ARbXa1NrpmTUCP7vDYRS-d0jFpvD+0*gEU}W~b0l{n*HzTp6&s^)nzVm5Lwyr)^Z~u>vNZ<T!ZGT;4=OH;=rE>s8)_VvjYQpB~JxdlhTycNMDMWA_EP0$F`9mz|DN@%62Nl7LofJ;@GDK#XAD3kW(4pk#thmmW7OOG|d@N=UJq)4v6);oih<5;m~4kSr6-VYMafF)t{FQ<I$8c6jE{*V7lB{|+}L5UBs6FyWUbCs89>2l=Q}Q225&pr$HUZGShb@piPQoYmBqGk>>#(nbK^ekA2jxe-FYCf^ShwGF6WD>8%rKvBwS%OZOyrU6=U8+qx;&NT_8Q5^g)S2Jxjr~_i>$;K~rpTUYP3OuVpr<ma9_tcYxYvTWz7W~cW5;>gW)=413D;tJZquzzKFzYL_?O&-)PR$67IF1u%=S=%FY(pLfon=`^Z?V>C1KMxiIW#mtn&&czV2oWif+Q|zxC>>Kudpv{u|uM#Y#iW-U%^&(6NG@$u-h64`&?f6WLN%P%1&HB*g?Ye?EAEUjFf1PdF55OOJJ;f1D<G9^F$#ogej8x=YztA^<d4{<7lFp?fq|=;B>0XWRZXZoQIB#Ur1aCHtxkLGs=mdKnbBFKlu`aa$W*KyLy&?nZq$^0!u#z_@~KLKvYEIquBKR*-F&4sURvZH!lw4SFp;<MWmD$j!JnEpeezz?AiP!R9+~XWP(6mY=W!EObB4kJb8g9tHcRPPzN{->$~}9U8*%-^IZKqqA)<?gCGu|)abrULLD|w4t}IfKyuRy{m_uO=EU+Pcexc^gMoDPfgcaZhyT#^7L<GTIwibV9TT=JR22}ZwjseX1ynu{FaOHey}a!QMgnxTLrpa~ET^}#228v-VZX%S*AogUs>VyeX3NUw;ikv~|N9(+VTAlgWBO`*5kuYd>$e4X3&<uKYkCLYey0`9%IQX8Eo^N2%$!Q%ks^R%k)V|*Wjx75`g6=Ly~ODmO49Bpzp?jNxP@aAK%|BWeHj^Zd8|`2Er1;`#@itj^++R)RH4;`zONu4JhkPQAKSg%3|ucoiRh|b`4W~u@5?ClW=O{+EsU2nq-@9d9lP+EZr`$zgB>Z(WxMGnTk|{_o7-;jd1J|?4K`qeKZ33cqvOD~@M8${$w}1bqNgw)YE(%Lt98O8ikXl9a1$i+n-iedrah?aDoeT9VuIA!r*}sncv-qTepW%1x)71YTdETIzQ=%`!pwZ~;!YjuaBjRbK;w^$w6PPeLorVZTW#~8{HN5h6`<z|tZGOK+gCb)ag@POAax}u(0RO0ff<1A^p_qjglYLk)Klptq;L!Q=*T2qwK{2kQ)BKlwL%ik^Gyu+(pfnJ<}6V8e^b{Y6p_&Y|HthlF@pvX*%gQL!$=t9b*df(BNGUn6QcDW2QYCGXz$x)1gp>U!JbxLngfXR?*YY3sf1skKo1Hye#v`BNs<$9`)sDFWA~_*N-n7$TJh_4-DFjU?eyp3pqcBTm0MWeZOT1v8{(pdx3rHf+8;JgHW_(4o>NUIQdlvvuX_1X$vJ!|Qc`fE$6vI^u$#RRG6p3Qm1?d<4E7aG;~Q)hm((@d==Mk1=(5y{-xTL%_<r=ypvv})ZPq?9zAOLk1Qe&*sA}V39w>)F^SfW1=RtD)TO3Dn7woMK#5&nHU_X0yG|D<O=Wm1&1v?5K(Yl!zz_hslxjqY-GDJ}D!fYy;<rfa%;!Ok<r>~~y!IM7GxozzAMP|^nYYskm&O_tv4sGeyNP=|^F2`V+Na3W)qrxqMQOEYk<S&tl_l!*YxH}10aN#goyRtK56ICFGhNXj0!wX9?53roVmTW1j3B!*;I?1kZNgamT2z#hs-eVW=Kv`+lmuPq9AcG20!ZM0JAqFaFmNv_9RFOac{SuhYD;+hR)Z;(Ja5hdxk>s}=(kt{bv^9`IQkHGTTs4w$H`t3GIyhK1CD>I-3$v;8I2A1Mn(xM2l=(6M#^>07fXk-H{oWl-t|W;5_1gVA7t9y3{m^A2dFQ@*`}o$2J=tWvZw%#f&S)$fI5w2nSoyMxrKn=fa8|h;NrH;Dlz(5lb}hl0GJDG(m)pzDXm$;Q6%w1a#-^=w2`3U@sxn|h4^B=Y8X*f+qkJO^9)pSn56hu&dJJLVfd1Dj09bqQ1!YpW^v}bJey6kNu*4`y;OOKVa8StUNB?}4^hdV(4eOam+13uHzh>yuA6Ol5qgr1~;?o~LiFr*)YyO|LoVs$m9#Hf`gz=*T1&=npNZ_3+*gD#Xs7M`ctUf^V2izNzHp2bOBFE4DEs-~MY<#0i8(#y<@ilXC_^Q_}zT#<c7mvGJoPz|#3Mc$d-jz!K;>8L&*h#R0wOFCoom5p&p#b{8(-Y_{4c>h=u~PQ`6&zkrb+LrO7RU#fp$BU{fwy!o<~x%ph@xV7^bto&yIX2L=Gta^<!hTrx;};yIX{GblAb}PHv&z}EJ6gDYz#Y%%5M3Z&(=G9t@(UI=0o1FcX)UW5Ms7q+-L#emV-7-Lka#3(v8dDr?21u<;DpU_0x9bpDUe_2UHLdpWuuc7+Ni@1Y?BjDvVSMG*_Y8M~~^+Lqq`2M!#J1bkqDOZEgZfU}FK*<oJo_#x7ou3z3i}M9*A?r=Wru5Z4&JKB)MtV!>ldXJM=#6KgswSzpK~^44qITALbDMd^$t5b_$$@mX8zx4sdx8n!Hn&P{F2;E$!=LUUgFv8q(ggCiUIBK0b{a-jzzMyssm<ai(NObs(HEc5x*3{q$G-}Av6CkAgEuRXC>@HbKb*ki4Y+y1_?XR=#l)X`*p${Udx3PROl0VPUJ5Uc4^J9Yj4-WXF8-MzfUvQ&+~wv;y-ovRPWNYx^Pn;S`pB1wGd%;8}+tVKM|M0r2FknD|f$T{YIMv0>=oL4f0LNr(ZIPRSnAGs^^M$NHI%zIp{1Z5~h!5qla6|>sP1TMo0{5v!>w<>w25{kJ*u{i>jN~3k-z}~a;a?!`;d@FMW<*T-!1A#+U_QxI*-vt4Wg@$3XBnK_IEikFEVfewK4euF6mZ4lsW?n0DbKOWDew&F9L!;y^UTgCzFU+tGKekv`1UDtI!#2e{#j1iVvQ()HA}%X}$6B8T0p?d;eH(;|?AyQg0WPnmhh)!Tsr!;)q9MK0Cro@<GEjbl_t!#FEBb82bStm~?~17;2p%r!A<^C>xe{nqvDd*hARSoq2c(YP=D46A#vKPzw#yy&ODMqPwVo0p%XumQDp2=7iU8-gd83{f2rMIV!>|HOCGvjt*Yu7mLhIl`kLwJ<+)pZPA^t=5)zy%KUpiR`5O0rpKfEKBS6M0Q2HN88ig9?!Y?k9T$l0_DdFx`Avc2E+>u+DfTZdSsTB~V0fXOR&OelO~QMXG;YvF6HPA@NyV4HZy3K~t3eUpTMs%;a_gnr`@PPmuu2ZLdv+o#Tqn}MO-QHC}sGFIIDU-*91`jLyRs$>K-9}gJ!1>kynG9VcNRWSj_vo^)3%Yl4?_y3J8=^aKZvG&rKCh@cDegF6JVf+?Acv4Bs^Mr3J_CH^Brp?u`IGm=7+n94Ifg{^J{$Xgr2%N|;v6huLTZre|*b}w*d0qy#W^SMauR<0BCEGMmjWhJsAvFv7(fs8yKu>;wZ51ED0xEt${*6Nrj|kSTVE0D}j)P{0q~wE<y2GQkLq+})$qD6}-;PsV0}75c;(#vNn}fi3sm3OBb9EMi1)5*mBSv6k^?Hz8pLJXib)*Cc)tF5GLLubx{Fb&N6pCJIY6lE|lPR5nz>iviL)j4VS6Tt31gAlU6&)j-`?pd~L*%Ux?B>LhI!krOji*4t-82L28gPJ3u3_*2u)HHBq0)z=b%2$d{{S0(B47~(vf*F^tZJoonepH+EhNO{pY{ya2LPB!#)7#+dR_P<3R)^e2D$8}0TLQvQnLNEK&rNIdle@VEdPa*R1IuB!?z}g%g*D`Y1*a79TR`Y$V3oPh86}JG7(}F#x3xASn(mKGKX>O!_BM-ntZdC3HRez=MT7l7)2;k>m)hfoDnIcE(ppba{@$~AU?HaC2?#O!bP+yB$?8~BQ#gluPUjEO%(hjn)2PHJh8EPx3mZ*u5bS^eeu#KD`o=T3&Xz?lh_uRE<|WPsm_5V;|grlfn96C4Au*6#k8WbSi<{_+`tYuGEiqR2~Vc8GdK$`(IV?;#exYsaV4mFg|f2RO+uy<3mH_{K<a|$=8mLxi$8Mh9Jj6lW&}>y7uc(G<seYKfGl2};5T|TuIA8X%~@NagcJCXgyv=3#C06li#6Zd-UxH-LwswI_f7nz!md~9^uGqAQFXlz{O#9L7WFL(G8B>BR-jwrfsw%Efj?{nfqi5(dY3y}yvc>yFelods=%iBO1pr#u|xaR`t(7{F`2pa0i%~~sp9B`Y}MYbq@!!u=lyp{?rLEYNPfVowOcFOD2&$p6M}aTOCqsK`{YCVd?h*e4q6U{N#WfYrSLHlYF1B=UI$$CF51jj(Ml*I;2}Ynd>t~C(N_w?YQ#hQpA9A)GZ1Wf7O9H35e)$<0B(l^f#Wtc`hbax53EP)`ih3#8#x~iqz;mQuVB*v;UR`l(o>in&(eLjf2;Q4Tb$3>trQ%j+yG3*y?%*}6OgBHtdqf~C^_tZyq}bTDQm<dvN3FZ2mdvjC&tDm69>2Ud|c^72$U*-ZAP@)g!s52$^Y?pjCURzX{m`5-7t$_A23c3sBJFejo~NP4XDNo0}x9Pa@X|;GsMx|l?&Hp8Ic@8^i`mm%j_F`;iyN-y=%qms#xMEF)1?Qr7F(I@G;-(?VveJ_k}n@HzvoI+MHug`miT!_yYF}x|YfK&Q2(}&i%RS{Y4n-TP!E7<iyh>6hwA73=O&mN-W6MM*zQlh~VG5i>j73s=CfT^-{SGa5t(HFOMrZK+EVnB=!_fVx`1~*a1JE7$9e!t6iNRA!ljxTz*|=r3y>mnATjZBFCx>+=eCq^H&Pg4iQhU0G6xfPtpd`;pivNiR6!wGSFbh(m%Ysc_+Dt6Yfy}QkRD0ongu7{ji|8cH5`>a5g!2$oxudsjR!cbqdRNXYCW!)|cJVN&(V+-!qr>ZV9)FC88OCcG?H>$$oGMVH|Q4)dr-N58H>rR7bnGZzH+7LmJ_&Q-tjPWOv?lze}w*|Gx;k!`pwmR9=*?b}r_Fp}~wINL=?1@YSdNM6`_*?3Qq$%N;QdCAzvjD7?)|B-&l{9Ez}UdMxb#z9c~|Eg=KIwf#HrGaWR11vD4{)W>S4@Z?@A_ye9J_eT>MAW%rTrB@Q}7uO~#;QNdo&thf&LhT`A(EjbGIT%pO3D^dGp*7w&dFCG>s49I*8XltM_9H5#XE6+62_!%{Hdn?yS~lCaR>1_)!hNf#vjA@OdZKLsn*K<6k*?SC3r6s5Nt}q>GD*pJo@f4NngoPo!Fc@cIM%R-G*09M(ac#l59J1xofZ4Fex4cWcZI0^c_K>ezskI0$wjkwnm-Xonmja$i%Wkp0Dtjc*2(_Fp^&r@DSzEqdWzzv0*wNH*blhSZiPr-2`pRSR|CPRIbYvaMNo}UGuTfUN~6O#NhXx#fV=1ay~hSkF%-nxus06nIChhfpSAOwswXu4E{m&wNnp|axE$IhVkh~nXIdRo3#WBq_kagk_~u#EFeb(H|Ha%aOPV>)g3{D$@m<)t7Hbz7C+_3zT}dmeD2G|ddxaLM1V)4)<Yk>X!x@BT`hPRAgdeE7M>YiBJ$q-f1!{(~j4AKl$6vAZFD-kxDO(g$N@BKg^oo<2C^s8pfWP0-JGNJ;Ajc#U8WR$lWnAn4qBV6t1qk)1X3(Mds`f4jEb5c$xsDBkLSpcVaUgZ#j-|Hc*~aW3-zz8VCpZ#?PrvIDgz5!cnd1m%*HE1XG|g3n+r<^Hp=cr$!y8x*ht^LY+`v`*UC~S?$y76&Qoyk?_D*>v<mm?2MMGR-?!;-fM1Pr@08RABEN*CT5i#S{UFkvs9)_G@d@4CWrU=+x2vGQ1FMWSSJ<NgBT#_h-jz4Vwxpc24w8nTIj7y8TN<G)xE)b>CgktCrROb&(z{TtvAbAvg$B3x2PaQ?#F>7Bq3P4Q?m3pwd<3AI;LWXk`#zZf7U>=rZ6*I{|Gmy#!dVh{l(ANre=|Cro%?}@79;&EeaMug(+`zim+K_skStJnSYQ6G}7(Wg_hNrt2Lo1b@K)<sDfl&$JZF|tmGeT5Rb*26>@yz+M3djAwL1u1|FS0u-vwTiOFKfIiv1S~Sq@Mh?;o2s@3mlSAuhIKf#62u@Y{K8P3I{&KHL=1CsirQDz#c4Ff>6ly`eHu;C1l$@!+(9y9}f#_Pe_6ZMd`sjxE4;}O8<STJl};a518M}C)qT-l5m9l-M`iXfq9WM!#<PlZ_=`U^=f2Rq|_tzKJKeqgLAXfpw!=s{FFI)*1<ez#ABtz6NeAs>gA7>B1{93K1p~T4UnZfI&g(=@fx=5E#^xk5=&N^!*P+nrTbDI^#Tz9kXSnvyrS|a6f5qd13Ts3AnYd!_=Q#W+;xS!Hd4LQq>+0^#qVxv$95AY(A9zV15%jV)*cti6aKOBa9cP!i&G<kj-5L+F#fyUHJ}HIu@MwoUqj4}WYmnc_;v{p=y-Di>Fx3jNO-6(hr&p1uVqz3$A|)((~knp;`KMEMkYf=&4ZkFJSNX9_R*y&Nyqs4fWqF}M97{69$2N(jx}gPR<K+8;9H`nQ_;`#r$XRRnh@t?gQAV?yeFZvu|wTb)>OoXRZKpuP%Mhfa<l*e{`cF7GG+~HtM84_=@8TZz;D)xMWURuBnpA3G8w@9C1+T3qigs>&ilPy+`CJoO*h+(^L_YV^>v9ltaApgE=kis;!W^ifHZ7f8(MbHPjj2cC$?j31r^1ND=x@$+7ui(%zi^-RDKcgZk^Y3WX6P3b4n!Vt}~luDNu!HE*rdt0o_+3NJ<fg$M_j9K~PvUGO~S^;wgr*$s97cBw5~U0Uaq=maWgCrR-(Q*P&-SW%2h7gsi}e;Ty=R$NXbJssc!cwy3;8xPZ~H?fx7M(3fYrp!B_Or2SHOfi1T>9ZCl_?U@Yd9o>fWqKE^aZ~2hra$V<&S1p$L<<?&`QZ=}zRzDXEO(gs9OyA}GJ&3^LGoac<feZl+l;jx@f5|*ZjAY7V5#h+M`x-v{Y<v#)LXB=aN3=d76)homwM4`$Sf}76tOK!|W~3VFu%IVwDn~|5WaCDfo5q}@Cd6PC1N&!PKIB4O+NdG=nWg<r!Qg9u1o0mKicuemR)kOA7iuWYLVnjf1(Uh`KPrLrPt+?iU+C`gf$CDQ5C3Qet16AO-v}l`q0((^+FBAqjSTvm_?oc@!~R4C1x7SyOU)&a&ts_|!ATqXzh_J?T&}0Z!W$tAeAt5IGMqtx4?&TdR_A6L?!hX4{tz{k8-aqe5mG~RT>A>^CcBAHGEUWRTGCDrs<`D`-96PYIB`q);U!nNC=m_x%|x_ga?y%Sv*WXSGjEvDA=@n+{EEb~->Y7dFUqgz=r`YEkEBfG#ADxynZU4K&BKLWEqlfYk0+>;7(>2fE+x>iAW@dUbWi@X<GO&cpFxnJ(mn5IT(7IxZD2a$nT2A_#Dh)$!8Fz(N^pAq!c$A1spI@}r32^<%p$wkdH_LbCN-V;XQ>{ff_BC{UzARMX<2{pakn!+sTK){UfhdZ)KM(4z7F{8s{ly_n@IplXryYaMPkYv6(~a~41+G-fej5}3cJ*W)1C;qp1ro=T)YF4j&}W^_EQI)()Jf{p_VwYD2C`ACdK#fSCHT^W?zr1JQq^20O*xa!e-;|U^dG-B9AuD85XAQn=Q=FkQ$<y2nrSZ0{#$COMlfde4`vFlUv#oEx!ba-na34SL$ivU-{g(AjTw#M@#zzMj_}+XlT|+nDl%ajn@*@5*L9wMKg$8G6Z4pozq>;Z<pgy`f_Id`SBAg>OXZY^DG8YWaPXJqm|59Mbs<*g5gexd$1!)+7AUKe<*LDIV`GV!Uk843_#cuMFy8za|f-fGT5<ELz}dF3=9D!gy<jtPpr)AJw2QKhEh_0M3!{t<cG!RtK~W&6XVyVQY3PU>^qJfkK7hE;Z&fd4c*H~q}0UkWatIsqSCTMnNW{lpyZU_*hJ)#&wxfCd)h}B1D04q!=_n&%8`LjBB5>*1-V+025~VRPhH40#h9Sz_CrZPJFev-ZH0R%C&^I+k!5tl<tuoW6khrVqeQDh=sb|f@UiMa2bMc*mV?qjPv*fCyY)D9V}XA!LQG@^Oir^_t<a*`0Ys|g(Aqv<f-6FCO<4pDH>vUJO)+cVFP}w64fE>_H6HchSO~`VH}tZR6OSSE;|Z8v8UT#L!W7gI(uK*_M8?GNit1DCW@iSQM%t_x$vL5~n#JuwgrNd7RhShINN+JnK)pN+r;9Du3^pmJF6Ix?%0KwY4aC;MR4y^~SY<{pHPZM=LPK@T#*Vj5&5P)A!A3onw`J*{YZ;I$at}wwKNZ89>qosc*`GTg3JXejGdlHj@p1Sc0X6O`JD~_GKVab^jSeFXRO6~tfi((e0DtiwoJ1)+hfL`hhL1h{afEl-P8=^j>tD=>{)vmA01gEdba}>%P^v4UNowM0zLXPchqg+EU)BGfMB2k9F(fx$(J*J%?OQ6)Ju*?}F~z+hOEXZo4{j`KbviX7g2Silz;-F0$joGaFonGwgY+0mz0&B4x4qEn8N7iLo7)`B83>0`G77PiH`ukNAU>?Ct&u1zFFfGxisnN_7+NG6)fUt(2xarHqMLBd?zg>ey}Fi@d>2-BiK~Zd?4tS~^54K@4a?AOd!y=_mBO)7^@C0V<b6Lucko~EZj+?5^njKSAS2whHxJ2?LL_yvTB9^s>&T}LkrV<-rW^USwigy=Q90%)Vq*S<xT-$j@)pOhJSAhQDOkDOo#uhoz_HgL6ov;*IN|cq#wl9~4cU9GaMYpG4VpvOGkHC>HepSTW1~`h1bb%a4cG@FIs$|aO5C}Ld$c0x41|_DNNh|wNJ4S)8bLfX1pMNH$eep2m2M1fch>zDy7D70t{b-05ZrmFu#t55m<M^Q64~$-H>P2X-2iWJi5}#dO#BRlLBt3rWsA(IuNy9^FIeds2KXpjxe@a-Rj==30AHH*IRPwQLBj;O3#i@PPm;bWsC`5GM!OJM@mZE&L6LU7egTf(&55Fn&O^e8(cOH2f*)Jmmm#z3zR7zjXL8^R2q((1VvdqY=n6-KD%ebwm@e>i2`~Zt|AW`1fu^-qGdb>VQX2H-`>cpvy>!CJh^&6nKc#~b1!lG~BHcj2&2GX{XHF1s0?S^6ZvU<nC@Ijjj$b=D=s&mMg1+i#=OFl`B^m5x)8@x8jrWW=GlF_yH)ej5D}qIg88bgL4@lD(n*2gMu`Bp87(2Aw;|7^WfJXT`AAwyIhhQsSMbA5|8kU)BGl$RkK~-fANqo*XlHb53*9kgnImPEYa(^)hrHc*nd7dQK-n|A@S+O#e{-ZVqpLjz+SyE!B$qp;YVis31Cy7Q6Hb6^HWZQqZnW(VQ0W-SftWU_kWC=#ZLbn7W{6*OyT@e0E0E`t)EYH>8ckJ{#!poztW%=R48g6D<Xo?@2n0ypNdw<6UN?ypBL6K}TlP3AKJJj;gn&*MG+)#c~92wU7(xZfqARy30*!9HJyaC;T=Lp`2^MeVJ=w{bIg6Jd3)+{2;F!OITCcs@3$uxyOzdG6Y+!XT3%VC+QjpZ&cJZcB|M1zSCapcafQrqv4kXIT3kn#Lu>2a9BkDC_8_<f2Lm#aO$zt;s>uKHRpnY0AxQ<57d*WMm@B}#ilt})(?M!DvRgz5q)0uD~X&E}B&H=&_Of1>3Zyfd;`mApnH=ngea;CNS|!t8_pJ(vq<UZTK0Bs_3BoCfN52EWnti|#8Do%vqAVDlhjo_&BBDdz&<HXZO*P=eHeK7f_)QsE_eH`KSlZ~c0D9Ve?sm)QM;MV%*=hg<eS7|C5;5P;(pfjk1qby{OJ#Euc{aL6OZpdg}ExFt*MUt=w2avDSrq`~L+h6e#Ru)~dgnOk<|wX9KRhr${pKs3Phd+Wg&d5duw18#G22rXnNz!*()pq_Ag8ueCP^&L?GHe^MSKF+1qZS4$Bb$wy1<Yc4;xK<fIZb#}G98qhbCuO^7kj`;rX`s^8vrO<9QYPy)faD;vREjf$o6u;+Lg*SKn<3T#k1#~TfG70kg}BWfcSx#)B4o7*{NpZZrNC~K^5N^?f_OTZrd~q)OheAa=93*!%`Ya96PF{Dcyxsx|0w<_x;SM>0W6^TJd20Ej1QH+MoJ5UiRVx&<FX#jGyuuSB0D70SRAwM-EzD5mP_I2miiS6QyzNi4)fiQn3n(g8_?XUr0lHf71n;!0p$Lb2$Dev;DWs5(?fF2t~C52Y-NzPr2&h`$_L>N2tr~0i5!&;doDuo9h|sOfE%$(iXz;(KUTKsq!Kohwy_J55X`x!5s9XB#MbZ%e7fzDRaPDqfVg~)OFi#78(<;eC|ZN2$o`>1cW_Z$ayO`T_KQG5#7k+@7a*K&3B&@FY}C!)ZcGR2@;>>Y3pKhB5BP3~oNaHk;-Op=yu}-uaz0&JIZL|5MT^l)(kGR--p+Nk!i|9wC${ksH$$Qu0G{3gQN0#SFIEjdDw`knGWajp0lg}5j`8NzN(1?<TqU0tQ+6Xuj5wwfgu|ic<S@pFVoJGNTr%PP<>XQrE<1$^)VlSE4!2NFxTS;M^{O;ZBHCdC%VXGwz3@I2e-AC$k%bn<MUS@!e&Ne*4|!ks&9~|>MJIQCYzj=!x2>(5z-juGM+_Jv$i6~^9B|-2N=WV|6%~<?u<vxC1H=o0h!|lE5V2G;0x@DxF5gYcdIx_>v{0ZX!*|&2oW3wUa#XDpWZm2pH>xrs)|C7;@5|h`E{H8i)U6QVn#Mc)kD%Q+92(&1{c7VdV|TogF4d|$*$A{w_uFCq&+)Q~Z=+g{%P2Z<sJ6}8_CuUbgZI3-u}dVGMK>r@3O=j}9>@%!H^g})a>4maF4TVLpI(}2Z0PPGv<_>PLUjN-9QVk(O>7NbA^$;al%suEL1n%%Rv3C#1xx^0@PAt&g~%}y<LBDnhZd{pvKEvMh-8sze7%R$QO5j*ENXS2?p`kQcbsI@HykPf%_ZZ2lhCKLBO;!WEm*Uh2#0eD3VjBv#8$qw19*S!x3gzBPC_YyAf7Y)5v-eF|1brJTM0I$_lK<H;j2;V0&r;OKm+?p6IsVrog^UKJ6-a{O!bD)@QOG=PftJgLoW^KTpi8(cH%c&;%YjQRo<u+<WL+;9HSIYhRMDH$aRW?yftja?>q4cJhxfV<kW86jbh%#!Y}lgpt3>r2=}daS5M>nv`HYQ#Q<=V8sn`eF5<^c5J*5A>L(Ux`19@~W|S&udorjK2A&ZWwk?gnsI-lVr7__;KPgc#FBH)^a`*DOX8&aNpa4#1-s=k*)msTD7-3$<jZykwr0fM>vFdPIg}Kn)O#hqwj$BV13`tkGgEQXF&%|Vy{^<K%cglD((SArKf6(u9(GWo-(t(*%FB`|Pww39i3`2^UCTLrqPH*kIoVwSRub5%^ek)^G;l}pv7TRS4oow<P)3Hx9JRCaghQiV_Ghr9y#flDldwi>u2v=gzNqxEt4ItBE1S5Eu3rpZlAc@~Xy=Vc)z^!lVed+&wH`jz^RV{}x5_9jrzO1f8J3{!cO+rai3*`rG%_R8A{3!#0JWOE{(!i9wuWnO7GmLIMVni{wvE?zIFr*XVMKQn!?9<m7SZP5kbwXQ;m{p-j=9n7$nh3GD*Eo*rF>THSOdGzhjBFd=cObpls>F(Yd3CtY4*To8!3^CBTZ2qn4tb!5PFmp$L@f!eL@Ga{R*~eCyH|P<))|n8kNaUEfRn(%1ckxwIk=kxdIyxF|K5{~Rr4@Z&sd7giGvq?QGMU;HPOjZVE$~<TWyX}B}kgm1d+ItJ@bS)_6|At%wTx0h@NCTRTc700;=l$HwPBfusG+dqk)~m2=sPfZsk6?vq{9NhK>&a?nR#V=^Y#bC95`R4#+w*8&YTsMcDI3K*6XjU?lArj!CD<p;zV}7Y+oeyN|}B>CvYEz!#7{rxCK`qhNpST)rWD7-~En?Xym8uaAXjl#^__5gHV9%3homPc*}S>Kkb4COd9Aeh$qz;<YlCxN7nmnb-u`)c)wro=Jl^N`oB)E<=JleIQR+tf3qiSs=|qq44zH26htSMnm7y+&n>M^7a#|7Rl$RM%bfj@E0N`A;#f(X@snjU5lz=n^m?HQrmB2&E<Rl3vsW`JZw{1F6ik=ySlVM7QjmEJ#lLQ^B+W_cU2}LpKD<f5BWsbB#iz}2;5L~BOKjMxier@9AL~3rE6liEi|6iSwNo?<x!awJ7lWk&a#xVO5_9c-F_i>>~vgkoZt+)5AN3|)hD2&Vg&V5Uw8Po{6+KKHQPnSwOJZA&x93y9A8<)#b<%dalVL9G3&^o=@Kza$3}+iW^C#vtNeL$BY$s2N?0^OS59aAU5$Z5k}(5+v(*9k|NVm4gd}P}YC(}$C7S}uRs(nflSf83J;qAw3$ORY9y~52_kJ1uI_R(9T;Syq>UXoJJ4z|8d1k_U*NxhIv-S1iaRY1EOD1Z2!8AVf$MhO+x9J0)BDffFwUB+)%<W|Wq`k}S+1{*WN%^vuxhB=#bqXd)M8%!<Lel--N%Nu)&)!kWS9_yC^nNJg?yskCGbUmAT{)PjX6=w1HCw1~#P}Y<ECHA;{ja+_%yQ>1Us*`7aWw_@e6kQrcGFAr%`=kO&iGlo6zOc&;P=LP&LAS2ICuq8L6UiI{eP4e>(%quv*-rcQbaI<F}c<oJw4*OA0FhHO9Y@PN%@FA$3xa~&Y0_Y$52^x&TwaqKh&JqKqkcVEz+CrxAR@{EHF;z9zODNXZFnIbO?|$Avzoqc=>NAav`-$byRIxA88yqL{k(~8nbog&jtQHbv*k_qf@8S65YM4%8-mXCT_z%$cd;`J>}Qem(#it@0&DaY6n^_=^YWt)G6XW@gc)z;gmNW1cg*)D5jVwJj#rqdfpa1=)*h5l7t8hX{d`;`K|Ov7B_ye!So5Hl`sxpx>oYjYu_1*9qoyn-UohSoGrv0BZ4zaE4&+c1{ZDn)YCa_n|0Y58arG_oUCZY<-IRd*cdn7jlVq@#C*1zi!&Rz2xHG=5M_|fQ<)qiF=aq%D%uy_&3p6!8p3NJCN#OOW22}k%Cad!y6_U_3qDVw3{;1gx`B7dDiyuePz)xHVE%6Cv5gWp8JT`fm}luli9^!3*`DJNSC#jYsxG(+iv(ipSDl0tfBcc=beK%Bu?^DnX}Hp_D##^52X_qQZ7PCf<9YGAN;7$SsiJ+_E4$q_$icj|oN9x=<g@L3*6XzMPI#l@5E8jIjI^DVo3$=FJ70AaLM&>TNQqU0{f4CcoO!QDhR=EXe`-zCUR2)KfrGqeTJzYYi4Si0D@ka;1Ae?>#s=5_LlO(K-X@`zd6v52WAMNGLRM!0eo!v4Pi}V6=9`2JRqES)idz2xP})t4FWDmewc$bdQX_~x^@xNPR?~<cmnVwC`+rOU<@Z!L!fE8&8v8Yw4FtQy)@6oW<*;bRS%-b5`h(KEvgfs5+9iXD39v-QA)}0*!3z%f<~80UAY7G&$&*UWQmfI4>Y|HyB5kxJq>z7$wde$(;!`bbG>nJewH4!L`!wSbpdZLTMKT7y>}HWgPqu`h30}>ud*J{?QRF$bqKGsix6F)N<x62wP6bQY?=_wN<ytTlmAT~&rbo%Ar2;xc@7ZMn0kOT_^lX0&RX_4`$ts3vUh^o%$dE}20s1Z$oxcXLm8#mmJ($s8+(L28SHewDJm)&f16Tuz3l%yq?h(&7XPtNmrXG1Pyt%4fo&!Q((Jo$iy{vXy2HK|F?T`uq6YUk@`83y*B0}dl4}NImy%%K##D4d_L!<b7wbBFC*ArRhTt&b9q@>*bAJZ!c#NtI%5;s8QLaH{TjOTrToC!dYkvDY5wvomIEf>%kJ<!UKNM0~$MWGlr&HowMIxT5INVidynUZznIm#o_%zvgrFBKE?Y68D@$i7@~$HHj*gB-$WSkV$Zcz*<6u~qcwu6f!0T9YU>q{h}^l9cG|M<=a|nVonlQgw%ta~MkJH;XSn9J}!@f7#=p^mm?93?ig~)$c;zPQliU$X-6BdtNJ{XRHfN(K)vPkQ}ArhWdY{afDD|*_If2-0CLe95KrY6^Ru$K~ay%i2~8bC0JbG@BgI4^0cADUIUqxg)llMS=t!~gq5?!lID_VXx}IzcwG`86n+6R0P8~Lil)iWuXaofE};0~@o*ontKu?2rS2feXTn=4<kool5blZMuJH(U*=s!34M7`|Y&@vPok&lbbnDB<l-az}er(SVIRfr<wu7b~ka$8klg>M5#IS5JVg$X3+6q5O{Z%;}zHAcEbN5>6hslOt>VyF30;uHFS&b!PcD>gJU>^tmCp*CG$b!$z|CalbaZdRuRW6~}XHR9$TP!?8)c*~(m__MHz_SJJ*^DoYDrCZH5Xjo2q<Z;~+iIE{I@b<@vu&;|efVvCh1FJS-E;%&h_skL=qUEWKQ!W0vE}hOP?2WYJVz<uh{l-)UGFJKCp=(ss-s@A+sVYKBBV4R%cJQCLmyN+F;jjZX>2%O5Q4n8O72^jnttTiKa~#G2ojmB{Dkh_4ag(rjYZtTyrr|b*5c!bM1`g$R>J&aWW%1{*U2AD_5$?e(MC;H)-)`C`9_F}oXw6?ys(yI#223Yhhpge9~sK~mVc}8Qqe3#msAW)arJr2tP>FSTqXk|Vgx|vf)5=9qy4#b-qep53P6~W8y;M1Q2#JPNgn#V&KmD#GmRaZ?>ZmpuA#)BEx-vaMRRp!HrNJSKPkwvcl(s-*kGXvZUsgNCvbaRr@n`CsN9M`Nffb4q|m`!A3(#Ngpsck%{G{bWYu0nW1{HlO`P^L5+5oGlPbPQwDLcVTX5mEsv4ayHqhs>oQ7<n?|eE4EsFBc2aFXUZqc2o{w?MIsAjc<{WmU55TThM6DP3zXp&!tlr^0FvyN1R4Vb^Xp!8WFPC=&i{}nuDrGjV4x!K9P|Ch{7Tt8k#p|pp<edYs&{H(+k$K37Y{w#wphmjI-#9Ppro*wEl+R@e2?^i(gDW&dniDR|W(J{#uAeZH8)xEQ2%uNfKVI<dT3lKb;DEB}h>(z(_wqJ*Bp3zMD&sl1JT)gtaW<Bz-lrtbsIoT34N1isAFaI2aPS7euA4a)=Fz}56_boKgCn772>7-^)lG4ra^Rg-yDm_`5nfqoNo^2z%t<(f+xE$<ny1{8fj=-Tij1ciC@YwXK-{14`=-rLHD(Wl>l*_2ZINJ;#p`i_~;?qfG9~Q!d2y?JS5WeW#XaD?9w7+r<F)4UeTcD@ql`dnT9{vkgY%Cg`yjNQLJEiY^!w~QrqG>Nz7^z*kT0`}tKUUdBi{K`(9~Pm=fJ!Z7WlMLcLB|)WyGhhCD+rJ_;?}!x`!aD5ON(Ctc@Il%*cO!HTJ||`^pc_@txZB?h*}=hKa@aRb+3otcN7`c^9;wblfger+`Jr>bRt}L`JvD!8#qOFsYl?IVrl5*M_qsQ8iumF>FZVc#Ed&@H~$A8@sEPM(_?=rq;IZ@5o%gLD*%j}LjOO+3!?VBR9x`M=qJGQK*s4Lc)%L1&F#&JlV0~$<x@8f@WGP~au~r{9iH^!BaawJx^|A(3r`^b5`Qw#k@qc9NmIG;FtIF5(g(60eS*~$68H?6uVIPO%D~<;zeDA4=lgMYBx!XnV4MOVT&4gP*;BXvwI)s)FexAPQd|HS{y)F_dt~T(`I7%#i7b}EGOfpT4KffoJ~V7G9BK+;YD68J0qmvy-SgI!3|k_q<&jQ4&8Rl>4b2l3L9oHyJsIp@Ya`R`)2tk$jzD#9?)0+dX-9MgQFOrV(#axqMJ&Q5i}w5~(MUy{!BYd*HXBb=%vdeyq~qa5sb04*nU>-e60hn`g%xkgQ*8MBFm&H)<6s#chD?2#9!R4X?$j4&Aw3{tUyVb_f^*jN3fA|K+6k4mbBe|b&}e$X2H`*6Dbzd_>8x2F1_+HG`J1Q|8jPVK;^f~houB;#aZPp@9KFD$%A6#5h{HXhzzGcOOoAYi4uC#^A%wv3UZ5RA#JsK)beQK!>qol3e@qdvj%BSI6q?tiGYy~cI9hpS`v7PzhOqIS>C=RG^<W_Oa=r1o{G=Tu?E;}pKb=z;Q*SCh!_nAq1UZ*yW<7Art>3MqriyxVC$2W^zZwz~+-VEKSXV)ok=>L6ZCbM;fP|?OMtqox%@l20Pj*e5oJXoNgMWIxe9Jq(;O?CPS&auEJ3S0KN+FWn>;k*;MdF#@;F#awgs62ETooV{Gf~9M)8jgMrm3%>{7&2hQRj9QA;Fvv9|16<&bVB#jri~tw1^V1$*Sq@Hqql=oS_b8$t190h&}*-j}|Y3p@<rv<`kdlNgW@MMX-~F*`UV*06<ltPm(12QxG-*>5@szV(dSL%$`Tes*UgejLd{P)1{oQC>H`%xSQh~>;tyMI)yZRZv;s*Jhf%5zws!#UtYFw%tZqPbk1_glnl%U+TsAOa|G7uYqm*sD5B#kJ!dby63lfHM$D#!wPNO5kdSa9dd0#~I{}}cf~V%^s9fMpfA4j5oVz;$s1#;WbHl}5Eyipup+J#nJ=$46A`V6jFOd3&S$}RY2RSLY+Bl9-%sy$^MT?cK4Wz}1&d#dYqZpSl@c;Lf^1jNKr!C+BWn?JEdqC&*v!bryP(ZnzsK_`9N>pEyl9}*FT?(&>94<L(@5tYFEtwVeA|63)9PX$J9;NNeBD(0i;Zo3BQ4w#$)8i&yu)J%=^r0x;K1)Oqc+ME~2qeT6scs_ZbP7kiR^B3A%~0z%Eny^3NnQ0NYNYR5gaFiFWm)_KF;+;LyKmT7Wwn11IzsA|_INA7dKXA@=SZj{J<nVeMfG5cmby+IIX!)U>^tKH7j<na4OXIapoB|UcsDhq#EOZiJe*b3f8ygUm8J7>rn;RwC|~eC&&(plX~z#uV=mrcT;4G#u!3q86v!Y{gcO<(DMpFpp(rJK!<aBXts9F{sv?WUY*~1KNoWfM@>bg{pi|+7wGknJp9{c%qK%a&@=`_f`D6bDkMLHO=T$02cKuBJ>ni4#p<jpF#YgbQF6>&5lK)sx#D!!{sUzAbEBv+~iP<Ai%Tu$~v(wrrKfa`W0iT3QAfoB_23NRJqqXvDt`pSiAw%Cm68P)Ei{-Ee{BjiBCK?Hm>B-%`$xv5o9#e=xI8@&f*3?aVra6_wTEZFlI{kx+J)gRjZjU>#o#tJ5PP^3bKTwIqGaNp|wauUa0g7*U!Qzd-OHDliO<JXl(=`DMUs9q%MDLR0H+l^TjmVrINgg_I)E57wk_u*yOdzIYDZ1~|Q~B;`vWSTX2kJ>MtyZ9(Zm5%4i%_#LcA#=)P^PTO2nLI0AENaTt4%mAEhMwuQq;IaUSi&^uj@^?HJ8X#xy3rV#~D3w;8zqHxzhsYpO6PhlJiI;vzQfC<MlpFsjRum1t%yvcRiMKeK{QY1#(*PYxH<hSLI(IBdn%2Z$!ol=C%i`1rO|Dx?;ddr_;NfvRYGqPP;ugr-vzcZh<<h!3&xj5oN$4rkDK%m=nR<rVDHqAPoM_?miRW0YT*_iJAZtWyvQF6<m;%<}pG_ZY>o4BW^6v)w;T|;i1GF@5E+xHk&Q+sjYNTgApB`NYVuTihZ3q0skEu7ZVZWnBwg3J2Y=fNm0YUL5}NoK|!y8c=ie+pQvCPKu=E=wEP9IUMBg>`d7y4FUYJ3_uIh4+ROAjn3X9dV*A-WmS1HXI&?^!rw!%(c}}Z=#6o*ViOOSK<zS*yyXC%yBowZJmg~l9C6}1lC6%UK?SIT+OwWU<;9f0cAV`nuhAgDhIvzCD))ST_SYEuBL_Fb{+Y{d<gLLYpjoRc0ed`#2eP?jaR8>K)0CVkc&M@U;{7W-{9b*Xiu#?KiNIUR7#3mhRj4|Q8%~7}L7-f2>#aDE(aii&FSo32yJ#aIKfR1+$tv;b@S;KF_iFEsfnw%gLxSY#lQnwahN<-c~wJo|cq9`Oa5l8xE2!3A}Susmvm5{plV=9&5J)b=SP#+|%kwNgp)UL<}KBC$FCo)dEg#mCrgSb!j+)}$70{7XRJn|$B01NE+MW%ZGu_grdoh&gNp`Zg*A@z&oKwZgLVBk}uPFgQ6%906Spy12OKkoSQ3}U&2OxS=uDJA1_i3_WQx+ftLgu;~`w$b&rC-))~3SFzzVGT$C9{r&?iB7Ak#Q$^ROwA16f>bz^duP6={`Gt@EinjYu!5c##A_!8X$=6IK@^buwJyJ>J>^(cNWk?I;1gu6zl4fG>MQXLD~WN5?#awM3D>|BK#f5(0@rFu+AG52rRDami<2G@l9G!I3E3=M@oRUaCJ!llf9NwXo0=Gh6cpMsKZjz8^uOzzujnFV80RGEGWI(h$-o`GCxWz57Zc^d5W;&-1(FKJaN^h-VGhpJ{sa-g(?-nN8bb+1*C(~7p0B_O3sR<wG8d=`F$Xj*!W@4$g8N{S9}ABQ5+s?jUtC}in&sa<NbN@evwk#6Mbt>)aD0Wj^t7(H^NK~kEy(LuCp>41g0d)KpsEioD$rgmKeZyYWH@Ev%%5ktHS0vx1I3XdCrYB16U_HoiD6A^NZ))1#G1ulw)gjFa+~Xp5bV3QgU4iYOt2(ivU0=lC=idakW`j4{_KE`Bwd%tzyd9su>Z5QP{KX(M`LxzZrDmD5hTKPWbl-KI>aWcBZ$#Muy&|8=Bq^Pqw&JH7{xOeV}(8A8ckA=7f#3>y$W6wGl{k9+AaeM16g{=FeYFSPVvHS@C9=sTbR)p1!$q!VHgxMlPSUfz~>fkA<WSs2P(|w3P6PSfjzrA=sL(!?6NEC($4Kyn8qo_#?WuR!eFHSN`~!JEIb2D@JFgut|wbyx(v?Ep<%U*!5XF4nku+Qcr!=IrLlgRno38_-{nwB{x{YI?-db@so7AWunPgZp#vlUJY`gO{6N*4IRR~CFUY(NebY2|v=Vo`SRBnmU7L(63b`N;67o{JQ<AWfCyU_R+kij3mh%WjCL6N>s67L%ZYY>87kL4-BO3iIanWiS6hja!ow8CQMW+XqjXp2UO|xZqk55FkIHrG6d1GZTTqjD@Ua5qZ!?{XusD&}We%8o2uz92bFZ_VkKr=F-Xg|vUARCZ<MZ~pi)4?6+R?{xWyz+5PN7k)1>1-j?Hkrrf6W)IGfrw2lf&@za)U2Wx-a;JLjE5qKK<jt1;7JOpaulOAS7ft-hdfo_uuVfLUA%`CU8KSbYuxotDil=Y6-j1?B8G$4Ww&eDLZ3Gm;10EQ3p?e!fRl&J1T%y4BZiI~zZ$3be|3U!f61TE=8M5~>d8`PhbLQB!k8qXX60Tg7;yYYY;f3&4*bsPO)|pI!_(>iGpy41Jw_X*tV0eB>4`_$H^6gh89!rGS?n=Qmn@*mJb^1Ju_5y9+hzF@(F<ZIU8)<!u@Yd2{=H;loEy&5t1Q9|R1;BQJOy?%Vx$nFG*u%{yI4Ax<%`AJR6lEH*nc2PR(uB}Li%i0BCrE2K=zj=l<L)ujBGXX01?Mxb=b3@rj}S_9Z@G1cU-l^!HKykp#B4(fWe_-O&7N4H!j+lM>DR#FlCZ+Xfk?`!2iH!_*frb4ufg?c+9Cmb!+45Y>0Cw#Jsf+k?i~!iv_(uf@<$=>q_No#js@RM;kmwFD&g4NHEk@{FCZx$*M|-05gs*#X)F-?d)h|$_BTlKxNDJmNN3q6gCAky;Ok4##fd1Yh@|}ui4tJct%;UE!Tu)P&^xtw-jrG?OBfnN~e6JHr$IzqEw*RU!RSHmZ}Ub0GwFX`)kK{j7623u>=q?Er_|`1Bi3J4azZ9%`60BVFY&Z^Bx|T?YN=PEBR5*1Nhm&q^~g6Dd}mmTw>m2=|CI7OP;B81LDuzW>Ik)VQ(DKJIpTYgdp+Vh-{`NN-Nn500Einh>B|DM^DAU2%1Jpk&Xh~{gjEdP*a{$Wpt-&BZJuisTswI#;4v6|6;jSSru*FtvwQ`Wip*cUVxuUCq*^unXW2nY_V7W6e)|N6lC6sW~pC|m`{6<!vn1p_yKpw#h?65&oXnK|F<ToR3OKuqBo6aC&r}{p$ODUVRw$11W~2GnZb&@QRiK=hhZFQup(gi3v!-7G8ZHp|B$Uu84??kT*WGJ+_&P@E?>xaO{|rZW7=25<S82lbbM@UBft$LFgHU(Sc@647+ZsU3^askS6IUU(TUA+55C9&Q&oUdFfrIaw#>7&tM$;6mervH@yg~hhOb0Ztju|3WI}00u>2H}rL%}+CV0JuNm}dMaAy2mR?Szobr`LDU!M@BTTWM}?})K~#2IiG9&+*G=fL5J`~Qjn7o7;{*W6fa+O+&Ag4e^)wJWvKfLq%yju0yhZHCn!p%rD}%Y!KVnVD_V6xD`O0`_2~!mef8sW@bD7mg?Fq_o5rQz<~H1ba;m#!l6wdYd@HS#o;P-5SHr5KDS4y}L~-O@FHHuNK?0KMloL+El5i4snDuqxuRsAz&&%xX+`o!X?&TNLrav19fNpqJiR7Flg%+^yF7I9&qWLl5>H{!2qK3WXVmB&SI>fgqDn_(W~z;N@Slf1tY&@yo~5<o1VJL?+41C5lE|GAH~BdH29H(ZUFKkuXgSz;BG>uq_1C;YTAT0Qz}{Ps^ew^Mc>YB3T_Nnh8hMVfsJ}Zn_7ejcr`GK$~jQIT7skgU?S9Jb&wjY=;*7B6Y|-)1tBmx<xbS_&+VCfk1JEho-xa1{jt-1Nh(eaz=w`zXewGb46$@9HJrObqm;(+D^|&!bDT?CxTbwdz-HiTY0F?d$4DV6%-^IRiE+>XON5t_>Wi0!j7jW@mMeWmMU+BmACc_W8Sq$)fZ5bUo!M=QhFzsgtpO;eW)i^lT}GU}%!o$v2w8=kKnEMxgv;V&qRMmQxU8DG`KK48VZwjMBvf+!X@GSNgAo@~GHd;Wox8am(_E&ckpEdf2Yhfqt*jX#H9$>k&U86P+*VH^8NrC)J|Sg{kDc<@oRIQ`{_`fle?pps*cUb$w8|y-vt4d=Jv3><hI7Kf8Hz9+OvcR(Z+Mh7=eF(t2@p67!d$DZkzNY92z1$V9s`0*a^d6#U+1`Zp20e#H>6K_khuOL6Av6L%SKE;0b#qLeASO+WkI+Z6pJ1dq`OYBZpl!4h3DPHJY_Sfp>o%VHRP0cat-gAoenb~U0F01rbMDjLXSXyHBwM<!Ud<+ZDe|`k~Ly-_`6cYj-H!Mt3VWnss0re2!bEAnmp7F@{+=IX!jV&Wg&siB$>g!(ToYbB2Bd`@S|8$TfEf~)iHlpHiVVniqm0Q*9L>3VCWQpxO(umAX}lZYN-Y!Aj7uptO7;l!l170i8bFn_nby?gu3uS)JKnt6Ih}6<pP*tGZ;{KwF(3Z^lYj?fm=j+-wJH7t+aLU5Aeql6rNN40ZXP1Y0xoC^}<wvOdA)YL{C`aqC;;`5;-m^0jRgH?|}6S^W@pFT3u){<CIbtx{SDk*o{G9Wt0Zo@y$1o;cRTv(m<$2Ydn+`V=4do&>d&?GhXvw*rrl1ESgjD)Nv<#7ENef<Gpx^d$NXPd2gy#kB&CJ+2vdnY<Z<pj7L2d=A-(6CR@vtAK=zn%gN_IPc9$wT7X4YVQE0RWty@1{r0#_0fS@NC$+&<uFx?$g6?m1N1y0a8r2jXlf8U>2q|gMA1<&5`grZVt!bid)8>A3@Lk+o8e#uBJ|7wo$Kxb@v%+m*($5_&);pd^`>pjClovZc!i+M&Jnm{Ye0j|Ok6<w2Efn++Ygl$}lve$n=ggkEk_`GGn`S#VD5wsh3yHDhrYaPcy*JTq@kBH90^^Ei2cH5qalJ~V9@%XtVRoY!_%jOX?yYR<5wK5nJuSyG<__)<u#B|H5Qow>$4bHqVkxXCJUSP%QA5BDDw&F!Z}2BVgp(%|ry|XqGW|Gu%iP4M-hy6xF9Xfa^(R5QghugBRyT<~9aScn1$B#)aqhrFP_F~YMl@lse>8(^BGgIds$}SRD>cdru#$pU()^L8F{1nM$5rrj$A~!?CX^2b$k-GTqH*#Mn2=f(Er#0^Y1Zjdr$1w#iQ(y@bqSLZGDQlXDR=zod@+RQwJJ+*Ue}_vcxyyn5OA&ll?*`$QmzdB_ms9q`wJrokbdbqC@(>atY#e_>X$=MnQ2S}x`Q3^de$=TkfG-J_>tjD_lLiEfqT^tpLE1HEqxxOq6Px~7rjohF!*W$c6=c#?+_3qJDaA&Xl<VP9Z#<d>A^{U<hrgOyH&uK9im6VbP5cNyz6J6mHYyIQSV(nh_G$z3p8|tI`OA(=Q<7RzqCg{W4KaZlP|)@#08@E1~R4%Z5hYkH~KhlmVX1O5XdpCJ%hJy88P+d<6zZA)CrJr43ox}=BD5r!f`1}lkRf)l>AnRr~+e=3ld=1$&s~wwL^8N72d3Xu^?waF=RREq|kt*h3FUeO=g@&2$8Xlan{s^gR1_b6zhxdw3a;-HxmC<K4y0!v2%v&uJ4;z(b<OcoYIVD=H#VM{F)(R(~jcdb`W_0l8K)eSbPMgY}Sk0GAo|#;QWq0HQVf)_akKh?>(FsJurBJ6IC%DuR>~!%{ZGdx)Z9bL&g9fXK=56qw_R}b{KB5bvnG`S#>%o)B{lQ6w|}WG+(Navf9o=OQue^v)Al4A$#YcBZlRyN9PO|nNgr?xG0f(tiu}ryUQ!mLs}^|a%6O)W1$&=3s}mE^Y`JqBJsh39MwN%>e3*-8?0Ni;Sz@&w<eCpgVTrICIV7ITBN%S8)eCxL4EAGF<wPl`cLf`_TW%3-;aMMG-;8iOVQ=g{JCf?ka<;jY`5TZgHx*|NS#|YSmnhv02V}+Or61j&a;-^I=4z+W&Q^G3S&$?rE76aUg1z7iySy`&raXi<DpDvos=AoJQOy#Xjl7>x}3X>5n|O05B5axuqYVR&l=J;BE=fZI5Tfg4V!=)#7qRmEMhv<*fgsw^KA12cbhumN$#XQTCK+FpusQ7X7It(<7P5J5R-UF_jptT(ICP$2%kMSjzEmz8$#j>z{-t{&SZp946GSuggJs5`N7&4$qJc(x-W|Jt1(vLGG8d6isio`|85J)gZF_V0Zxs^<)Tg=CxOX3>y+(eF=g5CZhvHELI9RV9`usX_qflo;ql%_we*w|;GW5ji`knZqF((z($FJ&DzPkMF!Bt4V3&xQ&0untu(Xut^oIcDUJQ3d6)nBvf>&LR(6-)UXEPH;UxNO!oZHjwDxgV9Ms}GI#ttm_5OxPM&bxXZ@B!C3rv}l?O0OY@2pYsaI5NtE%xB=K_^~cKDd2yv{u1jj`Ae)Jf+*<iA!JD~P4sfj4;eK`?0nHKBTX!@un*~A)_XK(*;tK=2S-lYQ5|=DB{sLJ8o<P^q_pf%EJvk<A|*_9X0Gd2`PwDG2b%3*L3bX!<e<OfL7ry6Y=b0$)vSxJOG->}YBPpg7udFt_sxqJ?MDIo9>d_+M`65?<UeD3Vs(Sk4tn)8jY~x1naHs>m}nO3S<8Dfe4yzni880<(TQ4@zoHXjQ4%uIJh!KlS!KUAAdeZ#odK$!AQ=1M;Tz{|3;5h-VkFr|i4{MZh~0eX%=}c-gt2<7ny;Op1(cQv;R!ybP>K@8F|N<k=k1nESh|vqM-#T4Rg(WA(%9FA%*#f{d)mUG5&#@5z|jD})uI`4WKae6i6&QWrRM)W5i55&+)Zadb)tOw$t_`Gd<E3-34Xxf+Qn&xrvHr`icf@@tzCa{v&}_<qj=SiR7g;(@rebpdWq)F**44hR4wxS-64KcB9QD<;zqk5v>LqLEdnw&T$s7Yp#EA2B+AoqKE86UILW%ap$&~F?nFm;nE&7mHtZ(65pjuesjjw)U}PMNS70tf*JV&IWT+?!CF=4*9$w`*&^Y@lhaRts?r~0lTvF>`MTrWC-Ep<>V=7dr<lj$PtB?||28Z^-vD|qfj$Y`H$?iE}l9z?^LeE=v$y#BjXn~R}_|Mfwd%;At`qEn9E?@a(w>^r?yx)oJDU*OS9pml`fwvksM=6;h)9oew`1O#bcI(}5!{55NVY($%N!L#f{<Bx9nR{j{H%qUwCDVm-mBoPTGY{N~$-_^=a9u&udS6Ej_pMq33Q=4pXyC75^A}P?e<&tS9{vV$N*|-U9^6zS+biBc-Xjt(9O*rZj`Gm{T3p&dWC<?1E_D!?(zVWsPlYUz%%8iB%Qs8vy>P#4?rw;bc9p9@DwB=QNJ2g16UVGuv*ftK&o<0IMA`o6kNuAOXA)#<`m%8UGbhOhYy7Z17nbEz!Hrj44U9Zv%XS3WM|gWNWg`_V9BIK=ohEiSTkXMn<TBu%dW+0dBBvy3Vn|Y#9d~Ez?|~u>d(xo`uz9VSBd%)kbj)%W**gU&@_-64`#1mE7%!6EjO1B6sx8Nu(hzfS|AYyio}a)wufk|!&w=tbEKeMUQYg+(L9WR&Z0${2X4$*i8wG)SJpLy89~E>Ghg5_Y=CXGpU*!fGh-9YX46GFDm_!u#EGi(GdHJt<`03R}R+|(tED8GT+I=NGb0l>UDzu_%bQ*suMG6tPFT!mw__BLsyA7Qu2A=H_OWPyf^hyuIvGPmE_V~e#bOvZzomy>HVb}%gTgyeM*8igE&H<@KE(}+3>XWr;cw;3T#d#F?h_>58R^gw;42bpq(R5TUxK|wo&G>Q<CMLfaz-!T0>LO^HavcxPd18?%-Znizt|sR`Jv|zeE_eNw74Vk9E|<Y(dd(dKltsF+g=K#w{ao9)x<}-YZ4p1f?4gtl!Tc?B(~IJfXJxlzd%1w>V&oT4tArt|3!!m!oK2ZRFczY$mb_z9^35WkC!gJ=q2UvN-fZ57K+h}gId_1Mk=haD5^H?uvxtF$Fv>!KVQrk#_ihm^RIG>HPK&p^$|9|UV1x)25bL8;-hRoLXeb!1YXjZ2Y*-eOZX<F42w<JySqP{eGdE-*^!1f5J6%4AacqZ_#f!7J|HeNszAh6>hI=_*r2s?I(c;C>K^GVTH2VEF?hQG}%V^tb$&b8k=2BL{Q!(KV%&V!&@b6_JsTV0;0HcQBg3`J;H6aZ&s{^@osG+cBHmf~hzIwhQ$Ej&(XvKi0h=nT%wS#Zmx<3lof0sGzD1rW960Tu)@*OZ_Xip@X?DO4B^<5j1(}rlp=&pRjs$s(NWo<ni!v?NFv!d}Cp{~)Hq}qwv(wk1ihP>?S*`H?^qjjth_-dqMZ5_9vqRa((=Deq7BSnR#82V}xb81Gb#5SfpXqcEWkbkjGBUdfP26)1b=MUaFm(_|(awvvh$1S(TNAB5c)&E@V7XIU)1-{AuEFkYvZ)}e}CMpv|>@RmOp0-S2`DG?BB5_@tzG-$p!)`i%4-&sY=xLBhF>+YAlq(_XLdq|=*NDzs*GVY@)*`?Qz(;G&GxXAov>DMSY;v&}u2&st9x^WuS>$9C3Qnm*m8YyU5{coZLCz4H1j<P;k>ZUJQJtkUat_?n(BrPW0KMGJOVg2nGfnT_Z%6L^172?q`ok@)YT2kYE*2KM7bs<gk!YRIClwIp>XmZ#mq2nOEW`+WK(R0FG7;#kB5c7~adW7^*IFE%gOPMvwD1IRA>K#~SGA7CE~IuC-xaXi%|nnvYuAfT^Udh;%Q1Aetd61HxlbrOzJf;#m{aP$CvbO)(WOhUq>4}U!N6{;|3`UBP_te#3g!nPTu3mFOL#o2v>MObwI9O~p%;UkL`m2?CD8#G!V<9J3K1x{K*q5a3LjI1wSe|SY=U-kI0=>!@VSQg&Qw60tF?*47jR)hfxFNOd3MsXTntx4dpOR#xcRBR&rb<H5kmfM<)PJ#;ic?+|08~hikxP)V!~hqU$iQ3aN&plWTA68FEt&x#E#|>N8^-MWJ>nqhxIC%$hN9IfGwJlH!F;}Br3Boh}aNeo8RSU4e9nDC+<4X93VkVaJd{YwL}&@YXMT>VXJ5HrTR~ma^2-PUzK@dQs~C+nOM-MI9<#jWIJSmC9@IbT6`NLUv69Kn2PEri4MX*Xab{B{Fz`GZy}y9N!T6AU?C-hyZ<rL9O~KmP!%6HUKGE5RRjj1@m?y9CXExS-e{rg0g<gg>zu@PQToDaPAU-BDB|(^vI9vn6SKl0nxO+)ulukc&EJWsW~29iD<0Da#X+CP5YU~GbF|dCGo$a4@4A7G{T=^r_RChVGxjvd@FW-)hKx2GR);@CDoFv+kKNf|1)#Jj({-bVN>syTl4`ZXGXmO)ItQT*xw-Zt+G@~wu<F~|cgod2?Gv)fCXD5My}D=1D#UXdlf&D&)GM4gv0J17>YamuxX>JkoGVz|T8vXT20jcjIIjxR{Cp)O+XId`IK*rzYo^$?X%}ey&rt2(>@-A7I56=m#fQM)^&7-tng^`TkSJ<jfeMU+SG2z^K*Yk>qiBCXKiL2|KGzDIqh<(cFb>7f_7Uy|wUKEpmTQR;jeMc#&^tC>zu32(os>%8JpU$G*SvE<+Tz2LhEE<DB&q8bgqf`nBIY_TrxKl3cG^jAC*&#yUrWdpHXKcBUDc7UcyQR(b*z914r*sR3SGS@-AvFYjJ5ZE!>D#88UVUPjovPqo!8xKN0Yt&yHThavTBW2Eo9nHXqH!N+!+*zk!sMTEkf1ym;X0flv3P=0ay)i;l1Q590V2+ZKWw`nFJGZtCt9^!9am{g%1sZtdI-pa{*?HVxk6O9W4lV$M+_a6g|2~I77)Xl2RR@BcUTzw|`{n*iZ;jZW{y#coX8R?N5Z?BtJ6s7ZQQr!c{rZzktKDy3wJwJl#>{)CJekz5(jnz?vWnOhO255=Nt!+g0M-^9$<oByol2vR-X^E6Hklq>y>huOB8oD$rf8C~Z9GWppCk<SC%B4tUUdz%bbEH==OUdSXanmDy`cj-IP?1k82uEqRCDpb<6`PQX+^Zi$gyP9|xZ5SA(s;8i(Vz;e8tOn;nzQjRqrlt1<7mnsC^<TBogYYe9BoNVcet|NV>_S{D@d?(Z9kW=}1{rp6@L<9Fm;+zYb49wbOZ1P%n-VK7>0N^yC>CF{YM;L*jok=kCekIJKl|=btORX-sJ=aNhSab{=Kx00~<_(>&?-j1ropN$+FhECarXb>?<zTioSjLC#l;HOyE)p0Q(TFWzRzg*g0x9KkcoAC<6~N5MMQCbGY)(e<=*-sCVUf86=Gy31NJGDU+5z!jzgNFMA;){|Ok3I#gzU4P%41YyE2l;=snNJb?e7i$AiB6#843@g+&um})u2}YIrI$^vGQoDNl<0%@smE|C@+}q+@5#LdNpGDN-G1wi-nSlxL!W6scHajNPxA{!-tvDHCybx6L#(n7P)Zl31L@A9$9Ol!a6@olYimrZc3`&&zUR=A!PGu|MGw+tw^6IRKYwi@oWnc!(K0S=@=8!rRF;+&y|T_tsk>IUE8D*2<8~*#ObjIV}C>zCP!U&u<L5r)feDJ=%HkC(gDy1SPog&=y|VIVb%gND4EnQXFpO>5UM&}<DS;O{%0Re)&Jn}s|8;LM7#R#@B?nQpQI$Lq_FeD$CU-pWbpniR#K6md#)0Bjil&`e`W1LdqC2T{!gvW-+Ay@=XtYcK?4fS;~*{UVy;q0N71M}RWK<(EW5Xi0iMkIk77!VI*L6B(9O2!y}U5va=RE}%9Tx!mQgJmWHGO#IF?`ec+qE;7|WRU&}!5nwnr=B+j<ag6&}he{$YrVuZXAOLEs}^?*Wr6uoFVb)HLhAJ(nAr2vrT8Ac&|PZVjR?F4+dxu@!EbyG&S*nJ*2IZqG9}u12v~Z|Y&B@nBhCI?#mN5-3|FBz>bY1o4Kq=-z+=OUt#Zsh=q2H76+Y4_md!D;4c|+A$$Sk(j))gvt438jXpkQ_6xWH)^q{=bx}))2yE=OH{-0x(2#LCjk|u9`F6dgw%Q7vxOAc4tEvRu#b68?F{`qmz=%SV)IGYUwMTBG2(Z~XP-3j6U#7mEz%LP>R;6|py6<^Dpm=eD81z2WmC+7)nUzO9i_fUw02CTe{*5{l7c2sO9oozIm1r?Jp@Q}9=TYX6#I#INo5!yncPDEqgE(z{0bL`jNhLC-8Ix5b$F#=_?>|+%aDClsDNm})NPV$%81(_59Io#qgr*cv#3@M@xiHw@&U#0ppgQtQpO9ZsQ)GzNaLyF?>$(K5QBX<-s}=eIn8l_719MY&L`tNI5SWJ4DnG9Px!B60MlfMk~N5H>&jUy#gg4|-)?!@9U>o31Y-HvDnf?d?VTgUAnniFBY$<GAUL7-w%_3Tn7$I|%d)$GY)m0_z;C0ShOZ$ze1&OM+IG+)4n9dvI&^N|)12)22@_SVylEViQ<(X^4<29)WY@XTS#(2Wr^3v!^apGsl=n%T;rcf)dsjatN>5MPo+F7Dfxu(b3D>iRHLygP)5T?+GKNrU3I+|=BS_BRu9QFt;r9Q#eKPh~H5`8!{EtZ?_2wTt=72OiBOsa?!a?Ne4NmehlmcGkImY8KRTNmsOP>bOs8o9A{Nt9B?AiJkW*I8^S4g;+V~lt*FiFtLpF<)NTgXIcV>%$u0V3;ci6ip1ub0^aZ7t{w`f5yl8UO@d*VtX|A&%CcAd#nHuA?~MusnJQghVLB7y<EF0mR2Nx9qD#*oj1RK>L4;H$O=>6dTm{x9g$nOZf=I5@{@pm43F%8Nm1#Dup(muiH9+HUdd@+H&}?wza@<5QpH|fy+^b*4=!RW|A&(+<6qM_vC!;vIv}~912kZ>Mppa44*}%-k%#@TOuQs@h07#Q8n>+snM$iGf2fp85U7|Q$T6}gfjn?gDMTm$ZZ<N)0rZ8`lV2-fL)850j#nJ7YED`h!4bUGd721!9M{YX@eae3s5RB4C<W))emGQaXvhwLZ*5zgUZYW*av0>uF)_k5_HK8!+m&Q0377Oqu}GM{$;vqjtOUW1-b%_>0Jc1;+tTQSaAM+a3v*HyHe*6ymZU|)H%6QmcJB$rQh^`Fd)VyVylVV9Azgw0oM|E@_!hoJ&8W925x5{RuBwz-<Ulz>!v$`MxKfjpXCM+e^~~j<cZdv%OnmOxL-Uhg*$Y&`<2j|RdC?L2S-)(qLv?$JZDY4X8?SC^0ny-^fyQ*;REY~*#>B1nfx8<<&q(T;LKS3S8GdM1V2eTKw|gr-S)|jxdiN#Up5i@3JsS)RQ&==mM0ujmsRLybF&TNiggN*nx9Rer0(Oa!c$@s7Axu9N+LS<Kk~maM>*<*ZM8#~;S{6Z>_Y==ll@X;ry;Yq3B1rnaYqvod?%wMW2!t#Uj?^icz)OIsyCWs7g><$3I_xPHW2cbsYi5-?^LIE25g~m9K5;j5U{7+b}$lPqv4&nnm+7S%A^7UMCI8`XN2a+{I>fu6<0W9IF^&8JI{=biw$IBqyaBJ#Ff2<w`X}BST7N@(-Z5?Ad4FcB<aIe=}>f$oU~qSla=3KYLjb#9@XhbF4;>Ir0TFMHTEF!g{J_Jupt_aWwD~5n#jIum$YoKfT+O$q_!y~7wkQm8z3!mi%5d!Zm3-VT!hxh4)jz%lDnCDxD!X-gAS&>wC}BKP(d}=-l*_G$4gDkK9CSoT1xRJOba_9H01WWkX&I7zES9+Ub)o>hMQeVp+#fOXW2=(FRfcLytc=UhP;I59El7=QifsiwgF}LP`6@DWK>VX6rUs4z?Jg=;E{JiNtQ;K7YLbq?wTWjUYTZ~NLZi9OK@a289%1|0F16qseLcO$`=KUs+4x^oG<Tb`uF|mhajSXtA2@B!$?Zw_%E~msR<gQy^R}O;N<jtNE#)1fmXD}_o+V-l0qf3&x*@qSHZeQ8r+{EGqaf9uV#pk2Z`Ol(15yP#Sx5q2uU$-D{UpWUaD-8mA+}cp{PxP`^9C-5{nyP#DNqqK6C<C6d=kcauD5N4h2ck>t}|oU6wjZbpw*x)dLQJ&$;0h%6D1Q^_II?za+Zs#_C8mah5hf5Fd2}h{8e082<Kv<5;xmVjM=DL_q8g9zz(j*71}R^7Ghw4~qfZTioithTzF?cBa10QM`Fc3W8uvY(PxIr(K%cdSV!J^JRHu7vJTj`>`R9u@JQbTD*DmSREy-4mGY;I}jV!rufQ5#*ZNyja)ZntBrzs2$M|kmomE0e**6`(a9c+tpU{Obxl`6yis$<FA_Qr4d4TaatqwL&mMvl6tT?@pK+YoXEy2|=JGZCsMpo&PJ}W?4Auf|gMg`Ut$JoeskcSpyLu02Wh;L8R!>oEXr$e7RLBOZ5!D1kR$vuMu!h@RN-<<5!aB*L!+InNGH)F11N?SteN<`M=O%l^<Mptdnm|V(v)UH!IOZ{R<&&SXgRkD&eEiq|*wPtDN4;R)M&PQcvn+Ix7=NzZ5ZQstgrLQ_XJgeIvcrzA)5XyBEYt2Y#fvG4XtMzWbpWUUad*g6Krtf7>m+0>u}j#_@j19?-DX}7QIiLDlG*{CjzwLd?B!m-Cxdu}1x<q``(O0hIw-_71REQhJW*N5vQ{lTvVN5@L8q8DiJr=$ZyFCH>+oTtg&OiyeoIaSf4r3XvYOLIf;o-bMR0I92`MYL@L267;Rs$94^tF)fNob5wFGcK+jP`SJE;3lSMyr)9zPr#%*As&_k`GG7Ru98(!3Mjty14FOWtI8dlu<z2v%U=U_Cn?YAgmqzr5j^{L0LR4|=@98H+mU`G$Wo+D|rn4M#pdS3LSR6DWm4<t0>qZB1fMHAO=A9O=I{0zW3CzVX`?f5Dc~l=F=)nJ^aKG?%{hv4KSh9ojXhkFS<R3{)HL&Z!&U-3Mn`*$%a8<POn?Q$Y6~OdzHbI%dXmL;@FIm<IMxdgWo|2qlSE{A@7NyBYueu_Jo|@rzCZVYd+1E}}qImX~Ro#v_jGQy_qUjKW?b$JuXfG7D}>dK=oHgKkiAa^vo^ly8(Oct>qC*FSa&#LXTcmz1nk9yeACe>o==NO#$dVg#$7*y8H-iy?4Afytb7WLfnhu~#5f4U|DB<-wi`XMx(uyW!pXRIs?4aaav0iJiiD<8)DUbw6uuBD#?sNsnGcwRmHMln_F+gR#<QWP1UH&)Po}6)mb&oNA){{jwi<2`6Ig_6m1}c7u-uTCj=}^SoZANoaEz&;5YN725!f+)U7;X4PbqioIthk-m=7b#JNW9v|9TxuPfAnF$TMRj_UG71y#t1e8&3gWfH-V+Pb&d$p8pN5R31@%E%P6m92{D2zcBoqe?X_eSS?9DFxAos3B3i5-X(lN6!$Ou(~|j!}Zyb`;;~d=3_7LfsU0NAH-%@s7*&+ouf?owP(!1Zh|Yk597S2-g5M-YuZ#?;p>qRITs#9K%r!Rm^EuD}ABb^_90Bbr%{%cYx$<%BFA{9n_7^;k_u}xIP%|*d(r<z^&+UJ=4%tzykf_v2?LHYe95@2@MBBIfD}e^3Mt*;}pX2F}!C)#sN?pUWZK;KS2C1;*$o3?p<eD@v%aJ0-@{xi##E;ivk$>Qfa9LCr+x^-w(bLLwtCr*$D2{5yt>fW77m~pRaelcWSjM8PiW>4C-{aPQ*C+T6fV5;=eS54L0=t)!nn@ez=V}eiLVakI&s{9Ki4e;9Sqm9=Y6oau2GrTQ4rSaE8v5#x1Drv)b5`7YfiA+9aJ+=m_&Q!gi4yC_217jmwpZ&mfQ{depHCuG3fO{ntTqUm#t$8Gk>h<w)729X0gg(BrW__}v$>_Rl7VPew{F1gIhrhHS1enLh3lN|k}UjV*EcbLfOOXH+To=3nwJxi#?k%}kGtgLvH4#?YztMr~*ZIK2RbOPaGrLTq;rY&x<`237{hNdr1g%Sf|DA4tv*itIB>&tel%tOh+i11{<cP=|roJEGBMA!Q~r1l-1)QG~-|04Z;lsD_(({+%7ZN?#5bjGVAaL#PvLA}lz)RjKCu1PF&8)0%$x%cB#-9#4qYL(*#Hu{KrX<Wn?t<ZL2ykRtdXBAc6wiX`ZcJrad+k2!<FqXnx~-{#AcEXzkdW+8&#+;BgINJ=Ii$d!%zAfs`AaWfd%kO1lwZiu3MSj3MCBrlU0UU8$0d0XBT+Gs|65W>Z0x)gYF=^?(ewQ~*>il^{KLM~eh!%bWYv){~~^u1?1+O<xnjHFzDzJ_v(lLuiYya8kMehf=+h$_!rvNERP;y)3U@-=WbRXMdAopv70mR`G7tMY%;IbIpPj{^2A;x#NsAalQF%GlM_d6r9+d?q!v7CMK9gt7J|Vux<43KF0Kyp>Q@05Q9f-o*4aAl6cSyu}`{jE0%*nPP_LfObU~E_Fe#A{MO5cOk9@NALi7rfIQq{EN&qWk%+jl0pG@ymtr2jgcOu5$FhLw8YdDj?1!8md6lu8SU2!H{rge1~|H;{_U^Q_j5V<pefpkO7X-XhjjjU2Fxxo$N0LmPACR*aA+OW@9S)$PKgF_t?=NG+1f7;NNoh`26Ool>`Fm~Q%O2*xa^_kr4|Hbx8o-<(g7hjY=$Fa!g-bNs;<hv4)0DfLp~z7DxPZ3m;-^ZF-5;<bk!e4l9tBq%_e|IPMvQ_MTre~O9ORycTmK(-$j~s6|OT~m1nsGa67FDFE66{>iils7}bh_dBEw@Bft$WerA0A;cq@xq{8E`B=yCpFXx?VOGl7_{ZAQ#ex`~^M5kqk19mND@FR;tt|S<0RZVD0=p154-@8eZK%iuj#y_{0IuonfflWO7yYdb)RFr@R6f_!Nv|JOkJDAvLd8=Zp7BCrQ`A8`{daUD8CoxosO(+L5lFMe4GRfgvV(E0R(Jhyi7e85&r7>pByjUE?q$3JAOPyNsqg+({6bu{<z+Cy!eEBx=KN^dws-30B3*h;WnclGvF75T?cat8;1=1%#)X_dFnlP8^*Mh4qbWvr}xk#?%Jc%MhY{CM5;hWsr#2<dycAC&?d_f2-r0Au+1~lq)qS?i^l3qb+BJDaRYwf?HB;}UM=ub(<oZ%=Gyc$~KE~pgS9H(nRy9L|@qn>b|67l~z{7Bu>$~D32?ZRms#1Sh@Utr8nni)dDhU8~G{d?V1R98duk1xT6{l%_+d&_1uhVA!~<TUeq1VTZVkE#()EMPm;(lx?7vSeWla91z{fY*I)0De%h7m`d$xMj$c>!E+~LnO>A-)<@YJHOq!y1Mz4l9*S@RRk}zbxB%R-|{$JuG7qo$~&|)_B|qS!}^R0`q(4V!bg2EH1;jv^qh4o9|*SC?9!}y17Cmm0}1w8%VWoSY-8-UAf7SWS+kghDN^<^{i4A+GoJP@jKs2eS&TUYEc21RQpbCsy8H{4S1t$}imL%T^Hu+MG=97wIFLN4f^JGtOy?@(6v(sQ_nQv1=Pl@t*pVJ%6rTdjRrD2i8F?E+VpdyQUE1$prD4fQWByua6A2$lj9;6nl>l_;{mOQI1ba&16kITSP*ff|fLGDUUOZg?bc^1-pn(O_LyO8IZ)qzqQmOAg(j6sAYYmHch!v&n&CaW!wn%y=WF3Wv$S^n9ZD<RGeqohWxeI>?ysY7y?h6%VyHbcGQ&V1pw3hW;Oq-V1i%gZ`wD18YWM40sEiQJGX@BK0)84+4r3w7_M_k=CdR@k}+h6waKlYuPHf~zezFEtr{rFO0)7l>(K%3*pHdPR6<%q+Pp~Sl&L2WC4HXQLMrh}zRYg*mQhFI;DZ)XxWQ2o)pK%VAgj{5~w7yZT^QUk$?oEO=XMUSY~pI*D!U6k9nqwu76TIvxEv_-G)m1_G0UOGGv@&d^*1HuA&JEYNke7w1HZ9fKS`9tfVzHt6vmw3tbf(CT^cS5v4gaJD%`@HYHrup)-XEkHTwX2w2E^Q&@PjGa|!t`;%DhVZ^*wM7tJj%Oulwp~$auJ@*O<=Lmj_YWqo)-ffMZ{yQHmN&3CNAK~Wh$|mbx@&#M(cau!^LYGLwvKJkwQvB)qS)?E}D}tsBbZy(N+42o)S;sM_)>^$T}>|Qe|CMc@h{R{?n9Xy&m*xL+K7{r(lgzUz)I#5k%ct{XFQn21Ko4F04d{hi6xx+H{$E&AHQXQ%jqiqMTqupF|o>dsVgA3&|nnlqZ9wUi&?dhc|7Pxe>*?fLxDf1q*5=6Mi)M#(hYS!N7jeKceqSaU1PRvuVP+j&4FZMzAQTLFDFf>lnOk$zeoED{DQ{Q(!kHXF5_^xg(yBp+dwkrD{=!^I!HQF+&`7kmv|Ktf!Uk{Fl!O!>xOoQxMBBQcf#WfCbU_LeZ&bs8PM-tiCG-aHINT(<=1(3%aIvHEJKM_^OZuzUIq5@}3Q-%xS5&tt!fxRplZB_Q)g2RPD#q*+-_C9@D&%>2{V(d-s;}OKctR8j+**wYS5<qTVD-Mzoq&cX2~PVNY~%U=Dxb>S$6;A;fg5?`r2+(DS-dsNAbuEf~u#CB+^Ed(#{hVvdWN!4~5AO2n(ZL>A|nZYlD`YnB4%7U73FH#;K*K0s0xs`jo&K>0z1k}DX3@i^{?Sun9BvS8w3X{3M;>7x2UB<JM2C^@u-M5Qbh9%K1;747ZtXl0uKjfRX|!GLl)G~>L(Y{=Q!9|Z;Tyx=wp3A|~@xv8e9N?wfPcf9#FP1!)!Jm{+hD`>ys5*K9}<DU6&lc$l{+EL_U=ne740x^9UPDw2|ActpkNKGkMhP@+CCJm8zXk(Hg7~X1?NIaQc-Q~_zUN`Cmxt*--31{~a6sm<dj8mwk+8<8*6Q8+BahR`y6N6l^Z<z8G9~|*q2vl}7oxb76%UDjLtj~FmM(-FOBR+3~4uKVbZ9w=ZlJffdxxux1E5PY@Vkz>)zp<;H!5fiQ1FNsO$%;p;3@y$TyWu;b>W#pn_<Aq1{D_V3h@%9khXV&a$&Tb+PgTkKpcE<a8n1EF6!&ovhdDH8yWXL6{PHxb5=Zz2_FG_Jk^GrFvD+d9;cj0%K@T0@Us-b~)AkuvPSqBBo&lGN`Jm9LSPpJXStnNmOr9jlyjAKA!Ac&u?(tqzNb(OBj>-N|KZ-r}ht_3eSj<4r31$zAGRBMwzp=6ODy5`-|Jd}q$Ck8jYGKNuf5_zQYC#ZTvnuTCVsOn1BG2(dJWclnaqEi%=(}!=i>b>joxM_IvNu;>vP83o*H42Zh6Y^LIlE)?1bfmhW<RRwtYgS@sLU(batc!g1|+<pjOSkAlI19%^;-%C^JP?za-Xb|&0m1?_+M9@$%#HHq{eECOoq}xuNa|TXSKd)IGR4u#L@|A!fm5+%|JcZxQTNEi5vK9kXF~_Cco_RATq-{6#0w!Q<^viQ!1>n(=FE$d84j~lo)8sr_@j}ac=EpjD67uMa9lqx7QxT94?GdM`Hf;n{DK?eZRc)X-!L_ecm4PDFK>o<P{)<1PH6Qs!l|Hq1|rVd0;3*50rtK0d`Am(k1W(waplJnro5r;<TfCkX9i7H9InW{G!4srau7TTrHzeQLLS&y~2E0(0qEG_iej{&l<aL`M}*XKBa87hK?QIg5th}U@CAF#P(Ct9>rupmG&xKhGIg%^69mVQ{}+8G%LuE@O?E&VxE8Rna=9~B0;u-+a$%%4=|T`2YOsn<`w$mbsVIfl$p&`Q_={kLuT1@o4tlRG|FaD*a~w>p993cWwJtB+vW946D`4t0!W7D$f&QwIOrW4<E9K6bBnScc1C?v&)wWVV`GcP0Z|K$ouJW&)1i7^`m8!?2X*!$XZ2w`sxs$=L4)*|3NsCzX5(EM76*uZMpKcdQYXquprPyJkhU{s(w^l=@D&)P*cd0u=4bkdoCWfAg5ddkadE6+|9BDsm#zfACVSIH>(Qw+UIn%5tcO4{ZZf6Y{`=)*2qI&Q9Z7keVxv~CJ&{`yp-h4lPJ6uH%6HgQ;0>;u0mV%=&$4-9T(0Xxs>Q7jxWWu?h2i+^%C^bd!5_L+1CUbhVsDjVHfKuU$rdh>eS+f_OjBX56V5f`&Z7@lRIsne0rR?2h2+sacqs8s2tY7p>gXy+w&;yS&6`(WN~~{B+1khR*6W>Ns(Y|BckG-wW9{twmMECLmzI^#`z^Uc1r1!Y#Pd8zik=()eZo^9tpDgT$Spd1@05lHLkWE{Id<xV{32L|ez8=}O>R3qKt`fk_gir{5uJbV>dyWsQN@>@r}xXbXHCl=ithzcujknmu7n<4%C`*9vv@hPXHyz{_%x%_T(U*o?ou*Xfov6dLi0cgr2%2UKcMTlI}ywr1X}jgEJff>rl<ojkafu*$A;n~?>7d7H05{c2(+;<Q^8!~gBGY+Kt--AIx!ofk~ssd?a2F)QpzM{O0s)r+pp$k8D^L{GdKjs0=fdJ0yD&$)GVg?+CgJSAag^e<zV<!wzD1m0PRO97p(%G4xv!U!=<1C3OYkN#8b@*78GTmS2d?Ou{o(KHi68liuha_Tv%LeM~KCoolAAOTr}p?Y$hlcJP44H@$j)=pp+$kdRiWPXLz<`)L%1vNHY7GqX~j_CVj_Oq>{9%SU~2iKv`&XU?CL>5<I9ZfTqZV5%GAa0kp?M!D34AAYvyK3J()}HpW_Y>Db+nIroAg=>uv`n9SMGF(-@$ZlH`nCgtHZ_z%)?z`rdH!uh0SGr+ct0wE?9@Ev)7zX;pDISX`b7;q67-~kHw?##*Q0x%}v0*^4Ye+yU!Y@oee@PQY=0X`U&_r4(GS^*qzt;9qj@e-zZ01PnuL~Vs9Og@pFOOzgn00c$u2;48V7YgL`O(a1_9kK%rm~givco26(Ab{z@Wa_|Dltj&4XQ6eR>URqOiwqwN@w(!ft5hbB^1BqkN~=7)3FW~(R47qGL>D1YK+*6g5D*hbX_M^VsAW>FONiltA7J(zj8F1A=5~oe|DFycL;$^${+?yW{<L-sUH4;dtu^Q@ppA?j!EaJR?)CQ3<F|ivwveF_C1i&0-0k{B+4#M)d`-G+2w~=c^6cLK^X}(bM}CjtY_Xk#uF2^UesumfVM{09apd>@TI>1HUAxz0$LZW_&AHZK>~0XU<krz8Kfn0S++w$-E$!Ohd+Cw8J#QD?Ic#qCnE5@t;QlenZ{9G%_-$X5@%?j#5pvvE<Xd3uh_D;7%m3IuO82te#g{TV?q}zZ(!Izn<x-aR`o#w$#zVG>k!TsJ0GJ7IKr<H@dx5{ysBE8Pzp6-VvVkAA8Pn2ssne^{(K_Zc1j|U1YQxZYKJ~3>lHhPST2-?_!la8Grim@?jmBy<7^bu<u@!VL7cfYj4vna~TyO#q9`=C)iU}Yv$RtLuG31eJ3|-@Q&f{wdn`Q(be}l5Wy%!y9GCurn8KFOK2x0$olz{LbUBVY3cXZkR;&U0<V`~t)`)|+Rv$q%9%jS^X|7+RYOXxgGcNgJHe$F{c=%9q&+;c43y$9P{KaA3KY}i1T>9W}j(FzzlVH56EHYX6Mqgck78x<_D&eXs<n8Z_qV<`?KmZAa?AxTi$kWyk1LNjDSf>6ey2@Zb{4Z^*H8)pQb9gP0K*Z^ge4|WmZhz%UPphzgh%T=3jWxn})S~*6ua14wc!PXA><IDB-+NEpH5%adNU&BBumGu?06joK!pOQ*vWNtPvyBjAG4l;@e`(OeID?vm?!JGT${<^tY-*4^?B7jI}Krz}~ilV5cKqe;nWG8HU*i@a}sWYS(oRHbAnY1&43K*Cnlr)k%r8(!W1#Rb!VOoJQU1~z#t(l>?=-z?5E!feq%<U3Mf;!(Aq0#wYlaKB~vuQPvG$D!mG`8O~zL)CFH3<%_Tu*?aoXcy~!m3H5e{$zJJ^T@lWo@3>T(3l{$KmUiH|U;|Yt0vCi!kw>C7ME(C<HYkkw|x9_hX^%53;#A1U5=apF6icE#DNcIf{y+0kzWfDDb$Tj$&IW%qDViaUp3upj)qqer;T99JxWsGV@0;r7*inQ6NCT#6#wuB4vB{3gzW%FsnRFD3l1n5ESVYZ_Twk2OnMr**&<-yUBK*m@>L)EM#a8Z_+Y~%)Zio+vK%twVewEr4doZet;w^T^)6aRuhh7jOVN}h(0n@)l`rPG9@5TP>d>AfXvZmWLRj1e^#Yw&QS<RhJ{{OTxd*WWK;~M1S~`X$$T{9rGp0t6AmV*s#Iz0NP5{&f%t7lqJX0&kRo+fDGb}y>`FTVg*bT33uVzcdHPo-ekMuXvkccg!_Ko3t&}&mNM;{QkY*&}c(-~nT4`sq7PTyAGv8ji399Bt+obQTg_vcDIvA{Ny&9W47+l>}P_L9%y3O;3iqOHZ(&~oxwd*ip(Oq|sRUoB6lQvKVW^HVhzBM!ZK5}e{trXHb!Qrs7&%`Diqjo#yYZ8`qSRf)GB<6Z1j)-GsE|bjC3p5>E#$_T=#cTkLLPo1`VTaaIt#->8_t;;^IrK5Po1VIPTnr5ACth~D5y`wj5sSQTaESOzRM*$?c$Vg8LJCc6@r7QMr5`2IBit2yVM!HKYy}xAL>iAmm*Jo&4`_9pg$9NCs#*+b$O2S}E|**%m<1OG24+qS1`h8e`P!&!(dW`!n#|O7*W@fo(&sFGEovn9(*ycT6|H(-vajdOqvb7|U&o%Gi_geqxUFx^L8grOO_6gSuKg+Hm+p%F>}C`4nKQ#?cBqQ1Po%mu`-xm08O_IGi|;vTRzIk0$|jX{#+-<F^fw~|!gxVLqN3t43K9iGD?{+-o}%xgGpk?vniVVO7naRk5G<1zQfO=PpLbj;->*Gm=VVmWxAo%+XV85aE_C1eE=up3f4d@{#b9oobQ}%_^W5IB<G<N~ac)_{ME$j&IDecI<C%;@7rVXmw(+&)Mvw0#>}5B%ua#(MyRyn{mER8+14A~3a|?YfS17hmts&{d{MkH*;}QM8G)uoth}P;-YGBmYGb*^&5FIBB{Xwi9TgXt2Mx&Xss`V$XYx48?Fh{KE(9NOv(4QEWN~^6Rm~wb$$K*`U_aRn6s<eYMX*4g>oJ;02lV2`Tqnn|fIQG6U;?6@nhzHFgzlD)}l&_leDOEly-a1*DU=eZwn4?gLBOR~1evthqC$h;>L<AYFQoA<f5NZg8R&{whmJEjfP6ums5e|zbdT}^tc*7bX7J#V{ra4L4R{<Q{oU{U6tti&%m+gyt)3g(KyeuEP>6xCTVw9mv1t5V8NHC0JG|-LVu+#PB!St_UmZC7TlY#AEz^DbnGJb2}!6yT9X^hpSZAABSxk8e}Q(L(a#whn&bQ|BC*rX9Qb}6Si7^tN_`olaDnbKszWC3PjUh}fk0uT_+9PLJB!N?=l3{*z!rKD~v7oNnVNhGqWn<~ODn}gEy*i`Jg=?oFZHuCD-E{(CuCY!P9QiEO+*HSgjU9CVdU?~E`oM6;O<24HxEQ?_vo*RwV(KfBi)lp%10#iw<t0SU|#JU5qj>jBL5A|GdBb%1a1RJbpPa0}z0);j`Os<H2m?%hy@Ch;xm;_q+=uLb`!%a@5xd(*=7M4zw*W4YRd$dBKBobYNr5`a5hf`r3&lKrgI7V7o=9D(7YO|p<vq4nRvEf{k^Rak|??*;g8?4Q|t`$vFv5KXjAS|Q6G7P(LI3~vf*tFURF}IOAWA?S1n2-pIG^<EO0!2|AtYo=-0#m8H8mbAYzqPr0Cjk>-M#^q+GOnt%#Do5li`{$f5mD$=GP2YY=_{gvq)*>f%MT;lQ+&(idn%9T<$o);_!#Qz2@z&t111S!XbgJRvB$nV@*f+kUL@wogI{HPS-KnI#`@nktYz<CA}(4{1Y}k7V>d!Vpy*oSkqHaW(6(bL%m!v-hA^wwRwkj>262~)i0#j6O^(Hnl4Fur8tsODr=`*%?Z_as4NCdBwgbqvhh%o&j?i2Dhp(Gtoo0tx+D9OMP~vTi^U^U6yLMHb!|bWs3>g4mkzoX~p=Bxg=O?ZGIW^SXgwc^PkY>gX8_{yA&#TI<X=98#dT(pLxdvy4S@9nOkp!+&s1%u6r4axC004tP02mxJk_g1na4;5TaU>`o6aq+-$;|``!*!@ML{$*XIEE2P5O4qp2r$qj0QOrLIv5q9nT%fOb^gg!+$P_7&pp7<gua-t0n^*UFeT(LV7|l%<tih2qz8=U&E||61Cpg4KMg$|+KslLomGQzaSQ6_^yLiBKeR~K(NEhZO=n33dpHtiPyt|x!QvD)P*_-`od^xntA7h%ZXuoc8Zd-r^}#v>-2#(aheR>pP#fw6_C6#Cc)}sl_34P<p@R9cbe{>!9`zvHi)rhw;Zt}6{1qS^77$bCUmPU4`+q?1ZSU+23_JjcKfq6f`0zKYE?(#!B5`=6SHpo>lMUZG#3%v$W*ZB`UFqP=^KSPgn8eFW-im}nC;YP(Kru(64OYE!gXLC;t=m1L<N3hm99%6ncC{P`>y?K4p+BzL-WIW7+lQzLc+?gs6>;h=6d&e29^#~Wmezo89iXFFVXJs!5P+dh!Z&(PzX@xa^OxTKA&e~{gS_VCX(DvTO$MDs_5WfLB6vt^zJoT^tvj0esY>B0MNBSPP+4G+GJ_BNIHmQ=|KV^rD^;c2J-~b4YTi>|v35d{D}Wg&<lEZ{ygj<-Ti4QVv?8$Behc)HQSWw%EY7;!qAUJZ#N|sQ#D{avCV1X^jcLw&ny}saKf*UVqyE#b%P|0s&%MAqfuW)2F4t0gOY98={H6DYfi<7MXi$hfuXFZ4*iz;~kj+vV7{i?YcsEvLCXA*sC{V&l$&_k2nU_-FgcSPDplMBvz&d$hQfVmQZrWn`Aw_qv);V)tgx=?Z<<-RU>qy2Sj&4Bu1rd#pjR&%N9$@gIANkFN-{W3fUJEZ6ujwW>&X@-uo`=lRYrk7nvUl%5C$K?ql&;OKMO~9QRLgCc!TS*2TGvEpIK~h9i`4%b!$W~mXj$td82DU8Ko~Utr?0KjGr^Nj`M|iQ*B686K2PSF=5N$Rguo4+kpU=SX@Z(&QT&;@Uq8_l!CO*GT9}npe`WL%$=y7UPiHw)LpPL2$hcs`$mUfdx-)no*m{c3Kg<MV?hz9@i9SIPK5-$b%3R~(?&RAKRe6F^Y>`pTDT|<&e(GZlohy)5Vfx+Ss8wUd@@lGn0e{*(WC+$9Ft2NucqI~0j=(?O8CT}nH<uFzT9yV%Gz_$|^2*exBy~cwva@xzS46VXK)Q<<@jbER1@dp_Eh(hl3v1`vR897iA~UqBJK7bKN1izvLm4H|kru>0T7!j+-l^Mi53Z7h)Dh4R{a+6Q>_wv-*(-$g^~%lir%uwvt|dqCC&Z(!9k0h~SwHI1r`TcUl7SWW&<c57>Y`x2JQlhHs_UIrgEn||0Vjnky^>|vSlC2%g6?v7>=`9s5q&2G9HE}-bf-=)N#_W#3s!a($hXYemxF<5p-~Et0;;-Iv{xZ&E15V^EQ32c3{=>;3dS?F2?&PY1V#0+RMbqj-1IlY2#2ugo@>I@p35KwKwW|P^<-PHx=nVtX{CMQ=IyMtbpgys@(Gx#ja)dtH7I9tdkeu0`*jq66}&oC&DhE1KE6={+4Hd0lXF=^y4~oGllV3^X3r^Ei@VU;wqXm33>SZ?U~wc=>C66DA{~g*x++eqn?{-=i$ho>O@Q%<=3(#-)!q<$2ST&iqrL7TGXyk^*XEoWzP#O(xr{v?u!7KkfRWBn&?Ad>sU#4lW5<ibl%b8hR<v1UPk|uY@6Oxvsh<*><$CiRB$33)S}8z`4wUpj9x`~r-*~}NUB!h!&c8BV7DO)?$HwLH#Uzmpu<SA}xtd)#_;tkPhi4MFhOppqo9<{fslYls&Xs3#RjxPH3S$)L6_wCD>XR#LH@F2XSrUm%0~SqD43l$d;>u^yqgX>qF^bkV!-x5T9h7IBP+Y{%g69eY3AuEE%jV*a6Qhp3=E_!K(<vphaPuwfuD^6hd66W$&Dy%jw{r&&m2;0}L;b?VONVofbI&zx=Fw8pC|O6lwC1XX$8)hBhT-P^@rX)6<`M@gg?zumW8-BY!?1&)TOn#R6l)&H&9#9JGi;zcbi@Tr!^BGqbmHZeqWx!2%f^9m{1NO^xn1`y{n_zLl%a=X<@Udh8Pu)HE6RY#uG%_6P?{R|)CETHbcRG(8y9AE9|W4PX#n}Ee892v#gV3qaK`K7GgUyn{iOqEUEkf9I+`Gg%M5db*T$HUSMb5}B|}~M@p$OGa|dw2I7s#t<>&;;o?DVX!q53BVydWKCKpc`UeAnw2QRS&Z{@0D*_Yt0@<zFRkMR(`P>f*T!!)iKX4mT@gksd~m>{{JCj%O_`ROl%VR0ZNFN2HUa}xPv%to1ynQ$^Gl_MicviayBXTYVx{R1QGf)XY(^m=fP2OJ|+tAB~27m!@(7L_b9h6Jgx&A9G7FPVP^4)~Ar5)Xbp5juwpW$dl(IL};<PDNQO7-11oYRT$GQXro=$GgjefBs)?XF94X?*9n8R7{0V{z^Eml5ua45Xn{AdFn|!fx0*#a74IS0B6%<sp}dK*vbHuMB4jUTrAYPWN&DowQzg$DVGwX55Sc`V&fo*dyYzG6AM*7+v~<OxmAz|!(WhWvC(sI1tw=`B)z#J=Rdw;YfqRDE)x@4TSA{+$i>q@7E|4oMOcJwHdfv#W_&>Do4)RTAa7)ZgO^d8lXd6<nQ>a0D?7O2a0XNjg^D<xH&oQAUa4<#3bGBs7bj7`nNj-dZ-E}qaTp&8c`kUQU^+$e|Mkzycm!*-RH!RCw*dD*8|yn&GR{`&#Y|Dlg-=}IWRoaOFH>ifGr14^1vf>c+{U<zH$uLUT^Z;jpjA+2PGE*cu>l#%k623R9!}(^WNh~cHH%+G8llkWYN#^OXxeDYD`jhF7LN*<kmKvj#5%+NKEs*qL%Xu+_+qke@!ZV1x`Ro7@it5B%RE;50T%18f5?xfM(Im%wd|J>8cq=TF_1{UV$6NWPe|<V9tny3IRBTkg&4ds3thl_Q~^X%qxp~2&-IrRhQ^{Yo~Kf&d0x)W_|VT1#iWrP=UQ_~5@-~;aF{-F0JmZxRSq_YNlELXq2`9B%AtayW^zqe?2VlDlwH2r7x4tQCOD00AcxrtNCh2ZWpd|YrIlzUVq^ulWvRH}$JcJtIAbuaBRB%KrBE_UJwc@}n+%TD&8u<uaI3UCzP7C(tOyl{AAwjs0%`D7N(V=&;#p;9)7ewyDUE19iQ*x|VcJ*`t`|kV`=|A)??ukbX|&7a63l&2O$xk^^XV{r0a{MLZ~$?Y{dR8v*<g>dAzB%FcsCn{vHD~h5d#NlYx0VO&wI|-4A$RrhdSxkNIqg*gMl~83F^DU3au|0quySxYG8unOlTNY)f|+_Th{;|6irt?=h>R+hDj?$b{Q)X6L2%bTEch!yTQZ?`(OjjKU0YnZF@PN5e`YIJIxX{pr^W2Avym{8_UX?-p_t7Bn}n&%#p^~#mt8L>NEYpZxtWxYRT_5N3Xk-wFe$we;J&>yr8|(%If+$)aoN?H)a$VV`X1LnfAKOU=uNn>?>U!aC{+L()&vZK{GKw34_+W8q>P`9q!dhVHBL=%A<@p_g?^=geD1X%?RRW_(=B|=%Lv){MVbU6S;nkEiDHoSxcJFZ4xM!t%%BgeOAsbO3!#mK#!e{B$pvW9LKlr3)1YpSgt4>jAXy!VI#oI;*QGGa_BuijMSfwjI~tREKqV}?j(xqc3ENK?-UrfPr}W32iH<=ZbSUFGfblZV0S*ydd5nFw5LFo!k#^xpyGcn2Pm%HDe48Fvl@F_+nV%q!jlmf30rR;a`*VX=A$|@N6jMt!b?dDaKD>d^JPysqt+BU=!8(2uyXHTs^W*PUa&U})HZ@Xwc5Dx!s}fT?5-8Oe|hE38PzMARD>krk&#|H!ckYvux6fx!r`4`!q;QSXvxm7R>Fjp1K+nMC}st&u0d(@VbHwQ`LuLdLWN0o=MGHj3OljDg3<cGS8hSt(2ccLsGDR*cVMNBvNG|uMBzhu@1s<LYonLndPhZk&sjC1q$zB^E5k{6_%Q{(4A$d6#l<ICP=u27Wz*Y%)&lX@N8nL^n#k?L_?>9)o^AM10|6$$evw(=HLpn+simPXJ2^F>aBGUxuAni6_#DPHm|pTiK_;Fm2(b$_JdCe89ZcJ`ep<Pl0_14a+gd!w=pjtSAlZ7flL6>{1hr}}qsN~?+Q>zEigirLn5@eMp-SuaaF&qmAPHnL-QAJ1WzA{jesfn;6ovNxE>suK$~xXHgTgs3O%FPAm-#9cGXoQzIcWT(wczAMgT|Rgy_n7QzxTHBGXY93V>m@7a)Y2lzJPHUR!{}Eq5pFFrD;bpfvAocDNey0eZZ&OzT7$8IcX~sw8lnHVHF{#U4dT|-Q14AM~&~g1uH!Be{~aPj~PkKWDz9uNbvH`>r~3;3eAyz@FXxe;su4L2EgVJRQ~x%!}tQi+_cp3ts&-0S3a+U=pTWVhl17Znt$lI<@b=|!4M2NZ&OncDUJMo%T~BWMxepYwpT=kGnl2T3rV10wB}s3?Nf4>^b>X+mkyw2R49l^R$V}$`S3sFTTx{~P;zA-1ikmJp59vv&egjQL~QGa%1^dy#i7bH8-aPb4AqjsR+-yH$~(IY2M`8ZF6S$O^i@mOW*(4H0|OIR?G`dY-gl}iw!2ybK$7F^hY0Lz_N_xXNsRlM^G_g5@K%P~&8|6J3gH&XaG!YKgkHS$(9LG63+rY*O)9r{L=R#8a>p2sb8A|4Uu~bbCM``+Q_3NohIpNKAAfEVi!rpoN}BMNqxl)k;|hDcv-(scM>_VaU_ilc4>2?#l$kf{At90d-Nm0oa26=_ETqYu_zQxUK&Gtu1_bB_RN@x}fGXseycL&Ka2YRQ```KGO@A9zxD*;8m9Nj$F@QR{5Gd8v96q{C7TBt2;UM(-aHMEiXOsOcp}0D-%=V)uZaF&!1U&q+{qkbF=|e(YpB+KE^n4Iq9CLM1c=+przW)Xsp$ZPGEe=DU6WPM=>5u=yda<G@^nHY$j0e@BDBw;^#GJP77-3fqST{Xi;Kp4DhN|seSGtVa$QfKYYa%TV^*t4bi%6w0G{Cm|Z3=4w<xdm{>hy%WVxm*gu}$+`E#$%~7NX9{s?SI2B25C~SWSR2=r&)v%L2fadHP^<(q^;8<_Cr0B9z{!8FbWrQxb{}i?P*Ua|R1SjlV#pjnk0L`}E>?;^-l;(m3wf%gptqgS>VI%O<<AztGNVZ(mo$+2QsO71KG25wpQ&P5-vaPT!}z)~j<PJtturk&?^Pc1IOsfSnier7%4N*ov}pk7{YebcJrDu@se}db>Em+dvO;h54})A^IY{If%Q+TMry|*Hqc0_$0~LN63KpX#Ot&5(6D9LlIQDz%VP;uy3c7E2DiIf}Tx>sxh2o%vLtTe`Fq<=W%R6Krhxag8SDX=$8otNp;sf>m~FOzIhma^-AM)VB;Wv@V9hJE%7vmi%}n-tf^h(0onZFd{-iqQq?ONvcGZiSBg3K@?BLkckUZ*YLRXt%F^tBeKU-M>5z@(VCkIydm1rb6Mb!c)_lm(*cO`-%VB+fK|WkcZpB!xU>(tvG6pbb59-;e2*S0R?IGy@dHh0jI0{(NNR?X*lts<hD`lgvLeh@`^1jlBrIAzZ;+`&rI-;uHDe50CfO>Rtw&KQ^*Dqqwpp0yN!2!r`!5i@PlV8Arg!50kbz^36P!e_J>vUWJ^ZLqbfS6O9wWE1aP#EjNMhC+8BT$NCNM+|%Uwi-!SdK4)UHGyd42^=!RB)ep_)$>CS}k)s$kilP8r<*XKJ`);$}x~_(j{XLnn>}(2CUJo#4@01FpT!XlF97yxfXV+KiM9gX6VUQn78u>1>@tiDm5?n=AQpVp0x+mI8=Aj$5%5iCOXYDYA`z!CS+cvJ?c^?3V5miwT?H)ZKAKqU9P<EqD?;>{%B4i4UMg=bI@$WfJc+(*p6=Vl6K^JoNPE|nGcQcbM_zhhGe*jTML%ERvo>CSRI(SJj!Bp$;^~!VqmkxL%r8h3jdb9LMrTSvg}rmXj5hHXWGfw&$4*Zy-LfWDk_YR)y66#q(vesArw#JJ&E&PDG6sErv*QP*lUNH6Wzc)3LPcaj2-NMzmr!u00=4~{?if5t8(l_4KR+FABajvoXF80I7zJUUgDp~`~4=eFW^JLRd7?;1}4GL#lE`JjipZ^HxyUL9FgWzo3ZSxGoaC0dhLCc1+o14Yn&fc#D4)^zP0H!Z3MD&zzQ1vdM>Gyaa|aUh`JzLTa*sJ5oT!Vaj-GVeQ(<C`uF3$y)KU#v2?viOm37`22KjSNQ)}>ou+X?ZXFRh6UzaMb(v=Z6h=MN-q7Ymgfk|9L;@=mf7O;g#zS7@zNd=5i^GPoDwLq#*K*GF=%t9sA>6u+CXw^|7n#G!8^efqpv<Y{sAS>--~<j>A)MBNd^A+PQXlVTB9j6+4C<jApDX%2E1kswUYH~=<!$BM+Z@0xq*&vP*il3>QY{M>VjC#4Y}g~eu1~@$S|PJX=KG0l4I@I+!GAe_cDekLgIWbz9hLEV(jhTw<q6Ex*#_+)wQ!OQh=#9N|Ff}$n0$Ryp#TVCSkuGuEDF{0@XqM%kRY5~IKZ{9XiA0mGm@}K3SqAsw;)ubuqLLu7Yquv*K#mM3o?Sj-Bd`2Jq8DJmGo@K`oQA1&H~mY5B;$OePDTH{ulS0|JvUJ@=#(34p4xQ*!I^5hAad)^GE}RK+xBR;kLCl^rGR&hS9aUu9Sg|-4oAL*jt4R3sOjj$?G8B8f;0XOAFuXYQ)GZ%@$rf`fHk9OsiJz86_}9O_H!GdCe;*F<U$ppfc?finEJWaCT{LMW&HZ%L=3)E8mkaE9ePLcRiCWaS`<)U~kf`)2m?RANl}COTZb@3HbU7V3fs={T7`Zi81>_ltc9-1f3wXWF=oNH*D=U+T!7ICLwWs9&j2KkZ?mUo_l(5KDf!W<SC37!Evt%?YCiamdCGBnE#MsmYu<FHFXr}I}6{1+7OB*E*@a)2D7KrQQqv|t5LEoko1bZk)0(IcXD*822!rLjN2ElS0F8emIXL?a%G-bbKp;a4(O33s!Wa{=19H%oh@o&&nn=2wH@6S$K<&b>FqW&lsvMzajNQUX_YWhwI$~;u|&9N!QrN-44)AcL;XPuIA!1#I0C!6U(iLY@*3$i?8@I~WQyr(s4gZGWgRLJ9aN3)CrJ%4h_cS;e?m~I!cLSJG|L5L%8A@<l1LjyJW=B0fD2ZTQneaaic{l9PsvGZx35LmLbA9M$e_`F#RJHQX4|tkZe((e;j|*z;OPmDbSde<Nr@&BHGd08YE2o3u{6BP3*)1d`{KP}M8q_O9w3bH^-wg?ZMI$pmeT|l(k74uyx!wzWmzPr7i3h0>!jhq`&7l>826FCcXDX7UhAjVa2C~HiV=?jJZBYgWd_&{gCwR+Ptlbn$?W7ZJWhS|8Kn_}RvsLFMjVSx?m<m~2yEhU@5^Za_?#E>q40#-cL%q;HC?O)ACoddt$7|Vl1u+kao?#s7UHBcrISbc&;uQduK&^{I<MJW+^uvK%GsseAfro4vo{ygo9|93fZLXxu<0x2oTLJBtYHD<RQ6b!OPsC;kwb@a3(64;nBV*#O|LscN~Y$$o_zD<;GkHsAjy);vu|#^<2H64%LtFjsu+Hso!5Kp77q2~_q@M}aY$`pzyQj?#P3S6oiiQGE)|wPT?{=)YEG}HXLT<1Bp;+zwzXwOyCb4KNA<GODiypU*xxol*}XpTc&zFGSWPn0nfVNv6ZJ^hOZkh96dhG3oo|R6Ob|@!Idwc9%Ie-mb8<Wg{ou>U`$}jtUhJ>;p*9fI7Z)<e%R)nv3((6hMY=N?qOdzbaC<oZws^W@_Osu+%n~`yTsoutiLHV^P{8Z6=Y)Ha!4FswJG`}f!FQ8zNdS=6355a;3<L1xz=Tnl=*ke1M+>O}3y8wps||aGue>d8^Z;A^{4fxyRI4__nDy>w8=@WNDyzUE7;k~z3_Lt)I>UU~_L1aj{<tv9DNj#=f<R*X(ln5m7l)~j5SI8(VEnO>+wTt?CT#7ev#BdeFW$kOx_Sy&xy1Iq_`*uJNO9~V<y3YAN&ItWQi9;1GN%SXMz{jnR2rFQsNis~&9rwzBQ7<r#iWA&7g$9`u1z8ZpF&7o3wL^OhnZ@_ZhUC){T`iRwI$Td*81b=z^nL@a-<%^ZzK{*mL-ciohzJtm6_D1Z@K^i!oN=tt8_JseD%V_0xlJXrk>qX&0Y&L2lAqSGcr{kc0Zt>?w2emN`ffFKmQ!&LJEyA%YhqoVxdL%Uf3kQ{{XS=?P9Sub!>>fPDLgH6pp%D+aNIIVw=4Vq-jrzWjA{jrw`6?ur~w{^(&|f5^6g*ghZK#m~fMseM|jAh8ju3ndrFOz9C({-W#%V>m^r&lbsZBk>^^j)%aAc4x5gF0U$AfbA@thNN(SNpg6!%NWZNlsiFivHaA9Ghl`aY1twN%bP;K*;zJ7pOkx5q7MX5&TiR_Jo&!^>nJ<N@kh=}q&IWBjP;kB`2N_>CW!X5@1+$xv9Ji=qL4}v6@=5Lr5g)3r8b>Lm%9#jCaO*yhSgOQsYW6@zr?4v`r^mr|x|f1C=`aIN+ixzpw@vd)#r*NkNIG9&yS<CdMzKGrsuqJ4wgE|-sEqr;GdG1K2$|S=F3BCv5d}HwvLyYNr*7{{kYBtj&kaBjXIHKlfn2tr_xMp{YmI+XtP6MkGyx%cZyMGWdule9<;>uj*iCnjRCpaanO-2wvw&svop=MI9He@~nji2;qeu3&f3E2<dE(mkv6I#ew{LXSBAtay*!QTw*;E_UWn^9Ru#lp`W}K`Tx`s6_ZLyAx<*?!-Hv!KE0L~80ol+BMFAu0SQVBg0R3)5Es1umkB_{;zZgkacKf49(fEm|*nEIQkuFH=aN0B*B;?b|Gv<^UW-&V(mH^{s`7(PU?Ipu)GOOjREloTn|+X!4qv0T&_gozm5SV3Bue!llf!!Bz_kRYVXqj4em<SYy;3HjvAXaS%!$oZLi$88>azVq;%z;MRu>@x;G(3#mnuH@rI2tT|N0~&?83|+p8x+>-BEdu~GDRLUWNUVZ#i>Zc{yy;#Q5=3iU*&NqB0v@6k2x8IeSFMF|Tw+~k4SSgMdYJT-npTIM8&>mRkCf_R7g8$khZ;J&%^jV=Rc}x)s)*oMqSCMlICi6JO`|Y`QVF2V5YGK{D`a*dy=fAnaapn9MzL*U@r>XwGYiYDJ)cyqhNE`-K75(#KT0b7Y{=t+yA^8?=(dXZo&QU8t4=xHC8DNIQ9g2scRSOe=4|`K0{hkAdu?l#r1#`+?Kx>FDrMwjLH1jokt$x;HDbDu5Rs3Y1q*Ky^#7^pLit}^{ZN`JaLD}TS4TnX+`t$k1@$8bCarmovgAnO1)uGJI8vfGnZqL{3Pz#?@wSX&++jXPCK<fSd!!-iwbuBxN02dDkQTK*c|pp#H{!`LT*z#aX2m`en3++jaKdcRd&tl{r}_>|RTNT9=-?y<0JTuT386@|eks9vK0w;x1Mz9}0}39EsP5@0fVS>7Z8imi2o(c~=wi-o^gLR<^&Ol=F`E`CuJx+{zaL593l<i1g0Zyf?xF<GM`~t|-bp&4Z#%buH`0aP<EbavB@+vhZdT$Sp-Vy)3Ol%oHCw3HxTB^Cwn2>Q$zm{17tx^#$s7X^VK$~W2H~={t}ee)f{F{-9Vl=@8Bj)ZN};Fu`Va)#)`E{cgp<rsllo}XN=5KAU)7x`Yg=x9(s{2bS05w^>-1>4YH|!P>mn%uLis&EsI}w0s>9vwpzEfCZA7Xss%|Yx^?o)y4f@Gcp#gfHK~)0RsC29<@Bqi%nS0Bs7UvsbX#5}G6po$w=+^_H6`LG&-Uwrlxv-w?Oz8>77cPC#UD0=S=$tVQ)3^!G8tWv4{NKobW(<MC{)~$hwg81-8)7QtJyp9I9sD0ynN|sBuf?m&5z%m-xX`m04IX<l4htDinqCZ6wk3&iFh}b<#u->>!Kqd>>ZNLpFAaQ2F`QXgCorkW5<Rc76{gEJhM+{k3jLltgqD7@X#5$`+$V&B*`}cXVdiqkBGQ7XO4)I8FboEnDcG??*1|g$Mkbk}gdmJTW4+D=FWpja$g9AyGz4!Kt3aUP&4`X`rAB~UM~(zC#m0fEL?FNRIsRce^P!DHdE5_G2;_$E>ny}oB%8#kB%#%PaZ*xagckGg6ilJ9Yxe*t_5L&KTMBM05~CUDE@d&Zm0ec#(+2ecpLH?iG&EJD*HM?|P}??zYFdB;$1y~;8SwP7LECW(h7O+z``$^e1m_jQJ!j$~Gz={vX5}fNDRYcvh1ooOPSyJLp^GM)A-=Im9AwVKy-a+TI3o)`f~w+`!DW4R`vm}Sr_!n{JMGwHOknZCVWPcwdM4+SIPvGvQ>`vK=G6ZaG<9jioK?NM?`o1cg@*F|0SVnw7GhSJ(id9aka@<i)?rV|(5M6-RbSI>7;c(H5^gCC{NQl0AoL~d*<TM)QDr4-Q0^a+!Eu#cjg0qJVusy|H^E`;Ito#NgEbW7>U<L||79z)xQ4HM4v~=>1_#uSlJZ30H6f*g;Hw%trg>=%!H)$cFV0VZpl4h+`c<BoK?@^ne&fWOF#HErvFj%aW)}9PFHezY)zJiKdWU+~RwyUx9HYYjf+nhV#VmE|8?(94xR-(^j9?nbTYF5{+1lt0NVFRXu(Ofne#S|{QR=hn!%8&_HVmJAH`dLvGL0fGXV~SOogs!!0MVWv1`(tsMjCv?V-~jCb7IfUg#Zar66S4Frwg@Cp5c!3O!xvk*F|DQcPvLiCLhf?t0U~?(>GN{_E(x}2KoC2N|VACnJV{aUWxT9$q{oMq^R|q!C%dnIn|bJd*xXHdon}w2C9~m=Hk?QOP;%g(VU$b+xgw>2I|T7&e=i7ZN}L>nH+8pDbGS!@mh1C-{KWUfj}fXcnvz97Ofgt$8R&%uBqz~!_8b#c)Dr3g`gl7L1C>2TC1j@xVz3vkO*@<qxgp@p<;wkXh|G{5A8Iiw{FWZsdwQ1_93aIh}%M;loK&}P8K|YGZ>YVQMJ374}tUyH1RN&+b@{$gmd144N&!pHSX6*z<aLdE=~02hJc2c9fejlO(^K|HDiIKEWn5UxE<xXQG<`OH}F%zeDJPml^qcbFf)5-a6(<5Gc%B6^11oLqid3xa|SI?Qo|)!ssYn?>d*B@w-Rg=ihU@6Pey?kA_tV|+jB`A08!-@@xP*ai7mAr21+>$Zt{Cx359QwZ$Q}k<PBF%IPcjq1NWs3$3N_4nwsr#S?2N-nEOL`CQUGUCSf$+$G-h-%Vvv$z5c&Jy|^&Q=AqK`x}bIvj%mJpyJcuhR}?i%r_~URrHi=GzQ*xqVzG+k`GO)!g30`?wHCxb+*EL{jt?Qo$P3yP$VXCl_q)h0%%(^DndWFC+x?q$@=Bd}I|K$T4*1HPjziTc5HPU5u$Wju7a?_b_Y&wEdR;`+(FW|oBms+M#ePih>^e8yEjym(S}I{SK;RFm#eOuWaoB23VwIL(Ha51b`&Gth_@DNcRj^)ww(_Ujti5;wJ`b=m)PJ~zlTO2`J_s}}L&9C<m-wd=XD)E51TnVxWjFF`jD002!Jm)zVX%y_N6I6tl2jMG_xSFryu4>V3vN3_k<m7fcXU3bFK9v7y8M}+F_qC=45Ml8%<Vp3F1koK{KdF7EtQ_k0}?aJFlIIOBP-r+w{?8Cfsv}6<?_mRHe^Ey0z{pdw<;5n2}!yyPTO)LG7KQmOGH*I$Gh-=Jy-5UKEpoT2$OQ{kKL0DT}V$j2Axw(e4^`d6`j@M;Yux&{9yqoFw~O;yhx_S+89U|O^ZM~5D!@f^k)sMh3{HfNZ9R^wl^o#%_Z(SN%SHp%CN3V{{u%@h>C+-rBQYSU}Jhk>ftGRX!BkFz9C4mN0#lQV*rI3H74}lXC}hNaWN0mB9ZuL-ay4U%k>~FMv8{hR+8HCQnFPK;FQ_S2TOcfh<a(WRkbGcqWdX+9RC38Q2gQ`Wwf@Wgd0NK<81=XdgQY7v2U3}oNa1>s1EV9x}(&r64dn$%aUOWs8;9#R;hpz5EJ5@Sa5S(ff9$TtKZOyTDndz_>h=)tQbSMNUtl<m>K_cBJ2YQy@AvXjsk{_@4>QXs<q{7)aK%x_f}wv73mB2O<`O@k!^b7RWZccpYwXpgUb`MY6qCIUFUSPelIO)pGfNvrXp}KrAzd)p+hstXx>gCC)IhDSm($U?1Ux`o3egezb2|Vn5WsD;OW#+Wg|{nlF$a(8c1B#{5&ntZ5Lo}j9R@-lm^{^hW=t+Cvn8E3lp<K1wwu?+?}N|F3xZ1>w0sdvWQv}cL#C*v0>CSJs|Vrt5emViH!1O*sp_UJ6jo<>4iKzLQ+|We0xn2<_75rElZ)m*jk3{F~q@pjCeuEj6x?ny{$2Bg#Y^O>&KGb*2duKw?*DZxu3m|$=6(!h;;mD&ga#tEaU}3&X&srsxAbRD>u>7ceZ7d&;s5^{Yc1{=hTFdlS<T}+c+~ny%0VbdBBzWhS$@XO+?ju6!htE_1I1TC6+tPmfzI@@3xR{>SY|49Cs3m4w%LLMe1<By<{BmvOYQ6!wEavPs9wWa=fZ@T$t9-B!7sukdZd2;Fn(5ai{=ZMXG3<2(~{BItq*_S!<kc6=oL;m}2ta56jz({hP6s-#+*tK?iQ{3T128sc}fF=qU0T<~f6vHrlFq(|anOEhn7XNa(^W@(fUFd@_0BrDM3L`V>OaQTmyc-?<Eg!tqS<5fN=C=qBEuwtwrOI}K|_PL61u?a)<UZ(5hwHt4l6cFjnKl{G&08oB}`MO*2{4imSR#G0g)T^b4w85k0Hgk{*G9@5-rqY{&5HvJUf|0V+(Y1|#Vp?&#6is-aZCo*i*pFL%?g|TlEbYV$Y%7Cs$lMt~sE_WfdrB4U<MGh5Sr*%cHi9d7i6-IQP(n6BRp+cMvx!v;*`p0?W1(;pyf(1l;Fd$BHA!O4XVToR|H+1?0Mb#8zN^Ij-@t@PR(ck5ixnO2)ItXjTKQ>drz+i_Y#O-Guip%ZWAW`6|Am$xka8qe7|GR}C8YkofL~~tFm?hd<r<Ip(>F{8U)v@JexhVbMTom&hXG|WbQ(uNn0p|UA?E>E$E5pyPfx8BD0$?U>Bvql0mY9S0N34gF^QYxILhr-unKFnUyvXj)KeZga4dL6w7NA3BQd7cl_}l-ITH8`pRZL&!;QpP1BYe)ZcO!>Kvi%>v^$cxTcS7_S-+%R_<A_>;CcCg$c9O}e11NKt(+5$rTYY@s6@X^a^$j{yHgV!RPu4gSL@gAD)NteD7+q-}FCABb<rddL*HPj+l2YJaEd%`h@?q*l_rl5S3^dmlZe4UX-0rTL;HtNYqE_x0OJM?^f1z%3Go^Vj$0P_kMG<&vnZyWOY+*b3N)SRDH-`(#C`Ec2!qZbUS|kJVq#<!&9{5fJ$IXErR7sX#`PZ14oZ?h~_Tw0v&4tpO7AeiNgz?YDHagd^LEa#*(ZI0N&0S-j{`~lgXR4VV|4BGvV|OUC=#wQ<0g#~f=a02LDcDMD-w^ifJNP0ZuI9Nj@;iQW3}~dpg3n0|P=aA3^o@yFl&`%I;i4d{QK$80O#>Y%OgG%xqAwj0gqb)W)`>Sj+?J`6fZLa144O-Q(H!(wEK3eA(juMmmc`rd(k&3ny9MQ#XH_zV_C^@H!_-=v=ln{TKLB8tn&D;q-XT*GZUeNzopq(KK&+Q@!$?9a8ngq{QZ<X1#tc6)yT+VyA?hWJ&1G3bH2a-BvHacvzHxGc2PJh(AnW99qct&0_(bUQfcSGm@{DrfJ%y8yf~+5_@9^aC2%6JN(SqOO_0u~Tr$?qR-6-QEIFbytfxZ<q)fPcUP+AijJnqrP<hz4+^>!!)m`rXGuK_ncEix#mEl>b;;BzGbm~_AlaOHCahDCg{XbjkqyYqj3ue;|^<%xSeJ5PCerP9Z?MZly1HgfNUkzytCV`aX_c9&s-dZN4^xxF37=i4AS_qZ;doyu3L{3vSQ3=+ZWp?IRl6PnDL+49fcTBN=<n2<X;&cHkd#9%y{LZ*L8jn@1jBO5ME25;4#!yu!}lsN#f@2fQ0_sLrHT{XjH&<n|Xu&10=VQpC0O3;#Gj0p9Sa{39GRkf6{i);_mJi|%$mb?X(x=wY$X@ULZ6tzMojwdAKNr*_c@A(Pf4%oVL+Ag<01TqUPV8doLPl{x;DuTZ}!M}JV%Md|9DJ*lDVeVi@LQ?IX<I@X(yrF~A0LNO1V7dq~+HL5oh2io(M-m-8b{yHx40FL>fV%yI2N(Biw+LWAJX@Yi9w;<rC-SCkrlqvW(EXmqo-y~HhlCNFz<`H|7R?fT++^C2>se$FmnQ9yV8<>pIyy5vTlMC2dNSt*sQUW%an3sBnt2F@MFVYy1nMDY&A_G0p%03r!_Yq2uG?JE<<~QVuek*w^Tov!P%t_lQpLaWqff-^4gr9=AUd&^7&^v=cmfC@$YM>w>P&-lXYqPvpt*14rK3;^gL1FGSpdSbRF1&`c(X)lSXYk0$9}@98sp`}?J7L@XCJ}=zwTO)jiwJp1uqMx_RWA2hF)H|Uz8ThZH2BBbc|}10odWcTA58_-cdz$8{xs21^xyvwP#?lDSuquor{NDz?FC#i1*837v=~D-lC{DlUoZQhicRwP3~a%8q36`TA)NZ^B@n++a%;tAwRWf!I)wl3yg==Wz{L%<{bP|g}L$YNrVKdHT@Ee!$(S$?8<ILLq|%d&qfe!t_v_m-%(eixq$H@G1lhScl`aS-Kojb)TvGDDA9^HfICVCiDGd8BbLjU?@=MuG?1FkVy9<Uaq#oW6oI~-Uc%Ry%=A*(>U0@bSOfe{Ld>eToHBpH0$j$7@vEhFphaxEt*i9ynBE|I-7eA@wQ7KG;d9TPL4*DUd<<PAt^vALgl5(Ap^Kvle*Zly>!J%l{85|yXnYi#4Te89noXCPbF~PdbY-@rnC|!gB$x-3_gg3cDSqxQtlJ#>b`ZVEn0%O(W}2l`a#=vAb99bIYKc8L<(BiCVS~SAX67>ZqR``}N99-}4-`F&P#FtGpqGbgekd%K6Kp_pv7i8)@|+NT@E{ALb_t!=0PzSHmrg_KEka+fJq$$_zC#``Hz+UFfj-Mifaenvg~fDizxRK0lZZViwWQOa96)o_EaY(VPHnOpfyW`iK1~3gXi)`By1Rvy+^t3y!bfyg=v10FqpF`AHwYe6;`w8HiBX`20g#7#IVZ3`5xTmtU+hf7h1}0mS7ln#E$H;ox*$j^F}_A6kF&N$?>%t-%es!CsrUmKM#dQIB*5qWX4uIj;8UtJaOaz?;IAt#1wsIFF3)JYjlrC%zF-4`>zI+?N<x>CrHFR7wVa~17iyYfKhzb?BCEliJmc(ow%AW~xEsI2Gn=0tI(3G0sorTM#Qlk^K}PpChvaz-stpUqE!>yGqA-lw0LCHn)2I^U00EsyKXEP8Ax%n!=Rd<w@DXBoF6qD8hN4cTSPtJpyhv5?rj;5|=u0%rh`j0TD^8JV)d_7NMLQvnBwt92Y(5*&iUEBg?~C|O4+{O{t~cHF&N%O%BK6c3GiyK|h+so;5S_SZYw?cJvOA|;i)Ak%cKkO>a&y2!h2?*4${sICLJB<Du$0%3HIXGZGXbt8%V>fWN+k3<gF>NC@WC6zm5|AU*$E9*O`HS7vhrbWOBRR}KYWEU?ZX2qTK8@efm_w`mp!?n?de)vLqr4u`BYc%ItFWi4h&O0h7AEjLrw<ZUnH~h<MG~js#_11q%yYTehTV=;9)d-jY1c=_b6HjattYdblT<2SNKGZ*N#x;b)xq|Ip1IyZz2K;0(6Ak%&9EaFrZ3Ao4JBG%2Xl%-!@~D4p8o;FlLm52e3PHHJc$ohH%j=fI;kx+b@p2ke+CS+s7S%C)}!mvRcmlb}-1<b_3M%e9ZXJu?DK62Z(|g$JooOzBtm7EA=+&ip+i57ePrkR!pv!EBmcd7PdSH<0^~wj;DSKSMw3JWj?nd*z~(q5}Nc=h_TQtC-X4G)o2JJdv@+EVTA);aAAEc2Y=LyQV)p^mJ&RT^v0$fNnaE>S>2~J9ERq=AJm3m5ES9YtO5b*=qO{%xFy^p<v{?20meeKhl?dpKcFNfjB^jk&p^L0AbaDosC;zx$f6Px_hq0Ywc&RTXKbTeb2vw#!!C4|LJBHQh^ivEL?x2gR~p6n<hNCZ4P-Bv97FDBH3|B=oBcu9jRt?Z*XTsL7Gs1Vz~vDUy3aaJ@oG~c(7^p(`UwS}^OMyHlRh+|gK|vkK?HuLc4XX)jyWXwzDqXJ@*F=~WMmN`aKdS{R#-fm+cHd59>ZZ-{M3w#RzlM-OLP?Fpa4rn5pC&#f2`2_AtuM1J6wa#&3=6<y21GvyD{~O>N6#S>zv3a&4egb#K%|<v*xmKy*e68IZg>v1`NvGQrf#h&{^@l8#q35HgRWn^(ezUa+Z&o*tw^pF}0z++kJ>^t$b#al&Ev;{BxxXGSkPH!fO(ZM|U<t+@ARw!9bxmjhsmUJ@4uUj8~J^U}<93XIk3vSUm&s?D7}p6OV7g^XbeVdOtEm)V$caGS_RK6Jv)bsB!>O@H9HOw-Wi!B*JHqH{^H1li;*m7<I>t`>{Z-76c?GogZg2WTy~;_vrmlr3_F(J93i#C%Kq;uS1`M#&rf$?|8uDfCO8@q;{_llteqJWOVNiw8>roiHpdoFhnjUcGl~b(y^TC1T+AfLvsSYkuI#4{YS9l$pYQTWaXrf9f0|u?}B%;Fl4|5TNXy!!{K|pQ=hHQ2?UN;$xT5UPvTu)++nf08Qbo#zxHGw@Yny=7ZS<54fNL1)LkcjX-pw-zZM1uSsQN@OS6oCY;V~(8QmX1BTQlm-4HXze0M%QuNe32j;LV#jT6Nc)dG;K4L4k-T9yc`)4FR}y5!}8ZW2rR@hc@V?=a_=Vg^&)qiJI$qGgS){I%kbyVP~|nyJxW4@IG5Kt&+SAtJLz<w<+A@dhhC^9k|D#e{J+Ij!*VorrKHYAq$GOuN+0Ce|ad4UnhkJ20jG$)vBZIDJy78m`ne+Wcp@jz*9EfXikf2cF{XC|u0N9|`|ATUds@5?3H8OSMloGKdrutd|Y7SjjfmMnG;ieH+w3ze_Hw(_=&Mv6<tPf5_@R;r*G$l52#CX9bPbE!4`Yt$=C6T+?TCY@L{sFF6cN88YL|%%2lY(3lZ6*;QZ6d&F|@5K*D$zW*v&$2(k&7({_q^qaU1w|mPbz;B8Poh5E(K-FGW2z8#8rQhRYo$d3@e^U|GGPKK5o0knO<ugV(SdwqiYCVWp#y_UD86mBW=U#X@@tse;93*_l92M|*5kix>T$f{#8&G~G&4t7d5X%l}-ER6vRYWX-%)Sm1_?3A#a%queSUF3~F`n~ZQ~$R;EQ&j~dr+LTKa2;Ej`!U!K7c!UES^f9e}uia1LY8R9>Y6_NeB14uuN6ht{;%712;}F8ge1z{%H@(Kd(%s5S>$+?%-I)sPiYO9LaaGDHR}c$uN$E+d6EY;Id>+Std)#SV)itk#QkJ+QiwW<g}gZ{49=BkHxV2{XnLe&U(v`L4n*N+Y&Om*$SGTv1M$|ccq$fC&+L45I}_E(}7_9vweT<oHw^aPfEhsD@;c1>|d9YriEF?ls&?D1S=sfPG%j;dV~HB2n)S}=oxCc^yj8!xao1g)gqEn9628HecWCWqykiJhjEd>7}?&Ql^=r2CDSdi8Y4^H7wB7v`*`Mpyi$5ZqnVkE&We&|pCxlS`U>&@hPyM_c^yy4nvToTS68YYb8>B9*>U1GPAGx*Bb^QMZY$_+fs&^168v^AuwDP0prof`6u4UxIUPRW7#7+xeibX<?MaR=0NpWLrU1Wy&(^aH5JSEwOI$haUCBajUl%Z=u_hFftosV`Y$Qeij4!0NW%$@}Z_2bqYN24>sOLBl5xmDPW73$8d0rWPmwd@QT!J<@`kwm1a<pzyVBw0)`J>qEXeQGq#S6$F(IZuh`=)%$zfISB6fP2~>!9`42gh=-n{aGw0_MS6NoLFTG@Vm`DA1@91!Msuax80_OVXqfL*#*_=d8regNreJ$R!UfCC^l*Qi&K)l^yzEUS4K1Po5nz<r==xAib!k(MooH>Xz&66?Vd@Ttkz4x_5*t(dO12Lkpt^1DcaBSlj64J!<D7Azrg0`C-<jzrTbQHyyEh!cuz}zk>1k;3@eohB~&$0sgxFQ`wOMEz;Z3h;VdIBcMbHhW^fvj)qH%zyr$14{3K+-Z3Nu2>beQG#=2$FYa3IA`@bzWDtXX)J?r4d2}xlpPKsQ(PsKHGou!ok#BbDAd_zxyaAm2my={Ar(_weS~rEp5Ua`{o+y)KTFWOxQ-HefI2r9_*In#WTzHm@lVcWZxu>G%J&R#Vi`9*S^?|}}a48>x6sI+gAeM+L-GF8->E$07yxTWaQSMaTTL6f_;t}ZTc+O=Yc@%1Vzq8_F7hg$65X<La6&(Q2s&+oe&+g9MyPKVAiOz02Kpqb=*_cLdsLn;YI!GM?q!=h+TA4@DH1PVI20r6A1_39K%?dHegHms}03g;{v@xuZIf4R0hf~*~2SWTS2I$`3xqt+&po@X|GW<32a9#eFU5zNxxuQ?h7~9Z@@xUgHcnRIs(SQW)I_gJ<xr0gK-*Y=n*^OYdUC_#V(lvk$EQOXOXn{&Qm*58%)?Et%8xm{qWyr{Z6iDxoL=JUWeUph$FdTTB`Kp>1(Z#|7j&h^5%uiV%94r+gc-Sh^F2tfl$%G!9M$w>li~laT8w?`=Xp@lV0ECb2*6~;yKrAjiJBI-5EQ-ib&$JQ0Ev^s2Dieb=R+|`z!LbjcbD|;s*Z2@)+!gXgqnMXWQ1%v7s*?f*&qF1z+g;9GDuzJRg&e!TfC{o~wz-V2q6f~&QxddT->43ihhm(_r5E-&XAfwIEjeRB@IsdhxooesL|1_c)tLyhI)LC*5uDEPkQQZD+mAf{*Hg1*SwinV#e>`$EszKsV&X8OZ;PQpcrFxK42cPwu#{S7^<Bn1jS*$sJgaVr#-9Qbop*qf%;xz`F0y7c#1l@ueOo!Mpgj*njjK{?SVJ}dzoVbTiNJGPWI*Y1mz9DIQte3t3``jMLPI1)sN4Y~VueKK_k&cpyAb`5n#!<NFtCU_942BwL6si1tTvNr@DX7(P{Ax5|JwI#=JHJbyXXwA`^oZ9^2D-qNp5sS0lY)6)t3A$F8NCx%q&snG`5!g%U~!n5@BKLbG*HhpS=gxxkTMZkpo>{a@LJm269EUqnH*5AR$hjUWvBBv?gw4BpAG=a2^)Js)Hc2%A}`1HOG8(F1mMhXO*~#5;4KZ@EKg`WW*~=HKEGja2$#1_ia@lq`H*lEw^;55{P}fFJZQ?4(AOZB$lL76#uo!wylR5i7H?=C$hitKM$hE^57iWTA2_k=}FWvvTf~BD4ViHXsLI}Xf|Sd)YeY)mL!E?4=fhl=z=$QoB#v@H_rRm3Seta?9>Zf=fUz(Xd`eC4l|1kB!HetZhn+V$$xs<M7S{S7NLTOye$Is<Ac@%s1Vv*eDn(l$3)W*=Np1Yx<)hG>5mA5hiKgfH&F(zGbP}w42#~0`mIOL0?M9mp|3?-O1)NqXzeSa`~nZh9|&22?!}dJzAZial$km|h!b0ed*hUdbPjQRG~juDe?hq`zP@3fj~QN8a6s@leS+eooQ}!w8lUxE;Z?>ax}ZCke4yJbgZM4%#UTUImfskH>b>zVU7Vex`f+%Qi5Z&P{kWIwO8b8s;Q=w!M-*p_x}P^4UnT22%2dD<N&+TTZ-vO_K--vNu-xm-UN7dSzxr7!)SC&m#1dj%L&al>!N@g3=<X6C=)!;8HJB|cR!2uR-t3lx(c8q1Oh(VW_jf9qsxQeOGX%X5ng=pBGYPohfX_sNQ(9Ro8W9dFJ5u(;z}1)h4--mIl6A<H*ju;qvcQmlOQU$*oZ+!ppxmsj8m;`z=q)_1wl4pC+AUvpg#~}eGE{bB!Ai~@iRAEs5%hqPa4h|&Ce1~N3}!rRMD{l@?j`yDFckHhJ4=~W?#U4|Lz9CHv{$3f7)?m?WPni`@{$)>`h*7_8LSpj)x$i}L5R91B@6V5ZHJZQnh6BC2UMjr$BA$J_YXVvzf7NSRvrVU$Dsap^i$+{1;&3D#aPW%j$Eh}>u88x@I}((y4Lim9Nshm`ac`xsqfkRoDO>Jbc+B0^8R-_OX&jNv9^sS)~G7W6MT&kR3|^Q!5JP0Q+E3FcVAioP50^Ty9QB!zpumC@KSH%v4n@BR7Zeg!v=ttZKEikE9oimhvJz5bzng&lbKimRh_>M7J(Eo!v6v#C*dShx2z_j)@C<P%^JHZNol9UM+F69bE1qXt!T0DT^6Ecg`R>p2q#OM$VZeON3@^#erF-1xRM$4Oe$*q`8F<@12Ueh+l$enFdv63*<`zR0shjh4oaV^|3U&~Nk(u*G;8Nrh~Ss?T%<G<P(2E^vM}sCal}BN0!grs35RvzfYID;S9}WaZTvDrV2zW3ypUtCkrA%r>h=|0GJP+XW?1?YaPXPAgTQV4wZ)Wh^HUAsq?Ij`KJhT(>sDdL3sbJtu`MOSyQA_utIuFNs#-vNYbu(g9M&@8TvaB6>R!6LGgWZKla5l%`PLZe2>&Axa)p8BG*7wvPcmEE_e+jQM^oYx%mZH}R9i-J6!8sshSL5bnQ6iNI(y+wl@*8lrOLV4JkVT6f}>050StX;WloAlrhfd9$0>;oNc45(c8^cd$M~$;wfA|lK}?}KxjQQz6YXdgP8<Y?3HZQ#u=NyzH^Lx>uxR{7Ngs|EpqhNU=<gLieIRFTjUa0&bf*&@-fzS6e#_r59-@i$*SY+6bMYKMgC`B$qA*#K_uN|n2dHLDP!p|P+zl?ahNCJ@1cD!lY7fY6clQCwu~(N)%M;*VW|*->@^PSTx5UDJf#CsMmyzVry0^1UY}DNoE@^hK$)B^_OB2rbs6tC|#{$R?Njs5nnkNV_x2ukmuSb8MRu(`c2>9~C7=V8KOgt{Td{prsQX+ml3^YW>mM-7hSsl_`+Hgq=@d#_U+|}mOS{>6xtd>pCQ)$0ue|H0pe+m-`mvsx3(T&}b*fyNxQ^U^5We$FI?$qx6DFFnbq>mInlM5(K@BO-nn|X8rNgkMnxB5ESwEJagz$S6O_>aT`BCy=-k1XaX4A;a)77T2zS6htJ`KFJ8uHC0|cJBA1Uqyr1DObs7W{w<mqHmdAcIDSuzYQ?F<>AV5Jd#=mD*qe$@-<{ibQ&&lAx57QM5rVIy`ghVG1V^b2q@NZ<LeWa-&HnYDGBzpYoQRz>h)0c3r5C8O!yJ|BSH6qR}By&MJB`N1!k{I+)Kg>>HtVbMP(oj>L~-^e<}kBwB+KzNGDyzWkQ#6Rz!7EdjKg>`wD4ubnoXPqg_Q9$<iWXYy#46N>I_lF=1rp_$DdHxW5V#8Yv-(pbPbqA-E1&-BFOjQ6F`f9Rus+u@e680Yx0d@~t#jgmoXhI65LyH}%CiV4{`W#*+xAz8kgZ`F?4wsG)TyE|E%;Y5uGAuPOR_)&XgQLQfk616|HKgr$HcE6iMjJ-2$uz8MgxRw<Fr69Ws(2CViucodg?z4|(NY4@fj)AB9Y%rvI&uLarlhiNrTIIc7F^y}m`Rh@C0Rum@kdyAMo$>mvfEoxh&vYo`>eCKyG$lT9BrWdTc4s?QOCDXTipn^$5TG4x2Q8Bb1NwCr_y}$@j_uXx0<RW%C(<a_b2$f{g<E6EHS2HReKi<^f^bL1G3p1t(vMC&DdD|`!9N${P#x`bho8?ONl!V?cdp8}RHH^2thDpecHz{TVX~y1JVKv!oKanxDRo5zCb+(@76qApOxTQ(XuiBJVP+OTmh4?&zL_KX}wO9U7WsC)xN~tm;R-7mJBzF8~ugcuwM<c^hhXr88Arrc34T90KSyW?(F49~@b{BM~GF{axD9BwOQQKCw4R9?Hb{X3g1T#pX-S<Y=@?Wx1xBy^As8=N@;ACOFq3NVO9q{Zh>xWx)Y^S2EhLC>{2L!qm*zUYVy_7l9Af$yDtBVlgA^nTd7(h>af<Y&uDbOviaPFMBBqf8j1*(SBfU<xGWcc1*s3&6_dSlp?bFm@F{LT=j4>pSHIc7i26bOE5`PE;4Etu3f(Cc_(IQQ7oR|GmV?$t3zx2nK}RD0eF3afQVmhAz5?Z(mRsQ&ZZeh3@ui!&Yy3Sd#yTvCK-UwSU|bAp_)SGpQNtLImQxi-m22+j;~ff8>+Lc8;pJvpUJ?}}KF!3&pFF!OX$Yo)Gf?G@Z0KV=0SE=h)BA;SRg@K#hWEFV2<`*0?j^(AQxf}Y4c;`J0Ps5h)bxnt#P0f6(%k&QV{;gvn^pJkje=q+Jup<TT41;)zYbz#G*D@e%dYNH+OphHYh3?B}AQQ!-9$3dBDWlJQO%L~Spjp=ePwjf8J_f^Zm_E5Yi92QxOLj(i*HhRn+M$V%KkCLne@z3*ce_*U{vUBu4kwhTt5W(LKVrL@uLs8?O4P{&e#?_tpvydV$Vs*UIkPIBt#ET>z;A=j=zq09Fm>i;Z$suE*C|<owr^G=LCf5CfCQ5IvUFyu^cS-GW6Ix?EADD?#;QpjP4~VrcAi}IqKo*ONRs<+RF$C#Dx>X}uq5H9!`{0Cq24)4S(Lccu*`1`Ax-DFyBn}7)6&Z5abN+D~7M-&VJAH!PgRis{z*fu#_Jkk8kB(j}3}Y}yk#^jTKr03guMf(=p^8xH;WrO49u*i#dq;$UG4p7{)&s(K;`T>eW+&}If#|}}14o@CytYchemY5N50m$klHeD?A2q8N2EjkdzB;Iae;bF&q}1mARrgDRe^;bp8rwrs-pRXIT+l`Bm*~QOt@V^<QZz^jZ@SM0>9ZwUS%^@=6S$SF30cP5q9~3g+Pan8z-4yl?x4!ug3IA0^#$F3!OW`QN$9%ZW+`>WZsI)F5ToUiePP<3(pSti4w#F@7}lEP6BHsBMIh`MagpiaDDCi^nwu@*r}K}o6%(QO$}=%m^vs~9JP{>AkaV`}x)IR|?u+v&ZhM16tK{PTV@I0%`$XXbB8>dOT<Z*jj4(%wuHq|#gjf)3a~&%G-U^h}AQl1L1z!uE-<kwkzCZ&7@TNEIW<zd%?CuTFkTuUgL<o%mtvO8KE?ui&W6!=GkH|-5eod?JR$b@MmM|OMU5RbSUMYcVvwlYDw&>O-ISA6^I#!@S?No<uuma8mQF4dJFaxZzsY_-=nv8)p4WvB^l5C+`&2TCqkR=~qGcUR+43WkqX^BoL+Iwb;kVXjv01&>k>E~5Qp&iJc7lb9;8TPPRkjBXWl73?Cx=488#|(UZ*<RK~U5}*30$FQ2)(?c@f_<ozyxNT-e5sr4l#oxy0aEH+wqSF|Xy;Q8DED4k2EPOUU|D)CNK;c{Nx0dMCa%FPG5N?nl>;}PGzEAUZGPR^*mP_DjxXkKPW>>aT?ts?Qsi6RT=Zfa4ckPR>W{`dw$y&QkZ#b##WJU(ImDrwmW*SLhQR>PK_f_A-tZbo7p3@k(G??mZ=wTf1~L6|=ALJ2=ecnv$3{?RhB6YZu^jOUSn~;TuUC5YFeAnfucXR%P^m~y_Kjvs0ZUXv+@mF4DLMkaiA%0JeVa}A*r-Je&glK2^SyK7h|DU}jdMNeg5#EP?LjEYLyP@ca+SN?r2*B5h30>C6D5&oi@YcCre|t^=Q0eqkfqVZbaS;8wFwgftrrcCIHBWjwFJqu*2>=ngCaNu;AL2bECT|soNw5R#3w430@-9)iz^NS7dm(x-X?u@q(doW^UN@{<061*WT6kCo|T9D0cCj2ahz3d^rTZQo92x2bmnqrWD4X-YJe9~5Aq2!@RYe=uPMZ$Qk;DR73UpDmSQ<$b^{Yp%I3$k$B8O|Jhc*lA_b}NVU{szuJe{A2J)B%RqS^zKc1EUp#Rl#*SUC)VbJxnE?}FGDsKk)S>e1F>Z)V+h2o%~Um#geh*Talz|hnfS8)*QrP-28;>sxDAL*j?X1RU+1MbuI=T|{Ykn{ss{`0`kZ3Nr@fpG!QYoQ<P77$<z#he&k76B^J0^~u7;0vmdj-})2Go1Jn`$I_5&3e*_BtGDB2(iRNtf%e|>1{zk%>2l2E~`fw>*H>S*{Ff@$m9YZy2|3P#brZ;wC<Fo9WD_P4>@kR;{gM+%2I>#@o|f>R3*I;U1r@W1{)Z1Pyo`(cGwl56-h>>)An7KuXR#%lNBujP0K{yuzhW1M#7k&asi$(KZ~6_vzA2>sw=-+8{?cI;WKL9NmMIE)ot*Dj82IBtC*vC2CU{z<594{WZ_jqkczUCECv=3(=b-DRK5xmbop2O@>YyF-hBbu96sjuR$Q{N27yy~9Dh)6p>8r(#Jq6lTO5+kiX*M6uN0HqQAW!K6`!Zmr_MPTYU{&}{fUk4jH0OSsP#d$7sVp#3Z8m38OtxPka!CzJ?WKZ;&aqA3P8{oHnc4msJ1yhL~O)weD_opHxnOgBw`1`;v=Tt(x(pDwpG1_5TQjfwb))7EW^VVrAUwqNfeV6?s<JB`6Su#Sp14ojr@C)?NRoW?Zj=!MF;s1%EEDrY3qddy92R**8XhC81g^s`?^_^)r`#OHx$Rvs$XSN(MJ{}$K*{T^QbYNqt!UXX-4nIPt-5wiT$7|9u^+AA<{`WMN+WZvX)PknmI;HNnnTyH>(MuOJrG^M7TkA#8Ey587B)2AcObze5wfHkd0EQ&Y^+<!6u7?4AFZp!|TUd(FMm*bHfZ>7fpF5@#{xZP)@48JD!!DE~$5$6+zv4Ly7=hy%Z#}^Hc(;4HN=oaW`&L%iayH+EhFFfVfZ`pHzIp906Mh(M|;6P>QDr0hk_BXfZ_K?UUnXmjV)g=F&2GCpkntYnR_23>UGyQqfgM$SyikTp8;#K8TP6pljcrk@X7!S%y04mSRACH0@U5ScDUcQl4vqx=Of&S{$*@y0h1Ad|ew6W&xELy;Y4Qk%O!9-g+k`{OsqZ%t#74>H}_HnKeTa-9)D+Y82vhWEb(tN;8%M-lBH{vUUy3s!sbd8Z;ZQE)FPLEJFVjk>MPd^&ra6*dBvieq4`4(<a;Y$TTnyz!;D?*i>KlxB%nWv>?)kg0B=*kh;6^uGKTOXw7pHmkH8gfZ^Uky8cCymz(4fE%&eU%nnWY>b9hl9ni($QFPnHrpFRKrQ$4W9t;{v706|qG>9!+=HXr$5R8E(X&PR`FFDWW%XnPmd()@6a^$Xt7>LGz%7ZM+=tfOjVd-V%83cnf&)nT6T&%wweFkX)ZEhA|@k@e1AEPx9#8N$dZN51Un+E5r8j7-t%hvcf7QkM0Xndz_7yVfXN-ex?1=>V&yz0>ulN?tf96j6yx4ze2iG;P#fhsTmEy%_lpy4%X#A9!Utm8}$&jjd_i$utrmtmk<+fBfnI~vScK@cEND*A>bwXN)qwRaF>{OT1}-j6T|D%?hClve_^Bf=sYrvi1^(SU!7zA$J+vg#v(A$l?d>-<hpyQj(1UeoaM@(XB`2>m2~Tw7yB#@z&_+o*M>)!-XFH5fxyZ9<0D{+^Kwjy8&LWTqx!daHgZgI<_s7yOD`)j~vp1<c2)moXI=)q95`&o#b8u~8)z3u><GmQuRe@n&DX8KWI=k3ZOD<TU>W0+`nA7-lsUPTgtDYOIz8gIP@UKnu}mNUD4(o+0=KN3)~ERj2xfOfp9u0M-SI#7v<D-M_BpD2VgQ1yAZPJ75{2F?`N`EQ+AGcO8m6AY*8?4ZI(nW~E}xFYN*~*Lq!t6jlpsgV~Qs%7*-xP;pacLBAHw(PiSbu!iD$6#(V|?}hY@JhBx;CPu!xSlz&Xz*r9VO9F6K54XjPwywsb1|L}kltwjX=IN-z*~R^K#mfYU*+?b8zP(_qyj0}beq{C3g9|nSg|nt&_KlEgJ$#(MYQ=&_)dMOohahi13t&q2jZN9gguhpT7OVG<*Y!kV6m(vL%TC+Xu<52jV_?l{`<}Par#!N5_Rcoid&x>aOL@T)0v*=J?ZlXOj%BHD!0fh@PV!@fC&2>_T22j#`-BJC8<SIWb|gFzYIWAnx~YlM@jM8gP&pFyK!xQg^jBn(5dcC=0b-A(l%b!`$eLj_yI1LV*0uIzVC}<`F4jiXV*om;IU_Gf!e_$zAM996j{-W;>N@Zv_0(5CU)u<{F>rC<EFGWhU7+`jTCwWd5cTVx=~r5FV8^UDHy$F=jQO4sNhZzU?>2VEz@Ys1D<xt=WY}Dj(%7|Zr2+q5_&SStP0pl$HCs+l0Kv!YOMfeoa$fn+%HT=gqyg?P6jBh}mY`=0EmtNchfC;(DZ6JclY8+*K3eSDc!LY~kg=@&8Fub9{`Q@2ihMNZM?LTNO)5KObny<8)t|Y?i<q5YiawCOBs<ZZQy9B{Mz<n3zcLn&fr}%LfB*H*RDx6kX8}D`xep_huQ2@X*V#g2)hCiHbUHwPS<IxuuVxBf#~xmg_v_-&v=m)(Qhb&p{S#1z-AEs4&?2`mbH{n#h)2@(U_>^4-6F%NcQ!1D-m%ml#J}AnDXP+*S#h16+4pQ~-Z{td?%^<N-N%QX^yX@&4w-`Fc%t|XG}mkV0d8H7N{o^ViK%M@^o8cd(Dh9af|m!<+xkFq6T6|p#k<3Vw&t=&J-e|QoB?62R93yw^G;3Sr1dJF1sr?av4cj_Ztzt`+S~>{d&amiI>W8}R<j5^GU2BlWd0Np>S3M*Uq@U54Wvtb&$FZIF%x@_lrcQ$kvKNHUw|21)GwVN3r|)s2=CV6^H>^X`gLfB0jfxcZ+7FnomK;%lR78q$cVT>%}(7FFKL(5^WO}xubzx_vz}M?Yg9eOouG>gPf>uqcE6o&fv1@mM&=1{O4_yZt*qTtvE%CSWOh1?^**Q~i&46OH8VK_bv1hK{ggImS2V**w)4^ATxRlbE<-g9P)g<!8I0fkOK=TSw6lYhR=?w(5<%^c8DDJS>4F`(gJ6;vxsoru_n?9vCrA6^PmK7}Q`!lR?W^oRk_><bpua$|s_k+yLmZ#5_6<t(P4s>EsPf6T*WS22=0CM9j0|!4QAB59*SvxX>Usw+4n9*Psaxio6m#xG4VFxKWg-2aUm;`Yj_idN?y;R8<uU_M)iu`Sx`(p0Z;s1WbCFfoNffQbtZ+TY9Zl4oC4(Jmzh24JzJGJ>WlCZ`WR+ThKs5W7D7_G%kMT;bp!WHYi&s=uI)t&psrdQ9B#PxvyOu!Ehys0xfqu_N2W^+;j`~h4^Ls(VrMfg}wi$o4z@AIfv|}iHH}}cLXeYMKT;Ijq_U1(F1wP)KAb$x>hq4`9ns}8vYtuk=`2xO}z;wi0o0#DF8Sf-SNFV2f!$>UP8mOJHbJPXAGSFF?DmtnZ${gKGAk>N?!?y%(pa*>k&WYC*j#UuB2en#UIr$od+8z>(vF^@8-;}d$8QgNQU9ailSdQ}xDIl72vkLB-uLSemT$0L%C+~b(U+4M$(FZDMlAjtD<2Na8f)phH2F`NHg&65jue8$Hg1d@KI-@%tHZ|v79?hnG_SynPgs@(RIZEsy7OW4+92Yro=9fMc%7ltHWtO8!eE>e+7%ou=L^sJLH&?qG@1P}E`Dhjgl+YJUUD7R1yV$a#1(8w*y$as_BkeViE6Io5%#X-I0h(tEEive`U;7{8$|q~)j|I!YmCX!6KrJ8JO_2oZ1SPRfA&M_q4FgvCST&;He}h58s>c38kP$c4>`Ld&)GV^1Pn6T!nW#2IwJ#4}9VF-l<Vur3KSVW@$tj910KW<o>8Epk)XYH`L-34|{M?Va625J?j0X*Qt5F+A1<;nj8b*Vb78D=7+;VeXhlY4>AtkI~-<~Hl+|6DlMC^y<aS&nakL+wzX;S&_ecForTV$Sxl6zaZknu0drx9*ms$himXZ(&J#|Bhx(`p(JkT+F8!)eVV@YT^;;>vw6M;`|~3#SaBtY!TI4`a0wh=Fh|qljYsNE!jnp9V7<N=TDe1(^P0d8xckfSzwmO+9=^$O!M3VIqYP96*r(ev;pmF1+ea&im8pGH1X+=2Ee&9fyj~N@>uk<S|jWRModDm$$f^AZIHOcOx090t_6%8Uzj;l69}Q^ZkRbtLD1`${{X9X_pT8RPCpz53}3P|5uv^E?vM;&t**zFqcjo0^E#&S`w;*!cG3Om3AS;KcHh5y)qeZXc)WNu2SL6A1wb?wL)1cVI00ER8Tw_6HiBkva2dA9`B1pm%ThpEK}_yNm6{UT3{#28uyN9h;~HZ1D<&S={YZ;B)Nd=R=d5XQpfK*3JKXlXqD0y3r+>4tKKI4!{FKx`x7ff`n31m`*eq^_yK6$`D;UZ?Bcz~FF7uxbz{}L;+QdBhsZkN{IGzw2u?^Fo<o1H9GY>#h_`ENk<gTwYFiBGJx4fXU17Tm;h2e)5%0UrP<13qT~BS7a&txSuP_d>LWrZE<Y(usKx3OudBqT79SrwC1=fqsE;Y>d35o!MI<k_metTaW%CnKxYYX@*1@Eku5pK(ey39M=qVa+Nm#}Olf+IW_usT!;h{d;F|KW-ya_yUb$3~k+ZWX$uSl#+1!ILZ!5EEpR#(5SpX9-07lIazQwLvYZZpMa&eO%dQK?Vy37}O*#KI|xVIQ*IM%1K0_WDbX{^g&6w<-$ZB@IU(jvqH&<qOO&LpWg_2>rZV|(d3P^;h>D69mQ5&<75L=1Ou4HuuI`tXbex5?n?RSW=Kz*tEF?nuXTq<3O@;X$oqD(etvgoX^)=_G3cM*oSZp^Dsg&Z0qU9cxxnV%7|EZ14w{8F=Ibd{;;`VIRm7B@bF&eQF`$YgnXyS8MXFdr4yHC|q56Ws?jxf7{C-6y!iVI1g3KtR9>s7=kMp1CfZdr9x&Ilp75&m^<7|(jvYePKRb~c;I#FEBZ#$AHMh(_yS*Vy27Y{~D!dOlHV>sAH*z#h9?|gTEN6FQ9>i@l!ZCjtf#GHxR9;J!NI*Pl)dGoIOx)qq+ca_IX<2nJ6JN{j`r5Rl}qm>g<8<_^ff#Ie*e0A_S!6grH`AuBV`39XB;%Sm&XxzWVC$Nh2S1o<YPr}srYal=`2$=3e6qmI~+MB=%>re6qW&+nC#TasdL>1%)7c8z)f8=EWLU8E9okW_&_MB3va+|dyzK)cNe|++D3XJ-#BM*u4foBC1->WZ#myzu(HV|h1<!5V19l2E*VAf$(Ju8r=^6A}zSN$t}k|Lw3AiIQy**6{SPC*nXWy?<ZZ@}Pr1thx>Rz8K81X%Bfyu)9XQdicB%y2Ao9z%>27ar$ER8Pp7(fHG<8m7`{*&Ns>-rof6n|S6mIwINS9Z71|;IO-Nh!+^t7B3@9d8%`K`e8C@4c;v)dsvRquY;(E3%3(prWu;p%-9kk^oo~w76(G;JD^&briK#z?h11H?E?M=0yN^`iSDR5vD*l=Rk+Rt!`J#Vt6Ou)%d&;-j68qCom`q{TR7s-S1A}g19cS(lW<|S&}DqiN;>iiTbqE}07`5SN95pN4y%R8W^gNj@oCaYAW5rp4eOYOLCz||q8_yPj@3FctlanB`+^#tW_eVC%9Vdn<&ocoY9GfmnT#^nxi8rG(|K@BYyLW=3d6DTbTFNb$M@5{yAZ>htw7(~t--T(+SfC_Za`XCQ^%&w-ijnlEBld5Om8xAPELYB52_|WN|t~XN9wLxGYc-enh^~CR~$7FO#Y<dO^6&$<>Oezf*7IuAgv4W+D|N6W=8#>R>ooLy9`_jqK7SFKrDV&xp=I=uwvW1&Zmt0lq_(qlh{G&;}wjmRG5uy|C_-)e}P2Ef@LApOneImjz`C(%vf(ufNC=qa`$1fqLKQ=LiqKUj|dd7DI`ZPP|P-oRrbFXB*LPw!H`_%K2`ZuygfM}LL%?%P~xHzt~rhyGn;u56&JNXPb-l$0zjm)Las<o>XKY@mg2`%ES#i@J1vMKxdB<+!(tH7LryptWMj9m?x_8B-i}XDvOR9NWzxPi`STkwAQ5#t<jBbN5N>A+-`7KOekJx0({+%d;meu~u;L)j>mgd`f|+>W$O@Y!$XPcA_mJ-Bqe?h^Ad!C$k&_E@@+Sh?b|^FlV&a(Cz$rg7PFj-O7XP6d;!?~%E8;sgutYZEZla-ekNC4Kwp&<ObAk*0u0o~Jh81dbFZn#A#?Tz-@3ke)uRe#C1m(hs#SAEYiwW3S9RRV7#>nW!7=Q>{`a0TcjUE3Xo%s(%m8pM-SzhS=L5dFghuEqC*NTmeoR)T2#S$;8P7_EvG!bEypZp~HqD(}LRNIdq?=7`9{r?V)14J}4rkKdzG`V&JSRJ!ZO#d4~IJ&!kLp0XU_7I;OZ0Y33#Oi1Kv24}Rk`R%D2upHpiamC&!A(2f3F3b-O<MexW>h$5(A1d)EHWOn$RAg!9<`G}NaJWuxkl)!jsh2n^we8{?EuS;TnZTLduA;`S+WFKAmB}yEx{xLpaUO^qIw1Lo%O`K&95k+(5|H=%a|X{6#{O^qSeo12MKJDA0$PpJ9ShyVP<LH7TyjIMk!7E{nWma8DpW}We0d?+-8U%h1FyJ;nYD?ltXR>vPd+8+K@1ej+{(G*6_m%Li^_!3Kg;$SKP5a<n6KGlH^9KIswJjwCp+?47B!}EnxKK33ktVL`P82Qu5<g4eHES!tx3rI{?n@7yhV3WqgX4TG9ob#@by4Y6$IbC=<tw$f3)xPI0)iBXKMbyB%5n;?KUE{RO2XqmHgZlWEC7_7^SqvC7psu=Oyh58+2V>1UXEYtk?%m`1>ys&j$?W{dc%Pz6@GFa(*Q;*b`8Rfd%6x;&_PUlFr%m#-~EtcB#(mf&EPcZNH&q*-*AT72wREW?*Uv>5J;%`#5Mw!x1N4DDlIi@7T*`e9A5PK&q)OxcRsH~Fh-;DuHuq`>kl%)56Ry<#lY09pdz(<T(5U#VULoYY$m7c7IUT9-zgh@!jn6xRx&;{L=SP}my&r^@CGS_<^hfjUgj&+QH30p53yQvWfuEkj#c5Mz8IinIek-<hK8K1|M^n}{5D$YBm)dD&;yyz*qDxOe5Lc`A>mnhuC253V4Mwj=1!X3ux&W!B~XdWf^<BT%e(f~PjPvG?hv&jPv-Az_T|4G^ZME?j21u*+r(3Z7jN?g6}v&?CfXoWIm!xYd%)a6wJNs8TLEbP9c4%WV~_2i90<j9|28#;WU1G-Q0i>LXUTF@z?w7cec1k*$IgrXIm<lQ~bMAEoP48i-N-Fn{JF=OIus23(9>GEJkeRKmEH15R4k=Tv2nGxuFFs|E617j%%t3fRiT0K#Waa7`IDo*s}gq}|w?8{a!b7f@~o{1NYRrY}DGfhB2Kona>tIy4yyeCh&LBgqRIh%;B-DwAd0h=pDu^O*A)0!rX=?e`I3VbDgN#J{ba?~YVZ{-N3!mJNhbW#Ke&cyR|U`O6meQCMU6%$EyXgl0IY89y-!6@Wcnm*U}i#tAD=Nl0Nw4(<?_jG0jMUo3YgIMkm&Hqpmu-EUs9Bl^MUM!$n5QR{WDC84L?XFdH+t4vbYK6GxINN>IjSHLlvE)tu}i}`Xe*vhhh;hKl_yy&3y2g;N~d!ZCX)QenDgVTU=+v!T%5$7a&p0k~v5E<?^G1|vQtDaW4R8cAvNV%S{oeRfo3w-L?NiSjZ%0VV9qSq$^X*E;c?x}jr@b(<Q(NXjQ0#IzH04%#9Hulz%D>8K}?Y9DOY$kOTao;lRh_`5Z4~BvlSJ;j^Hod17C5)`W;^>!Z!fJ|Quoer%r1a?ccQ;zYCiAP}3N<E#hobtKhCo}Ydg4HG@IvvW=kENrJPhkX1=Av$AnoCMNDSNlsVDkxSbs{Vx!?|@39*SaYV<yssXSI{EJ7W|;e+Tq{ZCa)LrC$8{>oH0_*7>F+;vPCQH}E!NBv>y)>mGc$RwGsOlzXj!CTuyxKZr!$ivqn^BEHG%`(<0{OG1=youK(hC8nh6ECJTsrU18pxhnE)#4z0iMaf1x2;G}y-{Z!8jBxnmN@8uxuyJPPKNMKI-D&z`~?LgG;mlhZ-e@*B_Wi&wQGNxMXVb${WFeLVATk*;?cbGy>iTy!ZI}_dCUxM)0vY7h?ce>7!|RiIhsnOa*Mbv#=q?1zDt^FzuWo{el_9$3xF%b_8WWFd?AFiPTzaesT5r)``-e71rGH1L^4r)Oirvx*`;KGcQ#ntH!V{PI-EdY--FQ$5ssc;im~h4yq!f&$*9Vsper@9%i~mt)B{qzhAP4V#n{_j)vku)b|OrpAcq4Iu?a(ek;CC0tgeZMe9^s*^k!C>y+DYvDg1$V+>@5kO8IvX2*K}~Ght|e;6jls%B{f*e!1n>KnVq2gQ{QQ_K#^Xv(oT5t5gP!Z6x2pt=z%448NnC`g@A4&86TuMGi?)=>5j2B#Oae2@aRb(BaAvC%sSg49;*;mG(C-w-;Q+4nAa@1}m=a@eyI4tfEVN!_c)NJEg<PCUf$wkvwDL@c2QDZf0|o9YUT~!T;bU-1D>djNdY+;z_y1x<$(xt&3|AV!>S4f|#3m0DE^O7n2-Nq59{Bi%`WUX|#duDt#!FsExgjf@nEkZO>|z>7YQ~L#YDHM&D>lODZYM*C%<>fh#ByPBNQt;{Pv1Q8Cj#+X04%$?3*EDhaH%_DJeF?b`yp7&qPh1+6^6PW7Uh@jd?#>mk~PrlW6mkpQ6-aJ7QPvZ&`8(W<0v*CmE`_9y64qB}=2ofT0DHb|GgF6>svosgUd;SUp4V2MeOA{W(ZB;-;uICN2<y*4uFNB1Ub<zTAY5q}^a=5bP|ertV!P@d$Nem+XD?LdhjjVWN}gg>2%X`a$Sm18z6XS614GgtJuD8^>v$bKbTLNTJWWV8qZI)Qhj;yye3;8gEm@SN*aWNjUDCxVpawr+>rtBiMz4Z<4&TvUa?6*+6GdO4Im*-uy(ryB=WJaU#477Lz(@a~Ek^IN*al0gxy7Ve`~;A4E;lBw!1vV|LQt+gDot^jb#Kk~>EbL^>PmJ17tGelf(4;jAV)&1%O<fgm5%2w07@AYxe%jYwWHsx1u{g_6{#u%NkP=6kUshSHim@Y=XXIs*&2LSTwK{XFYW2wpEx^e`@g43=2E2mC~c^-Fa!%;tUrwD7ONb_*!(>LH_dQ3AxMDKQ>YD#V+gLH$sUq`Pd#LR#k|K*bON8I$5h*A}+6P>PV^&K_s0l|U*N@WrkN(Y+}2=UJ6aY(oXpLc4W#c4c(p~toCx`tu=EdyO$Mnelrsq_e2w7jQMxU3-pN%UJ5T{E$(6Eq-Tt|B__Yl5>1%ZKC}JK@-cc&oWj*Yg%Q$$N%-Gkee8KiYSgY(R*e&FF)VmVJvf*$_ZqJ~gm&rg&SKu_J17fB8hsWCR52#KoaSg<DI~bX;K#&jJ~cnk#d}+&){)b6*Skm`sGk@@mI=kMuQQPd}WHg!h5-57!qF9(7K#U8tALv(s#6EFuoLJxVa)ZL$6uB#?}t5wNA-Rl|XcN(&%%NFY%g5fo1@c_FGrp36i4s|c`VqAeCSbz6d+smDDqBfej6seN;?>4cyKa{r7Z=s(xM3lDq)GZ-iadG&fPh|&n-Cr~JbA<2Xmicm>bzUmWVj3~?9`1CBCr0d!?IRC+DvyJo!_$?2uva><y3?wKW-|<>u5w>%wMf&vP?W`23jCP(~D-5>}JlBpu%k1H{88?o)W1cu3PYy>zm1DwoJG?c=;%XX7#KDDTg?Z;P6SAT=;4^D9_JbfoBORVl@-EG-^&(h?wyR>7Tsy(sqU2z`O2HJ?=7?Ty8B~}US_2IwsD3CQMgUmy2S~RxlBDyLyE)&GMmm;Sx6l{p^w1!GRV0IYeh-JjyRhKMqSfigDqJ<sMUp&MfvFCH#4?vW2ufh(9o%?j(psbHmFiUTbTY}a%RVM$oKp|>v`{6KV5Fa&YiUdrZGf5sLxyrRaJM;{W=GSnKx&0Q%_hPej<FIY)>tf4+`oAT_001o$I1qQ=vk+Zo=-ROSd82_EXW~=7HIe>GQy+;L#-CxdblR2?)?@+aj=mBTTKfG%_zU3o#X$^YfLWX>G<{>4z{0&9V7AiKAPTl39GYVEeF+?J(^`wfHj*;2^y?j6kpwWTtBx0J*<Av#Ajz|6-%cCE0HTmOcg~EMlZ`Be$qD)c}t~XQ%G5QlWTI^+Hg4lBiLB!Qmv!}vI5o5Qg~R3)zG$H`KE(n)Y0^kYY$=O`s?RP;#i-0yJ#!Y?I1J*2?q1s;*;qfizD*$%uPkHFwm}2xa_sK*m*l8Dj~H6$!)S?1sHtJxrO9t;98Kl#NM{so`siZZ*AU`{;S~7Pc$Hepuchp{9lb<G-(K>G#SH*&Xu^34n*9_C-~~eV(XYm2)&)Cu&~?vMDSS2En$gz@|Hh4$4G?{53$poEmLj+F}d|d+{ey}nhm!8;6e~;yA5^4z;M9$sOi!Y;4oe12`q*A$2l!4zIC-XD~KHWO_oWcpHSup&c9H=oz+KvD>MKcen2y8{<IFPZNR64@e-ddY9}}k4(PEift-9;6#N@4)1ZH1uLBctfWPP9P`eGq{)p-QZvxE%*Sm;a<+I3S&~zEP?6F+5z@-8<O}pu`=?<GAyms(tf!xNb`SXVN7s1k$`lD2_*B$hxV|F$NJMzIu(xdHN4)0y%{z#la9#tfua!vB*t6w09VHOyeLMsz57Wf#r44s%J!AHdSDubxkCe9VZO`Gk(p^#(}Q6wsGT_sX+|NfY|@1h7edm3mMXlOvfr<Tj4lz&F%+)Iqcci)LBjy9iO7ufk_>M&C0hzL7iGW(2R$m^7dWF7Qoq(O5fxRH2l#G^jsisr@K52v^On0(mT4KVH_BevXgm$>wQR%TIHabqQSr;u1f^9=vgjz@wIUvoJ6IxDql^Pmh*S*;fsTZ-N+DuGfy-Omo*?KEpU2telGTG8cX4FZ1I{OMT}zM`c{D7F?rb6OMSMR=L^Mgp-=)UKt^rQRhK7%(|FGWo&`+yy9ECnJCrvKZ<-dLX~%V(7o1F>}0kX1K0KY-Kc00%(`(VfAm{c?kIex6k}T^@v|s{?`g3jeCf?Qm%dFQ0zi7-HX6n#y8F!F8$&6x0m<92{i<nYJbIe>Jmn`q}Q)nNiyVjBC=}!4EP<*8FItW;yK7vqp58e%00HeFSm1_M7E6R5wh)|;B^Wo!Ya>1(~8bW8kD!9rG;QTD2bsXC|iV-rak0kGFnE5?;1WwdeGHnn9e5TyvU_0uUeTUjB&Zr!^I?*DgjtEaG62Zohepf!OE+AECRf{KRoN655e&fP8-^GP&EoJ?ZbHS2Vo`Ht%wsa#~vqDjJAaN3K?KeR8irAEWt-^i2yFf!wEGd_HIlARyle(Ey~(zS4QVN0o>p_U^AxXsD>REQqRy~{@kUXrWdKD<}*i~Y=nJ*R|>o5?q;-u7AUj4S$RrmxCIX<k*v>!iN`!<H0#p-%aFiiF@S=Wtd#A|hYdkYGI2TO>pnkvdG<MK^wWits__$7td=w?Dfx0Tuni4aazC87*;$}-CdRMu9DCit2O)GM;_o0kpQ7d}AV5hkkJ1|-pn9MK<g{RF2na6u@~f$f*0!32S%7iuEt><^?sp1urKU(cLfj`Uqk!+cY@M@0??}S*sXnn@l#Q}tw?Qtt#;mdSjk!oi(<|rjzI|Mg2n54{X~4Vb=9;Gh4=oyHM0%<6D$o~IDBiDO&j#DD6I!O+WZ#T%Qkt<_VnCaY5xUBnHlfFI{|;TCk%>^Fb#N>t=kfkz@x#p&l&4hf-0@rwsNm~=*T$EWha1nT?$YZ{m}BfkkY4|&Jmixm^X}gFBWq&QP$3#eqD2N^)JmQWPhFp8cG$x7G(5nU#CPu@O+~-y1%2+k{?f49MJ&K9AToIDJiZ!%1lvtEND?>VT2#!Ewu2u!+EO>z@xhF@{=i_PR(r^b+6)T^owZ}p)4tJKPHK-bE(D762hYMa?m}|X=OM(;TNWLCjCzxPq4n0U(#0;pLzI@_V7V_|E`zX}bvzC3<UtU!yl$~9(5BRcr(Gn_1-s@=j=~ZQ8oVFA$W)1SCx!HWPwieBmb0J+1``+<$1@N9eiWFI6?q&ERQPxWCk}J-Qv}4IlYS!UAAGF04GVB~vm2m+%@}tmBp{1roHdoKo=82EOrOizOorS;gp5FXwI$KaQHx;b>#}i2g?-TUMiGWAuHDo=6K#`BvT&AiG(5};JHqU@dZ8_w<E|`a(N#3%HH@U3h$1ZK)X+96X}XdlC7>bQdHdJlQ3EWW=IU)k%2L_K)p&yQjP;O|p7CLgXwJ+5n$j-s<0Su)Z~cP!O5N&s#kW3w2hq<^CxTeSbtD=PKtyH@oFD^iFY96Y43AvU5wqWr-2Evg_StGLmX`w{>^R>!W!N>AHbD41WaY{jUdq~zfmq!(2wVyAiA5AE*JhlUpyc2>H12|sh7)@jzW|anL~i1ANDqq#rn3AI9_|si2C?QmQ3W<O>HT54<YC1^czmEMDnP?{P=W$0tnJAJFUA+`2XB6{$oq@}!Vyo>bP{)N;}*sSd!WC|LZ2{3xY2&wYs*5@Xf32&w3z7%I+@^m9yezrX`i@a!cy${#r8ZezP^e*Mm--0Ch;3&Gjex*YbD%C7!si3#K0jfoSitqiRzR;AqE$lIz*RR-kCcOSHB{H^MwoO&bJqyx)zE7{2~q)_<Z1ko~pBBOh46o&#bQ8I_3jVCVkg7Zq$TXJ!_HUeMD~I<jU8hB~7MX@#wZxA#a6q@IZRguV}QW6<vv1O8}6;z1tYF_nj3Wn2I>iQ#Cn;#6_T_HPz`fPl@KYxi?6mn~EjB)KJ;USgT<?bG-fTNQfnNMn0s!Bh1B4<wAaQ9w}9p{oEjAr4iu}i`HtRN)EZ#lJuAKVXb)-)D`F3U1U6;VRh~<i-?qheP)RN55PYYa)@=m7E+-hy?v*sz=3nFX6&!1M{oRnE1AC@F(B^%M5d^7``2QPWNqEWzR91Jb8szbK{z-8sxYcO4hXnuGkD7E5mn)nv+n5MBf?2#eAi9l&^#B>xWHin+}^UDBmpQ8dA>L?F!3L;K9>oTu<9LdH9Ukw*H7p~uxlYozwj|0ycsI*0OgD$?10fVE|bO#T7*a)9c>OG;k?OvZ<mT-QMYl_1y5ZA8e*;Tdq3xCFZ0k%(=W(;4%X^Gt)Bv$Z>6obBPX8k6pl$$J*hun;w{iEU<M<EpMYq!Vte5|aN78xH6WXFwbj>7z8{6a($4$X5Qnj3Zw_kl1SG$yhwH6_H6rt<(UnOLJyHWsrgzztnX1t!=Gspv!m2o;|Au(vQEfo$;~8K5iRiURYgci?-O_$|1lTYaA5-wAm`5g*!i{Q)0CFQKl=}aSPD1#w_Puf|{WC*_g#Bn5B#R^|z&-tp&kwzh7r}vDNSlLQOQ5MkqU*>hxo`sab;#n?E3~gQxs<DUyhClhfG#kxGlk;=dN-eD@32w08Q(`b`1ECe^kF}1k>!lqC%_JO6(0kFZ(WgFWwMM2lkEuddbNl%9M>zh_o@mxUB1gjR!Hm@Pm#}C<D;$Jig&{kkW5n?7(?`JARxD@z1-r*%+K{V2IPG##0~3i`&~%bt$M_Wc`&m^GW`owb?3(B;A!(RA(xQGy-_b1{n%z;;ho7PKC&mr#2B~4Ba>J5|Dt4e){d52o((2Ha!i7RqeN5yr-`A}VUDUuXE*7C0yp!buW5ndcM_>kTy&PS()VzthVp}UI!QUkMa~Dz!8)BT)C`h^jd?}ef>+vPjaprj>7FQf+gzL9KW&gTVXf0jlJ3lvMP;L*GP@q?=i>N1uqKu-9C7Wld;bnU)~f7&<6-P!F`<!0a!a<{x!c1F;y{|{1xrwIx6S|$?(lp<A_*fyg*!TJ1x>KfBx1PhDvl3I<O)<Xhk**9nJ=c(i;X7EL*)-@ygI1imDrSw;JlzT3>5j~4&96PNG<c^9Dy3dfm3s;en-DuT7m4HZiCKCd`aWpr*E97V~6%z6{$B(?8+%I9(+0b<<!actS?wi|BXlMg!BFf1l}x$3LXade~S~y_<0ED>{XeCuX$5>1Hj8042J?d9g9$v$W7N8sJM$Spj)O17<U=!)~x;tc?|WF<D}FBl%_%`PDx>|IiHCKE3Jb!k)|n1zL`W7)gX<h?a@G#pt+U<=mUB*EaC;;6?ooeJZc)Ar}7*W$&5lN(6JM^9o<AVFQiIzz$iAtoO9&;$dHJik-8_dS~$Dl#c=Af?4J)-QwT?+s9?BsVbYTc|EeT~a^uW1m5U({LO=$u@#ZHG1;5rd91A8-3_Rnh5HS~#IIFqY>!@QGv1|r&iop+_GBmNP@N&%7b1Hg!5Mv^Y7!qNEpG|Z(m!kXANk^PRrI)V{Cx8hdArTHlQr01`OGGA((uR#n{1wr%fq#R5;B@os!P^Y^j5=I7xb8pJ%3<geYtOJUN<Uyjy|<A-i|HRX6R`|mr%_o)&FYC@9lx}TkYfGP+%QV??%G+of0x}-*Jcr_7i~)p_^cVf5t-)McC{f}bVR_F!3o+vBjJ&fvWYTQ>oc$3WJ6w@8i_t6C`nREo-y?noCarBz9R=EkSqz}7ViT;@L>?to(dM+fW$p=sOtYbH`rZ!1!ad@LoW0OCL~r%3ELfg5`W_;Ai}ASY~Qj#e43z$C(M1N1!S>t;smMR0>f8nN6ZSDa$sua4RL;*0M{x`?B?5+Oa7b`n?FMN+lr{V9sC;lg8b<^UHhi1AXc%!^({@x)5hjW$t(mwlKPe+c>{{xZxEi@{pNBc53zy1?4dG;7%}8Qc&zS}k2tu3K(J5EYO3r76>jX_Xf$3!g)aHd|4Pt=TGk;Q^)RiXE2DRaPKub)8Mbq+c0~>u%^79a(KZc{w56BN^jJT_{7xpI%s}7y?Dq71?xSqz(5@r$I{6reg2aT2u+)m@35*G(OU|kbm6s&v^ym0g?<-HV2g}lXaq`>FTe3dwv9Srs8aQH+E&DZc^`+Tb5VyV<LU_nzv={Vn{!I}7SBvVRBSe~F>g{9A1uQ=nHTg&-Jskon@8)AR>ed;j{T5J@j$+Z}G#1X|F+a_a;WDrmXk$p{gNkpb*8z1qQMMUjTO5rFWWtjmd&s7*p;l*HSVJ^t-C?`QS8Q5<n2ju?TZX9ztTpmfpc&=@QYAc2#gz~2$j^msa>ANg!fdkUvVJG;=~lzs?P9TrCbf`^C{78elyOa{B4y$vY9GzMF{X|3yiiPe$xOzDuY!E9B#E1Ck;r^7-8#D~#X_ypYU7G2mY@e|{2r=Hx_G0YE(=cZGs|{55M@|^+|#xQaM?ca+wxyrvw&B3fx!>=Jxx*n$YH#B&-=B7rsA!ZNk*_u^>AT5c>zXw{4h<psQMSauiJ#*`2$g@Xgvq==4Xl&J35+I&UF(q&JRLCRe%yC?gk=eNh6g8`nvN-&xHme5ym{aCAQiU;#y01a<ifvX<52W*X%FCfTFv7%Mufk@$n}gZ-b8mb#o<XmvG{+4w4F0ufk;7qb~*&zFD;Z@7qHP3k*#BGR(rzOkjXCJ71|K_9DbZD-&J#Q}1yzQQ^v6ZQl9}BgQ9y=c-z|@Kv~>hiPU0Ap>Mx1N!tpD?{*1hNulJl0^eajyt|4>hbCEJu)-(i@KTuufPj!I*piKW1SJ0oA8bGd^PPSN(j3*ZQ3cRvNs_)bw3yuhX;!a0i6P)0=xnbvQ`!&M+9H=s_Hq-a8%u-7DVl$ODAb9zF4N@9l@L`B-3Sg*Pm+|yIs1qv<~W95CCbT<x7j+WjGg(?7%IY9u5U*+Bn#3rWx(O)F?z1&`Pw+a^UWob4GArR2DSH;WWT-$RI#_kYTWySS-`Bc>zFQ3ImXyx5v_=DC6J(hK0+dLRreWm>U(e(xxW;s_)IpEGm<U8b%januvzMWDs$C9MMb?tHNNI&Dbg@D|XinrBBvusE>XoELc>`kdyxY9fYxYfBV-#cP_>Z3#-?yl<wWX$IKS*-;S2J{2u$Gxaij7q$%AbMY`Nd^lgsavfm<!6t}Ep5?y}3`->~zJ8sKIkugdvmEX4#N?cfxc*S3Hu)zt%^-Ab2iE&+8m>oF6rNosI=<t2Rj_tSNUb{DuNQ;E>kW!JbTgG4hZSPqq?*7Tx&$8bu@t2)t;!@%ue}7@~`-|<omwVEZC@U0+Lsxt)l6~G1c5G>R4zD6zi|?L!-R`!2uSE&vC6Th0C%^I<E_5y{Fha@e_uk|0_7zE#M2GG5Ug+dM<xMD3N|@n3--#qv;<oho+AD4wyL-{S`3gxUM|5`UBulccQ6?A`7Uem~+o`!Akx&?`2c`p7NSYAUhAd;LBUt*@T9H0vq?Oi`J~Y0C(yHn-F{ZkU8*N-G*;FZm)AYQQPP<-Xg(NbzJ>%C6n`7SKv?jS2Dt)b)Yi2GP5K@CK8052y7P*)Xi+z72UW34>XfQ#WDRoY>Vm7f^!BirH@<uUH@ktO8Ct9s02F4sy1jlRx5J04BePe^Fw0Ta@MVsPC^V0Q*3Jl{jqJn;PS-x{~VG-x%ZDa`KvNF?J7E3KK5Qt8Y7J-N=24t<Z%o;IS(6u%5;A7vYS?RnZ)6g+B?O{a{+%)%7fed7Y;1eOB(H;~`z%c!MrjN$b#;EI)t{KxNbYdV~R%FdgDTuJI=>^u=HTAf*8RPrbyOqBC{keV~9qTq^K7%q;uQQEDbq$4Tf?{i!7`m-o5!2LB-}bNp#mI0toXw^JhQo1>Oa6+FE9`a!_U6YIaIxZf<A&{fA&0cxUy#5GO<;dLcIK0D=N!UWi-Ed{l1;&c<tXrrAQuSK1!HD{+icY|-MgpM70Xve^%4sU3yQh+LaVA^F>9C+u2>Qj+@n3JhKMw2_fZmE^LUzq3G9g;RY@=JWNEi^9*;-DP&Cw0^Fyi6qFVQEtC*LXp0%-+1*2qZ78xz{T4ybuEF$M5)55)1e2hiK2iwHHTfYhw8(OBK+~sc!joHM)XcNynKJ=b+y+Kng$&x#iG78jBl<M>r#}nz&Dxx+jojMq$tO9*Uq$i3o_37r7ZmLQ>w%3}WH=QO}QJPMq6xFPobI($CyFhKK15i^HJ?7lFa_<=yE{cO{8)Z5x#_@tpbIsR(&!h$_Bbhd=I5roqTA-)YKRdR}SXIRc^Qr1~pSqADOr7cb#YIHbqf%`b6Z_1KhXa8_qoqqZCg5mN`rINLGg8pBKI=o${>Z4R3B=*F1`iSvDl9luSa4{~&CgqZU%&?&^Ec)R-P{;d3c%5QiX+fY2ilvOg@E`7P2XRrIkptzi=tL%pQzR7+FNTnPa|Ca{@)T4Q*&%GhP=IbMcI0xzI9^KM`j7x$V6!bg#>8{H$L}z-P^bT(*NCEk)YFAFnNCTw`Zr*laHIEK3U+arzGiONh2weB#$T3e9VstCUmAL&B=mgu~_2ks69$`Y?E5rAn#Mxnk5z9>F#to8`Q>zq)j!Z4%xnP$V<UyLNurOq3)pp6Pi<lO%EF@BLvYv0~VwM3RsW@FyKK09x&HL0+|vCkSSq3Y*Y;Z(4d5vzaL{>C&u_uHDc7CIlqe`5T*q89Tuc4=L;0bfUf(CKtxOw9gBo6tX|DxAAmtwS4%CJ1vl(9fjdTiJ9G-w`$=aWv5Ekp`tXBsU!z0ttd7QN{lvsuOqNnOio@VFDZ87$hFpwPg{17kdcj_hTch##wh4(S*s|DEY&B)k(a|K0xGL_j27gvH0h(YG6AQF_sa6%U<!<5>V8UZLB~d-&L_i)B5)+^aTuDq!tab)<*6A$i6|0<KI>pQxINSgYlya{@mXb##v*s+@u?fifGB9MI4QU_82FJ#;*xL|^t!kM!e)9xaV4q($)&Lv)*3rn3y*a53^ev1}RpfQOlM}UeO*^~lmLxZP<g;*HvoI92mPdg%jwnnNoo}oe3i-su^_@=Vn_Cy@eE-zQ-qA6&SCRZni?0d<iGw+#sA^Dlu(V=nd=SZ<+-x=;U6&yJwG3f5bnp23G4oq*uD+t|f6Owz=b(G;!FT7}i?Clqmb_7^jfr7mf)TT?Zk2|~)`^Hz$E-fu%hzKcKcA>^wM&rT9PeWG2&uO7FF*8`>z})*ko|xJf)F@Bog$JnX-zCiBVE9O(1|#rxqK-E9sq#=AmS25Kp>L@q!6{Bxy+BwdM+iZBTB1}3pF#7QdU70L|y1o%?6Kz*I2{+xadTYUIG}976&e{*2BZZ18I7&EZ(PVT^xLHqm;!cYM05w>F{u7bm_~5UDO?DZL{|>*34klY#mrhNKA}0bv`Dpka6*JD$Ao4DCWitU6>PtX_|q#W;Mlh^;S%ys~67+CRF=9HAk*GI?X=5gYRY3{_j}y-n;=78s}hK4htRj=da&e|8)=faX<4v`Ho+^?C0e3KfnCw9^Hff-tYHIm%RK|Lmaki4hoT9bTGz`ui0_G`^&{I_D8t=@_F06^Sj4>E?e%$=p7w||KO9{kJqv6c2aWh<Ap$=e{&G&B0KlGz2CR&e(&Iu5WaIL;XZHd2cukvFG_xnBeQedkQ>A2PP*ryjKBNjw)BP^rHt&$ArUPdeE7T|6#h~Adl|cVC*;w6To5|R`~Fc%hwp)d^4}%g-<J<EbGZ*X2J0S22R+8cu$h^cd}sFEwo}s)AM}y`?)An8j-SL>aPPKGZK%i7WD=1;VGtlRY&_U_5Mj^=6vkj$Q!yF`@)VKI4Imi#R7Bp<u{1&+8x0wKfQIWo;DYcdn9w|#seyuwUo@a_m$+h7I-Nv8p)Rf%-^a+rMCpgk2Mz|TJQ&_`^QcBMVjsmYN`fid7D=y}N_2IsjtVnj7=>y`Iz?y@5gIIa{aBZ4NO=%m&^^P}x89dI{@V^YZ_h7C+M=0n?4D?QRaQoF&2zFKtc?dTE+?l1%8EdVOC2ODC6xr)vm*i3>fZbJb9Zd{o#3nG-;tSd)dm3&(_<|HDhP(pB+18*<9od%k>f%a<G(vd=M>lzN%3fLhv}-yQ1>r+6u0i(hotURm3GC!wTtc%M0q`QAs9n2jxc>>7}_`;o4oOpo-p2Os@Kw88OFG|ajN$9x_VblP#orudWGn09<o&vd|2nhz}QD)@>C!;L6XNJ!0LxcIsflw6rS1Poz{ysia4Bg;cz$$k$DDI!JSk=V~apYDd9rr;TvNQ;|NBCv9Wk~-uUf;_VD1sMlr^bXi~;z;~8l!Z>6QE6gX)%k^lst0OMc)93YYjq~T~R63MbOPsBYGf(TSf&IM_)LP!=vDu{&`aljb_41fRujLf6~Usy>#kv5h$u=V&}^|3<w>;fJiz|qZa9nrgCSWW+o7b#Suyc{k5^|rj$fU_;2B@BAm>8*#8PY~XVdhI8@EBS{5UjGku2`6o<8eDQ0XTBVP;QzjRFdp+t)@qsHqTnjADb7fZpSJq%`?R9ey~`GqKqVLux~E}68=#3f^DAgg5m4Hia2b%mogbXqnwZM4mkEIbfwdK|P6=*n8%(D}gxWSCz2@L9(bg7kE1`u}N!@2NHg7e`1<$|R1Hea$48)tH<KKaDh9qW9Qx${iBf8y+)dbU?;Jvfbj6xALpr^CgYN<ZrFnGUJ;iAMS;8>Ol@I$xOsd{<l3^!s>KW8Bf9g90w*?-uJxu<V&jGT*cUY0Yt=uDB*@ldhlxfv1*Au3-%cE%7%@VW|gev`k$owySkMjl=n$HWodFJhDNKcoUa(e1OOpurM`&wzsB3?$06vm5>T5%q23BJx(jE6rsMKqPFz!l-Sj!Y>UGxK<ZBwV4mI=(PB`r(1$!MUH&8Pl+^hM$Q8YAL<lgd+H&ZJyP60qxQ6njw)5fo8dS+KdH5Q^cKOOQGN7huTPfpP6C;11TdshYiKp@R5fdQRQa-~o{qY6UdO-#_Tz~}YyX=>I3+64_2ls!ct5q>6|j-=ACNjIV&z?tcJ(&U<&8uaGJbXbgtCJE6d|l~ouEPCxR)PNl9$+LE&?F_>d)^Z!a^2XRWB2?zDC;<2wNy+g1m_IMlDPIs=`k!-9CiDM777Ph3wCc+)UQL#+bT+8rWaI!YbLFiS!7zgK0_7Dpai!VMp=5Q9>z>X9D>9ojL6-MK1u>u5xNVT_oE&pfnGw$%G?b{%)`N#rW)9zD9$=mGv-;Diun}RXD4C1?-E8RMMW+1!xZXSuYz?zKN6(7-rG*s?xFFG7Z>57~`8D)SI@n=l``??zQ{y2Cb2<slpY=#Y8w<z{Du&jxbP%fHc>Ong5|Xrk@4tY!UAaZ~T?AM5<gDWv=ve;U}nX2Lbq@M$M*mdI^1lazoIhvxxyq<Ocv3cLF1YKDRG4pJog^H`ltwKO6Ec_aSpGPEr$;;hv^cLt$;<^C{(CluU3}{2*{E4)cEiG+)d{pl6xTv^-#$zzE+D8R1%AYrN<Sp1ZEsN$Z9PCol!NB%||h;&1e+U1oMQ$_>}|lMS;3<Vs!P3Mk=cN%hUJG#8?S3SBRpZL7;t$0z~83VZyP8TmKwG$8M;^SL33w`}WM&(tv1@Y6V^Iv9lzD-C|x7C|c{kXZ%f$V^cJL^f_S`km&<9{P$ka}3$Iu5~V%Zd%|2+TGscg(QV8qLpXr9b2Wi*`QBiNfNG>M>`P}KN}zsQ|xmAZ2fs8fM>2}N@ZCDzUwaXnw3q{OpWf9O33$mSH0Q0tLFT*+~9D$RUDA#yCo#h#^ItY2tWKZQE4J%_^$exte1=4w$eQ(713VA0rrRGDaKjv_J{`oG+1f#Yg?mCmurzOfK7+e#B7bx=rAt+rB-;bJ)P+-ertoM<d_O&t~07(mRkjQ%k*l+z87u{(*8Y;wx85l@ny=%YA^5^*pqa3IIwdMgeu-<5}5uOi2X5!QPM?WHbEP<y{>8A7SFG@M*cxOK)LgWde#^U1GQN%ili7?H(lmWd=93^02Y`kZKb4)Orr4L?R!3z_;pc`?mwU;Xfog6ze@tgFjFD2tWm<;X_qagck0mV|MZ0=K$E@v2zJXWXHb6ufCbs;ZU8UsL{Txi#TVU#UI=_t@5&*g9{NszdT~U?&IsOqh)$J0e<3MyUFo~ts>;QoRR77%%K%mP-_q=au9JZGgdT8%!MjOBXH5E<Zh(N!4foK=c(6XToG#88ysK7j09!!SqQJ-tYm<_L1$+=(WGSN_YvFjh!q~^m=qWE$Xei-0V){>*IUec>%ycSa>qQOTixKK<a=zcr-{!<g_NO5xpR#iQK(k5e@OpwK)!OOTF^cFMZ6XbY5wDdf74A@I8M*WXuBh_ZV^FgvfZ)Iao#Isd3=ukJoBV#t(8r-)KwFQQm{=J$UDtUDk?c=<!t?&Q#2CI$fKA;G{gp!)KWFT~e_h&+=o7)~IhaBqD}-r*hA(mj&aVk4-h%UgfEstyGW+y`zXro|3elRYk)mOi?jxE4caxU9yHTUK?9tZ@w05KOTW*!rbOlNK(Et+;-fRXa3pe5YjqJfp&@|#}$Ce-D?)74I{FUuic$ucB`&{=|Hbr9a3G2gf2Nx*vpuNiO(8wYrl)?d7t(EP)9Ce8HBREI8_v`11+>s+1lEhSwyko%bGo(^7BlzFeT35=nCm_P+PioAn757{u2x&{d6*c6s6RQQ=P&LtiTYCO-q(|a1PaK6_sr?C5tgU)7W+B#eG~4Sf`q4W`lP47!{4{$XU3Xc?8F!Y%tX+_i41R~o{0x7U3s)05GNivdk~2i+Bp%MF16Psv3!DYLBwzy556%~W<rT~B)G5~aYNQY`eOsF@-S#0uzL^t@?JPhW!z2DSkz_{uCK9%>o&}}^E+#+&Fb~_Z-j?pHV4{)XFmg+%+z*!>7Vn8wP;{&zWgq)di-)9Ky1t!&YQ=pY1*I56p^T!#PO0hcHZmWpg6L5fR`@?yV4(SoJ2nW@Tnu@VFGp&(k0>Mi;yqh;Yco(-GBCE2uq@n`i}(+;WPvkqfQJH=j!-uBch#8}YOzC$b@R=E_e~b&Fj+Iw;Xnl{(acb3&eV$?G$=q3f(@m(BOgq2D>>^Uv4Yw}O9X081tNrCM_~wT?M~_j<#gn60-Z#tz6}@GIQ7F)opw!o4}{?siAt@6@eJC^|K#C(TfnAhWECdC!J)%@h*OH6gviNU9z|+>6Dsn=>5_nEXVeEJPZ9SjO$nU0YP6caUL~*GQnsiWDAObHzuD><5yxbmma01f^#Xkl^f4~-uNg<wBS2>AK3mESi0|iAr*YQ8tw!zv2qzayQoer_1*vMW7S}3}Mv$kA4bjHM=sYa{pion<(D$P8Xhu(w&iqir?^QmYo%3)w$GRBz3hkLmv*hn)^{b4-O-N(E3@RAiP#i1$(RN<4S)_jBx3b2T(E)Z%1z~Yx>tt`3m!uTRVLdiADA&$s*D1Zugo3VA!Pw8=5;tvxs$P9~Ka^>2P-aT1&aO&>N;LLjps_wUGIel+juzwe%2GL64V=NOG`=ly2}!thTi{7_GZ=Q^Gi*YJVCVEa%dBBl9`WsZEbf}R3K@1jCd2mJx`awRHY6bt2@=8{l>Uh?v;c%9UvN^Xb_rd{NKM7S<OxtFMQwQ)QO~sS!z60jF4qh}i_Cb1()u6(e8KlXR_9<OR13=5RSa!P>Cn;H5F1C=dyiswCM|U0W@uHoLKxNjw34g;&>jfWj@*IcO*KDkV{d{2n0K!*dUPs{ssOVJat$g`--B^A`^1e3JV51m78{8MV(RT_s)8(z$RJ;h*xfE|=^4iYQ+){@f`&+@@zAjdP0CYUD3r?ZL~-bg7D&gE>_-a$#tDk<6?3ogIO=p%6QqzUCyz>F8|HTZJ+JUN;K``c;2HZ-&(9?4tee$L=z7A8b?MgU#mczQ8RE<7AYz6vsKF<OIG~5`>>D?DPKFS8`4+dR>ba~I+i>C7>(bZ95amtK_5Ngy^;~szM2lI5R0j6@T|Y=%n7d)?cYEV1WuZGw<N1si-CRTH)0$w)AM`I`jnhO|BLv`uA8(-+200=zl|mvh6M)(oDbqDvYM|1_gF@VK&K08f%h)nttxumQkBLrw@pGv^b4;HZQDDKZ>wN_8@p@nDS@0u!EX0D}u!X@-h+^=I{_(%IZ>n$*-IUe>(B6nVp$KTCK0yuo(QHTjL|JhhmNd%C$(kdaUh~1}*0`PzQ5C%0MrDFRS3lJ7mO^4~Ty|Z2V$YPuxYKBX^CJue2OcP=b50i_4?e2Uk{Cmqy%_=~>8+K&;%x4!m)0aFQa(7!?N#<N`!-kg(haL<C&Ey#P}9u_a>AwPT_jQ+4|;51J&FpS)4ucEe63DTFsifA4KegvV@L@mXYBr=n@5BgIhc&|FRav#6?OjS6G;QGNX4Ky)JKv_oNc6$N$OK7TGX&7kChJenB1VV0L@GwllL0*Kr(*Xxb-BI=tI&3s>P7`fi0}_$9d9Pk1%bdIW9bSMWZgzRz-oKM$lCI1&86?+vOYSXnIEC`98qgj4Kp22zbZTqedOAX`D$!a<)fGEW$~*_c>?yV{^_#JdD^JcZ$*4C^>uaL@JRZ&KHK<ZMy)R4>jqd=%I`oAc<|GepcsVKA7jtn9Dc(6R5&LC>qFcz8|%zsll<l9^L9(X}(E|<V1%z<m!+g^*cLx=QIK2frygU&fyxddcP;E6^u$tYEh4Q#K*)r5(PHIxcK1GK%7rPg8Wn(jzl9`MPNAz{lD;!lCB{{dEiDkH}_h!-26w=h@oT6g}|eu4v5JC3viGP)H0<pTIHh<2#Rcp;#ZXSH#gEy6)8^94Qy;JZ%}D<AKa0<Lh(y<@YHxF4!=~11g4loLzQb=M!+nun3yyjv*+NU%JJ4I&yZZua}Vf(JkdD^p0=`<5pvUKEWa8l8Ay5F{zL58VT3xCw-MAA6O<eZ03-o{-r>%Mp$|!~86Gds`}h{X;hV8dL<fz7=^vuzkn^8|u*-bmq!gW)6`~&=BcED0%38_#8+XiA?v%R?abqLVC|9l3KS3H{qc3r2aQ3p6r!a)NPs(#Kk7jUrB_*27dBYUw-k<Pjg(S|jV=NTw8e;}E+^WQm?cEYV<#bNRgVl+>cruZ<%Pa*E8*wXv@rCDs>gYZi<$j717N+atzg@H#;3TN4tjU;<o0|$jZ~+r1SdNH-Xrsy9I5A&AK1a@L3E_6@11tz9o0CdSlIVaH=#gD5h=<I!B6q;%3QarmwGvc!fSMD~QvrBuT|~E_)lSTkNCXYgy@dNWKeqmg)DO#)nKJvejnW6`B<TR0qR$Sj1Zg$fwpC$SDd+s3L*H)cMs!#yXgrpQNG(TkFJdOj5co$egPDv-bY9mxZ8Hl189h9hVhRa_kQtLFm3)RN!);FIAtv^Xwd4m5c>x=2eQCgPX}yK4VG!{yua~iSm#DH&A*~<mN)m<8HPAL^Xh{m@J!nm+$uf5ZLFNX`86Hd?o94aYb*y14ey*9_vnfa!f(cqYGaAT3ci0e;fp<G{{d`V_#3IiC_D{^o?ZG`L%Krtn_<hRJKd=H=@(2^ZiLN-R8AbP&n&5M5JkK7m&=OC76D{v)`_wb65_6{D%0gR3j6#!TAB7@5=qpJU>8?ycdL*Xj!>~3^i@BLHigth-yA9eggoPO+8Yif+q^M?31SipKT`Rp04ctW$n7?{QDj(H{oQTX`UvB=phfN2c1C?y-cAc3Na}{V57_x~?vFSshS_VbH7n|^{c7tA(UfOlL+p{g7Fd8AOXS+h9wj2If_uA4&Uw6AXM<CwrZTvE80a~25yC@OK7d-zr8-mU+@c@=v*zU*e5rR9j-D3(U<&Itf=WcNWi;$Pm54bWyM{yOf*^n4Fv(w*9oV<Q{Sxi`s<wW@=57Z~zhJUKIi$0G@tKTKNGX+aVB)7NXBgTGY`c{c{UARd%8O<I(E-iQvnW#){BVN><2+$2c@vH(Wh;79D$S_uVJNKgJ`Iq$@?y1JZ@xs;=e?lGEGCJPNpI(qiJVLlf9L1Nk7x1x{R?AwJP$zG+eT?6>AkwJ+j-(8S&61!8=4^;+2H}YfV3Z1)p?=uvm=u(~?pk9RZNVHpeUaXs#mN6neY2Mlc>MUguE72^?qAQym=?Xw@>EZj=H3c=Fw*{Y^<>r&Y=75xhWaAzDoT0=)V%RcSn_R86NtrRUT*2+H~Glofyu)_d5YW_`3TF-AG<hLmPlTN(Udm}QvV~k6-Cm1XYLe`h@v9WJQ>>PStjp}kELrUUInlPm%jjriTANq#GhD$`RboSA+K@vhtfymrz(B(^0P^Idu5FQOz4hTRD#Ls?<>41x&{LdnqiQP;P^?t<jVt+PXKjxm9Yl-a%y*gF(qHS_=;>JI~rPXt6^yL?+DjC&DsSxtvh&67fB*rjRS8LiKHgD6#2kQX7CZze>E-UgPE6=mf7%u!<YScwS$GcJ5>UHe&(_!-?3xjN*%fGd$o8ENkC-{;1h?4s_6kJE4Z8-UFbD3$b>U!6!%+~lV-0Bw2`CROdl;dW7k_--3wx?m!y60(p`A%e^cr?ApE>-P?KD%r6E6TM%hUCtn2`&nRLTbrj}r3_<S^%4p^4SH`9k({Ht|YA;7QR0$ysSKGgptfs4T5pIpS$3RZfvVaK+4+wJ`U^>#`$v_|ZX0Wb=LO$O)zHMYZFskx*R6}>ogf-pJ30ybIBE+x2Mw{n@HXC7Z>_&#bBJM5)Hh;@~JVFmQFNTuxPYNV>!M4DMnx}(_*eKM283qTEprBKhRBYbrt5K-fprA>8n=B+t!vxWuDQ^SW!#dM2y{%vq_dY4hyT9j{9KM$+I5YcYRaD{=-X}JNvL;k(2S3v-H=e$)U3#aoXN6te$#d9>kJmN6uoyZ2MWk``(p!+!}+aG~2E+I3b^J~N$kq(;w_98Twg#;pxiWO4>7uv1UO$3}LPYUqg6E^Aq=f#UeC4UkX@gIbbCwV*C(g#3fggYR>gem~Sv8?So0pVk&-r0!k%1n@t*pJM_luu`1O#iLzW&d{BDClpM$$R}K6Hf@xIAJmhW2<$|?5@YrEc7#&Z<IPGb;?8=&Rw7B+q#An*(Jes1j>0t1wDt$*l|Ag*0qd!B3&j8qW(zGUtfkXOCYnJQ1X9qshSicc5MvO3`C5Y@gvn63s7*7KxN94out8aZYE@<`dmfV8!1qSp04Zb<-+M`F&unN_`<-n#ZWg3X|ayM(Iy&MGu5?_^zAn7*ra(`)#6(JP_|9#y%-!|2BUp?hRZbElZ?DaohQHqQ&E>byS~Z+*$5FWrnLpQ<oyN&s7{LgN8Jal%0Eicg_QFi|IRX$nPB*{Zd+Ezs2x<rX2ZGLwqIKIC+tvc87;tuWMXijS%N}4_iVjB4=Yd|&gw-Zm+4DVS7gVB*Kfn^fG}(7ybzF)AKyk$w13B<{~6VS@a>TQM?SG+3{w`eAf7PBpMBHFsrtSa(ul(HONqV3Y?0w>>Ax0Jg0nDt0fzHvaEzQe?ubrm1(lpY*z2``6jRq6XCsQPy2-#@6pZ!Rnj#jz#Z$3$!J~e~=z??ryzC4hOOB$fm@4Q93=JA)W--$ePgrR@Xg@?d$TcO_2c{>;)(O%L3lLEFK!Osi(AIl3d52k~vHuX;!$B1xC$&|{RngRzgU_xQ`otnAiRaSu;ZA`Mq0p07%gjod+BJ7Vq_2cFCCMf>b6E2Dj?Dq^hbhB-iL_xn3EtBs1+@b~{^wpak7r!!h24gL6{#L6Rc#7!Rr5l+ba{{EsowD<3j8Xq$hp2kTVP?GWG2v9h`_B(bq_7`R8SSfv?jYkNpJJ|lM!Xird=H6o@-%6NXDkCaKwuZr6RJXL6YqkOvaZk$?r8?nSBYZ5?`e!i37}T^~F+&!LN<&Yw{2g*&3Gllc)*C^4_**e9o;q9%vv0UI2--Q1~Bn#&Io(2tmb!EPf?(O*M^lUrTCNttnZO>I0k=eET^S)(jgJ&gI}vAP<QI-h0x0(eOhD|BjnSh&8MfRe}aq8o+xtWzEks3EqZe2uFulDbLU&P|gG_Cq*>9sW174^a(meYQ{7IIcL>c+_iHjN<VzWvzHcHd@WzclTI<r%BFBE_Q9%Zv@+12>h+nj4Gg9S-74+04Q)VV|6ufV$4W^Q2LcwlB26n)l4Y0%-eO&wCiQBcPVSa=+06w}*Sah_QFdD}i$CsFT^M<F&JdPfn5=4L96iRap^O^t8ypK<8Xx0IKxZg%aC4K?zdjoEv3>kc=55gqem$LZ%RN)n+y-8C5;S|nAk{0RYJyk=3Nj+GSPpM9L&fL^&2xLZ{w|e<P|Y6BD<tUSg(xgk`H*MT=5d?16r|E}GZNE@-vz)$qKQPY;L2qM{_;x43)9N`*!vxUh8~rLh2N#8mtu5fs5l30mEt5Esb7=&A8t4_oKcLx1nh!?)lBc7b!5#)C)35DGzoHir-~__1k%q4SJV`<@pUJdA~Tb9Fx~|R`|2zKQ96MD6Ls>@aIvzHqt^~d`z8COv%YYh0E#v1TsQ^*(#jAZEss=+SgXzRuWR$F8m%)eo~Pl^P)ruRx7y2*^bLvRCsH^xC$_w8#&}o=pd9K<p_-Kz;d-+1#If2nggh^Gq?9q(vEDoIBo6$t^0alEFuDg8i8KBW*qKU}Tm=2v462>mZ<cSswbfphuzXb1`pq0~o}}~PTP%<EQ_!O!bdm2WsWrL1=(D4;?To7M*EG>5{1FhsddqiM0t77p^a{5*fEBY$gPPjpmYRL^|0Z9Q$JDZRfx3GFc)U&gI&FKWu75HLX^SaqiOI>1!r==S))$yD3O)EGg@#S7$isCoVk{Zip04egL>u=bu=h@z-6bXCkR8Ni#41W!HfK1`)j>BE#@UmMctDgliYoLr9{&Qol;B!2=R@f9v;lJ7dc0xv3uPaS9ryU_k2V0(9DHK_a~vkARrJFHqlMUD)#XiCcRMS5R8+LJ!$;l3sza$Nbe*8EfnCg<Fy;g9DGz&}r;r(MUOy0RaRrv%)|TEm(o)ldzvw!_4&&-QDY<k61t?j~lihVB^qerJUKO{2Omq|UR1E`$>TNw<*w;|ux^0>t@i?{>wt2gLahq&b=j}sD7`Mj4p!7hmUL+6<btSK!8`M|zxp;ey;D*IGXyaL)cd)pF;`{6<T^Wve2zI&T8YU1Ap;YjLHr8xg_X$iRZ%-*duvme<V7`|3nH~e+0RngN+sIt}Nt9496GTZT7pHb<UEqPpNp7E;0mN(LX<Uf83NY1)z`dM`=)KZuLEAz;J5JWWDx{gNN+%8B=IX0Z?R5&$<cvw2#ko9SoGaOX#_*99TbiuBK1+gIM=^)dauL!eJMNQcxH-mCV^8=6mO;Ff*WZllD*h?Z<e8V+@E*s(z;ZDc%vbLNQUQ5_cg5B&@PW~=dzcU&t(T#Z2#Rv_k9jM;V(Cl=Q9zefZpmJ{18?P?9tr6H7g{>^_LFg3o*!U9rvMse-&&T{qU89D*V#09yhq#@u*oOwRF25}mSDse5a^cj{epokNAF6wD~+_-XXZv#tj=9ExtlgM<Yfl-sz1k8pFE0rSVQ;bQW8BD^A{W@TftD+6tuNDc9Zb(WG&Vu46Jj8$?J3cE7^-ft>jShfM7>|6k2Z_tzRjPJ*cQybi2_%z(NE`Q$R|&rCIV}QFx}J%36U5-Z*c<&%9<J9s(QNF<hFvm%yBJtgy9YnKr}yRhCs&kb4wyx>sa?e1fla77v6!QloCBn{`<7cxrVOi9j>tNAgkJ`>0x^0T=zas}jwXQy~+x;8;k0wZY+B!1rd;FL|*2veU~!VVdzk+Y5<FBZ3=@TaKoL`iNxv$jxOVS_reY(jP`W{-?AkAP5s&jz(AtpgELdL_%m=ps15kAL|IF2?$}6>ZAa-GLLINWjof_i@|1&d08eja&92<FKja?2pxS03bcm<)(=CdKwmUSY;|O$<hq8Ao!P|~kT-?)7wFn)*jYuI07K9mDasCbe<v9z|DBw#AV(>Vi(;%in9G%rlp=8%lB}E<>idH^5q-!TpAH1#;rdH@I}a~jV!v3~cBW5n@+kyG^-^+Tdyhq!MrKXa#f9*vC+vc@Tw=Kh(mUq;k<I2d4EF?dA$}?$loPG|5*A997Lp0OmFW!t$;1g9^ql9;#DD8w`)BZg%%QHM5S_%{w(9UXSvfpnJq-`|Mbftl?>Xq@phYWy_5)*UFEF444c&$HOecoQ|DD={G;~(6u*iadv>v{PS-YCXkI!=zKS!(#A(+G-C=Im~fiP{(uhQL*ieUjTN`fpeQ*$%{s9nm^!eJ*L1P=R;S_Krc;?M#dJ|SUumldG02MEZaE>OZ~f&Lv;GG#Zj+bf75CwK*_^a@x2IK>n!uWdz$AC$4iJH$^m!bR`j683&Ym}LPn1{_L@Y?MFKqzZ!H$iIxu+hoeZj(wsVJ^Em02M**`WQEWSMYr9d&WztV)WHk@+`IZPQoN+xk{8K@(Uo(*(m?J;AHnW^)-Zq&C|j`~xaFv9OOl&u&@WziA5Y@^9e4e@CyG69Sj~fQKRH>E+xk7Mx4&v91-#lr7CLzr(L&XXO&2wE4MOK&*qA&cU~G$LBC@udv-mH7U=LcxPJJsxZ5>}O-8yZa{Twf<hjb<pjq^iP$TocpjkI8+ms^yyQ&7pfsq?(MG~~BK?hVou?mynf=0!MYfVR%%A|C4dI{)hO=*vvqW>zhKDX#n_llPt4yphhJBmyY_pvTPa&f=mWvPRmbg;UQ!yTT=)#m_>HY&qySSrP(d{VJ&zGLY1@wpzH#Mgf(xISL+|E3nUbC`)I>9gt&RvHDvnJLtTmfIpT$0m2We=KCEqBHZ?CCJrEJQn^B{6QBJ)2O4ybID(cFNpP9GKJd66z&QaFtT~R8Ft!K~hCyrxC_)ByFmD4PGSP7Kf)rJck!*oFQ6Jb@se!K8>iEVPVSCv)-4hx#cOye3zl+FiwA9}BN9}@b?z*!#77PX<cZoqr8Gv}y^pT5@J&|Kh?IIj<!zxg<sahppnV0VkOVoJ@bVZM|Mm$XpE{E?@=WM&>4A=C>0b$dlkfC6kXNadvR?0q-w)4)cT7&LPobn;rXq6?F6;%3E{st@eWp&!g=>{wS+V1$Ijtfr9!NT*sy2`SQ_;U&xhJhmfXuQe80E>~1vwO&>r-_{*{r5~arG}ZS@$9j=?#P)Uz`8k_q$f6eV+Wh5u<7u-zp=4g1k>wrWYfhaDZ}<Enti!wJQPNQ!Q;5R=VJ2aR~C9B;)7o|^Us?-6dRmO&}toF0-da>p#sL@oe6-x^Ns-TkCDWAdVaR^!A<vnKD(rV0#*Z|=N@jo(cG1nJa3d|!SD$UPcZ4SjTd)xGtShRyL8w@07tJ<Zj(LoBt8h4JhMU3gq*{1*_rkDQ_<Xi^h`0MJqNEM)eb|vqf57?-0|#T))r-k3iW`4i=ukG{j9V+<Vo5Dz9d}K=(Y@rw8~dgfxR3rp+})iu6Fj&yjZb)4CkFBlvCFb+O-rfWMb-b0>P#&gsN7YC_GmmO)hCQmvbaS5=Wi#grh%%LM-wlKcvxa^PWCA5Wba7AbVW__jfIzO${AVOu;U1)8Q?Tr&QAJys(PO)4l-!p$0IKMdk5ag*&2TU}U|%cVULp!oGLUe@blu6eRg|_Dfi+Ja=Duow2t+QCZF>rcwGqb8*32<l7CZ7NljpUM_gkK`>9iQ9vDUyZEOu+y5Q*E6sc64@406C(GdPqj}5oxVJTC#ODgBNPMO^2Pu%^|8~w;@lZ~y(|#!w6_CUUQC+}{Iz*gnK72rRR~ah69Q1Amv^WQ`v&Bi(wkS55!^pE*zFnu9Kk4DftW|hDTjhWpIALcgP-6~#ZvKccmt&GhYm1?Zb3=`jy)%GgAtNMILZ`#ZMI{i%M{>4-!V@lx!-`i~%nHLomlD=}F-b}_3Kh_Lg2}`YYi+qrY;@T8A`@;%kaIgspyLHUNyLuJPcC7&a`@(;oyzcP!b3N1jxL_5Pa0R5;C-K0b|`j`Vh%uz*%w(rwALCxpVc(B3VMIH+1AW3u!i*)Xh$w#gB|4(&c#8^{=|0DA=Ck16Zs2jdl;>qzK>zi#_uW6erJzlg#Te@3BGAm2M3>HN=%l0FBC?8zsS;?%5aYX**Gv!%pJDN$1!t7bzWp|4*{&Y7Qv2Z(49BL=n=K?G{C|>?^h6lTf|ig`-tZ3@N)7hX399dDW^>L?cvcp#YBiWACFOyCgXY(cLQAil_BWwy4rqN^pRMkDV`(OV;O7O)(>n}8<$jLG%odSe$vG+$edg%q)qEjSVtQgr9mp6q}`uz9*N`p9040&-7XUcDImYnW{WwxU%(m(B$M!jWPLBEk?5SLae%W2<}~YeKcU=wmN|Rk0#QwA7qasmDviA{wNXk<-gWh}Q8%njaZmwZunSUMM`q>Mg?HSJgU3yTMZ8v>>r)scv$p2#jPEt)=I4wbaK#+JQOc8M1TCKf0n;cxI=J*#&GX)=5vKL_t??@m$z0m7Pi*2T_uk<w^LIsT=>1n)>sLVd-Ax;_kYGWDsGSM(V>Qa3d=;4Cfl?&TF#~r{It?ER_Nc6jP(*p9vPDMK2B~f?;hRrj-e{JPOX-L0-1?j`VZY@xr4p!z{!){h>8i^5V{!DmicLpJ)wd+KEa-NdAG@q6R=h1rhw~=N4Shdif$Xd=3CB$mOB2j$db@~7-oA1OB0lV*mg}u}I+ZDWCjnED+2H>UQL`*BMa+N`UZ{SUno4jGEpH-y8<MrR?zjdFf~&FSkj;QfiE4m=iV@|mS!I(u<~-stzxv{ECm2No7?0I)fB|plY|{&yhdvCaQ^KdQ8sw%`2rLS2i>rI@lmV^yx9y?`{~2POvmULE9$E1`tnqL%{$pZ~;))C}zVK78%S|2xi6=Jhe3`+i5khW$qw)!)MD3_yh{+Nhx@6V_H=WC;*}Nwy9CUk1%AoKX0hP^@SELkRo!&6c>rB*CR+16Njw$&HmY(lJoI<*xW57Y)CZMHRY?yId=WX5xOIDdlW<WXxMF}Av{VNdXEI?7F2ZrP<;WnR%GQd8n5<!raH7#%e%q6KE;Kr<igMskp?A9)bcM8~v&_2ivR~Vugn_GAzTFEvl{VZaZ^%-)oJS!CVyA{}T>o_YM!F>DH#%5?nqRFd@GZhB>te-6cYvH%LpFQ#Nu!rE43qq&@fgK6*HQWoLh%v1JyC}8KH6>kEOC*?rb_S^NT}?Q+6eNX@=}`*Ef?GkR?QPTXqEpwQq^(w~wF*#J$5M7S7qv5Ngj#(3Taq4gzmq+^6HVaskq82lKtQ11y7c8@2X0DTc2Y~LT4(4au9VlQWkkxp7f6Dh6%BN3w3POG(Tk7E=Yiws^6X#DcSo?6vFpsc8D-O|#@^wF)bA1C1}AZ;=30Y&n2x;ts+(7(=w%sRwX>sfA|tY+DnB(GDQT+E)WiPlS#)B7_VbFlEDtWT4l)3z{#jX^r2SF^4`|8RSBFJ@1XM(_CM_8VuttD--U87+araQWoaKJV)B`y-M69;FSYK+u9Evo=!xs<nj6c0t5Aq*j-Hq(&#juNs1S~C4+|#cg0cW9wtlCAFZ6DkV{&NS2sqb-O;cK>q7U+iI=}cjj;c2x{mp(l<PL0Ts1)UtS98z7J=Y|VTxeF?Li<b-SW?#{k&qaU%*ZLuY{&6H79AQM{EBhh<(2I~H(A@}H1U>u3F$pOQLvb{7Hy>&R4-=1Mv1p5fThR?G9>W+OMX$MXvJ?4-3*7UdI|zP%zN$6W*Wiu|P8)H}4R^Z3adb^;MDCUu<KC`K>asNeYL!QA#Y+Up^7SOnXhco|pi)c=+Pz}^hRCE)vrT7QKLO7IXwzhk2(vg;PQm82+6FmWli4|2jk93$ByK;}f>3=PP(7|15D!-rJ*@Wt@e-aRi(c|lyq<m=5(GyL?xoa!m3%*OTtyphxL_q3YQp>3a_mDpyVf#A@c>tPl=nc+imhMin;w;$b!0u(G}SLgYvWMw>Y2hp5)Ewl#zqkr;J?^}YQMW1Vm(dV3xt*9ka+BLuR@Dpm9jot=9iY`s*y^qk54^f^?`*wE$Q0i#F;%go7I&jNo{NXkgd>d!49El1%PO*Lrmm+n|g9oF3fc-rZo~#XpzlW-AL6o2MZ(S@`;l_28S+u6$>$f6(9!0vfzsBI2bjx+VmZx7WhL`pcT+|WK0q!y%D)ia3a>=vmGEBI1o43{|J@DBg6%Pi%K*$ubtjx_Zdj_se=USTGs>C;(+fE=0)b$Wi|$s1i2_G(iK5s;lrJ%;l(+RZWt*`)4Du$1zdB+@d2PQs|(AYcw2OAp}VIw=ZVGUv*5<=j@@vp9uisfaR?Bg6|~N^c31Bn;n2N0xuDzP$bCkvD*s&4)^SM;E84t+C6zZ^(g*=z19wruWK6AQ`yfR}**_IB?7iF84IY5zE5zJG%B*nSM1px&%J&>h*joue;&?+Gn?S%xwcWrc1o6D*O+n;=LfkT`go~_rR7kIS!m>Bd5U^Ye6kkf(V;~X0W)}pFD>2Hm{GYvx;Ji$~u>pB2aA$rpXDKl~^5x02IGH+<EEg$r-5385nKCwacd^TC<G>_IE%7D8rm0&tiF&(hN5^h$&CV-Pe&;~X_uiF7j3Od@%df7wJr$>qg{lX<OvX$1=*#~8W@#oB2h;4DNg@`9jKKV<?%T9l^`B4G!N+bl?P<QfMTg)%%s0XrI(q`ROMpQR7Z{tWE3t<Qx#eFd&FV3_>tQQP8i0IwSm5klJs*MT*maPYz(bdgy;m_bkO}0e+dPGFVz+)+3^~UBkR&D0%I}ulxAPGAlRp@%l~)0bj*xZcF&?5x2jI&LNh<NTNPrcsyyGn%ch=_|KBW>`y0y~Q<JL&k&KEI1sV%+kV6vwC)QZh`9eWgTAvtBk!=9H*8>?`dZtlTt(~w$Qk;K{4JJD#eE(=o<XM4<~swqqnE-s+Kk*+m(c7fawf*301!NhqGa%IGS*`$+!@rLkaVo7>}zeG4!@m@?0olHEGo7w;^01_@dZ2-O=MS)}lj_=i$UJ8*cLrie*0cR;`et^B-TRkVjNo`h|gV}B}9itA8he8#O@fjZF1H<gc*ZnE#N2-Wk&TY+!sIBX))Z=~%LqKMB2Ha!Ev6z^9@!u!?2__X-OKZscz8hB66<OtHWfeUBdcVTbobyB|?L>BZ*6;fsLyl(&p>Zo8)g9w`QgiCq{^Bn6XQ`qwfhy>tPM}Qqr38DDc@jHw7Hvq&6c@(mIquHvW|~{1;}cK6Tt|30eZs<#yw(&rpzwF@%QDlyQce~kIagJ9tK^exFu(r8^Ozu*TTNE3OZ;)`$*uXZW(CUezg^RP2Hr6X*V>>X5mPWHxS@wu<?<npOd)x-NyqEo$ogX{{817#;)wSqj;vT!MJThfBPYw4FAF~v?VPoDJAIw5@b&gGOKR59)@HjJVZ5o;YTrPT5MR_5V>pr|kRFaGm6Q6_jB5kMj4OA+2s`Sc#9Z&WfMc#eWbf9jK~SZ!OKH{H2Rplxgpd2S^YdjxM8J9g`t>BXz~YMI=MSdM-1qahY0am+LyBduhHQQVnqIHdo+0JOa;j~RmHyzG1H6%#=NR#WlQ;(cCy2^)lu|ZcbD$pD6^lF<G$hRHz7J;P)t9yYO$~r9bnPh4a2!UI<fhf@3juqVcosg|h@04#oXC)WimE5)F?n;<ws%Yvz`fcq&3THXbLGn;4`WoPd}7n)nQ|0f5N(4A??HQk!>VJF?Xa3uB8aD-eKw0Edi?Bz)&zB&<q;mxzLk#QIL|y@9#0E#Gu{hmi5NqY=HpYKw}qHA=K)-GwbUs;63`nGCi>!<5ywU(Y5-AAnfqEK<)l4^AlX(pUFVhl5p;Jzuxu0k0rnbrfum@Hu|+=f4Q=!%vK|G^|L?V?NK`o3rm`21gCtHus%1`F8bqv)VPcL&uRw(qef$VH9T1&yOtD0Do?T`Pky$^ZxLQaTi?g8-QilK9**b#|3XwzsJJTDnCC$FSX-T|-0CUq1OaR6Ikg7wCf0UWxt&a=@h@R$XY(qzIwesMOJrkN?Du>u9NY{GEOLT%l7GG6^BNb=YRj1H-tm_m;XEa30e~^`zZKQ!2`Kk8HCaPKS2$e68PXd-fW7wAGTrvkdI*HFPZ>nKPHJ4}1+ts<wD7{`g>1|4&ANM+{uB5JZhe@sr{SjRPYyqw!rBE}|IdDJO7jQLwN2a8m5rLRCqHy}ld1<_Qpi_}q<_jnx7Y$F=e!BTBf&kGL5x6qpSy{!nmoNI3uzVGA3cwHxCvl6~xHcmQ^+he(qr&6J+KLB2-xH1ER;YVV6m2n+4&zpl1hiy(nBWVBP0r4quRg*ai;3(-V_9@TU1_f#&18Fo=0R+Rx@xO>j(PNRRroPZD-Q5WX1csSn;AdfIbWP$>(YSq7391ngZZz-t4Yf@$tKX~OF$l5s(4==n^R-#B%Eu=UPOZ?iD|-)UZzljNb4lyb`kOHI?%co^3WY9-yI7H)Poe5?N?Hms3RvJdO~mD?v-0V900A6s{&?9`5jSmUdKb+Hz8C5rsL_zmybkEUc5ybMPmXsKXHVC!09cdrWGnr&MMUul737>o>QmKPJ`4l8p*WmUiYtyj)mP&5jUmbbvIKy%oH-buN?<Ul1jD*NpC~|2NEyK_6|u@TxK=iw88sz$_;H0mJP?ciY{3JHq@1RwRS#bXI(>1V4zk>+QDCNXgf}ey(**X41?Swe{{(A<Y*Pa_i}Ei#j612Q?=MVcUo-0?OKR7fBYR!EWxVe=gY{<7LQ1n4=%e%5z0GpK!J2KfXdNVG0Ma900lz>7+VNRgVpt4IRo-;F7F{{|J-__iWsF3zJz-E7HnwBguLf*GAiFovB3wP@wHh_Sdf$i>R(Y}h1~H1+kIsCQLD3uhOY&yr8%LTv7i@Gk3IM*y$fH2!|TQx(CX9ZC!sj&y-pxsArI})hWFDEXAay}-jT=P5dxGwGss)gv`PNK4rK0avw9?L&%URG-KrL;&xK<IHt`~@fJoYrNdUPusI&+2BGMkMS6$Dto-K&nL{EUx{eFD-?^|u(46J!2+U|G9Kmm-kQ=zGCj@ULql^`v8ap;6+F8x$MiuCwtZZKWV4VyCf6MdJmjShoAxAbi`@d4JvgbCzTeew2_`-ug)>lWqZed2@`WvgzX-+GST_W-sCxRE`onK2l=W2GntO4N228k<m3(m=jGFoJ~RIAYN1VwX1_n*x9@mULAs;V#G|yvI46mh}V%D@1uc2Fr6~o#U66osAGwOF7Y2$X#TJ>k65+dIj)@-IVK?6|UqOqyC|&1@lo(kIoKodB40s`EJD~EQOTyTV`QDR@=*vO#5QkE{d=*=D7tHa-b23kMJj&)JJ($AV^Ts)vZ?avD>E;8(t#fPR%!8Ua}`jVhPoNP6k|s@L3Kl3W2C#>RiTvp2u{b?Tr`^2O!*o0gWJxRY9-0`&7PGjz_48N+gAmw$w>Ey+j_I94JRZnd=20QdAvr(MuP#!2>WFv3gLGO+G1BXJgY_mD|c%Oh06Ng-5ze!d<eVo1yoLcFwwFo#;#d!%`xeEV7iw-W2fzRLa%{r&xnd1xFufTLpV_^w(&2hKq37O4*tKvRpycTh#9PK)la*>yOi)OL<r%rfNyFEZ1_{_F7K7FcnsV=y>y&Qi@|_{Kw6G%XNLU?m`2YqB<aXr#7(Nl)j)-d8_{SLJ|p)Ph{p4onH@NJ&cm|CXy19k84X{4oc2_4%L$tt%A|njzOr2efY&$HW@y;&_AvBZ;T=sJVo)J|A)sa#}qYx^1Rm$+{b&(wR+wl!>yaM1Vj&JH#1C}{L3ve$G@tZUOqhl$3PqF(f|Sk4Zjp$@6LCj9}yvF>FAI^&!xMFeGqU$U}}oW)K}f7koPqoP?<At5>SDLc@?^G3OZNzj<cMH{nS&6YGTwZOSnlaqAUtP#pGz!*Y%7;93+FrKl5k!3;|9m=RFci-w^r~e?rt<4E%A=X6V!$Gd@!P55P8dpyV!tASo_v{c2bsI1AGa^;S=NDD$4oarDO~Pv)Pw!^h9QoygPqYy%TV<hy<~bBxY5iU};E7QkZf<0aMWOvhVsOcKJFo~uTm*nE$*zE}J(*wj5bbwnTJ#o9kR@o1HNY4NWCbU!$HEgcu|(UKU*)%_H0)6LNbity1#;vU+J)gw&3Vwvt*5UnXJLL#&)O^V4mI4p=hNT==Toq#Sh9le7yANwNO`5m83;_roa?|c=p9VvXsrytnVQ>~mm5qEq{ADBfv?QrOC*JoT=(EjI2>OTX=`2<4jJQ1vu>UEeM`lfnWO=vPtXpw%n>P_Ztn&&<JdR%Y$CS*e#brdB7WD2qkA7(CKW?l{FS@Y(3!?~`T#HgIcajtjjX-L?X`6GJOe~kwi*{r|nNh$E$Ks?N-j(Sq;%4zca3F?eC-VYwl`af*PH9g`~8F%?+mA+)~c(yFl3eLX!Svv9oY%;EI>1~-vYG94}aFp|4MdB<<O7^2Bk~ppfJ?h_w-XZ55Y(!_3C6gmg9gg;^ruM-LJ(4#t=5iW~`U{q5-}J65W#1{m#SAjFJpqw_IqAh)OAA5p?v;66wGP;_)ljb+k~5!^Ca6fWJBRFWb+3zmkzU?sLa}7<V+Fp)WHaCccGyFz4?R&^EAp#9m|K6HuQG^B`zrVw@tCB(njx|N{pF*kfg(45AlyTSvFQ|K<O~^qp|wyTPTOSl1r{lfFq3B}5U(gXLW+#2e7@sqw3It2>Gw9JI<o>Nx>auw^uqt`@LPYNGXbYr-yN(9;$5~RcCmV&QSf8yyR9B%X#zxN7op$HOs$&}oib<N!cL@P2a#64d+jVshS_~zFuFSa)K}R`h8jnPIX9Olr{&t_$U99uyWeO<KTN!5X!etRI)g{+lGA|aQ8MfLFkrN&iq6vXN9QMdw}F394g4*p9|I9sB3GSgbmU^3ktGt_gi~4<T%Evsvx8!`r;5TKOT?uIJm)yHr*(X5ztR=YUQPAyc|w5%20IXwc*~dmoU903;01V{|0o75gi$_%!V3VMr;=fmQUSC%P#vLX_<GR{RBHrB{z#pZ&<{ldt^&NE7d7M`mP-QlOUb}}28_N(8b66Mc7+B}02hF$%8f9VLq7VtmQ8i6Hdz6o%)zp3?zo)j#NHym#gFCKhjH$3sUGYWPVIV`GniU|mEr0!9~A@5lIc4Y5SA)e8V%Tq7~Gp|&!nrHJHhBm=$pHC)FcK$6-{B?w58!FR0pyayW7-nmvvlAg?^us*t#~J)3ttYIG&#=a`(LhD}=)m!jsI*Cjj)3Ex5~oRwL(;{<kL`@0__3z>#UVQ^Omu=8EOde^+iQg>tzx9REg4C6|V|uDro2@aMuzQ<~G#&8(~S^LtSkwDr;Wosu~KETH^RV*x9l4b=XGAkTSL;lp)Hs}O>wYKc6gT3cs#o|^0u$^ihh$m~F_EVzC;!a-AI-mrYCaVpgJQvzLQx+50i>K+XJm;#B{c($XpmBRUHxfv^Zg@LLTnjc5Qs3k___iyC4HYfqohWRv<5S^(U4=py&M{pGemqQeqDt|iE0ZpJwbWlp{TNgHK(?j|Hprdx5m<5Y)wq--=DN9&U4E(V%s6W6}=Yu)ZeWG#p6QL?^$P=^yjmLGhSY3dq&_WUCI0Le0*{?rmfa61hb7uF5Ozi2f8u0kxD1}=Uq>>8oCBpBP0O!UPoMFdbzz8~vf-Y@l+Uo?~HAIY8$Fi~x993zE5!$yoAE@4RKVq-x3ZjY|6%0GZD`m+Py_OzBAXyQ(L-_t$XYzM!IeS-(Rt`tlv`)ji!doieOt@%cFr%*!b{Xag4L>id`(m`TlqC9<Tn#KCYO;`o*M+2*SX6l!2#FDs*YuYtMp4Mv_!2ogk)=Vy;@d^S%@$v26jm=(0v5=~M3*_3NhIqV0jhSjxg>Wr#VOM57(F#nc|{CIJZ-L-4o?MtKT3U?4$yF|O8NMc;;exF5@>BUpv^bLSLj`&2PYWJ(JUZpsu|Wg2nA$(;aVeKf>&|zKXMi=Gq|O=8xX0uiz&b{Ii``f69W(d2pf3(Ll03CRwpr@>sG|CC$UZ>x!s>4!n$Q=;{{5e%>)RNf;f{V{jx^`4n_TWOb_SwFA!Co`=sgC6Xo4@16$e?@ktY97KdJqEw-Yq?obt&5_nX(4Gi*xKh*>?Bm|?3(654OCC)CADsg$o`P4R1p=yayR*HBgB_{E|r{r3+2%K&{lCEQs75PA=+)$`$AMKK?!)HQkP2^0(2P$aqSQl4@moF7;=8QF_Q#X42oxU;?8rcv#_l1r)(Z@QMXzq-XerUT%ubK6wu}^Gn>t~!4<CR^4@%h}3`Z)k?fvZx~o6Tj-wPK@1wPGyp%V2CbL@L!9yV4I|QKZo;RDex92$U{ej9B0TxYk{;p#eEcK3oX>NjgkGLZYst30h&u;S9$b{_4=}sde2DWBw}?SxN4#7fA8x>s3a>6l+@osBzkslN$7D0KaL0NE6VCLGuki1r}kujE3(Oy_a0H!-Ko_R*MqsE3*_mw>9|a!=IVvNzO|@wDS*f8yEcuqI|UN#L9CSJFrLZwC;a1M6r#>&R_-ACpHQ3gAI}>^kCqvZiCCvN5QQ85;^!Wrw&IEyz~H|yA`o3HVe`C)~yK91WI~VeLv#ysMW%v;_oLZJPw35zUhaU&<R_N`%@&jEixj~1yRD+9*<5VLZOl55CckOeqDUeq=Y5b2b9PDvd7%$ae-I#%sz$P(KKkB1O3GTuyx;rq-_BD6jk{g929Y*?1Wg4=PuKW?gUv)cQkg}vp=uq4%?uwaQQA?jT~_ZzsLnrA!j<dqm+Ba2K)3DInSaM?S6ge6Wb9Shv@+_Z8#$Da3io*j=x;iIPQWB^0NGLZpzK8SFId&<v)1<8L*l>L*ezT*PuRaBm`QyT*cP&<AdQ_iaiD4jidmBWPS3}Hb2l=J<$=URbCJUG7%J+B><e$JQX5Yx4ZXbm-s3pRT%A9527fB4tRZ6k7~l%K6W!!)EGuiy7U3_@&W$njwH56;<(A#k@eGz{KjNi=tT5XruUL2y<cFTBJQJ=Y?n*NDF<$yD)<+Ud9`iDS~*8ld!zX=W4}a*I<B;PLv+~dADUy4iHXa{aFhPK|9x#FfCFfcv2LI+zF;m6Cva|9=k?<<s4pC-YssK~|JHKD%)8m^U#qH1A{;Z9g<FSn%5O!N|Fy&tNZ-DVa|Cyw#86yH&!VknVopZtx$a;8O~+MA3y`qiDkifOn?BA=6F<@auOI451~D^3)bL1Hnei|lW0LM77$kb-SUf^)*Db)&z$e$agFUsNUmtS(QKNeXHY_}J_pVHa9JCc0SoJOu2C~mv3iq=e!&JXSrNM@JLj6pgAxg)yKd3;4Z{()|oND+p_c>)a>Y=D1t1q^WS0GH-_%>aGz*|IOds0by%saxO7cqI%pVIo$ktE5y1c+2_$>+nmZIMWMk}y4<nASePsQsgm!+QJlsa2+PA$;lcBXVNW?|XDK%pUJV4f9~|e)S}QI-j52pNtBh<icR62%$z6RZCQZANcBZaYD?jF^f32q^M<hM<Po^Yus!bGt|j)D^jf8CVp9T3wpHkZ^d5~+eC>-@GfJM{$@z2IG?^Vg*krXVVnt79tPD5t}ZoL((EQLSkw(lPI39{f^3bC%@VZ?76G9n7R|x0oLF?@o#B>Cs^?sJdfiP7SYt&Fy*qU>C~b#(EmWE3{aP|A!2*H-Sq>)*IojzoCItuDQ-9HDB{`F)JeiNXr(S?xphy5M;ntEn{FJTwW{(HxTFdNE_py8wQEFT7OI`E!oQ;CuV|kY!!HPZLU*5f9QW!{YQY`wda;RgTAJVpTC=7Sw5HY*y(+=KzA4mF*zvJX>iUQoRA0BYs-MlyCduNABO~kVt9%7~_>`&ctP|NjC(Q05z?BL6iE1A^yUYA{akCHV02P?0x1tDA?oA)sIN^Y(z4eL;(V-D7)oh>C6@<*>BVW(>Z*#LhMAr=Q_^BH?8*a-W)Nx?U_QIREcX(4FQb};f5>I0SZ$&dLRSsUIySzC|z=*(VuD0?2SxXWFG7*Z@Mfh1DS7Q?OK9_KU220up22>C_DU2cuhFx6azh1PL^+m#^Oak3E$8d*+ucxVg`!ch$Q42~hQT*v}mRD8Ngc#E%M1kyUd3__1(#*J91$m87;iAWN9rLpNQAZQeB-2<TE%qDf{Le0A`PHQS|)dk*5FcJeR%m4_>VBdw;a9^;67VJHMVpy#v2-%(H*YIv(6rOtkFxh_rFh$|(0XA0q0Byut0l{Bl)=YG<AEd~<Harx96~aAi1s&m21W(JA+5Y_tleaECvtHB1WnS550Ba%Q(9BRC`Id9ED-pNU?gNp%(kA<=c)OTKqt~4;P_@d?HmvDYzjmiJ>X+Vlb-AXz^U)gW2qPGyi$DU7Ki^I|;6vc=>YfHVsVn({%MjMv;V2A{Wtv+GcYBHE(X;Gp9<z&*{plf=hY?j#N-vxUq!1uAv1Z@E#23@gcx@X9tQiKpF#d*4pO}k8RoF&`h^-=#65|ND%AdR~rG~N@mo@Y;+XS+bUr|NAFYS56A<V)Tp0{4a3&)GgTFPYXqFl$p%FnOdmd`P;^HbMUL}j2!Y#ma{2*zmZ_k$*zx(rS*Q-w>+T#L61UMq10^1v7VyK$EA$;Ln3crt*g6A)JD6S)GrgChd49&_4Eb_Fg!pKC}7X^Vy8i94$#IT1u-bYbb^s~?aU?J49s%MV4bHDHgdDc+!-(b2p+KUe>v=VIv=SwJ$0zVi(Pyekdyw`ZUe&}831=U=Jb1Z<$pw!DyP$XYnT182bC^203|qLKu8Y>$X5MMo?PN}A<IG$i(Mo|D<v3cv+VAf?E2Y5OfQjkGA6V0b^o07vnXlz|3%8Cu?j1~dGv1lp8}k&(-?SrbD)8L{0hnyNK>4-?6?y>&;tv@4R={>qINm`A=?1TS1hpggjoe6da@%PuO}iJhrjUQiI!4ZEVdP`p=p6-pN}m$3}5hT+3A^@G)qfZWot{9s|p(0$^U9@5l7r*X3^#tl;0qOgt$&$Is>S7r$oXOKXuMBZTG_k&q6>>1ak_w|m^D>Q-t+AajR91NZgx)Lr83oYAXq0o&Br3zGyrx+U)*0;0Tak4=lCm|1V(n*n%CYp2NHK1^J18AAQb|OY23ce5~LELLUMqVKq@_*(t{3En#nv~qCOV+BA3h=qUt>pYjL>U-O42TMSTJdmG9u$u>Vkgd*;d`PQXt?i+nR2Fy)RIqRuSDIwLfphg=ve{8=wn>7Q3F{GjU<XM`Er_^tR{a)sjOuZZ)kU=o>-PzkuLu~`44UAQS4bi-n1ZZ=eQEJXh62!(sEKtp{TyV>tgz2E0i=__|P0Q^x^3pntm*;3c_GHMOH@l$+B>RKO|o^B&@$6Yne9$HoT^yy#ej3Q|7KgLYzvA#KwQ$n^u~437UEBR4lNhK=}~hW+uF1b798|{5*_Qz8yoEo@+|rL)PF)4a?Y#y;oye^De;Ku9#k5F@k`EF^7JNB|x3Xz5vpv!4DxjfcZ4gqh~`Jj&H<6MaL<^aOTi(UKDj^-BAFLC_wg4@h_p2FrNi@kH-)`>8cMFSFeNL{S73icm@~O`~}h|YX#To=Tp9q1OX002sl2jU%%kTWzQm2*+dtaEgh~{zPbD-Bt5_h@n%pBKz2rOrXBPVpXKSdlY_iiRZHP1ycFILPwF5d_JZPRw1+1#zO+5jrN<|+VtyjkWfBCbzUZvdNOCv3esl~HJS<H3g?@1mq0Sq}Z{IYtAWZzw40h@PCBjk=v~i68lF%y9C=DqPB@7~?qIYY>FV$t#uYXw&m__KO$H2;mz;oYCLwCV(1!PS&Yv4!FxmK`aS(cjLHnrJYuMNCtD=K?5zZ68oBf--FsnbO!{(Sq-j5qIP20vAD7p}C_wO7=p{*uf%!xU|vsj>qzJje}NOxO`AHTkuOqg4(k(OP;=dQq`CYNHb0E#Jtff6Lo4k+Au0m7!YEWvqz94{5I}w%O#K8phNn^r+_etm{U_R+n`3j!ZpJJnW>TpWy252K@Ijd$iM9eX3dUur`b)WcGT8^KSGS$?t3x26jeIfb(MX8i@}vb5bJZK~MX_)`p%~yl7Jw<|_YzfQ`e&H<%WGe{?+iYGl8nY?4B2(4ZD-IKRoxK=8pcU5ODPVU+kl_YjxV^dWlM21yM!-~`4ooXd@z%<Ko`V5mHahF(+8Ca%O$9rEq2l9`lp2p0-mQM^Ekr{Xf&pDxgzIPGWL<U+-MuSgPgf|=lg&D?8yro;o%t~?=wfN^PEFx2Zd%@!H7ybQC7m0+E)cg54TmDglAGbB&r!n&&MLkCLV)gyKZskOPR5g2D*^QL*hWhSnNFmm6m$@LxTUQM!<f|qTFb7#nMY}zHjGd#G9jWh0P-jjaV^m^?Fpww3^_N%jQP-WLUB6do(jk)Aua%$!zQ1WDH*6L|};^`t!do$eWTc{VQ))B&Wi&QR{g9`*Q$38oEGE_b}O!C!Z!F}9+Xx1XMt|FOB)x~SxOs+P?GsvF+v6|#SJwfu}*3}E`A8v~?;kPL3x-68P*vxn(wb;ohDCD4a!y;yP{~w~?6K}Fzx-5|+qQt>HyQ}Vw^ct`PmyO-25PASd&38o-Ws-5-#-#rR3+jZ@)Or6Qh#U0RGIVCkUdEg!gi0rY&W6~Y@^33Sz}%uEsm614Bu}atyEG?tmt9qwYhb<GK~iWW168!9<ai;A@2FvV5B8&`>$~)~s>M4dt`X$kC|NsC<%t4hqbwF>ToBO+jC2UZ>fzB?CDyPBU(<<0uuh?hb$mLDcbPojBGxT&Y;}oTE|AV)9FjN!@vsB6vkt!g9w}J__QvsY?65jy{2|pFWA*raHE?@HB2iJRVmIBZ^}C^!K8iLkLMy5zRC@gkix-~wg{3h0gw3;$Y|<yf^!zT@Z0e$MXV+drWGIl=JkOP78z!P^S=o0stRY=!cfC(hn)C8`K=306os7mh7a1z?zuk!k73L6uU0*_@FP4It(sa3AO5Q;qcgOh2S@4FCm4SO8|AqV@HAt}gy$~iudx)j`(}4@f6^UfU-5zc%6Dyw)AVWM?nVDxD8t$yTau2svo^tU35%dE3vjFrYFTX|I*G`wQCy8~#f{jECn*(XG04Mgs6&P08Ammo3&#=ThhyQ8WB8yn;QdK!D)^Jo5N{?)cd(4&lqs^;#!Mqae-XOk%$uGc5J=%x^Mk>9Da%H+5)KOhBo7Xg)i`dv<UDW1s2!FmLi7+YIw8D^6XgU)1TW{+IM3n5d9e*6>oL~U_^dWH_)z*$B9mASBiWC{Z=mB@=Nyr>5^W-(|{3f>5k+Dv%u}KDGY?e3WXH<VQNl<4n6?V;k)eM^Fz{}H=>;!bFD5?{3^z(1iwzJB|6PO$wl~&20mxqzgy&q3_+*Bbf8iI)Acvdk#^2}4)r|R7gg-B(0OyqJ~17&m5G*PSnS-^EmaOr+u%v{PPlPHKk6G{NT!MCzEGdjA!?s+SuprF!{-J<OuHtS~)Ae<Bv)T?i^d&Hz93E#k>;oS~6Xm7@=W<Y+`pSGLA{2;wwmSH7G=@uwFm+t4-gmGv-q(^(%jRt$8UVc{-hIr7GSxUTmIGR+Q8awE<s$vFa5Zcg{$)412X0m?3R15U{GtYI4sKRg?;X?o}i_2#la<rx8tsg{*z7(6FO07&YRtv_Lj0V?D{M&w>la>e^h3AG{_?n5inl2xYy{#Ox0GAJ42ii0C`c{4WD((`Byv_Zm0N<#)9@>#d2rptw-pQ{6Zailo2hhCjwLS}Y`f-;Sh3@L4m?T;m!ozezxB=l4<(C|OJu5=M&6lywrm>ru0gg{ZxyPf3?{oYq`bMnIsffA&WL4Lj$+IpUKr?ZkrDS3?{MukTuVhdYbAt?Cb9KO7Hmf)`x&LNH@-g>xE%|^jKFw{IuShexJT{C$<EnHQRB#KWMEe^LUb3_P9Hf#?gmG~gq?WdnW|uQ=0=TiPVx*b0oq|-QQ6`_d#c`bCW-Iz}CiJ3^sS*!X&T9kr2!cX5&O|kC5!zB3s!x(9VXvxa8h91$gm{vTM16q3Y<w#8s8%8hMazDgJwUjv#U?~4-{}Z-jDdt6X*(gq&T*51;cLEdlpsGpo}xDI|A1vxSLPqw`v`~(08%8rs_#zC787HiN!J)o2+vR|5}na+25?VYGU=T*(H?{6adQHad$&YaS9zW)FM^gZ2;hh5N^s0zktM^p#}%bcmXnX`Tkpx(h78tOic}jt<E>{&Z!xIj--x$?fxd-YR_`p;fY??6A`(yB6AEj2m4N@5?PaS^`xZcRIiSBvjB)*hoJQi9>r)L!Y6%%K^h45>xdS!)@04D)6OiW;9*Yq5D1@4eOIZelrBZM+!9{@+9{hafZ7<?)t%7tVZ9RQ^Dh$;@#cZow-W<^g2g%Wm`M8(7LKHGN%F|JOYuaqG06+Y8yQ2egRTSfO{=4SeIY(a|rv<Q&8B-9Ifm~$BNA-ie#z?Q)dW#iULPCX7;O+naljwesoqcO~uEst09<E->mdwVyh9%~d8vpCWA=#*gnzyKaw_>@sZ-UsOFu;Q5{<bEi&sor{?F^HK`90D(bZtelF&SXk$t$tvb<f%u$Ni_<o!pML>jVKEOKI{8c36ok>nuUBruD3ET*$8LxdBed5`!f*NCr2UwykCS3vHwi+#xA}JlYP{fE`t%v7S6~OwmN6Lx!R#hsA&b$psCJRR^npLd%d)vHCjCeN7Q`GB~_BjllSC!75!+C<NVJXVFCR|LU{=m|G7S4bFhx8IV%*1mOZA+O!|oK9-;J&kIf$vYYcSdbB!t6nV!m(M>*z#C7?{giU`(k*h#4h9P#Uu6b45GgrqWYymRe)5V?yr(rK&y_K;!hY|}f)(~tY1b{WmS)HLC9^!IkNh?0$ikUKZlof(*SU@^URh<Wr;cXHa9Tt4kh&xajEKG(ZLm!8rSHDDDMCDXhT(h-NT=|zG7Ov=8p|rIihkT2h6rNieiaB@@#n-CUH`IeV5>V^_k0?dfH)7HCetRx3J`thKBlA=`#zulwAXn9+9<pL4$u{8(Nas0HO(>#J1JmNAip-nAduidHAje{S>$z!jI3SO0>nKiRenP1ez~D4ra8JyUcxMX4YbPNLPKHiO)vk-SuTKjjD_op2Wv}jubl75o>r8@FyrDhB0IEuCA_mhE`0fSi=MJNuHssbuJ7^(zaZ=^_#b}DbyW};aVm5x?k)K`Rm;8Fj>oAdc0lFWVC|xF8Ybok%0NRbHNUX2Lc;O}H7Igv(9gh(sM}%ehxxauXYyFHC4>T`-Lr8d&gY?y!>-II*CM`+JbwGDBRCxvgH5kA!?Uw)U=j;XZ`&qA)p1Z@CK1{rNjjI-+?@L*30C5Yf(swRK2`-K{(abxzf#0vYe~#_=vLl=pd<Ov`rX~eAps6{#`__FxtuO*%Iy?n1e=*PQWcYXd&b#PF_M6IFfXM#onTiX{E3Ke0nKl-usu(cD5#7kEWC9()-xpilAZHW3?a<_r`?SlU;#{a*2eOaUVPA*yO$PM&j{JK~D@9o03_ejwCGVN}$T<n)mo9E^91fK4zLYCUbU+WRLnRtzpG~a|Y8Rlq7!!$wVc19^-NN%`?BT{IAigSr$h$Z$BL}A6ICwY$>7NgezHhNY0ZjBv7eziN0jAgQq{r5SJcQVkjnJs}Lkvc}uiq}cfZ6wl1kDx3=#)Ab)6$akKI0JCNHA^>?A~Rp7pM<i&K;%zVy=QNu$o2Fg1^0LPt318bL8{azJ3b|uW~x*FTZk9$+w4)pO5&$g9IL0U;ycR-Y7tRUwO~v&WcF7tSi`<UVv?GBPNd!_`J>uNicmX7Qw)NMBfbn0EB$j>(D_6^#%q_$v2@rzBrDcz{_N%AWs8X2jtuR38PaWv$@zi6TLyxA}>0qsnO9)X`nezw_)P4QB6KgLw4`LS)Le){xP`@5Z^Sr(Bs});ysKqHgm^mWyVacS;S!)f)Bx#6McB<osGwd7cT8%ZP=Pcnzp7<kOc-Tk;ao@R*b@FA$keK*#s_z#F{T3{K9^$I;l%bWee<;DZfw#`5072QNW@AW0;FDpMZgUBwejl+;4<7mBVZ*wzpErhyYe)@`fi#)%^hSKB*RV|J!utx3C?db)=*!c-6EHi(-xMl-7uwDOd^1Jmd-44)mx5p1mfV$v>;uJeLJsb6TEAyKt=A_Bv3M;<tsu?0CMV;*}yMBk(hUl-iX6QS+vr^Wp67=NbW6(_J-3PvQX+N~AW-nI27mFSciGc=9!|z{l-LMl>*aaUgJVQ<Wy*{?1422Ch(BEKxGZ$t?LoJQ|r3*=zYw@7fvXw!V1mZ;Bcfp$mMqb6tGEFd=tGd$&A7q)1aW(+eR!p0(#dXWM2gGr6uDiv|ag!nmM%)s&QgQ_Oq9&-Z*9ZpWYI4rycCqzdgz+|$#^dH>fUir7YzoW0M7-zhh>HV)0eGnn^Oz9>pAekvz9T#Qs_8tgaBh|LV&Y{@h5j5T{hNTC<7Ma_@-XRuuY;(4-sR7JN*Y%@FMo6i#F<M3buo<R_PK3+m6fN+}&;5g67V$!&!qw=ZD?wO&CtYd*~1pyO1FqL~6?Q)U$|CtGLzTXRTkfQ@k(K}`fb?vR?gNu*8XA^|d_b`(Jm!g1+Q`Y{NCB0`HiouBmo=~^1EU*s?1G^=LcI_w2-(9G0R4wX2nd#P@er$0Wwcs(xXl2F)4a1!K;6Qh1KfYL(aNsb}Be`Ck0GVV%2iBTUo3Qp3D`q&|y*p4D>8rMZ!^1}&5p@f$`xRVq>s|tWbj<fvQ+3zxDH`?fYTOCRS%^WF@x*T#@`wgrs!ygJ^br!j<)iHzf3K`_v+U5h5r2w~+d)BFf@(-7D!MO{=)?4z*$Di-gGrhn9@+~-uDkE)P{SbU-K<@hpkBbvRE;|RWLif99Uc5N21UPv@s(ab32#o}zAIFwJS4Y*#-UE%VJ^W3?Aw{wC)hNMPy;*)M6)jCvl?7R58L}^Bz$~ZiU@CfvTzs=Osd~lX29EK*d?rGS|R6ob%kBv28QVHTn45@i=jui*Xn55LfJNFY7;^q&FUMEWE}#1-jk>k*2EI<4EW0_yCm8*=7fm|;o#T96tfZl$h6`JsmD(~CDW3_!fzhVJgw;C$_DuOtl*jYZ_zry6==DQ8<9aVPN@{HxvCwX-812+1VYWlB|$D5H|1MSCj3PDyp1Rr3t2<bK?kcH`&KW-Fc_SAni+)Hu5-y#D=db*y`%rcaGyJMsKU-NUwp8FO*&4U%?|8vs<!F&k?~OX1!NQs)$m5oY-`zH2%GB6{)ClDs)t;;i4_pY_r+3P%OCDl-?I0rykb*Cq~^>}%V@azj#NINl5~SWNtJ|~KIU-eI4lv*XTf(P>e7=B^}t3Rj$gL<)IhD565s<jDW5NxV7!kVF@=d$>W4xB({aOC|53KcV{c9(+{baCEZaiu@5rOH3|ceq=Yx$t5VihlmuyC6_cN~Qbs7HoC<ojIeS|c2Slu9*^nUb?#@%tH^bGGt(7M}Yrz=J&Ax@MpK}qq)dLr(~hKkPp(^w!M6loiNb4g$%CILD9n^z_XEqF2*3kOgEU^vVBE$%zNXMmb6Aw1ULy!}>GYFjO}(zSf>!l<n3=MpAg@<u9?3o8cF88(RUTjz!~l{Kqdb@x~4T2|U63IMsNsXo7;Y_A&(Up3;IFL*5#9p@U==(%@G{F)W*Z+p;wuyWSHTE+ORQQ|Fvv<l;!!h}#nn?l;61VK2`j}jW~gqU8&S%|OveM)nR`Oc@2m@e(M)klK1@$emmh_>;gETGUe0SfxptoMlEE3zx<KS!jAMb*&u#`9Sdy4FZ`Rk<`VBS}F~pQFFozfR%DlBWjmH)T&GrjU(hLv!~%w4tk`pc3cdZoNJ?bJ*WOL&UOGB)?=uooMSC(31lN%c1H=nbOgnwiXmqueGM4c?nd%&>vU>4G-x5CQq*kX^HqOao<aoQSeCk!@+;;M=y}nL3d@)>_?ei8?sL4m>Ub+k#2cYlD?O_Ymei;V-dhgvFWB=PVOEybTVAj)+Qo}OA>8%77^JiB(FoHe1*1D?_IP<(gi=?Ef2;$)X?P1*>9SY)pP<1_QKX8P#nzjdFlZx%p0oy?LKyStFY_tZZ~(J7~Nk?=ZRN#`z$XC_y_pDk483NftOO!_zdG`%T6yrJBap;*>k|Pmin-P!14y}#gzdxl;*VAX78ggWbF2!W_c`3XgK9!W>)idn)S?&s_U7dkKl#+>ru;Lj{*_%NPL0i5epclv%c&o8)EQT!@aN>oUD%7nlj9ZEg^w>!F`^Mn}G*xeMB_O)u3-fj`5Tg#4JBsn&s<8@@BwjDLH+#4y6l2{+a2ru+5#$rnc4i;G8$)g*V9h6LF8m)_;SBmwFp~iLNyHlm=eUhL|g!w9v^bAy)6GO`E}@wf8V5Ffkc-l(@PrMnP1W`y#FkIN=yoG0zmNc3iO>?Nr)U$EMb#N<tGCQb>k^h*E^$E0Z=Z6;>Khc2xsMMKRX8*3^txm7*{<MyUjjYW)&Nv91+=8%^_tfZD|!{Jd)gupt=72ZaK{;ks3x#ac(a0O`Ut+NLb(4*26<3P6gLF4u(PDno)RsmIC&@fK|l&^yK0_??S~ify>AK%5FA?#In#(^#X@=TJ9=Xc$=kaL!+WaH0HjwDq^?jW{BmTDj`MvA3jY$I<O)3Vj*b<-5^8xy@sHIyLA%+1yeMZd{cLY<1gHAb!WBxDo{hOO(r{@+pD#9V`St&8cXjtW%xWsS@O<e1TT#O4X@FHM-Q$34bHI?>HCAv=s^yPq}S+Q7a2acwHarXW>r^m7S8)&PDsC>O?>`#UUdW0BfF*n1>R6K7j9kRnYja)Io+>?M&l<Caw~Iy$CUNV1Q5nZ5577Ihl6L*C6`&W))@na?8aalDqy@C<}^?se9w>Dxe$c6OQk%b+i`#h%RGwe5xa91>QWVt)Vc4J2GF+Al-?*xK8R((KvIjH{rrhFH@?g6}QVpL#)=7xZBlL&dMA5S##y}tLu$XMb6lhx|8mc6R8W2kgnNiz!6TFt^;cpIustGy7~nug`D=d%J3zWqb~svn_w?5K^0Mj#lEVrn5msakD9Ue@?H`u!}Pd+GNotY!<{t>1?GV``<BO2UXm{at5O?%Nd~<ni<8+H2T6Pd77kWC>R`IAw$IqmF1q?mt)Sc_HuU#C8ZgKtj%Z>9Pzif@wX1-h_R~3{t0B^KSCfQ-Rk@Ptn;V8injLrN!SVkLFoUi-Je>mlcoooeUZNfsBI|aT{}_L=#=NbWThE<N4|1UkU*F2<s-ET7k>-nLQ+`N=JDvk#-db))=YWiUi$y@jdgR8Z8(SxrXXIhPso}{J%_|x@o{%ujI!kS&Z{n9(7x#PRsW8C1n<PjF*JVxUn4P;lpoZ0OZfq};$z2@Iq*f{`J|eclQJNG<T3ySma}?HYK(z4rTr0?^=o?&>)*Kn2ng069HWgRnskY2%P>DwUQaK#TQQx^7GcoKAIN^hsyzaymzuWjKb{)+ABlbqX_$%fLu!N?aL(Ec{fviDSEV!pZy;+QGlE@^wZ_N*aA!(6Bm)ikUqoIMMN>JZA*J@7sSwAZa+Xs?aY8sCyE0T$Vw}|CG4?QIfQ74TuI|muGArV$bapzQ|st^9&b)VBFZnKlC#Kb~Mw`i9BnsSx-tH^!BzT^4^kZ@3Hz98fqZXnM$?1{bTB(QV0c2;|1_#~#&_)L>1{u#PP#XSmqt$lmljvKyTN7vvL{QSy{CHri|_<<v~n${1h&kZws!mnC9o#(Gb$9ZckC4nIhJ&l*h#iM=5o>vK}8eO}%Bs)(ZKB|=hYCmJSKTJLoI+NiwHBQuR=CyQX-79H&s>|6>^9PoSLUa5ZE;uSXEUVblR~Tv>pB&jc<Ixe<#|pup^J~5hz&o(^R$!_rRQD~HSfRLAG`CNT45YOv85OwFW)2JP-vB21nopzS6ZHpE5uwWC6zL%^mzWu1N-Blv@R?8mE?jg?h~42crDkN-zInmIG?a2UNstAqXFbR}J@8aah#)Vu4{5rqbO;6*&rx*%B5SJ(Fmur+!wBL6Cdf{9coztiu30?=N@z?!G8XX@XdR(47`n&JO21(-Qz5kdo_UUKbg_y>(0gBnzXEPSC-d_N1oqw+>cxos&(?EY(A;znxYad=T3c)C^9go>*y2<2+WDkLzqyL0$d2>;RIHe&?YZ3&u0ugCiAX^y3;dS=8ih0u8GxyvkOLTdk+ElZFG;BOu84?45rIMmb`|mf>HzBi!MC^z0ua#bhjHbzzp?JX35~Jp1x5R?FcQf~8rpY&6><2Cbmr8yfyJ<y@PSDM2na<)uvPFNVh<wY@kLftih-&Jik?rH34YiOS+qeWUfDQ|Arv%VwOZYKhkA`}k*PjYh+X(tn($~O6(3|E5MY2Yzt4g@nVP}ti~d8I)FM(hlMp_t*I<bem4rjR+$2B%0>wqpz=PcwV6x*;e24HVsc2^C3m3=mu&s+c(upX<14q!Hu7w7Be}ppO2*dxDM(B$-6E0>yQ-mn*A+^@Sm`qqWuTpuUy=;LxrxDA7Id!B5vLTiavZ%Pwv;*Q82o?GXa|-~R0%zo3JPD%d^;>*NIS<mgnnXP09JO{a*2D>?pT&-tx<fWJqVn<JfJ))^iyrauM`P(I4RtXuZ~#B@I@znrqGCv_y~quLBBp2IE@aC}8LQUb+lw)9P)Lko6BjTEB8P<%ht3aOB-NKK6%+H2OY7H8)1<WY)bJcga0_bK7ubQ|VFeu#tLDL(82xR*c6Z&0|JG+D4$~)|5Da2)@Phpv9~@y%R!e2M^b&^Aq0Hb2YnE?1lm@RJr=v>~hUSIEYdnJ<ka`SZwL}pfQ8&<p4WqGUx<JO94pViAcSl@~#9y&}OGw06+=3y(S)RLu`Fll45X@5<$AVuGnRfILS>uNeifo2`SVKkDd1B<(nt|a7=Fn9#bz59$1&il?SQs3jjABcqG2C+S6@uMWCJaGq^_h9IOD*9MLDG5S4kI^^X+43{IQ+oGO;9IPKCuNW5ytpJ1OtOv6Uy&Ai?Gmqxy7HU2jyY%U$zgZsW>u0T0|Au8#qUNd?(N$Qm9~_FlsE)!Z11uKBSK4=R2OX;-F1S*c@|uSR;nq0ZwZ%=5lmqYS@}k2+4QQX99WPT}S9ynrEkaA*mzAv50VlZkR0F#M6Jq_k0fdn1}%2>LalW0H5$=B5{KX@2%9J_GaAS6Qm2dQO_wKP|9J*40iP~dSR&AIP^X%Nf%=<PLvlu5s{=2B@iV-w-!&@&h!tfjyy4CKE;b{m8dwgk>HM!fRxW}#|f*Z|5A{TWt<{nZ$-hLCk^Q_lz_S@MR%XZOn1h_j{iZF1X)OBqN2(g5i0`2?pe<4NkEC<ghT{o;)0`H_$pP*+I}uFex7>cIv!$pZHGkkf?!O75`7)!QYrHUst#dwM!9tH2+b+0h=qZRaL2;Tyq}B0G#Y`VRwwol1&2ed6Gw~1tOH}z2_R4uD2D^bsU~P5GW2x%X)H4jlk6cfnj<F1x<s^w(4wcpZOM)1M1w^|tOIlf7XbYtYG~_gBkf*D%Fz%2^qF5*?I4gpQ-KXr%L`6^XA~Mo2QX96NcVcuens@l@9+qI@U^DWRhhyXIltSt`|k>XF)2utiicPrILP!8WoA?b6Vgh5hG0|C>cOf(9zNxJlPYQ)h{z>Q<G@Kw?Evwyeq8YsVts&U7PUkV^`Dja9swyxk1e=dwuDBZ)sV1JfCpG5iGr7CppLG|OhJ$DBNca~+uvs26UPGA7tL=cTDFE~o*9d~{=r_0z+fZkrZm9sn)7#j&u5gmY$(RVjEP*U76oqFvUzo|rVuU?@o&csOY*u&cl?dGBg5fM#Ep>8s4sd^)=l>6Bv(9*aNKGYiN>v~nfFwu8rrn(_zaSfh+ray?lF->mW0+2k|ZiP)%j`DA*$?!UNLBaPaPYiv;`|Lh_Mnh#UDSS`tPEg{Lltp44Z#)PVbs|oRU!`$AB2Vhd%Gy26x<4DbWmskhr{IqCoyAm4G}hMU~mB(ut1riz<OcaCwyJi=G?(N|+3)KSxt3a=W)yPwUdH?LL;z8PI*#XKKq&V$n(L@xwmB<-KR^_iw2&17w7CVe<XRA4snuNZaZ_Vss#NlsaL>(wz!J0R%T~>O#xN5UW(HPhp+R5*W5<jY(LErovAwa4^9lU<-B6uF!^l?4oLTe34OInfafcqR{>aW>QYqg9*_1V-1M(jqf24rK&YIVn-=;1saWh%;8W1lO^lsk#yvn8>K0KJRaV*(s25gbO!|1kHZT-v5N*p<1wy;5^uEA_}`+;yk`l@ozfZFv`aI+d&v#NXApj8Zydj7!KeE%C#aWERWmU9D<F3p9e<KPr})|?>KUbkQ;h2wP#0j0<gci`J*oY-M%e(?=y6NJRsW?bqv=lHI#J`QtN-J5lUrbI8B?_m1xuixyG*2rtwZr^2{fhEx})v*V+#2ABfoYz9Hs;jbah_o?#|EeOm}+iiTPKH0?=CpPMkCR^RVqj8bBf2R%6>NxgB8p%2t1>YraF!`M1ps2UFTfD@R;_;<Wt*&udS^_^iofr$LkZpWz$gB(g+%&55K(ug?-4-x9mKUnua?KuHWvxU@8|MLUuPFrZTuwfnS~L)VwU#8B1Vg@Q=gF>TMn3sL`_f*99ufLw_yGWm=h#%uXhT$CAF)Qzhun~r(!3vi@nCcCgPs~7D#9LbZ9{z0xsEIM8qN}>$uNMw#Hy_qGVrFv?%m73aoH!g8n=>%SC!k4P|CvKw_48N1&T3_TFv4Fh~OZI4oYGZT90+LcVEpS2d1gQ0vENX|wY8-R%Sg|0Y5Pw9AfzOdD<H^8mT7EJW?{!4H*X&VsGX=YKoThLSMnvN&D<g3vdEy$=4Cen*Vh{CKiCQ9ps4s1g8EW#rx<rW4zjyOjUNh%=+yCzekbo1SVHZ+))i9h1T<tZ`Q6L~isyNNpqq6=zy8DjoLj{`(lJozI_WgDWq`Zw&U<i+QFr{w>?+=9i4W|<I`%{U0{A<T#QECbcrw0W;k^cS=+3lFSWLTqhW&w;Cvp;%UtYt%a&g%n2o#2+Zr}Hy$je-C7uR{Chg3mI>>K;om+&pTQr{}*909hgf)_{izZ3@VXoCkk^h@)VpuieBMWPSlr`5#d|1XmCc>A)1}r2+uQ^ajvNDOoL-$iG0;B{M%*@&%w*kS+=W)A>H=fCHi}Js|$q`{>vJ1lfOPQNzraOCK3iI_QwnN+oY}DjHKDXG;Xn^YdCsoZ@@Icnipa%-Y2C%+%pEIm3;Wl&2{MG#dP!L}?K)wx{nHb#ILn^uLIZ+48A4%z$uF1PY<|K>6(*xiA2s0o|mX!*_}I{T0^!U61s?V~i$k$96g@<e!X-$%)5jx(gA!&xdo5;7xesN``}Bf&bk+KJIwSlr$6;&<swlU_SFeWJn7jY}(`^l;U3xlGKnZTfQLvDU$XhK`Qvmmk<H0U4mrNsSipFpQxw=jGul_r-clH8{{>m)e?U(vzN+W^Z246E1hD8!5$a4xwd^qnVDlkRDCv|8AIuy^cDQgW1&UKfqhdrjD*MOjbw>K4BrUv_XAU@O@~ldh^IP|qkNAttRbwFOyvrO@O{{gs2iDmtg=$V5$|+UfTNEt(w=paBlo^->lx}O4-@FCG&UchJ{v@vR8=uIDk&ynGkMv-*$&0V#$a`h;Z9wzY|%{n=3~OU%=Z@)XpMkn;n#;~_9F#<_n>E$h$tJEcResy3{cg}Yq%>?wt%`QaNW9C#g}tHK>4ZQj&GHX>|NU~p}2b{!(k8y+EwtFT)fBe4Vy!B(8R=-+-M50l9%d@nva=`MzkJfrAw#U+3nhyU7SoN_VJpccisrz!1txwaF3x!v3c#9Ra+f)V+2f>Y!zzd{Vkd5xH<st|Ce<oLxlg+!BWG40tt6P6qPb5<0i+5XnYnQ_<LCmjnFEKj+W1%M&_0K>@kP6&?z!}Gfx6ZlB5)sjB3@Ajmqx=^Cx|p`#t}mAO<9F?;Jdnp$Ft0%#rQK9RP>?cgT2LyOnIgEBO9(wT-EozrZ$O0&w~Qyxtk-C8Kbie%n~5awLaBCp&T+PKHc}Pd1cM=2m4N%A7cxmzWFWD><Vq@%k~VJ6h%>Ix~nbOrTOT0n<*e04ex&^Bi?`9LQ%hqONjw!ze}jSMB7;vX_jg0Zy&D{6(G8R8t@gMrqnw?{m^u`j!VunqfolqArD~J^x7xSV;oW58A8HD^aH~#<Td{pP(GBp=RIglHNEXhp?p<#|cjj)I`TEP`h2W%og%%w{#bQf{F^HB^Rr9mrY=vW8sE<ZGrHuFZ0}kaRw@@wPRB}AV^!JHBxxFIX2vXTTqaSjp2EgRoP(`sdVIs{_`w&XcP8RY##lmKtxS#3Q*xXT{Z59-EVW>lK@3>E8Llj^&3i=g@^xMCefaLMK-dB3qivf(r1&(^>(X7TpxKyLIa9Cf*s1W5akN56L-%K@R2_I-D8^9IBgevg^*KUGb(aSwOBc|vu{^E@F3D412K0LXfNT8LSfA{qQaf>97@^CZ5C0H*2)RR{QYH-v(wo2Uj>v;9N_W~th6^5I&|EHfC+iTC*O?jc*eJh?tihm8Q>$W6F*7gq5T}WA<M-I<Gb>$94J(J_8PEQCKi)K&?Mr2W)TxUGTFYC;OA6~!H5Qaq`+Jn7u#NG0^!#pPIF-jxGJ@m5j~|ymDN#|)n7urD`e0<r^J|9q<u57OBil7O{}cpW(_{o+sB7hVB+w-g*mv0zEZLKhp^h34W69oOJ3YZvkC6W6tD>PwjX*=jN8HtM%vZlM7lze6_(21Z}QF;sR#LOl+?o77uf1|cl~zkChgEBB)`FJ9v2u0s}&3<CB~T&wuZGeWLbnCoQol2O^MKKK^DKCYk{c{<5?an#@k&uH?ZiK$QW1GCtW<hmC&P|*JiN({F(xL+ZK;tJnMseA^Bb0%s-aELQb>RD;+-a=L|tJoAu6+1B<-<F2d!YLW^4=+gkT;|3@afkvoOlR4WcDqDw9YcB^C6MRqbwbGAUB!Y;=TK(RvRurG9<<Hd!t-LJ$I=ZRwHMBybUbYp8oaQ^{Mgbgn3mASCNLcchR6cNE-AOB<NHHaj*C%%rl5Kc}XU&JYGN;Q3B<(jEah4iojK-e~iW|t<D8GS~&<N-*)5K55f3R6G2dO)YYdwmB>o<}~Ra*H!NI3w<)u^x%(I+l8o|Bi=JaqXs=O3R6nbPe=*chp2xO>E;up4xOB0-I!dh1WzM;wZ{uGDCm&*@y3}y6WO`X$nVGsF5NpgAIbGHTL^sb<<)t=ft4iJ&m-j!Rz~`;_!9_cF8AzY#u2?K*g#k7(y*%@TTY7r|8^5Paeg6ey834!+<*Gq{z8nNBPfuO<!UC;G``0u!%6SJ_o>@jVTKz;g7ae<YaI^gpx?rXUBpuL2<setGVO5U6wP_Qb4(^p3^OMN>lXWX0kDC8y=c>Rl87F=meh66#?L~|FKYGvEoNTLgnEGxiW6!SUaxh*|f=ZxJbrKn|^mp_#>E~WTM}2T;P_q0>yRV6mPNR4oB$^1La&KiY6DA<0Mn+MAILFYA<U*n24exx4@sNDwD8~9LX8iywctO6zOQ1`Q`?1wvj+Ckh54Yp-rZ|au7&|QDQ(?ft*4$P*)8Jb9z$Y-GLM<VAVj1U$(m-Zk7i4v)FV&h-p>&7n9Asgw`MAR_p4RW2y&c)Do|moe=4nL(7pRBWO~@Kf)Q?y88WczES3rDqKQSe9;$Bh*`V$aa5@owIQQ74OlMWF=_SWlN8&$TiTc;DShY5{(Om8hz_hxKB<jq3M~6UOrnuKrBVV(S~pU`XrL`43#HXZrLC0;62q+tq|w-Lp|d5@1bM5Qh_dwaVfSEIU<>uM-5BAOBj%+&ao-tj=Q+0%z9!*I*bA!wZU8NhT^~_=ld%m3=eBfcI>4%LCcbDp691-H*^F#GY8t&;j8mNmup|k~-JC2#lHE|m9s&1p(~<t4j0gBE7h2PYS5tVlN~db=3>U#^mf&c6+mGJFXYcI5I}!@oE;D9FL_*hswnK7SId_ZxT9;Ok_EzP?kZf3LYeKwDkOYBRDg9c7##sxIH<QofX33WqBBreD<u#`DxD~|>MQ>I7!$C>(#V@%w!eXdPv_o9k&@(;UXmL%8cHSIu$=Alk!A75tzgySOehC@W01@2b{^6R)Y1y`htAMw;=MIxaTmT}fIL)X90B7mPOpzHXF{Mi74%1kY!==ExvEMav3JALTYDer*kwD5FnRY}DD<mzztQa<pa6M<o>!mIkW;ge?#r9sC1W%Ra{7uDK{5XR!QaXLgWpXDDW$}W)5dd+F22UcJe3j7sV|6?Ks5N8j0;Pi8%TJ2P<7aA1+3&xCW$%B5wLK$baa4C%i?XcPPl8}&)-HN7G$X!CXECa1Q-diHWF}#o9ITHDXHNu@BzQJMf6_2p_RqGPB9K`?4;=yQ!2oKa@Dm^~bFv)R&Ra|^&G^M*dbK`Pq)aI#DND&a<~p7f<Ww*q0UZGx0h>D`_B={f+vXCQYs5U{C9zOLXVvoJb-8o5uFxmMiV`9zS&B$DToI>=gl3AkYDF8HnsLj2QTZEDX=z)dRdDFvluU+PGU<Ryp_$%K{k^h?Dy=TQAVk~#l6BMyjjS>mnwUz>t2!xzM9HElL}tJD(~CKBLQ6-4#EW?Ho??&=wLER5n371&?IIeID@4&zOqOk`#M2jN(V5T;Bjx~{`T1UDWrR*6W+{S3$j@>){c&Y`f`(kKwy5)kX*TEGLOJ0>Yq<IHiKYK#wIpqsN~%OF_B6}9c$%8`5)wO~gAQ+*UtkFlgHxqYr-rkbw0p6fE@E<LLsDDZDWaw0scR8_BtDxll=Ht)WMbGXxw(>IS?y=^<U_{PwCC=>NF#55j_V%B#Q(GxHtwL&WL(GibFz`4N}N_ES-kQDTeiH)r(#ZLLPW()|EX$6Tq$<(IqAkOQ@v_x`ze{oK}IjxTh565wA8j%c%iV&D~_~U9u$U#<?$IIa^2j8b+|qxtyPW8xEDtZRlJ-<bSW>pmC`=5>JMYdF^p=|OlO&uCkBb)xSB*9#9C!eKZ(rDxM=108==1uh1ejk`6NWnY$oHKF2z@M(s!iQKR%KTO>*=Nk7pZ9#4npmf@p@GS4U_TlRW#hL}scaM(Er}Q?#nIm835AHQtP3l1kjXBu|J|q><4?jn4?9$d%W46FssnacQdeDyyS;QH5U<rA<Dvk7f?C!_r#C)SPn<CnxHL^#x+H=QQjYf9|MUUr3LV<JgLhjQ>gl=il>k%@mc!o+^%Myo$>hGeu)HYOhZTCtS5Kh7EOutV@_ksJ2a+VUSjtY9jkuye925m%DtPXhjn;ex~Xe++X)=*plieE+z_1FWQk{PnCGtR3ybMQSOM!td}oQFElja%J3=?5n)V8|3phiB7L#w^0;i8Vkak=Xl$BB^tSYML7H*Tk_0CU16!K3N*mWor&owxPsJB&S>|aaSJ6K&1!p#|Mq8vZ#ngvfCM;Zw!jj|I3{A9Psnp<3sX57gS^rQyMG>FUEXB#<{fktQXi^c8M2NbMDl)8=lc1_@?ruKPxk!CBLcC9uDXHcxk~>Xj6lYYGz2O(u%)EnBq%{{zfCw2#h;RWZLI50u1O&uF1SxYt0!bl)$N~isq0<2uB)Ws8BCIhB6QIIjf^G|wKo0~s9Hvo001+k*j3A-H02@?*ut1@Lgaz=x0E-9A0xD3jAOHzb3lK^R6f)SM^1uRxmSUuOa1XS2JRoqu-~bFTz+l1-J5-1uAqs#n0m23c0Kz1ofdo1?NfuxL00YIVelX0~^P$#=4hul|V8R3vL;!&T2CycaCMXFWfg$JvA4CNeYT>XB#9%m#1|HBrek^F9!32W?2OQ2;r`(V`YAPy1sr?J<VoK39BZH<g3aT(ZqpGVWYqzp!s&@s2rH}KPGte6q?YHDsR;;*K6W7|7Y30Nv{re)-?kc5oCh|;LFOhjzcoBn3HJe#@Xa<=->kOhdl2}F5j)n1HsG(>4dQ$x*$h6{!Pe&{K(%jhz1xcLgV<yv8psN2a)-j@@&8}9FIMXpvC1&Y(BJt8x7L$(>lp5AQL2fct`D?=Bl>>-=sD#a}3)~5M0Hag^3={^5;Xpx{W{Q%jvIhjA$CI6xh>Az%@PHUBhJ#WJMMFG;fCWSV03ZP5+z21I7Bx#nmF2>s?)V3QyBH9>>AVNTo_97-(k28KQRJz*==racK&dt~H|8iYi44Yj=!%{IU=0L@QPh&H)~}#|3vigQ;asCOfyXn!L#@1$OthI+kY_rEhYC3ASkps583~9xYzM13P-%GCWC>1a1wH7Q+K}az><Op8gN^W-co64#Hu@pwS~zq)`*S<NNN<QUy7KD6hM0qKnLJIg;aAp`(oq>e-=BaWCVr5LVRUHxEKg06Dj9}9#<!-7+hXox{@<=>he_;Mq#dFM<wwD=DQp}f0=377BQOPbFBhAR73tDPLI3*e!Ywi$!OjY-=nU7G1I$lB@#BT}FT4dNadL3o9vTKHxnR2WW~QEds8VQ8c?Q)wURfE;sZi<{<(@#Ii&lTgz0D-Px`LL9N8G=Z;i7GitSWz9WPAu3@UR43dFMR60mK!aKr&**X95H2B}?BLa$>DRY>H?W@PQUQ<Y7t$k>ZX&trTWED%*&)E_sghMpc)F#;lKoozH2X0<ut}kW_S6s<a^6w7?{c!4}2`pr11*2N<nXz5WFJ0d=N$4EL*e7F4i?b1ew#m4v)DEwk!kT&}K-^qfC%e47F$v751zG-@;GH)5o!X>+OQFz{bdY~}XdV4c$xA_(UA*x24REUGev7Eskp<~b&@!+tJ<4ghi#6P2^mPglo6SjBuutHmMLe6mSxQZ2A$vkW)e!PHpxd%FOZhSwi%)$gb-Hv{60)dsOLAg{apMg1^BCA#LZo89Umh?35WWfXRCEkw<)IPu$9j{yF*G;MCoKAyrZgFL~`jkE6PjC`q(kd-#>05#)zaq*LMiHDE;+Rt~(#Z?Z&;>zKqF_O`x1jCh~Qu%YRir*v(M`>-B8%Pi~lLYE%0kqNuH&f8)=-Zwp+}b9j`fL=j<_{~Aq4z@Mz=3Qh9VW_^w`^iK%8g6M${-lWP&q5z4V;x(U{MONJs&Ah>G!RqUeINjM7?ZF&B!Okf9M47D0Zusjc@tBlTz_XGN8vBCyTn_o~=w+vC&bENs8IFqIvj0%-k8em78N8mY9$MNlK;rLbr2C6}v(*q1xAAd*}jO%7SYaiTDhgta0GY-jikPeixB)-Ay7(k{m}gHyqz0ce9%2KzTqS<WhX0?4$1(=~qJa^8Hi79UkZii>!O@2mrxaIhYR7XqZ_CrpTHPw0{@KfJx^uyrQq(AZtYtDj)znvey@U+L!fJveN=7F7H{ND0v<lE2<dq_hmC=Vo7ll4$FX7El-P-W<6&o4#MGg{|+>KV7T%jouQ6}DoTE|`)EL)a?h-NLnR{NLUSyYX%0U6*513_FcFBAl`ZAlbb^XQpC*73=C+u^&lx2s3lr8{eu==w*JyYwZX@K_a3p)85m@Se{Y)Ht_wz<J-oj?1RRJxz1s7T&ev_j|b?`eB34a5w1x=A=b#vtc+~dn*K*QSzxd_-k_s90)`bye+M9ZGfGIHhy>Ao4of#ZVxV1bgignwWIoU@5hrHyn+*leV{c2$$`2v2TDj#|Ufz2zw$FBS_erVI-Wu1Gx0(y}ruZ4&M3z@dSn035_uP0Heekf%0y=AYQ%jvdI{ak(Kx!j*)(7KfCqvSb?Y&DUYD4;TqW)yV9?##xj4fdT;m)1%mvpE-VWgg>7+cD1zaaE~wz8}gn7fX@>KVC_jDs$?V1KsdpV9_hEN*nT0oGChxF5tfKWko%!+kR3J5QMLsZv1_+#QtjBm4X>JZHIOGFk8f#Foj*g&rX}!ZpoFu8tLv6wH%-!%MV4~z1{-ncPiu*sve<|;=^kz$AfB1>SV!!{KfEc$LE?qnOhj2Bcf!dbl&}+w2|i+nj`VGL4HV-a-Zm<JUe>kcL>G+GTMtX-=DZ<j@Q|yZzB2AARRQh3aT})O0Q!1=wvk14-pr~*fUSj}T6^NQ@$>Ls86<*-^aaAmd<$Hnaiv^?qWavr$}$NO(-S)JRWLG+>vdS^IoDP{sBNayG>@p$8u3-(?F1fiTJg0inO~Q}<`Lo#lq9KxPFgA{?gx$8?z#csf-^xgXl+#m!zAeUEbrx*YgPW$2Twn7h=NgOH~J4uTiaS=q0OJn%B9>P*&;OFL=FDez9gA+FrUggj(gJ*rFN;E&Rd0I^U~UMkX;Z{Oqv<l6fLATpfvF7g$GZ@a4fWaA=g~$y0GiJyP-qePa(E8g6PE)<S!a7F*|dKF3Og<lZhUr6^>s51iKqLi<E(rM(Sntl|(h|;fM61+c|k)u_j=ra+>Nm9cIKPq@f8;&DNn8<TdH2QF`Z1z>_f<<HGtq40+hu3DBI@EP@K(SdrjlTebZmF}L99x8eU32M36y9K0#<%HgmX3|E2vHn&u=XCLJ<TiEmSepDmMEdG$oR9utQh})OyL^yObCt##?eIk<{713%<PbQz#ZilpP?E+LaO2o_QXr%{<0-yRb1DdIhGZ_d4u^8!lxB64U>7HNBc&3B*&jJYVag|2_$<eMi+<aSzAHI0gtKBxlEzT#Q`4@<#D2MiwocuF|>*SN6gkAb@u%Y&*SK76vqvf%FI&=-ZKioS3yDEmFI?0xi6yF!O!s~@VZ~cmAV5h7gEK}F1$uCu&s<u5`O><y{e576Ldk7;JzGK^83^kg42kq;E-Dec!9KJtNWb-~#PSTco{=t(?)-WY4LP?tPW3kWxM4a<b#CWxm(B=O)0DY|d+IjB_1^%i=TX%G=mu#oyZCgmZ`k|aF_%N^~zs>?u=_pi7k<cI?t3moEhlj3Onu$VgU6SjuKw_~M4pzhFI86qVgN2n+V?kZ(SqexvW8`36Iec<84%|N){bm&>nVX;_W%Zw>WGjs`PUI+MbV$dV>mtODgN8Y}4Zte03uXb7L_s|N$N|h9^ovqh#<eRuU+SG2@)-vi`}iSj3kdw2`dfS%W&<!{8Z_&fs5Zns1HqXc<Q4Z-(7Y{*MskKhs^o@$$d5(?oFuA=7-yd{vF1kT1B|>NUYk0wk7R9-;{5Tnxr#O32WFjmXLqGIUaD&gP?s-n^ohkGM+I!}i&}RZjfN7y03)&-2nHlvg9$X1Em{|cZ5Vk&c=q2f0_kxKpmvGSIN`HzpzWDZvTi6)G|s(7%DmteS|shnIHo5_V<+4+7L|vSgt+3zixW*bvw^LDroW;h*kUib;NCU-2cX;rR6UeUn%^Q(9E-j6s!Krr(wx>MiE%t2f*;>X+FDULn@V~Gq_)#dj(jLg;sG@D)rWZbW@I#)K*?>Yo-AY0gM4k^kj$imw(X+s!G=UHXE`dK6nbeW8LGPPuPeKP3Jb4g`NWu`SJgDrZt<)r<~f$C@Ja{(i>Z>czzC|tqo~TQqP6#`@DwL{shby*BCv8kDO9}w?u`#mc9a;vJS?P8{Dw%om>9rdY@rxVQT(-#gq+|OEHr$ekzDw(l@tTzDT@XMYG)3$FNlBEqc^^~IS3BfBnuMGA=v+s0Bv(#vSELbQO<t<^q?+0-$uCkkX7Nf!1gBB!_E)Nx`J)A#V~erv*(*X)TeZX%IYsBS3}$G7pu}x|F4(&Gd3Kr9$B|NUMK=&Y*SjqA!IqO)qPqFUnwqBY<xkCSupoGh8+Z16`>LYm{LHRxUQEz&=w~^p`OgMy1kEuZL3^%7#O7FBT&zO(yvG)wjkBk(j<ZxMyV>01J^b(eMJ+7OK<Q~DPnjOevpl49Ij_9G<mZdLRB)_9PEDd=69nc>V5$%Br!Hitvr|rOczj;g1A#pHW}ohI>HORjI{LPT5aBNnxM$<9eQX&m@jScVRFuA`+5B_ltCOk2XTtz9U!FNgIQPvW2ci*7+5|dQ<d|YKui}At5}rq7O5nk;lpeH+wiIq4Wkr?<P2XxEy@erurmXE5}1BxTxp{3%2#-3poKL$K@X#yYcEnG_*Ks&vwqJa(IDxt76=IC%&WD#`eW(o1Im#tqZ0!WfZqs}j6sl3U8Q5SJaqum^fDsC(drd>c{ph9h$0bD$B>Y=S(jpN?R48{fwbN9h9q5F5gnUx4VrZlEW57(%sa&kIb%7bgxxm!p(=p|qn#!W6oO0|Y{%oDeulf8$35M6Cs^X9pe%3w-v%&qDUv>2g2b%QGZf0@etHjxZ(hB~Zt#Xal{f;*66jQS=}~o00$6}xwnf!@sHda(yvz(l0}u=3dV*D>71)epMv?PVHA7xDrix2c8*$mIg6xa?$QCnD1x0@q&dp$i3z8?}BqXrwZ#xK#^GC$flz(f<;cw~JJ6C-G62bA!B=K^zham9i2a&tbdiLEgve5OEtg^ri1CoG5Agy3EFf+8K?w@NZkO9ncQ&$*9<>G4$oqZ#0hCYy`ya6>3`Y^>s+;#MumF_7SKDDFAU%KpkAlbG!LR}9CqC>-5azNKsfgt&XtM^-15;ZsJY}m?{4y8@B41Eh!E&xm{4AG;rPv0rbzOYR>!W)eJv0V%XJtcjw`TrjRX+{&_MuOHU&L0_IB80oB+{rX}5jlF=ufONGkr}<Gh)6PUD<uV79Mw1vYwQo=p#@htb~5C1FqMa|)TfMIkcphfNjyfH+KdZ)4Dar^Q4&V&FD(+r+u$luS_Bm&?oa0V^4@}d@179#OUaO*?oyubS{r<7+P{~RZ#2k_Xe9GKk(HVaEC=VP^}#|^?_^rm?UKBhHBucEV1kfsBc{mnKfnM*L5XP5VNA!{tcfAC=FEUE9qN(%3k=1JbNY5;D^-uK!cWUsP2~YaCC#&A$~4w$Tjkp@oEo?vNe}G07<yf#A0{8bO&9^D&)jDxea3mH&dK#mfXVN@CkN|Tu1T;oqRkA>uk+gRhCLw8|7p@i?q=#gb42RYoEV$Pt)hX-<0yT>-;%V>%f#LUdv~sP<JYik$i-9#9MLKO7`7dzZWph1S-)p5jfCfe6dU}GsvnS1n^vbdp-m3@f`n7l3?}puJk`fLLXyX7B_mustm}PPGtmLEDi#;z8inbW^87s1{f`qLPM=n40#P{x5>X_wnQijo`}VPRuw~fdg>|$*uF<m{tp-S|{OT}SU!%P$B{&kSO^^l?GG1x#x=)KysrI)Wz(h^QmebH2$t;6M>;k$drE1}E{`v5G=Yyj!pkgB5-ySC%^flRpn_ztB{tC@$tQDsA;+V*F$v`+cHT)rLL;D~~CG7Tg5=@gQhwf)T&^V`evaAs`z30#2Ao+d}V@&g$Qz6sFf%hJx1O3I{En3>xk++_BaZcxW(qV~{_m_lFt*tiUITYERE9MIC9j1ZUvH|{!NP5WduHEfDCo|F)H?~CY;7a;;s|X+eVopXNr#<#;gl}nB$G<WRRGlS|dtarHAuye{kM)j<Utre?(7z9q<lW?EXpM+QF!o$peqH`6Ab5M>(g+TFGExn&*taHq*4MpHEP5J8-`7{x%lAr?KnG+y_bdsFkxoy36Qm!!2YH{#?lr7N)!qwoOO24EgITB9GY;6QVSH>fbmz)m4*74@!W$4~sF0x+tOxNt>1#v2&PMapO7^Nu{|^FV#ht87gzZ85xRKso57cVw7Lcej?H)*N5QZ5bh>^^d6a=XGdO3B<i~MjADEJ7KW)K4vVBhGQ)>u@wPIrs~`<7Bxi-le}3UqUE1)z8qmz!B7fzE(#^)^u}Bsdhy|G#n=v(2^$2-~dlt9`iCv3LS{$xazqpu|dbJU{irryUxXp@&^FNY{Z1Q{W>;%oR}J?hcBr+zNMJY4=*AM|=XRDg)a-a3OaMj6U<2NtjoP+#*#9EjDK~`rNAKl1+0_R1+2XXl=dXPwO^>A1t<Z^Cf1(&<0qFrXjf-pyjqK&M}8fJ?ySa07mMjsYKB(X~h{d<jgOx;dpN!eYMqD@v_(p`lGy3c^y`q0dul(ByKafw(wZ50I){vV#RLpbr%kBdy;Ieas4WWt}byLY|!6CJjB6M=){1RFm?)A%ZwX;DT?wX6HK9hUtK3B?~9}W(}?77EZyK<rTtIOW_pi=p0=2?g8f8LrcIn+$r}{}w<ks*l3h3v;d(tHs1l+LggS5p-tjwZ6mv?q1S#B5E!8JLmb_M<6_2ne?WP(#jv)4l4#2a8O_-(4RVD(4usVItcZ$$VU52H*l;GW08qmv4b)?@bLedfV1I>Xq#vS7Lprm_Ez=0p%&~S_8bb4elVL#IB1opPCfDjGC2eiN62xZZ9Tv!cXO(}QK>s+%*yCi%=@b`bV@^948q&CN@Y|3>>X-PF2O(vmVG>h;Km(O1km_JM;Isz(q>;l&*%XIy)M2ln7LC8(>ITopL6ZO9%>IclBgGjg0S61>xy-SaS((bwcJT?JDR|C2M@hwLHO@`C~{O=?;N*|IMmJnodfJ{mvaMD^V_`6SbOsfX|Sa2ZV56A4IQNr=*$$!K{tW4pSQpzM#l9e*;y*9W3{r~X#5CWY7-vZ47)N|?1?Ib%D`$4MNIf_}v2>U@vLF&Ey?+EPu@osky#zsLH9R>H(>5tAi%DDs!AdvSwN@kY)C@38wP&UF}#%`ZVtMK;zF}6Nv>2;}PT{OlqxumOQT-vRxmJxX^N*NXK{ad=%xbPV|=Diz|5e~$WQZwk|96#TMaUr$r4kLVbs%*des;<uC>NMr(S_gWCbx0cq6RN*)82%fjIxv`GL>=$$@xr9u4WjMn4xP8fz*vrCfoXG=opgz<8mX#wyR-Xi=ubLlDfl=OUyLWq$xkKd{hpy-B+1X)-{XIG@HI1*lViAa51m8j5DpLWL1Vejsqxqy^|AXYr~;RI`|ppLql?p0krc;{jj$gBzjq1U$NvYTYwODtbl-g&OUdWjMTZ+132v$atKoryh6e~2R3siGKz>G(Io$-mHDD?tW1GtVpaZ0WH#01Cg{ZEy70S6Yue$5^4ZAD&NWIAXC<viDmhhi+kni8Z(y>tGmnIpZY#Cl-@xhn;E*(0%K7=qf2QQCRdfCi-Ga&zWWd7(b{hj2<u|Kloiypa~YS{2CWcZwYS)p^M@Ak959%saZ&1SQS9(BQpjDN>CLt`Pl$V-NT2A4Dx(h!Qva}yk&;IIi5NK<1Ut;#e-!6x}h89zSQ4B4f8o)dr5rQ<Q@G2J3bO4%=|#)4qGry72Q{t%5NpCgR#&aT-)2T^f5=dKn)>0Cxv2pHSJcC$rbXp3Ml5drD5cRPEKVSFtgvc<Vr-a!Ze`7n-sJZXHSFV8vQdt@Ja;dpPe`!m-g@;Yj5s+nPKl$vwn5ZT=+^6c%MYn1(3Hph<7wfm>oarZlS=pY~ffI#<LC8L;~y0=KS|MTrfgj&|JTq4#|Op;elQ8ckEPem~rP38T>s8&1_ieJoAxhfL#EW2E@rPvHDnK%}U&1Nk&8VyvTR3sESt;(dr;^DDi%za{Oomm#ToGP074Wh{*eUheX!(wA&FB_7LwQS`<X_h&sw1^SAj<tMNITGDq8>^X`4dzVK<I#<5%c5uwvoaPgSaT-{2@Qz^0}R^?ClV48n1{vIR(4W$d-9ev3}>^M$?|yC(rhNq>PE6*6OKlrVHK9)v^HyLG#k;4y)=x$oIO!0R5VMGsHI`8#>A(m$2*C}hj%}WVfw7a1oWwPGMHFyKOv|Y;UGdj2-HrP<yB3p42lfcBoDiwOD>oP<8|Yip*`0izX$SxLw3Lp&yG<Hi}0lC33@;>77Y!JC;+O_<GB!sHGzc(HKR%IufEopi_fJOP59U|Z{MjjLdwala||(Nfy9z^WPxO6ER-pllVakdl0)BvKv;+a#DeN_UDahXHfC%rdQDo_eQ@xkoJjJC>1&d2%ZapY=IpSAMzPLXV`t}rdb>cXHDNtDQ2;eS^f<r+0W1ew0R{#a&#g+H57q&Nq7*J@*L7Ww>w+dk1B9t?yRuBJS~U?t77GT(s;a)VFb&fvtCVU|d=Ri0>!9&k)Zj1yK>!d97hCNFlk=EE!h?fvfS@Yo_x6C0mC95XPE?`p@eaRKN*)tO0|YcoM4AV;o*A^=LUgyY{JEGrF*WV$uG{+td7u$|&qZ#^dF$(auj9Mx$P!&lSS;<4JxbB_&^XB4EU3ER$-pm9$2C3Pq3wdVmBP(A!JGncomNdm(D^TZOQ}@9i<<HFmj4gmTS~6{NAW)Qm5`%@&h@(oBXsw&TgvB@KT5V!?5Nn#rBg4u2OZ?d{_;r(A9AzF6zV<qh3}kQKfcG8&+Z=NeD`xrQ4o<BK=(3q_}razl=nm2_2c%OZ$B9|T9IbF=+BUyBlo^<N40Z|-Vi1PkR*9e{?XiAL`hN;!oYwqrpkzZL^BoYsZh-Pl}K4f2YRLQ(8`<=sxwg}X_OAX3f)zXOx-qp?<7$)d1|5&Yxba?B*I{`Plt?sPgb^-+=?z7j_x{Ysh;3hV9O?t-d53rnObG%7cLl(VpOeVG80a;dax&JVo9ud$!rz7qNse0?L{SPU)6oeLat6JKcd7rgcE)iNfY!E{eS$_Nz@d-XO)IMi89&bYu#_5OPsXQoBPPsNUBHsH;Os-R7;aSk0fgSvRjU?S2_vz)U1*aGWKs~RltcI^{-SjlrUwnf5{<ciaB-57<AcI8m@?xy?Fvz%z}nl8Vi{V`WE)G-j+Q{E8#L{sobr+&5ci+e(O<Y38#fVo@I`bg~-IQ;nLi&c9H=jxyGgi+0V&herw?@H$|*Bt&NRYVK6g8g$nE#G_6F9f{8Q{EFwZPws%g}y}WK}4M;B!$Cki}2ZQ<6(1@6)Q^DA6@K4=9A7+k|$yCo}h+%d*6|>V3wf7g>nc@4)3!<2nxj2B73RgfPL=Vo+rD9HH>#j;AOtnffOgI+Ka#WdpJs!qkpSXS1!aQqD*Ysfa@?Y2@4M{^aW`#t-;bdlPTvjhUnWE-J0XP{J77q{RGgmpXGf8}GQpio5ci)`kBi<m>O2Ur0iDbh#Ei*-;PRp=Ng>UYdWYTwRBSkLLW}+-wL+O62mops}TR}WOo6TlcRkcy}7d@nkGN-m0M0wx&`B<~zWamsH$YvE;GM2T>X__7pv)F|;?}fEf<XMVK#Jp@Yt**0GU5#M0LaD6u$s^k1Y0kt~t6Y@`Xl^v3!9=uYdgkP7Ck6>BLBg(1(j~A8i%o1Z(V!7yo=RoX*>IsiVZww660I<Jx7l#)#=nCa7)&%=P1{1lE>}|o3MfqA-3Uv;XFnJu?<U?H=CR<g%OcurI35^52uARM3vfWtAJyPsp-9&b93DXT-tZ9bLCio$1;e^{@c8cmLqG?I4yfw#;9P`IJ~(g-uz&^F^1&T)AY-HQ@ZI1Lj*1RYHc${=0k{-JHOTnjWuOg*!!8ltlN~sIfcy{GEr21UOKxC>0F(|M1`Tw80Tjr9Km-tuz~gOybdL={mU2k@1|AsL_$>kX9?%j$pP1ijE|#h0L~}{HSw<wiIPq(K5QH+dOWDkRo07%RX`9DpW9ddB3Z&g6=Mvc+QD*0z$;b+)u^*9Y6%%Pr?aB67#q^C;u!u(cVkTlWihf(ldSh0DSgS!;@7sJ{omvF6jYFZzU?E(lpKI)?*3D7~1jE!KBG}4IOiw^(VlKi6srP_)+5YYeodZ4)m_UQ(r&6i3inW~!%<gt@cxD8R)9Svo)u+NlGefi*&BQ<ys7V(J1>xGoXagV;>l}prVl8<1sOS8?p_RNl7p}ufK-b5A$nTlTyRnI_S+&Y~$aQ4+15*BAfZU?A(D{rYI6&sh$psUj3*Q{6i~1>-uhsoEXpkr<Fb5M76hHz4Nbt~wK%(h7oo~)#vpF>m-?>%!T_yQ5HIU{Va*6sqxA5ID`<tqtID#l9D$XD``Hu#D-esex24nm4zx(&zlSlb#w~m}dqPb14-zSy*aZ<Gke985h^C4LqbCm2`xba;-*K|7Qad!nV5yu%g?76#5VS<LC87*t198J8(<WLk=WPp0U`Mg1^$cPm1j#WO(FH)!q6=Fo2GVzB}*=h1?t~uEL!wpj#YO;ZC17B;X9N9&3;?;{V7|dq6XOF#PxJ+nN^lQy5G(}>8(#vjgY#B?UcaeHJpsiFY?{mVGInK^S^Vw+XFZA)uj_ttAx!ImzFc^yE!6FHXO|*(I4+hHUyu~uPUR(`!ZfZm=^Kcv<PlrLu)|%IaX}U`=7bMRG>6+0qJa$?71Wwd5ndHitx&ftbsDu}aHWN?;<3Io)9*~Ix0(m$ZO+p;b^L@mjhm?(t#YrTkkURxM6wDyPh$99V0Dyr&zyJVoxZWeKDbpTQ!C6WM9aaYNhs3%XmH^A#%*8*SW>~%P&8_cV#o!T{=XH0<(VYvcqAXJs=VRUqpC$8r7koj!2K;|sHt9CW$}#H$g-qWo<l|ChgnQ|IiW6+z0v4+e=>d<mQe~uU7~yPuxtkV%M6QM)Yf$_wF;*vx807ul90vPPMA+(;a?^&j&1`fS^oK~MOD=T|xz$xu$6}f(ar9s|H;eOdO;s?@{3OXhiOTZ(C9dZ!LFh8h1<G{lt%iF2QOC|XQo~GjGZW$I%yx6^B?aa-4;YYvlvx(=)|xQx9)LecJ4BuNiihmr4G<)Y*H-RC0O6eCHUJ7>ABN$1g1ut9ySw(PoY{Out|ePXZx-^yfdg4~tE?=yd^6v+TY8UbD~lzj&FZut__RKMeTJ8lay_HyI%6g|(2eyz*}V2(YXE@p7Ss2WcV1nZd7I?u1H$a_c#rFT_aI&gN_yb-GLI-CWmS-pw!OgQsNgIShl`dR@&^2$X|IOUN?3#r4X=cik&9nh!u2tTetL-HpdRh(4L$v5pT=7~k%n+pW`)y47WQqa3Ol_X7KyX2#IaJQP@vE!syl#DzuPN?kqV1y>txW|&W@7Rx#Mx*q-<f@kK+Ui=<*D4^m6*)6|8h1BeL=Cm0vI1?uqjf$XJe)6(@EpXaE#$aEgJIN}Z&nYo9iTBVfLS_96#IFQSr4bNc+zW6s^QzG|!);0T{yJ%iH}s7cRjI~5AP#lqA-nj#I|h8ut>*>^JFq$Yq8wV5d7L-Vx&&Nmn37=4QquNp{%2|$n4JCRYsLS6qg%Wr(pYs)o8qj-4n!Jjn47h~Y2WyUttf?PM?mD;h{UojNiH8k_zbQf((GRg%nw;A)W8!~ucrmGu(u!(-2+D9spgG%#oRpkseF@oj#BGJ`f?*QJjGKOQklJg`Oqc)#>CZkdnF1v{*6&k>Y%EXLh9oU8$=<T7=nn{l)#1>Nw&E55`^s^KxiWc$i^lw?RC6vo?_Su6_T4;EsCbnqu;nyc{=e!%)bj`~$Dhnuu9-YN63FInilR#TxLRCIkdj!LNcby@uBVR*tfQGvZX%H|h6z6HLt{yMHhGe?zmJ`~gSji)eG!u`%LS>1K{*i@1KjOa9*w`AJAO({-!2MCVpBln`6s3i`Y!zJ-)(UPCBsA4d7=W{W{E{LY6V246gxU=}2?lVD`u9>islr4yjZYIt5(1(v{06WU9f;*xS|`IG_koNZ`IdEJ^JYB)RtBCzZ@zFSOE9wF22p7X1C^PSgx*{d&Da%E*hu~dHuESHuV3`d7_SV{#^bA;1vI-xm1Xc>vSST?8vHBBMO^))Jz+@_Rn`l4<p^}8+C=%XidY0gfftJBO;c1WB>9rb7X>=R_N(5YB&VkSOC8hK=&}^HML?+Xvx4MnTBYOZJE@%A`d<Y>>?_k0`*coI>Qz!F*ni#d{>$MMTl}hd!)id@@~&4S>)4*BY^y*YE5wk(dhQ^$8{7x2EjZm>7xOT{e%LR=NgtI%@2Q3F)|meXWLg`}-*P_p_~6?V-9$w<p`Zzu?I83t9g2xr0x<)Vc@U~bJtNCxf`GAP0tz5jbX@HfI&ZK-5*R%y2%LLb%+r_YUFB;hA^bBuU86vKEtk;CqXk7IlH?7toj3>P)w@I<oE3W{1?ANmX$Tkw8zYEOWB5ZU#K=U8a;Dk#4nV{z;QiZp%9Ge0&{u+wc#e?cg<RoTT+~piL*G^3n%G7*tpqF^bC&chd`E^zJ6RuQ^GMdDKg{xQUa`Fe01x9bID0^?RGu8C7;&%SJwIr!Zl7WfSRN(7`*j+JTe`m@n89Xm-<@i<cNhA>p;{v{F#oKI3(*U+`c{@6gTPt7{#)pW{FLrg!~36axi<XJaUV<7b{nNu;+VvO3bce^SK|u)H4b2Fm{udY;r(b0?t2OsZ(L%E-f)OS#1Tb(-+oPcNYQb9W)Vu}2^C63H?3WyAL+eAkyuDXCXr^knrq{frDLM9be7UQ^Nu1zF5Q$IzBuzh6ZKx(^(s;lVVdL**Czu(4e5FWHwkcN&G$Py<8ED~VC^kLbaR>nJ-715;L(U5lvvi@d&KLIENXUNxY3n3B(%^IndXW~#0)ZO1x6W8MDtyXjktc8fZ?gpn*l+6jDn}0v6!8aP#i-tIK};gtu<qA3u}kgOb$HTWa-&qSqu%Id4(xcIi;I{rB5+Tg(;qM6>-8{?6z(Pt?yH3iwt%~a$L~M8g0%Sh2wfbEyqN2uNk?OkXd)xyaHDNev)c76<`dF@;CvebCFfof36-k6KPJWI-{{MtSqd}oNROu^unDn$x|539gz7@9uofk<X^%FL17ycr62SQBG;zV3!u?AC?O;um+#Xvap+V}UfXHscu=Gp4NG@jXI?pUj*uvu-TcUNC2l~B>SvJBiSz3+mt1W|Oe4Rw75JZ(zc?kw_x&lHQ~f)qL}#xY$>ABfJ*3KMEjo$h$dK29`93vJoHST;4Qaa9EV|s7E0L(t<q7exK-wpzNcOd4;I`ttslkIa2Qs=JJDuLyV8iGz0zCghwF2%piwz##tHB#doIR_%$mqhCH=NrBMatZvot!a#U^!!3a;KmM_%6sWV~gyW(4lJr7tmR1Si{ezrWP`<=`loZBb;TJKnbA--==`j@qKSEss?=Q;68ltYGgKTV$OqH%~O`nX&KK6{Kz)CtA_$=1g-K-u0-m`Dwmj<?Z5UKtgJ;YfMe%6AVMOksjoo+23qeS86+&MyxWb6P_({qTA-V-Oczv6kqGY~wuaqVhz$y#t|j_ie^*kG1c9=OSv*>)*QWd2Xpg8srJlaWXB9B7D5M`|`@M^tYw)-^>>OrTIyn@gZuc&IY7?6=L5PSGsWKEKCaS`w9N?ZKzKqz2ncA^16Q#W|FGZ)<<r=#>f3SGd?!SC3%s`!<W_b!7AP0Nl(01#VLQvIZsgc3T=EdJF!jp+<_0Ih-?<X&;9_1PM{jM}9E#B!Ywz3{u{#-Nc`wSyui3q)esf6Y**OjG&eFV&$Ur8k8;r_De)V7G!_ePUQL%^+x7ZR_d_IU#xY9n_0$nlmF72ZC23j0^TdF?xLv3&~Xxx$@~2+J5;Qi-SrCvZLM<mIo)Jpg0o6;L~(^oA)O>*ipe{FT$l-llJc24|z=<qE9_Dk$gTW&(ysSQGj6lL_sS1#PNFI`k1LB5Y{l*Y0tMfA@e=p;+A6s0SU)I}`km73nyOQEf=aAbyq)Zz;qQlQD3Z{ExRdd#J}GPT)6@PB=G^>nMM){fN5QY0~l#cD_FMCX*x84A~2QJ;TA7Wn-ctHUklQ_K7>>H~Ud3oJo$yS|6=g*irC9xKax|Ho`{CVuB1b=kAOLDFI9iv4+&z0d(#lSTfQe!o|QIxmI*>=pwi6)lG$`oVC`Jj19VOtrs0z#a*Y-t5R~*bs?@Za`HQ@ol6sKPEa80;9C|TpL+_Ze-eXlDTmY|T2+O_rFsnA@}AI6-HNMWk@Y|Q$fJ_TjbL)(o4v-pN(oh~Lm(1~PI==+)M(*0Z$}|Pz_t(W6(C))a%q#+$A;1rKQHg841%oj(lFi@F?L(FdSOo1S%cEXoOcQgqCX3lvDVK(%ohci0)js?7G0tQh(82!p$GS6e$yZ!P)xivCxf7x;#u;88*NIFI)&lY1Qg2QKsJQyu)&=|G^5Q_Vw58o1np<I$rp>FH*RFNA7!H+WNp<qKd@TwQ-9O|0>{gg0*$I`Mv-h@e4cbPR-gVJv<qJVYN+dz6L$=S3DyNHuK`cQYwwFRY9`f2P-O!tWW@E_!yGZ74-4=q9UI(|nO6#d(572KV3zB+L8FR=k;EjGNk|^(xn{GoS{T+N4pWck952SZ*vRNo9~MB-WChXAXQ!8;K7mu}mU%e?k5>)Do5+2<88d#q%l<AU;d#MD5DRKS+=!_%V*h{+_zJt<qyz2j+Ew!B#6Pqgcp##l!G}SC<q0ca(RG8poh>0)zH<F8B)L^-LQ5y@yh(t<-0J;w((H_%boB<~c1yO4gh7Q=J9Zr+>}o!X#;zs3?q&DlGS^9Cf2id4AYui`|Lo||CTngFstQ~IBTOt2aI!3PDBn~Q9x&{?Z6Q=oGlz@4l}h-#UTPNCKM_jJW|DWfw(3pc^0Z5eV`g`gXh1#_G*=oh=1}zjR{3T8c|3|XYQ6D6>}S?rT>94me@BZWBF9RGGQ?~d29)c+!#<*PBsQfVOAxgm0Io8`9^NUCz9jPJ_%o=Ot^7Y(AG{&J1;Zg{y~{kAC_Ej9BzHp(i~--Tk1JhP${ERNBskZ(?XRWzG(k}>EdfMhph6T6`-D!$$XD#S1G?=rYu;VC?i*(6a2h4S@<UM`Lh58D_{}2&9#`*bHZ^>F5pMS*%YEnGLsS)De)1Z86pnYt<z-tZuU3*B{QaPdMEjW6N7Z?YL+v*p<8+2p2?5Al`_4SxfJR)#nc@<lvwz24)T)-1CR%ibr8=a@JR%FEVi`nDoztO<qqbhIl9|Xr@|y$b2hR=#D;oS8+Pn{|>gWjGS$>y~w%kJMDlJ|8OpHhOcte6D<!$_ZX6n@J%xEeeF#tT+(q&>XxEY*QrbDTrlFQFwnd${qIY{5lpBW|8^wV28%HwIKMyo2izl7;eR_m6+s9W_0^?*^^uOdUV++dSMi#JxR{SUR;52Oxc21HOknK-@#rY?7;Dy^9o^dpnK4z9ef{W{7v7`XMUU7oS4+7Y-~x#b%5YK8i!q-cydQCfs$*^U?VI_v6(htDkv{t4oGM5U?Nnt{G)3-QRf&f?9Vd`~jZv1Ae_p0n)0A-tfRh@yM*Qnd4?KBB512ZEdsQ_&S-!-7YKbg2?05oeKN;}2^fET?*f;z_K{JmGEy5rXp#vky+hyA_KK6ji19rU-y&QeCk^*D2N0#8>nn+qCR-|L#Vq5h?3QXocVAO~<ikg@SM$m-S=P@ZFgiya$!iV4!O-B(2a>K0}W`sb<OPn50e9B@b-J4vc0bT-ImueSoRM!Tl09x6A8uJ?cioO-&~BFISn%G?y3VEO0y!(gN^ka$r7*N=J@cgnA(x3)fFK`bl!`@90We4}tT=3`l=Gd9k;TGeSLXphwoKd0Tu`@}yD|lxZ=tfOglyw5!()$S{Y>b!;UpPyo%WWQ>;m|8_x^3<63s5TlsUN7+fH{loqj!@QX2m7r%cOP>mX1W72}Vz%x8`<fy%Yg!Zq9N9q;Ev0!cia<vi6AKJ+vp`2SJfl~2!K=}Ys&}~eP$)Ec%7%m_ZPKp@#@1V<d?cSKN(WKCkmQtm!U;5Jmz^IKj?EB_ZxMljD(HgSlf8T8CnAvK$C-*{rQ?tQ{zra(l!4$dCB5EXPYz}<gXL|m5P%$mJk8GAPWcb{<Gd(vfq1e|JFkACYtc|V7$)*>Yo#W0Kfw{<sXx4(J|;=!P9SZn$J!gr%jyrjY9n9Gl(q$K7jXi4w@dJPsHRo2HO)bQxGC`L*6k0ZGUvUoz%vQNNN@Pw{W|H+Js2H(EoB>7qzYJYMb*EV1k2J=oW|Xcsa4J!ZtSg-7YGd-(}+VOw<)$;+O>ehve?F$J9He=lg;(WwAga4ZlzRBVljERXy~WP4ayP@XXJ=2TtFG^quRJF+w%9CU-C(-7UOqQwE`eM$`ORpYt8_pU{_JtRwrwsiL@t$Yk(<txQ-YM-)})Leus~`OqQ}Jh|?;_hAQ(|w^=0_@zG3IDQ&8z{$d<j<!p6^W4)M6KZz+jbe*yW(#g&&S177K*ZG&Wd&f%T*MP~^mJ7*je<P&MM7X_z&W#PL&i`GP-)QVOG+Tma2}Buo2RafLim%fQKU)u|RWTHP{5W|g%C^iFm?jM>NO0Pf2bWR)L@S>ECB4QsrJFGAyR$+Y(oBre3n;4fnV1b`<3$R%kZZZ0fdT;>uwF>vmz7hqKaJY{Z)%ARjAF!<lJ7l;CViejH%81wb1J>?^tRpA67>X(p5sRpoyD0fp*B_2qIzEV)`}jgnkl88{So(DF8@JFI?60VdI!$p!T!ZAg^NW5Dp$mr*5JfefygzFRt^K<LcI}SWQ#1~YoQKl2j&-6f*^TKJA9LnRH7H@;5;)sxWzd}(?Ps(GN6=mj$ooyJINx469uHnni9>g{f6_ADA8`}G#x~q8~NHz&F`x!{miP-Wn+~itL*u2sp;-7M6Ma#JA-^Bi;1)}D@gU3uH>kjzCnC=hV4I%yGUrNsR^9T`L^=0wg2x!m%jZYjRUEOE6kJ$>|4ZtR)a#>a#<8Kt5Z19Jd7%Ip#HWwe?Dr!;>@Way+B&F-7}Wa(!dHCe<+u?VUC&b_g$tL2wJC4eeS7@wtcj&9Zbx*-=qQb(UAXZGZ*^OtP1>tLYnUb`kD3%OFBSp+KmM~Oi&!zN{XMNLa|NFqpbqjoM$;(41=!yiHP#V__PHZjP_z-NMY_du;3`nx*1#)5kL|7Ra8Q@zTbqatt6?JI?$}jXGolHTvjgYy|5se7aULfa_!TSzoym>dkkQ3t$%b()6s|4AA?BWkdxNA_}69RBhwLLD_r&qj(!;b99xdcvWX;PX|V^JH?Q$guMqQOXr<+5+W=m-Nv)FLY>K~vHqeUoqjTk)TT{S_MNRLn8&oK_ARswFlgMmG%CHN)Bik+%zO@!G@ke#Yos>i)D52E89;|4=?n`(*-P;8#N~h`rH6+{{$<mvogeW~C_OsmPM43t@bh~M`F+`qh-9PWwkW*IcV7<|$P2NHC4hV~+1bz1#_S`kk7K&*l!eO{fkj;969A&vS`R9c8azQEhU3&!m9Z}<B>3n?8$3kw*AetJ?+4-(19@jQ(7=(VhU@NWXdGMdQH?^{d8YV)oIBZPsz#*}nU0~%8$(!I)j0#bRSYe$NZY|2EJJ|KxpQ_mehE$gy?VL6Z!dq7}Zi9wKPUfr^A$vn6H&*LE$m6O$G(M0FKaLReBd*2@_oU*EanQ(Ku934+|8>9y5K^)&I}JL!qO=cJfFVCF9hVD9>cN_1==~t*h5g&jUPA@KFpaSfhtXQ~IX$D~ygZ%FM~>c*^47MJL@hey#I7MnR#Pe;Dh4btn@Ut7V^<=F36uc6No4Bwb`o<sFw2f_5M~_tVi5UfLT5Ran7+J?*ihg;h!Zao%-bU#wMzurPF$uW2r1wUJz9FDnQLe#s2)yaGDKIx;x|rkjD2;RK4RTEA>e%hLM28F9NwgN9j>`GqyhvKBsA5{9JOdm`!*u}TuenqwPUF=!A`jP_?hFMZaL5B`m|aX$Obv04a<2X^q|3^IMYrD?KsMGep@W09?cuRG!GV+$NHVKv79Q%LmG`d`h_Y3X+ZV0?5<ui?(mh4ClOo=@qpcur#=LlLO|oTglzeyEk8XyIm14*1->9xjFm|mic)MxnSjf(mbbWr+=s11iAgG{uGb8WT%L0ypMBfUtSh`nC3(rjty1QrAHi5Uuu(vJVO|^Zk?1t83=(!{%gpU%YRY4uhxzK`wG7`}J@?@0c$qA<+L_{I>RW!>EjSuprs0e1pbIlWa4i(Og_(?kAa<$mX*~GMT<pT2;$1JV+(Qbc9A;AHRJj08#Q>DIp@c_4ryJ(DF7}<4RDt;%Rk2sfZjfsf^z4N2&k7k`;Yze9u&ErPP*r|Kpvun`-k!MEBP6Lhae(cgrMsM%P_377W1JT!zNx8(s}5&)Kaf3ZF$?WNm3agZO$sZ>C08b08SWCHNI1O;L7)}0U17rRdI73xzH^x1x^pTe`Yu^xU^$2vjJDr;(29np<DCx|`s|?{I4bIhZh9b{D_*nnm4f=6N#4X3K0aw9dS&I$S2sHV3KFVzKNQYHe>Td+Ma|59y#EBOX&D#+Wg(IKK4dmd{&>2E_Pv!`C+n!!pBYd{Cb+ANN6zIvYOpxi<uXMXG%)#?bmh6`4$fyw2DIKkal(NW=TDeK2DjcwzrkV=Muq{6ie99!1-QFirIrn54HZkI0celOY)gHBSGo5l|6Mik_Fk#Mo6Rqs@@7laxS~LM?{ib^g(<oUyQx%>WE%1Cb6rPaoxsc8BZtgXn6y&X;yx9O&tBu>!Ml5I{-;#XMp(9LM08CmWktS6WMgyPk)H#+1qcxZ_2P%zdXBD}2~rW}0w&YGg!=eIKMt6y{2>oY>W()mUs1WDt%;qoI7wfNeiN1x$EmEslE4;rBIJ=kdF9}iGDM+$4@k|CDQsm^^AxIhHoO_^P--_da2a2PIZPR)cy=<WvEst-Q9Zvcwl_~v%W=;qBimPGCPONm>ok-Q(Np(g?DJ5+M~}e@Gqi$SN6L>dMkfpji2#i{hQ|pvTtYi)la+B}kJ^@CJQqlusytK=+-Zsq7u70{NB~;+t&EVTM9;3T3~U<}R~3^!oRd_Z=W0}O2iwEg_t)KE0A#w#!gX<0q%s@xB;&{rfH<HvzKkF%=n^H_6pt_tq1-rO6iNpPj@YNWihW-f8+={_sphclXS6oV(i)0=-5b<{TW|nx{%+dX%_8R%r*M3as!R9nO|(R|U=|~3aEYW;Z-X#{35v0d2dVUV`-Op8Wvp6tYR%KuJUXnUteH4RIsayRbp@xDh7Mk#{!k#$&8~d^YoO|4yhH6Q+tq$PQJ%ITDS=pE4w2$^DC^9QnmC1~hssOFghsL@V^0VVOsDi(Urm7~y;uRo5E&BYn!eaVniGI%?vq+XW|5*mc=XMYBXmkR5D}-ZOAT7DBaxvL=7kEtU-9xAK~V-KlM`=eUJ$@tEE_}zUtHp2g4M|B`kut)0dF4nU{gW|yN@ju8EvU{auCc4Dn;9Ne?;D{b$RmiKZR<X-)}Ui5Zwz2E{H)pRB4Zc9jagURo9{FGLD#69%(cR-poV_7Knu!FNkfZb}K@9s0!jl9;#nrSVgN0RpCL)l39G-4pm$7P%U*7Qs5?z_Ik^V5qA9IPqamKOA_(JTs<|0tf;PhB&u{xMRkSYP_0toZKkPUPa?p?+L4*Y9ews%L+SD{FzeeINY!}|W90r>x5)4VUjW&axx{;0fRuA05}OJnS0QC2?I4sW0ZInUq9k3d`fmr`8WNP6e)Uv26*i*4?iJP4?xP|F@R<Wzm5??xnMl=TzUhG}%2Z8JW{s;M@IG+xo5{P9+R6F}8uh+9)sD^Qg52wZu#$lAXpO7Vj@N4L`&H%ZP^rhFoJQPRDT!g-sF1Ewhlzjhmj5AoNSdo_ho2Pnx1STaRf$$lqmu>N5J}82JBP55E5N9H`2lbW$Qm*33!s!?uo9Ly=@!>#PV9g`%W?4-lq%^RwyJvqAO@qHz>dW)7y<#)#_hg8$Wjwb*cu<c*tvP+X)ZH{pq;qIXN_bea0w_y2PBj}jw>L=Z;)+*1n(Cto0Q|v2Phn<+B*I#NwKsys(z7SrNnvkcSjVVf%zCYeJofDa&R9KRlupUu5?AICccj^xdyU$o~PB+S2XtV%M(};YT?w%lMKm+7Puf~e7(}HFTRvE$&dY%lyyz2Qv9VVV=hYd<oWeMMOm$XABX=Jm`FR|`OX&uv*7(x(1~*#CxpE9CFw8BG~Rr?MDUdG7Wq8SZKHdd?S0Xs6%<I^O7aoQAh3r8X!kFk%`BjbmI3yVbF)*46DHJD&1U^66F!^4NoAO{<BkK0F7i7a8u6*Mle_}qC|PoQSxIEajs=nm^rI_b=T>6&Hp_6vce{_Rn`&B2xzHLNB|}eeU04r?IF~#*5y8owA4IG+w<HZ=v8}jV4v-Bh-6*SUTX`(`BuULp8YSX~j7}xSF-SQEz<b@eUZrN<7u~w3ygMnL^Xx$u>jGt19lzjReeyf4aqdK+0)+oNR8t(*-f%e*E6nIN%x8;P6{$&5Us&XSuR$bbRMU4{Apa2~E0q574nA4?AI<dOB|6ozf1cRo;4`JWXzhazb&t5LTYF^;w6o-TD4jU;^S$vSotJ${a8>-o)(Gi@;AwUOE&dT2OD$pBT0&eXGdpKc5q_}%OrTea#uQJBCGJvy&EJDRqTOX6&NF@5+c|+7HXxBeCC4FTRy4UhD;9JTTc~%eR-|4}ENf;(5<-?FNnR2k5laQZd6#Aw)=gHp*;S`S;&8(7QHuFC@&JdDTrqisI3KMliNB9>A}V3Bx0l7mk~!|<fa}#DzKUS5X%P~6g9b-)<ROLtYF&k4H$aqdMmmLSd=R#dV<&cL(TB?FZCO2sKGQS0g~o9f$Xg9&y9OUyoC*i8LCp@Jj*!5*-CSIp^M8G1Z2}(n6#%@No-t3r$HHq@1(lkX`8mD><BIzhfpsmd8wE8%`W|I?jK0){i2O_L3lUY_#WS#njs_{@t}@Bw8Xsb7jFcpH$%qe1U$#Uwa7n<hZ47!cgjF8}6VQ?Y`LEA*10YZd#ChL|bosH#+d^7Tf64Ve=(b3lw@QX%Yo}Q0pwTeu)l`T4Qfh9LROLd_e>N7@$q8Q5@nc&Jco1OvJ>9*HUTant1exdpxYaObGl;`yyl8frnWvagh%R>0zJrP)n7JiLL{Q1Lge2-f_asPvQ~-CoeHNfge2MKT<xg-VS29;VsrX#u%j~2)btjJ`<ub1_P~wWuxs>FhR>95NL5})@(S(cqs8<k1+WmMhE0rCJAQvDll-TmsftoXBSNtKDXcEl*gY>O@=Ar=`a2RQKWvTe@x)X76*2Wk$K@Y4x0Pv|Mdq)SB<x)S;6S4w_g${dGD@ReQl@K57N!^24sS7x~`FQ!u?nLv!!*v1{VAjcR&<|6oM8!r`BQ*tSpSTzmoaq@-F~Wq^`_u_57^K`Cd@~qK;NtAj^QFTN-R<B89kKl`@5yXlA4!Lld<~BTGK!c0luv0`0_^(|&|i0}R{4w@3^XET73g)`{n7e4PnHN5&i8~8J96Di8&A)Q)b0U=2>BiO5mI1rvAfDM4TwWYi)Q@Ib1ygHA;Ak(k>|fyMYg$$V|;=mDz#2c_Mb>U3a%*_rI6bBg!9(F*B{J4bRx*!CxTX9Qn<mqL@;7NZ&KYQKpff?1J#TOM-{E6uwrRoe|}aTBwoy;PB)I)XfD!6NM4t!I1m+H%{qQ?JMx#Yav0Xi7KoM<p_A7!+LAQRvx4^}x);CHg!Q=|EUqGO(P8yU>l>?o)g*_Ktg#w{j@>Q*KNGGne4bKQ#iu$gRuxs~D}_ZHtDlk`N5Ye@_+Hj%X96gBu+5s1lA5_y-~}&<vB>~D7z{IBGs2@Wn1V}+WBvkl=BSAtMu;X%K?YP<i3#VP5yjE6zLy^^-;RPO)WPF4qZNBX)^Ao#xyLxv;&{K*CX6MMMct0tJ!X-H3u*P{xH&zemz5;0X`$}Ugr-12av#wEl;Apnojh<F1Jqh(cN}@^!0kqtSlUi_RzzNr>5%4cRGB^&G`n1*ywkjZ3F29-M!jYno7m@Jq58+CAFa;ln~?Z#fDO?R?TV>;ZLMJlbOYYvW)S7bGNdy^wYZSFl1cN!We?qQ(H8AY0WuEFO8)-NCxkk`9<!aDB243-0LYfs`HKOGIYvV;k@Xrm_K10kkDlR&_(MzT2b1Jq;I$OsSZRFq&QXXq7yvzv+W}vWpoF>G$gG^I`2DidJwD={f0hdC@gju2F3I7etYS&Z<(pTy<7_2P@Jw)wBi+Tj2K_L0{`c|+-fZ(PtP`NFaYUZES$H5cpKW<No;zGM&#B2qw54K(^{_}T29{#i9U#<20X#a~&*v_3<X3n5p-t_am~Pe(EWOFTf_LgtXmAt(b)<Sx6k}sm1YAP_QDX?~ry#CwsYkCZri~OJ6!x?yR6ARIg?O8~UsvU$U`2i8A|L)rc?1ft1G{=R7%=cSsU%HH2_k4DDfI^+Z;J4aKFso!==wzkn_UiN9uFJFt|)0R&PnjW@KPP-Ta6yGg?0N8raxDqAJs2o>;^cIl><qBT1&a>*t{Sm5*uWemH$C2U+#JYp$z|x-%v;QS-U%~!Qq<-#Whr!)syZa$0KZ!<xMP3xg18Hpz+nCk>kL!wpsYomCF7MtP(^f>zNL?(m?L$#Z?It8<o2E7!~tzSHNvLoy3vHy69^|^VLT=YufNM9^Ny}Ys@LMDS>qz`;}}p?K`_>eR;_Ij}AK{J6Los;`C&g!PB&}YFShYJr3HdMWD>h=gWbGYhXpiKQmY@r@}#rza;9WgjCqYYq=%c+iE0pm9b_vKKF0<hW+5ugf_#Chx&%_6D`YMc5~np0E(s(tvBL;QEZK_?RE~u*fA5kOdw6lXa;x8909jS*P|A?9h3G%pwR>tzIC~Jh{^iSlN9hwok+rCmZ@HqxBMbI{<8S|<q^qI>W{6t922R-gD;iN9c;VE3(7D|8Kjq~&}oJn%kVw6W@iN7PFDecpF)8T=2d3VFEYkR37b<UN()OpDZ#`%Gw4(AgIV7qv@TLVc9nD)%(kYw5HqcU5B>Vcy!)C0ROITEhR)fd<C-*1C>;d;;b+5Fj?NGci%ye}QqDr>1if>Lct=3Y(<5*4^~oe35{x4C;5FFEd%CcDW)KXYM_QP#hFIGUMqFl|xRc<>NDs0|HH}cNCHbPFvcShDfJ|Mc4n@Q<&mo-orU5vqnO{o|rKz8~jAGQv2F}Sy)Uv_Tt|y+K@GhP)xJ1rGB2>qD*=o#~kh(AIU*+dL&eN1VZMWyC0!tKU!vO7VikJvT|Ata7Q9YyoWFUF#B%cRv%6TA^?=g|C`Sp(*n+_6{0`TbRHz*W<Ly%L$gpJ1q+ls&Om^Ut<yjPuC{u_-=vQ<tyTENR%)@W0FaYsarO}@$XpRf?4s6nBJzL9oJuZma{Tj&lcdz`e`wY5sNRGQl0mpk%cQ4$|sMX=4NNp!e4`fOfRWj2n88nnUsn%pS7U@glL274*C0H7ep0xia_#>Z_og6eg&TXIJR?=XMTUuDow-1FEyq<gU3$qTw#Y{`_vn#n_o8OL(iya=0S*|EmB?RqC@sh}}TkxpZq*GI_7zWXd~LI~6A`QRlG;{?yj{muGv?jKS2k5X<3%dVIBHIA8<4oM;=+&KJ`;u;H8Z2w;CtZ-cLIV>C?7?yp%%T$;u#U$?ugw0Q0tsZ%>e?0Vi7d=$_h?N^3MbwyN=|I{6|8C=bl4*%%&AIUjkAe{PHOQbfm5M)tX7E7_DG~_BhtD+Xz;o)>cMO39A{rxc{sUDO*~D#Foth5ECw+X(NOsjIb(}_ylN(b!WuAn-_-Ogcy&;FqoqH#%KQRg42}63(cJuB@Xjq!Atv=rDP1tag8bXnu9wcUd+^StlzY%1?5qJJoKl^9m4PixW#C$`k6;_z1oP=-9cguLiq?HGr2z37;P1W0oR0_QXB_|IAKhPYyy}aI!$Nd(8*C!+iJHV2V^o4+>d*V?a?=QUBRCIjjyJ!)98X*Wy*b!)mGs4>VP19*A2x11yix*5?4j9}YoXiRzs*(0=!VqQvG5~eN+D{8ZgKbR5AY<%=?nDgfABv)8EM{F;)F+SKC*T1hDfCt7lQyogFwhklU_LWI(8w8vW#=JvYGDC$FMJW<koobqkIx?$AutiCHhcceRx*MbO1!a0hkrK{oKta6?IBC+CkF!JB_BP}<^UGY9G?)xB^2N!MN(+9UD?U#<;oxf^6APZ3{OO?ucY%}U41<6Ux9~gFv3v6AuaVPl%Rwv?gBbk0ESdD5kqaYe717M;3+L#s7s{N`%E;z+b}0IeUxPew51U0<uYAk02p`p5)t)RE4g?PNhmM7LV3@8<iluiKwTl{!q7I2Iy`_GClEKt?U!lFZ?e5Ltb2AIWAMV1@x8yHA2|kF>g9+n>iKV2d3bJKMTJ^_ynD<5ZeIhHYs-J0h{F`^*)*9nr@4XB<S@vGM+=KSe4KU!2YL!Y+2uacnHL3I{~f>3Mh6>uZBTi|j|NS^@zEE;$)aO?B=-Y_TTh<s0jt99It<PW`Lt-7Kfdbtw|&Sx48}=V47+z0%cz9ltwb^$y=6)WYy)MvTS8qo@?b7+{FV<YHQ2`;)ZwScnqPd$C{2Xa9D#9M_Z7(xmlPO_Q}{VSZ39H2hs;Re4m&H5q!IRdGd|$kea|_7S@1Dzo9N;^X;39a8{BcsLK~$DYSA+|Bj%}@%=+zcbTFOrA;b~&xsvgRL@b!b12c#&@w^0+MU!ZD;kiPjZt$t65Hzoq?Ww46d46NNFV5QB?uKndr-D<)2$}Y@_(vIEKpu^0cWYk{v4H|NEmkqU?r5Z_XWrwI>1;9r==Y_kQ4hV*cP@4ss#tdfnnByvg!FBkq{hYWJ|-`dL<`L4N^Bg`Xgun*(3v=wU`I*Oa)-K2O6xXhlv61-M}5#4K10PZl*>yJz*=S_s2eSgiuD7<s$m}1*4ar6e1@eIx7D-;|6U!yPCZa&312+$M5YDvxSF&p9!B8~UKO)=j{oo3=v&_>jfQxoC{cd2eeczgKJW5GI}i45Lw+PuYMA0dfI%3w<#%a1@AvZ1#GQxcYxC4ovZ>lx6m}Ib?G}@+Vs#;$>aNTBsY~-uqB#gNwGwwwtHg9c$I6rzLEPBwGfE#;20}q6bdQKLyj?O4a2(TA;0iI=Q&A(j$<XbJw1VW2sR&@vA>w#pr+<|UB+&Wf%B(_+wq6c)8QdHMaj5kFr>`ERT6))&L!IDXJ(xRk`kBsI*p6b#1iD#3nzi&;2aCVbgopiAKRd-S!R@Vm^uLy^955DYXQf1>Ab_)@-qKB4pq?!&$}t5rbqT<H#WjETdLn+=yi*wn9{>y<rRAH8M1Td@ky@h!D6@_vTKl#q#YAgjgWFSk(OOtwJno}xNs0FoCN{3#TuSS0x>P&NCavA9F&q!MN=#NI<#JMGI#WQe{}?l=6z{_jW3%eHscH=d$JIV-SMp3xgzx`>x3cDnkR2&eW@^A+xCO~4ZqXqfDox-G$Ski|;B@SLCajkKK%qMus-?j$ApHy@j}j?~=F4+tH=yZb_0$#>>&zEb`XV|0M1rYwc@!0LW?7I{W#aanHw)pNS~eqtdiS1ZR3Aip%1HpPfui0>8`R{(!YYp43`eaXj8C<A3hjgQ!guW<mCZcgpW|kQQui~g^$T;MLes6y%{*BpDnKq1r{$@VG%R1WAn5~RQcvFz#v1m;os&%1g~2{?UuhI_9i(Yr@~$1aNQ>i+tv7e<AI@=*?9BEf;on#85enIl#J&>hjw9=U-#L3XMK#fsnPX0s-}1PmNo1e1w5eRjB6;oKc6;v4TI&sUP~^Lw0Tubj>h&QpQtxOUPpC|&f|$|BC_z<4Mm88IF8cW^>T^d8L&4z`)d#p+i>jzSet3}Bs!}wn&{yeQCyoECYt3!XLvSzLkZJaYU-Z1b4z1lc42ib}-Gp?#+0hG#dq1c1^gx>t+sF2*E;2WQMy5osxx$-u{e<`aO0HQ{HpThZ<13ql>CH=k{Ko(nX(!s?hlngEA>6b0hMcR4BAbv-b86H+#`UAEuzy9SG4)VOTbv`Uv&tfzUFz$^{8ZHkaV0UyEb)AOabNye1L=LtsV|J7Np8$O!iYG%vHZ<C_~WXY>))DZHG%&GFjnZP^d<a=v(iyGkYT-;4ZQ1O-lfg>+Y-vbVJ-(%VeAsLXTg+i*<!ANaXrg8cAV_y{|qrvUt_s^%R6<e>9PSbb1Lpe*~6l2!$v)b%vIg_BIS%R18UhXagTqHwT1kkW}rs?)?Q_<J*Mp;`d;}wXjN8aY(qqTgMv+LMOka`m{a9zUyPp{j%fTAR)>OmXQ}sIObq5Lih!o@K(uvATgWGA`vMAPSwk4OSD%E+U;LS)yMHhAWHu>7#OHImU<I<gBOoT{k^E)YQYUmw-$1#yUHVhrB0mSr#I~q@B9tPppCPYPg)gj~c%(S0N}NI<1l9M90gkf7SN~b^`I*4**hWPJNQ~a&wc)Z^!U2GURwE9e$Wz<^!NZQk#PM_7|Ht=p!Xd4=QX(Fia7%?iP$@sXm~Jow+cPi+93o9XB^9`+Y#3gH-Vm2dKdxW=d=RZ0^sQjX%hbz)fw8+FI3LFo5U^efk-r6e+!BDUnOYW;q?<S|kl4|_2cO7kxsit4CLQznof@X8ocqsc-lj|oZtrgrz6H9K_A$(+OALvE{rIyS6<1a&?xUV`NFiI?wBe;?oA+x}qUW?Kp>`E)eXU{hQJf<5*^(iEkK%vPhz-!d^W$O2_$lybiH2Sj%SSw_sgCPGYCstp(#Cw!12Cxw%p3ijov|s&#G$13nB|i$D0bu?oaMkQ#e?}-t&cBtf|;Z%9R?BkJW_Ej0d!MJLh2NQPEVN^PbnwzlS+&EwWvEUYZM%+>Ja5eT!5XGnYSJUXsa}ggp&%4b=Z}f(CCDCNSc@SuD0DcVx(cB))rDLyc{GDt=RAehTB480y?To@>FsSJa9}4=QR}Lk1i8bx}u#(KVF>a(aP`_=*Eims%9P4v@jiV#SdLoeZ||w!l-vDr2AGPg@;D+F1fz9SdV@FD<p{_8mykbOEhXz*a1+-NU|fd$A+v`#zBV$6L~8H?R;TXE`H3B#Z$1dF_9_7WL!9CjvNP;Z2SUAc2&&7*f|9Y>nx(pVIbXzUXo=tHw%W>zjy`oF>oWRlk=FFRy-U3U?Gwcib0Ie>xs#yTv0TAL}>&*@rO;q-c+Cz$NJGug#VsTey<?R0Ga)dqfNr~KXDUZS)5DB+zy-`wR0kG5q2XB&3WCn84*7*PfIL0ziY(Y7&qq`q9yohg2i?_=?SxGhG59$!Syb|dFwLl^1Z7MO!Fett-);Xfleu;lW$dw9#^jGKhbw$$L}mFOIB*4D8%zmajcjpey~V2lKf}#;R<V17Ay%m+-^{pfi$iW*yhnM-*%ky$PCcS{n8o`()U1}TaJ8O10MgF^4;>sHS%4`QpVEW8vO+?T!yhgNLV;63kr6yLU;<tF*K>~A=6z=TQEKifk-F`>527wm7~O!(0pG&a}b{5$U`48&+a5YYyP;!a*0i|*%^R9d=U5N$L@7Clx>bt7PYnXrUIu2YRYNaJZoVHcI?pE<`Fp@$fTUqs%RfgL-4^e3J`6Hl@0cm792(qI&3IxrM-W9McoV@&zd$=i7%UR|B6<E%1XqNEEaM6j1v3HGPpCG7~Mj{2T6I_v4en5%uV)S7JwEg37T})XZ=mCR9sfY?Y)C3<84}?gU(TjO;B5R3YJscCgY|UxCipj`(fpNqO?mM4|l=pu!mK0H@sbP@UU8?7;+DC3YH&c9&$;Ysc?C<DM#QduUd==U=T$@6syYByZ!BM{<pvWjI>F8*4>d@$qe>LPWSUJ#2qHA`t!Q8@f68rClChAnep{SUkL0$-~zk<xtYQ8`#SjtA-Xv7j|KY(lIC9WLX;6O*5xenv)D9U<WY-BM=(SFYpD1{IsU-M4e#I#1fo{mFYPdV0N@gNt4m{{*g^e$=?i96u{)%N;z)Z6G%+j_wL%ioUQ#ZxEX2SJ^t=17`8}j|?b5A_o7{2cv~FvrRnJ0S$7RJ74_OT+D-Fz%>LJp$p4Y!k#V`%CRg^nIb??h85BzVrXJUve^o4#u&2ya4@EE~2_8@=7$NOA%aelUZ-=ZTKR7--bJP&nHZTicI<D(F7@fnZWhCVbd1348Mh{n^ZFXZ_9=piZ=#FTes2GQh5M81XvV&#^>Cvl&={-T%&d^$gDNV1$u*c5}=Cbp;QsMV2VA!|n*rq~aN4h-mxyXFoePJ7UHVB=a1(5)C^V|?&K2K{roBY=*vP2!a_DQpCnybLfW+F{HmH3jI+tO?C6YUv1~ul~yJ7BBuohhgT$;ib|A(gL2HagtbSVB4epy_y$mpaS|OV~#=-i6M#Pq-$temFEKkRv!N;oBGU|F^VWj(M^m)JV-OqHTWwKr>u*kgGoz(3J|J5z?MwuI~k#;f%<eoC0`>Rr{BikX-o8-WHx8z81cbsCa@Mxb$lEwT3U`z>!h9conyy^ny&e@7bPoXc90?3o(~3TLI8U-%rYO@>bJkJb=1W(UmTJzx1;wU9l<@9YLGFQDA;l_5YfLeF+On$LKV7(8jvGgBHal2u(hGUIJSp+plzTpC(VU|-lEXRZ65Ug3tk+eM|!K7byDO#$A7(soxvvr;HtGY4d`_n9Pdh5hkzQUpn$_{8RXRTT%r;IAKrsk5+*9`-wq?#5Sge3@r$)ev|&iz;Mo*J0q6<}^65{mN^~`+A}v!DT3^*@E*2D}E&aeLBcfihmcKi!sT3tkqdI&P2vS8!;~kOz$hu3fiI%jod<Dn$@e(5}?`VMhywE1$2?$gzr4@TXW=;mbm>Zbu3_lYX%LPjZKzcMOlf*0+f>&|{FU_@1kf|sc8gY?9gi@up0;!?aPMBGRg6jl_itGIoLt7uWxa1OCgJDB6?APf7F_6$`57miAQ{*S#+$Ym?^N+@`Nu5H6A;x{%_FDL=cqOltDxIZN%hamm*`)UX-Hs1qgwrqPUSI~x&|9|;+wDU=5(`rp=9_}%4#v&I#B{CnnGoRyE{u2}()LImHvvy~E(QKp+9RPmml3fn4KGNIT)t={KRw?I?j7-xF|_S4DH<zP1C^%>om2Ua=bNL}#D2~#ZJMlb&!60)=Nltoe8dmu#QSAt4no8EhQj$(?kS&^-%70%!4$PhwXU=Gzwmx!Fl$~zo|zaFXNTizXJ#V2EO%{jBo+tpWFYm=?fsj70Hk&RdrPsaw}3%Wn?(ZKN*_%Fx;4wlc2ORLEdXzc>ys2sYPQh8A>vaN-#-;G0riVgf4r78wX@#to;?tF8Fywa(B=SSOI{kl!5x8MHfm<Rf;2FQNx5l5P}u|3jK<h(g3A`~r|y3QEhSeC4NaBS=R(w=W)fZyoh{>PL8K$MB|*YXRK;8eBR#cb!Ecjej|kyKlZ6jlWhB2!{ld#gyu3hKdBD-WNcL;&0~6+JA?)~shfOo7xvVgX%LPWA6L*R#Ms6FHV&mG&Hi2cEN!8z}6i>1u5JhZ^3od(;Eu&R!DMGQ-N@pcv50iF17d$F6T5TRW%QAZ2({A=E9qWsARIkn*e+x0l?&+xJ8L1o<EZM-BP%I6Ywa4SdRj-j8N}6z!1OPeM5J1abSfq&qa;7#zdB!3uOHvs)J&14=L17XOt>`yYnm}JxsHtJPMtxhwp=WKRq>;P;(HB1Vt5z-#qOhmWCcpQ^r58W$h+88f{W@TeLrEUcWTy%i(Akf>?qR~@XzbRWED3;}L<3oruPBe((IgopEsl~q%yE^k8m;m+riRDiz6n=?g$|7de@QiefwJniVbGm8W=&pvvDi($wrR*~Ld2m(qhJsUJOQf}Tb~SD%u*`1$X}Ao?Rnjeb2K>AK6zuGiDpdrKM_;h5qVXHoNdlyRg*<H^>Nk2S*MTdv||a2^pj0ry1KuBSD9XJXo|A>G?d~FCurHGhJ>IiE(2tk$^K$mPM2Z@lFI?BkTRyHSSJ_oVzLm+Y2{3GT~mM)w)SA`xTSU`waObb97KcgHTlTJl#}(6kkFCFg=9{$_&!LCP4%&B`ql<*TnLQM0=+;YsvV|4Pgwb8<2GNcdc2=(DShR@{+*t0I(iO(a<PN}b8^*WoK|k7r3i`sIQIw>?*!`UMYZm;H0a09f1zjYBw$~o{vQ(_;xoTZcu|!>gDR}j@n;~f1j<8(j*r4Jkazh{T|OZq(x&E<F}S5VF+mDHv{r)ja~5`Ih%?nCHYC{PO-Xo@gRNznfJ_=dLBj_yGJIQw2s(8;c5`5;on^!7#@ab2tp{a|Y|l|Yqv2R^Y}15ZrE8^rj?`4+#QWpP4N@In=n!*}Y^-#)xXtzw$>`kIvo4$mb!?B11DC)cttq7kkP3YS!h0C7oUuGOXVxOWX4|XFJH_2a^5(DOoBy;FpA+jR<P)E&IB?U(H5cMP^Xuc1S75PqpbW9(2L1s*l7$fMIcXN?W-UT=v!ceaAO(h)=YFP8TkKGw#VB8U@M42Rtq>}TX#pRl39^wC7V=<Mf-0rjPkZ`$CsB!vo8^oU(V~VAwFAJ)dEu}Z;a%zpBM@sO!EOH+0L&7QO<Z0*O!F|VkcwNA@dG8>VyB4B@`z3AVLw0YO?-4XpQ@2%*+il9_e**ys#<kUl<M(PNzrHuHz@-1KasW|Kkpr^7mosp0Y|ZLZPsed#B=+8y!j{I4;%6tpgCzYkS{{Inil={r_;K7Hadt1tk1SDdon=_zDzVP1FaP6-@|$)riYJW12V&oZNg3$6-WUHj5X4J1*9I-4GrgnCcgr8`Pe#2lUj472$Ys)Tn<_iDE<GWq?pm{7=cHlgiccdT^{!$t8xTUBb>F1KSvtysTWe19@WJw&6wxUh(lp$;^WjB@?$VEG6xRq-7Zc5HX;qG2G`CQ1sag_QDeJ*OQ00mF6AbK7yumXSFx`S#aK=q`YO9nOmh*(7(J`#!3R5oWQ{qi6Y)5)KEw|Ix)p@iQ}x|}bzDOrfyL64fwGDb_)@EBhD{5+BR><xo`Fd?jAEn^o#WMam6T06ix`Ge0Q7|*+cV9?WQ4kLsT+0ij=q10!hhH;G;s5FH{>AE?!|81&UKNW6RbsXo(?rk|N8J93k<Az-1|Xd=VV|@HQz3sR)Et2!JL-aK*NwuSGZ+CJ>7GXm~K!@I8LXWCa^yR(pmI1aXt5L?^0}nsota)M{Gi9Ze!ZRCN2zybFs^XCqmFKM+Jbnc2PQz@i0<w<>9#2E{z6&Q$-*bWL4<e)r5fCl<Ui$0N(-&PJy>{I8fL#=pb#!+_wv%juX%o0b0jwv#+YTSEr#<KR-fgV!!ZnCRVsz{+ix=stHE+u%g<`?6y-PIyV3jQiJ%2obAkn&9eZBmPhnJ)%2@TY=Gk2x8Uq3Y=r6v%N(*zMHGYW!`ih++_^w=CmtP*pMkf=l4)=d!;9A}CkTyEj7hkFfMiGbnS-EMu%(^aCKKkpbk;QMuQc1kBP8=gl)-0$ws0P7s%Ub-#%{SvQaQRMFp1lRup|s%#_38~#BosC?qncY?US=NWchiag^B1NnF|d+6+K=^?1^jkHK?RqlL)0RWNnp%hv;zrzdU)l;Jpoux5_LnJp${-a#DVmmFA6($T1|e3^kIHf3=F)D6y<4$5f0n8Ar@o(?uo}iE)F6^7~=d3V9CAMeS!a+M`7_jY2L|)y~rkQTwQwVCg$1>8JZ?B@Aw==^QnGU)TE-!2^@kG(*s8zCpY&+Fc!#Qs*pgjzFyFq5q7MWA=(;1}yUT%Ckx1X*oBQJuN6OsmQ*y5l)ql7)y$2q?Rz|YNmsg!W4Q>7NFLSEa&hmtf8|kKk}<>Y@;45_edGXn0#MI8U3W3u54rM<Podah8R$ErEvjYi{Dq%_=(IFbMV+Y<0ra0BH#v5jsWY}GmJ3|!Eh`y=H+#}6=apZH)>K{WOgufg1mZ^k~+!6T;3w{#DF&lOlBTos5QXM0~6%nfEJOc$vJk6JN$W;7L3K1I6N1KsSgnoE&2G8d&-)&zztk+KnU^&dL^Uc#tOQIp*l~7>zwq3LBpdYB{V$4%_6Qb+adGNv)8bwuiS@o8%(CM8w;Ctc}`LwM%2-SkKd0DIb}}Fvx<F171xDj^pJDK-&mV&Jb;W~X6qq;60(ph0;pEmkG_zVt>EHdX^ttPRZP}K@20f#JYI<24SGnKvXw%f7=qowA^(KBr9@R%93czUgdQwxml7c{$w<w#l|`H6h`+LvRSpx$G5VMX;BS2EwA!g_c<vPGqW>vTnQC|vXz(EinZfuFcY}fCV>!hD2zVgEU%=)!4aY>3Oo2HDc<Pw`YtW0pCA2BBvWN#X1ic%sDT*W(qqLKnRS<WG?kjJpogH;uRChP0B6aagsOb4onw`7wiDt}6AIdb#1!Z=e+Pt%F_3k%mcc~3goeOC_&nDob5f{$LxFN2Aw2pINsA1cVYnYk@vwDrYP5p~?)q;lgSt4i?OZc%IrG@=Z6a%v##MG}4Bo|%U$z|Epv`49Q6bo)9Gd&7#xwiB9GnAv#ybSeXyYl4n22*G>T8NviBmGxvG8RJonacj$x?SeAwFI^t1Hp{07KG4eNOYNWa0RM;bv6y&Ze-p=qw%ShQ@C--@U0l;l~|vfQr;%!o89}C*XU)+>8Akux)brSg>k?pjn*dw-0k%6>4th~F{V=vKQ}r`;Shg0Cm$J5;|+p}Zx~mwe}(p!cmx5Kcw~ezI(#}I^j^4CA|{6e<t1T=oP_&x_gF&Dh2wxRqo<1w&JLcjm?kE1+EPhGG!Jyldyu(HfvI!8E48hm*-$1r{Kg@54)76o7@WU;Gxz8_;4EG=8+}yu7ZC<S&nI_k3_+iyCqR<k?2B)p@Gv3qXhBDE$5ax8hraAXg=?Ulm_r=g^Jq0NUrJxob3Oe46gh^x@ykFE<xm?u;<cq;=~J|cM#Y~$sstR@md0<qRGqLPUDJI;G!Dh`4VESk8II8{8lH{CYr^v8t?G%VrU~O`)}sJ&c>%?p3<%dFG<BhvRf8H~WnI@uEW+Zwtg<uuMb1iu7xnb_ANtE@z=6w~m<ieH0cqe7Y#>OQVE`IO1m>vXYPUVSQAcmHdX9*%dy@pDSh%0V&exaA!5t5QBv+Ypo6$a2``pUZ$T2oarKV+J0UoaV_DR1g?dL$TRBJDiltl53jBQT8Zsil655nACgX>pq3UT`dkp@ELz2Yqm;ZKU7wQQMFO}haCu&y-|+(mDei{L|Rx$gkdY=yOzZ@Y^+6Jd3^NZblS63)S*PoIrcHJna&vECg)KIk=bYOs`2Oz7p98WTE>qZRJNU|lE-7XOm!Z)Uaw3>HRw9KpI%m<7VO*Gl)*Ride<KA3i>GA3FUtjYalh=J6w7x^G}{64}&fMXh@+P(Hqit)Nn;M!T10JttJk|38zGj6c^O`9om_r{bOGt};4;65f`<JB6tjFo(W(X9I1^I`1>?=Q3HW03E?_}Syp#$bNWhWE6?=7S<py)wlaRFqz|tCHq`^lv`@5?64aMqzNr=N77(#YQ^~A}<^f<$HVMHrlWfPQz7@8QKQc7y29^H}Qu_fRUBm4KbKS3_|_)h<!7<zpC{|px31^G3S_N9XfD=$jUm-;YT}iB_7p49k#s`-Sm@!$gj$OrGPd7(JPhaYQR%Yhod;U{XMHQ_;t`6AIg|{HR2(X%Y)9KP8wUTeW;HVFO71fU^~}>Lh?GY9kF%qCU9<pSQKx<Y=4S@Sv8m;5miw&n7)2s@p^Sk_O0HT+=iiC9rB>^)l@eM_f@SPsa&gsVbMM}pC3GoIW-%bGon0L&b!!Qgo_*muYzHiRF8n#nau~^ohA@P!a?nf`92QE-W#UPGF@2Ma1zxD9jk{-FkBx5ZAL=I+IRt)Y(ywMOy|p-(MmyWE~c2y@p;{%+n$%#u-&xY@70B~#A41jzP0oNGsbH6*Q3WM8Zhi82hBxj_3MwDl?U%=rXSvMKdq3>y(VSpd2JNZ<1$lMyt7@Z;o9*(B~rVS%^EJr(ivee3^!`LKQ>I-5;6o<Zn92dw@rBuq-M#1zWrX66dLBxBPbdgGce21LRX1L!xsLKZFVTrnzgpvSelV04}SgrzQB^I;hEuf_`jyz0MSr6m}e%5QIzv7NXBPq@8pn7{I$WIwi&}sj*fQGczcEnCA5HZJ0^@b+8k>IUSV!QZm3KoX!X2vnrLyRRO(j50qG-#aj}*$LrzWrSE2|_;X`6nu5eoh!Utb1{7Fy=%W-Nj6QZ1{WJ*OO|89W4qX;YKJEvFI-lE+~Q7nK8Q|{|^mH9SpmPI%CO3NMjiq8-re;tn+RJmC81ohMXs&Zg;I&oz-1MEMIJr>WP4STEuiVS@>@CUu+6B`?*7Xuwo2jPo3Y;XqJj}7UFWC{CfDlqDGADB54X<BR0?4Vgi%)6UfXXxuk|9krh)M>35eP&qmnYK)YgUl;k`RKcGM^$Od8Z%Qqz-605b~3M<yC&PiD2_jh?`(>(h<mk9#%{=-HArk=(!>Mc@`v4xa1{HR1RFO`f_b9bAxC~f{?PfC^v7uYb|}|*0ER%hH}e4w1aI9O$PBSqv#Z#zk%UA3@>(U<uIUbxz%KjP`pgTxyQBtEDYY)pB8(8$0%xm4ZIEcxj!zv+uknEBJJhvQ=iD!74>m}SOJF5CGPI(g1o$Qvg5UDy1zObC3ctCAH|x?WzcM&xbg)PpT-iI1%r8Tc^vA%}uOJP?`(QqS-uF)+_c{d6IpYO~AZyG=2OLp19<?v(3ZnvEA_F(XeLrOMbgGgHYVyH)puvFLwB;V%i~iu)OIY&auVhNmV@EL6yxL!Vmv&5JtjAjFeowK8UB^=;;dSv0Km*rEcZ*(s8+jQ|7+FuENrQ~WB*^1+;Z^nX;^^;;+D4j%NhWjLdaf)<gAL?DboRB2qdutu1jr8ukR0Z{T4yY|<oOjDSq`DBr!yI2D#Sp)y=Qv}^_X#d1umOpQ(oz9vi+{WBXn?~Y(fCZpG2ZtPSgds8$~zQX2P*|eG4V_0cV6wu~~XWb5%*jAJT?QsT~1PBif!T$($$)*lMFnESy8$7UxYQwo3+#rR>H9G*j#5(_#_r9{zbrci22u&uh9CTEi<RpQYVlsN%Lk23z>g-xbnM0x0b+G~g`(F~m<mU)z+AOzjy~*6acro2n{nJNrjO(>cAmxFsxQcmLW5L=<9I_#ZqS!XflL%XoZRag*gI)x}|Yinj^e32gS^7F_&6SrV3->O;{Tu4n+<{ZFw;E}j)=-G!CpElPGdFASzUF6wiN1p-cvNk3Lq&UC=Vk0AQcfVTzj1Jeg{aQjb|v9Du6mV%X;0BY<R(L$(nf3h5k3Zi=MbyXr2hLA$4S1&nT)eWeaz@(KTi_kFc<vd?84cgariXCOdjsa{8k!XyVw$Q@d7K?gZ9E+aD!kyPJCwDI^xyv)tO^jvij)J|#`+7U*xTuG$=FmV5P1<P=rP)H&>N03tc-&DIk6?LU0Kt!cgDl9`w|%6eeod676j<n*{W+4x!7x5LMcR)}OAB8lPmGGT@^CzChku#NFEyFOT@r26w?U}Tg~(7V!>J&)&Ckpo74ROn;UkcPZ!p~S^d^Q5YU5}{OvD+m0>H`}XzehnGhv|}rpaT281xFoO9*i~0u2CLLYRUAr6yD4ZlYEsnfg(Bq#}(n=R2c%1mXcg;`jvqc2D&};?%F|kth_|x7xa$5P00i51X}Z4dZSb`^8;@NPgHwBCepUZyr6BdQM(B#+kLXRo|!_XnZtwCP;$?;tt6lgQoLiNYso!EtF*JOi^e849Op0SXYEztXA}WoIEny?6k4JUv^K9Z3JFtchxIg%PD^4*eq0AW-Lq9d&LT3$_}X>Zq+<tMbVe#+5vRo48&!ColgB{@F2XorD=@awMG!g#pX3gCtHOtLf9RBd|4o!!j?^RDy}6jeJ|;=LD9OOmr3W%Ny-Lz!w)5Y`aaqj5bj-ie&M&Qjlr2O2o_S;V(J-@ZobQq#fk8Feq%8iYt0K!3T-Bz3`f=bqn^U9leroLXXcOy%F8#0gvZy2LRH{_XvJ$ru38mMT5G335|kUoX|a%sJg9h&9!x688`Rh^3&-1l2&@DqVA%M}=jUdH8z-0<q@a3;h&fV3v<ga$RE*H&#f5j47Jky;>dg{}5_%6}3w|~k{KAwG{tyARO0ggT|8`LqMk;@Ns%%4nh)Uest@-94n~@i+!wzyQUvq0c-_KzLM=jL6uG<IUgU&<#uwF^1^ph-*JWwqk8Ux70Pb4{w`2Ve;4EVh=MDAJ!%JKt9X?5Crr7={r_8ajgovhPkX{!g#-YzHky8V<8d*ejN0>AKRDBSC`da3K*?O0A1+!fyZJw5Yezcg|%OuUtl@-8Or5<=${`$sskF$a|ID_1R3=7pFD=aJT+@0i-#Bsablp!rvPYkO+2e4x2Ep(2b?*(`~P+^-J>BybSGjC6TwQnbiPP<}BlG+>H9WJL1~upvh%_?XUZ2LA=UDkAU1F?m`7<;nO`6w-wrA(H_66awxN*fzNX-3Vc>Gv}9<hKwJ`kfaVc2~(0X-p!Lix1w{;MmcnV9Qv9${P&S~)|<{Cl(Eo&vNRD2`sU4?Xvd^`2^K`W7T$MMxCpegx}YF8V(0(3R1t&|)GR7pDOnr!{zuKwdbyR3$T`@#97bKk>#Wslr9fT&XR&IsVOx}^iy(yKvj72^gi?AxgpJEB$!l-FWf<KT{2DP|@UU6MHK%uNE1Y(LdB9?@y_U68G|CiCcQu;DAwGMgC+K}7C4|GN=swcz#Sg`4L5!%Zo~_CO#3ZWdZaBz)er3xT^D7v?5=f?~5|aHCz%hiSmkr58Xr#<Dy$NzX>S=pOg`-D@=S`YQeHhGAwngocxzw}Z6(#Nmi}-v+l3vS0OQJ-*O3q0CeKNLn)xb1$3%3<^0zw3r7K4lW8A)~{@C700&R!m)y~n1j++E-njX8|L%ENgSd0dPutZc{eHVe1vI4o+tP(T8m!q<3QY`eHzvm_~*%6KeX6eBb2&8(85R7T9)8m1nfebCD$T_-pM2nDeW)Z)K5SHfrUb-*c^uCRlY08<Hi_BqF~ieU`Cz7*aZr<+}i5pbNztT0DGK33ign>CP-(QdHZ@MB&W>pQO62z<6m-2SLQI&frosgdhkuPnM~)60u4J0Q_zLG=s4$oXKvJ}b;|CJK@bK0-uBAqp`YUVA#>n`@opO_rWz6dA?LYyk+2qGPo3Q$b$ZZ(T!oE=CKxNSSSm#cT7CoZI266sem=E9d<1a2;$J$=agC5h!YKao<m>eO)EO$ceZi9tW87km}m;75|4S!0BUK4pgs2iM6@j&;|6^eEv^f(1I(NXlO+Q)s%n;7@YW$Asc65R6PfhO^m37-E<u^#E2hdH;Ja~KK4~*zDE!_2Dj>LAM(KP6t)4TfQNenVH5C8Hc<f>`SX^L8n7QPRqu@4muERE52`*W;_fEH2A4qAFc~iH?k<I-Hn6hf2nVNq2^F9osuRq(Nt7nS>HtbgwTLoI%G^k}>XWI8x?^Rs>(f4|Zn@PBm0qb(EkFT~zZ4rLB7Rd<;AQ>n#P=1rRkSzEOhj&A;7?+=NK?-RzFl8h{jVOR{66V74`=&Ecs+!hPh-qzx0xe)odba{%6qx74ERNwo-mh3u8yxHx}Tk-?!8k(2fpIKj~g31v)U1UQ<$N{L7LvZ5L{9MaoYf`?{LX#n5+3^#f99^qW5aRrtBD31;2LAH=PD)cN}{MH{awsYqo{d9f*VpwdU6oYnjXELKvWfS6iz3f3G7#OU|-=6I~1+1c+#d9?o~a2GD`iT_3eQeOSj2Jf#yMDtcO(#_1Oenq>}{%uC*)m_sF2QM;uO*0nW+Nc4E=UoO60=^B_|1IEBEH*^t8$=UL@s{&9Qsoo?KL|)4oi(svl9z(3f;cUH@?IipZOKMv_+)cjan<I<0Lv=}l9>}P>|1G}I*g(S`C*%VplxpZ5{5sC6KOG(=3f*PjPgJ$edWLSaRbZ}%if3Xe28r+{+GP)Ej?eJ_o5jCDyPlW=z_V&#gf>TV!@IjoC$s=bU?9+(Od9M2gFnP)&ALuG80JM9?_#~@%>8}f!!=CPTmbn@wqv>*|JIr#>y(2Z!$IF;K953yg}d0qyPPf@2R#wxI6o0)zW@#i%lb;$T|c+>6Q!Xrizk>mkf4L@E5(j5_Fx67K}05x$SHR?*W$K6ycHLqIvd!`8N9Zu0yr2cp4y5$0bfVk!xTh=UkK@4&-F6m0w-#ud6S{oK7oa7!|U}rT$h?7&V3y0so1ZF-i?`nv7$$sWosBRBKQ$Y2UrKp)21v9{wqphqBT3J20}Cw09g6HR9;LCp}*h_Ne4rZB_c>=g?IO*P8`temPne5=M9kO<(=4@!jDt;N&JW<0Vs>L)sL%hhXDo%!iu(W3ZbkXg&FKE1}(OZcA!BlAn8bkpkuKf@Dg{Z@R%pGLXs#kr*;l2UxL|;f6>fN9mD3$0_zYeB8omIx5dpKm1v#?=m!Prlyqb3aP~TMt=(JaanD=qXk=vJ+#=moND+3vn#KxgD7ybFl`_R$BZVj$4ZZ>&#*RQ<Oc@5)<hmAal4OZ){+CIgP@D(U!^wepp{LLvPXf|^4}u$Nhf!pj@~rcIZMHEm@QOQ&>ldA&l#@phD6uxi7vpkZe8v0f7M|O?4ATUA{qR{l?9HIq#=Scms`Skz`~T-i2W>JtCw`%IMB$gQ07{!k*c4O*&xG`*YQ<-tSZn9iByume)OFY{v@`8*IE2%KkZD(AZPj24=&J+43Tz!TCg(WJC1)f8B_O+Ob?q)LWrnbrXW#iZV=@K)j`q3BBn4uyMxDi#6X>oQI1ZbjCt0yC*^L&UyJ*v1NTRNtN=CH#DH$-(4kE$;8rmbg5R%F|a0sV%^Xa;h_rHVl2=bN)%>x8ww{3x$QQ!L;1!L4THO}$FeIo`=q8}}o4~bK=`zP%-;p1z$+yO)K6Rx6J!=f6~!C(efy=7uR8<$doYFk03-+gUv=V^bpga|i|-C%Mc_ITRtbURbTJY@je>%J}kM&+o0dpLS)d+lLX*Tt;2-Bg#AzbQPbuYEk*OpCSzeheW6%*|c*uETn3iLHvrO>Kd7Q}CHKpN0q>PVxO3Jg@0>_LE*`V0%20hv5yAb2dj+web%!jZoTYbDP8R9q!UVPZ~X64eJ5GAR`XX>=&sPRQz+}m?mGG@-Y)C1B;5$YJX#gMKz2cczSZ6l=`zQQ%R$i2Fx2xYG(z}VS+ObSl7oHAn1EVI;Tpi)#0={V70Ctw&i5Ju@U;|i?z${pI`<Uunllq5MRV-^8FxkdzSf6s6Tq2t^raUt#eafgbxRITiJaP<FIF4-1E3jvItUM<OAgTO)opPFEe66_oOo71HfX4oU%`JBsF88&b-}LYlpef$c*&f<+gTi<xhI94B8iA?=Ys2qiaVRaBbHU6EiYT8J?!k_`hD_X|J_R41dYBZJd^aA6`-6u+gQeeFKXUG8ZIT?1JUFe&~QN=m4ei7NV-t@u7JmzI6yaCuODz;s;0OuO%ldjLn?am99Jz2U6g53sgR8E(sC{ovPcRE99%;r%e(CZBtEEp85ACMZCReZIII26_d*(G}0YOqdv@Iupk*qEwOHdH#LclLg)XqK~jc{2(>doH3RV5H*7gPBCT$k3vilr70=z01nu}ia%Nb0@8U>zFOtB#Op-SKG+sI}nPOEy&1oh*$sXV;0l}cBezBqSE@K16C}DgEeN%;ZhHu*M%*QlAx&s5Uq(7bc1*JDvlH<kVTreB)+>nPEsB}fJ`#A&gr8h@~k74-6dZVV}wV~WPp>45>|5lA33g;hc0v{bi#xzD20mqAR>MaM1#SF03$p&ru1!@mJ4?=(emA;BGFr=mEE0K2K<eO_lzx9+bM)wS=xhqY26`6<UGT&u_u%pSbzrjBpV^Xu$Yf89ejD**??}P9Rc?kmYfP0CD2pu-_0<YL90+GGo$1V1Abufi#mOMJ+Cq!c>Vfmz_HyZ^Mq)2xVlXb)9=|sb!4c`}KVTe!+@5q)NXt^y)-X>d}p@#k{)9T{QcVID11oruRE&y~`i3r@)`yOkV`_kj73HOVs{7okLw;v{M92^<J#4@ctNrg!5;sAfew0@6`7XClF#neRYb;46ZLS{|Gc$U|BO~;^>NenTDML`N|7cv{2-w5@<mz^pW+Z|Pyp)(Y>(z>Bm>!wyy6@M>fMAe-iV^F6y_Hv6Y@L)<D67hi%f>L2(1k{8>g$Lx66zjfw_c8a4+(z0QM*<Q?#dT!?2oa;5Qez@ct1Ox38KMF#jhSWP`mYdU4Na2w0Ki*~du0YEA)zA3Qs!8h%uHUW<cmaW&`=)`sMH8?AMu#a))uV*^%S<m{49om{@?FO6W<OkRnJc-+0PC%>*M9K7T@U7v8v7U=V#pLJXPFIo~o7)*tXEF{xc$lwjXC4{TB;xBWg&Y?KW!}(__xdGUY^K0O4B1o*{Q1WQ$T#=NW38PJUee{_hyKqLCw)ETfIA!F_?)<H+sJL#yGfKSda{hOWP1TS(jK@#bgELFfL+BeCG|xd~3?z8?ob4mnEmJ>qDJY-RH~<@XAI+~=l;gcj$KZ0M>-k^1~K@!;)VMBPi}+ci^E@tzr#8Fv;pX;BGgOcDktHrbi5F{9)#FQZ9Qh$wuC8vvu9rp#HJQJGG_!Uriy$@m#4q(`GO?>g?=(L?yez{sel@Nz-8a~T^mdP<eJd<?r)4x`y4A;yBc2JNylkKd4=BVzT9rOkTu2zem06gf>TrRB)MBDNf}r$Z7}(U;D&>YP+OH1IG#3J5V`KuUSZMYdgsF7~stalC#D_UjX&IDM54*bDq^q8Iz&>KUr_6uep`4*IVZ;?;w>c6H313c*SzkIoYE%}HeFfC{ST$%?$GxmLI#0BIstmDZmq2~HS=vz5vME<&3`Yyg+AW1HewwHcL;vn*4%hO)6gEaHRnb|oU5w)QPJoVV-!SzltukWxYacd37*wvM`W0Q02tZ<pimOQyGFIJ97RUQy1ph_n1-!=iz%k=^QQmPWFOmzX6>%KS){5z?jYIa+TlHElv#p}1gox#^Ni$3<T2WS(nMOLbd>qm0_@h=<c?x5cpcp$%fbM~3Qn5rGL+V2y?C?iOWK68cn2>qzyHUW*2tnx6@IbJ*Z}myy6t4@4;EP_2cpz<-`k{4wE)%Vwcf4rxc-lYI4SdL~3(b;1pToBaGyAa;c7aE7?aCd-9bGA7nonxM;2+7{37K6DIRd_F&@Z-*34)8oEyGVdC(xN8m)0S@eVxaTr0=>fxqo)!j`ca6WO<Fr_MrezML_02r?nj=y}<51D?528&rWF1UuI?SuJaE2|9|6_*4v%MPVho1qX4@v+c&aJFL20b*<Qj*^zS5^-#|Jw(P4<I3hI1FlKw=U4Iod9Y^R@AysSpn$>!unBd`HMw~Nd`b><CAdR#gmg6P#DJaEvzdLvCOff1mpm6;_epLuiyO*j8T(ewsvOl5MPb(Q{2pUm`*ewKH57rW<0#&k}!%62D73^*a=x(w!U%D*bNW>`S3ZB%mOp+w*{Z6@#W(ikAAxqX5j<34c%;Qkk#q{k9W_NnirFf)0AMdz=B?4U`5Dh%a-s?7HRcUMDBvL0N@INmaImJFAi#6<t~>7;5?ZA?Wy@BZ?H!9t$a~Us><K6qQEimtj9tI@UW+Pi{de4k{He_22v+08hzGJar8H{=CM$XCdzN2u`t8XM=Kp_qqokgcrY>(I5L%+SHnRZ{F?y3w?1nKy`invqwD5lvMZXTR8aea7iX2W44nIKjLNZtP*kr~ID1;8KV7ADXidClWH;B4Np|FN<Q^Q4$!3kg*%SY(@iKyWk_Nifa^^;?nIOpNV@WH(+o>bzM3>;}SwSQi!5hVXA6Wb=#*l(6l(h)RpLxV4Jt>%S`D<8q4};NH5WPg+sDv;H(bLDO2;3|S1}6##nMw(HS5TwK6ovt^VJ`Tiy!I=+ud16L@PH;z6!WReLU*8_p$_TYWbS{7Q(9z2@;rimrW|zcbMO&v0_viG2yRXGY1j+Atl=~tFbL#80Y<KsGZ1+?06-h-?rx(i-G;?r+hapR6q}w_-dKQ+U2GE7K$vl2Zz-jeGL=Ri9lznKsuckshyalQga9$ym4CiJ>G$;4-0Wsf8n3NHJVG^h&hNNbuV7{-mW!c;N?$C<xv&_vtR?F>Vz(+JYG~b_=FL==KI^^8+dHbGG)Wc-mqgSs@82hHr%xuKcFEX6)6HYD<e_kR`otY&%dW*SSC{CMI_<1uia;6L6=NHrK2DE6AL!&6fSowk1G^#Qgc`pZAaHo_2uKNp#MC>eQeA{9^${r)cWSxw^5l>NISI--Lf^kw3`@r(h4JJ&)wC}AGt(vKl35eZE0kR9)hV+m1e#ENiXqL}sx#EAj@9#dRch&m29S)Ia=IG^&ae0TUJ@3pqJq%HRN#8>@0>0(M=33L3RYy_Rme~YZFw&jK`mKxJRuGE{R88QqCfT<M@M)uo=!D5W_~G`|As^{toUjc8W<q6J_|`^Vi_OKUWy;)qSck@b+dNn>J=0`8R+}`Gd3W-H^x<=h6b-IRysbeGLB@{=X&P0wR#>HN{=Tl-P~=8GXCv%+HF*At-EL6YJbiqr<2U$dNs{f+aDFN<HUD^<=PwViejCcx7|9{DaP^iE~4{(VWGfqVd2{S|0+Mbw(`#OYeuT;dIQ3OVBg}r0u2(N!Wzu}=oSFtwDe&iflk_ibK;xnS0DNQ-okm>`AJs(MSb+c#o0S!*u*z;7SsAo+WM+{*R#K4d$sys{k0ZLOIROmf0fZY-Ki|>>uTA#P6`A5*cy){sMI@VHG%?j000aO2gQW)xnMGv0t9*D2gG2BmYF3<4WT2Vg*-zf5Evi;2ml}f2moDrtbOy)EYDTg@1`0d=mfUrKZmd5dHDz~!(i;EmqapLGip4y94H`PB&JsPZ{c@B{Vr4+GsD=)N8}~nqYtn*OOt`Bw-(7RxA!uZsnYsU%R)9;1&FHsxHKN<HV{8<Q-9(qD~en(dJm|#n68HE#i(wG!Mpwf$qoZZk%Dt!23rVF#tAro*J)vHX0e!<EFPwR%aS#EGEh8Ww7Sk8{9@G#cD9@%mJCuEr~KV2G{FX$FwT5^&`>jjX@Ih_dC+1+BOH!Wzg9+-{xF+s0^csT0>u)x4v$Zny(FP5ASH>4DiSKJ52Mu6mTqiRk}3>Jh+lCnK%PKAX0`-i?ZkdPa-x>Nitc<+>kQ>gBeLH-(9%@H35Eh$G%RK++0g*v!ts`Z?s7<v2RYm@njErRQw~|)qfQPgAIl)xkCD(bWjH)6`2n<9%3}+S4C7P%7h!EP>t4I7gqwvcw4+E)#AZrJ3Wbr+Y3k(7;DY<K?`Q%*S((sQh3QCF#z$#iRVN71aPfO}+EKy3g9P1jW$6SjCRxnIBoDAzX_NyqasW1k(ec0LemkZSP$HkR>NZDOu(tu&MDr=3*IVvVG@Fy=!q*EE(UL@!qTpFyveWTQ1j_S`yZ%?X1Fsc<ZT-jCU%a#69MjzIvthC{p=L_C8P5=>l%@?uuVXKhy?*yq*^FeY3oSuXjBC@d%Q%$#L?xpPvf)I(AeM{I9+860^QVQTj{0O%WD-y_b+fPM+8K)w-fKoAh_)PjcUCCsAlJb_8;bka3Z@ALIe@`4B)Jx1+|yb7yF%}{-uy?p_Z9xCv0c!!>{fh6RLzs%F;$Yx5c22_Lp<EvJK2IF5CJ;}oDNcFjN7W$3qGX7c)#s&j-jJ4#<>S6*kX;zikvsKYmx2FZg8u+@H9><LiN(YK(EKI5c>~?dGXqd%xiIGJT^-U27RX3ekufIh8Sn=?i5|_ALp|B8mO5Lo4})^8**Pb;Cl&4c~E>|))jHO-7eC3D|MXe&*s*N7Iu+Y%!omjw=aKCv)aCh+(H0NpL049kQ|RpJ|elx#hVHqaqm+r3MmF5d3K@&hqdTDyl5TxMHcAotNz);!U(OiD~G6rd4+YG!c;vUm-o(d7J#0$3vs=U3Do09Q%49%FIshK)3^17ZGZgQ`1=Qtc=4C4Vik%r6j>>YaiM%5a(Y45&fU>sYJEZ9_;LR1kDgOOT9((}t53}1d4oAX%w>^KkKZNb&R(3|?9@O}z(P1M?2$m0w9q98Lx+Pp$Nk6^#^NJ!iqa;JC23u73@R;`lwJMSaPeoBT6tp2vf3>^U*1Dw9z&yEP-7A~lzu$-&ceEY?I3<mP*XK0pww1&6--&NkAJytS0?-GYU_*b05RTjuIfzdvY%_F_eh@~rV;d@m+^hR-%LzRb%R77j)+Ygt+l5Q%sYpG?{W|$HL@&sD%CPwl_cjK5tt2k8ma&w_rO-i2C2&7N&#10{Vy$mPwMImexx4Qwq|BGDdkq6W9ZP-FmOldd9<cgI#;Ws=n<&!KJ!X{c#%VBrcJZ5*-@;b_{g-K;fs3ro<DdE`JGha*qq@ud*-&lf?L7qFvv2DpOo}e{K#~4%MW9c*GpoIYe<a-qN+p9Je&7wA;i>oYw*9kY=7*2zE*>BO@{Vu6FhtgtqpvCMD<^_tG7V*zY>$zNDV{;;-FM%`O~W=k~XLy=0O>>ds0!2corYN!SToj4&aNci`v%-QIV`CCOaH;9!E|w#ONWIsR^s%#gxrv>e+Q=;l$)Ix+1B{zo(w9gBsQq#L)8ph;(!N+H(HU5^aZ})ckg}$We9vC08KHnYn?tOph{(5R2<KUs|@=vSQi89K-Mk*=Zvc2q?DyJ?X=CpFlI2FYcGc#b#QJ0emkHrbobs*3KfJU${Z|A`@%@H`LrD1pUWh{YfK+>*Dv9vCpWxz{fknGz12wX!LbY#uF>VNu+VY6U^D{_oz+jUO7y+>ZG=XcL4~nplE{1o#>>@F^{i{j|F6c)x%I|<-z1Lll;tNMs_GYEtQmIz@in+%`u25Y1Usd87MDqA=i{7g7cdXO3?>fq`n|2le)%sX6sh5t}6ZYISWC0LVhUBU>#=siMS$=0eTW_x%|m1KP4T#ORNMkT{i|0F2X56Hk=_9b&+x>D2Q&p-KP-z7?gJ->ZV0iHThkpHd6&vDW6-NrA!>+YM;G<Y(v*(Y1p)Hcj?b+r$m)FQ8rTxWP+d}NgT&dOaB+A%D9Sp;SnT!jSt|{1o9mkqdFJ0*Cl#Naq3R=?IS<zkUZI*zYqu5Y2Sx^CROz3TwyE}r(4&}gwM-?tV<7r1o`sXnn~iGQbcghTo@3MxF$<T>#{T34IU49v~$76cZsnhLw|3sjdtrH{90_8Qb~4VUql-&*5)xMCQ7{Q=Lm3kcuZ|wkT3k5R+22%>^;uUr*)J|^~**W?JdL$QJ>5yaC(qTDQ1R|*KP<?d7V9oOgOyKGV(<9Zyf`NRgAdGao6$3OfbByI07U~Y%)5R@#Y1if4O1{5MT#YbZx0I<)9G<WMcUn=8kZ#has&mq-@cs=3fS`XRt;1{2<L%=|=-*P@3H<K8)ez&FQPza)$(Bl`Kc@`ThkT!+Mp!Y+V3WoLH!CF*O#P0-kfUDBR&I(Lm*?pD!-oCFahb;3#x}vQrKb2>*t#Wx_m>xtm{Td1s=%lH6}|Q*P(q9*-#W<I`4Q`i0oEar0IuZTG1hCJveaB?QT~&a6;$RsLXoSV)P7T9ZZ9{#OfS2Ycz9eXC4TDlW}8kg8i!(N~bg&}t8MRNR~1Kp+^b-C+0e-RE2Xv(we1`F^C0dCILbO@J!$_d@_Eu}3_Raic%fvZy%%tyzjrK0lG?Wv*z`U%ESwLnNys6g7Rw$IR%@@+q=jIdlz+$1)-#tbH$r-k4Vy&%@SksT2Sl_xLtC7b!L}cB|n8?*g@F-swgdaN6paT>t^}I&Twb86+OWzaX%a2o6}e@4;uLT+)^E0A;`EGNwmHgz%iGH95H;2IwENQ<`+Oz%DBH6Wu%*<|R%(#L>uqnu6s06nX62mHVbf76%3D8icy#8Onl?+=}TkSxBt+;^SD6pqg0#1j;uXm(@{8r~N}oB8f0Q3byUwQL~P4Pe?;*d<!f<yGT+SmPs!x=!zr@4V!ZGIxlG`LYSlAloe905%w1c`|Ht%4p<_XKJ!7jWb4|it|)2i#mzTNT#ZURCe9Aq#kSDl$p7?O7|AF*_;#FF$s(NbnB{|*wSQYK(&X_Wu$N3*_~UX$0jx%;a`0YzLeHB#HxeHX-pufGBkKLSjKK0z;tb|eyALHL;8q&)8)n7t4lOGcqT1(~rzx^MyK!M<(@x`;X^m_}d8g$9=z6B=(rIo<vd5e2rk2hnpsr6L>t+vZIyf<Jr-9A<QmMi&_>KJ=RcS-?k~3{#jfZye2hLnsZmQ{g6S(AUWWTTgYiEIi@Bzoi_~-nBJm97Rlmkkswd&k&$OXB#9A^`1nU$ShWr(&Uuwv`-{eGE?mJ&Pn31_h4%klzQ7|Sap)XM`*Ncdf#QDP_Tl;^(@aREeb<js`R6?G9JUP?BOUmbwvi7xg*%Vz|;Hoo)bzE)uBl_qwo|Dg_#5rRYGA<49F#@v;W80jw7h7~ZU#(p^uzxp$nNUX|l%Ny%@s8Ckn@o*uIh^!zZj&5l*qnMDZG?DLeEX9iut|8{)<k=E(=Z4vBvctkmN;dbA#ULF+<}dXfEfcuE_r4j5ri?eNllUwRz=R`iHsGj6>en~^ZNP?1X>}rkuJ^1iTTzo3T5_+9p+JFwtg~LX5ywcf{SJZ;9{r-s<bW|99tScjS6}n}Jk<e?Frcxu4C`B+qN{WGm{ba}aV^CFTZs^2&)Fh>eK(gb?O=w1DX0d#`$n+|_9$8VzirkkAe1(i7uGXw+0<;>-`Gqu)p<dzRk2C2)Fm1wPY#3OO*||(KQ1D~Rd-ZG`%5w`z{}GDs*AxH(@~_O1wI3VpCCA|?%ggwE?0W4Sz>soM;yOl4!cVf7sz?U+)7{p4!m%SzP6P8kqQJPbq?55j*w99#&bU?zhb*FzOFE4QN25F2n6`QSjZHE9yP;e*75PmM}P4-H-PsCU&@8vC!X89#SAsQ(>nmp)*7pW(qrUP|G<F-NqGm-J^;;har-ntn>Lw5I&wCYl&(tTvT?L*XA`s$G1+*3qoY3XkJIXH$2Pm<#5Q}ov7y1Pd9Ip<!ykUT<!r@+IB<g?HPEq_0(Vx1OLa+v??-LBj%dZ?Dbu}(46OHhTN*wP*KUm>xgLED7+`_0ln{VrK=MZj02!dmswC{sTE3-Y?b?o=yQdV>W&D#g7>Y_}#=q4RyRZ)V1i1i<b+p#cm2%ZhC|6=qkqFiDsZQuhQ>FiLsky5&ICRpkHT-jT#4sIE)jB<o3|+DSQstqh&0;U@Mb!$1(I8)dnR6;fV&g8!sJ_gL=37cFepJcD=x<HiCME6O&`8jR4XAZ6SA&_S(|iUt<nC)Pa&N8tXo6vzb3OBh<-#q}m4K`&{W?K?8ivj!=IEq@<+J8(+>S=KmFz21?c#SXd<=G@0ueD`JvnCGZ=t%+1+W`$+dT45B<j(Fb$Gx~Z89AS3F2d_fAT1rlh~qiUHmm!=wcS;$kGN)kH;LwMTK@&5PNmfu;}`A_D<P46WYpi%`43DVU=if-70>=E&aN_&6j>g{&qGzzdNek_*18L)Ld#-o-!cPhMvFe+c<Bl?19`Vw)edj7c6S?Tpba3RWb=MR0?Qjm-JkvO*TlgV?3943EOtk%&tr|2c(Mwptx@&go80MHE&6e6?8yx>Y;GcJWfLKBkk3|2I_;C+Pb85<#d!eINeHHwKKhKQ<8U3A!n^rz#24we`Ts1hEuN}L_@U^&zh2HO*{b2h>!*GhM0919X4+IBDNO{ueWPcSvo6{;jCU@^z(CloFb50Shw1c(im$cm8454u=Y#O_7^5)@7A7tdb>8y1&wN+%U_FrIFY5gO{r)Dlj<D|eavjDKv)UgaX;g-P(x38<@`6R%AZ1qJ?sO;6gMvKI-k)SlorIb&wQU^wlhbXGvbh`Q1w0%_NSRoAncobQdo1Ie`Yc3O$TupUZPFd#!lJKRCMZ6&a>Olod@VsRqL=(z;(}Ef4iQ508Zq6i%KH2{6R$`eR|;`EEtdq1fKU&4h6>l{IXUR(k5cJnp~jb3dqY$N7qx6WvKeBk17f7uf*Z!n-7pL^o@I2>r7cztTjV2+pv^ekf}4dX-tu$oD5@N0|70-q};k?OqQah!1C0+1bd8`>@V?qOv*0+p8PSY^1P!-8v0sNjdDN6Hv8y`uXXWAllR=}!&d-Xa^Yoz@$jXj*D9&A88Zn>t@U3NV7J3*t)P%@wdWNz$I}xUJQ_E2JX2}9AkLa=k9<XMpq;aeZWjYxr6;`nOZ@<U#~Z_yjg6VMSOC)-<s1!1Eoy5UgB90K76T%ag|g8<!GO><O@9w+FCRs>pq8*&BHu-57jIN0+_BoQ#+A+11`QE#F$t?>=^N}JhWx>}W3G_d!7%9fxlY`?S%8bRfsTk3CxE*KVI|i$wwEM#cT`6Y3G%)%!y3mHAAUdKY)%fqk{$o{OEj(o-sgn!@Z7{`4mUT6NLXlN7`Mx4Xd|JBhvs%tJA9Y6GDOQW79`ee3F5r+u|tgD7i+{ttyV1&v)6dPnr|YDO6>`m!><n|H9?;+JHBTmw9x%TS6>5L4#1f=&et<dOfkvjG6(RyVlg+QEe3R7Ntg~lO2W_GTlx{4T22OHCEj0)`<@dyZz%ZGYA#v}`mqmKgWs=mv2d2a^^(S=-SfrYvc63LjmJ%?vXNVMJYjAw=)|_FvLL5^olWhyZRLu5ztWOrgxbPP@J3jrSvqGrsF~uXTbjwjfjKRs%6N*gA-Qvpd0Gv>Djyey$TP8@O{8cNrro?yuzTBVISIOys$t^f;bH_u;)5Eb2SFRH{(H@!yhV4z38{&Q%ir=trjuQS6m14RDI;Gavi!vZ^y>~Ag}8YN-x@-R91`nBZ~6SKBeS^W*)nLbhRQcZs%L$<U;+=hOjLyEmn|gO2P{o^&wP|3&XEUHjTgSOUw4;#rU7$vkUQd279^n9b)2{}Eryz6zVG5NcS>ku*#0eCaRunqZGcZZ;O^|FrG8W0O*&#3!a|R%dJ&JGG_+R=sF`ycM+4LFzh9QP$jdOV!aI27l$>WW?-$_>-$lnNMySmqn7SyLQY|O2wfa%+OS*mSewx*2lxDaID7Xc5wWct_wtPW=SdA%NnMKT?pvDCU32~)NPZ3?vYQIv14`)vVge$H>I@GRERg~xowg4mo$?kIuuA$YGlb~er-wN)786P>lhq|{<ki!W)5ae7~3{CUJj=+9Fj=TvL2IwM9FHUrvs9sJwh<N>XXP0*~_e&vEpLR|cD#1|rnCU}!oDT*{?*OBF^Hr;v5)R~D=V;!1G0Am-GQoM&od4`9u#%XhU#yE>i?Y{nd?C=HO>C;?(~gD@b=5Q)?Rb)Inu?#Oi+1fD9PZ8??;x$mih+jBu%>rV&*d%E#+L87_zV%rJ{YlaOFL%82xwqwT40OxMfPx80|)eczsUA5*YLV3>#r%ZD}B<y6jUkX59;s5rEa7u4DJ)&idHi21@a1etC&1kJj?V-{tf8T-~~nBDufwi$C}$?8I=xwQ&w{Wta&KsDRq(w01jywo0%H2K`eQNojsbFdoe8su1NK<b|6qL?l71+9#=N~%<wPMBt7x<$Z=@jTxTl|6e5c*WunSvi)>s&&@Owr1@A1o;D<YT?gMpqlT*{f%rf?m2olk_w=Q_d6Q&eEG&r>du;m`zA32+=IBBKE1HL@MY(zE1TdeaIX12x`AO6Sh$IUxPu{Loxt_d)IQFj9$jv3*anZ7Q`GzTrbO`jqQ)qu!7B17A10)#F*=V$ea{)C_yRsH1U!Mi#R>^7r!B<a^*3&RnPE8o~^3L~p0Z$L<nBwA*?j>0Tr*X4qQ)@9B>S*>G_LLxK1mFM9D_)fG1bd*>Qmz@KM#afifIUYJA!jNdwQi+%Dul(};Ij6<Lglnt`<OI79_ktIBzQ5l8%SjOAA@p{+OAQOI0}L)21^y6+=TB3OjT-iTb^?#cA;u~m0UTT^SU{zDindTdAy_EZJ0Wh*xmz6Ni>Siu=fT-LUmp0AnOLPVMs370Y{VfI;Ws4%=Yt&eE`d(vRNd25g!?G2b~$J~W#CGF_iC8&!lZb#nfJI|B)nqDf1^j)Uq+sLB<PcO^=hQB6x`ofITzLI;}S~b`Iy1fo<)$05=a`XYjVEI^}m{E#QOg+U~)ODj<yTyZ07!r1uiyYR|O%3IrfdAV`C!%ZYMje>Um?Wm8ySrXg=Nrs^iLo@ot+NxaIWBP81Oj0sGg<?&=VU$HR?kT+IEUah`78N6^Jn!O-=x@Qx+dyNsG(NehV+Jwur9YbubvegJ!6wSI~hhhw+lrxAA;2rZ_2uvDh$@%yH|81ni*^5ScBvbIn&sY{UlZhrBiaQb3Au;OBCwklpGh)@mAiPA~2Qv^|7JU?MmzHT)boj`E}c)X<tUP)aDBiD{Af~JB{gaU7aYq=+{=3gbEIy~V{(*cvFN@FQdBRah|QJ8w;joqM0Cz%jg=>I3XZMAn!UBCnw9_rHnp?WenbaWR1#}>24@xxtj4Auz6gd~y#<IZ<-i@2|0f5NBjWF>-!oF_#yl_6Y|!nF{bj%VL)DNuxXJ=NRmp=<@dcLsTT*yszox!_(97v+;!Jic1MkqS`ev?W@qIve%Al-g%i6{=JbYmF0zKfrY2_6L;0nsHvjH_kV&i6A`;#7lrkGSB)WgVq>f#T6KySc#tswk}er_a*_!Xeo2z`scKv@t7<{kP40)c40I<1b~)VQ6z?DL0cb>U=7Jj=m76tuUq>&CwW1|ST3NCbjE$sZI{N~osd=*MADuHGr~P`6%}Atp}W-kGYKxKg`w#OXan=V?T}_;a#CU3qJg~oS}*Mo<H7*X=wj7K3pI34)3SaJl2er#{;i~HqKaV>-N%uZzv9Y}r1!>5#8KJ)>Q93u9-@-8)39RFQV`(PhcsDX!qxbsXF)L`3Z2Cs)UZeuAH~fzeVfxs=-b}B?A;nA<(9Ucqc?SnvQK#>B(Hj{90+-9e<_Q&Bz#5%97`x-RWZ@#I9@CmJDs)CK0kcl>z~wf^^;J@bE?s)2CD2sonSy$5@)!DsDR|2n;^5?e32^_I@{H#g#LCZa{+0BVG_Y*69h`Ke_7Vz1%F<63^wcKq`%z+-3{gd0$=Rte2bpGhugoc$JnS-p|&JRudXLPjSPpiYGB_*F`WegFQH3~qnETYd{xb2BNe#3tRh$n2fuqXf)b3thz^e3@Y}Z=FQ(=S;b7l}<d4=b(5^nuJcC^B@Y5d3Ki=8s0V6QoD9!@`HkP1|PxDa9L{G@heS)}UwIreUBe`@0@;JRYDe+<OMI*9E6l*xanbH+Be|M3(8+Z#2%ee1fa@rg%lu*L85~6=LvF))B2UaY=*8@?tU(>d0TZE8~%CQ)J25;9_L1pCT{j7>p|6C|?hS>$N_PLwyZfPQFowfFqZy{LwrPC{9xQRV|?<5NSCP!bLAh(>?%TZEZ5cBVao@HyfsrEUd4V@f|rAWCKC<~ya2oc*SbJCP$2)@bzG}dXF-b;r!S<Wqn_C=HmmklI2vvoyAh|z{)yb}k`cP7VsEVz0(kL^SF$1XlXyS+{M^obwte%63<75|Qs!>j>#NbNNz#3oNJi~==|Nk{d|fTffdbJMaZ!&YDeaZePY;($2ytvP^~9WE*sYDkg!?jv)1ttjyR$f+w3=0k%cEf8Z#739zNT8+K1y>1MKTl50u37d(^RBW;K@GCyAGFCelUsaU<49+Y}7--w)Gu}e`lOZb0%rt&@9?b{=Js{BZK%tC=yOVg&_Ck`Q@b--rS2e;vDg&d>1hs~;GehHTD8?N`I;6NCnulkuCnZ6bBM!fTM2e*01=m|i2-bE5Ak3tG{LRd*#%YT$!?6(JJ&UZ|tC$$*B;pWYTP?fLN;{gq%V=iK6L1~v&8D>YSMh6>$rwJGE83kJXMv1#6sryP#*4he;h;YjN^|Pvw~O)pkw?T?Tb?a<9~WH+_OPMNAYqI|yKy98QFdxkcBxgXKF{L6?Se=7<$wBb+O_lyEZJ_*9#kGKVHieUslaLQFWQ3KlMzf9?FK0Nv2XrEX`B<kJ)kie9`xttXPbO(s}v)Qpy4O}m^GD-0aGRBcL1(=_y`&CrlCHUmp<SYR>wbZXQ4)9j`pQ0=RL08g1rof9)BndZ(Re`ZY)XQ`{KVzYOU;nj}??{3bEm%yXD$=GO(Sq19Vgp-2Pj_8qvHzunj{uL>#d*@U*|tFmIV{8M+4Dx-8`>aqlGI>!@|?6RfyhcrXpc#zJ1xk8D5LznvIBP<gK+xaynWM|}wR9HC0fv*370HM)U;W0r-)MM@8;zvIPE)08&Gs|16+LBA5UPw)Uk1jZ`h2`S$f7zQvngOv4@NN(fI2Vw6FC&~F{D>w~Oj04G?3lbyLy0xTR<cA{j^joUA<I}%W0@1cZ;0am1;8ZL{a>txVJMNHEHh)VMC;253l+FQ)jEa7`MQ&$|w2cEzapZz*Zg#LOUR#A{QHCaA6b<eSmsJQ(d_dGv2OzlZ)0_9!L5`I;qHEx-gAf;-csmOCw}b?PT7Euu+J23=>_XUg&hxUr0j)w3Wt_deR-(K)<k;K*J;MhPAds!zR@pLb87QaHt#Un<($WE=pUIvaY2GrVc-0Xv`r~Rv#vdaIC}=za5=I|8doX<sEGI9d44=!gi1CgH1hH=xX-!Q}u)IRld*$gu7;%R~enq@!s5pH6B#$HX4JAJhJ}km<#d+qLe{=1opQZuQ>w{Htgu@Dy0}6LZ3-lgWxic*7n&AOglU8L#n7^BWNyqXuE7T+Mg6S?C@)5{U2d6!@1<eTf-r2t9a4kLxS&HUdJP!QB1Zn*kpmmJ84SN@XL7b`nT0`3)Gk%=Yz*T?M{i`2<tlWe@cW_&jTS#si5>CV=e5p?=phr*_+pG2KO?<y%kxM^}!j><*S^{vSb04ACQZ4WB5m%&(_p#E{I<0PBwit=<N}Ck_wu|U~5_9o9%##p<P^Apd;46*gOqV7~c^0_uBWuB}HY=5o0r|c)jE~zcRPDY8{+AV`H<993Y67ncqWyDSM^wS~3a?-g9G6>$#(vR5%kaVx$G8!tkvb8HnoOy1ilUg}X6(@^HX%vD2#=-sslQ{Q;_m4H)OtC^R@g%v4Wh$Rj@2;7)c7Q*s0%U9OsLnwO|OB>WL*oL5qyQ~FBx8o#eeh>AZe3#c{XXH(Nwn)cVxSS)h0%HcI99M-0;YPn-EH-+JKm;uUn*e>1&FR7B4$;tITGpe*1g=IVoJhT}+=^!InW0e--f>16&DBmu{Q=_QvbTb^?t27kWhC88%*A0cHSCZ7VSCFtM=;YlCw+4`^~+Ps4Odv(s4tzB+!EOb3wX5y-42-4Ffa-~uDCO>F<xE)V5tc4M+NNjg<oQAe+wS2A)ptws?@$8+wu3g~txKQ>K+g;Y_}`|?iJE@EZfzU$zTO057bi^>#Wp)9cWTQ#PQrUw9HlMAZ4MP4<Z3f(~G=%#Wj104y=9(tuETi4j><4<-msy*-yAY%8O^lUi?Vq0`~oeU^wFNqv3B{_L;Q{ZiQplqHFt0fc%ab<5SYL69SKYK}cmI<}cesWKz?GUUlSk2lK*c`4M<eX-WP@^hEhlx%Tr}N`jJE*B9%K}d;6--T%#G`kqw;e^9Cs*)GI(L1QFaV!kEU9j9{;EjSolyZiUQMU)z$^0U*25nn%bV_+wf+SYduwyd0P?v>y=Ik&Z?k#IZ{<OBp^E9Z1dp>Kg}gjHKgBj62TG9Fml3mho~p9EX-6Ii0W=*hrDxK%$g7b&WQ+3WdK~E*i3*)P=f)>q{ki<efOwXXOt!^4ZHRAZ>>IR;W2Fr|<i#@I{CQ@@SQg+|eRSGHo?80aA$u7K|BbvrBxUWb!KT6ZDw`7Wut+hIjg1tm-nIT7&aDJ$__&_<45_mTIX6BH38Iq?UM8GRd{{w?A#Dryq8wY-rn)e5*UH4kYW$b4LS+6W*6hq$D&tM0O_r-J!eWxP`nG!P@&s0I<nmPuvgf7gxm0n8jB|EbhW!%##h*B#H~L0j7a**&l^KHNs+#yj9RdVFwlZN3x_2KS1)HZ$n32(WwbAUmWV_%jw%Z2TErjwwu8rkQHuf2!(k=Bf++)^OaHoTIm1v++WJ4R--SaG1NpETfYYsCzJrL<U)}?_wNI$v@Z9o_Bf3++_N;!3&Wt|`tRWj1671-M|qG98RN?&}!{mML>TURya*nBdIbrl~-Gi<zcZ5tYsIQWYDV^6*&QFp_4!G|^{a(jEQ)u5hm>&dh_VFhTfXAw?&ieJg{fajC)sdf~W8_TU7>Hzq(@YS(U{oH>y>InWeq%A1miLo9NX?)pYTNeISr>iSqz@fvNH`=Y(*$j#u<-A=;o9aT$cj_0^*)>C?@(mhB-GsBmG_0KjwBuM=;Xx=m%?{?;SQ)zju0W6)sLB-HP`a5MHKk!xnt5ZL^3<v~xl@9K<@9X5P_%h{hEqJNv3BaHu8Aj;D$18t-~Cu&QfXrd0F>4O<VReie-!29Cm!JF(=-SOiE?Nzf&*M~e~)HKNsy{8q--ju4Cgp$BeOxr)l#zlP?hiW;8IKN3M{*1a<pq}JlQ)&K;3F*airAEyfs#i$eJ%E9{&?s767-cz@*E&`5{AHLIMhz&C4Y!o%$|%K5u|cOp_riw`ACC?9Ipb&Y}@v4Zp52cO^FT`#94rg0q@{(Fh>`otD4pd9l+oT8So`pG+Vz0pTnmVAaL|iMb8({8Sj*y{PePm{rd0*lPCCp87g^KEo9`HLd^6g2{{gd{e^a)Tp70ZRQGePfdoVHzo#cu{}$k%@q;wZ5LxCCL+J7(z0EG)yS%$jM(N2Mj6V;Aeos6Ect)0qY(<~Tb$&>!8Qi|%ByE^64J|gn}E`9%2v*I{nw;0m7|A~Nq8c`hsMMlzib#*W1<QjqQmbLCsB}(BKy?DNUr#61~<3gz;iIsJ`0(WobpVUJ$8nzYGIY`wEOqa2qjF^aynZxb3_Oy_`SBme*D;y^d|*LI4^mr0?1O{7#KALFQ}c;C{%<9;WKlei1Zn~bnTN+;QrYTMk+L|m=RNgb+k-UE85g55;BvR3wq+W`=9@$$)L+y^oXke@;{H)Q!f^gQ_?@Bt_f<*FZ&~EbPPSx->IvRNN6tYq4pWf&fZMN9b%3?P<5O3R8IzT2=;_(o?n0-wx-d{vqNGmDNX_b&7m|H+aNdEGH@+a;r05&Cc0louRL(c_{r)$@>=g&EqX@a8-{`@0ptJ!T9UvTMF4NcIsE_szwXuRosj_B{zC-z=Fa`c+rwYuEW_FlJvR>KF>6BaRWwFS_&~>lb3v>0Es2y#rpWKj{<Q(f#Q#6~4<)Msn*oLaenH?bZuNgy7{FjaL&Mtln5dp`Jf-!R$Gjvh44P)5*&Lwnadg30RBV?0^dD_!`_D%^+d-?MjNje$fQ250VPC7d7&V!Ugo2a{ay7s1mZ8{e+<Gdzx{s^(-t-)qr#6=j^skhkGIgGeBA2&1ufq||<oyw5C+2n7zeeB9Aey;NG3;m4s=|%dg^24ZD^VD*DGc5ev(7C)g^D)G5-H_Tvd~xP<iZ$6`Uz!YWxxK1m2v5wFf5nhDl2t5AJxx?GL`xLWY#^Usbyg@ozJW$NxwhA&@{_1ipEIhBbIHp%=u&##`$nQ8bF8R-y8{zLvp*>Y%C6}mogX=k9pNev-@wNBWfYoD?PU7lCrg$VHw)<rM;$AG%2KMRJ_ms=X3dRGW<R6-`E!-e#Y7TUfk#WWNZ=ql{8^Hqo;rsd)i)-Wc=oTm-GE5(tnJw;DS+(1`-G(U?6$mBK@p~WwB&yS)F8zpuWQK2qy|pG9=JuLhASrjFurV;=<WbVE`zDrdbdEw#q{&Kf^O3kjhhBz^G^*6;Ou9(V?~>skwtVrvw2O<bwznBs(lVKDciq^yMToeC(G>-^m(eNbHL^jtLLnvXx(q%#{;5os`EzIk(!iE@5x6?3=2lc)T--Bvw=&DbNI)0t+lyDg^KvQ!e7^rW!(lw$)h|%xjw^FhV)IlB{d!m==sr+0G$%2AX;@%9Cj#IxCCjE&Zv*GhsTo4J9zx<umMqbB_t3aY&Q)>)d;6W@2|k0#Rxkrk)ThNe)b}`jMG-Khm~s+qP{8Zrj`P_MgcTLhtP-8cJ-<gDzJe_x0v%KuT62oHWS0V0%OtM4|&%C?Q`7CD*Bzt5Z^WKtSXrd;4rsYuY?DG^$DU2Bn_1w7#CG2|=jF8FI&`+Nnt=kYt`RB8d+I0eNwA0F-YNSa0qt%DK!L5o5)^tv;JKE`yNKeKy0my-AY8L{<XZYxABD<F94Usm+<~xTbg9Or6NlgCUF>A7qa!x8=E}4UY!49*IP=D(YG7U{B<=<cT1c@GQ$TritTv8jWsLH|xP+^Wh_18G+u_lcM~jrY(m?{}bjfn2F?^52f12lNjpUx@@BSg?s6>PM+P~Vf7VBKtT!Z{X|$4WL&wfdz)t^LUIYAH2F!%VP|%C#~GiT5i%RPG_#4+=`57j1JMQrNY@c-UwcYOv*BxB4IaaGj`~R{-FB2arG#*ITOIl+_Y`{PY89&Olt+ksF5`T#sn;us+YiiZnL~i^lRcKaxtTYF{(pBpzS@W~6q5cT`-JY8k8EdE@#0X*0D=}8D)fFUOn@O{e620r-|XnMy*PG17&*ga;Q1F#dqY(|hJ3Li9Y|K3)x6dt_0B<*;daA|%H6oc=<FK`b=+c|*Xd04UAG!tGC>M{wPTPQ)U?yxJ3^M3LvLy}rFrC4MZdK?0V{Ctd7PU@1H3n%&l!Etl2tkNgM?EzY0Ji#r=IfpC7t4g^X83ywN94Z+2ZzU?a#H{_uQ*amDNF=;tLW+bS_f?NY=DnJt$#csGefpj%=K~J;*y>dnj&Qn}z96DCw0I2*m0gZA<r|LN8dgb6*|NhECA-h0qBLF(CvO4PX+GqK{%@AXMjh`6<-o>~Z&MhE-EEp_-yT6kI?v)kOKslafd$%!C7my{>dBq-LBKR~*#_Ny-zF%pcij2oTYJ{F`tjU=t=`V8u#=VPK(4hCM|^-!6<alP1nbLs8L4ADAV8^gb}MEDL=kMN%eNyLDK%L0;z~$-Rr^g%q;5FSu!5e*|0@rcVvr6&bVyMxz^}qHv#XQxT%E^xxIf<PyD$KPjyXHYef$z&!^?M-<&7IZ<N4895va1MY@4%!*VjpE7wqMal0uWZe{F2rhbQ>wto~9DzuBLMa*;iVbR`#s7l=mJolWAq{V;dKAN`yna!qWK{yf8M@2(xYHetQo1Ft?{r!n&VD{2`*!SotUafyH<Q^n#o;2vMMDXP>G|`E4RPV|pk!`-QqByrgs&%ErFX+@5_*a^>^Wg*okjDoIO+Z$3Tanwu6lFjrU&EeCz&e6bjE}lex+h63yQaB39+DHR>^uDk<wMGr+8aLs$xOHgLT=fooww~trFfRt4;;(?5xKpJtV|oq3WnadWUZW1amL|6c!>7h~wdSI3CWj7*YEH^Z*BvlAZ{d1<v8}C@{t0j57>SV1NM_85j&S0Jt%pQEtge&(>nFW~LvZo<`M(y?`FG1HN4dGcHY(YsPhkL;N@qQ!9gfwkAxuj_ljItBAtXELB6_Spj57@>IsnYUw;%i#s&3sP(}%#0Am?C~7cOLk%HmEf*1ZaNl4hloCV*D>@s1ooF0aFN~ddy-$45Y?m&fX)-6txNlfw+JgQsq-sq4d`d1efclS-V;McSTkan1RhqDVP=_--<FzOWg;&E<1h06CX&xK<Cl*ffN}#PskdW;Ig8PrwN+m-}`7zjVR?><iI&nYheNF+qE|WwR%6s(397)j`fJ(ZDj~|jU$T?HuR!w$-jVW#BIB`rj+i6Gy`dla9Fg;MK4mfX;-=9exw~C^d3}xp`zZW_5UwbeCWUwlJz;uSMD;MYKDEfLWER9$HRsAJ0_>lhT=8vL!#i>m|NKtrr&h6&tS6@MomfPnUfanVCr@~hfbzGEp?|`y@WF%|N5CB8#uylg?k0>{w&fF<YMLD!x#-1DX*mVV_m_a^`ia%cavQ?mAvEOnxPR(<@`yA;c2r^0IOL6+!i#Vy!+UdiMz`G3O8tYWCLl+=FQ|Q_#K(OMdiIS`PFZlV)q8%BoZ_Do&2)#%KW_(9&OB{{bv;rVHH-R6bw%~!JiP(`@r9^3GEFkHsQ-7~87Ro$!`%F@x5xbPJFe<HE!J+b~)#4PeHv|DRPtAD#@&@W~PQ`=)P`d!~9hyRDQiF7q8ue;`S00U&O_6P;WYq{mhNIs{y~#5Rd{?qP0k#fhLZd!?AXUZ|R6WH2Ut(1o&<X@rmhv|fi@X@XN~c-;%w#u-BC=K7vJgsMst(fr!K8VnF&+nMwB|>m1}Yxwc@qxQ(D{(OLr(;0Jp_5;EJV=ZYpu{%q)Z(J8_~2lAWYI53G}uVhI6SXPB2z5Omt@!00wUnzplUCTj9E$4i{x4%N0plf!fU!#^M(EwHjZd)6|Yg>3Kl8yV6Sf&i)(SU|*I?FPnHc0%Y<F@m)0ZGO*2NNy3cn3lUI`ELQO(IsxIc5xNL@QGTl9>l|~<50f<W@qng^RNM^`1&g7`t5aM$$Yj}+z)X=K{-7y#gr@#q&u@JAO_P~zwdn|I8^8M!Y2A0LZ*&>*!+U)fFDOf71{nlP7n-oLI}R7B7zsKjBO;?nP7}GKK}8HmENBv?Og&Q?XU_e`V*fH53nyr*C>9oWlykV!U+_+i{uFz<fFv&HYQQR@)<7<f5p39dZda%7bEFbgAh)ZTe@Z}5&ZnI6MB%)qZ<j}-{q1>=skw*SK)&Bj_O}&@7ZJ{$D`o(MU;|OeKQLN}iO{-2{}OB5*`zhLWiYskkYKuLz|muTXyILmRY`pw_h~doJGci5>m=*_h<);7?_4=8yN1HWQ<fMOY>iHc4LMQ-eY(@}RWFy|SV}C-S~qXlSv8W5i^6FI+*!yqtVk&djGv_#p77noftdT*!RZk>td&<uu2%A~lEP5Qxo$y-v~uEi*FBEyfTCF!QZGuw=R9M_;rtcT7LPWX!ju#-VX)YfyeNQbWWWYru#pLBjz%x1gwyS;9hj6K>y)P)+1MYlo)|t1-h(`FkUUg^<q=}?FYw}*n3nvn0=ncN5neeg%<-YITaBz_s>&@@#QM;LCsX_%yN7sPUVFJq4=Bg+N?1II*_4B12oFWQFU;4f`v<1%)gOPZ1;x=0x;@!D*YVb1hz6=Lg)l*+ltjQ!t2f;{{97H!WasXfz}KZ=2R=_oS)zjJMtqkD)<!wJyl3P^_b3L!76px`Sxr`y+Q5qa@app)BP&uzMfeI^vg2!juk1F8ji3O#Ej|fzf?JfA_giOE(*@}OS)i+him}V$6LepJ7I}Q90V1Xq2TOgzA28J4$@bn$WsZ+))9!^uqx~;uK49^~rBSStDGYXSqUCuzt8w8fAZ9AGFC%8@_Gx#9Jts3%{4^zavxHK{&a9>5%uYpmLKl07<W=!=g9M>!djanS)CoI1&yk}{_aH#@4?Ki>oHU6|qs5d1m|VF$bRo{(6t2i}*a*p}TEBrvh7Vw}w>Nbwi*SBR#-4_3wo(0T>4NQkn%Pxs9qq9{R?h#tOSv*s>!@;lO5ex*)+@5A5D{>SXg#PNX4D{iTgQIzkuF*Pjd|pBH|zaGR7Ke>ahsQNjCld{-Wf~V<LWR<-*%L!<=&_qK8j~IL1yRhERZNuQUt`{jmb*HiWS5n)6eG@b@dE*nkD$!+ig2ZF3P21`&&OAM2Yh&7m?KIw!A*Lr4ds-S@L`tml)2UkQ4qCMrEBuqGKW@cc+7WsLI*fjbpbuQjr+|GpU<vk&Ze`V^L;Yyg=~%CJX+fpk%=#XRubcNg!SyXL>}0C4H#qs*V5xA`ew#uJ}uO#ZW@9%#4QLJ2b-%n`xiBgAO_jb-3Y;mOKtEL$_pz*OUQRYY-w;qg5q`___6i+riSjb`D>5DmcfP0gI0cQdmsMbO(EuLUuzS1^I*VIkhIIlc=Aq{7}6J{a$KS;@ozy+k}FwvT~FFTg`4E>N$^ynrIr=WR709Y7DdDCMsq%d~5^tKb-)6hJP2&OfDQOnznV*5{E#Iy-}0emVUGu7LD>Z<eXnb5ZDMT<hqfAl#<91GtK?waeL->t8zZpfKe6BakLOR$dc!;CVWSP(?Cuwl^`}@=7x-h+V_+E5u9{1>7l(Hb8XDHszaL;dG4c}*Dk}X!|@t~w$M=|=h8umS-_;q+{1aq%j_bopMwy#k1rW;=a77)nURX%o{2rOUe@vx&m8VRSM4ESjv**0Nhwdk%kF7x3T`khI20Z(5Mbq4->e$?9V&f!l*Q;Mfvo51jAp0j-GC0Y;Q%>iC^iFv_;LUry`<ARKeMFz{42jVMV#f+d00*TXVK341rDWPo24c8XuRd{{Y+g!?kYA`@Q<28o2rbM?#g%xegmT-j3fjvq1Yhn_5-tOb(i(^5mIRmg?~+_GtbKTM_yImsmxpH!#tDX?ax9PeWSeOQwrp<uO^Vi$~t>#ENP};*y;=sgT~e6=W2O?#8S;g>jP%X6>8*CXFoGyY0qlK<^f=|^6~(+slc34xs{xF!syf`Y7~X<U``Ak@X?-?mgYw~DA#+{Pf&|3OwPLVrjG7SIBy_W^Uw9K*u6WIhM=jMtq7C$BHh=dgU;04`O^m^%ir|P))1#o%<AIc%6ec!RCw%sT><Y>bG74xX><q{MMY8WaqHs`y3|U|jV;$;QHdFrB~t@tl9Uz%HXV84rm-z$P@?K!nqp|b4RJ=M0$Hs@UZlPM)gdh<le0$>jkKAi|8v|gylkMgQ}OD{dw0TzPZJQg7P)bfdf1AKt5EoJxXRAEM4A=nHX6+xj+Tfd>tw`PHtN3rt9u48XXAE<UZ2c6;n6Y&IG2XHgW96c`WiHL>0^<107w?S*fAc@W`->Ma!9dq<BHTUoHbhngfb~Z35Z;{H3q27iCVc`5jH$2ZCX}Zwwa95k?6JjAow7&K_IW+V7ThU^u<9|pSw?ZH5CA9&WRPq4Cwm<USvR%eyNKKP9^O#E<h4b>uJnz&aeFmts|iHln^P1eiifUWOrp=cOl>+>k-rmMB{A!^$p*p=m+R4t$xdPTYn2Q-*w56P>MVYq>uV$(7;~dqG{k>GQK$nc4K`-y^bcXh`%f~J*645WX!$p%=N;#zLctK8v(jh;U<_rj=ad_Y~vw`GN^8$t%3D5kPzmMM%OjSPUTo4Y2EW(VEcg#J<x-k(3b<vW%Xl=`4z<d!^f5tck(6&CalJEnJ!LVMh8&wfXimRNc#`hrnZu}@HQ4*QfI#IFCo9Qp<SiPE>O)Jg3r5&;9r!6KtS4k9_uIp;p$8?L^z9#5$A&vrg#PJ-VdpVE$M^FIclLP$RJddx{5|)ElL&mC23liZ?wB*RwJe)*F^uu`R1g1vQlBa9<a8ioRyo?r32Ak@UP$uSaj*|u|7iu)5@hV^$PlTEgD~kP$C#-^v=s~n&BgaRkSKCi~fq7>12L+!i*BSc$@;juiuw=I@8I9CMuA!KDBq+EI@jKQKNM{>6ipRdWzWlKn?y8kqF#kG}s;Xnnc8fAXqXJfUfix)snpSqkFJP0J!<es+tj-dMup~YRkjiuNR*eGe+lWc*ZE3x2AQ9dRY8iPwfV5G5cN=G@kEj*L_i_b=8Ya1}$h-V#fNY1{Q%4@Qxp05WD(}#!;UBDnPO|8AK=ZkEG&P7J<f`R~c2Ld`E#Y8OUm}uyvA^D8Cm`BGiPJZ-JM|1c5F9AHLC*PM@tcjTE>$-3RGG*u_RPrCkuUg))7O?TWcM5GS~4#M1sLtk{iJX2%FBUUGFOF*;!f6VRB<$PN#9N@bPA0*>Um7M-b|=b>aw+;gK2`Z~NoyHo~BFL?rsH_*e_4_B|vUB1@*Di2CE4z$^l<7idnU;&CPk!ObLhW7H_8qGfR{;d@Rh>dAkj_YY_-i#zCCaKtP4e<2_+;XO#7itikJIVQ{{3r@WkPr_pgMI`+ZmP9(svPU_yI~VB;-s~70DO!53JzVEc|iYB?eQ;e3qVUxYDBy)o+=&e#j;*5(&6XyDRB{OfyHi-62jgjsL_fL_GJrzvDwZ1iP&=zMqbFM6ezW$i;+Ms1b8?#rV&&Q5`kOasyk_V<WyHMmhQ!81G0}xV^sFqKs)zi1_yv$`1TCi=1U|7b!XOzi5mL5vxG2-)m;^av%-x!DDGiQ7*r30fe7;MX`MX^A~BXracY#_6rtypT6`MVI}^L-riXZ+bJ5_Rzkuj1)U_L!?pg}}l>wwiThjJ^NZX8v+-&W!TSQSpH^-6`bk1yw4?D`9@iwJ@URaKEx#4@71UQ#r#dq8Ie`EX41c9KuLw3Gk2vMWY_jlx3*q(Ygf&?B0lm;C`SV$;KO?f795Q3Q`;k4`r*X8JA<VNUEZ7~X5Tn<tMCIlmC<otuVf%^tvw5C+fu!eB~xA{MQ#ZBhTWtf-*fc=u?^+L%`iVLy7MhPc4EIMH4g&oqn0>%VBN&<n?kBDrH!s5fAUFO}LXP^yq2ZFXvCfSDLg~59Hsw9}NuRy?IbDmmLL;1w0WwS>Q4r?cTl=MJgN6#x4LX;FBm|UAsY$)H*U}un|JU@4MEq=KlAKZB20hu1-WBa5~Q<g6EjG8-?F5_^{h;&>;Ntf+wO_@&nno1l~8KFZ^S8>ERfovv3`2GvQr4w1%q|yTg!z@wZ_ZHhHK?TyE`HU~5iI!itxW9j4YLy6q)_Mg}>BX_=tiPb6v(RC-r)LG}vRmGxN+cM0onCSJ=>IIPfV!RlSVT-Vd?;nfsUW$y@t71^{H<H1GsW<(IGx*cOokzXuXtoroI19K)}>gp1z2z_mLu|n02lZN5C4!Uo5jW<p?a%+^D-uMQmy>_S$d&a{w$8whZ56eB(FYLI<A3;n##D~){>QcY$z`EN=TyBo!ncyLCJ`_wpQ{9%O%aukEcVER_@25Sc@d+g}2nnHP~{GuTuV|yN#DHxB%S--V_{W?2M`O_;{RUIR3sdT9NZ^J|e$N8HKYW@M(QyAl3d3Fx|jbU<WK8<Y$tqzRciV>IBRfNBO4)w#C^ka43-1fWz11YSDP75coAJ$iZV}LFB4E3JwIkLnwf#P>Tc%cIFyE6UhsN?iLY9IY?Q;dEwB%5E+4zun0Va*zezkvMS{5Rn4ns*sd5!spMo0Z=Xg~$if{a)&K(1lT2g~artX<jkyD*uyHrMp@GmM(T3O4n3^Zlzc_~$y)c1@$GA0lJ+81up2n@i)zzKC_R1Fifezb>>IT7w-<o;{_|FAVM7d76Hn})&z%pe=&nu+Hi50nLn3XqJELF{wc^5eACBX2NUEe(Ns;KnL5f%hq@6)nEA?K+5i&JrO2+wT-xI%|G!Grv9V>hh8TNNhA3nla_b`*&Q?~C40F4nm4QNCMUVgbnwK;r1(ja7$)3e=Rh?KNyRTXHw80N{N90tl>)d)9l@MmOK%_2Y+bLWUpi2MoGzn0}5m9~92KWJt^cn`Hmheihk?<TkMXb$l6r2&%&$XO>9Y+?0zMNSvgDtrQIbHg0Ba=r<>ywhnv=Tcji*W+tRCe@p)~d6{SRHUU!?93MTXR6=ub;lA(83BpmE_SIo==}om!6fNkDqCb2hd?q04;N2K|?>-g3rlO92^FLM8PXu5~G+P??Ju&Za$n!dAAtJMA>2UO+7{j=~RLFPO)ymVg&c29#g#-{HAScfp6DMS2T|0Dld;@-v@v*@1jzRyhU;>#RiLQ|$&#LADJb~Q+_C<GVh5_i(p6r?;x^{eh!TkU^_`Z|8^4usfikkGlnc?IEcr2D}1BxIsXIn@FaJ?TTvWu&@h(xHZPPOZB3#i^yu*~Dp#W$1Ty?WV$z~bB!u5S&J9jA%lmnIzHJh^wjg826}uFOMs7&1~S^>A*KjwmKxj}SOf1naSSVOdWpU2coa#c^Bz&vA|24ipYgzrsVtId16;u-#c#vWo@+%Jj%hj)9<W2@=l_wJt?ob-Hk!s)82Nm5HDRs2p_-&RsB~fU=4)nuMJz#_NLe{!y5nKO6U|Gc)qyrtF0f&L9FdF^&hL8?_r^NoVfeX85FF_j!ssnQvu!X^4??v-8K4)(+O1!*&QYZgD+Hwr6ak1<NdWW2b%=Ij2>YBut)!)tZp33uoP9<wq<<I1C7`xkO^*&5cRNB!|KBKtc;=UD&-;Zzhs_fylX0V<-~9babANfB)^2_2Z4p5gyOjX8_eS`*npMf<lJHC`5q7aD$RnctOcE6eEWFZ?4>rXojx}^JZ9RMHl;kkr}{&l%F%vTwkFX*%4xKQGTF2Nn(2IU1z^ErzzVfrz(e^*IKO0mG1JD;FbOD8w<Ev@w`UheG^WUvo~&mO}&&UTO$|V0fQsp<pXhfVTo$Lb(occN`DG?-p;6=7hO+YCY__F^Gvz`H#BaWK7b-wJlP$KK#!G(WOj(8qLUkA*|M!{<$`t$$@K0_rdI(3>UcAAAl^6bnJk)c5E+blCI@aK@V=_{*BuG`^Fkn{dhOgaqN(IXd4XBsllW<5_sL7l`l0N80dF%V8;=|}{t8TeCx=3++JJ;f0l$Xhw}n;{;=V#%IcRSth0YtSp2&{cB(N^!(qt$K5$g1_9h()Wx^N_>%a_1LvN;()3BmGP@Rrtl6MyOmO_e5=w$?JSM_;6UG@r=&$rc@5?{LQ$47=frL<hqz=Dkid^R!;va&v)J^IS*U1fF!oQr|$MLsiJP(!BFtui4bCsR5W&Sf+}aXUx7^SW=_K_Ddfa&4HH1;}ibfAn^kd8F`ms`5n26r*pP3$=hIr?{b=GFq>{cE!O50ZeK)|hIx!}EN7<7o`T~??96<{h29E}pg!y*T(1AJILt%2oz&hOII0swW<dz(IW@udX`APBn=$;XAt_RI2yo}h()$9-jZ-<mD*~<|k%3p`z}tIkkQ;IEAMRwP#La&?#14Kq0T%kMZYgmZmr|9krcOP5>4jJxI6>*u-=j$M77%51IOK=*fP({(5$4wRP+@iCbxjC-)zScfj_P`9q&-XV8l;phEGZJo-UmU_Wvm*Whv@9eBo57x++Qv-y?@<lLe3{ntIvyC)J>@)*$EP>DXOU2jsS66hE2QvP0)VM$?HxlJf2_!^&B$ck)g;zR6aSvAw=9CN!}T6qB9}47ew72fY$ihTL;2)F-<|cy_2M%g9q+}1GQtzJE1&^*_nqe%#?@eXS<I05-IW0!v^TvgW0rHx^-;db#LYcEn23{Wi|>AeW>K>zqo8v!`3MvX%DJ-PrC%J5^Q%Qbex`lA=FFgRCgL#)`;2!eJMb~`SHEq8BFbG(TG-``mE6c$V$x)&speuHFb=k%t4Z0IHRJTs|j%t&P&uL&8Sr5k_Fb;g0RSdA|DS*;mFBT@ZqG6@kNO!f?R}$<8frCqP~ft4U8d?av-Jcg@BXQqv#?h=s-dnaD<)K8)p#DGb~(o>?|11aT<W6u6nP;BU-%PH#t63*d9tleyl6Jit^C8&9SmCh7(TLc#4eUzhZdlvYCWrP-L8h7?1$K;!!$wnYR4nt3sd-#O{M-GZ_Z90=Q`oag-|N-O_#rD_k(mcz+yQ8IF0+0+{WXTrypoyK=66Y^wgp_CpuOx)p136$Z4%mCKi$NTPdhgrw&FZb-NNH(;B7xd%ZiOv5yo+P1{9sSVK4;t$MAfx$U;m)KBnziji?exMz@c#Rx3u9Claft^F5Q!Gt;zNk*EixEe8d}F(r>0iQbsR_I0@0I{=KoNHMQ}%}5r175!#&blM#Y|g8eEM#@GwKPHBcAJ;K}q8QhY{EADbJ+QdAb?3Z^iJu4!2E86T;s;N3AA1Z=CV1){_ZZgn_xmo^F}cI{^xYAE&XU%JIBgZsE>yx?pVYI2KEsI2ZN}TYD2M1rtLVOGR3?52S~%q(uG)%5dGDx6DeMNPD6oI(zT*Uk%#KhTfT&{&~==Zt$mU&vN-S83d;5!X&#;7)r=b0M2V04v&RCZ4>wrIt#93D8r>^i-t^oJ{>h|gmvq37?WePBTG#`A!!iVVN8!yc9wZS-YaWQbxmpGgM!<OeRh$N(HWTe(%vO$Z}ZNE9Y0clLnkR+6<n9}eF_4*dMMpJ;Nu<1DBJ%sA~6e5bmP!*%Kr`g!1${LzYg`SYTaiQ+F9r<pBsd=g<1Js7@Vg-OLi=jg5B|8WM$O6s2E@b+U&O2+I|6)87Ch7xCNM7BCEKaDUUkijilrqvvD1@j0C@;k~6CDKP<_ws^mQpnnuZ5iE&CXRU@_z*$;{0gopLFN2y!juKUwFXYf)b{ZS+OGV8C*F47gnf^BoPN+t}a7A8sdIdU^3qjL1e<-30;gbknhI=f4<h~|SpJ_|hL0a7<>MR~?#YXs(VDcXj$7S=i`C3Jk>D+74ak>8D~kWjd%RklF#0<*&O9Tg;<G;XTK#3N`<eQ|_>U2L>Zb?tm?P<yb5m(E)8bezT|K+*J`rbG}Aj#9M1Y$igxQ`o@fIP1<5aBMqt{!=qoNC&JoTo-d&XCFR`0kvk_MMYLR)w&spAIZ0wn%uzbf5nS$1LcL8+)5&v_mzNSMwyER*HGV2>cg4SPH4)x?&r(2$TdwiZw={P)Ol^@&Xhc1utZga>XVn)AV^LYjb+)ri9bQG{ak7=d)0^a17A&&5N-$Jy>nAWP2`yM9c!jG553usQ_@qVxO+pXEsWYIO&_d2;p7`Qk)i=kbn>RIki`~M^^JX4ifH<p>W+eUp$$UyPOPe_gOkGmCu=~A%=BmxoTW&35xg&rD6t@TXpd^hv0UOE=M3t$tyewa>Y-$1mRB$uJLJ3?!bx91h{sLAH;IZGhmVp?KO_!2lCHaD00pruj>rSJ8AgKE{}JDu1wBGvbMvN$cHulv_I~=5*rtRh*4U2DgI=Kv;#Mp@>rV7F51ABKME`9=e1cY2ry}9JHfV>B|0g)U?wdgGbQBG;LW(4(h!n`9#KeYWWNYk)_kZ+;?19n|lKw&^$|5GU+|E!Pe)8FJCWy2Iqf*dPWy?ja1;m7_k7-K&-jlpG1@#w3()#=`Rt~s<qS<CzF8jN`4Hf5a;<VeMkHRTJE-QjnPgEx)VgnL0yXBctv)!5kJKgwZ#H(bZT&rmrq?uNifQrW>%1CYFcWSI?o{b(Nn1>)7US=NF+AlTqXKS|YG+;`#qyDWBggEulh3>8Kc8zoIO6Tb#)l<5FMpH6OM#CmWks3)cwM<L<)f2EXqiR}g0}5ro&Q!Ba8`C{5{j3rKI*_UtjJ4{la>#WN890Tw4k<GE;nwvCdUpc;g3YU44wSTqfhF^R$T-W|{xt+R6~n|e36U6+PuCIoF9&vP@B;JUqo9~hG<#bpmj}xk-`q!0@pj|6>Lb<?O;a~(k$g^2*Yn~TWYG?>e_XKyT_bf_F_Pv`D_3X*=Q?Xt+~piMOo%>=msCZJNBqQRi7s;Go$4rm-w(4^Ea76)SlP*z9mPKkl&YY#F$c!@!3_LE4nct_5yk;X^z~VP_*M<ixgpoDWj+M=+<N5H&R$)E8|Y@9HUA>DQk<!8SwTV!h98RWJ-Q~&`cXR5lJSv1@Xnd<ckEyX8j1Qq5-WAhrIscRH1sDAoOK8k?{d;fPWTtcr2ra6QZ?`hE_u7#Ih-25^d=eQ&#!HH0xZRF{@e6Z;XpV&lu5$!zfcndX0O6DgFmxxa0*`iYThC%`Lk}P1jpn&(3Koylf4ZuW>#t(e-<03vk&>m9-Q2JBV1b05b_j*^I6pb9_C)z#yYZV#ONUCPm7_$I|<{>=Z*iBjqwUp$U;p_r^aZCUUi#c*e5QC-699iq=X>jknmn*ULeWN#if9tsv18q$4@dlwJ}dwJ}v6g($OSRWd-6;PCImpcrI^>84B^|I$|up%Ra(1wk(0YWtjqNaQM{0n{iYOGtGcZ!fw9))N{uAhE`M6l~ZN;P1)$%2i&j%c~hox=F-GVRO<S)%^pZdiwe7Zx(s?b+lm<dQ7>+VjXL|@S-d1XR7#6`O-Yv3dAHrYgxYK3(2mc(v})Adr)Lr8vO>=!(=i#2ixtpZ)t-ILI5AWfy7%*i17x!XLN9Gv)z~6TjYzXGjoMZ|7Q}p@F`3GX`3K74a22<x7$O32TuOk|qb^YljbQ^M%j<X#ko1a4#<j2|1xQk(l7|>d{<+$9M$=D6j9zr&&Eak_;aM>^{=_;TPOZ6nc3nbZw8Wy4yG~u3(eThEuuJE)?PJS+xB;d8ErDBRyPsi!JmH;EJ&Pvl)gMvm1Ovj~;7AZd39u@E7@0dKH0T`To4IF7mPom83pPGl81)n!x;nF9Po}pAc^0$;iHGk~aIEApw7qy~eV9o2M7&B7V~j|&hi~xD4yYwzwxC!5+v6Qi?L$YWmmt+Fl^!Rm0x|L2j@Ej&Q;Dvk$X3O$$cTJPX)+|tqnb{X>uQ6FRV6XKDlh2x--=+F55$n@#?ZtCXoN{$74FGH>(m<$P-Mn70B7!8VA;5Z8M{YQbPpU!pzoxK@>bw;Ej37B${cj4{o0rh*pb6}yGgZ!$5~Mbn#Yj@;3a$?#|Z?1S{Q=n>88rRd%jqsl_0TAu{vou<Xhk{ZkN&g35?M(gjMI`(05y5WXMAFQ;h;7#hiCNdcl{0prfR#u&RB@L`4DINUtNLEI7EBR8y=bmF$awltx`chCgjv-UG{4v2#Jg%-u2dRG>*Pa|j>=m!Zve=p|R2g6Cs+EpentP$@<zFp{B%6Yv@V9^i_V1;~zZVJj1ejvj7?Pg7n&|IwK$N#yZ?ouEB<OlUR#FMoUKxtFc%)yH6_n*w)(^2ndVmV65EM#)mgj@CcHcD2I(#3R_cz8e9$M{$B<O^y{v4VRIiLkpj5&b2go60&_<!1PFSvwrs`V4m2D$b+lF8D2>&6EMcgM(5)6MLlXoI~Q(8gOtZPK)@)6mvz5shRINDQUJHJ6rrY#Gi^{e-0YS>>f2`2fF2unB^;>JXg5NGej;wl<;Xg{W|O2t<2znFMzIh|;;DhRHQFSYAUt9d3~V83BPb1>v(F3h_=os}bc|!QPr<B4Khp18>B?7#TE&3uD|~kms=oix2c%ToF2fl;{`U5$Gcg&wu#a1eupxQ+CCJ&YI&5GP;cav-x6n4d;hXweYsLSQ)j^|NnN;3ej6cryhY1LkxqN+CMz)sSa9X|b7zh+Ug}UMUMPQ9`@~#O03NhVf_vVESv&@XG=S|e!eL6Ocetp{?B2%Lt04ic)5dzkqV-PTaOtC-eHS5+t11EZgO+$Zn>q&!Tj-4h$2IjlNzi6OLBTi*_u&igJc?gy8#!-PKLfa}5K5!`&4;qabZ<zl8NbuizykKJyUUA(E(vd1BHeSh0qn|UaolN1azNCN#fS!}YFR13B^1#5GLt489-yscGMd#M;0*2rM!xwx*oJs?D8nR<@3#bZCX}Z&mS}IpTKoqq>IxQ{v)FWl&XM$lJG!vp_cb^p@V@4X|y;Z8AKslv3uVG1*_@Gm`FMPnv8cU?sOOvzeoG4KFb@Purdb5D;G>4e3pho?aRy~T~6AnM>!p8O}IViON4IyEPTEf+%vq_JU24rc#)pz>-e)BF?HWUG|g`h%7Ix#)<wbHS2OX!{78Vzo;V?Rq$pFi(crSH*1*I}14h$3}A$I)0!k0bcbcTWA3yqL68=HFXGIT5Ivd*4{5F2@jq;xg>FUL-+$u;#+XkVU<xqL&#hLYAIlgwHZBKHMQL#{S>lXx-ncB+(ZxDH5%(X;=V+w8xnGsk$t9(zPDqf#uzptu-k)T=p7?)Kd9iGuLO>(i|)XG=yYsDs<a&Q5AbyMw;rng}_*_ERcApiybj)2H3cVc(i0%N4%k=U$l7sszXtM#oS?7g&F%|<uu%yzKGnk=3%&9Aacw=kVQIPcqs)70*_#2TbXpYh90mzam~7jNbM+NjYWH`IEjGxD%@5FWFbWrq^dxW^T5lNGNU97uEn97t}BEePJ?eaSq64ImT+rK(}vGiyA;ucn~Dkl3mQ?$W75i(Ysc!@r6zX#;uR?2V|<L)jf!SW*C880BLe78&_mUgKR8<Sq_<<*6FY#?<$?;GykWNQc7%89zpo(YSuh3(%Se#~Wr4PpGGv4{C?YIFHqpjL9xH0N-uE~!M8Qg|*ooLY|GkSYQP2Yoi5oWkw88F!k>7=8qe*7@q7O3giCz@ocb-5XZYOC5oU-t6s&}}`-IJ{R3dFaJmILW<3eB02qkQ>1B@?b$khnF}Yp7Fmd`SW`t0>XX#2CZ89<)QOYKv$JtQf{>ezFXlO>`|cNmr>+WS^+>8k3LQ+ye_h0zt}EO<{V7I`}45_Jf@GG6I9ij84b5-&ZdE=u6Sqv-_XqdZu}NM#eSpQggSJGMHOeY?(0`F%eH1llKfxC5#Cc%bESWK?SU+b16|bW&)G<vr7IL0h197A(7NNlD*#ojWV*nBm4s}lunYZhX4#%#B^(qAxNIuX<{(C{KFFT6tfexy4fxJ!HgYyVIT>t4YLPZc;C5P4es)3U$|JQ=FPv6VGmdAjs9tB<`MY-M*Uqx)~2$EQb0sATudY%gA*ciM!f?)%avL22SSgV%eW@U&EQfF^5I9!Ls9)0PdW{cz2K|65$uqyaHjzwnA+W2!vwb5zA`0dq!U{KThJHs)#f`42xfxXHfQEh2S`FOm544xM|hy=L|N2eo8mgv(yk1OvR$}6iBD^>|1D#J5Fmb0<nc$OkXP=B)^cG9%0dXe>6jB`IBjr}AlxIW8~rf<1|U3p<8(9FZm~vTNl;XmDK*#LpGgpWV+{Bf<?pIc1`7fF*QGmWyoUCs2JV{9p9&-}@>>Auzcrq2&R0vCW_#g$AjX8c+dtV|^9J%6Ws2fr?LVSLd5eiHyi7jG+5j#cV>6}Q_TKGoW~uH%R=WPRZwMdaaJSy&sNuAf@H#?Dz`r^qU#P5>lMJ=|DJhG7Kf9sy)@|SrRko4_z-qr%BL9wy@!*xe;{_h_du_(@b6JSuo7gxq(kNsDi4{#%x>{J5<f2PwR4(lhP~NEE*co{DY6!~Yw1Ht8SN@iq$e6MMCuPaT-zc$a!|m~@F)1`2U6DkgHpM`QLiWv}ZtmQ{rNUB7h@7M>QCGh1h%zJ095l;5Sc``^y{q%FdcSn{!p#gggNd<_#19x)6ilCvcT^O`quDJf9%U94)kj1H{hDv_<3B0fRJswlFi?QF!Pd#1TW6rN#z{k(w&n5Je>M#d2_Hx_E%3Do9Z{^|L}|22(Zvr!I(41d79dsfqeVQE+dy{SHB3ahWG30nc_QK1Xg|B6vriMT30~R>*BbIH(ie%sN`+PPqnp@OY0;$_I69AF1Skb^37mLhqHjdTYtHAzkALW5;!>|5ji1W!RsdnCYD;ymPk@`|%TQ1UV5~8V`Z8kM{8P-z7^mu48u5I3n+I7%h!@!8cnPCD;&Jq2lP1{j$kz#pYS@N`6WRn(S{69l4m-c7mmPLWIrqz=d{~H~mp%2EbOpw0#}QGHkdChC`Xd2kz{y8a(PU{C-&{96)&)Xj3<iM;Nk*V&(;&xfH;&l$Il(fWGh*ckHrL1q>9`t*Xmr3+^M(~^6XR+wnE5J6U_`C}19EcT&c{|WilhzYHQl(z^h*N&AKk6Ok>@23-CYKPf-IKbB*vU@Js&La@#8%?ZG&V(Gz%54Ey^2!$f4O6A*Ni&2#D3C4$919BjWE=5jH_XU;3u5p1xh;U>=LlrJsyMSr2*jAj;B41}`BJ@w&E7NLcRj>vR-}>4xNT;5;2NBT{&D`gq^GbRmy8U^dGYARJpQ<Vt-G>8eE^n~NrSv}uwujFQ_r((^sj;iU`ZNvKi<kPq<j5^b~aJWvvbQSWXvSsC}BNd|OKXCH!sGQC;IL-O1X#ef1aZlCmjkLJMYxh)vyt*c@m3d_hp+=KE>1US%aRTEj5Y%r*(z(Ry15IqoDPstvur$y;p#Tlc;lxDOElb^RYg0$XKWoW7Qz@ib&=uCl@`6q$t;&WR%Ka4a;*F0Nd5VoXRCyk3Jfn<XvuM%4l98U1dBhI@WiEcmH&B2gDY@W*@{I%Vmb~QMYODcU*QbLTsj7s5>nRb-BH9%tFVkZ2MLvPU74;7tMCMh^Gg<MqHzBRVT{s##-NF*LuEJ$Vu%EC9+iM85f;3>;CU9mR+a8Y%hxx5=%1r;IXTG>dISF7>K<>yRRHc}<gIgmg@e3LUWdEjgIq|-p=M@cW8Ow&2RZ2O9Dq{q@@ZnZoF!C)9xHdL35WsF5nPHYzf%RnMnXRU?e1aaEJmfvao61Tp+xtJ|LEI~1sHxPGE?y{W@O3fyXNI(b#dlEiaQo|8}DICgeU7$J=_C;aAOCKpCTfr=H1$9THLvgZ`;Q`DKPI@~(?Fin}%tpkxHNk27tw~uQ-}NG<z?ZN!m*G++kI{ty`}D@XHF)5f6wC``OBD(OGYZe%)+(%qko0yM)3jag7xm=ya>3LmM8+iC%99r<%{`W=&%DDA1p_8<nEPPQge7!!rU`B<$pIZiw5`NH*6-h=iEw%o3R6e<-XZ)9nBN0sb1tAmPi5uPhjamTx?0Qh!bF8;sY8$YLvM-q*4SgcmC9(nKnz&hHYgS=l@~UCkp=Y)W5uTF{4WeZ9yCtj{rAsp3QP0d^j;4CMUyM;_3EZe{-t1b8rw;U;p_)DVOZ=685VWe_}zcj?s|w+xranqqZxvS1kIgltJbjiAQWez5}1X;_9(j!J*CNHIgo6RJu;s+CFFJY*6_>{)t)kHg6dWFzRx6tncD|f3=(_r!IDgUJbFk)b&|L9re9+yanuU}$Oy+xKYkTZM^r%ykj7AOrhy_3USU1L$6)2A*PZBgc;RYuF_7FJM4B9pgN6u;DXYZQIriC(+9-5+O<S&WG2lyk#wLK>W`&Xg>BRyGua$E9^*>}3e<Xze=Ytcp8#}q)eI&-n3Yja5;q)~|z$X-G0kZ|E=xP-vJ(qndF};@Ir$3cpKCY}s#aAs*nPGb`LkVMS6`Nk)`!F=ctIn`c@dneQJ?+CVInd{6@@9O`=${}kqC1|LbJ*LB%ZtGb;sfK0gQ)%8H9`9#EMyDc3*Zcp@Tn_q1P@Q=9so7rFxwdjsNzkT+Jsck!ASSL9XQtz1DAhek0o$uW26cWiKlvPgC*PowV^<CTR47W#}oZhX_Aa82R<FXz9{7JS$4K&4IgR9Ox}KCj2@=Foq;6V4y9~^P)d#21ORgS2G_)BEfaPY&_6pk<P;u$x7n<<OKBN`IUU||KYLfU=xc${a=>`mVrG}>Cjes-r)ZB_&1(rEK&D+_^hH!lcshh5VFDHeuT@Ah62gBVJN~h?-o|BG4*QDwCWk30bs`btD5Afl7LMIMZcIWw#i(ef*d`q!#_C6<_F|4VuoKf;aC(!J>1X}q$qJOWoXCE<x>|)tnGi5yrb?68h1}PYPcwNjm8hZNWEj_3zc8u-a^I$d8_VOdf}e~*%Z3n(IYxLeY4SMPDph6StvLZarXhopadYI1x<Q!>ps``?PBid)^&aWu8RNeTK+a19MN7%+5&CdBLwfrDC;0E$Au^*XgE8a}YVfPE6hhF$VCpQVfmjS57;>E`{$v|^!}Plg#bRAs785%DDzH!Ff4q<L?w+h`OF|k56hc<l$y@0g@--%Noonu%IEA@;$obvPZ1vD&i-o*DJ+e71NYqN)q>;gTjd@%=Rq*Yeh{6mOXvjz=(0gnQbSVgTTcLjlEF}nG@_u{^1$&gT;#5NH0=hGD7%oVuM(g)yjd!lA?*op^o=TDywHX&z9~Pm#nK~SPbIu==Dd0H2$;)~Pm;?!u8|Q&>2bmJU%Y@UwWO10+d(2=kiNK8^=eXS^rcB9EMD%5`Y};tGF0s5EBa?PmVGK|UKt1+q;%5n>-yS~x_F1j3(a-?C3_mcn-7PD0?4cS>=cgy`iQ34W6g3Q8d&Ff<B5jffmR}EZUA5^jz`_7E!Olu-coi(X^C?(2S2@ikAz6>w6sA6#ImEl^Gjkcb-SXfJ`&i~+?Y|Qc({XOusLXw^h<2XrI|l7dr^FNi3yb!d;24M_-D)^#jkam|{lx&7bmsW|XimFFDS&7v?_ehd{MD)OlUwFV-|9s$&!Yyd@EjH_s9BA;;lNsoO`7|Goy+r;)$5Uc?I_;p;GwtWY}}_qoEKmZm6RAdglyYVhzR7`5-gYPt{X+SEy?&XxGk}MeA@|26WTxnR@>s|IGvF+(Pz<1xSqa9e(KyXs=v#zK|werTrNSrS#YK2s*AW*@<Fb7F6O5T>{yH#_44Ps5UKrV<o$EMF3(1gH^GFgxH~6CgEbWo_4iod#&@v`L^M()zDr|S>`!}7m#tk1qsBUpYO#o6ygeX{U~DCGQ?rnZSb8#7!EaLwQJWKLGFa;NqsOZ@Ce{$<YD<$pb@$|RBePUF9IK3NO26A%)c-aEW|>1ZGgpj@<k;7SDBBfxeVeK|3dV<t%H<jfoVh~Rv=JA8$Ml<cCBG|P1wp#QVrW?lB#n8`9v-qMvktkk({5QCMyE7S`cNxTdmzMk?uALWcB<9vN$C<V<ENz2mE+}y4AQD^9xRH7KG~~U;>GC_Y9;l{i8pyJ6%Y1+yRvhwpqUzRt~!z<ZY;@*LiyjNV$9avOW#OV722C@3E34%ZNRcA{R};~){^Z&=)BPegCcZja*4QsL>B^HpZ+ef=yS%Z6sIKu1PWKV)CJM^xU6<*79p79LvOlSUA{w#DKNEcSg>pSqT4?3XYnFMmr=3e<x6?r9!B6j$%1AJ_)}SeFtG#>mN8>PV6Dq6!fyDIN>wUa%dTuitLF^mn`@Dd^i*xZDD|pt+NoSwwsbMIlo-^h=gg-kqGD7_{m=CJhW%O!WV4kZhpQf=h@4;wRUDlK$Q*xSFbqCfJ>lS`6PfU05e8mfJ+2Wl^Mji4jHYQH+hRjDRu>!@z$+CihuqTnr{|ROD750*?&K0Bq+{4K9#kB%laD5t0}gESP=*8~Zqz`uelM%%7pdrCQ<4*nmXEH@zA-Lj7u>Ilb-wiD;!HQL8_&3+O}4mJmNOemTqF7$agD@qhTuw&0@s)jaP@sekP4QCC1&fDS6n6pajtn8r$LT)-22sU@;oMiI@?pYpT%W5pl~nyqsAlsl2{Y}OSuV70lb`Q4-|JCoDfqf0z>8m0BSUF4IZ{j_RM~3VVdqg@PS#7<GzwqQfQkfBknG`TFk@}*eih`Kc=N@F|~w{UUq@>K3WKWm~;Y(&_XH0UHb>ByhZOGD;Kw5-N6Psan%4%4N6d)rv*$=z#&!?KPyPzH7ahQz=SP!k3(bLJ=`OTH!<}{HYPzW4*@#!cXkUg+1B1`zsdKGh3CB=AZb4@=K=}jN{a*){nKyGxV>Zx=~?u1j$f8w;VaANKJ5sgI56PNKh+;jdsHIu0tBgx`zh17kHbcMJ~4N2QYKQ65A3G>Y!P3DtgUv2ZSmibMv(l3CNz7Dyjs3CuQ__3DD{vr58`b{T$-{Ih<&m!-2GG6@4P)1e|v<2Q2Z1zapVGA%{a8xNoM4<shuH4YbuRu`t*0dA_;xBr&ePC-h%d1*DR4DbFc0c7@&>1c+;GkI;A*Yb)NGRlgEhk90K|_6?Ji1z<F%iZ&s=YAdh$WP!w)pf9&LMB;i`^HUrUA;43`VgvPqqC*EC_XY{8DL|Jx(V!_59aY?8S`XsRa#1ZC01Dg?=Dar9IBs6k>FS(;-&55J1D>M^s44rcgF|UaAc$gT-F9?QLHF!gQAV(*L60cn3C9!-y?k+kW*<E5}X2Bt_X1-(saP_<jNA?nxtWVgsoDoH15K$`0m>AdN6YNlMFxhBqHx{E~XRd;oKq|ORn6*X493ftP(*^SemFU1R`r$AK8>b1lQF!-e1Rmh-lHO8~B<&O>JMV7vA1HMRzMK6)I;qYk932&{D$DT=fs%oRght}kSA&-tT}D)GVZ9Tz{TXPTvKtT!JWVH&g+Qk-U~`%3zu5~k+{g*hNL1pPM<^#N_8U5lZUw=Bs4sg$(y+oL;{LvHZ=)cI$p7hEebqIVl=bxkIydlfp~yyV6+lY(eBU@M8wU2X<v}++usgl8XR9J=-a*DX+%R7*rlgeuA<86SVwuzWgNGEz<DXwwAUgQPIy$trs6(O)c1>Pw{q%QH>l%{@8c60$&?5iJ+519}?|nZUL`em{%ed#Kw2XZd+a6v(CyqwP728L1FoVu%TM~znSWO5Rh7}^ZIvx?5|FQh4rcKm0IR&n}xKx%_Q+F?aZcvh>T_X&QMp7;e&fHH74biX`<geeahUxZSh6r=vuX0?E?|Q??8p(g1oMk29HTq|+){UQ1L&EQ=MEki%zBfV@C~{wo*rvtELMHZzqlfe5hU47wqB((5dG{KLft7L*b*kg7g$shVywk_z<z-QaZf#Q>`LIHFQ8ME6;1m$`p@)B=A(YQpLSsh&!8=H!RwNBV7CmM5@v_C4y2GA>0p!fpd>;u0_v}|3^*dKN3W?6S*c&W>ol=)j?LrmfCBTTbW+u8kB9v8y57^SO^al|BDAP(aKPVo8_Zn1sTkONEoO)n~-6%ZFfQY=&{tpUyEZAV;g<9xa)IbL+zTTmHMDe?H?$krtCex1))-IJP%MUqMai2iLy;)F_O#W~b_hrzI+ftBcydU!quD2`(GS#$@d&;Y1-g{0Q@28pjKYp*9#==_DT{JU&r{?S4B0FK@J>=9vQ{kZ6on4$0zZ<YHZ0ISjy}%riv&Cy&uPfSXRDJ2p0Yir1$T!*(J?wk5t8HKl0C>;18CAJua9X{Et_i#c0O{ZV22ofa{T>dn7qTRl?AbdDa<O`(^nJ}{xV|i{#(_45q?e^(%Jn@2{Z$4Ht^j%Pri3+W72iwm2~9A^Q!U~zhG6su^)xKk7QP8g92%iHJhkqx7gkNNT1EuJ(WT3M#0n@p+sjrkDbc)xv~#r}WrIr#hQ^Q&?r=SST2rA@orvRs0JE3Jz^D(T?Shuf1Tk3zRtMbdwoOi9iBGEn=K*8KF-7ir0(TF#vsb&XU?)NT-qfFNBFKIGg^o?lcGLYz{xAce5ZZW9Lfb?xGv<(<)}Tx1_gp9V<2f~yO2Ruh5@rL$5LLI0x{v=P;|0PSntxv9y~UWr_ex}j;FEM9neJ_O&wkA1CL&6-;xI?iX#;%7>^)BcC^C4vNw*PcYRQbtW&_IH8tdh3=d#J@Go>e}V!SeFOQWt%v9dV|zB)w5(rDBTuO#|BHd1an#BcE=Y7K>#x!ef9bikZw;MRs{|KZ0z%a_AeFLR<3@C;XCw`$U6OW+{Fd-*Yg0>^sai7;*!la2Vt{0Lyr1Sgq@Z{7A2(l+;)0c78OCyD%CCI7lufJ&nD6)cI;%aW*lrTq=9wFcuVy@>WOd=aa+hAWAfPq*KYV&d<)`H>Bv>F{!_noeZ<oCb^FlzH@PC@)sc(^HX@_psB54>NUE3BIZs6WPFE&VEiy^!)7)k#CW}WWiYIy)+r^_+r`VD?5j8lV`9teu9C88Eb(?(UZu<4=m8wr41v1I$#iH39HyExYw|S!WI$j^g7%pvf1kB@tTZLT%{yh9I+nBowWxa=loetdrLIGSj@CH$BEr?guMYHW~pGNrY*;b1gMbz98Jt16hXew^KuM!M%WHHt}l^zKH3K)t6=?oVRN`W4H3tc9jlb8re+o2biZg5PUYp~|BgmVo_WX}(K;%2{$xO$D*;{MNoXFLVhH8lNVjiP$eN~!r4N0<rak9?@%T~n+s60knbwg6l+04Y!~e@?^?TaVjc_F1oQge&5V$9OkDQu0pph?M5P(8;G`run2ZaO6&6^$qga{rzb#G*37E8LkyOSi~$NjXskjUURvdrPL#=53azefvRDwrQGvO-6KO~|6t(z)MpGvaX)ZD5d9rdX%CsFu%p3H3-ERl*0Xlc=HHlyZ{@wr6!?tH)R{XysHA<WG;Ait<Ql-6YQk*@oNUENWzIuhWpuQgq-<4A;<%(T&8^k7_BMuO7=A@W&n-F)7>g$428e$fnPtZwFW-0e{mJ7i@}0H#kTNi698p`<)kPT~W@LhIsOi%CBp!xP4U<S+fMMS&SRRWCf&%DWN)C{gE1o4sl^z=}Yam5*c{4{bb_go=u0l1I-p@6=YXUNa(Ii>ZGhEXd$p7cO(~*)?~(=%Fre}3P&7Q!Ye1;_^h*DrJ^A6CTb8)?rwZ4n{nC<+#JMWjix@J^#H(gP2N+eW#4X=P!+|Liw}_D6<i~fV!9`dC4HZZKvf1t%@KsykqVHyk$beXGZ&NZ)GB<<`IKvrI#%V06mw*N_t!U_xW;yceWD(Et;sK>iNwB#PPl-VThI%x{;#1pSVg$`3w$v!gsW&LG1i|)gO&$hBc&}N*u<FwZZPrWc4drX7_;p%G#X=<IB+?3_`35^M`=AGz!vf>;l>d6PVwD8Rg4=&xpzFc%dRhX?}za)kzeK9Ma(-&z`>$O5ZJB*<zLn+eT@oLuzZHPKCI!*E?#wVO{C}to~G5Y7&PDwwm_u(T?~j2c9;VSvut2(ji9QZJP%k+p=78(WJ?n{@KA6XMb$7(bVGFB@P+_HPOKwbd`?`4?(P<ptC=xGAlrYr$1A#$AOtvMET4cNBYI?iJG*6Z%@J<K2#90<cDaCZeHAE_T$u-oG7PXQ0hJXG#ir}Yl?9&tq?KaT{%&4FqBK@%t}#;JRUzL;rv(%DGUg*r%I)3C8L~Nm+I(py-RWk;Kn355{Xk#E;D@OC)b*InM&$mlej-E;@P)OdJ402^vbw)UWGH!XTB+#`*!Z&aMQ7qA@sno96p9RvO0OIsa#$MD@NE5m8yP-xW&APly;0I~w@fs7EblW@c}0fZ7P7LD;jC<`A&8oMCv^reib#hjs||EURruAlUP*rlg}-`f?A2+H1HOPDpr;H=b}Fd@$I(lMBo2NCx>M?OaA-8Wb$N+G$_J5wiQ_EB9e!m}MWI5H12EXI_w%h71Kn_uh1ZL9CcrgXNP|%i0b=EsZkVK<sGQ~FodZJCxdkSXd8TpRn38a~mMWe87QWcqh~-1g_mruTcl;i;O2U#D$V@~LU?N#fGAwQSI(3-j^G_&ZQoi6W0_}C7&GJiw^lFIu*B1=)fqzh-M6<4#Z@a1S&lg;1w8`lOyQ9)r(98(4Ibm$?4=7lVD8w}Mk;_Wh|A5(X{a!H@IqN&0ys3LZ7b^AbifB~BIX?_<P<OPf0p=KVrvL=`lZ1A1HyzA?A-|V7Uu$=hL%L&|7eaeE-*3UJ#hm;&bus=4fH=JgnXp|Zt><b9cj%ez8bV;5p2Z}=3G;C%B821KTk6vK9YS6DhUjC-gA)nhhFMp?u`9OEbTu$Ve4GrmZ^R@}gvLtmm~$MKQ?;UoL;n2r?L3aHkFgrt4Ekr@DxO6MZ2LU<-Zj$S2<*+CbA|=Z=Z|Cjc9+Pt+@ee205JeCW)A|<dGf}=fl50!onE+HF(|&JUD|QJZPXn}nU&4=+gLN8v??Tu3E68d(2J<6GgUyfap!FJa9f8SlCHBo5ngcdjFJ{DI=Rwr4U_=Y&rIZFRG(y|P}KS9n<r=YAAszFB707{cqGeGG*m7(&@Af^V*gADOSTTeNeOG-M3qd^X=-kd+Cnb(-Wk?5ilNrai?))gi>zgcP_Ts(*J}H4c&Wi?RZ91{z5k3OAX_GvMS~O;$wQ@c2D_t1X>c?_MTHqmR7T11bTE&O&CeXJ`UQ)Y{2wo*1Q%Ixu<xAVoM3nK(^LS0EyfXiSnLI3HPD>=RE_VjnRY*~kQG>b7j+5=53q<6+#qz2G$Q=9oNRp@+uu@?f3aJpsgboTU@sbz175Rt_kyEAFM>`pEpT6oa4IDtY`yz!av|UrXtzAXq7_gDAE`tr{*7bMu>%w{a(ofq#odwu4d4^Ryf`=3+Y1@%8>J&kVCOWaK_Eh@k9>~YG^sO2^nm0aO-NpVfWB)+=GtBBh563Vf5UmwOyD~aZZ0yI9HRF#H!M1A6vfT4$*?&n&1xTSNAsdHmS|AvK5PNCKl6))!R7qV=EvO9wiJebt)@_~c<5_USB6QCtXees#lyVsrYNG#R`r+ih$nXqnC#bYQ#<$cHoPQ+1svFXP{o;k0}uaGw<X5Rgm>1ADbF)phEO)@oAp=PWvBpx>Pn6f`_^|Y_HAx}9V@f&?QSyiXtgC&%!U<#a~0C!nGQLGND89;I|Dx_SjZh;5i%hX{>pw&l-MvBi1b@cJPD4<?`=RkqUX+UeI+5nk(n_HiOgNYEzE}&uX25&f?^su1VE;owNDpAP`JFl-phCm&brpX0mlDz`%;=LezIe1cKZo`zu46F)OwaUT8Gx+>a0Sor>xtwbyF;j-@+}#&i-M?$x(lRq9{(Qwlz}eKeiNtY71p<3i%EYy1tV6PPtHRtfv?fbxlUOECk0i^GhokX>x>iBzf<!85X#6RUq9fc-r%$Rqy+@ZZf(XlaY+rr|5QN_$ZIH4>Pbt->p-`QHk7mC)OE8d&K(K*j~R89pg9!lc=$>=&T?;B}iVWl#zm%?xv)9XIxTfj7^YXC`<B>A<$txHhjGCj)oM=#@@H`%qt!hTkh0QAnd;j6qXQ&tf~+;?02cs5-madnso`;)@xf~*fdBgoH|^N7>+lDfJEneknjAOHlcqC6T>L;qn4AC_C}hK29QFD?u4#*4K>N|Pqo$dy(LH5BfpdU1$*1Kw6`=?U6TEwEo3qi=8!LCgB(nNscoS~gA(s`#r2m$s|FXCL4CrQd#Yg+o#K+v`e&2TOFBcL_-GMEZ}7UnGe-}F+ljxvnG2hrL?J70BT0E3y7g1A?>-JViPeQYTJZVl`9|Z&PjyqW*0q_)xFR}_H;LEmx@#RZy~%NG62o&Ii6&YbXM$@dhD*Y{Zz?@0nk;jBE6FYmgowZ#hB`U}rM~j(MK8+@RI-;~TZa#N37)1e;NwV4c`5FuV~-!Ho?HUDiWw(gHFPh|3A-0ZU>&hGI-5o4@n=C@Uw9T|25Lr;T(~8w1l?V5GKkhE#xEJ<oScM>x1HUB9<f?ea3{G}<?ho}-+&U3A9r-OGWyV1QPnxEVqcQaHiy!XJR6eek$W-bj0rLc7^k1`7$BFKhW+zi!7?k&MIh7CvNXoPo9yCj*bQ^wvM!Z|v@DCPDqe%Fr`V#r0Ye0l+lMu{J|<n1n)$jK=3eQx@nahB62#E}dHCLg1qE)R5)M^+&?a3$%gU`%sL*tM@@ua=t^GrYy?l9cYr{DD=`v|XGL0yR?xF<(M14~)>csRxNf`p>M;?hx-Bao!JDG)3_Awd}!SowMFv-}702)d~8`}~NOD2tMoF7lB$*Bo4$18-<zi!vxI323j^UUw-hNCAxEj0BAlIQ-C;YA=N^~d?!8m{SW;vz&-ITPMU8;1UDtW}c?^Qz;ZCJHCtU{zTtTXwgR`&HAdh4@s~6(=HLuzXPEwFMzTg~pt+Q*}aFJv}Wz$$M*0s$(AsZI-j0o?*$`VJVwnS&YG2FhHkF+E9M|7Y0*_xlF~hoWIMdUYQ3dr~dqR;3q9DQo9Uq>kBH*G*8~i(r)Y&)3!R)=U!PPjCGtT*Hlw0IMg7p1S6%-LICfPi_+W$z*ll;ucsl$wWL=}a-|35{;O`?6Gp8l1)et@Q17sL-R7F2#>}j~t*CFj5zM{tF|%>$fwly&(sjCvbOd?V3DnZS{$G$jrmgIx$zk)>2MAGS>?$jo@rd>mM7|m5?5`ydAO0A{q5^?NL0qsFZH}jEJp%P=(56%}F>dMa4?^H^gR%|GP)C_PcNBsRn1Lle05y!OugwosJ)O0dhCCLKE+A=x8AJ;X9;D_9r@En|!GCl0y)?a^3^o!Qq+n(%e8r(uyyoDB6<-c$0V>{8%4)LEI?nU<s<vT`AJ%wda?i0ZTZk~op_(9N`^;XN#HljXgG;L?_o;(Qx+$C-Uvl*r$tCfuto6WbHBe5tV(Gkkn+cej{1C$t2s_W{7TD|E04>o4g^0g3`$S`H#l4X7xfuF&yNdd{;%Kje(GE$)91{&Ih|;(NaJIZZX0L=sL>JdEb!f5X7^u^hy##T)o-t#Z4i<C}4^JF=p{sXpq%d+b931*iIx>dFKbDIS7b)^A>TwFklgC~e19Wu<a<wgQqZfi5JOuLeI)VgReW2P`?qLNA%N#ItZrWG%5XC>`N`eyAmKrM|E%92Q!`$M1x6guC+|FqduvUJ8?Wk+;ag|tLXf+_YpO<mjuZ01i2BeYk%lKo{++BfvIhRDecl)z1l139-wwfIfW;kM)akBk{hZmR-p>g+_EnRSesyIM;TS76_&FrNW)G_xft|J;`sKdHTmrfGEp``?{I}nh11k~KxhvC~+hV<8}d`{p{d~rp4f#aUMSxny&ZW$|9o-*Tud;eiD>esgSTM=6fUMHVU@>iGleAs#%I0veR<w`!tR6rTr4cX(pAX-k6e+)GWlaZ<8=ZFA^&otq8D~kyJs0Lx6oW`yQ?X@n-sx=?sAxA7VKrY%LU8Y7zKjE8C($))bi+Q0yN4r&J1vG!qN?@$h`G8d1RsHzGZSWz2<V|oDkyUj<NH}Iqc3D~&=M{-;J+*hgyr%H>UBf<@Tb_YRf<rOD1erwSB5S6#JWbygj6^Vyg(+=o50Z7#^ciY3r|##7y^E;c{+GS*p0hq_N2Vw~6|{_ghYFzbAW9mhCghT&6r(AwK|&mFM+dXC1de!9(4kx6gxr`rSOCcKz619FC9pLVWa(14TBLd|j>x)(tiR*GqBA6blI{{9BV(&V#`v-e1%5K3&lw=S&E8r6!^&^YkH**EXnDxWlMcfjgR*<m(C%@&O%;x9<f>S8@*{DgyE2_wP5)oVMFAO*?7hPQ8itTTPpvtv$M^~f^eaOTu!~I4na9VHgp3OQ;ZS<AvEi9z8#eK4lei|8q48_4cn2u5oDfX2iwqhZkI*K)IVdN;+a+qj*&JOtP^j}`qj-kXtL)vbH8zl`*QXorm30xG4(+`JO{V}0Ocb(&0kE=%YL$N9;$6K_yD&U0F@*6dmDYPTZgM!^96w)B;HCF708O^=uy&r(GYWwL@<@ZCw?0-o8xD>1DJojq1_R%ciK-t(jyQ6`*l=24P+#x#<&0kH#}a2rIiHBdYPs-s%)n&`lH-m*a2dN0QBiTwl*YGp24tU%=g9CYsNilzjs5=MS(12xIozFddlObygT}gLj`x7dIPc~A8<=e%s%20j>93X4U#$Gc$kX!z-Sw<}Ndg6e4@55tlzf_)a83$XSj`U%SRfL}tkJT=9@e$e+-hHLg4IVyNegm6y*$MH@Eqp)wf*8cwg?eDHgdyf{BM_mF5_HAhV)tt_-**|XH6UqvA`P<O&nQ;?_Ba!!tOG;4Gc7dqR3RxP?uoQ@W3&dAsfdXWPkXpUcDGp%m;=z6UNek>M9mMXa%(SA20~R#NtJY(RZemfk$`QrjRZ(O=kC}NWdUZmgqsoy7^>Q;1|d^KeXwqp*wumO_M(R>zCN<5sp10Y%mbd%n_Rn9g_DK;|X`l9wYH=0|9dfkO0qeorb(sAyZvDCaTEYO9_~Yd_~qL{ypDX=8UCvxQbq|MW$2<CCE%I02&_29CWZ60y>>1e5OWY%I;)xRQVrPpn14Mt@*e!$C;dIriVOqyv}5ylSDHcubA-|;A&S6K#=z8H6j^0mxm*jfOAs*$c7IjCY#COZR=vX_WW}MB#qDwuz2t}83z*!q8OK8c@k7<1XPw}o88RftD2hZ$+AHQY|neFmm0sACLkBAQG5ah+U8QD$5xUh#U6!TLI^Wy;jf_<tnA)D*i)Jb3}1E(REKFMTBon;7GvXLfSuIB#wJBcKG2;Rnk1k-@Ouvi>^DN(?-jG(xc$QTKGKfHJ6(}@evEsMP7-xz+62x_iMP*?K;Cw0C*BGk06pxDhp>D|C8PvS0b59FvTysg0<pC!RRd|)c-6f-+L$lSGMq`qL+#7T(|DmiOx#(wOd&Azs#>)F-XoC&8d|7gBmH&#DVtJwYoN1F#X`<xCnYkq+8?1lRl35frz`r!uAstNi!8%S3FGqEi|Tk+Aj^Hqx0}MKiehdN@<<9RG~sTcD5Zzy<)*jZ1R@|uzF`?`7QJ74#N^#0gv5&XXOFH<AnS3)g%%@fKf`$k;Sxu9d#ZP2+IIc{*c8@@<QBn?1I9LQfiIZlIa(H&QUV1$<E?V?SCA@p+JyiVa4L=?*dRK15^DDui`HQ-E1K!st))b0Yqia!NV8v@U~9?*F^L92Fwy*mF;r;en<QjYwoF5=?A~1!L-{IzOfH`);Z+}Aw@SN{`)1NK?YG0@ll;)21Ff{zg?+_Qtt?ScHcjjTPUwOzR|^Eo6c!2n6oTOWWYQi1xZ7-%vktX*8u?*KO;t&UR^A+D=w))QLir%UH>7B)B(k$@Wq%x=y=z;URO*qbMJo?<*_6^^INVC=+|+^~ZYAK;g!YNHl_ooX&r-ynnbWigBg$Ab5^oY*p^X@lk^B+3sDeU3#s?7jQjw8NY>|d}m$lGgvQG?(Gp}IEW0i4~jW<$cH9Gv2yuh?Jntpx4ikoH$Th+g*U5{k4K&SMc0#%sZ3HZ_1r<z(clSBnllM2;E9yom2BiaRxx5UomJyAuL7E!n(bAQX$ksMltUA0_s(jfG44qK&>N{wkc_NaP;k$%T?b_!qlpbnqvES1<(>}N-?QK<o(kS&Nb7V~t;98UCa!Dii4IG3%s^0cy(C(qRqHKW;O1ZBYrO|*A=GA-R)*7s#oS)>nK_zYwB2oCMtJ2dy*Wb-xoqmIAy;tEH>h`z!1#faLHH(#G%34E4oo>2}p<HN_FXLyyaIFI!W(IyA#17@H3_^!yn)c=KFMZ)2*qjCd&k1~RZq}@wMOA?(~j#7ZYG5RO?o#~&o#m*YfOFfZ2dVRb6{c|u6Y0~x)#@ECTPI740Ox&%VAX!FU{oV+K>c6@?qbe+Jvz^arzj>t70`%({&S;8elf+e_fn8&2H5&eEEH*B+gIn6!@~Y}abBh|CCd_#1R*YKPd9)(M+F<}FEeZgNm>I<99c3TQcGq0_Ra4e;e)0PHizDm-t#eH@4Zy&G&B2UVyhHA?{EqXg0+Nf7kalQccjOa`tTSfrLy)!O*guu}zNQQ0V(ft+49$tC)vGi*nnZ7oqb06$3d1s%x2@^Cp`}nlRiBWx$m4@n6z63UL8xYA+?RUL@{I#j4I=&>O<(;#+4Xu=b#s3GvzY7lfAv{|kkh4^=&P8q@Fojz>45WwPKcs8L8k0LIxZsOx0r^MrB5=^urH0AH$@Be_ZO4h9f$7|QeT|Ju1HQFtiu>v$Z|otEuMwgfk9u!GmKk?Z(oH>*~NbS7f@YLT!Um1E5S^I&qOBW*(K`Q^a?b(QVu5UE!(q>OtW1mm0g;IV+c$^Qs2)G&R|P}X0Z2f<Z#Lv$@Wc2X2#POHB<<S2fb4rT&2Zmf>`E0jAf`t-6J`GCT5gp%oQTDexo9O1zF~_3iJ`!9qnPRVNdW93#%%{l|9J1#>G&^HfrASZ#9xsuBx=A#%b!Aj;emaXx8p1r6CAuTj-vi%KJ}jiX!Ld6j6B8uiUHfEOZb^fn50=3a$bz3Gg%s!gSEKjFE^GCFe-N=SL;8SygZw#`TSGQFh~Am<@5ILm94??58=F6IXS8F2E`<B0Yn#;X}^WzCvFE+2Q57`e!|&`Qg^d4w54R_CyTn=&?Qz$FNmLodt-UOP8$={2R^VOw8#UO8Qf@luniP0k8)RA)&BGDn~Vvnf1gX>*pk}5gq7{tu^Hl9TbNA_+kZ+gLqJLJ3GwC9dj})r$r+|PZy31w3KA;E2~hcSD`cRXIH|Iu+LJ#rz8Dcot0$dq=kuz?L};l4zZqhxm5CJjDerzpipoK72=@d%3Tm^n5z#nySoxveWT{?l7@1e8FRTUIi(i1v^v-~$PTfomR(W=EJ<=V`>JeoVZic>$akUIxxYu&^zpeVFG2Hn6A=3~(SfNkM)$Qa;3p^&2IXspc+#VQa^Uz6rc2|Kpp)np0hw*7DWJpU_Vl8!3;}Z~N#*xTU>{!IOrI};_9Oi6UYpXt{*epHO7&rBRWQM$`3MXHwlGuXNAj*m*j7jF%o5SV)GS&1R;@U&vcMlX4@7cESa+GEz)(2Av&@!}ezEUBD;JVsgpw(E)2@k8%`oS{=^TTJR&WBMj1TL;O%xK3tP<rhJt}=0uxEsMlIzhjhwzh)x)Fd^siyq?ppb!W%^$d$)7y;#23ZQvO$RPMqo)3Bgu-63=wp@y269?+xS<h!ve&qgyP=M})eds>7?9YSli=Vkw+N1vz{=r{k?zoW{4aLi<Gl_d9l~?wYWYm<F?THSE1+-|vP^h<S#3l;fMT|j<1l4_j}@{&yDHeY<U-^Rw(HnrJl%cEtOW`8;!=pz_)e=_3{_o4*_LNSJcO$83);~BFMA3Gy(VVi01JFq2K!#d>C?Lb3<r8n(`T+xQI`X#S*FwWoMzCSWOMnz9<*lB@1lRqLarT~222<VS)7%U+nyNXxC~T=tUisqH+fynYfg+Kufd0qsD5=ux_M@c+!1!UmIw9HK)r}voMx}ki39dtE6gJZ&-SrR<pb43Zq%^~h=b{!J_-spvY-Bu=>z|GA5EFe@CVpUf1Q;FT4bs>=S9X3E*LXqqK#E^#5N)5w!aT}z}jDnR)>tiDBOeHWGH$n-+n1a6l7Xh|M_5ns#TX*#p>;l=U>oFP9+#r00O5NN&Z6-P?M4@0vLJ3yM;tq<}B?-oAK@O;RLX?LpON8A;Hv?o=a`A*P&+5kss_iVJSIDm?q#`xWXww?px!}M8!M^9!RL|z&jW806Xk8qOV@N+y7fYS3C9aEVx`@yziv8dJMveeO{rXjCr`+;x`A1>1^=En^bP{g;4kj^3|DAWN5KC+`&32NW>#mlSpbRa_RY~sR?nd2)L#IGG$<-gGGTlzSLc;bc>E>jrla+`I4{!+=u~cN@NZ>0FkN#9JEy|Wq(y{e6S}l=U#x=Zma?dZADQ2W5r&nXQTlwtm=^5N-1SZDN^$J75!GBstO7fA=d!c0NVh3{mY=Jywp%hC2J<t%$Dv?qeBWMRUoQBXH6$VqvKOxTLQ5$C;}A+0$_ht3BUws*#ivCV{v#Yrvboh-KIzBtkqJ(*BFNNV;F`#r5qbF>6ws_kX!^(sV!AfPatr}s`7M<|14!(>g@2Jv*l_iEu0Dp<FYlIYJ8ZCl+|*PWvx|SHF<F2Jx|JWT_5p5Pf3gKPNQ5nUnOm|<YZo%c_zCwm6&@Bgmr9U*afTDMTpc~I|9Agx$N?e>CZ@vCd*LQmZ_@|r%W6*+ugmg%HcR_ya*?g#svMNOHbv~eSUTrJNBtfKR==<%1`q29Qjm=C6h*;WaR=8@uXI(ihy(4u-x0-(}p@58xny&E@SlQt8I%;>R1r^U$5TXz08b)kAich<qQkVwrY>;r;ThUk}}dpAogf50$~>v{%sd>0gYsuDW$>krfdbphg_S&)vSIt|MXs7RnX>ZK!xleTWA15p~O&`5Wh3bs45}h@dB^d&=UmQ5hg-J8R>*l6XQ<!5Q3$A%@VGyAXC6*d4c+GpqUusiM`<Adp<5<p&wG0y_JTL2G+=OeMNT{XDS@AHfPe6kdO<zNJbH?5tZu7th-L$$%(}h0i|x7jnIdKs?}Pzl`?B<t+n@}(LX!Feh!Ak(RV>vN7sRbQT96u+c`u|!j4e{%@V2FfsG??1Or1u<I?dyoK`i<0|60{{A-M>Pe;b)A^)}}!rAcUrbb$7waELTj03Ty%cuKGJ^ga&lsws)#ObPw>M|jm{o<@7?=B6W^mmalv0Rv3<j<#Ve7vEphFsT>3tvEy2%}Z4kVqMpDCGGV03{$X;B44rDoyyb^rdH5YCnAh9>%1gq<El=P&%lO>ukKu$*Cg)f%R<yxXggJ=^6@=mevk}4AFv3M}iK7TtOR7>};&62<I&HS<X~CZCkBP?S)EZmP4Uxbz8R)OqQ+Xvz@XmuJYahU&u}0VVJ8FICoM~a<W$lXX)^kPPC<BajR+7vZ_ah(V1mOmd>l0tI6zfo$khl{roQCY##C5qc>h{@85C%<@D9Ig?LZi{IORxnPop+m^FKMn>5^TQf@KbNu1-#im4?CZ`B%@oCeDNTC(c<R*Zx4wbMEXkyxxmx;IS&2nYb9FaQ)75(ovtcr+3TMPZmG`vE*zQh=@<qIw#td`?%+CkB);k+xg32hS6JFsTsb>)RV*f^WwJPzdAef%jepP(Ng59kBd#L0N*q3|H7e&M>GsC}M?l)veRO3u{3W96}!q?4?HFBO?6Ui$0ow=8qhQ4oxAYg*^aY?s3u~*cZs`ObgMAJOWkGEfxb<z^B{RlhfdyR0R^p!0)8y-sOqIQp^AJz!A;Wjvxob>(oTmExa+*YFtk(q9By`3sE=G@Tb>?!Zl%B;irTC6<m~Q@}_0+s2KG=c{qf3<yo#bnOJNwjxH^pND0J8F+N3>(_RQ@v}>U6epz*&vi&QUG(8$%ELR(>2J~tGN4T_#c$hV&_YVMU2dK2EJdKnjUu%FgvBjTz+{-Y6Uz2^wS)A}vA93`?QgW>WtzvcaxMT46h(S3~+b+)L*XWIXgi&irM`<*(_Xb#?dk9T(Y@CwS?j8F=K{rSovLn`?lmd`j$52H^lDu>r8%<dyUs!_R1{zN22}OAhXtEd=A=KB|&dK{Q_O97B5s)0s@N@P*>$@d_29B?d5dZ11q=go+S~0<f^55eGySIC=l$m8t%#Er!fgxh}ZwomI+yUXYjP{fucA<yYikqxxCP9t$7X%1N4QDUoIjq_-&A;(NAU`J>_uonU_)vH?k+)@DN!S+cae|aj@yN@ll!mwQiIORFM^7U^q&eVRX0i*e3RMNXYZeckmj}O7gleLk;1bCM5!D_vx}D)p_+Lpe1SLjQg&`8i+3uv|PCSkRyVFPOjl-soi2%%VfKi(1G2MHKfOocYDk7P{2H<v972=P6FdI=F@Nl~0y4RV+X$s%*An6WmV-t_0MHcxaHpvs<Nyx*%jO{SQI&pF_<6%bJ+p@GfxneYnbS<__mX);F_9KQE<D-V4`SE~4u5XWBfrl2mE1ITwKM}}|r0an`Jn7T$+NZbs&e9#eo`!~CF%5K-lwO@uTC~GN8R&NpciI5Uey5k7-$^?tch#U&XQ&|mJ~pY#`8<)3nli5G%37>lG^Dv&wHO@`SAG={TNQ~48nSe3?kKPmShlh2G!;DGfSlR2I^m#&7%VTY*q+T>LIqrS-Ucg`pyrBvCzAL4*6o-UIQ>K<bQ+{X>|P@%i_J9}n_3Bb>EoC?1+I5s!pafDV=5fPl~FJLOn%+*yGgr(w6`5^e#;2e%41wCBmLwSc>D24^);g10~sSF$R)5Bhunxp)r#qCoq%O^@dsEg(M<@~dJ09ibvy=`nE$)2C@qWtlrSwAm5*o(h`_u`Z;`K->2>;!6F>7wV(X@Wd;VJ~1ei83<fQ<#LH)l$#9dh6!)XHXu-YGpd1?Am&M^g4nii@If%$!G><n^0AA%08S<(;YNRojuBYWKde!J)jYxH)+|DDQe*GA0mKM&HX$u0g`e-RK@`$=sOi&hfgrNAs#46tya8me<X_QAfG^-nruD}a;od;H_F&^3r4>;f)*(uV2JB)FYmeL9lv)q9`q#|8?mmyz;EQ-Y)SS#)NeNcW?-H8q;y@RHzCRHOynwsnHXfPO+7mG1&*VyQ*{)sPDOv`-wVa5l=)uZK_k^_v_h#xzU-fO%9PCxRKyN2!|y$-VSo&>1q((%3H3%de=F6x<iTvec;#Q+!%<p)|277S6s|wF#&KXADH6{w&nSc&2fZIUj}Z$`})<!?1u?EsU2ix<vGn3QMLggV)LjW(2qL(9rD%MaIO0oC(!}j$;A<BzbO<`zlaAHfl@_!Jz;SpZCe}o|W-S?!k>2uKCKZ37Oq<8TU%!tOz%1uyt|I>ko)fIC>&H&(fU@!Knsa$9Hl}f7$?WGU?yai)t(Vyz4suNM&H#JLd9JqKX-d0S7V+21z{V4y^iwERa4@u`w`Tm0;%Z&*oF});0w|pGVHo!D0@)QyKw`(eh<CE3z8;5_Xa&zJluzT6=m6vr<_t(l`R?Yvcf{6^lOkk9x|SApNqED0K142@rFi>#s2Usj+U}vtj~eE{y%fI|=27=8eNl<0Hdwm8GGhLp6XFz99b7V>5Hai$BfLK{(h4auo;d4Ai?4jtvnCE)vIStv~lD3F)skXo>2{%s^gSOW&eNfhXv)G~mZ>_u-n5^1yXCV{ndk@EGkB<5ESdNaqsH4}uL|2!|C)Fq<wshzaqOz{~VZ`e=YExhhG;jlEdm&nHM5ofeV=FUP73RGef*8%qOx`3tnB`luqf$cR@PvNy;$m^82@f#~urHC-fP8ySPi8l3Rz*Q=`No<@$m0HlADc1qvzsW3h{uR!#4A9PyTo=}p!;gSJnvFWT{1+d&_{;TEO@4pwz{(%j%l{&$R_*NGcT>YVJ1yNB!ddL>Jlzg9S06@gh&~Lz}8a;_|UAL(GxaTddR?n5SRT^0nL?%$uf~3P!HhC4;Y>53}aMrfe6!0)L<%b03DN0!-5(0dG_m>$v8&m$anT|oBXzIwCiCN!K@=mPpY;*lbN=KcWq@EiDl?gcr(LHBG(Bk(`<3}gwW6Z&G%vKC<vWYFB<=Y!n%BsPw??s!HwhiJaud{R4*5RfkupPz8n5<fN(PBBE&c6!yF|#pLU>o~+Wzh|A(y>PA6;?L8Xx?GrNTsjKmurl0h#!@rAi$*luiB$|eDE*3bJa6FG9%O667Z-IfI}x`@MU=lecUj3$NJUev`PP7d$yEsRO<it)ZCYb(zfkq{|8wL`dNN~c_l4h#Tez;-w)U5?>&G_9;4ClvP(xG&fUbCgTo{eIE&WpT?q|f)K(E}>EOdJ{@uoEoE_t;GT2{zO_`ms#hkt;_fWm6$W`=(HMN{q?~K|%l&6C1f{LQw2uvr~9_@J4gg)eyz^)V7f>x}1c!wf$ohhlSeZ6?G?5v!kZ`-BFmywRzCjs_}^l25!4&ER-QBhiA_8Yhfl)=iH1s*(B-9G9{m5AN}pC<wd;S1LYnP>R1{$!9O&BlnM@j#@%O4xXYcilVn+{GK5ok1Z*zloib;k3X>DSNB{@hb`Y3pELz;_UK!fE{10UdQM@y+!3{H!6krru(b4#$MC=tTx7r?4GbhfZbxm)}*R)K^c*bX_5M#Xlc`zU+XTDzI7VO!lDpGSV-sYa)ZJU_DUD2;L5F|^TVHzaXsG`isEj_J3Qza=UeN_Tx$cRtlizr*wq*Z;W5TuS8<aAXVwCM>Wav%?&9gv8v9ivgCR+c3~}Ouw_1o{PS)+>u_7K*d}5$*_f7N8T_EXQ4(L16>i8h4CjN?H6SI%od&J`OKkE!Axqahn=^XV1DXOT?$CB1p-Y$)j7ouXqEvz<>)FdTFHya4q*$tjy3dA-pgvEZzFUfxpU1r^DpKm@{1TZ8?>Qr)@bM0XRLfFpQpqs<#=Kj~6XS<G(c6XQCyx2}!^7*&s=FR}gOzYXOU#_EHz8aV1_a5G&taCgx2|dxY_laShnrZ%D``GI^Enbu}-^x;V1>!%_fVVisi@jbiQPa)?AGU4*WjHzx577WSVWExP_J@~B*$EMuo&u^d@M%SFp`3*>`R{%MG6_Lb&r2nw1f4m5giWp_DX%>yB#P`0*?+?%7ol!D>a_rp26os}>!v$AZ`p;+a*?Gu&<9w=xBpDvu<T0?^!GFea=uuFF^4X1Ztr;&c2AgY-uOx{Yp>QtEm?U7heN)78>w%Au$*JoEwF&B6cYzI{-<a@+F5^48?p0AB6W32c#6rxG4j$k178Scbz~PkB!#)@gW_s^@-F$U5e*G<tduY<PG6Eh?t6?e;0C;0m#vfth$8a%zcP$UDzGSK<k0B2syTab+@vI>3A6%i9u*m9U(0hmDYXW1K+cF9sB%4E6%*erQWqBMNJ|@FH4EoT$VAv*)>-#0gA0HF$4n$Z%wCX>Xo4QKZueH{bd>bz1%`X`0#t?1NsbZJsnb7YK(fQeIT$X~m+}Sq{z->bT0<NU0W^w(GFC%fKyowBUvyoO4TH<JX2b-V{idYjqt|j57{13a=L1hzD$=d3d{j|j?(aXmqMJ5bE$!TTr9p;%YVeg4B^}YXT*7j9a3D#Oh4reEq0T*dH=Ga$LkwoH4A>?;PMt|XLtLUaw~g>|`_#>&Z)~gg$xxpU0Dxa?uc{zJBf3?rX7BG^V+SUqo=ufd@r815^9CtGPif-8YY>4~yG2|Esd$y7pMUfEu@nO5S=99uoTpoUj(xZ|R<X<$Sgh76CKXExTg237u2Phwt(fq)g(ZgPSNZ&|@bWxq>(Y69>_frJ*P|}bUeOaq{JqG|&yPb0>blGZFYmD<cJdqlU=*%yYCgqoP6BCQLO}EC62lWF3x8i>Q-@^d^Hczad#9#9<jGD{kq=G<5^1xW)>W!1RfJ_^23VSvF5h6BwJcrP@3;kJSmcZ5C0kB@YTz28h_%)M{BBFb4(K-CGeBf&P=R2GVe2=U3~+5AOyO#MKu^Kt5Q<We#-`)R^KOAUG2OM5CcSW15ZsrO2oB36Kc;7=bB2<an6uOQO1P@J$#c!Z<vOGXiwgIPln4?j7i^;iv=ZIt4m&YkD5F6KLi3mu?i|0FkPLQ&efTw!M~L9=xWVkmCcS6x$Nh%3$rJ2gwt;=3A_;5n;!+B~JO5Psq=88(-V<?$90)lgEQ2IZE<olR;;yCf_ryPet(!y`p+E|)yi|gMpUO_JSaJxeofemoys@+72E2lekkfNcv@t(yE{4TVTE~8RXIL2G^l0X2j9SmVPGQwDx3z8KYh5ZWrR6Nf1E7X#G(>>6i7k5iW^@A7GTj_?61PCC0>2hY5yO)$v`QsmVhi4f-ZSna12oar>cacpS3&a&kNXldsKd|zub*f3WlD)ygK(fNDeF_Vyt0bzE5)A|%o<*1PCA8RX8M|0*eR;Bwwz5CeN~1BTHEi_k!`PsVhr%S7Io(5SW6uT6n8W-R#Jl%7GdON>{tq#T5BE@>DFV+Im)S7ugZ@WM){&4B`Z|#=$b-A?%J|Gs<WEF#Sfietk}^+Q~_S_zfl`@O*Q{y=7A*eL<Xg)cqpdNv2SK_f-m-HGs$r?SkZc`-Zi98ugOd}V;j=y2iBh4RYHw6cC2L0OiIIu(6&}GH>XN+f$mLatBDyooMH&*{&q@gO^LR0W|s>K9I;#94k^F{Ha>RC6&sT>Uu-ntfPIXGyiE}_DgJ>s+o$JvR#r>%%i|=8W0(2ht|aVa$7dQIdcwhsy&b@pwAS_pY|U}z&gK7uKspB<R6#4uy7siD2KuNkEi+7xPAALT)&}C1@XuT;=~WL(1Q?ba!WB{{B##I}n-Qzef<ShGv)>YOwB&JDqmD?n_#_vO(}lukhggs&-X3tqeyc#9KK@y)BM$Wk+k%MxVo4W}sNt2Y<MDupS5GtuM2)4I{PnDA@;VSC=cQ?L>k4Y1i!r?_1qF5~jgYqE4UAB7MPn)a-lx@KBXwV|<UZ}!T5TYy)|(SK>G<zAQq`0i0B64}1aJM0?NK3DR$c;JP$~J}s9KreC8`$SfbG7T<L<NVp>_!7-{54<h1s2vkFBU7W;u|F8WtPY6crVxf&0zUgV;1<pHOanFJr00CSV*V<E8R~%Hul=LmDD6KniK>LrBlR4iQG3JZjd3LyZ_#$^VyYk3#BzzbRfo2H+Sj(ygp;AMPMty>bP;q<b$`|Aa`A1VYzs2=ZZi6WlnC3s^1`7wB9+Eb1yZPW1gi`p#*K7`Fl5(Hzd!c&1M#>cb$KDTkO@c{2&V=)jPHxj5_UpA(gKKQ?=X06^Xy<*DNAqbt0IOtB$9F)%`l2ZD+J;sK_uKWK{&F!D;m)m;Y+UQ=n_>-6X;Jh1P{XeKIvo%my=a^mu7A(geM^>^D;RK*va6A|q~(W$E15o6J?k%J1|!@d{+(1hhN?R{E8YppxH41`!zP)4Xc2{La*g`ifju1bygR!|Iox%L%x7f*nqWaEzCW52Xb+6d-(C~Le8*FhZB1jPCaXSr^Re3E4YJHF?NrZtTSAxTm`N_Oa$)P77}_2$A*1tW^|P4Nhy(=$QVg9K%}N{>D-BfKjR$l0#|4wq3039HTUseniW1)rm>*NNa=9Exe_?=x`mk2nJq;U1#{h}lI|6;vs=)xArS?$yvnj3M@trTt=E6H`)3)xDtH81JlgIhkv4GR)nSuf8z7+1xgo1;3isA}SdgNTY{#u<c^F+s(qEWq3Y;2l@@4Ui$D<AD4LuR_5jnSih+qxtLSv6KziG8%V+Msw?>3;S;HYIwE4KEWy!*&Mdm0!?wJ-CB*jhM2pU^kgLn#VFrkyd08@eOeHOJCQ&z^7a9tG2E^wsxzrF=i5*T|-vk#tXAOnDI5%Mof1vy8W}ieR2IS;2zw>V@qz(|OY85nI=F5<_K;Qt-zM$K&kSSs|8WWVlpw93HA`wYjU~NTU7L>8$TE+OB#5$<Es%X)!9!&Q(4)9jTP>b4wz)Np~!u*TYf@Os)QH$pA+{y|>No-2jMb?sA4GWwi%0)*U96kD_1xy7D29T!F)SZ!0>?3sjZq<QRj(=uV12aF_ZW9FJ)J1J2MGLEshp~_=Q;7N_{lYWKbAp6i)e-IRv2s@Y9JqBO8}`b(EpkV5^U|L@!LJTXsfmnpd)*vOj~gcXnqZaAR{Z=OsNX_00rgF<6jWuW!3KkoJktvT$vBiYN{i?xe`YR8?-?^o!)MyvG7>u@n+F1bL+-mrHX<Y5pkXwKKRAPgNe_OA9pKqGru7A3sP+kCWCekc@Ewt!9YnjytjnU0R_^GCttM2tH$w8DOY!b-zA4Rss>zD3cyfRZZ(=bDqEJ@k!@~nsu^}VTOTG!R|JG8wZN*QxnY~JED}4!Ev;pSO%optbML^iPi!5ZLTpm8zpBUOzLkVbd@zuiVh*TDL%`(=_%C^8fdzKU6DpMCtJ!eUVz3~<~a$dmkKDQ8;B2hC=BH7Nrq>rkb$jENZJ26F>WH<X9e#mN^T5&r4|A;TJ{Nds<#K3?d!c@%=5nDyl(J{~?TlZ!HjHx|&slG?e(5*ldE<t|D{h@?o3w%NSh&pR(T#~^=U(#-m<J4SUuz~(ns(QqG)7WVjIc)9DTd(_p%{DcERT{A>63X7!-<?3H3WfwDwGT9nQ#Xs1+~u2UA1QxzCu^?G0MN$(bGg2gL}mWb#acv&fs*m~4_dtm2vpA&Ld+M%1>PKjrB&(adP8l^=^vP9R3;YIpRv?BeDE`r=Y42X!|KwDbnhn8+&FDiD)?{tbQq*+d#C-6UnCw9jxyj{vOTTqu;OlNVs_eSmZ{6yh^E5eVzDOn1yP{8u;9xYGIF<CYr=oxOK(7_CrEx7fO74ws}e69z>uwpr{}u&(`8n%N$j{QPphmq)k3N5BTe^a!Zbj{TM=Qw5)c}5lLDeMlT>dh>u#Kv&6k$bWP(6SPE2sj*;!m2(Bz5CeBH0lP1*@gMD~h2z?Kvm*RceOtYYlH@q7T1Ce&#P`Fr(D>CD~3gs1U~bzYV+_)j2dK;W_y`J{FEti`cOja@LSnG06ou%(|jGYsYzH7A2eoiXj7AqNo5hDD$5874u&gr^QdTo-qH3iVUlh@RZrchC!+Vh0iKKzdHMT#*S=BAO%*lD^It9X9SzH%6oCn3EfUU^LEtO*Ts7@$Ocy3+H@6Yg5Sg06zNa3;P%pfts5byjbPtbs_$fWkDKPclT{4qLzfF{jwBA$%hV}S6uQ7fzxCk62rdMS}6KmLYPL$jIQlEZulv}d0ympkANdAij<X)u10!6ZNV_c{GBn5IBlM8e~4|X!5zf%+y<F&3Nk$>i(AuC$(_b_KT1+afvMBFSW`gSu0SSAAVu1mE~CkZ?T>EfZ=&v)JVZcz-V(Moj(bdIg;9rr-B-obCaf5744#~!m$$-!GzsMg&3#XygMn6O99<W6K&1=6RO0(9y^F={n8o)2-_Vz=pcjvHfR$GFF$~D@MaVu>7fSBRSh%q5P4-5AQ9up&<A6M=1F5{!LxIAfP_HS*ofE$-aWC8sbh9jQClccl(iWS%b~q`3ys_(xKF)-RpUJIZ8IqTzwqUg^WBDwI@EES9UwGwxWG@AuxCthpED!H3I6gap%%+kDn7jZditOU&SDken>ac*6viXk|k6g3Gj4dAavvV+b3HiW>2-J0;F<{H7-pEO$pf4<*RS$fjJbRe@7g#^4eTXI=t^&e~a~0hVw=h&Bu)fviMbQ@8XCzEe31g2c3~hc=giJ1d=~6SnJke1B7@#b>EREtNt@qHPb%E6+vuPE1D}}uRMm0TKKE?Bm!Rp(<bb<E&y%7>?ruK-sC{_rQqLZ|UsO#nOqFlj)C@E%Qk+1rsQ_|TeZ-eZtxNbt$FcVXQo%b0~2wcox%^EgIB;(H$d<7x`2PFU{WO@?0bgv>JQq5sW+3Y2G3{b;FNS_es0EC{=mlMVooL-omtq-?g{qX!gSOJ@)Wp9;+Oii&hH_|A6#;li|cMLsUp-bbSuMvp=HDGp0o9ev%LqDKuXS7F|AemHX+B>MQw=gpbfB7meCL0HtC$CgqSax`8>zEW}&?@qA2OO`MwQv&Y;QJ+Z&zCG~>pW@lKHPJgquM~ZE;bqvf&*?F0&TRUD514_kis4G`P{~jIU#ztAZIRUL<mtBs-a9foKD)p`1E3id0vk|sb`eLfG#i-9Dru9!Ey8Kw*byOdlxWZzBi>kAFbq~C=zN8=rs+Edd0c8M^QXCKQ2ZgNFEWl(NEC05p-ddkJg`W;;yIyFGjau7>~&a<_xJ8-S=je=AT4p;rezxb`Tue5ahPud7~)jldCpAM+`;V`Y3JZZ84$MohegzI9k16?NJ#3U#^|pVzqJ&KRn(wtuffk)mSI@?yoTk;-C0(BA{jaHL3ttD-Q<19FCsDNR2nyeKzamCOqleKLjaT;tR;IFrj1xgT5UiPB#MdIl4b;ZEQ>==td_qX3YGb6#owKDME(gHLmSMguw+rFtu{l^2pbvH!w%8U3W^BpXCIxttcR?#-c_DW43E^gf*N}m<>|gC^C}6N6$!qcU>YcYe|M8FZv0CTR{A4T{gUQ7E|=rl#}+%`?geVe;`>J!7x_i9{LHkWAHwnGlW|l_tL8e@`-Gw8B4KWHq$|U6VqPUvg~fUwf@P02s&~vz3amIJ$5I!6v6ys1Km5<$0pYx<pCIYJ?yJBlUUOeFg>5xNN~1&)J<&I;7JiMTE$Ew;jnRO*D)HM<CaiGKJ#yo49`6k78AgS)NBiVtm^5-3FQYK*wKtKoTMP?y(pe|!)2e}v#*o*7x(Q=6x6m*e&^*R{@#8+F$j8Q?JVk{wd}-@Nk9Yq3NP)q@c;gr>lJQYxr5pQmKT!jw2#Y|GJ8j&z&{>BN5K!6<|BhHK_L@VW3Lj_U=3r_Gx`{mN0A8Ve9?zMDkaB6B!sn--XcWhT4Spx?6FriGFJ6vpa`@ljf){>{e{*7(We{+eU#3}^<4?d26DkX<p4Kub4(jNYk;@@T5%Ic_0w5@(ZWP~LgcLTd%c)`OO!)gal!J+VYN5msU925XY36VKQhR2_ti2Bv?)gk;-;9s;jLDqxfdhl!NvmmmbN6gG7W5A{rFGfh_^YtoGaZ-Ebwvu*PFU@XZ50l$<JIM8t2@k5JFk)fv9s>iY=U62Qboxgw8~0d=CXJ-`Y;Q$TpTdxm6bwoefyW16m{@4wG@rSIIBYTkoRb6e7j~Xwf$H8nz%=;cBS9dVSMACUX>aXrkvG$MUvmA~$_(tq1MpV^gd_OYAQ5dN~^tBxirB_~?b0n)$R+`Gn$D?oE?bGfQ)Hq;*=1{`J^+n0pjq)3zAJ-crsBhtsmRw&d(Bd`vIGy)0@@M{IB&jj;_eUq%8!H={McMjM_AS8T{v?vS}4aPEM%6$m$falV$HumLklH6Yxcg_nDRg2SbD><l@l#o>|N2-ASqvvsjq5GYOe3Q!7>gUC?W2Uc^*`bx_@PW`NOtdy|^4`hJgTPkrZt%<=MmtIG#D4CH4OMz)2t;xh=)lSL!QBq2_vcfv-=qQ)jtC<l4sk{cUR7B1CvS6UqvYsl!YELuF#YS7a$riP_0i{EM=Toh;>kO2(QoDEl4spg}0a>kc#U#6VgW>6BKDRE?&H^}xRl#lTW(ESL&xM!BWg9F{#MrITzykp#8<e9XyXtEfZ~V>YdodzI$~TMWcjeX0EUm1$=H?2p*@wxh3kqXB8B!cbU`r&~ADIaUGE;niM*e4L%OKyT<@QqOdbu>*M2a{Pe+ew;<pLEBtCbe=Fg*lL-xDchdm6M@t~{2RsY`jgpah#FF=Tj?-ca4@Rbr^<Wb{spl2eoDIElM41mWN?OTBMtGsH{}&bcmvY10jrBxomV$Yp8leq}R7qr4S4ydP0*zdtSn<eA`GC{rlz`<_uN5xSdc1i><q!C|N|F{aSKtR7-tT<J{ZWW#j`&?AkHbYTYw60d(*yyB2GuR-CO@Et-urQ^ChDz!F;5m<S{W+XyZ{=wluBY9BGzDH_uIp7h;w3kn>hEGy(V_5)dw-724K&FF&J7240$<3coE$W<vW6qpzL7b9Y{IbA)52=}|9T_bgmjT*2nC0+8i+%4#lV#i~Q#@r^=m>7CG_`6JQar9>0v_VeqQZT!xZc%X>pMlmX3RbwC$K$_z5x`C*9UUf(YS@DM?@GDa_zxLyZQb~jVJZB(<o9q!dk6oUtiMLWLfKgq+8-<)SG9E-vAVB$qN?`RnlpCep|n<*rvcVjagnJS=?sc;A$#>!dskW-f>N~URQ~Yq0|n6lZFgFTSg>$2v!SZr=B+ng<_}*bl(I|JQ;%oFAwy4K%KNO3cJ;`yk&mc8<=Z<0@Z1%&h%%k^A1{q1Lfs&nwZRIC%;!&uUp6tZSR;=VT<?alZzcA9#+U{veMX6-{Clvlc#h7aA$<?XtNXHO9VW<6qG6Tw0aYmc|S1^kswAj<=;yRdZFf~j~|cZV#z$@>v$99ykalZTRiX{fx)9nGg0@IQ{Dsj3G9Y!+Wr21F9x--KmuffX&_*?7{V9hVcEg_x!Z-n&kF@B;mYkp(3gidSN^aLywS-P!Y`in*94vLl@Wpa6yv=E)BW&G?-gX#Y5*UlVx~TT;kpbJMN|{bnRIgkwTa%|lyc)R-dI2Z;I%TnF0RK>6kh+z0URe2fGpWyb}!}`?#vSW!e^lsNoBn{OGcRYb?pp<cdtMP+C%zY0&5?8rD@m$s01CWBLHTeZ)x~^<bQk(_^T@5ztQV}a^B|m(Mt)g{AO_8=@QZtB_8}ToLHg0pv{kPQiJ)>O{Ho7(kO30^rc@0hSNd0F@RRhT7Ad+l)-&eX>PqpUtTqfB$*P4l!BLQh39K4cZ@s#ldi4-JjY-%&?kLfJ#3+Wu>01O@`O{AdVAnA3L%M(#qif>|4<Ebm3SjL<Vt);$hR19%;Kk^h4`s`x^VXKw7UVPqX9A=VAf<eQ+R+(z<KMb^qA;!Dn=&&v17b`$26-2!UM7!%X|Nw%#dXl2h4vdCd~IO{2kP#p$Fe?m<ZpWL%A93xTmH_ax7eLms*B2CLl86gi88>IF4d70BNMN`c3e(#3-lkz%;ta08$CgRh~1w%)_gnBTA(iI6vgQf3e{Zh5j7=+Z#&@psy+w<o}(L!0-b<1s_2=;)kmOQxfFS1_MzTW<6y8u&Az(KW1)nOzGzg=m=J#Nk=j{**%gGcO36-@POCIDV>A#^<<GL<$LxJJ0u|X|Hq!)NZBK&i2-s&u`v8y+dnkm$B~5qJBw8@QV^}b5fzhgaZxu6v@g5G@FUTCMp$v^F*zP(J^VVN<44#<$CwGl1aYsxmbx$-95+Kjet`>6?p(Ut;wM}SFUr4$9R~+`wE?Ls>}9EM=qDLhuKIAgTz$~RLHNAe1`c3V9+-8SO8@LqYoD)WBD89yRK@QfE;9M|0sVfFZ+ZVXt(w=UPy$($w|gwpRb939p1b09=BwlgDf~U~xdhIM80nrO7~r~P@AtaMbmujfSzKyVJ7tc3(g8Ikgr{zedWf?*gZtU%qvhl%7&$dJC=x7RiQoyHkJ`D$KW0#f0_4qt__0465@GE+;XqD(>d4d3u_yuPJOwIENjZc;TjdIGIIw<22s{X&FC7=&P9ZP6D-~dHD&oLuMZY>zPin@G)ToQjAlpqjOu;(svO@F=t=qhK1}a67AdS#kTLgdK;Kfs5D0L7<rCLW%3PU*#&31=~+rIU4@CXF(D^>?c&6))BL!@+y9@oXJMO{C_%%uv9d61_x68$yur$0(DvlV$p`vUlWcIMPEc~{PLpVpphQ;vxYEg#vS+b`q>%CRKzK!U4Ze|d0#j)rjRAA-22@wt{Z>>ik;S@=Vb;=Ey8p*ldM!TH;Kz%rDxE2!%7D7@C4`Gi*G=;$!LaJf=|aC%{Iei4fzKtd#jmE3_e#mE`H(ivj4N@{~ZFI`b+rA;*dFs~%wC4cXiCwUah2uF${%85DtLUKW5P}&fSS@!78CXD@-n$+x%N|o&PfZlKLe8L8dQUYi)#o^I=sWjws0Z-7VQgCb~{J6d{D8U4H_rPM@II?2Mj6nd^Fb?4^$m(^Z*>?TGzydJ<N6s?B*F2w&K6z!$EmHEj43#+bnsA8^z0x6r;0YNUhKx!CX0-%*pOA!yPCWVqSN`Y!z;6y22~*T*IHo(#1Su~%p9Mag^h3bq;E0l{p7>ZdBsdv45vgxiDk8gC&<8oT?lYS6#O>j95(m(~D3C5+TqA}x)G{s&GUIi_%aQq=ZXH@#>3Ytpm}L@jPDOcS&U`J<(hF9uujCrg&n5jqR}%p36T5ZH1y>wR$PDxY>TA=g)5NLq=~D4~B%|r9vD9%ufAkY&;rm6Ju0mxcy@G@8H>RwUc9>D&AnFF>3&+rPk&KhWNS>UVH%F9nHtYX)IRM`@Fi`KaLp2=2xoI;;)SDYY-EWrEzX4^#N!XnA9T)^AbQ(=r)U29q%Nf+kFc@k%aelYE4ZHFgH34+r?I0CrKtG33pzR5!si)WGu&I8UaU$Z3M{gRP+XHGeW+BE!^PJrYr2F%!t2`ldrJ>mY+`PA-LUk9H_fBf^{~+IE)0D+cU0|p%Tst%>P((R*i}%cq^XT}(XYk*mRaaTBUzv|dPrmy-D4z;AIyCpEDRN^Yf|&rJg0<Pl7rqzp%|BCY-t7Eh8Hd&WF8#zO2gKRJpNwG+R}l2bAuLVFS)3*J4};G3xwFJeisH#nFN53a_cQSBBKvS;{}H`(^ltSA-@{BEQ`2yauzbboQTF3nd^FfX5|cId^LEjy*dbyd6xVlAZC0&5dw{4R-4z?KXdh23DZDAyfzSF9<?9t*QHjf~4ZaXbmyFZgiiBSko?Xn(y=JSdi_=&>I3Yj)_{_`NR<tZeMp(>(<?3~CpB`Xz_CQ33UPT(ix<*!r^3j>@94fjeM1F&`uc|Fr&5i|UBpbi;Rqr4mB3Rw!suY6Jeq)G;MDX;>0p?77GdVj_Gbg9FrsJdg&@b7skP(CEuqM+~-E?FDUHbfRCV|TE6U5n70K~mFLwh#!ag`Xa2&Hq911S_HJs<TaNAo*;A`Oyw#9^4E;o-rRt|~M)S%mj&exR;Xn+wB8sx1&gR-F_3)5AN=afH?r8QLuc9r_C%V)qeIx7Xkev#AbNZPy@8iVRORPf3Z_hfeHab7@_VZPrIhK->1b-jLqeHOBU>Gur?GI!q^OwpUwNqux-OU59oRVMtICYl(pso>L8=LU9qJWi1&X2}SC*_{F;*3Vh6da*s*=r0sRxX9-!J?BeD`Fz0%dr`~%xTAtD^nu<2e_!GhWTEZwev_BF2Tq4@r2ODbu5xW5UyxeP>1t~!pDIQ%|ueMJRzDwUnislAIQY4WR0xB)LUqMpjL1j#e>h)ZcqUalAiu!sa-9e<(H_UJ%)c@Kah=7*T6Zb|iuISi4bqvR?99z!A(;4u@F(RYv|Nlm0<OeWWyCEaEs#u<ejPJFFjDg<wAiOueYD3W09&R@cz~J|eE2qead!q3ntCMwv!YSaz2|9T$Nms@$qbuVM{s{B_BZL;6*Li5@%81Ah;c$3d8DSGwMg>Mc#>u4pW2Dyn8BXZpDfXnkE)@fH4R%#U>aL&64KlLTDI}8f8WVza*?sXv>aIjbB4z*H{~xbX9jJgJBk-poqww28fKM!g-eK05X_t&(;=-e+1_Z(k8p3IaJA9fXqktCdF<O!ll;D>KFFaE|XI$wBg!~san;BUcq*}`Nzru$r>y)l+nFh{tgGqq=`>altGxIG>!FXvNn?ka=@k<bX{DiI06j@Y32Em|8i^P=e6_3uyt^lFEu9NTnbVgz5aApEeI#zE8Q9ruAhi&syDz>^!t*@e)xlnRl1FDQrS!H`?3hgC-N#L2Ri(VfC9>#2(@~ZgbXHu)D!j?rbatU`aiLrPAdu8z-c(#9w{p!%eos3K-E$)U^i6Id{A#tbN3_rq0%`#S%Zmuf*>e9&1mO@sK66XdsK5Mb2+p96kZehK-SizxUsZcm!fHbVlA#*sDY8}*a3*_dFk76Y<QoV4Re(SB9DLdIoM$<2ASN&6Vk~HH+gLrvL_iG7^-iy23#il|xkT3Wrb7g}l4)e)*Tt<1FcP7eoE2%4!jeaIOs8%&4KNiZx8a!{yV^NELoZANBi}`WvT7p5cRK*U9;FGmDfT^Lg=_F(sv9QT`0LgOG>6N~iXrQg}Cb2*yKj&;NMF8T2<uNi&e;-KomdOZAff~0GC8%*YtK)}nK%X*X-!*+v;kQKgP!LBkO;(Rf+7^Pl-bT_`szKS{qvDB^cP?%r2I$>lZYjt<%%D?p)E5JK1GT~JIGgep&@d`VwGQ25cK#9^9Vy9Abjc|?sq*yK@I?`hY_$#J<N?%DYQl2my+fjI07gVN>#gsdy)%im)MWZQc|-IJ3C51s+$y_6sifUisbS(BcO6r(-Q(@H02)1q8q)fJ2c!gOTlh{|svYt>T_?L-9JA{>8maxUL)@1y-2E?P+kHBa6zwDp{La@d=467C<3KWjceJ~xZl-_YHEOlaqx{{8^$5{R7%L>}8sX%;0OqG~DL`{_mlYfoVT%6v@DG<Hptbd;oagZB0-O(L=cc5jq=>A5k;k#)m>hZlWB^(Ko)?x1TG;y<+^zOrQ9VsJ5ZzH|TvO4h<7k{^0;BLWs5Mo9P;^1DObnfmnk;Hlfub{kS|oDOMNu0e$#^8FaW)jRwTP!ZDq-QmagheWqT-}Sd0fK6#z)gQ11Q>1G8Pb#GYXUhk!GR^OckkJ>vTFNkb!X*WdxTiznR&xq*C|##QvAZsCnAitiSJ?iOE@L>N+2da*$F1kD9<d4<{!onmRThQAr5pnR9!e@iW<XRr3_TyV<U1yo$e-?%|`m1kZl&tD*yNILbo7;eeq5Tf?xZ2vV3=hZ)(*cDZssOXjE-#>iHgeU~kE%>K2n-G`f-lJfuI=3m%8zveZb@x@JicmK_Uc$lzZBK=FI7i;a-?X}oqySvWWn$zl*L0yd5lGLrgyq6K#(xs{Cw^TO+&h7iWsmd3=u!YYOwOb_~+5PW1r}m9&GMHV?i>tkPb?IS$YNv9mgs$vc(oA-~RK!fH6PYshpSYJ}CtGF`uf1zp(>5<Zt9tHI%ph~dH$T1eMna>Se-4POtTg%;b08@QlTZK@7MII}BAGA^f*i|{#19Fq>3}Y9yxQ&rlAvqfWa}2Raxf#+1Z=SbRuNYe4j__g8>A{!C^hmn^k}$U-lXq0?l-=vH}~lAUwd91;RlQ8sH6sPMN&S70y;mS+o!(Y0NGxceEgYo3-U=H8fI4q33PSBzT1*}5>jXj*H-AM$)c~+9OWqsr0-XsN8dN2X&77Kae*z3L-SwYC%Q-g9(=PvLg2f%yn+7A4ZEw1#xmZ!Lz8VrVG*qw1Wwc@Qq*sSP0pf^Yc_bA=(Cex@JRj8BW#mdJc^V0!GUs(M&sWUYX?e!=5018_s5-C4@TSiDM_9BY>V>+9iQ{`+T6!M>ipeYRH^wyxpM{kpi)_jtJT$ocFeL@`F&CB_C(R{2sAD{WKk1B{FaE-bl5jA(bZE1ti2%|sH6!~+yFQrXuf(%4Z)VvcFM55R%OS??KpURx^5YOx#ok#!6YeFu(ax7SOZL9_Cw3wNzDIc;G-*}BMPA6+RIDU14Q#F4!I0PGk0X2?0VjN^LdvOP4Vd~_sqKIAq_-3g_7I*vWva42@wUJRZ_n3;zV<=_yN2@$Lqz=3tWiAXSjOIJriPp&#3Sy$+#9rv{-*^;Mhu~r0=ych=z@I0|+SR_g*2kUO8K|(i0d0ov=)HBBTK6u8b_rz){G?m~QcsFYA1;Q<s(?0<{h51;B#dOOPEYY91j|;GgtfEcU-9Va-wbj+S<+Ol9c?7N#$7qXz=xp;-%LXecl)wNP;tbr7QkM1(Z6zF`G&$D}91z>(CiDa&^g&3sgbf+%JBvu+gUuW%@I*(I=VsZmym_l=6v!*>&zUL?>2q1my8vH~YbLSZHJom00+)$bOIi(EaPnDPex?TT6ovXU|5L;{l@OL0i+^4Qb+aB47xeJdhq3tI^9eCa;SJAa~s#AJ=<+|xrRL@36^_Yx(+LSW*DPt#&rKe6xAIK2?sgEvKE4~|u%?$*K5*DHBz&&PfU3WHQ`>GW{pX9^yA9WNv0408a8u{WuWLfcGD!u1WG!Eed4&xvLxpcQ!A2-=>@5xB8>x2aiC_&-ZIi6zN-0SHp)0VE4%Tz*D<h(5>o#Cr_p%dFtrwY@k(!wDvwz*I$Y?2Ah~azNVRrUMkQl`nT%q@`kGirO{2M)gSV20+PCz+L=yF0T_bKOr|G#{L3i)-i`Jp3TDDiNoc^K7S2H@xp2wV8lFidwYi&Zi5p42Po_l<iK+OY^c%~r*&f=V{bT+E51SUJf#;mP?7)MZ}LRa(cq<52`Yibyltot){wSuAG#&dTxZW2`_ILj<vyV~u6&l`DxJx>?xnT{E0EWS2o2hc{W230<i!(kM|K0inI$9SeUKL2qbOB<=ixU7Ym`p^M4WVz(3-|7oDjsX(5N{hbZ-Ub_L4GiUQmt%%dssOW!9I?xjoV~S{!$s%yA%RQ=+tR6FA1!W&tZhbE1b<CFTM4z@I}!e8umKYHqo+i8w=w)Xc<AESM(8*6=AcE4@wSz-9XFC@B2R6E_q3suQ?#>2#nd^3G8mg*bZK%%Vp}7)I-`b6}bR6YxAXP-dU-hbrnyUUZcVE=t?ptHYD3W_)1a-5x1mJbN0hJ^|u9%U|dA4lPVUG1r3H7{XYcbDK-L7bfB4H4g(<z$zbqN;Aet6b_gHsBIvxa@ltr>I~&}0E#aG9Sh)0{5pH6y26Mnkx#x~etu2<L)zyiO^z|5kdDc{akmodOp|Mtb~QW?t)SdxCLFkg4X6Oi`?Nl{S*nE$E`#I2sv{XVzxA>Mui0Et!=Cv#at@}?tjMd1BKT{(Mp2^!f#Tpu&XMK67K5c%9zT6i@#%m^?HaNNY#H+4D?a9Fds4zSy>XG=;;r2#X!a}>J^^$$<!Hu0YF~o>q*ksTCkByj)#ZWgJ>MIb-X9$?QAi+CYgG}wO6QqAQw+Cc!-vQ}HV`J40GZV0Ky!-4FTDE!<Xt-U(NZJS`Di>^tg-GCcNd}4fZXUU^3N+ljv8I?Cx{lsG7$gF3q19#h6LOjUjUwD_(P*q-fi6EMnmG7&HXSd*;$Z2G*twYt3^GM52D^!jDPD@WG&P*iI<hs3A@wA%$|E2MKtFpqzP@V5Y_!JRy>3?*|R9yD*^-uRn%<z6coyRyO5nAZ@|CDbHHqH&Km1S2Q?6Lo^t*E)+HWbOV27Hp{GWew{Qa>lne+M)ZOu5$%Xf&W7z5XH6B8SZXsCVCUc5|pwc|C`-m#Z@CtW!6)!}bc@BueN-|>k@w9{%obR0u5!CC4XwrXg+|@d){!6mpyloH;A*E<zN)4ojl8~A^hE7IE5~AV?w(_HDcU08yRb#qri13S*Lm_(XOR?9z47&_reD2E=FE%NfDG2Vfpfj#4R)b~ipSih5<~DZp2_{$6O+_0TaiSsIq^&4X7^1HMGKcO$U$OIq<?`Ya9PH(4xRdx}2Jg(r3@uA&Z3~!Si3_fgs?5K$QX5^gJA9Vq?#g8Kl<ja%^2z08;)e-^@Hi^66&i^oD7+Y744dp)Kr?@x;*3%K6+0ehDd?G)i-ABxl8p(zdWF)SVHB-3no#{43&o`8ad$6Z+(wT2+8iKuS72F_GY6aV)<TG_TJ#pP|8bJW!RS`eFg?7MpwKa-diw&dsE!W0X!uP<lyjS>S=q3H{y4wen75<qkr;wM>&u2OX=A8FLQVp{G?OYlf|bQ<{AS(b$5rQGY{@FM=Qn=EwUkYDRc?zFy;b=ZI~vZ3S^EXAwrpg7B#Q4ww&2f2qj4sbq5-tsTrF<nDNEv-OO1?R!D+ABEcEYwu2O9oJei^8qPOSl70Xz-X#{qxd19^BByO#ho6E=ZpcpmZ&`BIjg+ZJd@gl2Oej?u@s`whF(KV?hmE)*gv1}&W)PsgIou9WZ`Lxqk6)k%5`#WKkX}<S57gTFN=21fRT}9|CauGY92~_5I6Z=}!(mW9vY6|YidIVf8WqHL`QWch<G^q1oMdvk_6Cjo;3IqX!t&xxG4ST<^IX=HSiYiUst$y0@69WKV4*0JTfIbyjwy!(kYOy0x{j7Jgut3@+k!lW;Z~xxpim|=qBb{&2!N5Jeqg?TE)OUJSY7NP4phu{GBy#d-*`foV7_8EyWmF*|Fwv?ewpPgfM>{#33(4X>xmerXZz!V9kXpP`L*)*`u041lHxTY&DI;r3!)2f$r|jrX5Xanpjsd4v{32zTZ6X5p$3lWjyXx&ljMM=(mZe-GUTar3tTFBwZ2sk`y<oKds|>w88Yk)QA*(0MoPRH0XBN1az#kwjd|5SG$htQLi*bl~&ZW%GW-{OwSqn%X076UKM)%%Nj9+Nbxx1o{X!-DULwAo@LqNC|2?<%$VsMV!ld&v?gxHV++7A&g!IS%_C(pb`b?{*=mFD%tQP17mg~+tqw0D*6E%{nu8ocVcDQR1>yw}~CJi7Jcbgwnm!iF7|dlFSl8~{6fME_TH0df=Jk2!2+U!8B)X0W!tPQ&TVgI_id0dvzG8?xw_!5zhyOBUOGC7lW72E%-ZaT7?dpr<`}j5zK;=m<#7L{7_!-9Iw`-?a(<JKbqq_`w-dBH2u3kwuN6tx8yk2hsB4*(+e(d0N6V*sX3B)PC2y$%EQDb(v^f()OMX0tn_>ohk@smXuOm@9wfp@xT)Q=$j20BP-ndXA2a%&F|%$-FhR3QI#fEOfig?D<@4H-cI|=J<dURfhOh_nK{+)<}<8OGAUQk7+_G{M>1cwIP-{U6zy+q#S}(x?c!EZVvKo)bDi$hW5YAIS*ZNQE*oS7w-|mDU`?aR&9FL{6ng4%S$Gw`GtRV)-)8ncc#LMvj*|QAOX6s=lx(|pM&Xm*e2tE3f&~r4y7SQOe;LUcg=!#;to~G@D|2i8({6VvjmHerNuOWp{I@SIfg{<xB6QGz8_z-OeGa1(enU#(<lp(0^{<SCmZ}Z-q~}NZs&v=$Al=WF!dlSHHXeP%dh`qIseeG7HCy=35lbQ6pj=aRlpffokUi@(4z1I}aii>t<F?f5eVYb?ox<rY6b^^dFy6kCcL0IQko;Mt*i-KrcDsc3_m*2}@4WZU&H8FO-}laWKfNm&L{0NcWrL$x!1Kh42JEFhtjUFm2N$R_o<U(MTdt@KaocIlJ+L$=sD9(!b*@86TnmkMPbPgZm+eU->(ThQjg*D@{=YI%`5pzxtPV5ce1fXQ>2*cDXPzSaA;le8Hu8^4W~ThT^b%ri)Pp*vdH7ObRi#;O)zVZ9oT24v>dG~pyTG*uLTJ#BIhl!<lXdWeMP+RqND?#h<c+&CZ7%G=UKco?P>v|<F)P`Ku;e`{{Q3i06X~$hE#~OFZE0UYU(*+mrv!a*cch{97UK?d4L#d3PQIXA7o%;a#-^8;!`?iNRlGiC(eR8wml?^YX3|9E-Gu}{*`<EhahNz_#GSji34OTp!2YkL65Pa0%g(@#*&b{ZU}%lIjZr1p(AB#kV9-~<Dl#KLIMddRg#aNNR<b-gwaa@G_&J95RM%auDNwU_U<1#*CIhKqQ%sjU<A>D9tHm^#tWsjF<`klh`|E*=ldHibGWZec<vp}02~oKC1~v3M`To9nAns^)+?Un_cQS~z>i`B53Jxu&<cgj0yJAPgDKELQ6%el~&#nI+ep9H+@A$**=yIDDwY2L=;~o`TsaKyVq|{c>fa*>E+ip}M=H`ikCbX}eXzn{U$9$mxs*UctJY>9Bhymf3p(TP9!O1w!`N9Pvktzb7;Z#)WsvXFf8JVRZ9#Q}U7dG?&{5uJ%2IomBV91vfOSv%vHbO_}S-EYgVS$_G^=hec;`m_Z?jAsywlfG6pvIw-;9y^5(<ZxpCgr%b2kj|Hc?atx>{mxx(+gzC(OE~YN%Qqejm46W-ZD$Q?~~l`CVz&mZ!}8jF*+4mE2V8P5*V#}MyJ@u0%5G6++P>~M5K6b@euwfx$DE6U%SL3;W>gaFFUda`%Sj2Gu^th8498XVM^rHk4mv1hCZLW+UsCk0Mcwk|D?dn2$C$ik^L2dtXqP%rA{R1xgPtDRR-5-kT|X!U9Ty|)Ap{qS1PM?Bfun1an93v6nSbno?Bp?bUmbrw&<6U$=~m^TNZ0vkp%A{yD2aV3BHz?6n~s0!|Yz-W?}8u;R5}DtVOK`R<R&01Xp+{U_j@1`E&yJahSZ@lZj0O4}A&~ng&MrP#Q>zSwniw9K91=Vc^2b1!2bl723$+?C7gO6cIZdscp(>6N!4Bcm$H^k$uzYVgBBM)0Ug>wD1yH!zR|`pMpD$6eDPSxX~Aab|%gslZa=y(#h~vCy8llA>+2q4}{Sp9*Z^;r|gJ<mkTvVB#L-0KI;(FRLK`|r4nl8HujF%>7bM`busc5EtN0#TW}|1;E?V+mbU`U_5T3-0f@le8L$G}-JCp~V2a*4LBS1>0^Xe-jG|9sE>NuwqsxKnIUY>$LGdjt0esvW2=Z<{o3eJF07L5NFv%sD(8=c4`A08MB(3>3tCq3YVBR_sbyzV^+n&w3+~LUB^w~Zv4l{(I2Jizj>`QccXuRg^ULmzV1eDdXdbhL@u&!aE9m3TYCG;^1m<$jadjX-qB8t_2>592N4O(Ndn9K5AK#U96w<vnRi|yf|S`M*H&ay>2>@jU0Jh)M}QXKohU)NmDR|}&C9so-Te%Db%SZP}{uoQ3VI}H_2kqZcq+C7+COV-6!4s29E@l+!<Q2yng7_IBhudR-@Q_=wLU-`RqO!G8ark|=U5rcI=Z55G*)wL`=|LdYg-!Ud~#Ey{^Of_LG*RizTYK`+SHOHyB_IZHasOj8Lsp@4q+~ioeUx&d!L&Q__3NLc}e99jN&0@`%ceC)m-|&Q~?|u~HFd`dI(y?R>{b&HM;@Y^ir6I_16R;Q3nU@=lIb_yZjd^@fiY_&Qtj+Lr<Ygv=Hw@ls8cR#A)q|`r$5_#-;Xq<i1v>Lpgy8cr%0gO|;zN;2dK4gC%4682Dv(u&z%5D(V2o`XM+jTFG<8U@H*R|ce_#DETutrhp4BiBBH+7=wZxmP_M~aLn%44OTh@LUhz$q6T0|J^jly{GhfieE)1_6_Vc&z#WYq8=t8U*K9fWzmT}Yh$!v_TQM9FEe6ki}QqLzY^n)8Yh<&u(L=PP4<!*YeU62!nfw@pWw#)5##!JFNT*|uZ5?GkF|=vxfpN|sG+Q%cFsg}vvQhgdd9aIBGs?E9P(wodduJlAPSMmV8um;y@NN?{V^ey0hQxHc{G%(N-<53VKI<B+xhl!sm;%`BFd$#D}oo$h>`D6=CG_e|$b?F$sdQXEURrt7ZndtkwWPfyQWU=9(FQVwkcayvIsR;O~heMSwsy}@6x(HUkCwZ$<f0x-w0zmCXIsc!5O=BaHL3}PL&K%g{U>4k>6_c7|3DzZ<JTAz>cUJmSV5Op!!DC<M~M7Y?n@prP|V;v5bWb30Tz2NK0wZ9+2m)U)zSklOiIXZ~7jDhac5H}AGgI{zADCnBEmD@3yGTmo_SrkP>l8Ex_;FJdCE@cN6HdrvzLWrl%1+0Jz6f0Q2=g7Iya|0|^yy$C4RDnm%Ga@oj#sS7i&x`TCp?@8C$v6h#y=rd1G9H5#n;nc+MLGhvU^uzv04HKg7#LqDk7ZX~g}%GKij|wM1Lg=X)h=0Qz&uqns?F0#kt5GCA}APGwLVIVImgOOa}j*G?sm%;wGN@7xy$`&%ZoGCN=tsHqWK2m^SXtGao7_CKZg5jq7!Nlz>YypsOz%b<p+$_hQiEB>?k?S?3-t{wdU1$e{<cTv@HCOM(?Y3>eLLd9V-jEUTv7HM>z<dKN*d1T~qDXV$>vrh+3}(Mcc&OpIAEl^-K;6Cj!HdjMe5NidATrbt5CLjYiKrFZfp|Tesfdm~y*?)r7lZzh1b2#$6qV2ScE6jYY=X?HBS857^hKUsmqW6I~$O;K5KwHN!Q^(Mwh0gDJ*!Y}=Nc8OL@$;H360y);Ub>tUzeNJ+&~2}k0=66&rt$%iQ2&B$9J9Snj=xF9FQHP{vrJOU0!hR1X6IrlefWTGKeI0sOu6CA=C?PEehgYgdtIv1+oHDr9f><Ly0*mnOR)@?=W5K*Mue_%#NVW`Yovr@n2NOy?FJg(@ub2xpy`{rQ(1W)vG#lY^O{t~DoNT&lcB;LnzU$T_u>ZOOV`<Fm+I-$UtT-5rwPCezuq6F1JXS3v1Lqa*6S?i{33azvN)<20IP)(9HPzj(j|9_W2MyDZKmt47NX9-$YV#O?5Yk&ZG0CfP>FPLv&z|cS$F^%dfS7m-zG~=$KO2Q^)PC=F8R=5QVv(GCowodWCu%er;Ke0><7gbEFFqy`Fua8_QR`do$j2Y^1g~NhxtPUQ}*c{bP_s*Qr$hFzQqFd+pD<YYi7C{_Qd0SFksjuhOL36z^5yQr+qds~pQJbfp*1rWq^i0LrBgV(EL!zN6m%YKcv)9n<Z~UTMck3t)x)%BznVy-TP_`-de8Yz_SnY85;g_C#>ar|oZe*x8tYIYi+UgCOMLRkMU3f*7j@_APMV{$!WcXKjQ^FxnTUL6vskEu2@NQ*=$<zBSf4miWItv8QEQM787iwKZF>`A7F;g*9oNnKYiKjc-_3Sd9I_mkE_FO)T<F%~ow|ixjL}tid#oAjW86_KeufG{9GE1`cyiQi+>4<RZUg61De_A=^45<>vW8E<QM^uJ54eN~(@kKI!My}SG74srQ6+cI-PRh1v#UA-?4G|nDNMLX%1PoB%;n89t!h?l{00KY;gpq)NJb19+Zbcp?z_5S=6f6`lfWW|kLZ(IMaDpH)Q+0Hj|5!yF0|sMg@aVBz7QZCaSB;`w-1k)_EN*%sicp|lhCbDER1IEDCo+Xe?_!rpi*RZ*nW7I1(jZ1ZaZ%D&6|07j-sERlO*>Xfl@=Mg8+pu5VVweqtf*u*PFn$i1OQ{g01OJB3Zt=@U>URqnbQNr07w;%mV}N26@nvCzz_xt0YN|jKmcHXh{PBcpb*E2+#LdFm-qkc)NcF3tw`IWkVQd033%IvlaNdJih|VY@WrU<D3qWi?!U{*>f5*8US;>DglWrBx*Thr&pK7%X^&60N|4kbz-#KAPB^$1SvCg5H2YqtAut<z7S!1$*OG?@k&b(_Td1%^dPiWyNl5q7bUx0}z3j`%gy~+Yh6)qetW3VChz^JikxR*G5BTIi=F?%?i1t$vSZLh#a$Ku2vQ|=Ak-#6Ou__hYlu=~xXe%l|7|;Q#vGhgor?s`^{Ob}oayoO&DT#ztE@?;>`R>k1%MOK#p4?tbT0Ml+U~g$Mvv<M~5wsY;C)-KU3S|u5%P<QO&FE_q6CeF_;G{e51-3I8N!!w2ifE6hseNtkq%iCm8?rrZiVR^O6f`$Ka2n=`-uC@hd9q6|0u?S5TT(ZZY>{I0V6!?FT=<OHHNrOJ<{iBj1s2;COoq}^hh}hG!>pz+*)-i3!{t1lCz%Z+YWib*x%kY2V(jn%Zj;xh9~<~^LTF3cg7}L<1h`>Xs8mkq27eqygNnohOH4!_YeqWcayEu8eA<CwB|CeW{{wo`I!j2!!mzd~NfY8#x^7KviTz5!IG_{~xacm=#NySD3(*XL`KGE2|HrQ@3^0Ea)CIz%5bFZc|Ivq)q7gxa>85?mmPdwRI=aUJ`O0m1s<oU+#v)hIndl0)y;dR(fvklf+M?Q)vnopVnKOEDAF1>1XSfBC1OwbC;cCHG5#%dqa9)PZ1L=GDc&GTv(-c4X%2{p@p@Bu$?Nlk$wSOzddV;R{yi~DG{cbfe;V5O76!}LRl$_jXX)9l6ZfrCX0~^TfN2xxBN3>%1cU@S#<Zb~Gsjc%1Z9-qNyh(oc2E7(md?Dp74Fw@s2?|;&Mj+z>V(YpPHX1qY&uDNWgrh4ev&WrDU+Pktp~A&^7<50h=TleFg(+pUG}Bvzo5xw%o?T6uwK3&1a>jU((gy*)gIXvhoOBKYS_w-jnXP#D4NIpF^QOhf3BAmLk^FQP2A)k@2A?`$Uft$yRi<<4rRV4h$=1Ru$+NqREknvp`yIU1Xz#}eIE-z%o7lHxZnW@6ukE}sAiHO)(l=-6Gp4CQB^^fsqDahi(Ye@`C=Q0<Zwq^??Z(3`WU$wvMCUE7DtB{kCS9C^m`#F;SxfCa@O*I2_gjV}DFfz#h5cIPrx`_+_h9uibSA)Nl)(hJM@<#|<3VyuFW=lW<<+hVx0b8wzUrnx_8G^8kd>kk7T%{w0LLUJ|Nb=fC4ksGvi@S=Q&&m`M}UeRH$aAY-Y5aq+c}1+Vq8)mGYIa^ma8;E9Orn5K}jI&CGm39v)DVNxC?40cCgWGtW`^{;l{|XdU2NhN_m!OwE15Bd-O-JjN5NWD1e+$3c`(KH?j*&VI|j*wHeDqqfO2?G76PFOSkluu!{nk_9Xjl&(dENF|uwZ`LGA>Z$Fah4U1n&-ev5V^iM~HxXe;R!&uR;EZ~=dxR>xMr?qofuj0i{UaZJT9O%;9TAmDo8d)R8Eg$artyz=~vj9QzfWin>;8$x)22)7z5~<PP2;tFhdPW5ZV+JJRtdv9>>i;jNgk_p@^nybRj}MI%;yMbZr47(#ku$=d(TD(Gh#?3fOpzSM285A%VV?i_u8IES2ky)`p=Kp;_kj_`r|M62*s=5V!7!^2;CkhY`J=6(aszmi{%goDW8-(8xj35#M7HiD*GN=)dK-_qsY7`Lnh-)AxI2(%H0J&CijLn#wO;-;nmhzXDx&4s;$D?YdAYi9m;P2!q|p?l=7cKskm96dimkCq6jxc4z<Psd-011$M#Fhm`o)~`A|s2e<1isgTqUp}ipH-9dcD-+^m=kj+vBTngp@M6901OvwJQo1#xr^v0vW+qHl;Im(y)yvjMeazs*vrQAetTqis>tKGar|om23nlNKS|?Asgp3HkA2|foX)F8DOV*X*}QU6x+QN$9$+qiX>@Fv*o*&$t$rhk%QzgUPd|>P+>2b%W%q6!uiPQ=}g3k{uL#}0a;P$%OTEwR!zcpbc|VFPC`tDs)0v^0C(emrNZ39j^`@8eJK_xj<(yWmfXRaz~`>;=?#H0y?wCh`QF#q4syiho(h>?hmMVB@k7z^1f*Js`f?zUM<z&OL8gq&q@|q;obY&hA7MG2zmw_ln_kHFb*r0HkepQoqO$Fl=pNAaIm{*Bwc1Pcc)35y4;wGws}=z_zF<hMImj}m=c}Ya`Eg|N#bRTJJ{^(VtL{G8zRi5HM1+_0F<cc=K-xnTt+5&tCgdb!_111Ptm2APQ3#4m)IkrOqb5(1(DoQ`&zUjRBv;en5TA>wE5zGH2iU{L8KtpISooEJ;*xG;4ak&UKZ#~(ai0>%5<F%1A>+C$7n#ARx-HsQED>qA_H;G)B%g?hoRux)8YuKwmq9#b?timcYjdM(rzlah)eGCKS<#Wjo*q-vS1@B&FKUT$-TTLFc`SwS-=qhfqkIU)*_F%;M5oQRyYIX{PGpMu$AcEEpcG?gZ!L;#T}3wHlEq|;Hsf~8gi@JlVGwiYef!q-!`Y3%2Q~j?g!Ii_W@^if;kTYKKVYF0rLJao!9+`r*6s!9>vh~a76&SGT?q^NPK8h%b4{9;gD_T(*tyxqgZw-RraDZpeM9d^7gE)Ggtipj^B)83rxO(H)G+{U%z$k!MZN9OjiWcse%)gZ^Pa<W+vTE_&r0)t)!7Mw3Kiu9U$|V=E@^D!xbnxawvM<t(mYHmN-JoDbw@n}*I;Ixz8w&!WkCPm?g1s0aFBvrO(X?DRf6#Ui7NphCcqmpYy?tSTQ8;eqi+F`W7|EG9xAp-Uc^OxlB@B;$?;`>iqq&jx1DwBPcJo_p&@^%kfZ(5Y@2nYFz*#WBZCEf8+y=%C|Y-eWk&s|)Kqaoq8*)EQmE25>`O*~Q!>DZDpHfv$nqMH6l9eEUe!$8d|^}RNFi`$6%_3~T)8n)x!!3Sy#s4s@E03D-H*uM-{ZTL8-gKOBWU#6Q)zR-Zg1OWA0aama!zk2@}Mwu0Yo1aeJO!JKy6M0{B~T;gP(Nnpe}s&XuqeVft&*~o~R?a20}e(YxB**oCn>E(_4gu=;%@Dq<%iE;1PY2HN%$!s~SgXdFf`#F;UP{C^||>QKhpf9XAbo)?3^?$z4VpNKfbzE$Xg>?+Jk5e~S&^0Z@JT_q(JEoE71L24JFDd%Vmh7AIw<YZf$VKI|@MYoYa#qS3n03Y{_BNd-#WIh{NwZ+na$N9IjJ24nUvGRki7H(oCBnECJ^7aB_o=+lI5{@2N-6naqRbt?Xs?RX$HvZXt7CZMhZKeBLm_dEKp0zTd}e;37hC>m8AHHa5_d1=~^;z8;|{BBx8{FgF3k%FWJp)R00Z=HA<SJ-ft8Z&bg9AMpW!`vKt`~TYt=8jA1O=gjWj4TzG=cSq*dhG?c18CHhpFBE?^u!JUMGHx_Jihv8b(A{;kB_k<sW#bVp5WPn%Pw4`&mJ>9<d4{XAwD%j4Frf`$&IUH%JOCjaCV;E046841fcfBJ$;zP+M-PvWx63h^n!VKHPrP2Y?xy$wn2&fQ3hFuQ@8oc;jp8ku~5+$H97D!0P-6)_b-M!ie!+bS<cvBodo-zZNUZ~R-byXv%GBFTYKhSP#xYOz6rIwoI%PohGm@rqYO9fKG$@x{`(9#kWzIQaN(Q*xIf;h*_8Gyqv`&w$$3uSOeGmL^a(DD88go``6=W!Dh1odJ~`}V9d}@PN4fBY>r(l~smmdzwH-o!6PC{!*|{$>@BbtDE;YG;b)nYz<^4fk8IT;P1awTPf{!a72%hpY2J0}%d2mPQ^=P5AKFJZuE;t8;q>O7dgZGPAg3a|`35>L=fH|xJ`QqS|>=4>m9PNHI+5tZ>c?nknIdG^YxQv|h>GP^ue<?PSz9*1#X$$m@d~c&=WgcQ!A2H*r%T8h|f=)%V_gcGCYsrlXf`<FI+UHHa?2SiW5pWk24*~w?mOPe;r5kpLeM-Agh5CzavOZPETNW6FO_c{HfsJCc85rGZ&O0=fJs6gz(K!`#rbqTQCL=A^9=3PG%KA*LjoqUeE?LPY1!<!9RhvqhjA5N>D9IsE`A+50(UK5VK_tpcsWcMJiTHHiM0}Wmi8waIkk9uZ0y%jUBoimoP%?|3@eS0fK#xt)8D*Nc6>SQsEOzja3eV25LJx*mo{T3-0ge=hr@!WPX=83s4m=Sj2q>sk&S<rFmMRNVc8=X!{6q_G*om^RhZP?+kSeuJj>bM1PB&IC35Mpk3x9R#JO4Aa-g&P#JH#oL)}I`|KRz6MOGTL&(1mSZiR;EMHpq_!+=DZ##q?WS$0@Vs=QKo;nTQT6dL2hRojVeR>tzdPv%U_h2S7n7NdMC1c)X9-k3}Ddij4$Nxnw%S2${K?m*}2kT*4Tl3;(PGGYUp1kt{Uhi?!VYuy<NqPS+&=nKHd;>vZRzm%3WRVLr)pt9f6^d@1)JLT_J$1UAe1+*w)(8sMQsO3y}(HP^7DAMxqMCi8~UUv0{`phulU<u%wLsjkd9-7AKHcv=g#IUa(sBV5(JaW<Z=39DW_Args^5}3aO<rgYfb!l{&N*w90K@Ise{cTe2>O3rU19IX9vLeWBD?kV>#8tm>hYqV?C=o|BK<1l2B^$&oZeAjV0)-^XcDa@GGw-&{j(7QVFW*10^RH4i`}|U5Ek*QI7crbN&}vu+H2;EmI8z>ZMdGj3h(QFb1<OqCGyYdTm!Q}5MnthQwOw{sZh!wOpIP8BCcUl3eI#oPvUtF8%K2b~uQgcV93tT0*v^E`B;Q$qWh4<9$h}k$97xZw1WSgpi1glfIBbP$`<4MGv*UPm*q}N_YX!DhM{dTYhQ7yf)}(sL7C9B-UHbr6=Oq_a+d5z%OE?n9Qxn~TqJ0wRg&|N$2rjBIQ_!dc2}uqox#QHEyC0XVWy;2+YglWg^`pM(R<{P41be58O7$;z^OPVr2*|u09!lWu?iLTh3>EN*aOAbic+G$bnRa<vI28}@%uZ^l`KbcMPH#pr2n>S49uyf|A(XCvB}om<)KeGi1uWxIlq~9w0!vbe0Aw-G-IWJqF(qk&jTcMgLED&kN2E6AB=wWnm4Xoui))oP_m+%nmmtk<3**j`BZ1-?RuIXGwJ#b**(p)S32V^jNSK$(`%9-!yt%D@rxs}o_1+f{g$L#k%`8cc3!FM4%M%%e8(Yc?+AQCpzWV@LJzM@}_8SVg>!e63%WyMaG}@Rmu`HpKyjMAW4caR~23o;ceq=A=mYhH_?vi)xh8iJA=XoO5Yss7<O&m=-YKQ?pQ2HdfWD<eaJ+lH@SjIU46(+p#k{zZDlgR2L8cT4-R_zi)uxdd`x>O-D2x8|;nl4DxHr+YxBX-UHA4rKSJqElIPY(Nzm!pK;M2+yf4?d6jTxEdXo!%yX?>BoR3BDIElQJ)pVjHn}w9qGI_<c(LTz}!%`DweOXyJ`{oxpv$5H?H5IPhU#LadlgBSOOi5RV$jA%qR%w7$#8J@i*hO&J=r+7K7`r>N$#r^N%fGnEbIv9j$tV6MDjORt<ypqzo7_nbse4R=L--UggV1uegV2Y+6sgp*yso{eRIvi*bWAjGF47Z3~dbr7ZWnCN5Er&1SiA;#~C!z9V2UMG0WyKO9A_jcl|&v%S|_@;$qPlvk3dL1{p)jFdm1<vdSHoB(H-Y!#`T>#1wO?j-bV>C9RH@PNtHq?U8-XZ`OIfyq8at%2Wn%=K+ySAt{Fj@|{aOHL_=bjEG-!%<>HblLn<!&z1WI`8<l$7_w`+&!IBWgqnvaxnGeiv4PNQ?Hh7E}&|ZpWVPd5^*N3`S}uO8K|xJ?{$3*3)qJ+#7;rsbvF7WF2r_44%lR7hmAUfrG|gR?O0dzh<W$FoPj)W30YhxTSr6X|Q<?h{!;njrZDm5LB{KctU7S27cRh)_4mQ!WrbQ2GO+vKtu@i1)Nw<M?<^878n^wsX?QrFF6Ah35IK(cA`c}5-Epl?Y!_GHPF-7MNj7)+U#iKb6LPdP*NB|X2n3BCsAaNH&q#`TwQF5fd!HJ1HZWhH!);#Rk32U7M>+2*IO1LUJuSB4DSl6=d7G+BseAXIovmc@mC`pob*G$KHF*Y>pFT_V<9BSBsfWMC?vf2yU_+Nwo##Nz~`q_o!&O>7`Gr|(o3m>F@#T5CRUl85FE^JryV}`1g+f3NaJHDC+#8yAj&$@kSMGM<}0&>K>5OELv!;(B(~2~&5$D<4NK)d`%J8q7Z(SFjpLepOre|1dVD=Xzj+Y>$XF7QqH42na~M%GD9tN13Yt=nvWt~~&mdeO`rf(DP}peQ7Zdc;-X~_$MWtGq+y+2J8hmWpL^w`@^IK4*9}>(6k~BKpGig+0D{MtK1RXdzEuEp;&RMZ!qig%>q`I9Ar*a|+MNOlteWjxEx@iY*HGK^AT&Zdhq9*#znF}(~eV!l>0`7RP8v?n>@Kc7zlu<I|D4ggk%GEfd^h{9ekEIopAxjX!NW>)x_qt;e6~;7%RTS5al;B$$i-?AfQvb?cCCaW)bcJ&QDce8{3$>2D83(NHDz(`PBQQnjyXuqqoj{>9c*AXqF}oR2!Ujthps3JoA*D4TTg#hliKOk4h7F2R+*L@b%^WFZT@f|5NQgaRD5-`P%T|103jhEB",563905),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15044},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153159},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",90051},{"Mix",24144},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46343},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39145},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
