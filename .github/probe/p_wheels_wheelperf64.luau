local PART={wheels=true,wheelperf64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#Bph?aj0MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2X>*8#hoKpoxz-~q$|AP|aLdLP3+5%rn8NF1we+Sv5ucIV3)Q3)k_edp!etl@ZQkH0qa4~`@Ut=R2LubVHi&0G(BozuMj``G?`dPT{x6nD3Zo^8GyR(N5BF40?=29pytLy7WC6KD0+|MyA%WQulO>JutrAE8f}k^+-^RuWJUKb^fN$%!a-Qi!3}#^m-BaFm_TYxRMCg9tCQhxIfarC%|ZfE(e2XbcF^*5l|MK!8C~GJ@g**NZKtxx=-~PCcm0_+fnE0Z54fCn(h(_@javPQ!x{YP^uc4?17Zssh-^3Xl{W7B5P}(dp+Qv7}I?xU)k`cDtLrTWRHj2PIY>Zspl44|Y9{6f$SZ+iag|r{3r9R^N+D`PeJ{@O`&4#pT)GJt-6=DIzP^%H^Sy55s%)dABf+z62Y(QoA=0rgP_Fijw(qq_5bTG|%^C%9EYX4}W-T{mkbWJN+isKn*WJvtJ~|PU)?`%A>|nT54Q79$7MVuy=|3oLz1rhZHZVeC6e|tv=khZd0(jNpP#21VJhCJ?^V_Mke0YkK7=kZFTR@!3}PhfcDnH*=Y2Yc;>po(7}gn-;y#@a9{%oApF-?D%onaGNuHYDg0J0#Y_=>rfiE$8ExRe2?3r0#mHuJ7nSMpfTWmdmY1X=8xCiyxJjOM+Zu;w?ZDV}VF^p1kVI$3VN#Zs#RDw$Zn4+_83jmiOShhrs{jg*TcykGvb&sHOtBo%>V>vaL>IdQv_YPY7XUI%G;xd?Xazrt6eOO1w>cyRlu-K{M1y4$Uh-i;0n<`a?UG7`+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e@Sk^umM;H2CAq_&rfl`yG!GS|cYcG{!WJ6QlDHpmXX`iIB$@G`gJ{IzNdb||j9le5&^Z!7Jxp(!9axn}(C8Oxai!S6bMr>(929+_6F0|$RY=1#xfjM*(qtU&h<M0nsB?10VPnW&ALABtjeUr^Fxg915Iox9G%f9ZFAz3h3NS3U35byi=SE3Vbko?A<+y_#ZbbN98n#-Cqn?7DW3ul-E_YsDIO_^Ykm|E1pb?mxC!`>T3gho@J^`gWAg5Sz6W7Gi=2A8;MWTJ7E-IFfb>W4}Y299v1dw7$h;5*yP(LMya~u;(y8F(piA<(MG2L6Jx#!amxqXedr{xuU&*k$_<UV0**l<!Z^6xVI>lSeY^P)jh$HjD_mC(Mzs){>2!(@1EF^#QB+3p{5E&M3LP^^{;KU;8{^2ktifeQI)WUL*(Q4dmU>Ol+Yuu*4J83cE5vSp;#|0(Tv_)4c1&b?mUowoep{dcjAj2z0PJkd%Ifo4e_RTrS_ODJgLpt`hP!Ld@rI!|0TJ_6k|KL_vA?@L9X@cZc0H5dZbIw@ngSPj?fa4nJQIAwL9X;VtpfBNEb_H0$sIX;;=9v#Iu|i&1jrCoNM1|Ji8hBOaJ_+x1w0Yke9wV({bLT8P9Gir>plpD(7-Cdegb~_<y^(j<JTLnHGOs$5zAXIF^&?wOsaB249WMbe_GV7TtZVdkj+w&`KbeyB%PjA!oXPG?_sXv;n7w`^GYOp6Au*dVf;R#;d&-&(`sNc2j$=XV*=7D~vjylNiQfHeeeAR$v}k&hL5C-p*ym;#s3N7T1d5`BRHO|2J;ET;Jj@QsVNbB(-KqN&PM7zZm{Zf2(z~mhE;n<1K%^wq9!Q>|}jTTRgvYmS=ZkQR~rKt$)@oqSmxtY%_;9yKNfht~qjSx#w8T5yzUN?P;bqd);+yrM@Rit9I8D|Gb)JTrGYEFvsQVc4xM%FPtLvPO7oyG71zPufKcs^fA`mD`L^Swpe6m(|5CHy+UO1m6Z5Q@FKNJozwOfqV4T2T*W*7B861E)v@y(+c#5=YL|=Lq{~^;gE?I~CQq(Y!^lmo?KqjROK0p>NEVo@&<<@h5`8R||Lc`R!!S9bXb&lcDLZs*5k*cNjj~he^EkSBm`eGK7O8C$^Op{s8Z*9KbY9Y>ylfY*AgA=w>7Z2fdSHiLTV%a7^Pqo2>m_ft*({lvsbcQ2vl3VKW+a2cgS*q)91#{Q?g<nIoH&6%35o;^NI@UJ#@caOKZcck0)Yai<uy%2l<bvZBDGZO?ozBfUAtZBt)4H{p6B82b+xv79(|23wzl)CyBw4$taP{8HKPFl06<UxlRy9*7LW(T;b1@>kqFcD1MD8Cvk=bh5?hihI$(4oPlbZWB9Z7<1kq1L6ixF+e}u~7jVL}pb#){H<@x}rs8tbpPLc(lNpsbqlIOU=KXpnwzQT`9Yfzxl68RjjPSWDqxxFHjWyq2A3x&Nm+!ytiL;HxYfoqcBqNnJc(<cnIX2r=Z4PZIzgmsuXUueqIxyDhTPTUIVXz2T6<~hNvD3Syn`N+o~9n=MD*;ZPVY&U6Q1v2o4r2?e0@5c;^r5pWPsHrEM{5G&G0!7@;0^#1|T4MVvXXbFQmuuILKuJ40F<$fa5|5cP(5{VIn9cnFED1;zayQk2neGnpl0!QJ|1;3nbuic^qRc(8V~1(x@^_+@lV<+O?0o+?S0ZB6kQot-DYJEmnypR;^Ma?JgTqemzmHXhX_u>x38$aN^}so<1xbIkQB6YxCA29B$F%IZQ|y$4kt86AMMiEWs52Vr3@%?7;&KK3c9_F_haoe1;XqHTraKk;3e+;Ud{%NuoK#&000KADaoNcoMhuG^#X>mmoq9rRFKI`0BgH?O;+<F!UTv~%wsa1Z+l&hkh5kYc@IRnuOQ%kEaRyG(kYahDxufPBf+p@!Mbe^b>6Rw+I*xgmP+U>5{W#xxHqevdN@VVL(9q=Y8Q!W&)I<K`0|;^Bo;ATNAq(HvE)Jx0u~M2B%M!CaIbxI21+P%*^39J{9gWRPbn{F>6YB&-&$`8`Fm9HIKv`ZB$^QjplWjh2xxeHf%o%t<2o74s=tQ#73oDTPAo}sRE`wA%M8l(Ta6EGMI@Jmt3ZVwm23}C!?C=bEuwx}XIY<g`{p{-7m~Sd!`+@U*erq%?B$MU2*F6^X!Q230q0kY_PcsxD@5d4yuABqN<7Kh{s$H$HLOmsJ(LKZ0#H`{F0<J<OfuEdE^eSq0<UKQFM$*p1G)Pe8rMWokXJc0f{doHxqlp~S1yk1~($I=Zj`5g3*K2tMd-G~GI37?wXL&>;Vnp$%K5<+kA2N0UIueNgUq{C?y{rNe$2(@5MsxTX_$S{X8u-zK-d}yQCc2ww_43)lp%G${Q*9s?ePG4{RM@3O<|{(RFJlDDL0_JaATPVIZp@C`x>N6aJE1Ml;MHd%(MVIHE=a%DVUUDdNx0Qvc|+!v-WQu1M=eIf)7D!=*q!y=;aD;x76hWI0j*4kIl63IrJK1{4|s{@%DwJ9(cIH-Mrm=%{A0sGc%0wt&M)--9R0at$hgl%8Lrwer|-3ZlRmxUyIP&B1;>uB+A$sVj#I=2!r1e&FNq~1om=~gZK6e7D4N%MyIY~+eMpIN2`%3U@-)W>L|!q*eBhfc@IB@&N}p6T8l_*KAuY2J7UGL`CcI%eL};qsQvoYqu#*s))ARX9YJZB7|Mq(&V^Kp8y5nCUj(Mj%cAj~sDnwePx6&iApc#Hu$!MDhqkgL=nrUDebXM-!AYkzTsBcZ;K-lREhqYuRRx#4`sBp@rwOe9Ac<DXASw`KIt_fVzmI8WoQ=WtXNcj5fwxf<Uh$2LQ`HxfC-GgZfFCSk=uZwwP)NXx@Q3s>RJE#*z`?B3La<}q5RA$93=;@NgN|qkoAQArn8Up!lp@EFkI?blK4+1o*ZNt1<SifYmkA2t1hy)Nqs2BKAqR6wRjdmtrU|%S?%{ZHbzODf65M!Vl)?9X?tEO36vDw#D$`pr{RlA{1Z1a}<FbR`3c7)<(hl5juGxkFBT46`B;>JH)Ub_CHjQ0{`jQULV9hh=I&?MApPs8Z-J<2*l%uB>LH_Ae8B4m&!em_M(tZV!k*7u40*`z8WFp^TmA&m|Zrxbt_9p3UG>$JXib$=<;$uok%L6M%xt)~D53GM7Ybzbkgf^px-?`uiT0xgF)6~KICW{f_vTo_t{CCtqsUc`9sPXBbQFKK~7cw)?KF4C+uBG(e=&cQWwbHPBsiW#mbOlWAeWhw_sh>#F73qDH1ZEp^$v96*EUu3<^L_HF*31JH(l@S)2>G&Se_QHonY3`Oj`B03v|I`Fm95#V6UfXSZ*C!s6&#}Vx@fy~#DTT5PTy7KCuQXL`DO;|@>a0$SkgTJkKWIYEypPCm#07gS)n|XAQCSpfQmWV*#rDaBQa8=wC-O<M>dMiTi$vk^GXPrcUn6#}NITEXrJ)?LC|y&+H{zor$f!<`jqhOJn>_kk@F(4^Pe;r1D#4^7yBqZXx?w4S?&d5TZ;FVhM=V--F76qx-@J#UB~Ph4q!<z(8F|pwVQC*p_4RR7Dv);>-Q<uLS=OD5jJttlQGn;ISi%H?V3Vq12KY=DBpPaJAgqwaX7KMn+=p_PTN9jMVIK9<e)^2^^BP7oR5*sl*NS`zg}e{h#!!Ebi$c)XCx2{$$r=m{+P`V%a42Wc?IbdE5Lczq$9_s{AYPL*d(TOGBN@qd%}r+LygSWs3DBd)Os_C3GGR0OnU4Imj6l%B6T@0$h8~kIU^WPa<#SYK54{;~Sk3gVk%ORkhpf0R5mEha3x5O#B_#A0_ET;wlV&ohdiU3{RC19MH}+V9lyg|z@y0qE0C-q6&9*QKh2-Dlh5U@k>FsCLvj(sxgt|qfpBN8i()y46nH{|=PPG{vRJW{|Nv}GC${P)3!InaVT?zjpo;(iIyGQ&1D3ArE8mA~uEW-qELBZ<Z-$OWr5D!0;)D?(}ZWc`jDxxk{;~oKnW(e|F5zt|wK4@WYQ;5jg#4a#g+!~QXr_+llG|+sQRwNUfj8N=ODupyyLm8mrzFQ|kzQLp&^K+p?)v@6HFOei5!ubF=4~tKuh8A)Sz}aoO*vsXVi;=BsS(R!dr^OVsGe*~JXlFZ>&^uL*G=D|JSu~N-pp@l*Ist|c*6?aC2iV|J`=Xr1{znp3{Z&dx)~)Id{;bL$Uey#F!w@2@v`$o36KoZH7dL?W^ycWAjLh=lB<OzC$Z}+1s5=RuffT%Qu{X8>8r<JN32TayF(F}c5s2yJsbkH^SEnm@nF4|z3KdN`uL~+KkbP<?U7E*bkJ~$~Vtc2ehbEf;WrG7v=-IJNrwr_NO6H5LI=WtNz?k>n*tmYZTG7)eZ=;n$6`^dh5;ap_Mx1169l7M-k;@_P#{*p*`D2c^MC2TLm7)J3XGGXGa6Nl^zeI3`P6~oroiy`F*xZn)DCqBj?gRao&<3q<&DdqQrTY_6Tj<pK`yJII>mF)RS+T$%2u<ezVeKhoY9OU-(LxvDQX`75nrda#qG->f?G1pa2KQ<Ws8kP|G_Hf;3my=`-=8eE8ibz8VPB829Rt@$IDfF~L@&=DXgj{1&#|pJ!v&Et@(KuzzZ;H-0|n3Bhhd$qgvUN&L#oJ0@2-~Sku$Skz{@``fx%DF9zSX9Cl{D(R+y{jGnBy6hOd7GOX^6zGj-qD!29Bt{)Mx)@`%VFc&(`rWNg_K1Pm)Xb@fbqZ7?E?$-=TDOdVnfr=RMF1MA|<D*-tq&`!?<gZnk5ywN~C6Dupln40799D?dr+A22YFrrrnuWeTNx{zDH(~5aFs}%#pra`Vld{oEX4fI4S!{jgc_+-?UzvaC9mo6ZMHfwyJp`aY^y+tr{q|lH^O1wFut~bq{hv7N322e56dLeMuU1<m|nQznCRo_#92^}^i#Wa*o0JeDdFVqt&Ktq|b3LkL(wQS!x!RV3rV=#aV`u$*A;aG|}y7g8U9d2P%z<o$@N{bk1C_@2$bZaab;Eiphjtl_egzUdKCadd$10yUZQ$=S<Xx=hEx&PsU?B}N0kZ}Zpc>{)GF^7rc>==!Q5c<LUCPF%Imw)J~pFfk90X3pxd?B0!hk-Nt&Ux$JqptL6m{5u{)XUyS_f~#EYfY?A7K4nrappylgDCWex@wpIXMCGB@mtP}zyWm<EavnmnlYw61OBNbMkXY!0V!v(b4v=Ko8vPE;V-Y#8BrMMClOM>$VH@*OT=lZNyPIHeS)Q2TXS*{&Ke*K(wA~fT`VcZwdgtN;@5XY<=ZX(>23kgPNbGEK|OII0-0|3HT7{08Kby*3tNfTv*at@a-U?{uP^yKSiuvCWqImXEap>Mc8#|Od2*6VBC;jk^cQ`yj-~0iUlKcRn8?ZDoLszL-w_UBbfPgb#Inl(Q%O@6LxKESuyxoM5cw-PlDbYmE^4#xyCtEkyrx}vjSMRkU|#{4R0@Ta4NVPVX2j(VEpD*gQRo>ATY1V$5kz~KX!eZ81YVcE<dU=s-LXfwBL-WL^geru1i9Rnh~4#z{TrA_S`|83z^j;l(d-vjF_Fo=OOhlUHqB)>9+j@;!!<3dk=GQN#-e*)d%}ytDW%{GlR={1`$jPj5#3rqdHrR8%tHBuz{>U8F9htV`2VJ4w_KfZsi6-57ecsN`T3&{!2kRkUf%|oIPt&eut`>D9l*|z#Sb+l>`<9P++`OP8)U1At49-X?x3w*bAOqBnFjxsji177zrH+%J_-0=8%z(-w1pa0dCRZP^!+1;e+1~Q+EKRua&#I`4nzs~31CiGWW3;xf>}{2BYwN+abiePBfLC_buyjAbptqP+P_@+@k3l$*x8(1`(0xa6S}I2P&`f1^qV!AETTwix2sRw=0i_92`NDxUsJLzP)6jtbQUT|KI|EB{=T0eHnq{TWrN$K9yHr$F7`18`^8S*`}C|{f%Xx>y?=Xd+>PgeZBKmi9D@O9MZEk42D)@OR1`ckC*mCL`L4YQBX|p2_Db#_jlUujS%^wYQVTVfGo47sr}Pe&SdQ`eXvGrF4EM3cGOt3?=lWp-kib6WD)=|5%z}$NFI}m|2P+SZWVj&Ct-}w`v8MoZbm7hfb%>0DRb<Gb-S(-DF<LUZ+DvgWDs|u|Um<Wg#7<1NdZ`IhyxVsy#K3A*e^CHhD&8WrEM5HD46u|~O9b>zDs%&oS)#HT4H{Dn3@>{`#W|}0`Z=A7B!6A7D|q@#x@c2zV0rOf=;BYj21;!H%ZFN!vC3$1$EoBt#WNW8mBS-vLPGzAPpf70=9wzd!vQmgVM-z-nq$KJ5t}A5jhXBGcF&gBg`<xy2vXrrA33V5{(qnZzp8)AN`I`Nv9AL;!jFhSQy9g8u_lt%w&iKnPg?1}b&NZNgfwo-Y=s7oA&~%yI8iY<uw9q0FpjpyunQaT>(S)|Y-3vK@7YC6Dpwu&yZfG2N*A}xwNN7AwB_<tBsRh~$ma25QGs8aS;3b=nL|Tfr^w<Qabk03yxq#!;kjfGpkoz$a-iox@ip%2vd6&UkJiOByb+VZDFNixSbi4{OaPH$AJ8kn&HpW51R$zn?nKW5*M*0&;N*leS&M6D8-@W66VH`u&+AhaSa4ra8ql_0y4$IZx>uMeWF1?vSx5&)T}N{lgjg0mK=XS8(TE&Goo;gTfYxg-ocZZE!dKj=FROK;+$=G<J8RDp6uibJz*67Jdq|+fKpmj9>Ves+FdUOec|KA$0abeL5FOVv6f#cZ>417?aoKbt&-2*GvVe2A|HnhO@xm<@Z)e(SRe(19CLVbL7q>z&@i5^*-_V*)-s42N%Vi=Vj$xsAO}X{U-Ob3TPzSVRHF6^r#0z2t|NGS#<kmL}4~rN#t5AiKzm@gGk-jyhU7u&f?3s*<F4qLC)}ncy{5zR8zH&g>7O=U?@PPz2y<N;WBx8>pm|8L49FDBdEpMbIGB;~%M-Cg6P4JYU1dj($Qay(VWpNP#5kg+*j@gk3_x(xmy(F{CrW;5vhiZuc0Fta*cpt+euA|GGt<GFB7*p`K$7ju=6eEuAgHqIBs(tK<I0dy5=!hukYXhL&&)BhsYgmf3ZVzJBqVM*5Mk<gsJ0OWDY=ED((jCYV0a4gsyaw17NQOU;0*#!k(f4a^I+An`i2)D;4cbMwd7hfVrlR~CH6r0l95TW+vZh|bSFG)UPSZDr%S&TzxJqxM-Z4}&VXN_L%iMI;w3?z4Uvm-}_GhwE(dj%0c-AD=Wgp~2{X@<lC`w}*PQd>$v&2vheINH2&sq3#=RCgN6A%T>V14$IF%(~4ny@rl+H~ogdnlC*<R*?n2;QC;`2**<LlFMLG`Ml({dW6TW7#Z48fERA{RRuBy(Lj4%%2#@v;a<L>~tec4#S>;C`O)C0qECSY+C@N!zwSn;P1&fR`g|C{Is|SThR!C@onPEqMUGZ1wzIig=mWfSi;V;^%Ui-?kf%Sn%<93L~ngh3I~9F4c8Dtp6P%bWG|laDT@hb^;D+BecO6ZuFPEW4QG)}i4Z^4M_21yM5No(^9&wAOH@B?phP;e<9BWOIuyS`O<69Xs(7f!xevc>F)!~^H)2Ea`bNt9ESbk6y14vc(E?NuGYO&xd_vETgp0MgjL}zj*qRa=5L8{W7k4ZUX!1X18`G~lKT5w5g_uOqwrLhG($rD5g=_cA9Ob<8Se&Z*DR7DJFhTFg#IihF!)r1;;B`-^zxVA#N1Ruftn|pRZ-kZ@f4@u|b2=3LCwPz9-nm*?^rjqcbZGAQTY-Lt|03IwvhG-9-`u_HNtlcICEP4$J=r%<scA_6=MrznFq4S^sV%Q2V7}HN74i=in8X2|+UX}HloA#GhZ$hbI|F6a{ab>0R-~DYO;CAQ4tJ3KMiL%9C2rsF)Evp<w_g9bPHbo~fhPnGE{!nUW6*uN{9>vr3)`_BS7jtW<VdC2noKY7cHn=>NfPY!tueq_{hHtD*)`a7tqNgGQ7_6GbeHc`PzMzQn5Bp1^<jv6Y8b+p@!)I$Pb?}5G-B?D2tGR;+AJ)?-;kN$wjpj$3+Id2dT4zTp$XfLZRV&UsjFV%RDmR|hVazU|F6mN+=RVr2iM2J{4~jtA2YSf9B<yNG*cv1Fq`J>G>`}`FYzvIJqYdDVq=^QW+ZO$(j}IX#y(b+8VWyHlN$D*un|1dxiQo|fIEvL)oS?Kh#UJOsvI#4w={<*m7qSjdZlQxZF8k&iefB@-Y_Mt>rA5x-@dmY$ST>}a!i#6sA9;2onyyB$*Sf1-b5sVi#t7ANw?J$QtT(Z!?Y61Xkr|nLqip-eh}zrj{HRi%OM4-u|+`VoFvgA=%<ZpllD)OqKJMmC@?!2h>vM@$_>`}&L&hHR)e1%)L}d-#*7N=Z+d=xpt@2HHD13l|0+ouIYbwUubAH99k<@??!cU!fk2h!$G1;in2B{TVZVduyJnHVBT!}cL}Tr+G_u4$+L5Iq5;Qn6&x#8+G9@#Itfk}z@<pp;{EqMIGISF8h`B6cL8Gs@N$>@AT{7=*BaFIi4iN*nVcpR+fF}i@rncrb0tFg?<ojlw^9urhLp^<nu@(;^B|#tq<QotdpVEd1<oZ8?mGC(^KeFCN^7w|QPbp(N**7~fh+fOgFQY+D9%6^y*jyWVu*T6$T?MLa(3_dUaN0w_o27{!MZ$ZTKGp5Zp7&hU3KsepqgNDBy{hhz&e#)WXg?p=bs%s4THY2zGe*XvXIR>9)mAq{1Go80BQsOW6mXU4iP9jot7NpIw$q|MvoX9;N^g{(MeaDbsHT?Vi$Ka$A)CJA8ctDY3FST%4h)@%B}dGJr#CvFVdYE%2I|=I5u^=gbvG3*&=U2_q~_$Jg!5u(#$>!{CIS}o>W|uUHXbk4GB0t>7TFE@R81>bOwjQumXzNxSK^x%UnN1?chp1x?Hh!W65#-tQDr^!o&k2z;|*T8`((X8k|(3RYp2XS!SbQrPxl7JwbtQdmU>)N;}2TO_r@?~NgfEq02HblF`t<rQ?CqTVG4K0ESSe(0aLk!QseRj$HDQ73HPxbeY0I5Q66kmD#b-1pqnL#;c83i;dRxtK|!NEnE{=3ZxV5&|8UCvlEV3|=DsSrfZq4)7{RWMpiKN&h9(1QIzQqr9#i}7z5$S^@eHHHP%hOEya71ebdZO19ZR@cH?we;fevis4TS1)jTJc(3={9Vku{zwoqA-Wi5(Tj83}g#$}mL)i%Xq=YAJ+it?JC)+i}!ernKutBL>FPNQGk@>|x9mNkaO{gLHuDDO895UEBNCCI;)V4pZy|<uBsV)SN{KyN(D@$QaL-X^62B9^ax(s<%=-9gw6>Dz1=>k-OraRu;I1LiUDo(3%yIG3#L}Um{#TU`>exeo8apXs5QwpMywR90Ts36>dZd<VM0(wDFCyMvjn>f%k~74veP5h^dJJqL9;X5t5|TV3haoA8GwzHY{s(q)D&nR(h6}X2n}q?03}|kB&qh6+!w@+XO8SO4@KPePsRc35MV@u@1o5V4d-UXC!@G`s`=vKw;wy0V?e-g^8cu5psX(>qWYWpTmk?ZOtanFz%p534X%Ed(ZG&)0zj#k?vc9%>_zPAx2vCOqMbdF|w-6@8NGN_h??*t(+$A$A7GgpLKVDVrF{#=^^dk_Rl>P9&?tvw_zid#EYUkgzwV!Kq#(uLC4!Ok^!%t*!a7BSuqXwDY39aKMieu{MWHJCSq&dek&<)vHhm%6`XlxnEQ9-+3Z6Q*cn%D;XMkP&_H($6!<G55=7LYGePk_`BwrB1Q5LmO*dgWLc>dd00fs&zj=r!aDJ?Vv5TR}dX!=%0y1kRFUs39m&{Zxgi6b>MPP`hn;w)!^F5RA<bRbU=WtybIb_>(?1PfE{qfC(gq-xD7}GVdwF>lj^jUm$9IB)sIz_Sxj+5X*!}7LWyw;+{n!?4)GfAx6-y9oMAB2^haH|rJ@Xim+#ZSBfdzIztY#ri(2&)8k&Rq4V(gqG#C7k%JK^*5Pox({!)qYT8d(i;UkUL#sObe15utPbtB+P}BYdeobm}z7bIl>V%+Y1p#-DacgkB{Y1=kG(ahB<BBI{SfU@^RW|B$+tBu4oxT;~~={=Xa%9CAELHN``-Mm5kLE;Bth8C5<Y8egs}u!W9@?S>n5u%{%xK{1>PdspvM&LUHV1-9ar01Mu>^F3T@pi!6!kc|TxFo<Oe4L-02-8gI5^g^`&(&DkMb92?J6Z+j;c1V2~squJ_JCt?d8Q`}69fgp#+!a^Wc$zR2hRTptU@{wTOJ$5(OsB$?nah1>&t3BV4LI%CsKQmOPZ?M36?njN7W_>9A7`E3VE`dI>545tMLTkh6Sid5U%lSz*oz<Z9b)vvtZON8Q6dWd@lWPm1oP4E@#%CBPG+U9~cY9fq9gv$diSVHPPC;l+%dEN*(+w}EGc#*Iaw+#hA*ck|B=+ijp%iZk0OMT0X*JOPs1`|o+dV_}cbg-?PoJ3gqB6RFPXCXq4Lu+dbk;e7nCzJ6oh&DkA`|BOw(tvzT6<OwMFi5cR#Izzh}2TrAQBgZxD{VQ$#IM(JuwYvTz90Q#O?Z0MT{nqD(eKA0dsdmb@-!cfE@M-WkdnS9cWB9S|FQd(}k*ZA32`>l*(&ddImSzsuRMZv=@xg0kYkQ+xrOd9Z>7+9E0nM0>(n*>Yanp0El^40u_U)w}8iHQ1bXNz_}LtL2#K8r!4JBZ@?=#8A%{E(=3*71w#)crK0y2$Fv1kpgrvn!}bnc>HGs2T0hn<LI730Mx>j4O<(t-?Nd$#bm%1KDp&r&VErL!{U#!{y7h(lr`qD~5$tj$z@J#zig*ME<7+r1f2YUE8IkZRlGMdke12qMj8O%!1tELOInHBr<tEGj;UzTdDd`zA+eoujPRGn70EEmOWHc9mBS3EOl2iI-pUoxy@4b-zX~6@lj6qjcft~Nr;Ygi|6)_7}j|fj5Zx2o!Lu6RFq$rLLN7jMJerKKS#87|Ow`}Zid$rh2$g}%6!g=VZ%FYiiyVR_6So`elV=Yq`#6JxQiFbS9g2tRgCQxQ7KzASDx2iV1)(@}X8!Z?62BDS8!ljI-ur<mipjS@x>=YEt`V@}KEX~94F1G{3H)lUl=JX0eFrtbJ`&?#pPBR>|Y|1a3hu%-+H$75_seArf%FoKzzRu}=D5Y*f!<3=E1sxOkbbPdpW=h-8__(c$w|PDfAy-<io41foISI5!f#nYg&Na2kl~t&)lDyu=xAB07Fh$c|3R8g`R-;oy!=jiEa^Gm|@>p&!%}#>S^{=xq7^)cN4w9abkOJiQh=(*L3hylUjT#+a2z}lA(YTF1^JZ}oJ9K0Qu#Lwgx~4@>!l8A>CFC>n6e>`r$BLb*{3NQHUIfvWC--e>P98IOch;Tqy(@5eR;c!`Yrf0ALPr0F3HpP)A(DgqJ44uh)n^V`-fPhe&`C?}iXnu{VhFQsC&L}2*Ds0H|1E?2yXgLF6Y6J7K=j-*4Pld>;i)LniqYBJJ>(&dJ;)Z6KPS_*vzXeM7wi{j-tW&|2V)_*dURst(~;0`LLKTX9ddK(5E|G`naPMcT}vP~>Mp*G#V~-a^|ocwi6=(}&ah}&#9zG7=3we};fLybvF$EGHur`jIlvO%Fh`95ZA6k*!TG_`OdCs4pjqN1yv)vNS^O(8)>Fxr*V$EKv=R;GU}_99z`!sd*j&O6rikLX{|@aWRU2!-KIT<18^4Rg3q2f5_GaBC|K&cU@1&3ETnf#mCYD{woP08!_2H(Wr+=Vun&`c&=ir)UY?D*>BU4s%@tD~p<6@uUTvc9aIH<6GDV4lMSK&yn9`Zvh&<4pw2C9XEZ<G;K6mQC5UiMWdTkMrVH(_*^Zd64EPnQ<Db<GT8!`<DkJRvKC209U^AB3&mZ29zq|DJe^n)sD3Ao)o8;lOG4&1RU9E#d#+I<0MG`IP&)N(Wn5Fg8A`<x{E_jwo(s@-(8kH0B8y{9Q^TJz1Gu>Nj|D5p)P=9<`bb;?=I5*jP)PD#%&#Y|RIH;?u}<j7}N1EGZ4oG9uM-?JU=7Ay|CzZ4lGlVE2Zhwc4P4(cEC*gLt2^8M3^y3k2^2=vt&~{RaCd0(8}!52BRWj{BnJZOyD`(o@YK;bx@t79A99G3*z5lG1Za$TuZQOqid)Po86H&XG-K5To++F8w8y*U4ZebWq*|$u$;mZMWX}!lG_jiYmK+!h$J9XuLykeaaIPyYJ8?Ckt;xYZb@irfVexX0ngjagm*_VukX(dO<V7WPYz!jm%+ZB5i06fT#BW&ya@V4AEAGP0FCLTj9NFIS13qopaUjh{BGa5Ju8IGdP;}!@J2ieZmiI6Y3`Z47Q)5SXx~jRn3M4wH)7D$D)y!zcDq}k9mksAx~bsZqL2Vdssv6!I05PxH#;ajuIA9^n16?j$fp)?mITk<dJ5&s_hHdrv*vZA>jrJ13Q?lA3D^)rLNInsJoRf$<AU>f7omChi8W~^fZl_3nO`+^d3l-cs%*MzR9Y^?Yh`e+!!uuU2+_*r3kflxknKLAFaur@8A?D_vj-fKcRK^`Vc0fdEA6mb&c|&*)x6Q;@9A{!%Dk=H2Sd@3m2GjNlTjBm;BbRj4kKV38shvN#(%yoLC2JaH&|b7{>uQNS;HK0$y%9&2)aM;aHPimzHkNtd0H{Zk4`MfuoapMecMi&4tL4V&nZWbUmHZzvKBQ7Kj}w%$wbad1L6~fpJ<WA@JfmaGk3-L6Pignw@kDjq1<phSzTz{<s=0j1X>tgd0$rtuVWwaNg%!BR%d~S80>JpG}>y@RG12uj?*pI2O>XU3U7MYXib!C5O;tx)KE_StN&XSE43G3$sMyLvt3(qNkv1#Lzw;=b+Ov1`<0i94d+|V~$4nSO)q)Y@JvaTqfu1cN~xCL1qS#Kah80sBaQK)sBi*E2Eidftp~WowplKQVKw*DAf;eF)GW&sC+^0^a{y(Pt4wMfc9SA4%_ddy{aq6=gN3R_LBeYjR!lje!i(H6y?26yOnlb>HT>x;GB^+^xmZe;t=n8%)r$QzR*2c)q2{(oV=WMx|TgFI$+iGmU6;>sR=pnKRfqZK#4D46PUrioCVVLg_;#)?N(aY<>Yv9V4jAp_mjlPvgv?FrK$+vq}Jbx71>f0=sKC?N>uW(-H{3VvF6Iv+<sFMtt<S^72lBWgi}~0wbw{I)$}JSW}PGllM~@5a}4RvPOxVL;tgF)>hcvtjj~q)_aJU`+A_%Yc{}GL+_*|1e_W_Mu0Z6$xw_>XWKG8ZyOgYQ%v$qD>XUE}A#r{eZ5wkN>DcJF$8|ckR6VT&0DTRo?4oWNWf2UFWyq*4RI?I(YhxIVMs^?y)iHUwyzZCqr^ju_H$N0qv+n}gmreheSA<<cvUNdzx4sI-lPzjlg!06wHy>8!xe$DZ#dlk-P%=lRP?;9UO_DM0tNW^6;PI%uJ{#&AV+Uxi3mYWJ<Y2qZY7F<`VvHy)QoN9oc$m?bgv<Sm%cnH&AC())J0c!<&CgN`8QcFlhxQVXNNVw6<w=S&t`64grxg~#rPTU}8mHamK(AUNYb;ZAjws<7ad%M&1V&%sy!Jf`2W2MLf7R`?B=(Wm=7VXqy%VUOnw3;rM8{PX(=^lgfV_o%vLL4lK#|cdLPge=IUCDJvoyL1v)vq-e&L6g0f(KetB)r`!V6x3WEe7WL(mohNK+k^p`MP-wo)4Ra5~^3C7gkhg6#)9MEq8JrRdnK$v#D!#A-*t%UwH--N2RO5Zv!V{y46XnH$@n`8GPIx&}JKYgf#fp2PLv@h2J%+B`FlU>52aKQy|#gL*sz$(^2E;5;We8~<{D9%noZRKpgg>N@PHLirt{Fe&+7&!r1M!LLeADyOWKl;!l+O3S%85UX^rbyXN;u0-@N=+uWC`-L4at0;3eT^Jo%0VId)b9ha_;3>W;l_Uv_>>gTS8BjYu>!Mh*$>2lZC;PnLtaC5=cG2YU4_)9kHVF@f;0?6?4*gqJzG&;X9LY!1s<1#$53&lmSC{5nUuO?GRZ#8iT#*}y^k5iN_yiJhixx9vV1C1xM5-)Vc)4F^#LVnMQ`V;1ropig2gnM(dMm(}<hWp_S97D^!qhDF$YdC-9O}9kW92Us2fJid$a;Z9xT)a05wJ+$6Y%SjV7X#hy{&qqC0KKZ6__^U9(sg<4+}p?1BxJu4=K9gBe1eh5t@azbSPP2yDu5#;B1naOrfAJXkpHqo3Qr^Rc%Kxw7-8}ZP0<>q5LC!6~r=Xo~f039N2oSkYkljVSS@0UCF2aR|f_GtGffXgX#jS|AVe?2?MM3?RmkTKC=c(R8q<pIeh*ZREm+3HM3{m{3vUBrpgpQvJ4h02ylX?v9Yh4TeD_wpPjVyzF_WyYM~_6_R>4*My)+E@>I1p^IQ@~XgcxIc>&)?Y{-0$2@8lyYaA9I58iLljxcU&HlQLRB+D#GG6;d5XB)^ix`Sn#0wbAjZ}O#uW%Ea+*(~k<7Z=p(^Y(&5V12%u)~zsFwTO%`x^##sT3tR?yA&GQ_x!3KT9g)dV^yYfMa=Gg&QIGVE^k~6mpposK)z;+%`CSEJ46{$yz-i2%lK&`w;jfgj}r13uybXcOkE#2iI&fH!Q`mJL!&Icukd`Hf(LgC8kZU9bNMa0TW*2Rq9JRVC0u>kJLbsM#vvimH;TRXhVA^Tr3*p=hU=75^?VUW(zC((#bkw5FF>?9834vlMXk=_^_eKh#so>T*R4bTu;>6*UIZ*I;_;<q#=rSRF&J2bjYuN?+*~Muj6?81#(`gR0q(jDjZ<3|gZeu+!49*JJrA1`Y4>zI5BaNKmrH3|HUHpR=_}TS;26ayfax}|qvLvo_pG#c;i7L710R&6xu+j$)WhiMH1Z=kw8~94>9afR^d20_6r63I<b>5mGhEIg3+v$JtiLSqb6>>&gb-y75iF@6tqLg6?y!>T3wKC<9|e*it}|%fIDejRQb~Q~JAkkF7JkKZ#y@M6Y$hs{x$*))%vGSKky!`@gx4k##acNNj1&HZ^WoGg23~^nkrT@VfG)X^hAVOrp^j^A*?nP`53)df=V_Qoa-B}=qaX<IL#^;*Yfr85MpZ>%OZ-_k(ehpf8}c$6@Q-pddlPa-9~dwl7Qp_~Xpq)|AfEyA?sZu?CRLivQvLAWa^B{!OS<DM>?DJzXP&^~dKuE|zBzEr{VBD0erX2{Op_dB9xve-v_0J{LS;(u{9?NbE}Y=2Ll1;^LzQ62Nkcfx5c*O}+#9}J%~iM0RVm|ga0aPsruHsZdAq9Pro=#8hOeY?HNy=p_81Pj0a+aGBZVeSQWZI6P(`&8J%GS4uYn*LH`|z|q%K>dNtUjC8;Bo**sKZsdAw4Wwyg!nJ)AAm+<dU`0?_EYnPp8CipT1wEe?j5@Es+gFc{*yt0<H@OG^&!8zU2~7_t2CHxL{1pxcGLT=;ys6_=N=z+&4~2wKpCN+?r`Ae{;W;(wCWBwXM=mv~gRG)31mD{aqEQ)7mS$WxcYMdqOSv4!(j4TnU^sHi^X^D)1wabJm=IM{DtzXZH-i<p!MvlhTr6%A!wNm}LLZO7W~`Z6irm;66}R8X5=omcVBahO4r%4v1T6n4^ocY`vN0vvl=@1~q6=JG-R@T^7VPp*e&oEH9lx(SpOI;zm_95|O&Ra$Njl2(NOF&!|aCIqHLu<t_uXTfKD6k9p}Mw@N&q_88eEpkTuvX&0KlX>Be#qL68=`pj3;Ju(y?nv&cQXx)@Z6d#yfAe?Zr&JXxH3>hc#2DF9kvCNp;CLFckgt!}-4M4Dg^X_g*N~uIVpx0dJA5^ulrOYUu}X>Gdn$p5s?;6Ps9fAv0+Txg`)X?!h=wa`L5N&JuSqEmm?XtD6bS&SwF`N#0trcQTXAj7f_Ci+)&tVDV2X=>&EDBi`)z1LPLIp`#vu~X+kR^~S*7UXi>qJwmLWl@izTaJhJY;ZvfgQIYeB<07PAo;+Q@m*{0Rw9AAQ+1x2oKmHM4wH*BXwJSAK1|{sp~khCn+n+-zXiKdH*}ogp3ec+wSDUx&-f!~_Fbstx2BVDJQhyjhjifI^yniuU2O2Hgi<+EHkBN17TX(RUf5M><-3^2H=K6nWZ>43X)&ORaNsaZ2f1<uGum4;7L#0xTHyDT8l3AP7<B_rNWgtf4eKujI=h+&%?lHHjt#PbJGgI<XOG)#<2k?EdN$nMBSwSbKe>K|n@+;0)`Dup!KWP2L^}ORPS&%7nlrn@_yCt+#H^9UIVrU-D3svqvnRyjJ=Ob+!yIi%)m4S3hchDD9nP`!<B!d86Nj6Z@)rJ?xd!X#zlmuZxZ8CPmdn!uw6!kxiv2@Bs?`*ueGj0<6~QkgINNGaQ_E!%F82fqK+4I3UnmRxO*({0kA2(76Lji~(JLR)&Jx7(N3_St-Hqqp-<n)sGQ&?4%kUp^7#dE*+oleF-VQ8Uk>32?xXI*Vuwx&FMO3WoIQefuFzm?=pI1PDTUT*eoOpf)4Exkz+?#zJdi3U=W&OALXH<r<l8^)8vMz_io0<?Rxa((AgLK4Aa*`0(D9Fl~U(%UJp8m<Y@#Q%fryUO+G~|GQe4YdSbM167wlI3Z-`V$>p(cqKzFd{geJm84zlYuIfD!CSW)#ABoHcnh2_(K48rkTCRy#NN1qJAS1u&Gn`06kKNz?$BwS?n)~{%GT5siALwT1Ve|ptDJBox_`Y5X?U|A$$Fri~2=r7$zC8;Tm;S3^(ecP_B7+`IH&Doyevpv2TkxK>#*Xdrk>Gec4%J$c4#wIEi_VhSALx16$LQ-`?mr1{WwAs$mJdAx$bi*{D^mo_k<7NZ-TpeC6i?syoM0hZmL$XvaJ$utA$%{s*2urg$gF-GR<M!7p#xnt<=hA$L=cR24YPPSgmpQ3vS4bg<lH{=oLhepz-5~{OlQrrLB8k?4W8U;qH19D|5c|G*9Ow_ZH1@|;(uuIvxtZa<te`(EOirrGRifbCux`y(h4k|Ax7F=e#KjjJ+2@j4eCMUag^yDtzJ<~onjy;5%x5h0o-<2XiL`uiAmbqRk{7YTNMK2R#hfMEEv)=RY+=OuJ!jwPzvG%+5$>a-#q&ah0ei2dmwLf?Pu`J)KV6@wRaRT)_HSx+)y}Web^x;T;86r+VR3<W=#w}$j3dvW`n4Y{7PX53^5(#N8o(|XQx;<PdVW~Q}T~4`U5U~bXH8lz;s3_&4Q^rH($IUD}vy{DRLabmZ0MFu~QrvEX17eQhYM3o!N2}XV9+Eg&1dB13PX4&S^3^rM0CQAVXAU6=D<<pd*CtyM!u}RGry@b(&>T*2pEph-p6XqInOrHz{Tua4Sg>XIjcPIX#<4M8^msQ*4I$u5jIF?nw5du^ni5FCq$!#$PYH;wN4PzmP@TYu`e{&B&9FD=6>)nc_*cNX)3cO6FyRyAvT61+<Bg_;_U$oGNE$rV-z38vz1obRTjIXn;`Zad+rNz0KiXIyk{*8Bo_reh>;9U|cVjNz|5qF+yUG+mHPaG`luBo3(fI5`k^0k@QYM-TJ)9*eq-qeZ?UvxrL5mE$OtUnWVxN5(teV4StifvocbltGGqwS43Jg1HF$V3czhpc<3S@k~%FS904sHce$Xrc5*8xKRqxtGfnfKdGiq``Bv>I!%z023@<gnO(ZhdQSCKtbueDl#g+<ZU9yZUMjd>Ju(Q#T$p1tI@Utx1D01jWP$rDaen!P2Nl`sY_)2q`5$O$OcMcykOhX}<DB-suOe@$GPfA_U&4#VZ%PPtD?W#i3kHhWlT$1rxV$In|ex@L4X(O8{gs09x`AOlC1gyWigGJq-IFi0)s)!`2I2<09V+_g?_zp;fHINsnS1}g_FSkOB1Tj*Wc^~$~D&8s@<L!8&)cPlBY!L$D2511cN^Ug~>#P5~eW*Y=^8~(RRREQBn2l0?9nqyK1!vX=Dco2^w%Fyy7T0ROAYVx@Un`PzO@}}HxD9BH-<1t$oJ+;s*WDw$W~_Rt@JA(q!uC)qk2Lf&pQR?YXZ6FjOTm(oJ<xIkFBB^G*sK?i7gx6hqn%P7ZVihSq7c4hknyO%07L;cMpXdCAEQgWbe&4i5O~q1lSVouu+T##t3Ui!&OtKg3v~98P?}<D7Fy^txk5m?Ti6mou)G`2L|)kCO{66>g0i>+hbc=JS|plRbshmY2L|U#tP%V0#Z6V}{u(8vKqb}eAtfnHSw`JRv!JU_N%C6@=QyPyNfqTnmcFROGpec_rR81-zDJ^;j$OM8d|Cned&CtvAaT?I0F0hGR)>TmLJEWMK!fO`fo5R6(&O`{i+w0QBQqPRtZ%QEQl^wrinMYQ*}g$m2S9ZNCO!c(0c8PBS+f}47!M;_oX^8j=An3a^TxG%Ig5GASZ-|G&})P7eulFy9c7{FR2dA!ul?p7+`TT>8$jeeKUC<u98U7;ZZmca#)X>fRUYdzF6@Qwo~U^mW)pPLR~uuRqrAPb`#Gamb9$I<3nx(8t-A||qIf9gFh7QKAZIZkhT|ITh23#;p?hb)E{sXO*3OLC&F-&L&dsn6@C_>zDh~zgK@JDzYgU8dC}e8DWD)W{1F7L#cTd@a0+n*BaJOA!e6`q1rmER&w_^)CzHw}YgR(qXe6z2L+xj_&Gye{wW=L)ox7ReSLWhuj@*wM`sv<CoL?=0~>N}_m#^>f|Oe4QD*uV!fj~j~_cG!%)RyrEJqxQFb`PTVnlW9?%Gv5(nHURV3MtS@8usk>!O$Nf4v9Iku@8t$P1{wemkS>*lDxX@IE>s|FkXtil?AyK;;@AYlShh~<bT~nN-L?#6fJ_sKE8spuGFn0=?~5Jlr9<)zR<D&#dHZok%~ScGzPsnpeHprS->1=iXN(%X8+@KDI>@?GZ)Da>^(Ubb^QR1%*>A2ghuIyYU4}QB{Q8NQ^uBvzb*!r(>8aY|$7z?nDRkBp<Ive%7#!=P)Z=SfVplgU$KZTsJ-+92eeP7>yw)5|26FGjYIQtrHsTt#!uH5!X6y4c8;s2}%={*Mzx=8$_GY8E2VLVde=P?XiJT)jz2?G%dX2>7&NhE{<i0qy@9V#13|sdEy>aV4l8IBux*7Jz@QGq3`M(O^DsM*H2$PRr>%Us=>=<g>#x~mT8am_Hymfl<G5lxSZb9#i8~+#>-|Rug)oT@^xGH4r;{+7T5$WP83!nz7D5z8$a(NU~JfBbk03A+vC?Ubm{q9b?traO+g*UkWtaSUWq$E9bE<0_@HH`b+k0MoA9A2;pF}Wb|Z~xYGx2_OWB7lR5$MC^`q2r@9#^}7cZgn4XqqABiuswB;UGuxpkpjdt07Z)rB}&4U`^^a7#~W|Ec8Ipk-<NgbTEM&L?$bHrgoL^FeXDOXm;wl<{q|Ra1(c{-izyFPz&Qrt0Z5er0(-!&2bArrGc=gM)UzMIj1a;La}R8l<*JJ`J%25>WYlOh5?v5JDA6La%)&+>4s-;PBFz_%^iC~|%Fw+Wb7)<nMG_HN(!^?ER2333VrptxMxy>6i7XKjqnx`c(KY&*L@9Df?&)RZB40!%??MH4r372PWR2NMeWOGo^`>;Dj}F^zT3MaO)~Y<M(*aGOMgU}a^%#j_dL87hklfhV2o^$mQC#~lr+bl**QH~ca>{GMCLoDK!!=#f<US;qe%d5Wqz$J*wO8FJ|1FuN3ldBR3`_zDBslP3YOpaNO-cZWaBXM+BO;Q-G$aSjJ*$UN>K~J#Yp)Xm98bjbo5$A9ImhkyTG-$w`?efMI%Y9auTfIOA>x1*=glvak8hkHAfZsEG`YH`7_e=y-C;N~gmLJsojS;tsMKIAWKq(B95s0|*kWO@TpVO*Oo*QLl&7q0YBY+kSuWWoY;&j-$Of0xC4m^#CI({J!9EnjFb<D}ktn{+dnxU@G$_gCXF~%-`fPM`LuzD5Bikq2XZqM+OcH^JE>Q=A{<yF1QYSrmyX^nk?j+MMe_FlJ@xc;oEPk%@C4rvXK+XK^qP7*AE_YLo6}CQYYj$tYTYqZ9u2><8VcQ5J<x>eIi>}X`zdPmAAJ*?&tWZsH>j9xc_YM04k8-TEcKbam1_TM?KmZ^b5s4!*iA<h`aUlBv-OI(+BG&`x!yt(e-Oe>Jkp{P+%Ysv!qlQDj$}Dnc?}s~T%F-u>RZ#H)8fCbLMy7~pt3n=F<WNr<e=J$l0Oc}@Fxm;f`Km-4r>-WMljx@<PR~sd4TS6}6zy1g3c4t=71yDLy`C3oRWXyuMu}vBY)Z9E2B#9&G`L`4G(rp8rhZHI+gVV4j#3IqLN9z^xHUB%t0FylGsyY3XH7}QcO{C+NS9u>nnJRIbgEtC4C}petbj)4zmi)a(nxw@>`x5><h`Ip<a|tZ4ZRVCRJSd}BL>9>uy$evT&9jE;?8?d@^P}8KTH%Mv*;Rjvs1K|*J0U~Cu1&^G%@5rlo5jjV1*1@$n3|$FFNCzwffDq$zVvi`(juA3IUtfD|Y4gtKe$Y`%xQGhBib?A0p6)D)4Y&)EneJ%{tI%hBTFaEIMKoR^+|-idPOOR@x?ON(@B{{5F@+r5tgRi+56|tgTWZQv<k`_kIlf_`^*Gjewj6Fku_ILg^5Cl|N_YBOn5!A^=EZ0slEG^Cno0SU^dArRRhJqf<1lOQ(zjCPD+{p$HP>++|SYq8H8DVVybAn~MIPn)#gJVXT_(J%4{r4@ZuSlh7Oj2}^4uRbUNvI)oJ>yM6%D%OeUUaG%4}Y&mJLtn}V<pFBF$N-uS#`}tWswVF)ameoy%@&lKzhQp6wc%GwwqU*Rmi|YKp58xscO~>Iu<X!gfkp;iElIY(s`0<Y-KLnE8dsj<#7nIB}N)Hn}?s`_SIymgQDP~%9v$7OHHsUBAyP9tIwcN4`1Nc8fqoVv&8bE|7g|hmNl-r%PzE30=k$t{Jb$+M_1D~LXb$T<=Z20X!)AIIL8c7QOmiCeYVK{$1#Oo&2SmOcxGPO1FfFN;*m>EIjA0pIc<hR>HJ+0^D^_akA)%t9BSD=*a=_+IHNm#kkhh`}PCrxWodl8;yixFv0kKv=-PBr*6Z=O+Z{=p4VRi8ZwDRJTfav?`dtG5RxYcG2(WMI<aU(D?~uQqGRnm_r<A?4$Z<rX|ap$AKT`=zG)$k#pTLU*ixG)T|-0$JgY1Nn|xM=PCW53IRqCqxhiC!k16ynMl0S&rVZiiMf`RM^iTTa`OY!fwDV7a=O1!~j^xGv`nakJ9b2@_*_3Q3BKIv6RCPlb0jP(yKgydBt67<e1iyhK|+PWeIf~+Idh9h{Z*$4?ErvkcHe8mzH(`KmcaEF}Rqf7l@nWq$+H{x6??es6n0|KX1DX!9qhT7yn+fQ@`>6s_l!P$_@2&)^~KrRnl__dYC!rydKq|F;k3-qy<Y=YU&43%W?eo&x)eK__xE!?wF6+gsXb_0qwBiyYqpl_G((*`9ON>eYC*4p10qh=X<p>pjW!`lXFr-N6I=-F_fBLG?xO%H@2&NRv*iU?ugY^_c~aEKlRB7X?p?Thrpeoj6oYjHop$~Q$P;##fT!kGiNwte`GzT7KHw)4a>KfkRm})YN8Xe8M=$#a`7oUIC{{l{K{~&h$L-%JgfY&USkpTrJ{&FeAD=-mO9eGK(>&T-oG!scVyr$oAv4hC!+pU4cWVH`D-QD6#`1UNMJ>amKXa_B7^bLh`0jeNcsI@rRPnl(>q)xC(@yUF?yi=VI=Jav+|a-VH=AskQj}RO|U0(JdV}r&sTBZ(x7Bef*?;vq0k!C1p<r?Gljq+dx*-d@6^hr<jw-`Wcm@MD2MWGbg|=AqR?1eD{(E4!iT%-VSZ6hadgwAZ|F5Ug<I@%r8`uqij2R9eFJi+LN4k(S2zcAA^0^NHKA`6QPzS2vzj$E1Mn0n(<+hr?SD$W>pllBST*xUiUmZCt=mj-djS7K8?$nnT*RKT%ODf=r@jL$rU79W9Ce(5-4l8_Q5ujn`#AsQVhb>cqDw`|7%1Ni{ykAK>AHO50JfyTfeVd9Z1rsRvg~>ldHGAhT$&W$Axt&b;BkLCU=zpX1(K85tldfEcql}$CosI8+lF6|_#ge{Ek)KmlRH0b1+~byMf>vK(t`*xtPQmOr?Gm3p7!X=YwODYNr*8gF4G``mXdB<466)=WnOq%?@?DQ+g&L3>|Bf5@0h6n&4Hp3>BCpDn3@x#mI_AR5V;LTb=lZ56|Z9Bm|<Zia|LOf3^KzgGRQ@8NSS+J7}M|eb{Kcq^Fgx|{0r2|5tIeq{e*OtBwWaz_&D*STjEK=u}r$o+Rgf7Mo$$xjwW&Lz>7T~`-;NQ`G)xWb@p4Vc^xDhy7jgdlAC)lP%}w2*fk3OQ9$u$zwboe>9b{&Rzr~NTFR44Lh>o)P1woEP48Hb6b`_J@gsoG)QJ-FDQM4u4B^JBr*tc5fe2WZY<WC=Ly;7tOM=HTzp<w&F?hvKa+WxX=zOXZ^Z1)Gte$|l+Sy5BhQjV*QRJ~AYPnfEa0(YwH|E!{i$=3&6nCH!2H*04D;9iW_{zxj3W-nvPKzahe)fWgIF>aEy8x*v^c;KQ`ALG04w6+U#^x@@(ZXd{@htWh4)Leqovcuizz4WH>fyvTW?wLy?6koki?foZU)w44{T9$lu}-jwgBV(@fdCs<at`;kZ+*a@M1_CA<`x`pDsagke_8ck<xh$&#hKWxwgUZmBMIugY0|#KgpgQK$QzRKXOF$!jRn++zq?Bu%{$!OICRL>*1XwZypGRJXDa?j2=UQ;R1&>A8ek{E5guRF{t)9rr=Y3-P>Cn>RweYR9OE7TMI<2uSN_V-3=!flf-<{BGv6bt%goiOJ{NlK0fJ`@pipr`3yob~Rz5Z~Qh42!Ors{Ax&s9@5V0AQv?}R+C)2W)N&UF+X#o=fxIP=RN}3gqfkYL}tj0|QO{D3Aku3hGvKmS{x-uOX*&WYu#5zEQI+7h~I!z_pRmoR^v8z%HZPrz(Rj4Ihl?qjMbX5`ot9Y|m#l8(mu}V}dj1Q}ZH?gWqfKj!${=@-}1=U{TDze%yXXp{ku+R6CWu-P?r#ZDMN<LpG+7M3Hv$+|vcw~Rah@JLQ9v8fqhD*79F<QS@nf|ww6w7NV!_i?BKni_3foN1#L@t+fF2&{cuRx;|$@7@z%XF4J{3d1h<W6cFTBJ+&7LnKsSSrjwU05~Im`A!wS|rJpiJE3E(VB_5Yz&1BD=$~&LeXJxMx)(4u%QYHpb3nmRgdt{xD4TpZtrkxudJEalEQmR<{BAaoZYI$ZolW%rtAdy!8&~K350^m9S!9M@;YlyIUvia=%C<Ftl<t3O4G?B`#L(RMBzm!(a-h94!4^c%MtnS=GJrC%W0XL5WKO3o3w@}b#KZOhE@kZDO|541LB0Mo_K5CKh%Wd?`;$hz?7)rq1go$C0}xVH!84e{Rze&UK{+N-QTO#XuCMR^6ulL-QPW6L%|4Dn<?M~s82DL(ALE|o?gi^Gy!MB9_pq_SXDc7*pk>F>Xo4j>N4ic=$w|pWmMzqNS@7sa^<}-?ApcF*HM94fFsG)7kx15K_LL|Ie1?}5S5bCz`HIXT#L92gP!7pE)di0X(Co~u}-zD8we&&n<JC*(a{oz-SZKeH9~@DeGdY-wfJu$arbByh?WocTr7YWprcCCn@~XcLhP}FeHcqnU>nSy3#bQ5`3Q1_-W%!fw$862f>K<Tc3%iQeJW|n)mn|i1~AzP%r1`Tu+-1{w<aH(rZ0BK<V#L*CXAmo6rkWDl{Dy^56$mOstS=5MKX_n>$=CC%wsC8->c8eS}L29{vhtV#5=YO?K>t$E%4|RCXNRzQ}RH>P)<X}BPluk4SFZS4LP&K_BGOQI#Zm|ZkLP}B(ItwJU;!tH@XrhPhOdA3I94nFH+`7{`7C0nePNe!D=U%TDL=4_DK`^+kPs5iYjb$tBw%7WY;5HMe#YaZWO5&LrcP0OJ<-_?K_WVfk%X&d;Eu##C`7cJl2}{=)>6KE`&dT;f2duTqVnViPyKpm`m3^7aO?~hV(MC?z<+D#jAuZ_-6GSG=2EwSv022%Xa!woqJ>&(VYt51#${mE}z(k4V<*7;=^0;oE%pem}L={1wLYBG$1Dwk30h8=5PvBfnCc;iRC^*DWms}g$4FNDSU9=@Yy6$&^4Z+Y*-gTIiLuJ6P`j@>HfCl?ZZ&0_5_GDQ%cEf;)Gk+0T~BvI{p58r%blDD3k`U_+t71dhs03Yq<4+z_}FoM|o+(a{n;kJ=lRT+gjHYYqI>SD0q+E7lKlo6&m<SAn!Z+;n`G_BuIaB>BaCN$-EO^zRk)63fF5h@k$UN)q5GW6x#?*#0b5R<)*XD`jE(Iuk%1ATSpR@5u~4hl^(|c_B;sEpJ>0;NCV~X@}kuT&~u1A?imt9mDL4ze=Kr8<s)n<9$g@P<{wK2u>FX_5_6QEPO8`~q;d8<ruqqe&27wEy@Vu4*mL3smyN|fcIrq?xe<BZyFcP>YQ~to{y(Nq1U}-}h(e-kP^Qzq*S?%!7Cbd`{s7Qp43tEcL>Q|Jf}%&1ASzd|^CD?*Mm<9!ErCokZ@BYT+RH%2MpHPN8kEyygg}FZ)m_mHQ_`TUYv3zNB}k8Z_->ZnbgI8ZtRi&L=A=v#bTRVTM@t0Bxu&rCk$E;gaW-8uaKro_#GJYq^QGgjTP7_9>QR7#4*fk43ZmBsLWXf8tNmD&1gHXk6IME3C<tK$vK_!wmQ5<<2Z=&T*a7~RY*NPu!76G`cX>E_tqOJ2Dkbw+oa9z4)W$OuW5guUXaERoC_|Ur#QnSFSA-UFWMr|^F^XPj*f!ma2^^1;%BY%GbYko_5uSP_T;G6$Rn5a7+@2-W1*jGD`e*?Z#r*%0$*RMn?I<|l1A(a|yI{G-1F|A~y6Bt^-fK>%;6hSp&KS&kj-M_2O#B&Sn2CZ6gqiZVRs@mmDHnM&vEo(KIN@Nmp^8s}xD4qaHc&+QY%;iqtrOty^%=jM-ui)SRK|#WL9%{*1>~nuI}LOS;7xbtWX8%Q$YBoGFTKUNl<?kR>{$tgUX>-2*ah$+?-{vfFzWw?Eav=1S^Qw{UFwWdwPNO24;%zB?_4Wc2R%HZshWte&Al*WNxp?LgyzsClSbi6^pGw*LMi3I`wvHiT5yqXGWG|x6s*tcfp|h2`ar9`?GZ^Z4r}F`R6`acb8=9IQPw%6v@S-an-ZlFmFlnOK;0xT57(RZFgPRzal5R>gfKuQ2G?(0C|z<uEo($p0>T|&0K#oY^F2tWbJAg(Fb72>HQS4`X!Zh?s0tT#D0b{Z1z9^y;A=aaA$=K+B2V?>h&jLnQD8gCULM}yN*r|7H;F9JRabr63Knl=Q^?{^$=4B)o#ibBc!HWJi*li!ssVU~WRs;rrCtTRoU}D(r)2f+DQX2{np^ao2##)i<Vld*W*~gnG0tmqBveQaWeQ^d<S>5~r{Ng^*uQEb)!)SR9X<~KS-sz*xUYW~3YGN)Mu2`67pq@;U@`6r;$~JNioyoWustk(YU8M=e6G#`vxS&V*lGl~Qi@2~G2VZ2ZZzIe*pM#A#gI*0V;H!E;*_GsO#)0^>4HU8Iw!eKbcv=jC>ezW0I)$K7=7+cJ8aNOeF%w@<#Z+k8z~RPM<5;b<Z>GHI&imy&q1l$2mSvIh(h5{vm;;Gb1J7bc}jVcWEJ3LA)o<~xZ23(!v8j-Q$K47sl`4Spe+f)N)mt&d_4Ba0igrxBElWL6CNiEM<)_Z4Gt+UpcT8>HoV0fe$9|WKR=+2<v(J9Wt#DQN>P~@i{OB6!)y5z8whjX{(J)BO)`XPI#<X=(5K}Hv`CeMf?tUi7+mbk*CBar#7V1SaH=g0{aMwh^ULDsFsH0u=tPLcgqTjqqvX(fM>3hl<er0i2SRKow&b(?m78Sn_cFehfUQ@e5#V9vwo|oXQT@5XrW(Titvk}xOg>#lIB{7ZIb<<``_)(A>OhMORaPPh(VrR<euAN(FeD;E4hRZnmcgL88!W_dbUL^2E@Y+892#p?9a2H|Bf&vIzdw4)z5Mu^BoB&CQYmBWrZ@A!?4<DKNhDHl-2rRx&ozXeg9}ua5tDMXb|!B}k3$2Tr^{xjw`K<n{`(bpzK&BMh-!Qvf?xRo8xY~EJPiWmejHf8xEY9aP$X=13t9nd3IrFgUe@H;`F3D0gg+(V<kw|@3IP#v7tK)RhSD2ndVUk#60_6%fD|U`*K32%``ISHX)GoKZVKXsi@Y-q3Fwb$$Q8KV_ULrTa*q0Xv3Qg2by!@$5%mneui6)4kPe#j6@$+|JU^*ADzL5zNfOLXxvmu+91z$`apeX~6f&&hW`f`BpgUF<B<DCZSHP+3fx>{U2~)99x>=?yeyKFb=OTpZjXFwQ!)>*JLkO}i53GU@M7}vLm^sfrFg$9*c)IoQU6&O%a1#0UlJm3-NW18Zc5@n{(-fellfTshqAG%cPOaTv)!Jv`>+Z1xQdmF)aj1q+EXx4OxjepOMS(g!-#qs4USPz3FC0*MfIo-xqgb0_1{sMGU>{A@+l!a=8XO(937eD8<1{tQHOS#GJKSZYeq)Cd>4F>DF4wN=ik-+BjQ6ks|5-YRw4MN8(P9k|gS2GCW;Ad(MWk@3G-<H!0Q+4_B<?7xD(x&c{Apdu3S9sVC@f@zm+llyzHwV-KU}N~E+Ku$+x&x}FB+P{=%M=TdpNy2s8_8{yA?Y}^5YE>!hKBc-AlUO%kr7VyZu|H=<VyI!5jTpoLcZHb~B1o35cU1uu#J=RY<GseO;+7DYJfkP7Q2a<7~q~gT@etbA`N(_R{LG;|=s|;^XJt)FL0Er}Dzcf~EC67^lP-1&B^&ImO3bOK>OrW>7S&xT#l>fw1Sa@HL~mri<uA`X`A=AV`z%(E3=%1~}9V8e9G}1-bHA_u2{DkN*!HlJ!Hk2dbF73-TvUoG>=g21&tsGe;aEC|vo{m#Bh<@tTuIe}f(=+@G!sdI${|{?Hp=mvmqZ2(v>yv#YTCx&)rUbSnzPUtTN=^B=qc;n0-}1I7q1E>4X^&i#(Tx-!SBj6mI7J$-1P*RX3{pWHt=zxZALLb2@KB%KMeH76cI9g7b+NEmgMkAB+HLU2<_^z8T3q%3nX>wk&1Y68G5m;{Ri?FucQ$=LHSHg3n2*2fOd<3tgwRU^gb$c5J1Sx&&mN#6MZ^*Rx4*s>2Yc>SG2W}QXP`lXD6>aNaAfKbP56UzB|CGR7n3RvJ{cEz|r4)DCqH9jhj5CHUja8XTDA!H;)3T~{0s~S8sY2zKOeTw1;6lUCXTWIJg$OMhob1I-v1kU^BCLOi|SA`fi#w5cKTGbMalDf(Q>T#S%b|{)=OG(6Q2E(cO?1+S}Qw|tZ);9|tUodcTh0!zvg<qTpz7b1vQl-PmuXY`S$$TB{p~f2<loUI5?&^tmb{{f#u;9S=ts~vu=*!>f4<g}yu);@)V;!4i*)PGC`g=Xwncn1{y40SHzm9xmLdS`y*PiKaZX3ta9~C5Q@L<G)^nJV>1UDsL+Z^>nJ9u@{8MhhmPNXyLkbtY^DxBN4!!4kxLKXoM%p>mlSgOiwr2X=>F8TfEjLG{;FS1`dk=$QRm`S#o)cc*22+Zw%O<Ykj(rfpYvL@@?0aTIXWz<$#0``Nji>@3^e$bq@>8WfUN^4@N%tV|QL6e4bGSD`5AAAvzn6L1^f^84qXnuTf)=BD3ZvpsFRd30+_3V9ERQo1LlFh#PbMidX1Tj5eGgu(GAwvX<Cq6|J`pwbR_Oj|#c2{RwBv*5Pnzo|fB$U|S7B&c;Q^|`owkUhAp_vBpr(X{D6?Y2C;ngO9d<zD1IP9E`4!IWWE_dh;R@k~%y6FM|r&EKfu5r(9BY%EJzblgtLdtZyRiM)?=QqMc=a`cUw9(vj$b5|-5^y%Z<_&u>P7u`5%^8jDIa`>N30~($>On8u()eH}h^~4-UQj4EeQem!gR)<SN^i8AxAPcWzrZ&gY}xTgMH8gUGO24q6So^%iLs!<1+xP;CG|O66l;gnm9S{g>^l$d#<_fRyzL6*>A#vn;3Ir&vg2v<Nj&gJLjV^E+B*JX{$721gTZuvZO2~2H(a0kmdjXW=eW;knCjs|Q=?R$+I%uOr)2x^@z6p8b|}aPh7N8uD&((AD1{aa{3Y^~vESzx;Dx`b^Nb{zNDq`Tp_~~x_4oJ93f6iv&Im}f?662g#!{A#c7y(P+*MP^Gq`Ruj<pIYnW;7*SrCy7y$CfX&_2YYrBUBpW3r_!bR2}vdej8Qv3D5kg~v;^I_h19rLN=$0>;Q(;bd17NgusSt5*_3<3b8*me;<V4c^jURL%M;zf}1;#Qhvck!p0QfL~dv(g41DHCQ)OH7)Sh`Pf{CU4`cJ+=<WS>T=Bb>qqeJ+GO@`+4rR%U#oqN<yXYjWN#aXRifD&AJf~kI~ZtHwwLE^v_z@caI#b#;L|Wj{XoC8T=6$dHcBAhO>~1>Q3_PBvAnFvtUVDb_ylPfQN9zL1AX_lV%z=jE(_7xNnP`I(R^k&0be!uh@INvN<~^wm?(oZT)1c2=FDQemn1PDi3Qc^8HZ&LUXBDjhPI37jnBlS{D{q*KGKCa%M6Ap3jdOA`*jWjus@F&t>3H^S2Pc63sNeCBtW|u)%1Ay@JiKO^i!(Nq+7@3W${FZ<->;k1XOXiL$|{z!=F?l;AQ&edrIiu{yK(ug-rtL!HDGO-H4deOyae`cIf#My8d$fbg#vwoTl@tZO->$J{MdtV1VtAV+B~8L&4hMOhkPM#)Oh$vZ`hJ0erpX>9qJ9=rj*q^D={=(|HuKC)(^x&}j{skQ^;FfXibVVd<f#y0033OacRGbYmn21$R+Yy9t>oxj~!2Q~bJNETOE^&-1!^8OJUvhoR}yk*ksnqtj5#@ST`sh(S74&?xY<3{{ISHugE<ry8SiYvfUHclTdLJ$S$ab<7o->@Fgian=8-k=XT;2~F7J*N5g`k&93jqryu+2Z5KVZ`0J`M(LXnW$D?4`AgN!Ov?>XIytZ&q9BSnFt@{^<dpwf;k+$qff+|{E(lU@vn(J90fw1i4dN-KvTWuMQK2i}R4-owri2ItD<$KLJ{<`%%mD?5jLZ?`pQ`j%HG=Qu96$Tm`X>>O$2ZlN#o7Y+HOhO;jxS~aS~1upWnD8D3UN)PL!z32kHu#ROjS1Q`~vFZ)=HHXa$)By=;}N;hCu^?Y|{MD1HC^*f$r*d*sziO={6^DSApRuGD9O7@3*$?KX-Teowo1%w-HCg-(khw>~+uo%_i$=&Y|H>VsUwnv`51})#b`K#H<u}b;%X{r4q@?n+9<nXr7py18RdZ&sf^Ebi!llxc+t~jsA%o=*YGVC7fC5(x8VBEBZKsk4Mg@adR?p%WgSTsbAtQf{*A2%aT?Tt}QhAJ3bAxpWVUGc#TyR%eNCoHfs@?AAxX_n=ZnkQs?liL2&+@O?2}Ik$15xT3tWoE&2=+Vly6#7_D%sp%^5CD2P4lbjTn=H2ow;&aL4jAD!(yOnePA=>Q>~F#}YAD#Cj$#0N8F)wwndxeR1R+X!X{DW!(1#da*0d$9}a0M*g7<Xnq4w8zk%Aj_c5d01d+P{XFGP>Y{>VOJ~4It)(lWH*766cKAem?rLRkvh<_wMQ+bJViCZ9YJarCZl4M#g0q9lf$hso|QzL>^y`45RuoCuv2xQpHQ>1^CiJ^-GdBbR<+9|JB42HPQ-7pHXQ4%=7c8uvdrH~V-UmL^Azv(V*ihWSygZpEIaU~ZLs(Rq5QG{ZGtmAGz|E(RoRpscZ$R;B#kPaY<8xyquq$0V*3wg<{&U3iaee@ml*uBR`T=G_w2fY({md1IXxp>c(C_bP2a12VK~XOCB)#ww^`d6_a3vHIl>LVF?{R{J6bk#QW@jL8I(CHmT&7)-5qMNrkz`$rWw4GV9SxVXSLcY0f_~n4#`ZK6}PUhEMfJ@%FquO@aGjAy|p>-fxBYo<fZOC9AN3!A!tv^oo3X2yl}pwY<ent^0o^f)qOb#k@9X<3b2`aBBdb?tLC@o*eirT$Wim+=0}Q&#&E@hB?<VjjRSt=l2P7c4X~a))a|nPh-j{ZLr6>Ed&A${_><CpvauSM*<)Ovh?z7orYwM{>YmvWuy_{CfRUp69&!uWo3Q#i!4m2^^f_9E7u5N%liT%XY|FwK=3*JTIfX=It}dzYGSZYn1M<TKAu^`-KxG7`6}6AQ>j7E-V_B(wsdvUIU_in6Dt4A*drJ0UyBScu1|PLU;SA&@qr#}QPl0J7z~fj<2F0F{&+3Oc<^V4#ljO?-Uy%eUWu#a(F-rGHzA}sxYrEex#}}zCF3}HZJ&+ji+L5g;p{kV4^+X{cXz}9{BPOgNI3tb)$ubSaU*y@Z!Cuh+{k$w|QfE|b3w1iZ%U`iWGbt$B@%xX>{XJn+4dP#eVHUKPGNhtNkgeTQ^tfsvRT%Pa@FRaQCu+`i5?l5$Q|&An2y2Rd2Y^o{*(NQSecA(x7gIl9N>Ua!YnfOc{}*Sjv<(*OWh-`1KdC${R$32!D|emq>JeB)6EsRUav5Ov{yliIGyGU$7eTzJ=HY+#ux^Y?fyy2PgZP0>12~dPnE+08X=P>9*kx|EF~uB!xu~iN7hGB2Qb_(%dCYJ5-x=5rdBdRfYc~%X3@ga+kUv1BkR?%6Q^+k(l!A}6_YbDZ(c<<580S$LS8Mu~zdiPD^LPm*`#YZ5%wLZf4~cC!Pr36kpa=)F$Z*O|(9@$kI}{5$ierBUE(bPQtxk8OOmsrid7civMd7es46op@geeYvE4VEp$Wz|rOTK%jZ9q8W11U1(SI!0!rsOA>cQ_z2J8sqfWB)y1-{)-V+SuoxsOQ11bWS?iIE+}~QptXfT(COTy->*7qK<q0h{qT$7Sdc%gCd7*SYuWRA4Kc$Ah(Uh(zW?ComdCUI+Q(OCJ!(XiY{UT>)(cExJ_Fme?-|9dL2CSkikoxeu4mGiJa4j-;nB$H;ib06F9JLN^QYNxGqM=T8UV1$gSAJyz?~1r0Cn)JQHltz%*KGLi+-9Hk>CiXnXVDN8ASxRZ|mTR5d79vU&|tgDx<M6($CmhhOsPGbD9&wmV#~Vx7E9--1kobGf{QytboUC$uAVldcnmMg#_<_O}_j?zgemv+U}vfJCrwNMvdt*-hC0esut+w9ub1GHj4q=d`0FvV4fIhsX(sW49kS5lm@6<T8jQP$8Uln=-!@<6|Wu3V+RF3-SbKn~R(jU%e0(vX-BoH0#pi=q-ld3?>zGMY#XT^dV-Xz`jaTg%(nxXUl=|3FH(XS=dRuAak?|KvY)-z}kA_;0HUicTQ(JCQLY$1pS;I(;Kj(UR?oI=dgTLxqJRK52dn?{co;zTVSBpx?S%EH$~urv@bQbHihM0<+Sa6b3?7gH9pv<hlzl@iB(}q%5O<-SQ+dh^!0F6q5+V*`qN`5K5+UWQix{M!i`wX`SU4m=0Qgb$sBa}esg;!r`(+DmMR)TB*z8TK6@PmMsGPWOkQX-w)l@C+4xgQIk`D1UiPbv73a!`?M=z3pL#F#NX~l|WhpO1YWpaOMArU@8g?OHH&KkLULfB@IBU+R6ay822w+swgLx?IpnezkUHISBu5iT-Ki`as0IO=GOjCpvC>S`|1klWR9F?I>gawJD-9Tb49Lp+Azy<_sxIbgEc~AW<t9sxM%%iO`JttMNxda8opju9<fuL6rVhh?^?;&yjV1=$Ph1|=z46=q;%Fl=X4E13=I;o{p_F_T!?puA0GQ#RE5l~rfPnNoidzNvKQiAf?9EnhpbVnjY=rtla=r0>dKcVSjfk5^(I`hJvXM8q)7BM$S^g1P_4$h;I=}FS-lH{PIu5Yt&dgCL;w>$;%HX_f{o1Hexj~@uX4ps(P88yU=f-+p$gW$G6v3uQPttIE@0c;+Upfe_bE{Nb;0GPuv0ge~hpbg+~9%%+R{Q#Jieoz7Scs}YkaJPG}^aMP*64}2*JMhmo$DAfCEm6CQ<pAnqJ3v?$^csM?fpJ-&-sS9`W4I|(4bw|~UVs9|f^->vR&85;iq~Z-e*~3e_OM_t{X6ezZ2d+75BhGUkt!vQCzJw*dFr33w3_z`tS30mLU<mL%QT`qC`sW>&uf2_QwuXNzjgz2PeiWty0Rt&Q69NR#iEkVGuP6HXy~3j*B~00zd(cx(m+`;Up|qUfTao;bDrEup`{7z#Wg!hsa`|h82mfq1!?ZD4C99?XCJi3H!SA0Isd?u_0n~g$zn(21RbCE|9ZUT8k*id%u$<f#jPG2XAGp>EB!$#hxG#06(@C|&B^tlsg^xhA&3E8Ul<npnGq05KSC&7Zt4=ywnh$CW~C7Cd|xmNzhAG^B}{8hv4XQ<*{Rnv0p4-KH++s{W@$~9rL;~&m=!oGE!$>KZIx16gakw~rd((ODwKcL{wSg*4t!3IfcXLFfmu5~uG2}qf9(qZDqy!5Oqu?eZlNNzyt?_vY99(^UrN=v7y2Pgz%_g4c4uu?2?gX_0lL^+B|i{rY&rly5dh!{z0AhPx?tf%mC4jYH39@sV7LMtgUA?)jW#B}4C41vQ}UdHOev+5QWES6qu$X50064s1|9-C0!IS>&8|MNN*JAMG0&Ra|Evv>KO22BKT1A8G@0p4T-WBoWzuThzN*apx6kfAQ-5<;WHb^n>26YGeK=J|f`rbeF)j1lzVEu-ySL^|sgaN}p3TQo<!W#<-JY3D9T_UJ_AJ?-H#^f=#2pEVc{>sn73L-Rl%;1k<|($%XS~i0j*ZZEb=)GTF4bz~&F}2q`0MStI<>xj=z8mh7N@$v<nmj*x!2$Q%^P!{HvS9gU!_myqPjK}79C7lR`bK-*4iuE?&jlcsUjgyyr?8R5@+MVWOOo?iy~rUUDid%Q>mn6CWCoQv(_}7do`aK|K2jNgFps&tF$EsFt9jQ1XDIKQ4=QYBZVR5uoY3iHyIOEv6*^5wtuQS;%9E_XaC9HxwU1c|Fh$D=IzM{v4t9wk-T%cETq;*r_!e)b9E@%Uhb=({=IkKA2)x+&Th@)cHdfO9{;zktj@4=cGFeO?(?ZtnNPQp9^=WWvn@24P9_3H2B%wUH}1^-X54jOY;8YV+ao_~H{$oBMKh1re^VPL>%Lwrbbfcnn!Zm#q{4y{g5{C=`U~l%{X|T3uIi$?d^VS>Lyd$eZp4XKH8~sS=S{l!+1ULZ&%5m>UTf;_s^3<<r{&I_x)0SS)#>$eJW(7BE81Y&Q?kR9#%$~vlooEEf&EPwVy+Z>#-9v^=5ui&?WR$xJ{wE}C4r(NQC%PFB9_FpsWczXE}mCdn9KT5Y&f0kQ&qgSU(D|l_6;8kj1|G!OjHpa=DkfDsH^6eol?rkd@`JlM1;;I*Lh-w&Dg+G#KphjxAw-R;U|<RtO*NFLq=J1?3FM&7v>T&h3+>gcFArVQtVnHg_Hsy4HT<TN{N){Qb?gp6DdkDr9znMF`JA{_mCrGB(M|lAGfi7$p-VL!XsVsEZ2wEnco^SYdhx@jtU|m6O#}ECoF}+1OJQbe#6rT0JTSJ7m%zWJF;Ut3c%xNE)W_jczs(_&i`ZHRGHh+5h_6Ykg=r>27`$?+}38r?_S2`-~N%4n^dYYstN0=ut>#ZF71NNk2}3L`w<_6DIQpRo&BxhwiNd5^|D))6Lq7)rjmI7s%3Vv^m^WH`yFSflAxu_`bsm+;>qIM_Sg3~Z(V(l`5k2=MB+q98BT?fQB5?<W;SfR?(4+u%aOweHdlq=s%bE@HB*)Stz!F6^w(zLgTe-;DK?twvff+!^|SYz4FHw2{!myE)&(!97fju3d`;|J_9}B-z2`P(WxL(_+Z(1w@>pD*iHgHs7u#*)M7`#Xnty15z=o951Q|@1&657Zu`VvF;{LYTw7a)cb+biG5I>#^E8^;WD5{IkTwb%CeC*wPd_SE(fBrUrfkaVVo2tsxzxZkM*7RmgGgtcz_^2>)PYWV85)yDTns>xb-d|K_`n}BBuZ!Or%CbunosY*NgQCJDR_$=w_D}t`y?dP-4j2Sb9Ss|#AQ&hxWFZ<8Dj^|;l#r{$0;_a<lvqrj4u_ADP-SCeqk@t~wNq|uzT5AO+5N4$s>V_~_g1%(4k3`9rJ&~Bvct`N^<2%ijTq8RZ&6v7N`=JY)AwGRIwx$+@j2zXQvrt7rqfJM<aqqVR>pjU-;|gnmANo@Z!ihTl6bR~t?!-JcKwp23+q(m0%$MYi|x1lyC-gz9#|kC?>|J{@11ZHcU41Sp?Ut_*G+G>tTn$^(r7G}n8y57%sQ2AFYDGzl{g;1mxj6J{{Ll`xvi%uO-xiF74wwR`HgXP%Jo!CK`d-+t30LnH%&vu15O7=DkLN%AtWRd$wcy+eA$eU2H${H*5_`lS^2X4nO^wdcu)|1Je&w1>+_ik*pQA3hz+PVp@wU;#`9@hhsGZ6vYu+|D>5`>_lp#}cBB|Pex#6M6jQ)KLpwSsJdEsjAJEakt?|>_hSRBNjLg_gIv(=?BS{?1JjLW!m&N&K?=7c>kdxq8TqY8=5vy#eYPp?^ogpJGSrZkN#47V|kcEmZ<XjEa=F^F=D7e#kbxl4n?P67WmW#jE+H{#8m^|gnH>cWgHspKOum+cX+dUgfg%QmrNmN`G6RDR?IrJg&@s(R0fwSpwHlNJe-t0Xe&*xe(e?>NO^YUHdbSiG=*V>t6FDq48R5VyXpy;%RfN?*Tt@$}HdYb&wM%au@=knpdw04Z!kGUy7n+fn%tJ#+*IuR8HM*kk(n;_7@GAp$BUaA7BpS}5>>c8vl_sw_uz0KKjGgYy3^H=pT9n)Ep^L4+U6{p1A*4l}wiKoBU+uE=Hrz5BDa_eo>Yx$h*UbFT7d$-Y16Te>{@y<7K6W5!ke9mr~KY8AJVz#^QyG=el&F<w*Z;7A#-guvnIV7b(C<hHl9PYh=hXZ4`kff`H1cFZ)NyWp$Qp6CV0tfVZE1nh93L{f>t_$dsJ^%VsRZLi`S7iagv*AjDrn3~4xi%7?zuaW1iI3304k^z~;G~iOJ88ghwU8uEJyOMm`OLtO@JJtzg`vsN@bO5wpUh^WGt!mOAWEBxqH{@=G+j|E2?EkV@iJ$|4Uvollu;uJL7`aC)pt(hb;P!PyiL!u;oUBBCw^<n4VBv&67d^qr>2EfQ8WF&DMPy-GGk^oHuIv~ZL?4*6ss^1#Ax)u9!4IP2Z+(ggrj02K*d5)4MNjL1&EId4Jt5-3b7Ex$4JG3XlZqzs1XxUaIi2cG@*<rN;Ek*l+g#JD6Enr2MUy^VsUs-kB5C=%R_EhOdfcG5a58zq#Ar=a#*ND2v$K0<-t0bl%jcZ!IBRr763k!0ttCk81o1ji9C!%AVeY$qR|CrVmYaRE=-_@lhFjSh(L@W99du@3+#XqglL0RL=GSTCQKIyl|TgrWkiiUm;fS5<N<mZL5LniqtV0>GGGL8*C>F<!Z=DqLL3!Uf)EYD08T3B;JO@25ZJJ=0CO0zxI!Vsh8rNEloSdgnBW47i2~GBp&W3oiz8i{sh4sP5|vn>7%D0>F3yC`34{_62#)|x0`N>I;3R;G2IrcfacL$5k8`M$vCgNhGXVes)3N|0Bn?SpLWv|uA+_=WL?n!oNRTB4*^nX`$BZ%xhztk}07eJ^00M1d3|f0u<0Z%_ZI+2u^EU)QodYas;QFSC0n&}m*h(M3&=Qh~nzpiULY46<4TqBg6s*4ZfpXyD3C{{lOta{*5+gme`sa-iyw%K7hiBd^LD0~ZZON>CngC#H)zS0x2RQIaraG;o(O~_tp1)SXlf>n&ehq+S#6Cr}X&Q!XFP?gWm$_AUA-iieAplDISc4S;kTEsb-pozxgY_tUipn`2@Xal>2vMAAm-P1da19n5&4)bK{@5LezOMxagDPER^is_jV;21V;+Q%A&fT*Kf}@7Fk49LM8AHGIkOi+jVfzK43V9Arqgj*DQG%QVt|DTm@SZ1W7%~Ft%Ew4dZw0ENHG~Z3E?H=oyMn490slMQJir5_d^~+x>1M+U+{>I&6W>CSKnHMMX6D>djULNpncovLS@YFemhOlkwCpn=Xrv8I2w1bqj6PdByq{&zZkLLq%d%STdov{>4<x)Tj9_r_xHHV3TW)z_Ejnz-qC8UNE3qIZ?;+OMk*sHb=c&yB;JhL|v3Uf}Zz~&pVZMb&-4viZtp7i$<Tw=@)+{>j9C)%BLM^+4046O5stH-}CHUcLFZIW;eV<?ST&_J}YwrM0`X-NK%+`$rv{*ws*6EE))D<}l^R=sy(P4UJE5h*<Ki`+m;rQ5hvh1rKlZ0>)T?*2~U)4VXXxPcf$1QkpP%QGM;M<s4hQb8=$!(Bnm$WmM{z6Vcl_L{~qW>4u-Ob~9=Kr#ZD!&UFLLim<aUz@q#}~O8yY~vvQncu1%KPZ>htiwFa6fdWGzKP>*HmF!i;a4QU`kICR3t$@?(MYDYHVDyr+#-Jbq)P1fXS<du~e?xq+X#ZzHl4q4;oc8HJa967<idU2`55>6P!$PSTtZ6a+;wGH<rz@fHucCq-9OCRiB+I;vkzl>QC1@DZ43%F}?6ozEM8Z9(YR(l{4F)2SHzii<^>q%;1N7qLA;JZqkC6Dx~Xn<A-A+tI*$sOGzjT>}**~A;oMqEa(%|apE$^bI@9RI>ma-)Giln$i(?H*moXV!(XA7fdmlCr2RGlkGH#rScDs(qX0Oj?6Po>)#Rw=LA+BM&9m*kvB|YdMzq}0RT)}8!^{U>9465)#i+k`x*0a<2W)$;1sP94rbFa$@PO~q_AajUQIfYKHL(Dq7}6h&MdFeLI#<a$fwaTS4_&j2?Cf#xG0#1fUxEO(kp=jqZjoP?T~+DZi)aUVv_6AI4dfd!No@b+PzqKH8lEW@yT`2*gVvFLTvWv>{Tm6ag40u*#E|kag5Q*T!j9M+xLrDX1VDz-{wh}OTdB|V43A1gHkP%q<1NnL4d5swVK4&^Dv%105f^ppwsRV-{~2Uh<#bp{PZsfnyZ0Iq4+iDt?qOKEXCY&l;MLj@8K&0k?d6^AgS!<%4|HF5Ndbt)J<xc>pJ)vgc2iYl5Vc^vXC1wvpYw`@VJG(9;xT-WZWHkJw9Y-Azt0Nx3^VP35ErWaUzRX@xN9^Z(*SE)fYTO+6G^OpI0lO14k;;US^F~!JhwQU+M<WUk}I|0f?}W-c7<X_hMZN2$i*tTL+LyP^BI&4h;vBSwbZenw74Tc<4N!m!~%~YHb%teG7ZdQ0Ch{;<+SKlRAJ;H)duuBc^S4#B~%Q;wu%o<L5UqsW{GS8*UxqET7Ha*dfc=&27DkkuyTUSe$$t@4-G0`T%REkJXW#gFR;kZ_jb_KSfkonT<(U29MeLZ%E>kNfIN<R8K#%(K;l?TYUCpWqLqC_jF*}`I{@g=pFfVBF^?u6tgrwj&7Y60{d|S8_dTMd*dv$hn_Qi3N)K}gKCKQ<nRq7!*#CfkH0aRyx)n`iCaBi1pz@q;{SzNxm#43Qc1Qb^=4o!?zQ>Z>#6@G-2*n6T2p&Tn>HBsC@?t407>gUpnx5d$_siJbd7PP3P0c{3n&g4g=;&DAvPO@|d9rq;wJS<YA;g6PUXcI2=r08G!yE7b@ep9n`kZ=&A>0o#`SCs(P1D;Cb_`R9YN$nEHrKWOuY0|zkrrkH&uiUj|M{U<8!!O)ucg4u0`D2wWccH}jX@=|w*5*a3~YO2=#S~wuj7)Cj{gkQQgnkfm^lSUtMAr&D~-siDcStA*q^Bms!w{9S9gDyf!75~{|Y71ceBwLj)g#vqf10?6)*bS=5=~t=`kb}x5*d?kc_I)7G*BxvGt6eF>P-vDg~J+a0gECa}u<Kkg0Oi>4w=cYIHL-!$>vy$u2o?cVKofqX`a!XbMRsVws~%-Gb9)rn?o=0SaL;)K1W~DS%<CknVE02Oc4vF{)_fdh4g`{9YC;|LacKrMhK?$J?zssY#rjnyJEESn)RegyhHUox#2~Mxn|$g01;s0@FfJYaeirDx;nImP-t1<jaiH!~oI`7LJ~DaVE(S{Gz=zTH88M%Yl*;l*8CYR<XikxPG}rrCE+&&&`RCzHEcx622ZHRfJ4S`kH9!QvvMfvK7>ujNnU{t1g8uzzjr8;wu{SxdtH1@wOeK@h9LNm7&OCNGSJF%OaTE4UDqj>co9$hKmYVTn1b0+2}}W28YCHoA79^N0v-SYK_qNZ=m7Cy=R586t!`Wiuh$_XcSR{$gixqvjVFjvibq)LTr|fb`kxG1?E76r622zCdg<00of9Jv2{GF999{*-G^JyV3i`G_L3@MGPx(ok%Jt9<EuxIvD*q<mlB6<49+(V00tf%fO>r2h|vj7;@Y#Zp_^ibOcJ4NWa*V}p|$7$-!eCptd)z*3-%3hg%w(xUMBPaU=qoyD53%k^NiK?YoVxVQp$X9nUcXgRw8w`i%)NwX((pnOer)Q@R%rV9tZ#m(b?CiLWE`v<|FCZ7GC{`v|1k=3*UD2ar!6aJY0N*!cOdX?`n}n4{)z>T|Xxo_7~rU$>F_y1^+2px16ylGB#%Qm|p7^>@X%g1-Dq{4eTnKmHJdcEq;q{Y+VLW?0o(;uZ_iwWl&YAOBhKtB}KF&Hv}H}V2RTaCyCQEG3h=)E2QxL;{)KSZSjx!NenaEOyl%xdMJF@vRDGkq9_fLDh?zZf>swz2*4TUS7itEu~cf6)YbKC>971Icq`B#LO^mYjx;S0PS;C0Le``6K7gJ#Rd1xF;*tU%_&bI1yoGDc)W&REr@%YZ1zN9bw!)~?X9&l%#<Y?-sh50&hAN^dyVh&JC0ayiBFUammwSGMxzO4F_X<c(3;+Ov?Ji9;5fwuA70hk19N5~K^r<0KDQT#yn6?d2ipvHiOKh+%3sCm@*M=aO#Y%_iV3k4Zj%2nUn`Na*#F32B#-!Ejzg#0$+9ly=%+ERv{g~C~!@7XEBo3Iy2>~NOjvPg<BS1u6B5UWOe#SPNUmxWcpDOv$N8`<q82&`wWl&MysEo`C;FG;sF@k_XoK@J19OqYa%lU?3QiE`hm-C`3(ahvCRs3JylrT(Vab&YZIeOx#azY-&*7=3=GAkRYYS6FB6J$HZK|V~03DU+&t|UAsu2btwoM#kh9}>Wz7Ha-$-jC6gG|DwGIOD-yc1*?$KJG3+B7ncj?uEHm<)eaTi-dm5I#QzH3+O|yFZ6#gTDQGIH4Y&Fj_26<@~%r4dKSW^I>U7~MvHrGkv&;PTKR2;Fayn{E$FZ2^KQKCgsdz8&eo->cLWCjFz#P+35*vFxyoml+#mHXlXUF408OPe;2xZb^n~)F3SqXWtB%W)((Pu)<-b;4U|Q%;?h`B<60-1)APH^vj2y~2uIV6LCWxr@ZfMOoDNR%uAN{%w!g3Ezx#F9X%)kYg2jM-+0d~&V8+bK!I%DFWa_K|}x|vhJB&rG>4L7$4;GVM^$s+XcY!j<#0YAWqV;lKaqj4OR7nCGqpMj}6S+Sqahn?TPt{L&&>sTlm?wNK_s0Mdfc;VA=0xu)rszo}WLk?;5l>F@_B7RF0eFRLH5~y7>B^b<|M!ocatNs9>MO{E(ddJoRFgy>YRvX~XnW}s;vRXbXtZnbHouv5`<4OdNgiJ;PqZh>6PeR8vf|m)b?fZc?2O@d4%)kw;Ot9$T2iYdV*)jD*6|?)To1IFH%8_{Kbyw3;L#MxjY0;OTE)EobZtS3am4t!D&ly{=F>hI9`viFf4fzaJ)ynM{_3Igm21CraQ?su)Uj%_qCw^s~+n@f*33>Jt)uC_5Ttj4F1f=?GDYA?E|JfKh1t(4PeC3J`z<N!-jY?t~<rz8=L`!~+LW2UP>7#XuQfkeA{$`f~Wa3C2=r^w<%}r0n9=RvpN>gLuPY?#hK6`W@Pme>w!4y@Gl{T2L-0+zt9skp?$Sx<M{_{7#0f3?xTilqXp3Pyjb&Hj{%3~JA@-K4fhS=KOAzKtb7}5^wk#VstaX{kVvLN&}1$D@ZcbkG@sjjaZp%$?1^lIQ2!Hq-y<guI}0f91impgcK`Z+-p^vi2aBbm!W(S{)lCl>6T6cmmUe8`B5P4lvvCe%`;xEgKQR>g&}6ei$JAgxM$E&4VT!Pb?neyg_c*%P?im)3Mad}@%8jxkyT*za95P&ehgRzW>&bpT?Hs^s|ty0lkAE_oZ9GnqGkS`w5<b{r=ogw~Z`BmWf)`A#6hk&d6p=VX*58d!0*G!*J>co&q7h^Q42l~=@EB^(<u2s1|@<n3@<uYN}tBca7Z4sbO=J4T>j+!pV7{ttmlxgb`vP78w5rNFL$E0=<XS%4uWBE*b>VG<Vlaha6w#AOZ0JPvPZD3xsyG|X^>0OJ|i`m)q|v|CyF`Wr9tCL(LyBnyd59_tMc1*b3FptcZHGB@syZkgKX37)-YHBqe*{@@^21E_TdeGI5&xGtRX#j0gPB%8~9C!Dm3T`FVLW(`|b??_E<8T0S45{<)%o<WW9anfcYS3o4|6wrW?_zR(l){lO3U`dt@g_=VhEF*}s_&agL7adi9->moAkXdtFhtSV=!G^lAinPSfLw+B-5Hd?n<Kbz<|AJf@3$~)S#oqfFu2MD&_@BoyT7s%V=%>Lsa_Te%KTbN8^q0G(`f`6A`bP!42-*l^Kl!?fd1T-XU;4VFb*RsFK%pezy}L_?s3#5HyxR5?2dd9LBX+_uUluGrFCPjFaPF==8~fKS9rNacLz11(IH0*(Zcw!e@7CIJ9}Krz9{s`}ltfPjrsvU2#=s-@8IanLcah}N{`F4ZMSn5!^A;%5BttIoQ0T-d{b_$s>*}cufhJNu?j4CfdQCE{!kb(!zCBw6XZR1b#-t-|UKTc;(o9kMoqB=Jrb@(<3}8e^q{{{L<?+L6`ve3QTE`29?5KgK#Ma<A)Ul**rsk6k|4Uv21{uBdXP7<jt0UNXf&sR{#!?Fi6eMWiV3^mcSyqU39N`w4B#h^QP_2>X!AfQp6ZQejZx?%8HEj;<VJ*)6DmE5b^ohXd@c=dmZx0%-%LtX;5*fducClctd_Es>S^YuC;Mi$HdBg&2>ntIVTd&QC468xALV@rvZEn^D`(dPgU`P;7x>j^fnrCXzjRAYXUgz;V4<z^E_KDe8iXOvs_x8mjC;o6)4DJywX_sA|WD2$@5s~R3lGmlBoT?52w!@!P^=+0_s2Fy8(zzd<^z3}QZF^!_Y>oV3S`@3d<OChAACBuoj1I+JwdG(6!>Z!@M1wtgTEBT9Eeo;Hax6Aiu`ueGu;56%@W5i^M|>qeqfSc5gKw|1ei0_$g*-WHuEOB_WI}yL7{Z7?41W5b-hepHmOLCx=}ag&G2Tv)xXBsH7L-C(wkA#~gKvG5+C|&Y!q5WcR0#KP*ErPq%n1Ux3u?mvF)4~F20(e8-VpxaY^ylh7A?GePqL$Q3DCXh!ZJGV9Y`w7JKPgS{9&i9Rf=J?4)C_)8Q^-{M@m4y&dx$FP@@oBKi((f<xiW>R5@0g(vkH93Uv)Zp>e&@bW|R)@D3-mkS{d95=ui@dgr=Ej7;5Mssf*isdW6SsjyQRxOc8^_RR!TC&k~qo>;iSawEL4S#X(f=qZ}RxOc)KL<VSS+M=1n?747{6ODYeJH^%TO{K`58ueP924K;v6@qGb%;B1uYqyT7bcd;OxvA-1`l4R!Ke^X|{!5ge+0wx*P11wPrl<*Jsd;yTuiavHyaikXsLTwp?jg2jAG^D^)b11v6!CD+cQEC8gcT=%YwL*Rh($30xsxk?fS{b11ID3`{(}jU_>i8|#;WYBNc{e=s}=YP8D~vD+Ekho(jgAEDrqgVO2&+T=eU|oa+L-2_oKLwuX+wd(o<|)`rIs(-=v42=+ZMlO=xjahU(|0lT3hT)ARbZ4~Nlu1l1}_Mb(p@+{DfFOF``q-WM-Bz-a7E!$UbOwPKMXqzbMGLcOSb3Ry6o;i2S3!<|8YihqMGP?>J`U)I^7bM2UJLRvm`=dQ6KL+6a}+Ycyrf0(kb#9x|HnH;Lc5XPZabg&17tvfXBfo^XXF|Uvcu^?Z0i51ZtMkC{#z={<REwu|+f-)qi_!(m2Nu5wgknUw5MsaIC_LGTlKhqNaO>4(b0~QT>|I{5j*UhW;sxfpuEX;6U`vxq34G-(FhG+3;(9yl#rrR3cjQ07WJvt7~mF-7SCW%(mqt8iP0zlcOt?X3D2%*-$akQ1qt4che7+hb}!OEYCY*VCO^GdK#RBPY0Z^bdk4kD^WgQ`VQ&!!R=2@0T_rbQt!rsp`7SB>qZjuc$cadjB95RBflY$mAEde|X)YJuiM`t0%$;l=U*6|@E>19gRrX06AbS+Rd6*?{DWcgYNJxf<F=RaGuO=D2Zo6}CyvWlPtN@|Q?wH+PzrqJZFs<H^}4<=sg&W~G0Vj-(h5x!p61M84eKVv~wMTX893e?LluJDpD5wkO1CqHZ#nW2bd*l2le4;b_2bw8zvfWdtU}X2uPF{w1QvMOQK^-vIHDpFQ9cTZ_?l6L!Zes+nxyZD|pO|MKA9#Gp|m!QkY0#-G=hfq%Ti*~v&0HoB8xVtYX5`%`~fa&UEfh5ZYVPBe-smu!U-knV^{<6$QRv%-YZ$zv;i`eISZS&V_(OpV#ZWlFe%Xu?{&Y|Pd3ue->KZ3sjlOddxyRgXBF%#TbXO)0)JXwQ&aS&TqXc84*MeWoUfKQSszg0M89I((bsBZGt7##VO}lgQi;t>b{Pv{g&js&EmIo;77iowq-?a@+FD=3`2j0AiBklca+FOqr2XER41uO%o1Kkg~JF-jDtCVh<jTOaqwT1M2wyiwgkIfQcwkd-zIkkdDX;m2Y1NG`g@C1{7M{gA$s5w?))1Z+UiR-4}1eF+#|`Ut%IZblb|98i{wp)(cYlY*LOwa%Nz?m&hmnXjp@T14<qE7m<62Z%oNH&^cUZwIVfeJJ*k3<x#^1sy?Vpk)t%H>J~*9XO~NNq_R&`fyl{5n`^KZ#|dU4#wcfz_E2E$4~_0&jsHS;c9G>w;S1Q@0GCTcSvGB2H4`iw{?TyBK=^JTz8?x_JkV~myUa=o<wOVUpyD4{cCYA~P=rDuq$mq5@42YBbn7_@VKuQ6iadMg#x4ec6+&MN2J9HaTAAO~6a|hDWqj^AhcCTjMVc!0jKn^y+#6dqB@QKSMX4{Xdiv?Hh2Q&+z7Y}H4HOA$J$hlu5$066!&pSl;h59q+1yvero5C7!Na{s$-RvG!Gr(IhwX#W9DkyzQl$kzQ<y;VK<EVI*BZXs`zQVYS{0;}@fhEs06af}B%QoYle-(k&@JF;Np?sFw7`fzGrOP*5~3i;e>0&yQ^A!2ql>q>f{bH(9c4rGwUjBsv&ze{j7QMksAS%4SrLQIE*m#sm(qNnqk-&(!9Jq~B&%uBB&ctwLZU2j$D&hvmCY-iRlPXuCsw+dPsTLU78Y!<0q<UGHd!{9jZq}n`_fPL{ZpCq&jEVU6=E=k4BZ;aJY@~Bo`dlC<-JU(E{U8tXb5yU&5O3`0!c`;tbTOTI2)zWFNQ2j&a#N3E0Cch+5YFdQ`jn&1HFegglO(WCwD<%jLH|coOwsAAWD{(VAB+lq%;mC<rIY@D7`eZ3*sEPl@H*{f5&_uqHj|cJ^R;{8~4l#$b)4sR<ZId(%+@ILN=?kMhDH%cZki`cDg$P$^~B2?Fohe`QuPmf1AoQy^aS8p`iiVl)q&SA%fq$FVj<n%!mWGmA3<)#}!-c?|`o^8CU50qj6p+oQ4d;ig&qECZsC@vbI_J4pWrv8Sw=(18-ZDHKUuCcet;61x|PaFLsj0lg7{#Y8oShI@;URM0w`5Rs6(W&ue%D;~2OG7LDh9n$R<=GTW=ghSnA8)pdw>gx2U8g5q9{p$vDOaW6f6alHEIT~r&R!G!t>h@+sZ{$N3%&9L)$uY$rs>7n`Ywo+>576D}n4fF<Hzw|IyL^n3lP9w&dO1X?A^=vCcc~rhh%#%aTi;v~Lpx1D#+Ld9DCqw4O8*ECoH`(<p)=1cn(WsHSvFrQ4^ngt2%FSDH=Cj6&Bdv;ejfHHZp7iBaAi2E07N(~?EPs)Cse={oj;Os2J6mplx}*MO{xZm_rfG%aY~WV?2i6N7`tRc%zJTba+6-7&IfZ};m(a@sl?B~><-yr|1|D--_*vaYJ~=Ij>IUz(=xl?kzM9+iM|FV1J#?#A+t7{&y>5-VE2<iXhQAZTXiNSSKdt@yraYb;re|_Eek)^-u4S<QaML3CvBl@{4GU{S9pSUhGzofDW}`m$aa)g!E4b4iKjAv3I+J}HplnN&G=ECme3CLOWp1h#%P;n6WEPun@LeRb!k$_I3a(mh0--F?>k@1cGLAFcN2;swO_s@uml>Du<}^-3Zv8hcmR>jVf^OWbmzmmxI73>tOkpb~*BSLvuPfY${Q|fiJ6OnaZ@faO0U&$82#Z2@%|)4bu?zHfh3oPSk@8Plw#1{na4$35z^qNJq}_X?K+*onDnMr#Zd~It9SQ{B!)~L~f^KKkk5`Ls-KWx$>KItaKwtelVymKPk4@bc`;2RqrNmk+m4enIun)lciX=h9*3=d2g|8%`Q>KR~OGyr(!P+nBfEk;=H;;jlQ^vscf#m$<<%(@n-;GUY;jY{W*#DNPpvG*MQ1TUaDo)M^gi?S+<?@E~)G8q9<%b!jD99@Ss|b94DTU@B5BrREcDh#T+Pc7qPF1qGTa8wpR8&jKLl3bA_`!aXi9#C&7dAC8No8Nv()TkV)^2h!rL&nR{;zz^3LPte0|8(yL~4;Y<clJq*`zCSz8;T2fZcJNkb!d$d!$<{A>Bm36A1RaU#?iz7m^a}_`(&esR)D*f8epMo;yGQ!W&~M00hK^epR<Aoc1^?vjM~cKGLeTI*eR3*2_z59$mq(a(P=q-I`)+s};3H)h%zKChJ6g3aJ+)Y4dF3ii~U;F)!9L0B&>r++uuvUoLItGO37!b^%z22$FJ*T|h%GBGv#z$RbMUJ_?nNBhKohUs7DAA*6-yY0q^xRKo;b?Eq~<RSy>IiUdC}X{g%8rO9by9Ju%v37yRohZoCv;#8H5z$v2YhEDOk&^|Sm7VMR`4|duL={?$6HeVb1IP8eb#fbWA`iN2{p9xcvL)B~BUp|kV!7zU(>OZ0$xF^3!v<A)aJ0&HgL0f^&mp)<-&A93ah&Cig%yK;z;`~F5A+f>vRb6xE6_&9KIl!_YQd;F)c(AZ1mcZ78*Z%3()@>IL@3)-afk;LS^^2MGdxV8H7HT^cW0C-K%TAmOykvmA5(nu3NstTgg1vU(0P<rVyfBzzr3(XU87mn<=e>zvpp-H`<+H&92RhX{Abo&s_h&E4vP?QDMLr)us#bArCPr1g-q*v8OWa8?U_{HUz%AL*P~w@zYb#BH=RQ{XdD5&!Rb9nSTF?Av4Q@Uk@G9Lh`{=|sneEPx*ZaQfAB`O8v$M=jt78NstKDVB0%c&+;!FtTiR&d{D*Newxus8*Ic!(<+JOI_^-X_1had~fOd-Qrb?>rpf&8jUEcp2z04Xl5SS4gq9eIaE&ZUveft%=-X-!eXR1qwS`V+w$5-PgpFriFJ+HIwPxCmebCuhkH+dd-)A2eK`{HzB{T;d9nBKuiMK@7j9T|^gd?bLb=(Yz@P^%2xp<@w(?gzcYEnz<6KxCE^hFum))MPhGK@g<I;$707dS<yQ|PAo%8>b=F-#TGxUFc>?;z$si6nu0SA3;~RjQR~cioWsL{En)ts+%tN%b<=}VUJo98p??(HQ~bI+Tyh-lPC>qHW4FoBOtH_K>p1-v)aqSs-@!6?cM$CrT7Z?~5|kl#Gz-2P<4&a?sLa=D;QTh~%^%cQ``F9u(V}wILH~FyLwp_~?n%9X`lP3m#|cSOe^k6G=<wI`n&!p(n#Z|I6p*36X5h`2@|-0qhyLQgGkAWgalM7NYxL@r8GJVH&*u0SJD8^A?m*tW<21wPXeI8hDgspJ{FPuT#K-KJkAU{Z1;6+Z;S#}>iT9m&l+mkqr3`X3k38-$^^mK4&(#GT>y!cCdEVC9GMyD9y0>QE=v`&12uW~qm^wPTPDG|!AUK=5{UGM<nCyG0xn^CJarcwwAH8?DoE;F&_0D~+AvvKxx_N}se7%Ksw}R3k?DVNcZ*0>E#v!joaGAkYD0Vo#@;A`F%?-m9ufXNk`Ce#D`6J!?vy)<QhnL4n0)Dc3=0-R+R{-zZ&H8G%ynaqjhONE8!_BP45?!x2`zD5hOPsq?5Q{-Bjs!^b2Fvr%#oVizi>obx_B=+2F}H84vca>N@4`n^7y~24s_S8*tjAeQitYZ1zGPD2B}fc%{&C;KVS)5n{LNxTuG_dnpEhC9ap_bXu8D8JXP(+f#ZpSS2QHc0O`uCM@)l=qQ=bYi(GLkVGil<NNWWunZ5L}zirKHXyW~Sw_!PO#JKwfUHOSg4VB8DT<j@MgV<p9cG47i2k_M}LS||-;)gM($Jg`A@?({p@pj(4c7E8TRI<j<aPS_wm+zVDWV(!}nRh;6m9|HBujO&4v7L|derCt-{T5Ac+c4Uep7;cPYlr3WF6xZ0@<@vVW0`5?EjkH^mpd3MuQ;aziJBs(lqHJu==dh36Nub?=R`z67pr))ijgZjtgA3vI3>P@7{Q_C|<BfWp>!w2AiV0!{@bx8a)+i^?74mG&3&a(cvmuRji#PAw!zzg~F_WWToKF1pbGDWqZq_~|Y5k|Ml0FsE<)@<*Z9Gbs2%DJb#QQBq>Uxm|lDKhD8GCN+Qd*}fI&;{Dc~#aiCmOgGz+zERf@t|WMpNjqI0O4@8;H_^>^R0Xwu&MW<?&DK#B0uGf(~op8Ek<7ic%m644@_HX-mSDfE@rhCy4-w0FeOI)#3I@>jv%1H1t*JOO#Ra4W7*DH}!5s-Vq|dkX&MLEkWsJ>Wal}dxdaNxQzE<=ye#rE13?Gk3&_otZvAZR}S+FC-aM5M4hRIuybPFXU)8D>r~Fnl;mHy#|Jjd(8kg9gi%iobrUfDnCJvb+lbpTpwd>4(75Ob$|V{O^4i!48A<!X3I(;%xJky%mzM1XUTPga>!C%Kf^#pbC<VEv#TALly?bGh_Z=0aMHcxhm8#M(uhg|gVwVzPn3$62+mMnr`Ct%5ejL#qH4R&`V9?#;Cf|8$H;k^YY5U;$_f@<k!|S9fUcdi>KMpV;PBl$>7(f1fyo#?sq2YTpP8qFX`<cdK2z{X30dA<(I9UyWIu;JaCO9?!j6<oov(1D=xx<76ZvRCcP(sm9W+IE=;~@|}{t)P4b<p8#CN>+2*MiuiRztmsAR>Y=V+bw|W(W4?9r<9U4iPaxe1xC47YAyqEB8`t<tT8c>k1?4@(Ll1uNd!mr(G<(1;aGLE$@|iqC?~G@bXVm_@D>Z!M_BHl(#Ekc-evW8WDojtWr_UCZ1(RHkoiQL4=G%*0M`9h^yHTw5$t0Q<@BNDN4Pygb?2Gg}?@&Kj#VmCP73QFAVOGR+gt19un^>5rIRc!LC;VWbsfqpk*Z=g)*7of)Q)+{N*8tEy4(i)d3;~L9&5@K6M1*89tENWh+NwrkV_rHY~#O#|Wf!d*#)5+MI3-7#buThq|b9YHFPagVG3KkYPBJ1VxJ4qyxhcQ)2KCl0;@mWJKh`q%e#De;f-`4XB1^kivZlNk6;VT*RVrE=sZ|So2MQU3Ow9j%<4&9mughFY%S;VaTw$nxs?WM(z-3aDu>Sev<}C$wkU#TNAdglH9y){QN5m$I{!}SOTILb#k$+$}lPLh}j1M1!@T^J+D!~@Ve<`;Ig?jaQ_W85k7$438uJJ)jqN!12^<7j}VB1vqV=ABwRnKOdo)d5gi4>=;<^-r78dZrj<hS{J(#8MkjKJgTJcEDGdtCl6ln!e`PNE8z@<nvez;XIpXVI-N&=;*NfL04~hs)#ZHw1udJk4+>`$(NyJL%GVaB#ZzAW(KUb&^Ba2i%27e%hXbxmvdw-NhiLjICl4b(d{ev7G16QOi1T}SiISUWGH2wE!?RcMV<9A9HIT?-Hzpzukj}IOFbQ2mrrL!r$HdmtKm>J_^u7C2314hgl!;!9qTI!2u&ai=N#~N$-0>7i2FZqq+;M&oK!1dS`y$oD8DR_az7QWhEsUyE>@jttIY3zKqQaQ67?Vws~tKFr|;Tc%w8~Oe&lF<ski@QLs9RhO(_8Z{P@?sbA_|xfR|49xTPyB_e5{)_~glyEe{Os^+DkBft`;t?oUY@)XAYpSz<%_qK8D+#JtoR=IXUFHCu<Kn#z|oMKAjr8S(MUs8z<OT6ZFx8dAww!`1PNac;%Wu2gLoc3|6jmB49s41@cK~vjG!ufX%u2vB2*z96DFShv&s)tKP{mftl7~U;Ijm>j#d6h=$!STDx^)wfFyvLiflv#=%^*|W~;^H+YAh+&%2GbAS~d6<g~9VM9p9Iz6J2xl_kQ`GJ<CPT6StrBxb*F4UHJ0{OO*w5nI9nrPStYutgtwjE;j(ItY}W+wOI5r$fACGwl~Nt%$PX7tV(|=sT3-%otnI86nA|Dm#Bt#lH^+B$Ny^19JmlBPSnYLCjnD7T;wUCL)F;ZcM1{$78CsHKUU0<L<HE33ym|fIBoBXneevl41rHOD^YMNe#%sS7S`5xn)M=^q<=Uh?sdGL4KN|=)?|1FBe|2!n&!$UG9IXEyz=|ZmkB@WGkUl$;TY0v4b-yybbfms0E#VLj@_tH8og3=Z*4@xeaS!ecTs=OW7O#D&Nlf{X?#XIwj!Bxydcm$Pzpe7%oW0@R^1->vQqD{gnhjilI{AW3${jP}ZC}4-v{SD5VGosZ7q(sef90z`Wy6Au0Qqyh?N$g5b89w1}*PKoH_57|pmCCWtXMrgoB+q*|QDgoN8C+ZRo5pJy2gIJn{2uE&rDtCuK$kI;w00TL2RVj8x{?|n9}Q)WsRB}te7fM^Y&8Ks0;FDaliiA7XdHeWV*X!7vK%+H1+K^6<l6f}e~hW14KrTqohk<$Fah&|Mz%8om9`2n0qWR--~5GHdI)R9vBHI<I)CpCMJ+lb1WA{OpeH~<(NoSfz2rZ-5Z+baxBR)PLYd%M=7g%}mk57SZ54x8ly8)mx38UeEl;?}Fjpy1GXC)OqmwgE|8hUoN<SQQTqzYGC=ANm#%^aT`gh$j&PrG$t*<(h{$^!ozW*gv0L{)1-hKk+v4KiT#7f3sPiK$T>;DjXdly_k!Fs%6A@BZH^e)!7Le!0Oi^y8jf9v+EJhc%K(RRM10y6ne@dqQ@ouiYVhU&JNMDTmuPW+oF}&Z%w)ITSvLxx7RB4&Hqd0+hhtU4D*cepB)Dd>M5ujoLw*4pk3I(()g+@seL~ItfvgO9`K8~-URjVdhPzNbi{q=joT-nf3?p)l{MMtwjP$Y2pggz(;Z6|oir;W72fs>`FQVL2!~URJmt04-jvoz66&n;nN3+YEtk^_PH`jO24&LjmTwORyn?oZ(o2}F9di!-2rgYpPe>mwy~|JdSU-<Mmi3GlcD7$TpW%31oc#K9tK52QCM3KK*)Kw#D}*7o2p0(w!1m%86PRd&J=5qyyGD(Lpsd}8zMW|}ta=k~!39jOcm)XZ_nExP^MC(kZ(5ie!k>X%dfP!Ni$@F<UvSsfdJT-aOaFn3!rhO~Uc=aJmVt9a8ml%Dut@Qcb9Wlr)7r!*C?lZ<Ja#9XmlA-$B4x1ujQZ84Pj7;OpE~tO1k3X9mzkrxJ9Nv+SOwryDRvxlip_~Q_tt?xRW!pkZunc*6Drw?1b|SvydhdLyqN&fDO5%L_pXs4!d_jK(Z<>@o;btGtDO5z8H7U?h5jTAH$YJIiEXNS4YqeI99^>j#UoV3E7w_?@T~;Zq!W@%d70jM*RXPLGFh}ob<WcAlZOK+KWt(3IQe8Hh_e4ZpmI3eqkn%_73h}FVI)n}<vPOfRzT?stg3NB2u0`((7q#UdNRmvqx2BBKulnW>G!)xc=rChc1&O41lG3W9f~h0+oOhO0Uwpb*)Gaq-iNSQ2C5+Y_8_=D6P=SsqtVL3m&tW<Z4%4PwW0hrNdo&Kf_(_G;TH3g#F=l^homkc(uIcn6v8(Fpq6`LUHIFIKJ|U4l;+n(P54g=k|6saMm}dnQotcxBTJrr9TbXcr4^MqAh6jW#$7+eA^ND-3{qfEn>DBJ04BKtP-p%;j`R|*AjPM-X}bYDo#!0K@C@4cyCFMh=j;pHK9+lU>lK}Vt({#r=ZBoty9ceW4ZvEQU(W=3t=p8bZn5@GuTYq|;;eb|FqX5QeiFhq2D}^%?4&~C*=vy4QFSG+yJZG<4QC=b?I;`R1Y2v?O)mY~2u%$+L0`L%5ueiKS;rbXT2?ayy^&A!1@4ln={s>lK$j9H$uHLZGZRAS^i8)=t7`C7<^KeDc*F-sOM8Mm6AA*!+-g#W(c54O$*Re><seBUqgDKNYZsxEk;iFZXB#N<cy$tU_o@%+Q4D1Y^KP-E;oEqubW24uW3X8<%#YGyD7AvYjHzpEdyE7r1Gi6w70z>qqa3`)?Y_tCmK`m5%59fMae8p4H6k3xNOw?<1!+US1m&@PnzGT+Kwe0_^309HzvFB4czt>2dPZ8a;bql++yQjqU|9~(F6A}_LQQd`b5vezK2SA`1##|+IyT+jMZ?Q41p!jIiazDb5vKjM=TT+hr%q<n;sFPBCC=*iCcDwPJEd%8u3tVH#I!t_cgt#TyAVv&Usf%(KSJNoI5%mJy`l9|gG<90@|P&?-s(PO-Jh=2s`nyWtA%T;)E5#65xzR_B74ub@+dGLPBE@`h*NnkAkRv$Z%D$DqG*@4aUIDIb%cT8wh{%y4a5`G{48OWbEAp%^FW`MMjz|=ohUqp8#Ve8zb9b?eCQm1Iy4zdegTC0Jy>?n+pKl>%5Im})G;iwc||J$OGsLe!+VHEj?;A@o-sYLlg@Nrm9$#fnE+??1`+%gH*6O!B{Op^&+3}rA`<l8hNB(K^l)?N2zRRJ8<XhTwO|l9h5Azq<ZAJgt*?O?B4i$FR3l2wR|TFP7{(t><0G`@6{mzEX(mnRg->e7&Uuc}m6N7D9Fd?$)1Eqpju}YnF2NK|18Nm_)wT?kt0?hr2{9+6@5aRHW9bY!N?T6ky~{Zc`ipA}xYvKs;8Spi0+NgeH=NTlLF>co<xRGGk|XB9Xf_b)loMwCeai9osLci<5V<UkrUWqn@{EaA!NC_b5i?fd{QJ@@Ox=1Y(;T`;GzyCKPYOd$Y(%-X>76j^jGYaWvhCJ|r|-CP(j>`jTAIpJiI@ThWJ;AL(P%xwvRzZ{ETcsWLK=OVY1_dSEP5`!>l;aym<dTzMnHCcER5X{qepWpB-i*pTutm1VLlVg2TvC0?E(n|z|5jrek*X&S=#5KZV5XqvX~8sJ57qhe(sCT=cY^6{O$}o>C#oLmSTjpMb%g{NYmzS$8w|~1_n~2n=5l<b^B$}8gfE;V>Ni!@=C$m1Qy@U4M!!W<)Zq~URF>vQAbEgU70?%*!+lugX&E9%&G5<E6?Ue8HL2J;YLHp%3k~Y9v;zJH{yusjI1Vw*JL9Ezj}!T|IWb&(6zyGJeT)g3M-IMI)v*Ao3DI7ICW-?5dv<t=jq4xjnln?hQxWLL0~U(0IIT;Qzm_xHI@vQwy-VCs*&K`tMSsqmJ6*QxHdJGGudTQS<ijV16a7RCYU%b3Yo-wBuUIKKm>irt7So?FIH8E6^Z02wJ{_PiN81Fi_p|CCPLTENS+%{2%5%yUYSnMw;HV|7e8MdA-p*BA8ZP&^q<6l%HS?Bkjb&l{$=vFji|pIj}-RIX_i7<x7h#L#@y%<)Hp6`p&KcW2tl(k$uNvsOZx@tZmL`WlMbMVr}}!-MbQ)H-@|HsVh%HqjoGeo%z-tTMrx$|mI|#;=kVBaCJaK?E2*e<KAJ18tC#QC(i9V4fR<aJOOTDnt{qCQH=EMOzp3UcZuTYxJ`iB(BWviSvB231G-RZ<5xZPqxx6T}=v_24uoo+Hr50us5zf0n7<Z)*EqnI`(xW-IpZ?(30H=qB^B`Vf;WY>cjI}&<Dp2u4T;cD_mG=<rRRD0B+&6TdxhD<PdV~(v!iE1q2#5^`JlAF_C@Fo_)HjhOyeX_+B<v2%YtMsp_U8Dr^sampVE|66K~<}vmrFybHk3;MXEa}50AB!H098y})Hl}l4Q~WP09g717w(46Mn#yvK|&j)aG`#lF~|l``imG5m0Zv;!$9((wbw580hA)^V(id0I4q22%jB~#i3p|}$OD&(;Q6sxLlAq=GD@9$m<C25@ma+WBA$g{6WvgR6Q8ak9$}Or5QoObg%v`O5<OTWK`B1b5X#^{91*Bd7jG&HZjeC&-LFL^EFmspYg+@MDheMV#aRvp*+vm;Mu!O}rPqEo5#osnUwz65zLqfod*KCKWeH1gG1lRnVH2u61cUIy_X_Ur%C{_pIu1!Q%!fZzj@xJM8K_1CwhxR-hGoKg7lDeH#1~f4$q@S;$g!Vl6vh#|=PxO_O@_2Aa3Kf@llw9a4GcO=*kS?PtidF`xIFgx<5ma;2gbQMCkkhd3DS+G0wv>i({TELxw6?_G<aeIBmT_Ch1r4OVF;S~o$v{ix#EM!gDo)<4FV7+PK@XCQD!?tuwULn@QOD=ke6f_JJuV6-KY{ADQ^NP0tDqql%|qgQfpGkU<pRpI5Q?yl61_#xUHq?%!?t_ix=QvuDhvl3A?2xPW51lVDlLP_=$_HC}2W8X{v6ye#LWs?iokx?)6I>>*%UKOQ*~N1T*RtVD;Y3Z~`D%)GbeGoKRMQaAqMUi*f^>{LJNWkI=Y}^hu|qe|qEst6wGx59=ZRqUgOmkU>}70IPNTeZlv@hun#}=8$Ormc@<TO>%4Dc`Ol29osLQ#217Wo(p$shfY9a7dp*TR(&ND`u$e(nwNzF0fGK<Laony&ydM<31m@Vr~tA@tCsEwfZBkqrXMOy<)1SnJI$I0!(G!Wqy(@hq_!eXRnu22;APKOgO!?XY{qRuQ}0+nh<#($?SHI<Hd!fU7Y+($SdG+ABbZ*SC>V!NE7i-zfoo6dU`x+q1S2t4+eh63w1%G>L@AH7c(<lE7jx2($65c0xN@<+Fq5lI7{k%r66;f$eRHB!-}iwP?VB4GbL^Q**ekJS^Eg{%=ptFtf8%7kJf7O+<Wj+QPLNW-8`gbq=l_D{6y~>xXwS7m()d04zkVk$Cf#(B+l<_zcukGH<++TdR9nnWe-HaTD^I&@d&H~@J*6>Y_~TubOZ39@5O-l5IwHOk{REmD_%#DyiRkFnXVK}nK;pYrb?7=ZSSda~jcx7J-;v-bt<QkuVmD<lC(jrI(Mw7K%b8@H!le0X(e5lIFtYSsuq1kvu`$)4h8CY$oWo^Bd5JEh&>A42bd^q_B<@UrW)wuSLBi4b;%&IS;xkv`jKyMn&Z<c7|Nmiz5_>f>7o2Rf+fp7kz+Ui?JkJk#<WaU<^ve6E=g#pcVOwxx-;yodOi91l<h=42(BmLNYYUO(Hl>EO*4`Ajgx}(NI2U;{gYYGnZD-+7OvI3iK&OeD+`8aE7+5;&d~5B<ETY-&%D1+lQB>0wfh4c%RpXEwuorp&)~(R2SjeoT?4kU#JdR5yD1h%6<RB?H_E4==y?28DR8iT3TuArlhyDwM(33jPkqXAu#-(~*Vti&FxNJ<U&4~<vB@I-T@;pYo&SJ)$5v=80BI_95YkUu=DajI#4qVh&y=x9-8d*%nx*$<<^i7YA52JoKgZ|ibA2_kI8eqbqz6H}8O4y?r=(lk>eom?JyQuj&#-7XDn-bao1}(&I^y}*gB07c611%nIf{EccaU;ww(P>bn0&@R*EOn^epH`YUY2$_A=r;0}hE*7WZ*AaB#rdKc?#cp7*=uNJb!1JDUs=TBp6S9AggLxw9R(Yl-PZdwXn0}f&hg$dX&mdt$?{eoa&<rG6O>oHYSK~#7?#>;Llz6EVo!lTP}{tt%^;zW<Dbi^?zrO9x&F!wkSLNyGz>Hzk2Fp5i+om-&+|vJn1kOO&A3QktGHGtEK}1Uy_W!(X7)Rrf0+)!=Hzi@3mlboqX~Qk=CfL?bI~-4jN5g7qtks^-7#8!C+ti|Y4-*)OyJ8bkbWWrz)uKA@KB!jY6?k}^%0WTl71W<Qo(>JT-}DUN_{2ax$Cea)wHWfDt1x5mbjt(t#5xRSw|%)LJ%Zl8O4SEvBL3QQFnCU4T)iI%HqK?LC|<4jRF|37|<YmgrCZuak4PwS_5Wdr>hxA(J+WMMNl_MQ;j^Trev!cBjUBJ#~^@GnTg}#;BDoHDi~caG2Vgg0Up*SrbHO-ETqwV;;_zCwL6UIS=!l%8Q+0EenCBwnvpeZK)kDnA%8zPh=AAS3~?>rxX1&z(k9I9`RoSG1)KN7-C7flhW)=}N^(~{x1>f8wgt4rV8L`tR%oetnw>AZ|Mv<&3bku+)i=3%Jy}Zn_l!`lDaw|5hh7#yT%78^PZ$;`F4$o@qreJYV8&3ndNoeUJuv`q88Nm<LlICH_2B@~R)T^kshQ`q#$Q`xMI(A$?ZWZsK-`>(orVKpJL7D*)WRGv+e!1GS+8qHLAVA1<N$(2D-S6f_;5YE=B)ZkIXl?_@Jk4^v=tAFlY6cl)^MZ$B|U~PIxWHhG2ca+GVH*K49YDw+SB@iKI=TrK6@lF`BU88HV79D(&iXA-D6|x@gD~}Aut%1$yFYg?!>rnA|C2*ex+0FJrdGlhWlqfRE%!mFC4*%b@cHAYo@*uyl*Wncj%{b*|Z~^4~?G+s!T)~+aRBuO}nYr{5J=;0H5_E`35-_E{j=Q!lO-y->AbQa5pbwcQ*iJjIBwDLO(5Gu7Nc{f86<Dc3c(?c^dE~GNR(~gr{##caG}G6yc~0Bi_3m>jV%zMq^~F-#o^C*Y_x`_pF$Ji%~Mw-Z0{bq1dkWSxg1OTL+hQo0lsl^poYeI4BpL#QMXHg*fC+G0rMzdnzaK*}V|US<PbPI}K7X85L31xYL~hQ=u-FaLss0yXo2#oBKnh^Q_fD+B~%=#uXpvYZFl8&8=P|0F9?|`!HE56e%_ku>+xrWw3(^I+L}P3Fn~J#&5q2k$BbTlkZmu?#Z7?H=*K&*?A1~jDL?`^696JUVw2rbkh|*?d@g=Rh!0qooCekU!1pdW)8usLzG<L8*Y7zb+|FXO0`>#LQ(76brn(LUiJkT+fMp?P3=zAVZl8I?zq;#LFx?k%?ENZsE5Mf`VzU-(c;Si?*1uulx1EaYYR*$0OsXK55N_2|L%xvSrNH;<9`4GLI6boK>+FqFu8}(GXa~1H!n<FXOCs%Y8c@=Vn<EM0SW+8tQm!j>nb4+4);ZU&vBGzL};Rp8NvlQg~%zp#G|K|kI!-s0k8@nOj$524IRK!qIV0===%^Y+f6UDa}i*v!eJCKE)0E*Cc~*1YI-*6JWgZ^s2mW?3nCbC<lxW+^4(#ghN55*OpS5erag>Ya|_z0#XSl4hM5JirKjW$Yw&PHCY0tOJ_r9+<M1ss6x2jlJcqD`YLsW{ZZU~!fpf8NzNuTlG*=(Qr;Ui5gjj=qw@2Lu#>MhX_s`5xcrFj3rjU%Z`mmOkh+kdc9^0o1-XG!cMc_4?L!h!G4`C*nL#|Nirj&$%?ySKv#xn+?jDSF+7=)~9(*a;zDruyx5_VOq`1D7OZ@RMIztof@hCOXj8#mJ=5|2l)XdzO}6TpzzU4Kww@4)itSM1;cL+fET^{x)21;{lr62<`5ISx*sH$x(R3`{vi9u0!;LtDfVSc<>tn_+>}p<vT+03_i^%5PUzB1w>khFSZWQfR|eYRCq8&&`p;Kld<|G>VqlzLJSTrvblYs)&7?*e>(gW8H?>V_}uhJ$uavo}f2Io)PJ66kgb=(C)lFa0^SDz5uJ=F1a1?oT0M{iRnkWoAzgFr3CP{$|PuhOVMQ5raou9yjR{d_mUGkt%~lq(8Cve+^n#`zI+YOB1WaNV~(eiq(2{VjtcO>;=AM8Y3flnloDU&ANFTI+{)O?hM$BRS}VB-W56Q++P!zuq=~TWzKX>U$h#_@%-Cu}JN$!!BU61BSOahv3~+(28iK#N|MjVfd3-#1HKE`f@jhQNzvS<(l<f&SCF-yVJ6)xoT<iegRHpQm8%vAaw!ihc30>v4^>cG(1EZm;3y!HG=Exwp@3$*}57d|DHmoA$QLU`TfpRDQG{GE)eD7=)#?qYw7fE6sNo;Tmud8&{>{%cpfq=qj$0`Z|z`(Bj0(uahAXo-=+9Z#dDg*&KwNs+l6XVVA^<!wv-qekXAPgF%ITpmBy+Qq)%vzbrtCN{a?Imtl{TKVuu@9a0gA6H>kJ5etF;UYiebCol<gnyrjY-r)jz?gk;efie0C?Y<by@i+lUP_h)GDVY8wb<g)1lJ!WC8CgYok^CuVYr83P$x9xl8TwI!0;XU~=J+M$ojQ4;{mXAmGf0cwFLqSsneZ4$U3nWY>2qBQnUbhUebZ-4G2&&l}0XUt5}sy(}PTcwi*>2d-bMnWD>EskzCV1Yxr80?C=`MOO|_c&VQzFro3rA&NS6uJQ#>m{@BR%JL)`QZvAaEnI>r#z{zIXaC3;or1{F&XhekM_ohw=>7O_MamaLT8Fgu^_AE?=(857Lvf%2O1};Ypsv{)VO_jMO|C+Z)fjKG*-syr@@H^m`at$=Gi^j4mp%|7=ih*&VIzbJ1l8DJ3WQ|?2kct=ZfSsLL`sf+s@=uHRY6x@ae%GRFYr~v{0}5{n0gQ(=f@Kw^K34$uK)pUasb#&HsI*<V9>ey^ap6LTppr4;o_;yAt|HrMAUlZQGq*xRmz(Y5%MH`S*B&CxHi(vmn|UVD>xN%b&d1Ek3nSO2ka(Ygy7upFp@9e<~y6@@BzFTaqWX}3W&6aH~x?MHVCjIbJ?B8)^2n#0Cti>C@^&!!qk7A+>l}!5fK6OD}Afc@cXKmA@nLWiR{gUn}ni4Xkd_mFgO4-05<?vmANR6B;uThu-FUsEw8_x>7b<((wZE+M4t1_k*I0I!9Y)Qf&ahGYLoL(en{dl9<*ezNLd3PHXLcHkUaja``1sNX96lJ&{QWNr~}MvvU_}-Ntk1G4#~}b<NTYC_btvh)7h?LH~E4)EfbgCFNnbeD2>j`VCb2i3SduP#hO3gZ_$?UDfQE*3S902rdXTnoXMA*22D~*bi`r)eFGp*V3F!<=KR~NI=MM1B{JYg!`N99Bj;SEa??5R*R*<y<bN;`;$H))qfp;u8}!;Lq>3!}i2;G{sIfAeENejs0bwZ2A%hSh#7TPM&}_&=(lA3LGE$ftg<%eJAunqe$Z*oJnFlMRJ`4#_pnr2jLqx&{7O-&l1U2auE24o$*IQ(>rIXuQ3xW>Wpa<^4W2}SUps^h>_Q$iF#nk?Imo|nZmr<B~dVkSN44;+-?TS)!IOQFgETy6REw*Y9lTPqI89Mbzv)M6P3t^3L9(1Pz5z=V-rD#zvunmGM-dUh{VwP60!eKqtA511pQGW+YJ8rldX!l4$Cb3H{xc~*Dvopr`A;`sH6Z{|`@GQ!-jukeN5RsKEtzJcs&BUU2Nde&pJsyB6@<LX;2ck7#f54pv&y<i>b0!%{ki&qP-uf{k^*JI8x2;4#N|NjFL;t`)ejC;K;LC<Y(2r6hPmbu#IYr$x7qJx#1QKUbU9QEL8%C{J1c)t6YGhbM4+~7IiBnpa<&?arVB4y=On9*{xc9gS5+@ZUQJFmaZ?=P!(E~5GS`YqW8A75*r(bNKA?+-AID#q7&$47xgDjCvslWw!jFhYWsoFZ~`*Apdi8n(sNJIO7KjPLG5+=XU^eZnfK?y>{d^&Ms5*rrI^jI_!!i<`ck|mUFlj&B_?#VDQT=<@S$)=Z^s+%J3=$z`s`ePtO*|6+OkB>g@NVs`J(qRhlZ*XVr71-d_ks&wAX=k2_O-Wbtf-RrDm)cpkE8eK31Ut&SAd~rw$RG_!NA}_G3=s?Q+F?Ub2%H%Rlka8aNH2{^dgO244D0jlv7tCW6jqQ*=tdWh?89pvr#<@gW(o|IV8uDMCurn69*|Mt&#C+-OTtG#W@YkG<#o$d_Jf$bLFD74(p=Rsf)eHFI$!yBKd%PBgJ)@fe=c_JL8NSy*K->};X$km;13Nwc#l(=)60SNQPG}H>Js%EqK*s9adOLis%)HM6)O&SK?@pV$g0)D;RYoP|JlTX^cL41jPsQ#9D3hi<2f991udN!E&{j}z^J(LQfG#l4Gasura<G&VQ@SPovG4O@`{#9aSBm;|JY~J_I5|0oCN@#(x6KD@!)_Rk9HnSh=r7D_f`n%2Q(26-xCHG%nOoWxth^<oj#{L5i&4Nu+x$N+#)nI#8n=+&{@hzAO5&WtRN6f449!3{6LaG1`(skgyC*7O<l-+AeVTxRrIy{iuoh}<RqjfL6={MW$Onn`TUKMYHvSq$Ez3-^<O1&*J8sfM9N7D;dP;Gh1X)7Rfm&Aqm^lFF^JC!#yiN-pBGhZ_GnNj0vMD7)ciw$EKSkr<;%lM2&@|^80dsD#1_mOD-wpN3-m4mHC*%4APSH)jlj_{UgtqK!3^YdXx8&HMcey}r0il&&A6DLB5I~($RC$mKBq0nML*Bhu`nNAy*?08*}{0MV3g1cAa(~3ySbME*}RhnH(L-`U0Vmz<02++B|NG*V3v7U<sF!J<x%k?>ydKhc=IE3ufq+sC54POr+86LxZ{HBx9uB}niXOqKW!F8{67@&rUb$-#x1;jF<%$85d?KoI`;JmfTo_F#q0&|;ymeW%^9ZVb<J`Wr1Ggy5uZ>PaPOX`1Yh5Xh3;TVJ2<p<-_|iiv|yq{<CtR;JU%u8r5zRm;)R&#n)6O{Nj|wNYo301`!avshtI{W7@~3ot{QnhaOYqfew7Wa%Al#f8Fm3=%K;kD;3Yc%Ylzzz09deK?GM0W4;vYQZygwprke%uzfC%uV3E15&9s=E^Sl6=vX@qNZ!T@gEhobdr2ilNhZ1rELIOGhm*xnN1SUiZRh8NJFpV%n<cOY>W-1=HOqSahu3^iTr>Yv94Kze$?O_z%s_N0vQXXP(<5%`JF^d?8Ii^8Wkmy*LR>5E}7>sK;M&ikNWAU=*8xa|WXErcn6pvqd;}QP<D%aPeT<3@ik>0qG_~s#}>|t1jffy#j@j&;T|Cp%Eq%%gCC;O2jB`Hzp_z4vKt*R4){HbTmQ_h^6AtHQ2Wej5q4}}7eYy$@o2@;7&0Z3N@>Gdc2x`TrVavNB1o58`gk^=`w<fQ{khrr<(xD$ZEM5R+>LMcsYMwdQ@chE@Yj9W6D3q@w~-t!4`j>G4hyjOXT^DxN-b|4305}!O1;#3h?tN<X<7M`^aR*13W7~$8_UWuhEA6xtHct8PzA-hg10TQ7+-I$mb;6p)%JN>UzS_|>Bd7s|<(B(sf1tN~8(qB9$1O*^K9DuC_h8i!$j{wA>!7)HI{iT#Dj*@lB%IhGZY4q|+(?)U5DnY`71~>j!NhwTID@`h8y%JA{gvbI9CUj0Zr?ej-x{{m@AUsqFgGMx6GC(jOvcNkw^3UpV_fF0^=Pd8#bTHoWN!4kHrfXb}@SR}mPf!PGB^;x#@*gBPNEqtlsLJU7ZR82b>aMd_DtwZyjRO@LhKU^)#EE}zFdHbuPKYGyP#f3=Qvm}a4iXwTL=K4{6*8fK1PovRB2{bgga!u!vcmb8Vv8Xl5&T-|4yIHi2Q>KihATzUOHcta;W53EOEXew!-K;D4jd5v6H9(Cu212lR9Z=j00O>|#598HWO$$eApyU$B2U=)E|75Koc{sfG@23@bhbw4@_Gh_jwG}fzTY}k;HzGFa>i$`d=pbhDX!5oE^bEIMebE(%$za5b|@&##&=EoP}9G0syvlUBj(W<+Gyia!I2tkLqjuhnf;=C%oj2h=5gtncPcQ|(@&k(Z+EFAWqcn+`&7pK`r=ibbfYV#_XV)1ipr(OiY&=7(&@}c#V}bP@5bme&ql0e?IYrZebw2AOCm0!Pg|hQH0a#~9d6Q~3)I}^;pO!=_hL0QbZL3xFcT;4c$rLuD0Q<V8s*%e441*7DsH72TVq#om}KLlD-u8S`Jq%C%Z^yJp3q0pN$q8vKXhA$d+wvV)+wT8OlZQc7ZAfSEdI5fDqK<--8iYe-WiSO-^H|gzck})&Q|0(Sv;P&UWnUzqblcjCiLbDzc@uw!3hhG5(}@mST2z;kYmJIIwFBWuJn6SSKGshIzc6FC-g}jw3WJU?KztEg<_LlXA~=rus$p<cjmvlIu-0p=_7=BdQWG<&I1;#Ia{)0Y0zEHuAv)0lTU^in`UrtS806r#&-_a2$BjDuVy7FKAyKjht+e}W<Dw^Q;cz7#<3(h<2;9PUVa+tYa=L&B84!_d)6oUyndl#MhmlNNgTcaNg7>e98QK^JlBnZ;n(}+$}>uSU=)~99J3g=$QO(jYzYoD8wrfiapf#u{&mH8Sr(^U7fgmt+2yj!b*F-Sx<DJJ%fw+-RaNfLskdoRV@WWq=HA8LD#h1v$#IP1mc%DuU?PRiP#6y?mIc6rBE#pY*U_Fgw)U(Psp~o~9Yy)=&|Rt#zJ-C6ip9P5@bl^1O4e%5Nd@eG?)p*m=CJ(ep7#4Z_tI@H<fhl@d);2lo;_={yn&7@&f@oJrH^cEE;gP}d(vkz@1CYIK3q1*u%~Okk+WFY(VsQ-ZV?a_HVzmC2<Vm;WRBubwH*%@#|MW)<D{Ya;yCq3F55F39ea;}G{#Ef)c0X?%dnBLKnEMvpWcJ*3`BC%NFl}nKq6`|QH)$(=v&rA%m`gWSa>q{vitxhyC*~iyR+<dSAJb&4(5-ywo-&Fuj1msaZ*%`E%%nZ&X0aQ&$dA8a#U<!TtrkE%NgcRmQ`b_>&l)y!CccRZ^o(dEMu2OgVQ6DVY56=$W&-LgHI(>D{Gt)J~;VV9F9_kZMm^tP?@@zIF$<<&6KSCYtnvAE*OjGClUz@v^-0z>ZD)&C-)46BdR%qqel6$gv}rwqz}n=*j#PIZ_21tVUCDMOoNG<F&L4*izWP0V52^jegX#n#|#zt#-wx3OV$(1x2`jB!zQmf8yjY9x=!ZsH>o8X-^A_Qo$*opZ1%6QFh}vcWNd^NXU$E}%j8PYIx8O;r(%~X`upbmC{F022gmB(bX{qya@J?(Kb2;ltmGI+8%bO;)wVZ&%enEKpQraUK3stn=_7^0B~KgkM0*mGh|7yx4IBM<_DarKVt+=-{)^Urw78{+MybY0gG$mxGd|!KMTe#6D)otLdm^uE^qa{tk*gDGH(mGR*fNp{1EWEmtEwBMks(i;94)uK(#w;L4Y>Aqr)N3m$jLC>T#=$t%Baq%TSIJ<8>}aB3FgYuZ=4c{*wW<+=fuiGQEe-YZXVE_UuaZ?R}HVBq2Xz)!pSNStHA7@Rh~t=g|l2`S#Y!2Y%Hg&jEqX-D$T2)G>+0VK>sd82=vYM`<5*#DpzwtGrpT27!SjM81}M^g1pLcuGo;X1{fi*!6B{k2-h_9@BqSq<aAxvGqcQ_*n61d(GqCAM@GiXV1`Gy1DRI=!`(6E$Hp}eot#Y4{RGMh)N%q{`-znBCt2pduIsuk$~)_Kr^yomE5M0ml(Q(wb>VW>%zR?*6m{Wpr~L9fO(vaP9(H-Us;Wu?tqb+qqFlCl63Ss52%Go>$|kU?6_rrXt!Ys?+c>tFTwvBR3Q`cODynj;atY-YrK%{@qfpMtPeq}smVv1_$;-UbFjpjQ&4>Eo!E_WJw3g=q6|}F?JfbE}O<>M&x9w3*Mfu@@Q+Pn5rI~@p<888R!*LeGG82?#9#H1`VXY5G+8kwF3Uc7aHyjS-cDgj)1ZYYvk9zs}Sut#xitnZrUEkZLRNu4T<cv~EH2$OiQ^w}+J^2pa$hBiB%8=eWh_P$f)!y531YMKCMwv2?loh(LTtNQu){EyHHfj3rB5EOz{Bf{dbC&#G+F9w-`W%hYi~jYcEu;Cb^-Ik~t=2qAGfOlQhM(Qj$w?AgQM2_e8a;gc^zTkkNCcFYs6>@(rO76M0>eN6EFzLhWishNPm?6q9>gPyRm)K1q}VLVQj!@(7#IK$5C8xG2m}B<*c7Nr-29kHL%3@ghTgd0_1GSx3^s3s)l1U3Sj<bhG3nXxlAdHudcxLJ6G+YLOMXHaL>!sH>!mi*Z~Fo1sae$XQwx9Eh5doWW8ioZm@;SdEEA~u6YgD<OZu4CF2slp!45v<-37{2)d?N;KxI-T+3>DB1Kx`@5i*v|Oow~p&9xt%mrB_Pg#3+#xf>t@{EQ#7&y+yu0qwOO(}C7D-pC1EMXCvM$ptOAFvgQv&9<`rk=MuFa_yCb<L4RbQl;bor;rgRMp(hrn_hsq&MOR6^?M3<?62XDaw<T3pMXel1>#?Dfi{27B?N^)Be8c)&h}B*p?l{7HCQvc+44SYi!W0YpkDHx>?Y$Jpoo<w8H%R61^`;SyG~_m<(A5+a$&?x_60`UVN53)hY(u=Mk`xU3egs8_c;v7M9P!TOG66?{qU+BD+V{)&7!0YuKR8TDgx>;?)=qWp^6yu@jQ80AuTGt=bwBFl8zML0q-KuQ4zwy3P0Hx^du|w;LAPXzE#FOyud$MOdV&J+0mbO99N(QX@;hDy1i%UbTPK-rA2f-OhL0*UeRf~Fk?QFSw4bLw`5z|k&`XjzO!E^Whu&mVn^P+X#~a?&WJn)-o&_aokWmrUw^}6k#pjxAuG(&lN3AwOd;wI4YLuS@6=?X13H;S>`$0#N|S@fNT5W9iDjozp_YQLMl{{yF{yA>!z0qJp;j995)}T+@}R*Jgi|*Xcs&I}hLh;^g7BWu;;Hxq;@Bz==6^Z=hQ8HtAd%6E&ki1ts&@6i%POBl;mmkJJDbq3-eh4kby@&V>fy7ULENX9xtqUqVqi%NLfdb&kiMZIrvq~!Y7bn(8xS1U0~T&I<>WsjcO}$h6i3!Edb92(?c1mcQpfS(;}bl8V9~?u|8$ed6VNzFyk#Z?|5~oTvNAAh!M2lwF7WwHb8iUe-wS2bTtB6%HHJ|x2|R=suu3{UlNdVWhfQTv4gs4%7bL;PP&WtS1QytYVa9Ade||RsNN6I##FLE~i@>P`!}g_@&*^D(zZvtmsxvpKlnB@Q`vy7_{%(6mN4t4a%b%D%Q~C8_@PkbL?k6eQdsu0@LFO6FKZo`26UP<29^2KGLIi1|m27#ooeF^mQ+4=DM{)RN*an!;a;!pba>Io)lx0)MYF;1E5c0hI+%%0K;|T+TJ)Y&F7Y-!wI|H#<zH>#bvXNIlLY65WQ)O3$L4o3%W<ku1c)#`|<Y4du^I%%6F@|=RhMv{=AyM7jTB;$qW&&XcCsd1!S#VcWt&?2hnTA&^&7tq&R&K<;d`Q3{3+7)%)Ux`RH*yHI|1j32GZ}D@*II94eO;a?hA#b_<f{x3Y*z}hvXrgh-HYHGj1|+tlyCnZ4Q095#8}_{`h$f+aU&;AYlgf;J`pgN9#W`Cu^A(J3g_OWNJl}HJKHIZ0BJ`OVMeHx;l%h{+>TlBl9umSUWOl%0FqnF-U358o2lyTp?|$1yCoAdZa}aLZw6ALa`x+TSZxDk(n+VAyS;vp3Jw5%VUuDcMglrJktOrgi|7T3?N^1ye9P8d-Q$+AQ+i`;MXxjEtV5<efd24<j#!KDeT!Xw-#>u7y?!k-Y?oN;xtrB{g<qN((3L!#N_Iy-jDuhUnZnc5roS=x6Jsm$OAv$|_0(q8CcR?_nG2BdU5fFXexB@F`~)es>;-no34}5;F4$ueySfxA){0aWVT`djC`uL&FGf?2s=wE09%#rI(@6<Uskr1Um&+eyxFARBf_$$Jc+Olvo|8Z(d6<&<6j1dcft)1<06p2oT{4FNQAx2Jl>#(@Rr#8Ug02LHd)H!75o3LN2-_p%JI-O4vts_y5IomIJ&Z1Y!XWzulMTB1n5sWnT1jG?ikU*@UDJD@zEKdg65=0^6)&cYj3pWIqjqB97^RclVEM#BNbfEn?Nc@&j&<^{3qcI9i*0y=kZ8;cPA=MFTSBG&hF_KXWq{{JU*oUT7l++KN~FG`9YiCH5AO2_oEu9#vUxVlJTrnFauCB#Fwm%hV-o*us(xquh9&RpmUkDIb81CqsEb#~Y_B_q>DT8%c&W2@+Ox`e8i4cokIlH0p|vcMMm4bt3^FbqY5(MM3@?X2O88*Lp#8mOnIFP13EDcvcoqvD{vpBdUt!Q|rnp~C&hPZktwSK4D^{GY;jsUCXotC!R>#6gyaMOa&{#V08TW$K_Y*IIFQ2J%OwbiOjuc51V%I|B$|}UN3iPyCUKR!&UBe}k7WPStKxLV`wSUS!+BB>l?~KA5xCblmxnEn_u3>9PT-U;!GwBb7V12j+;dEAfla4yG$Hpi`8EO`I5jmwA(=hV(b~$i$<}mMs`MkKOdC1e*J*LU+g=rCNdKt7(>0mKtXC=-T3p=${BpZ189Oc$^IX57PeoTrVB4Vgkm(+DQU0ext&?^?is(C%eYsi5G*!>mB3~xr+scF$eeqL{|KJM0U;_jktfbDtu=S*M=L1BMpAT(92`X^?$qmqM;zMPkEIpsWIY*}rh_!<$Og4TX<R5U`5z{qEuBP7a5!de*wM0qQn`kkZ1pIAniW}jDGiAhAjH5I&p(3>L9e?=q^UDsm~4(*G~91O0DA4NU14Q%mw;_=v+Ns$+$H$1)GV|bzQMHy9q7TU#aa$8{Gy(`TnRc=TgG-NRYs7@9VU~l%>1W0amgR_gowVo=y*l^b$m@_0OebMJrJ>5@Gj!|#roK(pMm*U{;uoroRm1tO*2L{Y>|8n{RS{*i6g>)XXBg^NC>V}J!rb6tvlZrrVS<7bDoigf&i2qIMvFJVdcx|KyYmWZavt|S|5)tN=u_*b(yw)lk!ejFHS4l&K=soyj3(v^v6a)aw4L?&(Rkakmky0K)F)2VdeWEs5&=gahWAV9Drz%OcB*MoIW?>nS^r-8ZkDiu>_N2*~=_5||CQw$X;f7Bt8aI=D%atSYF~a=9949vfAvs(m!$Go<k_pt&-f+e-XNnY=zni=B{<2WSlFIH|rSzX#jw2y-H{ElQF)nn~`rwxG8vi0+t~eN23nP*`@+_2m8-BpgJIaf4_$B5q2SF4=$8|#|K4X28gCjK-y2;ft*l<?}<1k<3r?~!5;cS<xC5=`x3_7}uEj;b&ijNhRToNTJ>q29)%AE?n3Y%1tyPLF2J3BgL^-vf>PCRg9?9kHl^)-Hp3|-kcZv(qj%63<@5at>y42Df&?B!@EjzK8=t?<f59H9nvs;r&TFZQ~43>f@4$voDdl{#uq;>Np5fBBTkdc;C9MWGBZW@KC?sr$v+JHG{Pg74tf2E{>B^ZmV53|MXoSY>JETI`NSHi4SgI~f<38CF(r<R)EjGR-W*fkhgDTogl%DkZ$0S$-_^#S|>yO!<*zP?LIB-w0`hN6>rS6Kg$pXQW2AQAu*c%9J?H=4iT~+84?f#j-bPqIp0!rbpYv>Ur4x`PdSd(yX<~Ho)WJ46FwP;QF8t$2z7|hEZR&hf4ggJ;zn)1pLQ=)x$Eh03#SMTQ{6xTl7*YKp;RRIz!wR>ln{Eogqh%Kkw~Q7z@$_%p)r`Tm!!W-%0~Z5G;)lf|yjs<Lc?o_@$mE7#>Yfqzw=iCATr;$R9Suq1l!_o_U!tdGfrA1xOodcj(;N9)gM%nOz;n9ippaG1_dfK<LMwfMOCnYU7h9Am2`O7#B>DbP&MaD2#<Vd8l|1v~?&E_Pb5)3_pwS5DgT1@-p2GqSeo%sM4V^B3TfTcBO9wMZk7-33`!WvEnZayHTuQy2ns6_`Y0x_jH*J<lh!Ks3a050qj8C&l%}?Er1Lv4^?MDn-JIwI*d+{U}|H|)h{(LAwWv^k3cXbP~4vZBuAj9@QN)zPjS2zU;LEw-;ey#|9GGiL6WNwsjWsG1IKc~g5!;p%Tu}jYQxDLkzK4s6tJA(uA6~?(*Pc*l&w#s_x?c*{ucQpe;wt41B!68Y@*KC%y3#@;wl0;PSamkTK11fh6T3Z$wf$pYI$Hqk78ltj#IDWEdLQGIzcnRC7+i#l8Zk-Uud2Pwxs4i34?zl+yMd0z$K42>BD=|E75TGbZWE4s|YXJ5LDwJxT^)UGLpIIab)OF=na6g$0H0!)l$hAZo{*-4h1DKZ1kRF(Q*rh;51?NI0L_Qujrd*Kv7=hpJPa#MNorU(OS&Xy*B6g^iLE<z11HGp)1mgZv0|vpGAy8#8DgS4mu15NDc=0688-rufLqY>N&7zB#oU;1DlJQ0bOmHzaVVvna#{TP`#RVra)3!rXCpB4**ocL5Vd_U-9-^WWl6_4r8RtXXPRwFht#Ytiq5#gbygqMr6K5@$NCJLSZ5K;|=`vb~D>rB;YPg7}_U#7H7x8IDzVb^+X+WsMP90ud$$gi>|=gFgZGp7IT6U%UIreR->tmV0vbBDkrpuxFkie<B4SQ#b3y#I1NuZ>3o<pGc5w_+Z6#PJvmR0MqbX_h@Pw`x0|L<01)<Oa#P$2wOInR!6(uV!$&z2ZeT;GJk=zw<_D!EG|l$+xC}CUG@M-`?Ij>(SrxlsxALm3z6@w}eBH9pD{nO>@&d8ZZO28@6+D&jx@SNoB}{K+`H+~hwkj&qIly0>um#e2dzsQT!o?GDE)5styltgW@(hBqgIcNEmVfEJa_ykEi);B<V;gOo(w$uQmC7l4y^#^?vNZ1|!BXfWr;%0nq{R#igw;I)7@H;cmo>4L3I0CtzTXfRr)I`K2u0dqs79)5tWD*A0xZ;fxf*45ch91rxp%v<+oV9n1}n3NU_U_dPSZ{)Wgd5q1YydaZov!2k19*^on{RC>Xw<_3wZ5RpTSJ3an!DWrsr(^jqK1s7!b?PzZC-*8r#U55o-Iy5oP2^U8-%X#Ol%Ezn<(c-<nvyxd>kX&6EiDq+6Wu!7yS9NBWAkauBEu21?_l2pucRE|Ur@8Q0<d=eA9Kbt24(xU9BVp|uA!`eCbBnx~v9;aSpAIz!0OQzY9b)RNb_L?_~{LYezA1e*b0Oj^ar8V6I=R$}5#9^*yXd4ec8>3~^0bByO(QoG!kyY5o8y0#)az@kuiU<lZCG~hU{uT+s>9Srfq6VeYCt$!0EnxM5~;xNz=zUADmM9U<2)M)t!2ah=zu+Yr(SWxrfgu#}zvU#$DlOZtR;n3~F2jv#sThnQ}3Xrsk!0S(Sg8;Ayti24VbAw%hH27clq<e?1lRRbybLl7q+I1vq9oP13PcYMn*8=!r0e2SjuK^4k)W+m2W~BKHvA5iY(dd&;)%4DFytm?owJK^PZd)g%(-K<a^wYt~KRc~@*8{#Spo++^k!b3fck80NB}n4Jac3^?t$tj0cqUII$z4i$=wq8)!hfm-PkofAO)T$Dz?6Xe$Y2wfr&emPW2MN7(7`y;a3U#8QB~^aBW_D{T#t1~33!r1dM2c_1nWZ!aj$!?6%o2vqrH(3{Y6*+r%}(^t}zCdsb4z}HG#qkK3|3E3SQ;{K{a5Y=;?*GH>k4PKBMF+5_{@&|BdM@m0gTkwmVXq87D$;GObv5HTgjcDS*0@9%__Gq@N!`V@Hoky>Z(C$dSxWZE9`?8ZYt*;ZQCGJ7^WfrdTHwAj@NFN=G?@K?OiK-|oi>P#2dPohJbF9}e)zI2s@H8hvJf2^n9iq0YFoOgf!D_Qy&|{XC873xw@}!UjCF>jBknxtN6#CP(PZ7<r9m_Xj)NFlTsM{NfaG5E=|yQQfv5KEa{(wO+}qZTIT-MQD+$F}#D8Rl7de97g<4cDQ0?Uh(W^?54Xv5&gsK1n;BZ7~9XFQ}pZKa1?!HlpWA0uncuRZ&<R=tVdGz!vO}G#b%sZ-${F6m7o$;Er*a0k{XJLlZKnzdmF@bfXQVP8gIq01JakL=Tfug?_o8#DVdP55{slaOvHN4uz=HRjM<rQPnLZU(!JN9Ch<S3+awym;a5`YtvsO-$j@$H%C!H^&#$}I_xB-ja+%Zex<H$e2+`;4HHgc3<?npm33(-hEIFi;tNUKO$>m53hAAn9Shl-5UQ*<4Y|vj;&>d_A+#RB4cG#6~&T8J2*}Ou}-ck@7L&LyIN`SSiI5+&*$NltMHVgyaBLr%Glvg&8#!ksjEa@q@eF7sGUIlE4CN=XQ<6^h16+|v3*G=o{4=60@S9-TSVa^tT5fi&;C*sur`ko+I89?BY8z)@njSi=Bkvw^*vIzOrwc^C;?}pyD$r);0k&>%1OD2$vximZWo2H6`D_315t0dt-j6VkeItVH0{Vv(jbCOdtG}=Gy8|H;#Z5k7{NH=7X^qbQ|piy3-fjvvDBfeO;DsgAO4nBddzePY|$C=}yH@67}-9{ALhmnKv8feXwxss1H$<Ap<vDk1ZlQ#ewBK5??aSOCGzH~EG<}FbNE}!42OcFdDF%Ze1Y-hejWy+HafmCx!bCAaHSq4_ybPe>Dr9=(VLfCW#yyrNGI2_ZBOn40Xqp*J)vc_k{g8c4YSnjZDfj4A<%-3j!R0}N!@~OA=1UCuWl-D9zCVMqh8@34ka?j`GF`gdn3HeVMlmTD>MO?szgAE#b3`0j5c>NQw<X{3U-pck-EXrp;M|rngcr^Va7(=Y5$EAib#jjhVU>cwYVeD=+XsJ-<kje-`h+%W*tR<qX4(2|hdahRSV+G<mfwqmhYCK(?(Qsuc;|V%m^n`Z8X&b8#xYe*HV4(O!YT0wNB5X^gknmEp7vb3|vrId8lxq~GAApj5W!&E7=x8%ag07UIcn@2@Od<kwvF#C6I9PKKJY5y*kMbrgGnOT)Nr40URmcRFfbYx1aeB7R2<h<P2F!j1**SXcrrt8hGO}q9k(FajK4dvQR+8Fm=gt9?w?K?hIB-^*oNdvFVdlj6JoaG&JcHVzRk?;?9hbNBxSK3Zo#Sh}&wj)Y?zdF62VW+)*-k^Kd<Z%ZiHS@PY~@f~%+F5J1!)Deq|yuYH|oUYMN9B}Vd!g6JKBqh>!Sf3gU^lgLNh~m8RZ?}GM453gA^JJjgt;aMIVZexx0Ft$||ai6DD5n)l=*ktRh=8L9N?1{04mtm&cF1OU(`ooS^8-*>j9AFb*L{*C*V>iJuP!u*B?65;?)COwzZvqZ9VLlsT7(1N1L~a~y{@u7m*lY)NXF<IbQ<4Pd-2RK=i~NDQUs1ZKRBYzjsgV#T;1&jn<I;}dSA*I`*%jdk%VUHuzcFxD>}pudaKTS5diQa)xFR^t?Cx{;_bMdib8kviD)Fbb!eO5TKSh$0RXOvh85*a<J~{`D2T1{-jkab7YBT+~E{-QQoQ0sFs8r#!3IlMLu;!ZsLt+7oV&RzV~bqrKmLFn_q6ZNujVri(n4#8W}LT4bvTKQ|Fns?S8%epESK_oGcuMDm+O;q=Ei%&-7W*wYVifP`Ivtm^FM3HIrJyEuf1tVh)%eqIkHIhCWmfWj%?DldEw1LGM~?uRus7jH}r5V75zJ-u3*$m7@a$BxZSFq>L;zeO@Wirk9<=CUTpW#DZ80|R9Ouu(8I@w9w8BlW66JatKqdDdee8AlKt3-v&T5@L-kJdc5stkYfSy`ecF4e-`lO9ev4FGnxoqp+(s`b7;RHCC4zJ6Mi>kg?I4dFwp@jr`dA`B~k<U>G5AL<o<<Gjz`!wSFKYa5>0Ik^QI+wWbhJZ(~Zlk_&YzCsv=FT@}KnP^Iv$6xn1~v(GfoWCoRlPPq3o-7Dyp_YKC<s<+vs3;D1x-*_hSdMm+em-Oa~QtVTn3TSCo#aZ6E5Tev9!5^1h_J&EpK@_+ag~aw8hwr&H!wz;^IF{0AdQU`~^*b~HLdRojlf9ogt%1x}KB31MlHfO9NGgXE9;iGgd!EJS$PXMk_X^E3ABb-1?Mq^$Cy1=IIluObnMm$A!tldE-SWi`ou*#|#<B304jc#wefu)Q>IsTl1uiwYB|{@GyCdQP$nhe)xn(U?`m)pFsNf8MN5G=mIL9CwX1pK8=jYV`A%YW_Pj|ru6)8Eadj6BA?mBTX7z1L3@(2wr%W_6x+_<@pGIzEl3W@Sa%)E;sA>J@c5abG5_vyV6DA(^uu_$>iB|Prw%}6xeAU8qu1t1$4mk(fGY9xKC?^W&lm_`fTF`rjLH*2ArQ^a5lWWj4pf2K9F$_80fa0P}w71c4tQrEO4dSA*pqqaLuzcjGw%I3?bk82mDpXecdNpC6UH<V0Jj(L<=dh4H!gDoWy0`3lgYPxO?VF50~NhnhrYHr7*Pbr7A5H)fc^B}BApM)CdsdG*}-V2gZH#xI0Z@*vr>2O8V*rm?Wcj|UlrsJ}DlK}*f1+UhORTlkWy?}fSjolAwHpJrnqtz7smMH#Mrj)g8sZbg8q4v)Z97XMMeQ)DldGkPh{%|Fi$LfxobVK)DCnQU;HU|x#Yk7<EL!g<9(*!RdV|fc)`7Y4&P6SI~!6x&yEiJkG$WYF>ZJ+ix1u3R%^PVa*r+C2I&LKSn6G*8M14UtS1%%kP;2+M|&he_mrEWr<cP>86a^1C0+;(sCe*y7FFt9zMDxt^h(5N!SY&*rD##J~2j96p>JVYAdJ&3bo1)Q*I;Ngj0<LCUbG?VCs|5~Qs7|S^-n?VOhbb72S7F<>_8x)~=S!@iuhBu8?`r2?Gs1r@u5Xu==qdN!{K}E4Lhi6B<mn;Pu>4@gO)b<lzqBeK|*dp^p2JLx>i`LFxqyaifG6!_^mZ9}`cE&tCZuQ`{p%$<WU?gj)^t{DzO1Yzh0&QcgvumE|ZlG!&<)SsR$j7{TQ`g*+UPRf6F5sU%-2OZMnci24*cFWD>_ANKh7Wp{iQbsk&V8mPoQp#Nr3~p~-jQ)5B~JyNSY(lKjDX{o`<fQLSjc-W#T!`$2?qosAF0sU(%s;B$Uel9HdW+c064zz8MX@6EiTo0p-{Al#~qIYHIaHacq`yTW9oM!W2B5~Z>kE1A|adH@}{#oM0W|Vl9<lcSdV$`yJ8PNz3u6c;k#~kf6o1@pnJy`$G&qN*I#7^>rgv|%z)_$Z2TVZV(4HatTcEgsKd&liY)JAofMf4$It+F@H*CpEG%$cQNd?35PDH>ffgTmhGVjsjVplOLQpv^1rCH(;H#TNEuN;@;iO?KxhRGoy+NuMK#Xg$jR|pnT2B?YCdEKXnWZlYxV4!Z;Rqg3X!vD}LZOQLUMb_oNu;5;+vj8|si8xn?n*#FNc3pOfd9$ZKZ%qy&1^1GV1b51dh{UYQ}p@4IwXG8dV0}|er92WH_gli8f(xE*J;gZqU26Bg;44ik<i;6h(|n9XCs$<iRIO}=8P~oi$Y#4bhs1gkNt5GSl6L%w$cN2NbW~qQhx~ei1vf?*i@yJ(xK;OAur@CSi;SzejUSM&11F;Q<5#twxjzg@rt@7!>SqJ3#Esy5ERY1(}{uJ5S$EcBmAf?{aT+rqXkOy_6=L}IHSv2wPXA*20>wRfBnvwnBGdsLoBP?<ZMtOCrEa6$BG_~Kd?CVIJu%^kkE=zBq<bb9O(U&yzN3CYjgVPBOlrxH|piV(E#7D$De!MRaFQRSiyvWpq#MT+SJtrH(Vy@!4zxGc{XlVw#%p36ej=-5bO_3KuNuNJPDW{yzYI>8sn9Kd||bScT#MV?D6vbb|+g+pgMEY0_3fK_`gU6@&panBxRV!XF+`qp1JZ?z+eC+dA8Qk1Da8a0}+j&bp@%Ssku=)-6+Wk6jC8y-{Cl5-Mg(^Gu2c-1@$NdpishJw^z&LDD&}K#FZq8AAPPEJFq>V(;;c;ERNW`u$pmP?-oHl`ia0epN{*#u$bTtkkeNzC`51`MH7rf;*HuAM>iV5C^}jRl^IKKl#n)ngPNBD*VwVB+OBh-di(D39j;&-Z3&S`>F~RqO1<upBiH*Pj*n5B!5LI#V^NneZ+M>5X7D&oGpdWe>KgWl6I!FFcyrj9<IgA)IZLgRsik9QtaGI9h16i;#Fz@M6W)RVc3426Q&AFwJY;s<sd$?z?<7gKWTcc>+Q&CMPk1Z|WMTzSsX0IDX(3|zB%gS*;BTY`EKqJKL%)aAg84RN%7hD_?WaRJVr)yXT-`hZnr-?NarLlXj~B#|orG4C-sMVI;F~7b8V{>K;RR6!0zvp89J?UjE_64jnB}WLQ0)$?CWu&p%rm@+^4Fk=TLXKlOMM6@ViKo|(v^$Qsl$>!Y*;KHLtuPkQ`rc_cS;y7{3cVdmmU(a?4XrP*HkL-vtdq7-Euo|Twka&xRip7qz+Hr)Ylj_IO!oC1^=rv_lM!tg^3$Geu}J7jLk6h)Hn#e{HOXL0a7p_h8f3hz3I8OqHQa<^lcG92#Cbb5uwU%PLDUxwH+F;ITNM0{1Ee_j8^A?nojfe%if6RR2-SE64zMLBltoKQ_47DfnoEV#|`cDU<=)zV9VJDM!bQ&yL8(Hv<8BL7y@-XXIRHhp;Ljm0^>1|JcI=<zH-=>?bNvZJ;H^#DCaBj6X2l}d-vs9c0E9@$K4(epbBrw7(hTF?}~$hq(QOkS&<S&m{8^!SC<HM<rJ`x@<F!=UHi)*0eV{Xr2p}D(MCcw#p5-MaR@2hxYe7*5lT{hO470X^?G+8Xcq{ZlV6TR+!2*&UKEYzh?Kr=3r4mM?|1NC0*Y8ANGVN870#GtWfEq}Ivk~euk+(2kMR{6*JjRYmQQ;#V3l4epk+^|nCiaFR~@VY)AN&B0}Z^UDT75YYrx$1w<U`2y+9?dRyGY$JoERZK8CA2IMtt2b<E_(FcL%Jm?_c#H|w>E%prr<l48X<M%pSO&VX8u33FoXh}r<legNL7fOPC17i}@AbW+)3HWoo;64BQY)&u_=I60TgZSTRfD4rLoJC%66(v#yr4cdAIhyYq#07ohH-BPi}4QT>Gc`hv4o}x6NK5Ll*y_0KeAf8Z6!0l3=e6!I2ou=i@67t0hhb1bPIf{t2N3W7yT;dNG&cPUn%ug^+DA@zhAGQkac@`-|QZ|mzSKOUdHdY#`Wo`-1C_kvXD@RtrfnqmkaHHGJc`;HvU4=+=!G>U`ilJQ{QO-I!s$ZNewDJe84H9F@FH83vY^gjvXv+E8p>YwfHX;|DA&jPa47uYi0&q+aYjXSEc;VNiC8HEXiVSEF@(`Dm!H6A4%nTfam|m8I29f_Y)<6I8?&bX_*i@w#$-v;VEsdSZqW{Z!w@-wqhQ!pfSXpYu9Ay-Xx`w~Sqt2WdDE?5fV&uahGEYVFrqejZK#MB=qNq7y1?64CLSiV6x`0880s%*uc~^v>bX|q6kyH+F0VT`Q=9CLVTTLAybhNcTYSf6dd>QmcFhF3`?0A+-MvZMyOllbiURi!M3&XDcs{4EbVpFmy-ujrtZlZHyZaGt>JT&C0)b^$|$-TyondRi)Vgz(vHN~*zTH6{|X>IoDmk}`v_7(S<qJm)G5YsITjdMzRZO|x~3h?DIdp!9{mD*Xi`1o!6Z;c&r#AkXW&V^g{%gLX-ad&V=zcIu#i65^hy??_;%P5L1km`s{1`|t;CI&X)QS@~}@WPo1Nl`org$9BjUcHMwwj#Y;ABN#t7QkovvXEW4?7~a9wh}(qZmNf_w*zTd*75eI9J637&##Vgr$_v>GK|&PuD{Ig1tZ2<Au9|2oK22)<wf&dgZ9?<t4#slKL~xN4(~{tm^U-<qZf)AU1A>9*rL{g5dD5f!-<5^4s|b49~*XA)u0CqRz5&wI*40lP`ZL@y9}P_F&B+F<bk?^Nv~yJ7X)GMxN&bVg^*T;(MOD_T>t*tl2Ao5L}5HAD6EvZJj&L^#A=Mg`Woc;;5hp#r1|y5pIfcMiG=b3c>NItA<ngJK|5zKDBZCBV0Jy=4qZJC2(WjSD>vXY!f6FnPC?}NltH2b82F`%A5{=8aqX<^itjzV&pDCYo)w^?9vSsO6{e)_CtBo`MIy5VLN#<JEvzzf+P_HoWxV7iX5N427G$1;$GPfWhc~c6u!6rJ_s--`3{^5P%3SDFb1j)r=-$d^^#q1{n*Zu0;~PP6YPLx6kdfD4m=o9%Jn*7Ts7_OfUsKx_Z1pP4ro|mZj|fvn5QU1ag+-{oc1FVbKG;XC76ry{tNVpr@oo+Yj?SvQWjnI24^X%`y^b%+wGJ>EXq0oG0G9aI&)SSax)<1lRjaT8uqkGz!#Y&DOi=hDiPtvN@+o&y6$kB3#c<5rLaO9b-tK?1?HYOzD-JY*y+CF)VsQ#OIPIC;VA<}w56WguYYdI*Ya+sL90SxbccZrC^GrJ`;3}n+xQ<tLEkPQ*8-}0zlZw3@6#3DijIk!JSFb$=N@JR~ag6G0IpiuT4O{So>nRR)#0vgpnTd21CQ(BQEC$8oUfWWYNANGanf>;_l0Ls%+%6kbN4fI_+U^}~CO%#H!-6o58z@|`QB+_#uJv=pMg#bHAXId;x8Pu;#T4GHl`(8;BiX>e$nGlRu1OenyCE~x5JZ4<&;8_qj~g&e`Tw8Hg~*8o?~=ZiO5}uB@F{ZZZdKO<JR)bO;wJi1e$v<NK<q~uk0NE;33_Mxg|hl)ED2Sc)d$aIB|4mtTgC4}^GaoV`W?Imb8$Bt7FbE*v9*&-(7hWKYb$watoK9M!+KakxJM5`ksw0@|LEe=M7rVSB6}kFF~ZSF$-Z&lMxhXWipJH#Kk14hCc7Bt))&xrC)`K`6$qD3ko|l%+kPXRQy5wL<Pag^M4@0&8NcNgm`IpX<jMHqeuO1*;|MMqNjw&S17Uw}z5{W2p$C9`USf08v++R^gfS9|D1H5YHr(Uek1a9<U-D|z<5MqPyox`(5!NL(#X0(1uL4cn30@e(6RC5ZUby#H-HTkzV1jN|ls%pE?!W=5Q%e9e09FA7U>Ew8B_x2o@TI$|JRmEIC?^2_{I}y*KZl1)m~pEQmG1eY&bq+Cs2o0cL}ebMFkU`-w?8A4)N%s*+=HOyzKW<+HN8W3Qt!SCwmC1R^_B<bKv*oZQ=>C)nYqK7CLE0=@$kdO3>hWYImT?4<T?rI8GFL><G{a`_{A;x__TIEKwP@IC2cfCGx4JW9ZTvEMl76~K)sH#g}Kok=(@w`CP4jx9?avV`XlD!Mpe!6mL1xyE!TRnbx1^v*KCv@seDu=%b6q$$|2Z@!PW$zNa<k({~p?K0~RtnCMbl@4o!&o<1rWbKGNB=Ljxwv<T(`ha0L-_z%ydsPmmFEJQdWZYsYZouyYuQc?{NFgsRzqQ5!`TBZFbr*ouoVvkct)Pa_%qaHKzf>Y|Zo2tDvR(&tAEG0$57V>hP(O9dBN`O8)YG8!IRl8gAWwpK2zm_4Jy1{>~t+wY29gvQQ-5Qy-)KtCa3imrvV3BekSi~fAY+mRVF7TLn%G8c&d4&qFY*D}eysf%6&Tx)20y31uP8AzAAZgJ~(kaU#MI7X$@KUR#*dpgHXNa7%<G<N(O9)Q-c<_iM((j>;(3POr+NTbZRS(8}rU*Jww8H$;qyD(@@e8^c~uGxtmz_4{dYq<hhU2#@3s~Pxlh1O7TbmpX2uElq3SSTKvF`NR5m0fD)F%A(aE6F9?LNREix`WMkOdPsqf~~TY)H~4G<Ms)H7yb91U6%O2uP<g)vDyj9m9+6AT`L}lwTG7#QmaCeC8g{c)>Q9#BhKsukj*K;+&3_KO4G9C{_+_9Pm21qVId1BflF>+jq@EgHUCE};q&V(bQelYn(&w(mEU%1M|K|TkEYvPk;P)O1+W?)XRh7lYT@(O)L-7(6D(j!)3TVBF1p#8nI+Z=FqOrgkU=(FeUdxY5%NOg2#I>Na4a-qMcGHn-4qC}oOw|vzD#J5R0Iwlv~xfIb`#ibK}yo{=rWn9!rIEJ%zmsEROeXfG|Hb1B4<i8I5(NN;k$w(PK$3xY#Ig6_Nea(y(^|zXR4*yhBM9j-Lt<~lW4HI0+}ZK!@*$z1^K5ui+EBaqU)w-gj)VzkKvj-<{mcHkVV1YY*+nWn*@_%A!H8#p@7ohhmgLx)<<!@8fR8FEI%Ur!x~kPD<Cmm?tyHgq)7(iz#rhIk_|z1tjo)Oe@|O!mj9gvPM|6u4t`68=M)T~EXXtu%5HR~@gkiMP^VPR)|%Nyt&b*gdO1lJxsdh{p3=JLCga1?VsC$Lk?_O#{QWUH5ZH|Ip5nc&ZuP_@i#d6_mrsLg1iEzzwz#dL*b9b>`Gaw*6oI>-NVdHI#aiGjo-b(G2fr`HS^B{za7t@|Gb<RmkiFAoj~{x%dtKmUSo2{h<!2stC`9v+INWIViwu#U0IeJ~nh_voZPxt$qlwxtv5mK@MXG+Ax@KfA6Jyd_8{5011tgfcDv;LJlJSoRvu$64DaX=lC&+6jzyi=Meuwj2Zq}QXugzxiF%kgt-;mp)+FjGTA-X?s6}Sc9J*v1EVO^|2N7!BpHhR)^ac=Zogq*q0Ued5O7uKehsj$$R)Liisp0i0ICvRP)P2Pe{*0MFeApzq3@$12<U1^}g)<bKq&{_jP&b=AgvTz*E)tFt0$0ipcY5{42?<D&E`HQb_{KkSB`~scR<<yA^P1c<pG?>x+BiwcdHM&k+rWqt%X792y`~;Po7BN;22|VOQ4fyn3G47bmGj(aC3<*mBT{+HAGZNnKgQq2P%!}enNWzfDh?q9bs%#4}t&|}ICXds*ckqGogjY>URkMK~<3%uto1<MhO{A3@5s?hAd8I2AiW{Y%2G3)s`nyCxDVHX$dN-Er{B@7XIgvN|9p(VYx~MY&IqC*k>>xtBKdc=HRoy3&6F46fM3nRwDVHWA11@DoVvg6dyP1x=013lV`CI5k0NH*>CXfV0q;siLh8sjqGL^j7E#xI!q7>gDC0Z97unTXQNK=E*&Zn8>l|Ky7O#oP^KjD|Ic_B?e*sS)+>3&vA%%1Uc{iZHrzW!LRcPrPl$6rJVJ@I0UQr}%SOymUi%Irh!@>r#%!^OrW&5BlA*-HN?Mg^%A<|9P=2oIs(a`<;tWaIm+qa-Q(or7cJkK0zuu7_j=@BV&g`72y4<R|5on@oosb_!FY$FsY73bQ+hc{Qaxg}CO@bc8El^nbHR-Q}H3*473#mgkl)ZP+A*Og>c1hdFa+XfFtDJ&a8N`1Bwk$);dPsGV1Vo+GR@4n{5qd8o<W$?_M|7A0zMbqj*qW7b&SX_<HX#n9JUiVTezh)zywB#MeM3_GGbm^O1r6vLoKy#9b`lnyRb5l4%fQuVu0iEKiZ(ufGMJ|a(KAb6e6hU8+H2!vXfguMW2Fr=$sxdgpLaPm2g;3cL&ym{n;DgRcaebi?ZD%**tLB`<!v>IG1M1y)!lw@E=GjL_;DR?hl^n*&*|1{P)#=LzgwBe)6qR*<4L7bw1+V$9XW2)s457zjr_0a^TN*7g}NpG^^%ZS9J`wZ@}mKPZBAIb*GWI6&vF#^{?4Sc~(3t!IJBMsAL>#dmCRop2Q{6n}wx6c<zU16(4uQ<JzZew6ftT8>Z{@5Ml?wdTz$}9^yE+Ard5J{veTWM|&vyOA<Pu3Y&7rV`93FcF^J7dn98pHxggR%WsvK7z6o(9_KsGnbyZJzW5_H0y)+?(kNq9zA5R<y8-a0g+YQRrqc^H)g^5SFt!(^m3l2IQkxqPiyGgc_?=UVUQZYgPwn>ytpj&|sEmkucM2u`yBra1v^o-JD)P>%-O%4Cpt3&2r+6-{8$HoZ()no4KQ$hR`nx2W3lwc#(%Ru+>@nNK`rrh)ipK72uD7PU-Q0=LpZoG0@{Q{Z?}7$V!1}zzJJt2(_@Bo~$4Prf<2ot&ZmyXF`*r<Yf?LmJIyJ0lKe<A1uHMO&h@B&r{!d_xWjrLFTm&RcQ4-2S9BjT3V8n$QG%ih6YWpt0-V73PAAz%>e)cks_jSQ)T)dW6I#ZM|Vul=0Zf_yf@~-o6k<tz4y)^^nV{6d?SkF%0z*jshFv80<f9zT)wEuB)xTq2~y%VtD9w`h$s#RfW;feb2=D+JzGRf!g22(t>NQia(Z)7mx4p5H6YMQWSSKWn1zQ^#~1lET$WG1$m@3Ddq4P~i~U^g?=I|S`0v5j58Ha&eK&G)?;CEr!`;|YE=vjhxhG|0Xz5md)97S`m}hYDSHU0llhLu`eNf8(_}G1XuI0lR6TDxhp_A~zPjD`}dnw%)oO{?_0mdiYo%HxFIw;@243DexF*7(kH*6zAl^T(%tHN+gr&P8;1Vp4FL_s*s)&$Y6fDC*VSclWv#AGAcxCl{HjIE^e0>H*?Yp{;rhk-JIE<&BpRjFLfm@);y;9#Z{MO|C=Vx-B}BzZvS=r!5JJe?2qTzYvr^kQA|;Mu8oL|URI2v(VL)0m~H!Kx5NX{ee2Hgj%dOy4eSahnu--!mliK}De4q7*eL%}JWzP_;~z1`SFxV{)d4;&=dfMjMF(>&blz#*|nb52SpySSp~Ufz=u)2OjonRWm|-4a(c5<-(TRr7hJ*fPkr{(s~Go2{Ogv^YW2Yra2?{NA-b3f>Fn0DtV(sRmR9{P*7eG#=JkFaS`_WhtfHL%!I_gw+!9Bm9gQ3d)@Xw=OFxuv53e_SoTU6opkwp6A(NkI0}cz26!E_91|iK7#yWp=U<2mnxOy{8^hi}jeMdLz=VRNZ2~cA3MLEY5unl&GjUK(5fKjz5e!qK+6bZ|1`?pMs7^9E?00Wvzl%;jyB8mX{P_9#YZ#-9P`caacL)2Se7}-i!uSuDUzGe%K6kIV_dA8&%`xwDv;X_(|M>Cxw%@p5kIni0UEF`q&!1#|yssa-!U!EY3Ew;XZp;17!4_rnKPMSR_*(P^-MI+aV}DzRQXB4fZ(R3Xj**{hMD7NaH!@sh_qG+4@Z<9H_S%CYdg}LWhQxIyhlmCTO#@pL%bS;Z=}30lsxBL`8&>lHqnPP-N!il5!RY7!eOP3(e%tJ4N~COlUff2@M_ZVKL^>H0)P-6&8@5ORCdHmB=~7il8#~*2luD(FI?(NM`};xn&pk35kgzy_VBtW6MZXxIpU3z9En)X_DAoJ9xUwIri?5~Q_acl8_VeLjQwLU8K-Ck#U;ySQPfF=sA+^PHmwiT-H-?QV6J2~WllJus9Q5S@KX~fxT!s1dD87>vT{K_+Fa4v{(X6QBO2uTF5HLP&XU9iks){sJRN6=>Ni!)^Q&sYiU=3WWV92x)rHxD`h|@!;;(JgyX(kj1j7)|E%u*qSZX5vt^&lZ_WHhLb1ct_eF`evE@3LKZbT~R%^ahRz&BSV8L>O?+A<A4A>x;*_uw3f}MVl8(C{`ILA&9TQJ%%A71qEEtI_7_H@AKIQav<mayg$a~bqLwb?ia#u*8IDF&9FHG;d9TYBiS)1y7l<(E_pro-q05^-pu^2U50|<{ljW_W4ps(KG!8L{t#d6d2T;CcE8Lo<GmeMLqvA{3Z7*7iN4Wa{sVlOd3eY$^gNU4htD<hTkyDZhRsfanY;~!TDo5M&KmcB{d4Rx(m9iHy&V=EL6SQSL;v1R{%78UT+4_50Q)Uq;$|`*cX=~M-{=$+6blp!yWRdEA#v^>JKF)tx33o>I&2Jviin8NL`-ye|9xTzI*jc2F=XbCZ!fQf0nGyg1Icp=2?@Ib7ts(bS0f>L>mVU{x3C!rjb=iDKm-KDgC+x^amYj{fY4+f5J=WxVnKn15eVOipmBKH9uE=ZxgL**33ZEI8am2B8OT(V$=q&J0s?J7I~C|p2i-YAp&ESyGqbQjK!Rd{F>_F`cxYJgrh-Y8KBlQ91Qj6}BAs~wsn99X$p~E&962OO=xQSh1Bo<Cq*41gshR}5H!nsxZ?07~q_K53r+fpaPrd1NS*(|WOI>zma5k~=bzRqM`j>;%g|qR#D!){&)<z@uoo(#nq4cMMV+R~?U}YweSYaoVYD5E3KoHbvF+`ry>`VxlJlr8P3^vK|keE&ypb-s_g2}**r>bX;c(@`G0`ln%P(VaPMM6R}1f+p@CK4m}i(!46lI{I%7W@6}xQ(qkGS<3Lb>(|dQ7Y~25@MA?&`R>&sFPdNWPu9lB+P4fuBw7qNh0C1(V;O>)>ifJcpFtiMx2&;Kuafum6l(zWuo0E751uG5>3}_!@6TNFHW|3si@heDYkAbK^6|#cU&gZi#hL=>cH~@^PU}S?!0V&EFpLMOOKKx2jlQaASsDb;kJyX#o=sPB`qoA1}myWZ8Yb{h_eYHXb<%wFV%Wd9?@%KZfr;*hn6GjFbGlSJnMXP;zfP##?IfAbw{4MQ!YZ?r6wKzl(EQMVasCrtd35%reZU5+PvH_CUfgjsjzfj`J(EYVtp0D+{f#>R$D-&Sp#`d63SNBbx9a=RmNOb6ao5e0&!i=@wulFikVK>WWqy~VJ7ONOtpY1nG{ExowNl|+Du{kVND1lb7SSN>k3VDgd#amuJJ5U7&Qu%mZ)_0I!+=20tF<~VHhMH5r{-0fiw-HERBBTLW|MIP=k~JDHc%?DZ??EVFm#L1OqZ60|^5HiZmx?|7t)n3z&k_L@K9{c&;{%xGRSYC-*eI>D0RPVTOATz@GUhp@zbI{FXEkzy@h#wo67IY3gUbxc~f>5zTDOxq|GiB1Nf+*9B0d5QlC7fp2OmJ+_u$*+fM`^(e<r3VP3GGRk@F$D+0$=fN1t5?COK`2vlc{>CV-a6w8RicS#_=R?x!Y?X2x7hbdw64>#)xManAGqG&`y<Cr$RP+)i{6OPF?=$9!hLmH6PR{HsTruxaH2%7bLfT`;?UB4{5(a9)Ea;qanPN&l2r(ybrQMDxG+PjvDj0h`^_vLNr8maV$(KeJDi*oEi+*^Kp<>5PGNUlzG+;h+AV!x-X0_3zN(?crWm~HRJOYb9k#FGKK*8REyXCe#OIhifXZ8wwG+c(N%o}zvOiet(5o`f&n6yevJqC}HpobtYElR>AazZaa?KcdVfpV++$(8-l+)pW{i6_pXG<CukvN;VJQEWWl64)kk`7&8Amb;iyoV19kDk_e2%SohJt&i#F2x_c6HrN1MGS%2*wwGeRrId_cc}-G2T&1x){OTf#m^anyd+V(a^T9#~0%s&JIf%VoDFoIsQ_<XUrps@t;vmRN!pwD2kti_2(BvO#fw*GmqX1Et8$8u6&1~uKR(&sztTaIbQ7XUPV)f8_*$h!WKxZYPOZ3k8mAwie%@%KdE0PMA6hp(U%GowGKt-c6kS#Gi6LNLpPn4VZk<@rmo`!32QTF95M^OK1OF5k-La!t%+3y79=BszBK;xe}9%z&xWR21zE1rk`OyI*BGXkLAf}iazj#C!Pj|gltshIZo?<1kms@{g9qwc)2yb(VEaloD+0n<cgkl;@?dnydSkQj@gQ+9E#@<LDfp~Mf<WH#Zo8XG|8{|X<XKm$08>!PglOY4DZSbe%IYjV3_p7AfbWhUu}_C^V{vR6Fud9A9fsrgz*Qw1vIfw5HM&+GJypCR@aiWY}Q;;Z`ES5m)n(g*>OOaO3XRMfG>o<iwomLA4*1!pneX<Y|T)*ZSK7z6TiA1zev$-ZQC$L{zG7nJp>R18EHYO^s?nLf<H!0}It$;=5c9X3qKLZlXml0S{nUP7Qi<`x1BPJ?cs2QAYNK<vClT(JVx+8GMnRSx8a%A%}hMFrhAI!R)alskmf6VYqb)sXx}Hqxkahe%_gzzCInhJx&ZD@P#&kFdWL6cV`3B`h4l*}*?xZdaW;+t=JPaEW*FuA3<bVG+EYv{%BAMJtywYi!#V*63z#kg}&DP=2d(KvmNUKIl<d=xh?ZMO^#|V{5Y6Wr)ndD4@YfBLDC4LM`YhL!Ln9|EJv<KPx4wKS=1`UaxTD9}N$odjFp^AN<#IXws<X71yS-V02xnwB4q=Vtx`qiP3YYz}|Mk6mTpth&YQO4X|pyd3^$FdiAjAsbO3}1o$B1WrYN_{Ko`_r`To~P!T-}Xl79=z3hirs?~e|H>}4}n)>%AYW$&r_;MZ<aHul{TmFMmQ=}xw19A}q06(svW7Q=mr%}zjs5;7wn2Iz;|Eiv`7Zfzc{zbfqe}^(KOah%)-IIK(kOsly@Rjwtbi+lwVVe?aba9P+!$3u+uf{h(>$s>VK|ED}2&3M>_@EZX30gmT13$guLR3wb0ZrR0_8irQeJ*`%^@#iR;>vDPOr_)ec!{V-eq+Q@mksHts$QNMn1apZ0>LFn6r^-oA!j45NDna7_?V7yB=Hy72%|DNN1P;xU3OKc7*BDoY#MfDBFvt6uSfY8U}dxET^F)l`iVg~;)Wy%pF@G-w1J6#k-`&Dqv8aKB>Eg~4@vqk0|LD0en$Q~>7zEw93{X~m3NH5WF!YZ8NbK-*ZEot_QP62A#p!0k|#)hGdl8v<a2)u4o1n^jpUbGo%4{KfiRr9_t0nYvvQMEL$Fkx{4gGSa#1*NP-E7jTwI(k7@hl`)<=a*2!O7F>w_9Ds`LHOWb4P`GwEfEkz;aY%YnAc$yX-g;AuG<G4e4AU+sxJlJdL?)tv9LE_~~$NB9a8NCN|_+Gt~?fwoL(E&GK*1S)D2ACT~ONWPeZStWs0iLrEiluU=vaAtb@SPFMzrG&_{3#F5!$8`gkvrNGefvo$}GAy8h-`J<%LoA&BV@c7n6-<QAC~>&P(@*N7#4A%ub?Hxljh@c&8Yyt%F46lMOV~~?!?_9gJ0YWd`J^wtn&A<d4mIQDRw~8SS^~f}a|U(BZn~5{lFwjKp)pPI&^KwYlzI0Ksm+4$0BS|YMd(d8^sEo7Z1G(-0KJH1J@t({6}_c*W1fPt+7VXPfsw3UX&J2krq->Q_Ff`w?y3;@I5^EJuqk$@PAV~79)y9ZRHCWHu4h-GQas)&N`@|1ImKn1q{tP`P0HO}$8-F)qBFLqZ^2BA(?qi#Ev-<N5GSQm#kckfKERCGG!pg2HvNpj$LCZ^#%o)@A5x=NQ9c2MFeh8UL3JH&3c)3Us2#iLRdYZHW$%>ztr&W$@C?Mame0rX?Zit#Pbb51048e)aKVexi=#CktsR~m9@m2Ia!!-%iSgkV5(5ClQRkEvJV-AMs}I<nlXH1&74W6~{ua!d;r{)=8J?w^HZM{4-j)cyopopHW3{9~`yn5+SDY0*)iDZwfA%MOQ!ALK(sM*6Vc9aX=XJPc@z-u!U}@EspB+Pq2tD>CwnG5h7e#EElzlHG(K|SKaIkLJ0eI_0fZ!^OQDoqHJdg)to<4*%^PvQ@jjv(h5uzDJ3BodHRx^}+4`qRRwPnKaPApz@zAyqM4vZDxJp30S`{4?*DTAi^Kx+h1I#5QDd@xWO<O~$9?wLAb=ys$wvhHqCxr7>@-LA(V(NfT3C=E`DkMmO+$2zS>M6sZ{dxO|hIiFJu-%4hp7*~<&-COYjD4SSs)_X)%`zzNF3JL9x3W0ui?M|JH4U1Z_i#Rbd!1!l?@pwRf6eh^n3Uc4xN&KgR>a9Pj_4X-p?xPvKa_rs(L>;>r+G)&69RacS)`#-RsT;;;ZKAqaD@`)_zkIdfCq!zhMzy@SA+zu!QERM<Q`kQl3E-pYNh-BJuZ&-|Vr(QY@ns%}gl9?PT;}*?^f?py%Y5CLyh$<U_p$Z+kr1Ur2i+8ra_4lD0Xk*+8usF(Xag)r^(V;x7D=Q$X3wYK0s&Gh%Xp@h>B)E!_02L3AZ@Ad?QTI4PEb$DFg|7G(B|2h5!eW4V(SbD*li4P92lLY#m~@5n1DlQ=rodQuN=Dlf(TD&99Nrm9VD>7Dno63BwwM%fId?7ft2IywizAdPiA+YK)qciL8-bZKGiXn6_>#Zw?(o5A|CP-BFrmo=LGIJU8YMkB};$3s#W`7(lpU??zS!6r__xHOF)q19u5#2<zNn0t*HKwc75beVZ2i|9`{1##LY{{^X_Jl+xY)V6+?U!Ef1pk5aBRBLZ4^X0oT?ADI0c7oV6AFcl2%8f%6mGaM8`iYGrdAgM9$v4IPP$(7b?WrXI8T*4_U;r<<R)ZTxE!FRV1S>X10eY7i9dk3dCVzGM?yYU*pT#C^f8(!5f;ssB@@U(JNyUe!MZJ3ezP6FIaqh0<uDGH=l#&u27ITQx*LR<XjCM#w?5V$Q}wiSg-4^;Xw{+2K_5fCwAFJ?gnc82z~XDS!qge0!5xFUu@ROOnlze6`EF$rnG(xRA%6;P`R|lx}Y|63BiGh$WgNzAe=dokp=L)g8H;aXEwRWzHfWQ-=F@DD}+WbDRS_c68NO(nyTi1>FKM8b$>&p^e#&Q{F31n=|!Nyymg4wBST}<|x{J=Z#aS-rE#vOJ@)In`k?r1UK!1LtO0Hq~;@p;+M4FQN|)~MOEA1z@x`t>ojIIwIv~7FF=4HIdv`GTvKNAR<S$d<w^}@Dd{Z{0K{iOeMqhMR|(9r7H9eibFQ<<v+peahE%~$SdK>8-i9$@Hb>a%_%Y}}bS?{GZ1)l#!9ot8MHiTKr@Q}DXatr{9HSVw<Upx<6wisoFrTOi&!?}d-S_hO5`Qzz)K$XpO`rrn%9u@xO~ljzTY-zD=+(>v0FwLg6he=!1L8q;g!)HCuCod<nKCzH!(`g2Uy>w7Kbp5HcUCTF0QW?SU<IsV_QK~ZhE(CU(G9mJS_ls+($Mc7*y-c`_*$AL3jBWG0t&V@?vlW9D!X^|;+@%y^CPBJiz}JDu?4u7Zy(3=1CqfYZ^I;qDy#ZJj;EUJDsPQVyRNG2w0`%{E!K-+7G8I@3iHy&g+U=^Haqy~o4%&T$|ZpPGz>kN??c?w<?S0$mKv2vJJ5YaAa(ksGY38Sj)GwS@sE~rF#%;Smq3y~L*#WD;y<bfjA}yNmrj1(+ieWxyd7uh$p<_SCqDSd>_3oqJ0<sDDutE%?^M7bB7Qoj$?po_V<3&g>t!q)2tvcrFcZi;r_F3Yf5<>GU&!2MAW1kI$4V^iFUsSARHjG|RSJ_bZ=-cGVS?Q5_-bgFTvmM^<u(`F&=vW=FDh^|bulsImjzG=-*Q$P6f9750efw<*#Ijb6-90U=`KZhY;np_l15>bc;N&0^Z+FF10wPN&32<n$*}AfNLnz$fg31fH5wmutK~?BqWeK6P7l)v^AqgjF8gzK_Q~f&`*7=9boOh!kIuO<mTMOiC3(mCx>d}Ln5Q^e8Sa9}PK}vi8oiK$P}F&y;i0(Z$LYIhDJLEpE3;E#`(Cp<chNKtOVf>YLxL%0Dc1B2d91NMr|oIZ^wSi(=Q=hs;B+Z-znW>znV^wvRu^n~da3`2KL($X(WZKJ>whF{?a7GhCxtw5!2yQKOPkq7bhvf9_DQR3BmCAtd~VxUf^?wJRRD_AnIWKS4=)xdi|wi26>tt7m|_t~p<<prh)yox-_hO`lq{lqcx%&Pio|-5_5dImC7m0Dx_JYGoZcf~U31wgUUTA5W7>1!JmqOkvSIR^bd;NUa;e+)dqzU}bKdD*W;{+|8y3-p20^_1@4#MkfUVNL2Aul>R^37s9zG3eN%}t?@tH|pCm638vEw;;KgBak=olfVA!EsjkJ_O=LF@3K06HsM>48SU>>mr!7`M2r1N=XB4XOig@tTsuUEMrWQ?{p?q(4dNY;u~Yzj7wJ0wA1<1SOWg?=C2!B3;@c<PqvIyP>C-=eNB^fd>g#gNs?}@mP9XBT3;Gd=sHMK)^{15211?3sS%&a@!0jl0yp`fC-DD^^vm5`&#;$!-lDv2tbY#op`{s;rR56Oxa}-Imb!Ljusjnp#cD=5IYgu^LFBvc2?46(>~NVbd0Xf?t`i7=DQUADoA`U4`lzElPLq_GD(YE;1|DS3>|7GX&QPQL--k5LCrG@T&D2)6z*x3N;FwvqI{XZ_C1wWyP?dOk3Cv92bK09-8XnzH1+<}vvlmqCubC(AOrXKoJOuDyQt_i5>%Qb(#Qf(JD?T%zm#+B>P882Kre!I?uHIb%<k`O$@IjkMAq9LDI#r9oH>J=4VB_WLQw@LyYD-E84w&%_5^oldVXyjrZlV}@!4lKax+P1p3!}C>@K^fu9}`IU1f@oX!6Cy;H7k5oF^{bZUa3^^eeZh6#os<@V6l2v(ST&XArplKh{h*qyu2z4+a<)#L7oN?)!SPuOCoXnp1WY!GoS;L-C^@0-V8}``(6UMwA=CXb-u2Hr*;+G|8oS{bwvOW1O3MKpjN#9ZKsXf!1CIm5y>>%pc0wFD_61%|YHLmWTd!bqNQxTTEqU4D2emv5bzr9z<%Y$X3d2Nixvn!@_b)L`AE5{|^>@H_baM&{C;EZ)G;?(~J2uZXF>TGc2SUD*ndJ4@v4=F2@FB6#c$XBMI834EvoS<9>!$oE9_7I3_4<y%4nO6KoiXRzbUZRcz2!IZmf-Hp8Y$weoxA=*VHFpSn-YwCm`fNZZz;SHUeTzU2;g#6)pfLA0(DU3*G6_{$)rC{JK47C2P$Q(>~;kIGN|%_273lPNRC6WPI1c&tPyr2XcoprnOj9g(Ente`L@I4+O(=zIqeQI^CZfCM=_-kbT*bgR?)^4ne#06<U`LNo}ZatmtyP=Bynp&as={8EJS3!B;Y6K(k8MY{!-n-mgv@VTqDlQv7WqZR2(*u=NV^n=Y~7EOlKybH9H;91@ob=){nQ$?fhMYQ`LZY%Ko`whj{8jBKrm#C0>9>=gKZXCn(cfr<;SpZhWt_K`l>V&h|_vM^jXj0dEY4eSXb51;ybT$S7)~M{uF@h%xqsZ=e*;P8zc_z1<a%JwH%P!#yj&Hls&RB6qV$zW4R!s0lyg$h-842&z#DDvF=6)WSxk{U)y#T+gQo~cRfRwtv)Df6%9yZ4{h2Y9*asmV>PQYp9F)3a0ppG(dJwg!+-W%2Wb7U2Z+nPqOVc}9oy36%sI#-9WN1$oo5L}MZw~^&}+6qr_)t}j->wFJ!@d~n6>BxOGqN9B#nC=nT^!*2Yivmwb6wH7wf~6s0DuAz<!cj|A)cC$8n<uN`VMA4%>*$uEaoJ(kSJga!=x}OzK!O+^`x|VQ4Y`vQ_!CxjfRr78vfF6x&oS|G%;-5rLW@ip)nZWG|J%HEnI&3QCv-RcfECVJI>9KX@vK7vFUn5&z>4<bgTdE$B6x{VF*Kjj5GJ;;m}{5<+UuRZjL2&bHqg$XVMh7-DY1k05Th%cQMg`sOpEF#%2Y`&`gxs^kRtW1)NnkkEQT=i^*+ds6GlRX2aV7+UZ@G%y5$&n6}sqxzpislKm=mbQ$I5Yw`SQb*3l8Q)REO}_IG5K?H(@Z;Pwi~tWYo+;5%pHf~so86M@j2iWi?srZuA<;jNDRc2ag0uBiyOWxCaO0<7OTUytWdiHZA|vlf=O4&sk<b%#c7{eM(^p6Ddm9oH@6ir989wkt!1fqEFa$%9JXg~|YiYK$^k`s9Hgg^oHKrR%vaH@~Z*G%B7*l6(M_5%kR6vCTv#4Quy<wP?k=KgUW@bzjbzv@VRklPHC}*I77661CoW+?T`?FN;YlhG=Iy4&^PbH1*eRBa)#hk-IbS=I$_D=MZ?sfGZ5;A6HntFB6kyxXD|wo?nu&F+kBJBF$y-V}lAUS5MTGoc(ErM<+YV{o-B{xa}8X@O*(b23ebId}ndo%ZAo_psz_9%!pj)FiH&N<q+;SJ1IIM+)7&-GT}${KiSW!74w6VpDiH7ye8qwd0-eO*Ot8+!SM}|bWTEbhyNGP+lL@|{TT0I$A(M1EL^Kb!?@&?WK`e~hLNi?d@j(Z0m*t>)&TnH@(coX)R_FEa=aVq%w@s}nYeIlfWCezjY*y%wTVYOcGuK)uk?nQSk@=?Q>S>#%MHl*6z-!DS^4o*|M{XbGabe;yasXzhtOz&+?bC!8bJ(9g?GoOfZ3g1L*H-=P)GGutk}Q|v@r!mXmDwD8Yw^*{GKKjbG58rvCdPIoOuBZs2BJ{CXJTv!brTr?0oJaehyS<{opD+pll4=mr!M^5(Zq|&EDN0Wywlb3-6d?E<bW}(##v>8u-D(X)hI_F@#8@l1zvdFgxvB9pApagGCyqg|U@m(sne~%RZ+X^};BbFbZk^uOVGLD${vNYN#09W0>-g&6dxC*aXe7E73F9fK(VhM2rh>f(ENw9Y3I=t^{~Mi&}sUX9YUBLWRYze6JqZ>4rq8&&~$FQ;+8*v#F?V9w*s1=a%Pw?K^I_^2xDscVY%==%s?u&o$~jE2gj9tKy8Qm%2YyufIVd9LihW3lLL4a~jG5F{Ymkv#9`5m>j{_x<k#4%d%a^HWQSgIsDOolXr#$`0Lql_w7<dc9?=YxFA&%F&?-A<a4C{IUB)T*vX~o=greC$`c?_wCGcSs6c;m0T4+IqTHbE9?vr<H}+h|l2ByZln+TiZJSZI4b8J<c_)@(`ynY0YA*+?wh{Wvv<LGqQ3Q8wAYHesy%c*YK+pi1>7XyiX8+y0jKW}SIc55%ppEgf#hSY`j@w>|ZL2VF`h~YLE(qe-WIY_F(HsZwHO>`rS|Iyk_sq%tt1bgS4L{!-bNE$QFNVA!)k-0ryfqU>;K~G|D6Z){V<+OvFCUUic$)AyFdHemg>b2TzJw<gw`dFErI!u>lOZf0Hq{c7eis8Ad*ZL5m=?s-*l$JL_tuvwTX|tE!-cpD3F)FQ%r?sR;u8(s%kDmT(hgDu#W!N9l0@g-!2-}Tf{yxaFbB4E;rp>wN<fK1J$9#jZC3S`)A%R~gW|duS7>Jn5ye#o^VNT)GJ*Ek0&4{Y&-g%K$(*r2Lp4~ZXHf<<YCC0Xejs6G?qM0c=zwA;uh{N0EKCN}U8p&N(`G=FTvUF%?}1j{-V1{{!mqgy@CL-dFJfx~<K9I{Q#2$0hX7hM=#=pvdP)>tI|d7^zYQs>)-kI{zoz-^coeZ23@@XxJBN}KF|&5?zEGh$QYHd5K=eK6QlplK5c&Y(m$Hz6tWuEG-PePuKLuD6fhcsm0gEcpXFUU&uL&3%_!(iG#bm)YK+;LdBvhE`uPXwuEhy{rv}}g*n9RK2eeM-hx<@WF9|K$S2eiO^2F`PGED=n(5bve{ThwGlxi5}g(s#f!Ar{EiG%V`Dv-ZqLV}rMxIMqCUD|zgv%FGK@vS!PvZ>Id5u-5?OzN}=!F9^Hay!(YQ>wmhwY9>x$+k#h@Gz+K}!;RBBTB~3ZF7XinKQiIZX$YXe0Nx?vd+=e9D)CcvdO$M*BN^r!xg!>VIMZt;->ihVz#4~crF+?W$NVenPMO_nJ!lxC=a=zw=GfiNgb4I{sj8yrcr@DDL#k@@l1n6+x#D-9<B=LMZTfkg>DC##hRBY?2p|-R6^9pnG6I`(cxV@K3~o#^DM{9UTTs1TiH3xy)2E-08GF|)_;5x7HN%nZT11+;@dCWx2(k#+*{Ag%4{Q&+Qk+8Tq%8geV7`QHMa<;L=p`S<26dX!GkVDz3cV-zuYo&UY%Vy|mgC`{ePDHjt1X%ug({*4EGYw{iyY+hA3xcXodvqKm1OOffgO|7;Tcn&1pQ7}K(*XHDpc<*_2j6?(R@7qpcQgo0CDCGksS#cx8#U)TkkC&T_P%yr;E>JuXpLU%UzCu)==AtXs4sgCr<YF>+0DMqyt@fKM;Y0-7r3?1kzt$Do!@w=2prb&r}3uu(c2VyV_|*=TjZ1Vo3($J*(O)u=m_DGyF%x!-{i}dU#aUBO|9#nw8k{yXQh%+mwH(d;^}5Tf}{5jIqO_7jekq@;L5uN{q;tvCBmY1niQ`;Xv&2eQhcKK3!~m3;?bF_xaW4$y=y9Zx96bO1aQHaZrgaZXcM=`_4k9Q%ms=1y18Qyfwvt0zT`Jn}dCFMX?qoUQN6*mt973Y11DuuGvGrWyp|J;khpVveNmqj4(Jd_$8?X+cPvEG>1IR`LbeiBnW#$ER>}*pu83D&j@p8WM-TEOS<`$As=DpuQQF*ERN=(D~*LqNJaV-%pH9SIuc#6`))R8@GOBKn1VxghycrJJfayW2i%qf?+iG-!^fkP^sb{^bv0DUh&=^nGl*z{mNV6^G%G<?sK?F@_O}gh&gmNaZ4gzlX!>`&3UpWrE_W!G6Mt?Mp@3?p7{Uc0fNWhVx=05Nq2$l^|8ZCvv}j=0uo)q=N0~pg|NqH;%BP7tn!H3zmZ#VX@}<V0&gG1e&&wc-y{7Ve+AN5VzMx>d*(FEa(ZWH5NqDm17@LeL@&4qnGX+Kx%`))?TxwVGGToN!>Q?N=g%67NUN1-<Tf3D{RD!TjuD=!QRcp=;xxf6ly@D}y?BLFi$~wf7Yn4tJ?;pZCm^4@kR$JHAhIN7NqqOc1O#fXT^J`h^E1Z>c{!AEY4nJ^twz3CaJU^~Vy9q?0=hIz97l|{x{XN=25+rTnPNDdzN)U-_DN@rgYC=yOK;bHunEh#7IhHK44eG(ZU>)(rChSbiB(QnSsM|)HHpcxN?oPkO+!&y`odusdaDWdu$L|F3%@u-*7t9U@#CWSnwl(f>_nLx4zc$F@(*kYK`6}_N=;!?RwlD!t1o)C>873?fVFu;LDJ^>KJ*Kr__>Yrw7cs%g%uRT*A3mHizT|U}d+%!5+fKr9StU!vgf913%1fH0sgfsWv3U^ZzRzIUV_eDc2Pbw|$v%3>Q$QALhlaPr4+u!@Py$eixR&*m{4U+#s*bB6r~vin9mhBfqaR5b+8icb#Xze^DCgVhfl2R!a>++*>`8Zen@cI0)JjxK`S{tbHceht8N)Dt51TTY`Vd=G1}~pR6Uv=9ZA!rmpSj+n{?g!jx`IEqeXjAr932#aU8!e({m$ZcG<usd^;4?p(;}%?nde=WEKkwpV_NG04a49T;cE`~$-cI2{p5hH34DKnPJZ-&0vyiHMh$#wuuUSCvo|^U{w5=(Cz%|v*U%{QW8#Bw13PUy?iK>7tji$SsSfwHo3{g^?{PmFS3Ea0{KXLzn(_?VvNP?qVE#sN2IfyP#s&jH!oZW{u#tIa`FjVdlEgiKI#g|1hQMTa?&7{x7&5xi0QR>Bz7nn;V6(`lBiNHn2wV2hTtO;Kp}}UIaA`(UO^M^ZxDW{ZQY(B#L|!MBkcEJGp8Et%BsA;-PtFA!gA?+Mgr5~R_j(W<mk>?UL6>>Jg<wvNhR#7?5dl@PZZeDF0E!!9gZ}#)M-(&U+`u&ia=2Qt;PSlECzrOZdlJi(i~(eFBuml3Zz#$Wpgsb2()TgBvJ*`k&G~7=0TV7hXV81x<K~i^5%j9n74%TQW7(5I8oK}KRO(e0C{|JT2=!O%m8QlNtwXJOM0yc>**q3f0z50-<Y+BMxd-E2gSs)?xP-x}r8)lmLP4?=I7k-~-=Mz(cL+#|NHy^+fCDa9n{wqlC$u`@YJ>kM?td4w;*3c?ki{vd)TZz!J|^S3*>Msvkfw=m1#^{ZAVlS{hVj?UA<6wvx6p$M)ff^CaR!ZI=k{Dw5(;dL7s`02WtrUdzZbbX?tn|H`#M3h&Qf~saVL&@ZZ13~)|azf2OA-86Pce(hbN@?GA34YPC_FM=b~&WjRbNPN=F{-<y#I{ZT!JtWD;rx3yWbUkD>^l0>zj|un57;=02StSU`Q2ndD*WeDAwxVn<jPsbzG!{IlwgmxtCiJDOsq4^4%y!0^)-?AO-u^>R^vx!PXmiIl|t6$bZf;BfhmjXb?SycnMDUJD%IY^x!dMf>F!(~mQCiBYUrs+?ZhdOQ%eTZJ@jP(lrm+Q}mcmS&c$HVVrsNYCKvr+kc>JBJ7Z0A!4lq*a^uxITDu+o<3f%=ORx0tyWs*Dmse5kl)IGCHBh!oSW%q`dJ}E4+FRZ4v>046sb99MYR~s4{L)PkNJY*}=Yk9=>WU<>p{1G#?h|Gp>VrQ{O(ZnbR~@1ZYA*OwSsaMwyoa(w#@0f0e&qAqUcb2}}l;H`_li9lsE$r~Uw%n?FoDABPHAmUt@+fkDfR(7}jmRAOo<pwB<aN<rO(pr9>V2@OCO4f#vZWV#qDj$3EhNq1KpIr1gAuO5NVHZ>ajI4Ik=BeHjKZGB!eD!yIRx1oh@TQYNnIssrQ3Vik4|APkV1eInn=Dmm2wk<Ps(D=O5zIY$ICN>*tLGiIh#ngi!z5kV)ZoKwV0#kqDGatt;meg?CYOjTdI(>ly&7pb@jAhE=C2N;VX3m2-=hXxi&QMxtMI>}8iNq_qU?0A?W3|3WovZK(4;Lbt01T4FOD`nozp-@Ph$I6jZQc#G_k4g?ItW~B5ygQ9zqKLmV@bAGd!axEa?})yGb`bfZn?w#7SdX>@3p3=kko<L^v_Z-npgg!Ka1em%F{?06DUu-G`%o4fD}`lm#<-aiEWYf+=wYcHTrWwWN_04`T|Wt(2V3w4Zxwse!C0NMhMoq-H;WZT}ju>u40EN-8#VNz>e!H<S_p@PR<F^Pf6gvCzW56RjjRSI#756ppiTjz#|&A2@_ltaZb6&(s0iRt4HKc{`4E~F(e*)$v=Eom6g`W+~FHcQ*4_p1`vL_W9f1iGJJ+!R6=rM=zrmkd1J?OPSCyfBadrkzm>lZ8RGs=#{4!;!3Q}fx65u@`{$aHP9eOf&^~f}ALgQiwt$n~L^7Zo#PRr79z?KVvP$z?2_np;B>TcSMZly_1sG84#%RE8DCf{SoCdVKI`rF><3-l}Hz0;{+T83-2X70^Kv|$po@Cu3d`5eKu=*!}^$^_%nv~fuC{S<qhq<po5^PivlD|S?@*-tlfb7`phZCysBTA;mFR()G2HXSRv^S$bG<X=l^H%07DERjT-0gz9s5X4PtF&H}Po_KNJ6CSKT1;%hsY9}`d_b$Sg55jCs^_mQU|$&CNI2TlH&Ud#H@@*_Npis4%i|@SC}Wl4Q!YE6W%diNRIFHEq^i?U=ctT>IpgzCp?s?1X=j4o+Gfn&PgYt!H_H;0oE8pGhsF_+rhQ6*?j%%@15V8~;IVNnzf)6$(=x?nlgN1HN@Xo~u*uvA!$x>yoYfi#k%?0<Xf-6LyLfNoE((LI^qz$-*hg}!n)9`nLkEdy_p)b(v{QTQYt?8z4c@N$4#;;P`Qiqair>Z5=SGPAJ{F5q0x<xMrW24joq^P3RT*fZD0b(G>yxIcSrGm1ahr%5VJe>4z#imqWjBD$r&J{ak~gpvz*J2X_DYfm+bZfM*N`4x3=w4%#)sLY*`?eqJELhLlz|&1lO6&nc*MKp&n?47q0$TW8(4|mNkX1c`N=I4`q?=zYEa5ouMNIB0v*{K$T)Yk%QtiMd|L7?I5Lb!5a&y8<j7!6%?7^j(FCKjHE3`o3me(sJV>tIr4UI>S@<rI2M8ddM+!*~wMpLP1uT)M%zdW_Le}d_((wy7!lQy0B0~~~ArfCEiZ+^0<V;{_*_I;Olv?!od0s<JI2lN!qOSe&hK956NnP%W?fv50($s^zEtjiTjq0l1L7PLvn>_T%sK6fWa=g~P9sTZ!L@$m<w~58!W~jFEqcl@UwPs~-zc+=w*&9#ZXC!;EpGc?uO6;59kE!N$-~gbz`5S_C@tI=h3LRbMR;Pl*eGY?x8bxIF^iot4D2==EV#Ia!>Yu|L%=1(uYl_}aw5JQMzx(Snw#e4e#2x;NoPpN#aOqK1y+|<_%=}aKFnQ!hx0DzCTs?{xAChV#62{4`LJAT?jAG`ZvOXZj7vw5I;CjJuuy~<+RU&_u%;>RumUPhLP8!-Ky!%Jg^(}r}*b+y7&Ad`dGC0?nuarlc)k4hzn7IoHCjr=UAH<#tDV<lmrR--%!>v>~E>{WV)@E9a_vo1rs~-(i16J?Fm<;!dv})--HW{q6L8_|(@1RtbE%ez>dl^fw#`MTZj0hksK$83wWL#vP`=7vD5qL}1wj8QE$(&Oum%4px@zRM-i#p_x0MR|E1?q-FDm`RMlEKS)d%2lS8V|e_T_TI4)49Sa-hZ=2XQ{$=rS0D-F<x3_WP47rEZ5DijGtLU1YW?^k;*fe%Z)(0`#v<V8k@vtV9ecF>a>wb`T=r>J4q4t0g9D)si3;BnP~<^;`EhoEVURMvQ840=H))PPz!w>Q@!ho^VA-STad}&O@Kvk$DHw86W~wSlw~#zlI_b*TfCS7LZDwkpsvV7J&1Kc`NSPbz-yBT=-MC<{-p0_p-*6wFg~jo<X03^MQs|*hZjMx_Wpd}AQjw!(N+)~@cginh~s+i>rAQ22QQm(%)$eM-{bb1$X<WZi(0JT+XRc^A)@;X%(0!XT8e+ia$cZzs%>R}PIH<0x1;+tqu|}VpjZDW=VgH$trRnoo{9||^9yah+<BdV7`!nNeo2!hc%Se`(M2b=-&VW7s77{e8#1jzDG~kT$!i%mGKYCy|3asn4yFN78%-C%aE-IMQHAt`h+XuEmKuzSKl2n#`GiYgdo$EbA)iO`a-70c<dQpZ<m_hC@2fgu6uLA)^`Y~mP7oCpe`_ws1?x43QcW)@%&`=f+ya-&K*}E70kxQ#Vk&^ZF>QkI;80zLH#gpyRHKp=!XGi{s|<ISTU*E~|0B<ytc7|E3EKT4mBP@2{XDf@-F>kKueyXX+oeWM+}T}<W}ic~+58;3g9$pjgL@`ZiENdf3rS&xyQVqKB{w02G@c!TIQ9hZt)P*~QxsA)rzYWGx2Zktp%Md9ee8Nx4BBdlgSR#oihmeMp+mVS2oupOw26gMJ2aNq;Il*RLmy@6OwfS%cmihNVeK|e0CD_<hXp|Rr$!KeTsygW_7ng7#(+$jiacgZh$Lz;^K5bsbI!`(i9)CMuZO!E6o<B+)tSMLIUfrW4CC8y<y!=-9gTs}gy)dv73<r8qdHu9`^dsIxe5csU`sPT42028J18r_m5N{l1Q+?NfXV2g3W$(MXxQluGVBJY+^N)_%1rRHF_iynvz3&Rexo5fdwP)xViL>i;abiiO>$o<8cdy7L4E_VC}4xtAm<q}a4pu9K7bVjvUBVePt%<r>DK-cOhWyDb;n%2sPH274!^h9-?@Dxr-5LjVWik#TTnTfiL%lGP+7&ml_iuhiMC={4Xajb{VpWut`BJlDnQ+vv6+v>oInJxLk^Q6-!_Q(*#3zo>!g>Uztqcv{N^ckT$9o~$|JwX%@pN<v6Y2A3pi$5eP6QRya||&P^Sy;CUqvot_J<6=nsc@96-<h78?z0Q%6(AvRL%xovkAE;4l86X(;~j8LF+b^<|tM;i{ZapHe7X{Gzv4^*{}&Qp=U}GCy-fp58;pob1ybP{h+1&~+E7Ti&rzT$vK;CRdyeNusl_?4=Q38IB287+83oh9B$R)|t2lrvXj!1r-8M<GlMjCwS8fzq69b#%6Eyk6>^g1wo2X&jYRNd)*C{6-~16=BcWe9tm0oCNb~XA^4`V%%a?NiAa!E>p8mRgqbM?i~Z+dI6qQyFbs6>D-NDFCpmyErY1aIyEeerT+k#h=NWJE9(vZ5Mm;K{EIevz(gwPWQF#@24z)@{>ytn4iaR6r(MbB0!f-S4JYz0ir{YswrG{^^R>bkR_3kbw&;qBbU`&XZy`Oh(&J~s-6C$MIQ!C4rHc;G5)QmATUt+MAJA>9_h)D(<J{49D|HHF1dNcC0{aWxz8sy)t#de^p@bmbRlc;#{7wX_HdI$gk{(&}IA{VikI{F`JH*R1{EkX)bpt2TbT859G=xV0giWY|05xAz{h@Ae+bPPY+kWn(0eI69<);me{m)&UfZDuu#Lq9b~rOJaFK`fQ!AR=gUJa)1SnL*6w=6fb2GAy&?%+Cq%TQubm7hOC0=vvB?uB~s^PZ)*2g-mCF$K#d0q66*<%l?GXVmdtjDZXfiMAP}pJLOWA3_M*YmT#hpT~F%EbbDG5+Wu6Z8jCE6^>kpi#FLBDvG)qEo|Ldhp+esyL-#mMolkE!M<E-0xmI@ybAWaZR8=_`H0_Q(wA&u^*+Kr`YBM=oHVFX$f!e;K#|(^T)b|YYCy(A!Od=r`!@y(#a>djdJ*%H=#t%83yxuZ}S=)z(9wj4Khq>>pB0`BZ?XZWm&@T_rcXVw?zIx0P^zRYgE}icH?$NbNa5H|RAU^7xMKNnabv^QMMIT_L&r%M{dch2?Vi4{~OKLu8My^W+qx~3Y?k}uhD|YK8UOb64nyj?pd@<SS1k!O^6Ps6X3#yP<fOL$}B*zJnj`SmG0R0ddZ^i(+V)E0B4GSp(;O_@==n9Ik&9o>s`-F9=cehMOOT<^t$amtOfbCpi6FzImb2Fa)Z7Tnz<86biNGWDFhN%Vm<wx&iHy>L|G>bN6d$#nh)#=?LR;~<_Le8o3sl|~mD+Q!7`O-eDf5N2n%gvP98Q;E7ne$ig3Y-&6v%wWkdHS)&1_u;*##2z!9`R=Qi+FcL$b6D$_Yc^OpAPalz{nfshvaJRH7hXz?q=+WTy`&&t{w`dVuOoruwF0;i=}~r(J*mXp~X_vjrmNnB2-Pk3DAH()G&v-Q0E9ilIdnhWJE3VMFX<OqNjUD$jR1nWV1gViiX}({4=Zo8qy2`Wy|YKVhHLKOu4;iu1V6_b1H~K_swM;ENs!oM~@$WBJ`b3uWe`pd-v&4CiR9dLct!q{{+9YE)l88AzSnh9pIqnomjMiE@dOqiu282cw~!q?s`BYVkAi0TxY7>ugxzGViAp<!2Wm9EakHF|4jp;yroL9cKqq7p2o2_x*fvtfxge%jY3`r>60kvj<Uj3v|G$b08@W(GEPAS9szZ1@M&XF8hPsCYE?O8WQ72R{Hi11SmmI{RnjeGi&x3ivF8+-;X|!RSrJj*ZQSAkgfWIg48OAgz5s{-nuc}JKs1~%tU`0Sj7Fmo#WXSp9ULVstRl2tsA4^X01`%obt7Y2?-)P()ntZ#X-psE$FiEWw{m*^EOj+cmbrM9tz-5}(=m5?>(U6?{|pIKCnm$QOF(TAibKmy?Sv3Y0(E*V6|aG{Le*LW85r+f8WO~LYs5mRkP#bcywVFPRTZKD!P-!x(I`_5U@{c@@KhNY7#Qn<kt`*6l&C-?q>3mQRUQk^D|u8wUPlzI`_;X@du5i`JX1Q>qO>A1mkoxoOKH7oVLFeSa@OfpwXn1hCQ8dxA!s0~b-7$*Dif*-SWATQbV^7R+!Uf9bnsT5tA#M65>bVDAeX7007YQRkT4ibO#~*T08AoG2}SS$VBUs^0-10NMZJv_2mqBnmB@Mz#CaqWj%ibcBuXk)$YdZhdhbJhN+=Wn0IRA-L`WuU7cLRbQXqq6Y${ffu~<k3@+7ZhSZA47r&9%J06;Wo8Z_$y5gS|$oA+B=#n#@vCiil#yI&ixF1NPEth~v|4RhVuwQgJe-dt_Uysfz(n`6JOI{kcHb!O*n?&iPVn5pi=NzCtPK);+G^n6E>R%=S&swca0HAk0?B1d%G^*A-}_jV_~?O#>hfA=~gyVs;5zGPWWJ6Tq`L!6lT%C_j9E*b8pd-k?N7A?<>xz)Pu@f(}-)P|0~i0PX1YE8|<VoYRI!Ht3k*|l}~eI0Huf5Tp0bk57^xEWj1>GFTJ>-BBf&Re&B-(Ake_IAkayKQrC-<baFHd7OwbIxVIbB@VwyYU?zy0dy_I?GQ~m)MT2Uya?aj(4BKah%Vmee}c4>9|MVxTbzOp7u0GhlQ26!`hnbw$K{mK?16H5XgWGBpHX0A&d|i85t1~5lNC1G8`8<s3(}*MN>)NrX{vMp^uichhVp}+OM^RLE`abZz&-F9-#L5lAc~w4whU1uV<@B44fS(IzP%PtzpC8Yw*0~Tbgb=qO`$Chj6o4WgW?_@ns+(rGbW~N^{j!YjZ5X@!mA9H(koBNY9^9%LHaY{{aQsp+T6>jO{^&{Wt;^0!)y%rpeY-a2b|}__CpmEuV57gd60DH2^MmXNaELi3|TKCDQi@2s5*TtgxT<+g67yK3X3oh4wF;9VSCDO&vy}IBc~WqCz#&IW73Cb0_#PM;`WN!ql6>-Q1_*#VQ*>Jxn~I;<MVb<L~2G8SgkAt$r30b6mq3wArfTD`U4%x1moM9u6O#&y(QAFospcpVwwe{+CZNsrbL)EmdBIlr5&Y;u%0ZfYjzt2R>Sc9yY-kZ&B+TK9LoQmdxAtC3wp?GRu`!S2T=RPfwzIHO5Focb~9e7O5u5`}c}36&8~kZ4SLL+Z$!ExR78!!}~hivkZd?$N_&$U=3v|V9%Z><0CxW0S+hwtJ<N)i;-Yh$jU*_^4@AwdK3dnB&w6CQYgTQj^OTlp=0M&%uYFQI)d*DrKa~`&CV5vTtkd=!9L-(EzpqX7K))$&^_l`59W{9pZohlH2G@fwDhycTEC@XL=bYCM;!jt-Y9GyRi$T0AN!##A8b(wPJEmXf*cQ!<?c!nkMAs^b}P2hbttij$snSMSko01L15{<P4v8_GJ+(CS7s~x$^W2uyUI&|W;${ZgG(!U>mMoNII$XHgLgQ>X|}&tQA)XW90%3LTrgqW8<$Ea)$^4LlLE<Q#AMZ2N{dw+(aG?e9qawXnvq19_KE8I@F<Q@?u}o!c|l5Bw|GCi(VR4NCnz?1fc1=po&A(6o0O=8;waadf@oY#$5c-ShzvE9VEMWe^wdWv)Fl~0b=PpIH7Fe0ktw1o<hJzW*bOo|L^`$0)Zddx4@Ah{rHfq6i&U4d9FiKvw(Pj0{I=|4CuS?`hif4zTJ!}HNXno+&-y3_#r{)FSqLhOqa~)9%NCvNdRe~>$+CxO7|m~DiQkkstDHEh5S{6O`R<q4m^*XE$3~8_?58%U^OY$?x|EkKLLx4k10g~OL)v0p1}H4ko!)XxLK?c1aS<~EV-+-(>Deb~ntRsD%|ur%gliKt2V`)AZX~q?+DMR8h)=>e5QPg^#$rbtO99(j6X@0%jH7rZ>0H8c<s&rPiVUWT3QeNjm@Ahuxe=x8!=rJ`Rz`dn4{agRKR&lq0s#c`D#E3%!jrQ@D&#FR>Q0s?kfxPPFMmQJKT*FIuoUKGZvKOr2ES@*IOGQNO3$dLHUO_y4<r@eBBEiXMf{0Q8q~#Z|9FETr_iNFnF-#RVHOtQex_nI9mqblWLl1i7S%+E^ueQ(a9og3WJtJKx!nrmt*H)v{P?1vI)m})fE)Hq_~rWk1mWYkajZNa)Drt8Z1DM}fHN8swdNa<Tjj~Yl(E2kpq~q+02^VLBs&_L?88vkNW}F?uyV}>@FDWkD88+S7VaJdz$ZQ*zayS9w=}(oS}>=9?P*ZeTA0PfKsjSE`t8Bz7dwJ7JE;Y<B(gFC%n#}Rx@|YP=bfPE;RNXgP0YWwH57!HX#z|RKOe+^=V2sG4=L$i>YY88?qivJ(3pM6%YpK3j|MYH+g_W$p~mjXSWq)V-Y0Zl98uG>2tm5K!@j>%j=591TFgA3eLZq3xLyTk`j+}nV9fGe7=WrJ(y-8uv4oTOR}tdqLgIoQSb&VSFtxsrNB-~^iQ@tBF7%0?FBXEe-R7cc2w-5sWYzITijFnUjqF$`Nd_XfcTx5PR0oV^%NU7~!|hj{_|w!Ep^b&rzgOp*%X?{&vd%!^yfY%XDmDScmvs?iz%|sOL+>2ET|`aU0F_w&2Dskni$O3p*L`_MBU=SDFJ*jmQq0X#dmKw@XDP{Mvwbr=V#SLdAlOYwy4+mW7i|_=c#k>X1$|*5aO28zSa2>H(`<_zP{=Q;k^$)nCLEfg^3;J$THXqoA{~^Bo3-gKiYr&y=N+l{wBf0eRG?)dUzlWS5K{1;`UW69^r{-wHbRJ`?CdVB%@pOXf`y*3P}dfP#d<yXlR<rtI@jwz3d7ex&HYrU<0>ID#+=t+i2k&iEFaNGX1sJqXN7~9P^d$TLSzLuH%a8tP_0d-(Oy6u%t1Qg`R8xuYe*0h#04{rI0Wt~Mma<RZd{UC+~H!*gs}pAyvp==B2d5d=RXDj0RRoK%J>l=CxQUMU1eP!MJ-~p3#oUxih*gYxEH<qQ4$#X(&$}dW!?=&?>NVZ;}EyQY7ewg+ymR;oNdF1YX5qAS&C~!-`1%zVI5yDF-e__xCw3-#7+p_pajNq?BJ%s+WvBDL8_G33>;2{LVm`rXdYUh!ITU{&LB&Iak^Ozbd>CIQ>y7bsl+^*g9Jf^ZcQhuMbXu$gaB2qrbk6$=X<CTQx>7Vmzdr&#<;c0iZ4s+XqXrqT1m6l5j{EPhjWNy2k@>m;@{Ot5Gd^vUzOTuuKBp^Gm@g>FKa#gkPjsYbj08Yz!dQ0?o{m@3_<Yc{*vc_0=%*kn&u7>?p&ba6y1%!?Ar8FGX*28JS<Gh(>O`SI|5jh)S8>0tyfdE*NMU&J2lK5h|*P7k|I)dkC=;YJtD9hKjD?SXf!?p<rYzQRgI97Q<XUu>OhG?gt1MdnJoRXP@3pXBc0$pTVYa{Ibwmq<3!3L1d`fyL>PEUb&<UT&*l~Y>*atf(2>d(bQfv>jSC6VMmm@CqN{<#ygx3m#F!sj^xCd>RiUh)In7-o$vnt~q2jm~%b027XGaG?LxtobLt@iWE~l$80*LEZ-o?Y!6@b@?I+~t0m?OaEm_}weQK8$@C6R;uY;6)wr3?9j_$)OT3DOgSk6M~BKoN*cKN*}kBfq@-nkjoXR4{jy5oFOS&S534`p(Td+XB9Hc2z>7buqX$M@lHQYlM)m7DlWDco2Z<N)Th!0tys{ccHPuI+}$t`DqAZ=HwA=Rmuf*B}(MyH+aX&Z{>I&`l9ZM@J85?FE+Euy9LYG80~3hNDUaOnh5$^DNNK#p;XKZx`=cwWM7e3SOBvo1sQsxQuSo=hHiss&C+!0pZFkMcdxTmd0pB8DA_Bth3*(}mI5oXMO5hBNkTmR1pu|Q4=!n~+aJnZAJqlFGCJ)dLzc7d9~JbKWx|=@PT;7-e#Qs2Do!>zNmf<+A>pw@(r@kT_3z@1sd{Q2I9wf7U^3lu?l>L*fu;|C-M*xY4uTqQHL$5s-8g52G3a_obm}d<Z*e1!Q5be%Bex)u;oG2XfR{w@d)BMvWgYRBPqoL;K*e+SpaG27>PvB_Seob~;sIb+zAdZQ1GEk=FfKLX<mTX?ZoYzc4y>`#iJ41X!iE6&?#OaM91U_Wxg7S-@0rlSmXbtibZ?A|2Iw5!B}J}^t=HfWpq5s)VH^ym=cwb1tqCfZ9D#vo0Cu6Sy4vx?Sc?oTx^eeYpjB_Edi<teI(HPvZ@#A}2?z;e|HTX*d$ZtZO-}Hv4EF&;Y2Sd2QrkH&W2nCfnP5_~W@7>rbvyplEWr3kd*CG<(U2#SluE46GbMs>G1WqT-4)8?L~}0HDU^`n`E;#0Q7q8gB>N3@_x}x1LKIH}0P3XY19YW%98s@+!KwxF`XDfHhE(^YLuw0vF@r50B`C6mc94te<F|Y&vZxRZK{RMn#uqUSD+Bs1BXw=oeyls47I>TD5f5QlIn`*)rtdHv9!2L3)*)MhId1vQhih=CNT36gMm#7+2B=r9GWGVIlCHe>2^LF6vW3WM#x!O;RulG0pT-wKYF|bcYL27c=p#!16LaAIfMIYM*7meC^Q-5Oe`VsGI-0>i?A>aFAuV^axOyW9Ki0)_iF#9bFz?0&{_#C9#Lidt&{aH&w#ZBH#71+n=L$-aQb!v6I+g-ncitsiw0aSEEu)qJ^X{T@IBlv;GM{u57yYg6X?RQ04-u6hFUZ{;iI6(^XBjJ%BuZRKf+en2h(oS|kd8!5KseqM&;C1nPYB{U<#S~B%;|j3X!#Xl@>^+<06)42{TB&dcpdBDs{pGpvHEmQ3gF&H#DQ&FBR+8h$$9_<WI3COMWw1J)qPb&&wdZ0-@NH(9c9=|fQr*`RF()h=_e`xLIRW(U*CODOz@}5k?bJY&5Cihr-kWumoIo0t`Z`C3S238<@B=n<Yv%pmFMMbDXZwaD|W>;Zga-E@J!+3JPtU5{c>cutzVCeid^$OxG!=TlYbnJ$+r4Fj$8Y;&Dtm3u_pD!XfY|g*>&;kDlCHsSf2>*1at+VEumm9dTGL(w>~nP1<2Ua=cSOAtI`V|CRa?gNa0|^fl?s3Z!O!8B|c3dBdh3Qm1M2Rmj)vy`lAM>e|RlY?i=$6zs;(>fa4xTrC~;DB2P}Kir8cFWEt56Gav+55tu`V@q7ELh5~cV7Eone(bbKXVY?=hn03LKEdxDIBwk?uF|@j%JxF=^4#EBcKo><uTE!)wzN1<ob$#NB%haF&d!xO!B$ALKQ)&M?W=*SiCLRI~JapPOSy?rS088)|fM(0z4Yr*K7<pjeTMahs$N&n|^cNa{xlriX!KjZKKU_>R&=o0VN+~5$wwjR96Mq460d@i1Z0JN0dX!YiWx&lRw&gT)6>Y|DQKlMX1pyld07!5t31H+v3FrWn2{9(fVv0_Qmyete`9$WbzAoF-kBNYA`z!3(JDHAGpBO6on8;g&fxd~DYE%~wrqdw~Vp7xVL`5Y^^sR7F<$F%{$j@;w{6P{@GBlWo5?bh+eQM<r-Fs5^tHO45*-3VgPeRkHPa}*pl#v+9$EPgpSXY0>M4QcgukuEx0kxZGI})zqEV03VVNmfClNq(A>Wmpv(s@Xo>5^i&)u&v$c;cZE?uc8C%UeK8I(2`PvJGw|MoJ$DV-xd)Wo)z*JdkN^QT(izik{VzV#X<imI)GHOj4BY)6H6rzG_-jio2k&8UBC+Sxa4QNLbIw3HeSQN$M_49}iK<RE)%~;GB=(XRoj_qZN&4D5W^Q)nGVda_3qxW_A!66w>fu%lt`HL5@YSIz)?`G_q!rrQaXfSB@u@$<rC~P5e>CDNr|M9x;YUps^#7P9Ndp`2#HZl+@~!pV(nbBT6J9y4|88ig7PRe<wI<QHg~uZnD!{J{s$*dG2u3w&7$%kLbKbF?OWt5?S3})J*u!RLmN=UOKU2b+y~9A7-b+%E`h8jiqdDgP=~yXHlnM)Fl*42?@nRGIqWha?F}DQtc$hBw;ZYW6dr<`D;Hbsh3cQ!U@IDG(_rUFcb<3qyC4CiB%^dJ0#rpbCW^Vq!W?`r?gG9-cR5F*IPuIgO{k7jWe9q{x)^op_uYwjno-NC5#QbDbEg3Ouj%g(YF5bk1|hbQ&T}2y)3aLqAc9q%{vapcqG^lw_wV#Mok%p$6VQ$P9`lpb<z6iv2mUNbS_A`kbUJWv8{_F)R4v*!l;Q-6n&I(b6uo`WmBdorR_+bMf63Axs*`Y$?e*gqRaf@mmhgVFC|Os#+}BMeWFNj$(%HnP4$l<YN_U`=96v-o0V=gAHM9zJPXNy<Eacq$=Z<6N>usEJ$_pRl+P%Z*Tmykxgrsbcm!ug7H5n0KPHM>grk(l(DI_kik5}+**L^j#W5H0J;Pc_%IrRuS|bVhf4LwfV&;BE6sA&H6(iAxR1hLhNuZ!Anu&}mo{dCeN;dX56|t##65)g@Vm3vop^+7_@^sQhI#0i1yo_7IcZq!5jPR$B+S1u@#n)Xghjdl6xKYOFB;i*hTzxW=IYx~)kII9HCP%23kqMXe$jmhE_2VfkrzkBIRhEp<W<x4I=9Dps?Kli+Sp3brbcs5qt3!IohU0I7MAgO(ac4+U!=hK6SiZ}u#E|Oz1QMQmH*Dz@VJPZC&#7FoN1Hj(On;Wln3=|89_6LIs(2C-wujr4h)*HEx#+M;q5SNNcUPNKT-r!yYS_9aQ!!neWF1#^uA<MP<{?=lWNM{pDI`wmMuyc_lpCse6m{*FqRcWCYYdf;KBFN?qOzqjJv37C8f+kRl07;Y4Q2)-B_~Q`74JUNLIM9LCeghS(ST-Bp6-**)`qFom49kSQH3HRZ5v)XBNLB3XyVReYNlBTsi6_kN{Y9JOnI`dOxCgv#wgX^SWPF09~U}fO4?KtB-~Vt>@rJZ%2g|gNwMZV78yp($bzG1ViUY4#GSmk;e!~_Z-`VPOwFu3zQR4|b)tEaQ2Z9(3Z~)`#q%8Ua#IWF@vfrAKdaN4)m9@lk(Eq|>&<f06~!+2ooG7s5{@rKGSYaE;D<5|vi361%3N_{N@k0y8XbyZ$mpxOXROr3v_sZj-+#U>AsULP@icNb7Z($pvS_cr>R0TfN5Z6#IccQY^mf~9$6`oZ;L~`+nT}aZJ#*ZNWYWL<nT1(fYCYLOCANme$4g>9Z1lcK8?mRA&}UJRgsCcxOBR_sn%Uo8<YApSWLb3D{+FyYYhmcKvBwv`#e8Nga;UWpP#{C(2T@<Pg%ehT6Co+1^p{LtbWw3O^GG=!3Slw$rSa^2iXIe-O{jEh&aU1hL#7EZNFa#fd7w&SWP79|4blk<rQ>iE4hmxvAqhzX05AX`fRdpi0s%n)C51SF#Vp1;riEY491T}iC?z+WboD7wvC#97(DEF%tkuGwgQS9xh9=|19tiqwBbNsBeJ}`(*=FjK2D$qBjY8D0p_Wr?G)q~5fWb{O(!xhp5rYN_3iXKI?=v%5=DlB`@3R{(-GAo8x;qQUPa_B9xb(T*c&QX3OFBktQ1m4_+4`|`AVwjwXYRBRCM4+aY1{$CRB(dMY#n)m?QkY}8<WWO_qs>BhloA_ayvQwl*02k>HoZ|b2xngX4O12^+}2~wF0~vYu|<^<36<fSQ_fmc^=3fOWP!O{Sc#S=B`hE9<PT?8?jL;yY525(%O9Ia2VFW<XsFQ%$=G4OuWephhyHxM$*QUu1SA!E13YtfE2nJR8BU(0J+|@e3oRn)}-t$D;W%$J-}jg>s2dCG-(_N3n;#|xzg<8Skmio)A5LnwO*m;!<~(>@O_t<ALUrW=g9c_*?ff=c$is`jc_t#pxmv=I#t;j(>G5_UjBmmYm?>(XmeLnXAUUOg76`Ts}-9S1{`xUrY!T|2ZQ8inv-61O1-uO&JB>MzU(6r9VB5dH8*Jn*1Sh{EYD2<r10#N&UOOyul^w`^r?ZuWEbeN6G~Ko<*!v<n<x5LnU&mwtFD&?@u?t_S&~`|3dy>#>Qz|`r@mi!V9NWI(-S^-0J?9L2v$8}AI#8s{K1M2h9G`p9#37GjbVMfO43U~lSc&j%&ywee7m^Ek-;hRz<rsKtm~IDlA6q2Ie<hLVU>2QuzF^$qc9$hJj?1Dc5b=@mmXOQ_@nNvtscZon?zIjlv2`edJ`BD6;t+CB3Dw$h{92?HF4XuK{srfiQMG2!;>@Rv&85`_PQUj2eaxP1dX1jkyQ4I<$=YJX0S(!w~`O%?jjB6NE5xv+o2&ZC}oZWM5T{ATFIQxRKxGq<`8fyM8Amq#X4CdPNthSPQ@90J&Y3-{DhhHo-Wd&LR^u!d#OM%dfLl2q23@xA+BjbTsokrMgNxtj(AxHj-<c?JAIH$B@)(vZBGDzx|UU-SQQZU?|o_RIeGgWD+f7KTE;c;mat<8;=nvlN0wb*&FwSvAPs`dAG9AKfSa_=tgDi>Tn8w`n&!1t2J&1cb}(CWi9vnfV)e^GmsrWp$@01SWmJG&?OZ6Mi8S?=<iavy+9*>mvtk!Kb~n8#_QA_IVq!%q=IPFybo3$<=#`9G*)oR=zBRdm+l4_g_d3hXk}c+M(dvx<8I$MboW^umOz7+Fgj`w!%a}gvah;}F=+39<<;v<_0M@rayx%%)pcp__vQQ3nI=UhB=<qwFO5$6>HnWCB`#i02YG(tg37VDmC_@ieTh5#g<jE@lPIHT{2n(_X=9j#O)9**{hyw|L{NAavbdXcH1QOp>=;-w+6*9Of_AT#Bt)c;*U};V%oy0t49}a%z{~LZ$KEy=6Sr1xO{?v6tXdsul<7ue4%H?;E7f-|E-#w|tYJ0eW5b9!p4`4BQy5?ikeys@Y=I+Z#kMsmUF?N^-;NgcKU+u=X8)pS?>XMoy2}V40F9Z!7LzLl*_7dT{bM#}go-Ik=>~EJ)LI2X3LU|{~w065UB3#E45p1(oUZ0R%Vzt?rs6N_Yby;rOAai?Ru_<7RCRO@(VPg^8j}<3A)Ubc{oOj-#B{S^=UKNIdJpGRm9-$lvHM>LUSuA;i5NwN4eSfq0{zSdev%YznEOxP{_$8|2f;E-a!2DYesp8vojx1}`-6S0rvSC%kX3y&7E2-rI{CDb>3wy^0pm;kz)@QJkdiDPVS;8F)^}R9o-x&AoS(Pz>fk{hd_x-wY=mNk!la;}Hl3A7>t2(SGD<erTE^|OfUZf0kEPp;M7^MLe<zNEP&_^3w0}?@6zYbwEWX9Q3(r8HC$NUA^YcKwkmB#;dtjkyrChRu|mmvl}DEl2}12ke0x3N<%GI&H3?r-AseM9LM#-u*uKu)a!C90ve7rAl)oKa3Oc4c=Tk%Pdb_?Zg3=6b!L@o7gj<?{m+zq2-2M#5fGl}3~9#gHL#J3955H<v7a<hdxOBYb~!;V1!y@4E1Q=7U64h|nc1VJLc7+LCzr%eElzUKfA<Dzw>~YHeAs&<sMcD;(KKU~$g%d8`ObS9KI97_C1T?4NMf!kwMR&nivl0uCn5vFvt#h>wh*4gG(DwUTMY;d8v>L>5Fp%yNMX_`-Jqgb*JZ(P?<^VC;Xo_c<`-yX_4iEA4?Q4*rRaSoELzdR)1Et#Ogw^-Utt9wPC^Y25D1EZQT}wprji*6*tpbe@-;7Ad-r)qx~<tlmh!x9P7$sK%L*8}PYXl7??Tz_JA>md?5y_1mE`I=h_*iapjsO6WubC41f7v~e-a|64s=U3z~CV54=v2m}!n8smjp_F47b3VM7^^oIL+!~r%<IAnOU|4J7WMT`;0dibz2i&r%j89<+C*=qk{#=AAvgVFy<_+MDdP6m#XDrb-dfcPyeSb%HqXBp$PMj1Emm2`va4s|{ECuE6(Wg$7lz%x}`b?#}Rdm~-9YCb0qurx5E`#2O3bw3;)#lI${zrpgz)XmL7tBWoTAIz+Ch5mYb1keYFLalQf6kw5oTa3X!JCxYKVwSW`QxEVm+|pVc(sbKdoIBG2sd5+U*!pe1{4*t1Hm}Z&d?t?7%Chy0oDqHpM5(gjpxWiKeIgQ1q~jGgI(=6lN`S#8vEMUKX7x24cKsVSn6SzoG*F@p4EaRc@Iw;SjUpKkry>`q4qSrMXJUC1J2w;<=N(<89gC?CpK+puh@8;jCF;%tRwueY7>6$Gnx`qEGvhw~sO0B3><vkO$-rg#8*B7fP2T_AsyV^$T#cr*R$FDX3?AcNq_0f$Q%nWgXNiu&w_eOOuw|1s=skq}!aoHYRupBfwG!YpiL~*q@DC%*j5>8utulHY>7{^P>+)|mPC5uAJ0;}#fTCVeq<QZjsmu)K-UAT#y3B?O5cUeO`nflvlE_0v%fuEA%*8yQY8dS$#<}~bc*y_FTznXg7(#}n+ZA&&i<@K}>UB-5m#hVN{viMigD|yq3BZso+`zj1YXqP}?^d<dq2-M-V;@e3MhZKY9!t-1cGo?-Ti%Ot7O?f{(J5ztnZTRh=UM-|yEe?=r<-6IfRJOu7g*L0(>l0+(S2G6qo^z6<r0Dlxi;)%=vGOowqf(CEE)0Pp*LiifMSO@-@y~o{cOC0iCqE7zZk>#!3qlQJYvl|k7c75<7vz^${YI6c_Vo`QZYfel0lbf(t3*Wrz=mN?!4e2asf`S6bz5C^C9B__{nMECnn>1NpiGJaKn5D4<|$v+DWeTxtm?CgtF|;U!#2<XJv}QMjD)t?j4BCDQG<{!%c&}%Uq9{9nSnDa0^oGPav6sG=F@R>n<MM*GCuS5|W-J_^^$B9kFZ5|7}rc(zW@rO41&+<L`ODx5n4ie9a;fA((larz_nDOoJ+V*#%HDQjPc6t%;t*0`}ovgE#EWEQpy0$IIZ^yf3INPJ0rdi@d`YnJphsTKW%j4a!9{RkG?N0s?@yhO3_MY9oeqF2%~PqDP7IG0|h8aKJc=6&ZEpHGSrTO`&C`3D<+bJivrg%w~lBbfO=a<O@6<&O{bQ;a#SmT(}DDvttXmK;(^U_!k%Aqsv)loZ`&?IVFw_Cayi-R|R3Ph*f8SD+1yqvpf-~*&iM5C>La&>>8&jGT2lA9oH6MV3uE#?%ZOGe0PVL$G+2sLS2LaNlYGBfg!B5bp<d4S%6zl+GW}(64*qb5fSawa^pcyhAC|52DN-l1rMYR){|^T9=k)XwV%-Jvm)xXITp3H+FFx1Vwl1HelV|l!U4@-Lgh+9xj}~-5}G}$`A%xx`~zKpeIyhYmcb+<EDkB(efwaQ>lmR$gax*1Dnk&xXP3LjjYB7xTOy~pKOW9D5Ji~lqb>5)q3x8LDYShno!wal%z`X=znW9V;Yl9SvioCo#d_RZEu23Eio|%4Fr<-4O!5HE$GJM;5<dIb>LPCUDk#LK`j~MDP!OsSE@xu(d=GskK_j~&btabnuXPB@w6x$Ot|y7KZ5@}0ro{o*2Rkh-p762rbE5^rw6kmN=yT1N6mdTWO|{i9Mm&90x?x@hkP`od;TtOrilOo5mRa2oq8_GF4QBCxPtnUvQPD6(SF)<Dd@kSYm2j2a1eS41a_J*jb>?|HIXCRIluLA8u;`02i9`Pr!7s<6o{IUMag6iMP3h=8GbA#@ScBdWkusP`qK}(fSoDIgERPs;zre}?J~Y<Qx{cP{Qu&FUTv>ETAYrOUu{?_CNsFNeZ37SuA`|Lj8g$197ev(4EZ2rhQ|wx$y`HVPiKR1TePQ=|rZ39X+s|M%vAwwc*mS{HJi~^g$gpLrl>7jVn6o9<S!qbM1!h~i;o{k1t%1rL+w<lDwCO#|%(s2_!8mia?XMqqr<Mk$_5zN`g%!#pdt4gdi$dDtz?oxy;SiYVNf3x+%L5w|IHgx?qMfY!<Z!Ctqa0NDUQa@&i^7D;*hGGCfRX;EO%F<PB;;LP8VaNSbU6-|y)-&4X7)c6Ni6lEJqA3KBAJu`4OnSz@#)In5gBMR@FE2?53!prE$?pM3x!EKq-Mn4)<4jPu3=8+Dn&rLkWZ;Unv{d7E294GB{uY5?M(M4Rcw04qR~4W@t-f~ifq^k=%QW3*4NG)hX~HnG0i50A-3SP292Wf#`h$F7H5-V&9-$!;P8k6KRpKH#SpUWOr2v&xfhhT0$tj}=0<!x)s1@xR@Q?`S1!>dn#9uOt=>8)ZH;7ft{jgo6k+l3U+-f-=JH_IMWBoX<j=_<sLu?LOl57RLqZRe2KXMrw3}S~KVy8HK%8h|U`hi|)>;21bAnOysi<{o0N+akrXZC9(T^n+D-<E3Z8Z0bs@^LEJsE8Ya0ka28WX1L6RCw&Cj!Rej@u!c2fNy*gX05gLM2pzQ&tpMHrW|5$RpO!Xbyn;9dyff)lDPOPc-|oDKRof$<jjVW~Y*jLNne=c`3;7n(_dnZ&p%O_yw*3DcELFLi}%MDs62J7W8Dci-B29a~&Y`i9Xu8>j8D+WWqf)-l7MD6fyL;?5y&IgDT9VPs#dIq)9-ITuo`dBIW)?%P`>C381!Nd62`i8Z(JNOJLTVX5b~tq5Y#W_SWEU-8Zk;0;f0}{YUKqZWX*rIv2hM-y>4m)RlE?Pp}rKOi4~B+&8eKyqO0+{?@9bt@n$3x9MC!eoWK`MKzrbOV^4sxR~vO2ul5Hc{xtzG~!2lZKF#6?|_x?P0O^#`peNd$K6?Z@Ka+pt;C}${7t)-DU2+H@*^`>ImL%ayuITj=!ZestMQ|OqI*Jrho#%+U1YE*v<sN9-WwmP9^nJMqNqXYGgt)`xa3s<?frHC+DgX^h^zV{x`95g(SUt=CLQGDD*uvJqAq{+1kJB2+Vv*><$|mkM_6J7N8Lm2ECK<9F2p`V326%H4!@Es{>(pd16KTR`D<lBo(lBZ*6`B&Iiv>xwL|t@xhoa@S>7o(S};;YfG6{+!!%$!z>y;X7`=wC${N-+Ct%QIcHtNO66M`{1X?rWS+>0ZK3?9yFh>4d7?`RBoj^-DTDIz`)o6D(cGb2YT}yFCBTHaIppq=pjaf^Xbhd%B5#w(LM$^nc2nL=5eJ7W0x>L8!KB?qiMLr}3wc8A^aVbA{vBP{2X~;HC6MfHUS%!BQA6f<p91)<L0^AV<8;n;uV%37Esb72kKP}P@TlitaWu5&si8qu+U?a5|2aN*oB-q?5(Z*H^XsV>prms#k#i!FtD?&4HFoTCJ7YDP8HOw?EkA!kos-%3|Lh_g7-2n_m#RJ~68f&tt;wzH@!mzd{wE<YR{MX_ZKtKQ^_~kj3G!FN#;4?hkP5e$~;?e(Nokz3yB3#%h-Wt6FjEGavP#%MUW7_k*3!vqH(KPbkD;=dP#-ZD+4T@LFMpMP(`;#R*lW7sLfOkRz?()C3eRSu(M+7_>l8s-a)(1GrQ9M>?|H2*M2ig_6QH`CD%ky&&!T!eut)|HLq^6S$&oKUf<?oAr4%i6RZ@<qYwPU_afB-4XB+5DGoB0X<3nyE8N{eB`2j)2X@06Ce^F-~NR))NiSqO|iGx@L4Kmvf%kyv`7JVgH<Zo6Oi@+N<0wz;OD^gqW>99^9?OWXig8;@nL%Q|TB<ZyB(g>h47y|#&7N$|Vl9^Ndy>E@}oJ`rcIU>4U~Oj^+tsaWyy4>2XaPev{xUtJ{>KH`h_HCDLOJ_rM}GXOXDWMTkf0Av7k7d0k@=<KG(?MSBB;*=L|>PVbQbeH%^g+v&Bd{xugR6*=&MgOT|9rGwpOj`ZDR6YbaBc0KjVsL0F37(Vu(c$P2ISB=qBhed{(u}xL%f#nuNnT<RK15ERP(?j47*bPcDkdo5p&+4$sWKhH+TxlTw8Wf9CdQkKvN5J4|H+$%{YEj8UP>X4c-w2xuM)emXjUbOA{u;rNx4H_(xHu<qOLwT9C`^!H%)dEMPPGbiRi~dRXtKUby-FXwip3qiZDyApoK%ZL>V*T%|yQqb~O>;jNEbaO6}2xI!kl=txu{a#%bmn!WvU4idZk;0E!I6W?5}rshAO^i@2y&GP92IB2hVBn5sn#4@vIQraTm)SY>#r7^!5qLPyvm;Hd~x7X*f?@}X&zOEnrZbW($8Rf#<RT5)_tN{X-ubV4SZ7@A)s(*3kEk*I2*n_}Zn(NmtSSef6k%D^LjJ*t&bW678`{XYrAvKWO9fg+;O6{Nh7$!Z2u`+e$^kUu1qRDHBaf|IzS620!ixJZg}7(#>?0+mr@L;?{BMS>(H1xY#plsO7;YB9Gi{*19nWbJajA|CYzgD5qR?YjCUjyR&64WinlXUv2_*6TZt^|NCGt#o6>{^jLB0~4#gRhyV65E^||dspkj&o>l7T@ymCN#Z)FYBqLb?e+7lY&kgDC{7LWy&6C2PjdCpRFv+>8409|xB@c@e|k~4PM7?sBgzK9dVj%wc?+BtfYxz2v4-75%3Wy)p;(VrarB@FDEV=6v?g$0L=d(w?-$fMV3T~&xQuSq;*|t52ZB9-G!aAX1Gs=N1%K%VlqPDmgGz#kEqmj`@yFpmbCLVrr7T+^VY$r`yxHl6(2I!a^9|Qjbz5^L=gcZyrq3P7Zt9yughbDd0wq}1I;)d*InE()?{>12u~>eQuZvH=;~(rN4t!Oe%GmH#Ca)>}S2($!!*3ulE0yRN|Chla+EprcodxRVY__>Tn`C9KmOo@3N>1h;Cl5kBYz7ah?*ma&S1_JuEBrt(ME!Swac*fqqDbv^YCs?U1qp?61cIHHS1YsN_af&u(avZS?F{<wzZ!tD)sXdy$ngs#nnAs<6#pnJ22#L70sBAMm1!a?aRC<S&u9LRCub-l8zwC1k;1m;4+>EY_biODxn$j$wDPUWKNa%GzTt$ru78Jet&!5ng^jINO&JgYREVha0Z14)la}4t`M|KPcSg|yNc#INnIyUTVD~?G`#}qk1ta35rqZDnv5t&+NZERWjiKI~jY0XP1?K!|+g>x-TjCFWPB286WHnweqC8{en$wgbB@a_Oz{)Vh+^B9f6U7Zpw@>@Z7o!=2zxc8-f+o-gU2V9NGV@aWS)Jg*xOU1(Z5%oB4|`Y(7I@X{M5<Aqw!s8Yz%y<|fj(#|S{DK8b?uYXsHxI*+fV#N+iQC7)`3<$YfgMvL1==s0C)@{JoL<ZdzkbDr+^@U>`pri4)uZbLmIm~grwgeYy8f1eRzlvKXp^M62!^j&U(|d&4WZs^2y@B=K}jNZf*26n;&J!K$P96D{OtUPs|G$ZK6GEQ4+)ro|IrUq8^-P^zIR3P|WBe#5KS|GU_}$d6AuPyAx*`G`B7@Vg$`0XDFAiWk@}tP2C4H=Ce6n^pAJS0J7ps)|a2Q%5-Qq1ig(T`7DH&O8Jy1e55cCK%G(aW(q&8qnR{E37b`&{eWoM(*-!;zn+Tg!dNHhyh!*QKz{-eIrDUDteLlIn6vow?j<RVx4SW;4mhXByxi%%OKwCWF=gfQUHhFgsYm)gL%k*dLxtAx!GxwS6&tx7F>mV^y!e^Em?H6M5lTwO@^Xh=76O}dkeECaK5?#KK>d$jwU?nL#yI}H2$K=)Nr3^90+c8Mb{Z_#p@M>8Z#@j!S5Uiw-o_Jlt9B+?6sv(}YKhD{YSD*>Zvt4GcYMGDx<0u4@f8G!Zdv=3f64|dhly{kbq%<Yf88CeZ(X>b3DpqnR<;bg)G1wL`BpbP<ENk|b4Es|>y^VjfLL1ChL;pWC!V88^4md-4Jd^EPEO65IwnEuKAuHDesrOzlc*fxh+>`gNcEjL!~TG0{M2pq=IzqoRxI-m3@XH|Bt{g+)jnRWS1zOy2kwIbd_4eWURN9dogB?Plhj9M+DvDXb+9SZt_b{=2<iX-O1}_808jv00B;|&w>NY4Lx<k*#qZ}HGduSGF>*hC+W)-2Bd4oAhW$A5d-&`7@5~(iUxXaDn|WLHeH(Uk_U8;eCftk%7!^hskJOQVRYl2U{JB%6<)#EaKB-C6aH%#7%0uL6bg4+HdmVEYE_K~vwiB>e9G_qwTZ9=oAEKL;IcAIN3ghm!t8VNFIsca(GN<zEhU))5zHb%8xLCRsK+~}@fG#3<VR+BMvoJJ56CZ<10g$x<ozG#QxK$9Rl|Z3@b95S;3iaOb^%%A!b!aMqj_=U-HD-FM2vTu~D4K`4rmQJM4vNNB`q4X+ls5$~CQ|?i8A?IGnQ(!Q+jJg~3RP01DZ7qm2nBOEp~mQ(>l*5P+7Z5Y+!q4HOodUi;eRLW?o1e;VLK@FpPre&$-Jqc5M+I;uj>JVlc)mK)=5$-3<r`SgaJvA133&c25E8+a&R;WV<bdE%n^r(Aw@()0trM!BuJ7Zg$}J$8Ng9_9^@DRd+WqpM6?;e9wAKg$vfI1smY99bSF}M8(dD`1JMB6MVVHLJ*gvzotC8{*JB`ugs*WME7n*JQ+yLUC-JK{wLrp6l_W2PzdR|;6|l_}M3&MdPphm5`CDC?cUuwsfCRL&E~Gi77*wZket!%k)xkdMQE>rBw};fJtvsrgY6z)l-g`IpIN7KGZqSKs(jq+6s4@bAlb|Cr8H*)Ca2jzv9X2r}Si`)3St~d$#v0SN_F%19(ByHLVcgkpu%`G-q}Fa23C*0YUU4QEb(o}Wr4CO#HNh^co@*UIAhmhsh0)&1@iZ{Lb8<Ag&URlMGoQgE!8qx|-m(@>M(jOA?kh2a*F#=U+sllwj9*b|k-(WsDgy>_v%YU*>d++ni!W-a){{rEcmhFo0-^s2EK3uzT;SyYG3^PPOLQHd?Q#g5Oa_+J9K^@D(MIY$Rf{i@GK*<KHXTlkRyUEP;7^Xd&So=ZDxLjSZ`pzl^`r||%OpWLsd|BsE=|;f?aBs%PDS}=G>L%GK*bhu6iHsz9OTnPrn}r5ml>CdFX-#vBA}HgMK&3phs90)K@@ZU3f*)&@rjcK<SgMQMu~+bL-?ol`G>+3;KcxmsLM*6wDVLju4Tna?sSr|2e^->)n5gfoh7C}Fz~0)S=&Y)gxIA=dPG!1H(t|DRi`}^u0@j0qneC5><DPHL_sS{I9WiL&Sg;MQ&*V7HmaKmMj}A&FnQGipqndxJVv@xa|ou7<+K}GBz0Os3P4b1eoCEEX-~nt5fccYS1|CJm>P+NAOa{2M&J>il>n-)!D8>t2_Lm;jKd=}(%*Pj!%!wvk$^!j6u~Irgt4gKbG%iD=cv2`I(nD#ND>m#GJ6PM<uT0WC{9z1dZByV3X+|>(4o|O!A!$EX9H~3tB^O32T${#TO%5%=p_%{wpS54(7MokbXl?YsrJoBY=asQ8@TZ#_M&@N7r;>n^AUJUhY?Dpuvixgc_~^PBqN@(>ZwKx-Eg1!Ro@^QI2_4bn0<}hS;*djC{$M%ZWdTXg(2R{cGmzh*J_%$m{N|v?3lpXI~d>=p~DwE7Jn^1P;%@5$&g?ECnoCV@TbeEMSMfW3(XPA2<SZL*Fs@wG2Be;oe+=!{(b8BxP!`}1+Rz7tp&2)V|`_Es*%q(zsV5PZD8YA%l_2~>d31(1Pa%3ofU@3a{{Vmn;Xjd#>d^OiyY6H!@+;S@&41om&NvfOx4OXr|`WAWFij-Qopquj+iQ3%9`TeDGA3jM@*{9ZMeq!_8>gO2*@bnAyNZvgGEdklHR}~%Ci;7_!{PZBY*}m$;C4a{-r!LQQ53`4oEu3e~Cq<3z!jX_s?)?H-3fcb|CvJ4<8-<6@WACt<eILfR(pwBaCG1D(_0*g0a#fq=Aqy7RE~=Jq;4G8#kX<RMkGwgL(t_>_&pnN_C5hvt7UTuR<@s(W9J_{XXe0%KS`+&}D&soL?znq&YXMu{lN6VL?)+v$a&UJH7ANh{JXc+E^M%HuNdVo@;#A91NpuEY0FH34B<#b-$I}Y*UoLv!oPWjEhnNmG%L?jw;yk+pmAh3a&s$R%$ym9+P=Pr5G9wqiR42++4o&qRL}7gGE_`0d!#>n}XyOY!Tr_1Nu#on)eE}F0~F4gB2plqzk~-nw-?z<24a)qDCa)uGMU50jjnQWDCg8tzyBI<t*k$5MF;`meue_jv>CmRq4+$lWT4x#V|~efOBa@{w2K1eXg?kymG?F%!yheTVR#a;ie>^gEv&t205n>)Vi(>pk40sXt9nTwYccbLemmHy-QP|V1IB|1BBRP$f@#nk4yC9fE@n_S7L}wJLZcxztM)D%gG#1A~qEDd!Wd^12+_S;P7-cf4H2?Os~n&VgJhv(3xxp`YGfFJBrCAdDd;KbVU_?;nWBm_5c~kyWI>+BRwHM;^E~Dof9qNe582Bo#NpT)wN=Qk+bD9GF%^;xYAA>9yw_vr~O<Q2(g7PtmQNoPvo>{*iCTgDv>v(zGN(S0CwnqD8SIn1G3Ld@1B=JRVUpy@Nd_metjsm@|P=w2}pyjZQLq~qF9g(W_SR40B-;x2!6Uqb1*EtF3_dsgw6q-^XVL!^k}B|p&jR=X@ub>NzJ$3I~r^qV%T-*h-Si&j-@JT_J*Wy+&Kqbn>2@vz8?Ym!Ce9X>`$AmL6Hk3Is}AOQCV-C&NM+nB<Lu(UGTkh2ro%A@=TO*XviA0j=s!4NJ=P^zBFbnI=1>}mdRp?lBHsKmtjO@iV_XM8gYOhW)a;)e;SWx>vXgjA$w*t(k9Dnl0=r#CXi;+!p}Ds=y3_%nf#~sSop;CEbxe;BQcO~V<HCnzVFi*5BMPRPTa>2Vtyeww`?*|kg-0(4(vYNCS@k<vJmtv3^iZtQuZI<KVzG%ihBH(fL|z*-WS02YptH*XONDokMVMIWoK0*s;l2iy=TWYiteOt%})(#^|Sswn7|a&XqBnT`n8d)wfaYh;tdo?F4H^k9J5%sTw+)E5U0pRXutgO3J;3DUR$$@RB;Ro|DGWe#U}>j$Rcf7v*RExbLAIxr)2NMm86)$^5SM{NumT}487?`S8vQ*J<rS4`tRR+M^xU*tKHDvbpn9!q&y9a`wXqktR)qWY`DjI+Cyxul&idy>%;ZM#on`el|I-%|0-%NMa}P0)K)8nC#XX!dp1d-Mq?8(5FjFx$Ac1SC>ms7YR?B#Q38r=6cQsskVHI36meukghT=nQII4_h68d(Iz;kiw>*C^N348cn>ZTJ4;4Z%Cg1+CXx|t4d68Z*OMEVuZ{aA~RIc{(Zopu2{71_yBtUc=ZaPqnZ8i&Ox1>XNon|-C^mHhzgB`RIu1mp^mwD42X=$QX{Gt?e;;AShB;yjigreINPi5Q9c5WlUrn;lg4g()UC!C)1SrqK}{<Pgk%R)x_o*E8O4Y@lYBlGqE{4VD$O_CF!5ny@DF{G?iqEw?#P=~Pq!B&DKN7*5g4=z&EgXUEDS9L<Z>^M<?2Qmwrrn|P7lVULLtv#0s=vL&6?NPd40~~<vUznl4BPkjzwmC=S+Uj;DWrRJOFRl1xsKczWeYJlUP}PX|5#nH_YKvI1v?eV1EzCK6z;y&})1H0J7X&5Eq&#%Vj{+_nK13AKA&H?GiP->?sR@Elh?GNx$iDRInX^;P05RV%^XV>fC3QI&vri5?r4rfR@q)-`ZR(M>zSgelF9&ciT5|`wi0P?A=B(=;z=>IWt6h_lApQt*fr!n{gabwI@=QRE_unDNV+J9JB1~-_LHjFtxOx5BZNgJemGvm@u{N^QmW<D)V4pi18kRc%cr-<n=)<(Gt}zI0BB43lyD1D&!GClqYA+g;O-I~@kRtv8L}dO~fWOgztw>LZ;_Oz$+rbr8L|4?Acf}&DPZ~h<Q&p5d?x`Xv8hqAt4CT|@VPHunqDWX!jWL&;FaI%rtvccBeyU$)2LDs%sN!QU5C$1eRdM}16x)H3p>goyLQk=NHM-5~)pI`&EJm!T%D@#v1I^=>05cxt`QnkjLl|erPdH-V<s!jDR;$gKH=m$Bydc?|cXZ2x2nr2fE9{8zIdne2P>vuMKoFDN3J8$r(Z}7UkNGFh9D-K4x8s!!9z8b0xDJUGuoA2CLUgB`QI+ETF%WPoq@}T9;&|=^d`-WJpuyl8eP#YST@PY$$v%1fi|x1tEn;O@trVVEp-d^El34b(7-Pr!^E<^PZ+UT=T#)o0X~-%(QR~pPI}>V6EH^5qpF2P<5KD32Wk*Gw5h@~-ayz&}rn)22Zj~kviH~9=k%y(WZW{w82$s)P*Zx{2qih}0S}S-83@<<NvlRZ$9E&oi$uG~5Pk+DN01BtvpTVY9u_9)qlT$m>H8sb8{}rRF4miR&RfX`GIjRa)E15vY5~e1^t}^^Kb&|Giuw;|&9p`Ug?<LCQ%omDyEzI#*gDyPRHOz>mVePB5I<<@iBV5<xF)9tS$L)jE_{_?UAUF)>25l<;nl0F?2TGHxx!{yqvoyOEXwxC<h?S5GF)#MKh7RX*1f`n^@^dr>V!MKJbT*D&iyTL_%<TCK6c#?(pY8$OVFTLi3uxPkU@v0UI54>V@6j(AE-k4AN+lIlr`S6wx$}EuanNIv8rQi94y@dlh@==CoS`YSX+K3Y4>cUBO?9r_qT<2ID3hBc)jI@Q*=%|@jzMmXAiqj4KR1KgrodkGK-80piBd|te2KSBBpwxGJy!;~8dL=?{$H`Z8ec?AtWP2Y>IGGB{49dBg<Ap8Mfl>JQNJ=pAlNFQiaK~27B+))Y>=m`2#t)1B@R`N1#~U|co6bWgifdN4e|yz+joWai`=#eSDAxH1q8@l=P83K;r_`Ygs2NW*@VGh!$t<DHt|-YPbXEVItVEzc6P6Fb7rx-r@iwY&s=a8`+E2NQM*W92c!N4{krfq$^+xi@Hi5wIc;waPp}FRq`BH~zFNRlH>`ZhE?=c8BPB-xkNq5K{0Ta}2bR8+?=XKGz7>ZCMSP-E)5xb&lG4rer(;q)W;PVJ{gmAJCPO@m*s2;fG%~vzm%6sW>bS$7HPBmnij?Ho(_U~gq}T#Jgs>fxF;g+^Ny6WG%og-QFIx<>g*alyNtBZ_nHIb%BYOx`wWE33_zn$?fxu!fw#)Cd38p&rl@u8~Mua(GQs`p){TZY};VATWJrw#esg6{4Sb2O!8}P<wjNc|*J>l7A<u2Ghbdd-dM~pmk2N{#hhu-5;&P%c;x8xHHHx~hNKo}>31zmB3klzKtb5l{Ul-dp)@Nca?;^D6KQ{1I7CwBvT%#^dh()pOskqhPsgUMlFREQds$x$Y1ZudC+%Lw9Bj?gz3QzO`HA2K1R7ho2Zp!07S^n|T4v0)!~?O3?G){GtSv%#?*(~Q|?m$^wyuxX*0D0BC>E`s_H@^BaG%yR?$bC(NC;jZg)PgE|y*>ggNZfKe9TJhjP)7Wa?Nsuv1*uqe<e1xDNCkR)b3O02HTnxf#jAbdFw=(j{(V3%q@y{e2D|J;kxSCB-b!^2V%Kl=kyf=XYM|@0v*$GpGWsE!@D=u@spW6TmPAzVDC~9JE!xe&DtqMa7iGjze+Gs`sm8BYO%%Q1)7^?n}m0YAfV6BrA($=c{HG;&-)Xa_0Dq}G;Q#M!>pM10lnybWw=XuK7C@lp)x@>H-l2AQAbR2VFgs(G|*cD0OtHu53aAq01BuT0P1s3whx?YNau>p|27daSlh^qnKL(Z=5nIu&46{V_t?#Pwp(~A3nR0zf+-|pT4k{}2N=_h3zH`^Bprq^mT2byQ<gPBM-FD7G8C`jQ~V+_amUCb*clc~P7JtusiluK|A=}FKrW7{{I4cin%rRfibZBvK)_c}zv^LH-%I!}=yrXSYS<&87S%xL!K4vpCS(4Kg;c-mC(<wJp@T!=1=mWerR_<CsXg83o%fULuaYNJwf?Nn3WsK8}^*4!d?^dY{Cw*EN%S4{|ehS|q6o`xMD#Qd~SGT(gK^{g@lyE}GukY&%JzDOAvw$`S9y0-=i+_EtsM|=eHEDglHe9)Lo-x#-V2lJyoTe5FoPBa64GrLK7ECWhZhifIMojA|Ro1dcVn2jN#pW`VcfDe*Md*ZhluQ?GMVzqk|w*^yy4G18wR~#G-{z+r<oxQVLZel{kXy!tFV;EA3F!bI>q19Puyc4b;IqEdCIv_7fMK&Y&tW+D3NtJX-A#i-?q>-bK@dq7I8$zzPi2u~k5g*16ym6L87}M*{^_|rjAt-O4+3@ZgoNI<R;%NSd6J3s8<Zug-KaXfa3l<y$3yxv$h-6*=F&a3MmeGalV>p(nd`U2T*m}#@+peXwqL4`$29H~G)xJm62$0cZ#@Q#?ilRQjmp)(|Vq^Vc3)TNALTzOMZeLZcdQ0>@=%a#uv^1fimhaL~WMN9G6Zx0@Z=C`CTt^_MHu(ciNyTQ4%$#oRMR<-0j9g+6Q+_hS%a@_od*b2AWagXV0?*udxuD9Z%kf)u8p%liP0NA=TdE^eICPhg!+Y&C^YesFm=$)=crm=doanC~bWbi=afob~p35+B>8z)J_&PJn=6-+Q@(1hAw?W<vM~ftN&g~5oJ{!`jc+EFpIt4=xvkR{bbl3NbMV<EK6i0;^z6t;s<GY_iZt^W5_a1Q-%J2G=(K@)D_XWkMkMrm{-5O>Kpsg(gkd`@_i|#KxQrYepRTwN~Eg0(|$+rv|(!=Qht^_hVbj0WR#{3J$MZLYF#NtjHnGa&-Pv&&__gW2GQ^>alYjSvb7kptyl}NW`BT;1|*D^J0GLECnf!Y+<J{@E+sPkY1q38dUDchPh@YL>w)q_shK@>$xRop|1=8cN6Kc?|XbV~5hIMt|sC*)SQr)=Q{6LR4Csx-w^afNwa=-oy5R_WqZHi|*;_ZFG*%*nak^J5*8y;&@~9lf5W^=jxwdm3lWgzzeF1t}PsaV_n2)R-R+jUe(#V`>*SldK~}_f8_pA&%F;t;T(kGxP=$?e@B@vr9IBL(MeH{8~z^PTZYbwWGSk=7(_S<j#@%>ZX@<n4rN^sbYT{0#;~ohz8<Y<u<?`()M^-Y5e-1YOwx~aj)JJ7PA*cVr-?WRJ;VD2l84pEb^+2j(-3`p3t!L+(_@%E0cqyUn!cdH6=g(?y5cg5pBuvDb+edlG-JW!j_|<DOVFA>(^z?yi6>IL^Yaey{}#=l(&{Unma?x-2t!sJXWYK)bilb@hmdtF;*;DmZ67wrgkV1={3?2q}sXziOlXZoeR6A3VW5_e^!03&+X0na;^DRBNiG%^pITghJMb_5U%V<w$#6T=Rh+i3Cbh;^tBLLjG+zW{?5FlXtfNQ!8?{uF+(wiPJ>{{&5p<PJ7+rS%6d`2m+tXUt`^Wq6kJ{<XESo#Egngy#k;V_^C7P36A&P|({!UDBN0r}0cy9P9xu>}a&iN*@?fI>Awqwf+~7y4A*@tQ#EKn*S!hK>M5J3Uk%X+(7)7pTP+dF#0S5xZ0jmM|4Gar-J!{6u6|bxchJhC@o<wcR<8c9A+DuK}xp=|Qm%X|}fA9A(47Q7|u8o>nN%rp;*U8BaF=X>8PDHTtLVd)<#8#^4R(kR(NVJL1)yku-Ix;MHaB#pzMds|cqN<$_$QB(Ii^vd>5V=W86b5aVN{tGkR7=A)+0EL~k<mIbDk?7H7&zCYb*-@^Kh$k?6)@>5;tE%U4m2|Icxfn1G&D*QwDY))nrd^d!u!uE%ny=F7t6x~2$Km3Rp?8T!q7}eL=ti%lDKB$k|}6JHBioRss$BQ+X6UiqD7!jdKN<3ym^J0mraBBsq|MlH!h<qV+ci#0t!Ua9884;ssu;}fs@iN#-;!Sq%{cy<N;|Q9}DRLiV%;c?TVCz<6();0proM7J-pT(Z>a9mQ?@*Md7T-X(roh0V!0YxC|sALWBxPq9T%LS8)y&Noyh|5>!SIDQci9R5RhAa3q*;7oixmQ-Hz*C}LwWK*KK8HYvH1wHk<9x0*gYxCfVn4IF^*V5PH666gnYngg^I<lIXC%}u`&^>jH#Leee`LTVC3LNtH?(Eub<LHUtX=JltFC}^q%4@XmSmWG1ASZX4B)kK_3EV+}0(!iqeV6dt#K}mr>>0*lO9#^;fdUdK@FpZ(Q)3`*SFq%aP9S=CoK%-|;1Q_g=DHN&Oi`wT28GC$ZhRv_O$ex<Llvk@dN34@6{7q!eDlk86uRlI>riqH#uGmvKcH`xt!?LwfA*xf+#e@B61aUXHM!343ttOdTcePHFa2rj|i2#9sN!@1DR1zHtLr0`_DIs*>+_!Ft^57l0vr)C1X@diUQWVWxZ2er_$?9x1IWgX&DrJg&CpN13>F=XH+g;rY)4MWWZ45Be@91uHWreD)A3s@B;h(z*{~qOlwJ5h%mla#P!q247|9{LDYg|GT>Fg(2s+4@X^1FGh%G~s4RzP_v30|<!zbLcfy1%-180Ta(lVL2jh;!iL`ELcW@4%#82WE-8Y-w-8XT@dDYK)wQ2tEcl;Lz3h)TYtT6jSQ1V}%|qmCF?)hf7!GW?Lc^Bdau3x#1>u#Zm7=PD;jow<a6$;>fYZ3l^Cet3$+0tNof96{MM-Rpc}!9PLUD1A_wsjwQgzaa?POl0G~fbsR?}n9x4Xqa{cgwobLCq_y;+cD1B68kQ5uxXV>49yBhjto8SGp}L-nqze^iPBzmwe>(G2xU4a;!qAW~lkG3pRn%uWaf!J<D~^YCg26!@7%JMZ0j}vOJNXz>h84~DQNf%kTWS@<pcHhavS$M(;zKuM{MboVeXHnDwHf|1w{Iq6h}<ig_NVfCe|GkAGiRn)g^XOsU*gt^uiJgr_TBe?&um4;t}8$F6~8(0%J(=<PT!umvt90()KOuCf0l2F2wr|{U*_2&x9^K07s#HqKI8U=UCwqTF89jR>lt@h^UqX;Or1VdF`X$x2vt215Nq`)bWCN6IYl@SL+m;slexXT^mK=2-_<O&QJGhlHm`;?HLF!%{%bL3x^OAzA`xLpeVNb8&Gfyyl_@^kWV_nw?vC2c7Ap5EQ|2r+lU+Q@h|d-ud8KW(zUa&QoSB-PdFv`Upb54qpN<ag?RTcE+gEPlu1Zec1q%n#T~F&u#KncazP)thPgL6$Xk?lZkg;+{RyY90{W8rWg7w;kN*Pxw#&l&BX{U0w0gxwgfjquo;pguG@^MK<wM$p7UZ8#^;{PRL7ER+W#l=O%OO*#ry6~B5QKc%#b14~y4rTS(WW1w8Bus2~rn<a+ana2-*(zePh0A@sm==4>yYrG$*)gsa*Q-vYs!Xf$6SYyJxkS-$jzUJgp~3?j1oQ%iVc`0~!r>TjuaT|R(|km%ut?g4(yWprX_C{hKmd8VoVl@wP_mrGv*$dBhIU9;dcne?i5#=nMn?kk;dod&&%wlt7$g5kM)m#)0s!qM<^y#;kRvL4L|hSl0aySkBmhYSN^7}*kmMA_W@}F6f`M=-5Kg<$1!w{%LK7540*cm@cr*wG5Dg1B5V1IXJkUf5r6wqKj)%na>587qlX{mXiV~CxMlKg^g$(y{Nr=}?(q2`oYEa1JLOdiSrEUq)eMl1}6{12KgwnSHrW7c^N2eqiLM%e`%GTgkX1moKpt(WXSHXBZ@ZQ=+Ya6JW4kK|<W$Y6nwLhx|N{{0_4TR&tlkS05<wQp#m-VP1SsW;`WM(EDC^Kmp2<|4WnY0N;lc2v8Wk3?6Mhrkt+SNofG}>j|B`61)Y{NVexd0`KMo~Bv77A22cs3j)eWK?a%LLoi#LtCLx?B|W(jz??IS;d<vzinTnp^;xl)<)vK--|?EkKAF5tX|mIi*P>2ZPCINYBpI+-wzXKo|&;;AobL+t|o}Xk<uOMAr%uAi|`j%%w>>2B&ICErLvL>ata6bw!xinYfZ7>wI3&E~eg?&+q52`f7J|`O?f^eD`Pj=kH1vGnAUB6qc%9n*h)N<3Io$91=<d5`jb{s5v^<2b5w;k_t{F#rP~5kuf0z8EFhLK!E`u7?1%51OUn(2MNgdYVoeJ=>QxLfLjfs%Rw=Gv_bp=t$ZJP!b9jA=L5N|#;~Jf398y|RZqyXUDY-gV=ZdO+Cy@6lbCe|e%LEBAR!QHImWt@)|K0#l*vpWIzb*1O4JR2?r5Auz%2$8YAca<qb`Uj1DiX;l8lYU3piBM|C;?R1Qny4a{D~-|Am2ruh8oeJSk_W1Q9mpjQG|$A^z#;k}6;*9^?|0o<X+NuQ+Q0cnMR&_gO)<?-Fuoc-mdUZ}2g>ON{#vI7l68jt{uyP+#nHTHEH*7}^yu9+A!x9Ri!2nQH7%u}lbASyK0SgpvpnEar&!EyLmnj<n@GXw}Xgkcv8wp|ti-$K<HD`E<}XSH7tb5})Q?gfRTKem>imYOXq2+ym#<ehNXv5TiHYI}t`Muw4?KkC*@HqUE)bWNUf1XCr+VK$V~hgRihv0hP*&Q>}(CDRNujTWcXh6OnVP>~HP$V(EskP@55FJ<Zq*Xb9{O$<|^!g)*&>I;rH*S~&V~-|At5L7;}_XAY+Zn83)WLXIt<$R$Kd(5dnzkooT<PurXYdY94}y{;`8GZd=_sGq@-%JncItXy_X10pwi^cN8bWVL~9gf{CnF^&0F!i_lFr}f=r-TGeNtTqv=t1B8Gl%E{=)@-{~GU}W-rdO#K&U@Id8#(Amfw_#w;hdfeyAk^C9(dT$3AVT@k}reV&F@&Rn9O1&Qs{<E<)hU?Jx8L&XJpf+_8e?{#UL;u504`MAHg3PIl50Nm|{3V8wd5z1$Ss0*@lZzfCiCT1Q@Ql6`kJ{un>I5sy@V*3&ATFK{gaTw7DOc>IBstpM5>zjb8~*oblGzM@f{WPn|MtEDJMK2A8pLlP=?RJ`e?_NAC)RK*#t&?K7!-U$Fv?g&F}{(3v(5M9;@ny%63nVe6Zrp;Gu;p|o~c(M(B1)<A+f{DoSR(1q6#40`cW_AzcdjRuX4iy#9ATi$8Bw&Ut#RkS>fcME;I){<$*y+wdud@$)|(wjjO1#?r@Bir*yWUPob1}yd`Uwl+^`|isXxMDH#Qer|56sa4me~r1BK|Zvs!rXxw77M6t2$H*58*c71TA**yso!d{$KER1<evC9NM))yIXG4i1mGol?Mo4N7VG0NENPm&H$BjAF0WH|V-w3rYMbahE(qvU+_DyoJmg}<8%|YS)XaOnHfwnV-fSH}GShOrsa>6l28XzfRvCaN1Y8zaY@i~B5r-^qsXvktQf#_}Rx#k=dfug6i2;CEAI7$E*)N4i^Yngfd>|Og-$^-sRN{#W$(I^y^4@ZpVAt9gVG`aaioZW%bG$|Y^pVxL!dcipY*;Y@fGW|W;<LS33=59^%_}>0cjpv_#sdhdI1`DJ0lKY71G*V6J6<WkvE)^a2nwDJiYOq7gNj6QRa<|nMd5P+$`cUaK9)>of~_I7832ffXDI{%C!bzE%l24FbPJqaxElQVDGgS%Q&eIw@Yqz3s8@w~HJg?I#Me=rS~?F9JA8gYn&Vio%m?)#BUQ-~nqF^+_|Q&d#aEB6AR$Ytr_K3CjPX)xEp>IF$p->d>4*1HNMs2YzKj%y6UN7X;bL1C#UXMkN?%}7KU_EuoUs=~o3wjbzKmdeGH>=p$Wt(i3FcwXsZK2<Wgk$TMUVA^{zzhK8bhOFmOGLlo;I)|H08X3+W0i68p?Kr)|q_~euPNC1`NxhxvW|M&kWnsaJGw;=JDkY<RECeWwx*w?5|5e8}++82$bk}SSKGrFOOp&G*B|9j)y24Cp<uci_G_cf9H2n3`d?yWs&h!pLjH}%XcVn3oefrMJ^H2c^#XG8e)|ti364&LW~!UEKopU(=Epo^D!gxZ}D2|4o9`BTSbU5BW3{$qD{xL$_WPTnt`nl60#S`hAR9~Z)bhNf)~U{CdrO7&TYT9P1{7ZsuQ&hgAN!}gC=QUJ%E_1cuqV|k_f?BLJN2>NEGo<5dl~%!~vh(X>^P>c7)xeeCotrH?Yz&t<mVG;&0N6YsTX=I;>L`b#|F$@#41e%^r{|YmX8{Ff9;FP^}LDHdcJUz1c+ny4;_5N?mWx5m6kjag+yzn#*ZlCv)}iUznb}ZA0~<Vq)L0=zEC)JmInAN$U7b=hv8Db9m`wTEnasH-x9g&a6T6p6JO05E)h;s#{pau}X?8PaOHJ@}+1gwm5{1s_u0)dKA74p?zo*i5n5%mXkoBP?eTT6CNR3R!8aqw%q7x!^~$)IFjBUV~NB-Ts2b6{sP#cU3X+~W;c^1**)n~ku5{y6h^%i*x~C^gm6X53<E_n7YdOKE87^nSQM`RO5lbT%A}JFvU~p^2%R4XeFY%T5-YKW;h3<Ny#P07PnvPJHGSuu%*16dCQiGEgPDMHPkbEoILN$Z9M4&tD~LI+0pPR>7Bfz<K+6lz1iooM2@TD~qunV{u3*`TyGLu;V>GkO^h`51-bF@>0YcMMm5UeCwOJg7;y;vz-<$Nc0iMLci-LweqYIJSJi}6p$~e!m9|HJ%X`R!<?@?b4T$Kz_=0at_lPE{^ukA*D(<L<W<QS?+YUlQh+9tTt-Z-eRm3M3~hY(K*l9T7Tz#};fcj>^RGY&8;LK+GiYQcVz=eK@2?q@r=;hD%pPn&(^?RTgywOA(f4dXB)vfcp2T@Q0#O!?_VQDH|B?(yNBqN5+iNkYNoSdYgiJ&MiaAtO|0I|}-+W7<tUzcoV&q4|Kre(eSfnE1}$9|Y2PcWg0ot#a+#Z5AX~?U!64dMtO=f_aH>E1AfH5eUMw_&gG_8m)0OGe9l((5u)+bMBBxXUBu?puOo*CoXk8+?@?Sk-axMR`yV5V+;6MK}Pca#QX=o3nD?Fi}Ke(ey4|thmGBgmW9IjcqY#k51VK0J?Ks}q~HM|&tl&)jF^mw(9S^KtbEl)N0&>8T*F%&6#RAv&JA&5F29z8ay?Xq24dnN?Glx+Y8R=xR6#+k8Y>va8;QeF@-rN^T&q?~atZ8;xrSTB?68yci0?RUx%*R3Uu}(SOyo7q48Kc_t^tsw=fWAs^jrIA<#m$|GI%h*FD4+C<tI8g6qs~fS<TkO;Sy<v_#xTP#>X<enlxOHPPh*RX`9u${*#_P&8eGs0n1>5@*8dn!-&o!0HQ0tiN(O&7-{OP{Itpe#c&c-_m~nh=uo}Wk97&H%UMzWr*o_SF#Qk<Z@}2iBaTFmqOL$~#c@w1Hvn_q_{SJB?f#GNUAqFqfI@5zJO?}zxr*rGl5N69Z0)TG!uSM)G>&hnYU&@JqsjBUaoqf*{I<gYVPf6IAqhKQ#sv8P@nPvpRv{Q$Pbu&mF1Al#`;Y;Ums8SS>>GFoGFVY<OZDv#5TN;8D%S<hL(<;zS>Jx{ZP8gto<+W((K?E9`B%g4hMRj(r^97r?AWtYK*F@DvxOlUlUH9GP}*cw{XLAlQDA%shLUrO#hNJEP_kywDPDqK{=U_Wtj)OSffX*h1U`MWqtXxz_8COuXo#$e1UNN0btdd1HvLeAW<7J_Fz`n5pt_&_vQ6&d4%7%iW8v=u^r#MG8_~F2NRz(&b?aw;uADKbee$rBsp|gQ9Sq@<3Lk6~4g21;{Wr7GEGUEfUn6rr!${|YVs41LEtzbi3pi=sx3+WhM68$26<AmYU}B80%i?Dy-5YjS&8ZUSe~sxIkByV<=YYnzFqrh>8;*TptWxGGi+5lLkphR|ZtVip8Ck8Vi{$<FMc#^|BvB5YCuuSxM92X|eh~`hUh<4(osy%>%M)uqA>=k!WqlZUz)I`za2>88S?vFhe+~12<>-$fzo}p?_E6wt`$d=}<)rPU4E$8`d0HTN*r@S*IKQt2a>-X0vRnEA72yH)sevbDs&|aNX#>}27UjMEiU#--f*iv6U$iF;My{h5lIehrBXCKEWTM+3CY>mkh)0v6cao<l+ku>g4+9O9Kv<z_fiMpt0brS#lm6}tXP18cPxUCSD=FRUV>81bs|{#JB5gI1?$>S(bDcTa$;mMIn{tzACkisGj1i8erT<d9wS#L-Y{xdDCbp$0F5Y5x-6_vmx7>xur&K~xol$|6856rotzX!TfTtcu4Yn!3>ghaD_e4^;8qNgCuXi`<E9$|dufkJTap!5Kp0Ah$mvTh3oS@ASy_RG1^|sSO)^Tz4P@$-~em}1WY9IL+rb>%8uh=w3nh30C^o#vao_}iFZ&jUZG=8D8A>Chnt`%fO5I_2q<U_Fm6Q?S)>N@En>euSD*~#x(u4o(Iq)?8!qO$B-Ch)ES*E7kTYYEI)^c9<rKT{llm%t)1MdE$Ly5cXm9W!KMygE{gcU64DXuY;$k~XnI^wFyDVa9X9l>*9pSpTkChG)}gzlvJHX@Kys3{&WHQ^^eVk{4NMvT==vmn=B*$pQi`90{ryi4!ZaQ}dM%`y|)<um}Ksb`bvcAY}iJqEtHCY(Z9PyyLOs#Ft%mfIH}hULaxhPei{J8Gz_{B+!bhxM!@;PmIC+V%6R)px&~*p0IYM0VpU2fNu%h(eqV1=3_&8lk$}{ZFTA(ifEwQBOoI9=No@~Qg_VbKiS=EHc}K%C>D^>&xc&MI8QBFbX#~0#iYPVIzym0M8RG-$1|1#+nqwRoS-BMl>nX(36_uD3&S|ihFKu(3U~0`d1#%-TvT$6sh&bb(fz@$sjM)vJ?cVEskNB@(fEo94Lr=#Q(<cJ>7u_gA{A4=2dI(b`-kJOwd;~Q$MH>`RyZto;!OU9M-5TWZB&Or&=C=S;*Cj+5QL~rixiY2qtcQ!$u9cU9Wl$2e@~%+b5>~^x=uRzSJrVXl^C)j96rhF+8?pwuAKrrJm~OmMKZ_{#KWdz5-y1H9)_?EHs^*f&uVc>33XtTEb9-pJH)3~ROo-)1CK@eHH0n%Zm?>vnPqL8n-47PO2Rztx(UW9wrLP}gnc@}pu@>bp<7Vd5Fj(cazoGCNDvyea#2HQ2RdSbeebQ=3zL~(8pX~_Dh#jV21JH9G&+_7ITlYzvw&5e-2<ttU3qiLV%xl1s23~#?M4u()LF!%RsE*E>R6VeOH_79q~tCX0X#F(97J!K27u_osT`iO`uJ<+{AsaM&s%l|4~yBsXov^U?z%)31r9pQt_MTLLRlhDO#Pxjld4=-6so#%TWF=uW_Q_9mCU08E{i<II%B_*Wx!YO8OUZt-{ZwW)Qf0*?Y1r@I`>w7X(vsIHTF4szGiADL!B`nvViV^B3>CQUhtMRs34Ew?sFhF<hK_US56wZ-o^$Av2VV3#FYCefaGxSSD(3U!Vfo2sX_~0b%1?S8IVG1nZOeBCH=PbA8vpwfxkd7>8rRd{{h|>@}3uazr8>aes-Cx(6qnUqOtIrnN4?On_H3gS8H?s5a!E`vYY@gf3g-2_wr2*^z>bIaFEB~Xgc~h{ocd!T1sal8EotVU&%}uPDAY?AQgoQlgN)o;S**EM%YSzH=QUa$c+gJCodwYJ37-dc2hxwMbouC@1}cQ<a=v2ji?XK7152IrPuLWv9XdqlADE4&T@IkU?Botp5DwOSo4r$l31~PBVewO5_r!3D=j2U*0iqP@hW9cbkbW=3bD|01hg-d;xF3G&s*|bjx6YC22?g<Av{e?>w+eEt9VZhTx3ne#9vlpR%T8_*G0MTix!S5x{du53EyUUGOxFK;s$7YnMa(@@d_^6-JJaZ_l{#g(P|NAIqnm#dJX0T2fE^ayVfX!YzZ*dj)mkQI5*|2on!$~{UiC0fT8NbgeC(a%l}l|(D~(I$XO?BesA#qu0@ZrM1qV2$jCBhFg&cN2Tb~}oJrx)RlwcnI91HMERCuV)I0g$fxRVM<V;~Zog|Yjo!D41JAC2mb&2p~Fy12K!$=dS7hLC&i$l{zfARX<-E4!2%AI0mQA-O~&lEQo(UYPNU6UBMF!&nRR@;5qKdILQPb1Nnuy&NE@YLrgzO~vBl)aV|F}12ve?$Qx;HHT{ouQ_Igt?;t;Xx>dAP2QKs1$_qja}&{nlHZe>Jewjv<k?&R*-v+Mb%~OV}YbwEe_gE=SRnxU%pM^bY$XKsB=A+(!9G6!LG-jnG9Q~bwA)>0i4YT$l!pIBt~>(D+JemJH^I)Wem5n<y|L&`JtOE+2hQAJk}7$8qioPx^|(G1!C)=bw~{;|2|Ewxk8v*!n%q>J}M;2<JG=ztu9qgSv6{)N2;NWBIht=P3=4gZL^sW;``^Y_Xbs53w9gR0hUylVML&?noHZrp0nV?Z5x-#NKhAUAX(@&U#w*SM^ikrq=~i1V95Z%jP^jk)yB**U;g@mkk%KD3)+UsA2VF?PwPNAj@YAMgS=aVlWzvb;p&y@e9KBuvELfaGHs2k4ia{@sHf$$Nf;iWb@w^%M*xE>#!u&hUA^-t$Wc5`knDtzIpd1;q##eBEe{!l(d2alh$+|tN;I_@4KA>O=ln`@5HtRmrBVLxHZ;7SVhR?W$!Bc-Ig)YKr7X^M56LSActzl#2BNKBUsARe*u_tvuwS<xsUUAnLORMNI2^U4YSUkB*H3zP;PNA$gD@1@iLsAME`>toF@@fTmWfob6@+4KwXWY(9i>^xm3A9VO){3%VBh`M`U;h$&c{)0UaphuAPmt}`<|KfSA6m{jbAe9LP9n8$z!CuCW>Pn4C}ugc;@7iK`>Tg0K^OP;fj1eAtpUwuK}mXtZhR)k)q%5txx~4CYuTpIuC7mI>GBB(C=~h_W=cV1AwMA0243L&cw}q;sQv?TKO45RXw%-Nht-5x|7!%4_(4iWo$S`=r=S4z$bjoGM9+l^7G}n3V^W`A3VrsKD?HP0zhDb3}3v^j}Xy__1_4D6<Jc0DA1Eq>T437m#GXHyxDX}4{d=A7sDhe5&cly9sqeq-{GOlV6>s1XjyjtxwdxV{v&x}cvNDNNN``Q<Z;rcVGq2_do9g2WpoYmp(fOoZ#40>I0UGyHq)6LQQJX@|FSO}_UzvtV)%wNs5p5Jl#QVmZ<gh^Oo@wU?cVqUSIZ(0r$&43rltw9?sgNinfO*WOUpa?JS&$}pDq<tE1^!MI&5eyQ7acO%w%Tg89}yNlz@J_TU9jAa)ZjjFHeVO5@6p@`-LBMjG~Ig=ZhznwakT;(d*v^#Bc-yq2Pwa4EYFf94>HlW-zv(^tL>Qkjcl;Ag~DKh-jzlccswV-T7{h3lJy`ufkuBQo_VST6@kxmuiCKs@l74y%Z&QdK~TORX#cSU~HnLJ})A_>zyo~A+jh-Il~f^z7JT_hXq<?db)uK>kw#8$Axz4A<n2S6W~G4Ej5$CAcxOGDmjh?j9Xr%poIkWd373|HCExR7!|)VIT8Rwi)QgJhv;*$P^keFSx)4A$qd+$mY{8eGc$CNeqBw+=}9Aqgz+1W7EM~a&Tf-_G`w|Ygv7Mog>%>L2!{alx9=)rf4<vIcJbiHts!>XnOu{LZgNEB#Q0H<6y6BoN1a@((zPpwXIQ^Jf|uZcWHy%89<1~<_~g0B{=!=8TSH;|q~e{@r0S@HCV@kqfk>fUz)=}&)hR=W(Dy4LMT2h}RiX%BD9u}n6u<Q$Xt_-_#lvSGvLdwz7N(GO&>}0qj(-5X-xscth3rWSd$NG(p~C;1_`1H0CgxIIVYVPWJjM5QnO^1D;*Y0CNcB4VCXsd5_H9g_K+Y%ba~6<b)IO=fdys_URK*oX5;P)tx~O6tXH0$@l$Fl*!%i}rhx^sN6Vtaq^~lt#K|_gbQu{5+;|VV3txXg8m9&)VDU^KQ7XyQZoz)j61_20$90Xp~c{pQ4(pyL3H}{f-b%p9*bXCk|B8#faNdn}$8_^WM7lPLPmjGpCM4(KLNBi~MIyi9Ktaw}2`e6xj1$!5{l!jsoxz6!eMJ*IHW~-wGu+m7;$hejOSP)^&pPJUOSy36kfCsimEsaBN(ccoUH(StgOjT@@1^ea8*Q9x=Sa_W@QhI*k(|&Q6jwM#8v2^iAV62W_JaY0)5acWZ1jswJN7*ZBO#?}AOK@<)rN~{m6^kEQ6))<e|Allquu8)(C;EXG=b=4vAp$#hvT9p$VfE4&(GWBuEHagwCmKCQK03c#SsdJU4C-y*3Ac^z`2Do;iDcm2(ER3S0?Y%n^n$c+C5cG46GfjENUoXf1c}u9DLMRWgW5*vePA~Q&b0I~a!k<5e}NX(ri)8bnh~LJ3vH5>ZnBX+(^U?OO#m=SxIO_%kPB$`8_|<cnJvoVjhah0OnG*giqA7D$Tp_!JE)rz1x`G7h6!p&W8ZhIHhnV9JwNmdVBPOQ!sz1VjiuH-0t{h=G876&7AFNlc*tU3c0VtNIkvt0F4q}ncYam24azmb6K^%&3cZDN9UyKQ1X*#hQktqdo)pitCdt&T40A++z_Lsv1bc|p*fTpjmKfI-eyt2pTU|G3R~4R_NgqzrL@wBP2i2Xu_V_E5Ga3%D4JvuFXKq=qHooQ${vIG?^m@=N{R$eWEl<oa=z-tUOs#fVYgQTLI=&!$A1M?2K3g8|{hL53Mq{y)I#yqr7eEfL7)hj!ZV;tP*}JOwRqc))I9+$C2!`%^93?Va-|+5kqCxKz-Ba;T`MeGk!dh`>G?7Z)918x7T<Jzl7_ME09Pyx=$Psd4-Wne8&Ds$&&-K7~(nrplj!BWKZ0EjXF7$2l8t_UfFY|UEysRCmX233oDGO+a^vv#<F;BADR4h~9yNK{Ey${%fD~|eYXqu_AiVH=};B|PN0)G(qE6a<$mpM=&fZ(5U8z_W(Hl!q|^W#g2kKBQ<!j|qOGq~Qh`O~BlmP}FcB-NdDHJ7vQPRJDi+B1u@`<!bt4Td(RU>ObN#U0WT8CZzke9mdu2t#n(y`%UFJO#~6StCj!Bc|@g6CJ=_0v?3y8$a^Y8%Tp_xXPZ*vixc=j|_;BssP~N`J=lEvDtg3zZSFS=5`ba>s@xB*BCbvGmEhTOBLlWB*5xp1#YR~j@N%ihbfnyeUXHeh{&04R4YYmHdry-e2bIPux;IfT8i}%wqa#}?1*6%2sdg_#*lk2?Ff}O9gxAWCHQx0ve9kgRJVZqFDwOxf#slO`->2&>>I8u1tndwa(Rm6e7nTVIG@Ks(hMLil;u}4se-kSIFq7uLVd3bKQLVTtWR=erG`M-{e^ZN2Sc+;L~(Cgr0iFNNNZn4UkF;BYJkJq5tpoXTM;ePn*t807M}Y9YD0C_9TwA9q*-;3frR43flJ;dPT-K6HMbUBkTySKI+zI^IQqcg2s_7s1^4$v!Mo}IGcafbdO$I8r9K2)6X6!Hd@wz#bDkNl7>rWr-&eKZ3eDXr+ahe4+a41MiZ$z$G)*c?VvVkaLs7U|`FM>jfuZ(-)Ni6+&w${_MMUeG7T<Wp{|>0B97Ro9P<ABwvb!l1=rJehWIav2u^mvY9>8(7#35&<2lg8gteWS1A};L8&l}Yys>N>flgJL4)f<$Gq=%oy1e=U2v=+fi>hXt4lGNize8@u(1{|Xhi2Gvhc65dGkUV#dC?`ZaaAC?MnfWogD*yR~!VCib(v(eZoCpKbREAvz=2Wr<kZO7~R>+WMnbmzuQtf@mnh-mca^gS&@Jh4H?7jbUyO}CB&=!l;CLcU(w33`^EjvS{u(mVsvksLlxa3l&=V67TgKc0Emq^O~gASq)N0J@SW_ZCZ`cp_ebNVNlanC0RZB&-T&j13s|JT%8oQ~oYITj}8B^cO0bE(z{xg{`9%Bb@geJ4f}59~;E*nF7&Mp1*}K`<#0rlsiD(J20-YkNN}0}<OhOp8QHo$&8+HIw^fyWW7hMR-%V(7YK(^tr^!^mDyveYQo7fY8phCH!SDdAe&hj1b%V&|(^Ubx%_IbYKG9YWm|JgaNH(geg9aR@kO_K_gMwm=gW9>SzUDHCDN)12j?Y_KXSWri#q_K=)T}@i0b8rNm9l&}ZWxK~Gg>=8jmP1SBLd&<Y$V%^IjEuD-xs#A&meN0pS&-*ez92p(5vrjIIF>$)t8>Fr)2F`m`ob0Zel;}y?{cM=hR0OPt&_PMkPsU)*Uwn9_uB&EnnOL)U@rIT~>26;?8$y22}$C%P@S&;w7hqQF&Rf%Yd@rmGnEQ(gPlnWjuHfc#g2cyNdS1Q^$`$7rj$s)k`P+y?tluo;q1Y)!e1g2tpzs7UgdFD2I{$_aK$bpXod=i+l3$R3GYoo;CF}{dyZT54i2*wkf8x@1;g&6r}U#UZy>#Ve0p}4~`%5c=@>FQFj2`hNtOMge2Rq9Y0P-5yjrLbZIA*wDPATj;Y5Z(ge0oZASDl%iiwAb>tiR3~tYj3@Vkp}Hw#3A@R!lbJQ)<pX^dhH`A<6BHG?mH0`KJ9HzF`M3RvO4;6kBlZhG_Pc0C1D{RjJ+pEI7%|#RvSuoDPNgN6E>{=580GEP@zIZ1tl#P>ID1#?hh)@iT<7BDR_S$ju7SO0MF5txr~)4*ml+M{GQu+H#DJ3-(c5m0_Bvi`|#JLfHrzAh}JvDS8OUb=bTY8M#4W(>x%ZYdD-F?uD+dsw;+phc_)pO)4>o~XnXp@SRfblsIRWJUqr6!{Qq?OL>l0a3f6-5KaVN@&ikeUj)C(aN%lh*Md{GqPJBFM>eAoN<e)?pRBZE{+2FNEFY)8Q(nVORmIVnkw%49@VYLxv$Ou0Ejzv&Iw!}|Y6R~g6rGJl`S572Kg>Td==Q>ndD%X7OfxzcIYc@TT0?xY_COK%8QH7A%!9!L`O(A$JQv9|+yJd=k!2oW0q^Rtz8?8va9I3J#$B&EC6wU_naScD+Taa&R%OgDgta<{7g@ikn$87CT##>(7K^;UCW+Ge}JmIlfE*m6VuU^E@j~doDk%)r3==(i+x3|(BRF*LibJl6cMoeQFv!j%V_1%PHdg7Yr9HfodlYAQuh9@HiN4~r%9dI4doic$y<^YtHjj_w(mvE~obihWxG*;bd38{z|T`7@$n**YMGI(><dt{C%;3e6{kqP}R4abvoG~pmI8?~Pd5*a(Q^QkXNH;;VcWpyVcIcQ^#w@6r6_b=!Pu(M9#eyKtHXy6Ht1z03Eo~DgK#uEZg$LWa}E!#S_5}B<a*h5ASy=xvJz2DUf-aKLCdhv&QadYgl38e=tL#`d9FBHL5LNA1ZA6Ey$d6Eaqw^!GFg>geZ7OiLCPz9zHp|5IZd2a;Ws0PLUD9|{lq~bzOt6?pL!yXGUB#K;*wM;n?B;`=UmTKGgE&{808=1lcyUT1DV26C5%7gQaBtn=0ri&!lNRljp62|lZB9mZB$lC9fa=yrpCtEvB#7$Wl!uFsi64#D&S_<u5feke!*8PUoK<PMN!1ZeaMoaY@r+g6}t#r+As4%hjGEPnj)=!&f&gqy#llZUD(FCT?W5$FfI;T#$W@&lqxi!QX&wf@mjsXom#49G@7hX?if&#mv2@UN$vcMcsZi19nD!aM@dbV_eL%gRA9RK%Fg^e8In#9S5w}T+2MMlb@rnE>NI%+5O2Y>JU22@0i0-!67BQe5+z7{+bs-(yoaL^&p9v9eQD=dy@ThtCdcqS2QsU-Gqh)udrC6hAX`V97ltoTBn<7MI1X=N&B4$^qIP{qMzRcJF@PRZ4zd~pp46gT0R_>)$X(iYC|{5$HuW2S$v*QkUiBqs=poL>!Y9r3#dZ;;|oQ=sht%E!MkDgfG2K-bzDX%t4H678N0wv2$eZpSjZ<bU+=KypfK^vK)_0;smC)LV(YHu(RVMVRDZNcIJaHp_PQ<wSLDuM3b7>17Rs=9O@V609O??~I~q5`j4(aT))i$mh>AxrV&!i)%KDlx56Vf-{haVrxUQRR0C=L!_GeV6=!(0MnNii(BPEenc*ZJ}D6iK8z(Ytoh_?2~yrlDrW@}?HHa$5RV0uA&Gws8DB1rzPMCCAX+2y$l+u#cq%CWQI_mzGsYB5H4W()y=5-kRmJN8=fYepe#fwynFVkXDHY!Sm8De0_`x8h>H%8H<TuI(QThQv(um9lC_8S=MAn2@D<@DA6UT1GIEFYy;xqq}8a3X#HysT@5!HoKRz280_I6V5)INLDM(57LnxF^tNyu(9ZQK-;>C|!);LunhryR8TNp$^$w)OzGRSqRbYY-*;p)9mZW{n`4ggS)Qf($k(INfp}oGbLVun4-M*n(*jlg1un+nViXOvzminNfW52jVvT@RKRTeA`d(>>aSKYbA#$&lXG$Z6MK)4y5{G(10Yy$ikfiNXCF(e6l!wbyt=a=)o;co-~@9544bNY)8dfUWGtq1Fgd8O2=1TDy*xFd?MQ(!zlwQv`z(hqB8kyGl4xz2U0g@-jB@v=EZ%Vp=hI$<ywO80fG<8PXunH87S4Afiu@WM#ZfQEfXU?62aJq07P>-4;^SRaHUrvujh6xR!34->!a0#SC9Ix9v#^`r6mPes2Yicba85>Z2Hcl(g{0}=y4SzdPcl*Gi$^v7|IFilWkvyD4PcJoxnsp4@*TBao_m$3!%D#qvD*;pXC3BrQzJT=(XC0x;b7qZOwl`1p%)<9((${zcY5}_LoS{QPDzvH#r*R1w1#N9+Sf4zw*LkCjc!$|4`AJrfTyjk28mir@&RVWtoaZucx9k`0DjcoeQn`cRl22%_sTLD}f36+W}X+&>|rQ9WqaMdDkij0L9Lt5QD-b(i(6ioX6DvaT5Mzf#-w#M0K}C-2!scpYAPi6~jnx0b-^c9m97#Yg3EwK^1U)247Vp&JN{3bGirhdzS139-iMdwUXA%Xdm`kz|O!B8(kFUSWq4Qw?kTx_dZ(S{FM4;eVSxJ!2I1p?k|{}`+9btii`=7pZ5%isN0ic8FBa)NY)2`>^2-;e=Xcnxy8Q_3KWlaT9T&xK|jwd=#|S%_7O|`q{*VzrzA`LG3_;kEv-BG6+}Z_j_$0@XNMMELkQ6Vx9==duj;B?2Klm|J2k#pP<wnoos{U^zo3R>2!}&(2-l+#xaUTh7<wKuLbp8(BJ5V>$q5NF$xnLO#rBff*@YqO|IzmY=Fz;ZuqXAJo}CJypNI=XiTC~Z3VN!*$el9g6jYmqukV!3V^i3&gBlSje%ng7&9FNkDK|TO=BPb~LMmZlDLZbWR3vzQU+IV5vbkQd+DPUrY=+G#Vv*~-aEIV0Gg5DqCAj|;@a+`+h92Kdp~=0M>10}X5fQ&A*CsX}G*m5M58CBY=jTyOjxpn13TiO3mzb%yG`G-wRvWhQ!eKIGDhh3D5P+K+fpzhe1;s-vDzK#=tZ_nPR$CzwQr11{`&SsFdR$`)GL2q4gx(+DfN+Rle+ejbPOyFo_GT8M-KXnhUrbZ}S`V3;nh_p)oOw`O2COW`Rs*CBkPb`C6WK|g8mBoo?me^-@51-(W=fk!o`zC))oxGS9;CPszO(m*Wg?<$mA&~_hnih{UNy0rH2*jN>`cn}t5n0l2{RSI^>H+C@5~Mx%tR6i(Bv{e_|8n4qPPd0Q2PRQgA9y@jm)+Qg_6NeTj-DSL$7w4)hoJ4CxmfaEhi@^-)v7_-`?vCRk}(NJ|DZ`%gO*MR|IS6WjA39Arm_|NjKKKC#E=%FX!oul}BiJuTB^jLm-j7m1nw$@TAqJf!NyEu$B}quNQ>*{4bj&1$~h6pnilAKtV}DWXKiruT66n73Qu93xdN2jsG<;(!d@;@?e9yVCnvwC05YTi~gLnC{O@VD@y=Xk375X#c+t%M1j4)4k)<qLA$2W_jNb0;a@yg%iC88&ozfUrY6}WM9DmsNKAlSb_NZFhgt<L3%I&d#kG#V7|dvGn$ob8xU{#palVmK*Rc=lwsweNrCJtB`iNc`!{(C;pID4AtyVfA#b!nE=tg)t=B*}=K`pTAEO@soEC_?ZB!8zgA$0v?L3oUXkUUb9G-7m@0AcE*oaTTl)|zC{P6T3^zKGv^iOcWjL9*RnDAht?hObc~>4zo=fRXXfA!bKco}R~~<ZPI7R4qOy&&3xFb~5v^2z3rKm{Tohg3dxh7em3~r<)3ppeYz{WWQfGSli|@uCDcWw&=<XSx}hDJmOx#8<Gsq;Ov=!7Uo$W(FXc+1EpZ<0__?<arhrmr@QD<W0|e*W9U!Ji5;r{20Dqr*1KV|rqXE~J@YR6xYy|w2`qmDe^TJc!Toj)5C4y0lhCytbWH9AGe|$8EgCa00IgR|3$LSQi$h@G#`I4hPRoW$sK!2uenmVot1(Uc8`GVFRq^3}r$e*#2!H~6S?PnJG~boVBfEB-4p{Tv6YZK6gEnW!`G6X{5ln03H)zP5s5OwFtOowD=n{3){Jo>jg*krz=W@ie(@$xhRK}AOJ~cW8OzU&5HW`5=lfQ-`qG`eBS5!FgXHMJ9%f^~X30vyMC(AJ5Nle5D-G$i`Z8x-Vg%v8lcq6AK6n|I57h3=NJ8dWVbW$2SbDi+{P{o5uN4qaber2~`0e?$0b*FjzlSEZQ4gK3ar`YSd-}IaknNh-AHBls2qYe4h1E)|=%YY^-7rs^|&8pqj-|Os0_9`P}DnOU-7adCu8aTL3dHyex|M`hgC;M2~laRv5uX`BEY#ucLO>ZsqZ<bQ!AZKmgyYqUyHZp~ZxP*3k<4QR0j7eD!<Q_R@rsZwq->jxAc4;nBgsrOQNu;MX%RF2eHP@<-5b2RM>oqVE7n)6T&dZwM`{I<LC*?JCj{tpYouQ#yDwEV2sdHqZ?1-;P1TMP(;Lhj$Gh+bpErB$bewjjH>1gr|XNm?_@`NS<=Vrk>^OD4x)%P^VOs~paf`n;29N0|pE`kM##W1mFqmB^n?|IfjeM9S{s}(@O383;xVU72KSq2#E1e1XssORTLQC@2tR{gRjH9}o;KuZenMm^-q3N`pSPG13$yWY{{MK1k$Ce7I9dD>&EHq*?f1cYMfB~lRPJRpe4OR@-z5%war&cfzb%IW>o70#k3Ifc1p*}|J}<s}Cl+@zH#WW~kItLF;0(qqE3Q7qUb`vadi)hOpHN^4K(%%O6G+6d|jvj_&tf~iihcfj3aep2P`NL{2Iw}kAyUPd07Fi5<Bgk~OtaC~+;R=dhHK(D6Xmb?z#fUEjP^rvT_>t*3^WmuAl5U7CG#xFOknd*z%IVecm!1h!LSMNs6%Lec*n+c0I0}`;RYqF}Q?h38|iq*e{aCIFRSgO*LM!i{qRaL)EtsD;=IeH!`X0To*K_o?V2%_#dz;uAC>7$Yd$Nspv%}^Cq0=fN!WR!hQYXZe3kx~dzM41u==wPA=rz&KkIwTng=&cJ$=uCtHyi9r{Sx)1&)HxOZkVVjAH+q>)?Dt4EQAbYD=~oc%r~LHjc4{}eQ&Tq1DELV6GG@ZUwpyS;zgEC#R#YIZ*$P`?_Y&v4*3!}FnFtuNf$npFkWmT=V;lRBz%xN*`@a*xwkB`^Sk#H+p;Ar>11}7)D`w!GB?|)%fSW46-(5rxYHfoL=GENhVVBdlnkW}HOPQj*NC1yuGtHL<I8kd7=<?xB!>?B#rvORD^Tfgmsy{zeBK1WQg!UYCh*1!lo$4nIezR)95$Hqrw^z|z+kt*WS_US_Bd?0oWN-?<ASfTVS;ldi1Ki<W);bS-Km`Z6A9nb5gNEh3EHM^+&010ZX+?MJ9!G)=c@PdbB;Ul3ieB5t<f_D>8D<A5Z9hAR55E~U;#l1A3VFSZ9(Tnis8hV>sSHdetmA_P0@Wb?q3?TEkC<paW~NnS*{V1kdVp&Rt_rFk;B7dT)!}~7bzP)8QO7epQfRX*^RKo|F<iJ;L3wh;Y5t@C-}DGY)1Xdg0j!~Q9T~(3z)8v=|M;Xdqf!m5X12n?sC}(&p!L=cfLgG;1Pk*RzdMzf1wl-VX(Qb!_4JrPOcq>~H6Z0Kp&xj~<;m6|_asZI{%jM{s<*{8Y5d!1@%wSKTdOS$8vxw9%q&83L%{OJ`enF%K-~2BhT-UVrHd|58@Q?Wa5okV1WjM5#r)?CKQ{m10O+y6-UQ>fG4TnTN$O0cfg3ZSA{MxD9BvqCx_9UyAcRcW3A`Mpavz${uS4EF?|a@yV^w!$5oGdYUW)px$-JF{N@S`6r>#wA%&q{g4S~hU0SQ6wSE<o&53rC#45Mp*6}3RRUC~C}gh|YN1?Zm2ZR|xURpE6RJlusv!6^p>=i=9b0CSg_l#zj!a`zY64K0WXt+TsRB3TNU@ov(z|D2B>jttp)`M<-U@PQY=3Fp60HDW(2s2_>FGro@zl5;N*2{TO32^0=8<^VSz{QGpkSLJMOufZ0`wvUYe*@5~x?;;3XG(s-jt~PZ}A$E|?{zJBl6gKZ<H=->oML>Z=Pg&=7ldAvxpJ>!IaAu7>7vEC8=tp!pt4Oti^7$XkseEj=<iXNNgO>eIP&to1rb>XJmDYxXtC7Yf$zc`g&6T40KFleZK?bvZwc}tyjsdKQjue@MSTdSJm#D;cz^XQm{ZVU}!sS*qQK*{z4<u!U4eG<a0F498I|}o?YWK3Euv>bN&-f%A4%$1=@|n*FMb&kqVtACciZq71PqlS<Q5xm%=bS(^AD9SgO8|6oamp1X`_ni}-d93C(DW13lb@HlfgC`!Y*=dA$IlEF5lR7Rv^1I5jl;#$5BZM!7gukJy;<6#DBHSet|3_vR|FVo`~oU$4B46?iK&_)Ru|uJG_FL11?}Oq#aQIU0&3szCqXc2Ms2{rz(BPRBglf-)WH^RMeHqFb7dMDv1w@N&ns<+7$29mQXP9$5$!*&UzOe6y)*JRB}w76VId5ZfKmc|0(b&q0?sRS4!RJf7aj}^ANBh4$-na}rJtS<qmmj_aN}5VIxE`X+>S$qD0<S1*iK11RvD@iPWoc>ey<SDYGK1CE0ka1bs6T6zv=ORcDF{y)jF-4@Zldq3FCte3?g<oE{Vh8OvwV{d(Tcd9sK~SbZ`hIKl!)L5$#7BYjpI}X)R?or9S#_;gBA|QEQ#hu>e0Qft071Fu($aSf|8Rno?~h8pD-Dg}Dt50&_56SX2@~t^!8FmGH?>3@$DUqe2Erg$e5-Goisa2)M2~Cw5j!kuE6{NrBPh<jE>2j1@^;ew1}Wi9|wa2N<QTbyjMn+DQbxMLcmuP0<bBqUu&$VJ;ICkT`VFXm(*PZK*8FnxFuN2cuIliWAY?uOB-kM>j=l8n{3pm*(n5-T;ORR)!rBNbIefJ93(a2)h&ywkVQ*LOZQ9wHg~oXrZH)#btzJd^xFg2wh`4BS=%<K^T7JVXW0&^v1sW-ed$-lRq*dHJ`O@FT7oT7O_Z7AVrZT3Nh2T&NCWj@6B@A)leCh(>P7ln3vjRiZOdD%5sqz(o-2Xav~~v5CTzkESNVcNTYuk<q|a3MFH=R?Yjn=nx61c_Y<{F#wa88$vm7eJidLHGK-HTegjPuc4e`?WuO|m<d2=fkh%#$|DZOYgC-c^lp#jzswvK?vXF?5LI>xwu*Qs?;#%>a>BHs(T?&H*n~=!J2w5+OqBZ>9j{-%ZF+3QT47(T^3ez|q_%mkOd+?+6>ZS<c{UVIjexh!b(OP>T&xpu~JOf0AsA?JdWpEt{jYh*h((0tUhi*=H^;=3SBc(Mupz&Nxn_BARb1+a=m$AL|z4tM7D369}okvCn1RJ^fd|ZfU&Ph7<IR3+__zaqjc%<7Z#6x)+M`t;Cs23+tYyPSG`7ScCTQ^mB>5xfMK6RWP_+aY6evkpj$!Zqo>Yt8H%_Y~VfazSY?8<v*tPCpHhLb!T3ydX6DQ*111%3Kd0yY|eab5C665KI1o~SpQ&E~lVVskuXC?tC$mxZS-Of<8~V)l?m2owR~Kp^P?q#<!-Ng52lX6Ng+1J~t7XivpR-6SDvRAc(y?Nku>@3P)!eFIXgNfzG-SAF@vvB-BSX>%XHlhIXhMY9EA1P1GPy4f{J_wFNg8EyuDAgZ+oF>#+dhj^|lT~SEJ>fU8X@SQimJHHMN3}B~`t5LBA3F&(M-nM5)_m=fRNP&&JvC(&8=5Ra*ew$y4W1~}>ej|L@D;8bg+=mI3gmc-7RSoz8X^^;50-SD*esV?<EC%pfVYr(D<z5ukqUN$6q+R>-H8VFg-=truR;#6It3m|}9t#%5wP<Pq)*Rf1uc@!;t(+I4t#d@2E<*eNMC;V3=iRNno~Y}=SnVgOwNss;J^^<BI<tvc+Tw6dVsk(3HZAeQ_<41Z7pbmv>FQG2vb^a<_rsRQahtobIAh%1-Rn{z?{-8{s5#Ml(&tJRZ~lZl(y1ycI1|qy7fe_8RqdBcWTAk|!No7Hx_;@`*Q<V2$Q^@ecTV3Y@g%NG??Fg<cf(a+o9SWPCfcx2<mga4C<CzSdL}|0x*At=S%WItxUP~frCYDkt8^bRi3Q$QUB^6|jHH2litmQ2?zKo<kS`;3)bsh#Iq*e4Kf3&f-~nyrv&)rkP8cJk{!cB%LZ?!?bTU%+s+0{O^yqAzFTXw|E1k|={(swt&q?}JPS_2<rJLCCzySgRux*SIkIu%X?cSlo`Te5gNu!*xzrO!;&(=C|&#Qat<MF{Yw$DXEDkEXL@P%oMD$}n@^C2G7NAFDLl*Ed|+76UQQE^R(@Wy2KIifzEmKkf$F~dxu-!n<N%Jpem$dXRD5ykIDBG`oboZ>u>Fi4D4jLuRS_OaRX>|LdMWaM-fsV_I1a9J{-tV!t(v5z?f(s#04c8XnnH(o^2?^_h{;5*T-r>A?5v*s6JfLWv?s7Sh;dhO|0^lj-zm?I)6>cJH2M_&(w`a~uy9f`g)NJ#n-%1PY>anAsU8w1YCZ-tKXYkJsH<Gs66_x-l%9-NU8F$S#Pbz)XE9Z#zkiOZnkS{&6Kv#?S03fq2LNFMFzppjJ*p$Gy{P{9OUfdhaBKoY=OiX~=&nW@$qv)J$QaWB=SRQ@9p2oBxRg#2HLwG3xOxEGP`9f|;HbSlcd(S>sRYTSp_k={$1sE&osyAdWncLRdNN2)1gz+|F#Ku6q{Pj5Wc^;|ahZW<^9#C0Np&80V0XQBp)yOFq7TdqOkGJj)ivUjZ+|7Q5XFFr)N2!lSU4prTE80W_5yg``4r9cdFU03}0?LvLt^4EHu(aMML{bTg`V7$<|JCX6vdg4~WD6=tx!28o%5N_|;NQN7Lr==|3DEwF}eEUs$bg%Dbq$-t@{es-@21vdLVaq4q+gK-!?=Zf<j}Pz7V0R<qS$9arr0z~(7ss4SU;Pt=$XV-?U!(LF=~aLO!b7Lxx?pJ>tjPe;wG&H;6^|Cyd!y!0#03bGi&5fpQ*#)s(!BG^B;ZC=H~m6nstfA?0wg$i;GiO*NFE%-gGfT1;_%=g<+JkA7Z48^N(}3JGXmjm12@7CVVkZ_{9dJSBX$G0904>t{&{^9_N&hmkU&NYVx^?WyO4;N-PF}+_-go_2n33~%h>AhyU&3hUn1usT<N~1n5amPVC9QDgg+yme?^|Y)!j44seQ#-R2{-^GH7rquIQw`Drczb{&<IEs8gNp+=_+zHcypR_gxOUlX(%=DP^b|tV<`kN-CK`p#;8L$B7e%ifnfO6goJgrQ9yt;{#m>N%-8+N8x<x|Kit6K{|9l#cC_s1$_8mgY&}Od~jC!@}0F3(*KvxI{Vl7vE_`E3Wf4NIkNwQlKt$Y%37gOR>?~yw909zlmGmaTIF;Yc_ML$&K<_e&v$qHL-4=_^GPZQ7$9*VIUY{1A?4P#M_8xZOtwuJoutl`N+@(f-ATQfYK$JeFCGwXHmpf$C(xh1Xq|=M-&Hzw(A_1H`lRmN`A7Fwld!%!NUPV$r~hNcendCf<Nto(&v)^ieLJaq%a;xgvz;<@k>NM_RZ1+im_*MC9j(bB1GX58)m@}i-d#VfZ~AlYcD47-@0>p5grH>BDknwaG}1|o^5Mldr=3t@t&yBOSf5BHuxf;CWm0UdOf)X$S?jla7pJ3<c63**L}DiuTW4iL3ZtAhb6J?MaJ5w_ZrxF(b#!z%{X4d&JD-85<o6gln*k934TCTM92_VTi6jz%I8C!C()R>HNt22X#Kbr~AW<PD1PLX`7(he-24G}>0RjLg_*}=rT+VpZMTo!*(M9vdDq>dQm|4aHnar!reniI;veCF{6tQkq^B3CKRi7*?1gY->JD7l{X_LcL^=TX_$=6l}p-DP9`V0?%o-TUig<tQikR<Oo_P~C$DJXU=wsqc6gcrA`l#_A3`%2*$*Fo~FDqi6&jzIawl&r3+2eCpUUhZiDi;Y#RheEUCBgQqK<CywZy1x$Ct>#2cofu$yFJMHZw>tVBZ`SAz|C}|5FJPVbL!4UpOe-V+*qRCIW9?KNcI~aGx_FhDkXHB!ZuD@q_(jIr?+Ls+VU=5M{XroH9|TckuypZeEM4(|(xJfp8a#O+G?TEodf|?I${uQg@PcZHYBcr<nSVN%u_C2!ADVn05_9rIQBVImFi;TZ*AioyItGxUTCW{y7%Wr)#fa3<?uCF7rpZVvg)eh12LsLDz1fZ^hVHp~VBZ)VJf$GM(^;>MQSG`6vt*iV6~lSz5e6d2a5X-1nRCesIu*B%32ZRQfoZ_{0&K|fGwJJ+aY4@rX*8Dj;DA_t=0?F2a{iGju8x?5uh@<79+k#@Gw92KiS_E`*W+;%e-!Rwjw_~;uljosr;Yn|eiuZ{D}ekyvDVPcE5qtw5$*T!B&$+o*H=utOrsfJ1DXsr?M;FkY_m`Tc(#KMz~z_((j%>e!@Bdq4=t;EG8i@+fQNqX-g)?wiiv{&i%v{$Xvj08XdRGISG+(XV8cdO?CKUAXq~iCXDF%ccIL#A#G>SiS=`JXO1U<~W2zPjqmKYOg%rulSumt#_e*6oBih;^uI4>3rjE5z%%&HT2TxS-d=>C*hGGe7>YD)v$t8_O^I8{SUUy1+_;_@>D=9!tU*x}x&}-&sO@%%5<*!Es>_+fWg{6^W7}azYQ!aNP^$d^soj-Hn1Fa2|YC#wHxZ|}1(8%Rjdv8_vIuYn2=kt+EzJUx#&*I!HE#sxp(H;;XJ@;Yf!{2AJG#!HU#EJL_K*65+r|ICW_usr;XqVli<E{LpaF0S|2d7`q8MBeeq6kT!&WS+^d3AI$@Cbn;Ed+2=V{IN+dwt!7rhfwq6U?qXC2o2L(MtJVgf4a1ep&4!%c2Rozyr7vQaL22sRMZNOfY{MmeKq={rd3~hzzaE7+cZV<17e%js7UACA;U;Vg`+^jzY7Drynua(9ZxJy7Lo8AVU4S372+boQDfL!PWxsM_}S4Qj&K3FU82+8#_NH7)%*{F_%~8v9{-9&?brjXfQTZkZ$q-RQo~|J51*9UDf})dT%!umn9Khi9KroV+{L7aD-(dG$buDy0Sm-yqm7|Eiii+sF0L84Ad7%o?|P?RZzHm9C8lO^`g1V#s!hl60`&Xlm-$Hr6|?Cbv_RsIcxD@Ao{=$an)QYZMA)VMT#MAhcto7f~bMh=|72`whX8O?VxxQp6acDGE0YC%)=xG)Kv8ICd-qG{n9&h7iaxbL~xkoB`pu2x&HO@vD?5wV9VS6^O7F$Tf(mQ?sOJ4I6-9q^4Ms%*33>XTotcD96h%|y^w3&Ta~WG!<yNtm&FgLCGSm&%NQX*x5FX8GEXb3-h!Yz0A<{(2(U{|zODc!G`uo^mxchJLI$CUMVr`>r-l15*v|uGYFS0!b~jflw#EU|%vX$`_LUJin=;*Cs>cRfsci<FVx>)L!@RsilX`t-Ea*4Su|S&`rF1HScFJ9XJvsI4407#HLDyDD*I_Qxbc9{o&xxo?)fvGNmA2p(a;n4*?-rlS%yM$x$7i1@E+JO0$_!#Ga6M(XTYt!yI@)Oei^wnFY#MuFGjwv8*{bw()lr4?6TP9|g}dFZ*eu?X$kFfA@?g<weSvw${vVRN?qViTG=~IiHJH{+sE1}x!=+d<6L_#7gNh5L<tgfojpC4iQ0{gj&WXk(3jqa-?etyIO-Ld@XI}##RxVZ<w=53Cjc;edlIk|{1Vl%s<ph2NoVhplcY!fw_Du%m5w7+E3cICIZ@KP`YO)*80MATu%||(1p2Hi-zeB`My$Uj}Af?@>aAiwu4VQB-#xIAHDgB2yD?Ivgf;K}Rl>*<50XX7TwSiw*noVDb7PK5_Jrac<*D`pZV-@L@&ff6mt?vm#(+sQRK#0jqw3U@^326?!OC8t#yF}1Adjbp@FpQK!0S8iqvSl%6IX?{PCHG!gK1*R`X2*-}nUP-HOtscJnURJY9FBi<60Iz}EmlB1@8GS(;n`YikWPpb+9vanW~p^0{D&>OBsK&e!L1Zu1=#Ldhev}q-Ka^8+|FQ2dnRa-PFkDT2$cE|ucxiti5Wc#As_iuMvD^=_^)CE29a9aK5|ZK@j_j9sEoF4lt7t)MJ-LzbFZ{tW21@1WDxVJhld11Rb}=K<uv%Q8SR|vy#Vfi)j8cfD3z^A&OKW}oYWePFpk&}r+=@Hxbk6(_yq)X&(j0qu_;JYT1|!X5D%evVVzqo>@xIe4rgxuVTQ0?_T;3Ab5h8rl_70f{deqHFAzza1+iej>=V!h+%BZ^stcHOi}7A~Osf^hhu-}7Ec_UBf<nh@$u`xjsr;95<?(p#{1p0vxk@{klHsV%+!nmXI*+i~sYhdd!u9<-!}N_K`fvGt^!I&%3HrSiLDY%9F<{Ya0w`sU0JU=hE_!l0j!DCQkNZeL<Yfs-nl2WtWd*9AY@0#hU>#Cdh*Hte+7QAO2$g@L>-o{j((%{_?yh{a*dnRu#f~d3Nb2qta6k!_@3}&)k}K)-v>X#_Gv~h0bx#4nzS&NOr`C!pE_GA}TQs^&H;e=_=T>`e;?79EAf|W^98hQms@6`2_9H}MvRz}ri~o>TsV*^;-J%F-|Ivk{2A6e4YmZZrVAZ@xh4keqof398sh;IL=xMJ7dmo&xp!vDy*~DFS5I%P%oLXL3BYn&BGq7~mGR_aBa`A40>jVWoF~&(ol$|cS6b=}HkndL##zru0P8M55dj+vRPeGzxjxC*@>u;)A0dXZ$L33}ewtc+9Knhml{^LZEHi{-~9?mj~bmVs7H-~<nVK*@6bPmnU?%gg`pWC->9K`t6T&J&gT@bWCRky=ZDj0?9(M|u<C-ZaVb@$uk;dFQxIG3ow;ab^7wl^aff_CgI$_Y5J?qqoJ1h(=GDwE?BsT|-jj!yy8PKJoIfUZ$6f>JTz6}$uxD7+KZR*ktm&wfcRrj?4q!uM4d(8Qb5zlaHkD0Zu&?ziaMXh1HGn($E&?StiK(tNcn>c`docb$&CPE1Uu2x1!7+`!n!ek%~pU$VJuZ(uO6^#m76sn}y~WNC#pC8X?T2Rrqjv?VnvG1Wj}^u*yC918x6$M?ScqL-mn^7C;M?lP`A-x6K%dbOOh02<O(8y<8OIy81H=h=}$a%Meqyr*p-s7)XuRjbflMG+<U)({2GYMWj}$`71$AiN|DFNe{%)T44e@bq>{(tyZ?+>#Ta@%re^md(Hu(~KJ0O+w=U`5%@~K-WT;5SqwLG=+)RZ?7iS_Im+dXxj?#QNl)>VBd_w@Cf(tj%)S+NbI2G>6M->dl;L6wo5#lKye2;odUg;jbaL`G$q!{2Dg0B=vT)hL>c@Yu8zkelHOXcRXdF<JO74`jfUB3+UTbCNV8*!Bf`XG)%vNu*v>9iLojRH;Nk=qZsbYvO18bMM>_tK>}e3#m?EHwdaNayjb!CW%qC!NB&)?pddDl*yf@N2q2QW9!tY*F`qK*Tqp(bS3>GsNFyQg{I>GH*;S?%Ja7*rK&Djn7W~^x5pZud9IWR8~8F`L*2>Z!{%Z0Rf3|8AsUY4z`=lvNvKy`@>FrwAQ{4L&gd+e`V1Qa2aH6SF}=NwixB^j^854bqxS@i_UzcL8rUX%ZWlqG`_`rnF5Bpk{gxXtUL3sHj?o#k&79@pdImph0%hiX<t7}VZpgsyN$pduD>a}P{~xC05EM);GSCwGJj8}vlP@|Et$PN6Q^nS@nZHJy^1i#%E$7ZOlp`r1LRXfv<`fS|>*a2T3)IE`|Z16DO%Of##9>vkhQ(O19Pw{dHP=2h4q_<F{j?P^qv%5T)q!@h0-EE9ghHX}~o*HkNR{iF%!Chf701omxrpuiRP$Oh0Y3@9Q%YFLzZ`<}VQwu$Oh{w;J&cInI}@rQ{j@(3z9D(0q3;*j@<Z))Wtq7^dBmjhXk1X@J<Dd>|4zGC1;mMSwQk;R{50RYWhN=#|BQ+DxI$sf4Z=960P_yzWtL5P2Zv;RoHR=Ge4AdK}hI|yTZq37ciu^g_|kUlfnj&?{VFs=nCo2s|m-!|kG5U1e$jbp}EtBQFI0WY&<;wnD?oam7_k)ZaA|EdZA@y!6=JSz2y5LECgcd>4G2VjKdpcX#Vt>6$56p*)PM~pFB^$kVUh0XyReie%4kzX9K_KT2NBj_ND1y5uumoOfIrtTGZPm`Y_K`$qmOkF6VhZVj17M-t-W<*|lHf4g3%BD$UjRw(huEFN$cFPL()$Sb;(F$-#a-m3Rwa~Y=r4JMx3o71(z?o4vm6El9f;%F1d(phqFo<Z><Fn&&WP8Oud^W3iEp)(+mhB{!fjCeAZlV+*1D_jZMbC$Uk5kvCfu;)FhXtZ9&RqLA8a0Ea_aoh*cVgDnd)+qhP5_7YTewNy`YZH9bN!n<O=9PSnRIvS+w@|(QK}fCy7Z%<zA)FFGLN9nr_#@d+*nY$>m8v1?iH(%b4?na^kYnb;5N+BF#lP_N~46}A{3x~)J6@nTQGc2gi*n20$zjnb1Q8V4rgfaU937y^i)}$FJWEaY|i3}kI}7X?-EwsT3p$+Dj5s=q%zUZO<wBx3m`!DvCv+9=a(Q%LUJ~)UM&G?TDx|N>tlSo+Myb}0D(jja26JkadfaNBQ=HsH=mktNW6l~>+Mz0CP4wVtLG%?+60GQLosc%*Z2(8Z;b;Wu#8PPn`N$`_7YRHm%|`tV4<}GU#JzQMVtNb%kSHGa6||(8&lDMt!P>dV#x5!gan+##X+)H(#+uzAl2V75LxlSnE%6I6D%VbXYnVNH%9+V0*<->j$1$yGt7muuLcQ>$bH#GJH&#1`)V4^k60IwX2CjGv}b#}>;;GYE~9sau+QpI?1f40;q)izyD|kJ^Cry!`67d;K86()R*^lw(|b<kPtC<(Xxe~0KM4c-0LR{v%&NdN0Ev(a-i`=yVtPv}ZPOEpPDiR$bV~7Cm`n?>IrKyShSwLKAS9W;7DfijR%D0_$~lMAIQuLSth0Igh&mq0EsB`QVhvC)&o{S@S(+Yzu&OsT(lHwYjvix4Oxa_+-r<`ZdA+#?F!Ij<>h1&vcI-MA6<{^hRoy<qNoMvex0%IX2lCaEMUivrffDynF9n>K_g4Xp)(8Q<qAw~0vWowJpVlB7XY@YYHxC?{TMuKcX+GGo#}Mo8h}i+1SW<#}qJmOMgm4BQ*7jsERKA=&Nw0F6^_=|M@Bea?fkDMuGW9(O$1fFtyrd@wYx^2>><pQothHKbf_X@pMG_jWLE2Sd?4T?gnh8F2Ye~T~Xx?8a!v=VJ992BhikL_fD<qCHh;%CEzm`$|%Wr{l%%lL(&tS6kxu};pdClU+*h&AflACv>&qj()XGA@^Dx-pG@mYlj=1aWl6IsrY29eJhY_%ZzF*xj%VccR6tNdZl$OXB6TBg2TSD<NB_@Fa|so2?w`y36w#}u!HKx#x1uUfaaCfgnpG$zV;Vp}R9m`*|M?TZ`e98*e%55G9FIk1&&#CeV|`H&sZ2FxDL=^(|{2mNS-)SqR+Lc@QY^Tw(emk=l#-AEIGiw-7vGK5WtL(Xn7EkuX5`}hEjfZQG{#G&Lzy-XHf397y-)bg77KW;mWYG`1SJfKUNKdUe!UlNwM3_sO5UdsL`KVnaDfOcf4K*K*V%1|%PC_2S!4VcNc7-_L*QfS3v<WSh=9-Gk&U=+4<%ve}O(%Zu+Gtyg7S7yjRt0ZGTe9kNvE@*XnP(pDSjYA^$IMu~#4keBqa<o~rK#R`ws5sp&^j?GHi<b6#l1*2ZRlim-TgJz|-ICI^ZTC7m-d|hDH3M%`yGsP4q|w$t`$%6VjQ@&H-TVp_rgv7M%Toi$WMxzp+2Nv9r4<G&54=juEHre-nWh^BKq?4|MSb(sqAP*VunP6H;<8MCb|;`F6$hF04M5UkDfRt2*CQXC;&OjI#m1p!z&WVS(rU4~k|Q>70ZF}yb1;SQ(CO_VV5vCjAKlIxIR9?^PC!KU%=@^lKNF~s!lTF|PW;xe$U(9bu!nC_(Vc3i(WXpKEGT=Y>S^`D$BMKR%+_dHA_L+qq;LPwcq7BJO)xC)ZCL^|afWgWf+7y(O4EWUSz)k3x43qL?3=O{k9vW|atj%Du?iU{h@7%=VY_*v1{4mudTT?=$p6dE@L<->$d;=(zRM78+n_5sFg{3GhmHZJfg}bdTsl-RU+^jT#Fe4+tSr`c&$8I0mc@$JR;hD-fy33Cw71MtjFltG7l|+Y3ye87Y>6rnxq+)xVk_A1#63%&%ry6rp%yYZ<DqiP^%=s>V)ZLbbKCpSACDz6M?;Tg!??e0QY|P-T`l(u;@_G3v*x+HW`fgkw$ukNzyxT}&d{lcM&NEPR(e2HuM^0fKLiO_t{Aj<6}K-+xD+|+SA>xw?;Kb_c0#jU;T{X4NryQ|NS%}wg)>~#%~^B5MThBg3Y42_4)NvKklzqLdTdRh+g2knxICmo{O}O=Az^i5Q?76Q*!apUgWg|lpzCK#xC;`LPzA>cnNh^T^n}tifq1R><5%(if+s}X6^2y+bZq6?s5}f#avm^n%m!8SDLmLFiot7}JWwX?gmi*s^<}~Ba*uBUj7wpUWbKlmx-1|)M1{B47PdgH_*&H1&@nu#YQd6{&>G7kg)$Eci+j@sK`%6}%bXxc*exBrK1Jin2sEV38~|882c)b*OyDC0G7E4_locWrssxMr<Csy7l8oGA_$|{x3uptrZ~kUqlB|j~`OwGY{A&k&!*+-pu6d%Awshx8zsN&zg38=oOuW!0R^TIuH240XAUsHqG&UA5pX!^FA_kalXf%f(*m)zhdr2W)%U!Z9`|s<AB`zVR3brrv?_2d7(x57ZfK-fGqslc7Y-pGXQY}Rasrs4GQj1eGcC}#-QFWJY1rPq2V}fBn1(On7DcCh?#$nuRZsOw~TtLK*XX!<dRn`}&3{F8G$MABlaj0cRZN*{`e-uUrjIi<)ZO2sMtm%RwC^J{!xf?el?8HhW6$xO6ZL$~45p^?c(T-P88Nm&748~Htv_n4nMy5%;#NB#dw&0ZD|3?YDr5QXD0jOb^H2?L8MsqW)e>hM|WEgAiwO~$#q{81vgpR_w>~YPdm%U6~Y1^`Z-?;`bI63}n8fyt$+RY(<QEA#I<o`gkJ^&w+)IUpyPhNu`gaIQ4BjnX`NRhw&C69yp*z0>3{&=3X3|A(wsEhaT?X5b}qS_JqWLz0tREU&FxDso-;y_xBWW0V)Hy<G7kB)<zV5fac?LFZ@c@+UhVKbSRd$us%g@9lzL6`jN;6ClB?n_3bD<%T2r8D8y_qgHCKBx&^P773urr;+5@p<R`s0-ZZS7-3taqJRDX>OcJQLrK~?$zlH{QT|^YWcaS)~e`znMCdLIi_}Jh}nJt+CDih6KnQ>zaTPrx-OPt_y7r3<y1WKVAtp7?#)WdJNdnvL>)zDS9I*E_m6BXqwg55oFH_4ETR0_>n=oyg7@b$r+d<_p*)sAhE-tgF0`lS0?bT&6F*!398Tuu)`{L~Lfn^q{0gF17K7jHj_hvFyeL4r7RO%&LFC~xitD&5s#u+z!A%XxV1a%?<!jvE%#H30r`*JGK!2**Pzjp*G|KHCd7J-b45-RW6rCEdy`*|zz>qj0dM4U1&%0#R%1YyceXILyv;C%`>{^hHW5aRgFvz;>d280CZ_Pl++6kq$`B(J&9krm2G*v=g421fbig9hg*s8Wex|?%+$h(B0ZDfdC(8LFa#M16o4|VP}hkh-uGsn^G@^-hYx7T10;Wu6U9OLA4+?cQAm{C4xsWjznV$MEorS|oN8IVEiO<z}=Cl!hMc9ihRQ2(dwXXUD3tLs76!O0J3lXXHcud7O{Eps$D;QO^7c2EbOU~dC`-?m{Q<_CI4l4Y_Thzd?60yRA&f0QN8g>qYvKA`aO1DYq;QEB;Nd}pN2AUNS#!Zu0^5^c)@Ggpq7iur&hY9il9&Rc8*IM0ox$eF4D)0NDS7*G2pw;Ci?LXr}ah-@4Zkx4xvk;Y@>rWDU5fJBf3vZnS%AGw(s&I|aAfhxx(Htrag_`$mNxCO`}%dNtZVy*O$6`MF<i8!?k%k({<>?lzO`JgS{@sZ>_*mRERRRnIhB`xUN3t|Ao#fH~r@;Omb%~+3yPV6|&?DDW4iSAWZLM}j2==xCS$R02jR+{~+30_T(*KthFpQK5K1?+VHlaW)J_Cc5qdnPh|+OF@p>emI)gw^o+E`l&=2aZ&qH=#hYWYE~msp1Jwo})=Hip_8lvA9Q_(=$}m_Ed%R-mPJ0&W8M7*>S^pKqt&o>|*JwmNiUJLEIJ-bl<1=KJ@rAz{c}(Jqk5m;ieVa*Mr)3XIap(;y4l^N0yBHX&N#{iV<Uv@rJFX8du2%0LJfvS#-_OzvHeN(*8E4@miDWe)V)MBYqBOU>ix-wo-19*o92z@-XBBw|Qa2C7`n+TF)yV#rL-c$a->nO(n+a*jmx*VR9Tirm(rXPtFngS^kU31RP)<I(H%W<GzNh(_XPDZ5@lguQaINY}{(oQ+bo!ArYakTB$)3_Vh;a8Qu+zhq6S)+yo+QL4%Lr{GriWP^U#sbt?|7JHJaa2~K80j${#+R$XUW!<8+7ug5eJpRbHXk}QRwC?FeL8cyK(#pNOG+mL>&Eug}zvi`k4KBLAFQ?`S+Oobs$+0$R2{kCRCRYW;Eww^dKR_{6HArm8Yo8gqXA+oKqykzlze5;rI(FuQEf<(cy{z0lb>gIUR;7!_oumvnC30j6UWjPH|?@VETY^68~oIXzv!m#z2I4On_VvKVfi4Iyh76T_yA$5o<091E^bf5F;hW#m3Vnze!7D{)4J!gC|{3<2K_ZT#{UgYldk5#O>2Z9?YQZkyde%8aK4wM`a>Z6R2Q)ESOCecHAqNNID)UgpFBTIi`0;d`0D4^Bm39A!~;P$VS&gsBrASscA6$ChHggBh$(zpFB#q_HjT~&MXj|CNG%Eu>?@v^B3Nut?_tO}Gm8DV;M=SQgyX;3xd>j1J#cB74oWh*b{kqI$HIs4ZJE1o%L%dm^;s=`LET|my-@XyIQJLQJ3v!Z!sbp{^Ftj#di`sYi+@xB`>)DP48L|7#w1?6I&%vl6~{x6#HDv$x;d-9NBNSsr|jziE?1VhVO8f;SS%QfhT#DlR)B}Sv$VsrN;@zHa?1Vs-uX6~4;>g=}Cm)~3&F4@@7QaN1{(fqA!(GWcz%w{Jhpi*r$!D9|SjwOhfEK|`doyh>qbe9fyv>A)!duMP`x{QRw1}0SGOchrBIX1&~P-151{Dz1J4ge(WJQ-$lC-RRG2eeOZ>pY4<2T<bg);~c-ZsY%h<hNbEHH^B+K#+G%*uF5pHyAV+)6cwtpJM6|bnAGb-*TDRau&-@cYqRBB8wGJ>dw$T<3QdKz8bEfu|+^!mAIZSJ`E19W$<q{;{9z3uD=psU&^!goX{&}Ja1-U)0TJh&SRp&55(9)BO@Jc%^xMzzi1qf0GKCGMYy;mO2X292N0CxM-4*PMvYalh@xMroE5D^$B4@X(0YePUxmQcwRXHKR^K*`0gsCneG(%j?(EE0_gk%B2#I`$!=b`PwW}t~VFbZ8Gu1i5XxQc@o2(3NJj(@>HqI6kXDHZa5@E&Ke*#7Qh9e?Ij#B2R$@Xy~suI0fR+NqV-g(&x+%TJ4zTmjo%tA@!IF?>6_=%WO%ujyP)dw$eZ@5_p4VMi^#PXDdQIlVXCgZt<7gqhAim=rpE6e1g{oW2?!Im|fAv{kmXKC0RBrtX~5~D~6#ucJs6d6Sttp!Gjye9@$$RgGy1`Q?p{sgpM@pN^NPaK}LMPwGn-p*P)oOwGAK_dpqDZs~UKG!dJ2aqW|iT8Aur00e5LTX1(8KU`+wta>VE-471ar6*e2bE~`)jx*6hc6-YitjV<O~^r+5gq((fb5$%=cXfIW^XQFWMDSwdCQw>W7plp57|;Ktt(PDv{hTOj&~*Hr`*zunJcqA#YZr+1jKlRSZ0D~R|oYW(V=^3*U?ji>y?w%{3Pv;fh5ELZ2`GysWFT{W%UQ}pW=NQo5iC93{J8^)ZVF_lp4wOB(IAa#lF}S*%gWq{sjJaaREP;-LC4w_2R!DMeV8`_RaD)7z;v!&r|#1;82c<Ut23)?ykzGvOAW1{i1+`LFCbr=q!K_m5?hV@#vy!v^10j|GhyD@w}eV1xZOq1WC_leLFVD!#?4FVnATJA!tHmf2c%o5f=X#w$_%K^P7Y%qakK2Rehz3w>39jlP65tkf|s~PF5J2FHK1DmPkOXLA(44NX729V!O%&`R?>Ewpp%PlsicNpSD-2K<2cZhp9k-?ou7~O@J<cA*Q26MC}zy%PYGbd6efxR;xH*!lC)qBRFe+88*@Cy%E8ki4<m%VIxVvf*i)todU6g7(kj4>G1#>jJ%NPcTzlFwa?)Mjil3p$nM&VXgQ<?-qx{bqz0|N2%-nWq<YheDvbjp7RH`f$`xeSVlNJ#kEjZMydw?92#y!$`fzCj^LWRYdg<+WC#ql#p5X)d6dXsRoY@XO%4L=kLe|Zvf!vOroAZxh&O{p)_NHwocDWUJX=^Tuafc{KBQ?Rfbx0B-66_vAx+G-^EP4T5APIbaTGKu#&Gm5;=Q<GwC540e=BK=^v_jBqBXl!?>0H^N&iBm6n(44O<xCO}LB~~HZbHYPl54twpD_)-BgSxlk792H0z8{j1vM^|%RNlWUYjzoCXHLO`Tu#dbXP?KK8<y427;D)KnI2v-&X%aC)<_YcrYA;yAm!ADPiFx&M_m)AdO72RUW4^sstI9X*hRM5C#C(YI{{VbK%axp8eFbtx|W7mw){6Q+*d~^F&=S4ume#!B$rVo?eH~qt)`No_F1IYn`_9dfd#~sv{;N8vQJ@*x<j3##M3B*;R(C?5A%4$tSHon~d#LD!PLy)2a<{2Vg@drwt;p7)Uu09%^fHumzL{P2mx|U_Z6l9o>yx+d-4H_WfK=D~zdfspP9Y>RD{c2jb(8LE^AW12z=2xA!>a38n%UgYd6E4Ci}P+(Iov#f!d|8Hcd3OZYEehd+N~XmD6rX7dgQ^jFTR#arf~OLo@Su*wCUbeYBDxPKml{!JPoqB8_*cg%Qg71baP78St)j~9};d}umpasFGhs*EQU7OUnG+HgR-s^Lw?Yk2diX1JS%V6CdbaWM^|=f1+Dhpjq{``SjE4g7W|dj4u-RW)Ju@Lhm@7B}gbpC&e=m45`*eqqw05ct`mX?KfZHL+IVD#Y5KmD)k{u!<A{sX>KfQvWa;OV_er4`ouxxdyuSc+z3%gn~{|K{Rd=gvJk~B@O~)3G>d@2BqIpH&RqoHY?pb?s{Xw(V<Nj$#8Dwq>6r+IGisixE^wvI<JT_-CGANA)jqKH4cMgcFcfOK@WAZ62|Es$8NtC$Od<%N|rODDr^k6-6j$U@?7w&u0%2}u-g!Z{s&8x+%QWMrogu_+aBGpNN1113qnc5YEV{af$+fd;qP!7qK!41D>~(7kq*-)I|;=}Z9Gv}k3o=Q*rS4xTPYJE;zP@1`j?@4vxCrPWPj+S9D8--40^iBd=I6ZL8O{3oCpyqsS8kb4N_(e?_rqu1q^+ObF}|CD<l+|PCzV{b1m$&_c0CUADdpqh8cL)XuM`KyiVt>+wwqqJ|SpRK*l8mk3C+BDYS)nc}OhvBOu)yABrhC7m<-RZ5fRG7eX!&ArXz!<t%?0E{q{0ZpI_1{@IdL#6eXZn;dkDy%%=Nc+@gaKN%2{xu8<y!=?e$Ab%I`5vc-3t?QwY{^ieTjh4}y_E4}M){L}V5R4T`QDF*$$}FLhp(VaZ0HTW;>rwHPg?Fu8xuY1ZxP|f;!r?OvBiDC6L28)*M~Uzc(TB<f(Z3lH;67vSaA?|QX3;o{DH`H_jp(dpo3qd`%`0A_s?6oTOJ|fP{S6A4P6`tXD`);iKg~#casG74w}bzMJqP^4lJ#~O+(|(S;V6wuZhHD@>;UQx)|rH{pMs7j!L6+7%pJBoH~e3n3&@<(Etlm_)JMeMSpnf!2(N$Zf7As7F69QGy7aa_7YYUIG6@$2En;oqP<CO3(g6ARO|kvc*g{`$z9ik)9l_`1=FL;6B+@~dYW)PKL1fyHF8Bc|KllDb)2~ezCQI@6>*HC!Xo2FGxdgAES2A$o(~C(H1>gn6Yo$1YinFlJ)(|=JED*8!ya$JI*Q@HS#pZ-4tlN@pkZOgm@z}%~1FtfMXYDtI(WXyQYjna*tl)%V?NoxMc9ICe0M}o3?Px-rt_FlxI{LgQW(F4FExgVfE0)TzO8gErD1z{Fk04H3d;AASK|!`|YkAkYCTPSwy(_h?E}_2tye5Q0-rNj!CVfUdge5)Y`IyJi;(3dQAU4Kk4uFB=&GV<svwQjb;XMe54K^~c<k!-Zs@&e*y*CDxC|BDQ72C>bQiaQ)P--Cs^q{nK=ZKjP^oP6V$222(0^IQ;3~VuJLcgnp#0YQH)bcnB3UDgGFHO5Zl7$Hb*k)6#CRh*6f<jY5rpW$xvZ237w&7=v;k~AQhUer5n7l)!SX7;x9W$CJtp;q0RSA?{jR~OX84tL{fqH<$u`2o3A3(^a48b0=f&%Y+YtuJGHLpP)wK6e@3EtCCRxYnh23U5dSz2h*P8?vvEuW16umc-6`zB@AZRw@6ixBON%+d93U^as`twDJOF6UPv`3`x&i1ol?S5D#q7GL-MbcFNUpG7*a67!v6ml~3_mJCqQ@R&oNJSpYL4Ecy)l2I#+l{=VDZ*rY{Y7@KD@=$>{c+`SC2tHVnDTtTe7VNx;kFX!r0!4=T%hcxd>n>~dh@s?@3+Fq`H}6!5&pP=wDP&<P8o28ub;%mT3SPKJkMp?$q!-Llt!@3eW=Udy=sgI`o*rjDk4AHCIInCB(AOMId};Wxd)=U(<(+7vq^=3!EA)gP?HmEA2jBHWX$zyhkBxEREI%e#f?0R-E(Qbt2>nC=a`Xfd5H&8M&;In&e~OCoZ9!RC==X_us|*-jwo-MrTbiU0aUsl)o0)7QP1*;{xOsPyQko1hH)z0atA`3TY5v4_15U&dc(giI+`spO@k1aP<jg4o;5I8oMOf;EYe%CfZ7$nt#nNauWe_qmj;7U!6^JZbrR{oSkT_7$#sfl#ec1{j13;I;)E7fb^%=u*hDuhHT~NUnlW1mO$pT@-MgPR&hFsDzznd=fW8OO-HoP0;@re7`BCsY>fJa*@7x4RXXkQLeaNxqZ6_8Jej{b2((n6S3FR@P%e1r|x{S&*$8W)CZ<f6l*D=b1NsJf^Z6!}&9w9UyjL-<G!tSM`7AWB{K!=<5vZ@xHH0fs^Brfn4^#tW|*_4pwSCJdZ!P@s6_L;_B4M)<YNWzC>;*G<Y36GJeTz1W1U4}75t5<5bed`<folOdmdaQYhT<5pDO?p<SydoA0LETjz6bZ^kS4wvma@}0<>_P&UH?bwd?>l^@+N({OIkEFR5*3XkuL}8NMPi<A!5sXk{iKpCIql-Eq3hZ#CLn;@R4BhHzV`ruvTzc{x?@DC|%{47$iA$2%N&(Bem2?rgXH}8{WlUR1zx}LIV)_OW)mT<RT`5caC>)-xk1Ljd^Av}rI@;!zar-5s;Ct=uFpZ!ghL9+dp-%5)!T#d2K|Mv?OGnbnQL;>RrB3YsHyPM!%Ur9A27Dgyu{QaSihZ0Q?deirN+fuspM5l*z0SB}f!3VlUa$&F_oWH+x>nvK`A}N{Gp}!VkzetWLWr=Y+pE}F)&&VR6tcJZ2p2q8kEM9}>O?j&-g0Uqb`L0Ih7i_PQR);*A9GJrveGTv(_h`(0?&>B1h)HM5-7h5V`B398r-Ycpi9CTHZ0{k(6o5xv}B9F4?es@@X4<?76A(RVbFL-v`>u&l(^*_EpgydHcLMq;NO%?hjNY}@6P}AFBIeGyBINc^IDpKjBkc-QPYo2A*lNoj`yW$svI@@Ip2pk2IH^g3BZC|YyTpHv894xcMhr-*t!_!7!LfLf-fr7MO8&n+^ku$r~;tuG=a@DKPxbWsmw%`9bag|=>_b|#fIzyR`|r1)K5jC@Hn}HC=d36gI;I%rgX}3ksf`qyZP)rj`Ruc8hrV~hTGr;7N=R-39f=k$vYtsapt<}YTb@@g&;Lvwi76-f@#EIs%I-eDi=B%ZrB${$mELE|BGL!X@kr4|C@W}8YiT%<V?+hvkg+_(_oaAA1IxP0Fsak;C?+iOZLRxVP?&x9LhA@8z@fQn&UUs1!^uhan$Hc9XN>D;!wZ`O?J7|w8y9O#v9Way38*_pz7#P)x_oAdF63sA!n<F25!UKMM9LbP|E6OYZQ%M2?!<Ru=q=H)aAl^00g)oM*mUMOGZlwldmKaJ03+Mu8bH0qadQqqA*A>WxfsK;1jv0;v7<MV!cmXxKT4LMsW*=t9HiTb?DH}91<ozlRwK7!^#N;oEl=TQ4zL70Ybt8@nnKc?d%r{NSl~|b4i9CQ(c!=1@B#_Uo|jwNQZV`d50Xm_qDAX{C<ZqJk@jH5cNUQj?H^R35r&YdLM&PQuTBrapfZe4C>U@5M;mgKj!I3Hy*?F{&^OKSPS;P;O&!;iHmNFXbBTtXdN?!N&Y1G9~=QBc0d@SW<9)>0|sTY!VUcHFL&0Z7nw*l2^NA0n9R?7(VgO&P~LkL9c`fTniOqj;m${@N&OmSx}H8<CZ+yfuW4%uZNr{z(M9Xn-PhYxAgab|r4VAW*X}K+C?sF<zmj+meEwNQp3lwDZ9$uWC-gv7{g?wzf$zIb-|Y;dn&-dqm!;4VCtKG_cW$vv!_84|L3Re67;=m&>Gr7{9?sx4;PjUNT!LKwtLu*2Z^1p+8M(0xyt&}?@5~Xn*F_6%DFw5kUqZ{j4W6hY$JxWwN9M&V*N9$YT|R>rU;h_|wz{mff{6g#LA=is2^jU{)ZH_M)<-TMA0TlXQ*cJHK}-d2nqnc}I=qK^^&SoI?Upgg?%9~F@2Or-rfUuYGAq5I0z%mU%ZO~l7^498CCPjSaL^Io21I~n63xgAY1=yy{x;l;HL*hU1a{b_1lXFuur7Q=|7+4^$eZgw9L1(dP-}y{ZBtpF;(!{Ns=3=l#KO!R$>j|)6)SKc7zQ)Tf)OlYQ~YkV=2a9cC6rT3^0WXEs6Q}>1NUSthIc0tn`&joThM=GN@gNFeY6y%oHn^qZHPj9X~aupRN^!no;c_WE6H^*gEAxXO*+f^L$!Z^0aY+gx&jr(r^SQ6uni+Rp>zcp_)=-Yp)};DY2pUX!}##{UdGkz?{>yCs#a_0<C_3q=rK~f;w*niK#<*Qnm7S0MV90!7H@edHg!O<?<dDgpebzpOK;i&lv06F{eo?dDG(@vkr6IHHCv$_LdSIK3k_+sFMxn;DZXI*4}gGth%1<I$`TJirrjh)BMp2_ro6Nqpp^jTgA=>Z3W{0fS35$78BwU78&am#_k#dp4N6O2bv!E>UUvLzJUkdcK{J0L!<QEHU#brs5+I8+!69Mu{UPk>do~<&wZouE@#QiPccLbpnE83B2!Jrk3gIHsHMUI%Q?)4yJC)D9sKd$+SMBW&s_A@v)pM}3H0ZC^c0+9XBQl_YLJkE&5I>3MnzSm9jRs#8OpMTx+(qQcWq}NeGiyWI9_PUCuEh3zUC-&dtbIuxvU*H^<$jU~%!I*|`OmRka+R@i`55%eC(w=NSBYU=jNAF{<6u{(Uv}}g6s@T+Bj5Gw79;8j;7xjHzlCfTI&5G%$iB|ln3QWnB_6LDFeV63Tfj&R6%|cO+zs3{iNo4OHG<@+MUz&t;G#LI9`NS{#`DG`mmsyMbh~x?q`gVXBR*XU{<=v)Yqi9aemW9F^kApmS+K!F(nuKEACwI|&|E~SH?)GE=`eoqnGJ4#em^zVgneMAA?NEB!GT+NQrk@OrhvX}6}9$xJe&WZZez*GsxPyEpb;m^rO`8b>P~aGp^8Z79XaUY;3B=KF1X3ZEUcMYPI<beI5rAj10(g$xY08r6-i153@P-DK+>YgE^-+hTH`P+Xi@Ff;SdBkOGolhE<V9FGYfu!!erlqU}m$u^{_(KTzDo^B#GPGhJJ=Yf%Nhr<xG@D4m;kY%@PbJFGC+U`E50kL7G9H;sb(`CtCX_EfkTTVj;n6@f*`^q_3Ob?Nt-m+JkJ~Pt`^cHlX`6cA8$b(?=6)yNcUZKypp5lIY|is*wfQO{Y8C#$-Fc{AmvSwuwvNvq=s~Ap65bc6Eh9dzA`J*ruv*Bn~z5v+(DB@ixrHMh6BS;>b#3tThQo=R?0SY+^p|85WZA?pferM%}Z;@K_VndyiK!(isVRS7w3Yr-sM*4t$mt<Af)e6HrUf;Y_hLPa)+-Nm+ok&uQ?#mSd_YxAe*qO62^WtZqu$1T(BmYld^gbMEFwSI^zcqdz@v1?3Kx`x1r^z@6!6{%5SdR!rLzQbF<A-B}i9ip`<BjOYNiA7Gr<@$UoB7^)X37^g@ebLj(I_k*y?{rqfv>!h<<zwpF3MDiUT2b`WSh3#rUDtTB!;cig-ivi0;=_dpXc81JJ{s74JqA0N8FczS)|3dNo;j(8lB{bmJUx?gjOEr<Ul_5mH$^rgrepYL9PY&uvd4|*fS@eDss4jq{QkA=yen~H^Wr~z5_0WlL2|-iayNX3dsYF?50u4R?CmLJhrH@L6lUW5u>l>_#lrGOxVk?rL*U2uMrzk}%cC|ew=h}Oafb~(h)mAe&n#F13R-EMP6R%PvlTNKExpB}^0f&p$w^TB6Mu#<|VXhMgbUE4%u<_~|2UsDFg<RP&iv!axGqfJX9!XAA!LmW&`?<ys5<8tM#&>U|<92g>FZNk_>O%|=!<lem$Rt?SbH(H>1}WfgDjq^P#0;4&{|=jRmAbbiKj0{ktl$FCTkP{UEeBE!yQ;OQm>rqNg-?Fg4n*540YB(pK%at8f{Dlw|6xwkh>V3jNfAu(@NPPf4Yq7hce0^zJLdBdNJ!8AgZUpskGPtmmAx-cSn&bmmu!A}{BDv^_kMC9@PVy{Nwwbq#Q&(i;jw1TD-&dcRWaF3Y(rMPAsl`>$B+vWI~-SMr87Z$vbSwm^NVJwDbxmP+p{^cO8_}5AbQ`woMm-}QC<u}C}rh1?v($W=-+3#E=aISCX=Cr$Z~7b;1RfAiCYUYWgj$WO=x7Y+Wp0DQB9*lz<FQRAn1_6KYME!pzM*$DiY~QP8YC)-G9(_h8i>q>QGyM+9=cS%8I(1rv4dAXYuYsUr7R#`;709*4PnnG&mm;wdu4RFz6`l&W+X3i3Rax7Ievmhh@aVQDzfY$HxcJ!r>b1s_jGac*Bs1s_Aib#&tSdED#r1wk2FPUV{4i){^{ZyEG5Dc+I~+Wcqng&=_P+EZl<=Os362L(8@ib7xnJ)*P2?4G231#MT(=AK+rq{G+0)LTj97v+_?tqv^Qm>xA)&64JDidu;`TVCADcD~Fc6DezQi{h;X1Qc|Xny9g$tFPC^yO-nks(V`mfw55`nC(N0;d=LS~`8#>nD$xZ812A$gfJD#5&!2~I&1*2nPW34T6`LJB?38-L41?eT5d@WAqC$~w!L8_;M;u-#JhCOSh@(b3@x4W@YQO>RmAlj4@Dxz2Yg*7MRvGeQIE&`}TIA$K7`(z9Iu4v*{fBSfLy1Vr++%7OG=1|xVVFlsfBTCE;gJfW-cu$6RBHaw|3Nc8mCAUZl{@M!@#Ta|t(a|!cTS#MI6&xRsX`Mvm4CT%96A@p%x=YydVCPD+Pe9{A?T|;0}0q3WLQ*G++K<i64trIGx5>JVNhCP<Wn29+G^GC2C+5g5`lzllyB5}Zvoqb2g=B%pQERa>;*Tpm$>D(cLt=6)V&n~LQFiGBmQX2G6h|~hl|BUy1t^y7exUy>?ov2SIKj`S8OqBkjV|S6qn3lB^zlskQ6W!po{td85}m+=7^!+y+Bs}(eKEvW#dUULsTq#w~k?CMylVh6|dmYkHyVs1C%9$vvtR65RTYePZSZu^y=wu_YG0#-uSh?7~}I4bv^J35G>hMsEBLH|K#FY$o=A_LsXmP;Bfp5H%N`3BiH^!8ubf}qI*dcS6kQeX*mw2aXIMtekb0j4v|wWfCg!`TZD~;`xCm>jlc2@R@n5uQa<hw5Xo+w1rkpFBVS8L4+pY4)`ND4A;I3{*e@f$_gx1`sb#vNV%b`jN1GZ_CcE(_&P;eGvnCD3RZD#ZQp@edK>IMrtd_=3<zPEBOzfuVW%E~1lBi5#gLKbd6Y7+e!xNu5OKG5rLYPO%%R(b5m7h_f6AVVY#HsZw1(XH3n=e|rj$ui8x`bfuLmGmr9rgnlG`mpp7cQ*h_MKK17#Kq+x&3@1z%_O|Bqg`eB0poshS!tFP2_w;3Y{Nnl_;iXI(umFVbSORKH+`_p1dDrOGFjo4^wf|3tu;CE+MZ3l9&;hSJak>frPcc$%=0HXb1)x7d!HCwZc+Dx+_2HL4+4PzjYJyoJ#IFG~-cM&SE^+cX=rk)eCCuhj1mA);-6hZpJSIGsXv1<tQ-<(JJeJ&YDX^AXJI_tH^fIhWALVB?Su222|Pv7JGqR^!SV-CYA)ErWx7AvoJQcn(Pdt7%s=i4lz1V7b>>77iDCPmB0pq9j>#ak>Up>cO@kq8lba{9nE;QnF*dby!t#Gt&;Q&?h<$1bC*aCmh2XQ8D5I6nnQWEmOEE)-JD4iY8|)x1Zkrp1^xWC+VouCt~R+@SZOq(3$G>M2n^L!6dQhpJNJ@K@%M`KV%GGk&@R8JJ;DGuWd=qF4c*!p_))h~p<<Jm?3P-bCLzU6sY1YDfoTnn&-1JQ19B<((sw;24)(I~l}TGV8BcsT10S;<6^-jU%|<}NsKe5+RuVvp*m{glGzxlG_=`;6GK6Cwr$sf(JF~@}ED9>inx53!4_1-&HKSSRa2qhd#vwQW_b#fxRAgQ<|KTrC*)@8$bYaAc@6^owZs~6A_U?%U2^et5Br=%@l>S@`-Q8VZmDCfJK-{gF<ngBRkuW2Ae&r(j2QpG-TGMXvVlV1G;{d5&X_vr*2tAH9!^Y}M>k7D<WNz}y1Cpf4GKE0SlFTsarxoa=?oPQCc)lYlSY+~;S+d2PesXJg%1)aMxLQP<9zYZweZ%VX4)z`Jb}X7RpzWd$`$B%=|5gT9?*z1U@lpv(WrAk5W2g{Q`l>^_N}QmX{YfZYE_rQdPKkK14IA%7y@rac{Js|7zbW+LUy}p+x;y@t2klO}V)d+EPd1yfI-$112n-<2_dL$jo^O`>mb!wQQ|U+YWH)_<E8w;yZ=VUg<*$mY5v=&uf^2?&&NR4Rf+1g7J$Q5ZmF-osw5lSIa{(iVs;zN!RPa>O&>kbYh^0sq;jGZg?`eKo*$Rl)Mz#tgP^m*@{ZuH{Z1Jcbs4F9}3lX)YvtgX`eCpB+w-_E-ff6_QA>M=?WcKRy2zhcE7-cf}!yDz=WLfiwB!$*#mWKlXaIsTFJkNwr3K7qbgW3#g+b`LMedQxUn;{~=7d@;}o?yRHN>Nt6RGwFX$MKz(4kZFke*e_}jc*w%aMz(7hK$>y+jW#!p%6CH$wQLut!U#S?^RAWZ3rQ)a7E?L8KeJJOocSD2z)9l`UGBd2{MmczrJCB?nc1vGJ0ija`r<DX80_g;Z9QC(YZVL_~WvfD^4BjlNS7(la*XMl&VSdollXo;$IU0uTGIl*9#HGGED<n2RrgfgD^*lwfAg5&?ZvVrD1m95=@8VQZcFjG?g+~6V9}x7)_Gj4VpgIeDB*o2p;2t>Op_H$Q~;T`Me;kpNfO`jbQv%Tp9mP=64dc()aT5QX4P(h?g>XFV{C9$GFhS_Mbq?;8TmW6Rf(NJjR;fPX&RezUnm#?xsObLGHQ#m_ONkj?~Km>_p|qngp;GbwO~}SIF*8_dlRAhBS^~77-6NWE{E5{c%X2qu6RX_o(JtrYJHKEm0eeNPJaA9h;N7=Q0MX{TySnr-`&?tXOSxy?U0B*W)-#BXnpFfU@9^=#?97)iI>1ruchOUs@*!74XEqp@RqOLsywMNwlh1Vk0H3yxf<OQU0o}lY|>YP!R?}W*FH(X>LUU*UwV3U--xDAO+bMg!U6kx{a39lC4!rSsv?>J*dqtTFO8PPxcI}T>w7I5B87H<ETKtl<OcJR+N@4c4Nnf!B=Emqg9veME=%6rfm=BJlKXc0JAi_VpTWjP#xoz@A<Veq!ddE$LgaxMPWNuiE)2ggrGftk=sKGy_EN2K#weV-MYVA%Go<rwdA<q|EzWgy>sfMx(QNJ6(@ouq#}TYABc2<1=+PJw)IpS^{yThyN^dD(aaPn*r9vabVDcy-f?+0F~b3oY-tj)$i1%bv4f_o>@P0a<Gl1B4Qbx^TwtX0w?UVP;P^JQs=R~}Oltt@$?Ck7mz^$$9Bh=fiZ6nuGn!Hqz6^izDviM$G!ZL}X*FCQ_Sk3gdFxhcZto&VKc;epmYa`glED)NJyy`9RvS8101Pgx{`zIjnpn#1RS0TN98L#c*5%=N6eP2<OSOE^%m+V}^$r-x7Ia45<0Fw?Dx`s4tr$|h1jvyB<h`>~&((lP{FV?AN38qm{O;j<;4ad2u;7{jFZLe^MUd043^EC$mtY=5a)xjIbjwSU=C|77uQM9%63<W$giGVM(@D?9?6QB=#12fjGIRR00>89f0;HQiyc(^dl^<<?WRV%T<ZeGaY}ON8(QiS;7e<kw<y__1qRb&QXs8uumj)0gW$j+#scFAvd^N80d69!@wy=s7MzYOg1G943i++etx9U<fE`vS~l*Y-%=-Tv%n?4uaoa(`ip<8;)CfGJ)eS|oklsQWPUGvMiS*3WpJZDLhxaUriWj0BSU-4;B&GxT5dN%8wZqj3{bMJTy1QZjG2d*yy0njg3Z$VF{s!CN`%iaUVK$IViKBv>GvsLO_K*N1o&)ni;XGULYXf0_YUC}x7mUfzrktnjKH7v!YK@A4Rl(W+w(U1WYwo*LwVkPj$po^#T@Z+^)0X41Q2qHCT|A6vu5EZoj-C{>{PY-(ymh9IRkyx4-gg%N*ApC1amnYg3<DXt`0}rhfm5@k|Em|J>r$OgD#tvff?gE$|yALp5FCe2rJ)g*R33|v0JzhybZJ#TrXcjY=9(@^|1>CcSsIJg&!;;^wV}H~8ACkQL-WXPfJF%FYPxs`3@>Fh%@tF$=8m9oym^}B^9C}I?E=#nu72C#m6<WHL0Z99$NiOWybMOr7I;HkmMrM02zhGJD{kp1Uhl!BWUC@95L|yh>37dP>^ibXzKN48(Lb1>%1^+^{yPyZQf%yd1OH!-(zjnI`${4);V+%>??-&;|aaOBfOrx7g*w`Et7F>XE9tI5CU9i?}&0;<6PQfIt_zHsN5!#ePjNx#bS1tdewSMnvQUIPkk1Hss7Jb@gUtwEMl!rJgj8rK=qDCgNP#;#11+@kuR9IkTxc$zgV7#e>Yw|t4yfW2Q(CnZB%Sec&oM$T{C6>_TBeWjUxsjgRj5Ga1JycHx?R23+rB&zx0P~c2z!DEr(UE1!%Sobdf^@u>EqbvkV~7}NG%g06a<6LYHQ@|pO((%^e_)Q_Y(iFef?LeKVbgdRwri?(k5gh?Gc%}&3>?h`bu3QQ@PED|C4rOKeYSK)JQw@wQi88S&I668ZIPqO2~P@T1f{PF)Pr&}W<7QD>P4I*bYbhZsHQ7C5r+)1&=H^C<g0qnecC@*DU4)My$S#1QM`)LOnlLQ3WbZak*z5D|E=p40(^5siPnTeEG;3C-_UDi>IfEgtuxC2wMAk$XfI5C9THjRX)sK%d-)AiQIe$h`_c$!eT|5|{2VdDumtRuYp=CZUq(qjL`1pN(FVT4KPA43h4obH%q4a$#W``JPDd<3Qt|#KB>{C{f_swnEEOJ%qC&CsaRPkl`#Uka)hH!>9NW|<oZq<x@%wfWb)65Kn_$AzmMz;nW;-yC*7AQm$)SjkRlNI^XI^T;Py4`xA?b0EUQMygCi*o@bu&ta6Rj+OP%WhAU)gO~Cdkb=kB0;x00eyG(skfa+xs&e`a-_2pMu*!26^hXTmcq^&%=O6Sx3F05XRRno|x7e6{j`s|LJg$MvN+}iYV}B?de;siJ%Ue{DhDZeGb2F>LBgp3}@O(MU^IRx?K9$j8MU`%V=2-SR$IObQ_SMr$3N88{MD_OE+aOR6Y<6t0k09DP=*JL)(EVcH(zzip7TJICRryzJdp@D}O1>S7_BrVK8Y#SI~4!Fr)$QN6mbROzi!QqO2c=`H@hUL|r?vRp$0%!&-|_%FD&!z?XG$X%K{dY!<VzGADOC<4?0AzR^V%HqPSK))|({%BLyOK6!F00tnO5sajLx@TpPF5WFc9bD4N~W@wncjI}5%>H+nL>XPjpc720HiO+6qWp9p*)baurfQPen{}hilEWe3c@NAO;*s-?x-y}b@Fo;=xOBCvhp@?EQo(arLU(i@vBp2!%;>>;+;`?hO4E}#KT=~N<2pX<>7H6dR0I$+;Ys^WXX=PQ2!xdTu-l;bqqsXfNh{=q@Q2fJF6+z62R1G8h3Yw0zVN`>aM%9ugd!@VJhJrkaUNY3s15tMtEw?oiYe*ws_3}nTzOkRp1D+m!vM+59G$&HDI^qwAKu(fJC81lX`X*gGhE5GhF%aYyIrluk@)gI%UjTFLSFrcQ;WOM}uMzu1h?GSrO9=#;zZqFqyIkoPM<^7VBt(OYwpg_ZlZ*Jun??Txbv5ZLy{fSF<90E+rN?MM=}W)?gAEp@bRkBLZ@yaa5wj(RPY<E)Eb%Uki5cg0%W0q@6myCkORq$+BMAZ`fRw53R=)6Fv))LKg%FA`*d2<z?f!gK@h#Hy+ntO(xUvKRh{P_f?N|zVwejs$s*U(+J#T{2<STqvp%!A8K7bu=we%tyc^DTQ=B^qtfR;jQ%TkFa5xT8eUe&O+foKg|k4NtG(OVY%)aXl+PpxILZ+&!0$RM*j4AL8?zT7KG@|<x{zC6`@;TjbZ++CV>A0M$`UOonW{`Epg&Wiaw2FxFq)lEGbBm)n-eU|N6c>g7x7(99;^a_&TV744h2lRaLCo!x<C*Qhpl_lk$NO(_5zmbi`1f5r&lQ9F7%rF^Bo+gE!taHhm%W7-;A6R0BS9|ynhVn_N-~!wr>OANP;9ef%%BTnu!nhlqRS8bE`XCQKx}!K$mfpcR>75utZv8GpKMD(1r61|IQY!_Lyf^qfp_nk2<h)rmZ{cUC<}MArE)>6&Ex^9XmeIV-ZVMFX+__Ek&P2p+_nryUdB4a!!C@4PDE#MpFk>}btg>h`WSj%kAn}obzI{SL6sW(JjbZV&?_EDNvOUwGbgOTFEe}fD-$aeZ0A@9l7hkq@RFP{wRtE2U#pn*9|3c2g%dITHd~Ge@ew(2ZhcisFf__qu6ZOP-L8k|kXxsHlD8$&+N{p5xm`!VGP$UXHv|A|w$)nvNJJyiDlxQtoZk{*{4|zY#zw0Nji)rviv+68!4$=Z17%WMXPPYD$z!=;R$nMS+cB&n;O&2mG10(9`v;OWM%TjFY?QT&qKleJHQ-d5VlG7+YH>L3IZlWrwj|B$BGckQA&{^$VwPro}s#C%G5D%Y&Sj(Xw%l$!ANbV^xrj;dH1LG#y+qU*1kqYI>X8dUs5Eh5#a9?b!WhhHrQv?YVsZtq@th89tYq83?nO~`N^j`ijKf}{z1qwYdG9g4|4nkMe3~1#0v<axB2p<+ovb7_>(<H2*gsTX$MII=B{f<UKUksv*o;KkR0zpcod$FqJFr~#pev^ypffUE9`b*;`SqDUKCSI)F`Qyb)IRKPrx^t|4cHJtDgp@N9O2k6y{AVbndPmq%WDYpCs0nQ3$ed(r$0IuqeFJY8{8jQA(d*hided^Og^X)bDYFk}T9hiue+GutAEDV!?@2_4eshDvY-BTTVd73<mBPjdw;v_+ysouu3<s>WM(9$GQhuhE<SfFKb<?4^ndJ#9FGqfj7#DaOY@nX@!{Sv--s%KukH0W`3sibvIUs*>Stt?h!0a(f^ceAan<%hZ$}?3_ZFPMJ?*_MdYpI9E84!HV$>~PTa=QgxWIQ)*5VEeutFUXYwxBqLVXE$r*BG9g{;w@?YXQ+uy4|bosb{i3DE7I(+*HLN2e@Jw@OarCi^PtPI<Q2v#G=#m^$D+5QYmhkm6sq}>H1M{7h1H^d`Qqv;ATQojB*}Oi$TCUw&HWz+7}Ejy=Jtt+c{z-x|9^lAb|q6-j%v1PT+<Equ3U*HOtP>+qfk4R`n<mE7g|;+A?#hqj;Ph$4jbZDd-CkQ#yU7p8u@OUhg>bw#)yOn~w$l<~@&sa!R2q?Vp4ZhgZ{hdx1usMVHOS60d>V*mB38X+r~+hNT=kay-l79%wX3#5^JoNn!x6LeLXy9iVofk^lpKL1q?|zc{4K|32Q50f=+c%fUem@oBHbh8?^M7Yxcw8p{zU^raq0u{A7;Hb{<?imfr0a6-u&bZ=yrRuu$T7l=7Iau#?XV2BqYhbj6{qCZY~4>+3gA@~K3A-0elR{5c{QdSZTQy{h;N1Coq49i2t>n_leVkJY-Q3O<n4d1|}a#~UY2x8rqei0(8Pqr2=mq=J##Z#a}yXvXcpAX$I4k4i@h*r6o7!HKw^EA_|q#3|5iKO}am)G-8ggZ!*vg!uQWgok-NC;tzdw|=4C_&isx|ab<#EDVVVB0(^;vgVThoF$2Lh4MZAPY|v=OhAG2~3A&j=OEpNH<;-8L~>)TfwG~Nf1EuzD0AfCI3EgV6I|CTjO9X8+|I?ZqE<6$ig-sHv@{q!5?(+G0O)LCkn*n+~B$`r?K}jcG44npaU5aX-mrljPnfz-}&u0f-r7n=17^alS;k3u99^UMu+8*8>MIlfp5e&o)-=7LgrbFI&gq1iD5lzLmMr}<gh2+(m48~>aV+T#{^<J?ebN7#p-P@Rt+MIr9sL>$@s>^`FujO&_Qf!?+C*v)w^Z92Sg(FivZXyH$XEH+Ek13hup{i7veLzHGrPW$b#=fWXwvCMh0Mp2#HjLD$ZD|KrC1OG#}p>dT<|hZ9bUL>$)srayr0E8i>A<+;bfmoAEINur|2g!YxJ9pAmmhH5cfSrRcn!ySGRmgjJG}EiI1K=Gc4Y52EBLlihYrINRi^EI5pYtXmt%O~xtU?#e;L==%tV)2vYSn&3@$GZG<c;mVs@Fptd!jI-)YmC0ZZ;y6Sr+_z1QnV9fol{LoP*migOCc}egc;GwK^M!p@<aKFqQyW8G(Xd%2%RgO>zQr!?+8j_?itLP|aqlJTMQ?8);C4f2$(Bl<`9@}0iA;2%yppJR%t$iB;#T0plH~rl17+txQYx%b$0r$*C%H#p(Hu3In7c2ZeP$`$w73ZApT-nigv4gaOygXKeCv4mG~k=TQb*mVGw?Vdxf0{k48JDwWWzi*#1WHN)ke2JA*ju=mW&$!0LzB#cSA?Nj$?kVcN=H@(h&A!GkaTHxcib>a|*zXD>h@>0t6)I*r?)T%;=QK3%SPf<$#8*|4TfsXtQ;!l0F&Nu0-mJXAOUpE`;4Thm7c+Pi<F68=A%W=NnoX;fuzus*sGZ)*Sj7T{YmU#p53(0i@pnYUC&-IWVavIglg_3=9mwfU;vBS*P(Z9{+!8H2C>{%0YlU6%Nt2)*1jzxRjKXl)3E^NyrYKA7-TJ7zRKBNCH&?uC5}If(xT}bS!iEn&=%%H5n02d~}0d7I@`_6l~LKq_v8(4f~omyj!%GU!w|>t}RuIV{INXp;8smOg3cm^<?bYN};-SdFoU>Di3B6CmPRY6)&`?!0MU}xyU4{F19s(D%#$ee&#k%$PKt5f?7cVG35rs4R#ysLSkTGVCYBaX$B`(SNV1-lm1$DG8|1NDsKiv<9`$oFb&B-h6~R_K|#cY0-zv5h6X}JQp%X{z^qLOlTmT_z~Lj(Yo^hgxO`l5fgvn;VH_~C##tVyj^%<AIS(ggH0Kdn9_d1)aWWP<85P=4ctl)0QikW*u%UqG0lWCfutb0Yi-?a9sUrh<*~5eg3myeBbYQ+p<$(qbb-)71<&v=XNee)*Fh`383Jr|sBjfSl!O~K0#B3Jct$gQ0#6W=1cr-pBHZMf=8hAXQk+Jyspi<=0;Dhse4}H;3+g<(i@)z+Is{69%TZzlpKhGU;t;7E7#if6Intr?ft98x!aMPdNS1M-WC9Avl(q{ZS{7(0U`MB(PYnT6Ge?E7{wQHD*ovO?4>e%^9`&TDwVy{Ex=he2lnCXt!pYHzan9a@Cp1N3nscZ9Tq9f<w>R-Ie3w<#W|MD)AA1__onNwG)rynxnp(`>gu5Hd^-L<%Wb0xp$%Jzkx=)0Ht{m<%{os7wSddd2)?1_!+iFbGCr;f;&jJ}q8bA57G$nXG$4iQj<qHFT%y9i4Xx!S6?x{>dR2yu?1;CU1TjS}@mzQt@j%j-_>mN(w&wF{^fc2lS$O7waWpKE%@@26S47%#%HWZL@y9hXvoS&U4Ib$|wQ4aAHc<HhI-FE0z(_D;1erCilbME2y_IQIGL49BK~4n7wwOhZyClS#t6q&MO5f@_mgDcgRlR+*~pG1anf$E{>HCqk46^*YrBhuX!(;)B~m>hQ3;%L`$@Dqtv}mfhxO$D33pC|TD@o+pV0kOmkyk4Q`J@*FYeHT!AAMuU8I2f#*iXbG>K`;DZpnu_BY4LPi9&Pm*g#$S2s_0%Crq!MgyDUnWea=d()Y^iaiZ^DDMM{9+LT5Ok<^I%uJ;v{p~=v0?<jQVn`h^Jc1yWe+}s`&P}_pd3D9!9hzEI|$qR7=Ofp-*{>LrJ~F*7c2TYo!pD-hKQ}pLRCulQT{F%1?^5@+veKT-Yqu$KyTkZFNl5Cw`d-9h-A7i_vhN3mmPwo5s(?_x;y;M_*{)l+&Wb<jcceo*ED{D=+?IG$K|ZE~?{h9uRCEEFBNS07)2T!H44c2*JC&&LvV}U6gX5L&RfYQITxpaVjp(+1O~F4GM}2ym;(#Q2;A^Kok*|r&ISV-Ae?>ib$v$2Z6hDBrL22S&GF=iwrY~@6%n(zU}8h189LssH9w%$83fr#~(SkM)M8gMO$P?q<~A!36)wb9W;DA7M{!Q<Ml0#GRpONX_xIrn_E)n)fgSWT}#aB7DgoIZ9Gew0|(a8!Q6z@fzii+j*e#nq=Urua_z+J7&Wxd3sT4_O4)q{7ORtDD?luyfJC%^`}30`m-HA-p!EBrKrXReXlnjVu43|R+Aa*M({twH;097yuG&MDiHNppyLu}!JQG3^kocTP_&1RryUc9t_>aH3Q6=4cOBI4`sp*KRRDE@QTDHMx8ZMRh7p?S6z6mFz2L9Z>$kb>TRWZudC{c<^G(0UV8AelzD3c5}8HprRzBq-NASf*$d6lfs0;y0!NJ(g4)hg;W3_!|VI6={9DBr1*Y%|JXm5>AiT5X0{BY(+GoU%|(_@Rv?P()eG{`i$|NiXQ5gd|LXn4y=XR(e(TU88?*2#Pq;RXUnYMia4Lx$KzUdJS*dCu+v`x2~FNYV=)fGFbcE$!Gj?9MfGHxz{tyVoPt&`9DN<bxjE4@TV-jPd@705P|q$(MXB5jy`(Nr70{Gznn9YQXjgntNiWVi>SUp;($Sg5<$YC0fPt-g#sZ01PGJ}5(W|=Kv+<~0to~Y2mpaVlnD$LNFYE1Ja`Z}kYKPNf&mdA12|v+ff!7HATWV}1PBlU5@<mI5DuV77(f#V7J&o~Bpg6^@E{^U0%<@|4<wKPBp?Wb2oMNDk)XdyyOn>tBeR-CO|@5<jm61|-*&met<Sm7XxzD7w(B|Hx^A;hq{W<i9ldMNfovl`AM`<YR^P29UUz%?Ys}4ueuBu(S#pxR>l)9~Ud&X!*wOLWa>?&mhxKW=peI-5-I3$!?`4d4$h@QYcqm=%ZrA|^l9FOj?AXYO-58>Dc7EqhHJy+y_7*ZUV0)MrQK=?9PKr1dkiw||VKI*h5B_wJkaSh<CIy9Fxcbp`UHL6;Hwz_WqC3{gt<>4|(H9eUGWWpjCF5dZq-Wtvj(D}2Ev8MrZ*R#~Je=KYJR<F=TE~p9`W5r_IP9MBR5nM%&YHE){)-S3FJw+TiGHFK<+u#(>YjeD2(yCOs2)|lZewbu?klS*O?1Yxv6D<)Oo*p$IKNKQ_FR)=Fs9*ydb`it60U3*y7jJerFXs7NgGTbUve;dkIlV(*!Zx`&8n6AYf5c(4(7H`ojY~yf^^c`>AH@mg{-^0?H)xs;eHK2jkMSLi~D`JrWyTtw$a$w%OmG^bL|MnH7X(|ja1N9hgiYSG~GTv4}3!Jr!ens;?w<5Ic61%^;&aTPkV89wNo3+un`vX_XiT6U$3*KhRmr;7u9`oV5-F)4!*SQONF61MRybig#j4_%{`9800RoHUwvKb<%ZJrcB042YfoxD)uVVU4+aAQBeHsy%CS&jejNo)q-A%_9@-u|FUuWgVz964W}anIzf8@#uzc?#x%xUX3M>wQJb*|bfC8CFkg(=`E>zDVL?o%{E4~j$MO3VuCX^JcU^4b$ZaO1`st!=R;z~(QYit}(Pr?ESDBbR!rDL8V#lbmq3A>2XWJDfJIAO8%817>k5qB1N7Zv~%@F;j53QJz%%)XGSS9p2%Vvi~ki9#!K=$qmQ-CwjgD@kEwr~{Nzs5Es-m9Z-jBtZxBKmZsTl*!})aWEXv0yXVB6e3Dh3y>qUKq=5PP^X-6fRMnz00aOO01yBq`3)PvG3+j(M_c%t2~{_-M%#0y?wZ6EUnv*9+5%=S8Xt%)^S|VoYJfZ(qyVadNV3{J4&>8-VE>uHtOD1Ei004(pUv%}coNM(uS2YAB7)Hh{=;mfo(P}KLGI_=M08B7K|YIYKY3H!yn|F$>B`&u5CK2(z*HdUF!22`b7pY6zz@-GKgMa1-62UyDsuuF=~V&+JgS)9%-HC|8ygvF^!fpX)M1Fi@imp?4MUIT*AK*FUE<F_@&dC`^T<f6r!Zt`QXw>+U>O)hxJGy64!hC%I{0hA?biJyisWo)EC>K(c+qcHLZ|{g%qj~3Y6thGSgku5c5`30ocB%fa$rK|W>k4ukbuX#2bvA7knVH2TB;G#mN>zwu12X#jqh4$5MddLQdH>X$c5k3`OYlGq7QBe^97vR#YTxppB`#OH2dz(mjDg&lYPAdmwcw8X*`kkXjX}{zJzo`$#E0(Klx7;A-9I3jv7w*#k&TYi^nGiy->FhICOu(MAjod%W+R|QZvAmz<QQ`M#zRuvFFlPa5ScD%sEj5$07%1S5lWG)z4-}m9@fu@DLTOskc&)U=Q8pS(G#f5>~}8X+mJUCLBVy;R0y3nt3-W8F_?gRfZoew)o(Es4(6_uQ`wV%x2}_eI>QE%;K&mlidT3+Q8A00V#UW11Ec35_U!4UinU3!wyMrN~C2t<kH%oGPTAvG+T+*=g|5H^U>9=k~7urR{)&C>)jBCG{IJqo#KiF^AZITFwwh2vSFu%<8=p{#oyy^v-rRl3hyR1YjXFM{S$Y+o0^g4?ZfMar!-Rbs*=we2vbur<vna8*#-BfD?Lwzy%`6sg56OqO7uQ9j<c*fTUnA`PXGHJ6(b@8+(~6L%^asuv!t>_gF5w^^Teii4hRN-Kpy&D|Gq>pAil6`i;uC5e-91()%hD1Z*QY#MJ*y8@iWr_QN?opOJFFGWQkenfx7lp%6?N~C#BqE$Z>^yb$@aA?9*>ts5|zIxWWiEIs+|<<U@K*s>AOFV^nQ(65M#WiyA}KQH#?41^%?9LC$6T$Kk~oD^X>9qK=)53+Zylqg&@s5ogX1+F4nG61lt$XVy%gXi6Uk_eD~+Mw;3SD+I^@#bfTgz#Rbs=-|lVF))+rWOS~&8cx>XH<(B$-xnZnmjWWz7pNN0O|yg_&Mz6L!qAbUDdccUvA#{_8mVBAuxKOxv6#(`Ze<E5PCi*Ssftu#<i@)uV9el59u$Bv3J~c<*(9-{7CJB$a9rmD1`LhvTp-mNv38i*zwa{4c);46@@cW*)INMN=Mkb2%GnEmktZ1J<Jtt>0Cmi(-bIR$fg{&8+Malrp#XQ(y^d^*-U7{2ISD)eRZwT~RY_ri7RK0LS1`i{ZEw0>FAI0i&*{rYTVvsWEYPklnK#+hvmUK6QcTj@a9xs@v*ePEHMWqkT`JPXmg7~AF+uqk(+J+bjl`k&+?d{$3W>DjZN#Rk#cM*gVz<yRchozsXoh{We!5EM^$<!9O1-9R5+8VmBXG87T&5tFRqp|$Q7)3_$cnPc*MTCt+MItiDA2HZM19rJ9V$}Ea!JX;g%Z2w4Q5E14b@S#Wh={X=N$+V7>TG{$Oz(8XsrK$zLQIph@q7TL=NtMwPO%I=J#%ucqFs`V67k#NPf%C&cczSEd9iP8JhP2_kidx%8KOMw@6;Ww00QcVaSow--eq4^kXEF0bkf2tF$jACRb}StTO^zzs^IiXHt~T2+5p}1(l5uZ3(jIDblX@A+`>qLtsj;zbjFJ@_?w?2YJ_PZ~i`5Y8(yh7#p1Bu6>Z3c_Z_1w8Mvkk{awSOO>LcHO4tHM(1T3RU}ZZ@Ko>Nbt(`FRXH#AQR@vebCmqy&3O^LuM2<*Unckz7&HYHk~g=tt)LaVK8wF3nyer~rDeIT3Sx&ePv3@7cI}(nD3BgM9PF`yQK_Sb;ijJbY+6YIcq*MXhI>@mJI9CxmWiT5-8YFSX5|@W=k2SB)`1_3N$K9>I(``X!B{ND-%~g1Xs-Mk+{7Y2kW*33kQ%H>_RObEWe&PB>SKli=wm0zX-asLYfEh8EHUqD4F(NfRHRY;8somqKR{<{FJcaMrEM<_Ie5=lJ>$3aW%7^9&k`@OVm;{j+%cx;PY@<m<E>tBa%ajhvteNEXV6BN>II2Q2{{f2+E9d0P%k*A>>8>q_LVZ*CeK#+*6{|WX-FKkGQ`THLYj1(gu<U#KnRiMd*)t9C7C{>h$avUeRA!I`yUjvG+0r7Q5-Xb;aE^`Fs5EywINSiZtj314SbU5q1wqEKVXD~KPvm*+MbC9R!2;|ckBP1d9PEl%}|rcSa0l$a>vx#S7aMSQT~#9MYAZ>*+%>xqQd*b8lVVH>S<2|=hiGt04cNfRNay_13wGh6RiT-+=YXr5#?H)A{!)%fuPCuC#&-uyl#oXOT@Wk?{yW3a$oZMOSj@cTR&eKdH(?e1{z-cV|CrbyiXN#0r8O~7Dj?}=!*iZs}{7h$m9XgMmkNC92D-BRLy&iei=wDBID8_2>ywnBR^cIjmY}^F@Hh20D4!O5CUQyd`5f%t1?e=eR{#w=7UIoC^{b;0Tw-x&3X=UbwRS`JVoXS^3rd-+HQgd)APH<hHFUY*9kfrpJ0Sv`7KT>j0e^X{+_-kr5(~vT!=UUOT|zYKU|(Ys?PSxA5`=VA<x~uZa%}<gw>hKokibde5r;Cw!|VvrvMaYD(A*&XcABh47Fb4qQ~wNR-uCf3AM9c&DnYWb<tEyUUVz8i&{98;26r$;#~dI=TW#>YO{33{p%af$|*Y0a4t>xMWy7xEu%;uf@agw%f@BvDD;wQNW6R}t527uveAWWgkq;9mG7IXk{F~@D<FzyK&w6a28$qj#wJG#1?(GI`{1FDzxrtq-ShJOiA0WOqL0DpW5YH~KJ7^02@K6=OOjlYI&_L(h&k4OeeD}+s&#4anESr^euROSBQ?;HNdcTM|3u9tj8x)!vI78z;0RWSCENL80AN*(H-{A54cwQvtQV{a-9e}bfhvUjJO-Jl6^bbLYI-jSkbH9lvd3OG0>w{a>a8SpQM=n)!zjA*@TW44=D!Fa=mo0b3#gx%C-sq<HefN|`^_faCO}~NiCsp+088GwJ{g{7bT}E5Nnxp}o~Kj^6g*aWT#0WI8h%|bAOwPBz~MTpfby?)sY*nuuUY(J3zXXSbB-@;$a81C3Dz)@x2DcjC->-qQ+nWz;%YwniD!x4$HQg+<rDWF81vLZwN}?=0lR;eZ;W=OJ|J*N<cb9Vz|MkFPqBkMiEc?xA;~*g$@n~{@)WUn$e*}2ZsFir*#ElNLgsuKBq6o%klZuRKT#m%z~Pe5;<|?xbW)QtjzDzU9`6Ei17VMDCMEvpDe2uz&|9%cT-=@xgXIGQpbnbpQvi4**3u55NXKCWts6_@@Z3THg=--`*V@Hq-(yi6jb!fQ`CA6`>|E?IwH7u~q!)pHf}s5~i=6AemFa5Un5L9ZZma92tp0<SRiAbvsU~=PYRZ<*Yb%%d6F){brZ6}h5^o^fNd^-FT#+&H2Y8~-dwkxtTv13<7%4-Spcv==w3)JHp!^tEg7w2p^GsBj&UF%nlrs(e>^(#%wb!Z9_~bHfdfNZ|CxtLyZj2pyMG%9z5=<-1UzcFpB0~{@KPEG~8ek+l=h%cWy-&ZTgWXX=(iwZearR|nx`J{yOD7?myAqIMQXU9xAM+IvYP}*bty?Sx@MfZq1phL@v()}fy-!F0rwW5BlMevGg%j7f3AvFTl66Ua%kv4#a)|lhV{nxx7FPr0bKJi+k(S-d>NH?a1vvyj6|j{!iDDx!r;$B}$!QJ*g&4@rm^DH(sFaP<V+5n0ssZNc<(~B)tLpT{+l(zfQDVz^D2ERh(+L!RI+_QfG%{hv2y$ja)W}QV%BuS`P*``OTkKwKs?7j0=d$tiU5v}%1G6dDs!Y8I5rROXQqh`q@-FEY$hHOPf;{XUQ|{Bv@=*O>a}%yh(a($xsajC}tm;=Lvy!Me$dC)g7VKzbjIrk3d^M3v8y|aul`GpLMy$qf@Rox<^Ef$6SeQdZ569DHhURV}>K|!X?-@?IhQ3m4>{7gXM3<@d)H=Vhwq&a_1E;c8(@u)wdC;pqosYT!>T^?_k@ir5z;E{mKe&?-m-;o8Km-O9`r3%F(;Z)&H<#>6kjV)HWo{-tR{R#O=uJ>^+yzJ+UbXv9TJm6-#?8JnPuAvd5Y^N^vEDs7vG)oc5iI`Vk1xwj$B8X5-P^sJ&KFt97EUud=z7-`a8AF`sDa0D%}S((Ib5D<%pqDR3lB4o6U0<8li?=rvKA91N3dED=}c$Wnn9qVlg;U3_AlY;BI&^HAs-v6ETb_Q;0cs^430ukICu;yYrZ&d-h{U+mf`q)zhX+_nz=NhX5E-h=YAHcpdmLU)Ew0iq79@XNC)gTbCQUM4aDx&ZDnwxXtlGUv{qwWEAl38kF@ZXOQV$@pp$C@KnI4){8`VslgSHTPM*A)Uxx+S;3F+=ggjuXUNNt##jFPMMlT{vv6Oc0s0ei+FdZzIV%cxDs^5ZnA?QOfh4$ZJfYvRyrQwjp#H}m~`|$jh2xdp+nouFrDs4J)qq;J{&yXoT4<zDZ;{6gBKJ>FLoSRj`ti+*#zd}<SGT}B;5hr6`CC<h7t_kRnqskVT5fCHA%qe%mulQ;`mQFZ8a8hvNgmE?qLG?zx-I^2IGJR}GS~x!Hpfn=zQQoWN)pUYbjn_5KU<wIL@?BjHh-lQvz%rIn8f&bk86hPNucTia%lb^-3mz3L=>$UIeW8G{jZ0NbXW}{3v}2>4CI&B`ZRdb@0@oU~jbcgm?pwlfbs+4`9-fcK9Ji&-QW|LfU!L|AauC31X3bGnJ9k{8qbTqs>a)0;ArTXA4UFPkcnWkoyx|9~$MIIH4|MJqHzNII*PIP5aNsd6CV@9*#H_)6DRFUt4KP)#l3zR!Y-Srux_}AGaNah;Ab|GoHtBXi>(DS5I5(Z<wUe`{_n&%^jg9IX(It=>zh8!CHVwk!C2KHdD?Z9i(YOH;^MBx=?rhtQCG8t|1)Ibb8j(`F@T}ZHa}F_5L4X8xcpujHV8&Ul9jfI;smpft)A-b_ENb^L`Uv%H5iHP0(%B;p-?4kjGoR*{G~4n+omKa?Iub4c(37cnxC$!xIQ1bpm495^81BkfPn}4;L>VjgsN&j!1q9u4!tk<DR8t=pp<=voq9Pv`;scLzdi;Rx^>XZPdRU!Qzvjp9xG7|w{H{3=AcLU%2x0{1btUiNkk27uCPH^>16tyEW>eOYk5Myu!F_q14eIeo%>`6{iNyujz=?hDJF*iupLLK>hXiRMYRSRB<&_5~y$IJMVZa3-RZ*Nm-f1L|7d-^bzJV%q?FO0u?$+Jy_JA7n)0$_E43Mbf>v<PXcRwQF*RT!FK36QAIJNsrn6c~%cOxu`KRId6THlte{L`UVvysREiX@dA9RmW6u;nXiXflo^a;!}~Z385c2&;FBSp5K3L7YVnFpO0l!ZXU<8BChS;^SeEgrk=Fg4W9>w1h;;ofo7^P7=RjEqMbPkc3!S#??_9YxdFN_q4jL(jP2vJ0f6~YgcnpW;jDr61!#^%PiHuS2@sWRx<WC^#hgZ%sDvjd~vbD{^8V8d%CR9eIXe*d&8Sk@<wVOJtZ2$(6iG~*2zT;Oo-Gw{)C&xE~7Hh8+AmlJ)5fmv89Q6EOCt{L~@x)zTGE&Mm%xf7fE|C;7kE}Gll~4-GA%v9UNchoL70l8AlLos;jfHZav7}_N`_Iz4G#OKt+HJFz0^zFUMM6Cur}NjeqQGiIbz)0b0lZ=3F!D!v)Lo8Uw9&1eYsfkSH|GRgK$x_Q2GFn-S<KR5xvX2X#=|<OK*oin1TxCb`$`b%#EhX&R=gcPbFP_T-U3ug)`SFv@Xc$MV1SjKy}54K{h|ZIbLNu8Vr%Wh+$e_t+>v=O9C@_|^4sPwM+0HAweWXpt>QKWI^DcU>z$=vw+W%lO-FI>4+WY+)DQ@;X{K1-IMb=#S`Pfu2!Jg7Sz6H_!<of0zrnqtu#qhcQy$Y7a5|kcsI=gQ8%IOV8ni1#}P-r}&>OaU=FcX+qS<vn6imUD{bY(NkPbz9@fy7p>X&1Q%+RoHYOB)^FG4M8YnYGzU%_2F?aoSQ@WB=bFa$k%Tj$7fcG)->fkWX)f5neQr`|@5Iu<<7^p6Sxyp)ngt0+RdV|A%9z|J7mT-$r8-`k2XGB}?SmPBQ@m{;?$a3MQO9!VD__sNa!|VF?WkwM_Q2<)+;dp=A_19}6ogG=IBaNm1_{?;`?CS8S!`Y{fnbaA8&(y-#iaTp=A2Bn9(sYpN5po+A)(UfowmuJ#62+BA!uWhC7a)G_}c&x1QP;15YMaQNFCQ%uaf$GBz+HKp-83CQnI_)#%vnaI-SACaHkILTHJC~Q>5M47LEpiH)go(_a;kP>>0O^OGt||7aJ=uqETu6b1{38r6(JDllDv-V^><-F}XjgQilKaSAXBN?Fwp+RBOTyx3!W&MI?%8C~ZHTBCuK~6S5Al=A+O47sy5LMHmei1Q{_#NAr|6$;A)u#MEUFj0Ec@X&x}yu19QOt^m*-a4m%;jm~H`U;sktPcgBvQp?olkZ*;HMg;6DMarK+lv$nbOFE=<jI6xpq_x|GKIo=8s}ve#4EW0sZ#9jec(CfGm|&NLv)m6Q3ie<Uhl=LkWgFp_b!<vWj+q5#LBaD=bYt+J*h2XYdw1D=<-v1vH}LMS#Fsbcr1T9px^mP{c%bG83ekIA>JbCP;R{L->S(~}+PM}$MKysR%sDFHCsg_PPEzg|Q<k>N-xlBMEmV9-J;G5SG8(1^?4s$*s>jogsw+|*TyTb3=b%){P6;mkKSm!LXeq3_9$8aP4LrntGs7v@pggJ_i_?Si%wao&{gpGOh^|OSQYG|_+#4v?_8uN@UBW&#qx@7}8%`qaA{=kDh-|ec41EnlqoF+;_Tb7TqLs|z7+O+s1@x+|Ib%hPt;>&r??ZfAN`w#O4=L%g+Ls#`WSg;o@WWe6-wVlF7f2I=*s1`rY6bjSwVp_Ugq*fi#O0Abc#e6Z5);&qb324m-mwfIWd@QyK-B&NRMsCLNfM^W=H7mQ{ivWemm!W=j4eP_4Pg5ERvUox#?m}d8W84xW+JF6-g*`ebswr_^G{ECp~t;lut55GyS{gDtHgenbF&wQqy+mMZcjP8T+h=!w`Fi(y>SWl$j@*c0AxG-YO+A<IDVAT5rJ_Hsi3ggWN+K;heOd<2gO)9dHl^mI6Y;(TW&;%sql!=Bd=Rn4fA2jq{{G_toA|ycKZsUBCiFx$$cHL4tp%i1x$co(l2&-3W);A18lHW<Af!1<8(PD3%7Df=lSnfy!xQOIr-4$v9Utu&&jDv>71kOvqV6yDkAE>*0fULk;H=ZKzbXSEz|Crz_`e?kjG|Pwj0ITo}7;O0eL6_EI>ig>G4=#xnOMW@8WDMI;;9aRM=gi<$n{NS#6nm!b*ncz4sHNDW{z#`}$_SLThUvKYN3oDj`Rv_+rAct7%h2Y?j~9f&}xvo4^fZTVTRu#)+QZgG)1f6(gN&U&`zUH*|(TjRaV$(MA}F?>0JyN1kIoky$iPk>Zj{HW%w~d(#KX!y=#+7?e08XH_|Gr=@pM&cY=*do&jJf8eOC4HPA|`kJLX$FO>%txVmf1~Gb8xE@?ZjI&b4`9zKuIzZ`ZR5k+x&E^OvP%4)XfZau@c$?&urqQQBYVH!Yy>!u0sj+dmu2{VG0Aju<smCKvj>3kIC`)=qpZkbKNd4OPu6TEG&tSb0kD9hC8oiA0VYRNr6eF_BmWWd^hY*wNR@IBSegm7XfB!X&FQkKML`nZ(1gRRm*ai6c;S95+*|%A8U7Qr!CKtqe4%ZL-q>5qwRZ-6N+42<@EioFSR#00RIf$pi{P64qY7ACqH~`t%@@WOy0XiiF&d8ych*5iay_?g<APiDr`Tc=M*KoIM9P2fCs&b}14m<%={MQSH;zYg(i+pmjt+z6(mZO^Oaf-4b8|dnIWa_?s6Y^>7ylO8Me3y_mA$z~TZGY8oiqyt)Ee%<I@|JO{pgH)7CX#q<de)kcAKW33G<s_J!Psz}j&RC=&69u8F<yOAd}1=6=Wjv$@Z>#f*YU4B8M}i*gs3=M$-nlq{Oq{Il4c391IzwdLUMDu_tH+ptuC&AF>;0-ATdjmK13c-fI>C0NAkflkG(*~Uw*S*oB93Kc<sD>OH7hUdWkyLXc1ZEjz&40<9Du-B-=kgz$42c3_Q3p?}kRs2@>B*6n|gX?^fDA#xc`&SXDIZLk6IHaLRK)^MGr>ZvI}H&R!xG?LGIU&rTzkjXVtY!&P%I2~ZLeB80*km^Ko3<c6uKxmg&RWW5n29ZDggKbnFh8$ANu+&}{CL|H#z3tS=E@UBA|6}Lo$p&eK6EBP2}yrY|&`*h^@x?CfBR3X+zm|jJu&eP1jZ}rO5i_tSCZJJ6JtA-5e%{s;hPohSSAG!^SCd$t(3G^EY)~4M@+GtVjSxD^Xh9c@0anH!H8@`Tj_rrw}f4^aIT-JY^?1d;|-dlZ)S{gFB)JmXEhrT~tVOqk|3czHJ&j}k7WGa%%+t9_wa$!fM=*8ihp2ExB^w5zCz5El<m{~_RNK!Fm@C}+UBJopM?7I!L717AH(9CZm<2v|Yph}@})>6tdTi#YP1s(p}te$xVnpO-=oNfsx4h;$69cUa^gSA84MeaDH*85}4%&r}ht9Xi3X3yuU(ic%!!ksnWk-fB@!Q~ksO|XFaJ%?tagwm&F(cMU0J3Tg4o0pPR?K~wF!(nCIrMG@1{l{dvhbL-VEcWg{r4LBwl;DsI9SRFOuH+O={8wXqtlrUFg5f&g#DTLFR0o_$n}02n5pa5;IpM#m?g^M`#xF5IB<eotTZ+x(jEpF6doq$6dyFAQM1X!Lpa@4f`No^W;YMkcar{I;k=6Az<7x{=oxv2xl?cQPIR;(yNn93;Sp`|mGNqtk510tH5^qS)(JuUB2f0SM-*kHV{+sOJ0LQ!jovjI=TlNll{BR+k3UC|<Zli;G3CQ5>@Wg-C6OMlU7GZ&DV$&7Qt?v&KxbAijzm=8Pi6~)TwUF4<!8xxV$dpjRlLkhlvLTVmxo<8A8z&%^SV6JSI3)s^))5Ih`=~iDyTKl0oq{<RPR<!#!+{(I2Jgd#eF9OGdutO9^jlFw(O0T^UT;9nj7o7VY!PI0ox>6BLaq9cZhM@kU$2=68BMVA1U}~%*00Hh`;VwUx5HKmk_s6s$Cq7z+McamZ%+o~sO#AvbwQhD`ENoeat1hZfn$5|xp_<8OgO=z&67ev8q6=5Gj#rc!-mL%G4XQ|4>QS5z)b@au*LeFzCQ_b;L<rn@2pjix;4A~!J>uAtSZM@DyW|@lpWTlO6)|9z@_+1AiZTib?=Z*xg`Of-RGl@vBL$mdfxy<z~234iOQ1qR4Npz07^7^6SFWogi3GGI64m2%_T7|_R!eI$+8VXP;!f*l!JTJp&6r&SO)n&=0*G^JSC9;QPJ#O7s1Eip0W`aTrXpZDkXmO))hg+8eny26_%fnHDk5*E)Q~<S3Y&qA%R2?uvRo3%I#a46>rY(hdps+iE@N8!Fh~T8JlSw7tbKZ^ZJ3r`>9PzL=ahX!4&;gWcY)2>D1YlEn&HgapN4U#mWFf7zt<sy%AYGgo7adlnTuPL2)spirypM0=p0>mwLsN>?hH^!Ph6*bzon-$61vO>j*Qd80o>GML$1DBx}*U?&6<s>)gv++oz-~HV}aTDO;=>qgE{lI(HoVhlSc)`ZA|kM%romna;Hb7zG!@+`^tuVu%JSo{ew<*?OR=g~83@n!G~UsH`HFl6N+8w18Gq+za^2gLck=sWUVZVL6eAf{KH|F2{tw(tk=o!V}s+YIkEr$;4Lgv;Yti3bBLNK8mUG`f;^!lQ*YGaJw+0y<YIM`|>Oj8L_H*z{Bh2Odac8tUg}qLR5+?ty1BeIoRoW5aywVhVSkO+XxW>H>F#mlh=?8skWwoLm@`Qea+BX0g6ZA)327}A#NcEFf4I(Fr7PO^!WkAXHzmoGnvvKs&k>i;SOux^7O&?2*j~m<hZ4_ca<paQFKI%qBP*BCnC=DKlY7Iu4rgjXGyux#Mq`B7x?HV1}Jqrj>UmZe}V~vAj!cPc$ke?chr>NyLs8+%scNDvI#?5Bd)PTxCEEd62`9Jiq1?lLYGhx_rC+uPFB{jc`>whhuLx8qNyZ~(0q@gmvHrdagM|O2Oh4s4C`r0ct!C@ZiM1dT6>)=WY8|ohJ^z@6$#)`RPD{N{<2&Mg>{@3_3j%l>;Mjx2H<hw+!$U2BP;?&{Mef5gU0=aEcOiE@=6u;iJEG>YdaFxH$^HE$DhvC418l9rKnSlTi|&Oug01~EG-v~(Yp@42ooVa6e-0qkj}_TqbdJ9;uVoLjcHu9+e6~jyPX*?lT{<){PHfS&(e>JS3iP(SY(np7~(qWMY7e71N38qkj|GX3^>uI&3q;+>VvCoH|&<6Ei<a2sUR<eZN=K;J`q69fk(A}sM~vD5LcM$sov_@0oB<Xu=xy%v=hk`-K9UF;&hp6Y$`Np5>>pt6<YMUrr)Le#=T+roZx1xE@f5wnqe%m)na;6p4$p*)Tog#@QTG-?Z|<KHC2vPFN7`j74|uaPB6|Jq_E$F76n_T3KtdV4!yT*V5ox;A~Y%b>h?Y{TaEHTpDZ2bq%V@90Uir;Y)-eGX>==rxEeW0JF4$zAQXB+*|WeU#uB1+_sR@U+qeZ~Q_6I#suHnP=UHXF=%u=i8qY!_FzOr_WN5WuRq<uG{V|x6CUTA)V;I(^tfoPQyV3P*kZds`I=y@2jQ&B|6I>PSYjrKEvyURtN$(I+O}~%IL*pDsZo#30aNnVzNbDvQez<7yD6LIShN?X<8(959pS?1*{9T@~u-Bz3CN2ZwL0XZ;6sSIpZLDXtc7dPND`yySuUkR}ub2o@v?GK@vtvc}8`70kf_hV5Ia6%#b%uXV`D}~cC3u3&Pl@gQR6=#trZQ;a_#1+ByHlyhKOf%#?~nkBa7c#upmju#-Mqus+vad9L*(r=DYgY;Ji$}Ka=*6(hf$$p^;5*GBL+Mi5J;i7Z?mMkDJvQ*reU@_^p2p|j}Rl-QmSlhSS-7~CZg3&m!LMy+A9^Wp9H@Sc&slX4IXG21f)8ak_pErb>v&W2M{co6d`ILomVCwq3A?dn4!F)m%^enlf3E4*O;2g%ob>KXld0&$fii)x_9*J(wBeoi<lYldgK74MwCMEm~?k~twa_F@kkqe9V^;FYM#X}z;{h`rbE_131UU5sm}w^f>YZI4w`uQ9bo%Ne$EJ^B!4oP0IaaKaV*LtB1;Ek&^N`cbqfXHJL-P(eZ?|rqr?<zcqQ+z&>}b@#RzNK@|rG9K0O%J=PfLp>z8X}qX1&UDnm*9^mI0Mf{eVOt^vMBt)qG<2-qp|iD^*Uy)N`a6B9mhx?T%)E!9mWe?Oq2Krjv(l%XdAp>&_PG;zoy2Ej^YJd#|V7PuuQUw7pW*~K8*JHxH#Fy!~CSo8W+jg=&i6h8miek!Do8%nuoSO}hmS^Y4gWefGrq!40&_eHU<ZUkO&K!;e9nww!JxlBwu;<in%Ty)6ea+;5MDU_Zz!>@pGtbVp$^>4P+a3IBH*{>xku~65xjRZtB;AW^?Z9ORY{0D#z*!*xpZgHAZEstOS`;|J%ns`c%BXhdym-0RTe9(3r7g&srahocJRLMQtaqVdA&cpV$;X^;!*5SiXS4Z1UrF8R~YNd-7I2;JTbW<$^l&s+7vFP|)*X0ekximy;Olb%}`Jeb5&Lmwkw2Q%&woZ@5?+w8k!9eX~Yc~vk+HSz9vZaR?TyR&Cp#Mj20@q+ziHVp!bEuhT*!D*i1@ksiXeeB$%H%d51Gl>gk6Z#zfanJJR53sRe3nZano{aJ+Q224Ly`@JOd}SOC~Sa(8c9B8!*}f{W1hXXRLGNOH|G9mDaY#jH?AgnHI}I|#4j$BQSm;Wa=MT4#r4l$d+A0o++Z(nT)}F#`($bJs8K@y&7UbP{&NiY-v7`yh$MiZ=-U>l?%|NjDa14Yw(zuoSPachu;x$rs*;=G<xt`VP9BB)3n=?J(4~ECtE+7Ent4u+232(1G>!%(2V<A8Fr+XDoHLnr#AP==mdx1Zp08rrhQVQ@?aMl@SNj{AlfmK5rWU2AIDVf{M>11%*x}H8^wF{I?_DDOgG0>&T5eppC$aHdfWJx^8;hvR_i?Tiz>tLRWsH<|e60?S=H$NSL~^oiGC(kNq^L`%sIqxL5-)TQ!6G45+V{HLKX?EEY)u$IA8Xy7dh15uZ2Q5&t)V!Ki;PADAid`-jFzBsf+W0rd$svXu00{S?2D@r0YD=769CDzE*XC;trI2Sdjvoqd_l3-j<;|ugyt~eR!z7%o%9)vde1Z8SKiOO&{w>22Pvcz9kaBhPDn!$=*&h<c!ZIa2`{n<VYC>8JGFS>48q{<AIBc5XNyY5``zNhW99h`wgpOrw4y-Ui%d|I&WT?{T;vSOD<!XKg_G>QQvf`C@(Rt+?>E|H$;}4KKnldJ(&t9c9qc~;L-Y?aDC!-FE4crr0b}i^!FCa&r64yaM-1FJTRL`g+WOv!E~`cm%e2Qlt<w2gjux%`da%D8IFSF0!59K2=nb~l{f}d1dk66N%DZ>|I-B>O57j=D?MX%O;qR=+ef4pHuSeh|yMri@O+8kwzp<$4!9EZa+PcGLl5bv7_yrT#_KCS(>xm|0p`p)bF==Ff{y5#ZP6XFhZ0jX5&m@U*_iZAozMQUZ3E4>+pUL-QjTgdDRom6U(#;%kNrbwi45MCqK1R>elP@zOD?&g-Q1;BE7F)jIKbxV^4Hnz^(n~V11wP@BbcnPiGW(CxzA0QZbW}J+4LFPcX{HAROR~a~E*+P&?eS!%K{Jexo%WsO!PBg!)RipE(u&FxQF`kO>rdRQI<dofm2-93JzkD5Fxt=l@Zghhg%O;kiEzSNl1UC))c4bU=21h;UdDK=C}}{84GctJI%t0USlLjr%)InZ^nvEeRL-??ty0*5*9_>=w6JI@8G>mHYN%V4ABZy$<v+DxV;spgXX4VsX{>gWTETy)nN!}VN=yQe1nFm)Fa=qHu<0#TS<t}FJXWi?C)rp8#+I>UzS&j{d~y=O^efJQi~Z?G3aE?PE{Gky7<cuTjM+Req_L$v0T}^5vk_0MRhNkGr*b!j(cm~WP?q3g@nbK>;g+?ArA_Y)Nqx<?RjYWWM{zcCxmh3TbX2kM%S7oBx|7RZYb8bzu*uvNU63yHp#<)D<;VubE)V>bW{z?qfXDfsc@uVKVnGV#*I#9}0~AItR={2ixlpc!fa|;v5GjU0+dxD>GAgn*&#ZvhA7(l@&K8uj4Ur1+Y+-)JRZ;hi)O^}eDH03_KoH%8PZ3L}EN=&gb73^`cqL?dcq|J7WZX+)Igd8LufjPu_-JU2#1e82K_As`E;TA98lXb+psH*oxaD<D__Eb9H)A@-$3Lq?q2Mb)hZvBk?l3mo@G;3p-JC-V8FFUi7l54>Ap2%z@#lvcByz3_SaPI(!0b2z8{C}%XuEvVu&<YCH(iDi8k4?Q!H|{oy}!`Af;>Vab93Z6M!yKJbb1{V!sd3)rU3U1to8HV-R5$SY01HH{8C^N7TeIT3EA+W$Y{h$LNejpw>4Ma1V946XhG4Owrpqm2TTlFIYxrshHz87Gcw@;EJQLe*qlp1hk~4=*jw*P!DdC+HL3czbCssN5AgGnpXOk)AjPWpI76~o)V?(>-&QvHW=B=j=W2#85i}yc%HWjN4Nm|I=B4S#f>q1%A7OEusdB5t&xVkW)65JiR!?X%!ub}ru_Rm_@v#Bigpz`7it|YW@U#rt=ud#>k_Iq`Eq{Yo#Rm<y5ZC!Xf#Lo~Q4gDN`_(BYE<tI=+rZa1!nUt|A3(HCN6%T=TvzsM6KETg0YljB{`}3vvmP>K=Fu&lSVy^*IEBP^1KA)g_o$ix2^-^2%=90-#y}x!2`k72ldPB(9dZ9O6E9nZnUQ|^<jbQqNQGdnIHPH^#N}L>YR{Xvsy}XI38pt}g)~fR1NcDK?EGOmb-~>?)Pp9gS`9Wc1eDk~3vASD$7Lv6hATHNe-oOP{9jB>>i{auURA+hSU}F7c197wMoc*3v&j23Js6O=7gn}Ruy!KTrL!56hH-&m4}7ECZ+w#t0dr&#Soj?;xuIGhNd7ktt(W{As<a1viL|{U%$vJ!KwkQB<0{hMCC>f-;lGxIC5uEP1j)U-q5q9pD-kN5FAb`;25t=qGDcbx38^(negOFR1^Xs5Hq#*>Q&qo0pv*2T<?M$Fac@VUDIh5-h2qkHcbtR{vVUs$>CiPs>Ba-~OGlpla(MmLu!UTSIAyL5?sl|{SQ<0&LM*+&BVy;8iQji~0lbC_0dgN~vtV$F_Z$?sy=f@xK{-0le;Y(+o^oy9$AV(mw+;y&UybM~=3!aW`PnyXyWA!2I4p5hpmE}b$3{86CT3{FJPmO|*Y%{K5J<8XdZB>DmAAhEHD0Sx81&qMTWWx-CPv8%Y=F&?oZ<k}nsdST*EE})VSSYpEr}37m9ajYuxdrU2wSvjNErXq3bNpgRP>0rjfDpB)MxS@ps+<&O-HCUvtwYtsFYVZ5Gwu*?S%gc7O>rv3?Z1S7egboLAKibL9CLn1NOZ}8E<W;EB%yj`O48PoEpUyvAS+R2u~>|^*$eF!yE}K@kdtwV#_Gb(7!Imcz2An86%^08X8&|on1HIh|X@x6Q)&d+sxtW5|C&;O4Y!9NhKCA^kJP(@EAt#BNEwvGfIG8b%;cUssE6H(##Z`C5TGS2xY0F0e0bg%+{!BAywt#7`1@Wph4fA7r9opCq=7wyBSN-V5(VXX3^YT`ZJ~snmHU?5B7+_$gIZnet6J7wKub=@Z4Co95w~ojRqkKX60M28#ii_N%mHb#zz+J<fXGM&;{V1!ztShC2QB?28^&XnLLd+exnb+?T9BMPaFAV%@3C9Preh}B!jO)aF|2uM@A2Ji5Y$y0tB_yq-oE+SWHg9Gn*XoMlw$sdnLQ_0DH*e04?&b))lyhkahg<E|TGmAOios10#9bk4gZ~C`f(RfL^$bz3#oeBnS>zAFLDOOVD9@u!V)*3IH}ga0>BxHf};>Qp%vs<&Tdq8roB)h-_XWym15Gtv8m~J}GAh%IN^l)iRpsC}Z33={=rkEO@O3SdrN*)ep*_9lBNN2XBHH!{aP`Df8fTcsD`t=XHMZW1<9TF@7$#yeLr=TjjG5!zdR;@hSA&*^zmJvFgCU)mp>G2?wI*0qbz)8bCnp)e2wy@?U0S;6$~T-oz<FZ32>+V1ooBxjtdUH~82mNdd4jvs0gBMZk(vQU#2AWbR8_z<bEI!J&q@8+4%`I%<XBF*zdU50CoJY3v-f_i6r79|iK{;!Yk$VG*<>0e^cZzBY}ns#})Bx-N)T=Zz!%>hk7_15*%mMWUFb`8@+tY2P)RyUsw8b{rM><NiHhoHcEf*u0;w+r@k{agnK90uw+=bXSt3lr0~dL5%SMvmG@@E|k5H!hv4U?!K>~Fydqx^Up>Z(Z3KebaVaBgr$w!U{gm|36bcs`g<NM9l;N&2htiqcrOxqae^~V5F=~6ZVD=9R{A*e0*4|3c=)R-J^)XM-yWYKsUc}TcD6hZjZooHmXI=OP4i2{A1FLy1P4I})G?P@kK3P;m#g};xhU!Stl!2(zRSHIAwHjF1^TmQsrkX;i31C8rb-=vng~)i7G2smbjuH+UNE$iaJ7mDOh7k?eN1FwTocMb+<N8j5%GL`)wzn=6bcgur%kZOTr!ci3GLKFAlPh#0RA}gO|7B1@tZfgvwvk5h3IYJe&F&l3_!uPVN;58Ed~<UEH;d<vpT!*Vt}a}gSBC-GWjWSdC1M_{8)QoCBt?!RuG2^Ns?5L$TkfX)98>Z?XZ;n-|<xF=E$qUF@Pz=+XfTPD<vQZD+d=_;UZikmF?&dkATC{C1x;?LHyg$xg4F;N{5B1P?wl$AmVQV9z8x#6=-@0hrKz0Z(-UnJqf`uDd8!>&_<;;b-^*wPkul1Cs+umoLhId%LX6C$<$n2mhyLgJ>vBV4IQeS{Ngx;<^+T|+?@`GJ$iyU3>d@1L#IiLoZ3Tkpg@yxwb1(q(?s}rk(30$I-++i62|x-&<1}Hbd6i6ao712r+C)cy_>9y4Eqs__TUAs$xPJeQS;ncg&hnrbX^|m0D3T3@8>W^m6JqPYfqLTpDNA3O^FhyLB;?n0NJMTYENLIt%7vT)QHVVMrqK_9iM=32Go0cs7(#3+i%K%ESmWN>gEDF4{V6xIz{cE&)faS`x?Szw)Z(#PKpojdk$BJm&riQTloZf{^VubWrm`4?SP+hCz0Q~2u|>JIH^JT$5|Q#rH|iog!iFb$MZf_ocxVypT9)OWpiB4)RCvXaU5JvDb$5=8!jAL<zxLdZh01*QwRMn9n2U+Aey0B6&Kva<1Q3^1F4S(gqsAazbQ*M0Bwlc{Qpk>A8|Ccjxm(@cMNu{A$0x2=r9TZ0009(@xT3*ZskrXrHts_w4{y>&Hw+<e<%TE1fv9f1WO^iD}Bt(v{^NCU0dP@)3*EO|LxbCGVWPx!l(Y5Pu(`QYx$WSOSWlJ*{w{MP}BJ!JJncz%xUW8W=a^Ti5uC0CbJ^J*0cxRs_H0A|1aoto%_?&>RyBJ7vwpVHL*re?6jFZ^;7zN(reX(uk*R*cMMtgS;vrJKc{v$QEmzx5eL*|f*qMa==r^z$|$Hd+Aj|#k;!YP+s?mX;)dkg#SVprCrrPqkJq(ptJ|DcJDum#h#^F;mA67z5F`?&P*jtlbL#pV_It;0BGUhatP||p&dy;j|C~lYm+M>vN_H~AlI?x{=F&C&=V>Z%KvThkrUD2w6%e4Qz#?Y!13PW@ZO#AJ$*U_x61;3LO3INxuMH3nI9XtDS?;x&vaGqTQC=tiKzR_p1o}g_KP$U-?X4;Mk3lBlRdGG`OQq#hxy7n2B8fPbubKV7x2sQIAyPW-RPV$SEVT6>+<hzLo`|4Mq*s-xeZN`qTU}qyeHSzEeT#@yX)pY!HFwhX`(yFKJEVpfrXhnreFMb%I^?RWZO-6+p<B0)-&<>S@IjNx0SP4Fa3GLC0s}a}AbG%miNjGq0}oIfXduFX!x5QilW1<!E(8^d+x(~AltzGn0~{2$6Zimq>8f{)d)XxNTrzL|_j=9wr@M<V82C1_&+Webb`r;E_d12joqPKpe2MeK(NpH#s*!qq6~D6vfmR_<?$pKlE8REEU)EOvK2x60RnvWTcE9BaY=Q2Qimp1?`#p|SBoY7BY>6(8_YFJ2+)OH1aSpnOrms?Hv7|=St2CnY4p7;8P}E8_-ofG>1nmvm;mf9)y2f6H%>lEq>ho73Jb9CE=pV^d<@|s8j(76-b+*KDc5*s>$n5IgbCK56Ae{6>e;IH*@DOnvz>qK%zFX~=Ixl9y)Xy6xQde(ZKYqIpMwIz;%OLkS82_1`%kS2AXU>{evhX{y{{AD{wsD0oXP}Jwo>aE+a&um1IFax7J-vVK*?1I%Na0D8@{WO($V5gJtvNEGP~Q2ZBR%0~_zWX3_1`-M1+8P)PC+4j?@?Ip`@`e)PgnAj<;Qp(mNTVG!|mAZuJ&u+)-iPvibOGsl0uGVWiXUQ_M|BcH+eay7~*SHa7vB=VPIq?L60cZ)DME76+h>meydxC+?IE-dl9cRN6-}^^E;VHp5ZEe{xGsw?>U}tza}e<Z)>%ADTXjfc~i9xDO*FH#?q*OKpO28$>F`lMg`o+KgPZW^Rf0Q<E}4pOj{?X4*44Ew&(7s2NLV__h0fP?4Wyd(gLpfCg|`n)T63#Z|i-?%FGYKrOUfha=$vR`rxp-KBw?ozqY!Twe3FsSIp{~-W;>%L$=%#xRGz>gqymr(1KT~<f^*vC4Xo#^X2csN&ep<MUqiR!9h}P_IF63Rb{fh)y<4k36<Y{TOpNNvm>Wez3m7i{lR>!7R^Ooy8L&=2^+)hmjbQD3ocqET#v?#jgO8~nEjq|_|V<c9O=G$ki#WD-iD7z;KQ3JtAsZ~Gnd=;gaN_>1EwOM=Sk4z!uv=(us|`9EIg=?@j-k|lSZ>Fq6<iEAn78qF7lD6NKDB@Lb$;YkP>1V$(xvn2wsin!HBJ4EZr=O+$2g`QdUTdjEWHw7Yoh0JRk_-^E6Pv;P9XsCV(edh*1EjIU;pKSRhoWlr%InH1rYy%8Ltyu%HORA$6dNy+ou#w2=e}4`T9*WS3ULa9||Volr#A2$o6)yF^69)H)-ejf@9Hrq(DFQYz!~Kpx10H^v9#@j9_CzVGhVJq-}giV9E=rS|j@BP3$9*UvzLaY9pkW5$9Kgb&*j32)3mSbZ=B!3KX7vLdA6=~!aiOqWY0N6Hi*C`R>o3P}<+szC*iG3ApN3)uh>Q(heL;>nd*VK5J6=~yl()qzq<(1gO}0^w+Yh%PLUM@JzKhc*hD1j$K-E|Js8<j~0nb8(rVc;9#-USJszE)WBo1{TOj4Sk)`ZGCy$GUQX(o<y?0x=-0>U+xLNcA7rQEN_CXz0HVF^!c-I>I>nrvs35%9*Zn@bH7fx`D5418pEoQ3iEsJw^o_v<tT37!lntj%6ltSB$B5Ovio)X{-tKNQJZzopei>Y;_N<r*1nZFU46P)VvF1fw`a*(>m>h58IayHHO#kCzT}pYvj+8qQ_~2b$lri9Amc;?86g}0B5(5Ec{e98l7z1BeuTr(ABlK`vf3Si6o2iKfA;-S*Yd}0p`L~E-U(&p`1wE5tj;MEc<$RoYF6Rq;_L3ie5s%6GE<3!-9(`?TZaVcE?vlT&;6Rn-L)znPq#uUzS(*(iULF-!e7McGgLQm{MhxMw|(wy?|bU%wpF*CuhUoErfYz6|Nrdw%G=%Q?5_SVU*gVAnAW@@N%?{MIv~E?`%qWy6a~Lo2NRLvL|_S*?ZSIF7^cX}O-EaQ5;u`d`n8#5po~V9iH}H;ZXGn4#Fh7u{v0Cym~T3D*8VYXZ|?4ITQ!F4G34=Ok7=t|kR6)3M|YbjB1MBkCgN6R$vS>rWw*Y%x^m*s-ML#oxRGY>fDM&ZOITU6!-J^eJy-~*Z7-2%g`2JP>#wP<<rp{MYO=74Qnrz|w-PMmp*A!YrxS5H7S<bC9f}nfOVUIf)uEs$L=+TsX&dR^C~xBU9j~PROu5vj+Yhb#7Vft;h2MKC;H%uKx!Ts5;?O}xz05`)A})D&5!fOY>0ZOuH8I)e_WH4X6LkwYx#D#rZrz>Xfn0rWSBLv_6E^GJrs-Vab<h5_+w>Oc_R9+2N{-_Nwb9%+GLst2Eu_&Tg`!pU7&_%<?{rN(;_Oc$JM8XlxeC5~)hW`XW<?6dQPb2SGaZ>!nZS-P5VlAXd6l-vq>NV;Tz;-MVWjoD0f%!(1PtDId-FHxvWI=I!fYWYsKpM%)7y}qdk*IE%jdt(ae7M;Q1*7iM)0IxRQ=T1_Pu`l>RMZaOq=5YQT2zC26;VSuWwN)|6ua}QrrWC51*|<aN$0G0jnE<s?MEOb{V#X*}F;J%@{g;Fd|mA6!iI4uUu#T&krA4g|OR3^;vZ}B6uS<DJ!#Ou~4SI``NeUU4<)Gh1ANt?XSBXgMBF{Kz3*T&YWxP{RF19l_&ucJgG$<SfK@mF5mHjA^75jCq@A#m>>|TJllSz0w9pUqg06Nl=Z1|C+BDH1QgD{3!i)Vw7(1QMusW`14E2x5DzWU3Rf0RT!g<JcTXrzd5E-ihW*rWYk%#VJ~{z8bg@h_FqdW9{q$jD47vHf$MoGb_GAU-wE)UMVc1uN&;3IF*OVa+0D)aD>K2~AZ8`sKy1r)C+)i##7eCB*JpSgcjsx1#Z{H>W0S^?10SQbrfXePw9bEU^!SC@t{pIb@d8<zzB+Yr5KFfCNP^A0bJC@YhYm`bqO{cxm+x?kA3OaNtC75x~|L*+j5$AUPGG(^e8*652&%M_rRxTAGLW3|rLTcRVkP%~Qz}XY-C+G>YUoLy4oAdX-%j>-=UvD;V*3A8(KPZF4k)1CwAe9_82Kj{h4w_&jbjFs;bLu5RW^z0MioQ8;J1}$={kD)Yag)ftG4rn;k-Y3zYCkn*jgW5EZlVqKmc>oGQM$QU;%-tmO?4m6y4#U9d%2{0{|lQNXKG!}JCM1Dyr)Xjka<D(9BL-lrYmuB5Nf`9WO=yl9RnlUR&UdDny%Up6$rU~`58v`fxkIMa)udYGOGDWV5Oo77ka|StD*9XETDdpYAzQ`^jd;VVdGY*cavYWs8N^x6Lg7#%#1Uw&FRC+dyUh2Ri?d;Fxym_Ld{mKSa!%rTtxZlx+V*eg>d2|EYV1MO-1TgMZ4!7xBGJUy2r_`Eo(CenfhkMXa}lzE&TH*dFR~^uwg$76pB`y|4Ab4Au@S*&f&ZEK75X}%YMySU|4N{fq?`h-W=+$J#1yqh3@h}r`o*QF87%qugCu0J12iG-La<z$v{s{+k2GZjj%|H<9Bu65B*iSZ*D!#l8F%Qaxj{-n$0VNiJm18AV6N$F1drw{+lVot^Ano?&e1r3${(jni-LDX5@tah{9%<4UKEavXF5iCM7u;5+H2M$gpTYIOL4yalYOr@S)Nwm9D^r|6ntPhP5blw_Fr#rwLN>XRG~E8XEoSH_!vKfhe|#kaQ{9o$#b*dC9%@p3{_#EBmZ^Egbq*6(u0n+AcF~>Lv)4DD^`LG8bulf07?-dWDRVdjI-KiJ2*gmooH=k5s!*I<X9rp%9D6DTX3t@zZ0Sc;JLjOiWNR)_v|bXXnev$Y79YFN6}e58C2n->$EVEN{NVpOeW_oayqHFeD{CRSOY<jO0XuO0ux9fFQdv8BDAo5mz-`HNCGUU!q-7p9l;IeI8pzSX^*!YD9aqV5wlq@AbCru}DIbQT3$SL-?`r^wl>x8HJ)IGa6DQIY1gfcYu{DB~L^Fix4eC8xEEMQW7n3m8mPcwAE(USTB}{hkzm*3x$*(WWVtbK1gloi!{$upv#5lNf64YpDwF|f(knRY3AJ!xT-Q)OP9x3J>!3!>mJG9BQ3`ZQV$F+D?R4g6j~E8x<Fz-Ua(x)k0d1G^GsJEiJ|x)h{X$Bt?J!_ojs^oJv1r3D@}Zmybp=w=r}B%1UaM#i{fDt3pKkkOVrp3aZorYv_e6X4T{lwg2kd%Ar`1<RNFu<P&g*=MJM%f0ZkxW_A4|Viv)vc8Az^c!h|SpK1hNzSEVX$Ji=)0=_4aGgQR>&vkOa?i-Mx4p*okha$PzSmyAoMq#*UIGBT2oSeX$!5}DyC0cjQ{Fo}&NbF+yO&t|jPtn5s1CZ0vf!iCeBuuvHV)ukE728d?so|Z{it)n<8LMv%ljGYMT!N!v^r3VWGMPE@7wWuUOnItTY&t|jPJR6y-yO0P2q5;pIT^!<|*nVh0mXauz3Cm;QsR<1YX6c<^N{wYk@^_Dkm6|!cs@D$rI3-($J0Q%`o-(kMUPp~pLL2W#dImwBc!A}`p_>0$*JI6b+TnDX9}}6@I>y;-60Nn?JhJ!bNRXiMh%^mBWl%2;q*PnCq74Zd!Ku<^X)c?~dY22u=5egTXAp{xK@w9eE_07g1~S1Mj;G>+!vT@4TR$=)DN_kHRjv!gCoK#C=u#bJKA`7$nzdsPQu@q6XY0#8I|AZS;E7Mn;DTEX4n0U(@(~Chw4%>(1ujd6#?`7K1u4PAY0JdmLi+Ybhckg`g!C$ifyD4QG%yiR!rAM`1uFCqWC8_T*<5Szu@R{OB6hliRTfjGluhA8uCAz1@ghW3y=eJ%a*$vx=(RkiQ3Z#mV<A4CLubVY4~J7BCmhvF-@zivWRVzl=ww@sI*tQL%yq(q=mKP+0!3no4Lqrl8Y@-QUaL+J1&w>-jqs@vI~vh-k^?b_&)WSK!of(4Y@JTTffOell0(9SNi;ZAf`pX7#OOeRhQ&cd0|Z7v&Ipz1nsdrfV^jA>l%6AogCe8Y6Y5jYP|&or4+eq+4akv_HU_N*VM`(|C6N>oD?%hBNW(ISXy8t#(@Ew;d{N7Z_M(&%=_P8HXFF><owO<`XYDG^3p65534F=DEPd)=5ifY!C@AI%4l_fsf;BWWm_l+VIjXiAg$JZkrloPPh#q8o2bD`junZb3#LQ3+Fd8XhQv^kcqlfHKvqO)gNb!*nDWb*|A%WuJqUD7ngXKVFWIz#{8cSN9N91f+*vPzyAXA6-8%01YQ>KZT?plw>AdbXQ(25xsE5-~a7+_&*Svn3f(vgyD-@6nUQ1eMRWRMWf${>=+z|lz@u?w{>+Oh#6Mhk_8X;_OfHrKjP;c7B@U20ZHcBo1X(~-dtV*>;xF-VwjfM7Pc$w@w#l_^;+7t5;hD55txoX6c${1$pwrX(RfI6=&G^FTDj3%SY1BFKXW1VQwXR*TBfd;&uW(hPb)$LfZq(|L_ixM)<Fr*YB)wQYroVA((z1@Z!EGPqnW8zc<p$&A~fU{^UY#!e^IVL7QBOlk^gk9eW;C=`N$l!8r_phe691GLvkDj<oVY3-q45$dvvFzDjSv9)}R?(W!QMKnO<1ppi|K?C9fhJ+%70C5t@pvZI%-ot1NjLpWfk&vq?;lI|+o80f1y4*~ty3)ba%E3#~?x)%|LTQcYc9z>W^1#jO?Cl(kVkaXb0kYbtwALw3R0IGh0<$mx92$}i<l%TU91jFJ@jkTS2$W0EM8r5LAW?B0BN=OuF@R(M1|Sds000Bv%irWfb-)kRf>{-0|1A<9!e|EfPw)t&L{(wh&(&>z!c*!yUi&6V&~(m`eiz6$X`N4@dylg3qm3I~Qt?~DctVv{GQ=w?YR(>=7&eD5J@3U&X6q9jq4AYb9*XkyhqMkmH%o-&oM09UjQjd9lA+$azjMJygK>Bai5{(()n_~|3w+S3)_yA?la+%f$ta6--ip%VeGt=Y75V9u$bN#V>;Gjb%@HE8LaWw{FBUYATgf`eG`c>KbZ$cA4j$5xW9(B9Y8x&c55+c>0fu$r{f^z!6ysllKj}g9Wz9uV)j9R(I?>@d4S*WzMOQhOTf5QaR|wG(cmCog7kS;DTp^^_YMHLJVT@ulNyaKthPoW!aqg1IP92nPOI%AC9-N9Od9>JE3k%k7?M0^<N^73-0a9M?XK&Gl^YK1V+2)(g!N}m1oaFkD4!mC2ZsQIc7aGf+tgA~d4aIj5ykLO_;XOjoY!9&PDJKc~#{4vI=a2LyRtGa+VZv}~I&w)B6^K^DbD0gKI2;%m5XqtkuC#smJKO`9V}uG8X(Y1F-3f}@s|wp&TTApV!zvV_d2}h_Tdmt+O^=<fP<s-L7tw|T&G&$hu>1r|58(X2kh~DrQJi_<b47X;wwiX8(w-=Ckp~6@2Za(Y*5F54_>Z`=s;I<dvHYqWY|4HBqAjB|vn#8V@mG?WBGtB}qLL<#vDEMrNg5N){JBQ5CJHmB?WoIYCRaZ(d!a$+k%_EkNtUNt?kDaQ=t)^(;OqFAGcV8Guz1Ji+pO`JmZLOknz?}^?)J+9f?XUTz?Unnb!5d$w0{Af?0Ypaj+7t&7`R@W;}?yD+ToP1T<d+~`bNGiAl&(bsezXPyb78wEn~m7M=@dM`o00dx2yVkz))Y(DaGcKJ{vZgKM(<cR}Z{V)uU@CqA-M2-*c`yPFipF6TJxwr5vOnDzjy<DP^dNOyV*fVG?Zm2F|uQ4sh$o^0~NxyUzQUgJ~xur(H)getX2kOg&iBeQ-^(!u0r?(FNA!rR8hVO8kIgliZ}*&Nb}o9zTvP)S&h8yXB-}?muDu42FD1eJit2ioI+UB3-T|JgIeQ)LGm;rp{36GmJPEgewds?M~KylDe^cx~G7Vk>8L>9M`l+6ELBn`A+HWa<LDR%@AHJlZQKJmFD??cEqtSj`w!Fj~W3%0((r+whP_s|Mr6Z-dT_~SXSFki_2p<-IpWx1A3oEmG7}Ph(toQ#7!rVhTJi{vv)>_P3mhpHW#UQm=mvUh%Bv9m;0X|{coQZ%E&~(gtHog8MxX|%vSaSiiR`sa(UT@*e<pAjYE#MvDie1)y(I1Bq8-gT2K?-B_z(AJuh<cK)VuOWl8rU&7;?|N^@|VIDU3f?dO))ysU#$X;`RLp5V=lKMv{Tmn%XHoy4)3VM<7dimXCVN^0S$1cth*9yi8I*N}7+H5Y51G1+v{o~0*BxZi_zpd-DtBEhfb&5w?g(NK8!_OFX&f?KaqBnwxos{6mcFTro*nmQulZ_{W*m|PiHP+h~>#D@uFs9{}#1RbQN%(uk~trsNKq5%7miXYV{iTo!XZRCn{Vh!){$a^iL@fr%EXXtoyOu}iiK*l^Y5_MIJiu5mp{Xj`{N$h$*DHG+GBML5vCT~Z&u&S9Ss+#kMfpuY$z8{E(X+#Ima=`Kxklj~Wm@oGT4dVD@MkmwYd>bXYsst&2LvsdkoEYSZNEj!H>Cz=Cj-hU0ZuNw?Nl`5~oM$GA5;&Z<m7ajBvFKC)Q)Hjx))U7zEwzXj3_C<~jprC}*AAF5`BBd|A$0LVyidn18iG^fm<!M4FrZjNpne9&SK%Mi-RuA?<5%i~2G>Dnfd~ai10vcFUxIP1%~euc2}hrVBQ77K9?!e>w&|L*eW5Xc#(81na&}Ssvi)qK3^Ko;f2NDiqWsx9WL2l>*2753tW*K_Fp<T|7u{|R*z%nAx;u;dx}PNs+=C84jftJU!n#rs<-AMxnU?M|$#Dl4wkd&uWKHR3chybHLHCq=OBhTEqV-bG5}_}lx>IqCz9V;`qbNy1N5C60l4J6|h6G{+uMzxs0+{!=-U=>GKP<$fWq!Gq@j|NF%Og}|z{Dm4@bH4T?F;$oua{YNADl5>ZadF#R62Et9@W+%x-|Y#apprwQn>&s@vX29BxWVPXlm9ngkJ+#WeGE#FE6e(HJsy6y<A=iyh9lRlaDljx3Wy|9L=a~KgIdflUX=f?Oax);Ni~ulb$x@#}g1Md=DjYn9PT$-9&f{Yl+u-wV#nxcuGrLa^zGJ5$+H9G82Bgz&fRrp<WYBJO7Q)q7=2ZxPbun#q6XBTk|n7Xzpv|Z1r$EHT|8sL1DTOzH)af86Pm6J?0v`2Z;aU*!5tVD3cL}$%^qlbvjwfLVUAO9RRAn5ipa-`if$k^V#Jvap5>cma4Mmx+1NS25+0MtM4L?UN8rS1eY1&CParY=Sm~!h93l^kHtQ2Z*TeUmb8wANsxBnIyx)6r0OC|DvyN~?pC}lY7$?DDeY8X4+EP9Y$xvF)3fKncMl`N0V&=(`Oa8K$zS0LpQPAKtZa~A00KQDeE6U3*hLyRC#P8uz=fsuRP*u7u<)toT2lG&-XH1nOU)l_5EK+%cUVra@1S96KUC(9D36XV4+~g+11#}PUTtaVX(-S;X3>#1ENbU-CJ=GthE3t<ZV2>hXbDnQ1#}#%@o<2X<td%IsHC0zz6<PoS-}Yl?-Wk`X5-nJysoYi^TW0`EJ1#Y6D4|}0)%@}Cs0;(m$k;#9Azh89GT|HUOvQDp$jhars>+wut*`sH^bxD`T+4jrn%on_C;-8e4=Hra^mkpb9LtnN+PYKRM_nQX3em2hOtphQUR`ZJW!8dVGjDwkKtcJreX%|M;UKg3PLMRvlZbC7Gl9K0WDMhhE%b1baddYt{NLCf`Tz7URAs{JdnK2a78ioA&!3w+nZ1-Yz*f;dL@l_Uv+Hr*U1jHx;j@>X32Xm7Tx|883OGyr0w6XX7Rv6OZRPY`#niuRy2tJOPiiQFlNp$t8I`%(w&5YlN1srU2zXw%ozi<o-)RTWjIK&G_`qNm?qgsN-#eC^QFrLLkW8mSDqs15ILrI<r^%Uun>q~P4xunx>dm!M^_;UVloW4=JVvS>OrQa(3x2kTZkDwMC)1@qO944SoHXzrw%K^!A<e>h4I;V*`>`$6XOShg6iXaiqx$Ft5j76i=2ZHs~-6(#}J@PKtwh@1C!r*GjDDk@WdJ)m8{Y3+hu*9SzLjZ-bGYhMV<Gyd}6-=6vIvAuu|rFO)pbo{$m(RbYh0q$O5|?9|Toj@I#^lLMPrz@h_>A5uIGB6Nf01g@6u42kWE4=VlhPhscJYWaqBZ8dM+OdCyy2vfZJwA@V%vSu@zlKN4ja(70=BJ>4WzbBb|po?RH^fV6Up{%i4zMm(*(%xgwJ3gW5udk$HC3<8)}QI<(QV*!;W1NVNSu&I(|FMOgc%ZS{nKoQ6UMYt{F|Lh20r2CiI+k7U~&~;9D9wU;OBQ!h=DL=NAHTfEXMDLz+c^MYQ`+cjBxP>n3Jc($B9uahrcEFQ~YFTg)Y!ZehAxjfc+u~`vZZ5aiYaBoifuIaS0k4Q*6!aqGxdHX<Ut(g_Q@%-7fu{wK)M%1-d&#93<__xKSn?)?mIw4x#INqsXEn*+z&lBWhI!29Goa%}{1%bP5XvBI;Gcq!Z&hdhoIl9Ub81u|OAmp#$bM5XD1@61NC<<_OTx#>qU8VGfrD}cRr(@%5j3^AwDcd)o3CMPz<)UwX4PL5pI6~3#!WXFa6z;!K~XJF0X<e95+8<&vm1zHqX;2$W=B>e({)h1m_L@2J^K@Uf`a%efDL)P)E-6AoFr~NFjHR>0DyuZsrck<Js$#m{wnY7IX)y0jXoD7v{lF;<N+FaY|{7ffY;@!-xT*lA8g{chvd%3yERU0ODPKqJ_8bK3M(Upra}6T=IX`o_#4<m;15jf5F#W80F)!;2~x1Gl@6NTq!=k3h>B|PWF;*W|GhG=HfgiFVm7lsFp8|7qdlMJ^MF#T?yzeiWsM?+Y{d9Xn+=eIDheH&GZH41>;3}NM71Y=XDImB6(-t*?Em#DK<u>u;ZhU?a>(fW@M$H3`voSXTbmaLI}Emyw`lDiPM?naWEadsgzYZYh+(6wtq9`zU${g^N)ZJFCi>n%i5#TKZGKcY2~&)?h}F0}dpXI1BMnW`8C^3n^!aq7yRc+r@+rp_Sg{LyW$w9&HWeUfnQ+UZ$TIWxFL$)mLh^6n6-+PTJ9aZQU*)%nKzcm}H4*#5tg9MtNk&})gcD}ud7_P@IFF@$L)2X0n?j~?8phbc_<MlrMnK_NI9cbs!Z>+q;_OPqb6vabs}euJom}o{E5APthqq_m-2xhSDABp0^#i>8Cy9^P%%P0-ORlqNoG<gAQ2RSN+}RmX7SVVfHPepJ21G!bpZIQ2v7S)u<@swHlOk4{5XzPA9=a<s&zDg`AsvSN5Q6IR^bP2`&?c;hA5d9nyiAXREHNQ$^8u!yJ`-2VoZuKF0f$6w1EBe0Rs%|Ih(Ys=4nZ~el^J~O2^Ls+)nNujpNEp-uvvGIhWtsTd73@Z9HKXLQY|2RNLJn+rB*8BMjN`))<f3lS67*j&(kZe%$smB@}Rn(ue)OSiJWGXvD@hrDkF=<{cSxD{v0yN?t#|d@#2L|<CJ^}tVbnCv(r$j^%zOc{>UBZP6ZOyq35P&7?yj`k!B`-_C)@o_QMYX)hYr*uRR(G^e=Kiq+5HC8#!xWpIL7<6coKpv@XPWs<5*ll%(3agY$a#{Vlwo(2khB|2Wakp-_eYYP5px;d*P@mQV3E2p}rcSJ#gYVZc)LpMYPKMXl6;;YsiF8m5x^k*74y;g=8`Jb*n8flCfu@q&GBq2C$(g)-B^W*F~5Bz@5343sYPG1@+1(@xsKIj-S_!oo<=TlWAADiN9g!L8OHABSgFe%$ba@Bmc$FL6o-Ya68GU*&h`Pd%Qb!w^*qAjwI$-lw{qBExUXDQ}>a06wAnJO{N(OQ{Vw;nBLtm5QMVkqy+{vYjvmma_&(BFUl()5^1Hq6+||3A-i+=!$&<oR4#Z;Wcppg#Evx<f{6azkp2r88b`<93wlwc0SLsTZe12T=~}zZ-}!wi?dfsAcX`w{jx?Si8G*v>C|bw_SHbv8R7ka%nHdE17F%3mz}|XrJigS$fU;x6LXl3rVz$V%*y`oT&Ld{*b%zzXy&S`U5XLcs!t}8D!LRduKy>yLt5ZTTacmVDo=Dwb6p`o_n_WYmf1;OA`1J_<bIl<8X8aPXM%0i8a$pKhbFWO{EnR2#CwC0N)K#-vrh+6>YtbNbVwjN|LRggySq?dJ)1;RG4_)en&58>%NZh8g(RY+TqVCr7paNJ8OMMHX&_*2aCKk<g5SNv@E5KNB+G{5D_v@IJ8g{$=GdGmRik`HXs4N*K9eSk1oi{6cO$9$c0Wr<`vYk5U~8sqwT)t0j-HU(l_Oqr=24y}5Tx=yl-y@OY{fG5^2?(O9mF+=%|5K%@e?ru8n8!m2y9;grG$~}TuoElfAX$mda`pI3vb69URKq{il{96ayJ!U@CeqDK=tv-*JPxmiWzX%=tg-r^`N{QIYjbAZ4uMoeFf2L>qx1+UY>fbc7KsQ2C=W$>sn6Xtq93={S(wWy=53ur~9#S5oSB3DMJ_nnPYF@J8$n6mm>Zub1yG>zU>=DmCRRBpAb|VuwWQHczw~QNc?T&4)JX|(HqLm7-9f2Q49oAhDLQM?!yD-y%bkJqz~%eCOgpWf`U8wJwI&Aj8nIJTunMn1Roq{+km~aQU|9$5or)Uer`keW=(#8l!Zj*bbEjc?o?UdvIe1v7}5pO0KVb~El*aVU0{Ur3FYQ$f)aa_G3^l?`<i>=S|nfrP38`_t5A~GN!G`(iYIy|J9>HU?Ai&Q&wLKpFxn8j$%!MunUW?8CdP`1G~@XYD;M<9lG_k>aNImTD4xkK$c2LWyB_hPl$A~fD09DL$akhfPfDax2A!J+8CZa@si5PWlq1XnZbK^Zntx>s&v9GgN8vbZfwkV@X9Sj6BW6#pl0m^j3Oi#*1}o_{=ZMjn)>Ocot&M;M*!9vxaf@JH>~aYtq5?Y>(xj1B8YWd^^c|9(%IhWxr1g<XeIo6~m%aS};}cV4UI<4U<NOo_60z9UxdRXo2J|u$OR^{<>|c1z7J0{%?BIpx|Ckz!OQ3(jA-9Cjn1ib+aIignKq0Q<ZcK+^NiW)mL&QaOXYrA^i~r3S6egPJOaY`iG6z{A<r~Fg^7FKga&Esk&ctQxJB_6*o?>T>pl_D4xO~LW*mcy7ru?EUVuWyH*<Yy59k!**#FXhc90uO3T(C~n;oz-95Y>N(5v20>A`3ajWBE`GyMuwt-I(?2MhY^75Cu{pQ}!DAsarAJ6L{i(pDyCjIQH~OdJ#p!B>wet+M>4Y_R$ywR}<TG??QGtPuTUKxv`6V8)qTwx$_2{13t_iqU&i@+(22bb>LJ`l`0O2c0R>~Z+Z&+yeA-l5pg89rd$ssBc4EI`Ee^zBB$TpDZeebIXI==m9g~tjlEk7lc;$l*q$@;iY;_4nN06HB!EN8KlmxZFb*dU=+18#c9Ga*18%0*cgi;PGKgC+yB=ppHOl=%+r&%ThRRiqgQ##xil{nK!-}H<Y!FaMS~7$kj$LvZ41_PJ<%<PEtR0<wD|Q0}Z4a|Jf4DM@S)r|jrAu8q%uaJ{YoRxKxyZKwt-9>r&5tn!0X9V6$Pu2re_60qem>FiiS=g!TBwBI;9d?F*cq7GJ1j!~$#*V&=7`j2x<G@C%4{P!jcM!GNv-K%YxOTeP-={%ki6i{1|sOQ5^N(#VAVtTkgiLCajSL|Mk2$?$AqD9j%_lvcu725D9(q}x=r5%o`a<MXG&1~DI@`>XDwiuF2XYes6%rjL>qW$P8d!O{NS_%K>BGJGYjEqHfA(ktD-rdsnd&i1~JvG!wCT1iAiQg$0Q7vGql&@6H#mE0W~>@{a<v8yGAVSS_K*uX&fm(Iz&rZI&eS$Pn|piRjL(V_t4kCnJS%p*X&1o=v6><Y2jk%+?l=;*Y4@eDGae$2C>r^D2z=0*Xjt#==SKs2eKafKLC491|bQH16TAUIf}uQj(~cwyVm9@3mHAa;FFl5C8?(AEHr?!f$(ojAJ`cjwUBgMV9%+*#b?g-#QqVIU~SXIKBfs%cm@rge*y6CxWj&F1X8lMwsMy|)qLkix>U=~*K$F$)x(Gzv$QA{MHurL{WdH1C0QyPj7i*o>9SxYHvbGjYm?MqZD^UM0#XEr3?YA;M?Gul5!kmeb5^(8t{^;e7|SFrNaKT^9P1HAXo$-l53ysC0@ZoL>(6EZzto)a{d%;>?r-qz`MNp0JrYS>c$x#kEQ{zrm?gcY#j&>6LnaRdHIwz10@`y~sR(Ilwb?;t&nm>clq{^t6oIf~anv||4lz9+?-YBW*8_h))iCfQ!QfI~55<kH!lAVe7seDKaa%#C9V{80UG@c#mZ4h{y>EC0s|fvzB(V{98AJuqtt`MF1D9`HIxY0d@pRR(8Y1#g=II5t(X!b+XHJg!#|zR&D!N5oyJOB-Q9^2}XBx!s0$VXj+acXz>yS7nXUAe(0k)JTATI|-sncV>tRDs;gSJO72=TCKo7otZ{UaG(IdK%UU*)6$5xmr&pZFlrgUTu{;c-v?fcUEo>Dvs?hv#=vr5_ejgu)wRa|1;#grX8NX!<NzVa83dc!U(Kqm>G~Hgx<w&t~)I+13$Ao%O0$yz@*x9Pe&Gw=ruc!aQT8^)3&^)(A7|{$&)JXR6sp)OxRS?HA`ftu#C1sgy4ncP#qqJ!j?j$TN`QQfXaB`61x0x>*M&*z=MTia3ZiE12o|*BOPs<wDXVtYcs&E>;9P!BpxXJSvq74YNs?9*$((<X&1&&&OF5*f3Gnq)KqC1dM^lxkJd7$2pGR615YpMieY3^t*yUvNI51`Ea|k3eXH_u~9{4lvS5-VV#kC5qjFs-GfEAl%9_q-ntKtkrMd%+Q_f5(6ILmp2kDKYL-7jRB71eD8=urRv?gBVgMH!gDbSZKN&@ky{7!)l?dOKVY#eK?=f&A*srj#7u>{)7y)dT^0&x^4F{brP|%OjL1f_HPt%YwSB`3HOHenmZR0D05dGChO6=zummffSsQehsXLrwbaApj}kGf4x=yzzMPQPomQmfr)eqRyDhd#Ike&ENRvK{lb0I%ePsxTURTSN5hhLcRWgRxvT5JA@$`4C(hD}EJk_HwPBV!17bhR+rS?ku_B7Pf!L)4}}h1Pll5ZDoOIH_BVKLzM`DJgyQBGNu{nvz6<FsTwB#-?L2sw1s5)tyPB=pz5e;9PwxGZ^MJ7Q8~G1?>pla8wC2V4P*M6^g<Z5Aj-u3$~TEd%+LW@Wpk#^Kuu72Zczv2+hkUOPdS;;rJSvM(CEetsQ0uW1dUu5!Id?3KVyk10;25UL2GN3yb>x3cXloh$CgpL-Ij~;c#CT>Qj-Gi(MC5@Cl^Si*^*2&1a(JewF^4&o1%M~F;n+v7IM$9FG$`YglJJa7X5P&LWTUS`>?0u%L8YSgEsE}4dZGhb*4i}7<ou)W*ym(ismjQPpS0cE-v>Uvbj8pq0}`R$_*{uHN}heix~{thbGyr7`P~lCT$gRDktN}J-B|0EA%VlOKgxTN+GSxIvk}xuuyR-NJDfe->Q^gLdX3#LC@D&Bs4!v{?=8nhnw+e8SP`&6|9zk3iP1@(_Mo{o4yTV=joL=Cj?y@2Zix|T3G}c0l~ZysADBcj&}06p{{nq9BruQyd&t}yrl1f^{QCR53Y41NM`k0N?g488r4%9(C1ITN;}sb^q)K$MrgDRz&{m`J`aR{D#;mZp9(ik9tbGdAyaT+3`YuwD1flc!5-F}cx<GaykurUh$m2+yZq)`BFTbq3lZQb4xU_jI%erK<E=1q=>r8p5t(X+G7kbRvR{BIlg_E)h<XjB2DQS~)7d&C+P_r^?wjxxF~=6P0eZ77e4~CAHDN5d0@$#6kdAm-@u@F>16A_9tJOM-X}%4p1U-=na@am~@^oZ-05Yf4n_-uEM7zVB5cidl1X}#a?%ggT#o2f6R{6O!7oh89;d$D_z_-<y9BIKXoTx~|3c%<Se6hN|pB&)7;CZQ1?g>}nMCP2_2}AU#p;RQTgidtc1(NBNVgnv#C|8cbUk~VDa<?KOj_;pIwX67~nlNLU{))tTgWxGyq}-Q0D959`9-BsRc~u9}N05d_<Lb~*m{S+;gqDAs$(I~WUDcwvZ~fzO9AP63c_wMZT8H(;E4MPSTn<a0sX=7W9+ptadhKjVCQ{EgWR(S&0e%&5O@6yf%V>J~7E!OKQibJUB}s3HmWab3wh(CQjAX5jD`3HD$XS3SYDy(Nz2P}1yHP(XztFDBu3!)2mPhW1k(Loo-!!P^D^dS+vL*%7E@HvxeL3?vp&N|XUym7V+D+n3mkwVKXJXI!uM^t-K^PrYh82rKg&v*3?Xr(Ju)X@r!QDVIp6ZNYl=lZ-ZDmMX$1Jr~+IublZ~gb$V{N#q0eTQP(jT_>>G>S<2<QY?xL{I4AlGS6+BTkFaRG_jAGG>l!JC3#nqWb&doFgf-W&>(x-MCEymIk2xgTK=X(WPgOw`$JU3kUWZ4$Ay)pxOT4h&kJV_<e*KTwRj0l6c1nonxRUtRzadcHV7Q0NlJiDZP2c|a~x-Y}{~l2yQAlFBFyoF4)4ITpY2?v9}Q&x~Wv;VD}{O#<bSyVIk7pZ(bSH9BJoOoxfe1YYv?I#&yPJa9maw30M|pZ@bERwUMq|4t}27dCSQkex3_xQ5{@9Hpgm2(S*x*uBca<}NNW*m=Uepjwo!54>-<f*7<^Y(v%VB<VK^v43*3(~^$L&AEv7%2<ISn^_gEI5=%^+DVuEHU3^m4$Mn~82KPI=_+NOk*0w6h<YP0jA=)dn$!uxZo~bnP#q;Zp7#%wIoT+K0%Vmq;b1~nkP%`JMph1SGibRmKXV7gSsm)%ZH!Wv1a6NoJzAIdZR8u`^@>|!T0PT^LSE(4=y-g<-LT~aWa~8qO}IXQcISgl1iv0-3I373pcEjZfE+Swo={r_fs9QsVZnx}E~>CdLiM|EDqw>+4_mLlOFbT84`k%07D<?d(v7~W-)6E3!V4}RyBB2cBI~%A-v?^Pl&6pmXjnD>fju;FYG+5`w)}lWoHQj1j6|xA&#o8Nn%^WiY4G}Uu(VymA7(rZG?Z^pBb^%;13h<ge955qq{X9fCp*NmEp+#Q#mHcAxbH45CzvX|BsMHv<mBQTgWr2~-s&ok_(ki(*hDoUviC`1H%`acMHfjytu4B%qp!4k!hMM6aa8Snwj{q0_gZ+^jK)T~PS{C6)-hjJ<wu|v+u6h0@-TP->(}JGfkx(;PQ%9S-v#Jg3e+CM<6k=&+^Pf%N9oupfB0xRWT`T7idqSbyz9XzVL0as8j2EJ*AjHKV#AOFekNYw`=-mBWn|rcEu0}4OWs2dy4y|aySSxO<pl<le1cEeWy7<nUo`s2C@xpvNK{<aI!G|?SbCT`II}=k(Za00hStCi|7Zn8w2npC$IOT+-8CE<Wip=}7IC$d^fNh!A|@FGi7FIF-IulM=Sk>7G;2~rc)?IQ>yeO{P|XtGWc1l|Z5r!I*?)e{W5qw1#Rckrh2&Z&SXepv8XuHsbgBD{z%(f<xGN?4gk6VK#tgNruK}HNX`meeP(+x_WeH{_vtQq=537_0YE(F(e~N&LnT12MAyp!l2>pAZ1R#~{(BIUCMC?g-WO*hoysfmwxgr$<PaEFCC<pigM*Rt9LQ^gopFrCl&)YNsrdNN)YdB3gIZOd`(Q57_M@F;58PCy^KrM-0pG<$#J^}zoGAZ_gZwJo@^GYPN!!a!6V4u*)P!kaLoL1V4fZ~=!3+3TzRdObp6WM4=<`~5(U@6}1(#p7|;U&lRgSnqb2YZi3$+qvyVM2Ud440WxEv27{bt6*F)(L{~mqzY|j_&38_y@C;QpQXwt_TCyrj#HJ!^EVR#S)hWh2;~zvkEz}ndfB-K%duL{y=~@YV%2o|GDj!8naDf{T#M}LbMsM0mdR*r^(Ms=^#?`LWW2%&02z(op5LWZdoua1w2X!BnZAxx=moPM=ScNyv%CQ!Mj1SAM<6?Q2Up!m3~7Jjg(S>So>E|feh0U_gETT0bN5mRx(%cDFcF!fQyK&Mchk)#g4=9r`h{36MtzK(Y6qb=`hKYEf+>}z!U@55l4jxmL@dd$f~;$Jl{uCEEfVPPtFtv^0Lfpxr2P3_sOiFqF<!noQNW%5<yejOk#3Iu_c)R1{=#qR65KYM7&(q@=uQU{)19(!siP=0=_(|P7pp@C_o?nbx{<&IJm~`Z7<7tBq@F&4}zi+yq_mb_C{X8KcM8-PGk3Mrwhr|x5vD_sQ_QC!hunaTJ;6iVwF?k)oFdY8Qz*?1AO*T$0R%ZTa2QDTB%y^)|1Qf;eQ1!(tNHE4gi}72+ZY@E3lqEwnk=$48}W%={sA6sND`N)o7DNM@3^MLLLD<5xfbQV7fgSwuJ5BO&I~3s$%RSGnPLmkocz1qMb!Y-m4kMoVy|i&zWd$Tw`QmMOpV%Y16<`I{oKX8a^$e#NV`8*k_V}vI_8#q4!G^(AVwFzs2#I?0CKR$ysxTTc7{~b`)uND#t{gbGV{|P!Wz=mcY7N%>APe-?&r_UdJ_?_ewX8!WVz9fBsRw8xlJ#trCB8w?K3-&qM!5bvA~sNzHj_1I1pr=MnR6bZxDQJLSb8$=VSqXGHOcIok2>C*|%xln*3G_6hsF+<eN{`&qFa+WJc%1BCL&Y1e7TNLgP^hy&88jMtmIS065|2VO55m=4URuSt_4{OYLW`A8L7r#tW(mhDFHSy*Rf3lWFFbX)N9wtiY#W8H?&4K{6PI*W>7i63h5Z9h!51iG^&H_EwX`y6Gtju<w&D2p3WY?*6;jFh+jTGqLe^CF9XB#{0|DIMM4CE)I9B$ylT*$qA?xggb)Me;3lO2nMw#+lQRQveNxLhzK-U?jB4)I2k*yDkB>8@bs-*A5_1MM0i_FbDr^FOJFDp#}IX$^=n8u8-U{|CZ(ez$NIn$XM-|ADk!(YV)c%Ix-1y1JhXQp=EpN^zQ}5x5O=mN4SQx83itc?}n{5JDrmIG@8a=9a*wS^4(T~D7Lkp#w$02>e9x@TX^&bp8^vznH+>N{ERN)pE_h!L<$_JBqsxmH7F1~9@J8Pf_%Iv1ddC#*9mSFD$tr~t1kDiRGsfy6CEK<wZ+6l$NHlh?ITPqcrf~t%2qXkYY`MCwt+_jfg{XJwVPgSciXjC=f~7Jm-Z8#fc+$cI*LiUUpiRpvJ0BYATYUtls5XUOAJh~2M&nr8kDIu6(_JsWA&IRM`JtISjEj&n(9XzK(b07f|U@o1P7F}$dUPm@zIC1g~q<#OL3cOCB;RHKMbok%0BG&ln*0iD7^5v^Z0B3iIes>IGSB%0_CAujHibh3?yWIz6Cpt<<=VC`;DD75V7St+%Ju^f8v)5NwlD@*J$oak(yres^n{MKZT>HFBvu>%iJzqd2T|21^s`DQ&PQ50|u_h`ZoFJp3X7kV9BqvkYVfO-Cx4!;)c>8N6rS<G}6PgA=up?3y{#gPb6n#X)1|d-|SZyk3PyM07kF3%WK$0!$XXm%`k`vCZ9d4ISqt2<>WDV{$j&*UO1SJjcWri5|IUH;RIOhGgWUyo2|D0pv#1Yqe)UlJ}s5w<#zb!*aQ*e>g{Wa`C1#&13X=9T(XY9|MnjU$WVYsV%qz_-X>ZP2e5a84=l-}bMj#Y;6AY8#Z?-1vPx_H9|02|C93Bx^VTnhY6-@Ht(KceQj?pyj?lw0ixa5r0-*gtcepGuLo27JcLRq=-f3^Q)lf>IRbwq+Z6Q2#WFB0{eIw*9D>R=H6F%_6_ebYBkxCTLWVe)zj!M~RmdvwA;PRRYNXpiF*2)Iu2>|(n7ugX2xk2(aKnZC(if$o*I)Jjkk!1M&+af@c2+B+RcFh^uX^wh}saO)0iaKpYaBV{;cQ0%U5Uv6`pijluUeX~_xms_*gZ(r|OA_kkN%VccFo&i6|MQ-lV@K&*r!H^k>bhalZjt}_1BTSOQj}yg{{^>(3BSum#<gxW%m#HeeJj!uW#Pp;TBVoN_>gJ>eVDhs8>WWbRd*o&Cm=A%^!pB}dDgZE@egowZ``$chWKlQjf-#P?E|zn&?{Pin1-&+La*2n(r4)zB3%A9pMfYg0&u5L-ev!U4nO*zSgSAn+DmdV(pew7fCYZ>)3%a{^vpOCN$QfOMf6t;I&ab+lg6#TPq}8LV#<z_C4O5jHjS(0M7xOuvAN+!bImz)ao;)w@{eM-ArJvp7i~L3<guWT4-Z!-z%fasPhi~sj4^g_`;6l$z)Cec4T9x@h&44z2I4^tx0TPGSIeZ+l+p;*7*2GwCTx0k|Hdg7LuOC$09cWysDO1BP-6fUTgZ8Eib_~m$N5iiD31mT!6SHxmeVqb5LYaq88A=^k?x?;-ioRH5!e_^hS_%2E_b4!Vzquh8|!?`_icYvaKD%@X>HF!9;eVo2*?xj?~sl$19RrZ%3-{5Hc8%AN;*3vs2-6B3RNU33;;+!M560-143|amk|OF`PF%-DX-`+a64cGdIa~!N6!eZbayY)v1|xpD`x!>BFE3KUPTT0BJen=H=-W#+&hVuw+cs(L^|HYsU$lK+t5J8A0JE$W?h;aQ`;z8g4}Dmu-RzIl61gsi%@K^VMm1oJp$lxw*j=Q1R!P<b^ZdlhKbD^o?f~~OQNZ=7O?V&c+38?nMu;_5<L@c?eu1ec8uBhj734nGRG^i`lTPYWAt*)<4XkY9z9N`lmbpqH9SWu^^fca9J-RELN%$R$M>Wy*~~5_wy~iAkWnDnN6kNYF4SvBh1feUSkE;B2E)i(&c^QBckz}3D@U&Ydt+BuFMy*7x^&c=m`K|5&0B)Kw{IXA!_B+R&KJ?00U66`56|BdU4~H`=AiO=%lzUKi)3I`l3HQ5(G0jM#K>mAQ_V0%7pZw6({5%-G)<j%A*$-f8J(OX<XD4sou>3C%B?y;Yq*nP{!P#T%o{jq+Zvn~U)EQ8kVX8q47`wN-qPOxFac8@8i2k(PHZqfdtSQ>Lqmv8;N*1U5j4F%)gpWmQZI_(veJCR)?NnGk?dB=z0-|)6jMmXh}RF-77$lDjg7%Nk=gnMB|yl@<#u%TdGh{Kzr*|4jOdApptm#35h<U;+m{bf;3>H{T|%0=1?NL=Un1l|E#esf)2hE%xy5^guhU3N6qm);q-s_aDEN8<v88VzE|h?1c{b=*BWnx20k~ks7m?d(z?>5VJV9(xOpet@a`tP1!#K54>ZZP1V-pu`4v12A4Vbsc5UU;YnK=deOLiW?AfoStn-TShe;r>M3<c6>mGz#&v=QinxbSD8(@LFUdhITo&I5LC1G|bE@U!3mEf?UDEIa+{A7DflFnw)Www^5OJ8gmt#laq%>SaeuCtlUPt|m9>o0Shm#TKD_^o~Swt)hiWN3rwZ5aJbb`H4<t@!i$*c)<IRPY@VP^o$y89J8<3wI<d0@4-F1{v?#>2l*M-UbyP~dTL<qA7MBA@lpu4<WR}DJ&C&I+kn&C`8y78N(l|YqW)y$aLMjux%6y0^(GedNza=I{j$JLLQI39(?A4JWkn<DY4kB8N0=A`0>;VAKwFX(bIcA%8u7q;1!6H{aI@~1CLa92l6Hohc*5<pk*+HUG$<!t{shz=2TM*Ml8L=8iylNP$=X^_h_u+s&j$TEm=3@Y*!0@eeoa4<=K~w{^Hdquhz_s^)30z8WF**@2kK%iY$U89_e2St9xA*Qu#i7xb(zdo3Bzm>BJv62waJW2>sFvTlMHVx-QXA;ja~sZ?gw+5JHN-ff>Vp_ZPWYR;M1tKc}x%Dg0+9QO3Y|!Th&zGV))L4BE2;NuGO?zX2;W{@rz~g{LN?q6IR!NHkOxGJPSTG!AD`>K}&3HoGK{%BTyBnMX>c-8hKy^=lL}t4B^)r&y~q^_$?gvLTGk981X9!Y(7u~g`BWb`9_>lxhYn5eLO8TFiOt)X8niJ<@?7&HiA-&U!U||pT1&(TxsdPmlJ*dPAJs^@<p#S`rSI&P*%i((59?IFh40GL?oab%Ak8C0So*UEC3y8lOQSrpR=MNG|u!a^(xvhF!IlCHirf$T{FL|V<3)@O4iooX$&=a@wxHB3oSD#Q_QH3djnRMNFe8U{5Q{kn2x=Rw9kz$ooDi+QuWwc0!RtSbp?+uOJQJ~O48vK47w?lFk0+^e`OUgwGM84fqYuNeOw?iT-`_Nsw(*8KVbxHQp;LOt5so<bh9ZIsWUAcYd_A-Z<KRYh*mH*yH?8n6}kiP>bsFlK>e0QovYL9mkz#=A)af<H#tXv;!oy3QkipSdGa#ni%IeqY=hq6y!*KjDp&xR&I$+jOl)$bD`*1YDYOm<?DJ)H&ny4N=A#@5xQE1uCX?{O62e3&cj^#802Z?PI#>Fzw}vN;N+51tcHqjV8|Hbq3T;a1C4&^GAU8z~NmQY{gW@%5D6Kf}V2UnrmMs0yAz=n(`va#L(@Tt_Ce^xNp`DEe)24`1P!jV^lKsqsaTb*z>wT4cffe$kNLJ(8>-%KKr=bl*J5CpTkA9lKj%^a8lOtv}3O?-tjPD-k%Iu7JU1;g;BHj^`AyVCRMHOBm75X@1E3&z{65g7kL{Vok&2BQsovd$l>}iVDL6_~<G&*I&6fEt`-f;ct?-<J`r7}AugeAEq0{jy)v~J=aSD6MpISGy=QY;Tw2Lr*?p!BiEy&aSG)tG!uyM@!oBz8Ljf{r;+yunQXoFuL1Q*XON6Y{5_?&d&Po53>TI75O6B!!Lk1p)=C=k`rQkwR@ukLA~fiaJq_Dy&;w$ppC2AZ9%hhPW6G7pT9Af;sQi{;mRH-5gr(%y$DrZi>K-8dF>7;q6P_0eZuk&ucO(nmg6Un~J*is?J%GQQ?0G>W;qzigjhGDXhDG1rtQ{KsxzpTfHNiC^!b8@7yy~^rlLy2|?a!;zm;@R|rG}FCpnvac;^{errk|9j9>di3#XrWDzuqJ-xBSavbMwz=wvrMf~*66lWXwY0k5WO3Nek<MuDc>jDk$)>(*)N&ykzjB?Av+IPRWQ&w$!SH-N^O7Qi+T4}~=W*t!ym@R$)2oLZ?1w>!f$=Za5uDbf@G6fNhCEaDRV3s>jdIkr9>Ew3;-mVAsGM5XER)p{G%_WowZ5}R?$nCDP7wv7wHCjV{irR*Vr0vV`T;AcBwL?8pDVdobKBn6|W%xlm5fCjp5NV}&ux%`4dK#I5QX)kbr$_#ZP*yY|+hwFf2=ZWaIP;dRT!1HGt%`=;t3*&0PysTRSWy3DYsX|8ad{Bcgsh34s9l^0mbq16crt}(GF_2MDKLC76ffZN0Hkwdq-mE{4a2D03y6)!CO0(3*BJk=<Rp$i8Q)uCN9wFKML{MMUPTGnf0DGaK;$}qI~pm_CQWFoV>WpTP-_Y%*5ZausvuEV#U!Ba(35&x$lS9Lh8D`05C4+D?u8?ufORZrlB8d8-=82js2VdsCnSf@o+rYz(_pE@D5A_0qJ9Z4rZ{>kyOCH#7Vp<VL^fU?+g9|@O9}W<@n={A=8-m_(34_ESDjqjQP60)OZ(*i(-cMCbq1B15{$bmH9J`bMre|!2NJ~eG@+i3$1Kpq^n2kf9MqSYO|X7yACR26`{F0$NhsGBRI|V2<Uu911Nax1QcwgjpU&Nh3`jMG%o1Eg!?7;*LXeC3<Pq)Q_my2Cu1y}0Ue9%_f=`3Vd4SOxqnak^fhfv_t-t}CS3>3{(_ECcUQfvTz<n~Ja~Ntl)1dx8X3P6>6xoU!3jTNMtonI8SF||U!otpO(I}_j!-mk0W-7KaI0{oPj)%^L#RW|oAzY2nT`V^~`bG$cbhvvj{JSh<-OX(3GY-@oA%L9l^iI1hoPi?>pnagO49lO{^=Z9eCT|<u72@!x<}<BZ8elzr1cr#A{@Wx6%nRSMu!#j0pk>WRsHvc2+nSgq$^AKO{rax;E%LkV9VtS_5usAC+hQVRxY__ERgZAICXL`=dKNmood>Jix0;|-qa4v@p&VrKR>R}OcGvq6RfSHv0aFfCkLia}g4~X@2RbTv2YV#Mu%CF-102he8b?T4xa7RE7^iZX#0#+{iioFVcify3qkBo2E<-^0(fP?Fn2s>1->Pc|VbLO6+(_!juf}%oO$CEM3@=>_`qX+)$<*gLx|<g|t%D6DWXz|fEeD53truyoUr}lh^&xWfq(RY4oyUD@&xstYJPe^iDndLJ97}x29Jxg<@CCoL!=Q~K1PrD2Jf&l02W5#G{S1{OG47)A@d@vcw;$hJPHk6kj5;fM+QZ4~U{$zI=|REmSx!i|dg2>6qbhUJz11K{wpK$lP>VT2MlgM#lg33+))Hys9*@&LA)F72O5W-2u;a}G4=nhJB+uMjp0_3Mae42`KcG@I@Y*WV=3z;kqK?IYC24rJJ&H;f>086s@_G+CXP4sfgHdt|gLFSV(I_NDCskuEDQj^+QVbCe>=nuv|HhB;`K$DwDiGpztgHuAPuGc>fysdMzmTagtLlw4^C(qsM*V>q5y=w1T1Ad=2I|7b1|9D;Grc@LdsEmY#YG!X&-}B{(=6#=Zw2^41<Y}oJZ2FwD$WeEv}F~2^VMEw4B^N)utpns?=>7V6&A?kL`sDmWh3yz(&p9@gtEDQiF1{}9<SpKNkMN8<j~9zPGO^wwkxvK)I+?pw(%txG<=z6jTGyBSx4hd>VwU;&7KRe?f^|4*PGS3@6fW_awxf0-8lnLqKne6IA;erZcw_ABcR9zW?9tAmGvS|k>5=#Sn36kvY^;nBI;`JVo^8VrZD`Ol@z&DK{^>Mg^~LVMg{&*ei0Po#j<F|-iAtB>|PsEvAgChgX>@S^t7PU`x#?$L%FLQ4y|fN-|aMZU2R5W;*T{l^a+GDtP6Y(I%Ct8{ueYTffP~Q4VJh+dIWM&Ga*{jsrdgx3Jd-EMG$BUmM6lUe%@ZL38yu+8eP2YZ|^`9hRvd@TjvAcR`Y<wFM=hkRX50w-UxZr)1oZDtcZIM3vw6nU`*ZXs@nTILdRfeTuiV+c|((XJ>(itLR`zE3;9pU1Z>JpMxTcRCJFwhjH<XcKp|!eT151pjK}{EtVoS)zoe~1D!HoGo0HBabfS0N1^c?_>x4zd<2jvXh&mhoArg|&;~3E!8K!2~7|<c$EW>aMYxdo(w=Mp|7^*oGnNjh9?r_bdTqe5HG-?#hIny8(IZ9vB?Sl%P1{${K%ILH*ohwc5x~n%rSK7uI5=-C7A`NYEf$XQ~bmBhJdaR{%o<|Xc_7a%VsaQEDRk@Vc#svmsybZ>KYf)PkWfPZ1&|YCX&6Y81KBIsy?qPoyD<!zt$h*^#Qh)SN<#JU+W?K<6+hD^RZn`FU9Q9WN&vH=z_fbHS&NXHm5<@%wXf~yyJmd8s=^XZ}iklTr!o}lBb~&ZX06~!QmAWn{M1{XFJ<Mlb4@Z*O*L1UVq8eA!<_i(3>$if!B77|0%9R5E6bV2`ENf)yML)qraghmev&zmbz2n6?;8mrl`wmS*ShJr`GH?Xw33oGu!)3TSvDwn%SB~Mr+vAor_xk%6f%g;C6Cm_H$Z&CL;OQDWo`x>F3oO^>0o#gW;Byl)`O{HB0}1-HW6y3vf1UCX@A#17N+p%jlvC4Zdn)C&JvYVW?&EgXzd5sDe&C?oqK7h&NGAP&HexinM#I1#>{>~F;ck&_0Ge~w*FqJjklM}irP$Ee)#C`2C=HC<(ptfaE48M>tDEe(1W4833PV5=94@CM@~f&gmY}!NO8ikrI%{Hr$1r+`fB(7kBR+)?ak<EB`ZKG8AwmD}Q}GFn#E9_4k+;DLdzNXJYYsq0l}s4BD3OdFU<_j9$2Ld?-1d{E23JJrFGH*16VNR95BffHZ-x;(?UA2=VUxq7r`hetqFTM)Ddj%IC{b*^KgYujs7#yYWc``|HGM9$H3z7$_2}3Xbk(t!=Mg96QT&%ckM2MzIr}eOBp%^#$#EBv;*cQ0*<@$ojO$Jp&%PtLJn+5~qKvAI5L)PE5XNum{C~LFnI?l2g!CpyM{^5;VP4uq5CwJ?6k#2Nu~6EFbXz1@y(EoDrTMFGE?&y2%<CzG^r+IIm}$oo+{<QFPxTrS0kj|Ds?E|>v%HIa2@U0T#7E;Z+|P0Ebh5d8k!P(k*VN&ZLD+1I`<jv3+Ix<c0#_3Wa(b*2wI7*<mBM+6+&sYaa%do~wRb_qSyDy=3ZoX`sOVKp8FX)Zgi9<guhhB<oVlC90fJ=xv)gvd+A8bi@19(ah2nnrVSy!K4Q4rqt7Qd`K9W(iOaj&cR9Cl^5Ka#j)TV?)6YDEHMSc9~%rxt0?iU*!PH2@H@1Hc-RylO)IaMb$#c-}!_SX?J&~A>mkLA!cKst9%Ga?)<zY`g`Q1^UY^{!#Km8$Z&l!asP5uJnIB@T{(kj$mKg6uMZDtu;3!!DwobaJXp=Pe+l*Cycf{%b(5dSqKSyl>2$<b0MKjwV`{vyzwLydVWTQLH*Y@l@3vw>FSRz*D=Zv1{1|#!#%va~pZEg54XSV<@}$>|4{-V4#D8ER!*($^G7{cQhhXQDesJbg-mAO4rdw$SVUH?m|yR&OY8J%y6N}IBv-Z95pqy&0txKIER3O=s&(l0TX0(QR@@bJ0{Co@Rbm|f-?ggxojdKA$bG*>!nNChs6U!0$(CaAIuCuu64X2$RK_`P+c9M+z1%mg^R%{EQeAGhGCWTXjI}kJ<!6xnFKHMxc1r9n^N4lV+cUqrgQ@aiYT!H=tjK}tsH$xil6&Pa|F*>KXB@QC}iFe-zr({Z9GxJ6mWO{$?7HTfSt#qH%v@y`Hv}ztD~7S4r@){Q5XM$^!sajYzwk_R*M4~NLISYVHgNr@snkXrR-@Y3ItveZ3WYl;V2bEJ)}t7KZ6h2yR8Bn=iT2{3-fHPfB6krNwm+)MmukoO;_GR$fGvP1F|~@2MI}1r;U=VLiBd3FOk#>clvYz8Sjte^fvjx6lC?vpkQ0C2^Vr68KAD7lF@&YHnL5%B~iZT+Bl(rlRKeXuEhZf%LT(_xoxcwdSAgKLXSI*(HfJ~@Hm}Kf<sIvBtZbE04yApkEa8i4Kx8)7>^RK$F8L-JKw*bXgh`*`cj(;i}=ZTc1xs4^8IbotyDnf9mOGEdmiiH1=K;dUC<LBl38|edhW&1DA<jaFZo8#-3KuHJJs|>Ud=mY12^yI$o*t6uPbmokRc>dP2@SxkQbSG6-M^&H)ai}9)UV6IHdJSox=?D&mNCs@!9-z`B$WDlm*ceMk@n^PTmYY<a4V+wj5~9A;1}Jb=HITs@iFW*t@;*Hy=jdIh*8S!0qXE7Y>*)0;m!1aBW$){pt8Pq)Vs&wGm>V?=HWyJ!M2@U~-xiN>TAxJ2l?4$Fh(lZh>ir;yc}r#GpxxTRJ1L3l{CAo@3ZEZJ++3k{I0>=;TG<JHfZB769=_8MGmei-E%<U5klWx25LlL^Da^9M`Tb*z|_mC6Mm$oAU8}hNJTGeod@vC7&Xk?o6*uWK~gMgHz7#I^zfAF~h&-AK1?m8{`F&kah&m3rCSx+RMQ4o9JGxk&l@7=v!Vp+CVbKIFV`4=g;^nVYYqD2<vkk(Z^1GW}Ho*?W)c>eRc^mhG-XJ2inqDnDw)c>J=4cSn}cWCmT%-yaoOgEuV^VPC{HbVJT4y5DUaE@oNpl^i_IK1zts)>0DdQq!~1aYO8bVmToCzBR?f&X6Yh^6cHq+57~cPL7YoSxut?$$tu33MNn3pzSL>cj>Vih_7GDh%6;|@E8Clctmrjd8oVtt^6+uo#BkAdW-AxtN=^|3XklbzQX$K@PJO<0%3%zuM*(J;vj{UXDwKDL=7QLm^ATv~cnw4O4s^ebs7Vkm-hq>WChS+PNDqqbJ!`m;k37TtT{b%E3ZhcPu9T@6@b^ACQoq=%t(cop8L$)^4J)?L9%@-J5EojEt?dNKA;S@;8Zb2HQ)!1?%TVJ39?&YD@M6&4D!Z@u4ogU}R?Tg^aev1ZaF+Fty1N*h&_q&*f6oFn5I%ItM66U>HRLC!+MH2MlBQvzpVWS)z!ilsHF8|kI&!MU5dTUliu8g7<?nsgZ$Y&MNjvvwUoDEtK_%qg01*wFn5{eGb9wdUokO2i;-M`1&WVVGp9iGk6wO!bLgET?Ef7Zc<U)yFO1hyM`oNK!qdTs*n&4)QPPdn!#oMgcExS|{W7p=$>PxfZIKd1`&!s_jz>Lw|-w(~?7>=CImq%61!Lu5yiLP55w-YHe_S@29tghd9T$V1s1C36%CuVbbOO$8tX9Nd`I+fX6VfD&9EE@@<r`@@!ohW`gnW|lZh&blX5hX<xjV6Atf}9bmDMs96s7`09{{>Op!5&Em%jNHRpM&^mcLcLi%v<r(D*ipZVZ>0;YuQlQB>=+iia2MwP6qnrWhMA5>5J_FDZ>^fFAPiEHf{q{wtP}jxv@ztg?(ebpD9)UgDCjfu-Gt^new?Wx>7VWn=bc4@Vz$z(~Cxue>Ke`^N9pply6zKm!q&<+Y^9|x`x*mEcHGbx|5bDc+9G!F(}(HCQ7n4x1zj1V;j`$nb>bO3V@PNpxa_{A-uc|={THJow6Y7R~p*@x8aKCFnG~%ZQCFK=}mrH8y$25?Xzs!0*5!|;FIj#Kk$vQKZNvghQ#`Ssf1}5?#>rlnRqQ0r2qd()04sTBseGrz0C@lx|2)&|KlXQB2%og4wY+206kP=^V<ppKkZr&Pma1owQ~O+kGaeFspZx)07k1Z=JJ<VLrn1W^O8$zN^z1taV->So#=8@2+3ep2$P$S--Ni|NzZ>K@R~c<!`=((AV8XGmYah_nN($PUl@FOmzy(Z<gR5`MnOT?9jjSyAEjeP{ie`Rh_ZDO4KXc!!WC#ItK792lp`|y97B~VZ|qKqdt<H_i9Dg({<wS?W6fXthX}=wKJ9SxEA5WRMSxCet%m&rXKkm|PZq&nM-C$ZtO2(ay0k)?SN4#g*Ir#ej&CyPf#fU$@{%hagMjhe%iqZPX!N_5=u<!7IhZXleo+?}EozbKwS(-<%IdOo;}NP4(+PdU`=H}3o1o`I3r-{1f9RpbR2XD9YCzB45LJbQ;%TCz@N2?8fDEw1sVpw?hQgA;Z$XQOS^G4{3g(CPvtH8H?7(>AY_OyXnP=tl^jPMc2_ZHVU$@6vj%c9w7nUmXVSn~L63Y5hV>?2bvn;qz_V1_!{H5>Ru54$9H<F!nRI_ZnGj8{9m_)_-j*CbKdeN;~vAJH<W8)gKpQ*?ry)nE9?e1Fs<c=)1Vd58*0TW#c{FNSh7y%Frl?%$hdmvXL%Gz6}KsfXiikWlg(#?09g5ko+S?hbHCuvF*D5|~b`uJ+k@JC<Bxw>26Rf@sd+=;)oi<h56!MrLZxLtMuphf#orE2Evr;VaxioIIHtpg8-Tl-oZTS<Ueyzp-@dPGauuVcNP|3fg=HFx8`w%o|>S_sjQM=*Q3Mg}-FQ4{-NT8!YiUH_Hvz3;mne;?jWo=M;xTH)y@rV9`_7fs?=X0(;!q`OM~`#YgaBTX8!Txxa+$LrI8ujx?5#ZVzAi6Uo?d7;1^tS4(y$t~4rVmB*8mLDLdIjc0){q*b!p#pG`<k%E*NiEQ?h8!eZmu_zpWBPOL?21+=wfKhB2!^kL!M9zCAtZW_h*2jYO#h<fW7wcnRJCKk(IH<56ixB6^+q*GwLHQ*=?n9mg9b^7{9BI%DJ9O0g}C;~Wiv*3t;DxL<xQ6=#YiPqI<#RiyvG9POfK_EQd}WZra`9e`*jtcS#uDmtD&;M_ZpA=|2blS&LWlPIo_7o44HCA>79qnG82M=y4u3tstK`P;?Z}HK4uw_6hQtNCU}o;tPbkM$LcE%+nv0H3Hy6><q<dlpqP?Xl_Z%gGqG}5lzFcLP9IvLC8dmgxKi(o>-7O=!yv3UyEtVG42v=bXTQ^DR4eMoR&v1-W!vC>XE)>#*&2pl77woIO-fmz?>ZHl1WNHJpoXre?CblKohMhom!-q)5P2P^U*Yl4(W2VWLsaIhPdjWyA8gHa6Q+!^dDJo{&jzH*EGccmw@X&54b2z=78)qxqlG^%Ox3n6?BjF<4RsfrgaDG+<J`xTb7Bh9>(0zS92U+q^Df{do=$%FTZkM^v~}z`<l3X!Ag;1fv@s%y%2cTtJzcs(BSW6K$N1z=PGJt?rMUR?l7M#DSrq?AtKxmbc0I2szLVG!reDp2!uE*%c>ua409m}J^UU*V3}L_%O0P}SPiGw<D`)^HIeu_PX9i6<=4Sb66RYr!>uc0aVUA7iaS|+hWT#LU`?P;3a`<KY!L=*Euru5c>psPp{?)Yf%GkNQEzS#2C2Gz*sepH&qDTYQ<r>RgR9SSOrpara-89(fyVOxdS&7`H>b-%qn2!HdR}-3T9-f3G6VVcb+JnRBxUW8Q!lsibgyLa{xpxJ+RF;OAq>H$G(y7OS@RaTSdLI%R`HHv^EG@?4rlJ2}9o`iz`_6n5>@yg8ex;u)P@uK$?goLkDM~}9EvNHp+6>+z+sHzWKK9cg+7!~GDQSc&vBCs{5SJ>+6@`EQN*&Iy8>yCYuQ9+pWNOit@H-<EQ}Qp-KEO4pr;G2+0R;c$iXx|IxRx8Tlhjqz&oK!8#Rjzk0!6k=u(V>{v9Rupkcq6q>y*M=zn7shKj`6<#(y>NwM@9hsnNIrQ59awyxD`ZNHOxA#8S6181>qSmM2kYBSpxTElXYdi-!Tk6vnAswaN!2xad_KuqH;==Avi`DqDDzK5%359Rr6*R_Lm#u`%-l=c4NuL*kL9v`<Thj#|^Hh(48@0D4MUU&%j**W5vgY0=?>1Xet?7Jo>&l-%en@^Af5&TJQ4vvj-PgYoG_5XgH>=&lcAuD@a8RGae%Nr9-Nywi0H9z{Wnq9<8lm5%vk?dqM-!<%w*T3+q|U@cUq7gawt!Gqg5NZ3YKHIrdLUqUo<)}(dywqqx?OqpUkE!#fIM%zw(pvzB|7Yv&*3QpxxWpTz7;?6s;%I5I~W=M8EjLi5D8$rXZR~vAh13~<hqkf17Ob5`(k=+Yw$<h?7Z3QlR5XB2dchzI;M$J2+?+-+8xccSDHkOa!pz3`ANgv?Z-0qc$1p2%MwWH{cra#jlq<x*}7U>vKo);y_&oSQ*K%^>=^6+19KZ%`;7wizUA^*gt4K%Hko$M+PG|@?6IqCw5fM-f6N;G{#CzFd2N$~BO(Dah2(z&oIMyPigi@T$&dCFvnfCliRaBI#oceCQ8DWgVG-D4#?#ya{S9)?G|i5~}f>PnLyz0(x&r>(IiM)L!28e>F%>D5L!j!_6MH)8d<<foY!??FMQEZO{dzA9WUd;*9ejzRFlX;&E}X<EAZwsCaqVFzF$Z3}dnhQ3Tovx}h~Gr@%1`%4<AmxKaz89~I}K!_Ik_NwAG1UksYqNFp#vowh+?Bk5YyOVK%V=~jOGLFhk({i+}mL00`G6x2+hp35A(+LylEsha~L_yIFff7c0`$UTKiR$SHcswL}%eszA9ios_TO_aO%q;vH88|AfPgOvgkZQbvg`hIh_d521Y6V*eZ*vLMED8ezlO6($nJ?)e8^<@W&e$%-i_e*+b9rUzxHIYbf$dUH{mFt&TYN=0I)yGVqlE{qC{!=ZdUsaUaGhodoXbu@2DQ@8yyhKLAe^E{om0J8YtcSz4M;g(&ZcaaVNb*o;;_1GZ*T~2A%vyI@<<)FL9V69Qfjn*Vp*1NMDe<GlAvBjbf<|*N2ENtFj`y&j8m~+4aWI>M><^qUB|%)*U7h0R#Q+>wT*vG)vYKT)QO~`lkJ5Zl<At)<kTPm(oH=q5rj?SRPQqusE}<*2dG=DoYqxZadaLCDq#w4Wjj#4OAlG$ax*ZdSUHpg0tGs*u-#zT@ANd4EVjP3BOq5f4jGJ~ZC8Uj>B4vf?Vhc_LO^>d6b;4XoEF1cGn|fXxz1g|ac4ka@@cTOv|;BHjkm57b~GIjAes185jQbz+VzKEuAuT_)*SJl%nk7zsqut#rC2q1PzBd9|G{-YdN0LK67@_~<V~^Bb2Go`W*7JND^f)HnNUsjmp;lv6)zQ^>QNPYDOlo5L9#Ce$9^fig4wqSmqLbF6rlgnBLHkZoiEkr^oEA^17y?V(=LV-PMC<f73Ck2QscZV@@-E>rR^~uCYx@*Ohu|)U*fPpfkt8QAzp9fdsv$ZH{rWK0rJ8?UM!vO0AuAEnN@+$0pri;`HrXW!!v`xu4!1(cI9gQIff}c^Tsd>y<{zAC8T+0_^%WX1iKFZG|5gnk5*O8ZZJ7Ttjz1=udCV}`d_Ayq_Zx({&egqijx@T(3E9Fvj?XsCkNBedi36d9Z{Z#fld<f&UQ6eK^C(o3$PuXF@}D~$vM(ZOAymj-o!3>OR}ooW-^5GS{YHC!R>}EW~K?HDi_aZr2{k#-zM5(69_M3rlbRpd(WAWNFnFXjMbhIz;9$;3ZN?0N4cp2kG43m$UCqM-p%bP-~P(G`ob)0ERgREX{OlVw^R!?c$)LVi~3J>VkPyUGbi#E^h_^hAkSsK5|CVYH+>!DY1#a_b0`jmFnKMf;Qcpj&evgtX8G!?H~)WDFivm=hI7fa+)6~c){6EfVkP`jH@`(b2!@7kyr9m|YHPcv{ksX-Au%ep(;?)N&IUltPlz{9&;ZcD9VGT};QX293J^A|@|=42ldr?Ovu>=+#8P=nO9TT(KPBD;7~`>Y4Lj*!m?2F0%%J*8b(i!`b&6X?6}ObiX~AVE4#J@G{NA7N?~bTr<5+>DUIAn{CM#B4A;_8&84=?@M|G7|fDF$>^Oapc88c*Nu)K)@IHaTWpZ+cauO(A=TO6lSUrXux+xA0*!1Hpnfz-?h#Pv!Ua@r5%xi){ZwV2_H;SIZ`svHRnrqsnx)OZ5*!r$aAhV<CXH34nYvjkgZLaUyrpp(4Y{!g!xTNUvd^YKr18L%d@+u1<7tdhJxcTX>1K~jINR2Z;KRJrVW6u?O5p>Bl4RaN)eI`vF5*&9KS711}^GHuF$aS|1(XUfJiWlGuLxK@rm9*?joPXhM=1(a?191kQsDNA5~LSf34PMcKt$LO*IveJ3(>8HkYjE$@F0ki}%Fh_6BKhipvAF1~uIz&)?I(>87z9c(h)T?uvJ<d1?C!ranhs|DauOVt&oMOseIc&(XSB=H0Lent6(l`wOZE&?9!Mvan6iwtQ+<sQgCNRxl_`m54g;R3;@qN9S*_%eo<{9vAkdwZf*(L`iS0wMoq4=~fj&3+&k%gg7&%o4Gy}B-FBd(x1YFzm_X&4yP<`kPIhR56l-}D~!XbZ^D=tM@$iT&6qy6mJCEDo+x%J=BY2&_Of;hSt4e?>Rw=%jrQU7=rkw#GXEnPCFY?MZ>-Lhk+FF+0Q`GUo`T#-dDrG}8ESn&T3PcFgO8{3?7LFN?M)l{kWB=#q73f3~40H8i>)>A{3~2~5}1=}qM9dG6dnq~IE*Wsoi%3l@`!BU`Rz!+~)jmDL?$(a2ZZ4}LX6Rb3*i;3(P^j1N%Bx^<2?(Pi!Ge@U{!k$~B~79K8}_!b`W-LlkAM=`Dq!gxBinlk#JYHkrdQ0=fn+YcbBSuuZrav)#o;?2``TwyHJ5ewfj6p1?&GO>UZ<|C8ZeBKo30>{j1_yqy5!n{RBnJ|)_oII?9A(TjJ77_i5VQ@BLC$b~7tv!a&4ffVBON&0Yg+g64epxLX{g+DLFYn!L6u?~`o-5DJK9I88rLWE5uF0MR2BtKbmnZwCCLIy!Z~)iSsDOaRQ5Ts#Os8ADZ3ii5hUEMTBA)CKePVC4E9RLEyXPG>DZA8eY93ulK-U%{uaE1xYOILOW>7VQKe9?u9^h1RYo)$iLVWC9WPErFw&Z9F%C!-5u?>w5p0l;H@f2`p6V?m!BvGe4ht!DvUXcq~6_AW!F)H>c0x~XDcP)7?+6w;Db>2L11S!w<9iuU)lh54SFaJU8ChEg{%ya$)43Ize{MaIslU7&KgLh4rbqg)g4#}X$sEw%S-7-PdI=vq32rNPt38yK{vYBeEA&2%1QLF?W3p6X5f>|Tr8^r`$UP!nK))9nPpno=Iu&@B5q^2oM=|HLZn;IB3Qs(a15LSXrMkZX79w$0kA(%}~BKOW`@+JwmiNbJ@in}Ue7YSw6H!-K|pI^<eNdu)4B^Gm=rPD4oDspH+WgLz_5n+P`9B^~ArxA$)?o+X?XyKuOG$?YCs#~d?a=7N6drz1!kW`4|A5|$ClD)$D#S!bzu@rz<#sX<i4kFYw2<zmqpExlgLPI&#Px5prIodnzu6<eIHMa_2Se@)2php)Kq!UDjPjxhRyZN=-M%o2>X3MuXy6U7|5!uw6o}=ooD&e}M``7i%{yKtPac@|h?n0dMO~Gs(dLxuQfyRI468%|Hey`l$K{<*cV;I5EVV1!gbp1<Ko5#k!OgS2alJzOY2vA$JH=h-Bn2pPCUvNOw0_6TBHdu772G(fcv`M=NCita#Y0M5^NNSafxbkD$bda|+*3GF!rR=fwta!)si6RQv%_T6go`w`c15<YqHDbdd)C@0SUsC{3>0?<FYBPj|p(xmIS*Mi291*kUR2X=Bd_8<Q(z!O5L_uVcMOgOv011zvBPE9edKOks?I}(jUIqhjZlD<eC^;1vwbDkYxpF2GpPPjAHiQcTK_zkJ;5%Q63QIzDRQkBPOkk)2|FkCl&14298**+QN|F5lYd*s(eTdcs+zb@PtZnAc4Vbpf{^!9z!7Oepr|PA)rY#f+FfrGm-2&J`KVE3m0)@aKKFfz509%7;G8>2<xX}BU$5vUz@F6+njW!6Dw`v0$0aLy#pc+8~<&Js|x0Lt;85~xN*!02phim4MS8W<zzVMj7HM=h-<a=F>KS-5Lj>&_<dr(&RpysY)5+WD8P9EtS2mhMkjc#T#B)CK0xFe381uxcPB5$I+6EAKf<5?MZhilw4VeW6bL$@TocQUcgv<gT$J~TEy1lAICqUCtUu68tWp;j^-8b>`H1_{?vq+SXA0qTz{HcsCty=v)3Vxq5i(iw>YOR#}2f)KcpwOoF@CamOkxQ^Z?xJl6FkvxPPjI>KUZA$;EOEq!~N|z~8TaGxr;X&GWU>dQt$}u3N#_d-T>MUx+#l9gONC7I#_gQPsCZzZ+-Q$D>EFdm;EuRH@L6n(K<ovZ(%fETKn5r!K-IwE=&K(}3A=7LGO%zAtF@$9RrmWQzz9gblYNf>WgRc!-tYfEL<+y58vS?q+>Pdb4JWZ-txNtsBf9vzNZ-oP6RiXc3-?I$}d}Yz3do&WUCTsdlv|7k{1EgDPVWx&bOa;F>lQCSt=*X81zi8sz^LmO*5_B>OQ=bS!z+e#TDJcha5r6g^&^Gc45XlO@e+_sTK5EE{Qli?d|EMNV#PWb}7X47CM>WpoS)YWXUG{k_E0c-t{NiXD2lZd96^zxss6Rj=vJMIhu?x}d?g|nvbN2c+W{X_2FnyGts4aS||ET1CX=|j;g7A@&-vKq3Hq9}~rIztgFby8?#NILUB&<D*;K$_9BKvF`@VgijEWqeHp~<ud-hfGiaAqW1BH$cQPxCAe4GbqD`=AJ+?8MxNIer$g+q_e=cWgUmKE$NyB+GMcz)xd5ljlPTPI_G*U=0N+zCz%gG2_uyHFvND{3jbGQ!Gd?PMjx5wtsp@xWBA{X@chv_Z=HTp^^NWtM4$@o=aV2lSq#d_NU%0&Nww3FB_!RxJQt(=C7d6WqYU7C-IF23-^X5=P?84oc%F~{frD^J2Vy<x;MR=$OAnZc<zwcWy(odD8nRwN>&K{D9nfz1vJQH77fh0s0@ATAoE?q2b$PAM<tw*mV*%=5!3q2y3cH3#e6TmL41oc6q-J?Y8~QTPGG7xVF{?(OUShOZ22%|!7BN^d$ctPdM?SSNc%Cy0^N>{Zthn?NV_{`p?j0C^eF+IvX>+M_*BC!TM@w$kLBFa+c|DyOPsRIX0kxFQyfQnV@(iJlJ`+l4KwCo_`!t_wsTL1_1M*dx@`1nS6qrVaM+j4X|5&bA00gu4_A6pOVEa*Z`OWZg$AKU{C4&(fCGJTrXgD>ZH6WqmKAQ0%;@BrgL?~tem|3~u~@1K5Jz`KQS5~x@UZfF`lf=cYU!}6DN|kh0@^^&LTQNY8sU<zFFwfP=z-5VYiGoGeGtZL#mR1{OOg;bq8U_8U19$UxoB9xRmToS+(}yABa9z)VNeuK((GM-oKmYOwG%>?24{iMup7jmw9IXgAq`=K!|vKI?YdJ4-QEv=Qp(04cI0Uq2^|vj{bx!Dyay0ciP7Hj@--1TqZlA7E|Sgd<gVug3Rj+iZ#uzm4j`oDVj8dTfCx&l)eVOpg6rO08{mqMOR_LQ#k`BM#}SHF<kv@`k`+YLg9U^=d7(6UM=z4XzpF;25aw6&)UNZPIR>aSCX1R&z$U*OtVvC*kp7nk`$2TEb{{~(bE0E0j?YXF8?EkFyd=M&Kp{K)_><=GcTDp-#Bg-4DnEzQ3RSJcNlEyUCSsLYm9Q~G)$Sr535d|f%G_;J!H88v#Js4Qs_+AIn-YzafvEjCTH^cvJ5e9dY?i0TZ8#(u6^H`~HyPi*k=D4lC)N8KuvwA~3Z^nOTamj32fICas)V{a@I${#j2;6i9m*!RQTKDw)6%+gszH%k*oFIF@NYB@(Noz4im~ivqH+@+A>V{7RCdgv1=0d>2xWN|^!lJuz&hh4vmS{!+u30(w;w9cPTGN-P9~?t4-tA5T#<9!F?vTt^dIM<<gY3LJcF|RsQgg*)1j}_1Y?tV&PZ0JcE}Q21+N2cFW7$67cWS9E06^O;o`V@O21=y;Yhh$7OHg!?`fg`9wC<ctYgN2-&R7c!G1VA;4@4b`zAO64lzJ9TL5n@chgpB0BR=mJVVsu4&_0-$vIn+2m6v8-fzxDvUZ4wo^lh;(s0v0WXvbTo^KaUzfgzJD6jvur3n$A(KKc;wqPGh4i*Rf(HrzdLi=>BmEr#IPr4Oybr$SD^p;4~?S&bhM*3n<?oBHBdT;RXU_de6QJ%b?S1;^qpy`$W5=QIs9moMDsAI9kKGourV64H+IPb7w-H^(b@5tMFOth36XrDlk#*uypP3<Mpbic`4ACxkXli1qVb<HvYn`qBz4plS6Ex!dOyQ!;N<fV({UM`3J;tRckeRKiXONf0IVFl<-p<908Bndk>&@aOc#X#)qtzDx;Cdr9eN})xAiwj*Xf?0j4NDm}pRx^=#>-2*xzNb)%V^KW*GV_z!2(Rx!sgMm_T^jNQ&*~ZYkY6)A{NS~%StRSlpVU)k0a^>iTs<K}FUSh}&eTsT&;z5iZ~{&4x0I68oASo4?f>R*9OO~#ZO#qE4gY`5Wk%IZYw67)ZlMawb`$Uf>oTk^wwT06%_f`k)&@vPviHCYH&EjoBB!7Y%$e?*M%y;Ww7%0=$cnFwCFL(CbR8YGUkz6LaF@e!8_3AZp)&C;g*hDd<7_!*%{t$dwxY-$_7!wD0?kZjDXjB^#)s&%GIz%WQM;bR!-a!r<0j-PA8Fgja7^7US74%DdgVY%oPegiUlySx@?yWj3#z25tLWAaFvH@NhiOQsX>a3u-rWOnd$zs2`F;yzyH1QECm_tB>_yaZU~lyT4iuXga9Vl<v!IoDmC8({pywXNl85-SZISTjsh59d06N=$(I*R~pev*q7vm{Z8>>Sk%`}Fapxy>^CzUkKPwl%sP3xt?@`mw*E<is1w-wm}8>-lV;zOPhJ2tZil0kBt?6{)<6Ep+}3k>|~fGUyr4+TZUf7YFMgD=YdsSI?g?&V*0OTydOdND#4r#uu)-i<*7nQg$18;(4Fsa&<NKf9pN2@H%HVb9WHM|*JT9Mksn`)Mne_#faAfQ)VVrYSQW>h!||)`Hs-F@<9+c6OT;hrfF>M_Dy!&}$}ulc?owcOM&xZWhdnCR&fqlQnqi0a6%#9CV^nBn+WL@<s#yEKSbMp_NL)Tw0<qImeEA;dShR!ff4o5yyL7%ESIxHSs$niM&<Xcn~oYX0BZ`p<^Qd8%Qhlb-uX{!6L^_w~KPbgx$FVlO3XR-nLK>Kp7?~%_1M{4&q(9kT5911%c{>56dFl^1lbCoV-}<36B(;ati1WU)S0;2IpYu*wvgWY)WeH3F2Y-bj!xp-b7hwRJN!$N)JZ8JPu*q6Jm`bbFT!Dv@sDx7`x(Ft3-<zC+2f(ecnbccFO$nKVrASZAKj{{~C6PxR*>qB#$yy&uoxwd6z|<SY7IAGsqoFGC48oA9SWVoW@{LHic;nP`6kpaF0FFJL>4(Y-oVZLfg3AugO@k@yVhkakr?AqZ|%0bAjxlY?#%9Bn~mNY!gyQo{K1lV!*JtA4N^Py~a$!m%Be&5X@1KEH>SeYZ1~We2s=J?(XB*4cpQP(z1YE5v2`qF)*eKt{ij}B_jv9VK{CAXD51Afpf)&*5+?bKl&g8m?y`QNsn1KHaBfy{b=L7*s18w>OWtj;?J+9H4@~GbqLY#=EB>IZ;v9Z$_Up60sClnyB?2@pLHr<%lOc&1tan6k`ro-Ld2o-h3KKBEz6;MvvZLKEk05H0RNGsb`ed8{wbcA2}J7QiuhX`Uvlgwgfvo8hIFIg3&hRJvDU$kTKSoI@glD(@?@tRP+t<m+C=xBC2eLu#}~haB0+>D(w(cb{}Ak#6>Q^CD(JRq*o>-x*JmAZhDY}7$=P5loF9GT;7&O|pcid=i5qwBY4W+j$c#+zvMXu0Sh|qTCxtm+jtI<gTLm$U<)y8sqU^yYK+wt-m9B<0<t4u8AR()@L5uG}>kaBIisE!p3QCe5fgp!%^RXoUcJI;2kvq$aOWA;fiZ@Fy#p0xzZ_kpY5vB`%wSE0HcATMoS$CEF#M`NMh7yK^Wrmr>B0Zqn1S~W_ksq1$m~Fl)j);E`8<$#0yqdx<wv#VO#Oaax;FKA=b@YND=n{_}gF2zKjJHDiH4*Zh^+oyF<G>}nKy^y!FylA8mbaqU0cRJQ^4aMfpoKDBNl*YZ9iE^PHE;eg5^|UDl9geV%LI<rYyT6tzgTSe!_hmxA&oKRsC1z=(FnQ<yv8&5C+`C_?!&b@0fIIz_}I6e@O2I-4MyKCPM*1Z`Zc7f!K||Y)R7D&ewf9<#Mha3>0x%PMRyZ*x^q6PG!l91QR?q1X&*!KfW_gtKpHCN2+P%gVeuf?(sY6f;kXEbM|Km=YMD^$oQ{CI5QX8JXk)&80<mP;(JO@utBl+#w>lYZl&~$1kjB6?+-_+e=KdO+)M}FMN172svG+C(&5wri#dbEoK>%Hk6?mLTrfCB)F!^g;`;ltSBQ?yQWCOcY_axWKs+;1FCA;igo0R0ls<X>EM194)+-l9Z0;)0_H{BPBMl4PQm6R;Vql6o2)m|Y)L5XIZ_0L=^k5WMZ5@IyoXV|lmQO7dZb>&zeA)+2t^rIi8R<6JT$U3EY;Z6o~!Q9cS?GRRy7Nb#i%6*jVN-90Cl-i1Y;~SO9h%weB>^d^YVD6op<|>C559wb_Sw1TS=Ho^<txpw)UdZIgp@sAaJH}061SU!0<_i_{Lu3AfW(k_BXy`PgfQ*j?e7XpBoctjLYcZTQJ52qWPfuo2T1w$*B>DSzRyz<_RMbeM(5=o#cJ)UtLF%Lhx79LbAQRp-;PY1dhn<GZSI2anQ?P>;xcHJ8cV4~ZP8GKv#mM+OKfyxrivMVEnXdEHV3KoX#TzF|3<K%10-wmGN|Y|8r5<x&k6Ed#P1}C!QxfwZ#9n3xJ5Q}Ub)9g^mwTnqShJ*)k7dhJ$glnm#w!wbaH%#sT}?N6UN>P;>PZwpd=3cy29t4K)M3nJXn)oG6MI(#9aYn$42tDJ=ic^UuC*JJyMQ{9>0YE*@bE&AonLC3wT{Y6r?=}F%Ti`x11==4du-F(+k}RU7X~jEcQD%8o|iZ=jlST>)a4K-!2{1^Ar?0vEUgv<tS|V`aDiY!bMB;VikUD7(S!neUG2?rez0v!H9K(6SmGg_UcpVNcBs?z^5_8ku4O<t6y)2wl=~6Jean@NguX<bNHaJb>_*NThcT3Cs_2>t0YcDQ4#mdl;Qpkr<f@xJfC~7BAtC3KnGZmtkf1~dY7b;!bt;fB-SkJ8*=_s?YKSkSYnEgyzlnk<D|}G!aP~s_;5n5rS20sALPZ+SR?S0m@5PIWnXR?*KlG*wz2$FIwXQ)+_?ujoG6R-&s{L$)?=z5jn&WFr<No$KL{U2Xbjiq2sLZwxm6-(SG?(I08^%7l@=K}}<I0vPXrTQZgh|&yVrxJS_(^@71K`i>p1HgYB-U&q>YpMEDcqYY^Roi|Ay<xAG*=fVHajn8C#G-gH^A|(6pLs5i&uo@x-m-{KgS;;LS~JWINiYhG05Hw1~rgrZIrIlDG~(}WH+K8vw$DGA3-0!G~JEr4MiQwJ0o)&#4N$PJY>+C#KoQ0W65qcKF}r9wEzWF7Ql`;?fd+uUl${8DzC-H??z_|*X`?;Xip1YtO~WKj<Gk70`+ZmyIdUv;e3#SRAhE_$>$HK87#O=a&upC$AjEGG&!lrjD!r_FL!k)K}BO6Z=IDbXqR!HXXdD@JO|W}0?#QF^~W^9h1@Cc)hPB~-owu!?#)d;!^JC}`q1ny2V*MRvnWA${9k}~D|lag)Fn=?(DWYWF2g2C6uc~P?YvfevKtZ4Y|f>Z<{JqHGt*1L!Zml27Tib3ER$UH<5>U@%U0mCvsSSVEc-OEnx*NALbgef+TsN3!t5|%W6LC??7T;9iVg~?Qss2G^M}ia6lAYKc3fvu*!atz;M4I4kVIA)Z)Vj~9ivgaX>ZTJ$HpMX*mGR@rtt33V3WT-M4FDV?HYT047B}G6CEp;n7{>{<sT=<7p{y}kl9((fM{SQyv;O5dXkJt{U@;}OG=`$=`gMDPMzbOpKU~R5bY~1L`w^qr%*(WgJ;?N7m(T+NmZvR`^o@x(jriv*B%fdO;)KIKw${txGkOQf#<w(Q)!PQ^>^gR*b#IRlFV*Gl8lhy#ccB*Ta)E8F!FB95ud`9o57&R+Eclf5Qr@F^mc#~AFti$bqW?&m2s@O0`3NBEG=ZQeI*|Qz9W9eSnQ*SgTxi}v!r<gKQc6Kh`Cz}2#jsTR#E#FD}qMQmiYqkpQh^32yjaC%9wM}l}Mo9TcgZ!P*ZtKi=uLVg*wkzx;n*C5qwft`Jq5g+j`%cZ45^zQ`|sj_CDbFuc)-6?=S>bdTgQRfEtW2@KtuK`+OtcYKxWBp6bCp1$fsZJ`E<d<MK#)raWqzn%-xL7V@spEzNf=VW&QA8Z=ey{1h~4IeJL+9ihtYw&Y~i4K`d`y`wHA(?U3qQ>LLG*#2GV61SqzKoV7YSTh>Hc1;Rjef*{nA+TQZqLUIpOr3gAZV`?}*#{6_i~xLFoueOo{a1Il=AI$Lq%HhAUfdoB=*9*>>`x1vObwPN_dH|!Y2MB=y`{;qQ^V1fyGe8x&FExxQrs%A;s~%9BTh+8*7`mlagB-=gN_awpxpNB+)Vv!rMNPnx^cii`Kj?Cdh6YHu<O+GgPj2wkT?7-Qb_t^kZOm3o$?_RG$CJ-AhQbrw2!JXo95mUi5DPU<tp^?e53;y=LY^Phq4~KTQ7VcJ>F0E@$~;Xh)lMG$I%Jy+Z*z9w924l$I;mTe>Z9oAd7M((Y)h6Xl`N6Gp_*Thg>Aq!ID7O`0;RZXpbhQMenz})U(Jhxh;59M1+ZhNgozR!h$gve(%8XohB-`nW!p3Hm|7F$~y_cojrmnK>X7jQp~}X2%TRzV7(nXw+4Ii13jfVEp7`?Jod&s+(u2rO?R34g)>xYwQ1Tzo#aCv?Pr9n4SI0xT$KkF3Sojd&-K&MDXIdy7->ak$F5TQl5Zt6(+!kxg`ucm;<G3McL;#wHf~V!9k5sQPO`iz{=-C7OOd!){iP!-Z0JHgiR7d|`lb^lYBm+(O_b=Bup2EBiE%e3{u*wy&juYg)esT5s3{`s7QxT6i-eMTsd%^$ixidZsFk7Uxw8#|e`;mr-TK)FT4DbqPK#yOT<t#8fZG|IGe{ILH~WIP*W@eLiS4*)1z?%zrZMZfmbAfXY;|GfU^5Q&4yI=&i=;~%D+ukhx-u*S;)yzebh%w=l=@O&*S@WdVB`Yb{&+lb#Vr_zn=PIsDrGT`ruad6>|7o+EFM!X=kzwElQ!7J1czSIupE5D5Q638qKOAq=fh6;Qi*|rXRo~)8ZCP`FlOuY9>Z1wu^sW9qWxPgz-B5AmELNSvNCh)vduJimlMvl*4GH0CYLf^1jt4xaG*D@4-Q{oYZD|8k<!P$$TvQ8AK~C$9}RQNx!CX-D<6Z6BF6`<H#}+3r@ur8LRb1yDLU6e5tCIH)*XiK%C{<5mX5u_BjyaL`$VUbzpAfGY~*;>qk>ZUCbkPT<vtqXVP18XMKn$iWnVY}8?eqst8r%fJ&JJfZ}cybvvWYK51!w9s2tVdf5JPQ+6TXwNb*M;IY8hz0NCd=p^_BQqu8t#r_8bdOPZthaCC}mYIr#{(>s(C=T41Ws+9xRp6C616S~aixjl6%(KC3tpyQsfk#cVyp>=7rHv>{e-Cu_KhDp!|W)%^~>GVokY%>=?E09U;rY2V7Kr6106TsgB$BkqI)D?wA9dA#dbB>l!93=VJ#GJe4X7id6M2T~}_j#>klMdnFwAGiMBu%ql?c_Dzj+UKxnv9sTg6;k-9kSm=tMy6ENCmM_kOl>jH!?t`rkTE(c~GD!KWVRVXLwZh?>PSCv^MdZG!eftzBnM%-o+=27aQraWzGy-VERXuLD2#?@=#dA>j19;y*p`>rzUlCMlXtpFc*Y7@yXozt6vLw`S5^`bg9?$%7axx36~kXPze4kr{)1A+zi=AqH-sUEZkP_=;-)M;$8x(w>{OjFn&O^YRJ@cq!s{&`2q`XRL^~IHUY(+;V_x8T%E8>e|@Q4Uz$&GRk4RbPfG!Aa5AonNvb&hQFhAB+HR#s0RD1~<s-DV_)Jzn^dX%+#DtoSOElpV0zbQ>+X#h1rPQo{2;dDT3F-z`b?sF!J<VEvdZdOY^rS4TFgy!7Iq}=UJ3oPGKGMw^@e2nu2%qmTy;8o4SkeqY<vSUL>YOvQocD4T+Qxg&x`5hA_B7f>rurqO;G}H>nY?iM@&2jD&=5r75rTpV9Ws3hNEI4sXvE8!f|}U_Xnd3rqlkv*ns}VQ$(VG~G@zi07t7=hJ~T+Ls3r!sZY)#E277QtzQ}MWtT$o2S(c!jUA!*R`=ttRqRh+Jj45=^wKKAH2eQRY?Z6IkkDj(Bu~}BOhoJS>5sHSb&OV;*FM$bRjMl^|S?TE5ZkL|Jfvb~xDU;w44n&-xLMK(C_AK4&-03bJXlnyBWNuas-0x|gK-g^t07V)@kR1%nu=<8#+;zB7n}v#Ka&U~4az?)|FBi7_%PU}PVL7qXESDRpO%K8^MIqvSMx=hE8T1E?Xm@bKi-<Eu6Nfi2PUfwrEoKmqq*C8D5#5!9#Jcv$tHq{I=1kBO$jXl-sPQXZnx|P9`8p4nI;sZr^%>-c7@K2K+OGEa-R%5y<RG9@Tjjgbh7QH<MX!HnzFkBukjynYD~>RnS%}R@Dz|X$-}%je3pV<|Z07VUoe>E(=(^DbyRdk&2%q)p&(9ZNv4PN#C>H9&CgOuofGGmhbtP~UUIe=`V~G`J&baYwMy@MpAe0=Og0{8680t|xd7Zk64khnPQN=z|FG4gmhHQqnc&Sez;yMCwt8ReY^3j9l-pWz3JFD*YTugADXvwuk3>x765D70JHHRsLxM~a@<6`knPZy1O*x{RyGmVMmdKrg;e!=f)hZ1lRTweHnKW2$a135o=P1Js|m2o~!PCl@E#->ee_9Dsr%P3<r83}7!IM%&n^zpIY(e0Ck4;L86iL)`RrY*T$abmO~<JX!h4S1d-Q<Uk!FMu=jP=$esO(7IsY*j9xC0IDgrHE{9iglpOBvBKY*btzX86l#_0ehW=u=i~%VBH1Hvz8?<TC8dKRqQ+Wdeax7Z71woCT;&&di1&e87P%Dx&qbivC1Nrj$JfBuXj`~xP_hCDvE2#FzE2N(#^EbGo3c^ZmoSvA^%Vtvj2vDE3HXT8mj5yU>6c=3f?r>Kj<~6u^u@?3nIRVNdqak0ZXw9Rh-C^X?p$2U_m=DZ&kWylue5O#t<JpN|PkIj+e^;$7@Ky)fvh0;@Bv<W7a2VUi<vlkffn(<P$_jv8A;Z_~1iuSaYxHW%J074;;O}^zzVfPaZ(7+0H)&T;hW?U1U4LJFT=qT-imMd~;i5?)fAe@>fDoT%1%ac&yK@ujkV%(G_v_=Cw_p5FiUCAK&-Q^LkZT(gq~579GE{LrXPx$t%S`LT%f`0`zP%{}!Pqae&<(e1vaPXPpikQZj`JgVdy3!sNEZ=ZfQ>p}gWJ|JsJIFh1@QpB79A&0d~slfZ#>?Ek#SOY!9zCJ{Yh5SUyB_z#tyoOlzs-33b>qrVy<|4!lx1{uN;V=Qv1fAh@OEf4>Gsma)JXju0_VKcg8pMV}~hmZ~^?nozxlYu!lt*noG8Ymp#H%Wr#H+L<`V0MAByst2jJ4h8ag<|kSsun;b*k44@HHvj-Va2MA+)opRFGWF3?y9NqNBAk1&zGg8t^`{ET&p~m6SDrMbA&L%Sjkh>GJEo^cd@FR9lTCLZuKU45%>L~332xsXL^YN`wCqD{x~R_6rIsCyo38rhWxX`TXkhN<O-Y@Hwvs;comOQ>C-Z~Ax(jbMzFhrOVBv?dzArzSNO%8f!C4^0Fy%^qvt^<u%-VdnzLzZ1vEF2K`x#x7NvM`dgEGzA|QF6FOiiufg8~TGSVK)-vVphSS^9W{qlGF?NE%}u38^aq9U@Vq*8EDR*filtA>dc`emj{TU}FeIc~<iK4qHHRZv;jI3>24|3DO4wckJIO>7!)ld}x3={$Myd%UC_Kp6c944BR!>73F}W7i-vrUlo>w={Iq4*<)qZDxI)>QZJ=<8FX0wyhdSRzW+lD8-xBwIZDiTx;i=W6Et+7N6wryhF~>DzGTPw^gLm;jX1^9o#!k&ud{Ep-6FA>>C{pB8&g;1B#yi$iPHS=+1s6#O#kiBMc|}=TbbcU}ay~*>S(EDPaqFtDke^r6#QMDb!>(5O<!cpcnJ^4}7WP(xYf+z5j<*7vm9KR`$RIm~maMsKP~xwYTRD3)kW@&nu>xjxF4=;NdWKDXPysvn8ACppTKD;3=}${uWaALamQdntjL)41`2}U}-jWQqW;PD(f#$AY(VyZNx#7=DwP3@vCUUecspP5&+sSbJ;CDwsDv9UD5<2r45Qx`}b0rzy^!VNKDVHs6e+}0)NZy>V!qH4$H3**tjRe6x5jyU@F^@r3lE(k<CPIY%`9M>YOC?II!rcFo3wa?}x&me0U>P9%?`*PRA*Zne`$n4vi()P<R|;+xZKpFb`~dvB`YfO;_dc;%lX~gn%j8k(5>dgoTpwf689?%Enq@Sp+r}tNN;VN&7%=kDgiZ+{l)1Ktrf^nF}3_$@-ySB#OzJDrw5yX@eBws8`KFZuQteJTq~*XQ<ZEOd6TfK{+~Z%CJf50a4IS(!86(8@0u_K_ZdOY?<aU3*m!KQKsljmiq0dk(ATQ#Tatt%4x0eK%a=gfMMhWn<Va*&skz=Az=ujx1m~BWd>E@fHqF7g&{Lrg+x0ype-j{nNl#Pb=vGM>})$kzZC&8AC85<%a+REVCsefUsaV|MnJqphWt(c@}F69JtMWp*+x|gHQle&8&Q-~5vuEs4bj+-mQRAnNH%vB;A8j6$bR)H*7Y&b;Zjoo?Q%N~wnPpe@OCOq5dz=nm4m-7u$(DKRAlEDM;+56EV#c9xQ0>8KNZ1u>=~C_QCGS*DHtXtxF#T;<C$Bcp*U6nxf>KNGQkVAXxOV3jZNTw!MK8sYo`9u(Y$i_!h)`ciyj;1b<`Z(whZu8kwkoCKxMulH&M#u^U@G1LH!UU519+{^`ZaZm`##8`%FH@?p6i^^EO53nawEmh=oHDU_XQ0a3%=p@%1Rg8af1F;TpIf#5E?J^+q^5QWatZBOM$?YkUpC(n-oTj8tRUFm~;kx-4f0q$J#(zR!zUTBAR*i<)!EfU+*<$(&7w#npqVv~oB2iEX_|1d<XFz*|^=gz|q!5H`Dp7%e;KxmIEKc>@t;7%cIJ)UECKrmbi?f~8K0Zb7nmy_4Eyzwm_6S4t$MuTKeBKb9|!KfJMr6NQXZF$^<JM9e^YB!w82(G#i~+d%ll*by3{ig+$w+0=mgnnN7~df(m4sY*B&Fx=IE_n*eRTu3W8ZQ-y!<#<iNk?B3ur{yoQ{?h?#NClgVu@b65?RVy&f?`#e`$7gH1EcA|YJBdtFs~90@PSy3ITx%YS*J`_5{C!6+GhHYwbcEiwShX8jRcP$YaGx1Hla^BT!#i}lLPFLIebF_=RFIs?KlkYi3D1lbDPP$$?|_@mqHH`oy?D8si!a8z-MY>8;f-;9*&Wj7kGlDIbr&}hxtAK>gA!NsFS8PCpegu292j8UzyvP8+L1jDI?l}_lYV>M^}8DAC2u+r9{;Udr8XeC@8kVPLEe`6MPof71H3Lk8lMu>-Jr3L0q#z_u77%tF7GAMBCvudPS-0bC_w_(Z;u`3x&MPG15(-_)s1)Xmcp4EB92wZnAebK5s&XdTAzP*R%lMA@7{A5!sqYFF4{L;_KAlPAkUHL@~>fsS@qFfDtRFsvU}T_ynaU2~)M0daFIa-+eG}jsZPWe_}R)EwWf~UNJk`X-ln>0~RQc)*j;%>_^1Y?@XAz4~Xe4+MwNr0&!w4OnmL`qa<%CnMQavrf@&A+5n1KQXTD4=9q3nWoiLktZpn`q>zd^)_JN(ZMkCH&8^d)5)NSCUDeTOj^q~I6|eb#O<=v5JT^}O9vZHp#r81evrDPIMPk~V;lDuR?c~^meLWa7Yyt{6gY%S<+vRmL0PY-yOCPc-D63Fz8?r%ljL?Pl$npW(oZ>CZXK${wu;$wQE&hG!o$VN~@c!Heu1yezEEML)qv+5BY6!$u8MZ~bpToIHS&c?3*{3NtC7sMciLaZ<Y&j#+wAI=k6eNj_IS@~nuT_Ed;7t71rtXc)NCMfZgfyc|TAP|1Ovcnjv#3QgtaVg@nRnvM8;IOt&pg2u$+N=99Hz0q<P9Jcnrz<mdoQ{(sxH?hb?Uhj`TQjJ%cG8d-72c5v=3E4v&AQ*^J_haZ}$XpV$^)DKJ^US&~+bxWhs~L_r;Dg&5M#*MBWJTmF0Y;)9CzQqAHy1=RbpVmwx<gF!P&)7c=eRXr5l7)kYI^PyqCg2S$#DwEhqT8%K_a{4VxpL1v64o(x=%RtL5aUc(yByIC<FZOm;10t<PkaPR`%$gQF>{$IkQ6_8TMwGuWmQ%Ta~V|qpG)(XD}hpQ!RZ<K+eueVBmn3Cha*@#MgY>Q1F8242l{zUGwZ7|(sTPfdWXS`{djg<7}@>{7tP>YXng(izpt(#8h&oTR4Lsm*1^k7sW`9zKakT5YF7*|zlxf>=RfojT@Xf_?hzO<-ca>><-`n70xKpPF&l>9F=5>}WH%CGeSx<DJct0c-xbX+As0aKWV8E71IaS9RlAv+Hki0lybGFiJ1=AyYZwd}*E`QOB2e06MA^fY&j4W`M#h}T1Nu${e^+%%C{x`b*rWgiUN0DctFXm_@Hy6>8w9i;VdDgZyU#s`Cryx`a6?kJj*eAzBi#;;^!DB0+iEO1&K!ZX10q`!H=?D9ViTUx>jFvlcqjxDTwrK5ViXmZ}YRT9p}L}tZi{v2))6+UbDK~Et;g*o_rdX=dm3i%zMAUkZP^gdmKu^@r;Ikb~31lZ(=4gpSbOy)h-%~Exc?`YsxigW8JgxbW36c$U+5`&^kF|$U}84U*9*g3E+#@+4ZlwgO}YUz;nt@hjEU_}@RW-|<x-F;+akN^V;$ct|rjB8;#r7^b+T<j;iK)Ci?j6=&`Rs{aaya%8Bu6%dh523ouM_ah*?F6fOhhsJQQ~25jib)<1nC2prE{7Vm-u<c3pLofgC8Q7BH5AO<*LN4ZrzZX~OtykNt92TrD}NTrnrtPEifI`Z(B#M?<VI{sVhA>Pt+Ji8K+b~ysIcisBo1q4I&1kyK*9(^mC7}c@wnjFsNy-uG)X<f7!ef<h7c@BwpaT=<YOzB<X={rg68l=D?#2F8dak6gAgeq+%Y(52krW^2#1#NuBY7v@nHHn=}kMF`OGA7WK|qs{Mj23snx<;svLJB)ee}{Bg)M$X!<%}w169C0j&ZIY{~R35Lv)->C!yITW)NI)(L@P2Byo+EWz<iEm>4AZ1SwW?evO!fAQry*XBk%6t8I)n?~YJs6KnD?oRmI`Zr5}Y-QZmO1N)quh`qv0q;ldle%dL{a4fR_>inMtp!K!v&1BIFBXx|iyvOXvG_{HCue17_!mJ`T8CSuczQoIKM@Ev?<&wyMzmtBhMls2kU9Z?8{a(cZp~%N5pbKMY9R_KGx!4Z-2*irf+ef=Tz@6S^3T{i-0fy|#(>xl16MFbNoouK`r#JIk?^E-w$Z5tW5Gk?al+pHzdBOH`PK9}huT<y&NKPKhY*uvU)&(*#fd@ckF#_cc~H{XW(p+<_oqR_I}$hFd@V}YdH$OR;jKll!ViH+&**Gc%6P%Lpnp<D{}T@&;W5*E7|ROh&Pm1)>5~^&UFl4sR{ADZS-QECx9DauNsq|TE%0&;XjmHmHib^`1~$L`TBSXyG%4(^axnFIQokV(&#;hcDJ*Fo_>rUVIZJlJVS>vx_sEbGD@&S~Ni<=&oF-*dq){+`EF=+DTWNzU18d>0zHy}$?V-dmPa4x62i(YqXnZAVkG4PpA`U$X><b|{>05SwQ>vcv{Kv`LGa%^+C$Cm(R0VH;QaD!~Vqx<=ojlN+BvG}it1^@gOQ%f~b`Diaq96L3@5FYdZXi~JUMRwLGuX9u<>-7Tw_abxZNel%fOqxvv5lPCu*tnJiWvNKrXHuNDH_;C)-K7729^VCa0FUh6+TD6PKu}vC?G~cfC2-?DZz&6glT9IR1B~${#!|VK>r)WD~e_`5YP5K@UD)3+ZF+0_jTFbn|4ZSNfHrdQ#+fYC<-)12LiPNtpgqe(pgfEMI)tqM+hDK7nwo{V@GBQ{r~BVA9vD8;d`;=^ZU22KeF^^Upb+C_n%R=^V610{dvBw&<VF`({}UGH(|Tz{<y!lUrIT*rF<N+59O5a^@~vY)Nn$o&wqFSV)WM;>A2m4hIROcq6Z2>{yfh9*UvpjeY&n)KO%_<`W!la^Zn6BBN-)(|DN-kEvv_3)w;EkHll)nIMPPiM%qRkNCVN>_*^x^d2M}!M)V@0Bw;+^w9Q%<_0<rQbFF@WbU>fyILgU%y}TfcPlt&s>}}VTY1U_hVq<q12*~FH0#U8<G{{gDgtBUsa6Y#r&7I30eR*pQ;UDZZsWm8>NEq`6r<+J%lDA_}h5~^=8LD}FQva4}G+&*%>S}i_*;MsRH$m6aJ8$mOr>ZAewFWCoXtix+M+YTt*Iv~|`@Gks+9r>4##k-YCT8tpik0;GF{vgXkIFNdQm;t-u_u|$#7stITp0+o45RKwKZymOlUPRmjK+Y~h$}Y4Jc0lL!s;~tjh=-<Du}fz2xiLfRojV9vKF%k%lc-yos10F5!Sb)!&<v;a?+xkNQ}9J8xo_MRF~59wzFEhwW9f~rTBc;l<yE|ziO0SiHi2d27}z|)SUb};@>5{s@B`WoDq7TJgNlfLvjyL#6fwMW2!)0ZU0`H*s0i(Oh%K@CTf~^rehtdWtBy>tVP`N+mHnd{YPxG#o}Yh5`=D>MYX6O+x@|km@9~@$D>(|YL)s_pBS&}n$vYTm6<A*l~k#%*x1_kvP-#Kcte-9B6byT_Bn6Yn>uOCq!Q6E7LEy~Lz3y`+MDH#qZTA&LmePh2!#^Ls5)2{s9H}IrIQjxs_rHw`lMCyCl(Y<re!)Ls=1_nJ{^~k%cX|6gf7wLa$zn>K0=vYP^PuYNrbfKt{R;7^~x#K<~|Tn%W#Aw57f$PBWF~aDwA=&SEf@Ldn{@m5g|=4t46gBu4bAA2!qb0j|sSienC7Tt!)Pvxs3{{3}h?FvIYWeNY(T4!CB^vTMEsuby;JyW+}twrWjm8mkZ-aWV=qJNvbV*-8NN&&sEzxY~a{6!@-(wv~eM7?e(+S&n@u@<H=-W?kAyf0+J-%&Pg~}PkZ{r{arO-)qL#VNlEj_67Oo)eLAPQK}aXDG6@sP361zQ3y<4=A6-`x_K4NSk{?T^R!NiW89VZ0IB^);O*~^WI+vARNmF!GoD$fwYOTTLc8!v%pAl2F0qwgHK9%0`J3id_{QbvfVt4ZUucV(y0$92PW-TM~_TSci8o~b)T}@~=w4ePTK=^w9yZSIVTS!9RhOhr!E~Rq4TKN8!W8F{@O%P#-E<_!oDB=*=e*4iEdWU8sMMbK~2$$}B`L3D0mJGA9TQf-Wv1!dPn_UbhL&9J(tTATH!eZD6ZbAhOI5udGeLP!1)nMTQgo%gp;e!f_iirsb68nMT$@x0ggbF+mR!w3|{k4R7dQUX&!Jh3TcN<%q7DM(FCyAP1?sM?DN+5I-N!!NeN9hhycmL=n>NTwIJVH8`;TW*17bPlU!yOglj1)v-6H-L0Hl&EMNH%)1;V>9n)X4^v>PBUeRzuVfA!;R2mC+`DdQMJPL(~e4DI_9vrKC>9gbs$hsI@1aD3d#hNt0DgP_pmIm(t$V77B4(E5-W2fK1cHc9oPUjMx<hY(7zSY8l+BOA6yT)uv9>*iD7Qre=7%+Lx!nT@;X=yD%A)N{qDp)_zX6o#{>QC@ZQT58Q^RULP)UaUnxSMh3G?9YL32iIHs&j}CiweAk}7oo>IwAN<)HAEeHpYe1i#qyB?rQJjyTqpe4~V1?98?@>qnLq|4h#HLdGFHM|dZ~>wtsh#R!LyO^3o9xgjD-??U<lC3h(KjE<rjhA$Pu=^)hSW_7ql?dZKaSAR$?w}El<ywUpE}1;!}#oOh$GfS&)J(L^L&Qzoksa``(I8vyQeRORPy^z3;s`c%J^iA-IT&Y1tAIjDTLm0Bb6N^L&#D3?~^d{^FJwpfx<yXhP&{9Gwcz9@fcQ6x*B~PC1P<d!noLU_2C0%e^wFqFVfWGZ1<NmGR^SSItw6dL_;WKDOJ+hR_QRf=(yk@BV!jsh2atk6f_eiHXIhJwSuVBs$r=R0R+T@s{(oeQX^W##nw_Oi==DaOKOmvnlCZSiQ!xg1OYstPC`=*8Zf|UQ##E>R};={r;>V%AkR%yWAuK0sXTw)55mbIf7ShT5bk?D=iACVf_wQHb}E$Ll%0nB96wq*!uJim$EZgbdibiJ5W@GUbJwq8D4~wiZ6p$T3!8A^!8l`lcIFqkBiGwAB%eNywIOuxr?<cJ4mE`P<eX79q#s+hKZjFpKc~&`c{m-D%7sqnb6of$$M%mN{he|@oH5dVFE+<1y*o{v_uu5X{rLHDWErD`bozgU@BJMu?(khc+@|g@{`8;EvFD`B(gW^Yh1?Qs^t!wYB^?Q(2pgiPB7+2niO7OT!^EsjXWnqvET9oRL}2pX8VIzB*ychL!KOY|3Dc>;NugmA$uQB}6PPs01jSd-DN)fp;V<E@!skmj@k|vcV9i2HK0NMN4Yb%QlcAF}y3V3aZIMSs%D4#5!_vL}FH>9nSPTb)3lNN=&hb^zsn%f`{(sbXN{Oe#Xb|Wi5j}_^z#>3^2v`9IY@`F;7Ze2|AFBa#!`a}YN7pR1S}<(t*`3auA`4-}a-ai|27vbrTH`sjs>Mo*s2Vh2ZVielpnf!Lw?fo5Z2F=jI^%O2lQV0H+h8q2t9a~MO=ALAT%dqq;$r}s1|1DQ2FIXKL4^t`L_};P0|gLjQ&mIqU?emb%sQ2*Pe$_jP@aq@Qzsoh61Bmx5%F0`LVD;8!hVk>ZT6opYWUuny|sPxt@H}gqef|aa2t9hRY3XalR(>@TYO4mYjSq1o~4NcOP3xeZKf4B38e(*$CkBaEj}5$IcAIik<@kPsFeexR>nF~B+9FtY7>Yw8-t78eLcHzw2g@WD5J)FEDCL+MGk;~wxQh*mWc)gpm7AtUOrHwy);x6JSrTS4$O8`G(_8>QIR03cr0iFBlx&BFoF%7%fittJ+6-jWJSJUKrD^Rm6<SMf&~@MhssAKV`2Ev92a1&O2-5j>jLMhAOHb$kkBl<f{pd*Sk(J98!vze9}W^EfY9OL!Qt>=EKBqGz-ahrD1fD+nZUvZO9u1S<-$-j8Wu7%8XOw0gA>7Z=Ip3&Aje0eL+M5X9*gIq@Y(H8!NX)Q6yST<fZ@R<VSz5oqa7d~&b6szDho3~p@X?toC*^%oR7x)@NrdKEFPF^V_`ytbnD7gz;FRVL{Z_P!U2kpo3f>Y$)J2XI3VkC!KDLab5T01>r$~`WjGnjf|+_?F4u+z=fh#4P}x{6i1ONC2stc|$_4Ymv1}|lDnOVF4-5qYXye*tML8A+ynyoFb4vxpxuSB}L?Rc700isc157~?wGI;z1%(u`dyj~PbeI*#&V3DZzh-y9zg?Che-)!UaCJW%fbiVqknah&&+QkNxiN<E7{71iKW=<2d%g&72xNDIaB}ocajKbxC?T1TJ4yzF8nds8zkP6L0_2p>y}#w_WqvE+dehi%<G1^ZbXJsO?|=L!u~2j))g3kM&Qtc%=o|5s(*pA&9%J0;tVz6{UuiSKLf55J%Ev<?tP{&NrJkiu^PQ?6DjF>^*|Fb?)42={M)dj8jP<iM8Hh08fcIR!&-Q-s!TE2Ygp<J-qui}%*-qWRg90!zfq6#x{9PLj_1=qoKQ*6xIY6H5{+7U-v}yA<oY1K#dcgB$EfTw-eANYJ_X4;Bt?Ei$R89sLf**^+N+1#9QPdg;R3|icyXZC(HmMqF)hf+yIGT$iUDsnQTHf{O$h5a`pL?>3Q{(+-frZ@6MuKf7MBQW?baI=tkrrt!ML-O0H7p?+7R`r)f@y*S*7zZ$P#A^M?ad&4?&E{6zdcFa|6>_<<%m4!``2^lHw=qJB5r5b)J&a7t!s!HVlgYHcP@EiyC<oichOs_AU5&IqBm<z)V>IPicPIQCjo(4Q!~2Br*#GLNKWFa*bP8v+`UN)UG-qzFj_vlFipCswZ-k-4~)Nx+OJrPvnAN9O;T$SDyBx)m9$%{_TFs=DH*4#ylU$>oaj-~st<#U$^!IRkK@U?bhcu5YTM5FWxr4QnU77rwv$-~y66r@_mj6>yV>?5?H1v_xlwwwW<zj3ep1e6hEgt!?;VG=Z5d89-QjGCWRTgX#)Iv@jFCQI3Z7tDRn~*#c85;(>+Z+y{QyFT4K9bXoC>tn!vz;am`!9Gh!0JQ?H+A4n&xn0#-gCqN7=?MqE79obyjw#)1Y_Q*4<hqihXpYTo^N<))qpIKPexFZIV(xT#;=UBnlQ)hN0G7411wz98PFiq&BOvy3kvbCY#Euv9VmjLvQD#QrjL*t$k}!t1MW9l$skTYH52&xogzAb%3!gCVm{>)TGVQd08ZCC2=f#j!D#lOgPfkN-|N^0?HE@<woP0YPF<mf*@&w2F9Ym?y6SRQzxEf85hRa;G|i2_+dCwWhlE%DiX=FS7xa?S<Y5Tl+r|5YgNy2IFX2R98L6zs}o0YI2_k9PMV}@@>L@7J~&yvk!!oDSyc^7(nyj`tn^0(xt>ZClP0zyqFOAJHZ+T!bO@1nC8i6*u^DNqG9jC3A4<fkLdziKt}={cMzt%oA?7x}O43G}8q!2uVik!&$`{E)Bf~XG6oV3VNk?&=q>g|cTVtxOx~ysJ){BKTj=O9JYm2!snCCa0ujTVo7<o?WEk9BUA$^}eo34i$W%O=`FV6X3QyQB+c27i(@L$4tW8r8Zzef}k5y}Tm@xGtLzn`z+#Pd_Y2;+nB5>G!7xRsR>K5lnyrEx7KUARqko4so2YF52mIQMZ~NbF^dQo3w9y+bMsA;1F;V0HSB!k@0?oEjuJWQYtvfZsUZl<{Gd9@zIZy7V_$M(48oJ?b$!<BshTM#s;qhRykYqjk^`=MlD{5Y|Gk*=76Ff9^Wi!fpDTL!Qfz<%fity)WppC#V$I_%#y&0001!PyiSnlZgcKa5NlFvnb5;1LQ%-lM4`K<X|ZzPB9r|AxIcOL}ma80tgTQi(AA1?B~U3UR_0>EI)M`%peRkFbMNSQ2m&GKvXvI2!ugm5-+EWvBzXkCY4qWl?EE<9U$d3kD~jd6hRH3tjmJN2$djkK3hwnp)S8yxY-0E;t;WgKB4;=Vv1(CNTbuh`f7=3%Jm=zJ8eu4Yf3;QB@)z*+-RQ$bzNYjT@ZGUvY`3oGYNZ~a~}h1<@~C}GH%T=EW>RJ;0-1ZBRT8;uTT%5vb-e3y)LWxg%@T`NWmF6-AZ+1XVCOZ>hBsV^ZYFvh()!-33=<Q%@9V?kV<To#!BqS`t{T=MPRZa(e@LG$qXdManM2qvL1OsKY<|~*y;C}EaZ>5mrx=l6`rLZsOWJi1QRqZ;$-NEAFt#f{8ZAMo&;!(o+Eu0#N2W1q3M4FK|Kn1LRSN2+hQPMj*tR*{CA|5x@l%PTYn++nHGIZ!g&scplU&3>@S<E=>6ZoJF7|z*zCeKao#{AN?n`Wkj_+sxM%hB^V)1{8~-UAAJ2f-FlWP8B5^OPczPWo^R*o5GaBk2j)@Zke!={=bNnQ9kIpZ_*<7eX3irjh8e(XWwl*ieg-Z0<v*hjt>GdnrK|%8XMh(Mcv14_%qjub32Vhi@fDbaU%*H7=A&dzJL6m7?t@hf(9rs{XQ%<`|c5M*M9RbAH&Yz=a!Q3a_w_zE^iaX2>LoCgjg<3iBPknf2xno}u&W#(x!MTwpX$=&TY$x)z1-;(^wfEY4y0oUxnR9P{bMCFZ%xZH8G2_p@u+w;dS(^QEO-Pp<;~IMj_`k{@2;ICp$EB^i@LeB+yraxXHX^oSqCnnQ#u&J*@aJQtt9`e0G*-aT@+cgAT71Xz<!_347}@lN>XfQF&9FlV9JO`>6Zk^v=M+{ypKYyM7Qv72ncyW-W0pz{E`~S3V~VeIe^1-KrQ2(*1)ud<F79eD*L8|G-o(s#Exjup_j(pTWE)X7_ZNNt?Fx|Z-2{T7K?T>t?n%9#Wf`m3?#=nkCtT1(2<L~?T_36G$u$q9k{yOojM#L|I_d_w0lKNpr=f^ee2=VDAf4l0y5I>c{C4KChD@%^8g;Gx)R=Z1h6T0}zM1%|dLTGSxS?RVN}?oWe<?M)I%sI_tOEsHWQ(ImxRxT<eT<_LE|;aPy0}Zmg2@&Mxwc7A{8~m%VtD{@7k2*a0MUeQNl;VNL(56(M4@G;7#&_qq79<Ejm8}I4mob8<m^XTb!Y?SF?xT^Yw)Dv!u6F7MkU+PeIPq;(PBHMxGfI$d5ftE8;!w(U2Hv84>>jpu8MA}$WOYhC0sEZ-Co{vJ-4=jn95MMA|IogG)r^&)bvmVyi(dFid{mNk^_DJ?VQv(@uSX8XgOJXsx}{4V%(hyHP0-j%w`>swsfcBkL1&0OzPMZnr%(EDF(m(|IvMJw;X*&&;<pZ$b5D)K|uj0UGw*>=z|}j+PC2!cSkd)x-USSpLzNN%u`Y#UzR3<>at3Pv<pgecWj6@D@7waBpx#}4uN8BqBUo(9jWwOmXp;16s^#{fd%7*O=s$ihq@<{YqQgGA3@6iw@;;0?6%Z$|H^6SxNjGE3!rwa5nsLJ9qB+$Y7f4X`B*g69XaDY<D3yl;8y8Xv+Fr2IopJT<%AWNVyXJg$bJ??=FENYG-rR~=6t2Jrim!+mx<GdO|3Yg=V>#+U}m$RKsIwPZZj{F0(8a#Bwd1wXe&;a4Zr}3UU-|YTYT*rc~m15TkI1pp`rQ0LuRY{Tu@k`{?|jXimw*^!H$jb*4Uxy4$Sill2VT^@qPE$2_ISzWh9>b^T)myKBGXf2$|$`JU2>jU%75nhRr2;H!2HZ-l#P(Ib&;5&fwGYH>xdVA){wLMi%P~aY+}Y`^LD9@^Ii8Pio3yl;fzrL5_L>VCR6Yk%4t-58d*H;k1wUN2k+GQ0&kjA!>&(c5|F-Y2+n=oykTVf*r)Jqqr)RK#`5eGZnJrM3dUOh`lA+LqDwbk{>Z`S#3(e^sLhMIe`6a4NFrB!+m&Onp}TK`xf2b{^+E37Srf6;21>Z@CqQ6&h|uJPuFwG{F9HPw~S@K#8tsNo6Gzr%7@4&DX>}#D|WHDL0dARr~WMDLtoPZQHMStkMn__w~jw6&KTGo#R||zMbTY|6CRcamR>+U=fh}3K;yL+!(+slu;^VA=t@wuq12hQ-G5M*gOpbNE5)yWRbY#Etx)@KAN4MXjF*NRbxGA9nnEFo0gb6+F=)+X1LcVHOOo%cXwFM01ZoF&U|tsOckX)S<jTULV_9P@0+h_01KS?T`)ABWE82>Kj$agwciwGP5Lk}LMjsw6Mihw$Ss<RGe?R~zf2zKV`5->niSWi9OcMRvQkxQwOZm+N^y!J&DIy37B!ct9h{j#``;;-Oc@ElW)=@|QrN1p|8Gya3-p6vICfKg>dhqG@m}l+`yDqam@y4!D|5(^M#}{lEUG7+dB*_lh3QO<qe$>qsHQ5<66qw%p&dFLhbS71N9Kv%xynutq9Pwojq@MfIr%3WP`B4I7tqczR&kNa>tqFb}FmW%eB!o2ZL{K}o+udqjjQ&Er*@}vr_S*SEb?9l8dFs<KJ>s%SiFZh!A-_QEzYqsJ!>iomv`;-)O2i4xv@>=~JvmO8_uHFcY*Y{=XW~$hNSGOIj8z$W8><(LY(XR8knA5;HM3<%t}rwwQnR6&r|9rPlg}^{p9QD~xU{_ZW`8Z*1VrP!m{qgq^{^Rjskce1vAlBNU+mLJOY_v*X_QV3V2Cs@rs{jq)W^zI0`Ct3Qo1U`oAL%cko8~A*v>COgBTT4y2iPS-)lVPJj=&yEPN$(d5{vP5dKSyM-(TW7aV#|tC{Zxqab0~947p${|NGEea*&4KOV9|ASc$)B(7Yc=PyX-BoJKB{CdFfP1X!XXn=_E*q=6adF8TNC_da_Z?Hxr>o@F3nFDZiRw?3)5rL#%JPT|c1A*lE*i|4g1CT`|W8_hW!p>wLLXsOnlbU;#jj1)Xf*>hP(J?Z)0dVHk&3eao)?e<xA<_n_0vw{SNC#Q`4UvW8lwI?cgA_B%h#mZ4h3<pOu=`yS;kE=Ewg0(T`B(5F8YH6-s-3f8{_wH<XLNq|&M#KKZ;5!N&tfDI4+3WZH*A<Lql_FB6ke!fdOL450e*ye%+*ohows$jUEfU)-hG1NF@Zd>dK=TQnN%yfa49Ti?<W7uCVn$o=+qoWxVYkMw$15h_zKu!LCjg4m_cPix@`$2Ja~U`<SF<_-=}o9i8gG<8V`1Y>r-#}Ob@Oa@Wv?wYS4P?gvC(?`-=f;e|~6W$}F)Thk^%Q&<F^r7yxV&z_WJ`yC+HrMGH86jwK|}u66lktfRa6XhnJ<@{mwk$NP(Jg)8QKf2yIZ;HJIecap$AuND1yM~308SI{bzW$|p9R07i!XWzyk?pW}rFqaBGs(_(9kM-$5eR;xg!6zF9^ZvroVid{ernL4w>xPo0+1}ESaM=ppF4G(C%0*IJj!Zo9;qWN`Dvlah!O4%JVn!6gA0xQvT2D|YU0nw&Eg{3dGGM)-2;Ew$ETo){nceP#;t=vWrc+_jDldRWSw9u!BukDovj|VwG!0uo$PD?Ukr$G`vA=OHQ2@V2ere#(b3&h3^hP}NyI!4J^VPF825Cfo+YE<906U5X*;4P+G)O5IT>5$f7GIDy=epP3W#oUs>a?u|8#8*JBzy;Y--7?Otm7;Pa|4a}*}-8C?|*veh^8hd&+e<9VO+&c@8TBU9?8))a>ZMjppm{3kzj1*6SQ~;sfMYr=#QRsI#|tY!V^`Cq8wzjuOlF;9iLC_TA^SYY*ud-V&B$w5iK&j6j;%nC3^xRUuig>{Z#HOYb;ogS9wbOT!?!wl@HG;br&5_Hv>O^U(j(roctwtws^}x^yk|*ZB)(&y^Q-8$wMY#k>YM_D&KMD5H&N9ou|o&fUsVqC*Pvf1smas>eoJ`DSty!Jl^ctC6Yp%O$33;6_=^((4%I)SO&qk0!!U`P|i6B;*91Yw2z(~`xDvwi$68ZN_!x+dZAw|q_0krn1(YwUdaB7j=RM^*HsBow<Dja+50;<-Tbw`ns$2xv-X#LxLZUk#EkTe6PoT0LSjz8FCz9Qu?CTsC7H4Qv(<Tg(G1&GY5t?@{g+J6Id$UPAq8xJ;PXxR49Y#$G|Tog`ik1i6ph?=JPtx{e^>k&W(wVD;Y6OK-Kr9gv!|^3XavTa%5RX>a}k3a_N#f5>+9|`kIm5Ss=FOtyX}jZZXgR~uwd6q?*Py=DF;onq{~i>Phbtm6qB!7T@e`g*MKgHEDZJ)F|)u&%xNeE0Re0dj<(dtBa&{BM`2g;A~*pq^8mKIQu+<Mnz!iBYB2@2LoCPhDRTLfgVl6N%vc1la4Uy8{8#{n3uhij(I3yk{=jw)Mj86A)|}bHQW|4eLkY_A@<u4}wg|W--H7eWTzF~$ZTG6k8ARoEM(-~i%gXA1ZZLy$zL2)nYX|!mK%*4g!De8f5T<$u<KwIdzzYuLL(Wg1-B_*@XA6a;Tj7anw&fJeV_3`3j~rsgwA^e%G#zFKpaEG;(UWh{)d<Z@s7c{@h<-qjkKyPs!bbblN@wsCy~s11MBST<2jd?&tI*S3fzNpk+2L|XM!zfJSG|PBy?CnwuL-K}E3}X1J^eEmf<kfQt#4`QnRA|im7BkqaZ^&R&A30NcIRg)AkdGIsCUuHS%+Kg!&??iqIiIbyR!1vmxAGV;W;pg%1s-B8=zp01S_GeA}41)a7I?+n^8E*w1s*70uIF{17ou%4Dzov>;>y_)&7-DEJW?}FgXv$xZ4`^<xy>*xc<^Q0{ZM9F#E`xM|pELF?qD;>6hpE;~HK&geS%1&4UMZJ}gmiHSYgeMZZh}9reXZQSM#CT2s~o5HI}p)Er{~XPNvLdVaFR#3_4@{%>X?FU+C!I76~wIjqQ|whCjp0HCt<c=NUFsLa4Tv_J|6kYN&2%ovcBG69IS1zOU83}^s`;th}VTBo~geEJf5@cO;kGAkuIqI6FwMK)kSCWAIFsKo_ouJup9-WOaU&kq8ikbm$%=LqfX1BDd|A^}FGw-pNBW4ZDVgn<U|ihh2*0|9<!^{#3>nH--!m~&ehf{~A$qGB>!=Q$WmPScFUmDJHH^+FT*5}A^_TTU+WI7&i)2}135%SpE?C7QwiESMJXtXs}=-7U}ixjz#cgFh8@&H@kWOXNq#bcuI`NPH6{6-7rZ*u@Fv$Fk6r^!%P|J%shPs+$N!4VGZw;2%qCFOwO3-LeO^dlSDT;>ouqG8#>TFT0`XT7@jCD;|8W+?13OiR-3eqOd3X^%Wh_{izu1bqLt^86Pk9b-)q(zS^<xn_8?E8Hb;yi;^odD6{cx?R5D>s#)CX|7>`B>u}>VmoKw*jB$VmRD@Cm-@@KjkI})E_)1hte2n}+6B>~Sf}k2qnwwsS{Q|;MBkis=`KVeU<3p%&MKl@>x*WFzgEgzt<s4b!*Y2fNL^`U4T3s&y`p?GI)1GT(9za>D@M}gEnx1|?H^}CHFGLT|0dCVnNUZ~7Ej2pnK%SOHa2|!dpVu<03V=qj8{U_BlNBU%ykzAkkUl=-OJ22;9#>06+0i7~S#bmCFpT!znw@*=eo&&XXB`!-Q8~d@K-l)0{r)|UrYI;49bqFiM?scV4^TZ*_43dvX8``p$hwx=SC^Zp0}e9z*~!$p5jxM^JQT$@4!{L)jHi#S!PY+wbQZfVtNzYlWiE_UPt-T$f=g}IOZwBFa%w@*6ToTigI)srL>hyFq=0WBVs^W_O?rcjK3cx4-kVaV{2zYEQaDw3$!T5e%Ui9QZ|?g_Fx|tsD0sWyuoIQ}cq1gZ>0+`5UP2Z6ww1x5Oz$1v$KDV;k06VDjAG#_xTu8juhn_=s2uDv<l#Dya&8HjbqB_nRVI)|-lq9b0|mt-jJIJbJbCzJ!(=2eVYiuncRqZ5^DEuO?^c4****-n-7FE3-4*cXtQiV426B~GT5DAwRrS>J``JwF^QU-nTffMXXX*}Ub2bAM3`8qr5g?oaqfc-!P&<sm?UvqyutL~iw7_DJ4qVrSe^4<5U9g#7Hj;7OwoyipRlA8r)!tTg)JotantozK{#N>&fMr@-=0X!8d%luX(iq(`sV?z-408T>w`@3(H?3PSykbSENLHY3>AZd(H;>@O22y~5nkPy!mbjo&N{x|U4{Heh_rsCXN{;bg)ycO|KjZeM<<qsHW!|YL`*`PCb_jkZPAb3(xO{m<8rzSmNXJ9n?d1XPp{9~s8c`rjmn|D^CthDzi9yMCm89iah|`ma{PhW45cJpqV(A7UwQ%nTw}33&_Q1xowiqP~<A#ueRh>+D3~<+cfKlb7RpMDK*eC?DDxGYE+X~7dtn>M6jJlQ*4I9loS&4(wmCiLgtlDevS7=)p#QIE3?3M(3OC#x<Vng@;HJxg16xk=B*m5*z^5p}kmHCsX=E${hsRth_@@=`=Bu*DE(7#{6d_JI8PE~5%YzR)b5<ziQmgO6^9%ZsbYH&X1C|(DOPpV=@6iph*tioW~N2hzDQP@o`_k>^(Ys>kUA2OoPH;nlTJO^yfB!J3`&EiV|ExrW1Ad7u*U4lvr+@lkmUtYsp3EbFu=}4_~){WHMA$V|Md!e{-P0TEy?MD#0AIf|ZjmGPWfr0cZlTs^8-g#7%39W)jYlv|JmQ=w`_Ql2_Q7?VIlEbxf_Zs=&QGg=d@(j--)t@4VEmi%Cn?(q$(us?Mn*(Aui<`7&g9N36B5T@Ug<g%&5*_P3^x2yr60__FBoXeyqTpYw2o|TY8d-V>esub#bK<f%+n#>qMZ<#i{O<}}BQph@GUDF&>Xa)L2rlX2V>a@tNeILQ``ofEmQ^}f84!+a&QzdT2GEK)7X40GznRP7JRQ&(4r(M55M{T(;f&~<U?97>ubdUaEj6jEEp%e8_s*JsClwE(TS~B7)?g!If$tc?f#rdPyv`W=zCBs=V&#R*VAlUQrclZ<9SMQaITPb@cXbT}2`B7E)@7@>fD}OW?VZa-a%Xzv^tJUc@c=@LxdW>Rptk0REsb%XRQi7OQc4Oz#CZbd^6+F;O=7~nEW#--^@M_RPdApF3Jo^O%N7LC3q0GgCa41+Ct<q(#u#U7wKRXs5frvgz^qjf_0~Y_BW)cWYjgy@Bpo8++W6P3h66nGbTi1CVW3EulKK80^q$H&0aVM$<^hZlS5vNFrW&#WR*GJzD=Qi?$fQ-16bB$)LYH!o;|+DCT!<dy`%5UFku(;URudmh>KSH{?vnYCsVf<frH)UA_01Q@ytlpyETOse_E=TnLU>BBL`FZa0+)ybG1&RWinXs-%-LW9@2L_2#)!aS(34DV4~M1)AfAn-rDsc^*DywJx+e3C`|Rt8uaILpyfl=?3zA+SEn?DqdsT!W#etc~Vzx90oK!@qGjfX^i-AIuzG-43r4x=-C~>p3B|Xjw$sv1E+sWPcAl&4!t9O!|f#N2#G$wDEwF*+BA_)udW~V$t_prhtmb+*LF#$i|_u0Q|1EU>R0A^~z%UHZ3qZGza+>@A^2QV?>ol|_%xK>$P8TZ~s`3jp;@FQ%y4U=(o(Hoa^4Sh0Y7?0`?J16K5MOrN$bhi>WS*hO3wnQjqJ{~8*c9+~!ZrW<SA32Wt^$X|ftY~3iGxX}}2b+U@u)7MVS7#${?an>6xNU8++kls=lCNNNZF@FIg%r|$_bFnv#YPe)_^n9D(}Hx0Y=@gE{toDN{E#U%Z!kM7mM%!nAuR-*!mE5KTX*SEO{^eWb$~7W7a8@?942;TBlRxi;D0}17fzUpJR_e3(b>hWe(rQb=yBJ_ts?KpkRwxIf;(SvLJ1VmbtKdup7P6}Nu7B&)86W0E7&z1I!ej1uX7TE)Yo~G4!4rr@cv6$)57cw1)bR4;EJ55*6*|2JfVF1q=D?&mr-Xrl|tQ(<3JGN_<^nGr?`Ry?m{Xeq&v*a6+({PZ%bUDTC9<7JCu6Y^5nr$<$$4@cnO6|oShgaT1C_j&k;ru5eG_wmuT<!B%l8>S_N79E}b*h{o<%hN+IB~y%!Jl-3~1M5~-MYC2Tn*dEo<r_YIuk3ki4iYa-1aSkW9fU<_b{(TYGs=U)BT_Pzo#b_3L93I6`V6hf!KQDcnf&9jP+qx&U`pF6iZrjgdg2_X}RbFeR^E*n7wA)6J{;ZZzX>lhd*CDQ3%LU<|~ack6gpHD+aboWh9TyTdMIx=zKZ}l2Th4Mpe@+lNa>P?dC!qlXeEBh(EvK?h5bxQ4DI6eT6-30O>&AUhIO%i1_5CaCGfaj|E71uA}8>ZY=a_QU%hC`w<WOiFR1xXTrNF0G&;aW7A97P^Uget|?ou6DszDP8R0rX5~W`xdV>9-itg?J*VO-H8)BQqfg72|zWHHsPgQn=6GoqZ5f%%fNH>Jp!0iGNLGpXp9B3iPWa9NDoX&oh*O+TyHO@cJ@&i99`(X(GTjh&cv_(?Kn0x6yw?mjR+F0G4+-U=ot0*rk|8(D>Q#-Bm4Rz++%_lc<<ruj=eKMoW`7{)v!>SOIRnXcpuVJuTO%5F;!c3R2(L-5~#2-%lX}22WXbfMn9G4#Q(l1s9`zFJo#H_TBR}&C}jkS?v%-fQ7f3L1R{F?v)Z1RE(*{V4NIkkTmI*XUB;L!ToL5BYitT#s<K6P@ogr7_c2d_hU(qOzs^SjOv6Rc#TJ-enNT|VbWA}C>jy(kkWjj(1PAxP0LDI!+A;9br*wl(Gi|1I1?1KHMTl(*wFPNJDHq?iiCU8<_w-*_2bf-AV0c|wH+Ov&VRST4vtk0$`0DZrQ~p(b>||M$V|JSaK|&uhdZrX-%|>+1Hp64tPB}XgUsKu-#akClp{2_4mLwZK}Eem7FJ>Nf!1b?L3pxs6pngCgepK8N3RZAgp5Qr-rGJ?3@E{5nCGL{;cF~OuE)kf4ISag96WEHzFeC`cX?gycm|i(4kSmqcf3<zVqucGEU~rhp~CA~mM&FQSxeaR(Ghb`P0N#ow!+TTnI?9n<mP(ZvHb~jjgG#vLPp$f2#BNI&}CR5h}$AokXG@_z{vzsLru7rS;S^;)7%#A3RfI@=H!X^(Y#`35_B~^7fN)y3$<!Hti(Q_(=Ig1G;R&)ydIyRy-QoUf6NS}6fwc5iD%|3kl#_L3W;TpZlJF4M}Nf8x`0CSIk3(ms@Wa}?g0_Em8JOtZke3OWHpgwSfN>^@REtDIc+sQ*&OAE>CqJy7jnNS3(07zY$eUw?Wfg)oqbt-u=eMOEaL1KoVybv4ZN_Zlz-K_%8xxj2n!w`etD8{f`i5hlR4Z9oAys)Af*OI*>AZBcrd-HpiQKRilp{(2Xnn_Ycp9)>E`^@IpK_lddZE?4+LWAI+zkB)kns_l7bn{txq&la?;gh%F3`ikW5iht0MU8Vujf!O&;=);7Ct7#aV6rp1)r@bf)wrEiHKMN!|RU(t)F9Odf+F06xi)c5db?1fMoEzq6SGAmb%^#CD(Z7lmU4klG&4pK4tqnUpd<2QHB>q3kR5L8(jxx+_9(PB;~$98e}EwS(|bWfZ60vSwiK@x9lYUM!d0Ad}<@+p<tjNRJsdyM0|Ag-LjXcq2~E$uPR6(g|VIO=hV(@m8p2l3*C9tN!}|T}JgUw>$p`I=4}+1RM<AEmwy<q1;l|4#z5I2AHe!$OaZOi?BNQyMPGk7c&w?aMorMl+oy7e(jF#i>=4#7F`@J0xQlCD@XS98)TufiOpJ+N<(h=VAl?SB|_S+?cMqs!l*vdh;-0X8S18Ro+)kTTl-EKk`;>kGP{z*O<|eq!6JNOljqKXfZfB1ZSnIUnGWIWzc-tKqa95HJ*2{<#dR5Vj}iiZ$8+T%DK_ZHQutL&CimD=TS^15nl7zfO96=IDp_aLc|?#W=s;C4rsJ`k`<PGsL8Ze!mk1+V#BNy2P2UXao7!oagSMXdeOk8t_2RJuUsb9brC5IT)bB-~hWACuyy`+*;)_%0Zj^EPwX!mrfOG~G=MZ5FE`D%u`%ImSNj~(CxzpC}1emvjf()QRLcvTU$V%@9I-ExgG8Oq0mF2fPO{haFA4oz#5PHRM96}GuZ@W@(J(4>}k8dRfq+O5m9%_d~R%jb_(1_X@7>5lq%k1%ZMc*ce9qo>)Rk@b9?WzTxk|8BiN%UxQ@)ENkN;PUz@V#WKeo>*=_XcPoiSHavT;N7pVkCTrTP@olCgRuV>iOF=ycrZXiXat_5R_E7Tejr=hEbAixg`3Vw6OVeuqG3J(F9XWC&5S;BWaIRyAv`|FpvPGVOYBrmH}z(<lAkA)b85Kc1Et!Riw!?KjEKU?_f&^X@#1e{Y^IDj`_qQ^JK|EW8Q%bWj0uI%^ZF0fi3CUy@mN%iapz`YNsc^p;<;s@gcYgKw(78T-LHp3Q?tVH(?IMM)H5d{ILrjD^9k63M!-=J=P!qKyw#(c>x!IU5H-+Z}%$oo>m*mJOoT}XBo;JG+O!b;k~6{F`Oway&l9|DF)<=rxY`J(AuC?Od99i9OyIbJ7e*(SIBkDB0KpcHi5JldHF><w1Bnx<DS|Y{aGOJ*FORM@TNOyR{<slR?YczXF8b#0PH77XVF=G-X@#t`1_HC!beZQ)IbKw@{Hw9IF(fM`XI_1#VyKpekRxi0&=0kbHQYwBa2?$fSj4<W20{V_e`cUMv8*D8Wc6tSxLyrtKLQeVIkif)?if01WA|{_sE&XD6)>3l`4yw*pOSN;433ZNMlY&H3DJBTf~BB5}5%WJP(vJ+$Ccel9$%lRiJDKgs{j*&FIub!@6164ED#fhk~J?%!!C?hZg4uZn;cd6=1m665<8Qmg_R1vp?-hIG`*t^k&g28)=$z@E;d#<_TA3O3fw0m0JyxWOP+&Atnv><QDvL*=4wEyxN=5um$sh$d8&=*X#`G`eF8E^t<ujN`Y+N-B<1vWf0ouUTiq;C6j=AZL}MCgJ*{n<nSbigM)kmLeSce`Xqh=Lgc=_%p?~yVBuMb5>78;oXc$VGq-}r1>|%1&)8~+Qa%)`cCUsP={~wpqzfQfPjGi`sUgI<X+(cC8YUymD9^ImQ6fwfk2?4X|1usHu+-x<jDZOXkr@lPaZqvHi_oib8S#hS+Dr9(C#qC|$7Q2vd*p~#pRKzgR&kq&fK)YOM}{7E{s(GWd_m;abpXxR<TC-Sj$I@>2~Ow&q{!|8{}3}|M~DdydV<p`NLepBAQfp`z#;sQEh!w#Pg`Sw;02?OZwGJp#M~5b;)dhtKb2JmvU?}^s2)cviYmsl_XE~gTLzH=*LPiXmjI)DC5villO~At-~}XRd`?C>Llf!A{J$RwNM4+uadfRfWfiliP23Aa%go>LOJ3~~UB3>h_H8+0fMdTH@7=G<q&9*{eP+@QWE{x8DUnGpun98-^C;rnVSe-O2+W?ywwEIJkYU0f!Cs%LU@`C8_G42pDKL>@#j9A1w#B*s>mmWI4u1pdSxHwn{haNu{XWqNyEyyScOGR>j#{vEH`2tk!_qw#aT6{LQb^R5eqvBMLNDbt3eog%%pRov$|avCqhp+w0b0HQ2v+I{H8u?!1&vb1EkhF+I`(%mwIe(0*l4ADTlZD0n`W7+MtDHv!w5$__qNdi`|(cHDbfB~EKr~XTicXu!;8_cnLaFD0tX$9-2hpNKHk#6SJ3E7N_sP-LV$4p$E>W+2Wkz_!Z$DiB(lxh%nMaOM#3@8JeWxk4Vwq#YKP=Q=AcN%t5J-~hFq&w1{E6c`++z&GiteM<+MPa>JZbK+Yg?pn-%ea%iY-G=)GP~^m@|kai2>qh4G?YR-t;7+^*SIxC8|_aVBu$JIpm9_~RX4IOY#nV9Kt09jQWyDye(bp9vM1lCNScFTG3RJfb=}A16z^Y65{Lu}ft^aifea$#N&<jjV#vDbb*TmJ_T(*xtRXkglHtHWv`>!ZtiBOg_l0?W+6BKDw{NERLAxq#n!u+l^xfx`pVfgyHU~PKX^G-pX;+$=2WCA-ZmlEiTPX<d`$C9miNk`&^JxM;pR>Q@Ckc5I=6z%_2@@qERHaFxpytwT;6NQ8nnvam`^?xieG<qsRMvbwEZhkREGeeb0Q<pJPIqqr*vTGgnZ>VHYwGEve0Om6y%ibV_1DT^|qqMwN&80d6TOXd|pPz`EfaH^|MbNmDp+7KMNjI1!<muDY~*pmUiYbDV#zZmcltIA?;kejN?AO!qp#Nd0=!8Iz3St&r&#rE}6%%^0!TU&!d_2BO|ub++AN@G9{@s9H2=o!{FTc+E&=p>|ntdE%uu5?wNi2BYE!!y+7Ow9A<5*vhlM$nfA6Mgk1am`tb;rZgZb|1V!=OITO2vG1v@U5<WZE6Dmbun<AE9A~Rb#)+u&;GbM}y_}Y&uJv^~Jc9fy7&;ntCt08rS;gfJHuWq%i5Ga`@{e~9^bz{-jLrB5SwdB!^|%Zw>~@Ibsxs%1;7JuyLYh`sq2&=Vsbnusy*v>Avb&?T$>iYP*2|Ot`qPL5<7!=d4W`xlEvLoUq~R(b_4BIbCE+?IY(*}Ppuzz)aBfTNEEoda*ranXBg{pAen_q{TpT7+I!Krry*Uoosk?P%!z|-LexNfZHt6b%rM-D|&Ss)_XqvT?pUUxB=a=zJZdzf6P@4$b+D(MtIz3HR<Lxkw$s1>wW``$09(w8AdFfUgo5Q)hpLo&j^54HMP9ilGNWncOY)v<<Upp!}iPCCUh|xlQ<SZlJjTG?+lI2;85aI(gyF`Xjy<QwZgQVi*;?Ilky?KLx5L2SV#m15m_<TVC^HCkt8vnzjBFU11jEE2nf@?;~HGGe;Z#UOAEIi>@M&j=Bj()Z*^SB970%+=Xcwl0R^2UAYM~TM8c_B`FpM~`{f4}AJ$08+@v!!R?=3RuvC*uP4OjK|Xu1?%FSi2v>;aJecMS~=}u)eA8W6x$cGnSgJ_zXS{Q8VYyZHdF9H)0b9ocD(qBmCjguR~&Vti1oKSS=}HUx=;N!J8hMLFU|z6<LIF28j9kDd^mWt>uJW<QEIPX4j)f9DAmMuuk?Wu<4|Nlfj!2x^2*);MQ?1dugcvq(?`*0z_tHKUvzxsG=5fooH74W^Z?RS#Tmn>JSsYo<ylY@8TZtvyws*ny>OCRvKJ|m7N6eX%K*L0}9P9is2668sQv-+AMYg1C9saZ;`F1U(sbZ&-`~T%xb@>O~49J5MbRF6v1;cbp%yV2zs@v81V60&!vzIp|MU#zX%Sv*H;oRMfy4|C>puTLA#*(=D=<?-If~8duVPJ1Zy5jv)~=rBHN1Y^l7d#l`eB;ko*Lyhj|W=QEghYA7QC=)WJy2h(!IZYM~i@H;g7w3Skf0%k_`KyB&8A11F$bxH4dzZ|G}et2CmQIr^wRE66l>)Gd9&pC~j=0Fn<(3U`|3fS{OUp;J!B4a0UX8`lN!&SN&1Bfv2Y3DSk5JX3<<)kiz@Roooou?cW+Jx-gdXpic?omD$9Y>+jZ{B4IPq%#AdjW*)=TFO*SW%Ev~*>{r!l{w6lzsa~ZzjLCWKPI;*&?gec!`@Ep1MQR>VQ?yu2-_o;>(k?6plcWv>)8LkNk!LB=bVjwG7I)!(jMu-L;zeYm{JiAtswxYj;6izYEA$%A>woJTb`R1*67V^Loo;}Rd|bNn`bq+KFgt!l8Y+w9bYkOs^(c4lbBr662B7T(R}XQeFZM4NY#!!(yx2&T|9)WoVnzLPHSuvqE6q*^k_MzmdMS>7OK41uRL%{Lcv6C2uJ`(p28(4E~Q8>nxt@$o65CgoCjcrLKjGI_-*3k+sj8c%RQ=>$!GaADS!V}_vg5T?eo>DYL1^;D=3_r5Df9Go0;kGtk4`pVbhc)S_BR{HoZ`(C4<hcmh=9o9CFnvTFpzc2t5e*kvUBEe&{C=a+Col8~pc*^ERI#=B6(bhow^MXBmpFze&+%m7w{3v;|)yi5k+ty<woB{twVrU<$9ERJ)I-5>K>#W;^Z!gpW8V2<5-U6x<3xTKG?Da@U>*0Th*3xtH3Rk4+!|W`Jl&aPE8118^L@Eo)FjIKgbw8rm}0jA)`Z8AnoA*J~S;$ZK7fL~*?&YM4A4?xHuNyM9<9;j7(G>F)gq^J@mL8l`RoOMs>1i-qZHJFchks+}{k$r;D&d6N@JCaCTE9`+f#06QFDBmQ2QF?A~|FyvNLgeI~;r-1S!IV5<hd>0Sa2Q>Ydpc-b>>y9{L1b#li>>N^-ikZPCOi_~>MT)!Mli{~Jc;Vu5Cdwbu?g<ib6DoJNa04VY4$UwTsvn^Uz@3WspS$Hzy6-ks0Mm=f)W~<3ut;=e!9m}?^eTI&GtUb8J%O9lk-bj2p&G8>$t!<~#|#4|Zq+PfTAmD8_c+<*F?oj}(YGf@jMch#ssUmRmF9|$`(N$YfX0!t#~)Q3;v^dpF%onbFvq~2%mKTtTTFTtuy6i0micSJ3vcP-umgOQ|7v1hYvzC^5ZT12MY+bwwNXR}wrv*f9&A0$_n{9)9@qD9$t+OTwD>eh#7C{ss(_okkwM!QL$q8cwdr<8=Mi*1m6*CYP+B$Xwd|qvc0c%P!|suA1<fLK6z=v}L4*KuMfLSeeqW5n*}~hpkc@)1SP%@dUG`Ct;VbCo+2JOVI-U;|2lCBHq+tCevK}Vf#KhV$_no>o#^99NcD$`loy=+?;YY(iE_B!VhKNaf@oj4ZH<;k_jyo0Bhz)Mdcm_OyBu2v2x>zq%8{}6}fHxTMD(nrcE{Tu@H|kWIaLjybhaXo|p*Zcy3&I&d8OV93oTs9mrFPl^!(=VBGq2%;)dV>*{_LU9s~!M^Q<Og&$mydPQptzy#mC!M)?FWYk?jNTcW&)@f!xZ6SZ0_PVrv@k(Li(Gk;y!@A1vv`4`GLEhQWM>=W@E7Qm6`)_s)g{GGd9(YAhqKCft`;5T-{LzlOeQc#wKv`-H``!$8B&;|4{uf3Gpk_`)~n-Ia_zhWwi*<$4bFFOANl5S55S!^Egc12XPrFG~{42|t(Uz+uh6L09lT2OQtQK*~^g^agK||Me*s)F()g*EgkX{Sx{S3-bLQoR~z8-(?R5%UhbBf?EKq9j!2+EjpvmV|(pDJSrwiY30=g62{zJK}X_DgVL3VU+^$*u;F&Cg^q3jh;J(2<hF2#9J=BL`z9iit&nS2Yt%Z|gCl3r<t$SmiycTgz#V$lL4tMCx@}=J+Qh^mFQi{|G|FaeE;2r{dwU>YyaliXViDdpHI8^#W{by0opg~J!G=+0kAG40i-7T=Ft1iRP49~G1df<JJQ;wO^eHGCtbcaK$it02gWca=OluSaibaLw$t8!v#gaqoi`kVTB{z<tMu!@&uYD*kzw?><ra#<VMLuf&8YUbht9=CtG}8~|EOd-D@3RDvmphVXQQnhw+=@%kYV*y=arxmtiaEa7Sd=@+`VZaz%P84t4xGuL2n;~i1u?p#I73CLXP6dTpg#~2lW|H!<Un*wvGZ&-ZA$&;$XTyJVSs{V5E2sWB7#J@x|u06zei^~-KPMyMKvD~Tv$AnQc;VHm1-bUtgTvy1cg*d4^dh8puGIS(DdYI$>DU1k%OY>0Dq=!r-NiJ6SBNqP#@2*PG7U2Od-~O@%J|7x`p!qip;gRnQ5)w!s#z#AKtUetlGLqXy*U(xu-)y8Ve<k!3e$Mhs6T<j~RUFP;rff{G#<K;E__2K&4JNRMa6cXh7E?@;GKYWZUFD+;UB~9w>Kr{&n!LfEfYoz88~bbQvMQDA+llzXi@vsfoax5<n#3!=-0IdMF8V?EH(QWNN}{kYWjsqs2@ZTR|YoZFviZ0jbWwb<Biolx6PRBc%x$zPeM=i;XlM?Em-QY(WjrhORg@MNY2&u<+nxVC>-F#<v;TpOMhIG|6`dzaXNnZ?fyumL;UZ*!plpd+gX1Sol(mAGZ8C0HMajG9Cm?rTeYcG}0!fSsOH|)?Ij7`RN&aXEgLU3Z>)AAr$b&Nuh}hNn`vO9iD>)^w)G*YGZgu-(nh&vj=R;sF^S~!pxh0nXQ$PIG-|9B3bjNRJq}X5#tL2T-2#X@4FcREc&U8L$B(RV!Z<Zq~Dvt6JW`&jj*fCpvxsB4j%v|ZMi<Z8UV0~l6QTIcw8u9I}^h}4qpIvZ#0V7BB!ldD4CPVTnDh!i0Icex&%>F3ym($HcvswO(?|MKzA65_!L$!Ur>?g$=rSp9Fj+a<v%`SO?sDtbxJ0Jq8pQ|oEJ8XrReYeMET_=ioIs&BH`$`2fkrjm5jvL56@)TK!^QT6GKR5wBifHux6MRanH1QUk+qUhwRw}X%5b!MVBu6;LA%RisoYbT!_W!Y2nFl7_37}TZ{6$_iQ!{PH@!Ot_M;llfj3vv?%fLj=!#4vL`_=BQ!n$Ds3I$*9BP&W<S=TwDg(q5-Cxk(0Y~!DMq(e457Ku<o#xDUTCL@TKbp?D}xQ9gfts0?Vh1;%v+vv90My3vL1&+P}?IDq=NyTIR~jC0jx2Th!@ONnH2sCq4<^YhNZ|kxJkx)AmNR_=hkg3Er;>SrfSr!TTp>EYzU8X95L&7`?WvHZL><6hcbWzWC<&}I+scm-E&Y=K;qMye0R28aNfxN6%$Fj=(inI;mPZX7Yr^|GKE8P9+W|XurELZJOpoSjNiZIW^f7@C3^N(;xz&k!}Z#5#%`s|dV3&YZ-U>=v{8M^_ckCySj{Hn0r4{!YTC&NEL&p2-6V9ETi=f5weQyl(w+d6=p{f=r-r_fH~Ov!v-T67g@&!79Tr5#T0F<-yRImf!WAx}U#G4Ziz6T|;0h_`L`o@|1O=0Ei@G@O7pSRRz~v33e@Q`1A>TqJMF>?8E#Q(?hGa*7iV9U%R!EZzIXTyEDO=Q{o}ppy>^BMWxoS%rh^<|_EDO-E4>iD;>!t>HD9~I0x<K_u6dMg%<zO#R2E*r7rf@qZgrYXR2j}`QBy~WTE$-u9U%4onjK*5#>aZr{1o<o1rM(p=X3@%)!O2N3^uEadKdKh@CfCskk1iD+F+ko}#3fIEg_@3_NT($KCjqi?$%gzWi8VWkMsw?52mJx`4pb0#IKX0r4;Bmu01>%ZJ^dnQ4MFeM$WVnt^nNT1lFfo4$&pR;?zsyvdJiCf_9owp@KkBQe39Ii<MKwl2WcS*Lqt+#f@?cAP`cbiq=cwuiO3j}MVK5AoT7y_?_3@<8=Qw97x)u=>fdZzgUoH27?l7M^1=p%zrXc%v}xKhM%m&sk*JEH<Id6l{SRxaPXR`_+{T!SQC4uhhF<7SLM<<0zlQ-#$luWcNx#D6jJQG&iG+@3pK5aq7c;pmWL9cHch>2`Bg4ggPc5=Q05x2^UWf_<3{^fYb>F4{BoFS>0b7|rln!>LHg8(LkD`q&OH_{_ZON=yAG#O7GtDc;Mple0<6-P1j13@In)w;K^>A5fhrv%E1go@d{>dDSi*T8aAvATjrh?Kn>|qw@J$>I8ulh4=mup0M7k_D%H_^ocs^T)9R^&t<RfmLpyD&9i5EPfCSWl^svLU*L)ceFmC<;a%mEjRS*ehC!e*RcOtT5~@;}{45>ZOjD#1F*sb8K?UAzQLf2dyzd6DP+<OtPwL<WURq@WavIac}%kNf+tSLqXlq8K!uq;tFN6%};3*RWNHDN^RApmYHWEnfN(Q=gUO3&+X8PXs#G@#6+)Y>>(qmT_t$Qw7Jx6TmY-{B{}@MRi#as$W9HBiq6u5=?tII=S+P&eVRv{Ads8A<A)LS0#x)E^A~+Q#$E$xWT}4{!GShl5fKuXyR#W_K&_Oqv6C!xP4~)$U(xC@j&yrgGgKWXVX!1?F|}y9pQ#}Bb0s2&PYF5<PbQWf;OxAx1sziTxAU~E&VLhh)|6BqKIKBXH%A7LOF-Uw@Ouo*l$zq+=>w?VQRZOZY)Tq=w7@ysWKmzpSmcEgez+OW3}D>n-qsfJ?6e*GX~RGO2qF_JNDm(Dp;}n#eg#lPVgIOH{~1oHTRB2GpD!UUU~J#h*7I|@Tl-sv*MuGh^v-=V#HIFUy&0G<R_kKa%{C<&GADGlV^Y#VOI))@z@jqSQsDY+TbBAgYVl>ctG02sCD!|A0trUs(U69B>5#X)yC+$!Zei?LeP@WOiG8|raKZ+_r_pnM#X=gyy7SqSN<pF8IM`XWDp+q)EQCE-e-_r5<kE--<2;FAg__Vr^>j8wm=9dCsYdmD*(am2v>c-9;>6D6-N9i}jK4fk<V~+S)M<O+VojJPK7{V<VqCA8SO-vz+qbntX1)=~j^W9x7@59(=MhPd$qG<KkoA`IV_|A7jDS=@rQ?+St{*SNVPh(svhd>?NIZcm<;{B%R7D;6Z=#8KUR}}JXM_Gt;B6hj;Um5B6tDT$Oq&~m<tM$kC%zB6hJ{6>&Jf>JOF9dEe?@tvaYrL{H!iKK(wTg><a)_Gw4Cal83>1X72uQgq6noz>RQ4~8YtMay2xSi8hVcvE}FkbuGR~tx<4GhM`eC$m>zj*hl}On`ZvK=gJ}*xZfj2`ud-Tu(i_74!9n)L3Je}#3%-Yxr<q85fr$#iZeoXPHMOb5R|Zh7R=w+N>!zwQCaP$Gk!NuB*SH~pdfTM)zcL6n`u$L)=&b!w0J^P+=5G6UHx4cd?Yera^n&c6D{6`q?2nOgo}@v7?o@QSpNX6e6Zf!o5|Flti7Dt|nFWdy0LBUENZunBy^<Ei)rU{_nt-ynL(38(*{?%DODy*lFgyU`YWoyBew#5d`yKY8`H*&_+X40XgJzZ^VGD?|ja{zdA@UVoW}|)n^hy!a>l>uG?yccV;DKuFiFoaLZrETff@i(!+zWH?qa!#C>i`C+VaYz9HwA=Ttcm&ctqb(xR@VOzrQKcsk8bENQ<V}B=P)x)Bkh6C;l@(G1g5k!8c^eyhSU(jrbU>)5@VVj0d~*~h?HI!Il&3EH9^~gc5N<qE)I?+bfJp31|dOAAXs=^7TEnIgTW0PR(AFS%;rP_InVwh_rF5!|E&*(q07?$!5P|kK^iSpiAEFD)3p;c%@v05Fc4>EsG~($mk$i`K)Anw8B)#LRXWSnh4-|?h69veWGH)(znSIDTsX*zEKn*eT|kFc(R(lqG%Elgrn+3t{(eab2>7()=o!W#A~C9ECmc4A7nDr6HP0(o(r&WHUE(+4n6SNFs|TsIz(UR&0n92L^T4B-T`!U{T`l4lY(AAkfH!^;GJTLJ`O}Wb+P7MKcE+w~o4Q_9p)SN1tIZn?3cO<FbkGeLJ}_w6O+Dm;6#hX72@~hOWK+t!Pf29LW(zs;YfR0?xx!~0u1C4HrDRy17iw|TapmT4oKj{@pO^Hk=Caj|(uytbP(%@6O2~%8*{imdiCM-!yi_8upg&OM!-`C5J|**&s<uOr0d1R^xktLHMCxEGAGuj?X(%P-)geV}Q3YX3Wh*riQA8gs1qLA>zEqyN8copUB)n)tH2mc;N59KcO@c)GIB}p!Ppkvk@-n(-q4}fT^E*DHXMuITqfj>)U^--!?;;mW1KK2{oS2=vl&geUj3Z105ArT!U>P_m*q)ZFBy4ZiBxEhwl&FE38E7bJhMPsO?ny`)6fWGC&6-PExm#^LUSXl=@YSQB2l~UgSrhz9FjdY}hXNZ;(%Tn0HwU@Qo13g0T^EcHTHI=&JW{b=Z>fa(MWG7rj)!-cS+*NVO!1;fQ8nkpRpcU!>pYozORtZ<oSc?{oQHx<ea{?<dDPfC$R$>y;j}y7#4~QmMv=L*4FSJ``~PvTw;=nh0iBk0Jek_(p;+Z^%WM{aZ?IIjUE`@1W*i*mI6m&=ch7ftr4yf*Jkboe0+cHp&vrPs50d6R#a5*uAP){HsxM&;+1A|PL9uv7ZmA-J?YFYN+#dc%N074FA>@3Dor%6Gu)G|sy8YcMsS>18o#9)txaA@UQupRCwvG0<RF}L5x7Jws!(*G`Dw<$2&fRLvJ(OA#?K%_yn7JWfsBO{!wkWS;Wa1}>>@l4}5yrH?pF*1tX8A#AOdRLS-eRKklTYKQYb^a>Y*46<$A?VeY=!4~h%9MTt)VVG(8yRvsW-3qtp&Hfp1XLJ6AQ8Q=C-{4P>G(<^J<Et34K1c2P|-?+9}+1z@^0!C^map2+;n{TLg>L2b$_%l8$rrk`!&)o<MmhQU~bt63Vr|*`8p<zO$tY2E>3M_ah|xTG`#fps<hWs8D)|>Ms?(Vh`_A=J~Hs7v5<S%oDXif6RINm7bhqg-1LY1~npq@8vAj&cTOS<}7PhiYpB2V$r^tI&4h@5E1S(5Jzf{d76IRuWsdr)9BxWBOv%)Aw$V<!wt`>V(rVAK6A>Qs6hixAX+J`L_tkFPz_@IF6Ov9;$p5{oPl~F3mDoL_IX87q_V3Z969X@)TM+i8{@l9d1@fZ+8@~DW&BVVcu!yrP*>qg*%D+EoyXAH>3UG5U%^8U_pw{{C`vw*)|mKK#3*+_+#4^#C(#zFr^fw;(Kc+jlfKmNV`c}1#g4t$D?5p<0ooyUJTwWam4(mwrZdYmE5wFIDA9SJN7MKL>D(OL<r!^|gYD0hd3P)8xreY~;1uJzX3V@&ILJcQ6|N|Z?qJ^QYl8*Ao;^JCOyJ+(4610L{dW>=pMrV7RnQ_nx*qh`{N*(edP0}!ES>p`!cHJyj37edq4NcHkDUvK6i(yJzavlaBIlMuglncD0H+>G3TNo8ab}dYt5H5;sF)G|*Jh}sD+Zb?saS>qYsy{``Ttg8<hAEZ1CumgiYET0Id}CUB$2pIh(i1DC@(oWqlxYU?z817$0YOekD1vD^n3$*@$*s)*JDhLw%Wi=q!s+*qQjRMiSVNn`J7hd_WFjcT6tpn`XHS~Gz-|di8*sEdF{Ka$w7ZM3U*HJks2qUnbQ<1XT)Q7)nYc?PK9C%e<o|ynnHZ4kd-n)=sEFOaWRR9^0$&-$jD@+jxHuN*4yOYomeY!q0SG!&rvjX`8O=VP@zsheDTn2J0&>ho+ViupQNupnr=J@dy)%Ej%lZHZj>`S-Y02!Gf-2iGk1~@ydGztFbAp5%BK#wto%USX1e{WAsBSFUy;(*U<6i3Lt2%!WFY0Ju`(M?Ao7b*E?2^G<5Uz_l|8Ot3>tNu%!d}2d9QQ;Q#>~+$kvri8>k>@xM-k(`v2&`$SG(N=8(DWaI!i~Q7$~bcj$t7q^W41@KZ?wyu1Tp0GU<_9Kw$Xs%DEn`$HLqBr!8_2JF2m@jZ#mULb@nc@r})|IM8=7(Svzo((r7SzEk$dJ@gI+7rZf)bsr4Z74H+jKi=#2e}92*pEEV$+vsqilEUuh(iApdu<L65hDf&cB!pNbyzJ_7+|lE+6mN}6vM4r@KXU?T)QSahLxnUXmCyV!d;;n7Nz}K83xP4%0L#Q)s9VkI9w<|O)SZ47Z*gL=I1>Z>!G@y9p!!x`dUe}Ak@yjxs18>k#I;(d*ZM`ssAMq=#Gd6qH+f>nJPau6x_r3c|+>gIG3o5_XmtVR`X<Q5~`t`TlXpQCnMBKwP0z03Uxg^SS;R^1`?-Mr0M(cT6f_93u))hzyTE(z|hU)-5db3naf*>U*f{^y<$$K>Eo<|R+g?U+ZT@rr@`#(!=%X|oeV@<Oqp%-4Rl&r(&XTzgoH6cHfUqN=58umRR<^?wlZiU2(CrMGHS!C15jkYh^nz#i;0y0Jd_x7#{O&|s_w!A)1|WKIyx(k)M~ZXa7oB3?90?2n?u%<8U@K5dP5k=@3Ybo@}t*7Z9uRQ@UTmgmMDWy-7a_5cj~Y=O_38g6wV77s)xF8Si*BBeaLnji#lJGeuaxI(8O%X7$MOtDFbjIEo-&-EKBmP@R7vWR>S9m)u+{JnqN@mygPmt5olFVY6IW%iAIEEv%87tOG33(u{bm*A_)0`Xi4AB<Ot%EIyX12C(n_BHcqT}HmpNIw5XdVz+BS9TOp`p{fRfL#^vOkP(F#yl@dO)!DnDSVyjCA2!L<YT$W@|WIM_LjN@F?RJt`}+;bmkvpRdqf6c(~BSR<-E-%8}#=DYZ^hg=3NEmjkva?nnwQ*{Rz?@!WtCQgqUh2+Om*6l+hB};cURTWoOIH(A6OU+#z}XvvpQXrf{fJkvCOuLF{{IFy$ajfmQ$>twcs$bpivaSkqV2l|scV_bPdp%P9n|Y5IrU=Usm?-Wy+2cKU<Ox>I6CuMS@?YF2jzE06)LH@sN{R?#kDu!7NQgIUAy@P))*J?_K|2Hi(+|;e@HGvkYc9-Tr`hdDN?uSIaH>H!{Pm<wCfqaaT3rd^_rPV;z;~P!p1P8B2!2^dQ8#m#n)oyEt>4^f^lHmys)4i)!+&K%=#UBY=58UD*<i^$egfT?L2V(*6g`j%SzCKy#<e#aR8jA+sJOovdK8?Nm*yT$drX_u6DVj@r$cuFc<y!xO1umEB<eikdhrniC~t%@~GADF~8tkZG7l(^96nQNa?%%MIKH4+}Yrxl4o<0JtELWDu9G{lw`W!oxwa4@=<BO2DLPP+|M&Ai923$^c^Ys*@d^fn!s37C>Xi^1>=l0FvHUN2)PcWNCtlthETNH>ZRPl<F#MnQy<Zdj4ctOD6BPXFLB8P93>OT4BLvC*aL5U@pA@^=fWGpxSY69!yvp$ryDx=*_M}n#A$b197@8INx33^)LVYi660Fv_=Day@dw=tU`K`0U-xdbYW?xHkzWKfs7;C7aHd0$_oti_<=Y9s%g=`&FXU)>p)EVTljv(O0I#9$I<+Ed8`fZ3FdJ9i^$u*&ZH&2HQ%R@~)SV@RE$B!;9x@MPA%0xjj*0!w#3H>Jo#sZ!#(}e&J*dm+F~c0X;l<#fdj)dX9o1zLmxDi!O<+UW?GsWXvlEVFqM?u;L3V5kj78?mIjJ(Nq-}+L(x;iSFyycR=@Nz)7=ugB1Ey{hr=%<qH4JUMSj~MU>c$)YXc%Q+WjBaKah{&)rCip@FN3QTVv|!Fdk;5M(3Ia6>5eKvUUhWeaP#vMOIYDLkW1aa@#EVK;MKw;%>V=TEU}H%9ulaoG2_SH5B_f$e()S|2I?A3%z5YjH?*%@^xu$JF_060qCS9M!xl$K%$Rg{HC>y43MJAqn?uTiiW7L{2Vf*U7hD)nvM^mGtEMPKtkywp{D5g{L?2d~wSXM^il#=sL9O^3_#p)#e_Z`xU|f$P>1nZ=T=A%QQ3#{5+Tp>5``?#Gw?G4sh5;BW$R**p?URAI?VQ7Hx3)~AwJ_8zzgjZ#nP!Wi(KW=G1=1M)Y$P_nD?T%e;)|8<cRWyvXOlvwHP*#^o2bFgbLDcew{hH~Pz-w$qqBv(87+;~zzSC!lWL!B8FO>ZV!j$Li8ebk+}$>jiZEXS6Mc8?1`RKDizh7!hvwutE&WorIkoG>ltbL{Dg8Hrqq=Nb2RGz{aIfvMG9bhJWJ|p7b9fXw4-3O97zZ}AIzp2JUyvNaF_6lymLN^$zjtI0j~hFd+b*m@2Qtc)8#MmET|QC9`A&InRU^WAyn^(+@J@g&MO(XUWqlOu7HT!e+H{rgC{}9MQ)Ixn*`QmWA;W)PSd|_YNvO1DAGid_>pT<VHPiU@o{C>dhmqjsdW7NB=*PCZa`@VcRCuJ>Iu0i4aEbXt^tjdYkm=8fHpN9lN5!t;ypr9gG%u3^l|~VQAx1A%wy4e4ae5XZ8ThmVPF`a>2BkhVLLnS9AlNiu*(v1Xg$^mq`}WG=-ct2RS4=A8ylr*ZH)_->MBPZ%NQfAtbM4Cj;NNp}qx)R_GWT^1Q7~6^_7o~{xuAVf6;ek&DBB?dXhbIRZ?`;~1b*=5H~SBFP&E<Ww1%@LPr?7AxQ!38@REyDaW5ZdIg_8+ouxcUbiLMt%|f?_x!LLs;k$VezkB>b)zRK!vGQd!<mfEz)#*WaIh-s~2$fKoC@}1S5)D8TnkPfGBX~l>n>-iN{AGTZaHN4T(j@?X`bJ)o>pcZ&LcAfmry#<{;Q0*nZUPfXn_=<A86NNV`ckUt7<U+I3ztZipg%St1}7zYP0(JX#)DK_;J2-^1L8=5+=?QiFa|kM5HTDuYQc@TJnWf~m-B3Wvv<?2k5DSElrw0PVfvKNg9gI|kKwhF0;}TKK*GTeVint=NM?o^Fu#8Hkd2Zs+VeyPnQG`S3?7bQY=O-dHqVMVp}-34ew2dA0ulSrDzzLh*+Vs#`(uZY4wQCK!;-F3^akPj&RJBF!LsE5{fP}|+zJr<U;lR{>^rmkTVrVP1`<0nlda{OF1rR@T$RxNgNhXHY^9own33k!`_~2iOLaYB`C-@-AmI*MHL`XZ1dF%+nyE}Db~pmccPh#Vg9ugvVw`}=^jIbr4P{pw<N~{hB2S$%>phM+JX`n*m-a9)rc~#Ar)6lbhn|nb_#QL2_;v>?QB8CN?+0Pn7Pwi?^I&8i0XdVLqrD*nzVOQjPDgyfEB49Z>QwIm=e#Phv}q<Ip&U=>v<Q!**WW(0HBj~?LG2AbjabhKqTG5U!s`)*+YBK4QkFIe!<j`1JA!#PWu=&82|%_{8T4Q$oT3l-T-32gt+_3pi^l%IwB<0(tt^J>NFlj{l@2w>O0dsTKRIbY?96!v6F5inIeVnML;boi)-5>X1MfqhbNHXT)X~|pYaaOz$Gj4`CsFTy=)tW!?7I8JgsB{Gfmq8N#<l>K@NA^iIa`^W;FOW<UgCK_x<Xqtt)s#0^H%7&V!n)isMReCZ+<r;Um#=w6qvwIsK5cxUhS=5Sw75x|KRHR7{rXc;>KtmVc(_@PcCt?S)B@~<wJcPalSlR{=h@LN9Z@|n4mlJ2zgPUAwyT&{hxCWurWT-3rUM+mY?EZ+S09Y!TR^*!a6ncFwBj_3&=P<!&2$#$tBv}&s5GOBoSVfS|OnbS!p>M^|LDDKcRlP@~rT>PWlVt7oA++>+e@0@T(TI0^Sr%7H#QE_3aG}**wx;Ab|2MWA@<9E8}{FpuTIisA=jF!aLFK$Tv@20=z5;p?)Uk1~eS(^elCjLcr*xuLR~$1z#;LW^nwWGqCHl;d~?*9pyz7nihJ}28;`$-t#(pe>GpS-FR-3BfS8%rbEVX=`YAv2^um`KR2s%j(0O$4`wADBw#D&F};RZYT{0qk@k)YI*rE}H=3O^0Hk*^A!Jit4$@DPwB#La;bqQ1-1&i};c2=0kBLp*h{}=GMa|!|x^H71iPExZUCPm5*@hvJjkD7L)xk7@r{%<^`p4?XVhNAu|A?IAaRt@1kt8(~Nc5*#Gte~LA!6|$;XVYFQvO6K{_tOd<JNWdfKM`0$Zo<_!M&NDa4kYn2&Z;}P4k7?qw;B6xCFONc^kBgbvx$d&xN4Iy~q%Kh-g3!6hI-yVX&^&S$Uv4dSV?dp?!5=fqYEW&9AbsKZMi-ti=XPb69ev0;G{4l7X>WGbmbNzA2b)ZTMJ-a-LQk;Fy;=ih!mltaj6dd$odccd3~lgEQHo=DSXjj{eOd;7mNZsMIobYt$t7ly+%YT>V3V=@vT|#T0nS-K1GU?D5$-EG;4)FpGgl2SP^WBex)iK?qMw-~0K?c2JnvK4)!0pt2;y?t0D@NpgE;Mzmnb-Ch<MWNTHrWQa4W;nW+Xq~ngf?1{dd2DxQ7tziR&vmGpTs2orYV^>g|r^%0(A`6;z5pGR#RhY#u&|9ycw7;(U5h{ah>+pBrauf?*R&rc;ydQEza+o+Xhg(f)>rbvJbq^HJ29;t>cH^4bweS;#RSCT*jOOM*X$V4nPpg@Z3c`uxV2lGEqgjVIswO*vav<Vbri%&^M(_1zI?{ehO}?%irw45)EWUnKw&Gx@4C7Uhi3^Q(UYy9TAebsqR$iivAOrp4AM*#kHB{?{(Q_Dov#>+yv>FWyPcTmi_OJ^z(1X{`yE36ns1%vAI$QE9X}`}0xaT?5cCA}FbXPZ8FvzqlJz>t07FAMWjNYi^3k%Zf2xbWD{A9Z(MeIE^Fe@0a(H~Z$!G<XTiQB}8j*0#pwE)Tp@7gHKG@C&meR$no1hE-aJ=kD3RdW_6v8+<@Jz{|JB1%!w9HMQgswbT`ws~D$fiZh!P&cudu}kMmbRtSO@N%IbiYee|bEPk#&Y|r8i_Ykvwu6AnJ#>}BJhg-hq10)3dJuxh!dJEHMu<JlTtr*#L^9{3UC#qX0SUm@93~jEPxCQG*N}0-ROH!_G#0FON_<p82?698Q!}_oKr<W)=?t)|cLkSOh|ok!urQ87LCHhoDX1PVae*&cUA24o_~aG;ktZRTXkv<G1@~U<hy&$voQ0H2<Oj>T4ozGp*+_gvblD^ZO<Az6u#$w$p-eST;u_<2JC8Ho5rula4YeEJAfc?Z+-0OB77@g!lE3%D>l7#YE-(?N4kxS#Lv$LG61zxTs&k$52p3_Llc4QixC-E+CXbXhOKV%watrZNX<GPLfUeTD1KC{YRk~6=jMPMbP-m2YKKg8IRl`qkAaaj8>52yyoKK&DQ)dj--6q9)8Eoc-Zb@gWfGQzKo2WP5|JDdC`)Du<eSOI-<2c+vhx;kI<Y)jjTu$K!JmWROVH<6bBIBaa1pz7+)ky<U)<wJVsy)QZOGYYmF33tUIwnP%Gq@;Y6%1cnQys>55n)^vwYrwcq%b}K0c&89Sem!J@NtZeb+}8I`PK((hykb2gGF)<Rl-1&IV{O%0w#<Sd@$g%+*ha?{%$K#y$o(m1S0;p3VI$kXy+Y2MtBH;dro*doDi+V(NTeQoOUfK%^Ymz2>TRApt{khfIk)D(RIEZO#hotf*KzqkwYVAi7)C4Py)u495>E(s1@&FWLXkKG?kDcLO|_nNca&;g6rZaZyIVB29gukDO^XBrAOt&h{hCGWZv4OauUQCh7nP6Yz{l5muEmZ?VY#Huv2T1@j2LQvanX?8|pPQHT~S#9;LrAz|Z~S{)=LC&&A)?KB>th+nsRS)3^$oMe5EhPhTj!UtY39W_XK|lClh31%lNSQu#!ELoy}$6~Qvv4~<M39`d;zcOh~vjHr${QilLX_JEfKHlibwzF%T)6+uyN=1d_6mqvM=5HgvZ+P%+rJZEBAQoUy%Y+^es{p}gC_7i(do)v4X9l5N!IC44-jKfplz(Z|(8b!k#mvsxI<xm`OSDggpjyztL)rZ$qlJTw&E1MU#<T6M6`)<!D8(EA17oCy&$=PAgIe($BLi#uc6IUU40k0U4cPovZe%AREZ7GOa!A3Jv`D2*AOw2dHcD*<4J@n<Bx{$sV2npFJzIX^W>YnD@Tol-JK>&9KE7zqG6B3SeG~BnB-NO#GVl`^}QCCX@ea)?jcs&`=uM*~SVJ%1WF`UiC7+o9Y1*O2YG=;mK-YKs<6Z;isON@|7+@^^Vb+0QTt7uB)eRmcX*+Q^#nuLmK$vM3;4j)r(?ZhYE?@yRFE>B8|4b38aE}%AZZikbqxeV~g9T)Z(rqpiMOA*x}L?Y4D9quYnGvss%9^lM2otU6ZA=Y@=*d|hg4bY7}Eja>+EO}t&d?o9*X|<9yVe+bEEl&ww&DYvx^^mf4En_t746FD<s=iU3cXp;+*qTw#fRZqm4H!1&s&N0^ezuvV%65bOvu<6@0JRSy&Twkz)lx5?!t&px^p1b>ooo7SvYs)1{s81hT`FXL;=9!rAazQjh?4FR*@#xj7$%Z_zEVeXrB0H41syJuIp3v6+si(q%D-7D(pS+IsU$`W2<39W!R^EVjF_{yP0PEfN$&WEd${_EEKZfC3&^0hHey3ojiDyQ7dmisHnZIkBQTs&+9sj``leip>g<DOaK{OZsE2D|v;@-ZgS)=4af^Mg(6aY(Hq03=VKL0}v<bp!9x-SMT-ee|6kp5oYO7`J1`~^BAgjtBt(cHiOg9{9I}gL%P?!adMx%6$Jy1(al!32nWcGXKNDQMrFDHRO;Z$@!V&KxM1UXMe2xjdT-5Fir2go*1`EVg~#9J+#ceJ!xOjhRzvq@@YEz?y67=Od;4olCLhiqzTIz9d1ccggogg^#<8-QFo&rF8m{1)kp|ILajOmSA6lBaK9K>c}^e|hD`KDbF_0E~P)ziHMD<@3dUE%kmLDzX9g_1eq?x(=I!u*_Fv3`nSmK?h3z_A7}jBM<m=SILc1M>r+3Rmj^U_k8pL-}Yg-WKt`5WU9Vxl<UVdyq0A?rxomuorayiUHs*!7z{lCb^ViJ(zBW3G~p}9$7RII_e%XUhBhncAagZEs>bD;A`JDbR4iTQsM5Ag#Rwf^<P%08>E&g+CK3NSfhVWM00;K}Hyf1xGB^I-%?qOG(DR!1AIaD3?*?shQ#(DyA^K*O<0+v>PlioCP?#<~W<4ptnI?Rr%a=UzCu2)<db89Rzg}a!X2Z7;U`-DOe{cAxCB4fuLmDyk2lwiScgt!%rt{Fzqd)>+NqL@KR4LuT@<K#kL0u!4et6NPExWh<qXA?{OX1#0??j8-tHqd|>}!URL#3;&M{a9C(gyD$D#!7}u?FhD>vVD7L9S)tB%CB3Od9au=nU}+P-<0y_%l`g+hoM?<NNbH(gB;J^C^9hsUZG)t^AJ8?6`2<_ym7&T%76CMO3GZd*Z2aXzetOlFGWn$(KZM2IM409`)dPs4;7nuS1z}G}v@&qDf=}rckeu<3|zvJP>=3bZE`pZs{TWdCA!}oPo_nh7i^wD3YIGh4{{qY+Iu!Gq;5}jCbe-l=@k*zf&DN(pIzTK-ThQXpJAu@EWH>?pjKnja6WW(m@tSoR?@@KpIydL9yeblsh7hPo5b@z_q$2e0<4tim*Xb>rA<iB|7x$`bw7}N=!2><(g8m$r;e~E#gSDm^BA(YYF^0zj<?|#GfF900!m<9+KfH+p~i?w)MLx%)UnX7VN>lJWlwyT(7oQRlg(!E*w5*g5{Q@FNSD%NdFuae2h)tBF&jxvdnqe#@?_mZZauOi0U3Im$V`?T8DE&N{(nO<L^ZL<OkCUHv*rjkPb^<BIk0J9?!-*D{-pzQ1hOGz&}0vFb}j3PB+rgeEjmbpi5%d_}$W;M%TG;1-)%;KDyOZk^yLiLC0M=T&e4y*LA2PL0~DJY+U1nZD7Rldo|TDACoF?b-=)ur<Rm1rgf`~U8gOsR1hzlYPg43Ym{Qdop$VGRj)<GaX%-@kk}|Z|Dhd`3raZBN`@q2s!|t<GbM)b;o=h+j$?ZqbT4f~n0*#xJ&O#y!+nQ27-jeq)R*+R4ps{~ZyIULVRxg~AFEIXqPWSc$hEM;?;DKL^-1?~UEEB*aYSr`cjKrK40Uj0Y<^k}j*!nu1Zh8g?KJuH9X1k2LoePhw#%Axd+N9|BoIQ2XQL0QaFXBNXx>9eRhyQ##sot4N}fmK>D=a2!Sj%o>u5k!rv^+OY+8}CLGJEKX!J$@9^8C)v}Rd)^nfM7JynmsPk1FsTp)nDWtdQ5nA@z&{VozkIEf`IkCR)K#59K<d9Ptw8?d9*VXLPHJy<o=I!lyY3ExG=%)aS?vvV6DIlVhyw`;%+TmlIwaP_g&YC#o2tZ^i#VNr^qpX=awck+%vdHocJf%~y+m-Kv(j3yN}{TP%$dmcuSd3;wzN|)mZH8PTuQV_e_@pH|ER$Je$*(_rVs7CJjf6J&bTG&lxmKk|8K_lm&H%B4fBuw~jOX7}(Bjlw^KWR8$@8cO<4E=wG4e98>vq4bnR-9Ddd$jzrMd;#5x968CjPeJhGIzM4SBKAOjTLPR7THKhQW?8}9uDg!nM%2<%%er)bu7}+ZU`R0N)pL-_A=%ti||bAErHkl1e<KSh<7L<zR07C4Xnq^dz@!rJvQPAO}B>=NIn*kmr7>&$u25_mDcV(gXEK?JkTAMMV#H|&d|@`u!|pD_tQx7+7*>~a5m{Hqy#RCyR{RN<|~u5F<*AC+M%qgF(Fn|c@VZpx$ZofrC+zANFb=HuY@Kx8STc;;KMzrI&kv5WEnjcK;{lX41VqSx<kp#s6lXZ7n|?N1imdpvdKEB9j8<4(1xjm85Tht)+)7({sE{DK63mtCzKc&j(lLF8N?bMno2B+g)rAlYB^*$ZnnrGmIJnd<1m+LNMF>{Sw7`Kree>5EcdIa8->;(`bvtU?yq$fY!Y+jI5=D#_C*6}%6Q4;ZSx_fzV7@zouw8A!-g_kry$-=Z#GU%^-&_KDHAH;LUgpVvBMPhh=QP3<1U?m7hp%M^G8XEqye$J^zvWxiP(!l*Pt`0(}O34B@zQ7Av?&fvLva+yBPA4tZqzoIi}v7qrSy9Ee8;6qXPj5lg%4O;B)?ln;BJ{vNB;*fJ!A5>h~y=IlKz<Tc!Fxbg$IdRg!IiMszcw8JB5KW7zPD5c}%<YW`8=K`S9I!vUyp(`XQ9c$rsJgsl&9QgZMDw!=>xgY%L2fsXGcFI{gYRcp1lRJDH?B4LF?<S>CSr~m*y|A|x4LL11@wEEvMWg`Z|THGrErd@aB<|{4v38{$>2+Kdvw)0~JLt-;c?6PE~%OZ30%HVwbT9c3C;5PXb4o%ecXcyzzf@x+37?1==;~?UB$INpV5^L;c5X(5`#hIyQmJY>qDp;s^#N`T=kEsZ<%jxs({d<vBOWZLM5eEk8r*I^i5D5+Wh->2ay&VBfYKPg@nWjP~ESuDdtgS69U>%4~8XD6(8AAbD0h*$0w&q*a?hXWB0(fT-U1*b+ex9#WQT3_7Bndxouu>jS_~y>Fow@~C<6FUU7J1Wy3xF_rtaGRd=+od^hpR}E15|=2Nhciw-Y+|UnHkS-F#1zWgZUipAw`)4v0fn9q!H$c3PzDhe;ZRWu^`s}yH^H6B&8rWVJY_U$5{q2paaN6mQ;=aAlzf2dzK130AUJwZ6TKMfJFZAxU-13pi-12kU0VNOHr%N4z?0MVa5gS<v*(-n8ZxXz<L>snl*ClR6!lNGf;<CBcJ8_cxpH4ZPy9vA|pa>05!e<98vd#5OJ{3p~4G~pMZ6|OMeW*MR>K(A9i*dW#lk*KHJR{7@2~0is7JAI%5N76}kldvJ@70;8~#?bA?h99Lak?|3xJB%E!olg`GEe@4<RQ_J4tpQMFI-&RI}6VSM_DJXmk`=rIu>#=UP(Pz``bCoezUxGo#+#qef5@>Vh@&0anQ|JlcoO;D7J5XE*m$->LOyp>jlL=EA4ki|!(U1GHvONA!wtpfRN?>@zqLyBdL`LTmCICxngz550O9ts3JwA$)xI|~!FTSAn4M+x`nKyG(NYPvW!+mb>vO`0xT7gtOAX`x<5U*?4~VqyzEVjv1Z#Wf!Fs}dEeZBtjDlfc^KN<r~Kf(^1Ox<i*m_G<iqNUyo5HUTXX8gIVwkfphOmhno6!>B{a!NE9?lxZ0NT5?|e!HV3s)<EOrtcpw|(m}Mq9m@_>1Ey+^ChESF-Jku{Mq$9KXgvn0OxqIu++qxELb|eC4WGxck<k18MA<V3hYGwQ`LQZ907!43lJ|vXnIHabn3LZ<gj{cg+A^UHt3u<s9Q0j53lpP<k{C4l(i8GR1;eu>irP|H^u@|Zob7eUz!HEmp@{n>D4ds-;O46zQGh^Lcm&47-1$IaJEy&Ds>mulwmdW}GB~CRY_kk!H|@}CgXR|>FHhN;l#sh|4B$}95e4y^<|p>t5eL^t_6_dl01F<#Z6>KBle7~^*Stv|_o{as5HYFKXb%Yi?b`E~`S8|EpduLHpP{nRap+}WEj9E8Jl^JbbM!h9-bcKfV9U%_p;8(k36dt;nI}f!=sgwI05waMA8pnbiEZ^H2J&W#$Qea`brN0q#;g=S1^s-O7FkfNMK$3AFR|38`YzHUCN&iE&Ip=Tn#|yfZyusK$hon)ea}!WheQTmZDpe0j+r@rXTE_4ucnwqo0DzEgG1ThSKm-!%Asn^L|>GK9>YbG#?x}43$U|gSzE`mla!SPv6h*~x?ELeFLCzpkp!B%;!<2SvU;|B8SXmlA^5ZNeiz|o*91mKc`W1k&Qv$VmJ8bKs6Vm(NspzPm^8V~GlI1}Ub@E~t|e1gZ6SYCD=B1?HkFAITs{Ym{K?wpo&v>g#K^{7fqZgSBH0oNCrZx|$jmsEVdKId)Fm;(&GKUmKm#Fh1MZXpk`0`u;frt{<@!0ZUiE|Fm|hN(6PSCyZrWN81==8?149wdP_H2eJP33qZkQj{29NhA6ceD}BJ7GKo$~>JI;7jXYk7M)lrE4*Z234gIJZ7@PkLsfgCt|EMVU%2Ym^4{s}8?#@|hzuTk6eP^Z$=k0#H<`$4iEdXMy(3=9$qgh$UwV@t=fOkuK?2@|p?rJ`|w^+%r~Pl%U+}rxn|pUU@~wO=M`v5W8o((M|Sfr4sdyR9PK3tqo`+ReOYdoeq{vmrIm!Vrec3Ocq3>%Y`E635tyr2RwR4r7JWZ(kp!1n3^Lq6iKi-$Qs&pHR(t;&2?d2x+AUPIv9Bowm_=UZaiG7j{6rR-A&X8pRQ&Q%Pl$LgB_Ftfh>zd`r@l}lM*5IwHA*E3l4YNY&a=_EGU|q?s$Lm0r-jda^4JSc<3JK5r_5A2uz52a=)uQ781k)IqoM6BXmR4c{=^(F@PB<?!%m^a%w(YlCK1hbeCP`%I6A!sbck9do)0og~B>=J@j|dpQ6zmdE0;X36rD;jM|ZBkncgOEN^{GmJsLXP|2A#Bk>XVEQ}DVm>1^psp2@^sQF(#atX#IxFw%Z03<V5AVTnn)w%aU*?MoA>t2OU9Ipg#MLBP5gS$3wcm(YFsziugAB0Vp?nDx3(R#Ll>$t&IQz=Dej28@H(Y}K#M;qFbUQ`S)$no^m{89MqEXZp1dvLt{P4R(U1Tj+`S~6}6y12#TP&VBI;v;T{>XJ%yamc#PeM1%Q9@O!9#zmQ}{WdByIQ-GblSX|KxRTI&6R%fWd5CK#%M7AOO;@H)?wVUSR!TG(+!&Slh||)Uh*~1G3<X{3VK^4ardO*0J0@wE^~&8d8c()~<R0jcuSS^`c;0neW3gcGJ(IsNQfa`iwXtMy`Wm1zm)jY!?Cfg_ul$-wX1CzEO;A_4_+w-{0}$C+5R?~JT6i<*Z%kn?@spMKCW9}6t3M_~MgFK@q=FsG6I?hEMG-G0_0LaDRh*l(rAo<jXg9!?N|Ee47sU<dpz_EXGUux|oQ+^YsaRpiie=1yR^u68)lumzQjTE5<)zWF5Uv;eDSp|-_^|PDA)f|)G)$AKAWrmD$GwQwo*z-Np&pQg{vHya=OKppc*W{5fga^m6fEj65237A<UMQf3}^~lEP6Ig@+V$4jU`k^7$#aP8Cv6A+RZW>o|G&~iy#ETCmFaE^S%)Qx;-p`%`opZC^nTtRbwV<hCvWVQseb(Ed#~O$kI#WkGH`i1)Q47RV3G=`~`B~7q1ksEl(&Iumt`}+!h}%4a^SY8Wm|-D@9jL5Ad<dhJ@ynYOZ0pwPSBL98H({%sR@i_C8{J2)#tyD%$By|Bj<zV#q{jH|clk!{O53`|(-QdSpQYdReY4=&HnI!tFu=J!t^WK@j~whJp~q!3=IPR~C~$i>o0Fli*$e<X2kVc<kmmI`z?DO4P0U;IalW?6IuZt_Nst6b9pP{AIGM{Rnb7@L(Mff*%~qS3m#}#}uS80O3FXBINMy!XM9OdP0X({PC~_`<|~!JzNMf@(-aLO6&l=oL4)*;x)+K|8f3D2%N}=jR!AO#9~NM>}f5k$hOnalr9{Xsx#(w^H2xPmTS^@`K5+I&@!5N42t}Wr_cjl(OA=A+SPV$2?jr?Mek944YSSs&^pbH09(x|2eJHCm79MtCuxsM++%nNAb<G}I9ZMZH3_Xg0JKyBE7kTh4RXBSM`0yLC9ucR2V;Bm9>*X1kq~tfbWQ+)Pn+tl#IGVMIP{<ysS(p7cY-CGa{jfzoqSxu#KnKvMm7){1k1{H7xNE(8*+EnyPG=JJaCA6)cjJ94-Kte(tLNV@h?kbOG-=GkNLnp{KCmdm$JiM1uO{T70l`~kxTLLDt@V)BBx;aks3l(yAB6s{3Dp)KE=slSlCuMtzlO?zSSTg&h9;px{OcuopKz~k1i@eoIWUbeAy5Pl8(x_a*rOpj>cT$8BP87!4Alw;Ly$z#i+0UD%Pk+cAO%Tq=^}2jhAiSu#b(6jMl9ot?X=xUXYPUjP+8l1^P#ZISn_to0U#4NFex>?-Nzn{Ly_p?m~HQNPu2F(v;+>rHH^WP6$D93Zg^qZ&yLkA!=*|5Do%}p!I`Kx@K4JfPWyF=aqX<2XK$&AZ0ZA?gLs28;4<`(8u@VAfezk#6B9czv*9d=2ipfdNa(%hWc0W0VqKSSeox)$)2)J2Z?}opW|~;3%A+|n~YIxY^cV#qKzw0+YG7UM=lr;1>N*GQEQq6X2_9Y;L0&4Q1gkwP1VwLkmLP~zlh(+()vxDTo9rDcGtvbX<<LX#it|wPbI9ztMJjfMWU`X+iKBaArjf{BTg9yb5uT8hb*L?tw-P8(%dMGUS?yqX=<7DqKz1z6Vi!WD-_OsQmyo@1n@eM$})vWGYTzke1|9rX}`kv06wLVV7H8@!$vQ0k$%Id<~%h%_>OlUuCl}n{YTLt1Z2@pODYTdn;~0SAAOrzn{*r^dPPinc3Lbi?<;_E)AQtA|1uoQ8L9gS{K)}nDl<SI(%E6=Yt597407eS`<1+!3t)^Q<tMUagY14-Wa^C7M74@zr3pT;ByH*r7!xDN3e>!gk;VG-G7DQ9Wt8yQlBjbhlb|dZtI3D-1CU?h2>_9DnecLqrk&_!7ajYnmEg&K80>XV8HYO?xF^e61fFYm2Ic9i28k7NiZ=HNepQHJ3YMsGroyzy18&p1l1YL8<L&XDADBlcfN=|-qHl=Cde}$4I}&mvkGpIL3M2(UVYgwVETY0$DV#h?iFgc=0TO;F1!&tXf>&2k<sbkteoHA_`}j>v^6&1>=!#L*vnMGx!G7oLjjro<?d!hu8kGI>WtMMCCtcp%o6MUgmEQWi^^SUMw{!;Jl{Gl<GgB~d%Di8rxu}fi%7SZHYM(y=9Vr7@LciwJSBfaSg}-aiaZ5XDMiF!3#%@p2F<>o$|AEwHby;P##L2b)@;>d^({I#1FLR%Imk9rCCZmhtH_!51MUYvjgfC*{EtI^WT$|si^R$(@qYOU0a4$Lb`{6%+@qqxyZl(>au|qX3SJsMGxsuMpCeES!X1>Ike`n#SFO}m_hAnwjvN%02(^Fk;hRn|+`-RJp=U~a;pkVvtLrC`5O>A)SU+zZVIH}S<TZU{CHu#WU;tRt;v#j6!kZ}S0ZlO5j%W>;z$?dK*N8{AVd?MS$xMdZ#SYLGceGw&Ymf8jk<|2Sjf1-63_GKyCpYe6cR6kC7rcR{aaaErCi8FWA`3Mw4lhaZF8mH#!JC@HBkINLUPyo3z&)$jBhr>z&ck}jI-Ld@{A2IRK*6WaIl48WFQ<+kvtV$UjZZGIHtP_W_tTD=ZbhYe<1@0Z^VRl)iyUCw!q=n&vHkz9df0`4PAMqL%Nj7Qo3(GSlaDF<`+1p}OHi>;g0VaV7F@dOZv#o)CoZS!MKq~4Lh4Fk5v3Nj8#GWB#KX#ab6bw?}b}(~xH1$%XBDDmNmeBIr;9&e$P^VENsZRX9+m9h?qk4}-p_f>RjSdqr_7pq75(6iD>R<-W?gkpdHf6X>BK;~r*TnPkHAUD5YLY~GN}0$ytVcMI<Dw+?NQmhw5t1RK4+zeEy$=a%BiLl5=ZY#GaF5I>->jgQjRiv_>UhtUf6>C|+hbP9ueFhrR96Mct=79w<fpytVV+Z^_R~sijNh49`zv8r*O-_N!TrplgMonUp(!f}^0umsGTPX#(|7;h6YckcmEN#E;$Ni4xaKnQM)V}z`=X8xqoeI>s50|cdq%Wu$|n#TfjXDMyyH9n-|G$XtiMmiPaf_};rs3GpHUlDG#3~EL56Ek0Uw>lTPHXXF0@18!EKbKUp+KeQl=)0ppj)AU6hpL3lwM0)4b+eJ}JS8_-+v&L)jrwY@Gufh<xNU>!CYz#1m!0frwB(0Hoi^`4~4@e{~#g$4DW#g)786Sh<N&_<)>}T!VN^LcG4dxtSe4lw_0qN}1#`Tg=^|l?NABLGD#*F>D>JM*zv>@*24-nTtJ<jHqD~djY1O#u~~lr7DUF`Z8QI8Zp7(<#81E3F$)kc#Xnh-AtZ10u1J+B-+-c$K{)9TWad=&nb8%E17bK^$Am4qZ&C>xH~-VM7pADX>+w>Oz}YrSFsXQ72RvWg|TieVVT(aYlHOLo3=|-%1C|Mkc<W()W6O{)~^_so67)^Jvv1EAwy6}h`WCpUaH&nR=J`RXyw2)QE0OM|6V&J_tw)CTO!+$9JKB`Q*vxj6RJ4{)G-6;m&TK2bzSEFMfI%!OwgR@ELgHLR#iT+BNcba{5;)@-X4Dn(FFbn>xNBj7Nl-ibG<tew=Fl1H`<KKdtS>ZNZKX`7HadhVxSwC{hF91F!*1f>-}-VLk*$r@tWkz%qNo@KPVRB{Lf&nO0~cRrA)v!2wV%91}f>gCb|Go&v>dOD~{zh`CP!z(<Bn)0&Ct&)(;)Mz-2rGll1_HLdx^i-hVL0AgVv&!nvaeS%=jAGC-KXvY(~jkIhKK*^|OaimA5=UrWLiqt7*mXo;YT)EYM-?L40u2h|w-x(-7qi{c{`P?j=$3vn`CG_zg!Ip9NjIsxt6@f>Co0WsWKE){mMyVV2_{cRuT^B2#hjhV|p_NOzv6Oi@+EqC5rN=MVgH$3AFttShZJOun<*%&%Nkp>$}GyeZExd_dsS=k}%x=cIp92Os{8OLcT0`1Ntz8AZ#{+Gd1hv@b5hCzVHfm@*K5D`q%Bo@=sH2pi+(s$wI1%<d?n>Mm7Z*6go37+B{hmYWdHOaaY?eHIT*ao>jo+P$Q?7eu}iC{TpQK2`zn3uAwn%B`{=p9<CD&Z;eWmHleC#1J3+<mlcQ;HR`UkD1RGGjGcP}UN{8<^HXRns#`EE_eGrH>5Es7yN(2VF1?^!QRR04<{fnqrz2{ZJ;;*u9z7A34B4R*7q_52_Pu^1SxJ_+4a9Uma<Ob2>J`o35Q>XH~^)BxDA(obHg`Lsx&<X{^Ft3tLs39w&B5Zu{IZGta9>tKno`(VaT1U3WTAw#^_-xzluXDC_Q3SoHG_1<1Hbt?bJTc~_y%){W^<p>CVhrgf86VMKi-S@<@JW$*9c{*<u!4DNr2pMs5?0~lM%WzzC3oFRfSHehLKb(zr3VYWIN8Xf`_mtRT6%#s29C<f!1A!Q#Qcd*LJcK$*9bIHstvb3fYHQgDnS3t{;xvbL)D?nC*Y#%D808Ft@(7Bs+o?V7yjbf}1^y_b=Tq=^0G$pqrWkS@l#752RpL|Y%T7Jx^yCRWGE+LgNyLtu>HrA){@uCDmH5lo_Js2DFAZd6C9}*J+v>beCMqEfoOMOl(D9{@YFl@o<@HmgP1n7&|j8>W~OJ7;CL(U5igLhEoCtK{uO>u|09}kxeok`@~>JSw6a^x7|7@8+dyb*KE8rxw*hetrbGwC=}h|9HzhznDfAI=|IyzxS`Vvm&7T7$=skp+Ia->DqcZCE23MQSoKva#-mq%c~aKF)*(Mxei$tFVp~nsMyQ1@is7lpTQ<1X1JFng*n)YBsyQO3)YxAB3Ta2{AdNQnNT3Xdth`5qz3yOa*B~uV<D95wm!kkVDGS$@@!VT8EZV6g#+G_p1IF#0NW1EK;;Yg-tIL<LH9__cN#BNlb)n#H7e8j~|_g+|t6DNc=%mI}*YUf>@9~(YMelvLW!zSS1Lt=#`1ay~vla*$Kn8UGuD(*p1wL+A!RB*#(Nh-6StrsOW_>P&5;37>>&Jg|WdRKC+OG{1#aBJ-ap_)pKc`uukqAufl1Uc@#Yc3QR<ur&d0QXFPA~drN5xs5;Bs^s<5+YAYINvkX`f9OER)QyOteaP=587K+#a!SEoaA<s7!`6eXHEwd!!AVO1uTUV@+P!7-wp)FXOCcSDJ5xK2!g~8Q(A;Jn{cr<OKtfFzJ26lhjm?#r}NPbRsie$PJ!8T|OIgLy<rmvobM2D=gkit$HE9BB?*mC*671W_CBsd%B#ds-0%;r*VwB^yIkrw3v#8E&)@pk@vE5w_DFjr<2L9PR8&!!ksVxpM~clH6XUZQu9X|S=l!JT;%p4<|;mxJKa<~Q^}Fj1+o4r#>2BaqwYBq_o>+fMKNlN^g*YC<B-2-l&?lXd3*Pw>s9{2LQ`jexoC^N2R9SjQR{4j*M$HBW0pyuXex6HF~_)zly&e<_}7>GN*edm3Ya(@tXqo!cv49uHC4hext#hWVnLRN-QE!;1E<=IZ>4Qy{B#j9l*o=O)!(B9pqyMBc5npeoIn`$Av>rS7N7G10#h+KglJZoh=F_%{h?i~supZJNtv_!rn<s}qw>Hi5<@1kh&Rf9R8Yh;6<JU9`t+96se=BCChU_8$9Z6;SXSs$hlMwZ|+bWEMEcHJ8>muf|)qjj+l>K<$cOUkw>n1|NBgtcp2VV&&=Ou!}4kluo{&x#CgQcApM!P&wa9v{KtY0AnO!qr9svFLNumBgv6WfvSkEi(jvt<6%7*iCj5sKE_pgY6$yMu7zas>8jOs$tS*{4E*oBA)ReN(79E2L^n}^-ZJ`86<2NX@-2jZ83$5w?)+YGo;c*|z-L6CzQRA}m0VfUPiwVwW&zU_se>?Li1Fg+&>buk3kV>!#-Um>{YeCz_|nE=Vb*C+oZq;*V*6G`ke1&KVSd3vlp%%|oSa3V@)NyQz>@Tc@)N}*uOjerxEg|yxNQ*0Ao?ZnE7{+rP?p^+Lh9&%7VXqWF^vdAw1W;kU}O{KeIVx@5R8xf0q@fTX~_T^i^*l!wEMmhL_diU61QLJi3}cp53F<cIdwba!RnL351o4y`qs{QkhumbxKzMIq^N+}Bs0akJk@;`tv7{(2fGBL3_RA{l=S7%$}`hy<@1L`x+tGTW;@zpV#{C9@!82Kw^>de-E6G8y*~0>X!Rxhsxe8q8A(*p_1?zzel6JaLb-s+I%ueJ2U4V4_`f+4szuB~M??CEA?$Cf*nWY4LWGm(MdI8eem19uMP3bKn^DVyt6f>LogvU<7tn2uTIhullkS@DTbrLS^w?&qP$f_V#$M-Wz#|;P+;{R{1vKHhjf|5hqbdNE<DY#ign8j5EXocM%FlMUDgTJ=gee3t&23Jn1AQx!d__&_T%83H3`l}F>+Ar1t)QnsN+1C|KvMBjM>31JD*k`M!D3iuZ@!$f|CmmgnKQh)Nk$%gr^O;@tfBWdnt3!Q?NjX<v|OS|3d5(Cbj|Dhur~>W6FG-fK2MB5P~prLlvgdqO_{WcL@QshjzCfJ;HK0JM~M^9N?_ODmeNhwL@<0_z|y=tM==O8$0_4R<(gzA1=3Jb$8Z9%Fp9{*k5?g$B<PXH1;`?W91IlL`?X_wlJj6)eW60*if(fOhtt@=wKDp6=~iP8TDK%UgQN}!uMHCSVq*Rto}vtbjm@m5zV89AY-z=pjNHrwd9%cxD;&lti7N+~<>9*hO^@|az4|kbqhO)+%VBs~$)+a>d6C_+4I-CbTwGZHI-jbsS$w?iL%Bz1+s}Cs%ERREW)a2wDn>-_ZEnKkPN#`j75whAFw-at$1|wVXZq+x!qhrmG2w#%+5KP=L%r&kMdvpF&|L`WCYGqncFugq92)Hl6`&YjvMLip4>E4C<dbMFDsQK(tUR;$IM8M9=I3A;1`s-VYNBS9i%IKm!&&Nqg8UTw1@}_9Jkl$zH#T2>+>{cZwYT#BSNLRG?)3Sv0-!gUlKD32oVYH|Br?x|kKc-@h&b22L63s>^~hSWZ_N*SQ#1{*W}6#m-xv+Pd+jZc@V|_4tdzy6+x+^vjX~sJW=lro!tFT@m^hYrqOUEJGqGsS@9&C*0EIUir$m{38??7OExrs#;*H~kl_1Ez-=19X9dh|s-&W#_LJLD=e@%576s4dD^-JF+nWI@+97~LKP!O7#e5x%GlQ6B+Yt{=l_qpWD3l!kUW5pZE#ms?R(($aTp<v2H{rs2__$L-}cH#Y)yttAqZbs2_V3+jYbVDv_;;}?)p-|A0ZCQNFHXAu+Wd+&Ifp*6SSaF-L{R=tD9qjjG+F~fYABG=MW_$HlgVGfQ0A5ErFgo-eT8iwgPlNQ^Z;U3RxVS-KzK&tTL#kh~z1IL7>>nftmyk_x<$U1lSiLA4vT)AvQoWG_pzqUb{xnd*yHw5*&0OqsIaUPi+#E=t!>9BwjU?u3RZb(&>Z?HS212O|Qi?pYN&9jolhS&eeh(>^y%-Mcy*y6&yc(<Y8@c;;Jz?_v68?Os%wfg4ka^~Il+o=uq<W{3)Lj^fx2&)7IVrzj?X5F$G~A>`UKN{T>NJ`?$K!hAA_Lvvu}E{z;NE*HK>gwNI#K@3G{o<WkB92P{TTu-L)_e8W6M5ZM!KY@oh8Yw+b(}&hkv0_v)3`oQvjyAG->%Nyf84sup;%@1(Shu+Vp3hO6)k<Kwu8fzg2IOS2<sEReoRMC}DJ~cLKwzuHbNCtr0P}w!E-w3{z17*--~1vG>|}$>6C8ckRmwTP|phHyQ!HMh=24>#WuQYu9F`ynV~~q$}F{!RK^K3ZR6y&ngTN)(+YZ>|AW>V{<~tW?tSiLsPHyP=-iLOXwY2gYiJZoQQUe7Lu!`ly^@mH5C|#Axh$y&S7wuPF{#^S+shi2iAw02x-%gh)6<X7j0m0l`0pyNHZS{hr4TKTQq$~QqfE*?ar$aY`7KErZ7CEV%^eL&M;HkRN=e1=i4poZ^ODq*<MCO0`&QkWJ0N`7JOOFAOeoH0zy~;rpW`RTDe#~GJ(l^i{xouCZo+{wN~YjU5WhCTAyY1aK{ihvH}Oore<&EN1XcryK=DV<P(Uhe~rXO0v@aqDm!QUr-HNd98VS3!gcpY>KX!52(+hEb)I{0f5MIU)*vICxKXA0s60gyf1zRr2s5Zru%!m7VU=b2PbOO1BfJZ}Boislc_zAX>hF8<OiM9&EGFv#5dlwtaJ-t71(hQn^#ydcjKP)t!hBfx{|Hi|8a$R{Xf6u19|olg_PqU%v+`mJbfO|iC%)5N$gzFS*7Z^wZR&6ebku1@${=F1*v+)ufI^{&R78aEkPjh2;Av3J4A*d&vKL{@h8RarhG*T44dvg|@{)KC<?mfUS(hHbC1~AvCrbC?cBF2xWuEEbz)fN6&Wr}ARRR5$$h`t*ThrDLM$By1pQS#_i4Yw*ZE*2j?kOi6W3zH}X=+)O*XUlY&`?@?JXO$txJrOXrQ}0lo=gCo>xLGyrH$-}hD#fujSjV5vpf~FA}WjFx*S4nl9KaI@T$$MQ>h}M{8K5VGqo-DVi(|<tD|CYmh%zPWIq5&S{O)2aC>Xomt0OEuMAZV+Fs6sNVTkZ!I7Bs(RnUq4fc-v`uMj06H_Cw9oXh(6-Xhwr^E8>L{&BL8BAe)38_R{l--!rUSb9Z(8elWo510*Y%bE2{aPgAB=xDIol6yLX&k5=OQGriN0vux!R=>kxe*Z($Zb$UVs9042t%d-uI%7hhV*!w5YB$ivN#a8<$MrJ531=Z8n5@RP&RQz{Y`DBn32Q!-yj>{hvmIcA!PYh%r+FQu&6U-UXKhh+If2rrgUN>!+oGUsspOq@F+~+kT`8H%pryuW|#r}L0*DC<ot(3ohZ5AA#&l<yA1{O&Ct5%KFnZhXjJ_F|F{-tJnj)di|SQWc5iN(DZOPPBKcsD02yX*gqasw0-*wK0x|R-CuNS0evhyH|0#W)l{RDJYTLfY<*VM;)23`Wqj$gAMAinRR%iMwrL+#HL{uA&^_#74D5Xu^Wr<^)847G{>+EOyb2BYRocyS)vYp!6Y<oIG>-`jsv)Ri|TcN}13?=r`E!(aVcBetw?~y9GuE_CrV?WvyPK%O~(1vuespMg9pl{Et1V74FeOHyDB4o)SNI;i*7MdFEQAT^3E<Q{u@J1vTdYZrUcdIc{pMA7d**%;6BTrgN0eK-N7E|qN{yE0l*FL032d(s|1|6#uyUg_pHnWJi-Fs10<*rP`<Enp?+>I^K<<94gT&x1cW#W`_je5y8)QCi<KzJ~`{2q&%h(uMT4XJ@P(aKNXR3(2sxe3B(BAq-}gLw?6bGhcqKKF7-B~zcybT<l|nrl1zOe>wWyGbh+!rA>Q@6T^Y0wP9$FrdT+WW(c8u!JZ>(jXyeXuRWxOlr-f=C5&<$W5Uts&VZ$4Cd*GYNLBeT;3VKxPDV|Q{ZOM-}e(yR8>I-ZJfOt60<8YvuK6OelcPe%NlDnddpa;lxpI!>`nPKmj1u=j6a`TtA^r_YmM1{S^alm^`ibs9NQYrKMCFaaqdSJ{PPsz=qeQnO-T5KR<=fCH6r(tC^kWnO4q$ME+n1c<uui@cI+pM%PcY$B25HdSPRLerBbev_KO^msDd62iL-3$wz+wv0)YkyI+!>}@aV?T=yIdXtW|Tr*|kChIuQ@nOi&VgSa!8n7wIHo5;cE9`ZmG{E0wTg{rIs)cWU8xS8o38k};nLUvc$DkT9YH{(=Qn_1cOa`SbbA8o7N{wI<<Zn}lC(dnK3Zs2(E#(yS8J37>p0U$^5pE>a|tlaq=o4Nz#;#!`+cH?s08fK<JZs1^!&Jfv_CXr~W~nJ@FDm^s8<fcfJVV4^BYQ?;BbjY`CXt4j*C6c^c&U<MA>Rbt_sXd+JKK2LEjrPArd!c{{-Nl^0{zdlvLE1TQ=3A+Uc#7=)71UP#;C7Viy-QL*kwA|mVWo=OI)@1i6CBsf7sqfE+`dlb2juRiPSpWu^IJ9zI4B&zZB9}~rolC}nHj}Nm*OvVWNs*dm_uX@CWu=Aa)>?0OA89E?sArHbsLMV?5=BhnKXMX7Mh9ND?aZH>Lax!Op!90a%3quN+mrVhx?NT?+6->Sk00HRV6_l8?*~A|T>EO_g~!S^x|p%D`YDVq)S9J$Rs=Ax)lMHE5*WcjYg-{AMub!WynBai-~bLMM2PSg>&XRI&juJi+;CkcjsXR36@PfaDI{c~D|#OjgH$uXAcIAbM5nIklGsDydJYc`ST(36SP&mjfdXNl!vP9pM+_La05Lfz1{^>RkBI_|4o=YE#R?h75a9xohX?HNur4^5a{>==plYZfgd9xQWe$ZK3dTbtF?BLspO}wGFtr;-4Aa_Z<l*GfPEIiG<H<-GA(!gp!Xj(U1cQx9!2-iFVo9-rX<2D2D<Tw@j2)BlDTT&}3Ns0pnDYxuaaraeGy+*e&Kmn&ws);vyZLmY4X3l;_glilbpLjo*pL7T=^()n$`2VkqzC1iP<CIgtoHw<LZV4!YIE2p6E|P3D(>~h6|_}@mYHL!pgZb@M6gmBRhrAU(WmzZ%8yHRnkEK-etdVnI^(1-9*vO@UsXGmDi9c%T}Ym^e!!8xK9v?b+sXqv{b;K{Lun!b(m;w5Y2}0Y<90k2=Vx%9avBOx3>@n{5)(Kj99j8W;gl#&<CI#5<KDcgn5!z~rg-pS2BVnKDikEEStUx4?$?M%_k^2ANpxe3utH`*C3K*uTV2YXEeZ<7t~sWGWN&9G6eo=>7+YfuXVzv~dl}|Njs0le*VUq`+GWXrp^5SFWlW-p^_LP-_vmnbgm7{=@9#ERP{$i+!gnF0loCn@%_t|&Hmkc9P4-u3VKcnEGnUe4^eTORF!$d3ay=$O@B(!+>&Dk7o4((m)N#YI`s{|)+4!p?7rA5Pzne%m=9}(Na>#y`iKgVb0m8evHa~Q3Ltou<j2)SNo7FvhqxQFy^8LNVe{g1A;&g=V+$GfNwecM>ZY<rP8`9fGC4J)#!nHT)Vl80=7_!FBihU5(DZM69&W?@8*XXvkjg?z-Q0~SXQp(4k%VKX|b8kG~FE^&J`(}(!L%Nw(RVlY227Nk<P$Y&TixR5+-i103)3EuncMij1oAJF*!Q1e{?#Q_LO>O9{UZT;61StiIc3*4_ZC)M-z81`723MG1&P_WTyBXD@Be5_c;zTYM&BMZ?(hQvc8kZW%*%ItdaHn~vy)%p*svkaQBe%*ouN`hT+67{jl15T;fr4easOFdM-bQ*EmAknZ<LlCrUG7z-fy?Uf_1>4L!W@PjKfPr~J4sIH@_Qwd3bP8;xP<a{5VrQwF)(JNk;*|G?LAO6LktRDD}q$qVmyRqffCO9pk1ZEerNwbeV`uTtODFxG;lL#PdTH%`;pLOWYQ$YB$Fm7NS}gXaW9*XJE8-*FbfL{sDwh0>k^O&5JS)v!mZ>$E1E^FgBRctAsm9Wa3Poq=uz*0cff?dLEjsKkQ*EwE+S&Y0h<xb!5tz-NDk!?66q~mT;#hgsB5CjfH>qb^%whsBrspd4S7^0Z%9XjyLl!Ok@U^3NCl=sg^CfDb(#v8sCT&r#*AMV@m}#q-+j5TQQqXA7e+mp6(vTgx*JmqZ)5J1bY4Ow9UoO(axaRT5W_Hx<QZr!s~8qXG$~w^jkzv+F1yyS#d$p3-mz%B@5#d>lgxl%k4B(5u@jHuSrI{>tzlBLcjcH0mBsg3vl{nE*ePWbNsK~!1pAIUZ8{4|$~mw9E`Id-l&N!;aZYL3ID1+tq5nJGaESumd8$XEnrOwcI2C%HBU?wsIo*OD|5y~xp;mUY*XW(k$GOErBkfH0_xVH=A8J{ip6#)_Em<NvA1mK{e^$rcOZrtfqT*{K%10<D5a#Q#uvD-yKc52)$!u{Xvc*wUONSU8KG(g^=TaxH96y;)n^FT97ju)E+MUv7JR<Yt<RqItYO4G4CZ=7zj2e$?DL3V68Ywo)vODK)#@)v7Q{7ABWM-t1G$wOjuF3~a?tq2XFav6b^Ohjv1$^k462(<#NR1n8%p_IgmR(JzySjjJ-4lkF_WL`g%7=O2{~c9_(V5x`RR$<r8I9IAD_wV)liP3J42+Gr*{!7Jo}?fH#s}H3o$z2UBfC@Ut~l@8CMRCach+$_IpLEKR|@esae@j#3bECge_j%jLVTHT$OQi}^I`zQT4NK_qzBJ6O9H6?s6_dSB?S}-lP~}r8juLY;dn3@jHYQCsUMU<NK?vB#0UeHs60kg5DY=$2s4H#0|YY|X^;T$ue%ZE%eho6s}>mRBHs5q5PJ^bPfX>+Epd&Z1K1tZL^at<sS(p^7LKiGPNX2Gpzzi_)fHAUB$l<=pzoYBDVOs2C_ek&?9~Z`W%^4-U3fM$0cufdffIgLe!nQ@Tz@@t&cIx8hzH+ctHKF=Jc!wcfdD8&bq(}Yx_`_ygMax}T0)5_mq<&E?^W|ME$3z1F5<;;Gi0^fKuL5)t41e7Vz6S0r(lhyPp(Ti9+#k1{k>yCj8*R!pi))!1F$}q=i#?K3~<%C44bjlvBNj%JqMf&1DT`y1+CS1r<)LXAob1>qrC1u{nzkgMq~M@A{tm%B-z`WF1_RmWAz@*H@0ky6|cOuu#$QLX2-$vo)u)jRpx09f<>tqfk^wyK1uYrMx~8*PjH_umCbV#1F8JeAqU<97wZS52Zm4qy;2Ma9k(e(Kv)4yN^Tp8kk}uDVzAy2C;6w}j@*SgY-=OMXC?TF&I~IKRJ)#4n$MT99CIKLk_@%uKcqV3*8rMJnjVg+TN|~2n>B$t#J}w9jjowt2FV~1k8D)7DXuEXC*YPStmZ3rb5E?|83$qv1#si8lv&U^L=oc0z$2_f{pvwHh-5Q;&>bVdFNpRpJUzXp*~v9q<)KqR<1Tj)Xt&xl<{4HpXHxGcgm@iKv6yTRQ%wPnqkukMuA~mMCNZxqWI~u*6cEk5slZP=6ltBH>xN$PyWD2Jmj=!paDuO;F|aEAZODKtDT{qR^dZ|nAYg5Kg9QX~E<tvDQkX~O?>4A8-bH)Vn75e3y~KqY!JH_z8e5DT2QaqnPJfDnM|(Ec%Qs!}82(YMzOd+zjzw2_Vv?B@ksP}<2Ig35;f!HCLM)}1x7^!y0qebi(i#)g#MH>8snQ;us^V|xEBi_*Syr-L)%}eh^}<U>j_K`puODDG+ebb+prjt_RISKtbcArUwSWMvc-$<S$UlJLv5deBP$j*#x#Mj?GO#V?AaPxON1cNPP3YdkI>{>Okriv{I)H0YSvM$FkT@E55_F6M_plSBaP`~D9a|?ko)ooG5@Uv_b`&daQUq@)&azFbhHw?KFQplFo8&?Drz&t&j0_(<z;RAMJr4xZqwZ%`<tl<IG%S^Hs`CWb*GfRt3FXDEex7MD$Zbqb(BGniXzn(sa8oyg$b+e|Q`ixD<t~YEW*oN6*OS^UKjcK>IFkL{QY2@H%$^f+LLn@O{Sb<Gh?QS#{v!S92b(=@pQMP?fNVKX6I@&aWZ-DIUH3cU=K==Mmbr`D8@6MM9(2J~8S=1{&|IF<GjdocTX7h2{*xTnj8P%Vx=W0+Q)HgjJV$l3mMuwP&F?|17w4nF#hS6SZ%1VVf*Q*mNXi-uU>*O(-QgD(whQx9>F%uiD_lqtJyo4AZt{{jgk-w26ckx3B3uRD$@uPt7K5D0MhGh2s7y)?kz?c-0F9_SO(toLL(k+Ueehs2&E$^0u&V+Pk{1jaKnWs^Pgtn;EQ{=wp+fJpsL&WQO!b+Uks1;_{y=!QghlfHN5NWv!G(DznUJU|rZW!GUwoJmT;J0%@q9Y3rA&6`6R~*POn<I+I!~amCK+g4bs>Aqwx%l$L8Wh^8=)5I|4)+lNZI6ZES6V_4zp$!z!EYd-VNHpNWC-KvKB;--|M0^qH<!@98}aYh*{zyq|4UO@Zm%|hy?fS{@8=Ket!^6Ym=J5ahsm_q%TjCwO~RFgyx$H9nZ=1B7~{-y}<&j@RXziX*#X%0*|=m=E;4S=a>ZJ!Nh-(>=Pm>h`8|H3dv}mo^L&KG!9qJc^A}^^g^42iTdYIO90v;*63QM6_ka}fDpfV5oiasVIhwkpKeX$n)HnlM1iIuc_az%Gv~RqK!UUf?Mlx0nPg8n=1?FIVH=OLfDorzY(Qi{6U%X1GP7VH@0B4)bxWX*j~#$Vn;dIc%ov6jAKJK`T}NW!nEDNc;AMwKEk(29bI!H>s$~~>gKl0aP_0;ZhdBHvVuU{w+nOVEEN-!)66_&9TA?f^Y3LsgAeKQ^iItcZwdN4Jg&;JGaIPe<Gz<kE55^{h0?An$RXer~qo8^`JAxpMLmHoJ)YX2u)ZlD+N;6Ohh{s7#>RZ7^7*HReWO|s@#Sz@nIeV3#ZviY_B2^h4#I5);)vEPR1)n#@JC(&(XzwDcDx(s^!V0&B9)57ts)ny+y@GsAb1!Jg6#VN=MdlaI{5H1`Cv06Xk{JIs9_npgySrnf4TS+sN}5$Ry-??fQUs=DH+nU@lv>yrk3K<TO--v#?W=ES(;tOkXz>pM6?FZ{BXPE}dMCnYq4HZJo<{+eg%?x6tl|a1hiuac`KTx=n#oGvzYI13Uo6DX@|uHPVf$CB3Z>)^X996y(_$21^#P}nAeEFH!P3WW>+#NEz_t{Vwg&1!7kZ`Am+ZLQeC6lGep#jB+sU%G+zE)e$^W}kmvq1FX%Ax_2i6PlF#*%Ys2XC0*QIg)<U?#KjO;Ax1xeP%htnjIu~^HTw3r_>y>(D*k)aioqqOl?OqkfQfOSDTl!udRM0DsrsbI9j65vqCbD&w85E8IxmO`tM>4F-5CTK?Bnk{&G>r#hPWC3X{YX5`q?mU`{?ryzleN{>2Gt;j}SeY|@OHLq9vqDlOw?1YL#a+?A>O)8cTT+a-4Ops4%ixCVqlhb7+22~wI_0!QV!g{G<LZZDiW)DxAf@h0<tSF|8D9ZR4uzjF(7}Fb7_qZlytS`fYJ2V{W$+Cnx!8jg(?FIA9|=B>ZVQvf$u1y-sAS)F2m!@*II!EghhEWG9vH#at;7=Y=o64?kwcsV<Fp70Y|*Z|t0`PzMP?C4oJsi*;aY+cA((837Ie@*Vx@xFRR{0SK1={w2nx)i@IT`w6WP=oaegaR$NC*wuat{GZKq@b{EWor;O7Cj!cUC?YWaws@i0$}&Ck@<ly{;l5{-PHnq!m(r~Oqgt`tDw6#Y=|BP!8c5Kx%=uxmp232$q{QbJ+U+iMOM)@%xTb+A<e-P|{!XsR6u`k#pD7J3<AV3@OdC(iQDHnfk^^CNDGQV!UO|5MCK4mvOGYV#?cFZ5Z3VkCvh4H^>avQv@4L&)o)Br9#w3Z?GaV7R`Yk)O=4lPIuPHD-l9etZoXH;nkY2h53q1kb+qRwu7tXg%%LuHkZxE;Nl$4qHsv$WZpI)u=;*QnQ3eM~6Q3dM=@24`+S8S*1iLq((yh)n%Daf0;ti3<yQMuyDIecl&t1fkD|A<Uc5n%`5Lb=#1KgUPXBBtcBEEufaMI6UkPJzlCFxiB?`zCVsPNcFevhZPoy>u0LClT)9AeGnk*&!XsVs6I6@=Sn<pY(mVD3O?9uoCZ~#hq<(IWh#ui<YMbfeX2fT*q@s@*+VL234$dhK2NR$L814E#(`ynZrx+TmZ{36n3Z0GUWM{R$PORSt-p$aMQ3P@En5rxK#yFD>;TtCl*E>P^(RfiaFmEyfbwwpd_$4P^BrKF8O+K^#%Hz6=(EP^meL%5pe}wGmOr@MVaFbH#&`rD;#}rvJ5HTrg5Gd4BFVAd-v=|Vpl~%pXwsjYG(xqOVLA^E~l7C5=NJve&$4>SScW64ZsaK#0rK-MBL*Wml65dNn%4cf8bG@k$E$#^UaSqKq(y0-Y;565ut%)aPj)-!q<Mh;7mQOax#b!24AkIEGy+w8$V_H9lAmRcLRv91@Mr^_NoJGEilA30t8QOM6k%dEQ1jkxvH{>NW8iDA**xsOb>D_jGahBJ6f6vqCam*E=J|8dm1<nO52L{*$<bQ=@bM?dvpILsP=maoi2b*n~dW%jo6cKd?BvOWFFz*z`T#D$pVLSNu4VhG>2tCI|Or5ubBD%eH^FU`FMG`uQe9V*-wm#$qT>EVyZTwmOpU(ws{_B#Pp<G!Pc4}#(e@Ie?mHm0OTvx7TTQ~o-6X5W&zx_hjTg>plreJ_VcSBgNef8vq&}LezHb1z%xe63&`gv^LRmAp+9ajaam?e!3fHhCP>qO`>Y%GEahq#N#+eUB<gfbh;%$}ao30ShK)ST264HRRXIqU0Dg8mY6Hpnba4f%)k;0PR)woD&dT;w8#PClh43Ew!Sb4-n${C6tzm-4Z{aHyC<wJ`kfo~wzMD}CD3CJ=GRCb|5AIjK7)tju!dMG~Ib!G-Ne2tM4p{sCS%?T;kMdA|zk_k!j>->oE9KoZcpE%$M9TO>dvZQ(Gjc>Sopf3%#W3dmC643Zi|$Yja2fjc)~tz&GMH(1eFzg_fgWpGmwkISfl)#w7$S1%}Mo%aIX`)7j#xef<>Kq~CQV}qBxF@pwdbYHpq6{uBpC`kJoMqNUJ5n_99r-SoC1Xc99eX%tE!@d8oINif7hf|%H{JEo*HT@U*?q2*<lH6WWo7LNs7q5acpatr>5t{-AE{6X!L+qMIsCED8=krj00MB_7ve>$HF|uViAwY%cSF27^Fm!cLeRbD%rY!V}FA;i^6U&IJ#pa$jp)6AN2*v%EE*I4JmfJsDx)GkZp*dWvPK0?Rok?;>G^jfVx%fXLilJAG-9@W<tS^I9q2xy$NTwp1Zoh)v(V0Ot;DPpa^xLYyhXu`H(PmAXs=DIr$E6sT9#T-$2rvbDpkRME*>Blwff^ldNNNkA!N&!@9m(e|DkdA?-J0YBmJg2SS_Mbf{v`U_e;XKAMt$0$^*TQpQZCEo2|>=3=<bAg)V1){4_uuz>e1<r<C>Ok!ji!`ZI+R0_ohfPGxrg7aoa_{MrwgUTuO<;fQ!dtu(DEM4$9zpH-KrDlRZ2uOC=1T@?WI!PM7W$Jf8J%DVb>NhVpgZ?z{?rLFHcvb~<(8TnnjA`JMEQ<;w=cFTxA>ue>D@S9vel#WeO+?-S>rARPUO_#f~>Z~5sFj(sNY0Rw=O;dS7&t^mt}|3?||NGn1)FGDFgCMY@{<G>)X_|(2i9Drn3LjtVUS5U;~un)(U9L)~PxWg61R)<mSdVPedPGn_F9^xS?A_8Z#_la5hqo+j&yS8XrG>7e1F_Kktj0wlMnSZDsrTSM9HJCYG#!WMph$BYdnqFGtjfEh^`(EdXBcMZT3nF)8fRh?|qGaoTlXaca3e_t^wbQul_y}XM>2T2?lSJ{I7lT7Y+vuF9evr2;?4#I_m850Zr<70rK($=_1&Gv1%bIDSU7S~<_^U>mjstc*=BLlDBp0#eg0msRGM$x&+`2&wYB(&=<I)GLWp%fU%x|<Ggy`G(j27@El;F~>sbCM40j?^)c9Jb^aI+x)wN5@fnH?d!&hrCy3imVJ(!N2&^?L`6=3!=Bj`{sVv|b7;Ix)=;Z5Y)h?!l&@B5p$Hf;`f}C@yERHB@5Vkn0kKWKfY4f+{5l&e7dv%MU^DbdIN5bG^X>+VCVT`4xbIRHcz?U}Yg~Lpnw7^*F9S;F|-Qu;&m@a|RjZXY~*9W?g%KJb#2>Z%_<`y8HV<{ag8b*o@@SR;Ic6KWxYXw01yTzz(`_31?9F37HYvDu1HVI9&LcOQS#_BoQP&L7c;zTPVAA(WBG+QrN05pd$eih2<>X-GfSPl1<Gpy+up&#VD3yEBwlBM@kzPg`>pTPL$Ul>Y(RBu7J`MA!7?uGLb}Ep-Z>>lBqGkCAB<Y8wTo|3j8)qeP>t%GjuFs2f9!>(zaiDt*JI*E};=8-A;{Tyi}|;WNVkyJa|80hUVq?uZVcdMA##U>K6}(+eUUx#g?-&c#;8^aA1iQ3-EPOy6|N8q0?{D4qwPjvz(ZTpR$wRM4vm_&e79D<ddzA&vpOUPDWOw6dlT2IHJb(X2wv+%}V*M&M~AYo)a5$q;8nwTYh8`0QhIfzJFQ!9Y5Hl!=lmuWn%kG0BCYS1ppV)`s;=eqWba9M6Ql-$9bGT_X6%hHQ}TKcRmLz1E<Q%gy<GVccK9F5bP_fKZP(inMED+u2_j^L>*q!=}$@JB~&EXjWfCxt>I%BIs`a^hR2S7;0{hSG<Q9x%Oy@dT*m>dp=)eq8~IY~?;OfYX`NMio#JJ>PvYdmy=tr!q^j^4MEa#=$4}jogZfCLg#*N$yIm!sk2BXeYb*r@wn@d99Ra_T6$J9b(1VT6(>Kg|YgOF0_5z)Q8mS3-66Gw`5=M%EGf^B!M<?fZi4NKgs7g$j5WDygH9vxXh?|sg3SMkc(0qp2){o$W4T$oB>u<Ia1VmI0s!52D5l$maMVm9^_VQ-`R9#8UFZ{`#K{Z1`Q=_j?BuHW#4czJ=kAWM*m|Qd#UzcJ!zDKr7@I9a~mUJvk6)4X8hJQfCJ%0TS%O~DBSVg$ekoK!^5PquCa67w1xC7CvY2>+0QtpLdJ&JoTp_jnmL<A4;tK*>CqRhHDCpe|qyxKHkmcp%JG_Vd}7-@(^R6i<}l2k7nz0$!U6IR{V=HJuMU78NGJT!f$e$=fh9!x~s`Fza(w#+=Zchud5cf_}2T!Ff|Y#!$~5i=V4iF<9g<Sj&T<7Fbup!bDC&I(5tT|}$H4?~DiHVlsFRoXak;qGBv<nEKK8<M^J^c~5N0?!D9{Ytzn^^vqdDYi)1exwt^9(ojVs;ZYHV`S#w7m_hPES*S{Db>)48MU6I9qbUHRuUW@9dle9hm8vc?nH{$Rv^p`CjtpS<^dN+p=^W%)!hOoH7tIaNb1NOObW9S!tdb@0>U*wR?gkDC@P~s%(IhXmAa8aY<<8^p*E<5@Ey%9hwCys4H|_c7+W+Fh=K$@cCSfK?LGId1D8=+3{8<{P<Nar&u;03okH&*_Nq#~hN;_rd)wR;opo#wQ~-QwSmFBg4!b55cMQ0*5f-<eQ79`&xuI_sz*fnaW<hM<HGmjQ;5hYABCd0iL*2oMk=31moOsv^If1T2g4?pwB4#krr#RiECK&=i#p8h%s))Nky`SCs*cLc=urQ;ZcGPcPOXV?NRtSW{4n~CrMQI?|U`8=j(d%N>sRa6+n!w%_bzd+Ad!4c3gyTjsv7pldChir3U#R5;zN|i|Y&`Zsel3NSVI&K|DaXDshlRdSFAVgs`(LM#l>!ZvAW%whwAw$EzxVT9)&Pa}jsAa)sa4S{s#PclOgJox(dVE#dEs$6I)EKEynm&=Q#}D-@NGg}!#ucI-j+;7CXS>Hf#>Rb$Krqs2h1}M*}&gp3sNCn6)uGjFe*Q3M3r6Gl69(nh6%4HBiFKT=7&B_#mAic(N6I_&n(CQs~A>hFY=dw-eKVa@$}QZO)D4%0`I;MVkd=Z7vb`1_qj>G>_7sztr5gC@S+Q5m(?>Ef;rdvkUC2kh>i!ad!E<@I^50|$3&l>uQwk!lqB|DbD=up)kZc<1-IKR#c!kiW0IR-Go)OPE1Gco1{I&cG}bM8WVCFS*J?#?@6K_3z7o$YlB^+!2T&^T(0Ng7vu?{ag`rW>DOwP(%N=Pcdw*R%ee>P$%v+ur2tXIRhk(s&elU9O>$}VmbJ(=X|KayKn1x<2fWMcg7SwOE>9?Y<VJZMVm4lBTTiDP83f;z3=!EP^bdpy>1Y_pZ(VmKQU~n6zqT83pMg*xDJm~M^Krm+8|6q}x5QtcMErChYfZ&-r;?girSWitguij6Vt%I()0uJj0C&Dzq+JuM@`89{&$X*;EiYX~GPKLN0(5!rwum%VqgotfFLCdMZ&}Bn{v?I=6_2e(C+aQ$3Va$Ur0@uQ1CQ_kPwpMh-^re-b-ZWBrc9T`Ib9ZmQDp^=_rbdNPfww4Av7e$EPN1jUiz=ZY*p;7>*3!vHXXI>nkh-iG9ySa5dy2^@)=i5}zq2c81JXy3q-$eI{1NZ(KQ>7}<0j|lTdQCS==wOGpk(_mC7G(l?`HhK5Os8bHud<h;=!>uq9JU9e(e^}Y$ccd;?5$*@W%}aEHU(Sct}C4)@zVdTD2U9W=5xN#_aF()QNLGw#DZ0D1Ct}@0{|UJ0zWBkaw;~wqg$8a$=L|c~pV>la>vUF+2k;?N2HOG-M(b1BrKwOkw_r_xs_c5=6Lz-HsxEt}8CWS=p=l0#6-cj1q!1^#bZI!is~87_Yk2G1b&-_UyYPQ2hZxMXi%waY6|*1r2nqaBENle#m3SaFvUBv0nqwRiOj@tNl5C9)ziVaYHtlEV$vd{XE)VfxOSn2g70fYiem3%CT|cQi3dJ?u7Nk+ffz$RZM@bnUGUnBX@T1F;lN+QALv!dWA8N{l&b$iuC6`1eiNF&}zZYvP~C!v7N9OP*Hi6DLS7@tuV*Bh1E3UF%h#v3kOxAx5O7dd@AqyEbN}bu{c}sBXVY&y&+Sl>02xSU7@m*VHuE{<U;!$<+|P6-%88%oHDn01~Nj*dLSCqLgoR|US<#RF{INB?Tj*FtP8de0-D*MmO8`#sFv&ULzs^l>z-<GU@g24{H44(hl|o-UX6~=QZfltS_s|V^nIAtrrdL$N2)(ZH#bXd7~vS-V$|K7Am8EJ;z-E{u}W|FBls&`@%MRai?LSORAMJrS*UZTF9HRiSk3;FmrG@-@pvIKI}crcZs(y{%XAO?g_ICyg}mcn0RrjM*1ur(yVmggyQ>85FPCSLjLp6e{jLuE*iO}BC2L>0rz?js?Sy7SeuFMMcnI`YWEh=%{x>h(Z}+PoB_H`z&}dIE5petshg)=<W}jAM4|)u=k>uo&CS!4*AjNc%_MN{1$PGqe+-(AJu=*vYm|x^;;4l>8&8x%JZsL+nYxi#}=_e8Y#EJi44rkm4g?I*|9|;LaGbn|rU>@wM@(E&HFDKD^@t|t{=ex)pH<MO_1@fn9rbJ@vUc-o^`?sK}84v9e37HYFr4po}NpUBb26z~r)0CSQRy)seJtas@ZxFR9TxbK>o`(6(1RMjvOFVAR)bAgvs|u-N!S&0N+<2@LlhEOyd9UdAkX3g(&&e!w%I5^5xpJ{OiIinp%lg)`D30!s5=!^myIfoE`90d7J(+f!638Ti+0ocU_91@TlrL1MOMt=-@C@79>8JH~K@<KI$84`oI3;@leo;g)Bj0kEp~6Yfq;A?gyr+POtXn(07Z<@e|53t1h;Q&yC;tp0PWH~y-YIZ3A<QA%a;+*=E0_+OB;+8C|C*#FLwJ_H!bbrBCX7SiF~)fl`Qg~I2a6ASLLAR$5*IPD&-K7vYC9L)k?vxEWPq?5%=lX2HKjlqxk?Ran6*$&c*k_uheFm;U?1U-$Jf!bPp`KDdI%be3^P2#HvTpMx5F=J<pq+8K7Oaj643ckVr^F#Yr&2Gz|aAe`t2_5IWGkW5M9Y0?)%}6(XQq%4#D$Au?&V%8S=s!xArvN`Wh&>@mtp>1@eFnxM&;ZevK~2ILsnbt8mh&mE=r@$6hvVCC1(L<*!6k7^SczCAlnE(yewP1$hoS!Y=g=3s7=<#gbH7^^2G-(Y$MDrLL@LtSVyC@)P|cxOT!+hZl1vO{n2cEaQ7w_Z@X7(Y(0DS+O@S`=&jtf0Q-#R6hpHs+J$`4$ycr@Q9{TsV~S-{kAiI(u)m0`gC^hvirk&&1isXvDjetC#gYzd);m50C(aun46?XRlu|3PSM+N8XvQQ2Hrj(c>evy|JdQ=R{(;(akK-crB}Jx!guOnf1=bX?7<e`Xg_MlGAhaA)-E($#%@pj1u^$T&H}|J>m~&~z7RhY&1Nps=kwXgv>Oi?pd3A~WCNJwZIZ+0a^O?L^mGz_PZRwjpuA7Z6}9%KlC#bJ{5xle4<tnqr*j;o)aTx;yamWMmv3ga!fF;5a|(x+9KP_KByMwOX4dP&D$?;h_xW3qRT+n7w`!C{aMN}j)tMLEZw%g2g?X&A1+~5qVJGtozKNFIJ)oIsD=@82GiKRZ!{58zenw&1%pzUO4J$f-egrP3Xp##%Zb<kC(6KG?Z$m?TjQO@&s%XWi=E!xKr89>w*FhGz!AIkSl9s7~6_i>jbacoBoB5T4itLG4XvZ-rX^a*^V4gQ#W|kczM({>fk*yNQD+&K5MWzY?q7U*LE**EMIM2ZNsYAFJqcd!EHYL-8#$q&<#Nf3cH#)U+#Vi^_nF!i88Oi@oq$(16tTM$mv)KTE?VKh)<~p3@XAy^jE-84|<s<cnJXgl}62CoP<WC}>?DaGL22FSRbG;FW8?L4im?$!(mX>I~7<9Ie=Ho-|&<M{kY=D&x-QZ)w+qdruzXoi0HD1<MC`J(@Y)ODftu!P+Yc>R)5!!`hA$8Q9G{89bvr^=f7E>Ui3c>&ql)H_f5f?G=O{K-0=j68A-z8$pf`-ukZ#9uQ*=3a>QgX=4?<V_+LMuQR3@8ws*6uRzI4y1?`}4T-CSKugT_i9}f4hVSZWm<{Z<&lubUbj}I$?!oa6SHro<uBS7=K<>CWwT43C6dzebzXmD2yNGTU;tU7bd%MnUe9UYplr!j9|0$Oicl$h|1=oP-?C^-txrk^KZA=%ex)5XtIZ2+7wOu#=A<inU<FwoXyq?aYs6*d$Eo;47vy7OG2342NALqGr9?p-^~3#he<T7h|9sTt~|d^T~UoiTce@DvrL}nBio%4puAhH{l|uECX5j>B=PI~8iW^KLQiV}mUr#5=Pb}-Uz$L0e!H|G(FY++eZGr|^E9uQADmF?HJ;x{Z<*S#S(b4zB(!50cgz-pQj6HeZE%t&<E<h@ndR`I&||t~B;%M2y@IFFkGN!#+<TLehi=T6u8k}*ls_<Ya>Jp03G^@(^3~1s03;W+>{A9KYN|XtcAzXGrBvNqB>7$vf^>c{470QQy0&gJoVqG%5T682Jqb&K3+&ELp9$T=!4v@%81788!mPW7#&U8*5f>)}9|g8Shw?CSN!?oL=cw*lRHR3oW;~kwY=hDw*Z>%jryKna7fYv*iO>p6VLZF^Dz6|e$k6JveOh)@hhc^DpX`G>`;<qO(CQBs2;nA0#;^7P`I+ETUbnCzb}%5i=4;$aptp*Ss^~D>eLe9zYE4j+INJYMCCnY?g&)a}tLyJsnD9b+%dJ)DhW-xef0rwIB|e-^BUy3I0-5-hK`R{4?_;-PFn#F;%Hj3++w<VrOZc}qc^8KP2#R2Nak3i`W+QNw+d{4p-+?}WU1z$LPR65_ho|nOoVhilWQ=pmuQ-(hV=NU1#q^A4ceQG{ul@aN88B5cRWSnvn`yTe#In2weu{FuDK)Way+^<#BvV;swDfm#?QWe6Vx_BlF;2n*J!u&lfi>IP^PvdzIF`~Ya{#E>k6nPqsmBq8rXqQ)BxonB_%J1(g4u?x@g958EaYXDS;(9M2&OSt+r(QyHl=D!2VMk&Q^7M-u?QVfsx`we_!hUOTZ3l7jx5|ogIzZ8*6bOa4+JlW_&*Jz3AtwRT$eP<GPCd^c&RG?!1Z-Q3$(Ef*iNj4&gL#4T?myU>U`OVjiweWk;*Z7*lgubXhCUFO8Hv~c+?M}NdE_%_ptOBA<E-fJ3f;(bpMVx&#(@2ewq*T@9VqG#ZChIJ5%)y%@DG|QRwE2AKY^56pUK{E$|}c{XE{rINu~2R(?opQQ#jZBJwdf2ktq|_vz?3ypqIN9!q2la&_M1BSr1Ngc5&;g8FCsE!mTcF~%P4Uj3S5o_WtFXsP!2bBWJ^t2i~@l-)3>?Q&B=2+gVnOuA;tfF_(AX8j;sL{sPjP&gvI)nyYgp*YaAU%HLPI#H|N6vktn&I9Tj5qY1bUdalRY^e-Nw0C2ZUpUs;OxI3%97GXq6H&Tm<R<|22KIP^C>0oByiN*{5?NR<Zawp#bm(XWaY<=4D}BhqFIKjs4y%^rC7ZKcn750IHcZb5&z=T7JIIdkvfNDKh*K&$-^=IxpxPgBup9(bre=fja~+Aar77foEQYr&deR6J|7Ev*Zg7ad;6lmFp-z(nZmXP!@&uhNc5yZNA7niPT4Br5X|89WKm15h@v89WTXLuVA`RFzeL*&1N<JrX26Q&BSJ1unnAL2l!`Ysc!j`VMNhvso?8Vs-8aP3O<NOq5%>+0<shTIz(-(1G+=Np}jFjTmMwxFi6qcQ#<tY}^=6E_$y=qwoO|W+h;YpjxipEI!=l6qZIBo1zCi7aAr`)WqS}p0&DTEkX{{*lgHyF%TL+=^D2a=`sDMntB(hdMmrV&ATW|1i<H~8lqwe7{}nnnszvqcZKyk^DP%^IgI$~vN#%WpUwZ6%=p0|7vfl-=B(SJGjnc$a!33=G=rk3WU3#Ff->s*_x)?Y<k{1Qd)AqMEtUP4<6?p7w7#vn)RMdlV}qo7qD+@|JR8)Yfb!svzx>wikB3-T~WA7d}!nfolBoE3IK%;+y-nUu4SvaR-W%PQMLkeg&^q`;DIaY1H;#Y>6@$Gm{Dd;q_iYJTWH|Kc>xL7x-D2!?)Krg~QK{sihCg<nV=@<ha2SW0m}4vpI%AU|pMTcg%6-8YUmq5ESLKA>bvs;1Vas)f4U+FDb7pz@m6aM!0d2ug0W)pPiKyh4B_z%enI_d!eA$>F<=noBqs|E(vCu&!lLs>K@{opK=}MLU6bMA7`lVrCx9qejpM2e<QlC7@QEL1nz7?Q5%uWifvZ;D9e01cL|3Wi`tOf<M#Z&Yl~9xo3~y*k>Ng-e4m+S0fiS#?;z<?qyGy8Gf<#s?PlcMd~V8pfe`}tATCNH8z<sg9K%qU$|SU)92sTm<@hrMPHP5qOZpwTUxCBmi4FjvYtbtUG0VTc?j3!~%Q;f9p)sQ&7{#4wvgTAI*57D}BndRaOj9h0;5EGlZ<G)o45Ff{JhWMBX+>&23>aaJ7LCCye8PF+8>n#Mn|$i}RveU{4%n?EjSV#0XAeM8^pZmUmNZj4k(~FXb+1XTB&4O9rHHDFRq6l>p^g8BU$mU%kFYAs+bpXTguOXImiSkisF&#b`PicZFch#Xo^u!qWAn^&4BWE5JYyBlX-v1=>MyF0`!%7eZ`u3jlyePMh}w6hEoUFp#{2RS15!)hdQ5Mhi59XDqZlSRo<B>ff<VxwkVy~LM#(syqO7LMwQ+33b~S+=lwIIEn<a01)}>pT{%t=_GwJB0J_#Kj8WJ3@snS;d2R2W8y~tqkx1K`6r^^zJLcY<B0?n$H;Lkp1ZXeaj$c+vFZM1WAou1THoZ9akq7E?3^^j^+`efUUP)#YOaxW-J=#|c_4D8=yIK@j8@}wZ*$bnn0;#o<fpV=Ot&IM?dB>R-8={asd2uy24DCZ?r%rDFixY?<kmy@fl=Z`!2Ak^9Vjx>CgqV!2K-riHk!Kkwo3U=y1Vf?nC1tJk7rTta8%npt!B&Q*+>^y>o)a<$r3=tR!EkO1z2cP`=XdXQ7X8Iz*Q0N{NW{j2c;lcwzC~iAMsAd{eBGZHI*V6}u_R&^x00&S;Wd<<357w5LxH3d939t1xTWc4*<rnx5qg%8JNXw@ZkFGDGLI9ZtJyGf&j1_B86{}R^0_P?}+l{^HGIhZvdYttQMrQVjSSzdO2uFP`a40464v3gZOs~Dvm>Wxk{D8Oci$@5NUN_?yo6d=WkSz~Lr~o#HA(s_>|7rYPw1MFSJ;xJ*Md9Yqqry`qx8_82lm?_E5h(o&p(V74%6E!%INwS%de>I(x6J^&a|pxD#BG@l!-5)9XQ!={iib>_nP!m+>s`tl5<<22mFq!B#Q=iU4tsQ05BZM8zH(9wWyADJA=aN0W~4Lb^Cv;h+e8DJnpU%E<RHcH<^+ClFx2eSKJFUV!!!Em$ma!n7SY0EKp8A4V<dEzUZT~3AZTC(XikXn4%Tyou_j9lI-o{<CWnMvp8>hm|4>Q?NDXp1j1SMOg+UXsI-$%8{?ZnY`4S6c0@NeE(ozcn-A+tFx5cC{zgN##wp4Z^=3q;4Dp-tm|IXeS$<XEiu5UPyFkClKfJoIYuQdmr)5vWF#S$GDwH%tB;st}bd&g0Bg%hx+M+lUf`?UziT!6i*o-6_I7mkv^KEDH1mghR)a!q`$TdSYXBpe9Lxb{LN(49Y_VA?y`;edO4{*z^!5)`sJe0<3!0V<CQ%a|=VI@LpUKV|SZtdfd2W-Q(eXZ}~6IwJf)w0Cq4ysIEa9fml?vh39W^R@`PA8`VoR?|Yel?b!wL0A5+;R*Tr{YC5z_z`(XKc>XOP+z|$CUcakhA?L87bh6``wu@6h#z0Fag-Ja0TJ@C-0*PkWUhrq&l}ec=C-)O)~qv>>l9?Ja(lW2+v@^asRm^!)|SD=tDQvX$d=wiaL_xVPdowlYb(D%wiSPkEeV=<w=gZx9{<eh5tCPmwOG<wR|kJr4`|#4OmX`|-fiUu{Py12R|OrAwm7<+9jI?TWF2u(N8Bh#FtQV5Xkzf4tf33G!a8z|CB~L0fM5hP!mor57TDvnBId~nRp*KTQ9c#_1u7b2_+sj#ycPf!!%SQNUkRa#tO%o4D}X(Jz|6@asJM!P<aJR|^B4o0__FPpSgOE_Lnw~7QwejJ1OpK=B+#+sw=);5rr@CqGzds7-r@f{s+JocmQsRQ7Bu)#ADUf6+@yfoCmN+6Fx_jMZ_V@c=3*L6SRoLZg=ohxDv%0YBel(rxXBq*XMI&PK+ZGEh&hnVF&oeusN)mAsWstyWMf>6`#qkPqNdjc*@!2)&&rWulK@>|xVnRwb-^ZXZJ`0TE12rjT>1#~j~eAl*g2|RteoXQ%<|kQG+2Ib4Zvaw01{oA3zBj|$SieY5I$<ea178X5f<>=b?`0F{$>ZQFEMNij>okx-7||54N!GJ(`($;?98S`*9_=d#o--x!*A;?vAbLL2IfOXzGlr6kB;qg9eG8W550tTGm^QQ!Ex-PY&B}$4(@_^6@aA!>J3oAw-m`adWvC7iI8*4FMSQPz4kJeeaVsaKo6u|=pB&X0|0=Uu6-Y;kP*q$Rf`cix6y)FQ>=e!#d{Xi^8L4E|5XG~2d9$=s56-eo2h18kKkE_N0B+4)`7y_b=n=R9}_#&8-#~Sc>>j4YohQeVRP8G%Z<Km-}OzOpA)Q;hXr_V$(p7?mCw)oNjpTY9n7yJ9n2-Jai1ADagYxjZtAu>xP{Hd-J7cfYxb&3VEPk@cAelP^lF|AXyOEMVY*F~tg6j!H8@}aCF+P3gN3suSsjl3*uewAFmFGN%1v7Qha12RK>^`z-6rxYb6)9%JJ@2yo;?<_mBZA?YOT9U^yWwGVL75u?0sj&ER-Hro8<Gtcc1nZFUQclB7H?cIp>9<7C$Aw;qeY^vUKtCaXT-QMCClK)*Ub<M%wsWt9*R^32qV5pj_|$C51g{|6Y2MyU*z|?HEN!SGJ6#pBRJWJYU2oK<lPl6{r3KR5lbs_{u#oAGt<+ON|+%#~P@EZ&&8;sO%i7@bm!SK3f+5ke?T1(E-}qN@kV@vx8-bY5K}%5g|HlmMLd$>)rEdcWtJv;dpJ6abh^+DNJk%x0a0($fhQ96kneVd_5iBmCi~>%_@UcZ^?o-5i-2WxSZkG4!Dm33%KiA4TE{5!h7xA#p@>u_aze(<cVYtQ!aPlxo+ZZ)2xn;e{$j^5^YvGriQ@vN-4WrqbvmP2*#fXvfOF$^3Ou?D;2W<w1kq?LlKK91DB9H1i^<4Jp@}P@nuVYZ5jAj83~jQbUUiD76y5LVJG{d-jmMqa1yMP_U>kW)&|ao3Ea;zkN3^HG-}A1T5PJ0z&6I{8=i^|!pkSNz_-a?j9MB8jv^V$d@%HRQfF!?OO|_3oYiuBodvmr#GcEf58W<yMP}sK8;?&3VhS;83h+oi6@Tfx#xG%K6WC=MhT7gFat5vUrmSQF=j11Vehhu=HaL<<QjCvvrO_llK%Q{j6z{cQj^H@hbK;pgBY7^ot6hm2zh*jXK2sS`ze%remuX{K3Co9aqb=+5ppS70;0pzT&b8@7`aMd`&)}+&mfI)d%ev6px<R*@xs-*D7Q755Vx~*bG-l{spb@Kww96Ocmca$56}b`WzXPaF_G()w&iSM7Zu=7%r-CO@mxOWlE^9kak2`t6i$&hxye<kFFQ9JpqmVy5k&l=;4mwlyr>fwi*N-KrJ6V^)RBE+@Tv!L_r(NKKHSD-^6&N?8kdOj{eq|~WfBkeA(3DxQyZ&^RrvutyauxAWE)OspfgnOI(kI~L!k~B$<icCJa^?Otc17Y6gU-P)_j3kt>LD%(>V{f*6sEfYWwr@~V#asW3pZlZOFTi=jsLM8i`LWv@v*Cm7HTfl@RYi66snYM;ih?w#T1#N4%k;B^;el@fm+rndKto;)71WV8B%86INpHQ`z?Tt)CnVp#pEJvo&p5Tz$&bIzzKVAm|aq{;Q0HIV_Ib<qG`&#wnz6?J9_#P5DQrAI80l?(`t<5YGik+l*;!i+u}-h)t0M3qj*wTMbkq5PK}fIj?T;t)J_amapfq?n%H2p0lhOMW9+H-Q;>v}ewcmV*So~qx%v9OMR8<H2u{G}#ie-oLD7+(0_||H#UZ5Pr2EzQ-r-R)e)@PKge~5XZ18KrBwIMvYPFORq)Qlt(F3!HU&1PO720$v0}(B_oEjY!p^SZ^ZW~P6?parThaL3cBKrKZD9~3$U~~(@dXU;96=QknH39pI==brPO+LW&Fa(gQ2BsyVK02;eAup>`2~I3?1HBm_O)AU<)((rm(8gI3=MHSq+&t@VWIk{09Sp$IU;UM{yco1t_iaGC&!)?JrYqu4L~~)ctBpar8syrkoT>&absKbsi3vvLnBp?Ij)w42wpmzIHT0NOW5kJ<vH~Lmh`wmn2|H~t2cx+O6A^2ii=D%uDZ-nWcy#XwVi9%wbEtl^Ief+5TOL|q7+{k=nRZz`y3CTX7|oA7=*X~EcTyigayl9P;B-1y+d3CrehKh>0s&>-pZS@zO-$9?9NB!qh;PQFU7*8RFypXMyTQiITro%h)#964kPM^6yu7wKV0-d3#g0KNN7%tZ(*)TXTYCo=S5P3?bN6tceYrEMKh*s*08#;eOM7qW(p%wV%?SvLp12v&nE!Itb-{b1hg%&pq#M^G5~$(Y@jxj$x#9FeOIp$Mh7UZ=3F(mYkv^L(bxg|MgkQWT@pncFP<h1L<j=HrTh#iM2tdxj6S5Zr@D_e#%7kA#lP}NPMaa6me{<xuL>797VzWNyKyaK+5kxb}6ZY><sYh{&-s;B*Nkx$|wDw_6@{?YS16V|0X2BQMZ>5(ML&3U%26?L58RNLd8N{F)5IHRrJXge?$`8LdCJ1=A91%RYPl$0aZXV;SeLbj5r;#*Os^NG7Ri6qSQ)&GM;<Wjb0ST%iUW5#BaE{rQq?#nj=qe6S(f066ZMRo-R-=aZ*-Z^BGS*)uME?Q29Rh<qgd;*#!Ae#_tvEerT~8))JsKr&{`kte4Y{Jp6Z#vSF{QE@YguUmR!uV0gzzo?7;^>cj7~tbr6_S*=f^3~(`!jXtE!|W#5ZGJ?RI-=9&?)Du{Bgl0NF+Bbv>h^yh7V{3yAnkRUwwp&MD;Q>Pw-CKG+r`TmdDnYgq2}Y$Pia{`)pwd!K|s5)_8&Af=E;0+6wJBsN{8cQgs;ux|3l(?5m&z|DR!oow(i$3y&2{G5cWq(q8nq@Ldpy`0WtM@-t<>(GpT03mO80x^oZ=l+E|MyrzY26nJGkd3lWu&+LkX!WrH+0R^xiw{*BnAif}xvK@Tewxf52`XP!dFE(h(Vf_YF;B|-1Mkef)+>^g%hK<uQ#@!>SXD<tIvB!>Axdr(q=)8g_$0C&9Dq6WKWjp85r<*GeLAs8hdA+_P7rT`2@G1G8&#~(GxP_Z0_oJ9W<{8|J+_<av7s?GQBMv#1^~Gdy<g)j;2Sae2w(_b?+(yZR;Yx3=MTJak}TiDz%5T+iv(`3Tb-E~&nBiaZ>f|Zb10CDn>8{u<JrTcrDV_!2YCSr8&;j1hDB5Ak>3m4`)-yw$tAm`PtC!c$?eEu-Ri@1vqrL`YHV&Chnjjx8F4!&sdOUcPWwGLZ)h$*dR$s$%Xg0}>s^~cp2P@sIC}+@_}V8ae7$KPGv)+VmU<>^n*F0t7W65JPgUk&=b!Cm2rCy!DJdPiL8_CPd4IEO>G-s~`3M>O+l=xW+{xrdPcqf+jR0pvVYB!vR3!ygj|+~*rfFG5)3$VDNn`4E;a;<xWlu7-lmiKZ53LW>#A@||_#u;8VJ#exV^Bn31qD}>h`j7$ks!9mVYAw~n+YLw8{bpU?>7IZk|1sxp0`C?>gJJ3jiwZjT%kkJeih&po+q-2c<q;$gT;;3q+oU9SqaJ5+<;c={{?=-%ej+t;OG@aAX#@OSaq9KMh}9KfjHSdE0On7&}q)#<t#ZEO!z8+N@pikb}LY!{x_<Q#vG719*dL=LT=+Y3gThJCtmCFk7o5Vd<n6|oDf#*FY!Mp`m)r<2fP%NFyYF^V(V~|o4I;vS~X4g9cGROukoq15pEc8LyZoNl2u~KWV~kC=i=BQy+5&Qkc~%`b8=}CCe@NXerF>c9E0?rQipXGZh;_9P4-s0mqZp!bd~t>^ZTB+#tgi9KE|9g1_c=3az&(OcrSv#k}8vcu(LYMbTyU;)X@z9*u`%K##6-@pZJVA?dkaILuYc;Lb8eFZqri%C*2Gd?1Ao*>}kLY-LB!o8`)I$sP}i{*>r&w-DfE+56_nq-FDWN2V28;kGR$^dC5KHjI-tRlaSOo)%0BXOlumo3H6gmnVpUskscgZ1Au4E7B29*g~OLLcXN`wjBC#_A?YtX##!SO$FQV%w4g`Xz#PGlfhTft-FBVqLSyVW7L2f!yK0f_mXWAx;CDWvZKs<>Z;6m)(9lpGyj&@KC?xfXC>b9ZF5p+h3Z0j4+}B&Ne>8eGWcczvk&Abr@p5#zb>NbG(d=}l)g`TW;+fhdCuh499y8KFLRK;k_0XJarnE1EtE#8yI7=fpy`~dKdu0n>_Sg_WLhGeHOFSQGv>qGYz<IGkk@U=0LM~_Ef~v_gZ#xSh#!yU?O9moxp|+p^>II#VS7hnWL7M8SxE+}X1h={1hm+=$wPC^|6pAd+vHcJ$3B!|9X%+&l>9&f)zZftt&VY$Mt423WcFz;Ch8I(sfW20n5r`9%+qLbRW+1CGHlO0MpxSkITBDkw$sI%(e`0Wsx;=uqk_hTBeGrjN0B7?={(El-oW)AF>9C0;sPeqW9ux@y489vm7CLU4<X89(liaM(nB<VvYtn@THz+a7r3oAbt{(}wO*FP)^VasoPW{21`nH#Os%q{WpP#f>il_brlrBp2lDtDFY$dlJ(uw*ku*=h$R<As4KQw2OkP(r<MiLoS*@D~&<)r(TCtW<XjIKd|03%K|j0-m(YZNU-8>Yq@>I;jDEFcD#;FxF&B&=nZzIZHj!SNBXT+V5Fe`_SChpKjggC4YV&g#(aTh#>Zk{T|tA`#V^?DG>x>QTv@$d_0V6boXX-zyTiX=I<zadAN$OG^X7(uVJwYv5Us5w~XTT1{gkUpmEn!gWu606PNAqH9)jPy12!sed%_I~%R*<+Nf7<C$vu0;DXDArz+y`klYx1lwruA_tpfCqA$=z*aN{Sh1SvQ~@s%b@skZkY)FVD)F&QhoR;GCCWpU2DX<JDrj??DS)EuXr7@yJX1E<5(ciHGWF4YT&7e@?!R};;ko@$J0ZH*=;uTxuF>7ND*j({mCtn7_mP{N0ZWG|9#Y-O-a?Ul(oGMP?_slS>!@&*Y)R{h24U7v>h=fD?qDP8ft!vt)>1y(A9L|V7G#7vS^t#CZ}w>V?XO1cT!V#m>}PqZ%jsY&_nd+0gX@ORr};9=;AN#F6WoxMb;C-g@Gs(ho#{UUi2!5_;?nAop<mqP*x?4N?P4+oL|qK^p!8L5M}8+=q!x$2!q_!dBDkq00>J&Jvv0rQyTAK-7N}W<3Lv3Ah<q3O7dgs@5XZ_m=-c#+COf~p+HywHKpx(zQ&OFL@Sdmp5bYCiD<j{`s&ULVmm?4{R<gOti$LS%oI3VdfgMYi-E2spj@7##G<s$gwn5|Q45K0%bo3lS3<!;5b!`4HJ-%oH0I9uy(9|P{`5_Ay4ED(*4W~ws+GjYih+TIlYj$&-LkikVwoWFPL}tPzoV0%4x$>5w<ry#qt4zP@Lx1dE^%a!(IiCN?_b~+9F0V>yuckrQIYBd-iG)!J{~J%=H>Ie%5_@awg{(G4fJmz_a#CD-;?C;|YN$h;p-`u6?p#=5)BO);;Sz}oTx8I4cgq-z<QO|sM8F4hICt?9An9K$lCuX+O&X<qE4OgoXSW+v6^5DTlzIxb(()>yG2KrX07>sXZPh9KNMfzZb9=M4@ZN34d%XX!2PlEzC+{^<)%kp8D<bMh{TFaPlKQ)6AXd%$338CDQNWLXGTzJla?r{j^E^^Ya%hcMPYm=VB*7w%hZ00VsMoea`1AfI&o}aF)uMMNR6h}&7vHCEJQd}7<ZuAcfQd%~ISi$!OBbg!N^y1LNIaa$nJ_8y>Lxil{qSZYRDP@_ZkJ#T!Qby!$LR53^t>ha%#Fmt70$cP$vjTrUfZR?Q_&S&37ePo6%pY<`>W-8$rS2SuS;k0E6aDce?y9>1`nJ_KXx3(G0+S=uxTfUD0!LjqLm_*NPccvqQYcbDnb_Ld37U{W`mojBV+ic8)R(KbrEjT`(dNG*Tg%3<`jTU@v2`^-kb@`l(7s}w>UT@@m}*<tWq!NddAegu)ug|V%Yrt#9};%Bk#VhXShKoFN3bhqr}3!6>1{&>J;s(AtCHlk3P}SB(EJeS}s^z+RY|tflN=LJ;d|2B5z*B@oQ6+PHD!Q;{Hx|4hxVSC?N%?!kbx^|EryMH<JNS#HXEF%bC-p@sus1{JlF<-bq4}Ly9%HQ`S?4YxK|~D-PQWp)?x1WwYKM4+#eV<h$IZZ@h%XBA2SoRSj_9Om#r*0~|fVDrfYv#N*7~tL%r+0rs|&pK^e&bK-?Ca-+Zjo(r7T%oMYAArLw8Id-d0H^58^XX122x?a-%YX*3F`50+pe@43eJD9rtR5QTk=Qibr^Z+9B3YT&ts)i1oKXNW*(CcE7eyI#@3dy`PL;fjv&0kSa2h1IFDOUL#D!ENxa8zwHYBAEeR6^aq-mmYfl=qwv&qm{f%ua{5N7|%q0ogr%O<q2M-w*O|EmWG#7MK;5?}oA)_>bHJ$2v~M$3_C;xxu4_t~EXPbge2~H^+aZJbgqWmoWGUU<-)b-kyYP8j1fxYFLL`wZxtXAt41!XXAw3a9aZO2dZ)B90V;cVEz$Dp?VX@1~yMP-gx<q%mVIVIuY+Q-|#fsJV^RoAMM~ejTiwX2qlx_m?ODHH-a+{Sk7XUi*wgM@@&DZsJ+slXFWhbN?3q^KkQ^9z$~<noKus8Tx&Xx?{^n`nv4)QZR@JB`T)hAXH!9n3FuxC@ubR6D#Qt&K<8h6B;JaYf@ROGa{ovu3ejaU>?=v7cedd?RiV5>^&s9j=viR(1X*~(ko7!?pme>|lqE2|i~_s2BylI;gnaRkWpO9zBCh}Su(jA*kVYOb0>WVjnDhgCU@1lYw;(yOynG0e(yM_=Dhx+x)QaFej@Gnt;Jr|E!1`MN_ee#8Y@{0mdi;(-s_eN+@avvwK{T7TDcOQ#6#8hE1dMMNj>tQI4z@{^B@1L?d~=wDD4OEU3~6Zb5;lp0NMW{}nSIwwr-9i(oV%uxV^T`F5hWrwx?8dg5<CrT3f^M0jd@Luz|}314?p1b=(+K%b)h5lF1paBNq3}v>h!p_V(;JTu^-IX!Sg&2x%Et;Y-Bjky(kfEwz_tP&+qH^2oD`Q4rA2td6Q+=wIwAHZMff$8nq?TLoQ@wI$MIPOG3Rju<41@<bE~g58^mgLv7m>)d`;%8Ozsds-u3%PA1_w^h7%h)pjO@mlFXGu05pIKUV#$V(1sU3SMJ`5zokr=^lECK~$4UMiTqc6ulVI$8AWLst6nl*#fX#N98RFtqlO$)f-C6R9NAxL)))b)nqNo6x*%@#*7N8BU_9873#}jd@v->qAO3_XmH8!R9XLQv~FHIx~hE#sJE>7Em}RpqlCv%jx++edR`&{v&g|-i=4g7t12w!8Dn%<OxeTCS+~H=e0G2vN+KjLW~=kL?2gEgO0LN(K1L{ih^~8LLlx-0`>x*V@qmFYmaFB2tr5rIT1^m-nSya?st_Za@?;_Kho>PzM(~Gf0km041ml*S+Ks_D+eFt_J)H5E`wxTE%@bZxm^R|Yhm8DOF15EkC>r^&32m+&OCX>l6Plm7mC-(?%7`f&q)fwcGBW!F03KLHner4qn41oGM~!!>6(q-ZOnEj%K<Wn?fHW~j&uRwtr~E*J$N{>AhWuZ5;oH0)`%?5k{=ApQu{~=r!vO`6xc3Av$^{2@)+Q+XquwSHrXOo(LLWH80Pdk@9T$o2Xtt4?U7_Q5o0SSJ<WNE2ikw_bS|E;z%ce)btNl4l5u0bBaNr8LOjcHo8-VAmI0YiWrsH}A?;{IkXKIImnvE<EA;HLnL{V_KiPs%#^%Ff&SIE18erAfh5L!xIG+0BABl58|(Wa$al*qb0tW-`wM6cqOyhKDJ3*zZdA?jIw-Z&Q>x5ZGlZo~y=ZWlg>|2Wc}dYuLj1M5N>Grbsg(W6SaL*lK`922|{5sW96wF6M(NGb&;<~JX7Gemw<^N~B_t)l{0NQg4_>)X(qefhpQe(#sy2;HTl`2MMuvOO?5&Lcz{VBJ_POQfGdHyaJP{iPw}pk5xK+(yFj@<w5L?TN9@$w@>61WAef?Jw;C2sg#JbP}>)Y*`_4qBEJd5N{&U0WI+~?fZi%^tB&P?ajv|b5ZTA5prmH2V&%9w+=B08V>?)oW5t9NB-tVIjB$)bx<wJYgJk+)YJ~t+qTFPx!hl_Yr_%XN|-2YB6@GeI~&$Yqa?F0*Jdo<Giq+tmlBq}4HNUI{jqTAcFxex$)8znx_yzSQRSa}f&}?d*z%k&Zg|IvzC>52n8!!CbDVttQMyCgm_XJM+{CcECq4+%w?SnOKp2C6ypbYuYC$gVT=NHzpYc+Wu3D*7t6p)oG;B*nH$dupp4MD~bZ-vxpvpOQ9|#b;@T;6?TIXecBpImJ823qU#uanYn9La-I!cgvq}+Kbt^VgoK=}sdAsCe?B!&43$Cg_{rX+L<?v@aXJ&^W88?5qLVWpm_TeVW0cLQx{gNi_|R*`cDs_hxlT*i(!lJn%;G}7ip?y~lF8)85Kx3m=m(sC!`1{uBymnFe%&P;;i=b{W*ZMtBNfSg@9nD_UPfVeCHJ59jh9!KysiNXiYIUH_L!MY^iUIY|u7sTMhg=3+lybAGh+kvtifh|M7kdO6^G8T%6?{pklV!Ce{zPq&+4nuuhYtsp20Vbf>yGmL%_WD(;Sv*w)Z6q@Pigd;F7_~M4>Jqqa7za8Ytx2Irw5pGIk5*avouXA&ImCu&Hhh5M-v`K{LqK~5$Cc0n^(t5ZJXj<-!DQhRAm)v9xUgbs0JK;9UG5*TXTYSm7XJ?(#m*~~crpX=UUgEw#@>3Y?(dKF7JgL1LD{G5xa=q8U5_Qa8vmT~KD7FcBjn`+_1F?BPpmLlgdz92&bIRUDG{)RH|GX3dz6on1V&o6(Z=m>TBxk!_AO$n81iWmNC81w3^mefo0hKk3y=)lgwcD*g^n-vJNM{x#1oY*B+ce~+f9FpX^0wVyFwaKa-2)iii;?xAXtQe!W>H&@MNgI>Iz}VL=1Y0n;4_x3xmf&g0GoR(v8!Skn+!eh|mHOI(=LX)PKD~mw)CZE)FBi#~WZ0r5H+|B<|X&zFDa-URD&;+b%2BthK$M73z};{kS@H`a-MM{T5D%FE7s_{6vT1k(pkn0}P~=o~XT%xX$#0!xfRh1YFm4CdrZE6p<7=(m1T=o>*9^HWDuo%#qBx;u8cEw0j^jD>}adc`F>LuZibsrKzGr35*rxGYZXyZ8{;%FyJrGqj)ArDkgKdRYh?Z`B)hNXGMPiLZfvV#p1!rAcNowbDkTTa()#*Nish%V%V@5-~gM1Q1AhUl*aJ%;};Df?l`^xO8u~oh_jGst!w3{>^9C;aoD(c3W7df9xI2|TCYNjBVVTCOp$5qFnjuc2ePZUQ;gY2OEL|0-g*$k!Ukq7#qU}FFI^s+AO382B{vub;F?At<6wE_*h~YcKB01wJClx4VG##kcBcIL)S<$$3prdJ!B?f4O`{)CrfS^`+9}KoUe4(KPC6N1l3glk2rn0J=I@nWzqV38CuhF#Aae-dDsosT1NvDTocz8EjkVVz*Z@^mu8d){As+3IFh5Z$DL1r@{8}DB<T&ogWV_68ocT0f4Sh^IxzHlJ;~l14;}TSvI@56b4l<tTp9mjE<e3M7!Av^h?o5AM=fW0vXJeS?16TTjz}hb>tni9OZCUgxcxyFab_{PX$5>aP5g<L+8B8Or>I^7X-gQU|NA&yhtWtOZ+z_AA%efdqQ-exF_6MsT8ebm@pTt;U`Gp<%L2<$FNMJI9zp0ZU6!e0ol!|^Xa^OT&svFBd+ju9Y_5$Q1R`xhZ3@)VPV6MKh08KJE$S6TMJH7vSm-HyGXG^0)P5B8vOy%eG_y1M)L62ENhj<KDn9X%IcF-~xV8NaU3Omk3R(G+D!?snVq6DQwvl#bT>FtuODZZRU?KTJSwl{?7%9SBWFsq^6kA5CAEv@c5H$F7Qj!|XU6Om6xZ+hL~CNv}q7zlEm*Rgeo22ZT85&#Xhi5M{pSQB6=y}K_|)&CYieb<(WQNw>phtjZbHr9_<&rV}R!Qhq1DlOdthD_Ni?8b!>yxCCd&^&WmFvpHyf9O-{Yn}9pj_Y20q6B(G7Lw*(hUNHTs?Ks2%PlxWw@@q%H~^62R(u^S0$XntsitjMzpdcyXT&`PMV{YF4%!ZYT-WGVUYl}=3FNdL&I-L$3O#-W$<fE2;VPgEL^Npo(nZSRgBQYH^igpCdZXxt9ynMV2&gkR*@!Hp7EY#UU#hXdH2Y4D0s>e-z{O^Z<*M5w(T9`=B<khYBsNAB5e!vB1l0%(0ZKht1QdYmPq(8WwSJT$smKQ%FQUxWq<msjF1+?lrG%P_OO%zwH!Z1vA%BV42{<}?hnsKyTrcU$@GEr{zoh~Yb%z&<)Car4nT1m;LW3YsMCHVf$V{zVZ#o}_Ei2LczwBYHYVi(TG4k_15PiOAoBFEQr}%Hdfz3g{&$vILSVpr1D#qhuA|BOlmqXDAbA4|0JF{N(n;|9U%DNc>TU42e{^ox=1i}MBDf&5B)=m=%>5lk=B^9oWmjX}T&t#FvJSK%NOrV6C+~{H41bs{LIr|X?JjEuu6lli*Xv`#@Vriqq<N>vWWAH|#nW5w*(FWN~^H{+0juTg9C$Da<Kvu7JOY00Q;Cg~*7(s<m!#<(`p-eAq&sw!mtcX15=e$kUqaT>adRJ={pX2SB8I4t<E;!vsA$#EGA>M8jG_F8|ESA<tNHDs2Ed`NGr-E9DhrAi5I}N-gs2Vp%s^4>4_g^4HVloEI!XN?71Hl}OJ6M~e|5r%ZAC`r!`a`%kC&{5eP@iPLPxhE-?K(806hFhs5o3!F${zu9qS))k4y=av)EH~vjcivDhm|^)rmInO@FGd2uO3v;qs_e<sT@%+rAq#g5M0k6BZpR*Z{risIL0*pq<=Hb)V(}OigirIV3Eip!B$PZSP{(=|6WW0&On!fbAoLrb)wIs$t)@0%oTZsc#=h|8HzK1a32))Q5qA`3{T)ncQ_}Gh#~}dB{BIxX&ht`V&?dLY6Z~?i)AYvR+TDHmm5yB86s$7W6@qdVf2P|{Wk%1LTr=Bnmh9pSz`D}-u7M(NX!+)r^r<J6jFAfg1MAfB<MHaM~^j5(*o$?&htahPr0%b{=Wj>h*reh(@CQVo5z02!Pxkm>A9HE(Rv)4VU1IO3echn`zgX6R%JZ$d<x$VK2av_+av8X0+mw8e0|4aHNU#<I#AHnitYlFZpCT28DK;Dk)!>)i{kE!$YG5?Pk5>V#Qo0#TGzQ-@3h+^&n>dsUrJt)Q-JQMnNY(&WunDP2aTd3TMR>zfnmTc0f@%}{S;as)C-Y1aHG#_U3Dz1fosjWkFyA^vB7$N*iT`<G?yzqJh>|s?5^e~kFHW{+@XU9UgR+uN>Dw~Kh(`rWcv)ll;;VUF6kvCX}^}$AbVQ1w7GE(mMeek;jW~ZDM!9KUXRP}U1qS=y{Q^2wZxGV!-U3W+Ok2l+9}CnzmLK2e!r=lx-mu?6m^56HW4qETqPeUbt(!c{hUpAWlUh=CVslT_3KHNUu2D8jqP3zw2b3jXhEAi0Nw`>c50~oc%iD_+4U1fs0wxMoSY?j?APHaxRgZN^Kl_H14iD`9$3n%7$rp-e!8=KiFRaX(1{x*PH3;j{g{3mno|}}npP0_M{|jYt;BuspPtNcJF7Hd5L!i1G0qBF!SHTmohhoRCd^`k_-rf{#ir2^Qoj}hf7GpOxMNs53We`DB6H3JiPl=gf8W1`8p*8>`=pF_P30%~Brc$v!*nnUUF5I3cKL6bIYI;lOQ<wxkErH>IITGHIyM}Ny}c&e4BGd(sVm_tfR=@nAS)GhlMF!^v5-|*+Zphlkw`MB62Eax$0p!JTw(PNGgyv%Ak@=i2ZPa23ZFmO7{QcUNmqx)3)msE<no{sGF(c$jc~MA@%PAR@YV+)Vjrd}x=(Vqz;7f4A_c)3Aj___ox()d$qSq8R2km~(<EDD&4w>$Xh!}r-Q!x2uVk`~0|~DkjD8m6hjt*neghuqA%pl<79N3z%0=&%YLgD~zfQUJ9`wkm0RMNGJaUpy6e7vXxaF(Il_Pg>od8ARf>w#%YOySZM4;aBm|d~?e`d#`>q~A%tEy9z|AfZ%OGdF*C+aA`<T(NMpwj`zX#S4|?DVtm-CKtbAAT7F+VlV?3I6+@FN9NtGn-7Xbj`Sc<<Evut7{+LC)nDHcSJCrQFmoh%o%x-8<-w_^&&HTfGkberI{*>Nva3L0dnf_hNvB6d+0G7rBso#!B1ALyyYske`V48K6LRn1#uV`yq<h5upty|iq-KZb{~oTM~)b(9qdHm@K$!WOM1*pRYK1e9vw8m)OtIyg)3r`0MsB!z<9tS-<K%@0sqiO;v?7fz2~nc5vJJGMsM{4%39M*mN_)M_L?+0i%8cJMJ0GvM!(Va0gi)-3)}T}ci?NNXNJ*!ooWsPN^7f{MZiadU%xdjUSl3msE}PQ89Q3L8cizHH47r#n16cCe~x*?dYrS?sv0Ovg9V#KtsNc&HD=4(j;+IWl2{l2zRAL4m<WGktZ#9o9<Nh)inXPwrsNmnG4Ft0TK4%#s9=T%9?hi)or&IPA&09oHeuG3I)2PtK-f1`6_cZAf{7(3;d`MK;GG9L-c&!O8=l$Xt$O<X4fSnYC7-Uf1iPF_n!u@6y=c($3QkWQSUBGPrJvZPF|xrZ0eE>yQZBZ&4i`+&!5j))s+9mn&0f;^=u%*v>)vTUOJL<v`6Rx?<!9E-x<kHCmWp>p0cXN7@h(B^jBow)A|qFybnUR@yU0Yx9rDpGGL6a}P6Rh+UY0T7cTZ9+LklL%zV7US9EIplf;bo>83?_-q)1VKs##>~FX*@ZH>-du84@}k5D1d6xB3u5O3D9cE56i|ggh|R$=nPG%!ynKEkXnTgo3PKH`5i<sq#e3-79w{xf7tpA<^CGl8_z*N+XLx;{jdpj6xVr5>g7_Idovl`3>~U!lb<K3A)#(uzG_%F5c#8na|>JsmEh>W&z7=@ZxWO@a6UZN24ECBAW2|kKwUg%}jfCA*bp$na)}JEj$w1o(RJKz?Wd0W1a;p!qWoJwrQs}9r8_YcnOP1qVWar8ADU<a(vvB<htSGmN$v3hVd~)mhs_Nd+{;Ck857!l60=|U4Ea4xAegpl9Bk1<7_g}it#aAit+hSs)X6NWmC8i%!{Zc76l|klbua_!rgoD`ux9m5I-<bN2O?kD+Yzu5)b)X2&Ha?$pb1RazwD5EexOBz1m!mhe*Sk2A4M7K5!(yn#-uSkji66#k<!BqXD89nyJ2%i4QQ!Ot<UZ>CiZ4pplK1mT4nhNqs*}sp(xlr)lM{tI=x<=O^t$Z!V+q)&2=Wc1!A3rH-s*-Q>XfawAKkWF0|HR9Ei$klD)51BmWMYpEDlJGE48RHXn!p$zL}4yI(pRhpcEPj=&s2+Jiu^)Ak5WW~XmsP`;yXT}6wF9w2e5NQfMNgGqvX;jJxkc)>M30sP90eUgYi&zlKV8nleTg8OiK#XeqzO=Zc3E>>9i#3VHA)$L|{v%ry#Q6_&{TIBU-Ff>A)IE;fGN<+ZKS=IfhQTv@JZs&nK-&Z)$nJ^gC05qi;Qnj>Q4P0zn*7|J1)(zDCqjqMR-!_dBFe-%8|pzqXCTbR_f3`ri^WdJ+`F5ek%dHFN~j{m6f05Uh9&sN(FE|%-(~509aU$1!YeiV;Msm(l^sE_vg-WI8H+md)m8NtT97bG+j0U~I5$O^44RAJd0dv%5>SRSbDpNwO_kK81_^3UE~d7^&Swu3fit6D>Dx$-Ib1Q#YsqJ3xN>s~pZvdV3Z?WfDKI{&cVLCY0Ki?CVlO#2bznYev1?t6A5VEBZM9le;<J)RBdjP%NVqQ*<Qd}x$sFMpS&}3}Sz3EcBg7o{A91!9Q;OHvkVeEJ5!dqss@^DANFp&nDQY-&577{YUJR}GW`d&UmqeYVk|?3Xsm?Sz0$8V7?YO)fbTL0^Z0K?f0y)fNuKg@X(SAF?1cFv1H&919V4>j9jqnN9&8Gv3fCpHr2+XZ6i;|BYHT+@wE|^=%O@W*o_D~!@GRAmbnNza&a)5N=92<lmuvR?6PV)+D2u+ub5-RMTp(3C7PMP8-nIiE6;}uHwk$cTgHk8cK<o4Nk_FO2rL=W#Oaf6S`-eLcMsrO$!bqtbwv?#X&C394ZXYL@#n`6NXIfaTk0YZn2erPs4{2J|-cvk?xaiNgb{D}Z8bc-DV#YZsnFWo$D-kEUehNc_DogfmeHby8;@DHyn!8NPFLN-cfgD#DVp8^GKAS^Se{(Qld8g@hM^4|<MmQtg%n)7N{yc7w>9gB9B7d$?h)39&(0dxy)39fb^A3~5#9BS*^=bpbc(B!3Z8`ymYo2-+HbZlj-8GJMvEZ`)Vy1n^<?E6Qs;9Bz0-B{=U7GiArk_p>7@4B41QB`meN5XFLCo6GTB(q+7ug9b{nG$1fu}nW8d(A%NNE!xG__*h~H64&6sXS!h&vZPGsZ+tbJRY8PikM@`HB)g4O9ndt@P|YL`kVV>U^6SBED$>$rggIWury^0>_RPwI6ZBVC-=;IwvrY#=T@O-|8=U5gyDjI%iMMwS>6XvFl_U?WwW;e+I~lU{v20|5#9Sx=m3Q2f}BNknZ~C-f)o5zh<uLewJ8ZJm@Y+$V>dTBjUmL@B97zCgM4jTCy)&c3fWjNf5d0t+Zkd`AbGWe2@iK2<_ghWATckaDiY{dNWqyQZ^~o(qu{<XLBMAl$DOOyV9vPEa5^NTk?td*^g1m6qV%Q8o}!SJAeporRl~qkRQHHiuv9br*Qi0(L6NS<I-bsrR!HMFu6!FPYJC66vz7!IcK=Ww#?csno7+ye-IcP7Rg7b{hL0)94Y<3E{lKRRE*?{|#;|QYIVW-yBc8d|85c+e`V7wBw0S#7pnHny57@K5DKE|oyew(P0q}-@%oT6=tTmYA1RyQakPzqQ+st;&oC<5gW~jRetKDf|xk(5l8r+*s9v!mwf?>t~9<v{^&diKete0bhBfTh&(}qy16IHME+o^N?YmcyHU~gWMLl{a<b^ffpRo#wc9N2{|{NlTS7W5|f2ig0@sDH|}-exv!`T{6-8ncYxpeh6-sKk0*zcOiR@K$aXz=sus&XR5}GckB<C>6;Z_r>W)13?u2vSpS9JC~oWq^N*-a3LH)ZIFWigCc<Uigv$VH<%R9l2wm<gVQBt)e(O~h67wiHR!d}O~N>I<FwVIxb*X`dedF*i;gw7bFTa6#$=$$`9z0yL`|g8%~0*riwv<nIEkkK<sN1>xf)AyHiY>SHu---j9*a$lBgPtI1w6zP;s;;;EA-!Uk71E)y1Wn&UYXk3ZrEJTWRMn*%(0B!V4i;uT(rZz}QBKV<vvE;o=H9baq?sQJj13PE7<6$XZmN-tHl`16J3pd!cK#MQQ;-IWZaQax=FQc-T*knP_^7#EPN_8gS%K+$pLcN=9I9e1inv#+2q-l~pn<)7YQT1uBwv?RERXitQK_b=rl?^I(TI)6oP&iP`r@Sdn4xw<{cWJRm0`u%vmfD!XGo>5bO(UOvhJpv9GT8Iw%3%NCt~Nx!=M8=dW9mOA_=4W$i^`nc#*njwf*k>C8le-}p1^WepkNJGB%3_^hrCpwYc8L;AWCVGuJ!`Uc${f$r*5kvkRow8K2qRI`uuAaZ4Oom?1t`{Kkwb1MG?A;ec*J7={xj!Z;AqF@Zy)!ya1b@hyZ630xd#MmbKvJ-iN!##3XDL=DiaJqcG^Vw~hx&E_1tW=@WJmr3X{(ym`~&RAe7MW*9w^O&I=eyY8!y6Vql?v)T`Iqd)2%YfHtfbif3bki0=Ru70T)r-n3x9Y*rh9hG{#!QF>I~37^!S!TZ=mmJJy-s*pY#O-;ff+@$qQ6vvC3Wubx(MD87~b05HuoF>Z>8Bgr<=3LI1{a>uS@C|F`@j2Gitb2`mawprsJwA?K{ZE4D2STQ-HS>_aAj*GW&*MkzHO|u-j3pvqZy~W~Cf%<N@CVGfT{+?20>$iVCH-R^~6jqRILG6yCapSvFa~M3!m_p0nOeSMN6@KH&WfKnXslAQkjOVGkEg(ni@3J~DTthT|o_F%?CU)d=4$AKg3%jI3Viazlhy*k~ya9|goQ%cYQ~2XW*`^EvJiic^&q@gUEFl%*RBW*Ln=0KlAoWFF|KlFstFSqOtm$G%Iw)JVil}ykGW1xTKU}hp;YczW8VV1}B5k{P$;d@Qr4kxt{24~jRYu<ZNkfYQF(&Nm2TG{t>u>+nE1$tpj1eb-YsJaZ;0T%$4O>XqD1v|4z@?pO6@VnPQ{1v!m-5-8cSee?!*S(s85yKIvN-tG<K<69l_P#Qd3}hl*-*12Xx)hTt3x)d@XFpQ2QtiBA2~4nF31ye$sx2lj+%MAxcz#lI1=)6v*I1PwXq6E;c|S*Z{AUmfrxyjiJm^QC|E1r^B3Ozy@-|+G#t2)ehqlfzXSyeQF>eO>w^MzbbfVE%W(^cetE-~)c92yynxNjtUuD$^nnWwI}Cu;`~n*Gvow5%Q)9^5y;vPq31{Xx-r{kmq}jsa5$p#U<$@Y}i&c*u2AC~rB|Lmw$Hd&XZW<;h>>-LV05sF8TV?Fx=bFTZ(!M`sUK$caG+Yxv4-{`<iEzQa+CKbqb2Zo$>9hYyR2R2!#i*80md`>}zX&h`f|L4PQZ%`5cI-!x*gkGCq}g!74t{ZX##zKUH)&Lg4Mjl*VxCW+AR<$Mh=-w#xZ$H)tzF6=ZU1L}*!eI@a|2?<oEK!O6HX=qAMY85l)IK@|M2x_k$(L~LR~T)TiJ4<CU?C2o@(R(eWvA`|F}fL8+s=Fd}@1F^gWG0u7cuW#|O+ZBOlx`YJS?t58FL!Qt>ZEi$OtL`OYR*tzw^GT!SSO#XFh4o%j1{0|Q4ObHC-pjck6&tm&c79OO(WL06<ua;H-3eMpWaUG6vAmG$E@eON#vBNOVdmYyxaywM&`xy8>kvkBe%$_^6D=N5^nkt=v9$Po?%2Cw6IJ9)q0gD7J~(DVgYNZV)AMf^wBvR0$O%lc=R){w^HDPepGx+)gmMEEP5Ef=?vQstyfjXyJZ)@5AeD1b$*&}lv$^XCl(K?e(T!_HRKJToq}ru$n>)bNbZLhd?+L{Y!<Nt=@nBkuB9O;IrfvJfzV-a5|~uG_f5(Txp60BGZmG(=jLXe6_8NvdeD%rsye$`a6+aU)zxnW$ePAsc`p1S4Arv1U?)tG5v`EYj2|9(t5+8~8Qlaji8psfn$Jt49p}N<f2?12(wYrU9s&00N7UYAW4(D~yUNLP05ld_PwX!<iQvnv^{24fPjJf1CUc{FEh6g?Qb65E@K9qZP{Q=*6T&rMP^az-^ac6Mp$VnB7O}yjh=yV&1w!hd&T1yPRPzlbA+kyHDSl(H|jaqFL9|^3AJ&#um<Q7{t7eFtqJS9XRk`&H_k}kq#cu6$Xil;EQgNsV^B*;l61qT%wJ^yrC1x1Z8M>gl9M5J8s%aHs`izTj86Sc3K8O7C-wl7)sK^8C3-_NwRok0Su+d;!#gz!<)l>l;h7ls3_sJ&XsF_=<ck4Elc;N^r_viVZp4D7AVFvZMYQUQS?2x%PEOB3E;Xam4hoG-=W0=XR443@;s}qO%9U4<=hNjUljR7CBpM^rRz%Lju_)%^Q0E1!UzqmSZ~IzdWV8^vd6mP`;)?>@RsC9k1&hk*&!!8fu5BPP#@uQo@TX#rv6gIV$D0M`~B>%@;<OE<{_z#9l?#FNu_QwA+TgIDbS|s&Xq<M03rNI6Y#*)b_I*}Vf@N*Mgdlm){YY>Jth<l>lU*lD&aTmzoKG>C`qMYn*mo}K?mF76I_WEWz~;^Pz0EIYHOsfdskpyVL46DsIln4c^!}lv_}u+g&cE|h^ayK#b<f3$SkNVjRa|ZAL-;%tr5=;eLzKuKZILi1RqF-xGoxk8gJU6JX%-%HVlC;d#T_UM=RXBTh+@>G*g;OH<(05s*9`>4+<V6@K#6hrU6PWPoN8gdFb2nIDQHv6E;p2HhZ%z(4rw^%;6c#z;eZY6PplTVTq;KC6|+Y%T>0ABNiY!8uC0Kt17Nc*7xe1&M>5Y)m{U8uJX%`r8zTDptL%(tYE-7u^CK$G^j3%Ba+f4Pc&;}dyf>yY+(G1pbbI(E#;Jmgm&J#hYjhUx@W_k<&)dJCt0lMLr`gT!nt7NfQeG7d?ITd(EGE49tFJDE}Vm2ovs)sc&sNyI?-Uw3;eU`7F4)(V)yH5Rjl-JS8D^61ARRl76srWOzH>(Hx}UX$Snb^Lg!X34i+X#BY-<9UvQ_Hy~{r~pUy}O>icNZl)uv7q6tnd*#yv;Ir3Cr#gV6F4^{$c<%wre?h}f|1sb`VYQw;W|A*%;id3IuZQ<9j1F(v34S!`L@N<{OV<g+V27R#2@l36Egv5#=;OMycBXTB~?c>e={S=9VDEi%7|2xKfnRmNWJ$V=TU9;M9ZyOWqzZFHR*GFUwCEjD<!fCv(7M1M9vdf;AxvnAIK7qJz+54a#Z*i2F1X!>3Sf)30(Z9{7(yacbhT^03Q5a)c&uB0w*ZD5Vhf^JY89mT&qTNFTW=dPdGG;)!?ExV>X5TGvIh%Tr522X-G&)2`(n*(V!P}{P69odC3h?ego4npWkPy6zd9bKmg}1z%Y2Py{#($8@#*?#su|MPXRd&d7(;4~uFA+aUWtYEtXTA93)p+W@7JTX7chZ@?a4RX|7|+g4y!Uv01#-15y6Vn#QGp`%NWrals`fU?1yxDCmTRxtaNgr>QGq?cZ?_as@R!p@CG!FT#XiiGccHgQW3{a?h6e3XbI*dQXIs_)*<P86kyW%f6p;w?Z5NL7k)<?VAYWFj1il`dpJJg`5xv<5qv`b}^k9TP@IaYB<D|hhPhWD?RzObLwL}v!CA~_Uu4Qv|D0IGaWHDIiVKPR4+Q=*LM(Ua~N5}BOG(<m)L8OcM%L1l<_mEwQaF8a_J1^>wGPQai2H&{Kqo@r%Yo#lAK=uJNx}FM0Vr<+YuYn_oODRMG;9N5OmHaF8qf)QQ3JkyE$veP*3}W*H@lk=Qpj2QC;*!wWNAT4koiREe{Ba8&^GU~~lUshKV=)0{Q@8~eCV@MjLX!n>s0w%pX4mh>P{!a*!x)(6Ks>pDr1|+U38>3hs8}hfErG{O00L;78a@C3ua~cgc37J^l|%X{WrUhHidOxf+3STv7nYAJW6$4>p;eh5QKZe9+zU54U_DU8%`^vVR&n+d@Q(vuAAV>4j49%FM*E!OUO)&S$0zsh-8+i?<`T|i-U4R8dq4d8s1=Q1<ZKlCtF)3QH+}27kxr=jlQHIkG+GPXRE-B#7YfVE|8jU@Wvil`{|n7S=`o}wt@>@KR>zEa8S;jALZ5RyAAvyHvAhr}$mOtENJDu?sj$k4%dt7-BmDVWiGEIivjGCUY>%8k#=2-}N^IvA*|(VM;9T-yd|m!7uhtUDou%0gP54~Po-1D<`FMwQzEzHR4d5<o1nIs7SmPjpG#5j@h@sM;3&rN>hvNgXg(FWH0s$G3E+cf`f}m2b?XM974_MF^!-(oK-J03gzk{3*V9D(27OkS_aD%`IMI2hGCJ9uYoM`~EL<ZSjhm={%JlIs>wi!rTUE0_<0dd1UY1P5Bx}fzYrAN>yg`>Tn%zH>CIdWIw*upx2u^E;f99FJ1N1-X~P$`aU<*Z~6t-#k9q)F&<@Q4-mPKqeA5-rMl)p-NSI3b_(XygoYd4bhmM!dUL(}ZnFvOP`TD-ViALI~s}i!n6t_sD19?)Lri-snzM<m&QNqxhM!CcP|aex|xw>m)uA?D9IIkUVrb@ZZC17?(zQu!B&GA%EK3#L)-tT`)#z54y;6{=8RU=S;N4F|Er)lESX-H@>c(8&n{pI!gkg+cJiHsEwNb%qDP;fDS%9tJ&E}O@2rI=!oHZ5zGT@2dN=wJ&DA`aQ;nY&wBjpRiDXk74U2^wP6-*frW`;9(B?%b`FA4UxRwAqOx+aJR6c@<i6bqlGHW@A!(p+e?zOMW(SC%e@Jjx_2hvL^AiJn&a!oXGQeh<jdUlR-w4w!WZa~FNT6dA5T%__V;T17Do>wqH!Q(@{k{#)j4#HN4k*fnh*kBhsef=JT%I?2zb;J+dVT2cHFR729)b(C0Jm2INj@ZFB#-G}mjNq7(&8GYh7zQ0RX9X)(1f?A)SD*wE$}oX$K+{=_x!|#J9mrQr654{Y6i_NIipJ1P+?-iR#R=Q;b|*9X_+Vb|620Tfe{8ji8kPj&5hS1KTW?ed%h@pdbJx0Yn0x$n62%Qyes{i<IwkpB%D4KRAvzWY=KF&+py&w?jOJg9TOy7WVdO?ewDh1I~0CKOfkqbo8M;wf5hjXSLGC9rm)HgG&jF_xL4i<Nwh7TcOmiyjCN1_l;lynbQr~hkBkgLP!sH6UPcB-G8quSwut~6+GyKn&&^Y+4rKTUtch}x1vpRaXWKqeK7-eSPJ>EvwWzS)_w;T@YWDDLIkONSa9}#m>yjG%kL}E#1N@f&b~>gjP>(t=Gcz+4#l`}vkW3gTnD3}3{2*y&?8}Fxlqsc@BCV9!=KYGQpP&ho0Gt4w08P+9iLtST5lROV2n12?#_hYfo4!65KSu3;$LxHc#<;9)L0VaAZAsg|=8)Q6_owgsqW`(=^7R{A3=XZ%phR8NbZ3pOZdKhk#{AHW8{O%9KX>Kd7h23FO5xhxV}%{x7e$7i=7B0);J>esi{yXge36jUsV1zmnu$5dlN0TkEKi2ykvak$=0ZNw$HXL}Yjp>tP43fiaV1j)$_Wr}M8aeN;ULmINL*&hOfIt?Mvk8)vF%d@k?Kw6CNaTL*jNk6-{7>-&Hvf)wu8m!cV13Z=b_Errl01qm@i8$e0Q5ryoe+~0*oxS;Kf}q{nJ~V#V^Ux``32e?*n$fmJG}l;!V44hMpIU+!$_)i!({4&Fs^p2FfxDCsM8OZpGVHnsvc`*jUs7`XU8^zFdQeO8Ex8zW3>RsoJb&MN3mvso5-v4X7EYnlx2zrP?siCY5<orA}qHf?=+rTgocPR9D>GKB}5Zun<RSHm=~MwN!OIJ_(v8Q01!`vk_ioBF%(O+nX5D!6<pQ&;m*<PL^XrmRK$bCjCb1VQkN#sZmY$q`5o@Exu3n%LUrxCVG&lySk>{q?P%g?2w4yKL~av4HEbeQthd_uC<@L*4}38c1HGsNZ<tgFu$JvKGr4Ezx(X5z3uXtsIXuPFz=nkVrgBGL&|0y2VFrHsh>{90H$DcB)5{==>637>u2b89Xf33o7!E66!jfGbx@IV*nIyd&+~;TSkO;dp#hFt;8XXYa464p0LDbp$N;6AfRTQjGDTNp1D{_8kWQkS1#=-xAM3F>K!h5Gv8>Zdn@CA(!(b337Lp9b@{mNBrAQ6~^#g=x?N4QE?z+&={f8Y_-NaYOjO?0-eE2sov^GZse)#RcN6-4A_n81nHw*=WkU8{@smPb;i)apVj4D6TQ>2tLSAs1%T04FPlJC-2G&};Wrw`5}J!v(JG;P&IKvPmIentDCl^o7@HJpz#7^bqEW8U#2RCm!n8MD<cYrek~<c&IvpJ-f*cLZXWc66nYjL}@G!WIL8lX^mfd<7q&q#xG?a1e}r)+zsWZrH&u?x(>$w^am~XwJLYAct2YZkRULjLnm=HipQ#9n=8n$QA~1J{407nt5vmfvqbNF2KCkB4$!kz@pi57kqm*;leokOjDI-guCfs&4IrS;}r=x0`#Syi#}9<huUQKKdz|Ij{gYZT>c@wc<3buz8%+!I;$n+GV4uf^TDKLk$S{QC4JeWs4&4h0ZyRZn%1y?zlg%V7W39q>ctmsx6Gg6(!ZtCcRGq(7i=Sl0EPs=vyzy9VWGqk3zutK7BgabqaE@5-r-fTyRn?wwoJnVId!2|n9!27_~RFv1jdI#rZi1H09-6rx*TMZ(9H{?T0XBVu1W6f+qCbz%;SHbU>}RJ(frV^|G^foecgF7(KZ_K8TdTM@L$Qh4^gRqPH076LpzVn4Tit$y)mGK2ZHO>v*0z!7Jd80#8O0DKUZ@2VH@Fkh-oDoaYrsV`<W<xC!fqfkx9?&OH0}<;0{N=*wJxvc2wfI{I275^R%`{04CUySB6nZXXa-R^XmM835W155mTX__vxmsVOv4K1ALdlv+(LDE-hvy2VzB%5m35tY(2)C-pHn&?|e|L_h<3Yp<BMj{_r$V;rd<)qF}?&(RrQ|4^HCf+=QDXBK-ab!#jVxz2=27oo%D;D;)~|Xo|VjKeefz&?iUxmx7BKY-Dr14;$Og08YNd9>JR{Y+4!`XGsY5IaHaw*hcSMFI}RyyO68Gay%H_<*YCR=bWkTia+5B1TByT2DWkThZNxhc&&!%<PDI0*~77byOvh4b_#nF>rdAe11PL*tt({ZFNTBp;7X3vMYTQjO6FlmZQ%Z1aeBvT*4w5hPL7FcT@yn3dW>_b`vKS{?;lD8y6z~Tty&vFvT$ncUQUFauLi|;C2{4}HY4L%>OC?9G;|`wAodaz&?;XgA@85sEU4+*CamH%&vAr2!Aj+J&s~;Wg9_mb#oHP;q69nSS1!vDI-I-%fq#qGJS@~8*d5^9EOsqmSH=*kx?Q%dsu&8pg@BLo>gFw=6*lhBh~I-D$~(LJ@gb$Y(bSN+coa7hPi<RBdZ(TF(2W10{}CKi2nsj2i?&vDQ4Xm!YQq@wR)$>EI4(9YRFaYO*~yE)SCmLGFVfWAAnWTFc^-sgHn-ZWOJw|shc9C;!pZ|39SQBsj}*AP!9l5>RJ3<qcK>vV$%dRZ96r?&{yv>PYcsL$ogxmNrdKSfzED;{0VT-(^eop+$!B}S&02n{&{vRt`e%4hl_B~U+8v-4F}7%>LKB%5TbZnBjMbmfyNuUvjH$_VWn@6!RRI0{w5T93$f%5wlT(|PMGBZ&KqMGtu?YJ*A^j3X2=2jo!_9HzDi2d{>Ab=FY^J-MGF+yh(>JQ)sOLajP?t#$nU%;59}g1|3`HBlQZWX5q)kE-04PjLj!Re@UZz}WL1bE$=)TAS(ReM4gsQ}hXQz?0F2xCy4cU9cijR_Rg26=6hC=NJtjXf|s_mL&&;CafY0k!Hn6|?V;D*ib-Byo8Kr(6d8+FBJwq=HR<0}ZLlNVUeVH>BEKY^xp6pP%V!jYpH<gKiSNM@Jj*b#xdS3n|M5{7-B^JGL*&2czq!^2y#am@l@ojruG;M?!^)@nR%hK%n$ax+E`UHr%IxPP~7BSF0Tm#5bo5`)pAU~h7N)`FgN#WL>6QH(AT3X{LJTCT~nL)yO3(TJ|Vq`{WXEVX8#+_K)_72-;42EVy}DD5<f=Bx|`o~~L$#W>Ebw`3ad@Sx5nchJphrrDn46Qu;G^sZ-i`5TP4;H}M&Nv-Cx`ZioprhcX~-F6H-JU*}cE^Gea*+xS-z|_Mggf=ciD7Di*-0j;4xy5+yM8x6SF!o`uqvQ|tP8~YHWY;A-G16#d7gN!uT>7~7cRic)wBRwhK$%xPwjV#nqOZ35TbLad{W<q~MM@5{!gcZe)m2pCrEElnWTXi-vls9VxCas6k4Nb-hzt>tF^1-sT8>Y`kyjt^fQZsvy+pejSIT;aHUQC;19xgMas*fg$^zamdo1YN)=fFJK?2dC&<TzzznBk4l?4ZEaXET%iss(Y{IEf8N)K*@!K$)mmDp!(oMPpXua$V!`zH2SYce`XSOq>9A};jR7Ws6CX%2{;1<J#KAGD2|ln!T=oq2K!m{0C}qQV<db}6AR^!7PzxQ<b_!CI*1;vS?WjcylbKpUh9{J}{DZoxmAiULtEPg3|YoNjwA2p%(3UtU1KeyE6I%5FifLnbt5QpXFjm$Q|Lrv$DmD{NWt2$Z)w0%3!t2!{HoBGNyM!8u(SJ>lB76M_hi2DRlB1EI{5DvAO_tsElx)H(Cg%WmaNM?C~3=uuG(n!kn$_>hJnyzCsw6OBJo6y$A+=aJw`8ezyy%|z}ZET*|pMoqPl+;&leAfp!W298rJ-$72oEwrR;=QkIK%W${qN7#sZYV7!QPP89s78e$B)ma(}5$P;Jg<?PEm=2my;0SjoI-@_tWs;aP_kFWxY&RHej=tT5ojT`W6E1U@G9WDiDN!_%rW(2A0;2~c?8$ou&e|_-T*r>xKYkF?IuL}5G)Blpa(0mxFz!k_4(Kk_?g(qg+TXWSx{i9j8c`Ue<vqR~Isp@lTqW?O>u<#k2$&tM^~c0jq^984OP`RcORz?{*V3_R&B;cv3q(VSS{g&{>G~;-;~p2p;gcLL>yj00n2jC4=O@Qy6CgZBi;X6m=oTMHF_}C|SFNF04LHzgm>>;S^F~Vk=lT^94Es@QkW-E1iZ#f{O%KkN=3Iw?OmGD-@Q~($E7Z<PGNAy6(n`3Qmju?R2Z_IWi$;>Z1A8#Z9wJ;kNLO!Y&RK^hh)UoO3P^!MIa6!NW5O2{sT~^i_P&;VTvTgJ@B}(()c7Mpx;Fmg8op-vQ`63b8x(c7%tGi1+*+;~Sbfi2WtszxYiK9tN3VhR91FT3ldp7h>@dReP+I|!T5borj*TwxsnFpSgkuFT6}^uK6ckg1iWK**??!jlvQ|<F?CVGQA~7w4XOdBbM*N-z=)l|dYii|v+#au0a{GoZ7?>k*>cTmJBzu?Y?VL|6N5fZ>hHGyFbH*VG4e3n}vV`zy&Om5wjNVhL3K`=fY6Lhni>$}<9*{LN=A?2pov5DVArqo&EhqxzyJfLx3CMhL&XL(AWpznPp&k}Q2t1}#G=V^X&5{M|;q?fts{+a{wBgo+ssXSA=m_zNw+u|Q*Sbm}%m|t@T-mY!i|uT8NgXb{)8uguyGwY;02qS{Fa33ENG^1+kA2KBfsXRalhnpS`laUMJpF{fcuCpgl}LU8WN3O?+hfD|!teINQtX+}he`Q+797<|flM}DMcUj6MaYxfe^Mx0q`-#}nt}xF!`fAz0UTDy)I4>j?~_~`J1)DZIDKwh{Pjd;;bPBB5iJ)2mK2)~Ww?@aCCiSu($3M1HKOayo*rMr!k1=`1zv?lObbFlTZsE-9KW8H$jS>{cOW>RP@=+cA=a_<y=C$yU(^Bg&qso+AzH5{;6DE4A*eF-F?|AIxZkn2*RWA*)=zWKwsmx{T&FhG4#he`z*Uw*4r<#4@YtW_2@Y0kQTL|utM=!p-4puTz1G!;pk}dqcdv|mVnK=)<hA?wI~dPCy6<dlB<19SC5T@(7{S(NO}W{ZuY_e|ZABtfZZT3!R?Jhh$Zab$5piKc8OAc2g3jgt4S{tZ*-X&|X%5?n!o0E(Qqhsxcyyv{(DRRjbi1?jq>U`rfkTC;^}Q69e@Z5+T~eD>qr+}i!W7oh7O#=SOwY}#EY;%5VRZ-e=pK~wvjBlhf5^N>n^jqWeB7J5<93ftdI^p9S+lc*hg8ig<BLv%6Py1Lv1lQ$^7algl+*Z9cC6@Br6GX^1{-&PTKPhXGB3l6>vDh^ae%G&&vm-%6zv!gXhF4{2lZaRsAvnj2HFm;*o4RP6njgNg59R$XcTpyeX9>Mpw|Dnx$^ILS}Uv5Uk<tMWuH4OegMTHD|ZqDNIy~lYZ{qNzDEK}>pJec^4mF4LL2K6U@!r27Xh*MH!7N#F%Ktz5YPMkUFYs1EgN)l>(+RYx1D-#Awd-K7&@LhtQsdu&_?Nd#{H1uTxGh+@^sXYW_8w6yp{Tyk;WK$#?TAlT5EeSTD)EG)JtCA7nB4*Chs+66_93Z7d?%;JgfRd2%$eTD~O1QnWO^(0-+TqrjE{0T!a4jO$X~JTL}xY0bz`s2lL)!?7m*YKjC_8XiMD9pP{xtXOj8IgF~(f5%YZGJ179a4A<9cT63H5<xc7n8RH@*q?gw;3z{=5ZzVYf)1};fYeO3elNn(Jc*zd?D`u*VV7bJq^UU+-<m_rkP<Uf<srv!mAIgef)pm8cNkyf1a-_sk?20As+Sr;yVX3!2Kyfz9oaQzSO+<G8#jO?MR`k~%(usER#qU3yYWbZ*#s5*oO~iD12x^1Su|evN0EVzugAI-%8)5|%g?A=prRxYT05J0kjAYD>x7vM6@bGl$$$nlJW0ItvN&q4sr4IzvP&cdxRr2Ecne9KCN*;1CbDPV`X^L9Pc|^-4b`qoSBsX+t#y{5prtB!&r$1_-rkxuFN=c_aRvp0c%J}mF0T1Z5q2m)NAVb|S_15NU8+d#QkKH)4##dPVx>NsKp%}*vi>BGpx=spTLTrnqfVwCd61D%9u)6qD?pKSRZeXZy**ehli1u)$$l$n_m@Z>VSh!fHR@RZ8Fzk+fC|bUdVjS-pNB^0?ggm?C8Wh-Rn}sW6=&yxVTW@g&JfkPPjNbdiMdI1EQ3C)`C>I*@Sxeug&~qd)OH<|C$t^6bh&mxa@FD=Z7AAR{=#fr2#5c8rI%5c1&da{&gkk<e?ne|lUhm3gG`>{<F3+e-J){T4a)V)z%8WL8lTfM(CyRB61(r|+K~r$c+=uZCJP&OSC&_ee;Ih6IX=bA@Pwq0N6KM@9Ym9)Grm?yrIheY!cITh(0PaL7Yh5~91R-Q**QTEtfmN3^tL&ZaN&X?B!sVgdW+dn++XTpf&qeI+#sH3ItBRpy!ju7IzvyE*D9x1nHk%P&I3@G<P`$g6+CrPoNm?$D<gXh4t#<ut-w5-<ZlGNYXCnD!iK}q+G<~N$7xJYCi`9u>k29dQ3jdH3FdIH^hanldM}8ND7x=yV6z!T<9c^@-seD9a1l}V`M=yPBp8`7d>?l4kX-4S)YHUdCedZwr6`CMVJ=j~c9~%dOe~@e+Ya07vpPOSPwqx(Tg^5ielT0b4lyXR!{VoKgNkQ>aIDrCn0)7IV?^t9(*_+mIC12%?VMc9+e;Z3ix&D_#%qW)4WBwrZ<;^CUyfrr-2D69KF~6$hT7#x`X6Q{fYo)PyJv*6XB~3h3<6~4~&)lKiv5Poa&IzkpghC0u-?NTy8{MAb?5SGTnGlW&6;yLvD03`1E;6SkwNK5)Y^2I${lS`=Pnm15oqhq8M3W!_COO)ulRamuE%@g48Q1iduQ4ToJ0*b5XlFY*#{8yhY}vbBj@OtuI6PBBUArqHh=AM75QxC(JRAf?^Rd=P<78z@;NJxOPB4PrEz(UlxW_t|>8b}~@1*+6$}HNG@{c!M=LE_{m!wa3D6q0dJz9BO=&ZnqTG&t%kfWlB;JnSorZH=NAIZGo=AYS1cjm<m4z*e8W6Qq`87=Jcn+i7$g@Xy?)g~6DlV_^BF*)&gN?CkVRF;LRRD3jOq0(4XoCzu_j>QLBRImc_Z1t5(lQ>G>mF!YS_m)ncn{L~-gh2CgV}Sq{1ZvT^wWAjN<}~v;Bze!Y%O7$(37Q1V)vKhNdtSWUu$jIL3e<jc3RLqg8`U+jIF_bCsim~l#G=a=0^TU~Sm7=3;==Xff?v^{h5B|ZIwW*-?=n_ib`KEU8a{41`7N)xT^}IaOO?ynC`ZV%y_H(xo=LSX3IhZQtcn1K2Rk0iIItOIcW>EZvy-?d7#L}lh~uP_7cgRD;<(|3zCJmLZ32>w!h(X80fM$`Rx`0bLl895L;~_>>SJwneN-C+t?#CPYDk^*?j{UPvouf`I2ydoYtacN1%(v@L#28c5v{7=_k567J3%#mm7X(;;J*>H?ZYo=jH#_X0z|p8V!7M~>3Y9g0x4sy`IAd6*{W4molH_k<#AovY;BQ~NHkN59`y2?k<~NmBs7Q3w(vg3xaBr}xcnU)Pd^$({4BS56FHiEBz@}InT(-kcvt!A??dicUHrMW4mnLVAHHbj)P(RLXk6py-PtSorH?T`>&;Luzh!TmF2CkyA?V!8+T5!?%983@--RDdKIZ*Mj<3(Vcl_60^S81mw_KOc^C~O{1}M`d>-y+|ZN3^XlSbJq{-kYdsF2LK^>b~mRmbetc|bongL$vFyLr^GY4_y#m36b7I<^f{BTj}VDlaBm%fNJL`2Yu?hBs#1rZYhg+HP*=aqA@Cr#+WCmdeoi&n-1wUDA!&Mc<lkcQZ=He%XLQ)F9D8HPc3$#z9>k>;r{B2}MA{X|T?592mp{2Out{Rp61J2lq_cRHt<PoU)YDyCiYxVb4u&Qu+f)4LsVHq-4!ZC%&YvZloVUx{uS96jEO2=QSDQg`4!skmMo<xyyTxz4-;l$tPEZX?i59GfT%5Ql=dZ2~iPrtMW5SH~u`1;UcrOt~n}Hd^TIjlH)N~#&Mzs56pu<L_8>mt~VUU8HXFHp=ufzk;sOHhKmdh)UY@ajsh$eI8FxyQJ<bnQ^x`IDW^j=G|7wMs6dT|8jc2o$(m>;i@}DCWogu^K!Bi>GBCi<@VuNxj>H9sI}t)8SkbxD$g3Eb7aS&CEFRhLhXpT#4x;11B=)XT+q>Fada2FKtwGP;&2Or7&Rp*2P8pYVSO3{MRDf|Z=+a;G-z<0h`mi9~rM5)l%9u6NEE8RNhMlZHx9g8!1H-~3u{rlD0jT=eyXsW+yXvjkzjQh}mr5GrF2uL7>}KnxU)E%%L)H3=>ik)>F4ya_$563)%=SAUyG>k(LxBJhxhNh@wPOZh+1JI&lxHXClS@8a7a+>GAs*$`A;-)Z&e(C?{Or%vE_0}`d#`}5%o(UhWlXcp2cx`EzTP8Aq6~KN1Knjx8>FwUZdJ9NVQl$k`uK1YlF6_=<38P5Z3=3mnIfPriQ8mFv(o7s5i-y&y9~@=^<=C}J5<COIx?&Be(Q96SS-(f7Y;B~kw}FC$%rUb(dU1M)W`O5XfT&%w>1gOZ06a_wrLU<5M53~2W;!4>astx_wCZ5wCjs=M!~@25af|-KTWOEz24nvHMP09`$>qIlYdnoi3D=!cly@rBsxJ+OONDkn%=a(ypVfb-P=l5;%?pNAJiQBmpt_A?ow*SeeYa=Bo2BVi`ytBGGW4m3Ce;7M43n?95|S8urwLug6?U8Uq=L_X_^RY!U2O54mKJ<e;^;AK#M|g6s4g;QH_TJ28xM7A)%o$#i6JOMFK^2Jiq`2C?WxUwrh2lP1!e{2nhn>p=jGMVS+#)3w&};&5x%)Pi6f0dO8poQa$tGb8jN7Y!FzkiQs%dA`!$v>yvVqhc2DGTRVS!!#NwOY&ZFF`uk{<D?O(Cm%UnL5dB#5K($p_GkG?dJj->pi5}d}ANVSbqD!xu3Q<rqbC$Hk*=vPx)(_M%&Tt?&G%k*#%qF!>m+BI`=d-Kt!}u*p{Bc*^=_AM|2>O0y<$rpgHmTdji}dj2FFfth;6X&}R*T!a?<|^~Byoup7pj-4Uk(h5stO#6i)nhvwgL_kBGAZqA`oO4us{=uIL-vBLLox{S}kxm4l0HTHXs2Ihe1WNK*0o%1S|jnP68bo5Y)w)C<h*n3=TDM9L2#PfCqJP9GD7+qXIJ`icLB$7@Cd(5)ThhYwJWTKmY{-KoJ2U4Ilw!i^|XR(08uCNRlKGKkxa`#<~(!ogc~lQwFyT+k@F-W45ZQuF1~#`D-ru;~;g)*|gWW{`R`FWcx5{I^&ftY46=gA9bAB%%U@uRUwM*b7?<gW|pG%n#rb9T_L+>C%2|fQES`ntlM&B)VLV_-c-ZL#t1vW!zgvh;O=Eh0Vz1FW5NRfI6z@j^_gzUs0_Jqx!_1}94MRj!e!jun!n2^0RKiH5yU4!e(y0S<>cz=Hf>S8yK=IIL9!Y9a(Lzp-?RSK=6^|emN;^@m?appQS^paYle(cv4G(ap#;kaQ^KLSOD4%h-IDZ3&uU9mh8OPCO)hDJF3)~@(L=BrfNA<$&dzLhZC%4mzaiJ3T;oQUm6GylRFAJJYsWTqxmMq>SU5|gh>2Q;EgxzQw<I+PtG_<dlb~oLpQ2^Z)6&taO)Oolfz@==CK}bX8qI8=X$>$yTqY(qPEKH(z-+)t)mSX5DYKJGajSSl&RrmWqKGwdmb#qiX~@d%+1Z_W>*M6~eB7#g_w24)doIVh(xN1+W{}X*;9gvE9$Sxb2R37E9Ewa!Q?a0EmX9ZbqIK-82tg%Q=A1Wm22{;|_MCIA>C)ZXDbvR5IcKiB9>3qrxutr$f^<Sq$KIVadynO6E`U(MF=d+6))<wmVxcc_$@DIpaxyPhTwSg>SKGN`3z1r)b4r_g=vAHJ2Av+P^p&i9#u4-a6Hx#Z5RXmd@qj=e67{6h_yHOG2gsNhWQG^N;frPWFIbR)cJt0GAK2rmOG+n6W+QlfY7b-)OSN|?hwLU8KA-srwaz`;Yx2L|Dt6Ca^^|6NgrWZ<kR7pdMh`fUckZ_ZbglaYwNL;*JJ3L!a??HGg+|{BIqt}7Fz|d-0ZI`n1uF;b@UN}3vt-33)&%3Fc>ABv7e9Z$B|Aot{R_kpivdD{3JJUp@{C{yG+0mhws?70<iOAQ9nM>+oC=+3&Yip1+y?Wj&P-t=+4!lGS9>|ZVYf;_Yh2384fP7hw{C3;#`AKHdmKWHpA9kFbJWL5<$dYhKHtBNeaEp+q60;lEx>F&yFx4Q&dn~P+xtp(h)5mz2Ym~$pp!1YZu?PHK0ro?)}RDkfOw1LJ-nlkK{$^)19t*okCXqS&fE)q-3+)6v4<R)w5wPcmB-cD?N~Gl6L7^bx?CPxz<H?m<$_z;Lz)8cY`sJ!%m`{U;vt$CYgP=CKCJZ`#fJcgk*vfJp`6HL5p0q+3@hrgkHb8iRVv<E_+U3G?2G$X(DF4^0)qMSNlsaG<TdT`JA6n!P9a0ch|EhND8qYuO6PO5p`m_RCah2)xE+u2hz9o&*qp3y9iLgORH067s%56yBcbJ?6Q0y<%s*&(1VABAa1}t4DOX;9f|7X7=?+Y?2mpUqjup(*{#q_Zz$0-R1LN&^@{f*)Frq68$EORl(0P0w3se#48U4`ss>0-1bpbAOXo|Vr$T%abNXrd6yET7~s%Lf|jD!Ycc4i@d3m@8v5~nq(b!l)Pfd@STp8|ei=56>6dPrty-3&W&0oeKcCp<x6q=7m(DPmQ2s{$#&9R>C&gD|Zs=09W(8ElGqTO%b>m_%EEP8zA`Ht*6E`X&;@U$oUCi$Ddgeh*M1dTelv;%dQN32;6!cax&XNO!t>RZPdO5{NDjD|ug1k+RIhS6Fa1PCu!DjQ(v534AR{ewaslSz)8=OV26{Vybs@B>!3?p#1!EHoxDVtG%#0WyEfBWhr4r%+3U~Lt9McW-Qq_Q^~8@9ns~)HF=`Wy-4xdvjP_-_qnBG9t==%;lzSjeIoQjSJQ0^JK75qw(Y8Mq6Z09KrDl6fqMWzLoORBEhvJ+Cmq``&rnQYnI&LEm(GIrof;L<_H}ROUa*jG6u$abjiib$7OBaX72A2cGd;qp`jA{)ek3?XELsGJ?ttR6|E{{SL~DP)v8dFGk2tT=0h1>V)@ZYugaw?El0ZNvswB>VvZA9D{GV6g*5Wf^u%cn-EEKz|y0<TB&+GR7&&bLQ?{ZUY@#*@E-n|Smi=I@-KZf^&dZ*r0{5gcy+~*62>=fh>7?3fKn1j|wQzwmDkti)IfV7^tk8N?L*g%rv<B>K4%-;%9QTeDSb|(yQISwxw_IU!2(y&pWg0f3Tpu0u^>@n!R9Kc|SMHCYWDhZLXyWVY%RYT4jj%Q>ugw0pnff?4~XSB=55t-#5xuZI3<~WEv>-yIjpz`f7*z5Y9x0S4oEMRCoAJ!<)fx6sp=IbonXPl{>k6?~@`PtVob}{e;*HmCnx$sO6zvZaE?dUgGD1bUZ%N<NeW;1rgTkn!g96mzt!J|l!e7)pB1W|P@QHG8bsUDP>Zi-|lwE20`JJZvYpfgz^1P&Q-fMTAo--lg~$O9Z@6?3o9BRHfQBf78TWxRQB4)Hox!j3RkcB7A=Z?5gF6b#!prvzhwMU09dPMFdRL{M$M+m_jZpXskpjnF{*C6WWRLXD{pfr&9~0w7%n@?1p2lPLwE?q1T%OyJ{&pcvfcHx?0sjzY<dY~JaNBT+y!K_Bp)*KxS(xXescw}$woc9rgJ@m|*C35R>bn%y&S#luQ5@Z8;n;TAh~mGCjM*-CRgqp4RxR`>NW4D}g4`#lwo`u&0K=+O8Fw0BYE@E#0<<?Xnu9GO&>UzM=kG1{@q6dX*{JO(fMAJEpy!CKcG<^RBCEtxFH@FIu*0llmS<`zZ4>iz>4Wgb_%00?yHaAQa^%FS+eGU)%aT~^X%goehKYisIk^#@B!r?03r>t<%+1K!B%*Aebfia8+L9D_U?l`uOZG}^gZvQV>Kqh+M7k*s`6I_+3aiGo0Ee_&5h5_5-MVAxg4J)>j~fzK$zp&&tL;aCRt1l;JKk8rKx59pLiBwS3^JmJ7<vafMwUE8li<9;dQX(Xzgxh{_xEe;-JdZga@i2|@Kj@5#^#{gU5>Fxv{iTI(=Ppc;oBnWER=67<hQFu<$AUS=f@dS39p_6F@c0hEY>&C5x+R{vlVt9}u)|9r`$fM;*|2m_)fQc=vso<Y^Ne(F$dzPE6t$&N3Vn9JnJ6ww>q}V-MBUs47vSj6;CM>QCix>3DJBY9fP<D_)NJcNJS1YBZ27R)QJPPMj*>cV?5>-tq$bLMVGKlC&z(Wu}#1%d~@Yqf8lg;sT>nsg*q!1=-e1L)`w3XEO2@Nh*_Iz+wK=SwAc>v)n1YI=9;)6;OGI-{0634s}bLD@k)67>H)>q}%bCrU>S&M=LT!9A8h#a?cTmH(yWLvB(GMIo{^{w+Y>!&u}<{{)m7sW$G&~y@;L4o80I!L>dmyniBk&H7ZkBt;e4Ml;LLTN~;z-zPo0uc3NZdi!!&f}mR*uv1<cBc06_cF0<ZnlvKQksrAK>YX(Q|&vfed?}q1PGOP#&rj?#QD~4vNEJW>sDqhtSreJyvP56uwckSxnaES0Mja(IV;>vy(|+$PvpX*FG*Yw`MN1Hh&{qqPVWI1Zo2n?uIrVEuvfpPOy;O)LLlH58twX5>`Dg3V(O$Lp>jQ;Kx*nPJFdXGQ!-wf7{)^Q$fa5bwk-31bYlDmQNW}D>Vtd=3&XDsG&R~A0!TM#wZ&vYMgc36gOlmm;O!~JnB~rFpYYl2U8D+%jrFQBD}V4FDkBOwi{v*Fk2zoHbKC8@05x9+ni=PMn(tgVmNP1x|D(pP-xS;xNo}l&d)D1M6n@JeVqi&hgID>aVsV7M_EOT-FWE{ZsFQY}{uDLrA+Fj1cT+LKTj8Tnt`vMT1O(Bx*^dxrb60%JU?{D+=&3N5pSbJ1g=RB&&9H0$cyT_*Hk#yfeh?^8Am+m$z}VUg@0({tV<^~OV&H=i)bm@4cIJD|)tfScZk&t$z3y5$ZgpP>voEqO{J1^uxd5zvtN@j5ZcTzaPlew@73SeOSw-RcwS?8O>8tb17aB@Ut7iCdjbiIIWaMO(3s5`m-23>~WF|yl<6bOz80MM3Z75)VKdg^kSloex#wa8{U{?-}7&UwTK_@K)j7Tz8_yz~k0l}EAs32az@4x>NM+;)t<#5C5r(T6VQRM{<2xcNSXK7`wbHQH8yM39sd}lkp)@LTaoJ5N)NG3Z0K#VCFbOLiok}0fMArWI-5DR3F<sD(bBJqRTL5yV20xk?9YcX4GmCet6IiEzJmA1<0Ma#duI#|)^CUZ9z8H;pXh;zyB9#92n^d9R)0=PCx0((Bc8v_HljFhliHp!4%RKSnyav@X8D;mgW<s^$jf=Rp4FW{01U^bv3k{&h>hl_m#jb6uZnzLDhV~Pu>r%jj+HgSii+QU<eMnxoStd3K525-2*A*&P|bgv}!qpc7o|L3m*Lg7(Sh!lgb!GW!GtFdKccr%7@`}nCEF{C&cg#-kZMaLW_iTfX@u^GZu_10IlLmabtUB(hFCM&ruFtg)-3^$9}o$){6#&{%RUS;4`t^b+YVE-F2sR8nBqxdfiesbymLdaf+l%8_#RsK%q%GfFsECc5c0V~(>Hbwldp!0l?$bjyN_hU76-5d_}zuN15Jbwm}fg38)jh{mps%ZUVXB^XR$iU?=TepSt<j^ztmHuAv9Vk&FjZrW_+DcqQ$h;*<f*@;VUS$L}g4yJ91=zM2NuuDuVKn|p*pPZH@rQs70lJ<89H9PsoM6|2AJMf(f4+LmkVkmEus|zZPy_GZ?j$AyXp4qbyRea#Vnsis!$*x688Mar9-)H!PTpy5YjS-$CrRH!)=59~MTyN{_V$oML5s3U9D4-+oA73a@r&j<NsxP5lI{d?Wd#z%PFj|wpGgtvk{N+wMmHG>^0Wm9hjrzKrij`L`IAaVpMjPq-JyO^<Hwj<l~FOuYi1b7pbmf8DMF<QSY{v4DL(MARX+=3hxoY*<vX5RQ6l5^aNB2ojpqwj?9}Oe$Fsdz1wnbSx|47&)>TeohS(&ca{L26E5Bcbvj}wJ+H^j^Zh>q1@UTd{H(2KAvoYyrMix<8LWMp*+Tf=jfDWhaoLNn%mA~g<;YYrjXw6gLAV%$>G=!}M>kbj$%Ih{{L~eMq<lw_srvu!{1|J+DU;@Oql^PUM<u~dsN9zy&4X;QqRtwERIW0dYnftW=<m2i7a0xhAu_m4V1qAdZJ)4UQ#EVLHqJ^7;0`U-^0~ih4Kw;WjYris+A)kfmJjW!;0mI1cAwF@E(5Dr66qoxQ<WyE?$8ytO4(C>ep!y|(th;V>gouRDry#0bU$J}|wh7#*M=|2t$EAA@*mYogdWPXQ<Z<(QzYZ_qTIf~+PpLUMRG2v|jG*FS+XuN3ZU};tTIA18h9SewvFXg9G+xi(K0L3-u@9qC$Yus6>j;PlAzzJ-v-89aet$QR9UAe*xpuAs&Cm`j4vOTI0DWp{b|nh@BZf_E=M9|&=I<<2dIAXCClGnCh~WcquU{Cf>FE50C|~PU-ILAq`q7+&{O%3%x;w<voP?^ly{$f99Zo(HHCNn?>vLN30-aM;(0sc4&faLFBDEQOAQ&+ELjbA&2_87Wc+Au(lX}bkKskH7B4=ihYC3@hHD_T167W2&w{04C0;c>p_Ukvvn~2_&1cxG<lM=kcE93d}lYF^|uyi7n<3Q0r_HZ3XWan-%O;Ir^H0Kr-{k94OLnu1^Q~puOU>qtJ^5P7`iKYP2z=slz)gyBY0Y3SdViV&uRH2+e-pnwqNtM2p8M;!gN(;x}YdH`?Kd`rc<qxx;hyRKd`@~7vOe!(aj>AW|IyYw@RNG<bB|JY#rqetlEHcIgkgVpG<qdhJ+CYm3nU{Ph&d%f*;)l9Kc(zz-xCy_l@3-%B;G3+n<?Z!mVHjeLn)ohWIO&I1S-?1H$ZlD5@9pemJfr^5PK|=96!5y4BO(t8s^c}c=I$dNuJ59X#4_af#uWRA($H7$5}w^(ibRN!L{D+WmJ1+oc1VerIj?j5dI|LMXKvEWY<=?x`0CVu3j^*yOfvXgv&B_2Y9eM2nK$ZtakQtQy|Sal8z1I+;<*yoLmqx$C+-2vCMN`WBS{PKFMwOqF#gZlT{ANJV2=4c&BJso4ijTuq;el;?!JF+YF3nRee5oQ!?m`4(%^Jpcm~@!hd@rc;~|eD8JpU~YgS6^CSrC5h|iMtFEO@)5Bmq;vL8clR95YH$ACSj)vPycNnmB5?|D7KefX>0yVZ=PmgGi*$`dvOoVHb7?^cxzlG#Kpv|~RRYl5dYV$-O~{B{9C0|49#bYzCg@%+a~BW^m%v88p?WE~lHxxd9Tb6%o@BA;~tpyv6COao+uL7x8O8m^z$R(Z1Yebi%98ZIyoN25H@OVj1U6Bnq94bj@XVlNeVE<w3+_O&H{A>-*jZiX(TCKzf8&7bnu*HU0^W9;+8(`b>lEsE;dr$J&S5G<QTt8IoGTjHc<%Z6?JyLmM=e%`PC>iIr6lNES(6+c?yzD{FCJYRy_Gn#r5{*}-SO0T)1=dq&Md`AiZD2?^qib+q89Bq}QP>ob>P@eTr8-2=M<|@}eAoq?f_me?Gw;!nG$Eb^?hr^DUb&S9GANvsEx;dZjEcpTukt@U`30cC|!-rJSO2i>J@yy>=UmmGWrqk7x?2Are#X^IH14VEyiMw2E9?9Lt3W*_}i@yQCEUC$lEseA6&8eTlBI8FX>ecq41@<;ZTo_=Z8_p}nsLI&v7T4-Isj@_qp};CIy@%o#*iIqKm}Mm?uvnAY?bZ(4=N}}oJkg7)ICM>WnRzJSbk=%Y9%tbZ?-tqV-S_j<jTGVZg`{41#WI9(Fz7}|3NgU<xv`j&zYO17bd>~21VZ$v1pT0z!Ar-b1|}acAUg+X1&1P5NRC|SCN$&QY1i|G{3d}!rivw5!dVAA|B%TDKnp|KUZrni(0)s6kTXSM1mh9_5$|CWpZlLA{33YLA!U)Jo<^TUn1f64_R=!QryPll+s@C32n`lWQ77b}&EJMtQGC-UCBmB&eRMMIuxGzj3%}LJ9BB#~&N4TW;gSp%_}#@rh5sEK8UvBSYOO>zziG0v$!BvB3W(OwQdBITTV8K0-)4q=GN~GTo*?;*Ln5DBuA~q^d>poZK)f%+;$<{1coqoX@@sx|5BQc|y|N^Cj`g8K?wO`y=u57Gy9pJ&-mE;K4h8R-d6;X`JWxP>bn1r1(C<!fgV%}(Cb8Smq0C>96XFVMxCOt1p;+K9^%`-XQit!S7l?N0Rqgaz=1Bka`a$A<f3Hn;LY&qS50m?rgLozA*HtCl=(@a|>n+H!D2gl8mI(|)S!?UEGs&y`_?Mg&IS{g{X9eTEu8(R^8fj+%?W{q{moE$@Sv+S5?T_&<%o?IKcKKZZ%4>o2EbyU0iY4z|fiZm1BNBhO#n!zekuJn*Ee!@;u{5iNiIsk37L1Xe#x@c-zL0itvG_?i7273S=8;$-I5+G_=D+uJ%3m}s`|B{a=sOS8{E#$+j=#WT*SbGX&4XT`GIk8_LZg&WYf|LKtbWX(f;klw19~?C7_)p6f!uXd>gaDj%ilk>O<kuNd8&MRxQku^_6yO&e-l}ap85b$ELZ^K`XD>eM^e&aqy$1x023snWZczHdRM&}e|IUdY;5W#CfA}Wv}Y{zNYaT*Ke`rsB$G(PA|;X$7#8WIe=Y9ql3!tCh~H!a19WbqyBLO{yU3eXJZ%HZ^qV&|rn7zVCdr@ZttWXdal5$Q@@^v0bU3FO<E<`tf)3sXaj{-wXbegV%uz(mt@M5=y-ML3(1LO<P|H^cMXw@~8@?>t8!p6~9!7;MGt?EyW8R6>$I!=7GK>2-0OFz^zKPQ)UGd|5+FPy6DC_zw)@xP5VYuhm4`%glkE$~)XZ|Ds1OJuHv?>EwH9HmYp;V-BT9x>+sv8z<zE3+0sV29f6=SQZ>3B-tMKh<CQjuJo&Q1F&&ukv~pgUC?Z(F0mHLz|Fv?`y83`?ivfD~_*4y}8`bdYnWD^^Z&U9$bP4IcguD+vftK3CG&a4yRy@=nnKO{FpK?pxNk&OfbqNJxePOB#Z;V4eeK@nXS5_tTmrBL{3HjfX}>)b<F8w6KG3J|!ufp+o@tWai2FhsE;@aD|0c1>Euf2?Q-N%1r12oz}O`%*qmR7vj|eK&JHxIl><jsB}N|vC!;q&Hft|r{&LP5j{#!i#AYz{pY7&Fqr_VDuRU$S^1NcChU~FWe61x5;khSN5}O7ryiQ`ECux3;4t5Ss9`T|1)(_pY=@$<Je!xtCM@65Ycc{swF3$%@N^Lb-&BN^^-!T%9vU_Y8hMyH7uf&OPWfL-F$>7>@v+n9_PSLu8NjbE#Tzb5KU`G4)^_||bcNehS?Q)d5JI4AA5C1p9i=3TTn_{V$cf46v7*<~1k*Xk_37iH5E(a_V<={ek1J<y{kwmtf};1o`8+Atsa@<1>1zV)^lwPqc@+&XXd>lAXu<*T<)pYwp10P75oOojwZkDOLZR%$1hCXp8qr->012rOnOmd{j234jDXNkduIHZqK~wR#l@df~Z2NAd3oE?)xF84D4t-yt>B_i#fiB(_=VG<Jy@aRKgWi)*PH#=SwRIPvogQLBpq2tMZE2}L_=4Zvi~osbIBCL!7J~b_^EdEk;>D}IMblrN2;{vQx(2tA<R8J*#WH9x4@@zPr^%Stmd$b-Vd?<@wql4PywKQ<IGYG><qS<xf(hV)ty>hZdVg~Hd${-rV$zvS&bL5X3#;O<GGoUT-#wMot!f$&vqvh%2e7yp1><$}eJ(WjP-m<n+9z;qvk9yI<zMfwqhN<rkt+x}zN9a3r|@`du5c6+=15yVbvOG-XQa{t{R(TG*-U_q>l_bzlFI9j!UrD|!%jb7>)&Y{T_Xs2iy~|4_HbRDXKc~VC=ydJw%-tx+3XwmXMU$xnhVnwrW;sBKZBz&Rof=tzC?vB9Tki9B;HAs+gEk6&T}M(9ww4y#Sw>@Q@W~1Xb1s3qP{+%_i%k?!-;(qTWd1atJJ3eIGCBI!lk$(+gbdi(EK2|&I@6dt&y!W6|&To81cYxyYb*n_F4el2k)KF2`?JXHI2Wv+j-;C8@e@{AA?(%9vbVgBAfRBl)m~Kc2`A=Ib&lXN-VmZBK#@rd;a0zVHdW86N5<v1U8D!))06`+y*mm>HL4MT>+~X-c=w;21XNy83t1I5@?NGATi<M*aDl#m4KFPt1E{X;0ip~&f%`z5J}Qd_;Uqx=DO*3kPV<hJH$zw&jGI9OqJ_QrKUag+%ya*8w4ijPe@;XzV|EYVT%6b-yX)shcGmbfWPWtRKIDvS%vv7wSw?x5sq~)un~Jpo8%?51SdK&aml7^N<DSA1tMGgF?A-LzmbXwpK52~HY>nkikj(ELHW@df*#gWhjt4~IIZ$o-D1}qfDvyX?L3P1H4tN@#(ftUeh3p3x%1oV)#-6`5F<_}E(5g_8MOc#WUJZiKrv;AXaI>+mVB|>1=Q@Zy_7C6zSefD`!_CYe4`-0Ce#>&`vW&tq=2<hPBRZi)t^herUyq$&&a#a+g+WRhw6-n1DvSQ5Yy?$NzxZ*sIv6H$9v<i(C0QYg%RY&-1%U;;ctyf7}UerJ9r#axorIITj5x_T*{Wp3u>i=k0L3pk;bd>)Ggg#Fj*F6)VNDNbOH^yvolWaZtTA(qOi0{^bRT%9-aOJ6p%arF==$;sK`q>!O_EqF*g7}&zyJ7OeyLKMijX#zApfYXh?ze<X@|LiZRrPx|xQyn-=i0KvAmk78~m|8<l>!$pdG3gya!Kr67J#o_wmTghliC0wsk|*m(qUnWB%-X%@i9>!+At0941RElM|yXiaKRTgGZGYRwM<o2@^%es?59H2hb!H<=OLygvBcaM!aHV`9)A;>$e3YJujfsY0QAo&I>C4AdmuQS+IsoHuIj0*4$mH}=E#uEweaN*=OuaQ{5`THasR=JGkT47&CfJntONlo%P+$&Xo8?T0k4y|S2Q&cOzS#hDEH%d=Bd+8`Z@K<1lgt6g3agCP_;D8srSNrP}2zh|dtb(ND0!i9oY|8&^L^-#fTgQSAwB!S29>3a$Z0=o>AUfHwIBh5m2Lir9oX9G>dNAPmSUAB;`2`F_h9{{KzK&tYB<+1xY8g0*&^@h9?m7-W^s|V$HH0u`sR7L4i^}B+Ye<i4@5j4FIf9RK}5L$u+uQE}oC&OswM-gwvkslxpPUWf^CSIsfC?^R!p{-5=RLBfhGF^s&2)I<#+zX)d%@@;Txe!*9olYi8+hih%+E><tyC@bv8anQL5Y8R%iK$%xYK_L?;sB4Zlqy4PVYn^pUHijXM)J<2hUSa%(}eT<Y+1K)cKNz0W$<?14(1fczoU6dmE)0NlC`=T1oiPx>Y-=bg?gXyXox7r;gb}mX+@Dy786M|+>3u9UlN3{pj3s8GP*)IKn($!`3@W1=@!@1nsh<xa4VR@HXQ$tEe_OOsbPGpuzA(ky!EuiFQ3XHPX|<5r0H;8->Djd&8ry$zCOD&e3?5$7*<zLQF0awN|yq<#S73>E-!1pS^|1wwL8#tYhS0?e-9#dX@!|Xw=)VkWJHWWk}DP6DjLfrhmCe}M7efgU_y`YE$)#J4e#*Xo3J{=E>WsCyywH1L%zmQv%3svX3~pJHFaYp8b)-9)vUx^kBue&(~M_JR=_Ycw&gGw`a)I=2Y#91KNPq%QCI`vkZBNRH~OfN2fIST@i7|AQ73iAm9GT}I3I{oB-O)JCW~8g!8aQ&H7midl_uiZ@JoI-_#*LC!em%?Gq7eVz4u>1Z&%S7D4|M5120}UvBa9gfJ-SW$}+h9G;~s|Ayi`}RvBHOm;aGKMiF*){V0v-BX~M;hE!Ajyx-z(EOcZd^?fI8WjA3@4!a`M<nFcOP(li6ix(%p5ifqtIU}{9_NLae7HAtv75KOdk$0}#LEnfZHvcg=cB*!I3vQSbxNN|0KKnP2*>tcg;L5iwTokC<a=6z<>x;zi`ogG&OXXjcDi-$XD20Ru1q!%Gj%-^vVoLEyID$6y${ie`2n9!I={Fml`pmi|dFDf+sX`9Yn~A(JlW^=*sl@USAAZS^paX?)CI_b1LXBc_fD)dN=}369&euT^T7M0qiP>b_8yVuuzv0|^R`$PA^R}D^!nuUXI=)Oz;9g=j1;;`7Y4x`dQ_{CIW>%?^pTRE4he*+ef@V18)NF{iiv<=CWedNN81Wl<l!yhhR5;37q9QoAEXMh@{*dIrN;s$nI>3{uskf~+`}5ZMhh1!nG=w#c8lEHIbq1}0*8~LpsVL%w>uYqAH7vP&bR+r<eSs9Q$jI%MM({1Z;mZjOU;N%GpBH>{S%k{u&!uX7I8}9gx%_@a4sPTF6}~~v^QmWKoDjgfBVDo_;_w(ZH(?|@qd^>9Hn6MJs#DTke8<Q&MsxI#h;Qbi9~gw6%6``lw9|lhR0@}4sN{QQ_&F@rNHWMW-e$C_zE^8zkrkNFYrK)#$gsp&N30E+MPWqy<KBLj`~!w|jmESd3x?KPO_Kttb&6F(Fq$S)byojs_B4Vkk&G6qRSh@Vl#8rDNuKhZtCd^3w>8vC>e~Z`Km~%lj3QaC2(#T-XD{v~WTm8x5zO|QslAhb3s3A?`}9W|&AT*#g9Bd3+-^!y-?~K9Ey>znKfhR}j19^57`qJq_c#}mdA^>!d+;v>vs75_HxjBk)hw~SwmLmc1Lx9}JH&2)6Yok33#E!EUpe&Gont~^&u;YEJ5eB2`0pcl2u%td)S!01lW}{?V$gh05RzH;NDam^V1)xOrp}pf?J&;P);<=3&aIt)x6f4uC)Uv7y;Vrix(MKmR7|pcBMAkp2{o5y;Jw=6Cb%^m2mh<9tv6wot38Y4Az3nY<fE0<xZ|y3H8JJ(M1$4T_e_yiSt|ZBMmMF-t@gmA-)HOHRKSfMErr>wyI|OR3z;-RmyU`2_u@@_F{#A*q|;P`)>R#WZUe*a0JGRGRVS^AG-fHmX$Xb5dL!MkVh;1uCDe@7RtkI)y4%sYqzT{$dk!&^Bi>|*h5l`xyEcT5!KCFZKMWaNvg2PL?8r2z-n97wMquCv4gi(E>m$FCq0q_I#i7}ph`@sX6EM_7S7up5Pu<Ll8x%fV$dBfwN@Iv$p|7z-S1A8kqV<oY+50xnV2!X@v#zZ+aV}m48KPtd2t$=nHt@`NW~A};g4zyJNwqH0-o<BaqUr<_gro;mX%TFue7C$9KwM9zeN4}iy<0R=r&*2b<F}5&swDR$rZfT`$*rzUJq{g!9qOe7FGB}mE|sy=Q&inbPJoR6;kH5ctbHf#D~h&3ws`*D;mCG&@NQCFD~Ou0+!B%T8S){Kv%VJZ*Lw^T!FT`+w!40!tKEodxzy-HhbwmGb_0)$Iebv+Ws_!(JtO(3s<8Qbjek?;y`?-!T}<_LB01)a&N4L$=yTCqd8UdQrt!Ub_{Ui4hH|RJk%&%B?$0ssgjL8zzl3M5rY2HYacgw1D^?QfsYGVec%zJwu=Y0}-@T=wHZyXS-!l!WZYvObr4!j7w9A9e0HM7MJ%+v*$q*Z=#jgH<9G1A{qdhYzl%5H&&)$_->7uyI=lWYIkLAoC2b?JZ)A?lBj$kXdLYif*8mivsq;3=6o`VTeWu0-(O8Oe<OVW0?zBA)$tZbVl(@FX~s{D$5WfC)#X3DO6r~DxB;CTVlBNX<O+!>-}cR%}b&CfuleoaYjm~MhmVwoBmv`OC}O!L1~$86pag-;6)!(n`C+z4zDGg)WKajx{uGT-lc6RI>rQGDm}htxJ8TXB+g#=qTv&{bPpw>0ETPCYBORyj3fGlbu2NqgIwb<TiSCJAbOYvEzO?tQ0O&sf#7whP{zPQ3~HuInz${Eldv_1J4A1Fgrpyd;rF?Ra^(8ifHgA3Qy;@@Cygm;;hB*r1Cau%$M9hN@?N@hq`o`Iarg8P<C?ygMY}pjw?XnMP)YC?-P|;QZJhpg4x6CB?DNIfTI~Qit~8*+gO>2j-x@_}<D@A*SCM7=jDK+dI~>wZ9_lL;ZCbcYp`84HpSLV0U>tJCH+G0BwNnF+uum4{~zUg{C{M3?y9kWPP92cS4CcT2s=ZQ}N0t2Ejq0>fF6shKjf%8P$o-0E$X{`<KvGRiY#QDr3K-$5b5ljg7MU0z!OMX(V(Ic$3%kt>*k!5ibZO1@apLu4dlKa^nret{jwT5=T;bGT{Cx*93I61mWzP%b=S=5tshhXTXLH41vS3qI!dEl)-gEGjY2UYq#oC9@{#A-Fyv=0TnraS69@7S#ldQG2oQ)oATU|h5kEviSLStD5R`t%h?S$d}N<iQ4~bM7G^b#Qt_MhgV~0rGxG<KZ-<U<dQYDFNUaVAIeGf^Rf%Wa!N9aisEKr;3VS4nr|eMkIe7HB<EVY;^xG-4)`f|b)O~8RZ?R3zvpO@;{vuIq{H1v}X0)l%5-^b8^R4=J`)%d6GMndg>ChFlK4iI0Jrx0U*2T`l0>Gs&zPyUv8i}s1iZ0A$e4`XN!L3GMSaqF6fJB^TMX-$aaayKZBi`1B(CdnLaC;#m`-G5{6dJhGnHc)tNEapHZxnZEJJ&Ef$Sl(FnQK^0w5lEfNZjm<H;P~kLDFRkS=gxqvD2!4D*6!IqFp&BlOy=K&;S-pV0%FvqR9aSturqI-w;U?l%vZ0T9d`rD9$P9H)aS>;D@_<x^w2hb1aefZzrk^@t&9jlX6fGaZl3F4R)e`!dw=gA=G(SKO6-~=KbJafNP8>b?!Hw<qsfIyo2v#Uvy^pORaCBL1{cDxImRG;X%}Tei!6Em65ckJ1COjSHuUAzR=uE9}4n7(Iq%8a!@2lMMGBMLRZyAoK3g>Ak}!~P#_bR&=DYFw{ODP1`}4s>9%3j9pkV9ZZDx%`XmcMRbL>SVf7*0&YnoGs#Ay+8LZi<hj|LDekNp$(a7?I!1(0&aCppNVy<w|Kx&>m2z1Osue=J{(>Di+UavtfSzvq#c6T0Rf8GnL=?k)O|Jztq74X*v`I*AFD7mQ^9RRXvVqBT_39%T4@vJI6?+CFEN<QshUyMe660t%ot36TnVEC|>K~OoC@j<$D>>GR87uZoV-Z!rDAAS~h1O?Xzf;#hc(tkI@*j~LfB+Nqsrc%a1-6y1XgF9DlU?ca&;+lr5#Z&`e#^})$V+{DDk(*9K#`uK0a}Zy9i@(S!t^%vbOB^cS`z6W+mtEgh4#;53e1RJx^A5mr*gR&20%lME(!-W{8~)^}Hc;mZ81{Pzy!qpMYsY4C0=O?khaHj702_$GtVZu~iwfR`VwAliEu5Bt!*#G~Rt1JDtx0vuEkt=}*5ehEnT;hEmjVFeDc2^W7H6cmrhaPTk0uIPp2vspd|vKntd)#uIwfTC&aOGqxx_K-f?*%S_H^-?A>C0pLnBL%+SQMKu+nu}T4)9rG?a3mU5N^s1<c{u0Dspng-X7_j=5Fb_xM_yrH+q+X`b?$UG*$VExjmL$a+aj5+o)3`>t-`=P!9a%6Uoa=hT5`YYvi0GP<vwbBvXPTj>7~08v7h1YaUzs#%==c*QZIc-m5DvXnT`qZb8TRt3l*X*!blv26!@J@&>6dlN%+SG)dl>9{w(gw3fhmT9w?buA<zPZj>4+|t~6>y+-HRU?4({huux>0xv?aS_%>Fl-V=q>2VaIs6=Kbb)9b7(iI4UM&$!4y7gl-4|zu6KaOT+dKnjM?*hXFmz{#D5(}hM#5T6vfdsHkW;H))<t-CD)$Z*A4&NTC!E52=zBph2slMkda%ai%mV`7CX5qneT#<56{3Da>;;I2!KmR_wn1HAN&v;XAh+4oL(pu`K44AtsM%BRyhlc?BM-N!L<awjip+zFK(9o=v7FU2KvX|gJPpZ!0vLbM=2v1A;UnO<bw|iiVlapOFzY?RI<i}~5WeLa-XOgIJ)u0>@_xRA$=|9QRN(g-NE8oUTd(IGiCK^VZti+0TgOxeN$PG?UXFV8?VisPx|+zzoa1g$qzvgCn!tx{y@971B7{Feb-+F$exmlJhxpsSd(?UzVyxh3&c`^;Aoth16B25l_SI>PLE=X!%N{mWY-7v0aae4xg?qRx%46O@tA8m)^rY*8FrCPPc0P-<#di&^CyGxmB&DcPJwZ<pVtjeh!hwMjs?ymmgr`m_miFl^s5MfERZNAQ9u0p)8uoP;i_CA~9x~V-n6ib;;DVVRx<GNXjx8}It>@15J{C8mI|@i&CN6=D0sy$mK(5@lg8lv=1W00?a8@N}<4RL&6%rCTokUYRCt%fjm?C{-^~M*<sWM3wO}Z*o^c8TnUWTP(e4iu0@1%3kk#XJ7N<B<)M&R+};53YZFf{pSMIr#Ei7_GtrY#^2j0mF&BGRNQ3imptjHQ&u-Z4{<z{H~wDA>^0h-dU%RbCr$BS*5gR9Q2AmY(s5?-8JH<ZCfV07PiDC9*T#)V>gqB9G2{<N&l`*cO**r?5UIr1;H&E`eLY1VjX|fr|(iBH;v&BD9Z9DEif_Pb*ubAOB>8@^l)l{1_}?;JkRS03}POZ7kIjnmWPfek1LJ%3?c&{f^9d9vg|v4AJY^^+!rKCO%pPG|Q>8IUA6uPIierP0Q0eYogw;xr7R(*;MHl6uv9w-e+_D@r0n&tB4o`OM#;?yq8o;QSgD9aX``N8PCp@V*L>$b&RSw8Ofd|nqzJmT9vxsoN_v|4mwHBZKJxEg{Q^?>3k2VN*{PBMks(1QY2|dx{egGqq2CYu+2SU4@bAqbLN@Lm>y$unDBC-v)uLyCT0l}*7Pe(r^kco6}ld}j!8J5ezd)+fDIUO19wfj)n}$3fB<kw?xP878;d19IJ+3`wYm*48@2f7xTxO{*d7L`_{X+?hnP`f6$U11FcjxcMO{~7wf(hl0sBX^Tk!HMM?+j7mot|_FLT*uIn|Bgu80T_*v!j??8_UFM5hgKt>AkZ@0oCPCJh}GP;oyk?kuySXoK7s8iaJ4M!;~J7laIU3!ZkjncINu93(_d3R|KhI#QEFLNnZIS;5NSqgK`a<V9iP?(hK5M$thIN{hNyKgww!FzpjZ8lkERQxgoY$18uSzzDaG$B;#j-yIA(b)`+OmY&T_Cv%J`FvZHlER-PlnCcwPeh~?pO#Tle32pSvi071NU9TLBX}yBQ6`^g8dYJcOIJ+;;$5lC0qo_N7uWbYrCWu1TmKD?3Q*xDv+?ViJM;}FqhXFW|fv+ZvZ*6cZ2SL5{2E)_F$#!&(V)w??=NO7)r>xWS!|FxM8uV)8c>GG>9j;e?xm@`?;k@(3B;^l_XBipX)1X3>o&16g*6Uda#L-!SEMxWcqZLL5!L3_cmbE5G!73SuKI>L;EwW0Wu$h73m>c-(aTz~sp)r7Kt|o}BP^B_}LIFMbHkuC7UfjIT;wDMKMT?|<x3ODVlX7egOhI6!*`f3IHAC{oubVw~kUbiJGRh)jLc|bVWHOM!F)?SHjQoVhuc4N)`NE;||4^fvZ0d-hBmLJ!q(7Uo@u?J}K;VOcqj*NGt+sq2<pMoq2+?m-f#F)+eHfIdyIAh#i_qP*ptr2DkNLvF=yR+H7|8-meyLSZM#Z-lP7VE#wm;8059#zx$oh%bvE!oqcD>z>?4=+Zid#aKz#mNEpGi%~_z^9dOPfaytJlV-EspAw9}0t<Cv<oOiyAGT&$EeYSnv2zOjFgv9tf1*KO60IQ<%bWX^9)9E0Xe{)YvlZ?3d$K-E9dnI0v(p0k%6Eo%?|(*Q1-Bwwn2ZtG<>d3deV&$T>chE&gYT)<yQ1LX8k)YkO~gAm288w(rqG42vBe;l!zq|6)c?f!hwc24|g~X}@7LZE`R$BOv5fL#R`tuO0?gZoe?JVR<bd^7vvVx#HBcf~Ll@Ec;zTI$1!4T4!5AJuABjo2Km=S}8fIQY;w=91g5(yc&mh??3~Y)17p;i=<8r69BmQq+3!?Vp>cOg0|FM+&JsuOk7}6l7st?YZTL;g-}8yOoOV4(%Vw2Bq@uOO4K;+k%)sMNnY%;G&=C7U?M@tK^K-IBucT2gA(2pfwTzOW05w&y0cK!+Z8NE2bH#m%V9t(f{;L<11n#&OPX!Rx}4yh`pf+4&V)KdK=8m7fhMT~Wd#@}eLne&Bs*;S;JH<YclleRP1s*XdwYxrXqPN-c<Q_f^hufjmPCL^7*L5pAyaA!$t~Q~VSc@WQ4oJ=FWn1=P>CGvg(1^dD)ap(|K)(D)00$c)r6mp?SMy1|Ixo<Mt8R^J1syO@g=H!6*Xe1i1qB;zp$y^(VNGnmof*G8`J&v<G!f=EIqOom0Oc&g!?j+LRG?8?C5oQryII4kWj{BG!Hb#PbtGT%4$Z!Gi|3x3&VsRDmBBvlHiJb!2jcFTb6QP&f#Mym?M3;V)LMvY2nM=`T-hcYvD&l$T%TFyiz+p$%V}^{&P6@)K<jPA0kf~!ljk`N!+}1eYN8;-a0syyNgL|Zzke7bF+jhO02nlL`|o7NO}M}y|>ivQ1Pv}=WGS?q}C3;iB0E)T$2`_jah(~-QEUQOOzR3G$ghY{IYP|xk_+^i#iE@tFV0n#?oJx7YE>^#Qq2{YfL0AAIN+JEDiuEb(0=o*Njwu<<ip~52zGog?Pqjm*!!SwBlG9rXQvP>U$?ayR~VQ(!O`9DWj`&Pkx;?KMlzOOGO_xdaEVuXT(PHV7B=Q0ZaZzI|rGl06fqOSpI~fn*k6w#{{d1l`ukzXWSGQgj3sR<fLj5|5xrO7!WDu%;myBV*eUmFSmNW2Ut@B0AGd?@9MRt>jKj&cbIhGfQp09M$uAz7sG=aVaaU>cz>q<+XmE4&hkYb4Z{G!lgy^_wFE`E14$f7S1SqP^!BGutqIu8EUZL@fFSmT;wQ8hA~IF+<i7Z-Qz>}GL~7U)bo=*~u)J}9?p^>?ElRWIW~rA$^w}B;?D{+r;u#>)tf1!g*ra0avA|Z#YVx19u|3ZsS{?p7T2xWQC*mInCL2h$T5+Q`ilU{UTva?!_|Ez5A-WcOM$AlUfGj&5<DJQD3!raTV~}a|lzWlA^1~legGJ*E(r(&Amj#W!7O%#8S<fj$Uxu;uHHCpyO{P9=LlMO*YubcQKDD*ANU3acs~n$eSXN-Nf&7q;Abq9M0{|*<U@MH-g4##|6|a+(z@|=)eqIh4+5C@gYhNs=ndYXjo^WP>iRk66y-3HjM5O?Q8Xri~=3sK^V!d-j9d7Ko=Kg%N*<bF?1Mp<=Kji*L&5S6FAHp{Q(XNZiT%LeO+QDIY$4tCv^MJ5mlVD$1Vj}Az-!`$`p>r^5_<w{u-PA>9e;DdDwf#_KR6<}@U?xrhQyyyhO&l|XOnp3V<zt3l2s5DGHvE*Wg-h76(BCJe-0kHCMD7lnT2?Leo&#-9a)4)$xW6%iyOI?v;-XfzuS=k**3?X~2DSWpjM~g#E%gmQd9BX=I_we59z@V={9xl#Mx|Ycwb3jYX;S6tx@?t;V!q0d!q*cnQ{&zu9}D7Ip2fJIMr^=lbLU|X;FOCSU>%R8N}PrTT`UhnnJ_|s5(x+ti1Ar!sIPzo&GgGF?T$gI)b!RzDrw|#`LgdX2hrlNOYN3ZF9KJMc-gwMoI(=2BTXX8gYm3t>qD2*iT$9wKJIw=muQwC4*R%v$38mSHzM-){Ic1{B?s-JW9C*vMMXN)8Zi^c_z!h*rB<bmmZZCBJ@@wzMGn0-%FbghqdhLSk?gBSuARK%aq4=hgV52lY$HbX(cRL^3u2x)-_d^I&la1p%cMem=c~DrB5ejupxfikl+&UJ(~9COJa8l9$fM}tdyE&z!)GY-?{Slixw<FHOyslq1n%(UF~`knuw}QDvc_mG@z=aN4*74!m0pNgV!de0;NBiDI&!IiT^7A)fP+mCkE?iuC{xe0b<};I^mtYQZc_0&5wNOggt)N{?~qdxF;b|FL9s)abJsSbMM^b*zngL<y6Y7z)-BODS2+w8esVNnArhQLyW=1041hEHk&X?izwlZwJ9SW)>DB7y=5Yc2dH%`!pj%tmS4Ux~tlU&-w6YcVu<GD!_S0S$FLei~%Fsel8F?+Q08-u#p(}(*JWv2`1DZa%5FTF6i6BTxvG$lH)$#jgAM{=OFI|DK%`AGv`+JKa2Pdt=V&5aOkI}mXPuv5A?cTbh6PB?%E#C}+BX=65_yjpDq570hRze8?0(=F2ed#E}a@kdRZpy$Af2l`ueu@7U%AtlKk~uYglBYnJvv0!irPXL`^u@GhW?(>cr=_<AQnW<mR8HDu{R99r!fKT>-m*;^e(>a^)=3;v<bV)m;@lIiN|3})t0*~jj$*BwO7W)MI2B``Wf{?D;w|Y<b)U!9>Id41<jD<KcLM76Hp%~Ju2mVa?tFl8wT}p@oK^WOPG7|mD;wQy?KQ_gN1Dj69pvi0`%4oY;ZVv&_6uq5JD;I$uT%p)fb1SUjn~k{4a9%L|Mfvnx$K%&86FdU$TMnjU3ftN04AdL@C1MhbCkHmwj3<)D8)l?5bpD(bg?gCiKHcfy$2LZG#m`{%F+th8N*Re=Z%1J=uyp|04eGxDE#DF`e$3CJ&#V$mrZlNgZQcmtS4s-nR;ftig%kT4~6f#c9H!3UN^xE)2$I}|4|5T%k_+nhl<e}Vpv8-g_CT8cL&PY?GBaB{b0=Xdf`G}rD_!mm?a1xSDG=^uDrjCBJ1PTl^ubqd{4EWO_Y`5gGq6A#IG|hC%>0yz#zGknEJ<7NI|`-PTwCuPmv#>2M?T4(!#HIq>}Lwg(oQ(rA*sZt7P$_Ox1&CDP`!O=&M)MALtPKK=p4hI5&s<iINn+a^6s@!ggbX0V(Uqkczi>y3bKWbRhApe8DcTi6u-krQ#UKuv@sW^p|>BNSzUtXLx><L;MMNS`5TQ$5Vr4nyWW(i@jsk3&sZrq=6<oNlpjV^9C^33@YD_;XCWz+|nh1tEZ_2Q>6w&&ll@lQ$RR|Mqv)u$gZp#A7ri5iSLLCAlH#z&u%T_Sq5Sci&%ZFst=k-wjM6j%F=mWa~0MR|9NQw=hxyR8lW9fgD=PruUkj*C|0=ga4X+gAC9{f9DS*K7p<UXcxx5{a;!`CPbDzFZ53Th@<yG|Q-yg*fO%?hNQEh5HXw12)`XVt#f1_yI<iH>=JoLQB?Z4V-mkYodJv3ynj5f)++&UKuuK3+CqMPe8cT^Fd}o<1m_cm)!e03i!Xi5iS3)*ko8SDImxiJ%MjvdlU{9;UvzPye1H@FC9o(bs0qm79;D%@<BC3KOJ(n9xiM(ikDyHf<qsn<<A(*d=m<r^@hNV-s_uQH94qE2J?8T0NUn<k8)*$d|f`8j_=TE!Kxw&9fmmPG$>uoh+SN(p`zjU~8g2%PT;g3ez@!8CEUQbu5&Zh>I%APFDc%#-xGZ5YKexWK+7z061l!(;u3QdIctTVr^aD|{5XPXY#wd5GJ{BlkzZT|4jFqt8z074yUW0FB#lOr4YvpBN?aM5u(>a57)1cOXg=KMg#GKv94#8GDJ3#KOW#Ee+U!Gu7N_kdj~1l2NvY20#YPtF<ubryN~q9en|#RrVzY-;NS<Tzx-mi3S?|Bgrk-UN(M<36+|8z9B@mO3&_J~W=jrfqc3&Dt>#V==?s=hUZICHWacUIN%6hXtxQCO>F(dl-s#P&tWBrcO*aJoi1Xk8W^2w<%hxZL9^#IZ=yhI=5nDrv-lp6oMP&cV6_Sq=}eTI>r>iCjS^EN+E8q+6^u269nJ-q+`(QhJ2or)4_q;0Do8do-!6|)m0%;sI03c#X{mB@U+O+4&5ulW7Z9UkdPtYAiCb4Qy2ZbDg{8TjTF+9Lp&DMPA4D&E6ADK>(Y|#f8!Q*Ket);U&Ll*L?<mEdX|n48&n>85@fwPX(*B@A2f<>Y$Z4^BtHuQ+l3ua(6DcGAqV*mb!Z4A_9&=$cd|3b307yF5`qh{655+nSxJAlkBTx^U7C7is~ku%Ps)K$P3=oUxnImos=6&)LMvj!)lj{Sn;H6q3LYTK$p4n$Do@9;iV_5j=EE11edS0*9~SX4^=~kPs*wp!|BxD*3&rGcM$Azr_Aa7B{hFi94pATGi`Dmd0Hg9<ODscK2{MZx0JS>g0p&9lB6;8P3LAtFIps^QtN~qN9Y@1WM@|08k<ESffnSdwR(v?+uX}xpmyEB7!*Y)c<SOSENOKtd3`%Z5_#1X<jZrBDb8Z<-05g;h%-2gcxGoc<>{Fu4*Rc2i_`D84Y0}S)@K-|pl%TpLIdNiv{j1rg59H8AXqvtel#ZkhAK=!<1<%~MP|RIHG%+IonQ~qs08(sM;e(Xzv_zVgP!mL%%5yN{gc<ESe~~Iti1Bk}zgSb)fNk!^eUfTE7cj#5HeYW!?OW^Rw1^)s6FSe9L>+2i64*`_jmEJnYbdR6AOJT^hT|h6u7a8!G(*+lf49PCVhwE~>Q?{473im9;`O<p?|ngJvO+Y5sA}OP1i(hKuO2iND;57I5^{h9L0~tG-5JDGlKSbET0kw^#;z{{sCgs%p}?joES`W++iJBWXl;Zcb55g;6L<<04Tq|ePlVD-)V89d4HyXj9Y+&T#~xN<4@+doV>26m5E@5<J^7THTdN@0j{O}LGi&ayW%BTIY2$FH7j3GD$`o@FfY_X`msnTK{ro>IB7|H53gTM-bOFteLo7AWfcRd$J2ma(#fu~NlM-d=Xui`l=Ccp!R(0qY=UTaU?6?eS4K)C`CHIiUg5IVJYQUBPi~~C4@MT6I!-p4=D7)?MOvy%`!HqTDx>48Y{=EK9oBaL~QB(yK8Z_V|=mpR``LI2SG<98e?FEHKS^NRxKd{A$7CtsjXNg7dM^2wgri*P7!<P)Ie8~d#E~}TK(jf*3&1V1nCm2Vz;5=Lq2{EnKknG2&B^31^iKz#ZGmoBIg=ZY-geDKrXAuyn`3BFt_b~g%cz5kA9y+&hr3FWX4eT*BdUT5N6@Z!>S5k_vP8YLe#|$RZnscEkN8_5;F~+%Qamd*Sh!X<CqNH4`D?KEI+*F|ygdSLKcFc{Y^mW@WJfnJ(>o3c#y#gccmxfJG65yekhKlpY38jO+suErU7-3A<K(}<-vIY<4J(dGt1dRxI`|4JrO^`4N)Q3#~1d`@qzJLNz2FgN7=vtZ&wTNW-$FWM4W^#B`kS<q;p)qI2ND~>N{w>@lBI=A|ALJGPo*846wRay+UyK4?tkF`Cu3WabxLp>prWJk8LJiuH@<!npJ<CZ3_xf?3DCHmp@}Ks1^C)lGDFOH|@lapB#Z1?__|Sen=vKJ%Zic3ibaB_9u^-`sadAFNL!zW2Q5fXElLuD*c`B{P@w%wi->r0Q{_k`8fkfZ#iy9NEij>D1km}_HwTyMC|ID&*gu04m3$hhuxGxo6bs19*K`KuLdc>g6Rcl4=O32gyxNxtg1qoQj73WTAWu8Tm`ouF^x;2QO#gb7Cl&K2Sf$YA3@A~6v+5lf+G<pfAzAHD%`~YgY276si2F#FKsj8wLzOIkZPgEEYcXe{777{s_=?YzbP!GiRet{dDwN2TyX;+fOr?8gUBPFk2dVnIoVfKLyf9WB`?9XjvV>&adY%N#CDsF%e&(=Ek7QA+1THQsZB$&0(V*lyZ6*(m*S$#q%@qvGO*oT!cM5g+j|B_C~<B;Xp81P(se8N>=U!=)G{A*R1P|f#(cZ-4RBTFXnI-Z@EP~|S+=;GRz3p?a>!OX9wx}f&cUKMGlpP)nPu{dr6hSB^w=XE}*@xFriwA=UqCl+1zoKV82if5>Zi|uDvAQb)_&aoznSFTI7nN3&p54#O|g6R}8&zEBRMX^}?j5kW2zy)TnRO>U8|L1(TGFt(EqAuHOFqV=&sjQ-%nMsc}(~yV#woRoBAd2t^(k3P^ZtR{6#W2=~bfJ733M2}5_XT%>`W9Ts;r(d*V;v=A4&jUXFlgmRuqo26r=<da$Ov}PY5{#d4XOaYA!~}#V575HKWfb^D4;O`g2AF7irVrUdLH~iH3l?eU$~}w{xZn&%U5Y1mP8`m#9?G@*hCB35IVKX!mC>l8%N&UW_UT?IY~a0C_C$zM>MfCxf;hy{$Y+;U#1Azf<Kd68VBUp!Q>-b!qV>VJvT#M^d&vpZb$7ymm*)gyH=DO#%*(SWmCAV3=$1MmAhxP`Z95jML40VZ}-<RrU`~<xZ2o>V5<IoZBjH;etE)U(x&nJ42iH}6Nf>Il%(yq;eoj>w03wg+rVEtSp1Atjh*NAp(s%RU5d$}K?|uJAXg^*X#E)r8=A%<cahqn?kOkaPm*#Com`;4MfMjO+r4%G_cVx!5<Cc?BgmlXFya#IbldZW#(i_YQ1(zkiOIgUsYn1|6s3lvRE<n?C*{AkN?sYzQO9DZ@3qn|9FGv?2?sfXQRbH%y%V9czb?j4luC|1_om8igHjtTRATiAXuU}{A40|v@egH<Dmj%c-~7gz3b@arS))8$Hq1%bBCb=bn_9v3erq>I^9HTH?-6>nbP^B1s|aL45M&ABZL!dGbsOG3+0fk>WW<w_|9^YW+SG~S^#>v#9dH5SWlr;E=sn9EtpqC_9()MCd&J0n)qE(^b=ur;!hJA8?_&WX_4{j`2NFlH<MgjBzH-{^j<c=SU0WfBNN?svIq8M}_bmDWTDa|d)G6vPnZAZ=*iXErV$|LbLkCT+M>}3Cxl5b@g%R_}#w(AzvmLYrV_vR-I>Z7RvU~;XEq5@?HrMHD&i552&<)AGb%Yt^$^<c5pkST`Cl7oKpP<FT9VVqsumlUe?52JJIN-wA=^lsEMl;{>2?b)odtiD5ywMA^wf548F{{@vj)hWTavNP$P$x>l^1ozc*DB5PbW;ly_n^%SZzSHgo^AElSxl@9VuW8plpo8BjW_Xl%?A9(8-5#%x(ctt|6WR>@Q7)$1gAWP`A>0X^VsQuwMj7S*}yL_#>Iscbb|9N376q9jPcJvBN+DKobnj9)8<?_Jjke;AUR#(5DSl~E(nSMp$uAUbfOip>L-qgp-C+0Ss8u$lShoSoY^+cc6#o8MJWJ`D_P$OkZjjG*mZ(>qY0zc688=|^3@jE@>7P*7hJvR8B8;L!vbDGXeUR2N`=D=I9PeJ=NhCrn#4zhT_C>hoUO`XXvQKf{Z<p)<I#yx^<zE!x{la1{NAM_)-f9tBguo5l}$CbVTO+UV(0JMLi0Zs4gN18<!XVWCQUKuq$Pt)DyBthsY6>HB+Goh8SyaWc%K~bttq`V0{DAZG!Wim?vn6R=!ErLn0JzzK#~1_i>Ep)rIZVWB$$X&{-6jTO&r8LpF$4iNQ$c-`gB0SdMG`=9-$5{p*~0eyXGYr0Ca{UMLlHw0BsCDQK9M`Vt5u8&o%^gGmI#idF;_Sw7QI($Zwq{b|lp?KPf~$xo869czfYz4Qf_Jf>GubmM*+en>bU$ZM)41eW-=}_cbqYw=od_*eV<B<y;7jTfk;D7VqT$Fd-S8;mW8bK+e)+c2(I6-Z9Gjepz#7mSq@54r=&cIL>Ery@V5v-e?9-q}^LI`UPbBnCEl(jy&RS%B(lmu%q0gX={MD>VC(KAR!@}KgU@^Uj|;2kCVcCDaEmVi61orI@@%JMin80@HAAS6)#Xmy7eXy?eyY5fS4l@alO>$h&*0gzYcf>h1j0MLI)Yx7S%l?*y9yT1#zq17lcd8UVanujF5iWUb$H%bALTv(WHisQ*Z%oQRVOC1ONeBTlm=TQ9l*B-#_(?7;PGvFPPyMDA&?Mg{)!9@tJXGSb}qCUj;VdN@?c1ss^NI^%o}kj68&^hgJm4%9n_MsP~oE`0pal@B6QV6<X6cFc)goH8Si061$Ke?hpePDUpV}7m2<Q70b$4#8PYL%qTHoa#599Eu-nAqv-h@_<|XXvauRD^HmPGHzW|k3&}l|VvMH^#o(A*O@Y6ahP#<E>jg3dL*X-59n92pC7>DEh2|A1{3Q82@SHf?Q#3gJl1AX9!yG&c+%EF|UvMJC2`)aPnHu`><ez7L(+prkL8jet;{nkQt+ZaQE)b220dCAhO92*dl{7$)bHnIEe2F8Y*#}G?Y7KV=3f3M=v+e#d*z%VS2>c9w*`n5sgly5Cv|23`B|QTOcP4}Yi2#TIA`!x~j^mu{cRqTCf0R<3{Xx9~g#DaQa+dl(G<8PBOk6JJ``+Zgk`lCKh$2^gw3hz<{?ZK+B0L^f<;$^PS8!hZod56Zx|+w_pS3Tk!M3PQt25Hm8iU{^c*&Q|ybu+?>F@9UD%qc|9;N>sm`aTxTl4Co<{mDz^3Vc$5H#sLSjO1GGHY0yX*KXci(l;5^cbT`(=^(JLS4%28k(|K9@pteACP$8_3V)BZ_h_p{peno@(15O|H-YB9Jg6SOjbZnp8P*Kfl49+<sz*!*yxJ3hgg<7noOv3(Bi+XJ>=LIzMa-wS^7Tjlayv0s-zPN@tVJduZk1q%ZA_iUJ$hr-OlA)1fqwb!Nod^o~o&unl_b^3!~5TLLax8TEhZ5K{$vg%W6N4a*w9UM>eY4oOYX_4=8y3o}?BfB;{vs-`TXw<>>AV?X;WHt~P(ygG>g?*9PBAsXwQ|u#9Ck8yq*<$XfR7^41DAr6ye^3@f<#W*El!dglCJUATPcD-&2xsgIWB&fq9YKNx2mkYO$z@vnD*M`C1me&yJ$_AVB}S!i93!2)f1FlQH@{Ay(vuCBBZ&ismXT67q@aJAVe+KY;b8fPTyq9Bb}W&u*E(SDka3hyi+*{Cka*^Zt;tsJp+XXRKM&wWi%j<T_blEWGE%t1-F<~m_Z@{7dLTs6%pO&^A%yL4|0S_O{msC3)*3IKC3030+x9FPg*@n}4jWa*rJMB&9wh|z<{0_QMkATos!4GW<RNEw3-P@o2CW*ZFqDo{D@3xcHJyy-na$*WqktayeH%s(7<=efuv@#SVkznFT~X8xe^`r_)=Z<<zSjfYeDmEoBdxiNd)(sB?WGh)gmE2Y~#wXIcLtB-)@;UqBygj#VD&+DswAu%zUg)}Jw5ToUJ7<LpOtye+;sQsYa5}*xC+_hI418q|_V?8=QK5?KdEPkQ-+>N2cyku>!g8|7vtgOCq@fp-~ddWl(O62sAaD!Ob&6-{O5bXYs0Gb({<4X83sE{tZ)h{z_Kl}q4%?HyP$1EeRLRwr)m?mj1U6;rDwFAfu^C=S725_>>om;r-sgL#kxOH*1tu*}Vua9Bo5(X}Mw6k*F-@y`H#&|2*XRH*IDB?xIq;+leruJ8GbOYnIhlK{!r^UV5;cv%y<A;JiTM~!=86gBv0k@>ODx}6HLy}P)L2<5*DUu)YCM)WsTObSqtP4f!;nGkEXLcfmZ!Qpr_C6rhbmfERBn8?Ie={x-Y!%n{63KGBd9K^&MZG_1s;|h05Ji#UHu`X3)F&&bk<w{+Yg*Wu8H2f0p?k)`Q2?!|?wT=frdWtLk?;NJb8O^!{86UPXG368N!@s+%(w|f*Rq9`Z!gYP6643|Jvfgf>E}0IS$C4&0rv8s+4beXR84Hi;sOo}n0XVdAv(9hhInj~$j+$|3An|E2nFo8=q<IX!d)@0S&l-y$8!dyjyGgCj8Kt}Fv=uw!8R|RIDlHp)GPwXe4H0)F7Lt%l(p~;$?vf+N>Ox$+%2cqD<<f}6?hCJ(vlIHfTQN45vj`pyd%<5UV6XmYH+J6OuHRXlE__`JvuB(i)udvK?Ay*44Y~YVlnuVWtC_lnh@MO!GnQzS))K)1f^?z#&w^hnH!EEBz<~7bVsf5hC6Sh5+L=^S3z<gGn5ltc}x8=#gR^^52#TZV+cW=R-zW{=Yt;8e0J#&Kt7`kv)@4Qqe!%Zh4AL7RHjFAlCaQve7LF<pF%rT)$U8nNDmzkDwwp5RIXsW=lI1YDogNXYIm5?+wf3;#!mT&rA?%0=rtZM>yotK9e%Qs=Gc*L32T-D5MU|SU(-%BL!;H_KLBEhzU6N0S#ZINK;5i8c@%y2&4a=t3*YS>uY@q8yp1jLx@}xy5(P`rDrpJv3apKw0%{>i>w`;L_5&B*_T{rQOwy5;V<<Jx3ziDNy*ak+72R}jI)kyrXaT@+B)e;adVE5-a3yTDjfs625l!3iQD%h5NX6}H+)>nZn(hh!$v`Y$m0m_Lz*6KL;A%$}wwsDr<189FUzds{x`D$XrAbX46h1pSRt&719b{E*A1s{CM;^9v*MD|ZH_4m=bJc*)X2^xUhx}bs8-ZPa=Gr%ywIfmYk;po@B=PaMKaLBqU3LV*+lU4UYxwMZ+{tXOSw)!Num>o7(yyFI{FB8cPe(|V9UyhoBsWSy@>^N}SYO|b=D%Wn<vQ`a$1_jN-QaQ_aHn~y5u4@@aJ(f1?+O=mH2x!mPH1L&dSpGOA`g^Ra#<%HgzH=;Lz|k#Zb{Zv@G^ZUV>EN?$jAbq_1=dJB5boAEOBl*Bfsgx^tK?wC{QkJGf^)L@#-|#$o1x|6OG_xSKf~Q`L+FDEEDd2=wI;CIz$pQB84g@gbr|$R!?-g-FRxCnNIN$48{kISHfW}Tcdn>OoL>6>q_xxpw)}#fOdz+Pm>AR_o7J7Pi4Qp$H)8rhor{v(Ige#6OriZHFqFMv^GgZCl-+N8zI32g9N7VxlV|;3bQ-a_p;QgU{8JWeigldE(%;xXXI%lm!xXn9!TG0WNYxl=w};Z(2Ud(0Zg-tur6qh*7~+-vH;mOvGbk)IMiNq8YsXt>9<3at+kSDBVpB#_ri-+l7p#VX?A<tY2(Y+;p)$lO2u~4vvU6Ak^-R&`*vE|g2r!Geh~4GmOw3aSiDwV#d*e>VAU?Iw^`E0>s3g4)2_Z^%{+4!P?WQhW|kf9(yT}CwRB&DtsJzb9&~V7_@c%~O7UK#g-07NDacX9`==E`Bq!sOr#o8rc8OY?#3hZ0)lMZS9F_fg^2l6Jrv!wFUVMWMXLI!uNo5`Hd1f`FpUH)0FOq@YxN&<?QiP2vdoVLzSOaXRq-XdoWtN(~ZQzDKvgvZC*ke!=t*&}#hzT8pg*Ho);oA?{HKf+dD+L!7O=H}nrXEuiQq!O2S2o?E(0Z|&?4GB&2tB)Nyv$EafdPc6p?V<66#w1~!FqmJjFdoE(}a@Ita}~ci|u%jS_-2z%ly2`fm#IeC{$q#!`Mq`pgPvp=%E%bBr%l#owRS`B4kc!k#Zh0pkmcc)S$DdE*V7^udU##_*?OwJVC-mG(TKMFaWzuW@{p%g?%K1-EYBi_3A7bKi_e~ycy>28)c*!vLnKNr*EsN!S_BgIxEiU4i?!KF@zWTjxjoXV-~`b^i0=pm%aSaVqW_bj6qiNMbiuQ&z=X0ZM_5T2B=d+)zX%KK5rZ(n+?1A&aTN7H-x}i3Ieog*`y^vx#v_mM`7MOxkB9sGRetGHLAgp!=pPkZQg-&Gc1h59^>rxFvf^g4)%j4S|{DDtAHk0YTp_K^#_>qYtcY%ILVr33H(GI=z>%As!;)(bf>#nAvw!VM6Ph+V%ubw6tU2y*w6!)IbFQ3LYs33!XWye?50?6R@O%ztRu3u|0I@!8gGnkEdtv%ERE3-uhIYev=_N`(mNmY%+V#G(Hcu6`ty>GI4<!zPXS+RalFSGi#~<B&EUq{EOKnr$)zc$sB2A_a4S2d(N9q+DDJ0Zwk`60Q5n&YLs$ODBoV)p8>{s5$2Sxes0_~6>C2dsb4skmH}JSrtv^Hbs2~%uT^}R=?=6WA#m*fWI<%EFfD$x?LrmS|8{hH2Ko#DDvemT6N`t)k&PB-g;*H{0`HsF@zVF@SQ2wgcAbevoh?8p3M-LXZLw5B$=rVlyN*mKyjm-{<kxv{TqBxEaV!o8ld`kYG;vhcOekn`a8}y47MkW!%5)In@NHrBXsPtZ>ID?|{PGf1IgwI*935@VZ4~vxMFf^$(Dpv-v4hfe%Gv5>B=bZH?>L7mAA>xWr5fN+^9in>8hYoSu<&rK`$c`ob^zj0An%9d4F(Ff-q0E+2mp8KVZJI42#}SbL3pbIF1OVmqMDC)915ZSkW{bhaeW>DGDlK#uP1NgGjd>?jV1>QxIB~3B6cJt+`Bf0K9JnW<X6DzQI=hTWj3!D_zHP+(sQ1gtmO{{Se3g{yAs&s1ZLWuyk!AABBQD;*OD*#c=YeJ{q4&tx&Y>-39Vu>!NNRayuB1kBVyLEj)TCMz9Seg1s!wcN-jC{C?r|&wXsCcNr*zIP&u-$ni^ARvzU0~~s4J1D|G5;nBMwEYATrdc1M|tF@c2cLiPkyJFKYK8Il-r$(fYaj(47MXMsPmYnInl0^g=4+Z}LPzVZ$;1C=?=iv@e_o2$pQjiz;4KhGlr9M$(YD%QmCJO+^}nIvD7TXAIk815j~YSfI^B6pe6XO#IUgNq376jFo`p9vuqAfT}*@l;8%j(CtvK0W}^3^jKpl2ocx${S6HsZ`;!84q-4g;1;k3TVV|OGBXJ0doxyz+hRV`e#5<yA%McbGgcQRNIJ1^4-}&fDB{_DI&WJ+ebLwgszc#;cO2*(dPEqcJz*;urE=CFDikE|I~XhL+>WX}@{>AcZWXX!MboUJs-F}w7D}3)laQ_R4}}p(99-?~t~c(Zh#ue4w0<IyBk6v^OdrRF4r|W@=Mh=1lr+YGu#LoIBq+5;&zmw^m`(lA$odvXFB#0i3SI?*$rRhi>nX;Y@)7foy;PV{kb0msc#u4}!6Q&ppe9ye$L<<f8=X@V(V*NQu(h>9%a#V800}Vqf|@`pQd*&M058gvs8W*)_}Gc&wg<@vM&@4>D%t~9GEk?Xs&kfwZ1r&)L+zyOI)%zhFfZe*@n$_^Hb+*{=OS0y@mQs5Ww|pRdUoTr84s8?hE=2}w2X)f5+m5dWSf00ov_6&No#smY0vA)xe(e*PHIta0ziOdxTvUE1jvWdUF9oB24L#OmCuuqlL2@*0q_ZmDia}90rxPF)n4}dLAf$H4D5Kr<?5iIdRFfK4f!zPj{&D#zIM_JWw}R07!>Rep<ip(ABLWYkk0c+wCo5tr5#L7%(=xfM!!t}LWgB$0zeD_*C9gXKfztVL-+l&NZ6DSj+8wTlcwa_gWLWAni0OxPPPRliCmPAhcUBBxrQl>n9+&Exdn<Y_^kI5;x4>D{R+O%9VknITrPYp*7;|Qp6I%*Lhe*X`<asitjo9~%r*k8y9(ea39N=)6_XvqGYNNgBswUsZ~sB6z!(PhW+BX)Nw@}z6Uxg7sop46wcAqYkrAPWUgD$2UzYLFrm>b1KsFOhJ{eCqE!})()(=ty+80R2B2{d<T3KaF;H3&q!+fuFU1JN3(YG&SJU<&!_}px-cDJa^EwFB)D}LuDB;<A}G~DY#7>=c<+xIn`#t4AYl|fFn0(vEpE~Wff2f2h!jAV6TLj)<n1)8(Ogqso6`AdhCgDE!Ul9OiG#F7h$#<dX}g1?iK;_|WZP=o{>Q;juI4{yPRaeW|{EU#H0oscEaFgOZ3v0Me~!Pq>K0HJUa9-SkvfB^Q)7vV`O`13sr9GTh{&CqP9Gv0i=wEB^WAjIqg5>GvhQatX(Rjb~9R$S4oH?DC!06xCZ`;&h((66SHh`RuB^HfK$837CTxGWymL;67AA;>s6#yF_Wr!u2LFJ6;pieK}zY2UPJ0!BR|B`8=IU*kdjuz;9RK*&Kt1eKok7}+YFfY6nl&>Qtj%fvi!2b13VCegP(URZ_8iWkRB5ZaE9Cc*_)AEaV%4r)4wiy?4C7)y?|WyMYgB0y*a|G3>4&hBv$v0;0c!7+<Rm^K!XBN{pQ6gKjH#)C%v8A;uCN63fdVJieJD?K|*?I@?bqg4%vc~>)hDG0?5lY;Fst&gav)cHxlx&NWozj3(hUdHA(hMHZmP?Y=vdo&;EVaN_axofl-0GF@Ba!Q=FAmt`N;AoJ~iXYJh%Uxe9HDRT*iHMDBBtj6$fv+l1II6BY(#<p41N6c;5=<f%?l?)e9k~mc*9rntDD<>gAMCIHT%9O~%9(D?eh`b>ul&HIuMF(<F(3Nm%moulBm2+jv{UDXv<I+*kmfvR2DB4pGBPJ&YoERBVTH6Kvd>sLD}?w^(eGO3a+L9|#x_hW_rRemgySI-L+cl#?4~ddO`wh&Q6C{aBsGR*^$U^N!f12_n~0CSrE5Hy@jnxC<G}_B+a8ME2BKedMzp6t%VBcpnsiF;5>4I~jo^6QIG?>(vqt{es(~YWn!`wwa~dfEL)+r>IA!kq5#G%r8N<g6KI4j`TFctcq@J*bJoqrrYg|yJe5S;2Wibg^I=z+j30D;M#TdYU?jgF_(lMApH|MX~>RT9WdD+zGy;xsU-Q{=2+#BQ`Y0gX?Jc81~sMqiV_gvs;IdD%>CKcMzn?=`XM0>ILVgs^Pd<`OEN|PNs$xCBIJzd;OlEt1b*Jk^hz^8(>q1XruLf10R-wZN2T_^cW<c`Bp!l@?FN=yyC+z8x-A*BvWnK<Nga^~u}Bli+4QCt;zGL(|$t87WeDv}5AMUyfIDj?`kXBxLrjIlU*X&|JKD(>0uBVX~Zfn<pPgHm<*waTrN^*%-NBMJ&-v9X}<yHUevTe8v52@scVDPm|v@EnVCrC#1doTsm7^E-4+t^<w0FnKP9xKKf(Nhbh}C<`O>ZRi-7H@^uNj&*g%m?!7&e=Y=fX!Kp_PLviSAt~bo0Ryfv5faZX4&gW~corR*5D*e4!@h{7)5QOkg^b|Qnya+n69oyeJ7~AQYt-)cF(Wk>GmwSIR4@V<@v*~xqqR!s@=t_j?V^bVAqYS=<F*Ur06wu71r-wme4(^_Hja0*t<qVa0$cw(xnXmV+%qUC-j4yGjA)eE)~>NBSzTw7qk@FY968Z<9PdR)y%Y}v(IApA-ycxb%8p;ryDX)NtO~bTEGVMGxO0N0HP>Yh!n`y?LZ)f<C^5=*T_R)~vnciSkjC_j+gAJ2im}=vZX}al4+_W9(KgeI;^6LN)5&{OnTV7-<qWDf9}`o>$;9Ll^Ug58Ka)_2`Vv722c|a6*9dJPb^3QV(7U;;3c%w<)=8GQhj1m6VG@L^!ibxzG*DjvwxCOjyllxVEe_yuvhe{#3ck!s1reN^vK07zJox8Sf|)n*b5E#7#HR8sF2lZfdhdZ<p6S0a&)x=Vjxjwf=v`W>d{OfxbMX-*X!u`nWCP9yS?#|r<ngk7I26(s?Z5j;alnrWU}OdI({?#P2K*E}=#P>-s!R%+G<r_k?u_+w<Gq~3{8VB7U4(nJAe--D<BgJ4u&_oRavJJoDCHfnzW-WmD#`ZF8R<t&qMTOzI;h#PyWRnpzyL5;m%ON+Ah1P~+)%hA5A=PKhiQtx2d}Yw{%H)P=qDexOo)x6C3W(caAnhVHH;7NmHsBlGg>435Lwk=@hP1eLqs%;m4HBOzEy^CH6%ByV#QR54PIxjncV>YrF3oYUnmPI<)MhkrOUJof+vlW;arGCGf4lw%15Js?|WdZum2V%dZ`bcLs_H2BPsF3tc+bvFm39f!1-*aWJf~d8*B8T5#l@tO!pTu`gn`JcSNz(a{6ZwY;j*`(T5aNUFnXQ?-N!Jk8JG-NQc|TNSL|y>M7-QD_U&)4@KejRDIZQ`CYFqILbk0bBw}s8!50Q7NOB?RPOvlMrtaeMG-DPS7F=88m5_d0QyuzEW6+Zv<X}=ZcuZLaMPMC4Al~XMcTMdKUmQpM<|z)dj=o9=iF&4?m$p7XJ6@xiB#MJ<SSl~B{5T^x{@z;EZ&vy6n^O7ad#XB;pfks=(U_Ig7KA^!S^sAIg0pJcqVU#DWof6`_3b`W(bxo@t*j6va*wLS0C%$(A7b5qt{%JI+SU11eMal9DR&)DdBkfkx2;Oa~{tu2Q=5v*3J)g**rH^B!cnsqm(N$G|Mpz8yvH!_U+Q+z4_?fkDZ~io!RK&1zh2dj4TEt@o46csdh4baOv@42Z@$W#fF7Y5tZ})aI#sYAwJUx5qrn1R=|L_mqkNUO)`j-TvF|Qa+YGW_Enm`8~zwARP>hPhNlOQ%xKpBAY3#<!<2dys|0*GLOpb)n0IXSsMv#Cp}$MD-efzInY>nn0g?TVZ5Z4L%Z*fG&yZ+j$M_waxbW6M;2bfFb;D|=i7di7S*+q*j33@YE-L|whyxqzEQ5q@Rj0fOl?gISvX$^15rLz1QDyZMAfq<%r)>Kw_kJ{8ofO%fG5pXCAGx&?nub>4B#`FCB^2Jg9!;(7!LIckGb-lH#0Bogt!OCe4=-B9V1gQKpK@?XXsJW4RxgZG8%9Q!N~1-OEMHy6hOG*1o&8*qIIluERtSN{^30`3$>=|!1Y)=*ABRXRlb&D(Wu#IpJ>Lkj7?56&(2RFG(o*dKx2$4`*4#5ocNB*rZA;Qsm`1yM<qdb%5#NGzP*BHH4`|Z4A#v@~v?Pax{7ogrP#nD?>g{85xs7O|)N0<O+>hdgxNkMwb3OBzJ;_pE>{@^wEpD0L$VWq|ttHudHz4^6(~^kN7rl)jlCI&hh(jPko;i#3MN`wa(k^-TS!X$x6$ArSxMMl78}@jx%Z`8o&Gd<a{%u^g)^?h~oTXJFFm_p`ILo5Qo>oRZIDG4bF!9%8Wp!ruK-eZX^?jH!s$IDZT_gBj>AlGUX0P|&@ycTEAxf>M9W{^kAefA}2CV{-=PFpe4OI`X%sjXY4chylT3cZTa-<=Rxq#l5zZ@3w$SdT$Kpk{FG)zCI5-9ukvssI_?%A$~LYu+PN~4<uvo%!l21q@Tnx`~+Yvd4*o^YA?8&r7Vc><iHWMQifwFy99I;hjqN}u!bz^1|Epg$=4gMc4LD5Tzj^wGA-LX@Hu5pI;y1xFZy2IW;tT~@mTff*)ZKbOAU3i`7}o>aww+i#yqsl+b9c~T9`O>x+cv%zzUuTyW@u)zSC^M;jcAe24X=;M6;PUruku&KVj^|MWMWv@QuZ4>L&FC00{;)q2ZWJiz<eDw=wA)=lb@ci9xI6E6|)!X^Q!;rT0AzXsD`GCPs`tsbHm`j62H^<1PJXFV<G5Qa`p~Q%<FgHW3sKEcD&LWn``0do7xR^UGE)_>(i^Q&8zDJI=WJHO;LBuE6dO8K@Rp0+Txh%GM8J~rDXD^wuUO-hX_bbHUf5>O6;c=dgdAOhx%7UjxaXk~0n&@WpzZF5{1HG<vn*w=o@*)Cvsl}kRNa~o~2f#;=0>CVPkOCz}0h2c=P-_6o39hrh{E07xAt!@;s8LMEDG{aB0xWdkVa%`a5pyc;Y962uTlLwE@c>JVi4I#q`*x##?Y<*j#@7gT3E$TFgNo2oF!Tv<iX|4ykTO8r6kdXlK%A7n*GQPaW6d;S!34>HJfrwPA8!{ZbuC~jBsKO<vQUN2KnhIjVmA>OWH5OZIjy~1u>7xW_X)i%F4TSJ|Fj&<QJ(*t<?^)AG;@tK3Yw)OV>w^ZBKOjlA)mewl}Sgo*pV(NkOJbRN(uIO1fov-L_R2izA$qfon7-KJ1k?OL7;<xgcuT#DWWEj3x~BB;kQ{GsJTE?_X`FMT+y5+hvJ18pvOVCQ71&-`d?cO2i765VA>a+YIB}sq7sU!$Sd7D4C%c27p?^o&cJM3Bb@>~_F3Tz(1!UReJ;kV_@i@TWaFG-QkZtYaOY$j@JY0goWXL@vfF#`6QH_eoYm=Bsox92T5%CKd@$vt)j4P*4UqY32bp_4BGFouPus-&vf%|tvHg`UPvG?`0P21KG8oX)w=AT@nF{2XcZPo%4Z8JsG@wU-SWtZr;OslX{$j)%n_8CZg%Yr#!8I#qIqA#t3%02x3Y1C*oU#sr^J!%y+UdAbH%S4XlTV4QA+ILO=*Wow(o)3)9q6mRle<htuL(BbH4B;K1i=?3j)9_rF}LL%;{ms;lPVbr<k*X0>?$)DskD>x8aoo5c2;w9`p(C^rXXss>O&S2be{AL5El$U0@RaS(#F?6aRQ9Z1`BP07huaGe&#4?TQFu~C`~VU2ov!vubxKe5VjY)imxZ|MZj{b;ecst2nKqJpRr4jidHJbu69-^vV#Reux386H)STP_zorSSb77_F!#h8Mj(7lR{5l}pJDVmtVc{Dt+os0*~MkUqj%>q+=<;-H3=;BVvK+#@?Ykxwt^LDS`B!J^n{kubx)dPo05ioZuf!Y(9CgIKmv79pH-hf!)O_$g-=VOoiqrR763GblE2&&!xb|u55p4B^1Kv+&Onx6${;Y+1%QH%QCWZ2lVelzdjsxrF;ptiw{#&~JJTu8B2M48MYwYC&`hl>b1iNJ{}nNTkSh5%f93_+y%zBm3mH8K^PhWm;~-W*HpJ~0wu`3SJt@_eddNX4;ZLeGjy74@Pe(LPOC(M|;PAloZP|izh6<6phralfqooYkYPbT%h3(Q>at`u61+5dzm6olR_0N~(k<6X`<xy|>N=CG11$b;b{A?g(yf#^!(4T<+TkZkHsCm_&!M~jHg`~hNca8dT;$wlul(><r!cOaB)-sY^{O&B*|DvYc*%9unj5KgZOCkF0hNmX=HAai1mx<mb3X(yA`}Y~J2yw3wfcLiPu{on1{M9VNFeGt+{v0R4izW)xTxsqFvaxIyDvT3UP&VRo_Uk7fPJwEDQOQ&6T-^L+Lap)TW&1qom&avD4Oult7Vt~qPe4(OFc-k=;FjT(<G&b5<(MnMwxg0ZFGw{IDoZUXD@nDKemek+7U!A^tX<q1xJ?(ZOivXVJ}o%YUMr?-xf=1$8Y$Q;kq8PAg7D-wr~$%NsF%7RSpG;CbZ5><+G9MYiHIooOp0tIPQE#M69y|kFL6x9f7#aU#&Myr!7hcldMeM^*YCU*;aPvFe<)atcoPNf<QSE+y9)#p)`*<?PXaplpHGcNw=?4`jCXE6(2Pa!re}coy=}~Yt(Wy#idioOXoa#R=UoyM%%nCEZvX`3Nf+2m{s$;5H_%2Uh$K94>icbfHe|z-8yv&(JZ{jAN5T(kRS_Ok!B;fz)#7ghKnj%4vZk!#STGY>4`IYgS&U_lklIat2bq$8cq$3oWO%5`dK}&j_8xlgwmzIoSj#&eIv7{&RhK?HRw_w*%mYHy;YF%=Z&!rkd1*D&0-~MbkpJO>!?c2)2M%Bth}V|C!ul>>3r!|e*`;pEwtT{;B^EXYp975%C&(rQN=2E`hUAvs>SC00is=`g9)fl>X+A^d^OukUpGP`y8358P?wa>U-^;3IlFV2a7*_J9)b95B#;LL#>1ggDsm~}7b<46+nT4sFkKP(6HEQ_W2iy0XV0S;<Z!beg4d+_`d1~x2#o8XwTY<?sa(Ob&GlXy(wpHC&wkdHp!UkFI({Ol#)sZ9g5VE~Xu$-#H#I@5nBtw>wOPb>8t;l06k(~vlJ{}#5_KX(FY)6B=Xv9ur_tsKPN3P0^X>R}L2`lOunCT)$d<u=nXO;F8h<GR3+Q=AFX)8Rlt%%s3x7?PHY2W6+($HTg-1-wYSJgk$4l&FQ_aaAMe37Z}_MpIddzPLR5nrfEABn}c49s1DESI{|eY}={@>FV7?}}D@@2Jjl^zc>@Pg`G&p_buKE{+e_L!wkg_f(k}Qy@!-8|@N&dnZ_iSk<w(@N;@M97fD<W>S>4<FxQ%r!6PZcE{4@Vu!xDH*xxevN=bsfyXY2P{|?l?Tij{_p^#V8+BYJ&h)i>%U<+-kJSpi8l2sfyqYBKGGM?@)gG&!DUHLIaWBthR^!B{a^neco^T^4)OcA)KDa2fPmDSW)`Lts%RDQ&GVz4|F9JwANq#>xEKYPVrxsiAAi*pc?p{RXy>;#P9f_gS<P(hBxLqMJP4xwa5Kidh2ib*&<DUp{rA<ND5eKL7hDGX+&+r=M4=as%3Ct81_3bt%OoKM?0-y111U^8VC=dS)S2`$W=0U&WZeIgLb(q^dgkrmUdLX37nMp&J;`b!pX_LON4R1p-rQu)F^z&b1qk`-|+FXO^)fHQF9YJ747a<A0)$2{x|KG@lFN~bO3}XhoKy8tNa6Haf9qluGmn8gU?mZh+j~{hFyR(y02q9{Wi`-JSPCxoU6Zh^8Pm8*y)-~=(>TjSKQ1ck|S6HTcT19VNI?jWN#U%MUnN5JKRjkaB?#kcB!#2e%a<b2eIQv92M8dQ7YN!Oyi&hUigcDi@a9|>{$JlM16|S{h>+W!v`Mx#-hDKH}!Y;A3cCjh8@Tu@dN#DA10<o1eXJ~KsD@<!iM9`RbcMZ)04`Af6-mxIwTO-8^^58`;mm7_f42$ZpW5t054_v518<>;(PBi5n8%QeJ41E0`yg?JOJaVah;W|@J4mcRM7$IgJ(cqG22{>u1O<b-p`8gJt$+#n>H|fFSmydQdwQ8DDtrX2C2GYV`hBgL3)9Tg3brAys{t?p+mgS&G(>m#dp7ad>9Zv94y0;J7DAnX>oPVq|G`Z42sj+k;VY}<<*S`cI3?7zTFok{2(XyR<ptSHEoWOUW!nja>-mL{pn9+1&3!n3{PQ!nHoWO9mRUy3Pzy&@t9?OC?z1-IHi(kTc>#hY*YmSGwq#sWghQsLK8_>Q=RV9e4aqyL+`p|Cvm>>xFwRPAAaCax*hpJilKQ4>AOv+#A$fC>|6+#Y3G+n&JpH*2<42NhtSM>h&pf3gJC&co&hMoP$(8YC>OuQyA{`+(6G;7Jpht*9CPu<d0U*xQXf{2QD=j(1u5|bRe+NAbJJ-Fp=VeO7*wkCg6VC6x)<p%<1Ixys3YR$(7CRt08*Y9}vp*Jhbtb|t1h>2{f%MG9r;e5dQipC9n2Fdjv<Ht*ETp($R$d_t?zXu_18Y_9C*(i&=kHSY507acS+Y%v1+#MaOq<M_Z4J(om)$Lnp?VGtoF7&hTE#=xfXVcZom6~=>oVV9M9Dozn3uF}y&?#$&2tX9P3sNV-Q=|NU3%ApZ-4qm<($k0&)n@>ZE=kuO4MEFY7I&fU*tDhb?&6m&ly8Kc!@WfT_|NjPafJImqyhsHQapHm(s~UZy>;*C{7_`GvOI@umy6tLw@9V7?#-IQ(Pv=fepksPUC6{kqOlb%O91le$34))H&Z5PoBU5=i{J2;N!pEQTt{Hr{lQD4%*`oX+c|VXjxtJh|DzZ<1PMfR^{d9%@u6?9$cRnR*F@v^<@Rvq<AS#FP=qR=DR)P5aiZ)AN2JdEmD5fyEQ|YONRTjoFt=2wU|v9-21qlWw(+}m!LF6SCu%ec(A^t&aSUT9P+=+b9-Y?G8}n764+t^`w!}g_e!kvue*z*jRGbujyHfOzguet<j(1u!Xor{kYSLxm#uDgJM_rdw4fG!gtQlL;?klW%F6y+Zc&UvLQ=i_uFNXI86d`XpT;W7@b;{v=O)qX&cyDe?n7#h@R#}xSlJ|S1_V*=d0@Ko+#R0a`-JIWZm?;*02TG5cYVh)INs|EtXfjw=5AYX%wbMbV_-etM0jG6K^WyRlLB->g+T%4sGk|d~7XEd68ea8^wmCg1izUtzOq%>xt3rfwB(Y6-iS{+sJKKbC#+k=b{s|gqWIK&obXVEoCcG_}fC6?2$VqR~(26$V!2fg2=q?m5Q1XV*4H&F^P|XjT>pIAQQ^jha9R+cX&sjA<I|n|57XxZ=feNq%L}WxsqIR&PL*<j7Rk#o`Fp;<I03-noK8PUsnnZ%Z7<Etg<ob><=lM0Ykmoq8(Vcc?$>|46Uo$^^drTPpm6(7XEmjgDXMU7BEp;{CJPIt3046%BHUN{81G9eD0f4FwN+}&lw$nh8ccZ{7;vA|}!E1S}C^N*lQEEj*L_{Pav<=N+f~u-YRPzFg0Ez&w0L|Mu?{G1<uUXaoZW}V6v)BE{`}@Sq+}5t%imW{^-?i-DTRcr>SA&BJO#+Mp&IgF*<CixR5%+$-wMP8*ub8;2yNawiv7L9*&vvHURJ%3p&ZfwcJAb_)tMfC=o*ql#LE2EMJ{rrimu%*l->x7M^r-WMxyUjzM31@`-VDC9Pa=|K`RD{1uj!5r#W^qmkzemTy}kW5hPb&6?{gnFUN9c&ck-`yW9z4zoNarbPn-L-f8(Z}^J026SUo~MHawsa)y=)uM~05>-QRrg8@9Ig&#hG(Hpb15d7Jh#r}A&M%*SN%M2lv6?N*za?>Fb^Gw1xo%Xa9zs^~0}m_~g-z~P_}bZ}Jol;mz(42uyhbqzz6hqNNZ2ojymCO0<g=}ZekFf5W(YSCdCHs&<3&txvMJkfP=W-VL^LzFswBD{!ApG+C~oJ<x=%8Ey&f?|<2SSfc%<q5k`AY~fybO@MySYrev(CJ+0kaPlEP6TwUPQ`-YU_z7-hM_C~UXRLSp>koSt$1~z23*o4K@bsOVwqIu35C>3fY~%?fH5GUVLpGKySsj4&)#fQ-t?w-->sGVwryeuBOnVDPN)hi(F$YYpps?Aq=3R;$;`_%l`yCZFi#TQ*UIIxJ0)w0KJ8_;kTL<{lqF{7Wl9a!wAov1N<-y+8TYM-Ri@=jiCIu87cAIS9R_fKa5x~EkOLXe1JHvCg$Q=cHn+MyFA&F)ri~6ubS+*NJ1K*O&f{q&rOKEsX|b%0A`%B+vaHa>LY2paEM-FgjO(&Y*!Ev%WUMmBOjOObjF`v=g{i#58#Y5TB9fFODYORfYjOg}4sS4C+*`buf_Y%2+QGc^3$eYO;qyfgB|vx9YNe{Y{1LKQ=>bRj%C|!4Li^`Ppw+545upxslF(Y75&N+sySBlY3WO;ewZk53LbvNPEy8yF(RDMc<{kt69=T$iO|;_~>T{+Ilqs%7ff>*;Y7N+hHd5`UQ1<rM8rU`gS(=@Zb}os85>)+OkMMkN47bMt(Cct!zL(o|c1STTF4P_rAU4vGU9jB>nJ#5M?}Yh5H>KIpz|uH2;_~h_v>`fJ29Xr$QCLUKMC?0;K?KJIe9!a3k7rn{)&o8VPy99&yLWStKEZZ<j<+>*ZjC}XKmusW2B$ST0FAEAdr^2?9x-Cw>@u8ycty<jOsY!rU7$~?%VX(De9$FL=wvXIpI-rx|0#@yU5%rO;XNP<5E#A9{F+k9_dxZR!Bdu@E8JPUn4m)5Fqp7i4BCWnEefOPi%lsyH8D~J3tKi>?2tIT8#YS43dwO8)L`ZWR?XLYrJcpglJOWPGHu3WVJAe6zM|e-2F=bc1C<+kY1UmzO<=Mbdw&xn0kWC9(;Pt47l6FnZA#zOO8|FF{lE31rJKx9W6D<xx^<>D<jD&UZjAFJ^;PI-@-@V{NFEeDOHX5$G93X3xI`y?=|bW3S%m*Othq0sEZjX|4>qq-HnB|#Eqds&N0lDq3*BtGO^$m3DfbXf1+AFf9BrmH?wztF28cBO30a;aD{9WDj_!>KG%vX^@Hm(W85@XrTx&3t+WJ^FwEvkNN2(<!r%|H8?l#&G%6SIXQjw1XIu4bQCd5a3&JVPofGo(54NbAi?C=b5sl-q^!pGc728%2**_#;vT8(I<Z%lUq?m$>_GpzdUH){CmuDvg4I5jc~VNWboaqzxXL^ZPlgzr7>P4CT@N9#O1USvWKqt(hAZK{UzDT?CA*;VH8uG9lBo3M+DZqpt6B+B$2vr6Ilf>j$K=J%g5mS;WQhTp#d$UPyElm_u8ARACY=I0)_pCN#*2wYs@#yK1<5m8zJ`tl~>_1Lmw4)Ufv8OOv2ztYD_E~O_|D8zR=Ist(~MIWLUr)(+kF5*&<Mqu{uzh^MDYvf27=~iX*H5|0i_27lXaKH$i9<m-oRJZR^&zO3PUrAIFYpmW>m8sn*u5&wE&hA<yEdS?<Gs>V_tW`gsypGBd==5v4%BAWKTh?7AW0%I(2Xkd4%&jj&cW4X}R)onQ*o3MzVs@3hi3ury3TNsNozwyQHC(DXQ&{LWpimL7QrqekxsFv)7UKGH1h?XuCfXU|7tTx*l~KRSC?LWe$uPk1W1@l5(@6;IYbjAv_+?q5;4$PVqcLCMCbjQO0e+s;|LwQy+ZCI9WgY57y+~z{%a%WWlWdo`5MNhejl*y}c!sa(4LqCXnxR3y6<90=e*IWMYSdg;=<+_PKMI?j64P<x*h7t+MuOCD2Y*tJ>W}aZYhf!f*=yfBd{^a>49kw3ryWFGqIf!QXB^yOL&E|?<Dx(Kl6f?CKWqX?a@u}N1a06Diw3RJwF6ZR`+3l`E7F{)Jku>}fI85^<E50RZ+&Xed+hxTj0dOh8lr9ZxyNVf?}FqbQ7YcQ*sCwJeYq-9Tb9CI_uJteKnI(cRPG4xa30zz8T<f5VQ8xrYEVtgXz1Kv`M=kE)jwFmB#eG;2OAV~+A-1$`zhrqGPGX;UQlr6B{cgb&~xWsQ_EX;Yp*~@M!~1*aOZ)J?3^elqBc5t%t($bgUBQozXg?$^U8P&Bl*&+49Kz^vyn+&X2qm4*Ca}9cIab56h9q+CJev`{K#m@=;Yr$Sfo``TJ|qs+8^rvULSsF?__>A(In5p$^;a?*k8H{Bi64qb6e0ikx6%vTx;7P8tG`46rh+8nEaY-4X12dr5|^_aE9hlj!NxSGzyw1S>9ICP*5_dc%6B^TJl9^m0KgiPfB+52j`OlCeIplAx7csenksfIe{*4JmFHHikK<z<I^n(x*nl_E^Kv!$i)g}6&S#<S_W~jp_SSn|H&~GhH6Op^X=dwRIv+&-b$!3fPOELLF1c`071~@fNBIO3%FUYl;to1SxS!?6$L}kf894B*|&;449Nt`sEkON3VMh<KM7bQUYGgb`Hk02=BBMlT40k#1=tc|U6R+8dOX6ElbNqXWviA(w}u(Dq3#6rs@M+E!iOs{6zmu{J(s(cLc-sh9X%|wfiG76V8mYId+f+E*jTr5NxRrQ;YAG7d8X`F`4`PO^OW}Q`joQ5W&(u)IP;P2QO64<i~J{u%!wde#w-oaGheX3qqfcnf)cV%75^!@^>j`ur$9zl%zh67?dcb^{Bc;1Hxz^lurI8sSRQ#xjzn5*^YPD~11qK2oVMn#)0(JS0JQ7b+^-eJa6<gbhCG5*%G?Ajn5`fZJUC!p6{yDI1!`p{gBUMR^JetW&e`x(ZG~^j@ZAMMjfv8dGYaqMMQQJ3<5uxn^h6V?qwp^ow)<yCt_ArQu3D94`9m1NhBV!mD$2IM5N+Z$*W9e-;EQR~+FoRmiqjq?OvtBK(OQiA$+Sygrj6k(<|(faAN(IFi)$92G3_=gJ@|9qscDbin%4A}O{-QUg^XJJ!x~(3(y~p~5yP_bBgjCcw~(MV#V484_!Iqu{nMIu-`o&OQ@#gG+#T<ax&V2aKXQ{V1@(Ww@w;jqXN;p?er3_SygOU5o83y8^`V3JYhP25(2h-R{Xlx{Gx+Y|v(xK9(l;PLL7_vclW?D96?g60uj%<iFGY|rmta@nGwbKJ#O?V+uHzzH+F5JPD|pTK3)fzcnGe@Kx$G*?7H3%jz&^whJszBsYzUY?Zr7{dM%|?;i;a*N5e_mpz(PaOuDW5DR2<$Y7eB^|NOw9SF5qd2HK}Hbs6y99>(t-FsA?NTysV#*9F>Fu31f*kn$u=L)bbvqt6~*B6@3EdOiIckRt7>wmD2U)G{7LTf3?Nx^@2gIEj`$JArM9Bi-O=%D2%$}0{We!R6{Lrxp*ZKk$$84c+=&LHP4=Inp!H;6lDtj_(ZnRl%+e1s*s$G99=Tl`C90CYuvQG&V4K1CW!WU)`(G7&m=XvdE+R={=jK{(m$d<aNI7p(!iV1t|NKi#R#SX^F(g0wT_AZ6**c{N;or*X$kBGOqmX4-Rr32V<?o^UrJga;9SkVbROb_hX}p3pYpU&bcE$|((=AN&8ajSU_+di_5cfxcc80K&zFn(`q@LSq{=SpGfe{Jc@`A6cjeJO55(7tB-r*~1`?oI(wa6cBDPi04zsEdL~$OBNHXaCcr<+E?)3P|l{{Wqau>T_PET>=00{|Rtn=Ou@QSAjqcUQWdD)AbQ5bfz;sY0*3s>`#VhJG@V0~B7=ZBt`z$)cN<!T|9Y$as@#oTj_il5`6y0?YEZ6yMGwCuromM*<tASff?atYVfxz(Tu_`c^;6|;9eNXieuCHJc&eI*a{nFZ&FBMat@(x?r5`Jzk=LYEUHQSz2Glwd3sHOEr#Dh}`PJ+VzFp|K}dFxi|O&A8OeYf#b|*$)ave_@I!<i(~$FQ;UhP4WU75B=uLXvzZ8aG<Y=tRPp#eJ9G0&y{e@$<y`HH3^Eq(9`}$8z}LinbcXp#?yD^$3&InWY}YMGDR$Zr#}`q1cR%3TmBB-uMRIv6}}uxLEMt{d`o6m3Uq40?8m1q+4hH%@`X<>pkSb^q6330z@)?JuWb1Jj$eR^u<5iJO<Cq}63#s5Yg!-G*;}NJ=Uj(?H?B2e`@fs=dZ01mS``;6>1Ss-N9g|J3oeCG7_Iyaua_wYJUbaGu`5o&chXcFlSOfSFLNPf<C6w-1UjSl1{cYW-@TrG&HA8;QQ(EpB&IF(@g*s3XmGZAhqw^k)0`Mb_~m!Ux<D8Dg?Yk?6(NA<_PreRrYh?7G7hDT&DF}O3D+qZc)eK>3Tr!M%Epv8a=|0>B(LYKmu?8829o7|_;wjH{Jr^%Y!d3H^sjycpsdVIb<ZDVX2lfa8PhNPc}>uVB_<U`!+{<L+eTq}^b}+JC!^R`UqOToU19&n;Hr@#bi`EgbY~E<)%StX|J)c~-IwoBz79ntEx&pSm9X+G{4{{y(14QLX6L_j!cIt;)c<Ob=omuqEz<{2<C~+B6cXENMx$T7O%^sq>tm`G^JUzl+z)HS=C8+L=2rtwQ(0(~ag0R|O)Al3YcWaZPA*zBtPMIj5_H<M47TKQ4P`yo?2x974o5jS16Z9SZW8KF7R2PdjQ+p=c`~-fU{XgjjdW);dBsGq$Yn8n3zAY>73{>*-hJ%LY!J+{qr%T?ki{H0Bh&_37n7zN#uq-cJfUw&E7@rtqff)^3Bu;)#Hi(P&nl;(!$SxA&T`v%)F(sFRR)Fv?AD;9OPfKp<rq=HwTIh5+DZG<dU4TBFS7dXqEZ~tAMHS{M14Y{Scs1Hr}JTB=F=~{Z|}hBx!Qe;(T<*v?2ToGlCFxj@amTk{0$Icp>|5nDJHX5gqH*5>P#S(Pn8P3snna5_6}4?_)3~Qg_1vz)SRUQ*bK0O+mK?&jbScFA1ZQ97q9XUc^p1uQZbvU?$U=c%4YVb9}c<Nf#`f7g^qyY1T;XT_(%4PU%O7=Xtr>s3?OxOBcmIk#G!L+!+`-bdqk1(osl(CZg8&TXl&8fHfo{HiRyebbcC#teo}Y;piTlosDG?c<vS(-P3&Q+vJ9Q7kU3`D8qocWrl%@(%y4SN(>l2!_LfXg$aov`2#nG{<3z3oKp)*ql>0hAs2h9nr_iwfS`}(%u1vkAS#y>3$XtY|pmrrAM<9J8Q<|}<ztBPdkT#k}QkGZ3ckdc9vKSHKNb=>hr;Ovd!?H!iyKWedn-HF5TacFJMMt$-97MnslDrkFX0(+sleaH==!OqK@Dz%@;Ud`_5&}<lxJU*B$8}9pVFrbBO~8xpfg?5hN(@N7CWS3|L`(N1UI_^X*GW%8q0gcfiHtT-zAU%5ClKvpza{$JG?fUJrU#7A_+f1k3n57{IV`P3LGMO$2jbehW@)%{C5xUj`rhhk2iD6v46<}*ukxkgE0mzK$+4D1*cW7r^Z{J=1KK9tHAuj2h^P%{d*(~y+^ud7UGmFM9!!!4y)W1orESmJ16t_+YA1c30(+5FjjWpU9s#UOB~o_pOfn;XlSD+BL$bf3C<@x90|7q+GXq%zQk3zqARhK3@h=fAq+8HQozw|O;{gSHFiHZZY4X4{jo`B2u|Y#xYPZt)@TgQo*o6a0c<^Al@I;s%=6R#Hne-LAs0y`BDA;zXE-GtEciD-C)7ZBej=CZhFjpmRE}QC(G}v;e?HjYkqVFmTx=JJQEqzW{FZ!iVcv%r8E?}6bYUOaS&vLC!qAWLK45<|u6&hE+c)`MS6X_PZDb-E8h;Xf##>To%?TDZ#)S-<H%7{YwEFHel&vz9RK0bCAeEptd*Y2OhL{mK~NA>9>Rjoic;yaMYf<z_&Y%Ucp_0pKbu~6CBG4rx?(^XiId0c=y`dBC3khY`Ea52S6VzbOeVltYhX__Vs5G<xCq-MC-js>aH(U|at-WLVBy(cDTf@1QO&IV<&L{~%(bcB<sk(hBZp~OdSiwxdwCEx=Zy0*Z~z~iyoir6lj83YvAabnUBh%}vdijVIBMxPTjzW?`~3NV2Qi^+nIfK!2m5y++kfB=>aXM^${2_%5IQ2E|^*nnR+du#=Gd~~Qk4cNT_a{?6)UA{IR2l=~W!=s@T<Lizdf(uZ9*+c_mDjYCWs3<_@VITz49d3n-32&L+0WKz7NF9&P&)6Ge&;X8)CCc|SbD0xv2r{@JUwjT#umBml&*=*AP&iRGWeQAqpSn5S3&Bnj9iwT&(0~ji2y8~L8^-xKLdlZC*w4AANBDfwH~&3mNF$95zhnGo=u^J@r$43hi%fg6jL%NF-(fe56!v$7^T}_I@uPEKl6F5crIY@1m$2#N*FGtgFun)hi_Mh1TXuZ!8}=0G#~Gh9WGVUeKaT8hHs$t?lIKp3Hv4l(<G0iK?@y!qV+`nHq>w71f}+BN`aFsp{qy~(l%h>Lv%mhwOr5?B(MLZT`&;_Mo*$?4H+^S!*zXOeoK$Y4l${|)-<vbGWC|mMkeeH`vGm2~ma^lF9-9N(*)jGvWl5Pz$p0jNJ8j4>vB}h%znij4>FqE7LFYv3H2Qx(?&f#zi1F~2%<r`O%_%8uX3Ff|(=Yk__WvXL@Tg!x0fL)Q9R=+(nqaq9)=)vhq{4-i!3CW11>pgFX>wt^aN3*CTQhak?t{(jHna&eTw}=XLC7yU=q9s+(fNbcY`G5Uzi&t%blKBLYuD^Nl=5pxRU1NH+eG%ne$i1@-3FNtQtL3XRM8J3y9K?$86k`nPvh;_xHv}{Q79U(9aI`iqmiP;A~_G|F}h+$J`(Fy^XX{cT7qI?E+)kfOPfqgUPjo@N$q0vzD1V!31iRg>6)iO{<t3-lv2{3v<vTerSuKHZB5%w7SoP++jEdxJ{l$Yzwi4sU7Db2*`QcB%Co`138B!A`N*!l+S5q>f3P)nz>s>8XL0xj2h|Z3bP&xKJD^Nu<<9-N;Kyo7R%KarefneZNAkg3pNhlluIf*P{HZNrB%F_`E7R(+7286MMi5deId*)G&v~bOk$U7Poq6s@e*W`KNTH-Vy}!G^A5$5dd&>Ww{_~@Rk3I;0LLN<!Kf<OxdB#e7hmjwo?J_?8pA&WGIT?EVCpAPSlO|D1;#`&p^t6ppt?dIfnRG-3<6WHBypbVNE!5lPl`NBp!=QeMxc0g%YGVK0!fJf6VrY2iI`X!~2Pvl>T#v+Q)Rnm`i-PT4tuAafT-{*s!A2h+QvHau$McxIk6y?yF=1W=Od4sYKg6V3&gT&>NWDN<dvCp1L9BrZvSm4->W2w1xL{*jh1igY%eSrbx<#F>=GLSxN$bbfM#{=-axk;<3xwivYZ)L>{BS`yTVebQ!~v1KK_HOiAkas+4^-Lho*TERhw_f{0$ne)S5W57y>IdbDeNX((b-IAy(=CIu)US(Q1P!gJ$lX5&IXjFR?Y^j7Yc*RhDKTNeBd*hY&5nTQR!f{gJBvS*r0koAs>y~0TB3hj!oxIiY2t3*Yr4<6PYwkQrIM!_Yjf6z}V+-TK%}tCKCuum71hFnJS*@CKe1VY-9u_3wVD`O)n`8-s9JjizP2g$Px+jbAE2RpgqZwi6cO$cNkX?54SZlaT6;O!niOxLTy{iSWzal9ieIRp-mX<0H_aUIY`n)ijKOdlCvNoo1D{edy)1^9j#6Iyc=vs<4*XuyWv81mh3#y58pJYE-@gA&{adCN|ih$HKNJd{i(j;r*U<K+Ix|{fBx+XfmG0{EEY@L$?{@&zMu$p2g!pwbcMkrw681?jFnLqNI+DqsujXil@-cVm<qc@mWTwZ9ZRT}t7?}>!lgA^+hC=su)}tT<qoliK>B%yF882&5URR0LYNu~bpW~RMxByiC`p828-+pvVJZ-Yr66h4Wr2jM9!owh5GA765XFKhBBBsxf(a&TAqs63Stt?ovw^O+eHMZ~K!8A%sug0-s#yHS+vr|Zvo0+1neYQ){Aw}xkw)%#+G$6ydMv0sq6!jurb;pv6pfv4TrMCGsDYl0L~7&U(AQO+#a3;I3<RsLTek6RJRXUYZKF1kEW!#>-%12fH*iK6rEVzHVONC5LpkOT%c_am-m^?<o95PR!!AtIL?J4(vj48EjIyrQ;UK+hx4q7L=sXe(^{PPXP*I>@eNdoaiKGjI(r{5|cGwQ$VdkoujMN@q+o=G6OeLY-!%8fxr+Fl@Ibt(wtE(-7`XGr!m1`@aibk?jSi=^(7W=rcs(M<hpn__7uv8#jRimsA>w{v&T3L)p1#8Vh29IjKkB<+C<sl1Qn01TevL?#Nz`&p?4fXT+w5nbp*wrMKDC8&-&ZrtP)mjqgqv9yjC8X~x>HnLZ*RIY#r&abUsEM|6RUj)0t%qt;u^LsY&FDSMh)_is5h@K4o@<xOtqpZGDqXZt-21v_L|BXnt098abR&H#$~G!yD&9s_nD=dMrtVVuB*(?>=RS5D3}z|Npj52gyZxSXJxVU)H)lTBrGD^MQ7#sjwjxFIP7~oeobzl%6WU%)M`O#gP#+eH#Lu$fFX_D_<f;i>JK_j|`^=kV%>vP`jC5^uY-^HBsu$<#S}bee<CRzCL^e#R;T*AG*{9<_ZyK5RSH5*vT`!!Py<NIL{r4&+6-F9_-WI!bwm4Q*Q)juPF*~MK2L}#S+skF5qQGw%yBZ=@z9*gJbB(0?w#PFklP5F!&gL!^4&GFRo$kA)aeYF9y{G$raq@KWud90PZGE;z*g^aG(q%O4noLHV{$LS~Kj`#*`zK%VPsZ)1oGgBCa|lJH@2Vv=qC6FY6L4Zm&pz|F38n}k3aen$gdJ5$)j69l+H7$>ws~}Lp)QXOLN=YcX`9Wc`Bn?|iPV-vTy-fEu!(K&!I?H2X+$SL@MzU-G@8eRm$aFt$Wo}RMar_Qu4SWnG9+we8D(wDct;XP4T*S!&ck~n%Cfi@FW3d$siO#f?y);zL-T1FDC|aBrUNo(1f{)baUF_-h4SB+#KEu(WSc!0@gc&IVegVABD-p)@yN))z>sS7;ISSk3oJYtl{vW|us5l#X*M>CXd0P!<|foimStHsx?sUqtq5sTug%q@hL9R%wU0$oKN_ZJHZ;dk#Xwcfq+kJp1PlxoCRAKluoxy(Bqc4f&Aa)wCcnEisfj|r?ZHZko)>uog_biYhV-}}d1L(>Hd`C1!lm6rGW4y1It!a}L+J6c99dLptjJPGR6KxiEeA&>sU#Bq#~K;JM$Yi8e=KpkpB^Yl(x>tvNzzYBbPkdvRZxiiAjF{9=9=-qRj5iqM7$-gb)!v)jrL^qC<|Kc=Jmemb2akhJeM2qerVdJyWj=QZQEYfqbvz3f@#zzLI5TeQvGmI(L9)TX)ScsP(?w6st^W7YmsLig(TrbP=XCMknhnSoXxWJcXY~X&akh>(GS@_5@&l(<6|5~vIfz&A%DDT;3P|f7P%3!V=H<^HAC->!^BRzoxF+H9d?d9;f+EGNaJiyr=%^>-4jgbdmtUz>es%_$?h_?gj2kvlkGU6b22Af$q!b*7uR9O`QCi(pVG;!n2$R=DkvKI)!;_Q^L(<$nrOFpDCPQ$vgdEheK=9E(K|565sTYw8Ybc}d%;mQ1h7m!z#cphi8j(;#FI5jCS{E~4G}?l+7HoQ>}$F_uSU=sakX~{Ya>;ARD#PS?P^zh5*~~{<yA51fvo3k(0K55NBAx}=IU|35K=R>lgU(0L~2d*VYLk!RD9SO*~LYjBvD7CuI(c>h`5bB1lEWV1dDAI!dh(Yh;(EP%ThpjmFHT|RXtU+TC+qRs+mh$PUex-Y_#FD2<1|J*bN(rkRl-a*;Z?&*^D^TP7xMF?QDm`(9k$+HgcOxBLk_(KmkI?s8VSiV$ik*L!y`wi878*DC2b4P>1GR8?ua}K~a~2!xDuw3$j#EtTU+O*V!!^0RRB{0K-547#tGF1oCh+7z&akPb5ENf(evL5GB+&A&^2q1hEVw%rIm?0SpLWAVB~CYv@lmD~^#k>D-EDzkAyW`|U56o=FDBPd|rZ@GfA1q6AhERvl)P9xc07T;>6NG5o?;QwtCX9a3m8Fo9o&$&_JIKBS4mS87x*LfmO(YUPdPG9HMEO74pHt#TN3^fnIiZl$xxCsx_XdsMc{cPIylRXbg22WW~JA;5?%&c=B=Zm8<f(90>TFA7Uo42-XVvBUTg2q`5;ayjw2Z8nblvo;W0CqMFB?~3c%|94<Pjt*bGn-ns6g%iH2YHK7rlYfGoD?nO9P9}1j82#=t((>(wwaw@1v3Tg%6WN&dhUk**8U>~##WEZ8Gk3dU3rD9D3*DEb(P}KkMNO!w>M@9!te5cm0n554m~e%*s3mwLAB$`p=2jdc&#4cc0{{9+&l=jh!GanlBG>_%gG=-BOyr!Bt8yTV#>TV|?wuusbLNanAKXjUQVj9}@g?%!fV+QRVVmI6mS`XH3%o`ZU77SM`uT&dSm&$+{32RuQ8YUfl9{W4R_X(MrW^~$oxkTQ_y&0dKB_{*YIN4Ir@+iYkZ1XA=NZ5S3L~rX**2`Aw$4Wp)Y0$cqx4+oQ8viMplR_o)AK^OC-2{esC=@j5hKvG%$a?*ran*3aF^Lbk!V)2Ch!EH5Yp^n9Ln&u029KmsJHzLWk2T+)s10S2obmMhKA89ps%KMrnm^!fH*TBi=%kua-cshCp(=}%C{o)dU1J=D8CR>TU=E_SQ%Dz;tlIuU(wi+Sg++HKUUR4p~w>M!I6X$w0D>krs4TykUWroae^$WH)<Csw=8I7IOcM1@?Y@=!y!S}2&K?Mkfb%`+=h8*NdG#+p_}jzhydS=|M0p8NE773xTVfWqigCQSps1ERg8(%E$-5Gsu4egXhX31al4XC-wd&2lQZPI@F~a_L)H(B0A!U4_;%J<Y*{P{>;D2WmXL~xV_;JSK(->>6rtJ*q`U!iUfT=z3WLv}^M=$G%VCk0%|ks3d<!6-#6jq2SvR{pORiKmWP}J~gCLPa$kE$K*d0$@xJ2&+IG}=+ad?kGn!$)wxtI+KB=O`1<K{Ur&nUBIXgr1D5#r*7{7I*tAk_ou^s|7wLd+DSg<TLm$llC^DW|BJtRMfAR^YQE3`%0r-<a^xib3Lm`{O8qD<1b2d`;v*xG7Nn!yHf%r<|j|fCBF!A8IP|@ndIiV`xB>nHSz&q}hY}=%>;^BUzZ%w5|82l1V^=)_sC%&|{{G>DnP&eqAGGH}7CR!?*nz>NCvw>yh#Hk4pM0`888jUBzjmeBpWA-6i=IB<SWE>(a)~JTd1WWC)VR^nuvjE_|U6DK7ZNRXRF#x1y>B;;98=78evxdjD#H&IB_`ArR(QGV;Ri22?oFZYE_Xx~)SaFd$3f{S*-4d(?zublZ9DCfT^_2MxbmtTzn6h2N~g3lrrw-{0+Vi=)hU?Og2SUlORZ=coX5DKFW9FrMnOlQ~jw={U`9EGP7ixe*?^5DzJDMN%ah0p6F8a(;2`bshfBK7i1{GKJ~~>4{=VUJOez*AM>}OAzbMGbHZKZyZi}laxq~MXg;K)J&fz#C9{lt-K;D*4BANjm|=2`y||0MtZ`|Zg<)v-TAuK0S2+h&STwByHp7otM^KUJU)@uM@0em6;}97n1wzUx&%LCR50Q9?Tf7Q1c7465jno%WwZBF)j~ZQ?9&zO)g}l)(mQ!?4&79b7~CVTmOJDVJ`72euE+^D1V5a2RQHwM48|(GFPV?MC_*q2G`?^jah0-yqripQpx~G$wjaQf_&AhIRT-jd^8nDz&kMZa8CGyR`R_AiW!}IKiXa;OEhh39fhG(!Hv1<?1rRP~lnf6j2PxRKe-+4j>5)FV>P0W?Pk9y&UCN~aICkAH59O#anZCjOGf)z1L{~oe&S&dja2Y5P%ZIOk8b`H%tlhEQSI|#_D9kEjlcx!{69`@@0X4Mahb13t<7Xd)!;DqGLax9OP?dDhJoKRv%SWsMtO~0w+e%gL8GJc`rU(iHK&aCIB?2nsTjbJtxU8{q1-_^sq9g9b|1GD+)S1rHZJ+uv33_T$F%QmY-h8CXw<s01=fI!g7WuVRRb<h85Htz)6aQFg%ZJ&gg$A!lG8-JRDkSic#oSe=`9Rk3%`0VSe@2~J)g{EcEU}GI3d!EJ^R#hKwbmm-$<-sjxDy+kMk1((aR>x;g%+!QHqPP35eB|JKPB`0O$Xwj*p4jqk1MJKDmy~j8)@^qTSMds2Zm1Er}pYtRWEar9x<9iQ85a$DK?y+DDJ6EGhM;=15KvecpCRxw8nM@s3?`rX;iZ)MC2zfds+sT%S=y``RI9;_6j>s$4_Lz5Z6+z!_c^sG{`;?F@G$eWS|0Mt+0rTi=0Sbd+cGEao591TJz2bLV=w$rtf6tBv*cI?8-_MBCiclJGZ7z0%};p#0uwmPDLmf9PtWrttI{YZUzS0Y{w)e^w18R@+vCukUni^R|4xSubd(Ae=@+b7Vf(26b3FT3G1*_gYa{^8<Ne-$sJsGp8p4|A_z7CVcP{p`)gon(vMSv|0tmvPP;~<e6~nB?|wNJ`7|^$pAfWopiatlYugGVcNXn&jHcA8b#cK}w{;PJUJFqnjua@cx{B~nvmeT(g^AI5hrSTQCMumRL+ebgUYWYq(O2D^A5PT%R+Fu?n@|VXwx!&A^ig-e+8|PrCiFal!ZhD;dJ9f%5?IM!!K|Bajbsi<!`gc#t9UVRui{IL&9sn@iT7K&<_8fC!H}mj0eewUkdAzL+RSg_(OQD!B>Q|XQX^p~>E)+OL2rL%Su#EUZoz(e2}Ujw0K=h??%TV(afy{iLAj&UtH={6v7$r^d4%`Ds%)!Kg@z8U+&5tsyX7*@Ub2rn)t`}cw%7PK19*lwJ)U0LU=vP1yq(c!8eS@i8M>)RGKLT*NHgAvpdswYkw^5tedyQs-aVM((cPuwv0pQ)3O9sXos)%9OEM3LZ_u?|{(y5;xZO;v7=1jNF>@s`9|F)~VYqYfFU@F*0C^*^kv#+EQ3O>ez);pHtCd}l^U!1$6oxv&ZL$*!e6yX1l*R7+t!Y~OpzrvK2kA>llcn48=LlA%@NXTWu**i<Z;j8ym=hDArzz;@Etgs~Q`wIi;UIV|nX%=lIqQx-!ND*{^4XXVjreyAKwMy6RVE>x2y4uDgK?lZ{)#zNS|=4q%6ODco6mW<K+2m&yA>F7e2qM8vu}7vx=$eiYv&AH;Cp+q2R#ZZMh4!1Mf0t&-r59&5KMX`5|^xx$`HY!bMwMNp<a;{EPNMIEuAJAKn5!-%Khmt-8$sGRRk`uOs3wv_?|<!lAUAnYGN5aZHw$ps@aUg;dmR7_%TUVaw6CeQkVy1yDJ+<npkirq@*UOLyhgz2;gqcxxn1XcaK`qG|SD6;T-!|#$y>cSgEHhX(HsD^|*Tk_^6W$PlKl1I&)QagdxNtXlISB_DG%h$cbBVh*Yg0f1D7xz1Sn`t%lG+7>0t#HSTWpD48n^WzE+))+%hZdOi#jn+@|sJL5s(Ba!~F8{37b!v*k-$&f<Q+yI2cT(q_h(cCJHrtA)Fg#1KF6zVeJZ%zJ<_q5~F@n+-wejB9=>m{c|?xVL$Wd)l&!y2O$({)31+m#&qv|}*n1F*+QO|@AXO*ISmqgJZS{A`M0)J4eP1Jkg9sOQDkRS}!3)ktwGIZ30nA}p)g0xl<rLrsPFzBAi?JR_u*>~E7KP_hD90jvi7QchO-6n%6vR@|*0u!w!^C1^XohX$Dqq&`5@=l;5}ttgtufa2Y<8K8DJKr%r?>C=su_7Py?$yrY_-X*UVxqH$+oK#_Xdyr#yxq`Z6#FX^kfV*@|py>5pE|93A|MsbYmv{692GcNJn6=1TYGWn1o>5&eVUNq1xRF>q^=jN$+>3LMO)k}`u7LbGLVh5j5ujrHLlBJMai492wgsl<#=o>97GNOoO1?<v&3yOun~=mCW#`$b{GbDwh*B^|T=2{1$*g@Wg<y+;Mu@cNOmKoE;97iINuqXZxb{X|${n&L!gebu6ijWy6B8|6<*|nBs-jC|C5OP2AWPY#4(eM_hf2?M@|^7z?#(LSTMo4&p;mx+L9vC)`vm?v;<gl3huK-<7Px!W{12t7sXKMq=MKlfg35VHCKhMmQLiVC01$6BKt!q`wzbzrYrw`AE}!{)$-7B=F>DO8+!1R5>v26L0cO%kx!Bz`fiuY-M@0SSl_q774qM$MX6;HDpsrO%cNQa_k|T`Hde$Lp|M;p?bIeBewvx`d=o^C@aQR^e7$X4Xz#~WszMdJV6rHjrWwc2i$aMTX32}oC*mowFTv3JauoZ$tXiJMA9&g-9h)X4Kdy<e1>=pzoQ2gYzpvn#;0|yRN2QPYX&RU;CUYTWDp9S|P)lbM%eH%#Zm@5PCmR4Ii3MpAS5!$qZ5(GD}=m2Ox1|yvXE4$ZFUt+@v|HDkZ;<#oI`Ux3F7-YeN4b)0mb{&uj_3LkZr^xEPS^qKx!C`vraNr9wtMJO~CaD(~AOAoxjPr&UQh$YjC1660QZ$<=qB1D5Fh;tUA*`NBJ5lzfF3^1mDH|xUEomM;MbUv3%~Q>VQxhTgLxAfJLsv2I@Qu_}%ThyOY792$7#jn6G>#n4#kY!A<1Qr~K0xK$GD|vO2}LBSD-M`9##x?lNn@H-G+^XmYRvy11h5HL`@n>-B7cK0*$_r|;@%&jg4ES6=PL@#z^Ew3uFy&RD7Sx9`#2v>cU=0T8!-Ht=GfA{`phQWYVi=JTu98)*Pw!76i|Lwqz-T_@7tI0+K6<fxTneGjo3Z;V9FcJUh=w(7z-cN;G+8udO*e(iD2}@vlJg?B19>{?k2|raaG~l0@S;=T&f-pv6I|s1%Qu2=fJs_k5{YyXhF<j<%>c_n4tlE&D!w+O3yru(sAO20)z(`i<ThnBk=fea4oEcWuRjm+#iZa-rdfmhM_xa@dT1+zw-vG%&qX!#uf>G&ynZdFVGZi)6amWTZH$v&o`lZ`Z<E^LSjdMPQs{2dhcz*-e<7;N}5P^L}>HFPB*plXDDOIH)_FH8c`s2SnI$`wwf6b@8`FyWYwVbsIn4}7AT8vMK%`E9s3x~4qiQV>Ar>24-SZ5JgNb!@k=A9l^ud4Fo$oUF;=V_BqktM9L3EXlr^!Iif5R^Fc4l!ssSi+>3qnyNmfNdVBY+c_gxxVWy*Q?|NJm$@*SinpJtJmHTh^nhVc?c4Bs$97-WZC<syK8>>@I6oa4VsZ8JvYu9c?#&bZtORBxKh*);7tqf9hbH&ExBmdTU8#omYXpq?ZYeJTT)f`LWOTx~~)11wG8X6HW@ex4$(x};+Z#%+2d=rLS%u?`0)XySPht4nMgA9=0qc<IOx^&&)cU-wEbStB9-eN=+K3xDxGL`LL*>0Qne^o?G#t!}W1PIU#mVMNqJQ-nB!+ZJ4h`nEgyRM1(+9Nxv5*m9E<fHXw|xNhGdSF48pH%%0<Ndx0lPY>DhmT`mE>wq{BDO@0**T3XvVn4SCg2zcqDksrzhc@7JQEZHg1)&nu!~@!Taui>?bv9fSbXKmB%Yx+-nJ^D_Jl7nHkP8kGvO6n+hT`GF3r|NGEJf|Tfd#;ABhg$BBli$MA(N{FlHi8@O>v=N+S)bBQGCcQG+;|mqK5`6;4l=A4AWFcKXZ>_TtT9pU=irxMK0^=F?E;Y>T2i9CM;zD011NYl5$kv!rsOKn_YZKwqcJJZLKe<r_{DghU+P_Q<I3SjbMmM#SShZw+>*mo;aEIByQ_>&CVS|@L_Wfu`kt^!HyWo;u`*?72ZRcP;pMmerqPqPdhX#<(%agLN=Zm=%`1`12rm_1W%Zxo5NCnjW$zwrNpo-=xv4T6`jN%z#-}0CxhR4q0Se8B{fTV7Dtx_M-OXTA*0R-Z3R9x>pN^!?O})*qI3|qRu~b%k_aQ=w7O*P_wgKaN!%kDWMCF}X!x6Dmkp!=R;j1zb6=c8iZfL~R#;dWH4*M(bA`E@cuL<{qiRYkec|>K*~Xo}uOlE7V_;WVNCjCoNupsR<X{`CW-a<uy4Wq=Q_;ucB=X?BED;*>?9B`Vdg#pRv1{W&0XSxwD=4|8WBLi#40xv9^`?Bn%ZeEf^(N}vk<y!NhXMTI<tW+mK|XtD%EC8CBp1Y^GNWAK2{FCd0GJ^e_8Py8z5r_vR7CL{6T&|iD`ewdg-@)0*Nf>*>13E#OYc1g@0|LY29>g9Kl|Vwl!q|yJbfww;B>&h37KC=irpxK1FJ2A?oV}b#!JTt-A$DNN3CB50=QKC%)f7=Iv50i>l=WBHv;D-YIL(2Dx_gHH(Bi1sRPwBXm+nYo%*$+=y~K`U@DN67sJwuIIUifHjr(gU#+J<L!XF%$M*tG$M8!g|8xPk0Awk+PIEJ@RO9;Zk!rfvz)iviwic3oDsbqxggs_L#kguFG8^&E82an!d#B(1rW^$74HTCA(%fnM%GE&}mFfyq(hsPK%4LUKo@%@u?P*Un_2kUo?Vr7wK%_qm{Bia|Z2--C!=kpVDOg2e%O8kJS=Z9M9;a!*$+X5H8?uSOpmd6Z{}*niRdr)P<~e1;OC9YbIjVHe>MMz<bIqQLXW_c|f2x9iGTk$QQ~WyF>F*}S&?-?ops{CtK(>85ugOI-LKz8hYV0a;oQ5{&#Gtd6b@Z;*ISHWo%{xOwJ9zV4{tU)(c#T+jK7+Z4UZ@rJo#3GKdG?2<q4<>rWjC1^B8{A_fhy;6$)9Zb?xhCC1;hX(oOIuw9LPx7tT7*6lDZVeTKj3H_B{_GWI-4ised*oY!c6i`7RM#HKUmSAY2ekbqzZbPy)t*k<Mf>3eJswvH3+g^t&Bmqv<1mCb;7zP;Ym&42~{N<R-9o$)WyuI1%8~*;tjey?^4Px;9fx;zh74Or2(!c+ub(@nVq?FMM?kIFg>txhRPj50kGV!pqjUiX0dM<gFiGYK<wWNC`I4@*%#Pe*`PK=870MV~+4k96q|U1MC*v*G~{)-zoOdvmr=oy)65dUh~IeUViJeq6_Ot6Ak!zK-M=OlGTDW&px0F6_ajF%TR>@qQki>h>i^97V+}cEU=dYn`#vR$hfD;B+<+1-^8GO7fJw%7|gpWAvx4|VOX<d<q&SzS;>EjV=#n}e-!ARhcDKE8wmY26|~6gS6xkYaQnBfB391bNXFa7nx2K^H_s`W6oV5?Mk#wyCZ4pw{1QoQten*1e!7f33Ts-RHL+`I5>%GanybRPhG}HjQFT0jd8mCHX;ckb&2_&C=H^K+Z~jpCVrM{QDSBR4P1%>qgiBwBQm+6-Tu5QOG)Bq@o1ebZGkuE7MoxD|5ufVD<Qke&!q^;Y3)WpqOdEKZ5ndV1E1^LLg3FIS&?k!NoJ&aId^Dp&Htcc9GXchOe3=<4ncp9PUS6$n#aCI%;Dr~|$qv7}-yj#>y(XLrMO0s`n>PZ={yU)c{G6GY+sl6H$etr~91a;d7wNsTQ-{i&Ol>91gVIBpVaT9oi8QHUE@p7j{plzO1A*#VQJ{-6d|<AC1Q@!%OOK&pT5=+n3-q2I+aexqdU01NO<LB}7*!3dFv;27rUlY;&c|Sz1w>vk)nD%-ChLCRvU5n7-7Q3M&msPpjplh9Zbp%S_8@MOo4%I-zD^9$eEUlBzMUKHQTnArVbT1s<#3CX_!1iJp@oN)i#bt{^!W2<gQ_|f#sCZC2J|!p#4e|kelUGheBL0<FOMNE^zx)p?r}`%mPouMj&5^dvI(m<<X!E|FqcSSZ^FK6RU(y~$YY@CpSTA9u>!l{$agJmv!&)b*4V3PLB7G(z@)B_CTl-3v2UeitWy>#!$-S+1clQxup#;k#Ax_yCy)n2qe<4+JWw?(h;Qb0?k(*7|I|1V1QNFfB}$^k?tZ9QE|i&}X}b}YD3}o~L{X)86yMZ>LFWPt^I&G)ND)g3-A^lB{GC5UH6;xq5zQRG9nlrQH^=23$LpJeLDNV5_F$L?r?<PHq+289(mA+{f@yB|X(5jah6Jx%!y{8&BGcM4GR4K+0bu!wLAS!P&WypS0!cKIs=`M3h)g@6bPB75rK~%w9<fd2lE)<#qohWp<CSlZy`%$W;;_DiapVWdLXcAN5c;nes5o-TEOJpraty-<$K*(S@OM<fe+y*UxDutB-*QNA=w;YenG`@<wpVf#NP%<19th~*-2c#KS8UZJn>LwEf%w*Z<=jr@%NE#rj{QnRHbv+|7&LiFg5Y1T;m>blzL4!hIE~~v<<;%uNiX!qChEO0Ow@a#Ic?y`*suo6%Rnqsgf*k!vTXr@IMh-)5zqDI1W(HBC5~V20(qj@cpXqkENzVgZ0QnaWX4n_4{shVxm9R{AF5t?M*kgenEy`q$Yo$c*ghZ*bp>`q4}-)&3K#xoSQ7TM^c<EMW(gdfd?OEfJN;Oiu#o=9R=;aK69L)U;qliDlm5We0TaaPiwn8MFrP$UQ<9$l=QB<n<cl60dLhpLvdg49o1LfbP8ITYHZdyXb~aaE-1Y(YQhPSS{bfnT59TeAnR0Y&tUhx!6s8<sKP(Pk_1xksGKqHacx-VFZv_bf{(h&&O67|KT}2h_B+SH|tB~tXsxqihz(C)j4-D!}*FI^mX8$h=E_hJ$wuJExED_4k^MfCeTd24Dnn@1?qhh(e0haRO7M~yYYty{}*hUatUqi`+A7mf2VUX6JI+JnYFm<LSVJFD4TbS9W)H^~J>!1SC5L$4a$aoC^nymsi(%_16P!pyhr!VT@hUxNY3sge2Iek?9w4MBOMQ8MY%0k4a!|?z^V@*rY6aiZYkqd#*E7<jTcCL`98{irG3)*aGx*R3J4QHu;>`{RnKe64^#_{o=1Wbg;&aH5zDw+Xtjj?zK70(<iX{X#4E_#Dl>%*<}#X?~MkmJ@qsnJ!ZX8a>#u3>_cH9&srof@uzU<rFJ)7QZM0gA3N=fP(YrE)iR>@+P3vf+vx>O_niWrCCA%yrFVnq77|`d2fV8sopW0dKaEts!CU2~dHiN#20Hw`|-dIvG5}-6G>GYU@ZxBm-mJ=$D8nQRLQGI-lCh?0WacppEeEWhR!TYWy`pb%W_x`EV??85vNqk*r3DB)>lnjksZrV-qII`r(EA+?b=1W1o45IA!4gRv=)Yx%&OM0=#ojm%aO3BlL*=;$k%@L;VorAf;~JtE~jE8sFpJfn9T}(leECCFzLODF8|uryB?Qo{5*M8)N5NnJXr5uLYe*9kP-??pXO=jD65F3|}WxwB+lD<wYAZ$EP+t%{Z)#<6^S^TG31DMj8~KOGFqNB_r`#E3fjxNpw)M-MS)(Onn_@OW7$_J!FvqMlOiwvI2OljZ*&a1vKjaL8$B*9lH;3@oL~m@N6q}sT7Ay)HlmDiIl_{<p+0Kib`rtosHOO1-5@*4V6scX+u0D(@T<D0a|@5JGklv11EkSIT6Gh2K0kjc!Bb}oaKIv!m#w#SRuQdH;bSO>i$~<n7{3B)Qo`?GJ+cpD8TTO_uD_G_oyCKXD9r)s~pJtrGg9YKdgU-8gh6`O9cgSKOglYIP&r;U7#L`Er^%jlb7XYNn@ju5%2)G6T6hvHJiV|cFw(Z5bjj`6>cY(0B{F`h2M($*D70qT^nWe5;S?XLU61w#3a{uH3-PF9Xw2E9XtX><5I++>LuE&=nTa=P}<$1v`ivq;lm&H$H%e1l$c+2j<@-tfTbV+mm=hANsGr)Y<E0T6IZP#@&#z#Qg)`^S6D<<KTSyz2juK)eJ}t2tsv2pEwOk{kXhmXye+3Ohoi;us7mf(&M9IY*}{n*7PUFqh>d5Lv|hZ0$$U}4sKwzOQXt={1ybN!fG4m-nFgS+{f`}bu>i2<b3Oy~@)Ec=@xd*i;s-^)CIk|ne60xfI~A=sFmssuK48`zh>aa=;?bc_NPGtBdRR2D?3e@&=%T(kP;5(eFhVz1W)WDf^p*W31BzC!Z$|p91MW~4N`UT-N$HmgaTU++o>qkNpcg_Ff>kzw$C(?ve=E?j&=cpv3o!iGG>ER~EreV6@@z7E*ouVuB}&&ht2^9yDugp=^ue|vKUgje!I6XY^{p~IKX!OOSi2cOSn4kjmTR25jss!ARoVn~H@HC?LW=vJU&HbM05i#0RPIc#>rF*Liv%LOmo(i+LgQPyw!a2Q)fPIBU7~jhDxda+R!g=;Gs(IPKpveAT^jl)F^mZ%;twzcce_D}0Hd&OfziW?xQt2&tmp4-<}_oH&RTZ5AO9nN5B?b$L3ywz;rJ|!NNyY;ln9-HSiS_stTa24V=J5&(J~;(@Dh*ETo%EiR27?0@JlpRS(nZP<LS3Hm`UVC&tYuKNY9J71Pzf3*-oIaEeaeEg_Xge3Jc8DnpzchtOYX}p4Vd4>PcdRgg4y14vpp#r%2yTW^VD$3h!~B6`zQKC350c5$fu+(nco2)({IZNKMOM#G)@9Ya;_cPM$dOT?Nd@P8fov%T)CskX1cdOg#YtdX*Em&=Z@pA0izmu#n_t$hb-BSlNq(-`l@obL><2R*^SJ_Px3Jwcqr=HcN3fzgo_xYg}d48~u|Ld3TfWMv2jZE&3tm%>$2okkIJeckcP@g-SLjnoAWKnD~%gppRlhpn3VMhLppYInLACe{F+`6B*g6_rWPjZ;a1-9Z4Q_!n6#k0ZVJ6SGGzTJ^7>L??721)hTVjLz4MQ!t@S+@_cJTclSu~2NKy;@2=$p4CuSq%onbe<}T(iOqd)4=ajY;NF_9WJoK+DCT!B3&vwNbCE18ZzzX11;V{;K{*0awa;pRDQKCYj;q+$6hr6k><cvx9KJ1vq5Q<<53yo(f^Zoy+_3$m`GqzVK6(mOrCgUw7okk?c+<odc<x{PX&cErnqCoDNGY@KPoo|DjX8+UEC{AZE=SD3zO@af&#T(7!cfSxLZixCX`;K4FQz$!C<;1))>A?r}NZVsusH8Es<ho^rvXBo%G=jBtJ$phNt-Z4Ry3Ayf!#5BGLa8!)9aT7vV!3y1d0kZ_I8A?I`J7crOou+^OUf9;`{%x@A#{Us@>0Ju_SFYI&wM{{t8aKRIl!HSl<MIBhTfloLAh0J(n=OQdAuMZhr`^U2VusBVSPju(1!^6ThGMm?8GXcH%QFF^@N_P`ahVsubWLq$YGtQm|)h@m_7*pxy699qj#8H)d(&tl^^!seIxZsM2u-c!75s2kRedG>)?KLK<!}h^p;vViMJ$8#XuQ7I&P}{D3mb_Y%W{F%L{&zI<Vj#g#l&kgnS(fRzMF$$hF%(91n@exk>bQXG`v{{GOvgwEw1lu=YQ*;jN%l)^8+`tb|S(*R=%OV0ovKKt5d{eK7b9hmtlY!gn}sr~>|ISJ*bJu{*dc-k&Jc&XL`z(3M}sx#>SeSX5>FQ@*mIe6@BlBHRr&iAMO^SBg(c?bjpqNTIxBU0v=TX);vRE!!XLVUdPzHs?@S4*ju|b^(y&rqa?M!1C-5c>(E8{}AAP#GaZV?1Zj+J=Y&}!N}jb$N-9v@)O#KaHY7%xSX$A3_OeO9{93DFem$aE6p`<T5e$xx-C_G-;`Mf;b@%Tk~Cb4#`!2z#Wg0mp42wrh`=7#Qtw;BO$a6!XiT_a9rmf0S6FQ?-tV`(i?rjOe=~xwDd9x8?OqMz<~)OVrut7qhQ{$rrlUq!nz1_^L<O0>cqk84Hpr1+hx0&4zf?%t*OTcI|HjQb{&O^Y?L<TzY5t*sKMi`q;oo+DH(hV+hMuGqSQTu5z@12A6=)pz!!G7ROR6f#Nno9A_XDId<$UJf6VWk3wqR%id%*f)c@;wRnX6^8@1+_vCz213!tWGTn6aAzepbbAs#I(vBQ+h;%OH;fFSuRRc^Ru6RV=OTsXx;o*bVU@i^cQ$YEqLT^Sm*y;P{z8b%zYA8Y17XomXH@(s5#OyuIABGPB<>%j`dB!m=MjuHlSznRDVtXr|&p6RZ81!1_+%sKnYsWK&5HH!Byj-5X;pVEz9Li%`n*6-;SoF&w>~nW5lj%-rv?ck~wQRV03%MAbhWvA>Lq&cNbpT`5|t(o~)^?W@9oAP|4>sU74*82gH`*}4MVi5E$2VrJW}f?^(mES&&=D0KKaB~Xlybz~X=yqY;O4M-;s6mD}WEJF=1?}hcU#vNL>N3{X8xxE^dOcH^b*_Z@k)diBW{^jX;DpEs<uE~rOY=-<YLIG#!;Zc0i9u34w(H#hccsyM7!-7<%fSD061L0LT>{|NPMBUEhq{&J`x~@O&{2PO+2BJpjlovM&6PbEO+lFIG%lu)W9|C6}n)t+Yav(t}_zq1uXOcQ3;y+7HxJ^Kdg-ZDb-Em{e9YWr7%-UUF&cGP-V+Cb`fmSKi3}}@clc72IuQ36s7oiIuNIPz;$!WLo-?_DXujMkW`bebslWI#j&6OOd9te-2V1uwrk4wHYUJ;!Vjb(cn;>RNh%DUYCF>&V$S=Em9?<`#*p_hw}D#jKk<RfbcDX}{El4Qs9wl7(*zYA89X!Ynl%!+&d;MnA~vC2~f1f_YRUa9J2dVtQ2SZ2}9wF6?m`Xzh=g%Nyx`JV+#Z5v3i2SuqOJVa3^Xh8pE4rL!;-y4A6%LgX~TFH$({sy_$rNFFssGGih8pKPvP^N0VE7HZ0_&@B`tsrHwQ!eU*Bg@O2G<6^bG|FK67l!l0c{TI<mMYwBh>j$BM+4E&Av=)8$43oJ;Vp`Nq;X3mY2moa-^6_zKze})0!_q`3SLpc6Vep-Gl-pbX%gRc0{coUi~jng8Uv}`angC-QP!84{Nq?c(vgh>{)RMMkF|*i<y`u>KC}@IvqaR6p_9YCtH<}OyQb?oZz96ot=}AGcZjCEme8FY0)RKSKzhri&;SpC=Aw|9hu0I;fF4oc@+eWHE)4m`gO<sJQ1hVE7Q*D8#n5yuE$R3fAO5rV)-2hxcm;Owv1<ii$_l1RAMln_)2T#|{Cgn)lqQ{<*jzu*c9xsas03c0*e)qPmru;YG)^QkkA+k~6u<X&f`*HRK<l&e$?0{||6O0tX_TX!YcwArRr~62{8cloxvQ)D!^lfsFOJ=HrOkBF5eF^xTe|Bc8mxj7S-r0+fYh4cZ<NGxSDT*fo&Xe^m8Lw$+DaCZ3->%Qd0JBtn2CwhXpC3;wVpT1o-SeaoS4Z$tTVHy6sW~x?hUWifG$J_WFn4-A7@5u!6)2zjGPNg@pnbZnO6+*lWa2kMR$a7*W&xM)a@)JUTEJALjI?Lnp@yo_}EhQT>gYf{Q%OSEt}g27eH`q?B545`HG%KX1-SpDVUT`V7Jy}NAJKHdxqP4N1cB*6)s})I3KbKZ}LbDp`~-aT;2aBRkMF;HPw;O&wvvisQ%rJ4^nV^?o_+z!0^#P37!biIp#s^Bwij1a7TIF=kVcb<0H6#R43cPdGrx`iywxoCB*0cyLK;Oa2n&elvZG)KvNJ|q#8ApMp7wW8gpU%4`(0-#%p!?Qv$W}w;Nh1)`nt&*KU5y;4yuoM}8<;kv@H&)?m5ne@gcOLFaaUsRVM4Cs)Ca(8|ik-X+1{U(p6sRZ6d?5#|VmfWg>QyCeqh3r=q$#KaIL?++9dz-T*``bQu_piWf^Bt2z8Jr9j=8J`wcHVJt5(n}quH`fDvyhLg$F*h6JcdL~A@gFER<v(X**>32KHZKUyeS;AT(U#w}W}8m5LCemud&-?$qI2@Y!(6qwICRmQ<Is%mu$7Evp=T_0*`T^Z_Ohf15DDjm<Yoz|ti56u5or%~k}|!-<BSta4kOu)hhz^e_fj7RNl@458O966j)2L61Xx15J^O#Vb(RG-gYb6U9*)$l<y34Pm^5sqLNt}|Y@!QW+SO7<Xq~_Q#+yIX+5ULh0onz&$SgKefS~M4O{)5L)e}V_KVzORKPPt+S)cH@TQEO0EfR1Z<B0s|D5kph<Ow*38sE9!BxAv5wn7P`T$|OLut+<FYf#E(FwQ%0kOq-w=XbTSyNa#nM4N?+2Sd{2S^uJ?=<vC;%?4<bB_5DsFfqd<Uw+}#3(kB!PUNzp!U@tTo(SRNsYGkWe=DJDR=O#a?3<-F`;K{oHV_mD_Ei25fI`p7qyI+uMwTp$%=$$R(Wx_j^?DuZ{OQkqV{r~ih-pbp;Hjo8!Jx8EO49Sm(0G%m#<CD7CYo8wUI_LuWEZ@*9~8#pv`5U&NA(jwte*^2<|-#YLF2qF@hX`)g{T{Xtc8aVu)#*NsvizYu3p~2pu4BMqXW($84%f{krX`ja7UxUWZ1EBUz>&Y#4^S}2-8dWe^O;$Kr1%1hVmc&C@E>MlY}LfuNGvgc8sZ)%2%|Cg1wQ2jNCRZ;e<p>+YYakNC~#TlZF>3bdBZJ^P<XQbjYc2<J6JM{{bF*d)h+43oIQ24GXeT)*@HxL_%}sY*M;IW4FXP3c4sXXpo}l$%n2(^BBIO?S;}%_jFVOlx1{p1udB12$l}O$mQG~M4l@zd_?t9!t&Ul;=pRqv#=b6sCv%bSb+Bfp%@vi$@^F<9ao?c0wR@hs7<9T!5^Uz)K+w~zNRsWO)*Q~Fa0H=cC6Rimn7<S?4QFe7<v)V%f^WA<FT7wI)g+O3sbQ&jA=n5V~X{Pc2v6$OnGf9wNs4rKjB2phYd_3hxm-w4DJrpZ$TmO3VsVWi)PmhQ0k#B3NvWsFZkpJWlJtqev*1j092PH(qfZD|8$J6q->k#MVCNc!__R?-s8_T18_m)HYK%xl8ycACrE4BJ~xs??6UCgI!fr`+6*>gj~cJoLJ>X%zFI;WjE5P>f>o(_Y3R>@Jj`Tp5~+|X+tDc)J|*M_5#A-8aQO6DZ6-ymB<_X+I1eajkv1u!lw1)@QWG`!TAEO<lsqads{WT0X;U|eF}dPR!`;DaKf?&@p^Q5GANPn@ni0CLkTI^SR;hz>7AGDefcqLFGrRqP6dMI*!eb~yrEwQx^@2Sx6z`#ACs_h5xe9<n)NS9o9~8t_Hy1UkX5~c&*<Hy8Oi{0D1SesO&?tDa(AV4N#$gwFufSeiODCMgmR-WdLrQkB`^VgGpjGokK(xIP;$}-%Oe(_B4*+uB+jcux9DJ-<;w-13Wx~h^i|sXm<U$om-W;q=%oulMvO~m#0VQ2Keueh|OIB3YFrP7z|4~*|`@6hJW>$`hF}00U9*RzLzBQos8XKux*m#`m_5f9Fttd+C!Gj=b=;=7Q;SEh*k8Mv_Q{za8OdolV9D2j>ZIp<BP6xZ~+$1g<Ftm9R%MFRWQVyc4OfK*sN}4yn;1S8wOi0^CLhUZd_MZDe&r9w`#xw-j9=6iR3O?p@-3vrEfXiXhz#DGJH(90*c+ezXhDSimIuGSR=1dt4E9=Ys_J$90lr1<|`N<Y9?=#2O74_i&yrLj5h}^~6?(8Q~-<s0CBYmS$5Lq3KB|1pCyIxNKjwjvYCkx~uVV2Qu8nDd|D&4oKA?m)6UX)cV@cpp+<ft%LwIu8cLqsa5O+hp-5FiKP2GIZO>k@r4R<t=97e6r!I-7j>$6$ma;X?IQ%;TSuLWu&gkOdJF_;b@p*v_+02zaAq6GFFtHwlyp^rH9g#ayuATDYOF0=7FS+|v>Td%E%TG2G*Q6le7ysGpC?Ck2ZjH)<OR9@I=bNjZDL#FGGIFdEU4;s&Xr(lh*ZK6G7CtlU(*{4(#*cPteSksB(b53(FL93?s5RK5`|=_jDI<pi9s&pnGd6aqF#;d#x2Q~0Z3o$K8XmVOA=+S398irC#dO>A_Lpmc1NI+7spV0%JVM7I5hmWe9cY%rrs&iWE>N*-jk7fVYp*I$$d(giBXl*(Aq#rv*?M+bL5Ec^nUPwo$*t>LT^Qfl`j2IP+&xBJVMh~!1i4v%EWOxlKDB%qdIticYn&TsN743@CQCtW3aL;{otfu~RGF|3dW6MG~h_8(G6HgB8;55c}umS#oAo}Pc#83FDWNv0`$`PIwD<0hF-RjSJ%Y2<?oP$W~F)*}oR`RY8Woyid7H9_ROc$QdzUp@NorofJ%PxHk!wU6KTec{YKn1@S!knoZ|GU4P}^8p`HWH;g(v#`-<c%HDRE{IRS0e?zw-o8H`T7`62v3wOfBh#zoY{Wyi4%dV@l!}N`JkYZTtq}H7C-$LIQqwOr7?)dcV5@kMy<)9J?-y&$kh$`V1Gbl<cP%zp01L3CzQ$$IRk+v*E9c#IekH#XUeUu(y&7HCk18zYPUN3l8w=5%+zWy3#u@RV2+`MRG}#v$SioVyjoLv$;9TKu*HM4ZSk8p?99od3bAIpNoI|B!!6@sk15L{&>9;2=V}g4FjK8-PT#z>m7cS{@6MR!az5y7cn*)`qrX!`dYQ6v?Dt$v%66tO(MZB#Y$EgPkW0k5Ahd^spzdJA{Ip8|B7Qz$SPbFh|kfjNlo;>pb4IyR9RR`C~mwBZ)+gVe7AC_S?KjIJl9q=UKGYoiMH!nb01V2Gqr52%4TkxMl*((JGDk&eZ3Kzu718ar=Vk;R|Ni3g>@oIe0hMe_sgu*H*<jzM83($pA21ZPQ49>GW{AB<u`*m8WAOJn)S{bGF=pBSc_KD0OnSjDE!`Ll{sBgJbpNeUcAW3tkQ`b12e#AiZC%+-qt#i!ovEHrrcA!2E#fgy&`i0wpyMSg2`0q+XFTzSzZd+Py3mG#ACx9Rn_nF9rA)I)(1pBd#ix9YD^U{AJJL{3<Oea;)n7D&WhyZ~dx{#Qg0<rF7sc6}KCzrDRxd6m(b6lQz&jmmZK@#g8P@wk%;Gn>nngQNYt=Nx(#F_G=p)XTB4I_ZXSW;N0Q2CAyw41Z)gdX%!8+^q}A%1RqBNY$1qToH=&=mRW(oN?C&?@Vcc2VA1ey*1kZrr>qwk-`I4apG$@YK$v(xz>?SWo$4*__Dxs=r{Z@~WeAln|@33N*BG)w4oO*%(=>vY0Lq4o*9h{~sf+DXlk@=ae{;0X$rGa_uL+^@zf^P*J!gwSel`m5oG~!-iFN;jr|=W>h?2n>iuVvyH3!*m~5$^xvirwQw=ts$YsufLz#Qa_`x;GG&1?^qUJpT1<|8g@zn3_WyTCzD^_#LO8Im$`h!Ei3Kqzh9v|sEhqyHj{;l<qm=cq{*-uflqQt#(({?FnquV1tyt2$ITCKrwIFtv5FPeK;9FNOS&$5yB<BH*H}fB@LT^B9fX6!GdBdXD@k*{#Z@#pi5s4l8e?J@d@OxFurWr-AfrJ$mM!(kD0q`C*ZgZd*vkwi*AWLy-*aNw-Xw5l~WEAOs6`;_sSktR54HLR6eyzh-QfLE!4#ttRPYiQ`Q-mjoZH=l=EU2ZK#Z*J*o@ft#$@pEXjgvQiN1CqFzh}8K9i)QMjwp+~!`G8rI@-ct2(VFSjO(%oGvm#T`bMr2P>y5(pM-Y15s}mx+4@1t88VutEaEd*E6(J*I|#mbe&^m>=rYt02&y?ejiAFx$`2EVZkz5Yy)a}Y4qr`~U1&q=CsxGIR%BgAbxHw(K<OGTW{miS<|YN=^q%}q4=J;RbPoY*K$PF`6;;<J;rFI0A#KGQ;wYy^7!vjs2-llGNTew$em9GEz;K!sCDpLi@l<tPtmH$F391bWE+M{Ec=axxzg`2{TCXoh)HvU|bP-T|eQ*wcqbGEMhOzfK(nmR+;Pb5EQsfMpBy3OqqGD}KY`W&^yrk5Fd3DH=u#U^~H2bO8%p-6Nd9U}+XkaCv3JJp&H@52~gSU6$@T$Xp?v_Fc2(EAPW8^lPV91}s4bE&yIs>m&`c3}8b_~jd`XT8MHh<JbV+FZZ0@mh6HoarrXTQN(g%qRBGwdpzmfClVIIiVfvBtXfcE_;Pjr~mqwAlnYrsRL7+g5rRM2y7Et))L<!t{!dXC0RB$hBp}f?_gBov=$4farq`czNKzB-oh9l4nnSlX9sc&|k<mxB31ySB7O#y>CoYx#C}?sjf#lrTEw2prm<J<;=BaX#C3jDT^u#DPfW}#*sYaS`$k%MsL0Ti1NO%2`rv4qLbvJ7{Ui!)0dlANuh;7LR$cbs)`*RwvJiMhgjm1$NhTD6PbV)4d2%sj0P?`(Dt*M`sH2bI~dqu{W^bmN4J2|ps>?J9)h6@tcq@;9<z^#`Ulk7Cppb?m0lsYrr;TJFL$ZmAoC!4;d%TST<d_|P;&H3deV@kd9bf%?5j56B&jv0uh{b^YFLWGpG{w@%^rm-fzxmiiKEjq_s#QO+5_3yMD+@$>J_S@BH!d!d6dC&Fi;vc@0PlHVh;v^UMJw0=JUpE+h))(^#Sz7=NrGB!}bu#b<^S+uY-8wkn>O^nahzHjM^XO2vXqm8Rr*Y1k6L{z`y!BXgo5Dd<uw*G4vA~A#m_0iLP~N8bX8V8lbIxxYQ#EQwVi|$EKSGph#0wo3p41+x!P3S|%r~<2GWTaf~akm7a>L_Fq#Tn;>4BNkNXDr+kFI2Rxsv`an+Zl;tAFaWx^xj2X&z?|ay>jSrf`EKSA3J&ku**uNm&Mxd}q+sYn2IO=eOJ%}KuWVhW`SZI~&4vGA=;BYw$cERP<Sp&Msf=e<zX#-0Olmb{6S|@J9qWQx~Bvoac<d4=1nl=w5Bw+N-5V$_*Z0J%uW&HuGw#Jpek*=HJwgPzOTLDcq#WQYF6v|Y0Im;Ri7ncnDu+1ytD$=ot<A5@V<4C`m6gT1Ob|RKfeYxS^3Kz{s9Pkz8MQdt^G@sWpczMMZSAYfj$NA<$&pb{JP51(`lBYa(2lxP?RnD6!jItGxqf~;fBs$|SKtFJ(7BlddZ5;yt-*1d%Na8^{3w=eC<OxtVq{D2m8{}XEs=iS1o=n2y!hLTnqu*%#6(1LPUxxbi_c#fQ>>3&2y~}Ode8a+<@bJkRE+z9Uj$rm54tTwmmuPYVT?A)eT&)OSDCYM52WhXD`fP8PEK$Ggy`GY4FTWr$B+_B0y`Ol$SEqTGlV>lk<g2|`5WPIg_`28A#*E1(?p=8^sabyNZK-7#u06h94ef#1((mi0g;|Az<J*UX7FX*b&nJ3dVSaQ8(z``+%$XjNmm=Nk8cgpIe~c-z3D-y<6}XxAlK+qDZ+*`E<we~T(_-#y@zC7U<G|$h!A|N-^sC4+<9Lphf=6@9t|v`HWemH<y;Jn?L=yuKjOQy@Z;I2-7qRKdIPE=rWW=A@Hk-pA8y7P6c_Yx}vLQ->)V8%!$76kDvUCVZDXO$<7w|)5jCeC=#j{E`OQlGI%TrjW7Gtezo8`chD66t%GOm}00pqea!SU24qg)~t5v>+1;tyCMBf=6lFChqumh5OiF?f8>q(zM_2KWx|bOuY(1~Am6F5JalbU_w3c;PwCiDU%{j#RoP;+tdNA(t)cskR=29AKQ?X}%1Bb8XMqO@1pD@%hwKo3LuLtrGr}c&YDI4jRDY*=OtfiaDS7Bis}_2BY(bt~p+tfh#ih00og8&HR)J&WWk-r=}vf(A|_q?-U@sUSmR&bR7frnyM+ABFwdxaK3=t_u}cp$nQn;p4EHwYD3v!yo=<g(BC{qygxGQW?`Penj_|Q<0K%-(OYe9EvlO9idZC&v0pU_FMs(r<>~Mc#fILZ;oX9T`&6($gpPF<82m_tmB#Z6x|HUI_0p+*YDsp>qkMyXi%ZW&dC6z%`LqLR=Pmg|#WS3_2pDNQEH~>#boOShC;V6xQ9X%O0Q)~l`I>27k0h7#_F|=)1iYw<<L?G~&2-Dy<JKLV+F#v>3zPl$i`glpZ?hzpeVJ84iOwvM@;~6;^@SwJX!t>CWnT_isfaS59X;yDeY!RJfuO7_7WLU8ScSPG{y_*3BkBQ!mSm{G2A4WyMBBeI0>obB;fT=jw>8Gpa5E6BmYd7WepRc{Oz}9%O!X5>^MX#7|FVz_rVC)X`iG1XoxvX-@WYkX<37}swSy<EVAiRTOmU#Qcp}?qdC-tci*;DtpIlKbQ(^!#{IV@Z_`|8C5%5YNe^)Zj{&J9_UPHENf);wEtb2<H2(pOR+KTe1k&uJ%Zj~=pp`5xb!G5ag_bx{PV~zbSx0oI%M0$(0<X~-?HGDan=DqJn)pzY&;!0uqh(U@;4CswEps&ZFQ_Q>SRPFxT6Eh7ax9;<mYE)336dhd*ET{y1g>EDF$UZ2u?gN6SQyy$@Tumj<!8>1l7cW#@*3K=BHbd@qtCE_DR)J7>nhV&l`zOsKo0R_wznTIS%5{HKQG8JiX=?=VMAe;ZD=$CkF1Ih9W<@bsydVq-mDIOTsTV1onG>KD0Vq!9jnuzrG<bmF0`Rm4TFg_(`<13rID{ene{RdCfh<_|HcFb&VjT%aBSx;;K&jXhQUQOtpd?Aqu)^^XH2T*Pw7q*nm)I(uTZj3IUGNnweT&A{2$F<&%}9T?s!k{V;y6;NO>%st?5V)V|L@#-mme&3R~k&~sep`UpiT1f9T3>cukGbibA}hHaYn(Kqmpp5baH56K1~uu?h!>5M6ELN-kK)LZ!yyeyN1ROf+8NPq5_?ROWj;}@A-*|*@>mYm~UYQ3K4Wn!gt3Kh*-1LSIni_r+vd!`N<#9>s<n9JJ$lI70r+_ugc?0o<9-C<Ckc>o)%dWR06c{Xm9l)JH>NTxNpt<6c4pvQ1R&6khPJf;-PNtR9d0ZQ!5|&W<8bm(>=?TBY*~H&nxLs!*hQoL;5YFj|>)5Fyam81qo(qyUMw$vI#Z3yVu?c6C3=JF#$lYQHhmiF(&cih%yea-wqU?EP&ZjSiWTW8{JDLFY|k@TtUSOgm1USrpYE;f8%M#GM^Ffyn%bZ$A!g)Ca`Mf33~yl9Up2oFu)CsbOC_~W7akYeA`{YY7<;Ho&XCvEeH-i7`wp_4V@TkmDe073{y6%Qwp@=;igun_f+ox&S9?xsjbZIWaeZLQcBA5NF%}k4=S-gQyGvKlO>PD^3Jl#`sMIY*HCpTaC9RyGY;fY-Mz1M&(8~4+`<vY&LUdjBb@Yenk8nkOw-8dp0`#SKbV9H^uD4kIBD=ItT}d!(3zaZ?xz@M{mg~mvb~8CF6bZR7xvYDKzNU(*|AF<8JK4JyzOu&*;ib|hXE4=wC9c=9>JLMb1B{w11~QiA(A^IxE@viFq?+F>%7i_?`C5fRGJ?;znc)D_LCLpk+MZ|Gh|j?4a%QghN3BS%5=?OS`!QcBm3jG&vl!Ak!Pr+h$u*;o{FC6L|z}j%YLSjufrxAtd?YHuVG`}-Vz;7>+*;MNdmhSQ769tFvl&q@K{xy&R-jN;UI@Wvj!-j9Gdj?cyx37Y8I=I%T%F^_>0tRdcvfxBe?8o1q7AD8b9*NKO?oeZvPS^Xkh^e?_^O8V~tY~Y5o7ik7+G8IyBdQs`jtz+}?7<n-}o*5dF-22$LUpxMGJ~oe-O4kOI=AcE`p5ooTFxL{dAwNc~wWKv><>ag1K9wi+D`vjrHkU|V(Xxg^zJp<y`4XlDV9+H7QxHnQG|EGYOjfz7kaq`w7}`sX8l7ZR+E4`4Y1%bLk?CpVIbg89nnCn%m)q5CM43$R283WO3?20TjYQfen5J(-cNm!BtNtboAD3aGDbOV;lyKc6!}U%1Tr>%rjEoI`LZAV$deAXX~9>-`V%`1I~kUXOGD1>R&-GMr|^SrEAf*6?2C^oNCTGRkDwG~!is(l_Af36Wd5hMo~j0<q4+I%QSfKYRWQDkf1h*s)hw!QUwzG;PQ-HHp(+$Qh}v<!TMqkN#avk7HhJ0Y6ki%LA%O2<cw!P=gnLsP49^W#bIM(3~wv;dWw#8OtdCP1+t-ZCD$W;<W7Tz`09`PE;;~$e864a{l^zi2PMQcKCfqkzsYuaO{%|+G(gr<;=>Zz9Sny34QXFBPTDF4q%kP488K~=2!3|DqCn@&-@$sxHC};9-M;oD8V~DPs<Vd#>5U`(E7kb7%~+4??Ze}YCmJeU5-b-0tPo^8<d#?!UDFZ0&%L<>)J7T65}`pp5!z~F;?Qyun|9Z!~m^m=g3}o1@cROk*PXwPm*c|l^ZLM&9&8hkoCwW#;$<+XUO!T8_F+e_56pgls!7%Ps5B%r*r9ch^J&30%2{Q_UqrAnAU&^e5kJR65zqJ{UYxPMpu;|u-}zznFa)*-m5E+(ZKOxkj0o#(}by6?%<4=ubtj$wN_@>>Oh8%o%(6kq8}gbpQzfiVf-Ux!6LOb8g8F1&oP4tRQKjaFWYW*L{pGN!`?2<Uj)jOA}%uP)7Qh4QRFt@G&r{DaiYe<!BR3Ej}JBKqYINMC|=j>s_ty8dZ#>v!RIeT_qmYzS>UCcsjur1Ke}(HzUrONGc)$ZO0cX^z@g_@`W_N|0cn(1bU2Gf(_?H9&NwF*cT=RJW_{W#G+zHV(iFBIBi{Ymzg;>X?F4*H_Fg?o4z#Xu@>Kc_T809@7y!KlO<xH>_yn5}3&(q?9nCKDx+rvDC6U&@v}ga=;$ta`+Gt>DUbxP5V#4FH$t&%P&@~XIz_;?p(Bap`(9O&Dq4@ICGRUHe%piQ4NMUTn06xnxZy^T~HqR${(95~MTi>#T+NL`vwT9s|%-@;8R>H1Nf*2ikxC)NAPxgO?qZABa@iiH1!nJhl$~idcpoR~s^g8e@**<=`cb@ap4|Fy?OkD~@Al>YSbMT5_FmLRV-{S}Yq}@)1VHC4c+{{CC6_(Q6UeHvn+yha-{Sui&$q$=?7Q;s%Son+x{woF%{H{r?>CX4TgYBQ83|<Q)Fk|LEH~>#rE{8`Ek59{#yY!?^IJ6HzHzwJjY3;E8cYzo6NOs1cy$LAhlkmsSKkm3Yj|{8wkN*sqff=Stak0S<f<<#T{~heRW@QlyNt50P@@BZVMQ8`aqve-8P2qI%2FP4SxnwdA7?5|wjlj1EcuecBn(AoSmsK*Ky%$O_V@Vj%C=$Jjzu$sjLd3Wh3r8L)OnwDL&Ch9_KrQXPXWen`@(37gm<jBLi^q_7S^0w1i980#j>*Ds<Y)sQDVL`3S3ogbKLUsvO4-X*vZrWpQFLW1skFF)wX<q2Dn<})`~JRC+^_P*CyP5k(QyRhKA`jEd8qPmJfPfaR%DX}1q(=}abWm^FOAeBlnjtwb!60bN@j(45f4J5geyt~E0*<zk1h&PK`B-YRK&^PY2Xtt;6G|+{-KC&U!+8lzVk}-*c0N4NH-DmdJ0FoE^iUonxWA*?O{})l2r9I(PHv55&p+BqcY08F;*PoyKkacwPgRI%S0aU>rpE?*a2kgmPlwK9cM1uh3fGtDs}A~x%Vv$+;@5nE|T9{nyco=K~b!vFlftB02&kBzr9riI`P30l_lomG`gR6&^Pcu9snZ6Zxs(sC2pKrT*hlevx0IpwZ|kXLei0RU5vKpp>PdY1D`OzY#S3$sv?9%YiT48E2@PVw-cpVz_!8-8I=?O;21Cf-j9j2csoV&!NdLwkM>`e=bdnX%>4%ZKO6A-5Oc!Wg+TDhF6_-7Zm?LC(||NisZ&k?s|<!Ci9HtOQXO6E-M4C#ABmGOk4geXX`%FR11Vgo>FRj%)IV10IQ_V~Cv5eS7tetj{Bn3)tAm6JlltA>FKtb04O7Ua8mciI))aE5Oe$D>wR|4FI{ovGJ@>km-ljWnkLF!)PMdT7uM>#Ltn|J4wat795EPl|g2l7HOHDfgO@2xlCu#!NvZVYbMCMD5LI^7nBq4M55%=W4QCIxWo&uRUYTg2fh0%Q<o%6e=vRo3Li3kVrK{Yjcy186tt%I6{^Z>^ygREmshBstkp0wRSY;3|YY9Sf#mLlO2d&$CD53g^Et+_<T%PrsJ=bjNiFUx}phn;rp{%L;@OLHEL%HnQLji~p5OBKk6BYHrg`Rg&C>&tfR6bRLgzJ@B3q76`iGQ;YqKQ;lbxbhwhX?f%gbIW6QTAj{vdR0xiH?8BoNjHq)zXg6-O<Qoth`<1g*i(!bY)=H@ZMvx0;bHK-?Cx8BCxGss_|$~5C`)siQ$j&1X`U@c@=TcikBG4@SL@1+4GR<VdMDD=k*|G&Pw!cT3r6nnM6xF6E%vg`1l;ei({4DBV~YE??=m&K7`uibg9O*(RRxtH=^ZI~RNPJt;G2_$&ej6Q%d|eTKHFF!B$+jfej8d@dl{Z_X0mleY#$kz^0aJ2j};Q<>7l&eN3|NpdFbINQPWz+9PD>$m%1m3gnBZF<`zq(@B%ZtfY!9R_>b2U)3bFdFsqpiMBP&?$-<Aki|4G!>xr@iqr`iGjVJi!_k>5u0HMrgqr`LsRyu}GMKO?=s($ne<X$^JXE6A9yVDHgV{G+5>~QfhBrPCk;t2)HS|;pka_V+!jB*_6;A^?qxDh*V*Zeq4L$Mh|qvPG1S1eFGs@a!tmh64PTh1yIxJd3Xbzf&#BazpOzD1`fqG(*L^W}X>0}9oQtY>NYCAhr!nhL<kO#(hbt0xRBVnOI)z3ajQ32a_?nHWFFfKl1EAary-)m2Jg){clL$5oOBOanV|$W&=R*4$ll$4QJZ)c4p>jQ*<~+pbA3Fs;;_Nb3<*zGR{U)J(GS+Zm+Yf|OlCB{qWxLKj>PxEfWWTQfNXGFj5aEg1jo$z9}xvul+(Si=&4t3PB;f;lfL?fb+y%P<b0ARdQ;(<vU^zn(8VD+r1q1V<82E6Bb{D@fD;TnqA;*e^MJvQ$&;=u${D6Ctqo$*nIEwt}>k&KoF+S>xOhw>xP?f$7~{K_c~7P|t2d(99xxZ;O-C1VWyRkCf{35BR1!;*y6tdsFxfkS$G&>&*y-Ae~d=EP6q&n+<+rQmK0qwT$H-_+$%@2Bdo0sE|zcV5`tPg2HhHLrP43_%Kn()T%)Q9NVaqw#Gz-qPvsYqvtC;35k^HMa%^nikR9OuEQJ`9l_UNlD{KIBvKoI!7p192+dAqq{?H<{^B36R}ry8;am9%Q~I$!+<C>P-xevis(&N1#fq{hn^615dlbvgEW26}+|r(g_sm}k+}FlLWmpO;A}933EGJmeW)hG5)jqw!u0@9hy7=$!8IO?*0kL0{w%w1^l#O6X%Vb55;Sn+Hv9RwxhxrIXQ^I$b2tb8Wo3PhIWub&S<&V^oz3!WpOj1aMWXRzCe&Tmn;&vdVA41_!@zGw17LO(bLNNq%D25$-25L0EAV){Y^Xe4^vXV&~uDqQ+C`@DNwTA)Qq?#gPyA2CQx3<vM7>GfuirWzzXU2kruz}A9UscS}83j~&n>?UB-iKm#b(3|FD6z}Rt+#<%bUcl-O`4Zb_zI6B{VNS?typr#o8S*rGP|B{VVw-l5JSV78H44@g4R?J8o|ii*rk{H$!V(O$^5ksr97#W3j|gyHKy@~cBte9fG!cBW8g&rb;ob-yP40>wpUZkA@t3mxud$d;{`dYJc>MID87b^YhdI{1#HHIEg@O?bB6-Vxmr$2C`8!&N`mg0sOk=9`k<CK*E;S3yab`C<ny*cs7PQnMZl+rb{lD2(wmZj;Zq-DwRhuxigx2vFkJ0Rb9)^xwEQ0z!9ok;@qX6(b5L%iXJ1eOt!dlHda*N0&_HIB9rna^Ut7f;I9U@m2NHrfNSE#gpCz`0tZl@{cpu(=6oE*W+SdeN@nKkq*TJqh`We2Wmk89SXALEN(&*8vky7MpC5BG3y@6OmDOJ439<4~li*nrcPF*FaEGm-Bgd+A9ud5YnSr*TmJE(Ko<ra1Uynw+T5Dqgj;z#T>oEe(C_@8`lzJJ^AeDj5^>LjR=zr+4EL&Df6p>m}<6^sq~N9;K)U9bGkX&^EZg@?U~`7@lMQG7-lzf6Xl$I>&(@mm6OhO-g|Qz;QpS~(1m=Q3d*$&P^?Tj<w(iIj!)P#P;KO1cstJ-wi0qiE}!52}=k8>kr3JUr#}XheJ=!f1&RQ@U7El(mYBBNK({h9=NJ5>$`_Nc8&bJtHU~Sb*X$r4+i=wHa~MaRDN$up-&&pc*Y)1s&;4EFP{}(nBZmDR5-divaz^v9cF-?`L?lGezctz;IY{YYR{GQ-~V3XI{8I{au3*esj&KubA5J;OvS^C&WOrho9`AkHwPSB!Uu`(&`HPTJdQz^jnb}qZXD{A=rn)s;}hES~SH#Xx)t8*Zv?jpgFskn6S?n6o`st&rTVoGX+NjdXvhov5~0Cx%!jJ+U8mimjV$ByvsE$P6?j3(I&;hVLR*b&(bMfb%w)Y9h3?zqv^Ls$5Nw33t$<`j;hsol(D?!W(l^Vbp+8&<Ny(z-)418d$$QeOBlgW{8R*wi?=qM^{qd0mjPtfU}+V`YGt0bt4QWGnJrL2Ad@;6KR{+(+9WDSBS?%RYKK{fJt6r18a!;;+|f!__wOc@p-)kQWR+ALA3;-IDXs|q(oc}N7s|?WCKz3-Hln@}kj_y!vYzyIM2nv@sKN`oJ!61cmuZsm0;H)GQk>d)CQv1<AbZ(Qk(_yvg8Vzx1htV7X4R(T%3z7Y+cSo2@TtFPOJ>gO^49c01+wfaw+Yhhm^^b*aKlQ9b>$E|5cM!UGhUImPu}(a*x*q2R7z-nkn<oX(<Rw>9I|j`Kc`_bDhPy?c5`11_zT(9>RQ=3roAF2ufQ-@#>Z6~!Q4PF6f?Bt_m>flur-@6kb7OV!a5Al(wtlF<_kOEy(27zDuWwg%W7G>Mjp!2@-1}mu6Pf__**VT6pN~igs-Y_D4rr|brwl11TV)hU19wk&d7(%s@2N21)+sb>iezf*6Qlu9MSF{QU=_|gDqbD9Jo1B|345A0}1izwN;A^ru{wy=JgnNAf&D|u)y}~7~=n-O}#oPv?5i$c(@&Z2GUcSqVy?q05aUCV6$vH6pmAdf{6*Il#KE*n1Z>L;HAky><PGnHwed-rJPTCN@JKJv1AIQr_^aZQ=ZlFtHnC?r|AsKTP3^d0Pc{cxo!X_L_m!f?mr75Kf;2OpY^cRU@Tm}Xi&T=j5+;+9;lU#3#2{g{w^>**amf;54h<DS(pf_(UP>)c^5c>L<R^!F#M#9m=OnTN#!2_`sndzbfi@fiu%MU+TYHhTPM9pS~>R`+(D8l@9Gz5O`A6CXp~@g8*y{DsW&l^;w-bKP-CQ#kVieJK`p`rJPKSz<qT0Pk>KWjW)psFb?^^<cJ!6n3Hh73rDD!a=@B)Q<M!;);|k<sPkVA10NLsINhPiZKyHhBXzEB3MjSepV%A!ruau_vS66|=Ij%Cd&_}!6L}k#;@aI%~dr9FIqMk{A0i)soLxvMk@`V*b#)o!=792eLMFiTQPr#IpGvKco0biIy?e8`?!;I1;&A>2|Ffrr*E(ydAXhh?9B)8*D+=CTuU}te6N98FwE`m)|{^{lWFxl@bN#42s9n@aKNZ`4YE0FT^M~0;e{#UhADDfFlrzRYb0<;$4L_JN@PcP1qF&a)4f?(=%p8y_%^-k^WoY3jQ@_EO}eB!bM;Dx~(v{lJ{M>4(|A9iUS%Qk^==3SVY7jRRFw;{sKxy?1`1dg2JFunDHD3(G|gzD}&$AaLbiExk=UnfF5&!Y|<JEWU`(2D-y5|kK7%tp+au(I7#{9ypHvcK^G6!en~(ut;WZp2V~JM!-6yrG#KX}Np3J#q@WTm#pdDHk(<tt=W$rUXaDO7BR%8mzH3Av00y#$*~+$(lcNcrdBTj-H!LtB2ac@}{;91c8$p1!;)KUx5hPy+mBzBG4HbGuW`AE`d3v$z}yUBGz*6wL+>q=6}hCuo7HyIxOlEpcoW{-T@G~-`&@)6BJfE)d2|?7FSBE&{VnEH#~cC?zqP`rx5}n|9cRv(F4~6Rw%xq0A^SZ1{Cj}AAurink!Jq713HZ8LzfZZC%*`exXFqbABJNj9SSvaL*E?Fx`^rUBdk6*&;XM&|AVp&OJwfr0wScNd3Y*JUe7@7h1$w<<y0$1^0^_0Tjq9pMiV6`PZp*jm7pe=+>$chC;$<BuF1i$E1G7i~b8EMCygL@o~JQ{C>|?6Rm43RxI$OtRc<6tEzPgv51d&Uac}u=TvM1j2?F9qg|khQ<+{l$Qs7w<hkd`G4;F_Arn<#5MWuErZ>MaZ7x%R!ZGQS+Tbcj=bRfs_jYnex9C(L;tt&omON{OR4VMS7Tke;y!PJKG|{$cyI&plopdg{v2q(fvl@)!aY)~K;OETTb3jqk9X25~KRz$ihn>eF4KYY%?rIypJnsLGVDRux5@f7vSp7FjyMBu2%!OYhulgayr6V_PQ60_`5<9thKqzdSH&OWFi5B$&Zwt(WucbC|V8libR`Dev@N*bUWd`(*tyJm}z)saYCyr-G6^{^bt?Wq+PC<kv)RGGNE3DaKbgsWfK7bqACKZ)qK_M<AY8w+*EX~{=sXBTe-p*sUg$Ff92ECr^TY&1(TST3PX_7r1jcg=~+ZN~J+yNP(UR%j_f?%(&D1)>j6r7Yo$<XswD#!}3nFX<A_WziQk?Z4#t1#(~z~^8HQ9eNOdsE1X%E_l>7HUu735Qms)uJCxe=_ZK!d{Ep5-Z5dgeV!L+{vc%g+J`u3MsuAO^a6Gn<EBYKwJZSW{V)mN-`GRQ{=VC7wAZU*r(4xy8<Y)!a6YUB?o3@X4Vj>N4sU{f1Yl~U_0kYMgVQKSNNMP<Anh}nQY^<8mn2A+iCat^o-4N{t5}$F@SV#hk(T3T4@Qw*M$6A&3XN$@RR(A>bee=nxnl?h#qMZ>=>B!<BLHE=L@vG(mS$(!KZpJ@M_m|V!yJTTN+ld(rg1Qb)}w(T&9DG3M7;pJkhb?#2EQ~BisqK{0Gc~a5jb&9K5yW5p!rh4wvtv1^`=Pn4_LG5e?3vlS{d>=q?AZgttIWtu8)YrU1!0Ii_?~cBmy<q0R~zh4uv0K`f_^@(evKw7DeT<fy-p4H@4UXLW5jfYM*&&a^1L*4*LuBC%LgJ}zH5gTLwf)EK^ML*kr#qgLiP)F(oNA!O3{<CFR#=7oyHFZL{Jf(Y>RSM42Z$gS^O7Ev`f?t}Lu#U1axg%=($c;zNT(XUsbt`o~ZM3`O^s`uc)0F2#sRTw+FY?w-_c$4|5!4MC{3(9j#`&3S`tenjDMV%?DeHq#i>ZG^5E^d>QJKuQ31a2le&soWgjJn3Ebpn$b*5IGJ{2?9E^06X^qmK>*W`yL<DJxF9hu4fNSD)fY|IDZ>1o3R5+)f*pIH^{ce#S#kA4Z?pwvuR(Z8PlN<!bilV-G>_Dx#=Av}2eDhno33{#B$&YoD%*4hr*E0c#J;s}{RmD$k7-tu0IyxNMN`y=ed(K=yo{!GWF!t=~Ggl)g&-0{ZG;Og)D#aXMbLrb3QhH>lTrzZ&CN4F~^|UXDBzG$@3w<{x#q$cW*@s%amX6Zx+>Fub3&;%$WYHRdRr-AoMIhj+$IbjU2)I@Q*iyjj+KBLeQGJ>to4bv+U-m=&$rEiWqXncABsc0rIP5rBJF)S+AuZ88X-Rdb#?jNuKT=Ieo#TTOzdgV6?7AE<*lLXC|0#@H-{j6mJx{QPPpuW&JaN+`whU&z0^iQ~b0f#L|K3<fW_jRzM&LCrGAb~1xlHvHN<GAGf1Wg<!R1N8mw<Jj<Z_fhTWl+!k+Nod7bn<4_Oem9wEmOWKTHZ&v8#@I|9dS-JwoF#w`N_YB02|X4Q#SxAEy5k~OEkp0D9?{O4iL#xYk1Xewe7kCe)fz^Q%oYQt7JQuD&HR^L(+v2a)46qM&_t!z;39%G;vVQR$I<e-_f)L6R+VyNewP{vOETe<SObN0@9j}$Nj6RN+U6%3wNmYTd6$uBB2?g&)O+eZ258wBmYO0*&g+q&FTU^1t?*7@`>Ukn?@+9R(n5j~$R;z_r``6F0^nns?ckt05WHm2pYK5)0Ke=&l6ZWB7ZyuO1mm8!h5Q!yUda0byes8LJ^UWi;aD^Al5ympvB6<=gSv-aO@+^rDdRHaSSZ{skF%%Q-wb1;>AEG%of(G9s{60#B)KR_OQfFLlZKbr7Z;Gu8OtAI=@S|QO&-2|=Cc4Dx7ipa`?y%*XEXJK4<0i+X__EbpFMLj5ww8PG65sO$0LkUVm!vR*~+}>qXUcJMGaq~*I9+lUj#Gx+Q5IAYD>B$GvHwXP6hxL?PUZbgA!3s^tf{4X#OvWSn=l9?&&(g$?Gp97wog*rNfgawgwDdT%6Xh{x>DD^28b0+M$b^p%e+`z^krf8v)8(o^YbiOWW+6Zvi>aY02jAUt~MQd*Tu|WC#M#;K8>yfR5i$3oZtWS2B<&{*QCem2>+^)-w&wHl%7NItC^EiQHO)A4VF{LyRllYF35~<3L<AQysf6W4F-niX^mAmlt`sRgQwjt?M+Jpf1|!*#dG(oCZfEC?Iz0)gq3mxI!g)4{5b0N{FjDv=c{i=fOCdphM1a*b!!XS$HoL&sLXg6m}{$C|SpUa_meOj906B*8*yB(l^oYm1m~ToNz;#ex#W*?zR<p3&1@~$u3QIY|;;r4p}<4(XKP>)I|@|EsZAK_~bxvdzDVyb6s+?-6~sxRycVp1`eMY+O3#Hei9mZ6|~m-<%ps7(u%1NMFAoMuNolVgrcqwF*)Vo&yZWDgLzTA!5$^D#o`Sl9g*_F3(i5&Ee|bVi!<IsHsqr7QU?Jk)9O_Ckjm2Fly%x{c~exq7wvazRt-ftzY`UFZNQP5B-BBA;uv&GOYSS|-*)(e$7YBAnD4m1M1mY<uX+1(<|#PQjT5%#lA?DCx>R+wAyStm+ZAjdNZX4=Mg_2NQW?e&o7lP4Y7gkK6F_<vjWbh0K7~h3AZ@Me*qW_guoGqMNrzSd%yww5a#fwvdCOm9?;M~E0#4#)ZUks!BvE>^l_%}6XF0}AgOr2A6Q*{0g##zQ#!7AM=#aPheDt`Lf*vZ@D|Mg(Yj2=umiel^0St;E@%Ih?sBHBl?v3!Oh+Y#3s|e7W31~iN(3laAP$)c$MUw<HY5#M{o|;`?wka6}l1R_4t!>gXTTz$FWE7=Br!g}YqrAX`Al!0{Df@f2MbU{b;MoDvJ3GpnMtc00m0bkvN3LOv@<7uUw$N74+5Kg2S?)MB!HcHV4>4NYLb$P}%3GUmnXBt4E=$1@XuExU3BL4LfVO6brekxluIi}z<IAxaEBt+c_K0RyZ$Pt@w|OWu><UcrO6Ll;aB}qN3Dtsnxl5e8eQ%k~a+%%DYx*%v=Y$+lo71b?a|(c~8zP4cN0xyg;z;4f0QQ~}T@*EW&e@KM$%Pd}jK1)$f*!gq5{-$ZZY~;%u+(IC@E;}-WR^vG^4Tp7#XkY)uG>D6HM|0G?w&v9+QF_rEDX?Ry1~pa%EAKcweg}a@FLi+cn|9ixA*lbqgbbOjr6@J)2E@lijgsK!oc<l1pl3E_&OxrI^_U1-!S1{8-$9PTdpqjd8#A(x}Fhh*<T9u#hK9l@jZxJTMz_<VX&oAfRFwW<Hgk>(YFDR`+h!*n^cjba@#qQSKc;(tf^v8G2t1bWz&_JAGAacBBOBp2@KH%rSW9gq&h4z0lDsgA?M31tG#T#`mf}Jyih`^iYc|j1RjK{2ZOlx9~-dW2XoL+a5vK=^I`tA9Q1H#N+g=hr@EPjI6@?6^=NT}Q9e#1MuTnaR6Mtg4V>nqRPWGr4`Gsqr`?v`5FT5<Q?CQ$JR?V?y+W{!;_uArWDgpkV`Et%o|*v_wKBzItIelVvriIRdi9{rV#Xr>#lPk@9*Y@r$2!VbQ|EB06_Mmn>3>~TZlXT2s@ISHGr%o}$3&g=wzjh<KYL?hq4XHKo6us^yL$()Wdg~UnIPAW_c`^=>(eoej_~(F=?y|j28pyFhrMH!BBw5!f5D`T$c}YY5gxEE0(=0j!{B_fw*#aNi3-pm7t4@s)sgxjy5dmBr=y|Zk~-8pC#8`{94`%WhS)ryOoQ>1TTO~KbT}jDmA??R>&lzb%iUU<&N-rHTBrE!=!W@TnLD1e%0H*w=-4uI?@*K#N@6_zzcfIW<0fUOFAT}O3WG)F1I50im5Eem6?O|}t?rcqL2Fm!@r<PR>u1-(pV)<%eAPPhTkN&Nh*!X8L<zz5RCX!KG+(^9sU}8e3(m>uhxduE$5;BqfJUn8n*z%xrn}sNoh?R0O9Xbw^v_hJ#C7WvqTqiBK|q3Ke8R$$O8fnYS-5eJ2sjty{FKDnDVH5EJt9F2t|)+lPGn$fVZkj$@CtY*LI!Rychg{}0QNQhcUu^muv+US{EZ6`3EW-MkcsAFmS=E9fR1Cvh`Yo|vBS9GldUs%$0dZ$7>}|;PJcvxQL$=foD+s~cSB2l9~TVpH4901OzGL#OAOuwJ(~M!MK=FB{$#J~M7F-#1A;{jdFrm%qtutRfXE4AynGwKZ5XjX4Y8&`b4m#2fP9$|lP4{pXEq=X5BqzFN~)j5id$TY`c+vVCM9H4oKIwk0*K3mhb$+1ElS%iuEpIOu?4oRz!a&zmL?!TgjO)B!O2wX@eo4!5(B&22h~;j@BW8L_o2^@hZ^{}N^|&2R+V;na$F_S7b<&bVbK8*tv_po#C8XL+iFhAH?A@D@%wd&OmZD&1z0o-0HQ|sVLY1OiK*^I@A6hKrU4X(IFHbioR80u2T9J-@ABDo1C8o;`NHf!3&No6>0$5vFaeDlm0x&(IqH7LiRGu<<&kyMw4@`BL(fp2?`1k`b?ljLv=gB!e@?xc+H+L~(DOs}kKcE(Uo8k3-N4E67f6M&<uBsJ8dLW64EBmxo7k^YAm`nmL0@P#iJW^UK3k0U55qA=A9#XoY2ja~m+fIk9EmzM$5TnX+JFlb^k-1=uTdJSDjbmbo&rLk^5P9*rN;xhXAmK3o5Tmk+bZ9`*~mdmpzB0_&h(ZbkP|dm0WD#MrU&J#n++I?Hwc|zX}t-oD^UqW`!`^*G5!S#?Yw?j!5PJiVmfp9IcW1(-_uNb%#dH*NT?gJP6)V*ft<>!6tk0c?U`1o7+5+S2NYQ}TI*^@cN9;{wl3iU#;^e)Eeqs<GHeM162|>sone_j5`~&BQzP<}O!DjQgVCy7fBzH$huDITT=O5=Pk`ltHM0x~97v7mPYaCIkPD|9t;H4Z!W>qJ`S0%KCXVq7@UXfhDouie%g>7&C1jx5uWmy_c&fC5GP96+qSVwFqmCBmPWQbDfQeeWNChZ4@>;4x#wqDY2{-wZbm}RDzT4ix0frZBX6+LpMUw9y_ZQrf*#c2clvaTJSsmCZyFC4?P1Rc0(QgEt*ua_wyi2?aehVejER9vR+1r;jc@m;xZt03udZM)29tY&i^lM71j^cFHvPYXLy^OR8H(?6USg1RkR2U4rI(8_+T2BU3vdZj*l5gkgsHpEcdjZ~U8>xiZ!U-}-fvQuxu}q>ip;|T&tk>je!R6SU%m3KzNiyQ~DZka9^Q(lcn2WZ<WsK$9@!S%ZP9A*}+X*`|tWKsof)n#$@>~JoVgYVILM9h956l|C*n~rO9;*;U3cwAFruQqVj6VVuJ0rp2{VE@iR*CX8ms&vN03aq!!lD~?{VaSAFDyF2<5w74k_5IH;s9-_$%2WC%K>Bqu#^+F8wCB5ph$FFCc(E5uOwDQDlqoZ;LUf9L!e}iix6=|GldL$(4wt{!qViDjkS4Ie+@1BG!&?RNmn1%NR9_#=dMa77_d)kl?z*ut<sBPTbtn;+s_;RdEdp&G6XsVbF=faT!RYzv-LNu&Tyl7fKAF+0!=!Q(d;li$(`?b*{gk)ub~@YFJcgKxO)77Jst&6g`C)|?msA>-h|2CQL-a@aFL7Uz4N+oGIUKBmAsRUG+Y;cF;MdKJ{}Vw2xgei{Fj@M0*-WsP`Kx*<e-#l46$FZrL34mSF^AGJa1`&T{njFq%V?8V9YTP5~tH19R28(m3(zw%dU5R=MjJqA#s(?KL!X6<TzNl9OfNWMX2$}q-By6a@zKR!chhDviWo+bc(k5v!34L4;GXFxZ~=T{SVx3?~`q?MP=EC??duI3!vDyxJpHy>bVu>^&v&K{VOYicJpLN`VUGwAM}u89mQt71#NJuj)PLz^}EWbj;+OVYO&OPn87}=1@Il#f5aVX-BIv~0Nrkj-p!>A7qp9Wrd%BbL1PxuK$e?o%CX|g%L{#GyXP0<9JU(JB2=_Pc||Y1R^d60ihsNfU=_=D{}9{{)!V}y2&}LGnPr;w*Ur-lC9<j`CkRAdhf{-yiv!!RecBCw>`o%QAepa*0NN`)H!Y)2KW}QA$>LxcoQ|az*b?|G=T*H8jT}A6>qy#??!2|yHPTPirZp%O`EOB|$-#==OWHwpN03;3S;A-dl^Ko36YFJ3*Ll?9t>@pWCDX1SSW3Lhd0p#zvXy|E^B(H{=d$8_-amC4*a3DGyRgpOwe}5u?n;7RD$)`&_d<}|fwp~Y$IsMA>{>;qWEtV027u=Qn)ov(3ZkWwSR<SA0#-?O<?H<Kovt-ts@9uN;+I?n1X?mf83O^o7WCZX(SC8MRx8$H*PEB&p=4r}_y-k00?zoiFh#BYXNA#F2I_Eq8WeL2R4+qTag~DT1*^p-8T=v+b9*3TFU_u1@14czFv|~Kotg(WhX*Y*wX>N6q$>XBlkKgW4n<FTIruO>1@YEO0LuT2dslruqfv^CH{{G$34F^$9h%OK7;~e^936cSuU08%?TaN+7rx!*X&*#B^$}#`3adXE=5B9vkFjBYT#fwwjh=BL)4TqJBWn6JqFH1&eX*Ey>VSC}jSkI0s`dTRl5fLY%O`jQIsfT8vS%4&%O(tAwPL4lC<k{Q{{CyA2W+Wx#<QS9BtwONWoZHOjJV!I;0!-*_4Yn~sy;m_X@(<JE&|CT&J(U;4NG9jZv=~l+@%<z`1A;9I3T>q7^!2T0pYm+zx$--ST)jrpyO+k!w2;9&fb7z6C<FD2J%5H_kd4JAk>0+IYy7KsG?vZBYFym2~sh0&mV`Jz+xj`$dn;Ictp;N`Jjj^15JXA{5c>Z`2v|}8$%`<4hT`-4h#`*dwrQ5Qfv8VZdT*L9TMR4)z-ad5Bz8u1(<w_a}q^`L%iq_sYsQ=rxEZOx>Fx*h!$rSG2$jT15Wf?c<m(Nq1e~Hzu6BA0F*C~lu+KX$n>*NeSkLqQYrX+$1Wu8nFsybsV}#~+NP72LCgiA2R0n1T6cS)<Z!ygaaAbzm@U2A^&p@X$}cPhV7ZW~9Q&MC>V@85O(wFcY-qB07!@HNt{T0+n5{0pYu=N>JjKZdktp*ohzM@*HEz>{9*I&!>Mvby)j*E85)J!D1~?WBG2_53H)B8Vbo~j^1iM`qx1Z>NvF9~Qp`Y8FhxoAJ3YqBs36+eCOMlSIZ#|(JU19)PA02o=LHSv=dz7mNK!^Lr5Tjs$KF}5aida{C(@_%K*W9n5T+w8Afn0)@uK%A}5Ld)<mJ+%wSdU*2bh+Dab%DEC*~t@dSOORRk0hNZF{qz`>kQmXfuZ-c*!|}9bVumOH#qT`YN+wI&*Vy;sN<qD0V)HZi#JlZvF>&c6FRcG4w!uqRdrv~az`3+mi_C;{0B(3nT~;e_&ky-#)@V503t6peTSM3cuU=Kjs1U-TGB;(le7sEyY;-=M(&uFL`nIjiOd#g9FTOoAsfy-@ic|GLbscvdkU8>B!IU33?3zQ17{V!2~0TkAg_c#Im`d3f8`$K*a^F-aA2^h`8rcr29^!z1tmMl+}<YVnh?buBb4AfCy|Utc$7O8TyVqlgLPERZjya*Ng5X%SR>Lvp0`Z=(SCfVx*!=ax@U24%`1n1qjuY$lK_tjc2es5a9Jslfass7XEU80nn~8v_|K|<e}m(Ank<cGW;n7mPzo^vJJ}J_^cs7fxhTkb3F+URV0emIbchT|3|pnMqO0_zb@NSD1%Wx!L<8=-NS|eCkSMxWhwa+)21yVur+|bF(IhNOGX=5jtX{j;GO7hc6|W%HjhbB0snOXWxyVhERiC>RcaiWvw5B@H)02^GGX=@T9eL;TGwo<UZ)MsJs=@I_wF@01HFfJi(wNee;`cl)d_tg}lj!N>xFGmLp<#OURwfwwaWN6<8S{4bA`X{tT~Ef*77?xO7XfD~#jsh*RVm)8G=3a}Rsbtb?1@eRh2mPSk^@9NdH@6MHHdq+<67)@sZ3MkBiz#BO*tZ8j1%i#0Yq1Su?RyAqFrP@{>3l)2mHy0kZOP{eu-CuO-SQ+F01ls4jN)$8yq~8=HPtLSFwPe#{7?elDh~!H!l&F@2bKJjWiseSNyc%zt5!*4-XQp0z(z_<ccH6ogrkw*j7$Qu70U9PgZEmc|#dCeD(_?DLaH4I*46cjECsht;m&>L;OKBKs0;^-`NdYLY7j?aRFKIDqfu4&UwTYmrto_dAPgcKMlR^!RzSUH&YOC$U$9ilHw=YK0j1|RxH7EF~L!-7;pgv-#$#T{<D-u`1#WM&4SSFZB-4i9(}T{eZjAJB|eD<AD!5TA7Dl+smmN~$u;c73tEQRD|dO#JA8|A%tr-2Oj{lZR38?m1A;59ooUV6>3x->%`zlTYuC5fia|k2!;W@#Q{FFBp8yU1bJ&H+pjbNfuklnUVAN8mFA!TH0a)@f#=>sxlY}6I;`{Q%CpT5<8}ItZyR?T_^vKQ$69KSDmTEDzUB(vO)<D%+LTjyk#{zj+*{&bn)lC!~TK_&r6$3!GiD8n3m1d#M>l7AAc|+pV8*IFRSZ+|@dE@9U+sAgT9~GA_Zp1=DzL~|U2i{sR1HW*uv<JuX$Nl*oM%>m0=vOfSR%f7G<$x71!jhw|ys%kf>vMep%#JUc4K0ori$HUy4nCebT|hUW8Kx%DXwgh~%+%~H$C`aadgW2+#&)NyTa{JKE^#Ku=fqQW`FM*(Zw`D;8aO7M_mV)q%ZUKLK<6oo3I@k*dP=oH(YX~VEORzTva|DLt`?pSTE-(EO#xqWwA6@iAYUfC_)tfSr{(@;d}0Xx{4JSNn)@2ue3+a3U}ABMhKRQv4>3tBVjL;H;i;x#+-ekU7-*d3deK}O)D4wfcr9q}>lH@i`Z->qCI7_+wdpB^DXzQYx;~fX+=@KB%X7B72{3RjdQ+efYX=c6k8qfWjVZ!G9uV$_wVm`V%fI@aCm<riw~M7HUj5C4NXfnOVpaa0CO)Cs72&SO=WhtnrVzTq_*(~GsLQCiXGYgMbR*cb+`d)bz>ZpbHqofQtD_>uhK8%e>V|oD6K6TI!w~DZs9MX{NRuut3_)BabjrkY#q2FEn095M^y*>d2qg)xc-C+vbQ%9W#Ahdg{BAm#hmk^jSVVz@ERV?S7%v>z2TSRD{ttUe5of2{WX7Q>ylrS;2OaR_6z4zAV!Tma;Kk{^e0Nke5H~+S?oqO>@wl@h|I|J?Lq2aeJ_y!?*pj8{7Zb(_g?9V7k)_&;#Iy+wHA;pg<yScs@_X8y=;F7)sfgiP#UV4Ku-yh@is_;`51_`1j2r~I_&hB};7+Ef1BkN;EfS=F9()iSE|!Qi<#*`_Sdgf#%2;43d(<qTBG(n2m<>^xYeX%C_kN_5GD(?|?B3b-tGQW*8D`E54gt#o!UC-VRLBhRHqBN+&DRYXTLPJzg;4A12wC>CAN>$*NGlf20-g<{QOLuszyb<7LplUx%?cG2ZJ?MnsX4PrscJ@nOv{1@VI;6vj*yBuKNt&x!C>a(bR;Sl9t6O^a0pd2(CQLHJui>FFFao~>aQ0*B$^G)(gevql)hsuVohpUE+BJOs46lzvJeY}2_9G%A}T^{A|OyTfChmmWLbrZIl%*nrC2C9Oz_z_YZiuMcSGh}%x2OD)to??lYwJW8wO^mlt5<1;WhXU(rv)sIoS-bZBl^`6bks3yuV+BZQoo4I<^aV2n_H51$_6!Ny-8+CLjZUxK#wI{ae5?Km+Y90}s3a4iMT{-a7;%$Ux&-0UUsB1T_)S;3ZJ;02g3(s#*(ApqwH<m?%3CfrpA*5xC!KF%?Ma8%cteI3x!eAmMIB@F4DjKmZg57AO=4wyLIT?z)Ti@v7e~04gqg?89q|Pn^X<d6nO-09u;G;ZZ6M&cRZN@*%nip@NBqPkDHtxJsi;{*~H9%5@1l9M}O)o`dm8e#hLB-(7n$gZ@1oNQfYMC;dIkjvZ?47`pDq+*)hUT|^ofTY}%Dgxu@xqsMRm=6r#X5hY}X@7(SBMcMehvwTguYzX1RLFL)K|L5J$wT}EA!`Wgx2VIlXBmC(6Z^D*NzT?O*%GX-Yhwj?FCOb~&UTe;^24i=FkR`W{F8TSzcjgwmFMVn9+qJ*<(j#|!-Y&Xx*xc?h^LuE){bQ8hykUg#+rB8{`{xWJ<k-2$zre^5VK-!#|FM0P?q$1+FJ*Mx&(0sEdy!kptuF2Lix0+)!(=rR(KJ;7G8k+?H5QxAz<+AhWS?ZmtVnE<fnT;5^U{W?Q_RxRdge1E(@d0V+hjbS`WHn-csw4ptjREC6UGe`#TR!+qqUrlIqgR1Vk~q_9}Z3+`%g+tC_4cG!C@abn4kbcgGof`HHKVrjiGD&&Ut(-VdIqGgB<xAl>P0!=wOra;djdj{dq$O`=4V3g#YLgz6iOa%l;Ri%g7#EgV5c7d;Xriz1UthhwT1e%jRA}=TW-52w(DZ&QU@KCG_T=W7+OK*xveKl&)jLCc;pdoy-ueuvsdTaJMFt5{W*VO*~VhLPhqO8QCYBcxG&D#X-bQSRNpz2~HYP$}GZYhDb~>nlMRX!{0-DaPQ#88G+|#(;piR(WDZ}EFv3`VS`r`8I5?^Y7;QcH-Aqp-?R$fY_<ejJLHcq*V}8Cu06-BE$r7a5Q}xa1uun`)%2&t(ixc@jm+*wN`!;SM1*}nfrOm^Vp74I`{w?-*;(Ij?hYb=NRVKnw7XSRRa=3~Y;wv@*yhl&KD$%rNG&`evztTdM+6lvFhi=TBzI18&fN=b=bmM1i6*+0guY)>Q*qIK19xALgJYT7C6feoz7ayB^T#M3-Hm2bi!yOW5*O-hziE6gC-vr9#D-d~F{mo%5?j48i^}My+<8tAe`I4>8)!DyD^crh`1<7%bZ=|6Fq@Q#?=BKGx=16)A(2SB61$-ab$5`>%^|R{(&x^t&&&73Yi`1tkf7R$dKGwBP&cuyRi+cMu&|go9?-2*M8`U=HICe%WSRLRnO2!yt*Q?oK*C|-z9MCFcuVEwYj9$5pj7ywBE90RxpwEE!<#^M4sPPzWIIbx7~MD*7n;MPv`Ixy-qL;><+ZD|AIwCh5fa6Ih$K5<A9aaZ6p!SL=d>=6J}y|+RFDZWBOpvnlqyt!%+g|DR49grRwruCQV0k}g<4ctWJq9OSPiCxEMx-FgcReY0|y5Z4koDTWMym#WO~V9iTLejnt-b)urhsCt1R2)>`q$}g}B$?F)`IeXa5<9L?6?{5H+cTmf^Z<*nw7}${Slmv(prDN~DeVt2d*Tembj{^{nRGOE*oCHAC7ceRnO)u8Z{PxVH6bZ2ok(x~-sYDX(;$=S~&j)3MX4hBmg_AaUWW?z;QT5@{u(w23IPYh$zYuc_Jhkz>njrzxaY!n1KrLNk-_tlH(6uT9y6<MIIU5HS}-c}N>mgP}|=#YEF-+=N7;m<*Yy6jIs@3^%lvdbL~5xX1oRzM-GV?KIWR<8C(9Q@reUBa(@UVitML&=B#LsIKqj@jT6t#5AJ#VhhErOFv4aN4P22;+ia=SPL#tkT@WPPP0)}Akpf!ix!O<vsxVKs6u3sFqdE-*#+2UlbJKq;o+quV;yx(3Sk_KqnWx6que!3`rO5@Mb6}YdO&}vq*ZTBHuk)Eyu4-e>)1175h^(i_w}tg$dwYmNpkMPwLh&K(@n9V?Q}vyb6)674pq_>idYzDLlMkF!wETT@x2Dl>PI!9CbOC}#*~PF^cMpI!e}8Qf`Z~R3e&_xD?{+-zM}7=Gpl3z+7&Hj&n9yhB%4eOC$u&B&p9xb@7F$I_h4AmxAkKSPoVoUT<E^_U7X%E|As|Co5|cd={%lH=DEFL$A1&F8IFu|%MvK+uRX>2<D41SXdJrO?WMPkuPrxvd?#TqyV={=N;0%vS>?9M@8@iSyV=OzIJeOEf{kK3)jFC&%%P6Q;}QMGv`fFuht}#+W@OaYF)Fy$4;?8C{lTmqUtlPQ!{Ja9t92-@YcdoHF-NZ1(CwM{*yx7z=LTb`wN~W4EYpd1a!e2Pd>>{NCQCUy6o>OP?ZIeXLpcT$HM%)kieqmJCI0-wdvMT6<i9A%S9z;BpOfXo;;oZI6Dme70JAh2d8FfY*B=~9FB98fv`!7%QNxH~G+Nc={aiF1|DR9R>LME#OBCB^$ncgiz$^fBBLX$4NgFFbgX>AD1y)<ND%R<kZH#*qwHQ2JmXF;8P0&^`$`Qt(0+0X(Bw5BY8R*_L>~xKRGX1NWt*XrYU|>HT8NEc=gx_8~2x&ktjnTrijp$-9*l3!VYAZLw80CJ8ZsVJnGov(u#%|@+r=!~Hqrc1}kvUNpP#0tu6PuWw7l43xW@$C73rZfdZlE$|FDG?tvG8OzQ6iC5?N||h*&Lj>W3g+eFGM)o$g6k5G)8N)7^^-pC?;_|S=8Ls3RMH1B0Nk=R&_F7yRdNCEEDnUWW0~Id0{XPE5i~QOJZRiAz@_JADDeSW@&nWFxVQCdHGP#$$B=Wqn;*EXp{p5gJ=hef&>VsK;w{2pq7`O#E&xE^jMmEOiWO5DOGvRz2P}XDHKW~(J@^5F#~x#R^|awkq>60q}FB5NyD-_or*IVNE93$4>moaikJ9)XmpjKGcjyQ)YOb(DX1u$Ok|TR!+194oEr~dQ%hsS+)C=4SvNBw6U1ejR>UHqswxh4x?nDmu~cFVmc-QG+T6X9kdZPaWxqTanAJMsL4OIx?mhR2D0C_*T?&dc1|h+uPv2R~4<p-D{LAHoED-4Be=E2680u>YQf47TCK+{f20`oCV`CoqkBwC^6LaLjw<e2Sx;x^|`lEZ_vX;G%i8yIV5z%GMkJShniK1(XM<gyhN86sUG8!3;Im)bJYoUx@C5XEfL~MW7i<&%(A1BWw?^N0y{mzS}N6ImQ&@?LL=h_V*+a8kHeLF&L@gKf!l9ieqdTB3-_`yl?_T_o$8JA(Zs?Oo$soM(|08nwE1hS)LDf#Coul+eQ)E%|qm^7H?gc~&C<y4<rmR~$4wK2vmz4x`>9D}pVt{ARNsPuShr4axC004tP02mx3n+U|wa4;5TaU>`o6at7+$qfYx<Ata+L{$*XV2lIMAOZmp5MZE50A|cR&Mi$Qe;JIB^Lu7<%+bXmHX++n7XHS&o|ezu5eWR=7t4qdduQJSuOL%m4!AWsT&%68=yCztV%Eti&ad+!LBGKiBgjs8{1j6$Q6F%-brlprgiYOLSIZzYbIc2M%#U0p+Y|!txruwW#+McwJiRRpQ?iZ?mX;Wrtum*;dmwk-43kk~LRp97rwhloR@?TVlYB7p+=u#kvYe^@>xon{dc+pPbT+2|y+^qUDggWFD|%rAgNL=WtD*2-{Z};z71G)3r6EYwui_z)3$WZy8m)yx2DFPhKaCJ@IzXiR(-HBZg3(>+p0JfY6d;^DU(j76n(zidDnKk)Kp@S(SV(gBW0&6h^z5zbiu%uGfJsR5!yi;#$>>N$;=M>>%@ttHzRGV%q=aajj|#1JkyA5|vfcMhiC6x=6=|4GEXrvBHqKzXS@k6w_gZmpec&)1#|Jjq;8UNm>vJHixg73Oe%xIwTYl8GPkblfc_>iwg^9RO95V0OiId7&T0?p3Ko2F0TSZ<5p&8^Pe5m&{n6T!L^s@LLG6D8u%wC#orV@Ah&H$*Wk}c*>1j}g64~nKhbVm?>SV=jih~FhHmm3x|&fu2cTUu`@JsfUerQNz+J}mdC%zK*c%TA!<JTL=d!FalR8Ar95;X3q<vJNbkZ#e>I)VpMny}e+><C?~bP)U*M;RSX*K?;9&J*CR2>tT@f(}i#TF3-~tm!p=WoWqcJBCv;^yR4=7vM~G<@DZ*ZhKBk4$Dr85d7WhcNk}0P5`UJiF<v=CR@|&0MEp%9PmIBn;+AT;SSUs3groFlp)pKMv~lvnMHy5e%Jc-=L;UVw#dos22p#6axT|61H=fK`jILjbg(@qLhzGKv9$?@_@#32cZ{uD#yOwD%UQtY_Ihz)&ri5&}Yt~z}yLa<}PS8qlSo-0%Td^rsLe*zs5K4r%(oSxh6t#jjY2-cb<S0j=>n#K@aI-`g7&PopZ(F5T$CLLuz_@LrFK*F2kJ7b=L8vu^Bz^D<1~BB(E@9eIOD%QeK6)vF{AA!+m^ZCDgHf7D?y7ivnpJWey8efR%7cX?kGe|4(BK6c)>8=bAQR+@r_<KSblQOkl|!MT?i#FjCpR$!!b3^<BQ|T+DB4|!Qy&B9Ts`ePQ*npmP6R7vP&4BT_>S%&-C`Ypc`dhbSC)Wg3ZCrFEP8|RMi~Lns%T)40-zx&$3u-MQzv{Xn<Llr>MB+UNPih4nG+egmw!KRkwNNBum-M8-(^QB8biCTqFq5eVa~CZLHU53v^@6F3MnY)UEY=}q<t(Qj(~R5|CJc97nPFJyh8NLD<{iul!h*zmK>EoA)a+@xjxyR{ZK3&YFBg*1twB9R+#O67KLPatlbjEyLZvrYw$@0FdP?S0=BQP047Owl1r~5y_8^-5IceX2!B$sJA-wpbdF$M<FB(MvgOvk2na;&gHrf-P!&`~Bo(443&auUCODhJK;_OBRGz7n09E*<6laa4qGGzmr=Ju?X2MH*t{qo<eg`Swbw$;$=eumxZO-5Zmotc)s?J)WZFffUAz+8qci}uLT)9=-TVNvW*Ej&I1nX3Yj6I0^D3%(Clft^5oTCqacB2~}z}wiHwM!9N9A#_U@HF2JF40St#lf6|moUQ;i5jJ)usE&A)o7Ef9bpm40*s3@4~KE627%Zd2=&b#CA@pa5R)`cm9s~D4|Y=kW^72nN^PGKBb|Ny?pXZGA4Zt=Eh$c>3~k|Bv1g*49$MSJJTE|aeq?I0>n&oCq!U@SQiyS^;7HVXD!~i%N($EK3NFNRZk6$Jrb@v&HZDgjCW&YOc9*fi)$F3dTMw@0JX66MMuW$3x}(Juq;;k_|JUP+Q{QdOi*2FVRzf43uk`Rvr?;=HO0*RXSa3yoQO;$S%$^BMu@)!ADB5p^&*cj?C=X1bG*G7tp4*HE<kA#KHy76~vCUX)t~`}h-%&CgH($^0dY?ne`AGoVtXr}~J5vLqPVQ9Jh%Y6kmpIqay{%yhAj>%pIOL4WY_3{9JQoo#4EzfguUOb(c6Hz*7<^IEd@g+$W*51+QKK7%Vg=Tuo;J|wfemyiM_fo^r*o;k>Rg5x+W*58?LuH=evVI%8})r_e|CI}GL+C*A^YnvfV%qeisBL3m3v2sil)Xu<<DL{ohPBPjXSiuZx-77GyuM;m3FLNsptX`@Vq|ar~>MZUlcg&=I)@Xqlv9tW(Y@sHqVURgAb;)0BVPy%|mCYJAjG7@w2Z`MJF)6R!Q3kKaZn`>8H9qxp*BshbjJ%yev&@E9;77cf__zZniB<jHmsD@*jIbDsWW|ZK=;XiqSLUDg*93)Mz#&{9gvE#R2!c4DP$<gyfJh8*~0<!o_4$j*Ka(=c6My11`Dy7Z6$3NtjI0>q<Btv>B<M{7W=}#BjA+RPuTZ33Cx_<``mL?Uo{xqSnXeH~9H8=$x69kw&}lJae=>6>%3nggwZrk}*yRLWjiup<FWj{CC|eNw2EFz#nl*F)N>cl)z3UgGR+bWLjybv?lEoq{RW3h)8EKkWDaC*M5n*774IBY42p>VlllrwY#3R(YLTq9axNho+AMi8%HuGz$n%>v7qPM+cBnD<nj?BHvQ;B8a<~gu<Q(tRFNxkc+FR=+$H&7nWHGPh44E<2!0T<cz0th!YAz1tUMCzbpfT*QoH*z-pI_3k4cy&2Q&gQqdj&P*RbNy7zh~(a~VEwn5#igDL`_xvJK7aCn4scQyR+Ol0BZY7#}P09PtFgq>1F8%byqT2o{b~At=|h)g}aOY|46M)<WvVH=>sRn7Dk(CdrK#Q=XL*ZXb9<H>FE?dT^K4gb2cM$)b<xs-W$hz_8q9qp1)-)s(O?tilf(!R`^t%fItRD1mO((BI>tHrgO-%^J#=Muq>SPXBUJoS`s2!_VwP=eOy2&Sc*ZYvvx^!LI*so3(3Y9+3S2llM)G!Vi%~=>c)Ircwr-MG8NfNW_SqhZu#Qma>xs6@DT=(-A@pzA#y}-ECGH6wuzYjjGR;siR7Tq+&e1eNtZlH><(W&&rEQ6E@B@KuOY`QRJw^{K&y-g@~#g_9CW}*2RuCH(!;*jzz7?HPzc}q11C5`7U2XDD*oK(|`dvj45FhgqtaohZZZ%a4V|FO3p3s#syz@yOzdb-n0&OgeeyI)hu=TD(;Ce40boKgUf;2#qRiGZ3S~Llsx<h$ax2};4Aq?GK!a{7dxAPJyjAkqID#S$1A?o#!95TC>1Vz;9_Gh>8QGltc)wc+=VnL*FL`yxa!Yv^bqjn(5?D!dlo<j>`?|pD+7<&r$Q~8N;pOIa5`;G2D4DXo^yaf%$N9@EfXsz4}xn*=*?n8eHTHY?IvTq;n!OVOyoEdZJw%{A5CQ|Ch$Ry)2;F<+f&_eUh`x($INh8HZzVV8lGV{5?R3r<h9Gsj#vT2US?qsAt~RdSym0`HIAxKy+2bRw=($mvy+RLp+Y-3(&%uFx#9MGhZ@y4lMi+Q<hxDTcOS~yBgfYehBshdpmMXeHewy3&H35#83od@vX8)NyvAg(IRqp7w=NIZUd)&V`4WAAFqxf%QP#XV`11VzSn5b93eHZ`qrG5#U(nlx7LaOH2k|rF_(>Yq;omh(s7$T(f%w{@P$v@6EFm9m6C#dU#YXW}RnF}=JmcgKI2JM`IlYW7V!TBONTb_!a$7i<kiZC!b%AV?dsX0-EA#jOUH>LBtwk)ejL7lwlN+sDX2l7AcQEcKk!C@pS=)be{ruPFuo^9Z4MJSud6Wj~J*89mMD}ocivPJBp#OHKs22y$B1yNkO{AYAPX=*7+1546y&J#IkBXbs)THY#T#8$OSG!r5w|K%WYE9BXH-sg1E3bb9J{oAe3U(F4&yToL2^-fXJ)<ieV{HYGs=RW-jDZ%_>#8E+HPQ>>a8y5LxDPm?=zi}u;e}G!Xoxc$WhMyYa{H_<6N*`(SJ$D~`7qx0a?Vh??2W>hTcr+M>k2qqU;@zk#8+BD+Tf~MyNWAnM`_&JK?OkUhHmZ<YSE%p>{>s{?_x(S(Q|+`LZ+D-k;;@OP<_nHA_bS);KcDj7T_Fn^$TeiK`T-$2*db@ccPKohY~Khy<2+t(KG>)#eRz|FmSI)%u!2J;X!iN0&qF?LA%17_HZ?fE#U6Nifzz36*aL7+jy9on{@NGtL(I*U<#<vs6!el97`b#cqD5qL+>+fF%ke)wFW4o<&i-+$dY<`gFD2S=w+G^Vb*Q!aG|n;Nf6z1h*HiLniHPmc9(8Z6e|C_Ni?3h?0C^E73cVhKIqI1^A*C(Y(@;ti-D6?ywef^T1grO%IwPjM&8En1C*nTVaqp_2Vq6|0=!^wS``dL|LC;ProD6mzK&$4Sef~R0UrSSvd?s|l~s;t4N9NVP^30pfmA5E;{L@)jPJTjDm;_GbQAwl813+4A(FX95Mc*(n##ux9eMh^F$^wpb;YFyFy;_c?)gc>_yS>^wVMOBhI*1ddtL_%uP_r2KI_%B=g{+m?;-2JTVluwPNzU`8rx+mLwt);jt2W@B@i*6fmPiMgn~NIihqmMr-XIhbM-flCqS#wzrZlrtzb{1_dk>$CdnkU<Z2`Yy_j7+|5x}-tB)R@*a?T!hoY;@ah7R@fO(M}OAv$YG`Gv>JGBcUAO>YDhbw`!#3R>9aDbx*1`;^*wvdl`ydzn$j&K`5d5*J@BCwM=vrf)QmI+>NmI3FWIT;Q&yX<rUgj*KFeGp(0ee%{*w}!1|Ubn7k5-ijbJvi4dFN4tzEYm#t4g}!Zz%_wGDHpj^p>!ql@wp?hjF3emY3o}hXB%T4AN9DM)u$afl9z7|;uP$@5CQ{2nR(*|5(3%Zi!h6*2!T+Zg^&J;e-C_eGGR?%Ac#M}mtQ6Vz9GkmuDE@IOTGko@XjY-`rDDhh1qzmteT{56I6kOK<BRJpw?xE##Z_kPM1^}N6PY$EIGjv>aQa!s~?re%h~23;E6dKFAoVE8P%%mTUf43SqIUjFjp6Lgui~(_aA%IQ=RCtC2r^oNm`&T{qZ7<5>~K4-xKJ`^rQSm0poolrgL@2ICkYV-t-s-2JXxAQVDgS(&aUbJjs>Q5|{GOnyIi_M3@*upS#^}Qd|=ef5H<`peJ04Cd!2N1{&WLI`;&ba5}736(4nr^h}Cl6${25)qIh>EQ(R)xhbO)fSRq4<d4&Rrk+rXGw6`~rno3N{EJq@4mQSmHGZ$OrwiG<<3=n=oF4=R#3(&$d0M`3kk`&&*<?5N7rGqnt#uV~=G`8WeLBau#O%je(-*3;G5?USbsE_S&q<U<q_Fa|*`i1oV1I>t^$3r`wxX=wp`bKkI!$b(w^Xc9v0WVD+dz-9!u<73*l>~liq<X?iU+c8KUIEte54us2z~B7n*SvLVxR-cpomlM3}?mZui8arur+%_u&U|rYS@vC-!7Z{k0J->&6pVw+!y;9R{q5p^bf&cY29`21RQz--zAk_y^`=cVDia7cv|97E%Ei?->9!&*3|o%9NEZWv~wg6UbRjWrr&<@XTuzF`O;BSr|!FM)I7I}Wmzm>^D;bRP_Z#SC{4~2beaz@`@eQ|YpBT4U=`_}<vP9}EAN^zZdS(YVSu8kgKAyg9TdH12*S|R4nqco?C}qdLn?5KMtY#dz#vWsy^>wEJXHS}kjPgFoDO-_Ry^}kqC-^AJB9t>0y&RI%mzNj$d)1orP9QzuQ7nIma}ZWKKToHJ(2%ubL+P(Axcsqd?_7QAVa<a2ZYBIG3^{I+J&)xumM8&9&Th_0jO5)%!?1y0ITt^ws$V;LB(p#Ooh^!$8ZI;7J8E#VdF|tos=aeHYG20ajJZoE?wd}_GBppR6*<9JRk$w2*YS6EHqJCJ`ZrG+L4Q+!vw8tg(;EiQQv*k-jwnxf9{A+<5qh>uS0Y<Jvw*tYNFGsQKM&PV#efE+QUHV!~mDpQ|qt^c_Df#qsvwQF0ko$;SbCB(vY>4^#{!#84$jBj_q}uIn$m?$H|s4%YdeVeP{n+Z?FJ2u{C44YsaDYk`;uBOBh*@mJm$IV32AiIMChXUclR$DYn4gW}E-^2zTo6{hZ8n23d0_#aH=vs`AuYtlX@UQ?*o~vh&~p-cy-Zvmz1W@hA8<5}QS+BId^ITj;1|%~)RkSFMVT5kQF|dOmGf-f51VK@Y|;|EyIi=R}Sf;-qhVj}vd~cE3;}JOK6yu98KRZJ-jI`O|ka-5B~K<c4~6WYp1JzZr{iUj{V4R_k?NWq~N)-VySHZqzRT$hS7UP21V_2xy~OS*s?MI-qmBC`A`eZ`(z>x99XKJ)$zGy?3vzy??*1xA^6WV=Q`$Op+U!m7${$3R0xXz0T>vB)7hhGvPg8&0gm9K*3QD)c4;Uqy`B=FOj?o*kARhS>U0G+_zDK_ZYKbPemnYHwn%;y}XnQJ%+7&#3Zso|7_FOWQ}2Fom+Dnaa5bk0IGrGdkCjz<Q-+rSL&yJOk}?_4wD{=)6exg&&sM8f(zC8rIxLnc$<S$3n@(Bh+T?^N2;}fg_r|n=J$K#*Y(MZq7^}Uz;!oqQDj8Mbj&Zl&MpTxHmET`tAjLd_kIyEmN@~L8ry(2q)u284bku)_CL$E5F4+L&IW+64QqVl-$W_BhZhpfTn_-B3kPPEDf*_uJB}nCl0xb0#x)4lk<Wc8u7zHathL<#W#Ly)P;&|?E|0;9zKkC4tPdRi)``F)@?0!dp${yF4Epk(^FjMQfQ=H9_W(r`636`-fv|-DG>_cD5cq9<nA`>fLw_X%*$QQ-i)xuofI7hI3VRFEV8IFZ;O{!f53aSO*!6%C><%*Wis^Az*eW^AjwDqpgNhPBsw0UDl{~-|lu}weHHtF*WRtL~SP^!uYh`IjsK*1+A1t4`*eL9Wrb|AKEwRD&sb_Egy3V^|<);7u%SymG(g~<}e;~r*$D2i$lEkL`A&Q_fNkJzl?YhW^lovCOjl_1iR9#4;&wrir-J_?_ONA31v>LEbvP_C54ZugQ$>tqmau()fDa<f3$Xij>!%87!3JD;q+Bj`x#S&`|FwAz@lR@llhM%ZW5;~A54ZP7zlF3qXq^JghUR);1*V9Wx%b<@1IFwhJ-_SX*4M4AZWQoSCS%^q0M*lu+nwVJ?P(^IVQi~%(jyig~SqvpCZ*KfgHMq1&>{)FIn<kcM1Qy_^@~r{u0>#3A&_Yj{NNWO-t|%q2ND+D6^%{2W`;AmGT@}p5DA#yHB};?K(teUXA*Nc^x$Gxw%d}y~I|j|g3i`@9!)<y24I`5%aqfT&D}?dJk|<@n!39sL0(vRU?mkS5qge_X-BIS4jObe-#1Y5#)(+Ju>Iwdr;M7)1`l(86B2mw`;HDPJHZnfpT>=<hOSv8I4I^SqQ}zG>7(T9|iD9!v8CZoTuwZS1;NkT=qm@fLsFfg&D;)BTCElld|0C}s`QBPVqxY?!e#3dCKGC196aaTi#g$<bO#qS{X?lED4yduSh~Y8*(F<gG7;t(p@ViJXHZu?2F9M@ICXV}RjQ$tqyokrqYe(N5sekIjjjeF1l@V(8JYJG4{Z9ehcT&SbB<oE6@<>9|;K!o3zjVvCYaT9rl`iINc7b6~>XI_^%}cV?yPE@CH?m`I`q7*NqX3SzdH|uz?p$+;`Sqpb&}VEpF@nc*@BcqUyv~fs)PvWP4IezV7TYdJesHVm&5aM-Zp?QWtI?v0(fd4ogojr+px4Zj^_y5jS{?=rkPX27UAYw|(~0a-#WK*vumYLl^fK67XBtoPjFtvl&&=FABBpn!FDs2w!F%%ke1_=VYu50_VjnQ87mWs)pPAWW50gC;$<j!!BOO}dTffB$Cb^eW$HT0w-jEz8pHtufzD%Dl2{z;ReqDfSBUOFTFuSNMG$buR*MuX|5tC0sLIFYG;UKn=>5iqJW$!Xi<Rx?IhVn6Nh4Ekmf65Ywl!clfKovXS)b5RkI58(Mf(Ar|5=|E~=*wZ&k&oy~4~e3M)XyHo`t_?h9?z!)#tS`IPycZOlnB*i&FaqDuuF$%%EgrxzUaxD?QTXhkJF!7zdHM5<DyI`OcqbOgFw|Oah@S9Ad2EJbw~(HyfXM+WW)jU2dW8To1Sc?L&LE+45SPt0B)83y<bLH>8}+V<4rlfOF^x|n>9-i>Zyd++{_V%gEkG0Y;P(U=khQOv7sE78UvWLjDH1o#mI$e+L5PFQ`f>r7uhgVaM&$ur1-Un4z#k8)?!HZq&c<Kw<xChW2=n^L0nnqsO?$Li5;0L`&3M?M?m;e5YCkdvDP;>Oe?^pVp#FCz11|dgg6i`;BE%#p;|EpX6Oe=g_IJN$FXjmn-|*c{?d<eLqiOD&F>zV#1}OX``XSH&D62ImUmNZa#TTCSIh>1dya2&bbyWaq_(88S25Y(9OmyK{1-w5(Qaz;4(t2zcz6!)ZFJwNf8f*z9-l#v%WWJo_&IvPtlU_*BGTD|3Kyx=@~w?eq26IrGyD&73U01=r}gCa1q6eGpu+ZTo^w?t;HSAU;5l4eL{ji>r3Mb7QfC6QAg~zIZn4N)<Tui-X;6Mct>QmAQ@QDAbPX8U@Sq^?wha8fG07asRo7t$5}CS1y9+ARn#woaeMNjIUp0hM3UlEgtcv0Bs$yva>!)#pjHbc{i4>&-^Xgt|-DHjio;<%<>E1TM*ckIi0!A2oQSbIvHltS|p*!mWvvl)`JhFy6(6e`iurefI>tVIsvtkP_)ZZk}FOOUA#GrJ$OU(_~U%GB_-v+r%K<{DE?$#RSr??AB`O`SUU~dwv8}<}um)DrVv#^^kk-W}2%nQAvO*H^=^d0^N2EwO$p-ToRrP0&H*Xpk67oF>BPbxSGw-2qVKxd&Y3v%>W)3-3OinFdsu8_s@8jGwOwT#72=1a$sO|jymVZz4-aLVrB@2DwlKf~1;se&H%^d#I;ya|kKC7UDSuHeR+G%*YNfElU3LA6%Eq*ocYqli0Bg0rlv<O_n#zAcCkZ!~y)ux^O4IrTu9mo%&NmNY=DVDw%|;V$aS*+gr+k&ycwKNI`BrjKh!5F(^+qj5#_$ypC81^HwR(*mG0r0bbhyxTnH;LfADhX0K9?o14R5GJz?TtCqkvG?#C2J|NCG92<M3Ro$7woDGf=CEnme`1yG%B7ll^0fEbA5yF#V6(>V5v&pEBS@Z%_^p=R*(rMai`c_{*Tb+|v$Q&lv;je{4w+XEBTS{(A4bvH?ZxRvt@`X%qNWi17iuCa#)=F{8@a*|01|jMLzvs?|7MnQdea!1)nL{8c_O!o#`EYbHnYpEb*iYs$7Sp`RRnOV|Aka4+%V&U%Mokzq}y`v^ZzA?s!mbdCAz0hX*hC$O*>QXnxptUSo_tCgK8@R5r3lV+HY$q(sc6QK>b~0*o&9BM#L^8MC9XY!9<z_Wl(DRlz+xAzaOS@4&8lws_qbq8<=kVKwENPinZq<OO8ZPp4n80BY_k!b9lCyf{`W(`U*xd=qS)rN;Ix2I+7@oq}BqtM^GeL{9QC(CPS-p8!3vz!N_a?4P?J1C}3c>C_NkWycv$KsZ3faB1+1IR!(9FKt)t=LQ4`YBqi8Q28bhkU@{G-fP#rbs(&{H@Z8<*%I3r%0!%?7Ce3RbJ+V}8UZ`f3B-7f3+kPd(H%1b`z`_!`U~F&QozCES&CTqZouq5)Z3l($M!L~Gp4>3I^wJ>dwj?kR`fgUC(h4_~(n8^=JBpjY4N_E3mZW*QU?(ypLr$pxy)pe5gzL3+HTX&$Dh`nDKu@Qj0A);23V@cc6+>p<T39ZHH|ZQT?M$QA8bpESN8O34VcAqo>hqc^v}2N<PLC$5CZh$jZjvQHD7*KA8hE_3cksI%ByKubMx^RR)uu(M*v|$iphuZ1q=4wVSS3&z700U74scDJxxZiKJHC+)n%o1TcI=i8>OD@~_Q^r!kJk|Y3(jnRK~LCry&;6|I$B2^%#5rUJa59F$(@AT=5M3~j3G^1p3!Sz3rs^mh?pvQkEmS+27?W{rd8napoOUAzR;^Cj_O$qK*rP!hk_YT+%G0JTXAJLWJK!=;|xsh8dobh_54ANUk9IYj^HdT!e>~J#d}`m(blFU3_&OXf-aI18z}vR(;}`ph3^RkpG`sLA>!E(TGGO!gxJ}#Oc)F}Q?s$7sioEm=2t;LDJP5(eZ3B1Fa4!@<jokdG>L52Pav@2&FYOarAB}pBuCyg#o~90H;~`<IpCqG^Dm7<G29Qe3*^H0X;|S>l0$4$Nm1&)^e(C49PN0p8%e>qYj;^GVf-^~ECrBRL@kNHu9RYCH@j5Yrwz9Ohfy&_HZ-Y{*HJC)(5+3O94!Fq9)-|L8KivK$jWjGMs>u5Q{G9|it`|X4`;#{o`%K<sN}KIz#Suu#bBBar^tPMkViiIgKu|9F=ui~OXk@_oPG;dgks1m*7Q9q^Ti~1*k@G`I)NZ%XQ29n%|x<zYEkEtp!Da{ccHF*=F|@@7;~v$cvf|!?>fAk;-TbQ4H7!$5Cc|;%9mArqk4u_twX((QLF@iBOkm&C}<jA5^h8v_^sn&F<2S2S8*VvD)>+a0d6xSgTBgc2pLz_iNo#%H=Q5ty49#K$IggM<vzWZzo3<>R>NoeQC}2>!Ex<Jpga}$MJ1)f)2gNcI$k<J@Z(X#izihdsEnw0sVi9oEr8klMxH;ycnz$I=_kU>RQ9E>mZ`u?qt(##LCR5|v78-q632gWny7jyX7vc)NW0MEF9qH5oN0`2?HOeUy~R&D(b{CgPCLu}<|YX@0GM3^F4Z$^7+&fR*6zYQO%eCbu)#T?Aqt)VqCH(h5lu^+ZnOrE={A<liRzdOZ4>qrCYq;i@_3j$<&Kl3eF4C(Da4AnEk~a(9F2CXp4Ri#Jw-?MN1Wsb@+Szylfo9zRPNEdUh7|yBj!3tP3SiRe}FH!&|J3T$~gz@RfZN1R7ESzS8evHq_`vsOE@#TbG?~OkS9kvXD5d97-uIkIZV2fJPWpFv?j{GMG{6KVI;dIb(tj;of)~CH)gE)QkNl=ICCY;(~W!!F^L`s1GQFdts0KvI(nZ_ALhDV$3HYe#fYh30Xa4g?c~%maLcipJ8&iUA-|=F^Px}5X#zcG2&&JSlZsWSO4iK7oHX?_b{WI$7sT^~BV)nFUtNwhKG#VYKN)lX68$TOz)IvD<uV(VP{<0J9fhP6GlO2Zo#}OzgCVmw!oPy~@ZeJ%JK|I@gOg}5V_hGjlNrh6aPQYj*94h!Moz&<?Mkpr1BP$v&jGk@r8QB={1$*ucD(~4u5{`l<dPr)Q00o@e}zAZA+`JlO7$09m4{dfoo^9PK-h&z53U+K@2X@5E=wD(e^|<NG~1)K%w-sudq#LB-(mF3Kr{%CedlfB<^kb){l9^Fal=s4$w{kvt40&{X};k5XK74uB`*s{(IAZ#8F3M~hPsAUv5w@i0tHrrvHYzy)?`1pRB(&RA27s|Pg=%`k5-*N-ho{hFdnIHnt>U4liw7>D__ft02op6)>r1}4yw*5op-eh>0c#!gw$DF;M1dcUFNBy;@GJr0aI$l#+cq|Ivm(72sF)wCt(0a;1Az|NkEhE%{0+yl@>1=8`JwnhDiE@#R^uvST=<xmaz8Y2?#u3cT*2o3-37nRsDp~xbBSqW)$)JA}(vRrLtl=_$AIraT)(gQi8z^+K0D{Fz}2=SSP72I2ZWWRe^cWL<^30ipnI6Jmuhg*<acMdg$`!1%qg>PccT*-Xr6SUcKm|tMU)yv?ZxbGWSW$CBuLK*yXOcS{q05xgFe8ZJY}b@y!rvB?wn_V%{5$BU+MT`{E+XMZrh_5iOB6YDc~VkL*E!e#(#U!wLT>*Fx-`sM7_2gkzpL#o!oSMy#UiDjtrX^U7B!fb0_b31N$%T&x8eX;Mcz(GRAOO-I)Z%o^`q%LkL)NG0Xwq|+`jpVlfD1SJ{Pwf_G=#0!CNaBD2fPJ!6)QISD-iYYXB*S~KF66uj;d(o|-P{_ta(Dp}K7$Gj_VOr!#e6$;=d1tx6pB4kC;Z#nrT6Rjdd4o)qp!Q%H9|}<iZKNTs$$W4>#Yg17x{lSdIEbm%)+ogWyPxHYfo3JSVENLv3?+(N6@joF;=>uBtXL)J@ox1blNL}F*abAJfGfZz#7QyWhC%_Y4q8`%p?RKkolyCiFuSZsKrp7)t<{+IeaJ>wGtgz@xSN{-q=WCRWn)&S|8mi$<{XE%WCDsR%I5%gT&zRR_7qpKi*16_dbdNCCp)zZnDRtW9W9cJLHa<XbqrH^9Zc*JeQoH_Omdnhxlk)S&k9sxBa?rfv{hhJSX-29qO=C{Al(UCNgbs<f`BD{ZIJg6gj@ROIS=~K0;a^M!o)<W>j%)Pz8J&Rjr`vvv0l^)gmwn$OeiCL{-BrY%?bP!)0&bi6<3Z8m!{DGnVGG`R7a;NN|Iqi8$26rWu#26fP8L(${WN-$8|~WH`X51vxIq!t#!{ELu9<h2ncV@Aj)%lvo-Hn1zdxD9aFR08WjBewwUr!E^c>cIx$zZn9d&!b2X}}KwjYC*$&4*mqswTekWS;Dq4~V?Hhma8wvL^nKB=89*UY}8)yDA3*oy)9)Q%}@IG`L6VdaJoLLbreYO*(#1bpB<&;FaxE5xc+AznZ<35H)ff?eyzp7Bby<(1drLWHR-jpTVucK3{kYCjST1;!orZ<STkw{jj;F~V)I8-2SMXITf1EWuf=>*23tc}m}RS=3LtT?^M!)$E8{|2U#9}npu*^tz1D(2?ixoaE}{yB<V40z5i#H`j+Jm)<X!z?FVHWE-_7O4ZM9DFW(;$=JJpgtvP=qM%9%CBqyp)@s<e9nkA_vq&Tr|l>r=*F-eBYxuZ=ay)buQ#bn5PkC~LBV5WMJsC~D-D@dfss!)E||D|0t=$n;?kfyWDrDVR1AWOdSt|9`u3M3!Q`h9{x3HGs2TSy&G-`vDMY7*oseNO{cPsZ7Pe)RpbV2?IRJz;n)$`=xSThs?V1i=KXQl?LaNJ5QT~|`Zz9t66xB)MpW+Z5m+izqXu!@BUx1mcLqI_MlmYSOLV#VDgwMa`KhfzE=CJ0@v9PTN#lM!WVt*H0%mtXC(?LKG|EroV1t2>lQ*OV}Atwso2A3sJ1u;MQ3Y$thK;JC~;aGbefUspt!URWqP8z&)jt(nsJZ+X2fT3Uqm!p^`ug3fhoH{>mE?~y;D&F{Bb!L9Pqwdh@1ZRu1(Oe;{tX~J`g#8aEgOHZ|C9{tiGX)$!_?Z2Z!D+GKHlS#Ugn*8iDG#UPOxgeNx3&ycRp04#4h&D*cKFKK?;eM%wExGI{S1v)TL5}+@4tGp<H)c;TRtWhlF4M5!2%M@R}RYBt(xP&1%Ngl;|9^FZ0zDoOp0+P$X`eYsilUGt6XWAJs4LUmRr?pu3d@ia;IqFR|cl}+S}C2!3$^K8BknbXrRbUxHY*Ze^qaCMh)xOEQLw!|8i|}vt09Fhe;5$qDc1CGK&$oOTu=tQxHivd=3{Bfku`!)YnsN|I*QUlD!Bi545L&@^_#Ih>#^T^4IhmIfYwz^5Zs}i-iiF7QndC;{BhEC!lMR&SN2(XfD|4PAC=4sv2%N@zmk;Se9_)Ex9Ml+mj`Z#kGRkjX%~Fq#!x1Yaz_tH|mRczl!Lzkw4LzqhTYF1%FmzPziw13TUje7*%_DLq-BKYftMxo2xj|uiWtBMIT>9P-fyhsT0csaa)c~0<JHiGVDuzULN%K4@s^rq(wmWC(CAc{x%uQ?+Q?kFm~+Pn#^>#?<(<HSHiO?08-QpkJ#V8m_g?=zz*)LWef|XxSUWU^ICDB6;SilUS%2^{KB&`=JXn(k}>wN${ON1?QDeQ!w!heCl(%*(lOay*WR`o60?jGd!KIBnVZ2gA`2@GE<%D*{m7oflOvC#I`5tq*ln$!PQRNTS%m2Z3@67(GGvYLtl+t~$RdIxU8sR#&pjqz9GTPGK`KCD<m&bsJmJ$IgMxli`%_k*iw!{4TVwz#pKEYfWR^v6z<Rlh&*yjfJ?E6+-CO89M9J%YKDOnJ;RZGeB=E%=G02a0zL(Z6#T4qPa6c0D_8*_OvF6$1ymaP}k1z94a#LoIC?&n(IlY`vWEX7<Jbl+9_1a(xpvbiZ<}m^TXV4UpzDEjJ-$3S7SU4H^RC|s<rkANu0HD`bnYiz(YSBkuGh91LB6-*JEHgW-ih*s%wWMW<P{~8ixsX^TRCv3H_AsUAo?vg$T2P_uRL6rBvY(7mE0_?+4++TyQN#BA6S=bkCjC6h&HMcVz(E0Q*sbOzq~xrMoG;JkDl}&q;w~VFOFJ{WJJ^IuLf&(@y<nO*Y%~p~td+>Gj-)5tMwwchT0VT__d#>Uk?p|nAN(b#tAFqSxnFV%Y4pRt<>_aDLQQr$j|$DSt}V%Qzo)ss<lZAV!w4oi<S_P2kQjDavic%Dp)+Nr**qjzwhL#DPHSgtu{fR50ki8<@%@`SUpnQAqtwFKi8giv^?<o%;JC|C3|7*})2;}vW-i{6^fHr8a{wXp*u|76!4M&&ic9&?b7PtgLAG3i7WoT9ink#)0RD?s45OHIrZe1GyuLEf+&A*lD3q{4sq1f!fUrUejKKi-JaHSY>zk@lpG2)1*Eq|<D*XM=euXjA{pP8oY2&zp$Cc}Rb3u7qFR!dWG>}blQT+=#9>sn!+2Mba6CZegQPI1N1c7k_{;79`sb4vWKdzi=i$`+6)z}+QyG>=^VT1$0u2vZ6iUg2rZPXr0M_9grh$f{<P@<H1kcY<GL`|u%F13han4+HrPMg)O#W7@a?)|C)JG$?U$o;A{Eplkz9UM>DrQN{97bVfoiU4b_D<OwWhs}bTW)sHu#Ymc8f9vnhWTz$xsS~O(qI4+ij7OAKOBA*NXB;iBfX8-J(?W$V3(oC=V%Y~GQ?~kEdhJx>F4G%itHiUdu;Ji$?3kINMRoe&3?Lmdh7~H>fp)j;u&%Is2YQ2}a=Tz;RO$kJ1D|{L^8ae*&{~L4aVf+t8{nv(_b!fh_j`(-a?|oJf7H}J=c72uVDK`dSw@&S-ipA4Zj2?xvv}WCE_rZ$za$6X@#oHpx{Gkx&YhcV|H@hEiDF6x#KN^YQ|DNeT4J>HZE@ZV!}=>3$Sn&Uh3?x@)VwvEPZ4i~^k%_b^YT#g2$g-g?hP=<3-||7Rt6$;p<<EOE-vR)C!WB?5NVj-0{8XWjHkuI(Z~bq2IY2r!lR4?s6G*ZTMTvfXaAcniG~JcNIE#mc?U<WLJno%sm*D`@3b7OzX8CN78Agvt6o@%u@}fXdxXvkFuHl;r#exf1|e`4Jb!vG0S0R533;?GI|ufm#JFz$i=7Qjbp3gEs=zDVf>z(w1@*8JBXbn`I8$hxZ4Vp@S=W&_z50;F$R2|M1^DbvNV`M=K07PnaX!%s+;n5VKnUfL<h5<L$?a6-0vkwi9jgRac+p@iMMTPHmO*NIQIkyU=eZ)uRShQEGtRMR3)!lpni!aF*-*-%_bJ3fb=0vH_s6%UCb~a6BxlN?KmljEKpPIWQZs79j@wTR1{_cZ&ghQ$((BcRii`^N{}xX0<;0Lt(vQ0hRjpM}IEaKWNLFDwacW|sFKs{|^4{539G%npDzs^ecCH%HZ>GgQEgO-A5vq{)#f_XEr2gbC$n5Jq2k+C2)H5#T)JFgiA^EzX@CB1C`;O&xaSp;3OLybz<ZYIGMrGR+d}eM+UcBUu6r`|WrCvjZB1_@UWIIb%S`!Q^eJE=Un?fI{L)OIICzF@i3F)gwnFCCA<<nv1EqoL!;D&nU!vac}dTkOPw<_?LExD9!r?oVMh!q6FRQH@ZhG&5K4MW6(MFC9|&U||4$V$nAJPs_?eFsa@08?^5!g^o(FdE&V&;{l7LJL71L-V7XX3_GMW|5ntBa}Ct$h}a`HyH9BhY<O|9glDG9ZM4os79*W9CsWrlLme-Ojt+-f|pT*^$g=d!<~63n<2CzoF@x05G{<`qi7XKPtf7^J?^R}oXCNqBj^4%0CQHe0cr#bX8hT(2Bve%hK?A=2<2U09LtisHTvi-$bA|PL22k#Op=q9?Na3p+YG|E0_S?iuzU))&>+NTKIbBM^SjkNHMty!vE&vfGbG|_L0O?$yXq}r{X!+6tLt&#FDj|jlj{R)f{zc&tO+maHx-hV_bJ-L&=$FyupxkkG2NKCK>!Ox(-@0{HG5%x5EyTOaqQ>eV#U=DD5-?8+(U9O&>IG1-5>(WM~XG+sKms-3>0Xkcu|5QzKyIof2i@<2A!qE1QjQGZU+jc5-I6tk2!mCPgRCXvKOk2AyaX)0{!gB{v&o{J%6fSod}9$CJf<kc{D@!56vm=3sneUxZh6xqwqPWbEG0U9-1(|9DRBay`E`0G8Us__8T<mlC)_#QXVQ9S&XCi;4~TxdN3N_G6Xfx!f<J3Y9|zJo}ghC>?q1{4aSNl+R}l4>c#wFO%6MEb_TiEj9veCgL5)=<NJzg;YyCy8OgdDa8RC!k7myro6ExmJQ@ona7tzwFs9y83bjJ0!v1?=drYu7L1cHfuxE@WEFb)lil>WfY7;#QnttpXeA;eBsQ%skBqjQd>ER#13v<TfZ8px`{!ug{KA{JT96A7ku3ZChR~xQWH8Id<zO{p20R!@0@)xcUd)!Cn<C8z)egKxJd8Bh?;?_KuVTY%o`s7j&FgiG~5{b{C;9uDF_3OnX9@;7l_;Kxj%z4xUA=RYi)zeJ>#1aZm0T@wdR0`UglQcicb;|pC{LC63vRSRq=gtQQm?9@|dS##*v>zj*e~w|B%vB_W2ycctDlvq!hVQ$M3)2aR4+t320$XEG=qgB$@aI4Q!enJZrT-5wJ6f>dUGW-nf`Tm_#rAOMJ=&>{M&|?q$7@EWj>V(!E-dbVtZv3;cjym1?VJ4TKlX*LVtx_5_%wA9ieLIj1lZjUg9G)!r(()1V?1$MK1H_v2ha$UFs>Uo#_-Xd59`&_Ju49Pfq!$NCMO`G=K5eIWvcV(g?0LGE#4p+x!f&cDNaUEO7$Jq+fvP7Dt$D+B#Dtyqj$Zw@Npe=ogHUt;Dgg8l??EOv2w(O1yOkj-h+vQmB2(6N#v4-Lo?ZM@3otVP$gMfO29}vsLk}$qu3vyL?n7(8qLYjS7Mw#yo81;wP4!(sXAP$NB@{*H_Y#jmnacjp2r`V<<VaFVXt&LkVIOwuLc>!8w%FIh8%s#$jLe&VmJK_H3)*#%8KtXI{2WB<76DNqM7i1GXs`2V(i_S#_D=`U{$*?hytz^XAEeqi26GULt_$|aZ2vp4=!bF2b*kYSj;A3IUR_gD#fY(?QR_}rW!Fc3tG{W;x@!JE}Iy;X)SajZ)b2_d+`u}!z#n5$H$%l_08Wk5!S-L%d#Oa+g+ltL~^hcYymZ%3|Gbprg>N;WsKY2y@L2oQoh9_e5cX}c)$;#fst5uqmdhe&-dm+&WBC0L!RGmB10b}D1qd89VCxe=1IG>CW)AGme4Ss<GHDSmORQ7chWm^PTC)g$F+|74lX)?JGm_mP@ez8xVPg|h&$lHJC~&n?&Ucd9_-H_$5F=*PSG23A>MxB7?z7yf2LTVQ<`vaEUU2aCyRO{JhCY!pmoVG>qGr<SYLhRg#NKumy!(%KHWpcC60Lg-;#2Ay(4`k&Qgz*LHpf6Hc^}PVME4Qx!bTMH+8esFnMF3Y!1`NH~LPH)^Zn|{zlzF#(HM^{<KYHZs&@`xnZx+M(u1kT^P9Ivi+1F+qe!^N-j?J9Lv+;#~nx>9fRnmYPpBC(h|ApB*B}ORy3I$4;_45pG2;J(4D&vC@@$y#?XR~g6uL?@bMaJF6}DpTY%)aRRWbDX_P`YO%BeAG&2)hJaRM@-hhmCD70(YmXTE-i_@2vSUu(>%h0Rw=Wm@52<Jme8Wd}-pn(D9YXMjC*}Xt-pH(+$k%FO+p~hQ!ZuBH5x|4B1A=PdR^7#Vr3>IYyaL@M0Jj(z*PKvU#E2l9>PpIZf90M@c#?XPEznck0Vpxx#Ln^flA0rGxnUx}?){`35HiI{U+quA))Fd`KuUdA=Zzm6zTn!GYPyGzsSy<q&I7D*8(X101UiFW5)?>*1*uuisq`dOl)b-)QO@!q-=;AGi!%5if$2Li@aq$`>mu365bILv_D6d3;DshO@%bIeMG~th9?SZwT%}Pa6hmjGGOHMB(7TBcHju;Tn(|Xg6OlGqnhY6WdCw!w2UepU{<<ouYwXN?sn%yzFp~;=PSA{Ft=9UNJLczhnO5}@bHlp$VT05lY*GD9OhxPLJlhLA~Q_YevJ0C!ypwl^69dCYU>=uZ?Tu=NZJ9IE6O**OzkLGCv6e$7HAN}a4bSVowfN}Uw%IVAge+U22U%$S_1M>WZe3!AviHML)F>puopO+@j)<tcowNKM7b8c!zYNa{y4WJ^Jd^;frfYa>KldND$mdI7}NTHoLQW+k}GEe^1aI*DCPy0qfbR2ed$38{DQDvN5viQrHirU^jZX9rIpi!`uUulC&FaSsyvX%vVM;ywXG;7IFe$yz|eG?yfMe1I-Ky($4z*`4#E(4`e2s!U}2_L(V)Mv?9Mg;5l0BKgWqC@_5cMjBD_8=s#RG@(fU}MT^8q5$D7gzQ`Jw&VuqeRds@0`=v^f}Wx<5zn`PLi6XU{sk>?{M*e{6N^&t&qup0?Qq6j&|c@`TGpeyjSNk3e<qEk=1DS*W@8~2^@BXyGU_W1fYJDD<g*zn>2!xpzS(D13h%quVT#QlLCBCq4Z=K1f!BQE7wUL0B*Asp-3PJR7$@z6^L$h7R2-<cHoiN$bl{(ZODY2HPGs7O*~<k;cd36QY}5jLVO(MSZP7_1%<e7A=n@(3rGdw231Zy^x$kXLa|%;cfd_Km;rz`i98n|d~CIjN4pJ*#kFGRaEfCs<){$?T3iQ$aT<ek>2qJerDI=F=j?{~pV`92G^^Mb14Uk60_|ELMV<6>cOGnB_h3MDNe8YdBc{~;WmJ%{a>D6)b>%5n6P2JvZh>fBPb$jaTpHQu+;}{PSUP5yC_w1C5ytIRbLlDocYG32ssnINEs4{40TNzj0DI44!#N#jPLxoJq<C;Xqxp}p;p7}f9&B+p!pq-eiixFh4b~m&tm4bK(a5umujKTW=<czZMBNk-l2Mm*QzL6e=e*Gqqhs5^wY@b!)P`4@58cQHXfgU`xG&$_7BQ5@L@A?yLDHN?VBjR*7urNp50xqykzGi1jRHp<qYFU}qpBp;3ik52**6gb4v5slzg%SU8y=CZCM3ec4O}Ch`CQ)47Xh7N`4O_bVUAdq4s9B>rvRzaYn@Vl7TG+S_n9RIPoth>e}$ii<eBj0Dyprw=(D#Ae3n4*fyRIiB`m|#G6EGHin3TBf=E>Ds!HhwfT^;Tn9$-ysgpt&Ru4RhRT@3b(GupPU(vmL&SY?75v0Y(yzfm#IV0Y9)zm9p50{bNzi;mJq^iruKHB0=QG?hge~I#a)qV~FAwegV0<EvDVcU9rNK|1`bE^CM@$)!&EI)1RX|)VvNl*SYBTH*nII)*4LPvU|oy&G%57yctehW7YrNYA7jpp{|4izI1a>F4XTcJmxHa2QGKrhzJB3G;;WEMG<AeBxs`cao<|LJO@;bz;dZv}DNw_u_^FIo?uLRND@qhB!N6G=nlG(-uJiiW^ldgQafqOc9_J{fGCIpVJ}C={HiVfE;R*YlJ&{a)H=%4-FxUcDl~AE9vhfshply}EKPwgpoE-c##?i(-qbGeSvZ;i%$AX37aTS}wmg^-+7GlPr^W4%K-ja~P6ToTK@!apbpG(8$;v5QM}n9dNb10XU-mAe8}WBR@*fv^TzGh_l`(HV!|;HR$D9elAO6<+&k^T0sox5k*(5?q`3;iqgWo@iSfO7{QYIO*Y6fV{MEE@P>M`!Nq)Luc}zT>dhjz1QBA;phHI!gAj{`Fy}5P_`rX>JeZp+Ku1R=-gl_OI@ofjAp_vv`{qgz=}VA~v4nM~!2_92CMqj9ATw>2KC3!KBkEygZRKVdxbVpTnBfED8=+EZZ(%B$6+`H+7{x2P43CL~ax?c-DkyJ9>B6Jmx@-%l-F{^TSo_J4830!-2V{TpNG2N?K@J>^#S&dmQoRUS!Hh>oWRDlmx?}+dYg4~5wh&kZyBslJG_4SL^=hOXf(dD!4lqhXx&j?bUtqx_d)*@HKZZvfL{@uJV1Zt%>adc7GJ!*TiK>()EAfs0{_)5Dmx&Y3$~(Z60+ilH9};R%fl<yyu~0)*=M}1a1qGqo<{|Y@-kLs<;Y=pzo@b$X>SuibsrRy^P6;vP?+5K`DP8bxMcc@*zk;|J<ZJAFsQiE#m<r5bwkcC@>qILl@l2h$YrqW7`}%1cUZKW1S#WQZ>M9r`IRHcKSrob2)Saq*_>*a@1Gfq^sSL}Ys^8vVL9d9>@^>*g2|t*7>sP~RId_C=S@NigO*<GL70(c-CZaPfku9dmC45>w^c2K_IJQJce8lM8NBbS$?-)WZk#WIFh@#dVf8%mGAXCq}3>Pi-0BtzQ;IwNJz{A~+QpPOF{fj$8AG08ig?pHDpjTx#0j?u6FP5dwdPdAhRv?N0F`=6-oI1_G?TX?9zHLEf2s2Cak{1#lY$OjI7pgb+?jd^ThcNM*j10OdWdVN;b4s|TsYp1HFH2fJ@fz`UlVHY^m%vX=4lL-QdY^a2zUX#T8vtQbE*j=StZ(JGs@x78x#xdmO4AhqoJnc(tv%8y`A4AP6{h89zNWi>Z#Jp886A;MSOZHizq&{O8cI!2v>D);K^;0WXTiL@_M$<RAa40fLqKQqpvF2k#u{M?z@SAdKq(?<YJf!^U1l|Cpf{C^9gjvI!@sh69wTJKpF%ah8?$sQvQsYk>mWc)$Oh)KvcDyGgK9Lywd0&h`i%DiBsV#W&RdmUapM+dgjp*ns-5`Y{eGNiTmGie(@m7;Iv4WdHV1McJZZobWu+wV0__dO0YVc80_(Ln?FPfen^B<?fj~y48jv~JopV4kys8Q(^#t%AA9}Yy^*DyfEwQ|}z_10^{8Zy;&F=Rt5!L4(id5v-<am~QlZEr0t7y^Sv49+hWSfYV=7|vuAsgffZqSEORwgeEv^d*fhSR@Qljwq7KBRsOLn6Kn1C2|4LHAt7tO85}dWEb{HbT%p+V%SrT2kmT*3LN)QEBhm-$M1fpTL%X`(($-xaGYhRtVtaQzr%4GVy+OkwV@7A^~)zoR1XRpyyBe#`|@Fm-FZYN*<UtZ?!w;`g<0M1We+&co2#2K9KI-k1VDXM$^QGss=8vS6htJ$)`@i*W9O*Q}_EjuA*Od5oE--%rK`sXo|ZByL9WUj|E_2F<E6LmgCBS%Ew*p(VBJ=pN5Ng2Lsq-8>%OuPj`-?j_~IlfmaD1d>O*>j|UPK<zTPxS}2;oUW1K(!Lww+B=ccEpzU5@)&Q~T#Uc2-fY><>SCa4o34pY#s0^?ZK4lR6Pi3GHmK;zR;ijvoCe$g;ibZN_kCKveU&h!R#pnfOfUn3yvgC(Un*e&65>B>oNQ}&Uzex%J@2|2%BZQGeFoN0u9ae{4cNBn+%Etp{hwjdJtnB;-n6<=Kvlq>Au-pfgM@KX2Cc1d<OR}Q(_yZ7B<)aq$(Jx);%V%RmA+6Y+<~IcV&szQ^9mwA}^R&)|rOTN>3@uzTn#?s&zSTeP%|O!DDmBwQF(Ap@WobSK5OCPHS05)2?dF(7<-P&?jK=$WS{+>b995%f$8{!3zX-mjDh6(IhGGDISBSxpTsEq%ox3?yO^_HI%USLW?DqpdYkKP!11%S=^zrH*B;AvSd{6d8!jPb+LwW&f#1A{Rjn8+OCQO??h(K79c}`2W;gqu})<53V;Pe@BK`+#$iM}Zu8&}&d5FFoH#<n(QvXSL_^}IxHm!CHsATx|+RKw&Z#+!_JfHa$Jcv#&uTubCdt=HA-t8&%<kRoeh(YG|oeeO?LJ++m|REUowI7QM%QhMb96~R~#=BefrvHCc{$G#(A_o}HbKGZQRbyxsa95A7)h9Ma3m_?;_=zhsnRCYmk>eN-ef`Z)j5!IqmTZYvVYj@pEK|F#K+KFj|4gcjDhY<i~lzJD30!0^AJDMui({aasvwoLVLkU$dt<dogk|fGo8yg(Ate2F_7?h(B^R!n15aKUJ4gs{qf6O>T4VvzKg?`7&jPyO$76>u%3Y2B}6NYcm3Nd0#ArS_zc@x)<%+KyHecq!uVq*4MO@ZL3mLH4u4}-a#<2sEuaC472c{Ndowp|%>cCQLvXf-LlAhlYjf^5(DYZo6K-}^bwp+9_M{V?N~p@1XRx+O*3_88|vXJ%X(d-YQYpquy=5v_SR5264=T);%OA)(QEVNXtGOz&E($e_aI*)lT+sk%~UUb_cw*p*_2;w8!4u|Ok%cQ`Am7sijC+j=;2ulk-fhH`(>k1d|;2<rU<Hg&8#DgZD++Of&1+PkmE{q7kVjCV(1t)+`6MPLl{ye^$^A7=<9U}H~RfVLdS!!*P3KTLa3cO29ct*j@(<X$iqks30G$`<x&Qs1;V*d9lV!eJuTF<xarA4fk^_SksTKFB01m;QNP$1gA^h-`|}ClVNBxx!HJEZ|IlOej*%U)V7&k}>K|#1>4E7x_9~X-P)xVd6ywAK*(Gp6A*0DohShyX25LP!zorj#F7g{SrI*K@+7H)h>1B@w=qvprF=T&j)6rD{#--p9dstO@~-cCxDnmr6>Z3qZl&uAstkR*4h2q3_~!3_5`y+*XX;+A!;V6IbEtQO&1vm3IQE*fO#188Mgg;hQ)k>p~0(k2Vkqx=HUsqgR74GEzI0t4jOmA8-t1T8%_^`!=ZYy^x-uRF$fj-koGo|fid-I!`2PScjAsmT!t*|L5XO?(DO*0v@EwuQhz#0ybY5-l9J>X!9O;uy9B|%ZeIbef}b9Tim=qi<yEgsf`7P3g%;aGW1TCzdOU$eBq`Cso1?W4Few1(%s1Vx2I-x~v9eGsV-qYaTl0@c^*m4<Pue=4*5fj@&K=46`hp9ACG~l_|C-Dy(4^3H$?ag}+E!(rE*YcWCCjnUUAM1^GY<TUfyv$t2@)v;E{Z_0*TqGwgrlOvbJ5(~K`R|U##WQK-K{)RVxwouj_8Rf9fqXewZle4tF13iy10ER1dW%A`+^11++(Q54iFO}l;&EO3^F1dEjkHbfon2B?8SAs{QII1Y7LACh8KK&_WYJ>P`w2jM!^ri#hX*s{OG@bK|>b4_7IUY1~mL6fm2<rqJeSyAHF3QXWy%?!sqHb!&k!E@a|+}I|!u&;5Udes=q~dp`pP!t<+J~Ytw@DdIc+(iTEVlvRk4Ig~gp+Bho+>smVkJp`e(Zr-g-05}z!2`ZXD%o0`0oGf}JJlmflSd1N&LC;flYC8VF1DTOvq_B>RUY-WrP+JZD*zL)fad#;O6=RVKC*HKlnPS3rNMC}f1Z9~g}&`Zb<O38bSQ3Q~>$qoehG%z4by-SKebWChM)f{rGXZhe&V0~^Sk%Bb&v06@zel#|l{}Pk8xs`Q-#*=CT@6fcYJDdAjP3rh!Yrj-*bJ{k5<t?^+!|4{iWJs?z5z+di(Ud*f&kX6NRpeTWbTot!5Pzkm%+Z7zYYFRKQgt%yzgQ7JK3-;iso%TtK$^K!&Ahdz*X%r3ZsOQz$4tEPMu#rHW8znKf?Ua!-f)-^(8DW3_8k-|mM6#1Z0!JyZ6LCSf0vN%$(!!Nj-9@v356}TD1~!<e`u}mTujKms_P~bPdXpn3tW2)#f5IJzh7BWd~&&W8nNK`Uk#;*s1}p&U3k-_o9o$HiYo*)y0Fz;Ia?XZU_k!i21uOn)z2&iGA%LkH`9V5ABnsS?Le0KomUQ;_v-P9T3CT>Dy+qoCV>lO--y#mUyWIk3DH<74D7gwt~5~VL)ayw*L+wQUTkaU={I`sRI3jY13ZJN99x+$dAn5)yhzgn&K^A1r#8Uqu=*G2Pp|U0<BX*=XUs0ZMUw9MFxyj6k4HnT6=+AGXI{%PhS+r;tXBhhWP%>{JF=fYhCgtAJGtv<@4Ov!U0ft2Cr!$`_MFr@@13r;*nOdLH0T#(vLwWN7&M@0YK-O_#I^0T6q2}NLHNgGU3#-<y#AT<X<N{%AR0;fnJoX2_j6mm?EmP#0BBn1M~)E~V9aGs%u9*@;j{n++D+|cTcl%;dxj-WJaUB&qR9_>S|^Dgmd!zh$r$K~`-du95SNJ$@)MTT69)S`8sb*eK=Eku{)cWrz+r0H08gkp1=bE1CW-%vTW;$C16^g&;Cvi$gV=ylanW6-no|r-0>Qw5<jU5(D?o;n5zx~^orNh#B>I{aM}hXjL{gsPwMs^4Pf%GJJQc6S9C~Kd!VT4Rs#_b*oFULZPu@xUD@A2n@dsH$2tBK+qY(qFCUL{nufSyCRl^WP*-7JUEI391R!UmF6(;NTR}9@-VI6q)HP;-zUB0al8e<K3Zo_fBqfUaV%3vV#!WTes2(|l-RQ1^`mW)9a8_NiIGR#kvQ!gy*L-GH)7Tx1VQH_rEJ8CalF6sc53T`sCO<uu7>zR)1l~&_(L>t8`&=*d$Zv?81IQ1cJ#7ivhsTiG!$7>|OK*Hi7)^Go3>uj58y%9m^*`Hc0FAeq$r-kVZ$b|&OWEf|<&Js<M40sHGMTtiKYw|plJ&Wo@1-Y(3J~VjY<R#N}ynUr&;Gf#h95W{VXUTpy%ThISGx`l}GBhAp86)~|Ov$mjH8Q*`?&iuBhd8;>`%x10Yk2ZDsBVX4i`$TK5&#hw*0!vry{2X?5Yr17wc#cvA!IdKmf{FEXdH1A%^l;yjswV$rad1%V;fp3EwXUP%SgXT$xnee-^<+j5f-+<3DVqPPursDyOZMj(HtnR)puuaVy7L!<zq#hTW{1N9Iqw`dfj<q0p$XP=-o1o+q}O=jGLa-jwQh7kda4>PuK^*mLJ-QIvf_IQ#69FVornyk)u5nYwJ?Ll%HKKlLwM(t!FLh{UPNd7F{Z#nuBc3MGEC>dIk{@Vg#L>x2INrf0bqEl87HB)JM}&DjZ8Vu|MUxR&-n<C8Wg_f7ZQTy8+X+$}J0|zL~9&KoWTYh5uF^Dbb=QH>4sd<ZFHKo!zXdM>5ZwJdw<6oUXYrnXH8YsCbL68z9#;Dps|_aiS^ccItwNUSfIqj|B2_Ty73x4UO&3!=>SRq?k64ZI2v;Qvq)TiSc@UBaaKPz_JAqHWX|nS3#<|8!zvjsaR`%CvjQOhk*n)G;(6_NIY#MbyFQD74=4Fwo_*k``P0z4xgekPPclj@ux`0^3ws(SXD-DOnt$C!etK!f`GgyElG#rHQl1*d>+H&=X~!83MxCv)o{jT46t1AW$|is($Z5eJD*`H?8gbaJHW;IMxtjLC(y=Z!vnu0+(2Sl6V5I-)7QY3bI-=%c2y8jmT23;BaT%Mb`ct}@2U&yhwVlRZ);YYfE`!entX<%O9Z1s&ETRhv{!0jtvFCg%b^9>_(VUvy&693%|vvZW$^3~rLagsne&<ye3|XIFkwf7TUL;=2(*(vkHi#}-LdwDVys`wz{=a<^q&sepcpM#KlO;PYR7R!-M%uAq}CTk*+_PMgfoOohH#wU`>l8ybz0;#l2Cq)A0?fiDvgw{o2YU(1=g)%siGRWqpt>K$tq|dkF_n>!i8%MM8Fxji8$V>^PZuX)9ehtg1%ZH17N}HvFci;ibXZ`A<0t=UxM=LkuuiwUb@PZ;@NShhk3?h2i%=K2u?WtuYu^NbxD>}4UJQ3Ij0&Qr@-hG6CGWw(8MMUUHa7!G{BLryTeuIaR~+=k2-(rVnOjuXms~is+k1D;gq$LTrE2;4ABywvwF-$Q1n_?f?S(1JndD!9~ZMXF<>d}-il<s-hkArg_VQZ!zX1k_Lm4iQ|5Q47K8zaBeh6k@x6w?RV!`}>Wv)SlDPy!z7}C=1OJV22;A@C)v|i{hhda;#UVBLvdT7%YL`r7qb9S97k2%Xw~(bKm5RE(z%wwZ+_L?>>UoW&e*OvLnu>RBgvxrjo>bL}96Y>VqP*n6Vh2=!$Lw2b%4P}w`2r2i-iN5JIfzlY^BRCU)~<#&7wSEMX{)wdzYPG;k#$LTwz=(P1NvF63f>;*8a%6$R6aiP9sZ;<tWNsJO4&{V20BqgYAkr-JCE_bkea@7mNpEjSm#I0(Q%Zdc9Pvl5`qdlN;laS6HWk1Vagc0j8d8fdZuZHYj&@!Q><%MlW9ZoS6%p@YK)@ibmfd3MZ&j-^`+WEF(HX^BIfJBg|u>A{n(2Ue#bzMfh{_avB_cMnVevQw~=XEJVQqUZy@JPxV{^@(eenH(WOk%;4eON#&A%6M=NBKiuSNMl22pDfti6uf$xnL@q*12|LRV@u>di1>nGp(2p_L}^ku-(PtrGDGYV4BWlPY@j<z2Yv%^hj#1s;NBa=&bBD+QG+@I2b9LSvK_zbTsv;6Ek-G<3%9u9_Q_848_lo8wA{EN?^g_jLB{}g>7eTnQuiF+7^`Hb&h@L**u6^n~YkN@?S&m@3GgN%TlJGqfBRIV_H&ezLCgUP3oERLX3e__eQ!_RjLUd$evAm{61(6kh4ZNht&Gy4-zw7ZcNX%H^=GSm6IBWxo>^-ouuL*0^RR(I@hqIX^D@kHP5<SnTbo>}TTgW31&G3lJ+2JYeaoc5uvCq2*-RflFmvVZC^_A^FnAO>!2k4}t|D}AY}0Q80Cg9G53U>7eDrMId<TPL=kg>Q#}N$K6WN7ijYG&lx?4XNyTqj^qE8c4Y+-Ll(y+@WBIHeuHpQ%c$#6C*q$zMq<TR)nQ2!s%4iC+|UdN)zf~xG7&pCxHf9q<O=$*WkDiONbP*PU2BNHXAy?j4o=NP7sJEt7O8>>J)fP%rgBl?J&Gmq{H{P`^!$9z~|PQ=t{`M%t~2JaOoJmi|qVY1bC<(@=~)Nsrxaip5ji>4TUEZ_!Hi5XS(32(n*k|A&iwJu6*fh<+k^U5S~&__hr4${<2~8cDZAw=D<*mo?g>uBigpiSpG$xk=9~H1I%SarqW70FS&*Bi+%|%K1F-T&t{c78dH!p5N0ag1Z%~A`=JUtO5&>mTh#BJ1wF<!+O0n!-JgEA6M8NqWxpvM1R99(0>{dh?O%pcAFTFGrRW>)`>H6V%2(B1Ef9x4IU$S;!}bwG#lo%?f(j<RBXdcf$&sEf^CgPGIcg6`#=El6^v^F@m<&gD;TCQX&X4Mn0chwq)+F3>-db44Ws5qIwd~1-s>Q5;@Nfv4C^C~?cF6U5g+=>b`?-p#`g|xaY6U>DA+|(GP%-Pdt`uc!A4$M<rFkW78!H%PD&UtKS^gti0=btc5J(L4V)`JVqcla-cN&=A5B1D0N>hn8A4D?|Q5s}-FdHw=K4lPfvQZ4)U6I>=oZKGc^T)~Z2h?;}-UFpMt#T*-4XUd+@x=tCqu8p%1l6x(CLthXLQd9<gi@}7<_K=1c#cma3@NCRk&RGR%)JCctq2jmC8!Sc5SM|R@LJ)n!V5mwQv;QXcpy;b;iDWZBb?kDQt~c_Cl@32Z@rDnaUSG(hKAh;p<VNvfFo>6xc~4Jk5B73KkrouJQX>)tYI;<X;>4aKXKc6vn3Z)q+@zX=Vl8w*;>+y?l`sy6!-EgHq(KnZ4(h?E8}RRm>!kD`WEDfe}^+){-MxANwgue{33=yiG?v-$P}h-lC8btbZkt74z=UaEG8FSKK#1mwixNUuA<e{rB3uJnE&&;*EB21pWVz4f`tP9TnjDn(Pv5aKg!Cd*36#<mSdfLj38i_kF7>41Zs9l;+sNrJhB=CRw^^7qTr2#p^>U4e<4WSHr04b=aU6WbgL)I#FXSvRaChz4<Oo7^aA#3l0c_K)se}$+!RKkfN-9@iPW)EI%;M*Odfy5NUrVEWeMLlT*gP0w?zu8Q2}m34F-$x7@gCPQ*PC4*P)SCT1bU%*aPzu8c4F25g_*5c^nk5^@9Hfsw!2!>!0=?^A?%QzoES%UC4Wp{bK~0mnvZ6?z2NhkS_x&LwU9S9W<FLIN`K@5%`{MEr)s>EPjszz>;7qDB4)Rc*|In4MfPxkdZlJXP`xVa90DxJrn+kq+r>vXnE1B6F}29CTAYL>oUSaFfouq_hTf&D<o+fGYGE=oq4}xfTp%M_C*xSy5mqZLMc6+%1a@7C{^_(56&&Tn&F%d;w~>kH4p=vRD)oR1Fr6A@4VdLE2#N^hjM5OQNE>phgA3!-4k^C#s1Z-!_@*%+^eHWUUMmjAi$qs*PvcHD7=v3d7quP-Uk|YLQOV-hQ>cvd6k+4|4@1mZWOMh7R2HEiGl)~+IO;Tl-)_f;)A|Of!WJ50XWjW8;Od8)u=jA6ZJcyrfEl%B;c7c&&&}LABj%Ju-odjSUGAZ6=dKRR4ozwD_HcbqIw_c6$a6cxR6-k$<Lqf-bg!8$_`-joyVwW#?t$(``YtDTE8#dl?gh-%Q#tQ`FjOaeJF%t!*g_c<&<i?MIqgiMY>1C)YxJ{?K!&P;0s%4sAC3;J$UzShGL~uDv;XlNAsh=BYhHNw}&6U$<NMNfyOq6@<JZOIvB1;3#?C^T~Vg!10`uYVPqp=z3hGImS^c!Zx`?vKD=L46uGSt)a4gjYb+Rcy8=iG86TlIsX#%)J?s~sK@Wpnl2i8-?=WFlT!cb!6suovNh67T?qO~=br7#Z4R-htUJ2Xyuy1}P)$`bh)gD)VS&#|C<c*XB)x(b94+qVRwmeG|3g2+k$tq|Kw@@@N)ctQhL|k||Vd`W!5bYb`ApYs2vL@J|9Z<@cVo_}MHcl2qMF7AwKD(ToiO2A~=&s}uaz2*CskgT*_-b-^1mGtj6VqRvFz2_9rsd;+A%>ABIA^E*Jmu5+Sb&HVyZ&zey_})*&quS(8pBlkl$<Php%pQi<BZf4Nf*Er)60+?KIEU4kYlL9w9rPt)cJ_W!TgY-E5e6tKEcg0NBzkyrw0Y(aU<-^v)upeww2=2g>+X(AykeK`SK|R@}DTe<R5s+K#V%7PqsiX6)v8Ep1hHnx?8xDK}g=>P&U3_e@6<{AJ9K;$_TMOo5U(XZ30)p=o>|oqj~dgfBj*ZrFFUoE60t2VSfC(q@}sKo<{$PwHtzfTfiLB9dLDEPClPJKvI2NgnSd4U~sqd7#Qo9;$3*Tl~-|nHr&E#J~dRJXAs!#BNdmOm7Z6gHObSm?#BW3BgJ@oVU!B;8VoEZwJzl4P(pBRg{wsR6uO(9P^GOy#|1~07C$`s(F%C}ts_^7_J+p{*xqkbT$d@%EXfM<adVp+fsU7|3>EjVB4-5{RQVcip$-4)UP%!lR1g`c!i>(2@G2;nX3r869s+Rqyn-6s2)mu&n*<iTA6Nr=Dba;a5awJAc5XjL<_iULBX(9uh0!Xf{WY9YQhAQu7p<Qu?GqOq!gfeB^V?5qe&FPKG{nmS<pnR}VL8=vd_Li*bQ9j~g&j>!;IHGj=L_eHdX*WP+oaoK7kY!2xD)e0XgXN2qKq9H{jL;V^xMY%23~6~kLTi7bAoCy(AF!R3s|_;%b;#e8SmMq@B#Mx-5+W+M8Imqwy%C*Fgn&MAr^13BLmA~Tt#|Bkyx7?w+>o5u|{0;Z`MAP$POJVfO@p0n?RDP=OT1W3yGY4&76L__)gS1zU|w;pIw5EJk2bqM4h?9p%Nk=k7{oVD-$1Od*Xhv@kM9o8sTcLbD8=^$J3Ezwi@3>_iq23HxB^~sQ(8~pBbuWq`MiZXH8|CHl0-|PAiWidNF14$ec6_p3&zgc#W2TBo3(#wKWTlLN%ir{Z|+}5la4~Ax{uF*x`dOn@2FZ`#|0m!d>^VNWzTJ@v4ke)OR^8Aw<<#M6N9UB~>meb;h;{hEHMrDgDP<H>!g+$1BNOsZ<)-a5e+Zd;<|-lbb^78*y74NEOlZGGn(nFV}7<gx`nBav|nf3h^IEK8+}NCRsTeiDK3ZR%wq|kSGNT8=SGu(PH3trs~Pk=&ignmNN^LL%FNSSa0S@<6KmD09YxYfe4Wd3h5#_R**!tsgyUa;!u(z`m`mE<krk$1p8cq4q@luUW{77y5sfLc@Kd>N$uf=!;$ta#GiK%1JLy05W!?mhgds9c!fHo^B1W@gsy{(gfH;~!ipntpbl}N3pmXKJd16XASc|ItV48%2UX_u0f`KD$emme(LWKwbA*Da42UE2hDy!pF3CxfJpMyXh^U%>KE{l)!93Xr(nJ?4EAi(Ow%bftbF7uzUDs&P=6f}=o&h?<88ipuz1lLwsy>Gh1m*6u00opTVv12#2RHM|VPy1x6g`AiM@M^oVCy_2F8@Oz9XAhYmlvXckcwsV5FXXqYK6s=LQ7k69Z_gjr3oY$b`aq&JH9XanGPbR;-X&{$d($c{(pyt0|c5G5SysoG`TJUBpov_PlFn=809!nLp0X!>JYoSi6Z1jV(I7kHEU%{>W6RxlqI=7{5`hOxJ^6h)c7AVEUg)hGHT1U>0&Vw1Q|kGY%uy(4_YVVi)Yc4aShXD9&;Ct>2GfZ^bD5WSc)gs_e5LL3mFetnBh$bmtfN3z@Lvr8J!36op@qF&99iR(4wg&tI<8%kuyutHuFe?#EqF81YN2-G+*6Bl+)l=vM~i1E={rfgt84Y)-|}xf#8GjX(&eubHjXal!B;NKyKAtbZdrHgO-pv)@NFo><8`=ikbfmb#F@z7Kfu`uV;o!61}a;4~lKaXU7@@qP1UWZJ|R?up7^GS_dAqZ-07XgAMsQmAD5G9XzjxUxc=jZO#!b=>?tYViy-R0QZY^#?(sWknRgoyi$UZPyrh22H@{G`*MU9R1IA^XbUT*djmXNl%0qy@6F|{=b*fVA7ODnqv8FeVTWK^D&>YK5)8<W>Q76(Zj2PmFrnf&tgKWS5@}O;Q0sj~jO3|bTM}8T_|}%X<dcttJO8Cwq=^+iqT4EChCwvJT#d~zPRF#t9p4SB315r6D=PY7?O3PAq9;umi`w`6RdwTqW(M>?^en91yE(mLBn1Fnf;d+t6s2FOq*0`>BfGzc1UI^rL=Y5R%urlF1eNyf2Rp^q?VhTbGiWEEk2dIGmVWNqAO(2edw=>*p>0{ZgM#woQ&Hqi2+Cv{pZPG^0o+9Dxr2o{Waqy=Qgiet8%WwAkBpmme8Y4IkxStU@^3qWXyxqr&<$pN_t!(*dwc}afhTxk1K{?4dGJi13n3K7Sl<wW_3FZ1rVEeQY+(wVE9Xvn7bo<v42xp`wft|jO!8!|Nid<5OOH;`*Y#!r#p;QO;SXFBtvRo{k`fJ8ua+cn6>9+Db^<4umOQd0b&aOSzHRu|j+LWiJ*BY_RT-R5KIT{MB%b+-054go>y@@OT4n1`D*4>|lJ3kBUNJ5}Uc?1`fJJO*Ws*hsBqdN+hP_D-2tiRdOLOC47+3?W&E)y$KRLsTP<&wNQZf@;S$@tk9tf>kx~tLSI0H+~Q@6_3EZ&^LRi+&i{0tc-aJkNVQd3BD&6^Z%YcIQ}Cn!&b=Y=QZC&j1`Hf8v@gNppi7VuG+8$Ppe02iS=IH^gV7^nqc*Av;{v4rQ%>vl;<IY(aM;7bNu@$<1LcQ+mCPe{4Xj|SauR|53;VYsE<!NCu)T?b3TH?hz9`qx4k#iu^j<TjDtd<9lOvbbB+J?X>T8Isq&Iej^rhc!FspzHrYSqFM~EyYl!j5n=4q{(SbZZ;9ksp;8^{r80Uy<3i>18lcy6~n=bQtLtJ=gEQ_aQLhoQ%_O)HCCt`q+waTzIVvkOa;3S4IG8Ivpjl^su$3ws+$6^&<&L_u$GFE#f>b!(V&e(sFO?g&4`aYnV}cXkZy66(BWYN>Zvsd12OjoXQjs>Oc8RdGXk-cOldc70@kpFe(hhOWr46z7(df=XiKe%q-dOV=$~{#cYd&EVrEeRTSSBQ9=@~mmF=HqtN+IFQ${owEM1x?oA{^d^TB@gt5Suu+At2^!@kq_Sc+-3GAG(?S$2aj@vHzXeF`JK$T*9mdziX9oLBaMh^&HXO`_?p)>46P#ENHj_}UMjAq9UdV~rvYohtBKHn<$tzP4F&n9?}VJC*}+>x}i13Cc<Yr)9gzT7H7J(nJZX_z2As|APoO?ElQ*7)>V$VNp)_ZNNw$7+DrtgMI`En3I?6PES{2JElVaQ{f<xp15VWXg<WfqDGWLC1~_J2pBYWu9SvGOF<CT6|vYHO-HbJ3(gkK-^k)VBTH{DwAR3HY4}e7K+!S*-#z<Z2>Dx6@RB;^imuBJ^}z3hkRDqRJc^H>lRqi6luWfn4EOt{M~Yz%R1rAvpy&k}MCbR$*p+SG+@hugienV#ikfzbOe&<dgcP|zr1TpgJ$u`&>Jf1?Cqiu$Y)-%un{e(&W;i^9)&J2@3_6XY*h~?#7adW8oj>qPdt!`rpnnI|AhAw!atjRrEL5(d+=92TC%0T0ln}d1Nc9+Q#F*S35GTS<j{A|y=p`5Oyxf9je9K-s%GcjB_r6wOJ_*ku910a*I#n%8E}sy>86P^BK}50lX)#0mPioVy!>RCs{VT(V6ne0`Y8moT!!K3A9^WwNs>n`tIN69f`E5uZ+BiJ?D}(N&Ir{b^k5J%$BNOgXnfJ8cGQW9hxy5=8%NkG9FqmTDUD)E<n|Vxoof(Pg2B<*yGwLFQ!hb!q!L$N+D3m9Omkva<6MA&d%4KM|KpsdT0JE3en0~8%19t66-s8zC{6y0PL2xn&D#QVByFN_OP$7hkcJ`D6oNGl*>IC#{nYm<by72|A$jqO0yaVHy#VOOn)SJ;pU)e?8LMaSt1=Gu-in9g0lFs`TF*LFb!GscB&Lu^xDI}Ocy7&sQTb1vGWFAP3lNbU^9I7hPr#iYISHFToe8%fxy`VSlKcd_cQ(YeM3S?zwCv|G1nh^*x<e>HQxx?NKpde|4fO!}Gv?Lz!R0P$J&9Ix%maxlQQU0PlnvDndl_Uwp{L_+=Nf6NS-k^%ZgW6kB&4YnG*DGkLcxW65V_L>&hsv`V@39T>HN?1RTEi+TY6R+~jSbT$N+Tx6A@V-Ez=p+x=RjUW!?1qSDzP|Hgaw9t92I!gqqT%ywNAE>Ra~8!Lv}j=9Pp12`nnx^^ql*`(<BV()CdX-=WBIAdi1mDTCcLzl;7`l1?ZJ|AXWS1S1)FKPRVkNez{QpLdIJi1r?euBNws@(#$mg`M95Y07qlp?9jbS!~?<m*8Uw!ONe=rM&5>mKJ=jxmaBLn<7(44fXDD`I6*{7fAG_kT$0I-K^;toImBWAz@Y!-?m8>>dVx_22rFby*F7#r73~3IcVKa;;6h!&X6zO3G(4sc7h-WL+d?_TM`Gx4f4ja~7=MpJSNYM<V=0v$VHQjF<P<K8h`^?P>$%cQe0rh>2$(NL=VORB{lKCwEx-+qQX`8s^eI*q?`HX)VQ*%0nEPk@942EDB(WJa!$*7HdPz3a(U;E&6w(#mq0Feivcz9LQ#2V7hC1<kAWG%ll1LmZ>~g1C8PJc)43gE~TAlLJs&-61g=AdqaJolS8(>gilheYhpXqO*iioW`CzO<wSI_Lgzq23_hxr~z7}9KHe<LK2aA}O#j2E5oj)h7)p51L!FdKo6FDEZ_ek_lM81yP~woGZGg-zX-U^ESQN6+^6>zsgMu9Qx^Yj*cfd%??RL0(|t8;HO_@x-f_?ZPN^8WKQEkq$|QxSWMbEcyB_DZ|KE?uMpk>m*&(ww>C*MN<nqK!BNgP?w#aN@rwD`THHuaSNqQstwYnQ(NcW2>LY5OjlvJ(g1d?LZHkj8#>%L7m48;$7{IB8>(Om+oACGj3uf`l_3uNQ6Y>h%gmP*rH#+nXzXXF2xuK1<K*36W9a2h85dW@{<}7W2~fiU<ye8qX?;HLv<w_3LG1v;2<n{Vj}8DV|A(q9ja2PCh2EU(kVY=0R!{^2v}$M&c`61qJ(tO0*xxG;vjpqXF@lB6^S~j`fx;xtLtfN3UV{<<X*<`Co3xH@>#C@2y!K4K9VKW<u5*Hp4Y+s`o-l^ajyEPIioFBO)rP}28aN^n8nTXJq(I671kEOB&KOvUJZP+Zrr*Co2ldJGCQoIxfGDa{vYyz!?^s1{jIWSGgHpKg;xodO5B{AN-gda2dENbGL-A)L6<bXg4w_MZO*qGq%#Ws5+ID<<91ano5J{1+;9t!c{d!hsBVUe~mcc#C?0|%9GL31leo=hS=F5L>U5{Zka}%HFtJN|wJXV^n)}1Pf8W^FFKa41VM2I^ff=yBd(oM_EaU*wMd}Y^g%&oE{SF!?;%~IH{6nAP{lNFnTIO=G<lB<J-pIOH^Ri;)IZM`ka1e1(GKi{pKm+oT7KtImhRBO8r?J9-6r5`1m&9y&8NPA((7p&MdOqFv6!f7-Qt<x?cZ=288zpK>8&B+G;uyBHj1}81$uk;B0!^=dQG<Z`4nBm0F$|$%6(Z=PvzFN1~8O+q5%1l)5@Ag^{XsxugutYbR<ex5cKt*!T%99r@Q;Ni1qWwls<HX7{8*F;vLIZC{4Lrrbe!=*N=+gM%u#V2t%aioCCoL-!1Yr*rIvpUJIFL4;3-AM{prHVL>d(FqTL4ggK+7|KcpV7JK~WQU`DqRH4RYQb=$S2n+&I`5JQ*#+qPw*xdkx~Cszh)oNgIk7#`HEnfu<%gcHzVF*-Bv09ChT`g<Q~v{{b5e8s*tXhjTi*?6{?qLd>ch=Z(y-Ks`Wz3#f80I{Zz?Ou7zlM5>YWqb-g0ZdrGKBt;-kT!AP#@yTsnyuf@Qw->NN%Mym%m>AFxok$tMN22-ai>S9H#S_D=4fJ4|IoRq@Au4b)NLp}zcQGaAnTRlZ;@2?JYKXz-FqcUM_!*gVpBRmwz7u8KI3H9O#qpc`(9^k%5w?#B@Qk96r&CJFZuI6JgVss#jd&c4CVa>o&2n=8tKM?O<TAP&EZnz^*fQZRQL)FBfkkQcI98~g0(;b(XOJgHJQ&jW&0#U=tkme6Ha9$CwO({=DI&4eV5L@cKZCtP(JWICfco=qg?A@w2>54%v}bK;v}TsN6N;=Ab|*@ix%pkkh*n}ZGFldL{r!As^j-Z3|MEG3-k0Z`3an-W6+z(G;;Lb>2>QZ{q3@)|iZH!q4(sw^OGOg{K>KK0)K=`xL!S$rK8ioYr+x$V=c}aZ_BiX3UHg$kF_?tygX7v_=-G0Ro68$)hx~n$&;%J9{toffM@9>z;$AhJWKdyZzMAq3_~v~XM~9&S7G$8-^kNu27B-eIcUhk$TYdBhyDUxd#w=`vJkBJo1)Y&nDgQ{k3(-Yth$&4_c8`=+ZwTLXUPkio^5};&8r22H>k$&MSxa4SPK8c@ao&Z9zb2Q;1+g%2mqFLPC{|#>N~*joV%BLrAa&1c!SPX*HZ;PZk~^BVs(8f>nIo7}G!p<}4<I8(63TfcYmlAXsBnjtdLy?~12f0N;hEBOTke_`(Yjw-s51WLX}B9e0h@<6M@7-`d1?Y({?A?BYI<o|YDPKo(x#8GrDEMZ?ruIgNr9&2jml#I<gH!6NU?f7O#I|A<Ge0igA9qM7J~~~07@zA&||1z5`^Vchu`_~muICh+`j~zFpQs6aVX2Fq)|EXvYQP+a{Zi8@2sWcN{ru@f<2ZaY(kh0MB71ja-t?xK+q+jAH_g?pyh$iue2biA+TKX>Q^%tAKOY2W*p;KDVs3Y?iLj?C55PEgm9CVmybETz?}m!Z*IbRs6GX}C?m3Bds0rf#=Isr>p9?~!Iz^nq8+}N0%6d=G{W6<am{mt&yGe}lU{0D6=;Mi{Q8@9phXYwc8cDN2!k|Z5yXJAn+~1bnx0^9D}RSBwvk7uL3ePBl4tyVvh?BR9FeD9?c6U#4@mI!_%-@x<Ut7!wY&7OCoK8u#pOBfA>%fgboU6K@g_E%3ffi$T4X?GE4kTl)CD&?hker1^#Hddo_mHgh4Gsd+_>{1npWL<!~(j2_{?Li@zo~@1vkk+k|^OKMllT9z(18}OZ~jv0}{OTK!YE{)WbGvb0{1F){ZGo)jDdKEFNXB9Z)7eFNG_GcW0vqtq^X1vYhlWv?l#3+*l8T&vo4lIa<OQvwZQA99Z3~Qx~`sazV(9b&Iy@8<i&%<?>1{0L+_Qo+Y|B7(eJKGbq+o3h67J=G``|#-cwMJuq~>U^lq?!$29B<6$|$!p9aIdFJ#_4+4YTy@>pKh-V!)%+uLU%|K9W#s;CRK^Aj!7DTdNrSqWa%3KTwon;SkEQIKxlms%jT-cuP%C;F*5x~@`XBeeVNK^Ymv_uR_g#*i5d9VPMF|i--_qS}Wy*idvt1OcjAC{67McBI2XQc?RNhU|?Q$t$Q+rLO>0<e5_S38AK<iq?j#bcjmOuD4-We?-V=eQ2~m9`6?c=$W{797M^^sW9YzIF4@QTggZ4&-oLM}mNWArflf<U>gNlu*)#^N5oj(S1=``lr~{7oxowdk%nR$9aS)!-leq0bUV>m7QecDa>=sB=oRB<4O%r1M;hojd5ZCCkGdR%Pw>pd+cGQ0FxR+WDu7jJuGV4$?`^cIE9uqh&|<r9oX3L?GMAWdzCfe@hDwUR2=w`4-^RTYEMQ`j4$J#_xZ(|u+J!pZgx`HNsN;Stx|eQ{arBogloo)9@<`mgr+-cp_-#*FIVkoxYv25o>8Qe;);PeQs+PM=lm)2Rg7fP`7W3Q(I9KU-9_6gflxu502ONj2WsK|#Ee`|r}hc41Dw+V<Y)2jiSxC}MZ|})T5vkw6yd4RL=2#*yIK&Hq!!#%K0C(bQnq_$g%YJP-%Xih(w?`45^C#NqmeYCk^v{zh8}G#GVSi8+nW9<D-{O@!kd0Yp+(KaO3YfqMJCrf%gDVilfjx{2}jQY-(pDU1$tf6rcT02H22%LffwDO(63AVXVVQpwczyT+bYn5sMvV<%=wLGE;c6@QZf;dwvuq<wlgISdJZteMr~AyPJMkv&!msd8nr|XYrgG^4A|ON4?44KNGVh+h4?N2^vjt*tjmR-3XMwFV|uF_I3nu7e-%A?Dbk0M`6~&fXa_wuYn|IB>qW`h{MYzR_HdblOGOKU<OxvauiD#6zet<GL(CpvId{_Oj;@61&Df^8zAFyVxrmzxEEgaZE#XuUV6TAt$&5kF&jI6HSr{O!8ovu+bRy7NfTSPj7zf^r$U6W9V}y3#e2oikGJ`)tq&JQ>C&p;p{N7tbMX>BPj($OR-GJ^{dw<<mtJ;edh<;K$Pv)Q_H}3U@Wr|sY>Ve4>vqRpwoidR6bAH~6x)v;BWbwx%gB{tTyzea=Ewt9MIj`Y-ZCB{S5K!BBB|U^=tkIi;$~*xrm!XGiuH(ZZWA1Xb*h9~)fRkCTbWKcy(J02{2eV;SOwfN{JW_|Yd&~L?%ldQewFqGkJ&|s)3Ov;Pw&jfNce9g5CS+wrMMQACwL(&xzuZg2(C>DyTn_)7ue9CIp+WIAsRCTfPx$=M3)J{g33afG0%Tb<b<L7Ku2Y13^;$g4|KPP|1YSSD=fTxG=)!b5H7q`;cXy%U4)hR0<Nino;vZXRKH+Z7VL2o12{1HW#$$lUHW4GMp2~>Ov>l;FH+XP{LwY58?TpBc5K^uhh{SdA6p7X~K*F%gB5rsBl4+X*bBMmp`QwgTFK_&q`B?tOfVl6)pkdo>zq=}QtDZ2T4`$YGE_NwZ_h)PlQ)vDNa#3iF;q=MnCvFBFJd#{8cNV}g`Nd5(GQp5Pzi<<uwKE-qXUoZt9Fsw^0Z|L!L^D`B%#jsocT<c~U~0T*4=r$znxqnn_cW`L;vUGUp#Za&&LR%dSpR{9xl5;%1%n2%tzS`v@EJ<hsO_GF-V<eO`)~7Gqz&RDIO;TB;#@6R*lJX^%ob2TgU87S)-3tLG2cFG=+E%u29n*?9%e0ICQhW0#AVwjhkJO#phhEqQ4=b5TKa?sCs~sac41_6;t?G?p$Vos#R+j;rL)BmaY1?Jut@=&J4-qtvC;Gjmij@>atAd-5*u!MrVC6Xq#~cvu66;9)M7h1les|;_ZFP8=;+tKRv?ViZE;>A=+d}Z^i5)Qe2W6KEApm%!f$HRgRdI_oHBQ<!;9AGqwy0u;r#!ANSnooEQi5g-r^e>Ux)Qeb=94rHC^%9K);_2A|k+pN)f6-+%$#;6kfZF-Ii(S{3N5<nhzr(_1F94+mwPqiI5N;BfQO(8yxWs^16l-lbR0Yn}Jjml9~Cmi4DXTEqJkwj&e`dB1wX-z%w?3BQxQ7k{q@pO;8*Nbg%=N@fPs15RXLX5H%yr1160_hCIJ(T4Z2qfw6*@%E_MPY(99T5Z-{IvbA*KzfY!vYh4OGfHQC3{)IA)fV4M_H})gUc{gmBzh34u@Qg^YVDivwtfmWBNgYF?#TCp!0lz7Ipox&e;+U-~dg#O;9*Hn=1%yd5*U(GE4!uVwFgS<0YJ6o~2-Mz?L{Ou%vyO)&jm*QAcG_s-ub7h!YB0b&lN*B`yz|;&6vwK=bq=srtcpJU`%)FN;sP7Oz1;&XvVYu6;Ts;EL}f?nH2Hvalx`Q{#Y(KXVbt%t>mIq+ExQHy+#HlTva1{*uPKEQnTWgUic40#Qo_Z?33Pr&Li7^7u{Bm(3$K=hHD0V9(KSR<BIg9pn938-6k^7?M-Gmcd=KKsH`d@W3<=bO3OL<><dAXb=>G&a*zJ1-rJGxWD)fhDB;$|D?NTO*-{UA0;i!#lFZmz7*`SE9NM5Gp@0w$^2@>Z2!UJiC%?df>z$iviaQ>J8w<}Il=Ns5c{+r>N-$41RiBffA`&!||`$2YE{=zp9JMq7Da?!}c#)nBsSulZkeTzMLHHo4&D6!e!=aQL+*fPEhR{gJ^E)0h7MDP2DU2wIHU}4P4a9U_{zEJm8)wsEtxODj3DM8a~Sq14RgK70uUf#jlL#GUY)eHkz+*ahIp}7vR>(r)+$ye#+Tz~zEnBNrw$|&?5OWj__=dOzl9olu!ualKwh)PTp2n$h6n80K}y0ldtzucJ|I)Bbzy#sg-d0H%wijy~XAe-_@HX=2+tW8KPYO>Fky?iO7C2?176NCrON9IBgTfa$8|AnY7bOgjSrrti*T*UHYQ6nB{(u+kvrD^tMMBTD+dfp1xf}>byn8waXCgvwZGF+n80;hm<#8B}eb{)FhPE;{t-{NR-AuPOLvc1``7Q_1Sn$&P{utMB=^3@mxI4vTJFJ(BY!wx4;1viGdV5acLsfhc)kNPFprZ}ug6_`y?uIYF3L~mp)ZI?)M1zLsS5=Gb$rP^yYP(&IhA?u?tf-!AWk5_z^ILr`E_)3`fN?gppEt1HCrLD7KRV*}NT5W=u92GrC%iW{8q$^tibrEMyKR<A%|I)tJ<KD#l08U}Yy*2-&JOw;h7jX3#?rCT7kMzSf@9(cI;3}5lEvdpSKCp!~lnJ~5wS4^0ns8M83v0X8gx~oCOSZG1`tj~yicC8?)GPP;pc&goB2!g}2OqZ=5wl3sNzwh%c{$vFMosjGhi;GKwuhLtUQfaUY+M8C_}nW)@JxoN4J?vH14)iMz9#DN>G3@>GxdwQngXxD3#O%N+?<Wh2+YmYvGsg4?I%hIyEkpxDXFqIAvtwF7#4>IiwXg$0<8kY0x@z#@I`N9TUGU(W;m*DQVXJX(WR5L7GEq=@{V9m6_V+)ukr5sb4_EnOShKRL46AXAZ@gKY0<k3=faUEa0{o0Q$d<G6KpoqjP_q@6`~4gBidy-aCgl)DR5v^7Bt7<G{A7kAV71FVX&E4EYq@i0YKjh1CXA#$I_xGGl2sP3ztcSvXpZ%Hz>5yZn%w_^kdkl1#Po3i^^o8hS9~9CZb_58ARM3M>JE!sxTO4Gq%dfirsZX>62Hpp+5SNuwYR!Lr(hpcM!(r{q0`|-MJVuEUaF)Qo48l9y43Ke>+;@@_X!$;-XuRlcsc&6zOs+(YJYD?3Vo&Nu;=CEtBZ-``uq$`QC9`K8lP{VyXPTl~Cfsio`4anu85aD6UsRcS(%v(!%V(5iTXJlt72?8+L5J75Cb`i9}i?l!ugxgxxa!@^5?3LUH#`#(tLlUWvc#EEAU!2l@L8o8Mn-=e^vMmPA>hNF2K2Ymw~pmat<>%X4@Y=~{gE%<Fcy^?NN!C@+bWwLJNi*Knb8S%DEsUcdJqf48qlq9i(OulGVH|0!=mky648_xVmFu@bkX$JbtQ+t}TU?#)+7GC5*oXSYtWB<mVwf?;7%o|C+tnhO#Mg|T{II$(vQ2~lmxGL|}mrEjej=|e_ZX-(-v<69`Ls!kJQs=K(+#<h}7l`=R@&r9jF>ory=B4gV#p4RJz%`tCqT9aH1mA=-@H8YnC2&q9A4D#7Ui(E{H#lAlguR&l`G?)=+Go{XHR?H?gE0{)PP~IjcDn1E9;zX;}#K1V>m?&_}HUI%cy4E)~s7jmX1YNW#jx;Y_r$E6lJ}FS>SC^<6mhaqLSj4$`8yNz*tjx5Q#Zrq51_IFu(jpL1#el4}%mJ>gnFk;HM$Jm+9hruXsc8=@ir}WXp9*9kD+Hei0gd*cKmvy8=QDjYmNrIRpLETbCZQ7p>9QhgW=a8seN8X0&aSD)wapmcx8AMv-S5x!^XOQ&A@doOp?aNZJgRFdR1*|i!^F^S<)Sc69rbMw8&Hf4hr`)yC@>t3dtCBYd`z+16zt89FW_Ru^TrL^_d*V7yT2fT6`H{QdhE<6<IXvRvlat&6D6Ah3CmUB7eOu%s0+r71h?6$X}Wh$sVkPRis~g678Vq9?S)oV!D7}hBV4f}D!4~`R1Fbn((a=qy5{jT1rpd3J*tvk-pSH#=R6*dgrR7tqvnTFpGCFq-BvL#H9c!%D+@-+)+{nw=(WyTJXu7}Nv4H+ulN{?iVwDleYbuT6&q@>OhviN-xwM*iG|T5o_BocJ?VObrdpCEcPM2QsGlg+=`D^Y(xp{IZB#mSFiKek`i@9X6l3bs%`4qhm3nNiHA8PYO|YUgok*#k7~D13tebPsQg*vQZK?xMQx!et+_-Y@85S;zgK8UPIxEKUf=zSH*MHBX1}Y<&Hmo={7p_{Mr_?_?w#-;n#R&7M>UN*HkRnW->HEb+MAf5GZ5I>!%#DZhfJ39DOF1TRG%0;<k&PKCXj-53A!&bPRMiCHa9V?hhzJ!H94ah0wC3jLt-mkegN^wcvxIJL3@QcS=sv{}Xr}{h`AyA2Ks<z|?=RFGTZ-{TQLD30)M|9?tu>ve5w3s#?+A&hIW`$X-rl^TY`sw5Ix*=ZvxID9qLjjf1ZfF3KKFXv+qeMI|J_}Ypwn3}d4BY_XQ$JXkDH`ES>UUuB<W&FBPo(3k0;W6%#R5YI@6TqWWlmnEb(>J9;G_ANiA*LAn#MxnkDrhYh?i$X)UjJx;vfD2DPyvX;Y1<L$<FR@=~yo5Y1_RsC#I@gyz&>)5FHf$jAsmG|+$r>3{+jWC09t(0~WbHIYE3Bm!hcSPvUj0{}EAA?EMLnAeFhepHPZ^=HoS;s;ZLyVPMp%5uIyfeh%nzX(LcMA5NG=)&sNEHWtTYN-XY;D)^>xMSqEL#I%^pLFICD+mv&4?h_9HTvpktkz3Nyv1bcgrhhNUX!xB`D@6<NL5J69;_Ga1-UgEk8hihXo4+^O~qDI79AZ;(uk|#4r}mdRT3ZxHX*S<%a>|ZF<b5?P5~r5mQxYcGfo8LArT<~lE77jgv4rRP-mUal3uaO8KzUpoPom)&_F5o8e}PXL^5m6vK^CvtS<vY2HKGJacppGJd3>zk=Ux1dE+-vfCcvXWn&Gn!EYUn9NC+b+CbmJ_*6w+*E=~;YuB{1t8Phh!$&>~*EI`6L2G#wc;kq|MA7-inxT+SOkCgTbiTQDk<Rx|jqDvAQ+pN3zqI(OJdjK<XEdQ|P;L_}tymf#L~{3BH@VqtJi0DH`fC}&Zs^|e^<(C@-due}+5ebje9uAm+=K7Vxffx-hAerbQX3P4!~`Q|U)?GVldVG`QXRAUXfI!nef)f)#?>Anf^)o!*(0Rd&cFQ7U#@@dqC)lq5(q-z0QHGT(xfG^B#m?d=Rqf0z7zrvfIt91;Sy1RKqd)DA!<Q$nIE0?TuM|&lvW=XYGx*-tb#0vy3nPX4W0<Ev4;6^(TO6x1TY{i4qRZZhX)A<()3_iyieJ>Oz^>tQWm4AT_z8w!^4@;r7stDQFoxV&ECscGlNyLbzl_{F)<iv>U>O0k#X^KD$Ao36LVvRF3gG19+;*Xn6GY1vzlVMdMl>U)r(cSHbFwQ-&1qss-x5F<2(3Xw*Na8y*Dom4%xZ;<;RZUNB7)&aba8z3mx|7uisn$br1P*Kl4BNj$ga%=j8K0zx?PP-Glz#@ApfWy!=)}9JXtY3XxxQFvgFs*>S)7%f&DDN4Wj+dE347yT^VmTkgl`9UX-K;FH{s*Rkw&QgZL(g+QQxa}enwJNLT1-?!|3@8FXVzH=zyK5y&?qg;nCN`8(bvvb^#8^h;Ly62#bzx(92^oAUzjO@!H6k0m?@OeQd{G;^uGIsM$$fNtXAas)V{iBo)p92Twze~8kFCS#)avyXI);*36dW?%<Gczyw&g{Ewr=}x5=p+B#>x~W^KZ&v6-ff-QP>-j{Bocwb9z1B+aIoPZ!k`c+jKQ>~Vl)oqDI%R4Krr&Dh`gg?X@opB8Z!C-4cC9b1>sR3p?NY>0|gnsXfWX}amA=~I%#4;U0gA~kC7=cQTk!?fr9}n4~DngJgU)**hevpieSpNMbc}g5?vjuqryxWHlZ4lP7oRdga*r9Ki1_MQXYgCbkDH$t@mY)|F%QU+w%*OwrJ)XyC>RSm6efP^PH>)Yr{c|%gGsmvLI06QU}RONhN{y>_|Yhy7&J5+#OqfCw#U1J2Eqpt2PLLm>z2pP(d(!CP_Yi9N+6Di5wTY82{HDq;m@FiKKY6xWjZ+WvKg?Jc?WQ?n6@ds!F@!;Mzs^2%@|mx)6*Z7(<voG7N2;j!oY9NlzGWHPvhBt_)+`+&ESHdR@J%Bq$E^N4-LHHV@gV2_M$^FfjJfm?Ee^Y=R_@MS#^0k#hdu%_cmv!#k}PZ4_}h>%!qIMCKV7g*%BtV~apY8R0_b;TvNQ;|NBCv9Wk~-uUf;_VD1sMlr^TXi~;z;{m0QtOPh&wvqq@paA1w030Ba38dj@EE37GFi+Gym)%_1m${M{hRo7s>tkKR2y%eEPOp+c4U{QIH0dQKqtHi;du<FTS>4%f18A@*3%J-)P;j%WD%>{GO6LZ~<m|PziI4=lfURv(d_Aq@A=1zX(4!+KJ5@<EM}J8wAg`Oj<ulMeBRwhg247TdUm#JvNKY?!6Cnfef2?##lh(b;v)pa^z`TiT#swhxt$FQg-AWKqaMiyVZe&?cEC08<F`*;9dh3)xmFEy>)4Yf_+{9oL3i77NW^L_UMo2K`M~1crrUH4(ME`*XZ3T3l1bc0-S|<^AwoOVeB;3VoYtJ4fv_Y$?``C<4)yBBs=Rx)w;1MDja79VP?!I1zXbRIlLD%rdpl(@by!7ID@r1n}mspK@Xn2hp$o|HK38ddM%345w&MSuih;Gs826&<yGNK>GWI;ZTckBqV|IWnZOk?c3bGGSun=-x8*{#z;Qt_5^Ei(~fLjKNo&VKdty4xCm*V^HfxFNPVK2jN{gC5x*ER#_;P~uLsg}YG@vrt1bphxW95rx{><DY*-ecLcw9#yc=TnZh2gjKL$wT)HyMFynT>W8*A^T`ywEx!2ac3`ZSCFTA}k?K5>X29diJH?nib&<s$X^xL^ds()MDxqo1a9R^qYK0zs0$^xVANq6a)3jzSK}#*-8B(cLG#_`W4r{to`4?1!j=G{*LsyVxc_Qul|CI@+MJ0+nd6Wb1&-8RvXe3#@Vjk;Fxm1KMa}1UMA<-AcDejh#T~MJ!2q;(M<R^UF^5eD25-aBNr{OPt|2|J<$Wp87-J<FV_k04dg~}jE-$`#oqNrbM`iZPt17Q$Lt&=$6>@UJGPsne9(}EyYdE3mga$W=9eG7KoD-R?amBxw?H~%0?s7edynrVF$KW^xYF@RaBLRKI6$yps)YHPO1%W*!*+TQuj80LYrc?KgX>)b%A06<o%aGdt%co!9^lzUd+U>Cx(#y5ttB3^pjmG$dYO~<%ps<5SjFyAPl%hb}If44@tcin?GXo>Wa3TGi#n%-~`CPs<IRDl`-nz>NS{Oj+S^DJ1G#rl4D;)g{gQtrAab0x0}2?qIg{xBcv5gx5mmDo2ZD>t);bPnS}!8*8cCmAX9j`2ck_+g-{U+qc2Iv<DE0~wofk{V7K?g^|kRIM$npHf~=$>e^;4~0J9koONjOAr?$uJ55-Yy;8@j9_bN5zO_qBq{pheAhMEP?%uh1g3~Q#JKEDFpWMXmziUYLPDAS#D10)TnS#7u9P+{)iaeVi<jsJp{d5QZCo$v*n&e0!5%kcMU*7&2FbhSx(*8bA#9~l|8r<H?Rh(>Iw<XmWh7rVq@We-$rJ-tWTt{aDH{(w`l{wB3*EZ49LQ^QXH80`%N+PX&mZr^OGyEXYy6qIh`32{6Y@`zQ&ORp2Usu(KM_a)mFp7*u&A<FKZ<#S%9QbwslCbMWg|<cne5POnvgHY{;&nQD~z+4+(5I2rr5Qw$rzxc&C^B7ApHH)tWOg`;9WI&vi=`^zN9-}si3=vgTfEXCylet=T8^`^uS7+QMPksx{xGYgKQH@lejcSQ!y^MR;@r`D{{hE{9*=Ca!dvFU1v&0l3P&l7Vq(Zy+j@wJmGsBXtF|QmCX?+oLAuIoloNJ_`^v9lVS1BBmnwnSM;X~jM5c_*&Yqp?z*Ot?R<WnHL`<v^vs<N(OF{<Eb(Sm6iH*U_I9K{@gY%<0T3`%W`YVEfnX!Q<HZ40%Eh7}g+HE>ph3Nh{4R%zFZ+X;f1`x6rCq8v-l9X~|I<~L08O;>BbZfQ&Y->unlH#Ee*<`RCyIu9+ptkg=talJx2_xl>!BAFs29pHc3!LP2MPxIF<(;T^~QF+H7ys1h5ln#Vw=n2KX2JDU8f}PBR$|C2o8yej$L{>X~p}1Y&aR4jA!wa<*HDe!6UPBEo=eF5e1LDuu3R7fZ>CHs2dq+jA>5M^;tf~)}F$%3JuS@SD7#UOhdX}&lgb{sTVa{FGjS&Cg<RE{)Q5>us>KZsYjQ+15Fgxg=ZKv$=mSDh>=(a)*)o514*r@mbViTEyI9MV1JdXA8@r}Wmo|q(DGer&rshn)J^WUyFQLJ1@uppQN+s9_`1#n%dZdZt||RPPRw+R{hQ=|nz;?-{KTfD{#}AQq686J&&(7euP`ACG(MOwI^SiRco5Dr1JuxPcVMNre+{;|DJR|^j4akXW*<c<*h`xJ?rKN<a>21P&^nsow;-vk#x1Dt2L*t7@aC34S(w86n_&+;LDL+c9a|n0y4P!~<5M<N;nl4@-GAL*wJ8#Ve;5qI9Xe2a2kouhVRubfQi?fHb;geOH`E2#j|3g*-iM#-p(95M$YG{(M1cXDW;mm?dGNpU>x6XY>Of@lPa^NC1!^fGx!jgrR@BH~=c5IihIoR1+brp&+?By)NF0TT(v7sI*sgjqW+C?JAY1n>7Nd8N6YweW2ocqNH14t}bk<qQ>Fa`A)AyZN<|q6WD7;Oikb(a0xK0?Eljm?oP^5~~FL3ts5`amVelWiPn&Vt{$HunK*H5{K=|^oU={EZb*~d6A!Wqumn2pA_i6S$4n@BQV^-P$>Z?Oh60CU)u`nL435)+LHw<Em-=Y9|wa_gQ*1;xf@Qg+!dw|I<A(DhphWUaU!P*93x3MEl=cA6U9U5v~}Er_0pAQk@42m~~ramOaYpNnB&G5kpF;7MX+U&EXYPQNkKIR}K)xvb7^t0YYfExB~i2W+%Jb%_(K{zClYZ7tx*lC42q<i5~?Fig-!I_$H+G)^&mqciQf1vCoPLXa2jb{~Um8l_0_A1Nh;SP)S=)Abl39Hkfp0(U13Mp+k8N}$uJtIv~*w@&*J0CRiO-u41`|3sx`$aRKQR6lQWURtOncCqS~)Zx$(EhLuW?QwF#ke?v6;Asvi;dF*T)9>FXlBck}O4kC8WHs9T$5Sa-ZV@eNVU)o-{x>cPN5o08ex)xPAyT97VX<_JnVNBU|2UD*+vmUB0NwqZmKrB()oR2!0MR_blEn7MjvxapR?b=g(sc54(GYF47@dP<mnqc56?&x5xSP?_h);fK;a8Q<XXg|Y&hakBb&U21-YgN_CjKged~<W`H%+tACB(715+&zFs6c8muCi!!suDnM&lD_fwt#FC^O8Z~9M(gphIj2Wr@o^{M=01*6}<WRyE*(zsEMc#hk=6U4c-MjsxzA9rxQ(Fe6*Y3D5-_-;b<|cSC+~NYQot~yt~`COGrYm$xTe^t`XSaVqn)8!Z4@US=xrDh^7DDqwcTN8&qJgYX$b^z%)+cvJqfJBs>V0p!5&4(8Aj+S%GNfl-o+WY$_fpPZTOCb!=Z`d!~gB97zPZ?DQfQ4R{E>|3QG&Gw)rp&e_E{EjQe>pVti7A%(FK*YB+rk7D|nG^dT5k*x5TFsdMKJZJx-GJ;D@!vVva&?GXDr6%_i_fkHO-kVVsXzP^iz$mVGw73Qy#mLLePEPP*>1fO+2x6sDN%wIG@)es<b{#6kaV$VMDm5X<p4K!TA`_uL`TK?4lHC|%hrUz<!uI$d48p&xffOfx<kjr=oU14Y9=`G35eb&Z+}@Jf2Fz$XqcMCtkN?+{Ga+`?&3z_xOq?>i&g(Pk9&Trbcn&ncF+(EI;C?R-=oc-5#MOR8AyOZ-#o62P<lU_{OgQAcG-L|IEOm2_aYbWSS8X$6#+ZYufr|Yy9NqrF-Qabtyzx%K(4D@2KK~Kj+$8jAxiIA{`WL2;(<IdB&HUdNxlq%!9Fe|SK_Z<C>~=fLw3uDGRT%NeD(-k-1&8~UnhZF+6CtWx($+8hrs~gfuMdl&X}-_)noahAy3gw7`-(lfYrd}+qwgb2()Wq-{Lkt?RXK<&rFAOW+n7%%3b)lK&NV-J`2|1GDiVh!iSqL5?FFabd~muouHZvd#k$2ziCpOF2DKNYkQhCeUH4utnNm9LG@5sQgi67I68-6%^F_mhmnu?{(@<kmhJZ>MYh`23=2rEvYmx|k4{mgOja`+y&Ad#y;lO%{jNB_!aIr@@vQqpmhE&G_J&v&+Nrg|)KAd8{rney&g|a9!bMsq$hy;@`cAwDAV<AQkO2+#ywAB8Ut?DOsNp)b62s&ZZf6`1G%BUdg(&tyyljTpo2_5JWxj`@jw3t99`!%?@P`qg4)`GA;-_;3Jjv=$dT3Gv+pi5KB9}c7uTet}ojUunDY5}Zi&{XyXWMIJ^<<tMsVu1bmXn=9}0~D<YkgwFE9vvE~N0VgItVake!mhUWg-&Y5<{E+SML3))IiuwjIg`6_HKb!P=!F)^0s?Rrlk}nV(99bk-PE%BS;@?Ku)v$wxO_v1+XocoMCLfEkJ{SQpfj%*V|D&_$6X_Fq9cOvJmi^sch8%jCP3_FMoCNHeT`VP-9pwMqtXg()XO&UF&<8Y0vjMMK6n_23Q0^VKPe4Iq7|(o5TAq|Pw<ZttRX}m#f@-!_gb`W{72Jxqhk#Mz@xbi$eRHRaCC(_IHhr5<-<1+6d{RXQIwZAHwmbAs6x>VL~L<ipwf14+>x_F@ndxG)_5ikqg06lQ-%bg%B8oAfvI|!Sfq~G=J8O$@zyTSK)9fa2XtS4(77g(wzifLP~<b#85-%$!7{J@Lk!3h1xd==2&6A&n;aqobPj<!I=8W{N32)le=dtK-U^i9n*k%Dga1M644~#<^`C>z!+d$IloT;5Yri!HLhUokni%@)xlL4b%AJQqY$Gj-tHkP`gn+O}N>?=S`&-My8$#V9<+_+aH#lEOxlfd=Vd`UVM#i*4qGsCB7K(1onSmQ_)wE-KYKdT09k(UHn!sLIpGe<%nu5UY(klDld*<(%(S0<c`>8;<o34@vbkWX7M^H}NmN96THUUBE0w#X2cq3R5OOrc+%X#JE$Q4xg2jNzANEU>1%t@6kfr#Q1SZ7z0<1@3Z80dg)Oi|tY1uLj-gvKl&B>{MYyttk-sGZ1>ScdL_?$!D?Q#LRa=`<{pxytOIF{m;?fTZ{D4-Go`5;SV|-hqWB_Mh|rjeT)T8$n>DfMP5Y>$V)_8^lZ$%`iaD88R6$_Pp+MKISF>WMVK&sxJLdOrn0CR0a%FrnP~LhrG-;R+S%0<ON)?)ujQ^rS<k@4HLw>j$QWRU82gi2x%SA6*t^N*Pw0A@X{%m&)1q&+sNG2lz;I^d8Ms&EyZBNtL%XH`xG{}@J+!Nj3nrKW{{T!>aYPA1Mgdv>t~w`iNHM2+P`nk6rSoqQKVmZ;`fQOd7w~W$=BZCP3U5`lMvlkxxd#%;}<euA%VK`CLz41i>9_%0hlvQm6dK42_D*qeMl1V;a+E(s@>No#v|iS7Q<RLEn+4=il&y_q#JaJp$#*JM4TYqR8j5tn3)u7f2}<KK$%^E!2BXVQaPRaP>{&%mHFo0Jy$xo9>`>4kLt`6YYjkgk{et8icS9<)iNc9yx6;au>1E_E#fuV71*}?sL`w-V(hYmja{r`-H)UF*r4p<k2t)#w}Hj1h0m+9+aV^BZ%XCwf&}4S;vw*DVY_2?7;4LG_ss+#c}fC9OXuqbc4gyJF}PBu!!p~~l#&={<McO{Pl&FxYz5{wl@n_v54=-uLqU|zi|fba;)73ia{^vQy0*8H6d(WCWT-^@J}yeAGb%UVEzuJgICq-1abDEH3D6CrcvKct5W_{e+%VSR?VO|Mxxec-Q-a2#@xs!IKOukF>UBKiPY;ktT!6nv1SCsZn{=?3rAjN75DIU!Ix&8mCjzGai=<VT$CA(s=Io-H2}fcBbVflleGgmZK?>SC$<bJJ#M+6TzM~gsG3MW<zGG(u5)uA>SCBA`<<~RjZAEVbJ*p?A+*^x07;O)+dNSPzw$JvaAv=!*iV`^k65co@EK$6t@yBA>e_I;!n+&p;!{j|&UPR8r9-%ePi(Q~A%axa8G|HRRQ2!(TD`L`qUG5A>Y`G%ZJQ-T_EG6$=r=@==Y692-m%o6GiC1nbnLn|VY4D$LAg^+EgwjXyGgbcj5@$<wd(#>_AI=q7ln2x5@9TNfe+?!X%`iG4;QC0U<jW@{pCIb&%UFXjbrL(kD4sXF(G{tol?$!RYZe{!?<*<~%G#wjZ5;0@LmDC7y9c0BB$BFdBly6p#gI?&{@Jv;4Q7G}rP79v7rwlFSG!pV*r@_7;PW_Za+MV`S4Nr3@70nnB>_b>pibN%s*VSsT2bZx=z^`$A@k0lk-XpfN}4q?&?3!l>wdKKj9qHYyCI0JijwxhrMuYL|Ay6bF8ML0p(b&%mWKSY8RgF4GhzckCei~^nOd4v;hSn6IWSo!+Ke7<u~zG{f&l;Y1-t^4YEpi%1PlfaTZ0P|ofwy!J33v>cW>{<)ydMOp*51~Uk6Ws95V0=z_Oi(3Y|;(ae8qOmoPck1Z+N?S4wc_?B6oQ-8_h$;TzW|V(q0vd+RF0zzP7jV5IE8VMVIRL?Ksptur$R{S!pQaKPpyKOxZ)NBA!y5FxC%8=It;+N~IIvw;=IQ^rS>iRrd_{+()Bcim*%Ef6lO>RU-8rn-~F6}Fz!ng;=&(tK7y0J|^Qsptdq)Ju-QkLVP7G(a{qVbJ-=$4mW;UtU1>7hrdP1RK4CoV(8N`*R8RzF)8xVNMou0)bHsNeyteTlZ)zX5I}c027|-AyqJGo;}+8(^q7F_!}h2+fibD09+!17yg%Nfj%57ZhHoR-5q)7RBWWogeEElG83{sok3vQZ>=x;hh?Koe`_M|Wo<J5gaAnwgi)AeTG!00dQ6su2?lK*rG9hom~e!1-Rt<~KBNfO7hFf1KaU8!=Kw9rPR-uBm{Lz<-bo|tk0kIFGYMuErq$y^{<|twqkP1!^GX^>WFj$sq}Q<k<{c6!g*+J`4Ym!ogqN(}R+R%I1q!dH>t<hEcp}1ti(d=h5}dch*n^Pn-LW|Wq7iey#t;(Qw`rN%*cZdhL#uuz#?k)2U{T;2v`-+&-)?)e5$#duYnb3(>&CKcoLqo?bzuQCw}eYJ+dzU^NU<NN`{=5?hZLQVcHXbQGq5t#$d~IDggQnUiR#<Q$lWvc%L#wNkv5^x0yboD42~j5CADoHH|z6?1qyXmFR<h?jY(Pzk#aZ%Qn;OngQlp90&)lNZ8*yG@8$o`NEQgR-ID*D8<q?Z%0lq!31iu@Zw8+@3X25=q6~g1O`e$Thxj`8CSXdaD$F_v=sX&7%@(Im*hX!%+#d*YUJGz6)U{+f4|P*FnKiZ^!jL6fE9m5{n^bI#^r&SRU1$h!gq;C|9Y;|xP!-f2Lz@9RSj+?f{;G<Xst<<;MWp2N!N3IBxeMmzH3%rCAOV7y;&(4w-r*Ud_8$sY>Y$3AliIZ8s+_dtNZ3<|-8iErgSlLLxCP|}s6(;W9-4GhyY)|7>?=XQB-voPghe{jv3xK7Fq9Smk(9@iV0XG)lsgc_{M>o-SOiNQ!aWjANa>RbO?MEjXkJ^FE=eqp>K%VYa$luQ=YFqh3J7beuIh|p5y;8B^vakg!Kw(FLg-cK5iM^48KsZejIg8J8!uwysycM*4(YMcAR;U4BU!gv$@o$y`TeP@S&^VABKq_^ad7NbMTRRe`1HMZO)ZgDtziMZglFkoUfA}G`nz?P`xZPP9fYR^O<^$uU5*72Oi;0!;#c0Tsk}`0m5g@Pl**En64$KY)#X$|=N?o@HpkiGdHB<?-II=%hVZ)iJH9)Tdjh4n5;V}&pxpD){CtW&{2P`jktN|)3zVW0dIZDbpntYVFoGID{vv(CMI;3@ji9xx`VjlWi4>*tzFz5=HYrAwxR_<9VJ7vaJl1=#0&28yA)@Mko3hOrX$5)%Puh)buxqzsEcTvDN&6l4m31R6CS;|anS3CIm9^&V)&36LE%EQ~22t>ISz)4l%~Tc#?sHujf0M+p{9g#5YJ*W7yVNkL((N0J5x8{z#}!Xv7-MjAlUX2rH1v6Y{3rWu(Hg#pHTjG^Q*_@3^wy-r9=ebM38}i~UIhwDk!Wcr^umw?HBrrTg?%@d$^)lbmgMcBe0;$P<*KGVV7&(|p$+Ig4N__O8i_54?kaGRj;tP5ZspR(->zcg1?c5{4)o4I-ZLe{&|TN{Qp}MI6*JJSQp^?Z;MXd8SvO1x$2!(zGF%2@)x-U>F4mywn7TNGh(?YtWHH6C5RNw8D<#Ej;<^*?H{;HR%yV=H2at>ak4{jY>00_Ix!7~0@3jNqe2KButP<P-KxK5fi}eCP`d|b|pOH%8mdx^))hutW!QIx{_3#`nxXGgTWd1jjq#?+xiR6cli7kP>!GIJtd_&z+lV+twxt?q_ajcexsOJfPC_@Z(ruPUuiKD+vp0<AKiVBlOVzB?X`=^qVi-1R)L5+TUoaH~@#*UXIR1X%lv@wpGD{1=AEzZL-0kklLF6FzE)KYG*^Vw0=c1AV$8&C8D{)i4?-|{||0O6eeyuKC#U|^1&K~|e{d$afbYfu$kGPSI*K<}P#K28w7&Q`rMV*X^*Y)eCn8Jfus!eI*+&m%Ac3O#U3Duzujk;Qc|;#eP<JjLzDL>qTRkoQiT@H0wQkR8OxNGcj>F$bjw$RJ=P?kFU~Jb;v!q7i!9i2vzbs^u(+c};YBDjqo@K>XA7Ey_Ni7gxabhlN4XjKwa;Y(SdPN=+D?_VNjN=**k2@|_h{Q{33v;SF8i)uF^9wf@~>g5>8;i1R7wQHG3$qPp2;l6W+2E(X8S!xHWM&^qStey%zvj%D<oM6+zQ*~wt@WE47K+OhD`UGo!yOf(kSsMY{iK3XRf&S;ppF5+#EP#QB5JiJ}3xB|&RJnut^D{hT^!6PSCZx0a6ppsXklhD!kxmbKgz$Pm&Xk$~Jck8(~60hG;TA=Lk`u(=VCLmDGLXqQjJJy6-_sLAb)PB-TtH_27AV_%vvPMiq1$KAw70F!WL*y|$6GT)_E~a-GjQChZM;<?`?Zn&d*<6`&RhSABp}(Ap>+{iR|4o^EPEOPxBLoG9$}<e%-pW^@dAAADbsm%W73Z?UI0x8&#=6c^WIde#RZW6hsbVgn<>Ip^<oPktaO==hOHa$i3j;%v&)f{tRm4-U$@gArLp_djBjvlizpvgvr2<<C*QHpy01u<_P&z_M#JCKt8l1q<bLOoaiar}lV*y=Ykqwsg$hj3MJrWWJw$joGJx|7Id4B9el3EBPt8qN67JcC}b{f;*9Ue|u&LC|<saPRHU8<mjAf;QH-~|F%?!hbJdKzgR9;{Q&i8}w)v)#1ihL;&8sTvhqeF4PGy9!yEONkOJ=9RokmWQFR_h@U=eGB1*B0;RH5z2Fha^2_n6|yf5Ey&^J0YOQBl&ao%c)wB;dr)yebd6)bz}g6!OM$JHw4Que5;dtPMz6qhX<YTd&xjKbJ8>S{@o}0GlpF>hMPXyfGL@Tqt1OGIKliBobT8xq>btLX#0SC`tww!uP~R}y@YDhqS<e}oF8O%zeGXZS9>qTH=LC?8t1yhja4d>@wLzI)+VW;oZ&@tGD8a}<X=(hJ_HxW*UV<CWd%31;{D^Q@jppKo7V<$^85SFz;W0Z3vcn0eMI*QbOmu?+sUVy*aHvzFzwHR-7RYJB-=P4vJdYVZ<Br!}p3%h|k6ES)a#mp@FW@uC104ejI<$v3*VYiIqAVIDWOZ48<<f_az23#aW-0~r=(x8jh02X#fo;$n716R6f2XFW{hfBNfR};~^<pd*nBhvO_(5<PQmvdAaDKp?kY31}Ce0q=VH}a(S_T<gurIO2j!LKZ#VNN6yi%fJdv_6TMrNJq--QJ8X9V(&Tu@vD6&&;OfXzlToBj!QvG~-JPzPFaN}$m#ZFUouGSizJYQ)ig&;!Yx8}OgM_EX6Kl3xBsi9Cs2W7R9<WEEUiy=k7<iw@om)fsY=<F8hXZ3M&0z1Zsk`dU`?DkiST|H;~eWO-KEVUhU)eNOstuy#=%KR!Mzer{?pgw(_y4h^;Bu(Y&MKF7Ns)tCk_DhwGlrsj?VP>~y>9b_j*iE2bOwK6E!#G%PKGG4+62^7>a$Oy>6d_jaU1O3aqWSVZKgjW(@)bI*`=oNtZ=){+>h<C8~KJ;OY>JZ;vgo~m0mR%Z8HkJi00*sgF+=%kbdlf{A5wKVluhA3&JNDZfFZIDH7!Jfr#zvrKSKT%h1ZLd7p$?V+uJ7uRl){p7S{`~PZdT6iPh-6s{RabgYQrFe#*X6C;FhDnwn=VAiGK0seP9x&Y23-zJqaMZVI>2L^@Ef>xveh-G4@x5rRa=0WWi5<11-y%vA)p7ukmOOc9-PYD$2BYeneKkIhy|h0NsPeZND!~)K=}+O82HsWIxA7wM9BkL{oK$YO75jxsidk(X%B=dM~IHZf~A<5smzgNg)O~!2QSEMBe@f4Qdp*T;Y~{-);RpzYsA~L-=sBU+M=;a<RHorlXKEdt%Q50q8N<+NsxQh^ZoNqw3W2(ypxqVdGCJZ(9yhUY3N2p&#m0i&rFdrK}b>v!#d1m3{<ult%R-B9x`DbqAQGuUPt{^m97qsqv3xqK4N&)%f)4jOhIK>$q>vm;AKC%85@QeGZJ>;f|m=6G`B~whw4=J@9Y`3XXFeUl_{~2*V$?(C~u{cOXv#ab}_c?xris$4C~+$Z|fkR%$RCvFgR)j0pT`{Q883R{9~sC*Ng?Hd>Ej_UFdpL`2;g73szuWW41LA`U?O(vaAqKC$CIS&0!2bOHlaBiq`?cfxV^YP7n%rdRghtb?DX0?5rJt3&g}mf#Hf)gi^{nq??h$Qj}pla-zpqAj{Jt6iQeO(#B>Y%`k@%MB`D+kS$|Zi_nl<n$5*0PRbBQeOq9#be=l6J7Pwhx@UChGE2uKN@X$SimyUG3_3*ysFX}D*B%3dZ}S%Xgqry*B$vY*{{xyD(Q*E-uS>~=4?86+}}7HEvoi<T(s$;QOfum6%C^<8asi}g!{N4@0Brm^RX9tBj|%)%k|HjwG;<@P0;#jVFEd8)un!A@lKmT-?@wc_r*xUGhH~_ISW(vKT}<DP66widAq%aUb)<rsGm2|S}-7`h9_8E{tOum7BA`N;B)CbMCOiOpx`EZ#7Srn@_A<ercvidvt?mY@27%%|Itc{8OdFwieft#@Qx1Mr<6O_6e(9pSE1fUa8V{WWuMB7-*`#~VQ-3yy0C>HkurQBI;xkx5_)VdlLnF<>Jh8J#~64gp@QTZrFX3kh4@WCMSvRV2MTIU5C!N;N|O<-JaeW(NTRA!p1<^mXo*Gg=@&HG{od1)15u!|iP>IP%>NbufTSj2iYdM<taMh9<xHmuH6+jC=Vv7{VH_Ni$8{ENiIM?OdVQ0h8BU}AS9gD)v<2{o^6Ruz5GQ%ep7c6XZ-0JeIaf@h_=Dy}0&kIHH>iG)m-TwNz>f#P_yR{a>Zt7we)8GI50}F<`k8Maj<_e;27eGOU7o>xg|QMZSV&>ubBb?}HWc5t^P3eOina=El|s>vBu-c&@8zrmAG_vLohrf9DTN5o%wm9fyA(5fXDn}nVz0S6@~p0C>w|IxJr7;$39o05oQ)4o(ODAAnA1Kty&>e~?<CXOV<`4K5uZu344_k}Y6z1;r(xx?R0rcPIorU(6E%s$t*dMg4$6Xb!_~J^l)5$CBB1rG$;30;c)2aZmU(v3d2dK?xK$$%_X00*KW9s?9KdkpmaYD!$FQ*kO*d}-Z#L8PC{p=SA2ToGMBudk5dal4D`Nq1gf}!BE7T|m%6boTTeEG!YEcN#v&^84`{WWH^jMMp1a(y)<PKkjIt%iCpp>1yd!gROZ!yq*XN+WIEMaHJylFHB2gSsUQkMN*C=C665u`UW;(7zJskm0m{k6--EptUAUqo*|0jz?T0Fr0Woi~ip<B0L}`9ezKA98`2!ByJ)h$hqF^^h>klu5m%oHB>Kgoivz8bayb5Timv2Er=tM$r8$Qxo5HSNX6EKe9-YBuAda4szP82i>feQz>^WTV}dxNdb5v_j9Qb(wCtyr%h>;fmFV*dWOO^LX7k4hhtye<(N1&A-|$TE#@TuB#Z<K8R5w{_+E}cbPhnqf%hMnBXvr-g}L!8bJmITp_<Zk$j*28A$Vi*Mkx`z>uQ^gIxu^apuM2D>$|#gnw9Sb-f_1Fk2?@nDO!b}Pl1BWnklz4&TEXDA26Q56?4QVlSj_rS)SGfj!_=XL8QMn&katEXZp7%jb8ys=5oUVVj)Pm_YNn&zw6mp@4wtyxdP(vZdyu0f<;dv4<^iU#%SotP@xvyC)M!MGr$b$q2X)6PL;U`1yNo(u8>i^!MU3&@J$eyTd^giQ~E(Ww?1c$z;BtRtOWMZ#cFbyuF9-WES7$Uq3Ot1buCGkZMxm2VV5=2inm2+an?k<;ogt<p`FE&aI#6o()3<U@BP8ZI<g~zau2&G<$4Pfr#OY@Bp6gAH#nk0w3Ow8qA}oSE>s7lMsysE@ovw4XHmJsUDfUOfDXL3)==?KiRx-;7lnXI66LN~Ws^hZJEBW|b->}0@I-hSPu3lP5r6J%Pz$S2KFn38gr~I{9HvDI9PJ*95_ZZd0|*Re+k6pjV=)F^kJge$(mL<%@o*<EOxOd;Y2m<r_>t=7m<MhC1b#b7%#bnSBAc(K_B5nSJ8HyW@{2<Yqt>}Oor`cbpMVsheRzu5pzw@<G623S4+^jpeHin0E-;l<Wzd^rN_z*33dln_!QJR6aS-W~Ez1?*=eVuFp7#MJDsPgRNlrllO~|Kkg{0h#BPZj6Aqkh#o8hYokQh~o56B9=7C0FOkkk%v<37Q`gz#qr<tZ3=3gAT1KFADl7@`=PTiA$t!!|npOfd`e86L2*6$%c!6|}mmIHQelzkMTwC$ytg<5kZ23P1d-UnBxx;kQztp7{8!hxE!0LZAYl9f|XG$O|HgF|7l;7;hJAO7g4?OfXgKKhWH}ntWk>kd*n;rwaZDx0+1bdn)2ZtL{VjTF-m6%Al|wr3`c{YH!#G&-nOTN*>I1V_<q0n!x8rasn@bfq>Dvz{JIlAd<TH1eR92&Zs0Vkk_fjh?I3NOM)H~Z8$a>C~Y0!B^j5)faCD;%&Am$S7<F`)0x3$l)<XT-r<ME?{UEmZhvg!S_Azw9l7&$n^)!7%Ne|CxuazwBeIUFd^a3@X{tb}C;pyi(U}4$=M@uKI`}pXG6b&wv#~hIQcDp&fReK*4vX_6Rgqy$T4$i?T>y1(3q<F{i9+q>?DZj29ONj7*c01gJ+1*G6bYdpz8J*g{PJQwME`+xII<@c!!9N=u(U>TPjUSSoP{c+X&0ev`QTpU&mCOMSSg7EvDp@iv>VRTnR=DW(`u_OJ^9!;Uy(2KJK3@v(s%Km8y1{$UQqcKFHf|?-mI-L7u3mGlSc;K;z)?>2y-@H@kOAbUie9nek0UGFz6TLN$50;W1*P`@<A*3%6KGLp)Ec~f#0x#FpPl~E6u2qovuDyW_S*=gO~egrCOtUjoi3!X$xxZ=}yn@4+o$|*xqh#+AX!^Tx|ycvl7`>yg`7>wVo6kZQ~>~RElX$yH_l?A#xOIZhOWJB;Z+qHcMF}auyVoQ=s*dww|2BWM^%yW-P)yG20KdpjV%iRF9$tM8fr=_v?K_ykyVeqL*Asp{K)!L_w;-y_9ahlFv_Esi=orE?kKUnsEQNochq}uC>fA9@h$w@*dAwG4(5XxkqJW9ofa2g1g7)Z5#<wJxe%9*TAOS*yQE{Y!sJLDY#f6=Z}d3Kv>lrte%4IRR9sJAlGLD$wF4Hn#|PtyxAjGbFiYPCtaI7ab{0tvr45&(q+vbZ!2{B(IFJY0w5Z(auQeDrVbsI66QXOX^%v7v}iNdHd3)o>0^j_dg4|egTDe_1%(*F(#Zg^QE)|b97s)4ZBC3)3;w(mXbm(jG8XC?Z{(s<cOqi&*$&_hIuJJ)`w^!j5n_eFB_kTsCm(MlK?QpFH9-OytaSnwb-=eilpt@^Wi}|31feJ@vMUN=;e(x?tBYex#V`_<&UJZ;3fRq~;{#AJt1Fg2(YMgJWc-<CpC{I)7{RQ)J9dRz^+;qv_aQ)+mY8*}!(Bapgagm&<cV%;e%iCDss!hfzQ-k1SZVX_nABfzNgIq1HYkw_9u#UdFE?vBvib?puy4%nHF)O8SEjp%bgZwuiFER=bo^$$q&H!JM4+ZGHi6Yi9lp^v1VL&~xghe)Lfm4n@QW-;sGu+0f{$sQc}lKD31%qjU0?~Ii7s5h89K_dpr<<*VIi5GZh(&1z@5ou&N5$kK+BVvc`|Jx(HALWhc3wBAjNBrcuSSx%$SKeFGM~WwwI!_r0eYzI*LMTYo4w|IpGGh-^*(=VvZ3hEyr`!?H9RCEZ)7vG8A44!<Xv&o4fg#IO2_Qz5uZVnDC`ib>Ea~)$Dw#7(R9nXm{!D?RW?<#(bkcL#H)>9|;65S%F%q0ul|RkQ@F1rHvlrcV%qlP6Gg33kw)_XBkI4b!?6-BhZ_rvG;05i!=f`)@@2*%+#%J7K0vRKMIQowDh~B?=y1<-IG6@)gm(fl`7-`d5miy=>VNl2uUq-TL)O$ly^Lq$9?;p1E*9T5x2(N>feo2WxmMxac$M;4px`sMOJLa$FV1u3-M0b{`$O>lxh+VWpmGFo3?tj6+g}%Scsw_w`5^h{MnZzMKXm^#>E9n*k!F@BNvz@LeQ^@5s^3vA=hyH*AD4qL~kv8nSQFvEk&Z_!t=#sB9n=xa?>TC1t^82rw!GZr7&*+fwg#5@1?+e9UmtDH(*&x+SS4CrK(wpaB>m~%>k!Pru(RG{g;pi$M}jz`MAyOm*D;s3`VMGv~yd6i`weheR|7h(2mr`j@(<>IE#sI7xrt>kB>R)YN<7O-&ez`kC0Vo=9GfR<Ly@<%_%Ghg}%^BugGujA5d_Xkhb;W+ux1OOKVOYs*&yf@hq7zCQt``>Xej;UXWlzvP$9wg++tXGUeVFVaDB=4lm7ZpMk^DPumgRL$7DyNLXtM70LVA39dW_BPgQ?k<;xdd}Hl78_cKw@H{3EOiw1OizWW{^yIdFtQi62_|h)(J_8k*&9yc_Kn4_y4=(z#Q2C{BBl9B9Ht8Jr8~J}sBK%Qc?f1QjC~H<#Y00cW$jP$)%fcH=IEV6XCw!(Wgxp@H$C`E5+N`Y+#{J4#?LFlZBD30Jjz*Fc&BIY?KdGnnxHjpTab+JEVTHPgp6eYSZOk(e*@seLP^C2XN26NjfoC@)z2d&?_I%ms5wL;-{W>-(u(;j-?$>1#U%~rHWX%WbW5g<MLoWG%yU*X@Go+-Na&WdsWve(&fG6OXLk9ElO$^8X<W6~xN}fSG4%ErJP$kcWzy$p|cfpJh_hn7{)Ij&$s2zn8=ns!c>tpq*Bh=o-x5E22;{3b<Ph>n#QIgIW#!|1^%rho3asL}#<~$*Ez4@|;hcP!RpMtb<h_Zn#h>T*whoHUKT1_$foo>cT6z@5)WVS^TLO%QGL_6K}<vtH+p?*K%)6P6Dz@>$pjQ0{krk0Q<<>LeK&qB@QJiugKEmzS;0{jhKlP-}67sRFmH5fFfOn$Ah<)pU9AE8z_CFhm?`snU(YO53d^LY&*#;DL%VvF2hxNP)q3q1<#|9`xuNW6ZkO%)fA(n)H{sAXhZnn$dOVKR<!uRw(qIh_c(9T3fNOfihD`L)kueo7H7NF3{EL*w}7!z;u^h7PDjl0`dHspG5+roRcF5Dg;W{%~Nz*nt0mJ5Wz~Enx@3Y5?Y>p3l8<<?`T~oDpcq%mLbz5|?lAC9ps#i!Vf@FBMAERVvV>tV?gBIUXXl3dkBH8|mytpiDcj*>Yxl>BASW(~f>yC2UkPwwoy)K?-N=H`O?#y5$*jcjsJXlvOWI`b|v<gmxv>A{5N-y3i=mB`5>0XWb#E8SXgnHQ5&;#ePQyuAOnTBsQWj`|^1SQ?2q;{#i~1R9zPbleGdO{hxsl-Wj6kGCAE>6|)y#Rw4les$$9-Un~ek92M$%hamhG<%SU|D8{C`@qn>=!u4*AaPJAPErE_bz)&QSgS<RYl?BvVQzu1_8ez}DME;_gEV>`366G8ky-b#%CW)a@hu@mxE`a`Y1=7W3BLYlvp_`xcNXCS5E{zjxKs3+#3PR4(V}z7v*Q7;Eo)0w27m)Xo>g=zM_0gCHrKXAOUqnL<%V?@YtSL`Y9PLy!nut~GIw0B$iTUlw-x>=U@}SL`w=!!CkHZuYJw<oo?o~D)4k*{k6(X|c{SE+iS6`#Uo9bNyif~cI%SR+nhPy?YmR;z;1O0068y(W5rsPl_DQBwbdHontu}hsES{fu2(MV=?Bf8n{jm~yMMcgHZ_uWkSVJ48_i*_8~dMeo#B)u8|95=iy?K>n9xNOy8(*~#u8aG5jSaufc?!06|YzUBbs~!22J-LQZfssljsRRCkxivne#;Sa(BMfqz{Lww%lcQFI->ZB>t*ru-Mis_x1E-BGxB-P|1CGA~#v+1BenMef_VI{>wv1DY7+m>}99T^^1NA`nilTg5v7lg>z_A6a<ZyKjlrzZDhLSq;=HF^h)cK(a;YtXG{umo7agz6JBk#-i4)5+!HdXtV6P6Msxqtmito(QERJ#x2|8#X`V)&|BHF-|xH!gpRDC!1Zs9fReZR2%c2axn>;7BNud#|(2R|s}HbXWuD=wc4+F7HTU@OT8u9$m=WS#46id<RbVW?3te6nLMf3VV(g*UW|ElTGU4rhrJA$b<t~4NBbuc@bz2^P!I0vTO??y^|-vX#5_3`1P$ezZqEh5^d~v$3O#&Xm?LjTR2u;L2{WE@NwvzF_&Ig0cn5y%+j;Inp=`G_(6Ra!Ip(Vpla#cX83K~!9)<`^?h;8PofC{x^;ny_$`6v6;DEa*KZ>qfbRi#3#3f`Qsb@`o^GYU`PFHCE+8_YB-U_#eE@}o<v2W{HEEZ(Xf_2_E|$cpRzj>``n|`Am4F$I3Z{kf`jhr^WLL*8h0aFkhD9LJR-kYcOxG0{?FlO&Ggzlwsn(8?YXInUMJ+(vh~7<hy32nuG3CY;n}8)!BD2vVet=K!9dzt##dc9iYivLkF4cQRH#Q2bYf_W$)xqGyL02udq7QnXZrUUkm3MBr89I|a@d8t*jyM^BlDXeGz$*lT%GAD$1@t_ceKt2@K)ms|cLEwgja9)#b3&>7#}JP&6P1Wtqp;LPIW39YIXP911RbvzfJwn=#6{09Y7@j@G*andOg3?ySb>dAf1fwWS_D62d|XDF0fH`hqFbBYMEhV}W1VP8|KHN`nryk0#%^x$b5!cqu2Ymjzk?$Wv|FaJx#eq=I-_s&ZozMPv|7Z(a61LivgIP%yc^Eu?~3w}Kc+fJv;x<1D0wYsQ`oAjLFjm^LaFp)WCM@Ke#6Q=TGycgs-g-=(5a2UZps!=#Im)__d@np3Qa`z6wI&Yu@&Z&5!0%Y&PVnV*eWGw%ELH`hF3A0S;-)b-Tv_62!pDR?&;g={SzW|44yYpRsIjD`i3d=k4@gISQx^4B{g|(kZrBDSz=BPX5AJhPPF9~ul!Hd&Dwl=1jInSb!jL<j0U?Dz;`rvp~MRhv|#m+!0R=D2%->hEig6oH}zNd8uY$82bAN?>j}=$P~R#y{-70=6=y4FD|q@zs78#4WePW~MU+ngsF;C$`uaViiGy5F{Lj3Q&&bBf_`DxN^i7~o`zJ8n#kef>tVK@iXvW9s|6!n{2FmnV5X|DjR<D*vfwMDR6L0mbhB9x0Ifwo@<jLIiJA8PhZzp^@pD|$K7`|&&LyptgE}6h%bQ~fUI9^h{PISB#z$76I;khFGhOJ9R>-*d>cNN;r+Inb#JgEIfRy>W8FY-DbfJFx)w4$RcADzZPp4U(9n_L`y5Rb<_67TP3EQZ3&Vo!6o7NWINAPgZFG$}sfz_cLxZ+)jv@1Rwn9=-GAe9T@1@H-w&;%_`%hJUuO^|7dk?>DeXj#{}GLILtIeNh(iz~Imet<ONDm3qvTT+#-Pw;v&v+z_n512$|bbh~?5P4r}*N49b}cALX{nx}R2V^D8NrY8*9=TMZSnJI`8zJs|yo>?}|vksi+O}efdlTq1*Bfe*(r@=E;=8t@@my8E^N$UHxl~Q2shWPO7%-0CZ4hkmEU*pc`IX`&Rs7GNtM(7b|Wt3$Bt28}>$0cEzw*P<aN9mCdXp(Vh2V;?mWN>TL+)*AxRwRy#hOvIeB8f9h>QRe*(K~GY!K&!2Qc8|ErC~Y0PHP{)=aIaw`I0tcnUNqvOd{OfSN5G3T=XDw+Y?aoFH8S->#|S_Z@Ti=Ve2fLQ;q9YLvo#S)&;F;w%8#%#DP|pzX(5XXTogB;NJ${BW5$fv~?jusy}t4wubSmRm`m?%vT|ZAoW%L+ipyc?wbK){af?%lz~5(a}j(+h8t-I(8^I{C{ksiBQAIo;%gawj4%KPI1n!fbH?(MKt11l3h9%fsp|Lcr8=Vt1$1jpPN-~u<?us0(6I-n`4<{?C)hoIIY6=6g;p@zt?x@2WFrGafeop{ZcG_6Cnj>v9>aDq#ts6j`d#3-ly9i}zB=ft-A#R!5w0w7L;?A>c@hR&HHQq`yx)CPSCm7=D3i*rjXw;;+G29fJgG^h(vbtk4pop!rrtC^Npu^yDb>JjrG7jLfeg7KtkDVK<Lo7!u}!e7b=c|zUN?Icvq7o|{jv63dI*H$Fnn6axONSP_|?@^2ipmyFfgFin5`mTg2~Cs&V?pG-20E}vJi+RpeVdh&;cl!p_B?`E5xWHbU0rvngPM0jmRHjauVEAMZi#iw~<99zQivHH+r&6`$u#1J*fyEPA&{JAOT#MHwJF}v78z3%QfWHv88GPM0*YfQWVD_Mi<*VUg>@;+8-lyhcN-J3oupXHEJ+j3?c_+W^7hMGfOR26p&@bsN|uoqZHgV@g+x3GIs*jN@$q7cI-(ELKTg|x^GCsbEuB5j&`@J-!AMpNriqlC9%x`z)aUVK;azqOab0+4`C!6W(rSt>TCgkL>@vo0olaPWBX5cbXL{n#_v*V7^Q|ck>M4~TK`=ce^>A`YoNaNz-nd<*je+KRp8^o%-v{CuQzW&>*sZGFbKz>aT?_^jFc>S8N~pHKj9jG<X1n_S*@Du*2N)Yp$Z{+{J^k|y*)L7Jfr~tH<F1lTFbA!_kuG}W!~KNsTQbEPo~uMRdPRc#ML(peV+;<f$=P;wJ3%2jdNS1=oKPY&21iD!$T$u=U2TkvGAq@@CWlz*DG|UULLY=Ad?{DGs}*sH2wZ5RsWViRn%5WXbk^rG^2+q)xn1DFA*vh;Tx+oDNpjWqCD`2U{Gp+q0XpsCJ5?^>`TJ2Hv}W7WHhJVW%aSyQM@iY&ann$&o00IUV+MUHsO*yhNAsZe?Y+F1ji3TswI__?N1lK>pUd4C?SUbe*rV*@(XG?GZSTGz#&Bh)0rBSWx!FCh6bTsHb;TtP4^-8nk@0Dcu~O*W1Lc!e9`ONF(hAwSvz&_uQijuV@uI@h1R|BQk&MHSC>^t<?9a@%{pfC);%vXQlS~=WwBaJaxK+G7cbYDOc?ktnB#Q|C?=7L6r&<B;<R<-e-^1K)Ng$0J3E{lX!3l!JaDsOuZgOumly!cG^U|*y7DAa;YI+cb~WyhYff>B7k`ZIc}d<kvLN4dcBX?c9cDkOAx($T->HJ4kgV8@u5T!)w$1PGJ@FN47wN%v)^acli0&sPU!CIuGCt&5<8*;l6v<yXi!BzkDelI%D(>O{I3~d~|1CrSA^>3mi+`vXYQonfMt4<hTJ;iIh?JX8;<?Dyjdg2a%nE8d+f5N9_0Flj(q+i69LoETnjUiRUx=zqmImogCCbC^20phZk|s^mEDmLxX`s><<G3ntWoejs8yNKof2s-aN(e>;p<i_?2sp4vs&trloKO5FDtBDQ!Cl58QewjM_k>WQMb38fO^Xo=1dxwq$_?0w=jblU82m4^qy!TpK3jtJX1TbMV);@{XHE`dx(lPn3G@|^Xpyk63r>K6EBaVEkmGK7($D?w9h!Mx#^`y?J^B*Ql_9cAsy|El$1xABS%ebiy!Bj`N2zHFTlWnLZ<(d-o=#<2Q>^p@sN`rWg=HZY56;rnB_kHRU|W6)20|P6*@p`o29PE_NEp_VD6u{muDJYI55M|GQ@*a7OtLo%DXwr%{R^a20`MQ@V4|{(x~q{WElCyfYRccV>T8qWia`}E0R<NI^K^!;F|&89w8MiK_f|`p=_7(F`cm7-QG6dWm9CH%Hj3LH5<77D5eoTew~CePw0U57?@Go0W+<_Z*T`%N(kBuL@!tkXZ1rGzt9^s3(+6u<?6eO4m}7^d7`%W0pp3?_N^BOMeCs+0ngz<fc5%P{_>k4+Q1O2!k~{!}HeTF^SZ*RujQgiyxh?V{(hZ`F4<C<C4WY0?a)<+zWqt#Ek4YR$EJu~!7+i1r(c>wvNX%3UyK%w1@dT)g_hIHf!@>vv-zlnUIFO3C@zzO1T(@29i|*Oxo9;B&ZTE6sr5#R&S>ZCRT#+1cfWOEKaN^E%iV8NvI9vL4dpUzuD~fu35OdN9R$8Wq*4{`~-Vu)gN;#{ASedyC=E%!hiy))iguME8SlZ9e0|=-q<QkNtXKe<J*G9F*%H<Wd{+(4D*6ahorrx**7zEcRTekVlXW>MIK&|~6YLAKC$Sfh?Li1E8W8J!YPrAg<vZ;bhczWeQ!JFSnx_T5b2>V>SrJ~}1HPInA%*%K8qdQLeJ(8+J&W?#c%?Lk|WjigOXP1L4Dc7*QxH>#d&{vVVbVQDj^^w-UaNw%#nxU0*LTm0Wj|2Tngqv|?S8s^Tz5YFNEUubRKSpEH3;W;mn1myM*%%7~)yK~K<8bmj=4xjzA_n}C1MM>z@GH2LKFmlrCSPk2xg^4D#$So)u%)D}Ncms8SPp5`&pBu4&R7g(r1UIntC_x%k$$cg&cDF83V#D6g#5(hmtxb-m}%nI{crnMeW{x^W)?I95*;)C_iIdvrU!$B-yDl2)TV9`R1mn3I(IBr3p(pV?mY^0FJi;OM0ekn#ZZGjO8~3ZrGSC#d3)hrwlz$(j)-Y!rk)=^i>JxaVd)Rb$jKY`X#hMOitBUk<h=BpS8DY|qK;Pu6Si@muE}6TMB-SfoD+B#!=e`jxyMgwQ;C8ktbZp&21W9#LH;1*X;LJRA0J957xb&)Dy#sPJymM0(K(ba`go+0_!N85P73o(cZ!F3w%+3|N$`Ttr?U0{57cpIU{XX(qjFVbs=+;Q?YewIjI2RLoU){tERY~COT?~5HVq@FlY1g0rsXnySyT;rr1eY1Uy-#v$#s!kr6o;eTXbbUn={~X+=2%p^D{{ds>{DxW?)I5O<stc8}vHGl-UKYG$t?`)-u=yLSihMuUpk?p>cACGcQq|V`9y^(>)&gavUgkhL}8>X2)7mHVQdwF{lv>!=te@G;-sh=``jJ4J0A{+R@a~PM*>-7iv$afNFu_C|tsgd`klE+d$V>=3kY_^16>H^i?j@HJ9vc6ipq=yJA8@?B9Il$(6OjYQ15$>~G;i9sA<3#HB;wx?4u-*pt&anC$zBpzmZ{4{vT2V6gpA{KM|Dz42}!J8#vLKWm>MuEN~@RAL9uU+@$yJGKNbpDwwQLHgdA*|nJ|Ns)h(64f;#B=NC%?g3v(!F8n>Rd)35!P*AGvcyjQ*lQwmbdBH|&`%<Q#o25<(@p&w$38DE_2xn<c+FfZgn^tL47`2sKoxWHV0K5Z4evJ5*5?Cq-mi4ZwjZzfatow{6a|&2iFD75;nujG@EPO)K1NG~^hL!Zx65dFe(rjq%W>K5I+yKkvJp2oGFx_da2p&1p}6uH%wcD_-~xQ|@aai-OS*mp3OT?70w2qajo4R_<lRdpA{Tn4;pr|4X%ud~2SDRYOKR&vJ&Z4IYI1JX1>8$8Q<Ift0ELBY--S=Ocd${*+<PF#P+AoPush~A;@tvR4@?2L+`kiGERih$HfCbrWa5#4U^imf&vM}wD*GHIJnZ5YA}TBzeW_Cf2Q+KS=JfwgQ8#qvW7EzR!kp8ng&*bA%zB@G<s4!Q1-C@%Q&8>HlJ$i=37AI%>tY)yP{=r;gz3<B(4jSIEd4NaDS@o;u@>rxItX}0pg6~$WG5XuEb!Mwy6%*~B36-P;_5ZxfC7-U$qSsnd%5Gc**DjIWk!<yRS?TtKXtSkFX9QLP*7@mv2Os2FUHS!tqZBEX#&!i{F_csU`3+9LHtyre<BebV>|BW6H{BR8cKRx*5}78UC2rXqqzAJw#OC2H4C<QI`krXdpz`8{*$wd^*WAHCST{a=$w0<jkKm3lz|3S>yT7NB+Xa{4>XB&WpHSj>LW387F}g9S&3&HNxitRKC|<iY+SX(lW{;Ff=CK|(n4Sha16<BFqg+<SN-zy`3xz9wpcu#xO0#sCxB=SfR;{Q{U8#fm62TMnjTt!r|U^f1q|w0EX|7$%{@MP)(ssL3o(;u27E`rC8c2{S_~Y4li7DLgjT9cLGF5N7#32kTdM&)z*xw;{2<ZvP=z3maYDqs(IIC+Nh$mw2**AnaWacy0l17K9Ez?k<Gy#(NGWA=r}rW-z|o>&GI*eu8F0G<C~IpaaJ3-!id;tBnpop$INIGpMYZNZnEE*O@czN`R^f21R930L)Xx`R@UX=c<y|UZ7jU#x?4o7c%1l4`e<D_yvn%e)h`maos{iV78FRR#HheO>-|_nem|GmXA5;_>YELX_MCLl^v~QM0+8|Xe3agn^c$V97Rat@s6&|EY*&EE4X3I7Odm?%M0KC(^LIZC=G7nuZ2Sb{Nt^|)^p#mfp+V<l@ApojoBF2Ye^zFVKCy>?0Ny&qpOeu1Lj9X4Qqclm~=q$(9PJ~-dgXIc)5Fdt&@0(KQg$DZQsv5Gg1Wj(klC@a^aFx0EEIL0YrWB3?IFpJrwcz0f8N?rHB+Aa0IT)fE*y6tXI^(2?u98o5twcrm3bC4vV`oJV6UXSXQ5&op8gUt4V(c^pTg?oPQjb?=-C%a5X09x?k=@RJwwWL6OYC`eyl=2d*|Q|NZA7u&;(sbGQm7E}busq0A4-~Sd}yu-`mpy7!9~mj17XOYV=DujiU;6E4<uhi3NG1|d6~h6%2YInqrExH+()vMsq!Q7@n3q2O7n@JnWLQ=%OVjtJIs5SwJml_*zrU^kEzSs`#dIkO$kL~0g9`EFS^0@vSVtr1)R4!q~lSHT#yjVp*BkdU~cxs3q3IT;gAAIJbU!m6r|xytprqboI{x092(9R#m=lY3NVs8$$!d73AG8cWq|jv2;r5^f3UJD9sF(HK#(#rIIOuYkf3xbxTOIodD9XEIk-Z=nLrH}1}7dn+e&4$Zk;V&yuuju^8;iIs}qvV+#7&(M&zD$Vn%%Qq~9h78L_H{z+-rM>>)nYIU;rr#oFlDKE!yWEk}19pO%X46Rj>I5&Zi_XGtT(-R%0&DM;{;fa*|45eE+{lyQ9a?L7;^qz?&Zr`~C*3WA`=F)5XVR&-_3rNAgTh>RND?f-_6mr=d`bv$53&`s|HD+_@qnk_B%X5(zg8qwFF(Vz2KLC5+mHP1G+krJ<aiOZH@dNlbHL_v>4!U<1DvrN2vyFD}BuUik^Rw*&ud#Rzms!dHnk1=*`!aR}1EM|B;_OO^R^`ZnFz#_c47yhKlWSsPJD{=14BK8ONfM5Fdoh5zp<Ga=KwW8RjsS9VVeFoTOp?x?SQw#l63HVv3if4u2=w=<>dN}d0dq~^z>W&XqIx>6zlOusr%jvK-r$$ZoI>sm7=-vF@*<PkHqsNVgWAxrD4KV{+q3(B{{so;IdN6pwrH-2$aR)dXs!Qmw${&A-=h^qG{%zw}+N^<EEeMGPk&V0NfG5)RMGV4d{&3twkW;5Mbk_q(!7<=O9Wk8xcOfy^e8|DjJgbHtlNu|oL{%N&cGmzUXXO|!6ogmwA_e?)8O=uD(VjT>1Gvc{!ziyvk_>{GP|QTR-Fv3M00UQ^7(leRwC*12^_pgjOryLE%Zo+9H=*~3r$sBT`EaTtPve+%Rjh}OtG}xU>=Ht2Go+(yoc+z4?gf{fxJJUr{BAYdcW7fZ$u19GwmIj{$jhN=mndd<SuQq?e^2vL`eEbiwF7`shhiNsVI4u)u6J0mL#jXKJr6^v4{X5bCrk5IPwo>>O`eXMp-Z1bJ(6u>2=}d>p<sSo2s|7W*zICb8RVGc>xCldIsc)dw9rCF)R(Forg?M2ejCZjp9m6XVnb7u=Y2cMKKOsQ4V=mEq6-G8uzg}P#4D+dPDaA<2DKWN9=m(|5ZRtIlkJdeiFS?>fA;JyyF1cqz)G2I>;{aCN;K4cSL9VD8L!(+`d=`kPPnHI{3lD?u)mhFGh6mD?mVGaItT1*%(j$&u95@hHWf+zFx91ca*i=uoYY@->1nQq^+pFtyOI2;qL7lag)F<H9@A^bj|yF1*x!mR-k7*Tkefz1?YyTaN`j3tu_%K`L=!M_RUp<H9+@k#f=&2Joj8DXHdU-?(OEn%lao-y$`Z%Hm&n8gIugc_h$C<kb};R%?blx*C5zf`99)iltV4!Aq{=bY9Pd?2x0^^D6}75$)39p4o3!##w7ErS1qDLV>qnrx@RVOzg2`uVo_)q>e4<UyaT#xuMy)TqqI4nO0QmTMuPn=9A{mBtZf7IO>B8b}dx{cDUW!cYK4!I(5va?Mq5l2teLM?d4k2bexizY5$@-L5kn3%j8O4xIz)qdH+)!ufv<JqX;_qF9s=Ghr4Y+ELUk?9Ba5ZujloGgmgIk%&@@I6E@vh^J`SDXjKdY_p;S8In3^_pLUqIi>VLVI9&$)ULkjvP33w6V?LediE18iU5jfL|{09K&~B%#J-*u^_Xe`?uK7P0ISRX-aRYx<a6HbugY<lR)wrCl(ADRom3Z_PPM%q8I+#3&<Oqsi!X(H=eOFJ0m_ni&agc6gDshH?nwUy=@(_-tAQDIjD?*85Gp&jd~-sSPPVSo*m!badj2D;?=kWpRyRJ3Ba(4!|~ox9G!h{2$lAH^r0^8>03|J-s`Y(&b5fW$Aw>38EetMUmTIqXCB;SkY-_Zemy}iq;4po%y?IYgwD)Eewv1N~7e@+Cxew+7&Mv=c*7O8iJ1WcvkU`JT*GohXxi9MU%=to5*Eb1M5T6bf8v$B5`%%a5>!}31Equ#G){BrWeF~ABbCTTqSht-4k{^!5s%BUs>C~FqW%9fDtJdG*sV0bo9I!iGBj1p`jh<nZActWndW9A67G^`9Ye$42K<%tXrUvF1^oZ6GpFjNsnf>8%_5|z3kma7~;8Cb}8{Hax_tOHa29|QV3qmXl}zRmt8d9WgGedqb*<tW}fvSqPF2SK7}NAJuW{t*oHw1=YI&LdT}uvl3FEAtci^8Ee)=t_-A~c!zK|p?NMEIF)@=F>xz7gHlK2p5|PgU9jIsQX|uwwokFR%$bEV(7<Gl;c5^Vo!yAz2_md!t=K?Z!nz#6@FBP6B?h+E`uKtQi(P|JL)+dAsXg^UFlC#~jB4ON^8k=c~xXkS8_&^kUe2X}o$Ddl?2<n`psH;I%HEOeY*2PF@HqN`0Of0B>;r!+t3u?Aih{0=)8nVmgD#|8zyA6;$%@tisH$cFr0m}2W(kz$v8p6q2Gv0gc+qY68md1lEQm8)%mkcI4aB&z?o9Ii^*BL_s2(v75qM7ziK?s&754XAnIZo_mtNl2$I#K$lx`Vam)smM4@gW@lp@dtQwp2pW)y<PXS5?9QUd8BwSZAYzK0r7Dz5sf}l!zjTX8&prfZ6t92~pm6`h+?LCc+!3k#w+gagze(HOO$>CQmkiqPF0VfaT0r#x~ru21N7@QY3p-<(!*6HdmjaXbh(U%TO&6J^jsq@C%<l^o~um(D7VhPT}R=pLBK9&a=vk_Yrm;{2*8fW=$-TVOIChV*X^g#p5DPJ(ss3>pF`d)dm-M>siq)_FU1oQEgzP$3rgaok2Aqw^blXJc?6{XHdTJ;I(=C%j$K%r8bvS{a1<hTtBg(kv!&pP|2iTg$!x-mFUU|f*L-*RDHH%=6NAc_J~&0y5>T(EYs_W73i7ZdeaFHF`sN~FD3a^p}3NUnZ7<gy(*-`Y^#vm94Ub#!Ix${OG2?o3i+23=q113Y*@k;ei(FJpu^+(DE{jp#=*Dq;6>S?WwMVRQxlaYxyZPW>bJbElK-@ITr04Tgo>ar+yCGH(f!w*^lEq(`YE?OT)klJZ^DibOMEK2`>*98S<eQ2d#6?}xQVxKLUyAtxHYBQvUGKRD`?uw3=_w^J<>UKZN+j!1!Vil>tfGq-kOrf^`w)W+>e&);KUpEYLY>;mJ(N0S%L~q3t8XP$R@rL1Dwkx0b`Lt*0}EJuvS$rw23}&Z%7Fk({?Z=C}M~fbS~vMcvGSd*_a{&i*5>W2pZya9jxvsv<!l>ifi*mG)eH0PvH$|RN-F<Ryiz%qR}p|vmN=b3M9(?RnFF(mxll@An?<Exbv~B&S1QFTOqrH59-ly;hM<DnGoIVHx1YQCnjfs996G^OKuqQpt=TQ#bJJReB>&#>7Fj_N#Gcp{VGHmo5LxgaA6I>%0dztv|Q8~qQ9ZjDogmZ5Suwu=BBI=M2-c7S&HgBZUZkRf$3qPFGk#8C5~V+t_Z3avOR?*`Y>j+y3%cqn%zq8Osx`A*Br&K1rp>_+@kQ@#Zbw?i@?5C-91AMKJ);E2>*ss#C;nqI?6ZZ0%JcB+DFuq0YyY4SmAV49q%Dh%p|cUJOMc(BGrH*4mB`zRS6F({4~rBks|xY`1;`{;&VV|whlfV;dy?!V~)IuE4Zg_Bk@ow7O$Ny$(y83N~d2}S6-i%XkBolXG%BkiOj0T1b1~3biSd<*8x;DZb*hC|KJuEq{|QcI1%Jp!Q9ghi;t5^@g3M?1^dDu9KEvy_)*5{797J@uq1>%=yik>$e6z~zlu&#rwpJyyrLg*SU~hE8DLRoDRjIMHgb5Nlq>rSc$(JFqIjTN=o*4CHknA6T60rhb8UKUX%m-wx9BJzBZv*gnA2MA?<NH;GXGh&)6qFUjOj42sE7D!D{!C1as!#+EGm^x-)!Iw&nTUFStFMn+I{${5I>r(!5>)POH$UJ1Ll<39ajwkYLO8Ldrc;;@)?A7C&7Q?*Sw28hTd1^2oCnI!{oWiH5rA9NwlFjSH*y~7}r%^8B*N=eB2p{9yv?(+u@c+ma1K{h;yNIB*4Kk3jesBZ!kcdWdw)ES{=d)s^F87MDxm&&$DYW`{(@j#vQ@s-OJe&IS2R6d8kU$?2}DxP!I!<7gJo!{ujJ?5U9@H1ADOX>A_d4K>KH1W}^bR=Q?}<VeN?<&tTuCq5vkE7!E}~1&8Yvnd8f-Ka>x#2}X@o?F$=>vQa-s77=IPAqzNHm<j}%XF!MX(l>wS03X3Gm=j(RiC)qD$@15c1S$p;L<6L`JuUd&hxUa0VrY(R{^IMmIO9^DgX{MzN3VUO5b*QSA9*(bhL(qb`<dqfc-~jkOWYYElAf-{x7iDDo1>7;<1PEF-&hh!pOi)OfPd5dMh-wB-|BVfU<7&sgQnb@kP%-PN2Wl_1f?Kb262bv+x<182O+c7+xru}jiy9iq!Uuh5iMh&Nttfrwq>KM%cp7QU|ODNMA$L8@Q711yV#E9ZR0(RcQkY7YG=K3tyzcw48g~P<Y|NOjGhgh)0L!jBeY@GiZm6|DCi50ULx(OhgmtB(?W9zL>CEMjEh4)VhCZbSdmFx!r2jcU8Y<E8RU5qVid890^G1{!hAgjGG}(RR%YL1v&k9;w6J?CMJ8gPS7s9aFjW_Nk%y&P{Mz59#CWXQaZJZjs-~~n{De}h;oj03Kr;odu#7r+;wL~43E+9LsX95aE#}r`SZkihlLRiJ)}5YCxl)2oQv5dQZ^3*0$Mgk$MkA#*Eg<S7+(SAH+PA014*|ibruQV?Zi0-cft~3g1>pSll!7P!MirQXlM>Sh&|WYJcFa`e<cuHm6=x7qSZ%&2Q|M%-X(1l8%p2Kj>8N)#8OusvJP3P=nwijrAgj4-K42Irci7%p9tkPZN;Pq$1RvMjbJW?kMXOA%E7L{F!B1gazKv?iB;aJ`J)h@$x`x~SPjf}u*xaat783U~=_Et_V~Zwi(IhAE=YwTsn`n<iqv09zc_?3$RFmJzNp71V)h!M78)oa7MQ^s}nI~gS?+Q}P3rJD(g8vMbB_J~o7avt9Y?5+XPI>jg3;J<vR1aeigglOydKW<K<^nL8XZ}xu+Bz$nD6>m)$eY7<Ry$wbh#q*#JyF<DB>w-*5IN)T%^c+10F##;vx&NPtL27^QQyl0LhXB)Nr6mJpoS@HHtv!nHV*&f#9}ElnpGCCn}q?l1GVPLlhyLBQ!|)ybfC%f)SWUmvy58s5Heaf;{t-A4}EZ_JG75))g>`-i1bL!S0_LwYv{n9CR7zxzG9z*(~)-vnj?MHI&gUP$eW{X#dW`oFK+E6!jFKbzG_}~Jwrt!GFxqt&y*HgIm?#z8)6<Q#2+`ov{HR!L3ekwHEHinGB!I1Iv2=KQR{Zl{w3(0v?CW?Mw0KCek(YEziV*5_J`AMVH8B~d&W^8Bw#LXO-4_(*fFj~DW9C^sIQ{{-{zng;Q*u314{zq6u#sNAdx5OD$uy0=?lqAkd2*b=FbG%x)DwbiGbkUrF?n=8luBi|D42kZ|f++n^P7J$pVw=y~+%j+YH-<wQQu2^BlXvE<^+v`|w5vri_2+HN4j<zict%tup1bQ02S&N_}o16Fg5E>a=ZQNo7U^<(OSE^P0#pB8qeHn?;JI1W3)a@+slpC;76`vLEn#4;7CE`rKkmJbqZ{r+&9+DR5O=u8NzK!7>i1rOlkE9beHi!%-FE%tcOu6d{h~)0|9rMEZOiQD+viX40t+R{I}IF9l=}oq7^87O`Es<UuQR44DB({|R&7b?Q*f&N9D!SivSIP94k+Y&cba)9Iu0u<Hv*DI99?M#tIK(!U@!)yw?}yGg1YxpI!h5Qz81T3*W@<%7Oub=X{yTwtf>d|=Bc=KAKSd?1;0BSA@%geiK=p`39Di71~1w~g$jf+`eFGV+xCotaM!Vt6S5d*G(u^SuP))!32dpiG$BI22l$YgiHq`-Hu_+9bkdHx4wnEd>9LEM*L+H48T%QTjldpb>UyGCw=PaRr{oAYb2wO;CiKbW(d-(%$>=kp^0Ll@b!{W~z19KeqrYlB))xKfRKI0_&N(2R2kq?w`H`)xfB2NX;byf(#tU`N+K1PiQfDU<`La1qZ`im|HmSv?T*eqXe{AgCF(@S*eY;)XL)Wfr-^uwVg*l`4X(8OfJVBNXG#Kqj@^3&=jRDcka9I@70hrHBo?tHBS-z1yk|5o%pH~)qKHf8PM?(s7Cm_TPn{yV1N5o+Q^j`90(J}hlT;XMF><l-xO;IMcEWeB7zFSO@5ScAuRXYGR1}XMBS(Qrx?}w)U9`EBUOF$VjIt=@q%dEI%Lr$x+Y2>9nCr#5dx827hVFoG!a1!T~ytkt+%cNiFK0uLRutL(9Lu7%l5AZ-kRho)Oa=PiNY)S(QH8PcTYs<-VsiTWAI0>YBNWccTgv4ZWZHNvdj~0aT)Yvu7Y@|wV_O@OQ+pB3g54FlhUOG3Qv$9SUrdbr2ZGCXAJ2lJ`3IN1!$1;jQK<Rf0&A1f~SKN#G>VgcCQ&Q$?mWf3k;=gWv3*~E^Sw!Yof<c6bIOdvOERcc-ZLganWYo8OcYJNG(~Ua<3@7j$+D}mDan**B*HdK9c8gFs`+ssp6}FbZAyH3@CUNla4^4Jx`|614?1ucx7w%;mCQxu4Bn|vk1ks|6*cI9Ll}&az@xdftb8}^6AxGt|a<rV4Tf!@}lVh*V`CO0Vzi-&l?CV84zDw0YIa)q0O$|J__Yw8-m|XVu6gtJr^@l%|EAEF+ZAL3l4o`Q3kypDckxe1e?c@e`a}ffO$L5%8nW$2HhI&b)<u``tpXFVJ_a%9B{ACq-;tUctrKvNyDrLbsNftr^FL8s@albDjGp+1ID@J+tIp`mKQmNTm`~59q4kmZNOK^yopnILpG0!9*x-k8*HD{+q!gg<?@qp@ESP81e~<+9Iv5PkE%@rfJF<(!w1BfjF`!~y8YE4CWrf?$p)OR7**F!3|BiQs@$(_wzOnZyP(RUiMyxx!)pXsgy1<#8#NYIs8==%fn$83ZavD>1fdFnG&bJ+1dif<iKFM;8hjgd<O?-q;$GjpF#w7~cH^tU`o`f#Ri1UL<0fpV_ZnSu7S$X6i0uMUGo;JF>X@1#)tGt=?;!R<I|#ka8Fc-Y=CNiQejyM`$cU8qTiJAC_4%0YrZ5=>)(98+TM#ak#T?M`HVq?Cq}eN14LJ5@n)W8T{ZFAUkX_6+_LJMJVN|9D877;CszHoZfq<>3^_1K1I2gxJV7x@Fx>Q<&Kwo8rVE>#7<;uFVyzUS|X3`hvzf)12_SNXvhEBd3*_ruV)TFHdxroSZp9?TqxD(g)%)b!6F9_|FfEI1Oa}(+WGMnNI5l8@bGz~Ei{e3>r<$rbc`mdk^6svP|!vRfpC0;%cnL5M(Vdl2Noy!TCzUA{H`l)6WCHn%)r67_={i_HbiUV77L+mP`Tlfwx$z5}__OhsrF>^ddNAd*TKvJrqForuKb~&^8iLI+nq9}NX@6v1n5w9<M#+#MN%cVxvTUVUzYKfeQ4E<5@FZJt6#z=TPqn5gB?US?Mg{PNpb~MfiB^fFOYZm&tj<;4cMVdm@dt6QV5@zU2c(P3%mzMx)ScSQ#s_M8<6MH9+S^Io1iL6oUw7;m*Ga=#5(u4x5>p0uNiYc!I2*FsZjqH&@ug=eqY<fXTT7lt*6^}cZuGQ5uR<!TN^h_z}Z4w(Pa32jY7?wpex58HmJE7WDLr=^27SWjyX$q>ztzccbvh&RiZz9W%b7#fzZv?PHM;?AuVST(<X!6dk0%9QxJDb-Zf3nD3t(mXqPJ|xhqYKAx<?K~Y%GZ&Oi*hSJB$y-20U6#}?u2In8Dh(efW@|o+!*rZ+5BglbUgW;UQv9<D-xz@XX%WzCVts+S-;n0g#oy`S%vg)UFL*N-nsh&YFIeuy1h&mj^c2{Yo*%v5g;p^bF4^u?6r)a(_rn!W(!3=xx$|+#8g&kS(E{7>96}~IO1x9YKxQZ+GtdPDhGl&im%IRCRPUk5<Z2>Yh}4EbsMu{SC9LTKy3tUTQRQ(i!trIW9HlpCk=Wv$(|<M=B%<wqLb)eYd!~JpozpsZUs<<h6ai%t-gA$)qK*=2CO``52R+P=^jyjB(o)Nk=A<FXi6F)P8y+i4q(s*N?0w3yH$}?{XF!p{2Vv2o1M%`j0oA=qWStO(80`mMfGj_e(M_qgoDz2!H{ot1No{N8_`Lyi`|-{?Tv9VOsCjqn(Y14@7l#ZmH*}bh_D^Ue@8%H>MKBeWkw(N+3kU;gSnda1NG?*6M4cBTacdTU(s;{H5QRz6o;S2i*nV`4rJe}gmgyNlDOQ?(-$ArO98Z>S?+(%XENhNc2|=V{LT22uCw+^dXwr79!lGQ#-g`~HwSm4&WGg`JNODC(c_bcy=Oc+;`&k{_;7yBnE`ks*4`3~H3jRwZHX16dqr{dsTESRwj^_c>ozlBLEsGlrLXxKT{=;Jl8Ojj9;YZC@>0ZnAtt3#lo%cfrRRkQ(e#*!JALbrWSuH6Sa60+#R;cWp{ha$c`g{QR9ucA1KZN_oU3%I1}GF!l?P<ERe3R2BHQEwA-g8X79AoB2)t|PbP6msrstm|^9f9ZBs0_oe3$^LhlCFpfGa8F$Qs~t3}_dIUF}^F5s5;iAOo2S_W<tz@BlO21afmaOw}QRZ*dm}ETGvB<H~1$W8Hxh8e`Q9iuPe)B$AOdv=0DQ#Njj2nN!;a7Q<%3gUJRA2t`D&Rq!BU4<h67MOIXbfvN|Jo==zwe%O7;q75=33=-Wqj3E>>V6|G^dxv_BZjq@zQ;1#oSeh_LBdPcx1Hk|UjQM>Q+{x4oUSISd%A^*Nx|xLVQN0FBjHo2%P%l3brU3*HC@z8r9_%IolO2!ZJA_wBMKeQRxHyJ~ZC&J%PDCLdID!UsEi~BsBa{h882-03LSMX@a54LtB1Cx)skI))WWvIEmC6(CWee0fjaU}UsUtm*3hY!bBz43%77>on4U>suAXMll%q;<M3Y?LD@g#_**KhG9<vd8|Y7+5~bJW_!SQ96leil1o>JHh^h|0$U08|RMU-XENKN?F%X{d|Y0R{Mx*U4U078OHc?L}?~6fr#ucOhF=%2>7b-d>D>gF<2yn;3yf5IHQAICOsKBB{P?shF6DTw1?&nkJ>Cr-tW1f?H6-zQ7Iy4=d=1STzsM#OQAew!7<2{I@<MahN{wgkTVZgBR@Y_}~b8vRW$3rI#>_4rK;MShIZ7p)`2)I2~P@Ff=bLUgH@Q0IA0iR!bD&5q+Qu8%ARV!oWqiV_|0A&qZMxjX+YX6MKm6j<_6&zhe8AkchFk1w(|hJa-B6_llArn5Qz11-~LP?dT!0#t$77*$n%zhKj87#K^BT1H%){DxvH_-xe2I!Q#0e76t%NMzJN*7;ZWE3c>Cw6NaF*`pmr9rIzrBAnCkuhmjk|w4T6e91g(5O;9IPKCuNW5ytpJ#H<PBcb-L9XujOy&(wqRF!?Xr2h>y?nIJ8qitG)XBR;+p=nyGXFi#jY7HMG^odq9K$Mf?YPg-%%rX_5SIX$cqLk<8=Ycb|>bY^PUnotPIchF}7dEi|~=vkT%4HU4z0gMQTkxRqhS-hID?$|-~TCffDWt({V&-k9tAs-Ww09<_}b_w7Uo=hZeP~p9m8r0sFxWgw%7jmPXQ$C=S!;l&5>SOf6P_=RBeO8h##$cQ%FMJ{*Ng+xgN`!7Lp0u6mA66ZCV#<7q7uhONab_dI9VG!NpWTiVR!#q<ARo&(Ma15Uf;~?f(qo7Lby14$K8=~~jENop7i5V-7E+n0sIo@HiomdYmNR=2P$D=X5kZ-_;Aj`VN)@xVpNov2r{1`ZhZtVlArZYG7?YqxUx&F=$~=LpLs*?rE?qoAbIK~>hfApQHk-w)1B28FAXpeE21C<SQ#277dXw;R0_q?l$RZrbzzkx<5NVVVDG?EoAZey~XNur2Rj~IuV3`A#uk1oF%AR3gFJbe$I*6U4KEUq{%guieW!<N1I*1P}JXmSDdjCfpysFnR>iHqex=23GjOK{RBjd=3lNLP_I91(f+71>kz`70*TzEwZ(}?LS@7ujo;b;`{q?t8WAvDOxiohbPWhMKUAnFZAU@}BjLpOJ6V-@%OzQe6}R8^l!(wM^9m3|k!kUw(3#-u`h9S<u^a1ZJZ$bE~(ghKAmi{@{-H&=tzdhC0XaxNT{%a`XkaKol<AuV+Mxu6Wa5Ya=mL{rsERt8Q45Kld}^LeZU_Mo*f@=@?;Sfz4Cme^m_D@2*nA3v*#J5u+ztDWrdaJAI@y6CTK!P_ol;jVc8s|5XAlI~Wx5pk&h^^wmInX)-%ljA43Mr6+iw52z7Q0F0#U-|8be@Pxa>8>VmM@HpT#0?>b(cfdy=}VMSk{eDV`dihbiQ4OGj4-VluXj~<9P}zkbX3IXe#{yoO+ssNArhrHvG~)7h$@dlUkbYVF+%~ABF4mdd#Hl(yl<GO%9ALUESK=FOO~8mo;6RHgwm)Ym?c(vs5U{`Ku?=R$!`<fxTN_+Csit?j7T^|_bz<*C*!RWC^0Xx9`(CuV7iwQNCfT6RVr;o`geDtSW5QY7w9<^?}0s2gog@>ZY_`BH942J746w)Il>?#B+52=j!rkE7Yfpob%0@XwnV9u%20|n43*g2q)b8+ME(I%jb5^KnnqN?qECcGiQnL7F*tD4C$LrNxmj*#{4Q$GuNfEXg$tv1isJn{W~?TG-X+io#syUSvW-572C?P`_^1#AKqKMDNIw)#vMp|=>xI>Ml#qYW18=^F%hpNOP(+_j&}3qX7e&`PkrMPV3f{P#qVnaZ5~@2ZJ5*}Y3|ueeba;di-tObb33q0?dptp-d`&N(lSj)5H(IW8KmGg41?w4<#}{?*8BjlgC2hajOcJU6?~pfu5%m9zMBDpP@hTSicbL37l1V`#yNL#@TgOz5crzuO^O1>)Vygrcti(a-ntZhJf6SKNM^MogXS)Ru9b?Hw;1#q|7Sgv6)B2+%;p?q0>VSiC_Nm%?9Kcf0tVSi4oabrZOUj?<={tnVzxbG;N~HCSZiJjl$N!h-Yd>f`JESC2gNz2i@J$edPzlYN6C6*bXG4v*5@>guA6P2@B^jKi+ETCyb4CZS%ojyL{$T)zx=LWLrE2a%aYlBuyB{sm|KDR0p#leJD=|nW=rPxzFP}LQU&lqApeh3Pbb@?Fmeld(M8T|5vS*cNF&l(@YJq&edKw<1jCc>5+@naP5<022&6bT%H9Ed4VOBcZmb%y!{j0}2n+_wHC+O&}*Cm#fH!KsR9coQg;0Lgq;!5DcUy2D11oztEjA<NN9$PFyNg@7_fq>7PXX|8Vo96YIwnP|HWNh}JZ!WM4jML73!4SMXy<nsTNyaW@kpx(SlXyd2hRZ5JC@Lu06%6&OHY^dRQ5L+JS9%T82+F2OouQYD9!B?~>`0rv;eC7q9V3jItcp`uAC_|uqWfzmeq68$jGW0|yl=Nj{mR>j?}(9W1`}{I`Eww2W>rTZvrnb-@u^BoyF^3^PH$oS-17brtPH|iV)tnMo&XF|WdDRM9=Jz&@B9D(QKXg7?DOTg6~w<GQ-xNJf@i_UVvp5=tfWMSE#!M0002kLxdB&D=zNgp$3Wiz$>0H8Hy@P@zGVUF?I*jJ3a)h*>4<FV1p@#J<{Qw@rG$ho5q^RCO2&KedKm!2Kvoo+PoR7G0V(Ft7E>O2(9sG35I%oqwVNj|S5?H6-WPJdRC023bLt(ToBux#kF}Ccd@&<<r2>#yH)Kjln$YA7uU2x4OfdlT@N)*GPvs}!)bfk?QCG4_LH#1q$nqtQSenM7YkDBN*O}?tkyZ~tf1vwnC$_d7?#E$G3wz|=pzB5JIyTbx;uw#yz&P1g-QCFss`F_t?zst*eI+}+A;9N+QyARI=A3#L7I2oF>~Dt86HjRYNTf|{B>DWqV*=hkB@G4<kRpvADcFX;D2XA!`eKsFQ+p7ct*A145rBTwzT+4gZkX|sm?fq#^O7oW>fc9%6iDbSq4w|rHkX)BLFU&QA<Kj0@p~wjoov$2Iu_<B4rEGU1A%bIA#_U|7xNLWh+mva5MT&9LiDgtE`>pq=_2q-;|Hf;IG7I(C+ePsHzT_hj#8)FF*pNgar$h5U+$fK>+tFvPacg>)|O;(a0Y2zA}8kJR4Kqp>Sf<%`^6d?i}Ejq9qI#YizdsP52$w#zD8VoV-&;yhzpWtv;6kII%7Y9qHJb+FGq!jfJ(q?d|Fwv11f|@)~$Y7<p92d$T1M^Zc>S6>ze!$n0I%WOgQ2|cf|D!h*$A=@6BlqbdUHNZ?tWq<T3b0f7xWTr}g-XE*W(Mf~n42hUBd7<h3jI--r}}7pB_<M(B}HbnUQITbXX$FQ%$&p(x7xQ@X1^g8|+{WZe>;&5s)b8FQc<k_Af?3qcCpq&Pw}R1i<#y*C&dcBvpQDBm$`<|Xp^{H|$Ar<n1*G**bICdDWjqgSg`xGT~{q@>@Y-<%u@V8noW=j=TndPLswjBHUR0-WmaxZ$xUR`Qou2>Dl*Hii&*0pe`}u)6?Y>!+}noWY&iAYz@ynH-9pEQ7-aiEzA6W`v!<RZ|aTLe8is=1apb8l#Lt`j`p6EyG!K4<WuVhkDJ#FzsYQF8{A5$x%IVuyjTZca<|>a3$Kk>38lUdpSox;0sXSAJ<Xi+!PiQt~7=5PjvYz-fBbAgj0H#iOd(ZBbww-$)rNDG6RgBkevchKBMney)t5k8u&m<a_9(~qzQn=)R`Jn6MeLxc3o{58A65IZ;yd8LosNHW~*J;3EX!)yy2g=K*`n*827+1!%)>0liD48X~(6@C^mPFrT#ZG1+c~TyPahcd0FM7WR4h+XAz1uVSSB_sIM1a+Pw|O6t^Bq3w*x&@c>tHFqUt{AQ@x*7U-kW^B;0X+S35TC41rM1n7W1FO`$-Rz{AA5j!UD7J0-uC_R<Rcf3w3gy7-hPWA)ov=lhijbLNs)HO(@zP5^A*3a+T#TR(OGssEwiNa}-d!ks*9Nw$oh!6Ip?6+;>t4MRpA;tV3v;b!(&CH{Q0JuY$OZ-@;V(#_vi|vDB^5Ck719X>~uO_|uk13KbS?o`&ZI0(0x8wj)u0$B$#lLbzs5Eo0B5Am05{Z~dL_@Ac1TrMazUmJ@gdz?jR^q2Gd1(loVj~l6Ur|;K7vTk+)Lj|T_FGh0i7GIC3DsSs#PtdIkj&!RpA+m>&bevo)tWjs7=nRY32b5_h>Ke}__IY&;rr9sif#=Ci1|Dg*9QYOuptT<66yAHe4maxmcb0WI%!zG?Z(SbOFV(j7cfQY(2+zY=?nJT?gm+VQ<!t;w&j=nZEvxT%g+S^p2Rrm!eV1}DzXB>N6&?7#>f|;*#a$or;ZF$amGtOen>-mf!qMmF^Oh8xh|i0Tdn6FO`ZUb^`~p<={D{kDO1S@`1(}Rn3-h)U7&47t=Cp8GAI~GO*qz-BF7(jKszC}bf<e|x}u?B2@)0cnT&dKvTu1rao}SYIM~hz!z4^(Nae_k*aVlW8E_f~b8r#5_3@feu6`-;=DdtwH$k{6yIO1o5nOe^6Ov_1ch794pF+Q=qW&oWfj63@G+QGH4gh(-B*Z0?mlnllH|0TpI4n=qr$l<ZmI!Q{rfW+dWkxaZStSaPT!ac}`ceGPwH(puULdodC9A6-m0LO3fl$gd0P9II8ER60_?x}MT5;|^nyJg(NI2am#vQeERlBvZ?x{y&w~Pdpt9BB7v2&HhZat&8&tLdrY1L4uRSLbSP?*T*3>!#JuTu8MzA`=8EFuSmVN~KeNB%Ev#i7>~luIrF7)PYsgNoJXfgv$cgD1jEt_QiD3+0BF^Xq>2M*;l9rs!6RbX0=IneiX&k=(LylDkW?KeoW6+R7rCeZbo$<2<X6Mo6UeZihXtPYks!$@|}JTh2_K|0(h+;%*&L3Ktei;w)Rihjv#*RvuUYSq7*TE_&Hd(QB~y|4}tn`TRVUme}nX$9_7T<#TdB5&b@#FcwG!$+kW^mJXD)Xo_3VhquP$Vlw;Z0tx7AJr?6ylVk%R%lhfpCW;17g^Z$dQ}%zaZlvoG)*Rljgl>mXtkJxEbM@ZrVDT-kGANj|aw=#Tso0G21R}^13gJuLE|9h9iGT>wqVR80Xi@CKE=J<cNVK2U(-lojdq#h;?p$cJ<&Z0wuaZ`@`W{B1V9jizZXPkLNspVMm6X;IL~H}?pK1FPI@(kru$N4=S^&D30r|%h-F50*#)B%u{t6zO#uFs;ZL=22N0OAk^JR^fh|6@~O>(-ntybI=V48@c>5@nw5fK3Qfi4)?ca)S;k^et4(Qq1jm}ER9T2-FiG{GtjjbV4<upkz#r87Z_Gme~Cx`BHDw4Kj!1Aa}Im)QBNg4_$xs_fba{cFae7z(td)TRbjk?`rO-jO~x#md|;)FX%06VCWPbOB2w;UG6TZBGy>%t8v-9U>id{>iWW&o<CrJ=}KU+4G$;yplVD_FYOrTSb3AjL*`&!+E4vw5SZT7cKc4&?ZTKRsM{bufL?7R(q>BGHlMQY~8Xl&5)o_3mhY=KsIYF?A_pJxM6|o3L;iq7KSs^o@HHeOU$>cKVG;T`a;SPHW~_rB@iKQ<=aact|6KnCt6mo6d(tUD~64KesZ^1hP#U7Uc;o}%Bu}G=_wxwrlg9sHZ-@%in!2((ke1)9W*Sl&dh5wCEux1Rm7~uOt@?;TkHpo>;XbFzS{Ux0g3nTs3PZZ&=zSi3B|Dak!!lJ<VG#rnLTBXMcp=Rw%$Zp=a-FshPacRl@bOzEHeQ*bJ>LWe*$ri+F+X;B3LCDqi6y6i9z;Q%TY?uz0&NDA%J>JWfT5u?xkIzuus5(thnW-Uk0?p04kvL6CW^DvK&Z7tKKzh9`F6Q5zHWEN-0TMBCnNWP6|vE7#{%{0T}`NjAjn9!_r#C)SPn<CnxHL^=<Bq*z+h^ZJSGIt`YN)m&8I1omI<=*X7RLx<a22D@ur@WGN!qa7COd5}GOEsugW)YQ`=9MdfcqrKN3+R>7fvQ!*KH$z%j7h32A#(fg@hSwxjq7he#fZGXu+YK2BN8Jd`on%9C%${<m)NM!bVKfRbEC$w}#NW6$A?<of9P|MR+iYbZY+%BRaxk3~j#bnv0N<4jW7M%&rFk%+KnV;`fRz~PFVwNIkg#0X*(;rv1Cuqp!YKuBwm}Ya{EtC^Jw1%56pIG`|R!h>BsiaD@Vo$Toi>Il1FCnq>Iq2|~`3063h!~tIg*r8y#iZSf<#Z8~I~$VP;!Y7Q9Zy}0@FVfrj3J{qqpIu;zp!Q|;l;s6k=E0F@)h!F&vD)3nE0Re!p0pmnvClhe@-?sREg8dB#T#`V9S<Q`Bcp5Oo*ts=|5HNh%3b|J}2GSWvW+AZ9gRwImqZGd&?P-pO)Iz3NI9vdBu@d%Y(wuusl8^M6R2=unyOUq_wJ%8TaCdp^BHYh%V)2w^G_?R{dctIfhY<n&~XF^28uf99NTwgIKG~=_iqy85gY_e<Soaq7WP8HJ^mYnayOp)1~;TPWq0t`o~AIp-GOu;qfeliTGu6Nf6D@^XdrAVv=W{mdH$%#0Z`HXo^;qwvyDvzQ&tTOj3!Pm*ff2iZn8ssPP$L6uI&mZ=y%mB`!_%ULDPgD*T!#ZSs-iCR3HaCM;fAZ1$XnJ>$<EmFo-XQF0tB9U1?X2F}0d<(erfjXhNy(|8q^F=mR!YSdnz5>B{kVGJAU2w4{s3DveKGYrxyQ%z)Fi`S%`=5n)qzGR42G$G?>s*b_^b-#u!sea;OqR{lB9SQbSiI+`9Qrr^dj;PFf`4aU)LldqHuM!av#+39=v~(oW7mF^B%cd!Ia*~P0rfEcPOJ5hH8TTwnaI!G4rAe!_ajkTEh3NHEe6f~go>p=d{qs_AX7g&aMJiKFeaL0P!nG(YIgZWHL<^Qm4epehliZi}57ko?@hQzx%vrpDk%g!tO)4Ui2vOHjMTXUK5>(aA-OWcj7pc!ii1&#yCDoioa;ND82Vv!~02WZd-~a*!8Z2-CL4gASI2Zv69t@zs0ZBms5uySEVnIR5To{1-KtW_7gHY&<zy*o!U@3()W?=+OI9SkaVFQo^0uG01Xdr;X#DNL}Oei3P2>>j7FkyfRAVC2O3Csf~e6WE414JzVP+IuFgB>aoEPT*Xj8qTqffkPk1r8l_kU$3=ba25AJ4{d*APxZF0suld1Q4bH5HQfWN#ei*0T?J=^@Cx?o)5J~<iNoJ07|&Pf(j^@paBF}7o04p3QmD1s01a11`}%Guo1*yI1C6R&_I4HfB?b;h6oZkoUKl|A$QbNRD@Fd7uLm;qH9J5O=T2RVSGkaS54M#G1a?*!qRKbKyOsE-;!lT2^VYPTH7+M97$Z#zaPo&Dy7pzp2?_QBJ;5DA_kXgHnZ^13^IS#8ANX+v5Kf23**61L(lm2r20#cX~hwrj#l`kxw8`rk~q`HOs1PKec#83iZ;7iMdD1yM3tDO<B7yeQ&~(tN>FN8|3rv~sMHM(>*o>l0Fy)k3={^50YOO^W`dG2We+5whm#$bhzkb>@sJcO#t{`mF%by?paBs800;m%Hp2(ynstlCemLnXSa%7`5i22%6XW!;CLz!)|H8=(A_KONcdMvTWYaK6H5L`<M0sVAaM|9PA9xy?Ky$^Xj@`Qh^)Hk;^=@jH|Gl14w^O7~kMwiO9J>1o_)56?Qdct|f_uHbwEzD*C&1BPCigCiDx1GW-5Cqb+ht64>b#x8o_ABCyjJjGL=kpeJUT>Yn$j2KXN<yPuMYt105Cn?W?BP7U(`CK)~}kyr6)|-N3X$(?(><zWG}Cj(ArEZnwgG!QvchjHEjWuahq^830D=OvV3<MEO|5Sz+30khH`GneslUeSOTy4H29kzhMzsx!g2SUpW6>rdP9&Ux9d2z-5!ja^l6F^wz5tFCrSWR^#nvU_(3+r(CC?2t{Ko{$*%vV-Od=~7BhlBzlbp-$=tE>Y)I(%yQv`_IyhVa)E*oW#83;G7jZhXVMrg<_?6LBI5OT=&ccJ}4Az*V`%ixJ;|1>P_5x9Hu42VGr~qh8aK!b=9GXL_ezYEYv}+wNj<|<Ll;VnVPGD@I$rom@nZ$jrpe6Ch{4;Q%b_+Bg^skwWkG~IKDnUkbn-`gYIPbJain91&U;yjLq*6mpEN6&K0nNgr(SnCM3_{_&xMQA`thyIT%&=3|*%jT0w54I5_0dn~X4WJ@7T6aeCES(R39?O7B}o-*VK$(dbLPzTp@6E_EBim7RK=s2_j=E}IafFYM_5lD^4chnD`@6i-QK9#89BmjqJYG1Gu)|OmH{QP@{1uYXNV3%K67HXW8Y0@P7}@{UdDfCd)JMs%2aJwS2Nn+z{cioH3kR)qEbwxWgDO39CcwG|0S%phg|cqCbd)AOO(yZz~Hc{v6YU09smrlKM<(jk!)@TxO%KM0+j)kZNnFJmTXFW9uPOXnTV)tofped*u|{y<-X9yZ%b+faLJ|V*fIM^GP|f4_O%rV-RU{<MOH#qh`$5WT-C+}9}+bl?&jATP~^rI;Nr^Lw9=7X6v6NVD5musY^yej0z>cYqD=|HVq*XAv;x8@#F{B=boAO~3BS83h&~&QH2A~HRrJPMIdGcoB*#d(a)l*^(`Vo~mNS}h!^+v}ZalioLJ}1LHkm60%67AD-GYLPX4lKMWrk{l|Il&HQSA0zHeN}3CuQp-B~_0%JB##Io~;~CW}`#D2|Hlhz3}j<a_EdsOstuQ4KwLSl2YNGf$f}Fp{r2xs`fP|-@0O#vXGlaa#n-<J%vhkPnNBpreowPISJ?!3#&NrR;B<Mkc~aR&H;(7Px$5BPTbKFDW*hbh#cI!wQ5wI4A^!AjzzR`d5uHS<b8)!oz)izx(hU&VeJHXb*_2?J4F$;BcPYEycc{rd+4iVXUV|IdoWL&@KhJiRW$YY5`n%%!EzF=TG*hLr#F&@Lw~p&gezL}2O9b^iNcf4VAr%NO554-H=wVvE`d#>o|JHb@CMp6$9jF3YCLY3LcDv*T<~prwSYrk8?fl;wphF8j8YSZ2@7&xBAAEQXskOqF&7(-5>GS&4$H5fE3tMz<LAa(aMX|mK*+b?wqA&T*oXy3Y6leaH}Ep0DblzdT)BYd{dk;VcuGMg0+X}K@HGQ}B}t8FN#Zp|2Bo-NaC99wNst#Tz~O05J%Dd>n}{E;AYFdTUNQMx)dV$V6Srfe)^>MqZ6=SGhd93|!$LDxG#O@%Uu7l%!|kq!W!sGjUfAK~@e=Gn5L2#!l9>a9vjZ10x?Z0C5#hsAhOh1$tBgwnwD~$X|K4#sI!(6Qvc-JjiMWCLH?wugfIZpzCMLQ6zY+fi)EN(V*K_Cc9?Pcu5O`pzncA+ZkYtxwBCSPw>z7Ku#dj3*$tN>2mI;MaEP??S=SJ)BVUD6L@akRLHde5siEhY4w5x$Q5sAO0i!$^RVx*QJo9QK-4zki+Mj&|UO<4d|PVcv|6vL_FmQxnHdP`5{HVKk8Q{;UpOkAM1XB>o7$R$M-LZJMeJ4Eqxf&sgQb+nk@$k(7f2J-fW-{;L=+e>=EXx=@nSZeQ{f+hy!gZCD7cYmb<n~d93$N>OS@dbEU<nU$|5lkvAyqLWrZZnRDGs&Q3@B)oM7_pwj&%=63_;a_*R(~v$DsdB`$xQ_#Ak|byuNs|OL4w-arOx7rf@8$Mh2OR@$hZ3yza=hErdIy|C}~*bx!zY)OkNtZ`V0U%5YD8IbyIV|7$(-&mX*uF1*81i7<>%EA=*cYj_E%Tz1oH!3oj*#!wjX)A#;ecMh79jK!Ee4<4W7pQD)}+C}mXbbf|cW4M(fNApdy8<PJLW&}gX>fYMa#1s-P;u1)dzT(7@7t+=jlf&VuHKWEt5@X;3^n7?Qi0^XU6*C_7{cZ5IBD?FhRV2y~OQ~N(o)M8#<KMASpbzOx;(XE0!ys1fGzj{|XiW0NCi8*K@B`WIZ2boMWYBav{CUr7q3n{Q;4?{wBb_xJaZxKONV64zX$5yqL2bf!-{=@JShyyJbEC<b^`N5qJk_=bDST?tGvnO#1GMm-%_8zK{W)y$)&&>ak)o99>W+6*9n)V<_Gw@{V9yQbwPEQI8seMdn%`JFP)hHew(c!U&RR!|UXBwd^9Yr$S0b-%5@7<zL35T3txjEC>{07Cf_cD=3p+nFv7;cV7h_6t3)9cJOM2C>2wiRUv#3(V*ek3QR%?yEjGF)Moh7LA-y6F}DaOm(h)Sq(f2FmsJF2k-%a#0=ZGE)0<bt`D(Rj|d+Q+CD63cxsZ=JNb~Bt;RDha~k{tRTm;;n8BNhu>u|)JW$YaEvhMK5Zay^!{*3rSHQrNq_0{&m}}u<3myiWf{s(2SURsadNee<5k8&L;d%F$FYuaC3v`yvr#p8en%gqG+lC*eT76x4|TdS>cNNnKPcd<qXv;8i(4V4)j%^|Kh!(YjB;{im|O}8ycN~9U^R5dAbH=}J4=zM=C5n;OS!z(hrHL7(R;4OZxe<_F<A`>Boh`(;reI$dC`!^sn+sw9U}1duBbS?py5Zi1NvEZfo72-RFLmK%mKuMW}_4q{ea)jm<mt3K1nmN4{U_Ue1@OA{x-2;U;t1Jg7(b`m4&!VPgpV=b0k0)G;9)}5uVt0Cb_}3d7;q`CxO;PquCcGtGPMxuLDeoHyiE4M^al`5dL`LgZ+f`jNeWjPB|U8A$wH|@RkRl_F2@g{<Dv24Eb6t+L0H)04ka#kcf!avDlU>Ov(V{!r+08S{y^Z$Rqz4KzK7f<JQmKgSBTa&B`bOXdruyw!Yw{bCATbWr-e=hW={vSTqY+>^;}VYeqh05K-9uQu!5)PJ=^kf_ugA9};DpxcIs3`1}?_;n);X+9mLg)Q7=K(odNXk3Uvw0?d>=8V4!|66|!VLO%SJ!T^oO7badVPz4Q9rp+z;ZOPc2K|T|Bi776;ChK4@n3CvS->%{%f?f$FgI=>I0%Zq)!ZM}^KFQwbs%os2TRh|-@j2Fv*rp8N5@5jpV07c-$gu2IZTx;!h#e8V?lZ5yRbc(9ELJ@H<QOj=cPcTEKa^JV0K<i0F>&VskVP?|4DnaAOipzD+%p!PMyL5n=oEu4M1jUXRAT=5zJTKMVt5O%Ik2BA3}6)L&Husk4Jfp~xC}vnXZSz;Wien+?3nJ?t%0{?HLIPS&{MLlE1clT3}g3KdtUejyh@h<&W6|IHvGl?3KAM(|D|koM$@s+Bdaf`ghHc?ohywvM6Kf*=3k6Rg!@8J=L^|#!u)<R07Vc@T4sXk<pxNPAjA0s)jkaf^%y}`tLa$UYL#ILLqe+}fqF<u`-(&q7o-3nO+*%8q@{w;yS8z;b~L%!yTMyb`JqPv+}_QwlmLX#B$@REWkS);qxaL3xkQvi;q1UdB4ZC$_}_@!A`C^9(^UOrgSGsL2kHZ^j+WfkssbLTHU0kwriUhF{BI4mCW)wdzucc#v&|6aAj3Dj!x^skD3%r>YjrZpIn|H1KaP=2Qpg~@@}iL3!b<W1JviEQ>Rg5GFsk<p%_tnG$MS+^I~&61$_v~KGflf%`8xan%2~r3^d#CrqJuT&Uxfqu^Iww?4HT6lfxy<8dGCdMkL7MXpjCXe+%XU(sZF6q3J79%8+2^Crv_S@Ubz7rTD^QS4~@=Ubeo7ogb<*b)d=PWMz>4D`f}4Ff6~RLCB+O)L30<uCVkC=yu*M&GeVJC-x|<QyeKS~qcp9=Z)8KlcAiP<72V}Q@=Abr03&Xmb$I@M8(fM@t?Q!!lDah3sZj3DgZGeS?&_hD!5dOIoe_`;UZ-jgMTIS~Lj!aOBvnnHo(SHj$7SddK)#TrEUPq`h#AL?qQ6rGf;@wpDxw)<#JP9DALQ;M&pv7~Aoo>tWC`>sNM0JJHtCC??I31aKiZZC_>DUb-wT}IaaEQodyU^)5)Ymp4#>$8MwkUJ*`M$F#jmGisIxLs)&UZ$(>gMQ%P5)ZL9Rzg2H?g`-DZpm7Jn6U&f>EfkRYw|Mt*73r=2&|rK4ZMbP@0Id%y_r(s}iPSQ|7W>gtn7Q1!c#H@ct-jGNzPn!r~XlPr;F5N=yKGzEe(Xe>~P2r%IqqU+4QMW?k~<u)ak4-~T}<5hfmicdx7FQn2cMso%41Z|m+9}<AR<Zhxe4q{$}{Q!HvR-5DOXT+Ey5*0zIrYYbWWMOA!<1I*4VC}JEy&&JosXRb6P%<2WY&nnD^f(x5GgS06?9lOfNEjK_Qc4&v9#=`y`L7^p2v^>h;TA0N?qLvrsje$@m%hL2gO#Z%kv?0#9N>IJ(-n?W%hb$t%36+kMYi>MC%?vSm%qi7lIkb`-G8=?j3GJv0n|J53Du&5M~;J8>&(rXvqHOch%=)voY{rV)0Yuj2|tS9p9ZyB+rx}nxF^K~Y0U4s%C*gyD$4(r9oXC3n-Y<JH++EPSp@VVbFC(QP;Q10sJ6@Ne}IW{2!0QCU9SCQX>OY_wqNH$N5%HIf&S@}MNaqBU4xp{niEEW<S<7nCqwC9{+9ncuWP-Tu-*B>n_2_lBhslpbA+`3U{F*{eFa_xWPR?+HInex8I3O8=0Gf?YV@6A^V<saF(s$)ERxW7@;rY#5K?Wc)kWd*{61{LDx%iISFxt3*9d`b8TZHXmVN~M(CxIsnAGAyNt!~_W*(OpLC}D;lP$vnD6Et`UX26T5zjz+zE^vkX$=fju>nWdk_i$vA^N4gu>GBpLAA%M`b<;?wgf}-L1%xcLB^u{t~Q!+=#MYGcZa)tZ5d4=mxRU%JB>}YdXu_$zP8Y;A!cW4hnT6lmkcOR7Q-LZnwan1C`tC#UW8Agj(tC!b@!Z-l%pCX>pgsj%g*~DR?i{jWFwh25qR&vTgi`nu&K?)s6Uz07h?>^;)j(OpHKKKaPn*soqLh(CM~Ss`X}AFh0Wnmw?vwe)0Ylh31vI6n5`vL2ZyzPw+qy9?uXH9JMDQt4SW8d4HTY7D7im)Xb$8Tn$Gj6`;d-b(r*R8)E$%<Z$6t;jc$A#wjm|Ibowh6$-QtDARIQBA_rLPCuDtq_q|VSzZ^$jz*lak_ewvZ12td_?s><87{#^3&VzIl_t4`R({>*zmDL`t)SE_hq`}k|?Ae1a)F^*!-MevTFQ5Kv)X5Ks{uS~G*@3|NGJli2{?FIduRI&hUX-i-fp)CeA}bSM`<e7oq%*Q_wOVls$jKyk4~ljWhT{?h?k2<w0{(pc%<vLGh8tFbq2MJLgeW7xey*=-C_~v!7k&f#bw;5@v{wND-TY4lfCh^z<OE0{89_q^?NrM&INaS&`fA0I&EgV-O-=h_k+RfrGX`|&!7^2#DbaR3hTD-3C?1y~Z&Xb?sRJdnzzw{-XHo<PP)52V%f0(-Bd{80@QDspxp(_o`x<N5eA*|I`bKGyizFemzC3FTs#d&9wytZoB~l-w-DI^dy^bb8u=2ktOU!&G0MN=b?R7VL26;M&E-nl8Fz+rT9!X78@AY;`vGr)=#J{{CL8HCX>LJe#j*ngj5M`~D*Yx6mm_oL|@G&D2;KxqsFg5-v7IQ0jcbSOWN;Iz;@2?{H>XO>PV*AGfI+;uXR0O={*t%sc1#17<#+0qP3my7X-gR|(ZxjnqiAW`4siJ$u>hCb#y@DpDUyJ#FSPO+R3;YC2+$gkih;0O-9EDwkJLe!vmFmg}svi+IoZmQc1S*{oq)@YJsl2>d@{#W<uwn5h^`}wr5zI8vqghcn(=0hzSZd%|MKrJTduVDd!?9f}8tN<2*vs8E(oc?nbY%Sx!~CsXhnNv4($h?R`=`3lutVog22^80>Q9TXX>A{GAsPl;(J;Re3S#LvDHMcPX_(RLW<;pnoqWSVasS-1nP~{wHh-nW_jM&g`ZQW56JK96v3iFtvhV~9SOZD}DK13-O@^BT+;rjxn2d!6SsWmfk_g;H8}yB(Cu^MPH6B6VhH7XyW*?0bj!#eiBObz9>1-*bOfqF^QgTx&*FF6IfB&Hbp91Cr&H@~x_X7#jbLr0QB>NQmwQJmPYIbg7mNCM9P)=}qFaH|?dw0Cs-Gi}B5Joq_?QHs^b8d1T!2$^6J&%%^CBF$u2MCmn@RzY$r_w0Ay?>0Y4_bO%YFQSIaZIl0Y8jVyYpP{LUW-u%1$_UO?lmrahJJbPeq==RXk^sv={U#FcVS#OExW@A-<>MszNl;SxHe5Wy0(E{VI5J$U_$jPhv8r8)Pcbi1L}Bpj~68MjsV(@?$CK#42;!87MQkX*+rJvs*tK`w>!JPhW?~$c7jhM@x^$uocuI`-tQTzC6fHS{XPD72VXN|DXC+)bPt_F=MWAL@*!in&Z+U(-Sn~hr>6pUdi(E>nWKyIq9P}b9UGy$){lYTyM*rJ|AW!B_2mh=>+ajwNj}#uI^4iWa8DIj4G$DFJUqCdBJmIb@)MfO=_L3q0-ho=wyFFNIzTFTGs99>i0VdLnVdWGs=I#Qu)Bhf(~Hb+f)Ki63I9n4`Ti>|HWjM;kt8FOEyHUpKKPQ~r9)@ehY-f*pyjbfFPnL92IT*a%pcvQzmps}c1L!6(Ia<H4I93N44<<vD|GJk-FEiZ<BV`nRaI5J>4Fg%|Bi8n#zJV377PUq9%(3~ArvgnO=x^V!z5G?O^tmt3e(dBo8%{D{P<uqWS8=JPW(xhj>nq6tX`r^#NDL#x<QeYvOm&{^}u#NHT($uAsI_PM;PCoU9*J_g5q}0O)Z4dxs0w5Ft&s3W{bek7QtX5;?ZaCcJ?5{_*y<>OY;sw07!>%>|;rzBYk<!3Ew08Pz%R<o86DO9+9_EtD<IxS?M%q<q+9jDe~;?ookf+S~kay&$auX*m3tecjzD>0DwUETqT>Bow_$jb{fX1(6Fllsw$SeQi7m~WpOHckusI{^P*beP$+&ePUWgZjI-==&6dJuXo;k`sHm!~W|hf26-q@yL8n!jP*glP6^yw{Y^^h^LRUjUQ$GS|ay-(dNTN0>Ha6C>A=%iiJSgpA&M7M*#I9p6I;$FqZm^Ba25Y3r;b<k>vM98MSr`i!ththegoZ?d0fudc6A1~4%fn)8D?2H>EqP1YMN=(CvN)WzGL=+mRx3%xCYp>S!zwJpX;o`wG8@s2y)ul!oGno*JeAB+Bx-3`t1;1O>G4jY(c#?=V~{#qG4XV$oeU<H+fRsTMl^_!@4>VaW_eK)DuY4>Y!QcD&?Od(gYmlY%+Q`|ke>tTz#%tahiAX&g++Kmwe&n7m<tUJ4JZJr(Brufh&919p-JzrzSfwF&!Y!T_}DXVzo9fjO3AHr{4i!g#F8~+fn;JXC=xU$g^7+z4t)>uU?C0=3n<HVQI^fvn6WYFwP;=U!NHPhpvWbruSveG2GUl|xnT>9!uo6M++0v^7f7`xtS2W5pay^*2Y8r(09J#o00RSy=T;?82it%`(Fqr{>$<MTbv+ZJK_5(o+tkHWs!<crbMe5ySXI@x)}>t<WtBor3LOM2#yV)c1~oWLJP-gxgT+!i!PGqFi15(h8z3f%`Mo_L<N)Y|p)4ARLY?CseyNl^B#sCW&@cgI9^86n&~^*aUG7-SotT;Sb=U2EgE&wKzULzM<h=FuzSr^HHFN=4OkA`__839eBjX@*vmVNVCj-AY9oOV|hc*k|Rtj#;3FZ`l+catdg3f>OTS}e!T~v&>xBP$j-cEAmzlry`uY?>Obgth$7@@nD-BLcE{7tfbVmHNxE`55@J?J1u_LomW_>h}TrcCd-FMQ|h`td!!e3tGW)O`1IJy8&m7(n+jboktzbd&c(-1X!3oNqrFHCm8nM97%nMSq6u9J%*>yQw`aeF7)SnM`tJOx-7nyd{5VRu(am(|j;69*n6nq90KVg>otrGk*nA*0F(JsXVkYr(|jj1W6iY!;eCDl_OKPP2W4oPZNb$v&Zx#5eA!mI%Mp7va)UD7G%+Abk|KgwFJKcTP8X5mVzG4(<(c^V8M74gK7<fnQ)@igDqJTOJYq6W~tZ|MdfR3Eh<_2s_s+varH_05hczcobWR!lAf37|Kq1lpq}_WqcZGCl*uMv>wXJe;-Zz_Tt{w3LS-K9-zMhRPaR469FnN@;9qvj@%2h4;g*_F5<<rQ%`6Hiv77#NYK9V?Bo_OR{9&G$Q@4ykmo1fH3P{<TCy&J}WSEt)fVrS=VK3`#*;2F;E_0U3UCP_6T&nslN0}v*_UUkzIYt&D632!|bHmz6hD+ocn-*k0C5!oOg|nO#S?f(}V`Ea6%gj)r0y_pxD^R0cpiBgdh|rAfos)GhuajEi(Tl^eC2+#IT)s6lAhw(h1!K3tKec)~%p50^r=H6Y!`y5r=B5K`?=QA9!`GSDGcgNeX#gn|rhq_z9-JEs#hl94U6e|AYL#S|Xf8CXQDye!aF~W&;`Y5@oVBEDaxQ!MFKil-hH6ZTXoADZ%-FE3S{|M}P1B+Pnv9By2j|k6s~p*xBt9nT<0Q?yZ%*<NZ;&Y^VaMD=QZY@#ND*k$Fbq@Sn>!|v^c}0Bh()TTsiHHK?zg&^F&!04Jv=*ARZWVbDrJAr<PlMnDYexe%KOev$C?c%J7)?(HYw<$VJ>z`lJtO>#VoXWEv%Iw&Qh>MOv^&j>N;E1)yPFFl*&q%yg8iKNPM-*Rf%|JrIE}fqB)Z@Cto`;M9>Hkc2$xdfl*jYV%0>0LX2@L6-j4<Wx@mr5+F#l!r)z1aqPywdm0!_G+eDMH0&}ZL7-rQ1m1<P6m+(OLGo_m9rL0=xe#4CsDS*y^Ek?P@TLa|@gBGU#{>OM4GtF+>AHb~1L)ox9^yHO8R)2BSQZZ+|2bd?=-{xyL|Go3ixA3(25tcsumD>=xI+$PY*Ze;8yvz-(E-Ya3BoG?cbcXK867;#Q)x8J65&0$f#V0r?||I`7(%+_24)CA+2CQ&KnEB=0SpL20O1Hc-u6fL*Z^cFhqQ0tfq{+R5|Hl!9r1IC`EBN67-~*3m!z9zK+%g5zvlNqC{MeT#q75kSsa^IJ*vvmjX;z~yG70=vOA*8&KrY~6i#D5;?yW6(UjVg?J)}J8)FfL_C-v@Y836Zl=a4}2C-Iyu->=%tWt}3wrMD+GFS+Q>E{~zsdck1C<KB*Y7r4^VJ4<0U?VXXVT99rz`JaJ_l3>@9SBUIJ+o7(R9eN_jm2emJ2*HKf<|d|KU%6oU7(o(+Dv9%9?H`q3uSt6?OwD25Q%jT!fvq^Jbcr0e&5eZ-kl5AVI`jH<3Hqg4AqTEY)z_B)<3Qz!yk`w2Sbb&I-k%32grOmxj@2m;hQ0KQ2*rewYt9u8X^i4Sc3@(3Lt?2BzWjTAkcK1%{S+<nZtK(Rep7p<j%}InRkc<>i68jcgO5cqF!R?p)gT#2D!<9w5Rhf+cY&8+n@j4zxSTJ$yd8I<RlW!O?v$<sqBvvs#V}iu8z+6kgSb4O7<<>_^zL8I^FZQn}Qce;|v`3+})laA;ZsvmM<5Dl%a|Dm>P;giVRQBH|O&R8bt=AfOo9YS$>gnnJQF>5p9aZ9ZF@T$*;NQVEYd%o~mh5!B#<it)X&c2g!+354v0~)pXA^9&5>9nb4r<*P2;qio^n?m!0I;GL}H^AmwyCTd7pu=Y%P9oEuA~Q@JcO_4ny;X2*71=B&0Sm&=86@nDcd#3o8b80Ye2Z2sb6a=o}3?A+9V8s_0RIGhc8l&v+d3(|C#TrNbM3(+;BXL#%erF^J#H+nJ?06|ay<3Io)9+1fc0(m$ZO+p;a^L^A|2NfHe3KWP+A$bajD40RS5rqI40KfncBme}1+vKmR2(1^R2poB#HQW7anzKg-M@Q0o@|}Q-M3YZwZ$4;<THyRH@h3-*fG|Dnb`k01h}?@nGwy+2&!#27(C*F%o8tHo0^B8y2O4r`76V)%k`aX`M&9+WyUBYajz7fTkvD0#+VyN$N6m@G!Syb?hK1(C4bEJLb5v&`e@<SXSTYG|+FYvhK~wDAc^1#<6&JphSz_O%vfj8^6^o1RJ|6>y=9A0?yWj-*y<qyY7fLtVSB{|%4_o@EFr-Vd5M0~vvzi=r3z&636oqr#$`CHUVQfN-g?niLAh|XPS%gvmV6kXxq$KZL&R+_MD#KRAotwt3wP>SLAMhNRwr{!f>9DREN*2<ryQ2rOd5fG!Z7PC!ou>^2N;r-Gyms~P9YG4AGDAkGUuP&uJvyG6%?r#to{QL?nourB%?&qhXWOI(Vjd%nx5S=fZVmj=kRa;8r&zLs+n69}tn9;HBtp)qZq%ay|6v*)&CM&myYaP`$;swdz*#Cj^;T^~984p!gHWdO=ArNn`l~k}f3wWY*KGM4#3$>nurEM58PXH1vGc(t2RCQkcbpd@Uc=S&ZJ~VMY@1Z<d5GAL-V-c5?xlDOdvD1rX`pVIrQ+&!DMMKlX~hjpj_0$w6kW8pux`M-O#22nohlsYDBUG;KD>A$Bn2O{{{^N?4)<s=UV-o*zJk0ZiDqL~EsvZ=(7<Yo|K#a5VKEkHK91Efh4vBhgWUl$T2G#+@JQH`VJB$T?HDMn&ds(C2woW0^|(#BfWFP#k7~Dm(DVZiu=6Y4s^p78rdDx6fQcph%i@Z+b_@U=6i%v=rJf1v&+PNZ`pWZVYmYn7y(8+BO{dfU%;#J}OA4}@gdAPzf`D*BCPex_!&Bw_EqE;aciYF%GSLCdk@#*_RO*6SQ7aonJ{5w};QRxooC9B6%hi{aFe?pN@w<&O8xmiziPz49Gjy(fe#L7zBD}O^d<Ep2wl+pk^^)r|uQcjSz)@irX@**BOV|EXGA?QGrhm*?oEU>p;9RKzU>5a5IuuEfHB@eMS0ypncO&FG7`e=<^<IF~;bGY9_4+5jm}1MsCnv%VaS2L1t)V`S+9rMwFDo=`52J^p{U^PqAZ@2G?0c{$s`pBPq1-6EdqvDLEp)jO&i5W6rH$q;HPV+RDVKc?JiNQeMxtbvM{+<h)aqG~X2*$1TLk13W{aj^p++=Yywe=YZ1O!w1NIJHFj#w`c%LV`y7V!)6G>0YZola+4WA-{q#@6#6^>0NS&%>kD$L`n;yR;2CqfwJ0Basv#KIvoMtill^HJ28u!6pYf*~}h!g$Wgj4=R_b}09WB(&9NV>5tM+J9e8M|D)>gFzZ5{~Mr60c!+U#KzHIi=8!$vW>^+68~vVR&FkD*aXK@b<GD1MF2)fbPxt=;i6Krf~4omUd4CCicND2!LFkZ#lwrr6mOzIgm5fZu1KY8h`S69NJy-~PlbO85{Rpxw2LjtqB{EBZaYDnR1TC9EBT9L@bF^sJno9>#xf)sckxGue80K{%578VzZkmuO3j<Xya)p1(uxRQZECEizxkxbi2ofSV)u}yxITayv1O5}$(u6|Zy!0)w#B>6OHu<Oly~<@S;uQ2TpMLNc<~n&cIS=&=fU03PF?BZzM`KAb_QGeoK%n!@VVIYU6s-MfbR8SIbu#^s1KW(qIFcXf+#dW!}6dK77&;y6CgKF%uiM|0y7f*G6-7=hNJ*`Ovmk0!Qd~8lL({8@V`G(be>L<-i25n3400ODI*FBYGVl>KU$P_B8k(UuM=5$UcE@<L9EP2L{JW9kA{N*u(6{Um4=@wZI4V`ac`PYPI!ohZ|+}>TeQUX2VEu1h!-Ssye0vj#g-N>9V)r1t#vjsrsd4C5#W`c<@dsKv=cNUGYxDOxPdQ%{0d%Z_4WX08&}2I<C{r&B0t4Iy{-rSL1}es=u%+$zXR{YY5UUJo?plYvxocTs#$QyZ?%R-SE_+^zg0{Hb1!R%vbq}tnt0-G@KN&1dxwU%9X?9ua4Lr7B!}B+udF;gj#Vkp9E4rHx%t<!o~<x%MsULii5k5A^o!oOd?CHj5E+q~Lw!U0^=6F1^cpn2|BZR9TdCUEY&UB#y%<p0&ksQ~(#8_!e!BK{WYvT%rc{Q&d4!BxIwgyG)g7#(hWL5Ctdw@jCLG4~9nn$aX%s<5g8awwZ@A95V;7kjdlDkuII_dXrTiIqQsoB=ueIeK@inCOn7bp4%+*yQEjP2JgT+5FofmZ;QHG1%{BE()t{;^^o2k+3HkFVvjh-(Q=PD}4(>DL&XMk>TmJ0{O&`u#FPk~YhJ3)IxgJKggW$vQVZ65Tg3{yPC60V9)xQlzR+X3~Rc;+J0mPw8hY;vPb^G5NwEU3(5(I{~<x5j@Eyv!cqiVIDocG(8lB3>R*hvWogY0N+C#wr_?lL5BTu+%GS6)7ju<OJ0R()i+4ROe3CygUz~+0U{rVRx-m|MYGRq-7y(6Iw~w2rD!R3BEJ^0NNc|W|bE|?RbEO<VGe_yDByB9Xj`awPx3M<Z_84CW`ljROxlFU9K<xPd2}ilMT7j&uS#6=wdKd3b|ar&r_m3EJv;JjA##1<$jJ%(%YBhwe-I)FnZhzW?plgL|#Z;s&S>6n7X7E`WLsn@BKM_Z3#GBiF~r#U=}qQg~Kbg)*SF%bl6qCRJvL<y{p;MMmOgGLlS@>tLtWT_v0SUj9QUe8X}$VARYna*c#DnP<MWpPQ<Yt>RIXN|G?3DE_L_wbNa^I%$wC1mfMK^W*A?D<O4%1Ai3S&K2WuS4;`ou`J@`ntqleMA-;Kdu5&ubbJRX|^>_89Cq1FH;AWEuM6tjC=Gzn4>R~MF+J&8Cl@6>^<Z)0meno^<0VRX#2~pY~u^kHilAK;o9k7FdDvBi51BpGO6C|;*!lhe@F0SWF+DP1`tfCfMD^;thnOm|)R9LyE)BIV5mRHpHW4`?Y1}8O$pbk4eOO{Sf3JHw4(mt)l=A02i#4XwUg7m$wV4GjQr`}w^t;$U8L^2aq>zEftC$MuxZ5MvHwB_zz!dO?UP7P++w+@gYd*SSM>trN|%4Pb9CXnX^=N9ghNuheC``2E|3ofYg40`>J8hw_*^e$#u@05QLOZMTxdU`Sh(?ABNbC`B*naDl@GoO?sQpJgXWppY(RP}k#LZkt7r-%zlmQky|jECA;p3}(-%6*t{AH3rMmg{+Ks9a2B3iDSO8n_5627As&RI^36F689=MQX5y@v~X!j%Ztz#q;!m?CZXYHG~`0RG-l(Nw?g^)dOG3V%#sX;h8mwzE+unePn)9!K=(K#%id<Of=j*6BOVPfL0WXezx&oA@d!^_v0cQXJPaX;TXix<<TvLK%iup_#}Vv7JrX+OtcOB?&-ws#N(?F5Vm217b{KLLBdAVXP#sbWVSkcfi6!SoJ}l*X!mBogq{J4hnQG2YVv0i^eCQ4+b%we(x$J}>|UT?6SJFuCeXRG5+p_VY7eVHxb{weC1^nQ1t#HEu~EkrEr7bX$<~MY^eI{8Hua1_zkTjSPObk5YD}(JHng{gQ=vJ2gKKixBVrVEz>e@C1>@&l14$*(;IZTo%!n3li*5-pHr}H8bf=~qt-;h{NWY6HPW?tfq~eEL<MHsJsvIK_@AaI#6AQJEaQoP%5b9>z<lhCD^jTaE()v{fbBx4PKCB=_mDUmYb@|0kHL6ztVfUe=8grggmJt1SyNu1S2I5N%Fw3aW$5_;*CP0)6q_p_BFKuV^h&v%EtSJ$KCME&P54venFgjJ(q;g<pheMl*=`;<tZqW#HrqTx;!4N#na3y~?L^I7u-KSrUx|SvJEcvgrV6y!|5Ck}0XbT!ev>8Q2d+~Yd%p`02Uu&0w8Pp8dXS3WffUQ8^B}@bFhc`WRg4CQ$G{~C>yZPJ_89S`g68dOBaG=<@ugutr2go{Q3WBrTk3%38x)fk16|#gt$m&{QfmX@$J|ef1JdN?f-cjKh#d=~UjaDfuJ)a%440Q_#r7p}7AULXO7`TZX<4b+%=ZpMz>4e!yTm-Oa6_!MsDn=d#p>xAw4-0hxBLnLv2|5%HEe#n<e8%9npujID%eVNtakMkQMlxSezjX?js(-AdOP_BN<yczvbvi*-PD#3YgSZ_{+vQ;3(@~T*wd=BA_xB8byXNP06x|NZTo(}g!;`y{h|fp<H>#JLSyLgwDmxyGM3*~23%QU$`7)b**|2MEn;1TgIWAUHilJ}!vi~@oyHGa55qaXZ`=k|yiZ+12d3H64M&vTFaup9_65$ZwSijBB4A6n2*Bd|7ey-%j;eQP9XLPP0<Je^=L+sU@KzaDVQZUNnV<UWy17YK%ci)8gGF5>EWXwNsJHv|kzyA~R<~O8YF%HS+kLHz?=jm-(<(^r=NRRsfIB6i#_Z&Ix6m=cA;Za(0vl~`v=b=~$6&HB4_XKDRi;D5>&&{r_?b#K-ej}#t(@3FA9*U45B&RWfZ$24txQb9Cx#7->aCRA??aS33sH!~kllV7}a6?&B{z*DfyCd$PE4yF>*^w=rR~_kb&%VJ9O=oD85CF{e@678BOyEqNt&@Ns1s>NTMYVoYW|0rC>h_D6k@q0m<uL};CC0C~O9bYkm?9Ukz*)wZ@IqTK;lb4*I6JXQh7#dD;dcwo%Za7ZiPF{2V8qyuFO0}t-p1eer%ug|7^vbC0{{X#T_y(ml~W&NI$atnd3^McscKN&ob;Xj;j}%Ne!VeAQK`z*Ty8}*mQXv%+S2YYcx$Mk)=&ob2WBGaZ&00Rv6&TvjYWOFWu2M@Dq0*Oh@V;<Ux>DsJLaL*><#9dsaOZs*|+>U${Gw@JgqLT?y5ux6b0#W5_zSM>a8T0BQ6NQR#^g;3zo?mIJm>K-UTm%P>8M)tdL$ptF#4o#NwW)=CGh9naZ(bUY~ZZ>=`J0u~mjLPN!DX{^l6bzwkqwoXBbSb<?5hwS_2F<FE+%^{_$oF(#o?i|*ga&<0eiT!m8-ee0qiCs=8W1%KI<x~(h&;G4Cs17X+R0X1PFJ+|!!b{2JaQ)Y@(P!P11Xz5TSJhZNeV@EV6<Rkd*W`V<JvPCawvE3uJdn@0f-)B|x0X$}yO{=(KwL2292n}xcfbtP<>L7f;CXVls?31>NlMby>O!&gC29Pzk0}L)WevqV-=e3y|g-1ZDI{tYLffGk(D>ofYBDe(Wl8T{)J6-8UZ*NSX^Cy2qWjr9DJUx4xEU)CnYZIc0yoff~T{(6aXZDUEnU<@5uUJ3=8a`1hFO(SW)GV3dd^5tGH)BZ|ljivczhBJ17{)7KKQ_Z~6?!;H7)3$Ys+IQzr_U@NH45hBgA&13bG?9m4*r;M4ZTeejtoGHp1ccw@NO)34%!2j(4>+Z5=Fq$Tp<%?Z#DCgWK%Q_B7R|#)A<AuD1cmc-c}HskQ$pJI)L%>LVG5A2J+J=Kgs(uzsrXBkc|9Ua(>r=;7DM7{U#K0eqja+;#|oAaRw1FJNsSnA0b!tiogZwWCiE*0E(?%L$NSSW8SuuOx|FEOTtrUczbh9lFGSY-KN=nI6%ru0HCzdyqc?RTit&2w1Y*L8hQwu6|<Fpg8*|=km%OHUR6oLdt5*c31miZ2)(3sM)dSxaO_pe4zoyJ&cL-o#Lg62R;(DaJNHw6XEfZ)TPH4b8WyH64v%hAShqB40X<|f9H@7QKWaeE^<QYUfVsMECHcexSi^-X)hah`EiXLa9c)`d85vlOX<Ihm7jk}!Cs^o>pJwig0emQpfQ+xXU0lHiQNy;iWfLgQo@5CD<BKC2F`n`Mb=LT)9>OxY1}2raKr#cBJh+Xyk|aLDb#kPHYTiMEgGz3@m~)H}sq~-tQitvstO0YHkVOJT|Mfa~)fRCimHfIn*}|?*vM|3d;hB=Rx29X&P!Q+mr7}Jmra~~6+#>;W!_K9VL@n}lDZ@{&0~(ZTg`d4n-jZfo#0R9LM+*|jm+^qvC_@AJ=J&*2+a}~@QTvWv2ws{ACwc)|-YiXIhn-O~1$5+E+Rt!7zz3{7hWKU2(GbiUTY@Pq`BS4{xtsZ3;LxNP5~RZj_0b%v7d+n%lT{)NX{5CAkD{GTC1=&f#9&naNxrqv1FvSnp=U0C{Upm@IVnXMNeI0{QSney5SL!SB0lA6vjrRYU~3n-%52x+7LciyIxwa})A*Y2qx8dk#9whk!f1N#br!J_r2z%s%j{Gy&MTe{R?5lHebKo{qP6UkMNC-=;4Ym?<UXVu{%WN}X6hV^?K~ImwHx{0SF-;h*3o6-El0L2^6FBP?yzvAadhth`I0mn64e8c(kC91Yrctt%Hj>%$2DF>zJQ@-aJJ_g(W7nu2abks`_nfLYJ`ZGStqdc$oxzz#rx$7BWO}*Y@+uFDfH`k+g$#XBfjG42|#*8nnb(yx}>G57&7kAl{dB=)dYMx%!UX$v(fs5Qe?U2Xt6u2HhaG*1L*UIKP_`a`jUTjqvi<>PcQ*!<_t^RfIzx}MQHm$0q~C`oiK%jf6aB63i3Fgai2IFU4S!|$wK>t35bXGBIhAxQ_o=|ehRx=L_9_4swgtK9=-{mS%{?8bxuR9o)buKe7+~FiO@-9o-&~s%!Q|=UGrK?ejJW*)BWfipN=3{pB+@|u$+L-5nkg%J{U)Otyt{$&HLf;=Zrg~V-wqKuf?G(V_wHaA#so=+3=M^1`Y7kK@gLWv*}I%bjnuMx63uHw+5zGTr+98mcyakO%=&eXCfmz68|p19obBf_SOa<vsbH4<Kz|5pacl}I=kP3U0M3|?l-DfQRCwvXqBRG%+rG`CFJ}l(9hBrrSvP6<I&Po3Kw}EcDDJjK&s73n+b7I*8HFu483<!s)Ol`33uwwwvx>f{We?`;bv2cTsZpiC|(oB;t1_*gza$?JQBH&rTX|9R~B0RK}6F$H_!J#akGf9WrXx&&{oo(*P#AX+r(K<S6IWlqWxj#js+ZB$^zj$RJcRGWo#ZX#)TCS<W~7fcPQ1*Q>qrw8qyiew*whGplw|MxFri34ZzuaSoR)R-`M>NLYQ#-X#Ut3iaQqQsa=h@?MYZVX+h)DxW?y{es`>-NHM$Y+;p~1f*+;>L%VQkM=tbGzIe%y_d$>g>z^=RL)(MVynr7S(b}R`aRzlKd3Mc5wWg7B_;Up_pW?|m{27ieF;+e*20=4h(5M7+SArYjP%e;4$imbMO8M75Rxw(Igy5J6_(&dmahBbQzvS{*4Ta;O5Y<R4-oCZku0LoCf;c6?k5dS}Vd}~o$~aC?ov6s{5nai}ZwbL;)ODNd@Vd1F;Q9isg+UCc)uazGZo2wOg$bz4=~P=kYU9%UZOaI{nC&~Y>r%;s9eni>EXTXuaxufCYPD`4qsl~^%6VPuQH(>n+B{)`$ARPdC0$5K;JmTqcNONde)2cs*cPOf#(|H$P$f**Xrfy3JelmlzK-z1+_laQFm8eq@t?&45LLi19uc+u=F|J>vyX7)FUTFU600H0!FKF>xcJxdLho#;u~l+nB2ij;(XvqFS%Bd)#7{KKiGEbNTr&A{Yd*>m-b8(k4pi>x+E6}HhvStcVSTo|K`K*!{OtQMS08<Y@r?tEhjQ^LQx_L=&{L*qjQ!(+%6Q7OzQ|m{ab-ej!-^}D)rE)^mQP&=+aYLNP-c5qTR8WI1=d}e+(()}<LNsrMJQzZC{zQV9NbjEt4YaXzO?EpLzs;{qk`4}NcdTF)hj$kPm!F;8+oddR+Jd$`J8<)`dY^l>KTWFY<j&*=?Lw5ndXhNLgH?fmQd^AnD;D_ww{A=4pccuplDpOg0JLdLRW@65un1PSIqshQqL=#QLh(7RqZvP2_2A5;Z5I^OD_)&EHR_yV9&8gs3qL#Jm^0-Adlm99r;X8Z5-pJP`<FJbIs%`p~H8U_D0;SqyOrTB9LW3|GK~IOt~^g1v1{uLBvqrHDSstNr32<$oMCmMUx;8AV0pHH|za6x`{P2XR8TLlp*5Co02*>(C%X9ppORlU!PsGYlg=eXtDvV4c|@piWR7h1g7a0yg@7x1{;G!m51T*LUC8SDtsGEG@34vwzQQ=)K+A!uF~&YT3z+!?YB}@oy|`IR%c78aYq5b-lyR0bql(p^JnBnQX#}6%)0j6x+2frBLkVKJ87lDVmuXO7;|IwYkK!c$546nMl5YrV|1NP97ULUWP5V0c7C>k3LrQNU?~vcyd7<x{-gAUhEb-E<mgebe(X0q@`qoV)NeQHzq@jv)Wnlzk#}JghHYAvjYVFC#V$JR^uou!GQ&VUWiW=e8WDL8Lp;mA$=Q|n?Baj0C7f@n;#@@*W|(ZrvFvmyV+A`uvU>7X04SWo3&*jX+-@V09G_I0Dl<(E5lJ_C?86?5k8hk6X8#JgUveBWW|OZIG6Blr7!Ox%IEX9LrX*7c%(UgjcowNRk!}qih*3PcB&skTQ8Bde4jUnT65ZI)!r5kkVpSRCFDJS8(ba|G4yT;a6_4G>GRXYV!nttPx)zl=f#XPkjJQjke4QXv>=HL?A&+2lp_EJ*6b1n)GqexoqkWx7a9zDzQayR@2k}hI+IU9$kQ;P->EQAr!n}!Tw}|Ex3UK^Dt8PMkI1#qxf*Fs*!)2VWUN#aNOcrB84kX+MAQA)Kps|8*#p^dDdIn&1T3;VI+VM;HRo<U=UIVkj#Y4ecH<x@H*93En0WdYtY=`_*wfwz3Q3CnNbBGw>p-g82YU18By|7^!D=^8H9zP-2j5;L^ENeDv^zs53k!45-*HmIl8lwQ5xlh3Qc_PIIag&jwO#YO1M&#JObTwMK&M||JFn1_GN`>GX=cpO@fX*|_oJIf@NOMKUd{Laf0Hl$l`p&z{L)|?5#-^(detTRh1m#j4<d7&AG%sGv;fT83>B?61p9_o^DBWmNAyO|^br8jORfb{CRmrmVn~SK{?+9t-R*lBq%@`yi0%2>jJa7<Isd4~`>L*w|qS{^TS73Xn!U5V_8N`1XQMKq1)v_Xz0%8KRskg8nvuBFGAv3BcCovs|^#<@4MwR!cs8Z@Ls&w)|)l-GcucpRbjF8!^j$morJ`YfJO23Z*+kNYrR1MT)Mw&l$7l0oG2>M-#koXAkM+}l)LpWI_YFUfqK1i?<NKrtCNs3#mgY6TxLTarfUQck*CnvCzw<4ihj8!Cu&j%EylCMMYiG1Ie)j9)F)GE7Wmb&<WB>@M;nVcj^pCBGb!7xLo>d3e>$fPcW%N>M5t<fUwpg>dkt`&dXynU?XZP&b&C9tfGDCsKnn6Ogb;vobXN&DKz<4Mtf{W;^eDuQ(dKC{qHNuq#ggS8r2M-tbUkpMtdr%|Dn0m~vAtlq@h+;%<8setgK<rk0Stt9nqtC^mFbMUJZU`G4`N+4jzZ+93mER{fTaOQ)b9iB&?Z7Q^oruJOlE2NBcOMC!3|H#;r8vCQp200>#$9_S;lgj=)&BA?GOY*<UDQ5Ko)Y}tKO8Z*Bn?w-+%%~N@XTiE4$Iy$Yex53Hr5l%A^1T>?4xq)8+_Wlvg^4~6Jb@rW3wP~mXEc8_R|Zl$g)0@drljOt|5*B@OdC@*XPv5E=1S}*DZV}{$m(AU;P+oJptl3#cg`6&zxU6#PBP<20!f->l2XC|ROb_N4^Q9e$hTxPH_BVnUJ_k;`#*{^NlqgUf(aJhxBn%%O#4%_84!b<Np>e0e0rs7rmDEI?xQ|5(YPd)?;r_s0lm{vXrEg0<n<Gd!je-=ltgyi*CnYp<Xyr3BP4cyvoOx{+x<%3P>t4s3^mhn7y6q6hP^Z8++L%Lh^*YrL#%3ZOwzE!Hb9H+fGkaQqf8mSl~l>0pwxEcEKwZc=%iq*g%rpECMk{IUW4YT=pHZc)^48%it0Q&A&Xux+A9pvc%MAMru6`KII;ny|CDMx$BmalO2UaL$%YZqB7F!Sk>m+|`3ckwNe=<}y-wT*=D1YMUl4&*R;!P^9DFY))a)-<EG2-PQioc5m{!5FD(gGmJq9Wvxi@8A9J~1xoFX0G&PynYe_D`1QkNcDc|aZik;(Fu8*8n#FBF0LnMwp6ER7|oBSkifXN8P=G{8onm>-K?83>j0QCd~0Ko6E4_Mi6p&}Csw{=68ASQ0=eJ}M?s>nAqsfr&J>OtP}P?DB{;7NUBWPm0m)bJ%Ncvy0SZ!gw2tsXp?ChIp^|KWfsI*80R>YCMs`U}D;;^#JD_jpKm$L5Q0bfy}h<xxAqkBOH1}KmgH?fZ-0|C7ioX;ZYwzUk}-d&AsSF3ww*xO3~NnsqXcB6bs!~rL$f4W3wmB5;hPJ4k;o?plG)Z&-?s0Z?krI<^RfHuD1J6CkSTk-RnS=(vp8poXxnuuZxIY>;A?bP2i%(dyJyNw;{WG$+1j{I(H?N9zaK9l;N)CeR3-{Ymh~XP6K45@ucrlqPXfLXwo*u9!d7r$0!qUWk8G92lN3Dc><x;ciN@=Xm{H}-mCu7_B-f6NF;+z4A-iiHs~PeVHD?vha^fhZ%0!9&cOd{EK(;34vp~@wVFuG%k(S~e5=WrSv3S1?^E2fVtg>DP-#rw3_*maa#I+kc2b}N4Mp|!63&UZ$+oUy*TK<55Co}tyFLAk)+KI;!ztymYLag=R~QKFe5cj~l$h#XkG8He_haBx#cOn_F{xH@n)ggcy#)1Qjr?r75YF#@WL%i-9hyWM;5Aij1M4(NAG61O+EFw`8S)^*RtAGbLj~$JhPysg2<|=;0kFhIy+J{buRh@Oabfo61@>WIKYZDrf?Jxx>nuY@k!fX%pSl+60g9Ci*tcOa`Im>3U+v*l7#UzTlW>4w1t8JlyVA&`AgL3tN(Ix+2Wd^12-2TgzzT+TX~UlfgC-8a9{D#I{!P;d2hks}Pw#%y)8R)}7vS6bC6Fq_OuL5E%CcEsy@MXjbal%!1|l?x99Phrc`Y8j9JysXx^O^7H(?|fKW)$UEE7;4ctGH*B#@{Xiw06FZwHwiT1GSz(tLC&7asY%Jt{8$KPw`e$1cWGoLZ^%c=7-q6H@G|FuD$^m~+NYh<mr-9?`5#_Sq+B;*wX)@{(>NMt^g3cMq~?3mjrI@@7nEX$FB+2P-1Fa=-WjPo9nA1Tfqp6NC}FRMG(s@H+A7hr~;CS(W3smb<`yp%FBd9j`kHV4g6r;YPPueVXjGYe>QsTbDOhm$oLXl*gLbpnfJ6V$c`V1^6;~8AH!ib;TQ4C%3?&78g!ow$7&0md9y3qbp>UHRg)JJzx1|9qfU!N2*FeCy}^iFatJ$+0zj9-kU(-A&DHZf&MwP5Qh`O4P&9xBP+^yxCi(nTAA}TOr0-SsQ2_D6*YwkbaCdJ5&ZF(5Nc6{UY;#uiQRXYi*k=2ur*c6xyM$fXG~!wJUg|-y0cfaqY(JbU4U@7PTZIZd}x3T%VdcIR~>h>v61DrXg!J`3z907>_b}~jpgtzT#<M97XYn!7Fts)+`))FoYuc`RLSb1z8Hyq1L+%%N?Uch*Yh=ce>UX})a<m6Y(csqeDny(h)7yLTzfDr7a`Qn5RtQJq~sBMJ|U=s?J>*IDa(ZW35je?%iuAP-0(F-F><esX^*g{M)W9<;1#c=s5VK~5ME2jj+NO&@Z9C7&A@BSxWVv8UnEqujkU`B#Xt8~+;@-P^;s6N9;4dv4eW>ShZU>n3Ewp)9>*!&fscqGI6A0~AKoJlE8sgl$og%{(|^^4PUKCP>@T5NQOiqnPLfmXNi(6RycUz3&T+wE2qI$NiH^E-Kn>3Q0gh7+{J@(Sy~d!ERm~knMmjlsBF|O|ZjOSegGnzkVic^^%iSZOHJkx>YK`hHvq;<GW04vqz@9t=+%iP1ps=<Sc6UEYt!OGM^55T-_Y2}B@-yzT0fUVqOj1-jacPZ&XMYazMA7dk-7GK0T#rkT+C1>#!O{$CMSll_*@Mp^z9eLhvC$wc?2?bT_h&T?q)r+8vl$avk5vh)wf$Yk%%fEz9YAIu{1?>y1*J!Z(Fx$u!gFLcGsT)3y1X%OriM<*dJ;I~e@rg&+=(?Zmyw(oM80}7avWIJlAeG%n4&L(Rf9}qU8m!08#pk)I5s}T-B9-)q+;IhHgIDwl{hM6CHmT|e0@~TEcJvMxb;kQ#;n1bl3dr}YRST^F|%uNl}7;vX(!Iu1EkK5fKSGJJk43Fu0{6(>d;xuC}^J7e3@LhmMTpC8Qaw|j2cSeOG0DzNEo&Zf?K1#1xLc69B1aWb5W0P)Q_%Bc=A|ysCWn;((>$OsYRj&pinAdyD84W9Iqj;k(Z-*A82W3ve;r71^RAJI553*ZElI_va~oI8imL*eHYP#*9Y%xrC845@kl=gzv`8Gqlsi6S61X-#v{t4val`pH{o>nt`bFx!Lp6Kh<wSEbb4nB9cH+AOTL3PyJ+3+%-!%;Dqr!z!pf-qB4~`FW%B|{X>;nn64;|>G!g1OTl`jf>ry0YSF0@3Z)<J~W#6nIp<hX%bYDC`fn-;xp-MJ=e0duArCa|$0B(4((P0FT=zI`z;?U5^P41jV-qD76K9INR`{d|7uu}1G)I;CoJz3B_Jt2nGB8|&ei`ItuMqK~*+h=eduKKaQnl`E4lGsp@QY_<RoKjrQ2LxjG^J;*;-3*+_lwUImbqY@n95Pg8<<3cisomhI-cP(=cnbqEm=kv<RdC7~d^JK(hPp`%u>O@ZPRjf|S+M6L3ao`QY+LZU#H73iIPY;uANKpNMDkoo@`l7I8h0q4(}~pU*E%6_IEdd8fW_0VjiIOqL9|*u>^=8VWBi$s-FUe2ys3cv(>gXle|EQT=_xm|3#K%}9d9&7^xfD0(xN%VenQm_c-q-K<YQ5{=^e_uIyE<$^+vW}Zfc3&2uZ?<iF}b22{Efqbb$N_+uTx}+dLv_c!M2XGIrs`yB50Vb?j`ZWCcYDj2OR;SN(5fyw@RZX&QmM-2A!AVi165-LWhL?jW>Z3C1+4KFo<JtcMVci*>{l345TDJz89-W01{XP4~;R(HWX|uNujIEK8^25N7zhB#>*y>Ee+7f__J>j<^|1DGS18_n7#F`Akb201*>z9GXe*I)(1Of3K1rIWG227AgfvTEO3VLrjfklI4t*7DTf4l01+y-p+gJGa%T*;uoI<^&;^!1ZKb`+r&*`HeJ=+0iOt8>cZAy0=34d+(*16K7x=k4pM%eokj*c=V|q|&>?|*X9Uk*L)C3HaSy8sWQo9~4<0j^-S!|Ir_tl&suWL~XQ3}XYQA=F;bE7{+ezj}Opxz{PXN$%T$64!l*Y8}5pQrL;PP<|QI9x}OJkmHl{~q>QM2Hbn|}o!1fDbjp(1EvzNF3yB+gUT!MEmn<vK8F#RI=+y8n>8G+9JCg>HfZSq}sfSPrfHUoZ2=eMqxAC?v!Vuwhgf&o1tPO?^DRAh?6*c)32(BKk3hAgC}#AP`4|(eN9j>t0i24Fo6%Fl5|lratJYp?q>j%Bl&=%m8E{=ZLj9ErSKy1RrC}2^2b(7`%TdaWxy7$-@3rJLUrA2S8<2sjynK!LXuxS46h?SYJmYqA=;sqtFF}McKWC*N{VS3x|D{Kcb<$zNqSX4^FJKw>8vu#@_CKBPZAv;@a9%kj8Hf0+*J2D^aF{Inun;ogk5FlMum4p_|RKlaUuAL*^W=E7vwWn8EIt&Vf~+csTzc9ytR2BOp%O%^N@h_LT7~sL%}<B9aLVrONWZ$1A2+wRCn#PQ3Ts(uu$h1ETq-%<gtAyK4Jo2uuUw+JdKJ*Pmhg#gmcNdbunU-sZb*UmE}t7jhZ~bkjWIeadl~oO@oNpVqo!Ztt*8sz;2oRunS-Wu4PgKG-B%?rdS1N5JxiJew;XIr|6MA_j8X8m(knV*HUk;BF5gm1+E@8+Mv1ANjt}I-;4LX?1hJhY+wwH%IFFSpc!X;}ZIIu&37skw17*PzCND)j=UFy4nL@Uk#7-RLU@TI6c@hA^F{=Ro*=6m1gnnOMYV@Ou{0ezO%NBx;Ag+k~Z%xV?tmJXfNIpvb&M_0(;YMxn-##`_aQ)MSa)&_LRneB~*;)7p1xnNs_n(cV(PPm?-D~KsrLnOdt2rv%Ww!HCjL70|5{CP`+T6;;=TMZrzg;RVLXGK4jJf1yq0&QwM)zmW59Ua6d=)<&^d-21I{3EmlZ`fN2ao21d6Y3&-R}iRLFfuR$uPqxA#_jGBQx1T82}9rhf=xx?6f!A58l&&-&T-=4YKClg^)Y&6pKzV;|GQ0#3s6-ZYX4bwB^O`l9hMl1ucUuxj>=zxjmB&RWJQbrh#wg$rqq-~r}jYDr1BrkQ63pk!DO&n(Bc)s^VCuT&!a*-0@&T7eyxztEBiXMy2<K}dR4_9#%<?@OI*g5kDGQS~5Yw4ia|I@<`cXloupRIE7ZKc(ehgcuC8W2uakPC<MkLe~Tu7}fshbe4^m%Dq<v8r*laqEo{n;{;QIn=n(-wguOcWC*{=YhTNkUBa_E%|N;Pyu7M{3u}0zkVSakqprYoTt~=H#OH`!Y(t@iegf`F&BuV@*-K`s&9T5>KsYtyu?H_qYYf>=*!YNks6Qt<fIReL0rkoxw4qnmJ3b>mt%mH5cmaMRqcqqICS47tpKevg#lT*9y?yM4X`o?5+*dc8sfR_G;}%W#o}{Nhn8Uau)z3Q)P?2jb*2kzpY@TQXKb5`=!r$_(5)Z(>ZFQvvG`3BSMgsf8z3>#Zd*^TdFN~h2x9|=T_qOC*f{%gOM@^6Dm8ec4qiZ&lIYU4xcXaMZ`CiGI=5!w!=4<YG>YgVD_ejS*4BgqWh9X#MLPBr#jZ8X9edvHwN`{Ak5DNG(&$r$iN{xoqtfn6x6p915!G%khJl7m2`H}8xE!vcpYf;{G7gg@;f-KYU|JPn3OJUE^Fz^E7+F)u$A^!c+Z{SYl$Ttj4>T~j-2!FswJ-~El}7m&x15&_v?>NaW1i7}a@L(0+%{ns7>kD350jrn6FNY%qXg<>C!CAQv&|RJQ;}T%?RhF~dA&+Kv(}Q4GLucRn=L!A8jYMmLCT)52MC!Y<pgy%a64~M2s+5z!k)2t^-;H<vDVP(gy!OW{aufn3dEq_$8iRs1dC+Snger{edwm-GOk=v3s6Y5^Yy&IqN1;4kz9eSbEr>0$(r@i=%jFuVSF0CuNVcaK+<HDdYy+BZpI-+1k&!Xyxh1sA$il9@S~J#2_>{Y$9~&&2WdbBY!`A<+yq&hdETkOma$)&n&@-hj>_vS{t5pU-Lq>Jd6B6Doj=M9fSEs_K0W**f&||2w0nY_NtnhL2@)$ZHkpBL(4SV(n;+SbVFwY6W`OouUkdy9fOBG9kRmHZcOma0IV%ozt7dx%gnL|unr6>@x997}B<!BN>vv-U9|CX8<1Qg;|0@>hy)<HM5Av?M;G8%bom!&ilELhX9`1cU!DUr81w^^4RemrgB$vJ%M*-}lE&gr~)k2=cil_A*W?fZxHnExJ&EWi4;XgpaR#%_KOs<xga&IAMwfx?73Dzn5DXckhHN!lx6(#lyfBne?(i^dp0X>G#xu<;T5xw%ptT#*brK_s6|47e5j|vpf*!8#4C*dZ}Oh*ZT40LZc0-1}Mm!<}xONIvC9UTn!th>*ig)X`smjN^`gi&@BfuO`Qz;>mcJJ#i!)QNC$E@>dE5JiW2ANGBxVk|*KnA@F5Ob%=|ME!DEc_isi8$t(yhCt-b_M~%~XxcHcOO@<et3p?X`!(_rDA&X#%Q(noITK%_)%cZ(M5DBr>u}e*pO*5Xc98B}ga`_u$wXkXO_xcwVo><QoP-T#@FYq8O{dAbV;e~COr#icJmaUX6)5^)X))0{?V@4*PMyGhLwK*F=x<g?`BRu%t<?b(85RqYj*Xb&d_R3yFhxC8#3_JKBFkrPoc%k#zOu;NPdTIX_7qVeF}zgRhRAj!96&2tO>%%DiQ)k~A8soXMbC`4JwBf-4o9V%5`ARCTPkQknJenYb;=BWkEA)~jI;v0ROnn)LwA|zLsVW`AbtA*i0Extvw}&`p&l4WzTIizj40kfz^6H70T=3{mjJY;)>h0TO-N}0Vq^5}cuxgecw-vQHfap*H!E(M2+DsLv+zFKV(`9B@a5B;<VM5{OvaGF_TRS$V7TIe;r{B0hP<`mrV3Xr55wPT9fFco!2_3InT#2>N8tz|u|^rNeAHnSBeuCleeyjFUk4XK>unf9cV|RG)z7cK*K3r2lW44y9x{`*6nlfp*^}C7V>!+bkr`zo>82x!gBAzcx72K!Riu+lJ&Iqt3h{%CFG<>TCfI0-I;8k1p??d;;MwaWIEQNyOEM?tJ<-D92_4LCgu7(t@b%VY%WZYTB0q!4z>Q&2@AjK8R+He;M%`+Um$g(G)<mJ2LWLn=yo!wvf2fHy=9?hL6rKv&pv|;&+To#`7S$y}xq7!#n&Tr5<<`u<)^zMKuS5Z<UVu5WWBhzom7>^?6}}l#h2wQ4csT5d?@HM3>0{U{@<@^pq8;919!0yh{v8B$Br(#G<hZkJRS973+fHwNYS$oE6cMBwNm&T1ZWEb!PsS-{-G~dxWN{vr46AB5jLoI!u<CcTImUn*(Jom&<W@6G;Wv`Nk`it_@^2nH(~oD_uQ${~rj(2m`Fhg+6bO_7AHkl$2l+5n*v1fyWY$M25n_?xy+*$BLC6EBDjzS3;cD{4XJ47VILc5DoC~$s<l6#o3k?Oh<2ExQj-OjgQLv(fh}mCpt^~x)ht*(#^zGabW_t|dlgriXU6<^w+dSrXbUzTgMTkfsYQ2;iKp`vF_2NBlUrz|6pBX!r7{*>%{YCK`FM&!V-aK(+foKGgkG9kmzB~B4JUMtS77GILUL)AHPE+0*t8;I;zQH}vDjlfr#dD4y8J`9Y`NMU{Wi%hduq*VL*?Z^vWV|>s&!$P}Ji9Dl?1VJ(lw!xw0N*30cI~#9cebOEkj?}Y>GfJiMLZ$#T?E!4Jjao@RAhSHNw3`eR*OQIP1mub0)c7}&(R;d=!z-Z9pnBuS9h}l&zHSj)788~0S4^o|FdpN6_GTP7N4u?sWeSY6w5euZ3!3}_U$cem}uxIuduZC%=UVxId~*%lC~?~kx?ZQX_c3m5ewK@Y4I~w^zRzy&WK`kE436PWtoo+hA9tnhJ#g`U!bCz(p8hOZ;A=yB2qX64<s1Ue}M`*$0OFh+IrUaTJa=+v|{s~=?C!VbIOCUT@2^9$$PgqR{a6R8(|Kfpekix_AuA={2k^eSn3Q=mwTJ|1iu32GL;|%bL6O}!W+oL9(Yq~`=c|sCW&SRFw9jC;2>o&0lXR8A$_GY52#>l^HYH2;yK%2pXdvK^%-2?VWpcvx%}KG|K5l^M}^Vj`hwuOS6`6e0b?JWMb3;ZM$<e@GLZzI!hemnUy<Xj_{`ylsDaE4RyPnlj7NG75&OCX9_lI8SB_;c8b^EawU&((QSV9To~S}okoKzH63QMW%%K0q|16y$wP7&5licJzlTKt?SE@p}_2p(OW^tQ?Fd5=QKB6QLg{-A@Pg4<V#>f<>qEO8(Gpm`}TkaVg;!=HS(@)SG2QxgX+l?K_57g*BlidNJtt@Ym9s$*^V1&=><Wxic3gW=DpIhb2qrzGr*XJTPx2mNPy72-pekD9ei-iGzdznf+6^U%5#pPJ-Wt>UuDI0wH5`mD;LWWB+8Og9$gZfHrPwO}$Fv)c5fJk4AG(Qd!bXWt=eISlJ()KlR{R-%A%y;-cxTOtxM0F>49s?o~v+F2m6irA8h!VqC=~K4?sqM+aqO5ofBs1l!|LhS+e8-~mJ2gh}BGm<xg3n%<q*}zWeKP+|5hQECyZ0qm4nh<5kaP~H`%-GHCt%(wAL}uzvCJKmipbc~WjHxJN@3~dbT|;n8jI<k2_#vC$qpW{Lni;72GvvQJsoJ1S0nGq*(3S1S%L*Idx8A1(_rOGvo_Y_3-%>BaIBdHSlWry)cvHL9d+D>rKRx@kqL%R^l-n6-h{g8k)G&30x0bMn02W9Vjdsny4=GdLYl#wtBj4tuv9RlAV6fOF)OJ=Ur5y&4Q(Jt4We{c5@kExfl)dj>ga}`tFvYo078t;MS6K!>UQJm1WZz7Y1T_I`2zlD82SvpA;7KHuo^HfJvd$}*(n0*Fa?nvW`UDazqt*S5V$ZOzWQ#cbc%S0a?`${8jcSvsx*gza?5Q~i40&Z$i~+V<DuvbAQd#ZKy1LOW{&8ZMe9v%Q}T)WZe;%13RBgEhepcqMfXD0x0!cX|6GG29TE}h)*}=w-dZH;SQG9b{_|p845waLi;q_Cz%9-U#&U<?r!z>3F!l?zjv1+F5=N@nN(fp>2e?@AJ)x>2E{OR>W_mT1{0av^t$Q_L6)86gCaT8ze>IW%+SSR4b{xzAO@(-;f5e-xqMxPAiY_`obaG>D>M}Ns&5&|RUor@GECc-F>+|JiNUFX=QWa5y-ffc@7IZ#7r;(!ZnEQfRZiZgP1Z}qm>L{@QVTe9TI(PUScYaJ)X`%@PZbD+j@1x_Nq-zr--E=9$x0)PL)a{rMv^0J}b%Z8N8(C@TUVP6nQxU0wUqa)!;!iQXNOD;1sC?<yPOQM0)J;>L(tLHC<awhij3)S@B?Q>YQ$yBpNa$U#m7DF8Aih#!DoiO5tk!S#RxhZ5j7^0wfHw0@&@A+5ZO%`GROCE5j`E~Ap6*lhxp}ske*%Od2liMYJh|YY*8d{$Y}Im|LH1zF)J#5}39|u_9qrTXaMZj4!6D(V%G&1?l{+j(5wTf2fnu|ow4W^ykjC!>D3I*_@k}m!N`$y!tZZNm-VtfuEF<RP_Bf6QnoEtXzx$ThZofV)1nC2~IVMf%cF<)T+L|f7M>KDBa}K__X}d!SH&Tag9icSC<PxN2jwCOHa!k5CfGN{_mBtN~k+^-7YW)RjJ3~jW#SeU!se`0LlOC?j?AKX2d6#RNBM*QdD%NwzSJIPiZ~qizB`MW^TcxmTr^1SW7bW-z1-8Q;W=oNlrD)HU7J)KJf?iNPsOb3A=TxoV*--nIo9Qu4L^FKlpZ<oxm~hQVpUfz0sI{vN^o!E1nOTz<2PXCkK3CG%v?RP)!$t_2x7#8;`B9^#GkW_L$@VG@5b(hPjxHmUTv085T%{rA%RIFcW;@!?RNS_AgGCzW1TcGHb=XROE<m(leYW;{|68VOvfYq?OwtbxXDhbzAV;=%!Fc_Sir0W4OtG%u3KC0V*hxT2j&dG7C@M`S0pg5O!mB*~^0nFk@8H4l(CwRjKG@H>fzZRk@-^dEOWF@zF~{-}Av_iu8R>HxAZB=vz~}=85#%Rmp<-){VN(Yo<tUF$vZ6gNxJitLg4$K6vA+c-6Es%D9X%ptm6JZS^StZZ3n%CAHp8To;(#F_goXUhCcIMLf1w~#bi>7{d=DJzOCAa0{sxi56yh4G7c=d3PYah}v2v|*fKcEmduj&gf^b|jW%*EXQm+dWs?%m~5<4=~#;315I1Q%<Az#KGmx6LCaubp{!l{tNNe0b>q_MHhcTLUO`9`h*J3(MCI3{a{FX(A0xf$nM8S84&$;PCwZtdUM^X*5?0)P=M5kS>q^#m}N+i)qu0w%*c(wm#0MgkVi`v?X-X=g9ynd1a538~>nUI~3x-xFSLQqkOITpi1%scb;k$xtujS>~8d|0&8R*CaSKH<1@z8VO4X@zdW*%;hh4*FZDq((iJ2@Lv)RPtEGIDIg2WQ9yzN47KYHK{N&I9iad*uHEcsX?S;AD#iz~RhzM>|K7T661Y)DR;5L|M(5sC`h+3l^#(~lNnAj42^9-pbX;zFhh*%ePgzgCI!Cs(Z-N_OQa&qXW=P>-1FyOgEDB^~jt?2hAI$BQsC42^Ao-f`@lAaUSLx)znf@(GWfa^TInIUmmwpGi;$2((swu^69UT8a!DKbWBTtgrv{`?9+N|L3*a^W9Z%d)6h;cfEjhf_ZI=C3rqgEu$#B_>CY21Y*1%dpsYqiI6^y4YO-Z?7TjLv=|bVI5kR2c)qMXzz}W!O%W!Er<hNua?Oi!w6>eG{2i@iQol^sGgKWN$#XHnc)Q?o~n#fsiX9<W51ls&Ajr8e_#$q<<eZBX_kae2I27Ch;kv#mPTKV8_rnPbKdCA*13IMTy`@rG(AgP80DQh}R*=9sd^mz!i`K#wXoy<jpu;4Kt%V>e5QD%?e$l;j_|pT~AQMDU&cSZ-2|G_`oQON!G_sjZ6xFG_mSXMaK+k?;SNF1Lg#}qJAgO>eqMOS=;c_Wa6!40ww3ZtEVPsrQ<)jMpOSCYdP3#6O2;8b8|0ORU$2FBxO1Am%IKwc_HCFJzew4a)##_g&>9$9w}!-#b6>^;-DB1?!b~^!_I)Za9fPIpokq7<A40~1$d|1;WR^N9RMq<DzeuhisewtX0qyTX-q1L!EF`ZBQ#==&QK3)qTUnNr?)deR|Wd|D0mv!<kt`sxU*CkdaYQ&h|~$EvS};ws56PP=c^S5%rvT^nyU4DwAPep5$EFtK>Ze6d1i%`8C`#uipOc>(YhZl;aC6A4M%CT4UtOBhh*p2P3O)}%+4qx$VQD>%)SVeMJO>JhdfB)lbJ9`HB*;{DL`O>a84)CplPhr4Bs-;o-W8r3=_28IW8n$C9v%VDQW9W+|Gg5cH%Qpc5(uE?wMGb!*O2E1fr>!T=cwh4GAjmRC(<rUbqjKBqotdd8!}rf}kMdD0|<cO0}Ywndo1eVwc=A!nfoK0pJa5{>B~}B82}mcNVdyIc(_OG)aVQ3cA(A)fw@uA0nZ*<6pozP?y<`;8Qh%-30TWrlJm*cAHb#oxcn9sQX7nbk_2OJBxsv=_7MiwZcn(AwV60a5Xzx&_bew9WfdH9TklJ;K3F7+$Edcp&ymSFXi20$qxJQ`o-?c;yR6i_#~v3Mlyq7%@wU!FfpjM0TT|MiL7bspQhHsthVK;l);QmTk4!_xX|o_?Qn7xa-C6&x0Tx^ZyAPS20b=eBqvYWlr>PW+E22VTut+8<VUnCvJDL#D$YkprnI}5YiOn2KM{h$$TFEk(a>RYPk90z;h>$3hcjmSng^EBd|N*mQ43Kc@dpxM<7>n)fBTU6yJT`veh84m1V4_ox_g<drQyw2O33w`Dx7k&%iZ5>hz*Pk7EfK&N{6Qfq~?ec0<`Y~>1FauP9CVMU#yn-Os#i81&;x%DbYe^z6zHs+Mzng)blKiIbOZdQ~imF2kUiBaai;^5!x&oxL~P}%|K>g@-4r$HXN0kG6srydM*7<Wec^HZq%7l7E3L48$Q)nrl51mVfdqOVGsM*^#QgbW2rwEKYE^PUD@;P)LTXh#x9U+SL3A0mOfpk@r0E7$J%3?7f8kF2yO$SJT$EF&QdEe1pL^|==#^q!;Mw%M$hEJ;p|aPg;(p1E(0AN9ezhl8!@LKP?&wj@YWDz4=~7)19eBDEP(7-Vg2VREikfg;(5}OS_ef;=<4H@NGYo#yENeH1nDpif|E=#C@aqyf4l-RR&nuRT$~(llW_G+0;#)TF%LNh2#_O&g9|(*+i1mb-Cdxq;W^CZ7$FDkp#mk^_LP)j(5s8{ssINph)s%X)V79=<7s5uwy=lv$&*7S6O~z=Jlg->jFXG=r8#VghLUMETA%is=c*@qK<MdwsnxHmf+!zEviz00#W$)>IYL;V*#CE8h(sX{vXpGiD~r&Q?;TmTEVzr33B5A@fG+%Qo3*)g;+enuy8j^&6*=(~JA_tlPu$>$86`pLqS(|71X_u=vO9D0u4dv^3c-j4*nQM&Ygi58Dw~4sh!jGb+OxM$2O7vK7X5stOdb&f*_|lFwDC`MokOXAGpXvLh&1E5D9zeh_yMELVGPT(<v`GE%z56iE^`o^LIzfw;m-?WJZ%H@qi<LC3BMu4CsBvf8K!Z8el-l6g!s@J#|{R@Vr8R-PVx*i2kUx_9wjGTc9huP&+zR}4figyc80Km`P=(jbyS~2<M@O^adqAqeI^>Fqkf4zv5Kp5{3ur3dN1P!+}iw`KpFRi{=Bj$oDTWP+L8qI<334qjSFa}457#}-S>?uuN;yFwNr@U1BtGR%we4qG8$L3(J|Jo3ssYe=w-*1Ict!xb$Xo{^EQ@(Xiz$SDdzitGxu3>*uSC27#ULwz8Hn!A=1TYzWNx%y9d!7aX5YP=Se#TcxY7wc+6wW^HMsMs5Kn$E+)YffhCSmP8Az>7f+-qLmINdUMDa)X9s1nm;kfM`I)yv)K7X$6Oa!ge5vo?H>V6aGs+pAYl%aN1Hs4WlW;%<Fx|7Yf?KN5Z}dUZUS<Y^t_JRu4Z%O9_ki8r)wZFa@GwDg-h!ub#};;k;|AH|P2JEP8qr>`Tkvh5)bV{b&6?|WC}kUy28|FwJ8I6G!?(1jjEJsj()!usB*JNV={smkMOi#Jg}skDkE3MQ!E*D6VPK@9;M*X(#3tYLs#Yr76lgeO`O1427l1g=0MtEaQ$~tau?-SZc6sTHBc!#)>bS2>1h72aQ5UrZqPMOFpv1g+nXq&WkUktimIDyX?2NCRe!vR#d<)k9YVK9Jw)oqduNw%9oAwwAdccc?0LguYtSf8|5`^=0-eD2P^Jq3n*wc<)fPe*|Nu*_f`RDsygba-M5n~%=X%%C+zWKeX4=8D0GrTN1BXJ;4HUr0OiZV$JA6OD$gWSGu&5HxT#a+V?M5beu--?K)T)(*lZJBNZpus5u6hW6KNYv0mV%~{GL@h00H6u~-LIWhBW-#CKR4<`kU!(`O9TUzyo1*W;z`E-5D~@HGZn%u+0yfnV8?oM2m;n@MYm4y2RWYl@L6|ndvK6%~ILpmth;G%edx>X#(JNtO6D1vt?rr=m@9~OGkqlh61Gu|wYDX@)4TpIkOf1tfze~Ysbm~{qP%-X-CK@5?n2MUe;IAs&Q{AJA_b7QjIINP^iQSHojqwU@e%`_KFrQ_+dPAWW{#`)UPH5(V`q<6D5c7!p6C(?DyB$@N;!{%7^tvPR^tbX(9~)fZOt1>WAlJZ3LNyN7O?%)8FfyyVM~s?SyAb4$WY-?|K>hh(e_hG})3w2;qlFX5x~D@7pBP52l%yK?!`4OJP0u96FIB!U@zC23N=bKaMLgx2Ix5+=hh~@owGP_(AsVxf_d67_E9f=U4Pwj1LQdGqrMgD0BcHWWW>m)_N9^)$LPI_fPvT9)=ua`6RRgX_<P}weT}kLGzvt3q-x)i#+k%v<gAV$?ntDdzzN*zr^(7-1(e^LO{Gh<7Q}eMUBl-d5Jd9n?y2!z@0Swcm8W{^`_717;G{Ghk2WyAl_n9~b?!azVlxCrlNt9LS*gIr`vicw>840P$;$>Q7BRXwh%HKJo9R>DW%oRGvi(My2r7dej+qA;p#{_4I&72%PZD|K)jO*;LCyy%{de}{_G_#=9j}<rhEVqL-m~Kb;v>-O_nv|jEu~A4j+zh?(&Tdi-C-VQ4)%Aji6`3SU<_H5FwC6FV*)YjUh*GRP3?qq?HH#idGY|T3`#nn1CCtG>5q@aQKqE&B*AfpmE&L&f*`akbYoWBUWSb^$^7>t*z>;g+DFc9%c~}ZrN9B{J#fkBgjarcLXF$xt#hCbgwKX?GhASU4ySRJP3mMES0Bdwi5M8u6*2=uX6a~47xkw1{c4wGq`%I}Gs0gltzvSZVEn^-<PIRo4YfS;@L_v9#ZD|T0tYfJrDJ(2XsloCPWh|E|NMbh1fS4SGM>+R6z3TRMyOo1uF;<vRtJn1qv}qGdxxp9Hf$^Xp`j3PC#kE1rC$Q0!p9WQ>7pl|01+y6_|M2Ni_FsC_qZ~qH=);XaXqInvG$^td@j(F);*G-w$z%MOpN`0SVPAuzqTc8OGdz)|<p#~pnQz3ro2XuGAbyztx1R_)Oj)DP3^ku=Uglho*$@OD-5Ynpl{Q{uMllAki)Tn4Xn9l6WV-<2=ZEZ_O(7R?WAUWT8%R$Bi4Cf)iS0)}Tz`ZkJZKVp+&u|qQ?f&n`V0D@^3SRt)A%)9uCoC+%i?c%2HX<-Epb4uz~WR=ZNE<vlK5+8HCRJ`Ik*Jn?8l31Uhwjg9;cesl|qhCwO9+htsa#Uk$!ZJW2K%@qV^9A4E3byoZ%Kwf(?@8m9Jz6LaT{a|31eeQ@5PrKa1gD1=AeQn}u3q5E+~q9Uaofu3%?J=9ekD`UBYE3rhp`aGOuycmD(ytPbTlr?zknvc|u;fFt_GqxM?uG%6rmWZ<sr@<YC!b}Q+!x-!5ml=P6B8Ns7_Bp)1O0;{5U1)Xqu>>gH1ul5K&>5gdzdd!!)3TY29&CoBaccI=F)VLbcZu#%q_}AEkk@M42Y4B@I?!S;0UIlnwH29ejWTa;}!L$;${>qX%vH@SXd|x*hm`MekK=N<^HDR73=nQ37D6t}e$RPtf9ZvEva1YUi_iX-QGF}5;DVl$5{LH*5Z$FEGfesz%O$f#BPkM06z19bBNBQU4sEy)1etBWQ3yWyMGmDRCrYdRpi?o3$wL?Hm_1a@XvPe+@gW4zuyK=~|MR)^*ZBTx(Kz8E_&1AgUTD%*(`(ZAr$D2#5Cmqp3>#WO3WV$#E!k?`FpZf8yHhf$tYydiT7s4KvfS}<gi?3}86Uug6Bx}?HmW4f)iq8JAf4e!0rrBLAQ+NM#6QC%rtnfbwKGZezJP0r_c;VjFPpVCYi5lJ}u$6b#rY+7lYiTZ)CDrHL9j<P`efdwZJg%M<Y<*!R`Amtq-3Egr&tlDq+Jk^8XQ3Y}zta?O5o~5A&KLR4oPf{o!34JXBW3IhSwJ`~$rHXBdycXY>h>S~1zeF-i#`4;k?J{)kl^Yie~n=S8b$?ZrPLxc+`XJ<QcQ#8bzNgenc1}kHiiI=5qo5yFlUIxfs5njjInU<8^XDdWu@%$%-qRjRpd^vb@6OX3_3pIAq#V8QA0a%Gly7P_-a!IJ+4M}l%+@dygPu;k0KftB<g!UqBFB5?q5!=!Os3XWb3qykF!DkCD#(ytkw=AG`)Ca9M)l#jFn4Gv%*h(HuahzRHl%ms+G|!h^;h(x1(aMj;Syh{2K@i<(|CFrh__tspwr42CFlcl7Z3QqZShu<}gh*Hl(7*ZvO_6HzUv>&KrbLRwwo8MNWw#22#zBvPUX4N`}5u_YoQokRHc?^S3G03sEO~RrsP2$=<WgE`-4S7C*S$wpAx55%!074bn8Qi+pyKB4zPNB<m*ZN-Un4rmcWR<%r@UuoGe$I~sQcfH5RH6^2Ulyy++;BcT?YBET;D07R3V^kQ10@56^DbNN*pcdh9ia!ft&(!Q$-7F)LPuk5h%v>VBCjJy}6H&gCK^)T1w$sUX5KG*K03$-BT1?+t5KZA|okA509EpltSUM}|TK|0yG`w_zK=;H|ok~g-@N2jG)bJs&l`aV?4``t}uK3-ThwfzP!9VaO7%sr(Vh3AX?%R&ndd`Ym_1R&JLNb%F14EfzA!T%{1jImaBcv7%ta#P_bygvXGcFmIM7*JFc8Co8KamWY>!md@t#Sp1m%|IpDQ>A-Ukcb3wL!81Cy4iz^?WqY<D;8ii#LU9s7HR_d#fCf^fA<ygS>fgcBZeKQ$RgB5ipbjoC8&}SrmeUT1kwVwG)P0UOw5EHuGoU3n+*O7$_Q9EK+Rk%XwJG_I13{|VV<g+puoT!huN+9V9>!xZ|krXq<n01BR#&ClMx(rA$nbR1%lJEb7;PCy@*Lf;sDSIY5B|;xF&v?B{JR&56wcr&z5~-*D|GS50FZ$*WM3}qoU>9xH4H)m8mRUYTvB)azL-rPxZ4meSip6uMMI8U8nh!V(~4A<<!ev`7lk>0wjCAOT&(dS(8xjVry4^d#~6(LJb>pqkLa-)$TGci!F5-Y4&}`v^jNh<B|Y*)U?&w7=z{AoqHfE!Z?x*j+n6f^<h1M!2rxC38%(LyMqMP9b<|C6WBvWtkVD@afEQk|J-KS|APLxjlx3*lqbKm6(M=`2qy^eQ3&`h0Y*eS5V<)?nC!PSe-<@<vFn&k82OZ$+J+3e;prFv${}^+gwZ}56d%c&8PKUhSpgbQgVwkJoVfy%ruuWUqd~-z$s0+9tEHuth6GUpcAgKFDnK|v=&0;miL;6Rf7CeD%dMp3Pw&&9fRj|Om4dSNKMQS>#oeO34Q3$R?*$;_NGL+oA$(l(c3!0ab;MX)0MWGa+Qnz8*Mya8`{=ZD`e4SbHelC!Q!LYg?rH*S8GrT^o1lXeQ3wu|qGP18iyx(vz8LXnOg0w>tvyt!-S|P`^Tf!;n5WE`RzMiMK#0^g1CB9{ytGUvNV8?0=>`NDs5gg@BoRHjP&Y}!>cgOrqA7}=3Q{S3hbTD@fF9>7BIsHk%25;bsx2cO^U2^<ss=`pTSze22?%7jv>aT-PE4{Jojn6#_qp+y=sgx(C1J+3IK*L0lq|`^2~=ZFB#Rx!wOOcT!QmL|WdtJW6u4gFnqI`^=_NbQR8g^Tku@^I&}Nmi6)<8>)-Z+VEP}#m@~CoJ$U`vA%q;{VRpmrR8xCqoZ-t6TVO1s26#ewZ);h+_^c3MAoE~zGwgQenvjPSbWGUt2*7<<U#&Lsn#}5jDrSG_oBXFu}lfI(L(!o<=(+{qRdS%g$O)t}O*#U_z3#wnhN6rTWCqiLfdQgyr;3Gr~6i~?N@bXD5w7J;1^JM86iXx-v%(n!=t8j!?emVrw{nnAXQ)BdD=P0wajCk#A!lfO7N?ROhbmQCz4<Lc<l&mcTby1?!`Q-hiy|1f$9+?a`gr5TQFV3#bOlJS}0-Uyy<lykMC;?Hfw}ps5s-FMDAG9pQ(>d}cpvpHOE(<19GVrlN7*)c-RVD__Ve(!F9d3jo*-f+#yAMoMMHdW+UttGzwvQedoA_;X{NLfy&~^-bGZPgc+dtyJ2(kuT%uAIABliJcj>v<m%ZuQ<POvZ}kS$EsjyrdkLcR^GOg##M)4sq3sK@9e1YjdNMPPMeN?ItQ3}?z9ETo!qsfxC-GO6oxpH#PKbw{N~j;Kae0dQFQA0{GxvnDuW{j^ln3iTE(^vz7fvM}&DV%vzF=K{f^FKyjl2T*<=W~+{~$%wJ_I-5^pgCVnK?hHQ%o?Dd3a)As1iZs43&xl-ruLJ>lc9OVxr?naQ8G~<GY%FZGqt&K^p@U{MF?(U1$OvHF0b0W$$^2-_fES=8ZR3#MtBOrPV_X5Q&OL8x9;6*{EW+e@vk$5n9U3j!MBi%lprXZPE{BE?W5+VKRK@$f4v+G*W%K5}2z}5Qi5fbF?miQs17gv9)ZY5A<UTMai9rbHiprdEr&vYH99D7+dArF>kQk`#)+l^wYlse_r_jF!IIN}1?c4$|b?jg0iZUhJmWNyg;9I1Zkx1O~8qHV~vDP>SUMogqD_*t}W7jHK-}0e>d`q}qSajahB@=p#MBR>Pxz`>Bnh{PYdXiA8kvsV5_$7ZDc&#XOm%blR)kF6T4Wo;|@E+=(DQ+c5<eR&TJmfj5fdA_je+BJgVhSwJY6BzMFjD1r=f1gZF+_o(Qgb+|W)K{X5CbdgdKST;Xwqa?f1V6?1Op!qP@3lg$Y-)0ljiuB(jGZT`TH1M`X29DataFEjXb8=bw6;>Ga^^|i7-0^@IhGiFJ*Up=7dR<=7lZt!PEh;3tT*Q1*=gRRu~Fe8Bi26DZ{zGGW_B7$%N`2!8Z5i^;;ESd88z{t&9oy$~8XBeX#l)k?4Ak3K<uetIg&^CdOt9ELj+y*=u;Z)EvR@<9H)2_BFT{2{6^@;i=3aLv|W|cmhM%4Y(+fMaqA<3z%q+&K3vC5=w4cz$`#7rUu+!2ZyBpq5lyvs<IMyWl$$d64jO`%_ZOufTrc0n1{j=Q1^L$ptk^;fwiR{Z*H#v26THxwQ-`LTpxv@_I7c$HI9}y-L1~)NH(cpv5D>yw^YFYC$!>7B!g3Xm{~4i+Ni&GM)!{KSF?fj0yU6{pR?Nn)h0{S!UFxlg*s=o=XKz{CSGg9qVss<t#5iESt7Qmb_-R6eW0c>H4T;Kf0N2aao6+^{Z)Q{?8Ddw@S`ci3~Z9F+?!s^xSLLD@O_I@7iBeyH7{Bx^dnzD*4)Eu4IM73r>W&wZ?>Cd3?9Ccb!@$5XUKGNWdnu!cKO9)oGx8)FusL{<_W?)#~~j+8y)s$Hnws5+lK0Wb9uh{Id?$|r_9X@XdP8}$P}IuDKb3?8KPNYs+@gRn6-8(O=6R+B~*v)G85DO5kxq>IOujWmS0tWF#kI+U7)8y1HN2{RT2e2;1)u%R@V;iQqqT+pABklQ@j-T3%YCi^;TMWac0+oP}idJcpS!xp8Ubke7D}fB%>{V35g7MD!tR@Csn{eE5P&uXlRf3LdZ$$z~P<R&ZqlI-XG7IBgk>Wt>+I~(zeu(i>~Q!qsXsozBr={_mLPl$$Ye6P%TT%&OfO!gpUj5as@oe2SF9h02b94c?L6Z>LN1)yKYGy_}B`9d%GqiLry%qfJL~$>c%|>VkjrPgrHN3T%iU4yq9$<U{ubC+QY54wx<tEbs=W9DyMo`)sDiWmM-Iw!z5_q^ZybG%-qazUw>HbcFyXF+|*#KeifN%gM^pR1}ctU_nDwu2gTevy0&T|{0=`Go3nhasuq3_e}vNbw$Ge_?{H-rph=@g*GWCb7y{$)D8EQG1c_pv#gu#SvvLEWEMTdPR--g8V^MAB!=(2e8d`r~IY1h<=YY+jNo}Q|SSGlEP+$72oP)kcsB?F@P92eH`z!U@VdhVuJvQQ=zSw!${Sb_e0fE463v5A*6W{M)o{EkAgrcf<i)+w`qtG+zyZ(sm=_0!>!l8TCT|18pSzg)lvOQU@+VtnlcKqY?03cRImIAm9>r;w|m`F{-)tOp%^6p`_RD=;VpW^SFYx$G@90Roy%sWge1fklI|6M=!tcDpPr54FYGY<C`iFs~KU<`j^ZJVN#gN9cqI@r#(89cp8g$xVQM(lzp8ZvaW{6AE*vQ|_r?dYdi#IMJMGKlhY9gT@2!lxxYBaHlj>%vSP3AT{HI|UR!>W>7U2%R+1$?x*jhSOr7Lb|DD+&rWANkymStJ@%=mn+tqNys-XLnG&q$H2}pl<JSQXE!wwag_Xr)&^4y8DVMXNY@Mo)el^7AR^M;d<e)r>Aau&8j}|C4>>d3x_#^+*o(hPj`qwB9E(S;V#0SrNyzEIp2w;~U}oOvG49$R=q}?|1)5?02;r>aA_X_)b7n-EB3<1?S<z2P{DK<Jm00A(!YhbI{8Y%Fek|QRvODAo@nxK&!cj4NS9@9G;<Z7;I+1Mg%>R0g4~6d=YJeUc13|S7o&m?xq3AEijiC*wt=R@ORR)TnKhGO&!$>O-pD{#8^z}*+0mzrZhLrV`Mj0VG&88)q^u9C4!X>ZEj9^FBV}D0|y4*=K8|s?y7h{Aparb~Q9X=)4>|yc{4<y~N#wJ+FW)bLo>1VM7f8bK79aYkJ#t#u0&ywY#fB7{OQ1~DfMkZ#_nPZCrl`(u?gkd0p65cUqyNl(vMBZ(iouS_LRi?Fxr(i&25(;SJ&sYFk;ZGu94&SO+%T!B+6HvJK+tOyT;-7jjpEw|7a1P6~)RT%Z(GCOtDpUSG3|fkRbO%%M+UtZ%2?_Z%5#ucD<W+iSu1P`YTUP|JPz|)?XtlAt2UI&%@?&?rOU7}M+v@5jX1kr*u2rm5%81^bAH%*5WvujD81SHhxTc6_UkGww0zjzgq2>>OC#f+y9>MqiM#SgZlhX>4KjONg*AL>bor;o)pia4D`hBsAHa*T|LHV!10t1>^0>TGh;h~KTTS1ONkUHi*olL8Ef#^#V6=)YeoYbKSF{fXcmx8Ui4(_kER0C)XCH`;blZM<KnuR}5h#O-Z=<G9+XIZ-GrsJ<R&u_{o-Fd1PixgC~toDqB*8FEG7TVsl3H&dc;pXdxEVx;~GA2RJ%j)t!LO;T->z)yJA7cxy((4)7oL+ofUN7z#uOdOC+g>IoU-^9ivB%Ht@k5)ymp(Nx1`VBgV^8G06Ku`TI)lmnv@@$<`qOt*i~If$;5%|0?R)gn^l0S)IeG29{mSG`8xmUVBR4=Zk5iTV5%DEe1xL7-#?cj3^wHk-mD%Yn&S{axY)l{A@@&dE)nWk2F;+$iQ=U+$A2%vRKh4hBnNbIsV8ai(OVRtuD5Ph6nls!}g}KnYbD0|IJP)x59>WeEIMLrD(cV%=gZ3wxJL0!>V7_|A(zX-5Qy%`EB0Z;;0=YPlmi^02)@OpjbmYvm!p%H9#&}S11#l`c9!z=HMdtB`iuGVLShv20y;`WSojynd;zjwgybZfR)rVv4<6gIu6@9Md65qiix4frsh3usXqfZ2J?jh1RxZbMA<e+Zax)t>Zcs4kwQu#rY0;fdbY`3!Vq0&Yc8^9zCx=nwq6R4zhK))21w``t<%?I2}<%uXpTZ{`1hwOU)&X?HJq*QeOyPXcHt@GV-hFOU4H|}-Z*3xSd9iB4uw<xDt{47DJY2HS6pAU7lOJiBYYtQnBB2d-JFxwRNR0={fO?d-??=IN<+tl(Uaz$?7$=Pdvpt>+JQKtWd1;dGJ_iC{B&Bqh>BcWBxK){4rZ+*fxamzz*68dTfVUlY%t_259k)H`sE!Yt3OU1_k1;UYS0uGS>;{}*E`4hJV7>QSvg|!@eprI#u>(|Onthg#AH3)8n{iH_>2lwC{vIz&2i(zE64Op6H%j0O9&2UJNYPddDeo%iix}T<xqETi1HDa-?d5VHr-sOMO$!3cOj6FT=>?-fT2B6MHv9zhy4N7Y$^Ezu@Q3}n|qGmjlP4<R$Olmp`sMZ{YEf4a?6!vUyS?h~dev$K$01M|<RbPfv8iy3P_h2cjCr*F+7Wc#6kV3{KDq*+v1a2n))Po~x`bDn*00(#dsGR+a6_E)DATzf}_UJ<7WOfc82G%UdC4v|t*ikNYFfqZOmcHzdPSnfSK$=6<jNjoO=RU=aJsoDBZNWc$cVfn?y4=7-k>t_r>k;-WtIOs$4w{?*F>^jfPVg)S<9>tK)HK$7d=q}(ZUrd(z%8Pi*xmEv9~5xzxeVmReDf}4J1($*N{p@u`CwT--o+riet*lIp%%bPA;6N=81nUfAyNk88Nqahou3*tpAeDMIN!?Gqxn(!o4Y7*B0b3f#vnTstheaeg-l-V^NJVLZ%#!+>x{nAX4VS}RoaR2p*I$qg;!}+MZ=ZQit4@b27$L`@bx`Ah!grIpzK?p0HJsL)OsPh`H*+Tcqxz7vg!XIqeuZi>ldc(`ydpVs26n}=*f<*H9FpE#kZ61y7E={$AkU0eAY6NlM$?UZ_O=(%+EWBTFEdc$kJni92PsZGQH0bT14ao5gy8k1i&9qocHnUoI=<X7N8KN5RpGRyUnCvbv46Day#)%KLNIFlr$iBIsiP>Y<EjZp#kG558rITT70TiBf+B&Qsr<Er&bnl5MggArIa$2MZS!(r2tR?N&|)fj{t-K&E<qK;5W~UgGGPrF<X^?zCY>f^w->sW=<NftwA|IGI!4JxLB)NW+Rr1m4rrLEU>w+7`BWh>oQ`uG|D5Uv~ExHW+z9V^;YHW-PBQ%<SK+K3hI{k?~;epB~rI!REg=%89DMwxIBI0j<RLf;+U&LG)bLy)-Etm#%{&fLMDz9Diyua4i@X&yzSPn8X#b3*a$cYc*N5)pibQb>hupM6IW`9<MJes1UU)H3PRt%m`h5#6orxGJJhr-`!Lfb*OFOMjVqK~%+)5d_ydwmU5Xyf*?I%itB%#%aaC$5Myf}~NH#*<{Q~FL`+Y75iWRINTp<;-9{fA!3e1p6OPm4}*;nNOBtlspON9?h7M<&)Eg+ArTZTq>F`iCS88g3>%YVb57*>2Wij+mitiK|9nfPUgvzOw3t!Ncxdflv@x%z}ePVV_WKg<kB?~QTwXJNtX36zeHtBebo^|_w8ZLQvhh0)`POE>o!SjN9SPWue1t#$Y8TkX$zq*RhwT(73tYFh$>V<L8(_-?OU1E0;g#5%<|mfk;Z-YX~&6e=iOyZ>M1XO(xRUuR#Ox~?%CDr^V#EzT>jAOR+<!EBB$0U%CG8xjuaq#ZaXzL|dAk?-#;oTr^%WaVEIM>kxYy)%AId^2Y;t>2`quex_V`@7q#)&J_RsaPtq`gmu5mC-xhsVwZ<Y8j6esKi@lHG%?j000aO2gQVvxnMll0>*gY2gE>0mYAi9&0$AG40(n~AVM$#FaUrAAOMh|<A!4|vBldZOjd0W<4sPk@IolGf}C`wGO~KC@Ez<);p-pG(4VBno=XGdriKF7FNSO4CRc<HbX^oG_|kl_av2?AjTv*cW0yYoUV4a!=Z@_648ITx1QrEDhwPAfH5FW{V5kC@1TY+7)FHQg$V|R=kvg~-%kKoRTqrnZiN@fGm|?vuiIE79^2t^2iIx|)D`hOnN|RH|QZ^~yf@<x!W;~eG6Vb({_T#A!tzI$cJ(RaNPeVaruqTFrwf?$ihl5e1)Lrrx%LV8h0?v!BWMSr8EcZ>8n0et6V=dbf6eWeZt|ABX%qlE0mxF*6LMr-Mf47R!1H(j&&tBg(l#O7TfY!?TvZ$Q)2AS=zIZ}>)nBkgK+nH7%!vtI><fCq{E|le=oKPW;gy(frgo-KALpEqpxk?j)Y%Uwf(~Xgt-2k+m_@5+SAP5}XDX7H43chh}{_YG|prum{=Niggq#=!2_ecZ%YZcqfnwmo`=j1RxW;x7fe>nu%O3j%oUm50T*GD+$l#TCU-^i#iG&PKcvcNdkB~d?CY9&^Bu3%{}a+5X%=qa?$`rJ$Bstj69Q7dD!me$HBw<>(ndS$4K*sCqEx;mz+js`0EkdUazD+}0EW0F>04EO-ZN_9Lq>IZP3FqGd1?$t335GC$8t5A%jX-E&iBTb)m^i9DoTEqMdhI}2z63tfh8U_CQBs*P~MW8(2i0i+KHh8g8@z%mQ{fSDU$zU$LJsajli`4x1n<4$3rnFEK!Eh``nzBub)w<ai+e8aUt^(e)^kEKVo~2SCoNTb5y)w?lM2l>a^E8Gy(=xx@Ev|#t@GHvjoWjM3NCwS_C!sxI%AG|<9ef$cEF(zjwRM_6&p~mXF_dcx*ge|Izx%Amb*Ucd>es?Ljjdp1mX+WpSx!&(C&Ep#JRyiXOt*&zdM9HPAr!D4;GQIPo~~^RzaT9g(${UkF@z4c8MBm-vWxY$EONG?U7IR*bOQ+Pf}(MH5e}q-sjwctK?HtGnpf7|zr%}5?y{M7Q0cR8JE{;?7~%<YJEux0{>VGmvH{QZwh3?@RO|YJ{Mds9AdlxWg06tm4R(>mqttQTKSQ+6kC0eru}+NZw7!^wamD(YS__dfea<OmL2`fejS(fiWZ$&@xbl9=E95Z<nA!Oqq|~C#VfZ@0b1|gWm-=U$I}n;?mupaYbJOrPy{Hiym+8)D79gIb3pGD06T;(73!4x`Y_uBJrr78UwEdOZIGl&z$oOOr#9E<fs9r3Ki4%B04)uaw=kBe=NWOrz@t=7c>YeM4V3u0nTTP7oyr((9{hCRrZolU;O)t)Gc1oaNW+7q>D~>>VTE6Lnxx%D&?ta9CMe#v7MQGFdk+DvD)Jw}g%2)j*6Zk`snrUM0wHh3sA8#5yk5f@EePd!C3PH~uh+#Rvwum1fD94%`HZ>x<_ETo;<Fc08F0;VUwC%+P02?GYhvJOsGS)SteWcF}232|(>i9nNITMwp`tza>YeZ?I9opZO=iNXcyc|Z6URky`C2HBNO7im_3Z8~Lu_~I7Ltw{a!(KS1Qur&87nmXzF7?(PKNb#FUE8#q809w6F+Vf~ztPcpzOtsx&K1<re8eb>pZPZtUf>W4rJ-4&d=#8PJ|b;p_qE=X;g5G1c_))NA~4)k4;mfVWvkn%1z9bICn<62i^#Zm$-~}$>LpRhwKR>|P;Eiwo^88YfMT@mHDFu@(0>d)rPU>J?W29A30hpjX9M3KPq0_A)LWqXuEf?gpaG2nX;5BT{Pc!g#5Mrg^S}b_Ln~Bw&r%N`l>Fzw5&uGT4LqFS!?gmtAUnv^or9+w#8n}BQ**0gw92|>ZOngV$;8DNsUmIVm!}@)gVWF0hvCqF^mvNC=Em=6$%rE;WnWn>vZy)`lDkNbY;OJn=aCWR-Qv1ROp9-}S1gksCM|pf9t1`OdMDfStUf;J6KF0oi<`2zjhTxv=+es%(+MD`wJQW97j6>1EJ-c^f-0IQp?^4B#y`ZSFMe9+^l7pSjr;VM+OZXi6tDASyjKA*B8?NCSPo~uNu8v7TwwyM6PXq?*DV0tp$Urat&n1_c$`~&(2&Wv9vY!F5~l4;qMzL|)}bW56ycY_9R)PE#v-DiSzpOyUV15qJW-MfoL@hvuN-V~`vpiYb$&&cjWmU{s{A*q0|a*yB1Pc?>t5pr#WjWu`jcR??u*4a9}e#VEI~}cje*S(;c}1(XT(HZrra?La+q)Z_yqYD@7+M%L{TLtzj^9p5<ivMP%9tCiTjb&ryr1O=z1(IoVI0`j#p3Ws}c#N3RHls98@EzpZICU|LL}j-=eTRSM*-<01Y*vD1F9OXIp!b(RhSSMTx#UvX7nplbP}t<6uhr%kDGYqMvOQh=oeUbsd@TaAC+A^$0gX0<XPi667g@2$)Q81M(Ml!IF8$?6lob<sqkbPNMm)RQq?h?QMloV-&(^3;h(83q|)uq~R3UJdtBU=M~70!2h>nymbMo@BvyeVzCnTFn)2}(OxR-8%3%YBVJH^vYEi9B0QyZ7*1X<MVQZZKA==W@XEr-0|CbM1B_O&%_;}3<9agb@HPSnI4rTw=)A(4kuX~23bB9y8dTBR0>aclBM6Ysvr?GGL|TuRw8o*fMZB7u44jSuoAB+LH2X@=J2Qhjc9?i5hO_sqU%-|dB#c${9MP}^7yg3Nt3YPUl(E9IPymW4V*nKJog<`hIA3oAyn+2RxqO4z`1}mcykq`OZA6g!H<&F0^9<&4eo4!_oc7vsAIVKS68~=8M8QblSOw}AMpNhJes%uBPj1K}G+~m3NCsqPLs4AvLFTZ%iYjUYi;?|<EOWcd(v|k-BuR5|8GNi%jU~UnqAZr9mPw#4c+&&|Q*iNyZ#ds+`~Cl$YLDLc6U6hT+@D!)QIXvbYM}Hb;%UI``8Lb)>j<=FDV@B1QqL=6Wv;)ZT^yT8tVXC*1(BthDK`G6YEk7@jb~obhzD5Zdxd@D7L}d{t=(D)$>6x*+e{Y$HUiRC!#>{yWY5{@=$qlhc$(cRx8^0%CfpfBQBZ(^VkZ+4Sh?imEjYQIE3X0?zw~9yhioq7`Achp<ian|KW2kzk|y#l68ERNT`<g>xOa%Fk$*Jl+5H6K(f>sEF&o*`3e>>}wck_LZ$c`Sqf1aBC+|7O0gD7av(N~HX*TzWN2Rj+N0Wp|;ouZZwPST=9Zj5&p47+?n1|ktq|TPfLA=mKmsKD(`skX!Y3M>2bHS4pR#z<S7zaE0(T4%7Krk`q`*X?4wZE>0Y3svnX_&Z;M&(WL;q1bH(ZNNn^bVbmQ8{>KR4l+EUWQjbL|l8{7PU0_e~93cvD$w~o>2fR0aY}3)t>P3-p&EzgZytH{P&3HUl$Fq9`82;g4NEDNrl=d&FluPV%mF_6~d^Vc_wLUv}d<m*!Z_o;WCAhEwpzUydZVYv{3qaOZ6cn)OF)hb7@fE>63X=0=590zgzLZH9vpcu=D%=|4d-NAyk<1w)g8sJI4slI9#69^tlOOzi4D(SP*PyGeL8}-DbRM&OjbrQ_<i*rBtjk^wZ~J;Vqll&b26P2U6vb$q~%icv)H5n3Itb(|uxSSkWkFfd<BCl?3V?0ZcgjZqTN&D|Y?)zln$d3N&)?%PGFPfQnWnd*GJ=VEsg@eQ@S;W7lNwyvWxIT)oq*MRilDLpws!)W|e(T3LMV5XeQkMr-c^rb*+ooa}EogBX(J<bUVUb>$R_ihexN5EhXu$l}p0DgP+O<m4utU3y4yB!n8ia#8nah1j`K_D!i|p(`a0`gmo#kD>R=_l|%Ge!iJ+tVREgmv{X2tdn6vATDJ(Iw5`Q+kP7WKu$q$;_-xgDlb2%$!IM(sti}KiGiiFH|U7ANa6|!!5SVFqD*>#pAL`12rEZlbIq#iZqYE{os5Qg8BEb~R($@ILS1lmG2p92p4k0tLB3vyyIMP-Vt^QA0H3n+*d#sk-u>g6H4O;NhWNsojQciC3HIrs&`kR@3u|3$A}AqWhRKt|)`Sxk1#47{IDM@d6=i)%<Hdbhwtz@6u)!sYbhJQdU}Omd0M?mXn#NU3>zPYL4Ry)!LCryvj3R)X*O;9IrsRYda?yuN*(6g{NTn_bL%0z#%-sy`NAat$>+ZV<a~JiyGlbyg>Wk2IVW6WX*bMo<Udit-KIi6qf54@@)}vs!%~;GR1w1VhU{jqGYtZF$_^byU5Taao;O7I!OczE`0|e8ANfbx!M;V?|Ixcrd*LF5RJ5iGj>bE;8!2dW`FEyUn^(R)dw;Ki>cFkhdFb@Cyy&-2E9*%)i9jQgfw!W>ihQ_B$D*Qj1-*rJNdY%gOHe@Khhlp(WvvKV~mB|Hr*Fe$>#Jq&uEQ6MK^m1Q-XV!&nf4G4!o!D+W>D(<*j2)j(_F;OeB^l#aQ-H!O$hYPK2kX^Z=PP9d@p!Jg5k`VpE2p~dl@XSHrh;tu@NuZ4b_QbQ4y9x|&tdCmJu;Fv0(6y=nzF^7+6$(&2NOZQ=bq%0<#EOxC9}Wm6ir!5TKuS2P|}Y`+ZiR{dvgV+hR2{Zl~=zoPo()MY=GVAT;y$S%4ie}MNWa{?aGC$NPhw!RqD2aPH7m3Nr<8+220OcjJchQZV|JOqS`sOxy%^cMg<h<gq?BB?m9xvm`k!fUU)MboY1OA6l>z4LxmkD6m35uQ>XLMZI0O%ho|v(WTC69#1WLHWO_VvI2skq*}2&BlM<XA*ah)pD>p$?QZrw%(pSw#<7`$5s&6S8{B6MLL$BI-<7qFicKe?y*wJYzx$>6eNZWdTnT*D@T4exoNwJ-PopF(Ey}7jDtE;_YfT<~HnQ;Ei<!+imx@vB&j7xCa>CNl{RVR}!tN@yQvkV8ph*^_EE>@5MC9wL0#^xc@3BTr7BgRl2c&VMGY+a|DfSl85>`bwhA?E!mWVDqUSbyH?Z-14=aJy?rXlQ7}Op}qAiC;hiB9vggp+((2f{mN@L&OCmCwJ`~myW*Qo5|b-ebO9^(-3kw){Qu%AjjJGm~=A*N;K#h{|j68#@hqPeb?G@LAqvj`3vd?a%B0pmF_mMJm7(_{;_QpiIt=a2WWhwYiLog`2QwEdE@DDk8MyK!;SN<OEdb=dj(&+hVKw&edacFMnE!Exc*VX2Ac^31Y(s>QmZ`kq3l(?DQ_P}>ac`$vx5DXiax-~Ig=hbd4P&kl?_h{MDDptuF;cntBI{|aY@vc{~MCHO)uQF3Pw|*-t(sQp#b@xU#O}=Fbcy~b+;3DhdkGG-kwrX=7#9{f+f7dt~hXgR{|o4zKPgZM^nk8wJ<R3+hojz6xk*Rjmg`TlQTvoC}{zP=}HGa8PgJiF~oj}(tIh!{pA)iMeu9GxMpOld<;n%`mr>OaymvfdtEIPc9BMt18VGpmX2G3!)y9DYqF#xxT+JY#R_}VieId-8_?;30Jm|q^e#19GBh-!qHV}LlU^+xe!E4%d^KZfKBty%7jciJ`@{ZqY)QbwD?TPUJDGA(0MoJY97*z8#4#KrGTP3>29e=F>87txf)Ha`epj`pgGD!>7Oh&M?iy+rZ&aJz&E2rRm3!3|2@$y19#;D(8!R0q`KR7nSLo4T#OX+Loo{|7z>Kv>d<X<5xLpI462>=sE=f%*YJQJ;&wWsab%h-d{~p3AO}>NmAOFeaV+_;0ANWo1RAST<Hy4RSStwJO*cGIqMq(xo%q?*S@dIvUxt2RGiP#(9;kM-iKn(E5HR=|HtvW@NuepD<jzj~M)stWjqEBmT1%1LNd>>9+NKzBMy#}lt0JAoouWVWcV3Lqa8Gy0kRNQ1W2T*;bvh;0~8GiJ)q$2XviiCv~d_R2jd-2H$p)k-7ap4Nw8h-#EoI-;OD6j<1oir}(p7j2fHEjxEJW@)fO74{-3Ufk1E8BV~gE?jD0MxRywXet!DD^B?)OIsL+9oS))*j}vX4-GMBYqY}%t<^|+EmDfT+e-Mw_3dFIKCPJcVY*ch|465_Uc03T5I#;Bpjtw3S(JyiwTOn4JeX6f(BZBdd(8_2h7bAauE^Ve?z^P@|zUW$PD?Uo_uY{+F=4H!X1nX^34}~ONJ5wOo$r2^mAKB%`#tJf<YrT1l-)E#`X0z6PV|=QxVO{TZnxh6ir~AIV44yBckxG8vf~i$S&th0|C^*$;78CNMJBxe&QHy6RIVB->fhOgwRIa{^%0oGIXB70IeN<cb3ya-Bf8!%83UdNsoNI@bGCFx-B^rm$Sz)7E}4(2bMtOshQXR9VF${pC>VIMR>0vqw_6BQf4tlU71WoEqB@){b*>@+-`S^oBhxz9&Y9-C==+Tru?woh9TglmQ&)%A~U`qw?zmE?I{|n5XET&e&yGP6BB{OrLKZ91SymeO0R;&p8kMjnA{0&)zt_lp*`$h1o!g{IXUs_y3fkQ;d_@4Y+RTGP2@#M;26$EMn``FHbr_bJyA4bUee$V5&!?su6z@Vr;xrrXHMf_8c_Iz?}PCgABm-O0iAdJRcG@8cgB0+XmfF5>UI6UfqSWW^HWslz@DVp>jFlJw%7117f{0fnpfuwREKXB)x^T>ijq>z(VwV`PQVx(?9O%IV5}{6fs4($=v{$c^WAA9Am7dSDiOIp7_@PH1cqb;`nJRtIEgd?JGpIw18BZ^mV5B#rnzeI*YfNteJmgZs+RJ%`h)yZP^4xlT5Y%a9y4wUiG;l?rU@3`GnGq3qjo{@0{!3+q6xCqIqR`Pg@_I-n{&g~ILoP&dcg#SLo=n#^ae)|`!-xByvD{IO>F~vTKTASV7{wH7>ymzwMc&U{S!Rd4F7uWoV174*@wUf(V~kyQGwa0jOzomtDY|DyOA$=;BJ)hL%7rI)ZDO{jI~GhMAXuF2b<)dDIFjHoC*wVb^Y}h&0bX8r*z~2b0Oi9jhcdS>O2iIhQ=QcLC2{4<~d7$o5+j{0JywB0R=y#8Fx*g{***bzAUayT#?7s;N>2so!T-1f|ecJgMTvkR8fq6{k)R!{uu}NHur6k+|<W~$<fF4P=;!{k+rfqU|-I2Eu&sXavibjHX&XC1u>9SYnw;Wp@(ngd0Bx}C#C=$X)MQNC)12$ZG^iVRh{Z%BrY_z#P|2=m3*h?6!DPdRBaZRU=G5K;}x9mIQjoGNdS4UhF<QdA-Dtq^+h}|HN=Zl(-ddpfW5z+;1M}=u|P0@50?@P+-jbetyNH%ZUxa!0PQ({OP%s}s)F}3dp0@3;QT31w5mKV8}Yj*@t3akE#k-dkfNSXptqd!JrzWl9wnAX2Zg)?PVYCqhI?KJi^t1(&)JQJm)Zh2OO(sY=&wgYKbd<cFM*{^tj6YWukRpNOd`(5J5vK=h+K3)*5F-p5m~P5)pR0=|Azr17nSPx78d_z8BSQxu-RE9gupU7-)tQtZTxRWw#cf&8?Uv9`d<vq^$t@VpS*^5iMc_RgJ5=-h{z3?v~KLa8lek598=?@?i?CZbMp*>n4U^CtmlOj769%dXo4JVFegG8B7BFb6y)~<>?Q5=drCT-)`o)2WQWppG0WGMieDbtHytc4ulh$Xz6_l%3$09L3GUy`7hdFnFQzb7<hDkrVvb1(tt>aOaFTb57s|2cCq+uG8wBgwDDF2r{_tH<QWC<9+UbgDRuFnn*ll<%ck9&<s{~g^o_K8f&_q%RaSLkXT=piTr{1Bl!5-1s5F#xLfRAqT_8vF}B(u1~LbM+Qoy;(d_D6u{Vm3Lx-F3<^j!?jeG?bv(dAZXOr!!1p`!tKJ`0(KSxXh*kjEj6+AOw%`totwpG&2UKdPn7nt?1XR0B#R6eaW4RCJb?NzEq3iD;F@~8<eebl~Gk`wVp+3w_H`}m4f82DU<l0F$HhGjZ%ymaZ8w8eDin_Jg<a!2rx(HA%Fa8jd85V00R*l;CFD$#i7gIE+C04C7!tOoVFNGkfr=zp}5=^q|>7Y*qLR-4`@1R!qFbqO1gv|@HExj^1bt(3sm5{0OW|vxJzz(Ykc2{c4gyw+JiB(@9}U^7k2%6m%bm+aOv0q&5%qR9Ef|AG?jOf3O)837zf_^;|@6%2K9_0R!v6Qp+lOO^)+Em$!Ghwf~vt(43KCxP6GYa67(aTF<v8nl^NA{9jxCW5T>1&l{t+#0rozGi4^`;V<SDY6q8Z7F3wiNf~WXUT&?Lcr$K_5cYML#y(me#G&;(>=`Cvd*eeiu=d~1z;Vt}^g2IvkGL}FOLSd^aMH?f3G5FbWR>=qb#J<CS3Y()(0wvE=qoEoAW#5*pfZ<9U@D{s*+JSBe%($6UZXxt)SLMY16xvHN5#NvC-3f9ftzK3~@!_BQJl@T60P4RtjqY|tn823<JKsuA-A4M~^f6@X)YG<tq@(LcpJs>IT4^wbqbOy80I$iVezd(>8IY>!vyp(AEUOyS!nN%lsO|{v7*PVp2z&Sq@yoVzm7q|!H6Ke$!_W>=(mZ%BaQICR_dovFXu}wqZVG3EK(;>U|I@Q8wZRi^bKeTdSoM;?`bZ!ifg5w)zDjHxe9?$dyJEFV)=Xms)$d|i?Y7+N5@#G$gPcl7@e&^3hJ;w2owgbF!O!Xd@OuESc6Hj&ZF>zV1P~Tu9PdW@<W@%3y#K2B>Yu+~PLn-mRyB9?ZkBeUR(owp`6WWN-yOX{hGW@p_7+p2e>wbBMRMEr`X!(83o*=JXmwj_n?hj(+7iw&N~)9l_E~I^McA-Cos(S$C-_iK5??3VR-os*kutaP&@WPIT((})(pDrH>8pWbd?!u-@XU@kQNg8ij@}1d$Uc08V!e7R_1Pc6eh@*y75aOV!?XsVB9-PGM4~~ia|gAVk?y|Ca7*dxW@&MhL83s8xCaXH0ED>ZEfs)Iau=m@HKJI~)Q@r+g;${dkycmm;jh8bz=*Lh2IMn)&Bgu$scs*JZ|YL=zRhnOD%8{{`1Q$)d)2<hc{IvDV>8PW9opgN4~U_$$O4p=VHz}eN;6h>{}8BTASMIhu9|pCy(dXa__1Ua3ymNf71!v`gQ7xS+0foLxYP2G04bIaec>V3gOLb|<3H>`;KDw`i|ZRnNN4+#5hjF1{%y-!DQY5q_OTY~HfL7JOneM<l3@t2t*Xb+xE)E~4K%3i3AhgS949UORn5V;Gp0dv6C|h3EW{(7!0MjfV1d#%-1R4cZ%(SZcH#1m;71(B7urJgfuIYnJwiqbl3I_~?bH(Hvh$_2%Vf1!eirv_*F4IvR=<CPu7zhv$rL#4LGmyfM$E`p2t1W5L>tUaj5NdOX5i3Ys@y-G#`;y<n;K*Aa6LCK^yFb&r37IF8b0t(*R*zZm~Js&0mz!^M}S{9-TGWXdRn*ob!c^*)i*-$XdxDwH*9+g{W64V{-H32b^XD(kp+QN#r_?r1w#qGH4SRh6U!9cl@=KfI?c!<pm{#Q!G8<V2>JfPgTc`$h(he96Rq>=%G>-VhF3Q?DoY7mxwl04Hfjm`2Ubv5KbWN&osi4jhm{A~j|>CdP^)e$xZIoAs3!q@J_<;ScZzrrjc!tbgUwswLQ0gTzvq5UGnnkeD+fazgf9{?f$;D`WWlQC32BuU*bO4M*VcM`dTwLpb!+d%C;5wLE7vBZ*sJ930@4*~*NUH;#Y0KF;4PK8_X6NU0$kQ1E0d&NOwLFV+3^8V$~%~pP2RHaOg^9l2j}pR@$ianR_qKQt#IHfj@v-PO~f|5*HU=^&v;3YqJf`bXvczs9x$>L2#6hudP|yg7{*FRw3j%BZixFQ-j34y){$UeeZ@yA--{TR6@-0!ek1=FP*rGA+C1DNx62!eluZDTbXZS>gap>xk*#H08OojR!MBc`E$zX0CE3>FOO6bSw_HTX9$Hzk^T$X<r5VqML`uc6o=V?zE8?pwQ%6)5YJ4C{)a{!et+}Nqg0Dus)BjWm>9~`@ulyIy-G?uf<Z=W*<fRPZ`68$$yK3I@*Z8h^(;R?yKa@*&;e`QFz;c%^P4Ct!F$Q~F84_?MdZ4U|w9yTWoWj#kp$Cx+{vUDp<13CPYVF}IJtN?IC*F~R$*(B1DI#<6r0owgNZn(wo-#@b_ErKzf&l$($JRlXj5_C8g8mv`SWkdVxT!dI7*Q0`^=<AFWQgy58LCvDN0@rsGx~LWt$pQ@Q`kd+l$W;p9fG9Q3ZchRo$oLe7q{c?gUwZ)p>9OB7|HQETI>F{i|FbPbD=WKlMtJtG7iu86@cZoO9PaiNVxwd5rJMC%M_BK4&j<QX4`tJw(JLz%?eV%E=5JktXc(=`H!wka)Z4JlQ1nfk6W(B4$<QA;5B1(xQW9kJ&9yZ&Q!K$p-{PDZ0Y2jP^1tA-op{9p<^NU-R}j|_BqvW*pm_sWW%CjL7wCHh!U*SLpy5b>OjD4qvXtVT5F#X7M$yPxnIlD1?hls2^t9VplBjd1a7l;C_9~%lu~(Q;8z5S?i~dc5sIa9*f5RP-K6+>ZE8zHdHct=%p&lFd+YoMDTV~!o8GsDEjtnaikfu-ED6n&ZVn3f#!t!i0*vk#J|Zv~B3`fv=Gm!i17zBtVsm-c#wd9n(&U6xg?UYrat8t081gJx<sVP8kr_ogJ#^MJNjw&sNaUm#@=&>Hw_z+Hc~XTHC7UZxC5zn8#V8jNA)`B^LbBb(&p=DU!ckOQM0%&S+jv|z*N*V!QiFj;M5P5-2@<RypAt*!CIR3sNkNrfzN_w2sGD~w-E?k3qMei3w^vf~?Am@+_>(H8Ap<{>Bi7NGoUL)7vz2$Z!N3#onaJ%@8XE=Abh+)G9qs9}8bBcD4H-psEuPrrUhn{BG6t`o6x!)c1Vam!U$ztE8rPKXrKuwXQXNydL@Sol$cn5zgQ^J@!P9RArdpB&(Ys{bj-rfDe)GR5y`F0u0J2`fUft09)oIt=l?S}`nw;SQGxF`w!-HBTFQb`7|GN>ZVsokiwr7}XW;uv+z4??bKtXhg8<XaObFrcWc`iLg>JCFW%D2~cB?jrdpRzW?_8wrCY5Ff=mZePtCq`P6Mas9;L(c0Ol|-wr8+!`t;qu1=#92)f8T~kETYZCIKS@<_VcO<H7|W35TQP$fi7jI-u%xZ;DWI?I<d@m-=gLDFO;!&=*iyy!4vBl5<cvnb`l++qyX227=c$bv=By5%ICX+UZpBxHTskq!yA$xIvIEdANqaMKQFaJxQ!a$ujc>#boczaEM4tR|KD&2}Dx<fdO_Zw|;SGqky0&;8^Yl`0FZp;qvcsn-TE5qFj0Lu{jDE@g>ybE_Q2MC8VSsltSGMfpO50S5Y6Knx!7^zcG@Ud+CIzKUafW41Y8$t&IJ@vz+_nMGv~bN+U0WkW*{)?o@mug_jvZTD8dDA0RRV&_aeOvTcR8`pCXsM6X@-JX1Au7ck@@ZLq4`mQz6P@ZtAb@A5R#MMvs5R#sC8AndIEd$tR03mC?S$h#$R@HL$KOla`CaWtiy{!+G%5;YnP!y5BLh$;@`pKYl-6f`7ZuYa^hCEhg<E`i@r}5qf@LZNcBWr&R)GMd{FRAOYs2-h4f<yY>%e^)GhLnFBG)*?>?sl3((M33wT?I9{-QMl<U71irv#;DF`H@3zr;yqt|Q&86PFPn4wMSAs(UnwSjicJ2LqGhH1B(c^MiGf&eY0Q&y5e1W)7Uxn`!^y0AXLU=WmOiXB%vi{@!o1l1MxW}SA_y5xSR^o51=%I^KM`F#fZK-XUTpQ>w$6K{*sZk2gIbDc!Zk0>uGHC*vSqgL&S>cB%D#Y59%w0T5L^dUkbu4;d^=0yo76;QbSl~W8SPcV;6#b%~uCH?7W{@Y7TEuu$QT7To%tF7C}MwtzD`JF8zMRUloAag#7Q!yKHQ9*9OyU!I6U4)wnGTfK^M`zhK(5})w-|y#>)HV|<7@XEiMlX*Y<3!$^CJ`R^J~Xxx#l{OEr-J!6<qIe^VrZb7g*hEtJEgCc(7*Ci5wIt&&H_bTZIP~~-xnUIdB#RK5I;E+MaYi4Gq3Jxql4r#9GTNs>%V!K{K$tTN!Xqm8wiGGt`zX8>C^OJVqh4XO}p6&BU#t&5R3(V@f-dp+kt~PGV*E>B^h8m&>9(KOcOCp#8K6vLJ^L1k^wHYIbfFO7tTqTm+|xj7?UJhp%M0<Nnsw39-d6Viv+Lr5<?ZUWkU86RcIc9-$}oT(hL@vL(-Hi(#7UMjQf$WxP<P(AS(&e!nxGPGK5t3qtt4XzPBzkxkQ_*GlrQof<8fxYY$k(&qkU*QGeh(qmMl4qVjWKz*E2==P7+yA_RmFnfpMblk25*xP&F|AAfeFh{VL~n9{orh(B88O(FMtnW0+lE&kR2)P<7<i6s;s2{{2w00Y{QxEe+fZ=((X00022j5gNtp&9sz(5V+cIvw+YTA*FBZIB&dK<#HbT4ubWcK2e3Cs6ChM2k&sDU(b|cJFMv4Se|o0I&i82dn{_0fhmWzkGgJFc#3zkglB`6V(&0WxQr)X66*H4BBS0;TWLIEnzYi6`N&~np0ZOHbWuxtOw1KGUo2?hs%gB8J1nuLAcRqB-Nu}5X^h(ZW;;>$1SL`tIKUMGc`Fhv*KVl@290bDU^q!6v52P!=8?8D9HPiGD~%@yUeNZcQc4)Zqq5l&Wu{sxA3|cflbOz6~^-lqc_d0bK8?rN!w(Rl){v3G%Iw1=}Tss6UxR$pE^H27<UTeav83&lSlG|R6`%ym1b^8vu;+JUROrrnVQw6Y3`h0Xqsggio!^ynh7u2X4{=mR$V%wPDn9)Tu)a*<CxrXIGk&PYfhR>$IMJsYO_19jt|sE&o_E(pAP?|eXVAf3~e^1O--w4(@4{(;Lx0*5GK^gc;@!G&@V<z38gzTT>j<=eMC=dqAn{XPT+!0ZF7=jOwOFUo#{N8<_C!iFd6M+Fnut>1ycu3($IQb7E894RcVqzqMDV?!$(nik|9l^tz-JkkBpWbKmya@P*H$LgSOcZ&s$}_7iY$2L?D$(aRH;Ec~nFixZyu-N0WCRK(M0tvG@S-zm4FSi`|d=F^#{nGtiV+j<`<8hw0I^8Ajwr`JBoM1ge}{4cnhC(_&esET@3pGl>LNSPv_a1e*d2EL<vJm|9mZ0&=e$Qi;~pT^2}ey(JI6DBY4s8$QyKc^TdPYsWxSP*#DmO+=+-(fC;{AS&a*alp*%0>ZhO5utHRls4D7>9JYIE(Zi))V7Oy5V6zL05w&mNwd^$Xxg@I+cs&mqqnVZ+uIDuj_<v1bF!g8-|+jm%Iz3S$v~8>zDH>g#-4vfS5(47S16-jNfq}ikE>E*fkHqc7JUnClWXcNH8d<)`9`H6x45!Xm3$#|^ZnZ4to$oV6uV`NNZ=HOfH343@FFh)``(VhD7QN#Ahi0|^`-a1?GO?EOYaBQw<&UTWF{_)ZSRsZ&mLV$_15eMlkbp2d0<12eh(_-*Pz$-3xrV{AdSm{BoghaC}{Q5pa}Z}l3ttmEXy<~iUZ@#MmegS_2|F>F(ut7i5PQ9(dMXW%c0VoRAyo_lj%DlinZJmC}9qm0nsBu{;6~8GKzBH=ESbDrTc#_$D{}*D8b)3ghe63jq5F~5!1)_CfOXPe;(=X4khF$Aw>H7NoJGD<JlK62P6#$5Ft8`T+0qJF-d>yzZq~p|CXF%jBXvql`%rv-LH>w^`C;TT&+UYzj_FX{1HliUabVKJ0P*`2I0L>#y!2acXJrcId|7%S{pEqM)4W;%lDrNMR%74G5;nE9%#XzzIR?h0*nYZFpyn6{<CyxYS5h@>@1_9<-};}8>*4}HRg(NFkMhu65EH>bPl5Z*8O2L?gj?J@88kL<M!fVk4NshRrnGKQh3ZiL)`dKEC1i&>zMs}ucTKRC}Ng0H;*SC1&;Zl+*A^PS@KIMdEk=ODD|U+Q%9*szjRYBBR>|O;)Hweg^#()j_!f$tNHV5yUcE?Qr6``zv>I|MO1EA7^aI_xA?{97pz%zuSXWj-uU%Ob`a$+Y`ZcaeG=bjiA1gM(t30tDinK`e>?V(HdKn%FN{uDhzTIL3lcCwP12O0XCRel_V%PyvNLY?)$C$X(xmdL3RO=5)mRi|YB)+Hr81KamkYb4QeP#Z#M<hpx+qqlQS6?uUy2AJ?Z=!Qj)V(!nJ&0sMY>>IMwsj}DJsglPtq)#6V(ZAC@P!j<8lQs@rQ(wW!Y#-lQd=1wcEPw^*Sd_j<Jpx)97l)9>;s12f#AOmmAtEG^mM;J4Qv{vaVMUvbl6J=F|iuG3GhO3wz#?H~?^ygM;HE!3V_-lw423PUpgSyQA%LMXZjKGU2CSZ03ioqu>aF;G{Wi98^!YBalf?C`BVfu~99w`~*>eWz<vB(FT^PAiZEz*cqyntV%+BzyAoiJ?>E$<6jY*9*^rk>HPBbuR~vMbxB#iS<I$a9WF#%_>**?`1vnZ#DxdH*zL_R%IvkIF%8Gp`0g*8j3(v%xs-3T&Z2o(T>PJNG*Y)%uD-YBD1MNgC6uKZ&ya7!+^8ALf?`^Dgji5?>vXY4VtiF=Qr<0KRk0}X;leEDF1mU!S4l5N%TswPJ^PRYq2#DUdWUZW1amL|6c!>7h~wdSI3CWj7*YEH^Z*BvlAQ>ch0fvfC@{tGj587_M1TPp85j&S0RZHTX?5~OlKoMM`@$P{_M2pTRR`G9Hg~}9%<WLlhv4K;7%$M0b|=)$_F-lXYpummJ~6S*5WUc0g%pBhadFAj&z9t1JtrT!p6+YZdI1ZI0KRm?NGMHIX~s2%1NGqpQ=6oGmPv%Mj`MBY)ek_`OjJYctfev}NmRydwF)|03o6lA6!KvE<AUgN*J_xm;X=r?UW$n1+&4iKN)bc_ADs<iCpz@i3xgkC@8b&1j>Qq$vUHM^`-VZLZS4O<!^VU_qvXQ`s0W~NEZ=iWr1xm#fC&o^>h$3m7etUyYBjv+c*VD$hOx09Zt*0qD794&5+XjZasSb=(qL#QKL#7lN?Nf*NA8`v%PFK=KS`8Axki5oCMn)4qNI8F_aO;^jWhMr)#MQ@9fC8b=}x-2PMc29=Q#O>>DhC2z<HDW{#gRNRV;>OC^2W$dofzYwg(Cz5m)iU6lnO~#W;_l=<8<UG+z48Cz#0EqxkQeT8-*0CujkolEN9F+npoX{R#?Nu9;~7vMaRX3SVi|ab4bRYLxw7O4cnS0P<$R(j)0Vs@#M+=k9iia!s;~b?K-lt1Ix&1NjaWpO^7v5A%V=aLb(!HSg=)aLCCd$T*EJAQf;gd{UIw-VZkf?=m3Q`l))?U4TfYXxByu88J^2U8)veu=7bp<9N8f?zCTecadv0<15ZBF+49*CWGjd1b(R6gfC(fv59nCC5o8w6Q-+ny<TD5P^PxqG)ZYA!=;RYQ3<v-hf3;iixcwRkh9!8^&|adGf;;(RRjZ|cL5~YXbSaD4dS30Rn-88OEgkWk!?rGY9kB{ci4~mljkV#y?uLPY~9I(=6(81sthHldISSJ8pPVb6$so|N_I1m16jVAPEWZslg~*O%2x3$3!(6(>c95SmgYH*@z}~qYaS9cD8yrJp~3+hIv-s<^oo|&gCS4GLPSu+)=K(D%9IeODVoMf$RxcZf!<bOI1m-46Uz!lr^Yjjfx+AF*Y%D1R-*1Q#YHp8kw}tupmr0&SX=_X*2b4$Dz*`sC>{vA(^}cYv!7o#nB8~jWtNBFOlE%}cIk#*wuo$&Burw*Fa%VQ#p*tZ4tw})t9v0YeSb@Lohz~VF-Zd-52(12${s=@fix6JJc~<jV=bG;Vk(kiEHpJ>XzKs#>Bon^GTGWTH|?O7@w*?9v-@uKMwdZ;c-MFFg0e(rAcLTIAq^nkaZspiWNFJ95rrboPUN8p6=9T$&?HNl`im>h9QPZ;{$(~6fY4N>SorKH_i&Si!Sfn@HuiJ@lk}kDfK^1TP%aW9SXIv4&Q9GYttF}nZ&zdmmEcg$O*!R7;k<j?E<~ffp!6PRlO1kD^nN>uWT=W4!OlGwXF!EuBS*+TT(k%ip>c)2Hr9A&lQkC0V9qMyg6T$$qlfpQ1?@uolKR}-NuxR2aE~vnlMweKhLaylXL6eEI>N;>EHMn;8k`WD$<Yh?a;IahUR)lylz5yqYQAA-)kqi@h0_XXXCae7kW%tCer}2(h3^!H$J~#BoL)$=R>md28n4Gf3Tvgv^$bEJd4JzcNpWme6%D$OwkXY?D@!{L^H)sUdbDebG)csO!HS+_qJTM*0ekp@p&zOojgNTB7H(%3l2RsFcNs-Ne18t&#L@Y9k3+`$<e{~eddP3>!e0w9(C+_=?ULgtyb5z+z84znXsjhucs@lD`)(5+ei{E*cYAqVc+x{V;OsLQ4+w48S~6@3>RyxiniBn^LG~)aJ`aL2X$Nu7_vJdaHRMNwUZxNdp_D3p?NjIG^^Op&1v1gO5+=av(hP{tb5NEb!E~A36@rzb9KPQ(a?t&W@xn$-<4IPNBT8YziZ#4?{6~@%Gf8Q_!Zz$Ujcr%<ImJdez;2gMHt)YJ&da;j*{kW*J3zM3)dGs|viJ$QQD8<MAKw6x+=_!xm+%J&^|yQM-b<N-<C@YgVbN{>OS3&-@#j*b>||neIyh)?-s){!m@AMO5LzN5W_A0tGebWovnqbt61-WKQf_DFlH+V=nBJg6dqFa*__;-bP!@XuTi69AdfwP9Kiw!Gl0R4p_hsl1HjPj%2gDq6(cg9)yj89H;*b#1m|8y{kr+OKnQt%3tgNZyck67sznL)TXBrMt_@_Z!1?bUUsE<YY<ygvL!|EDU)>ESWj^BE}RvCzZ(ulbS)niP6vDb2p4<6|l_up)I)7`QUD<W4cyRmKag0z?yabuma0DN5C7U`QeQOmSi_VRQ*E{Q!`12=?3X(^@D4&IC_kvP0YEJD<rzVK8t!PCy+Ya!6KTNQ7vx!vEo_8`(`VEIZ`PPf_XYZ#4~zsYUqONU}Obdj7JrZ7#`^<8vKcW_-D!-sOYDcdaU)e$|}0FX$1uPh=cGBp-Y#&K^1hd!B?KMI!%L~;h7r<<(tF>z*ZM_AqiT~{##P$lwL+m?J^z$p|ZfPQ9l{9UdYWN4;Y-W~GRVTXnrjm7G5fHid2A*x3iz_z9Usnaasa!8l1A2$eV<h3RE`c%Q$jR~wWRgjWkO73#7SrxMX_Y~v|-{+JyIVF_(`Q<}}L+Gigb%t{rfZa+NWYwF40FGpKW3|tzMAU}^T$5pZzn)7wBYW`s;;_|1;-M4h1bUYItANfVb7E0oTQ{L_2&nwOn!Gp5<HPJ~ypl#v)r%^jlxRY(?>d|>DIGN?kAd}C&-_!YY{t3`Ra+WIYXcl)kC{}yZ8mWBI@{7TA|cE?uhDSfKj}Hd$&x3lrne&x8#DFOA!!QyeWc8yli?9HuRqt00gFU<Ba{b4l~ftCIgcioUDMak4}?ka1p)4SL}oN2s|Y1EAwt$;Kz`DV!X1WIdjKLo2)QvS!_?ohD~wHX3D)R+0(%z0t>Wk#s1l2Z=Jt;=8Xb+xddJRaPkLSkbXYnZv|@&lW&n^bhvw=_veo%~URD3aBz)6lvm7sp74Eew+AqGqFA64JX+e)Zd7j`8+!e6v;l@<AtSP#xS&HfYjF;d?Nh-qqPViEV4YI<1VAitkqTNA4Dn+jFFZOii(RKa_uWIj7s#dyTwxrnev+zgX5TtxcfPDLwQ53O`4azhYDPweUb>^PAaYc9OYB4~pujY0nKV~x#HF8rYe-2_t&(dP^ygXVt<bB$_X3kL23MD)tbQ-`kio$m=9|jNjXqM%D^CKLT>*?W7pxzdy&bnMmN9*R!HxO3y&+*9EeX2@B(y1D{gh_poH^Zb`1E}U^C+YiM;WX~XA+G+x>LcgMc9KIpm|?#1j@zlJYxBY8bO;dN@=zN2j{1Y=d{fhjmTM|hj0`o&)KH&%h8FCa9m#f6Czmq7qCR3xS)0~|p-iURz$ozuZ13N9$b`^uR!oUTFNOLa$GTC?hTIYmZ~we@Cj<CSB#LW^;U{^8!Rol8!uLZJ7T+<_m^iVcq3&?x@fq1+BMx*_cYL+($q-6dc7G-N#Je*REkl5IX^=bU7JXK(!DshAZh6U8WD$xTE68VN=<Szd7b{n+NHN2G_C!FqZZZ_|!-ZL6Ft?kimD?35v6BiJVWnlX$tcZ!UdxY#4^kck^7;*it4_>b9AmY*`-E3B0dUGWv0%)Anm^!0Vzl*_dU3&ty?sUmD06B3R}SZt+Mm}t0zyv-u@dT6HNOtKU*>fQ;TKuApiUzi7v^90@LigI@FLUdy==Gt2f6vKkQ@oA$j&T%#888V_X-o51@}_%jcowe3@_>hXgCR`%Tm-+nlnqrj^WO1FP!g7soLiVklq$<*8G`e^DSo_580H#O$%)etgnHDFfJOP*C2H&$BB$}pVEMB1~S}04-E6YoHZBFXDH@BlB5qGTvptXi5!?P#;41)IC&WzM#Z@-oAn~?KU|yYtt7ribk}EJCN3c)^Uy*QL>DE}|Kh;yiHu#Fu^;sATpp7tVImS2G%SyWX4LsWgHybs_xp#!VYBml;vB7}Jeh0qN)<vQonEQJG)S5hW-;2mpVdfHl53*hGnF~%8@W^n69}xKEN3O9x^#qSZ~E7u;wm~le609T!6M~S=z9g7U5iz)!<WdJgu3(g6K32{TSaSN%A&6aXF3OLp6~~SZb7X8*!K4&o%VFH!;A{NtPkxIv<1kY;LK=`H}fOGx%naXKTtzHdL#rl4Ggx!UL+B55d{0p1fVPZrCO4w{pb!h2>@=sSlMR8rXHsg0?l$1_v>}%#SE@^8lExo|JEF~qFxKD)Kj$qSj>jE4;te;+I5F0ICk{{liL@X<(N@Fs?7OdG`wR?7{sc6tK%r5|3@I%PX>|6?2&AqE1N*O^Fl@y$-ZMiSqie+SlBvAFG~0#l1Pfh%YWd7mV!VRfUj?K=j><eo5lq0PWOZLD0Z<C5?2@G+6q};z_!I)pT!CEH8N@c3yZ#KmAMcBiHCLFDMn`=VZ#3=GlIiSPx)mfae%`W)uQ*cb9*Qe6E|+eR$qsO+%9!OtCxJ07jNYD%H7w#%fB(dB8Ji~2ioT3xSJ|6@c>0w$vZQ=p*UVqjD|ZHjB7a!C>a+lf_f%z@0%y5G)d900KoAE{5tjIg?fI@J5~KgKXL$O^EC&fp&t>D-${`~Q||frJ<sOIKIziZq}fGmX@`no9?;!Yd(bbm1$=xbH6xx9Pn83EvF<PzW1e$5Dsd5tyJDky3E|%)_}7ZK2eT#F*sNv##Nj!q`xG)(3Z$~ki<>|`0zRDD?-5kU=z!aA)ulB(@^)8{rEBpC2eOYYJ}TR7pau7Sh6BJ~_<9CyhbI!p>6w*fqC>OXS$~+cb-Rk{S+Vl@iJLH{2z27Mfe57gkDxtrk@J)eZ8egZi|6x73!etgoq*kQ%fsL2G-}|_-ys?o=GqVF!Im=piUi=-mZX0_ByYx#Tv~f7a#579TC*e-ozZNfhaJ@vyzMJMFQ)ul4pctPAfL;S;yXD0U*7(E3n3`)S?7ZY9W|PKfBSk?+fzS>Ao;_9`p_|fg@n!00G>%4LNJp^I4%1-x}003+=!cOTa1DV%0Z?S3&Btt{k=9f(2D^Wttyo>tN|DBZ}P`)yUDb<G?S44a41>cS*XlO;6hN=D1iwM+YSi5u;}!z%$UJXNi1-B5xI?;$@s7duz8nv8))ALh@jn(NjBl^-Mn7@l>~E?2m*d>o~NGFQ1Uri_U+M+!+OF;<&h)ANQ%dWkdgumCYL4@4IMW$*uhpQkLM0vi(f9{18uyp5SfPY?yD3kj5e2=M$NsN%SfCvL^>`~n#=A}^9s~HtrEvkM(8A{sW=KwAQD4_?_(jjbd;4%x;{{Jm@X>(x7ZdORA3x8pV>lBv^;i;9{(3!t3)_xt@X{69*#w4{RL%g3!N@}dM-$ZT@FF2G=h=y)H|w={-65_sG$VFBI0Djhw@5JJ(AkoWl13%FTWK!Qy4A8>9bAsWC$W?#3M4r@qBC8<i(mTzy!zIMIw&`$iQRp@P|y<>^BY*DqHoR7nwvS70Qp!(p$pvzs0eAD3~sb<due{;}1j>RF(?{En&&WVk?N>M*CD<+IWM<DVfpN24p^=_7b#{<B@1`pVL{C(IS~WX_0Yq4V>MPs}ww7w~ZJE2NKsnvzx<6A7jd_4?(gF5u`Zg#^gLBEt2mkM*CodW3A7lRf*pLiy1Nzb^z-Kd0JA2lo@Q6I^|2_a7Su@Um%|R4GZ!*efZ*CK{U_`0o+D~-Eeg+C{DG9!GWN62pJHSYLUJi&fG6(!eD_AmhA%l2T8ARejMNn86zV+8G%m_`$cLfOB%IarPX@IyzU(-MeeQPZPJK}EZoGz1|Wb*$s`6hF1IGvI`>fu8+Jn)Gz%><qVal&sd-oJiz8^cJrjub7>_2exdm&?(<p+t`rj#UuVUe!#;~oZZxDPKv8i{m|9lWdly!i#$<Fx(98z}lzQSUhSP^;#)b$3%Yt_7$?*g&@$qZk->zg6(7ZuMO;gi7hKFuq1bB-ECaw=*L=j%;?Ds<=*WXPZWcEhy1RpEiW&_k~pXOw9E-s=sGV~q<R<;K+|7LeQk)bbwQsybMxfKB;euYqQ>E%(z3Al?8VK*2J&XT3*la`UZTKYr*Ys{Y}Az@YSoY2;XwLE+3xhQuteN%mjuR}r3wZj<}p!<X@gpgR0<W{I@TO<9<M$VocfTA2}G=O*Wd4t4Th>(H0*MNSfGE<+0PxAdpUZyq&WIG7B;k@SN~B{T;Y?t9OiAUw9I#}*cw-dr1XEP`GZ{mCba%ml>h;M)PWPle3@)$yY~yDCqX00<S$EaQHp^iG((ou^F5i<g%86&EPL7<ZC1@g14A@<A))NTL~#0IDl;^3l=ogzP+RN7KI}#t$+8eNOLiiXYa-mhdBFO>t!4a2|~;*xAB5#%^PXn=Wz6ZdSx>j<0|22Ve&Wcb-VM8)c%Xlm0hziyy%0W!V;>Qe<M`LJ}pezobNVxylle2)}i#b{(+*38D(dFFU%_Ga23uE_+5;oO{Ch)*#w3I}yADg(J?BtnF96^uC_1dFYNIBbBQjt{SC@V!`VX0w;=K8><&<@hQd1ZPD!=xA*^}tFiro!YcMFJYXDGFP%lOtLsX3!P1pX?;Xl95cDlU;`v$YQp{DS7p~J+Hways5%d6+r>?<*1tZc>RxwtSu&cyyT~Ovf3Izb#s9tq;M!#>$0v*CBM8qb>b}(zBx*?W1gS^`;RTJzuPf<zptxPWsad>WadrYaJ!de8{4kgAd)RTntjBOZ9nT2ueRA7-zpvnS-$)m7Z8<TbMw0o?5#FhxRfM7M3Xhx2)@pW8r7_56Cw8FuKeV3}uM4}f&B{!-JMaCjW2lMgIzdPBlym4tC9*=lGHnnZvD)}KJWLSQM3i=hU5LpcuDA|W%47m5k0QnKg@KrHyrf;oiZ{O0&IUHE{GdCLa6&h0efHJP{1BIw0$ZwU{;g`-nWurQ^H2J+-cXSHhUD6V~)qi<oDXJx(*YtRB!l85a*yFA_nKE@Yav>m4as=%^5H~Ljz3R6Rvr<s$p@0Y485Mc4>&eQbYxG2(Nf+RR#!=G;bR>%>yR#AKwHT2Mhe)b(asw=}p_Q#%&@dsH-pyos6hJ{8Z(IlVedC+S@>36r!RTjr;GP8Dt7>%Jk+dH#1UjnMh?_=;N?r(IFe`o%Z;iY@dD*Og%5E3%w&Y}E$mzz(!_-G|C=pg0gD`2}*WLNHXm>)yE7X+%?aid%Ie^s@Ur?KPgQW~jhCm@gseX25(^a7h7h=178Q5f@lfjb^Sbocv(t0~1sE(!yX=2mXS_XUcMb=02e_217qoZpau8zUA8@fm;G4x{I>qIk8>%}eC7iu-nb;M2JT9+*K541LvU3V*uJMYDsjoq3Iz@&y{O09Xu;JXEq8r`;E>cA)+Xj42!;oprCKTwfTaGA>Q2vR)l(-@PmjY9Y?r-=&Lj0*~}Hb>$1K~(9Q#}LO7Wo7m(I5cAC<|_j9Qg{*dVROP2{g=XFp6KnQ_~yV-onSZ%Qb5mX3ARt0H@MqO;a3`tm#V{nJ6D$87g%nZ%7I-Gk%mMbUX>%>cCBe{#EbuMB%2Z=|A`Qb`5_4~(l<R!iKb#oHM%%;s=%)=#DCxfNT>ck7|{zrlyl;cU)BQ}4n!l&P3>8Q>B#Fk+4w4?0l*m5-PA~Tmf~TMGGJlpNGNw-FiDrOYN#IKvSk4{^g?n!xybf@ai^&{pERvLHEK~krH(+SR;;F~qUz-V;;Iar7X6#h{hV{xo!0Pp!UpO&X*3^0IR_>A=O{yn_&!p3XFNm)L2fT#b!PzD_qCtagz4Bc1$TQ*lY$NuYbPA29b4WB#Zk<T`EOyQJW88YN5BE8ALOzr0Ca-8H9dT8Jx}r{sM#b)%bvN`MP&$mW|AmhV>TvpyCg`ejmJZ!T^?77$#fVxv*%w6X)<)+07o_(QD9BqTsh$sboP4!Q`@(~)9PS;Dq8pXq}c)W;e2&W=m;ZoWZD;=sHi7ADHO_isqCaFOvP}uzyfp-9v@IP@hCDDzC0D#oD>3I%88<zuXso|uI^OtpBUVPvKA>qZ10s&H(5i<QF4M`B(;}F_`N_mgE%+C3b13}g2g!w0myaLb0wD1;!VBDVWEQWp|s)0y2GpJ4_(-tDf=*-pmdE><Tzd{hJ!A%Nk|Swwn<2UGyyDFrDM0#mZ@K59qPcIG*}KMW3Uy1n{J3BS25EqLsPIK1k>#M<GhvOllQC`vmMi=(Y2Xc&eg}J@_%d*Z(;OXvA(G=@SR+_b;+qGI$B3abngF#aoeYXx9OC70Hne<OxJ*I%PgDP0G&bn-Mj=C9KY@o4+ZzjTypJ)VPhA^$YJ9u@E0%a9H*XQv9;&B9MyV@ILhN2vzwXz;<cqt*foc4$xj1{m@l2O!1X5e{zP1!BdaWi*eU|0v+12tPoOyBxz!9x8V@*(_}D$=Asd~i!%_PwhS%%BZBhgo{+4spZvuIv3~#k{GG-(Uq;9cadHWt2!1M6yGMcL#sXKzLFj`ItjQ@^hVu=^$Yu_+#uYjd6VyLlHv1R^&G$<@7;eQ|t*UfnuS&5yrCK?*E_d@@lL7Q&KJCp67r@iV9V$X6}AeqtiVra4&CItnB!G+)i<oveb@o3P~G|`VxwBR~i8BTk$Xc!ChDVty;yjz#o7_ZUJTS|Mcq`}D!<Mc?gTjrhiUZM81kfaSCwA`*dXcr7eXBf?wbL2;RFz?)U{1gQubWiCj;<}{WPeGuvhtl5zbi6Y$X#3~Khgm$uY#frO5dMN6D9$YS>X5!w!F?tTON9>exj|Sz%u3va!FlSmWVfOeWS<5`7Dnqu#Q`>;#lFRs?N1Pyapvd8ZGgEYvWnZ;ebgBpPfETx8<$th0Prg&Ia-SU#ghE0O5PKpF-q2RLsN>N5HmVtQ%DpGLQilHv5thhdS~*SX|hTpdqMPBj9!`Je=FJuw&iMVnXpemCQ0iv=VmBh<!GkKci&G4`#kgS9xn-^&If7vEa;E{Qa96za)-&F5g1B7v|Vc*v+ATs*YVvegYrp7=8eA$p+HZmYy`<0%*xYulqa1u-Bg8%&Cr}m#Sv<BvC)v~+Wpv|f*c}VGiy!YaoUvt<<h&Fq96hsP0=E=i3shc@D|!}7R}P**y+%D*=8=o6j<rRF2=S-pLrHRwPrMmimG%<cQbN75^ggkxdEU6izU7d{)Jh9mPEtwE18cO9WIt$L*;&=T`s2=TT_m7KP%HBQ#4s}Ye<@y&MPx_rsN5OBkIPVPoBiOO>)w9wNTH!K?=S^x7Yt{0UnzVLTZo*OKlJX6X*LgBPSsK4tP*+6yxO1P*Rixr_>Q5*{JxQ*K8z7ahy0e0}g?OQ@71RA5{3pCUJ@=e9hk-1-rloLF%2Xng+rN#efs|gBWpoLJH2RNP3apms*s-Ab5~R>B%v_#DjB&26S7G?SaxmnUz^q!7+BodNm9ueOHKwm5gtaP#cGtl1o1%$af^&)Mda0k6awt0fHJvMC;F0zPSfIV&7QvCWLlFJWu$3`jpsILKAChkj`sgp^<ef)}Hl~_nJAG#uWknZIho~t6k?I;R$chnvdrv=px-WWAF4v4YEUu?Wc(3@7>ExfMR41u7?MF^b6THrNdhPLNSy@bZQBmp&fqu*>XV;ISH<ipmocZMY|S&glme>lvK)-j3Wu^D~zNe12LAta09z}J~1wv(|j8&PQk=!y>*X5wuIa)|ElIutuSIER%Uj<Gt*~#GzI3}_}Yk9(X*<SX?drat4lzM2ZLawv~hQ8q-Y*A9wN{~5DqG{0&DFoHKfyMws#tyUf5Cptq_Db_0fg)t?^rpn|G!0^d%L;JfNymGAg4>B&A5*WHAM%rTW#=l4V9TE#Lu#s(5EAW*ds>zL$O$5&|NSssqMabyjf5b%_i>Ra}J>nEZ0<5(T|G0e`{f)h-9h*~7q;c`!bgWsL$G0-V-?<(h;@jLG-w_+Xd=J2rU1_)uO@EGL?LTWI}*Wgp+1LQ(N{<2mXf))GzQH(SGe&QsUJ;<;pz51D^lu>@V&b6K^Bvrz_~w9v~sbJo9@;2f_oFBs>Rgd7nC@$bzpyU2w+t7C@SBIcl2iHq>DvQ}Dl&UP4(1#Z&qhp_R3W0(p#)CXV!jRT<ROJ)7{t@;emP13Lb`4E@qb^=rDU0qdfpaSz$PK?xwoT<NQI|wl>e)xUwaon9X17M~$<Rh7qcaFjDyjd71DN2`<*g7GXZB0}h*PoxzVIvUTML%0|GA~Xv0VpF$Xh0+r<h{G6aq8yM4sn!WU#Cm5S90Wx9LdiTM+sIaO$l!Qg@OsRT;($v$Zptzt9kVZ!$kqfZ)E2?2N36>LXz?(184yLtoU;-ylgD9eaI?%DRTb?@xvWLP%B2Or|AobaCW7`!^7^Wqk|GmEtueT67Zv(H(y>EQZ0}lJJeJ=wO&)qrcQ=&LeK&-9XWeU8qOK#B6rmDg5o=us0D;Km1V#jXD!&&6H~=9J5du$iP@z}I}r5O+AS6KdwDxADck_Xk#+nofWFAsd<2%MOM9$=PE$t+6{!HxG=poly0wn0XM{B`T4Plaox1IE%H6l;yFr*Fr+mG~<pz^cx$3iM_P9Y>^x4eoI>6;@31W1JdM)fQ>I{Epu_fWXQZ4Saj3HO&wT<_3+Fr9mJ3UKEt7dnfzDS%K6?!I_j$}BlS3uJ$e)bjP#89%(D?DGI_B3lGbf!(~D;MEyL`pR#SFrN7crYIsJE^={|G+N}r?`cR3q+*jvMQ_|cZp(<Ofw)!UdLVoNv}*Yu7xd$07+(4GKhiXpI*DpBK?SQ=tXwDIaClMON-Q~CsyPmsRgC9>i`m+Q7nqwRn@gw3=iD{yA-c?A6vPH8<5+7b=fk{{d^Wk3GbA|r)Ubl`qxVbACN2*j-)UYfYlzy$b>JUsm?JTYwqB)L}q;Z)83;sQKsOht8+l?$<95<K%yl?)FOTg2_%oztl3M`xrqcNB2@|*!-zyZe6xRcoR);C1;qr|9_@H)I&^fsHmSy0COJ_Sh>Dk0UF-GiloZid4DWZyS4tB_;ykM9M0uz-u2^*v(}D7WoPVtd?)irpqR1H134lgX?5q5qIJ8c^;Q)nY{1Ra1&IPuOTbQwbG)4Cim<0Mxn&@vuKG#x%1g6YEm)egJe84n047T%B9y}(BE}(f3NkCk}jf$K=8q~r#Xr659vAgGtHChQ0+Z1t>hAY<v4&(M2&7Z&+9Ya{PL=Nq;)ko$mM0TS9&lQyyN8cFE2twXi$LGRcweu3#DiAoCUImcSZa`vH(*h(aGZ(PbwYqK{zQC5S2NYcq$_3|{yD7>~U{x?j5fHY|bhG2y&!I{|%CVv|aoZ%Ah!J^As$|8<Z;fywyW+qC)M5M}C=;+`8LpY4DNjQG+p)?d^5Q^D(Aa-WIJNjMWqabemnV(Z$82t#f?I<!k)UI?e~Lh(WN0FeZt<6Py~2Ltan^9XJ2Bm_agt_DE+?cWlrh0Z3z2NjwlsSZ(tRvI@ksk0eD?@op4p1Xj4QzzUTQBBu*S+q=i>B5J!(Zi7p_Nxl<6EGW0#Ztx<CKJWO!^+0Qg*rK&Fi=ZBP?#c1fV=+h)~(ej9f$Ow`k8cS8exB4~Qs$Qr$jmZbCX9q%5a_z-IM)F`%f+ayj9ez6?}c3QO&nuhk-=jE#WL;8gD%&}UuU{<3a>G!R77c4}rVn7cT{^|}@xBpQDq*z>(;g}x$_BPZbF`2!vk64V^kW~7mmEu<|Y+yE+ZImsy)V8|e+xgnG;{Vv{@KKITs_b9JpJ4mb1cc9AY85QwTgz(bqTV<g2nbUOx#9cmz#3KZ4hR4bG2LzV)+8I|%(Sg%O{~59XgrPH`nKO9Q`t8F>Sto{1+1@Q5TJl?u|Mh+@76y9Cwdi6Lw|N_NRwoMod!b&^t;2oXh2OPKFaWTS<j?-c$MbHQAj32*(wq`aLFnj8cj3anEwC-@ZNc{U}GO1cijuxnJQN{Ud2qKpEI4EOz*9pdjU;IpOb=L(7&AW*ueXTw9W-zlZI=cb6<A>Bk-u<3%(&vy#YLRcFfKKiUg;!;_0TBx>b<tKW(s114~}@NErE<Vpy+cLiAbevr5R=^~QL$N+~H&PHE0-SW+cE=oRi$A23^EmbLW~aaKO32P$>l#Usz%Ea*YaQPUN`sGp=&j~09);YUfJ*`BrtrCy*!NC>-@F!c0n-eWYcSX#OI^X>h{77JXgcPMSd>Ve9Dbm#EYKmNQ*8=?QcHTVu?zkX&}`uv}+3aE!bcErxQLF9Mm=Z>*GR*tB!z?@n_@|dfqOi8zfMMR^T`<G^!UykvJ(PdicUa(U4!MA};GB5Q4MUOkQG}^1t2seW{JKT3%GWLI&(Rv_MN$8VY5+Pc*q9HU0L5|6AQ+55}>9xJU%PwCs+mHuuXbU+K_2Kz|RIXnsOtVA`X$Z+=9qG1&4=6TE8L`zR3F&YRS};cpEcS-L2m{L@vLrLrfj6(GDjJ=?O<1VFoawN%OvaH}Id$rqgozBl<^gUOd{Snxkp+vlI!cw5z+)qYx+cA1ya()rcv9V6ROKiW@Mrb#I*G(`hujw6%R)r&rLsbXQ`;ppno-pnw1@+rZa9SSOvCz|Stff#pn%sHe8c~tbzIR5EsP2277S2H9%+Rt*B<x;vL?2O<dur>IdP0@o^CU~Wwi1;qoUTIc!nxrEF6_^(r1X>6KsakNui>{c|!r;ZLD|0-4_+hGdM<qW%-eiWhIxUgvo+!&;pPlC(x6A9#SuG9lkklSi$zO;sLS2|7wfQyP$^$5N_Ce(FXkn5Z^J~#+;jFBt9tI6YXVy-`xTsDXOGi;gq>bsGjpGPf5vL7Px%Lc_*YV6dKd(qMRs0CEL5MpmA%suS=);M@$l$SvN*Qcg7gz57G{qs*OccfW;cC_AxRNo!o9Y5O>uZ#au9*Cu8|Y&5d3FNd+nEY6|#6)F&gcq7QO~luZ&QBRb8${Wf&Tp)ZlfR<-&hk2B5R85u_cEj2euDTBGYV(W}a8x!%gnBPaJRl<N^vEA644f?=}lFJ`;qb88u&sy1!k(3$12#GA$k->ZS&?xQsj-)@JLvxah9s()BBDPt3Otj>w8uJIE>pz5`C+9FxOO3IuA1rq469$so+OR!XrSi^ctl(ZL_=O`%HDLY?!yb-vZ}dh}1CPkQF#hl2WQF01Xa*wMirz$$7@W|VGl~xMV6F@-e;}ybTyvZtX9kyAkk1~mt&8fB@g$i%_AuYvjfjWr!<}A)ps!tBYgl1B(^sa%j4-hs*d+TVUk1Lz00C1_TXSX+>HtY7h7(akblVQ_b0}*JR#QAMT-p)uP<DmeBlxr`%HJFl4FO^<iaf`N6g=v;Xl;@#K@5ZtoJP)}Oj&SF5_pfOFghOtql=;T*#V~8YvPEN-j)RC9!*(Vd#5Ksv^ZnH%_$F2r3WJk;O6Ap*`PH%f@)~cypF3N1|#oDmi}AgAyay_bY->|$cH^CRJi@b?)u6LpHbr|F4nXnT9daZ%fid#gFFx595^;(^KGBgcQa0P7n;)bmwiL~5Jz`IE{7UUwS@mXq@)tBL+Zj)wH!Xw%4kU$`TfuhCAMx2hbXy~w4PVXTAwR;oP&oJ5<LFqVe)HpmT8@Z2;aoQk%dNUXpmUpRJW^#b&)K(lt$&7hk)db3XYxO_g6!xOimjZ)^X)8$%%|9s~u97eEg5%tK8fk_Zrh%<B=3eN^n!mLKAW}9BSmw(_AXd#l(0&%Hq26^ZF$-(#%0)S%I}y$LUQSinaTtxfg0?z!|)ZW$b>y&Z1!YRJ^64s63i%N%1bTsHiR?DrV$-iy!|<;il4!$c2Ff2pMcqHrzTdodr%9(!MQ?&x*5YddT@ep=lRio7xdY8BSE9Rg130A*6@v%zXi=JRkkUGdbm6=S|#1L?tK5X1v}JZjIKni?|0hVVk7LPKeepXAyXj6jnH_ogdl6?n{eVnue2-6vLz`kV@dt$q{`ZGF~%$cl@|q7jq*H3ljLr32%iEmZ~=8`1%I83BHtqN&%xAvnZAk+sgw4vy5@7o~03=r#F0%NeJ=QaU8E=phvt8Fi&aX`^C>X;ZY6SnQ_8M7D`)z6YapMih7j8NGa!XnVJvd&Uo1l3X{&j*ku(VDihMt5#2WuLIykevcgPOck!p|rsujqitxeURw2tM^lTe)oCf8HRiBgYsX0U59KqolIU%vDfgFt<c<QKLk;XBu=Hi5}>JB3k2uUDk^GJN`HKR=0P+rq5YD`aB@W1HpDlB<c^3dUBAgIV<IZa~B3D@(%0?9PqBhxmBHe}^cQ4FKJ0*EY{eGx*EhKz_<UFxFDARC$gP9<P7HH@Wi?CSYHCXQ0C_%ywfNff@3R|6s~ZDchWB2lkvgM@_UF27GlPE0pXE(h}IXfq<kqtnI9&C3+>!nd(m!~@}QcOfU#=So+t`xx$SlBZ3R>AaI%*O8v@nGP>q`XxejDgcRq50z-UPUwLlGK_k6qb<w0&rLFPS~@!rq>$;&LLQRma+qoqh;jSk1$=bQR?qFtIB#DS`%qYB{^1>zG3u>>ZmZhRUa~{2q5>BtBoPfksCi0ukwY!Y<tok?Eu=J~O`rU{y%Dta9xDS`y$2SJXog}6v`nK3Occ*;DPS?uNV=xk5(2#?)jBgSvILSZnY?Oj$>DGUTpsc2?O3{f%5E0w6k_*WI^nM^|Fo;YnO#!pkdhK&{AJWSmkeZ?-0=qzI~ODRhn#zZ#{Pigq&7*xnQ7#rGWM;pJ@yAk>Oqru@Vy|}L(qb|u~e+pn!!uiw&~Kn0TGR=i~i-^(E@-2Dcj0Ns%EX-Cze$*S>H&Nd;mcLyXH;KkmZ37#gkqGH5?`Vbh1R}0JH5QzL6eF53@P*5RimnR0~mEHkJ|0J2|#p2s{IcZ=Jk?hZ8=#g(cY2I4ACWdqXi>24#XGE^j>Uo!n(gy4p3HK9qm}2=)a0dZmV61g1cg+hT!rB<zcx1ur!6jcgsWNDAuiNQdEM7sCU<^)~5{f!cX^Pjgg>acHX3R<<VPKE5l1m;y_}(p=_!l{}-10&MAxWoz)vHL3Y8kdf*X1|}7rw_&S@nnSvyYE0AyxnJPP<K-GtKXe(Bayw5hQkwNxqMz*!9}0$@z%e($lnFq_)tM%Ggd}GIiD>gH|CkYLk4D02ClvmU@|{C0ATU?o#OCY(7of_vXde>0(&-x`(;LYXnkT$Gssg<&Ze3%WHPJSsMGrB6(c7R~tYlu;_=Of!Hp~^<rmVd%mwM2g0yO47-xQX{cN2m+92ZHh*w?GOG5KEs*QsbXC5E>j+=XGW6*8FGVS{)7TD$8tQso{JWsPPC9-^3cDymxJra&kwhe}`;D%+!u5%jbslkGsVJ@&{9-jvXT(_70kC8~Eyp$V#I*<31<a5J|tTu~(UNVQ6G_3?-x74=Bo&h~wcw8T*<2*4p6r+2VbK!T_cDfk?tAdtq%IQHrF_$Y&{nCo|2*`dzW8-)SS#vzh8XuMu1EYyr;v`%T0c+>{U<ux-?iqe@c;TxM6y8{(UzS%HVExeY^eLDbwLoSjW{hzlcXv24MH}{e5k(H!l7R%CC`+!eHqy@JYI1Z_`PkN4i0%B&}xKDiwh1smqAr(RyLA|2z9ml1Nu^nteukQmi0Ixj5hD99AoCb>z)#UKW(-qAee5rrT4Md-M66Eu@PA-3zG>9H57#B<{y=&_GZd=HDfA0h!AUzAOI1_w3U2p(&#$gUK5Fo*uni&eo;N2ok^gh+Du?3e8i9Oz_Lz^#E07nElZ2Mi97N!k_h0?-r$vPh7mqL?dFy7tM{q;pTkI%ldwbAg=3up4~C-(I)>0byWmrW>D;e=9l%q0MDr!TnnM$4ISvjF+op+HV`__xh&twl;^$js?5mp|aU@<m@Ggx)pAOHVnw<Ua`*lRHIw%^<IRm;y2lfe|mRTEyv490`-WAh<8&^?1BO4y}%V)Y*fqOc3IH)r$c%C6mucN;Haq_m+jEv+o9zG%I9;Y%4bClZbUxJ*g(3(;M=vfXhxvlv*udzrJOG{+6S1KUF2Jf*U6!2u7(kpmrhp5b?Q8UUVmF$SD~HQP$5zRgkG~b349xoT}j4z@QB=iN(;!<t013aJIgvEL1i329L(4K|#rlj0k&B!(C_0>AbUIX|EcO6!45)?*a<dB?7!r^3v5H?%fbN3;~q=+wE|XEy>X56+*{EjR_HgHVmfDaty>`_`o68&FD|I=?$RYr%;A<!ONHs{}+Khl>gs8#&><PuPqbOh@cQ$uG8E~e=OLTl`z+|*5Q<v-a`<-n<3LfG<ysAtLn&3c0uARagRoB1U4q(I&Fe)&!x~aSjO;0GN}+`;{;4Wq;7?wA#^E;gvtB(7J2MZBEv8^7k=c$fEZf+h0<iK+@I0KT$j}cm~}BJNi1r^F0KYxghoT@@P0D|CX;!A)8mtud&!x^AP6_Df^i`-A;8Imqk)0NLE-n9Xz&t&aYN3!-9@QPsiTPKKdfxqXjEKceR&|0?XkiQP%}t9Ce`p~4MYPee2kr`TCdThF?=0AaKGJNR%o&3G@9e5y4e$LSUf2LhFUw1%dA9fl25-LG!8=F;H$zFCR-j%cQApE4aWjne16LH<^}p_$(+^WoRpgAX5jc8)0sP*Za*?Olz6N-$@bGUo$0t;HZSBpTSUV=`#L~-)s~ogfTQpB!8i>hp1qn=4@PrYehL8&CO?e)CNQVPaSAXWI6G)afq~;G=rt=-A<gw7An6^oR*<_27QoC&Ty+plJ|rFfSm(lirQCR!pFxU0x_J$^AdRu<hXY{OLy{6khYEUIst_A#TY}^gyK5t6Z%ZN{&$lI%W^dbIDMA}aM|WHN9H+x=CgNUtN%qzk9afzyMx}STH3-nBgg5&j-v(EDfVz%rQNGGG$;Etiq1|B-BkTWMrz5r1jJ$vD*X7v=@+KIa6?Xu|sIaEuq5d8VZ2B(tjfh5u=(_}xV}G#Zb@|7xFlwyhs0yna#^Yzg2*y@2n>7n5=t>Xw0`qNdA!>6%O$JNda;I+9=ENG}j%{iGrvz4fu4LY!!_msvChKE+3;5sm4mgYs>0daBx5zFeq9j$^(QGRAYA~EnlH}D$0qDw71xH{C6rtb6EBRgVDhSdY7D3Be&|b`Y_V5fnnYGT9o$AJG!&tECNgrxOZ4ZPP&%H3|)=ssWJt>{&Wqd+3x^lcOkwIGZ&4Wep&?kFUOT0L}Ev=+}I`Kv_rsBaKu&#`*O*B(s)K!0SjE*JoT`2dvM2s1_dFdzZRE2z#9Xh+>soh!Lqm&ZDl4v$f3-tyK_C?mA$s^(eNnF4|e)_q@BIk_djZVuC5Dc#JscUxM<FYo{EJ84m4_$$?dYXz9NAlD%V8Pb-#cdIVKR-;0uA*Y4E?;Vg?_t#aBr}>V2tAc$C&d!fS;iO}0%Kir3e@3CD^;mzdBL*fR?qoZPE=a*6IBPWcn+(c?rB`v%W#((wj0zu-s3Y?YB9#3{_B<chTSWL5avp&+*KFVh%8~s!{nWXoH<@Lm`6lem#X0<R{G&(UkNWHgVz`!Bcf&yMANmXZIfW?rwg7R#P{neOTyAo)^jepDU{f?=H!7UqzhrsLscA7Cm$u4LqKfvqYSA?FVzO3d@sxA7e&$GeIF-cmyh;l(-;>(7u?H2b)Lg=anu^u4aK-3X|=eP(wU7Xt`YqOagAg+Q*b35fos$SaCJT+NCnG6u4e0xpU7pZQbQ3c<?p!htH0!VF9zzer*J=m%Tz$2UiPXTkK`q730E)W5uC!RIn}Kx?s#xQgHi;PObg(tXy8mdY?thr{no-X-GAT%vmghAB^gp6MM_58j?sB<Ce~oD1O)$>m9ohcL_74d1*G>=Px!;76F`I(V;OGUKTzc@diPklxV85VHrSb~c6e$~g5nxqV2T0`d87DQ3Hz>5@eXMw><<h08T0Sqf>FGRsYkLg32J!=z_P!yT8PQd_8vS`zHcl%-tz#N`*|@JNF!BqB&aE-ek=Ixr9(*1p`UXYwgfw0InwxP{{RYs0k{6CKIpXP7=afcSX|s^VaI(OHsbTyfrOJZv4ebQH|;Nr_^N1awKZ&$|Ase$^d~fS7s$w~<!dvcqxXqY4;gbN-nPWW@F;;;Gz-JsKXv`iqjd4NM`#YkKM@m0F2L1nLz|sqMowGU8REF65>(T_zo`pJn0G5`KLf}XG&yz1k|{Fv>Y+du+T6v5X0@qDit}CPIZc^75=g+Ipl@7JUndIAOVgHSr9uGmeuod$;0AZpPM$^<uGMcdgr)<Q!ZS^1G?;xN?q+!gewqN0<v=tRZfp>jWOcMp0>e)|WIjBwg-)3g9p5COHwS#5JNmMlIGDUbn{ac0FV|f8ir9~bK}~*PVEC!Q8=?nhbaE)P>muKYrR3xO(&G_MAx3JJ9Re@&{S$yz=&SH#FRWxe9k%6wxEq6u5=h3y5LP}xhk}hsMWY_F7*#=Y3Cx60c-!p7Eo$co@qL{xh)}2m2QE?Ug*n?ec=C<HyEh~70C$&!n1Uc_pC}oCcVqkz4NP#n`68r;>OA4pQIVvw#B~V7B`icV65ok6cwW$DUDaB>&D09DebBT{%`J;XoxUT=0`t=&PHj*%xE==Da*Vmg$YSf62NVt^Ee=&ex7;Lwh~Ps*qCv#u2m-&+=}{OU=@|8eR9w(WDvSI<Vt)AOP-i0-4^k!6eBX|3A%^(bvfv3GxSOc6rd72I?@(h4E}HKWOVcV566NjC`MhfF%mY6{gVAry6E^&k9W*^J>Lbx58zz6Ye*1f=ca6~m4Uuyun8@FY_6{Ko{=Tmcs-y+qXCV5iS;m%$ErOTPiKWqT)$OA=z@Y53jfukumL&wN!X6Q<j@R1ee=PB;X%qDoPl4+$E|sOF)UC^(E0iQ@R|!Mo!<37My8{%XKm@D>8}IkCDZBm3kivWzuN>QZ$lj2#rt&W*$BRk0NB^{QcH^lyk#P7n(Vlm<@{L%#h}^0vKeZUM5XK&H=;3@hB$8XU(VT>@yt}JnU`i2)I_aou;Ua-rUh4z$u6n6Mx6dhVu2`YE=ooQAaSDX`43vMNV6|tg>DU2p^A5VM6-k4TMNgT1yles3?y#v~06AZc_(({)_rT(~-)ZG2m&)j3X~_WgN?k(L3t5bnwjtWiOm=yW&{h=+U~9|rA7EmkOf5}+P|yh8RZ#71p%0hj<$)V^!|*T*B66eYKN{q*WP^!UVxezQ10AUNdWVh?#m~~UQx0j9Om|3Fn^f;IKUCP!eR2)=?qW$W`QcRDl|gN8OM^Vqe#}3(+Oim^xzob!>8|p5UpaAlzh<ug`0s9-?qN;SqM7#{nlD3)?1qi^kXH*0g@b5!^x|Cn?#jZjiKV#s0&^l~P_=cbu1K#@n42@t)CPhh-^@?+nD5c9Hi0dG;63DS<mQ&iY4w&|6Sx=vtbe8QLt%OJd$`12$ck9AXPsWi#d?#{H$0nBUbA#M3fd48YnGNN*IN<vR~a<8G~~hCfYqo~d{4b6G{Fo{wTQnQf{h>4)397ycp@-(Xz1qf@Oyt<aW%zi`6C!kmtg%7E2utmFH@zPMDGrg&((%hjV>*i8bdy~!}a`4M1@X{B8~?F%)%anYAlep3o1(!<YavwI$%P#HW>*6KCKCy2fTsD6iCMjygk^?{_VaIp9JZ9Q*yckL1po`b!<Ymn{HKdg*kvjRHFb4Z4+|Mm_zlnCXYft=4`=#8P!l%62|k9kQ*R|QVng?9sPfd7YN?a{KzHm8Kc{^E72GtxTK@WbT9gW_JgCFNKw*NjX4&lP4Gcw@1ht$k-=;3-9|{$N#<TQxF+UStdYr`%OT_Fm!41+<5;3C(ZD(t`OVRJ_Yj@fq|u>%C6VSaNO9~TK8n|<X|^=xvLpP`0W*1lTN|Q2jvt#U8Rc62nv+b$GeC)*fk_+e0|!my%deUsICe8tgju<<Y(ziiQ~+xx=)pvN1h=1%{r|@tAPeqoN#yI5eCQuQFp1h%$s|g@Orp{r132{78jPzZBih4MMy%c%$0VXYrGG<?iNELOM>c?_!%JUkI#}*=Su%n%=FzW#y_cG&w~>^;vD2RqGj&!+bg3B=+45ixe}GGL{e2OUyLw=<##rdQG#Q>4X4&nlM~9D-XRtQDFM)*_8+S$#v&+RD;?CG@4kG|ZU<`i=s|Z&+uwgreUn1J7Io!Tz*y`f(nv_vIUlJ`HvChby#Rs3~{9OckOBrk|#>zLx5p8sYH!~w<sW_pgQ4WbbP#X*#?aew`f_$cDM0nSXz&3JRCL{5DloNVZ!TS3`^Kg4iB91F<Rw=7?T`azzed;FM%F8?TJCZedwjp<1yQtWYl>uq40CXiMp>b$*hfum@Y2Sd5G)+%YADZS(JI(<k@h|naUEh;uT45DXa!<`p0GQ)y_q4sc<4Alt70Mtda66(sa%=K{##_E18ihJ(Mt<9F6b>dQ-}F$v4?JU_-N?wqTy=SVC)mM{!f7vqe8D|rnTpREbxkY%zAgB;Fh6sj3cU$7EsIJ^0fNWfh{svfgh9Yhv0kT9ZO%a@)a!9nF+pHSqT+T_s<iB-J)d@3JynE3pHo+mKLl?o=q9Btl@uCe18$BNsgbcg{6e}*(ShkNT*E&`H;Or*m8JB$eqeRLkA>QZN7*W(HX8H>*>oyIW7{(c$W6^jY)V8o9-nxKKy23gwsL1(Qcn7Y_=-v8&$Tvx+^VUp*~8r|#tmY!2Pt4mkPejnkv>F+xDc-Nv*xV?7ha7&PdB+_)A25|W(%<jrmK1+bSjhjFXIU+7pw>!$%TwloN=o%v<aWW5zAHZ%856=cb1f|DB!$_euR_D8{f(XoM!{qgIHc8)F8CZ0Q6k*dkS^gSIrVvMVE5%dosLyp9!U!Zc1ZD-)ARKm4Q)n1POMeR-~SA`Ya91Ddju23Qu#s<r<`_RXLHy91NiR^<5{nv0bod)LUL_`V09Yu@9h=7U<;`q=T!8Z74FU$Tt6i^ah6XD%DB6`v1|O^}*LbX(2=_aqfT{MLfw}8RQt=Y^_X<R_qc2E|(p?_de>VTAv7%g-lDhGX%L)eD_az<3>^LjR&XQ^`-ZIAP*D$Rg$}iW=9n`xQYbX?HW+t%0i{ps89pTx1IK3kLv6qs*`&nsea&Nnt_W!Cf;BzN6N#+fEHn=IiMVR{MDui>iWs$faes7h6+QrG?6<GH>Xil4bz|-;^u`nL?Ln-9pSeC#r0-)H=rz<IYR{g{g-dNqN)WU07FLk!~_}JBm1^9S{7H1a4<$h9QmtD1eEKmMWLk1G*FPCNnQ!Ptaw0dI!$gY@GK{t6ie^d<~2A<yGnDKkpM52{(bZ#G4UqjA8}A_zpb2*%^xVtS7xG4H-iT1_*QHVbSnm*M76-Khu<+G@4xtSAtISC+`Zlz?i0%jFE*k>2}t0jrZ=Ev&5aLV!ea9InS2Vdj7X*T6(Dj;%4m4z{eOtOJF~vI$dG;3O3QQ&ZVDL9Q>V2`8M`&hve7EDZ0^$$mEql^4Dc$E7*Uoy=;^rOJ8Fd>jW`W|g{3j7(>^Eof<ZvHGAub&DhCdsmlu*bm<;q!sRhBIHTBlzr3oP)1Y}6gin9QB;8#8>3gt<5fWh9wpZ||B5QfW}{hnB7W?W-O8q9g9Ahy3;hRL-P)46=Slpi#lTgarDXWHf|rV<WdsM2Y@h40BWVtwcdvvF$V=D$Z*`IZ|7(kF@pm`T=?3}>Fcs170doFG)N%9p2$nmt~qSpI8}TMa=l_Jw9Xjt^3mXtpcvx0`zZIf4syoBUpomMP7+ni*R*0pIps0EOWZt(b-$`B@3OA21`=?=@4U%lgieqq-N!LKWYxi$-ra=K>=H>JFDR@En6a5`d7RNodz>(}5W<sLnE1sq=2)>6e=1g)qX-_e-0#n3MnAUW|*%AWkVE5Vn(vRB0_?4adx+h7bnev)D;!Li;#Kgizdjt5j*d^G%o5u>M#w!HI+gV5Sk@*!}otVhubIUs*%#8Zo;RL7DP*$~jK0RjrGfjz9eRwvJ=z970k-hW+zfg|fH;+iF$5M~x)Y1omv-oMFN8`NT2)X+h+UM(R?ifVcp#*@K2iZh7PVKy}Sc_X|N>3{D)`F0IbD2f8Cse`UidHx@=Nt=dE}QTLh)+z@rOrV6OO`kcLzyRA23()At!S!hjqhBqTEjO*BL4U_<vp9SJ$R39@^sKxN~7n-w=9!Pe<$*v<^T#zLc4b{sXXm)Z4*gsRil8Fc5RKmKNsFFBzngX{+wvhY1cZO>lMZxv*)UBlEB5N`P6l|fywc0**c<EqNmA?Dlu7AdHl6NNOqCp}n<l&`r!R{QRG&GvvQ6UEtNk+-1K$x##^Dhop7lK7a{?8Vu#6?ye>?2}0oS-@YH3?+F7RC{HID2Vj4IEBBsz!AfnYN!_X9Ygr1v!QE1MK4^aS%F4iU@BlC&7svdv8>ex7b;xNs%=bu+59fN4y4)#RUgJ&$Lc6?6$s?!>OsEuyxJW<non`psfof7F|Gne558q_!|eKW0z3O$nhe)i>oDt0sxALdE(qyZxk}tHA;v7z0SX!1}4I{ANe+NldETpSU}<*#Z+EE0{YU7d<<UeH|aZL|IMGLnaB@FxVgw+2t@B^Zn)?aQWTrxlOg4xGzUN4R_8^>SfW9tvxNfce&*K@28Z}Ln}6mO$WplbwN0U7#Y3${`4W@<S#_G}7t++;O;beMbnCC=kvDfAnEbNe$4B=BG+vTsT@CE;paeQq126v@xFyKUMDMJLY0opf46?@SoBdZB!c_oS(Uoj;`_?=4_HAf@MOJ3<?QRE6X!UHXn86!?LmblInGSOZDHlW)@4VVMu#mcg7czk){KfsA2(iE!i2QCf=?RW7-`h|-qMkdSyq1J4$9jTM*qOTqVqreC^eWdA6|-q15CB={ti4?TLDk9Yle~;)a2ERx97z73+Lxkaagr;>#`I74Gljg`NS(7p(WYpvug)rJ{mQzot)pVGLKVhB%<oS$P8jtI6&Z0F)V4;I|1rG~gtq{uL&zrpp^GaS?vx4D5_<9w$k(Kv%Z@mv30_*jNGC^V2g!Q_n_+@GCkN8Af~T1uCH0!ObwMV(ag1c*ed2Ey#z*v6`ve<H^xry#1u79rdSdNhw5J?AHp=VwH8PG-Fd;Ql79A9@rv%QENf}cRliZX9)>%plz}SQW0Ln)G(I|B49vdd!v7@nKk+C<d1oMiK3Y9xG6cP5H0?IzbVOCX)4SQay6z!IvfA(HNqV;;;Fl-Kz3a1X6Qw#?iQc}@5ALL7ZO}*1UO@?7k^P`iKlY1g)q<KhHL_MKbyoQ=&{V(lz`_z(cACg~4%EA8Hx3nvbO_${T*p`?~sToKiv_S@D!KqQG5!!_Ix?=sMfK_V?%v7IH=5A^jrB87^wEDG)^pZ}a(0o#ag?D~kFqx+(^zFo6-^t~c9Z?9&kCCLk4jue7*t(AbPIC3dj~4cPCVeAtyr()RS?g}5Fs_K7M@`~%!S3`^O)qjB+l%2hkHU=BMW5hGiQ&$b@0;3CiYCk49#OJ00~Zm1*-%GjWvs6_nAFQc50xw>*cQ<_y#!C281Qi<rtnhIjXjSP%_+ir#fVca5uh*Dq3DY@ab;LNmQ5@4m}bGPFFFf614X07+uKsH1l_yfmWbA;<d-e|oLmq#=4gfzGQ@gK6+Ow%&E1cQeFK_+eB6=U%IHJKihAm_ihW7T!Z}n!@@!~XNA8NTGbYF+WjOtW$pCrF8us3M1(sQ9F0#y<meLq|Z)%IP&rX*EM_wu$X<1{qs=x=EPZ5QM2n=x|#}518`bfJdHgoH0xV_Si@r!A|ALOF}GVo&$77F!5C5fl@tWCN$Es<NPP)0NQrmkMOTKflq=JxXV)`0Qy=@Qh0U>cDT-N(-YM1E{9>WJw<2^j=toIDZ*+taiVJ9TEJ>?0Zx!Sox{W|Faq02&HK8<(Z$MJDlVtUr#V$vJH@$6E-Sz;5v3I3=o|=g4pBhNCAREiCE?lF$96fkoIR^;i4bI<Dz$;v_^<ITPMW8;1V;-c?gP{;C6@CY+NWV5wQCvB%peTCAp}g=i}4(kCK!u)J3lk_4eg#m7$BBuAl4o?h=4P(lk--Iyn|$<Ahzh6NB0i*174g@CnqfX<oJQ1tpL3>GDXOa*8;=a*BlvMtJKaQ=gxlU7HHU5>Yjf{YWLNAG0&Hz;J<nvV6kP&S%m9S4?c!qfyaH5ypP$Q@^)hWE&jG<N~8D>?M*>AvRL>J<~S(t~&Zc)EMi23Hh-=gkPHcc8M)(xzBr&SKxT>f6%@hF194+4v?w8#xc@YTZQ|0pE2BYH1AiFJK>ND>^B1i23vZK$ICfkd@AOggga-Zv{FBBMHQWuTrsSK(tYCFsuce+o@oWK)D*UDV17`Gy3}j5a_spYzy<((PoA_3e5({fD#`-4dam7=4Vw;@mjMXrv+peFsZ>z(E?fmsj0%QZtjTi++0mBcdvvD8~Fx3m|4(YaTqGHIex?LP6HZ&O83;W+AOp#@~qaXZ9m$FZM>J<^X}vp;tg_$CP)iEvz8`7s!#PW+Ul8k>Yyh|3U|ksSv^K_NjxxXJ!iHWlmlF`P_o`m0;XOr#Bd<O>NdI+_WEvsis%ADG#J|Ke`BrVurTtuDEjrdiXOV+V6TD!4oTk}6B$-;(zr8pw#+|fuY^WK7uPU#XtCxPs1ql@1kt;m@r;QM7JLxTCl0mH{g7@%Fs3;ie7v4?X3U&_EEgdzQuJ)v;}lLO54}1DsOk>LYFpk&F9bV$2;k{<1Sz!oQqWfpLj?-KPB3&kpsxxb%2LIZ5GAUg8fzdevA>{0y2b0<eqCg7d($KkTKPHKovzJChMd3<)Bxsw-qK}H3sgW2csCW8@yDjrRv!s^D;%l!?EC}@D`<m_s%{6z3{!AsOxpf}%mPS>u-tvdYZtV%6=#r|mQV_Gt9U?QbcFf~K1HJ+)M3yino0uJ@Ie6f4Fm)N0%~q0!|-h@L;7n~J|}c2-d*Wl;OQsctfz0O+>9OTvzhVj_kY+Jbq(9gg@Y{`USe4}$){f4qhagSa1P!Q%k}vn^8sb>4Oz!~!P}f9^BAg6B_nemp(Env%k4z`R#2nIflP$4bsDqFuxl+}R!g_?hS;anZ@HdBd`yi=C%`wEB&`?k7PEu`y?1-33F!2oDS_{(^HpiwrCH>UwP}V3(l)^ruv673A>kM|*)3{enpYB$_57aw@{$7LcM17WZg~fq3=VAp6EKMwi>#Yg<!Ruya3qWY7EWoKK1jBcR?nanoVuGM7WASL`~Q96b-;Q}yGl`1D$z2i9Xde6gOHS{n!rk;QanwO1_=Vb9fxvhNpK`hp@(kuAcSM?GyzDKFhX#@QbNB&K?q%gt7R(AbwsXf$op$oSM)*xDC>FxATstWWHnzbLZMIAvzmc2x!GG(|Iqo(`H}JUP+A^XdD3CH<DhJB8rnT>b5n)C4GI-2NPbJ4n6ag^s@ebRxGEq6vPn}oz=;tus8MUDbtPXhH2q2e1$L1My7Tx(l8{lMcQ_D0v$2)svW>p`wTW9FCgJyMue`%}SxyS3^M!*}$K%$9-U!r~--RW#-~>ch80hN!*(mDa^dk16YmE<N67ti%^~wsJr=!STvTjs>7fcqi%wWB;N3}{XZ}C>Wv0ZqchB27)s(0(XU2YO=zNw-wbl|0UX#hgD{IFKuh-bF?P@G-PI(B8T0o@4t4@L{w$XqMA;#E;>NGt|Rj$46MbjqC&%qXx%BIE3u^V2O>lM8Qo;<yYcIqs8=%Qy=WbrdH}U3^<lKnBdHiVWWc7u<Dl>^BJlbP~^}iFb}v60B|-B*chvJOe7>yf4qvV75I`k%JOpf~`P*k%1v2hn^C#uV=NE1QZTFK)oo4<Wpe6F)7MTC@cZBX)!-WS^w7uz7($&0;_$x305CnN?K3~_40txhvzWYUfY7yv9*cl#_Srtu`zd<$tCAPGE}bxGi$@WLTh@Wh(){+(c?&gyK@g!5_Ti3+t92bG+rYGZP*Ex4JRD4@T_sPLN<oEYO5Da#oU#|8PZrCD6V3KPAfp2i35W;%#dEBjJ`7u-5njuHtp#$+cLYKA^~=Jvg8jk2Er$^BEmq%T%t{14c%d9-8A_bUcbg>Ryg(@VVe>043Bt2=#ac`7*8Bj_QXxuF%TkmAT_}h<foy2D}<?QDRvco-YFqws;?0A#Jne4>zuLF4%enPvRGr4kOnCX34q9B1Az`+Ltv-=grC%Cw6a@)MwMvL3UmpFP|Nml=6tL(4fP_Fj`x`?G&s>@<0~^h0({#Q00abI-3=u}=jGL;l5oz;pHRL6iC`l+#J9Pa(Vjn!0O%3o0i+)+C&OT3ktl|e15W}eEdiAx3A3A-cvMZ5J$P-<3GI1je>~R&#J89ySkw8W2L3RnCbPduHj5QJ`atxgNrzvHCrG5o=d(dJ<LS-UhPVFaNVJZxYif+e#X31DQKBX#l{5!BB0wei_r`w(I1&!<O)S7M(1r0i(u~Htt0HB-jT4Pddep@<3!KRk50v3R*mkU)cql#qD(sCUVbqXLNGUiEY?G9-Z}Hn=FVw2q27XuestfKoK3}wDIF$@$?MumX_ClR7k+W`_!eH<f>gfA>RU!sDX`!Qybm)3ewy)u>LwBDF3we{B)NpFGJ$QXm34~XVSNIqAhzctgP=;qKjLWeXW%I5OkoPIyZi-PCrMPwEkrY<Ygu6viN)}DSo8H<4L_p{HhR?iN)QYwvHsG5O(iGT2dx$!PtjCEvT5N;+ne!?_O&qbds@_3g+sT7uQ?C<AEP_uD7@N<6T=0{(Xeltg2o#Wvhs4RFASvZ(cLG|#sXUrso8tLNNK-Tx3x~N_`AjdjzH&nMYMV*{=6=!Nvni8gc=&-3)cK8%QK6+bN!n~}nSfkrFm_d(>Qw-pW_)UeuY5?iN_|i+2v*ZHHi!oo^FvAYVx{FH_Qe3RvPePQG~30fFb%roDiG}SWF)j(2m+=gq&+`yx3|@29a`dPbWBld`lUHE4qao0HrBan$_G}&AuTzS$kKBwOMZB!*twONQuB&4S|Ne1GnN)W?pBgYr<RrORzja97+kbHCE1x;Ekza3oUTPY;>O02cqhSCVF;IubRU5)6%+<Cj{x--zole?j&#hstc8wuT47M`c@3sKq?)5_Mr|U?p~L*@1?Ica^bszsxSv<ps##6#>PQ(2biZ2_r~<!~fM0`ss@tNO=ogTBsiZC{B==>X&o1b^wVes_iEg;GidP?*qXb*mq-YUg)dIyy+tbHB5;2VgHKsv^qv{!q_&es<DNNS~b^286T4G-epPfxpr556ZR3Oq-%%w}(aQ4Cl+jWn_`CD;efyz#ta;`$ujM(lflm*x+(N6lwH0b77_?Hc05p>|<XPAITGPL{Np+R?(PUPf&9RboyyEqE%`UGEj*=S2?SbeG`uwK_ZTsg>$10PS$@E~1r+y6I2s~#xn!al<aUXcS+O9OrtUA|#Q<p#Vx$^|Am>Pv_wNoXdHq5vVs^iStI^FC|EPHQ}u0Yx_WI(PY_#lbwJiS45p-yc7C?NIek+`XuRBp4C>UMUcs|JC)3>bAIz27S)K&Lg!7(7(@cLKB)z5?37>&^4B;vEi@AuyLs!+@;+uGgdd0bkrDa!obtBVwkngqZLBdP6j~fq5z<%l|ei1qwMn8t~6J=YD#`CTs)n>KEjr+>Rb|?1DJN;0T>Y5J7ioo-*MztKuj75af3GZ4i3?f4Pz!hl(Kd#`=<?kUl+5p4B!aTyE!oovq~3WlMK(fwxm(OFzi+IwlSSxx)gG+suS`*Nj_*D<h)EG2-S>bo2h>jym3O+uuk34_NyORyPmJAR_fOwiy3ZzRNrYZeC#xnui}h_ow7id3Y=f)L{8ECXL|w*MkBI%)3w=T>d6zz+oh4Yrw&6sV$x(B1o~DNDH6wzD=zXutFSvrvIMNRmBONuV^GNhh0$+`xW^^awGlhp0<D+KuP6P)3P01aZ6Y8Dcqy)SjS7{<QnFMimm$1IrW{_-%L4A<$Pp`uneT50XN1bA8eI2p)=oKHanRT#i|~A56{?<sN5fP4bZHlHb1aKK$ug!4-Xko-iJ5vW&2^fY`B8Vf0{7+V=4d@QI<{i=VUKd6h0ZFe)fuQK<Z@`BIP%@%=^EKdt_((~Mn>T?2pQ`FuUS47kfs+>C?Tf(ll;$cOA#&4ilex-zp_+;2!J9e3DM0T8|?;K2O!zlH3vZUevD)tf}BGNzC51H2vwi^Fs^CB#r=?b=`4wZ4t2q`WIrm$P29!qb3s<Y5vdKv80$ED_7&?IV5ct^>i_G7<`1_|m@|&(&Q`<j9?$bK3|m5^PS9s*x(NE6rkWn#B0;~S|9#rp>NMdMfOME4goEPNa>OF})YGHB{`I{xVyOXnN1;b<pb%t+DOR)$qI8?vZf-{ES<6rsdW|?g6>vQ6t0eBOu7tI`PJ?LwOEF(++>Gutov8@x6g(LzSlCazCQ9s)ch*PWj7prPF?11TFNiJNU^t*SPdBmZ<SNGH?h*~ncJ181Jv@$G-&}?Ys?-5nN*(MDvTJXuubmXJeUe-$UX_h546*c7@*Pq;Mca`jeOx!?Oz5-Syl%gy?x1KNqf<x*yh4zKk@C4Ag60uWi22lmiPD%B^c3A(LwZ|krgZehJslb>Lk#7mB$U@KvHI|GGw-<wqLA>rL2gQ42S~13E7j&jt0Kh0>?4>M*dn-=Ka%Z`u&3TPKuZ*x4O+7J##(V;)yse6q?F{4(D5>v0yuC1o-(^fnpMC9MJ}Wl4<)k@hjxvOQh-ti?xqqZx~az#<-E89H&LuSvfGu%RJHUaM`?sP$$_I~M))PQ+z7+xQayhELm`iCB^F#w_U#rl2H7VCr*jvtRwI8Ff(V!__t7PRFFdW~-1>_?IU(D~-%#z<)h==*22gG0gsk8$S!~A&V@-X>Xm`8>{};9I@z@tihvK>TU_K`UnY;S<Rf0H+CKFb^tS(UtfC}m4I6N6-aD@!euF^Ixx)6DT?K(D@PIs52W<emSxO5^lzS9a9!)Ssi`$!rQ38D6>f_5JL%UM}L&!Snl!9st`V2=}i`ZR9<#DU&|`V5&W>f#`3mg(gErx_al*nA$?Bi1YzbLhWW*tG+o0h=>IR%h)<w<pOsPTP+mw@;((P3EzAnG@y6dm<tvtY4XtuAbR6cZ5O5<w4dokS}5vso5)ZmUrH34uc8Pvt?}4@qj_(MiHyP`261KqoDYz_R}31K5!pz(caGtUx1x-qZji)K&F0k(s2CXfiY1e+JI_~7!rzZd;P$Why9(*bx0eGf^e{#2Ct{W?JSju_Dl=YpATlJU3J-2tdy<u{0_6pX@fxxAaEXo$$y9fYEqJ610z3pw@Q@loTb=kGrqk(oDjBl?k4XyCYajNbE}Q^I?(Jn@q<05EhRSz(*%4AS2zWzeQU;<sE7x_8wvFtc-OQZ;EKIQ^i^tiJAMo3YNZ~21eYs}`<>L9#~`0{@gN;MhXJ}ubPhT2u&M)?1CGmPIgI?;fhSYf`2-N#)+9;si{lUvL^fZTzn5ubDg^&hN|{oMglt-c@_*v6_|7oU*Z|l7+yK`<4GPQ44V6^#X41`U>Hai2q)<`?A`5ihcrr9RItpw{Aa({tz~Vpv?5`>Tm;fz%fT4XX4o~GY0GTz_ZF-c>S}iqvjbT_nhGE!K%CRAn-bqPG$weTQ+P0=lDhdP+Syi8o@t>uPOPwA5bG}>+<)vdmVPLjqQ;jd9k+NPcvaB`Bt0xamy!T0ct_vhS_$g`e-D#9d=c}ZxmYmEhGuLF8rV?|Xfv}EE48vd*yAY9Yz_ldMo1M!r@0os$%xtm@b#0ou8ga_RQM29ME2|uiqXs9ClWAju4$`Hk^65T5JB%Is)TW;wQ55ATd3ug~D#em%BTv$Dg^YYst5rpC+OXW)-P49V8ygaVI$Xx+(O26Ro#e3~^uJ!cyL*`#1>XecO3NA+nQhe`*-sqVZbW6IjX?a-U<AT2Dg4_`1Op<;G?Pk$<yF}ViVwLqg}Yh(Z2sxJysDth*MJJyLAKBUf<lSGA|ZZfm{Day!s7*Av7sjjxFbx2h%(X%<%Ysa_z;4ne9aNAtsqmtW_f}7Z=jkO<B7fC;d?$VVWA&Vm%WyTkaE_@a(zX27i%gcu{L+o77>vPyGksh6^lf5Y1UmR4+Z6NSxKo|XCu_nK|$4Ot=meOwYApTi_z$x9btb5<KpPUq^zUsK*A{d9fj>2A}688XhpL|+yRb_qRu11z|hdZcsvlNRqgUZLPRA08sn<NBZKphe|r<*Z1{3hBQ3RB<b6@bf!NaJ)BUBNez|l?p6pKIbQMO0nGnu?an_P|n1)aKyU?6mE>1A==hHSm-q2P<uB!-!FQCcD%4k(BBvOVY3Vk{ZfD(`xbU17>l_q>z`qDEjwFhg-KAcfWQTa$2rFc*s&a?42C?}6B1lGq1;4}jsr)wxgT3S5_GDHhF9tk`Uas_cZ(X+9tBAmO>XE{@8+iGoUFH|bC912yd+q#itvTQFM+bQefEbk5Qh1~QVhPg_Cb0{VzD0_u)7Y}dgL|-fyx0+Tht9oP@omqBd>Aah{n#>;8>27S;&+nqn_7UGddgImh{vG#UPG4<Xi1*~pAA41kS@zR~S+jSyX~PXC<rdSu#5u0Cm|BMLR;_^vIw<>V$*S*LGY-nvPU|3%O{_$^H%$Ww2mrG{02COK2nE7;G!%-GEKGBL0fRtl^2gxgB<aZ*1tcg$bo4)4eJ2S3WtA(_N-B11&sDu4K7Q*ui-`dROf;wwZT4isA$OEoit?t2n2>+J0Ti0~`s4PW0rF4ZEDxOzn^1NVF9R4m+Vi|<E=kO2S9P5+P<bs-BZZI$7E@5e%7_egd&$RU0NjthLf@vC(t<yVtM>TNDcTDiJ1atzMjks>0E^w$3Q*(r?<5nzl1^-M7r-s)_)9!-cxUzNJb;8b-(C6!+>2sVy^41Yw2SN348em!*~RHs?EO8|BDgrl(EDk|m#;7xn%|U0|A$d?lY=Yp1zzKN?TNhu#`R&R56ATiALD0cUOk8?NV~rNy6UGZ)jF6tDRYET7q}WpxujQBSnWtF!eO@JyZ<!Uc(6ZHX(lRDzHk91@QLs1X)j=8zoxpAoH(YSKI7<(rQ}ivT*WHkVRzp#=svlqh+WC%!sxBVgN;gvPHQyF_cr)H<8+hc(g#WwXLq~@C8!`*$nI6YI0flIihQ7qm;j^enm)<`ePNWaHZXBQZR_vc6|68VqNOjqL6h)-j6<_jBH(uN;0O3W>qJi^Zi}x5C%*b|-9lHfnzF%q`L8YV-upjT>M$|4bEEPszcfLNwy8`54o>UaI`*8xxlmlI;u0(RVNg^1myvm-__Gk?S;6U~DU4kx=I2D?#{0}~V0x&Q^R`?p(Y4U9PLSYRN!MjIr5`u``rU-I=%Mi!X|C&)nQFnao~p5TzA&uQ=yjZpy3Qk#G2SLYEfP~qDDCXzjeq6EXq0$sHSQyTYGISty?PuY_8uRtJq|zKS^&If0#j+X$JG4NXz%#XE+85I2Iw<cb>y#NFbnEAPb1wDB<qaeG?sEa^Yjo!Eq>S3G7fQ)Y=Z-|AmmLp#!?$%FrQqsI0(J=MqfTdu0l*mx|U><B_=JV{m3WAFw|B}9<MB<pX~vCV7!I3i@qt&4+OH7+#A?29epgWMS898*}en!X-wEAChh?cB`0~5Arj^^uKdn=Ct%13byD8*VafdDX)8yWgo>UX!nSWYMH4&JR9U54`2i!u9?8}!uO_8d<?d^+b&RN)q5H9EPii|6vf8z~$YP-l$hlf;69+AtU_rDU_6*S_q{KOsZNRDokt-z1kA80fvSUaPjwhmmOCb)Cd+lsl<Slzl=gON#AKDZo0M(%)E3g<sp|CiFj2iQ|^UY^nLiz$|wrv&nEnR3cev@Gton_nK#_}Vi*Wh+faSkPH+g?GgZ~+mOM$=g?;mOM34_+71R1mJY6)Na;1OzBg|NAH{EzLoccvx^HMKnc6kYJu^0jZY4C4Cv8JvT|>5>a3}KdTM`EMgaOq5xkqA-_>^U5NF-o}d>j+8=AHG>B8qm;$Dz7UYC@{@!juGI-C2g+zmw-+=~_BvhEqT+@NiDZ0YFZYw={mtyV8AM+w+2_$cm3s+j-5BpX{#WTpbR8q+ufu<{(w6KaAo^vkxL7kY-pCr2~K>7E*a8zW0%|g(ofs>wmk>_U$ik(9tx<~iIsGe1X08Lha(Ta7Zl+lwficp?l^rOU@cgB$U5>Y9I{sZma^@HyKemRW-Yr%n}5QcukVhWFjj~%(%tV%1d=K;R|_mdsQIE(<$Au8Y{whXt&C6FZ{Dm}c{84uB%!xvN2S2U9B+iO0>>l6n=eOh!;nl2UNn6cT}6FJ2x27tT%sK6Ya$D&P6k9m53j{?l|R?G-~V{@2WEqeaKK2r~uYu%0+5x;z+O8dpY*fM2i;w{dSNeF`oLYq|w3VmdR@~P>{5|ZZg@N(ek$K2R;_?O|nKFf<H)grW%y11Oh=IjJIUMTE>1G)>RZ-lzJVrOYEYMe6o!rZf-22GYY=OI|2+VRcpg3ixSYOtMwrTxlKXN)#rjRxNXHy$K$sn4OIqgT$=ye}(c%wPU}^4)aW=9=kw?l^R?gMl~Y3m`M}z0(a_D8mcJ+-ka4^%|T;PrdL|?O8-pM&Raa2DaHed6E}ICv)2JEM1Apiw8Apn1*@K^FoI$ce6CJ33NYP?2WyTk)KBz2WQ517@i?JVK9g7;2ZOTe4WS5%oQ$vF)#=1OCK=d187&H-q0+TV^AO2H>yPadPgKU547=(Bu>o?yRjAdjZNGeuau<{$Lk0$)PyAX>!!2rdB#--n}aJ7Rb54z?|VO>YEVO#o+mxEx$HtHj4#Mu7Bi`#)>QsiF+txL5`@2q;6X+@w)R&DeKHt^Brz<OIQbGnXm>-X3%<xCSD7E)_yaF-fk+ZMz`yo!<G^Pf2LFp~g6LU0^XK-BoQ~*^`rg>NdXiF+;^Fvg;OLxN&MM#uUb3I75Ri(3TMZTM1w5;`y4AdY3oCmWOg*F2@#FXQg(o;ijMM7GpMt)^I=qz6zO5krsGuM+fN!Q(zqq6=CVD*KF<ePqlt0U4L=&JSkc@)F;tDj`79cBVdx+qyztj%+mVy9<s8b3hvJzvGdKwKam!5ekPl{!#(4V(5$iV53r$c^|SUryB|Brk}y)0>-8$ZefHgcc)R|UxKd(DT(H0Q(M_Bj?;?C(Q}>^bbM4l2zGep}Ovk~P~RchuK~GuzhLAc-^JW_F7JpO{f`7}fcI1su!_sRA}bK1>C63zira<6;UFM1W>@3x%*^Yk3}vu^1jg&HLRi-W;i76dq5m%C1{&XpCAUZnp$J(n31xO)O8gR9fs06KGJMC&!vJ?w*IF3}YqpKczN$5t8O_H~TusvhmEaOyFr^g*$S6CulzrMt?i|m3Xkqw-fvq0kwoC&a4^)QO=oDw^d3r083gQU`zHh&SGsWR*!ZJz50cG2{km<i^1e{g@6OkfFc^tF6=3qyehAQ(7^z8w+kxvX7hC&7<;rE&?Rh>QxlEu?g&E>+r9xs#1)lxPW}V%;#`;E6gzEc0*N5qx~~NJiTr5Ul^w+(BY~<+4D7N45`rgXWu`uWFXwzrl)lin1K&*qq6`v}5(`3Mg#9VFJsP_DW~zKhN|&(di6h;s_p-%znVpJ3m}3c|lNwmE1l1ORC1CMQ``elXe%!j^JuQr{UV$TUFWq52XV=<;xY+xnT5_-HMYgsY#Z3zS2t-@3*D|R%dWaEae9BUvJ{m0b^4bE+f^J#(t}qZU5pw7wfVdqu2pggcGJxe~0Qlig$)R4YuSE4M<fR09?AZl%m0HhWEhTiv5bKKG6Sy=G)m6}$y?IIDOEq6}Ia@sAwAlZ`Az#R>GC~}=V8s?pgOhMrJVtqlX#v4bK>Nm8=f02@E^qWDG%!B0MiY0NuxY^_+H-{6^d;*VK8bMS$kh_DEPU{xvW}Hst~@$pl0W}{N%vUK#Hjd6Ts9kAvXGmQxD?>FBMfw1hPRO)@2t$F7m&V?Nzs1sp;2d<8+55282N!-h8nadHGPHpIypkuIly+;xy6gEy8E7o(`POU_;|D)f$t?7)AAF_Sbmz|?edc2z4O@9O#7GtRx6L@j|`99m}K$Ray(CH`cMhJCLN<CCth%4>atXE9#9K)l8Dh$X7CYxkmCqi`fYP4sFY5q#f&J>5(AV$^xl@UgPZ@vZz*OAXcI7`1eMJ)pN}9}K_mtAgbBGPV5uJ;gNjeODascC6bIz60oCnk*LhdHV!}pRIdGZI4j-;Ey}&t@T=n0ig)!~LNxBUk_?HFe64{;SuXzu@23Q>V;G&}Mzifl$|J{kqZ1g~zP3o3zAOj}dAcq*unVzXLF?oR44XsJ-^$}hKo^Y_eO+4V;*jPQ*MR7@Ei}%2Lo>rMVeAYzsU?@gPJ1!1d8-ThvM%FC>Osq?+d<ZZhQms!hhNB7Cn=;%j^nIl{M3rkYMQIbgWgr_hf?J;z=eQ}gK;M9K#5QEBK5`%?=2p-P&2?%zw&4!ecIDg@>5rDv8q3%o{Q%yHkYMXx*5B2H5H)DvRzEXSI(P)G`@&OCMV=vaBKTm@pUO}rgmrT0qYzxg7ZiMh4x63MWSjv+BF;N%73z+pg5dsgbanQ)EemSILDct$NZpQh%RmJ9mnoVUJhRCZQCs>*g?mX}Z1HMt8nzPoZOf9xGUKVA*MUbmlWSWF^5MXtLsb5H4?u>{X7Z{6K|+9VJUbttK<~If=Al5`?Izs4IE-8Ho{au?MBQ>&`sl3x&Vi3AlJ!jAs93Pc-}UDl_*+mmTA*SS8Ykgxf8IQ9iHWJ81zr&?(hm~%b|jCkHt%TbV4HWQWP95@TFJ@lW9I0}mThfQt)!R)DE`+HQ)~d`J$<(BC@=5(5uPZJ^UIG5Mn79ACDdat+U~CB4xhaTmY3GzBFFQe520J=k|2(}3O&~e_wj@8X1UQk4_iJ-PJ>Yq!RrqV9yeL2BDdx!WZj9w1(xaiG`$>8(rCH9ij*ml<jxVSQUMYiER->_M9gtx2KKN!>5`eSi*<up!p!RxZJJQ|cZ6ta5e!mxYXfmZ*TXRboF<CUfvJqDu1aG7?TM%aJ4FK83hoO<R7A0B4^QIM2z0o+uBP3`%W>`iMo2`!U4kS(P<HaKBI!|*ozSjDyiPZDm)Rj+s)MJZ>}in(5fx=@^LQz1wTHOv9L6J=1kWE-iODx7r)@dMR@<<f{4p{@as);;%uavk4F5h$H8d@rpp>zj>hr@#nDC1gQ=QyRCwobiWVd5a<cDSe;)pER*f+Tl&NtS+)|T263I%qgA#7rSThs}?)ZsT4rdMyw2D*84tNyt$lyH;0e<Q5vFPzYYd*nA@K-0nYpl#UqhkuBKqdBN^H+7clLvz-mI9%g3$FeMEvv?>pmU;`F@tlT;>*AsVq%x%|Q5LQRM8NkI0unKdnV>DGl@oQrA>W>%K6*p5v8qdc?Y`WeA1T|{Ejx!5AX_KmTHie-7kc3DphHQTA&`L*X|9O%7K{Wu@a5>FMS0^YU^Ax(W!kQr79Xf-h-TWF-&t&TeTOlW=MkyN54zfm9#EkHkFil2Dno>UXPc}PSxROyD5foAETz6_o?amzUDfwKhkp8}>U3}xhtYa&nQ8#TnlysI=)c%l$3$`ge(llG1O72JkO<~sPk=?*PWSi#R?StQV9G8pRxUI75E-oXv6Tf2q!WT<RzBmPR?<(8CV4GlM_BBr5Y1$Zy`W8PjVfWzrMALYLK{;n3OM8@q0TMEGX^t7?v%?;b67#dJ9s-IND?3z-qGc1j?0YdU5d^7xC(ipB41qm#y9iF!|`6$lV+61Qi;6m#P_fgv7?HU@q6qEyD^qjy1#Ah#tT@LFM^26i&p_`qA{qicA5e0xkGjHsI{|Yc!f@h%3s#*Hd<o!xHh0wbxN}gU{2!eQST+Q7(?oaz0V11?1xv#QadBW<CHOQBsF}{1={_C<O@S=Pzdu6IBc&3A5VY(1=JC*`h%`JMChiZz4_8mR=s$o6K>3R;~jjs2+9B28bn?}1W6Y%E&cvX4Up>6sB%+4oY@ekGhg(G44yLzvi|i6EH+&?8~3=GpQ@EL`ix9-$cI7y_eLgSq(0`>stXY&)bSvGJ<94WK#|rY+s9OAmya*iS-IBk@L1eZp*_6ZU$!8HtPw6dMfuE`8ordno+#ef;6koWK{x2$Iz6%QWege0L!&a5CYt(Usf>WuB&aDS+OS@TWC3(Z<BuDI-vmk?po8Z|*G&yCR!%mK8HMNoUQ_G=Ehx>1qa(NbKBQsd$!6HMB&vU^PX~FDcR_c12>3y+37WjG$0*n37ud8uOyerR<rKbEp3byG0NYmYm7M2v9?P4gJ(i5}!R9h+&flCO8|v{GrKMQcUe1>{$383~?cGiN5Zm?#g<G2@1>gI`p$N2Y#Ft}$|4p%eATfN%z$;m=E<0d2O2wysq;*d@(%+<gCg)8^+K&{s#H&J!S}WTxzmrxGGN)jic(<9N9YD<uFczhR9FXYR{WAjc69$j%3TX*_Yu(|c2}@xjl|z+F_!GrEB0YjNXfHadYR>${>nq(Eo<KU0O$cAFbGl2{2(%24b+0#^wmA2M+52nTawtVoNs+WY-*cAJB1Th?oRlsldn1-q|Cqdcb8#rPBZ_{r`8Ju;97*99ld@S$j;_}TCmLwPuO5JD$|y*}hH>x>5Oqqys?c04^m_`5n5f47Rje^sW>X<70OODo0w{d$NK~x4j3k{n$=Jv}V(4WJd8unRCEK35*CJ=fin}UAQwNG2+nwV@4hBVA#GqNTQ;w($6ow3G48a;aR5QEnlyGPmJ|`uC(8$MDACT4KUL^0TviZUy)s&%jrKN01ZR_^5RiQ0VH^!#(kUWF(LNY4wg_8z`{d2v-PE0w?V<*!SV4VzY(P`iTBcKQzW^@v!LaaJNSy$%?57mwsj&qAFv*#x`B<}3D-2FGlFu^XgA9#Z|l>U0{lbOWCa5CI)W1HTo<A6%DRQ64jWw%WM973*v?gkpdJIvPcfGRve?6!fvjFeMSyNirv6WE~^5d5@nbSqs|d2v1tHt_&E@AkT<W$n@4PSYA2`31hEVC_+(C47h69vY(YF;z+;Tgr_bYY-R;UymD)3H|5@AjK98JZ&6P9PXmnTiAuVwFO#g=C>+JJbu<TCYUIv3;m*vhB1nG8ADXMkZVWmMQ4=fSU#x;f*cd<%;(*Q>>#&<l|gy)-_ZW&*#9}fW9w~Fl@8~2yKj_U7}EI;!P=v(`Ac^|{>3#bN-VnJ?(mMBH4_1%Ob1jm%z$cy7BLR-(YbWHCuS^Nc<iQG2kD60%;Fk2VzhhkBOuG|D<Ed&!HP*Bdi{gwAo2zje=ii%a!+^;tMduD?}&u!9mB0l13d3oxt~UqnNZRM5jUC!zEYmUp~+hx?kUH!akW<sq$rJ<tzUG*y6S8q$m%jgr1aGjLjOZC3UBUpAjiq9lEI|=WW_{a1P#+`9cB?>TDLdk+l4%{Hi)sR>M3z<SkoEZLlt2+Yn;3JS_|G^$kGk4P)S}TWfr?(fSxNbu`dnBdkU+i$7$wJW47}Zhy8Xl$lq<jAWV3!zuWeKAHNGuiEw%S$Lj^qhBK}m-V0CTnLMewTvfc|pTWdzrN4$tj7DJO^f@wxG0Pz2PBM-DjD%tA_sScOVZUI|2J|u~|2^XaGq1z$vI=cO`9^8jIApNleNgTMbyfCAoV9(FDX_g+=IZXm+x9;cTX#)!Wnq674KVjhmPi!cAKkA-ycmc%p8lYPHvt*<%puNvQJJIKv3hq~PuJTPn}G$v3iD?&g8nK?tqXv2LwTM>+kUHcFA~3dN%P{g(W>CD<uhsUlI^p6EWgG)<Q`>^v1EHN(P87dDPwlp%Pdotxs0Yf17@-C`GRzzdlJmc$>F)%sy*Qv<4d<_)iZ`WYUp{bw5wk(G{wl)E#Gr>``MRO+#jv!>P)N9n>zA=_R&w*WnofN#1n{MF%g8g^`!9L3q@*aDM>Pl7dP^i+sdqglpst@{@I~jr_fA-<$SFd*KH}WLqzBuK0v<|8d1Ikyj5`_=6G=cNTchtmi<>fQ+#a~K9gysu$0Se1b+lSO$4k-9bbwr*NG@>NCFO6$;g7OT)gz=ria1XM9py!A7@P9Gh|DG*|3hIdxo86p78D<WG3luZjlOX8;Hew{||%@Qv@KwWsn}p?fqFonusQOgQTnTn8O*z(~bWKn$hIJAuJkay6ziA@rXaHcYt%|ptdR2dti=S`og+vMHufU1}YY^`8uA<Ni>iWi2Z=uPx66;Ue{YXLi>jXGAyp6dqAwR4?SX8i&<FwK{?pYXU3mC9>@L^g+DLqyGKxPh(JoqU{`<nrZ(9mWB$)rMr<3jTQMAO>-gP7|6GKbFc%rl_L-Zz4CT&Z!vH05o50l4?5#;G^R8?^10J>43YSsp!`5E6C%1&RnXGR2dp2#`=A7S5ex*WTXu_+Qhlxu@<bbPr^et8+*-AqBbGd&ft-zqw8Ab3#2ej$BAD-}HOaEgrJBIRoi2lP%MbQ5xRbU;nd(Ig4Y96EzY6|6Tr4w9pIwqUZPbh5zHV{BkYJo5>@lerlRO&T_+jin2OWgR|E!*O7w`0a!5(A3@UlUG7Id4R%(MO*!Eqih!mOxS`sV#^s%LtOqLskq|cqKfIUbUD1d$;i>@B|8PFgQ*#1&wCOYoH!115Z3yK3r$-<kv7GrEGGk#geYsqGO8*E!t5FUZNdL@d2_skO2d^95!+~sfY_JYt?yNcxFM9B?9?JwT<1xPgFocUoLI8!>u+I3E*4prYIVQRwdCB6q|344vh??qdNAQF5^t_LU5}9yHJ+Br8!-YmQ3boRcEyrb6Rehlro|`p)#E<H6eX_vcfmOkkNv1+GuS}W{-Fn1>3@me<W=`6*;$EBv3ohC5k~o)LQp+<~dK|6}CKU%zNF=c_L=8;lDfz2Mh66$wnnnYW!KrSFc3gpcGKzOwT=+E>Qf~q&Z>~o;+=jQfj%l^xJ@9fuLD?lPpW}8^UC6eehD&hgxp96+k&HO+{&tiH$AmNQ<iqW-H~qQ|RexBx?eFWqJhg<k?j#CBg0YUIKkj(*8($$;$B4ep$t&n9OJ2!dLOrY?Io5a?q*5_MKfrf)i5qfgRtqGwrIZ7SfRp+%JWCZqT4@u9NKGc6&ZUV_Tc+hS308aE5I|(?&RpQct!A!Q-Hd&AId6NO%Gh#L&f^s1P;FYSL&2i!H62e1nX`e7Q%U=^5l0P)(RgAZ;_cuxmaW5kM}TZ3P*l@42K60kq6eJcl|t^mjuWt|%o4Q7ER`FBcT`0FLng>t|=&2wTYVvDpVS%`1xF#nF}+>M^~-PDA>{_dQb3z$Y<VIKG{Y9Yl#%3AuK7uq(>_R9%}DBLqd$d6X9I=9_3|XI&v4GFDsoa}-$%rq{4rZ4SLwGnVhl&`9xOGM4T0Hf-w!L7k9u5=aFZHnP}omS+-(IguV!UXAVSF=*?ZBr+!MMTZ)E#diWo!i*A)68#0lPVvyt4_u$dwZ4%dd>b6hB$e}fQ2b|z4+$B<)Sb2wBQzj*jY*Pjjf^NR-77=$8g{2-`Q|u2wo(P}a4hdv70|YB4u8XT_p=2{Codxj_~-+1!BkiGQaZ82%L{k{&?evw+tr2J&T<OH+A#TrdEb`0?G2JnlNmi~;FITxtsM5pjfZ3k7tMJ!OHDBwDHAl~S8hh4{)t-E*hrxV>>AIhLp%h)UW5RQ^~19*xPQK_%eLIpi^~?Hu_5DMB)DX=#!XU9ufX_LWXlA=?cqpdTL+2we?=;0K;j%*%X*ISh&nf4Rb--nBh64!s?av!dOk6?NWmazFDNKla1uT(l~E&OQ6GUw(HnKUU!eUfiAWI$sfpHY3x&I6PWd0NZ+3xjnVION9@WU5ba4x4P>G?_o(lyLV1GS4-4!afUtmSyic$L*G*z>|6Z_HLVR3l;urwdhpZkQv#THI^RYon=1v1Swev;sGG64ZzW+(J=5I7NbjdiNWkf<_h^y*2bqskt|n!Q9&6!VmEE5=Y@lUX3+RE*QdR&$(QCBb7Lm+A{RaD^iW@Q>#x<5?dIH_NCZI^JJ9xN=W{)H-oixh7oFW*mzPim4o;dJ}3E#s-6b+%Ww|)-v~RwLAn)31DP9W!oESw#3Yr-ch2CD?r`0O7`>9fWagO{Mn3{hx6UJ(&>bDA65)|w_n^WBnoQ%Kmo+%9EKEyPORDyWemw=>CSNgBWp;?c@Wyrp{Zr3+G##gjgTh?69wfkQ(*G|gA~V|n4ddT`%K)rPc$40Vi<!~yIC)47i8O;2JMS?_}iyOM?oZw^@i|Cz9v~@s^HejtG#?}%rmqQcX(VccVRM#N}I}FCn3(6^{lY-pI8{gX-VtlLmiD;Cyvqa9-Gv2uW9kLp>gl6D8q2U^m_|!0N?t#fD!hvIP-Lj1}9+5HsF;R;R*Pe+Thr*pcNkbAq7&0X~D*MMYLrgJby;XQ=eA`*h)1lZ4WlD-bz8qrF86UJ5P)7sANP(em$&7+APytr+W+vgvd{HChU7h3bHm*8PToitSeUXaf44iK-`#0OyG%#senth=~i^&k%k-1wC2{T!($Q{v(DYVN7kz_Yj%{i8MF4X5sg$hSyO8INA)%Ca;vp$9_iJNZwD7^ZSjVCa5DnShZAq7P-%foQ0h=)mhg9I|G+{s5YBDJOq&BS+nYph-DExs-WscKgv6T`2$(MyADKjrUoMOjZ;gro$d~-Pi;kMum#UtsZ@yN$Oyd+^JpBorS7x@fAOvZysp!q#$8Hzw#Cj4-Ev*0goN#<(c~_H}@j1`GPp{2_TsAFl0zg+a*)XPA%#mW45RBvtRJ&NMAe@KHVL5&ONQl)1p)K)~T4qM;fOrA(+fs$`hTJieEvqN*QxUUKdqkz0ilWV8<E}RG7RCJN72alu9^`G#D-g~!-Eb{2=T5_<hm38yHX}5?e<O#w7NExW<KczR?Ak)vLGixt@mdiC<V<S_Tu}yLn|6eqd<g8~fDL_>0##1FUx!#>>jGx$`p1=az1QMf)Eap$60V`&LHtvCsLSI`Y4Zrp%Hx~ynp%0g2<Jt~J81T;Qj<dm9`Rp$d4I3rBt<OC0>;OMtVqzAeg)jwMdd)r{q&|+=K@Y;=F|$|>g1xM#g#o)C{)e4>B6}NbmwF&r~epx>>4>M<K9i;xqm<hx3TJ|RWnQR9KZ=s0)MV4-0g7%_zJdS6ip-J@$>kC^}L!Jz-YXdNL)wHEgZ8QVMp*aLnGTc_4h=cRHZ$QO7#?0$n*IMoyJCgtpoaQi7_Kao&+uj*k(&6l5=Q751aIx=)NJF+NCAVfX#7nqO64dUjcZv-Ru$^ZBp=Rp*4oLcDO~lKjE{FBhhxO7So-2awHU9p%&?V>pihDUXdOi==uZdpoL}bTrTqF@@emX&VhNbr@K1SpS4FwXfF<wYtJ5HYo(nNuY9~kAv-KRFey|KFQHF}b__MlCNE{>6|%lTd8iRjsgvlAf?v(Elkz136}=QQ0pRI&<{Yyn%RJN|b#=497Zf_QX8p&HqM5>CKYp2bw`ZX>d+MDru!}x-qT1-F1C>*5Xzmjs4QsUfz5U(|YOz4nWhT==B#9Wp6qUoQgF(A%3&pA|)H2=5i!h_lgD*_}P8?{UQvosro^_Q8I+RvM-}e#8`wr~F;+yBq7i&cZi%98(AE1Dd468-BDk>YPO9jd%^_5g}>tMFwpa38n9=)x)$8!{3gU18dk_i~Nox$BN*BNe{C6L=^DFGxMT0LY*7@~HylKb5;K!?U2DXg8W{ys|U9mskCl!<92Er<jL#`KZ@GCbhnRluR7R|DnjgsP8H5ajt*?Ys?^u+gA+1eZ8zLN$XnKf(tecH~Nk7XHgs-msZ&el2mQBf2plOtoqC9dXx!&r@J?>x+&iHfvWhB{(7gPnrrr#FpH?JD-%U6ao<CgGo>Sqpv>KLVsZQY$@e;r$F`gz0N4>$Q#=OUY`M>8kiTt+sMIM3LXh=nG<E!fVUP}ruO9q*<oGWy_o_H?R$U;tletyATx1}6HcXn1LhQXKmp?J7ycc7HUNZ&MQ<#_>>HjT)h-SN|D`}T-;dBXXt{<ad%IyCzApqyjkDvFx{#!^a9x|oGGa`J$cQFX4(4z;`mg~AAf4681W!AToH`;iwVO;Jr2tr2>S?V!y#2%}_2#e?C2w<ph+7-(bGW(QBwB#ns(5q$Qz!|-Kk(hDI@0NVKon?VkP|hay28-m!(XqWAr$^GeUoEAUssKe5G5OP<Rdxm!3^C&xD&wxzClLl45zO*iA*ux=DFD66578~`D_cw9>Prw5C_G=0PckUA;Kj`CIlFpRc+}7TrC&z1&N*Wx?yzi>~>!riM~oM;xIas<1`z_Nr;Za$1eWFOehP8dogT@o!P*x*|f<oGXfdTrG>4V?b>ys{EhEv@$IV(W?eO;rAUB&0^y%m-Pz@1L6<&+kE^X|hA4$6nA6_kWmib;GlNWoc&(IrYx$#vEPpo8Z@vC4uk+LDLypQPSVq~o#{!e3YXhj>rFv&<x0#Rvq6a>cz<E$3T~Y)CMjP$zQ5RXHdJQv+t5j>J;^?o2TvIxx)4f>_dRE6oe+Kwydr}H4xXP{f1cX&Gb3$i)wq0W#GpNR|<2CmB2>ogj**LoGK-Bs)kf)(W0RiZD3o2l%8MZ-D1qyE*c+nLN_h5m()FpTuLB9DXDv<N)#6e(%y$%gnmc~!75wy;rnVV=>%eq{@LL>HNw`ut7B}MTjjdWOB#C@mZ#l>LAaZslwtv3}5lNm2%ScYipzU4l6pe2@8?EH}$H<|Nmq{QK>WyDybm^fhqRGq;*NJSdC{@VA`_oR~8c08lqDX)HR=Hw)~UCz5t8=Y&jj){yeU)iAZmvaLpS(3sr`qmonQsRIbXyBYa1kp|7GcL&2l{<~*)t@~o@P;uD)#1?sPNDe$e^JiUA~4*J#v$BET4+`9jt-R*CoKhx(+jM_7Ez`G(m64z<c^P1tO@s(ClD*jQvU_I>zW)<o3Z?R*(QN|xf{Pcm`5uk{GXy|IM69b3L-3OfSAdq9wcbODAv*_H4v-x*KTiP*A2pty?2oVW*?dR;OLPiZRqKMC+@P=H?})Jjv)sW<TKtqfckD6g%k41L0D=4-SE$3G0sJ{&HMn`r~r^XQI4=1<9T$8#8N^2wyHBj2d9uOVDYikbQlOeq13~Wti0K*_CS@2Bry*xzH{Pn+QgY)4hgD*q6(9%ig`wN>F#_)?bSqO8!i*$3axr>_TJFSq-Y{j5nL&W7(K^FHig||>gBlz<+Nn%-hT*$UB3AN3^S>%EHRqzb%mfpraM79B!^l&0IQhQB*dS%++<E+_t4TCtXyBo8W0Ls{Q<8gfY>K??|B8EIGS)>`U4-G)AHO+g6wGlRD84sGQ8Tvbfz~F@MF0oOd3;#%GzE9?@})7;J)mG^`uxgATc;tUk70v4{hyP*1RiGr`asHc$YtT*TC?yPgK>`5R|5MIQDIBG<9>bO!KBA8}7d5n|iQyvCuDQJ%h8FwJq(V<P3v$6z!?HO=ry9lu`PxOMnU~5X1i*h=Em3Zb+T)Hm6U)r&lK;LrcAzEyYLyoyRQj!89MKI{}gXDPdJ!kz8q`O#61{Taco<{BggNmi#Zn_Yi1`ufhvZl*aDFOa)Pt+TM&jBWfPCEPS5-EnD>|3Ya0wENRGhfBxlL5l29!e>zHTvUD)BBUF%^eSV4f0v`rwvfw8G7-w@>yAIaRqydDuM9<h5yl@4)8FA=kR&uX%$#T6Qi+FBL^b!GuqsdFWs*!^v;&hQ`K7#+sy2SNv^#=4NO*X43VJbp?<@!kCv0?5H>=;%i<H5V=BJSQHZ@>r=@Ji8Et$u-knIYW*G_WfW-z}-5FV|sS))Ja~A-uj)o!dIDA+mrt&dgO+&Omq<l|MHE+rM0_$M|qUI6a^WFO9{{auTxmJqx77*9kv82-4Yu)AM-`YYai|uhN&n&Xn`ftvsRe@5D>2HfF_jtUDu7`pj4R<Nvr|;gVMcFGia{5CNUw83xMwc=d_>?66`^hWSnhyp+(F1zFsy_;Y$DBUttX<qcgU{D3AwS@ILcc~$^augBGTcJ*;tn_JPmo05X`5^|pJ`*(om&jym#+dU#OOsZ4e!IZ8eW;cC=`HX>Jt-tFz!yu^_3t{$i6Ftn~9b){F)`{!(MM2zMlMqqw)Ya|ROk;MdgH>Idut`J1n{+E_Ae49$n;f?kv&UxEN9v(%i&1Zm@252|_pP06;HVMPEj3#h9oF2}iF%_$&tEH~a*6fI;E&I#AFEJ|#n`NInvn#Ex?SSp^@tTbCNR0@NP^OUy6$V%m#18$oyg|7o{XvYVUE^dX&_CA8Mfz%x_+%`6dWEs@d+@|vId0vHNc8ppnYB(yph8!fyOA7URW<7a}d74E;EXq2!2KpiBt$Lw5%@QjG}$Iy;0nahjA3qzUHJ@c1SV_5nta7CyG$y*FF#g6y8vr0YYnc$4(>0u&(Ra=UjL=1E08{W90siFLaFj1T6bUj&WC&*!MU_zX5ZM+wFT0(7jmS5D1A9H;@Kk0QPPx%yo?HQal^;ll2S*CoUIX=;YtznT(b1Oh)+3Mj-DW0ldhl`CRKv#$bL(4x2HPvG~hmT#-&=MCb_C7z;LkN`*M7#(L7(eZ>%W!mdnVO6}*xZj9RM6gA|0mrSp@XfL5V>K-v5A!R?&$CkTNMcGsxBjkG=BY9i6;}Zp-SGF~QR*-Q=xcuqqZWd-bcsLD3hlbn77+S$bb@5}Y61;}UWJey;j3GJ#J^zJmGeO+}(q(1!U%BCyI;yL&MDyi&#dIL{8J0)oocY#4aA%qa$-->%3Ih;a`aD+5mNip}hEA=L_TrbV36E|_4|Jf-87I$A)r`$h=1irYwus$G=+o%hD7NiSrugdSwANKLY^Nq>#--Bc%BmyPl+R@TCc+iVE_Or>cpUT2)~nc;pH<09rA-zFZc1>ANf_hB%~gtPzLWed_*Z}xcYEaMjNFa7N{qw|h1Q+I<9@{3>d9y>xPhvKoQtudt&99ViV7PP`QF8vueC-ksD=#~V?~}8OKL@hvHG(%q2_Q<J$KOPFUToPAI&H7rsm!>|JD<VsjP<gj5c`LF2PgrBq_m-I`fP)?n@FF{}zV=%%&u!L4N6<Y-HG|=;xD>SVjd#JQGE`Klzo(@}9}!t7w~&!V9Iz_?@cdaibQ!IKu|ui<NWCP@6%J9L6rI<CCZpdnv>Vb?O@lyx2q^Ac78c!lei+)wI>r9u{cy&#9G50GT+2JjSZ5?*rl9X!0lel}1I6$I{r4)w$z)*r!Y+wl&?U30!UuDyVW#6Z?)!qzr+nx6vIURncs4dGW;MR2MsuM_z2PVG43^XV8go8Wsbph10>!I!Vbb6d9FZSclG-9jqNk7nT%{E(yjnRk;5eNGPHZ1C88JctEn`O}DPRA1+b%fD!x6`p0|cv`lK6j!fSsZ|HbKs@n0qS(WBdD&clj3Yxg%?ty6+_c*yVu#KKsGf5vX0V(l~4&Osdm4Sq(yJW6A%`CkD1}SqXKyz}J6&w^{ivIZU50@mMwe_Z)=kV$RoDXN`rlh2#h^&B-$Fbv>9DD#~0A2tM^Xf1?FDw<bu=h2%TkXA~dYWz^x}(szrlM2F(KyQlM&W5tYpMXD=z?OI7&;#{S=6QiMP~xFNaUi6qBcU3@kmhPY$#}J5l?$m!or2)A`OB?#YvCyxP*m`kEU@3P_&_BEFdCh6etNI%|sKJDpI@F>2yvY1LFdkntn@l^K#`kGh3Ea>RzAN|MD0$Pdl6S_gynFISWl)2jinr4pJ)MQ4^Tw;p9X`Q^y7*DhZ)Hb8hc5ekS{_YM$bEH{11$SMj&fJ$!VRV88cO(E&IdWuf43z|erLVOUfI1wXy>Mna>Sf9GsvyIeV+C3DmZV`Qr+G5aoC?3n#)U%L-CHzno&!_B|2eSXbrJmZU-`0oCj2k|gr!$kU*OfS~jt=nt)V!OM}*_zYpmO)*N*^<=y%X=A-EnNXDQzhlatGufGznt6mc~g}yd|?ZpC2F@yJhJ=Wb589W*JLoeoEKMn^Xk&W{?tz8Rta6dCCy~#OGV7II*}=3|A~7!cCuwA@vXgUTGKW!KdXA~Qp_N8#y0_ornn^f8*?Bj2=w5F5Emqgmcz>sQ52PefQCXyKrzTjfCynkfq^3%1gJQiw}p=w+JFO#kxk#L)l#|)^~&J_W&}<8@v2+TW<kbOOJ~b{SS7ULcgT%_)qq2Ux+LRgaYCcmRa8Hi+`l)?4ZF#f?SgeA)q=QlB)zk*7!&2xqw^CG!SOx;WS9CR^E25Z<e39BurK2T+vo&=f+ck%%+M-aq#)p?LSN|}F{})kwp8^y=_fg=CEMzai<)K}*UyBXxT^+03$RlX{5g@!xu0jw(7nV&Ez9q^L$=fj)5{nhbc@PaMy)e!;)!l?HkkFLMNjR_9(8$-p`C2<X`JLA-tO8EwdT!iO;rlqMYH|KAGc<g7ER&LDs|mGDw7u?f37KAy2-(j`3t}30QW?7uYz$+QYql7RicIF#~`lK4^hP3o2Z5B!Q2M&fjVsBx5KH4qTe9JOi!IrUxAQQ39^~uCcyEo`B*5rcP$0&M1!!_1<%O;5j>jLjY3JLjCpZVl6({wfGQSF!(5c@z870Y2(1pd!MH0UeAFH1mef~f2B=df4h;l~a@oj=?dmprGl^moOMChiw>fVOq#Z<+l2YG&EqbqK0}}wgn6yK~;wW=}A1G*ayi)XNz&=tNT%?10iegkcMqPrWO2S4wsXtHk7|JM-n<@rokCXL=0GwBddU=dEwZ5V!kfb?5JsE(IGF4q!YYI?~NgEAq0ZP8*;lom0D1nH9F{mho6)`Rib)+ck1X;5><-1tg{|b6FLyhljA56ECF8#ug9b7vgsD8-wM4k-omrE5<T!Wo3Iu|0ql|dh?FL(5BBAPv`y{TTNi+rZ$(36C_ECO#M6aIPyL0#qqR*-5~RnU8*I_lxuh!I@`SOksgu!kIj6SvT)iO$Q3hdXKOlK3z79sUzhTY$&=DIq~fWDFRQp6O$q4vB+#X!8AsH!$@nE0WGPEJS?xl53bQ{u+`HgOdpa>%UIGQaLGleYK#6V8WA6clz6p<)+iTy`boWhKf$h8>@(J!how^A7(zlzkpJ}0&cktx96BL_Sa!EV%Qi>a)AA27f)!QwkFhiLmap)dCqe_!2~$5M~qO@6Vs%n>a!_&E#jr^agvkdq?RV0&`>;C-dw(nq!0SMmn`=%cV99A|JH8A@iv?<;*^Dz0>?ULM95KZtN9BM<W^j`V?b0nj0tYn*z5F1;^U-AZG;8R?UY_{(4<=2)VlkFlttBC%Xm@?_Z$v+VTUXX21SF_>^hP25X{UD+rABPpdX-{Ppk#wX2{S<{-Wpx8)9$GFISvH!V!BH19y&hel|^iN;Guqm3#`%LShX?jB#M~sfB(_fjS!Jyz*vmCYMmeR~D9|3c%!ZcBy=d1@e`MgSi*a$PC~i?@LT13%BlEXF~Qcv&fczQvH`FTH@8n()Wymf@@h5vV>Da^Odr2XHfk?U^3oO#sv1?A=tBQY#y_uhnzDaTG6^=Fd5vjf>5R#;0A~UQB7I%%z>i+s|wA<>z0p)R{4r^ktDe>K68SXQp%VSH$E8()OuS4_RIpuNI5~~eQOGSd1F;H0hQF%G`aLN!bJLc(sAPYwhh8O(qC>=4m?MZ510{?u{kq4!bL?=!19%<M34S#;ji)is9J`>ve=%cRXn{6`lf$)dd30gJ`Rl;(vz+wBROgV$wWd9pIun~6D;Wq3<s7y`zv`Io+3<20O)!htWgfMhT?}<y*`PROh-3_PQ;QuhVMe1A}Rg6pH_ZH{<vq~SYjOWgvlNmL6mL9)H8l-N||bi4NcHXFq5(T%?o#2lOxQPt0xs(4Bl;Vfz!xk%cp$xMEzAJs?PIxL{5_LnWB=aRDr)@s()I={s{xGQNUQ1su+kgdAvo5N>T^xrene$>b=J!TlW}x<@E@Y-UpFR!&{@AAd<3(;rl0T%ASk?&|hZPQA>O;9meNYH#|^mp2WC)&p4(}kifeSRiwU33#=~1k<4t^AnMh^nB<a+EM6bbP2|-thF1jkEgAb^s~J!v(d=8I#F`q%C@!Y8bA!EW{x7oW7oFCg2vQWwEB@U#)7q^58vYjp0MKOe2Vto|jkgJ$hMaSiYc{;@Eb>!m@*QR?pC3sFQIS{-Q+X9RA;Be#$Vv|3-`WPVuHNRF=3E2)LJaPhp7vKO9;|DcU1;x>F`}yzYW|G`mn7D%#7<PY^goqZU<$eHn!dX>sBUzd=;m#~Jfth#pfr)ToMdld3>+vKabrN>&MA`%9Dxpd!pyH?5XK-2foC^axfz78&to*hyd^EX$eowxh1_$g1L6UN4NZq5(9r@T3I&JYwdljH_?wU8ro-wT{}eoC41y3+ZZ~F}J8D+wQFB+tsgHE&Tr1Ve$Fbd+q2tx_^tA<tbXKl6=dm)bUWn>6V~F0*m_5<2t&>v_?XsZ4D2sg%4E&>k?%%FPWqp#(+3O~(O&D?gA;=T8K2+g{o&gX-ck}PE^CV61;<z|?%53A_@DHrw&hUn@W#6c_i(W~rmBvaH)JtMDJ)+&wM}E1ffGkgu900<6+I0T-5gdgpTov02??eK8US?k`OY2%dGuJ<jIiTt)*8Ci<$S_gb1VSGPGA20bAx?V~Mn^5XZ|ZAbiDhz$OMa2qHsq?W$<i=r{mMJJHn>l=mUDq>9lm5u0+=y_81$hzdU%BB&*gmH7Kl)h!VV(VfH7rM&JCt%vf)koqrR~bq@DR5XGn3aWz@LDF+&l_GYP_wnTYA_sVrc9!@6^BdtH{XT~O*pzc~!{q|THqXZv60t!7Xxz-XRW$S+WJ$EqBUD2)!;5<VAYjI#zPe&_{r1>rWPq#M_`YQ#eqqI%UCMSp#Bc8DQ?lj;0hwsFq%Sa!y3LtyuTS7U2>d@Ww?Rz7>&)ToIYyYhT#J{U1GMEXvw%bK@Uomsk6baAl6I5{dXEY{q#0fmS#?;mSiF0?~E9}33V<l2N!(L(RNy7#TalSijlQHxL#B1CM}$v|b*H(f8`DI+B!RZ9gQ+2#VSr!2o&TT)31J9#?ya8_>3BK^Zo6}<<Q23s2+#~L<AG0TX2#YMDaDo91q-nSys-*yRqPXKgRv9^`n2|8UJ&&*kCtY91cN={Z9H@?xlsTO04lGhPs5uH);^qdX$xcpo`<do63jrAF2J{FvGS}tN<N(?IKWf`u}E1+LnOpL8$sGoZB$rpbw`;V}GO}}{&b%vz!rAsOvhR^n@f$%XjgPk1_I~cTsT)3~(Ix}%F*Jrb6-0O>k;T<Np!0=eWAg=2<#>9wwn4X1#^B;fD#R%LRuN#Xv4~rN3x5!nNo_JPBZnOhc9Zyb|F8N#*WQ1tFxn}&b12n9-X?n1_A@IMFm|;t0RNb&vRyhEsM4H0GFtj4EFW9>{-%pPCO1am-B0(&U6K_?U2SFb$c-G?SB_f5QY<OBjAr8HKaxG2dSyDXmo?VF@55qZn2)7oBNqa<_JvC~{sf8&#r6+M2TJo&u#7vsf`f>F^jg7$;E65GGD*hROBYeR9mqy`ov-_?6I~BeN-maKQVf6JNPOlvN0&##@mhSF>BCsi?VDmA_%Vr9GnP3MC=AvwvV3f9bh>pkoVbFxmMxsnmYDRJKC=Kv+M8Mp}2a!V4oRJjlWonMn7YwZjEh41Rm3`V?aopf(r_X@Iax;9IyMRo-PRogua)vFe_mB`g0fbgZ$tAN)De!sR5g-&VYZ`KTGg8Y4qIf47#?9JHv7X_-dw7gWIk9Pqa!y;*XkzH?h`$9S4dUII*e)_-a0o;(EJ8Es%i!p`P92ftr_3bfk;TY;e`D6AFyyjR)#-@Mz%%?5ME7XARN=l0nQ^%s!w9(a&QTOI5zYC})GKqLr+~|XWkChw43Y64S7-?dqfvh+sgBp^M!PJlwgAk_PXNWWz@iC1h=bqm(X9VNGEEdOv#6)~ISHXww7$pm7Ml$``)*E3S5jw*aPe-)$hK!S4Vp-l1}(9Vm=t1}NdeW^y!ZNU975Bf%`fcckBO;-aVCi9uTlU8-2~*I_t=9T=R*zPz11KHBSKROI&{PJ8nD~40FQl^bA;9va9q!8#RFG|dT7%W7*1i=2!-Ws9#+~1_5R>$8Hw|g0xNLO`eH_CgK^htf`Z*2zx*j}D}S2@?_FGFN_R?SE_qo{ce!eC?4@_u{)HI}F9c+~LSf!`&nbPyI_-E5R9Oo8-s!F|c_{BKH0pQ~o<HHTtn}By9v|xnbf^LTUJea?&oj)1ZIUfcAh$w21*qO6Q)EDqa6!vf@#7v9lu{7A9NiH0VvegTFUzb8^tFp#sg5yasDCxL>zWL_Ku--s)Av60WDZ}P;NTf8Dr@6>+sZKLjlMG#Et0@qI*5=&Ga_GNMsK^rGInd;2O4N4u7aW)isNnj*m}Z)eism#2vg#YXG4<Q#9gZudgZN~XaU5!i&iu>dbPwv@~vbnI_kqb&240PyGy>oCKD9dU7YZfN$Mw950e`D*tyx7NKQ5n>HAt#g2XZFwlj>04+onE3_z~id{hZ!x~dm~6utr?y-a@jcU!L((%LHQxAJasmo`llk{24TuiMpAAOr7!DxR$+gR{dH;9C*`9%AWMtNG+ZrKuJ*H$j_fdu`{^vaF3n)cxpQ=pHgJVFNCFsE7WlzW;(eSnix5?r%-7^PI4*9k^h^96?KqWn#zvOzcGRfl^lHEqH}=ZdLYn<e<V9<L^O7h@s8Gb-S80B>7>B<mz9D9N21Oq<Sf9?FLE2TmHoS$<|jWazbOf48Gm~wT(UyJVbWMj{#|Sf7=R{Ih^F``7z``ROuW5(UJ-f6lezz%0H$F9265k-~s?=f8&!t{lWR-37D{LVtO|uBt+<>=qmSTYHXmPd8#Bpjx5(|$H|c<?dMDn6wWv>HB9V-Y@x{(KZ0^hU<a+}LU|&QBz&(lTE7=Okh)pNjwb0eDYYn8fzh+Rs8=<~j5h&(=+ea-N<S$`0jLDu_9cPmx;%wV8^Wop$a3AV#}Khf60tjkrIPC(Ii73RRU{lu;wF`jWPpE?p{#puS!{+15vY|C3bpi8NR0u~guDA0Fi>!!;Ud}6-ldBz3%ar4gMrM~I;|`r{*h!oW{ee$JJ$)ZSNWq}6U0-&E^x0;t28eXB)4(a+%k$z95~*MjGOH75Ef2!-N=ln4{Udf(K{E3(?i{<xBjU38XI6g9+6=Y$JXXY?WbTGbU^e)t>spM%N8itWGT)-*Vy|I4eobrz|Ju9OaKqG879yh7^%Y9?GY0e=_N``Cs@keLg59$B!>{%-No(p)zDo;czB_<7l)T9dtlK%;H9AaH*GS|uy>4Ni}_v5mY^{<G17TDbB$5V4`;Z!EkF(MH)DQBC&NwG!JC|ZX(dcgZTCSL!o&YBV9k`N?doz);B=i3ug_0($Z*PN0l8*Eb-#^#Ov7~Wt41BZh8s)ElzmGLC>FTwr{jIu&YYXy7iT}@-?lmfjqaBE=^Xy&?bZ~WStua+fPh2@Z*aja^F>%r;l%MeiVwsW1SIVZc7i8wlxxape1c4br{n68;Ne(K(RrQT1&p-wH#;FSZ!^22+tLBbm-dox26Ej&#y6jFN;<d+h6$;UG!R~z<<VcXbM86I`eB*0TB>&diNNThe(#)Jxu8^j>OvXp!$l7-9Kb!X<BnRfA*)@@^kD8p>H_f2Mc?qy1N60rtl2Ka5|U+C8@cDPZNlT_xmC61BfoWhX0#e1N(7Qtvh`O!UUo;DWYtQIoNt-Ho!+hu?qGXhu$C`hTGFYaI?btqR0u`M<iyd{9Y_&%l|hn-t$!DH0h7YhJW%=!w=6xWgB($LwxDjMRQUg2FOrZNk>?sCRJag-MaH|*4{RC>#?)g#xhi-7CDhz5qg0BlIg%DExv!7GKrZ6>+P|k7Klq-9;q0ZRNpALt@5`CLgmAxF1qRuT?@>~6e?JmXstmzZdo~2axQV>Q?##}O+T6W?tlm8`)kMdb0BgxG)8Xaqg!gKA$fPW-jLi*4zYDC&RWSrIk}Av@ajT~1o+u|YgheZ&W+apVR#NUHbgUmM4P#l9E`c$y@qj4clGONBLa&ipZSm)U9z(img`Qyvrs4xm5QElO%hz0KvaM{jyzh&?AEd<C2X?i@FyM<)xZ<aTXrgDAY*vkZuRo2V{13Ok{ZThiIeFXma3&2e2UJGJQ`wjlK;n$rQQj|S(I3izl&U(94F8+y%CU_gOpGNsazxx%3*a9#%~rsysaO-cI%+ryEmnO6T1ahiN<GGv%brAsFKl)}r{*SP-)H;7{PgXELLHgO2qWmvC=||(IVPP=JDpZd_|dGc)F!Kc5n2X&0%`Gp&`=^vMbRabWY1JlrvuC-iql9MAErCb=GzstP=zI<L%Dm)>t(?vj~YEy85{zaz8tR3adS7B!lmTw{)~zPy#sizVRB{gis6{oUX^3sp-#at>NeMBPN%I=4D=GVM4f^cwC+OfP#BemVC>yVWj^oFdk*l|L6LECGqNA5wZO-z;^UGv#N}`rCs7EbvKZdF>`?oG=HlOMJWC+C`;P{ZfiY}%dIQbQVUUH6i=t7px^g;Jwpr|pdlvWA#w1b#IvDbuoYKO;nukReTi8s>xwaHA5S0WAY7)-R|4(4qzzcy`1dv(6dC^4%<&z}Fd`FDelBedt@8<yotJ7S=3WOPW9&<1P0O`PQ1Vi2n2Z$1BqQdxSd6o%v1>Ga+iLtomON04Kqgs5T1zf3$QieR`1Q}8ZMZ|FKs;(P#Gfh|-<Sjy<JUvqRALbBJnyXo<Sf0PdELvhZ7087cX6uF;|4OeOG6`4GByo!eK%4#%LVsc7GOvsk6T)05vA()AQ)V7`tV#dIGtcc~KUv5cG2TGf84nYnP^<=Z1&FX7igLU>^EjS3x|Yh|g+kN!h#Ri~MT^5+i+CPLd8T2DDsq&+A1h%P`cbGOr-Mw7ws`eC7=icAv2nNiupts}&3eJT>VHzGfwZj7w?}NCtu>wkb6;O*K?w6*xBq+rLr3HY5r9Wh9h?NNjVP{YQFNa7QOCX^#@Rdu=A$jCU(pX&sg^3`o|_)2*($*lgei9EYLBcO^}b<bEA(_7*nutxJK_a9p>7_+m63tsoSWtTc8yF#MHQ378R{A`u(tCZhS0kFekgi{nobSLdLs67s~!OI`7r7>pw%XF*|#6ZR2gUJ)|;J`RO$-4BQOeaMbK-8)AAlShx<<u8ZTD_UdHoRr)mVJ=P$Ela%|}(AZe*8coh2Z2@DT@2L-eMw*H14P)(9HPziuE<A0YxMyDZKmt47NX9-$YV#O?5YkvTB0CE7cKmg5BSXDiP`34Lc8c;?|qq@pfnco%7xT~m=u!)&tsuZ`vEm)X+UU9K?ivNWb-E{qlWn#FfVp@gCG_>FABUg$Q{Q(i<hB|!Vz~CFJgU2&AN43+vGiNk%ZFaEe){oHdS41*3ErK|r^0uV7QeV%lgXVf;B8H7sM+M}&b%>s+7<<I{ICe-hH0824ICu6Mn*EJml<RKOQ5<wF^f@v;Q(>WOQ|$SM4{fm8;qb#RJ^9pSS<u|bP;XenNb<GS8#Ie{bPT%iiYy(wGtr7X)8WYQukfaX<7vxE?`BhJQ%T|7$_kUG_gnsWEAlj_uud0hT|_Z+YWFcuak_moCZ6tSm+{n5&(E~y@>v|OWnI7BO-4y%hU~@KTO=7J8+ot487s0`lC9@;vLa7Mgj4qlPsaMw$|+|^l`tObhUq_|GQ??EZ<L5HlKC@owa%=V7a@xDbF}KDY@1f>1rs1FP+)K<1PoB%;n9L&LIehe00KaUgpq)NM2N89Zbcp?(BNPJ2Pj}DU;u%E1BFbB&Pfm?W~z=(^B=2-W6)p?4Lo`*m&K<+C854*6z$@^uPR}2(+g3=0`)TVsh*>1@M=1dDNK47yG&YyQ=`cgePECVV)PRiC4E(~Y6$5~ewNj=W2IDSk)gYh$1I4as5Ev?TLJ<o0As=c3<{qLqp_f17_<hN(*wjHNR^EjgpC80f+JDL5C#eX0e}DugFsY>q!<#Q00@E(4*@=x_y1YZto;)!c27@83&7D$yKVO}$OS&4Abn8EVu*L7B{(km?<PLS?YOsZxqCSU+VWny9Gin=osvdpkN+(tXw`7x9iUA|9mk8zjey6@Mvoe*r;VKyG7iZVvi?5gtl8|)+$iyIdKCIGcKZT4H~PALow9`v-oD5VEh~iC8m6h}-U=Iqd*qxL_z5S^(;51wekxm7un)~}%2xccRsvg*h(89j&MHSJLws=1K7UqVfa6xhqH#w}tDkTA@k$)v^a+>42lA?1srfAOx;r;R9ST*b;r5bV^-!k<^-dG<yc6h!pv9=3Z2cN5H0E|My)7i?=({FKQ0%9Z%TVK9pq<H+^myo{h_*gW+t+CKcVV-!$$!&kk&(-rpt<M=PH&!^?Tdev5xcbcPvNLBLKKNli<EvE&FWCb!gsT4jI(<+@7&l4SZoJgGGzK3nvZle%;I8B%|g5wuH^B&p{QZRM<vF$6DhNxt&@9ztLkXeF1~R%fjX45CHPlc2ykRrUa6ee?|z(%232JPOB{VXc1Ai7<!qxXe8$znY8v*k@(1*sN0!KniDBCSk|yp|`nF8%b@-K{BcPNZaPcnB1RhL3u3`iC<(sN=_8$k$<h*=B-GLCDPOJ#1y+R*8jm8C)K{u_ZP#!Uc>5~r*2-Qei9w;K?oTcbYz&Ex%tRW3Z&h8IwHUH!cLrGe?MGx*Jb&C89H!hN60J<7nt!5QLj@%hM%ShuHeJ_P~id#EP0h4d0<pn7kSj0L^m15uTw<M=0D4j1!70YzpEv68T*6SU`{iqF3xsl8R6_qVjHVU*^8szOq4WGgzo!DKv8jA+G16+=7YxzY@XzDB{CqFxazJys{khv?OAOb!?X-lmLq&h%$T`7c(DyRE15S$F*&=uP3DKn)ab@<J=jNxp}=m!$(8P@2ilrpi;6fd%+H!Jy%qNXp{nA$X=W8}!H0KpW2T9^`+Uk*cGf_f+!Z@gO{OTQ2Krjf|xUNGF~e>w{f&Zh0brw%ZQZY#DXsjIcF=4f^vme!QZ37vv1bII-fc3#|Q`(|_>#@5T-v{cXy9{T8|SnVAwtjeHyNTCu^LnrBgCWwND>Bv{xwzYUL(!UKAuV_~vZn=WJLM4XbZH1`Vb7OPk92wdKTg;W+&U2N6^Do#kAfZed3yj<aFLN^#Ro+tUC&ig2nxO_0`@e?*{SQABReIH|>5+@JDiD&Zy1$B&K(HN$dC01@5Ei~uBm>8clLN$Q_)Fm7JZk>h;!;<*3?5*0Jx)W0Xx>l)tlR$>>J?d1?=y(*&X!S{Nu0=Fh=EKXzKG3o<e1nVQXC3JCw98g^cAcAx#0%LuMBbKu21;|(CGF)=I^oct}IO6aJv0?s1$4)$wtfWRfSa+M|NW@<{CjV$4J-J08)nLm&;Bd&{QQE8+z4rRUyc_r9@az-Ua*d(fcyanfz`&wAx>!3PIIU!!gE!UReVEBI54JxJ@f**nNffYZ-@lks;A_wo^Yz$1k${J8p5@W3~1uc~1d?l>vnpcR@Y|@dlTWoLm%uu@o7i-vmZm3ZsA|;w&kh8G8Ru;e=(yIa>sWaO11A{8gRFY4HSLXCavI-*!ZRGQ^N_4O8$Q+l+rWyf8P@Y_8{?{E#~{q7<)r7b!4e`E~U{9d?ZDeehVdt{lGkuK(y>RP+OMSN_`6%Y**QLl!3hKm^0(?;34E?`orvyZn_$K@%g?W;+M*jDhY0xe4kM=cy-VjYedFk%VYDN!%dI<z5P1I6;4^D1r$Tq*g$6RY*N)Go{z8B#Of)O5iwyJ8snBa-&4v@&6*Kyp&TQ>lLt&7I!Lb5l!cJ_OCbSR6$7sr~UU;h=<^s+8%Mv;T8^3_QpWb-xtVK`x;a<#_oyjn_)<tJy-oGXhNgu4X83-p}YBTco*d6NPz+-o(S2v&5Tf<rwyi&c4okp=B4pGw^MBMQk?dw92r`2FwL6pOq1DS-?a_`!+RO%yMUOeWFoW_Z3|bk)3=<6?eh22aswiv(u2P^JFHfV@6PdTeR&BnC95X43cFTQ{>qKHL0h&}2$WLnp*XVJUM=~-$$+Q0A^#f!@OTzjobl}Z<PXwrbi~n)rh2)~V;e8xP0{gqq?)<<+7!qwPLN1JvKiq>%VBOV@NxQ3VVio*lYRIwd?DTG7dMe8Ill^ok%=s!I%w+`%{AL_Yt?j8bH2q<HC~XZmTxt_7?Auqq`fbMl#b)$tE8&@xMd+?bYt~CR7=jDz^0OY8(Yy5BQdKncAzTzJ$&HXR)4}|OcE`<m21o@lDaBdQYF3M7}Gh~GVF;5?1u83gr@50YPp2-IcmB>yn^WLecxENj>hNY`4Zf5Nu@*sGSSOVqJdo8_=2|t`s^ZeTKD$xGbB@2KqJc{K^l-=fd-)DQzDU@*h0Pri{4^U5YNwj(An(ST<f(ZrB2#<fsNMX^@w7)$CmYVW<2R|E#XY}qP#5+UQ_&=?tyTWkii(nB!fBBX_MT|J5LWM`oTSh7KMURX=g?(ih(*V8!5<k-J(U{)MrB5KwcTm6UpwCtc{8X?C`}+nlEFz`I6u-^;*X8xX;K6jIxK4n<f}<qWTZkf4ZXdiWnVB_)2;R38QkSGEu`^77~<kWxx^;t0DUVlAlw-)D2U%Z%{j+g~awIp?jtmeo}zFjRe6<9rvMmcW9e2n77^ivFokTFJ{cK#B&f2&-d$;vK1{7oqbhyLiJbh!<XmUug12pD{mpJXgT%&x{^A71(~wq9<AW&n;ApDefVjWz^T7w12vm);6sJ2RX~u5FXVrGC7{0vxI~T`!aK{lq5|nOxJ1a|n}N{@rDoxCk+lp-=En=fQ^)l5uF=<OyBSk+b1T@Cg*;e=AZVC#H>(_JXR8>R=v&Ymjvf#ZHPT(xrqoXeH8ns8fpe$&h${7(=4Av2B|}c@A~86P%dZnj&sIU?Rh@`~A=&U8X&Ib+g7&0rlf8`e#ycmc9ogCy|6<opSLOK@@%Zv`l>j6O2Tj+W2-+;Q_O9%SBa~Bk=7@J(85BZX03V=|3nkFYr_DKnpN(sFh$o$VP!}(IupcPtAxG>UU+ReRfWi*?z<kG~)NwcCd`mbXI%`xvX~+vNcm&^M&49~|RZUk~L^`<T@D=3bir!RG#_2Rc$6n)-i6nPdxDVHcunXN<MO~Ee!+@>)zgRIiKo13fq?d6JVMX|9fV(y8ke3O=;;^E0Wrqfj-Q5+Sg#a8W#I4Jja65+QR$xAbE?{$Bx%=Z0VICv(U_dr&l(!6j?{hh&`37HZC#m#_F1^r)e-Um<mV*YbOMrQKdj+zoEvI}o0m=>>_63<;-ch)U?eW@r4k`9()H8K-AFl!PVzQaU!@`HK&?G}T4`tMX0!dy%-Ld!23td}Wt+y<NEy__dfwdssxar7aw-E3N{cd*+O%~F$lwF<|HEZo_<71>lBWKs}cqw8yb^=T-FO}x;!9S{_(kVP1#EvA|pj3N;9}6nKaJ;^Dm`TX)4e=N13s%e^Jo1vW^VV^7dF29}B{(x!$!Q@0{5=`vANDa=prx!F`#29BY2sh4b$te#gQi8Sl>&b#AUERFTYq`@=BTq+=qro5qI?cWO7P_tKE4yWd=P_Xxu~&q(%3&+1{*%)eK24LYcpO@n_gT{?s>;(lc!rag9)i&$U6N;rZntG*Bo4T_6)4U4!;XD;_(Q$CEr)G`F)PTH21Bk8j^21P)39Ou*;u@#xwGLnTQaTJle`y4ym&);#^)qo~+>dRlc$NaER$@hn3%q@4Sm5_f^yUM?wChwhX`+HPP?<4_wQDC_*KpVxkfJwtV0kAe1Pr6E9cij<xF!3*~Hj03W;Zxot^_snyiy%f^!FN_a-#Myq!Lhc%h6RZhthp;gP#<$^XC9S#(o2q7>)<g~QQjd3b`aaEl!#Zlb%$dHyclU{~*>N;OJ0x&;B4wbT#uNB#^XoOAO=Tsz@fk}hIT~qD<lAl_{qk0Y8eSnAHws1=yBgE3Y9b!18)u=-K1#S|aYUL<P#=54`fy0k6Fj@^p>}lc-VV6BXrMb{T1yAX5e1~L&y4D`^-Czpdc(0A~XaH@jj2Z>G5?*CXCBY24PH!kV6f(a%do*TAw6`D(Q8B4s;xqGlYG5L=nc+bkm<Gr(`5=!?h#DlI$R-(jiqCowY8CO1Ei{l7lV(LLg#^XE9a6T`xmD=Fkj<0v_!WqJ;qZuSOevw~uIs?#av}i*U*Yzq_D;%HFoGFl7muIe0z^8MZT0ZtV-KlNwza+32U6;`VUtkAd0XUHlhgU7soi>wb!fV9TJC!H$1ejf1m8zRWd{1=w)*3~<-rYFV}Y}PX3}CN)K<7D|M$HO_Gc!x?GF8k5jS;5KZU`vMa`_)1m(u1poHsBe0gzS;`*uL1F6}_kxiCNco<nPZ|u@>lYE*mv|Y%=Ix3(bhPKE*Gx~O$JlK3E*35R5=RZHwM_YF~|G)GDH5~Lwf}73z0`ptB^%3y)StJ;jXRULk&10YjrBZzDIuu>QeSSm@JvPr9T7I=h<ARbpU&?E=L%mv=&vf4y#^JXtSmyDNXGi!B^2W(IUEfwc@r0}-Mpj^sL=;r0Trs23-7B%6zlPb5*Yuw>xm&$qDGf;N7|4ns)2<L9m>8G)1Uz(%N<k2DmItZV`~}z=ZBhA(RP=O{sN!`a63#qOLOb5!)7pIg*}zXLPpsh=p0z2WPhH&RltF8Sh3F0I+u@4i$rSl`ttZ?iTC9x#d?K20B~XHdwhq*7D5<Gc>0T?-wjxMkT6|>8evQSQoIV));uWR~E~J~aVRTmKz%7*2bj%bbt$=5uhzL;H3I!aTXO(y*L*hZ6Utu`FkIU@%{-%lIAnZU>9UZo^W!539rcy1u2f|l99Fi?lEPZf`Zg-3%7X^4803b`u6ZokH%jd>E@qGb9hJgVWUZafBs1y?7fs?G#N&BLY`|7}y4bnBR)`+`LE!Y{i#z8`kITz2`+7jf+&}`7R&lwLPOHb(r?kfc<UTksXwW=6RfawvYe>$AV9`sBnIjQk+f!a_uV_pLLFYC}0BCW8MF5{rc_)T|G*C}9FuD__U+=v(0upt80Vh&W}9@WJwgam7`SbuHTMz0-V?(~v$fW&Gvzv);>s$Y*-vdk`XHD|2GBbLlGl;&MwBrDdlGz=_KqCN?$3FjqX8W(xNr_Z<iYI&!sG!S>ZFD8XY&!P1!l^++IA|}BdHp7iLB`2(WzF$;t1;Tn}{mbk>3RtU?B>KugXMt#(>tSNWMu~w}`Sf~?S8@T0ma`;hi{O^IK)l%{pj*ysM6hXoa}3(BYgOqwqqT2mpcXr3l2~MtK+Bo3a<xX*NI=sO+*C4P$~zUZLPTRSoXcoG$5>4NlTjB$2pvII`4GMfGPliB*U3SB_{D&2x$;`TYxP8U=Xf90?j}S=ztjDB7tdWI^g?<A?0Xv6t48pN^9-=8mDaI{op7R$a^NQ|`PBW%*XGxZg`|b!tP%s-0%2Gc1~GuBKR{5%wi03C1Bl0g$03M>k#XQM?;e_cP*a;26l;i4{O3q_xhLc++(~Hzu-CeC!eFsL*hN^*gizj|o#8yzp4<&feQE<&B?XnQFm-<lDGkV6SeK3HKmz&0^%&yXlnbT>Dm!R5^tiEO?Gsz~xR8_IQCE_rNUbJ#_TBFGS@-(*tj!w;KmNvk*3(KIsl9?DZuOm!@rNUR1E5{Yv8P~^HXVR~gz+OaR%99r?hz}9<{COlVT3+_`VL&42Uv+5ov-ibz1h}+8TiPpTX^1%$@v=xBXEr+KmC4pM5sT@%rzlw5sRq!@JZ}rJVn)etV^~}(Zb>zDGXDswN?J0hOrU4l}@mkLW843o&J`c|Fo+zlp2mo_mZ)kYe^DYtmC+z!xN_T(iaHJ-=O9HC9|mDufb`rcVO6U6sfNlZ_*wN87vY9G&|5E<C$8oW-FO2JPDW+W4;YJhj{A{@@#Kc?&_M+3K1oJ@k!QVL|NUw3#ePA5B*Nl5IG}?Ov|;#o5=2mL`0gkw!rx_4P5W5qojO?R>Z0C^lTGxZ;=YXtOUz5L+=K_o97Bu{4R+kvS>+~@N%yjmptI3x>wv=Zjud@J(i7#`@=K|d68VyLyDx@Nt|*`PV4jY_?svNhvRTm7j_Wy;Y2S-JA^@IvMLETiXRkzUGTucZ4_(`cKrrJ(A(5F;uee;|I$1whOnbbm{m~v2Np2GshJOWf_f$y(fC+4%`Tz=%(Au_T8q^Ry)s)NE8i{~vKt?QitVfRNJuMM5w5#%%8TN~PA;)A<I)}@-jLZjuV)fBFA@MhmNcR$dKPXIMid66{~AY;Uh2ACUYZYZ2q#1z7hLC<D_ZHpg#6h1#BRE&RIACS0Z=*(JT}1>9H-w|7F6{^Qk7Azba4H+HTtkOrD`0)YlLr_oB^~rr`*X_+Q!&P;5wVXyF}zTO;1<HYDND#(;7Sje<bL+9o4*}##f$$3k`MAJPr>6k-irTf#~1;lgnp;QFm01v!W`>sBt4%N)T0!rInN+OO{0@^h*c#x??yPrZ>5&C~#Fu^p;PH`ay@Ce|N7UVHX>{!Z}&CArK)#@w;wD+bWn!!)*n&nWFeL^~kKCQcxPyb-pa1H9J|bA=kx_RZO?Abeh8KiGQ~J=zJf;7Ds6!D`e~DLfOL*VX@p*",563532),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Winter",15045},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",153411},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",100057},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29414},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",16472},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46393},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("wheelperf64",function()
local oldQuality,oldAuto,oldEnabled,oldSoft=G.quality,G.automatic,flow.enabled,G.softBody
G.automatic=false flow.enabled=false G.softBody=false
local shelf=REAL:GetService("ReplicatedStorage"):WaitForChild("NYDAssets",60)
local sourceNames={"r63_sirocco_v3","r63_velaro_v3","corolla_t3","taxi_t3","sprinter_t3","gclass_t3","gourami_t3","eurovan_t3","civic_v3","hai_v3"}
local objects={}local pivot=CFrame.new(R.origin+6000,120,6000)
for i,name in ipairs(sourceNames)do
assert(shelf:WaitForChild(name,60),"real asset unavailable "..name)
local m=assert(G.trafficModel3(name,0x434a55,false))m.Parent=workspace
local cf=pivot*CFrame.new((i-1)%5*19,0,math.floor((i-1)/5)*23)
m:PivotTo(cf)objects[i]={m=m,base=cf}
end
assert(#objects==10,"fixture uses 10 actual cars")
local cut for _,p in ipairs(objects[1].m:GetChildren())do if p:IsA("MeshPart")and p.Name:match("^WFL")then cut=p break end end
assert(cut,"actual wheel part for detached-tail test not found")
local checked,checkedFixed,baseProducts,activeParts=0,0,0,0
G._wheel64Probe=function(n,groups,fixed,pn,fn)
assert(pn==n and fn==n,"BulkMoveTo stale or mismatched tail")
checked+=1 checkedFixed+=fixed baseProducts+=groups activeParts+=n
end
G._wheel64Audit=true
local function step(i)
for j,obj in ipairs(objects)do
if not obj.deep then
local angle=.015*math.sin(i/23+j*.5)
local cf=obj.base*CFrame.new(12*math.sin(i/30+j*.2),0,-i*.08)*CFrame.Angles(0,angle,0)
if i%80<35 and j%2==0 then
G.wheelGround(obj.m,cf+CFrame.new(0,.12*math.sin(i*.1),0).Position)
cf=cf*CFrame.new(0,.2*math.cos(i*.13),0)*CFrame.Angles(.02,0,.03)
else G.wheelGround(obj.m,nil)end
obj.m:PivotTo(cf)
end
end
end
local function transitions(i)
if i%100==20 then G.shelve(objects[3].m,workspace)objects[3].deep=true end
if i%100==45 then G.fetch(objects[3].m,workspace)objects[3].deep=false end
if i%100==25 then cut.Parent=nil end
if i%100==50 then cut.Parent=objects[1].m end
end
for i=1,130 do
transitions(i)step(i)
G._wheelAuditRun(pivot.X+38,pivot.Z,1/60)
if i%20==0 then task.wait()end
end
assert(checked>=130 and checkedFixed>200 and activeParts>checked*20,"actual rolling+fixed caliper audit not exercised")
report("WHEELPERF64 exact",checked,"updates","parts",activeParts,"base products",baseProducts,"fixed",checkedFixed)
G._wheel64Audit=nil G._wheel64Probe=nil
for _,q in ipairs({1,4})do
G.quality=q flow.quality=q
local samples,total,nMoved={},0,0
for i=1,300 do
transitions(i)step(i)
local t=os.clock()local n=G.rollWheels(pivot.X+38,pivot.Z,1/60)local ms=(os.clock()-t)*1000
samples[#samples+1]=ms total+=ms nMoved+=n
if i%30==0 then task.wait()end
end
table.sort(samples)
assert(nMoved>300*20,"moving real wheel fixture not exercised")
report("WHEELPERF64 timing","q",q,"calls",#samples,"parts",nMoved,
string.format("mean %.5f ms median %.5f p95 %.5f peak %.5f",total/#samples,samples[150],samples[285],samples[300]))
end
assert(G.rollWheels(pivot.X+99999,pivot.Z+99999,1/60)==0,"far/empty wheel batch has stale parts")
if not cut.Parent then cut.Parent=objects[1].m end
for _,o in ipairs(objects)do o.m:Destroy()end
G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto flow.enabled=oldEnabled G.softBody=oldSoft
end)
guard("wheels",function()
index=1 spawn()place({x=R.origin-640+4.6,y=0,z=3900,yaw=0})flow.enabled=true
local w0=0 while w0<25 do task.wait(1)w0+=1 frames(2)local n=0 for _,b in pairs(flow.pool)do n+=#b end if n>=12 then break end end
G.quality=3 flow.quality=3 local seen=0
for try=1,14 do
local c=flow.cars[try*37%#flow.cars+1]place({x=c.x+26,y=0,z=c.z+10,yaw=0})v.speed=0 flow.protect=0
for k=1,8 do frames(8)task.wait(.1)end
seen=0 local objs=0 for _,a in ipairs(flow.cars)do if a.obj and a.obj.Parent then objs+=1 if a.velocity>5 and(a.x-v.x)^2+(a.z-v.z)^2<200^2 then seen+=1 end end end
report("try",try,"bodies",objs,"near and moving",seen)if seen>=4 then break end
end
local old={}for _,a in ipairs(flow.cars)do if a.obj and(a.x-v.x)^2+(a.z-v.z)^2<200^2 then local L={}for _,p in ipairs(a.obj:GetChildren())do if p:IsA("BasePart")then L[p]=a.obj:GetPivot():ToObjectSpace(p.CFrame)end end old[a]={L=L,at=a.obj:GetPivot().Position,obj=a.obj}end end
frames(12)local moving,rolled,body,far=0,0,0,0
for a,o in pairs(old)do if a.obj==o.obj then local d=(a.obj:GetPivot().Position-o.at).Magnitude local turned,other=0,0
for p,cf in pairs(o.L)do if p.Parent==a.obj then local c=a.obj:GetPivot():ToObjectSpace(p.CFrame)local r=select(2,(cf.Rotation:Inverse()*c.Rotation):ToAxisAngle())if math.abs(r)>.02 then turned+=1 if(c.Position-cf.Position).Magnitude>.6 then far+=1 end end end end
if d>.5 then moving+=1 if turned>=4 then rolled+=1 else report("does not roll",a.obj:GetAttribute("Kit"),turned)end elseif turned>0 then body+=1 end end end
local t=os.clock()local n=0 for i=1,200 do n=G.rollWheels(v.x,v.z,1/60)end
report("street cars moving",moving,"wheels roll on",rolled,"standing but rolling",body,"parts away from their hub",far,"cost ms",string.format("%.3f",(os.clock()-t)*5))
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
