local PART={autoquality64=true}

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
local all=buffer.tostring(E:DecompressBuffer(b85("D77#BpvZh50MxYts?$|kRIrYQxDEWEe-*n^`bPcCCL}gHtW*SD+Rlr~;Rp2O!p$c)#RIC?B%>wJv#+>BNwj(qRrMvLxVV%;0spz&!iI=Mc6WC+h2C0h!t|%~r`nwk2WbVJ1)~KZY{DRm!7$pSIg^wU;<D9VOlulywhYF#Z|i5+TbW@MMcg7gq9lO}<Z7{OF@AmLycSoC-{#M<>u(694tU@K6A2}d_&`YmB$Or)N+Tu<lsYJ(L@kxUgqbu<854%7W4bVHP_^34t60S|gC!c@3D0AUmf5s*R?T9oYt^^bjLp=HzFM^z4I}T&w#(z|wQ$Du(wCaCmh_NWJMp!cM73*^vdXPgv`Z&_tj%h#*BE0-mWTC0f*${&>a@q1r940Z%OGIjgAogOLCyAxFaimUwbyxCdoScA$~0qb=U@H$vNWSuRHJkjwYct)9@2Yp{;Xj%YmBvAHA{9gO*Ndg)~Lo=+j~FDwqm=HHV>p)g!RoRre$oki)CLiI<bncee20zY1JBA{gd3h?yJ+<S*zGLcfQ=JuM;h{Z1wCd+xd8dbKN2eg%L_5NEpBa4lGb2QNlnegpvoPsf3aRN)<4nM17``vb0th_@GomX+$Xl115tBqag!B$At|l%PMwXq_z1n+bcw6(F++uPmS+=Z01@ml14Ey_76Y4uUQrEE!rcG_?U*#S+C8u+I+L76lN)nQWoNaog(Hev*6D%CB(H_oAT$Y)~xf@Hq#bUt8u2&R*N;JGv~ipV;a`5tm5o*RxQpK)1>86YAwy2$2$(zne^6DEL%&_f!9+VEZ_yxG+i)YGBQ&KhXw{C0|WKgW0>C2Bl&8nU}pXdYgX#{_czrh<Rz-;-k82M*S#evXFBt}EJX;{h5SBtFYUgqQrBx#Rhwy;PTD13G8k80FXAkb^i-mTg0E~lOfrq)*`h7t{=L4=HQcLn{(I|RTp!c2cI_r*itW{(Wmu+_@XgmPqqlWHu`-1gxTguX$@5GGYph+YEf~(1i{+wSM6~34&-Ogt5lN;_$j3RZ%fPd_kK*E{q4o}q-4`M?*H&qy#@ecCtav&j*Nwd9w~BwASF$(BZ@N+3JPw_)_s_=6VDH@gDB|N6(n)U{d4`#xn#k=#w(&Qjt_gjeG_r*p-+014GLcW;^3pTmyq*css6s9ha&fZ3sqWE6{I-yTi{8fBolU57d|N0SH^;-?*?bkwX77y&&PjpDV4${!364~?5x<Nr!RI8d^Ewr7A>ZrFQu`u`X~v?Ek8}=7`|RSY@toMi>HS*l;#svyuV%5mRl}<1Z5d?q^W*usVofc6s$FU`rqzyg57gJU^=Zxab*(vPTBfzGH`5y5i=`%g))Z0aOw%-1lFWD3$8RUS6nx)$-6l&aNhOBe26ofeO`Pk*2l4UFI8n`F3(+=Ftl51bnmApZmK<@EYSkEmL|R!WoXt~=xa!-+jXte7C^ApVh_gnYtF<|s(Ix4%IFa>rAzj#~Mm26i+}4RqjXk3GX?F3`oY^gs6t{H^>M8d2Ev?#qy)rv}_8+2B`}q2fLg}p*%^D6db#AIpcUN_IX?cqKLOrxVO<|v^iR8Y{^W1lS<VinzQKi{DQI6e*zeeTRaBfy6+{b0-b+!{y-<&l?rwV)bI2DEkjZY6bUbo0jr3neA4xF8F`|J+9m|~d<u4L_2Fih8+xnM3DzF=fB+Rf~(BKj4K1*0({y1Cv*UKBSk<UP*EP4}PeJ$&psBi`19eB3h3Pw2z!3?lbJzRC^zxZxdsgnu*4ST@IZc#D)2RdHU|v4lM{cAJNa@#EpfVOD!IhFsHOC?VOE$=f#Fn@nUiNs)WH$k#o_!X-lk<1ZRAFy2Cj2FGK-P{C+qWWIyO##;dKoX)|~_&n@FARhh*cHu^R{@FsRuXp3-3vs3|42?VtEoeXq2$XoQcTl|aQ(JSTI@gN9V0b#sQ@w9Q5LM%vk!NErWMGu6ph5~FD5)^L2vRVqkirV{03|pWfz4BA8Bc4qOlJ(k7Sqsx!?Hm`NT=bO{;gmIBv@etDOiC4O0=NF0uD+{kAji|O0b}Wf)togwd-}oHq$1}uFbU8JZY$8U@~ys=i55|`4TFH1E`?X0tJ+CfB{OVP;x<Oia-e!Oe|1ANdzSoN+p=)0ZJI4L<c2OC`~JrCKQxbD5ao8f>H-1DlmC0_007e@y=Ms*INvA+!l6W$bO5r=JR&r;&&nVl$|_m(9o!G;NIAc9tewl*pW;=^Z)bzyYiOr0CtP4<fQVcAoc?UxgQpg`T=&}#imT8)GT@{%0*XYe03GowBm}x$B?EA$FcGxPkFp;g!*dkty;UQ78sB+J+IUnc4_S*o0QOn>55^OMQD>`hCjpC%g~i!Yq2{m#@1Sz(&bELXrc24Rut3P|G%X4hTT?6Y0Y2R4J@opFU=S9;_HcBwsT)(%wC8_Zcj*4<Ud@ZDI!PiMK+pg(!;T$6FZTwrjS)F#g?JU^1+!%EN5LY3#B^IHdactjBl1*n`x#!R&D--IvLjbKa4(>YcVK>>W#%N%@>SJgUK+MmM;&ntu;TP{(akPN^{n#R<*_U2F}mdr#9rCje`@;={#@ycxN+;9h|`ZA$~@lvq3phaojei#ul+T-X7U-zR>0#*g5ER<I`{RA{)v6Y?0#}I&V`cb_1F5tn~4vH%r+<*WNUmX{}hj_P)ldy+W1FSZ4ZKotHK#R)`X!;E64X>lJ!hiM9_HskI2vYA41W;)t>uRfv;+LSFBH*-81j35T;m1H<g*q$nsVxNZ|^!i*U{*t_>!_Z=77B-gR<`JID{^b8&^gi*0Ux(^=84Hv&|ZsRs~jY*Lnio80pSCwUZ8;}oiGkGW*&r$*IEduO_JOfo##Ec41%4*w)`~rRn=Q*7I;>M(~Q$Cf!XlxD-L1;SMn~)MmE{c^)hlVkesgT<S2XY?rjgecZ*c=|B<YKj@)`Gal4)kog<?W?nv1~EqI|jJ##CaX#vsswq*E6zyt@wuhbQcYt!oa~b6zknxL|X=mit<+6L_C`fgJW_T-u4N*2C(nU44HHx3w*P2!q7&Dh>Kazx<!$HA;#V`rZ;&Kd<sLC|5XQ4$i0zea&Qo<+}q5n=iE9Qqlj5}bWlFb4O%9nkcSAs!D<Y*i6iT__TpT1j<Jh$94bIC@Kih8HX8(k36E7jwntuVk*i6&SWCrd3<D!yo2iz|1>=&9Ul-ZJ?jy2!I%BtmBbyM8X<i3I9`f;x#+-WUjvzLjNVlO#ws<|x^$eSi!`U9ov*s*w@6A@~YGSp`S?kPVjb&P`OUV<RrLCS?Xx*B3sA+d%)mE(KOLf**(^hMmVV!+n>x9H8Uu9uSIhC9iutx7i%CLn630n&(ni!6Xg->?IFQeMkSku?qS~Ur0YOlSzezqE4iK~gXmy9+^SgzZeVD~E+S(D<E=oZ1x=4JI>TCw%M)pXWhwbeAMT5DFbREjM|ueIpC7sXf0cKrB<i)<XUO2xn!*kX5I$kEt&TL?5QRJ$WNukjYDkMl5O=B#4(>WlAdJ29=8rd2M~6hbKjBa|qcbG;Lr*24DEI$N79t{29a)*G^cRO?QJ_>d(SHghpZs=uG-4Y5a$Ye*~^%NC4X*;jil_`!%02P&nodVL3K8n%|^6Dm+AP!geoTr0E@CS2gs5f~UjaYaVI0-#W$2mys#|7vebs=oTZhA&M?I={}D%#!7-V!>ESb=5LEk>x8-TI+?Z8o*U!STGigMMSGsGdsC(>zZs`Fw4alI%6lYf2r-PlyvhJV_<Z2bXZ+SN)Hc@PT0LX-_!Y!`mXaOeDfz6IhXvI;~cD?ZsZ)vWr?iwD>g|q@cOxC5Z~aU$SINI<_81^q!33QhB$_Mn+{`=g3?kW9{|Ne=xV9Pd3UhR>q@atHe$!U#tUiawBPDUnI8(}d7%!-*n8M14&i3mHq#7Enoiix$<~cIT;qb+4en_|{nB^eVDEi~!l(P|K=D7JkA+Z)*KL_rYF4qXq3yMw?_j_cY~1+9q*m&eTz-C5am7%QePP1}3>zLD|A8YiWuDd8Z6kGaTxEmPfuV}UI^Rk0T(x>EJS)axHRhhiUIcT4NkCUc00AZPV=d(C$jAsqfecV1(}?6DkMm_vyhF}G)P+nEtGCkn_4P|k+xB9yXgjmN^I}Y9Q+rzTi+YE0bzWPFrgLqYty<UXYgK>A?2?c1m01s}I@q^1o4UTOS!UU8P@|Z|Gf!DY%X_y;Up{`e?sCyrYdO=)T2+<Sx>Ri`E))=jD;Hm~`E?^o(+Qi0gmhA4K81i1C1`*Os1zQsLJKg3fmUe7>ib!q7quBimg~eAn^`=$5JWd*Xt2TAAZpYqV&@J+mkhdP#4l{9%y1Gzmg$Ygjmcpo>LG~M5%+uuP5<pdj9@m$eGx}oM`Y(e8wY_vAke3eW5?JX5C{YU^$ur4Wx(Z#+8gBmece(ay-^HlC?0~4pE;AKJ{>fPTS$TlApl`2@%S+7<X#<f$`hk-*6zZumBM{R*YQ*oY{@O$&^apJRvrgMu2Hh-Ox{L>nIjIb%S<qo;%6JhZ8O?5HW*4z38k^YJ^!hE8I)&|qd0w@_nOzdvI8l$nwT7VJ4lbq&|rcOdeY@_eV8FAl=P}#YcsyA7ilD#oTnzb_eI^-$i3z{9DQLyqM7yK0$(32MA=#wqwKO6m5{cGWNR>;7L#*Hi+LrDDo*$v_#Zj3lu*sfO6+_5(cT{tDRO|H1{E7ngbh@{10qZhcrXGA7@+fWAvbL=NZ1<9{vx(TXY@9nLGPii`RW_-h@%JbgAxcKknmtby*NJ>BM+IQPshxSq$WUt4yG9b5+x9nLZE@kgc1czC`}@ayl(?Ip(c9*@*y?tM<LDFLr&ry!i|3&hLNZFd}iFljazislFED=I2(EoEu#dHbz+==Kp+l+=yx1Ro$!I5PM9P>acaWg1H>qH9=MH&TjI%87Rcr{zRpxp6qNz^!9Tq-H#|CigJAG6c{J36^kH7TgLVhE2#~Bm-w1NpbHn=Z{}jICID$O&+vX{8qXL|CaZ(l3oLq;&M+wJ~>}p{#w)Mi<y_c>JVy~pzHh*)!bw>JEa?bf+e?IMwt5&r|z_BxDXMZETvpai+-~<AGaC!)aU`4VwsF9ZmKMgk2$Tdhx1oPn<BmX#vAqQV$ZuW=Q*jP!el`Z6GgsU}j6kBJde6|INB$}G7+T-SNG{5~PgnN=idN~@s6p6l%`$GW$WKM7s9|E|zi7Ein+9s+Es28iwW>aFtZ9II6b1kRNi2!gD0T3ssYL09puG<#VxAzy?5*&@)kKNaCI_{f38|3rx;W9=Vt?CWb`6bn|x{Wf^4qGFm!U3b9^}b-iT&DY36ymO}_I0*nA9-r_R%aQ>_I#WRw~*H;uDM>4jcc?@Z5?r@zhYqre)yM^Xie{Zdp&U!b~ay<F(ujdVvoi!O>uVZ*F`SW`4XJj49hewhI$9g*p8g;alU4?{-yRYi!YKrij?NMEo5LUm1-*$4O=oyGng!cFB!!YS1$MU4Hq$0)7nJ>SXQwX4w!H&_`<;iECvCCWvoTWGNnjlp!5M&YY80C%!Q&r355_!GOOL3X&AG&YK*JZ8fIy&H(#w{*kannYSr~#tg);!5~>8HQv@Xjs8BLN2>~TOF!}#{R;ePoxwKhd*XL=sdv~_i=HKT1t#x1CTDv{G=ARlXTSEb$0;KtkvOs==4>5$};+zx!sNaD4Iw84<imEgrF{DCPJggYI+#se3oM2xqu8ABsh^ot}&TVmVdz$9nB1TY|ofMg;B~FlF0tZSIBupHI;z>+&aKZ^AI2RPn5<{Dwk@PL-9XD%-9hY+lJnvOi9d>S^Wlla9wzJyO;%P5JC}H{wDW8g#95r22Cx>E>5W)z0^AL_-$k*m`QwLtM123#r*JXFUz--3u6erTdcfPYPNijwJ-MQc+oQ0jh7uVQ(bs5EQ+mMjDr0+oq`GSNCgunyS2_EcmazY>fOi3}`WkM(sPACBd4wR<XfCmx)p-)0Wz8ymK4u_}2Px#49%P1GdHp?)kfuaAnd)3ERTPp8FZMGQ04o+ERs7wnW_Q=PHUByY8$z&A&Nh1*v5C{bNzB|d5q|t+n6}(;+AMxD5LXk4$9L~urI~#BNN=Sacl%H<z5UfD#f(T$hi4%k!1cDT}K`N{FwjMIOv;g|uOFp0PT~5#z!F3?e$ZmkIXiAU>aPx0okYKg>Mq+683hW`rFVojM-Z-VKLU4Pd7g+?rT-&>BfEsuhbyO}1a+#j0vMO;CYD^y6vlu#Fa(mR_z;%8lbcfzkDss`ZH}_#m_KzFMmR43=WaD0Db3c*Qnlz<zUlVRypWe-$VcdHH+8}+pHps_)d<}hoUemi>GtAz7TL{O<=y;kbq3`N=TPMfudLb>YDC8wODoeq~kk>^`MQZcu9xEce>+qiMQxTf%yp<)zYP5;-g4azZ@)PPfp5bK$gKg#n7&JI63P|AqB`#Ct1S}}Q#^ix|X{{AU(sC^cTy3snXa)3s^gfk>1YSUWmOZAnUUlF3S`*4RyVqkGc1wpTv&4@z?OJ_``uucr8jaRy`WUL%snKXO7+)X9aT>>Q{5l7Jo*Fash24@tcjr{{w+`rywij&=zSMGN!Cqdf9zP7#;f9g(uzw*L8{dYJQ=2a2VPDuDINuTf-$Drdy1yVPZJpD8mM<@kh0#g5?7TMK*?3wqR|?%0`>E9U(k`lPVTBv~gft#gzLaf=tiJfFYs-;EHHD;H=qrD|EUw)#>aaCRhRupHY0Wmp4YD{7qHy+4KvL$J$?BhDDIyZ*dJ=~s;!rl|rMO9)7j68KBD?cLnIcIfGT9%Esy%v<I4Kn<;<cj4tFrp0+iKGSoE~2MPX+SPgLd&A9v+xwAwgSe3)c{q#|Mz}zQGW-BF3%r^^oU0-gz)Ifj}M|uxSxeG_W4rpm0w)50b|m`Hn5E(5fiahKJ5k@lEv-d8B^fLHh6#FDddislVtsn-?vtiw=_aq8~@j*~I@UrSl43qc0E-;^~hSk!z*}YFk`*;=C+8OyNsQ^kC_mYL69Xdhh^t9`W;`KHP?eNm)1>UW4oUw|zeQH|0KLb<r6@-f=ol6vOdC#s(KR4DQ2qHeqFMaev;^w@&xEiEG$AXnIwP&3iE!k93WPsae$~$=;xL^6$d+C7EP{T?QH?n<HZ*B&Gbiyfdp8lb+gwV@eJ9R&#2qJ$Bwi*J)ujIxXz16SW#guG$_7%@)NK17`@Fvz?c|AxqS3l&o4(f2D9+MWJMRTJ}y^DWt9Q@>F$BCKV_`BC<o>6JhDR@K8&smg3nHDY1G<J1Iuay4X_{(y_9Hl-+fey*V3jleq#zj-g^3VQea(t$rKyZINoL@zt_=v8UMQt5IDsYHdcfTQ~nk5z0djF7jne5fKrQjq@OW({&L|-^bTdUQ_ClJ2djc+#2Ug(y!aMa$dA*OKMNm$$dF)0i439lv3=KJ?qQ>000001mi#$Bp{Uv#ZviT*xU!yWsK4Y&ZLuA5`-a^G6p$g$iTn=00e*l06;f{oDP-I3Q*lTbVVw|wtB3g)L2m|{yUBL5C3F|ovt5YJnj>^&wX7)(O)uJ1merWunGmVv~&{v0JqDQJ4jpBvB%x@6{k*>W8JT+YwnO~4P*3HBHg~<<4d%5KF?V!8!nnH+YT`HZGlVSxaUv}A0tlq5gu2*i%RfAGxaU%3e4dv0^{Ke@qC0^{EWr%d@)x>s~(E}G#F|5uzVtbL@|@pegt#)%hzPRk~z%$s%**fy?|A{mX}f;__xN$+*M)Rn95Q@X?Z}B7N@-qF2si3lLMjwM66=f9cWS$0iYNT{5DQPlb-)rE?V0Ur+z;_nHjIs5M{3i;`4h;8y(a~p`VWKt+xRwo7?dmy!GFN@H-J7<PJ!;DhTuXGVYe6hb%^@13lhxub+&>e0i3vT`TP%eOhglS-?xejm$4Z47?36<;ogz2}zE_4Yvu)J)v}G6_Qlh(d|w`3+%}<2s+wu1K|ye)w})2w%j`y`6fu&hfYtsEcstsQt4s#acl>3vaYUr+zc7=3lOOv7MaJkoHjqB<HDQaP<P$Aeb=MZRILL;5Kz$85d#u7a_+N7eHuf50CWY^@=?s)ZMZ0+i&uZ|Gd<Z2y!>FSz<RKNp_eD9&+ylU6+a%n;h@y37fGh~`<PjLZw|ySL-k*W*!RsaPu0#NjrTz%>dkdE`#g^JYUVv{a%I%+CpcHz%G4VAxL`Mz8gO$9(U(hqn9c#31+<MP8+fw_YA3wZj#d=pS_UQ4Ip+bDwLSIpucajW%-(MH8}UAq%e<M;I1eyx?}dS*E{vh`xb=Z-aOcZ&sq5UPuy3E62(m4<D6f#e`4EX*HS}|Q<gY}X7=bbK-xBOMSo3gRYw~(iNqQkauIarGr1-g8M2>UKI!G&Ip(dQ3ZUsPEl`c%+R3OgxFLb3m8|TtUCgar(DAt%up%j6NVZSi%7%w9*+7#Te>gCGOJV$C81ZUHKgZ9HBIf3nfh?t`1wB7|nP1Q+wc$A>z^wy3KYD~D|+;l$;Ro%Oi{e|Asamy*>$C^VArzrh7+MhTf5s_gsJcgP?_#S_SNDN(T$RK02ica}XS3IR5ELCZNI&7YInRqM<1EI}#!6PD};84g;i?)^)H9A|d5j{8Z!buZ~QbyLWP<grV(ikP>rn7V5u7T62S74Qq6@)l{#q~<ANKU8hp-C>4K8?^=%F_{rGF8GAY{SbX{GJpua?IAKqJx(g0O+|;K0smZ@^ov%YnjUz=izy=ncjVWF}aCD9>{aEwlM-Ri$0Q$_EW29{hr&Bc3s6Rxrl+*sBdYtg!-EJA^4{c!C>I7`1A7Xm7GK6PN`|p+sPXVOqP*k%aZrQMI;+Wlmpckj%`}>+)GGiCJN9ejJh*iiAg>bIgSwf!BqmDI+$~9>7%G6x=OQ?eZw+yA2MmeUMtWX_~#?q+vs6;TFDi6OZyy(4ZU+f*s(|S&}4ZoCYNhpvpmLT9|O@x)x>y;SZO5>NdZ`qmnqbp-VDC!V~NX_Q{#T#odcOZx?XdWU^nkQFUUi1k7`q;l=qyKFk6&PU}lbQ+NW}B(M%o50&#kT{Z$tHqW}*z8P1{|(517el>VE;>a8i9+FWU<B~>qxfXEC;0}fh!wEST6paZ`QJ7G0!lmbf{%!kQ@gOG28lByx_rw~@fGs*FRFUqYdWpe8N9f-i=XcMKKF5W`kJfdJi>EC~#sX<Lss1KkeoYS5Q*FS@T-7p0`7r^~T;^1`t_hg}!ZN^VsO$5!ge{FLp$C6XyJPZ>9XS}KeKTzvqad*7m=+Pg1ViPc(&(3;nxk&AK<Q$L&{hY^Pl3a_JM@*qD5x~MCB@3>EDovF<J-8zPMAC^VL&;wf0WNZEkb#s}*G60_^{N`{A4)ByuK|U#xwjoKPpS$q_f4{=Zp^WpK@T_VmkqyW&etW8#TO9M!}HzE^{Y6nE!YBa$T!}EY@v(vv5gj%4D--X23elswhL@QP^8XY2Y^k+Xz(WgC~v}XK7JTGEHFy+TDQZP38;%&4Gy!~bwP>1)#m_G5g`GDHU}A;fIsaRNNt&>vaw^7Dym(Y6}xCK{mC_i=n39}3y#6y^q>4XDyW*R(t8zsNPQCkT?pEZ{f)cN-7Wz(FX~QN2%m>YoMzN;4H5=a1kmwvaSoz7P3mS~r(%GKlv0BixjEBv9~mmDUC}_{elxz@U1gNBe&KWkyNbat-TV6p8iaDXl`^I{9I9E3J-|3O+O}sF)+i<{fX^20qH>c(W{+bOSPvNC`u$6nDL|_E7F*md?AsF(Ng65Wz|#TN)dEoaOziq>;=0~^3*yN_HTLeFv|m#buXG-{J-Y{hlw#Y+Eo|yFfL3Byp;Yl5fXaJpw;|!!e5ktiU{#f1@_?(X9|ax7OnXmusYyb1>r6}A*EVakNnF=<Vc!l+`fL?>1F>Qt{EaG*A~uZZB&k^-RuxLosijiBMlC8WC3fsla&a~$fcZl*KsA`a`LG%a1Edd&D)FYMdG`SA0he5S28qc9mR@&auWgr924B*>jWX7W9~2HisMN^zPlR;qPdNNft+4Q$o4(B~GMUTA%O5=aBx;6z+$QCrEaSx!6FRQmAz&tzeEscDvp=h1<O{1dRt1O^osUDy74;pEIt0*~Kl3yoC%9s<z0Bl{CyB!XN0-NE#>#e9@mTXwd`Lv|@!AcW`KF7hVdqoyISzw*6naN3Xz1TlQ79V;L_Zug%~Pa;gf2;mlFTt~|GhB2{JjX@YkV$(@ZRa0mguqxJg)vs<S|2Y;Mn?6EINzFt#<U(#nQ4lMB|+)NYt16>qH=Gsn&Vah}hy$7mXNPOGPnz%;OB$OKidf%YMngx!sDNk;M4xow3X5Wct(D;~V+lfSj$R@ppL%(t(heW!LGbqAM!1p|`$cot;eII-p(GSLnXu`T=4c)EWwC*r~VR{d$mtIC>ChZM`SW;kw>1#7Bt&Hq(N6N|z^RH768~DUXz6Plw6fuBumW<tZWWvoW@}KdsKaDsLBA^^mgKhsBe2ub@Qnq%jSV!3QP3?6in-yF`VC=Ho{LUwUwu3BT3S=!Ghp*5Es_cJE9v6duJb`DhNNyM$4b`74;P@Wr&SIbCQY^Wz^2XQ3pAl5F>>ttqd)7RCQ%#T1zXBUsM21i1(duRX$PGk3eI;--Ifyz5j`Ln5Oz0X6!CT2w#LUl9A1m|4S7NHiH9siXqmW_aTL->&Ib+PGV-U*)~9E{C;qSyr|A_+B$-KjS+92|#|qpD1Sy^Pa|<*PYR#b1b1<ebR|FZX{kuyM#{XHHxHrMT;bCOD|F(I^m42z@{n`xNd8@E;<f)4R3v0q|U-@sfp|GjiVlvTKvjc>XGQH;d#W~U5>Y<c5myY#}ix!i9)zlB9<pD4_y)q#gCL6#2$|T39QWcDgpk1W$%i}+){<CQ>1kIY`rX^3Rq$SR9}<0ce4E_(6|#=MZ!vHl5Nl&0LDmq_W7_jv&uYDW)VfS=E*H^0IpoF_6XX`WIT$IZDuUbp}z%amipZ>f&~JhRiIi{7NP75@NcJ0z%9Jls4ELk=H9!Kt`f$9_33mvo7pQIu<UvhD&g(BnT#ebkd&fs>t+rMr&al(Hl*yT-4R}`@VLS>uPZT-1wGYGZxZG(Ty_(o*hWg;_|2v^#PeF+s=z8?ZXjsAb0&Ekj8KSYbo?_?5%tq0;#&f~KV1=kW8XN(TdsLfy(yc)bdHj*!4`3pAhj9)la9lX1HEbl<$l<o7sWXmzMi$EO$e$|d-djbWPq^l(3rGT{{}haSf^X9)VS}pslGwnoR3q~9c4ycPebi((4#`}t3d_a=gN33^)Gs7vW;dh9Y&P)t*Gv`-@ciw#Y-sOlFS9+bgcLk(@A`K6lBY&dw2k_!*G%J%*#OqYV2PB{;vWh_#Kw}Tv%Y2RN*oij%gjtKU7S6x!~?6$w!E@I%Z2}6u9FXjDckT@#`bg0#Z{<#Zqm~wE`&gve9+%N+ncW`K;*FH1vUYu)x`F`4u!+mfvO;rOXAq3B3@F<*bhNU8Cs+1Mi%Bc*qH^F6R<Vs4+gMpgo`uhLfdk`mUU6_5n?R9y$hdV;czH5c4VuT_-6mBMX<*Cx(}GN*Z}KHP2&D+l#2lt0T*DC-KsNPzpmmVO1%!=_;sPeB)KhnBQK<3?KnQ{lmJQUCY&Z2u<w44Q$hosFl<B1(UUZnp7d0!@#bKgUEf|Vy@w<ufn3A8dwG+mR5PGPKr&W2KxS}$R<iO`XfTATw9HdRYoI;S)}1zhml|G_z&nF+i$OublE4oFZ4lO9*&m;5aQwEr7EpBM;wjMf`-(w-W2fB24+!$GtLKwmP9@&XC1}$bpnw%sJxs6Ihh}OLDQ<V?MCRo2T2n}uvl!NS8K_O%Uj`CmNOl-N6P^9^EUP&bbJnceeq*yq46AJIsGw((Bz-{nin?z|NKYS%NGlP1gVg(+8TeCtDJ}yBpaZ?TIBpRi+;*Y8|*)+EpH?^?EsrXbpdfhZzSgIEQ6-rt^a#`*TH+;i<K^A@Y}DDQI6+LO?%;kIRI^qU*5V)MBuF+rRrTG5ZgC-CsrWs0Wx*@LED1eFLyxOUXnk`?ubE*U^f+woD4OIG-@Umb~L?Wf(RD8r5&RpB(zb`w8^GB@yKRVAIG02Hl1V#fn9Ku{A+9k0Tf#5QpE^Jj>eY=o%8pC1PFL=b2P17Xe0=swapb2y>J4W)J9V<;W_k1Dvy@n?L+>23OgMgLk5w1NDUVxqCF)PCS}#X|7M38CqHz+6cj)FHy>qD_ww0v_bo)lON5o!tt8qZ8wBp70J1XYiG&#_|LF~z$_Y=m+Od>6kXLxhWgr9eiqF|%AIoE!s<w_dAW+q@k^ZA$kSeb)8-45M;Ik5b?m6%}W~EaSc0!}VCkbHUG<<LY3#%!?y<`*58`ga5-U_PaPnz_GQ!UW$!AizIs2oyr)9J#q>q*JC!677$BwV`fWS4sjPgbD-==fa5Q@32H1(MX<Cg(L;n-F58ACZiT_<1i$TgZHUv78)CvZ%~vBLLJ`u1G*~CrKe#<Qxdn1)bm<M9J|ArNS?vG;vyKD<z$gwlzvS0DQ%y+j$J;IHOZ|Xqhr*Koqr#zMQE@D!$jLjr@YCLKH_<o58hb+}U19gIINc?i8U^2^+a1&_PFV;&fq&Q48{eU`hUs$~jITqlMfCGB9NAOj|%m#%E1P(y2>&2Z|V{C7MGMOTfY$wo~Sy&AxZvIdTZ=jwD_MN26PjU9<7HG~N4lEu=fW16+umBuzxMjt*xpqFgBWhO)#Re+bR4?t$Kj-P(-s0fDAQer1yfyxjQ|L;`DDNi9V8oARY;rmlE0_lGK0j^>U-C|Q;M3$Z*@b}xI9pB|N`75uo=t~DSyJIEn$UkJ)WBs3vCW%E|d$blUJJ=jPGdy&>IC;e-_QgW^cygB>DP(%#TQ<fu7`7Yt#-bH|pP(r89iu5I$lmNa$;R|S{`r5xK&gh<!3{g)8oWJBfgEUWYxn?|gIli^nstjvhvxJ6AOXGw1QMFN;Q~)oDJC|?A<9y&+{5kcg)J67=aLvX8`M^0JAT#htCK3Rw;&T-iJ?fLnJ$YOtN=G5+b>^);$KZEc3WPZYW_a=eVt{>q11Ym{`x#UVnu(!^>h-qL(OM<UJTgvlk@v+h$X`hEf?;G3Z*6X<&J|zl)e!9el-d64%#>*1^)d))wE%6~W+D>Am7?qzc3VSjw2V*lt5^*jR(^#~`I(Vx%kfy60yE`U_0epFSp+znLtrcwFe*~u1dHm@Tz4YtyoiQcV2e0xH|D-PwD?N9s%FN8BmUj%23&zafI7+V$~=O-{)@DoxnT~c10*(3d|PNrV`Ik_vD>?C99c0c>gKdGi3n3H^;=SLdxmzhcpidKwR$vp0U<rRiQ=<cF=u1H$N*xUJMRg*(i+yn-*8|ZS}o!^bY#Ecnotkot}yd#Dq%&NT|K;kF*Xu8`U61Zjs4x5Py7{7sAbTNSon~JG^ejwrC#GWixOY8B;4p-yqR?&y+$){T8AZh?Cjb=6d#zat#FuJN_TLtKqv5#QFjiEpo5G`I;^V6(|?ICrDzjUR{a&Fj^l#d#eF)d^_1!<r8jUVQpQ;}IXGnr?vvCcr^ERE*5dbM>{GGP)n!Nt)zHHWLKC0y!5gEr1l5gG1`k?NGTzU(U=gqxMpG}cl=@|_72?RWBc@8J%?t()PLD0z@r2=*ZT4AV`IH7uhu)uF7(`p)l6bsLgOHXEk(THUF?_8fi5D}(aDZoOE`150F99LBfNFgKbV^c{z?CFOV8wZ}tA$3JzFh9ni0orDE|e32L@NY^q?>bof9!lB2jv5BeHrIlL$IjV-sfFCnx@3IZ6R3!f-%MyG%U>NVB||<`R!I~ALSMcoWF^GLu1G~xjY{t)urzrw090gJz4MtCkvBGPZQssn-(_~!Q>~ZxL*)%AUJ<kB#|-C{J8yO<?ZGSTipu*^RC3sB)7b0=lCl6vWg5;lXN09b)s2SG$t1iw9Ic1)I|tvvj(aVuDbY3iOmZ+%xj_^&kX6LK%{9juPE;%jU$JqIFC-d>6v_ZDQ1}?i$|COvdI*`ll652bjw6KouZ8OP#Ffl%3)TtK3I$vVOS#ENyBfVjq}Psjz}PO??k6lK{Q1(lL|AkAk-aYd}m3iT@Fc5{V^Vag~e#gbVM|1?5wl{4Kn<3(WCG*#R9gn^T?L;<lbc(0jNF?Tis0=XJO^xUyhrY!mKP*$*(G*(PJ9H#0V1TorDKym~8ss;$VPs=+*khlYNsk$IDFyxKMb2G>CuKB{;&c5xm68317Cgd<;?VO5dSF3w+{3{^v-Z1A_;4l!1jh0^230iCm+`f8Aj_t*jRBJ;Mh!-cuqPy$_lxnHxQ|ckg#jo_{k8?FH_!KE}1Z?-GcQcM?0rBB)e_7kHfTU&84T{;UcU98kCj61I8N3K67)gUSj{Iall70-=e`2q34;WU|)`!)UOtnCo;dL;q%wHojP2f18-iX^jSnWs4b3#@+e!$j59?@nC)Nl)KUdB8yNe8iwjH!`r=#3@CyT<q&BmwK9|n;M#<py;?MjL83zp69^I)Ji+(@#duIeZzGmBA#<h^n8gjOR8o7fw1A=#I>kKaa*ayl(IGGhEHaAzGbgsRxG=bdQ_b|c&xUb5mk8V>KLf770KMDV`D%n`=-yzOEfoF=S}PE+nga-#I4<&|2rMSTZAZN&ih1cSn6B90u5GWZoC%D%uA>KyW<|c1<|f3NpZtyC#^4C1Ss$zQcLAjoFu%sDffuLUf>J6zx2*LZyFDwWi;*xyJ7v=WL?<nHou*OdbXEu}b&a^%t{w=V&!2FPS$D(a0J+Dsn!@?Zq3cexXnN0ryz{zjHoMJ`yV(3V+@FVd7GI3kRSK1&Q{4p(H(QbI?#gLX{o^)hc;JHEg;4iOx6wmhP6Fkq4njThC>A}0jHjSRIHit@XZqHBgN=u0QN$lxVLV5mMJoDADMlyxeB1y)vUw>OfrwV^20rk>g!FexG7}X)l76%@XHe`ik7I6&rbbyIxdn5bXnDCn7!6?IVUKiwJEA_8yH~>Dd68eISk4<E@J9n>g}MTIzi$vM$UqQy?1@-r4^h-F<3b`s#HAZ_6T5fsZn2fG0mXY+T?(T?6(6{x`$$=DjvEm{ne56c5!1lXQ~zF~Qumr2h`E)Ver`8EpP<eHmFoR6g<w>!uk%JoGY7r!MC5OMpxI0ZGLo<Uf|b#dA$l*@X;*6vw$=3hI5*-Shx-*)zl%B0j$Z>Q5rqBSkMTtjr1ukNN79yJ3NZLoR#1?WoH@gohkwI3UOq6233D$>=Ap~w74#&QR*8>tnDY-9(_MO{Y^)foo<YRQE--{<XfZvHCv%n^RgZ`&;1y$@B(oyU2O7mrxrO=H5%Nr<q~{te{~$G<^MvaZP7U83=2-$vz-J}+&KxDM+fR~XX?C?`IWq)vpH$}y&8wC`_%IoVE(7v#01f-(7=7=~AQj;_LO0@W+;N4@*bS+U#pV@t)V?c2ifIiT)Q3%5_iptdTUT1Wm%*=E*x1;MMZf=Q;%uDR8l%}W#Ww5J9@)9a$D9CgB>VV;d@p4VfzL@^8w4Z{u(2Q6o^dWG85vXxk___gN>Gynz1{4RfU5uu&gvTX`milIpmdp=<532{C^MzjM?>gwezlPb@`4WVLS|o+dP?pkh|ZhO)5cIXQv1NYMcmya=9#9WQw5?#9aT&H&F5VPPZSHDeT>-n1k}x3IK|QwD6o0gu*_~X2s@2lQ!mR!VU8J<x#L^wcY%_wg`B1ny>p<aqI_cwe5+K`G6)oQ=j(vDCI9Cvs*aCZAExEqHj32^;OZRqx4z3!hKKIl^%ojyIEEvN`3N{LYYT^2$TtklsPIgO%b$QLtMn&!%*INhB(<{1=nIY19Q#SF3k1JfEI#h3W_a=DQPu9NuHnVr(A7TM(j(p{Bt6$O8>F*}DDhXlwO}zrmm3R#fG20>9cFmkumufG&kyc2Fk%Yz#z>e8LidCKoEvLWs-(-bn+wn~&<mhH&5=uL=)$T3Q3Vm=R4O71&6_ZiFtNAN?w_Lx!k_Wl`lSi#wk(km$yVeW)Eh!X2n=A@QU4zkzGgp*nb9D=wxm#}Rc;`x1uQV-H2<0gZ-y9r$POwXMr690PFn6PEXizW;NAhMU}=K7JaL?qTiG8|%rJfWe-B8I?=Z;Aq>PDm8p%Q8FX2m0V}{RKw=*onXQCaLD?0%R2V+Acgye-(!;+rBrb)%N!2+cu<xsER4kFc=k~oNF+X(P!)R8%ZDIAuPD6-)v!cV-KmU?OfP)!dB*i=ESGY4pn!a1bMXQjD)VJBewOIEDLMjeF4DC7d~TuUm;^r~FI&Cf@lU}Kb_Cchu>p{PDzVT(!Wq?7iASoR+&o6vgIz6l45NIBOx`&ht(gmk(11RNvt`Quy6g;qfww`lFESkC|fNR8ndP2yOR-%680ta=q<>0v;g+df8W&CVuq0BG;ODe7f_5VKUB(vo$GQx9rG7ZJK#vYBaJ9v&bU&Bdg;ZxW84NTrg!-q%->s-VY1=0=ynCgtv7sf}fuFb%Mab5Vj+O*$rsXA~5E-2Y}kth=1*ak&BpQ2+w0tfN5}7x<<4RK>AY>k`B%T6~v>C8G1bUMgi=CsPCO%rtbImpKsZ)gBGcZhlxhvSh(k5NR-gXEP@_9*Ph3?Jd={1^ZTLh#O5lQTs%Zbp4|{4W&O=dqk|(%IE2Pms|+)nV@v6|DNQ)Nr{(Hn0W7RB8l26)e;{R6lWoSBopr&R;`>$!X7MnQgGI3sMhG3aA$4M!QYw*vZKeMwH9Su0O=}oC1oG|X&_%+ByIT#jJo>;Dr;@<@TZhE__Ks;rW;~vTmkt6*Ueb8+WKm|a4iC`Rv<FIL1YrNJwE?h09lYY<6_Kl-Wm0)p&yhdv~+?*!q@p>Df@-7M+em6Er_#^7zU04iB`M?(y-X|1#!c0e5svFnDFfD=hW}`mcX#3)T-_Z&iXCkc}Br#T#ury@E|1-VU!pyCeYR(dP$^b1=upCb|sEc$D5xvGIy=eksq7o=3&7qE$+mXcph2ovl6LUc<x5B7HzHW7rWLnsz8uV072<QtaF^uy$|~MwL4q7GdRqP6J*@&pcCkn<OI4mCs2tJCL2f7>471#I-fN|?|9$=fl<5^i4Dc|PCH<bTmybYhh*J1AalGHI?W8C(|WNJs|cTwlH+OK=D;(1N|)GSz>8Q@F)+KwH`aQw{#d=_p({mRDL8SNdb4iUY4*O55>l8ZTpH0ls%(Dd0eSVpj1jKt$hrWa->%ZQ@AQE;m?o|QwUdN4(;`4jBSIladT3hk-%GdX8k8FY<;vOV*zTb;jd)N7K4sdS5*Fp5v$@yyb}cRn{(6M7HN5d+pLE&*RC7DE<dG)_DLD)BiDH0Q$d6!Q(&SHn0r;Tx^S7MHBJ=a>a*KNhZK!n4e7jz6jnRh#jZ-eX%yOyLxsX)ydkH_Av@A&|E><<;Vj1{_f=HovmIDz(X1rq-*dKu9)_G7Uy~<oDC2zsb4t7WE;7B4nv+PI{-)2pv`hA6nE=?dQ7#QV-jmRRldnjfS)b-^vcf5ckj;3-kYXfp_RJaBghgLMOXlyq^lLNQY;7hfI`e(rVv=Nbug?8n;DFb9#y)5By4L<z6Kruh&d`)uw(Qty{1`X)GCGO^Og^bucH-nrIL+DFWy{EBQKTAz)KS`;h0&qh~$@Y)J1N(}lW+Z=N-w6fF;YrP4O55u*LUM4eS86V2nw?wP>9YkAXnb0*<rIpvXL3q%z<~M|DdIG!PS4P;RlebCV_(cXUd&is)6xz8l}2MSY~YedW@Hu-+!Lc8cpMNqezI-~;a?>bMes#n5D>nSYmxXVQGq4M4iOPKh%H`nD%}$M<e!Xg<itqv2ouDr$8JXrnj<;vvO;)c0Sijgok=ldxk5CfbR%XI+JcsxvPRk!-I|M+DRlRjj{)(LG?7?ECp)~I&ISO&*sb*l7=toIGcZ`?JWo0tLA|}Wj}o~xFJKuDk;-a?u=*3+AMV>Uf<)X;#Nc6f)v@7xHuqA;<k5ySu~?tH*kDQV$meKt0|C^S0ik}f*4UBtA1=<UD4JZ3?j`%)yGoZBzC^K+xTYZxNckF-y?n9K<*bWYRRh*SP0F-l%07m&rpcsXv^g0^#{B(H9%3MD6vDI?g`JLj0WkD%SQm5T{WXgBPl3)80%W4r7<HgPk(zE{UZARJSZfU0HOGsWA#7|t$Uo#26_X4ZA7tjSViDG&b4R?r&n;>>dT&umAeqJjerKtUA36Z>SQmZ%@6G>bX&zP1n?4T9{AxxtEC7)Wh&xysfM`xo$OIDPl;vm+PwJKdI%FWDGoxYu!vCXD_9s3p78u)aFWYAO)F)rkB(5FRz);#|=BBH_?Cj(z{?`7{IqB9tY6e4qv(bu#P%wqQ%$>nq90yvryy_~Sbp{jCPx{ui)PX%@zbD7hKzGZ+@4j4cD`unJpy}h>ZFBjfwKli19!H8&POwETFSmTsbwAy>HWE7j$01Nhd@m_XR`9Eh*4Yh|9-JGREJSFkmzhj_5f6Yptgh3`&n!$I{CI`0?I4k$xDr~XW{IZ;>oSOfEFjBZ&~*2a_p}-V>zsDVP_!}pz?%W1=KZUA0p40}k92zbu}LN5I8*r)V#g4YV+M9KTjHO@e{SJ%1j(x-@;zmNij^nvRyF6KqDT4!f(W1yjhT6dpl=eJ<<S_d1}He-I&k;m$GrqR8BnsmS3pp(j^|W;1N#!e>CUq&V4NAoM$7<&7$rNZugjY~#u05^s+rc9YxbNDnc`bGS0-cQc-}K{W^)$BGa9bY)Z>J2pqoSl9^e5{F&m;mM(p{+V#N*?5vDztcbHF}P{Rh%JhZ-)HZQQLz<JP13Ev}NT`Eu2@^tlN4+FQ`kTB~cSwGOwzQBRx%;6f8vo>2z1cur$A{!~IZokh+1xNs2O;<*BZpAk_2xhV^pU{kO;xa%R&?>9_cY|7>#cfME=P%l%>e&2wpeJ106W_PfjO4C8T9>U6xO{y5Obg+!8{7L2@nC-#`ql}fV&KreOI~GJ_5ja-$Rr*kZRPHMapj(b&tQ=DN1I6#U`>tlGei*r)7g%&v1MG*@o2u+<1?95Dqc^-;P1`Z?{tYzInA#0-vktfwoq7r)Q_k;RmiGw^bB+ahBC9u1)Zni^g%-zjAmlz*>L-Vsnq?xuDOH;of<S!NW&;W1ma|t7MR$|<`R_S9$;-srPDuD-Ig%<VR8gPef{oJ)im=~5&Wsbewdb^LWS7-*=Uw>zKEtr%%r{L?Tv~o)3=->DQG{Yov0CA^4#P^DiYtsENZaCP;Gx}5n8C;2|d3GmF~lK4A)OTzq=j-WC!3WvQR<!{RdF50f=ROrb5DBUNNOj_uW{<=o*}PSfi#6#AlA<7Tcm`Co}cB$D0(G%0roSs;ar~Pi}%GkO~e`4N0Ut-)4|e-1Us62kX_Pjps1s2F|{|8(H7537&8b1jcHU%$DcTCnai|EKrDpdw-(wMgot)u^Qa<nqeu6=a|EUZaq@e3M*15;DX*PGK8F??P`T4f~w{?DB^I0a0fUQKJMacmR9<14vji~YBXSqLW*lKQfAV`@;48Adjv2U?UE&9asgd+6BWc$c$xxOemYKTr4H=%XYA5=+Nm8=w+rtNtOEtL&XzspX;0+c2D>yy7KPqrSim;hvA4=)5|#(Vy-WERgv^{S5lmspg~ad8rTl^c<yf0sMvy0G&h7`H>Sz<Vk`H)MRbwVp>330XJAYkPXy(+r7%?l%d!YcO=`=PD2Tz~LcBQE!Cc^NWz*|)_Dii>~WuS8rs46jQ0&gc3qu0_IRDT5*8m@mHDbl#n59uB%vFH0wSs@<S4VJhRg5k;!wQ7L3+w-M1xp+jM<%^4c)j{fx?vTvB2<L*DDR`pdf%wHtzXXh$gRVmABeUkhL(t?1Be|=ajJG6!SVSJj6q28D&U2SGuCs6!Q$7rEW<`vGq?kNi7&J8>>cL=rGh2H`+jy24!H?;Ug-fJh?U2kvlPDCKNJnk&4u#R<gh<iA%y6raWP<VlZF2cj23`g2W=_{sF;);I7H?NWsqyC+wrtDBY459?w*+}@m!DAuCX$+6+FVqv67!(pJXTa|_Ci`X5KJNlG0q3X0{zldk-^2@P-mW-eA}CUk5xbv=?h=PepB(EXT)hnzyhfG5**q0Y`!_d=4$&wvllg*!c8@NHgnv3wD(x^?J!j0e>^N3l_(cfn*7eC)~RiW1?+%(j<Sx0>}oV<sM+;hW7PK+ZzZyqZjl94f5&gb9-7I&p!Mtd>Wwlp<7Sq^KZsB?NM=yvMRwBYzB0{g>Q~ja>gvBK9Uo9Egt1U-8=wV?o{n-_F7{jaLFAro+bqV5doqZrwvSkEV2|Lnzje#r8i|B|_1E%3gO-v^7^9hvWN#euCmNkC7_XE&0+Mp+RD2rT)kpi20EM0?6o8zrWw`&gs;S{Sgrg(OVDv{FVvJRI|8t7WCt<0KYS6HO$Rw~)DlCnv)$)BcoAagUf*k5AvRIhQ2}z|XwA<vMqF(riWHo@7RiT$afh?p+oqlY)fM*<j>~wxAxkP9Kpai+2e6{hmd(IjfAD6s!IWU5{-(|r2elujd9JA#ZkvK}tJUjDr53@zZrBDOFXx?r(;fbsT&mxk_Rk%XLv~G3_nnvqA1h0|;^i%BLwJC$J#|GD=@xv__b_gu7a1!JG@wcJ_*u;d`iZ6n-2`Rm(If}EX8nV)l)VSujfpt@|0Pv-_rnCyTN@MJygD&wiTdA9o*PR!{P0jlQ8@Ava&7OgH3_>uV`Y?EuShEIW3_?d&Y;LJJk?k#-bHN3zc4NtcNf5Pk&BrZJq<27UFNricb~+cdAT*j1f%AN5I-}!;m%iays<)kw7#({0IW!Qp2I2QdB=aj1RxZkLynquF;bhc3`ITIXgslk7$HNb44I<@`*mBAKoo+aSMj437Ng8xn2LqlD4A+RLjcc8*oSK}ma`AGWFS1R$B}Xq_QWQ2AsiqLl1XxLlBUU}rScaYDIs_v&^#Ulas3sPHxX@4v6N<{Rk500X@xsc^;_<g!bYL&GhX#x9Rgw>XccYiYub~gxce=6eh^T3cqV%CeVk4DXy7xLBx3cM!rcgTxSfKZ&r}l<@x&89B{z4VD;QD=E%ps!<F~t~05k+I{1w)SzoH6SZCQETxUOS=Q@u%b_G%G3bfK75wf2MltXyySmFdH-~`pKBO<Y_<4LTGHPyRg|o?5|G3@z*yetI-`}O<4L%_A#l((aR-(-?R=eG)D25VMX(SulV(^Uq#P(JK%|)Ad5cSH>r*>5w2s?+X^Eb^fudp{c}Z`x2KS3tqvn}Oh@DYzcG__&RL6A(SRF3L#K^)nxJ;rv1^^f0y~E#w;)_}AMk2cLebS<ZIXX@-h6<2M$lAI?4NThX3nT5fCN_wQ41vza~h(lA%YlsXT>ljedj_@y3UpAoiWN5I{NNNtas3l-V3h}M4?-qEzLAuh7iFJz;Y#~uHGDc{a{Cwqa_C=lt^3T>Cc7@1sejxu-rmkgaHx6xOy1#OPkAXeG3WM=!1dvLk%v<@&Qc^IYR`_aKe}OK*6<LFu$`-d&H#&jcFRfJi!CPAT;h7HjMd>H1xy1?xR9n@Jk6{CWI2c%;S)06m7FsF+p}cs)4QKO;NU?@>v0`kUpc>r)__DZ`h}CfjnBuvWPrz0SEe&f%$JXQNYPLfV6_DG5GkN(uJYE$QwJPbc6j$Z6sWB^*HsLOl?~?zCa52462YCIvn@H5sB^hgrcCoGqftc^~D34UF?bYh6U_*065Wx4rh0XXv}jmp)|!n6YWt;u9vXRlnZeSSb_`gT-BM_ug>6()){+ZKoWofk%IbRX`P$T3k7)^7E8AtN82LK3WWGKs+w(z7<XbT$wxbf4jDTkcX;49McWW2JcUJPcPIn|$U3Ra+A?6_h(T${P_RaXF^hl|A33MHNbWhdh&p;}DzvMrQ@3r8oM<LFBS=BJF!{Fy_5X$`m2VK$q3*V4%(Y5>0YcIlXai*0_l`oG2l&njDgfer_WPu&H_-$}3J%4%8l8H@&LUIPN|4-!ouriDBc?hGbpMhu1-1q`mc{~XVfmdf7j4|d9F`M=pvHNnyR7KR5-)}4MU@ETMy4hCV#$_9lG8m0FFT8f`*##Kyub=|2c+V(-fH08ODAI*bVT)Ds(50=gZ;LrhPm3~Wb@4oi?@_gn>w#%7iOO$E=WaDxo8T2J$+R%P#2w3GY)Y)-%MaQ62{xau|~4H_aUbw2P}rpBTJrz{x#Ba^c}$K^ha|P(@Da$ON5!U4~u}-{CXEk>QEyEgo{B;*q{}lNt95JOdKBXit`2_$UI8a#&3*Eq4macAMy6;PhL{I*oHBfOJw_($4(pE`G7&hg)(F9NTrC<DB!h&jOaK&;nQ1zi~#s{sGMG)%+E#EFcUJ|bKvwxvUqba6RS8a&2qFyW3VpLaLQqnl&Hj(JKt0#T)#2LtzU-or|rfK7M2oc#{g(CPk^F~!*3p?&b5ip_)>cLOi&jW3Lc2>vJZ!nu@RXdk3IZE`0}P5BhEQBaln&;-|a?s!Nz#3evZ#31yF;3t_A+?#N+1xZ1C1tppB&~&D@k+zE-MyeP`{xVfsUaOF>u*Ih{1e1zMdi5NdBmRQYOx8lKC^Lj=vdgz;Q%H$zKwv6(hF5xK$BykTK3epu;Q?`W6fQ+MNF+8rmennYCI#jr&vrjV#=k-+R8Lte=-A%4Z7CJLk4BBtwc{*(z#jDkP3k)9g*#wa#lBj=JvcFR$K-E<b64NN(mw3Bu3cYzRrhQgWJPB?_Ys*qME7pUKh5l*cu(;4r~CE79Yin$|8DK4}z^^$3?xDF!ZJo+vfZcM_*p)lke^m#oMZvHFNc26CbXS;L9#E1c;gOJ>uSb~KE1@=%StlD@Y4F1%B1{=@@dKe4MJ(C`tWhQxm4>Sk}!i@%IM;&n{QuBG5u%=TsCF=N1l*?dJI+%y&I6yw~{I3?x_-lIt_KqKInEtWYz(C&4!x|V%kcpKkfhFbkSz)UmNajXvl=Yds_&*z8lcpRTJ;Tj?yVHEKH|4-#T*gOdX;lC5H7GimhprzLuIkd-+L}j`{d#IfdtD?!xo4Fc^4}GJRH6@;X%^j_F%j>n*``{AyV-@y)R@-Gz#Kj}c6KTXtA&1fOq%g-j>dGJ|G<j989j@;l?u3np?h8wA9p9hgu_aBVCuq<Lk7pDBV)(grJoXy0ouEAE*=Y+LRda2k~#!w9F#XG9)&X*uWp3aDQc3v&Xy=rAD@|B|JDX~Wv~J~D}#(=e4-6h1jJ^yS3Hd|e?_~x%-Nm7b|=m3L6(rsCG%f9U5mJ9&IdmW8J*_RSkof-MGZdnue4!OIVz-JL_ZtX%a6Re#^xpba?b**qZ%~oKUV8=14a|Xiq#E^w9A#;Wrf+Q^s3CD7kR5YiDA)2*Xp^=e`#l9Xl`<4XjDY>08QNy&ip~<21VcQ-!9U|zhmKCccmbyFTFX(-~nB`dl9%aWMLcVFOSla^+8bIs4?24*oOwv_LmC{7#w2S@|hqUakk?f;G5cUC_biQ<7u@45V4;x;eiv1^F#**m|!RzRlxjJTL^mv)LIN@Pp7hjYB-H$dAuNGh*50PIftWHO~$IP=Kq>?FBxB^kQP?XHJHLtUo~oGi{U9Bo{1D6P%=|EK0}%Lj$S%{xN<!?_zGH}*HW5X6U}Dy4<?s+xYDY{oA3r|;_R8EvH+;2c)UZ7H}jVyfNHj(u^*dXJEX>NQOw2^_~itkBhk#~*o#}}2Wg={hII8fUdPbAZ)=22mo@(Rn{DlKZAJP}z+bUJ5Ixy(Q4;2Ch7hh2+<tLJSD<H7w$|%o63$O;MH!xp_rIxbU>=Z`)9hd)y(XN9`4?8^dW!w_8_^6`Gn^fKK*(=;GKyyKv^Bx>aonJqr>qGB(`j8RdUuSN;<L>7)nF`x-IX$p7Qcq>WfOW})0=+;TxAU=iTm{fUaHTv8s@|lCph)z(w>*zR21kC`jKb_)?)FHE0JsKfB|KafO@gi*gS{N(aIZbjEH}IiZ^3m(kcnX0j|d6%o@Y`=3c62_G`%sby#2G$#&1<N|gG#oY@>6(ya$rzIU$oqQ5s;v3n;)fdD1{$j5AU^Y|uVk6Psl1>7w)c#Z@HrH<dZR*TF3<cWdthPZUglxf@D$(GQK2liXvEneHfUKWY>))EYxm62YLn`dBd$96m4S`BXvQv4P+Zq-wDN)qif!pAerd@0rNoyg;DBxNvB#b5Q)rVRk)_sJb2>udOhwlJBeOBDiJ;!wQcT?Rr4mt*?h_kFm`oC8Vem`Ap0YVwDaG~$v(=T%UCTw<uIl|v<<hB6!JDMelZ_-0aEOKNrl_}Gx#x{iJs-9!clW#xwelaSp-BZ586s#tGaGK8fudTBD=-(-^7MKB4(ihrwPAA-L$8lY6d%ff?&<Ii-$>~|m+;~Q1KW|F?v^YeMVp`BEY=n{~sI7p}tev*Zxme!~zHKv_y+V*<=<sNU7nP-XpgYU%sZyGlBqN>^^dX}Ul8s^+c&yaH-ibAv_Q3E$r^60l$rQ!nF@SCa!!E1giZrgHCIVpFE08gKB7lb`Za+pnykBE3h&r#uYos&=M3mc1Y&~$`6y#f+aJ4tkfRu<Na28CPDI&nJGBd^yPs>^eja$hJ?!=ddK1~pEDz=w~+K)m+dsMA5!6a<>sE(6*GEWEWXi}hRfvc2bL+?1=4uG+icjfa2NyIY#|x$&*GPQx1-zbk=JgK3Zf9;*~6`J3B{&GYpeh8h*}_81zi5#NgjZfC$CCpbQ~AmZbPOx)c>^Y#vJwQxn+(c9IdjAW8(-ni}!oxeJtEmwdo?Dj)bf$<p`VwTQiJVz2b)C$9Lx}@S!H3~LINxHz2)F-<`Q5Do6e{6G$EBo?J0C$Ri)+!m|A@sp}rzC7CpBgj7zjcW=gGb2PIdD#*`O(yKxD|QiX=0@<H3!klSXK~*3mjFY;dMCU0R8$DHocK!+Q5%5r+DAHL{XxdOtgK*?dPP9K`$oyQ7^%Bm-kF_cVj<3sq7B70Z5hv3GHc>OKkbomD(BmgGk_4564ddC<*_Q?-*}JWHNU#6_Tbt3GI^@q}2{9TAg#@JFEmY!)ZU*_+z#RE#v!|=PjMidw3<ALlKb%$|;2ksK`l>!bLN#+gq2Rmn+1a-9IBMAE9~%@$x;sP7s<2D2jNy6%uNw7%2XVsS{*R8t=p1l2sPIVrJ$Q(X$TU%yUw3CypnEwE`2MJ3REk@zhKUL{g;{um*X2I1Wa+$6;!$piXV<^u}v(7@12SZS7hKne2yzM46=rLr&<KME!t_{4f#CCjEWIJlL?B!AC$8cxj|n`rDa|(#ifx7Z(A{22!R!ij5nOwj>L9@0l?D)d*J|J~3%E1wh`KFi_di^T|4MPr3i;(ZfY{G_6g9vB&z6fB{rIWWaNUfAoJ-n}B7l@m75Rb(*>4w~z%ihS^vHQY(DYn^tDJC5YKuFC-A*#wvo06NymEEz<$ss0C<(u?LI&iUgWH+4CT!P0<c)0?2qLRlwqy0ca5&Fj_fEl*xLxu)~O15`oW3#~}s7dDj#b40V6RMoQ7kf-6Lj!S58F8)UX9nA)EyAJKv<S-X4?-lxP6Y%RHqF3ppa0nT$ptkFQbcoW7gN$RdKM?xn-7N1$2K=HR~VsuC&%$BBv3g1(Im53G022_TBBaT@U39lKEE>InEJCm=6zSnsk_xM%JbrBE}*|fzK7Ve4s2%{JZ{%-xAXMuRi5MWD&VcPyG!!AyG@y*o#x2PpL@0A|T|8BZT%MyTI;oSV~30u;aZ0ZR8>%L^j3$wZT0Ac>t1SW_FOt3E=ow4KEMCRMCFH9Suv!{2ks1Z%8)O32&ContLUQx}$go1y*HbcTGemOC_(S1QFt)a}H6H^`mXjD%G7gS?Z6h^_$<3B7Rz@5tI=}+K8v*Xjz#t8Skuk@vN5~fp#E~s{06ynZiNU-Wi;9pBTb<YFwNxZ1U=Q!M&)_lA|kRjS)DHciK<#qg&b4xKc$nvtUnOHje#EdHCg}Lfw2xW}VTV(rlJQs19V~^j{A3IUyfl+R7ud&0cU?IxBU&M2a$e$ZkbGXz&{{~%7O%nro?8a5qiMRy%=nbe%p`zs%B{kG=rAP&kk#S%BbXceBIRbFe0e}IUv7QPx2kFVzZh%+hjxe%i?PK=u>NW$Vd1O_&3C@i990W42)((U+_jzm5Rgm!WS&wBI3oQc?nJl~Kw}y`h9FF9PKPSdK5G0`7$-+9v?KR!asER;TIz0oSYT6Xz6sN7TiI79fp*G1sk69CQUI~3%sd(Po#fIh~&DVgfcXM2!tefi|1ITXKTy$UswmA(Vf2|ZN{5a6L=g4`!on{-Shv5QXovP1p+GpCuvEtck9`k|09vvH*G*Y9@@3A_-D%ZcyqqQc|7gePVonk9|KacbsjN_{6l2Dt(PloDQil{p}8lcxX2c|+^(Th0mUwKcl1*{i}KLdyZtVxl|++pbZ9AQP2W=d53G{VRFif#fTU#4m_?cWmh*vZRaiN-OCU+EYGq!@?Tye0dxi=-7QBm}m4<_h!!HoEn+jpc!0fs>{(f$sMKvQFM#=vR@2un;rugs8hO9upVZZ_%GAg~Q^SkqE4}?(V!KQ9j}sJ^Nrp#0LH1gLQg7Bh0hRnA=M7{fHvH(=~?cd2t$7`oGxjbgrCtJrL~@Bef3If%7HV9_bjf?oe5l@;+TE;LuPdiG?tmT+&)0yON#olJB<^onh^<1Pxf)+A&$C+fnLQ)rC(^L3@I@)&ERtjm+vE!2z@0eU0wfal0lyVPOpBU8kLwIl^@w57@@Wdb6H+EW2ohp+{c6M<<hjG!CV{0w1rB?f7fjjf(4N$`OhvFy?S8V-jwPZUO}k&w!A5A$N{bOe><r)Cw7alTnTdO1CUw(JK@42VyTan`vj=uMu&-mi+KF?Y3?KPx`8g$o|KZsEwT$a83nU!31v-2%xqNM)SQ@Z!8KnjkQY6dXs#eFeIh`o!mNi+T>F21kb%h4hfERA-#qaMC&+17UZA0$&zE<h1LvwMVfjSNz@u2KA<dNg(GrS)RdV3tzo?rECgkOm*{)Ta5cHI_5aT0rv<+g*y_uRGH9dAmrC@W*BB6W&T;P5ND`ez-Em!{UPWklC4O^(1BiqwOa_wUC#1&iq)>@^EpNLG!$-p*|2CC1UWVCDpe)L<hvC|Evy!G|3GcB?*5T;+eKwD^nWzxRrYyU)w!^g<xB$c^PH^g4>Hs&izY_NVJju9bmaM2lLtPxXpe!+PqNa=#1p-*J)v8q*!6-4uDsAn2*?Yw_LMERrJSjFb;4dV}4D|~)xa!#f25wrkOoWGt98mhhgH;?pQm0jh5Bd)PN5ntT=y=BHv^AX;(d0C8SSjk)eaA<fGknS?KYMr}!3;Vwg?7PzhRYu|{X`@!wd*u+weKgei*Dtke!4Dlh;o8koad0Sw9#j{SzTx^8H0@Oq;z7=G3}o^2GE($Dz`@?9)roa2rzCR$#x9HSNj`Dzm#fnjwb<R=t6t4Y!oa#`N@<t-N_S*D+UaGRm-Ts&~VvX=nec@YKR9kU24`g=0pO9xjf+JJA`yH8P-NhiHm=L9@DXBh9`I9h<4^+YgJNo%D*HXPC?H1Tm~^ffa=y1T(E0f%6hYD5_=WMV4Krkij;1Uvh;=<LRN%xelgrvuUQ1c6H`Zd>X5TT>SWB|24Tt1g7S4LqWIR(Jy_SAXWoo))5!Ky@?I9}Ul?t<x)V*^tm9t>EF{`7&}RABTp+?jRi4QuRpDp-8J?`k?<5X6{|{^LSjP+^LE(cFkMO%wbKoRlYEgKBQR|JX_M*ve-<Hz7`h#UCfs=xsEChootQ)mrh!G|kdk7q}+>c%Gb_=?es)XZ}O-=O2tK(3HJh!Ggj(@8DA|}&AR0MeG%&Ww;&p*0~Kq>(lOuBz^TWn@Y8raTVHEErbnPJGrmU?T@<lvTdnIVo@CqPZ?_52+D?4l|<O&6NUC1IyE2kI@{i#yclk?w!f+`FO`$9s4XLM)j;ou-+E=2F9LrrP~@`8K>mmv`6G5|_tagt{BU_BqU`mfk!sbm_Jw1zuK>#NHyZZ&6siQ|zD7jZfO~=t2^;4q-9~(EqG;#r*KDC->|-A;;Adw@7w`q`kVdZEbsq?c6EULw4vc-HZ`Zm?sJ-F!@T^(CiNTr+TXG2QLV`!J~J2gqkKD1xsq1LPi%VJR79}R4I{-pBy*D=iXC?i#?d5i31Z0jiTVnc~U;#rB~YOBhzgZ$GYGn^vRwU3i-va3g3SqR&sm)Lo5>jeRI-=jld)Cy8XuW_s>ax0VF@q(xe-t3+X9MO0R?me4#3JtlnNiFQIpK$9DJ=;rxxgeHR1^ANtXn_<r))<%+^MzK4tXTE<a0gbOZk0P)DUg~y&i<$aAn)||em>-+3FXd<FgO;O}^vwKVH<g&=-^kd>Ut^PK#1df08*m35tCJDY>+WT(zA^Ul{t$;}W^S50-5Z>fPmv1rK;9llgH{~SPGv8oUAbzBV0$LC~HA~=f#yK#|P&2HDkXvddD`vu~Dz2)kD*ERF=|OzQG?9#J?YZCO+YR&s;{-6|!NErc2Z6t0_@ld5_Lfp)OUAzIM(G)5n1vXA0WSkM14jeZgrQU_%~FTcQ9-5nVQ5%)u1iyg?cBngh>mE+^}enfc5S^wGKr`i4~3vdje7)+CqTGjTtStto~vunMhPyv<))5QskhZF`?{BZalD}A$2AoSci;8pXO)+YX6(BaDk6dzz}*aEx(_g}rJHdv*e3uQkig>BQt4CnNp4d5a$h7w;pie+RUcVpp6>+>(HUkd61YFRZXPxAFucNWJYjX-xeFG8Mteay_mRmju73Z)OGEhz6)90IzyPPXmfas%ELatQAYPk`&X;nVVH2^U^F!A<@4jo@y1kzA)SOOD#DA;vhhRQ7qx<NnPerQZl<LtGBii-tnp~re@eu+<=|%1mCO&<7EY25Nsv9hO#<WE*tn}<C6Nkf9%9Sg&8J_d6C%1d)e*HM|R;K-?`ZCO>>Si@xnoLC`yIOW}T@;$-i(>tTqvl>+FW~j4eY?6J^A}cjwaj{Pe<UZ|@4qg);~}~YV~Plb@feDTY@Z_#b2SX*sc5notJ`-$Ne~5j=~NuC>Jfg3E|MR|l$a5yD}`R8aI9>RB%OrKPG?W|5tXEFE~E`oKa^Trx~<B~Th#(Z`vZP1iKOAr-m)90ekx0TA70)yf&@qJ!>GKn#K;-k8P#pOCpnzim$$cnoD||qx0ieDjQ#<~N{S(;5_1Jb;za~iAS=V43Xmj)`nx}dAE#ZF`)&OyouXata<i?bj&+a5?e<9rAM|&xDtvqpiKJt!n~^nE7^DtzfJ_Bd58{9zkn;CO`I&Wem7u4JAD`lA{)p4$2)ci+(8Rnd5J>zuAkLFWB+_-#wm*@PK_WHn#+9QdnLee@i^)9T=ySW4C@e`(Eb%eo<7;JYL{8Fq`a}#lUgSu2#%&ToqI|bFvs_qdDJlb+wsln2f#%c7Km!d@Yye!iV3N9K-*mf2Wb$Z89kr71uPB!3D+-QGe}e57M-WK_c#%FaeD_Iy2qXbM1wC|)VOWN)R4QlnTI{tfo~uCuSX*cUmd93~EOgl7fDe`&e0!D8IxC&p<*IcYIkn(h@wiAx70Ye%wVJ{5tk6NorvMB15JNF&G|bjQ1gvE=+Y1^R7&C9MQV@9)1I(6zLk}%Hg*y#K1|}5=kTkLhK>|}I88h^tM5Bri#1WCU3M)i<qtGLntk5Wir6@9mNYaG*tPezC5FA611D-ZGG9fVT&K^IHC89o%_<cU3=?i(*{yNsouKi|HqC=C~I*YYTXE@7Q>vYDQ*4w7DhB<4wjKdgPooQU|ww!fYrn#)^HZEIjIon};HLPuRvzfj*XE$pZr*T))R$uMfF1wf8?#+19?A6<~H{&dKGtQaQId4{LT-IUdxQn~3+jNJs4c|{O@0}whaHloA+1zP*v-d5=8h4q^_-0!78xtLx5m>|I_sICbWSzCW8T$<o5w|F+&kpD!@Z-2+1H6DODlu017udb%%99GHcILAMD?|k@<cs~u-j!CN#=5ONqF0D-L_J0*(&V{Q4_K@iAp{mGaFD?T?lVLSA2<sq-Q&RW1^AY7HA)p-RV2c`^8Lw0$@eG6?-Y(k+}kv+>onO1rrd<fHmz-3z1pqWJB)$XdvD?tXAmQmq#4^;&Th8znGwN6N<0L0QsLi75{4X->}t-xN0UE!occ9A7&^MFu!;z&gQm)nnk?k66G8v>=pKv1DW=+Xae>jTmOn%Dy6WG@uuQwOt7HXwl&4*glZ4~=BrQSGNlH$io#_|((MpD5DTbiUM;e*Pi*nye<+v^-^z<kCyO+{`NxV47@&L~C>sNNEBn|Tz{)tHa|Ep=W>lSA?>$XbBxurUDeQB;!n90ywL5(GcVP1Mb5E+&`tWu?qKWPj-r!>3xCS8@y0Ko;*1_~0;p~Fs$lI3}GG=(Xx9pgOn&h@s*lX^Hl%W8DgC(aFNJxR%u^r@*Fm7}Y8_4~_3`8s?2)USf7yM7*_$VHzDx1XtF@*JEh<zXAU6e}#TQb~lfN6N8h%s1>~(~(M1ZL!C**42d-o}!%2IIio1=Eg*a#|VwA|HDMeV(d0w%|B3NnE2RS{|yl%HXNj*L`6|6gq31sUY?KRN40Bl_i|YsrqRW^e?CcAc0i8J0smI`q4)_u_<~3!dR^a(lygG1C_<~7Ed?NahibLbv2?7xf6;MI$NXA1IboonffhG}DhCAxLMm`bPDPSG!w*S@AM)P|2Qcy9sa}Wx=^B^2**)Eg+Z!^1Pz>X6#bT|3F;>ZUPS+LJ7dw?$=cn=mBr7cyj7bjVILYBM2F>I4@YI~3+A-YO4QefxF_D6?&U-?f#kd$8qJDk8PL;XUo-3%!@9C;MvkWmjR_5{0t|MtBrD9JWk%ba^%l&*Gzo??Hi@K*L-O5Gz6)g&cU$PWIPLo9X6B3D3(JF;~f9WU`#^k2jGu52a9CeZGMP=EuxJd#-kFeuaU{_{%x>q^><dg2+dnO!`qdn5A+(jz+WaVJGN^4uE-N8S3>*R#2rI%vlr?^M8#HSbmKcr%lzLt2<r$Qg{P#&Ue4Bt@5qM^_ACmyY<mr`g7QM#h29#80k{<7TX08c2$g{qL2Q;2zq@|B}N7#;Ztvrv-1ko+mEY(^0g`Bo{;VM>BxwW}{n#u{f6wL$1bg+ifH%UItsm()27C1KB`%W4_xoM(r#&kaUcQGyBCau|2O<qR+`%P{6FOz6Pc4Vx<}K!G&=<>`G+7?y14B}GuAnFd%G2C~6vm9nuxL9oU)TObdjO>uLGlwjEDI@Oz9+diO|Wf?75?7c9qPh#T&@?}MVH8!Ks;IvF<u*KZHSMwuK6n&&EZh(}0!$C@vARTnit1w74SK~JCLDE8rL=mG^(1&(4Y{rrwO0(<QKc7*==bO_bKj4W!0V|j1S|LI4%XckH_64ZKyOit;l3G?y-sM!w(xTed>j}wv;<|W|^!(&`33&qal(F(96i(%Tn_$O&F&e@-8<q!^PBKfpp0KPDB72u$my<YQSIXp1l(;?lN5K)`1%eo)6v|P!07&(n!}r1-^eYICsOreqkdM?*$RbOy^Zk?8obPkK&-wHJPjqZ-Iyz@$x{S7-@|1>#&Uh+oU}S6=8cxg5p2B2U^C**zkB*EH1rQLDNr9oK&?C}QXr4j;kx)pc$}})&n}LDB$R?n{1dM^!WDE@)CML5tn1FQ#$7Qr`!2yS{7@KB;3?Pi*)@5WI@Zkj-x-G*<fP{_&K4f5EXkfC<1Q@8`Z5NrgiUX#1cI8+^n3Pl*nMjcZ7MGLO7OfULh~R>iS0qsS3a;3_^j1!EwN5jwZk3}$J9KKelGUv;C-t(+Dmlg6Ex9hX<hl^q?ge8PAz3c>m#%nC&qxH4D7`2kzN{oIaW3{LJq9Z*2uVt<wp=p-4Oo<}53G{iuo5-l@1+7-8+acQjbM6|de^Qz(!P`4{>!6ah{6|R*IBEWU&?92wK~<<I=0nb8mA&Sq?UNT^_E-)R3#+$ZAk(`QsUrvIFyp-1ATIc7bSN`G<i%&9*;ULkqA^yNj;S3g(4N31W|?^(BoFqC}hdWAHQ1iQYHTHl*yAk*4*^JrcBCRZtFn~;)sM)6{70#ozD|`iIJ$~Ee^l+l+Ro7uUsnm7g|16{aRbGzqq(1|HWl#xN5HPb6^I*_~;nnfsqU7@Sq1Q%N+RDWz1s1=}zm6U7%go7n^Ks-A4uq4-ChHBQQ)r0Sldj1vJc{VXFqaEr7vjBhVrOA7Zeq)o=zaP8b2-989o*0Ui8?9BKe<I5Iv)d~7m2vg;4=@W5z%BLb7LQu=zwiCX;zwW!v8ltY3ip$a#Jp9+y;=cLt<oG6MT9Q5K)k?$K#np%QXdrC;zp`dWr6^ufiP85oTD&3#>#^r+I0!0<StQRB{BcbHK9fc?xL}j$=#t-n2m-~d{Pvj-y_5-x6Uj8H`q*FmrtJ1}HYU%z#oDlr4s>(q>{G-IUfA(0VF41#%q0;a`104J?IpD#vG_X{#tVo4~MZDZ{fTd+JZiaTj2rM?p7>Qcy8yKz&(E-&Oc=|?*vlMj7U6s+2)jLfd#i5)yA&UFSw}&oNhT0R1>PnW07#Jhd;LPXzKI=ned~UNIWoz}v>av0w8RreZE=xL{t6++~A*=wbwpOf=S*&?T+8LX1iz}IeLkgmDw6CC2lpq{e_)+C}@h+az{iBPX?~;}x5heun(a1a3T6{4lA-Q88HAaH54)!E5Tv{XPSUMGaN0MaJa0bh+qnz}}9%Mvg%V>-hQmt&<8Ir>=d|hi?8N-i;qC68ERJ(2kXEtQ{aTja6#GKCM3JIL+>l9a<eJACv(+fk1u#Mkvi=y-joWrOT7AwMJ1OOBi0D~|9BtS?el1PMd@lX|hRAft%$xr2@*eFR;G^Y?^MwtPD0T37n0t5i2qfKaqC}N?4Tu{Z`7&?$X?F_J2TP~}tUvlT=Vc<@#G>Z%EmOz@=pw@U^%{8lhDozc=hlQ0I|I^2J^6za1wRrJ{(ob1bzG&(wF#5>!%w8hacxPH;cjRUtg*@Ev(1bQ9irX?WY(ktaN4}7TXvC1%-dh$o*SnK!zD9DJ!Jf0=X$y>EM9A7a&?l$oIw2~=3Wx*Q2_r}{Ot1BAh_&j#e)KTVU5bz58Hm^-aLGF?YX^p%Jj4?gllAcG#@fEhLHIl76yZn$!UdWbcS}MJR2Cp<lO!w;Y$Lpl@_q9zCdLLepvzb24S)@oa&@IIGhvJZQLFh|93?^^lr)q@VS@RN0@<h2=AW%}K8Px{?j1R5uB~$!(<TdM=BY_}g;mfMm9R!gviw_f(CgCW#D`)$UGa}1!TXm>fOag`N(wF9DilowGfEs5xo(GZ0dXj+ARiM*;kfyPbw}o>L6x2HlD)Ob=|seQNtNrF0x?!IO<TzB0M-})u@dw;YbJ==FBVs^JPycf%J5XEGv?(HQ`r0J*~Ui2m-b}!jT8?DZna{m`y*wsInAWXlC8sE&f!^|<~er@V>?^3ZQrZ}Ill%_FK19CK0OtJpOdl;VYwbgt_h-akoK{Ha8}AvlNma6jg17BI?7DycojWL-eTFl0H*J_`C}&^pzxN6{Y`U#st#IhGm4kNukVyR(gheOIvFLm7`SK)J*flV*$Bkz7)W>WQYsrWJEq$c?qVOZ4MU;G9Zg90vb?bB3~JqHcVuUy!~LCD!#WbNxQpbbv08|~!uzQtbK%P8ivX!U@vfc@x_pN~h2#tK<dImyWQ=yoY=qAvIjxcom@Hv>@pkCsKhy-P!ytzA125G|ccLN~(LO<0aOa5JTZfkbR76v57Rcc0n(J?IJFBqdB#iHClBgWJkeSg0h3i5{KxRbe6-*hix#dspo<1XRXcv8GZIqfokZ4Q>YBH1wpNP9m@^Yj<B#9NV7{VFiRlFE-HUfA2QNZ{hp;Sw{xIn^O!t@jHV{N+Bc>&xyC1_<T&x;DBrg#)rC4rhcTaCWZ^=bv8mtU~F8EFQ@b6t1C>x}ZaEr!$8+PZOsh9ryUtOaS2JkLDeoZ_#DZxUMh{~TuD#s7zuUq55zNAu>)yWu`y`C_zgIdH52mIBNFfN<t%Y(w0(Uf}_ga<m$3tLHl^_({0I&KVAo3EdU|F@RX?MilIVvrL|6OIUOP`GXzphf;<|a}?6&6G%lE3$ujV5Y{qSnxoarMx@>gS}!-d;IS)cljkJrL-vVJ$EYN#;LO@IOs;&DPVy;uW|{L3G1EYjYEbxdt4c}_$B}fR&6|VlKQ9QWdPBTwqRGMlWN6U$-t}!>v}iW%d|XSXg+U%2TDw>m3h4R81vCw3&hM^8kAi-faBIG%B49>omOixDVK2kyI7P^W*=1kpiw%H$!zE4WsxFBe19aUaz<8;`+7&Iv_K$RlwMWFw6F-eatTJJ6W~C@i9S@uV>1Nb!e2_p9SO((^$uJJGT@E8sAsXw<U^d~Z9(Guyk<}p#eaCh@=9fCj)I-1yo>U+cvw*TyV1ft+qpF0$x(<{&;WMRY1OmdBK*&6p)=_a*o~y)Yn#Fj@8l6z&>H}qyQ3g`}M#8<R>NPi+tj+l|CouuY`@ID3^^U}&A9Q4>@gcw%dNW=6F#L-dRXJf+p%R2Eb|{MK=B7q-i5k-1qny+~PeW?haIa2LMR7lU`z)HcirT=9Ff==u5Q+eSq4Fk;GtFZ6#0=K$AQ}iFeu$b~(A1``<RaPCYN2&`i}p#9)_}2){#|o%p=bakdD>}46zzAyr;_^l_Ft<NUV-}KlpFZ68f=oyM^{F#y~8+J$*F16**{1NMBQfp3Z8v@i0+I7KA1+TeQK;AMA$K+ieC=!5}?t!+yQAPQjw165uu9xL!W>KcdN8GN~+Nejacx8{h4D+YKVx!r41=yx&W@V{R55*oHj-h+=W!7P8WoT8v1mU`A|~ZZ12E%5ir_IFT>TY6)cCWbG@L(1Xz<Pdu9%g6|ztb*`88K;g{yFEb=pkY0V3&kBeVaq2>DY?BKzNegE_1f)<+@0YccEXb{*9DBPJam_fK<?~}6Cp?o+{$exb@JtQRSfiJKTP6a_|*i?gB)pX!}gf?wQq?;tx`WTKWSJu!eaj}|lG7+F`&K;u{C*d$;gUXAb8V=ePcLM~Y1sg-``!ZqTZG#x}Uy-E4V6$?!L0uc=m$Yz2ynG4F+b;`5MGps!dTfLMb?8pMmEc;W&;_mxap*H?5+OA(c1E39O7Ej=5=0sV=>|qDUkW}$JXG>f)exP}x5K8~%*MF0fq}A=phL-rP4rh7{ILB1jfbSD`<(3lu)YAbf>`m##e8TjmdRc|dVurP*eyn02~+*+!!|xp$x4^kQUXwHqqM@V^P3wSOUV+Ei_7cOeW}#6wSMAi*&h8X&6?Lpzq}L%7;46>v}1j8cTcHz8Xw9G@y;nzcD{HBx|4dQ$KPWrl0wL7<|HZF!%{3<F@~-e+q8#lt=$PX(O4xw$9pNOO%R`!ac4EUlP+F4(llw{6AgX*rjxjdD6#r#B`mQ5KZUFp=X=LTHeVi5F-9pB%9GorDWM-w(-NU-Gx#|fdR_N7jCg@H4%f=%8kdwOD1<cFEV-Cb8>4CLas`nTfLMv2u^WabQj1r#kAF2_<S`p91~@Upt74!gfNV*KF90msX#+ci-(B$~2c!{#1T=-I1jOKx2OqV(b7`e&wkXbWf=0yhjYv{ZtvvTfQG_mldjOy&i;bu5fyK&<55gW6O-yFoE3?V4F-v=ESoGWU`qcy7CtTQw00dBRNfIR&;u9`yjc7t0ESiYk%0Vl@MKx-tP0wUAHe04Mz8AElB_WUox94^x{MvO1m{Oea0usE1=4Psdj+DjNtP9E*KGKBI(d`awiHegQ)ZL|MR>H6aDP%ZAcVlmP69L_?DfY{z7uJXxQok*JIBN?~w|HlL2YnIp&9;s4<91vpyL1vaBUg4!M2*~Wp*@}cExzn#lRw2K0^>4@@LsTL+NP&;MaiGTGLS8Tgy9e3kTM8Vs+I*hPtWfq95>qg`K*G<88}9ka({l34=D3Hr*q}#l*5-PKQIbJTtvat%8B5bNl$`}a=)6?@FZ_Q4?t|TLlD_qJYw%^s_ECUbY#huSSKha{~}FPE{Uxt5&~cjmP9K3-vYj#SJRsAvQTwPp(yD<Xsn6C>+L@>Iydi@noU#>BC&*=pxD@<PCIP-`4Jux-E=nW*oG>QCNeVE=iM?-t70=QEhpxQKfu{{d_7MqSW2QP)v#heR_2LXBdj8kgW~#b#li}C=(#Z+M&o&+%)_r!Pn;;VZ#q(cJj5&=4b*2x&zXOi$du)8@lSXeq~fdTI+oTRfIk-lTf8Gg+mB?}I*Bn^4;t;QdcWqd-*~l$=?npGq`HPM0CYR8Z@1sgl*$zlsaQ6S@fpe0*3>z$V=nykNvdkA#a0C_-r51eOwlij3@;fQ#S}cr&|!@f`==M%cc}y30K{ubOqpkc6Q~9HL+YuRK%wnvZg@0Ya*2o0kPPf0X!24&=&~Y@gJ4dek7yi<wDWdK_WS4>#P&p$<wKu*`U**OW<QM&+%tt}Z2*<lLcuE|T^G2+IWQiu_5$~H*xj;1NlBNUd0fSyl?cz+;V3=bBq^`6EJ+r_HA4#mO16c}GXIXj$Z|5MgbIY5jNk<dSzejV<+^f(&u(6rVC9ANE2Q$0QoA{By#3#}`xl3(9_J?{$>i$tHF7bWEb_Bfw*Jp@N5pc>oEQsp{IaEZse{g?eLYe68s&E2`??iVw1={Xt6|Q1-pnNAp>Ta5UvG|gD&A8{xm97kvV;JvA<7F=LdjOV<c^<e2{+x3phieX&=k4K5vx0<N^%mExpJA4DnUZS@D#PU8`i6waBVzY9x~z}Op;!k$_{bO#}J87#BOX?244(+5GKT$r3i?ehihU8MNq=)6>uRg?_@q!7VTE}5K3g(&xs43x2FTo-h~dK(;XB6%sCPBY>fLM&Ebxw`ct^xJVT5T(3Uf4YF4sC1_HXNOcA-jnpAObo05f`p1b|`S9z`ABZLk9tB^FDwq_trhs1P)I}Vw5la!8un6BtyO%)Bim|^Dtm&81lb~2^j4|tjAADdS4fLTveD^k!6QYj}XE``RSjENDY4=b3RS29V_zAQYDVa+Z%3A@Rfk@|!)$Y0F9+H8TPD}-kk_M$@Em8d~OU^L0rRIbIweT|wdW_}0$il%pbnj7ROLO@3{1FqP9=+$iln#MdiVEvYn2vVZK)nB^F89t%^oLsi<2r<~)&na!)<XVt(0ADMg3X5MKpt2ESe!g`e-SR*T30wl{C5JX0ZYyTKXdHBjrheI75YK#UMeQM#sccuDwEv-rr+Abf9YHP?FTohjB5*WF3Xlw?uK28ikf0nKNeX@-rhF~s!osGE_LYnQ9HdjLxaEm;5=r*>IA4!H%6ydLmlprz-FWCOLbx_`9Yr+~(tlmUPs2m!O7m%{hv8bc@ZPLO3<&1P=bz8$BiG1g133Pa808=!g;3{2AMEZNCs%MTKzABynti#ES{kra)BkzrWa6N8zssSzGx8K+4BYuLTb!a*GFtZtRocUKoW@t;wC5&82}prbV?E;Gdb<!T8sEep=o!U7tiH<XmHuW#T0J31mavDYwXb>9(S-Hhc7b6k_ftKt_ArGk^%3T-EBdk6B<e~I<!XIb0(J)<uIfpuoKH?m2dh;VH7oifrBl<8iYKX-tsNvSl<BAUw?tO@E|>`Zmgw%oIGh%-&EWVTeNkheNB_O!nWw8GQ@{)yD@9F8ybztVC>isW?Xy790yI1Y0GWpKH8CK(Zh9!aKc6nCG+WK$_XRWB<XNA3GK|jq?^nblU2+)votYF&>m6<Aw9l5a)4EZ)-pB9*wm!hURDevE1rB6IL*RQ{QSb4Mjr|3O=qDm?e2PFnDDvKVV19Qww>qI(ZSM5Y29=UWcv`{$AOFRo(^(^YnISI#S5n?=5D!x*M@vRH)MBIZF>hn%Dw9P4MFo`jjm#zkM}|mypzbfj_+p&26x~a0sG9$B%>_N6vQY!oPMj#Vg9v;J8o_PAe|)})*8*bF$wbm><Yo1iIILlGrnE$t0zH)Y>V?08Abj>qeh{9h$9R?8dOe%MwT`^&BNKNt!1dk4pL-f{?>WW|49-DM(~II{4Sh+xr@RGm`U0WAGC=7|<ay2V7lBqoAOMB}z<s&@^%OSL6ErshvtTQPR`<c-$MRn!Dwupweu*Y1xf;64KSovTWH6&&?VBK)1W=Ine00k(G$^z{VcbrS>ix%l=8br=<)Y}Dlnb3$lVtrH!w*O2GCC>}4H;OGO|$+O$L_Gl;IkmZAF31LZ6O{S;L-6Zx}-{(NWS5sSQ{}L{Es^wj7OOsRdoU@8Jv8p_gAMFo_X0>(X+^|#jGyhV`bwZ=d!Vy-fnnT5aI9rj~EO#-CjE5KkrTL9XI1f&yaiHH_^Sl^u`sXg^vO*GDuBWw@pKq-GPf-&{(HcovAGiMRmH&k)pBBqi46?o?eSjZ7qw-AYLO=8UGqnA|*^vUj|zX6%TqpD)&zxkmM<WQ}lQ(Bf59hI{Xq2VUORV9MMCz4_4s&sKJAm59-0IEFt)?Q}1n-{vPEYpM^!}S49X0#5SwCBD!K=f!M1=Cx=G+8#K57#B=}`!OCUK0Xv66nJdh1IjLycc`q)@l&)I+9a-6eg_u>s6f|Fjys11dViZwnPo<{wF(tt%h44RN<vCzog-ly+2`dv*#p$e-0>eW-p#bli>+4W8Z9Ra2+EE?X2h_9x2p#uQgSl~gWF_!?bUkjF-n>GVf`Q`O@yCH0j$WDX2PRrgq`xbrFiVjZLi^Mc@tSiSnLW<^$E(43d38y*Q>KY^*@Gl&XV2fZ^z?bzu6@78PgZq}X3bne04(T|d1yIpk0>-;sW`#$c95_ARzl73%6`oP?d+IUPI(;6H+YF#{Owg?xEN6S)Uf&W&G?DlJ;Wdlhm#^q8d?dwm`=P*@~z`0p^E3)QH1D`l7p_PugD}yC;AbH5;n!(nOX*k!qx+EBgsa#gpr^wl6PE{`!vH*#*sD_=E`iRMlYC#&OxvXBGA)OW43EiK%DUvusE&WYAn~mV_U8jAbiYS86<BoEb_7P>bvMbH-+#lp)(h|m<4<4h24iKD?_t-vT5L&%}uyPKdH&o?g&T61@Ud0!17srkrCYS3@KD7O$qC)yxg1Pzs6=RGnH^V?L8m8m_@z;9)YaEydbI4ouYmNv%nc<*S6x^8gkeH|6vmYG`W)LR7b<DqC|GUy&Nv&>nZp6r%Qy8{9UytC0Ht~O?hJ1ip4LL99XGkkt!vgYy0+|i7!eqZ4eQ1HQ0>c7kACB@XW%~Ic)f-)w_#snKW^!NZi((5KRt~>tqlebz>ak+f2VsH}}-+Zk!$U<(dA3r8*RyjR@E4!c63ivW{y^V<9>f>w*f!z>p5dam@K@2U$i{Jvx_Wn(_hl5uaG}<8&dFM!Wdi`}=Rlu)VG43|eJOcjX}^TB5k@Ivon)9hSogW*JyE2?#5s7!(7458EUYp_x<|xX8f{v4EiJfC_hoEA5xH)at=p1Bs@hY=PJ6J@X6K&M!>NqPSg<v>k|9bxOuUp|rT$Y<Q-<)cN~MlPb=3a0F=*XfmtxPz&x0U|!xfA6auqOB};wx9Aq3e8A(Kw&n}JGDdrmEVo(Xqd=2_<1&1ykl}R3^G<cihg*RO_cE!xBy@efY8*f}0W*rw%XN__``dfiK+|DJzd#uOP^kr8Y-rR^I_SC1lCm;C^p*R1#N<K^V+UULCU`X})Adisu+fj5+Qknz*GMp-7!{x@%z9_pM6q&VY|j4cA1{+8o_~%_^mgU0a~AggFli-N*7tr8BA^ctn}IL(0RuHGbRliHz1;IHSkFpW@bQaooXrvJs3I7c(>@weYSVS|<!zz5bVgS<QWvDSC6Pkb09T&C+ZdMxh%+N38_+--S^tzbBlS~f4a>qaH;M0A?-3x*z#8i?*Y;{#wg`ZlTw<0&sbygv_dAKJ0HJEIIq83msv{XS60c)nGLE%3f%mZD+f7nU4LyJ1A%&_%Wcpfm#V#a;Fvq6H7Xwf;YNh!)&x8<z?P-%U+9>j&{nB<J*EUxwGeWMiAXWuwO%XI$D%6X~F!<YyIyCbv9Rkhoj{F%PfEN#8s)W#)7>o53_Qj)=VM#l`z`eko>`7?yGzRmGk#Xu%BiR;!HOPh@YX(odBG#O3h)E&E)0=nOtS}Qk;*HkaFG%Wxwg72pYaOk5>CFP0sknN35V;Q{FzkDOOIR)G5Xy;{r-A=q9G)~4C(N1<Cc+F2&XE4gNbIlP#n<J>%N3I))?#9=<ge4=){s+1wQ_Y<XVH8qsYI1KnQvpujkOE1z%*S~rK3sO{ZqS*)2k@ac#85Wg0`tH?x-Go0a<F*!xueYcK*L=|30X)<5C>qql_M);-&4>JO*}4k{Vm`>a}}2`rbi1#DRbx40VF^$AzyADb{#-0tQ!|iRh;opdBp8$ZdL1N_@XfQyj$j&m!+g1fNk?gsqg5-Z>s^js3EHZMGM3%0y<#J((YS6&3K1Ta(&rL^xi(y4S@Z@Ei1zaXssDs?$9o9pLr0>Z)a|Qn13t+Xa*uM$?PNszl^G7mXSWa?1p^3o!!p+7eCV;i?JcFLL37V7i{YIJ#Fag}#T<H!&emk}&;fYL9$hsWjQwQSdwqy!IVZeIA`YqD6(+E+3k5D@~Jo0ZH=tND#7E^0Ih(a1})!_}u7@Zo@kKCM>L#$1L~^*SKL=!1h_d<iYG}t=GXQB9(3iX!*7CS9Fx_+0t1#ScjRMd4(`78-PbgJ>`g9RRVlO*o2c=3y#I={LYcJTsF0kPC$%NIPWb=Q?QswhNDs(3K%(RC~in7F<gJ5lxPnu-~u1^{S(s(|D)BrsmPiwLx(TszB$%48<y`jyepz00Ea~Q!WPj5eFX{9YMl6kRt~2Th+~DoEFf-?A+zFNau%_^P8+}07Ay<a($}Zux1LHv;R5-1r4g6PIsXSgv^%PW2lTn+`SX)(NClU8{M<$}fhtP45Ibg>4~|Xwxn)X*2VfbRgz;Y}FQG2@zXGelvsFpYap<9$2_8!zA+Tm1eI}(>qVo~xEd*Q}>Il=A;Q089f#RaexGNQrKC?8%;CzQ~ZqIXg;T3%Pv97FPaQkQ2>zSay*%Q}0Lv=AK>C$GW<%l7*BG!mX0LfgL9m{4FNU;N6K@|@`U#X;#O2!pFM6;OXYQt;x1|AX!D&bX--@hNw=4!PfFW<J3|LMy&xkN5uL+>o|nF!F{qnT|_A-~$c{49tG_77)y91<!G1zuxS({=Jb=@^1|vjL3*_H{I^TsaE;J$WZhtP)$<Pz#OXb<aoehpu?^v*;zPl^lWp@M)&%3eNFJ&)>`QaKJj#rcHG1-Y(fT8Y8aI^5BeM<LG$w;j3VnRID)cfZ_i)TZe0OfU!8(t9ECzli3xQcX#b;0z`tYA1~7pV%OvP1B@_rL>rcU9gyHUfiEAFXo&-DU5;a!YvZEYH24R6$!~=4zAsVP>kd!~11~Zi7+n5Z-9VU3xJexi$V3NX^Y~3*i|H5yW4#M}7@3nf56I3J(Rav@0`QNgeC8ZRGLIAji5D^;iilsCzV=)t-Qyo<PEL9bo2VmaNKI2!oXS*?M+~X3J*#))E8C`E%&b;yi>Nf|js_u9cDnqRtWO7j!#JNXz{p2Gy6gmOP*CWMlgElObMogWBQ^F2qST2r&vnrpM~}T%9yn7V@hd4glQlu<BlmxObyFN9WcPlS!0@GpFB3;v6ZU*(^57wM?0du?YW}#C_YM?e;w|Fo$9K4+R{ofdlP$iOA1e?iGgLByhAf_hQD#U}MwQFaQ)WM4<i6r&wf)?BxW6=sn_33@X)UoNNX?48Zj7r}*3Lf&A6%Psi#sQH1+;lj36mX-B~Fi0iqLJ%)khUsD8Ly2<v99)JBZWMHj@LfNit}(+BR1mRGF$t9e`axNyqc@&c`YDlw(Si9NP)fk%$mxu3e0YF7*L1vd|$(_jcL&<p^V^`fLz$Pa8#V(m!4=(+(Lyr0T(W45oB$`AqCDmmz2rI$8GFHZr2$7@`3QUfajQ<wT0kq}JZOWKy(O33-PFanHW@-*8e0BYm?|K=oBpK6C|01Sm*UF%tf8jQYe6b~8MkY#?gQ*baSHX<gI<cbVeA*Mrz;MVVo@HD-hoA+&8$;sRx|aZLQTlQ7^5iaH?j(LwzL^QCCnXV2lQ2Bsf~e_snUd?^UEbzBhSZJC)iG$61nP6DNgt}7YaZhl}BzU&)C=*yPKYTJ}0G~^*E<A48x2e#zBhR-&nyz?i3j&K`nsb(l4*`mIYA4R<yGs+B!3I$wBucrsF57$bhPa-mgae^=?+FI5Jl2pM=R_sO|MzRYch31pdiKb9#%}IIQ_M^m?vtv1<P2qM13%;3S!xW$E<v$2gApyfqX;0-rOH!h;?7O4Xhe~ANzy8UfJhT?dqLhTtcMx;vvB?#CW+I7w$_T*AE)I^+;PiTj0-C;|0W2>A^DT$MTab$Sk~|hw@%t^AX8&*1?5{beyofOB1sio^(7CEFlzetZ|C7Zo<J5HtnK5i~{leHT;NI~ZSWlV~jj1T1sF<&yLn)E`UFC+<d<KNIBR1rA3}f=3oxSp>CV?4yeidigP=Wn>W1LY`A1(5xaf^)@>Q?|>4}wKDN#V`xZ%)<0Ms;4K8l4KC(UAzCgJs^?%AiH5st&FeLv|FefQ<$t!sFnQRnU6DZx7v{49N9!g3<qL>}$vvDEbjxt9ZUjn<dFgGz}(FcW?_4Ypycmfw3n<<X^DJF6_^f^RRrf!BlEt#UJi7(<vl&1S5V-c_%VUVHb#n7u3<1b!qCL!pF#tG1m1v)H_%Lw>kL?6JGcu6kRr?4!B&V#Wu))O#A}w<T`D+ok-?w3=mh91T$gj1vOQ@DiJy(fnksFhv)--W$&0Z9sS4+M-to>_wsV#1Mg!g>i^3rL@gq&6Up2~5l*8xUm!<3;y)IVtZhD<|Gyo%nUlyzFA-&^{Kz0Sj5$iAq35-lHw=LbI0>Mw^9T3&2$4N>8?LBAQS@t@2`scVvAEBDywu)B9*_>*&u^g2FGRRwIAQHQ^k;gBtGG{FFFV>6co3eL=zMefIT}oEigDqPw2Dxc_~4`BUn6+&eue?aKB%^#nWg>~bz|t^2tx~xu@VHZdj?l$XKkSO)hJIyP`POV#F)((W4WGbU8o;!w31$NxoVx0ZUBTD+~JNy*LF2s!qQ&SmvE56<cXDBiK=5)0IYS&k-XJL06<D;13>q3;Q2(g>~0GD0T37u6Zn%^+vueOj42ZKtIRKO3(jB>BzP8>T1#y~xnAwamkO1(U0`Z_qk2I_2r9TPns}NzqJ~SOH*q6nR=djse>yWP{n^LmQ^WVq0SoV7woPS{-wKD(&<d;cCt#q3C%(LaI2mF+ID0T;R97amz;Pb$Ao7BKP?lCqX2O8KJhci+<6Mz6ksy%R1~WVFg+5Fsf(;exf})-oTe3^_y!;1n4_Ww$yQE}W_7oh-KT1kB7EAm6!F$BF(IKU^Z$tJ$wfjE)N4j6|w6l$p<U!S({Bm)rV;u&Bm=x5^;VPL{OVko!{PI;pt_>V-?k2^e73JE+3GFq2aLp9Vkm!%{TfN+D0c^ttPNPLOUU)}GF|`ZdaoZBt1>Hb^?IHdNkj?o&{Ade2Y;*Q}`6)vAq)i|V2`ud_0wI+k`?xIHIU9M{gpVUUSV?0UMq4-*1@N=XGx;9@4<dHtN5VG2PsqKcYT$&#00k5dKgZ{#KbH3zZM$<EY7f-daO2r9D8X0<U1ewERa0DHu__m37|BzuAlw>}AQ6nb-VC7zVV|Nz;>qrjan)3AV#}Iace|Iszbr<9V&9aNK0aX9^O?AYaP}c^(%S=wYMm3FyyK!16A3v*gR5l14U?C(^e2t4p|nP!uzk$(AFyMq4y#K#_w1o%Fck9rGbtu>!>D$uXo#PPe_BA9YE%-Dq=2ni8GwMou6O+SVCGK%Y_eF0UbS3t9@f}~tCJ85iERNAMi<%w)!8IbQrgM^<q@VpUK(&<427deg$kigLOkpvkId_Z3<#<b94Pg1t~}%X{PEs9WM$COGgmyeGnxtdgT2}h5Ck0Fxya39k`_ku=4Xc4fGUXX#(CYLR}#<nKhUx`i>1|QR>vR+5!k<aX|A48tdRDYUvM1Hvofz#00bdpe2PFf9j%#OXs@$BrdPvmxCdS-%esf=|EOMVIg?3VDDn>M7yh`r`h>^rG2;g8Z4F<210h&5O>vXXX2+bJ0vJcP=m_esJRtdpf!K)%nD@{0PV<PhAyr(?Hx8h-p`L4~t+qmCeQ=Exm(;U1ogyK@ldal<44(3NfCqLiedAwWCL6IgX${3l2{QjpKNki;<q!d<1~vj<ky1~O740rq!njRTH_jDaf{Zv8x>#yBO`8x<lz~{=d9$0hBu}pN_!>O}dVQkXcPw#U(-NF~4RLHNL|Z6lT=n(hel7_{T>r)ipqq|M)^3y<aIF!9!~1C1X9li??~0ZuwRzc>^G-3w8Nd}5n1hfxRXz0NEw>j0eQ#fC3xk5CNCFPP48!8wXc|V=jwhuFIbKQaNPl@!Jajf(%r;L>65>A&k8Yoa5<)Bkro$lQ_u`Znk6!q;4#)uejh$0e!BbLC4^yA((hf7FAkH~=Rd4SB$Da<B*3-{QvCDz}yOIis?<Z9fjmHv0O4v&hv!j^3gP4_0+*ECI3=t_3oG+BtHh7h{jZu&PWuJORS)R@FDT_gvotun!ROL_s?|mXm{8XSI_WfH`MVj^j<^f2IChO*>Ub&I98+VRV+ER!O>z7q%+!kzbRO?%h@(>C=ckA8|1K4=I{>Sp7U-wY(!;#5hEcl+w5+$Fj`h%^`+5RqI&B5b0j>7SR3aPJ`(|ql@`x>~5iq6)7-MQGfY}oE;Ut~qC1Iy`JB(2-?aLD;vLJY-Y5$7CkRV5;fwjmCM>i-<y9Oy^xfQ%LS+?mCZ*^bD0f+l62bEeTQFTqq)UwNpUCVie8{{Py{_l(%taj&N{+}=V@q<n_b6M#3*w!Vvvm5K4P`LAsR4n!r}cuU5H9@VuyQeqa2Ae^j={W#Zd<WzyPFnd~2noof_XmN5i2Xt=5tMc>I2&piTc<fR=w2!j-y89!6$$?1m_-&Wm%Ii+OJ)-=eRHOqmY-;L_q>$mBpa|#ou?<74{L0v-ZE`lKs^H(3!Y;~m_f$B4F&mEOJ8GEDwI8d*K52L;Y@-HF5FjT~q90l$3UUsCXnF2gqpVo`n7iiB0=NbGtHM3=Q$xv$AX6a>$AY$XO9U+0>-cSM)>lvj@w>>F<*TX|B46-fd^L5<^3oKQzLQud(cDx<@5JnkUqm1p8=T~Mt*UmH?6s!;9peo#J0uM+ImK5{>%6G)GWF&Z2++WumDIX);akJo3s96`ZGVP0!~`$E@EAzBnSf|Yfi1g-8VOofLL+y1SJWoD^)NpbzpIoE7jq{>AYd&CH}2JB?d?-{4(J(yBC_7AbRa_+g;mfayyctoziP6-NUPZ(HNo-!9+Qb6_@`4EPCWmxDa$B&R3u`tnn1Dl#-BQ!Ks;P|5fYNn%Z^0HY|;z>Gak*b2LwZlO=x~D3Y6O=gW$Jg`J}<dSjnQIt8L^<0YJISEML7z>9iYckm>WlWiEY$d%G6Dr4$e~@NnNt*W|-_wNiE$?r_nT9tz;K-^a)636t!!Da4})2La%EXkx5nh4!wHl9zI9r{^nTHCqnGQMw!<EP*!}AHu8lLJY+g-t6+gPY~dfBT1`(f(eh48!MVGV2^|q$Oxs`jrcW2`NnpJ{>2!&4i$wO6l+l?I(d7b1#05O9D*g4^6tnVH|JJsj*>L!QSy#~F0xEla}_mO{PvxHfqty3a5gmiH`@t5YTie)WshO+=)#8VMlA+n9-uIL>dc!=+QMh1(I(G~<gN{EE^f&aH4(OTb1h*fG&X_Lgd`NQ0$*@U%L<XUw*1!=OQ{c*mjIjS4@ecP##zy`F7DJje0YZBO0o;JSW0s)_H-}mN@1jMp<&#eZuKp~UVU(Z_IpR>j#<xWsOY*YB*%Yna`iQCaG1<cX%DtGkuhVFGa^20g7c_1(p!6u8-~7phFwm;G70vwLbYlqdK!U`^^U}?T7(TEVjn>|c=1ZocrH34yvzl4^M)cmm8LAt`@T*Y+{?(#L2X-0C?^6mX-7c{L%}^kc-?iIcKTopKEycZuORnRG_m<`ThBh|rCf;|3$25i?7H+T*@m?=!T1U(?$8xCXqbMFon*+A?$w?ue4guQpUxEmz>v!RX7XHNXx~XzN%_=8I4<4jHfa>ozePJw?AN4%QUsZnh+YfelW%wXa!up>4)NaL&u){X$6XRb^$Og~nw#b^jXclQf(f<xQoEw4UV6lAIn`a#u#04R1BV}i2*^sVweU9tSyygTA?6ON!)FlVSpSsFOjNBtIF`GAvxlKAJm21FFjhpOajfBGFxcSnzcJwlSi{#!%1>>e^SKX!is8(C%8h5`76R7Qt_{gD{)mg$I_(NoTA%;T>_W=~=&CuY^Wsen;ggD@q(igpMbWQ$CA&0Zj}aVW+amC+r%(2PC}Lf{7NwK4U|5u$WN2J79c7AjLS@lnRD#KnuG$h2sc?S7Xz1G+y0x;pH(x(VkjtnMcGLCyd<(VCAh}_R-)DNu>N`0Wt7vq8_;ZsOT_DB{k?F6wF+lk`OIIE~R9ZsKmFwC;f#9<UW3o_&yfkZ_3%KhO=&Z{eCiosaJ_Fi`9x|M4;mXVL+>@q27!z2F@`8w6@x>A8pqTCV`>pa4JXr?lz)uzCQV=@_NIcT{6Vy@bZ+%!ZKjSHTqm7Obyc+P_eum=5X}qhyRD7UxTGnJadtN1wXH9cpn7BE4)?TLe?0c&NXKoXaD{p970LxUrfDtMMJ>-%|1*Bb;g{lP9^<{4>KLxW%p9uwwE^+(?o>2yKc2o<wlpCqtfrzZcH8^82PP$ck3+8%(nr}*P5MmKCLsXI?BEi~2Yj)iTIuNuq-_{hyIL%BM>P#VN^t$Qc#%C-VP~=APH%Yu2pV5{!V2RUn5mK&{1rb;BkKOI=3Edv0C{ZFTpS3LIpQDSwugmYp@p5==S(?Q8K27m^&uZ8xNh#O|_#=*Op67M^XJJ{l#zq^R6)U57{NCQ^K1dBHy20uYPm~9BEF8(!>;CFP&svrEcISl0QBzB$(RS^QPM%NYZp%%7u7|u9(2=HV4@rwuP<IylPedW1{~+d#aehhw1Pluh%y+UdRZy%>Sni)VG{GG~A>i1x0I0?J+=0&^cejGoGTX$|u{BmX4tFKBi0P7)y6*xIe-_nOpnNF)LJVliRHJUvHUwC}dI3io#)3466GZ6Qq+5<<p#azSQ1zi<gp`oAwn(mpEttZ~@BqTGEF9>bV#B3Iv3kE*VV|`lRJ*18Ms&ztZ7OmAD7Jv;Y?94IsN{&SkrgEbGx6z(K^XW)0#i8B$~!O#bkWBogw)E55|(4hN!M!~XVSTA0#G9rW@#1Df9c<D>cXq4yd<GKddzTCW7xLnI^v1Hp+3esPl_I(i&H*B6mFCF8x%(qj9egsUWw9A4nL%M{{`5dWrItEj@o1ozJqS|KQ@W5Ao%ua!*eFL3TfynEybcDaT)VB7!A@Sd-KtDM`5q#8Y~fbJB6y+6sb9HN?$B0B+s169Z+a)z+6|*QYIplvjM6Wxte;{XMG0p^7&GS1lTc$wKdq3=k5I!rs&Hyh8gE{Fr`ytFsK*yOvxw_ATqBL*Xc-;-nxB;Vnat&8C=L<ArUmTI!#|{*feb(8gVoqPbNz>mnYLdUWvxy<+upYzI?^T<v@SycF!K&A&b=knJMQuReWAS{Xe%%v0=!|=WQ#+n9CT=Z!<qy&Fa>AaJ-cr&v6)go+TqOZhFKpJ`zRj-KPgT0l;90i-iGc*xFR9P@)<dB=nYo0cmC4SKgh!S}AqfO=Pur5#ZeO9E8l5LH)x>O3sp%BL4#k!<g7huE)Bh8k75fCkqd+rYO$L5yBi%xLyjkmf)$o#!!#4LXoZ7-~x=-T}MHw9)#(d^-alKugmC~+FUtwwcJOUy}4GcD<b4Fz&<VxvMk{3O}&&JLlQl}O3=iQc>7S`BYT9GM-a1Ift*Q<|G(IS*<{O*`ea)qttQ(%KH=y<J>Gc$yLG{3KOMe!v|~jV048!TB{19xt$eTWZ4WDl-dqVEVi;u7e_*nyPf>(yCK49`$Q;eR;R@tL633;2V4IQiX(m<$*K4<q@x`X9T&}Qwko;@EM>p$cuC8&LNB$RxlNy<|Dx@GCG_1##i{*}4Pk0dGqR;5ueM#o2(hS74#D>{o>G-(CuzMU{4g#2vg65OmvZH6MKQx_Ap--k3SCB}E1r9?f7`5dvu*M4ZW)F3RGIS{8>Wk)Q<01-wguxE>hVcTIK?la;3gpZf!s!_NCYNsJYo@JUztVtis{Q_xu-dV&YVgS68*tzA#`;DELT;*5ldRTlQnG9Yk_E2JBT<EG;5rOg?5l6Ua}D9X{2YRk&4+{?Dw|pnblQ=q{L!)qxNvUttwPj&5@#CYAbn*+#u^t`Uc??5AT-h$<RibOWEJlqSnr(JMskO`lemuLl>eg&gD_WGlj1FBZy;CiybTbQ^v1Yvj600q*{78^cnGwl>L8KV-J@qqbBpOJo4edtnjN}8NOgDaloYa;k`bMcK9c5t>oBQ|IgQ>`@xi!WW>HVy&5m1bN%XDUwD+K!Dqx>t-DhojE6wk}&)%Z`_N8eGl~|!-jbmge(tYw<q9|M#$+OqK0w~-74)osA6yg7)({!wL|B4Hk4dqpPuzV0VO-RqoR79m~sm!sko_+r&xAl$Pz}P}1+i*p!EP;)pygZm`#IuWJ)TO5u{V*bM7vW!+J)qshuH!&N%6;#3yrtpBefX1DI&Bk?_6njEe*V=Ma7fuQoF1o78Hr1+Gxl(3bIMrUd{ZiBG)QY|zzay`g29qh3<NTeSWhnC>BP?h0`DcGl!7NHI&WB@4gw&MqC7xiPXGbpRx8I6w-Mx=N{fBw`?j6uGou{+G_5b74r)v;Sr`!j_i$bFi~!qDpjiuAylhI#;zG$t-r%aa3Ify|XRN4=J~jE);%)V=l|zgPtNVaiaihW^!@i4g?$Kde{GmF4{4}2G!;U(7TwkhrR(&wAMHcCgv|vUI>Q9iba&;CHa4`NtwEPX%9%{#603qAFO@8c7+NOjdG9KoW1)PR>N6KtFMvejGFY)2CZcMEB2yp(nk9>5=diB<rF5v(i1=n12PV`*Xj+hdh6-QM|n=%Vb$k#g2taS}c<G9PbbYMzKeF?I=T&Qe-uop^DM`M@r?}|hSy<-$@K1C{F8tt`8cK#YR#OJXAtN&U_eadZPgjYp#lE&BjTCW!58!MvG=){Pg*W08CJIG2Gb#hC3kF8MbkQkY?Q%7yzM%B{^*SRW7DAS5)t*;!K#@#UD0#XR<%{Z86o$0`XG6tjfu!1=cb71jc9k^~c#;hZK`Jl(li#mA{xvLO+zq=DS2kODug41X4^psLmC8AMfm^^P^7kw%UfU2)NVsnH~Q<}>AX1Z@um8c@(f^HVkmKDPUom?M&KPv_m^>w1u1jWaC+%C(>AvC^>PBJ4`_H%e-$m@W`jJloO(kLlu_lMd{cjdZ6c^3lo=`HJR2d&x>x=GxeYFT``Ev<NT$MXGIP)>Hq0CD<3_sMS5OFsX^#^*2siUOw>{UIe+n6WP#^t2X^HR#f8j5B3Tz+iBrGzOE=Xty#)|D#X~2Eja>sr?&ZWb*1Ipc|sG9CUU?C8c{DLxhQ<%rOZ%O)s6?f0b$M)(?qN&HcoDcBWdKb{fQr-3~Zp@cvaZRPOfmh2lk7GhKTpp=?WR{CBK0nR5wLbwn+iY(rz^mYNNEY3I&MZQ?e8@~?X`EO+LkH9%djoXnOw*lDZcs&s;l@r42YlF|lmoQN`C!NdzN-dp*R%M}faoA$<Fs$-aNcER2zO4Dq?RRrR?o3*r)H_DZ79B^<joXfz8CD!a3ycCfA1)EE@dt(z!B~4cH)W#t#l4Gw$+}g+U3g8~#&7fP*`m?+%BU5(G2i2+y+Tr3OS(mM*M;8s@enfr>a1m}C$J_w{y^yAe+Vuvxb3KX<K#E3*2wVUL|KA5g$5_9!VIPz;X;PMt_5*o!qsa7E!vxyw=crNbt=8^@pZ;+xyOxvT4N?BKIHQG$lM9Nezsv|`_CXM4C<P2mMfo|3szTHH!eB>aalvq;spX3TsGY%!?IRBRT9;o0fnQK}R_jjROGZZqII<YGULRU9BLWpq`(Z$uVOsePFZ%(BA^wJ=TVvLD0UWjAkh0W2=}vJiYPHBIO%sngG$l#6EpdVEf{{Rc_@8GU4o^nR3P+|UB|>2@X?4(3g|#5e8%!|HmZTdL$(j&0CSE|%|Du2^J$4o@%bn~gL?z}$^bZUfs{m-CI9d$7%n_FDCODJQE<wkVrzh}WR0@})``OfwMg6c9U69J5SG2bt_e3XU!;EbwXMSXeC_S6jFfanO#%=7b9M!FUyQ>8y#43o4>L*-~ZpPRq5k2=~&4ww1_2<{HA^`%%L5^Li!;Bv)<e#EE-S8>ks#VfjK=>7(kA%%DK`lt(#)?=3Kyd?(pmeYl`s8Me41fIAJ0XY}m$fp{fN;2hs*43zL!9~F4K#<3a{~JbsM_gh1yZjYP}Me(ekh_1Qp<hH32FjNY9Z|0M5YSD4Id>s$oyh&ikO6Q8)0kur$Sae$e{;dD~m98oKmj!Z#<FJBFnS&DQSUAxFVe)I@%->W<SJ`9OQa+l=-_#Q)=uYAq;@QvTGRLY#lO{z(Ac~jg@-va<2b~@<*}}55AS$!I=S^=loy{(fLQD*lw}uinZ*6AXf~N=V3lc?3O@#W+H!rD`(HwB01)tVvXwTJ-}4Z3z?>s;uz#6YOw+eFwM(h%~8_>#+f!w9HZ%Ko;)nd1!cz57-i)K8y_7srrcN`lPH#=z5NNY;SYL81}UJ%zv$aQY;jeP;a_?Nomp(uJRObqi4$!v$zcp{<v0(Ds|%mr&+@A70}1K<!c#FbkX$;@TX7SMaz0wj&cIkaOS)_&Cwf@ne|;u9<YhX(&*SOCW@@&=lIwLLn`HkDH4C%jYP=vNs>%;fRFN1>@r@Q%jO0Wl1UsOY^;O8CDMATcH`GS#P|i*4Ka+EryO%$SM8pt;{T{%#yh}E~FqTEXLxI5Jz0L~X!y8!QCumOgW9%7ZLdGi*u_-K0-=GNeF?qZ=OZO0770G@6mOtqL0bBtDg=MxcPqNqs9Q%&wG1?6c6+@GNUU&6mZbmEzxL|pap?0o%J84DRE9%X$dmk%x48m#c^0xdu#JM>X!`Ezgl9Xu)9)4R?`!v9oyo{6IWp?1P&b!2P7B`S@)ELNfT^3DcfyAOHu5`#wKtx1o?nfjEsZ?|q@D)|V98YnA%@05fhEX~buItB>{Guc&LBy1w;&CWlPmPv@;9{FqhYsH#w->Ouz!bpC)nTtgu2p8k<shTsvmKxec^w0sN_!uU9vbfwt4xvLY%0cFV6;ZyQvFlW=`2h&J?11X(%h*dZKN)~8OyrQ%O0zO!uQ-N<5fR~GAj;yOFiT(eiS|9JdSVEGSn4x_m#2EF^JOhoXAcA80$*_la-$ym(bIxS&kP=;&xiN+-sb&j?IR*#w(4rcJigKj+c=rY6P>%gv&v>6fQJQ1};H!y_?hYZ@Y3hP!Dv939uqbOA_$D^2+VnH?EP+W?>OX6sD8IY+gl@<oTC=>_%K3-mJCfHzCOQm?jBq!`y2SJ|x?~(70uy#q*`?tnxg)qQwT|3Ia?`0#64=Ahph=^XHp&Rh0^rFm-hMYwdx;6+8BQ-#UX72g8^$Jk#tk64%a%@3U7(@1?*dg>)PS3wwUWiEtv*zz2W7+Nft13QCjJjNA>J`<OKtHMVy`n7QIB@^b9Cmg&ZXvs{1drvyzK8#8@qoZ#Tq2jn)Q=y}L=&}m9VmSr!?nyi;r3_hJF=fP1^*a`Lp%>)#RQ*DHA)Kh_)?ARO3kq&ooiXUrijR1+;jQU?Qgp=M+o0_oOg9}$48Iwo6qzi~$z?iQyK&ts;$pC=wvLBPMwOFE(^#21K?0RBBfmUD{oh}sD!}natB;j*pT?|aY95juUqa@PaLYNh2=1~Q2oc1KN!Cp)_#04);R7gf|a7vxHCU7F<W@_bH1}<lsff)&2!)HOZqfih|JRehXCr|Dqd_aW>#4l=vMhNwuRvIN8eJ8CUSxG2bl=|J*iYXA<$PW%1a&X_D4@wlO6Xi6cSZl-TTQ&L0*m9m-tnjg#aogp~CnNk-D>s!UcFj%*aH?Obe$F`)1LL(9AW+d<2xM=&ozoeO;~A@A>CB~9W~hzMBa3*+Nf{aT14@Qqapijxev<t4(*aiGx1#79=;!QA@Uw3&L&|4rJKdlK!a?OZG#JOkhEz+)Z}Dkm2L+1V1fM(2^G|f^aBNLpE!ssU-qv=e68n_)gH5iYuHCLZ?lol-Tg<0Tq`%kTmul^SNFfKklahdg37dput}7^~D*kGzORs0rJ|@%TFy7}0R*Pqc$80ek#i6N+Bb}HgU^+BLrZea|Nv;IBjiW(Vo=y<dRe#Cc=B-epXBe*kwu*Tu?~G!&E9R_N#b%=R;P4Eg9w>{IU)MiU9JlsPKv9UN9VPpynVXCeTxc*Q`j@LiEW-WKMRoHrkkd3f7grvixaI<X5nN_V|Bf)aIucJ&NqeYMelXh2AZ+(#5iAxo{pwH&*Yw34OI&CNFyGEYf6>rm;Ffc<@Yev=Luj44?JkZe!=Tyu>nCRj-X^MEAjrCS1WhsHNY*mO97q{BXvlnWcx-9J7b7qNV^z3m(S8dx0(`SXsE*ZkdrM$Ssiyr&3}zt*<iLtv`6<>W;4Z!Ofs|<Osz8|U@{uW_<X(k`B;@1X75PX{{YUwHV7rY+?G2GKbvHWJBD<|iV{Q066i}8btwkbbOb}X3VB(kvawivMMO)?g)>iKaUb)uziX!Re><r+_<VwyRTq=`#HR0&7v(?zOL<i6#bvCdALQ!Bk3@1O!8S8`8SM7)y@Gx-{>lHklDfL27i16@zkbxde$r4t0T^OywP1A~lUF?Rc>p>P(lx2@Tt@1j}{3IrAK69;QPbV>Ns{Blwgt@1LbZ@~gnhJGrQqe*b`>&ycl|B1sIG3Sya*53~pLJr#&wzBJ-#OKW1qhyQS@jFwE5%pmw_UiOp(B<U+E{h3@KDCJqU1Ip+=l?wcy<U(5)qORvc3HjFsPE_v2IN&Q19fAvoo5HGny<*Q4am^DHN(?i*LD2p_riOQ9n9di!ii~=gZHC{k<&;gVvz)hgyZHVpaqp!Q(-=VOS)mM^VnqT6kDzxlMmYt(Pn#arZ;gls!Rb62iwes#-^(ve-{~R(<pI8Eq(J&@xSZDkQ}~_;X*jsFg2MNA^mh98t2K%njC;e>yWQib23({Zv*xpVt)ovR+%nP}a373EXxg7=eKt^+i3TE;GOqC5Tr2ZD#HJmhC3B@=C)WAXeHgA&R=7Nt7I5UVx>biV8VnTp^pNLT11j)bOXnAsYk1ps#RNtH2uwa5|vmd(L$$gxBtKI&0eFMPM(Yd|7NFC&(Gczou~&?O(7bu(_^-Co^{Q6y7BHV*Mt3`%Td9b0X4PwHYUth<`;;R>~16tSNKwJI<Tw3NQMjiYB0iL^Mc?c&p!T*x$N+j8)%nr{NF<lc9YyEXW5cN(W9`wjZ+qo563dyPv0G#xHKDsj=JnTI4o7u@djA={hSvPW_~0`7gudTqV+%FG<#)osCWVP6ntQVZEibISp-*<^UO!k;d253^VDJxoA9l6=W)?)dlICP%CV7rp!edKz1(BG}}-AYXGig|9_nZQ`VS#5|my?TmJYb^L@Ah9)FD>`rDzKW*pZ_7`YRty5V;WPDU#$un!e3wBxmAg=8ksTXc6+6&UQrlJSi2<8Vmn$c=|m2RFz_`@BH6xe`nV<m^a-ypFnkZY^if7~Hi<M~3&Z1%U1JP?y>rlOXWW<cIV&T8OFW&^J3etOO*I)-*in1_pN^KMcS%v9oX<Cq7|uOHxzV-B$~>dm)7kFs{S1u{}&|3Jy1A(L&XEVmuy$h`P$-WCJY?#V=I+N@d1GXiO+m;0i-`1?RtP|JvDBo51UzW$s+mz|wcd5T%r#CM9fZD0U-#CavWu&PGZG5-9w2>yMAl-YuVSU&_A;-8gC7>)UriQb)nk?@geVpdcFMxV(pOt}qMWU&l7=xBbqFVFW9UB!;qFHZh9LyW$wM5iboJ(4`rc1yfG>Iwni8i^pJ_?tGR!QBZ?_6V+a4f{%h3{ApB50bqTwg7pPiML5}8Q8;R3Ck(R-<zr;6rPmIBkIQ5SszXzOqyi^t1ZvaO`>$W{319$422RIF?_2-#<+lCNah>hK5u@BR?>JUqUS+!PCqNztJ1hX<m!pe^fCb7!5}TH||E%pqh=tujxj1c8w-gv4s9bM8xDML_7>xAEPr>^-z1q620hZ^c%pioC!EcTqcD~s{Q-BxYH?F$nK~L;y<;$_AO9~#_a9AKq&6<`86w)5!F)-sLUew<bHD+lGfcJOpIiWjsFL%N7o?4ku#DHSZLaML@my`W#Weo({7kd$7geuKRjj7!M6acTJQ`W@X5GIcPu)@sCLk6DEE=uKp&=(xQB^kQU<U2e_<Ih1Gq!;uTg;I+~=j*<RAxQYqy=W&FhF~}G(FZKzcy-z;fa3)oa8-cU>q9t*7smx(sYd{Gm^0P=&|&^=Xm3D(U~s!W%^dLaCs$?msubDi!=o0>{>@=pU08RX#mB1(&`_l+>h$k=FYqo+>JyOBNsCZ2t|7KSANn>Qb{mvkS63-e6}eso)g`${E<Re!Yf9EGLi40DluH>q*qkZ4x+Gs~sj2y)!}2&qcy-w2D#4@{VAEPQD6sEikQbw7Bvz{}ND)u>@<pTwykw5*v9K3aU}V7V?H4i6_&@Ryk?3*Pr2Uy1gChYp9s==T$^dc9+7;4l&2WeOjFOI=@>RccUyPHHq+esrC=9z*?NfmitJa>do{EAfLl)2+Z4qdA2WuPLyOY6w$^`Y3F^nx=qv7>9429rpZg4<~y_{_Xig0B|OQ065bHMBH3cMEZR(yk@Aq6uzM}>73;fQ0tM*aV)yW8*o?|9$$H3hwRi&QI~x?%nA1Lf-=Nu-oAiB!4St;f*5@p8NzodvH{Wdu(IUj!nfQU-%(q)o~nz;KC4%us@cona`@kTIZ;7YNkqV4V!(zz7V6=Y^i0JF=t6ER)`}IM8{?5BsEBIbMG1%b1P6$4&J@O==|3l0-=oe}5lVVt-1VPKpQ!VyEv*LHcMdRXDZR>xLI9EYB-M4NJb6^SG+#rsuWWON!_J%EnV?06gw=&Trj%#q>9i^XB`@H!#7z<i6W;ZaMsOUPLM@F$eB0O_#@*>+0rSf`SgioMP<X-HW~JT!sWjNbp(X`_}Wk{(Aku!wxcL1T{3kb7jT4{LH!M_wLMpW=z(TODRq6F-etA<bU#d(&jcHV!+4Fcw;lhncHQ&ARg$Dft8SPJ1~clZA-;aw-US58qJI3zsuUm%t=wx_GWo3Lo$A)jQ#dbefe|M`Z{TjY(-@-UgV$AZdZ|4>hb@rdaLC#FxO!S9<mp>d(n(TB*pRre{>uV&+dI9?mg0CtK8-~_GlS(YL-WGjyTyNHJz8uq)AK@H%;1?jZ&Z(cY7>-vUI`pqMuIgr>Se9tv(ui1s&WcElj``vNPaBiG2!vRyyl(KYqIwz2QqM)Es5CQkT_dQ<*=bO)tG19{tg_ynH*od9#|QyNs`W7Aq7`kpKcIPM8o0IRK=956(v80g_^cNCCN(;;}m<)lgqOm9>Y>d|32G3P)c@bE^f}3u@rdfeJxje!;z<u2$|l&U@~==g>A2RrtS?LSK!%HFDM{l$k^73+8lQwYKdyYt*u2$@)&7Z)AoW<R^ND<P$$^g})aA8Z;*M!1e33Fq4?cOpu@lhJWRp?pDiY@<m=;yJ?cF)sW#kI939~<^~yau5aa99H~XggOHhLS>|0v+nj5MdcO5FIs>}3`suScuW320+QxPu0Y>qCtOV6H*Y8|o&cECE<-5#TXQUSH@A+=!uqCy~9_K1apCz-4S$@50t7ktDF=K-nh^X40fZgmWNpHw&1!sNlR#`eV*Br!2D@%r2usv0nYOA!B){<oww9UlO3fa}W()@N82nt*XryS78?^koH@3eJo|4S+<1LVqb?`mIe^f7z*=Iqkr=}25ZTaVZ8@7?MdS|6)ECC^kurw@mi!b3C$h-j{hHOo#o5_vEe`N-p$y+<Mn1VIo4O{Q()p!sr`M2rRVgkLG-q45j>QH^5&t<23}cM~HhJ=Jkg=Mxz{{8F;qbrerjDRn|gDZg@dqEbLq$3xB!hK>}p!v@3y5F*?_(lS&4A$=oxvyc-Rj}jc-Gv^zHQb-TGL5CXhPR}#CP1161r{`%4?SNw#ev$<Vx=M<nmV;sn1UpcvoZbxzNpNqhC5nKFDXO~dQRyRNxKKI);qSgf+qnY-L=h%TF+}CJP^Ya>ntav=3SwYmDrIL*<r-FJ)!Q<%FdO@7*LZ{Z-mJ!qnaOcaF$1E9Ec29<ozkIkqlRyX*0GP_I$?^luCiEm1I4vtw5Y`D0>y&SuN_$VU1F;rQ+xGX>5c6=Z|1I!GSl8J|HpgS&RJfyv#UQjj6bf&#r3<~eH4F~rWO#jm9E~je?Mow;`g{Z@iunkTcp=&@1)(-)^fhquN!;xayXn??fvW%n)&IOC7sRO)tegwd(nXhE<2Yc7H>YD_%|C3$9qgcVfb<BS37O3-PHHx%P0M6t>vfpm(p|EEjH&YHLaKP)3>_XvhLcbOIH_5lk&R^mA9LFg?eZ*IdiJNuSefbuk)rjO4K7eoJYfc-aEg$;N>SLZeE@)v$p6?v&r~+oO>3Nc@MAZ>K@J)u-=W$So_tbw%SYdt&Fo|mblb*iQHfy7u|it!!uUvF4JlLHy+1+RQ<1E(H(Na01?g#FL4tZ-*B|nG<$@jIgzpC>oxBUwe-$g_itFJP=IzD34^I}2UfWc^N)L$X(3T3G%`_K(x=2pwlWzp3_}V((6&tyq)82va=RFfJmn?2X`8T3BDtw<6Z~mGw_x8EKk*}tFf96b6NK}w&dYX@G|#%n&?xLY#(0x5&%dm2dAV?4dD=~Z?V?@&I|;%;-zA4saiQLH6&gtNdw0iGe#NJS!VT@icUg+c-S@1A29Cg<@y4mN(_CK`xEC5Y!i4#yuwUg{uH^xDhehL*l24Mxa~$W&wd}Ul$Z_eo?4$$>FL*whw2r$v{@+?_2J_Wf{<m7^+hy6DpSJTut3UR*tLi>l=0ND*|6pyqo+V-5S=0P575hVxlwwaZX4vIPwwy?kxVNZT+|yP}dO49Uumwe$%%AVz7FC=E5`E6DW1Bo6NehuA38V7Fp<RBfzA+~d?bz5LO@k|qbB@KveLCB6;zfFNl&?^Qyx?m|WpKwmw%}?tY3-eIbwN4mVna{nJ?o)I>u4F73O(*9f6mjf9=b^G8)=&*nqXVhFk%K@552LP-&9RV%-UW4GJjw?U3(KdeU25+!M!$2Fw$6}Lg0gaSB{v-CkO&{Qixt8x>cmW{M3AJzD~Ozi7q;(vd~JJAS+R+RMW%Grju0KoAk;?GS;KDn_pKyZT&iNhb^6z^S>(=EDK3Mm?V*O@L`2X%3L@pO{u58tdQ%c6N0uG$3-MDQ5s4Np}MKv&iC%Jji5jw@}ZUXG*P_s-5al+iWT#t!X?N@CP@3n1i3gr8fO&eh(~^p&WZrg03w1NwqvtKD^yL)Qey@Q8W^zwjZAb7f*wrRK!XRc5;#y`ApiqnLNFtn7yvU?_6Q0U9*f7bVs<<MJUgnVgIQr53vX6!>`>}byJ((r6PGOs#{>!xJb!aeWJIto&s;Z1Nea%!Q*cPO3zbD~@J=bW=wj@sNU~HX0Tjxy&n#S;l_}140dDOR+MGZ^azKf_U939(KR<<upJzA441dO!dfrp4t*usTr(LBP<ENqU13Sjr|GSrIC#$KO82f97A%bWDd%+MXU<a9f3R7zJ(kAn(HTpTP@!)ueKUPTctw-h{+-AC{;INgoZm5%F7V5dAkKMH8#g;>In%}D}he~B!p;9Rc5lf(#IDMxs$8pT8%FFTYtoF)Rwq?$(UuGPhTBFgLtMQ;RpCws}EcBBQ`;>g6I;QEtm^>4-K|5rAVOS!>lk#{l>{c-(63r4;Dm9io;pZbt1IhapQ#+MKomLX5ly>TbsZvWNb1X;GVGqrDO?SJG?D^|&swQtXo7A^4hi;W`zFWyaBEA?mW_*M0l-?&MA1+0eYLZA8Fl5j$mc`QYY*KopS1x3rYFzcOTH4;*<*F0RP*6G>fJp-SHwwehBDoVVVR%6WC?Gk(4J!HQ0~V{*@@L5`%lzdlm<)wmg(|(WY{l!`rqTVSrM&jXGRl1-hao~6St5NW9CEOrqXtR?0tsNuPqtlzHYR#f=BG|ieJk1LN_9-x2?VjN+B<~uar}II96=D=Fu_z*_MD?snLd{#KY6%MzOqAbgP{C~o{2jJ<b^`{C*_{PDrS;nxJg{2G~2KH!<|SvFWcv-T}qzqZ^OTKd>fyCugug*>5y2VQg~M<8zvcp*<5G}cQ{ElG!!sYqXZH%XrV?A9mLS#haxgCB6EUOQVNOt)$)W=%lg?Lr{m}%+)wS4r=+;bNgdw_Be$b=XuC*Jg&3%`PfSisq-cIB2~TaA;`zdq4hj`I?UU%(sWVBulDN!jD>QLBb?D9dvQsF)c})zX8}w17TzWcYC&XpSQB<~yYbnu2@s!9B2+dFy@Y*W7qXL>FD_Mpr%`hBKOkBiX-rg(EPVM#RF3DsNOn^D1;Lgw#<Dt&ou`|BdqjzphsF6NW%8Mpiu*y-c8daaGa8V<Tm%J^Q&duR`P`gQ1*sXwNUu$1Jog~pV{`Pj-($;09cH;R7ts>9voV3`is9`B?Ew;OH-jppaKesxoCek)cx4<iV0k;!f_ZDAt)yA}Hll0QnE${7aKRb)Zp-SKa8ZWZ57wJtE#(QeD4o<@)ixZtF8wIo)Lmv5ZDZ7;|=az@*yN9JZCPJQ+5{r~K`>iLH2;8mL7VDKDU>?+2uh#c=*LEk?a(A|>$78EAZ~yPTr4DENZoS)KZYyoLk|=2$N=x36q#HUP<2&^~M_+pubE-=M#bn}f6-G+cW|1QYO6P8rKe_j2w~xK9(2era8Jlxn*`DQcwR6jwi=X2$K7BXjyyl!ga0Z7oYrSEz^Z&#y?`-*{9oONfG=Q91K&0ozwYSJ^rEja#6qP=<VFb~Np82X=F?{6tceqyX0&W?*!5{B(Icsh*DO|M3F15gl5(6|7g$Yi~JZhKg{jcM#+}O!pKUaK*5*TC3@y+(JG)ekSy=<|Vhlg97tt8lnLsI8^#+H-st&{>r5zZ!~FoAJIG$#<qvvxUWC;8l2jwE}2dFj9PK7V&+T(hos+IlH*8Q-5Z3tC8K65`n@5sR`|EY{!0ELK<lW(z81ZmWZyeIyl<zUv8|To}r!`%^ugQd$^V<bOtcPN_BFYegcO`MgxV!QLq;jC#I9cg6rARl=CN=+gGi{5qD+y<M7~@4*Vg!DBLcN7F!b+$ERsNu|DfNuSclOP%dFf>%@uu^q3@hKU>p=-|Md2+)BsNp)lc%sD`Y89);i$dtqeD@5{mq$%sTm>$zNdP(av*WGc)7>P<P1j^LvjYe6AXS7{tT#{zUm}y?TV4Ym(pasjcA@dlSr?$(b;mLs1HYju!E|vozOQAMr44U}a`<s|$x}+-vOYy2ZCArbFkEvqr?Ru%)<zB(m8#Vn*N<G@$m%dU*+qkm1t{wCrBTr0H+QrUoo2JfJ7j}c*>OM7>$z;J|uCx{AzF~4vC=cdyF&opePn)#zal^rljaCc{Eo={kDbKR`!7jQ-qZHCe_0#OM-i!0Rn#=y;_67-)O}l6#uC6?{6o;(t<G07pwJE+xiaEB4#Tv~}o=P5%tEOvzE2UM(<XH+T^BPJ4sf0Y6)SP6a^f3_B_Qs~^l0upvaNIl8A~^^ubwm#p3}68un2iAXXK%5JV5Ej&Uc#xxN?45aJT3%+CJl@jVuKx|Z17Vu(HDYxo3<-(Q6mL{3S!8S2jI@&L`L}0z??=1SqRiYjrPk#BL|ad#^_NBrIb|T=%{fdV+xBabd6jt60GB8+5j;oaGSu=2-2|w1b52xO-GT78{_CCN3QbtXi_JnXP78{9?xhrNjw;Av^VIgk^3YGg+@fBlxd`?S6`gLdkkSV^F%UNL}r>yV>3E;yq{GF5<)1ISeG?(9n!YC;8kaXAoo|(`V-fm8?4;b{6=p^@W>iwBX73+sr-nZx;9T0_UY{M2#5XUqF?{3<D!sQ>V&f+K^B)Nl$nUaT-LhobBsos%S0S;*$wi6@!TaN2!On<0hDgvoRCb(NVXlMe4<xtCILn#M7^8x7k7V$uwsE}Hi<|^gF@tb{C70-LA_1wsK#FFp~;%hXl%VZg5q_<3O2wP;RYIFU?GGPv}=WtoRrQ=;Kaj7IWM7y7pZM`F(i&v=ptY9bhP_zqBaDgg&|RtrcX6W`tegHKMoQ@2_nbO(veyWxjQyp^R{g!IQpTBJhuupj1_+N%5GMuQbBF2sJuEmKX2xX<usLsSuD4-tQ@nrxL+N`UvMvKKtW*`O;@*FeW@CiJnnzpzB)<e+O^c2<~mir*v0aOMAAvV-#jA-4KU|ioLX?bpUD*mS7!#Jf+I2w9LQ{?xpFI)|1u;)2kAH46WC2j(VFa@4|&F^%s=7|E%+mTL~6O!iPmj(+E}MtJA2Zc)Ho2*X9KaWx4NBl^3}<AxTUtem09-HKQ>v{kIM06-d3zpX3lbG*weYLMsJP&LZL*+JT!>FQX5V;D&?N~mismn$^3S>+UogcADGZ_stL-&6^;+Zg-&62KmKXvR5;E+0kWy6bT|4fqX8g*0Fyuf7#fgBMDmbKB9i6d2Q&i<(T5PEqzEOFiD-_(Fw!8Si~<8AFat2a004R%Z%=9bxIUU>pmgbV9Mj@pc-S&gi;TA-IS;wAKJ;9evsXytL*wK>e*rOdU!GKa)4Qdt2SxOyV5Ox+dz>W=L51Wa#^E2sgY#K<FAx)NP<?kHAZx^<MFKmoecvFG(x<gR4KM99m}fw@G(vmgn48`5-{>U8?nnxfS1V3Z3ngc;BijiDjti~1s3DmyoLhX$RzRmLKO7;_A#veIHnamAsM{SAy@rzsWpn@9`!TN$ULc9-WZq)P{3cWAJEh53zd4Da)ShPcF#MMmH`cX)@;KXFg`Y^mpNu>(@c!<p27^o`k68k<n&e?s7*SS~<L%X3f*V4l@K3(v{e*ViAP9NOM;vbrTK26%V>87qT3ae(7~5xoXvwk=?vq9YPm9aq^HQ?=QLyD3DT4DuEz}eunm`_+4GJKD43{+gITH9_A1hw8=GC3!V8J8c%GZf^^F9S@(?%k||JU&`hJUuB(k}5$@0pA}AV%(hU@SI)WkYowTNU`Ka|b8($PH#<0JFXsW0%FZtbk(l-5igQHAt){(&Z|ix1grYSEG<^0pJg^!4qT!6dR9ue9P_jBlohJUp8v@U;c4Uq8%G(E2bo-6&`$?63V=p=k+o3_k;3G9SKdv^Eg(MB;1M=rjYneMq@OEsAfMVBIa?4hq=W*X)lkDxV$Xg4_G!#b_Qn8B`p9h2$O?c{%6ejE!c9PvN<G$A)3i)@>$hqn#<r~TOv{DBe9B@NmA(=*C)Fadot2P^FbVHwZH+up@m(1m0Y;%VIav?lo!c27egC7dwVSokYRrO#*e$ajuqur+`8|Td-$LY>y7rgKWymCrm0riUSF)M%E$eg5S{snl93l5uq*(yN#O4>5pQ{C3u!9M9!bA;Bisw2T7FP?H-`3P(fIgw=2H}Zs+;W6mt=2k$SDH6I#$1FNw+lWHB^uZV7_YI(>hNWW%!aeq=_;b)?C$g=hFT-v??vw`F}i5JOgcA`eK(UQ4qVECdH|ZC|yJC8#i*CzwtgCm34PD_$lhwf&?aag)o@lBK|9KPl0+rrr+A#?+4B}qD=dj5dvkQ-V((94VW?;L?``3BXr$(#l}NRLx;hmm691Oom}JQ?X<iO?1l~?F2@NegN7{WgbfB}8#&{%p&u?FyXd@7uSAO+fiV~>I8riWNmsXpP#o*+ct24bmcxMaN$R(IR>YbYK(YWPgU)HS97M)Sv$FmQry=~GM&S()24VW&uqzTwS+&A+Z$=Llu|Y^2fjx2|DJBjq-~dzN-&3Frd0B(XkZ<L&3^`1s3-#|Y3roit^69qN!y=>vghLyETx2fh*JYX-iis~%olpP9XdT%UMyCEuuc{9ieV0|XNY_Q0OC{Y0_kv;Zk%*JcE0lB4g4&7^N3r8Z0pJjXWH3hcyZylAf5^MLFmO&hPgO@h)QUxV<&P}9@gYQh*Furs7T%v`ee)od#QEYWdbgbt1sUKbeyfUtHY^MQIY11^{Xy<O11hzu7xnzze_f4?hO;?9xa(Mh6~6Ofu=c$X_SC%aJ26!>Zva(voUXb)?CQhTPlwA9yVDBPSMAxNMtdn|g9;FJLQFbndM#J3_d?_9HOak=W~Nb8v4l>%{7D`VHACKK)Ebd<G{Svtb1bs4HEoaDEiw(unXy*#neRqroZeVcO}Lvl2!mY5S3jlzx;Ew>$roAiFtJ>(<&zwhu#><9DU(3}%Tb*SYosf*>~Oi{*r_Agp&z_FF#~1(((a^5k1tmIKuov+!ec-k^?hdkwhES^^?bWuv5+Y^tXO1%Z)$~psVZt80mu5pnlKmjt~y?aVE1y-VzKdr1#<mz@7i=LT&s)RJ~0k_Mjd}4J{W|3NXrO}F$P%P8+h_6QNu?-I~rYuj_GwiSu-|(n^x_@gX0IahnKzFc694(yrr|tHs`dg0aXVQ1|W_;6Y3oEE(L3ZLc^9(^b=fqrHd~}-f*8CN0yeh{9n6H)k}C6edZrlAlI!IEq8_-xTJ|PFu~t#kA1G&&x@x9>YBaTq91(DSio*f-sYm8ks%m`gwJRb{JYzp7)ECs%``gaE!NlOCi=&)<|O_8`UDo*j2b{Sh$+VBdb}3XaOzr*R3+6KY<IL089k4jLu|(&atF)()|VMgW|9?iCm~0-jf-?BdfR-v00q4!q8q?cg%*#5S&SR5horC08?3kR7`vd~`+MvM`g<5R1wSO9@x_X`%ksw!ma45w6~=08uGQu8fB%EEts%@<>sT1(x_y>B0KdP(I4})O(D0Q<AV6FjSLIexeLn0h?dv9|&tV>pxtNzNS;C84N4*DXaZepp`5k~!v@+-bW<@_GAp#ZQ%m-l?_FC5c!!?Q80y~M!L2N9(m)#H5aZki*<vw2BMU5{SmxO=0cvGVwjMy*k{oQud{tkTU@$!l5TW$5+CUZKg+l9>F#k0dIffrnXK?yHN>Tlo@P@JhX0VLCd5^6ehJ5_XxzZ0c>pnrwjQQ?~1S2c3R6+(U|Fht|yO+jG2>5(`B`+wqC;zDMW=1H6~gKs>I$dzT>`Y)qagYBLyNxwYCNofdsD7T+;v#D4qu~;@)EGEfgNK|D;jmMpr2bB{iMgM&*K(&7=BQQU6ry7zHq4same#NfTY+nF@HIOgxz*Z^gEgBBylo{?=>E^{dJkjxq6i(8h<NsAOPJz!a1Q!$0RBAcF3xrXdb374rA5htxIC7>qX`OonhiFT5o5>jcZ<BypbCQ2)^?ng6Kldr(hgOb!s&fZ2I7GQ!jcI-`8L$(-N%pGQ!&%Dn<yQBH!!nXv+hsn%yG5+enHWW&!=eI-)@>fIuib`h&=MI*+zw)iGra4;f-wguCYQ(Fr$GLs%w7UrU|#O}zbJgHj2-KAR_clphFJ9rFzDLh4o6CCe8y^-^o++35Ar50$f>GU_Kd`!sYk?NY;RnFSp{en^YMUui6GZ*l-vR)K064vy^4aW)6=!7R)1bI!6a%_zSSqdK}^`&JOUD`ART>a^}n)eo=2C-;m%*c&*S<=n-&uos-E85=`w=<etL0GsY?lTAU7C3S&?y_4--FfPmDas#HO=QO#JWX>&w?slm|}VwCZvCZ4P{R*s<;+F4r?*gvLep!_|3rPqtVIhB}5YM8b5>?<wNNzLc}LH=*OZ&`N#f`@75!;cybkZZDc+jCP{pWM<_F2v_y}Bn-2U@zl)cYHMk~pX%BwS31$-h3XV5p#|=rW8w5V4MASl@x%?$6=n_w#!B2nq_+e!TIwx8VC_SV?(7q_EZcyT+llfxl#b58m@}SE4>b0IADN^>mE+|zO4hrkWP<s2lWqrbm~a=*hM;vA9qbV9sYZ;D*yl{KDz(3S2pkU0HuWctH+@yK;-Zne<sV=cI+Cc&@FFtKtS(#ywHs(0RyU|t8~Ynq?LS>&(5g=XaMl3aLa>||4Hc&;obYVi6xU%+2<7NaxYNsaa^vBU-blu2HJua3Ey0yX!|^_7JBPGH*=oHY*K6Lmf0|)k&WIwhTpf*39?+;O)y2TZ#YY(Q9}2ueHlqXTL`Lw+DN}t(fs<?shi6v>iZS{I`?IZBkC%=jdc2MK3!(!wG>ba&ig~yk1)nrrdwS7B>;!ilAY<olT3<O>j)VIZ)T)mQcmUcUr_XJb2oo-FDRSyf-n7?y^H;2^-#d_X)F9ivWp6WlL~1%D&+XONm<)B)DLehlfULm{{8C!YXGz!{voqEx*4eNpFUd)1vi92{FG+#1;{qO6LAE1mb_OPL3$`qj2=8GfU6E`7t)Ber*0qV9*v)VyaIFfs8l(<OS2U3AOBuy=HhKbQvglrrrAJ5ACd}MuB61KO;6^sh-H$O!qCW&dL~S!yj*Xj>9Gh9dn8p#HAFvw;xEw^Wf%ou}aNGa6le2~TNH=JWTiHOllg-y<H?3`>km~v@f|v?b0-=Ie_`}pujrgRUo=@bU0Tn;KQJ2;!4W+|xB__@gS&^*&gUAP*gV`3U%yacXP{E`b=AXn>53TV4#IHmS6*0H)XzOe7W8Xx^6q-Ak&iSS!yQi|bO{)7*y~IX5tCP;M%Fp15onBIjT)>X!VnAsi5h&fd94+leZ)1*547~xROLM%zTP=I#tL8+2x?}TraKq@mbnWe(n66_|N4c8jN4=$^UQ(1%`zK1B-d;OX4hipl1yATzxKY|wb9?_2|4@d5t?NNqobSx?_cmo6^&C0ohou#!O&X28cBmh0shxhQ<Y+<aRbys*kYBz_m1p)P`OBDZciu6VDF|XM1Aoh4GUx4QrmjP@`6ndRn=EZ@e!!)}0v)1$eBR7);-!b|rP{)>lX@lEfVZ|C#6XCScS+UfP)hQnN!#c@C@09Jd)dT8#m(H7MC7<i3sRoNM+wM}(1}Wc{J69~PJM6>@5LWOZ8}-u?j$0y)I1&A-1`U*JB31qHNrZkG2Nz=Gu$gVHOnh`q>4kwsLLihM5p=fgaa0If_Tuugkr`Q%UPn!wW<%+GwWCy6;KlLhK^?SZCW4aj<Vu9e%*cCB{#o(MD`SWF1g}qi&#1y$;Adsz%Cc0D*=2t7wH-|_n}96?}}-$?@=4o9wSBNhj|phM$N;7@Bga@KCCnJ7JHW;z#5$QOEAg++PwqXCpwuOI)PUdL~<tOJT<Le*GbbaL6zMK*J<~kiZ+0G+Epl%u*fa^c0zNgy3TZY3NBVjHa@RAj!g}V6x(N}>(<=k1!k0(R?MHeSDTnYb2N{UqV7sr02h)d`p1Cl1h{qeBQpCO%o@pU=xFwSH{-VH;h=zZa-!pKGP_bB-*&tl^3DAmpJe*uojo+M6DsM&!g&hrM_26tJf@Q7TxftQ3UC!oDdboMi+Aj=2OmCzZ6W<+PvMM5;Ck#-E3zh<D>4{nU<O-TAJ?(nq#w2Kq?}$F9DG*U#m4j<?CXg|Ojm$$BAC0^LbVJgQ^JKTgFn{8%S`I+q6*IbOgz-lKdiqGf3@34-&+e^>&0tFqc4Zr{!}y0B>MHME~Wf}{OQnjwj*6BXHt+fm^JF4vAy<3y1J|YTB~oJSP5uzJFt==8yfD)=};H`L=BmcP)Oe406@v26uA}>y3JQWr~r<siUU1`UmCS0)e~7qK`4+nzRKxEJJI8}1_zjbsSqGfrrI?1WVuqp#2b6VF@4*F0Zk-Xb}kSH2gn<^!|Z7wJe-&*MJPcSNmznmq9uBFu}DNoCLJG1s{<D!+Dz$7K;A=X1zH^BuC;bB{Z=>C?Je>;+=(j2=}Ucl;+F~kWe@?<gube(43FRH=4`o94HlJ25UEgg9QCk5i3ZSyHk%$~`O0lvtyHw<^Q<i<E9WcV%0<N922klvb}w?UM&_ec^`F4qVQlt{INpRq^UF-kcxAEEh!A`0LC?dQR>x%kW4Hbc5kPTZc<HY9PFD0&Gapu7n^Gs4WRgi!-<uxMn<Pl_-0w_D^5^D>v|{0C5gwwAp2Qw<t^6UU$~a=zKJuUPPR2_=*-mJ9Fu}UdekfnhAWz0tOM?3)J@(7jDzA|pNSCmUOge2>@4k%iz}UqYviNUMXc@w`_;w{v7tX>a_(X(ZeDoF`n9tQku|G+eShV|@oW@niZ&9juO{4x>V6(`!?Kqt6E&i1lCZgLcF>lCRIK$i1XrrZ7{c>0#0M86ExKPNFR?G$5=!@*nx)7y*{r07)LM#R8N+CNnl0fq+(s+PafNb74DF@&-!Fk+oQL_9p%oWOTsqTN6%q{Il+T34XsxV%6R-%-{((O;6r2?|d?z0(8)j*dCKWK~=IetgrYgoy0z>0mZFM|Dix1CWIj6VFPpc5WFD?%(nk}SD|&9W@~8m71BvN=3ywL?EMUBY+w9XDVHO8$~~H#0t5uAEfM)y(OOyWCLsUUHBp>_+O2dgVtNs_xMM(;Ns1w?w7(nHu%gc16v?&cLFNS#768rxO$}X_{8beMik-2U75}EX1~Fo&~)l9?n7hQS$ocK_4_b=n}-&VmWD_h&<wYkx4&c7I3YkgHm^7!n9Qmf~{TdGf{g_uuDh*o=}VVq|95}ndZ~Siq@~5-SnP7h-^T$k5>MPf&4*-43*#fbdO=doPn?C&3f8AiMtCE5T4uqoCE#Ec^!!c_g#><eXW9ehbjP?(cCFZPN#8X(=!<Zw(TMzM_P%0_X*+7-0%B&Z<O?dSw3f<vD)A0XutLoRc9-KG9X3p4I>q^lpEuQH#mMMy{^-Rn?i7wlO^^8&6g4RL{w;fF)?oynRevn=jl^9(-P$~<B17e=`pThH{*3LOMw@5fv)Cm!yJ)L?VGbE?9K3cRU33O<2fEn@*0g-<SCZS<Iwt9LojZzvV;_bZ^N#=5htL(W+2UE9f`-HhDUMkw#oG68gFn=hE!d=N)fI)Enl22E}Vc8l>-lo^y`iwP_s7RA$O3`1cf@3&zlRN*m%7lPj4w$t%EppNl#rs8Z!63O_qOPx;2b=ca)ltZy;mPQy*f2vp^F@QgP9wU9fs?h?k7w2bqgF>VCI-3<|Sr9s~TlCP3*Sy|klTR(j(NCzz$k@}yG$#AaDM_RMp;dW*MpGqcyeRNy(|&xm%|LX9qCu2z%xJ77;*7?iW4N^5eBkTgTs{Xe;sCk#|g<qcfTYZ51k@&Yv3X%g<bmBmcOUlktRb&9w-%AuV;PB3|>D8e;c;J571EaA`7)QVi~%;jvejaUX0fCrj-#&;`KFvogaN$d5_Hri>9(7q9}%wbkj5ZJ0U*IV9d@iI-<e**lYC1!OktDqd~o!|D=FzM85-d6<liFMEq>N7SB^$+u;d4t79k|mV706q^#&|<`1t5}4`m-krnS!X<~unBNUSBucBwzfeMsj3Js`{q21#F;G;>-mfFth)k2^8ljvT78^O>`{`~JtK0{szsCKNVo#EBjVbA6Wfj-Bcj9KY>8RBvWDQPA`pVcJyuM^-AkCn&M5z>E>6cOUh-T`Q}{*wcPX?+u>oFBkW5{xy}q}!<tug|x(S|4x~2Ib!}SxuhTC^-TFlU#mtOr5cBF+6|1cVWl-S4&J^XUg{rJ-vTxZj65)tE-uCkZBE9jT}Yp>E$nc8>6_lu&H|A?6NC!+EE#AG=rv3{yOLDoi$&X!#Fu$O0nHYplhL#ep$inFTMf@>Ios}BrzdWl`axk`Bn{IKVg@_EC9IpgOwDX76+>3w$gl-HAD6&sOS4*wdzH$Ww>3<ng+yqM}|5{zus1<RO!391ehDkF;akTUl_lXz3^VyUqtz&k^^pUe=#XpR9*pW<Uct4CeKFi0Wo)kQVsi0`sS0bUPyCaL5M86B<=m0pfvuo4W`?J%e!K*_2u%Ly^p6-#Ny)Ht<pLSpsJPLP>tJHeE7g5;>YGwcHtS6%6$jh~+2k8y{{k4b$ECyc)ntTF}JkWm2jLTBDI;ZL3PKE&TkX`kq%yIvien?V!@Z4>&?5J(vDU$5QFaX~@|TB)Ig*x+guJRhkykIwlysaTC3_OdwU=z4)OxCJH2^kHSZv@If&DxJh<aEWz!PXncQ;t~|SfC!%QH`$;8TbNV~aE~SD3_R0xj0E--OdEoe!`Z)%bMgC9(&OrA5RZMofM#ot07F8SXQ^6G&u&)5ra?O>$Dj9scL;|30W^*l8+Q<(H%ryz&=MWj2_PwHzP4#B{vR1h<Ur$L_ai;n^2xE>HHkC@F8Qok{5|}?St{X0T3KwbLBLcW%!n>Lq-VT`jin_hOTU5+`?;?=Sz#IHl_O1zp?SoakbDx4s+S!zvc!76MX7)t?hD-l+%uYL=_k+k&5Cj|X3G$#d)_PKg<UjdkeOd+_2bhO_tfEg*fUJN@#J~`iSso#G>;||(0QeSJY~T<vyOYv=m2oFm;O3IgSKq=U(jhg_1mkli^`skR%PIxkOKRalp`3$ZiD;`6-^lyTgp7g%zVUQPhJOnL~}`V9N<X8jbS<Gn316w=L3+wV3u>_OpMJd8fYMZ!x}E<@m63Cu#ilkV|6!}NYy(5SahjD)2P>L^yGsFzzq8V3N>e^JEw+!-vze)$GfJ>E~!v40LWI7yZDlKa4;52q+QADC%Lc@ALxn~et<d8w;kCP;WaOipP3bxt${kDA2Gm-a5mPa0>n0TR@7C2Lw=@1&Lj9#zYmT2^poJljvsqCNf}HEg+NDMw(&_LP%3=!F;n|HX7(P10q2VfMpDoVxR};zg;f*$KS!k|o?Z6sU|}~*2bRYmZkx-G%+e{DX(CJP;m-;^9(geXE7YWs_UOB3og#0~sG9*z%S*#7bR$2Ef_7>j*<U|Up*{#qNh9A;F$`1G%APpbSle*t<)CA#&v3a8PNuUaH3?i$E2dh&Yv;sD%i!!Bwp$4P1EaFhm8Z8ObSWfc5w6oIPtu8crD>(;FJfr{aiw_S5*_SVt5(*6D<~a3V9iVa%Weow1Q<)Ibj^*AveCtMZiDm64j5w+AuYp6PCW9w$qT&gMyO?wNSc;c$0z!1xp?~lB|MrXMU;S376+5yGJW!JPZAzwwEyVmiM&qKu)K?}q(~jJ;yAzLY)?BfyGA}{DmY}_A%{?}OHXdOL(EB&-=y8lU;~6%e2j<6OYyhh(MeaObY!x1SE`|s{nVpS@$$KRoN;w$i#~&_`e~tSeOqY=XL3443Uoqg*CEE$yGymrd<O05X}S<jwqdTrnJ0uFfUjaY`)JT|z3q;FE6A$;v3Jyu<qnH#Ds!Rtb_O_S4CAQtbQ&8J53tx`1-a%f0z56U`sb3}EZm~yC(e-+c-PcqTQrD~l57Kr$JUunM!Ibx=2KeM6CD}KW|Z}F-JP0RKD)*)d{R8&Y2Z3)7(E5{7y`2@+l#yiffcU+w>tKJKpH=_4kKtnG^Hhag_NO_MCA~B>WGlM{qZg`1DY`HH{XQa8wcEh69~%%YDCUv^LSNMb3PddZ`6CjEQ9Z!`?fLnuz31zPwK)2KeN^Ba!M0oPcz+RfmstIR&`NiBG=u_#F`~^G(SpyWJAyxMOEXUlLm&`;fhWP!x;G+8)RzPON-Vo?I&+^m?{!ISJ`wgftcgADVR~pv1SKQe#2bKtj|=?#@Cbgw#}iy61lF>et2kJ=uF6r{rLynK`d_+BVy}H;JX432#Ld1T95)vo-$u>h&lD23JvDU9Ygw{<3VFBd#r0icj#y-$K9EbgG?vi6dUeVqv&|f&2w(2fGP;PY<+=WGvqYNVnu7mInI#ZtiN;GT>hNF$IK(f#*bq4u-QYXyz~c(n%p0<Ny~1XWTY^#D&-N6HCOJ1C;G!$$(o<5>1z94;H_#3P7tT5)?MX$Cg*RaxBe0v<lWY6zf}*8-fLHsJjflc=D#1LyfE{QSXvNa*m`jnYeCmwC=@x$<l0Dgz*nP2yc^d8FOEK*M%F`lP)hQ>DXhJ?fKhb%hqXSg93%icg501faFOi<JzZ`=IOZClAU8Lk>lcLXznCX6et4C0@CIJSdsn{FvF?|a$vxmCq3To?fVz@^@JF{KvpEWfoqS6;mW_$<%{S(0P)aAHWR42Zot;+(%)blKbc<o3DUW@oXAXQ5)aLCoGZgj(2Y!!c=nm|nsg$Zb?IfQ1{2~MbJL9t>FEC|^|NPyuA+8gzjne~A2KG9bT0}#|9#N{>1bQvNmle)V>)UQZT%mTmF_EW&v3J(%Wsh!c{M<6m>Rv~S9H)90AA@0OAn?i8&_GNWJC6V|6qQ#?7UletD7m9$CH=v)jyEWO`iFx$r^+v#nY!9=i|Jw!|DFWeOA>)VFi0Vg6ib!?@?JS0%OXS-g||~%)bcy0+EjhW@*wz#(H8yOi*hC1^*vgJOj`HT;XMcXjBAH!dRV(4CtQ0uAsdu#I|BrWjxNl4-U>X5yF(f(SuF7G=k8@)Mc|M}@Q&4xkK!ZKT9xbB75*{Ny44_(8h1NKA2fOLL&Sni9@q#>2hvgE)ZhwFm`+4cpCfmmjo>^xMr#DAYq2Il=z540mk?s;Y6f!%5Zhl6U|NNj3pM1mSSN69T0%j(1o=`pqP}T)0K-;5CWAFc%V7EG-GbF2D-qRtvrJy92VJ{OdHOVV*jK5jht<X?LSW{6x}WcEoQrt{&GRLXl;M^!c;9I)Mu6kFuq!A&6vcTg?$LxutWFcNe7u@&h8w1-ft6=ISTbxK3N%1jV4~WF`vo5FBhLZRK+rj|tDXqEW8*nw|3*lsDl5rtxg=zP$e<A%*s?(ow-*TiW{^<vnq(90@#E%DKJ6E4?dB<$ke~*vI6QMT0G*ICLAb{}x8a;p7W?ulr!<|G>?&Pv^6);|{q*H0ErV2H@=O-;hI(kP3Ee?5BtPRZ49wVt2e4GwznPgoV8C#&G33brFgOtK-LBy^NUG<iB`dsCg~qt(_UWb+4VYKbFMS$Mnt0tlGuRjRivu9Rhe-}NwM(WUo<znAxS8BPW^BS;|Cur}nKoGd!3#d1`0PlUVGB6}cL({M%$oE-!eb}Q9~71`it?fb4)*r}Z^5MwaS^GG4f8x2W{k*_(Jk5Vt1-1@lY*WH-#f78%CA4<W7}=Q0;MsfttoE{xK1s(H#SCp8$CYS;tl1fp?H-_NC)*`DiO4=um$Qgr0qGY+SrMW_dUEW7{aF&H_u`(>FEO~V%8HnVUx5Ql(A{fC?$v^<!NO)lIig6nEm)V>L(=pzi1N9(0vTfhKm6%&XiMQK^l$&nEas?i&vr3HV-Uu@|)RNm$?W>uz3q<XDi}{{rHgjeKY;c*#KCiV*{H28WMw+H}Be9&Nr=3JI!%?i^sI|)d@2ET(8tF%eiWWrC~^^)XKq$uuphA3!VWQR5T6<y!Y2D#l?`z37ajny<WPPHKtn0dQr}Ff6S2%$)Iz4>?L<aWTZf`i0KZ^mbOI0J*IRDY(TSQzNS@LDV>062$kE3cCMIaWNe9^+IqB~8g8l27#m4JRYwNu_}<0dVHfc>r&A6Wg(rr{fKyzZQTX7z#hWvx8q^G%X5^dO-nyq!1<`XdidI=NuB4<=J#`Wuv=?fY4e9&z+h+TBIHfqydTs<L@GT}7iCY(MB~;FIzivcG*4cs&Fy4Vrx+_-s*b1%VNSL&**3_2CVVhlUphxu+7P>1ItXz|O@`Z?!xweGE5J?5nz2UTj4<AQg<G>G~tMIqZwVQ5ut5#JLr{y@rrFy5R2?u*uSvaM8v_9FE59>9aK<(;{=R*iPH-|*;8uMNPyBZ*iO-Qs$d~UA~+^6~rpW|%K;+$qfCU#|h?AttDGq&V+V*3z+pf10MhFfdVVqc4O>&l)~>O_TDfG940HUuG`-hg_jTM<<lqd{$kDS2`bc;oVi*VJgG7bn!)%JWXQWVoCq1)6-*%wHbMtj;rMMr9^BB2CTM;_DKghJ}Y(X1y-hc$5Sk)FbawemAsoUOY{T#YKfk4YS>~^*jV{09K;qE8Xb6+-UsT18}5?I4TybJ+<LxrZ;~_a63~iX*70h&abw+nlW!^XCTd({5AonHl@3^Fv}mXONn~_=^Cukvog<1x#kg#41o}dwZ#F4+7yY`>yiv`m1?HvjB8*N=ht-tvYtUCwkmXQn7|lU%PTR|4pGpkGynbdyM=rB7Fby=DCkQxI0WD_-r<wL#gtAL7BN`41$`3|+$+wDor=A$cOG2|kIk@2u+(zdKc~i7!X~<`-9SoF))h3zXf3-hg-i{0mu2Nrzl(2+4_mbx=dhHow9kkj0q9T-%X!R6RzyaC18sy}Qn^K?l%<JxRNpS3zz=%`E%Gav__U8v2EVwzqEt>AAJWDUsBlgK#7r=G>mJHpHt8wU45WoO5MSW}`s5X=QwPNSi0dL(oln9%t(3mE4DoU@u!TrKmySGA8tH)TV#_~k-yPJ)2%-m4wLa1kZ0B>7FpRt17wdtL_qh)ERmll_@n(5yIl0r&PE*FJX;iv|7`vOUu_d^<sIO?EprDUYb^seWv0}+SfuGiNE0F8ruk?Dui$6-P^(0p{xF1n`+o9vDtguA0M4kwUkw2=q+nWen8#M06I_uT9lkb&lBW27u=%C&%1?|<4Dg~YH$6Pc4XY*l}HFr#WZWXDjgJP@N#bkRPvi2gUeHdv5DWE8V5`o4>IWKo?YDbPw0M_&?@74j_)!llACp+~dq6CqJJ>^7>z0Nt=w72r|qTy`4GIbG`&V%0XIQDm$SF**F;Gy0yhbX5dJbK($!$?P8H1TSXC4L~>%i5ersOGz(Y_iibR(f(BtGgj;%#QK%=xrxFgdq8Fa~j?*t^>GSAM?gf+G;nKvJ7ClF9@cyv4~Q)fp$bddUE<5F#+GnqqQ{ESl`~g$=$p>(vEzS2$qG%<1vki|G#Sg&i(|j61%e3q1C1PMR6@bFe_~hiXqb5YDfsdfQcbYsr|1{xEtIaUb|R_rt@@WPXBtWAm4VJ3qL3LS$k9}r!vvDay%dVHQE3T^laJ&D0dL(t)5NVO6mG=5%ux_FwOaF)%iZiO%I}uI_If#bY{Cg*va6wR~}oiv4i{^+Blr+0jZ9RlwyYd>o->4XuqHB%ExduG1H==^h$(siW+*lH3~IwAh|e<fm74rHTq@_nKNDOaHP;-cLD`ka`Gb#OwT0aN^#$9Bod*`CV&U=p+%?0g9CcbR^I7hkg3KPqW{KG@G#7f&E^1|OTH5twGI9zZ-QLc(zx6MR=6Os*Q{*yeRcE-yAN8YfJjcnKJGlWnZ|m1K}?eTs*|Q*;`Mr&`4skLsnv`Bkwl{m&KHenEYLFn=oVo`vAoMnl1BUP+Cb(ljF}de4oI+iN=Wg14S*$n#((?ZSDA&)%TnmW%NCRQ4;3slyTr$bwsdDGb5`JVhwm{Yxfrq<lb0pk^A=|qH1RnD=RdziK98BS%*44=Rf_K2StvD9K+~Fuv+H{rW(<nC^wyk<#o*B3FXe2M#^s-UA`x}_V9yqz_<GMq23v?GbGR1Wg*;=tEd}T9w~CfsXIW#XqJFdrNtDgIBUShsc4Zt9lwq~(A>R)UZsl0OPl_H4GUV~`AmlM-N9shNB5HRGMb1)#b>gQZnUy%-#sHY#(dPFaAx9jvM$xRu_i2$G6AG#e)j?=f^?mvBNGnI<;0v8E|3$kMEt`O~Qv~M?AR@EUl|bMNDz6<-fmEuZXbndMB)H~z>MRp6rZCi^n?V$qYn1mExzB0AbWhU5A;(4G2kG%=u2~UGrvI8QYAJtxyJ_Hy+ICTsaEL0)kCWlC7>7FkBt+H8p&9LC_d30jB}unuD0p%Yi_=$dIxVoP2yswFmnBkManWTx&2bl9;7}0-?bAt@HAEin)ot8Ehr4yA^+fvc*2tVZQGSJ@k6=s(P*CITWY@ksCKIJu?WdBkIY^{L{R4@QP|T9{%-hQU$GVJg26iZtfV%q(HbAms@9EAWSEH{UXuRw(X$@m{c`kys!6I3nQ~)T6{F1QYfsSrx4FZ4ie%4M>$*1TQihnadMPBbi5wZeFHI?UP{<I1$Su@r%)ewIDwG*HUpa_azNqET3p1(SFUig=Rs~OGbc8N~`0$0@2GmOFil|)47KkWJU8GXUQiW!wj?X>Q+Xj!+x^+ZgHoYKJPSWD?k^7Ww;r2#T<EKA(`*fm1Y{$@{N2g-TK(FlY*EFWjshb?ltZ_0<pLB1roj^D!zY&ec8^S;G9c*oFD&>Zm`XF0$c{ySELI#0b2p#k=v6doyiYSdc2DiY^o9@QyaoGaA)G>UkYN_Qu<j-~kE@F^H)%{eHt4nm`Xm%<LuWaidd61T^S3sl(?O&*6tL7Mx>uCp<Tf+3ZwPwDuotje(J@~Vevn?}VRD5j_#!#}@;soA@~ss#pD{Xl1ri_8zzuT)NO3vyMej0x4rF<1?;TaAkdqB1JWZ*tcFqGNxoz}x0zn|~Nom_?H2x?f7&I8)TR`0tYFVW@w8bh~h{G7o6f1DjCiEAN+3f0BWCbz<%Yf<}03kQ;{P7y`4rO1XN3whXa*qwQXsR1Mt`0XxC-_K+fi$HrHxAHr*{F`aaR)3)QWx~;Cs$Hz`prfn4I@a+CaFP|co6h~pAsx7lLp{;hZHA4NU#*c}0?ywfaEqbX9mx!&}&Dd!>dl}2D*UfDvKhbmYq7Fde_*QiigmR#^+KXvv?=N;PETihh^(<!$>|x7$?qqm6^+GkW2j)s<Z!%EKGGG+U=3rf5t-{u{^U>8&WXe2QQG5vAO28cQPl=i1762G5>J0Dv@zX0_O3L@RSAllZgMu>dZ~N|`2?v2<{{`3-a2eV{aCkyx1Hl$O#k_sLbzMM5H0D_U1K6DHBTCeTJ#z}NinL?marlZ?*t7~3a=I%vSQ$t`udqP&bhW}ED-q@)sKM`#Lm>tAa4^CC$eLn8d}KSioa?2~TU4@N<6F;+vu9>QnUrmrp?OVJD?7-JT*Ea#6&%L$KTSSo?i-IgDwPb0Fg9trr<9C0;dw^N#!zSJ&!Z5;;lMx_`{X|78V9kHPn;(X9yXI@)<DE06X0JDqa(91CFLJ|k;lMKs&)kG9{CGHm>tefg0Bp15E@+JH)B$5U`%dN!`}n$i+s~%#TVF)z0Fl9$FX~Gk(G-(4$B1=Mnny=jcn0trmI<8_!4-`Fgh0*RE7%bW?ON%1kwssJ#XMDk&?Yh{HZEexQZ6vZ45?2iT=zMY9Vux_n<Z)P~qV&&@dCsw{%vo*TZ0dt{|1Cx-}Q`&cyt-W4M|)*BsywM@;3)<m|Yc#yVkKE>dxgex1EMfTqB2A2D>Pv&uMFpmLqJLsGAq#B7bj{Qzvxw2B^I&uvB^7qRhF9E;F~;Q5+YFpY<tA*CfTu@86mllBgNk+ubwSfFilAgBEYL2L{wkF0(Jy3>N?Rsz66D0AGqAvJ_gVJ+&!W17Ehnx<sN<r>~DgNh`Jxg5J~&Q9Qsk(xSPhq{GOs*kPv<`=4=v%%uQ(c(sUgr4RLS{+CZYbxcQTa!~(NFIq{P1ul1=<1A8ANyuZA<Wp*&J52M!<sA9GEzIqUb$5Q_J2du2&*M|Cz~tziQRmE@^^v3H;g1CZJ{*sco=k_Qp837_7-B^JIG*!$v3p_->IiOyC53@s^4&Z(>t#J0AN~7=}LH+po0pj%uzYCWbRT^L82aX%<dPO;~_egfUM$7ENO*UoZ~X9d}#yZDE5vi`D<1qLttFzfwY^_*}${gkbaT+Wl`K<xWS!l8mEz}Jaa13bhm?QE2s7mwFS*a#>rGbW?xiZ5O^4C1%?*AV~nKyMSmGIthGK509KA-O!y$}gD{Lb1SM0SC1}fpC^U34$5Ub+0T#07ypQZQ+SdB$(0A)*K!pza`FbkhSy>|7;e0fv{$d=iHp2k^M~gX@hDTPbAKyDww(#3ZH49%QA~>+-Gfu}V4r>GmfOYHvReLs^c{b#yC*Vbv)%kzXw(<9gk%9y-v(5VtRMnQ@KE)+tZPP{PbN}&Zd_u$l=kLt^XfiJD^mUGLN$Tpp{5;(T7L%<(Gq0ZCB1yIS);O|<;d6w9*^%kywzh?5Huu^MkJ)Vr(_o3Cpqw5R?s-*zB-c}U=+(K*uKPteW)IIxb1;j)o3>?guZ6mn`4cc8x4kJ`V0AQ_wtK8*+ElD=Vh~8k%aO#1z={9PnIcnC48?-zKdnu;j>hvg8M_87?;D}jg@UWr779MO^$KvYEp94~7XxWby-vP|l6X1COaT;dfxq*GFHnp${>O&tAc&MLyTzctYfQ9_Xr0-9eH%8R3owfAAueXj`0#j46qxH0oNcP4&$`G-hEnN-6@)*#$>kJGPML&HNq?;lrye|L23nhB08kG2zy@?mAC*gmCrADCSly$_#T^PxU<;_cgO!$(RH{371pRS_pcM15d_KekH7IA-540Mtcz6uoWeaxyjJMelweY5Iw^^e0CyES^OB1{j_47PuWJWIE)1NC9j|48KiM^zH3s-5#?)=r`K4+w|e|=V>+0wdwk&L=X^wYp4-I{(wo5Hvd$=8zhJcRnqu|w;9)!}YqQ_Cqr=>Yrbfr{G}YodD>H7~#_LMBz}k;*<{a2+Ttw~9oNMg>QUo^Kx~3mpqMw59A8Q8UGB)?o~=)-sH8jjD=ndVDL2A*ARAFmK7Cu}G4G>emg)^tTTAWy8SKw5Kg>VEsJ+0)OP}vyrX#Tc_4mfrjSJp<B{&yv!wIOu3P;5C0her5R12P;WSAQ={8e5_8lI5_m<wfl`vAQ~(>ap8~4y_b-Dr^n9{0>U{$KqjVYCS4EalX2W|f!lZ!qY#H^L4e#HW1=_jTGB1G%0leTN9L!(ULjS3T1Kh7)rrzp&^XdBxmsTgUAmUcqg(q);ytlt<I;*HpZdnhqB(%5{dCfX(AP0J!cC`l661>Fe>c%~in~*DgV8DikhfAsVx0)cJYOLnOE4Ewmyg^=rSN(9nQxY%SHt^sVw}DsG=Wbb3OX>wBtu9QCl%gOc&Ix0q_`B_OoVo446gMPXFk0(!5ZXPkIC8LJGh^M}61n9CUqBxs{-Dyf3Kjyv102leYQ#MqqF5Hh1EAk1SP^U;ffSvLPp|+Ved2I{Mu7%0ia*dC3@1u_es53LCkSRFDV3xL?;yVW9trRtE2=Q0!22H{-IsHhaEega*(@&Q-q<r#k~$V*cNHi8rw{^44e?i2T)W?lL?k>*_Hs=76YdO-;)?Yv)VA~@sp8DdNk>GjafQdS6HP1^QtYFyJF$DVx4VS~Og-H>AYqRm7-f_qKs7czMN}iziEeNPZgk0>i)%<$UAA+&RemLeGIOQ2xBpM)Fm#k+7)+nd+#LfKM&gCg)1o`7h@mD>Nv_(=8kgU2dD>dzd=V$_0wiA8f}78(SqNOVDGL+8N~9??`^vmS-UcW+YmsxQgXlpZ0Evj}=K>(wM#6d0x;=n&HWN_8Ie_4uOt7=Xj9<)HW}ubWil3sqZT*8Llh>N~0KjNf)3*hFKHv?5B_Ieat#`0_ZZZ-wN*Bj*z#kde+6*mdvYPdEpg)LOAj<L?^Fnq5*<YR^8j0gGKjW6KqSku+in$nOO%Ho6P+DxbIUa$?=Ou?zXmAvPo2R3?_B_3iZuw^DhLb|!VHOZDK|<kmL2gt|8qcO&6&1@}0Eg8bcxzwQ(jj{B$?{M<(Mf_>hK^sQU*8ezfk{y{kT=Jc5_Y8f8yr!a3ZR0Cchj6E$Wud(rqk3Dh&lECw?Bk>)3I^+Y?ce#y~b<@$;Scz*?gdA#rg3BCqH5NB(g|pLl}_&#BbSAi<JB<$fBmxsu4L-ph2bS&Mksu2`x=HVaqwd@oPfBuqHj*5hQv!I=jvuU8S5b`?Lt{+Ov_fV9^`@LTs}ZKFIqIB7o*mInZb6M0B9Mq<qVydbG>J07`X81w#!+coVjm3UGVUQ1tOLKxbIK`P-?~0R@OjlGjXA!F-^<by+<8qhb$JW!`~NGpu_!&<Y`ELNN`GHg>5~%SGP;4E(+u7*NAP!;d2{(nw5WIHYrWEK$ZUL+k-&PCF7slsHj4Kom${6#f4~DH18VoKW@ag|v2xZxm1yBb1=A3ii1mF=;qeu@~Vm1!JtKC_#@E<UR=uRCo4)9&v_{u}Gk~V0!6f?jn5tLM+}Gr;Wb1!kfd`1RP}pG)keP5TU{+PKkdU0VCxP1@Jw1o4MtA;~oXiLPBN<2o*F0%<29`FXSQ7?vhjW;Z|8lb=O2x(pay~`ao!c2^)Unj?K$fFNO!sqN*#5hf%8>OJcDP!PQb>MoM5^w1$@WE1$=JA2>X^eG(mE6RkB`$wIOQ5Bx$NB=2C!5sj@3s4dpJP_>XN5{mAgfLrALpj2?B5ucMR4wyTEc4y3YYp06LTGPJP8EC2ucGM6oO)RD)Y(zAz5ZMj^A;$^N<2(gNJAVw<o?$%O2r?zWT&!X~x+tv>;VgJ$BL$}4Ei^4WKNZ2#s>&1NRkclMylxJAU!@YQ8pkt%f?m$V><<L1dVaCL0)JE`7Zp%n1=mI?GjNuxtOlq~VR6T@Yq>{onN&rCK!rTvkY;(n<pqd~@J~8WBV#op0#7joXEU?q>jCcF#~sieElfkiKUoUvqn2npJ`m(LqJS^6X~<wqf|I$1tjkK=&y=vmd|NuaM)Fg<rb-j7cqe5I%TOY+;B<2?#ki#0NeSPNKr@erQ5<K)+Q9hyV*Gbnix&__9oPq|J*gxUmXWP=wuh|C=W`chcBte?93H9WrHlNI01$dODg%K6pQxaqxD3U$ycQi_<UB7-Wu)pn#I6pEEqw4{H9DumvyuaQAlLaQ?k8c#(xK!uyQUP&a54v7cEg37g<ZU|3l8PI|1bfKD*a*|4xiNzM2oo%<9|Lff?gX39qnwicN;kpdt{}ontW9?SC#WH<00i<ny2(RAnFxESfjQUIEj{WaGxR2BE35^UAvS+RuI1HL?cC_e6GNFTz_^vAU$;Fz`W>Zd+`N42sE;v5>kcRIq%#$-3@B9c7F6ys_yjU2cIMr`A$ix)K?Ii%J~BFGotNvKIK?wLnINc16{@55xBtnB*4g4%q(3T#QM+3_B+_P`g<!X0#_4lpbwI4mT+X;xtxQlTqjXU(r-|N+B#f@{n_Pok4YIh4Py9IA-R~15(jtZ<m=tb(gF#e$llupEeoa*6O#6E+h{9V0XRQ{XoAbB3_(CkzK8LRhpVDl0Co3BPhnK$MruoWz`?WKAjc2Z4+#NfbDGyHjNoEQV3k`nBlh$Y)McrN*ikACZB0*QhnF7?i;{n0?(>fuA2f2!`6}RG*Y@A*Ck0%_#T+Uvw>!btySL<=@6xe#<4WTdl|+W<0C?V{DKRdgg{@hZ^VuIxfD%7=PXymA45a@7mkwJvUQOu*W;VH;Aspwy83p$EB@+yx{!rZQAZv^+<1T5Fs(NA0EA^(?n$-CL&W&#i{PZtmP`!zocUW@%0Hwols1`!1;`bvI2VHJrPS+whb7nbmj{d!i3TVY>1NPsb@9l?HL^-cILZLZI47lJCaFv`DwqSE@7QWq#1hnoK9`;7-##Y?uKl$;I_k967#yuWtD=(l27{Li-&C))3+dK-3R{$AX<Z`=sIL2SeJCz^Ep{PFN0alaV0uqw>i{`~-H!9<-=f*U?>;`~J2!&Ijds^N?iK=_nBiAKntDVHhp(KiqYs-Xf!2n2PQX~G8lLkO%HHnw#W5Y^6ABp6ELIbw)ThvI<u0_c0`yc0o@Ivb#PYFCZ5gLlve!)MfWv9%xS7(j)pP%?Z^_6Q7gZ4#drnunF{ma%;UqU0<C%A0@XkAuakbheyVeY_t!H_g!9(wMAlQVals~7oquGbS#CXO6Z)PP0y;k;p|xPE=C8a+492wVI%#pVtZ8&eL|63-`>u0G)_5OCYM(PCqA+7;cJ(gL`AGJLdW^ldpPcK^o-1PgqOxO-a6XRBPrz~e5fzakRyfBqr}AyUKSz|9*CPp#q@-USMsOc)ML)J57>h_L1*fi@05D*VZNTHI?|z&LV+Mm7el2^%BNkpSgHm1VYvY)Mo#a%lIe_KKh&vVoRVN6TI3d5tR+Xg!z0JgL0*V)%>78O?6+_6zaM>xQ0%xl+}iWTDe-9SEM>>@{C6SO=88DM}!VHc1P@ERUG0dtFF%bKt;<)FpO1`sr+L>O60gJzl_?;aD-ScQ6uDkd4KwU`W2<#~^G>?+<i$x4i#{2?gKGY;`!A#?Qt=EOC3$4-}zvkGwKAS~qnn=YxkwV^tA;A7Ezf9>D%r3l`>M`o#ND`?cpI4ohk*#j=P_-SWa(F@#Tv$nkuHW_+PE2d8pPYA|s9jTY&B1mKJf1joLyB`{*K?^XP7pczs+zVr^X$DroBv&?%i0>CKo4%o90x|Akz7b*}mzw(-i#0RG3?W^yv(zcI649&0LB7|8fWOd!hhRN()cqfqxM`NXOuF1jgMV0qpJv3oi?ZPV^MIAvGnt{!_%5q3Bv>k$Fc^Abzo}nCos}EJ6tHA~wCWGd8seU$HBXzz)u<ItE&57tnnMHg~G_MS45c8AyqGt^NS^MhL`hoi6@2kkgju>j(39sraYED7blq8Sat~IxuZ!)>A0<Vt}1t%Y9WGILAYtsotr0f3~V+DK*eL5_-Th`{&`A_LmtK2uRNzM{TX8mdh35|^MVf!+Qy2_NbxGCL5S~}p-lToFQEpc?dx=vSc-#EU-)HW|tB{$=TI=&a5;qOKiR<o*_961`YMm-yt`qWYBhovA76bZkJ!5UzzklVvVR<8bheql8=Hyfoatf#+0BPlL%pqW)e)x}WhI?iSgGEcBEe;qCnw1Pzr7g#kBoD(aWjC)-O`&I~Pv8|?Fvl-Ei<4F#+qhP{kl#9H5-{sZ^uJ7HT;Crwfr6=C48G`~-%1^_#&ToqPp4d`7B=d1hNVi03%qW2S*HU&Qhi5a@2uAN#A%53cod$*pf8wIXmXp3P)X|4japaQ0(lGQ^2*|mh62-RIhmX7E)Q@AH;6-FGXd`!s0czVg9v%QEuje-%##!;X5@96XyUf?I#OG=`II5gz^8if@{-i%yI#CIdu<C8#Cn;x)E7;9S;kpu#@1T?YNWH?Mbf*>mBonmeKlMV}T%*hklVS?fn68}_nl|#PlWt;tijK8fV&Nn<qJ0u-*CWouu#)Mg@cp}aqaIu<^D@UHJ#uY;4Q@9_c;l`uSBOqER;ve{k-tIsb;*=MP(pQ4R44@{OgCx5Q58U~pUi)BE53{iDiP3%C^O~|GQ+HcXx}#SF9pL^t1lJ&?=)#(#_Khnl~8$eVBlV}s`VWM)Y_{6dBU9mBWJKdQes`om39$zX*bRK;fb*xDjZ17WR26dX4&~4a{HEvYLF@$Ow-zYg^G(Jl&|D%QOd*7Qczk0ZhkRiqj7@Jf!Tn%M6D^cvq5hI8jIW8+5(X3I+Qpzi9qx^Iwx&Yoy7cc(uK`i+m3Lx#iL6h1H%=+m#M%#e1CPk;lMPE3XPNaR(R(LvOc8H>Yf8YlWCjCLsc8K(;mk{NExQ5JBme^;6B&GAYZ*!Fn$ew;zaz}6Vl`=LTgfq0<Ug>Y0MsYuCDPxLTQDa8*gd-M;Zd?H^s$&X}g!~)bbPo_C?TG2EPh7$#%n3z5GF_jG&WPxp)ygm~-Oji2>osfU>ywuHlKnD9Zm&urr(tT}79I1sw)_4XXs_3u{B{m>3iLZ4-QH>qg=8)?9Op?U<~&k|r-nL1ek%==}o)z`-!mf!JcpXk4r;ay(L=seBT!nrf2;bec~PJYr<*C-gwnl9)_S<KSC^(`M&rtmCxO#z%<G;H*;US8#=K>CUvNkNp%WIu;wxg!YiR;@xRX#V?-ZLM0MQNM*{pJe(~|5zLV-2Am|i|NJ8ayk`-#2N6b{sKCJ*@*bpDObk4&c)4Cer8lRxG88YTkQ^1^mk_ysh4I$z=|=@ewPYhz5~k+Hg^a-FFxMz&c%XR+hlNKv(H#%dAG~{5SCSoU+J*#=JC1iH6W{3N|I`u`Ay+=x4pL-efy|^nXNKcGw>#jIj!a)-P#NqN%ZzY>b6oDEI(N~lLpTnai8?L>aPyvb8fQ4>J-sQNR0Ol#uCq?*cAN4IefHqr9Cw@QWkufv6XYMaNospurpm-5WO<n8n6b03Fiy#9okzpgfAuZt^DmsZuAqm?a^r6p1<3bSrYegCI%?#PM66YUF8M4pbD6RtGXAI6j60nMj+_Y0(<ggoq3B#3qn2^(jhQiuoH>~Imo-i!SE(#PH0Oo8zLyrdCCdL+m-dL8*I%9HxPL)WyOl4XRhDf4pExhg0hdoU;?y&O&w5O%ojZNHU2vfKjMYmOroCsiYC(GiGN_e%0pbn>jRPHN9R`TAVphT_7)BwK;_6JMM))R0Mmh|}@?YDvG|?t&ToJ8N#gX~eW;_&-5aG*mB+gb?ocJk3^f$I!PRPC_GG-`m3ERF#lXFyMDe^PEhPda`{~}>zTfe#F^R(c8$ZFH_=&pcF<FP*thELle<~nY>sc{Eajun2!?R<8(C6-t56yUz)a*Cr;4;qy#trbo)rr+%ZaKQypJBd1O@O-aFw&PB-fN{b8UlZvQswIxess_O0P7tdFOZT!w5;-IYlZ9Kemf^JulGo&OQ*$Ey{p*)wI7NA+R<XqITM8j+rSI2PMTjYvHBoQ0xg=J0PBBKy7Qv@Zb7$NkTTUw`_a6n-)~_>z_tQ_?uRV~H_@n5mfB|1C3h4AWwCNDyJ{j>fnfW#qw9&0JohB_Uj&MK|qE1!sXqgFrp~sUff&Dp5Kb1Xb^l_e8HI%w|a&BD+3i%tzqVYA-H2;ZEB6DMTffL%wVordfM(?`SaTVS?-(6bd2n24d*2`W8qoVXFJ8yYD|LnIv%7IJo)!u>AJ!Tw!hhhrJ6|8Tr=;gDUatd-&h(ROI(tCl|D!&58#w2kg;14knlik6<BdYQhvhyS3`YL0ssJz|yJw;KGcY^eMU5T%ay15kB@l{s;*+$2<Y+`I5^Nz5HB?w0qJJicrXf!nz{uMv;4rUmK38S;WOBprEl{D1^6cO}Dc%Krv1+MdBk{U1MGRN!kj=Wk_%6ubHh$;Rr?~DJyJs}qv4|mn}A14@t4ktpfR%9CI<Vd9V?rEn0Cy<i-_DjEz3G>x!GfAg6954!}k{L+2WmMSRF9BH$3VsD9-0tT1nke)_!N=Wv*R7&U6d-WHJI}xIWT4l2o9MVOR(F{mQ@;~|Or5QjcTpuD^gQi`;K1%osGC8V-UQv+GE5bZmA+~c#ONeFk11M^LUhaI`*M!49`|b&$c^&JS`JzhC`Z>>wN~-0>Q+xOJ~S97qVoAvO~|0WAXuc6F^WGBPX%<x;>B6Ic=2)31i#=M8NZ;eYy5F`wTAjP!$<X^V~F`DafDOqkN%LmO2Y(`08i_!V$gF_6aH45@$~Z1mrqj$+eLPwJsdn_?iOOXv9LniF6Ml(tI366{vhW;YS(du<5G0cKyry3^mc|pxc!vZasjn5gOksJu3Nw~s<eVA!-&jV%(D1`SgdR};*-CVZ!Rbh6LS7Hn&*c}-dOq&=HK~b+F}$qSPUYQpHEf9+A{@Z9R5zC3RCO|P(;OtDAphG(0Ux|<rkL5v=ehp&s``6s`MN2jp<V{O1Ey#y@rlcM!53}kKuZ~>(u!=O9(Rim4$e1Jmw8}_@iq8y@TF$t~SUQ=ReLDDSILsmy?p0Gn{cwIj@m-6jS=;Jmr{f2jD)I0W!-l+x7JOji9HmTF+zSKat4E=Rr^ly^YBTaBIJt5+O_(ElaMnG=#KhuJ@L{`6z3FFf&xdH=fUVX)wq>?zjsbs=s=A59n>jVQs$GzZUi$`){`8mUN)#Wabt}yLrt(gWuHfLC@pHV9eH(#8Qu>T$ViuUuJU3zE;1nekm;;xOY(O7?^9Km10O_$;ku*X_lxd+DVpUflD-n(W+BQr7M80@dj?f5P)3U&FbxnV;`1-=}2{Y$$gFL8f=R^L1nt#A*8I;3%$Z2BN^UG!JMpuYrLMH>US6X4HRJ3jywJNS}l}l9=KYa_wGWz0fv5Z3rn(5S{bnc!l!ntdKFw;wPY6RMssW>X<S+iDyyTsu8jCinWYw}qw?2((I%GY8sQfrZYj_O6!4cSzo|B#7VP-6|MGJ+pCq&^L@9V{%ZW@4K!^sYmwKqD(u~%IzaQ&}wtx9y=~M!V02)*)OElm1QTdZTH#f%%dU-m^7uXr?_>Lyk8x=&K=c0y1OStA?^D&sZ8ZaFb@%^h}`gqEABZ}IErs)sd0K<@*_$G?@Q=B|lOQSi28R&##dT#wPNytiQQ<wxOCK^vaNPdnl`ge?L|3~Or$K*QsDT!Zku_{)N;fByX?>PrK>syzlW+5JXW?tG6^s;{#wAl?BuEie84m8M(DGN0^mT+wqErWbTB+!jhs>7I#9o(p$>@>R|-Dj5)HGum%UrQ$V>nJ=`3m~d{lLFzu6Y8tw%Do9N0$cZ6nnw@5CbEo}sjimQ@Uz=yHM%G6dmF9yp$9p|F&F{5A(q&~g;FxJ{h>ojLGDPPKbxMuSrLEgTV`Ly2|@fQpd-2e_sYa8FEMkv1uPjixV0kTPV$H%3Y(@-?Bnk@YJ?!PhuwjRrl!&{B$6hq)}!oM%mFwCcaGh}gT%5@L4dkC65cC%*6hb#MSeHITjl1#;N1NjJpQz<OqC3k^WQjz!~_9FyPQ-_fFNQH21nL5e!<IE(vv`;#qoo+eV6D?nYdqJeXwQ>I@17zged?Ig|mf4j&-OQu)XgEW@H?SAK<Olxs$B%2&{uF(`$v*FT!(`6c2d6S~9L6^&01k!++~0Sw@lsAm^!pW>rvgv8ZOBT*8PDN6WTdViUC7-lWk?6T+ug?JPA<ds)zm>469R&MLIrCy%7E2+}3;&6Wt1@j^%mlJ4lKf}O6igdp(nEF+s0OK}-VYwkssC;c~CkA|}k^0~IVsp`kTxkAuek|e@7^r`eMIbrr#>ji6cn-n>;^{?zVQ%M@5jY=Dy<KVwaDB4uQU>rn-U^2}n9NoX8=!WmO$2<H?uppa)9mIjfLX>wx#JP3q3__d<fXnh<fq>-2g8A;#@S5)p=8Ila$Y5jw_+H87=O?g|8z1-JVkak>AGwyCN4;$|A`F7LX$nQd2k>+$u-2q4ZuNHuxWP1ch8Z!-)O@p?bO0zf*ZxsEuWU_y@^UV4ug5SMC-Fc|Ze)9H<;Xh6awot4uK5}cJcr<<V$nq=2fiLzRSzqdAy!{Yt2!YokD}~Njll;xv$uNPBy(`uz4EWA7W3++Nslc(xxq?M##puPsle0LETUqLlr1x8cIi^&$On1<>Ja()_CDVu(fvz*)Z<8OdgcU9qlfbgFH?^~eNd=+a>rVwr^3Fip9v+je=*|`pXY{gz$LAz^WU4HpDd7-np%D0L94pfuiWH%R(CAcTv$Fju)qNg*TFDfmIs@&!LlB^j|`=p0&kAk|7~`5E@U51TM8KhZP`BWs7NnC4kU)+oXGD}y<HpMzRCZQn`$YU64jG1*Se^&EiVi;H_GhDQ2{NdUm~j791@zny+vapOz5Kgk=f{YUsxiE3&)H-f29yI{5CwZXuunAhrL>CYbgURl`#V&I1<u9H%cZ>;Sg-yj3X%kUbn=zyK_nf3p8_ro5@rJ0gPVE@d?6@s4Wt0@Qm_?S}yCU?VPSZwt&!fZc5k~*3*ue1z|zH{h<M!RDV)^;Z1355uI9c?Bwbg4CM^zsONb;iV{ah)4ZrN34lW1Rs_lk?>Qy!)xKn%#d>m&h@`UOpQDHphunD1^<rEkO#*L54NmcT64!G@J;MhfMKwCfxNs_ryQmn+f+Z`-JwY_UO@CcQ;*T1qk*R8vtGcey@vrOrrqV~jp@>~5d&*j{bJhf;!33w=5O(qYf?``ARG@8YM=Lk+NZ>0)z1%rvlG#D@H-H?=gWD<pYey$FvwssC^0gm_LMZ5|f%scZbelr@-bP8Y!=scKK<#t&rP*Tv_)U+LfD%~66FMGVzfH$K5<X0Ts_cazlBR873c;@0!DLMCq$qknfKH!6-oFt=Mk^-MWy?^1<lQimG<yS;vW&O3;NGe)JqSCT298Mko(cRh$U|$vMcN><aHr4fNW%;Qg9BW4>+oj!uP-j9l$SgdC9n_53yB|jq^nzGE3H5~LE__BhasWU3T@9?k_>%&T`B$7RS2IN3^ZX2iF>f8#d^(Jpi4$)sM5L5Tkd-X5w^jGCi~dCx%b03z3$iIkaW_e732MdWTp?ZV%oj|xoT$LBuscAB$|0VaZir5R$6HMe9I!Sg}ep?I#D+f5^V-&)6f&iGhJX{JQSO2W%0t8VC#Q^Ape3<N?boIc7cr)vA$-XoL6G|ka1C4B6k?~Jd}G9ngNR}@*2$OURX(w0n<SE?bQLc;0%GpYbZ%L`TxwXbrTmP8pHdY;6%seUA|;<Y6#m{m~jpc-usZW5n|`=HJsOon_eKKU@8l!rG}FP3@GXos$KnXSK&|9$kiU(K_d61+;!5nSBYG6J=sW;d3qgro9Ce;#vq>1ftJDubY$8~i48s-3UJ|h5;l-~gI(_eK^vvEsbyxnAQk)`K@4RsrtwFhi!b#NypG~EhGTjDJ|#(Qyr`aOS~CUr(FtB`;Hyhq5D=&<U_*SvB-Avt5mdD$p;!=pPA)=ANDAcW2c<X(Ai!6nX%SNKW9R3i2$FUf3JByPK%N>5Y5YzHS^llf4$_+tZex+8y%pgxcWErt2<?n&Th7*iMJNerfmFg=QoUjWXyD8Z4m2q%0W3sH+eF==UaNHeFY~sXYklZ`+Xr&5#B0BUU>{h2Q#wss1Qt7}ma!oHhqM-x|04o=d!R4Qd_Mgk@CJph;hyQm)rEb2!CH)tcs`~ZfZbWG8B5?diLbZ@+B9m$hJ%`475p?4o$h?1Vzj*~(dWBa2XV^^%-Y*JY*=bL=MYuWLAlGCYR^n~a|nN~_^y;iBqo0z7cXo$`DKCMOGkBN4$%^fJ7R`F{h$j=fyfMd6YzdQV6^@QMeulmGGSqX<!LLFfH69#o6KW&>wPP}#4U0loFuCMY)697Y*}o4#96^Qh(Yb<z?VXz*q2{3VYS1PAJBs?be#!xA3ad6u@Uk;DKO->Bg*bH2rjU=^WVdBl8Z=xH2O|#FC!`I3>;OT+Y&DfD0RNgx|roEK<U@%S(tJ<uM6a;IEM*r-%*oNVtXS*bd2Ch5rY`F{EDUZBZ7xUpXK0z1>_Wss=TsKAxA|#Qcm8>WKr!KM&P*+6u|eDL{36SA3E6Ok47FOTT@#;=r+}9C(;4JuX_Z>ww2HXJ;&okuirYo*5R+EF#{Mt+fYdjbF7Amhp(8+c3Aj)nRE+R^RLMSOJJ1(8Vb3b92!TgNb-F9zv!4NIX1X+G~k*75nLRw!`^`>OxBUR6A7#tJeC~^_0uo77`qnw&)`j=rFXP4!sURX$7u*Q-1DMU!a$iCbfCSmB?VJjS!VHS!Y!7{1sjuyk&VH~aOb)DSm$64ZrLMuI74I}oz|a-E)A(eBw*Utv`_P67d<>Hra2UhF6cTzTN6QW4S2IIJ9{tubc_?z&$J{j-CX`0r^&w(aEh+&t^`Y~J_F9H6!nPfGH98lTwdAU*F4H}s{MekHo?XK1R!fK=i;u$kyoA~wBQH02_dYU3Dua}mz&b#LDT%08!Xk8_pjg}yY#OVIaHiDfHcsL$Y_~~x)rF|+TN*ddSbV@0Auqu{M;yOx*}_}q6}_OM=u|5=B7to#pq+ZynWZlMq<OQPI*AIjMTqMa$rrdxzbrba`sKOW@Hm9ah(nZTk}vJs?aLw*|NK*txEsPaMd%JPUBjDitOO>^XX@D32X}s&lS+}fIF#``?7bdTkXTOk>bv6=^8vr#*if@T%B$D<mu6-!VJFRotc(&Lmwxn^bh8rQlB4$P_<-7CF!Hh{;U!n_4A_HkKcn6AfWaNfHXR2?0IB=Yy(>Dd?WX6!~^0Vf0^{H=2f)oYDt7=%m|cAtd3ka012mw{!o$^G@hT3-2sf}%}=6hYXD@n7{R!Z2CLnc5iAyFiZRn!{R;z*)duY;J(V^OyZ(JTyUoL`l(h#+k(j*O9JFsp8&1#ZWddt^Q?b}`)?|-@#C7R4P}NzQ`;x-6q~&1#yxZbcdMZ)0q%ff{dHF;zAj{VSMFhXYI)ex%z$y{9U0AANpxM<*3B3Fv>ywEq{IywRKc+qew7Yji3MNJ=M->G%{Hq^7Vpj@nDYTuE3*vyQF%vNg(kgD$?+N%0PdQZ6g_;5LK09Grko+;<3r{S@TJ@CQ#Vc(K9tbjB`i&HWFPn#-zm9=#{sL4U&6t5Wz5j8+66kV8*hz9>A2sUJ@CY9ml6r`h0@}NaGI+-baqpHW?;hlVFE`Q_v+-I>%T3YAgPP?cJ%XA^i<P)A6u@;G;iE+8o$0Je#-~>y4?y2Fr?7`JC^kM3Lf%vji8Pq{galv(G~&b@eE1)=CT7NUB9_wOl}=k3e*sq=9ssnDV9~**8D69#-6RJEmRa7`I~oJ)=)i6&V21X60|=pn3X+T32bQ(~8<?73V*_UbeJ6=qHTxw*&x83X5uRdM@pK|WovzjdtJ#_SGdXKf8|MV<o1y7v22t$*7%Uh*w*`ah?{Vr-=rXc!M|>#wC{LPoF;wpge6>apcsVMtA&Kcvh9}6D#p)}0ecO6Ge;b+=@HR#`^;9{~j*AnS$3*-4^wMqF{m0D_nT-Af4%HYB@swjMGzG#b<to_B!-v<zXbOy&_kHr!^uPB;MBxl=U4H!>!R$o{rAYdQxNup}HP>(Qpe24S^B`_8dxG{&CU0=4z(K7&+%Jin`gK8fez8~H$@PT-MifG5F4}1s`rViMAkDVjeJkD0qtZZIk#LwmntBK0tU(UYudMyQX_#QlFNM9H@yCR6J-r<atOCtRqr3_qd_^qwQ}05T>*)El1vak3(FmKEeU4@fh)Bq+3q7N%6^zssEM}iVTQTwxNjL781>3LI+D+)@YbcjjRx7^1g&~36bzGEGaBG|&z)N;tfK2BDx4{I4KH=#0p{`b5?#*=a&(^#7OB_a&-&Gl{!>YOOd6Ow=u7wpTam8_*1o098e4b+^kR!lMdu@X~+myHsXcO$UZ<&rj0AOa9M+XM_j)Ovj48lnBFwHm=;>!VwnGH@JD)WwPEqg#^B?D^fx%bfJFhost!`K83NT8|8imQGzoGtfah}j02hptj5;+*I*nqWFl<g&g=A}Bp;`=mq2${`v%gu@|ZG&(5l{hqp?MejL|DDg5ORt=KFOwFyS0%o=*R?oF}(-opQF+r_ldwWHvqCW$rwB*Ftf}zzm8#cC`eR7^M(;;KOb}dEIYY+e?{L#Ylzss;>rjyJ>8qH9me%Cx<4-i(EeMeZtH-egOlci^Sv{Gj#dXkEtb0N`!-0kwnvcP7nTz$A+p|S9C2+}Lv=~w1#t==~KpFKcnDhT;=SnwYV#33JG*=>Me8?3()CWd9V7o5d<)HF(v`mqnN#<fJTfXXwJ_lyqiL_h$L?N=VsQK!r1#ucCOM~lT0*#W!Dx?_6Fum@Uem{B0W4+^=Vz2(#4a2veU{|#>)Z<jKqY$*%(Qtd4vZdoA`dU5ra*rJg!FngdwP#ye_Jq9h$5qc812}k`4Nv{c_?Re~prWga_u=)F@(PEO6*$BF7_p@JB`V7|I4{HPy>kK*r(JU%5*3<UXIyk;)D1n9miDhr8Ro=NdneVgql5rp#{rop#ZJwwvQP9_C(pZ>)>}>#bAB?T(M5fJiX1GXkzKLHvUG#l1Z!R@}hd<0;VedqzDLAigXRFQ_jP`x5@MZ9c0U(K}Y8`5VWs<xveS+ZR<<e53fGxB^WOQK8kcYd_<|?Lk2hjON^e-oeeMd-jsnnT=89l#dI2~)itmDNRNW?S8^0SmpzVjQ{U^K1Jr;<qxS+`%9u+C$0V196a)AmwrP~cr-_(IWeVlAF6!2MI^xsb%1uDT&fz&6+6uOxvr>+%ygA^ntV?~0N9ltrMD`0*lJmsK@+H}Z-m7pokghNzW9(kRWNqSoRvn4hK;+Ns5v4tZv*aBB8@hSZQIKjOBq;TQXJ6Tzn|N3BQ|ZxZU^k5kw6eS>ur)|(;f^`q^j13B=y#%JM)W7xVwec>;({S%?l|H~R)h4I*wimpTr+Hzpl8hGZp#!G8Ah}f%q$Q<FYB<k0t3|o|oZ5k~#tvS3+;QaW|v~2QmsR>3$T&CixH|mivg|OgH^6EStAjX^f_*}jYt5xYcaUAH|!c6a7<lL(vY|7}I(Ad$Zk+7FuTFjxnOQl!04(8$Do@U>f`v}9?AywBCR$3kyVdPKa%I~t7p`oKd9@Fi0BG<vL_0{iXw2|P~x-geqElNRq9U`nef9~rt4rV}TOKPDDnchjF>7{}{5EHWwJ#jc%@G(6Rm_(Eop*JMPyR->4+{yE^4cE5{fUg~l`8J8=Xqu>tKU~hWrE@U$r)O83_fzQ)ZhDsv!aC;U6FBD{UBUn*gK!A6R$^}Wb9M}4JbZE{cA<vftM!~VK#2cQ<w%1H!G|@yEPt^p9+BwA4(Y}NOG6j<v2<JhFRMVydVP@q*UwQpHY@AgCFWbUS!WE_rJ$i&RO;N+EKgGwoav}2$aF+d45>S4Nd*~E_8zHus6M_qw4uY|(hfMI;{tqo^rl|zSEll1Y;gfVqnZI6d4k?d#N&Tp@$zf@bPCzQQA#F$3ZTlk<qUa;9#Cq_MAe^8iP<R=arWHjdSCwvb*hZNM1o)pn6n(=ej=&MZQ~e^_QCW-ia^@`WwJ{Bv^8Rq=CGo`UiV>-W>-##CpB5dhHSsR;BGKwriz%lTIy8Xf^(Ee)or=|^Bj8Gq>jZnJ)@+5Ihj}Jh78$%m_E>8yDr1fG+>_vsQ|OjV(g;q%Q7GF$aTt8M8AJS8aK8^bvZRm*`QnL?`D+AY$rvd79)?bVI{8$x517mQUoY1__F!HMo?zYrjg+~*1yVf9Sea;^wg_m{24A!BDqN%hOV8g7I7et-)<)uQ(G215~H$at!`D@QJ)InirO@NP`TcxC2+geQ}{@Sl4yyVb7Uqir>A*67~}RS9_yzf>TvccB=!XsZ4M(!^<%zJ@F9mcM-UhlJE%Ur23N|Y*4M%`7e^e$$k@|t?*<WYrcJlJ$zpftZ(bn-#;voScC4nY2J!e9Tp&7NZ;I|@xr-Zn`m+NaFmcn8`dSc5!}tfqe^zexi0h6qmo*X4I4@!(d$7HfeF>@%R@pyA1q~NBx_m}4wolc!iQLAl(N=kqC7(I2PM%{bTVQokN{1S%x-sJ<8=*wt@OU`A@_12Q9uF;q&EpE=Xy`;8EG=15WstE|mqy8x74M{a^-prSF-se{Gah3UUt$(7Cim{352-u+3{AzXd2M3ZN!lX$QfnH?$xZ8NC$rNjUf95Hj>n@MzBu`3bHw8{r-e;E@Z>kL)}%oLmD-aG^jPJVA43!cdGT}Cg0K^GbUMUg^vAnPKMP*Wy_5mkBzw&8p2T1)X1LLFTt}NW>(lo)Cw~nzUq6~7$1sufVwn~jmg=YIWP-eSO7quK`yoK$0MeG5y;|8S%-M@HYgEl%HXj$`n{LeB_E^(fuyqQSTeU<i?}-!Fj^QISM(U&K3Vcfc%@+`88MDj>xi3x_9GCxBkdQvEosb;fu9@#IB<Kg5@wy<EQ}YPHOD%Rmc&q()``;(pk*=!7@?qPB6K2&;T07TWuo>9Z1Cw+sR&an;w@t&ljRO)^U7W8-U+6l68#682qQMm(D}q5_hEZ)Y<X`OvT7DUtHWhQ5mKVS8xg&sHbqOr&|C^y<P^$oVEEuUGV=mm#g4ck-TWPjz1t8j}vr(O9Jjp~TE&#^&#;(0JwYxUw?7sb0E|`?`Bz@6RA_M4jw}RF<gI&lg8o{&e<Tq!)g28+HCbo7fTru=5wKBMEIWblWPCdX(MjZI}#x;!st^cWu`L1U%sTdhY2dy|`>`dno=>R}O&3Ql~{%?x<Hz6@qJ?<Ie-GC+c0+mTR&jO|}y6uUXrC2Q`Svc<FgkZr0`lYCn{?ZO(J+B48o;`yXZ02il&O4Vb!QCsbsbG@D2;A4zg^DdC${>mq$mA8{RR{vTEri(CCYJ&k=u*lqE6kOUB|lR%FSm0UMTc3C58kKOL7LBT3)Y4{?o{qBKY71!eYPs4;g%d?XetD=QnuP8SuOO*nP)7(0SjQXHL|<vQ&b31{(<dQDZ+lh626j|X8PHT0bTv<Y`nL$nMmj5PyKs93s&}iWQ<Pls*RXl?^*G-cZn4?GJb#`qK6X~@L=Vt<sZi6^36MY6$VRrZ~3ERpa)Q%Kw8Ay1`SK1NmO95_ws|uMz3p)F)vYuDSk7fTSbh^KOp3KBGQl>QEcSpZNQoqvDYiFgEK#Y2o_>ufOSjrnxdUp)C$~{WpJXoN8ybybRt@>H|d#3lLMFAR6?6|YZU>vti%DGk-9QPl1~Uq2<3Si;T-5dEca5ye2cjk7y<m!&&ttca#t1)=UW-lCF7P;byI#qd02pS@PibFawhu4;0b#)So-{?$I!4fCA^eI$6{b0IJunSq&6U%q#I0HP=k|E7VDctYg@*(_m`_eYS?PsTf$cdwWW>+-yE-mQl*gj6I*}dYr(K7{vB&#Me{dD-@x;DNlL^Ji$C6Ojmxf{WOorYXjRbl!^5*udINp!y$}L#BakDlo&6FZo3*KfXMIA6Rm0O3hHk3bqp1)Q{E~CI+PWE<P0)bc`<RZ{0||d7;bn^zGY)$EZHa;a#ezU~?^fz^KYW)?y!6v@o7hP39jUlV4z!d29Qa9RhQ%H~@8SJ>O|wSH{1~L9U3#e`nu!gm66)(Jv3MzaDyqWqRrb9o@p~8gy=ikfGX7dckqMN{ViveZ#t9nSIZ~^xJAFQgW^mODkN2m0N0wO%Poa9HIQ~Ht`)UY9HmPz7D}tV$n5fCLmWy1-H>2g_K&Rc*syQ9^x_%M-1}a<0cI>7a-_HPNF*U`iNQ-Q>V{kA;3Jld;4NzW@^h$F%&gSG}Fp`JwQ_qF)TVTbqihE7#6(!^2Bp|_2MUwzLScY!It3l_UpU`u5bY7jV!kzn3p>Mg2Lb*4r)xGugY)@-<@FI@DGZ|h(bXMJtN=<@rW1|gyg{q9<)+@F<+)CN8B1*NpE9hp#CK8S3**73T%J#+l%B@`BxsJ4flTf{$>7G=XX6Cor8qJ;n0B<3n^al3u!8mBkjBPk5{S;+1M%>X;-hp{K_d#fpKV?*>2d;b=s*yp*4typW^z(*9$CO?}`Vi;a2!bpnAt?mV*O3PqcuW;R21*XXFUsV37=c5kNUG|_tYsfs7NHs0UEx*yJhWj1){AQ>&se$0iKD2T4NtmRfjA!f^@aDG8;SIy*9y7!s@d>QM9CeA2}MWl=bONFgsU6CfLtw=9w<A~A~L$czyT~GdfF$V2r?@UK8#%Rn_=$nCtwcuw<7MLt*JyokosPYgasw{3Km!_7)<eZTSU24?U15%#}2Vy#MYov4et<*1Bv7x3ctey$`^6mnkOfZ5MA12sO5qMCCDc5;=PNsrT3M3(e-W6=E%3!1DU@NQk1iFm!EazM!*ALsE9vKmMSU_Lws5FXTYQ|hFCI+?!epe3NgG8TNUjpU{|oSf?FUWxYG}718iKwk01`*y3jakoEcQiO#|TA?)<AR#D8Op<pbg538+Q9Z!neu_&giDhSa6vFgLdGzhl<ZP$o%;4BlAOv?_DqbcT?t=^p^>r>0JOeQ*CgKN>^17pbgZ3x}9Ixs~n**hI1EQ6<+(W~$|~DqD+bsuc7p%|-FWgQ~zI0$|P$W{NoYL}D?6>3bPQ?feQyJ%d{><~SCQPB~J6XgiQcz2Fgxc_F3r@+JHG->xRmVzsT-QWV=0&87=|S-HlBy?940qU{QJL7v-J5X*-Ei>Bp73^DK2pfz|;(O6`3>68{{bYnO*C`ZNS(E^T%3cVp;zfvG$4ca7FExb)3X~Y0b{U6i#7!u1v?HQxYMjEmaaZew!q7v}-D;Ssx!%r$_W`2x3&;`Kwi*J=3$%qpf^W(Ag%!Xh=K&%5&R6bcBC-JUBZhah?&ElIBH<wjLZ!fj{vI9LQ4K;s`erw0phB<JFVlyjPqw9;tKS~GCw=ELC<u~ysZD~mA5pD5@rrpZFH_v)(?&(J%ff$yTa<nK0YcN&z7O-&8jEm%=VdREn63x&PQo3F;`#21|$PS~`>#7P{0%}syOrafs`W`hLvq7g9qbaiOPE-rDWm+VrfRq~u&VcN^A|b96V6M^_S^3{MC$=V7C2TR=azH3ZnVo)-P02!usVxUtnQIIRYWBN#NXIxNP!KI|1lVj7R-VJB7SVZDCia@44}yM_bMjTTv>kCR)}A{7hy&eeSb9KdEE7N7MbVeVz1|UZm>ecxau6!&IT(`>evEQ)xYK6>cyKbMTdUo!zpD{AgKIqbcBpv3>%0@PC0M-8e++#96KBLDR9DNwwtw@g?p{*-w<NEA8+Rszf7kznZWr_OvTN3Jsyz9?@K;*CP)B|0xnMZQ+1&hSHMzQuz88v~5qlwASdHat|A*s8{%}IaVL*(dJR-Oj0<X{)L@@p-%(JrF$1+Kl?KgDJyo&F(Gb`}nA^wR6I4eZ0Wc?7|*a)fU5D4u9s{=!btY_{B;)FId61BUb^87Mn979AAbWTV<D-^L9U91+tf(s^`vBvz3aF0(fhkhfagNzyIf@dHtDwNkto;as4`YDOni__92N40@jw%n#Nl5R-z94130>5-KyA#EfegWD!4Q)}0zV=o&T@q2BGDTQaH5|nV9A`bGQN%I}hzT}le-$T@X<s7ABKpihlD;2spKUXrB=fA4Y+|Gq6Je~pbE2TX9tED`SL({w#kUUOIo_Lroc5ISqE_2-3ZpC@QYc2lyq@8u$zg8a!*HnT#JFo?*?bs;l6jy!^fv)QirCeg{%i$yAl)6_%kU~Y~PEpR585gKSm$kSwz_0MSWJPdgOnR1wkepFsqps&6F20eL;Y%;c6h#bTTEqN`kCIN~_xWuVzJ7U<irJV>cD$)wKD_KBq*@HX>$IuyyJUufp9&>Lr!sATXDl_8JliF|@lZsPwH|gU(<=iHY&>NHf<8>!18FQ`U@5*8cM09r#TZ^rv3To?MSX+^{=kG+7+sg(2v}&qZC^`APiAg+i`8Vx^C5Uh_AZOJqTP18qs+R}^5OFc%7U#rp7^`l1xwzsgrqyj{%&6HDXh~wxzcrl0j`oUMMPc$_A+x~F(WeTOTn1dq&<5m1}bNJ@E;>+wviITp1`azL{gWY_&B<V-6G}cS%k=5xyR|I-Qo_U40}wBI)dFz^={qVkSa4^i$ofdfV=k55sPOSK&WOA)6a+^zP;0$-09B6T^_1J`K_&8-4quwRHN6NACpUzU%<d@X=j)5h)g(<Gg_!SE(@9m{x;cL6j_F6Y{iSPxgnYF{L6<NbX<K1M575rkmrVmPqfKRA?j}sJk@H|%_=DUVS`(kRXNhaO72A4A%wO{+SrIK@^aPvpXQj=4idF<^!qiIO-FtC{0i-jKJu&5XA6%>KxP|{m#Os3e*^amWauD%Fsd6vXr;DCGT2^;iN<gf>gTBBB!GFhN4}*P#uZ#3CL-vPryv%!p1*Sp0!5PnQf-Z7phK*Q+0#Vsq5zPJVJ?e%BXCwDN~-*a=j31+grMuoP*sW~I~<y6xFaU<>U$LG8%iCij?gR+KF32bwf32<4DOM5t{$A*IAzj~CZJL%S!ZCZS%QtBmHUg2t2PFxcxAU*a~PU}l2Z=_8PlBDLg)IXdkjaG%nyuE$_O*SGZ*}eb^*P_@887_aN?(aghp1~IWReXsFF=9*mT9DVL}SP2#0hr1d#bZ9#?b8!mH|iN8`JnN)HT7cd7VGoR^^-N#({fGRh~odc%s&u7#Kji1B66@TK87#RJKXiKqf0fh)q^T%}4ovjZdt+JO;y>Vc4D%q=pBYwS=nuLH!1K~Lic8F_r&OiO+Keuz33oL@VZjDJp75QL>>H<4`%U<2Vye_%PrCZYWaU53wh)&K$hih^CWlzcw12eK7U<7s6`$9xVF^>dwEr7Bot!Mk};)N9@=uirv($2icN?Z|-<c?(m8`LP?0|E-AQeX&7&LA(A!II#W{q1jS}>u=$nfZ`t9OW$9DIfYSae!$U%Vm3(1bBXfl7J--*UCX=O=^oZ5IzC@*=twMv${!$H7{dOGf)%e1NP!PUpZ?JHVkxQyl1%vIQ+2!Iq$||n&G}ZCIs)65k@h{*;V9NBZeF|-#v7<BNmvphW>>+X{Sd$)SUKtHimNd*c+jAssf$<~=Z{rqdvfbe(ea?vpy!DBp>bwBUyI-i^uG>v$^iv^y?>-gjSFcBX@j5H<DRl#yz$sfOwY#5l|3!IYScoBl30(tk5qopP;_c}4QP&!vWYc)hJu<7g-BE+^NF(x-?YInAyPFC(6zteS(6rfizVwEMDTEl`U^^&+M(898yx5eu$^%HdqxpyRrV&|uKLGW)1oW<6r+XBw#__an;tQ$ID9GwwF5*kd^kxqU@h%?bx^T0zC(_tLCA}oOVcLjB4E;<ERT=2%%JMg4|G^)OhSOV&`k(g_nl(o$`H8QL3c;Nac8>t;HgkwH6vy2En_qmi{fX!XGmwlRF#EHC>>HO(0fCx#}|Vm<SOYsL;00>s2$iiA@N6%qKNYrzxF;AK_7!g?~kw)o5gxuHI?f-4OR%gG*1JWI^VeZRq^Cv^JbnQibIHID{W8C-9Fi1Lh;Srx*e}PJSnZno?fOTrgh2J9=<G@3#k^{&%PMvGJGuf8cG0?>+~X(NO@odQ+ya=8p+PQz_BP8&GgZOpZg1a9k%m6i8*K;d(kUg%o8)_o{9BH>q3?EpO<1vS6|nqn8}0iJ6VG<<OGb>2+;p!tq_~HLXK!id)*K-Uo}y*FrW&OSrAs6|GF7S&YQiLs!io4NrFXE^*Yu;))l+vQ!on#DT92hhuW{MfiCU)=sI^2rWlurpC*bbG3WFy&fpBZooLo5#rv@)f<r2#oR&#00b98piZ}10H?o839xyd@81c}XqSkK)R{_UiU4UwZ-UAkTNWCi4h|n351%`>dlszoXzU_Pm^PJh@3B}(%uE);}3AITU+#UBlcoTe>g(BnGC^8~LjJ8CYu*aN_R4_rA8Letgmozt!k$p9|X5Kmd?N}hy>u}vMFpTNlPN{5w#)i&6=}SwJg>-Jiw4^eQM1#<2NN%Gb4S@L>E@e@xw_Du`yjlFWm;sp0eLt{fG=ePNwLV0IREr08L}h<0_CgAUsUh6j0q6D=Gt2piI?l123A4&i**@=!u*B_VdM&+Hc+7$zbx;hm0;?H-Zka<Mjco&+yB$5I^-#t5e=l%`vy^M;{i9Vdu%VDA00a*J^ZpGsOEx*8MhRT!w{UiUnCW5+&+p>t_<W^DdR$ZOjFak`1%dcjuei)%7@jT*Md1l%(tWAKRMll3dTg}T&lk#l0(@^|%m;&X;4LI%V>)@RTuDw5?tvGNx7x?(2QTI~#!4!t3;_w(?h?UsC8vl=%{0CBUp$K*$I!w7s&Gzplf?=4SgBR<s?<WeyL{%LY2{iBlgRwC6%-fa&%Y8+LW?}pvkw_nPxe7m+eaMr9tcVLfQ4o-GZUs(g^R0_vqr*m83Dw+Uh%;=cm9pR^h)Pp=VXoX{2zcAfvfvy!poWYz(iD`=DI=wyfS@B3S9snhf2I#N5i+qM_hGtcjg3B`5VITrHvzF-=@I8mzTB%u}IMX7gJG>04*M2JT6O_ZmM`DSLVDZ5h+BMBZ47|b&v95wT$#A?WQ{f>Bz|TXVel(`q?ZKWoK6KWnxoD#ckr@XruV$Hw`5^apKp(wcVDL>k&E0qntzU&T?Z+I@`!(&ANT@q|jkZsz&hQO2xYAL55&ZvI~vIgwPNUgke0a@!Mf6*WrvsJ$&V$F)H3&s;_<8z45?&$oL1P#B>u)X6R%)YZncRgWL1>xXe7eMTJsn5amh*x_diFtHo}Ou>++`oR&kEfqAb&&B1w3WajP>;zB|+RKtwF`gw3Gh>in2SUQgbp&xsk4Wz)3ESWweje*2IJg1Z30xx-z_}Ixm_@=_2!E;Im$};ewDrsYjnMOE-lhF=wE>;a!rUb+};=gCIBpPQhu;GS2-tnXur}!R@CVuQ`OwShZvNyI+Jp>MG-u2K1&P@_)RtWg=@n;ZsUdrH;du9^NElxKomKCbyxok%cYvAEuSz3_kWODXc<73vQz@tpZ2kAg`1eJg_o^P1%1;JuQ*O#3`jdmQ!N{p|U<-Y5#VH}0wROJdR+cRNu>?%@^o2e}mc*|<*DiqO%l^t`rSOK|V`|-2iGO6_mc$6gzo;8vUfPqFTh!4hjVD{3uMpXN1v1^kLzT|(j@bG-bb`tp>R<=VElRMx9hOhos&ucT6xgJv0TvieSJ@uC}Fl2$x4w!YH)nJ9>0*GG|zdI)&^Z-rZ!j}-75+(rPeaFcQH<fAFV$BPod2OgZ>Teo1)?lk)PREsg7}&V}oQ!I;Vb2At>`)GwL#A1VE<Q#>m`VqQ>NeG_X=`S|KsI$S2dQJZJTaP0_?F@LslrxM;3?gq&s?9I$O1tIxf2=bTZGsqFGRmFjBq5_BP`MqiLe2x53sUlph6A)@!%nVn0*sIXsos`49b<kAPj@jTZ26UQ4@KyY>AGo<ZCRW{ymfH_S&?-q+D24chKpcQQ_JMCz_P}EUQmH&DcI1I!mt{W)Z8;b6V=MiqRbyEVxc>Csk~-D+b*_>xzkdj?Z$%06KAC0mZCuOGktQ=&b8BivUe4fCnIP&u66r0S{N%VAbH<gG>}<m5+C4!v&pWVFy$jVWZDrF<Vun!Lu3me~-@310q1W)PH-~K+Jh&=)fe1xuNTfKFRw(`RE;*<Rx<ZA<*JRe)+g1=pgQrqoxy6o%V?x?u5gdxANJy-t9YzrL7HES0ac!KQjbmY1n~S%^-SF8$@ou(2mbBhhHR6)}s&S8T4fH_`(;<Dz)wr5tn~9l0;8~cSOR7I9E!TYerm6i9(Gic7f9q^+(e(|82bY%<fZBV(S1q8qkA&&tn{dO3<Rc5iNNf=6sVkwr(ZdI9cY<*_a(MW+Fbfxjp<NIC7;A>i!5YfepCtMBO);Fy5bwih#?ccelqepE89?MFpHTJ~$15M}M&E(xhqnCe1ibplW+Kq8__6+@Kf2eO)OWH9g{c4f!j6?6KS&zKNeX<VD2KLppfRfkCKNaitUiFZibC;3G>4WCg)izS+587nQW^=EDrc-Si)<AdC>#2QbHpwUj8rWrhQK`Vd^wKM@J0j8w6kF6_5hnj8itw41k!xq5}adlmouG0GmeLqEHrIj9vuO7(LCu46U99A#d1%-->v4#cL2uL91?8~`Z8tOo!ggr*Ka4i9YA=H3SV7KkT|THvEYA=V`TF)eL~#f?9@$y8;(shLg{tDxydA*7P_r%kYwPax-p-A1}ygAzj;Z3@tQ^#qM(sVuwpBT=VMwJaw0T#$7)l>}vjs3T@-RUOcv3(XK(fx8SY9Yn0vA!cXV#WO~5FhW5-52r8p9fwIyLtRZWn-0U0ch@S^Gw6xekRVF5I0jj*g<S>mgxzLXB8e#S@vnlN{F^Vktxu|L@XBMJAA`ULN9em?y*i=8&c5b_GAi2wtCb-^%oNFrAm)R`cI>VFy3M`T4lgGRRK%$rx?*aYbR^^}ox58%ck1GzJ$3FJZx~juhN|2vpr~~d@w58()I>2h5&!XlmIqCWak)@@nyhwBvkYy!e-<KQz=r=^hyHVc7!wi3WX8A1`h5wUj3c!P5{M-5MzOpm<b0@zi!dkU6t;zy3o>C~Rv?N7h#645hznvG{J!s2(c0NUP!(2aW`Y|fM4i<Xsb-7)BwKQOaSP3$QNjxeu&N+%Nf~_pn%r*?heXnrQ&?dGLavZBRM%NO?z8HH#g75#A}TeR)D$%SG<Q6v<VF|Dp^V$N5yK;>wkEQiOEMbVBUI>FG$AH*YBNhgM9u<MzVi_6TGtqGgP=#@TIkE<m1yJ}uqdO4rc}tmz{m_xu+?ch62~|dmE!=ZZ=fS-?uOA1#tS#f3jH)1P}YF$Liv`7fge~#L?v^Xj*+N5tdiok{F(32F*unvoOpFW46K1*xTQjj(sMrWExPauupZ=x$qFEh1{hz_WHL)z$^jq>r!V^n?XH@nQ?3MKyb?hz5aqkgSMQd}os;n-i-WsNS))p~a@e*$AdV&_DX43IP%VMys#y4_E8WBAD4=i#zu~~pFM_QFtbKs{rZGW$;`-~*-_Vq<Svm=fqb%s=eDVtxzB;%f$4e4j(c5HzP?gnF2NY#e+7T7g#2m2S(+j8+hmNXq*Egk7HN-VCRRCPe%4WK#?8;eZfLc7@E83XX&^PD!ciTxv_UY>0Ls-2)b_nAN{#O0E*u5w>F^ZEkL>vNmBG~1e;dK~^oUi^nb4IStL`3R=GM)bprQ#N4d$2KMkPVY6TrJ$xroiW3*w0a5gz5w!A3HAvu`9bnVC@=|K6%y(-GW)5T5!YcK%r%mQ)=4(@N0U|KO6STw~V3dxU;Ew$;^Q~);b}C#SHlJ6aO-N<8<%w{d&Dz&hIDPq5`M0S8b&zQw9iRjaqZdPSp$`ZTXGho_o-;_Izoeu{oq;o;NKRfGJ$GEF}-PV(Wq#`M?N+V;V>kumaQe#cnsTFYUE8n3W7G|8#Q$2nfQ`Wy`6ej6BhT1moAhATWS>z2)+^+;CFVN$oB6#j4ylt|a}Ngf<=F<HY=7mkBJmLe@0fLQ)OJw5;T6$-GdeAE`g8#-BO%&uDcd!Ne<R^S`3V+Md)sd|1Kn#M#C&og7bjPcxo&KXC?Gu!GGm@@&0uHJnxAfB?O~DPRwOub8|SLBPgOW63kosXLd`jvQF<pHs#uJJ?OtKa~(qWXxu)knaG)>K>p*GBLYNAI}gkBP*1(3G1gGJ)&4oF_S)Nrr9_V^u#8`op)l70B=F2<MQ-$baFqI)iDS0f3fMdi41};_n$Rt6n+)|HGTg?PaHAdY>_P8xgF-O((YW<sPePCHdW)`lmnxDGz`v$&uoM9um*Z3hnfx{Gpf4AKf`j*zq`M<oJcqtdmI|!u3(Y)b-L42j;=?RRJC>Hky9$p<o3wAHoAp^gO--<HVGtg#5XsQV25kA>Kx9Kv*VLqYMw>@3=A&8!+5(yIgsmg4c@}jlXztxMog{k6s7HWAMTcXM~T9KsL4107nZ-Vjmw-y59l`o^8Bs$NHHttfz%Rfe<vsdG3Za7a9u@UK~@cI`tWcz2NEQzAkT0>(h&~2v5K~LEwd=$!U;W4oDH>@>pt=WmRTmmjhKy5V*JniZ^SG%(bbP9n(^{yR4tqvuLMR2PnQ&4|I18!pP$*WfU%%6px%xsz4#pfGXhJcczS@%G-+;FPztozK0k^FQ?M1_Z*?cjBgXg?A)+vWGw2Y6M*+KHkP<8bC;>15*kYPHT)XVlgSw0##upxdlo)V=Qtg31DyZQ!JQ$(I3pxCt^YyGMfQ_sGNx@<9qBI<xejXA_3RQ|bJG5lCyUDwiRxWr@V&&mhp1ty5*W*YbbEdq__NjL2eg1Csy||Q*z0wcgcRN#Dp8egELQ#?;vU06l9!mKzyjP!h3-jnpu%RopdjnxQcP^$VnJ-8BimgfWd|#$K+4=nNhqu<xe2%fxZ(<G9@DeopMN;gP-ukONY8<7d#<k;-B~u4`m$=W_<tB1S@si3{UQXNU!+q;E1*@9`x5`Nnlp^2bzItb5;%)uN4HDW`_x>E*;D!lkZ!MgSMqi0%t}6^3e8~1KDKiBJHjn_qe|@ErtyU{zN}!p-Z{<?V6wznOw#byx1`eDMDH#AD2u`})PilL)SP7GwCv!dQZ>K$4y^{qnVuS49tABW04=-~o&R?shV29$mJ2^|u{kGCB8=3-=lWWHBp0S)c5d5z5ciP(O?~!S>I&kneWbX9q&6wS?#0qr(K!gX5!4BBmor&70`JpHl_XQ<AHV6blQA_V**e9YslNX6&wM`qFp4{$yStBZ;M6d6>oSQWq5AE^SX8ysE<e(M1ed%@cCAOLCfv<C#*MA?|pHHtSIhNw?R?)M~m%|D#tk5NTE7M?dqGl*jo@wH&zWV<@>7Pu|u1kGFMeHN=2~$#Fa?eTv3gV};_ar$H#ZC$_)Y_QbegclN^Led4&~Fgoh4!$Xrla&L<`QrtoDhuxA=-Kzy#oj^NJ>UfeBgQm737rbs64R4t}W7o{tc~{yf@oymdwmlF<0V9289QAr?)vGELhwVC=57p0)df|U4kM315(h(8$|OOoqp|j3@iHt0tHNq+%B+3>0Ih*CEk)Jx2aXq&S|GBrBYLoR@z3*6$4x=!8Q`5U6Ps0)j7cOvu-Zs>ErQCPXwMH#jK?I%uOP5_jx8mf)e?v6$Bs!v|tzk*|_0e=LC{*<ARMCtuLg^p5s6=3+3uNu_uWpY79f+u7=Y{C*@FkS@%{vyA|`y2#OH|Hd(gAEBdG${E6ug1Vx{nVcF7azk*IOHUYs-ch{?T*=Y*M!wHhF4mLqqXM#YX?CESP{_I`r*Q51Xe0B9o>8;qK|5sz`)r@I%jc<4Ft=QI;tucTE0TY~$5zdJd25e>+A|)<=N>Xc<l+@pH{)^$y^tW0!YuRpR^Ve(ZrS{IQKBq07FLoB_H|s3V?#80lqqSQ9tX)K{X}#EH4sUkbG|pXf<k)i0v6>@}HAmaiOl|J!bZw=+_GD?*{`g+k6aT!LW^C~@fH^K-w>z_Cfi#gwy_0IJxr_pZ$LsH2J$;OI_lj6FuPqkY+4SA)S+5XTd?h756TC>Ra<b#Jy=i;93s>>)tNtQ|R9YQ7_fCOk%1(L5_RW-|+T|iQ>2lWeU{05g$&;&wktH^@w&N6z*rhXeE3jmNxeD#jMkCQ@Wcj~dNj?q3P_&1XLdO<S<WxLIqm1rT>GL?ctvvkrWm}}SP0U|9?#8Jxvt4vv(xtp?7Y~j$tVDRZrJ?}<fCPg;02mmM2gLDcKpGB7+xh|22Lhgp7OVRj|2?u%<$~}+b`o_D&A=P#;s7GxUmzi@9Mta7RXdE(1~ci2!roP)r`pr665Xq+Ngry`?O7jf6m!BfHb+Z5*?fGqcps`cbmo+;L?`&OP6twpIu~*IcB?ns$ugWZbp5<ScTyUit)!Y1WX9VjJ0{fV0zWue@#f=e9gEE?_2!vCobNC|=lVse09&gLEpEN;@|`6pqhP(TTwdxC-ZOh3I612MDVyt5V2Kw1o}3K%e_UJ!TU*zleRDt@y7n$=iwcMUhHFFKdz;qT5TL&_WGl@NE;$QJB}tmCo0X>ogR}&Q15vx=vwRv@s(JdH8*<FDz-Kqqv7aP5IQtG@k8AVbl#2vxs8{(8&K2#&h-HBLLOj3^_y27|$%N8h<jV|>+}{%tQAz4-!9?e5l)^J^bU};WElnQ9AcT`pe@9D-;C?Yx*p2cCF|5`+kv#lNKBW<l7!l2b{FHE?e46agZ&R@T#X7Ml>7_3hcXY&H#~6c8K|A{0r=K55>0EuVYpRQks8=3f4(%dFDHQ}_-D6`WL4|!<V#gJs1tdzMB`DL|sN!rr))<51X5N(k_+s?%6m*CdO!Vq}u_5_Cgnv1Yp5BRE%Dd(Fml~>3I^rb~#nbd{2P>iP=}5yepYfNyc43L=T^>|4Ow!>Uu4ai2#!$Soq{}svbS&l>=7~5GF1xj9@d2OUk#GOQGQiVyzySy6G;S?qOOlE7>GMt|)*pL;J7AgKvBcjUPct~FdG{QkaXY>Gp`DIK=+-Span*x)X=q;_POr2Uea{70B%>i08sq~Frk;UDr@HoifnqS9q4Q#dzMvc18T#%Uu0%T{bDamlAOBX;8=t0u?MKIajeTCpT&YdN4HO@B$3Mq0#~1EJ3ycFjMtfv8Wa5u2`EA|Y_M4q}Oatq3XSH6v7z{X%^l@SS4iG1a#uv?785LXB7kZ}M^}XqdmX+Sgn+s~hnC^t{!0FSY#r2+$=kl&EA`uinAuiVe+O*gNyJOJq96r8yb5`@rlyZ0sncw@s1QZaQ(Pmln>@McSq0kZK`ta)Dtg<BQ#-TIK#(R9F7#cZVV_(8#wIkYA%sb`9!OD1&zFaqf>4gY=CrqM5kIx?m0>}Z$e<2R);(ShJu>}K%mcTvLth$rPJZ9sJ-hopdky9l?8!C%wPRUk->2GOED6Fv^LNUT95OPEjz{yq`9htv${CP)>3&=2Pw&<%k&HcbgQm31mM|N@w0Dy>>#8~C~7IGUPjh;A_i8r5af5JYK+#Q_H=5FpuwFCq@7<yMQ;g2EZL(dKXuIZkCdL>j~Jverp3(j1j{o(OG{a^zd)gv(Ke&qOCSXD?%`<O;0J~C;HDzI?0<AuUtY`_)}3CEJ8(SL5LAuG`T6r<|Qw;_Ox3{z(rDMz^3w5C|V!_S-j^svm{M|~#nu*A)f_hE?H!mRG|z?50B9u%C=yHB~<aGG5kXWlK_;19;HE2GbBG3vw|v9HC6y&iAeZIn)7RB*5;)xT*~n@?_2z`a5E&Sp7-K6NjoCz2N^N{nQY3Y?IH{Ql9hy8Bo5lW!C@Sz=i@)Y_`D#fssQ6{WJf_fEXdsSg&T3KpnVF0UA7rOdR5nKxVf5uscc%86P|SHS#{X$CB+5@iMMJ!WwH%(!6e8}NLGOM;tRH+FmQbfRu)%KqKrig}YF!}X}YBu~dhzBxJC=eFx<cE>0~YR}9D4<)P?Y9s5)s2L=ck(2cHqGCqB43}GA+gDWUTrsgzbNA*}wjx@CZDeSvuXsSAP~+Pv&E8k78wzKbQV3uqSm|bk<|l@PYS(Xn%-<*umOXHZw|`#Y_C-B3J^qo&YaUa3M%e|4dB$)1>wZHA95kunrBsH0D54ewTYM>!6l{@);m3O-e$0@P)EI2D$dDB%0Rw_%cxuWMM|`&nKRF%LFxx63F?FRiS&RQ5R&7{A&rS<G{{_yDl5V2)r$T)Mh(zP3zc4vbS2?f9<Z|9!N2<~?&wwCPtZJO;y|}!U!kxlw2(2yF9zrcO|AgGxi9ZNQ4DO3m{#FoiylSxV&4vh4l2HpVhofg`!~$c(;L7Yx)PB*kLRk#?xjl)nEdk%hoSzGT$0*16S$i2$af(We7Zc2~rhNPND(3}Z#KRjA{78yQeyOH3`Bku(-w=OTtY-<bZxJ<_#BjZGcZ`5e2MMS&(Y{|ZN=v{dUVjo42sAtVen?^oaBL@tPN6|ClEEk|$!p@Os%s;suym$s>BjJV=Jay7CShc3a7kOVXXM(SV!^;zX^;|>kn8%+TPTnd3@_^)+l6M5sdDfW?IYPzPC3i_cb>2%qOJj+0jqp)!3s1VpvQ_A_SxOUEN4if4q3HDf&onp2P09}k0?5jUBM(uIU_V^FykS3+7o{rI{`D&!F+y)upUfxv-BP6%6jFyh*cON@pvp-Fp`<g1oKYVzaxb8nB?tj(l>`Xxz;({Zm)SoD$wUVnhxwFblnP?Ti2(S|49i$_zOy*z2g?kY|<cU-9A_nInZCoyE(iS>HQ_iCIw<<*p({BKK*kEyKb`S=rdvJM^u@b0&;M!B}o?WQA2MC4FLWsAu1^0z;TmF)7C!@;}Ywcf$ISLw;X9WL3L|)?fAkEi)M}0**aDGQjgz2bWlnXTxvm!{uQ^hNCOPL47GH@ut5_<$R4MZ25jqxdZtJjw+kJ+#KjkCXt$O6`v#BUsGpAXH}EATzcM;eH-)tNSslc)&wB{4s!<?k7S<Uz8V_J5cw`~}4SEDXNoB@Qzz`xqocZ7rFAC+e4?gE+Rc^0WZsFWQG{9!%Asz?Dr5F%DPJY-F4)AGhCPH!>9DZZUccWAgMTDv2{|e^y+EIc>I)CSk9fcgM|2XKrO_z&T(H3eL9aavHyKSa@Z~pB8nS5qVgo2Hu4RAd2xeNYBMuL3=uTcWqcw~G5s9u7)Y=3%6t-e_M)lFB;zr8)VTrdICmr(1k^%*YmtK&9A<&9BebYl+=Tbu!^+WmyB&>jv{9J~tPP)~{QgmsbdfF&@Cye|>0ACRU*EIvgU;dVz$<jp|@4c`ERp8#$}1$RdRDr{s&SsN!LgyTIzPy?grFd?c#0a40yS7aqA4Lr*C_eZq;FdLQ?I@hGv>Q;J4OSA2*DE7N%3`$3mxkfO2)DnY~2P`$5ivm(VxCCpon79t?RB>JL!9S8ZE`9zpa6n<>gaDd$mCD4w|A^gZ^|i2Wa?fGKu3IyZhlsmr;|HJc=-xB>rfJOsa-`&1!e$kvt`Q@BbtX)yi5SVQ{OjSDl}iX%+pd%*?!|wsueWt~Oz}Uxz4egx<omCl>W?|e-OIR<!sA8lQHDj*_C++V_JfYMACdtrPi*|%eyubO_bIWkt6z;azx>y+HxseFZeJBCaj||g^$bpWWzGFN;Ik<s2;CVgw*Y<=n9#uY4HWSyA{s=Lpff@7F!Qe{8U&EN39XxSIzq!sfFJ@drhZ$9C!qXTpSgsAWxYybA_AS6$s6VElOr>}2m-QYxP4&d>2?Rjvia`xGxMn=Npy5woE$PRJ@yJo+2;7{LM$bH9ERlrc&!3GZv8C27>8O?5MQBeg7GALp<&r&7mu}Mv8HwL@?;Vx^*7HJQUI}HtKX``cf9|BxqT;Iz&>rcBKt?|A%xX{iF2-cw6qZeRsl}@#1Pd}M5hp?pK3Fx5xi)C739(`HKqmGM(nv9S~KQEAZt5GI{26yMULeNn(hU}qb{*1v*TlB)oJ_Cs$ou>w#+`zWdBYYjYJct*NT=QXgqX2a(dS^tEBd4t0epfR|&FhAznVPu%w~l>yAL{N~!{dD@%A+*}RQcg1-W{A^_b+Iuv&r?768WGyw1KbxAJy>c}OLwe|x{<PY$tc>sS9qw&phRv4JFr%QH(i?8ua(QWUTg5dcTd?*{e>XX=l-xN2C85HEmKv<xN_4$)HveHFdk^H4hdyma#pH*VcY+NOA#cIqqSI8h&`)3T*?M+s&p8lv&Qdu8zD~4_L#}d_t><KH|Q)q2C9qU!hak)OppyS#~Und6aRhMi^M2BG#IJven$_ZBLsQreKLSq$KbC=hW_5rpula>dqbqYdrTJqFQjBa>A9n7o}lFPm+0-+M(Cef?&g>rO@0fun;P1T_BQ7ta{t>+9`ylqZ^Uq3O&OO@gNocn*Tw)JQv(5!Q01G3|ocfuqQh)kIK+d?l$YWA!wg-A%F8cC@6AylQ5fgn7%a4Vib$w_=odSVV})Yg#$3GMPx6&WRw0@edG9dmEQb+}>EfE@M-Wmo}<JIF{kejuJ^Q-iB?G&;Wil;kxQJ%a_T)(KHj+Uv&Xgt8yw_BbJa1gL#>4#T?Ah_R60eCKpz0EoRSMa6CCUBJWU(f@qdbFRgH5G1C|l&w7J31B7XAPK~4nza(Hc<RBYRP6rZoVMT#w51<n;NBsGntuSJ`^VWu$U)WXhLp4K>FajXK837+UQW4Ix!NBL;txsHZvxfo;uqpHwJqq5Y>z8hf3nLh#St7I-@+kzpB^(NMv_w`*?U|6`H>~DgC4||gzPQOF^|!eo-F-`mySu#q-Vsuk%n4HjhRUR2&p;9I1UB^0J+CYp7hNUn;ZP!`y~Cdf(H(bL6@uoneX7iq5FzuVivC65KkVRy;~f^NM&_NTLd3Yssn+2XPw<?p?}z;Z1}LY)zD42XZJV4dEi);oewUn)ExIryUy)nEnFAmHw`I?cW>c~#*9Q0sAeicyASX~sZEdVhpyxsxr=2(P)%j|BI6+pjWP=0mD4>&Dg|Q=isM46=4Esj>Hz(ngD1*_Uf~IhB2giq!;Fr}45x-o`3Lvp{Zu}rM-MU8&tGf#to+;8ncjy|%*|+cGTgV|V*;OsFSgNGsSS<8*@}3P=ksK8p>x-G3(?d`Ky74X{t#qdQ=2GRg${9&$KUvt9&i^>G}D(M70Baibc$$v9QGqu8jT+w<a)X7iHokcIvK%G#bo}F^u&Z5pni{eNn?t5XPMuq5qTl@>)wmTHu}z+&O~tN$P9peJd>!K7M%zO>7YwUM*b;8s7j9&Iu-dzR5jfUqCL*{+tNA=X7FytozlH4AbnP-_U~)H$-W|^f5`;>LEjw7LHwN|)8DEy2QTxrC<N%FS+`=y;jtKUZ2QS@2jlgX#OnXb;QlJQ|I&o|9TO0}JJS%f)H5;_MFK-yn|Kci<X8kUfr97JxONs(J41#2a^(H_sn>xhFjtR`S2`V8{U+3*%+eV*r%uqsZi<+!pwqJiVx->UTUZ<hW3}FrGZG_lgt;>;m>ls2Dfs4Ka$ERI^*z~k_mIuK-;tcLv=?-vMp)XBq&09Nc$%@sQdMY9I7zoNF)d4%9b*+L*;<`ll}0PwF*l>eU;>QD1_aek)bX?-w)fw?Pg1mFAK2G?)lK7fKX{>^v1Hs>SHXX|j`aQdG0&ym*%XMgON}R2##!HQH1xs`)TW6ZEA_uzvx7}z>PF<wil!d3nq=JUrx>rI%Nq`otl#HSwd*Pz=~aUK5Ifowy}&@cQ1C|?!O8l~ILyr6)X5gNO6U%Z&eDxqWbo-yLbtAqpf=oH`^r;g$)KSZF>wd5)f-%&c#yv>k8u;fLJi2Dq%t_5>JHgVGqM%_9}d&XR+dk*pR2UklLcY%L0LYfws213hNq_i&80G%fN|f_ThbH7>|DP=my4i7IP<90WDKu%`-E*p;?zLSl3(LM&=a3VMlm|exMhj7Jj;qyk!xp(i-ox2!?!_CyTMR04AN?Y<g4cf4`Jl{l-H0&(k_r$A4u0C1@#-$KM{zl=KLTE%ywK;EpKaPMU$Rt28r89nVaa8;LB@Y=p?1cd!cV$G%=xl{@!4YxjW}Im?1``)_4C)D!nU%k<gI539f4_;M%JE=7mLQ*%VcF0hPiuM9^SIvV9sSCUEc2FHJtTplOuj5!1Eu5;M`q?eR#b>#{;QUcI0mVKRqPS0i)ZOt2e@1K^=K&@-e*A%*~HVT&+OY%831S{{RGC1g&TB$8u?pAZ(g#Vrox{lwX1T%YiBiN$p|euCqt2$oh?M^&@Lf_jectYeYr<$s)-i)S3hr;sNPubXflmOZT2J-9Pk0WS{yr6a?}ihj{rW9JvFSa+OF^U6r0u4?H7%wi$ad`P%~!oUJ%>qCcnvD7%`4)wF?FQjXXXd3pPeBjyXhMrInbIs__9Q_AL6CRH|e|OnvabFip%@Ko(T9+JwwG>%)Z};fq@KK)9^BtH1<sL<<qzAO>ULS&q=$@Ohs<Kl)HhV@#c76?-9ah;3c%vVCp>PHhm$aaJd+BeT%Gg?NU2uv7NT&|go)dMzhL%c)WdsfgfZQ=eC*WaIWlZN&4da?Lw^Vd{X07Od<5tD<3lzP~D{^M%QVc|v3JdRzq3gw*`URdpU;)fgLf$NnSQ~R64}jA`DS<1#gHfDQ2%qFv)2yX!XtY0EHoSk*5Zl#o$%Jr^BwPY%Vue|Ng7X%4jqq^SsG?2!el~Z-ikF~|yr{e6@mNc<mTBojt_>iIH4e$ibVmwMuxt*ar$mjEUS{dWZ|fBDLZ^t!h@gFb6hM7tjArbBai}e_%sCq6u?)xqv3p`2aG5z@+i|?32bl;WUr64)ufA10SUWnk+7!q618NFe+Ig?z5V^2~k_`QVi&6C)jLKK!POp%x_hk0c5wthwjeva@?X_CDK39epWN-a%FCFwD>;FyFQY`N!+%2}NUGL|;1?L30q4%O9Du=%8F*{e2@(an+RIR5K=Hlh7-?i*n(FImbsI)u&%TL0o{~WmA1WJ4yn;;E#FpH+s7aCTO3A0kcaZZlHfmtGKJ)ICE!%hVrm8K$qmfQbU9AH&Z0N2R`SE7@T?Vn88kGm@e!}fD0(W*jiSNy?zCz4<nsV$B8QPZ2Qm}L?iOh5`h%Nf#VbK;#5us3v?)O}ZwF%-H990hTcX^TL%&(k?yQN|Ue{PhCnxPq7`=Xww1U>x56Z`o-Iu{Gt-*CXLRg2ZrLv~ARF<Uupz-uIY{Q}y%?0O}s6&P81?%4L|D%ac(XDzg^uRwIl?PwGGu(lPnEeLW^2rjJ`4Klo5kE&l>37n{~2uLx5@vUR`wZp$i|mo46*Fy)EMw|!Wtb1m>)%XdqzQ1V7ip|TdpCz3JZulv4M;B!=7nH}mMv72ZvDH|k+$$@mtItKc1aTrl-x#X2gJWOdx!pr@Pi>AEykII$VJ0>1@!Ov2EIqQG*M0+{NB(>!5;UwJ|t`6w?X(1EorPQ)SP0{XR(5vp48x|;?BVzb(+}#!f(E?xhT-z8$L7A!Rzk2L3AlCTU`a!nZ$_qSC|4OQDp<_{tY0_wTK;BwCS?~)5Z=@6#p_8{|=Eh>uEDhg<2{*?}U*zCr_+cmO=J{ku{fSQ?*#S+=5W7VJYK}#9sfX(J`vc8;I34kk91cKB0s6roLw>83Bs*{3wolP7iK-&t<z6vIZXvSckR9Bj{6VgeksErT`7S!Ass=s7i&y4Mufz56_(Kf`%{?;@;1cSX0~#IPK|P;=W2a{paGsN#4ZhqTi8G!9wXlVWQVx5hP<|azm`S47Q|&%b(5jG&$|-XtWjm#{f^sAdYMqX>4ho~3HxYe>PIZ)HPY?q3D$1NK2cu_JK*_;+4xb4aJi@0cge18oyQfxL2Gj#*T^b5E88GzWWS;Fib?!&sww@gRAqd>YC?O&gyph)5@qf#%m$DvbgM1{d3JZ1gAXCUa^y=SQcW}|Ej%sggMUH_^F~g|h6F8h(RGT3W^P9mGsq$pPi+;|CEt40Tvoh5NWsZeBAS?LVTcKW(@`4$j<|e;|nVHlhlQCFXq^lpsN?j%%_Q|RsdVy5DsgS%hV4>h=*z1zVW@D+gts<kP8FPn`O}nN&_=kay3o)b#jUcK=mex=aSgBKl9!Xnul&qS4*Nk#(Ht9^J(DN6RGvdun*uO$a8=@F`-@jBFbSylq{Rk(4SWAs(N~InLJ&!%|SfxX_FD!B|>Gc1)fkD7xcffYgy1>SN(D5x{V5Po1FWA%1ticjZiuoc3h<}4hVN$Xtc~+YpWzA%&%;rYIV6g#!lUJG=`?|R|YZms|Nn7p*<Q`OOB~mRfy(2fZHWOn{tF@aiQyi{oh?mX)d>4@***T6_z*k!1Tt1$=y+tcx?4;R_gNTq!w4`LP1bVJ*P)q3!mK_DUWL|IbAPCFO4@$G=+W#vq=<0K`1&6@;+_%<k8=AI6Krp&-WGbz09#^{n7TWjxsvj-NNOu!mreq^#aX-gT+YKx;T{KS~IFvx1X8TQ+%LbaF4C=k|lCoudG?Dur!^X!-`3&Ps87B*_PfQ}^b6qeybvS4wt9KP7pF!@?wPnUK7kwsoi|WcP?6XW{-Lr%%FMG!w8QPfA675ETYd_e|k2QA{B;dJ@c6#Rr@h3eItlvsj*mWJmUX!6<{9b5v&M%0`Lbee2n%=bz!NbA_u<|32xDby!Co}S!Ukbq>4eX2`@%QFJfn*#6hcX=S%>}w^G?bm%@(ASLxd1!#Jl=VDOrqVBa31Qbeo>ARYs&k>YbDrNAB1BVQvrPSi5(s974B1|y^D*uQLKNFq-|Q=vsVvePAAMS#K0;&oll?JVVrAluPHd(d6H95Bh6qPU>4TJ%UOS!;phGs{{tezIz(WCAFUIhK)GRM**ENvygmw~#a!ppobmi=Z&E>h<tvb{c$R*}c_u$=)NUq1l-zm&ELtr%(`Z@@Eri#RL@}*869ln8;Z!&!6(BFcIpmmS0sxm>xWbitXsF}b8+PB=<%28^|2Yj4n#@n9{S*WQz7cDF-`Z1c-sr2y*b+MH8Y*wpU=tp*5AjhBO>cpm<$+O7Ck607jZSGT2y$6qpI(<I$0VlNY|0J~EoV*+TZEfdaVInp^~4D@u9pS9?lT8Yxj%i2$5yLkpgi$F=CKyQpzYm#5h_c-=PtIja6txN1@u6GZB&FICl10HMqHOIac}wZC0AWM7pUyT!2zVsnfi8Lvh3B$O@<xfGGZ<5*F0}%%OM<83sgD0hXj<Aq$(22z=~?+FMx$%UX@ffHQOkzgqN+$N|vg{8ipUB`K^ihd89s;g55&p9-6Jv+<mZc18DT!ndPqvz*qTEi-SE()PRsETnzDzR0yO_ktGM>jn702M=1Y#4fMv4cDo2q7d~2U{pBUZxY%|Pf);$C0BV%t4=2Y!I5=4<Nef)f8z0G*rfiR9CGQyul$c{eIdvJd$UHPXwsQWe!4RSh81lz*KISToxhr9bgK^jDOXR&v#LPsPF@aiD<tpo9(rOFd-mLA$m&x+JB!BtigW3G(yb5%V!z`v$PTwL^#7Y0J8#FKrK<uq*k#eG&<p}wor};7`emw-^wEXueCQzo-afP#U_$Y;1Y56{gdSQN!>3|_MAsZ5LeHZ+n1&r~rymIOrY1`yTVHaLoq%ZLsDt+*N?1dYL-Kory)68bVdqJf<upCsyLp+OZa=w>G<!{7KDJoPlk{pnUG4iD%FO>>(ejKonNsk!4Auciq8R`A6rGom&ur}g%_)<VACv2c%l@Y(UMFIh(r#qriS#h@pCVvQq)aovfic8CakU51^nNoZ(Niy3g60lfR7jj%W83N((;yN9I>boll2c)~e6c_%Py|ZEV+t3CakIVjsLnNTL{l;?AOVLM{t6%vo3qq-jCDi~!KqTJfylHG`jfR!2wGkS$n>o|`i5Zd}ecx(&b=;dZ^L$3LHQa?)cCESi#Xs5X06Qq$Y$DeWsmS)79Xc#|>55BV$IHuv1Oq+QO7IV0$OJ&%S&d~t37USC?Xz5i=mRC~s4~0LnE)!$dzsT09sMr(Wf2#&Jk5&yf?3^5y*s*aO6jd~81pHGA`%k;_5}4Qfqy>Gfav)>z@AJturx$p@<|XlmO`hRRFeW{m*pEdF$h`}?5I5M{)!bJBKJ60OMSFKEk|~6qV+`BH0D4jZ;yndR^M1<P~d>g=WcG>Tjw?|1@!che5=Xvp%z<SDs6=tTZX5_r`y;opV|?cHqZ9njzRAKfbYW5Uv*j!H-&YM03h~tu`u1PjOvi69f`Y>QCAB*fr1+vxVpT6^;<fmD~xTxVR@Gc;_y&V@A?Fe&xgCJVbh*}A<-mscR-0TuItasP%s+9Vqj@06P!L21{tmWA;Q2;s@F&=(L#eIrR?rSklL#uj<Z8>Fq(Lc4eV;1jsvT`S8fyg{cXNoqfO@I6wr+A1Bzhi(5@6YD#DWMSRergAxQS|9x8Z}xm!C;?iKa&4cNG;M_(E;`-2~6{(48CE`d)`>O9Q**@MUoM(D9T%--AVQ$$M$I0vXFMmtTSeF_4j)FS`6ywpuJXOGu^(q1V;L(S1ty+@P@7+~ciCbL13K^B}1nE68En{*B704fX|CN_PJi!|ui`^SImC@HVOrT<EXy&mNQYdWtZ68Kw1CBU86*Nf1AS<>KPR%|>1Sf$LDv&iDodT3a1AI&CG)WfM(3OVTw67qHn+_T)+kz79VAJvY^I!e;1wRX#*S2nu@x?UC-t=-GVNg`WWlgP#Lxi<hFWOeLp3IQ=Cb1rVryUr%{2^pX3ScuA!nE3%tx5^p9_jRut;is~lRfs_pHgKGIpt<fG9}7YN!D!-P6%S`|UCt*Crlt$d*@w=#)fWL=7E*_7tXVclmhRx9lP*YH4Ho?$tLW4XL3(nBAgY1)4~=dX(W62flHUePRYanU`mxPP8ssZ!0VdB3Ic=_Au~xwzH%Le`^&t8<3iXb2uP_Ez3>=aSf132bw;dbWLRl?hQucN=zW--ig}~UVS_dBmLv~ITl1`ax{T>PWfjDt3fK2Gmv&&HE2pn{$<ZYyWgPoJD#X@EFt|DojV(t!Dbgr@r0b<(A+Z(GLUYO*pX<z{PyaQ}Li2CU73Om6eCV>11z9)P;#Xj>CF8?b__R~di>{8~=ipdy?YSgmX5_RYB#WPqDIL%EF!6A4Bg{O}>iqpwL$b6o@C&S&DO-DHb4I16cINNft;}ignrjuRTC`|%3L}aTFLHRH_5^mom)Yz)(njILYLLNznWO5kc_CY6_m!OqNdBy=3Ns0(*B)zfIzxzORj3_d_4LJ3cuPf$`Y&;sPnTEFoOrb&iYGqgW#7p4|L4^DFEkL*#0r|VaCqCd(d`p{%8QoQ9yo_e|AmY-1me7)oD<h++ayDl|^{u8SKsfF8S;r22psOBtKrhZ)9R9205^T`3TK(jMvuZO8>BaI#Vfz;k$amcSNgIOBV^hy&%`R6FSd<z`t`t<P4;LBpgH+?*I6_Tsy`xx8+QtM^S6DzSp;1XA-;8!vOB6bZv!H%O*hDj;_mQFiX9f`;UUK2n<7$Q@w83%01&-EEw*d011CtSlX!@BKH^QagYCUE6?_QMfQbYTRv<5q>y{1+VBdWS6t@hR>&y~rk0}c^379E-RpGW{>mPM6rj(#-FgmdiIgjpmhx`&6aVVBq<p`q^P5P`NB3hfa$d|Se_!lp=4>J+)@(z?8@(!X!_Bog^J+}zIP8Q1mJ%0}`vHAzStnXG^|eFn;33lAi6|NaMdO9sV~^lg$N(pB~0@Sq%H0Ez&xO)885zDT`_x#*zWs$nFESMBC~=u=j4tI!xv;|WvipGYH$5Rn_80o)RGtBF}(x%0Mz3e3$D_a&<WRMKWPLiM9Wm#P#DQJ<%9*GjO(t~gs*QTsJPOM3aXB41}Z?BS0KfpYb&+=1d;9_?!V9uXC7)lY>#Bngz-Ln(Wt(Q7_mnb@-Hhwm;0N=o*j<sQ6TRPMR4UNA0_ZVTd_h&<dItP@Njd~uxRQGp4F0X9Zo0R0o83w$y?PY;lJ>8<k(a6mA#he~vR_*Ke*WakAs@gqSbMwMB};WKFk0m-(sMTAB9Gn|cdahID&j%ft7en-tx7A;z&Jg;gW0(=I8&Yf8+_5q8V>eurcCAmN)h1mcl$xK;B-w3&&tEVKLnTm7#QXxqk<-!(URO2&>s*Y0fUI^YJ@lVH6AqRA{0jj*1AVC0+I34`2Bi8*M>o@f>IKv&ualKq(AKb}!tblz0%>kL~0~?wv)*sIi5uw%6vrH+alv2`{E3KicWF`F{{f83Z0RsXV0?{+m#q>O>9KJTpjdE+af|<(dPJB<)+#oZ_ELUHubu;VfuYP37R0p?jpOrRcj29zsuHUV4S$f{pJi0S~sGQXBYFyJKoF-i!LP7<C3Bju!#@+N}##5=~k<9}q52c<>Z#;SHEDKyXE*q-ET3~gkv+neL<}}@=g%a<_=S+`hX`;$prKi5-<5GSBk$ScK&1VK_9OtNt{u(DT&8!DCH`{LO#wM=FGs*HjVD>Tr#IOaW&LU*NfLIVvC+bmc4SU{`n$LKcgPXtGa^+vM@-%5~m9t%Lrkcr4X6L0wS8mi==zR(WE+7g>9=*r&x|)+5%_*=}$1l}hvo$CgtmAtwK1U6Kd9+;OXEL^otu;!@mqHEXbaHP`<$p8-krW^>sZj-Y(l0I9I(u}}&EK%ZQkD!uaXCd%;`6_9#ozG|OTLw~qp&7o-{Y%qt*fmRHf`4Ey#L0PskYG#GX7Pnk%9voZ^LbtzC4dRoegWqii(@w_8DZCw4g#@J}k*B%z8seAv_z-=D%&EvrO+zWzWrnwwmqcag$w#vs5n}n2naq*|+rGG)=#=TjbyZWGSgiBt;)YoC^+-rqaDyW4gZ724(f;Il7D(C3_4d%j7I=t1&5S1t*+vFZbf&OU4hK0HA|r;6ub>YweibE?&2ljTNO6&m7P7R(-^W2o*#DgkS;%C-6k2YhLX=gqh|tt_7?)6)U#@^fkU-C%0PVMBQ?FqUR=qp@1lx^#syjA-SZa77)va2!=b=frH4UL<hw|O&l;JZly#*V%ic1cu>e|U46Cxw_uQG7wIk*l*rjxV@p{~OiW0o4k9qEq9m2b23#g0t7O#zqz@~UWdn0M#V=X33Q7ryM2QqDl;uK#1O^d9sltS0dre5B5)x&pur4H%i3pNaGEvUa!sMD-lqkoH_;AyDcFUKpMN6}ZWRV~*ro;%2NJL2GGQ3C}Or>-IVH_NxD8vQ`Nqlj2f|*SY-9%z}cz8Ha0Wl*iE(=_iBjbohQ2eu3g-SI`5~nI5r559092~ktvhzkZA`I7y#A+2JBHl?)(c*)`C8SMhF~+l7nlN6d?bv+I{LHC;$()YudRJ@9-g&8Zub7n0riv3{S4K<}yS}Qb&XuSi9#v+|-bOpP)Hm`ADx1yB6i+cxWPx0kTc<L^R}3@!tT!=mif%z}&M*^mNv!eoCb@N-mov6X3%TQLJ)F(!W~Au4%Eaw2eiUM@s!F|@)6sNVf77{?cWNVE+fFuS{>(W}PpKA6G+icEls}nhOF442_hY5EXgM3(Q|Ytanv4q#=rf6gCT>K=tD2mR^YfT4el~W0$MbIciPxI?vwmCkX3L$+x(^kVy=sox#6j7TjkV2k9iH^_ha7SHl=a6jv|Ok4i!(R}crr9JqP=L0G8q?}%G4pl=RyXQ(a{*e33Dt&9i~MBYqI!=q7|*FqADTENi<QS3ptrEghiAJ<)+E9d|8I+W=lz^0Tg{QL;wr``f!L2=wzT&Kwx@cE0`#uP*ewH1G`oPQ5NJr{bP-l0YEs3!e-pq-rXtd%x9lV^-2d~ovPL>&M=Dv1PO?*IA&~t5z$PSh{(vuT9k<K+M?lM<CiZ3VvS_@St0J?hP4zBi&7(!g^~<IXNf>Iv_fK_!eWEsu+ib6HKr}nGBIh+Dg>}tEao8@KUyBRWtk`z7O4>HQ0qgfjDtuR3U6ZAG<8@g7vix(JUT=uAs!s~K*xyHu|_N%i-jx}5{d9o6cQ1ViR43Lo6@q8Z(#*vE1s#`&N3^T_0>`0hz}7;`G~33E06Q!c_j<2YVS2%sWD7lhT14pa+GY9nLV@Zh5Jh(jac+qwohKFVL~WImTHWyjGGw~vLR~wu2EPPa~a|v|9XGBSNSicm&VHo<}M>rx`HesYMG!|++~3f3sGcHT$02Dl0g9yG6Jd)0SFVE*g#vinQtW$MA#9SeYQ*Mve}6fYl2;=hb!HF%iiq})(8>=DU@JA6p5L3$hQ4czisbc=l(alI%ACv_<(lvtl9sp4Us<^eKS88_yF-F=R*JpbTPnjveUYKRhjv3f8Bki{^o9oiAl&vcZ)Ke3=El1hYp{N-Zaj0`@ZXT@7|in(sLo=U|eKiWO6;YoNmv|rH%^~SNoOh&zqg;T*99V5%Yd76p+ExB%iMI?8ZFB_W6w0xxuj!+Rhv|4KkX{YQ~%2*}d`C+jEt*zJBO>>xLZ+8I4UYe}^~s`n$h*WA4+&uMz!gl=0EXfG!Hq@Y!Ui)BNzbwf4HUyZJa<s>jENkdP;8WG-Mt7%nh296lTg;{pWAAizZj)Y150D0Pw?&gM70+RAI1&b^BHy!iK)!v5idhqsJ&BmoK?3>^WME&|vDf&c*{>*IuSa@dNf-<ynys@O}tAKO3G9q}`_^|L?ociz^Pnd$%RiPxF8A38c3FhOjg-f$xSXh0gG_C%*qMgbhqCqvuIef877_wM`S=C9b<t$Ez;TkFi@|F)S<bJ#h%>8fUTpR-nFKJ8W6O!OO!WSy<S!})MFWZ;0ITWUA%%>HKFbzf|4KU>=)KWjJQ_oJkl$LqhTjgxg>H63(*_r;pN-w^_0KcoR2jHp4c5gpqM0SNejG8&naS*$dbER9zLKms#i02~^SNJ9deM9-o;?>^|)>Y~z{H1w0A?5hB(WNC6;3OIA{?E#xnO>IXj(rxAG&`+v5anVX%kVUGJlqsTE`2OH*0v*d+0T*snmnYfdUg;4*SFG&auXWhOU~!((E1y~6lg7yi(0(BTwyg}eNs`d;?n)fv?;{8ha@oTPJOKyYA9USnp_@3K9Mq+u)9l4^k#bvM;8bR0VKqhy%=QC-+7*ruFnbOcxw-&unPS7`s?n50Q=3+-tbqlz&^q68bFwOVuPgzE>~c^p7xV&GzUHzm7p(|gsvfqrA6Y~4qYCu`gl_8}u0JTc44fArJwS!H#@qs8{l1KBW{^@u#4jMSAyNmq7EnMyFVflyBNg_d5_RICdhuAZ#;ITIB~$K8>jJdrszXx3qS}-WC^}T9h?S&AjHUw<3nIH-X>w(ZSH*8RwTL`@yh=|Ir^%UD4O2kV*NJZa+b6=BVZBPg?VYe)8jp6!fF$^6R1cd;=B$cEjI9?@&fc!y|8ppLJ@Jhoe}re3{0*gk8TEjSd=jE3+`EK|c^6XoE5LqfBg)}Df_(_+R;Wi0=X!9$`4&qmyBoY;RbLIsYhR1?;ehmlSS)2ff(P>r>k|06@M=c*N-6G&f)ubw6$2Ut^<S~f^d5kP@GwQ#bLz*G-~`G}!4P>Zz(NEUBMt?aoQBdu3cFaf*2ms^l?m^NB&@K3M|7GXkc%DyN?0^I_RM%*;vlGXh#cS85O4INoaO$&56Q<bI#KO-m6KUj4fk<-;~H=hsBEIGT-;5gF+v=Vc`I#%-8?*d0P8g>NRF003v52I2JfDqGnJgoG6Rb*+u!@0+#l_p^pIK4j&{c=834gpW5VzJ;%R<w_4QIZm7teGJc$1FFq`a{WEZxl1e7wLjyOkH6tloE4&Cn-_Dr)8A;bNoCisfCXsfsjDMsVrZC4i|<-<=`Hmx~ixRnHlN-E?zB)E00G0z#oJE%GLLgYIzQ*u#H#J9YK2v}R!(g19ZNs&>1RuG?xYrBl@yV@B%YlHhY#i9>$V^DtnWQ|oDPNSTfCX(t^&`AM)bRAvfzeyQn)Jrrx>^AZPjS^%)S;$G9AhGP0*FDX#mffWJ=@RuqUG5#=2N=kj=*K&;JHp5<h4|%Mz4q)yWEi|WD=_heVN(D#C9J#IB~O8Pip)0dZXZKL!hUvlye;6@Ghi)6H1rECE1E8@4A?-Ph2^Ahcgn{MT<&P<F4$v({MjOkplH$Ms__0bF(Jb@N_j7u5s;rW2l7^y^SO+Q$3Wtk6k?EOJd^Y8+!lq>#J?VRgo(r>L}U+5#Q8zsO;vV%3~x*&@M-4rRH{YbH)o*O6U`QQ4&nEXz8T(Ld+lzaGDvXltst#pd43+R$a-&bnAImRkeomsQu>`7<>~ycctHq$k%t?`ZR85T=UT`XTLf&pQ}TXiGc{7sfZj6rgBd8LikQS*L#8H;ffZ<;YP}K*yMy4JITo0~yQmpvU4cj;!U-dfMJ>nw26OJ`Xlom`By2;_&8Lfno0<GAPSO6GW*eOxhu6^zZuA5+ZNj-Tf9d91UGcEDqY7>^H$FRkDWTFIes(U0J93W|6Yx@<XLy9{a)qA#{|GFz;VZSiSI$t`lMSa>D*&{5iTm3W68rppf@cvMgD!4MAWYP-EjDeEY19^RQA*fPnntkA(QK`@bMInZ$cR!k7i5S-zk)AgJI>xmu@|3OI7MozFz8Tn(4gC+vOs9C=OTTToWaKtb)OlqZXTYv?@gKkpNnd<-s#Tj?2IbQ-3{oHbWpClam)2CqQ^HR%+RFCFEQDJuGjWj%RHFj-(n;ZkQIEA8*J~?w$y5F+ndLj4OGX_li#5aN)ys%N5%6o0O*;&@=|VXO~^zO3<AP7h4qG`x79Kovic=KOBHOIIc=7&=;GCl;A@*m9@Ap)hr#pxfp|c#A;h4VS#?}+a*eitd>)O*2H!f)0h^m!A{Pb`(hag6hMVr_@Uz5JlAs$Q#<5QwAQn3zHIC%#Fbpae783C!u*2G2H9^+AUs5<NCznNEu5Q=cWEVmdR{KC^=JX1#xYe<RJ}?usG(bTNKhde24*Zfa{QCkTB|aPS*5Im+E^<<xHnrUoW%>^QuUKE4cM&oToVCG~w5+az2m3{?5|OyGgvFipUkPOBEOG#cHYw7IB5qs&jg8|p(pRUEJH$@W1k&Tx6{jSSjh@KMY<-{=aB=Wh`gvEE(Jl>x<CsLuk$~xA@lSlmJ_vOgU3aC$1TWX~#$k+#9JwpkWFj5dmRuHNv?(ib_;iQN>BZ;QaYsFrzbe59+6Yko<szZmltUS*MC=ne<dd#Dx)epAl1wqjcIbDk%G+?pbjUfwpMDZKw?{NMwyRLIGwD}wqR7g)4mJFGt~9{mF-a{-R2FC{&2lo3n!Kjr`42gaD=e7$EZHy0!crT}QIrI9K^KP2h2%r&NFQ%jQ@-t$A)2B6H8F&yNSIn{A=QFpz(dgoLt0^0fQ_Q5)3-t;!|8`~JQWL&hk_Q7XuQNV@kCTo&F#Jb9TXp8?|cefW)I)Sj~AX&aHpFiOq{}{&^m;sQ@7TwV_6i6i|90IGWY`_BaSkF3Yjb+gC7f4bpEUL^v$(M!4|pkC0tOF18lA@cE$Uv;P$8`uuG7JH;lGFgek$s;Ba85hsb==bs*LVsjHeham0vL=Dqk@zu?$fwM}l7G`f}hZmiH$4mr#99!r)kKG26q2Jlz!Z8i2m`K%U=Se*tQti2krfJJu!Auar|EFbv?j5+|=U<)kytjsmhYS^-!Ce{}*J4}hO#!VB0@w-lFP~H?-E)REG`&<;!Yz`~ziOyA&6=_Uo%!XM}y!YDwbKqY2W84IDNM<a}MqXWC*3l6x!?FB>mkvOvRMR#crgqCoge7|+-Fq1=p;WD@J|mO6y{oIyV+ARH2&15StiI%|RTGCh1r4*3M3O}nDPZHmKbd%c-BaZaxYU4Px>XLgRMm-mbYJp?vD*}w<X+cYU71)3M`-q#&>nPo?bOi+eK&R1t<FRlT89UQ>o)>ISqz=IWfuVOQ-+%AnG9>}CE*mx;@hBKxz=#Ww2VkIS@qV`5vmA}R)Q*Naekzx$8R7rJGZ~0QSA69ZZBnBhV%6y^CG?#R8j9LB({nkFj|K-9+km|Zj?plzD~HAfNcw@iSCyhY0gGws5WVPIx_a2X2z8+(JW~IvkqXgFTypm6;uP+Gz=2A6NAV&%~LpFD!3tP(q|1UU7UznWaMaUbr@it_VUh6bw6$S&$(~U%WW+;@kPFJpnOa_lP_IR2nPwD`K6_Otm{4O!aKUZK{_aigW?*|i$7BGFKQK|YD+|%``tUCP%!uaMJyew1&rM8(G#wrP)$#T{u$)dAe54@8-B{Q5S8W5;*2=x913%}vOTi+TWUXA;9I?I<ygbyg@_aMlxMux*h|ftNmbH_1HyAIA=l7^4+?--PId~j;Y9&i<gSIhvdaR3p7O>+V;5<FxF;u7Wdo9#MoUZW@;uq0?E(mP4Xxb9dkxS1ngg)5cY11H)H_Vj=q&b8&j;9e<~WthR2>SYG_5^-y;GI&?}csYlK;qDqiYBLsp*n;+zvM3M7<ijI~c}ymHCO*NnawY260`NzIhL(?fkNv3`{=Io4xYWc0#km7^W3}MSO8CEs$v7s=lVUYjmp^eZ;=%qOHY1$vzn=W-oSr7VaX01|8^Zfg6-NKrZsd$gtnBbG&0;WFD(6hko0=)Yl!cGg_URf(otN+|_OgNzpSode8`@1Egqy5^s8(wO(2mQ)Ij4utp!)(^}NhI?@?{?BjVZfBCue$UwO))+^?Q0<o@e%JyX&Un}~r<xt{I@@li#Aj)5bDI_oD5LX0~v+`eG>Df}?_KsIsfpnySGkBHzfQ5Dg0nG=t!nS9xk$C3Err48VT8kCa=T>ROs!%nyunJBd?L7m&z=hFaj1X8i4^iL2WkW~f4f-qNkyVW;w9Z>_*4d1d=u0fRNn8Vu0<7{B0l!%C#6YhghDqYK4J4%2F`sv3s)Q`F$|WSD!o1W^VI-f_>f_ly0m3{z7aVHB3ELDbrp}Tg$6|4=nb>!sA{uH6`5L@isS3=%YP$_U<WQ!?ApsD9jNWAblfw6T2;#--rc>}~OjMWEABV0Yz#lxZvC||lG)J+5Hc?}|ckp6*P<A1x;|lJ6(90R6fv>R-;mbvpXBnK;Ur6a-V9KrqKjlvmxw?RHI9O7nz$Hc|zIv)&JSE3g^0UBQn#gzgrrK?=aQ`rv78T{?eBw%k-HC8T%|fuf`?U&Jfv_NHKl=VHB~$Ypnm2Y+lv-^90z(baW4_2R_8?p51y{Us@dqBdw$T1>ix_LnN31-1&(d4kQk02d;R}x=g0?Bnb{B~Kb|ldBD<)J<Kl3C7^}`1tW=~?2Ewh>0P`M3;YEYC)8jfNUNoHF>Gc{zKLl4lAQjU=fAzuui%B4bJhY??A4K+x?cY!*YDQiH+u+`o|!U>E~te!W7dJ}~TPcN>V_1h*@GC{~IvxcLaxIm+a3|hXXHuU--|E$A^;AnMbZh0a-w^U6-di`Knet41EegWDet65qkeW&KmrfnRwLqxVs-R0V83{k)J^p?PJamTJB0svGP`!cR7?H3eEPYlF_`=#24!yyC$kSw+GeC``iDUdD+FSik{nx-7#us7=9bhu-p{fdZLYuX$2M8s9i&V?7WWowq=ZPJ>%m{%K4hcF37v7B6L4fDDf4)VZ&_AyFrF$!iivxj%1&_G=ir*H~*63#OKFK_x~VeGuZfc7}YFy0Yt(?^X5Ef!;3C&SUq^L6nZa|O<DannyK5)d$%xTcyDbp2RtP_^V)$ErW0jl)11S47c<%q^gmDxDZZhrK2+z#^57fWD@N5C5rT^aD2KOX*U9Ch_r=)&8T@&ZcV5V)V`=(3bxbH2viPL<k(tRcKRD`XW;1;~q5(4IP9?d#7NVjXCa~u~kUbqItXFXdRgwPx4-b=nG=`sARqSIUujZ66O&n{Sb6Rqv&a{E$BpLuS$GWIV!udiwNzMu^sw>t<FRYEM8@$*K*M7T&4dv2;;eM&^>s0Bc5!f8@j4Fo|dh%p<%&auJl$l(A2jmXp*libV4{r?`qO;s{<or=;ye=9B*RUvBBwBihzN$2y$|5{z;vRPqykqkt`l9kHa*fbY&7h=Q{+BqgDYG<SskV=s49xfs<b!>;w*D#M%T7TLoK4;H2P}H3El49yq>76dddm92SvbRDx4vCpfrdzYPoZCmxWj%-SQvAy?PsOx_6_^a`Y9S&4dA4EY0`N_ix3wi2GUv0-C$&6DU!Y?t!5@Cn=$=k`Ue_`T2^e_}92ogRrig8qfQj}&r)!AYTm5~O)4Uf8C?G+K~rMpHf@G|a-Jx;Cv`Lk%Owxh$$yk5wyKMF@a3nKl~nk?u+BA-NaWy)*Z&4#eEUd#sy;ODi<Alwt5jqZN6mp~?_@SPe<L4)NSJ5#W^C-f?VCpL;P+%RQSs*Z6L2W~(K3@e|pkYIhfF4mu0*@j*XI2O7TG8xht-`Brv>5<l?g&CusM*oVrKt<8t)YS%Ce*mtHAJJ{}OEDDH!E4Q}OUW^)uVg$D{Q<hdW#{ExOENbiECyiks#(;CCs$!#%;h*44(e15iwm6iQ_NX<j4Fq1RMK=bZYuyRPA4nVgOfX7QD~|$lc;%&sO5L~f2^$JV<Dal>C}&@>-IFDkI!>}BGqeGY2N3GRAEs4H<Itq2KxCWJ3*)lkylD9jgNsEYRfFj6kGk|h9|8Kr@~@&UdyLUolE^CYDg`rO&taOff*&7-jox*Q!nc@@mUQ%wbPXBlxp?Lm>v($@xYb1!InYuo9cdx|o{yS&ZzN#a@j&oR$^Uwh8i%t2yl(q?7PozcKp!1Q5+ER{*umRTYG_W-78?xe1uH@iSR$gQvO+-}S7C=@^rMDL((X%vC!B6xTUn>$F{r*fpHQySx_JDw#MI<x)6~T&Ua(}c$wKd&!aZ5spgN0c2yywhw5os-pcQlR-2`xZXY%;*L-y)02R=h*LL!=@f_2B1K|B^#9RdW|Wa9DQGLr{Q%orO@I8tD2evn{+a2s}j<(6<*CXvuT@BEU%3R&7^5Pql6m*HBhCPp9VUV`8Lpch;A2)~yau5}sXLc!9`HN92mGKc{8z4SE)r!Nj_zg@NFh;%GT!s!LJ8jJrA6j=usZvwM6IOvV?Ax7yQDuciAhK4l7`G?Bp*f$vk$%h^83h;xUyx`R0F0$}zJbg<TV_!wb;=ozMkX|fQG+qC?)74?CJac;#O$YR}DGH{_V{3i3i@QbgqIHW(=g25zTOQaCA2{iviiNkZa&qj<G0P$@g(hR=ZA4Be0C@&UO~W|=!dPqZ+@Wp+s-UlpgazY4HGUAZv9n2)RJzVhA8wl&2NTP2l4P-FYVVb7`(a?JjRJ@)Q>T1b_sd@xfK0=Sr=j!xLCY;FQlSATyf00NUJQ=sE-!$U`+gAklX7X#V$VpR1~=o4P2DMrdQ$#D6u)=R^Q#wupR{{_crV&aMS;kdBV#Yd2P9D&<xpw1_8_Ml-wY|NUa$8mYw>OEHqmbMPAxb8A*-K%3nS;72;Yv=n-MZUL0oM(=<I3n@-WW*Rv{0azstH79}vfJpT&z2|7nGX-Mx`We+sU!W%2re+8Of6`(WqkC7N)!PNy>L9<+I$%~16z-PNE3xB60F25ja;npICM`=}fl*u;&f&-42cSEFW!*z5lze-7Xy4^&e!0_IIeVXqw_V5gWu5W@vPl<lkiZAl>*)_?^)QSz-|8_vdQ=7pcgnU_GL*&R4sMm(rM-bNeXsI{IkJr{xQg+sam-}DttG67Ejr4lN0_OSP^Y_C+mVXUg|qI-}sKOoA;#ai-^NzPgNUo%2J!P&HjFgG`W>;X-uYf8QVa3=<8TObV!PzgqAr=Xzj8iUv{^0PV^tNEm=B-KMQ&lkwwdVFq&{^M5pT^@t-QVZ=9IVn`sV_(+!*`>ORRoF`_w4hYW*1K(%xm9C-c;+}p&`vbb0Pz4Na>+5=tI!Ay&^`qhbaw+r7=ERi4ajX>A&c!bn|VD>Jhh>#BT45mG?-6nQerT)M+kknC#P`jDvRZYrnoZ<j^^DbVlOflf)U})S6TbP#UhmTtr)G$H591e8&s(?tYoTp9Iv!&N&MZ(kVP>E+N5`+YX?YpGH!eh<J1;^Asnz)q?l6Jf#*%)29nQ|z6NVfSQ|-Kr!)_uGyMSOeJ2DB(n^0`L0HmEuNj>Ty!oy<od_8TD@>qC*S9!|5*|8?+?OlpO)Zg#b$AzbXLy+r8K;!Co3q2X#bE!_bQY0+WSFdTe5<LR2*@<7T=z2iM)cRI|0SV49SsUlX!uGZi84!WNJ|(YOCi+zcR+;jQ3R0s@IkW#>$iD4OvuuYfvOKP5y`Q3JihVjx1AWG%FVxx$bqWlR*?2c^eQTrNaT_+)Ly(C-(ys+t{YZBs`I|?krKnOuUl-S7Roe$B1MF77#Ro}%*b;x>hg(r*Dxy-Bq=!tm3#XIOc}L=afEqdO%;w>z@I^-Fy5E6Dcd{-Wi)v^Se;jvqOH%P=dVOXv^rOQR-o;h51z+T)>~W%#0`q`rx>zVWaClG2ru@@diJ;u;x8j~kN|>vRNz&fOW<2`KS?@O$ds=vn-+_CIT_L$(b8T^ur@-l6K^E7feEdQ;oDN$xSIPzb{ZHqz%C%Mo9bc}Rcy(twkBnp^|Ah3sHygW*LsntEs<Q=7h@a6C4R|&*%pH$iGL{fb@VYvKNnjlQZZsSwVKpu=5;$R6y6`C<DaXzqYWD1Qn)5YWf({5a0<~2OoEthb)f*IEA$+c=(?p$Xh~=MDPFQ=P2kQlW9>(4ByavZ(!_Q&415d}AL2I}p3|?&rNLQr&HQ#ozR;&{RdpzrO5ku-X&@2hh}UQ&jZ9OkOmyqgea?xma5N*lB!Vj)A0bG4V;+T7VA-yO2pF1=hmGR&;Cp<VcOB6?Ac02}h9}6bEFV&I{qu%?8~*Q2dke@>$RDlnP$?LX`euAT^i=4-!{nf}MQdXf8z863bO(^}7D=SsmG#R|EScUA$P;DEyuWhlU|{!|F9CTB&8H@QYgG36KJ;p9B<cu(xb-zQQ_qdHjF?0y3-ahw5X5p6q%3h|y6(U!3BSq(EDdEn=}=__`6b}jl}Hvi6*)7hKCqg0w8HiWe}BcWT#$uMl8a__S!5=8z=BJ)my8r35X4qZ5y8)l41r2{?*e2l+3czV-0)%yVg{4TU|`%07-l$l-CKSZI&jJZ##&YftswgdaK>8IoW6p=d3;UeUAr==Y?-}l1fiYS3v_KHkJMXt%4$VN)$np|7pO)<OvTaKy|5MiuBX)R%we<LTfYj8Msk&Cp<_xOB33k-AXJnY!ph2qaU%>}9tV>DZe)t^ApuM60lipX)1Jivr1e$C4laWIk3S~mI+$vJ6b2^TdJ*fv{EPIG#Uot3rGF>XP~D#p(-VVl_#X))%;&-0P)Lne7kXz&n<}HGRWAzNpGUlqIXNQhe^Ip5qI0eRJK0HNkJ=EzKt41lECx7#;2NZ?sKhEh95T?kV+~puJ|Nvo`K?GA7ZOl$;Eixr7huQS$-1B?M;>|w6fmjy2JEyy1OG}_es6!l#Bj6pbrGP#Q#ITUI{YEDv3m18ic=ueiEma5&Cmk{%n&7hyjwk%){P9SzQNzPTE{f)<^^cxo!f<n&_uhu-afX#8!NKd#+dJUES0_M*Ym~x-*qxWCr(udJLNK6xpy6J8HK8sZ+!PWZ(yjQg=@+k`@iN4EtpLYj*L=1n32usZJu{B6I2vxjm@CXG)m;bYp^R4=;6x<tKnHI(jPZ;NyDtGi!kB2A+CcM{1+G-q4oq2IBEw4wg$t!_9@smMPZ7+nNv&O!Q*X~ymJMh#%?FH@KfpzYjA;Ppcs+K8S;2DS-HH5HGbhWE)P&c-iIGdva&-o(GHcOM3ACK`~DQ4;kC4zNFSGLknKKZ&F(YnN1Nb`NM|&w1S;6C6qMXqkDW&j%r`4B<`!fUM<Z}h?g(S*R@o2gVjG<mAZAue3UU?8x<R86++SGXZ)0bET<l;0F+0)uDK|>M2W!&#FuHmskNVm)ItByLX;`lDF_jYdglNOupAZ>JG%BVGyUoVFW~wJ6=?cGMZ^9aM5DS{tCQ~*v8}|lKgEA}2aChC#b_y+ib?EHtSEOy35`sXw6kqAWfUr;WNyHXY{AmQiW+bc<RWpoN?mlhWFw4F9r{7*k-~zz}bH?f;1#nB-vuw|YpAd9`xsike%lnITdhq%mX3#id)7J^*6^I9~kr-_=Rx&_OXfZpe7*_`#7VC9hOn}j>q9xEQjv4hU%=Jcuz5=uy6>qV=;zI*2`%WquXE<$X@LekTy~dhTK&d#CS^kpnRkHvb$QW2%XhXOBOUCLrW9Tz_wEmIrsNRY@)-iFVW(4O~w==EpQY~cs>MpA3A`MRaN}2abiWqCGU(PtVG{=WYLpo|rRikGmxfdD!U1fz);wkP~JCu8_^Uu7j2O#HzGr(`!s=oQ0aSttQX~0Jrk$D7-_8CG{Xd~;Hf_@BFhm~lFXmr$Py~&1^3D#aiQ$bda(P<c1R;h$hR;Z@7$A$m9%M^%s-4dzV!w{Pvu1M{=;kbc{dUN1G3Im%f7+o1CZczGwjX;`{Qo2ocwZ&mDjMq^=iOdgzvchghUOoBF4ugCj><OOVI=QztT6sJDEhL;AKn+MfSqEvf*{?%O#j$?cnBI3!TY8_3Xc75J2G5CD>H<sMUNx>IKQc-{@H6be#C=u<qMDM<Hlu#f4&EOUsaU4VEu*1cRfYuQYT+uREwMv4VDV;SQ^0I|F;(Z1LE!Y4zNt}!?8#HhF0xy8R?xqi0FO44`ndu2Z0nQl4o(0BV>~DWqfl9m382!hv4vP=mD#U$rGMD_y`ZselSAuxXhEd@&8ajIGd=VLA)O3n%gZ|sumI0{_}`&zk2kg}Q<plq>!^nSHdK{1<QxC`EI;qEk3c?2fN*h2lP@|b^Pg4MWPxbc3|&@y1_Q({H;*o66V^7hyDX<baAHpPOO^UjhMfIP!3GZ^8ua?MOG@~hbf+PF5gVNJ0AnC|H9`xZ+C~u09Zq;v#|S!M$2N_J_vv={lA3x~G~IVq8eYEO9=l=Q?^S$fq|k?n|D_#X)n?&U716gID|SyjRG&K#r~QDC(puNQ<C~6%eP<X5U~}ep+r^ySnDnsL@~NL#i7x7Teq`!(Z!3>Jx9ob1kDL6LSOfc|4U#EZS5v8=Q3W6LkW0w~Mj8=a8c$sk&E4Id%4*m3+9*zylwuK^61w7CL;Ft|Y(qJ?)G#s#w_umWvHyw#fe((9&5qC}CM*UW@hb*VV(In+5MGt5GZehL>UJ#Y$7<FT7c!1bCgL}bhAErNRu@Y7b9#Fl<0x$(89qKbyoU-tAnNQc&FuVj1&yt?z`9(XGV5)G5fF*#)bTuFy~=Ov&!L>R8>PYfzA-e`+wXxvdd%QFuE+?>I%zjOkB_R-XB-#TO@ITMdA;1$rp==N#L^b3p2z4HVOp$u$z_pYCe&~c*wv$c5XZz}M6WzvzSXhb<v3V9R}e6UC)vllgpe-jU6l@yI|U^O>MTv0C(elafmXZz|DP(CBQ{fxKDAL(3x36^^4=L-)lTxUh%9hcd>k%^dxfL$GRfWLbYnhtfc(W_9`<{jp8S0_eS&M{+!k^b7HT_RIAWea=xiR&H<zt9R9%2)^IiLE**-H%#REPHljH|7RQ8IKIoxyX4OU!J9}}g3Y(^156}+@%Ap}ppZ$HZEKdee>&$rli(>N>YY<5y))>v@Au-}qAIXWhQOk;TFSx~B#arayJ4cb=8ia~^391eP7f!rO_2WE@(o7)JneL_=6HigZr+T8UK7}<1Y@T#Ivm27su#E2sMGs<X%&&qm5eNLH`r$QnD%EUNN5Bv|a_)UvS3xeZP^_%Vy2jRku4kw3=$wXeocn6>4FnO|Rs7I9QAo7In@vjr<*vkFM3?@=%??PbKnLw|N+M$O<=qk&p=U&UUau6L<wmHy-aa?e5pBb4Pf+b?{1_`v`nCbc;1}2<~$$|##2Yk)I)s$<!YUO_H$?v(<3hko+A}y*J)(Tz81bDQR16`idh}ct1Wd~|_3JJJ0l5ZqH6pcmI>^_p3WTSqzS<`jHdB1n~Gh6jF$j#X7LN?A8)JKk7Grbef3%kMS-V8Vry{GuIUQwaNS5tgL_@@yYk8CMgW0-nD7)3GaX+C4hn6v<TbrD^TtB|f@#6~Vzx?vGtf6Ip=mz64F_Ljad<TyjsrhG+(;ItLSEozuusi{skEn_HDBnRwa9z=FCvo<P90sdDi$=jS3K9WaaLHOV1MnGMH<!1seh(DDRovyNsMw*ebcKK>BC1eN^C1WA_1T>u5A8;1mu2e6a@9?L7Tt|&KysXDve2nJFnUF<F^Tk<P64*hxHO46=4d4|6E|OB-jHDH^?i>3cU=xs0<f02T%I2Q(q3-0G26-(vKOWpR8FC;P>V?Az7{cQv^Ed|zS9ie1$MI*jI3Z^W3<gmc8qGo7nsxuY_K@hfee0nO84<pO6<O@(-rr3s%i&l-b0=rXHw?YIy%Y9<oJ&lI*+78<OIuk|+CtWMBAs&oMgimd?kAdm#w=ZXChX~o>u+b%=-<eJPKISAa7iM;WF3U~)yEcmJi_^8?1gS2?N#Xw^|QO@eZ&fEZj}<`F0{>el8J3$0)x}?`c>61-_CQor|l3w9>NW38-z!tUJ({Uaem)TWYdPzs+bqMuMgxcI*tmlVFs(2t#GQLnI$(>6nCrX@P$mYJxRu#>*J&y(TDK9zTPo;K#R?&9Mn}6A-qmSf}^YxT$^K~3~5VmMD_9b#wE1wIYFX0oP|#pP(jM>D}5+A;YvjI7}Y2E4W{rZ2h?DO2l9892$C1(U*)V#cltJX6EI1UQB9yZaqkvsHzT`0vQfh>O#Se1Om{E`6;mvBRpOf&ZpQI^C6d$zLl{7byp{_4R;T<4G*mrb49xW(WQJI(EX`>k9TY7Z-+(Gy%MEi<lO0*cPo;Gbr<u+6d$CT6@4~MJIA+!kw9_gqw}rCfpDh2w8Q;KX9BZyQU29Lob;x;46S8wE^OhUQl3lo`C-q`7B*?ST>(zt9tpxu3^tD?v<n)(aXyt}i2p4%DGEBT0KMWJSv=OnN7IH72d(zq_2KV~@JVACWg1x3qIaKE8;sxbdD)zTCsovb67D|Ci&CpK*KSy?()fSA5oCyUTvYGTEZmaosP^b@sLgz7HlU_lb))q()*ocpvi?FoffTO*R&=N`RAfvYO#GgiY^(h{81t^m7N)w{z-A-i4#&#kh1{GG8q37~f`(?<ja<#&b)QRS}VgySPSXkkJU)e;o_gF$%51x8<*?C38W2e|@DRI}I6d8Xm?KdN9<Dx(2m7$o#kz>k;SCu<mm%vAv``7>tpzooz7~fXwB!p#14czkdiMPf1$Eg){b=0S4fuD3!lo-i~E{%uVE?J8P;=+X{*rxYD%m}h7O3w$1SC|1>va-mfCRA`-fhXrH%vlEP6SI41?>+XKbrcCL4MZzrD}vvZ0*fUeIV?8uV`o82TZ}trZ>$GagCw-e`AA7BRzr-Lc_djGHpJTNZkp@MR2Q4*XQ`x)3~<enuQW4{2-9^$EFkJ{e81rm>k6D18<kER7utT2XH$b+FaLWNoLi|QRB#J+rxU7araE*AR~N6jzwdAJf%xNK%tDs=Ncfcta@BUqKUX0{)kTMEdSqYBLCndWRNhBsDjszH4Wv3nqXGb+CDcyp$Uf`{I~LjJu9%#%liL#u!G8>y)Cwk}ep<JCnurQRvC{RRTe*{*TT8Oj<iq$k?}@g1NLHY&y^p2nBEXAUr&lN5(Og&8C5Fmwgh9mc%?4<OOP`=lb*{2moAtM+kDTHMFjcCeA%IuT>k8tx1c`}7odAH#h&K*fdaXjx!SIF(4E57h3OpowYO1K^g;IFTyW#=z8(P?&g>jyiP2VJb`KgDUZ5rS72p<+Do%8S!b0NJ(<54@GffR{AixOMelNVhYXP2;W$8+?bk@a9NTPbGVl;I9E;%v4oK@<q<Meu$&nBd}5SV0@(=D%`AzWCiM?FPgnU(u5{emOUgm~wY8v~W){OWw*{3m9C$qR-i@b7PPHqh7uaOP&|AZA_>_Cb{OEK5UliA{2tQu;X4Iu^6qzdY)_OP?WF@YVPHx52AE9kjqtxHT9oW|2Xc2Cy{Le>&oT!Ru5Qrp8%c;0si#hLkTU_bWX|269K0Yx0hc7-f)7noRMH16u%<SBe4h_t0e5B5L?=92IRpA2`w{g^Yu!hUU+;Q36>WeN|(;|-QWHPui2$UTxxx|nhdIygoxp^+1kn)OnWp5ey-E_`0HwscetR%2At0YIgoJ2Z%OoZ-0MV_;47r-=%F!aUyIFU2*2)kW*edG!>wck-5Zcl=|b9R#sA>?#wongpB$OaAa&5RcO2OY!*spx{=)>>A9k#<bptDuoS>pdyCr$pcZwEy-NOH}cy%7i?FWnc-78;6pDK1qub30zxHSN5Wx#}Bt7z??J3d5+6k=DIN3n%V(XrV_^?fAT787<V5@d>_l2P<4^Koqrn7Lqwd1q;|y{?5`X2lsH1YA@vg#u4jKPr>_AI-xJ`$~ZF>e}k_ew^~%k3Gj^El9WN1Un~ehgJ4`?|{p<BG&4GF&=gU_Z?0Zlg1&(<%USkwtznSRAn3>a!H~+2-!ZY{w4QSW?j3u>YO(3@n#4++|cIGA=;apXIik3l~Xh>k-QgzVfM9vNq0Gs%w1?Mw)lr4UHZ$GIk_z;-WLUiHTO06dzR6!yvBQ!^r07}-&;;<8(1Q5ZGQw>8q}#cDbgxgeswa@(HVd<&^?GrMJ4AvBy_R^w7OW~LPk?_eO9W+^FvfLT!oYJS`a3nY~&;oKsD!~XsS;l8eKiw2mFU{X!`@Xzx-IlU3ofI(~+nXMH9Bb8f^>pgg6Q15*84G#$4f;t=6lSK+t^)y(O-i3%<U1lCp}646<@~__O&Bli7)#<$+x+XH^Kfx>1Tr(eEpjCFsd=OuT0ceoGCfe6|K)@fvPLh$yp4EDQa`ne-EyE*1==e&Z?c-g!)-xMfVZ<s$xsCpp5_ifqqhw60B#32Igq&n&*p=K5g(=+=_RlzQxJvg&bH@M!Z1or(fFhP82p_2U`rA$S`?F*hvLu1n^-7)w4YK~qcsRS=<C000k-CxCgf4Io`W7XyfL0Li=;seu2_qy7fw?0KJ_Adcw?@-LAf_{Y+cr#-73X*Y7X9bMcGP}WVI1_bZ>eW2*S=G~Ld)JLp2e?k>mX4IJQ&cko$vK41iha~yYjOuV25L|TUhz5UfD1ccBBQsP5)F^^d<nT|WBb8S3K9%JOj9CtzZ*+M>lm>YfYW0MEL7ZEdg<aImEPSq8B-<58GmbA0h($x32Lh)7!H_)5W-+{s{^BBj%geIjvWntB*}*a>6J>|Skzm`f>Gt?&s@^8OYxM7c7Sde%a(m`XomcuCZ<yw5@$>_)eZ((OFNz(92m&eu`}LTMgeALn%qzvk0?Z+7oI3!qbodW#xv!UK{pqU%wkIfuR84jOw4R#2xboK(5VniyAPNWz>G{OfM`XwXvw{3|r+%5<l*Mw8eRZNqEP6aWXNndIS7@JZW+S74Z;5GbxVfTjz#lkPx&_O?B%{uSBv7rYr`C@GdclG1WQe#QU<WLi)hF?4s^<?700;oRVo(aVvg;+4SvlIxuXg)f2>V=+tWwegApzX5WtE>nb3(3sVp0hO>wsWe*|i_TXBE1#%L?uh{Jn%w^wf={E_y(yv4L~-IWj{n*?_)EH8^^m>f)5E{mYI?o~?risg%|W|ECVHhTgs;$R{?K@B>%p)RxOKJ5DE1VFSYy8=GN^%KlNIcWE<z^?}+c$}cz@H9_!H3)8|(vd|3F$>iw0PHZ2KW$;H64@4GIq$gNjT;9Nx@82->kcIXjCFg<|=+3sBX6)uLclLxQh}^zDtk&JQHr~22H$?{zbxVZ5vF7s4Sft=9$S!KG6IXnqe)d+7_GZ_Mc4ss&ZZ5SAGr<_tP1(4zQ+5t>K~cSGj|~*f9t%2mJ%R<MyfsOX_}*1HRR5oG=aaC`LED*m^GJ&4W52OZ{volL`Hgq(_TFPo@Hh?u=>R-D4uAT5440+<V30bf?^0+8Wyuj<YHDhG4vM{%6ov#WGtLGkIred;&X7W>B^g&*YXjWmcNiG!3kZ0q)l8O;1%$KIe6o+R6SgJ-wLpG)GrP8<jKMwc&f(|E&5{M&;s6?g#1}pwX^J`kW*}f(VB~OUBs2sSa^FtG(*Nh1zW0`LQPa`BB$hPN<qd6{J3Y_qWs)hSlu~Y2jKpQr6#&y>6HftU0a^h*Z7eI*a@p+boA1t@+|T|UA&%N9LWmDn#_{M{m<zlle6C%ev-)R#Mng2X*tz;cm<&gLox1O~=6*0V(c#}mh+)d&{M0%2=UnS3HsDiseOwH@nzB5G{QTIpI)3}ub^jCjXiQkcgu&ti2=M`0SQVzHb9Z*99WEEpWYM}fu_Mf+s;}y9d&di3^ZmjN(Z$Dd2u&tt*FRtXeRY2C384?@9f+&py5uGIlDe#(znZSxFJhd>f6DOnHfD$Z{$Ogv6yeD>4-sp>oX|0B&2{j3uD(kU3ZF?S2PUAL!s$EMC6QgR{UIw{cW2jKR_6f8>_kXh4cVpx5hWgT`3$?Z>*wCC^|`0q`+j{^K!OP(W||mP_b<;ae7^d;!BypTnC>QsFiP(!1PvMo0+KPAf0?e$&$+MdJ9qzbK7=CNZ+h5tB0LZvq7|wlOWpS69gCV)nC-qZok{M;{+>b+jE+?}IdC%1gRWD!JrZ$<KEBH*FwF+jymqfYZy(W#=s4fhXO54uI{i0co7m7j2mQ4NUwGnpI1-Nohz)!P)_blg^!^HK-D>~D6AS^fxpew35V}tGw;ZJ%)&rXPCx}f$eDJ`ZUAhOMAZe;GuXaDh%OTUmOb265_c)i8T^$Gww#hn?^9!F--$OVg9glTQT$+d2uxZa3E)02u@4}Q$5HKAKwsDx)T$Eo^-O@WHO*KgTZ@#a8E|RBmg18<$m;|#8zI2|fOSCkok$cvvIfhv^2Q{m#G9*=-R9kU;ELT~HP!A(pwXH^0e2cXcF1zdrj6=F+{xj_Tk59LT6ER`eMV-aDOXsQ&VRtWduSY5{I6@#GBMKpH<f6fQiOl`y=^G&A7QQY)n?ykhVvvM%SmxqD!fAdC;kN#}ZcS8W5NIS}-DPJ=C4?`(N1VGNumB<DR`qFCe7>e{TR-ud4-l;|mxbq__Mm|5@w_kf{pac+^K;sh#O0QwLWnQ!obcJ-yHo8wHMlZD&;R;derGCKlX)``p3L_@|FS-B+<f(&r%dK*YPt0;c5~gv&dq(D?u1!9U!di<{r|a}D*L+C>ER)2#BOTD^<gJ3r5q94W?cCRd7Bz}4>J-@18kEW6Aup!4-d+N^7z%hFoaPie*$msx5MVW?bP45tsufIE=ZjSY$9}ZI+O&~09D9jP(dmw9)(kUI|>J)V3*9jZrArW7jlBx+;djV`OB&`*Pm5Zt!fA`P%H>^LFwRkHvj}`==u7f2HS98=K}$~)xer2Y*pP_`Z2q({|A+lPzb5ea1NN~@}Rk%8P%r<m0desH9FpOJ#eA}Z+q{djo4RWnIvjDn}!RbU0?Guh{%GME3UIhyn_%@0lk~6`u^cA_<Jt9Q&l~^n?;;sXsJf3Hff|vsYGd%l7)p*DU~WFAPXjzs$wvrL>Ltj1_O*%Riielh&m>gOp7l=Rh1g)g2B?N5hYTpDiS4t6Df(R6=@SKF<exniG_i(78Itmg`yt|h=Bq^X{xfo0H<0p5UEyJD$Popq@}WGpf-)HhE%X9CBy=NXsaq?WHD*YLZie%DRERt928Q824V@Bgep)WN=S(cSxBMIP?k0tX`>lXs*pZyLShI35P`}vsskn>A{K1{sUlf~D5VOCLMoN0iqV8p#W~LfBug7r#Ofm}9!dov7*2pJWB7C^d^Qqj3>}_qG|Ghe$rwGrfCCX&KoF?1NhJW5W!RKuC?AnNHmZ(}*in5JI2?)$i?9iC@WD~BP!OUZB7%ev1rrJ^i$IZOA}~BCpaMxWSydJ;S_aTGC?ZTWMhhbv*~dnkfJ7f2DgwkH`WQ_<9iK@~6p<-q2p_Zm^HleTF^jP2y0YWtIJx{blB>>fbIHoTPk9xx=Y#je>oS>mSRVDx4pJV8t*B%YE_bOr2mk_uf&eHOj7NhKiCk5aSla_+gp1M05M}kqAjUEzhZtgn7z73g0A>&X00df%3{7<b=j{`yx}U#re9xaZAB4J9CCwXGEwu2f<{0FF5y#szG{4D@Z1Zs#?!iX`JVj?asbxQv{HcQ-4JwkoS>+5>k%Eeg+l)Ph2X?u52zE}gcygg?F!U}po53LcS&)V<gbxR=TpfwliY|)MrI#bH{n$E^g*f59@9ZW<JKwAuEg%>aY0?=i*#nF@kTvp{D<|vkO29&5a3Bf~$b{El<Exg8H$1=tV@tpyr_QMp#_+zJ$%OZ*l{B^dfyXdR)Icr5+Vpc#`C{t)bbDbnC~qx;UYXyYwbTLF|6B@sQFxyfO$0xVWQD|<RjyU~ZXoy#F_oL%|Mm8!%QDZP`6LSM;6n<6SN{Wk)RZ8rSlLW&f!Yq@pup*Mul6vrj;6~pJxDY};+wOR@fuBfPr8ET*7C~K?KP)2md;W_evyo608*~rEVHf&xvM*nGR^i~MVLU@1-9X=eo{Q@thtH=b?`9DeQ+gE%X+F&&(*$hT^{}Mi^$ILOmst5i3sL)ALhfh%+y&sPH{L9VS;kHc5-kd(%e?=qCwd3V%)GQ@|RUAFT7oaDb)4p6O7_B>)`D}om50{pk%JV4J*12B%#DHC}$AP#!{$Ki%z10sQ~Fr9Jd7wc8XeT$$$l4u1^ySd`D6THl>?1k%ofZEtqXRy0cnt^`Ah-6euLoC_0)Ssy`~V%<<E5I@|USwSMMQda%`sHZ7v3t`*eEUGC~hOu6VKf5gB;3G;GiAQq1g(CVL}P-Qur4IB-3LDU&A^V|m+$kk_AM3F6k(P5N<n16I>xdw<BdxvS^VHzA4<N&8PF;fkD`Z(lZVua7%0KM~~@-fHq9V=cA;)gIp3s{3Nfn><;4{S_?p90iUntKi|5s84o!-0-U<E-E20M1NJaCB$W&kA582M7z1_aO{IKdUqmwbx(YgvosfM-H?QUM@j{&{;r7!gK%L7~yVKXa**rfO_&_L~P5sXiqZ25Lfxng~c7&$WH4PTDIt}58(|t*UDjLbv8_#aN(@Cm-@1b3jj$W<W&GZ&s<8>rRx-mucYpo7A_NNg`~>`@u{Yndof#VzM$FR1r&0H0fpTI&iX)=Frk^Y%N4rIf^D=}>@YD~xPra*Y@v@s??D9Uiw*q~kfSnkwRJNuQpK5`^CkOh+Jy-o%hO@Rts1FBW7Lpc7?GkCo?Gf-Ot@)YvIHvYa5yVX^+fIC79ag891xN2*vn3Bc$v*00HsvH0lf{T-I3B$m=sz`IeiER5vQKgR4GX!kOWfL@OY<n!df@ap@7%W`0>yUpXXeUON%8&2E}jK4S*xO(~vbUnBff43R;{2mMXB4noG?dT6M$D5~>9<1mUJOb*s=(T`$xTGScRfh8_l086tJ#Zi39vS|E8LSnYO0+jLW2#691R30OUHlrUgIEUmEsGAEvsUty6OUL$0^%2A?CPZR0?$5&3~Q{!rOL4U7Ha$?s55HKr;KWzFCa-d+kg$1CR&h(-NWNo~JUbg0cKv8?FQZ{CTMYI4V)xWlo3F|&y4JILLQ_CYPgM~3E3jy2#jmJ@1=ZSC`qF*3Vu@0Qa{9qw%WnX<>MHyWkhzZj|A;RtWzb~x1<E1(Il!am(sckmDYs)VV%>3xf@}Ui!c&htlP^ca#6S<Q9fm|k!%khXo6)rAQm8HAgzg{t^K)ZrXhNjQak!f_Q`cEe<aSZ?B#%7^%iOKI^ChS7;T5K*q7B4)q@skGKsyZOscM`D?g0_42t2tK|a^g-b2gGerh-yeM>{>+GpLv@{!-IU&kQX{1s@Xj<X8m|w0M~#KncWO?>QqklJOUxr5D_7@zzNLp7UO@Lj^s>OuzPjy=hc6S*8W!r)}a_c=A36fWC;RAKO5nL$QT}tfV0w(U?*AMEqRR!AVW$+5TadO^KQ7=>5kx?ur#CsFEkE-K5FgcEAYDvH!R-<xxa9l>!{K5CAnJe;JM(3^aLJv<UD*GcgEskSn^<zm!$_{c?0NA<Hz1^&a5j`QiOIJBgg9;S8e}7veCVnY*bQJr3rlQqqp5)Ee+BsKF^Y5rmUB|=X-{h+&SkLG?K>YNQ=At(g_L_X99e9rcT|l+czZOLkCC_8O#|gGAS`{Zc*3T7QWRWILCm3nj`EpSav7n<8w`n9g>@blqN252aPM`OLbLma7hn7I2<QZI4)}DxlVM*5spnRd%c6=x5d$Kz=$aUaZJ~!#0S!-XP*;@bG$8XJw2FPSRbH{=V3!Ba_G-vqa8(T=E38nQgX_U_X6+(3OrVt%rAaHg6dBmp&Aj$#C-jJ#LdBWo-H3(Un_mtJv>)VM0nSyp4*3ZpLw&i!c{o}=s|aRv$CY}R~5`#_p8l;+R2R-6qqMr5cmybS*Q0cA0eF}E}(&CSd~_ew;t;BP)rSc#{Ia{-Dj~vJVpPCq;Apwiy1OLPgF!-3b_W00}RC5^fZ!PYWmM!<`g(K5&D%S^{Jycxkr_HG%6b+3wj`^Gt?gj%)Ud0xyfgHp-nx1n9F<H#HV!-<mf&-=XJL8_b0QJCd}1~xZ7wm_oF-OJr3CgQ&iPgn(33e3qVxTai4}za-A4P&mZ0fh_u!&)0iM_w8J<!)vjP3Ap4zvAv16(f@H^&?ldoob*e?Nqhwr|1Uvx!TNd?kQ(VGvXS6BcOLfJ#G1Ru&PKN|bpqla7pK6v<bRYpT(G?BeIsX=DGkv~V1E!6uzGza2786S<CuP(N1BEvt%cptR(nJ#=pH4y+x8+-5?46l<6Q-2#U-5_y<wM)a@%mOm!2`<KmrI>@fiX4bp<^4ZamvMyhV7^PuJycUN(bQZQF@a<aFc>JgpBfb`^f-hFQsgbWXLLqVK}aQjr{M*5HwG;6dC>rl9N$#ZQ~P{Nn^^_JG)@Jk!UNrE71@fl^8N&KxB?^%B$dJrv98xkUWqrB<@lIZ;X(^xE8!wst&Q2azIuyZwrXhrTDFYluPjoEZ|*<xGAIUm~?|0Twe2Yd0E3V_rp~hHDOr@jX)eHKzs&;&Z~+Z?OPT{{oftE$?8BitHG1~3%wCo@#?u7X%~0pabt7zMy-vifZI~58Mrl=RjC@otdrMAdo4$DYRVuJvs+HtJZ$=KZmQtYeg2wrY`@--+T1F>2_mKgPH3J1iSWh5X8yoqMbZH1o{<BDP*3aE+Z_74ma9UuAqJJ<le1Xj7YwQ%@3n8<K=6=6bApH9?z?~m_%7Wr;z`IyKR{60lpOWLRVe=*f-)unh^&is{tR)lYYVt?#xatD5<o&pJa~lrQ~(|)8B31~qm4qRU&r#OPA_RTO5IO&S9u(ny5S?am--K3+78r0I<e&ma7Yh=;Ekiy$l<i~+4G3y@Y~A*>+|AF0WSCMis7*10a$O=tiRBI`fLJ9sB+`8Ho@Hn{m>!950?iy{2^L2pg8sHXLbx6tIwR&atJeBL3_wMu_}6If}e3gk)}Pev??J}PC-RY$JegD_)r`X)#J#q`y(XdH{g21E|(fe5z#aJLQNZq{e>XcSw?9NRZ2{~n6@c0@jP=F2?OcgK>vIEAksb%z~XScN65PjTr+I#j>pvs{bt8rWcXWor5YrHr7z9wZ>`ReJZawAmL~;EZI?$u#svpac&&6*5$n8!n;YSwz60S+BZ-}KloJz<*BW7py$@-&3)#aSipEudi%juEE`7Yd4bp?xg8pS(rMG0@SL_xR_KTd)L_l>P&!l-c_G!=yVv*W%C621K_KXNE8?;#haiBoCWsa~9hT1cQ65+scB^lCOq2|4*6fc<fjprJH<Z)a{42~s8IJ$SwYU2{~LB?WOW5}>wGP6^(+2X%M@<1dVO2eG00|G4aCujR0v$E{NZs9tZ2R6OMH!|&B#ExyHKbk@@^-2!haebUM?$_vG*;O0mP?%}eHc2!Xi(I_V2eOFL{%aZwKNO1$eh!P9#Eu_WWO8K0^23EG0StUQtNBHo{Ec|B&|H~@j>+8d@d3h!9tJ1<k3q0sXIl#gp>`&4NDNBL5veztv_-Mtmvs$lDdo1lrFNBVz>nl#oWF2?&!h?Ue4^nEcfs^w7bZ2)#Xw)VqZP92q<<BMrlb9{?+thDB>|a>$|#_LU+4-<=HYGP^1DQ3tx_bb^~k+!alrK)H%)Q)EBqEELyh%t>8X;nAAi_fth}+pDa|RxGSCSwGqH5@!Z>lH>>ajhp)WKl9!g)9X7q$37TeC3%D_r7HNcZJ)hPypdo>wg-(-WV^nd2{c*E_cm1!6o(q*B8QbxiU&*UN3J&MwF0H*qvzreupjW|s=kc;9QMln1!;<w_9fPt^H37MgZ69@Cto*5Ngo>P@^Q`)>DqF%S!p}9amj!3=|(RcnF&;v!K;3}DSOmN*TMuJ;(7$AODhjj+A3xl9LjHSqY!HS4$^OOOz{*iUu16=1Ko)wFD5JH`Fy%j;5=C$8n3jc%Y62A!%%HRTJ2@f+h?DAx1k+)jYkI|($9CgBj`G{Tya*CJ<%sIZmBzH<c1Tu=oN8Ekj>pyL|sE@&*WKX(;iqyQjy*`IY&sNv8SI2%$`LprP{o4Q4Xl+CF%kqmV$F|%`%-E&4_!FZUNGoQv+4jLh0c%<Uk?KtAt_ni?sM0_d4i=1of60e(P?~B_ahC}tPFL-YpX<=+TS$6R2{<$gWU!l&aQZ=~_s4tp_54c#DwBP=qUq>pMdFr6*gy%EXyCBhHOy<70%D6~17lR0aar*?Pe))SSx@Z+7MP4ZDgg(&Q6xIUNuc*-OGL43@>KhHYf{i7`kT~_e+SGObQDLoP>wBEo$fN}t&?4zUmGO={(T;n#=|wxlaS@;&fi9L4X$tlc`*)`3+JisuOFeTCF*(T#3`jf>C(qHsD=$fjDJHtK~i5f8v)%7{zYW{_GxArO7{v-LIJhB_L|z3j=4$^@q6ZYwA^51sOh3v0Mc&Y6cUb}!#e+}MLpC=5gpoAhCy?j5<E;HVU<}ANw%VX(@dF_eGTosSk2%-%M?RJT^ZY%iWSeZc_fn|AnC&EXa-sCl=kr>DT*F*<G8>wqlKD%EvFrIDp8GH?w^+af$xV&gVs+@x|37M>(|91HpK(Tt)1q2_nj__CGfIr2hfpw_Z$&!5OhMir3k0!6$1lyJCePrva~|W{|5IaI2LRvUIiO=>1+1-JBt3J!LWxZW|fJO6v@x7=QEdyfp)|9dO@n$|G@LZQwsm6@L#t<TM6qUaXbrO>dSbKH_K#Sfe0h|WVXt-3ub&0`qOCOWlPK9UobZ5E2b<m9VcMdi^()OX92UUEdJZ{Q$E{bXXh-)kk!@j{=}ui-05hFilSGkiSw_NXT|0Nq9aTzFlnkkmO2@q!zvdU`S_dZNv{==K%BZmpNRO5SXEBUxsu?ECaewLH1h64hEZek1Xg5v$+$;TXy57dkLyasW%7QkK|^ZKIDf@$dkr_UAYpQhaq-C(LAOsCGKsv@x1LuerUmJ9O>!2m@?*Fw_8Qa32*7{~sF<yajN|$MG|;O_)J+6bhB-dq`AS}A5(CW6*nwk?DJu(~e{Uj$m-o}yl`eJ6Bm$8@-@i;GNxJPGQ$6OLSiPX9&o0A?NDc?<1x3DvqtOr?#3pr^UqrkRpIMSEKjd_0C4<~(8^=d*_2tDXE=j_JaHZDd>6U{SN0wVMQU!7(5UJMexwhwDIYE8IN;(U#56Ra46EEOv93ny?7u&l!U+i*&*LXCTUDBqw!R5SRZG_91;QN;N2uC<W>bVWXyvli|^hq%1LCQZerC!l7`w|L=khm{2C~}eY!mUFK;XWa}iu8Hsem+n4ni`U4jKRd@_u7iG7@{ce_xfCx-b|4yqTU8jTjd^rQ#RvhN?g8^8N!A9>Dxk@{Vl5|Sl9+z$}l}b%aTiSL)T$cK+fhubk=<CGl~QonLk5xTj`}?ANtS+dVv+T4^k8SgQH4)(+8$7vE~V-CCGDYcy8}s?g8+9o>CrT%#q;pJVlc9xK5+BH%6^36lqC5po1+RXP?OsbV$||BziW}v`kgXkeig**{vq-|K;H7cY?n%2RW;JST#N3wL>85a?3yt;O_Fr0`?N-Yl;lyn;ZK?4`P-?1&yXY7rT#VjklIZd+YX5aI02vz)$$OnL@|($rUDiFhO>2E}NwDW;2R}et-JO=|2qve@?zh--v+{IA7N`^K{ObZ(%l><^Ac-FNrQE5eix(H&64IBGdv+JhiOH3VU(3b;hq_R8-DDj)Oa7=u)<4{AJ46I$<WAhPNu3@6O5Z8b3y@#CgDZ$AloP%d7lWw1z1SHsC(RQUxI_t>9{$g9S)3Y4bZ^atKM*cMxLg{8QZHE!<?wtw}`+fuXO<wv;FI778825Za;YknI|F#3uq?@=OXtWUJz!R==Oh%4G!yE<uA6fGAJR8bW~I#M~yZACP*7+sgXo<#F$fR&y}kc*ezt{)&h!5yh6_A;<0?D^vMhtGl*q`jQmYDrtG-3uJyt6}HQJqj%$ZNAq>+;D}f2#XRRh7z~Z2rhy%#!`)UbN@}n0l4tg^QNyYW97AixDw^KCDZ{#2($KtDuh~I-xv*xy5CZmU#$xz=_I2rhYetjC2fl!|*w_^&I1&(q#klte58^SywDE=wg-^Yq33@9J8l*);M4>S~!0TTR6pB#zM$%Pc@|!N#CQ0Vo8lOiU_lS8$a*hbAJUDvY5!I9qOM5a1j!O3CFC%7`ZLufo+W~>(0fAlM7e^1Wfx9E!(OGyJtF2<yqHFGC^Giuz^a5#kRyi~M(qZ<BjJysv{yyUBHaxpr2fm|8sQhK>T`g|~JsY}s`~mBYhlBpOBo$EW*EkmoFipV))+HQTAc>&sUua@RoUOc&7NJ<(K~H`INV;M4O){HE>1#^Ee?$j39!|GPV;dmxChHV{yFJxVGX$F$7GpC(tH$dW-|i>5!z`&>#!qDIN3o2{4!tch<iqQH;)W-+EgQYtX1oOby|X#aecVSmii~%&$4_EKG`uNadNWv}2~tM3#jPn7Iw&*dH}+s;dMmRC3s-IDBNOlG+hE~3sw~j^5?__z#3180_&8N?H433R*}TQROaEMji;LSu>upu*h8fUVF#|SJF~S+-uyqvXwB;}(E$FjCi)W~WYfKgvTBP8$Of?YUzkF49i7le=;%~5b9cn>?8wyJMD=|ZnVYzI1&`Rx`&DQ&h0<r#8uK+JRD7bEB+MVs+yY)w|6~$+*K(DHAEv(XV%oyk=XkWECYpbEBL>P2EuAT-8Yne$GT0OuHVCZXt1bJGET#UpF1ciOKT$P1%Wm&-bf9hZ&LYT@V2Ea<CiYuIqj;P%X`2zm-DILAdBHX2k0O>`XiWRfFdWBb^L?3rPAPIIF6*)bD15~O2%3$COB~W#i12EHOW+UIa0@*bB2c^cNQMe>OnPielCh|6U3n{8b5C#STsQ{+{HbraeTo1|d#gh|F^1Joe5a&L9M#Rb~$MxWgKH?unxp8<Rw@6t+LbO|@9p~)rsxPSw6m-$yq5y#q0^~+ug8)aFMF<*Mgcwjljt~_aEF2p`ID{k|GvI^?61T!wG2{qP0b@c2MuQCl9L_Rc909|@0tBTE3<(b)XcUHp1Pyv|fgxi<LqUWKH8L<3oI(JH%!RQdL{yA$h>!pij3iJfh>$=-2m*zJjRR+e2?`)kOdtXX5CH-O8zDnufioyJG7`*CXkajCV1PuUp$c~Bpy8tGu&TlEp~47qT!4^^3v^M!1C?&YsoKodQauvmjYvCX&hMyhsB8c@^BXdW76F|3RO=G$*VXz;=@*s6*F0k0jP!1WyorSTkkmzJu8UZGUEOlIZ7)VPA(!;tj-DRLcSTH_)Q3l@OJde5w)=}C=7%bjn$3AMosVVA7iT(B-i;|z|JXgev1F3WaA<mpRF9OTa}Ux_M`x_IM7OK0oUC-AiC8ZxnaIlwOEo0xq{|!0-Z7ipb=SpXNun{!m*_(qTG6TZi{`;;&twjXBlL=U_n!eJyT$X?c!VZ7lW+W!EZ*ei+WeQfs=Qq(+FKzpX{mIRq?<1-w#Rsp*5tE3y2`|HUs9oniF>--DyrOl(dvDNLZnMv^|xA;R_)%ZOUf>bgf?YLQQuOPw8;}qDCCDHbcb>!TWW|zmwCF$_g=d;bbYzDC!T*_p^_v|N2Ega`wx8!S_rQ)G9tJ0>7Soe`1)tH&#83Q&~j{lBWIymZ>+m==><1t*He;CVr8X1EY{Q!T_$Vc`Pa?Lt|E~LD|eLeK_vSSlV44b@*V%Eo7YTvMK@BDCe@O~A5v%DdS!Upyw31Js})&V8MCNq$RsqB`)_!xmU}aIB*MDws2*<rp_+vHshcVzo^FrgEgZLp+@^k%9><$Inwz`KgXUCAt)8O?5k2gN_IUX*_QU?YL;i6#A{qz%il6GsMwzKA?nP*(JTcDcx<#V8ycmg`FGTMR4Vh>ciLIz~RoT5O=m0aq2w;f8d?x6D);pqg6avhV#+<{boQWV9L<Ck4$bud@;genUOZ0ophnq~g5KJqtGw-HowAfBV$Os3h-NkP~)Jm8ZZQ6xMo9r{B^2_By52~K6_b%QI_qq&xeEVlk1|-ZT3h}rufVyffFg`i90`4c_y2@_+Pe-t!5McO(2sEc;hz*hCIrII>saf!F?KN|jdXaIVfg9B!4N4uVOkyK6q6@|Yv+sERKXsj=$T`+>=LCT?h$rcK)q;Kb;A|cc1noe2o3LV*2NKas>o}gt#Xkg?Gy~on9!z8?Y7>4IW;<%jU-mUpl{Yq1#>1I)z#njzYtuD>2BLOs7$9kapkwj<Ep$YFC=UyNXJA;+r7}Jsf*yM@y;;%4-X`VAlW_KUjklE-CgD-ZJPJE%yXvKOVZOTs{O#b0qLUsdxBUfcs-q-o`7R8DF^6s_z;-aLO4h_dAG!Hv*~CMSxh_QJa6n<-PUn5UY-uHj1OE$kMHGWxus#d>{b1-F95qJT1=LnR8LjG@hk<ML8FlH(z&udx0C92UBQziC$gM`jFm4jXB%q-Zx}OwNm0%1@t_|E{%@eo;+SW3D?9gI)c@oeJ@Eqp+O``;}#vj11GeY~kBjfxhw3|SUm>7Tr>?Dw)vk`T!KEFm_-K^~`?%AqV<Z-N<UIS6zMC=LjNs(Ktfc)fb@H{c_$o<BLfeTVX($t_u=gplkbIaF)_lp+;r?NZx>aNckSs^#ZdnI@+cM}x_&XSvv8m^OTd?vb?RaE?lgGye&Yn5`o!xrk}2!Br96)lH92x=U7z-1SL6o$yOxZoD@ry>%bG1)fJcQmA*&DRBwLVk!MUxE9Li18cw_Qcd2X{6Y((@98JeAD@&D;@I;#ugpC&)BX9<lX9#__;?IhXg`Ghqz&fZO?n%NU!Xkr-&~C^l`o12KFAg#@YXtV1Fbg`8wI?Y}iwhhXMln*%&s?;!T@^=CE;Sm!dmqp8$i0(ww-hKh$1jeGh8<0Bb-Lpc2AC_#IAgCZ&GWM1B;$s;Q0KXjPtxSfI4wxN30SI!n+^8ECcJ^ABC20-B%Gb_u*W#3JDGVNo!y4kP5j4U@UXFp#l}8xSYaEI5oNwPkP^Fa|WbLZ2zvw!V1x;YUD1-)G)M<ROhB`W#P0bDAJxnG9=(i1!`ZpxHmecm8uT*MI2~^gpCO-~SQD(FBSM`nQW*{lMG}gMzCHV!ZC)@s9M{h2y`$eQ9hxPVsPC1>z;-^Io79^aPBCUWS<H1;SflopH><S@g^Y2Eu<@EB4HO`^kXc%II4AmbSI}Hq3|lCU+DP`|pJ$LYl;IaBKQEh-PuN!6x0_(sHe=_g=HISr0nC_5M@gdICn~^^#d#RS)+~!M0BTSEGGwDc5ArU3!?iB0NA4ncigN38k4DZg@w}$Bs9bgB~>1C>LGp3(=%?Rhs6k6I;j2I?cC!jocWj`t~@pKeudmY|<Or3X-J4Y+0K#5wAYc|Dxo=r6=-(H5Q2zGc7$32R{_l@9|l9d}Q5S+!eGRD+u!V0=z{?$sM30AN+d-`FVC$F-b{8tDbS?tWKu%vZsujLnBSO4&c3DuAn)lZR7;l^Y2N%I@*8V`Zi^lfvl82F5gX&(j}Beo38<R3BPwmoz%tJDkzeI<?WH%D@5$l&E?$IjM+DipH{$f=;=GH`Kh?)=bFuizPiK{stbo=(VykY$o(0^M=;?91S>hZJX!>+z58*phVD-BWu@){fT=q>i=D;hRZhgZOvsI{-%Kzt?1;ijZGl}UG%`gSuPm-$fE0j^GE2B`@l*y{e2A=~;)XrlDC%qr{H^yXH4%<FTD)x7%!r^VajZOqmcago?=;QM6y1n-y@p=X+TI%Qlg^PObMW;}S0hcVSjo<xkn~K;F3C8Ec*Yi7qsiEiAe#7h2M}@3-J=H@h$^HYpY7t9D#d}snq5`Vmxt*;ksw@Inxu`3WO&Hkc6%}%?>jLuQW#X}HsY)K?xiseb7IUcS3MwoQjm{2m1Q1@AhNw8fBrs<V%khI*Cz)x4>JL~Yg!oT%WRo6l0TBLuhc$m7mei0E-*Bo?~Q#ilLcpvEjwV^36ZolteyPZ;gkfPcJgpU(94Cs7=3%$%`bI5^~;Kgfc?@IkiSEiPeC{&Isf4DDOAv^RSOG1LMMc*z4And$RnBN9D<HEjKsKOkfe<iIrEBgG!#t*Q$JOq&wCvIGKn(+L%(O^KSQ#kfaf0^VnVL(h*PuzXFI-r&BAr4EDV~zcIbkVHQpmc2EL6uyPa!q`Pw3m>j;H8$3YL``pzaAXTbY}kxzOO&nW{WoTg*0x(iCqFQFE4Xi5W>&S<sR&W_)AfJ|JcqhXPiuWcfM2YK798;_+bR&x{Cs5Ae5yX4ojG?5WtM2W)mB3}I+i5>KR<8agpHTQrve@dP*!h&0=ePNam3a6~N+EvadY!{`pYU4r~NRpMAwZz>%iD1nPaMiFD4V9GngaRwd!pr<`4D|_y+*(xfw<%mnD?m>St+O&hpZ^wHElPv!rw-Kg7>roXU5~da9L5jh`Ti=jdlC&Pn<nyzvrTsV^pc%+=inMf+>OYrEF03EEe{!L%7<=C<P{MRTdpmh<Bo&y^ZjR>3mna6i^}@wxChGFj7*)e$CNt?e40F@8;5tc*nOb;8A}1(J3F@A4n*Tj)XNnteU+G6V@4P*XrH3c<)*sL)crIEif#SmttS6zX*;R$$=Rh+4A9V-?dQsQs~blIg@$gaW)~JMH@YWx7U5RNdXYQvH`MWLvf{A9=1K7K>&jOBZ>XhPOtnhc1u}$`ulf4K?;)E!d!`9hmC&8ybvnnYFOQo-h(pmYATfuA+B(<|eVqZltvn^+2Gm*Gf0nSGc|gYc^TMAcP#@1xXP6z~MwO)m`qMF^eRGmem^Jf~)ElVc7rrc=_of`$Lj2IhYD!EN<+&ox+L9v6;Sk;Lm5b7J6t5WHxeIR$9+!jK?~VaJdyNQi4<Jl1F3gc!Jg0T}H|-K#qdqMJ#dM+X(G|;UYVea&wS#~GC6w-`3*@5lw_9I{F+|Edu>nkzr>^RMA}}21Gkl1m^GfoBa;@DDp+_<|kDcMzqYH+c7MhBzMP2&SVRJl2#yb0^IT%o-xXW*=)*?mAUrxv^AU%Shu>?!wfUh*|J>Iq|XQ{xL()9PT3XSar-&B6-A0{D>mK(Uf#ojh?-9jwPB%{JX4k{}r_498><bP1Ec`l}rn`&nYkp(!9HE5~1@?wiXqln$V*qa5{>_ZLANs0u>Ro@Po!p-I<1(fi%pPuj{#&;uCalv%iOh#PwA#pA6;zO_JMRfr&XG*9_yy+cdpSpt9h0G->AqD=;+jiz2RyZHqls@v7K>18MlR?sV<kFIe;n!Vhk%M~^uAcW=@Yn=^16-C>Ts&RoW9KI8A2jd`7Gu*$sg@m*tWyI}O*d+>t1fn971BaD!yKzRDXFPB+Z(dk&|0Y@RKs%B**Hj~3=BBe&8PQz)f-pFegZ-F8fwsl)q`=mTO(gc$_yo{uDZmkpT<eanL8E(s>&#7VOGQ<G<!$_I38(W(!veA`Pm!FKafYSC>TG&ZzlUBJVY6HV(DfgW*OumSWQu`xUPgs#cByn&M^iMssU@>r8lz+EAV^_1pW$(cd>_I^sDa>hl85p>Ayw?r+<M4EBVzRs1O+lBD3|f2>l={%AQM8Z!FB|K-d!1Fw;QgVk8(!n*irV_HY6s=jP#|F4gD|JRPTpe2kCDiuo@HPanM)Ee7I?s#atbOP-@Ph&c4PZ8NP3Jx!e~U6WSwT<wR)W4Qa*SLu1E1__sk%tOZsgf7XWNMV)+lh#v-s3rU|2e^6uNLHJftCw?#VGl>mD#U$@1x{Dv4i{1jaq$SXP4;*Y9E%P(Y!o;E7dg8$bK#K$0C{xwMP6O)nB4lkUY8O(xP%@S>{{s`#9#}$2qe|DOc*pBffL9w0o!y{QvYc7(UQDwZDnjq(;B>oTIxlxg7C9uf7B)JBbU#x^!6%Y<||sSu>cH0Oz@FBw1X}1Vu7A|R~1BU6xdq^1d86cW&zAbGs~%ig(HHF%NE=&g6w8YvmiVzx&7U5GM;ZDG#n$*3k&Zn2mlv1)WJZ72(dLkBlqvvKx;YRKN(p@^At)gw0#5~TFadL%|PfkC{SI07RMPVeU+>4k}b0ls}K#A{Dif$V4mGH1}tc;UIh){95*OvF@`Kt#UUZ0g<JJ#V1Xrm12sA;>8``dVFrCLi}142H5cG6Ig3swuxJTli|E~dBUS1498yX#S}e=rCz<m%3(*S92hD(q1zdevRpxmlcuUNViZ}6I@uI;h{|{XMHWu(Ncl4^upcz|cO5k0!_Tz0Gti?`Mf%ER%r4YE45_|Jnf*Ph>i>DK!H5aM-I?ZYFfVM5L;X=iq0h?`>S1hwsh2BwJ;vqD13oC?6lX6MbkIx%wI1nFBtY8=j{4EH<2Iw(lvY24F#z%oAn-yEFGjW!mO&&)8_$L%*V)pRe9z$@Nb4v)q2_c<x>NG215I7Pwhex^>QfaS5Az4FT`P4h7`k*T4Avi?ZvH(i%EKraD$_32;3k>-Vrd{^K(4~0wM4aMYD6%j3j|^c-%SYHk*ZiuOY0X~55fhATBnT%a28+&Hy}<x*{Y+150m6hC$Fl@S#gcA$TPj=fh4A)`D3BkWV)WmlsFxZ>?FN99urYbJ7gV;$A$DkB*4f`hqHTYv9K`+AQ~+WL%TWNi2<xKqR=-%no0X^ypTdu!@O9w4K~ekfz~4c60(H{CC&;#vSE>3e6uqD4=*8a~41bGNI)x>#h%uWD4QPSdwqv3aN=RU)>9#J49-GQ#=;Ph(_)$*A;k&pi5qFnJ2|6(eG>L&yUxCP)kO;R>kX5m)qiNn=&oZ#IIJE6W(=H3+H`*eA=a(!d5aEum^G|P{<!1hB*?;<7gfX*J3LFP<oJ&!#T-?5C?Yw7u;u6Ul<!~11h0AbrdtF01!K6S+b+#$i^>>i3&1lg|^s-D<wse)(am9U2$blqO?dJxQ!e+FI4(B!r9iWY2#8>^}qFGgn=vLH}pirTKo5ZkaFB;G?G^QgJbTedg#iq@nW~8B;cvX{~()1*o82D%H`IY?^j$ut|#I<;H)!yYM#C?Nof4K9JxZOKN<uT@^_C(<VCZ>x<BM3#>L-iYS3HgPVM8vf;m<3uPEQeP7MNRGrXnf02vc*>^)?wzZT!5B^<5U0NIhSz39`rg&Fk9yLTLnL84?IL|HYwKwfTog?ap0M~YD~myjX+%V9eK>FW!aX!l`1#TjycR+my2(2^iI)wflfssd9ZpVPmmHM_bFK9Au^PP2Q9#5YdxtUNoR-D5Cdn$k*OtB3l}3aJ1-O<*6`w@tY*MYwy(|P6R(h8q5)4d0&drlv!dlwmDaXMT`nK~K7+*!kngIIr~PYD#zBqfnoQR$X)OnXh$0#?O6pMmjXxp{Q-LrIyp*p1e$MU*)QHWp+u7nNDYaES=~aH(XC<dZPk6LY#I-U5>_m%yb~8)bO?cKVNJ+@-FDklCE)Cuv3i740)2*ayi@fLV;U?-xAr57`K$6n!iZiBHbeu1*{Pxb0?Q^+Rg?g0PdHH~|lL|`46bCde*`H_>yDYbLRVKX!>l^E+f9vP=iG=xs*!v%k+h>WQ^;_ASsm$X!Hb|kUFI-bXNoYisg_5PM&kJ>?0hJ9PrA5Z^^+P0K-+p2sHFq#V;LBP`W*Kq|&M8_v0IMf;E(?m{nVk+;lVV5-pquEXRWf=s{4C5DU_QXVL&w{y=A>O*J5nKwy6b{i^tjmIAcp#IqtpiQED(2DD24&GkRlINo4{Wu?$E`ABxWVM^!LMQsKZ%TkS$$3fer!-0+KqfnQgir{WdiDgRR6=+1&biBg_|gCW7Fr0b~1t;v=pyi$I-Gzc-ET71**d$9-0=$u&N#(xt#7xQMhm8gck=g$|EDN(JPg0LpDJ4kbWUvK+$!$9P2J;@!c;Xix?kb&)vq{7Wg5OerPVj;NniG0cI+0Kx#o00&`MVyJ}N<K@U!(Zg!|OgJ$=n`+g{t1FU&$~2p;4Byw!(JG0_86308BPO>oGYyXu4L5X;Yh!eZXk={R8m7I*kyV3v8byhOXL1KmO%;bEjs4GFN7Z18%xnGQc|Mzp{W6)gbKVD`!_DY?r+E$?9c<PN;%J7Yn&mY7=XOfQ9;Tx<`7TwmN%bZ<v{DfaUq(`o+_9gAmw5-O`hlboiYSBZ%T!1&ZH8`xiMZDgZ88#+k%Wgv%ruFoN=e$o$6^W#Iz!2+ipI^(VPBky^2s$+L)jgq5uy2|CH2UH)p}9UDEmJ>jOg2x6eV{?$RuZU1(|Va*UN!|or^`BRl`D4j*!M8nPTqI9jD8t;ju_cPa2|zIc`+DiNo;FrVJHkFV&B{4x^ovHnRkg(-D2h(NvC#8B2Z>LriXyA}_<up)wOXNqIahKQ&t?^4c6$^@<{_Qh64632V+lKJLc#F;g-mXriQyC{;bvne&6Z9mYP{+$C%1<V*E3oyZ^C9CUf?KI5AVN>n{ohb|rB_;v#~v}&NGAzooLE{;({sasFFlo}>etQV5rv+SX@;UZqVW)UoFdfJRK9k1p0!<l)OBI5?{84f&44ztc4qk|CX#dT9zT@Ev|B^7(V4IIbGv$)dy=Q2Wbjg;t-`NQvo8deRhd@~DSX<9<4UUZU~Or3}Op+>|g^SmKtwA>{`s6v{YCZRdiC9!5s@+%2-R79o6l=ESUE8>E}+W6LpH=Z#JsoN_L@zk(ew*RZ=0X@tB2Mkc*gbV?M&kHv&0SSaqf&wRGP+@=u4h|{E-HjJC;L3o33Mf`e11G@*7Fh5L7!)gzL4gwtFu(x-Gzb8Lg9r)$;6Q^31PC!oLVQ4gyOL9)lv4u<h&Fgo00BaP6c1=XK>!gt_^p5fA0bA81qk2<bOr@HP~flu2qV~q01NXr1{W-lV1fuLc)$S&f@A<Mz~BM~4^Y4WM}hzm2&~{j3&cSX$C0&^3Oaf+N#WboAo)IH5)I#3d`PHfE+%Y0Q_=1vf@o%y6eNvTCsD+U7**PkuMFNdp{k*b522OC9CuQ|vgAlLyI-=#jzQ<7q}MgWl3z@n(2K5*J0g^B6D4noSdK-<^_KHh0f(-rBj_`)84g2o2r!T^A{9+&tK2c@?&I)ctF#cQFr}n9C8J3}p)kw={5f-M=ekY(!pEG-xB&-Q`n-zZJ1&-qx3#op*Z8Hw$b3qfPa%LfZ~>Vg5E3WE3m>S3G6Aw_M5y<&;z^}3*-ujT(=nrO2%C6AlEP|5CE9f9DSWur3(_85>2W@FC%fXOZAeCDdF1)RT1yeNzy{r@SknL+o*Qb5;=DMnLio$Y{+Kp=HI<oO)!7J2tl2fD4B%ddY5@FsmgW=A^1b=pw4`$>-~SfaR?Jfu3Oh7FDPm|&RIyqPRMP)FpRa-Vcj1@gLLetcC6WjmCn*)HNbq7*Ed;|H;m^Z?*K_?yY+_=1>!v*~=cI?G7QMkt6;7>G(4IzZssOlEU7%u>Fgr8Kvw<W3?S<hua|Dk2yAGqSxY-%C)Z}QX&rdMY-hb0)l7P)HQO@9@8t|gfH@$HMj)CfRn2>TQDY>^I`+h*k9!@*R1v4L!k*mLrae7SWkrVGYd42i<W)UVlq~imJoaH-%<mucbB#5_#@L54`@PqFpkRq}roo1BK*+p#|_rYn2(%4p8`sVH=Bi8~@nS>A&(H}aIU$B1gxqJlV7Sycm2fyG|w2hItZhz2?W~O<!*`p9TN#%mqWoIiSkr-za?S#_oWnPJ~mE2?j0Ksz+Rh;{1@D>F?d)blZk7$@QMN4%fd3aMdMWK(i%Ego+vXT+7VnUoy7kG0KD2KrjG%NgW(EoRig}U5Aq9V*dn%r<K_!$mR$8-IT<#cL*(`r;i#U!FXtSko-BPf6r4NkD}qQDAlA0X?nU8!f?a-g%eq3*zYu`1aBrMFV08BTm97tz+St_?wp?zPahYL2BdT)LEZGW%{wfva+acfo~j)Z)+4^1=6#`cTP0E1e)pqfkm3_f<w;F-mw3H!j+I=^2Q@QfxPhCk^`PN48%%{?h<*Kd?G2!(jnKO#sBVrzcM+y(ME@dh<W$%>Y-h8*I?&mN)ba@yY8kdz$ji^{plF%52FF#s?2P)*Xnb4ihCji#dkoN9_$t0WNOAm+0q-Ry-l#vS_B@vQpyGvBEowQwQd5+Duv?Di8ow<@vo7@%)BgmeHz2rZwkfs^9LWh-d>p6%GupC{BO)=DP~<{pp(WIc%;iGNtJ`k)XU_L6N99Z&hN8efvX=Nr1(JUk<_p0~&d|VDI%HX}<K4kugRj=UDWC?m;4+8T@hrJC^bH%I%Y*FS<YQx0wZKhXzbT7m!45O8hJ9casP}E2aJXT&QEF8@loD;ch#{<eS5!M04Bqb{LZ-IxA0-R{`!e%Uwdp9=Od<I19Xl@o8y>HUt?m@+p<`vF;0Es&_hZaBip4rW$}LZI>`dY-|>-%Ju&|-87J?XC}d$C@-h^{GzShrY4y2G%tZ^_`MR}TZQ*Sr-vQBds!L8+O3AAAWo(8tK%-o`zI<sio833ek@!I^a}44{N&37!*=yUuIxZI)BGhVw5W)92aNb%53Np`+l1D-582cU-USe}iOtxs5C3>^9ILd0iv7=+0WP5fA^U~>pQD;FN5Hcz8S7TlRm!}<KbX-8T6Ta+XT>l&4F~mgY5*_g=DpkECC}Spu1b*DjCU_5zP|a2)we@i;fF~Le8j3Vsr-tZLxPZK%UykURODffn6;4vi@I8^KFYnprpd_v<}I}8JJv%yS0a#-80QpSuXLu(HxQ_?Ej5C4^hVi3417%f(4&7|y3g2puO(u>P*AZ`8&46JW_;3LJ{HC74Z2a)fIXuw<6;il4J>m~u5Ao<FWURGR^pb`FMuEAd`RDm%5avrrCqSW#QNQj1AWyZfF)0EOd2yeUQ-Rk516Y3KxNykW9^R;hc7G~HFMH}F%FV?Pno1^d}2ifye0bowMGxy>nt6k!k4Aq(V+sg#ep}XimFW0PA+o*x^a!OSC9bn9b<<af-aKg7#K*M-&+~VK{30h+)GLqMnj_SA>iQ7ZqBX0lN1ZBM+QbO|0327)|s=%+uFRmxkADi-UTFYRq=0eM%|t8j^7iQ`gq?E1yGW&`aw>p<@d;;%-(7U7JxB!^9V*62btt8yCM#LS2=_9Qnr10w#M_(7Vy|&ru=cFcBF8=!6YOP;q*jGP`y-~^(%dWgpRp?tw&mF<jnQhzDB9;0LBs^yn;YU?PFm8<FDdY6-1cf4I${j2t0wJKt7nRozDke`&z}=3JlL76o-Bd<i+lz>AKp5BWd`4fA3<<;f8dFRSz$+(`Y9GoXzgtW&`{iB%A3DNPM0JI&44Nm^3gO_$WQNjCOOZWhB6eoITZOHFl~hNX<aW_avoQMX4&0r72Z{B*afp7h9&r8~Y`LaOUUqwpBj5CU^^;06r;lb9bFG%mH_e7WKh2C2H*{jbByiM-Xs}aQQSp^UM{&kE`Jfe@yPS>;=XcY-vhe0_0M(=W#Jb1o8|a{ncV;Ze*gK6l&j@%<vqf^?aw9va3VeW$;OJlg_|u2@2I#ftAk9@EL|=@wZrv3WRbo!f<<6ZmOF+<ZLdEyN+VXq^Up4{8KU)a{c|GShL>hHHzeEu|j_v{Jm{lTl+upJ52mu*CToTYO&Gy_)4Zl3?P;m(}5<0p2RE&GR@_4HS11*W7lL1ri|t*Kh?vx-rD>iD8L2iV_)j}{d&$sraq8H1Xc?u_DI80E&*h2XjID%6(V<WVM;jO$p`;)jaJClz`h4)BaTO{Jh8INUS0j+)XZI7yM1hGdJG8oH}=~O#sZxgD`nZ`gK{z)DD~|j7$8<8m~@jO(D)Pw79(RiF`uUk_V%&ZCh8P$Y5bXElrN!*chxl)yB~tmn2|sF&(jLH^$jdCW6+Z5nj2`yRDQpqXp7wU(-ZCE4T<j-Gq>O?fu<qh?67e)Bx_mTX4rl{Uae<vDiEI&v=qJ->+;-A@dCLi%wrLrW@-i4>^wc*zkVQiCM|R7+S=X%<~k8OL(TDUDN@}#5gq(QKEsZW?I&hJcqpx7!#@R8%KsMPX%goIxbYD~Rx|WdMfzdYqL)AhdfR%&n<L-LQ-?%mkrnv)Y1t+t^*9n=N+)Chjj@MJKgpvFE@&IFob^5#^}*zd)y8fgN>*9&-mghhQAV7(AhZr<5qFhs&C9)zKs1ts$kkX1p@=gHC>#Y_G>APqkb2v<ugJD5MdHsgJ*TV)h5wtv%sqArOvrF{y>4-N5Q8^_ujBb#s769isZ71{)bw0*JS5l}>W&xWJC2+A>7|-BS{`3LqYyXUGGIlNQiEDQZ%Vr)O2kF3Z*UXhU~Vj%#ta7uB1+B$vV7d6yo+~)Nu{G9--eF#h*td|KFUJ74cXuh4+0h6zpJJoH$zw$KW*$iCma?EKPj7o_{u}L>IvrXR|c9$+Q%LeSgn7z_(K&HOV5Q6dOmB=0zvdVdXA(pE-^}pe2EP)+y0g{u@s+Zt6E|}WiH@nb=UQp*=O+T%a-^SL(OZt1DbneVUW&rs)oIj45gD;ED&-?lkEFVYpot#bU4s|a+8ix#ZGGg0fz%EC~eTg9yD9O{gC-wnVQ=dQRl)82*q_Z9X0Xa`WMoh?|L0<MCVQC(L4@8o7Hep;&fChp?MHdHO4mYF`<X5dkL4OrpmZ79DQ+~uwg%pqT2$z20CA+!zH{x5bgDE9qpD*kixJCp*<TPFNrzSXx$h#IlH^m6KL$k1$oD7lgU_G8P25})ssut7g!Kn@k~oYRrX<bJ1NOJL@J3eFw1u^-`))S8kzBPXw_|9add7)<zWZ_2Mv<GAs)eLn&*o(S?8SN8A-Sfq~_?xCEog=3;TpEaT)~o21z=@9{;_*$%jDaEV#-E%$B8^2{97PS6g7`ZblSuw-e&?PVvezi_!5Hr4EY$?FK8r1bLZ-rK6qzm>hu+eC+2QX{tqaHG-46lJ(~RR3#v$=IRE@UQm^c&y9z@s+t-V^JLRfEd=E|eG8Bx_hZrw1ZA*`QON3dub8`6j5|hnLvV09WnEw`u4u?e^8|)bnn9|tpLP&VNu8lJOpyhWO4xO$Gcy>mhIzOt$h8TWs+_D<zG@QD7GagL=7SJQCr*5bIGi_|3;{3_d|cWD8_;>^?>(rO%UOF<d}vEGST$?C=2<`)6|=1eCKQ5tBjF;u?pM685N3Y|e9(_oNE!m#eA8^uUgJ_aL888~i#Zon=zF|%g>ZtH!xzFNYo}KvTMqou0sR@2pKeG(pqdoed2RK7Flt*UKMk>dK?kgtN)^Am4{0hz7fQ83UmL(02g2V#hTS|105Tmx;2fMEG1LXLrGOi~DCAu?s&7FEC6&4ig9A*;&W7hcQAEsq&ziN>;wu{4)@neHCk`>`OYCl_!p?6Si)t}nFoTlDu3WFLT`;Q`090bZO3Gu!hHo-8ZvB|lfiwW^*-hF4Mb+YDJ!>c|P5PB#@LB``QNN*dez*%K#scn-Sz|Bg4^Od|{CoVCY%eypeT3sn+Pns|`I!ECT*hOa^r*%~xk{u(nH%3s#Ecr5UxQN&012IAV*6L{(2KgsU$_%T0MtiMei+aPB|vVGTAJvKI7iD-$@K9dn^WN^1yPtb_)q4iO=H%wZmwWJlJ)I+V>lKvi>X}#qYb5hf)1;PibTB{tqkBQHuy>E^{Q@Reu9wr<8V99K^$c|bRc4W@k}c-CrEh8n(*kA!J&5K>P)XaN{vmcKl6xm!@;9K?_3cv7xt1RdvnAa4_#fQ&f*Xdo_xBj+RVDLsXtlnieqpQoM>T`W6>BMDQ=evk)H%hsO?_G$XWN8>>Zl~l}v~zdECd%eNwp-OPFK4d)age#P|L8=}>DWN}4-0@y8V=__i5Q&Afn32cc+(LtJh5CJ%)=Mdd^+(r6eM6rfh4Y}&X@xDmA`zq>Mz)mE22d%p(pqkkrLLS-H%Qp_m`zB%v6=SoGnD&yvK@hklf$IZ0WUUI&!oqD#`A!}`KoITZH?TMx?1V$A`!GgQV$r|3pk5b?DZDSP}<DTRT;q6ws<qib}s_VfNQGBc&zykxRBI7SINNi}Opxt71K8ZAS{_$}DV}I&8Ww3Yh$MvI5s+w!i3+@vn%<OwPSco`4l6JhCf5Nt$V?-favru;*OHB{HYaS|c>ZC~;e}r|p2ha`(dIJ0Ei_}et5XiPgIB_L#*R5*zS{a0;N0_OgT2bgAW-(YQg=nn$p!Q@>Sa4pWz~)NfV)?Rj)*O7pVv~dC3{*m}im^YL9cxqBa(+NqAwb=ip#S~)Lm#-1ry4JZ0TLcQn1a9dtxbf6KkDaWP$Tb7u{2+(wNQvf=3*bUE5TC~Ko)JomCi#|_&WRcm_d+PRH*T!4U4I!IZ$8lWs)zA-Efm2svMD_ZhAYP$VmNj?|lkck+L1!eF_OW@jkcwr@$x~aN;OQ6L9+vnmdwR-4<Xbp1u>pH7?EQK7fvXylrp&b*Ff1v5k#P{S<ETMX&caLGbg=SJ5eOhwDiW9gq3L0%Z|<i_hpV93?E1uB`4z@m$e;rL9Oa2OJUtD%$)fJ@9OZ+lX8@C2UbdXnjWZw@ozYi2?jEwasj>?{omQDNh_eQqG}Xff6{j9}$V{-dx&}D;JYiJp)gJMTL|CUIJMHFY%IBt=(XtzF3$1EZ~z6hDCB}q^qNN5r#e9#1)sE?DW>f&g`Z}a;=FZFid<jO=Qt%G?+%y8a>fWK>wYJ*u~zEbQHbm$mb}a-oDe4c8?f*TfE?V35IF&>}1_>`Jh&(krGFS_j2`zb#1DxbIP}{PY<nVWu?O-D4s{ywHl~fug<srJue|?&5~Vsj-oD9Dv%08h!CkDkw_Ill_xLvLxc&EAz+YSLxha02oI2mH+4|7A8>RBO#lazYpX_;cviQnQ?{|e9d@GMm(3?bv7y8mn<Cre=o%?8T4MA>E~Chg^hhpi3REQzCh4XHfQi>Y#5l?;p`Q~KAH|tcRi;j1?Cy|o;oXWWKq3{l8<X0Agec&2TlZ@zZeV&>v)i0qHie+DK*Zs;@=Vn_!NLTI11Q{ZXSS3h0C{k53^3JpN~=rF3U`HReyH&5<TO_mPqp3(6(m5&)BRF=X`aPZwUpjW9Tg%ANTAqSZLJhLg(+9GMwkF`vj&Z+Hf;kU3%FzBy<$*zfBygfY0jRHraw)=J`PiD4V!zSas<9Uu@4ki)SUcMhp6z7HC(5rODFfZ@l~R?;rq5=n(|u50Zc|ir5qc~iF-q+4i<tVrV2k?2pB@OU_j(yYRCk+kO&4K)y0^KaBv_%FIAng6s9B~6gp$t5o&cK2S9Ldhg?mQM}Pqm;gro)S2c321H{7u5gZcjm8v>t>bjNHT8gU*f(cZfC}k(<)&__R6B6iLF+agIZZP5ae~$pbj0oZbpUqiXG`_+)<HK>FRf7s%!Gl9WZh&BeSTGTCy%{(jrmD&bI0e*NiEwCsKd@A24;&w8a6yEF(}A3@1&D;}zbA%85(&T<k*1l}95x=*-<JQ+u-92(j}v2`n0nP@XLYBgVJix!Iw7byO-NM}UfYw5rG1l$O+tJpY`S?v!<(qYS$gMdS!BFziL}m$GmVw9(pu`y=44=<9!@Y~IQ2QzFTEd%N`zrnu}jaoWq~Yjr{?h}iKmSW#zQwWGAK>Iw~Eid*kBr{X=83-Uw_$Fl+NhWv~+%anZ{<d8}Cv!y8zmS!J78OeD*W)`P9edIC>v3PdvG(i(E1%I9`Y!okieep?8TShtZM_NQtD36v2+mOne@}I5F!<ndmz$H<QwixRI=d^-XsAk0cJ{crHt0TGbgn3R)mnVGE^P@`oyx=H4OsG+`CR4Q!Wk#DP$Lymzl9i8xiN@?8sA;qhS$)6~)_&uVe*x6#Oyz5TqZvqlhG6;4&^W=P|kr%S7UC^o-EXS$MM*QBCnR?(P@mSqh5jKIr_RJich`l}Y+Np(576Pq=zva5v>UkhIpMaQ!*&xrP|)4bG__i=&$sqS$5VDeKdpHjXRp-+{c44S<E8vR@%+5hlKd3r~oe~Hm~4c!l3J7dn%A*3#a4Aac*)*0cdnvdA8WlJo=ty3S^^_Jp1vh!%!cb*72PkiV}FXKt-rfDUPi&fX$7nnM+?4p)I>O!J+!q<5`9cK~Ydl(p<`^Cq)tNeqj$ga{H)^x>ha%%Ebh>+3A<dhET)VFQUO}lhu%V;{z>NePI@O?0;t&GIe%1|&2!@6Z(u@lJ*EyK_v7&AEEYQ|4fPjjBuA}+kmh4HwueF~5SBIX4Q>+p<}oigw>RZW~KI+PRzpL`eR9Q`Caqmxm^+CY?E$>L%mwa<JlB7D{zP7{lzo*IJk!3bVHI>q%`w>LsNt2lXl**-c|kJ0lgf>U(wTUGrmqoSlgbZfziN^Oepb<IvLA8vW1m{3e;8UPQ9mk@L_w6EqFMG;ri!guSNCiT~{UDHU5<pN_Asn``ZuCNwCNG)LZf7hqk5u~V32))i8p;Oqo_-Aw57+)0U_xE>XQx=FR?}{s*@QmPmRF$Gw`NkpiES(S7QC_|ZU*`#4w0Au3p6wS&BrtRyG!_VWk2XMmnr_|afWXvzcs$mArl$3LYWljvvpFb{cFt?3m0d=S8#XpjK6%}WQNCs%^3P5yInT_{Omk|QC67KsQm2GZq5-IrvHJ`heXmMj^1ZH$Z?kBqqlc@B$vCK4DJZS`Reh_^&hYEINNsaqHZUwC*mK`;4L!x42HUm{(rmRWvCjJ3rV&Z&5qTMDJtH=ljMquX@)pxO>y!`A#|xxp_3~ZvycXAA7M90y(aES4roK^LZ<LItVsc70agmpJiLhI(-*&5eL*bb2Q*hkroucwJP$;cS)E)RQo>a6tTV45*2-QHC+}B`C9Wyo2n}v<*wsHv?+MQ~!pf_s8)><>&s}yzksZ_*K;)QrV`CNsc4pJUfufj7{>Oq+6jFyVHbI;H?XsMdn;3+fJMQ~y>lxkv#>7(;pE`v>;W34{TD&YiC^TJr+yEeMC-iWKat=_^Fp0duY`*4o_A62Wr72VEAS)`@%S-Ft;isw(FI6(>hn!6D2*AQ%6A2fRy@7ZH?wtv~fE>B}wXBnNny6N~|dIL2~p#9qC#c%%NMHUF^%>yv;uYsW5X?gVdPzK088iJsP%|C_(PIuI#M6&tJPacCN*kcwGj*6HodLiZ=k>fyBU4J|zriUcX0-y@)-Hy>`pmG82)OysXRUZ*WlD@SKwI7Z)Iegf+D2_<`&tNIt4n!zmacSDdPK_@h(oVa#@oc>g)8o6d^QPNO@K));3g2^TMw`sSz=)*x81^Db;~`LFIii0!SMe?QI_BEl|4&ax+0HgEJ1L!RwO;fj*LepmW}Ruar=4fbB<7>=G3}Wa=(_N=6V?MF*cZ`-Y0M!yI5<F$vv@j-<Sg>LJ4>v1T>&+SX`1YGIvuSqjl;n*AeIp^R|dQ?93+ny6C!y8U-alJu<Nl}r8;B&2S(&DB*(?ByC4yRo^3jO=O8CUIy3}pNoPC>LV|=LQES_v+HGQukNDtlY9~1@X$LkD14g&Q`iDzMDHerJk(44mN|7*f3Z>F1Pv5s~+qSD;%oYWbNDQ)a-IZ+@8`NsomFvE)i>>?Wt>2<hUYChn26`BVVVTr2SA5z9yH3n5$a$I~VHdO6C98IQr@0O#>MnUn4#O_2HLSC%wF-t+u2{L+^AJ|Kun1#;S?t>K<Xf`Vs!I<-LWLJ3MA6p+Fo~lj>S<CgN?#QDoNgS&tFP%HB=iLdc4GSsJRY&rbsZ1XB$T?%L+apjd2ghqjo_u_OL}CdJ08!~*xEAM+Dp9RLtZZ>qraxZT21(Jj%syd#2(Q)DXr}EXx%HFQO6jmLz$<S_o&2`>y%g%Kmo%*04N}lN<||1K#h|q=pNJ~OBM@|WTfCMi9=EuMi>|X5D)+W01yBGIRV8hvWL9jyjjbMBi;754KBNdI0fhL<T7e8`LsZeVdsVylEA#}nAajpEHAN)3vdzO{w4};OY~*=>eTm&#K{Z=i(qcmx&QYsm7Kc|6VHD+AnRa7Eg~o-4X%BgA&|Y5fST&0GaqNmu=Ip|X&&|a22BuN`}cBVoh!Kq6*=%ULLQ_HSWNNB2n%;{o2`q}#{6Yyeuf78KfcGzj{O;)R){Cx!>1#(*kOV9ZjU5k<1H!^0vX}I^ZyRKfxp;0YS_G|0CLVow4$$bzQnP8!;fCMzd@!5|AWOftGwR=W_2eoPiRt_9ywO4CdZI8)!>8}A?kl(^q)>Ph=g4FeEe{@dTt_58z%>qC!cb?zypN>g^?~xJ?u8_{=2TQjx@b5L*dN@^geC547ouy{woDXB3B%4pUQ$}T$}?BR*YT@PCD-^A<>F23muL|lew^@Z;PC=^as|a*L7~Z^g@gJ?IpPL!S<rUqS<<UGx3ch%#KE1_O5FrA$QU6lNVU|a%f+NCP=RjYt$px9!BEoAh{AFd^)%n-fUr%ybBa^6-}aR^@96E!31Gp2!EsD)7%Km?q&X{0oq?_9Le}7O3)gs=|~5tCSjU2Eo9pHMCJmiR>#Eyb(7_xzi917rSG`8ED<<PJ$keUJ8Qj<!vjUiPCQi8IAaX+49j?E7k)so9*N<&#g$g<8h?m@S!6~)c_vw+vd=8pM&?<eEM5vsRfLYoVSn#1DC-^UvnqsEhm8ms*f#b>SgEl8^AmrSO3isi6Ol1X)`S-mdmOeDRwl3Hv5c=X$z1D$57lUkSiFTZ&;|N=qUR*ys|~w7xrrVEG67DZ7>UT`R~Ve3SiKvU3qszt3s#S^)^P&E7fd)XQ%xN;fp!FPDLC7we@zR@m4oDM3(Lk86pqI5$n}@q?CD!-H4AX6C>h!-iErdx7|IG2!6)#1%m~Qxn9m5vIfpF6veStUdAt$=bq>g)>x3R%U)rSW(%JR5zdh-Y>7X08V5_fE3!#v%jple;6+A8>D!YPzm}!>xIHi(l_YyrR@l90TwXXUSqP&z9s6=|9#zHXrm`K+AyDWr=Fn@)2Pfyr`qpD3O>k@7qyi^0UN!38k$Hh?HDPF*~bF{4{gMX0BvB$r*N21m@I32c`z$u#u5P*Q1fA`hqkRJaUyZIw65sFDK#KIf2F4rj;k$%~X;cUj?hmVPG3CyD!b5<`-L9h;M_Y|!0RIh2h@X`|e<)L3koI$eFlLtX*Kg#7&*bZhAjVwWyF-CzHsB@~uPzX8n=q}WM-E!|-*D=r6R&b?@v_#_H=EF5|9X{0U$3S^kvcm3v!Aqol!gh4@&@%VpP6t?I<Hja3p7aVS*-;6pL_vcBCzv_wmNbBNnwbUrcylJ8V3IEwTP&nIKs!pQHmVW?&CpTS@O|tGIfbiYtLU%Q$natU0fAZFCe$psrv{#AZT^38@vQ@|2%=`6aK2Ri<*@f^x*N@HqKP&U@iux_D9P@^ELRQ5YR;+PREzUv(*dbYUlxV+JDz0vznQ0n#*8;sIQ;p##%C(i6kj^1JT0%WPJrS%c=I*NV?+jo=-(06bBI*mKlWyNI=asWqbQhq>MNfI2ahwj`<Wx!bT1iMqXS>0H(o2$YP1gNy7J(tMjRF>#WF^X`C_V((Ufljywe9@sy{5ru@D4%x)~}i(K3<I0ts~FRrDc$_$_gR#k6gw+1eEU+j((ifi1Nguj#PjI2_(h6AdX%egsrWc)3A16@%!$9E%PX>D9-F%a8vw=sR);TA&TAu+!5_Dk#3#&$_fs8H}HGiIX-Cd7yG=<AVS?$=N{EvH@(x03C&ZEMh2&IRG3nC#9{y|5t`;^P_>-uCa9+zY}bmLN5K!!BbsJNoTY8=2I<=!x()D0mneuyj>UAdJun!26eO^rkZZCN5ZcDsL0qD6>h}DG1G^L#Tpsb#Py)&rYM52$IVZcH1x8EVb2@4Q;+F0&A`z{SXgt8Bx0V0k4cjQF6rHB(ks}MQfZ%geK#P4Nr|o5wyx9$t8K3<3}ebZKMUkf(_klSJXstq0^{fGgKUDz`h+nHY?5yC+P@gF$<V<8nRc4I7MlRW9!Mf)NoSTr90TW}CZ@}B&Ai}VGjmPD^UzWT(2%oI;jj|O=sY9P?7TJ*d_Y@m`gDo4!W&ef3r~)Mbh@YuGRB-|R%5PUfAaXaU0h2bY1DHhx^yqem{-Ulib1R3%BGK}VZoq7RsBynpYCg}V>1<?_d_8{M1cff@Usnt?h<a036QXHE!-KY6zgyI0`)K;bi;T;&=y!zIzXUuVwo?(IUTXbB>RoDpwQ&W03cu&1ygQYxn(=mX&6Jx{(*rX#@vR+1!7Aq>&a%KIO=8hoz5Y-moWLfUTEyUB%b70ad&1vxF|W5=)OH+hX6drlW59z3(7un%q0O<H0}0xxzjU2GLz!lnO*vt&Qp(L;a%<JDkRH0_{N^_Xq9pN7x)2qs>9;4vi$RdF$11pnz_|NZ!ZiSEUQ;-6GZokDYG%lbw^CMVa(@vjE>;UEj@&G#BzY3_rd{4gA|=ru?xF5MaP(?GXk0cvJyY8D+Yq)YhAchJfOp^_Juh_Qh_JH1W|Q|;r)Ns^8`(FX7)|QQWB<-D01*n5hw`*u`Hj*ws!bV98LEcgh~%rjl+M-Agnd0Fo19b^&y5QNc?u=>-D@KN9^d^>-Zi*OHm2P5P7To<2RuBr>=8!bnMgU|2c6^>ZDWtuDQ4XMQ%dH!aRf`df^PCPo)72MUU=wcC*?iYS>t(6VGMLI%_|N1v3WloDPBVOr&3qZtw%Lp37CZ1g8FMuPd07QTD4x?+q)xux&#On|7Z)Cja0O>!Jm5Z__P4PXOWg;VpBYZem*al4W3qYqXvGdWWC$cKwhU{|Y{%hLD-^hNNzY2-RvI)|Kqw42eT<T!2(SK{=2aFb3%<l-XelaVr(WGs!R&Q#C(0^|%yGsF+BxHDEv>HQd-N>E*EFtz6WQc%b-<tyG1P|1sa#xMhM}um$dX{z;0&2fbxVQp*5Mko({NBtRSDN-9J4DbL7{e`&6)z~(u`Z*j&}&DPhdWMC~#JRlpB)G2@cpi$?+>A=R(wY30asfAeX%>rERL(MkjLCrtI7STlOTW_Qhv_4@Fp~rJy^n#J(x<w_P!*|@Q!5Z?E50Iq^c>?OnF*KlxYBCZ)5pCBJ1Rvpe-@JV;)=X&bb)XOChlkv6hq_r^s_}f+1-AUoppUjKxI<J7NiI>HeorjyKK96+?RvES>Xsu5ISM2`fV04D<h`{oYD^#JaL}+XRJcjxwd_O~n(3#2k4i+aCVi0XWk&_+UXWi*tYHEgK5PGqFTklteD|&0A2cXb9Z7c5ijXB_w(k*&dip{Oj_xtk(-8OEBfS}_)`>F1rP3T1!;Do|`iPwq%R6Qu={yA&whXV81faB*odrXEaTxvBLw58^yd}f)Zb){GsHoi7CJwS+DTc)~P-a~^eU!uXQ)A%7mCpcDbni{js!$hHQA-Ot80oe6vEMIbUwhG^-FnMdDZeqeIR2#e)-kYovXt<1jv&OhP!>Bo*gsJDzJ4e(Y?-&#|2`|@O5DMwPuF@qAo3LWa3g|u%p*^1qf4(bxvi}UFHtf%+#6b`jD3zFelFV%Eiggq%PHatYu$T5-+<LbewXxskN-s$Ae))xjU6|`6?@+Jmw78r5v4I6f}(rk;h||tIltG9d`4hkX~-n%q`sz9J#rS3Jr6RRoTFwzS_k4i(VSmQ5+E;m*prLRGWw9<%Pk3mo*81>#vBe&$zeI9f@Og;ms)GVo{AVYu7%}A++un%PJiT2&WSQ7V}2>WTHGIJYN`C`VV~S)V&|Jzy{kXH(MjS?wMZeW&F6bG*eD2F2^b!4I4?Ga4Edw*x8}swH%h<Xuo1^W817ao?UoHd9F<dgj3CZfBUp{nlfbwKE%DmoBca^-o#%hgIP;?a;3d=-1=q+OYQ2IRI7fm9x55a38-kp_i5vPBT>yo2O*<x-548VrE;{`5=8s7QAr<9Q>5I#qT0I!*Of@otOK0`D`Mu-P|Aw6+&C{nbb#nb!9fLAA7uW7}Ni2thnWbGfE#8jdH~uK~gnMtX&6VGqFmvh*f1tM}?h~v)(;q^@{<V=QA+dXN$Mz?D4jFbNgJSKv%?$f^L!P&}wAvG3I<|X2+5*3T4|gwkX+Oag_=1)?3q)J7ZP`YgNO*KsSC%xE-GH7yN@Zctqbs%|X?UJA{Gx|iZThDum^s*a=ba&V!*j5T?eJ?;DB!sbVRS7tMtDuaLc)(d*3d1?PM41~WkweH-58<GtLB%B;AFP33gczoG=YWf8Rgx`=idxHPr^RC&S<{5fG8SIIVvqk4i>3&Ry=%-Wgl&jWwYX)qq=op=f(n89Fz8ghyZ#d7dek8mQezK+=^uwgrHOw@bF-P-}yr_0h=)%Nn0?u5tJR)!)}-O-K}jKP!68fIg{TeB;Q{hLPJrNwf<wxsO_MqFXzs>LpdMut1P@y3=Og8>9u=lY8xR(pe8d85-D2b;jU}~U^zohfo?)sK8cK2Yai15lu4A}pDDkYqc<#_cYRS{dL5cYSi2WdcrZ{eCKl1qHZ{(TibwL%LyBFLzX9xZ9s^e%Uu38Ph|qAikZnN?uVU#L9{sxUpplsw@HF0$z;M~;p0@mA3=l8U)b!NqKkZBUYMUXk_QkeOIdMNRbPI!(^QtD|LW(=G;_YiNZRloYo*FP)<d-uU@cf`)fJk2(DH%R3Rr4HTlrCxqVbu(@Mt<4s^iHVXOk_7{m|geC+-vn7%w_#0WF6@F<|>@{X_;aH54|%RW{S!G7c?OXQ7iaLfJ8|*%t@Wv0f47&BocoiRm(=IE;<w|0(jErOiesZu~Q!`ggVuCMg2rl>|`lc00kH|Df3yarN}*Ha+>?#$vzK+MijU;t%@?uI#vBd5i`aXjWLv2z(hzsn#6FB2}v@mKH3^i*mK&H!e6pDVcw55WKNZ``>MeBC&=Mzc;C&`T;B|buJ#mopS*OL$VDouL8?WQq-}ZhC9e&?*!+&VKn_`A-`*ga1o?3p-+>RRZ&E1-3WYam+C!V&6ruvQJnj_S4=RZ5vb7{#NrusnF0_T~xH{wU%MwtgU8M-Th!lArF;uP-UZQ79yMt#3fGnCt2&jqo3&wC;lfJ)kmsl7moD=%6mAY>giV~vZA{Ik_NsQ4r%EcH+0Y3*`v{8SkAvIO@|8)4h?j8_!b_{ABXPlL+nkRAkE~LM}OYIx6U_jAb6N4G*t7L?JG2k6)0q|$2Q@Vo%&_GeC%{`y3QUyy1H}eLI%Xpn|ll`6Wci<xwxHpJdR)3~umvh27z|<HTG4p0eiRf~2DI;dV0`{CimU>DkIQn*yMnB~Kb^9^t>3K#x`W!8g$W5k1<LqnGGx>cXcu|0sl%~*K*}(Z|Ls*fANgR%?1A5J}O|r+`a3x*D5O@Hn2M=qkCsj3!ETzq&#2@xjPPGwod*CcOwo*%!fE2TJ>MXU*LaD?82@q8jd*!hXrwyz&9I;%ht`lGEQkaIy3J4*i54e6}^TJBQogi9}5b7Cs#v{}dq47tZ;+Vrs0JV)DD<`%A$Pr$0h+ebRy{>tgJ9$ESmo`Y-*6vEVZy$n^7BV|L4vvTpvc+h|!9qMYwo0XDc+}7*j|bnD=?DrYj@T1`pD&Cla3ZUlq9XrLy4c%JFqQ-uXC|5e1mZQFHi+eY{Z$Hwy|BLpQQPgYov;ELRhLK+SsxjHxwJ!L(H#clHly{+Xa0}TY^eDyn886JIXnQ)>VBGdBx*s<paP|ebZtVK-_$|iWDO=wBT@atz)=lSBJ~K|lt3x}430YjdCsG}H1`bVrHNfTE%Ctl#X<gB^u~Kd5X35^X)8L%z~Wr^!!b%Z+NfMyZIHZUy^AJ@AS{Q<7Bl4KG?<zyx%%Pjy-eVMze%a=FGqQ&fFE2yHBqE9Gi)y|aTSF*ZmF+ln(aqeg(WL^{|z}3op~V85wXhn==sxeL-+^}oS+rp$l#e7I0EKRlP@eMf-F;mO~T5y2x|ZVbnLLlyY=v{D~o8rdO9^)@hX2^HiSC^arn)Gv@*?Hf^jsSPyjT{zsDvKc-2mpF=`Lb?H%ePG1TZSlSTLdCcV<+=-DxT`+m`jG9Y2u*%8JO9u|-Rwf+)=rQ;!j<MN-J#&xU55>hFW8{Kckl0M5G%^;3|Qs5vV4v-v1@P)=-FkV>{0-JbX|4Z69oh~-%H3Lp*nqWcv;3=EAe-ylm^-O^<w@kUSs}2A&g^PeSkG|sGw~)Jzf$CzTt8~RkKmf4f|Cqy(Z!<g~UlfrM#>KSnTjdIqxEyc7ujeK4dQh7?4>hz&;8|=QYh+>sIslpmfUhJB3RMydAG2r$1X=S>Jg%90ON@;gYhXQ7`GOkvqEibo9O{r1Z^zq~$!BBPKZVBG$D{L6(Ts2i0AyF-e3axoJsOxfZxKAPUhOu2mq~*VI3_pi1EH3cNel=gmB<&d?$JB}ZctrOXrv~trVq*?lsMrGC>3t|X*j<`a!Vj%$#ZtYpXE6k`!X@=7$P6Pci!rW<b`8&+q*MfK*2!)O*{ihQbP0wrw+;5xg2|Cb^`p38n!^6^OT8y^<(iQ&43CZt@5_Lpn_*U%I?<F{k8;2Z^L1N7F=AzVEy7~HTwJ0x@*hW$nG_b2+4A=d)ai4x~D5wT|kTRvkpnd>1XKJ?6|+L<F$<AkCL~zPH~ZHCa_~z3<ZW}p*sEsRGMRn1v#vbM(gh2*@EWg_wnvZ1@1BEhy5x0cEzik_P(V5xGNGwRMvFsGuS+;aW~%~3)sJI`QctTYhLsjNXQqX;A%JhW@~3$h6e6ouldiCVjx3fZg{gZ{h9q`$C3HKl_6nm6k@8;Vbv%1m`?&MKU^~^7;j2Yd#Dz_`^+$i!5tc*p&bO<27`?-QpA=u$gWo@AQ`*uz~r`~hB_F_xm>nEF)OtPVB#a&SjJPQFVP{X(*VPZFH%?T(`ZsmT(TrKtWxSqq6piYFS6`Zxf_R4Ra0W(-8|Gn(fLJGD?!3g?SU|%`!uz9DMkai)NHyONvx6(3TqDmLqT&>&izWT!8)N4fBFQ<LBRUgjK8r~91;!#4dJWU?dEO?h{q)@KX&kzQU@C?g&y-aA7vSA5v@#gymcK}ZvwM897;X>9E2NGt0+w+;LZu;wZv)WPo+W7w+L{(<Wd)5S3nS6t~*V7*HCYyq=C7(D>UZX5^C*oduQjc*@#&Rb2JN3>Zk0s^fhOK<I_0E08-TNCYF}lAeac^shXY$fJd#^tWw)BaU0CjMO1BzH8wjP4)_N<)k!_ziv?VB%#lb~>cJh>_1F^F_{w<RT+XdtT9<MrEM$@ws^xgW2)RCgR6{()D3M4kU^;;(0<!<CYk^O#x7}hLp=v_M4uOWBk@CdiY<)UzbJJTd;*hHw5Blj@F=+wNhtA^J0&cCY0l^xsjS%#Ad;#J{Hfu*?)VF#3+Ipx78CDP@Y39s$BsT`tNrB={FWiLmMriw()RjZWXy!XMW>Ph~c)+q9qnu#eflXuwV%^Qt$887(>IQXEZ$KiY91j|cl^sgrn-jrGGjVF8+)Q_P5kP=LfyH-_=ct=v2|Se>i)oh*s)*rjzj1dvA9_IGWYX!9*U_K)1j&iUNf$%52F=!h3EvlkP~Uf!Zk$f<HD{%~dWtBnd|~fVC<71c%2vDeUeqJ83MC{*-I)P-(aHYjeeh$Yv$kyF6cM5|II?2v_7*;CKiNI5q;D(ws;moy$juSEL&8S6J{AunJWq05(b`vhd@};k-9-^m@J^Zcl}L=uW%#uI`Xo4{JZ6|3;8|D-I^V3elxfyxQvBik2ARbX{#xJP9Tnt}ZmL{E2pLJ;gaiJDgYLf?#B4TivK0Af#h3z8IahG$wdVEkV(e0yi{i%QL73Y0La+eU*W6~O+&{;7SfqQOF-6j&tDCeECE4nJwN?Ze6v!>N4#{-Roga;R<?Hr+E}6R1!ghg@2*S~0_8Qr7d*yfDYz{C|lWazami})czVGEyz=f%Fhgg4Mb(~!0ZtPfJR!|+dG`t-ONbF*nSI%<YmetWN<Ry0y>!D%jNlK{QaRIj)a*e@Uc;9=g({rgU?J+w1ked7)ORw}42|ob_7#IS!t4tE`prwulpcTY%OD;3k-yl%1(#P`d(TjIkU84^6ISQs%!`e7q@ptfpt9zUX4+LGO@<Ft>@S;o-#6Lxj*}fRP4@EQ7^s+x!LpDhu>p>|u?6=1i9k^UYL{|C7ftV`ihMGg}MEG5jY>P-vl4*?P=@Cph#VRMRYmuGbIzn%bhF)O2;s+!wwGHt-A##j6F+13JVfP@G#4;ww%irAoCEDI-SR2Pu#_Qdp)0!mTfh1gM$8cd_T}&teS46`g&W!z{r6Tg1nax`b9k{yuS~5vTI$|7U&;UE!xIBT!=c=N9g=P-N@S_YY#&iuBm!+Ezqy^p77tlbFAQ~JJ`;+1E_OFQZZR;9J6;I^dol}Nm@)5qs;&r}Z42cK?UXQ27D|2oVYpI%x;Y{{{P}$gG)62bv8dd8*+7s{}9Tam(PzAOi32qvUW+4)fGSJbVZAr#-S-e&0ODqb+ergL%E_o=;Ia-F-)4BR`MzpS*jNA_1=d&pc7o^ll+Dl~sDI7hHM=iQZk_gZ~f;-2!m|VqxXD8%}r&^1GEM(`KGOi6miXQ1qnYLkt&&*2p1XvWGf|5ObuOU!xDeM|rDm2@14ky_sUoB}UOsfL$d=cG3=V)NTC)rOSfLtErb(!)A2(af!)UaV~La=(ZmY={w<X={YXeoIP_Nx#LE@9p#Q<q3-W0@|8-x@Ug6->fqr0sLdkY%={=OrtbntZtDi&jZOzKJ_eT;2jcRp;PHZStuW0w%6bjHKA_4e++rj8<T27+}n~j)%Kq^Xg~5w%2yq`yf_Jfwll-lEHSu0l__Fh=;C3<_WemBQEbpNYb6Of^||H38WNm#N}xc9KSB~BGh*G%IvnM^$xhmjf>IDk$WZK9q<{;tN$T4Z9E%?-Kn$##eeQTjB_Z9D!X6;nA`3YBn%b`tqD-uZ=10}{oPgMN5WDQgS;oC^(Eo@D-1h_4g=SJIgyP2ukXiX?r(`abnGXIytn<Tg@dFxR}ly3V}f)X{WjKyh`z{4YCP6%yUQk}_zgjs4^)XHP+nvf72R>uox&hk{N;5n5D$(sa7VmOb7hEb8ACx)rCq+dAI80s_>o#x`ab$nWAc}WX#l6-jr*TU)0UCvBd|kBk7=Q)rUDMw4MF1Y#}sSaiIMOg9Y-(d-SfS#r)LN+7Xv5p2+8iF*M)%%_NAvQtJ9y11~v6IoIULyH|48(7IX*io%i4exD6On<t)`j`YQ?AK)cR}yAcU)qV!bnfo^bAW{uz@Xq|BOyO*N#lX)1Uh?>IF`@nC6&8VR2!kTyRsm1pDew#Qf)navCm`Va!jwS(xois__`#l5(@>Kc`OP()GObuYM*>v`26%CPRZPSfAo|=#~FWr5PW_&U7HwHS(3QC@&0;LGljR_=1;qL@+!*mvEo{H1ds5@inlYLPfy>=vthZH4KHlpP90<OAFH@$E}Q3#97TjH0>CyHJyy`Xv5E!pS>q9F-l4V1>xJFqFzKGt4}E<Vsuu?NlH#g-1km;xh25GdSQ&%(R)L!*F8WX3NVqgFAV&dD+DL}4gaC^T9A&mq{YMyv>3YL>&kRlAxFjecG*bn;;nm2px*0;La*Wia0L=2OVg0tv>($gx}LT5GvC;HY|H@??W1DI8}R@*ariW?d`4?9clzk{sU!{}hJY;uyZlv>7D$YWu)gOcuqn#vi}KB|sP+dh62rN6F<UzVZj^o>2{cZzZWrQzbxkJJ}mi93mp%bl<CWUtxf31|C|XBQ1uAN==oEH_XIv&k#nP6;+h2|0rVmg&BvUw@4TnAi}d-rmLRW-Ivf@t6X|-<Uu(SU!XWHcz4L`*1~*mWU(H+T9`w&ur%T^+@}$DL-DEdDj-DRjPij(us~Ky&%2)eTQq|wc7zNV){bKW+Cy10&;$f;uIbGk7fT^x8iF%#;>(Dq%whv_;Gz3%Z-fNY|EqN~SLi%^)XPYVX2XRt`GqSRP3%u#-ej6^-!`V^3b{a+`6kCJe|2apk?CPy4s&3Z_u8-@*xF!<z*m)U2?9e~<xGcS)ueFg=8fevN!#6#FIB9o<?Q9p4!tnZkI;~QN^c!c8e%3WLOiFjev$JD*&-%UM%o>KF1q?(cmdur=S)Q#tlTcypQQXgm^G3Zb&1YNClYGmQ&Zj|ui*<6WeEG>Y>dDmief&vA{a(fa;ff>oRu+L26!@n?|9I{uQ;AX?;tNAubjpbK+Q^-0sd%<V!>kKpD$!8F;OZygFdGIGZ4MoF0QHzzW3e?2cJL2(g&C!8;TQv`;H1pk=*9s{O8)*qOKE0%r#qapUYT8`LDvNE0SuhJ6D#%Qd2Fm+!sTLs5?|;7=H&@z26Dzv=%<BdD)zEaKi52G=Ezlh5)ce>r)hp6;_IErGH?IohQmwiL<(Sa$c4AFbiF_GZB?n?{JKzKZ0PBi8_ED|3f1nk+VvQKM_*lq)3=W`sib7gy$m89ssz)ss##9M2(;GM^-119e!wm{$ng_sPq#ZeDeL7BcnnTj4c)FNm*_L;;gXMGksCHk06Pr-2mkfMxr-_8bN_s8DF9d-JhHa<LYRYnlGCtEHbLt$J@c#j0}*Q5SLk<zwiNCT(Wf=E~ueleKy;?^~?WowPgvpBN;j?-zm4)7*hTW6gkML>5nX*C(Scm6X>VWacB()^)c&syn3RxS8m5<5&zik>}Saz?e&)kaKL!B&tEvt0v7V@=nb8AFy^s_Mc_PRDk@@{2ZBZllZuLBD2wjc0M3=1U}F1KAfJ0x=Pw7Edu#{^1g0Hvp!3C;4krj3#4xmI<RAbzAP_u^6};Dhk$5?#cr2pl3ieK9I4X9shsKSMBx5=}%GlPN<LU~Vq~?`nSs3L4Petvj*e$*6Tn6z_{2klV=Yo$G-F-E8Rlz76=QvU4P%bTOM~FZT1+oazojOT%5FHBvCt<B20Ks8bmQ{3l=gOp{c({fJFr(MAaOh=$bBY2woAIE?dJ7c(fir0cSd<q6`VYato)kt9LV!nYU(Nrt6`{FxA~2TH6vL)6%;5)sSu_C|jXOVkrg&V-FpwIYg=GSIwfh(;0~k;lenGE7&5C<ZWrVaOl2II3=SV8)HHXBl<pm!~RGTh>e?EqvM2j@lfv_NFZa74=GRATaIiJ$!OV+LXRYh;ui&D*Eh8OcdL@Cx<87{^UUK}I$V+zfUfu4?U_Zi=Kr2R%N2^|-$fX$I6M>)t=D}*3*ZrX`>Hoddcb_c9@ZP<bi;!YYJHq!p{g4nbpIX9sCm7Wf7_YN5$SHZGx@b!BXj({JTxR^+`5;iN}PlZ?PF1e~^t1mn`#2gvkbruH<_`pOJU0GA_t=!j#B0u7&x3{;W`_O=nO9-mOUK{|Z<bHNgVmx{)!NY0op~*8rh0Mjpm1eBSIk8e0L7d!QGU)ZnnU)k9HIDD8O5RFHA3Joq!y`A_HWszkQPlvDFpSiF@e&s_I730Z<k}}Ns8ZW(-%X$I_ZxP48pb+wkwN^*7LJNd=?=g^0sMlQrPOO|C#C6(*KG*{#2!gNnjKYpr$*cQJzjy$)PH~SC#N>5ZW`<}fbaD;QaCuDaY%+(UsK;82nTm69}XDBP<TtTb+X^k(1-EkxzyC5u0Xv6Axz0ZH-dsFJF&3w9R~Mt$|$jPFOlJZfhGt6#DU@~6mu2n4B`+LaotMdkC!V}56sa8I@~O}g$d@=|03V4cLgZxJ`oc0%j149f@+cIZTAZzWGtC}4WRk{POHsVj&>N$7&_|2GW=pU3K=%wIUGHmF9g39Rn0s1hiKnb(_uqwgOKbMfE+=WDAP6dVi4KB3^AEf{M4bU8H*q?hV6O2sFBBOnsF;o2h^}PP9s$c@ylVyvOnV;*cRzdI5crsP}t~dFQkl>6N{F)PB<AZ760Q9Pelm~xn<8fCU<+1ezPFiQlKf>Y2UB$T=H0B^kX{dXikl4A>=k){Sz-Hu%J@r3PiVdXqzFmI#nAUi38(H#dOOKa~moxdqYUSZW|oE+hNBciPVrExsorWf)5$LvwmXot`T4b057NlK%j-EgkvXjtjYhzlv(~22s`a0ZG;g+%)k#XL~b`|qBf|fs#Jq<@x1VKAFrw)oOI9+hpjZL#4w9*tdMOv_)f9WD&J(PdI979%MO=ZZmTA}(Xw_X)orE|18NZB!*3E@lGHWcI3SH#U?V&rpqDtltacdIydc?z?x(muIM@urJ#CFZ-9N8S5+I9CCm3-A)*ld;Hrn<JZQnjZP7o%3J}SI-ljL~goYo-<+ei+@*$!!gB2PKbuXQv#US?)I=Ws-SNwJU-iz%ocm{QpZ*@Ug?c_@UU%W`c`4;zE&FuR<<-K8$Ofcrq`#QdH(%)p$*K2sOCS0FD2=Jr>)_e+H1vSp7eghzNe7yP>t=Ld)+wriAp#ufr{Y38Tm$w1*oDI*{$dwo_=kT8fCJ>*i7iirlm!E;3{pes??H0KDe&C)PE$qC@oZg2P>WEY6JqR(7j^q`}V-i>X!S;ga|IG0Bn%`c{M2ljMf-3<KYWyGDkEH1IASAIzy*X?Hv=@7tO#TJcY=^!OwC0=MROE6rRJJzu&4OAzRFL@%OU|ek+7&|?EmhrLlQqKo+ouan8Xujnr04$Op(gbM8W$Io_M6v-+*f*C|OxpyNMrz;5j$7s-o%(3%M_aFQwR|dyH;Hi#;nYlV1z1?`B=T4W0BU0Th<M{+5%D{y7#U4I+O3-jGr)W*EcAtOmPRZ+bX9C&BbG(W4KbRd<{_VkVSJ~jm#rdPp`#b+b6PxJu9J(Q3ilfYhM`5Y1Zz>=-8Qm@>9_NMJVx)9ZNW8V!CJ<H7Rhb3&o8Jk(04bV{6*2oBK=Sb$>GfnhlMTo6|@FJ$41ExXyOl!PhoCE79@t}P&Dwf9xI2B4TEuZGD?3D-iok$##T!s&CD0!E#xQN-Hx(45sIUShBf=sTnZyJhf+vHhsO}<R4X>6W98JF<DW&<;=dfj@*wL@Ika@=J6bBK1x=m&9hmg(D8%`$Gg#8>rXdN8iw|FnfeA!6+{s(~_&m4dH3d~9gI_2k4h1NrvIB|P2C*yAmsMyGG5=Qe6Zisq*;29YQSOg~%g+);%f~h7|FpdJiLja9343g8&bK;GNoH|f19$nmGb{$u2tOsLk6@VWsmO=nHcl~6QAIQg6C$`n!5UtOlH))c&;egXV1+|5Ku9cvLtz^wz%f`LM2HlCGT}(3BS)DTqA^KB-<U0d9D3tab2F1Vo@FW{=2=u*E%+U;{Ir_wVYj|weg2%YDeVq#WesCD*_@`^)l@kT%~w@wooP)z>9Nku9{gL*!kDj00iw;;wo*k}n|o|-L=H{#V_S(DK+_5Cq7K9PoU*B1*I1Wae9)Oaw`@7@dq`pO$U@?q^sqWR<_Hb+0G@lc56gXh{>E+KjP_xOu@JUiQD(mwAKgF{OGE}y5ERTBIRX~gh9}ZjVS<;d!qV~VB=ivo684HHs@d}IJ@AQ$Q?`K2l!?W`LTeYJ1h-|8$H|R<*zX<4A2*Y?JNh#VV$UXdVR!h%kA=_Ru483tQoe98s7h1;;h$adbEph8>T8^4J&anns6V}ad|v)`E;J7@vb;c7<F3?vI;N$@7TQ{9(5i1Bh)R^~Km>I3v3Zvi49c%{bVRh%LF61&mR!hG$N*J+b9pj<Jg{Pz%$2)sOAvl6{;---U}<M)eTnfM^hsxChk$Y<BT$1hWu?r9N0|~6YhWf*|0W!u*axNASA^!*`<uT^3x_ilj{JJ1Abtw7b&ivifR;0;C2nNvU|v0Vk6e#%03bWdy&iCKx!&NH+0^p;WiXO}lZoY_3yN5m%3?Rzi0|dWmy)Pzj|X6Hf@JW(50xqO6KTskgycw-5LZ&vLR4A00U?s|J-x&yGXH)DBq%((=Tdb&9jHLBu~I)Rw=>g93>C77C>O)2+;}qmuuQ7W=>>*OH2)>T#Uz7ZakhfekPhFmu#>QvHP8ne(~v>M`KC}&F~x{5i>!C>UKDgjP(NMKqzJh<`k%*<FKl|GduC9p&B*aHbcccA-LrH*O_3%v^vYWz!OfciHZ}8T02$|Mwe~$yu6F|X#Lxfu(CnnW8s`wIgak0p7`<qHn!+-r@PvecCLVA@(G4lRfv|MXF>_j@qMr$1-OcXa=)rtBZ3H^Jk$leLL?gs@JCnfDyP3YYPlMJB71fvW5MdO9&nkB#bA$R<#YOqPS_@ytL3ba&E)$uv8HRmZa!`okUfXr%y8dEq7@!nVy%#;I2+WXcLeONtlF1!Fily?RX*kMNERJYW;0zQydJRfde!*WTGb`KUQ~FA$YG-U(9nIJmI4jSzO?;MeRtt9mZeU*ei><I|U#os;7X@%jK4!Y0y~Sc=AX9i-D@)xJ%Vh(F9os7xU56NUuONFtfeckVSN@Y3mo{LF@_ReM0g)4nNhN)QC32jUb18B#s8QE@Ttx0$#%<AjtmEtU)|i{MbaB?D3D$1HuvdKpmIR~CN|Gl;O|D0{RT5n_8dNs!u!Bc&#C0I+rQQnwDv9T$y88cp@$^(kpqBgdR_1W5XGi|RdXNIYM^CP7AVcIPZSZvu-7q|nJyHA^1L@%8)`@Q;R^Ys$5i%TQR0R>rEyG1y2{^TfH;jNC*jy*5e3UpFcSBrW97|W6Mnqz9L6Jh4Ma#aVNa|B4$oj~8l(oo9qo|0UFnAyW=KWUr$X4KLJ_RPCgnRR&5u>yoFGtEPcY10zbUn5dTO=R8BrDWu^N_9-3L1M$>p(Qc8P<l4T_x>}U(m}}sl&Hkxc*kjfn1a!obIRS#_MD%ZWvK&N$~jrdjjR8!x`nu-m!vlVW~UCSyi!otK`mb&7$}Yj4l8t%(#h%inB{Yakm1qjG2K*0d5c|(It(SgZ&ke@t0cGhkZ^VXn9~nfKQs<%@^t&SLyA~<3_z%Jvc&l|Lrvzop@R14;!OoN0VAm{IH3aEksq00RxY$CRZe*j_@RcVEjUW#BFH&qPENx7_Rn`CMZOs_%U7G7AfLo0b2_q!_vAG90h!H11g|!hj|=85iuXk!2L)Br!qMDH0KOE^k65h*V%PwjO>5|r(*;qNR@CyMu5&Cm<fYdUEJ>OVdYmjE4%>%BRdXIh)4iUbnypZF7Vx?lUfBiFyXnLX=eYQ$bl_mc0U0bTk&+NJ{>uxor@*ZVD3R$_XSFB1D0+S*-_?$-3crH!DJah6ETel^uu5M;fJ(uj{6<IQPL+utnxe`8OCuAKP)2@y6|sS24j?X0t?;#v$ic4cD#mBInw^4ay{BBRw*=g9{NmJ9XjDa#RR#s<23{sj9dM=*zGW*@e;c-;`dzJ|1JEPzF*7Mi%}O#2)G%T1T?T=OgyAHbIVr8IqB#>Jsg#of4La(%jl>&p@L%`VeF`2DFDx5ZBPeNrAZRTw8PcjkP2O9bduP@Uw|d43`O8TFhVjNkK>r$t#z~S9?)xRIdZw)t;%t}GK(7cN1@eI=6UweP_9Mo)LAoGUnzd7pr%-JvKr@zWHYG<hh+;|dD%hWJEq-TKf!XEbE*xx!f{XeYMuR=XIDA@+SjEd<sB&neo7j6nL`o@62ikHj5MkO*T1Cz85mga8OI%p=j*P|gQQ`IztUW35j?4a|Ex_mHY{&}uYGlOSL4iwjS8J>WcZvP&(wudO)nlJr$9TCI<yl~%Ax57NMwbK2~3R92bpVOU#&*|B=z?UZED)WjV<YMPOpfrx`xmaB?Y`l>L+ACHhejm9+L?r!*qlu`&#&LG$TT(zm#MtvQ|0I3Y_RnTn@fF0S|t$iT`#u>~cX~g~H)XKB_>pvPfo^s|A8{EJTgUPOAj%UD`iFGFDDvi%%Dh2rj;%+BBp*d!fF&^sbr$%2e5BE6qfg%L^N0F`~h{6-ah^ZVWLCkmyX6sR%?hB1kuNE42OpKZbVh@PlCk5VG1Bz;?0SOClKPvn2fiD^C@S=q1_M3FZRi<~EuNcSd01A69t<Jt8N@E5fn_2sQaH4wjK@W|}@!@3*`JDz)*tn)p9pp_dLLmEf(&dhQDy)F!gj1121OX*@|M0;p4}v$<xrQfrmjp5Eq>4NXWJ!p!4uBm!Ua%Ghue=Bwe~OKtzE10l(neOtVsm9O@mWGR!=xm<Tp1fbgsp4#kGmOXp81Rq>hWdm?4^{>4Ih}PuKW_-c$u#x+cq@+(KRzn6_4ahQ*x9sg+>iOhPxUZ~72AR+AD?bN{w}_a)Q4)W7c;yoE5XfXb_ZSTYh(qgT{?4NT=<&LZv#at#zgu0awwEcIu>5|F?)U*SlnE&qYm3qGtBcvnU)w5O(QER{YjQaP`~$xu_(^W*o7JYyrur-ii@9%u+alX2UPc3YK)5QJh1(vr8;k@l*4RQDh@$=4;5wWvtz9IT`2}B50B3$<Q>!bXR9JB|S4iRi8D7Xa-{yHY?{EWQyMC3)YP`QqHdw)G4dG3FXklGwVF18pxr`XAP_C}}r8<dIC!dgm0A`>&MzekOK}+xUjU^NKC9&;taO$iLO`uMW#hKB-BIt%7{S40hr5PyAXYYD4SiHDvJ9o+`vYe4kHPq>Q9_|>*f7Iuv^Jf+ks`MAm(j+|VgEzX&v5mwxNRHtAGI}?$t8C9St@I?sA&=8v-~O$Ic~=dPR<-t~VD%Qk*s(^-|9ZVuZp2&yWAT;Ka)I3W5H%~xVrJg$0z#`nF}>{VaLTVCph}<Fqo+5Q!pK!8DBp!e5?X-V?FlF#Nbc(49D&^VT!63uzet%dIT-*cdXi~hncmI(@A@YiAyroiT?FjNZ6FT-QJ~HfY#gRCzaxX~Rc#xjYidDk$Hudy*ufsiz{l~*4Q)pn46SMjp1&}#`=LxXX|<u$5WLOY*Jy1%au4^6V~HB;h*9`+alM0IQ#5`w<G~6C9F<z{e8Uwd@H%JjT$i(x?vbveF@;6HTG=WPv=6IPA~Rc}eYiuYXgR!URQ&OMb5YX9`u+Jh(1(5#X4fUMh<AUZW+4}@j{Ky2<tF537p?$^UVJP}Poe5gF|Xzf&+V&8Q%7h%7(vrKQp<Vo$ui@DEy!^TmNs&c!pn!sqGFEB5t|6>t&n1y0XRLGPkNISGK}*$&^Kh_+qC|2JP)<?9Y24u6Q$09i%B4p9<0X#rj?%TSA6$e@J2klRg-ffZBls5Fk%E~uuIXUo8BM}7T{DgVkulm^PxpTsZQNkM`l2kvWi%>eZ=E{0g{~`fTXQ95ztyUZ!?Q&KEznCY@c58W%3D)z;N<Fybr*-QQKe&|B5s-weN*-?8GaOZKIe54c5cU^rzK&U_}WeW>he)Og9AY^`dhSC{fI!J~tlNLB)2Js2ghJY<du<DyZ#xY;t47q!1Ts`fBlM0;I~kD&wR#nZ#v;jWmA-r=b;pKTFJKGcvgy@eAPGK8PG&P_Xc2K6|JbOl^H0GnIlW9}qF_4XpjDkZ~b+B^rjIy3m_##+>wwY#(OXsds0)gEW<~K;QzBAqNqqrLvXgHZwap;b9UTQN$vgjDn!)qbv_|J|E1733iVyzGPnmPpgPb`><3dZ3@VRV#!HH`;ctrFNlW@s#3J@9&JjUW+6vsFoCX;Kn%uIlk`?nzzm40S59^1@(BiOm%L(byi`#KsO+;uLf_XQ7%P$5aj~%j0Cm!Anr}`Q_&%UfuI_@HWV5U`_Km0<9|yP>w?k)PO+M&tF-Gl@u(_H;YPaXsKGu}{59nGN+REhz-jR5)o}E&r=a!=<?TOG~7JLO@I6YO?$&Z$!)05c)M(r95KCI&h<E&{?^ehuM!k;rm>v0OkaB^uyK@oBdlM7K0-TX|y1ce6{=G@)W5bKp@X&|D>e6gRpY8e5-YNs&Jm%C8bQ~bD4sypJ@KOW94rpC)VRXL>NGEUjo>@QMq3}9LK@LG2ed5g)44#jF|Sq%cF6Z~5ShCUgXtzbvgp(=-fy`4A)q|u$1qAI<eZIH;tJK+?whrYJgo^(!iYIEh9LahTgyL-5b3$z15PT0XN!T}1)o1HOC4avmeJ7^`3cow~`vxPp85CKnef`}ul)Ajs_5{2*u1d_K4>OxlQq0*Yok4E-85hbKBo<t*nIH;SKHjhaS^N+IZ+e#2ArDI~-P_O<{gJJk>?NUP`hJfOuMU@K4@9?@ruCmfi6Y-o$=fQwP>F*gDl9ni?AlqMgkVya*58;+iY2}uIyl%1WAHWK#P7`u#8=@jkdX=PtIsj!I1U_pQUpoIdNQLOYEjA2EpGOCvok~76L<}a1>Lu<_i$d6sk=SZ~reGbF{c$+8d3q1Y&_%I)_`7R;nPK_V^0~?*BxEyzB)&CqW6DOnnJ$UeQJB$Eq~vvRuk+k$-aTnuhRfTtlx(DO(|76<XX~8ezx9U?5#F%OP7kJ!8i{sqv2++IuryF$JqSJ??H-I=83JnK6elXMOsNgoyQ@V6F`K1lM<CkLp~q~1uAgp{l$n|3$%qEn;NqXspJM;uTwMZ@0;vL>A@Ny}xDA-^;DLZ>X#zL-;TI^x0qM0NH$n<o%z6MY86=BgEHJFVs6(j)$gCGNLeac<JQNTfh?g-kA%oAdJ`_uUOh@L${Wj%xbjtnhc!5ep{JpjG<n(oI|L&XHMo!*t%FQ{W%XRIU8>YWYZqB!T?JD<btE@ATQ*+t*mpwhP<U#JUO<wLtc1~Y+nV#tCxvPEK)~-2kV`Z4i-HpA|WN(-4o3mfmw)<P|D>K~YmNsNneB4FM|MVUCRMuAFXTz1d3^~g+eoSBH%v;NPQD^ofJoZS!6Y(xEBqkzqqZ#0j;W2y^5OtGbD0$VEc_%8>LN!^rS#M*3tPIdNwqayXIW@1@;K$JT19X5|4C%odz_F1Vk^s_M&2UB}CHNSsn3$MkBm}DKP+7e-`|f8}Ty!8v@PHtqL;auA_nnv3HC5l{)~ffTQ*Nu@)pfdmdj<$n5n0i6V++DYIiZX%s1`uA#+`Gk91`6qM_Gsp6tY>Cjj5$r)oAI&3m~X6oa9Nac5~EDu33B}znYK7i+Ni7nh#B~wU%1$N-fopRWu)uW8*{f;6uZ~syXqG$LhtkJNLGA_7IKB%t+HXKsLGYR>K<ccIO^KU87^RzTLM5hUjN3u-w$$cXpyT=a}EK`MuR~`*&FNj<$Bq8#{FWHaoZb(9Ml;f%fip+wFIA&Mu-deO8_bN4^bJBC?hwK@>ugnKB@|S<fxCpoOJHL&9R=(A+$hrJPU&=s|rrFdL~*@<1d>|IB2)2LLu2Sp)2J5QOwV^Z`vA&ZJ5O4CJZZFmN;me3D_UR?UVp5<W(%d738V=mJMo11BkHFf&b)f>NvD(6yB6%xD%CGmOPFEyq55agp*uEsVlosC;zPXr-hJPvJ=%OH~Sr%FEIPX=!TITG_k^F8Catrb&cZE)t1^)GVKgMoA$dxI#i6XLWKoqZa`LlmdEdwM1xeSjdtT*l4LWx=;<8Wi%i<EQE!OEM7Q5=AELz%LGON11=B3p#dckgtDBFK%!6}Dd~(zp9_!)38fYWQQ~zhAE<m-14Bt+zY!=H6BsxG;;HCG`RGiOQU;IBgH7vtkip)R3X;lHm?U^s(A<z24MW(S$rSA%5PGOXz3Z#|uZe5nRI?ddW6cTXX4h<*oz{FkKp&T#p>N#h?a58vyxR7mvznRQ+MSFHX9}E1eBEwn08Nvdl0`YCM}p9izq1)Ly|aoblUjVXvI2MMK)?9Qjwu?uP6M}WBHvC&xp`}*KX`0!HqFgwz&MIT>RPdRbE26i_Rj9O%}%EkQ#$lRE<f5t%&YB~JI<k2$BikP`a{EGr_%xTw3_*gzZn@B4;c@Ls!MU9(7XH}{DhpND_Z<EZD^1@9?yga<CDk^dQsc<+3DFb6SSz9*ikV-0l`4QH{(JfS3!H!A{{zPTqtlqVCQ0D0;7NdkA(%rM8{%6qT^9uG0~w&pnwt>3l2oMSnPy^qk5=(w0!8H;=$P6D29m73P}~63<mQGNSL6qrw|Hlgzza?{3I4WjEpt0xZ-sl9t>P$JYb}fD9}L>0b1Zs!IMltqqj^FXh>-JJO&nx^;$ln2_rwhsWUg%YoLR1f$o^C(b2s&Oe!`idv|O64IQ2iCY_?|Z@11D9THGD1SS%%YPotOgHl4GGEc;5)Z0i4D;i8!7FJYJSRu)b5Coq>=5dfnk7Px}gkL1-apVSo$Vj9>)_WqKhhp+sxlkjx5R_o75fhH)<UNrj8mU+)C@iHQfS{Oc0Zc_>xoN-}TquU2S&&R5lq^BRJk|>H@Bpx(Kmp-_@GK042V!A76c8>MhT*|rPEI7Yp&`)WpyY*NjEt-|g0UV0N(O|vBV(_3jGz5#GQ);p?OE#TmMnAeD%+*$m~(jx;|=Qn4-S$i=EJX-W#@qEBq|Y|o9YfDDh@A-7iX;zwHBv=#(Nlu6#2Y$!ak&rlQ()FBc%{G3+qBUIXTfNPDUd!P)IdsprNrcSjf_aCkX)gP!$4B)C3ZGqmb%@=RpENLPGLPNJ7}k%UYua_lZ-IqNHBdjDw=}OqH#M8}#zEY)#WfDM}3`27DqM8_#l@rpejjsauADV`Fv7ECXj^AtC%hra&GV1!<t500a`b)Tre->SeT+hlMmD3y=>FllQ?G7^&<=U?2)3qA+?H3Av1f6g-GcmTxVO=i-r^76~jM#Q+CdT2_k$7RKUn5z>qx8)gp$k&$f_Bjcw_Fr%-OF8sC7d7fl699_mBQke)Vqrl6g7Y}8-kuVREgpb3U5Ff6!LdxXA0aTJQf?2tAt>qLi$wY|!8}JaUm(@7xIFkdEX*kL=&*bB^vW;9yKl2#cvB!{+9($u_%F=~8wkb|wcxp{*N#t8;XwKP9^TSTp)3sDxcKa?LMWLuTXgH}GlvQtIg0f7O$_Dt6`CuXMt%PuFh!UuW<d2fBmz6GSDtRR(pCZgxl439dVQG-CmV?y?v@rY^r?T8+wsN71uU)D87ovnoSzk(hCMP!=wS1HEQKr&sDmK+i6En=udSzp$if+9rdpcxa$G)4r=#ROb4L{qnKiwv)H`b=?8rhv|?4CE96(747+t;pC=4W-<K9{@sZo_o-Z{1IB#(r<z{#`bQ`q}Mpo3A6TH+9bCZ2Ib6|Jx>SHoB@?ZCmSa)^_R^n|9;x;$t#%Tz0+g`|t1@72P`K{8#ke*IlQ*yZr9$E!CA**Y{oT`uk$KHgrelwsD;IW^+Vc%w(_2`kCC=k$LOp{)@W(_>S#bYGcD+#B`t7jhAbBCKh8NBMV-1LdZ>Bm%pvU_2qB$<we(cIUPHrYdT&2Pj|j;JKeSR_HVn(>FCWJa=-U>YyFPdp510@qI1r<^mnddvRiljh7Ma}ZJF6vek%Sas!Mdo)-Ol*rjB?2^Kl=Ms6{Gb|9H5^cF{Cd<Pq{vGe%q>bF=e)_bPV3dsa>M<(#{}Hm@$bb~7t)a&lvCYwTRNSKn84H&<Jkx1Ig58~W?2)6d7%#@u+Fz1wed%v453C;BAjdw4{CIYSuwjzn4Ay3kZpcIE1ZE*(i4V#D3ZrJH|qm(sTXRn`5wZ)0Tlo>at_Ez7BA%gWX$TwY$-F>5P(v9)aHlHq=~mcH(A+x@k*e)q~OyJduqT`*b|8q7t8G0bQ^wK5)$U24p;IksxyXf-5QE2_amp%w;{p-};s_^7ls>#Rlu00AHYLvk1(8jwdMGKn<JqBLxN6a!0ANlwF~2q_X314;;FFoO&N2ox9r8W>F&5CH#q0gQe#U4R5$s9+RDe%Ue*k@lmI2@Dzad+aTWIV&T-7193oH@Ot{H=aPGYS@4U({0u~VS5ZjKv*}IMkgSrRKNgIW*y}MNk@Wa$0w<V&A0lYmTW+mLuvX!1@j-#cu>MUFKzjzfZ`078sA4yC(y?U&_%%@1WO0Qu$(t2jcTF^6Oy6-Y~Ue5!lZDL?qj&%KNTNptReu!TWj9t0DL4^tURXc;;SG5)sPf+csLr~->9r=q*3V_V;<(z!wdMDoXVhJ{W&JVq|e$4md7RQ$IJ-*l)4!Zz`|$c1_7J2U~ZL;YD0&CKn>8H?kze905kM=m8keFe6i#tw4jiG%CH^Pck8GR%kX~=7bkV2*{20n*yFVWc*@Q$C(3u`C6t<$dT-7CmcJNHD}rn=JY7DIhO7j2N$Frx@rBO`*^QL~x+vU0RBJ%h|83ieolk-pffW+VPqV(09tWuW?J%!@z`^wYD$<OadZIP##iqf3T;~?GNNQ0F!%SxXyNZ7c{q1RdTISDd_%`FF1871G301?$8;F$~oSE@6vK<$8;3Z`2F)Ra8G4TIfX;H(Iu)<B{oc>NAiZ#l&|L*1p$)uxMUMbg>|IJ*D0A7cSkh?QeuCz*h=W6a%g*Ik^23l==4}0C$QHZA-a(*l^LLMrNKqYOVJB088J$v)3tslvS06XO2f|3>eNNwR|_cXH`I$8a^`AU*d(;{XE`;sU~$BaAX9~WBEqoiK6GW&KT5%oE9v_eY+`~IjMt}T(28Z<>Yq55k)Ch>);UKT7_Y8!BrMEESML}9<cx-J+NPYn`UDyNBAUlIq5QV3+42)2{VM-vaoB8^WEv?#$wjnxSXGJ?w(mO|>^6?6h9*qT5uqCZVxuMQA2XKw7K!U7&a4RK5GQq$BmH>ffr5y%IjYLq@>9;6=R7$$()n9ZHi%5GHndnu6?1~Isnqf;6i+Hba-)dG9;VYQgq$Fu`yC^DB0d^a2z<PCfsHF!%`v*9R7vuTY?<dY`Q+sL~uPL9QG94tXAG1kRTna?J@PjV`868c*F^P`leGJeqWR?yz#4jHE+y6>RURptCgAO4`0IbIYePbp1Nx_G|f*(+>DKKs>qi44j-m`-z2Gn*^WA0xo_TaIh4{<c6Ng%5>3`EDUc7{9U_fBVGNmRYi2mc2bR;t3k^Ng_$!(m!x1O#%tI$)5RU>6SvQGYNYw{IH$7xdF?Ao)O2Ijc}4!qO$9_`bQ{4KWzazQ18*kA1ugmkb-!>5L04&xPm2jg2d#+e|kC*yJslOh;GvHy1?YX*kPcg<7YgwRksep75lZMscEKIcFfe-cj&6MUdCr*ANsf4Kq~<r?$46i&w8z*XM<0~(Zmr-dsT00cu&cPEXc#?@`KMZCOpnDf`yNofdMljQR?rpY!`9mQXIVp$Yvn{kWu&WX=g*mhseuYw)uwZW=R8LdF4Jkau`#NZCVwDN4drf_AE|-1-iI9Oud48SEo_3<3$`xslz$UvhYe!<%<p{(YHmMr1e%FVjwFucs-{5{m0(5?r>MItwx5H7%K~KUv-0Ru3KLrfZu{f$^4WaliY8La7ShFhwi<TOJJKID!Y0}Jw?YOSfVD{tBUaqG^Al+cuMJa7Ub~-zk(>Yb4N=MkG=Z{Ru<VFRTt|983;#;0XC`~a%5p<q~u=+U;0G~F=5{rW^4VFpvp}XA*TvUd7@oN1VBuRfrXND@=ggwEaOJd0AwzOGQ!_k%)f9Kb#9awtAQ?k`5!^|A2-f(N=qp6^p?R0?0;x%r#bLrgP@wvCz?u~^N&aCId5MmPyFHKBZj(Ys&w77Dyc?*?h=@+Z^&o)m(YRQ3Yw_o)Sn~H)ob0LBT@=YHIs+J8BDPo^D+xA5-)uOgov&XwnO~`N3rWl_s9;fQ0)^(`6U@RupO%d&=3@LTO<hWjL#WKmZrNNkimXXCWtTlJ`9IO@9P}#ZxX=-%CNrANzm{da3xW;Mcd-TMH*)(69kO-6q!g>TF^qFO!V<j)+pHCp$TVbUSgEWsvfSit~3#aijvIgxgsL5N;9k&BPMv4Pg!nGp3UpDu}D}M?=#D4I3zpYwE3?Ei3lg~<?m7^02tWMNiVoG36oW;4V4Z&Ai__yBK-yuI46$|Hj6v1wju9wm(vVh-Ufq469sqH*foU5uwEAwSXN;V0#*&P#!I|Y-vgD1>!r;*T0^T4TO(C#iiow#E==6dkwriJ1R0AK6sas&)Z`0<#wq%nD{cfH$_g-;bM4g2BCja&(}y>pG2|7Q=Pg+g9nvTR#daVnyt>VffXJ`@5EPY2(6W3kuwI^xQ>JhTPL#F<JI|$ESKx?i=(;}v0A*gzPu0R_SZLQ+LKOW~*g6`%xL__J{5cM$CL^>WGyJ=BJdJmOu>AaA2)_3=HKsw)I{@^mn;9vR863atRHN7p^poXc;EAP<!_8LDH%5>9QMtH96MIA|3X8eL)i=F+kt}6ff<jwn^t)a*8RJU;k!t`j)S~yvIsUJRI<NtfF#QcMzcCx*l$vWO^2{AMBVu%Auyj3wb`g2bdA0p(DQ7&`6$CY+`YL8X{9h4D;w*V_`25C~g@-WbD^Af2aW@35HADRplFhbHFF^RBW*d;=a>50P%17z8IKd3y5KCdE*_(8)`=Ia~`&?2r(S{uL{V7!@^9vKEswo8r$TunLp<NYA+Zlw=Y-hjdalz15lTP$@iF&m9A(F3xKRxJs!~`CDoftmjeMk?KI#vk_jCZE}Auei#Kz!UrB_jcM8Yt3Y!n_Vx3XwHX%FPg_q5ch6Y`^GTGxa&qoDXBn0ak*yz|SyfViIs!F^<b3`0VEF`uokiDvT{7<y9vB6UY5h2mfgiNHWkXDqOD*nG6yK_r;ZV6q!xU<ddoq`=z%?Vsn<pgmFNM&AFFE!<5*p{W!#6#E=%!gX|#AiR}(&kzpa*p5uhdd-iW@qRdanVL%9`A3csq|HW8U5j-I2`8fu*X*pMEF*PMsqHC6eQ`J2lX+$@VdCdT<41lHIZ~}U{i3#jo4%`*$DE*h51=>f#Q1n!q9FLh+Y9x)OYN196f|2>2jS)L9gAa<_REULdH7?=APF_|_g<o2u5060vIk0a|XhI3ThiNOn2T2w#M_Xl@EiuZ#<$Gvmb-tWp_?;_CaOj9Z6JS)-kaJTt9!%$M-@heStpep33C-z;T<)Bo;&9##WYcIpQ<w~6i^eUh)o2aLWQmYgNoLI^9u}sD*6RdOGp-NJ-Gp>Ro;EpJ-Ivitp^k{mRXkyeSG<kS0A)nf^MOUP1gc8#g|bPZ`q-mOGy|evrt|U&JV+<QXZz`?B|+R}kdG)-1fZotM<MYu)sOT2ZOkpnKAL6Ow_{?J>xoj~(H<t#hU;7|N7o;TnLG|m$Cy3a&WTOl>mQ_1%~|)ll6f}U_|!LzSjx}_6wF#|4TWYwyj%kZC<LcG0w5tf6(93QU18`tHK7U22D6gboJB9PLT-6kHHjR?&mNp`%(j{5=|_DdZK3x<aLxHJC{#cq>ySYVO~6<nzxsF_zr)Gd$)L5Uio1P!#n=OjI)YJ20j{Xd*Jz!67*39K<rr0378|t=!t!SzQJ}h;W7M7$u<h!OIW8nJ@Il{&-+PS2FS06r_ouRAXkL6rFV?@LbR6^|q5|qXzCwPoqYYojkFk+#PY+0Ho~w#H>2DX^yh;v8F>mp~Jr$BYiekBx6wBZ@of-kniZC!hcbUk0X*d%7_}yN29j-GoEA0%G^A(`BWB|Isj-TYkos8dTfOzr?5ID6{khJfu=dxW*Qx}0U4($~~7$-J88L?FVFJn<@^ca<(&KL~M908LP#4d9i5^Ur+)Y;TtL%Mj^{Fmop^sNG7AxT~5?c-r05bbcT-y>c06x4sLzD<I_jkD;C@y<`8Bh0LG4t@MQ>XThq<Q9#|P8l?<Yg$?feb3C;@^&Mp8CVRM|Da+!JH1KV3~f@OHaZ7=dAxYQ^C-?-#immk!`?<h1)RK%+o#)K7|f9#D=(V4pdL2Vz11MgWkVNEK*?o$I-T9DYY6Q%k?ZafQkBwKcNfLE5CmQcJitD!p8H;qO&6xl3%4~38-bW;0MVi7U+u!g{_pWkk71r_gQj(;WOR<VRO!+ho$*fN4*P>De2-t{l-nI=WpajBRT=z0H?ciUFxt{~9$$7PTmzg3D7j_}227$Ik{w4R^Fdk504+B&PXr^CaOAGC5aBab<dBX_Lc8<fT(YfD5>C=Hl4eriH%)v28`_}d=x8^3q$m#M)svoMxakRR*8mSwIIeT7#xNovLslpPpcxFh)KK75K|!>R)ELJ6r>WwO(l4IvrBUMMAiZ90C%(rNZ}xUM8E^*9af1R{?)msDyMboj^df$6D+lGo0AWs{ZA`!7Fv*8~=Vdlzwx}GpRP&?l3mG5ih@n9Q#hjYzNmCM2_6|t!dvml2oquVE$TAo-W&&4Ju%te%7xHM2jwM>6L7SNp0pus9J^Yg!xy|=6;>451zdoDAm|yJ*Zgw%k+{SHatIe872J51)pUstlS98nWdXpX)bLR6G>rr<{Tc+S?-4i1!Qlw24q}M5CE!f6f4ZM!LfwrjFguBi&834J|MRjm8q-FzDQ4aWmZ+(4SZk?V*RJh@N8{^}T)JeKRz{V-D?JId%qIo|rI0`_NAesREf^+QdImfpOL3_%ijO_TG%1jmLc{u=axuO5S>Gr-I{cp~~0J8Y%e33d~lxR*;#Dx}miB;KbXQH;GzQGTu+-%f}Drixvc3cq||1MU3d&~qqie3c}HQdKhmHJ8oKx6@yVu`B1K4ru?bgXiv&c@>065Cucd4Nh~GrPMS&-##W9b|!<C3xMvEN#1)Kc~X;hSVu5*moD_iWOd9#(3tLVCnqGF8u!4$j~`{wQ1D!#rJ>!Iec_b9QVgJnbCn>;u8|-Z)sLXy6G|0a!0+D!ql!ypsSXL_e=mqC>7Ah-G{{24fe7LuHQnyVy0tb+Mky!EydD{=h#<lNs&-vqYGs~a;E3eERg@PA`>Z~|D#YOiMPR8H+>+oq+PB`&|0w2hTSH?yMf1yA}7L}ywA==#KE=qr;f>z;$+nI{ecKfTBr7l_W6hTbEy;>941(%@0VG3O=_5x!<l=+d9p*ifa5*IFt9xf64%ISal>TOnmDZzDv360Eudz7SWAk-q5&x&b+AMskh)B1jhs&4q%9lT6^&W+Yi}mA`V#^AJ?)zo%cl&stw0^IFaULN7pJv~q>(iL%A{h#81vJ{D%x)ttdE#L4hbbjGOPi&bzKI}?_<P1bDIbs8jOH(k1`r6P)25hh?!4KM$C8cUm#fBS)0>WguQ7~6b?@IV2k#|p)Vl!ZOvSSX_@e}NPl<q@bSNb{M$^8QkpjS0N#%m==iw7E|51q3x<YyK@=-O+Np;2QvzZ(_WKBpDaW*=aTG#7JD&ao>*ORcf=Bc5P(6wh*~^{qw~epZpYcM>qa0&%a!UtC#pK7I;7KW?kj5JrEHVRXmMlO%K!-Wy1cI0(ZvkwlJS?@K=c-`teJU>@(}fc70i-XmwGa~I`v3O}$Fia&H-Qjw!s>u6%BenF=D!P-YDr><&9!Z~CBQ-1q4^y)W^e^3S#-Mj@i>|QYdkZN@O<Iom8wQ+$6tejN*vK#!%gE^g0shPbyDLHCFLB5qGaClq8^4D6bEuy<Ks^AM;Wt{m>Tln9A%ah%81T14!E8{_}_k;bWv9xv^3R)tm2Fr2Ck^Muv=D<W@|kHh8#g=MX|v(+$D#P+0wNXd&<AI3VpH!-C0@@qm*Uta6Z{nm%Phhm6$%bgh23!By9)$V>*1VO30|p+QTqu8s|7@W}Se;OEN0OQ(-724WuQjB72aCCT0@!+9mXsMBOUT<dIbqbRatKZ-?Xcc%6-s<O7DQBnyf68J4kEf0x-(&zDgkBwhsPAW|i@P451p(eF+sI2i)E%J38E9<qqG%_wi>db21Tl6e_S0*2PBIZHsiGOzu92{ZQ#yoUu~Kc!X+8G4?fSbFTm1E!pgfMK0`yGDF_#s=2-un_|8Z}rUtYpjs+k&|mxal@hY<0)9)<c3>_X9`ffX^JpNnhQ0X5KXk4h(*pRFF3c3g1OwPoTgD+6Y8~;A@~*Y3XMcThvvzWIu(~nD}{GZ!E_^~Xju|%?p%u`RGHuT5*4kz9rCGr>P#J)@eFa;0Z&srCuv&CesOB?12S&;wBi_1wPba?KeWwI8UZ3Q4ge&L0?qgBDS`jMBZCzFw@b^n8tY=SmO&SfF}OU7pv8{%Xv(DS*aChB1yMT{UIPJz0*`-PjeehDsLYWUT;_z;9SoWhH%KQbN^mKRrGy&#Tw((Z@KPi&6)n>5+8E*-n}k@2BjQoaRSudUiA7z_igKWD)FMeW8FZ9WPcC=6X+sKB#7JYV4<bd1wjDCMY7__uxRQtN@d#e602;vcdIHhW5n%oy??xZd`2ePx3D^EEUzbB@4~u^7?za+#fW~LaTC)kWuq2$>LCT(#palJM03MA6yh6{*0&|l<5bwL?0!(=L>cF3Fseu4j(C}%K|AK8@Ivr))Oi=j$hi*U3IlEOKMjX@{>!Hj`56`sTZ{slz0_(ZGDW-`nu9LIXMPn5y%l>)}>LEgjv5mYSct71j?=CT%5=9uLzO4Pc6AIgSd%Nh$#;+i2d4Jg^Fald{XtRUz*){+K*Y^OjvV5vJ)rwf4Qu9Yk>;GbTz1Zc8Wbgqu*)(&Z^~dzWK>v}-^*}MC9=Rd_JO?sRFv2wIIUv}^hjuXSjr|~gnP}~rgPz6MCHtm{K>q{W7*=bmHg}V*X^?=2KV7ejQ7ch-j?fNAS8;$P*ii`)tE&Xpyk&_b-vow&%8(KS)A4*S#f2|Q5KlX?5)-oxFsD)^l14^AJO{3}T5$a+c4Y$J71D9G8b7ikzggF0_X+8w9!!=Ewr<k#G+`v(_3Eyk1pH6$54nucKqB#{&IUE?FRTcw2~sSlL+;}3L+usM+8laXdu5V>J@`kR+=&2B6>(acqu<A#nueRtqClZM75+VXQi9t02N2Syp^bB256R5fY>zCBGJrS{S_`rNedA-A5s#*uRHc0}Fq88rpSWhHIZOU@67`Qs?jbuMC9@0{OY9io!^I>3D5o!L+YXwPJLkdJ83gjbHFuffCq7NmLdmb0th#mcQ;6%>@W#xq6BvsYg!rW<I)iu(TtZij*lA3D3{V{rhbB0FED?e%O8#8sC`$Y^hnyS%#SA=sne3b%lT&KXJCSh0t7yvk4C+Gn`*kC(@YFQ$A<6<*aLjK5Y}K+~I7DFBwuu4f^bW}>rUt5{AE!7*GJYb$^>iJPFQ=K{Zcs=FLGOb7ByhautHp}jal|o3dHOWmDuC;<uY^x5-1^(4wy>3Rf<Cgl`o_lh>SI|~?nG0s2!W3(ZO5*AoFF>Md@f7-4$-0)Ypp~%(#fQTs!=y1Bk~=Jj@Lp~DbB40FWW3SjE3-2fHwnJ`><d_>r7R<uV`<E^9r1Po8{I6z%<*4zl)jmsQS&k8D4e=Bk_n_+7PD~iTX7<D#>THjPssnra|geWw0l1r;NiB6*8hA189NSq~*CN8g<IA>2weln_meZi>P71<YgBqZ9+tKze;yb>?Gk=w7}B9ogUA0*Cq_HXR-+%%c4y5OHw1=*!C2qu72p{RQ2P<l$f4~FBa&{m?6F<N-PZ4=`$iV99j<wD1!;D1*)lR)TU&nM1UhPqh1wUPAK!G?4}g|Cw-oKaVK^E`1j7Y6})o#X=Gdb4}k)}nDpYg^hK(}#?I(kR=AuSNi>nj@QahF2F}mMrKKK}l!ia?W9HJi1U4V=HROKFPnzNSo_!INr7;dKfg?{@yEL7!vzy22$Dlc8K78dIC6Q`C3ctem3B^;({~-Gu<P2xo9$Ec$lV?G+ThA^mzuAsYp~QRac&B{`?CAw=ZMejoK!?kX)I7*cHy8r|^g@Y8)Fu>KW%;4XgVn4)sCe_iH|7doQ^J4SPelm@f+sQn;_)I0^EGnI`VdQOT9m!821=ZE@DI8I9trv2KWre%S45!i98q1kz~afE>9$oFIk?obs=6Z8RK!4XJZ0q$)v!NX;61-qQ=`X8G`PP%&i5}VF|=nmvmnxa0gt2PSEg7q6cHiu0wOott}TTWD{Y=FQxP%u#jeqj63Ra+!2WDN74M7)mUT2PBGiL`wVI*3;Gs7F3wwzCNY572Y!V-n7&_6twLaujp6_Z#ht5DR5%b1Y-0U{S%`Y1?eip9sA<-eD6K|sFYejno^$WjUM2W#R7BMj|@2CU#&D15VIx6HfnYwPtgUJN7nO}xnXzMIuUb#I?KIXavtXzWpg8F<M`q%ufIjE%jLC@H_LQrY*hfXClsmlcMo3%7U*p0pD7`6eBMENfoerS^CoGP_K&>?_*dWy8x%ZxK#i}Jxv1AAMU2~?=y2TmYXP(}_~=9qom&17PPQ@(TtaMrF}IrnBp{%3>}5{B}*L_u0O=_bl<&qT-}H2!M7bp=tFn%dwSJ0o9PHsRX7x*jQ~)9oJ}l!qxQ=0csYXth!WOk@<!h%K&b7S88>3WA6cJz{BgxQIg9eghjMt;%dMB~w3Rt`%1>UD462)3yz3V#qDF=rln>bvW1?){8mtv<~<W#i^J-E~`)3fY@QlN^Txdo=5F&fST{7Suw6gK|TohhgccL=g9K5DNz?g2mwA6bGpc#j_NEW=uPTeb>@|VMpXbXcpu7T4k5AN%nLw!5`n#aaopVJbmOPHK*B!p^530RAd)Kq`UZt>42Bp7VF72w;47=*36r-tt1S7?)%k@+yqXNZRaXDR!fEkqS^3bKz)H*el^OW*HrX_QSlrD}4GD<;kbo68_((ib)zJnOi;@@@T2YtSt4fA4HI~DQ1aMO!mq>##E+5=gi9@WE%-pxJ>pg<VA)+0P9kJB9%sra~2Uc)A9fb>m0M)}S?*xSY4SP^5h~QGXFNK*Mxofi=iSr>NJ74Ss^Ry<~*y1_#0({Om;sg=|$1otkLS-HVGA|*0sM%U$ul`A~qj9PT^@ppu`a@778R6}Qx&cAzdAm(pP<tG$iChCE4wLY3=;%6%BYc#f@DKL8K1Q@}A^`UdEO!h-5ww7(fE&ISx{EJkP9qQxy51I~RT|o<+`$mD9BOJ607u6YPwe%+Dgmz0z>GhkSm_96fvo_u2*_JCzJ1ivmbmY6V>zFDnI}cZ)VWh|v3e8#5oX9iPb35LZW5h;2>I|g#4&;~Mh*z5Mj>XrdwEy$E{!VU@yj=3Nu2&PEmsN6?5@o6TE?)PBORv>Y6Zkd5xi!uO&_g@ryK3*4&ozFsS&m^&nH#(*4&g-`MZ8~TAO~Iw{j95(7kAN`4>r|!9Y&*7ITLJg4;y)k$-KKV5qo<Zt|e3k6FeSlDs2k`2M|6U=6z&&R3J+DfhQ+M815jDXqFyji>n>0rw$TG@^V<Gh=j6{@GSg$7uBVs`*s$I3m)!fnSBlJAm$i^*WrwcehmzUu+B-!9jZ@jGqMT>&#j@G&PF}&Vs?*)coc0wk})sZ20vW4jmd0WdB7acz3=-WZFMe)f0XJ0co#Dpvj+s;k69;kL&mW{ZZ#c?n3Y5*e2f4!b|Tn3$CvdFZjp=7bq1&xBLFEe{=PBDno-fkTiwI*A-^i6b^*-C{zUATv*ztE-aP7O<|$8#q5Oz$VyK!rismo&}gntY*aoVN6@p4Cqj=+39x_yC4&o@;5^gYxB?ndFNhSKTpJf7)D`(AmWP(iG^WIWSrx7!c<!vSp;CSjcH`J+qbyeV=Otk#WN99L`3Vu$3g$Rg8Q^Fy(+eV*x)3b?QKmGBIRnmZK6s%a7<7#IX=pqG)-91hZB&0yvL3e8=I3?C-J0+0G(E3J?8&EZ)b`itA3Eo09Hc!}QG(faF<XTY#(auU#@{Hk(0^F~w`D16GuGJ?o#TA?dFMdo1We;FfB;yahFC9HG^_iPL1X$MtBSM~>w42a7OFmXYMPU;;|P~p`2J<m-F9%UCQ}07o8negBa}498ULVo4BbX1lj<lFx5>?;JZzF$k;;=eyeW?Zo|G4tDe&^I>~_tr5YXf;X+aaG+`j^&ps23^=%_OZqifSH_Ls%hg6_)SavqK|z*CNx`X0o9jlXfm8N)BtD*tD~q_Ex=G1ZloQLedjQavv%L}C2kq?Xv(-IkcIsJTqCcVhH(TJpm@-+fVCo+QF;gE%7-9@6Zz5ksEiT<z%Nl}sek(r0J1s>VTf?O)+1S%9PC|H@-sNW@-tC5bOx@+xJ7n^6;HpMMj1)mew5@R83-=4MPn)Thl0e(tUIRZ+VU&+H2b#?%UU)3tT9-?glR;g0PX2cpX7Az_+U*Iy~NrB5<`OTO3DfPh=1gh;!q{&o@L>B<gayM?pK&J~-&nQcgAwUFl)9P!ixMCp;(ddhq@RX-5yH<dUDk^rcJykUwKN7R;3Ld&&g@FbOe1fjBBr+D6qt!?$8#+=<EzSLwm*Zs1hoFzt1Fp^@gST;5#0LUlAa$uXH!pZ&41Y!2EUX4e8)Y6RkBh~$^Q#rJX!h7(ex}fS08dPPKFOz46$H|<IdP48-BmxGoD-ynhR&esnD3>XuKLtse4Hr#+m{?rZ!`u8~snI~$AJRDD#T-rSfz)p}w5ag@HhJlM$WOLXfJa8}@VOPWO=6{@Sx9tYN(3(pcDgnzi2n*?@k<!JwG+MGp)a>wI~vvXCTOk}tK_mC{gL`Z=RD?Y+;~0$8wV8shGhQ0;AHW0gxeE%3F+*ESupK`Jj9IsdNh3H#D@5itGt+f{mR6Tj3h%U$7j6D8sW92H=@g)$k44_{2g9u)MiWR(&F3jt|@{Fc9@W#a!5H^kaJ1sDcAEj3tQBqz8vCll;HL60VN{=W|<$+Exq2g(NADMFG^fMVXI5p;J!9KUUg(fxs`1c_8a5%Tzi(k&uVbGrYX=X(}ATn>29nCiiTQyAgm_cY32gYV1>(r?0T*8jDj=W^6MGLFxKWQZ+BO4khn#$bJqx5HyI22u@@jfO*Lu73GIX~2Q@{B@?pB`=WRD((<h;|!$7e^y1=3WowX9fYgJeIkPUEbz8e#3U!Z<Ka1MfFA50c4U5K4TBtY%{6(KEtETU+qGX~;hm0lqMhQ4s;n!qaXy9HFS?pyZ6K$e#PJL)Knxr*+h>@yv@`xHv5{yQ+@EZPszcU!pDR#ux0B4OXqaKqt-$ZN<=C@E!hx@952fid?Mpcimb(biK~KSPT!E~|TDd05VjbsPoxZ|Eo}(y*#SWTZ+GxTjo!YyJIn+%Tn;kvN37y|Xy=hjZA92}r1&G;Imufvl!L610Qx11g76e<|I6cjxS$jy(Bvh-2P7!H1`##~o@dK%onUmRmk6=(G$x%4J`|V>UsQDiw|OkM$Rg{g`rt=N*yu$t>5bJWgm{jY%=pPZWFacNQ4?iCWT%jE&A^h5{6X9*5yk**JK-SH)Nsk&jrF*4So}#}rm^o~;(_hc<xTMVW79XHoIYMrSH^U@ejU{6-4$U5acwnB7XvI)*t=lTL>E7Hv<r;QrU#d<M6^Z^ciLiBY2QIf1IeQ=5)mfwzY0HLryuUzUG&<YNH#dy_coh3@z;zt9Pah(&W%Gd^}6f@_#2uP2fiZY`7lthdvp9ux~g3E$)H>Z_Kje$JtX5zu-_SN+LZ9myxx%j+g`*c*W|U_%7E4Bw!P{qtA=1*_>qvWSEqh_otzoWEO3!x8;1C!QORC^#)YXq<4y<iTKg*NKr5OG&yk+fch2en&O2ENC*tcNuhq*BFbw6fc1thQ44NvqRkm;nMd#@!Js%WXL}wG=YE4c?oW=2miZ`!QBZH69NZ?L`%maut6ORO2}U|pPT6~LzaoIvv0e?nMdba3Lu{2ktIYmXMwCpTEsA>1wx-(uv-aDkhH-BJtS1}@U`~d=^mqA?QG-68L7<3Q=e)(@_UH=0!|!U`M|Wa_0uh>q=<fAW)!6OeXA~&89r<MnE87jvgL^;&|JY3<l~Kr4%^xW_A{PU3=L1wNg+UM=o!M;*p{azVEJMUk0=eAguw>ik*@4@@B?_49~_^v;MBowhh%51f`=!PV9+HW`1EPkTj~gLkDQpZ+SxRln!Huht-kPzIx_k6`i6>2WOa_8t4YDIVMe;{#K_iPj4;ouRN4$-ZkK?Tqt#B@?{C8?^f1gxG`r*R76>2<6Vq>=XJcZ$q(&G{_fQ;d>|#K=`sY;Q-6|q^#Uo4d5kTMsWp#H#I+59q^<}&`QsRT23sB+r9sr)!1;ui5ACdPumvJO_DwzjM7Bo>gMCM48K9h1-Ymt1Veurs1ESiF0I)fzcc+NH3ZymnX#x8AaV`cf(2XK5k6qnW7CaP>esTUa+=JMsD;d+*!5z~;`eL;Xw!OXjE5K|Id?Ts<;_;%bFSdCa+y_dKr8kXGu{Ws8HnV_lZPJ-oqM(n-WPjir1RvHWniyc<mpbw!II~SA)Ror+3Y7(b951i4|T2`+HzI-F=QlyXWQ0&Th`}Rp*^x}PoW8;tgT3gghVq9Xsj0z*=bzpafh3MCUvPgQnF@TUx@)R|7TuDA*Iff>$1Eg>QjV@?_y@Oz-ZOS8I-G+>!;;!vgUI{xUCa7AR6ce5Lcoh<W@U{O_<0T_1l86&U0*STUGf;|{s>50!WN)L7Q$BGym})5U?xGloHhgy2opuyCu>=7#sbWg`Xk6~qfl}<E<?%{9LuFu}!T4J(4f8QwaFfs>$Yz)NWCXmz0GvA$ZycygdT^~Cpk(y5ueg+L-2+DIvq#^cxn#Z&EbmycZaCY-0p>UMHLYNNTHz`i=Y>e1NRSoFE?d-G&w|=^QGxWN0;9uY(t0dQVxO%n`@&yMxSup9*AOmtp1>D9HEc1F7`E~-Zo|len_$hsyXjdPgH-J;lW%~xNWp5L&mY8amIR!kMO%Q)vjVSNp~C)rGAA8K=O$C`6Ewsxw*SfK*kr*m-{46eYs-dSXAQ!wd|s?np_nSj!cyybtr)d!#YigmPAjB(apq6K`%4;xjbVoCQJ_qx>n<9!Zy_eqP4^I%(lNrDv7x*Z%VS(O2#3nV4&UxP%R3_iBGzo;ep3XIWlKyh(@xc9hyYgvVh+2CGf<EV(0BphRNs2b*Z`ymEV{c26#!4pKO&7HibpqUg+zlw$3gh96rF4v75KPn8&4K&m^<6^IdzSC4+(<(ap|hs8L0`THH?2nA{e<r$Zo~pCGl4wlZGy)qi8s0-0a@&F@vk(RN?Q2#tF|fVeT?Rk|rhYSRH}j5O1j%qYyJ3^M{Nw#flf?Xib16pfyh`0XsKT#-83}n5&3B3jK$q4TU&*OB;-2%w!{OhSQ&0PUN5EMg*696XAW}6Payua~1j>5)dm6roH2SDqXH7T3Arvmla$39f)zP)89i?SrAXrFBxHZ$G)R%5j1OKGI2jmsuq2D>L{fZKVo+;uJ`aHU`VeN50^`oR{HW|2n>9D)#5jlnr!ipuj18f7)DRrSf}|K6j}BD@kI&A$z>9889!46(5U_})BI=019Gp|L#r2fwGO;Vb{zYRsNu)-ZDn9m+aqkIViLN+Z7M2=0|1>Y>Iuh8cnom4&@TiVD~>2d2Kn#apM|I<E&vFrp5{s<Z6L!C?bcY0rw_=dY({by7+MQ-%K9FfNq<H?{1J?+_M}t_sl6dBg8ATi4C7pw21En*eJ9~6`I%*Rp>{hGlA034qdog0MhkSc_3Xi=!AJo1Qc$I9-9^xUGB7BbsJ6cVg{re<9pJ5}2}F4>h%j*Rhh~+QHb~T@eoVdJPuTVsDDIE#e0E?><|4~}c*OzTx8Is?r7f5P{gW~#;n{rr0!VQvp04y-ToH!#gTyQmckV9m?;>v>R(N|RHZu_{DJ(6V){8$`9@Dcj6=54#+j4fIsV7d68c>p1+M@gm&-9bW8Zu-p;Q5C(aUgOZq`dw#Sxs@ibKRk(jJfHFF$g@##ChWuz$Yc6K;5H<82tu-=0VU1fn*45I34i`NV1Y68BZXD2bup;E2a{-W^7qm6t(@6@4b$?+a%$09oa#y=Mb%<QB~_^yntHTL&P*D4GWO`t+05Xm&i3S2>Rg6gwKqz5kAKu;uAU_#HEwI#2sQR9v3WLH<C$W!YPk?3!(8UQ;_QFF7#ROSVG>C50eRHvnVLLPDnEVC~ynmR;b250}lB6QYMXVJ|ZZ+>`FesNW{3VJdu-<mzb;@&<u5JdqhtfHz)XyQ;Q%}ckLwZUM*?kq4J@G9ToqxUW_)_L|Z7yqD%g?C>h7G$zJPUsYUa6(oh*7H7zf;bKXJATI2#wa*LT1XeyDa9Ja>jtpx50;voWLm<P8CB>uQiim1HBE+4sgl$2S)7G30A%wuvYchTbr2M(2yh}-nAuGR^W{ZuqyU<-!DG=>dE$R0Zw(U7X)vQ;vf%OwI>jj@k_?;*{%@8)!sUwT9M5L}koeD|vCOT$$7=u)jc99r>+0Nrn`<dNOdIF9!#H4vu$7=NYALp5f%_}eR7TXX;x?>RJ%MJ`FKSTg<obQwFP87@FB*BlVUGGDDFGoPczt(z;9{?O-`2g?{|(&7tYf88JpdQKcXQNe^^VFq4NgLdkz{|h7@7ZY2MV=0dC4OCZy2et6E^yK@A0a@bHXH0oS<AF1KHd?`y8>$nx9bB?9kC2jvfhoJ~vbJ@mkpXc+y^ma#)d)wzut^F2ECq&zTWR)aZAd8uM6z5#Y;a}3eu$k(=0k@hCuLdZ&Y){~A}xh&q&^59(nU7<ZH6#-_SpAU(38a;&}!X}nt{nsk$SX^kTWJ$X_QhnIJs)925~oHU=+Z)>f&`awJFVMK|bm6-Y)mwjVVX;x4j>vtAI04Be3edprN<yE|5BLd>z;xT9Ispgag6=QC)U~O9!7NFhY&Bug~Hbikc+*@@_pk7`n#IUXip*=bHHJBx{NFO4Rl|@~a3le*2`~OBkfd)WdO0OQ>KQhPb1-UFy{Cr8$VU3OqKit^vTmX&4^3*I!sfui!M8G056mhR)xyhOmA7!qPz@#cg6HAL=q#r(+BjNu=FbJ`?d{bW2O!nrGzk=&9k;`*<=Oy(-)*fz)(g9Mj){nHAEy)iySF+$jUn+&_Cfxhv*h%jCHa`#Gu%8x;c{ep#N-yBHStP{=O=OX%H%2pLJy3=v-q4@h4n=IKu<#Ku>Sr;A<06F_;?Ras4^$`U7Z)^sO@CG;<=ST#(~opw1pL%M_=irG#hYjSv+#GPK#FK{>Er>H~msTk_{AZ(c@ApR(I{Ni1#V^}e;RZQ3kWi4rzxFK(e80~Oqy5H58(uZ|7w(dAgU=m?ki9rTLg*$=(!vl~O#E|o)>BK%e&EZspmDO$=@$C6PajHpD3sa^&s@(;r=oG{csn{(lZm8x8&{Ts3NhDVrXAoUG*q1v18BrLlTUh1pBRfvsEH(j}BcVN9P<m&J?jqPV?|bd{%rS{vD2#W3d_FbK+M$bJNLWvk4t43-N!&$Ivp%NHFxiUKecpwqI?esuVu_?4wYNoS&v|M`Gt66z%dSLUCzUDkQF^MAvHWOuxCk0M@waFxyYm@0h0c)cmh#fSbaCujhuQ<$GVe3RA<Br4Di<YxYW8W}4{aJDnB4t>A=(IB$9O<Jw0e$R?J0OmTlE7K8*feNPD_zq;|h@JY&Ltr@0*Dtx-vD2n=eQ4W=2Jk`|@mz8g?~TAS<wDX~)GKxf<oNZ);|c{65n(&~jtQoy;OJ^H}`l3@F$^TM9+ZmX-d#@i=ziwHa?C`i7q}iOZNDlGFX>lbIwR%g>LBjuv4s=ABX9FkBmG4D{(f&_JYwn1{G5Lg@%;l1RcbJd)mkGPxg`L^yMrn#E&jaS00KU8@uNX1wD$%;MqElPbeh!kE<}{glCmNFbh6RaM-EuCG;@E~4S#^|BK#Eka(AZ)dGD^Qny8REi?+Qp6ZZz&YGdV_BQ$2GupliBq65>yeX|SkMvO%-BbAEd;lbp)%Kf!z=4ZINIB7h(%GyjsgfS=O!h{^9#1_lkpdRb>$|y@fo11izy_Kx=ru#B6+XYQZD!>5tJCwp6;Ht{v=^Tkwa)JDUXV<Ur=FynXQr0SruZl<FJ?O2I7C=a>|h@ka?E?{xK;E9h8j14@!>zaOETApClW7;_we`Pp<5M$=I~28m1pxKFz#dXZF&;`y5k2&=I5T8i~qH(#Zp07){F0LPVz2{-c>uisw*2l!!TWEPQ|OoPPY>?OvGYns0#yzWju%P$#7~nQm#VSHw2B67*4B`kOFum0Q$I^9R!Mqp6Rf>r&~3lC{4;M(Oq$CYDFWq_+xc04_|XSP@7LDCYAdAFy*ivT3JrZb%?h0PDJt+fjsZy-}#`u~x`*W@#_`O#vteM)1s-@X>c+fgRiu@eF|p#vNyN94S@AvH)W#{k2KXf^CE!2tF?A`;_yjF@=J4A<|#uRY=oUyMyjuZSpYBdCz-H*)33uh;R{tS+o{&?UdNQR#_PJRw?D{yT>QZc2n3@ni6Vpw}EwM>dR2Z&&aF_Y^2tTS;TRMC!@}&+EQLfdKAdAAGB-#Zk+s9@EJo*^So?>*E0*(SNIEPDKN~gXoje6PPN)dF7UC9by|@khA$*l!*^(-0C>iLEU)k&yv<?rmeo0~S82?$SIdmS32&(`dN^I<3#SraFzT~@;Mu`mPx~PNX|P`sNt0^Sn+!J&C&iGjBztGu{d)BUmGQ@eUKu9l7p-$lYv|sBgsFz`pQ_6eRxbWC7@66wh0=yZ2BZ|az$XR?hJ<Vmlm$d`1&L*he7cPoK=a<t?C19!+~<{Ui>-E~?4%kWLCH4n9NfeZ!*MA2Op=kxJlRy^>OKkdiB#Vq?Unz8;S387K!x379q0{IYs4_{p0njBZ_(l8GkSfYG8RQr^FzHPejcc(O~#Xoza*h$Rr!LrhXYgCk|5T!!ZiR}PHO?glz)17h!=D|IlgFVj8Nvzi{yyK%&s;-N50y2qCh#TN-1QNS&=Mlguz)iTUEH7T<7ky9RTH>AOwIdaX4Bq{$0m<5y{&>NtrRWi<9<P$B5!G8XW)k^@@R59&6K{BFn&4kz>uyIj99b#!ID~wOhO77KZq+&;be=MsAkmD6=i?LYEfPVzRQSJctFob|p|XDci46Jpe1FjJ=cDsdYX^*JO=<4COqplpk<uLp>`-%+`(y=pcMkt=1i`lRaF0RlHW2Nha=A?aESRfkRidki}PK{j2AH_k;<lY+o~2mzl?(M>*40W0y<j;gd*O1+e+ZO%1C#0`#o(LFlUK@p$jRdsY#Q2f7*B)<+1#&HNaQ_{Lc?oD!(B?J;t@Ft4;hi4wLR9Usbz;OoD*t@~Dh8!nFhl!gW+Tzefd%?cFbKPm3p*rtkuM7&JgC**+R3;;z~7yFhpaV9FHtO#*Z$`5IS?c`VJk+!ov7>Q)zd$U`sLuo+N9I>W%1yqVL+i+vSIC>3XxcRn|e!b7<pt{S3!Ehm~yI<*Ria@>AD1^z|tW(8;umJE#>w&nSc#Oa+n7kLWvvxN});I=HM}-WRYbbe<vwwyh!EIem0LC(zOnJIMfjX%phosUH0r2p&f-2Y^CkuR~-zJ^t+r<gRe^D4J)3QXT=g8;RjPspq*_n>^vRKr;gShO_kc?n^oE|plltc>N`Qxs?=xGG$y=Bf9Q#mvw6TYv6zO?JQsj>yi4ktIEf95xdx|XMHt%E5guWUy-zaortKWFAa#C*K?m@DK#;+;=zIF%FQyf@j_n6@d628k?joi3a@^6H?RE5kxd+;E&x+F?RjdZX&z+1MHoq63TY;52&bFL3dDz{PhH)JOp@6$BQ(mbhxodzE7A*GFqPoNx%P5R%sPvnDTE_R;~9iUCsAXOKE`<9w&3ij`NpQr9YQed`^>gd1AUk?W6;6SkO%T+kQ-hn)9&?!mqyQ~+>rp$MqdOh;BEWpzrB1Yno8Q_@BBx%PYFPby%x^)v=cL&`JR%OxG_1rxDiv5vdAZhOhPw%Jkv##2#Af)$nYZw|Trqa=4V>_+Rd6)FB9J~un-Km_!;2h12dLSi;N(7-IBTux6`u)Bg5WcIec8L@Nv>q)uU3O#-XI;YM<$6QYYh<~{#7qktNV?+Fy;i6Ee(#eDrJchyC%N?$e@R;GEmbhDi)508IRYGR;i~nz`C=rxRs=ZA2WsZ-~?`LW^sKfYc{%om<Q8^y)mYyT47w7Td0JIynP0>rk-gf=dkhqwFpprB}O(w)k9U#O`d;1tcUcr$%LYoo&PcOFkx&f1hh^c-0Mi`596QT*QFOt!G5?%Sy*;MkqM9bqXZNH39d)kuBNZ|g$-XX+;E%o8<YN8MS`sK}|@OL<aX~MtxL@31KK4;MC2~TM9W%G&Rp6TnjY&8j9bG!MI-j30Xh6#7MuQblMOZ&>wfo2}(6ic}IZ^0!YGO2~!a<fHw=H-=iCBYddY>&7m+L1Z6X;`2glHmjOLOGQ}2rJ|03cD%lvYW7u7d%Cs>K%cL8m3)q)8r>R)<CizdeTYn%DYn6Nv>-x9-%sAUvkK>mHW0L@qPHWdJo@@Ahd|51=t9!!v%v|<ZaRw0BQbIq;M~lHC0TZ=SGEt%Rbxmeebb>yy8%@AX47ng}^*pMAYKk%qy&8{41$)rP)v(zt+DVDht{obEqJWaC;UO&ts^(_Hy|`!7v-cQzgJJ2gI!Fd&?-UIS_2A!sP6FamXlY5@mo{Ke&L|>N(DrO)0mCK89w;*~oNb&l!9UmVR`toB*U&l*`y!dW`k`!(2AHq#eQ`p5dU;YnPP=Y53=|-_{64)l$8sAsrG}t=R<a*Zh19eL-N_HH0<hefc*v2ufK&76M{!0ub%(sPJ*U>x>1jb<E@ue>3Gc4fZR6rpA7Z1FZt>%Y+X;0elnziUvg=9sr$82aT>eBwuKAZFBd0;G~o($&^al18Y@P-Tz+N0n7o-0j=TplTVQkYxUJeT{()WX{aQh!*mo~qyERn)T-0Sj)g_!b2~&^oNzRWj?^|0<$eq=xGqH{I{Jmom3SXc6!~qEu}tUg)tc3**5Fh)QW>J)&IhWANcnz_9wE+(bg58l5#^P)a4zF$jAv2#lrwfnH{((&7dp9JYluVKL+YmoS(+Ts%P4)7%U+?1h^sV`n8X|FSrbB0baqnGRbqIYGKF*^!WoM9t5STmuCCBxujrdUeCcP8kWX463R#}UGJc{;wRvegPRSobBtqh{ihk){*p&%c^J%f{2ThOW(DBHI6g7&(9z+%;z3gUBGK9mSQ#X3lD)u>)bI$foLst=JY^iQaqLochc>se7zS;&e2}VXpkPteK8lEYH`hE63c5ZZ)TwJzCKJJE<{44C?g&P^OPDLLRnUv8T7^Wf>)%cN-p*a`wI#JO=F2bntJtuqicN~5AgBBx)iKx}1bNDHig=)FEx?i%2us*(I2l;Ew`ba#mG~Fzw`}ol@972@On25uf^HnD4<Uk^v5RqB9s`P>m|JR`EC%7SroJwZgn3~X2p;=2QreuA}#m~c_KS+dSW~m5rd>0d>CR6v>NkyWZ#Z2f9YjDC7#7YD~-G`m`;yezPWs8W;%owi}@qbKI$q0vZkE!>n*$O*&T!$(pbIdp2Go33uEhNR#$bYmOT0SHSlaRD3W?hKHh&&ZkMZ=9G^N_SD+w4rmM2&NCPa8)O!|`f}ZADOedWkckN6u<o8u!9?ZD%>N{uC2?CBx}ijtQ&kSwb50(t6gctaCKEY}A<ZkUfa%c1H5eCM*@tW=7(sd^}RwDWqOSNozCWa7xw3yc?G)!cJonp3j*}EkrVR?PAH49%Fs7qKadQS!POGjRV!G<y%^tDb@S+m*Kb~bc*`wIay}ToM=Y=3b`>e5**F$Qkx|+7Yo}{a%%G__PY$3mUP`;dG!_+Ihm(qrluk;Ze*^-rcuUKLRZm;QS{I#5u2jWh)^uv31`!iS4cS|byJ9o|B5m-ni5GxsOq6vz3xDV(P?~$1Ib|~?L=*?xbSp6YV9K>DH-WGJM4u}iEJq<q8Q6p^vgs^QZe%?RdPJ-bn7g7?r;>zDMzA5$Xtqom05{vW8G)eaJ|gP++s`lWXx&_i?=KOxFRx@o#@Skbp(y)Nu@=~9D-zOA4a_)u616G)_G{G%sJDJEAGrngp27~4F&_Aun5N^4bE2~svmr)60;;7ae1Uhr5d#`YTS<K6;6#sNSmrur_6_&q(Vgh#X>zNqpjh`Sv5kNDyYI@(SH(F9P=o1F0p?3WaoxXsUb1dd8Y14=yKX0GG!gxY4l(zOLPfOXl9m)H*vZ|Xs@l`PA`&EqyIUV=q8ECfrcydoD3=QFvXJX^G6j?iRAQ?nN2+SAl6e<))0w^Qc_}5<|r(;;!zyf5R%~V<LQrH(b`lKv~ntD{OCzcxr(*ms^Z?`Z5lN*Mp@4UCwg;Ko=n~$NcAN)Y0a?AURFAcUZ=V*jpFxwi!d?^b*AaqrJS099v4>B-;$9U7Fo06#@f^@CcV3^s0yR!iAJVg>-ZzuOybc`Hxg}&uim3&mKY&dimD`JD5f#eS#=L9tBDbrw)i^#_aZf-i71kVbakRJ<1vV@zr?TLThGF!*u2D&*mMz+v>l8oaeNxTbREMOF<q7?8Yh4G!=TzL3d$WMRH<q8@mkEM5^~=qk}9WK{Z^IGSjZbKq@jKCMV{8F(@Kj@<o_D|F!bTr?5ihZKEqZ!Bw`PdA4Kx9y>cyya-&H@=&y0Fx~MuFdL|vu=HW^SjcJn}4+wOFhF3KW&OkV2FVnmzAbd~}b1iP7hyO>osQ!Ea0#Qsv5Tj-60}$K^N8=2I`#=E;DsWH%02&-vzyJV;dT0U#PzMPV@P{4XK>;lw000au1i*m@1`L2e4MU&+3LZ>AKm`G20SIWoAp;sxIDzJNLHYtmSOXbQ5WtJZLs~^l3;_lr2;l(=8VF&649LL}B7_De$bbeCNCcXWuu?{F7=gGHCcprLp*pNG1S0}VO;`ybEYLy<8YnP<10gi9016PG;2;hqpn^K^0y+p#zzQo6P!nG0fQE8ZLmvLF-9STe<|6soST8q-*l`=H+?#ejZ{y_g+){LzDMy%ys(PvH40)i<>D8D`>PxFaCJu?FZ4F7e#lPh@8s4wz$kbC|Mj7Cm%TwQmp^|-QB+5cX8uvjssS+a3Pmwu3o3vYHgG`L$#1LI-EgzBL7FBXnaQsfyQy#J^o8Lj1gJ%|#iqaKZ8&^#KPx3W9hHyg>5nE=AV~xWUf1hM(<WEbrs<Yn66yXZFqF$%_LK-t+(o|n0Din7^hh$+nmlYrK3eD|HohvytPIM`;)|iB%sC5%w=;koH(h{*u=0*s8c9B$VhQjVuBI%f6Dk*AsO1p(P<>`omvgsGWlC<Gj<r_Q|6L&Nf6J2;HXjJ7oR<UO>Nz{uu(I&>Et0NmDwEyi*Q#naNntalcNxf}K)Gwh5rA5OMS`?AP*-N`S_L>ZFb_#LHqtl_+TDt2t9*w}LL=3NOUH~FNKmZeV0Spp}!gv@*lH57-0ra9x(uqn%!;lyd5aRM24naf!F$Mqt!I%gE0b&B~#5`NR@}V$~fYe+Nve8RcK@y8T6`JY^tnw?0RILw?4prPgfyyZzV!{M~kXP=VHQ4e<>pXNGBcdqXXrg0IH`yL|sYO}LW7dbVe`nC2CD-Q9DvK<-pZR#$e6cC8fzzwUAB>!^2P=AHB_)Muwhx#S*ZsR(g2_`|)m~4TBobddRsez;_EQH=?bQEpu4wXWfL=sE@MAO;wI;eWp3y)NEoZz;`6`(%O6;{E$lu$NNCRIrRK#m&5)5+xg+Van3xYb<iv}|4s;(otcZY1yYOYW%O%rO)03jn}EHQLY*POL1yNNTj{Ko33-Uf9OY=`4`{FZ16<b`}cy(uSOKE8d6vM`G46n@Ki$wl-bnz>S%{FA5@r4IR-m@{=LwppCA7_`QHDCFVcaz*pj)6QIAW(Dc~u1+p9g}jA)yfuD^d_CK6go%{10M~cU4{<#M@FXz*2e4#XU0J&lN}T;TyU9wTIzLScgj+g4*SIg|69DPZhGjZgQwIjypXk46C$Ny)<%?D*0_yJBU9908P=RD^mKA(1{m*syj|!K~y=%N2VY+;@bTx<vKRwOphrZfZA`nIQYlJyS;>3neTHPMuZmq`jQk{1jcD4>1qA_qXL}b>3+8X;M@?NT=GnYGd)W*$|fEjsCy?Y|W4fTJaKWw{=1@>0*FjV$S<0(~#7S*+#OI5cux!UH)aBM{HV!HFp?pP|`kBBY}NuuS-6Iui+m-$GH9}=D(WJH7^64Y-K8-A4`wPg5{L2P?G<7-gvH=-3+O!Dwz@Kq3P(NC=CD@PU@kjeP&EmR48K62xf_5!`&Gp|6Ae6Y-`Fdt3*{ckf>yg>GvOd+Yq1sFzZt!tV8&uf?-ix83Hd}kp!eZ(D4kz>dm7xH2MSqCHw@C`T8G_uYUOvNGR*T(1okf`wy<wTe##x;cXj!Jm~92QNBwsTJObVDjb!-jxxQbzVD-4l6ow5=Dois!q~+rc|Rgt4s1wug>Z%Ii6A2SWmHwSwWcEcjaZ8@PFvi!96mJ?qi93n>gQNd2n-cDnI`YN!Ht=5+h-M+>gnFxpIw7PLnuKfV<#V8Ufmn!F`@V@G@RNThNLSdwKXs)A;PKPau1Z9mtPxrc}zzq=Y~T16KjCn!Qh5={_*O{yFY2Y5G>@r`&0d~HC%0ab2))q+ZLtEjKW{=z-=U>G;E42O@LrO>#_JN7jDlBc%Bj0GHUuWsAF5`2zyvK0ymmsB#-o(`;n;f5!t6;zWBSJqF?K@cvr{(7<>Zscg`>u;|&-%#k4@W~HMfqneIz~?pZ0)`x*nj_5to1UU@RTJ9`^PP{2^`G1K$J0J&uw#4DLzO{+R;{ZeOXQDW8WP&gEbQbF^Af}QDFpHzLDdQlu}X)n;*_Y6$^$NO_>t7YBR|sDIP|m@2_{t5xSL8A)kO&B9T{7Fh7&hTu%<P^P*0-2`ctU2Y%H)gQL=c&wP=15oU{^wKAE=60sUpcBoy*fwM`k?Wqw8I-XAVeu*cRGB=()rJC)6GZKM=4tJd|}l3RaF>~C)Hn8;sKJCtMowWrks^Wgjop}ne04PQU>`S1}91QPP{5Z7&1YwX6+6|^pFIbTfgUrJ1c#*chOayU$=ytUdZKY_FbI51n-p_kfsJoGG2j~VXbU)aBbL3ROVEuhuYoE)$lKHL?|kSp~VrElML3nf}6*X%&-G#G>(ns}i7PaR-V9+)+2Yt_<9emaM20Qqu!mJc8RLbgKbFO=45b=~NRh<$M5-{)V~J#(RK?@~FJD?yjC1iI}MJ@mR28qWcbw?w>}D<Rwp=yrGR?9p2HaRr!nUe|IcSl*TTT&%g@Gk0S5Z?VS8%Y)AZ)c@)yPMfOI#;t+9FI&EU9L^1O*6<vPN|RaPjgBEPS$Cqnq|&5ZO!~7~`*qJLZMhn$OY`u>T0V2~R_Xy6JlWj`kf!R+>UZ!xXW2XIw@-{iaubQ-zv)x+b$%D?5IvLmp3ckCOU$5rhCp&d`$kjk3^bj7JphnYL+vYqy%R_}yz5vOe}bF<iQ12`AJ)8JBc;|S92dAte_qS~w0yF?d@x`^H;c)7|68YOI5!W+8Yk;}`^#5MK2^wJ0J07^hlXWp<#i-#WlgPifr8D?BXp_r9ZF;1%-!q`?j>bIcZ#$HK)QDUnPlAc_3hIhHONT;pk_q0yb0+56`gjDJfs6QTw+$u)Sz=AEqtR-LkyNBC=);1JHhyE`TX4^1$b_yO_K($<bvBZQi5ckbK~y`fQn~Wx?SHF-aMKk>X*)sOp>BUj;>x4U-QgSM5f&p3aM@%+Nl!D_$tDH!yuPX!0YZ6f^yBTlRN-ZwsAX`Z^@X)w`sNlP!~~hNH?5*nr{PuF?5Md?}X*SO3tlqP3c-QP3qmE#1Y<!WzKlaIRl4{UjR93?c8|aneaozy1N&oJBO|MeWzZ$#m66B1YG$g#&B&;I@0DzkS9GER{UI0KBn}A+eGm@nifYH|F5vV*fR|gGCE<mk&RR4sClO6m7b4D`6L=C1P1+EG<@DRQI=89Z^l*0rRU~)gBmnTD>ElRO>IM<$GvaUmZUWip9)}#FBxO-v{lj`DK6<P5|z)^MubKut^G*d^@_qMJa6<rUAc|coML(Uy*y+OOK>m%sF5Xc)CHtY0P><X+a6m0DdU-wGrDF>kuy))0o=8c^gR2a&e{Z=Z2&Ri`f=sG5{Y2T>vu!%T%7vaeW>qDz;+<CSp3OsuS~l#<tTJ63xgLuo&QGSGAxw5{bQH&<}ML1I0wq-ug}tRI01F|nSfk|9QgC`4_=s@MMw(n@~J_|K&+^6S(go<7zQy4-yC#v2zrOjxluBYx&`xX;CXu@bDCOAOyLs%&h7mQ@NB7fSguK+0(vrHhRZ&EgNf$_!eO_Iq4Vc3A7t~umUElFz1Ws7@5H1qB{JEpV|3qNIq5zdX(2xRyZC}Un$JO#rVxV07T`HK@dALyB!uhqSpc+~4IA9qE{DzlvCigcv@?I-i<}O6=~FMu)y~8lFlT~DB$hP-RZO0hZ@?B@)%Dt0<w}kinU%(gQ_!*4F*iVX2$BcTlSd)BGCW;HPE>As)>dd4@#AO1iy+k?SwKkflQ$nwqf`Nrr33mo46+wPGiAL&=5M{xbT#boa;)_MDJ$^eh?=^z7{&Zob%yW88yn#fQ7&4ih|qc77lUPn`-8R}afyeHW?nzn9e8(FmK?C^;&Ws1Qs%CQsVbT?Bw}9O^|90vn~dzBo{<pd5ws06PkPbfMc7qtbk6PxWRY8v_o$y<DsmnEx{h`Z5zmuSx0@-U)xeWG!-K`B=|Uz~?imp^k4$`8Vf~{3cw_CyQ!*MvIUh?scZQz1(PIgW@C|8#s<DPOM_f)NheVfBoq$mDJCI(P+}|y!UV{;)N9e^zgzikJGk*=|;xGWUZ!T<N=%UuDZIw&Z!ozGePw!;B45oHcFTb80=K<Sfsgf(w?5_z=?@zTNE561%u>kbhiK|>Wj+3Cng;|V`vX+t8{O|xX7S8W762uy+FC5~xHXvVlBM7<>WVJiF<A-k%ikhmc8si?yL@|+<m@L2q$&Ucp>;c*{rxK(6(J<{cTydwJVgRC>J@cE#b`93h)0~Sar_@U0IQO-kII@pp>4=QI3PmhpU^jwqbGJ7ETkJWjoo%(>zvQ!4SW_dNK`yY|RcDX}*6>yNB(S0v*wD!R9qNh%OHboG@xy+B(c*S_{Z=3o2QF}`+j({4zh8N=Ky2|WCu3W#Gl0&)Px#%R$7q8K7e~*-9S&tvJSMN|z2#fwAt|V4$I4r?{Dtp4=A&O@O{P8+Gty;qrXc>xUoc!dV*qJo*g)y3Qzw*J_`x_naV>+St+{DNUHU5|`bUAc@by4#ge1DLgJnwGbhv62gX^Lhbt9oavE3cDJdoSY6B<n|*WIkPj&rhUe3m|W_Mu)Axd?<>G)VL7K}5tewMvVm%9is?&BA87WNW^{ykI}`Q`YPq^MW$!NS$s<IYcYjG7+pL#M)xuGT`cxkg3qgP&WAnP^h&^=hVZgsN^MN1Ue{dC=C@%Tz7{_D3G4jZqv`&-Ny-|PfKg*VBsP@x~#fT1u7vODbQdCOZ)lWh6NjILmi-SWEF8w17iGpkvA8gT*ev89yxQ`=^Q+luz=x#!<=`E2wCq;Kp>OF^qmMz^={;>;%0e&VB#RWNeH&*{fSwK!p@=@JJ!7UJf3I>pv$gKtTZ9Xx^=bi+C$gWXOXGbTuYB|P1b)g`x}q#533=X`i-RBK96f=WV(YF`Nsq$r6pB*=B?8}4E=G6f_#@bUi^$`QMhH*I@ncZxo&bs=4VH=wuTKp3ly59^*Eif8x1=FT!dU&fkwuWl#?s2j11_UyI$I~Dg}VXj}rQ=)1iC-3222fy|KJ_!fIH|$o?H_C5bOl%uLDCo=3tsW>8~mfc>F;^q~i<E!QN@5&pCsg{D9a(eiUF=D>N6!S@UDh#(0dHD;&ogdwNFdJ=E!WTy8iAh4Oij79In54-`|df+Ufa_F5z1;zpN1MKN|)pT557=Y7XWp|*b;thD&lsgSnW67|C9QKg`GyL!FRG&4sM*@U^=mnSqCT<60cbYCi9-2JA`_7uw^*2{882}&v_Ma(u0D6uu+56!nZ-TcdNv&k|BOawd`|T_vNYc?X2GZ$7`eCr1{?HFa3BaKU3c@K{IWETRb30S#$m2PMZ6+%)&xCZ+y5W5r%1!e6hzp}j8@D3QZ%;{pgna}N*uMvBBVf576^;pl*oWrN8?M5%(l%mx2Htv@A!v#p=1GP65^7R8Y~3(<USb28k@|dZ3jG)H_J{R-GIGAyGmA8+nD&}V75?i4ln6M<kdD925x29g#68l=XCIJdZ8)1{=TcImeF4~NEwknw24;vi2JJrCU+QmFt1%oEp(TS&B=vNCF8GRB0ocd8*C@#Pen02}UE-wPY?71_^Ic2ZhN+cL3CQw=8Rwr(^K?EksoB41*d+J&g~d(ZieUmlrH?4Q3)~>B%SPsQ7r>lb77UPD`}~Bk7drkqt+W3hvA%0PA=z(^D=7v)9Ev;6Kxl6I-Qxx8v@4|%Brvb{5B?$x8Ans;E%mlmXwd{pP>U>Ib|Zb1hg!QaX#e(uFv1x;H)k|=pmx9~%hCwUZ+!fG*{!hiMenp>N9o=~84}vjJiNPEv*M>lRxy{f_eV00t{D7q5Vp^mkjzf>4x=<l(I!jFc@aKgSHlk3=U==+3oJmbrIuF+>67T5BRe5j7GixkCXv%s%LB#j^@ke&Y{ug5j52;s)O5~y;KYf<?g#sQ5U^JK|8B4%Fl|444(>Rioal$>DQpEk@FS%}2r6?+s_L7Z`M=`(bnrPIdKF}){_U|l{%0GJ?5{XTuyWxHs8kN!GzoH1x6eH__wEB)bZc<i%&mzg`>L099@eVsK{d+#ewrlaifEUFApK1c>iHOx40yW7OJya!7#6tSR{<SifM**T6SsB?y-*oDNGVc6r5Y(&yzx+|CB^?ocHt_i>J(tXZxzd-OW<43U&g0{_3O?#es9&%yyh!PNtUk;#&Z*JYv0hlza7QB5g~Yd!zb4~FXB}$;Rev9^6j;M)8H$c^mhHh3V#M`NuGh*!OgYz1b~8S!qw1l`}sl3@l%FX>Xqc-I-S4p{k_Dmv@GvY(Qu|}FXx&~bWWw~_N?~(1;_$s1V8=@qB<2E>-{e`!EO+LWV2V@q188+27Q>B%O#$l)0aL5xKWMnHsCrJgGNK6Fd4uxe1K^iff=z5;L2{PFC?VJg;^{x3jwJJ7wVGwafa-fxxVkK&JnW>;Z>WT&u4HB=UX$Xt%)TmM)cIxrBVgx4<1U%AH*!6N1e=?&eQ3>=IRUwW7SNURRC_~NTLqjaJAurm}kK)Ga%4KN~?syP9Htf`u=6|ytX9Tfl34{V+Fimp@B3i=t2gW#$M&YnPAGE_VqMu{3nQl(0UbEK^F$eQ$eDWxFNiPUgr#Zh?qVUw`I9nYE*MgB>(Q-oTA)lEYjJGoih5Hd`lPUYt;R;mI5_k5fJH?1@`6=At2hch}RDx82Fz86HJRXYgYvr*(YZ=F@_0~^iQ3<sJ5tP9GOx;a_gYAS0|;~;~gmk=74dp=WE`QZu-(>;k|PZm+3MM3^0QgdMrYayEiOjBoEW~4<s{N_>^b!hQyRxQyb@ISMhM_n6MdOUND3lrAuuaW_D1w2(@-Csh9FDK>+ZJ-2ADwfUz%R3vaVaFG~TAr?;4Vdg8OD8DlxC+p4%kXOw-|<pkJ!dW*bwfLUPVlXIh--ZF)|tS;uy?>6T!m+f&&vjW&=aQDTs%sQ>3MAOq`?PY!(o4{P6hsrWcCp)o9JZT)ZAZ5v<Ry+VsmN}|b{4IeemHS!PljH7~N$&28;gxkz7~v7g-kGwD^W!OE)0ZE*n+Fz8UNKb|k}XC&%CNDkKxU28FaNHwV&x<5GB5l8t=Ah&)nl$;uJ>@EL}5CaD`7diZIp0Sz5_XEc6P|?oR^r}h$8ur?5)c@h1R2Gc(M6+onkN};|vhH(L;*G2t>`0BazG2&c(y_9U}@xq?YF_y?{o$K(A6d=7@*t7#uS;+oKWz5z+f=-r;7frLn77#PEL4yu@@N{@qwyB&O^)H50aYhb?AiDcQoAKxqwGY~~gSH$Wb4;|i+b|Ie7yV$j@0iU#Hd`46ad`crm|KLl%vWJ!9k|AHHDNj@`yjRbTS-pU`G3x4ARf3coCG5lgFggR0W&j@IyDa%~ST@R{x02Z(@7ZP@cdwF2=vYzbl7@IH(+cUjHGy*?bKF?4_b!YU89^1=uzQd1r)tk<?4ri6wApLI7T+l=fmL%QJZGXN-%G|~pYT7<|YIqBoz2B&5)*S33fS_uKuwxcpLktz-7`eet8o*Ph+Y5EVft2QTyiSH7)7ID`31UiaJtvlPjxxkXf8VrvryBm=DIo6&%fdcZT#9ta;PJ`lzWF#{)8jZFNuT^=;5{%$yNnu>%go*ndVNZZ^v?_C#h#4Qtm#tbfAzM1oS=o5@*U+nH-Y18`80kc@i%y6EofpHK>{82G0GPte-!14Ei}h;X|L_LK}56O<<Q}F@!98WZ)@7MYR+#((P-AMY?*N@i`8aY(r7C?DPi=kHTlT?vM0Id<6mp<Wtki;v*Q2mEfnY1mLdf&((5$R;v}nxbLv0|--}LMe`+rHbK#Ontir6IkDN9yMy;6`y*|@PYNtobM<%BBv{e=^A?u6VY3O&ITCDJKSH!6$H>-ha7c&7wH4jC^&<~m$R_piZ5Tx!V*TtzMqpyW8GyN!bL!z4>1L8A=gU4SM$NcJgnFSXO1*9PtgO#bQs{bA=bOpo-EPo@(g-Ujgkmn!Za~DWU9a!h(i+({8D<q7lL0cxd*qt*rGiey_{43q7Z$@7{Ct(K|BBGeJe)c)PQEM0ZU-E3(7_Gs-AdFSZxK9;MX!IysGBf2X$bx_bVvZeEItYr6zStG$p2Y?!bYCu{h_0Za#-fY1{lcEboI%R2eV*}_nR|sQQ|K=24*Ud*az*@Hf?;g$mTQPzaA?>^3lDLxW!IHRC6$<qC)eRLB!LX4T}=uX@;|`lW*M%R2S)?-tlxa!F9`-CCd{;|Yz_5#EwztLgj^t@vA4#B+%5lfE(Vzdv`n-K0Wg8sJ^>|TN)YQ7E7~a|pMai<LzE+#NA)Bcb5XWX?@iVn3`OYw<>^H!!3#_|m%d|^TJgj~zn2?|?$cM!!btpB%^u@8N=qrJ0Zm6~60fHNy(7qgSurBzHxJ@W_Yd!O-3yD(GNkwIzJdR|0t_Hn+gsm3nvzeJe6;^&OLRnE%q0eTUG1;=NmZ<R$Lj5!tyc3e18ZM7IVmrRfz*bbSxF}{C1FrCtRb^t-a)i*QMqzjOnQ?qO6w>npC%Lhd?Fs2-GuC^y?Iv$y8O?qoGr?VhAyPBS}qRD>aH+8Ql4v+f_8~$G{f+qN11grw56ZX={W{bC^y-wd%W-JHrIuniU4mTz^6-&Aemx-NvNH>ZH1l`4M6M^#(L#U|C#J)36wNE1{(0Et|(nUT@z!pQ;BGf4d8a^VgSC&tDJ(IU)Jmj>=0e}C4*KKMgYO<qd^Lnd+yL0hQhNged70Z2e{Vg%7owV#8yur9DKXEP+#l!ZWRjnvQndAP}I@lR&q362fXsdZLxyurqR$iR!tB!uURn<16|mg)cJ?uNr6${D|LcY^-gjIfl^jpRmufQKQ^p0KSloU<R39_#Sl|TmvT>%Owr8MbXx(Qp6sF}w4UcTPbNNh6g$EI9uX_Q*Gw#5jql;k{XE&98dn519d=w51I^r@TXvBOCjm0qC11tCj5y399MW`c^6PmzNOk|8na%?lJ#(}Kh-Ls;wn+Ql_s<s&&=-8YjER0h_@+sD%$S-a3FY}Q2InzToc>AmrErJ8#hl>iemRDBOohu2a&4Zyj`aiVnh*wK(7sU_sLv))aJmwXpCEo4clv(|R$*<C&fVHaj_!xFn%oONuI5b#(u3oluWQf4bRmR1f>@Qe@QK9RAN38|Omi7Ae!4@kE~=lU(#dld$FG&RVzXJjXNMmnAg@>CQD}XZtB?m5uPV&EztDieGrjh!c>R|z)Q?p1uy1Wr_MEE6p9d`goxfWenoBC0MH+vN0u3I=3T(y509<z9;EF~Za>7`C92Pj-%JyPcSp%2%ibJA(cKyZsH#C1m>?R=WsuZAih197myDPVftU8D25=#@qbos~teFgxK*y?T!2Cds147;V1=L7bNIz6D#DC<9ux!(zF_X4^PMK3l0X^h%D-KGDdIrMKH-3;Kxz<Ac<)#|+9T>OHs@I%4x6I667H|>-%GBzb4bqyN-|1bT&5-J0<0=NRJsw{BuAgZ`@Tj-i44A6y|U=He{5Qnn-G>9hY<A+H%e+8~$Mxab<a?5%`D7Ix~2wIKYI(mce*WbdHav3EpNFtyqVL~3dDbV#G(pu5IoeLb!<Zvd=<a{Ws2P`_9>5gg{X;Y!p0keVTv}9-&^--}|aRoeR77`^vk$+QIi)o=6HX$K#!7dlnW$J}Ca3T}3L=%mvh($rPiv~p<l8yw5s--cQx&Q@*SvVpA8r*fyXhcVxgCb@pP^LPl7K8%^EUiQe{DPLC1Ns}IaK{mVVRUweI?}MJREmhqYCc#if;SNm4<aBq%#HEKYTPJ_<_0l!KqFd_Y;=;FSH^DMjiL&B1W6z=(1t-bU5qJST<v79)40D7y4bYM3Nz(4)r~4b%Yb|*JRXpqfnTUu5i+E@Y__XEQ4rcZpaja4vSl!nwgmLX+S`lEJ@{6Kzmp5n!h0UGavS-K(4Id&KAu~*+N!D|w>&C$1yvPO66iJfF(NT5GAr%pLVOA$C`d+Yn%Q9*K+B#J=<KK(E3=TN9qmNd4Pomzbj_0ArNiEp?EdSQ5$;=wfB*~{0kNDf!{cR+>)tM~^u?8=2>;kEa^xnfJ6wHz97W!s^RFWy@-~g<JQWuo##ZlWF|)1&L3}hYScqsJ27E{)I-yZOLf3=@C1Eb6N~nZB@Bu~3-b`u08tB9XH6`XmYnpW_2~Y_nAh84*B(S<Z7Y!(hxsQhxBzX2ixyU@s&IJU-!r@dTX{s8<g=J7EEDVD}QF(wamddB284?~4#h4sQms${wKIm)=G~(ba2vY}w1Oe)FI-LnY6*|*$3bRtjqIEu=W}!ShJXjJZ_+&hpkc?$5icf~}@hIi<@pwWq(cDZ-d?X}1y5{Di8;@>6G6|Fga-pOUm)S@opO1yDidI!65il_!Au$zPD37I&F}qY1v@}B%qaLkLm4qc}l|Z3NfQe9$^immB1yT?JA*qFhjPR!gGbs}X(j?<NmWbyOnFE$F7b!(V;XnhF2IlNgv;!^agEJujA|RGz0Rp5*r3WfO$y8is<y0HwA?%H@9hrAytSGq|=+|AZuWzre$%0<35Sg2A<8BPHOEe4~3^j%eBi8ahgtFV8KL*CX^zGhd>DJ%t^W}`Iga54jxTQD0b&lJ=f31{p;gkC>HuQavo8R?w-whunKRU~h_ZIj&j2k7C&D#t2f0cC|Tsp^XR~v;fv5)NY>$B^=U{mYuqI3|$CCv$SDpJY9d4S>ef7@$>QW1u?ET;=v%P=I3^XHN{h;ZNYZ}-3K1_y@LB+dLC+5PitD82cuw;H!w%O>OV{&q)?+fll^f43{bmd|@K@MK4i|Aqb9cGHg=`E^tXJukW*;G9IAx4+)`ux;ek&%GF<KItR`C#L85Czjk6KgaR^Id+Eey#@NYc6kb!j#a<c>rkg=sHACTnL$m9I)E|7_>IZvfm!YjPx87;*Y9iN>vcJ~u8ogw7|@`jeIs(ujgPW-al6yk7E-RUzl)EqYj5m4o#*1?t-1Tn_4QzT)O%#odavptr=IUemvm1d!%M!VyUXiiuiwU+SA30<pplNLBbt!`(%}?*v_sdNOR_#TQcF@xpv({5%!H+puF^K4kvZ2#^EEP|jf#3SDxF+7_;ovR9-+hNb`!>Gx9u@UzT&^gP(p6&@|SnQ(6E+SdUUY8x1;0=T@u3hTF3Odg2AC37$)7|92*!Oo{RG3+c$v|H^DGG1&oQeXWPVmSY6KC3qCtf7;>S@*wEqQdwi7{(tTmW{%!6F%NSvXK0khtG4Ma_t*|`!+;-gMB^@_P-I`cKW<_N8Z8N>$GCVABaM<5o31#$2cRw#!>FeO6MZ<IPXtb8ZqrzaiYwNcy<E}I~1o{89hsX5LxVTUaWgscEoKC2+pl<s&4Z$#U4{YnGmDuMKw}L35jg66nsT*}_c28-tyzPgG2Ccv-kC#!JMS{hIMm95oK|}+D2A+z;hlA$5v_@%7rOhQiZAVSj#H|%XQH$}yr>Z8oUR7&X|3zl($-diUok%;d(^>0(g3{Q5sMR{H11($e7i3#l*tpUN%Z>1jc*he$9rILg7U17x{i+kp=79+3<d~CV+m~kW`Zf)pB-X?D+Qil*Nz>$XIGC1B%p1?ARz+e|g;`S}F-<fzAga-Xq8VjCi$z@?l!mk3HpKv&mb>ZM*qD_=IME~)`NT{XR$$8lY8H}3W`T<a6Gwy96E&$+sgUl?8`&*e%8sIyC#Iz7y<W+iDV9YVfM#iSav(4{B&?3@YD`pBL|d<>Bn(EQfgwM8v-3BKgJBrEbj-?ya&Txk8yc4krQcXImqu5#l!10v){M|J?CjE;c{^%(pLyNtmCx}x=1w;J*BHBFbN6=8HFNZh5Ju@yVT7%H88*Yk&rhXnxflQT<3gAGc8y_Zigw%&a>MfOf`2Jr++W=-exr1|Uv7-=J#=RI``)qakKE7UM}B^PFX5AIxARetsOx=Cpi}qw`rRXp5%TxS2itMvj=k~UdXD4T=;O!GKY~!YgK$^FZA)#`O8krE`HTC|CFJ+0N9gOpSQ+Jal<#4KJ1E`puD^G@-o>}>5(?q<>!W)a%9hKv+hk$#+td~=w`}h%i^Lv#uqhf1#WHneWytX1!Qmft_mca!pSSCO4tl*HH$x<h&PlkgvFc)}ERK&~c7*@mvNuX+>E6!}Lb&}e-S+#~vL%$<%o1bjx4UtlTmI6auk`qsx%rvZVdG^L(s}am==YECA3Ank_r{N(D`X_r?xt_YyS@squdWRDMc(EU!pmlfeQgE6K&YCTvB-BGp{3tCZf_a(Yg9is$s6EIypA(Lg$z^}H=K{^-!^yc0+eo}+_JBx9mLPRkGa9Njj*+DBM@?MJhUC$$nPG{=Llg(zd<Td02zyEGVfakilCVv3oanYMGji>9~_CVA3FC{-q`(7#(o@owrZ`Bb-&L1sw&cAeA&Jqn7d!Q>x2Z*l1Mg@Mx*(NqTM+szh9yc9bW^pY!a93(4$L~;Y&Grb?|{h@-{*eWBistSne_Oge@=-8y+5?K|1K9f`QS?s!%R7p*2_<4-k!tgOGM{aWFd-m0*(rx$rPtU@{z)0GrK7{08|EPTsyr!<)3PH@FucY<GBYANz~n3=9ktUC{nyjPDQ~qHKVA8MH7PNG&vB8C02-b+Ig<K(t0IA}Vbz7Nw|UGMNPw0O5d0lx9Mgx+RGusuo(|z_KXtD6mXu9q@P{Q!NPu(ORaeP^(B-kfw!e20;-wzz_B@F}A#AH<+Q=x3Jv#J(Szs*plxd6_J~Q)$G9SF-i`_kS_AF=OLA86+TYAlTszevbk7VprAw$K^4%*lD4W?5-+2e($rQ_(F;dxE=rQ*tWXq|_lcPLOs;__$h88A%32XB4ShQjwGJvW90l;YCAqPXuh4G?8&B@fsZPZ`c_=XJEGTJoD4bcy1Y0W<8D<_zd*5Q$&uZAdL$<L36`?m|YVXP8E?Z^tpDG%Z$|u;Z-%&_xNo%PUGdfd8`VX0uhlYfqRBz(Nsj<+C#jB11iU9@TfLJPNf>hLnX*kXA6?3lH<;FI-#Og#HbjdKDs9E_i#$3pLCO*)5Bs@@sdDMB@2c@E-LSl!py=~m>KeE0jpF<eEqk^+puszrMUA=KPUfy_n1JWhgkd#8xup#6DjsgBbVi?e0ka19kb^Vp@TbtwVhB%Q~Ngy|(BG6K)0YU(*?T?wmb=j(DW^$DxXQMqXl~>4QrbnNQ{VQEK7HL!YjY=!A$g9*_3V!h0h99F%z}$IxV$TzUyDcZr6vANd<Y5avfhP#z1k1ygcPud2ifFTNo>Q7sm<UM{Ax(^-o~U$oN=lmn0002vKmZ&Z6A45Dc|ag%NkG^KWFpEEN{xinFfAGsf;xs|q(KG&1qOgX1Y{s#0O6gQQI959R1`b*m{tr~eHLfc3YoZcx(5tr+_;H`rKEp=8$?8Mzcf-N5M8n3CCci~DmqVJ%i?QWWXDRn^H~~q&*lB7i->1Y1(OQ&Q)ytE;hVFFV-+1!8sUQX0E-9!j-D!|t-=(k8b^OmvPQ1twE<7yx#E*sAM!kJ61%EUwvqZrUN$+>P^M_>#6JlI$8!~4c##N{(XCj2J)~+jAi&EANGIY2`F7HRj<}LuuvCxkmU23GUvA@}mU1S-CtF~(90<#`BlTnSnDGBKS!n<vR!k5PxOVK}z_RFBBQBK3>h@!EP1}Cwy!=3JK?|ohJO|xqL3JeLdz9Ikh=}cnW1pb9L1Fb)i6VX~AAivtAjS_V@a!H7MLc?MIb#Z)`GyhTebq#VlS}RPb*l7{>gGeyr#vV`LMp)vKVWyV7qZ<Zp4Spy<Z$wH=<9a~YBW<G1;=%d9vedOu_-zZ(2ZwkU|4l%W|(aZ@T&<1k@>W^WV-g!`)kP24&VYiV}HBW2C?C86Q!43BSE`{p+sA0g7UVf8zD~zN-N?vK${KQDGpzzAiqkeV2-z<l!kDauxHbrRR7})xb^3$+f{vc{uycFGb#<*a(a9O18r3tVN_a=YR|9Qv1sEcoxUvpCN8AC2|&Hl?b?B2{iVJqMB*tsB;<1&=zLhIoO(bd-h9C2J*ER?q{7kY)shuj6%M&t!gKF%>b*}`B40`fi36yAI-PF7_rq>+bogVBpcm{vkct5El>sqf7!nviNRHo*t3=sLa&anV@vt)*a*5-i1injE(z=cY7W8F5X0|%ZH_0_yylgP)5-{krd-X>Zr?O~0kpYnel((A}hs}bAB@!s8WI>7t4ZCd&QY?X?QLZXcXK5<pNtXGon3~{|=~f$8BX=?M&sLyV*2Qd-Y{*+ZK2cP#V4_PoCZH`{?TFqpV<k=|K^KmQxOIvG7l9sJ3%X@-OxT7p#!Xz&f~ZcehqO)e@!lO1DTJUDCWn#)U28=#(Ii!Vzn6?^PWycWW`Vxao5Z+E*fBiB^Z%s1DmXvA7cY9QzCh1ORcY$G%#2Uh`Ig%Ps#-U@%>vQD+F$n_aE8uKH$ifTdL>C4f-b5xj<AJh12yY(qM<1+HCITk7-=`iA{r*rxmc#1TS*_h;sPNdG3Q$0lC7z!F(QcCgJLrxwMJ4wtDhydA>A{!7x~iH1BsR_O-!LY#jYZZZXU+G&VZsjy#x_FVF51lklZbLHuO`_Ikh7Xk^2R~pjNvKDAh7BOTFh4x5!oe)L0yvgi^Q3ODi{vFnB~CY@K!3SwoN-*y}lBIfrk&>7WS=M*kiOoxz=I;a|4hlPZb{Sk!8ql&BGuCy`pxU_94F75P5D2AMP;oeABW*rz@RDCyEfn?C*c2-zidO)c{*)2(war8u}Cy|HEV-h%i6xYL3INEfo(Cv0Zbs)zE(fRT7f7upM_Jn+vr(+PP2ec&AdKtb1P30G`A8W@8?_ZhcRx_68vNMALbY>T?LYS<=nt1Q9x?~*peZMVllw>8Q2^m+<1r+U{KIf?kDvSMt?ZH$Zjuj~4KX;M&a_M9dtP8Z$2T6D8*(NV(Vtn{fAgrSk@L4YoXoB5bMA~;%Lr*Z!?DTQ$-WKE8X6mVW&>j0XQt-x-Qud-H-N1Tb<xqKA(LvC(Jm}`-se1qcd%ZJ=PQmE7pb`4-w%+(Ul>zAS<uH>7O(|yy>fgPt1+*8IHUt>W@kH{!5xvaI&an7!3bLX~|c6LaWkOg6mx=xQ!4jW-%)>NfSQ&LNnH)xIgjsgYEDG#FT&l3xny-z$7dt*86%+N|UWzv}skt#|)GoseukGj_w!no0^m()`(E$m#}SbGt{k%h?fI8+lfo=BV_)^Igxwt_3fhr9iytK^B$eU5@2^7!aU$V0x!uL29Jaw9Jy<xjpY_GGZH3))g8H(u`;SAK(E<E9R&kZx743|=mfq``hc=yg;0Hu*TB!KurCIwD7HG=Bc`xM{Bu{VzL1S7H9G8<e$PO{y;`CmgS*obPBWvO*^%7LFzGRI|h-^;AI9N^)E1u>`6`;w!+~wt-8?5?R}+Xu>Fp;wFwM^CgP!6o9RAd5MGPrdDubw*^NRcX4Q^seYcxOP)@|vUy@wFUHmS`p=QxoZz_1UBCMDQa9n#UL#>#_1vIWw^+^-mzYGABTBQ0CN6;3Mo6h&DQ(OqXuRF>jj3?}fOv>XC&Z!5-d}8Wgi{Bg6i^Krl)2ktA7Bh~9wof7bqFAZNWNou0?*VTQG4UA!H0vFl83VHH6;gY&nBzfbK5+niW6$hpRt<fO{R}d=ImXn)zsr2_g5*8VW`l64Y3Nw^?(SQH4SJ#cD-uQ&+B8v4!_B;@&UXB!=|N^u6h)v@^;*xh4A1oMOMC`8r>-Wg#42KI(?-AM}>V2Dvg07I)kt>`M?HF9W8%E?US?HBUzCSS&^Mx((86YIp!7u(=0|PiJ+*x_Ot3Z4y+Y}&|(5%+MFzl4mOLTS#;4mn^!rsg#k+_^=56f(LA|K1YpzY)FQ2E*lCMqsK1&a=3c!#5lCo!*|eylsK*=<6(ifjJ5ZS;gqli+aBO8{ewktOLTWEfdw1V40ufloCay2sBR*lrTgjr4_YmCu2n>q|jm1F2dTB)EkghM-jlt!D)Q0%gtx9|^Y=-GS3v`&a74+{~m{wX0vdKM80x=B(bGl|vnE<C17QjiP1T@-)@v7*R>C4AZ#G}_9H3&dz6e9)^RG{O<n=0>A?KJKcg&2508BQ_$>Q_V8EVW2)$?2h<A~bSpbKdyPH+;rn*zVyi`_J}lm^qSAN1*`?P}t;wES!zD?(``h2MzvsFp1>WP4|(&(i57@F?&XvoFFt#WN5g<eIxdXkN}HFE+uj<H3Px|?DC3V0HAQvWDOn8w8iZ!M*7cJ*zM#0XjcPP=oO)sWZZ~|SDTrRf4UdR0|whKPpP`*YU_EmXpUz4z^8YorOcUKn2i}{6qch=v8B1w9T#1qBSx}Q8GytBJ;TB9{#x$<&^8bw_1dqn&-nj5Yw^vw@SX*`(|Esu2#Ks%T1#Cy@@ic?rBu87QuMs3Qx{M0B8A$$=JNo&>{i<)LXdaA;4GY_&;z^|TB9J9bZE{QoTY0U)*L^50fHxoJ5+m1d_T3j(e6{D0Q(f#&Ztm!x>HT(p2jYz;>m8?*kpP!)mOPj%Ls0+O<TED!Tc=$$bH`ILOzzuR(QM^du}-G*Rgg^@i2U6lT^QipD>bef{z4x7xeUC3)wiJQ;UDYurii>KZ*A!(e{~$ep0fIEEa>#yp%^7^P?koSDmpXll1zOOL$PNwoU)Q;%HDN)ejb-e7h>RfEy%q9?=0@HIH!vRkT<bml0-Frp;FI5&2PW6h~$0i#hiMT4BD^=Q5O$yziBJh8^#lQWS$r=JT9oLbl0C&1&9_pP|)ZX$ZMcs#Lb6`6jKtluc=i!mga6ZXDg2tlsV9nE+ZGSnN)4p$|aje(F8Qo*J$ZvgTz-t`7K^g2MnU;6V!wAfPo-3>SjF$IELW6r2mD!3Lr`J|tSON$IF1Fq566`7#VgQn}!<S^aL&-}-`~U+_bC@q!U|gR0=iH2YEP=!XPTt10Y&q&SN0I9d%R1KR(6nAHTiT8YjzS<Zg6AeBdj{({?VK+<$@P;~s3@nk$&der>+4Ntxw9J<Th>mnJ*<&@f&gCQ;Q4R@tds<^Cw1TY3}2n4rtWtj8~+P}hf%YJ2;3`+BSh4++LR%qiScME^AWFhixSCC^SIlS18L{i^b8Hy6%$I|ioKmdLy(5L2*Y7JKMwNL>?R3AQ1+gkP?OMxLOcJC=*%a>Mr`Zi~{HZvTN2$9KS7LtPzjU6Z%OcndK46J>~_D@bCP%7m{3t5#kCLX}tK2|{ux(74Ni}5p9-Gm@6ne=h5gD~nc0UBHMWxJ)MIE1@8!4mxLWx#VbGi=AhXt@@6mVZP+pVBZN>1#=pSd%oqjs=-4J&d(sjvX^PK!rAnR-14h{kC)~l7GN3=v=X;o@ZLTX5c`%+@0I?vy7^}tdcU9Vu4tTuICLDsbxf@>BMgeP_4m6UeZan*m&g1VQ_H;=wF4hMjl<BCX`!Jw@`#8g)<{4(}rnb`A-~h@kueZwLA%>&^FwTTkP=|mvfkR0DQp4(6k>vJR?_c**F3gw?+fh3<kGZOQO|uoN!dn($GAgi397o2_z2wDmKuK_S0Tfi@Xs7sF{9YhAmF{xE}xR`eh-7FhsD4Q3FM_1FXE@#nDgjiVCOe<BV%d#lTuV?D7Qmw{G|ut=aD_GQHW&O*02BR~-bqJVY(`0c%%bkgDnNnylQk1vi9uT|lgnzRqg%?U~Y#@7VEaOt1-AkZX*h#LMF@LUlZ@LpD!86qrr0PZ4S<lp=*$y(Nm4ejKILPD)jpfl?9$pWL7<VfF)6Vq|a8vhs^-4LH~>)Mhl@-CSa2E-6!bcwm-p^DhM^PFszPwNeW@o5f`4MO?`Gn`(~3N|=_V&&-W@G}cl)#m>Yf$}*`Bk;PQ$&eYb=im-Pcw?GU0|C;ZFfxlW$mmhwz=w|u<!$>7HO}<_zs?HMDjJ;;B!P`Lc$e(>fFj;bt5`C2Dd$=b88l-w2Ssjv44G4swscCiqT;HA$QM{0G3yLLfB6C=dhjRdNPSkQb5JL%u55-1<HVPLDWojDR5##j*wPW-(^o}-$j@XOvn4gfxt{W(5gjB111u)mmIheVg9SErQZ9vabAJ$22Ro)IqrKGn%dvXJ)oC*&qE~RIpQ95X%$H9`-$>q|Bce*r8Qgq6h9i?R&*6^KuDu;nIU>D0`Z|Akij<p6qrYI6dQSq=iMEeId&qtdVhS2i_wJXz1Bu-BTbfylMQUTIR1gZ}_c>Z?=vf5+~RoyUrS+diY4jVkO2Vfc0?r*V1_u>F4ajH#Pz@0p+2M`d#Ln5Uo;7-e0&;|z<=Y$bgsSXc|iMxBz$Ot>hBC@jCSMGN3Tp&R0x(CtWES~oX*B{&BZLNo~jBqN(xu>2^BTE^4ZUc&_#u?<XNlb=oPq)ITwC)A|TfOiHkftp;LnR2J#yoPvUrHJj-iNoX0Kx<%7R-bbc9p1?Fsg+9vABqRvBInkgf$|*q+ZxwFR&*HG`*cGnPGitLkkawpdmigBf9b>DWQVmIvKLt>CjjGU~StUthz%cm4=(SK6-NnS#>q_*l}u`UGoi~RD*w_v?j?18va=<H-bwhXmSeD6>^VC{{ZW5)>e1%f?$2?o<A)BjpW5lLP%61RIvbF<@A@b>n4>Op68#wYgb^cUN>ctVW&yF*MW0Tk_Xo}VY?rY1shST>%J6g_{Q)dsJTs)WJTw}*+tCvAkJMz$fdl>(6OKBXQ2$6xDB&wg2DdflD&ZxttRA#S_-%`<v=+4wg-m;uhjKE!7FxOCc;T!fH%npavcwDvFcAMt24F4ah=x1n`SX<qR1z6*VrwS*OJ?}5)b^}2mZ1*6;RF!J1!75wc43ia7hT{1BHgAnZ*Fmd(2A1?GEXvl6XuPtG$w9>>isXix7nTfk-p)VNKvNYNBE>143+r2m&6Ku>IE^I5!8l2&n)fd2N&I+Cm1b6{2Pdd-CO*$A;3~i;EztfNSXD4g@3<D(AY-x69>&V|@x(){(e$#vzj#AXP8TP)wzi4L;it8B7$bwn_4W2W@VM<hRL4>#>#lt#OR7LoxsOnC+}NH4aZU1#b&f7A&$g&unjw>x`{+0wmpkR3+Np=~|PIZpQBEXbS`QB_!R|W?@q$^%&O*JT)hL4L21o!tRWb5w}U>|CgAn8HQ$>{CmS#M);54Rp()ZWpna+>8j;IwJ-~1!%axa)gtSa4aeZP0o+O}x*Rb2(MIJj&}yt34gtn8znD)cDR-75UmQ}PN~%@Og`?-p{0WTp;RG8tdg`$>$t<%|u7q$7LA0HQb=6-E7_rh%W<oxKJai~gJpjql_<{x8=ISWm68SdDTt_3AyE7=sBz(LS2Lk-B0bn7hGKy8(=h6Q!a2%}K{(heX7<479q&XK;Tj#><6YE56;9PpJzm%TUfs^lWYU7WGvxHx-f=M3_<k1k*<6(2~GCUqa_z)08hpNX1T*g=5M>mM`aA~ybDy1Irb^#qCA)!o_In<?0s7b?CHyuuVBIKmZDfUIf%0&jzO6FM=e`Q{x&I>>qgQQ62l#!$eSaPN7DnJoyI}q_?l=^-xoh!JSgx;gisK9iBh+Y&xz-mPpTYS{Ah6C^Ur{R;bq>=!n&bozR(D0!HDf|LFb)u+L?oJ~Wfuz3M-tCS7CryL`tnyFNsm-1?s^%H-fcqP@8GtGf&$%|(UP_u)^eL&N+gjM9j#53=2Fp;x2x<!xz!tE0ppZ9+>7fOoig-_~1woa3h_7v!d}QUi_E*hFhM_`(1rE?txgq-jxXa#r*yNxe%S8ldR?Ab)&)a%!L9^M4gwY~qrec|_Ti<Khr4xX<imn}ZL1D_a4@%t5>SlVyb7AU7$3+XL1qntMX*la_*07rcH;MrROiKh7I-%MItlhj#>mw$!PfR|RLXh%dw^+=9jN*@PH5w3kUlbul$L{hIa_vpQWXDC{GS*)%Pj}rBOwblPv~(vYD5Ac_9~ZQw;p?nTpe-7{1|h~AQ0UN(df<4IU3ZN8e2FZ-6MQ@uyVozxNw^CU@HWZ_)2z6Z!M;gH<#lZLxk)?w$=puIm`;V$<ZEkiLJo-<0jwY+_5Z);H!0PQ%*(p<HE_JxT~DC2sjQSD(@-WTz7IdXmMUn5A{>nl|5B=$*t(;EY_lcE;N>>M%v;-D=(Jk2fP`3tp3ip4t8veVuK}NXvYWJSyikzYs@?GRd>0w3unhqfdz0K{s<wQ$@k$k#(~gwbkprl7lBDMil^cmyT>dTnf9Q(~$_Id@DNMr6=ZsR`d1$7K$-%)c^|<MW=A%>DU~WF`|A&Eej9#ZLevMNPAH(!YnDI(W^geX?K{VCG=V0qpTs|&T{z6}Cp2GQQRW*iF7`G7fTGoy|kKo7x0;re9jg7*o3AN&)tkEV17KM^4h_MY+fEmM(<z4Dl)<)`0=hx~3+g=Yd<th%Kfb}^rJJRA$C#lnWPT=00P%KY$Em6QEDt6zW)?{=G=z|?=4+)cl&uagD|I7}>?oF~<eBtnYANE(x0k9y^WA=l;g-nEW)l5}({Opb}3>8_Z36mhuuX81zOaa|GUbZ`>&`{NihnNqZb_>_f@4^0OKP`jyDOb3KnsqY!z~6-yBPNz^&}OhHa*u?NQlCH?`RrG_wxREEcD6e5{HL@+q8%O+gH~<P9-6%>%=>0qW)$^f>2GOahL*xP4wN0orpRDe50z95EWvnthuDX9FUT5I^5PT%@~)P<K4y#e<=8}{3s|nz&qlM~mSWW8(($s0I6glgWI?lnE_O5U(<gl#yp{_Q{vg9=M=fos>xebn0mg^r=4pg11_N_A2LPd|#duM6g6c@{SXccKw^q}5%nq}_T*5jte|tn(wvYVy8uT5?eEn%=RtQg^T4B2*)ny5J7JM>u^lV;JF`@x|HF%;U*N&J^B>vG04}OiM9TkFNbXHc*AF*8?B||1qQemA9qEJpau4t*!_Xt(zKed3>QYv)EHxX2zsegYV^xLjH^gD_4lFp6VM63okk|qu*PY1DX8d*}ohfS*}5_Qq3BhbaGf*B^ZDu}Wh3wB5*tZbm4e3i?p$~%O-LQvwZe~MRi^WG@E3xjtE16(dRuCcd$P@A^M)hZCR<w+jUpFvaC3>`o~Qt^IlJ4qLbK!h6Qa7YlKK@o6dGmC><cKdV&Z&w7U`FyYwd$kQp!%MI5H5F~8JFcONGjv!xDC+GpFNX5Xmv45K8EB96F2TgB7LGq301~X}{@7+~{)N7)$8Vq&I4z=By@Bg1mTE4)KV;Z?ga5MksMmf{ZPpV<zxQgb0I$G^0n%|W(z<WFbpE9jNjrU3`%c_b6Ed%O93zip0tllHkDwOLa}3~srX7_uNTjmp=F@{cP2J-+dhC5kpnbR^aW2kFi^@$P2u07Otv3x0O+Lo}JILsXnD}BCMi~#IvBWtcPRvSX<N$u~+a0&K)=eLm=4W)AWUCVI6Grw6lJ5KHbkIF|!%z_yi-X7|^{5FRZWgX$C2T&<+$76{{G9qAF!Yb(bp?lK$sMtH<JdsEZ~!%DUYbd1YwEX6YL{e+Nmyzf22-%+-dh}V(TEQu4V&2rm(DlZ<mWXp+jQrB+2l#lc)n>*2GHEH7pRD?7A%gS!H>I4CxTyQ%oS5S?wO1h@AyKMDz}aywOKT{VihH4Xg)KbaC1{(Pd=#z6$n6cmKRWxkpw+0TIR(y#~SdZuZ^UKeZ;wLT~)fp*$d-}8&N=|hu|RducH+L+n(uT-oiJT+NR@5AL5__Tef0w3d)``q&E+S!GE0ePS~b!MKgu9`RzsDY;^xsE|=*y(W@1Fd7de_?rNE?yj6hjs21Bf53R>y9#IT1WfdCF)bLLi5fxI4c!`h1DJA^~P4Wd(ce`6N>517qgbXUBvi=vqBGZ6+Va>QB1oePJ)8cd(DDOKxf8Zp;d<U9Nw{ltC*F5TJyI(#bV!Q007B>61b?Fp*pT6Uw=S(AH&8(r}xi8Hf^C~t%&mD;G?7;308#iICi3@X#wW+{nK{y7xLO(qi+<+e;WEeZ}OMf8KU=Ij?D&JG(A(T$k4A{+PnJz+m)t9gMp?Rj;gPe(`Zhv&;iTT1FBd#MD+L;bFZoaxsvzhpar{UELB>b)k48y_1WWPof<pMklJ!jlAvJRXys{N?C95KanrJ-QJ&=|jF806-dcx`+wIV|IwAU!j+xV?tyG5pAkMBksjIu6#z5Y=mnefTYIv}QjQISbP=yNh+R%CDO~W$@YQK2d^L1bm`>rq&2t-%7itah8xXBoUJRjyTrg(KG`}I-h?i2sWe^?w{{D+?>}MR8qVildo7P3>Z6)0u5aPfh-2J$JkTb@Y5P;6hoZw9KGrbc;XqgAK5j-6`>W*O|PvFe+m!_aR4pNBQ~OrqI{qV!?jP5I)Jgft%JAY$o<iOa0v&!0HS9O>=E!fF$Pg@H~a=;W9#!G2rdW+ej1-r)rx)Cjr^ZvgI(h15f&te@lQ+;rz7lK1OVKHxA0azafP7qx^4jqbJ)XxEgl=*A^eKWz(a31AR|JM%a&(h5Do2c75rSVFj<Kn>EW8CQP9W+F4NL4fKzQE8T0VBq~Wk1bnEcK89TmqYLvbe@!XCW4&(vf;3F?WssE?onIE_t03EurR3+1-VRC4iHh9$k@}{l*$l8v{2)JE#?jh+59nZHkI0@ho-DAlwYilIa>{rZ>c=&-44)p9ohk@KN9b$Ysmu=XKmH$49?0sqqWmEMrR~(`Xf9h!Mw_czAbM=iuRY|e%1!mR9G>C*x=pJm<dhmUC0Wq_2u}lVcPz?nAXDOW=1UL_xyW|u`ZhF#_-&)Yk<6I=#F0i`}7Kd@c)`KPK0NA^WYFH)CX=_YdJuWn0(tf_+Qp`;EO^tmaR^xHCigzG_`G8Y%x3U9NEc6Vey`%=~qgD(@-4Uc7j#K$#HX#7$;Fpia)%=M-84)77vzc61A8xxYwL2jXn`3tfIUtu)EH?N^&~6cgWreejp-`~$S_gHq1tU<L@^pJU1zswAKP{Xes_Sq*OP}opnsTdKaD^zOG=FvjbB#YJeBLqP4F#@cU6gn6m4tx5cQZPde9@IOl(^1G1Xl+<le)s1$%J|dE@hh$+l5C%Btw!=ltg<Xg{utoO9bGfXZd^_p+5%CoY$ZDnzdVr@~4U;E<h=j_9>c0ko5-sMxt(-t}fAS-datZB670wgr<y2oXM*UE9>C?X=1r*`fRnPhm+Z~YP(IFhGPrjmV0@_yU7bKzPm~lg)+7*xjeCJzWQ~W!aM5G7#p7eTcG<yO-lmOEfAzWzbI?e*N?k7eSOV)#ofEzeZGFswUqPGa>~>kF?#)&ulyYq1dUFtuO~zf*RSUTp1DDX)2cMc#yU%*k^QPll`gd(p4zuqx>;4=G1{^Gau{mA@Lwyc74tv(PKk<Y4r)hLxROz*L0H`6ZL^a}sL0T9&Iu(B>S~E)SC|0rs>nQB)49%K##&;<_WNh%a`2KVqKA;TZ@13rC3eGpJqWx$8rZH1Zy2rA+EL6#mWV#b3jf=9fbc75sfV=)^>cUzKH48EFgVQz9u_k?dFqvXqyA!@1c|ro<G3e5*8U_^7vV@(r6Uo{`FEYSAnbqHubq%WiTD)hh3Q}CV)li%no7qMJH?fHG@ctjVP)M#v`3?%F_Av~CG59S#;u;mU`}q1conewp(w<@OLe7HtG}tx!`9z10P2AOAW8zH_53Uy<5Wm*0Ds~{t#aCqGJ5Cskw~FFS)<=p)O{kj#>F=qTPeC96l*f>^Fgnz=x9(h;3x%it-jzSRuknqs9<lc<N17n?fDQb^{M0HWuNRJo%pc}VF=DZd26RghWoEOZ$;;kvKrnX)l(CS&IDLsDxacMZw)>>l?(Mhx~G`17-Sqh6`HUe95i+&NX1X*S3+<oevXVZt<wU>@mhFLwGdzG44K2D%U4g?D83_tsuJQ8^(WnhASh5;_Mq)Es){W9x6Y()z^p`GGYUI4XW6Ww{7Gm6W!*NY1cs!zh|gDDRkA>w1XaM!126a=LWy2>lVaF*3)E6a5al^2hV{}lJz05Xj5jBxgU@7<f3T2;$a?!l+2fv)Ud*8(+CrcUt8kiGRJN%(L-MY`#e;VzfiYs+#0oqFp9aq$&ecpgdQeFTYZ<|HL;oAh5E@-6so~-rxWfXyy|=aC?&j`mNJCyyBT^X(o;bv#)G=VnF*lyH!LM?kyOv5dl_8|8kdk)`^g_RXJJ~`|5l^Ti#Y5kdSr%@!`g<>`p0l%1n(NFIa}bhcAOaLEp(v=P$-kqq;|Ih}n&0fC9`>9L){r_t8g+r6D1c*O_81JCIm#rGd-z59H@1<fD10j0Y~glN8Omjku`C@Gt1MzP@`(Ku1OwuE(}ApvXn$XvL%k%+LpH=xhO@U}mN3)Qw8p+tysx={GJ0k7Auyr4d0bgW-M867&_CqSpnZ_#M!xp`^vZn$-`f~yhFH%&9;3{CB;R%jabe<ZG*=XF?x@1R>r=q^Mqz;FQrm%T@^Ja>gMUa~bp;+RWzx3RwfqMM+sAt{=-cWAJn}PAnSiFRx-FOzA#-tBk!+6=Qk9wu_bV|^cvRL}JjX>O<KZK|6`79zc-O&Wd;Tao3ONDKw|G5DXIlvNONCHLrEfTYGHtj=gbE{)AC2OWm?4^AZCq!}s42*m*Ai~ahE#XdL&vA1f-8%PY<pr%JzwNNYbGFBKG-PM9QBjE?PyrBfh>Kdo8zM#v+`)k@&}9+y{X5vn+L~F0+VIV0Dl$<zH6Dj@FQUXO$+w!xRNZ1*1RR9GFCE<0Imzw{fjO0rOPK5rJI0y4NPFh2|Nvh)&)26A@II6xDX<VnFm%wkPKqPO+|So6&F70=63Q^WY0T=P-|`_6dPphg~sq_jaSgbk{|3xyEiw6>)aB;$^l3eq*wn>5L8#HZ)eWKU>@&&om)z9?m32>J5Qk#1$QJTxSb_;*=QDy$gWbwU36Y6Y$~4#oAO;xfA{Qh6mgP~xL{-jwVbB!xd(>ztC%D5O$vDSfu@Rgmt9oVgZgG4)NHSm7ZXx|Oc6<ATP8MU#*TvUTew6HF&JbcZeaB7bo(`f$;Eg2$KNP??s_)$H1*Y2eLP~}ut|Z)#s0>!vx`Y|TuZ)I(bX=$?3fH`sgDHSq)ayuGQ_9w#TGH%AKIZUdtJE-wMwA=5DSFKaueaQiFzFgUPJ+t2kjby9DT2TQjo@HB-Bp?UwoO@BhQi(E1*-YU?4eGEiO~43xr`+mZ0T2-*TJ@{ua>8MkY%|e=Zc%nDrJy^14c+y?~gT*iWEVUv56oY1_D2TETj;oPUZu^3{~t$}qc>v*w39P02F&|M^%xI<~LIw$e31WegFUD-}le($#RyZG~tFE3t_8s4`gHs}P~J+DeIURiPm-sY+!um814Fwc$aKFdLg3e^iKb*P%)+!1iJ~KY=faVOKyR%sr!##b;$Zv`FZZp;{f>h_Dbck5kK#I12I1R1<5DMUvsU87+W*ojMk$OXlh?iW7R_)uwG6{87s#lhkE;a)Jv5@{nK7zi+Bg6xiGYdv}b>DyrDhN^9Bf8rKgN_I1=P<!M`tS_2RzyKR>NIY_?2_0*YK>{c8Fm4P*hfD0fmau1+{XP8_KRqc?ekIcPpM$Kvxc!L;AO5n<Bne(e72MY6ogbM9^7f!>Q9(iDqEcx8<pNSo3c}f{v*C)B*053}<)PMr$D+$UjAZ+Cqqp&@*lWV)T=728FBFflUK5gh$8__389h1PJ>p}Q{?giuH803QH>5}I%6%%F|p-QTJD#o+ci%CByM3tNkz|uB@v0TKS&xCzFSHZm0MI0rgYZ}Q;fPps(Of&O&#XowW@k2~H`%ukNa!`{OMG=$^#>-z+Jkw?ACm8Im;ceo{c_GB-9WmE{JqR$D%-|#OG=6pm-R+6~&AQ1{fYAZ8-KG=EKEh~^gI6D92hDadX#iSY%w}+q`#9i##V$Y1jhamynlx8nrvT17;d~X)r4*_RPs|8^hfjb21f^K05=40Ut@R9eGZvY_ak8E<f4x;0^DyS&Q~&8ljA$6>?+n2-Nl~1_sFJAHozOb(sWNAHl+d%h#{~j%47;P4>4!-6rtk~;hJ`LD46wS(7I^0d^=>AJlg2)QgkQ;i%#ys&42w&CZ1`xXeqUyyH%g9}Kihf<X>C&<&0%d30Y=rzGNvJ#bx_B@tRKQ&I?_w=9&JXo8bl~^ja3EyZtVf4Qc*5V>Xx2RvIy^~eLG~PMgy1bHtE9X{0fwQ%RAk7W{?z@=CY`!<9aIDvANv?o>pGu#fHwa=xLJJ1PYv<j1bQ{c)x2zlpgRBj^0qhAYO!k{s<-JL0<rdSv=xzDQ)!a6dtZ-Aau6nu)zTWbchSp_Z7-^RE{anQ^?fEqMeBZI0&_~hF#gg+fjKsEBcQK<!O1nj8bTc<-GQa2Hjx@vaD(|FKd4ecy2g~u-o{z`6Sqslk9epDF-+LGXIoCkKP$gq4d=on7(Ep0MRqii@1eAeI1UqJCQ7J^D?-4W1gvL-`$ux9#X||z<Wz7MX+58q7XFAKwE%KV?B6|7@hHzt)t~=5^*i`EMhcru|)}5MJ6}BFEobe=t|J4-KWM1r2MYw;5<nTqL^U}7s)51T&GUc2$kJB`h<i@PZbwscV3JDbm`wE!oL5pleG(94oT!%+akE8M|86il?KKSu_SpTC_M^rQ97N67@{2(E^;Wvx`7`Vi%uTQ;WhBUa~aUGLrZ?5BECsQ8>KPP<q?_{zCA-=&2Rw>`7pbr94Lgozl2a6eBYSTVF8_Q22~vS?oRhAX2UPuVD<$of`J%o3QZo`3z)rP4d#<u%m^ufwAV>e9tPw8bBR>x7nlfFz3BQPAw9;0Z>BQs<ca(Z?Y-tzcO5UBMyhu`+0wMB$um(UXBP`D=96IFgF#WiRdR4lf=0+HFVm!qLzOf@eFW3~QIg#9Ayk#?H1MXFHWzx8V(6Z2I(oaCd~)i%^=xv#GFN9e)y?;HXyC1Q`S_)qLA?6Oll{_`PCP}Cog&9N*nS3YSEw8612cs=@N_SrmnIN+L~aahQ&lgS)}Ig!39=DIn06jD(sL_?8+F8m2gMy&3kPW}MoUSQM12Vy_7ifA=`r%K%xW5TkQS;-qfsMiSR%oLsN$t+T6|ei-FmML<ToJcJ!Gl=#`GLx%Rogr#cx?Uzl^=O%}ag4o2rq|Cs^G27vJa_Xa&G)kWp5HA+37F(K}2KE>NT$ko!a)?e<Cy`ab8u13ksND~hprhnBZRZ}h84r@dAU_(i54dhv@BKxV`v!ky~brd+0cX%8EMsDwp_%KnLFo{>2_{a|&!S;xs;08cpE=!IjVjaXnPA`p8-H<rKvb4gnALV@N1BGTs|)+Y;OmD%n%kxr%>uK2=DZ==c~RRn=j5s3>CleSVrxZbsm<C5?tK?5j5`-EhSM5KRwJ%`0^0)tHWmw*(SU6#R(SRz!d7A46>om;o*ys%8KLY8YXNHfD61kQ;{oahi4;%YfFkM)K&Xk=nLKe!Zh-0wXJ*1hD_&VhRbJ%ou9?Pxn5S_z-<1oFr6F9)SK7M^g1T&bNU{+F=}50p22tEv7@laF;|p}CS|QGlw`)H-aX>}eGXQ$2KmL_`>NgULV01wMqm1F}De@ozzvm7$ha_n_I0c<sgUgVO{b+N;<><=YD^a8*({fdEGV!*fFOsaH0JjZFC?a}QKI+6y%N{6-C+mM6jqN{9Ev;a0N}YvgO>8D4@QGO`N$zE>WR&429DdbJdi_KyB8r&t#tj|O}a`Vq7{rO51IRWVUDYC1UDSkVLwL+ZgK(mHy>JGd5ouG2$Gg)l|l>F`2f72#rf4A{_64$o+LU28UT?b2fS0=Z6t3?1^;%p2CTH-?#MdW<IFf>3?OV3DeXb8<~5R3L+?3`r=)=Q2_D0jA9@)_m_$H)T2Pq*S&lwX@83ktgti2HscV&81fyd-{;mahujK&H`>yDK_{cuL@wk;`X*lfy65Y<Py-M`jl(EGGiE%pt6q4vO02K!b(|sj?75@^67J}N=RagUdWdPtWR#fbr&fU1hj_~hX!*l-!!LfGz!Q=XcqVH$VGV4x-v79VKltKmAobK6>17_nX)^|B?mg<hZjzZz4jvv87qE<sT&{-+OINyo&RY47C?Xuag#~_fW|q@9VE56e+IJNvv<icgM>06-etYLZ9H?ER(DoxqVnwp-K}P=fE6|9_|nU(Aa11RW1$fwBW|XBREcPcHYbmp*W#udwp%wxNwfZqZGa2_h=}n4#2jj1G*JOqeF&X52AsfkRrJB-(UQ3iS89g^wm;EQuo%!7q;!8Pq{<4%T}ffm<)$nTNu1>_mKX>B$Uw@sy2P;XF*>7ArH}YP3u{E5MPa(j$GYf~@S@L_N4viOsqD1e3q{0Udx^7r4V|<seyL_ei&Oo6SaPMUbs!n>1-!|fko(7TH9)0QM{`HO$#BV8U3(x+ajM28b`!%mRA)`5#R$lXpD<3ggm)Z`V|bpOGiD9_rI8J8F#qNl$$;N?7f3=B<4$dgaw?WjpHAVZXZsRHaa(#ksWz=bd$+!}2sPn$CPl)q2%K2#h)PcIq-)`!>J3kTUqnmjv5kjycGK4x5S?>zm35VyZ$FZ5M`e=qLr+>~eg^uo=_$g?UQT!-T1~x6jg_>Xci=ZwA?N$&cCDx@5OXXM*L8MNKUV3?1d6kSTnrhZ9fTF>0n3u;0}C129UDqKES{rF=g}cPtW*$U8KUr6wmc?lwzTx1dd}d~5>7i#VKyz9#XUM4{LS}mrVxBDmdzSCffsZl335Y=nh+k6u2i%&Wr$5<La+OdR_%q3mCV)U?c(SY(2s@+Bd1Tz?NO*0sq=434SWz2(uyT0y0@<seQOiG6{}LE_E(+soRBYNYz(7wNo_QL#l>u*oa{8=OW*DqigtyFXBKIaiK~8|#+}Md{4}(YeSeF+ZPIy8A}0w6a%tu&Wa$K#ShduZld?LUgyW6T&jmY*4;v4rA9QLEECN>7?`bIvbhPS67js*6g?<pRo5Kq56snW#F4umk&xX_+ye-Ub3JZxmt4*IvK1@H?i|ou6<`9r}u2O`T^!<Gmy#T3`)Pp6<cT=FHi0KXjnAR7^n}s;7xgA<8AH6Wh1#4cS!ZZJS=Bm^R{;C0ro3znH2(Tw&plqs~&xSee2XY)SMB`NIl!P752Fd$t7j@=dXMs0J2s_ZUJGh%2nKTXlig!_|eziHRQZavD!ZKt&kUjZ1GjQoEjwvSl_=+YmF+=T*Xpd9e-mq`u5(EYOb{&|{`X=-x1r62}=RZmm85-dmHUWUJ?F!9&f5?8G;$UEeo}-ldj}Oq4!39P%R^yXGzDX+ZD<FMz3FE1ym`p~&ZIY{-etrri0M9viqr-v$DKk3lWs>7E`%GA?c25$nHYWOv-@kb`qVx_NtN(#w7aWmxEyQZ&#&~Xh%7RBu?2RXOZ<c}yU7>unxKhT{?6dJ|@o}EfVwviymFP=lCkE?r2mM`Nd(`qYV8zsyL>Cc1!rNayfU^K=z<G<fOKhj>RcqGG8D7h1E0T+wSDm18M|#}9C`9n-7MWQLgAwfo`qBhagx;K9NoYXSPikvhQ>svrcg7+@x<QY3J~RMfRnI4d_i*o@5sr_UXR}DjYhn!pz=U6_|AuTapXN#-OA>1(m*MB2zn6osoVeR!8dvhpjvTkQ!oR$uZAK!RB0yVo%#(byzS7V{IDM~e%)*q@@9twbT}Eop3R%kE5w{{$IXtulQ5*>;H$on*eLlS6ZHsVUXMl8&ce)Ho8iA!n`ADJJ`c9+rToD0ry2`&QxmNk<)U8y+097T(l&f`L(fhx`#~Tpr{QuJESC6=-gWJjY${=|wjc_^-{zM&OJsvupkUNIR#QY^S!`8snabRfgHZVf9G0$WGixG@PL=0KPdtC)$PZgwp+4OFWn3Q#m^w)E3t1WfteDCG+dAV<1QG1SsBN^ay$VqI4$Lx~>V3C${`D$qV28b483g2K5HqkX~w0{C4i!f>Tv7GH6dnaG$2EuNIel)hA@6<aF)cBA61kXr!9`auDwi}Gsc_k0#5&`Mt%EgikJ=pATC6Ftw6yt}b4biRGTEMLYZBH=dGvrgsXN&>)FKK+QrE11Wp`@5^bwI~LEE`3C`7~xA^Gz9#Bu>z(tfYkD+tr-$a0-!E3)HN&en+0Ma|k`J0B`p?pv9hB0v=*cKTIUKIlAa-f?8AHo1Psic}bgSF4F!Mgwu{OP1hvW4Y)zhbR&s3HkN<_o_4<><b3ACBzHHsl9mc{@cnyY4vWXZ+pqSBlnp$cVgc;Q#*?<Y%6PKC;W#~&qeU2<h90hxf@n@|&Yk{`fx3-e$jw_riCv?24$USf$q#F6GwjyEPPqnD<m3wbN^Ju3zQ~2vpQQjN5@d_o0P-II&nnQf2%}Y-Nyi01lM+PI@YK#`g0QvSPHo=UKt!~LLJYSS6P?lEPj^^f*|y!VLco!?wQMfIh|F$|U&-&QoHEa$q>~wtgh&daNz!Gh-wq)_OM=TG)4JD^`G#O0tMarGH@#p8DY7Thm_1LN6b7(@*9VGR+DbHfh#{{*?bkPpS<*^$kBH0W2U1p|0kgR&;i#AJe2Ttg{)su7bV!sZx?pxc<7@2F#MH0LT$*JF_cOC`T6#hFI&;e4L$2y44D|{*9x5;m3Ubiyhz!hkIpL%<QQ2V@AZ?jTD#Rn+z(trIiqVM8uADg8Qhc!Zw8(!s&eEc<PUKZLE&YL&!TtV57w{<Hmbfgf&b%KAEK=qMEb0)zjtjNyDJ^caEqczxHf6X{S;+)(gB`jj>PvOS9d_A<{M`{I$+FOTRMg5L0_q+vGchjN9#u{(Jh^jH&0fII5jUEcuqu~Qt}o~3*gNW{BHunquVIfTwoVYUIe!PMW8(jZzdFSaSRjN!$KvDX-7rAwV!>KFlvlY*U=iSxF_;mMIPldyA^AOaJm8!Xi6fI*K>$m(E_HP>7BT))uOuk~3<tizuFYb5M`~18{t1kXC|4G0ZCFTlD5)0N|BeY*ljxd<#3}!$AfHIn#1>+!FBIGw5;d2@qGAk*h<a^3Wb4<hAEHN!VbdZy08AWASsZVh;p2@Q?4U%n`2@!It_I52BNDbNDHj8YmKly?IgbT25CVP-WpNgUTs({;5P>r;&i-WhpNb0oQN-+Qyyjalh1MQ2GFvOw@)B$u|ITk={*IINcNRk9LcY-DZ;RMe$`5#YTMx99iTNlDqT~e#4i=hxK-n?iOhuD}T0j3eNHe23;TWolWU`+1uEolCMLimlKoo|g?C@Y+@$GD{seKB)HY#)$cFYFeCn3Ad?Q>K9)h6;MK*vC}2sya?NhErrHXBH4t2&f;YFCsbp=7}>xp;<X!gqqE)fqMk$XYchoWjo+Sp*?pv4UyCFI7B-XKUEcg!C<*A;Zp+=ZM?b=O-)>u3$eQjPuH_aFQIWJR8z5w1H%QbfBacgAe8~#shAEkc`24`D77$>U2OAc$Lc~4{S684%7#>!;cD+UPUB=d(|ptiz@DXsg$bq$usL{3rYr5LUmHKM8#vb%}jc3K1gUB^?pY`TMo^AzC{~TFLy+F9W;DM_e7X1&G1q^H=M!kF}m2gaGDsokHkYC@**1bJhb=~VbxxXydEMq*GLKVcIO_3SI_jWo*m?6mzJ}^P{RcT(&ecY>Zr1&1PmNdq6aDwJ@8@W=C|V0SjoZvUS!P`U(?`p*l=*{nYJS1-8Y!_JrGhL%^FeuJepoGPYvhJ3>~scym=!<YeOuBDAm})(k0oT022Mn)Kf3K&N;9w>~qW0#I#ixbVJ5oNe)|C*057Fw?7C~OY>%Ci&(y3GX5!?vM4O`sQ4<LN<%`v%9V4W4`i<rZad~y61rU@t1k}9@v?c*SaQfh#J#*#sszxR2tkSs5_vNSa?jtV`R*+LWnsrv`b3C}lX^g&5uUaO+~+0F9x#(Bf7{rJ56#rj_Q0#!j3i;np6n<z&<*Z^sh+joYhNa>vem#hGb}UT0YWn{j}{C;d;_Y%hwsw?-i^}%&Og2Om#@3Xr-`Tt6rbDf@@5d49>C;N`WP7UiQXnrZ1rkX=#~c$I<g~fq+fcWZ#|R5F+f>N2Q{Kl(R+3@rP!%gvY=%ya~EJx&eu&=<)4xj6&GQ%V!%Y3qPrR^=ybZomoYMm#d(g`aH6rmeYxPN7h2^(2I07e&b=SZpq*vR2n9z!`p?dgeE)ZZv!H9%f!Jh~<1pSs=e4l;CW1$y#-orpLH>xBWuooMPR|V){<l0|z~ql3ZF&+*+i>j{47!_5#rrtZ3Y4dVsE0mf9#sFrH*!jN)=-BPrI;Beey5SS%3UQEB(t)|OGP8nR8jm(9m!<nK7<2i-jxA~GL@<<vh`;6hf2fpYbLoi$oNt~;wOr*O@qKM28J(TA1M*bQ)q|u4JC&beniCU$F-B@gI!t$DuZ@E_3#vmz2U6{OS;Tf_!F~p@20pJ$dzCl<1zwPO~GVa^8grS^l6KS<W)SOlnU%q3}rjerqniytd%S6y<V+EmcBKH{pK(l1+oXF4fumWJ}Lpz=k%$ctX^N{?p$zZTc<L=OoE@vuA1eCtf6xm;4)zC24+A;;1rgaRAlFSYV+}1u48n9-i1@ueY`dkU7B0bZF)Zj@7peny|cH<yU0<Bl}`Vtm^-lii%r}@LVui>OGOL)<%SP^;WkyW0qY(Iq;<S2+5jJ_#_y-qh_~Z4(^QuVm_k?I{)kf$MZm%pMl{h0?9K}fP)6ykrp;wV4blk(NB!~(g7`fbOntf_FtMl-9O3+w?iMQ>PEctk$f++Q66RJoWx^3@V~sun#hv-ri`dY4gvS=^gefzGIFbwH`32FMbZ{DBz;)F`N!;=}KsYe}4p?GRm~sdTj#yC|)CGEns57;-k<Rs@P3^#p+a`ASZ-bF0@FTDtYzS4b6nV4Q3F-DiC?`o|I6%~!EC4u+kU8q5J49om90iaAUf-8pT+`$`4GLEH7a7zF^#vAoN{k~-UNOvg6K_3`pg_Q!hlG+%p=2*5T;=%%RkPpnX1HOR?t>bnhtY5uj3K4#riVSSnn#$n!U9Ym_bavHa0-A=j}tShWg?RfXGM<bMl;LLG3Zk8Es*HqcsKl5bbQQ%`%a=-l&xRs@-hW4a|rWv<#8II6m`cjJ%`nqx5=Q82*NYt2ut(b6_EFWRNp^J_(xlWUne422{{PR4B?+y&L&lICufMFN5^k3k3J`ui#`pOb9%IhCY)%kVlC$wI^#w&fB{7rV<y-4tO}-$Z1g7r!?Rh4+p{Q_hqanl3xrV%6T4Jh<C(><v77Xponer~ZS)s6{D``;Y}Y>8d9X#Db6DQe^VTQqTj&CR*c0_&pz$Ovx4(PrsK3V1Xx_k%j&*cJ!Z%=GPYQ+7PEdc2p)fh(+SIgW9hX?Z2d@xhg9gFDTl7{}WYdzdK?O|j5!?wUXh&ytda~Ezjl`>BY6$%PmhMRMq<$c|d%M{JJfK4DsD&`M+4p#9d)H=hLaNSt2SCl;fX{MT1)%0HsihU+5|laqe}zGnB^ACIIz}O+{K6<a!Ce3Sb2;Le>A^Bjvh$M!oEo_TMmM|FJ~HAUlRXSuOcVFrTuxT-4JX>>1?{%cSU1zg=jkwUCMGfoZ^B$5s2iH<N(3sGg{ct=iUUx@7qq^`ud{S0$x=8>TN(2w#FxqZPIX_q{7QbmaM+d@zuW7TE-Dj`8g|${xnj@#exnWqkx4nWsz4dJx;GE9n-D@h7?`WAR-lCQdaB(5#=|S9?A1r3RPZL>uenT46KLf&$p%#Fee_$Rv;b2s=c+<IKYAE4Y$0kNN=kG2--^Dpj*qj-2Yr3KMu{c5l9QIa&JGS%)_A59>|p~x^YF&;Z>Gi;n*%O-3!zX?Cz1MSmZESiX`M<2fqrBP@@h~L4QWtkA7Bl+dQ4`blhA8G586nnxS(qvoq1{nVnI2gDXy>W2eG;UYv=F}GN*@lB{0qPd`4JUVgvbxm_&t@P);LUe5dlxtjUU<LVB7r&L`zvCYWj5IDTiT8sTJ;@{qoV>W63P@0<2iy)p2fpH)qX2jI)Dq|A@0%uy`0CzHVoXyC0wQC?{lzh+sJDyeI(+lHjafJSjy@qoDx`70#hZgw>JmkTkT$!Bb3T+*Xin}Pl*QHEj)B2ugm@|9t-Oioz?1bvZuw6Muza>A4zW}OB}j@4AKj^d5ActQuAiRE^On#p9=ClvMP^q9bcM4>lH_kc%5HJY^=pTQ?08&HmcHiEapoT-s-!TdRF&23&CV}K{?qVKrb)84aTWRVHulL8W$!I*~E9}7g^Pd&e_dia3k9vHaz$t~F{J%cIF8Rjb^8A1q6%DuM3GO(HrzxdI^18Fl;%e7#~3E|clZGarI85iEn?hq(@YE63@7PqTaP-=O(D5>j^Oi)j$>JpAr*%Lav^UuNJpwJdl%f%9uFr5^|A>keIhBJYiW`#aIm~q`d80cSwmUg5tnE;065-5KY37rt-cT1Fn9%ypmWI`r3BS|&@^Y&l9XCeRqL(<!bmBCO)cBeC=>?X_>^fE89-@9x=<S}!~U*X)4@-IDalVbfg<&86eNa*DMSL6aKwwh)D!0P@Z5`U{H`NM@RfeU5%q_v1OP$tX_(m+>PfMeJ<QPjq~CSXcZbQ56e+}4N`2orUIJa~}zFqi@qz`&LA#-4?F1^rF%Z*mtw(%Uo92h(J3Qv<f-uEti#$|9y{4<SDVs6_KA2`>AZ1RRW9Y5D76;}jmg!BnxYI6bS_l@Pi};?QN+tSzSt<-TTu%P&w1j<}+@u6GsvE*xhrg8-S~G?-dRDO@hQb3lH;FA>So9CkCuigX@;;{SQkHS8EKu36+|O|s0{dtJ`8<#LMFDrOWLQWF+3dV`a{hT!d<6sH)_;o024KowJ$;4~HB5LCt;tcfAJ`=xntkC92oj|6{=lENBT0M_RI=gmf>JBg%!9J&^=)NMF7^p4&X+C6B)iucyBtY`KEPvAK;69GR1gHHPCH~*^JW5b1y$}GE=kA@i1f4Gov0t{T~ENG2I*OBkFW|t?9OOh0K&k`DE5Sv*G9SrVkWP6N<J9re5D{jp`WCInmH!(9}+Bkef4IYy*CWFUk4gY*a!VH%>kD39q705+JKes~W=~e8Syni6t;@&+THe<=ik_LW}*~=w|8rFKOS(`6dxlQPi?%VUc=oQ<@5$X6FkseZoL2{U84Gqcvoo}bg&kq3glG|I>zWNL0fa|XwPJ)E>9@N_ht?(Xe<7>C_=mAncfvg1T8G*PWrR0N2zcxxh?21*eVTIJ7Ik}In-IX-#U7+Hgs?3)=<DZ#`b!R0IxpO>pabc+<y7*zG;3(mV4%V%!GiX=Dr<?E-GoDnQ=g=4|igyw@FTo?^fY>PIV8FRZWf_W#{x(wcGDKx&GOzc&ZWB7ru1+E%Om^7FEC~EP`RH_H@UNGX9v+zwQ1F~3{eC!F45u)$VZ1Dm8BPouo!fyxa(VdEu!nff4aNPz?~{?kvXON=*FtzvFEaSEMk<M41bii82z~xuz13MYv2;2!<Mv9DmHB(&AS>?Vy#?l;7Ea41GJFaF;p{a)&lk!U_@F;wjp)n@L7)Ql+%^oA?(=!WU?WJQX%)`Ay3IeP%7|en7Y1u>A(N66U!L5OzH*r`&g{UZ!e}1T^DsWgAX3CxiX?_fnhQvmsK@%iiaU;hr|j0>jZ*DjAlvkVr(gv`*H{M+|L}QGRc;XoJaB{1&V=-q2qre{umUZ?dJC&rSL0Mn;!_o6+ab$YRqkrNQQiI83N-#eP*qi0K$nE)tq6GFC35<m=aY!xcSvW4&r%;b01o4%#<H(AGq~+~1Mf86&Cly-@7}G3q~ikIl}qspON3AOU@>Ml2^P^yDMre<KV@<~Y*LrRL3v$XL^h7Ztk3$F3+jqD)Wg!wP)X*40bs11c4rN;5ATIg@lLy!`sp2d{O5eWnl7orP+o<4w07=ZkI4t)BgYSH8R-PU=@T)Kszb=z<Q@1U@yyd0KTv1yVV@ZzfKNpFw1`}0G%qN1&eHck-_v0fN`@qx5R!x<nlhzwy4lig#NAF2_1Tp0v2CJyB}ph#kBHN>iJof`iR4lpWLO>i)L2XQm3{n9F0Tuh5PQR5r_ZtJEfY!5Zq89RumHD}Aa<7>z=mWKH9c6RLOEI?j63;!SVg#;_&Elc7mc?GF@bS!+0n{Vi;Z6G5tCP82Ou?pcOcRWfi#e@{08CLb_ws40Hr`vOnMaH$8=*w|IQJi`WlTRBEgy?Yz|l8(i;C0DP>K_bWCnfJ?qksq(#kejnEP)VkSC1%<hOr&(Ibz8_|^}QNa})o75pPNOH{8FG}|R7;6~AnQd7D;LN84OmLjEiLBk&Ycw2~S_gk#{!}%QfkTFjpo8v__QCLRR@DR8vN*k9S6UJ>&Si3u?_@GjP&Da18|1wI?}s*pavY<)1ur8T`7hHFDm#zG5GEWXE)MjlK)lE{yX`^@|27{DsI3fSfaMdXhcsQYL4xEHlsSCjiy9w~e`US2w>f5_2yEl0h(QCNgMW5F7!)?{M?XYMJolqiQTKzDyq`ZldHjj>{sul?wSMYOA=b}44Rq_Dp~{=<LntyuhPH{9lqPu#q)5?OwoDd}z!QiqISZ8VoV?)>kRt|NrV$V&wC`z+hT)uHTivu2D2tfESinuUF@yJ()0?=u^zKa8x1RBI`{K?G_b5BnU!<sF!VEX#p2xbd^Nc?*d#}Rq>*&y^@7x7#*Ge%lMi`;S2)HANL1jeHt(XA<JleM#+}MKVOy6pf=XVkA$ep4lhNu`ff?Ea3&_bE187Lj?fwBP1Daoa&I59pqI$x6r#5CAV&qQ|A;2wCJ;*2wrk8#@;Y{(9{c4TaBM0WN=<)wIXD}<Wpb*xE1k1{D4Kilf{CVa6$W1Wk3mQicZY6Gfbke~Ujw+K=z!tzWFnfp7HD8pS1ePK$LBi3B1PRtX36C;i`?C+ul<f;qMCoM%7SkWIudoQiMV4$+Rz8E=hk<{5a%E*`!IDew>Y0fwDIpNjY!?mOBeK<GX)^cCyw~G^dT(Jzh3d8-=qm#WbPV}u%`rqIQb>gVUbQDdy-e@!2uHS5eqL*2uF6Az6W`GsS;+5(6{HYHwA1{L3(H+`<8a_2LSLjd*Rimi9AgWHLz0@$m#Jp$0D}O{7L#ftXr}cHbUOV1Z=&r!cu6XIu#w!Q{cmn;7ZX1RUZz!lVL-Ifrv|Ufs;^=<Z(Ed(%^^nTXuG8l6RVSp03p<*Jr_qd>2rc1Oe^Dbl08EaT=xs^Dpqx}poFdjvi74@-gd6QO2?xBD=s=oC7ZF$uKFknknso~i9ffk*YSX{k{#N7BY>d~<Sg&!Sv}$ac%pDutnuKg?FOP39N=mU)bRwfF6%)rP;rtTWyEvQJ6m+ywmR09f?d!k9)^O~CxLAG)L#>XW_~j!I#Mik=2fbKimSd?%MhoO7O1RRG-2b9%@P8Yg>Z+2FVX(;|WGp=5tEUbk{IutEq;FvSaC2&KNeRPLZ5~>4m8h7&xa%at!27g+%MU_~PEVqQ%B0P@RA<fjU)4t=E2m}|;e?$fxq>=#Ur$sW?2Ju5kjn0L$)1I~IM>0${xS&9ySOkSkVMaTALZ1f-IxN-g9VANWw2@d`md|b@mStjR8LR9l+1!^yI`U@zzXRM7+6Lqzi-|${E;CPk;fNK5WBUVa!VI`e-Lxm$2LPi`%1|gzcb=9iLE#AZX>XJNZf66qh5EP*^1thTaqMJjMl=*2-B9NQGoBv)S1eBA2I$cb)MAko%3WJTrQzzlsToy5h(@_%R)We3g*8&bBgmo!@!%k0NX|J<*Fb)xk-w{zat2{Ed+FkW^=MsPmTgb*T)GO3+fEj9cE&VVlLQ@j9hEs6eX<QER{B?&Y-UpAs@`h;@m;*$<)Ss%oZ9+h!om@N@ZIYaUKwClfgc(R6-i!0=TnO@GSa@1z+Q*Xr9dk@8rL>jwN$}8#uOQleUYMbb^&;B$G9g7z2|+1}KZBOq=AbSNkKY!)!d`KA4e4@Y_B?LLmIE+>4ZrRc!wof_*uJ8aMJG!nImKb+81Cdv~`#gQdLUwC~h{BBU&FN^|=@s2@YJyP&^RHR5M=E_@f6G?jgWa{B$4Ejk27HQ0^+l*X`CrU|d%EnIm0L~w+0p>n5!GNdD{aw@ZRW@EbsUWjLueYNeeBmXygxVsN{IF=NX&Jb0GvRdq$Hp@`LKp3mx9gekz)fd!z4J+B>YRAf!S}B-s;4t9=W`kN#CN?9|7!W=wM(FXBjPM}s1e+0NU5n|&!O503O}HnwlBrPVR%P-TZe>5emeTRDqI>gfe(V7aFl{!n(?M+=@gAMvk#AzuE`H>1o6%t0vGwzFLx7=(!ga<E4^@&s?pl3_zBr;J7^J#Yh9Un!OJQ#srvRxG$bsb>ta9t!VRl#kLB?RV4Q$EfoA#$O*1*6>Z)ky>^DBuHG~@+((I!1-<@VZE|J-vx{Hl+qC3O+$TOR2i4oI;7k4OqkC*;Db9u7RejW#q#>7L--w4HFF!4M680nUKad>IU^38IcN@zX4XPv%^bI4@HTmWMa>Bl_EVPHgt)EXA>w=o=hUJg^mkCPQCJxp`X{-4o+QB1;^5z~G0C22(=M!U!E`-jr&JRaPXq_r@IlcHu?bUaE3<x=OYEb}tw!onbsOf*j+5+a}HVFxah7BQWm#t1lHF3v@?i8nuCD<KNsUh}uP%q2>j>kH^%3z{_vX5q-{3#I9-n!t%qrmls7d&tQvm|F}3{DGOuy1SQE|qr7y}&vrG8SQz(7RHNbm*2F_7>ciLU46zUC0%lhQQvm?SZ))<v^*;dw$ixlq`pcWZ4<ZO(XmE?P=S~ca`(U;iu`N(Oe)~S^T#1=SF9gw17i2`P4d0}yYNw4=Mk^)|)F=F58iGOMdSf(S5uowSdZ5Z*c9?d2<yzg@D#PKqBCWt+zT&-7@<tZ?+HkVUTt#1R-9SVL{>F`~!stbg2jAV(q@Q6vIH)W`cGuT&3|09gXQ+=b!0BTj4N5D3EcF0b-69<8yI+kxl+XDV`sty`=i`2Z0r@$b;d_!+Je>$WE3dd`!voSbdM~S>)7T@NhVE>qBQgzVO1dn|ycYS4nL)wt3_*(S@^wz3t-oXflV4jP;WhG`J&Ys?NHj5rj?8uM<FpbQJm=R4(;f<vqBx;2Ij6Kxv&0gJJSQ(M%+8Kb=Ac@|OX9U)99SldQ{hL<>%(+wNgy!7v+5V;xvjKKxc+Q78E;AFF1)lMi_!Kb_@%?%>tgK(8ayFVonw4X$S@Ol=>EiM`~x|rp!3LP)GMRQ-5_F7&p{fC1G`7d6@Y};_5RVsGe<(MW$hjW+R=2N2DDxD3wpNq^`PLZ9+ZwiaT`L37&D`vXg(z=G|wopeI!zNFEbq-e}>wCs<1w|mH<i34Z{Tfp<@cIMF!Ym0yn|><wN|=kvU`itIWFDKq^bin%5${t6ry2^}~Ae@VDk6BZX@IZx9t8;S>?rS{AbC*9jVh+vhjR1XWENQEGaJaL|>z(1+5J8@GLZb2N+E6{Y6Xn%+EQ#X7vAAMx<p(^#JS9<gZsn)EzXtYMy=bS;V8#$7zi<~a!WZ_zH_m;~F+7_R78oy9`Z!1Xk`t3j&voQMlv$E#dEFb&nLk);zytp~w-CTjE1m}~d3&eT=Yd65&j+K~@%kAo4)q4oSEv>U7~R*kMyjKQiDX0Pd-z4z+mcK4hlVAt7VKJ6UY`yI4MhmYB~xrprXZp;wYK72L%KCl_E0cqQ3j4;Kn|Mmr|-RP#s=1`cns1@SR^^^Tegn3}Mx}PVnsGa)*s6ziUoStJ|d5>o=HGuXFO~tF;*1wCRr|nPQu(u1G{rDx7G7yC2Og+mU*iURS%>ZMm)W#t3X)`_Un^uZ84{}EsViSbwsML1SE0+SbjQ)R~m4msH<tOXhG|<CZo=TwOLOF0)8@e35&Tc4WhFuLjzsRrgt-D_I_HzCUzEs+Rh28x$P~_MUCLEX2E37Z=2V%PxF*)Wy6}U|Tq#QZIh&uRx&oDM1L@g05E;DBtX0S)8OeFX=2R~8<J((z|yCkEiF4*y8Un*7eASp)uwUorXQ_81Yx%)XF2|GQP;x%VLqfJM;Jyf)^nAb-o2}~L=<we>%A{#D49`B%elB66YUsKsjoyf|!p=lzXz6O+DgmRg}rGA~AM5-Kx1`?3IU0Cpns^t*8Z~SwHpW-USYh4qHd_9D7pgB>lohU4pLnS&_!?@PJ6}2l4mB<Xpon*VB{cPd{?e62*ACDw!?Ee{MDGYu)f;$G4KcrMTQpI(lcMs!ipaQXoND-0dHbSP)AQcZp$8yGk$%1c&0Ao6AHKcA0Bl_Z3CtNp$?7Z&5g4!%Eyq-D86?1T~OLIf&8;1-uI;*_InP59%**l``Q90s(AFG@T-yI-&^UP)Q>At8n7Cu+!ba9=f9>0k?;*dX%M1o&N*inu>L-@ZED|;<EmL%<EmX^#ZiXWlQA5^fmu*UuSq*Fs6ITl=?lH18jqJs9M1MMLm(cY^YPeh>2|3MSlu1s|0bB9grEf8ZtH8jD;5w!VfZN}}(A+cx)$dqk8;$SDRFL)B%ulH+a2_?^wlOvya(n~tNs$;Yw<(h{IDQZ$XoThAm{ye~(sfs|3@KCY{;zE1dZm-)NllxO|+yN!o0T^wb5hUb6#;mgKFehf-chENv)!p%w9dOx??HngL5}Wm)7pblc!vyNyNl--~Nr=+{01N;&1DrsJ1xf@3D3PMT8}N#tMzH5Rn{kxj^RmM#ueE{2NUoubM8xKpJ};9@DW#N>$es3<{m^U(087DPR|V$;*#x^-twyciQ`<Ze=oTq$pj-uN^E~{y*mBWasO_02ONCJ<Vv0&vHr<Sno&3MuGG*gdVQvV<%-vNi%KwqBK)9?-m3@#9cX5mRO9iB(l>aNXF80;9A?JEGO|Eir?-$>;-0n0T2r59(!OdIJr9{%s0eP``Dl%>$qHBFJua__Lwp4A-;x=1%_G)g6eK+oI@^bnr^=GRpI$hRHTl*reVlPNJG{8J?Fp(@e<|%nO#)eIEb6t^fD{tJ+sIRHMnES6RmcLZuNS>(Yh$GW0^+p-hslW>q8e}hVr7(e%Q={TOaqc6=!XCKjOn6Wm{CTP(o++oECsM^4r5r$}kEGYD*Oto*Lbs~hgcp$%dk+!Mgl8#buzYwZ%o6i*lIBrHwV^5}n)Wpz!Kd(<@Kh^kPt=`BaqLM71s^o=R7y_=-v;(DA=4-lF;TBV^fu6!ZsdcEJtROq4;UduB%Nfqp>Y8pO5TG~5fPF!QPP7Gd>a&r<DtTYh6H93NOV))_O>9((gb8E)UXca`(09YAYE(_rkN={%@_HasE?0`(y)@(=PhV#L_Z<%6kNOshtKtJxX6WHbc%doVh!1$@k3D|1Ofpd5P=6^1P}lc0yrlr$pe8>N{XULJ&c+?c^Qglxu`x&4={)kr>H*36KT{(#9|Mfi6IdkAeQ$c8Oy^5@+KQ(38W+q4fY^Z;CLGzNGMC_fJcQU!WzJc!VCv;HYnakhVvdL>iFpR3KBRO<WQg{l0f2dB;E!$D}lsQN~7oThrNxnK8>0v#!Bh+pz&<Fq#^y%jK>t^z>_*2N~goh8f7F7ozTbrbyriF)7kRdwVvvOkcuuIi%06A>{CcL6csV%9zNCr%H2dpZI%C5okpFU`MNeNeQQ_wIx^pej%K`z&6=s>_r{vbnoL>uy^rT@_+T!R^5HEr+irh?U`F`fn?M@Uh6O3on0$OZaI8Lk@+cebP_Kt6)=5gN3L^KgA$ieLHl&S6ajJ$kB*st&T2O6EUDpGo(k;kBJ1J002_gH&PL#wJ*(y*BZK6#^2i4aDMJZ_o78M#1xaakI&adD?Js}&GWFzB3#YWN+PDX&yw5cS)F#{T2N;V=9QbTIsY($X5;c(be07niGng=BAJ#;Q?R6zAmY?R6nkdTfD3ag_-g3$pYQ4|}Ag$l(`rRqGykjXp<kxI;MLA_5TMXE9OG$<&mn*W%~4J$p7WTW1LqQIwAqvt_2C?uT6n%9N8K(*P8(C}z%AU++amoDYDJf25J5u?zl@U*R@Y;>Na6A5YlrP&x+U5QF_<-;&wKxKQt2SV{AkdSm3q9!_Y<ZPfphygad4IA)5>Tz&j=%8VcFUlt=jv5qsz6bSGQaq6eG9JVPiYcSxC?1Lds0<~6#FI$KKm<Y79*J;afqWDdPofYVu)K~WMUf~Q86|p7ouN_+C1>9BrRaZx0yh>G5NtrOdEi|@=>SiJSsc}Yumh=Ue-zNAieO(5Fjb-UP$aQLj3P*S8x<QUQb>w0CDceN;d%N}J<v0O6Ao)ha2^LPjzmEZ%U=}sK=C5TAjQLtn#h=75Q{txHNi3#=W!-dRb=LRohOAPqC+GSf*FiSIG$u8QE`Oig9b(C;$37^U`feTAjM-8n3+rjf&z3HWHQ4jUS^PG@FfK@ijd5T3e3#F$0V4<O9^WbB4KaCvUoTUt5}=}=Lv~8U<f)`Dr6RTDBebe5Da-B6VJkX20#(n@LIdm<##IOXPVf@DBgNDIGSkyt&(~h7R7rL5)ou%ungKr&%#Ax?q2kF`F8IZbFbf1J7nMW+|<T?H<P=wgv?z+n@BHJZ_)d3<iM3Y@Pb5TP@|9XLO{IRSw1^VkQ~_Stc77C@+2f46mp*QFp(066Fm-vGV!p}q0ovD39Bl5mE4^O5*AUqB8fs~N)8nmlQg9@SHc3(!L{UW-Im>+0|urAC;?(wZfc;mKqb9Xjo(BrQk`fLtKoT&syT0DguDu`)9o}{GOlc8ncGy&uv-DA;iF<F{X=%6a$m_bqTIVtl%{5}K?BsF;Z0B*5I+NG(C{WmHXO3C=eFAI`By|G=(xTH4GrZwUVRO0MHUaQKF)xh2OK-o2yE3G#d`TR)QlWzW-BjM+{l<U5;o*mrHj|YyN>Gk{ix8N+giGk<>pFWPL~JNs%sMcM!lS&N>qUO%19X-T4iRAjs6}Qx`&#BGDE~>&<v0ALxif@45%3}Ghil@$tZRaPR5Y7xz~4FhLp>;+Cmr6uC8y;NAxZuC}2iHfMMaihy;-Y5ilYEd6cr4a6qhg(sf-L9U37O&IU!ClTJuR6AGf)4uk;_BZ+w^OBxH(lOB??h|=R>9?HTKNft~ciwBM<9+8fR!gw!3h6is0PJ~#f1`<d_LO_%T3-$I03myf=hI>LlILO$n11ykqI!aqV^#BA3eAQH-Y%(w8ad4nw>`iqerkNcNetc{+9jeWn0gnwE3+At5si(t0h;Oz|{nk%z|NP0hu2qvM|1)%+Y?Xb#+x%B$EVa38t&ClI@_u%|V~rc%d*As#Th?98<!{coxw=es-}ayBI&J?=*6bZ~=lSo-x>2{aEpxkjer@X*H^<s4uQry-?wmE<{nu=6|KIiNHgBHomzlF;{M<Zw_0>0(HOIW$Ro%C)s>{vX+~@Z0%WV1gQ(ZOnS>0J#H{Wz_)~=VWyI;2L6_x3)es?ar=A85Ewsl=^$+^zXvHxmQ|JBS){p445UDs#rt(Up=R)MkM!bW6@us*M|mKj0iu+5D*S!?R~A|NSA3EoSPSt=ug9aLy3?f<Oxxs!406u{vDgvLcDf{ld?7R;uyK;*fKv+yO^?Y|d6#Ssy~gG%SIFk4Wxl!k}Gg08&yf*0}2^HIRqG_W87g9Z#PlVyTf6dFXPmKF>IrklCWAO?j7Y9(r)F@K=2o&w&3(q)Rgk*|joWADI=JPSNe038PbpmI=_&wP<RO9>8WmH@vbd0>wcp^Yd#3l>xdS2Z3UNDq6DhGOq&Xqc@GOl2Z#L3onK@PP`K&d9#XWbUd*lt(u3eJ)jsp-3s7=#!$DD;U6gpu<aoomU#^Gbfr9O-o5bp~j<lLhzx2{&}p!05vr1y*mUGxa`&HyS1{koiMBUFjp{_My0#f*)@gPn9Mp}cJ#7bjkR@csf_iX1D(4R;&&Gj#_F<-)-iH9TmPo5%Q;o;b*WOHm9d>I7mG#R6|2;V)W}@r`!9|AC!H$Ox4X7lRcYnFb6F#*GGTaSE??9&(?PWX3#fpz>EeKaiGjpH7g}5?ox|jPUmVCqzP!4nYHhN#N-ha<pl41_#F*@II8W5=Dx2CEyX96<@jKhv%*@p-y)Dg^%1bv<?`y7YpI_lX<=8Mzo{8$?San^j%c-ke6k8jEam=Oy%dFYNm)32cTYAORx!b$_SNP(e8`as^wYF=y7R_xUr)ks1+&w<G=OUZ3sw#dexUE#J_(WFOPTvN%llxq{nK^N&pNd$4oQ=1glUr+db6buSqazx8_ZyVwXKP8_ml?ONbbF!88hjU?i`{b9g(&r<bzxmlC_$7@k|2N}K{m&)T6>%JIs3xt?TxQ-GAHF}BrgMfWS-_kO$6jvQgosiW=5Tgo&L@=nZBFJd_VVY;wt`J6)_9!J15lh_bZe@;s6o{5(y1pBo_$|*u38ab4q|bijkM6swzbCPK!|pUDuYnz3)0HGX~5<JY&`un?|q6=}_TgQrX>!E8(lk(vTA00rQa}i|47*i3Zt2?S~eTOo^P3Q1IX-cn{+i_wR}MA)I|{%)bI*vGBwyKe>i^ozi86`9iGv)TVaMCdM$P+a-`-Z7Kcm!IUD2w0G^DKlOB!)5>MqPnVeKE!a$v@m;jds(z#9D>)zPNXk(PZm&*VyQ+%K*sS$~#jjFH0vy~<l)9X(hda7@bxs{?P1(|#Cu5dq!+q6V%-_tMV#tAbQQ6vbSz-ITo)=%&40qdYVwWr3%B+=TO&P<M&94M51S$0}w2(&oJWAOoaw)56dcfk=I==^&r=1kDQ#)SG${D!=was)wi8kz+D=poiCHY#3`k0!VPtKKhmcBfur@gqFx`JWu@6<uKW@&74m7Oe(ncOG04AB@wyXT5?-=?W@vA<T@<c%z%2OZn?*L}{&d(o}3g=?;HGd`=P->s2_bH23B)ur^h|Lp3m-vTwrI6EchQq_ND1cDka7b^D`*EU1tqeHV%tJo61e4R$oJh%p_cMG*v$UeIZx8r7a?OSVA{soo>3?MKOEDRW65Mjb#AVh!w0VBb}Kmr5^3mz=6Fn|IJNF)<x0)qt>2vY$ZIH)vmV6Y&90U}5W(13wtVlY8MVFCjQ5GD$iX~6>s2f$buOcx0#feAElXaK>1gGvJy2?Lnrz#<8N!z5u4K{81&64>=(*Z$R=QN!GtnXfN**zFMB*!i}DHkpsP?K$7GpSw9v6mwUtCC-dgl5|sl9sKkq)-pSBHCt=1TyC$M+(p%;)a+%wSw_Fft#x;Os|F1Z*;`yEYQUBm9ewq@zO~A0W9XWxkds)S$KvMJAjbenl;R7ksb8q<`@54eYCAFWZ))Lh^<)s|wX;mlWZyJdYqX#Y;g3AE3Z~*XE1u8Fy}I@y)?70pp+aump%hSOb}1Ox0X9%Z5=7>@9j1<*$=pz>ZRS<=R}UOqVkDtk*FS+SS}A>=1&NHsKwL5v=LDx6Wxc+O+rsSK)pQp_*IpZ9Tl3WkQ&G;gYvO`&q9YOFjYDbhV9eYELB}dG6s+lP?))_`5Er%d^JViHkVF7MzG9pm=N0$O=ARr%1)L}~o0N{D*fH<AaIUBtETfcG`=P00oBWfd!WNCPF%`b>B^mSfRE3PupOzC2Y#xmtJeW1u?Mr&vARa<msKbfcu8vBGzrC&JcQtONYtK$^?XqDioS6!<xJ556lu_ly1v`w>u!LD&ZOmNLra*ANwRHDda@&YG^-#3W)-8px&4&%7Oe5y(G`;g%H<pn3FQ2<QrQ=^f0WLkfBsW#d5N%6d1>2aeRC_d{o-@%s<2PS#>ozr_ZQVNdMdvKJ93hz`WJBe6vN+f1EVYOexrl>1W5F_6zHw`3o5xXcZttUlMx#@%n!nn(rKYl8O~%&vc>#Kkn)8Bmp;Fn)B@@@RmW`bqzqfT7DBV-Dt=!w%Cga~U_#0|#ldGsjvlV6abk?x3^vGi%KmrB=Fc=7!fPnx87zns{9mZ@+-d0X@f5z366y(4odr0L%9q~*cVPPp8b@4z(YM#6o-9&Bd;%RZr<(>12YYcPy<~DBJj4$f`00&x)o}{FfQIj^4O_ixFeBR~$ubQ8p5)IojX0uui7s=_EZqDhJHIPe<@{CY%tG}kUE~>ZnB53ssXfsMy=MdxlP|DuF-Ugp2e%2;IXI*&$32&XCW=E>D9h$3a+Vt0(G0x`xu~2|$z<~paq=5qm3nVyH48VXzA}K%w16(9Tm>^h^Rj{T?bpphtDf(ygg&QzvKyqnnaTwQ9YUGVA>#|JWa97ctrDv@jyBoCGxYtR)slGb5N^g=`Te_%Qd;ND_X{{FeT+N&sinTRb@5LUT48=1cmocTy<}A^5^Ff@isPQ`!n<FFh>pn~2x+@T=l9X)o|4tB<sa@iwfHLpwSUFS<Mh;>^g^B~UM(HRhPy=F(G$7>@mrMEw;wUwIa^Y<PH#=_kND;B@e5~u3WHWsoVp_{voL&2bnz`uy>21~W`;1&^i`|TIv8B7+&i3CX&h^lRV$NCElCBUW2Ea^`2GV(xm`mBK8_6mDW*aCwdVT(V)pt{_{-*0`-+{p$)w71qoZh{9@oGh#^Q8UmQ!-_1(Yl<66FFNTl&vo7)n2E;*udAgdaL(u5spaY@jSkg7w?S*A&Y0cljU;p))t=F*ZI0B{k=V+N837Xk96+;FALQh^DFtMR@|cdYjq;^ic-Q@ZrfBf`I$3qE8BFbM7toBt^-5jV2Cb|Eqqz0xKeA;KC~oRtWu5P!GHld%Jq~k75_7Vqy5%CowMn>Wx6VD`>7##Go+M(<7%-~+}CN8-|nCb>0k1#?1>v`IFmGarD&gxikfAl6NRrKX;?fw8r&9Y@_xZ#q3e!8pMCz~FK&p_onDa`tCkadwyDgQKOzei+S1j1o9pHdyl~p8Tsy}QMKWT`%2?fP?ruuWtW<O9qhqu4TRLa_OjFWLruyq1?PjC9rOOtl(>m{>Q%v=A7pqaEIy1GsYD(f`+?$ilLxIX=b{?D&2ia>Xa$1Bg*SnSTi4-R?)S`@D8Nz`54uA84wdt{;dq>RHDL;0qYSpzO^(6I36_g@9d}z>P!trlIg5qA=y_AT?lr^W%{p+)}Th!CKuD*ngy)Ax!cKWT#o5JUST30Ka8qf8Lv&M+6s@K~$i%RtHkh(MSc$(zS9P2vH3ry#lYum+xiBY55=CY!yoT<C&OT}Fnvp!ebr*7_K*K{Ftn=Yrk9Cy>@U2ezDs}E^7ec9#KmHaYCax9tEXIvNcDd+2U-p%3=oM!opGaGA3aiEr->ok(2!wybIH*db$`gg3B8~+8A-ICv1wD71zwpmuF2mk<p4x>N-7#fs`1QLNb9*^TNj(6nY3Dt^^<ij{E92FrQB#k5p86XgV0So{D2mmAk7-&XB>eK4Vg*uy};I6=-xpSIz>;kZSf=>(|1t(lN7I>WiSatX4k$M#WLbZ`icP7S-HFa9ntO{(nz`jpSrupF1Ka?&Xn<P%_yjm)2mdq@L*~#Q4Z7_a|p673ot@`*g6oN=d6Bd$RmNQpoAf+@qyiuelKvu`4=mho;nEl)oUiU!BA%4rC&jPspbe=OWHnVt1i=_2_`HiYMVgw#e6IhAsJ`MuR6A6%qCNy)!3yq*!YXj-<YMwmR*FT&;d>(V&sOg46NJ{u}2j12Nd)$YohDVlMQ(_;QN7TKGbz6C)Msz|FqcI@s98XB9$Pa5S%@@U;rkTQ-Vs}NBY8`)IU_RMk7((VSQrF~4dA%S)Z-zuy>Dq$=r!A}vKI1~bT<(k(k{y0a?TFG31OK72ax~OhcYafY`y_o~--SLQA$Plk_Y}_I&KU<3A`Pf-^c<i-Cvl}9DoWE;Jt@su{`A{{YpF9%KojBzufBMq;6+j{44-j*n)S;OkPkKPf-0qq`Hc(xO0W^b6&mQA2(j1K#pwX7vbgdHknHz%6=#Z<Fa#zg&SIdtmdlrv`VslSRv@raoX|YehiQG!a+XZ&+f;eXnmItDC=e5Ac-D1CRV#uc5uF+hj&9*q$8lpF2y&l)3A51is)iuMmaWKIGVH@TS`L4*CDOASunYUY1m{TLz1`Yqg|2aJ!5!TQ0&`P6a1cSvzxGc2O2{Yxkj1roMQ^K|_YT#KU;qKh9KBd=C9F8pE;pv<jNsb5Hk}2{2%`mApib6Qs-`SsX701^4ljxTteNGs5U?g!I<<NsFEICcLgttWR)l_*;>BTzr#4OP(B@!;oQU?muZ=6p`<GO<SVlSL3t4mXsI_l^JES1KANS)n`7&_67kO{{!#aq+_Y#6Kq()wDrbCdCkq|&&n+Vty3L6BbNzVgNn*6DN6(GwDbzNhzE?}l1hooT^Bk5EF&{jOLtOYDbxMW@ZR!?)zzmX>a0V<Tqm@)i8PG7o0m-PNrY7sK`<kUH;AZ8Mo(RE~z-(JpM2GB598Llza4|a9_OJ*j1KtRb7%Yyfus6TRk1&d4Fpr%mj6IaC7w+$14lPgM~6S7EbV1}GY&FuW)*Tm!?@B*RA;oY=Z51rIw<=<7$NCXXxU9AZ*#J3>Rj4;%(xn+G>6phzNpWFTgw8_<A%iLBjrSMOc;|!Ega4Bg0GALHq-h4=*FQ5?VOF6;}UP0@2YFIS)Vd=L`$=qQC*L28xCBcV%f|Au@J|zSuD>jP&gEzi<NDMY6R?=9#HhBWfGk98MsaI^$UjmH7$%xh4c+j<f>t<fn_jXqiR(`z~5ANQpT7DVpgB=4H&%ag_@0GVsO=n*nqytEz4n7EwyP*qjN;vJMEwO^gB3WPKYN97I6BbRni6O|*W7L2&59ek;3kq#i{unXvwv)gjR)rLVSPeaTHF$EhEv<8Ol8(SKcJ_~;$;*=bfEMW-R}>X{4?SWR^gE+0bcjJ=6j*=`qAErV<K6t$ydA52zZWFlaX4o=cMVlH@o(H)O${C825IOsavp)i%TE?n4~h*nwKnA><u7+qRDl3)h!pE;9w%I7%D!540BNTKR^>B;qNb5RF#OYF6l#Pp@uGJe;uQjQEopKX&E$vgj?D=A#2)lD<Z37+`G!DIs*GlrdEy{n)-22Zu{oj7!?KqZy&RO=SG-KM&1|8+<vaun7WsL+IjnqbHh2_ueK*V06`9d;as>J_z>|rZR2tst16<Xkt(0KJaJ<VJH2)8B3uaF4Yd=Nx!db!_4K-s98b=i<wbmOC3H;GKYa^1K>CG@%B3aYBd)~-H+uSSBQJYkDlsa+b&#OJ?-7t^l1#^^9dN?m_&sZMoYT&22DU1-8@Y-$G02QYHmO-Uxa?Mt*nia&Pg&Xrv8X20ng1E#Eb~8U;VNiZ&bQN(7!A>xRywvuRj@Ffk{BqS0aWH5w?Rlh`)Ubb0rgcn+1wnT?f2h8I@S3(j44r*(L*JWmK)24j^keua&|6L?2ei8Q6qpznD*4n<5W8sqU|b_J>`t$|Yg1ckFXU2z>GFG>0Nx0H<^)t(M!GqOwxhO^^Kx9fo3GM?@yr}&_6l|4JMH43=ytGNDcQ15x`6E|Ns8+&4QJ^Q2Emluy!ykUvn5PM?A)GkcO2`SwlFKazmO#8F1Xxb>P%@9S@bP3|2e#05Iy8{p+{U4S|?Htp3(LT!T{9*KfuEv<_DcAYFVv)ie)_9qE_0ai7HI6Yu&L4E#{KcvNQN`<n(g0a?-XfTH2?KM9Mc$J|!N^ZTB79v_t(~>p~FW5XsVdHX#uJPOy*%Tac79@{F#KIw3Bpm)^EYxS6!bB_O-Dsie?Y;<Pqy9gZ4$D>%p2H4CLBPaIEp8G6w=SxTSk16}%b&3up!H<ACWU%@t<-JGW%(#wq)_N}-`o;7$0ORYOi<7C%PXKH>6MfScEdH|VoBb^<twx%^#$&D>^UfJc$!prF(M48=xe9$RiXvs4GD-kF18U#J)b<hZ`0R67W5_<UzA`<XnC`S=`lwSp6b|I)6hA6H%G){LuiPv#<K7R(39Y<@TP90gTS*o8hHOKN%%q7c<3ir(cMq0Uy#u#Vl1|rm24>cDh4tQ4|4uYDr9LiLKFtD6ZAtcRs0m!A<>)PdeZg4I&!|$=h!CPALgy9Ld7%LPWAw7*#fE2~K53a0$Sl<`LuuX4nbA9%Ozk2}*P+2W-Mw+@(nA{(_WKOQX{SR6Fr>ibyz|y>lD7xHPgz8AqvwL72ml}dKSjZtU{j?;q9D7lID}NCt{lyA1zpr7L9Rv$hpBBKqY+Q_@X#a|QL(tfK!H}f+NBFV9E3*p?wGyz!6(XN_&O;i@gi~b_N3@nniGywfHrVz?D(lTc0!V@yIM_bg(nZ%ch}Yn!Vze|t*q-10(S2Z;^GI2it%rWG+jb;@;f%#4s>(VKegLV^RSAaZE@=QNpLN|f&T(F=X=+7UIaHSs1>AFrAZ<mbr!Qi(pBPBC5cl05)90GIjENX8fpHhuG<jKI2$dn4hm=<1sY3_dmY7PEiG5bG9PAfGG-R^lnRT(!eJ0(BIZ1b))5i-YF<@=GP~YOr92n(OSmSg&SBOAmGg!xO0kI(!myOC@A;OLdzSqn@>&LZHF(6dttl9H7Wu<W0Bj5LM4DJp@C9~uBtL+^sjJ-Sn-QjVMet*f^eNwHi)aKf;MXB6izv*s9JwhTFSki8A!7f#p3E^2WkJ>*WOp_7i%dc8A4{Hza2C=e8AG5-FOeGx9$8)h5L~;`p4OFZ^ty5H@#BN?`C3&5jSdsfiISmT2I3LyWHk$6rnr>?TYr1-^$vKBdqrTf2Wrwy0lEOFu`LVh3P_n}EyXUP3knoZptyL6vvw2}e!^3@LMq15b2emQ2WjZ9AGI)2!x9%b8ESlr9p>+^Gz{(WSz*ZIvZ1vsJfs=h|VdF-fkS_&(2%_09K%CLdCvaHaxKO%2Nc{7$0M5%fMkzEr`j(@Z{-U?s#gTvkk3BxQ+37;n!0ekP<U-7Y3lZayGe2?q6R{-&{GZM^rz?^90Cp}HFjdKWQWWt$$}Y~PML~(%w$rUd@kV5Yngp827LSce<x|;Ndj7S*7#!k<BwX8$BG@vd1bcUwZ9zhK%|mmNpYcHqQh_(_2u6fsRb1iD@&B6Exx*9Vs(@j9j}Z>gp07gs#O$(aY%>sm8cyRBQ9?fzOKhq^Uvsku0p?qN<W%R!u!frz5dW=p-e%$Ki4`c@8`6m89$eS**QsX`&xTa6s|~ActI4`fQbAV}?R-%Y+!x-6CH$KHnQ^`gZC;RY&IkHyY$~t-@eVg#*(Dsv)mEtwSxd`2N;i;d*(jp^v1G7`-4B3t-gOL-J{iEH%%~L#K-x11TM7yohDf0P9Mbb-o2;eW?9%o@!cF<N>uXEH4brCec;Qq>#KV!Cc|;^I%L%t%Ae-N-R<C0v1yq_kL8^h-HfVd)Z=>AK*<iQEx0!S%6kU^0=fe0O568#7a=hxiza+Wu2n;5U<sYvj2%i=A3N6B<j{uC7I7>|}53aB2rsbc;;a2K0(YC{CBv9&lj%iwU$@rG=g?{dyl<g)EyD86W+5}pYmE$BKoa{r7Z}l-l9XS(9+Oz=QA!%pKjckCR7v$j}<!he7T?u2D$e88Rz7l=VfT4*~l?=s7B-O;2gvqs-T3GGD3yne6&s4LREnsfDLS8Z7SWCOqWrii5M~&9v(*oksC3Y6h-lIxEV>oD!L2;W{<xKqa_c7<RHLG!JHYVwwi66klq%qFIL$sT2UsH=^%DHo4oul+3S=!y$j#K@~mV5kWXPsWm{i3-+>WJ|iNx|LC)qIL4uw$4!zC;1pJkxJ|dl>HcrKH}HFx|uOKOh5hHB7~R?hYEZhZ9-92t{m4t}Abw0r~ShdHNw8Ed}IN9b}))(LvB%h!$k=P&mb7;4fgVY7<7&prYV>Z#q{Dp!fdx0ri=ncNY5O$Le&Nv}#DQRao11y1C)pqs&{QIov_1sgO=Kq@k~yn=Cn__q6p>7|NrAjlNJf*w>25dgQ%uv#Gzq36UD?)H}^(NfEn-Et8>2lP$HN4;dSK&~-a#@&>@E(*6M^MUuravgB$!!*~N;g(f$9M&3*BIoo~X652gy243dbe$CR+N45&&l;WTYuzAjt!;w(Wb?TlN(d&}0)PtVE97lJHU@zr-<zqMC3|FiqGLbik=_EQodm6ntCUlK6f&Hf=#obTrM*aMzUojIzIGR~?QkgjW5ENjAc*xDspzq%tVuR-qx!<k586C!WhmyhG^L}8O<1$k3ysHyq8q6H15%iG#h4W~0rV|1c<$w1P@r7K1T-`8NPt}&j=BGD%SSy(#9HNx8HCD#ceZA=@UL$qaMfFw6T85hYO?18bKx_2l8H1sgyrslpDhy>G4fYyoxxGt^kmNvJA!e0W)QL{ziDLHfA!9)uq$#bCc~6eDh?o8ij61TmT=A|66Chiv+jLUtON(~NHJ@9vL2yhDh}};<aeU!Y5W9q-{7BBg4Q;?giOEJcyd>axuPZYTF;KMoRM2(F-aZBb_5_`gu*e5Fq+yF%veYN`v$^^36}VYl57TCDkU9d7PJJYSP?=ux#)-6}OZv0g8^RC+v!hsn?t|34y#aoSLEpdN0{98C559hR!L953Q8bdC#2kd<w^bw4-{=%9aMB%GjDWGo_2!y(c|G%5S`s>uW6GUu!{@lyJmXREUo=_o-hK)3V2W9xnje=NG>2~yexOo0lES3;{+T|sVIfcd6DIg(zW39$>I>3|z5{lmqF@iOIIzG;7HE9Mx?!shx?CDHrOVuiLeMmEk;3qWD`ucrCT0d$ol!DH#LjS8Y_Oa2=$2EmU9=X44ms5tjx7!lj|}wI*L1}BrI*kS6o6)jn(?`?8)=N{4Q%v4?2pGtpz#N5;+K_zf34hOoP0zc4BQXJzJf<v@Mr-EEA|ejmF!jcvZi9u9`EII*{4g~M)|ovjnYr(xTA6D1M`f6*Vpxh1M#YfYnxoQh~Z(KW`QdYL|9L@T1Ul?2L$~bxmsqArAp+0VXn^EPDCVUrGMP8Y$OVX`7^Cq_($6?0)}Gadc;#)a7z>7j4%yLsW3*EV8Js43xe!brV{z+kxTjmD<e6+oGOII7=yf>8l{-?jqq5kx?_`QvUYt^2#2IXlD}J|?!lCD(xvQh=H8NsqcC0`n}kz4B5l;rknP5rNHt1QaZz>i%lbef7_B42oGz_`mo2r#1p@oAHaTTM^>*x@q2-5^(cZN91eNC|i6YpLY=0=*NV7h}=~WPaf69GpHSkcN_miQ6_PGHVy9AMaWqGKSxpB2w0&1G`e*vCv2<|@J25#{FjXue#EigL+9-rN^;IhVaEugv2bWG9}u!scUyV6+XNI2F@#5Z6mLxH;pprLiRm&Fr7&6E>MXUp28H%4UL8VEb3FbL@e09^T<y6eDPa*lxS6jcjJ$d$nZpb{?7`69h!weR|LAXcQsj&P^-*;od|lGj}Y6o<Dh_RkN)nj0~Y*1C<ZK3rum!sBqd?tiUPl<%u=cn(}+1vDn(X$R}c=)R~L^x||wN6J>BkGycwd36eH2zPEl12qY)*nGXmjy@a}=O01GGZ_>(UoOgoEcy`QdB(W2T8bBb3!jrJu1p993I8)q$&`q2?sqZ7Qm}$!JE#IWMMkaRBX%x5j^sVKjfJGg3g|-cat|6Nnt#K02mJ;{-TSQqnN*(_N?8XW?RY}Jc@WRMk}3d}AQAXMq_{qFW#TEpg#d0eAveob)tH|y7wDAJVbqpknol<*@n@s7*%|{k!RER&MI_pDs5nC!?H<?GgaM-AJGBSWK!Ov89&M!yp^WI;^!z`no@M|4CaXz|YzSwbRwhw-(@6^Fss~lrd|oG?c++@&cJ(HD%HK3eTLH`Acv9nE`sVktoxs5RjkRCTldv@7d9B$ULEOn3>C2-H3lRzvU46IiMzrjR<jO=*vOhgnPpE3@4csIv3Hf#<%iGu$*WDF<l*f_lP<4*cXuoA@W0T<eN@k(lPBNote0i;v2R%<u0GriO1`sDql2vI>IFu-K_UDY*6;vPMl5+{8wwj~hF_H~pUa_it8ccloO>?$-BHh~u56_9@ai5jgp_ixq)LwCuEhgHF7kQgV3#RKvG}(e)li#0aoEf4o@E6+c@0HB5``=TNa6v%pa+P$kM`5m)1Pb&a=8Ozpdd+%93gy?~fHIZrg`ua|<BpYMU9kK=^3qbNp<^T~r!Ws`Qo0&XHaLoE>bY()`jb`bcpx?dE`;tkcXB-a*nI-T;kBDx$#Vr_%qm*~)S+}!GFrS03%V<|9NeZ1SztzUvvgh_X|Thl19j<Excc!VEtSEv)md=RRHGlLCb5=%L|%8h)DGe?@~k&?@G|SO=p#Xd<$#llvr=Nxx0tV}X2`p|5>y=d8GC?Jpd_L~GM?3MR8@&7csg=J3A#z!uk~*RA-@mDL)n&?`3JPpu0iMGF~ULd(=Fr=-A=_sR)EhE){_&|46r4zdZvGd#_}e*Tm=<e+bL@-Cx(C#kUo0tsjD67mv_*~+L}Mu!scS(t0m#sCGJ8m8j}NMQ~^kW78q59>(_1O0IguH=SBs-M;NW1|D#Qe58e;gYUZ+#P|o1K7qjwsUl+BtO!Mj%WcPNWHuz*2m{Iy(2mL2TE|7ywY=onRt}0)Ni3F68%kuvG&uXp_-#(%9Oeox}57j@J$t7o_wYvep*_PGNxflpZ3^IUar$DAWtP-UHHuVOTY+c1PsOwVO?!WgBo8Q2b8#2sn7V+3k{u9D`sJb)FoWjEmPdp@nRmHA1aG)>v#rN>(yesC_wtc<;0h3Q!VY#DDljtcnu6|k3w6cfZegF3#WwwbhxKr0?&>Sa`u*64YgBqjj+52T^su2v*f#?z4&V9)PfNNp*z#n`ofQHMj#@{Ht{fM+FYC~Mg&rAR!n`QGaT~Q*DKukmfYwgvi=zAOQ34+LwR*J-SeLEy@DB7p*exV@sjLJ#^73i!?s>#lJ6_rB}8w{#0`3>9va2I$$RSSzI@&&B4l}OHC*zaG&3@uS*aH3A@g~1^2j+<v@x@cyq1$J3k!Xz#l$pcF=ru2X`!NPx^LON}veYto-zzME+!kzc(;t*JQj+{7#KT&;zbFJ6#bqzlN!Q}J30I6u{#>9H$r`(V<OIXwVa)K&o9XX~#fK!T?ZDQU?m4k$PL(Gq5)QIEOjVQ+C6A7B?PZhp3+LldW?;uQEu7m*q!vzTDli4KsOd2{ct-1jsO$?Y%cCHuIQqyOcDRbXd2jc<fUgT4f;ca_qKBhs4)|4|Bq!DPau}ex5zJ7sRbwJr0*_IS$qYdK8iUp2#wTVasR3B!v-(+5Kkx=+Ay5B7Rj}(^B!f^cf70g%|?Fp*pGUSf`<$F-*zKpiVg|f#22z6b0lPN#z<;F;1AfLY{Nv@V9@AimnStp*VjKp$O-(xf%f5bHF8`uVAsI6<v2Bq?lmZTc7+qAfbka@8yA9JU2$9$R<->f{Y>3KPXJ~S2ABb&rlo@oX0_W`ODM6uQT73uK>*c@3>*79}a!%ubduWkq!W*z`=cy#A=Di-piaCV{eTvJ^P^)CZytKfO7uC{Lx2s5lWl?z`NfE1dhf57czK0V+i!w5t&?*Fwz3?DQ88!N>UK;^;OrX!FPvZkGl!=;w|eDY;xL4kY1u>fequ8E_JRob^uuJN=pz40*5k%K-6H>KBSB!Y0FVS9|yzQdSY$!50B!kb^B2P4m{k<K8K$q{XZGOD&*Rf|hI(n(q$KIBGWv<J-X^%oiyz#I@9`(SRpcHmzsX~faFJ4XAnWW^7%nm6jXiGS%UL{ekYOO4_HN>Qbap`QTlyZ{-s2ig{X<h`#>>4X`o+|PW}F2f9qlCz_^O9UU(0&)TC6TAhCM`4NX&F$?}V2)iH#9!wo8-`HnR1RJRF>+{LnPC)*_MOxyKn~;{?6G599!8D#lSLhCS~7Dy<%>3cFsfuC$4E<%kcvXx&JxiJ<rxv@ZC10W10NFabd&h?4`AA0l~^RUr*^!K1&bPy2_QZry)=ieJ*0*-$s+Q}Q<>{6vwuQGg8OLY8i6SpPA=gxU(PaXs@6&G!ltAWxvx?Fml50e!S6!Wz)ni<rBe5ZNv8<>TE2|_T3L1C9T!uRo-Yz($|MTHs0r-e-d=ZEPG&9vb{Ym5hJF|1S4wD4IM9V_LusZ=5P#RD*+glS_nthm&-KO|NUR}30LsuhOsYa8G7_@)gd{^~F1|JPPZi{BOB14j2;Gx=X@5oA{)al0niqW`YHNl%0HX^Y#?<>&dsd0c%@A@_!Y9ifm0jEMe<Li#kBaP*?bT<<I8vtf4!@O|_wbT!Bi$!sop2x~btr33G#eE~5lpT-&Hhkl&xSjI_xm#xprrELD@?@Z)+}ZK={W6|(2_NgpPk(kEd<%n!g18(=8>3E23f>Kpql+B7P(Nq3O?qLuye`wCJ#QMUo!nmZ2hFI1Xv3AJ|_bf7GBJ<x_rgFy{i6#vlP%S{QjP3jRI!Q7M`_8^8(c7^-DEU7wney2q>}`l(*EP4K5v`#J{~dGUq}~fyB=rkLL#k(8+awASA4r4~!47DxW3C(?b+(o;dwu(D_^pu-wIL)-d#_%WKVDi^}@Dq*Zvet%4M$XZOXBBa6;Y5_B{qeTLuUU7QY#$E6vr2z>{p9pX80NZdC_pu}iDTqJ(<i}}<RDpDIlBpvR0GT2OHg;l9-BC9NP=Bc*$!^EPuLwyv6jOWIBXp-v|7=&I{MGxq+QK7?h63X<-1(|SNt|-uw1(*`G-53t}&jeGoIKqDFPo!&>K3RG-|GEulMFXklB$p0&QK|CbVkVVWnej5kII*PToLuY;i2!f0`gD0$VpNz+d;=hCQpvJuLpE!jZbM8oagFEb)8hqMIxsngD`0DNI)kV4>BCPGs?7Xnp+`_U8Zl{o?An&XCyn$!fr&{%YU3O!3}fw)5Z8Oqcb@hPriS&7!6j9nav01#Qe&$mDS+r(Gk-4FTKQXQdT(F{vO|CXxQ*#F_s9T%xf+{HPLnI~E^n198*|@bLPZ3WHTikG7<d+ns9KFtF9_YZ1_W}*UOob~PhxKoPFAb*dahxQx^swA32sKXm@8-{RAUQxPs}s@5s3`La_s$`CRZl_H)3<MSi`s{Zxuf|Lo<;449dx{)Jhj7M+_8}t2~~X8iDj*_XP-(;0D-7XVr53JzFY|NULnhUu^$S+m^_&lSWLlclCHaX=>i7)!LtrRie4$zUHGc;%V!B{D0?OK2X>LJ3Jv&+1s_b+WMUF#(37e0|Kx_E>R)?XjM=uihb<K7Aq-tk~zt0$>-|In~cR^eBuhYg+l>hZ*{R%jPqGeLQ2S?t#jSxl?`|)L0R6Mb&rPy|3z*G{#QHySSN=Yh@z53l=P#=K$t9Y#{Oc%KkezJmcyL@wOFPnSbrKsr5zkcB8E{@_s)$YcMGX0T#-~z>+Pg{j~rt%N#@I+e-)s0=f;mQX*sbX?f?H$VjiE%a>Dn0(iKv}_vHOSi?j5JxJb~c_ELxztUVVTd@4#Cw^cR%G>++)z!<#01SAkPPZlm37r~940<yRV+lD}J{CR}>Y#}vfq++|Axy{{Zo3XZx`X2+$uzt)m8R-HGyH?LBS^Ps`rK#=>TFo?)23vxgt`bllMrpdsjq#4W8e+m+Nr8o_tV{L?CQ?LLg~?Q_28dyIdu&QfFUN2906R)F`j8xOmcMM!sGu5P7fuLGp^T&$&w)_=9jGG0z!wh;dy56&Zu9d#z&|NKDaC*#`J@U!y)fum-tWh;a3)(zj_b!wvZt!=Gb&+;1u^qK261`(;%e4^j)P-sZ&^bIs{xx;6okl70So;@c{cJRniX@HP`g4<je$fMv+fuMbC@aZfUy0bub3kN_e}V)VO3ugXKeQ<iin&CX!vkboIqoxqj^k}CKo0P0oLr`nn?xnn5}OoO1U)MmiK5=EeC)*mxZ8T0>9A;%sgGI-g`Mj2%?Qjh5VrFP_|yXZKLBt461iJXV(oi%=}-ECb5xNn~^p^S}@^j=T|niW7K7cl1tSVOk-q>u<{Nb9ck)>4-sQ!T`TQ~)#JsyRmo@GSLl)`;KsN`d)iDj8I+FeACc61jFT?N-RUA6PlYzo@%xmvZW3E6<2rN7v9U@#Pc7tm5UdLV9d+};pV4(j+Q%@&iQVJ+GY%hdsnGO?6QHTk2Uu{Qj%{)NTr(@lpBW6)=uFz!@tac7`-J4!A0StG#q^y-Iyrj8-j2I^&zz9u-D+7=7{|oexyKE<)6uc+Zuj$rM(8*RveJDl=M+|`l*o%kCgy$L0>4&UPq`!D^!!E_0S|o5O8#<a20RrQhsZ`2-krylfT^BjxF@Zn-eujRN+O8BARn(5h(O^am>FM_DVK_xqyxf-77y&ooM4wh94HlaaF|44*)iTp^F>&C6TDrq{Qmo_l$2!Ya_N?4jU3^fTO?97Li|aXowI9^AEYQq42pZ^<a`esyk1iKaBxiBYC%I8T4T~Gn!v6OLwMPjMhp*h$qobb1VhsHd1d{g6oOP|l~m>3P4+xYIRhWk3W})^P!%(IRg28(iZ=@pq2eQ!Gp35*ErE$h!6awBxN5eFeHMcD#hl-N&@_Ct+(to0BMxqwS!j?hXuFsNSXPA!+pF`YCrsORRs3wQ_(UM#7qRzCq2Plpb)&eM@?LTRD*F`@;@JMq7n7Y#xqguZV7n#}Aa}@nFe5%jiYlj^f?e_LdMqqBPH+;5;)KI&<bZ0YwqP~a>0hm5NgA9Ub+DK@FrfEpoN7)0Qd_vjX}Z{cxqMg1fP{>iS}dccrI|Yxoe?@pgO|E(V>z9ldcjG7MWH~bq-h+`c;nI)^(I9|wyU}g8UZe)dKG3n=DU;3SmGWTk}dZwRJ%9e2e60R-^CnzGG9v@X!b8Y_Z2!0U<g{H`9(X2WTV5k@MQI~AUA`I$@UFJ<Xk5OQ#&kUEYX>WQ}K=!_lvKQ#ItKS3cfp@F%TwYZcIm(Q#I&!by<K7c~xwH-wp&eJ{i`ybb@6NvyA`_pe+^ab~{jt=@!LsZUXWe#yYC^HNEJLjp~i;61It_FH<tB4N>;aG??BKKgvz9p9LEHKY6!1(ROJ~(=vGl7jczG;K?pL#5)L?Lk22}An9^lX*JY9PF<3Ai1J0Tt-J-5@hMzcLbn~`h}?1u<k3fDR1*$At{%$6h~~FoHt)AJD-Gq|*zVrTCxgkuL@4+9;K~f7UG-7tMyfYnLv^C2L@+Dnzv9}K1?1dvLe4T3Rbw1qV?uaKP@y;;Fc1KkBI!Z_wg-!iI}O4POyio@eFsP(b1l2(+y^pb@Cb+zey&?R4~K*vtpXyJvkmkmGH5n+B{?&7lNTH-ziiO|k#sBIzL!`uz~&ICdZ=HrXimg3>malaDRe<pbF+JuD-W;q1M~P`gs&K0oyRG5(=ve!%O^$>P&i%fxIrkqyY=Q`^Adw7v*vkK258v$vU;U^y@v?MSUdwnXDKe7ZjAp+n1JjGD+u$fn4B-=ZJ$SyUTu)7(@0zc`52W%bOQpb*m5m3*Vwm;R{kxUdJZHB6joV^Fn&Twd^RBt&}FI)@i3)bH74=K65}c)!N?zdp<PN8?t(;e=LKMTO66Zkm%KR)NMW|@;6|$ymGjsHkY_l{=5L_PY-PZ#%W#i)3gQCIJ$AZnEbW~ZJP!N5EF4){^vXZEFB6$7^B+8mr7K&2GYFrs(m<Bwr#oW@XuRPqDtU8;M^B8+AoRTIDD33Y1tx@{o4y*=6$@8I*HLBeHMen)Beo1x&w9(F@{%0qB(V5>@$2kJ`X=EN7N+dHXP*Z@09_4heJdSs1R;*9c)?GKh}!I~0A@FO5TDI@w0U&i1K@+ZZvZeOm;T{r`L=GbDdGY)o^I6{-4s53B-fp|Y1U?ZRS-#D<F561vCKpa=n93*lF@-r0GwLJGD2qxVbS)6peUtHDgZ1|6x=X)l8kP1hxgIKz%Vr4DG%T^;v*Tpv=5}lUXCbDes9b%FX)Px<Qk{hCZSoyp{f_nr9$n$xQ%LH4wB7^9}*w;#nXzzTKcG}71_UZ1ve*c&T9pUI&=SKw!ckT0?b0<uVH9v8tM$T%~kAnIP_yWm_QeZNj)6V%#2lkMmVUkp`mDMZ->zbPt^lfen?}wX+}{X$t7$!kqJ8J$tiiV848OX*)$;-<=Id)#4YVqpZ=8Yk2dW20lwR8;1e{{D#g<LP+6qkCisDf@<yIF)aFxVaB))6b+Vvo1cM|}A{NQF2ReLHXD)mhJ!O<;btE{TXpl02EGL|bnppxSRPuGakeA$u0LI%*sg5qqgK`ad!W$c)UTAF~zQ`CgLB|s2edRmo)#M)fnXo<Z$>UKO@PwfNZ%%p!Hc=Kf*f<0U^I;nR1=C}3J3N}fMm>HQY4Hj9*%C2lK_Yl)DjXt0JR5kDH*EsRlbDK=O2siZ%{gh-`~9N-79U|!PG8RvcGl<!+=lD@UcXzx?_mrRY!twh?1pWknTC~3h4_bov(nkMAn59BJhrjH+x?Ail(Ounq%3;q+;-#b5mhr6gD>l&n`-;#0<<Jcqm}HunIt)d<7jx1G_9zj6~VXIedD^U0pJx)wKj0L4el6wV*?^p)Yoqk^_kPj1jqrFL-hIo3%v4Pl&9fRo)JTIG><Kl6>H%qrZ>aSk+Asvu^BdH7f7sMFl??qL-+SuK%{>gagH}01JI}MV}fz5SPIRh#uM0zZyOOXyo!{u%A>RT-IZJ-C~~UmWQN_b33YW-X&Dz9-3c6`iAQ4^B&cH5O)|u8Mp<46C3^RG6o<*1f3=O+k)?4eB?n^;&Z5BbQ<%B<y&eSMqWbQ(8}-3c<!*re;e;1&@~1=@Ztdl0PIz4#F)2hJF7?r*h~o*YB-A0p=~%tyB>EMM9|~ktK**Fh+?}LMcuQPu2!C7@)?4EETz>+iKqP9I25^YdMcLtm8DCvBTi}8c(7m{wK`+8&5O{&P2U={_7w<KYE&~5yo4wmg)1o{o3y7{q&m8_&g-%|}Es?sqqWGkK<r{w)w5^;TU$cD)rU;2Gmv(K*xUiNv7cq>2qcy4PH6q0TJj3Nj^-4tBn8nGrO2?JDRq=Di)n?WIeheZ$R?}i9P%_{EBqOWwaub(q=LN)|yk+%!J*;()K4G|30oz|I;CWT}L_{UzwBi|;L;7IAiv;Pbp!L*OO8CDWOCK4_aOeY&kbi*Z`U41rS;o*@z8^pW6%=-vnqs&p0}6S8Dd2RkC7d@S&C~D!FyF#vLRHYMx8hCrr;;}RzI-o~Cwv7cNI%2K1I}P2Fz<5I@3t_PkW<6$dQT_c^F+sOi3e6SE;$_eQJn)ooL{X)r!yjGovI(jI}rfl;0rf4<Ls?^`v+(ysUxsfK5+i#>r79Hddos4i7H4`498*%NQU_YFi9HtOyhdP{>pNN@Z3{DV{-4ADzVNfvjCq28R;rza5|SkUI!a|mCdk3+pt+RvT#CNK0L=*2^)UgFehK%q?S_%>!@2DS(%b(`{>8G4M+Ul*HX}6yI3~?2SNksg*N+O{j39Hm?6j{=pOq!32QyprsQ<20rHFrXfg^aq{m~1<ziQjZ;7)Vh_lxIG_}YfnSeH1%(~&J8(+ySkCY&J^JvO#pa)-9n$ypny6b0a{ZqAKwv^o1umEbR7g2qA9A$(!l<&rR1O5@1kdGPW(|fU{8B`ChKHG)LvJrfjguqV;s7<5o?F~2EAecOPPQFPdf1VVMF6rA`0K;uX2dE~GfVOFVb4FUK67>C4r$;#pL2^i=vC;WA>xSlyn%HV-*5V#veT}xp-X^}ph?}7Co{1Poh%(ND98pvJym6qk)L^hE7vapbVOaR9$0w9`PTtZqN);^qQAk#aE?Q?bU;N1xebyd;SZ4|0Wn_h;0=SS0K`&4MA2IaES^M5aYJ+wk^l9QTw!5Ovmk~Ow?kK_7h#1(;MV{PJpQ9rWPOYlXaQ)hBOaA_AGrmA-ClJd0BLh;s@nRQX`H-x^{<Ubc1iCyG@*>)kdyW|oY)KU}5<Vf8b5rw^6D`>VV^~y_O7O>+3+sX5a#drncEbTwoGqg$5WDDvDR9PMcA)dw%k#Q9J_fgt3SSFf4SMmf$r7(#e^ZsN43PId9{4j<M)yK``oh-`mX4*!ZAz4TrGa{fY723SB!_IYt7!<{yYD7aEZ8&FUV4UIa@&OLJp-qB5q?u)HZIiSG}|FENtz1U*iZf=iQ&?-EgwHLc)<Z{Ny`s-4+*+zng9``_dftL%KM(4$eZVhT(AfaugB&(6M^R(I4DSnvk6D3x0=e&!6iCr9>fm7l`oFSW}_T*EH@NUBx_DTP@N@Q{WNA60JYT&N7Ut$k#8Vll(vHo8UFplc&%=0Rbo2e$4H#lB3p4sqe;ZoyUnL3$)*L>d1R-A!3Zv`-I$VdUhQyH;qTXp4M+Fv4T9~k9#D4=MFPr4$}as-z-@@p@%tDy-?R5eN@TTr>*RFVxXi$XEqo(QkJ1Vu5<je&toWJM9j5GR=Ux+6E1X$xxD-JtK&X9Fn8W<CAAQr9z&0WG2P}72OdB?Lh%&@2b(wq2)fproPI~76=H`MPd9RDn$X*RtYa>uE!wK*-E$>?ssTUo7^OZC7*l-6%r_?WGDeXh|k~MnqlQpuUNjCRz0|oSifhDosrERdNc048a10yZ#7cFHdEtiKQzFl$`qyoz}!#U}58{Z4*#=NKWo>V+!3am|`PI`PqxI+5E@CxMBA<hthP0+7YDvP0!9c&B!BC-mHE_y-(cQaReSEAiez|0H;-C#8qLuNB8B8=pa+Na<xL|cg?ayXrSA~OD=0>;CK!|;kyUeJ8lDCo=Zr?q+jQlLpgvebT-a1Cil^6x;=akbkHp?kduh1EuCWbXrdo<(Tz)nWFa`3Y8Z!V(HY^BwS|^`g$3)t(6jpx(wg-6$b{+ADOoSZJpcrfQp=>a<GNpz<_Rp+&7HLQ9LsWB`gJl<YhySU&2r>4%6=xem!7NDwS)CE?en?-t@>^$V3t9j?=zycew?pXJ0z{fkW2iR4w5!uh(mC!noacP-$aZ4`Y{r1Xl(3mH*$>{g`z_LM@r_<)`#;I)Tl`Pa^}@W@S+;pYjQ)G241aeWJQ&R|`|m1K(bd><`;?OcY4t)if2GfP21&X@?^61S3`i(6;}&S?E|Ki#x|d&v^MmNc9n(6;ju9FP8YYfY?R*?-96g^So!fD}b=eiqbA5R1!>7k>skA=B0eBrKB2EnPm|`WGS5?QR$H+pH2~M0)#DMq=G34pUls_$DDu^>>M41tx;oeKXjbm`YgUvE_?qmdF}UzC>VvKiK)QYZ#D05g3lY2x|xA43}s>2haHX9OIKf0N?@I#Kr%<W}?iLqkCS98r9OAAGQEv>mA|HS1vWlqzNBq+OJ1+*aS^d`ULLt3tF$qWBo_bAM&tO!hu1?kvouGTxyb*OqY<s4!tF5Jz!0mVS5=FBq|SD<N{_Z$Ah6uNSOS9OUxY`muWP6$-vRQe}fN^$Ct~$!68i4oDPB?v9W|Tc^)|Fa{Q7v1SbwrkGyqSePGd^U=mi2Pbw1s6(|eV&lARj%|e&fWS(uwyhQIvM!7)(ys7^oIC1ucGrezUN5Dq-X4#b`pH3*;t00tUcp?ZeyH=$qYFrw}!JEqv7aM78kJhqvLr|c94Rrc^Xvhq-AyR|<CwgN2ve8yT0-|i}Jw(L1!96w+>8|6}67@(x_SQWNc5eXGosld&mW)EHwH3QFRcZJ^V|1cGj{Y$fatBKTS`Uji=lfwrEMF?ci8A4U7~G6aaUGU1h(UObCvjc+i6tUItRWwJ0w@`O+*$yonPq6O@J8<GOj%L3CRZkku>92`Y`8?a^6Bn5-ZmAQKm@1Nql)mUrUh;YJeT?(hx}8NdjoroqPp`hr+U9BmFh@lRB=&d^F}|`l1P=NdGW>G+14qFKX!sre9X^>Kw>tRnxUR7O*c|>3Qx+|0>ZvcB&X^)wa#?xdPaz_M8_>`OcH|?gs@{rB#?Q5Hhr-OS={Osla1>tay5EqZdK13U>ghxk#>=IywVC;aI9q(m{w^~AW%rwXPT1mF#W3s2%hLfOx7~D|2-(#36a4MXq`~UjwSmjmXx=})jpiOk>cRn#rW-Hk=*V>cvj2^o9aQ2UeHX!ed@ZN*d#JS+Fa>s6okbAV9tZoKb32EksV>bBE%p!T3vL48|hBe)*uW!U6AL#W}tcw#S?_|7R>QLapwXUCa!{*&b_t!^#IbpX!}KNOzB6abKT%@cCJ71+;E@>e=O&xcb2{;Je=L5ZL~oYio}#B2Im-W>>D8(q#__<DbdlyfS8|&;X|JofTZ)BCx%gf_z(a<l7$&~%NeHn=O)36?WW?)xmUCVCnz(5ST9Dn>7|S<&PW{2&TLvpF;EddeFsubR`+hkF|?Zw<8^135MCU6b57CAxg)<gUxn1CST2?rENMwHg0Mf*U}>PW&z`W#7%zzJIT!>A9ePUnbU&Z<7f&Jhs>88&?}gtS_zN>fI0yg{t~&q@jR<C57D&Mt60sO0)NgjSxGehY+e?B$Ri#AGHe@a1x-`6?+xnYN%`kDSt3vQdPu6%|)7i0RT}xZx7@gOtf5PM%=NfA}#)?6*GML(Fj8jq3nm6Eu>4J?@9kw$A*+{h~&Pm=yTCnu9{ys<WQ4yIW1GcW-{wrH;U;tHYmea8~)NuvvQszCdqDEb{!D_d^Z^=a%&W8IUZVTN8u@lkcFnFr{Ew0*=Wqc*5&VQw+WABD;z{uw~xK3*J68E{z6~29_y;W#XG(>oN^E?scnm(J#m)=@_TW~XuOBvVxW>^UzV=*lOh^g+PSdZ>A=lZGc$ZEqHlHAn`g@gSS=-iA>_{yh9LB|9Zg%%8pi+Na_-aBj{%3})=h%NfG^*(9aoqUjjEDgrhAd+$c5_UX%nn$iGv>Ac8;}oME+}q|zD0zP2S;$LFX065G)F;{|CGwb=Nf8E?-&Q@uvE`zd^fqE(3GEzI>X*>KRl(}YQ`>Ez?;XwLAQ&19IPKuLc;R@XtIIHIF_I^}BjwBkgS1Ort=G-C%80N(Nuo2Pp+@by<;rnjGbDHOFo(eI&?h7=2}LGc<l|mz_9heH6`ji~VA0P)88bqQN<g#+Ugekw#PA@6plk_C{0386&jMJ1pVwElFyhEvyNuieOfcqlK!nJT6(u+LDyyvYrjT-`gupvY>p69|wSGbH+&({*Z$IVjpp(mQDpQ&`iV=ryN1hte=R;=$B2<ON4mJ><g^nGtn>XzIRQz1Yuz5Rejcuj0x!aGhT(Xn9P}9i>eTpk-YB3v{5J&-oZ5DDJVqXS}mfBka0p}?EBIal)Db>S<YId`)RJ0oVB?wQm6Hvv)o?z$2gN8+=0Us>`pA=?NGRb^WFTDNk(xfF5Afjx>d1b;e3WGump31B1qg<6{0y#bKU{f=hX`yWIORKKPuCI32z2m|yjs3|lqUVUtk&P@hVjOBS>Hg`Z7U?<SA$!tOO^Vi1JE-cXNQC9`B%o0P+fZm&5e&sr-%bmo=Y)eMvwsIn(eauNnnr{=9cF`d+%_1aG6@;@Ax*PHnsoj`0q{g^2>&j(5Bw;l1OTtGdy!g-G=MRfidkL+H0}r=?0g6RmB=kg9o9GjaUnyYB;@^c?sxz_y;s)&)<>-iUlfGu+}#oqRO?#`u^(&cHgWo`v0O_DxRTUoQc;G0?`_H|BoI1?A4@Ao$;9BJu)ppfziEN$%jAn+5AaoDQG35|>ro83l8Q*XKAX=p$s^gvKifq_<vm41w&`<r;u=B0b4DOrOz%w12*>`StZy}L-RzqVfs~qCW{q)+rrrJ9&eB}8Lb4*5Wqu>*n>Np!k?7Ou>y#3<pw%froU$ykiArMMwZq6(siM0XUSSslIG->8K!cGVPSF<TIhEw`!#|f&2cz?1xl(9OM;=$WMWPJEs}4~D(C*PO`&2O^N^RLK%Rl!!kEd}M8F;t#)_+WdpF>kxV?fZ&-{?w*N^5bU;$ea5CSM3BI>kwPqr0DmDoPOa(o_@#rKy3Ue<BJ{O-PzyEC%Q7x`r125#-oLT0{`lZpi*<yTL}qOV6sz$Yv{<{g03ht^vNXN6b7q)cke4dO?1IIb2X^04_RZaz1v*=4G744}l2mzX2^(49UQ#;?f4>lmtf`o`X3sXg-)}Wa^EAteU|z%g4m}shdXRu`idZCi$g7Hz2K)h<S#IZdtCz5-3Ca#X<Qq-ZxNA_f)>P%=qh@ULC`mJ981tX1h?!ibsw9|JUQ0zId350pHg{1qmfwEb!zu1AXTrAn|Y|joG&W06yml!8t%W!3p2@4@>SPuS*GRI9CdJG^G!;<9qwHPpg`>*9>g<bFS$2*;o!r&g%Za+4x})Tb&e`v&$~*naJ4u3bQ5vb~4arrkZLx{YLA_@JY_5(`1+ww?mL18OU_lF~oc{MMu%!d+S*PoplQ>b1d&X&hT7<zt=Mvi>S-@aU~{O&7ROp0x3fdLrvAC+jx!Y(QVGWfZ*YXSl8UBQY|2-zMcotB3Z1oKYqFUFbM*@O(=A#CEx0KYj#+J4FmDkU^1*4qY+*pNX{?DwNMcd(kWA_R#o}4T|13-niSef((fptRQmCPT^9aWejz%*AtwD3`hpIw9eu)ql&E0B6fHyLG8qDr?j&dSlk&RkO<R%n?MLuN5SvAp`koq!oiiITr17GxyshX#2oAzHq*IISGn^4?b2s+zdR->K-lGH`LsZ^mX12hdka-HMzsdyF4^$ccJ-W_&^6I~Dis2;W@2le8wXY-&{Sq#7tKq3YGIRikE1l>;eL?f>i$V85_^8))E)W0DHcalOspuk!rFu5wIx%2nTS0cSIel*lkqhgFWxoLkSdB3nYbqMydT@X590-|=!B`3SMFlV0(@OyVIPAAG(zJ4=WA@aLJX-jC=;0yPL+WLP7rYX8*p~{vLWm#e9%T(|;;}O64Kbx_8d8AV>j0^WVEx$530V|UFzFS~l=-B3k_m<A&ZJCC?irOo4m_?@zK{vDRR;NQ34$B9sUqqx&sWD4f=GHeQ}8#Y*)TMT&8KhcO^)!SCH2oGC;+pFO?LF;8{fzxR?i2KK9UOC@;&~{K^)G~VjGfP@(WAA=L#uL;v`|#Z%S)?bIvhEO%y%FEPfE95)di5(&kfYTv@iqvqDCJK@KY&F%)f2-83b3GC&uatxy)Zm737j)bPq}I}lRke4ZuKfr)$Z^CYg%_(iXHKxb*sy+FP(E$~9cGyS&>2wL_y!($Z|Yj0E#5(EK-sM`;>4JD7vU0-HZXs*BIoHExcQl0F^MJNMvM|3xHKL$0#Rwb?l2cpQV5WE^k;^ky6rP=8koftJbWO6ld;&Y7#^o*24>4hqh^UZ~-G<7ed$rALsK85fqFhZ+5)&N}KyRnnUh9bHYux<;P@|IvWDNg_@{prC3)Cu2iiH~fIFG?r{*}O1vU9UZ1qkx}KG@keLZZf_cb1!(EcX1H5`NYMqCsB-BDq#pq%hVb2@fxF6GU`l^K}ko`bxV~tbvncSsfdc;ES+^UL^FykC37QMjs%4A?*}9k#pzhgy}&LL_@iGG5-?yEq2G+DQ9+=TCV`8cS{H$nkoBpdx@hELxh({ucp>1r7y{dxh(MgF$W-ge!QA-sBE38qN*BHd_Gk!VOQBI4h)8OR-+C(&KL!Vg3ilW9y8)`*!C@a6O+2*{B?df}bpaVMB(eT~T}uBz7!N*L?1tn7Ifr<B6v5`ys5gC4@qSPe*-Dte>pb!e)-sF6bjIM5eZs;eh+Qb%d!4PjuMIawOsi3M9w0_x&J_7&l|`OLto&L0MNk7<oFj@E$I6pxuaH7|t+)LY+hwVS*<PlE`!Y<Qm{bo0Lt3d%@C(N&B@^J8cOs`-ddr&V>2<-ScJ?v@UT6=h{`o$LH9AjAGIoF$9ER9|ad)g5dI`+#1O!{pCM6{EJ&RrU*TGr^r=SHjZ(x#(8Gm?VP@8iF5%RN_xXq177yJ|Hj(y(tyKq4k&G^$SHrNRfxJ;61?vc`i_Xv9W@{`ER_e&S_qz-O2NVTC}<tOFLZ!=UmeeProC6Ysj7Z+cGyuuSH!Mp@Gd$8)Ez7Z;Jv(Iwneo_=DD9z{q0aaJp%$jdHG?p~i8Dj>(o=}poP3?dQfIsb^jp7OL^AZ4vY_S2LOn2I3!|gf0O<ueI+2tg|%>o0(-%DFIUoixMH^R`XgA5?T_-MtJYOc$3o&7JfZj=e&V8EQ51Qnet>xKT^mRNVGfoc{Axwh^Ib?7mA^FcDi9C}e3yUyBzas$>LrzTm+$@KIpa7J3r6=s&<<<p6rj(G^8wc-%8pEZ|rd8)~FlBoVNk>!P6#TCzBvczYEza~lds!03=J@h^3JZZ+LIYV?}1F#4|z4eVdTQXcJRuP&LKqbG>)K>?OV17OAI$*&uf8QBJ>14zNfXrg;*HnK%)-GE&zJT_LjGxX%1=`TFhdrD|`Pld`HUtP^)TeqmUTUN23Ix3<lB}03J2XK6^d(gLG#Fr>6aey4%os8?eV6+A^K<&OjAWFJ93hVF&OPwInl%t#Lh^!Ai8D~wfY1(UO%SkE;P3-5>1V{vx3re`5Rl9W$H76`7QtlqLq(xC2`T5lL}-C^W!$IKfDZC)YPdSkH6rcC!~do0T!(UY`KoNSSUGUYpdHt~(u|C>YT^e~J@F*2PLIZKGwJ`KhKmS8j%KrfghOel3*4k>2xueW@_d~!9jt=%!$K{K)1WC(a~<*oH_Xcv^L1IdHlPB14ZO?7Xjno~ftJS$4;ye~oS0$jJdN;#?)IIb`jH%zTbTsHSKbN*)aX;A5cXW~w-nB+#yZtX1;Dn8oZ>W7w7Gz@YC4^qfcYxfC5hmGmf0SbW{Rbl=q)uh<UucH$x?jYS@gKMc!dVT$Im(5U&JEIYe%S-WyiRBQITKeG%Btd?W9X4SSj11UjpogE2w(hMa9+T9<fSo4_LW1${TCjMzvG(l%tMrQq;&#N)&7Z^L%P(sQ2)Ud151Mi=SB?F}6(T1nh%70I%Cf`yw*RQ|hxa=D%W<Lo<uErmV%JGIhRmh`R&`gE8T5`c0*W;xMt6dIl&+>&K$#-6wJSUNK+*zY)UuOV@vZIqxMfo(+jgi=g9{To-mq&uus5b^Vw`rK&s}vjp)88mP3k^5rVAq?o9lGXp7FP&F%~T$cJuW+l;I%;8|4ut%bTtHhzY6AJwkdVP$tGEe$4XHz;oVLFi)D&JIh<DQdD_qQ@wd{}%Z|2NyBApqPPezhy87<av3&=WgZ;r~QyH}Lpw?r<o1KEUUv`NR}xDR9gt<@izr$Mm`%$;gO*FkAOh!9iQipziJkC+!5qx%(nsj`HTQ?Xp7^k%!y|7?EYvWC*OG1`<CD>s+cLh|qt{z)GEVY1Lwlwk<vxprz=?>i^!8Y_K4Z&$rX^1+_3mYvBO53IV-e!9tjy)sGP4C^yi*{7J!xrtl3Zv*rnJ8Wi{&lRg%LJ>eUN$|-?M*1ApFD2=Tj;ypQN8(kX?bc?nuF$SQ|4BZ03gGNHk_~S1e@Oj4Tv|GLUqv)v6R5MWo6dV5>)(EodnK&XSis6>qAMtw-!<d8Y4al`RvAEKN^(CYvtblm>0G2(qV1lc~6z1R6nf(G8DwOmVWRVrZ1Z>bCK^}&okm=i7tU{#V)_UO!PqKdj+^LlW%<u?bmp%ya5T^lr51|-_Ko1=7LX-F>ao`Tc_#@IFImCMjQ(?piyFA7D<iDr}?IMXex6{HSWKUB~N>Lcdg2t+j@mW8ryaX|P3Oie*Sg5Q%p0QL`kA;7C1wps%;FOFH_!qTt{L`q~^U%Gti`qWp;#fHcPGBn0eR+~&H?i3sDTV;_9?clppd^13Y-pNxq2roAmdvuB+hgMKqvhxaM|8}2YtB5d#+|!Ku8TBDS++W3G1wcy9PCKIS|+F~ZQB2Ub0>%aVGKwrL6xj5%i{b9)erEghf%!)01$9(Iu_s|>EFI<9sU!cFM6;(W^ijrHXEL3mmCiX1XrPWxFml(&Qq;0(0%4|MqMX+TaHmy$loGjic!{SpCBvX2QPYcSYPHA??6VtLEdh_6LOqPHA8l??ft5?GJ%SrH@d`SdqG%l-+*F;<NIWI5dGn7pJIt-p#Z1fH(X}PoNe~{<wy}gGXl7!=C&88e?D~6QSa)PNQJ2ScTCvARd8`1_EEmcVRB4=Eeq(`{cM<PA#u8KNWrbL0qeh5X)=!DI)R(B@^gZQ11R<o=^&U?cqIq*hqRHcut$ho(;9@*@C?rpFjvS`YM?20arhT)A1IVoG{nCLm$UF$bOVmj(Y2ri$lmw2f|hOQUA~lBiX4SZ=vP!V3RG^b4&;AsyHOP({PcnuZivGz?`no;*@!E|46rW!U6=QMKrOx7d$tvhh2YYayIa#v)8IHqZi^JFU%Pqg4==6M%iU=pCoS6AgFrxiipA?PCjxL7$eV1YjB0Rx!VeUzf-&W*R~G-Or^*%5#t%a@EqcNj!3%BJ4gtuyg~N6oqX0%To#oqfSL)c0%$(B+2re@bKaVnWXDM}<je&1@2o8GCq<+mXMxcGgZ~u%egTPXnAw{(yP{Th!(pA}}@#^L#aj$~VXKK{YNk(K)Z7WZ)cDE1??bi!~cYC8U42uoIAlg|G=aWoUn+Ix#{mZ=avM(e|#^b)da!dTFuMb==ypRrR9>yor^M^0n#~GgM8V-W^orFN|;sJtpqaF?1ALpVVfX!pek#>x1W1haL+v;zGWqyfvm(B4|{*OF4jWhf8lvH0Gw;{#QbdOV8r{y`JJarIrV`Ia92{Ah@iMSKFcu3(L<bpoeF=sA^Gj(w)7zw(VSz{F$tB`fJ)`70`uwKfD2vgzFa(WBbBy~ay?HX5~JWvQ0(sSiv0Z;W;0x#or+a6q|f(%01>*3=WgoU1_;gJut-svGpUN`Z{5VR>mY>dEZI#G#3R-cwxalU<pDb3eGO024?@U9}zIL4F={OZ9M;jWka#en5w6$M6~q4<FFnlI8uGtcbTfwFx&@pw)QNWT~GP1HlBS-J+cSdPP&pc<GvR0;k6z7&~h1u+4P*E2Ybs#Sx`>dB(TyPk>G(4Vj_L03~{@aspao^>bMLhxE2D8!)nSP~5^U2Kn~Yrr02^x=MO9J~;@69%h?=g7a}TuSB_Q6tpRSl(pX6UfXRsda%6UAmvxf-{N1^zZi(2{XTH49m<Vc$2om?vTQ1q77t<I7w|191?q4Od1V%vT%Si(7NtC;y`&Iud6$(Rr>#DD*)JOY>sj*XNH+q=1hf`KlQ$W2(7Hbj9do2<v}Nt;X;NDVRB$1YEn?Ylr3ADNl%x&3;H9Fm96j8m{@%uy@Dqa`6D&{j+oF_eDiBXE&DuG_2u+Hx3p>8*4=Y03R5)4-CfB&ye<@K;}Ug#*9-G-W`0jBl`MU|Yj0+7`TKZMg;d$;D{n8;K*W7Onyq<{&~XE47Pb_>a})tMBP5V6(n{*Ks^0O?VVxC&$+1Zr>^J9~KYeo0$etZuILFI$V|k#PCPtvd)v5S|iCp1>1J5RHni@*dWgkVP2G@aTn#HrShx4_;Kc<S>Fp?|ijfhE{oCS2y@W1p*$I#X+@iDI^k+3;#>_i^J(b~3KzInF_`k{u`42npeHVTi|?i&_)CxXZ6qr<t9LTegy&wB=S%J)S4zzPTKSHTFEeUKIkY#cXcHD3o@xdT^eNUq-cGY9<8h=XVi(FOj=Xf68Ba3HR&mg23)0{O`~Gj5!BAOjzBFV5wuc&Q}V<0E<6zEk-;wu&sA4n6(y#211>dq#c8JBaQ*a(-3XX`9t}YkpGhpwJ<}?JLNPvyu0bHIl5(Z9%&9O7R$IGl88g1ZY^}=PXb=(7HbihBgx0&8`Va+;W9z{a9C$E?W@xjL;XTMIsRTqmPl$&260e2AH~L!t;qJiK(aLT@SaQeb9D{D;0%4LV}=j&}YG?h-Ga(m4UC7I4~tT>CX&W^bdoz<@_rnOQJPXRQp&i&co%LV0Qw*KIS2PQeJ!SR}Dn!0+-d|otz{+I!^gUEo;erpdyNqrtd8MpljlQQ~Q*EiS?e3*`u#{GM;4_C;^If<wVv%)k^k_z`08#CDb$Wkjnjnyc<7tj$pPr(6*GlnATV3yo*+%RZyVOBybKU_X4=gTLn?DB{_`_E)7N=iMBkSWBLT}XsP8$sM`fUh^zRef~xJy*Q=PMb|Mgf)Re+^R-KeMYnT5EKu=`e)We8o?y@Ekuyr0JPnwD#H|72+mbHD+U3h4LN`*sLK%(LS1emX%Zo5l32(-MN%q7+RM1_fZuSI8RiceG|krj<LO3m_Uz*VsavIb@(E+<6P7M9*#JdzmAdN(Y6WAfg$a*PoH5Fs1_u#IV@#9LIIQ@#abQO8Hx$qy;;9_I*^snXs*iC7n!>E5P^$U|V(+3LxoE-aYvEKsvu%iWF5aj<F5D53lNN=%NLnNF{^yTDfB+YG8$SqHVCUfwB_VtmdZ=!eEPK!i9y_0#(JQ=}Ad_(}X31fxC$H8n6OfVq^`p?7U(Z($+4#{5E@Acb!AR*3C-Z}hgOTy&lbFD8}&E4%7RW|D%7P2MVE4R9ErI`Y;2M>)TMXq4_k=f#u5gw+80Wxz`Wp^o146Nq@XEAV4erbGJ(0i5v#0Gr$cBzMieSf9@_Ihgt>auwA>dCx^c?lBWIhady397YEz>UWG}ScOntFMY0B>ymB>&}B9suIQO05n?hk1G>U?W>+^R2LjQzvt&u}D%;$`Wuw5*c?1TzE68_&Fg5l~oZ*A-(bckQgqjL6R82K`h-Z*(tgPyzoTNPbGSc=TVh8O87k55I>?dSmCR`^jU|;rM&l2ZGuu!}Z>8C&1Z|?+yp9=-x7*G|E9;=Ge+#FTV)PAukr`?z@=7Bi3MT)%SlWv~=&4&(WPi;5q7e!CVoBC9dq*?I^Q8DCCC}b>DN~sxFBc-q*4m6^yUDd|4{Q*^-8%8lLZ<KmUxUHu=hN><lo5|3jDh+5RIE9mLr~50F5R`@`pdKW6%R%W--E|gD*?$mv*QOVZg`lJ&2XX+gqGGV+_y~Th`1WBtx>C9)<8Jqx)KuJrR@&-<W<RpENw*Lg1hJ7?m2uQ*)eV{G@BdtxBZIFGp|1(Gg!<vV)Dl~DeTXu`p;6+&0#;(1BrH0NFxS{l;o&nxcU!~6fgze3(?#<%%;GnWo9f8{WPi<ax}~5DI?3s~f`Z%#aV}xl*vL-b^IveHpDVQsoT46~5A;Ncpj5q^3YJ1V$Yg7#l+_Y(ptm}l+2)_4!+P+^tua@0g)e2(^B7AM{kwLS??%JToLw*n+a2hFfS6EN)de`Y)y;dklXdt%jobWbi2caA@dc*W8Zg!JP|+^eHskv1{A%{ObCn{dWMx!&x!t<P0!G-G=piRb)wcUP!_Rh)Ds~V&<@-FLqwnnovMBm?1b(kL*qk{6O4}1CDT&~%o3s@7xGNVVO+b)1c8k#zuJ-v!!7LvR{x)@eDa?k}3YlI(!2A<0WByRrOpD`icQn+{|3SzF*~#L5RXA%d-3B3)yXOj-N^bSjQ+Osu9p&6!*S*Me0KAVlxbSk3pVER$wZmXr71QX3-AdlQb<ItD8A$+%Da!*d2au3M?KIJT^bP)5Z&bYaThbcP<yhHGkC3_?eT|m@vCarIyi<FS#im>Eu{;ecL*3044g|2SUm)#CAuTA7?yk9NfeJqFq=dq&gMk$ItDjJ%yq^1%yqe&wk(?Jn6C4Vq?1|YRSzqCMnPBdrXhROYk^~ze&zu5b6{lN-)I2?jZaKCUJvVqN4u#@MCd%giI&GV4g@G2VC+5fL=-`=O^o!LfMnnh^zCoW_BM6@3B|$M>+m4@-HqYVbHl`X&`p8LYVD0)Q$Ybh73`+?x9*(PP@zm!7URHV?%l3R61ny!7aP0-ImGor4GXl1;W7pB6aErP_xy6&)N-H$622uz*t6_@Ur)j4u4=hopQC7m6NSex}bT24&FE>>N+%9LICKuco5@4P7CAFx;^6AsXgnK%68&KC=IM`4oM~=Gn5F?t}XgR5owG{JX8~sZsJG@S`B&X|`xY^kf=VNPDoXn4Lv%_z2T3|aGDwT5m^Gqb;3#$?m?S2Eh-JeV*Wt9-_K<DB=7Z|z=7TL!)x!jqf;KuSCY!gRf++4gJz2fm&`if9Oi#V~KU}&olWP`Ar#Ez68DrPYMd)fmrY*OPVtqgKi!6~_$hN+ONtsEjIKkzhwFhMYq9Q5N-OyzpW_IBExqtS%|lGcQ%^3j`0j6sBHb`xkfK}#AMs-`DUIw4>XLNrsrz^vk5w+oH<Hvk2+ZSj0J;q)!=S5hFIhI=66@|@x5Q|N8x#7dVv#Au*(CYk#yJrH*a{86$HGh+v=(lMZ#7<_zn#ExGL&At@rc)*yqHv7ugxLjwoBOs$*T1_}~e;6sUENzT1qu3)qj~Ck+z%6*n+7h_r!9_^*o+FlQlC8hU_LFSOAmTOE(8LE=ONM&ER3q_2fN3O_#Z~mlE0=d~JuX5%H7|s{y*|mG{&$p;%eXw5-8JCntnRPWQ%BIb1Sixz?abUj<<F3cCEOFvBh?sU<1!K%*$QpKO7FqbLRuax&i0&!YHRB?KSL*_F5&S~R!2&~a$UoQQz|~@k$71*g(Q7W1M*h0P^7H^ABo3|Byce+Gnsqsn5NQZ8L+8hE9yO&E)~^nMlRBqe|~m`e3NkK$CZ8_u6G{9xJNR8_W}uB{Twk{tT{wzU^n89zqpzJ<X#0RLTa~gW+GV_N_V=auoLYJ!y2iYUdinO9xa^<p<lA>TAHiiATL2D(8{x3hL+}>rWu8BVGNDwX%bB7c{EbA+%NNO{)~cox%LNuJR@y8ARhym8}(iVsLcz@EHYurgqBwg)zBKhE8!re#q1;HzB?J{{Hhh%z-<e|QN*<p)s<1uGe1@sNrB285#7q}Dq>bh!=!`kmc}2|6az`ZZYPCosrXQBg+8JCeI%BS8bbUf^ydd30oanIn!H8r08T9Q(`3-+6j27u_Sq@{ftlJ&UyB02g!1d}-cNS+FYDKODH8&~vd(2MX~s)>2A)&Jmm(I@bCc~9Me79F8mY36pmwG=o8tc!5X0aMf@AijmZx7$6R&VFZnZfDoPsT7+D6@KOZIdgu^ND@4J(x#x2U8*&KMZ*B5LFiPz&;_e>ivq1<>5Hd(|#BokNkR(7E-7i2|zpW)`PK{o?<Nt`2{rAamHt&xwb$Dc}mcX|hoy^~;H7rV5Jlp=R$caibH_8L`t|HWtFmwJGc9ra=^qYtV`kOj&on9^PSFtvZGzconIx7Bkis97546tL-(ed?iLcdn9X(0Vg8D_Ohfk42NoT<g*ZylD*<cd?QsLhVq3M4I%s_5v~-#jfXklNpr|6$|MY2G#auJO7OJ~^F~`ab3Ji17z4j>(DOk3WJT3$xqIYL3y$#1d=p~bFZ4ss=1jgkvCe^0b?@|jls<iQR5ALK{|KlLrf9dZM;J_rs-6#M?+3DLgI1ug6|1px-S_zLMo)mZCDqYn{&T~}XdQc~hWukiJHsp(98;DZ6_lpR3j~}F7kl=UxXw3`)H(D~G$~t3SRj=-!<ml(T@Q~Xpxf%W(z7bBhB<L|QceLc#r`V>fXs_=9o^0^0ZhrsiQAq!0t#CDniSV5>!Tu#s$l_^k7Vs^@kG^8gxwk`{1o1N1cY&d3$he%1B6k3-Pf&;NZi^;fnM80+R$70!tJ+qe(3|mNOoGB6wuyciW+mkU@-};ulRJWNEK}!=h3`x<G~e92Z~YD{rBRgdJYoJSga%P6e!Uldj(R52N|OONkOR}fsOeKB^c5yIMExQz5WIDzqWjx7a!{blJdV7%Bs{LOo-ph?%gAP;ufI`edkz?8?6V6QM7k@yQ0vC{m5o%3$WU1C2JUxYowXk1E}0w&wGY6(ijwrJ-g`LiarEjU*MjrILZN!AXo#WIid_u4LH`9WL70XgOdo6=xrs$Ny}RZW}BW(bQN8pTBWo-2=BCD;>5iW-Z*^9Cy0_)HpRuG0c<gJFLQ4EDYHE>1VwFzeyNTJ&V{HYSgaxD<@gL%-IkN*jfv;e<fQu?CL9mReoeWGV!pqc*vtQU4d8R<@aWEj^tOXKOBFDg-Ap}o;n10Jzgv@qh=bbd;9|r1@jy*`Oz!oY()$aa2H4~HlE#<c1)<D;z)#CD&T?cQx|=0O6+`FY-ZbCfUgKr!=)?#CX)GxVy+49FLlk0W59<`Z7|PF_J-geAZCV)X8u%Em_Egj|gNjLd)%O@iFDmf7$WO{k>lz-H3XVDj*Gf<3O1w%);%-CtVFqMjRn9(^Wn-J*ug*Ft^TVk9O)}036XS%z<24F_G?)z!(@*HfDg1j1owO_60;zFR0Wy5T$C=lBULxc*D;9&3&0|}~xve~=l!(vBcQ9Lq2m9-Dj7Mpgcr7OoUyBCO_o4OZje@bZoIs8KM)|`#CE;-`nwbGdFE6kaNzj>iDtOkGJA#JiRF;<QX;e7IRY~JEUSY!y169f=RHYIsw3KT=6h_Y;Q>x)k`XTx|umxMn>L?)pp%~D1Vh;~(oMA=aaWp@0Zx3+ppf<#GCKc=j4Mn4&&|pL9zeS!5sg`}@Z1w8E=Mk_Kk1W*at}Y}*$j}jyiNj^1THS)0ubEBnwllBLK>L0!{>6u@tfS=bJwqn#GDAL<mEZE`s~Td|j=;hyZGf;0b-8RHHAJe>J4uFAHZ_x4As&N-;%V-Q%@2TA85eE=!UG;%Ph=!L?F;(z#E38~TIYvr%}U}>hTIMCP#n3lKt^9kE73NG3Soz$DT@|5BafckAG($VfTw=)C6WnV@un*zqFZhlgz*72@2KGrTi2Z3?60j@nwqzT+yS$swutoSpM5}IT!{b5o|^mGEleM-q9h*-pinELLlg)X#gw27ux!ECX=VYY6K!&96zEZhhYksvC$%~lxDQ(~ua(jy>&s#S1gSg0Qf7uxB9<qgO6P*`El?cwDnxi2J_8O!bw65N)|L1NfCG_=t%QRqkB3$@51&hgw11lI@L^7g9!MvcEX`XfqJB9OG9cYRk)5xct=z~XWJ$-KNv9%f)i(c4wipUP*?(=;)@KB3wN%hhDamSm#90|$m!XM?%*eLlu(-F`2{`weMO$ntm=D*cwWCCZ!2r!))(w!qa>sq`gdOJ;@+c)E+D8zlK~{7KtH2|nXK4s0qV#1n9&AlZuq#zizRM-^w5s9;#?g~;;^H`CIEe`Xqjiii0QnR&#iyb8Sh>m0%5^9}*CDoc?$ot@QUk<SM7PYR3wJx>i`Fmr0~otmJee*L>47UCVo2;S!#zx&T$Q$hT@NzZ*;n(snmA$CT6uWv66$?eRiDWvy~&@+;@zJi>K6LCdv&*hihK+AH|Du~mkCS9v#1XMfWhifJ6NT)M!<|;1A3rVk`tLtJ?AMxuBgDhs?!&1j!)w4E6bY}j~tkO>_oG`ynEz>n@08^c|WPD==pFFkn_oZi;Sn-Q)IW(eA|}^LzyAg@z_d*PEjLqHuKO^{BXGS;mYb{5=7ss(D=+*EN*t|f!j(~*i{Ki`vTqx83m;HVH&8*Bz#gBaFuxHgHKTVs9_ZuJGN%aBp%X0&Z9q$sXFcYbQ7Ak8uQu>2}<#KLW*J5F3W#oNRY@qI3~znqHrWwm;BV_AL$`Zc&VmfiwTJjK#c-Aaj}9>5RMVkvn&WxE=6GhzBc;y3OIBA1X{c#amb3N@Q{o=h7`5~0L9GQTvebZ@Vo*`3yyMR35bo<>Yv%TX0-N6Mv54oVmhFM_QE$)Z{-#KtU+t8ml(0REQnMu3!LFv$Cc7rchK^STqswnUVw|q6ncaUWC&v8?j6{JhxH?k&9cg8_~ze?p`{z(&7tjfo{(AyQiw47S>=|^i%SC%mj*<ISTEE2t^G@=pbDQrp%{dX@@U*|XcsFYaz$oV<&(Li4!Ia~)U$_ba7U(E80Q2gLBpS%69ldqm_%v@t8*i7@Z%r6fP{_bb&9}~sV~|Y9CaV9p^{m?_|KfEip2nZ6vhllapf_5d&-vy(G`YZnt6b?!nl0lw^SlZrVi}9k-fkMQ5RtgLA7#(2nV3UJeH!g9jc*k6iw15?xOKMex@Y;J4*bN&Ez9l!YPJ{*&&bkG^1b@!x2(qh2`Kb0(0tH75;tV@1Qu>j)GhY*FEWmwu}qtUAKV2@^OIX!IsdZWgy`LlGZ+fq#so21DmIU0%H^5nlJf5_y$65)c(XB660n1YU7N(*BTneX`E-Z0Vd-I(u$q;D5z;DNNvveWWTg1D#RWVKHC9ToQu{yfkeL_z>Vjr_eaJ}nA1LQ_Nw4OXY~mfRBN=C+uFjc3k8DlyIq3R<@<!Ox&s}NtEBH#=|{NnJ$|x(32K8E(*g=bH}WGH@mgl;L&pT_7dqIB;@DbIIwzh<r0<N2?t|<N#r*6ECH}2cpI<bvPr^IY;g;b}3|8NoWWr}$CcoAVK7G^FS#Yro!7~=tDW_(|Im^xtE`6<57s1|>k*MiNe&k~Z`F@14N_aLi<3u2o6iaMA9b0Fhqu^aXb808hH{oOnx?ctS?qav8IbsZH%8+L-pTp2PINYSSSrb#fkDpugYB8*}-L<&eyNh3>OYX=B5CnJq#L)<L0Vr0Z^FtG9EDnecisi(?@$ua#aX6*7NCJAps!iD;xDp|^t&z9uMbh7<Z1r)qfX!5@6$XTebJS;C3QN8VcB~}i7VOhJ^|ttL3dK$m(s2@wb%!HZr);|}t8v#=TGp;nS;e2SU%aFK*^!ib=7kJQFbNb@1q?f7N=P?=DF)sO2~ICwCm7An;1D8hP4y6?on`da4ywKB+?L+Ncbn5|0Yo?r-;!e-q0Z)vC!CDrBS9UooZOW2pOy)PJpm)gXrN4gr>)HsfXZu>P}U(6a@pS^cj5W2M?`5y6>*yUhG1-*Dpt#jqo9C4tf{dB(vS#NK9IokbQog7PEW_5GPOIPvMB+rrf2w%E{Jo}Vt3I9#$VonW*S?t<HbncsZnQE4xg^yFF$v2re%TGm7_E+`c<Q*%6;B@*oLR`Y?osCsa7&!&<s^@cE8ZJK@O#vN3KC`cfvoieG)R!xr`W3@n`}_WO9%=XG%mPdov^I13nCJ;kcF<x3h+PFp@kLzAUoIDt;-JMO3+BA95_wS0AZZ-jdWs37F&qCdAPn$?x#dIfhp)xq+Wr5RDfk9w2-aUb{z=9n6|x7BaZT;W&HCV{}AIuj-k;`jVkdrp{q@z(6kFDpr^}h)7=e`E&m4EB`vG)7>R&NFOo;T{P@b((F}SRbJP7I5Z<~HfP_(glRkYruv^IR5uF=?PQM3Iy_|^y#q<?5f`0VD^hdM2vpnCDxiDE8ivV+b<nqHH@pjUa-J9vOT4wLP~tSQ_7p*D`fJNV<v#cEeqN43A;K$wTOqd|>}WSV3K!eH7sxkc>C;aGB3D;n#op5!_LX*^7!4haKPfPZ+hYEX6C(bUXMFKm4`%9>u%g@D29Uuv|Eq0vTO{lPfOA0*`~eqoVMdZ*AwSxkp(nx4>luah#DFzbhsD`ikK`9#i}IBtb8|g8H0bB$7mV=_Pufg*K<>AFb%SVck13Pg&vL6Y7<34cZhu3isL>$A9^-H5_4hHMOVMb1Bb*`mQPik5ng|9FG&tLyBQ$~vwI%q;=%L5D`-tQa>B($y_7?G%>NL~(X5F33z%*(kU%_b_eQLw`8Y88YwxKh_x51NqpCLRw>A{c^QGk>6-BzD@QfZH<BHxNj5qb;{`v-zQRjzOzac}M@>xRDOSsgo6B9Q5CkrLe$9u0SSeDQxURxg`$0<<dynt~_p0i86Ul5@iB4AJB`supJx;tXl>x$&sp`C;_7)mS)t;(0MJjV&{A>@hvX7@IlL4Iu0~UqBRFZ$5hIfja%snTY*-|Hw?th{t)bkxsC2#`7~<HHyPAjEwt^tv<C$?YZw^!6g7m22JrjO@h@5GmZw)BG(8ful*N6w8T779EE=f=ARc<R3NaI#Zb<ND(Zh25AcuUp-&Zg!i!0sEcq!&bn@R9PIG!<Jcl6sIz%$JPy2&RBu2%si#TR67%?*ps-RVm#pPm$KW32Uo*)2(52!nW=s@<8J<U>tW5pALg>@iWA{6D!%w{shvB(Jt)v7~^ho8oRAlHT_C)o0rO+Cyp90Lj{#sYZesPjnBqn-r+0}La*{!(Y8A-v>L%l!qpw>;AO|9pWxQOGcO&Jo<*AwNiP63;fX^`wS-mXT`@(p4`NUX9M$CPtdWMo%9lI5kxDxg$Hg&f+Zn_2x>^n05rw<+Myk^O<CeWzge$i)JywPL;5E8FN5eM89Ka!AC!NCP^@(b~qNq)*&Zrc6>=`V-3y{NKwK2t7peHu6)!%q10~q4NPu60HxV!+%S6%lRq{GYoGetdAh;?Ky_S?V}fGTMvx8?@wvX%<TNgWt2}5p`XPWv<D6lnbEpl(j_I~Rw~iG0FP9e^s^XVZpioC_WRVLcdWI^F>}Qzp;bspivj}rVC5FeB#MR;L4f|%}rI(!HWvqlGmJ)<L2YM@y$2Lo5ll$HL(HI2ySQyoF-^{vM=09xp7medl4D(Z{#xAaj%3p2oGJ-<;C_sqHD5y#>q995&LZQX~MDYOuG~6hO>mj%tRdCPG)FJY{{peygFMLSJIIHm0m@BxKJ6qpDR8YZRg)2j1DS~{P8Lk{L3bvCZbDBddJIiUnjZ=kyNe1hf<eOq0CxMepY2!Ed)=WlRb9!!H5k!sXJ(aaoH1Expb%i@i1Kk%cY`U_@r{Os6EUf*&Owsr%zb(7(mBKt6t;2zf7YC{3Daa@Ve;Ote(e@UWFg+<|yC5r)q(SRm+hD=gQ8p7u&Y~34kTg7C%xUTDmM8(+qrHF|(P#t^M<!yGShLlXo(-9+7~6A4K-#Mq7WgE=@mVS&aA6Q{D{F_V?5MG{k04H}^`V=e{EN`gJBerRmG2IEUY;*hIeN-c&4=RQ^Mc?~Nr?LG7ASOAiI~6IZ}^+^63SOBJj2+8+@u-NGv6L$*~D9JJOZZF<{kzNW@DIM48%Qs^X|8N{UJq4&8k5Un6UcJ4!~fh+H>F1BaSGJP(`-1I6})<3iQluA8rNYAzjDduXn2NggxY>6#OKVj<X3df(giig|*aM?L)Qd0~nLSYSxZ1V+m|YvPll?)DkH+63cw9>t{gm!V;t_Hb8(ADDUD-^<%+xj})$N{C-$!n;mwc<vYhbNDS^su-CCe`RA>+c4N7l%%_n%)?W252a-?Z7fa$;fEX&OTnk$FRCs|9W)^(^b}+<~Z?e9ie5xVD^nB)9>M(y9k;+oUI$}LkO6cnkG6ZKK@Q<;eiV!V+BfMo`jv0RCq!jr==0T6(@sT#<5f!AnYwuFdgbeQz>B|~Wj$cVz?8YcwQYH)^MTfB&m<5S<2T7z;JJ+b!oQm^d>a-rIm7|^^VDT4{bo3$WFGXpO(t906I(iW<Dh?MobOJphbM4*HA9DK)ACuSNb;*sW=tOT9PUA$D0=GcmB4<Q;AcqDyFRJph6z^W8&f)W2>A)a>b_z!5NZEn6s4QTqLB$tkdElM|+%$vb?O;Ua*bqx*mEASqi$e?;jpuLrZo3!}V@d55E}i1=LwvacJO4^R6}b49XF%;ch|Q$lpkEFempKwbzncbxQ?Kk??;i{|)AB&DYKKj>=vLs5g_uCbeN2!Bc!G0U@EkPb$W4TFNhnoel1Pwv4QgIxyE|2^&;cXNl`;-*8V44em)TV5i{9A==4R^Cxy%<jA8tR6rUO~Ze?Hzx$Ca>LLyS?E>+XrUnlyNds9F7vfGq?9(3Lh7&Z=&vlT0ZK+?>b2br8Mbznh1wT_}tX73+uz-$eNylsvRZWQe~tF`=r;#H~fFB?4h3l@`wY*UU9G<#eL2at2&Nv69nF%Wdj(X(4dRw$~&o7T_GT%a0S=*Lm`#Sil9Js=<QYB<jkcKjXMugt{vIG(Y?p(N##9d&nF;Gm`mRj5oD58BSscL(Vcg4A%C+tS{OyL5f0EVR9#s>{#^KShXXhu|1fQQ!wBPU}S7^8hwP7a$eXdn!UqbP|`HxUi*@KigN$+ZtPG;C2MW<n;2Tjp@u(^o^^_Yq?Ja+1NfN!WL@I6b><Gb$FXp*P`DU~|8E5djkmcLBD1r!c)fg8!ZP|mjViGZ9R8igaG%5KKAYNdK-GL!jcl1UJ!j{t4b8}>mDfFBoco8^y+kHoINcKg7XqX^@A_>imDB?ZqJw4D3#p`RWi%h5>^a$;F%N{4h8RN^Z6L}V#$2x^WE_8gG3Iy<0{)@0aJ%K@J$EcHCA6%=0Is!av&kNDq8C~<P#DA89;Sj`l6LqbGl{zy!L%q)b?xQ^5{O<A1{dshhm)xyc5TM`6zS;5oK>XU(*j~RMEehCsdVRiU}&F8ar2C5YMC7;6AFwTA%i=_{nj6#9F&1;k<%g#25@;x4WTH@Y^J^!v}?mOjzdSVk9Ypp66#T8Ip`Ktx32JeVpP$IwR44yn9fE#b%Nn+cJBcp=)c?4!bQB}!ujt+*A#N=vDl=Sol%)M@RxxT36QZ(;6!soGN56rD1_d|J1ojPiX<O$Jv?#rT9O#%-oguVso6H@RG|%cpdtXL!v#k9EFo*R<z~kYvQ4rG#g*D8iHJ6Vm1B-Z1=8CTB1A+`Rp)Cw{p+E4vcv4As6RwTZkjrC?s_`ozSpL+AjX!hNelZa!2*)HhU;d@#bKCwfnM+HN$ro87YJ4c7;*dNbFDdTv0(`&#wP2q0St_65T3(^*GZs(nj%QAA;en>rMZOItka50g*-=y{nKNv0O8HWhiux;b7Z8URmr0JN|DQgL!|G}&2o2BJ;j6|XEQ#()K4pAQVPp=X=R|pcPk{LEcGh*gk(U-l(VMD$5{ZVgL)xiLwx^(bn8Yv-2oDIX9VW^+e2YJ*v!Z#*STb4nVb&;!7M3-lEtw|;43e)H&~&IiQHtc0*LTitfl`K%;9<%b_!TH_i4+3T}OEF+{Va*rk;Ha-NYhja47m%N^GEd2$8snRduUzz6o?N&5<Bcb#nRIj|=IN4iBb8oJ7Pz@U!FlPiur9nHn|yw#x5k^uVtG<Q!J$b~lj1O-f@IH2ygtJ4;Q;J1g(z9i-!rrjjsqxx)$1`}~HD5E9k6<v{(3?nS(4286<e@JaK&Nc6hTq=^4og*;kSW&l@_tBfVUzL3JCj6P~f<p<+8fVL@<2Lu3=%Du891cqz6J<n1}5D&^q>j!;WDD&?C0TNizpwEU1-iRUt35cU#Cr<{2R}_c#B}_rDRK!Vp54>jO*9m#52|809wP78fLpa4bz|87W9wbNetV*{CHmivWHkLFQ?t$<nJT6%i>Ghi98T;lZ+6?W<2#<549h`7jpK>7JIvs@UfL>yA@aUVJE)l}z5p7=l9ixKA7slsM70dOol6*ft2tn|X=Oe1D8~q1Khk`!*kMe-3YtRHeaaDGu?sYNxG*bo*oU3U%lboX-N+dlfBj(|JvAyG+h%MOEB*2q&4*me`qBe4We}jQTV`LeE?7cKSh3eP4*lU2ml&b}b-0ZcOROYhu!&V=F?(8<sU7dG8Pq<6-7=r&Kz;RxL%Pj^347#imV!ArH)W;DbFi`+L;<PuEJuDJK!!|-SMLmlZ6!;M_KdhVkhT0CYkLx*xn7Xlyhn*kb_hxBHQzLhfMoUVQfK6akml~llA<8`CM|TRS)fjZGVt<Viy=sjR`Wgf0*ygn{-4j{u0Nkj->Uf*vJ*|Ffy)u<xIt+bK(AGT}7aQ)ioCrmo`Z0w2k8++zsw0z!u{R1&*E1kFh?BNP&JXd)ui^kHbbz1QGr)j4X#t4(IPaRn;U#@Wro&79Jp$FiTi1Oph~giqx83P(cQTK;5ip5TD;z|qPN#%(y?&|!$CAfQTnF~Gl6WdRq3j#u-kKKR@5hd?MCv1&8|Kevd+3wAtnr{{y2xal&pHh4wG!U}K-wpg!c-TyYoc|DjbSBGxYx1iaP6emZBZ>BpG&s?mL9z)WcJu_R-<UN697{MVj#cfB;qO6QsbxAoY!R-mDJTC=tBMZ$+ELpFyOn=l(t&N2bgMnp5+q=GGOP@owm5J0YXLu0FshG1Z2hwJXt4xdYVN=HxEy~Y$kmQz$({9_r0S!gDnlQh*%D0&zowRzdRiPGgJt;(T+_<e+?Q6w+X32O}szx)d}+hgU9P*WG?7*TJVQ}4Q}KV0sl6ur6MhwL#LyUC>?ZrYJ(*W;*>$d6nyi1X#^-}w_$CG#vmn7(dPjX%${zA=o|oZ5>&)aYx<C3K?gtASZ72vh5<FRPRZis0*L-e$zCf%-_SXya#4Prhc-OMA$4~60Sc^DuYd=9kj+w^T+1Cstmne<G)T8_=l^g-!tGuCJF!m}8iozNTf$mD>4njtdC^h)6`ew;ld4y53%#iXQkyeBLkNi;TvPJnuu47oM-<Ei-zapdnhna`M^UR1BgR<iarh9rCYU}5J2zr~>lapNMhG!3mjyrr*UbeN6GI>ri*LVIA55nTigxZH`GW3WC_}RB!3k*)L<><Oq<2kNT%<ID=n48Pf^H7Y8%&{mYu~Aa)8?Gmw+>smc^nPEBswIx6t9%U)(+>1Fru*M?oYQWCkZyI!|g1&Tu+ZW>-Oq+A|>)DEFHQn)8=KSv5PpoI)g~_HLr*MxxySPNt`V)ERQR@9fO#)=uw6s_?4vF&zw-q-9XsQ{B+F4Vsg6Iv0#+(Zza?I-(dwa(%f>Be(48%Z*dtNa2onz5~Y;|a|R^X$N0>+2hF|oBzjpVd$w1K1pPac!K;tVOkmN-^S~PW#D6w@Cj}>-f&eu>IP>+h$>4$Z%smtsnh)q$tgzI*G^w7J!E$MdV#t_zce;yR1)dZ_{+u7IVj9>92)`)gAnP$Ac%~kW<*T?8>7mZDoW=aUFpwECtVR8Gi4Q&HE>FiMuUL*;xabRnbzweq=6{K(z93{ODd(oby_k{g7Vcrg5?+Ot!aGGJTl#JBb`DpWvX-&eF*@$jK))jz5E{*X+)flN%`ts9OGXK%CnuQ>!5rbdyU3$|alWJHVZ?Oh>Bj_QG^`1vCaaf1;PWmN*JsmIxD+YkGzGC$jDNi+z#m-c{na~$(+dXv(S=^1yBNA-u=!9Dz9@z(4;6jAiDBW#1;DC90-I3(Y{(#>GLtLYDKxFpBS~MjjO=rz(8ZS{@gi!%BLjmQ4~~I@jX%{TDB6;U9uc>@CZSu7e1+(l1pZlv+Xw*bnq}F9wz-z0j`$dnWtyp5p&q?}?9!Z;E2fnNJK`Xu?OL`cN}M(Xca?vfNrI~%C5BW}`W!2_ZqBJ|lHk$Brc4fGwpSH~7OAxN0NpGH6q&Oe7ay9lC2OiT%(1gfLm6J&8{&yt%~zUQp>-BF;mzn49kXw%Zzw<?ne3Znf+wz%g*UQeG%Klw!0_m2tLEn3@tl*$N4^mH%o4}11$88?(1vQ0t?>|gC48m=Ti8b$nEegT17KYY#QJ~S`jS;qVY1$dbdN{(h)Y(7v{&-cC{b87m@+aJ*1QsxA9c4^J<uA?0Q@OqDMjLT{-QcOdsptE?YT0Tu+GDmCpLN(4BT#r|51@ffCAxw1?<WMb8Q<Ju1e#!&U496&nI=2r7}WK6QvsOa>(vAP%{qvPzS1WH%#LlriQ{yV`u8Nnxl%G7$qE9HFbUzjOOa8`=BX~4ER&0K4DJ!4GWk<N4o9WH1GQjv4bf4jkVE&qmuAzJ6tn^Dom52iDvYYl4t3EEeN0$0byvE^{S>DFxuLm?9KYWj&dKR&D7W=7!{@rl1ax!Lq%Z1NB31W+o1U&&Ed4REmnVH#)A^f^mL#Zi|*$nmc=7ghdn#dW!5pIjowrMV)o~!5Nb2&?w3;({$}}Fl6VO|!Lh<WpFyC-Lzsv$=#-)Q;AWJX?t7sVJMu{{F~0G`q|hmXt;@eVmon232-F*=F$X7Bm~H@3B)oxd*u^ur_MzCUo=Xsv+4LxL`>KJ?=Orp#25v4mSaF=tsn=}8r?le2kPD%K+XmQn2%8VHMCOGi*GOAqUH$_e9oG*-BRQHD#XMlu&T@lW4`S$0MBOuG)<;Roe1JqWrl5R^0%GJl2{qAt)f<4&-Fp|{zc$<?f@i~R?KT10pH6BJ5KwPTb0GBoH{DW8Ad3RPI*d#UfCCNY>`KxTkSq3SNF6)k@JA+9GU=Sh<<EjADZiP71$f%q;A>J~L*58yTjwSrVYPOInkVT$#ocNwbJTj0LEDvLFqdPI30vV`Hcz@NAjTVM9i3iGYXU^^E1@51sZC4Nu=Y5k7sBxuS95VDj>tA_vx<GBF@B(G`l?=(lDZT}?;}e4>hPDaBE-_%;<cf-Tr%t5GoM`$zVTVTKJ1bM3}}Uwqz6%9)3kU3Z9w5zC-LV10}Dwb6O{J+X+12C^B{Z-P1WNr`NQIjy};TbwZJ#g2McjT_!YbRDURllp{9q-k;$XgbL$bZfj#UdHWjfn<!2O@7$|1@lyKT`l#+n4e-&;<DS%L1B70G=&}@>LeCl@UCj-)WzCbUwDrVjIoj~J!h*9|Bgfm`VrtFd!@tEZhn2xwiaw|c=2k)%d1r%B0hciMaV|nN)bAvR?z8{1UYbabsP={agTqlT4#{(0?C<rz#zWSwM-zW8XjOs7BX7_`H>`g!4+HbYPiss_w?mAAOZl1q+0;y<25SA5EB1#>#O%l>G3o<0d54rbaDjg262N?=8_`B4z$Ig0dy7CnxHW5c;rg1<H1<L4;#G_5}X>1w|*cHq{!^NNosyl&^8oX@ELn=GYpWpq+@_ik)!I@k8QXL#TCSuEdb0YBsc9n<EfkpCwfsGa5Wn7La4_Q{x!^eWx4t^cST%C>t*T<e}O(k~uZV0zd(FTAw?IG(eAX3zUf$6vYI(4G@m?aZd_rju05SzBpoRCZinU**Q%zP5R1uQCjYAI+<VrRk2V^me?-wWLH)+CT1k*N?iz0)J+Em|hxbJpeSwz@0B&`<jBC~n?voolmG14W4@iCEt$HSkbgCaUhxjCE6!W5MbVZkK(<Xe=A%(>(^RuPcX4w?J0gTHTuhO7o~9*k@8U*ND1JpS@aH3JikGP82_)hAGGi_KXLq$dKa`cNaqnxx-cwCZ8LyW*%XrV9<1M3tuf`_U_5ilOYw|qEr|%{If{dMRNdU796s7m?$(tt%cizhFzK?`6-uQ!#0HltN~0ZbU}iRpq;!C!<XDOR?n4y7O+_z$Uy=2<ip2gK=5b0_(op!Hk=xSzS?lfTw;tgQ!>Q|^pK~n{bLiLi7xmna{QKe8~nOsoCq}uT>HNb$*GzOVlZk7&L$tDj^lu_k*_$mVG2Q`C<$44ur$+wLDE&twrRI!FYlRSfsME%#M@)RB+z<l&z@QjXm9UA728xgi9`}0KM8o=>exKF&BzeO!yvMf(sdId(|PJI3!4<`muyE`#g|OvP@!J3TsV~pg6SSlk95U^{aDEm#kT=(&E0vHIpbeKKQ~lJxxtwh6Z1SJX;Llt?BW{zFXb2_%5Ct<i4qBmr-7SlHtZ9t#5IQ;;heW}Bhs^{$z!ZNPKL7ill$VIAAoA?Wmp{6f;N5I6f{Bc8J*CgXbMEo9n<JKwx2WHY4OjF(_E^tDNiR*FLTuo@Y1RO%cbbi{ubG1HBQaReku8S9tW_!msrQSIR(lsp$r(*I@^F1Q`#y50+=B~lE1?5ZrKd9IE+gx`;jZY-_5*hdR<>fDn%v?Mp+F3T^Zs6Ko#Iu_6@b$oA(=-#xYEvCg}YoP<;SNr8j{kwKHE>N17BR63}tp#)4+7cNL1vV~MgN0jfQJO*ES0Ngo3X=W`Wm*5{NiQqb7E#J1T!L`W>Tm-3i^-=%x(bA#<F16G0H)~TAo5f;a2bFVF`55HAvV$zN^kr)T<3^*ug3#2NM(??iy5f+>{uF5%f0KlT|Zh#5r7|4wdwKyu?MT?ezm?sI1D&=gveUL4?5&2G=Vyd^N_&7aXvx*$8d=ig6h(S*n5fVKt(Q~D8i%|~#b|jB3KE523@ZKCA>&m&?hlhGpfvmm20-iaP`)@4xQqg{OwV)dTGIR+l`DM6S?3Fk)@?SvuWSL$`2VVcfUQGrv&wCQXAiK{xD-a4ld`i0oj5}QchaacxM)n_N$xX%8<;1FF@%j}fA-`uWw%6~bRW0t5gX{J-)NM|&VJ2Qmb#xuk7Dh5bSzQk&jLBe5iE0E|UyqEb0L%{0>W=gsG`{!?0P$`6nX=^4&Vk@F$AglEoIemfuU}%RBEuXO14}+Ndt59{d5$Iy-CT#Ac(2LQDIxW_oiNG?++E@(!0F@r^jPb(zO8o0Y3iQ7G%oQEp3oXxoxWSIc`XtORdRa(M0S|F08G4io|wIl%nFTlaa$j4wETDW%WhZiKNPCA66}LhNfYPiXX!>N+4*tg>_L`8U|vy&dfb(*aP2gfupnp5EUzjO7&hYMkA&$qK0c9`L%^V{lKlSRNG+K#MUMj<*D=6|;IO%lk5<;k1IPw{?E;+bA~wi6T04q|_?CH54(>)G=`RMim?Sj^&dE3-Dx94cpgUP)Cm=a8Sf8FZ$N)V{DF+N)Rb1mN*i?2UG(*RMN$YHHvb`x5fHb>+lMz$t=zK%q0Y<TdUwn`tc^`QtSSY?+%aYD#NryNs%5vv@Y))QElQGEuMWDoG31Th6EUy!SB=<rxEV*3$0T#);d~@tm1*D)Na+D#?dNi1d5L|PD{>e#HfT07sij;Z8@zg?{w`3S`VQCi)w&<Z6`T(CFonR)M6_EUzgv=^d4ZIl51^K^@_5dj}&cj7Bl#5z}2MzC>MuA1|F<7uQeV+h@jz>Fw{|gPg=G3#^Ff({9n26|qw;3@?HFcl!GU^xN^Gug|kIe~LW?>ezUZFFnLc4Or{jwR+;OiH2rWHfoV>aN;0maV#sJ_}$imL6w$HF8*?4_8&z!+E5Abw#y1*HY3z-VKHCRuSgz<6;kf|3+V`8L*j57{36Dj*5`932d-esII;3)*WpX8=Zl+gCv?#KMB+bRSK1O`$;ViSZ&7v#FZ$DOW&;^#GyXRjOX><;WNisAXigWK1U4DO*Jn?Nz0-{E`%bya-_NO{*BNy%(rPpa0JL!jL^Zn0;kX*JcVvTGF)q4!vqX`Z3-7a{tfGaLn%51;J5M>tZ4XFr|6AJ#eq%wKoDSP3$r~r>>H_0{nDF)h^;1_Ge#Q1Bee=@g$gI6sWr>!;R+UFAW2)9@=`MMl@Wwvy`1{d3iZ5Nv#HSJbkB*RHwsqET98vSGNe5Wf2H*R=`{NHm;MY7SSt+2z1G=xrq^c+=-+q;7lBBcC5$R6+PBjWo!W$`-$&5nWe_nr^R<`S-)*+5@oW}*&Nevr$kLN<Z?$q1+BO2#YXyJYnGN)T{(apDr0l5_+wvIkdtUK#0FY@#~2BURre?UHA|_raw?dQl1#NiN~$YH$vtRCyyT)GR$|l$Ik~$|x;s;p@@ENm*-sfHsut`AK-3JZ^m4dBjoZ>%OJQJwx5w>62I7LNoh}K{3#gQhp&DNAPi+D=T#I3qt5s%UTHo1W27eRX!tWmLOF_8zBX~TJL~kOgkoDrNZm^M%cMd|X5g8HGiid$DQUCZ9kL1xGIBHpT;K!@N=i#(@zyBc4**!1QF=B3H?>Vg8s2gSR92hm-R=ULt#@O{Rhg=}5fxnB5KeaRp>4xbo#qbsH;9$+QMc7k`534wR(T4ZPA*G25i3UW_1l?-wU3i;}l2+>kk+OKci-Ok?4I5P%pfKESyQ4QXnl8leyywkOEPsLz1o_QRkp=I1`s<2gIvoGbHiX!Cwrz13M!5R4XDU_FBlr?$tmjTA2dnT_zGfAKI9R^&N|!tP;5x4{P3(35=MyhI9w`=6qSan>eLKtKCe+HC5e4$r0TyAXNJuf%SGa$#fIX;ar8=_;DF&xqd$otJfWs&-f+gIo4Wy5{mCcH^#2mHMPO|E#8>*0Q2^QLHX@0^lw*DuVf|u0wMBKqX18X=I(s}Pnr_Z;Er9A2O(`k^UXr3cxymHCSqtuo&KAv4qt9so<!jd60&N<mDhP*Kg;#XY{UMc$CMKxba(3OlLKnE9T0<3X@OW5&x_)|qADMzfm^T@BQXJaZH4*4!Su4lvY4yuk@pqA*H>p-F=N#JS^kj=QI^wqxtu7u__O$Z)FDj#AqLhsjCjh7yJ<sG!zC@Xu3?lT97J5}vc4<Z`f4p+3X)B<sNSChO(egU&2=~^=<LEDqT^iw&Qr0xiEEBKxQT_XzNk+Xz}In6DVxp=DEWc;NF1oZ&QFsyIrm3Nqi1O5P{IY06)_@tZToAlqw;If<$rf%4ja8^t(Wa|y7B|#qJupI(j2xXUqk6WZ=?NV8NY-2mWy?6EcY{uH#ReTG|;go;T9K-8Q`|noTJ(Gv9EqD{;ekAN!v>jx>pOu!UiK&$vW?6HuE50lNo(W-f6S{C?#E_ch3Uq?}Juz!^h`zPBnBNFzru;ww!&mma+uVnhWuju~R#O{(5j%RMTw@+oP*WSB6*6>@HDMIt@1d3d(<OzAN=LNbi_UHpn4?lB*gBw4>~SMebD&;~MEi44k<JDI=Q)hk2yO}CSn_GyK?Y_^b~>|5ug8SvXuy&iV}BW&Yv<4EArfYq-z+>GIKo8*I50~mvVH@z`FqTcPzioXHtZ`1Ap{KZIAw3s_~OauDyv)=kEF9$AUP24JZUIVpusOcJsaaB-0>6G=YR(l7WbgrR7$MI#0<A+9+~vk#A1c_hfY6XSU_6rqU!35@pk)Hc}zk!e!CSd+>LNCB*(2Eys<FZWWc~^OxUHy<Z^b0T~d-1&hS#ibJz6_KKwE3)0(M8_(l_Z(tIPx4wrV(s?VoJ<6bTk5T!ndC-uVaNpa<V*K|ip(rlO`dDsg)5ELib^rIMfuxrpExj0kmghVThY?<S%P)C!L_pMJH`@Yo%2MDL5(3<N{*o|{43*oK^>sK=AeWOd>qALny&=52aI>dX$yi}k_Aihtm*|iM}uQB$wvf2}hFVk4PcFxACYhS5w5%g0aXsGXbEem%mNwPly=r`6#xkLnva0L2$O+h^nX++cp0000203!eZILa&v)mF9jv5y8-QN2o^PVu1YPVfi1B2@cow!D?yJEe^L-n2<ZgIE9n90Ugf)C2wl7X*@s_l#K3{9ur5@-<5m!qcJ5*{jpE+R)YcKy#``WJxPB3PA;6r|z>;#v(9G-KjApo?Yt7VtI5Zln!S$P^tr|DkQ;}CWZzALnJ|w9vzk*4Q>ir1It;4rpf87Iy(DUB&G(3=Xy4n4VY%Z1R)^9zyUP+(zQ$Y)~>x<A8cgVVkFY9xnDv*cQ5hykhQ&4wia6hN#N)ndyQR7+3p-NbRHvvw10!IA$xPt;WvAWGeZ{KpWA-z9Udqu;@x2a?AWrgO1Kc?(uGJQa+D5VLys@&JIkm{!^b2mr$EH%evh@a?cOtk-26OKzidmqJ&&x_F!G*K3g~mIFE=jTxZYG9YtTzv8!rHg+*6<x*x9gvozlgNkSK}IdG|I<XocHN8jXJth=U|F|3e@yzKiI4?0sBb%SHc-iV4&k*cJ5W&d@n55aDYL`fR})oR7Po+^8R!+Zjh9P{PtVYllMIE5ZohYFH4D2SS2)&(>p67!bz9MF`~QlA#28bjL5c))B`3j*%V1etzg0@?-ACtpH45aqhjhA0K=FKRb7h-HRL5e_t&xDf@$S-H=@W_k*2!s1&?RCuoQihr%mxTZ8y$xKv2o-bQN|BTy2N{Dbg2i-00{s`;1>3n8KibykRr%=N<dB6IJWbI!$n)m*aZ(&L&%#tmXgcQkfxI@szk9S|H5kw3df8v5gAhwYl1*Gimp&iS{GvLVl2gI}_%kNCUeA%chxEorwGiSU9yTl(6?#=P3+ypYXGVUuFkk!!IVXz8IYHjC4VI2{W6p3V-M5EDf)5l3|}6h?%hps8J~do3YKpg-tK`7s5TBljyjcWl}3`4c=o_Y1gYf97p&?L5KB1Q9AmC`5>CkjujO@_98#`gw~VSw{)Omc9=0xFN8ea|a37=C{i1-m#M%xmP~>?#AnU!8<<ebq(_EwX=*%q0a{DqB(c55xZfqAq++tikek)3E7`L$V=iN&Rt~bPX2!@8TYBz2(y?q9hf)1>~14M7bNl{i<B*jK;pt*R+)LTlI;;POUUzk1{%;c7I5I2_xHY5Zl=&NF1RbyW{2VVM$iZ&l-nLRy4Ml<x~3CozaOC|F8Mf_m0I+-b&MbTF??=KGH#8B#O$7oH0kX&{(5b4!i#eKy-t7%Qa<@uGbCGfbaAnC=M+cxXZ+5*+m4%hl-dv9`+NQITO;6O&nqLl*Bcpj`*VjL>4sT$xOU-6%sb>wdt{K8dwW$U7BhQ#0?aOi%Ez=QVYBKe%fGiI<c7{g)@K--l$tKS*X`}T)kgQsJ?Rwqpz(ml{>Ghvlseg%^qMrWvLA#b6Du8a%Jh7BqF4n5g>C^wuQ~i3F5v>d)-pi?CDUEci1*k*B60sI)lZu{Plz+CGf;G)Vzb%W8O522GCQ-JY0Uj_?Ef2@>1kRR-)s5aeD!%j*O3f9DMnV9m+ni#=p?T?ZoJeLO3C}!MU*GIJvT8C^{dz#A+KY8g#{`7U3)9|Yi>fF%k4xF5$Zig<iY~4Z0S};UoY8Xbb<U)#!M3>ij9?QESta5?_Ph3p}wcmMWA$N9`W2DKe-TN<Fs!T(c(vzZp@4&?=wTRJ0c<w!XCLDYX+pHl)#8b7@{pU6{!XBFv95XT>F2+=<Bex^D`)!dha~(30Qe&#K?p0UqQb7n30gc3(jARK$-$Xq7b2z&++$@&mj-@V}lt7%?unMzyJ}~8th_w^4Z<Cba11D%<s()x1W3T72U=7oU4m)9dxHnijYnlx96e=XP_sSO@RI!!}m|R#|rYxG`Jo}iJ*wOITnmI@B50dM9(7&7D#XQP#u)c-Rsqe#U2@VckhcPmTbM!c{LIHYS!W(gypm80s~)K89N*1CTJ=a^wel58wMv`^E}YCYZAF2TfQjY9Wbo5T?+cu0af?dYHz8{=AXU{^sr<k#WGV`s8P4YqmdF7#ug)F-R2AZTzy|0^q$qMK<xS9uJ&^4f`v%`K`I%Hc)DjjGT2B}eE%>7`C^w&;zg=SC~jybX;`{MklB11on?b-XlO{#G<@6deSf1ya}eQgDI>5I7`7?t*zFoZ+Iyq=TZyC-9OLC)LdI0ULRQkif?h5cNa__4VVMjnvzga1>vO%Y(x&BSGEt#Sj&8P{TqJyZdGc;%P#945eY@5zvZ#WIV0NmW<d4XYT`wm>p@~@y!g6F2&;+;>SgSVjL<$&1)DB%ZC<$z2QYJfQQ)_;Q&3U3s9s>l)P%!jeyeK22E;w>)6XOAiS1Z@UQ`7U&fh_l9R8BtW;PW1FKN$TP<d|mkMtG3OO4vE#J>lK<)-O3&pm1P;*yni^nkMh3@{r-spcxMgc0SD5STUG&i6kJEkyHY*B=(6Y$lS<68dl1TMF6@G+pPCmCKK<?^GwXvCKhMb#AY;MDa&9l5o%5<(<<e%rU#^e`8)^;4jd0ZEdh8mV@?F1_lf>9P!>Qa)y-zZ69u#q61-qRbAdxU5JXRtbwnLiR6I;|66;WxPBbP~a!VYhV+zWGhE0>n)b=}pE;J8^)z%ysQflY(NRRaJp7S9+9yhGX^>Yq3d=MC(H5X72X^Z@rQ<@Vk{zHIDH!VKF_0%j#rBvt-{px6-8SqVsj3Wk)r;{-s(a~A+;o)!?tc0U}@pD{OFKcl}XIpdBfgDMvV+)I@0hGbOK@TPa&u(_JRz)qodWA4B&NXj}x0~77OxRhDgkV1B|0r=Lc4Awn6Dg!P>(EBUgH;e3Tv4$V%bW=+Hk1St1O|(ez7w?z8-(nVXJh9ckv^Xj4TlKjZY4hq3<joYKb8d*8>pemjX|qPY*pq`m364B&6Fw>!mtP?2;S**I_sRsC)J#&C&iqIr>IR&cUE^g+De(Tx|Qz(o5;7qr|oHRWXEMb5V>I}cL<KVLleR`n~h_vch;wBt6@AKrK=0$xI_;-pF{0Z6BYqN#$1hhuxz?Df+F?kNq5n^gC3~!shAFv=bBVFNJzAmXhg6QD2)c1^kOJWnV6i5jEh}~NHTUz7@9HTsm{39dPF8Ql%t?EH4<yi2rLw!u#8gHnhu==nr*1U_P*OeBY9)R5y48F6+u*qpwUr}n1osrw?$x>lj7ijVQtRYl4WCdz2WjQSZ}b>m)p=B%!$BY(SwQxhh)iYW+nSrGHX>S(?n@jlkeql9tWfHm+`$;wL%}RkTcFa3<$G9W-}XEBt1MJNaBaCHdUiJ3x`yC20dh>`GV5v#Ktfto+{#L9DShHuQC=2N(QnluoHxdV45b!9H5Vd^X$&<DClO+oU_yEEIXRB%&}-=sXb<cPIO?&0<nT#ZlFyI0TO7BCA&a`0@K>#z^3GO1!2(S6l6`AoqcmU2R#-7!%8Rsd}6U-c;H~6$$-F=G^_+f<FE@8#5nO26PXMpQ?bpu^2PS=z5Wj}hReH>Szk506Zk(ew}vD<L%2K3Shc@vh=R9s_Ylfxb~FoVZir-t4)Q{`%hqzgGaZ|{f94YMGZ8tnrJ%QQ{n~cSz2{Fx)-2_>4D)m5)tGosTG`pzqFf|1_5L4wt-YJ&+QmSh-TPhqe+NNFU5kE>LD*P)4VKnA!UAaE(FRd)mKhFB@27-AGR_9ioCr7|DF9^QvHr&xfdUvHCNP){**UWFU*EUi4mddPmJvSryo;0fg@&2o;9yP~gMz|Gc)=H1N+87FL;sf~xC8}AYv=MKLvQb5dyOA%fE+YYBpS=qtp6iF*_caju482U9Bk}a2upkf_#ok+AG3_`we%MoAIt<6Ol)Fzar?Tp?~A>T<Gb_rFH2tj<i1Aq*PP=90ovmCt{VaZP)KMfU;s%2Bs+Y}P&SON;W2tge#^a+&^<eeLZmrw#*gj8c2L9}<AY4uvDgw8KJr5TweFpJ&LAb7gsLhdRx{x9_oQ>kL!3W!aW$gfU31>m7M=Tcm9<MzP&6s`QE2mLhh|P?z`0x5Po-PAAGh5te1idv=#-s0KI7>*qqDzs+J!914-b!Pysctv&W`_v{94;=X|0m+9Z5VqbTE)arvafj3lU9y|ERTs_>swIDjKOs;zXv818bk9VC|y^o1wt5+$hiU1{>rYTU9U>Ow2MvK!IADoi;g2QKeI1ER6RkC@5k?LD4D`tp*n~)h0ab)V=IZmrL7>OJgaG##Y;`vu4JdDRBgngF_>*Ku8fRcw~6n<juAXQ+u)CVlkMej0$BjmID+@XDw$v$RIR9vss*8OS;}m3MNfPGYcT4{ZI^y1s4XF=Q0~yGA@nF<?=N2z+_~0JDH5?Vh{$(jhDJ;ofk$K8rLTpnt{lG9#9L{zE)Y9mB}z(ij2j4o~NPha6r++rAi%OGouPF9>*HO44~08<M)EYKy@8p4fZfQ^SRi0v5$5-576XbCYXw+pT^L}pK~9cux4drg>cEZT%LAtuuud|ez0zqI%jLu0R?P(JTnlF_CAdV12j~f|B3vKA1ysCK2Td@f5-<tm>GLa%1e$dbw69uv!Xx$3_i49do-`z?#NoPIw!sPBoG~xWTUw%;IL)qUXR8zwZZ1?5$S>=$no)O?xc2)nN-<|#bseHD0)o&ix0<esjAz?Ock^~IwD=$X?O|H)ZlqkLK}VLc6KPKWaB;0+`lB7)h=r~MdmO5w!??I_|OG?Js_BtM&`INv>ImgK&9VoKxy!zN@YHeakHcj%?LqkPI5h~2OrMRyLw<$pHrCmu-*@CbQ+gOA%{W~%i*as^zN8ZCeLT7;m~m41q{qKXioPQ6pCt=C{V+wmXR7bG%Q@Av;2^NBnzf~5Sxb*fgoyiyeurD*&8L5nq$RkW?VGUTI7dDpGmq;dNwhgCIv-vqdHSuyQWTM(oCufQqPrUqe^A1X1c9NEyIFUGL+p+W>%g|CX-p)Y2Y+G7HP)B=`>tagpz7PV0hNfX|syeI*p?fT8d$Fb|}=t#iOhGuq;sYARwYPRRy$Kv3Ne2OeXVO>^4snm<l}h*yN;!L;qtVb%G{P8YoXjoT_27aklPNsy4P7bq_uomOgVlR`DGhU6*ykH6%u9kq?+^{HVEFDC7R2k3rIGz;<e=_xGGvWY2-z;dI^~4Xdjm<Mg&lYppdmS$uRVDmIS@^UR=M9Mu}G=%QjLzDlQsnKILg)8vqO8qM-C2~Ef(Rctl`n!!gWLTX@*#skry(O}s2kDVwprLwVd+|YcMau5Js>Z9EU^gPc$WD-*DSi5F#f5PxA@XTjM&;Tw32Ps58@*q+w@B&BZ3$ocZcrI2`!8Ra)+;$;Y*MHIBSTLT_w}KF$2Tx;TnaGM`@gI|9=s}W&gIwESYx2<(MPQh}E<rP!x~kh)Htc!`1`u&d%qm991+mkpgtr++<A5HcFaRJPl1=2{cr+U4fgX7ul%Ysei_Zk8!CE{j1yu~qNP~<4WCVZ!1^@&B0RH8tBy{VB=kjB<_e*2<_tCtPmP|><;=vT^+(OQEJH0p#By@#QX_H{bSoA>*^*$ib7QL$A=dg37v&>mPgaE1PC>0V@LfZRuwis<hs6ymM3?VSGo5-gl4(%U0N6bX^CGPiTcv9|CT79I%%F63&qVD9>zcp!~xQ?e;)G0!uSe&|FG-J3##Z^;Qs4D{@1HUe2)OF~AEUJJ{%mjTFomnP3p&K{LXGPql?)!98=>>yRL{1<GtXo^WS%lNW67BA2Zc%J*+-Mq5?I~naP;+ZCm{m(|72Y$@{ACgns5f39s{MG+Lm9^EFvR4Po)<%m9|n7U48p+XBYL6&PA7;p2I+~|Fe=Hf23yFXo@;y+1HqU5*Ic0NhNK`D4Nq{zxGyy?;`P`S6A(<o(sNvU{eou`M8C!Z<8CEf9#WXg4YF6UU%5|%#|kVQrK@ZDP37NqS{(E+@|JwOk%%jzY23GDj6Hcx7Os~>(M5FnLQ#=D!~;>3(6kU{Lzgp~#~-^Pok*{(*4$MNLj(aw+-iTRz<$#uCubJG$C*<M%Nk;4RY}sxjCb<0{<P&zoQrOn2H!yc(9j*gmO&l#4o73Cbe%H>RGJ~Vxk+1SZq3>s-pyqahG(3jrrsT=6*aUwV0<5qwyGS12b84O2o0koB4@ThE+sGmJr~W&KhN7Z9zV~U=TF${5|~Dt0BehUOmHd9@jk+t*J%0<K*K*uU^B?|^90H+VD(bmF7GjsZPM*I%U{Z!Pp3zV#S(|^pd?mVOp#B_XmK3z8=|g!w7_$RZK~7GwogulR9Uf_Ng->2;f*NCp(@EU>BC0z)-vESMm?Sx#DNLeg5FySCO$Gc@=ADa(XCnIxf7P>@|o2_R?)0^3#dxM#xmD~#}~8l+2}wl<TC_}o1u1&oz*?r=#gDw@%aZmZc-DF6#mnZg;@MO&oXv37b@Lxg6(}b^I#J1)d4%^_xkKZTkN3V*5~RwltFuUSTx6kUTfTJP=gW&-9Dg&bw@rupkE!k&ghbs6U^tlCXQPd$8moy{pm9O7TnnH0)mYW0n8-v7=nTp4hW|)_TjX&jTclKw2s3)N-f-N1F96$8sG{isLnP0#WRrz|K@zKC|8#7L7A3zt_=})gGh-O$U&|Ppm=_l>00y$Al)F%hDs(-W<PH<ck7vsMt-PZt*IXF*M%TZK1?wh)}_vnP)3$4BFWa|*bC3(hquz_i_vaE;u}A3a)U>*GGSBBSd@JzQkO0a4#wa!$gr3&#TdxQRfC>pfCyf-ROG}ZL#*L|!xn&Ai_>0zD2B~yv=UEQn8bP<QXKGLa0g*O!RHhg6DOt35DF=UGbyxNWz>IOj<!V{_j0<38^oMYjBRx2*aisflMWwpgT?V42aBIBq0$fS(|aM>qDKm|tr0PNWZ@~^Z|U3N*oKkvvJH4-J3a_W!L*v66OF`1;Ju@(U`OgYc5HL0^tuI}9Uxj~yzZ^<G?3y=1NQb3rX`Sm2*V@pW3omia$y!|pzYzzKFx!<fe=XF*FOPu7H{ALSXtr-yd=KX0dN%cJdW4BHuDq~A2T3^BZ{`d`mR{|qKPQk>yJEhZrBtEG$cqOuf~OQfFxLXBdnFy>V#d6SfoGEV3Ai)^WK}JJV?JN68wZALnL9PcEcWc?c6jmk#yY0U?_RntpMPivaL7@xkAGifc6)R0L%72p~3QJqmWsCE8JJobPSpT+|GWoI@xf%>ZHp&pJM}aOq}6TpC80fp4T~kar!JEc9w<YWx4KIn`UEk09c8warDa*I4uxx^%SBNDzRaw;jyaGS20%1CSn5!NPps%kGT&<x+)@}#G$2zCSYxXis&;WySs2TQB+&L<3*tLcZgJ4jJ$nYn>x4i<2>;%nNP{;`MX@qZiCe!w8$iYbin6_=tNa4B(o9L3W+wSEf?pm$fB>1qp^V@#!IA4Y)a&iEf0E)^j{vJMFE1GoDr7_Q8EzoAr?t9H_+R&31Z4VO>>rIClcc$IR~(k7fCjKzcmSoDS^iv1SAIB(6fN!s%9M$FkOvZSC?zc22&PZ@AxO_Abz>y8($Hm!_JdM<9|``jcoQCGxbWqgq?X5mf5ajgbUK@_?6*@tN?fG#rI%{7JOeCnB*_9P9cmtyR%8*BM=}d?C{LI4D@)!uYF|6qW$KJQd5OD>Sm|xT`k&qcBcSZ>#(kOTn~(zU65IBnK=CXEV33k=Dru0jMN=iIp+U&K48K}y0_nnv8X@!BtQRQ27H=Jw)meWUF#K-VKyy|Nv)to+1scmH4q!*Aath(tD*cUT#PIVMD{)Qn8{QxZVKa~(vN&gy;&%{_bP+0tiXq;P1GqRz|j?5|Ix$B^sE|!+Z1zEVkP>WQJ*RsTtU9MZ0-?lyLXy@(8gB|eG-R%RGRFeuKU$iRJqyJZjzBqjKqw2tgynHIRiy~M1nKwhBNBbNw?7p*EB`=R6SFJ@Tn2X@a7H)q#&5crPEM$`Z_64Iu?G$MfkIzP{NCupP*~;k<qXKx;TV9@VWgbKtc$q3_=PHKM1X5AOlikRR;*w5QFOop1@Fvm8pMZTMRw60ZGaa+iN*v2SZ{8v3KK{D3%Q~VwL!A@bgCt(HarTPV&3l-N)nG{}e<cx=!?@Uxod0Rv!ZRbG!SJvHjBfE6Lwwa1I2>Ae7JsHpQksO1y~hJ3El-AzYhq9e{Lus&nM>hhit>Tav=UW$HSDs&~+=he}Qe!?*3}NjL_v^FDEQb95c3vKm+TS>%pyeG6tCWFAS>Ya^h3#8^Nz`V=_EMrgBt(!|1j#8!+^rho!BB@OpzdozooxC}vVHRAH5x$JfrXL%GDT$V`7?NS!51+!^%dud2|q4fm#If{?5P?Ok!>+QMi-KCPL@~x!EnrNv0#x$h6_WcB;NU6_45R1eoKHuM_Vp)IycnQwLi&xQOC!1K6d%RO);(5;_LspqG9!}V@-!-#lEHq$t`CB{johdJW^n95r%90Zc>E#jGJjP(Woz8}<XeM0Q$cT-0ssJ<9K*HU?Exb)3?hr5ek%BL!8fI-r2>~Lw%b9iP(9(}zw)tID`2i!q!Vsv+^B_+}EDA{i|Nm7#iO}<m%#x@+{U=ncLClQclrn^$w3AEbKdi29BcBf@MSolyFC5hXmPn4SsbZISaX-Ui+&@kx(BDl-X<Y<=h!3kY&$OWQY-Z}qtAdtM3UBL5B?9ZvpOVLneUg!=Gohi#YqBjZH-QO)A$<Y5Fb*8I5M(k_w~ek9P9>#CHnLz@0wFy5<6yzFrBlhmvSpDpa+!0API|xVdlZ;#tZNDtq^#)j5^%WG%-byQ#7l%4E7E35bYqajN(EU_2QY&+zLnyssDfGv@;RA<<0aeDf+-=mS$^|o4fI?IhEtMIZ&AE-o10!xqx#Kf%uB&t_ghZgWd*Y*3GTw>GJDC*w74wmAD*c6z-DRR>mJ&GIv+phY$&8`zfDRN^P4w(J}WaqB2K4YOcmVDS(qyvsiPV9`kDUNBjM)GCnl^eK#V`$LCI%32Sw)x0F=MnOg8Ix3F>WRKBvjZa}b8AzGN+241tJj_j@s)WXF^yMM64n|1*n>1O05>d=1uV0Hl)_HfmN_O<LJDT#Nt|36ASP+-unK$aZOM+kDUOlg9D2w_*~nv|w8heJ+#($XkPGKCrM(Y`=Votaac+Lo=o$T(oa)zJWSFGFJN*aKoFT=Ky_nkAXVbq`@I>Z^?)M0Vv?K*q?H1f?78mi=5TemNCNMHbbWrj-{U{ak6f{Nxm6GK=H#+co1>Q*l+8AARgY=nT2g<al8=;SP4XK^6eG4HIMRtb%0-zP_V+h=C8@FgQ1j!P=CsKWXX}zvPfZkm`je5l~37K#MY(_H51f*i{BD?kNX6Lc&vHE$&2}79*x954PI;Eu4hEO-tC%`NnMhur59?E!JAPi5S&L>OQ$f8b_Po{6fz2$&Xy8e*6@)dXq=869-MbT0rViL7d!^#j%S<vIw8!T_bra;icT6uL^`SM0D$(9MxvnTq5Vd0-7s#y&0sX4#Kjlj1vyPMdREn0u|t_)SGCyDNw?$4AUSBU9V>oi!#JEJkW`Ov0K|KGxL*}ka4VIQ|IFo&F4>e#d~Q~!bm67_YY2(Sw5H{Sru7wa?}$*!A}O_)nZbP-mP!3B&g4Uiy%%GEy))tzA*<lNU%k5q>IqZbmvH(;C4*H=@XTA?Rw>-xTB-q!yze3+@hp86BuPnRtgW2M$ij`ec#`5<rnf;eBz~%AURWdRvGH@yOw}vG;T(;%)~8o2^O%MUnh}Aa3f&(zgUh)67Hs_e171j%W!jmP+%k38TkO~mZJ!AvM$!T>uw~0~i||r_`9mwwM=A;noKscb?Wq95$$0>C_WYeeo9vV~uol|;UZ)>MyHO{I?yU(94O(lK^A+LrlF%5EsQ}%l4pri*#KM^5{ea=-%Trn|elfPr#JcG0H(VA*tzwo-W~Sz0$vB}a>H0ya-BOA9E2KH-3R~@1{UvcO=>BmyLfSP?IhldjNf$a8ZE3M!$5!&&2VtV99ioTi!fD7$uAB0p#(9sDL`-MIy6X&i(T*(UO6dWXhx)v<$?S-n3S(y$7??|ye{pyT-;lv&vGPRIXKr)SOq6iPBnT$f3TTr|Y}7Pc7L<(4Xl}Zo%R98%W_}x%E6Rp-5P99MC6@`luv!q5mmJA~^p*=@G^6I7Q@u`DJ&u8KdwRH^*Ok#`TD?_Sl8vNdS)`AGy;%l?ZLGk8v+R_Ei6RbX23zl-lH@CoszXO&ssa;i0hN=p9hd_6Jf5fa*Miqu#_ET_C=WWAq@SlZu$XWVUhk+7ZevxdLX{^w!e3tO05J}=0k&+Q(plwjuVkV%Kf;yJYnDj)R%f6ag#KDjhBuN-LWPWaz$R@G5GJaLfUNO|=|}-Vl`&+qe{K#7pC8G_sAi9kjOG^U%ZK4uU7c6;n2fyO2%R*Kbi#MJ3s>x%vtlom{3ip-zi%BOvK^5;bvAX>4fskC;mSCRnGex~7`cH;W}x8^xV`x74T+APi)Vvq;CZuImn7vm+|>mfSRocJUBcyS-6Ch&_F`p3<fP<@>?{BIRJHC`XaMdB%x6gsCE(1nz5g<Im(6Ip)Ev7X(O{;>E`0C!a>6AxeAJgFiDmos(-W?iqt<k%R!D|R2Cb-(%ZJ&e!NR#VwUn0L76w|N+F)@M-1<b-ZlR_`u(DuI;*iO8)ctTGS8L{<RmFk&PwQD{Qd<Dk9=!7Lp>$$p&c|4jp#>yJpo5N?(%V2^csT{RfUW{%_?vfb(ZU@G=RN5g;<?y2*a!FZ?ri_wTqCd#+tVytQE2Ia<FXT;7|1i6l<Hbgsa}-0G0C6Q2<vEQ6pts+^BCKpX#IUOi#QyfqIT{^RBeF?sIg0-hW-(**XaPNpYe1?gmK6nc|rn`8h2Qb2?T9-Ak7eT-$sVB|If0M#H~j@2ww@+-<A5;#49ozsHkmGx>I4~u*5XTPIGp&7Y}&L@tUzEj0n!mSnK~n428EY2os0c7~dgmdsH15S{}^yp!*LbJ}~wQULis4(TL!hX`fcAczCDu!!eaNX=|nvU;3FWAEb4D7B}LVULV<Q)VPXo8^AM4eMlLuY^k~X=)~Ar`0{j5g8*BYy9iC9kVJ+!C_f|%c2<|6k#m9BAaUEGhc@PxccspSrvbu7F;qNFF;m6(F)Y}ftHOX<$v}<}Ph(A4(0Pk~d>7WH*Tv@-E|EM4YQeuL@Cy!FRK>trv$0q|CU=ark;$sS4<osWkvka6j?7S<CD2T`w0fwKRMax*WVO2y7b6?L4}R2x%$J`MM-_LXp~|Vlfi%!@xTownE;pjVNlQSWC8(mp)<Sbzo?IY+*HM{{$A<5T(ZR7$q{lkkz;T{GNiGgbb24LH&;*>n%1bRAtOdv86Rk&4qm5>Mr0)z36nnjIeOH%q-(`Zre7^V`Qw`3{X~u^%q3cC(QP!yl3``~G)Fm}Q@pTBF{=Z=99tbq~2F5)FI>B-yKP^2*Al-!3SpzImU<hR2SNCcIE@$|tJc0O!<3TAyVbufQtxS8K0S^c5V^knmv@No5tq@c)s(NhMwwCoe!wM~a+E|I3Z!I;*<Q_XEAu~;|)MgDOnje9`Z217|U%;ug5RRd<0-dw-xdJy7w!Q2wrF~N5<_`=H4(=8%9;}aa{~sA=Rrr0yO8n}@YRa(%qB79Z{Ak%JH(yD~dVb8a6~&Oajistjw$dCn$KyKR8d=N)=acWMnM^uMgxzgW)?=cl>3mC|mTMdLBF(U27Wl?}Ce;_HY|g(KLVef3ryWruO`EaJNZ)?IKprPBVDaV6`Yp05h<1C+lWkZ{_+rkSG(4}@eiovUOLVwnk8Hi2RKA&97S224V9L^EhN(iPlbDgIol*px`Myy?@D(e&9<U9T<XN#XAk>D9mOr%sK%uirMxC!{bkKyr)p#Pj;{^T9R)L$Aqm*0<a+v=zHhqjwVkj<CQ$u0X<iNiz^#B)sEGsImS=a7g5ly~8zV=^a`0Y#!W_kwI+z0MSHXrx<Ha7|DcBr+LOC@{oSZ1E8wueFVLFLCq7ALaw@uQ_Oi*Y~E<y`>z?kvw;qZB((QB1nLhwxyaYEhF2@R(vz8jMBE1;QCPlC}YDKX<#a!L_G!F!<ll7Xhv>|NYLttxO1}^m@5s4w4rLU;fg=b3&yZXiqyrYF}Ef0N43Rf$9Pk9>I<Rx@{v{fttrrpwO@&YCDPA`za-bO8Eh{$StI`$01yW{H!JLoIvYx2l#ltbKx~<lIe)INXNsRK+PrO!Cr&g|FQNzT3UfL69E_2VF)zw)rRnoEF35*Y~oYp<^8b=5bOIkl^knXY+$I>#7=vW1hGWjSQCnyN*r<ayyfBncWu7P(w{|I;a<-nn$s)a{MuEDuT`#j83%_EPEZedf}J@#52CjTR}@uwGRpR1YKssJuR<;#?}H_ohKZ{B?yr|c6<HcJ*E>I&Y#u;+A0~>p8iQ!;ADy%!WKr|CkCrN<!7Y02s>@@7J71$J-9~e$JNn;=#Ban(Rp791qi6(-TourVCP2=>eFU=gVckoDuC}J!+prX-7KE)u!Tg^PKVC11Fc6Q#=L!e0=JF%Vap+&;#RjK=Qn)>W;WUjvW<4|-bv+l=^B2ziphfh>Iz4_V9;Tp>E|;yzn_{@DrVNM{>iN$f(_tdJAIPq0<p%I>VDS|ox3^oEz3+j7&bU0I<<kIzjhc5IK#E60`-3<%GWJmN=1J1Y_VhBLx^7_(dP08ESA!1MpA&^p^~alwo_G&092LwES(dT%U~!xF#M;H)4pFqxI>z+18>X0K({rQ<UAQ5BxfVpH+yq^<g_kb{0JH=ohTrk^_s6t9JAjjZ-v-dq4mxlMl!weiM69qBU}Us{TC{nP;Yqj*q+`6IqH8+_mtggQ=>w<-yCvQ*p447oKRC#stVH&|V6n25KQxD|XX=!(8#T^~72sY*tXlcP$*tuqPl#T3U{PP^t*U`L*n!KSD#F)Tm(;(c<kIbL>A1sr+=1b33N)-=)Arh3i3enmmV#jklYt<r_SAL|`iWHc>tjSbLJ>F=C1!L4l$4Q-llR+9AiCl;n8!27-?N6oM$P^3j6Q!?%$Hpzen?STKB1z}5&7+lhZnTAFP~d}J&y;@!KJK?tS`gKY{?yTk(N8?p8xw0iO-qjqNkPq&9V;6&2aOg9V~5#)bg8~Ody*VCf7ebo#U%|K^ckfnF+y$J<>KnWf`0~2T++B#d+70bvW5D<k8cmh@I?DTHR5P_rTQ`4kc(aB3G-G<oyxWlJj~cG9zK+>5}-s$YCZbsUMPJ1a5r+@O~+SEhbE_|Hgbp3AT2E9lwMzJK%t=X;c{$--qF=-~^hA@m_6Em@cGEF36S4D5Uq1!-np`;{TsI$V~IfnhL{(qJKjlY)fe{+-s@>VC#KIX>a|y8g8e_T7TDinR&QcUDl|~pl;KZZF3OnZ;GSqGuMz{$p>7sUzTU88iQ`wVVU~**vI$UEgxw~E9v-!NCeuYk7UPH-NvNVSo0&@>fD^c)XUIdr_u^|nB8D*;xa$Njn;=#cSk{4ajcV*jO9sw+Vn}3p;*FF*McA*jyWL^><ihUl?KRsp;!9AZK-Yeu?JvS7pWp!(vyK*zgF_Am^W-}#tp9}S5BI9Ft=DUC$e2K!)Hmt0^dr2)k15c$6^Iibyo^PiVkYPQ`v=)`-jIQr__z#VU%Yo@M=BI(T<LDW`M@`C3CeyIu=zDHbLJ7-o2d535f5+iu!%m*;HOyMkTh3?YLE9ev7Mt^vDAV_wq(Ind-E(hN~QPj(kyxns2+j0$a&ft`y!;)fmI{L6pG8pkQhn#9gLo=Qh%j+PLUg!~Dv55*eCIpD$XRvsAUPPybsv!^jNdMll%>VEu!k9ub8(3O`8<mkOCn+1O9z(P_2!4ZC40wr8-|g1QbEbVF?NIa1Eufwxz6CfJ1ni7c?{E!uEgu9@N8LZ%P-(OY<BLjPl9miO?zY3%!|*Wf=OgL>7~eXRQC?9E4KR<2NMOxKS<$1MO9-y7PwTLx}8c0^MJviR?3YW?w;G;dKCgA~rUlU`1Wld$1N_keC%mVou#UMp)wgOsHS!R4tVNkdXpUy|L0T`mk|?2W^E^P!97eBZS)DF55?A!aZMG@+`Cx<Cb0Ta)>C`n1~Z$+MXUs7(3hRgGMTmVbzYT8*T%rhu5k@y*12nW7H{>d`O7XT~z}Hj5~izH|j8E#4GD=X+Flp2eD>0hUE|GdyFTq6hTN15$9)nW!)(ZuPRyET-0lkz8AL*8#To*1r?T^)8kRD${pwnH0OpCiBHmhh@<DHS;qi_m3gvHD~Cj1{76pG#xH}ddAiqZ)?rDT=`2H&zb|SI*B!6F^=HJ=0I;G`cY;Pdx$@Jeo9TtHDYjlz<WCC!M2T;Rg>q@XC1)qH_vWGz`2*D2f9hGc7>?9Q+LIlL(s}xG+o>;0{I}!na3&mfsBCe+dqU7u>dizgxQY#R)HP!jR^Y*UNOm4j`+l+Y$x(HfFd>)6h&-3{C6V2N4zB~d%-g`TwO;Lvty*_oUU(wC;7ZnUze}JQuNL|mu;M2h_~B?1P!{p1xdtd{D`oKyaYL!sHdfE!6rQc7vv5LJzsn^@5TkupT<+@Atq`Xc=DPVqriE>9JjG|{f;KsJLTVC6;>JsNsW3`vzJkdVRdly4dQ;#TnVM$WXvULd{JZnZ9`{LXmG=KpJ6RJ;<t9A4^ZYcR0<Y^CaU`BxBo%se2$;+09Od)sqEJfgIH@iLQ5EQrpG<DYg^N92OP&o5SqWXiy(5%#m%cY%u0YE0sl$q7L~LpqOPKHoLp8uIh15Q?iNf@#J5}z>JP~uHf(ICL`D?)@VxvZed)`ZKS}0~NHYuj^OGPlzRLH8Ooh}Q5T!Xi(iSt5Bqsk6L5w55YFkfK1U?ndd!8I0nbSs}80i5kWSTrsE90DWek_1Gxnkvh_oQo}^;Razlj4G!)}m}QvYICxvC6i}h~;Sz^P>ShH#q)p_E`53Cc?x!lGC>3;Ku~XqLvyPO?^^1*ByvgH9)MSS?hgYlvg#dSqL^8><{E1ZRdEXpXc15W>Z(@TA<Ruh#_pm)YB%Oz_F7;x0y2ulgjl?oS@Kz{7#~IuMqr$33>lFodhz3{7>P8;ADYCPgU6}k9QY@Aidu}oZDfr*#)7knl*gQ{7@=*RfJ*K$%tno)CL7&1@T0Pa62*b1akD9K#2rN6Z8BK1urbo!bQA<OMa@7^kR~4YA#T9JEXtZM6?V0XShxExP6sGfGe}-rgT#|NXul5ZQ@v&H$kx-rP3__ez%Z*NzQ{YIr!Q|5`^r<8`PZMi{84reoGqDCGu_{t4}~}M2ZuZwy!wJ7SQzIRD3Z8iCyjlszL+i&qANiNfa{VsSmUNh;Mcsx36$^0k@vqlU9EEM-Fe3s|Ese;K`zM$Lhzt{O2Mcv8m@&d-q%~gg8Ife?qf&bSBstF%;47k=RW4;{_Chkkt6jdxoAM+Nb%o6_FybBM=m^?h0^MtSJ8l@*%LyeMiDdTJ{^Nx@;lah97TP=$1^Skt~TW_}c@_#{&Vn%RKP7L&AoN-Ueppx>N&_))=FC8XaPL@X+`7=+`u`@y2~tj6RQ%l3;&^AsIQT5_y7u0;wn|0HmZAAbiXzZw@6(&p4jVTZ5ptHTqCQ#RuY_70k@rG8qBe_Q&4gVjy}VvP-cf>Jy}q#max2o(EhG+05?Y?e9q#&!)j7U$g0=#-Q0cl<L2xNv^%fos1j-&ty<8&;ndC<wK-Q#-#p4)Kd0`76N4+!R<8#UJ10Q0}x*!8+<c2yx6Df5G@feIu@-_S#gTl7(pnDqLst>ulD5;ct_Bl%-;Ar(N45a+4_3Cg7(syYm&@ow>Ag~DjF%r+X_LjeEZ*DU(^zE)YaLXYk4h1osPDrWr&hOQ35=GUkiZCK{4>SZjLnHsosT?v7|Y9^*}J4bXliL+4~$GpD^k%cGilkV?v=V^8H)7{pK`^OnGoOY0ys$8^>Esc=2XG3hPU>&?&SHXT+Zx*6c?rPb#WM$^dq`>^9JIGIWnILS(cm$x2}C#6Hh~r_eeYY2V#^i(DQxL&aYn!_(bTdcv$Mmo*@9m31b}nrADH3!sK(7`kF#+gx^!k5T)+^6vl;Y=3rSfZ$_2{ul72WHF{6d*Oohtx@`9j8M1=m#f?Qp&tSgXHo4cGo&ZMo-V7Uq&S0OFr6%*)__*m<`cvRoTHGNG0@uHFv|{7lyng$A$odwV@`wFXj#~3X??j3jCH!hK+d9D4DE;_So(DS6lyE!F@2W8wUNZheMrkbMNil%U*+KvF)wMM(H&q|pCX-eBcg~OnslcLf8%$UekKfzTH{DH%>^9nc;BZpOZ!-WRQ>{62<FoXmx_EPJ>$*86HTstZg)52R~M;ayoL&P-HN%e&7tsz#}$&;BvUT=se!*H@->eCEC>t%n+pFJ21u4U8m9jq;dB&Unx$6KY0EC1sc~4S+9xxD6V3c0i*yLGc9x>jg{0?a`UWYK-=fJMBbZ$355clHa+lf(d<f$#syuU4kXl_6x%7Y7;|a>GKzJrx=dS%ue^{UK19=23P(RE8&Nc)(4BOf<f~M#HldpjFB(uqsy~5n|S(6&e(jB|^ZZTh63#%?U^}bcq#7;@g7$~UG4g8+>aDR1Phi#tNyuD823erXEz%+R;PtwQbT0x9O#l;4x#Y*(!1%b)`{Tpb#xs@AIUHP$8aZ~F|i5<`^Wk=tDe%@QREy;e>^<Li0d|MqqSE4p486B!Q@HJR_p-hmc$W9qDhxlgO0X(Ad2r(!r#r^>)Lt8l+_aPwjo=P(Mkq0O~lRM~fW#EojCHna@Bg*Zbs@aaU;6vuKZDFsW)(QB}pdQ45pS#eVR8v=?7rcpyYY(sqU8?3=>Or$eRdi7f;K3Y~A$HZ(9*aPxGf9-1aAS{QOc#O!Z-4|uMM)M=W$tiI6*^ctf&L6vEl5x7>nG3V?ufusM$>&AME-)ew{Z@iiD)8VB36t*Ggbz{t(@{Kx<hONTNd{NoJ=k(J(Pix>OmAGTxmj}nDGmblsJ_;Qo>0YINl{>@NeoG104aS990W}Ag-WqzKby`#!Z0OhT}a8boOp2!;e=@XM3WOO$v(8jf1DKw3pkqtBuZDQ+dH!s{$7AAxIzbmcrIT6{H+OWOOW$NrOabgs29@djOtFT|kl`{zr;lhy*&0g;l9vxMHf!BkyQ4nr8}Wf<=T%s_3$#13}=V=VM}@z^66g1uD9Ym!>2KFJ%8?@JwGK{SFST*grE;Qxh(v_V-{CuEVUHj=d$lPlN-{MP;+hlephs^cc6|ERj_n$To5TIZOH7#R>8JwC>6GzU&idFxVl2^Hv{k9PLpv=dE7<RM9Xx!q}oT(31E_sI_P;)aWkkmdo^rb!8leGqe(DCxYaw7y^Xvf5<tc66SIt80}#R*?0YKpb4UlMsQ3SHxdNGR4C{6l7Ie9fjZ@9*1yk$dgzW1ZAQG*B4Hupo!Xml%Ubf$eS!mdZF;6;sE|n5y`Z_B;6(te2c*oM_jvyKFjJ<hCbPJ)X+dixrvh23JWLq*l(xvvQ}FX%Hr0xHBDq6|dLZAm1cBH@(~J@`5caIO_mcYo-Pz0}p0}}kuNG>l@<=eB^Y<0meJx>`-V7sQH&Sl!s}jQ;1>xNZk2NVlPZJm1%-GW?2N|jTJbQMfVVH@Qw*hFIhb;9_3yqNwH7B#VlFRCNA?|q150wEpLJ--M(7LKPY=BytYafo%(PePOJODwvnsOZ0lru3ar8RKr@-Xo-L)I1zdZ3mo|JI)M;{KyJ0Vj@V*BAEfEW(KIhXq?-&p$16pZgR53n}rN<>laj9mCV03A54vrx#^!k4!Y03`hrk8{SA+Ge52{sl6R^9+y5CS&h|3%nIXd&<NT>f5n0X`W_+(dAC$?+{!OxKMp|0>8qae?xxrl<>CoIv8a&Z+w_m}9LUgK6bs6{LlUt2143_2Bez4qBh(fz+Q16dWmR(E3g_kI)48^l<%tasiZQN@VmP0%*Ua*an5{Fw2{64AHD-oM83-say*Kt%7EH8p9dZEce<33*)vDRGW~>(J)qFnsmS$OcE!={qHs(N@#oAX^*lB>9N<+L${-cNJDuC~ZFE%u;i9W?Ob2`HxhOPc`IB8%gHWU6e@<OusP`O}M{X&f&s3G@*kpAJoP@bezF+QcC1P^xg*gWt;I*l+S=R`5AdeI1l24XBs{bBe88tqFIf^H}7X(4cRm~%2=eHA#WUAyNU9j^ulqrv?w0DK;I@Y8I7T7uIMhl>ZDr*NE2wQLtAhlj>-SS4dODa2R>W<I-jU&Rt63uC@9DUUB*3|<w=KSuZ1EH<(Yk=az_BEX>+<ZmUYClPvND_?BIqT{y9oqqyjiK!WAd_Z08JTM3}ahdvRc5J-PoaD)~Y`k8VqEkLxk5=zK5&y|o_TX){AFsj$bAXDnG5un(BxYKiJx?Bn1WHh|W-AoXG7bKeh!_V;)3B@3-iRV{nUb)^cLI_3hKSMROg;KM{xbK>?zhqJ{YaO9VhL8%`nn~~&i9SZIv&)8Ko@8O1Px03b#_hJ1ln|a0$j=jf<2+LR3woi?uyXQLTBXh-c4ALX{}wMrN_=yvuf}xVJx(NfCfuvH<VmB)Z7w?evRmh#sC~sXGIcHCPGPoP$Z2)ChbXrxKTYr!#KkfV;%ITG>HN^@}*8K`%Qgl7c!8AR53V%#oSBBNOVNU;LE99&>qQ+1Zd!8`PSk?LA@&LWeMLg`8VV5W!MB|&=8()kZLFPUYia^^{<UKxnQEQ(bV*X{Ju2Lw)O}WiaCQ^?DFXDlb4xtdD+<~5KyRX?jA3r|Bg@epxctQ6Fs3l&tl<&dT)5`0mQNaO*6%s@f2228TQ4E80eYy@l>Bn8Xt=$^I#d~d&CT|H|E(~>N6X-v45(dv(PSdLJbE|WeR3c{P_jtv$zqv1OPD6(PQ;tG^UcS2&eKe!bHO5j>D0`O{%3emf|ogfsNp2y;d%vl*ne;Fwc<N+c5nR5TXVfYfvV|l&*{I<--GqiVv|ZdktEKd6}3pqXKj(5}2G+FI5lq^Efmth!l1T2+)o9z*DH5FXu?c?wP!=JTV4RRI}<e1lAB74z?DbS?xet&=S8{XoxF>8onJ$m%Wyg+f|(E|FYs(nV8AlM++lmoh|4LN?-(gyY!Z7D=YEdJkYjI4{w=)SE`w_`#4dfJ(eK&$W|>n28!q}FHmRttzHk*?#{+Vf;;-lAb}aiwKW<zISJ~{6j}O!ZR7W}2l&ObsUA%86$pS)dsB4G!vySv<Ep~Qo7)<o%njmVzu>io12V+CgBdkY*D9zauG!0A1d7XU3s;pb0^C_#b(OXJtg@29?Kj2~Gi+N_H0<(r<j{bHKrb?~fEH;+9&=u+!c=vW6YSZR18w_};U<n%RbC<L!PorxA=)ruXUa_S%EM(;)<5Wcv@@nVNG%kQbt2qluY?vZ4!8Og;?-6((QFA#&n@u5zD)*tAkeT9ij^~I40rUF0q_klKtPr+!$Gp90cR|pK|uI19kiOBa>p?!D=1}JEHN2{b!N%0NA24c^Y>h^*PLRP9&&Mru?9b)0i;8oRVwHt959Qu8R187RtI_l9>jzflA%r$v7dkXklW>-#}B(BeznbnY}vR;-=sHI+`}<Y$mm3@<jxUKuPAP*NF0?DaOqy5hZI{-s-e0*S6zGPN*7*CT&duut|`gg#N=W(E-8q{bVoKv?tAYkPN0a42f;3R?@2UJxNTInsX9~85e@86`Bp8#7@_HJnxD7HBE@@H`BSRA4OisBHM-ian_2AvwdlhGD!2ySy`FZa&VwuQo-SM(P713-T5b@B$RF+-Q0LH=92S{=_$0lOsl%tLE*-GGASc;euuf4dzCp2XB;TyQOBoTbSc6Ic{FyN1RaWPEfxZwQs|#=Sf#<^;$HQ1XXeB|X=7ZEGzRLrOEY->D8pC~qh>HM+RdB+}5swP0CR6ks$a(Fp5+#9i2#7ln)FDDwier;2BgH5>Yp(xlXMI55J0Z_`C&47Ylk!8VvMV?#j_UkQPE%`SJstj!di{GRIPQeAjk#pd@b*sU;q59O3WSya^qgS{Kss^<XP)-~9Dy=Q=d8+EYWwYg661-4%HhnZ&(qPwb4y^Qj2Yg(Bft(j3~|L7X}FI^Ht=@0o|xsYsESGNc%Yq^&xX?yf1gxiXr#sV>O}V?S^y(rA7PvIrQ`s!20v|;YA1S@6K?X6%Ilz^?<9ycC3Nxhu9r;v6&uB6hMXW68ohT4lT$Ae!ZwUMOFG3Tdw(&6?XQT=Td?nT7vXs1L9r6yHL&SVqzv^T?NwK0lr>hy7FX&PozS-1OwUr$?yFjW`^5dY_X<q656mDLFy*+scx_O4E5>1Oy)>W`G}01ItXJ?&*{5rMBU4!@8(_Wxx9qob+F@%aq2x_nDlMWyD$#vIzzJy#Vi-p=Gj7+a(d!L30>=X6J1I4Z=`rUZ?VjpUIfnKryI}TkzdQ&@j5LjKI!1#Uy<+;OrdlPKYVxh%o(l)hsnVb;M7^l6$s!5BAv)t9&Mwb6#uIw&L0f#L3jUGekB&Mpo7wgq6j;5n#eE@pr<yDnWjK6Q)rWf2lEt@I_S6?pT>qi`_%6I}C<Upfbgdjc<;seo0-bdV*A_Me$aIs5q|K7>Eqy}$JF1*4a4EQp6Nw1U<|01F&T(Tx)b^zyuW-Lo`*9EFMmG7I5uJ@5?k<|0pJk&W`(6%kcsI%s2rLK21`2UElDod*`(jLc$_raU%NMnpX+%PvNFDf^S0-JdN;WGQz+5REsSyBkYx3Si@ks%9YP$a~;d13Y1wGY-n{gbQJbGL3j~ZVC22h-N%zv36N;*xr>d?oP8X(eNLWwH$A6BsnBut6fqqKb7OcH?7{0D&&Sff~XvdNJDIv^zl{Q5q3Ne!gpFZCkSmQ-?JWQ9tJ{R?>5N<<FgV3XGPKLLfR>bP33v{?_e6{sWO6k++Mn+evPbZK5=tqVyL^0)XBJ^mYO>CH28FW^Z+PY{ykY#-5*AVJt2ADGNa?&N3l&KfKCvt?!(Bcx)8CwAICLWaR8kfC#+F)qGmCb9UgLveNtqiB&JlB<{oMCt7_@=bKT8j+Zg3k#%hQZY8#z<v0BcI)!_^|L`!t`DF+FIy2vwjSLE8X$fC3czM-u3aQ260Jfz<1CmAnCjF5!>yR$zL8)G3vgUQcIWTsPGyXN@T3wlC6f@;J9n<zOgce0XP0;OLdIHZF<tW~LIY<qUZhX%PtAW|4{)iE@o}|mm4|K#4LgAeohpvm-SV}rpU5Y9UXS(UwrG(IgB&}l=%{WEupooaz*^kB&#>&?3*(WylY#TJe!qPp_A#U#E|QC@2}&+kG6;5CG4s8@!;c3SZ(z%HeK`5B%w9DSSzDrD#_8M@U7Ur?P>YJhZFDo}9^k%69}Zf3IhS-PM8B35*VPx6>LF?qr)855c=<1=kalAhwU|G6wfi;v-WVbCu)SejJ5B*okpi{HV*D^fgA|x>=dc}1<}ZMzM+!%#wltT(?6?1n8VXNz&?!;Ghf|_7C>kiy`?Kd?eV>Q0f+9emFCH6eVgVfap!bXjtBG62s~KQGeKY0tE&{&AqC!jYG~n$5U!vk>>j3rF-Ohsy;3#F5Yd9=;>xZoa(ChF0n~SKS_&sa%Ku}BJfLT*~=;oppFWGab;i?4OAH?-O(awGGt3;ZTTwyu(0iqIInDFvoR&*gznVO16$qG;6dW>C?*8lvN^)|`0UpW7_R{yAk>8O$kOo5!tFm)dqrjaoPFHxeNAQ@rhJR6qXXc##LE!eTZ5QNFOSqz7|j4Fk7hT7IZABS7@lK=t$D*PT9fH-0GQ1{nL1k$WV?&Hjn^*xDflP1MMQq_-*YnIqVS~4x9-~h=m3g^O1g5l!x3AF9;uuX$GMes8^*lGBaGpRU-(ARE0+L<<Iv?rIuTM}8?GWQ0=2pxOe?*5{0gM~Lg#49s=GKNn`>o5{f;eZdh6rsi~<6S5x35ZOq4H?%h4mO}Spo-qo@6(LIG@{Ajd@w5~QbF^RDcN2e#2ScN0K2PmQXL7V?AdV3@tvr-WP66<(4mKo8Wdob?#)6r${PfNH3J_|!?T){f1NUMff`@zUVH^dtjs$k|7Yaoy0ZWf+gg=8`5)Dezv0$$EI$`^XoO(O7_cC+HT?fJ>UCuz$Iaj$Bc=k0*d;b3a>*XE!KdJdEREog(aeMblpeBJae&Mcjr|$qMJ|Ulwc33}>SuSCXh*aaTBYkm2&l7@x7Y2)m6|n_$gCsccK06@1Y0t;*03WAs(0K4|G}`w+>T4LFxox{oDL~GE^^^-77a456)or+2mvYwd<>qH9zc&C1(yGVpQbX=4TSg972b0{4>Vs?9M~^n+Z=8BNvlGTHqCrBlWdWgfX9tzB3iQwQpm5m^A1`0SEu)$NYd4|<1-&&?VL1=rJh|BxF7y3nFmE3<cHRVqsw_{DSkx`f<V_h$PsgQbG5<Gh2$UPTZi1<{Ak%*uG;3>K&MitQ$en@>bKV7;7{t+X?9M8H|k{Ut@u%!BzvT^7?l7u_AK8TlgpCeKR+$PAWk7;;@a8*%yqdbY@9y0)@{cM#;nDJ=&2e}Wa)I$XpcwFqK`}j^abJ(q7!go5|Bz|NgVIWXVxUDjKu|$tadI-3LbkxRg1#wSO1<l#X^3&Gm&XrgT&^G-reQ4vsk61li;>KpXSub-y+%HpG(}Z3TR{h`<)h$#O>%G<5-#Mczr{xSuKNiP=JLU)qQxwV6vC<SkWU<ksWjjU@7vYt@S095|sn5MVie6&<sbXg1^u||Con=)Xx(uIZ3(jtsGj#^Z%zh<%VXY`FVATVlmu9lF#k(wbtG@<xC(+(L@STM3vAG?JPVe<>;#@Uki{7278J(pYf%Sx3ZxGqnot`h|Hhxot7Ppl0(h>4#;~MPZH8z$hkD9c#~}4?1)M~^$$Hz)Dh4pBNYezG$=fi?8_NgJiU_aB8LWa+b!p9$F#ITy3NxK)|pxAZ-LXoS=ifLzU|^<3rBXgiGDb@&?_{SJfZ=vXRNGoS{beFFrxf>b%--VZebJti{LS9lCHX6K)`*enJeUIs25P`;7+Q*G{!cRQ}S{S>@z8nN{tu_Z^6?G1_P%POZnfcrnck>u4b=WDE9w9Kp;;<aI2-KCqJgc3j$tx4f1x+`9!Tki~w6x?Z;a_S{Q#$4NhBv+Mk#S9enSafzB4etEOI5`Ws8}T?|&x)8df6M9~Z3rQxW}nbYGMj^^@L#g+^<(XqWHiihda@XF2l-6^~AMvrczc*ev9roYg}XZ98TeV4AJ<>Lr+IT?i9G6Cc9;C%QAq~J**04?dpyplYFq-&0@I_L#a{JujHy+~>qsKiH))u0N$vab-e;D=8PQPqIeq7(+J%N-rUgs|Rfce~i$CQ-4jj+vt$?J%0Z8p&|3V!Ga?-oDK;frdFG8W0ts1&5m@0n6G0%_94%Fx6>d_Jm~1@tn|N3R$B7kg4jYfAUJQ1V1G0RnH9PC1+KUsK7>cKtHPY-3e#oHuE<{sfa(htVy(fNDbKhaLYNY@VIfg>$Qoq#2@+Dnv4K-rCBVe7Z;4sWDUCo>=tF`pzd?Y&gz!f4BR1=L|XBB%W8?fT8CQ5{du7!2VOn;dcpP>7WD;<Mr4k+OXhnYl+L!onk(9Jw`mlC^y1#y-s~82i~(kTs<u1$+|bn}{4UfAU2^1%;I0Mzvv$I+;j@E`ap7c57O(ZL@XWjBz43gaOfJCVk-Fg>Rulq+h4BobD8~o0ZY8gqT6QFp1m8k6nBn1vY1ue603$Jp09)Q*mWzSsi7yg0W}PfV?u@Q<YD8Y88=u)>^SdIp=O2%S#u2Yt+8+RS13eN-EFax}V4uMc&&ITefxS((9?!9NhL2Oa!*X(+_P;A|_QIqL)2`A+<R5i@$D(t&m%AH^MO<a$Py~6~p7iKV6C;RVS?mNza{;`YuwN2Q3rJP*)Valtk#~T5tQx+}KBcTP!YYH$h{~&TxkgC|Qo*<9zwWWVaes8{!-9LNBO^;YbX2?TS_7XY1}6_qz{lD7vjk{RzK!SxyjbF@VTWh!ze3B_+15G5;Z6sx5#8?4T=d(GQvAf0+X!F%negVOVk8VUCflAAuZ5=E9oUvZI0XEjnys$YP!dvfR+PWTV-gH~2{+~mNMQfkW<#1p@)_A@N87hkDDSV+vR~G2ga1+%!~R^wO2FIqf&;_+-wA7?N++aca$QZgij*E@4dg_vSNjWdE(GbE%a_OhJHvOyF5$ko5ZIG4lj3Ri-u4IzJJ$Xq6@yp{MO$<$FhkQ2a?)kXR&>!|$Vof0e^#bR1^?O79k4<r(BKq)ay(8}VZe~nH<!zQZdJmRI*S|hwX+v~nF>>#g(FcOT~cU5Z-X((jpOgEabq+K*h=YYWY<Hbr7fpSWokLy@kGzq+*%8{=8#>)xDF-%W!?=UMZou@70OUGmNwwSxU2g^4D-@=E{S<I47m{=vIiqz1)SX!!P0{0kZLfzeZdA5!Or7u5Rp46j%xN#QdLga5WxGQZZ2)kR{G(BhzT!S(F(X=04-VsH}r@mg-OTtCr&6Y!r}q!cPd4NEk;l|Sf{C4kfKzdXteioYk%I^7%pQ1T{TKhP-rmDzaPeR5ax?9EmZJRY-Y56Wvd5$+KB3MbezuUnA6~|fmkMtH;}dtYvfX~gB<325+r5{|BCkjQHDqk&K!UcPIoej%JsfFKiZGQ7Xmjn8268k2>iIQ(MkkfnM7+u;7MEdO#O0DCL<Ga$nQds$<o9MW@?smR^BQ+x<KeaM|-jDTxY9-3MW69^6y;5l}e{6R1Gpe9Ul>)WlsuBw>4Um!9aE$639Qmf%y$!UUa9H399@rp#SopI3m>yh(<(H{Z&zgzZR9P#fhb=8#SFJd+kWG#N9E!F&-98IkVv|RQ0?5xQ*Ytn2+WX^q8dmn2$o8v1yz{vx^!<qA<iIsR~u8q@wqCThYa?Dbdaw0zjehWdA=8z^m5lwMaIONU*kSMxOe`PIMaJi>cy949lrofH1zh06eETX4G$INbrsHK)}))mh#JObAcxI`oWBi382nS3`a@jXc)0HM?@L7@-S~bF|mjjqY|hUm!)oZy|`=M?#OH2tX1S5ckI@dq>41t=R)+87bjuOL!mlI^$*RMEbS~20Bhcnz2M&j^;RK86m7O#N@f(<LKe~45XBv_SDST)!(_Tt*1Cp?x6pQcBpl7=)PN41&5s*hTF(T&y#?pGriQ!I%H>)NyUhC!XZTsAfKH_85!%DSzJ3gDKPMU2v5{LgTN8{0a)R9+XR>nZ&+2#gac>Z<Vxm)zvMNGMRv2>mVBGGFHR+N9oU^!p=t?gU8x@NMvm>nv=svb8?bL-HX<;{}l3il<-VBzy7Qp=nEn<h3AC`9n{RRDHq4bFsA|4@%y7*jk=4I@Mot5mcvU<Os2Bk3Cuaw$wmbC`9W!?eNkzFrqM`S3tV`|BtForagZ5hNpIiV|};_xpTL4&0R?ChU-sd{XrSkMaI20JS^r<e@e!P0riPEz1cVb%QnE1=*46bI`#ANJQELL}8wx5L)U%YIn9kAos}*GV;FE2UF+Rb#9AH)*)a$E$4=<?<3(ASG!_FQS|F{Ok}Ijpc<#01LX;q(;}>@g@6EkO?SY)4K<$$&|fPKc>3(PewZ4(BxgBFzUJcc}b|<?RnGCpAMwi$)!wcX+%xEd}5EctyiL(kli9rgM?jYQC9LtxO>5__!lpo+s1L4HTN%JoJq2`i`4i)TwWX+lb+UNXSBW+r3zwg3G?{cZq}*;D~KR#hwoFk6cGj}qA><JwgM~LroTxaAYDeRR-l}q;Ca&uD6~2X2`eBu`gPgpL$t!JVU<Dpv8(2G#IMnGU|03&u+75P<k1%&0R0L7B!=7M5cq7p+Ku>(T<-BiU5JK~ByHrbFM$Bi{R{<(`(=HVNu*U)r2<0UHc_(ICh!rToF>7l;UGw385&hO$v7zs0L8w_>@t(<AF)tF-1`%|R(8z6&3|dXy(OmGQd|vHnnL;tiPHZ1*PCiCB(pQqB=ma{eEtScdD&<#;8NDTMnAKivOq$$;HWa2fIKMh`R7)y&qId#=MQ&a1Q-1Jr=~o9j7es?7WS5qJr~V794{<~1V0}jp{Ql47QYdq?`Vn^^B3=!ftZsXpN9W^x_oxujk{6PwkV^Ox@ja45VS4r@^WmHUlz(EB);So!~aaDJ(LxO0lENn2n{D8g-T=;#CvuhWaz!$=mKtxG6|BFB}Y~?$c;0@HMBYz%tY=Pdvn<2teBh0MvRvsq<}i>dKzs^eLiROaA9Cx)a38el$K95Ujt|rk7qBrUv^V&ZF@4Rr8A)XXtsLn;`~uRT?q>FSPE^#QAZQ47OactOO%KVdyCj(%xPkf(u}9L6XJ{`LrEdhn3LF>|NCxS(`weQx>hCli`$|MO8jj%;(0lzaHAAmp&ga5`H1$_FN!(1q&`Re_0vx!dRi@Q<#L!J79lEISHf9t$bXpsJKdWD7QnnWtC&Pzu(9bKm)+0SO21Mt;V3A$Q(v>xYrGsF;R&yjd4T29x8})+#-%4t!$hS2C?wWBnV9P%02Q&<5g}k;I>-icHz~=$NKSewfo}w_g;gSM0O!Wmew{`~1}Q29Ws0uLnUYsHdv}UZTFz%dr-I-b=Ex$Fyb7V)_OE5wBCUv;>aMaP-&PDZt|5S+q{TN0m6GScS&WBS_Z9U5pOZf=F&bAW>Z3fG4P@YB%G}eQpeXSjTXpD*V_e3P1=`4=UMQ&Gqj|cHNa+ncjw-%aL#;SSAzuE4I?0$kVr=9@Xr>s`nhO^-H(7I9>*pN%tmt#HV*Yv>o!4jp#$BH`zdxBW{{AFYey2orWJ6-gRVQQ6P4pltC4>jNL7YTn^C9JMNq2YY><b*co^-Z%8Zli2J{FO*U@LmV<{&A}9SsmCwmCOu+wI!tSa;NzYmHU6BvTY7$8$>R97PHP7Et6wHT+0}QkcDkrR|G4<#?2=D^<x!%g?RM&QnvEk)M`dpNR6yZFMiELTff@{UrlPBN(woLh-_oKlA{s>Tc=ZNIrHsVa0yz^r)~icUhr9uNbA0DVNUimuMYU_LgV$Ked;J^~OaUe@>b^Ftcx|Aghx-x8kp9XjTfqvDO4F1?TFNr(mf+Oa=QkkAmao=Hz_Zj87LJDvHJP*x=>U5;8TCc5nfj#}EGrnl&5}lx#VElRSkH(y--4g5cj$`CZT<CejsR#Iky=j$J?Tn@^eh!*&g3EhuvDN0mw$s~K>f6WG|o0!~VB|0EFO;+5Psr0dm5j-y$NE@x=wmIck5!xD!u<xS^|I^VK;Kou65Kxsv#dF{N%LO>VPn(H6jsJ+<B4^@LJ<dB#;xJ99Z9DZAzjd305qm>Zl<sq0<55>}l;G{+bazJF2^uq^~5Z=jUO1coS1RtG7D6%aFk#Sz6nbnVng2NG8Ze^I3WWVwsiz6jFDpwg5S+YTSk_~{#_I%`0o5?~ZN3z0gviVqxw9<(M$tklUJw;auPf##w5d-MXVcTV0NrDK2x7F^WNE$_EF`heWD)k}Qhh$1<cR8uX)r<+iT#zZ6{n9d`H4B7dc-u=4MmBkyluf_+=fM<$t9xo3>$V!(sJQHN4)?+_r8v?P0fL~+E3|~9V(2&I%A<Z{CdpJ?0_7(p2PM|};|l&-xqz1CTsBx<RuxfBi7Sq@^Ckw9f+l1UDE0hfdJ%>f_;wQj`jQ6-box}(&^%26)Jmn;hHn$qcA6P2BFTw-9RY(%x;#NyD8V46mbN>~XcV-b^Z+<vm-6cwr20xo0De@Q#j`{&=eS=_<C74x4GE7jo<vS^A^VT9#Juv~bmJ$3B@7~b+P<x>02^<ZlmL#o*dFO}E5slrU&tUm`Z}uxzK!8>oA>rMI|wwg%#F`ysZ!S)9))yFKvg*4;7W*X^87X_km)qN54tC#aIBw(`w~RwF!uPY&1-eupP<T#4x|CyQq>8wEK};h?S@(wK5VG@Xf~1@W3g~$w(-zMq3wA>!|-&m5|^);L?d?}x4JGl^uim+Lb1-6TbjyXh7m&E39-m#JK&seK>*#|;}%;I#<rF=Xw3WO8MLB{KiPf!Fr)@_e625!3=_{{%_|^>d=|7%LE2i=_%bQROWMGQDW_aNM-#8Uw29}&+m0p;>1t~=f)?GN7E(5<9b8hG`{8xd$gQMjFE{O+i`_%<Tq1(T4Rv0eGt@SY#Z53`x=quYV6bda3RtTECnj;pZR_1YiVE<_9v~6gPsp?d#}e1ZNA<5RKkcjt)n4YJg(x{gtWdri$HHnnBgsq$LBK0xe=-T7n@XwIs{iGexOAr|0P8@n-F7dr=K`A;UP?q{t<{y1S?qH#HcfR}6%E6d5%HEb1Ks32FJP{_KGdMEMsV~@%g{TW$2_X*saaonc%VYc2w@cbk@)gCGKCD~3)-NaMUe8)DP&i9pJUYnABmEYg_FercR`Q&1l{4WLzOIBY@d0@){s0onv!_xROn5)K`}qGoG7O1325M&D*fGhO@p8ft^U1tB{I6mkF<FA%#(N25;ELvkFzvGxbG4bTIn9W<5iWJY*^)$2bkOl@s$+1e0&QY_V{XK+KNF-R~$GWj@f`AleMgvY$}E@X@@5TdK;BYKQ63Fo;(eVC#xD^h;q;e#T6eRPECqgf{{BCg<{{>>SJ&PU8ia?Q5lPo4vLF*A|9YVkeV(eg)dh9V$FOb&zCd)z<>z3tUe`^W1N6Gva!*Q7tM^sN57CMWCz7L3J8;kEK{4M4yzym+)!b~8BXmga*c}OVG<TvBfmdswv3k?c?Hg2BaM3vRXKuTG8sZy!z0&-;IJ^9PNG_x>+Ur!N6q6|ys0VZTc#RX7=l7fC8Vw1EY<7~&tJACGHZb^OS1-IoxCiw;zjUaW3>^!fnk23DbMTeM#KmCGTR%}tyFV#^rM@iXmu@%R+CaV_GP;2aKp(4f0kGL`+CQ#U%AtTX)b8Jpv42aS8lSdVi8u=c%70gPt{9NJrx8d*R$*l)&u>OX9iMZW}aw9UWsafSTDs^?1`5wBia|@@k;Si_8AVLgED%i4J<Vw3zn=|G?K(vBa1%au!gg^yFs@%t;7HR4<;i;3eRu^`YTezEp#Tt@xv5@zM#<1U!G`&wo!Rj+z-3h?=|;YyB05(r_J^pysMY2ccXRsZ+}XbC-Fs;-3jRi*B%&Qj(SGb-OqHj?XX6xB8H3k=IhEaXup7%AygIMK%opbNF51T9-vIP$I+$jv-Adx2AMr%N6_aAERPe@Cd@d&#i-dgXi}!gf1^5{TbsVfuEZjJs&z$^UQX0Oq0I`=y6n^ma~8)$I+ZpqV`0iqw5@Oq(JmM`sA`XQAbXbNsuLC$oSPf=;qZ837?NOA5}*@204XQv)&<!Xg?7$}h_!joSE%eDI6_MV;&Ww&jcv`nlbie5jbbZ5mxKtK-B10bKrN;u71>sZwBKn-!{yc3nt=wk*Rxg0k=`xSk83f-5WE0m{a92uW2~J?BYR)LTQv(OYjSETw|m&PtIo<GtmHf5$N|0}OXJcq{aLdbp|!4g3^!T1I`A4ng-JSSS>p&cxd#~X&Ii7_1T@1=5i;YNAYEzlW8t3Klf>bXnq7&5E0C*FqeAY03xl9tjyL1t0P#ph^i|QYpHRlN;OBq@_VwE_VSzoCB65`n7+nKCIX+-n^X@!B25?a`Nv)FYYdg-xJkU0dpqCGgs9^4puL?K;(bES;gPKA)CbiiL;a5)K!ivW&Y;Kakm!0<i;%Y4}*NK5ngi5(lJH}0|a#yq5S<A4e??LazfyrYJh6WnYOM}1Iapxy0iTL4;6w9+Hou-6`KJ0shLyjC(T=)}ikNjt~3MM|Zj5|7%Nr}YS4S<>GmuuuPp5#PZEd3VYY(wW0z}{%<0XR~TQ-Ubw8ee`KH~Gzh5uD>HTp@)A%n+84{3wBn+I~SlIg-NVWVmHTpLPD@OR$oSBfUX2pGL$`CBrB#{<U`LdCCNa;j-_%(`Nxu!pW0U0V%w}2<3~cV}FK!EW}jRB7h99)UQGmZbpx`806r`+8`gdCy>sMqJ)88#@gbetyusF`#v+<4#U~(JwMH`;n1auGNg<}etNxZ<v!GQXpBa`pogXHm^Cdttx=w|UoKayr7<wz5yBMr*UZZ~svk`&NtKW+BYvsQ?w8}>E?Bzc6-*>3ZjP+q6mbX7PG~6uUSV$?_}PgC4D&{S0PeC2!*40zbseOp)+Y3;ziGcC4=TU>bQYK(<Th^qFoRQ2q~@6gCe6GgndY6j*5_Qn(w773QZ{ezBq#vWu^8xblB$fvl>6Cz9MCW$R%KpRWqsGSnVFH>5zAYzFP~%4X-RV(Fq=n^Tr-^`ziN~{^~rT+TkpBAWw;V1t7N@S1V{Wb5ci!XXMb2xy!A;iU6(t88HY2bD2!`tQ)gEkkDxhskqx-G^i1i>aPTga0}#aZPuAXdex3GRKDM*6DLeJsoH>VNyOsrnK21!Tkx`ghVA9X3Tjb(Z`FCn}4K@qNVq%H(D9GbfXERx|v!*2M-zrtOa7KrLY}J(0OgwGYA;GEfWvy;G=j-OJ=`EWtc)3}{3>x8l`33%*#9bn5&|3+^nn03MqU>g65B8iXrEhBt;dd<}CqR|~uRwV%I_x3`aTu3$3)ebBniJ7Y!+(7Z%r29ayl=2M+4igj#|Leeb;;WBje%lGELUA)Q>0>!TmEekAF7=r)dRF~G*sWXr}h3-W^V@I>;jO*M{9{!<K25yajd>MHQLLo#=xe6&J0;%=U|a#H6JYv>kxzOWd*V#vpyz(li>=o@pFmV9pg=N%7}Rwpsaqd^asA|fUWWKu$q!pr;;*Km=Hm51#At|ywx--3G4<?dMmH9#}^Nv06#{Se$5Q7splM)Q6Q_2<mQ|~4hQPcHSnV;$svSMzlfonH>#*Vf9v7zalJ`Aj`Czeo60(`KLDb)J8w|E_!L{9lZ+F0JfeY#^@^Hx|87p^ITw#JRSE^qGw=Id3L?lAxpwmAz&Q;-ryXFb6J7%l6Ps{j{)tsVRvBPxo!L=~YY@LZEyQSB2lgy9r4ZYZxelM6;;lT8*|4KFDpOVfrU~|ZXKR_t3wJS5VT?Cq=j5_bJuuTQ7@u_&g|<r82epuMFK2W)f6JzT_#lE9H7fz3pA&_I<c&r<kp9Ka&O~@0s5k5L@dLW<kL2s$@u3#9?9<J{?;Zv=64`~J{`n`ZkOshjn5qBv`M#y2@CCHp2^IV-6B4G20+)5N8CSqR29KD%Tz{?o$pu@9(e5O;jKMx40<b~A!lQpvx`vM)Bpd|hDF6E(I@VwTq9@wGFl_HMFNJ}fZV$S(6p8c}Y&U8mz&y1%+1IYcIs%PxXl)mTP7gA7CEGgT-#%m0R^)Qq7{BvbnO$N?d^=pto-8;!H#Y968jK0thd!)D*QmtNjG<@Pt1Pm2KP780f(VY*fiqD<Y8hsDlJ(d^e9t`4T}IL0g^V+nkb7ltX=<Y_f(Kiba%-R_4&ju0s&OCVNaY&Y^Gg1eXWi03j>-KYeo#+Eclm%Pp;<xig0=ljm!^)%G+ZeAN7{f9rMx^W`=6->N$zLH`${1FmM?{ANX5W~Yylye;rm(`#If@wN!L=MOFICGK+a7^c(BngZoW7$_>!F)?F5TPQy9+2mB9u~6bG6|$d;;N8JC)Dd9(zK@_1IW56lh1CC9=;IjQi)3`gW8{F<!mKt41v#hG3^$SfGYSEqb8SVmsRLxHzs(Ww91>Q5jc;81QHRSiW{Dwbi#n4>#eGZrBm!!Pb<WII@7IB_&8&y2AlVOpMnV$GBI(Tq0pl*oJK?F#?GJoOi(Y}Vxw`$<1;r>wuCDV10SE11js5JnTcX96WfyQR7~lLjHUFqG&J00#~$adC5JGP~S!GNB^Zd~3aSU7ne9<;TefO1D5|BO9OR>UE((<)|DNg`<AkOD<reHctfueZaFLi*V72G~i5XH7#N=r;!3^h>0@D9>-)mpdjE({njN&URECWAtD#G@LvY@Vyw$lxN;?ojIR{D%$q5m+)VF{NAhT$KXM9TE`x?L{YuWgi(I4bNKSGXM0cRVw?`xd9gln9dMi9wn?7<?Z9PCp@y+bncbyU4v8UNFp`!qRsG!r@WoiaX+m8q~6h{LR100nnkz!RkVx;yQ;So!4p$|K?taSf)GyO~eYIE|)9d<j1+Be7=t#ZH%>F$0#I{kM?iFdZ3995eMuj^Vk{Z}%Y7WYz?5@T^V-`>NN0z!!H&UY&@RUQ524CgPZIuc}%^zV7!7u-c540n@@t&C{2F=UjIS2RA*pxgUmWhsC*r<4zfF4`hT6=dGs8y6zdRw}knWhPI&j^{Y=|J__6?_fk$@e}`-i56iK+b(0%@Qed~xg>z}E>@qEcGR0~RJmhxOE+IOhA>2FQ6R~B6|f@g(rnZY7+lsd^pnCentUSLfl!PV`u$+b4Xcn-i~lZN1IN&^nxPy`_!Tvy(Yy;WV&vWvt0;4M@G(*SjlE23u_WDCz5a+hAIvbX3PT)bVI)NmSCYX^>_qQ4t|aXegi^b9-}rf@y_)z26>LK=s$}p+%qGsf_ba2ggFIRSi<7_pw+{kE+7aVQ!3@PytN3(z!)&R(k=Kl1R~86a$sv>xINyECqafI`6$L2<5REObZFqRi_U{FVa2zBk@br=x&pN4mXbA}tgDBK&$W5@q-1GDh<p)|agPvcAdA&%1ONfRZQEfwc34HTSEX_UE$~_D~o8SeF-7B}>Dsw-f)iF;LFvZcqK!vRw%Y-|di%_0D)-;RqL{1tTcV_}5kO}s<to7E0P8`;uPK%JWk``^I*l@GRNwo&=r!C4S=Y@S>e)(4cJC7$V_@!F}waI9A2Jm&-$3g_1Atw3|^?)Inx^N8L0MZ2%yYH8s!^H7CzsG}N0#;R-y6#dZecU&%9W)NEgXY>PKps^%8ERCzkXAyqQ&fPV_T0AzpWl-E)Ux#qgA+!E<#HroLj+u0&*S7_mRRi5lZZld6X6{dS{V%K`1>;OcSr7bP~6W`TDxF-*e!iHcu7;5!G%N|yFg;gKxA-<C&zIf$fZG}h(X=ZB~r80sHJ@ZG3`9&<st1pazq<ixp}6Q=!Es}s-4~FuKX?5ik9|1XVRTPua_6DoHBnTf6u78Fu&V)-qNRiXkJOXb>s)9QF?PGf2R78&Fi#;_?5sI?0BNu+FzaWJ<of^!NUlR_V}VNI!dk!7}UznMJzZLSfz72Bk_sH2#RvKXP*0eu|d%V*|+=Rgt`y0R&OxfERTrgCmuZdkc`|n2pW{W1uf{g4PRok@(&+rHH1-VDQ#r@Go(sur$bD%ln;&V1M~ztn95pTVCW<PdaCig%a|*wA;>q3)QlV(XRk5XYewRv@Ngu2o<lT_u~mn1T+mId+Yx2Qdr?qjyYy!RjU>9<0d{arw*xYBd{qLd?4meem-D~vyh!Ma9v?{J29G5><5$rAw*0*xaUu0FR}p>MTF_(T8g$4Yd0iKk#)6V$CsQAi&pE5P|1Ihgla}w<5iG_v)ES&81wDkB=aQq6q;}3LSn@k`ygpgw#POHMm^N|M$OFei{5oEd2m!t$QTO54o{@UF<H%vO`sy%4ZDRt~xeZVJz^(;r`b5x~?Prj?xc=ev%BvtSihj49)(3B2$1|Z0(hgHxv=$JDD-0qhc<C!8Zcpb90tbz_(fcWnV#5|BPfkHq&!E|XK#gXuJG7QrnTQ5z?4ZXM_B^oR^TfFB5C#t}PN$g2RR~t=SyJXq=6q!$;;I-Bv`7t-v?MH5>0gFX(7vack#|-A8_Elk@#XN8mp$&-yT3?vw$y15-_r^~^<Wx9Sjc}awP&ZBA~kDS2d%TUQvye^{1xFML6SVPM{oCBT^#2`l{o?eVTQDi$F^%>2nD3zFxVvYCw-E=6a!>dpmk8rsk$>rUId|pkW0a4FC;DE;Zyocx;lq`f6sAh2wjLUa5#e}<}LL5*l4DovH2D|CUa7N7=b1&N5KRc7_i#v#SNQmp4JK})087yVI9Zk&MXCWHApG&wn1h8hhqcC%u^Y^h&Awe$K24-WO<1HX0}tAOIw_&I#;VFBEA{*vD1ha0QonVz&yU?%UK<d^x7#bmRn0WZ0=|%PjGOJV#XDRz+ke^VkK;mS5pBf_>c`fwyYR4mA^A?+y=ZKWVPZiO9x|=ev(o6;GNDK$1cC7l$JQjenTG;T=Yjvkt6)r0&wGIWy!RD*Fi`V5(AD4sM{NpWiQBNaDvG`V#&F!F1Hoti!**7p{#xHW-<=@^bFVZanf9_bjjG8ca|Zr+3=MrbrNa573#^YH&dx<aCjA;(!w}fKGU%N#Q`8tN)rY#1lY5S<A#Xb;wenro#g!pQn(PAgF#R{QdzWXxpVkJt2%S!wGFbtt(r$sz|9e?t)>`nx;jT&*0API)rm+>+Z<*erOVb^k?W@;JCiy~W!(sD;I72l;JXrg<~pOfA>bZyhqvJl;rxx4`gu|=5u*cWSC?y%dKWeWqK+i=TIi+}m__NmV2z-iLFr!Lb(=Tk9~;uIUYq?S_)w#K+C&w(H&P<sIx0x9^XHK3bV_%Zt0nciuw%ci_sbAF)tr~9e|JD%QA5(nx+i-(SSXE2?X|ePrCa4k)`3O&ADK)YzYz~e9jq%uH$=jo?ajzFL=JPJ=f>!~kv@Gw|C4^I;5O5E#}3j{Zo?Y<Aq04W>k+fze43~Eh_4w|<^M+j?Ce?ZVBh)1-00PRnR=8kpsL6fiZ@&-L4V;>cnT<%y>$tFZ6B=Fo~e5a`j^EseN<1!jBD_NQ{I&;vmyWtqFzTTU8ekf7(c$Un{qwvwui-XPU5*oIVVQ=uZkD2KJ7HApa%EN)dTzj#PChg3&ISdLh2Ix%_UR&!ey7j$||$U#?oHip|E5Or?6PS>&U{D{&0mj&luCR%HLUFacOXiLNAvA((6=NxsHPql;SFwLOH%NNQ8QklAb`J<1E230x2E#_aDYqQ=o*u(VB@Pc+&IDR}%t|aWiQNy>mL@A9OYO*lj?dE$mjsBAKH(mm6!u^%9cmq-O2b$>2~GdI|dn786uYDC>nr<S4j1$Yah!JS3hKT<OKPLuxS<oucw1;-qAYf*;ehn{z;tri*}bbBgKpIhZtUHkmpN?^w`<mX-nfwcv4Lz+^lD6>i`V0A-<mm%hQ2O{eMdb^)8xD}5pTzWD_PrDSh2U8PVa)Io`yky&zWP=@W+p~Wn$)4AA^kruF>g0>W%Y)CNBW89AlSd}4&85L9LbgISL8bBaf6?7lbEH(>5+u0pMa=|3$NMe60^3jqb3iFffSlfhJRjpy|*7HT3>~!f-qjovF@xiC*_Yx5rjCC#dFR5`;98HH8(DzB1&5a`&U69K%wtjc~XnHV>D#OpoP(CUcgsS9^90TI0M5=2GPp$cyk-U-hV;7?(_>I6ce9Z)R-BnvOHWR_Z+yy0qnmdV$l#oJQPA<UG{Cl6A;r&-pawaKJQ0}4@_gvPn$f=KLHZY%X)SL)*)%Bwztw2%Tnk737k6wWg-QAE7{sHo=ND^asl)2DXUBgL?z$e~FW5hj;t-a#xQlPx{t??n{cTSAw+n*6W^AS9$DmINg4uqm(5JrO(N@+{dU)m%y1M1j%2Z{-hD^Rj?qL*UXiJdVrtx1@~%TMiEPAPH`G4r2+{z3A(bc4fy+b)newAqTUsp7+uh}2FPDb^lCqK1(;H&x@G9aMJk8C4uj);Zj8K3!gz;G5$%3qlN{e4%1fEaZvQU?4ibBZ8?p6fo<W9y)bFQ9UptQEn^fXFf1hfSsBG*wGSqAH0~Vr*HvvO~yTq#3N`Y+@*JBg3$qE4Xq4}XBbs2oyn-eeGYD_mjldkNoO|P8&j4>t+M>yQ!$B~%{mG>ijEWGXotZm)KAQkom4FoENyoh*ZLg=x*xE3*B&$~e9>ziMc&l0PGxF=Nmv(SbGXa+OJgaqnP7o8Dg*ftxTH!6vJU@NFeztJu3EqCEYA{AU|cFlP$na&(}bntO6!6aceaeh*^_q5;=Ce%ZdHC#ds&R=lu+$&DNR(MN|!=8?$U<s38!#|2|yjRbx_VR)z_h0Nl#v6m~Sz~n!p7RGEsB@wHAdlhf4j9qRpJ@7{N0r%qd2t{TgMpi!p{*_yl+hoL3ylJuvC!2Q+~!>brK30@pf7W|l}+t9T6A8a%T0ALA6E4xm(w1}9mm#LycI31A;mHv!<_H~>MJWU?eXR^!6k+YY<&D{?EE%(<$7P3}$0`XRHfabEPEBcT&+YZ{IM`jEI3TMcXX+#+B~-J;{KoB>p}s;zt0M&-8jz@HvUkT)EFvU@@e>2LZ-VpvaVG{wc+e^NsrC?%FqN=%1RN@c^h87^SPGtJBYq)};@j~SFQ!9#qZ;X%^$_-Gdgg#&`V+KTZPN#QtWuJQH`qcZk5GK6i_f2=1ea0hu;qoAjudz`QhlOD>*r<ywOp6H%mFz<@LjJp<FY-9}va%lClDEE1)ayVQNXf;JHGL_VoK^|aypUE@+EA*JjFbf8P`PC~p27*_|H<+&1u&lNCDmMi^c~CNU@{>{HmI{_>g}1Wyse4*26kjBsHze?vu(XCL?D&J3Ew{Blyd#=(USLmz-rcL`GG!c&vAA~Z4Lc(>&i#V!LZugFw<g51>lI75GA8lG$Vv)yOcysyF>l-|L2^w#DSALN%a=G~mo!<HQC8mN`;~o}d8C3{7*mpdWR>|!9!H@@%8-D00e3c}S3hf1UO5n*0rRZ8sDKhkEoG8r$n~21E!CibC+36@O20p)S26B-wF#32VCW@P<(c)7B#-(1pp(co*^$3QSBoQsN^ew@oW8rZ|LxCbIII|@9Q$#oZ!)scB}<waE1_?g7>aD6Mc&?#<qk0*C~$Aa>*)SOuSWaX<DZyOOGL4;r{ShUZd%;+JPLNYns^3e%It=?`p!sK=t^3}9>$BlS3ifxs-YVTNd=aK&YlYP9&gb7%W+Q{;G{WWx0ph6v-ypen9)0)5@y{KW{;3FfxpBCI#(zAy#`bo9kADL$lqrj1O<x2)ZeQ{2tg2sKm4ZiLF9Qpr=A|Oh%ZzENm(H-VE>_;8^Q}^#OQ|+I4+YJmu+`y;I*LGylm9y=NpFCw&hH=F}#d)^SaJf)9wXrHM6m7QD;??zVmGW1vFYx3I7BLDg4r6(Fax2&>Uw2C`dnAmh|mJ<wt%y>3{nCs1;qD81z0Cfcfgce;s0-!>&L3tY2gK@W|^Ej9b2W9KT@;EdWC$-^HFDSD~@jIL~FWVw)4-MMTK7$pBDZ$7?8>o*%m0ltiksyRp{n*#39jPdL}ot_OSOu_j0?pn8UV0K-MK9AA3*3DL+BK+|sS9jGp;eeKfc8@R-jQLb(Tej1&Zo?7>AatOYjJbk9y&N@3_a-%O`0?w4`CazgtOpQJK7%CBnPSc8>FEtg}#VYoi!pG3P7MwhRs&I9o&V^2iMt9g0m@p$_+y5q5;gvWA!ja`eyi)I@#?M3sE(6*PAcwTs*=xt*iZI&1B}f~omQA@fwwvm-c6xeiq&qZTL>7ugjd5O}szSMTK(VB)bU-&jfWowKMx|(G%k9G^u)p)pmdvfRqt8`7e@|Y<u??e1V0TFO34O!oJ$d4gh;9M<^evoRuIpMR(WZn7GqnFks3AggIdD5Pkln#iVfMzG$MBB<Fu%~!sEl&9wA(W(XbP5c7BzOdwQ0R5qVx^Pjws;0W1XkbG;MjBt&_buVaw2^sBC@x;v`9k<gH{QP2(Mu$Za`=5l6E&v3igjlB+9)?HSyJ0(9@?n9VkMI7CaeQ#Ya%HV%1b<~nD%?CQ1jWwaKyW`pat;HXBPk|AG|KcH1B_&~u8K4NwOA`>XtVl2mTUR;vIv}3+j5l&1v*_}Z96Oc&-1Tcs!Px35P1s4c2Yq}A{hl4>9r!pZKb`oY)7KR{>_bY{i6)5ZW{x+i;;Wu@5#u*xr`6^;xj(i8*7~-q*??_06D!u!`A_u5@9(p6s5n_;X+S1ySBLG&94x>Hw``0JSVuXY_=`3)Zi9aBpK3mVuo*yS#Nw(jV28PD`cXFKdDHU56&<*h<H@i2sO3gCY&9(0b2Kczeq(N@UqS}L`{gS3;`9~co>IpbqZ0(LOS%@#p@5aYs0iGQ3quXudDITLy>R{43F&>}VorE34Jc|o9-j5oC-HX6NkD`=39#yJ5M}W?xET=8rxvg}33gs;bN3MdxDjV$qbQCpo6Y|3)Q&O_c_kcsSy~S9gXD|-LS2O9#u;K9mSFNLa+TkN;F^WXy1YV{Hwce`-djk7QLfSQj@YhLwHAc9WCgw3<PJuSiTqb)r{wTiQauULKha1tnupnj#b*RNg77e;XnhnCs-+Is?MOj2yC=<7Ihhm!4^q0|GUs(2OX}FlrNH-a9e;wXHW$uz*C$hn6)XbjtAiu1^W`A}HH(38SOQiGkW`Af|#|XPgkn;Khf=Y8F+5#yFKA2*DX{84MQKIf}QLEZxYIiAIr$Cr7doC@a5Y?0#vm@cqQw05U2owP4Ox+x72WjpSUNiB=Pn0=By1tytvjVy#GwQ0M$gbQ8%?bZoxMzh2?Ds=)H34B1MSXl{hjvq2opmy1o-z<cSJm{7QjOB%nX@4(>2eEo|6IMeFXXV(r-aAp6Pr>R6f7&;F{g|;X3{WSpzxs9mjNOzNX8{#jjR{Dj2erAWPWwDjjruwnr#_mRyh=gj%fkK`w2)NG)ANB(gqZ-7}q%gG0$d@k|qjvOzQ?)@s~PCHApdWTqrKu%M?ZB|HuzYhu8;od~=bk+M7jS{yl-pFt|K9)f<uK;3IV`-`dpdfaa}8jX(sHw-m#*j<neY20lKvdnSuTms!{AcLM`DyHl%jjmlY@O(^X@v7%HFL>|2nnly5D0N%#RLfc2rD>SWrry<f_fmzrj!oWz|9)zlp{PXOb)~E@r_m{%FWx6j>4KXN1`StKQUXb({N@6zANW5xRz|e*~22ez2Ly^8`?QjKIb%lFFp<DG$PzQp?afX4gguEPOkO4+jZ=U3`xJx(^a^0k$Sj+JiX0g%Y5%RU!$e{j7cIf6X5G%BSJuuj;Qm*vqcglXPN#V2Rxqe_M8*nnMz(DHWHJ`RX4}sXM(=awYtcT&yJpii3^Cbm%^hKJJnR9rrf^!AQW24J)@N%!G3c1s&tK>RF`*qNf*m3{AYHx)8JqCcg7{nYL*hTUZezf^8rKX6)?T81*xH4Sby$aL&b~(AF>UAa)8D|x68tRb#7^uG_`gxxam0iIh--WVd7BqtTKMYo{>PX=dY6Mg|R}-9)wDf#=MaI-|??}@F<?M;3yXYZ+oHY>-co%lvErmgC7`i|Z$Ot_&B^XSv%796ks((N?f-aXmQ8j0Wx#90)cUIaaJq60`mC)#u2yPS=LZ8r(FvN3}^?Ft@yhOK9JEstb0_d3*ucelPQ6WFCCyyX3VBluQpLuVr$nLXp-el*^IDq+@gtolIPW!>kQW-0E3J(%Nl0LU^u;Nz(t-?t(7zoY@mGEm^K?eGY0N*Ff3^#nPcE5Th@vGo?-7y?o`OmQjz;~CMOu`z0kfT;};&KD;A4Rm976Q~Yq^kalH2pT{>%L{txJnQDog-I-CDE4Atojcq-O2(cc0p-k#Jee005RJt=SL_v+iO5!xbz)MOVQuu(!xllbh0PmyeRse2FRt&^gA!a_;P=$pmHQGmcD^BH0pc!lnkfi@A^!UV7n>IZ$D?Z1D_-OPR?uulPkduyt$DFi>}16cBfKTKvxpP3bIG8$pd8UrHS(pi?*oerEfQ%*11VCMga7%dwh2zL$-GlE_C5XlC{E5N;&_H`=Q+e$(xtmLP%UdnR!n0-d7*7t7VAq;$)%`2_q{q+W_yYcVs(WzC%f&m7krO)_?JqsjnZH*1tM94h31|17&BCp?Xxc-Brln2M7ZeveY}c=4rBV+3uO-!;Ua>;e~RtqfWqHlwO957KRaWnY1#+4=_~q)Ab&UDKzoofK1kfi`3^$1(n21aH5t~%-jXRu4zV%&%x$%oc3G6(|!vFN@V5U)BzhG?g8S;L-=KOma!!btw)}~K>WisV^<V<1}5V)VCy2z$izH(VhIbt$<3VgSGEjFMttae+yio#tWfGz;F(KXErih=@zjFcU^V^#n7)Pxa8eCP>&vk-tS^hpT7m8&yH;?uT%cmR<J2p-<6XGHn1NHRK3GntuBm>k@KeQ>hxj$#cQdbef~D)_CONPh^261kikE@z014*@j#K~=&=FU+FLLU+z{G_DONs%wN%c+(Z9&n#=S!ERiDZ2Ll})m3C0BB;K*~EunW+V7L(^c^3?qd=p(-MEd@8@4ZfC?m$WUBCe~2zlB-CR7a03py1?}4t71Jo=rjBW`y()>?g61{yL|q!I;#mEE*uj)lTs+YHRJc0LFyX%7(ugnjiZh|BzOQp$x&E){2(M12vQW2@gvJc;4<&U4_$%a_!E1LII}}l7O~s3FWz>lvIbbrD03+N##b?iSaSOt!YNzV6P=IQm+j-N<V7vOD=N=}AKws7>CctjzZ&FOeF=!F98H`jDY<=HjN|+zPtf?gFg7}AN$V(PXqbx24;Jpck;YhU6vG>|#8g&(*MA`Huwk`g^<*B!?j9j$bHoh@gy=#{2A(1s#Lm7JqVNg$C-=Ru~)S^oOIMs0>YNEc>;`8#p_+#RSK=_Gv8JWx-z-?Y7ONhK`ot6LO(E1I<$aN5T%9qXW1CuM<#wvVEfVJbGH(IWRtM}q5&=J2jG$j5O(+ds33EC&{%?M6FHJW6qLa!W1Y|5;{mn5E~iV%|oOn4SqzM`fc()^5>n^n_c_P!L@l+OBidIGA%oq8f?rbzxM3VRR+6~5#h1WyG0>9mf2m$a+A0e6Nv@$n{859g?tzN`~{Bz4s@Cc^Bmo8_2cb-!C_jO&`$d9t+To~obw3Kp>DX5O2~!PAZH0cXcXaChuVc*r0jRTMZh2YNI!EM&x=&P!ojN_m}B$%q6Z&31H*K_hj+lv-<mLt!S+aR8z{SS3}$52e{O5c1=kPrk1+&GXP3$Wr7gCv&KfVKAb2DX<<um1u)4OyflkRDE>&FS-8>m(btE`-wwlIE9z}k8;+;&%<`))&KsZ4U?w#zx;tjO`|bkZ}bX)F|3if!m9x{GoU0Bnom=A^4dZGB~8lMAM$8fXy5<(3T0FF;2~KMZ5lwY)DDU@o$?lbr=iilZODgwDBq$e{n8!dE?78eODIGHvC^0sZ40Fr(lR)tY;96}3GE-U_N@5>7b!;}Nf5Pqjx<ae-G0XI{GgYFj+Ia+Od7eY=4AVh>7m%3xe$fneHae&SHeW)B!xR*VL1k$+t8ca*me#k_iFDzYb~h0<<+RFkw@d?#=_+BmiQ5kKv6P7V0d@3?<1T6u!P(7EEKF)*u><ha7cxtpO7Yi>XkSG5u<RcWzjBlUmo}wWbz;7+vWADSSlPZ1>)_2AxY5Sz-4#^CSAX)-g<ZmQpn#+Ps$4?5$w8$P$jiEp`56-l4=#J4d82F0Zwg`b-CjGSW9n17x0^vBoPO~wZwR^OEI{(xBWZP;c#$XiP&l!r@Of;l{GUoaB_T2YQOWUw*6DRm<l)v=scEySBKUL^b1qiE^{3IksK$~(0rXKU2Xp|nm#ea+`>tbhAo@qg;KzHt;e&D%ivyuR(i|x^|hUBjabVbRDz%6p5}A-pJK_)MqF8-bpXt2H9}+Jjcsklgczr`bX(W&_32vChx5ix_h0n$Mrv9RR&Uf>edLE{rP1M1ZcwDRhufivh>PvmM>5t49UWK?IJTxQ?JR~0wbc>nEYyxRS0MF$n6N?L!MM8^8iJzPNZJ5vmQ6c}>?G^WAsu5y7!qU6{Hjv{DV8}aTS3mt8dCy!P7h3hrwAYo<hPG4s-kw{#5(`UrYl(?Yd`)^xtIX}7olgv_S_yNsi#o(oDvN?n(Cb`Rp_0!mr!zx=Slzhbrg5;>FFt2M#0e$yjQE9a-Uen+|p;3$QX`Ci)(LV6n_f;@5DDw0DAn_4YHnGQb+@;D;%p%e`ObXk8XLr!>2%tN_ac@X#QZJA?Ml;p&|+?HIR4liwgfG1AScL0i}7_ub~24#&rh|DUsrM#w&t5TwVtbYqGZ#@~yNRD|Eo*GN^R8X9BTHmqBz7gSJ1YY(2evc#uE<?^;Nc^T?oxT;7*+tc_c^R-XJK5WY0?APGux{JsT?<X0ZULTv?gqn-{5?VChn5=*H%y&QxysIPG8?rWFR;smjv6%K+HB4;=XTi5W8J%{8XOo7l&#El&YtUGqQ(1xh8#-W1+3xU7OGG;Um)a7#k?#t2<7B;m6544A&(f~FPYLA&4(vGeQ?R;j(WP9IK(C)9t{KK>#Ic-artwfe#FM!^MATeMt2qdyo42vJ%V@OMl60lg06Yc|n-6)bCwszUQST%e#=~7e@T%Xv?F%TBZuoe@e_v&S}K>O;Q=zK<fWYHMwd0HhFg=g{?X~qqBVXWdBmI^Ii5EQ5A`dcwP>?rdPJz-Y`uU;x{_#=3aP+T(GF&1Ym{K6RP@+=;?P`Jc=Ta2TY92Y{|KL8~ShK~`GY-wpAH0`iH(0}m4X6oK1EV#~RL`~f7ds^49^_erIu)fIhItC>&1!;O%nxst?g)&V2eq^l3jnOgK1^66#(bvUGYBUKKYkW~MU<`<HIA1Iz8-cKJi4j}kn^DXPZ_5tj#Ji0WmYdZBAU2p0z*8(H8xmWv`HSkD3%gbLICpT>?4OSp8_2$KNU=Nl^U8_c<{On4eNM=bG)z*VDK1ey;SsMy!d#)jA+&G62^tadC~}{OFjlIhi?6d598?_I0V-9*c(Y!H!lz3(dLf3HIF)pY&__3bkU=MNM*gumB+l?C`y#2We1ixrZ`_Utgp|zYojcs;-d0+yNNoEC=OSuLRwWe-a+5c@;4Ls4CPqw!&4x%%G{OoCBziU&Gf#lqBIf&H*}#abp8r|QN-(xNXaqdc7<U;Yum$6tu&f}ovB{>NP|j+3CdE~`yDhAi!<rg5h{u52`A@x#++^&^h$r*?)+Kdw0J&QsN2f%EAm#JS33ac;u0Qxu*;jCDmUp;vt5o5Lca*W{{`w%^-fsM^t~3V)6-mD!MPUZ=$ZcjB_ro#8Tje_cnHfMmO^|mM<(7qiY7yu9oy~nAgUNBHCKc3dqk3JZi-(B?XeHt}{f)2SXv)@5R0%jFa%`7PNAwLpN5aEu)hutqrLdmtG;t7Z`Yk?u@QT66upq3NM2Lw$U7@yO>ooizfL@zXaDIklVbR~iC8ZX|6C^t#SY9NVAfVU0E9si7FdGiZ!dZ3Y@A#m6CSVF7Ndu$jp~x`+^!I)*I&Y2h?AQQq-MMMdd-$o!34!InC#JO4F^nP@0rg3NS?G&HO86~c-?`go<>>ciEhT0C_cEF4p<p;6v(RdajDr`Eg&@RVOpkj#LTN$VhWUaBU`6+{zoWOlbu2<V9$FNN(NYh&qYUB$PhT6umXEA+d8Y;ECJ+`14qnPi<}v7^=*V*$I;3wM?E{bEMOf`?kTYKeO`0FO?7uOO+Z7=mc$ZC{$SDWiuqd(wVH@L8QkUAj2c0f=CFM(aa!`Xq3T_vXI4Cp+G(sD8sKi0;B}&kNOsy=O)RIsde}D8{n>iHl1VJD?KvpIj>^iZfu48x5QNZ*n1PuL5+RA)1ka10+eeT2_zbfF&DTcT%X)lzsQ}n20GqzGwoYGCF58G%AOaNmgIhSg~#Bqf+(hha_{OJD0iZ!>iGanU#18J%Qb-^!3_!biB*fI7AgOOAVhA&>I4<ykK3sXrxJwqoYh0yr8{K<v3<Kz!1NUI}D%Hh=jCf1acFj3maAn}z<v%q|SNTOy$dfn={u<K6V5_m(J{I)JyrkbEr1w4z;-}c$yzp~BZoZ>%dm`Ai&#Lf#a@sYx<AATHv^!{H7xx@Y#AV^n$#w6#QSn&p=0>gl}EY1@J1&M!8X;UQ}$ZJ-m_0hK5eJamPgBai0hx4;_CasgS^F=}F18WNSW+Gs@1m#!D!RXNkbJA3c#%tCRJ7#n6hiXj$T$s5De$|GiR_rTgHtega&89!AtvjOTSecplWVQhAIXBq`-x^mM&(V*2);k4bAOvZsrG{^<&P@HJH|G@dEHhpMXm#r?qG`r7p#kJ;f(FI)A7d>cBixB>FL#nHWho~yXU|j@>m?vJTo!!TFVxWv71v<#$jP!46Ew)%gmxa45;INc!3rWldPqHEiGzVF=n8f+LY=0Uj1CxdEu6xEDb>cF+^y_#I|y#1`X!p~o0)N@XXGw9&hnTC(DmiqhfzP@RBgZvZa9UM>-5+Gmf(EI5yZ@v$pMx)0yLEpdZ3HTOB-Q#VvRuJ4pSr0BiJd!EPOUsg$c&3ye+{*H?ohh$SfTn)u>m*QfUkrG&jh|5&+84MTM2yFq=+l1b@TfvixinZ*qa63|897)7khrXw?kSrPr3;=iB23#i{Gl-SmSte3N%*BjUqFVRIs3M%=`6Mv^YyRbI{0PjCdnrsiPW*7Q5QqX=*gY$Co?q3sV~YqowyphUIxUE}k+Ni_bF7e^kgsgn*{g-tjU`x}cfAv`O)vbFx*0bw0R%xqo2VFD2=Sql+Qmm&W}WZ!IW+Noc?n=WPphM*B-CYvAQBM&@mS}($tF0*<#McvG#+uGj=%aNTr61Po)bp`cyB%qBCVAbf3#33L{uHgUHz8@>*bqn&g@-}Rk%yXR5+-SSi_cUsFRbp0VW9;y#0gqOI-c}j-8wgrQ1%rmJ)%}6lgOw}OYo}h^A9r=HO_nNJM%(~*d}_LbkkHr*Y6XNDXtZ;u;&S*UIvcj34Dx4o`W%QLM(zVv-vO6l-n--Q_V$pxrr}j?jT5@-5MHY5S)H)``Jcce6%Jo~@Dg8EzV)7Bm+`3)b-$H|q(3Vq&;2}>Ycc?9B%m%bJM<thrTi{U3-dH4&*Az2%&iGd=Pd%_sBFPM`zREr2diApsk%E;QC`>O)|#GRyJ~?<_$NZChj5Og5-)+STU0b0i=>2$pbF#}Gwf(6KiC(QPu`(p5Ab$Yfh=VOw7OoNh|!*{c#{G@^0()>(WcP5S80u+X0S#x`pb!Me3wV8Pb73~J27zuk>x)w!sB0zhYQjvqby7wW54*287zWy;;`Q1sfH>xLui#`(hctK*{0wJ0S&au;8=`1%~0DM{MgHXR4O~L<&-alr;44xv7E@sf1_Fw3htq*o&v56fdg*Q6MFEmtbja?*hNN7US!q?!3s%9Y$Bz`XyIVnT;{Iiw*{D~77K`<S}gY-&;zJbxgQlUH}nwKe;WXso!oR<nhaGS33Ew&3~92t$GX!%J}~ng-5lezN8vvbyGM5=BpVJ7XuK0{;{hNf94nBDS_rui*g~6t1CW2%R}Z8B<%2+(71AYg!Sp>%c^xS9Xr?rr)**DOh;m-m=;n>vC^(|rIU8U#jl;fZwkaG)rhMaYsP_rszpK(tRbRkxl8zIE|C5<>A!x!NQpvflgN=F#EwtHqIuPV(&^3|sw3gKVQbyvt;#q>!D4hinO`9{f;BQ(g8SAM4UTTQnQ$PYT(!>AY^i;8@B&T=X{&>rZe00~sssJ51)!z6?+uuPK_e|7)l4z}D4bTAN9Vy_e_}@WMV6XH=*Cc@GzVZOkB33Py4p2FD034be&>v-e=<c`0`^I5nxK7?+4(DTI$QS@D|E<6cD!*<<tqV4x$(ZA_eTh0bHRd%rE$QNb>P>7bcH05gN3j(S{18!tw8}3>eMzOltO@2QC}Uf7gP?x+EfNMIAn9k3A3zqwMYf#>ab<IUaPfabd8)rfi_(93NNXt0A3weVB<N+P2&ZtTefXN$`V(@r@n%{8$@~oILg6EI!8jAb4}NH%HoIS8@kqn78;@uE*C}SQs5!1cYabD4r{_UN-*mi2#OwD-5~)<i7m0z*_8qZ+wY|I{P<+T-oz6Bgqplm0lcr0wA1Y>x@T1j2?Zw{FgVhgq4_*xinr14pU|=QlP0(K=PdUl?n_(+JRV*bW(Nyr{kpezXW`8jTRN8lL@q5)rth(y&h#$r7%OQ9yY-S@tC0)&0Hs0y1EUcMH3NWpPBGjqry+g3M<%MXR3}s;X{6(GRx%%EZQT-XVL`yz9NtI;N-YU0+&YW;7no$7L{4tSBf5%45an}{dfLalo9P3qs59Ttpj=v@2FB++%oX`IguYV3yHJuffYAF|LqCn3<Y*dmgj50E@$ZONrCg^Nb=ge+wrn^G7kpJH95=fbsY6J=CQD$XFUX&e=$1LdlWqYC_+?stVMMXY1VC<+%HAYH}-O2Ft&RU@V{;ssq_^%G%Z3ok;iZwsj!kDWB(lgFXm%B&Do$=6UfQZ;-LNqtP1jUz3*CKm>x+7K$U2;$woP6mEOkfK_Fg~wjA4{BuNejby!4`WGKU&<+P=Hnjc19l!9+{n%vu67pAzO!#V-pzB*yWBv7J}l~V-t&3DL*36Pzi#`vwppHqx?N2CPr;Q7jtVRU|qY3qGPulAZF+fmDXwkWd-77#xX<NT}(L7Vuz6tS|`OKC9D|DDM#J%A0$eEtyx=bXg5u(A`<JIQ&##7`e>>`#5EaSvB1DaveI&z;}BX>M#unNkEVFa{PrcOyoJQ?{8fNjJ9;_Y-paw)=IqJOFe@P4esU`Jt6HLyrrfiXL6!e#@Ih>kbH%at=(*%FmDQHcQ|es67F(6XMzL((e=3x-58LP~QOV}dsi${8dwF?J7ym1)Z>WAq9g&+qMi2oULjdM?)6d`ri1dn2Xx@}rLa@qk6c0l0`I3giqzN-YIiXGLgG&uNW|g(OGtz{>ym=T}qEbArmkSi$5D#Sc_{W4<(rnAjYIXP1quxRQ>1zUvVFBuL;1esrQq>#)K_+dTtL!)0nLV1Sswx+wXjV8w_pXSDNZPhg^Gw()ilVq|3b;W52mv$!z3kXQ*falT-sGn2abzs-;j20#l)R2-Bf^M;5eXx!BXyz-n2ycUY_M8dk^#b!k0wx3HY5$SP&|Gg(^}HI=x{t8yz&{PEyYC7g$@f-K39}B8;xY?z(`;a5$be0Iy@dqsyF~>sMpbSP?q=1Tc<`*!(U8%?_;A2h^0u9d_tK((6YBhF#tuY%cG$@9*>5SqHS(lqX%jHCattWL<>{uakMr0(y7-<yKSdRr(~5R`OC@VDwL4vFOO2%;HE+d@+xlhq-no3N}3XqE~c;E1*M{RJX9Plom-12%6_G2Q1hD0gYtP2p~^#y^2FjRf-bKw5(M-hIRHP<J_ZJcg(Gbvq@j<;!$8Z!$aKkEA?McwEtwcBmeyp*xm;W&trHF;=~9VNq+gT>f|fZZqNL~{m7%E1BI!a4C!U?(8GY}?4>RQU{nO4>H+N@tYnSr-Q1Q`k3nP(8XP^TN*uVXEZYF;!WGQO<uy(xv)O~Tc)$O(VQFmn4+B0?6uS}QM8$;!Fn$8>>9hzh4>l!+LzHa~i_PTy=|4x}-^BY^`s9R2KZrM;dJ2^kuKXcc%`@L6NKeOw-tR2<u`ghxIov*FAOtx&3IgU&QW4rq9%bP!)Gk^U|=G)z_eLptWoHM_&PHsll{$$&^$eOd>?e<JJ+bK)8osHGPHAi*obTxL|T-Wb%YAb3p#u_SPoF3TD8e>*|XWKG1Jl?kE|7F!Ih772~;^#3m_$=?YX6421wk>`7E+7IT9IvnA78vk@m5rp9>q}WapI>H-&De6>IGMUn$E)40@~gYmnE!fStDNu4wdB@)XT2VL+pU!lsRDu8fry`kWCrBJo2%(s^Rvv>>E7#}HAC%Y%{A4w=-jdF?Y3aM9X9sN{#BjC0tp}H+s=Kp;X9`P>7LKFk(qyXHZuVaBm!J6i@`){(t}5Z(<^7|K|0ohNM<cag+fCs4H`aR=vGBmb41;K)7@t7(?RG8R|Nu_jtC!*iZ|h)WWj-;=)fSr<%0O2s_Y~|f{X(Z8XM5(y@z4(UWSZ<0v(KrjfH2T^CXgF17YS-nTfuKn@I9ps&$mf(i>(Fa4_Lkq!a`Ih>FzM%AnAyc|%>t+&;v!X+YlpDlZ2MUS4JQmY?Ofx-EBP*47xSRmlUz>~xNWOKyy#0qaFrz<@wRJ8Pd9ATb~!f`9<jAi=CL$8tadhkGSOP`YKEP%;*~HeJy!d`X(H!gTs6q7XFX<(+Th6A2}#^|M{>cDE^3f4x@1*1BxPwc?19V0Kae?Oi8=A|i=YVIl~XnPBu`Rt19MQ7|4oj8xeNMWpxf@$ssNdXSS?PrO)L@8c<eQbIrheN@C5aDY=`6z}PjQ^m9^f}+V%P0pZJjl~M7*ONXTE8nZITzu$EZRzW(SVUD`tBOlIQE!qiDShbh+A=C*DQV)o45(p2LE~MN14mdJ3D31QA1)OZA5qql)U7S#Ox%l#9>)TC7ZYm&<ZUiign|Kt%jE)PCWZLAWIlrGVSinlelMvVV_VoAmc5(ev%7_SGx$!tsMf$B$T!a3AfX3o<ImlinB8)#K_i$a(Rfrxl(irzFgTOPc>$0FtRz_3wSs^E0symM0303^3P<9AIM1UrZPf?Zwg{sZ1H_4*+Z5vT&9}RRa$Bs4_?u@WV!o04UJrK#yxvGw$Q|7&43@?Q^C0+HI8y`b8XKlAWbGC6M4#&M99}w&@@BXTh1yS7^%59@yK~n~c)edVROuUL;y=oIzcib~Yk3%B;T=y8Gfyu=dd*GQG!G5Vl3)JRW#ydm{OA`Q?=$jIXbhFWD-cCC3_C)#f!`qq#Bo2BzXxbYhQ0R<kBJ+b;d(lj`#`w-%3(0yKgcJm<1A91qiTCN2Ud7LC+kpU%XVv`R>n9Ax&@wQpG|i8l|8z)K#B;8M}mla(qH_)3#yh{I3uM6d36qumjrAruleF@FDg!uc0__n^=u44rszxTw}Ypx6a~GsQpbt44vCe&xFgVy$AmeY*i&khd=%FjE|so!N_R7Xtu!((V=>xQ<&JD7HPU-mGLV}c^yD?TF(Cb?R0_hQ!Ee*X&nc0^djV2l{5HlBYsuckAt)81H;azA;j~sp6d)T!>Sv{nONM~Ut&M-np^WahdX-#=80w*9{p<THf4IQ7s1FG_?lGYMryQM}{2N@3UjjU@kInv{T`Lojncg^S@KMln6n}P*B^P%wC+;#hYef#d-PxNYv8C%ZtV(gZ9h)WF5DlFdu)7CoKo;%YCRRR1CA7a1i_V$-tLI2zg+T=FiUPw7=pBHKkPT_yPAdt?90vcytnb8krz4FR2bGBXvk`k>*hmU}%54sdLa6!^VUzRtuzPpK*GG!6c>4?=@YC@;)QE;VvU<cN*p;47Rfy7)UXK>g?;g~kD_!B+p|JyWN`bBwexg8v+*c?(4%k<4W5^}st;pedwBHQSbT7OnS*fg<W1opWo7N!Ju(?M-m=Xo5gE#PHvxC;6W+-~bQU>W?^d7uUN$~LyP9>WSvI&Dd9ZK5*#TM>7D@Q>Am)^o51)?ObTRcu`)!1bZe^l<zI0R{+8-w#nI#UrV2;!Z`rIK%W#ti758_;&^dmzC1zbjt<%);FYZ*dSL=hZVL$wx7}#wR3rXw!mzYn`23voFuM{!afjw_aD*Q&t}fdRige0YoFdPE%Nh_0BV`8A2~Op!`=+7Bq+vEg-K8sN;JiahbF1JcAan&sTKS8D+gmm}6@%aFN5t9To|aKHm?9AM@t;FdW}N4i?|dp~Q6ycB?>VV%QdLR-IAa(XiT_Nh+khAq3%X%Yjo0zM>T)ayWC(`7p{KPz-IxG7>C_Co3&>QQh%^hj5CT4+&X&i*9H{0=E*mab2WBlmT~rv1RRqA+l(=BiLqgS9!aTIGRmXmOBuIc%(g$3p55G)l&XnZqc7TS|&`hQ5Jo5q7cGS_@9DdrFU6se9kT)K69RyB(|b)n+pd$ZSky*L9NXA1lF<-UpRPh5_+w9@2&YCMID2zu_rKk-=|0S?(kr4Llf|PrvrIgNo;L^+wi(l>VQ<vLvY5EU2RIv`>!~|+$zN?NLwYmG%vnv9<>oJyPLlwQ>z?g83ictqabh=^IRZBF^h5YdcLln{|cFLdmK7C1T6Jb?c`S{KC4QB^nBRssO<~Sa``-5kNA{PuN*XxC!C6aHVqw=?g7rli4FHe9nvToVLydqhLwxK^6PiQMH4kMV~7#q3dr<(6nDbUmP^xJ&wiRqFZoiHDl<t4*<5nGUuWgbUqb1^?O7p!LDZkhPwM1?Y_wn5&XHR2CE$%<vZ6}gW4G6SvEDh(2LUv085@!9-6F16336F2S|a^mL3knB<p~i%i@}>6$?AuG?ieG@PK4Ac7HZ^?=jby(S1_=}b%Fy59fbmiU=A;}&?zq>%(Q6etZ*s8)kCfmqFD1`Hmp@h9+@woF?R@{F2{w_RZc>tbmc~goqb&(-xFI&MgmW@9j9tYs4v_wgV5dq>*4-KQG{0;^S{+n3ALtkA1WY`I2?Db3%7nocIS5??a^}YKZ#A==sUv<Hx1C_wYMA|E2aHv^=rsh+Xy_N#wk8P<A9mK;bpSZ{bN;RZGnsDXGALV7)LdVWMU0}Bvz?VO*+)m8DsG*Vt7QA(xQ_Tp!+W^aqBjGa2<or;%dSK!SxkS_?#mQdG@LUo7xn9NafR@;0kVw{nl-Z>UP)T&&4{8du<3ZiD-oeT5_7={$dqUk0;%h6B}v?%+(VM_Hc{ao=VbTh)1nD(S%u^lSx-_Dpde^HDfi}q_T!dn!W7V%fv!a^0ey!dq>_N4T!n0;<GNaR6AVm7Mn-`&fP0A-!-emE{%h|XX0Q{ITg|6)Kg(k=|jz-8Qrwb|JM{aGi#Ffs`Xm-dF5<LZW~$hShuPu2;`Q=u>B&riz<#fv1S{;YS!mUCIkkSrPyNT98^i}X;O3i6{Pmk03oHWN<j^i6E~df1nJXp=qW3pFRg;yicM=1Na0r3kNQ#$KoesUD9*OY50oN<^}0xjCdq%8<^CYoSQnT6P|*XZ+_9}g?7)>#Ea+Ovpm<C-<OSw1?J|M4nqupB!6?;N)6N1lv?@DZmE&3%Sl+1!y~D|jqD;Yo;xWkkyQrDA2`nIzN5gGgyvSj~VK$x+`f>>RZ40XW>ht28ja`6LKluS_Kr&}TLG^K_vd)1`8MYG;ra4>K**cNFAgo6{8LxVh2N_t^dn6smY~0ihx8g9K{H&wrv{?<EnICUaWY9N8(5BXsyGZo~6dsw1bc*xaa=+~ZE%4l`-5$%U-ocVB9<o-ppLl003-y%PbZ_wZg&S$r8Z#u<A2FsRZiDH?WCe>HfP}X`$mb-|xV`%X2CxRJS`xp0_0THI>1OmsU#e~cf!0i?3(Dli7Bpw=AYPS*uLA?LEh4^3XF2t*6eMOG7AI$GqL<lGiJcBvI<4qrm#!*GhIo}(0O;1V$Lg9k+3=2<7f?Hbkmo#R<B-2vIz*^7@KU1DAm+l?K<cDGY<gCrjc!_;a}w~!<18Bz;Gzyr7(=}BF<xqrzP{x3p-BVEsCMd%DqKRA1&nzJTwFO@G(zYIV0S?US+P*4i5Xa}0)>vk!wD!DV_tgLm(yakoBxsW6~)LC4UY1`lg=IO>CGGi_vMnsArBA^wz3Wt21&wQe1#R+q*r4FixhT7(0?ca=IOdIHf-nC_8h0r)mv7(%B^(qNRx9JA7T;Bd<y&Ty&0V<Pp^V|aB5RP7FZTtT2kJ!i6h!MzZ~EqRdU)x`ghR*45b`L4$V^1MnP_YuT)xEe>W0GadLXBE%eq6s19|^2>dXr2I_G1*|l8_pTMCvo&eI_9$2_PMFUP|Or(3rHj69mnbQIR<j9JU5+bZgp$;71c6E~Pg<VL{3n#DJh7`E?e#!!Q94S|RC4R7fTJsV{(N;M!V&;i?1r<xw(m}*`v01!opylo}7KP9P6EekNrFffhEL98wt+v(FEylkRU8-X0ASN%fHw1uO`9%_irEQ$=V|1{<?PmY2TdZ@>W<v?4%DHq2hbV5?XwNJr77|1m@M-Q_>nwloO;rDc>+yrw2X1bvV5PS71at&DL#nq4BnJ<)mrxxIP-n`nl2XHiMK;1}j{<-!y{gKSUh%I_=~(<v`9#(DaZ+#sne~g+mx4+i(;YV+S2HVn%D5~kM3@1Pd_bV~-68xKm#|%gk~g4se!*zsB8963Q|Vzj@v%|!73o@Zsr&^UhjHGFto;u=0K8?`=<+7SiB~iHAhRFrT3hh1A_>ITG)MdYvGC<5!G8S?#i<#^ILW2os(jr%qQ_1+JQ~9A<1iiPk5guCs$f?c95Ka>B_$+z{Tm487Hsv@RT>FSHcD6=vqK|W29JUKA+#|4iz4bb991E3mtbEBfz6(mq?DK9R<YfvB1Tw8bVs9DP3TT0%aFcbH=a?R1E9`l_YRr0qyQo2p#MO!qLOEN#?X~Ht3<~DY2b^VaSU*2pVNpIhFt(GP*a$2kg;7Rz#4CO8J0i4X3KcX9F`$(sN~v6@cC}iE8DjCf@`0z`&rtwo>xC>tPpdI>zazWHMM{T1+LiEU@4!5-m-%PA()tGh7SLrX$%wB1}f_{r@eshuGNLXTj6kI3*+$%ZW*SJ0qu~lQI!CW30uLPZ4(mu=y=_?w%o(j)mlAjd%vz91TEsN{J4?KFRxPW$@wLB3>ZGVsK((9xPo!m0;QV{+-Qn7BN2P0_Q{L(*GGHLjk@1amQ@s|^1wSwk8BL+Fl_}KYUx}wG7c0Is1w5v>F-ZJlG|rWLKVm&P%gc5#Tnl{OXlrB7<Yu%<IQ-vd0vXU&I}S+WE-2fgl34aiC{Fn+9vV30{8Xvyard^1{=2T*tBFAq-4pMH2jskZ?S77w?f&fWU%*z0nG=_HL5FqRoccQ*a55lhr&E)I!)arZ~Ic?i$T|M%QYL=990F_ll@qXlzNEH{zpx9^#N+1wGw?a8gg>g3sqRVyp%rbKhAKPc)_aEzz;b9)zn>1hM&gU2?NAUNm7$!JqsJW7upxx%5SQy>shPm>7Zb4vJR)I`krz1t$ShqJCU>2%yUZkiU9$aSPgD=54hsgira?VJ&hyrj}O{WA`0Lcnl=y@pME0pl#?mkMVv;jvt~1)oa&f<ldvr^RPas<Q9RGEf40=I(FF40T8mo(F#DX>7Y)Bc2~<ely<8iM_!bPjY92~d7iC0@oCmJCV<S;t%OpQ4%Km0dSd@XBi_#~=gsfs;;i&68c6B2!7<jR)bc|F=OG{`Og!g+VCyX({mlN|~9x25+|AFJhL|n0p1kTz9-95NaC?FzGxWt7Jh_~jQU(ZXmSklZPv5{BCK&Q(FShQiw9cE|CJ7#L<I}dv>)lwY8Kp?w)P--Y}p8bY0v9N|OTyItjlV#%Q*tm#R?x*=@`JKYs(wA-$bYc;G4K~eQJS_nhs^1RW*X!k+=i)46fIttC$<J>h;C&2@rO%)~3Yyu*yIS2St<B@QTTXU2V<G9>7_eK%?T}hQlBuk=yjVXLW$?><QdF>~pN4sUWqg=X(iz$Tik=4}s01-pV-sqPA(lid;uZWeZkm+Q!JS$|jt#3|O5q4TN~g>4xl3C{v2XR+uiFt#qU*BlP9&ht<>Yk#<G>F3O#+p|hV?Y;=4+wpEEsVaBZ*u1x{skoa{r#9hz7GBOMFngC(rBEJ>BMccz^P~8TI&5*Z+Cs-`yj+m0{>H{+2}%!I`}zMKwlNb8iYkG<tiaOn)$VCLKX(VFH5BY*L^jfr1Ud688B*Bv!mZ`Gt5<1p|XhPey_)=W-jq)bJb)%X!|(aH5q6orQ&*?5~E=SJPeV5!jlf*?e7uYyrjg`XsRK!dT6Vviu6)l--|j@bY76z$Md(7737RRe<>3RehJqSmFmj=X-_~n_C7c>6f6O$oF=9I?C(>ab3j(!y+fqt;fz(&5YYS^?z7*`n{5RyMspQAp?Xs(fKKQ!_8~a@iR6xl(7{BOqqpPX*JlzDa32!@=%9=1H=y-53PCoDtybIXOXtgOa>QKa!m^plyU+(;#)*8wg%=if`!g3T8IdW%30gztdJh5YN~Wzw|xC@!@nZ3zy}be)+^1Ws%S^uk?IdaC!H<OgZ+`9a>lphjtj^6OombUTMb^m*vkZqKp;WR4EkW8QNFInbt!pWNDQMVZIEno0=gFGI6|kh$)Va>D!=qMpIK1xbdZ2Rfx+YXe>k;2I~bTkdp8TK)K6Xqd(tA0r;Nwy$MvetN<L7=0VdNw*D!+j21X2Y5a~gml>|c5oabc7oC9_Ie|;&Fam0jm_W-%(buM$YxDwJk;(MvTW%QE|btin81*SxFSn$N~Wf6K@kGHRkTl=AAVv@x_HSTkYL>we*<PhAr{^Kf{+_RV7(jww+<-md9Tf21KDwEv*17*{=D+A|X|9O#zRtE&OqxY0+Ot6WJI2fuGhT@~G^1g>Swq!bP=dvlZ5Vl+lw`l<xvT_Z<iGCRBG=gh~4a%lsF`(S90d7d#6dtevilzh!9O))g1=5w2lnS1x1Yu^SFB;Bbn-kD%x8cQU3yL&8=INpDf94q2P(ghxc(B2$$n&Pr#f*G6mi)02{upYVyvkkbJ20eRODBoxmtlovY1xG8b_~cS^akD|u=o3tqzdL+kkgp7Kf88x{`4IhQ3fIOT`1ee&AGzrz{~JmZHs5mD%9u5Zv{2)8&mbbMQUSGA)Qi~2Y55voFec%ttBNg7F1}f;_p!xSYU=6o|0^JTfY!%Y6h&lER8*2l3+_J@8Eg85^fiGUAHWtqcD^=>)KxuA4TZE0xnNEH%h$qB@bWtT}oNhq1<6>q(>gy4Yl(UWd_1``9db?)LQJ^f|1PKqS5WP5&0Dalwi)>1WRoqsMd)E5V;yw_Y!z^2K$O8c@C5UVsJ3IIqh8T=G*ybLipy6bp*O>VW-Ta=5G$PN{;>`0yk0uu?XFCm>R+As{-L<Ym*jGZlwhzEW_MrgPY3o8BuApJm+|xZy?SSCJ1gna>wQ<dXmyl5Mt0veclC&NB^RLbOvCyVXk#x9#`b`D1JxsYw-lE@7gQu%9}(fbb!+9r0=vYC42>yY*7$irdwd1Vf`mlKetIfGzGk_Ryx`caRHSkkqKs3m0!#pr?smWnCfTGWV|A*)qqGr6c~|l8jrtMJP|!cMr~;RdN{n~coDBu?B^$+P%oFXy6G49&inJI)gcdYo}F(i`U`%$R>3tk0hHHIQJD}jW4>x2*jZdOn((VvEX{pils=(DnJHj{R}}a%Y$Z79Jej#)4_gu-RSl_RjZJ1pql9@L2UT0w#!HsX#{?wx5ORhuy4Nt2ECCu1x4byto}=Mg4arOwsx}xZ%X>29Bs6>xERk04BKVI=`#_Pv7#v~z$SM-`+QT5$h*nYsr-U>{&*a8awsZp`%eybH;T?B#nLxLwPeIPbkFr=MB9C%qTr~^q%nC~{MAc8gYqi0KyjMY~_Km}HXn>^va$X!s9=hrGofp%IX+nHxNWcZ0`)vWUwJNiZ-%-guL6c+JVZ@BGo)8QQ=~ojM);V5)*;_w!i6qGl>AGw3U*N<6h-x+Jh*UPdGx?emeMl5L35744wRl}4D+!;g@U$9dZ_W5-xy<BxrfH270ZAo=JTK_)L<46B%FC?El~Kk@WAfMUEy~|T3hz)M{x*~=CTyl0_9+pmn!Ah&+h!yL5d}nK^;caV`5$Z&s9~5*e~uT7ZWI2_6@X#xGn$AFUO;yEh(VAsE_~(4+T^wNQc{&xgHkj3W5@`fqJkPF3zMA&*!#0P)eiA{8lBa(5R({H>z@T!B{c1-kuO<q37!l9I{;mV0~-j5C13H|Jh97?l`;F*oBR0HF{lO|HVvo5hjM_Z2cj>Avqjh343IGWYD}Y#r*grBB*NB&m`VCe<5HZ7G>&sHrti68FBF#xko5);`(iwxcLxg;dA#(Fwe-=TAdO!Q2^FHz*dB2Sq(X1A&`~>FD%fb!b;269R}ek-6O~pDL?>NL;0@;>27iFA%DSa~^KE0BN{gI(8MzCs@=`f*>snN;s*u#vdK0`f1d3`1ylFQ=a5BDiF1nnt8>OAx^;F$15<nceXdUfJPi|y@D3vy8Ie7m~-z6)a&Gx(w`Bzr{_=iEtxW+6)l$F`QC8d6fqWVLq_)-N*`IEddppumG=?T<_Axo!ukVB+GKJ(orPtXX!;2!h2TB#~Z$?nCnphbBAkOH{Xv4F1Z-4eOA0Zw6tMWGG^oSqD_3B2=fk|FuPGS}B$hMf?N%sN#=jy(-|ORHf->4wA{`6~Q+JG5;ffTnF@Dh7x4R|Hz!u{Hu*5a$Vo!y_!^Fx-VlzU=;ArzxksN5#c5_5#vT;HAWLHcFhGb5-q@cp`hYAnuwE#x_&PYl5@7htpq_Bq{QWXaozShkVaLdNTi;E;=~t1@1)(2N3Fh#m1BWXOX)`0)35-sYj&+J)_r^e;yM?E?kO{l6v%$WKNB}$OaC$zY^Ol7A`JIoVf2|*1B)X>WS4x3!>SZ=E}ZGrYlEF51uqCG;(qya4Xp^#Y-GVG9GcB!yUmyy#unno<I+wKx<POTm7uFu*-dN6pstMU)~@Jb>B823HBL)r=%vXrVDx5?j_#?RlRJNrmEJ)wgok540X%WF~It)$TRfXR6L*4tqh7TmEnz?w8yg453|n40?QAGv}#alNBBv6mrdU8kJ^E8ma#6Npfo^(z*#epgs^+?s@>=N42tZwu%S_OwoC>PlG|F!h-EKVk)diYCQ7?h>(36UF&U^8vyb7u$u3pT^~K<DQismfxE^=ggnlRx5k9SzL8eGC){0e__eL>!8#Pnr!+*h?WYR-Wd(&N(b8T4_dP`@ZZx1a{7(HkrX!NLOhlLjk&l)*ug0i%WZO|v%t6N~6g|Y{T+YJ;hxRp@zRR$=iM~I+{;>PZLlCiCCFJM-Lheuu>ZHpiQhuM_gKT&lUdJZ36Z_;=<ZKwo*W}`QNZIuZH<tNNfalD)x)jInYat6{iOTeuFt0QClgwbbERK<G*ts#eQ)@iIlnu<0XiZ82q{?e*0rRX1CHeU`sb+)DE_ka&LuWSy{Ct~xFn5GOd(Hg4R1Ee4cvYn@oQDxPjwg`~2xckV)ICY#(PcnPYY$$F4shO$;n&0?IQCXlmpJTBImKhyWHt>d)$Ezz$M=|Sx3p@87u>x@hubQbE&5heajoJ_fq#leW>}*ztJ~OU%^fGCH2b{+DBJOB1#>k=UrdQuwVZ~7WKGA1eS8`fvVH#iZu)DMRlFrs~xqNY#W>ur}_?+vQ;VRA+e$deja#@K2Em&zRR|a=Y&4T_=yx%B10BZtcl}8=^#hHFk3|Wx4M}5ZYFMlYN<4Kb@8iH2pxShSibG1yWYODE^sU*@otCX!_#K@Mwku(WS)1c#GH)mwCM!i2VD3Nf9ghr?5F(@;wkYTg`2lf3e!cu;1PRu|PFu<W#czNhL?tCcJj(@T|Ua#Ln8#}4Py-5tcUzgeN%J0NqlA3-(#^g&Ks{?VO1DTBKqni78kJO34<`?NJx+|>@fZ&jY-mUQ2>wT#ad5B!jMc_2*)5pW4pi_~cw-&`Kq%~nvEk#R*=Lwo4x3`42wbsedr!s)NQjaz}9nq%Rmx?n>#DYLNSA|7ZEfsN<Be9pcdN<)h%a5P2$fD%uUJuqV*Cg&032tIzOSalQBj_-)?~DEq=}1-D(PeF+jmX;T=r#2$nHJT7fYdXJUqmhlI>bdI=T#{7gMO6?HY(XQQW8dJVC*MHW)pd74nimDxuP5rB|li<nAmc~i(J{72wMrNaeduQqK?!Pm2>M(gnvjgFzYHfcMS_7hCsf_4}CENSCj23^*Alw1_KLsN7il9X<1-O@xr*j&%r_y_)NYT`+ayGsT2n?S_rZV>aE_@hRn*dKs5I&FcB_2ng0~RJgBoY%EsC7sqmW*>*cG|WAkU1E$VZHV1`@0sy#r`WmS<5SqE`Bsl&)I!)zm+&BYDji?($b4T^X0FAJ)RWYn-W=auT;EH@dzN%;!-))y$O(%KH*zWJXHxnae{oAR7c$0YME4-tGWg6{oxPT!H{TB#7Y|0{t4O=orG{ga!4{1;z!L$Shx?&#8ak%W(ez;>pNyUB_ur9i-V!59`l99$7<Lk;PLQzp*C?q1E3>ODFO6J|dz$IFeEzAr>Svv3GY=WTu$$2<mQCweNd%k6mWc(FPTC)c@csBXRo?*(V2qBJ(|ipn$&50ll2^(Ao6o(&0-0lw$1>gDB4C*Y+(ftArqc<(eLR%7K(cI7$>`mol*k1|@eiVTHZ)7r!>dfuybxW%y2@O|a3yOjycShS))o<W(O;(2$p>0u)(c)oaJ+)BXji@_Ig{cHyn7pRO_I{2ENQu+CAW43U<K?JH?XEAu40dBOj7)!gA7D)}ajp_eO$D|QyWh%uCF~@vR(~pXnR2Z&2A%VtJ6k<tw|L{muwHCUSR!SnE-3Bd{Na8q4)D0)m;|Mdt?yHC2MkH3LbzrD&Dolb`qr125=<h7jYOtZq(g3m$y%!v2<*N68*cfo}e1pOp28>idBfzSQ?77yt&!?23gD|Ft4~d_52wOhhQ2i$8F&T)0Qyu0ZL^Vc^$!mWGRG2#->TgGDy_QMy6?>UMw5Fl=80Tqs3TO65S=0*zVVqBz_g2{ZMx^pRSWcHo_Zp}-DyMN!OyUg#aWjOz{t;RR>zdIgA;z#5-XkSgQ(2<PIqf}=CHJK<l>)Q!q`UxB2)rNc`NvC!x1Y%Xz*TWd;oo$5n`0ozTg?}4u5op12h46Pnjz|AH3}IH{)l#Pz9g?jveWbZ)+|V4$XH#MfpALAa7iqO__xn`WFnhd7DE>zEHPQ_xDbm^@B>vK793Eb44^nR!A(kKk@j;^8pdH#)&n3}((1}$`{(HX9}P*UQ}+ST>L~2-x7Th3ByAKH=x|ia>?%2GUk(6#JqUz@qX#IcK{zpmN(RXNrw11~uAR~G7fkoiIg7s^w$RD^j~c==bvK@UtfAo)sK*(%15dGo+|iG7iV>C)(Yo<9q2d;V6vGSPs3MlV#JDtP6QJrd!!-{y)J)gh@d7h7OVBc6yn#i&!zq{p-gPW|VH(2)w}gtX#FFBLzLsrsOgK-05+ECMO2RR_RsAN$%n{UaiSffrVDcB^a0=u&5-9!33}8ql5LJ6S4Z^>FsKg|SN&v%Bu|f9=A5R~UuCY4_I7a|M`j~B3Lad0o93HeVYJ@m)sj#F{?ztA}<hxiW&i$7yzJV~bV0mG8v7^ba<K5Xn!B0<3!w+qMGM0LHYZUd8YTUK4e&ZioQq0P&PfHo#7iL9u+I-SVPC1PikE>r0w?pvCaA`mh57zcL3ZZhpPKGkJkx_6ZRcdtmuq~EaQ?B-&)u4f#o!C*jke>{Ja`4=bj)(?3eWG_nHrjx=qcT;Ip_kR62iG`6Q$OT@0TK{6?^&#z{q-BgHBgUeclk}Yg<|-;_WJHv#+FCxu#mg|wT%}p2#X<59kiVF-Y{+3{eRQn>E#lDPuQ+BiF!OL&f~U}mBJ`L-!V*+C*!_p&r_?O00fZ)C%G#DoQoQ#p!q=P8y?Tp%8F*mHuGU%kn<`(<O9vxacHoGe)_<)@$WFCJNI`gA~+SCYLgF<Y)wjJPXB5ENN;}9*fez&;07hE6s5Ud8oyk;v4f;q`(XIow@{~Ug(hQsjSWIJu4o9!%WH;g_<0Wl0zyZCbAnCuK=B%#&#B~?_*n8{aVCN2GRUVsV=%-oSjzoeMGqn@zx`_Bk5ceY;?t&LYkT~kAC~yFEoj}0Mbj<XYRSmfFxgI>H<p8$a(=Dj4UuZ=tNT|hN<yP|wRxewP3L4%RcypGI-?EHS|K$I8qHN7B*5B<)S=lS3Q(wegC3$F<iQG0zhRy|UFfDo9cp=r8|W8dpQhZmM`oy9Erpc$fJ79`MnE!m+A>+Ej)knXK9DC5ZPFZz=m3VrscXz$zIy=WNC(lI;iVkQ;Z*lk{-h|<v=pH4+|y#_!3S<fpytYl_?5hd2w+2jnm_dccZBzRk*Q7A0oCFV>prN(lEl{yFpi7(E1<p3idXRIM-jG;$S9=7CI#kB<U(yQ3X7Zd12SI{000fUynQ)<Q(1KHgCgv!750!A@?J&mOQW7G;*$v-fy!DpS$S^iB9}8x(fz*1Ue!@p$P&@c@R{ZxaDsXdh7@?@i9FslF!RU+FzVpr+YLQpU`n1HtdJM^iOU93V815^`T!%fD;3OCU*O@e0x88{Y=FQ#43X=aG4O^Y_c}-`<_B81+~yB0r=(qqQq4TNr2%br3-;B{-s-1r!|y?9%~J;M%b4GrPWr&VH$^sPDt-98HMRCU?9vH`S4ME0W2Rt(6unMUbMcJl$b$ARJI|l8A!RBqq0i<FFGZYf;ocH-97{j7qB}ovYum$P80bsjks)=ABH@wN64z++i*VXA*PmN2yof$0t||T*l2HYrHkEr|MGzJ)#Oty0a!B5X{2;#r^0dL5t1`gHgg&y)??*oTq6W)eb|VZ}^PQqESGLVxWs}a$j+H}9joX)K|D$lAOGW<<#Fn=Lv}n&Ool{-@2WDfF{R(LaSg~XRD8YX65+u81SLrPNRc<mjB30UK%aAx{4KAja*rIw6)(E@jWLXUC?h%JP>edfSq3$_#G{ilb3$k6zt0d2h^*ArTFag2Ma_6LA?lN@RH?8AiU)$3CnWkT-64j))b0YZ~S4rJZZ{Jl{!a6UDOf09Mah+EBV^yExBc`yvg5RBZ2EvFs;xPNK;cc%e4zkY-L>xw2p|h6_6;(}vS(Qlf&<wh?XV2Q}&M@GtdDt&qtrYS9y2lwXx&po>84U)J_7Rmg+Fv7uQbq`B!Ed_=*|dFb5+7Q?>LK*Bx5YJog8QVsFeEvfo0e>|JwOizRA+&~bJYtC3(WJd8EZ!mr$EZY?J#i+7+8VZbm#0As-C@zRPZLxk-OLCYva$?b$T6`>ZE(!eg%=JRBu=m`uCOC?N$%7Q|z1sZ<Xw(o1Uwrqk+Z^*BCTOq)LVB{{7?FBRTj$?YNIeRJ_Nwn|xx+Q&Erg6XrF21U(7~h0}94?L))r2?m<<wqLQG=D|64niaqmvEWNlhjU)Fis_6bJ!T;OQX?oyMO5H=wdq}qpQd9-@tly}Ppf2O<dE3SS0X{zr!hU~{qUlLtaf`)DK!e8r>oYhK^w<KdH1h6@%X*))f+fRTrWNLaV{enuPo_y6*bKIoU^_*l+M4}KBDCx?@Vks)VUO172n<eo@H=p?R`Lg0-#tb%kS^=j6$^{tH8jw8?KE3&La`;Pq5VZY=>a1ZInt^8;&a(P$zb@Mg_t~mvY+z=X2f+uDQ+gOK@6WDFP^BY7)WHIqQH(5>B%;I+I2$QT7~&jN$}fAWmKt<0f!{elIan%sIJTin<S4B*ZA!K<Y_VAdcS<SzrF#Oz3a>Y?7f-w!2K6xof}VPH|PvysDjHhqWFzB$Hv#$N^*-u_pmUjX(B+u>Lf{8C*(*n+nR(a6vMHkio0tD4r&y3gJr`h5vQeJh7^p0TczS5d+%X$S6wCOp3M*0ADeLd5j#v6=a|V#LG^CGEMx3(}sw)!Y0y?!hmdsXse6kB)egH9pA(Ec~^nFcwt#&clXYS?oJ}%lZ}^p7(G@vUw#6d0$&203<g+0=5kSBAtO^!bNc9@Dwo9qh|7Yp$d60{47vB?l2HuD5`r<dflX#(Rs41Tc|lSYMS;!_85j^O$|PcCB>tc_nT1^{X`(17Xr>U#W6COASXq^EEV2W{vhc`gC=0W2VPU@lMg<XEg~f*pMx@H<IA%g95EafxCNg=1@c0;kS(T5;^0-)-s;rtcV#FHC!{V@H988A71<Qn}*5ZhiVkXVSg96Din8t^N2n9kzRU(LB(BDcpn=mv)MN0XZ%ZQH_7Y|J0pbJ4i070y%aIXV}tEhNfgj3_%NQWz7`u5y_yY%=D12<)NeBzX9mHY#k8|1-=?l>}i0{^#N){d_=53<GiEt#`+m2Uk?No)~V_eW`CH^1_c$JVKgRGfzu5RF={TbGwDY2O6cYvsRBx6(UC*_QS@t}eSy|CbeC3CHR^XPt5)6XC9rd%gTW-uf;1w)X-)C0}dp`;8*~&da+J8QgClb2gaLJjt}<NM<s0=SR8YVtKV$uP$Z15Mp@LVfl@#dHvFW%YXx<l=R#A*WV?T^iJ8-(%WdQ)plFB^~eA7qXO2c<RZpft$b-=7k;;LLhqsP5z@L(mqb8b>^M%R6u9&w=N=&6+mlpxYNdpM>#l(4{@s;Me1Uzp)9a*N<;w|zQM79e`o`%b+yy_|VvZyM6U6pFNMujh*(a8Wb3(YUPG>xq5im-n_na<q8ojS$>9<qqbG~hiZNJoXzU)|YhJ~ZRVYmuh2j|=dNxSS>zv+KmU8AT*&sN&F@3a$oY|?F`+WPY-a)Dsa8-;aK6o`kSs`grJ%|c_e1bCsrL97lQY@AJN==Xgjw+;e6@Zf?H(0@E7rt?C#_hz7Mz~E-rE3d7SR{MdL6W6ydZ?qM@b(a!<t>2<oe@iQj^7Ga1m9t$xa0z@#>&{39dmZWVt^dSRKKy7++p&aC<LxM;og*EO?;#vcm}&G0T|ZxF$YdS6=|qT|;3Q-?XMusTfx>Zc8KBtS{TMkOz6)5Y`;ft8{(B-Km}}U^<)}xq=7|?E^ysa~fJrb=c=QQOUWKA!THs5u@JR8K^3vk(v~aS4DqLvKf=_hF_|X^DXsN0w3%>2){^qd!G?%A>5}+nS-TSAk^25j=O<@{rh-eZ1Sfx}ydL25_Ij4K^TKB{YJv<0>pg0IFgO&jUB&Y=%&=L>4Z$uT4a3&89Vsv^P%=#6+OwJjqL4G|X<U*3BRH8fJ0Z9PlZ17&Z(34)39tp{TgBaZswF^2pSL?3eUIykH?(nS=azG!OPe6|LFuaSVdwQ0OXi)(L42laN1GpT7TybK&hu5K?p@N1A5)v)Ja3O+6+45{C%H=`z<0s-&6C6&osWw#y&J%4oFdPz`ekjkR|0s1Sqs1P7Ug@05`7!=`EwOC-73{l*@sqTjzVv9oabk)6U!54&_w4m5&G<kYqJ8`IVvksg&r&<VN7=f)Zm&vP-7&XHjF`y%kI5M`BInk;R-TINj~+DQxv#-ScT2ziFpooGPUjS7qVOo5<NyeG-RbVgP+%Z{7bRrcqod;5${<zHTrkxK)gPA(u0Jf73GSk4kqM9h#Nq%6G8m9q8H`7(u{ax%sYVZK#ANZXs*8&Y4wtOs0&=M)j1I?ypsdRW1s+ocnN`683pz~T(Ygj~;)F~g-si<JEs((3Fu{Zf9~w=D*-+DTaX_dH0TWN+G}w?dL^!>H@n#+&ZP5+AcKC5xpMUYJW_?z^zOhxE`jA#QZ)}GS@9SByze-!)u2$n$cj%Q-T6;Z4YHiahC(PRGS7nage|o)Q8;$YrrD<75&uMGL5Mo87h*rAv2OIsLLhI7qulVl}D1G`UjdgaGbtZ{){tzOBqcBNR*b~v=-c$WGuCI%BebrP^$+FU~ZMcx^?uE4VkdQ||q;>Aj`Kf4$+uEkJ>b%#KUN7y2N{1!shw)T2mm5aT-59-bWiQJ*-6Z)<x#gz+-ZQ~+YzsC$<*$xx>rQgi6nbyI_dH3XJ&L275k-yPq&RwZ&tC^xT?2|TRtdcaYkaK?B})&csf6u`dc-7qI!hB!lsVuyq19p*3(9$VEQpFc85U})Q1?vAQr_grrlYM*t9*3wG&YXPo*b$5H@Qqao3^Ts@}#rQ6V*OYH1(UL3nk1li3Gyzsy~5w0;4R;;H%&RJ<??6i6^$C(DW^_+C92bwoK3UOknlmAbEuKIz90dwFhb$5?Q0^lQHQKN1oUe$f7V^J&;t5boDqD$s~2UQ5;>W8V0*Adycvj<GV9I&(-eA)+PC;U7kj9^uRRIg295GsL>~~ER14?9+#kA-2&0Ka;Cez$I_i&ro9Y$^hbM5Ssr4%)A5yVXPlVUcrSjh7*mSp-+3Lk`%_u(mDDk=9>2O%)L7}9l#f^@yJ(#6Dkv(o5WGT8my{{zl};&UoE5avDkDtF#2g9jOIu5&L#ri=Wm!6UHXxQE)>iIVZ^|AU5Q116Pn)(@Yu`E!&Ph+CVUh0BH``xJs@xS0xY3%+)A6=R&pw7-K1kLmBIJg!t5;pkVU+8GkJ#JP(vdrx-p-H2C`T?!o=8xMsq*~fi8%7})6TYErIAd@=y+e3Fl~Enz3zTxIL7KuE&A{?1`QS}pt#6Dxlj=SwwRHjnz$NxxEeHQtf|yA_Vv84rxQt{kwKcX(#uamf?5&nVZ2980LfvU{W5YCFW5usuxib@_#6yH!dJJ1b$3PmbSNc+p~#_k<@=Nun;OXNu;6~TO((coO6mNGuYK>NHHY-D!{}1@K=)~sPS__C3a1qRA5K?$FH;%Pw01HrC1=gpf$`Dd>5~bbXykmg=Fl$e$xlU&S10Dl+oLrkcSsbX@igKCZ7z|`wSA{`D5t7&(K31Xo)JIx_TF$37(oF5Fk*qxBBTfrj}(cRs29F_|2cXnjVNhYpvR$22tv{0@1Cnu_0=k^(NZj<jMvWS@={6VmH!q;>VEr4o}-PNVSpXVnKtwU%7{Dno`^`E;OY)5#3rvza)vBD>1r&ytn9HY*_!Lvt@)^)Y}&F}sX{OIlpHi{R~V&%bk)KAD75{amORPxM}lI&wq!;?WG)Wo0(9}9y*MeYv`WSOy-_TCR!MV*^!cR4{}ZHJ^o(&DET{DQs3ws_|M*v~^5n?`XsRtV;XfNWkvS9A_a}?A$wL~B^#nyND}AVX)Gy(L$n)q{IN>~(L^cncfKqh_BCh{`Pg9sR?Vks?vsu)8HeAlHws(V2FQurZ_UiSAdVA3Go`g*03SD}-v(z1|ZJG2mq?ca9EURAwqEe`Y`1rBX0004lKmZsZCX>j+;b1fxCQ%&e2lPQm5)4p<sNqsHq~bA(WuRdM0R;$v00s~S01Bg~79IexZp2-}SOW@MhinrWi_m0SE6fO~kUw^@Z<^8IBNIPD{7KMavA4~|^KQeK@hrR{E_2NrpSK#2xWb(k%@i!au2wuyGAFGy2Pmpn!b&}@QEo~B{RU7-C(nlrJ_lHBzo)?;!eC_HN|4KU!O;l%=13xRbd>2m{XXj4rLYkg7_v9dWf4Q^sX9^SrB$5GG3;Mqi+&LXU<7)c1aio#Vz^I@c(gs=RzD3Cq>O2;Gf>r-k<3hc-79}A)q4sL3dqe$^%+lZ3w`<Fxkm+}kqNqAR5KbKQ8Xc2t}?(IURQ}>1gs9JaIBXUIrJ@m0apxm@3n;<p1&m$qu>VbGG!yX-G;~mw?NJAYY7CZ*@=cuDnW0x8Cn&lyYK`ZYuh*2*x~{adnD+Ij@5{3R7UZk1y7SQoaAV7Rs>w43o2j=!mS$Lh^E7NQNZC7f_#T+Q$+h&Xam|HNEGL0LL{#W`2LH;=)bty&>iO)8VUucQDz$a><&S>LhIFPt_OG7csARsJ`Xlq@lc1-y-7XQb`y7Jd<2n-wJ1AXBMwuiTD~x%*+ti-)V6DKYQQQ>x@aYarJn-X=b2hkw8GvmkrZk9Hj{C|8IG84l!9d6gD<DCK8Nw^3V~hbQnKW2_vZbe%C;|cPmk!QM6tt>861LPXfFGs?Z{I3MUs&ft^+4t5}hzmjnXlZ5`%>=mQNV~bmcugCS=y>v5Vsmuqu?l!gjRvOPwQ=90A5=JuZhc=3LPdt+N|vVHX(kJPryYs>ZARTQZSQnw$<-*WU0G4LMVQbKr)Y|J`}YWQc>5ll5?k$dN+MX;HS*Fd^r49)FN15^|1Mm*p+8MdW>T=bxk`rqk{76xVt0O{8D73{AP7>A49?^hnVry4AbOTbAOU0A<F~pn}$p^or8)F&L?O$&PLxNW7^T=06X9Y?USa_7TxU=^{GhE3ra(HcYX`1EumzlM^Q+;^sEY_%H6qS%4X6ir7L;8xGw_9Xr*E(8k;j6W&(q6*ZMr89_S2ixQA#W8YJNiMLg}FlH}S7;IQk{4eTM+<-5}GyvF|#>lM}aq6?pN9C)%LSo<*Uj!?4M^|B7CEW>f3O;L$N#*_m(^hYm+DB9iNO=5znPI#obp0bSdb<_p%D@wr&X(&73Oc;HHOy-gfIduMJOA?eXAHKvCny)jtg7Hxfs)iU-A`?He9>f^kzI^Oq;Dy5*+blUy1ph14-qsu5>D7CT~_0)%|3^*+L`Xx#GDJ40W+Q9GfL`r4G?b1@n0BH!@?PwA<OO+@*8;77ULlL-Ny$x1+VuL3Qp}0PEsA*hXIltCgXwrrPjuqBMq9al%<0bVyk9l9ieoMRj-Fj<#9vOs$oar;bVF<ek~czN~lqWhHRhVo~{m(cUw<jnYS?sb^RS_s5e<Dd<M{0jKC4?*5RdLAgPvUs6a-DnD)z@ER?Z$05+WT(iP&C8V8TwIUb@8ANYyO;Ig*b+c>Wt*BdF*RH+RX4tt2<*|2X(7_bpBt3w1?YL(p$2r|!17dgmy7wEQf$sx3wkGelz1V4rlj$}-7Ge?IxvauFK+vP~-`n+SDp%;55mR5T%*5p>G&tJ#+y`)@HS~I9d`qfjx*|J+uh<?L@g9a3E(-dilEeBd4QZ&o4(Pwz8_P>B(&F_DtybS~{4zt4?R|HPa@ad)DGMv&OOXiD|&k8j&Pj&Hfd48z)f{x${WW*P!aV}O$*kO%q@gU)$xEvG6AEYUXjNKzH#uzA2R^5ECoITf$Z7BWrQ>O4BL3YA5oxm{ZElWgSTogsK+zVW&Z9SaCLD}acD&PUT%czD&mXAU^NCX&pgNyGME*gj5y08cFumx#M9x7~o2b^)NkF$8%+~8BG4o!gGV_r?5{6$^^jR#C_S=dt73cJ*no&#H;l+5#%u+agLem)M8*$EG5?>cbiS1A{ghFA6VjHpii=G?j}9ZR{LW}4jb;>|_l2Kq+JEB!n~VnsJ5dXtoeE{A}|wOT<U55kX_<sl!HVX6I~ChvQpEU)@piYkM`UbD$2KUzhZySQkXObRzNEt0q7Mb-S9My9=!k`~`wgIVLa-qy#tbuyvIh7<#x`t9Hz^XZ>&@&EjNJ?Ud-PgIlmQPML?n*5YoHhav>u-j<iAoY4~*^C+^1$UJkCTwBX{XgF16xg*5<)VmtU)N{}ZDzW<Wn3j{6^eM#J-d{kG~!9e!k3R#aj$5vd(7GLaVs5Fl$5DGX=Y1Z#+Bp+@KS}@^XY>By!@%*UQ8nFh*n)^#bS+fs|}U1L+GmgocKqPu=5?5GZ10Ee8r}vu(d3-wG?i>XY18%q~hqORtS*Q_yweJw#6Cg&l5Z<8qb*!8Tx{sQrsBfSh&41$S+OI3_uzLd#t#)m{iu)TaaK_BI=GlG9`^0Bs7(B4H;VhB>Qow6$O7ql(dD2jicHoK-53LAyP-_QLHZUNCn6fP{n|$>6)wISOjf_DUUNlH8;u5mb?Q`+!}KsChosXA6dU?<<Ppu{TM+2T;3Kew<8z`ztRrC_t8&p#@R5<8^q1wA_$djk_9e{Z5nB^Z?rQbFocMrnT$vNo0;gDEgsx3z`V|)RjU&&*jK;6xke9~9=w_>$OtOvHgCmK$M4TyuP5}^1lpLc+0foG^ge`_PMD!@&`On~zld5fPfSLANFy!V_;;|3(sPeW;WdF;_C|ps4Aru$CepDtAp3BFwtOT}VpT`OwfxZ?u0;)SY*Q^t_g{iw#u*F5#q<<ix_l7#JxR<d9h=N^-9wdw3L)aqQW?%fBxU3^vpS_5atxRAU=RVK$jg<;7_~|_uEyQqnTE-eeoh5BXbx80JSz3BcBK;|R?{yA2M!EH^t68jmlQlhsoCl4tn2|bA|H(DDhn;ilOmGW<54GQ1iR^B;?ZTkx)#_GM5w}C3f)OoXL!*EI$<rVv~SHa{67NA!c<eiCg?Ek_rb5=ErV8AnOs5=T6U~kTvycNZzLaKE<=av{1_kFjO_Z59W(@BQz)_Et#(fz)H_o@ZH@Mqz!jyLh||Q68jU*OTuCIu?O*%5P&*3~F{!9NJeJoTmIYYt9FL;!b4xxkHKO}N4^-UvL)4c<kRHnrj6p*jvGyIhrRAxg@NsLcE~V>+=KuCkR)rf*w2hu@?<HhoV~gyR4!XwjyB$mM<^vs+hrI@ZssSFno+1+{lqIZyI`Dh*htTd6$PnQI$ACRj*8Q8%RM^VW0w0&WeoHTN#KsUHsxm})KqXZijV#_pbDGqUl1_V7_T1G{ZhYs=X8~I3450!W%t_l|3D96>1KWQ7JS?<?X2HEzLXMdi{49Hq1g2XG42vXOzjYkD({K7`<DvakeWPomqmMzgqzQLgf`bT3f#DNGYbVQOZ`H}xit=!d(dTq&nAl^u)a1krdoGmE%C|`HnOSPT%1Y!%A2Ic*J2|-iu<;0n^Kd^0Uwg4(m&-3akmosv^X<lv{EXnop?zU~%#3@3V{c#`0kIko?V-9-{f)KYl!Q%qITLh9@m(JIp|ZCU2IeNWP&(HI65LJ7h8J!Bi{x%f3ih1U#jk<tuUfZ8rOHMu&s|=}=JsO%eFh)Lj~W&U37ZqP-hLqvBWKlYztm1^O&T>c&9AeY*6WNfq1zqElY5b4%+aRtwym3`HDh$g`iQ8h^m=@zaGId0lhU_Xwt4b0koEoFCvf+5x(~8D78e_m01k@~OGZE!eXIG{o}Kk9*Ly;I6cH?vGaB%dYnFfHzr!EDg)m_#r@e?5yFWByKWHDl?I0&4Xh#jjn?Vv=g>ImIIVw9yqOj*?47XE*CQ33(1-kACKl!m9$U1mc@Eo*um8!hFW^95pB)tEj*NrehD)(Ot)m0S$;jS~}yIx|mlY&})=N)|c<cUNLhhR_W+}wA<FoKqj0>rVKopJ774)hi0YNLUwi;SY;Rql}1TJok^RI&zvkwPhdJu$=i$umV#_L5G{GDjs=-ixY~pbW_EFx%qtYv6``TTz1s*rRAfz#Rr=IRNO~%4CPAq9vl>3!%7A+p6YFmU!XO+>7pf88%PZPEiq?%niO#MM&uBgumlJf`LX^(QO{rl52VbaweiBn)D$FRN70V|9^*)klzeh%u)>^8G{6e?J0anU0enpKD%5%6o@g@y4clUzz|0dIrD}_^2#Hpr~Xi-j<8|=XsRWJKfoZTwG$4=BfzPvSW+aNaZla`j!{myKn_56$$3_?R<O28y)G+@9N@`cVCnd1oC)H!0^Q<)z{NtJ(78nTaYc5tIG-kebzP20$CO7csimV60P_&Py2b{9NIn%U^<SbY;t@=_?KwdSgY!uDhcpM$!G$Bu-^V1yD`RW9O8Hv?dkq2b-&Qej0YK?5ADQbgO*2e~)PRY|mZXWIr-7j9%!94#BCgD7{>}?kWt@bbHt=>YEYpB}hsdRAIa;%KVL$O}iEE(mcSeP&SKQ8I{!vV4R{(%#F0Ag_`vCU)D4eNh3)9YSeb+(p@sL&m5U|Sz{9VOW627NzNj6eiHNPZJS#(8X2Nzn?K-SV*dD&m^Pc&&SW%D<dd7v3Xki@Nj7_!`PJuh#6(w$KAa}Xx5?{>s3gjyG=-j^|b8!e&q%YDkxJLQ@A3%0`kY_e?NiVoc#DFYI^Xm6U5suoyfoxSKt6a{@HzbUR?$V|7=LJUoZQOiE5CZOMJhdFqwzVsT(Ggt5oPzAezh(nrtHojoSFmgu4=Kh3Z$lBs0&uIby3z3f4RbQ}3$E_{S00U19WqeUn->9r+wvgOG9|U;Q{HJk?O$4<XFjzbs#;HZjQ_|#b01grvG+T$oXf!jx40;V82y1oeXycs04Q0@()TFhXs(LAnU#B1|S3NM#xu)Y}yWwC9iHld8sbXkhPLNWUw6KFgRSDA6ID42x6~rJc0!!PiVqhLpG&8HpPnNX)9FNVy+pgEhXNV9HR<3n7!XS-=AQ^MTsBgws9t;+xtr#c%wouSlZ$4xFZXZ4DjUyP$<jEZC?=MqmlU@S`Fca#%t|UU#UU`idilMkX_;)$S+ejl2b`I2<;ZKuF9CSB&S6xHk22JECw}$EI8)U(C%9Ujy4PkQ?Vh*E6FjNreeC3|J6@`<zEecJd%%)yHMOS}#x>E`onjDGi+8B7v2~Y((hnz;D^>kL{CHmcq`PHt!-MvhLRY2z!)9&f3YA1oro2b+Dq}1Zi`C9IZDwAZ3&D)S5&Y!o0AZgMpAtWS(uS6b-(Y!qotY<=T_OX8+csoD6Kev_bAIpH7nK1G@A%LS4E#xXl-H?E$Cg9YOM73v_h|^Eip?SCj<SRNLFJOEXeiI&~v_dRyyT$RG9?4Op_ibq!>DuIVQA4UCdq`KP_1@YDBnL>jk=%-dEdeSo35|;;l|s<8?cpdma0x4)LSmZaQ^4~b9bQi(XYe%_ZV6c2EeZ-&jN7FeagGvkL;VvYK}A*L3(rRBCuN?%34BHVI~e%dCy!s7G5vVOZY1zRZG?xhpj5m25aQ>pv1~1B%LD!22$|A*%!~MJ&?kd9&K7@TC5=_yI&J_goMLjNi>+3z*l%gxE5R|vLKHPKGpqT$_Xm`b$2BHwnCYhgc+I751?)9;tqIzKd@JCM0Tcg;Ul)0@fDWTN(2;SE?KI6msUcc{(ryJLo;f6{n6@gm)pLVNdjnaafrYP}m^+y#gd3!@Qm*=IG4eriUM;Ha_cR~t$QnW0#$(d)ff}acs>)%M@vPVq0&?wNwpd{`3AH%<8q*L%n3ICR@-H{@8U2{4+Lakz0EtJR_>1w8Sy0k5D;Jao2iH3|mo+|$^QT<wPC&n|jvL)jBILYXON~Rb`(6#;nT7~b#3tjU_kj=>4FDXCG6M^#C4(u0V+ZUkG3i-T8)7Xnzf$GweRWOE0vwrwHgA-~v?uoy{KiT3AyGKaVhu>Qm5yNr-u41!s^>8J$NjJRVgOAD4?^R0xkXWbFn%fv&M4NcT-kL70(VL3UBfazyi+4bc7a4Wu^=W4QzR`$0^MkugZ}(lqJA|4P!v9{Ut}d_q`^25Ehcl7V>Q4N_$YOKdmqFC_*491ID!%BtTu&|e^!ND1a}LLhcY5+t{P0Nv`O|Sv9Zy6()E9sz$`R1UHw7O*Fz_KYo1MOc08;V3S*DIc3V;<n02=GYXN;D(N|cRX9F-)*B7h(9me$Sl^gi0s((OZvPQ#-=0UH-*W~umX%QH8HuUPfEfb9V<|5Q~#A|qN!{dv%Z&f9|{;bWJjn)|r<PHbFh5_lq@n?U1B=j3EnwqmYo(mLEEK@Z}P{>~N8()0mTWeX*`vi^q3bn4_To|L44_ML~*t}6ucX$C<;`iU<iC8v_-V8@$qFg}~uUP1O?fFjnJ*o+(T|Kro`s5BpU+iz^a4oTE+4r$ohJo@9k7J0vS%zFIGkRRdNi}Wy`oQVv9~?MM0#<4Scw{5Qvppn!C)dP`#!l`y;dMAY?ZatJCB^E$Lpbm`4Q~gQ;Ic^*oHUCrNq9o_H2q(U9d(-QH#EETb-U|1BJWyrHb&&<FEKQ4<QWVaOuzXQ_>bogjK<xHveeR@s9e?wkHmVA{r_hAhU(Pdx^iJ2)Jv^F1p{WzqBpRM-r8IBeYu~9ekMYL)TSl!0~f1;_KO28eOuFZKk0T_E%ayl>`sX;@C<#Tk9=W1At$XV9Cv0mK{wffY-AICm-}px?@j19*~^35clSiUp51=wIjS~3=9v_<J;FJilzxw7@Dj~aRmt0f6BT*6N`ks`Zoq76bCW1yHENHXCYYGx8g=>G5_UTjV-21(%rt_m%~DLK4u1)(V(*zinRg&slkl9u#+1NGh}2S8c5I@dsdJD9n8`miFlQpetvfQ#vtV9yme<8F6$POhB<qiU-=K3ra*|_!+@0+0vuDYfFr=$ThZb<DM+z<aN04}AF?3vng=~7*rA{xA$sPLw=2o_5Y2<yC*YruH1?4GfBq}E9-ynRxn#J~BZ|k_?&Yaw0mtiC4+|Eo|=G#NNje@7!vZ6w8%Zm3AV^2O|NrIVm_NMEH<4W~-(4@WO#iybVRrM8?UCOmG=u&Y|_urfo!z4cZ!F_3tV^3@>^*c;=7p~?I#1!Cr26I*hk@#!>G7^);_JpomqZAYa^1^>mKet~kpHI65Jws&LMnw=@uqk-+Jry5#r!G^W^q0?UX1gm6qWDpz*TMYH<l|Mflr9%K$PmVwG;e1^BD2Yy5{Kk}GeaE|90=CSPdDoN=ac-s4$M3QO%6-}3!6t4XV|OP5!ajF|Ht{+>;QeR{-t`Q^1QO8U1o5*fb12WutqthkLSn=a%y|<)6ZwGMR!~n`-a~vNrKIuR}HCA4c*M@u8d7qGgB~jW=*ySUG-*Chru_K8aMkmq#=z5X(C`Pe%NRQVgOHb@F6ji1k%leC}B2(%?i*3@rOtXZa@5II~ahYC`$fq{&}<2v!_v=HXyh$`)8-5QET{b8`uad8)nx38s&-Y^-OSQ{c&>qI-x@4E|);6iC(7n*1vt-S!0fouKx6nNiT^-1@Iv<z!FVgRJeXJeo^8(|J9<TC*2mnD51=lA)?usA!KU7D4BTGicfL4ugr`_|0b&JA<~P=9*$;+YYN70icw#;7<Gd7$^oqH4eMZ!z2%6Fh{m)>NAG_i#-WF#M4zL^?pC!%Jg$`Ortxxtzb~&HnWthmxf%!C$JB{l&vOX`jiH%{CU(U-K9|g{m1wtB68;=Kfk@$4D-q1j2uoAM=basi?x1}1I$NJ;^bK&#qK11J6-)d7pjn%}bGi(k+6@yL=e1vT+MoQ^_YdN^{DGAdGVS7G1L<VkpCU?fkD?nDQ5@!`S{xzx8GWd&IMd+!C>8@%?TI^iIKi+MxPa*~c)wO7PQ!m36OZApg!j8n*C#=!6-oi5EeZ#dsf9G&n@wNL#MU`BC6j2XXY6}H>>`C%rX^KL(E{a_&u3>gN`D5F4Hcuz`z7iThvr@diJ<szuMu`=8y?pSkgeP$k~qB8G=q}zI*K&Md!>^gHfB~aUll)`j~Uu%ynB}*@S;fk9Ug9m<%wrs5zo7COJtWn*1ZG6Cq9rq;YYcN1m_%5han#8<4ao|&?B!YVs<G6!8d3`ab0*{6Ep3*@y=#_byUt^>$>EF1*QGhW33xPg<)5I65~D_bGY0ZE6J>Bajb><ZB^^0d=bcWXUFO(sddPAu=Lt(pio`Wk;aRiE|la$KfHy&CaJ9a<lOk<Fb-yyw%10mjJ}t>A}PFgMh9VWt6uOeUI15Y4f|ov#Bo6pp`eiyFyP#H_gvn&1l?AO#VXlW;@#vr*o)_)502W<q>h0Wm(?k;6x=fe3dA}V;>R+)fqQuR)asUUMg=fx3~Z@=M~Ux#?`HVh3S5vP`f88}`k#zdRk!aCc|rcxKjgV{{TZvqw%END64N%Nw2OJ%jtB1F!l5o0evm*Sz(wI(5kqR>LNhQpFl>zB@7~g*9InmIYL$T-yqo>Z?`YI|ZmrYlsRofK?5jSxp89&ZN@D#nP-Lr1c$1-V2lo97z1cZ@@fQ=9Mz?PO?rAZpoF@0Ng@rFAx}Zwf(Zhcb&ozpx7y>7;r)q}p2Hzza*=#Q`uKxvjw8@V4L5mMrR){5*s6bm;-p}qMyCep^(Tzs&-@!M<{|9Lg%>$P|9h}SOW!<3Yy#u$-8CgYFu~S>+zp5;yDAEyxB(P$oy;d;DnQDNY2(1fHUqsZYj{KKU>dFv8)A%!qidP+hTEqVMk(0wluE`DEG6BHnD@lC*mg#<I%$_y(!!MOXt;qf8Wy_SIas-0Z*wQ`q$zh%I2Mx~8JdSLZM~>R$CsbZb@MsPA5g^+)=ye}H8aKiku2A6@yYV}Fp3*0$%$_gbX|Se~HO=@U07bDE>edm<%OrrF=sBixR8RdicWD1N*0Y08RO6WGNvuDOX>um8j_x)JeLHru3})fpJSos?%D1b@LMhu8+6*+f*wP+TvQW$vWrF`~Nz{BWriA2aeiZG~vU?IOoLgn>Iu-BKjecUo3=LW3<N{J$z3p=0NPzvo01baWa^%>oAKu#H2bkgkz@m_EuIbQI?4G3_a|pKvEcy~9)aWimc|zqojXvZiQ91F<)x(efB4*1`1-?4z4XohrUU4YNR<PG<x>-)Q@J%1oqI8z^+3bqr(ozCG$ROykGFBEY3cgHa%eBMbD1c-0RfSJ$D5^&deal-UpET`hUo(4GETnr2hlFBQ&?cQ~oK`OKU^zfB>JN^f-1&`~l>#e2`pt|86TX)SWVoIvp_C?HQDZ_T^xB;kJrRImUo4;pH!<_bSHdAZ3#d~;*UEB$xX8s61=JGrXtJo3vbg}Zyu1u~t41HsU!7oRh@x278XcD4FE}lo@b^Y^BBi#uFjLmUI0o^Ez}rM;I)MG`kZalQR2ihqn8cC-*#>`tz~NjiU06f@1y~iawSHp0_lMMQDBLYTp_Y{r-(HdQ^gafr)bklR2c_P+?djKpSqJ0RF2akOyUi^-@4jlc?u<q<OE{gc$%@-TFr>JLLaIM;QavO!stHS!ENXg)mLf+5iVI%8l(Z?w*53pe)JKV!wwrgz*u$?B4oD6Vj5no%6fXSsLi==y5C7Xw@Y|rE%f4MRzi7Vbtk@gA`H4X%wxHBtzB7)uvU2}ieWM}ud{81i@A4=7*AgfOo%?nZXQrt65JQPrmJ3icEcKR&>OBaNoTxeNTlMyt&+vF6%q<d><81v4-$q(~U<Z12y4>=4DL9gP6LnjOD#DSP4cLJ-x#_zk>@KR&G_4Rny5~YTSnOY!`XP<ZW1(1)gTr6Cty@HHMYTQZ3M4ZXR&2-7d5yX&B=<hHqV8G`BSf_P86W`Hgnn}rkHn}d`p^80gegmIV%@f@&v=y?3f*Wbh^~d7OSY-SUCGN5D1Z>dn?RjzpBIW*Z91h_qNfrXJ?x4O2>t)A{4<ORxoBaGd}O;%6VI;ZIK}-0uxaWPAWMuE44OMvvy$cFw}T(33wyJ>>F~O`Z^7ijWt2fnUgWePP10;|l7`GKJFB+nY80jzHx{HH@#?RhQvt$4M=}@gbkT(|IrOsx7+r8QZS&1K^TjO+`{T381TZLq7e}Qe**2bhE=;Ngg|(hr9FLIV5uY3^ph>K21ibV=d%?rUe^+~+dB~A|yxQvnP%{?&`Y(nRP7e!M3|*`rlg07@u(xf&=$4oe+euu~)DIW>)QD0`c_^y)TaGob+JYN0K`38jvhU5kB1)t|;kg$=5-9L7x)-U#f*@^YQ2b<&UUl<HVNS&L6)b`$7T`-Om;>5Z0&U(Q_XJ+l9UKi~4}ktySSq(O$8>Y_G$j}oc%aM`@x=|r5O(uS?Q)<n(epfmMU-Qrc({E{qw<CBdhi@B$b!f}0$JQh)6>i2+RLjtAah>l?oa#7?&%x32pS@x&G?poA{6fyti1bTb^wdgZ(y}UuH)X?0Pe#QM9s5z;`|+0vxQju)z{|mh<=4{N2O6JURVk~uaR^R!0WAv5Qax5M)FQf0-2DN;1$<WnWkdRm%~uIGZ2_P|LpFP#9m_@-{xI(+bY0LSELCVW8Y6gKjPKqBy^Xs2&iHo<UF=Ns&TV^VsvR?8e0zGj}v?a5J;G9m**1{D-rGWmW&zBl3TafIOh)zQNQ&rv#PlU2rv8wh&jeMb}+wRh<WlfDf4U2+Sk`az-g-<ViMUK16FxPe@svxg{K-l>KbT?DO(2+d}$UJAbMIzOd+7tF(J3wPlRdt{N#gRrb<G3%ZF9=C%YA!@l3jzhVvC226IoEKx{W4OGFedhW&utD8Wg;ZnQCLQ^b=aYaelVagYLZ1O5L5=>wz0+a8qdu|)Y}+Cal)LO-|P!GMCber2ECN{df$ELB^<0=Dy(-s(?^Tvrd(CT9gk!jf=k!P?GDe6U#B<l-*0S{xz5!vtZmxVR^sB2l&A&!Ijoc%in6UdhD`=yM@CLU0~Obe;k~sVm*1V_L*3ap7~0l8PiEmhj??0w-AzGV~;wBt5jrw%VUmZuSBO5$9^9wb^rU9yg`)qW<wLW5S1S17I<zaBg(W&!r3Q632}5mS$7l&?D4MgKNTR)Ylbs1bS@+)uQd8%t6!O$~Q6oD09t9nV$$>B@u7<B<UwPEhMLg-u6!ywAH6VKR=Dh+v^N>Xq(HsaU7&E>A{wdZb@$!v%t63x_zuuKI0F%!>AQO7^?<{bMu1NPl>Pz)b4U7A6=_sJXR{H_-CWg9pi-HTFv^q97~os;Od|%;V5-rS3e8Th1nT)S`e-54%oQbxZIIn6PNF_imV2y)OtV+@U<SUW%>nlP$G>E(y818#M;ykc`au;h1RGL`24cBcLizK7AJ4Q4vU9m35Jt~25%+>Ooo1=DsBmS7Ja-yz)n{DAj@6PLH^2$p=>fKy{i8GhMi0XK^Y+!nWGLn9}ikorc&|H@@FuZrkAT$$glY)kys9(!>_s&=oZa$Uh|+aY5a;B>X>Bz{k+aU6e$LDU22*;uSf0%wvqW83XOuiTWOT>Q+OP>fbmG^R-)+%9|I9wNZyi3eqD+t??DCwE$X?BkCu(*4^gr`I#rY!So=VEq#CH0Ao%*)BX;Hrf_nBb#v~Wks0QEiK<a`^mqNeYN|7jlKQVg8Z-}iU-XfeviQOqME8(&GJwE!F3<wRq{|#izEK`c#fE|I#4AI<;RQ}sQp}{0M0f?o9Dl*wXnL<j`O|#yK2ezVm)rIL@H5*miCrS0oVkE)3DyWnV2{eJNKs>vWujs9#54R<+J;%fVW(_a=s$YEsFj)6*lI9P6c19~eN<Fx_N7sum>>S2G^@@~(;J}jeSynbQ2a8AyKWtGHZM*?43zu<PZIc*)6^V(Z)SgImt(7j)QUzkopS=9f;LDWV7%_+gyoTgCg_&*bTLsJe&KW-cwlt7%TX0*F;Uz_K$YW4wiKvgG_fd>u13QR=qF8DNFY8hn)0oNYnYEri7H<Sv9nn$5%edo;UcKG~?wZ%CyCLm#UwAGQP5d)4hW}TF%NH<3sI#cKsBY!z%iHx<#*`;&EJsZ~syVxzwZ8C{^Jd_xw4S6;H0CLq2qdIp(OwQ=tvDS;j=n#Q#8^muz*K*xpcx<S-a(V581DEWuw+HR=1QYgLMLy<Qf;aVn!H|YMLToO^4iK6tCkxXQD-g#9}Zx8EDzw}YD0p50>jyb{__ynnfmQA_J&4AYkq^){vk*|yia8J0S)qJD9FxfUslEr`Qf}ZwbVn5nda(AZ3Li;IPi`aa0_7Le6~r!dnZ)fZAGXqm8*1w6HiO9M5AbfbJ&#w%}J^ZRDRq$GE(7wln->hk1y*6D2PFb1O4&v<j0HXWmHE_h=*d$Qbs*@o?CX~aM{M%XWwi{tOL`W0;>01dkW{=bKttp7^%`S$-`8dKZI>HA@8|oT2uoAh+zR@O;wVUE~5cfVgMxqK$dO-_LlE2neYV`6&jn}MP#U$K08ZONXw#+zWfJv94r){75z(QwzG0Me1EucE8vQ=2ACc)R)M5Na&*+WHD{k+)@h|CtZCBWvS?{gMMHt)1IP7(^8AiKjfB<*JZg7=;@}r?0;3<Z`vo$Dx;VYUsv?}rwxQoes(jPC(c--IYbl^1BW5M9j-y|I%!?iZ2PbVd2~CV;-%`V3MV1cAN0B2T6Ah>;12ZW@wLEs{x9J?N)&ZHlgR+_a!M|JNl@W2LK$YF=tFoIRmL`|=SEs)7-d*#L`=$d#$FMOqSc(whbPT!7mcYtgDaMU_TPS*n@<z-UMLb<msANH77l8pk6XX(bwIvXUICiH7C2I{m%5HVg!<Ucb=d{q)$M>*;uY>ln4*WV!ErTCF6ytwVF{#nJlCXgI@T51EhZ0+lB(mLQuTK3^t5T?Lx?ShGGzeQ>)*~?2*x3#+iVh4T2~+$RYux1(tK?%KIgr%_v#8a}t$Nl+RCR>S=nCG7Aw)pUhM`FirAVj$nen|a5JR&i%wBvjI+X<<C?c1*w;m!jO{w?k<!wC$BRcxKt2BT?0j&+v76KJ0G{^y)@AQ?V5#<>3%!85&fw6dLWqg#Zo?(Zl7xP6<A;EyGykm0X%ap|M<a?8x+|2FWV_pgqp|ewk1phn{0!3Wr!9%qtl(nWXIlu%!(*Y)BP@+b3uvo3Shy4fiKbxa-s=a_-yf<sQ)+)wzE;nKcIuJc%gB#CVdhtX=bo2YwB!cP(W{?%x!XQji0Z47h={v>(2qaaf*_@Op7VC|KP}j!zIBJsP-NI#)?3%~sh8VlFlXwqQF99-O@+vEp9(8V#cnq&b%0qT5f!$!q8;v$Xz)Sf`-S3LPh~c`ytf#OPi;PGu#g>M|LDAh_Cof{^q)To4?Q?O4w))~-O?iVh@8CzB-G;}w$n>V>TqB%Jk)w3=Cq)7JR~M~Hr&Txc;#8{ca?HgG*WxKmhjlr8isM$>kdebkzgp~EfEGmo?5|#kn1s0Vr|)yY;d6G~-J=|8OYH_F8z<n)D#!}@$n6~+OmJq*|2)mF@v&LPgnvs3;B2`}`EqDx0@(oyR4dLzP3yO4G+m<-ZIPDS*WJmpl!0E>sK724r#PV){`p0jH!~Az8F1R)7y0iHc0=?_1w*_@5C%qf)DM>)5B)qQF-ulD@_Xc1D#4Rqm{<Y|<c_RH!jt)3X?ix^b+*@})C#r)gpDxT_p4aJboo`>Ghmi7H{L(t*6_S9?Fe1U-6o3MW$R&-+(b~Qea3*n%$J=@TAxDU#v33=$?-M~=ulj1_I7zLBJ3T;l`EuC#d}Ld$amfSrW?wtYbl-JXxX?B1-v|eSe%89lPflq29Fa{jEHfi$;)o<m?dB5vY>(<eT)t+7HTm{F3OOv*q(`Z%5I9T|Mg5ftP+x*lF#x3aeTw8<qMMQ;q`%LmG>M6);9(TLU)RxcJ)@;w<WD;n27u7Jqd0l!qll#&QK$Qhw+JwzjHkkWtpirwx;RU<_StBpysn9rNqpE3M!(?YgM8*aH~EHI3*$uF|_vdXmoX`LHC=5oI9E^PrN)~ms9+~FmF}6N8R#=)5<3x^0X{TL<$peWvu|9bd7e1Bax}IOTxjs%I+-q$u~87^lK7R%la??Dhm5?)312J4&N}vQzahc#&<Y8D3ej!A|U7upF=Vq7#ps+CJ7P!qslp@;BWTHB{UaLqeOs8YMIg9ChL5QXD%KP`7#}HjBr7NppZ!DBM2z6_Lzh_d++SIn93eynrHAP$1?qz$UV||I|ZavL3G5+l4oHk<+L-iMx52>*%C8%D)~eT+x#FHT;hOQ435S8hF}KDSx#79V1P17o+2xAa0t3RbN)VjqKrIGxi4vp`QVi!{KgDvwEWNA;czPe%y;vb>rmR|VpY`$7)<f(+fW;XiOb~!7lh!=JEtioAFE^V*gK2`c_A{EEQ0QPlJANTqE#((7BKu&*>}vug}kEWI-i-+=w-=)C6a<|VeT^VOLNbG?|9r6$$+L`j0XDJGX@JoFE?1yAa|xC=Rg(Y3n$dk9-h!-e=v)1hKP=~?hy7jPc)%-S97uuYs^;=y2z)}c?Ag5OOPo8+EAX3axr9Pk*peLot(6uMBl(uIG(ThBbb8@$0|h!$$Z=eVfnhMC(aIBPFr36Zv&)=)t|AuLrh{b=)s-u*4WQ#DqY}#GL?anr?ukO!0!PKxKh*temI;V^KzmVP|Aw6*<`la!I7U(UMWzIFrgw)<`J1e`pF!pHhRa@yM+0aER_;j&s_~6iFNFM&~_1y{lRaNC!^OREEgTsP9(TD+`)t@_t(2Y?I<)c7q~pjkHYS{k>#aoa;lLpAG&q*1ZepQT`N##oB3dOP?l#)_(q@3E_7h_Y-CRD7Ng-PF-!p~Ty=wB1yYl^3iC-I%zuQ-kd?#Cy%?A9jn}r%&-9%*kyc)EPNZw`+)Pro1F3bhizLc(0_{q3*<cI2PVe*w-FgYw>Q06srdTMD8jgX!!YdOA!RWkF(TbcaW;n$-oU4RlK78AAa3$WWz)?bJn_QY+5M4eq!jw<A8MuK}Vq%q8tD{U!CY!x5FrA~qhO9O>c)64mF5gvV2bH+l;4h097U-Po-e8U)<3uqA0;DEQ%U4mUQfm*eV}c#RFQTeG=(76YHV61y(-=t}q;#n$OR5+lo#|N$#YGnM^h>X7m{Vl0XSsTuZonsh`ORSDlh*n?NH8PzzLavHJ{3+GF_F<|^Kk?vN1(bXtIVk)TMqeBm4v$%TbQed#?OZaOnS;4Z(;2339`>1&B2JIMUU5+h{_MC3mofXax~a_x08fh!p$V=*mJhpcZUfJ$h<|*hV|i}MG=X>cx^A>Q+?#+Osb0SQkS4fC|s5Pph#nl`W_)*CKT01A2D+wYG>Brlu>9O++$z?$oDi}-nA9Gu}U&wwk5+iA%+>^zs<itYWF(^_&s%VliOUE)QLMn(c<V%q6+n&u~vHgqaS^+F{9Yn_8}iFFYFUyfnY<D<)X*l5Vv7#FTM&9fjC!V3;p7-{3;25M<I|(M@Ga5vsh6-AzCg5<lGV0qWb`3algMMPsMS=%H_LVUs))O(47`l(vV@_#AN{3M2NlnWVFT`gs8@DL<#8U_jHeePQA91MmtDNy$U@DoobZCPq_T`Xm3dzH#yHh`0FvQZP}F_87SWC$(T(T(@qcr?M`7y=Bi4amJfj=V^=tMOWPE(r1S1Gz>#*CDy1KnOc$a>q(D7@|GS-PF;v8J)<6yD(s@{JdZ14JlwxlKON1{jLQ#G&uWwHEO`T7fJ48>Kc3Nh~_0F_|LzxO9J*}LjW*g(0MgyZ{{TQJQ`UQV=H*0a(x)xkq$QqEjIqF+oPoBiZe1^+a$p8Pt(%FPNd7j&0js2J*>3ztInnMh9Qbc14y;H=K{0`gTxZsc^DH8-ZQ83QHgDag~Iao^)2bqFBNs?374~TbawyF~nTJ^wCo4d!c2N?oethkb2$$<*(8gUA4JobfK!Iu<ylGPxzTDHCTT7pua8?JhfQ>kBZ$d#V~n9R%zY~mqJ5H@cE0Q?qk+ci&+o0{nC8?8t?-=G4c$iR43MN;i=!;kGZ-*Q0yA%Wc_YM4KUYhw3BMoWP$044|%l9^DgRgDP!egvF`AJ470hICgao{2G3MAs(t?KfXnMdhAaC)2C8!}Jj9EgCq>rP+v!dHKbg;U!0bd8!*4^Z?0Ke)P5nJV-O=DvZifmf5DWN+tQdkyY=Aj}@6<R2I3<Wr=Na8!AV3tIXx{Bh?#r+gzZQ0;fw@(7E5}(}TeSwOqO_%Fp%d;qVGZp-;8;;qxceN+XIR*iWkKj%J$=YHPYB>>!4{^wDpm5)fXf>Z>GSIl*32&%SbD=ECg%XC|!D`g<419Rm{MBz{d3c6bgAky@1rE0N*`GTfT(oXiss;CX<XU*xwRPNtgU(|QD;K5umLN96PD8cLHDI4TX!b~L6796u~LiaSf4`QeeBCYQg?z`6-cXmeCw;)UzNb*_!7UeJ7k&YI7L2fvAgPVqK}LSGGfQl}U#2>lfm@o<4|4*%3Y$#OEbn)Qi(Mn`OF8`b~446QWMF65Q{2#w7FRt*r1Z@Sz-WJV70H5e-J{{?VqBU!X9QA~m3PI9_FY6#538D6q~&9i+>IlsIr@HFLO56yV+x8Vy6Q~()WpB9?}pR3D^7DH%H8Y!^0o41Cs*{Fy%2l#+!yh1SeC&Ang3@&&MU<rKZ0iAh9V37Nzu4NpaiAHYGkdFBuwTZfy%-tvTf+hRT^jnZm<&A`r%T#zHiOBk^Zw>Pb%aAZyn)*d%wuO+=+HkTCyFsEs$hz~R_lHk976b8XSfoIsDU6j#q6UVUY7MLOZz|%ed}!A|s9GzOii@i{7d4-l`&Uh4P=G`|+}&{(rU0H%6ZxdjAc^=i@G_5e5|1qLpx|M+vC-gMsMtAau4C*uW<C&6gR1KWga(pJn7^MVYpGYI?Xc+YvLs6B;^<Ad=15b+j52fVsS41M91kk}$6&fD5RvcDLX*K{0HUL8TQr>dW3|^)<ktSar!zcz!3429F>)J*;lJ7vUo?)e?jFCv8^dkAE$4=*fXL2#xRZY#+pL|2wz2<jkyQ^FyXkynh@-%YdQ$AbeRa?(1J1=(2tcz33xl&HOU`#mFqM9M0`)CEWkzyDg9BSUBOeI0Rt(56sjL9+a8Xnek7Gd#4$b^MK9PhDZXqR5SdOyN*cd2YBe<``Kh!rhb|BJ$>{|27DA{iw&2^4KkT3jiwkW`yAK4s<b`^}5fg(&p06YKE1|E_kC?bFrEB?l7YWwr;UlmhlRd6w|KtFVaQQ&NREtF|W*k9FK70;u-XoKBHY9k9I0k9{89Mqh{P6=)7N-0F^9GG{aLJ8Tx_7;vv%yEq!awecQ%ar|IFo7jIf>xM@fO_aCV>_FP-i>{7;?Vb*c5Sq~zYX@)L59PmtDih@TH_9C91`+NB}yf}Wlk#jQt1nj1j_(9OtTJX`eis+E!GK>Ws|{qMf1drB#+0YyL;vBOW^xvCIm)4x;r@FY70R}BO31wy##q)w=)+)0XLD<PlGwiRM2WY6uHtDk!I9tB1hgI%fO2!(DIFfH<frG0R6FcDaJ9aLVoHH1<ef{?t(`33{dtFI^G6B?=3wudW<F2YOEO(+HG+t$BgP3l5b18Lu9iFSBZx09kN*5Srjauc3a2%{;T0Ti$o{YBlIzBekm+6H@LksC0=49b!{+;C5&p~f+usARv~qujOs26S|ScvnZ+rMmw^JBt9;#V*i+lDl|B@#X9VPBns47W?3&y8_A;(RKL|_Bu_ngL+kLxJ)w=g;G2m{`cfb8lTuEGA1<`MOB39e_Rx8cbay~H1j%wD7eiwPEmiCn?J0Dyva;7#)!s?u?P?MN#K@0VJ2F76|s3MTT7tOh^wYE@0LluZ#b$0;0*klZiYr=RK0=R^{j?}7)c|AzE=kJ>ms7nHEm0rzvovFe?v5q(R87;p|09e3lRZEjMK-2J#8_LZDS(7k4|EW|nP|DG23U!Uafd(_5w{aREy;%tdGxY?$|25AuK+3Lzlj&F5ez67=clDgQ>zz_EMe>jpZ#+a?91wQ_yobCT$3Z0%2U>qdc0;fkq`P1!Wi)!)nj0bg7ZvXz+rVM5JsO(BQ0fdR<9&!qaEpt7`FngsV1?uj+42lnnE%TsX=yzqHkKf;R>9-AG3{g-JS-Qit+m-SMFt`(1qUB5b4E^puj@aN1RmANE8L)G-i81}hO9#I##A5BQUWM{N2N{@Fk;CpK>op|WoL<%x)xfQMWOWdtWtH}jwEA{`!x-$c=9a&xuo<`>x5$D_De&K${Uj>^hW(sj;IbGjp(a^_r%!O&{&f_tBIs1^ytg$sg18umoO};IQa=zvB61NiZ;RUhDRo)(F|b(^%o{+^)iTkBE3NZv>`CUGhzHlEeCta!1qg?2Sfw8218oyRs|kFyb>an8@~lKFR;uOubc{e6@yyHSaU6ucseQNHIvj92E`lKG|gYYf0?_aHGp(?H|4gubRT#sWcTamSA)3D2GkBPCgi3Yc%^P=(#qUBaf_!<-haZsheAz3ggk`S5nhJ|pvW+?*RA(woR37Bow@kD6C6DUFI=*aFDxk(m`fbMU21Qws0%!@oBcbGn5bd#b`6b?zt^bnZQFZ&_5-)YAoXUKrjCv>pljwNFs_7w#}K3F-ma%Ek4mp*X@G<6AB)eXDEYhHP)H#~wlvxRybG$=7MfRhOZ4QAD3@Iv-Utq4G?T~{qc?edY!tiAtx{DYLe9n=KlAyy?XHnp-qYv-=XxN9&_7K4l4*@;tx{D5Fc$swLpo~<{Ql&OVh%j46AtDQ7tC2EiNbBl#0R#!E5PM7RZk(`_>~H(n<o2O3L-fFi5Z96=FJ`4R#S`XF%|ekWbt=^Mh|mBANs<oNQYc_juq2dz+qArKp|#2<d-iiQMBS+2ZvZPI7oNql9+^+)-|L#kzhX!22@l)fU<|gzO8RJnvI|UkMzMs#zXck28q)#;?{30_=XYYoG+tJ7^_df%9{2{gq36p+p91X^lbGQe&c<arNBTz_mOC!@kHDFI&vwWI!zLGUx9*_y+ujP?oGNax01J_NnVhxX~E3GdenssBT(s6i|SF_44P#DeitdnTZ5rmNzFT|t;Prf(b*^>`g>EMWg!%X-kA~^4|!Eo9z~@Uc0cezo~nP77r#U37g(#NikB7J$9L9tn$f6laKaH08sh^p8B8*EY@S2jKq7Qgz`X+fn(b?_2vnVi!(hw+(4Y~9%iVW|AeYKV>>!RAG5^HIP=oGh7gSdmRrcJ0+Y^9|ZnKg5N*6tG*eGpC5wrZHOvFoO=v>WLs3R2979RdhwX&JlCSJY*wuP0xKJh+O)`<emPRGbR&dx>F-_zxv>h_54g}H~0*&|Krsr-J&+E9pPX~>e9NYWYtCNeW9HQ;0q0;Kh1LeyPNXebjPe!+YHo2WfNZw73zjjVtSGhx1+->5Y~hgudMBH~N?7Q(0UQOX68rlfM=6_JNoxbxohjZzRHc06OhJqAWRlC4x<3Vx2(YGa}XyVmG=`Jxp}oRJYKAg<p6)D+kM(h^vA0I)szOFONUV_&hf<0&-PYL^V(Vgdnxo!>ZZCS*Qgl-C^fb;6jz<{8tz|E+7|D3SJuXSEZEAHOR4M>1i)(k%EK2&Gwm9RqJo=@wN%_opZ}e~QVh5^y!Z6$@p+S3lBhS8lG*L2xHB(_|^9+=M(En3Ajk#{Xvtn<s3>^yV?JlnMH&&M2%MDeg}Pk;KOq>}NjF!uM~M{|EVxQEFw0;1x_#H?(DV($;6!(TW~i*n&=!d?O~Rt+4V5|By{i&hve0qBnzq8+%)@$&_gshz$@N|K9Z=G$L0_0ESdmx#%!_k%H~sCeD;`C-oY=4Q+-?SL@@6(mtN3+0kbdT{gN^3C;-oYCnMo1S16XF}TSnY6trH^<T_I$Cc%jhs2(8q=9FWRO>k!SMneDuJ|2Gi(LjS0k8s%8H}G0$tn^tR`9in6(CJMXLZ#kbMaxlQBz!|g|*IS@9%w>4?kR&JB`YwnYGx|E!Is{NVf4CtP0^abX(l8hVqNDJ@4+@z_Q)S+z4n5JpfFsYDygfF{C;%&#fPnj=2>TAQW>iHQnzeER(@`DWFeVq%57Y7PIhYPY))wxt;`TNKdU=&e@!bqJ_aY`)^_-$e1YQ-d|3vOFkL8H`{B9>~6XJYdprELVBgJg}07j#Fmjgp2FZj^pg>BGM8*{WsFT?d)2MjRuWz$MkhTs&WBw=LUNl*>;+>#pQ1!<qs%GUfS3mZLT?Oh)CPlb(~-b$8PaE$Z;QSu@B$)$o3lLO5$`L);2Vr4$8?*VktsF{!@JzTw8?izlk>AaBn9)N09xfsyi{j^-6zdzpME2GPF9JEMYvj}Zm83q>0Q@VNWsyy7C@+i1oGJ+GL67Inh$;Ny~OP-1a7XxBKfTG=i8e`I)E?9)=OODORz<9|Ex_I2F=x|;{$S9&WeM?XcYd|kkMm^;lUO|*`c=#<vlcXiNIh$k2dj~+r^Vi(FQG0;kKZsoxjvA76M8tHc)pEnT2emO&jl!;MV-btq!Bay$-Juy8YO|0A6H~kuNUh^!XBIYmr-SChx0e?MS8@F|pU{fGm#KK3(5iM{<aT9X8CJ+&1UBD&9q`5B+Gip#W`o%pMk*FyC;kxr;;s)4QXLF*SZw@{TouJyKI3$JpV>xjAVlVf26ZaJj+g)^?gOLIPK^1Py{7;lgX2r{N^jI)hIS&?fzL>C7k-Y5sMJ1uhG}FSC?foD9a?G^*8B2<kKbJOZ!66&M{aRZ$?ZYer4-EI7mGEDhY@9jNOHO6H;NcO`ZzY>2vMo5bqPMHcxKvcNl<lu{$1+mS+2KWxlPi^gBsBZ1<Z&YRsvXKITQAZXjoV2Bz_c?ypli1IL(UItn8?|S99kkRn#5g7<VCZ{#>fA!>1+K+tW)-@h3frz#nX<y%~$TbwA2>6@CwtejWD%vhqiO!RL+lB_+xuh1=5!XWqquWx(4VnVnPZ7d2bF64cHk~Mkj(IP%3=|2jOmvE#j;#fgQB?bouAqAIT;-<-$s*-?QZN?gNz`!#CxJ4i9qJmmOOJ}D3aXM_*7_n|ezD`X7wa3`eFB2wwQ*_ESn;pT{3816T*4gMqA}ZUX}3DV8oIf(eJ(JWH;zFcf6)d9!_NwQgoH`)o1!%C&U~g5$IG-RV=?a*ZZc@XT`Hv+VSs%oxk0aV35H*2e_2M!S4;c0<sJwUbaBL}(I7JPf_gJ`z{UQ-Ummt8N<^-AWdE~aHBF`bPa+3wHbolB5Q8G1Q5TV%$kjMsnCU$Mx~G=}BrG~Qf#CAw(SWK*5Lqd;nIfn4bx2+Ll=M#Oz{jS@A8AZas3Mz<dW?+46AlV+(rt9mtEGW_2?46=ne248oNldU+Apkq<*8eY7{Cr)i_tcPs<(LP%NPvrm1KVv_m~H>at91UQj@+1a14o|2UIDQh=1(B#)pa`BE;mlr=KW<4Fe^e@cgKQ@0|dK=JBV@cGlOC_XOcuAU#mm-Fb>ZgnTywMB~?EH@Czn^G2c0`Qmq!u8X{JdrAPOgpb7+7VtnZYL2CR*_KS1SdBE6P=7RT#1$(D!Mpuv@h~6&GZ4v45Zo+N$|YNiieIK{q<?It#)H0V4{TQ_!2(+?3x+_AuB){0d}ahSnt8{!9m<UnW*uxbxBlOMozo|G*B2lqZhGAMFh^sZ>N0Wx0##4n{^m>o8F0gb$Eb9MMQW6yVP0s06V*BqhS9oo1Vk2w;*UM)m;r~x+&BR+hc3xRaE8ZoZ~;9t;P`@8?dUK}?PzSkkugLj%>QF%jsac%W+Zs%E`%1-`88Fxe8UKG3<AI-rq=EYW&~7}QyE9Ts#%J4CIBGDE+)1<63wAIH_RAt2~R1uO9?;MA65e@+T?&O4<sHtO4#Bt9ANAVpjq#rmb7%ZU7nJevNpAbOTDZ`fk8okME$To#n}ZFMBVHdybZ3yyo66x3g#UuE1rx^F9C<`XpHNgWb>0=2Vqw9YasFAPMY~#gRzv8=l_;p!$i?-hSC-ssqq8vVVnAMEdBV#{Jg4(7#0~4wplklF4<|H)rzM7!~DwEH`F1C|AGjUQ`Ul~8-4&ar4ixHrH5Pyz3V0Ek-HoaBidVw^1JzL!-`EQR4&&89firmN+dx`JjCJ2mXz$-q8SkyV;3s*4)BwM2oGkCRx8m;GsP0tr(GR&ng<1j>@GGAa3NF(gY?7DipI69e-DN!lUE4s+rPX$oj>%Myl@<r-y6~%j6z80*aDEog4~=vt|AM+FpUwf@2bpE3F_C(v|KNvW81EYx_cnwEKgJLrF}788Z#P41q=iLudO2Dr6Y!9?*Q%3N-|cH=FuwP;6Mu3t_9Eca|&iUZLWwRTiVhXSZcgK@+Yjhbdha4$m1bz3=ereED?nje?Hm;s<5vdb1Q_FY&Nb@%Qbz!##v4^5N&C1h+!#{=$)Ib8y~+t3>+oka#9PlPow>0MhFF#GipH4E<wS3GU3S<q(GjVxh_qdW53?d*M~uq{ErSKI3uP3bUs68BEtJdnP=h3=4l5H@vtn<5&KnihL!0GZ-R7FnDU5PqIEYrFI<KzMFXy266$=aeEJ0<u64(XKw7#e$SWi%RMMh|3X~{kl4ZyjbW2g&awUZ@xvG&CkB!TsKGm}uX2y&$K(6}I%0x0CMQy2QZy!2W0!o~8!guOLvtmg!=&4koJ=1QLC$K(yP(IE*h5JwHWPkb{j_Ycl#1#RzxQ}zE*5XAnG}TC?!g`3#apu*fW%1LfIDHY{XGkv0vFQCj$aeB33(*`JT{=8s!qyu&5YBwaw>A={Q_@#XVjc^Vm3lNtXNDDZ=7xOG^aBzXn2FGFK$ZwH7NGc9j!a?(`%;b@0{W~G<TH5ChFKU;rrkhpmLV(O2MExV9w^t@h-_X2vkC^fNq-O~!CUj5SPMx5Lz5cES*?qd(G4de?Zjb9M2t}?BJGFZ1S@2)?vfzs;3WK{6>scQ=_c43^k<pK1&|fIw(3WWnhxsrmbL={(AIQe1Co74r4$G^s{Y0QBv_pRh=a@Z4r4PaU**@Zo-TO$@H+Z?nAwJ-HgfEVt}ITsDg*($Qx8l~m;2F};m1PQOKsXEOqUWd&u;aEn1vdadpG?FnQDN+v1!Q{*|fFfsl}8q&-16y6`U!SyW;oNwvJ>`=#kp4m=*isC#hSYxn*nsI%UYXy*u$y0Uk(c-)N3+se*2}Ga7^-j<&6F<|{Y?T>cwE3-8v9lcxa0rkdWb=o=YS6T`4&iN(11G$!I<b<s!_y$Qjv(#Z#gD<LcwN{x^NwPh*Dr&PkS(Ow3)MvhYT>;iez#6+bx_h`xS`Ew8Pgkia?)Ie;g7Cd4CF!0Y`+hqJ9^JE{dW4D4vlbjsEdsVl{LoN*DhsT!2x&8qX%B1HTilvT@JcWr$srV+rf3OJ^>6jMk-%?NTGSWg=@pG;sEE9E~^dVQ#xGg4$NwlURJR^~}BJmRI7Q5R}Q8vw&7Iw+4iZ~}#57bR6_DT;ZpcrS0V)|?PbR-TANEyfZgnZDiAO<*V6N7)V+z&t!x4*Uk3fq@F;xR6F*33^dsPBnzQUG#7SI37cS{AJ%aRlA7nmp-(t^QiW5rk!k{fr6$EW7zD`jiyVrR1yZE@#&YTae+^Wz=;P{rjD#vwo2J$mm>%OLK(ST!N6T2Nk#q7i#oPE$|^wj<Tg2-KIpBM~j@}CSot-O=MXXkd~V_V-^97Zt0L3U5{N%JD-A<2!Q4|V}(WJfy~m%emVFdx7~9zDw&@SrzF(8rJ!wpT#5|ahqd)~Tz0wVBHm+#9vZ#czWLB)`qM`b8(>ti6mYX{kSs_?49n?CWY7%O?8DfighKnB>2@m%Q1^A_NJ0J>&3%t4u=-B$i0BW=i0*)z)UA$0g-S=aPU<^UXH1YMxcee_fOcBY$LjSGJT_%uul))NyvEg?aZv$ut76gQnK<+FvjSI2zUtPwgq1S~6DKZ?&El_cq55j1^nhkY#r|&x`h^i^$peD}xjwVnO`T+VJ)us84;K{Sdh`MK&hF)U^MZ9F-MIC#cJSag0s<A-Z585Xn?Qb}^z!xj3Eg#Xc0U$lZo7zb22|V8U7zXTbvxRr!r2twQeh-w#21?-$fd52Z=$eqUJ~9`&j!!M;6^%vv`3l{6fgZ>gJtfK=qL1LOY9VOISUI&|3U&#2Kk@)W*23Z#x0H1p<-G~B~<x*$#pXFa4Xe@dmv!qRX|VPi=s>gscVrZX&`gY`t`%I8kQNOXmr9?Zo-ZDuRkzlkAxcR<&l<mh$I|y!%fm^a325+OYPxDtI}+bR6{#{Xr4XSpdJUf@OS^`Y35-se2PNwblIWJr)FN}a<wGaHbSXZd-O%e&qN|ao#ghc3=Q8!p@(F`?hEwEC_|*`dK8+s6;g4C_;;5D?!s3ccdO(FanltKCWYymT?H?)Pv9^Wozc&1j<1RP>b7@sHkrhf!(rJ1!4Uvs@j9$~#D-Z(9K<=q8(tHJJw(T{bPL&sL$Fn>$&tMMw{tb!i=Cpah?)JKbg?9Bz@PgabF3R?##U0xfU>P5S61To6)0vQ`}~Y`as|M;%yW&J@Q=|rYwVTE+Fxd{4gmxwH%rlrIS8<a@J*d?V5!}Fn1@U;Bo|i1T(bQxzIccwI7InF*8jPivLG~db4X`TV|0MdD`OxcX~`F$!7)vT7s;B7aB(1pHkSvGRWk;(^zK&_PU^1-&ZWIOuX1NX!LQWIoYq*#C&r#8atbQ6E8Ew8@+`m&VXQ>z18#W5_Bjdv!Tevd`+tN7!}_FPeQ-73I3P_xs?v{TvIDad*>i=>a##^3c1YC=tjp(pi6Pv-VunLzZ8uU~GQsFqVsk0Vm>3d&<S)6!z6l4d$YzlOMvrsIOMC_ct!9N5Vk!}1v44S4pcbFz5nb0f*b$=+^UK@@vZ^IpXU*%YP})uGaX;-zs$`XXjOr}4<QmB3M(}7QV;;CQvu9#mrpqF08pKca3h**di!ADG)xY$62rnyYY1h@sqbJsZ{-$*xVL81{HQJRG*jLTS;J_5hKx%K|Cs8yYG!RkT!R8@va;iOjwZ8<O6jRM%a-Uxy{IN<{Oh4{xl@)>~QRC4Vo0OQ$CF^%5D?)k7BZx%;V)AW}5OJAAB23?^%$7t9Gn>!=b#&5@z-!R<Fv<8SQG!%8R|MH@+bGFB!i)K^<&QkKx47<bexB;AGFJ4aSDdIAF?}R7Vy_p?jA!6QKEX9)mo|u;Jt5$Fd41lbTB;`fA_GpDkfdk(K-L)+?q;O7=ts{&hv->?Z5EbpCx@-YM=4(mp?BF$VEH`Sn$nR>pu{;sM?5HD2ByitB2{;=ZIz_|)+Q_qolOljxS7F{N$*@aB=Fs{NEy?Vj7Y*!`;M*Gptpdlf5kBv0F7-6>WHqYc)DTLd3!B+ejC<D5)e1mBf0Zq0KuN&uCPRVc_iIm#)kUzf&w$&9nE(*W%CgZnJOdoqG~b}uBag@Se`vrte*KnIT~7qan1%kd`}lr^QgFWK5M;BaN0G#5iz!lp@?;l4dEinc2JC&gS06+NI4u$(KH)MJ>%Mycqo9HV5Ld5woUwwb8y&$NCc2~Jl`RcPHd{~bkcGt(YMriw&lBhn!$HqUX>=U##uS3p1@MGtuul6TITuvuW{|+7@(Dp%k8f}I@lFsCnF?ROll3PaOLIT(5>KB5lNG3F;L84h}+ZOr)E96AS>FcrTEkooX~dUACGOGt8aq0I5(3qk8E_9a_cyoxU7U7Lrqx&aJ9Rhq6$}CTWM>m2Hkb-#}9er0w+Bb8WVSI+2bZkYx6RgU1PNm^@dsr#<zaIW~-O1?_W*o)*3)p<uszlu~=6taP`2gAC3yY;jT7Th}c@&A8OhYBdZ=+G?|sCoq<J+s->Q_j>K0`nqprpe!wBS%k(Stxr<a^sl&}WTncbESsf_ft}AGo!i3)T2L^P7u1c`quuUiu#BfAv|C{6+yWI0P6#p7;UHuin`SJdFBKm&?N8#NgfU(6%=i@scv|_E@i{jCVNqhd1<C3D0^c-B(o1&3v#c4@<w$@QnpydfLjtEz8Ac~ZZSyz6?-Zz&Ut`FYhV?glvg-nuRyc@1ZQP=q~eNGhZupgQriEHaHyIZ&WP8(#3+)Fpt?1i2^RfdutiaWKh)aSirq-IV)9G==`*4D=wNy{&FrDlP?RVT3>2;5L1a8IBO2utA~{}QOFEDzCYc>_?@x5e9YpYJR7f0#VCtqDa_q!;d>+#At_Z|-+0R0380LxUb;0`+iz*Ub79mQVrVN!eQ64%DZG<6?ZB`XLYwC7ra_vH}~8kSosHKC$tE;&V`7E<f^u_85vOH@@&&$vuQuL!}r-6C=zk5FagUx&o=dC~fE8xIUo(fU}34VkSoKoD523!q#Jw^*`D#G}h1}QqTj>jd*!J6+M?cu5ywude{m4j1JC8j&=gU&YReRdBZAB8t+Iyo*QqedNobh1mJWUq;O_<6P#aV?Xew?4;8_Pb8FUN(iJ#5S0h=5IlMoo5&R8RVr@>~OO=LAK0qgal;(eFg%cu2PKd5MIBXnI2J(dZnZjLqzs^%mW9NYxGbk|g@*C~K(48z?y)zZmYMPsf%Gyl!zK2Q|PdE{+wDNtg(<Z0IBc`u7soPpC<lz2udXpEt>USh2r2l7>pE$YiwU{u+{8Ff9hm9queCg>UDl~ccGpnkyR31_#TO|+#!V_Pb5T+Z-bxQfYfecR_>kDz~YpUOScVN+n3k6KAM(=cb`Im<TV?Y+*;fv2=0nvpynil`s<zxWi=*2rAY?Y)cIp$1_b32~dK|Is)W`dZ~p&1>7B)27fT|%PjSiY>tWilG!VqWfl81lDCyB|z!Scy%~n@g(3J|-K-EtF-J1R-At<xkp^3{FLUoY`9m@Ic$nseI44-a$u~Fy^^Y3vELQnUSMH8sHbi_xooaV$F1}WFC?_hh$R!6`sPEdxXZ>*yMsj>p7I%!Mi440?2wPAZT1ZM-|jvfOF$0@dGU;4o=_BRhfPJBEuJmwM)LlT;_i>7Y$~BD2Ia$m6NOmbhDJif-AB;je8fbx7uK?gA?k-$3Xr9$uON#>I46VxQb{L45ElgkHs`cgos(=lU+u$Q`H*bDBSGDu4D<2kawR~4fu>R7l+-tZj1qqSDY_^y`bGagH?9F*2;5;6+bi`Xr-scXC4;-SU~Fd_xjn-C_t(;GViF4*OA3Pf|6C(AA~!w@5==iP?8vF+zK3KF7?;}f!h;BNmM?;Qc@MChJ$-3cIpj9ALm!981@0a$3{5OCSiUGa0_%IisJ*8R_K-ny`^BogBuL8@`zM)R%CvCw71F@_ENf$pZH>GTc;Pgs|HAJ5_to*OB<ViS}>$-Fa9csveMXOyW$byHr&HLV44i(<YZ`5<HK#XMhPmoBZhAuBBQb&>KNr~Khq7RILxZ7>57XStria6r{%1UMy&dTFrf}D7Hx`i0SQ)4bUGOf5Wg3|556=_+*-|wC(*6s8ZO@?Gy8yk$7G=P<Z}f{%MBAo!}_9hr2BmwJV5i=M!+LQKVt0u{&>6mv$#{NC^4lXsG^Wj$jJSoYivP|jB5}Yo0@gSE6p8lvSems61W_$S&}JmovpCcGPR6bS1ydiK&`@;6KJIc`3eRLs*#t+H;W`WiODTsm3$(l0HfI}OL(_pB9@`0k=>{VVan$AY)4>$mO0uvZNxeFH0z0V&!FGuyJd9q0?fx@%ZfoAt?IaiXhF`A6FQRUlaZj~HkdY@$E3GpAOL7ZEpSQKl`$j*h;k&N2pVmn=AOfUZ#0Qi1*=&N2sTWM+Nk_l(lz#pL8Fv;8hOqRfOKh$n$>gm=U>a%P5KhSfNMSB0z)$x25L?(lP?kFUJa-wZqfDuC*Bx3mm)#+C;6tTy^+R(+FdnbhYKB61u|%0J=0K61U$$LeO~Y{MtSUVxnt?Qi1;@h-t^{G68mf5T4Hdxub~gGQG%bE{^yKujZ_jMVlPm!1_2JqPG0Yt{<2LK_}f0J7V}V~PaXW(3h%)1z$OrOd8#WT)h>R6I&7axt(6baGjE^SG$(;7S8^^%Pb?Dc7--IB#7K&yPRA6@n#)>fy(K5`T;LdXl^1U5!3>DOQ?h1yKPl<s`FMc(gz{E{WzJN`vw%4TWJ7us*ebR7><#!uyCy25;nMBW`k-}g6`2*lzvaAlbeiHSp+wma70*hQAQ1n)Nk)l@0Y#)`%krdZ-WYDSBc6>eK6-EdT;xQH2GYlEK%|i$?VjfppV$>>r08Zh1CuGgy7TNg<NZl|UAk%r#c>{^BIta1RRN?Bv-7(mYgJI1t`!`Gxq|xAK+=|0?@@IWMKV05Fg(X<RWD^W2fO|9H@<~B%#CzL#F@_cMagy0h{Y%P0TwJ~`V4O^^gj>2&y6yK<8soa=FaLU{#|mu`7WpaN<>4o$eb)rE^vizwQSttLkx=9nD@Z88V9<!ma`2ySqEJ{s`bwYINoNfJ!f!k6BCCpW1n((ln1={o;f={&X5wi%Qacyw|%I=fbIsSkJPl;Cap<SAQOFZ%uDVw9RstnsnVT3@`Oi*KzQWE__+uK<wl(RMFdE=-Id;qI?csgYn$dLERbin4<1c#hq^Z;U)d10Kvka<&!tb=r`4fs+zHQ+**_w+h)>83A;VtBVjIJ9BPz}(N&mtk>18f045>#!WQ6qsQVt?#07KeXQ0gF26vk-NHKY26%3AC_`bn;$*#(gZF+U*Xq)9u8WfZ3Z(qw)ScFW1?eSF)o?#FwKQ=2;b1WC``$Q7=iI2oO1Z`@@-x!@juZ5Ukd5*t?boI-VhnJD&*WoRGZm{!FZbk*E$@<I#k^Id6HXy2h+ISzqR^<Yj7Yw&WIl^(+>0U3e+OC&F|g<yoME#kBm*gv2wkbe)ETb;+4QWOxHn~vY!!OINO=K7;~9H&XT%yfXHCH#9G)Iz~=*J%QVe-w%Ri`Be!(swx_jBv*vut4mmeYvy+Z%{G}0Q#0ea@yA(a^=^CjlOoRevGUGL!BJck={{*AQ;zMeI(7buLS{|E(3bPfFw-Nkcip<Uzy+vFSx>|bjuIy9~fKzEKlCPX~>G==RS=BN?ZL-3H??d)sq4XAalw3E<kAjJz_R%cX#*B$nPEU10E#F!V9jB7f%pC0yF|B0#=N^T+#<us5Luz7X*EYL>7T7DUS~bh}fVPCxi%&6@dJAjs_0U01_g^J6KaI+Hx&;m;u93uw9tJR(oL4C?RB|>p-afuwZE6g{u;QUtQ8Q^=AYoH##<6&7jJt06t(s^})&w2PTLdE?ltU!`z@3Z16TZX0+g7gbY}mfWZq3P#qnQqr<M)U``1-prMk10uX9I-Ig_zW)n;YHg%Ok-Jh2)iD0VxgBJ{Qsnj9W!lMy}L7&XTLDXWUT2N%nCC@P@C@?Ffl@k>Viwdi#kW5yxeoWS>6AmR(x<`Dxw8t(eEz3HHO1$O}XN7)0`g^Tj-8+?{{^s{z`Ikfo>TYmwd~oCi0ojcB;BbuS_o7FH9I>N%jVQY+u&lb2w-S+Nm8tyCQ>ga7T}|BQww|^4+3pU?df%!mBE3ps3bRGJAEkvq-$5^eTCCJWH2_pXcc-fpPU@gYN;qk6c({D%{H2tXI*+Wh--O)Nx|N@guD;(7&**W&cXyLXeQiE!{id>GjF$mc2y0_~uo_nBZGS^4bxKFsw|hK6I5U&SZR>Q|R?f||8*sLxvHDY6y{*r8Sy4FIVs_g4{?+dnFEYMu>oq?2@S`ptVsJy+jg`=%bW)6rh&CpyQKwIL1AcvGrzc@#>GcEnIyMNA(50V=CI^2Qp-s&O-6fVp?)&h|_VO)<64hBpxkmTt{Sx-1CzKDzDY?4htC8+8);jixAsq0@Rs8;<Lan-GuJyc|)Xn!|Rn1*puA2}#)6H;O7RvQ^c|X5HDpNm_H4#;JvUwbaFVkhRar1MKVz$}6vU=CweeQ{HBRAFGbHzxd(g@QD$%llm3R^`R6)yA~%jIMCPLy0)n|Ahz62CBPCKL;Vv=9she^yXbnt4-7%|}huEQxL)?cw*Z{C?0=xqPl!*e>}i$J<LI)F~q@a#}ItLSdD+jO|`FxlGF4V14P^!jfVCHKhUU+92z_Dqu=?`o!aq^F4BKDt1J-ojajYx>G9dk?Os@$1LGv9?VQ7tPgRpb0G@`7uCBL45hrqfY2x~(s3TtYkcSO`=#_iJG^Nz_F}pYWLqvqYylm37AmkT=NEj~AP{Iu%i{Pj>!Vh2*^S)Fa(%!DUnH(kk371u>uH?^E0f4*WQp3!U<P9wOE+fR#M-U^lcmB`u}JjkfYLdDQyx`!-|ky=H;Ai1x5q62Raw=uSW*@Ti$hA<x+W2$H0T_o^c4XN8ZPW~uayqSb&t|oPN!6Ar7b3@Vu*i2S!HFt8@+kT`8-AE!_Ide1bn}L6`jU@{+|2oy#D3e>(Z#M+5a%cejY1UAW#LmFJ2oU9_%eZhfpn2xhn<`fz*<PbZf~v&t@`}|LV~}q8L)M?8@dEtGrfGNddmK_WhfL^mHO}7$OVWGAR;)q!xKuV&o!12V`{X*~@nNy28tP@vYgi^1rkr`7pSDv|w<<&?b~n!jEyWsQKLiV0Bl=Qeg40wuLJu449_HObHfo%vAw;vpGP4{bfS_=9Te+#gp$dr>ZT_n7H|Iw}{2f+0|s+>xvfG9re4^<;%y^=q{fpC3Z{oNe#s(SQyN}G91`%cDmm(qw8+o%!7`(*|nnPj!JmZ!b9}OAY8N4=OQEQe|lY&_Wt2h2VRZjc*c<$je5l4bbx?VAWWjZxLZyvK9i_#_Z6X@l$ePzaJjHwCWd2&4>m_W97>29vp98nZGAl0y(0Fc)dSnGWtB8u{cWv|_f$e#U-pY34V;`zDjwY)_j7e5jE<xoCi%F~xttRbp)=AU!Fu;jrE{t}C-!vy`7Nv4vQRFHWnJI_Mw7r`i^O#CMM6gW$4Xtgqvnni>AHw<LS{oUHf&I#s;+gb|F$M3RX1)OgUMdcSR^Cv>%qqK)tR*!W|v_u32LkdzhhVm%Y?<)^`eEwg@i6s0!!@67$5zI|E7fR%}z(YtSq!4&vR%#*+9e?<BK1fFwUMl>$emfUDjrw_ru<^j`1h_8h?T?_ui}Geii`H3e?T48nU|R)X8?Hv^8J)J+m5@XY;O>8f=HK<=sH4G2Q%sS!|J&Sw@<%tHy_~?p?j*Yi~uh$%fEjQ^~V_$7@uV9%Ga*pP_VbW`F89eBQoA#1GSu91w0S)u0;jS;LCI`Tx-TIW|~j#Ap#K^r%?*p+2Rz1jaZyHXR$X!nf5etn7S)wsUL57+rrbdy&@hKlhY>1J1UN)>}&GR=T^CZ*9*MwQuF~DI=BA;e486*f9S{ca%b}(N4*qPEl_VegH?EQ*uh8dQJ;_qEZ=Y1#6`D-1f3kkHiwjrIRjYqztLO6fD{4wocW|qIsJ+eZ~pjT~K@_r4o*qk}Q^-m?R2jrMYan=725K(km+~p%MB*%|}8Dg!+XrPV=dSPIQwRM=Q`GIL*1FXq-z*$W_h&XTW??gUa{!A!=-Jd`Jip25dz1MstJ^5j(UwBJoqSv_yAP(AU702{q?7eFy!1ATS;0a$IG_%kgk%=g&wa5x?0bnYfrRVM4@prDg&shrQ;(%-;`rS9wR>RdJu2xY=@I7y7}RIJHUT&P}6zm%BY99?^*BOIDBEYtrVsTrL+8$pCX!FBe!sbJAdR40ii-yK(z`nq^zjyx-KPODHR5LeER3(3}?#*ZHWB-cQ%G$*sSnR2g)R*=m|IT~a6;XlfJcrRTTg;n}VitJc0s*`S19C2iWiBb+mGNL&_9pEkz#Qa&ZYX%Yp<_OYC)Vv@>rb?W=bhSRo+=ltt^9%M<rLv3{Lukbw}&^OD6Lh70S4g`WEAbMRNpZ?I@uQ(DtARFD3?>zrM;;w#56?9yxzQjUOeRN}PWyN}qkyCD<5t%GaB(k)sV%gwg1L!sf0^KV0wIL`2;u$l*?qyOG-x+P@6EYg5qW43MbyY}IQ@3P<nomQy8kDPH6XeSFx7Kc^UG4{JlpCX*tR&frB}oJU1(PrU92$=Z<l%TQ7z~DKn#mvCF`4~`rAHKEmp1qrpTgJlEFa#HlhSmH^E}58XaP3cd{%oYH!okb)a}qUE+2;+uHhpL&~zb`+a~tGy+!DiaCaN@A#=xC#uqxsR$Qvq$`Y!qz<+$cTN;J7%Q%2;ny8}z1|G^rKYF&q;bt2Z_LEpf(8n4q0sF>P_w$yL2ORL5g&53m!$!~pyWq@Q+uvMs4`|2@iO4IZ{o|gNh`e*ak8p2d+DZ}va8SV;G`Rz?5OS&k!O?DL*x*4<mWe1y7JkJjz^wsBJU-3$(LF*i=OFaF?R+Lmib1_n{lcwE6$ny2-GB@##f!^llCOL!yM1}cZS*Qp6g6Xd)X!zG8e_MWJgqZk-gJ%ilncln=!P*+J;$vQ8`5qcDH|B@-s6=**B@*$?;eLHlrU%W(%a})yTBmND0mOa><Taabt+Q-lMrvWXbI+M?_9AYip55Y$%5N5YUf({3wd=*n7aR1w7em!b&K9W6UwcHfV<pU*j1Oslz?5hk|3LvepMK(cKgv1M+&Q$d8pp!9S!oZ{}}Xy(>6G+EHfY^dY#^)1>n$NktzDr<1G@;>xnuH5b-7<?tC)UyVUl|?8c$r&TO@X&dOsL3Xs1Dk!=aHyr$TxHaXNq^gs16WS8aT&wd<CmL=U0XszQNW-|wAQ`gJ0CQ|QFAD9w`LAkOk#zvA%Mdf+64zU0WPFbWi+`8DsaRfX^Hej50r5(Xp^^v5_k8|7QpfQcP8Z6!zu`Z2kHRCigQ8M&2I6nuBvgIyz3O5<y(2P)<;xqzPm(p})5#A*EGQp0QlZwrFycwI`32t>nfcwRukE`*-kbT0q2WQusZ0{mX|JY=U#0-3z@i02l;z(nm6<kPs5ODpf*<aYso!{mtdM0n|E+UzY`1R!~-Fs5J_qPjKH(+s_k@5fyxl;JPnZK;ayd5J8-KF0}UpGCkjNiKKSB)~dw52w1$OvM93dQDEhlUpUEe$Iv3k<B(?#~XeKL@){9C)UeP=%ozch|CenykKJM9d`%6;_~}6oet@CIQc9g%zu;$}~0DJl8|Yl{GdMB@G6x6C$ULeP$F3PlYx|ElMU}8{d^563PkquJ6qm1;#ArNp`@Y071V8(F0)!4a!)K#(bWAnVi$|_jX#noG)cGXQ?4y;aaA7+d$gmq<{ZI1~LbdL^F|RbYND+>Voi;XB6#bT>_fNB`Z&Vfo%|@>iwal^tXM`yytRuq_p`PRV6FK=JEY?k#6G0!Ss|<<cGdst;TzCGtv$OARMtKukNgWZR(5>tS_zafKLqQN$2%h*&2-f-C$-lKnE&bkG#TTCNBgUfR|nNA^UARj{s2SMno3`2n6~f0Xq&ABZTPr_VrQOj2;q5*}LKwvJkk~ellNtQ2r<it=)@sld`D%z-FXJMM!`MY%$o3;G~%h=C2~ZtgE%r-dRnCM5ikE206()^v1tclu}d+gcyK!{9$i}G=5~J+S9`Ue49F&O21m5;NFjI+o)e^%%FOSL{6guvm~pqfJ>#R0w1QNv3rVDKF5JMj;OSG84aVe4uL`Zve5{O8eYB92azq)jh_C9`>eJY!F$qpnMJP5CatjpG`6#Y9FEl%%I0gXISR2qApq(4fnPCCOm&1u)DY+GQWi#qY2xm6kfLDDsetHQpTZjrfv9hS;(@<jINpG~Kgh`(=#Q>B8DMPc9cy)Ul{qpWVpz66{7|hMXKMWMX$7)3q%eaigxdhDco$is-ej1%bjB8HtZ|~s>P|J>NRP37c84__$65h%J)Y*0+4e{DyAP@bbbLeIg?Y?mEabQ_mlwdLmNSMSuC`deRQ5?fb=Lb0)F3iJU8+Vdtrg8kR2A=RzA~_su9%8B!M<R;NH4q}QA}5U_m%->6Z|92fmywrPW~UW+C{9<J|P8C1+dLV!T+TV4<iC2uP5nD;EWm-B;U3e_QaL`9dm9qXtMPl`b0?5<5w)M>v*k2BlS;kLE_tTC%a?kyN4M;$}8Vo?pr!Z;Ym3urN9-UpN@hgO3JR6@-^Fd-VlNk_T@ci(hMHz^l1VhH7<bTN36pMfO*x3DdPRNs$3CJ#fKXb&Oc88aZd@z--Lp{Y_YRO7&jPG=lC}|$noyY32uTR<Zm!dA(DrnNA41crheC2V^y`=Jp7Q)&mkrIy9LZP3E4g;6o*3SfIS9KdSY>2oV!K3q(+a1RG&OYYFPX?(041Y{anA%&|SBFgt*_<g<!c`obTEfi%E1Lh%?ATDiymtg3HJO)jV-p{QlmopG++vimyvz?esHGE6>rOP4<<zuzp`I3ls4Xs#x7w-ET*499fOhXC-EhTUf_lajfiv>*a#5TDmFgmO>U1M^AeeqMP5zOuAq?Uj=;|YwuU;?PLmip|Ui}gdJqN_G#|EF(ER7Y5<S$;LqP_8pk)ujm_P`=(pr9n8GeVKt3+WiGk)udc&}WdM=#oZMX(Kx2WzheNOF`FH8;YEWWIPPzhlBiUF(Y3wGz7x7?wulFs}>{+6)YcAZJ*Lix0QEXu@pJ_W;@yY$Fvrwt-VHQAzp@<sGFwH~fC{H<3r=oc)czdXoEM{AN9e^};Hbj%8hzp6#d_%^RkwZ>S*wQN|~G2vb`^;AwTmB6rt2bns!NK|>WG+Y`{2Qlty>XP2X`#U|+M2U(P9I=(VOFQJ$S_?+TKnT96vh$ot`5+nb-Vd()Yp1>wNN&NsgE8VNqTEKyJO@XJM*{z|ah|XmaowO{E5y_+_7;Mb(c8LC<Xujf6r8l_DeBQ7Uzw8y)zA;d8CVaUlY-x9BT^3XGa;{m)UH`98v14n1oWnD9^K8_&7-}Axax8h`Xq8jX-354utEWX4%?6i{(}%zF8{;aTFi`FjFbhld0iP$slFcSIPwA@WaF?(kcANP;%S?E>pJ@vj)81gswkcH)Qvqap9fvr;81p<8g!*SAk{<phDzZRiorP`(pD3peo>3f)=i61D2F6IG>3Q>;pr=gC5Xv;Nq-SFqnh0U*3BX~CJF4@P!NQp*uPLXEPfGD$5BHRt6XPCCeJuXBC^Iov|o-IoR_Ec3@Qcy7#5|adN8B`F$Caohbd&Sz61D8ndU1jaHrxjQO69?6kl++>d4=8uaNsr%>mC|N?27EH-Ux4v#vZm?nwL$zXy6n-GJsU5t3<?*PA5gmvZz#dmu{My3izWpW8U77rA!t7YZAU4onhEcdlny&O&Jevy{ccYPLrCcQjWefR;6ttvbqA*3iZ>3VqRX8pJ9{`V*64ZJokS&C!aCnMN@w0jll~^ENZ$U%}@ZlpE^hDvCdoRdK&;d5%04_J=&pUQRvA#YzbR_rIgUx3KL?h+zJJr6dp_C6HLcw%T;OTN}15eG60ys?gNE(*0L|o*cQ>vQ|OX9j3ICptt-BpmWn%c1K36e#56d>^n|ZUclWXQ8PtFi4`y|jV&}D%DXAjs;Fm?yKQ^~Cy_YWTK1&%{NVA{eov`Uwg=@%Kf?8l<jdIZf^ZF-DxYiAh|;0+zk*RR1H%VnykE=GNWe;^R#vS>90_8~`p`_)HDB<Alesx4Q37(`qCpx6iQrkglmKl5BP%8KtOLFv!fG9}PIBsUG%L8G+XjyfHvRNHN++VaYf06;Z7``OErTn3Eh5esqi1a?pA$-tO|0)G5N^N>Q-ZMY!uz_fnTBH3XQtV&yL~J;V-CrsVPKHulKb^lyhf9KjtmBB<Pm$2JAF>6@agYaye+WOxb5OYifioq15c1p?hQM+d+;jK%Y_KG%7uzSo(6xkAOc0XDNKJs0iD;Xt7SwBaX8g=L<K1y;bQ>M<cAWKL4pbW1H7tzcBQlT$K0&0*J6HIEcYYDWMW)O#Le%F!i|Ft(Z%CJ{n;ti0)G1bGx(7lwD8kR0j5^~fI6J?vH4L7YYJQmzJ|`fPr0GOgHwt-Ckk+wFuIRV-615J5F;iWf7n=Pzl6|L=pr*=^xA8l9@cyXI(*nFOWl$;AyL(WV((AX%Z>N~FfB|-TqiO6PRD!?HS?pN3mQ9{BSugCNhpL^8<hN+2w&Lx&BRb-NgFHjZA>Q{gU?Xq=T+(~x0SB0(9m!-osGXh$dfRzR`s%qy>sg2F%y`|x`)febqWEaL?S?<7w8{wX`#DwGqH$}pBz(sqhP3$tn^V|jGkoINdNHml(DviWITM5XcI<y-GwK=Hg}!vea&5z2zvLZ5HAdOTsj|Qji<_qp*Vx`I$L=$-3_%N@(ST0sTT4?`mXfEDxchxcEc#vpSVDxs^aQ39R-}7DzkKtJ@#zTvU3HhR>3^DCOlKg&!#Yr;fjX{WW&?)W2$@kc--mdBhTaJ`Spkiu(laDZia^@%MuU<La7&Fu*mL=aUc`4P!i<cMf9xVEQk{`>RV5)?4h-hezH><ei7@j|8DruNKsV0c<WRhg~xKmUDCZXJ@}k(`V}Sh`^}&DkhPese}v@7p5%n}@q%(>iwBQC>6AA=G@k(+@yN^?<{|r=Ln%K97?>2Q<rWpbC4;OmkT7YI4is!sPT@8~F6j@eD_8qwt-Q;(?NVpYtj?SUOIUJOk}*}d@00tBJwy;T_1|Q{UoUS+CCh722``h9TF=xUx!z)AE$)DP=)A7HX<!0M7@aHMc7*q4j`()=;>zX6<zsy@F`3P@giZD_V*So}Fj`Pv7qF`aCGyb(WLs#TvpBmbBc<7_T-%N~Q#g29R;dPk4|&nRX&O5C{wZE=eG)gVukv562u}GdNBiE?(s&^;f*(^5cz|74d{-+nnO?jg-IQPG9sq`j-a2|wnP{B}4!W(pONRcefH8_qMtl!3l52hqJsX=0&Eg{X_%2B@l>X%LCpSkCT?Y{WEF}e94|##5e(Ow|$roqms*t?$y5xT2Ns~Z29jnn#ShDoV{`<TUmwKO-4(4h1!!SyZjSHI$X1!q3VNMHMJOCD{4gASxo85&jG%OLd0(5IUJT|#V!~)MkRR#Z;S$a_bRzeVKk)g@3!5K`*FuSPfHVQKkb8K{u_w<%dK!B<V<{Yl*S&dPgW?t(PMU#+|Tp0>#ymGJ_N1(uh2Jx2RWj=@CVvU|Hd{cGjR5$kd-$cijm*W${T0{y1!*JvUE~{Ve-B?twKtxteocYUevYiPu4Ue;nq_<^<gFGXj_;COFM`IIZ_826k?p0s{3g|JAIVI(q8s#3>OCLwAMIvd_7P?j0o=0`kN6SH~;7dW>kW?4~m$?K`;qwM+>|%qzVGxZ){UWDU#y3U6xR?qrMHlK_^}=x`u^0TOtc=g<b<l4Dm;q0Z4Uzz2m^H}KeP7(i{-kPhU@_7#e&z`-gYB4|wwf1kir#;#y<z;1SoDW-x+lOKrsx#m858ZhX$O_=Zr9^WasiS$t=?|DIQS?7Lh8EHDxnp?rSl)D5Ua!^Y`IvQ@XD!lfHB^jS7hDV7|Akp6QHC4tN9~xOjE5_UmendNq?J&FZt5Wo0?dLT`imMoUvq!@@W=#th-!v;aigMY(*mc=acRjwmP9F{&ObDizrZc0CEvfMigpaA=O`X(HOl5QU%42mV_K-Xt@2lcE@Ly?S<;&zFhm2A@IRTbC%GiW=-`}apeca8ApVaa@2@|0P$(q+aK#UlC7ym@4ZPaz|&x=z*i#kxt)q!jS;R__JEja+mWHl<%J$v|LlLv<1MQ`#-VkUuN_jh;S!G^pT%u;8a(Ra_gNh}op>46X}>`?-N*$0+`MN&A$9v7W`-MgLUpnKBJYe^bU}PnK4ApK<=7LuSXDSh_jxyr`QkKL4^yaA5djMMMKs=q=`IAuvjBgXk-N3iB0#mvGdOtodp+A7vUV#$s_nm1vd40l0cjuY3wSBLX(2qeiQ2^mJLTOc-amnk%|!gxo`oLn(JkE3Ot=Rm1HQxSqtd!TmS<UuGTh_ppHdmn(=IL(*>a4rgEib!dn$1Tv)^q)u$v8DI#ywUT`j2&EG&Bs*RL%TMzQw02o*Y!EHEyK_SN-=sFL9mQ;k27gpU2DPNF$NzdBJx^_iIPv8I^^@uSpvFStgU<I;Qc+!7ID46d0>Ya)FB<PgDY34Me$TJufhW*jKi7)i#~10<OicPybwVF+;=6&-Wn>TJ5Q2GW}gzUCrTL^KPK@A%1eN>}@c41ANc4R?qfyL197_~S3~K9oJKnPh2>c%=kSvk}elj@DzydipXo6*QD^HX|6?S@p>YY7hoFwDm`l^zT;R^Im(EEHku>5h5DplVac_D0@roraT@h&%CP4@98YUAvJ9LH!t}>Vs@qM3dj%YGu#1ni>(a?u03=ZYaXWHS7|rlbGMH|xRKNRYRRX=);;_Ss-7pr`4A(08O2AzIbqfv4LLQUxQuW4B&c<2;A9H}+OYgX_~v;2G1sRFptV=h>YoCPk&<Dgh6RtfHq@t0t_RurKbARIv^_uVr^p}y?_m8%Hgv0<g2j%|PzA-0P(!mj82U2LM}ysYv_UgBCxXE&5R4rV1lWN=xC8{$+#!a98?;O$B^(y?bE&H!5I+P7QZmO8;TFT7x;1@io}kB)UmpS_3d{FDmg{2LL}@hxd=)JRW9}}iRg!9+Z%5nqMZi%WWhbfY$Ez2cnJXaDWFcdRDRF>GYsRJ9rDSR|K#*EhxXml57Ap^%S<}wwf*AoUA^<w69O;}_F{!B;F%v{13EEE0_`M{cH6A*$q&!4PmeBKe1{Xx^g(F{>L#=tk4HoY+IYqgW!8wJ2TCz>|6$@p?%%bo>n3&6Na`OLufy{9C2!4PkA5QuprR{K+D8CWg2R_L7b0s;w0=np`-@+v|KA;*yGj4V*_tPBZiQ+0>m`CXB8{Yy(CIrC$kn;U|+%MvTbNdvHK6EA^#)P98aaBNSA)3FABB3H3FH_|1h}Fj9#&ECru3k;mh`=46gH;1p<;6l>4%IqQz&}K=*TS)Im|JGikHp|rL$oSTuPITdboLT^CD`W~(C!VH@81oAU4hPG$LG5P{hr5NM|9PY2zTuU04rg})@36#F8P~4B`GbUs{2z^r@IlH?66F|oq!YoPlF&|<A+Z{xrGoqe9u#S6nDf1F9SBtZR0GI6c{L(RJ`oS{8AhUtWSC}G&<*fL#(Y8Cf~Y70CLa`wW}vNWC<>fkRoidWCE=dw<)`1ISl~d_zHT)E<~c3iQUO!@iOLsd$uTe&I`9CBKQb_SoMfF&8@5s5$JU>IpZ>NH-y%!@`s$=Ceoj$bEjtXAE`JfIGdm$^%dO!!?po|XCCA(SanFsU1IU}f2``;*lHDD1j@@v-NN*v7}?%jY*hTW?My@YF?kTHRveA#{YnF3aVkx}6H$c!5*?Bwp8E&o_NbzZaMiR>G%yI{z!U%1xQ4MP2VG=dPI)u0o|BlRxNR5}s{?cxNuJWx54|fT=KV&mNX|pZb{y7b$<qK??7HhyXz@<1SBTO!Ozq$0k(saBGJoLS*1It@5x>PaWA&8m3Fi|d4m^6p6Kz-OTVHV>0wRpYd&4283N*wPZ>v)YL;5H?oE_2BwE^ZrdKbOO22ZkYX!Y{b(?|vt97iC-9_D359w`<jctuw9i>DBx?UBzZ$zD=nDYHFaU}1c4aUzRTLLn6!RSrqv*zqn}iBWhArS;;3jdKV&i4;k!K!glu4(OzrS6bXtS%PF=2M4a8utaB4*^%4e_ys?NwTEd95Jmus%iX8r(1ilgRwe}(4FmN<@w%(5oGJ;q1I1xHs1X!kKI>HwY*EO8(4ZW<mkNj4dyFE-ErwQnR1xY*cX&vi%h?QehCQqHDyC}?C$Ym`T8OaLoy8UmW8#j(3frd#)ivOgih!fhqhi};l-~+t?#X5=+ukx}CK%OsQ4s?W927lCWHl!ZsJjfYnzs|71`A;(M{;pUs=VxciAhZqgPt~0lPm(jPz%`Vl*O&R-Y;lP+ZG^sN|;gX9qP+&G8x5QDkBIdRP56RiWeZ%z>G2~Gis-uS3UGkYpnZrltp|CCT8dM)dP1j@j|DACgK$XU9{x|&fHgM-nbeR_<@?0A#;V&PW--v9p+ys$N+j|^Iw{gjskC$^i)dPJMB>#-`aB_HNb&>A^T@t-m2m&(kqm=op7y0?{kVyVAv6Yw!{7$-Z^LtRNDX;f14lIa0&;?J8r4SY<^lB@QkFQt)Fv&dGjoEHwY%S;1vQ?1vTKGquh~3fMFM!*+A@!-9_@$<+AMCK#9uTe4O?+8mB18Gix`%jmA#hOBA;srz+fPJbJm__6Beu@USencKV;z;hN%zC&x*b9UK87GlEJX9&tc<S<QeUVdn%7?Xjd+bPNmZ9sqU$*V|znLFN~5@aDsUP#5=DTzE8Ip=B^S!HvApM4{S0N>U>=-+n6B1wh4lF`erc`5G<bIj_}FK6gcNeI-eE_MA0j$u%M|rO@)iW3&FEZAy2Ozpb<&_{v4oxa=X@Ns97)_Z*z3+XO$w4U42^H@`eR&-z_j3=}rq;D0z+55`P$`0&)j&lSiT$`E~Nz4;Fywa05E12StL;ks1lljv4+ZYa?OW4P53X+?q!a2u`Yr^|gKq`QJg)n9bP)aD^tjFSQ)&_+w}4mDgn7ouDm?g{J3ra4y~$D(?`II@s@oqzya23nhqII1x45HK0g0qO=Nb>d`<5CJjM(UNI^KuA*7ngUwR7z|l9U`jjMY^F-9z?ODU-Zs+r>t_~zTbP`}29?p)L|07vhVm0)gT}X@uKGqXQ{+|lg*7BJ$|Vwbh%)8iQ|WLH_tdVa{uBfc_o?q%ZVxO*O~8Yi$O`DuE1<t8jf`TxwCJ1rofgm?I5~opyS5C7Kf>tyk2hHZxUq#vtW^Mn!U678QW1f2Zco*5x)~cPL_2i=qCfsu4z-v1MEh@J3K#!EE4k(uCyUUy=j$@C#KumC#uLP{UW0P7zv_QzW%RI5ZS^Sdlfll%&e${_MOR?uJ?@~VMv{&U^3FHpG-h;MrV2WhRZ!r1qO)N#hCyd(=cHobKqg9`$gXr`Y5`<75+OY71>;iL$*bdYU5+VHg}>$+k;_4&w2;74hf{yG87D!^i+oh4Gg7bhB;SStl?PZ$`y7#olNFh%Q$WiIHme2T7n>i$l~S9h_!{D_3d6BK&yQ&HD7CJ3s$G#i;0EdE=P_?v-<)DTpdH3#QA><0M_V_EqO+V)B6LZ-H3qbb1M#b7?Nc6@?zX)9=V=K+6)Iea8RN!&Z1a8r!E4{-ncZTbfpyLUjxPAHop1zGK{P7UYd)1n(8Icf)%5U~1hF~~=l{W59v42lO5QDy*ahJjX|`aQYRpu=AxEA@TP$>5iDjo@1{5#Lg*^LGb-SFhk=X0qV+Zq$juEmCujs0U3=_zxm^}=}ka#n+re>tCE~tOdnC*<jxehb0mh<a}AUg*&i>kr?dM)Q|Bd|Fa6#0G%8Wkv_h%bDz6V1h-=I|eT8^Ty)ld*fJ`6uIpj$`b?C*9Elu@1iwM@9ha?g55B#*f1Sf8SfY__j)?t8Z|#LZ3VR5-5aXwfa*mxwL(aC%8;>QK8EoUsPymnMwxcA0=)2An&y+z(_uKRZpG$>ot5+?vZ)>#pO9PW3lf;d{^aRDa!m-A@iR@PgfQ=qRdUYq=epqjDLz18M+gi%glSR`RF%~LLyJ(b;oIH*!ptAfh0PDY>vdV3QcS%AvjRMop+h0)x5i91n1iUj=_lNxZ5(lqJPB{h8H{yoNhNB_;t9tO&sQF?QG45W2uUrI9VTraOMV(IiBI<<?{{Xm@tXo9lQGZ1aa5P$%lfb(AN}&+t%D0Cap#m^5^O544*b$!<a_zx1g;VOR6P;o)O4m41~m_9}$@5SJ=*JwA)Vpc-nE@B&0@q5Y?$Aw1Iz5V}57KjX|8pu-UU~;}2El>SvjO@sdfdKUQp?G;1(xR&hQQsauifuol|jIl<HZ*Fqf!mH*o++?Xwfw-qiytAF$^zO7f#oA!$QY}%!)GE!JLDsQ40*u^f%O09E=|F8ocwz5RMdHXFyi}ai~+x<z>v-n#aDvTc_msA5}G?z54-dw%sjx1caRvMO;)Ht6}!bOPh_UEnsDm_d-$nxJQI5nH_5cYbls#U9_0hcJ`AcpdmzO#N1&c4Ej!2>14ME5a%^8|U&p|b}^19}4RUdVw@aBZrDY$|);&Ln-T<Se-btbY@q0`qaLP?&07unoBek!3CH1l}b9_Tini)Yu<(h?I4a>=Wm80zDRtWvLl1xEgF5z>&i*=#hTxDq-AJktdO}#<J)`V>|`!{=wY<D(-K0ZO^$B;DG3;?4fRkJ3%cue-UEIn~-JvQ)21YT5Ppfa_jq1fWyzUHk-%;Zo$!8!Ru>WkFka<av-C$Nv)(HS$twI>!AdKSYNzK1f5YjP5_b%GT*AE7WZESsxj>H>#)X2v@152ii<|Ue2wP8hX{3{O=H6&rW8Nj9l<RaCWt?C^E^TgO>`L#FU#3c9|WCVwK$9C4U`bky!3;3CPVf6fLYXXk?w%b-VCQ`DqQtwfzJ4f=qKH0xF4Wm|M$wo<}~voML|Oq8<Kv`3j&I-yY^n|a^C{;t)Scnm=N5lh8Uh|M{NQ60)pzk&HYCgPKv01VH|(cu#86w+Topq_E$T#uswLzv7w2Y`xc`jIJ*nkT*hS6JUn`P6KA33CsEBC_g)AQ6zw#ZN%E=eWVPD^4DcPjdSvrD3yEghonVg`pXtd8eq|1`1CDWTpR~ZjY8aHu*VLYHhdA-^C)y#zad|QOab<nEIz!y0{GiO%S$DZ;N#Q7v^M~)%#BFe976QLT1vKS7g}0rTF__Toc8#(>Z`wSdI#I#>^7#X(=VP6lUR7%uc4mFS6-sjXXT!8Hj>h+Fnk*bLYisfuyWydXATGUO#ZY!XLSfUIqQdquBv8P?*e3nkkSbsU+O4L>1l~WfaIvzqhr>s7YYuJz)Hu^in|k2wYM_uhd)WlDiWMND7bBYuZd{cbOaOVl0Ppz>PmjY)tkGHQo&-8sEN@7WDi|LvL6R6s7q=b1WH6U$<nsx)>8-0YrOAW#GicICu!#k()wgB;c0xx-LMtP=;{>GQv&W<apUpHI0F<25GREA(Cvh$Aq3%lJ2zQN8eKrs5^u0{ro+IQ>(kHa~8F_<tKm9GU1rVQBu<u`@O?eeSl(!h9v|r&9g4{q^$}YsYDvj9SgbAi^TaKAVfZ>&qO{9ewL2{@eANDgNAb|zhQt)o53)!8h^X#N)!8xIcBHwp$B7)f=3}%5s0~a(z8biAcw3yeUkv6w$i8!{f-e&(%oXFhmvdW2+DCFg~lHEe#8X)pBY#_b1JY-sNTJ%LW9U5iqc$IXT_-mNB?GgtbgOvrnWnh}9r@&V#)=JH^k~1}Q2E<~Aao{y&VtE+TU|6xXKaE+6^6(LM%Win%64w}f;o%<=?fU>mL@k{`O<|*mow=gLp<upfdA5C?5VtMmMdcPvbi*%liKg1~?&%Gk*vpRAv-Ny;M+B$)&G?504F(fR+MC@&RkEtg$S?LCkNE!+CWWwAW@3jm5`HzgBR(v8g#}H?KlfZs4(@~`%6YZ+z#SUdVC?ubfd*M*P{QyVdfEqA1=cR{oSWL7A!RG)zfl<CdT8I=<U6bIrTKpOLARvdmi&gJmx&h}Xn~8BrR^sb-&Y_-98(L-MmRWm)8pYHq%p&D-l5_BGBSRc490=;#g9l~s@(g=XbRMrNm*N0Br^|c+2ovHdI0Ffc<0-m?*n(&nX*rJA`JGF9PdC2hBpn}-X(3_ELL;q=}n-;^mTjPrQuX1Dtw--dFnA`NhvUicbXv-BM)}IAh6bxw-uJS8rlsbN31W-r+QRo47z29Sxf4HUq4s>u8lZ7Vt>XnlAk{)i3J;mAoAQ1FkQLml(+a+q3OA^yI-Bviv@|uBDzwmjOqYIg|m#d$5j;s>hA{R&ml$DuJ+m7hL~qcx3CjCkSA|;9RGiCDmq;U0Xbz~Q@x{bKh$WXw;ZaB_(k0j<+Zr_2R#ev7wFKi*^_P<c{%=feZ(vE-n|o0oaPKfCWbQX!esrE?Ft5NK)Sv_-XFhq985+Tw#A#-#bY4*7Fh0{3@gG{0yA{m;hQ|N;Scn_nFjuyQb!#IK;4N8b8Bi^7^dypwzE}<STYS5xhq17s~zvY_WG|~!qjf6o&gjHaBN13<*>Cm1<LWU)Rdz2n1EhrDtbwm^cU;eegBGKURTBglWPg|U=|w27g~L@(0}N|QjmTOP#oKs3)gM&I3&<iB!ZR1`h-m$lxYwu+je)$Jr$aTf7v;!$Wsu&G;Xp@9119+R7q!ah+sMt+?3dgmeM~(GQ5LtA!zh5P$`Ivg%feG3)a0!J>zZ;H`gD}?qq0O*DQE8oMwrG>U?)z>W+T`yl(M<Hbw(RiZ#$7bC+KiBEk{VR<2U4DY-)`q0RkY98*bz7XK}$lpnGn0QwFT2H)#k3rpYHP=3eSZJ4wTJ&!3d!}pT&zzWbO58rKYJJ}vzR|d_*YJ>B1%_5_=J_{!3wWy!KyAdipp0~-{Bmq`VA!t$MA18|OG1v**OX2%)==k<4iAj%+)*E!WiIk#3foWd+sfqgg_YJTo=|Rbd+Y$X5vub(IZuHjr@c$E^L#kUP^oQLo=(WoYfDqEE22^#;QUQ%PEzH^jxCjcM3%oj_Q`X3$F`>R-Zg1O0IB=r$eN*hndejf-&NzX6_HQ|*liq{;79PRJ7VdAXNHAT{6gcJ*w@n<`9g))l>R{Z9A2?QEnA<v8WJ*L>_M+w_f6`t9zSEY&R;lz66-iiG2$jcLlAyCWRbdX<xQJ1Ej3()6a<GH77MYs4B#!He^9?K@<_c6XuY5s3bjq7Het45ebIeqczzc6;c-u;6<|^@X;I@~5Lr4-_P?7oOb5Vfolrtf(Ggu-J?){&&8~v!TWnAEm{!ITPWtvxoTC;Ik{dJ$gj{brZ5T-Dl#F_EXqo9BQP*1Gb!X3`Gq7=5e;x?q<tcn+BPiWvYC>&>Rlr=5D*-6#R>rLOl@Zvs8B|@nbNi@n_lcD0PEJl%7%oAhAiz?91GQ@5AEpjQbo7&eHbK~}XU;w2x_EG_Jq7qi_3jZqfbn+BFwbc&K>os}dPFGHyCaC?FuD%eXBmZ~ww8?}DO6M1uKf1x|E2E6qFIRNLK}fTdS1tb(EaUQZs;tH%XK}6rwm@CNZ8{K!<#D@f>Dwe3uCsJ!w@JJ}%jfv>-vzajk|+L@rP>&m3Qa)D3jcM(sQbA8HI=KuR2;s;+()vID2`+T0tdB}E{jvm1+)tC=gju5;G0B%^b_^*aTA;Ik4`kcF_(+lq5h2tW^nQ)HaOkbEAyX9t@bY7+{1tEC)5&^ZZ@0<*~9BC*6<|Wd`9h&2O{tZSQ|b-3r!85chHqSkidqoM5zo9mSC@BjO$273_NGrbpPWn4yA$fL9K#Q4%=f~sR~Nx;AuR;KI1*oQE^)o4syqd!2+eF<oA-BHcJ|9*AJF+XYioryd;KP)Ev`);&gd2({S$1q<!~L)jSZ_bu9!f1^7D*rE&CvA;#HxAn6(=RbnbqDCJ&fVJS)%%Z$CvN}=Kt@%EG`-D>fzfVjQe-^2_}d``-XF=S>kRm^7&zW}7y>>a>$sSEjn=L~q^Sqrg>GL7jAdI|0aaUmMH4zkU83<FatgQ#_QBx+L+Psq>*5(M4(`Ue>mwJdM|IniMky1wwrh{f`Z*S*H|<z@F&U|`Im5G<xMeYfT$hc9ldBl$=p{BMe32pp+xaCId#Z3fh+Dw~~SO{$2?i$N8v8AXGTiJqjNcV{Yc#eQGXpbAB$Fbl*=Qlbq{UF|_3il%)XFViV%1VX!9UaZn&a!Arrfha<=i<B(1g;1Da!q-|(*pCX31*=&u4uV^p5HHxLO>9N<3HF(m<S}%x^qVQ<hOyDx-RovGSPq1WS5DK(%cd-<O#1blQngb5k<o7EN}fiHC~L*iX-bOt2!WKLZyi%uaKU8Bo=%wLWBzQQtpb6DLI^#u8>K{eT3j^&ty8p7md!Oa@DP9>eP+5*{*rzG+J`Opthbhr93ixBXq0yRR;OE8%4nVL=tU5{yOjV5kX)`X3Yo~epQh@(e%nJ=`v8@UwCONWAv=Eusj1etiSf?icL312o?5H?r>2UWYFx?gf)z>PuINnMn%ZY2gm_&$O@bpv4h;V9I*(NN^O^dzAvj-2YF*{9|BL`3#?}aY)f@q8XKpWGnM>UQQ!lh_yYuxQBsyDJi-fLFRG36b?L)^83?nVo%1+(2#UI?WfW?EP&Of=)je|QpaQwtU06@?kw^BfWAx`#gQ3&bp`gXm;&zsoZWmC~fk0Dkl92zy{XL$$MOQ0=8C~O*pRZMkR^Tq>TSjyIW0JpD<^bKC6OVRdL2t`;1`K@)QRB0}pCYNz<Xt(YpM#G~R9<@oJG6!S|^F(u}5DTOkslchmBFjxa!y0FS5@p^<^x(G(G-Y<4m~D1)5w3eHaB)hudm5oVm|mdSKigVD6#}BhA|7c6X}aqPch+}-AX^@Qc?66ohBH#I`wzVeX9M^Q-nA}>?ApfGqnRhZWNAfP!R%LQqM{hhgSKrUoNuX=W4_TXc>GoGX`6xA-HZFd#MH`#>;)c2#hY6}iieCIAZGmw?_B|UA3;g<$MudVB>lfRm3ok+hbWbL);4)V+39$t0PCL^W;9R+SrQ;MF`{|3n3iE0p(sKq>WLP4Kv;JK829o!-OKo3zIMR1CaU}K6pZDru~VJ;KCogC`ZP#RnG-mSgZ0aznL`rl9T})6<d8_$XQ*!VRPv@fsX+!V{!1ygF5j*@C6xIQU)pD5zGT#x@RNwo5odj&xoko2c28^kb7q#G4rL)s+!7aSz*@BX_w1dT3|#@>f5Xj3;VFOuL8?$WM{RRHt!7Kz@AstK@;<#5+$uAK9c{l2-aY!5k5Vf{ivyOG-y%o~YJXj!1ETC5P*a|3je`b+N42f}Mh@W+&BtlYQ$ptN1+~ZCVQu@V-w{q$oCz>!((q9kGvwC@8azXG;ONkE1ilIj9wt*kfcHU!1}FJb9SJJ%;W!d>Y<gGS4E~2WQcUthTjtqHyFtkOp~s}P7#ZVsY#blaT4Nr9LiLL{=ig&tfW@V@CZQg@HzM;}<}U7tZSr<{`Yskfk@_rN0y`QP2qO_1#Wq~?nK6h$qi~X?Lv{8xpo?`1@*-2c)eM^pu|05tR*;Hk%;^p8Ij)co^kqv;r4ne4=p$wT`uoDZz}7quVB_;M&)vfQ<U10=b4LoV(#2wFeOz7RM0earuUUxB7nO_D7+CX#RQYNQs;0Udyor^Cb_Wj;2O_eLf=G~^R1HnFP<1u+1suaVI%SFR(*z(K^^ACm3ADh^r_73&CqpQ_>;lC4Wc(LnuP`c;y5x9`0-}yEfewU^gu1q-j<PO*4Nd?vZ>^vfE(-E5xQJT2jAP=FwL5vNB2?tsa0K0)n8Okno{^z}h9%#Zxkxn&3|)|dj%tbx2j5Y*-26VT5d2(re;@kL>moi56c{v3DljjpuCaY|kcy{UZhUaU!hl{`2%s^QQtHs9Qro%^3OIuXtgk``$mwUr&Mmn%W^i0%x;&Ag))U`m8*?_xdX<}$H&5#Vzas3jcIMpi&BAb|9K_m!y{5I@1h*$B)dytr-~Xtw=A+Iy^um`p2(hV2Gm3~D-$jQn;`JYCLE|~eAO)H2ygdkkKn(Q&onB!<=dPu10sU`w5Ks|AH>c^CeXTVPEYSp1Nt)ilYR%u6GjYv<t5vQ)p4xhBJ=dvl%YtX|n3&h>c;Yz{&eu^my?8iFfXGNjwHO@BkMdR6@>t?7_&ovWNuA#D6#Rb|<6N+Wty(C?G5@OeoZz+3uho`<3@E)u!vKYdKbQi5Pw;9(!crt$vfz&+f|_2m#i1!8uXJ(z6Ycl@a_K&>cf14a*#Q+aX@>on_N@uvox<S49E5cs)rCE01n?7N&5oT6<$G^+HALY<wc_$ShfDvqZr3;YJEmMG4=?aGsYSjH%2FTQi`p@9@p*owg}|JA4e-oR#9=RR;i-Dj!OgrDN6ghNPPjL|1g2^DnBhC0+3O4g{V>>R%7@-yWkhzXDF5HdzBVGC!8+hYMy=g{v+)yg+C?8GxryTc;RXO9C_v9!CyKl@IdAXcPbQnNR~fTVoOqmb6!@-HxB0>Lu+uRE_N<b1WJvFwE&h4<_qg`el<nBO1unjV9!>?K7TJ}C!+TTIgirA(>cK9ViprFI*1g{z#xwA@Fm`%CNjzCu(5~D2U@g09u!@=zKKi*X(-4_sRVEbDkHP7$)1a{>sdZDPilqNEP^O~-e9}LUBG(%GE&w3Xd*|-I$9S1hp)3JZ5heS-v9l~jBz#_)h4b3uGntL0MYld-&c2KNg0P)tnsIGmtE}fxcg3ZxRB>%@$;2QkHzm5XG1BB}jgJX4Dkj*w+^kj1PL7&w43?RYh0(;4yxKQ%#={OwJq%rQSK2}gN~gkE+Y^sh@G9JQ<(Qxq$*!|o4uI#f#jhE&iZk9wy(tgcoCZk^cvg;5=+53as8Ay~cH(C_xKW5dR>!+kWCGC9oMb%|-jXtI2$@lOyNRLsu62s@XnCM5laDfU!2JQgQ{`$Gkf}0C5hChc!C8&Bel=i!ZYJtl&DEggK9G6*-^8U+g`9bbwMGc+@hhXx1e9M+fiF!xfCZ+|612f8G8We~kf;%-R45C*do}z)$u4KX)`6@3%E*)QE;fv(<Q6T*r-+TpDzpGZf+dR8)ga)PS~C;#GCh`>Gy^%d_5C)LsIc1acEC7<`y&|~HIe|t$3CTTH&{c+;x<cmBrs?oZP*ibCIKLMpTW0$CKa-CaV{<<0U*7}P__%XV+wGc&%e=DZmFs#TLMVCf`Dgb)7yPaqXh5aT8@_c?zop-qgQ{!x_LW}gL7(knRdfW=ffB?v33a{2CJpqms$C8i()HnD+Y1}XkU9ZkPhbt1NYiK&$&&(^SVpUai$ryo&1hFA>hRl<&|WK!gF4LS8qqRWQz}e%^drtOLe%)^5~V*60CxC>1LG*JKj|%sk-6<!db)NI~U&L=0znW+sEHI7vk@F7Y0PcmNB~jJePC;pIcn+;fxEe1y<O4#ARs`om?Ol6Aig=(s5i;Uyokd<!0a+5T_wp{JJ`nJc91opvO-YMJTgY=phEqQ7>1<<-c2mC#Y4OhL$0WOf7I9yE1DeO{sB5iO9{MynY=lXvkRdkvVIH)ry?v<>ZsXV>Q;%xy(6_m$n%oWjcx14Ve1hg1UX2V9^V9h?FPTYmkOMzUOwro&~dN%0NC<_xrbFTE!bgQ`=tKR_azGU-PFjioe#;$(e#jV^+Zpd`&S`dhfj|uxq8`u5#rt3g#`V)M0%uV`}9+wLfr$HZsF1|8hvP1~C|2oU+)@nAU^cgyUhQFlN{4@oMpQ-CQ^>oKN2h#|cPzF%*w|P-LVhWjhQoaR_ys-2Li@^CvjRp+0s5o5d3$8$2zXWGjwst?(B?x(N#LdEkrJ>#d?!M$PHrldG<B=Ha*oJ~2K@qQQndpVidsCA}+OoIR8*87@8qcDW$a2T|XdFxE1?X0@+c{XU4<q!!DEkpWVrF)hhs5XX8IQoSk(BK|gYRUZOr4~4mP@30^xK^rZ}^>P+XmZts+<}*E_!SNUUrIm7~6sN`dY#S8#Z1TL#gh71wH7+*3+E`E5L54cjy(+uKgoRB?To~J%DN?0k?+0<<8iO`fExu#b7<K@cpS&v6+Y2k2FZm7HWA4Phq9Z10vEYzNkvoaG4_!4`Ep=;uu&Cbz!B>}a%i9kONo=Z7rfsgLzIlGE%lR!S4v}hgOX@d~oZh1cI-I+;2h2s?F9C?3S25_%Qj{ib5nj#Jk?r?J`DRqE3+TGpQS*%29X8HUi3tO2i&bk8K6DCu<+b{;^yI!HcK)#3`2r4pBOrHe?Jv4Id;(ohgdOfP_^N8;=$|8f72PzVeKs!rCP-RIpftN2AJx6_%PYtQJB=PkZ_FYwuDeK}mbFA1nB=Cy>7l_&MSB~r_cTZ(H_jt5*=*S{By+QU5hg0v87H9T5f76;!{FLW>p(RCX#-E_EgHa+jYy~rd=yi6HW3QYw7ee8ag9WVc1MQ#mC=D<7fq3a8KhO?9Zl4ukP6Li;*Z4tqfA%(u`c<MiGcwuvYTu2!d$34CstLk5~AB&qISljT{8_apbW<X59)SGwoosy>&OHl4rpa>l`ifu4(9Vpyc*I<l<AO5?vyHoC*<c-Rhvbc_ZdupeKN2Cu%qgbVG*2k2e#6gB+Wf#N0M!Fn$#AFs^b|i@IEaR^N%rCtAyG)0I(h~p&|A}sQ4^*B-Eu&&rj*JNuQ)qBA(KG{e7*y*f1#m#?6=*4AokPG_k4a7qu#U=^v_Afy76L4egSZn5EMmy=D1YlGv&yXvyi#^t2mso{ITIBz9A&Cvvaz()#V5QPyj;wqOS?BUXiiCB$VK_qmP~U!t$wV&n(xQ`GgDrO!yve=PliMq=J44NyldNqwKvIgx<t*xZdx1L>VQ0y>c2HfTl5Q-5Hw9}BMj;3L69RGIkc24_i$XbGF}-0!<4$782gTIF)+k~4%H+PioN_Vmx<Nx>OSn?hCVpuoVEW1pYmS2}OZW9E@SuzMFDsxx?rqg$s`E#NZ}a5Mn%?Ub@IpR<Xs^~_?*<6b01#LcF9Wx2Me8q?CX1-f{u0wQq{o(Zob=H@F*4>UHoiY#3lfZg^Uph!^oMHn!km6(5cn|Pm2P~d|JoEGSMy=cxD`uivR#AV*5HB4m7mOS8$hQ>0Yo)<#|I2vR1%`lk{Vt4EU@FZXK!=qGgQvtsR0k2H^SIO*Qo7fafA_2))+Cf70a%tu=-zg>Jj-+$<3yo~(OtoMtLKobUK~_h1_FN~`R9`63$loCMzHX$WXuO@$ALKxI$*mo*&RwsZl98lVHDWdnPAWMT5pgx?Z!L|QW51iun~ckYI%~C5@m<==c$LX;OtwP}otX>o&96N}!Q-1wK+XM~4W}%>B?GNmU<pr&YXqk8jC{7$LMB^4hw-N7%&GEb=6#!8L(W|FosX=7|CT5p!W9;Lgt7KjnX=XmtC7xHp(82K$f+Q`FH7q(+G<;$C5luZ=j}c2AbOczy*H4+b7)PcCTNQ*=qYVe7i+C(95awKCkW$;a^+<Q5oNJGe#(>%KbdfSZOrR>-Z*<71_CU1;vMH*EpO&Y%fY2s3p#Y#<YLsXmT1CYBF|9TetAC7_GWDyd@-Kkkm*FnfgSn3kZfQd0?8Z_zbMK#JDg-u)eD#g0f|!qAtugIN{+&Gax{Y`vrIRK<4Xb+<i4rwK0}3Ogs37Lkbu71So|{6u#JNwhzA}YXG<LaV%2}!B-|Hs;a9PLNzI^moRuO4D?(y02}3eQxx-y(yQ=)OTbhzOEf@_WBlN2mjtgmH^U;j0s3gcF?PJ+N>)3JmKfPa&GmpA^Vq(ram82bbA0dr5hkH=1&RG=h)S8(lyFI$_UKEsY(fBg>`)0R>9(dzD#++wNx)HtsPDmD)FM?N+a)#2_GB3=W2&)Id!_h&&ydxcM#=BxvPr0c&h0>AMhu{gL#RCS*(Wi$i+|8LTjD+rD>^Z~>+Fk62H!y&bM!{dCv+V^4U7zh`QatgWc-k2=-pve8d-U4E<a74|Gz~2`X%-Rh6yv$lly(WWCgY!kv2{95n(dHOtqoq>T3DRX76vSbKHW)DJp_4{IYPg%5GT1Nj(_LW=-EdJz#QGsn<r8eP3-zWe#Yv+<$Q4E*Q&+G?IO|CKo^NakE4y3-VzVXAbUfF{<!81SZw+eNd_-4Y`|~63NJFOxKCYqfi=5p$?z>Ckt-IU@rCHJ=>RbK0*mHMi`8r(clm9yaQhS{JV4Um3Bj>A?AJ914QZc;``lARmAfW42`cW!cV$6dMvcLqB-(3m7Ej;EesyGO1E)5H0_fIXxhQ8GjA|h3xDpB=Krlw9TMh_nfp^l8L-04wi!9L`B<1Gq_z>R#$u}3M;dJ<<YV<W}g$oC&Wj|a>lJI0!!b9Mj-70Z-u=MWY6)*{Asz09q?|I^R@L-AtFxHAklf{hV_B;D#H?(^hOUU#yXx+6?6u8$FIoG9T<9at7$`Zj`by7H(L-J))b2n7_a_{$mT(MH+dyTXU3J&zK*JI$pu4^E>;&8RIoeNy$Y{#fJXB#TZ$cQo5!+5JaDLi^9sk6kVHDlXRZ8eSO6L0DhZ+4mSjvJ*X;mV%W!t||BtfJ8``2(H!EW7wpXWqS`Kf|vX#mQ6Hp*ba(3>icS)z=d0I?RVqcGW}JA&Y0cTWVc6G`5YL1h(|CMz2*gfD|F1z8hUcJMmh<JwjO^f$99=Ei=b}gZ@lq;Gb8&6*4CuRb_yq4_a@|cWCY6W+I}H8u8Z9C)5o+??{VyZD&s8B<KkWX?fo8$Ly=?^Sl>bT=375#g&le0_P{9B@AQ)$MKp5YgE!M-Oc>N?#q7wul&n<9IJ_&_Gk3DO*FNgjfl|8LB$T^5!KFAq+A>YsLNIOn;-rJn^TXOgZZ=jIJlVKEHu_%iBL}}ffPwN`)b#-e%wLDe1xoT5_zLgeW#MZ3R0B+%_%HK0HL-;i_CVoW7*(L$a5PE!j<mhU{dY6|4sylSL#Qlg>>e9^B1wd`@ZT?0p-P&LDT6IW_o_jRJpc&$Y+J@MW?t@b9&&7D8#w8Vv0Aibr~Nh?wCwT0mDj$Kr-Sw7I;jl#>v_K-^Djvhp6xKS*Xy_+@qHXf3+KN@P+kbtE!f|PY1uE=ez|!@V}Ap?q25X!(l9N9Nh5xHW^c>d6;^?DGllgZL%0FOzA_7{>tSz&kZKEqhdxNq8K_uUaI1c>H8*f0oTN~yi=`&@1{Bi00)0(AK%?ep7r&h*YFRORG~g)2_xO#;HXc+$ds{=ug4ipbU$`9v5aIiztnN2WIOqwIv@Ap#mJo$Vv^Wb)4&9gBkW@UGRb+w9_;rHkP5+Ak+~>1)Ne=#$LjGOG`qJ1+o9zM3!@?kItq;-YM6%8O^;=ppnht<0PuI~A&`aQ0QTi7!d^s>BOq+b61$us-qPN%b_PoR>YQYs`8`8Y8?AJ`XmU>`ig}8b9|nS0WrnLh3XcV@ue?={qx?UtzrV2UNZ(HSWftg=hcu=<kq}O<f8*wx5k);IIc#lJP@s)rEs3OHCz@+-*qN%Jb~*_E1LD`r9oaAn+$iC!0+FyG3mM#O3>m|>9Ak%h3GlqOq!qm^0^%2Qh3vtO>Y38n%6;YC(LESOA%uA@o1S6;&$<dNKHR72hm_Htg{q4GC^1+3xxINsc<)Nads{!?gIM6M$$NImRydy%MXXj)eLVhfMfI5(AnUo|1To~Y6)<TY8Sk-Q-m(6hdESx2Wwd<OJ65GcM&=erDGGF;ftRgi&Xo0t^P%Tz-KM7rp(C;!Zneh_=i~T&a(GgD+b?ch2v+R1r7k8vM!2!gHi;;dGqET$?M-)tYC&QgvLAa-?1{i!#1=(qz##43yqNy(mbb)$4!v84rMV4(XxgPy>5p|?$%dERghPY|_$o>El0LLaCD&y#pDEv2Sp^iBAzwSkf9&&d8bs(;A|+jEQS!}ZAjiAv#((0HrdzVT7U3`RyrMO4rIC-Pl`*pEhBZD3r-+N_-vXL~)6AWmx>L<e5#A?Rex2Dd1z$$0+aFG;cy7KHs-!OH8e{fd*yk7>C&VnZ3NIESFz-(2nd%@XFHIMnMPh?)X7!gmYsv^<kP33pV?9<kM;UyFl<Or5+RepoeLr}szt};QIW;rAwIM1=nx0ToKgVAf=FXn86&a-9)O0h2G;LRBvY9=>XyDrIx9D6YjmLc+PwyRPs%Yle%SN&3{mIP9cS06^>WXgY4=+Nd+cYcj@lfMHt;6v+JhZEH0P%#{iCEjB$rNJWZ(G)z{OyY`OTOCrC+hrb+nPPl0dPj!)-^?1Bu1)oY+FJDcO<Tb**Xj^j{GROl^<-|Q>yM@_#G<xkiUo8w)$Ec+4oJ2yu1jeQg|9_+r?XFVxwLSkP%;FVv{}%1224J8w`%ypvCjj8Qk&|^Ns)uq419vhb|A&<D-1B%15Q-mU}^=N~)J)8;_|kzWs`tU!q0c&1*x@T=i78Svw+vN!#qQ+i*u--VJ_B<>56|n%NYX&pJs>IR)?^Thd<t=A?&!1O(gQi?A;ic<xEle$&PrpK0SX91(gs_#B{NGuQ%^<}gjg^fT#w3$|MfdrXTt<fD;|H%bMYbkOhm#oY^NV{u3NXB=gPH{sQ<*;~<O$!}u@xM%N)m_OOpvDx+@afdE46sz-hDn!63KgrG6+`?U2BQgR2#@1rz!Rh56Ikf-=3#Pr$gET<=LL@+44=Zk@<_qv6mti6n@FLga`+|h02UY=RWL>?jjz(<sP_G~fr`&7xI;od)uW%w-NHR1AiNJQseOygzm<EZOvxP#+i?XOl!U*Y6ttM6|(7+mvj|vjJLPkmpvi=qhl>NGl0;)<cl>7Kyi96vUA-@zRA9RvhiR;Ze0&=|-DeYi)gwpN^hk@`bh(b009waA-7cU_)r&1tE_2LMnt_TX&p~_qi27MIi05~LbkN=osYu~J($AuWI%AU*!;J0T&Ua_%xN4B^ag}2RsH^MiFBVwHjhu88-mDRu!J`6!ZOmb-3LJ=kj2q*?1!kN=<F%M@IxC-AP&dDQ0huG87h?3n6$(HyADN6%ce>RG1<All6xmp&<pd9cEdulXm9q5QWj3cyZkr1haV(z||IrUh!WbCl>2oSl#Ou++2I6z$#K^#-z+J5gL^}Fzg@E(Ve;qM*GLIkf-D_I-P_RlP3_2VH3QvVa0fCiHA`UaEr#1^Q2Q`3P`4_`x+;>nCER$2zruGN4?O|P9Np=b0&Ymn;ylfv)B)`Lb2ZzdfpL`U&xvr<(V23L<93^{%e8pL3{>5!2;h3VWbhSzZz(h(>!W0_rmdDoFn^UE?=q4oWSRhcL$oUv&@B=lsdMLlAB7y;N6L82J0m|!?xhRCu|`dch>wTuQY#%9s4=R$t-y0ffWfy0Gg&56;_OdJJCz1x-%9M#ih3E4#l9ChfxT`;OZy;cPyb!mTg@=LJ=7nujgv>+ZrMlPm0OaZNf45}m-IomPjaxBsJCs<U0SPbi^89fwW0Ax7<oiH-u7;lE}*=49_h-gJ0j>RQ9D+H{G6eNH-eqg_ZBTI?E+~QK7<_c!F_3J$kuK>$^;3^gL2{E;t9r1!ihH);V&DWOVj0D<*G-#Bneo7{)rSX}meRM558FC=e^p^x={sa<upo)UDD2`@+IN-;Q7rP_K4|hx~7)20{5gMRs0?=eNRk1&L{oHgwvdWN+D>LeAO~NH-5J*4It}$LuuIOC6f~eg4ffr@LfqBmdiv4JAlVzfhwK9nhq+tN{(Be%io^~`3$jyk*adk#TK}$c>7r2s7@Fgv@5oEtpIN%+9a;Jz9r1U*-CB|}<S%!^6ZB$ePxp8y-dO;rJ>hqoFcKFn#xS|;nY<7*O3J!NaL1SyIp(m=Ix)bYn>>LpyDbvLQXy}oMe6@mVTJjeGrrUv48T5>3k-kJ%L9}fkoc@eQJ;$+)n>O&8OxZwfV8Ot4z~>;QC_2VQr+HyeL`dH$@^%*;MHTOe+}hD%at;w;$HcNq0E&;Ks*H)z)Vwqexu>bQ$mssoK){Vvp-lC4#n;Qe)Y2U7XCrvW*`ykO|LLX4N}5TWBcy3v-LR7#luV$dtx9hG(v&%NuTc)KLBUaJm)spMciViE10+I2mvwDV1li{IF)rO@!8SRRoT1KqyhMmA?{@~CV7_deQh3kMY2SQC7!OI#nzN2u4==DiW88Yk%Y@ut%j)ZGo)x<p7C_e|_T}gh<^AS4LY-QUuiXrI?RfvesNKfkmH~O^Eqdq1TWhEVu$f^bPsDM&W$)UeJ&(J0k?oQ=8ivu(Gcdg!=RKdpT;m0>J&!u_<Xp`0qx6#JOL}HkNObe}Pj0{%Y7NIpVBk$1jN{lak6IGp?_SzLUIY7<bJ%+A`wMhQNEK(_Q|C6OMYXwmL|ZeZg7u`<mQ$#gKhnKWd{zR8z#OcO8*`L85UBfq2JDHc%^TP8Wyk=e=Dtrn3~|bt%__&RxG3T27U39dXBBWDLCix23^BJL5ST=&+i30>WOmRYgKp{qsP&#7QtYqQdXVibuC;MqvPz(u_KBFiZVS~=qXX5}y2u^`zQ&Rra^B`x13ycct<ZvKp!_Ut&Ahb<Ia_GP)WWiz_=<B)`@DtdMQ}|wTp*wIE4z71=0QHpHK>}wje1=7YtoW=OWP5zS0#2KsoRfFx!tD02MOoAWOL92jJ91ihVClEJ!1?d8zTvZmV~6Ov&0nIwBKEv7V=6ml(*?jWq~Ak?DbFDHN0LSQmK_fA})}td9R)|q4#wPz(?u8Ns!woI%v`xFJxRY{D~f_XJZ6jyAC~S8isk}ll|fNIOl+TL84vSb{|neK7b#J3cz`+U!%GJBb}3nSc6b#Xkfx@3wzod@6N98p(?j|ttXGu6^~Xs=c~8iZ>S$(ERXGvO8OLT${Cmc1k7QbboklxNghj9xMYBif1uVX;p7Q{gA`#1=jxbOLkkr`P<Ugx!8C8+g`dC3kmGS+!i^!78Qs2xm@Ke!%pdIo&2z#~V~w`GtR+hENh#niIzle7@I}Aleor9>qG~`HD)_ElPEt(9%{~R0HIFjJS&<7Yi*g!R0#q2?dyomC3o3*bXig>qRwB+~wG^hC7G8sPn%KqD*XDzVd+6dpQ=dAyW7U9gSMVwBfkvFywy1nu%hCgYp)!-iYFqQ0Sro=IqQOAOrX|gChI^@?no$^!tNo@QQoYXcF-LrnKUXK7C^D$ZB(8CQ&@-N@J}W|Vrnno<p(&QV{G;<ErwBpBOKdZZTk)Z}!kTNdu|P=1q}|F!ETFI5B*?7uun`Dj()gPpJB!OsMKF*$#~RNJv<T7Y@R(tsn;%JW9&ou%=I}OGvRTS!i#G6z{&*ec>LSX!2VeLG3qL72cMa{<LS@(Jl^!(e(y-d#k(v-GQ2=A`&k(7{0nHCTZt5eLdQOh^kVd!dnxyCK7H6weh%j4+RQNEsTADJp)}S&jdw_HTVOBf~f5K1?ICr12huLAmT%sUSHP^ff3lAjlCfmdG-!kmj=IDgpQ*uMs@R84WPU4gw9D8HH=|NCV;$Z+W+9%@B%|$1>=e$ZdmMNpfr*73<v*Gq3iW&T|LNkZaVZIyr?ffD`J!ChO=IN#7ZP;F!fv)+#HwUA!Z6a#}_O){Okb&ZC6Ru|8g~qC2uPc42J6E(J$Mu5X$8fwUl9U_TW`6Al5dS^yWD;E_4(@y!uZDh1uw3YoU3iB9*tk4ZCe0Z9ze|d1{7C~_#Qxwxv|-#@s8h<{vfQo(_8r;YF~F5W4cMTO72y18QTrPw#YeK5!gSf;a%k%-?G(&&5rBkRQ#aB%^hAe*pR23OBPNAslnOC$nw}2<nhvYJO@FZG;PLr`uad?$iCbn^Jw+D(0n^D$8KvGZP|Z`Sr_|pUa^M-HQX)>Gv++o+`32HOl+|%C6<lod%I#c>fI5>LSX6&ynciz)mkcNxtS{qPP0ID&n8(jxw>m0&wudaCbN072VKWd9O+*>k@l6*4!H#~<p9ax}3wCNx3c=6N1{~)ovFWliimwy|*<KXhhDI?3DP+h7kJW1T-CZDtmiApuO_WAp2U5Aaj{J`e)Mlg$Hlz|lO$WPi2%sD%L~Fr}*;yu$r_b+I$q<swF<5&8h~%%t4<KusNC$G;jGDewRH!|QdR8`p;R`JUR7undC3vz_g;D4x!KE8#gd8)!g68}oNC|!1I#?$#=)`x@Ci?P?$S^6uWr(&Epz5AyJ#0%um4=IiAOiq?FY&c^*mRAx1x*KFWw%7zw=AL!ij3x7ilI@(<XYsW<kg=8ecz^VI4jypId{hYk!u}$#!#_F1<__KbrdPCKb35~ctmiYI*sCw^1w!$C~?0W^Ost%YPp!2;Zk)5W<v8gR1f?T0%aS4B%X30RfCItW|<c`jZNLBcPdmDEKvPnxaf|nh^&Aaz8a2#l=@KWQ2ND#Cdittt&s@Be(8BP)kSHlxP(>q6+37}m$FFJOla6!wMS(0@0g)0cygtBmMv9WQTMhy{SLoC+>06-y#NH#pwf+eL?-ZPRl`@{S6B2r$%R7IYTxeA74S3fY3e0Ov#1oVPa8uEcEz7TK=I!;VJu$!@G;(r(*30*3T<xFUi!|fzkV}Oh*?WFgP1L3=%|^;{s4i%K|~bYSC*s^MMC58sws==;J{0u6P?^+O=kW{VLv92peFJA2Hb>tCCQ$5UqKv)LAXq{Qv-xEll0!w0L!-Hsf4e$yuZApC(*KBP3Kt5@{SdsLCB>lS1?!KyoXjc+qn+FJ47&LzQ;cJK&V`vwOuT*>s6o>q<Hcn>r)3tv)+6))0g9sn@h&?To*;+6QVtE<RN@F3VN<Ug)Gj=WE^jmxs`sDrE`N?sA@9CqB;FqSWl&721>z0A$Pw(3}Q0|+>h)F4z)Qw_rF3#bF)Hn9wk|W>JQe9Q=W(dp?-1$ck~dVwUhRY2Fe+(k4n38Pznc3YMj+cZ@_1TPPx>CS75tc0&t~iX+%6frf3wXWIcsqmA$#6kjiK3XsQIF2q6;lhtr{LliLvD6t|UT(eyjgQt`1RsZ56|G31myMHu>ZMWYAvhwt$B+tTM!Fg36(N}c`@waVIonmI5I?z(k|#qZke2;4`91C*q6r{IyhQlfL>5K#mKf1{GrO0&UP#Jeg#gMu(|gN5T8EJHB`mw&VTGsJvj1L86DDCiAK_HP2#gxFJsH8<)hwgmB`x$UhU@VG0wUHhn*<gE<libq*o<khd|r-@C9W_HoVspnEpGAU&_{I>$%rb)mQ)8T_2Ya{*S#Ms-Mhq^Scqm3dPXH5rzW^GZ&9~287R<%o9e4LL5K2by5xAN>X0c-QVIeiVpY94#t6}zCjR`e$zxiZJ!hBX^vM~=qTE{eGyB6mEtcmk%Xr*SpGz=xCG!dTli@=zn?{+fQp0zvyuf*cIvDRNu9n`p2Nk;ZY7WEh5j38y|T&Zq2(x{fFXSG>i(mX^XYgd{=D(*IyN?zh2W8d$T38mBu{9bjv&ES7WiKIIYrXgv)bQpAfKu~1s-iPJ2U+ov)nbe=%Fq-!j9`n8<qtwpuT+V%9xD8I*Muu2;3CbrpP?q2qRas|WQoAR;COT0C2M`&#BEgQJiPK6%(xd|9vLuhLHZH#mKZ0z>aM#f8CrQ}6?ovOr%8P2AJ9~0P_iJubv`UUI$uI5-+V?A9Cc;UEwXo24j!0ZDWI|bF!qFB@y?fR)F<bk?+oL@<m>@TGg%uC|qQN1+HfM0Tqd^Boa48>A}&83-iU327T(7B-{!n9ZOdo;hboEl32X-815L38WWaKr#nTKg^u9V<Fu9a$M)0eKf$G3UFqZ&HlBCU|i>_}n=a?WUg>2gi<6dd}7<Rz+9<CC@h!LFHfqinSK60p01MMhkln_*BND*zUvnX8zB$&NO|_TrjN#)X=smen7(hm7s$Xap!U+SKq*SaR7=p{h2KXw6AfdDxatr7=o1RtZb<B8G1^@K33u8V!+P?5tO9bu-}SZX1>upYdz%{XUIPwhP;vg#d|2$tRKM`(Ue*Nrw(-$2tj7-_(CqWhIPD=&%Mg$N5{c?;F=-4W?WJ1khNKUk7<!ouhzg^Ht4POthvl5Y+&7%34=1z8h-ze%>RdV$+a-25^5NZai|Nq^P-4Pet{IA1w4Q+`FE}CN(~Qb7X399O*-t~U*=I+eXK6>P>>%{I8D*9j#p3MfIo;o0S7G@S#5fQhoufA-1fJXa%JP^TF2_9ufJ(lz#L5uA(}Z^G9AgA2q3_k+|JvH9rzofe4&!|`}3;zxeg>egGY=s=_MQ%{C31%Fc=5~<C9>~`>&90xIV}<G!KU$w%-+BkwAS=jmM<FH$db)5I&~rMWgV5-ZlYfPqnu4Uvj{JK%N7DFw}uX50?$Ql6U+XO3Dlzw^F3&bu09ae76W{AZHS|_)cWOz=CQ}tdyF;?nvbOC?sauWr8Mn!>!t&*ipD}9;)^n-8_2ex25&7wN_-r?SjOskO+k1ihOyb&>H<9Tym-~mh+w+pNGhCw5E;111Au(m>hu8XZJN7q=^8BW%MPEMCNUS-$Dh|uBsJU)*(QmF)%pUFP+33N}k4kTUOf>F(Y?tNW8`rpb)FHT5svCbfRQZF^MdQxDlZ1#r|`Q|I>pHTrTy~8%5zLG&~+uocaqR<H*K;ORTI5)xIzaj{xL-W3=9QSw!cC@I)X_qS^oLBTZ8+@91DDJIy3BpiiY8&Fn+xL2s0<m$Vjulx1T(ez_6B;^kW*#!Jz4CO%Ha@;hy<DFSdp`rZ^<|FWk@EZ0pj)SdX3e{`Q)xSXP80`#YP;YUoIn=&16?fLtcOY(JRzsXdhnN5C@d~6E|vtSPUcf7R=1^}ap<fT(`i~$SR#nFBidj+EGN#Mlg+w7Hehhsij;oj1KbFJ>Tx9Ep6zUuJ${d;}VvJ=N#zepc<+9h1S2K4a2kd--3TgJWL4ZyVw<xKGU17}Yy3LTRKu_{J1AcQRSLl0)6g?_s!pr`sbivU$3Bs4rAFeYK|k3$F+CAXigf2p?x^1xlExh+Q(p6g<I5jynSNR<lbOdpgsmZ$c1T-%xK4}dp>M2V+sX?kcVeij9vD|Je46h?3w7^M)-0_UGPzk-KZs6fR#2A4z%`ycYOqq=$Q%4b1?b=r)b3AxpV^XwDI`FY#I7f8&dr}~=b$51VoC38Ky#tHMH0bi8*ZAa{_@EAGI50;>Mi+L?yIrj_LWz$}x;-TqfckV1wkzk&ipD`Q7kj{KPCX$r-I!N3$=If+y@#6~d@ZeFbLbpSP&R6$IwIuvnq30(NBvRV{#7gK^A$<({)wJD;P_{{~3ZuQ%L@a)g-uMzVxbp~TOfM_}>T^bCk1*Xzoddt?M|dVoFW81siovxF%H0yr;m-@D@50X=C_G6-1!)!<)5un%O;BE>5jl;Pu5N>H<mj5ys<*1jquGh~mG7b{O>mkqy8{v*Aj%AF*K5+@AA5cyU!_H}kuH(?oMfP>zj;pQ8(mjNe;HAiX&=fJu%54WAB6aBun^@xa>r8qeMRCMV_(OThMcXg#PuOLRz3%aj)vA!X?%8St=jIDCW%7J>Ejx-goP@cfN(u-eftpG*y-qN2JZu>K`#OhvmDC4gml#l1nEGe5hdg-Bl?{=DuYJ09d@{vY9)A+i?%4lLbu5xBf8tl9d{aHIM>~s#jq6!X+iN^&;%5MsXI%2nXrnT|3KMb*9+L42j@H2<7USAtSEnl<%R^=^?R8Q-7j}dE%1?~vSgNc%(Z(y9RjU-*IA=*)bG}GL4L;bWvIMvWTZoND=|fuFlA_*4eB6m83@?%2`Nh=(_&{}H=>&YpCw;hnpPPzMF}Udx7PheM3wqy>@r){jKUi8@)pfJ@RT5^N`<h;s@gca&j=m1ieUl@Ei_1E&4hpo=S)y0g`h&96c-n@)Z|TOK4d0Asdnj?Ak6IfxX@6sQ<%|2z?ayl^l8a4=~oa&Z-y{iSqWpLr}4B+erEm+3$z35S5%dQ{@(;PHfLa^4)iCDcMY{T#FY2nR;#KiSY?j8VZ~qqIRvTdPkc^r0y`2O(t)a?R&UxCB|?nk{wmI9B&9fQ8xn?C(Cm6>1!>J&T@Zl*B1*r%{;YVAOkwEQCk!CDU5fZDJ=+2!ao3qTz+*b4*p5-VDToBq>xL6YOCaBdY~}$`F4}4X3{WS9^HxKoQ%)=mas{9Ly2%{q@p%ALiXgY*pZTvJqk<3S*kn#&bc&N?bb^BQi!l)9%G4zJO9h_}_Sg{nfFmNS<uVANI|;GEC`n{Tmz(&)JL~t~zblFZ9gkGbWBX`EQRKg*rrO8Gm&fD3Q+jw;5gU92x*Y}}Alw(+2$yoX$M<47{1-vhcIH!_ka#P2VNa+?-w#?y>(~8;pH`!~ERz)uqU|OmMLr6!i*8{}fPo9lLP&|@HZYT3x*^pDdJ}}aX~vL{6Y%3DNpQ{0U?KV^GmlHr;fH5IqK?X#sIM!Ssr3H?%cPs(kfpQ;tmZ2>OJ91zIIl*}y!K9;<|OVdkBM%?xrAMNuZLh_Q=~Z1kpgr6(k1t8!x^6e*Q5x6o7yyN*7S_laB-r7I)s^V{(T>4I8*sB*@p5T6=DGoU~X*z?YcfU@|F}4AYj)4C#$qf$?R!8N1DWz4B)XRScd;1f6cr{Bz-0#8rQqoHyw;4sXSz)<erWn41gVdS&YY;P8ml4jKNfBx9~dPALkEw0}3}c#<w#oM_C{^9%yngAYmzC9gQviA3|6`&~;!AV{IiKHTk{l&%S$VFA@d|`jfd$@5u5WM8dG_-YwnUN@)8v-{-BnQfqX%hjIhZ=A%(o-E%UskBA;;uSDcl41i5pM!|FzMS=aX3BXVvP(?h4w;Lq3X$1+{cwnfN!L%hlS^~j<IKhrj58fo)aT`~_)jlGyOn8wzUJ(k)zGUYpxJO9(P8@(nuL&2u&N!Z_5HaYGj7PeRgf8n?1{cjr<a3H5TY}W2b5xB2QBnOP-o}#5@LZ!K>IPE!rt4tX(pBgc^(iaQ27(&Zzw@jqL5BMi(+_YgzT@Vq(>-^jOkxS+Xst74iWHFr0mLi;x^)~BG9Zm82LKEJ3;>)BnzqwGe|ZI=0{7bQov^{vp<3;0*#zCWDJdxlEs@>+0967Ml7Rs<0X+dW0n5Am*;KGV9~ik@pu|;5nW-F{>qJp!(}}mD?J+2xynD>WA_a%v9vsrQcm=fx-L?vXl<SlH+wu!}m%K1X7Yh5Iw0eZurOw4&JPsbRJ8@+%mF~QA8q4$UozFy>5@$SCgb&fCbC}L*1Ot%;1cY$t-~lNjiU=u^|AXuM&{pz@q(xY7cUdqQ2P`B6x4u5Iz^mOCR~G?w4fbBmXo<Z+Pjw~7BJEN%qVJ6t8yZE!K^#Pf1f{1SrNSQh1Sd_oM|m*!<W6-au;@CW_)8zXl9&3XZ`+WR5phuRLY$=*Koo*xJed-!D$z?Ncr!iwFX&;OSO95lLHg|#0p;-?$(@#0UQ&k5TT6DwU2J99nr<%j;9SMYDwng>A5qqBmdu%w?x&3B=}7?t&W8RWF<5b_V2!xYW(raj_GbwNg~>SnOl_>Kt`Sv~NT6@kUulUl$~(hEDC|Ha2#7B5Hg88Umzb-lkifdJkutTTm~67}d$xy9tC5gjDb0Cd_%Fsr_$QDr727c$k}IbLv4uRm|3|nlQ;}KYT1<~q`P#OmP4vXFiff;<jzpn|u)wbB+l_l^;=oLpR3sJVIGId1Q@fy!p$vX!$KsNcxdvb%8X1MEP+K!gWX8Uas{Q?}oFl5*ABni8BTb}5`d6!agu$1xk(aPTGSUVC89jNH%>l`PFk}E45vsyQ=MeKxaxfQ?sX-3{IIa)`#9?0kQh}&LyRC+3pPsBqm`HXyAR^WI4`5Et$}%OjxzI~`(q*%`%SEzWbQtPvqRZw~Vsim?F3xh15Qa;Ykx-SW>~0#Sgf_ns-UPiB)nC?iX-^5?IHQ@sIx&*ma|-3tqYA7`sct%LG;~@HLOn7`<2oi}G!}&swaq?-ygHXFR{y+Ox-&x@!A^Unwzd4bj<3TkUvXGP6%QaBLx|}l#r)FL_-H0((^9&8SUAunaV#I|JUHsYi8xp|(dFYVoU=$gJ3VIuQh1WSJF$@Zu?A_yb8~SqDQGrU9SR3g&<iqlq@8<Yn%P`3(IS<Fyd5{ofEkv*PBgM-h?gOo=^Ftc?IQz_)MF}D2-Ar=3X&3(v=gSIkV6u#Qu@R2m$R^NwXopVb9PDJ(S;)eIl6ZjD=)JI3mWknt4?ms?V4Z#YngI6Rq~T~Vp~d2ut+7fLK&<oq1kY>*`>LDlzrD;Gox^0HVy(g5K)v-YB-7vhOuJke7zFoA%uqv8#<d*+@6c>qRo@nyDV+*DmtZ2FtwQ(QS$8ln<<?$m)n{0E$b>f1dH=Imfj|>AZPrVAV50n2Fi8u>Ze!cIpx=NGJ^h&%!UUh4;gD5&Sz`lq3jCrmg1XyJ<O;5@Gq`p{Xa3`C#_U%d6TFwZ~9W4sCa8;+6J$eBx8P63PVYyC8{C9RW~b#*R%6UP87^0^|i+J%pA(Gdxu$0jZH|Aj?#W{JZ2hSg0H42^Ff0FLu!o$ON~Wl1u6KciBBd|=IRgDYzDT|HC$?d89E-G?4)zGgaIDeKd$MR4OeP#TN!ZvXlMJe_53EowX9dukXfVg%nRz;ZRx<cZC<FnBrrJHhApU29}x7RqU2Nte5*(va}ei^5Um=*+Une;s~f(JMXcnM4t=#j0pm~r7!Z?=BodKSsEIM9I1h7eSj(b_rA75j9k@<#?NNmLJ?@CpqZ!)#Lfs_KZgxg*;A{46J+sKb9R%-X+<cr=bT;88MhhId%+*DSjTx8Rz#EzB3qFD`Q(fOpx-E8D^ui7<sR=T%3PXr$c*a>r(S5SytXtfWi`R99Rl`N7`!-cW^qz>~p%j7U4~cTGYQ|?u?Fmns$xNje7%X6A>S3s;80?t)nlLQ{Cr-N?iFLGuBl-rP4Vg}n6ZnkM5<QJ$H_r>`6HP;&nQr&_&2Xkj<xkUCY2`7VVAb<%=A;cly!-*^os|Vav3|`VtcpAxp;PEgJhuQ;1Dd`fgoijsT~M)rlTFO%>sYt>8gsQb+!aFGtbz1U-q#jm9GtlO68pl=Za@#ro?rp*c2&Cf2n&xL!)}%^k$aa^3y`cErt_(t^btx+XxJ-I`=yi0a^zH5s>(2^fz)03x8z4Y<~+gxpSgxTcF7DmXK4{-mxfEj>avC6Gp)s())+d?+AWZw^_a6eX*2K>K$VeJt9)?_C~1emQv|i%IrK-25SaZfL%8lQNtjkkbK2#NHf<KOI;kb5=-7v1%QsT-w(qA>;IVxBB?zlL`vHpwF<iGM*{;mB_{oMh4{)H`$47}{Rbq(K*XF?5ue)Pm#ZhKFCz5doS^RfjG#LXo02!H<r=jK!>kRDnPR8vawL9iuUrCsgsQ!!p;|BM3#pkV69;194#b|$Bt|0(%CnCs^13;7cxwwQc2b6d0d}JIL^E@57pi3K(+6nad#G?|e0s{fF57-GFPjw1dzOx*V?2lsN=~7XD0{D|k=^t%P{p~(I8FS~nj@U~Rsb|huI_+iziTCa_CpgGhA2jw|)lFbVg=-|)zZnZHM4xf$h%mK<$Uq=?bCM-^>VUc6?y8y$!D#CBvKLYo!PV2nORz(3)tDczyb+6H?&HMD-m5CBrrJsqJCx#pq?l-gq!@QH>Gx=dNWM5RC0bQT`@LGjvJd=K<l5%oVa+K0OY0p-Nd%(oNs0#(DSF5%xt=I*>p^8z8B!d54~js900IfrF`El#I7~QELTq`GCG)5+2)kQ=0h+aM1ICL2&SxueF%SalM__Ah9>Q2q>fk_b>&;=NKaJW#1Q=0U;rX8&f+t|zVj?EmPW>6DIa~v4*wf4fFa+L&2FUKT`x#T?n@un}RNg!afSh&bCe}{5ykPrdFj3LPIyD7y#!M8Z=UO-`>m);r4LX63sKw^$(yP@ymRXg7tj8kOfL3LnO;nbrhqAEr*DI31I;0mqI%M<fOho(05i0Ss`61mpoF3)mWF1Pne)Z_X@l&--+8^F+FQ^A^#fPNycF88F#LUi8_anD6QC@li0S{@r=jVq&7zu0jaF14ZYA!kAwF|XrbfAld+UsHSOAh=N35wnZ`DlzfkPnz*Zo0;`F4Kmj6GOd@;-{o5-^thqh723#Zto?+t&pVNm2|ugU)Lm8yr7%zDSeL1qMIDzGw1&&0R~OlKe)%h1HdcA%MFodM5KhCOfFZhM7r{d_iC!38HMqgDje~;vTq(2Y7m@pLBeu=yFtr2W^?`#)8|$8EFx8Q;r(03JEhyr$Y#SkRqoUEUrW`fl<KEK|6qg**D$UL3-341chA;?^LnmOO+QhpbUmBTj0bIvP64q8@e5f={}>1=h!PJCueby0X{>On_`0G5Asgo{IsnGZd1JZAoHR9m!!HdoL-zvII+D>z241<3Y^Y}0&B|Z%UVGFf$n^xPluY1ULNTz=1&j<4+19V7CY;2fq2v&PKtzs2gw(2*<5OptXq?N^$vIm=A26AI?8rQw_;|3sOm21p!f;tJvBu@gj7F65CSUGeldK)9Y!l-YgFNHNu=zXmH2&~?do~LmK@5cqMxV1wakb<pfOY|l@rJcj(yIq$JE?}$D!!c)xYvnbK<6IEGQ~#CnKq%N+SN6oR7=#Nnv$^C=wq3u+5rkVV9M{B+euv=0V^FTEP_$4q83<j1A(PiD`?q0UHP`9J4UC$$(Mv&3=Uj1{I1aVE?8`-@Pt&N7FP?9g{VZZYPqCbo?Au2nAs5E{M7lD*Xz<P`3z4SNd}y_|3U&f<YEW!w8~?pjGwthD#iW$fQU?eI=8j=779DrUnS)UdL{)QRxc07?T^(pvOu^gZ$Ao1Y~dtcC^CxjGATQtM`Pc5g+lqR$f2Q)sD8Fp)}5@A(*&!&PVwMk%#HTosN8uTwh?*IibadZkt*C0#pBK5(bamQ<9+}$sZX*3hEdIcs^L2L$t*(!Jf5P;h?JM(3K$1#MG`zmdf~s)yHX<Imxy3Z^@azcYKQ_-|1b}8Mf&rC5paOTm<66NdZT)39Q9#76#RLCSVmb|uFYD8w1{B~8N}4;RszItCPb2aOE7FQQRDzDy~qjpisNx~%IQd0GOHZC@IFxL@gjwU(mA^KM)BwP!g4P5xQ?rG3&6+2$k$Nh285G6WYHMiDymY;0!{8uEx<sLY=~bbf7v0B<E~|~TKH8R@M_X@Hu9>3_$Wa+nIz)e1@@U{)IN|-7ogLWM9{XUHs1gz92d^w4nQ%ol~fad@>k5cNB}tKYge1A+$Ov0CWxWBYA{lSnc6$YAyw|~ednZqw#IT(x3kUI<ZEEGfWhk9=UQ0Xw}Fb&Vn3eT=`OY;?4dT20DSUjL{4I6HK+9<1aMKZOg{3lO3mh=4XfGzHH1gRpi0BwT<RGB(oY-c#k!C+@q{O`>zX-=vv4Q}z`?Vxq%*wx+JB2g1wisZm(9s;B*j#c`ssEppzLk4-HYJSq(`ndD_t>#!xP~~b{1@c<j04Z!!p_^96o&0Fm|1;Ak-*EMT*jSz%1`iKbou$drXN3EcGXkE7@>yTNr2c<fGJVR^eeg2s>Pih3pPBO;GYEk8sGqHb6vd#gwjr*wB}axhf|3d=D+2Tr8mgv7o;`!1!@ON)2Qp_&!#5s>BJ77j4~(US;7m-}@bNNP%(%cIc4Ewel0PBRJHW0|RiT+}<p`z$R^OgC7!Lh}7BUmuXanATRtjb_>B7nT>2Kj03@~P3g-08*ephWcsowLOdu02A~wo1vEQ-SW6;#tqVS)z0hEd$Y4DO=3mj+x7~CTSj0N&_Ni35)dz8~Bz0G=ob+eg$9gvi;>745AHk=vb=u>cNFHe=M3U@$8KKHQM3SDkXY$e9>Ramd=AZm}{~rMXV-q}lKX&$84#S!D;vxU`ix%hvH@L@}>ERSDDVRRDXGuv|^=HgFnEhp}nh%AhUX82L!5GCwKd3?kab%IOXwUe%Vt|D%_X9OVX!7P}e{@Ldt|NN2Fsc+8NTyu+MJU_u(y*pW0wU-ale%&0imR2+1{i^!=s~9{ZD}yi{2piYFEWJ)0QKtL)F#+v5<sJT00fe5ReS*>N4J!vktDP<LTX8}8RyVZm9E3P-P<6m<GeBF)<|;>QFkq9GZ0ncm<sZ`%4Z(MDltNj!Lb-6q*z0;6w;w~nw%a`;ZzK3%!HmZp@Ej7yg3fBV!6*?438}mg;9_KQU-6xZu8Z21_AEkJmf+JjwxVNd<u>n><KqlY4H@2;*vK|+K+T(++aS-3?Wdb2z2B>#DglkdMc>Lzje!6|7KG4{7*4`f1=aUs4fUFfYibasPy#!D;XIn5Y_t5D1v)tAM6)}ncoJy^lbJXqP|Zhf-P5pN1zc!D_upya`CI01__LqsdPH^%LW#gW{abkbn6@ei@j4~ld1R7Q8QlbL-~4I1;$s9im0oS`7IXh44@K_DkxE6zzp09TNVAns(HlcOu`blt8+V5!H`3!Z+8Q;<iHSOq64h<Z3>`GZb|x+k_f<m)83AtPJY??utj<4#l;_Ng^>+yOvEp184Ol&fP5G|4(HxDubs!H>rW|sel4uoe|TL4r{t@}rALXO{RhBaF=3PnJ8$|aogg@etoSU7=hEa8U;~RM(-qFvnqbnK><h3vim!xMj?d9g+aOK#FTtH+Zi~W>>@aY1KEt4s>}O;ZjJ6**BZ{avrh&nf0eF|44`y(^BffQ8M5DwFZ+XK=cy94qg}=0)OQuk8q%_A9QLG59^u)9rWS?>wsD-+zPtT{D{xVtYM3M^?NYDebEgixP@n4Ogt~_jI9N~21z{jr+VV!cZ&de}9T1(?Jdvu%U9KegiQ<_aop}C<f846^qpNoYO1Srs|+{W0s0(FLq<L>)C;vaKP$fk!c%EQ2BKSEZdN}P@uf6N!VUc8+=cLY_#?}nQ~l2&MS>xZWi4a!!GpI`t85bd`_LVn&no;41d@!OztCH^ul@{5Us9X5%?MiU>*TEL0+4~TGT?=7m+7JElV-4^I_G@OGtNK|ZfEG(KHjWI6T{(lG%tgoRV({H$KD><O94hCYRLTs1*G=4J#P{vFbCO>N;?9O82u9ePVhHh>**_6S1IihNya?n}fE_2+>9rKy<b{ZX1^)5t$)%~1^tXlrn+@dA?at9tSFO6qmNGvlOdIMxQiYl^$XTWt!+aZ3v;kL41F`QL^oMQVhP$~FxMEZp<np8Wi!s%=B|1)On8=9}}klL+!Z`1OJcVP$ZTyPbM?7u~}JE#K)-#|i?=U`GtKrPc@lvS0}ZJ!)8zLERIY0srA%u#C_jSID1Dq<X!%i>u>DPd}r-eW)!awAVa4yC{0cm$G5IOqay#a?nub|OUlnh$VIihA^|P$xELlp0#7t}sVn{!M}kgv^8p9~vx{w%4}a%GktY;CR+kF6p#PJtvMtTzYK<wSr6k<sGlOZiGYMqm>o)NVPzDBVrK?GUD~NipMG47S28yZl~%wf~4E`Z@RKRJ5lojAyP{tE`YGiS(*&|&XNyGFwEi6g@oux8RKc=LVd4OHAxA_dBnw!#U0)EmT(?GA3?#>Z(usO{o5TYI79B8hvh$0To)7g|6f_q4{?EWU#IR+hp7}9?$(cN=*Fm2;fAiE(4qX0({?AkX$l+r8^_CuYS_Hgg29|?iVgvTep%ie_9{AP*XHE9^5uIC6MjM}4@PIkYZ5RR&HaccrpcY^vuFJyxU)+L3Wl>N$kyvWj>8Cyyxrr2wq|{4Q&FiBJeTGXbcf!ZR@6)1j2>LS5gT!{<PaS+B2(0o<=-4#06xwL%`-h=JtX_O41hOC&r#1P1J)Bfx{sJeG$_hX{;l8*X0OSVG*Rfcfmx040{H8t<ZVP2K-Z6UM_c^qN^&2T9?-wi+|xibfw7=3BoGmt8<K(yW5?JZ(G4mC%Qx6ZQ%aB7@FZ2?+(E9)92sPV3wj2j@=Z_(vm%={x~W!#+)uKIL9tmd0A+URPsbQjMjcIw?TqaG8I-w<RMv$DB)xj^y&;GK7U3FLZqosculB!F2QLeshAN@n=Z`iTju?5j86J}sJezR%2Zy{j4_*6uv`ymY!Y(#n^?9qf8yWx+K;OVCd;EgYr`E@XpX+d&=F*cJu`#pxVDcG+%Ka&-4PfXz5qo~$79n}Z{ovrj60a7pXpD<FkQU{#oJ~tppbq_#j>Pw=GosLtd;8?@x0Z%R2k^wMG7r2ZmWw~`=i2bOOm`CM=^DFYMq?Z-aKQFiAecx@e_%jJyB{%ep_c=2lJeIBnLQs6ZKXfqk<>vJ?+9yPS8;-2{m#JhsCOs?NLKLa6z1=co&Rv*rjqu}@FyutV^8Pcs=@You02i6$Z;h<VTgR5qA8eTxxY@W7^~(AMk%NeCcLKVpio2<ZqM`-Hd1@{-}$_-r!(^eFyS}Y#rXjFn1BHd2k)?d36Ml(_yAOaP%PQXt^)QAaf$=7AIY3iZA-$4Af?)n9{h|rFA))_4b<Q%nUs+qdMl*Ia2_STD3AP18GK`zc2s$gX)Oj)-Ok+u<O})ad<y32BJrAZoC=byXk$-_&(sJKi|8=;pdtVh=tHf5;zc~9Gx`JZt9-u}gp5S<Ur`HW<d<aqUa1u}V#$T|I*5;Ld56acXHT4-gcL3XdN~)#Gm(B_zj8lHxBGe^(UgX6I+##x@$mI=atHwhY;2hNL_789zDp$!7j2TAS8zX%Zuin7Co79mRc6EkETOyEm*7gc-lKU(%79?G{SJq|{v$^9(C^?x`6LMnf92#gUcShV`(41n%HK5km}@~|8t{Ga#OCM^pZUMZOVnrgw!ybuu}q9b0B((~R*4-UmvGK%$)`IV1w+(jVH*%-t4|Ef04YrZxTi^==Y>o=mCBu`h9Y1L+om`imzKDh^5A1R{^Qq~JifxSaU~>09)i5q6z)hqw>`It?U?~izeOWZJ1o0Lu|yZQL=x(a@RB|<gJv`I{k%IBew`T|3<Yw#JBSBD0A$L>Og_%Ip3&Nnnxx|@;g$OiI^*jmE>H%uqUG9pZuUNh=j7mr1$&fCH<|D}6D;ZGr9codbG+>`e0fVG@aTX!d<Pmvesk_xP`9IX<fs00w|CL-zZUBAdBRUmh~3gszP2j1Pg4;UzePXfB8PJ(8qV7=m_p%eF)un%74@i}^bGzjY%IPN%8at9@U8K+z(K8Vt%?gk$=J7675;rs!bYw$bQCEN3EiYNfJT7uSsVU`x)J-F+2tAcq?ic(XpYQm;GS2b45(GE*#c&)c^{}L2Q}sByaTP+Bwt=LxXmW8Ervu;G4CzJ+(KWJ$SrpjU?okAb+gd3sH(@YvX!Up!9OzCB)UQbXyeW#d^m~Du}GL-D2ense!?xM(%8D0+pHYnCAijo{E?TLp)#T1adoRITtu)LeQCB;*f1mjhsti@D<Z#91fieb{2<bDQ7_zOj5}dcv{s?YVH5%VugyvU^orlnNX#}YQj`&kkJ^^3TEu#xeYGc<V#N)JlAm$7OoKP4^lKcPl&q10{6c@g>yvm&$K|7o#d6%M0G9^cye3t1e|4o)g*U5hp1PcS6tV~E^2kz(1=20~&&rwx?=&U~tqMMqksLSmSB_doS7Mt~4AfklzMFA_`^;8t3h1>18Hx2QoF*AUQ9rO+ib3n=gbvXV@3kpJILS1~A{Wrw`IbH<Pv#FMvnTP3l6DWAO9y)Kt>J*|K#hn0cj6V&wAQB4R+lnqg^x^U_GZ{AlRA6rNW7^YQsHl|vlUyzO$J+IkUt6w!K>pqg_s58w>ukI4^pDW)^@xL=g9Q(1nWaH{ecY~*2zz>TQ&_Ms_(g_P-~b0_@3wK;1rH-$Ve^`#qxhwXnx+{F-siN0n|0C;uYR3mAR{bDkD81WR94SgcnI{Oz$HIn_XvEmVC*a-)(Sg+O)=b)USOyQ)XkV(L3m6BrCrQ)hZ0oht9d^3NwBto+^|01Xv(GAWiq!#>qeAhY#0UPt*AukR)XfZiBnVq+qotq=|6QtAqh=+SYD`T=(J~jI&p|r0Q_!(5Lal9<?s``*Pu>ZLb$pPstnyR&ULO($`0v5AVloo4n#L2D(l%PIWheaDk?@lF|eVzA7Z&*_9r%Dym0?vP$h;HZ1{trj~l)z@6`RdnL22YO|KZLmC%Xq}PHY;PWw5dDn(sie_h!zR+B2+;NnULxtC55v#+YcM<TNDb~WiOAtdnaFcFhscaX-)~vcn+jdbbhFvjW0ld)XS<na@=V~;$2O+Ak-O2cfm2WiilrG;h3Q0~qkW5Y}`Nr(~)$}_%=ol3C+~u~C=pGCiHR{l$xt$vnQTQ0yK$Mc~>m#3!c&{i;hI!E)cXYO0Z;{t`76098vM%x1Ct`f9TZA|$a+FkalZX_M#|CFY9ZNK;<aKd*$)=`}Hc4Vr>j3@TJqBhTGtRpCG*HF1=qsBlh^0*Pr(B|(lzu8FnAzl~{~N(tC{H##SdH*9w!1@p-*{2gLQA^EXHMo-j8!G*%>v(aj6EaEN-ZGoC1CXAyeNlYkoVZr#jH)cNCBdjMh#XgsI*eQ2=OQ$f_pPBmpM|nrjx;|5^wObI(6M#8NAF_p>J%Vp#DHyNS|pd<lG*)gQwfxOIRWjfoE?`SSL_0OsgDjofS60aV2m>riIt*i)^FDBa-8D$}`?+WYQWiPAu3U;WjLp{Lw80Vu0&s=U#*z|BcUQi&OUMeo+vjY(fLZx*-Ec!}NR0RxS-7FO>gAJHcnZOhIhSx1F;YA6WhHB{HSdWLWK_k(|h)_k}ORnPh~JR+fg)PNhZMfDkJw9e14y=pK&)(69+D8{V->*X&%@SyM0SdY0PWdEuz<m+4+O$IGa&gIj*-#&r+ds{MCtmig5j3F$40$(!fTLeuS0ELn-HYINzp1emeaJ_>dgZJ~q?<98*frifazbOe5qhv)+F_$#sH`OT51bf-zucBLUyz<;&57z<wSNYaC+go=N*gPzvXXM5~jlrn3j7|@i<{D9el+}b)#N`5ZOZ^IQz!!r@#Rbk+P`FzNC*@uJo9Zg4oU&bbqHhPCp^3yly2kSO+>vQf)#6HeY<wG@MX$}BHPn?j*4oh~D(g@n#S`jRH`MFkJeMcv`;EBCh=9MVR^$+mq=%0TI=GLIokg7S90zSmsEIzeI_x-okjKZ<lh6<0F=8bAE;0~CJh+<BoObtW?B07zsMyX|WOE@z80r`w!y7R)>6-K2Pe&`sGGC5?Yw$4UCW}pu6f@F-KXgSR^zYS1IM`yO^RSDFN7d}~cz!pTJ4^nYl2hBMEQefq^&Ih~DG^+x|YPX7&&x^w1g}i@YvaLxwl5>g^(-0A-UwV;0!Ioy~-&sH&QvV#=cur+LtCQNv5yXJpw?yT2v6a+f-~Dy~Y)*#pwAqQZ<*Im<l2Ny#bR3d?cK0{acH-}MrY<13^d~8Jj;n8jgi^6j)R#gC@R$*uQYaRcc*vc~4bJh&UeT@1ds?(BdkHg^m{~c6MWBnp5lE0qQ5r(Fib!Hg7<}i-47z7OWQ3IK3u-$yMuA^ksTlGL_3}{isXMr(7t|GP%bqC#(F3BCRkVimspg{fdTB|`%nCkIkIdVI{gI#$(unC~YKDAAmp?ac1k}4i`rGLbQjcQrW?@dPhneVN=}8HSKGt*~?h63b*}&%Bsqu}|vDAK^Sv(ceiZp41BNCuN?V$b8F>BE}ff{0ha7Nt(m$Afgj`#kiv9AC|b)s}-|K{94G6DR<2u9Lkwz3&U(uv5$5V)J5u;>50m9-tv0v!jtKhHr1>p(?9oGt5Iz+@M&15p>X@kYaanq$IKt_|2*+^Z8aF&E2)MEa!NJ`yku)1^eebofiIf%&te<$FwEIW+|rRr(x#x@1lY>T+XUn!7b-FA&WrYD}C=^R2&HiD_d_8}8&pu1l8BHB}HACFK8ox$p)nCX~6vR}4%xWNu2A{0%aS_R|cL6P}9MG9`cQx`>{_WHnm*l8Qv-tbMHw>6(jKlL`an<4U6IP?v)6XvJzLAqgMHN-~(29BTuE2Hts_{z=&n_Tc*-V&glIQSV9z1PTrib?BgIUiozMH5Da!e4K(Jt3wsNy(QR>y0yj%&wVG^jsGg7ZR2aKp)t!pO_e7UnW+1RoI(4`yH6^5^?my0^l*2e%nZdgdg=bIHPdMaG*DWmJB)<-f31LAmRp42p|)(!5yD3*2sj1btyDJ-nly7lIHYj2med+&an|WT1oomwsY(;dkTo?>R3iRw1C@bcQ*~+uF>aNmDY<2vE;u&d1+!4aKazN)RNcl;Y)`}KNu$c!2;p^b$Bn5bs*Vt<&IQ<fn)}XsfnP-gWd^i#GO6h~7weeGc9>>4_IGuY_xg?;Z9(9a1|4G&8&EG7=sDqCBCcagDc7SAS%`1~nraJKpmwsTbU-eGpj8Pm6{p>Fg8~511}KI2UtbIi@wKw9$Z7<Q%j0X2^S05bamjJf5QmwU9Ciueae<kPr<Vp*&v1BfsgLV{w%<m6$xdzgL%+<xao&vPKPagvUNz)bO-3W7i#}ZlUp$LcM<HIE6(w%-)TYkXQCAA&y!k0oduNMmp>QeMkWA4Ii$+ou<+a;slYM68EJ3O@sFP4r&o#tFWo|Y_!xR1a7mIH*Pc1FW1Q`-rL^--r2IPzmvu22j?fBhr5#7Mt+XHFXVk77i0<uu|v|t2t3l;uk3$G`3vT6Z?@B^v{_^TTNmKn==AJl)z0x^J&K5}k9@7~pv*5ijh^j=T@wWlfAPJ~w7!LV^A>t_eCwmM2?POx>ggSx^du!oH#|Au@S8H@E9QHJwcyK!?ZQVS7k$9zp`cj^Z9sBia?n$(PR*0L*@m$#27U-ycT{jQ}AZH6nDgm~-*m)ZK<W4*q#FOk$Z7*RAeReX-AL`D?FXWMd3yiug*$wGSPgY#Q-5PqT|h4KNWw=O8~&^d<8LoF)8Ig-+lu7(UK{OjPW-Sv0@GbZV$pf6gY0~X`EKV?p}`_@0y0D~rTH-*<}lf6J{alpUq)}F5Xv9<sz+DAEg9wQK+L*71CvmXEg#~tcAzxH^Ad#1h}w3~%JgjC+fC_24Q9{*<uuqCC+lP{>2PAdWEvH3i#W)?G0kD&y3$QMpy?uPkxgMs|fWG(8CZo1;&?CANx0y;T}1iVJjVQs`3DLd9{lM){z_Gm={w@uZdQ3#d%Lw$w=F862VO77#TwWB%|aEQfTTgrYx&dfRmdgm8FD^&tyqN%p8^<aQxy`sIm@N*8AXmDLB3#KRQBDq}tET~P+SZSo35RZ3I?&5IK`;7NYtJSzaVmHlx1B^)bn6E5ugar7|O`C(}dB{(y(p7d%&Zlb5G}f~e#a@z#nej|?XO#LgTtK&5(L(Iv?p~_gFP0;M{p`GKJ#__)BD;m2MjM}`JDLZfJXD3je9`vI$VvgBCs?4uMUG+^bmces1FC#5>{%0o$=nvq<~aZX6axa9t%Myr5Q{i%0Ag*z6;7%v0sw3^hQKPY4@~qs5NbC#Csc3%+5Hi1l@Ovfdd8M1rIa!PyO+>8-5UTv6#y#80m=ck0r7DMHr0%L(afod@fc{napm3FTX9PtV~*?1PA<P?|F-G!YmO^X&b_SdoknHIQC;i16o=+9?+Cea8r?fr?zPwKTG^9Z?q`fo!?IAEOs}kKR0rF9L5N%$WscpYZF?%c2Mx)LTV1Zrwff8)R6sefM&!NTZr<`~Pg701qi3hAoBjH1n@XKP4Nt`)lvgEN8zIWH%m4$m;f-<RH(}&FXS=y!{C&tbw&&7ksgzIWxTU76zvl05KFO+ILU`~%NM%XQw9%%qq)dgapb=_91DJpi_93*ehzb-UE}|_ULJq{oNSkVu-|v;7jGRLiha!7!a)Z*N13~a-9Rww7W*TuOb#)(gkE0u37g9%goukuatTNmnr|dxgyz?3FJ@)1uV8&b^O!FgIomoCpN11v&q$D-at;&vJ8h_|eF+NkQY!$P$-yIq(xNNqPWyfQ#5eOd$5D^H6kbp?9zBypT6-R0+wT+9(gk!_Qg##OEL&6aPB_IVB4j}Y!B*~>`q$#v0eadOchbDPNIxMJ-rZ(WlgUg~cmlaVD94n+r3j_lrC8b25JUCvj51i;Aarh|71gm<7t#}oK$_|i42)(<}YHD+HcT9(wlijMuO2u)<ZRA?-S2S{-h9cx2MK4;nyv|2g_qLUVxLY^6=QMYmt2oE4`zO?@_Bq(WseH$Gp2s#RGP!W!!iBV9!@*oC6cZ*;Ojw!^(m{7b!EZxNkdQP@v%sR55K$BpI3y@nAQiwk3xk0P^8kWL%|`=DMTDuycxa4)m^8s;V3LOd5i&TF3CCrBtA93S--HrSL`1A;kwhXfz$ItY96kMcD&y$u2{9<Cp83>sZx&eD1hBqY0CJE_9?68(2j#90T^hNzcDi+rUsbl79ADi=eR844l1DDBvWR}Hsi4}bthqRLxj2^VX;Xc0J9AJEq*3LNQ%#j5r<pldy5j7$MmXyV`iwO$E-<2FBlG-ZHmGgBLQbkf?4FKYeIqN^P{pIW>PGHyJaQb@5xdwMTcp3OGEmGo75f81R7$Dtv}$|Ty+!jwl}}Z1k$P!z%R*VD+5lEuM3JjB;QU_KQDbyh9A&IEUF1+pwn<s_5<h-}Y__)ND;3Rzp69%D&5DzY=x1z1&9d1cyzd#e+{RBWJCBao@p;&>+~!Ty(PV`5scUC4b~?hzx2ap_Jg1DmZwm#P5}GD~BKb^}s)0$N8ih&;O-M*;$_z6lZXh4ef5zeXNUV#q)CHf|6su!rcjm2+lhZT)>brOB-`aCM=gO3^ngXeiMs3C+_!xVrW~>dY$P8&fEGk+Ehxj<pK6^KYLagk+y{S`_YC6Z>|F`C+d%reb@142sez<Ms+)}+gNjfp~nR92&-eb8AFf=^VNRw(2Nx48Q)K$C^xzDDY%*$1+E>E1R{r+qvP)qfnw7qkjs_J9TQ>P}ktDf#<F0C|HyAt2VvYYKkZdsF=uTrZ!Zk4_}_Ut?5Wsf~(>pCC*rdkQifPh3U%tuT8%pyY8>0)I}+>7!{CZAdzB+9rW9>%FV&&(K{G5l_J?2e^fW&z=Mu0gpne~_F~7HPKO5J}!7UmDIIsG<*caRuFFNt>fi{q<K>+aruaTr+hk$z-az$h-Wt+8Gi@GYufsHVKj-ozC&7h_lPDp)^=Mm8nOXC}vIGZ=nYVi{<Iw1qC+Qz(_PEDS@bC=Pdg=HX@m3x3vkC+03(<ZPO+$B)VWz7S$G}>asg#&-Ew7^mpc+RYZvHIR1QdQPevB1(7t7C>N6n%!o2zNR~)SkfJCLNC{wZc|dglKml@aT!2w=B2f_w3}_}32p>pEQ3hz;&;g-Jl#9Ax0ttLzp>fdQfen%gDv$sQ;IV;`GVqcp#14&)bb&B+PzZp4mWTytL1|19yLe<UXu<*}ARwI97D^Z(>4lKQ00<N?K!rpEbbtWLRyjt_ah>b$fuPF6@i~s#bStbYm8x@u-aV!KGSwf<oNByORXzEApTFji$9MFVvuVGp+tzhYwvk!W8L#w8d+$CP^*OUGI#XFyqUv2PZO53Ip{Kphrc*t!cXDfL^t86!&blpEKCKpmJ8!9B$W{{;L5!r7(ctc7n?YrO%;Q1@04QYGRCSSVk`9>;Fats-oA*-7xVtrXuaN+|)rn-H)T=0d@3Dt6^7M3@wko+RCu^9*o3Ss8W6sobtX*s4+{$na@#AbUPf)T^<qfaaOfd||1`L)*O)zLt`KX+*H1|pb{nHIW&_*b(wp3;6!e2jfNSl-4s6`}J2-4qjc4qUp{f3#kc3fTbjT>D~3Ch?iMPF6c&o*^^t8;`{z@?AGB`s4eozoygP?NB_(+EAtdG_(>*@*HC@#xhkmaZmYHQh9dM%QXImNl&8HcPf50xbm-VE_~k4bH^jcr+RiH7%#{1AnPDy#ptq$Ol$VrCqt$Vq2{~4ygV6M_X_7dF14NZ)Os3J}uL6+7@`$Uh*2B_MrL%GG$V?d3_R$LJhALr9}xN?N}wuAAF|E+;r+Hm8VMRC8Ly#k7Du_IDsH5AjjAp(KjwB@#-n(8`QnKUAYdm%WY$&BGkefS5;<8XY`yvH>Gtyi7I8qu<$b(vfz^c9fC3+KbbGRF`=y&n<7nAxqMe$K9>cQL2UDWNEnmliI^T5D(G1(fxwkF=3&zZTuxt1V+P0n`E287i$ln~sCjjk&w2H_1KU4nyz_@ad&Y9#K`ySK)V@nctzR3SwNK%tKt!&59G;rVby~+?O21?33-7(i@SbJE+Tl1{EwQ>1h{OBrUMW_1&w9_;c(~tN@Wo2Y^L`Iye=i{jFjsdL`r1n5oZn|V=tXE$N)L1Wz)QZ=@X@EQ;bmRNiod9}Q>-VoS8t*jGS+QFHsi)1w%9mT{}BseCaB|n7bL#DgEtWsZI^yhCIQYkQ91dn))W!aNb$pz<yf!j>)GZ(jCWq8yc1}gkyZ25B5#$raKdx}FA$iOfQ)vBh6U}sf&W7S%DoLQP^}w|Z@_?;kEFkIcCijJO-e~>&^yZTgzn;LqSO&tl=Bs!1sAAb6%c)j1e&OuvgqLP$>1si5Xi*jyeS&B0*Ub92+6c1kth+PfawmMK3Op5SKZDS?^V|5G<HixPTgDj>&5SPSA@}`q6F+vS^4X7R*iDEfY!a(Gj`n||6;GablC_NL<G>zU}vxgUwC>o@+3&z2p&vz2O(oc;k%L|8wfV%4}5B_;-0lMIZn_jHhsTC&>3yP1mMU^MXYhrbp|>Eru0hI<yIg#3gc(=4a7EU8qr_)SgojZM}CTdXTJ*Mion1#O*n{u-R_;GBbQh+7%k%MGi$zh;ysdtHzVeM6a$70%mr~GU^;v=1lrVKM&vu_Ql}yhT<7ndn5xXhvD}?U<%MY*JScUBjg6p=0-Zp$mjDmqDh0{uQ`JgIA<Uh#T3w9iBRKA{2GM>SXg1ksNu{z}1;Df66lg%}7|Z|74Sguu+rrq&-@vTMJzwuqtjU0~Gl{gAf1S60Q@VokySyK_@;QQ4?i};0Go@;cmcu)t48rNS0}uw_JVp4Ap7E|J!OqVIdUxj9p;;{RDv!t6JuDjc3GCz;oukJrWhq?ka(`CVy_>Rm?D|0oGlh>PCx{cjG9zI|b7Os`_>ic>2$mRTkW=3*i>MAwWJNu>SD->OM%j(1|DM@WS=<j5OGiiv-k9r1(wU2hGDKsrLtmjb<_;mlpO;d`*7DsbHJ!K(&h>AZuoshSJg(^x1?~f|^;4krV@6x4xjHDdY1s?MhA&_HI-{H9|40l6pp;zuTRqYlxm8}|#pfa?&18NTZ`QPC=VJS-t*no+;q9Z@Ic+r?mmkZcDVLQ5ceqG-e7g&U1@sKT!T2Zw=@urEZQ7RM>274o$|@4f4SH<N-$d2(5FN1L5@MZk5Wj@)=`4xUfM!i@-~oXpy%4T74>Ip*Bn8dN4O(~0u3RAHj(USwB<v_qXPJwJUlxA!dp{;vlnl^oMbm%5IYgdQ$lDi^$S*>+puTG|Vz>F7D~?Ab7<qwFek^1Q0J}RtjrpFzQH~dbyOzg^&hAbHtda84O;zy}1}+eNoUG{W0HvCh65r{9lVC!rPclo}7;p7jOzvTx5VOKM)D`bu(8a{<=1%`wZa~5FM`H^9x)b%*J7r6obO}^jMQ||>Yb}~B>Elj%3V}^xc89Q{bWL7J_aZ4!!uCd?X;CsV?T9ICfNB~47PN0E0s=)!H(A)xMf?~WUBgJ<z8-)CGw=v#N)BY$W=NS9<wU&W#(a#MPjMS1vmT6SBPAYBLGK^ezVeOStsD}5wwym(k<>uEl|=cn9P7L-_3Kog`lv2C>Im){e-^0)x?djlpO9n@a_aAIJC%CfDe8r=#k4pFchuLFmH^Xs1U)G_TJ^2LziYAO;c`Vt=M*S5MfI(?WHzt=Fx=!}oWQx<YO(mV{It%!zB2Ctsjz4a@x*gC7F_Z<1WN9Ud8Y{!<U25+T|`TqO*oqNGV{m;KxT1uaXilC5D53Nfk-DW%-<BLs068Ka3^qRS;iwF>GOyc(&VCqQFcY`(8W<d_Ryps9KcXXk>wMK3j<N8yW?$+FE{56erE&_!se^EI~dkuVY2w*h=%i@xsg9B(s2+i)xAM8K;gf`Am8<!B9E&1S?JJiN@fk9`RbBw=1X4kX52P*&cz%($u(bRukV;I2~6enl$V*#(}`Q$-zxj<o|vRUd5WCZz7i%&w<Bizl)vL}Wb_DEVuA#kB@az?l$9{aPe#-0L2!3d+`8Az4<bjIS5qR5p@k3uBpHVy)UP37T0J@qp;MLf-d>M3P?VTjk>rc@X7U{3>$G>iSB`&d{^wq)MLQEuvwee`fFx|ZQ8CL2nK?)g+?ekyKRZCFP4VGCu+V-1Nku?0>eMH9b3ocer_1P1jf_u5h)`t5Fl`Z_pE}TE$S*%0h!ET;l&`&eBRh_`0rLntS?_#^yIlt&W^yaJp3|QW?MI4NA5>Ft><wskFU}PYh@HS^cK;u4B=jjk>l{<!dvEMiUqx@-KV}$8gGeUIPlY;T`g@17nf^z=W^;H37?b5~z63#JhFEx4!m`Y0A6llPTB6b!dHM8Lp%o^qt`|W4t*)gCgA9?%d-~g~1`RBVveeVRyiE0LhWhWMD@aHJBsZ(NWKh{>7P+Gn2u+Fy>-}`q>OC!|HGR3!tfQF;SY8`DTu1bylsN*$=FsEW=-2Eip~1*`qUBxe8d(r^jR3E=)ZUI&eF6}m>JP+&lF(7<1s=QNuxFI?8SoiR>#HJYJ8JtC`u9Gs??*3=q<<k|j6fsn%&Qcp$=>1_xY_>tH0~iX5hIcAJLvL|mWl(K>Cy2WT$~>pF<9Ntdw{SNv^O&IaeQznh`V+Hl^{WW`Eo~p84#j#PHB*(J{LWKU85lsSp;T8G(~HTpcUHROLEijAoO8KrP$=B<&6J2{<}Vjtr}W(UwT;&*&+7L09#vsi|=>G=C$o`tXpHay|u=?gMq8Fj8GHQ?!v|dy$Ufz*Z@>$kYZF~*MX{)!d8RvT1Sk8CX~3G(;P`+P1@alq)0G`;xzstXcBRy5gs<^CiG+*_4F>5h6E|3wg~mZG@<`f<HO(JVxZ@<iv<kr-VA~@e1)Zp2Ec!?frK2++^2*@uf*Y89%^j!NKNuod{^7#ly9D(NJCa2x-(SAE#5z-a?tmLlX(UvROM!KKBH@1@-{Dqd{GJ>QA7-r?HY8X{1A%NQZlQg)fJNQMe?plK?Ak>ODa5B-yhjAUx0-^X)P9_HS;*|143cQjH(mu_q|Nws0G~@K?=~y2Z(FGM5?{R8lwiAm9_A5r*a4|M+abZ3MoS*TUVU5aN;s})1mwy!bMtHXc|Vy4velOld+80=zS=I^q?0!Y9c8GA`dZj2cHq3yg&WmM*h?1C}DgEyE@mDK1Yqww30!bYSeOn5A&Q3tbd8DqbmjYP0^w3NNeI6it$p@&=kT)UA#JwJc>WnlJNhP!j^_LU(lp5q4D~$YJzA0!dfh+VlqQffCQ6Ik?9$p_9SCWhR)!1!aD*8e6tTWMxm-nEx-#>h81vZWX4GvbG|g#ZWouh{9^mr>#dnFxTo>Xg^Q0(=`7!r2K{EZhU4_K@)NMGb5dI&e<%Rets6WJBo%iN0_9e6T|d*UDRIxV152hT%UlyH{b^J2IIJ)uKvhZF&Bza;65f7{&dHrPT1NY6xSvp9)$v%m=C_axgChzHtHM|GS#G00KgR;$Z~%h+7Xo~DuJ8a!f#{V6bCm`@oWGt1qG%|;=W_L?l;~zjy1!qzRt~!Nr8E5^4`fsBhkLL9t3Os?CC+J+<<6PzW2nM3Tql^QXF|R2eMhenBQG>$npUOl<EWGx3mI8or5DszBH5e$Yw?m0VV1Z;c`%=+T-zlAGohppFIe1;gdRJxbb#Lsjm*~WytYo-7W^u<SYa@ZzXpWOd#Gk}sJ?&bOEeV3z8%A%sh@~dxQ;6GYCvEX0Xa*1bNLD@Byaa+;`0yf_<NuE!*UXTwlEdhJAh?Vi_nQnAyB4((F!??@eW&$Jr=lyQ5T6EwSz9?ls34q2U?4^+K!v5{a;&MA2w~b(1BL7yl!GeXOp?hzsM-<x&X~3Z#<AHV1;|EQ3AX-3K9?k*k{JT=Um1+^)lx}<RBFcj&-@$)WM3@=CT~ID7MCuHAMn0*F0N)*_QMe_8cy)4;sC6kHQ~N9|lug_-uA_9i!rot8Ld$Ekuaq+E_QhtRcMVg<A~KFTuUC?Psb&YB<_284t@wMH#!KXo3dj>A+%P8_&+L`u3eMwa8FqP5R;lDtE;kV!!u)1V(BI_pOkxiZ3Ozx#u#rw*Xgi!2r3y@-g2&(~ZX8&Jp#<<!#UJc<bMb@nL@(!C3>87he0P7l`xH@0JK)k4Acm8mRoCpHpmGCs<0HzufBA#%p9=$N*n)teih*lMxT4k-Bd0b=`0Kd~$v~RGh@mg&G2H{fy4In8^8U8%FJHVQ4wj@qeYi2D1t#e$rTDw}TVCXlTq^yhG4w&4?*hz%Eju!{ovP1xJ#j^GSw;<!hz&KWqpx#x&Ugbx|D%mY3NVeOdJ9u*B>N$L-ofD}gr}c)#@-G1E0!G%y;c9yDSrf_)u6W@BVZvv+R~7*2HZW)lmE@T3<C?;+smhm1f!j3zb+*;`<Wlf}X&Ipq=HIxk;MsJ&>maQLF9CB;q<)mk8drBBN;{F!V_mpmMZGddL@NKV_XS3UH3KO(?|+o(LLk>dMhlTQ2hg90C8mQ_X+DhwHC9JM}thEs%>d%8>ugJgQ(BSC%3j2(&Q&dzt_h!tlUw~5=nuGe_Na(H(sZFaoOd=UuxY@$1<ql*dTc(Na6ASz>jKy&#$4b|7*<B02g2!7@_eb{CZVK-R7(C2gVxEWdTS;C9@{GNipB>;2;TIps5B2fOw49*{!*o13(fK_7T0m{eQ8Yrb9;ugMc6^Mvw-7FyZaPo9W>8rnlBkY(E;O!|07@_=s7{3<sgMPy$){9f2Sy4`NsPO+j&2RfZ>kr>!4>>^O$}ctmBmLi+Od$SU)+J$}$x$Hw_BllF=macrdm;Ku5C7?D<T}r&L^&8eao@z>N(p!H71+(?Ne4MM)Y*d_Xs^ZDwIL`!iSysCQyZZxAp}PdiLO`dFvIrOjeZofb$v{EF9ExbvpFNc{)P$P2;Z**kH}x>mVz3n85=6ZIV@ICaTw`?ka0Hx#2HTHX(wAF+iv`HMo=1UL2zFq*OTcBO{Fm31|I7OB{HmvqUZ>ldfYr^bpsuz5o15sz87c|1gyANHG2H1)zTCd2mbBF2Bq^R{{l018mZnO0v8I4JXj@sU_|V<4AvAlUt9`ny=?dFVEQaHXCOcH29WM7!qZluDh{o!_O1?+9*I6Ee!%s)?>vDVs48GFt#>C8YIA!sW6=S#nLHdab<sYX1rnJlJvG6%v;&+nYbtJL{}z@%Zh@LTDi29L!q$70#w7rwa2&hfP5M67o0^^}vhymz3j`U@&REAcON2!@LYWGR8pa;Ap^EJ77PIMV6WRrCt^Yr(!b~xv%SY+Yh!^2<xfmDcDHDyBq=Ui|4gMo#qYnsHL>i`89dJ?|^iHGr&pe8AfIdhqbQxR~A2@@_VIV}Rz&`gYm(BjD{Krx3El<h_RAR6lM+<GZa}`ZMwJ}4#z;n-Jru#Fpc4HQUkmFliTU~FeZ7g2DcnPJbD3gO3KO8vf8NI3DMEFg+-(sv2NqHi;E#Mn-34%}A9<37VN>}vZ^*J!E4uP_)4gdx~GoDt_4bjuhDnn~du=I!E2<~{yVXgaaY2Wv%n!>WTzslrvzQNGv<krvT8AZ&HU83J$#V`u3;jEhyNpoI5+RTOc<&66`>8q{(8v)`~viE<$xdx^TaaYXZ-i;aqvkllg`d-{xt7wa}Bb2Ryxy*So73^WwZ-Esh#6xTB1kf5uq8L{M+<FO7f7YipBPWA7sRT63>NGg|m`o8TF7=7a3CAQ{QFai`T_W|n=-w9JZen;G+c}P~N4n#chZz~$)x@(?V#B7(KN0a^{5fz(mKgNr!&WBH=rL_ga@4)cA7=mbL4U)>-JZY0^BUtmY}UKn(Y6hdqocunQoss$Myb5|R+Yi7*~H{7#`6Pf0?Li5(nx0>d>EnOJZ{C$Wc}@UK463bw;L+QPH!EC+>y_P`&)oBC!`vj&hynC%k!~n17wUr4uZuRw;$bBLCDYdg2$sbTr|3_$b$?zU3!1wfL(0Rw>E@(sS4X=6|7uxTa@`R+3V*nrDG{9giWCmu>7}QDFAh^`+R`?8QpCQQ62cxAhiO)NYJ7ct>Kz3u?7}q!|MLIt){kp-h;iz4R^bktk2i0Ac<+5wxK0*e9xXev)Gfsuf%9T>FKJ0Kf;t5Z}b9K1y!%CV)pbV-Bv~mRZHcpGpwFg$!FFwSHAWS>)r{J`!>)>*eGf{Me1Uo%dqQ}j&W2Z$36sfZ*JP1r@jEL<_Zgt>=WYatsYV@P$Hsp63^eOyqxF`BpjIwAelrc8dgj;v^h|=yCh<HMTU`l8!HqANmTqTf8kXKKgu+gWbY36ITsn@OHmrO7cDSjW9-HNW4}SJVl=Fbp>9!)p8H&ulo%A46_XCjdGGCfW*Hw;^8yQ)sfTSPvAqvL7E2DjOvM${v^T|9J*PU>BmPAS4}7<niwcuIYroN8oMP<h#k)5{C<RIR2#FE{L<}33?UaSocky3k=)i#Jf0b2&h7_c;(iBO9c`yvH;2@EzyNJ1ysSvn4%~Ct~dj6!}B#=Nw89PfzmI3t-(pv7Fz0xK&13Z>?(Igf*cvp-7aqAGU80RyTVU#3Hak^->j0k!?vy*JBgXfrGX@Sc0jzqTEPWm7+9!Dt#gxnhRx1mH_d>NCH#G6<@vROUjo{a+*e&5IJrYSg_W!*>ulIR=YclZUBVn%R?{~`sNwPw?ZPJ7TMzt5R)AzDF{q6bQDc{pJCRvEhWsKov}0bGn@oqTdeX)u5&5Lf_!cvulbiO{_Av!Hy-Th^;-VC?Sdl`y-LtB)8CpE)IFRbpK)K`6lWCiMyRH+Wa((OZ|mNDK11soNRE@2iD<FTGYfIO)6HN#@6T9+gW_CZIW=-(VO=_oZI6+@I88`RNs|xAe+(dIdS<etP9YB6R;=ard51Q^kiK)@w!dxARq;3%6ffUhjJQ<0OibiP~&|VSe8lcL^tX^?qxSC9X1rtdm*2MK5L1M-&6?EM7;9;Pm5?nCA<6Uj74YErbZOqR>)b9z6iXS+J9t(rAP7_j@TZhP$XoqC4B7LU*Lu4Dp!KK!{>Vl(9wh5nHBTvm!Inc1w=P3=5@Q|Gs*p-(kC=WnhjK0<y<CnZKn^$JIrPGo&3fi{^8n=KDfJ3j76*>2mhx%e?mj_hQHX7D|)SaU(>cn6;1DrQnsI@}YfmQe)Qh5y*LNN=f-*#B%kga@FOgLMNj>{m-I*h5c_d5^f^SMvr<RM0^8qq(0tG%tQ)l$yS0fDNrq#C7`&g7;Rrs8NX_hSat@s*_LbNN*|Af2$O6tiK$!$TfKLYO?-?Hut@s<S~^ureyqQl_@*`(RA$>kF~S+TlinxAZh~Lf-?ykSfeo|L1){s~s!5(j)-gL?d7U89xNV;>v~;-<>IyK-h#dxj*h!1Bn1YTXF}Jew--FL%_vBgF8dqxhYE+@<IC86XzPt_);+Y;W!qFP)%Kt5QqKc!8ag?XUoe$_uo1W9eyDwcSaz4YZ++>v3`m4yb0O2d#dr}Is>WN2V*&Sz2Bn=CGzJX~a0V>a&p5h?YR64EBxU8^ki*_E<j-aaX+c0mLJ7poB+cy=%38t<cF5dH|1(RpCjQk$As0Fp|P=mV+$KZ_o_VfWuhi@FEUzRRT;xHXcyVEtFla#PPe!@nVzx$9d5R}h9RyI+`@>zGM*k4l#)ZJZd*607vy&Mw#P+*CMAcffifwK^MN<;FN9ka**OG%@sQIwjJ4ia_mgqfFAT4X3mmPckYIZ0(ZX9`y_VF80Xl8XXCV@yp9nb&DKsWZ)2B4<LpYJkIOOd&_$ZUU8^PkoFf`=hu2SP^OY$0|}u8P%ff)Ik5)?-zUvqiO;H-oaM>tnTa<L5?<rhJl39lF!oV@w~~3=0FPxJs;vQ=R?%oRt|&E1OAkqLTh<8e~v}3d>d0qv=cwBX0E^^xgboVBAla#hRk$m*#2nbF?25Z{tY|pUrNI*Ahg8CavF8leb{6GxaEm^UY7oF$$YJe_`6t@<MmPLQS>-kfQ5aixc(?giH2M^1PYL{$;mmQcdiN6+7ZT+;-Z%s_cq5oV)z~&ynpeB{7~m|m!bJ~(!i<RV;K^I1Z33i@6+=<&A4h}n-k%i1HO}!t_)XimG2KF)pBa5Sa2Cpb`*AubxVHeOhy0_r(n;Gn2o3|m`C!tsuk{YGyZ`9#abCG*wOs_J|cvdx%+(MzlDC^N62DiT)qI!Fbg%Y*|)tgsSJVlw0oylq|vpri$<9K&jL_$f|Ax+`wmLq55bGXT(s3oBY?6=U+kOjw8Xp3l|_SCuLxwcx=e$c*ySHOsS`J_Gw&ubj1-nJ5y)m)5Mho5Fit{9BDm0aiF|=sZ|xa+Q-TB2ext!rWYvYq<u^3(0Ex+#Ho4G_vtCuj{B#97-gplPBW}29=*%8@xY`yMo5Tnby`2K|;1DoYt+hoQ8}p=W4NxzQuA_9?FHvz8a=s+X;qG-5ZSFpb`E<an6ZIhdlqpcp0R1tkIlY;%8h7#^f`e3^T=W|>QD$g8fSP}&@^Fo=uqYA6k*S)z9<Gz-86j;?MOG1G3v~!08ul&9-~LYafD0o6Oy_19O*alJRCNuz{R&mKbd)XDNW6<Jx7&3fnkTLtvs*}<bVr=1@^c-LKoLsth{XB?H|F|u3OD}{vr27hrn*c4tuPCZn~P_4wO7#7q4}|KjS6A#TZ64fg)HV&L)<g;GG6$MyHLQv!4t)E%ED&YlbfyW{@q;kCIep0<iTx1f51AF%;sPWO7HxJ4NwuIe{5_;iQ$t|1Tf8I)xQti`~TM2#DE9`fyG8E!Vri}Xa;-XbkmRhT>(lL&Qm~=Y)wWvOaO*~mAX)^S{JyBjDu`}$^@jvv}BQ#6kf9GZ_zo21fdz`nMN4Q6;RD}v!_KiRthbJ6G=Y@Sn6Y{xX#qqxzy^rFaTf>NR&Tgc3tWHyQn`}^cQ~VZTh&t&|n8RZ~IU@s_tg}_8sqtyW=BV%DtcvYuNe7gKY^*=xB&~w`>Y~;!}6YP@0K9`p*IOC#GV;XL3IAW(60f05F}d$dAYn1i<=2G-j{_%+Df{%yTI&i02#I2dd|hPhUF|BenP)<>4oN*>D?ctGiB*tuhQ1I&mbZ9SU^KGRGQovR`k>7^eZ6R9QNa-P_i(srJ@%J^30UUES4tS$n+%IV+(?Cfw29I9>&8k8-?uaO?fK>@|HZw!}p~`+UvaXd9@zHXLXT42?3K-Yk+HfeFRZZ$8v6WE6z)4Z9kF(3s)`Y&QgaQR%ZiobJIRiH$IJ?}RBf8)2-(zCF)XN>5QFgf&voDq!8x{0kN#U`Cv|<U^*=07(0P5>~SRekX-U8+-S$NtSWLKhOZV)2B(JwVjImX#_`mSzy=++_&Op=0bSGw5g}_qsVpOz5t=feg*b?K3}T$%q{xy8fhr*!GHJMHL0vy%%a!2lu4E&qGJc6F^-sT3eshh+ncJD5XQXUprkkoTOYv!?hi+SM=jv(-_Mj_1^95_*~rNVeEzTt`f>AzTdZkSpp%T6+Ts2bNshf&ZTn+H$GPJ_cV*Xe1E}$y9^$PZA%j4huBi$&UO%sUkPIcm3VoQLX`0W6_2viAhf99=x@}`s){Y-8xc8q2Q@HN6JW)QE-UQcE!}G@IOy!SlaXXAv)wl4l`zDKN8W{{iScAz+f4S_1Y7Nn&oW#^dwZ`(=<yykAL7Bi2G|(X423126ARu*;_w1$%$O{hz#T}wnZJ-|{=OKa&kBL%9GMLNoM6tb*O^FwZnay-4EZ!_cyt+)laX~?@4kaGFln79*f${(r?ArhcFxqY@;|qD(0C(8bwh!ienljS!Uq!Wr^+FB7V`5NM1PjdH@<=MZ5SRoBB`;Q~xAZg%E+S%qBiq~rPC<<g^S{(+cN-$jr!ogJDon#wo34pKB+4X`+Xw!a@hzlX&NnR@88iWD+lC^%^c^fRP!y9;l&$Z4sOql7#MGKNTO%H>RO&I5QU%8rp>xX`YyVm-quOUut@+3cpWv>2Hled|Dtw(BWk^xp7R@Olzr(JSs)&)nJZp7q2nx!d)PQHX3vnmo;lw9K!z9J-HJ{}nk}~;U-qU>X5eC_a3SG*UPd7jW0kXqkMbH6CuC1qDaX@Eqt6BqWIOQ)7N4~m{@!r;Oi%G5fEl2}Ie=5U2y@-ZLqZheuQnffXVKO%Vny;m-3iObZma;BHu?+K#oGxHtT7YmRWjSseLg)?Nx&w(@`$C#eco^5*s_0m<u~S^b2&DjtNGc(#n91AL+Rl^1XxqU{IrLb1@wx~R_Z`f7(A;LYCO$q5@AM^dIAI#<nUYa~HtF8lWey98!KN#!t`%&hkt6xv&Il-@f>1z>0pmb(!ed1b@XN1WL$|d_=^9hJNF#v%M&%>AHLq}+JVsoOI;7?l^0iC>2Lw^hrFuTgWaWtu{9)k|vQltLV<Ny6ei3&Ak|Q3zYQZvXrflYs_x^zO)*PJy4XVtjz>Bd@EK!=mfI;IG98*}!B{T!9A;@AS5^rz&YuE4VLKpN~jOZA8IxvP*Dt}&TaVIFcG99{x$?;|nVIK{<if`<@BK%ImgS5pNP8JX^&}LQ_UMTI@esRh3LfNk$ZaH$euUw#S1Ryp~K<*5h>vRNes41Ra0e_i%ZyYiP*d-*&w+XIdsM-wg)27SU_3uu?427Lhw8{qyWjf<%^K&Ln&!m&oMjFBYMSL{EYP~@>8bR-iMtI}oNe=pG-EsuxQ%jx~6X0>3@YrzS_UX7-d58^qDZ|%+A{z(?mDa-FeQ*!~Pk40%xOvPgC|s?fa2%K}?Dpn9d~u|jTelJY&!>4K<$-WoBJ7V>ye8s<%}L?pMEUgo`iv>~EzOX`D98uc6^Mt(;h-Qr&I&bA;%#Xj-^LwDZ)C3Y#{3fT!pR25zZO-5W|qZ5zrY`oO2&e7>YxLk0wy*6dKZ7*YJW9~P0<S25mLj8B|tNhL%7BsaZKf}CI1)7O&h)ArrnLyKiP}sz``dl-6g=wYr~ftkY4;|E5j)mKuUzr8O%iuFPysSco{!qBJmaZm`S=}OZZ5ZU2PCR?sAh+4l@~N#Jw<be@}+f|27!wWYtUPN_@v~jW~Vu5b5{#=ZCs5tFnQ$V{~e)Lj|1@43$hz@uq);Pf2Ul#BIZmYx-tFvM3e!r7~R#Z7MBsQUi<YrDFw|k$!HAFn>S~<f2EE$HJ`DRMS^LDq68R7L1a})QY)P<sGizdL^S+YSsBhOLLK{E6HHrIhS%fd|L^%l0|y}08}97Wi;P%<%R9GrpxRWkd;J>jO0AmnD>stTj;xM+=u>j|GaBX;5P8$(`{qzI$p<gOM4n*fu<kNuX|I*h|YOTxD17R9GuBKTTjLxX->g+9xRKPgsQV(Cb317I&br1n$#;d%5JO^LnT`l#EU46bLfd3y}8AnKPdZMbwa9S)$ie<H7P6^fLTgsGwtodF!W&%La<EeNCq^+Dl2W=D6oGLp_Hu&eJogoTW|kvA*&2|j@R<MeHB5sBY=2`OHNFI<P}&aVJ@u*_G-9I;@0dTETXQ)xEofk#w?O|%<9`lhlX94R%FL&_{xnv0IP-X`9oT7iR#Z7a~j937Jy07XDhR**4F}!8Z)h{ZIpY6OzKUSZX#EH;V-_ZQDPn0uhy{Vs=Yv?zy@_%uz-=;6s^_)hKT`6NICJ5jZ~Qx6OW~<#AfWGQb4M0wMp(r9>5RHbD)Mt{1PhG(mL}T))3kqOfqLtLdtX{JHX;WYtw#l)BXn_z(AQfz!l7{vHS|=30<!)^35hm1oC|h;4z$8Et?BEb<M2wt?*$&l$n>C!w@g8zQ&`ji2d_q?H@r1suX#K_ef^7uD1H-Tx<*0B|i)hrm8U;09Q@B6eZawv>m&s*Sb`{i@danEfVA&IXXwB6=UtmW#r}JWb7;2XSEn?=Aw}^?Kxd9{&m!#l_Yy4CHTN2!30M2t=KmJ0d^uK#xlAh1geBc?L^;1;q;O5KX|!k4^$tueQDM<NQ$S;cZai`A3U2h!uCTm%KQT|RW}taR=lrq`!#un1(Y~|C)*u|-qi9y9hcfvqJu4V{=0#GV~(#<KRL(ty3jKiMkNXLt=DQ{nzpy|lPrm;7LZ7m&gjibqkug9wCzu$sJRoqw|ahLmZpZBYAR9-Qrqh}Hac+t<my}EpR0Z5mLFTW@F5b&ulOQ6YfQK$kv)XXJM=!#C^T~<75MoX7;m7EUfGQ7E6pOO&Kg%QV@BM+@QWcnsKqw@ft)O{u#Y*PQ=pjzh2OPLSVC%AwzIB;Qgofnf0gaIw&{FL(vC16&-s|;r5L(V&xt`!!7GoYGFXSfgkkbE1}16qw!X2!?^aIEl7S{=1l5_Dopg!WEn`agd$Rn%!_hgE>G32x#{3CHE3X3k&%rNLPd`t|M=;%tRAM0;f@rhe4wwMGRKGTFFk?QgIK#p4kht;r6*J3a%CN}tm2=f+eG|Aeqh1iqxwexQDqC#@>x_x+^69F?T(>l6GLvC~#i=wK$O;a>G28Wac^1Wsu1vf&zcA<)CZc_}W)oS=S@4#e`ef|8Xh&S;ci(9qnO+SwJe=q9cr*{4>E%IrR2>ZnJk3GF&Gw}Lw!@p&(}!6I@X>%+mB##dJ7Puku>n8_wtP0Q+X#gN2Z9U)Ud&8wblCFI`57``dZJEC7I7Q!5E?2H+Le<@ScE(irY+z1-qwzoT|{6o2QJJiO_=K0PL`?(<G(JQD}%wT+L&mDvb&61c9TQXK%31ifZhKR2;eK<Kvi~{Q@w=CLe^)bzLWD4E+TT2B~$S_CI*c_VQ20bm<eULqlL;;XQW3Z0+lPcG@eB7{3_F_q(@(G^$j)<8wF&w&}$?ckw2vS^{t){sz@<iQSc6}j)U=W$q9LGyz%>$0}mz~o(?&m`775zzS_rh+VSM+Zy2x3@?)QY44YE~hhs&|8!WfMHSTkecA(d8n5SG}yT66HxVi-}&|cT1=!IE+8bdL_xal{w-<4(k9+qa`71HrX8GFl6qHpwMC%vMwivowt<~gN;MC#iM4Ykg!128=uZ}L>bMfVXO7Ys7Y+cm@SjU5&S_Fh6ka-jk*?R+UbEkey8!Eon}De#{@x6=Wwixx|y?#0a>!#2rhb<Uujr;1`PmgZ2zWFdIoZO>Rki+)$`;jnp}ErH^S&4)v8ucL8IXZhMW7@(qD#1}=xw1?6CRRJF^;7d+6EGf781H(ckS;RcCT`Mv?Z=a?ZbZZz1OlvnD09zc`+yJ8(8R!t=Md6macZs0~6zS(A+>hd5+j9ky)R;6KkZ~KMM3_}kf^-w%)u6a#m3^1#PK3=0PMxOG4~)-|$DirG`rH^OMrc65n4n`phN9Uo5H$G#9Z_ShCZIMX^O<4RJ10iQX-0{HRNQ&-&Ua=$x5NVfKIoW;Eip+*%Ham$UIvP;MF;&8|26sSSLb!sJqpY^@0$BqyT;_#sl4%^4<M)FGfx<Q(bM)X{>zAxF}m0Z0*P*kFrqSH3>-aGW}NmENSzmOc@Jdt$&4{gqaYrN?kzu&dXYF44YdjvrCS%3Hf8pQyv9i%YD}gQI@gdPe7pZ`^RP0iPVG7rbHo0xNgllnn&h&+`T}wfs}Rw)_QdYbG%8|c4T(DSx;ElUWI_*q3#^ybi$fYRrQ;I;b7d_CNb^)eplcTL1Xoai?nIEtbPckDg|;HsedIy7^Om)mYLH8AI7KRaf!}XX<^zl?aB5=oF~~x0x-!SJWHEfTvpV!#FXAW2Jnd4Q+H7THWQCkp`$pI!!-wT6nv%PW59-o={`T^U<_$u`<m($Z{c4|wjvz5p0qLLE5R$eTo9)#?r?EJQJmv((!PO@uo)vc()WD;<eXX8C)Z!P`GvXq?DfXN3qCA=mLtOF+xA-7xJD7j5Xk24fQFt7*+3^`%aD2gC4Vw(e*>x)OjdZ-&JgygwnM}Y$vE>wxKRMY3%7B1Tv($jo6*RVXDyHQD7ee%9O(Ye-M&y~*aDLoYz{I0irdLZJM$0yGDXjKSf%VjG(sjAzSr6?)y!$cCSVV9!G+<<`6>tQVvc);)$1Q#hB5COkdH9~^WwOs(^Ej{5Q<I(6np2%i2*U*>>|@$)E`D02J7^@)t%Oz?`w;_Uxq?gUn!y4NrTDYrM73W4gY5>ezY(;xPA)K!Sx4O$=OPrX&hLKqbW1fEVSgCPOnVr^Zh0l4rjWKmS2qFhOWM!#2h)0V>hx^QXk?;|Mq?`-N8;f9`adOrjG;?aMH&{WuTHO3ad;@>Tjw5EN*rwoGysiv@|#PVIy`<<8+E)Mtcn+n^>(OcyZ&-q#}{x31BrH7rOiIAYv{3Rs^5e1S<UHL=im`mn*k(d;aLh~I_KijbqVVW88$#8tD-^a9Bv1+Hy|1$7-$d;J)<Q{sR{J%D|Ckw0?ET4d4?}X-T&{NxyuhxxCLfKVB01c-HNu+Yb|9>2spiE@4&=I5I-%1n}d7kjeuYvd?NP#1ox6?91t6$YPQOmw_H>%6eTqyU(R@-d9z#mGzdCKDX4fud=@)61iM@L1J-^XHII0yZ^&4Y=I}I?Je7afoLRuK=ml`@Yr!wI4Gosco<p*w0Cq>wrt!p*@)7X4RSL>kbQwwgnzbmw0<ojBn10LToHe}=pHX=9_xpVL6Wl5@=wa@)?6@#=ZC{VDU}xzLh)maI-8$kjh)8x5KjQC`w|h3f=xTB#clWb}*kwrE&;$t5Ef4Ss3u1zgK&6q-6rQMP(?gK$pCGg@25}VN#OLFXx(VD_cPD~wpJoP%O8uU!@;^?UD(2O%Z!j!+t|fU;02X!h)mIUpr<x*6S6`=6C$8CYScA|LgVW1aiFc^p-4mogzKpX4f`N`v**hD;^Li;Z?2`<iRumAcX_b;54f}}d_Vv3KnJr2^WW@2n7#1?d7c{Kog7MKFdj^8siSz3pTHF`=Um$&$pbg|n18@yiSt-8)oA`kMAPGs*26pO!aS*AsF%F5S^T13&gX<6vvr7+$yxDU26g4S|Nmsu`=a&_`OG<Pm%5#M8chY6ac3h#FQV&zkh_O65NJD2JOdubCkcgBtVT>Rwt%VA}I=NLP2XE4ef~B6GBUx&+x6F17nA~M#7aMx*R*%$kpuASTH;$%{SNTT%!t`QM{Aj=uMt<JFeCtcL1)G|;E~LoqJV}{Pn|_A}G|mLmT^j;^b8xY~rN}|l9we{_p+O`;P@HeOj0sU(87p)WBdzM6G^QW9w)MpL3ZvBC1`8T-bHZU=c!E_3ez)C7CaBEcHnNYc8K1GC*OOs!JyZOMAdO=hH|NCWcQ&Jjl=>1~lsDN@duPX~33jcLu%B$Yh6(!H_3d6yQJ(0Gq18c%pAkxd`7*p;QA&xLEtIkLX!N$4oz-IfNtZe%UYww?M>`s<a<A11oK2*I>!3Wyxr?jL55Tie1Iby36xl}+DPa^u5s7$l;ciC1^d%TFRQSNDtir_}=o0?SJ<+e*?D<_T)KOLcZ&~q1gipY7L6s0!A)$iCo7!<R){h3D3b+B+Hr_JnM97(r1_a3HTS)?}?e8lY4!9n)b#)72CT4Li$L#$!W!NxXGXHOCy2_VWe}Rbx%rN{ZpX-WZ&RY{3;Cw_~f;yh%2*f2l_RJ;tG8gS&qdFyih=}&YS-e~lUXB3C8f}2J3f@sXGy>4s%%-FIT>DA!0DBddR(XReD9R;&P=@!seo3=ilC;}mz6NIIfe=YX*y0&+lA0qDTG_3VWtt3npHa;s@4|_@cCPUeMc3k>sxxu*k(>sd7o|JDF|-@PAi>(;QNdrH1;S04U=*MS<Bow!3CU3_0q!!J#~dp*m_mEV9VN(POEp5ya+hwbJpZq3b@uDA8LQ$oPA_YTv<b6>wX`LpmgK!y;Ki3W`l?^mC{Lc-Ya3EU5>Z%e%Ua?aK{PJHfK~gIBu8=m;2$=o&AAuGtQ+)|!=m0Yf&ri3WP|xAvN6VIu=AB^Nz5NJshrbU=U#i&Gcjur*GM9`Rip@9FUab0eRz7>%a^s3k0_p1&`hX7Wv%@2JK4p{un=faBW+g32I~|m6-j}sFuvJ`nqUK3(h#~)<MkD>w4fGM#%!?}{z0P!KlVTshHJE@!Yfl_GMuM8cw#1+7LqQ_yg}gtA%{l`^DMcsvs#k}*&13Pu<rArGhPzp=w+`PEOC&TH~_oMA{#<9jV`ipknwTGXN)!JIFEsZMaEXshR&}-jl$h1MvRyAU!;rv^iIa7zDL3TAKVAQGqSciZ;cdI9STE;KbwktT6yu|`l0Smxh0F@aO>Dk3AKFE3(HB#(UR0ivcLJI$T)_IJBpnSu|>`LO6|PHm~Wz>pIj*&bzEv$n`-ow0uYKhh4c|fXG&j8&0=|svS2MurTABAV0@A}s#gIg&lsRkV+8wi-ZY=Di@sQIb=XUJ)N>mMFzp|pIvvxuUMUi-92L!n^4R}nmp=G^;OZAm1Q~d20}2Ax=S|1`keTLa#zUjVuHdRKNqvFyMpnf4=LN=pR?jOE4JlNE6Ic6Ua{~6Zu{I)@AjGh9ctmTR5|?WkeQ?y4G78O0y=n4TzaCL=Kq>)Qm4;wiiMr8Yyt@5PG}Ov_Eiv-=jwaF32x(>f#yTbYO-VXgN`-pjEfG1DT`$e7_P|uij^64!hOK7>D?3$8Az>EKUtV-4B0CXMYmFxWJR{Prg?W%>(1TDb)p|ExeL0ghn)LJXGvF#`P1_`-6$!T>Frj~2N-L7$ol?Pq!976uIg<6o97|(eLJB%ESF(92JKqw2&l<cGqKMogtQ!m31S^^i_6TdRbXBVi1HE>P4lWRX1Xhakgm!`11h=9S9NS)-pzftR4(kZUt)QwEH7&V-G^CXaWs~H$O&>hB^{^(iYBat3GXZZ8=K#fskB6TH!MP%MOWvV&3~0!p?;<s&AbvY*7}+&ogn+-{<>|Nx2I&qrGgK;n@{@1<sHW3*5UpZ`A02>)$I|}el43@Dlh-V*9ysDVws)$Zs!$R846T3Zt&pcT!b}fk1Sl6CIm!2YQ57s}<ZG3TCh<e~F-!`TO7q2Qpz@qvZDRmpRbn(fyUtJPJq)GcM#4L`6Ua}&*maHijfP3#3M>fU#np;a%CR{|@S)(c^xa;}gUD$iEAEyK{wUSSM?#L<gnjX(y8#K4%|Z5;d+vwsOQ(N}JOK!fUgEcM37Jt*ujTQYf`+;KUjp>z7f(@}Y*akAZWIt@t9nn;!z{_)GNYSfRK>l$7Rbxu#d!ud(GMI=et1u9wk5bdHMjyOD}1<MBq6(V<G6Du!RaU1#qKM5`TQA6ugfNW;G{G%v2DF$e*GS(?+By^04ZS}ylqVxY3R<SCjuT&lOiByxn#R(rjL$gKAI$dDxf~*bh6V=K#?1%0`)QOq`05%DWcORrGr^ukqR)2o?!|5bFp=HUPC@n8yWw(b7l|<=zuN4@;fN*3;>TfL6}s$y2u)D*%TvpL6s&WCx15l%eJ2wAkyEN)dl3oEDWz1TLmWQi-3V0UA9dQ?e*pD0@D<CuzWZpii6M=f2qU~;R#q#+Bl>^cn0-vpHP3AeUCii6rM$aW46!N`4rijk~lfL?h+d(R(!J6stk7H*h+PE5Y$7qK@WXggnSWCcBZeosS;AmkAf{h?7z1;hT_Vvx&kO(QMzD`48+mVZN!}bXNAZ<)vE)W3NkKWy;=s0>}|Ekd*f~!>+mf0&yD?kqKYbiBGzMuNfjQdx^1PzC<+<{1?f11!gn1L8|BS>-uTE<_@n64L+niYP5?cv8Uw|grN-RVnpytPv@DvSk=7XTTu43ITY4KQZ1P?teHq$2XQKlyxlDa-por+JGU)EkE46Wb<Wsh}W*ib{wya>;us@6lr+nG{0f20JotG?7SWPgfP3_~X^P;5b^KznX^Zx=geP5$yo~zaHmRS<!rZ3}p-6`g)N&zQpj7riH9mNHV_1*-2jm*3G?D=S4uwnV~uqWI8A@v_WHsT-umf79L4ZSMURSWTPR~r^NXHr8kC&E%sKJ^hJCTbV?K3cXr%lo1t{*SfNS6#b`1napQ?QW{(N@T_=nh8|EfX6DEiDOO5s1IX|_?WTRj~UQ*`+nHUYK(aV*y=^&@B6L+ks^wkTK{*vd_%!JX{&WL^mXZlySfysz@pXx*#f|=trARB47x2kObnU9mWT~Mn{MR(3X2hpJVa0}WT>4*reJSE)Mj??m{fwguCK(KVm<^(F?+(z)zHw!uNa|Lt)$5*iLKOM>K5%ajOC&a(EqU%*V9Nt7Z_pYSp((HJpm<!Xg-Tv={Jy|Lwzq5tYaA}9d3Q(D~;@sFUxT`$V*CHh~09J5r;K`l&Y?1qIs)MO)?HxUXjPE8n>NJ=)vr&aXQ(bY>B*))zD?3)wrr+>fKLUpIZ%`S6q!VI~T%-icX@|5L2ivKj{4moC-Ms$a&MMnb9HPA0=%E%ww)&=T=^McejVJPF`U=mAp0}2DJdQ`$NK%b9jfurVsy{i2(1LjJDL7R5)(|Tq`L)Pc?V$DBC^;<Fw%c%5InxJpi+&1N?vQu3!3~O7HEel(sKn4d9w}8Cbf~&_T`3UB4Fqwk&%ehl6O9Qp%KMii~?}Op1TI{{P|iAp}bSJ^?5JyL-T`<(y@?EBorM5h?v4ZGID$wYBO@_jgGzbUG^+p7V|qLR%aQY;h0a=jh$dBvn=G3~4D82j2z4=2gqu?d={|7t5-zskiWGm2o(hds$RrwiAcLu|6KpXGY~NPer*I4ZKzfH-dtM1*#ucIS=Kk1MRk_x-IA<vnZ>j)DWe8s7^=YAfe($h!N;Jt97)S6N4C+RpER@G;79kTk`lH((~Du3N@rT4b<jf^M{*EwS+>T5M^24o{MEgg38(Ynok}Nvr=`>{Nh4Y_=7!2Dy9S*KOK)zRzJIK?7C5usd6bU)j)zQW#mFtEw0v*$i-Zk0}W%LP!(;R`E{Wv2wIFuWlt#_M{V7@m0FRK1tcVUdiKa(Fn7IF+|{Gj>LBD<F|O6+T54sMlgz1H)pL>paU9I1QZJf^S+q={s&3u7TTiC#l+O2mar$$991!=A4KO$iHYq143OFd!-@BRF-}FgoWS(?R$j$E19rDI+rcXu+XGgivDTI+y7-Lh&+aG)SL-}(z{@~je9;_3Ug*f$cO~;kpGfFrDv71o7<Ms>HWaygrj@Lx#JXXC>wC-;K5z~B_Dz6J6p)ksQ)S2yl4#e*1SbA`=?r@^|@{vT<>qSlHn&H%yj?39qRrs{SzOuMouHrhfJotcR^OyyYk=e4)%rId;91tky;zItjZDXvA+WK*Ic|5wO`VLkmYNK3liR$$G%8?Y#O*ra|Wg!a&*SVaiswhz{m9|}K*JTi9Oj|06lrjX{%3Ly+OqI#VP$nxO5Xch>bu^K)zyV>D0D;NnWt_ULyj!VkbcidLR#ll+z3c!3AXh<@mB|n>qgGn|&^U0ZEjvNFeQT#8kw_2XmEDr58oE%$uUZ%C?GrM&t6EK&P!!B%o$B@;V{KXsB%AwmG!Ic|Bdf57rdiNH8UT$cfL0|qhAC|p#yQ?ivQ7*|+BnAskSu3O@B|Q5QT95e608h1BM%;I3Q(Zj^Jjb#PWrN=cVzh9lEU|9q!E66PCaCDV#x@0VxWcjCwxz~jFL{L%k1rx-)x^OQsenCoUwnpjC5T-=>1JS`uqo}lrPE|*&9CjzKI_4&}0FMNN4nc(A!^>EM<(7N`I4bgp|(tG(t$3?o;{xox(W(8~*gB-E#xdTYU66jK9)n{C;rmY<^82%XbJ_E=X@E_5r~O0SrM2ftL_VyHjT>qx^o4o!jG!522LrIpzN+cS4_&-+Z&VJKK^ej1WR@?v>Ee7oS_ojx&1f3fj(&vA-!x%2Y!BC;8hcztkpEZ~kt|E~U4>{0IFdy3^?Y{kWUoz2l0=TQa}X?l-5Tw3#Whdr!yYGfajU(aFexlFX!LBo1cd*sYZtoEQK(L8(eqA)Ir{n1^H3vcOD$BY<^>OTlEW?$$WR;vgeg*&yf>QW}lB>xV4jgVFyhV=X{DxXs<IagCw65r57R!$3{x&pvCll=FXW?FEz3kg+f0Fo1x9lM@A;1qMJy5k?U*7uCLBZ=XFnsg@Hdxhj$~iL}qU5Ti|gup5JL|F6Dk^{P7YI9#nI(v~t4$Ge>X2q2NFXg$ssJ31V$<Zgx>r(LaQx&X%><x*y1#TZfIgf=qLA|u|>T!RIhtt@EG;NZ)V+qsnfsMMKP-G~4HkO&A8gFpZn8jpu$@^CmD4hBKIcOSGNhf+w71js@L0ht&U!f*g&Xodj=905n5WJud^VBCiSJcB7&SV(7|GXj$+YF&2tgtA!r6f*w<F0;cgeNb={hzJ^y?%JYi_m>A7w(ja^i8xxdzq{*Ot$dUpz||iG0PPm)pehVP(2Y`zT9y+O0(2$GK7}bH>j2Kh3xO4ZQqCL4ILbca)aq0z0^w#RSmZae9F&1Vfq(_GxDk}ze9=D0ich`c_So8D_um8{sx#1R|HF(PaeQB$y<lC(+Bq0NmF-Uk6j~f2b{3jFci}nf^tZZv$;3Y;2G^5@P@PdRkTQ-rBJN&`YF><{U0q5hMRo~Q=lFzMP2G)ZG10{WcapeKk1oN3K=RAMV*U)mL#!t<;I}VFs^u8sX`R8c*hcH-EU}ELg*T@b_Q)2dfZ^l@E5W=Qc!3<lhZb6Bmd7Qj2tn}YK^fM_a^)W~b$lZ!xCyS%l-!L$aI7SsOHsghHl@Z(xMf3V3&4VNHxbKuP&aW2kJkd`b-%$9wS108c0j%*jUMAEId*loX(Ga{62B~mb&tn#V$P<B4F=9rPaieIvWN_vBRtrf(nL7lr%r-l1t&eR<lmluClVjR8PpyGpa0F|;^C?CvRiBKA*Z5RG~x4ys9!7D&OXSd<3p^N16M{7K7DlgLbkW*=)MK`zy$v0*CVN%t1U-NErz=ebt861i?brwAxm;w9j)bWBw{xgjzJ7qh(Dxfe|l1OW?G-1wBy5z2o1n1KQ<dl_3NNMJ8CD8Dd^-0dJ6HrA_{F~`N!fST*b(~N}REjec5^`s1@AGCNq{z5x1f09rRbpiT{)^zEMK(_}^ZBd$1IUGY(L^lx&AQaICohaV8BU#CD^MU@ea=(4k*!5GRz}%_5NnsfffV0S#&~229G-oQi@v?R2`#Ep#eMTwNU2A+5EqU~HW(ia)Q>9z?nh*@24O5;PX?6oFz0P&-H>eet%Z%<%d3p(F^iT0N_f$X^r7mm)Y6nJ)%Wg?55TpoLm-GMCrsOhTIr!|KOPg2@K;Q{*Q0sAEb%#KUghKWe=urtAKzxo3vHPOccqCMF?-B9>`m8N#*Pl>s2V)G&<xzz_WH=~6Z;FAZKZ^8zV%*7H^pX%<vn@;PGed*gGDgUGg6=ZZ|W3z<SOl^SZ#F2ES+h!Uu0K-rDV=ZG--=%zFsEjNwh9hW`UzYS4QJS|d$2w)xILB!r6YzR2cQ9jSV9uLY}trz_qs+g%%jCM^*Uwyki4Q)YoDn>yENN7#jj1Y|uSflXSUL-LtP>co^rkp6at>}rK!6*^{3UmfS8KOQxc68bjngE8f_nQXD{R)GJ6*zhf??HJ9Bha?H;~)Q|0vTBNO;d)B-x(iqszMmPr<n^TJ|U(i3i9ZyK+-LkB&}liEWs_4;0|vL8@&Qm<CzL-h;jng<?CIg&ha57qlQjo;MU%ioj~sBJB279P^1e8#oW;Ah3>j{M!=Lf{!QEu#0Yn%GJvr!0HQzJh^mY4|2CrPtMwv3qJf}q$~_Az+gaOc@<Q!3#y&|)g^s^`4KWwV`=W!_(-^HxCjkMSct>$c>`&kS^IsQ}+Y=JRUHJFlbYrq<Tb|B1haNK&Woj|uX=^tLj7O35>v2n5BDuMh`GIi1lE(a+8duVU=h%xUGwO%;4&mE`Tn#+j%=E%WCmvTD7`nIqpBdUe)90){$ni9kaP4lu29!)@U`00a2cY9;8EK4tuyeYg+=#K{fY@w`RriPI+y%+T!ypi2)Kb}4i1~!c0Hkqdqme!4t2t_r_OR1pyK|GPWc_oX!I=Zm0WD&cfP;@)0oA+`AZ%b6G~Gd#M|?wiT&pD&{;QQ0Y^nz4DMEGRj6mjSalSx>O^b+%3g}KfiCW!bK2>;k!D^BecyJT3Ow$_=0!aOh4(|Peq&5*x8d*Jp4B@VOoFP8=`oc-LwGHCvA?7P|zGQuP@!4n04S7?t5vcee3`vf~W#q{PLVV|NB3O<<p_~sC1<+wjLB`@zz{c!7+RVCVob6ir8ySgEwtNkX77ZTUOr#F%(&sW+_93bvyUa4Cg5om~mA*Byo2uy7jXreNWlL(;lEn8v9qg7AdJ(zd2gz&9j6gQO9xA`8J0-JDDv=RvY>l3KlQ8;yIlV(~ux2Mn9l#=?>PXD)Dr{mJFwh8wo*5|VQ>tNr=S(s8pf5%d`=uu6Rn%lv<`?279KrQTrb!RT<$X4$X)`h&g9Q<Bha9aYZcOk|>Y@RGJ*-ih!i3AhEsr7C84cG8HyV9w0eDVQ|JL88Z(}q0icp~<I+4vF$A12&&D$>FDZVb4De=HbM#AyZn-W$0ekd3;h`wSNkG}_f!jPJw>%O}@Mgy{-htoGYZX$cAB~lG?(pKyz0fg-bN+=G?V&Y_a?%iFLy*FGaDXM+NP^fq!0a6oa$Ho<iR?(n80LivAc0rp6COPlka)kyTO*4cN_e8<K6MD>V+RXx;>B<Y1j{w|gxA5`=-gh_+su(rE1{T5TJ9=D;9_E1C=gDvT=$DGvuc7J-U0;r1)Rv*30s42S<LH<yCS3kthjYjIg~5*#g+<{~Xht=UgF<H#L;2qGVrgKVNxb~Io&Az1+77L@#w(N`ilJ}<R;7Rd31IaDK>Q8=npoZvAsqbOz1{=%?l^<?Tofs)4mQnlo{`+q2xXFUw9k@2uli}xh+nqJS1g+`H%+>QEhhbQr@EwBB_F|7{L}(S8i2w1aoGX^%0FGPR##0}`d%P)e-OT_KHAWJ5qLL=N$jreN1B%UqnI$@`n43F6LYpQ=}aWo9^B9%EAvc#KH<Q85UCRGw_%{4`j>G14v}1?dL|l)G|>WWE2$tTNOHcO%x<<qv9RP;Lg9gUDG%p=q%h8OQM|!UF%+*fC|DTs!W)#Ha7$N&lvd@F>z0CCgI@3kXRbj^Ug4br!-RDK!WnEx1}Showy7|y1_@uDgX@HfU21!KZ;fI8y+ln~VLpOX&}CC^gc=qwi*EFfFa)yH8}m*Q3~_ti2PcLP6?+rO1Qf0ed3i{B82l;;U%dfZn)RIz7hUOYX1XMUojfWM7A|y2sjevT&`M5ajuRECwKQgpPCi2QQ#7hrm(jvEu3{+5$8&ntx|Q^V2iWXZSat*7-}ysed(Gf6-1@Mw?l!lxSZb4e7#34a*+2Ml#5wap`}bguux#18YCdZ|(j;}fZoo2MidI#*P;T2iz{h+_|Bjw>%Y`oFcU448>6+<WNSp%C?D~Fzd-k{zv|y~MM-XKa0xT>y8s<mdI+5sJTM6;iRbi!8&iQWs8V3^{Ir0@%6R(v>?5gl9OZW&16ziE-FndA7IB+VjA_y>eN40_nnidB!3^+Zs*D?AvTOm(r(4A^X8d2JJ()5@rO4~52pD=?&S&`rq3g^j~?$Ch=66L=zGF2|iA7TnNbmP8&qil;JX7#)yW>+oy15BGX`XXmhoc364LiW8(AhAZ8OxyiqrX7C{uKgM;Js!a#h65SXcB2X`ef6H2Hl<qAx<X{r-bh7(EogtFr!D&?+l0$Hl|boK6okBl32Gntiz&pP$UUqkt!bZ5LmW-{`gGzFV}G;)<Z1rrlzK^^zkcKJX>JB84y%lXMSmjqzrt>|kRmnTY!jATlWIUW2U_e=$-Yni%hj_$3z4ujAYJHlAO*?hXRM7~o9)@eAKDqGgoFXRM6JUPc@DQ*<5}NCuw!RMpNHr*q?hYGaWe_76I<C8wbrd{55^sGQ9UspCld%L9pCkeTTyo?Wt%BXUBtf3e6an{;WulPkBWIWYIMO^3Duq6iwmGf^7yEkJE+j5(fZzdXhm&<8NZY>67rHzaFZKEi{?ZI7+c&2bXD%5r~fB#<w`Euw<_1hsFAKFqg^ZR@OSM1dnP!bfzvD24JlQWGT@U-T`ua5kq{6@6AHEda_LEw%I@=Z;ik*|HV>Ybj#{#u6r~5k`b5@fO1)t#{6|idV>cO0e+_$Hv~JpR=EfE81{*q_Rm+SOV5m`UZhVD+f&r?piAS^&kK2~9H0Z|KbyORY7{O1`?Z{2Itz*#4j0P#?{y_4Wl)Y{cEz>bqSBDZGLz`kVU_7FW^CSDxdWf?eUi9tHzSB~2*t6%<udNW8Q-a~>@=fbzfCY{FHLkAH2JX6l7OpEnO1SG{)53AU<yq3Z8f%}X_#}|T{9l(k)@RoDj76^nTh;F*t16;g%0m`O{_e+vj*o1b9?M_Jy^$p+wR_~0jk(`04n(Aj-fl-0i9nKL#Q5{T7dP$C&`FUF4DVUE9#57%gqXGWuG~*r&pQ`S$n<ix;g%FiiU@_EuQ@6Vf{W^hEyOXZL{xxfHJoRs(*FWZ<?tSoFs05-95}qiahuAv-u1L8KhTw27#(aa%-YB-7<Q8d+Y=6S#L|cdzV4zBLCnGlR+LP%hD1Uv71db!f?xk^JA975O_-wb!WGOqmrFB_aIg)Y+U7MV7~vN%qmWFSh771jbg1N|GmhNmJ2o{6GB=>_KvqzA#oZywr03#z?a9-r>{<>5)X+=hz67E<C<ZJVEY0N|hT@D8N`^hbC$lcLcO)@8Lom?l1-5t6xhne$Rwj{Ozfqd3v&4AaIMApCq#mzQv&bJ#*q1mUje@>fh!zGJilu}TUYWt{o$5d(wCVIkfU@j#5*|P2S!$@Nvug>%1Fl0jNW9CdhlWxn+fZJwIQd*Fv!-_Xky{=~tj}J)Gna$W8MW~G#*Dtxm!V5saTdPQ(6o&#ia&pu0?lmvK&RN3a(@yEOLl1LdUB+!4=6%`mzFI#je;3fL##rBM&BLMLq1QlBsjva=)oO7uK9Cw!Y+sqG;sSa1w9-8>2(E%va;h?In{g8I)Cdb-XL1lDffO%c`Mh!aGvCmd8^+Wf_8yxZm(`<o-RF&wZQtPes~&yzVIb0dKf=-jCdx);*BvS!-H1vc{(Qxb_(DBhpN8^w1I89D4oaAh5qc9=c>0M!iuY~`7pTNEk(vP0`YWj7f4@UR}}ibjj<QlWt2W&P4T<wSN$ClG9G}R20<}2VAokJGFwh4CUju>Q5qIHh9D4>83lvU`Dw)yNgh_lRKHSZmW&TtJ5vmpFMl589$90XzsB$~ZY4;YDAA*;|M1O?`mxK2lU->Dc`%K=jwSx0;Ss%wjGnHVwr8V~YtlW}cGb=wcZO}nDUdQS*L7f2Vv~RncyQz`>yOPpmr^kR{xt}xYXBfz8#e7l`&=ZEeX-?Js!<UZgV_@r`vN9dc6Ku2w7zM~fj2@8hxSF^6m7oZw97^RKxHjR%#+5f3p5n6)t87x0CZgypv3@AWz54UjFMi0vR*&!Oo5$804($%GB75vTbPqBuxr;KV_5rBuMD+=4dp)m&dYylYm8QZl9k>?Jydjl!*p1^0fdhzyffHj=fk?@(+A$S-1yYI?7l6U12yyVie)u1vItu;=1T~!2CM<+J|*EOCKD;KSCeuX6RG7>T4{O}?pdKtprVA2-Nb;a)0ZA&1^_^%&#d5DFfnu>%w^^WHP<x1?dh2vhovW_vYDzb9Xt?}37-x!3H%r<&!ivv%^`sxd_LKc-bxVB{TGvtg$ZwD$p8{fA~L#-niq;<le>?4QCt-7>WuzWj{|e)KVXaGOG^u(i0a4dq=BW*Nx7_tct*MPxiwMgOB+=M4x(O8iK*se=oAuT&c>fVy^N-os?<5)eTZ$Hoczu=Lr`a%><I&-G~RF`#1Ya*LsJ-EX9jz)7sq=I`==_Z2V=GKnkEKQ)}u#>n1Wh*42M8UCYcgoZT_vd`oZ|PA4&Op0VH+R1wkT-kT7x6(w-jg`wqJi`f%Oo$o3HGEE_W*#{nFpYH^tcSE%<^7-&i>U`yT}?V;;G0O<o2djpBFxqAUT!I7}|s4UY|Q{jXZ&NW3(g#k3e?<+YVU6WKY^2l(HK#mEC6#NB!wxZ1fIwab141B|#-X1};&o`IhSKCyuur%qI8KckI7|RA>Fo7*C2ch>7xWo7Lbj=d>+2%yg692ww)~)qXCxfiKv$sQOXbUCiW^!z#A7DkdN?4&%&fjd|9-t(s)}&S(dgSIG{M}hh)Z%kSXHCCgc~&L<P<CDkx7Y<uxyXgbOxeNkW)|OJ_QujE+ksQ`<dQAW?FO=UArz||1<f;=at;t?+e7@9SNjTF%9s{X4ki@K*-ZfK=*pCBMK@D#pb}L7no+z`uapc@R5n9Lbbf#FcoEv~p}OqGP{zFWwpVUIl6F=ey>Uq=YC5%bt?u-R@sKVP#JbgeDg1c){`v67jE;Qy`>`e?UF_8#58HkE0q(Dv=~ZRNs7_HguJM{C!7P<9t9}IqOoqiR5-SEctLAQ4xSUg8`u<4hE^J$d`Z&F&;lL#;E^gZyQt$V{g1?OIMI>je0gMzepih&$ZS_#`S5R*Quf2zDgVkq63b(`P#<<r*VO;J$4mW9p;H-el4&Vu{rYA%4PIctQnTYRydW5^|!AUm<%>b-hfR>87rV<Y7Bpkj0L)7<uKnl5yxA-P0P;L2}w#1<^Xy7Hs%XmXxx4ETGe)g%3C?9eY84Z{1!<$i`>|cEyq&p|3g^~6cEVL@bavc0EfHvWNW>_=bD8y;v=Lh{1jX>*%nR~vZ1crt8RsrSrn&lc23lrk@B7{nrrj|-Md6dY)nJLO@6Kk$4+yz-sU;a%slMSRUU=o46wo(l(*pF?<hi&HUoI{V4so0{>ZpUSf)Gi8bka7Mw%Hba;%b+y98S3V-S@*J00Re3d<AvJ;v_+WI*XQfYJYzY71o>HD=^8Vi;Tff9x)I$iE7B|G{KFM<#6zTI9%usownwwRE=#A5pi6nF6EY5NUTw5A##Iu^T^FE^C)K3;K7u&C-1Fo+Vd#&=m`WDuqh)tOhj)z!124lG1@@wnt~y7Cjw7eI!3^3#*aLz)8jLqA^GA9E#t&FEF!xEKoMhsy>t{NSbn^7UE~ROQ@C{l@7=X=u&}f=ew{(d8H&_z(8z>V{1g(e<fO#S|?a0F>ECi2#SylTD0f*{;_az`mABG1-X=xj|cu_p?`33Lv8zv=JchK6~NDTQ53HiVrpX63BaXfJ7k|=8LpkpNqVu#5~SPB(@?v!$iv=iB$q!e|EpXm8VEITb%V?GAAf03tS?3t_6XKynAJR<UautUa!nYgO0!C$vU)SD={Gwp9tiL@Yi1QIX_NrFFcLd!>L;ZeVImxlQ~@<9Sh-5YVJpp-W!su8<}a{a(3hcl$pU<(V5<GA}B)csT910%9#K4a=*6Ey9RM47uIFVJptt>dGMYQg$+j6fJ&6_R7{$hSB<o`mK8Ov=PHj{D8|VifDN16OYBOhk21%{wev-LP_Y$W?K5z_Oo@b8Mw=|4F&V5Oa#kRfAxgaU%4k`NC0c{CDk`+p@vjhF5+c8{x0ggHQi%IIh9<vXc#OBMc(duv_?%ORk1FiWH)-2fBRHqjG5cSH-n+j*x0Q0ARWtbE>~FY+3-ITqlhkd!D{>cj2p#0Z({r@B<DwE_0}dH%%en2ltLt1`)a||J$Mso4HYRWD%$s8)X$x#ux+g&*di}N6iR<Bp(&L4?e6hCK(20EEo`ykGTy(+i;xu%syvY`0~MhD3P^s<OZ&1PH;QKsna-M>y6b;G)Bo1NsZtAP`i-KaEd?)_d`$IAFW}MWg}8JI8ivjwqf!x-|a?~21@UgHOruJ^+Xz{v}}X&sc{XG0a;gaqk$M*Jm1c7xPH(kWOIxnzVK9L5zjq1lp!R8EMyBfye9&i(rQ~jl6jyy1_LZ0f%1g@CwNWJz^6b$JZP{X<7SnXRs|mF7WXJR7Ie|<MR^da5z3INLNJo1$|!;A!<5Z7goqasKLJdw7c*YaEwtv_c$Wn*X?vST1gwAU6|I3nq9q;cFy2~g$To6o`!QYcqDJzA^->+B&2~EYa*kTyESp>A6>+beMJ}>IXv@BLr68d4ZQBRcFrZ~ZOGOl~L0WO1sd!nn6s<Q4(8lA;nDw4ec>#iXCMCWkB^b@T2;4WauIIIsS%bY((5eE^fu8WiVIKg+%T5aqRJNp?k18I4Cqz?DMys0c$ms1-=;8!-(TL>vW`e?U%&S@Ai3{|UfCQo!VqnART`$Q_tYa(B>{#Sy=@Z#YD$q;$Nj>fq`J~z!%pfnZgGZqBjJ_Q=r6y$plKO`_>F>ntfq3HAOW8GCLL(?>(+L^k_8L~$sCAFZ%SGik#y`}GrJ*o>3ZMDO$ToYl3eSw&V(bh;PwP#(ecDsV=B~7a2a+6{_htjE=h9`Y3G{QVlPEE>7Xwd36$hD5VFb0z)vk)57CYWY6-J^MBM6OzY1*0t)Zz^(59JS%_Ki)Z%qi03!DCiethzx>>MXL5`Rw8?3BL0mBHqU%2zU`q3(JUMV3%3T=^-Gomj_{=i%#bTn<mE3ecZ{`OzB&cjkM(Nps?S(!<l;VUeRD>r8(VcPPRobLgs*2KR?`<@*lQ5a>RtPS0K}3vj0g*mZiy}>B9zeTpSd;_W|eD=|Ei9QvSXWi>E{q{V!A-@3|pZYnc-8Obc)t1!|2$?c9fXXUG*gv8T+*ngrEgn&A;9Hm%}=bOR>FL5`6|^>CaKt5Wt~k*XqnxT~iLQg7cn0M!PV^|il1ZrpB7cMSYgAL!yky^<Aq%~&_mSdbiU>!H(j;__`Gld@QVPi(!%usK!hR(VWq2ht$=G`ls`N2&TKK(2^};6J%^P{Ve{wi7VhCRAhe=GW--V+u>0Iw74^=$WgFWOw&O$J2UAml|@12j>@gX#x1)?g=@CyDo5Jw^=0W+eio&P0}M6mv3tdeOW(+vjk^9#m2S-`i0%m1vx}&N2Yi3o$wEh{eIiVU>#{d7&_@>OifNH0r3sUFRx@XBtsQs9LBC6(*KuFqC;or9<mN?2~Uj#r*MQ-cd(0j%I`ozIgWHSE#fU+WifAAj5(|k64{tnhHuRAdvPE@_F+8BFv0tT&FQ1(8@3Z-JPYU)zC8XB(|EMj#gW5L912k!p>~>P64yT^QmssY@}*~z?ywCYMVld$2p~j*JdSJ%5jogkqY}j#%$p`YGk#~Gxc$Jz9X<L<1BW5R3gdKTkVhNeJ<iMyP5r5}Sza6T@;O9uViY2RkS>SVQP|2M;`N3k9~B}Yq<+4?Ylh~v*C52sG-~LqSg11?js7-*7BMmfA}ilE@q-bdlV=jeWy1vYBa#Y!0eb79>Rpg&ouJUfU_Tz1eL@MVj7z5xSGPhDg|axS5Nvr{Ct}*oueazfI3gFC$&xa<x$~{PV=Ln#1TC$vSE(K{(a5mP85J`UOdjayMt@R?%ACT%r8$VJJ+!rR7^2=0B;E&-lySMz{-_W`3AP7Ns<!B;7~oTFitWPgO`GB#r9D8dBH3~Z>Fi?b=1q6q*ek&?uAS;!i4yyNmhvCrE}{qFMV-jakudp*9{{<u&TxLQbN?o%=CpIJpXU$VZ$HutPT75mNMZ&u35K6D|M^fFI3~(MA-kS^{^m)7)jB6dwWtbWVU9OIvJ+3S&2Zz!(@dxq0|liszxLRxQ(OTHz+o^MjVxJo&vcoj<%&;5N?_ijJG2-qTCq6%xX~;+cBrrL6%WE`M2)2YM*bFkwZWseJv%-6{3R~jFxH?I7(=_vp3V6Z46CO6#i-JjhGcY@e!{DnM%Pg=x}diQSkML(@$`oAzGBc^G;ko*#W=tnCn%@2L`$-#fS!zEIYc0Y5+s3sjOIH#plYgnQpdop;wz}=)KpP>u0-Hg=GN(m+Z+0)+kkup-A394$NfssW1(8oPlUHfI&fh&++xF@+cUw>7Rz0xS#pT`^JHT{sb2IPFSDg(&UdA%Z*eUGHL7Hwkttv@Z~qF4z?TmWA5Emf(S_7gslmgV!5cg$P0=+vDt3(83LxWZnn+_$1Vxrk436{p3&hJ>p-y~)5=bc~%7IYmLgIu>uJEy+iUA%7k7!VuxFxhFOEUPTq0qCGg={vNjREf)MQ)0lOE44HtjS<)OPQ1K+gvQJHo{t%HR`!D?s`n|G#C#DHXZ6B)<Q<K1BoNpKiFoUmQK)Om$fxLWE<8psMZ0RRp!*HJoi9N78B*6`VTpjy;eRBWIU#B+)AFLHyKbWCm@L+rDZ~&Dt?c{n%ajv=ufV92bB%6;c^Y$EDy@vS3_DZyl8+z6jw9o&sy&BMwkKYkEyRx;2(w&5h2p&kwuahqGUG=S<G+)V9dWweg_E2RS5uP)UHEiE&qYfMHrH~Ka1Q=S&1XVBQa=Au06l)AI7YG(c~l)Uy|I2@<AVSps8w@!qFI=&#T4XxLH|`PKb1e_qP_DgFB$d3cS1UQ6}f5@g5>8TZIy-l<uckCYUZGIALHB=<i)d3Q1CE*rjB$ot`OrXW@7U3iV}NQ-$PU5O5ZvtC?cywKxH^bU`XsqN<+56Y7fyEn-M~)Z~^K9~EmzzoW)X`izmn6He7<KK<$k1ufcFb6rNN$Td1vxvVsI6>QvW6TxE<2h85vFQX(l8-mB9+Fpv?aONhDH}yn3?j|I38{9YCQwJCh`crc1uY!@!0jcYboRBnBH;i0L`LWJ>36&6%gu;gFqV$`-1{MRzj5y~nyr~jXSd?Q+in9qh7p{d{nr#SMLi<CH#{!F@CDS?QSc7_)6{I$+MwHO<8fwyM-URdpM`0(Hf?z#0w$&p*d7Mojo%1K4F1xym@I)^77tj`rTy2Z?qZ`g0FQnbc`j?6DFl!Q|hq@o7W86zCtbVeth|r`r#^sFr`EP>#3FEEmL%%|V8z4?G)iHc372yV@FXP-XHBh7w<O7azbp`d4(_J8#*Cf%o4XHHHKi_HsemWv|XhN3`<3aAQU?)Zaw?0A?rJikOq=HxiGJ17F*40l%CPs%lK+;>kuD<oU!3rsusrbc`&~_l3h(`k0IVr}6Cq<8QF{qF5jwNTQS>c<3GD@gE|F~ZaZuhvgVuRaW2K6i+P`y+{PHLpvQ^3iWcX-|PO(b;=LKXO^b7%#cuhC%^G#zD^+O)!fBiYdmTgadqVmYu~{^+xmGLWC-G50g5A1`no6OZEfjT8o4uq(;|fuGsSI|RrM8M~u&;J*DU6P)tMT2OwcNEF1J&kC{k?BwXamg33(?v02IO%i!Cl54CwpfI4i!l9ctu_Ne(X-N>6Scu{z$#!HcM0u@50t)pvEl3BeiHsOt&4=c|U~YS;gWK=<fL;F&EjtIkedF~4hWwGkXKmU|azkDUVCP8xpVM2kBV{rIQITuUbeX^k=_^LmSPoTa`FTaZPt4`+@DAY(o|sgEvsM^xB_@yci_Nl&VB8;MqYqIZ{tloB-<$SJ5?FB(Y*RmZONV!I#{W#H8_yxAr}I$I07UoD83CS}E(i0_736dKz$`;T^Bc^K_x1l38#!I6pCS`vZoWp$siatjZstYdxGZ`{<UNaaL)@xJM`cY^Ybo$Exg|Un@dV~+>lQTRK*aA--{yb?h*B~=9QtHiv%Z!r_|FO|FYh=;%9EGdR&BLdm^2t~%H3Y9Y=hXb^_lNR{t2V=LJCI=I*S66G-*3m$dHk?=kldjG4W+WO^zH9i?0-z*NRU>tfWlrm;*D~BF1})Yb9^<p5n-CUl6!epc}#Z031tNruVx+gwy5FXa0VeEhV-*31tG;&^w33E)G)apR}19KPSIc+azw!2vS);=}91oz4>ZR!nuni2C&hjtiuY(FKkJTyR%|!h#0a($ojEu*C|In(me;MBN_))-}2+-t26a|cFEr!3Z1xOL5J2&4ujf~Ek7rhNMlP5<`a{1d}kmE_a@@RzY6m^L>IIQ)C5NOT#V6$N<o-10h~p_IYKFil!1<OdJ`nJu3K-O7)Sl{^x=-qzNzf2(!wsFXS5-l!9AwnG;Fa94q(BvNIvI)I%<;XEztIw7#b{O7LQxGoYp?U2118}V(S}<8gsups?o&^cma{OZ38&?V;1|dRa#y8*AL=@6A2=KbH+U*ko&>}dr`=mj|yL?{X83`-P{j8>>|Nd`A*UvjsiPFsf5P@pu|YF%r@GZYLfLPYmZdRWM-cew&O@?z~iGy_(g+o{RQIz<tRIniQX<5;K(Y<xPA7hVvxA=8KpJuG6!#78aS~6D0|$DvW1oixuaS1Z+h?razyho5D1u#xOlN6lYIlj!S87M;gXkd=48{!M5j#1YMkY4NR^EoNXcdjhB1XZ2k;#vB<5Q>DHVg(F2;d*GVw7~T@U02+D4_>1K7LUI?04$wfUt(nuOY@CdAF*4Oy;DY(ZnI+=5g#D!Plu$>PIp%6gfH35h#5aTq7>;}L%P5{y3*KVt>#BQ{Ocd3f`Sr`Qqf^5FK3d3{@3FU_e?#Qt4Lh@<BHL~9Vh!~fD)U~vG7pmMEl5!wE$oy<|~BSe9Q(f-gr<vL)}1h5N0ZzZ3G-XI0j0{^2V`YN+=E@{{X>^9lM3{oM1ldw+V#=o#|FJLG0$Zb4xurd+WTp>qZkA`QLevvOhZ2D!p+#&Zz4RnXoJ08>w)#Rl=y$=BYyW}NRd1S>h$*JO!yvFuP9*w8?Yx)|6^9gF8em^SVM8cgPQeu-Qfh#^7x^V7*PxJ#x!qbqzzq0ty;&E?kOc2pbWvTuH?fVBaYe*JF;Tq<i*q~n_HQPLKKN44T{R@*o6(aNs<kIgfL)DXJvvAtRA}P{;qjHC%z@>YTQ(vbHn1X^n#1_ix501L(!WuYs{DUbu2L*d)?pQJlm2RUNxi-Rr=WxO>w3ffa`UV+ML<61vO%Jx{g{tpYio{U3DXi$}*$9n79Uka#Fkxhr`F<6(s7I{GyAE{ZGwtbpSdbV_T+}1ZK`C=gTTet!V5KdbMkQ2gju{jlY7n)aa{2L!@<!!hlspumpAwycgM~qiqkuS(n(M($o3k)fwGk}U;M#D5-Tud#aWS}OFr)W$!nXK(mXbO7Mk)rb;shWcJsBM2Vv5YJyvdGe-ZDJxHS`pBmjr{L1v4jBmTM8gvj)WDei#rwis)8vlNXg!2qDDwU>>bzS1h~fJ+b@A^qvg0`sa5oaob1tu5OQRB<Q*gSFXR|_keod;4A63lu(N21kP@BNH>j^V}5<Ib@#QpBp3ld3b2C9S?*={)X|9Qq`UNPZ$4)EaVAtOGU(oZ;0mdczhW>ybV7ICYH+3xCOr<NgM_fKjetT_(B%AKI18+jk<Txh2;(u!#>0T+g`t6LCx{M8Jm;Q#Po=D_)gz7XO$&yaiavpJ3BZHrA<ddP2;nsrUF$O<s|2Duf*y2Tn9FALTrdZ@9eX!xJ>+&K>%11$fE4kM{xkfMT1y9|*5G8v2p{{g-PZ7y*0*;5b3wO*g>%xrsP|&3cMFkPNh%_D&sgt6y7zN+$|Fjd=veZt5R^eB;I7+*)sICGXcMKf8C&H@MuV!8`qj=DdFTcixBQ|SLxOPhNF$OGHZ`vohxqoazV%%k%iL^=3%R>e*ahM|UbJ&zf}YsUyL3sUQ-^@!1{QxSJJE)Sfn0SQq2FUS?5?`j8O;^B!Bwc%2<xwu*;R^M>;6dzAmhTvc!-ESZ6#(9IF*qy{zfe(Kpuwy&3NY#DrKi|%X%zPy6c(fj_6SWY)N`IOz*iNdlw+<xVs?jA=L4_t|ncdkk>vQqvJUD-!3UOvFH{1)jl@I+h{9FfX|yW`r#Xe`}o4K)~ph=+mgyV{{TzH)BpTNzKF`VmOks<isUP@mPGo!=-oIXK^vBjI0+(NF-J;YP-s5u?Q+)A9TcBg9|u(71(u5+qkWIL5E22<%qvk;p^cMkKCBruC9U5AW3QFs1}_!bQ_?63hi~c#LG*e|bIz=A2z#$<oqLfCRR+1lTt&nzT><G`37)Sf4vYxg6SS_JBGf#&3BlyNYtIXWd60scWFS3U*UTfVXn?(qSZgcbLXH$wHJ7Hhg^$C6Q1W#(UPcc7>In{?sf5q|quDI9S-1b!?Uc<xZE<3TKWwVuAb}PoNcks_K90=9p%Cs7Lc>-|oIN8KP_kfG<B|!6FCDK(qV>-CBEXJ<34{KS;2$J5h){H80@5sPlU$>;A|gytA}lOs*b|i3Q>h9s{0lQoRA4UsY>E9dnv+LJL%u!>LNYy*+-&>`ji@;6pBv8KijQe3ZP>E|nU4muQzwKUdf#JwF3fa(=!I<x`u34Gkpc(1Lbp#(kR%q_YjKG|9TP{88hpWpqcft6%i#GjF^`$SU+vh_CtyHV=ph%`XzPP_PWBS+4I)c}sheYMb3F`#3S&eMcteTOQDJ-PSW#iEt<C`MW$_DAgJK2NaS>J==}D5hQT07iuFHrhfrB1{!Pa{MzM>}n!f;tq>}NjT;+VaJVZE^DYOT&NgGVGE5)Ds#Hs9gOd+`j;HJW*kAT_xf(0_lpa)k;l?p6cxAfXpo_n{@HE0Tzu-8aL>BMSgeevySIx`JFE?`IbvJYk-!E`PX}Lc-~(A8PW_ao`bk(gILB#$(Lb@Ul7G-qnQAM_VoJDdGWKjd71_@%HWLe@(O_UD(%*g>!z!;)A+mWd}E0Xu!e@7BX@+-ev;{KK4&iZc*d42Oe{#p$aA&AIO8l2b{fKP^xPi5{cA9dy;G`bOumjTIb({>Ol^Ycf@IZ|M~xOwxkkzL|j;5ANv>O$ffzQ7bch7M@!8$qA2JW9T`yi76G}(w15U*rTUo|u%&0JMS(paEpI0=sYfiS{7>S85+DXMfl<R1Y~+M}B+3Ljth9&)fmjhWak%iE1tf8oO9M3{M0Hy5)Ih!)F*$fItgUww&`dp{P0-)kY9F%>c@G<2czTHzoQO&st=ATGZv{o_D&@EqE}Q{)_?2{uRsm$;86ZvffAppp{9Z~xLy>Kl#YChY7Y}z%6r4|@LnQ{>M9*&PKqdgfC1ZnE`ju|V4yEeQU*dx+C#?yfMdpqBd3u4r=!gtwmY4Ml_BZhY6qApWH3Z=GRe)$0$a4kMrqV2Q)l3O+%*)3Ac+Kz&JY$+itU9Q^ZGa<{5ke5-6`O_v*9$g)jlNuSFKcJNtSqpRDP5#gPJk1GK=624^oiE;--9nupye)9(pf{!rpvU^5dF_c<rQ?HUp1ke!5J;A*nq9GkX@6fzJTx;bX<%nE%i+0W|!(D`$hua?PBO$y{Ysvu;i>7*1_7HoY|Z%=Hs1H$S3~#%VL6>slEZkf&rNTt$`Kv>FS>c06(z7thT@_+Okxh8GG7}IA;0;&5wY+g8nRzUlQnm(<pnDhMvHTfGn{V2O8E8kn1T`W2fo}MyU{6;SQlIJGAM4&DzYKky*t3IrNkS;QKiPjGx^21CdF&f4?`oE+ZZk_AVrHv%QzaiYpBL<x&skPP(yIEU*;07*U?czxb@Y2&~v_HIN`Z3&%v)J=Y{RoisQ-xIdPID91*k|LLH<KdS;^*<zI6umX^+XAoX30Bb9h9Ig{1C!^TTI0J=I>0l`=Is;);%J`NZ0zgSPqjG20`>{Fs9Rb(682)1n|9oL$oy}05MNePu?RBc)!IUyrmMMmY$0cI;LaMY`{^bRTdtKqn0U3QR#6RvC%Ui0Tm?8e9{9ID*zG0;TsYe(76`q62l+kBa$b+sTrp(^y867E@KGTA8(YT@grWjBcpKEB-0g-iWO{}pXO{fM!UPI6h$y~?vpk*EWrQAruPH%M7x%je49<l;oW;>7%urQWxvJg;d!t8V2Lr<c4&Qbk)PdP+NVwMjh4tw6Mjm6olk)p8v^&#bnWHo+w=8|DiT|6`8cOWCpyD6s-?|S2wJ$;p<isxm#T0Mdapul~C3>4wpYob6x^m*9GXg9tp7EuhzICTE$;r(Q?!jr4krkZVK)hEK_L21q9y=EVMqCpP&tB6VQvBPrP*ZyjYZ^Tw-q~93FLFy@KjMw3pGCb$y6-jPE%TG(5q1@nNPL`>B2HP+dw)0rkK!Pk_WwE;KDk-y~R;qGYrU1glxfBio0%+Z-Du_*s^7L)R@ikYY`m7OmUM2QHX-S#SB!j$Pj7jNIhXl*BbU_@=p<?G4kyJMjB|mc`+l3QTj_#p?mB4!267J7q>%?wcVyq265B~ME&S_P4Mi6v|vw(pC+?@9@0OVvvg<3Gy|4j>s_Z$4*AH4F$u@vph=nDs+ZvHeDK>@)5Vs$lCJ}c1SfKp7SepuyRXVe)a4TPpPjyKd_rF8j+eEKs|Zs0;CAd(E>^!K;=*$@)1YOn{(=s1BIkFFn7TMfUUO1>g~QJa6GZKOc|Eb+X~y}-;6J%v%Ml<%;V4yhvXc3|`U!`Bm!=D$Kx)#D&+uxCZ@ea}5E;Y(idp@ZjWZ?XjM_-C=wW4;?AI^Rll?E`fo9xuU!`i=OeIJABEfNEMn#We?;f~+1*d!SCWTp><vm2tdbY|9lre8-~2;9H|nkpZcO>_e2}W9IW$=VCC*GZY<PTo0Vv(Y#!2Hot>E@1GpEiRXcSh59ls0()6incj?bNMYT6%Glj*+_+TPKOMjxl7NW<Z{Kp0$_SXgk<mMhFpxu|e6Xvx30CWe`>ryCJeco}ucwNMDK>)jKB$<iE0aeC5W^aG#PQI+hEJnAwc-HQG7aa!IUVm>rvSTJav|Du*ik#pyArToEgdOv0m85G0qa3f>e=Y1P6n1xt#kCai?$sEcI%^Qa(-2AQsxFjo>E24AuwGih)=C%0K^$BGf8DlTbpuWRJM>A)8d8gdA8^gn(bK)EX5OX!iE1t#H!wKczBM}!zRX`kMPG-cTe%wOM8~ewOe1{K>yz4TNun;VJu$+VhPBqBhHsvN_U++zG%75y7KVuBGy}@^iYfHM;E3K*g)W(qO&eDvAL#7=#35#ZUPQ0qf%9QT+|%E9*!c;ug(-aXUFN`tEWv|qH!I^%f&wW=9cC36qFI<C?{|>McGq<$xtSvMY{i4(f6Y+m-#nO#%}C|zQ-}*17B#)2}-W5Anll7u%r)<?U+;S`<F3Wp0isuiJ#)a39*qd2u>jT>Pa5s>mZ*#aH`kGqv_8*>sw~<1Wx_{G*GCS<1#Fj>0mAmTa=byQ}SP!*zn%o`(e$s(ACii#_ij#tYm%)oA&&Koc!Qg=pOwe3*6Nv2(84CF1+DMJ;IqG7|n-GH?O$P-hx*wDo6P?WNdNIcxeJY05U-e{u@`i3l6$-a>ct11QfS0VS5NsdH3|?hD2s2HDga9fpmx4`og(*dxYr^{+3KX=pGy1XaC8PYlL21@tAu70t~xINkEal>8$^=kxRZHc0M9wO}+Cf9;@IOn<4RNi{UGh*eo09iO}`rQHO+XpCm3O(Bv1ni8%cErvOdN#tu(&@KM4VSE*?4bCahjB-#r&Q#{r9TQ|UYpl)$^u9eIJki8Y_V5GbB+jw(L%qAm?j^M8tA|oU)kdlVV`MmDxVTN$savl!I>h(Ns5nJKi(k|Vxw~cRIGa}F}3HoQ3h~{=7i>(4r(njsRjAH`RmB2s48H{XaD-P{$b|`rmgPwQ@KUVph(1`dV9#1IO<wkf?#G?9LTdhjL1HLM>@?_cLMBD3TAZg`T#0T~D51O0{ATISU+)MS!2ZC`k7Gh@L2wB_G;8|O3OXZT3A4LIEM(b*-E05B>yu72SQUs-10y&>pKnu__&?fqsmaiUai5O7Zk0>-)=7=Iq>AWI3rf&d&R+WmDz5NW1axjj@Esg_?+cr2TAeJsFwo+Za>MwzB$Kmo<qyU-=St2GMWGs9H=juD~(cgj>?smXk%+#B>I^Xs}PUVX)o@lt+Erb^s=eL$6kFodRFZvq3xIq|i2FCzeniEQ|SmW*gkb({*1@v0!)C6%RDt%>D9|X<scfbRF#XRf`xb7!toa*hff3mJtNtYLNJVRC6s5o*Ap{aZcp{cU9F>9gSsEC2L%c@fJJ>kn^B<$>YhE}elX4*&s<H<kXPWMA{LSPjrb?PpW_?XFBG-Ro0z>7!SNs=YUbZ<KSs80|Z^_cWScf^nmD6k75xP=G;&onSZv^3^3O-8aV^Hnc?*iLWuoU;;I&WLwIr&|Z0QTBZ3`a0u+^%<PWd(6}?ao0`)qeu|d8X^xx+%!(=i5*dW&7yG2;RC}LFB|ej<%m_Mlk{001#`p7V2Enut+XnJRHj_k-VLOD?Tz-7=yY{JOZA+b*GBXY32>b3da9NHrOMiI0H8Mv9PvbiYm{%W1GduyoZ|4x@Uc@nQ`?&@iC>TIp;elhQCTkBtR>45)z>JL-zS}e?VSSf=LErUK=*xSK^zj4creRcr$#v#Ar4el07hweD*$<NM~C*+xEra3DVInaN02B=N11+b$Q-h>&^{?QB_$;d?{X{s|Nn;&UjSSHdH|f7te@Na78P5=OXkK^&&S;ChHkO@#J$yT&V6TI{@y)&c&-SM3?P^YP6-2y7ldfl*!#hG-`a>O7x$76@%Qgy1SIb}Ioq<PbNeFa^Wv^1Z>l%{X7xWVD#YKp2Qd~KWvm$MVGJrQAr{r@GPS+6VSDYo#q@2x^*`r3ME(9o<?LogU2oi&pS>+!<ELY5#(hj)&D4HP&Q`z1x!v500nt8_5&!-9cAMrqUatQ)?K{QC&1~6s0V<A*)Lqa^1;w{JD@12eo7<V90doD);BJnJM|iv?g8?cJks@ctg+^+q`!YM(`rH^)sQSbrVuImhGO;)uAKz8$gi2rub||O>ROr&U*gJDtR4_gyx*fj-g}YilEeq|MQRJkcsJrf);*sL$mX9+ewD?8tqVowP0M^QCK(S^ctHXj~L|QS%7-I|v1&omlG@z_YA#`01rA^%on91BMIY)_r#6J<&MaprMrrya`l5dQ>Nv<Pq%z}nZku}nlR8iV^iw24;Q)f>~vrGOwBO4bl0XM^_wAV}D$INRn6PZ#0Q&=DltHx574qt&1iG#YRBE?dPCP~r(q9}xcNEXRa7-PtoL3RhyfLKgqP(gxBFd`x%BO;O{MX7YzKysz6b1mJ_YWRo0i<M@`JX&*;`uT5A_y4)o4WDk+(WJtT%h=OQI=)foFn!IPP_f0U>G*3L2KK_T$>*R44Qw?Bkb<aNyUuc`mG&hJdlO@)eK6qyVoxF6myBHlK}CAjE6wi<Z;(s!?g35MLR2-MCV%-KiVx|gQJ;Cb(J3!!PM<G%Nf<M~Yv6-1&x<SA4#t5eTuw59B*p;voDL_@?nmWM{$aY2T_<bjNT5iB!V7TTc|df??}%_E%{w*K@@<phm&qPEH{lt@q-yE~@<e>=y5A3}1MKnNf|~&pyLw4{h~4eG*^XJ2kbC&Y#S*lx0MRXix*{=pj_P?uR&@09${Ij>n6#PxThyKZd2qB2rdjm|EkJ6?!CKgbxC*6X_oF{mVKqKn5xEtBTeALRP1Lla>^eX<G>hK-vui23i#tfU+6$t{wA+BJoRl!fnlF##+%p?;XO^~UHDHNxwC6v1FXC3=L|Mf@(x!1LgHaShO+xjrFeAYBVmwBSX1!Or+X(GY*IXx<eg=grgI}>tdA>O==x!0-cIJ#BUiOfh8_dYD=bOrcR6kfoNM|%8TLR0l2sdvPMgU!T8*`T$eapeM@}8)XH69fCZmAB)M-|;U+HnA%k=R7CgxU2AI~wrQxw6uCM=cWQ`QNok`uqb^3GokJ*V~xZk$@Vn$KGFR!Bo$C2@$}G)vn?q-k6`&7P8M@Eas)!u#=Mh$^nHspGJZ9eT%|RR-V<hB5X44c2oqgcvv)dO!!AaT$0V>vtg~v$i18NOzVrO_}x4jzeJ6EYRT-&8wB)d5c(^41p%gLPl@$Id-G<<ESU^gW`jIGIHXP~8v0590HLK%Q`F(m8gli3r@agrl-dKJS#a=bl25aUONJf@)0cLkRsT8*U;>H3=eQmJlHoxyL2I97LF(&2xJ>D#(V*px_4hFltfL!JGE!a>|EZK+g$9CTym^^_5_A$HY3W2XwHVPfL1_L5foa8^%PW>yet(<s^mT}QQW0e2PAiaH<Zf?xj1g~tOc?oVjY{AI(%Vsk>u~yu)5+NFOrjW})d72qhCl3y{ON_D72PIVOB6gAIa<1<?#YSlE5ekiTIK26lzX0I-ggh+02_6d@+{(r%&5>OO9iv;4EpynoZ*UF&t52>GSPD&4SyuJi@?>9>V#`k!}u(DD{nE#5so3tP9;IZfdpH1rDw?r2p9i9nNK{&s$u=3{g<yoSGs@OpE)40#R!NP7Y8B8C7gyWRHYYujyJAE6@^Ta*TW!)lggHVY|zh1aJKZ~sSNpN8u`1}v?HRm$UOP;)riCnnFZUJPk3uTus%x$LDo`G@Lou338$wFZZ&4|1_F#PFz)j`^G7QpxaJ|}0E%=D`b7^5R-oMoSk6|&N9xGJG6HuJF#{TYTaGx%ZYXvL-{0q9Vdjfln<rvf)<M57y#o~f&$XgUmmAA7|1x(X<ji4h-+4GVsDdU30|#JRcl)B$G+p9&F;Jku^$%^=MgW77A`}MfTzEMF`OPZzif_2FB3k98Nr@RHCLZ(D=w)DjDt<fUQN&B(Y>+`c{l$~&29@JBZSv?v(Z;?sY1JNY#7B)e{u(+IhGOZ!CO2aTs2-hgBqHrxjn4=Xj3+=r`TBX!EX;@Cu8_IzBdF+ItbUa4yS5O-qDy{Wszx&esK|Zb9*wbjd3uB%Qxm2Gc%Tjnmf_srn_fvwEjN0(vKJt^_~$dcbZ7smTR3&LT8er}P7gaq02i+oRBom&&u;s}u1Dej1G8PES$_0~&WHzkE6hGCn{#Gv?ua?^`<(b}HvIjy%;%CPlJ!BNdwTw<3wtTtr|x!J6M|V{2l{=qRKs7?#3jLUfNW|^U^_XQoPj<WZjqRS)%WjhN4YGyJJh;>S2DIS2+gzji*6@rM<sS&dbeHLNlFx+@=MmU6^%dJ;W*S3PE<|BtI%D}MNpG%6%^Z<{d@u?H326uC+`zZm)r=e?M5G2SGOoiJ7E)i2Fxa9tACQuAHawgq3nbO_BPd3X(;ZzBZBXw_mOdI9;GA-?pt_%*9<i6wMn+Fk~-GlK=xz$#be7f9us!&#CoLjiwNw`Z480A+HI3d0!$dOA{5n!$E4(JWq+`q1Jb!~62xP*;rXU>O8AbylcmYd471$yyI-JxV+TZZ@fwL|Ni4QrBE2y@(0=wTs;wtTd~cOj5nZ4st$}UQDghXQsM7Bm$`kQokx}Zf{nuSM2*TF^AaP8zIm_}?^tCO(u3a)2gat$yBZ%XTN-h}n?;+5*$PGxkK6m5p@|s~nYsC9`vK`4@rYsqVj=V3Grsb-sx3XRiswv=&O)hi=Qd6@BzA@!QDHgqHMNSBhxuTv%E;Ru#${sFHFm8pQCuZq|4#uEo#c!@6x<Dpr>ubHbEaR+9z;4Q_OuWsQp$t_k@DoFxf++?iYE}sn=siL<pgIE?+%VS!l31ltx`r1|={k<^=6KEX2_U}uWM`x<&~BN7l&=s$&FC-oCm2Ggj&GvGvxgB#W5ySad={IAVAzI(87eLyA3+nMaBhRAAHh#BvDg`TfpLkFg^e3&u=#m*W5a7&T0&5GkVqC7itlbwaRd{VWDxnbZZpZCvQp@~hI2N({EOfzOF=h4jWaDaWpwl_@N&vK>md55-3an@P#X5*EQFOb1L5x#GM-(Q^R_EZUx20#!(HKF3_bdNb;Jt4Y^VfCL4A0mC?jYYe+8fvHe|Y(`KW*Zs1t+tfq7!^QR>YzrgbsvLfe}kwX~invT3V_uOW%YC;_!AHv0n(L^&?^+G2Uw`j0G6tv`#)YyL=OZ``0_MzvF(ysL``ix1?QYKN%j`C+efq%=d|>u~*pTS^MX1?!a~PPt4W1_2-YJy!?}o|mMP^h#NQY7~vtb&>=0F9cc}bu>r7ZicE2z{&+1)-aa<1j>ucPX-d9x`nCVV`|Hys%vbnt*p3<n&P@*nyyvlbuF>3Kn<5mD|=_8w@ieDdqk2T2!ex2C>J&ZBm*-8FEt#QYsZjt`J6B^I|UvcoS>B<F*2x^RPi~yJE!2PKICG^`bbt~S>-|>vOE+CX<VrCc*|FP=td9SZ<>gQqx$QXK87llVzl;h`gD4|AhnV@y`+2XNgc{rVU0Fk_TTMA-@jgSewDLMdPQhqjI%~BL84C@-+uK<FLcUC9Y*`|qR{885G$qE>hZcTVR$GMZq{lZhnXUXF-rIH2SuU0WJBRR@Es$A>0&6@-VH-(@8W()TsucqdQNF!mqL0eF8l<WnZig(DuSAaDYtQ!MMa+PRueiH?{+RiSc!w9U5@ED;70w1c0vXfN&+C9)>Y0*{Z*l)u{*94VGO4Q=@oefAki(00_uKDaG?Q4^L1zsiIdGOy`^QPv$QJZBK**;rk1{3^=N7(U55o^bpsmZGj@lkZ=}<SJRMEGNF-`fB!Z$#_kV5LZ$XrNdO4As?d26^^4+VuXz@pJh)-`mE&l?N5P4dg4@IY=RZ@93_p<@!UJpjR8R{Zq!IT8h2SOzZ#$(-*%Ljwp4~A8AV1o+^d2skU00Q%+)3>oJ1pex(q;-Ox3BrMV*~pR2+#uOdQ1tY8_;O5O3Izg?OF`PDKrW#BD3}WgJ(XgF0aL=KAoHRu0HMQ=IFCSjMUS{c>F_}`V0d{1;*t((KFl{>-wowatj&nRQD}^~xk;N*Ym6Y24~AUy0H~0rGqjdz^f5JY+mkT4Do<xf?RV2)t{0Tg@t>tl@!9_$JG%7CrB{AN2%%INdXY98x?@9!CUZ_`#3dsv<x(!i!|}iZLYPGX5D3Hr5XcCegpCc0iq=&3<-@UYxsb4lCxS3x0b~O700J=(EWvK`VvfRq5`gARHBnjhdYPtFyo!d6;ZbhF0DHGNzYKD_#KAhl<!RaZDvL9jf5}?oo%ngl2=juVlL-_m)x91McJFJH^(v(v7lHz!!abxDB-BT_UdLD4?eN6p_hJ<oO^T$^k1#MSB^$5lmyED9>wFLrlR|$k!iVtvn{YzmY;4?&E9;9?x9Z5C^L0$!F+nQmbTSxZZie0Ck#OC;{d)C5SjaXe#4b&GtL+zLp#qVvh$J^RvWa+Le-a~;5s5@Bg4Z-%&d8AAouk}+mRmRL!0!931L}Z4&671#ohhU7c3jwz3fIC@!YsFAu@7?+5Qu6LlMu_Q%H=7uta0c4In9{EI3p^vviVg;S&ly$8g$(ZKXAqeicq-jf~KL8kgzx;BrH;M6x0PL@h;;(hZ#5Sa+>Q81{G|o2sJl!^Xq~b6uI6domqX~WeN4sNTiGF3+cjXm<nU8G1nM}!>S8nzTkpuZNOa6T*Z{dVR2Y2dTEO3f-y_TV56##gQCOQ;6_f<((=5FNf<CtP*Bx{8w!QEx~>Cr9I0TDM$Zy)4EMsOYO8rTF3(cs744LM**RhTKz5%ArL8h}MNI08t2&xA>J3%rVlj2AP6@uwj2IqV62*h+!UOm?<D}K09NX(r4CUYOFNOzA@t`j}Xm2|$R9TuSx~aUGsx)x+=61s?!}*)_Y2dG;(FCBva<PB&_54~}(k3rD-!~yFb3Y_kmP|zEEo$M+$B{gZ_dq>yM*YpvV8=iV#eu;zhZu|L+LTY@<&0dHGCX2W_s%lLII!C^r_mg7?PlJ)9nl}5w`a1bSB3NmgJq$o6Uw*Ly{C-#eMiW<d<a3gapD-|TP`o@meb1GkP&u&ZY_-r87l5frcznrWDMOGrfWF}+w~$LSGuI^2Z1W3I;HY_nM(%w)a26kd~a#X%EaZ@Hy_eRr~3*OeEC+W@5Gp+cuJlRVG>4Zr|h4U2{GYC`=|9}bbh~kP`1tgiz-o|i^WQ;)C<(peRkxEKX`_(j-2suh0;E%8^(8k7Cb@4V~@@-Mu+spSKVKfFk1DmmeEc)KUx@HHtod!-XF+XcKDI1EIc4n+@TJl59y<<+qZp3g^_9*sW*t9k-D^^<T#-h5PNH2WZtusES3uR6jU6G!)X+QX>a3glpOsjG--J`Aq}4VlZQ%e48xQPWnMHse2phca5DADtdV~0ua7|-eR906%RYrC%;$Zz$q_cc<%UE+y5!Bd8A_4Fa4^;6oX)FkRa7w;mWW4zIutw}5&=va&1M)a6f{YaMI#KB;*zu{b&Qtr-RiU(+dh-7(PS2VI==OfQPNC1byCH#rhb?}Sm3~QMn)B>B3GP~Ug{2-dIr#%(3}686%<=*p$kWAZB`4F8Cq))67*q=6cY##5B+{ISnw{?r5q;t&F{tF>VN^S3Q|_I{#6I(Tlg+@i1gYHq1n4X-g12|YVgj@?JP)H6Kc{h6?z~53Pigf5De0AhI!=fsG=N3)rf+Ep9Jdn&?Zj=CD>qtYf1`ZeZS^YNm(pCzT=Fa(dC?IrBm}Xms^0!{^%ijpT+{OVK`#0rqLfpg<Dis)O(cQc^dlp*A!TR|8eQmE0S%TL`y46TQB>Q|F5{M5OzFu>mg6B)g}Fje3+M|^izthHTLB&LPSVg#-|m+3VBXzDHWnZ*Vuq~_=l?!rQ?Y40YO<EWK~{9%y?ZbE4{wX{;OxKKs1#aSo8_=Ivv(bPty~g1*1YcWdUY^1tbzAdNy8994Ao5maJv$pLclBrv2%_kiLUB5WEt5C61?bpn9qpS_m(Tuw%y%0*rLl%U!I&js`)C3K-!(jq}mxenC=B@VJ}%*=(+7YRnuCi!CZBI^$!=CMGVVk$!4_c}gru&QwWyaJ-U|gNWwqpd<QfOi#T6(*dwls6ehk?t&_|m@SeV-A#tulWk--D|I|PSu)i}Tl6GpQ%8rI@69-!k_XZdiRExVtwC{tGjvvZovb43fXG0?fk)|b;UBrEnd695q8kz^%NUI^kA@y;c#pHlGEc?B6><6@!y=71Ey7%q=wamUh;+GaBXT9q7k&R9s^-TKd*wz9A+>NqIoXXms%TXh42CwPy(vt0krZD;+i(qEX)p*pE6k*^GRi_kMA7P6BTZFVqfMo$Fh{~n5U76+;bvULjszjY?^biHI5%qO*U+wk-ciRx`6KsWd=`wV|B8|3jz$_p@;zHgMKn|+QE0YUEFw)MqR<i%rksTcRY8w%I1xp9=+Q%q9wyRAGr<Iujv$Ttk}wvD4RzxC=1@n`hl5CTDGXW{qm#YawyW53*c7TU6eFEjV<q_@Ey>(c4E&Qxq6nrzw{$(8r}31~RTNVZ7asRoKq@dk?<3;E0|_cas8uafWf=qj*@gEkD((Xb2wjP|K&fym9v|V06!z)vk9!--Oe_Jp6)N{Sd~VA)K!=Bt$9<sCcuk6x8u%%tjRoj9dAJ}d68J8?Pp1+(&L}6~HCEt7P=E#?V7gDFZ4|ib0XXmyTAVZit$+*oM-F&kR$u^7CStyG03#y-7~ncWqYz<Ev}%9~G)PCl3hgV_gH_vs2S7a7CV`v{Y0QFcGma*>1cHy<zyc<`Y>C<(f(lv$G%9Ta4S`IM+buIh&qI95o}hvxY6$8PKamj;75Xr{EnE>Xf<h%F;-OlIDk}ySDEKui5D*pl5G#{OOL1Z?2L)2D36)o+7ETGFzkSzFzYZoOgr>AlC$wH26kWngx>E>ajPa5ep$$#6_JZCYXZ<?;VFnFGweusS^X=P-gNF$voztm=l)~%A>QY`Z+WYmI_2H!Vax3kWutGYY#^`rmFI_@vy<RD4j8evURrh#Z(8B2TEu4_n`Oq)?!lgf@(|&~>>AS2i|8nS(LI~-+H2!C;cE<OsUUkN%)mA#`!>eAfW?a~Lan(<~+%Ncc&KhU6a$0{`r?nG4oYhKNp<COKi%6YTdesbN(rk%<fe^qF0Sz$bl4%b7oFZh>)WUaERhxBy^tI+%934w`6qown-;alx8gtBG(7!yb)*^H|9j2)3Fuln^No&x8p23y6z2Uf1H#eriF?l|l5rthEMn&k-y{KF3`vg~}z0oWwKLr`eNlJl7=W{#U>6BRZ#bBZP5sCZUwnV@x&2z&8>2zAjMsTpf_jM|Gqej;{5XjULm)11PvfCI824RS}m1UIGoOzd8#`Tyajc)^lCCb7)NHZGz=awW6<pk3aFgPL3K%ytU_;l1Nu`r~V_C8bwjAhQpng_!$kaY&5<YUUnDzGUVN0PalaW*huprB~?ZlEkgfHEq3SASrTa+x_8ok_SNlb^i^x8ss!S(as`308#HlC;is9mnk*8dDaBFp(SLxP@c!PD_^pbvac+f&&N?6eL7|n6S_kD3)|Zcxsl<vYD^>&)fp8rl?fdsU;c!2mn9>vp@hG91%za@@O~~3Zg8}G(S{=iIWMC1;j`tn1_IfVj)H(QA7a(Ab^1k1ONd3@=0wnf|_&UH6TyLwk7#G;;FSWfDDKUWjZlw2vUjpp#5b`6oh2UYPU>}Y+N<Te@z0yZ|U-PhD8LuIw$|1@rrYHR^Pdmh(p#MKnxqUD*p}=NVVv2*z2yjaIqDYHnw(@CRjMq5*K#z!nr;9LQ^13G2W7+PFT3<YzxdL6Q{PB%YGe<MZA5Y(=YAM{j*1)|A7Hs`oK5P$3XGLs~1dyTmoPyfG|bNkYvggI8>5=uWZ}2pzh>uuzLh2DdO5T{}U||wb>2<q{zdi>=ax&;}Qy!?|5)$IkjW1L|Xhib@~7)B+WcCQW&l!q^^4b%J^(6gB#}+8231C16OxLm2U~#pWrRTh-<PL#9>6(!SsHam92<`e1^Toew;_B)!}g?dCvz<szfa#WCdk-*MN+sK*4~@H()YT7N^;}9Rr_}n0BmT3Th<*<9z@uje}uJBR7AZvNI<oq>;>1Ycj`w{tgZDt1=d)=ioWf@V&A#i@^@ZhCRJJkL~e1D@-OTMDD<N%9Owip0kNEX;nnem2qA?hfK*fJyufkoc6^!j~oOd7%a}tyd4t-iQ;lUc+N&cI2@r#b+kVUBwt`lvnd;{G+2r3Y3wXN-#<|Y6@ur@GnCZ@kxHkHJxkno=q_%I9gss{_3yi#j4;WAQKf~qlU&Q)d%vrpNNnVXt*+pMW)x~m)TEk`AGk{6JHDL>2ND@XqDUa~g-X+3fz{cB_SlDI8naA0Flv+Oej6+Y6yIq+51v~|A*_Vg#HaFF8KgIgm6Dqxriuy|BXZ;qhszug)J0Wb(?fxGlYVjBQtoqBXK$n><lo~;vMVd#Sh5txB*i$iEyTNwK?Uk)S;_T|>6H0;ob^*jL|em#eFNo7;FRwcHJ0vj+{M9XZn_=w0UDJ;pY8kSp2|+>5F;;JAvXQvIp+r)9DS;F=`!rLwM3q>n);;4K-u5wS2odLMqK@sTm}D7cxsczDm5W6oCs8@7nUFbr@S^-*%G_K%;<^2PE@|Ty)%S-S4t`@(UDB+r0yR_VV=kIlr}9>f<z#B@<!5&U==O0hD^9nySM$rz+zyWVSGf>rPtsv@6OZ5tnx?pmK8Bh*YgQS4v|e@q<2q${R5}!C?Hey_21AO03<)4xtRZI2VGjZ=>WV$XF^>f=Xru&R3(rX$3?+BM#~=WhwX9Rhl6knheMlfDE>@LFD@t0+_=9iu9eTK!NPj!HOR)yMIvzdz-A|=gY4{ud3Mh+()94WRTcd6=8)IRfu(%psd>K++e62U$Q;Tj)kwZX)?N8Bzy19YtU#ViSsA&sEO`1&;F*c)1Pek-5|{c#3S1AJIDWxLxbu}vQLjn<Pz+Z#90#cdt!_gbM|<QZVT1dZ#*{H;A|TsSkcNTJ1{j}=xlE?P&&cfh#AsdUJ0Xf!=8NpYzWge5_~0BjVckqNIwKqM1|=(5jNVM!p#2h@Lp(mCVLsdrnl*KQw%)qO<ZE>|Ji2d%*z)5pfvPtQq=9&)B36i<;#DJ>XZR85G9)PZiNhbQvvnILcNVY?tM!?&r2zp;4JEa#``P6k-_7C+0`NVOR^*l}e?Uq$f_v6Nqctk23&Gb~u{o8G3{lD=ZnO+=BUZ6+EPKw0wRbT=KTm&w4JFP$;2@B-3xc>to>r|s75OrZp^r>scrXl^OLb{so2%Ir0ByMOsY0xphXyU2eVjfNLI16fuU}Cir&q2^<Jw0K#Q;d$y&C4SIc|VK?q=SyJ!wcueGRfZ^plCFc4V}ZrhV1MBtt3_^HprmfGg6M;W!LUvmomrCI`bP9N1`IZiPND+2W%|IJWG97efOCF`kK6k2@p1u6$b(Oh~Y|i)D?2vR$sUv>`qd!7|!-SAIyOC8jQVTHZK#wy@Op^`rQN3F1iEun)<lavl~0aw~(bCn&aswUr!sL&Vq3cLc3_#tDuO3~gwD1~ryU+Tq8WXJnIL>f$~@EcRx(Y&-~iob*9ql7I@=uv9Q|%Oh|U4|hh&&s#pNK6&I7Ey~*HRc5X{A-TaZU~@}zR4^U)r{>c0f9^tA(+jPo<_<@dHY?N!EBx+dck{@d5B@F7svIoj*cyc=aLp%R(l?Kp!0Xa3%aCwmF=(NcXUgh40wH~qB$ksw-1xxDv*07Ne<hr3hM%K_x`a|m$eR<s&Cp<!Yv+V}=Y&q9#Q2B@=xZH^grFTrrh^P6iQZK}Qj{cq6!iE&!vmecX>pc@SaC`DS2<l|*v=%(+l*uWY=*gZcUB0LHb);KB#^WmI#k=s(77c19(5Rx>htPFnJg=|MsgsnF_UEnnOp2=8*<<KwATu)K$tNwO?)@)UGqfY|D#b>q?f9x0=*>_RQ5mUS-?(rnoeRe?3)n`mS*gM7|_*iPv=_KCG@;r?$B5?co7Ob2c%G1cVI?*AKG1I-<;LXDm=)c9KIgjI-GUi2;zy|U7BnYY74!n<n2e~A+R;6;_eYY<0iIi6)YN5T4XHlRwLQc)#kRa4^E{g$N{&+osWk!<?MS|__*`3pOD>vhy_Fk0&X6o#8-z&fZe19N#cEOsAA}81Nk{ZTWWsi9H{cvA02$iPY$A@HhbZUSUdK78d58UKf4GYWxNTL>}LqV<?423@~ws*5c~;$AFGW?zf*_v$rdq|$`F|)5U|J>FMtD*n{^<CJHZx&jJR8{wPS-bVUjOyy)aJRWXxGYY=cN+X_+`;-G`8#>fyK-aSbfyjIjuYO`Gu`?OzT?-0)4?DJOgkgM<G0@>6=q0A3f7(+6JG*@p$3eb5GaV>1>Rst>YQ%voC`Gmjew2d_<88_MeU5buRo?^;PF=847deBQFjQI#Gv-BE<i{@O>{1fsd$3>eN=p2CA!)P~KzXn&Js^T?H1mYoV$Ubbrr&?v&#Cm;*NNlk+ssrDMu^tXSZ95sMtxVr`iqxizAIeJ5%XDqIyfS-qdHgj4B6Q!k3`=FC=&4Tzcy48`yx9I&i+#fRvZ*UdY5jP;Kh};-BxkHg&Z=?JKk3i|5-jPKAe~LAIpxTQaa{#P5&J&n23`rIr;N{dZ$&O8M%3hAqTLKpdK&8wx;h9Vv!8kFY9GtHF*56Pmr=^WO3<Mw<86r>TtVs_OU>B*r2oGryn+EaDJRuMp8^--%viiv6PI#<JSJWj#dR&77eyrJ(?IOn4_XkRTvEcO?m95(#A#@T?HbSeH=BvL;bD!{KxY0qk*S12_u3AWtXmNC<J8wsgKaI0osw}RUb154CT$%A7<*V2$&-k#t3QH#77;)8*q=%}|nm)xffuLHrBng6D(>b0HqZFC0^gc^zgYhM5B_baADS`ideT1jR<1j$+A1VQ{mlEKraCVG&DJl2NK1v<O{P>hfRVleGP7tVPJr1^`unkVG_w{HGWZH>Fw`DmgE2SKEgDd?COp6+cO4M4yL{RnGAoRWOPaqy|s?*!lcMOS=z|m_O(jlA@O##APz(7|k031`-vM6JszR|hg+xu+yP{_*XQ}tWBx!6E1MA`TwQ%ZF;cXG;Kx;SbfP-|C&JhQK-^~?KWtpRw{PvqNGWS)*uP36tfvQq>og=|2?Imovi<)^BPj0++a8c#1MczIqxI{@1ItMTa53SS`e_jj1@2PIlGI=3@h1(dA)apm9S1!)d0U@Zvv09F2|X7g2howVk<863szaj@J8u{&DF(ry|py1L>VlDtT~3A79R))wYO6Oc$@^FJ^K5uVn~U<vLBtG47;okOTWMVC(Ws(n$qk;HVtn~`k>FlMYj2ePhlIS(@!Pl&Vw(B||KOQ*T_EU5@K-NyYaXb}%!hecg#{tDFI_aP`Jw6tLjPDHfUFOx;J;EQv}$;@SIH#5a%>W>z9VRUh_;gQv!Kj0s1hkA)E?cStfT!)7Cr@?K`XboTcdca;i?_dbG^WI%-fM^=E6Wp<eZw`cc0$6^ihihWT`&qsDjJf`#h<oS>2sl~p%hmMnN0Wy}F(yBm8LQ$??7MZOgxXE5x_ojOe<@{w|CIF>8(AmM09#AKV_)k|;8;GJqH<(H#0Mxrg!gxFDEa(dhNQC82Kvu!J#JPRs_&QquRL{w!B-A$k!y7Lo}uq5Hdq#!cd%Oqa6}Y##bonUvjShEES@woep{0&FACw^mi5`%fTL5%;AJ<qN8)xs7GaCqL^^o=C0Rbv_1$qfqwoY6qAufO0OWQn!K!~UBA{<axYn~zoMA+4Tb}6D<e>FM2TuB{{A$I6@f4*vtDD`fYi=KW0LftD05YO)aQ1O0^Kzd!W+sEbF<{kqns~0dZNE!!yH!t+h@ocI1P$g|R$aofIdo{lC6LRay*u-`emWN$IQo>yCHi5HA=VVP>mm~rZJ!ky3wuHHaNvP^=jKV991kUd3{e>1ynArdVFpkne>Xu%3M|fxo}}doAxUaN@#(W1n9)F;8fv$BtvP_hIF64QWL#_R&omEtSg2QYOgICfHEMfFpgmDoYy)h5uCzf0iPAd#NzRJ%6RsN-F0*{5pPOUTfwd35aOQ5Gt^L>h7}R5TV-FJ+MH4w`B&V|N<$?|`ywiQTyBrP`)0fua!4)ib94Eub6dSslQb!XkWuhkPx=LM=*x?-_n!|bupkKOK(-#|!I&$QL8b@|e^QqX}GE5h-Mv5Yz0HSumB~lAQa_+_ksTG=b62GJ0F0DX)oNg1tOL!)Y`>$_9Qpcj?7oWprRtBA&?mhS-ozPB1V;Wv4nsUjzq)6)j1JvCt2J<-#jOG>}C}a3Y^el-2gIMFqv!V2RHdN#QzETsRGK8Cs*nl)&cd^(qeR57R2wC%u4~ZYrCm&N94U|ZPU^rQBuHeRifAHFoLM+#GL%!LBifWV*r%lm7#GvJ@^62sRV6=D$8dl)u=3A5}JkO~^Gh`8^QJ`ZHkUYNE<P{Q>=(O?q2y+#XxgbLxeiWt4wg4jy1+TZ0mjzosxST?`2Sr89=fdZn%ve`83MFfTzCu6wtR4Yb5skNrf)Ml-v0=hS36H=t02GCJghH_zzS5>ThIk8Wm{S$}JSd=vb0q@DY^8JNg+U-2VT6kd(>Kb@F?}<Cbm+K|`G){s^T&ZFd0+|NWh3iw@-;-}+R~;pQ249<!3OyokaTeyz6UQAea+;x>bdTdSu35R&(_WeD)%7;HfX(V0rVsJN63)4;VoNKmZhe+H&{nl>>?mr8;cu8?R$3(0e6YZZejU+cxf5MEF2)H>C%Wyf$eY>VCw@UmCJ$?iZ&zR<PuurTC4^MysAn7_2R|I6`{kDjR`zsf^HNqU}or%gT$7^3E~g$L^kLo2TD%`nr}d2%^k||e|{M3&aHyt;jN*r^ataRE=cC>Rt<?C!cmZfdyQ<bBtLu%KoJpiQPTAR%edRXSZR{krZk*pg#<bBe`L)!KYRek_BbtqZ_1$LU(#xRvho)rR;e5Mt1dyZPT6Uq_eKM;vHaFY#qJwEm~4}dMHb}Ow?HIss_6L!lQ6rBT(0CHHsmkE*DGReVNwV`@J{*y2G^b;I1y$w5Ky49jry%y<KPEvql@`{3Hr8{%Sh)3Osh}|_#IWRBX>#bVZ=_FvT#KX3YrOgU1x8aI2nyzUeKrfjPgqZ0cF_mo!D--)^qo6L$B_#*ItK&VZ4x-AR{btk-EUlgLGlOIzHK*<e>O-bk%#(v*^sRlwX{<YbTJ(m39%K#boUOVi70%jIz!z4O$SV=)ypFaBoySdNcYrP{M8UX=O*4UB}eT$J$C+UR=cF=Sg}g6Hxiu%B-kUH-4SBK01073xK9^Ih)7)_zW^!?$-i4gLDn3_=bHQKx`*!u5sDL(Sk51yd+uUZP;9=dVm=*0HtagHZ}PQPXoMVk%b<W;emuLk31D1hPg;zA&yfq)dwc?D`K1YV$EK`Y<l4u-^ttQU6n)a%F4Le1T`!Qw~gIYRI{hZtmPy;kM_gIv{5MBD5=uRCECJQ)V){Q#8=xQMRc&Zbyls4h3-$QO(P~Ff*z#bd$^ROYj6W~Rh_|Sl(5st>8H?fkK4-ver~p@H}AjPZ34cr3qt%m;A!)+&x9K`@66X0X9^PkN)p4e4>+7P#86*=EQ+5xO#oE=hXB?o3Et-qS@ULXzsFl<id8$R)K`w^#4~PGL>g5=BfPuA7BNdCFR6g9JZ}pARB;fQ)}mY6LYvcAYtEl&Ha8<%q?3A?eOYWLO51;1nv;wW|M<Gf;BNrKK?tWHv}d?g+zeby?lMR8#S(;XL@huxdPt$NfoZ)A^Ap2lNsy+&S8Bdqge+-g!nqJsieD?Oa@W^e)xap_YH|?PN{NzB?2RUGifonIo*eL2yRXu?*c2y^09gpm(s?`ms%pL9(jBiaT2EL8jPH#xjSTpXIFKA|<`{E(`Z)M!ZQ#HWe#(2QMZwzN<Y>oEST1`ZQ^a_6OJ*q9Ya}y=f5JUiU{fD6BH@}CIgTGuS+N<s=A++ZOVG6@;)cu{$dbu3%8=d?OV`ZWxL+2}9W6-gcF%!FvQdl6Pne{tPY{pHGl9hjJhz_Iz!hv_T_7U-5n<ziRvd<EL+778jr9s%vbT5R2^|jaFjXiAhneuH*qqXxO7xZZA%uH#2;tmVMx`3}N98W?!)161dGFz);bGZ5NI(y<4r~IKP-U#_y^0?Hvnv`*R>Gvn*x(c49U#fnYoIXnK`V1yOR*f-a~;w~F#>#5J7D2A>&8i7X6lh=f7|_&xdRF#Rr&J9Qq9&NYLdqJnF}>}!8c7y$f=;||2EV7D6rQOXbY-7ne2$sCR*lva<(R%C-Atm?cr#3X;Kpa0H7$cdKkxc_y|m{0{3Uir&vJ=3i*@j!h#irkm4*O%4nj=_go~3Yu?-4iH7-@f2RzW3y|Y-;_93#y%nKk;qt_zJXB0=QL2PEWtgWbE*#4jJ#DFjBZ*%z*!hRTkU>n2M$V<yW^7WZ_Th7U@?hk|3H4O(vR%ZwWg+<47|XqBeBe!soke#HN}e@6$%W(Gi+RgX4}<WcJCz;~1-|wC;pNL3O~{LJ3%9L|W!2$}^}m2sBYmSA{7Xry-f{@hUY(&1|2?;UTTiW%GpxI?z2l36uYZC7UNIGLbe32wm{^RZ|Ha~2LWYoI;8BH7`6cXNd<UgK1(iPMlU%qY8214>&%&!Gt4pbDcIbV#T0n_V(G#VXDTcf=;!1}o*i(Ep2x>`$JQEv<|4fB~OBhH%1QM*!QUVNC*2yx;-R~xI_D=3wzMT_fM$Of+jHlq{GcI1}+dK7YI5m*dAH{cGzzjHA1QO6&@BM->rS+O&{FI-RHlH1vpk$i<&UlZ03=#(U^Mwe!BD`;gZ#H?BX$rJ6Ok^sfLglzSknw)b?~XE`a!>^tn=gd53gP}Dc6(5hevAwZl7%gG+q$1h#sV66-lst8JBCy&vmIX9cr2W3<*f@Q+yWnVFkxPMO^vs~w8#a?ugSd46<-^LBhKS2>f^t%C?|B-Hos9}r`q%i=7Zc2&-8&5(7EtxbeOo%{Bh@4dbgrV2I4yvhyvX2CZ>P2czv4g^8+TK-zbEcUZ`+F@*`yfr>$czAa+RNpBE4Tebht_aa)_()v{secYeQIy>3ux3qM?iw}Wz{@!u`U#T7VuJKHV%pTXwqB~)-3lvgTA7*F*qDIF=eUqHK!t`@v2H%5gnI75oBNGeX|K({4Cm|xXiSGeEVAqqNpM5TT_wl$S}S5nE3TF3uo3u08NMFgJ!L!&9)BqEaQ<8W76^?virunisH7H^TYzICBJ%0VggeG&_nkxOCAwY%_<ihVuk06X!q^H%qXF2yKg6}wXLj!$X>QBlBKg%u_qX2Ix%F3z8ERZDo?_?~p0uu=?_i{lSk#`S&}D%5v^TDpQ?0t5jfz5Vy*kXgJD!wjU{lHT~lLP8SK6gf3Q@bUirR$r55fTz+cl&SXCH_#GsjSBaftyGj110rpMqQpcd_y9+%k3(%$h!ZUtFQeQ%3bY%65W?+5^gehNRY-V61kwF(G1*}*F~ZRG*(X_w0G1u241GZ9W`Z4`If3Js9%a#0&u?K@$RFU)^;k&F#DBk>J49oG?afd>gO6xbT=~upxU7TeGNv;uf4%~SPTSsLyA$lb?o1LyfRT(Ho(bF@9K2!%z)c-LBl#GKpHv?lH2(aG6ooBvBGQ4;P&gBokCFy3fL2@kD%GrKD0Tu(Q56Q*`wSII)EeYlhc>)$ps@xNq+h9{N8E(}S4xeSXO^Z%N&N^L2{B_L-#s~_ws}{VZ!@Y=XL6YE4g1=L7Ha9vNQFeBRqP<!@;C3(a_-Nh%v=d2D<o(U#rieNynE{Sohv|Sf5wAau?WX=E0K*+jY!`Wd79o&wFD6%$<;$x+@&L&rfce95(GObhf}D1yK{`<2y^YaF_PKx4ub$K4L*wVkEJMq+g%IoO^5t$&k&sIz!2f|vAudBFLS<)_gW`9iU~2Fn36s+U8gopb2)9;^PSyBA?}aTDkp?H&M$PbubPDbBEO%qr-m^iW_qsaqbJMSD~vxKzl%vbt_AdHp?n*9kbNp*eq+GeK!t|DSyAeXoXoy*>^dK<FLa|KH9u#Bx!Fm3`c9UP00GuQtRj-&Tx~$mxrO5-puROsKAd^-OhUm85nG7XA0o2vB`~hdCYNMa5C6acM!wd~)i>{K5*S(k${7;*F9SSeVa#!l!pjOuIGNQ42%8V@hQxTec!RsnzyAU83e_fPvV8)szuLA={Fq_jM=RC1kKkMv#Flp6lyZF0X$)pQMc+X@RAAc{w$Vi<vr)(KO~+f;g;!S%-$kbK8hM4dK%p@6D#B%*<BiLZCZ75Z7=T#WsFYTjS!eeA%7C?wg?hvJFeP|CYtBf!ad%*5TMC(=k8JN}Zze@T<&%``)$e@01wq{xru0{E@+OKS^@izSEg*~4&Jwr_aw8@yEtGne`Id0<6Or6B<dI#?UKDC-I&u$l!#1%u?1oy%^5#Wqc}6>Z_px;74`+DQwI@RsEaR0bk86T;xE6<cd-ul6erXg;9Hl-*o{SR<4q<(xyeF$7MT{!!J_vHV!z@;si?lAa8ce?a42|<~!?j7zouiK^>P3iqa47IDN1rKSsU&1TlxS=ie@KAN=<wk=^19wP?)TP%#mal%Zulm@OZkoenzp#w;?TuOgqK<pc|cr(-sSQnoB;}1Xj(-8<k5sWpMCk@1&xH(HkFxYrd5RFi-T>`6BMf{BM$7i4pps8L44IFo2YP?^BE=!H*h=kUB{v9)Wi@;=7%W5px%^zLP{-x4r7%SRTZwS!x3iLpnpohn3Zs1qS0xJfW1*i+rBZdkwiF%aZ3gPc+{LoNB`Vi7~tSjBuUhO?}mdA!s@C_Z=VR8#~X}|>&4SKLQ@(;r7lrbQU-nKl=EEgJ5t`v+^xWFC0Rsuo9u>%CV2|Uj2*AQg@)Vhf<z?oGBV~5M(0~SzO{)3AwcetmY89k2}5EIAU8ZL6dV*;A>ds|Md@^80IgZQQ!Y;*bn7bbt)g&sWm5HKo<A(Yl`J;9t|k`zm0r=_r00zX9KW}b&X1{?k^x~ekX9bh@?3FOwyUr@A*J;W8hxamM!-0toDU49%e}mk@Uu5=O#c{S&?u;Z;VJd5k|tmE7Dq@&fE(HR-Gnr;V0A<>Ke;%Rz-rX_)E=?MHyX7TC!|Ub@}~nLJr{dC-D=3;gkb=MT%$BrkC|LyXqovP#M;DGQ_n{Tv2I|V2p$ho9EqTXL9kt57hZ>qGQkyM%ne|Jn2X_jiegr2T*&T#5%R;sQK-vDe{T6VWV0O~O*c3m`<ZG=(0w^2qCDy@m33L+jAksm`1kwBIymtNsLh5!9}7LwSE|i1wP<EnqmS~>2*`R2qsS1053Yj^<XN8ic^5Vpv5`Vq<jUAR=(ugFZM10(AJu=B&Hz;yFAiGbCPorqvh<kkk_&!FIg!w@xYixtd(W5<xZ$|ac0fIXt{uM_eW;h?ZC6?uc8EfLkjVy&f^dMe@>24gYHUO&6C02Ij*{^fmWjvJMRZ7`p2hB~A=aN%6-q`%r~d-(S&~4J-$0%X#e@D!rGcJzhzWG1K{<}7#1GW^N|JiUzSt5P@i!BOP&~~?^l4=x;haq_zU#k#xPbr)K!PfOhOuN)nBwC;whc}SjGH@nX-8;)qrfZiBHjD>{<YtP9dFFevoZL=1hPk|HK$+jn}x}8e9TfHg1tB5rmsowNpa6Lds@w)CT_T%C@9JuP7~R`l~lMvE#VVO?vnCYb?&N8gHZ8?z#O1R$D~eOr=UcYo_+G1*A{$zRU5nXwBxx}fCiwjh0*&C{@V3+fnH#C7WdTc{#KHp6gLHuI`#*IqZG1h4lNVgc42mc3FryLYk3e6X<Tvbm8=_3^o0wzK3}wM(ryMDW0ss%S}=NC_e*%wIqgvFE>GZ0k#UN<KfP`eGS6WhwpcJY;S1_&jk~jiReCgx=zOgXQR2rCoibx`)VA$yd(n55osX=Bze5uLlCdmEO7Zi7LZtx8cFJh~J&<YsStR@h+1sZvL15J=#M5>T675>PK|H7NY(987RP{o1GVqQdGGNH_u7yp;my~HbRvpO6r8#R~85YPaGv{paPfA@vsdYd1RZCU|$y;XI`Yhzz?PSKc6<9ue7)BoeiPgaCEcs?n9O~26Fkz4qQ@S{-iyAPY`@&=-c=-c0jRjrjnh<ZCAn)YS_1^EeSV=}PAq0o^Vm1}N3cGpu0wXKFqKp09AcLf-5WE`5&{1BqiD;;7O_p;@_X1jTm$>+p0t{c7_Q*&Xrnon2c><w&rYtH?YwjTKdiWm#3_Bh~#bC=fL{}|f35lf9^PaOvhN?8Z;FY6b)wjoYH70DT%A-O+$Ni;p^oYH0tnA{3416Xn?QB+Y3r7YIv++L@F-g*U5|wnETx5<+kxjjcMfiNtHIP84#jp|ov<W$7EF+w(u;g2hYPaO0BOT{|bS#GH*Bp_xA*tDfOj<k`p5qX+q&1L+EeWjeo;m~6t$nD}xRADAMV!#&@<1SJZ7_V|;8uJFc96nHN;saot9n2tDq=zRdnMA7WoUS)1e<4!hds@~Cxw&mo={Xh&S58QrWFtc3iktzv5n_N{c#7O#CV5vCd(x&^fhb82OxbnFp4jNmk<cAA{Gf6?2yNpQ$Ewl8aW1Dx8RV0A;fKDCe;SIGky|CqJE|un=-d}3$a-w`lKhAcc(&=^C=2aNPH9C)t;9^_4mgJ0v_#~{67gJC6S(?F>If~?km|Z*b(c@4+Cb=j)$R~Ki$ZVv9wBo7(}hTLbgW0R3z-brG%<s?+uv~(0N1_2PYfLLbyI#X9wFeb*W*&>F+qeF9y}1+xWFYsFfB$R<gl&5Ev_xYDCN)E8bztT+<u(OSKrxVJlu<DYXYKa?yOq17|7(IdF1*bopGv;AE~h^nO9>GdYZ&Cueezn9KQyRL0#0BM8SZVi;sc<l`a;<mw{$Zv3;eOHFV^Wz|X(ZO2ybAgVXr@@)Fd6i_l(t?nh*moSqi2}Rxq@t}<)^aC;jnTGfX&QQ<Ahr1UnO_tA7aK1}AfM7PS?E|L#eu{3xnFLK7e9NE0=lH0p$Dgvd7osSHJU675M(O+$f>}or3N9E*yKrpcFQ%(^md)SjzeQbxJu0f>@R}k(3^c8XGnj5<I`q)n#FvVWxRq-!&Y7(&&DKu0ZK@nBGikN*(D9}@2sU|OIDPgYYrM(O@Ni)3PV@*D8s+tWCz;sEErRuZlJl(rsV~gR_2f{$3X}P|L4v??Ku;&J@inZ@N~=aEZ8b7Dn0g|7@_~gPF-0*>A_rIO&OWBK*zn1QCut<0sIkkS0ub8ZYOY!4_E4i3#Z@Xsa0mQZTxdh>fn<ttACfQ)*rJZu*X$yo8j7RFrOwYi@l{bt9cVNt1o}q-%DT2qHN~aqsPpv*OLH55RB&8UPZhs(+c<2`MlH#Q>d}z47H8_Ir!8k#5e98Aj|lNma8aqDyCtON0qRnxStd#(uqC!;XUY(Kfap}%umEUuryz1%!=HR*_fRHKoWZ%=l8?)<hh~ACBk+azJEKz=N)YofV!6@j3A63yfYDz=(iC2450e?Y?Ln{TMEpG$3he!G_+1gj<OS4HJ<4O3=(3n3mP4QKghqgWFYDWVRXd)=LZlJI&3$tnu_VI0I`Eh5k3K$Qj?E2j1{u;G<IBCXY><MYfGPF-$J`eIMbL|?U@U0AjQVgr#&laet$#`-)<~Pu%r9K9#QTZz_camFW5!vwg=Cv$yOC-!-4M*zQdKLTN)viHZW{h;P9ny=mo=j?#@)=oT0`fl9)FDojRf^f|3k@RJIYSD+k*!g!jrVZysRJ!>LiJd1)G!9v#?qpYDURQU4y#rOc4fA?6{U2%PI6agv0PR8(P^D!y<#u=#{{NEES>8k>&0aw!&cCt3AYu<9e~$loCG^>*<NtP<yo~CaaQ_?Pt_?TITU`msO>uC7ccoZyN2Xl0phE#*MWlr~C7uID^75MC}}85WjVqK)hUxj&zr8G<8D_2z}sj@Yv5I$tB&q$x6Ebk0j(CYdTMQmtps6(o;V#6sI?+1*QU7TNoG0ToUz~r-9vo;<TQm49!H0(B2E!9)oT&1=3NDE7jaby8TcQ(k4v1nPtN0dlZr68JH)K(sR(Q-V*Mb*HjFGrpIgtaR%Ji)4>b>YmKN7s9jLr@k_xc%sIiP;8781Ul|clqbpZ1{P_uUcf7g&gy~<-$ld-=8w(ur&!9i2ICKh}td}p;HtxSFhTQ%@VJT}xDC0z=fz&KD{y4aPQ3guCJow+8W?D-$24qu7w_NHulviCn`>ej;G2!G^X-O6ymH$&K_{-8!rz+{F1JU|Uo)}u?AN(1YtnZX<l4=lHHY0@0xFpq``k#Su8>leoud<GrkhMh*=YI2`(9jI|JeOJpV~4IDw;`&aU7#0og?;#lV<nuvDPmas3iRwIg&X^&d~2X&=kouPo&0+#g1CV2frJfG)YD!vQVJOJ({)RitXL1bG@uFk!G<syX7uQvZxlA|6YP5-du-hdeE+jpBRthL*+oF@NEEHCt$`rBU}JD0qcfDl_o5~;%Z~D8g92RwC3oeY`m~H=XaZ{{9bbpc;{n|$<6AMm{nH=TwYl74Dk8V?4E4rTj5<+b%nwsp3SugE>RmImp3U@SF%@5vKR=dAcDRZdgn&FuU@FRql&+l;l%eXO?wfz3>rC^;oU6`8Xm;6hioyX%2;KLe;b6Nx6RI2|(4zCQn>L9~k99uXNwcDx%Rm!0;Nt;Vdpo4)1&g0u3m6njQ5-GORRKiUFqmM?<${;5&GLG=y@xgg28~BBZu+~Nw$AS^sc6GViNVaW#}TW>i-Uc^%C6&<%rgB0j=?n{|DxgW68Kz=+Ysuv!O#Mg<YE}<A=}<>MM>viBL!a@^ZP8B_wZPwbg`JAO_Z`8&qQe`%r84cXsk(i9Amq(-ijI~VolA;)>542tXP{itpq#t#Dhr<wTed?Z_sK3EK1M<oWtcMAML)23;;PrrO{P`d>KzD?8}7o)P1=W7mSy}NZCdB^SkSr#t5^K^Kg<RRw|<!Kyt7fn>TGKc7I8~4T58Y_eSFueDs0u^1~4Ngy4YWHc&_e=V<W__fhh-hOrnw(?(e4w;!NaLqAm6UY0U-p#;6N=fho2m_+Ux=$HvjDo>=<TPP*yYXo$>$;=Go#hyB%#tFRz4%ME4#A-LGL;ahWwg%@x5lOjVOwcnJJ6^#Mda!iv?I_f-Y<0F!!s4Dk_$%N5jPC!^qx&!|0f>I*c{>)kOpXroV5wyyJ#K0|yk=QM<ji6-0q8pOYiK?T3%+qmS<oWJTeq*ewVmjwEks|Z!~Y|3R`8P27d3l5JsIR|eMtg9T^m%i?LYY@tz58&RL(JsMD7<R2Rcz=^bjr2veQ$(+ucI`#pirZRCU=J-<-!is|ON2T`Zaml6Bd)+-%Vd_4MN&El+pKJ*JY|QqEff0&UfT*w`o&!&kNCEVSjKuw}=-N<S8r93;omBZtx(@b~r@UYNoqrM%QSUd=Vladx8Rd4sK)le(g{b@~W9f|W$jm$J1CA1(hWsBb;PX45D7)6L&F0SY}cqT+VW1I1#m{3ea_Qtapd?u;YpR&5Iz(U>$g?Pto0M;RT}>KkE1!F+Wf3Wx8FU`;N-%pCO%1)cLbVduovO5gj3KseIiB|@Ada`CKqvd(0+`}6u-8)!P?pgo1;0rGaokLcETTsj9Q$zd8ddEv>U@)W`d1oFs~FOdmZ8JW(wJIq*O@%&mVWoJeTRUpO<!$(XrlMu!V2zCma2q`Nc=4sd?DK2D5g<?^U^f<1y$L808vQDfo$&SH;3?oSCzYY0J3{;f)XqKa>BE{nHXJI-RV9YxP>3_zh#_-Ryo8NN$edwikUmyi@mhEY|B?`sOu=f@n96&qW*%c!+V-~A2LvVl17yO^ee9hA3=GY^aGUnoaLn|b%Bt`w}QU3HZ<_oKSKu-^~Q$f9beD@*{V`2{*!-4Y8m%|1QLWMQzys%<P@~e3sePtI2(+V{rF|MgrNbqr)rScwSoX^jfDu0LMNYmD6Vrx(W9tliUw(d8BYiRF9%c1IBKkszI&33v`9w!GzI`AGGl_WwPLl5wM^n*+PIjos?nr<8?GERw2PQF72O*;Juo&jTjq=)`wJyXE2wKMu_hL!#h>W~3n_5GuNS~*76t|`@;{};9ur@qt+(Tev>;2y`^&a-wwiFO=A4p1G(Ao|5%8}NNzj?v*S3wQssNx605QT>+gOo*}7ay$@w9A4&ki)R|7-Nl2h#d+n*o&rC9Cq|XZ)*ms12-rz*Rv?DJ)SXl#P@&@;dxs>jE~Y)vK_ga#|E1u7Bx+_$h|_^|-x+$&6+T9awgI6a`QdLBi*a8MQDu=r^5G9M=$?a+;i~JzP)@bRsxNfSb3NBVB4&?U2gya)xlneirFmBH4thyl!qRAn2{0!QuYvStL+=I;$iEz<!8D}uciL`6i9WRj7bq_$-l?A+lK<8e91p05B0dp}@iVksdV<)9-TIDb3tVj>q(^{yeU5s7XT4v@&4?!JQ8eB3l&WJl)%)=i?JXfvj6X=gPl)<FhFjIB2bgNc>CzK^7Pf6f3fjV_i4to>C|+NZD27UK+#0Q#p(@r47_B*CIKirWisvIChi<AY;it<@HO7BU$spz&>=9k5+`Zgd&Wn2Rl9GhdBSxKa)XDLHPmuP^s9z@Vs~ID|=gNA3Hv^Vxq@g{zt^f!m6|nc`8@CM_BwiS{$WYx(&8;JnP^_E&awAF<4UeTpQ+pU)|GhC;L(9GVl4VJWzs3q~_T38~jv2Nh1H_Hws8L8D>c^4mH>|BVV4@5<yb%7zKT&e1>^8tN7G9eI0ot3Zj~h1*zk+VryLB{=9>o+FtAH|;k}3?Ab?IGgm4QM-H2)5On_D5z3;~6GLyQ6euhM|NaUgzXSuV<P7vG9hky{)j&=KO0O`)D*Wnp2v!__dnkRYHXw;l8SzpZr$Xv6E83UIj<lfi36>038a?&Dm7<DpSv60a3_m1i`fBhBWkE4mPtY<3z>rdUnLB246{z{zFH;IW<`>OWFwh+jphfPkH8A06b?{E_^rN_{Vu6AjLrbQg(xrHJz1eo93qwUnHV5S#*Ae%qT$0^!j>9}>MMNtOU{5|s`{gk*sqAC$-<1%_n(D}PoXgt{bkKR_{cp|!D)pH#soXmQ<V7XjdJ*&8s!@I^-BjW`Oh1IU~8Z|NO$&eU0@^?0!cj+<17MfQikS5*Um()33-E-ovh{$od@UnNkfk7Y~BdqVLt%PbSyc;+mbkz2Y+8C|gX4{q1jTL*Ga4bx%^0~2<4C|kH)QLo)w*41jSzL&1stPR|;qD3YZe6vBojqRvgLQC8cSKXH82B2G_Us7jg<rSV)qIh;%#8G+p(~NuM`&5WEs)eUF4;HYc1mJpV@*@#bM=<~#FKaqgZv}bMuQEzTr}wjrZ$U-#n#5Rd_7&gDuku!q@#G=4^a<N5B7E)&@XIM|aUjox>o@1rVMjLi;=@TErI}#E0urm~w=l}r!kbz=AE*Qt2d2Psd`mk5J%MQ$y)5{XhF2EooB6FWz|RnYr!+p86t?(5_?3kK)>71>z&_sM2L}rtOy&a(bVqk|2N8J65+~F(=Y1Fn2{at+f&-AiBL@b+Qhl88jngc`h%8@;g;hX(^>R$4e>BgB=~M~MXX70Ghe9~R^UL{)P(buT+*UBMO*HE@EO+-S=ukM~uKob-3{HbcA$pN;S+5{3hMBE2Ah1MeT^x0^jpt8r=~ADsZxHmg#0Daxe1)y5&P_h;Pv~n`p6Dy}9ergDnT{t&Urj6R{ILdi4F;hcK3eo&xqvq&VC<1&)9b2KQP6N2k*P}`Vhf-lBQ4cu0x9#wZ~7|H+7bhvB3-G4{(3UGx~N+oot9k^EF=*OkR-kwFSH(6BZ&^95NE;A!)j)R3ZAeXbyCo0nAov)HSWhB%wNtwZZ;@`%}H9mDG=$m28i8)H_649XcBF*Z1M{0E}|tN$?#zwp>3bNimfWjQLsuh^$C~ygau)^1xt|#=)hrdh@m`X;S#i{7V<e^$F?SYKg?Km#QX}7D^=0_x)2LyM6X(_Yz5AT2t_v>`VPrvB4-BuO;)!4whC|E!HQrHfu%Tc(>Zw+zm^#nLf;n)0<Naz%Y<-wj;(ruFLx3g>tDrj@+ZtZ%d6?CP++}57QdT75WVa|SZC<Z+2mM(6S$Bnt=hOHHB#COq2DX81@72d_;w-%>G9hDyeoX^e*q;xes@)NiEBa2&RYVmCZ@YBOrr!wA%5mTK9K`4J~?dkE_#yP(uLxl6K$62*g$*<UH}`Sp>W221|j7D$Q=A2Nj~<V;tWN$>R?~wx+m%L-cFL2_b|aKH6U{BnJZhzMj!rEpm$Uxk-nF9{A25U<xzWw)m$Ym;nsaf2_+KqR&PM^1Kg4>?BuJ^%5%WP;WkWO@rc+nl6Q4RDhK}<W5R0+hCC|*RQ5(Rph^LjHykQT3OHj-72GtHdK4+iD%74G^C1!{BH?itrjJFuU<lPXg(Z`-^bP+XbaeRY`HYbj2p5rqAd~TM`9@<6fFnqq4}1!W>-T3@;Uv($7BWW~VJ2$ut=SBFH1gmWEDmGDEhdwW#A4@WeXJrBkDGUR5q!r@<Vm@YO5Vh!lKp7H^vs)Q|BQMT&*Zx4x~{MW#1}zeUGIcW9DQH;e_aNj<e+yC1@@rK&OjE9L2%r=R9siZC{Eiu(O&q}8fL;D^DS}<D#_fJWC`7{&Mx(M#~$?|L3&IJavO>6M`hg~p^7^G@6!7_WIW%3Cut=~P98PT#o_#F5HWRONv)4nCA<QIf7e%|3cW`4Vtwk_<POx6Q|C+_C-3|(qwuizQ%r)jRFFOd|J;&5sqtL%`qYRg_6W!SV~QPBUueg)NMjWUEy(b5_>RJUFQ9hL@bt32oP!6H)}?HG)^(<B{hlbp7HnKD$IDZGl3}39J&K>Er2*a?3zP#7H_WxaUf&M8<XlPYOU9OXaq`_Lj@ug~K3VJ4Y>y4tx#x?qovb=c)jCKK%mH(!PLL0Yt2~(HhC@yphuw7;FqBAswCm_L|GYaegV#>KwWG=Il<2A#(%s}A5jI`9{mrb>NxoWTu>l_hYsUb2?O~3uv-WRD2Bgql`noQ6i!=!o;8yPyHgJ&|*V%I@sz>-(O2rTQqiku(9B3x#&r4!-E#)Dgph}(=wVMfxy*}m-(kQ{-M`VDfkn+EVLbzO9q)BCO7{ktD>)yblLzguAD~{%&=X<K~20Dt$f8RW8L=i-q=#n&SM*|`e)LD<z@Sqt;04z3_z8OlsZMQGP1VPm8_N${-0`h{?HkIFgRJce3-1AXJ@ck+$JZasg5F5@j{Aaq77Gzl}e#!IW)o2;tYl0}x8l8vELFJ;e_PU&RMS7;vX|O$!vGzxG-cOro_Dm*n;m8mVjmk0Te+H7n`rGj8V|oD~t)<?*qUtlzb*n)4!yjZN7m`+_6d-}^Go=_QNG<1EH%Eq;M<@cL2%w_OiwW+7z!CV8akw|ypc$@F7!lr!Tq(wGYVxy^d{gzijf{XrW<-;gMEUXPt2lwp9#q0<-A>Jzo{!yv9%N}Ue^X;e3U@CU^MUzjW?>7;TKVN$zH=njoN=7Ufw#A1Rwk7VGj)~c?8qvyl~0t|kvV5;*=CyO4{T8_DGZ+|VmA*vD;0jD(rij$!tM<)%0&O9CWkiVfr&~<XEQ<F4%|(xtlJlN^xnp+sQ5jJ8fG|Ry^M=60z1;Zm7;YE7uLD7zN*>?0$nv;da|v-u&5Z8{z&^ybe7bXJKM%1sP{9Z_$2;CA;8~I5;?;_cg7Eghu95H10LWj;Wng#WoSmzS(D6%#XzMOOKL18yT?e9Nm8hpePH3DBnBbhsyux?rO(hwvlz^A8f{<ZZD6qU$ckIHa||&P=`ILDUJrvo7%P>uU=0HPAPgxy$Ckb?qW*wpcF>caUdx}{{-K<xwp8Qx$c5X3=~z99-;(c2%}g`65-{f{ny<y2E<o57e7^)6vs~RX;$15sycnRmg-UrR?)U|l^&sJMOq=fy+rXIdvAJZ@gSI7AE@%^uae9kn91{nZEp`?@(01&BrqZ2%@7z>tugy9AI({UMb!tIz1Bn_MKMEdWd4afPy=lL*c`k90F4XpjEhmqvZR^VVV`2@fWt9+)e@Q8gkGv4-s7)T6wvMdvn#7vDNRkLQw<V*M`&~Sf#G6O&TTR^4(y@tenpIrTAZp(hy`<`j(F34FVL3$Y*RjNY!j+JB{*2}N6aFw+R--`vfD)y9@w5^)LJa-4?%?|P^?g8mFCSRfa7v=E@t0j$F9c?mx?}WxtY_p)=RZ_4FGU(23Hed2Zl$ihojO;4DiV8{lTQaTKqF4K4PTsF>{quxpi~w-Lv$sPI~oW@htdHhU(Ymj@VCg6BbhDX5W;b1|Ft__O5_7YAhxU`m6#V5fKZ-sKOgKg&rOnCJFr@rvZ$?H?l4sKju)-<j&{B-2ptO&)<F7(#21rd1+a!OL%Gx+)DLxpL-+wTGIYMV#Np%ZcGqBfQ6CY(y!GeB?AcX7t<`v!0D+7*8<5__ew=}a6vQaxL|`?HYB-N5FnWq8&?nx%VgAWv`Kfs%)8=3b&iW=@gp+g}m=8bN`!Z43vv3XY{jl2(vdIcsOJCrv<kG2hiv0H=ZzxUby|CHAlI<*Jp>6d}UqQ7fCSymIOM;r%$QDagz#o3*?F2^_4e_ndN66_ArvI3H@RPHca!!$@ESoBQf#V0+V9k{N@#m7gc)eJ5*NL`L3>*$X>UTZvN)E7!ui`YNVrqzF0-G69Qi9u|tb0}*Ty|7!iajab=nP!ugW>6og}_WqAT&nu3;(#(r`E&9A&{PvL2{WoGt69pDtzYBgRx<R{xb*&5djY$?aZxcN048P3=B*0^h#Mn(i$-txy>vjx+exZ@Gpv%qGegvI*;v4@;?s*uYp&<H$m0o{jn!i0wkR_P@W=Oz&5b4fB%O4Yd*bVd@l^?P$~L=<+t*V;{(C=Oo#H0CUv|}qG0oFKV-u%_6ecRva7vZ&3`9VgLG=OS&PnT-`$PE`0Pi6<T^h4&@LKbC~TmF4FNGZ^B_aQDUU_1W4Mkqd?13cb~s7uQrihx^bwT=5XP$|`tv!RGcRGti`|wY6&EGqEJ4SDGist5N7B$V=J5VL6r?b4=+x!pP@k+v3pu%V=2)GN^Smb((Pc+6_@;LrM`}eYV5jekYj9KNU*tM~!`v>jN}!E(H@y?|o#lgh+2oCpXvC>1Ed)NpDMBGT$=GCE62tZdAWzKSFof%T_JV><6tSh27f4<9sCaasFXE(TUl&|Hd4S{AuHAiNp^(Ox8!buaMNP+WvyDen^)r7=2+9pg%-L{q?VQrm3%J>A<|Gf!<LA?9)5&EgxvaY<b)ZT#B0pT~71y|(U8>RTOq!;$a@6en>>e!}nmc4)N|A*8aA|S`OZ1(U6LtFwdoGTYxtw_5oY;&oUU5^%BA(?wWegmGy1{F7WUFris4YlP2)mHu|2wDVV#_j!WojXZ=W%Ln6<aS%0mf1Y?j*dobVox!ZCVH=^4AyZ=6mD@JNI<(fhaEm6dM*GC}61pj{aQE3M*vMnCFPh$$wndFFbJW^Y^($f`}14H10Wy1*#o%J_aOaR5vXs*o<c>;YjIUO-p1H2Lq)r2V1=ZLpMkeJ6{(C`<TpnhT6(qyjmoUvi0h^f(|)L+f9IjSK`|uhOsbAI_Bf=2j*bJdp$0w+$%`|&PgN%#>PVsTNdy^+m`=h6uR6u8=C#gWT4Fv6ifC7fD(YNpRMC;qwc$obx0&iykUq^hVjcl!xfG{gSl@u+>1z$7QqQ%xDP{!hOCo(dOkXuq!RTO69N8;W^3m%$8}KJoL%>~?Bx-?0<+YV`ia8z$56`rxbYL%IB&zxk{Q^Ex-}{XJ_&&izTH&)t)PTn<qbRxRWGgnZ@0(*>7Mm^fmGZbxzd(_hfOnW1lsdd*mEIV@7?|#m3i@JuqiYYJMbf1NmEZQEPY=sg%eycwzyQp;#X9CR_tcvHdP6y6D@7yy&{p)Y`>HHUSRN1BuD4_RDn@FC%%o7BbONlE^F;+y+IOKs`?q`W(V<V{C<OkUYJn{pbna5N9JI5c~F-Th9b%jMS-T)T}6<4x}p4&uLL#AXqw86;9b;(hGG)M(>o}=gdKQv>brsE3~_{kDCqe?j^Yq{V7svpy!gQyGMLHcthFq%&x8RYG33xKJq$r4LS^Aq%oZ(|MpByMkiMS@<0HMK*L$jvba*VQ4Y?Y6P2D|(!sX-H4AV>9^u;9Xn$?BL-bcp7`-&o{b`t~Z8b-RT7>PI`8#QxVju9&bXd+sLJGi`shafe`2EG+>*9;V?{Vv+l(!d`C$OXVwc2%A^^;qB5T)tDZN#c&^7|__Y*~E)Pnz{xA;I*Z@pKCdgDRRdpuz%XasP-e;8Z)2cNdtRYc!N4=x){^?8WHSnS5lz}=d1nSlg9G42pqjC6+sQ;8Sq_h2PY94X79zCe8Wd@{tLoO6c`+5pVe)o2x8*GDS*=p3i`p3BC>Nuls!#+$CqP5F%n5sc&Yjy*+|=C5;JryCJo19Ej_dq>q#@}Bw*a5$(WI7{Q_e}t5#F~&<yvSMA75xBQqQC!DM@B8+i=nr_xw)nyM%o4Be=SMPBn{DXLnEC531LzV#tb0Z!OMG=5(o-{R?&ti0g*OELelJCE9e(r6!J{HnU`ZrCC5b*k01J_ND=vP(@LGQ=*%f8=okNHvQAt=k*5Yc@*}NeM724<KFpB-+8y!OxoSodpN9ND4ASb9*+Be3T;jGrF3J!Hy%%Iz&SkP~!5%ue;)}Dn(_gNr6fDPk^c#*5xrRV`PDiiOVALYH^yyt#J-sBU}s*_~F#{&pqPR`U$O`Z>b|~oZK`v{1wUTo%e)0ZycS;*%{f$LvPHvIX(hVI{<a(CPkx9p<7=_CP^%yauB}bu@eNzXde6un8+gKLQZW2((a0Mz;l!jdGX$`ctYT!huKDYz{gBqyD5<kbUkGnj>!$gRws4fz)9iWN(4m5zd$Zz4$wcr34M#Y$S}7YWebkg`~+2s`)u*0Ri6X^9u;I*!Cid2RX!<kfkgWP^^GnfvRY19f+<DsdaD2&z7tIT*eVZ+nkKqY0C~Rix$j17(R~3%K~_QFtNifCyu%#sBu*<rFsam-gkV`<;2-1|fc+=0OCIJT;B$Cfe9{d%!15{3;zu7~->s`^?w?Xgi2_^l`yphY&rK>}oiiaI;7-dyg!cL_AB-yd1>&EioD$8kb{)#}RSqi)a+=mpFy2kZ9NTxiT;>=dNCUg3NIVV}ECO!8@ZitjHVqf$;dO<HAsvH3q6M)HI)Za5{B=G=qbMe<SG>eO?@%MLAO$Zr+>svyQfwGyIN!MZB3u%kz>Vd$KA(QUWf4>&8zj~9I0n8Ts^IeL-CY<ze)6u;4Fr^uPj;F}^&!C?)haDWLdJs)vm-<b8a+rRDsJ?_jPIQF?RIorfT_J;E+Hm=QPiXhf|&_GW5t5OxEi{Sg?`;|YIKDRFw3)s+f108-QTcpUvZG_FI^Rmx18Z45;ikw4!>(dE%#be8)%2G<X1H^!^+z9N6}3L*lNUFg9J|7R_NX|ON<CRY>+U~0t_|3cV1bKi0W{o{b^bN@aG{hnF^i1L)NvM;63e8i45A2=UvQCra)wbcs~;DO;UTnY|5*HDzSL>vaEBM;a5y=#@ap&g?pvl5#N3bPOh<}Es<G5>3QQBl54LAK99(rgKNya(I}^R5>j1Yf`Efy*4aF~|88ioq(5BwChLq$RwbdR0$nIY6MauAaGH4V%!nR>0QgcH>_h0K=vOe9`|LOLVkXE@-_ojgClJab8GY^(%uDI_;~GuCW9iaWW04$_V&8x@*t-dz%<lxO=)q5QjV@is8y3n=v<H$s%W)+4U4y`nlPRJIq}ORk{)Fvf^ny#O1S^`~YnU4Dv$quMTF#vP3|*G?%<o;L02g<|jfuE`bv|gBEa*KP_DY!90Gs#r3k~w7!==S8*+lgt#yJ3ER?b1PQ#8W!twa!Ef3&tCV?|bQE-KvCeywR2g|W(1suR{)MNI%rGX8HJt%dFptZ3O~=8&Z|l!P>61IdswIYHxoqAp9NI76gK=NHy6LOzm<_6~ULAyK;g%?mzznF&ZqpQ7U_>iXlBY^A`ZOZk9%;DXRaqHbxx9*bd~VR_sGu0|JQ<a#4VDBuQ#MRm-C0DVjusbC6ZbRO{|FXJ3tFKp!-!RYa%l?PalP6x`yrI7=YiEbP-({8ydeamsNOr^g9Li*HAT{B<wBff%v8WN+2k1D&edOB&JVRNzYi-=@UHf%30%QSPG?Oh4|A|&S*w<Y{k#*Ph=5C{S@!tG!f@|Z_LC>w!ra{#o2&Rt!2=lduy)5+PIO$wPJ6wMR#ZXztEBp)M(Rc!K|LL0dIO8{|ij*C~`a}bb>5J%hxO~1=Rl@s8kUCFL$YvFT2LYchLf-V3!-4ZgzKvG_Z0WFK}x(k7WWDa(F4c_<5K)|-WF$fRArQq?;&=i1mY4v9rP>alv{#D*;>0H+*-1tx_vrQHuACfu&@Wf)h;=d-hScClp*?eDj2mfI=@v61vxP6Pi2?Vfm4MHZ5A{99Rryg-bIH$QhUTKW@qjcp%nhjST7g4xuJ9(e-(IbMgP!@1YQU~hU(}HN)oS*|UnHMHc#d~0A1TwI~xR%DcR4f#DY(6L!uJWzYr|6{pfvt8%o3=IE4E#*Lpz?BA4%t^2$N{tb*FlP?7=aayetjL<*c^;T5cT6uC<r%p6_B4?yoFCrS&zk^QZ$u^MDg8FG0)HHYg|q%P}pvcfSaX22-`|amFD&Kt&4~Y(%uG7^@zs9{ErZxH@F+%rB2wq0nzJtB~DabkQ|rMa)&&DP6BoI#MQFGjH2R%Dq!q3KS<X}_nvKTmIs%zFAd57p)_iE4g?JnOIsdkvMT#QteIcBO|K*x26R{LCj`67D1~(ZbdYX0xCz)AULb#h*cUc^Cj`aLRV*F)WpSF$C<y}p?F!h}iS@LYo63+-PD~e7z=b5~B`F(UiM~P3U#R7$Q|xK-h%w`NqrNw)1f-GBsVAX5e6AyMMs|#2Ila|o>g4$hMv<9ZvI8ny(<`IbD04x3gP_X^>j=g%S$~+OY}-*gr5BA*arlao4H?&m^9Yysp_IT)y6TVs$_LU-S<I4wf?8Tc1U1C?*$)A!B+C^7Yp9&x@D^9YCBf^>Igo(F!*Q@kg)>a`75Jd98HA((QvB#wXh15P6&b&q>e5Pe7t1v0JVCWVkq|<+0;(R0xuIOZOMAY-r8JqK);od{t`GJ%H+n4zG<<mF!+<DTc>ApA$;hZcQJ!1Bzo;OMiBWZ`y62QjF~2>TJcj7<E3&T^+w%gP0Pk=4j6PoiszDgK<3<-fHW7PfS6g)$d59;(G4}C|KSi!*3WkhZxZ)XK3}<G6I+u@kSR2%2g8q<vJ6b<;(W*gC9Dp_JGG_g;UYOq?vmwPO<m;)CPPg{$*l%mQD~7m0-WD7dbz|Y<ewN39u9m#v=~X1cdWF@!5yqvnF=4BTVLA@eI2P17Bycf0q-L{A6wu4<1@?I)GcP<%$epiDdL~=<V5%QsHk$u^H`mBzzUsFzlDX%<y{4`+IfVDG6^NwCOC=1o=F_``zGrH-8J#jodR}o%q^YTtGbe66dWmwYu?>_b2h#~vX#n5@M(b-MR*GnyC!sAUVpYT*Iz#lgltT>1W2O^5rkOJVFZAAbh!zcy9q0qIq5!c?E^siv!^(C1P=RiFpdm!thdeBy%U?N*M7^2E4vf!23rlkP=9OM}WoOq@=57|&nF-5a#6nal^Os5iy$$5(vtyE$sd;dtXY3oj;OKTT8~(VbCJMTg&Oe*sR+}~|NfOf;=@%<D&kQo5p1=nyvjp5LHXSA7@|b+nB28U3(6+!{#51C$zLDECN}%@*M=AIe&NiS04F^7een0u;2XRQIaIDY-IZW%U*a+e&6e-F#l7LYogGnLwH}I;92AY|EoH;PBUMr19n~6`s_BRauO(PWJAGOM>A>4B`VX6c8Xdh;37bho2Uaq+5Cc{AisUGF5TLMV@Cw?W<AJcK)kc(u9udkI0iK|9m^A?*RnM;qJnVEE%W9@()c=mx{z$wdS#Bm=~#4G@XvG-oEBTxVu;+A&d0gtD9IH+HQZlmC1j~>G+MBHkHgAs!Ww@P+<^n`_~Y%C=Fzuo?pHD4D-UY#ZCg4tUV=t;G=v;YcVwaJ^f>PGjElgLq(6=z_*4w{y5r3_&7o<rb1(0jpkJLN?KtKPlpo|vwv;kJBus;7VsPQz0)DL^vS>6c|WCj>9-+uHuZ^PuT)kK=e5Lf)L;>iU@Au{sgMr@kckx2k{UV>9oSsf_$Ij5m`jio<b|iA(wdcH?|Sz+o<8Lvs%?Oax-K>^7{_O_Z2<Q^01oB1~jN(3LG^{9UDi!-O;ge^;%O2>$o`=@F86Uqyos0dlMaludQu4!(+v_Y91|^#wNXNpL(anC=Z=^c(K40Pq4YMyTKWUZGjYE>s}AxAtlCU68T6n?kSQS~73q<x2jcOjoZ#XQIFmErR<iuJ*}ScW!S@LfX4NJlh*umQG*xhRvkfYqp@51e5KwH|yPRyfkl{dG_{7U+onKq8D`;?|nU;o-x_z+?AhkYPM-vXlYRmGmr0n$>qQ-?0?-Ck|y7CF()Av6j%Go^J$`(MNA~5!ViejJC={rOOXic8Z8Y;V+<j(iMFOdD$kks_WzHHZ#~TXRTkSNTC4;kC~(!5XHO5*lH2T+6ht_y^2!zBIks<7=IC@i$qbdzHUIV!!ozb)4E$g`Um?Azpq;M{N6a`44;rDttz%dEBR6zrQ*U15WE>8$|Js0)|A3MVq*l;}iecy@v7$qiSs|cpw-~|8BJEe?v7LQ({!}VB9d#>ITQNshZAA`DiE4dA_V0YF*N)hDlij6u-OD8(5b@C>{^rh~ih_{A$?~DRh`nYG%f2w3y{vRXrGX3Z_q97%OA-z+gsLv`0=(#7S=^dqyO|TNsQ4QNbdCRq?!I$rb`ej(_Y2_!<LsY#8xBr_eTth7j9Y|?#(-$X>F>29@TYL4zAd=ekT}mi!1uMdJ@K2nk%e~U+Mm{(b^rr+aO?#J@%WZ_g~=d@X&OpR<@2ArutpDp9=td)p#i%tLSRj)l}&-~$}i6^&zVGJY{UrAoqPsscl4rx3ShP?>c^m8)FupnWM(|VJRi*_oQB5T^b4oGI=dOF+Rl%#NJx3VdM26N=c3~$#1o4Bm5CN&Ge;z&5sz)XS>RmkJD!ck^UL%}^U>g?()yIN*{$sO26CgxMvGjM&rRoZ6nSzG%C{ES9QMdan}4~PlSXH^T0J4kqLzzE>}0SANvgV(cs;Ux&RYZ-MOuK1I?v`=fSM`jW1~-ZkmkQ0qb+RfN2Ufvkp5;RvEXYT31z`%30uDe|G_V$Ri4EU`f~d=&ot0zLl}8c8SYbD%#;dcWn^t7TZF1xJMcbC17b!!0HGyiK2z~89hWqciS0iT0T@pVbEL6DIAN+L7mQ#@R$peo^$d$<1U>OdRR3O@*K@e_7x6QgbpRF{J7m=88ElaOk6XVUL!rO2;_;;Z(d`wr_WPXP6QM(kjSN{Y)`K{If*aLRrG}~D=Up)dKlk(!0qF+$%S%ShFM}i|Zg6cc=x~=xcTcbeB1QL{ttdPgsqEm#OY)^YDW^Iw?B^Xl#bgojv)OXwq0=LitG8w@xo@@<tX_UiQtlH{^)Ww}a3)L~u~0DvbtF#&&{r{?tha&qLaD0%_7k=SYYXL>uap&nLbFmx!@yc3z7;ya-6OIwm~~|c_8Ifwkmss;c@Dq&+PHWD;<8q5X=xAQZa*y>CK_l2>}jr1jQSmB9#Et7HaWoe<8)}l6ctSfl->qHJRsJ&fL`&Fx^nwR1Xd)B#S5(@UfX7aj3{wU2)*062tYwj-WFw>(bk6x7Ze*FXwl{X??M{9s1JMl|Df%rsa&woZInEt`8pDSMjE+V1ubzy6_>e067x5NiChr){EYM!$P?#hw$Ks`_YQ>*u~kg@hWYz9A}1wXyv9~elGMQ?j^?aTe2Vx*?&wg9W<5#ShkcLt+_`0y|23FNI_=q1gsm}|Q!=P;Uii!t*UKk^M+1yTXGql?ES6g_ITYB3*E|b}4^<<k@YgP><Z<qrfFF`zCk{spxrO2{Ml1@n7nf<d;3POB&XurY9bS8wCNBiYF$sV2e;{m<Eh@-d^8xJ}7f+%014_gtfYNX+a91?Prg!xNe-6>e!aZKH;+4*LC#b}_1Np^z>tcoUMx=0mb2ri(_Krw;qrV|4G*o&M?{J5-laZ21J^{^oD(xqGmLf+0J<gtF(IbTC>zM$ku?F4BH(WW{GW4sNE~-%|XR3uwe1q1#Hb|Hp$uGGP05nrnLUQ&Ji7xl_?|(`h=zp?kZbv5ioaNubZ!%@cFST+_6)QWwVOp^(_21}Vv7B86JaXV3=6Yd^khiQ};kw>DMac)3EzNpE$`lxg?8vq8f#0SktTvX^ZHIm77H?Pr+Ss}Hp%LU$tqSHq8PH_2vQl^^AuxrV-gAiXJA`?j(OiMsiOO{#qy#g|qmT$AJg6jYravIOm??}W_^cZy)VDBU06#;gl1yuTXap)uS^l?FPxbRacmNBxaA4cnKg@EFDs|;!i5pPnWaO{s7uDSdlN1AbO|+ROW0MnhU|$fhN=~u6_J*+jva&aMBSULRoDJT1d8Mw5<v`M`woAMWOjCW{h^G@Y8(cC&APIuG=Yx+mg4zDL^loZ_7YC34$qgvDMo|9{{{(z(UfbYzPci)@&Bi*Z>eHZ-kQIO=f)vetGn-@vyr1kDL<@P!G}mB56CMHs`SP`p(iwhMTd2fESR{T(#dCGs*9QvPN7u-gbYL4UN5Zt1NyelQWjONtkTFLHh$>j6D3A#8e>U!si>IohcHV7R91oQY(7MZda!3%b@e=fxRUb^$7*nU0gP*GAfC($L&Nrr}1tCD3k@?ZKd=aUJX7-0SG8Zghe#e6PvlBQ4Gpzq(d5l?&T_tnY!}R_~oSW&7c)EhNhoIifM^)u#0aw(Xry_i08Ke~b=-)xfL1zN-kde?152^pV0xZvsO2|lv)mlRbCR+d)iwCOim6nP3D=39Qg3te7qfNf}AR+7R)MC-Em2IANO#1t#C%=evmdIpjK1RtI7*QU_(%4Ae3+DTLkf1HCLf~N}7qDGfX#Fgo2&BF3N#C6m;E9U#(0*>QVg)EBE4N4Gn{mIB$e~9QFvI2T->nT!|2Qs(mM}t#2QC(sUw8h@j_>cz^4hj{Q-D-Pr9+5#L?9Eo;JQkM4-1%N`AKQBiRtKk*Th;VG+4PFZ{pX^aR<k%%JPf&wE3@t7{F+-W3QOt@027oX2>!$ifJ$89jUG3Y7NSd{<W%%<Cq|ZSm=W?1FC39{+;YlV-!WG?wwt$Y8e1g8(Vqd_C3To7FFD~DjJpAdKHx7w(S2vhf9i6YRf?6tz``IH~VigwN<Mye3O=vVSS(B=#&iq@zM+Bz;cRjC%9dJ&?h%LVDwT>!HQDD(B}>;{mM6tWq0uFT)btDJNq=5gD3Jw`QPb*vHhS=esu^-td9|3Yfd5mKg36{_9Il>eSalGK(0Y{peJ*1f52N?u5Z0*<e#QKB^*7#lTCA2!CE<B9NM>y_^K;y^0AjzAb-gSnSbQ%ztTZLaw7y{opsAcuZMa9-W9U@44KRNLM3aZo+6+qWO4KTL}_Fnol7{!vdwTQ6qdp>u>OS-Y7Lm6GKwHp17!13zw!40=!$dR^LHgPGb}CBd+!cpSQZ}+UCbbA@|ar04$jLsN8+7{R(pmm_oV)a!cVhF_wfztiOM(KG5dD?eqU|8xqZ40$3z~e#?2krq<v^}x`HXn<aVhqqG7Gc5ILt}zGfEP9oc}W;boggCMw3FD`Dw)po3ywzc86Y@xnH*>ds;5Rm#&Ke16-wUod$B|8Ag6edUdXqknhmD_3>i6k}hRjmI*m{duhEd$=hvj+U)O*P>`N9nJ=+950OLhd}Xa)`^GE`1Ri~rBD+X4JX(Bbm{#26N+oH$IwwEe%6|ZF6#}jgaUIjz-0--RuTZo324w2j`uM;Mu2%8KXhnmY5f=nohJ<wK#hn6fz{%I-1B}q)4&rRwI?sMrGpk_cx8MOb_9m^Scdal4vg*Pr)D7`Qxvr9$>)I)n`Zh!j_n0ENNS!b@bO*_&fPi&AJT<8f2n0ArLi?wQ=5e$MZV#Ec8?S|4IbA2TSIv;HpF`*qY`LC+GUt=>P$@%=-2Btw@iBubMNeA4j&NQ^e_S{f*7i4i?Ae$fXD3VkotBaG^)brs=!@rhWKWlW7qe@MCGbDFO`lK>j$FF6eJ>mDIV^GaK@Biy-+mbR;RFtu(LLSrn{eygKGaV6$`)yVivlq$Y8%801kXirbRIxU&<-0=}E~vF0P;q=D9)NJ+OcN0`Mz;)S|+D6VP@hAt$Q;VB?cK>{oFf{|%U1mzpjm+64*(M9kehcCc@#m1z`G#Cs!}o8e+hW)&_&xrjV)!dc)A5Y++Yl6fj{r^SCb;ydJfT6vpQM^uW#ME}`)S%Mjvgb`UJ5w7_C7E~rojl)<t8jz)KC^+5xobLtlZ1-NY<D9OK0H?xCN^H0|)`!a~h}i*RcZi+lNa1vxJV)i9G$4mEE1Aqq#awjvBw*gZqq;OCf{-d((xt^)Og*b6PSF`;+u!$<!grM~$64F}C8}L~_yL{WGep(GKRUS?Q)Hb1C~>KgikI+*ZEgCHIaV^7?4V>DK{BiTMf`-l4sKQDIwtGS99`5B@ef)&RK#20>9`Xwgas}0z@f;w{r^M}Dd$4;*eT<RR{bUss8472C2!G9&CvBtJ8KoF<fZze(61cv1ML8TQf6pgj1?Gp_YDxMEbd?In;cxXUY?Tm!GB;C6bYTuhs;Issvf4eq^?<!bKIi+zC-umq9EX;f30HxYEl@1`_URzmNAjjZCgbV6CdVPmi-@R(dE2@_JDVJ92zN(1afE+a1~H-+0^*S3QD7FPYatOBtBa8V$?Yg#e<SEbie#MZorjNmBST*1p~R*TdQyyZ=o@ZHUHaiaKQrLsXz_b_lSE+mp+<LUF>i39?ziiyfEcsoPW80A^W^dIX^f?JPQ8Kh28g<KoZNo-H$4jI=GNmmGT*q*zD<-`)svdK<h~P!6D(1iX;nqO?kb?!fh~%D>Xknh>DunADL-9&AdS^sA{l(Z9_!X<rq077bGO4o!#y&qe<%krjQ&Nss<6(6dZ|68ijDR)J@iN`X>~7&~Pgqt~;>4=3PgpJ@dtP^$m&UVIYXUhhE!E1Vuk*oP$NmUo&*66_G^jzJkJGmpVKFt*c2H$u$82Q&LuxM3p56la2)}0+l)UW9#9-VJQB0N`TEA-8z+Faqqt1&w1TbZeRs3J`_V@nc60Go)-3Wqad>u$(n_G1LZ1%l~<Fo9q1X)Vmc5u(Nv3o3dy_?GSOEpop<Ip^W0n_^W+w7vS81Yo|l%u(QT)t&Oem~>YnqcP*}{CsqwuJdn)T(tL)bZy06E=t}pfM`yEc6`kHW0s^*8k(*vuQUUhYaqLT1no#(9!ODCROEjne&sa|Tzwo)I#WeW?%cMGt$T9#nABZ8wV;;7JA5Vi=++I0D|N@4KH*xhU3I~a{WDX$6LqAaa;O^HF8)EpRz<AtO3KYC+ntk!lLn?xs;c-N!q5I^RXQzGDEIL1G`pHUO!iuHEijeK^vO{U<D&J<U;?^@ru82m<JaOA9K=nKl@Kp9x_aH3|}0E9bPJZ3EryzJaFYnP2x|H-U*^xJTfwO9J|Po1>bk@{su!rymDLMSAz>O*;R^sv>SY(nc@i8^eQa<E)eyK*m75=x2z-9@(g=tZOJN~&o^{U6T*rYH1NuvP;b2;1Y2APd5k>&;ye(h~&;HWBaT8BcIq?TL2D;7iqHqtZPB)yBZ>^Am&grmBRy0>x{sa|TpC(g`#J<rpj1hn>$KBmD~Yh@RA;<!Hk4CZKM$W0bL=HeIELjT_IgTl2%*v|Y>~t{m@vSP@_)rG{99vlRP;K{-SdxOmxPLb@_wmy!1=vPIX4DB6RD0&)DB1YCY2YqPY$CD>nFoyv6pH9n7s?ekK@01mVmo|`FwW;Zv!PmIiQzfdOxj`z4c%N27(*51xNqa{fLgn=Db$y5m*Yi`K5<9v*SXy`l|iT#dKS0kvI1;#OG3~BxUl_{B^2kKo`{_RTC2OI@Us6bom*wQSQ16-8Du-zXH0Sl9J9==lWI0_f(Q0H1@)ENZ<jO)+J$@}wj%0NvGuFgn2_ziJ~($zV=Uk_9m0|x8gpcuk-_&M$0a5MWi7Tg;Hj_YsrmW`8WOgnQFlGR?3GLpgT3;+I&1$%s(N@AE>I|JuVY8@~YsQ(SRa6O{C`iX$?(&BwN<0Q+3Jmf+|R_&An{w5uP%j1x}ruHOD6%!*qDunD7&bez!-YC}1*1Cu?)OnM<jJ*$sWH5{#h$L;4TR3<ygJ?fY0c!=zmyp1qFcD#DMS=)0u+hb~2K_=Y=Si)e=PO`Bi7AuXG8agQnD-j+hdGXo;1)8;kA;a#6BF<wRzze9nt|EclBc9+#r@GxMc7H<82O5YCL=w6m{%0~w&>^-ogmH@Hj+h&hPpfUrie5@nywX93+~h0XZ|w5eWOlPzNRor<UAxYbAsh-lHmVajsNd=x!_*sYn=WbI^4L#2wGBT+vv$A$O)EsPF5Bh9^FYD3*8*J%{L2>lSAVY(JbV%2?Kd-E|iE-{)jBE*LAF9?+=O4Ss1+Wp71y}b-dxuLuec-eyYTZ$eJGwT^BzQo8%{I>lw^wy@EUoLO$0kDxJ-cUESC=LQt4yrMC^EtzUf-Uv|S5%=6kpn8uia_WtfEyq_74gu(_s3!X0R6KtTkKQuOTK*)O^CfL<w>mXNPmlZ5$V{2<Njfy52M)LXE!`1j#Hk?!O;e#{5SE|6cp4YOUGWaS(LuMI+JxW&?LePw0%iPMPiv3J8l|wRrI)_p^I?4^MulO^jT|?u;-USG;+zvAE;4i=92cK>xfuapyCgsfNo8Y;lhPva$g-zbq|6{)Kg6nS}lb4d+jD^jSY&++!1mvN$oK`4WY<9m+=*h(D*8KDm=2fwCWHeObMswyAk0OLIuR296r-!dM23tCte8KRbPpJYs;D1{4M%!Sxz?7+b1qm&Cbc;Y}3nScqR*Q2`GE$5$DuC8JFtUp<p5<mBYh-T<alP)5a0j|I{N-pD3^(umzbU7IEfutl*vB*mZ~sFevZIzIsd@bb?Agm<K92Q_nW7{C>i=X1k~mZFi0_UTCE6N8@lnfxuc4GF-gKUmsPLCD?&`wY;}QIdq&}O70pfLmx0VI{^JZkfIW677ZkZPl^1%qgOlkIru^<Ob=YjwDSJ>{q^>a60V7pG^P`2#wY4atFfgseRTu{O2^nAoF58L#b@0@%iBZE8?JDEPi0U9&kX!DeL$cdbu>wA35A79SKHWn4#L(+Bu2X~eU9Z_)^?6QYFo-fhA&<Uk&wV()A0_^HVlx!4x=XsSX7P*1;MpTKXyc~_l69N>SXEd;jrHHa1eX%2ji@vEK?nYOt%KnJyKD$>40tOb~@uh-t>2*^hTa5$|dEjo!qkSf*!di2r5QW6z!&OU{I8l@WL35xA^w&^Ka$#%zZK0h3o3RWGu}LC)J)^%0>NI=y*!7`&H~9P~iaGUpRQpqoK=^k;kZF1d2M)}!kkc|pAbaVXu3oPdUngXKA2V7|!qOrECu&w@mrS{Z7<?WSu^AlKuLoHKXY4<OV#6|%r(4S=kTM!)3P}RWkZM$8)1%5n#UqvbkhN%sc3}qj%QYJe51vJ1C&dC`8{%;}(kWzUf{}3ulnP$sTL?nFQthV&@H3WO#H8=Bu@iDL35G{P1kp(d08#C?6FH_)zP{injCer&B!|aE$u_ib_&>JJJRxY3^pD0mHlB7!63m*+3-nf?%YgT98`<$}zANBIK#e03f%%`75Eum-%Qk6>u9A6W4@Y*W1VIxn*FlgQK~q2}!1BZCCuaDCI?Xv3jqZhw&GNa8A}Bi45E;ppqQj9xK@!5pyT#l;EsW{Dy#TG~>IVs}XJ%K@q+%}>bgsMMeh|SsEsN~NfMvD?_&W$kK^@&f;QIRCGyyZ`b#rUprUH3)mG|jrcH1Eo>BIZ-2bFSi7>Igf&x}ryH+0{HdW_&uUr`$XKaukwCG;ZMJPt+uNgnLb185f*8MA%Ey&C6*dYAZG%{!)<L`<H=FgW9LTpP-`VaHV<h$;5u;tpU7m8{^9;w1+DFhJLmS?&rK8(=zYQ472bm&KO7Ub|=?dfT!fbil9l5(n|$2@v#CR2ivxQy~<eBBpc}c@89~?J(tKJx9*4d1ciSW!ntUQe^*^8|v2V)xkI-k-uvOT)&56JbfRyG`jwu7ATyH$oAS4VgsaS4IOzs8agzmG7ZdV`?(JB@z54lT@qR$n?X}>#h(e|(@jy3Dc1n&I2Vv8+fIx_mXBfC1b#{kd}2wFgi4Tra&VnU`%*USLkzJ5%ahV;3=1xnl&$pEJFO3rLG^I8*sK0Dkinv>YOXr018K(AmEeScs-VLCCPFV$uxx8*RZ9(2lJ!fc#cSTk>o4fRSlN6)MssZI0`r#*rt?gUoA#eYpr8j@k`cM?&Misg1;GOhnaP|mVl}%G|JaicI6ea{t-?Rj38#qhlO=R>%ZsGLxfg{yuQH`~{UX)0>A;7kk|Z}CH<MBGma{3<GMW}@#2ATcs7G|CML2>V1qP~|SEz?0IR7snLQz)-qrs$$zWzBO-<4a2G72Snq6RK&&%pP%l5*^=DVN2Joz9$8xM%==JC;M!^m8!L-m$Q*oEV5ok;iX+6{XK{31bU9+D}{3fJi<!n%-xW6yRZWO?qS)vktJIIQ7L<s1#%jX;+Asva@GIK$Q7}NHNZU|6l|J^cad;w_zJDmM%31P%*KS2(EJ(a`sds8hu9^W+gkMkd4|bj(Dm(>m8S3)A9548XqP$0sz8WuCE90)-WnVOrjs8h&(>SQUU*~)frHK&i{D;2jp-V5Qv^mQ;2D^vUC-+DZ3F&S?&{n$LP9Kd&~)8U7$Yi-P$~O5{LPvA#BjpCHG5R!Rl)$sg+@af-7feVXF5i8CJaO=-xTEam4{3=mdo^TSen#N$N!aYtQ*25O7lEOtbhp`QmvB)?wTseZ4`>`csO)GQ&SMV%o_IY`4QVogpimflTUwL$X0S=5+3D3Tkgh-kqE0HPbIx?#2&*oMJB5=w7qhVFn0@MKjHmD5zNJ_1RaW^@oUo2*N}0rXe0#17!}clTdcj^U1XPKn+aT^b<f31XF8e%6}ls6iQ6HA3v8>1UfTx277BPCOEt_ovgqQ##-Ehtu0TE`4`_%SP7p<hYhw^T9Nj^Ik1C=(BR7j*~5_~8j$xHHa2t>)|H!3&>bhXU*r_$G_fN9RL)Ku3eTUQWbi3TU+KgRD8TYb0)>USR-gb_M7VD>6tVf*Iz<Qg*<=yV0sMf)EHgRaewGfyG>}Z?6$(ZVbvXb+Z(9&KID`c_ZPQN>(HA!2*<m`m(9-j#r!ILQw3k2_^{^7n0jK!p%j=aj9MN+?U9FC>BO*rBX>^Gli{WQ{lwTO3QZI?gH2Bidm~v8$t*&t#an4<_hJ<-%tXBG#B3|OKy-LyWr~^Ch4D{!t4xmZeGR;GQHMGmgKEjim%DfiVmM>5eU~ZY_HNVrBE>pzdSUZz2aMd{LqtI}6LT*D{bXxcj&RnjQd?FE2FIV{idQo<~R;~(~XtD{sUvhlsE|&{v_*YMP1J?1VzHi>R<6^cPXz)meYe>y6zzdbi&SRvU8KjT9N_D;@!9PYY((o1wdg(PRh&M`2KkqqnD?ua({g5jkbTTDW2f#vN;JJwu3M+y)QOxl~@4Uc9#q!`gj!hhi`R<G>zBZ6D#REhbW}?xWFxMlXNi{q-$1{2vy1%#Fm-J(w+U8|C6M&<_8fKkyk!!>U+%V;+s2mD#VIda#nm7Pv<}j$h(JSJP>02c3tzHID`CR`5)H%C7=%h@OWYW<LWkwWlahlE@kO}olk!+;dUO%)1)(4@UDS1jh#aro@6@V255mxovGYvee23M{kQFmO$!Ei(Q;C_>)5E#qJr)IKi9oq>fq)0obL7o0|MRUSH7QGS;+Qghw2uZoq()kh#<7x#qT|1;j>*@v}yeL3Y1HflAMUc%h-`!J`b^aF&Nr1ShvqKaD3$lK6{1cJm12Pjh2-JWbv3qn@Y-1{y@k}F!u-Xs&W((!@0H2fvI4y(ZL)AXC`(1hn$YSPY1MK*VtYn9Pl;mzsh>5f5{2Q+E9z{vZll*RV-3E5Oa#b>j9`&iQ8yHlui-D=z3$!0mJC?v;WJ@nlMR;pg@>-ia4XdfNDuJNmN*z<C+$#rRWZn(-*)~*aEPvlf=e8~X`Dq*|k6|qb-dc6U)SHicU_4OsfebNBiSe2Lfph5nrDTh=%grmn*&}nFhlwu{fN>|sUj1x`qB$!(u>uCQKX<g8<%qu!!m$=2F8ntMa#B+vqc7tuHyaK{{Y3~6i^|^`G*CSfw<sU~Ix(Db#>~+7wHhvg4Zt}TMzzh!K%caXA-bl$#b25w{suG?zeccF1olX%*ENbPgZ6CrG~%hbHy`ki6qk7K*SoZX!Lu`AN@kAE0pL#{%2-7Bd<k{tp<;j^u6wDua^7v2N`e)dY#R*EcnarC?vv${F2&b7ne>Y{dReVwXltnxb9>R;CWh}!;fV1Zis)44B{Mkg8eQvzG&8J`)9&)Vq#>>EMUKxJ9U09C)&5de9JPl>4c<duC0GBEQWqWZ5JYN2iA$US56tSuBjXPfnJ`C5qiFsaCdraM1MsouF}#YM{2$seX~Cf|KOX<8T+-sBFQUuS{Po{jILxaaXt&7cMoX)!PIWFDnDi1g0CtjkNM~^F&O79{j`PyTocDr0P8e^S=$bUg%eGV~gLnkaU>}ZWZv@7X@T86-j~xvv>}o%wF2A^8e6N})1E6@7Lvf{OXRWx6c(BGk=C11w!#3r!n29_wi|S0ZdP6MBDzE;*-9(Rgq9zL(i^Z_wY$nUMllSI&iy2H1<n92Z{pG-H0tYG#!gooEuETP8hEVxhz{+PsG8L~#%u{Ax@rrNaV!s$w3Xult9s=#F5iK~u;3+}HasnhAhLD)S?E^&>PN|JTt;39#pw^pZ4Le!*DI31TN9KwI+-0OUKdDp?`y3no?Qm3^oN_YOQ;n)DIa5TstKWCg2dsk(RgUZf8F{)G*u`yT^ZlG92oTDB`okkc%Oau_h`#T**z=Z>HLJJmv}U4WP2anbb4$NnwMy+Sk6KfV!RrMdr0zOmUe}oeKG1s~cLiEV=`|q{fk@orDh5EbyrFn14z7a~`HS2AQ^6`GTZuK55S@E_<XaM06FqJDAxDh_J6}y<B#ML@iXQbvdXIZsHYTLX>&Q78X#v+hQgf@U85rYLQhIbK=0Rzpp2SX_nJbfey|@T?w`Ti#&>cC?e$XF=fbhmIt3#5&DZPcOB_*(Mt==ym0>~HgGBvo%?jy(g9uv!9Fd>A|=bupl>vTy)(~a7yA4|~jSLE0(taA<piiUqP+(pwR#3@JRm=~)Ks-hFRD5*<?a&Av}_Ce1$py!O`LiCJ`Tp6+O@O|q$fFQT|o+H@@(#6kD6r)xs&Pu3h!dQLj$g4om!m4G0N&z1)0bSyk7}tl0b(egvlU+g$ZHbq&YJ|T?ea36U@G?k!wk0~0U;#D{0BW#hvLJ)%C3#r7a$7Y22Z&ff%-60$MspL^KawlfrrvRHX*@Us2H!`VrltLFfzHMQtJ&I_g`0gA3GT(KwtVkD3mgwR@2KL~I;ZfI^LDi5`TH+Bng*S`#EsU1U~ljUwg%F|@Gw2U0LiNiNR*SuIWo$*_ay6QLo1gw;zUP1k^ZK>i*Q@hGf)-dI7+QyA;CDP?$(^d3zxAjTdD1j?5Hb(JVuENK||T=1U;&Y1$T--u1(P2gJcVcjd69wW7;UxN1i}hABd7zRSsQ_FLUPxIIYm3YI5s@d3G#7UMR-aEm;_LDke}e!G9XqbQi3z)&JK*PQ2DP5%<-|ObkxsNtv=pv+%g9=XYxqYnYPJHQgnnAN?M(G+@~}bEr-iU!QIXF6r`;gP!&(4RKF+%FQ;dYzb`j6<!RQeCAiTV)FPCtj`rdUoW*IMi`KmU4;+_^9M>bxKy-&(EZ%RyN827PWJ~|t_CqGk&VS0l<A1<m)X}Vphg~A{+4C<)8UWn;7c7CQQofu<?}+8i01=p<MPdkdM_OBaQPU-sm!VbAZkgY%1Nm6<B4Ow1_U`zc+?j6x0g+r`(qQyJtYa6IeWm@ADE}c%`<Xq&xK@S1mFp)tDzz%EXxwDeZ039=RT@n;cOQeoHem~sMVgqN5fL&!@*{z(mFp(r$2hV?3g$kb>sm$*h7nBz}WxEROYId(>a0v$lgJM;sSuh<K56{V^l_ZQ<sIb18X_1rQw`|-X}Tg^hN;Vy*`#Ub{ojs401S;QnUCS0ORC2vi9aZv)oqg&AdV3ioZAhqXG(QAR~mAb%6r3Rw2!GCCN070flEA=?JES1x=D<j{XZ=36S_gs7-uFWJ70mZT^#<d7v)eS)VA5PUB2DMPY$oLAYJ<qHF4G2Gg}8B&!e?BI&4Qdas8aSoudtczoZ2q6C_rP=&U+K6YyQ*0=<!IkjjSisg<Vp>XF;p<A1tG1l@Zo|1xWx83&c!#)liLV(9b(*foJ_H@+1-OE+XmHaG#Xp7EJ+kuWO_jou5-HIW43CsYwm%Q=mA=C(Vxyu1oytj-*xeS}*HNhHgQL@I#81YK}JSE-g-jhR~;`9JD8d5}X2Rzqv?k_q#6SEyVl#4GWX0Z^j0v75XGMfG^YYq{DvFOW2$QMl3-7F7!@^&l@WitUtAXs#W8?>sFbG`b=#U3{Jt^tES>mQ7VQSJz=+C~I@M~lFxm_4L-@OYe83w2%He&idl={emz_GBc0E=Wpj?5KfQ$cFw+(oHl6AR5~e%yEJ&GINWGLLXH@R8K$2h|RNWI_rzGNB><uXj)SfI>ThBLZxs8^Lp^I(IG=@0Ob4LnZ`}_$niwmV97$>Hek9FBBhwHvh}3N#~P0WK$NJWNEFD0bOfbgyJ%K0Tz&weyKx~AD<Z4Cem``-vgFhp4o!tMykRyt2ol3)-2dMO?AMz)Mp1nyH;MAF8Ym73I;{GLHg(%>rW6;A<oq_;pe%$J_98LY=h&Su3$lSL<<OvaneJ;#(%q?c(p%fd7Ov51Q993<(Pk<HphoTnQr*NL9K{hThw7=BUs3L+IDEB@J2m5HVvF89h$&|5i@(^Qu_viwR!(up;I%oY!&)(y9IEEm73O~8$lzZ0{~tEDC_OgZ^?%XMa<O|saTRgMgcx@d)b$cP>`Qkq?OP_mo6H0%USbte-}HH5!zQ-<9?ae#lsQPUKjg5i*Fs)(!O|Cu(uhK_u3}OOutlI5fFJ&o@8~T7Y14X0{o^EI*k5%d47gStLf8p@2=Js1={$F&k!~!n400xV7*OH{iIi=u4ORRDBj<?dgqH8h+u6$@EKQT`c)6eF_3a3H|ByAz*=``D)h=w2^Ltp9de<o{h!gbr08<6h=qIUTZwVxKnT(1cHx&DVQzq)1Rd^np^+|jH9cv4YXBkP=pd)JGn<HE-T&r~;8lT!>5>`MPSof#<NNyFU`8qr0D;;#UD3P3&-6xwKUp*274h}7^F>F6Y?}9WKY&{q>gR$H0&s<UxFRblDK{6u*4hhET3H|4tM&{SGw__qAkWi45C<!~KV0QqW_y|i}(FFy6kjbirJupT15D<|FIPi^`fd%UY3|`ZDm;OjXs<mz554aFX;4W{5)M`Um#)d0G%pGGUZfk@qrACWSEYEoRBzbPe6e+vb_anYVMNTuDmN3fWh89lYUQ(8US(M#tltxZlVsmDFNBbKqvJ2Vc`S*%UWV@|BbXf!tbaje_2YOgg2*D5&s2}_`40QYZ7Yzw$u8m+FM2wY~0D=QO3xdP&@V2K$q^gNkaVN`rzbb!XQZS6a$%>9>f}Bh|WNp&NqOzsqT7tj%6wtN`%$CXrDG}U5I0i=6=mVHA>cW7pL9lz&IINP8yPsKsHRl=jkB^w1wT(mMJt8oGVN*<lKK@3KPoRbP2Shmjti>j_!{}>RbCT$|#tDz#e|0;_Ld*&TrkOUt$=%0l(LkD*0w((R?a<gR6o<@t9EId8n`0P{oK?O{o9YG{x$l7P*%!DRyWi7p!%m2?HI!&U(<t*%Q#rJJIvriNtkR_=h4?0V_7ayblU}Q<p2^Wpv_1a(;0m=v@6>>vK&m$ieG9HO)s>K;H_uqkCQIwI{6>7XF+sg8R=uL#CU!y!6unC{XdaqmBIhoOSry}o&9KFO9*U6~y5CnuWqS~d_tuK7WhaTHH}?V$|BR^p6Qp5ZheH)VDi#P}u9QK%9y}m?Mqg1o4wPm5Kmq*C-GUZKMnpJMb!805k;Q-zOEyE;1DUAxeH^Jah?FeMkPtOcBEpLOw?$y%Q^nQVIgEk@=auiqyyk5#tR3<{Xqe+sLyWp)VKn9?L#8fk<y5|spw4bkN5VkG@LxDSPMG?_UsojhRXpUdbx9QP(FP=#vOq3MLj!<fVI;!0872%oA|a&f--rpxB=EZXRy6kOUlE1Z5Qi^ettG$xL@RlQ210`ZKB*hs*y3Hy&a!@^X&Xf$7>$+s`&^7%&Aqcgf>x-CjY;rXKB{a}JO(P*RZeJ#09loXg8Rq&h!Zu2>uCAj2fsIgh^T&Dq$dC)#l-#ZN=F)7X0GTwOd&YAO%D!$#HbnfPlVhgSHRU@=vi9>;c}vR0k59bU5AZ49jY=@>$#483Gh5%ZK|D1><NArilrHiq6ij*mDutm<cifwl%(=oDMNbj%HQ;B3f&yV=VE@1rptO6Hwibn7(gHDC>+XY2P8+0N07IkEK*j>>?M<L&D90sbiMU5-cfHX2secjkQB(Z1oG~JNpvSv7X*Z16<Yu)hHsASjP*z4laFxRWAYzAcdN3|2V6Scf-zEp9o8)c=<d8v(=PBL!x@<#{R)x~<+CP)iw<y0C3v%-C1BQzj7=SP=YLHQEdXvYG|gIJYMc=`*)0j4_p3}EjV;PYveY_|J2frIf<==&baU2oP?XRK;a)-9%1hVg@CGQ+O#%>IbUO;0KbB!&yD8u)Nkan1r91MA!<DfrQWprnFkV|w9t4X_U=bo-C>Bo!hm>RMAXo}<Ng&#2S8PLVeX0fSzvNcmb5h59+1a%66a2T&y~@)S8J8PV3=IT2@pvme0Bfk)oU1CbyRg5#1;Da)jOsUFtA0m(%;EBYQZNQd&kP=L@IJWyP+@c{ySsNvHc3J{!A;=*|I&Xb0l@;C0;&T2pg;JN{=X?9?fAYYl}}Rn?#0*CUyRb<Ih2z=2eM2SzG}x#$nexE|Lm$02-Mkjaq7hciPotWt<$8g78vZ{-~mHWCJ&M%rOaj+rL;i^)sBh*p{qp|jE@sHdGJY|_3C7NBXa?|96pWWfiW2{nn90Hh*izaoB|dGy89THea1<ACc`7?{AI%lDZh*U^tsvIvGnK~2ZdFT$!aBIZefM6t&h67xG?jSJaBM9K;Q!sh`<IsTnog?u`=XWH~b9UzXJ#y5eR@7F-1`nQyjHPFJT4PMK-L%T(^dng40pmH67D-Hke>R?VzL)<tkNX3hNxdwPm1dnW`-Os$v`(+P#t)8Qkp;ks|DSo)0_ULrVhZzfgU*Od@GQkoWP%(Cv(n?z`t6U@Uu10Y$y17H`$qWZ`i7?^-<#9~j*0Jk>pC$g+sRUp)ct?7S;f7hNWNm1qi8BCi^eNVHsG{z&Y9gnGM=fG4%_`RfF9i0B>!gCKxnX^IPIRM-c>zSL#&prD|TG#U}}t<7_;XFCbu?uL)XycDIu1C_`H0UaoH5lC@>G&*@vA`*w5IM8=^=brz2G7>M@FY>N;NBz4pRk+hoxZomD;w}ezL5hRyB+-8vcPtRpK130`0fMk(b(Tpuv|HE8E{HZRFjkkNa?}S1KtPNpNO05<S5!!B#eaCEsn$^kM}@>vNKjZ*Dk|6jHA3r<I53~BfYd?6LB)XrEwZ~3v*3{gDFXv_<c?Iqqa@Nn>hMynF>9D59)UU<G^&M~*gAF8j(1XZ64X?qH(2n9qjJZ@oQj1Hg*)8Y4G@3U!Aa=a5DG!b3rrFi*xKP89#$tvIP3sxu{zb->a@FU;;4*0d@KY|NKkM_heWL%3$s`(mRdENiUS3W0xBvZABh2$nwTH26S3bfz@ESa5v}6s*utt}IKtV}X=ACwxx&Gyu1{^1ZxnMzjZSJ;#>C`d@}RP3;)pOR#v-|@wLrDuVcsPYMO20c8g-1=!qN@S=~n)@FE94T&|@rYls7)P`^lLM1*hhI%nwMlKwhia9?=;ZG@yr&U4C8-*ivnuiWHi<YKpa3wQxe{KiVTAnxc{<M6iSl5uyl9uY4E`it<bz5HC9l9s-5jVs3^uBmrU~>mk-gYrx86F121PaGEFD)@GlJK9<JPVCwR-rdLT-M>jRngH=O5q$}cmx2Rk3-OuWsdPlGIL-83sOnU{Ld$Juy9joZQjprYidW(Ame>R(q;LWDvQ|pCI%~(w9tf=}tn5E&*!_vTLJ}=#ju|dPTL0!{Tsmm*B<>6V#6%|s>3KkC{B4A@cf|&R=0v{iA*a+u$?^_#PHQ9TsU6q-mT~bSkb&kUL85Rok=zsNdDkvVC(wF?_mMq`GHzoMoLuWlad})s#eH_l^0^8rEPZ+C*FBzBjcsqh*KRPJ+hO^eoV=yn@bO-4>o^YM={0SeG&i$&hTMV&S|LvvhOEb`6H%W3PLp}2z%jXFzH2o*vko4*PY&e{MEQA(UEp&C_c%M>>%RYa_gy($XQ_}LIZ2p=;#cDJf&2%y6pUKbB&*#(qsA_{d2Vx_${8?Bt7PgGpqpj3jIh8ZTXDHhQiS4A(M2vGR7>JqPVws(tuZCFi`n|%aJ8%*wk-cU^3L_dFAan0)N1|*{-naHg0g2EHppHTz4t)(d7)DyTBn<I@K!gu)0FeL!16&VA(Y5T+b1k21_}<S*rPGXLqz+w-^GQc1l+c|{`SJY$0uaupGEUh(pE`^)KArv3IS5_+2>V@}4pR3rR!EY1a!h&3IVnRIA!=>YLbzb2UPE;(P)x!3u|0$Y9*-(b4NMI*3e~C>t_^rNICaDqtbx(b<^wF94N_?zQz}H-B+28!yBqdsNZpfC)!4B9-S~w^H-5l<ch=6y*m6m@g7+ncwII(WHdW@GKn>6mgh`b&YGV-{g$fhg8mQ~Ev51{@wX#@K2J6a&L73$ak%czz$kx%QqpGnUOI}=cqLV=L>eGf?Qh)(BMI_dPM<xa$JbVI}NHbvBk75OeEMDbM+-pD>AW`k)5Z!-6e9uO#ggoYBsJ3}H9M(9V>Cv%ZjFwH*DzVLm(o_afM8+l}qH;bG5c0f%Szd-}Q!R@{Q{5K93@oT!5bbKs!ojE*2S~T<BGm0h`+eb8FC7mPQe_WH1d4KSz|w^El?z*HF|dl{(AWKgFG3StM*9_~!eY)JMEMY6^^5T}9xLBMM%8*AZaoknZCv;mH<S<dX~OC$^e~SHQV4z9&De6IS40<<3=I;p;7xk?^-s6{0pWDLYmvGiQ9^dHRV{O<y*Z4~HK)$d@^}%89-xZV4Zi3I&F7GRR3^HH*#E*V7nh3~y6{>|k%Zt9Fqx@`=?{CW>Dz=;`bL|j5p#&^1jR#}aUtL?sO|VW!R>_S4IJzmw7W_F>{Gs*5X#=EX6%GNNJ`CKaUlK6YZmkFdwIoueBlBB5*J1s9O9-B2s_e>VXYSXZ_2pp)eRT3db{x%`>Jc5c+SZq_+Bw|kKy~ZYC_mJAPX(b{7llmhg<SLrk{r)%c^Iar+Z-dfC|!#L>TZZ=gYF~Y<Oa?3Fa^cI!IpyvHDpzEqoQrR#l>og^Hc?PVbI|-^Ua7**4SX4ZDH8p&%^PvA`1V#k$4ZP?=Z_FY`ax7-%Wbw4fjg3YpAA!ppg+85LXYKOzrZw#NW%!x?^LGE%!Nd!=d6Jk$pUvPj;bH)xoJtINf$I$Pyv<^Cmo)is;P#%@s5h_axlI&$>Ej{UKne9q0;vB2N1DRt3B2;H6XKK4(_Y=_Vvl(^~o&B#l>Q3-vtC-c2e_w*wLPRXM*jUV5GuT2`?&)HAogndco^(GHCC!35&-1p1(t~vWrio1hP*^=4xl25|;@@I=Zaqu0CT$FN2qLlx1#`f3^LW<<M2<iOj^y8b%*zPEiM=u8&JGOj}56*Y*+duNxq!Y>I@RQe+tKoYpe?Fx^2RNaw&FG?gyY6leVVjpEUQ^N(NaF;)Z0R1I$SE)Q5JHdN;^dmwbm;Ha?^`+=qXb4IlwR(#;p@mXC$pbEdBq9;O<XsB4$k-5<Iz<^^SNvH_2R2tlSD8qumrjbcGYlfD%T~kd^4yJ@Mx;k?o(~~^a1cfW|kI0X6lLS)Ugw`oO*Xz#i;w-Y^f(VwOF;5WGs3=mNiEYk1U;T(Q?M{Up8mGCK)rz5YfWdRIZsyN5b@?3kZ$YMQgaI4s6BWu)rn(!{R{|Z7SW$YULKQs)e<d&f_%<drUY<m^e~z#UPf4*hHwd0~|=p{W3Bh)xOs%s_Z|!;hneNM1^&Eb)sTpRgoUTuj}Tb!mJzE(<!RL8OB_Jw?gJZQOl?%LBlQv#oX>YQLRjcujDKaHG~*KA>QTY&IHB+gq=?FeGiPPA!}hYSiEZtvIS5V!c-?|-EyGe)oCR#$IGbR`WAM}i_^pu#OBzqda8%1X{`VgTmWg8zhK~=;riV2TpaRVn4&JVa{+fOT($zWt0Pl5;Dh0?c1~t-{8+YF0<He21bKR?0RRL51fxIz7#tEw1mb8k7>m<1nwt;w0Z39wPQ^*%m4HMD$sn5H7z&tSzyJ`80HZ+wmNqUmEe&3<5?7^Jg7TA6S>L!JtE1QoaNJ9er^9&|=C%k5s~oz}hWNm}=td4YqufrCv_iD)D?*N!O|Bi%VMUQFcoa|;G)OXauu3Yl%#T{%>mv6tgaDC_@CGn4@W+Eyib<g$cwT2iMe_f!E<I|2@;)kO^0nYHj~h~KoA!gm$1=%%@#^D+?EXBXN1G1+k>3nMbn{<nII<-v$&DCIZYo$9h9S|aYls)O-K*nQU-?w`G@(5S%CN_;P$?X^O}C<Z))1&5FQI%(GMyo$8AO1}l8qgRIn9&_loi6Uut2Msoqk>k17Tr7J4f7rN(_O?2=Qoa=<|k@cxOzjx-xBoYPWTca>A8Q-AN!%E!&WD@c@PAvI1icUZeS1r-w%7s&T}G`BK0oqm+zK!J^~v$uBVK6QPSDn!I3~g#@cLSJfUpwThW6#RL#IBITOcQ2kJY>BUQ_8dTaC=46W^Q;P8gaTB(3KqlL@dpL&qL)qq|>L$0~o{y1u8yXF-9j8?{F*+$FzAoHepYHQ=!BuBU9@-OWDuoFyF$wOvp@p>rs5;*p2AiWi4V^j)v)Yx4P<nb*gEH}H^#h{%sWP@MSTZmH7CoC}7iCR1`0M|>ZmgNch`S>*$IF}-CPf_qKzrJXi&C&aC0`P6QD-%Dyp1q&+yY4&L#%Vi4cD#}@I;QEee*zCtUd%+HaT;;T62It&9zy|(jNTYxSdnJg-8^PsZML7-%0xThIxTH0CAnu!kB6^DD`<(?UCBgvE1N1+qRWF{L?OQ12Fl3`CO%7Ea>|n3W8ML>|Wzj;Fy-1#fH2M20jCJCp5kByW+Lfeh>&N-{=sN|3|L7Z$2g7`rZ*O09<7-P+<SAk&ymTvg+rOV;Vqs3a<v}su*qnQ4w3KEw65rXl}}x)-)sL<Q%iOar6T~PoB)Yb}(9;V)Q{G(uV=Y1jG3k?ULN_TEB1py%<(ugbx529Y>{PX3STxedV9`raT$)ZWm$@4HJ*j1r!1Dggp<kHuLI*lNY-nsw5&ctCeO4ePnoS*zbs+<@^xOCYigacdCb?Hh5`3krf7Q@Z$RS<rlyNKw?*sPXt0*{=~jo>Px(Z*o3Sjo8M;-MiE`FQ<65xzK1<-uCR4wumHno0ZAX7$Ee~P?E9oOptQFCCqw#_xERdXv8lv{VY5A_Wuc4vK9mn!nS-7`ef^eHniNwBYM?}_7SD;k!;+t(&bt`*5I=$kLtm;$h`xVp&v;Wr68iPR0pmY`-La2^^C6(KVUt+NMb{g&gfZ5*!IkMo8sdNDf5-t+z@RMwPmF>$zLzocX;c3=eoD;mIT@3DU@jUv1*K2XOUSE*X4JN*E?uB8m~JC_*(g~)O@k5MRal;&MBOmC&=6*6cER11w=VBt)X>cRyn&;@J+G!L1Rp3gO!MKnb~Y3z*XN{J+=hQH(tMUiK_UQ95^172%qr`g79L9=_8V|9;kNNDLuIrT>nW*A+YkhH%9NidgS^RzFN(^d0Iw0wSOz9{U9HuxuhMExhAk<&w^B}oShO;3hR>(!o;~^6R0}NsHhn(heq5wFCZg(9)m8^ou|_>hYw*n!3Sk*I@<eq4Jye0`XC^~(#48rO%WkYW3Qt&FSk|$!PBNv5rcqKh>TjXFGQgw@{7g<tZ8RY2a^S(nb-Wj(CIAw#5Dobxo@7EOsaYY@V+tVk_N)(2J`yUhvjY>o8eF{~5UR#hh4CT(>K5}VP`DukQZ#~-nU95dOqmm8ua%|VH9DrUzIY7t6g9;{mlc>`?f-zmD#w0%WH}zBsH^HrZ&prLzbDh#?$we`t_x;i=8&f_?wCU~<t1Q)c|+Fu9@22t`f0348=Fxc;HJb)E?otWf5_qy12hS%{d_o<fh3jV(9-sarCnezianR#<s_9wt*MX(4u(a$8I(78<iVB!UkKk2XN#Vw`TIY^WeHf!m&Zr-%_gyf%_&dXk(4}+efyvY1aVl#OAP{u^;`hqc?Oe7fEEa4vdZid4;k>8s?^pM>d^zY+@FU<eyIMRDJ2j7&d)(s2KZF&SQ>RLSt}Lpy}pSO2)%k3HU&gcP+(KmFvumJXB_t6#Bx%IPb&+sn}h+Z5Vh9f$zpsL=a_Rn9r$Ha=#FfZRz@v3j*MEKaqYl<Jsr^Kj^bm6>gFC8Gd-UD6-<zA4IM&gLOo&WD?Gz-VtIEkJn0M6z=8ac9f>-j>#pBI+`K9SS11AdN?LbSP!)}gU#-Mh1zD(a%g*&1k35q87wa=E)jp!&O(ks|tM|_SW?@O^g8wNpWd~JPf?i8wjp!nhu!ZS&W(59zfJcKL?#qRdY~A-5U1X5Z9j=c|6)o%})TqZN6*{_bB;j8%C_WA!S9)|3WlrHsuMnEN8W)4cMNZ$YOJD^X`OFanTT~;Q6mNLgrb~I_9q5I0iT#j%kkt;v2ydcTm`ekb+P#(;!nPTzhqZ1($azhN!Y-x)#Pl#v2BsWg=%KaOO0aC<=H@abu24g=`ig^O2uD0GmFmP~V(BoW!sTczLB6K34iPCh_?<6>cLJ!JR>~_8{iLUaS_%tz)B~tTE`2oEejYz~@f67|E|`cl77phtWmkr2qU>Zow&UaWKt6&wiEgz>Kmnq;gvzZ6Z;@(kBZSRDHrtf#U=<)W&%z|@;nZ7(-NgoXVTe}q7{VPL{lC%sc<PW7JIlkmvw{sroWf=Y1vu5)c>TJ0YV-vT3Wp`$cwx46;g@Gqw7x$nnWPlt%HimTsJt%@<h6|GjP@<Vn3O40<!x#XP_m2?*WXIz1COLD4^*)vY58NW@WJVmW<CorjV#x$RH!{S@~HTBDW4iV@=|(x;L7B)mI=lOu_KobYqydT3P%@g80srpetSIjB*G<j90;~8kpGSV>N~16qmw_~=mP=U)OG)6SZ(;@ik(wKeg8Bzrw9qv<?aHB3h&1Y8efZRu#Zlopi*q*)ER7*)B;HM@1dmVV?FoxMMHJt{+R-h3<_-nNn8>Ls+K@bEc2QLLW{@&W5_7T$BkQCyrSMzV$A6fCFElbPPD&CrS_!MO0xe#P23DsI?piql8d!WZp4+41j(VKAv^bKI@3=2vAbW3)#}ZMC}7QHo{IPdQ1!Z9eATIGzFM;*>7cGtqZ6=Os{AaKzs*9M>B{F0|N6y;iFV#1s45`7St*2C+Y}NMZ3p3QI7*n|2jA=%(S-OA_vz{si)%i0ZMd|(S06EL<H<5Uh_+QjS!hMq1R-3aS<@0xC9+G=RSifJF4fSc;e#<D>nd*;2d+j>KvV}YG)F&}e{JVF$y31h15HolLUA9>1|)&WDTl7#a4w$I0($*w<}kg3%Ayjhpt)qThiD5L(33+22cbZxOsTrlULFPeYwfN$IDs-1SOhj#-~ox>W9v8}t&7j1_}nZ2X+DQPMEeg=^!_j%^fM=leT3^Z%6-;zAjSgO-COXKq;lo_T6FsKbF7C2*d7zirgR-POM#0j)l-qkPon3{qU~Ne^*R#DmkPV#uCP5a5q$Bl;$Yn2hNii9fTp>uW)3KL2fK<u`8rQr)B^@EZ&=c``;^c0z^;k7-6%mZw_nVni5u$@ep!*K9N-#%2KnipxA?{OGgLe|ZSvwR2Y0_R%>qi^QLio#2+1B_ydFSN5|nmXyy%Fph5bD+t|1kUH9TC*#Mg+NW|8?(?RpXPQLcFWdW5#iQK(`bmCwWS2nojN)F?Z;Lkx8q?g`jozIyv6$S?=p5&^ikAEa#9Ht_uG<Dg+U2d6Zo!c%q@lfP`~mq;2pXuzZ?i9T9q(O@HIHf2%R)}GFX+XeVW&6{V0H(%-*wnuZ`e*>Ba^%hnYU6K668eSA3rd631&w0(Tdhy#d2o|mA3_0L}$p}Nv>NW&}IPdO@yA3#r7*&Lxsa88KR*n+2*?h#N_CaN!iMuNvp?M@Igy0vYjZ4BxjFmmAz;P!$t*4lp-Kx66*qE^sII5KrN3Y!szm4kig>0ST4t`z@0apmy_*9@;I2<wMSq17yi!)8TM!#fHjo^<GDF9s|x{L$IwG3$xsYjItv5<B>pm$=N^Rq4QW83hxK>URf1@Z2(={auB@zqUjHVn)WEcL+<Y1B*eJZ#cL1^|&xRW2JG`<^uIE4qnHAtryq62)qg+jL?1Q-hSr2ApcJWK~9CtIwX|f5+i*WC{#?l(|bq%oX#6Pzd(Vso-zck@mWG1vx`spwSKxbz)GXw-Y+?F|xPuTv*jsIEg6AZQF%o7EbB9KIFrNw->=XWi3mFf19?a18j<GB2oaBIV~{{1%5s-<bUOk{MTq8!_qtact^v(`Plnqrj8mQl)SBoacL4hY?(4d56`S3dS7k%3nKB!zY32)L9tu!!NLO_(L{r{+!9A?b3{I8J|CDm>RaH+B<VF27UGUrEN9KW8`^aeYqy75w{a7+d1jf1XjG6}E)B9;R|aTT!#H~x`q9CC>sRlM5%f6Ypt?cmlVj(?<4wngCgTWTMu5SZRZ31rDXR%{klN3CT;=!@%I!-C@}@uJCD4_tu%uL#ge=q~?wMuQF1VM3onhJ1pSRL8w{T}aivoi;&Zcs)l-E&&V0&sK;AGH8@L>}hr9slHz`DSSAKlGCQ(8uYRxkZ5;}!VZhz*|IxqD90PW|y%^i{%6RQu}ClZ#^g5ivx1Q;pda2$q}nH&-+eQEZ`GK92t&@Dg-&;Zh2K<0V1U?qT5#f3(?tru>gT8TC^$V(GbY>p@6$Dc!9IR&~>S9nrr8SNS1&-dzov>8&L(%@B~OFNsLDw7-!X8*q6pCbLbFPo4v>X!CI*VcIhbo9GVl%O5}EcZyV)xOcY^a);}xB~*Rqz6_|<vz(sxvKbT_hjXcw>gtb-t#AsYie%~6vi98kwVMzv{5p7rKB|;CR;9g`fiKcuPiXVv>Q-v2p5~7<3i+0U+#J>9@;wuy6|nh-RC&$bSEp_xJ$Aj9`4P}YK<yRtdayCl&W+iO%}{I5omJM;P<URnO+uVRcUtSY{Q=&Q_2%k;uo`+X73{bFxmIq{k33miY#+d6sX09&SR@&ox5()|GscvZbWYlfoj({fV#1npjBph~)sXw%u+QgazuDO<(Su0D7LC@2_YvfpS8`vp|GvH?A{@Ntt4%c34Wujo*xO04nd;VTwKoRMU^<Z})8y4ZI@WyL<LE2p`_Oj$^xX{l#8<#2l^JB)XD7z9N4lC82WpHDv+{%!+Wb4uCBWkoZk(086Mdh?k7eFbE@baj!d9c}U2J9NX~M_VQmpoNm;0aanXH)rzFFYpFEjqpl>}Z%#i(xQP?HC~7qxKslJgM~IPAQbHC$oLKR)4YFXOQv*V_uAJ@ae32H+i7d-b4VnxPw6ORP9|ujru9W0zNzIEfG}XR}t8t#3dgeJy5K-ii9#tBBS-PGfP%s}oy<NGO%^8r~@sng|b)$;?LWtgSzlHNCxHVGvX*PS-LAmFo}k@L+^du`GgoY`bNxuhQ8K&<>(1H>kW-Z85=u9bn~wnN5(rcBm;3nAXTX1xnJGjvOWW2`m`lG`ij6^CdOdk8u%Pc+Vt8AYB~P5tO+=;jfFkN|$p11cC$ai{)ZO53^3rm4_(j2Hd(Iqt;gB-KD{k0DZ}+N$Px5&~LE%C$giDpSlVYWofrtg|Okrk%?M%)d@l~*<NVKeDGDdn=*ON8J$@dzPpdg^hL)oHR5j|Y>8Q$Ri>1%2Z83zw2T^e$qF7ntv;4nV{MZh7lMJ#&99#f%9-AO9f;h~IqYLkXU_^QANe_`06P;;p%^wW6V`mo2Ri$!|HfdckY0EZ7{Z~706c^xp~>yXA`v)Lgc#!s4-EudPKb1QIwDX|!GvGBCw8-kJP5beV7hCh7T$n)1xQ^Bh{E|7FG=n`deM6WpS{Ve)Y&;6U>eCg{LNF>9G#g+JcvZr;{)XKTi*rQOW3?Q{=EBG{AA`4+kNpP@hb9L5v$XQ=_~@!${}jWtG;pLtrdUk<BrF;{=lXiUTTb8QUJnw=x~3>$M?9hWrMbTax(!BXn{g1Wa>g;ka;;EPCBx*7V_2skn~V(6>kjkF|bK^dhZc;!U~1qCGS6EAK$~=)-uVeoNcp+eREOusF;KZn$emUoJ>pYjtI_JB|b_KcS{BkFIb?=;0?d3v}XT59NuQ7RJz>-Z1<SVdxGs=C!q5Lm_e%~c~y$sM$OLMnsuWe1r{4xj6{oi*Z0WOEv9$4mbLO)4s1J2&oy5{_PtkPbH1SoAJ&HxzS+b8r;K|WD~P?h61)>m9(pcnS&Ewq*{6W#+~6>Tn$I5$3ZBpF?DC%|DRn~f%u;5Jc8(qOgq6Apl&Rd`1sEweQZ2h6rDUGa2K^-Hw~66pCogoAPX)qEZnyG7{|?p?C+-)a?_6%Wnv?wMZPonI4N1KTqVf>&K*0O}BU)7Fzqz13?#2DJtb*~HXR^eZ@PN10eUWKRbgOptP9Nw5!35{hk+dbKYtn&g370Y0ErhqvlC+=SJAz7IBn=+7osRIl@0?)ZuZr3*2+N;lTcz2HC$k{9s7IGtS)vo3fhz(Npf(YDZt#o%P=%!lWSWJJBdNRm+npkqOYkrYGjCNg%!7&KlFi4aSq-?M>1Rl&JlJnUj;lmm7`(7(Jq7YVF~M2#q)a*`)E*x9<V310wZ_fe$sP<r@gSwLk-#+p@6MDHF1;yru6K=v>D}R2L4g(fX)^N#yuEwK3t6XTUN=QpN+_TMgEzY~g(7foFn_2qsaon5QDe@^ZK%;;>I4|eCa=6p)rqwTDTj_RkEum&#J~4%@F4Xbx>mtV!(`_uMnk)5qg^3-#GYgKBAR!KXu0&!S}tJeJ-02#iRrDJa|ASQQ_#x5is%=+x|CO;OKn+}D!Z_dYsvZkgxJ?5`}NkX>c^;b2)l!>B#;QGtdO)jQWSd2V?Ciztll3riotglklh5?iJ(^Vj0Hezi8Q!e7G-P+t|ZV2!yI8Ol_;QdE)8=8%0(*cEQBq|?u%G~sNSa<m^niIROF}-1?=dVjPYFa9tMi(yxs7OMg%m1pOYf)SSrZVEwuWxVI)3`(sNCFwddnVf#EB5{(8K1TeravZs9D6xN$pcrMCPtl8b=7+?xyM!CyHU;r<Ayf+0Mjy$8U`@J_{I?0dM6x2b{1AJ$HibN=9BH~QGPbsNjCerlz~X}7lBzXeq!AH0;XIF^&LOZzO5zM!;%gwtxZV6C4gB`ks$VEj_d!_E%X?uhG_r-#|2YIiGP$hyXNI?p(tux^Um#&!=_q2MCQNT>RtTT%0<01>89Qa`hlp)ICV&a8j;0)n<5&f}GgI(2In^yWH9au$2FQiK`$aGkn0Wbgt~QNP8#LJ{I~PBUJvn(McGHZDiGzt#@Bg3IvbYSwuGqKz)BJgL%ZxC0M*y5pb;1MBE=ijy}fxjv;h<mHU^uH>IjPcqWoS5;T>N@Q#bSl|*xvYbmZIWTrevF1ODQOw^AFTj^zP@X-6GC{N#JXbU#$fZ2^#!tB+BFZ>rb8S@I#aNUT+}tC(>lGbRev+tevmUaqb{YgkIoy`4IbIx@7>RJMqXNB*bVDpPJRrvQEyrE8(0DEeU>Ng15-*BgV!q-)Qt0S=7=T=w4U=zu(?Zekhhkl1z+4;Xdcp?!H6kwHVsKn~V&b^$j`sf}<=Y(?ou4P#m_~o!_?{hCQifVOR(Sk%j6>ZzyrLk8>}pI$sEnq@B4xl(Je^ZeuZ<hDy6+TC_cXwZ)oR3X_o|{>iU{NN5jho5js3X5S@U;$K^;vz<udym9kiihgd2QNo|jQ;{B?Nf1i1s4sJRaN3XDuu&$+t;Hp0(A6fqB~D@-m<1TK~m|4LsRkRp}&ie=oRNbR+28$QN!zEGB6XIo53ML3FmPJv=H)Uhf%9~^IJ4F29<1{gs#NL~h`xaV!cmNBEdQ!~-pWGY9Zt77J(4V?kM$nKw$tizfx`O)hQ9}j{?s&)P)y58lI@?BICH->~U7$L@ShZW-UXCkmbhkqFSd_Z&#e#)4kEp?u`Dn1pr%K^fQh<(Y!*6BcCvOy?Z?*II6T!aX$szCpox9l_|SlbNsqLQ&@=K5(=+WEDlodUBs-~tirEJjwVZnjmk)UoOSDn{D7>RK!yq-1Z<pta%lr6~i8(U<1}KzuWSWce4h2__a2d@9z8X=eHkftp7@D#?r<_6k4E&}gu^BGo2*#me=}oEW=aBipAwQYef62w6OIOpA~Nn;$C=5xcs8(ieyB{sM1gJ&WJ4TPD5qEi$8Ln9E9*;?M_b4TU78%^Ujcizh)inkd+Y-aSdo>6j@^^|zXh=Oo5wgFGiZZ<xD9^1u7@S{=a}DHWDrnYKg*(8dZ9ofwKpy<o7Y<;xS7&0v#2{>+Is<>a^zyr!G#DPwBxIsifd(5(K^M@JR3#|dnl!)%ZdrX#u%*(0*0(|No<Ldp2FwGoOZp&DA*x~Yveajmk3HrJ>yj_kJ;OvM>`<1_TZKD3`r$Nfz9of>9#x;uFEe79M$w#)<453op|M74CHXq0|Au6FZPP|U2Bj*~>7Gw1^OU8t7M;rPROEgh{_?zBJ*ZkhsN?*6I?Afa0G7-=`xp9%<iCxP)Ax=AVZZMJrypS>?84SAgFz>*{eqsRvbe&hgU#k{H<REU`}>jEduZKcY=;-X&ln(k}^-u0Yt{`re2!`G5J4L6X()upFG6%LY9POLQLRtiN{JX=1A3w{sV#f<}S&^jO@Jhkvwv(({NNlIact#b1UH?PvpcE^9V6@-9L;P4|51M&`XzA@XyCwrbdv$K8lR3)MjjglzNP;gBfYxBD(xODQWU157&qUz$15>W}}^m!(Q-y;=t=Vbwr7tjdGw&MHt*acuP&qVNEs@DjAY;1}kVuT}NYw|XQZuXqr407IqPUM0w2l=JAhKDyx6Y9Gz3azL!M$Wn3ZD0b#nV@r2)$D@pTFU?*^h7tF>$)ZChEXL#b^&gPe%8zcEg|*EyP?YpH(-6_eb&YbH1_fj!-%AmInClTpeGip5Zymh^}P(Tp^(jSc^G<paime1D`3Md@<mVe)jl8WkIZ+QF5cP7+O8KdgA90J-fsD_P7SUOsdL-e!Hfb!SlJH(_+8};Hav`x{o#}c3>MIIk>=<=Y)vgEVepz)e+MBS6|Fi5pMvw_dDJd&9uo8iqV~?TT7vj-auQ?BezffxjwYAZ-QIn6EQX^X^_DT-wn?QZt(?8~+D*=F;XLE81#pa|lKhJdU?jbDd`iPymz-lb7$HHA$47vW!j<zexZONHRMg)!GR)%BEXm}syOUY!cCa#&zq1*)wZzzI&#bAwxlI3SOPfX#!L|*uJCCPfs;Bf-2*@6;9>vRc4j9tzROgGpXIb3V#)ni0mM1qCm|OOUa`yPO{m~FJM$Kvduq6-+u(;cr`5d0)q1GWClmo)@urlo*%0&e|s$c^(sI?I(#d_l=8z1O8%7Rw#94xQgCgaOR$2;#tyi0l^8IDfM4EH$prIz0fOn9rL11;+ei#bhDnu@*_K`|SDb?X%kAJ)QvoQb8&f>+qc`r3h;T@i{bFe_Rg*GdT?Z5URqZQ&ucqph%7qwQ67D@D~I`@T_X_w|?Zi`Y?xxaY7MwbDp7>dMe6-1wM+QV9+wMPzeK7Hr+y`9o<^&|0O~y~f1R{~Ti5hxy#l-UY<)qYMFn!hTsTu!+|sp`gX7KwX)K@!NG;u3dS+J8XOYc~IcI;N0tX>e|FEJ~Z1$MK3T=Dnzg;V5CMJ-U#Ga4q?75l2g!5vX)iHqt&F0j`0l1LR_gQWTJ3r$}Q)IQdqa6BMGVweoS=J5pX$M+Mc+4p1UVSQ5gU4u-fq)RmbZyPB_PObYy34d|!QynW>03c}&Bk#eeqVk=8&XH!&;je?PeKe*#K~j3MABW`f`{zkpsCysF^o=zpGW+_d|e;Mfsf6d`AB8}Jd?m-9@QilfT%t?}-uX_5EH6);56Eq84`lkr{kFFbFh*G)kGgb@oU%Qu-*f($!kCmH#8$d2d}#b6ncG%C_I$YKaVjprvi!xsu;*Up?|4LLU*AbB0<_=bOQIIHKb*@vF%+(T;ww!n~+9IFETG_;o=!JmSEi3U4m^%3PggX+2-aDXmF>-70YpAt&f+Xh5i$pG%rO2Mq;K|vCY?te&2w)hdZ<f>#4^ln`}PmY)_t3EyV;!=k|(KT1Rla*<n0P}JhFIIysnA=6DcQguifDMi;rwM`7T~b_)^D!+A3|R2&TgdH(yPI3FwY&enCC6E0B9N`wwEn_LPH!z2*1!xPd@_NXeeE<jgsT?AeL6!R|IMwl9hR*gtsDJmdcCL-Jsj$nnj_eZGbfAnMe+Yu1<?cuO1VUllGJ^ZkMD!TLSiinNhjX~HY3>b_^QXxtUl?;k!<@t@CCHVF)|?ZFx+$?!Y}(fMq?3$LHKNB0gF8G8v-*<##FaE2=Wi;=@+G80Ld~^^A(s$a3LeXDeruY(}x>RxX2obN~sytVT96}5Xb}79Q3=)@z{#7aO`8d94VkbM#;67P(&SB+x@5+C}*#WfJc1BULItkdMHxY&p@dz4HQI|;apvF75+MyzJDB@p6b`fwlPEBGPGcK^v6@-TCgG@^c|%q^NnsT3K;f@m`T<hgX_w{<fgX?_+oE{mx`xTl`bD`WD~BOH_@DjQcp$YB4TR{z5VS}N+eCl`V*glf_TC$ZlW|aZ_@Ey$#VDtA-JZ%DuPESk(S~(R>OV__skayWr15|o}w9@Jhj=1>vwm!2s?B|2AzrD6rG~OyJ|ITWVmb1@GD+vQysE-*Nu=mwqgjZBiMP`vYK?Ekk>U%Hdz$=7dp`GEoBvPY`Hx|&UB8U#O%bgraxR|^YdI@YtOo|&PjAeq!@bIaVW(YU=xIVUHlKyw4y9sqq-U~9b`7rjvn8jTDmwizy|u&3iE?yOu9(_SEn0+PpAiyyM3yhbbRz@?4!i#J%aucWVV4$#83o#4*av?J2u)`&ogQ*hM>9WfN9W4#xay_?hl&==b$(o5R4bIGa~*=5%hD$fJNPPgT_KH0pEO(U;XvGj?VD>A3T&cr6tDXa9HZAk~OuwyiV3O?4vK1i%=EwK+$hI`J-V@J^9qF21O*>IEQkYQ&}bs7;}cFF($C_JJt#3AC*Rfm-Jsd;x(RdH1tK{&T=%S|BH7K45qo}ez2gif`=HDcMtmQ8iH_8HE<zwY<T>0@NgM`ppl|l3`m~cv{%`cPK5Ix12BC>zez8L+TtQyN=2f&zEemJ7qB0TnT?_`=Kh!%^lpZ#z6byuS~5U<{pA<%WGVb<AFp0q?3YAOd^HtUU{qga2Si5-xOT=U8pv43v=JhF&xx^_f2y0S+~NZOz{vOx?9637H0d}dQ(->y@K{hC1<Et6u5Kl51xxMW8O=*wbZjymN|!`8FC;~QZ4cwLi)BFjFpL(Bkxwd@&w0O79l`JD*g_~<VN>*!C>9?_5k|Ah&)w~(z||g*b~Ja>Q(m80E;_a~@?n<hSaW7M_ApCjFoa9-)H-+}14LO)N$%+1<u`p9{s5mpjmow%+n`y30V9g%*bHv7j`nLlPPRs~Oq#}ac=`|ihK@?(wB{&xO)tGctm>V(gvj!6$?z$WcKKn7$9GS?7HC?cGM=!vNiju_5KL{~&vcXJsR3ug@G7gN3hE%n>Zet*rWPzJjSD=v_jKYNJrWW;4hnw_Vs#9K(B0_Dg^qNs89Unlda8C^|AQ@}_0x&vCE(Z@A}|h$FHNNskjPOioTRC5e&T5O{p}Lg1F%_em8P$3bCuwTCtuC!!jMVGjrR4Cu#GOl&6vWK_7(wLgW(nTRi41|T?pfJkhp&V40~&}Z`%5mCm<Y}^SVeX)wynXD-K%-4Q<EbAib$*>CvFU|Gi<`HvRjvzKtyp5MV8-NJegKRfa<f0W8U?+^bCUMQ%-A&cykEWxveF12IQEUhisinl6a>43X#y`(M>alkvC{xi3=T@BXsE72!&p?#-O@uy`qPctBg1;7R1}{)J(Ga<JiXor*cNKN_9g|NFr4EQE8M@Q(WNl{(2dB#vXYK~N7R^SS!vSurPGa^cKzd6}(jM$F+1;&8KX#Db!VNc9%5&|ILrez8Z6x;}}cXx(%@#vDZKFB$nwkLU~h*<~XU=(!BE`cLD`AQbVnm=kAGkq!StDhVa=iiQ!S|CzRh*k64VC;);Otl@wc^F-)9JagpsD5!rf9MHNbQ%r?B)<B8uZ2go8d>~XK0w$;3g>?&9Yxx~U3pzp3jY8Uwxd-N2!pA>K59<S4+&aKuYk6{XUi!eSk;!K2IobEVDu79e88|?Zf<*YgMhLMGxXmLM41tib4^zy_F!WPm(U!=Z#PXLh^Q$eqzOXk27c19d0jsZrz!4ft`mM(@HisP}uc;e%1w!@H?9lRR<<%&G2e%OkQOP^If)W`D2ea9Xw&acJ-b{@p){49^p<V){FSdLzsZ>ZGnr>*mT4I0egJy4vs+kwY%Kx4KZjpeK&<Xh9*ueP3&&4b{i^M+qLo{A>KY~tB2S4Nj%Cs4;jf6d1ZYHFSPs5zf?$P_u%k3Cu7#QlVSn?Fy#m|e^MD}wrxy#{fDU78ym<`Eb_q3Xr5IyVeqqcg+5=RCYdTZGuq+FXCM{ATM38c#G)nKe-s(~D7)j$R-E))M%@wGwAKy(2dAV-=1i5$2GKt&T|396J?XtNa9ts)go%uf}tSKBf6#nB1pF1_6<Ly6+djTaA%GFAzKs4eFah$Ub({>|e(uU-C@9Q6;{;go^2Y(Az`!2uTSF0b2}H?DtYB;`$4MY|Xke(g|c>!2dqPvTREQOY`t`w1*k5q6Nopt(#zj&k1Jra{**0vILEJUC(n0ToaMq3}1F@Dv~V+x9i;O~{LT5eAKJr)&Tj(X;m1Ag7njP@Yj#4E`g*sV*fwVkO%mQO;Xne=W|OGh)uWY%)fr+``;rM+Qs-s{=FypNFCevkl5+U};QXE!YIV<Mq8pD|u+5O3?laukhv?-lt3cm)l3!yeCYfxwn3r3TJiwXDPf9V56ylD+5Sa{URJSJ?bkFUd^VG;hFf+gUsY%HT4|fS8Xgd;2q2tfyp~$$9*3F`UmH{Y6qQHwC@fae`Ws$S3i}@2swHlY!epwd*Z$m3JV#bGXa)ItfF*37TbTxzBxE!x$;!$EH<-CMT4G8N{u(+Bx2s(xd3t_IAW&nnR6lqwy*{Skk{;)GnbgH=P8HAqZSm`17CjmzvHE=n1@WgdOf+{#o`lU<botR7jwM1@qOFh919~nqEj(^KiwI6*b@#=Pr<Mk6DvxWV!!~`@X@|2vAksJn_Vv`Zgnx#AXHa@tefk=c#^+st!V4f%-<2QuM_OD-6s{KO3@!T*zI1KdpCBm(0_GexCZkhnECHPc~2le5-D-yNmr}kH;aN`XzSE*16Ed)RECMp5yA()OcZzWHshCmT_m=VuD;0W?voW73lzW*(R-*m*&75Y0)h8%Vz>2l$HEsw?{XqOkGWJ5%7&NseSCvYne{-l#P8r65j$|-?l%8bLM4H8n(<0|j00usmy9jKEzy->NY@rpwW<(2_p7OTbYE9{1Q|AI!%s{BO^IsTW}map;5a~Zbjr#CTQuv<e>bCw=cvx=T%CQAam^BHDmL?V3Q(|0G@ag@BVsZR(*i?S8ii3z2qQ7^9}G=GY+Y|7HFBIthd(_k^IvI++B-uNR+<i{#>|xa_#{N6Ycu5%1c=Iqn(`lEKcG$Dk=;NAH}C(Yh8sR|sZm5GL-c=OgE3Mvfv=3G66#uB=mHHhHyCyeHNGD#RI$sJXfHeK516A_k(Tvw^_Zg3TtF&|7zI2(c0w*QPM?@*9S8`|24Pzz#w_&J4$BL;yc+)UG)6VAE$I%3h3m~wbqIeifdst@WPcF~90KYd=O_xfk$tJP+%_G8_SE||OyU~`#2#!Ti=wGx+n7gCm@ZxjQ&+MEfu0Ps!E~Sv?MXB_*{h&`aE{|W?J<!bf&!Z4vBP0}wmg`GC2sQV_ir?6<hy6kaJjjLBLB9BB`fy_t_X{Lkl-TmwH)2}RD2pX4F=Z%4*_@Of4Y_2E`gjlXs$4=7j&%7ha@sL2233;CX*EOS8CWnq>ZGt76d5D<SrIzPq{W)I&FYgs8!34%~TK_3Z26GDJUo?pC*8U-*7V9g6b38&qqRSQ9(h4rd9b_SG$N09j`izQi_PFfjvMCK9w__VoPdjAR|$jI#K*5!MeJao}1*TfyehZTjJX$Aqr>y*kL5$FT&m4<z=~AL#V1az?!}RNxP_y8`ZP6gGd)NU`xoY-MNPe^3-)Cvo8-D-tM5Xyc?byAjh&U*G>hwjHmZ#Q0&$k>QgirZTZvTh1H%JtT*;lXqVxc!E<9bjWv>Ob;z%JBQezg!RWi%4a_-Q^#+ShaF#|7<*&uMrVsS4YMG=oT5q_0=v5c(ECl3nquZWh(9UYWx(14}wXthVvdpL|EV;=qbp)1U#V6i`*9L%_J&MLywwV16Q)^@r+QjD|h*;zzc-erIt-RgTDQUo|E?faK5dRtlW!R>^UC10o_nbsyQ&%A;SirtT7$4qxczxS}oM7|Dfj92~tArw{j^L=Vx{}gZ)VG_70=!{I5L*2d?9&pytsP;95TlJo5%kFkXDlxA$=zrH^<EdWgznkeZ60uC=b?1-`HZbQa|S<S%xsl6s#}LdK3qKpG?Q}~F!CyjQp(?3CITc;0c8S)Sas#GQcY{}7WZ1gYQr?KshoQR0ix#!a-{l)*J@%0$6H5$Jxt|#n6Or4SBJG4gslQb;_6{DDt-AwCp)_(0-fQipQ{peir_D!$k$Fhi}6(xp)f=Ssiw`)Wp#RqGMkp(>=!8+tPGi)$ZvRf{%}P6db$0aXH<z{+jhGQN;}p6B$bXetl@%7i8ZM0w(h+9e@VcqQ$%-(DN?73AGyT0oyno*xIe!@{c3(lY88FVJjt^*nOcejF1cmU|2Ac`#S5ZFycQBF`B=1I5++fjcra|rTP4Wv##1Cm*xs9JC@A3u1`;#Sh#Z)H&Hv~nN8(pub}Gb?FuKbe5^*UQJ!SAdX%y~`_&Z!l{xumRi6fnA4NE<O#*&3{Q64e@^qtGlT@IQfvmt1V_B$Y{43G-dW`okkhTCs?c~%NalYT;qPGX=@uM?b5;uGywN-&)RR2e={M#Cncpzc1^qnQF|d$(t0Q)duC0VLun^KGN&oO(l#`c#E@v{Df7m+$z|NCFxbmQM-B2J7xzIy_%%X77HIZVzuew&{&@7Vq(d!`Y?nAn7Jbu=MKjMXOMj!%b_oP*LNKav*pGWz|#1HcvOiu{X&`u`M1qhCK$MRa@7Vyh4R~Cg={-&{Pmm#!jWcsQKD3<Q=Vr<+ApYwNaCvG-`RHFg4%hPSl+pb!w72uPH<mCu#KbxLq~5qs%%dKLJ98JwGVN<2}|t-R*dF(;*m<sER777A5698=69OnQAGD&C5@fFpVCFRfQkm%9goTSp|@~ksnR&1M>CQZyxA9*)#Z)1IWi>>@+MKv;7o3VTDC@1l@u4gF1R<JirXN35>?@B;=pp2;y1{fj@DKDi^lE5+Zqpm~1sBRR#ynf%6QsIA}Rubl?$}eiq|~Hw~j9Bk^R$#mvqI8x{>LXnkur1Jf;9wF-%PyJ|eV!8f7^&cedqz`qskd6hFk(PJ2bCW#_+Th7QYJx0;^-J`kC5(=Q30`ikUSP=B31=Ff!M`vs?7|f)U$Bto3Gd_$xwS1C97(<iwI#e(Hpr9x3PQlWc=XSG!z#wn<=D1fi0`Q=6EZ%fVzEgMu5w*{O55FuQ)HoF5e&|CWSFpFfy{mFE2bfAmQ1=Z>NsZ^O;~B}K1eC7b$ED=xpXqKXz+{o_ECF^Ah?%|EzE$(gZYT*br8YFN!q-v0>Ci2kLWvfr=|%wJ(+pl+HZXFKf>A(b!r4?s4Y-rcJ<ekYdd>vpohBL$uKebR#<G=$)Jy&M+Ntud4>a_)aO1m?6f=92#AM2u!ez8b1yq#03JniqT75|ewvkyCL+3(F76=S)VG~h`r|N$`DH{L8`<ldR#+>>o2=Ol60<)^?`K~FJQ;tl&g^<w4Y)v#2qkZ|*x3Xuv!#dWZjAJ58hXIo$N?62`bxFc~#ev@k7Yl7(X}v5iQ>wx}%HW$*Lo(>A?7bnQ*rFxu9@8ets9k3b73$b6NnP)cq~*`sN)2lGE|BPpB&?Ta`JpId!tF&!iQK9H5TlIK5I`Wo{~`tr?Fl=ck3ntpYeSL@TEN%*M%2J@B^p?j>L<2l^5;w6wUYuHA!BKJ1u9b0EQiz_*u;MgO;inrS(@56eRCm^mx3I;&@{5Q_E@tcTN^w}w22mACy?d-AtnhY!)Dj(N;P^LhT~oUYhVGI1rgR~DB-lg5PeR7U{BXm1imHe8dLu!O0M;C;uhvY42d2j%*s>u+eu4)<c_1GzW_T{fLKw0mZMUSAya~t78~+?nnI-gg-#F<`D4gQlES_RQ0}ML^7T_DN33v=z4e==Kfy1Xs4N@y%3A|=FGKGHs*0N?@O-^e9!!G9BAgjM$=_5DjV5;I><;0k<LtCd4uxu-XF<ibG%M0C;th;~E0Ue3UP>|(T^ZTN?PjbEq}mV#%3R^@=|;STpd)~T`PypNs<lBJgw7>e!(2y-_^&5av}*0GAgA}CosRw8TaIC}14sEj<Ss>Q3$3S|aP?dzm{4caRAiy5Qp`LTNm}&M##n8?po%A4odugs<uBIwsFPs+Ovz1~=(HRHPvYz-!Ld0*(V(t5QAo<GlHDJ-b6VFlm_2)Av<ilX2cERck=KZs%-Dd%?fM)Kh$fTq@o$^1i8|+ugn+HuonUEPOwrVzr=)Hr*eHbkp#-1Am+*&ea?v;El9X9Nm5WV(1?>rHYMU4+MF-r+XfG19e2Yu~;qj9zaaAw8AH5l<E^W5|=q!uTY;SFuYZ{neOn64)Vf6eq8db+W;B8~m5q0+Zdxm;Z$H=QDk_os>%}X?GjA!d5G^Rs(eXQXtz?LP}SmTI`&1?AU>+fPFPqk5mB?ub7wL*Qh1EmUXE^lI%B0z_Hjy;z7XxLHm{pWim@Q6#MsoarU^34f;CB#2%1tTS1yE3QYP<5n@o~x{~_iED-Qsd?3CBbpmg^)U;!7eEYSVmWDkm;SEGpoDB*3(?pB}{Jx{^TtP$8nMqNppCsv=GFxF$)jQ8d!g%Suxhj*4FmC?X|}q0lNY=2elY(;fd4itB;<>74nE%2qu0k;@F5<D!w$RwOEX-BLk?AD<L@S?4wymSRvsN79-X5{%smv73lU%XF&s}7-?*gr}Lce;l)^Za4&xjW2g#-Bf@C2S0n|_(-&O?Xa4NCcqx@g<~0*DYZ#XnyId=-yeln!w6#oCf8_#}6cc1g2?D21j0jak<b-6UFYdD3;@JcslqJSRcEyjd!k&XXI9~aExS&+I*06gr$}VIe9An8TCQ)>Ku!?S$2M%rW9ltDqLT36$p*n=QSi24+sBolT9?n8mA<D5O)_(2U6hz&vDbbq~ytGTgVJhqh%79^ACI1J8u#kKPw*;c>^kTzJMP%VAJSgy8Uvxvz5<!-2pwor|)-@*nhW$9|8w87q6~rkzhG`*5eE2rdg`Va5UyC8paGF#sEs~OL*I`T{Io9BUNrdPa+L+*3lcR`zis$q{TSr_#9Ax2J%dGMZR43y=pjjPrf&XH+%zTtteFFU*;?u=KiM&dX${o9s%`c#`vJ2>|0BF@F#7T5;`>$X!2WVHZp_#gLokaNvFuz$bfN)H&<D@Zz{~RMMIB2awfz7CZ?w;>u*?g<1%D^3San5@yIlPMUvgg2PT=|hF_oP)3$2Krm^==c6PK?$5XUg0}b+m3T<a9NW7GIdO=-^eC=sRLJW|q*rL51vGInNTy`8p}_UQ^g_Ox8rX2J=L^6IhNqYI6h}ODNkQOI8GT^UqU5bch8+#;7WmiBgFe&@xm!{%#v_A(~x2)C))@jN;i@#<cs(egbSx(AO1fPA{9dC>w@bO9C=eUx8N*p7_yRhV2ME7u(7Znc7%X5!p(5sLEF)=WirErfSKGjIEt!`$A+M$LJM+%;eN|Beylx`B+$I`&wB?+oB)*>TOZ^D7SA1%>;R_svw>}+;iGp9fZ8V^x3j30TV#M<jyAA8e+4oBD5I!NGTGsq<-oIa)uykI5y6lOf7_ODtUlGi-&i%lTAb$K4MszyK-(P))LEWnJphKc=fl?$kh5A7daOODh-0f{W$Amzr7rec;#4Ud&22G+b=lMgCe-9OYoT1BqcXQTaJ+;D)`G66EsvnT9N9X32z0a7hM7as;tSLRC@f1MSXD>({vSVivCS!Wq5CqVDbaVUWJ0bQ><}_D(5K7ROUIek@^~t5{CDb_+UAyU?ZWs&EW+YK2NHR3LdOLed<}yQP{%D@AvvaK{%5<!HBkUbQ9#K&D<*J);tZ7>*1GkLp0B?ch+S+pm|=gtRceW%37-r2I4?cYG}GKqQvcnSXH&?TpIKt0}ldE(HFwiqm%C7s=xGWi{IJ!Kequ58gggT1ix^xMRcO3#WHMq&+ciog@v001)wu5ML=GoDWj2$%N-!KUDm;0BZsa7MX@xf%%9ooEg*eQ|4tGUC@0bJXqx&54emU30mhtl3Ibve2E@}-2qaQNh}LTcb)P;(F*U}SE8A#Q{OxpI{at!67a;aU2ceAkf6Npg9PE%n+<uB9MasSnqRWmH#EfnDZ7Ssqe5WU%;C(^xL8RDmp%?Ah(u}3wI_#A3H&|Yvl@b_SMlp}G#v~a%^=WV1!F=R3$?-i?Fh9Sq+}7y?giP9KLm?<FdIvv@6b~l{LQCpcudiw|&5a*C$ZQ2>nl{VM|Gh0IrNmR9!_wq2&v6j$fA_VvW>wXVsdE_2or5Zz2EV%+hbzbb2gEc(^Nz)v9&YZxn(sLBE6}1?`jmAt*;@c;0p{#Mb9Sp{9atDZd-Zog1C<S%_^GB^oC&ZC&4AR5@o}3gE!>sGLBMji%GiZX;yO?%d>n#7+b`NGLWcLkIm9{xy(yYK+{mss0IIjnQNE73q%cA0U*I;k{WT92kOZ+RN`$8tmyN)yBWx!R20>#3;&4HORD@ka&OJr@l$<+HG7>p?Aaxq3Rs-~azbxT`zvczVDNg|$KknQ7Tj=k!)KwW4{MlF#bWNi10pg2xgPpF&HD>JRr^o=Ls_5}8;fU7q2y8tkOPIoILCu{%Rx&BoN^3a~!sFZcB9^b3c6suC$mU?($g$u(mKdUhu8}h|&RJ|(dksMmxwR>i*8iGrb|gLA@OX>9%OYI+a^GGj{(!jKu9FC=FJ&2ROMO||L4U`PocoX#Vd{LWfZc5tBbJ{PD97D)1lm|;?%=Ui<NaL;pAi7IsTuCY@Io;uSW|#JxwEDS3-si2mW}jUF^yqDEvfp<v;_Ff&x@F|2ShQ)SRcr02>-IPLCgOOkRDB-cu;nZDWpZbZ4i@~B|CBY{FZOi&^%*8SYU8)(u?(@LDo<3o>rK7*;?>2V*PabV0z?WrW+hNiTg3KHxjafu-YP51npH)gZtimOunA6sJDZw02s;D>NSAUr>O=7jj}yU+~=yVk6C;!2ke*6{e?w5S?mK?wY%8*{N}pnz{%D3{+$Q$^3wOmHh#nChK+I`ym(Ic@uNQ9)7WKs2le#t$CJH5&h(A8U+%bEI&;d$zkif$Y8fO3OQLvF{}aN_l5Xkbth4}M8;om$T<E|&h)K?^keGB&m-4GiLuMK}oJ@S!p2Kdh%akJk9Q#$q)Au<o`c<0YJhVdc9@)=lRkQXMwn@~I#!7^W+BwgKYE(73?Bv_ybYJyWd#i6jE7z%h7_Gy8n!`{O5XYku+6m&t_I)6tumeWm9JO!v$OY#H^4M@!&0`@hSQQ~J&$Vx$W*MSiAUftVGl@IcFqXu<=RENOB5$aKG{9u7L}NSq=n`r5YdNI+&?D0fwmFV$2%d28c~G1G!9M2xj9W0LADEVN%)m)KveSP?HPi0Fgv$M%J6@c74?~6#+_htL@h{PGcT34C5$OrYH<iruA;GA+(06n;ezxq~>9kpm@H|EDpT^mA%IyZM%XI|WU=pY&w3>mVmV-E0Nk^t_ejB2>;!9V^{6Vt;A+y%Slu$5|KT^e)<wu{2Qw~AWaS=4gUlhW_4Y3PO!K|X1f~+&l>CR&Hm8lkeBP)$Udj@e{e;oqqpMo0G2jHN|@o}!W7cJTZscLM)c_6DW<DXr~Cdj(i20NN=6cv1=^ma7|$`gKh#r&m#*d*8JH$lgdCUM;k|H63i$Pw&QquXd1jJn}}_jLUh8v6RjmFcs1hy`5bz5(#_<#jzE9H0=@hn3v60pun|?YZN!mT%iBDMc7clwb#W%)d=2k_tgmi%ejODp}xLtgbO^1~yy%&+5zd^=Lvohg#Dp5oiZk6yGk^EzbWdTK2pP^ya#1>3EL%rZs^vUL1q-{Q5P2e*&GF{!5)$#<?OvNo0qvs3lP-1_%{p`Jf&HqMBAVoK<o6M-`VovP@aif71JMjbxeLldT5dbcG$`cYtGt3AuCe(_w&b%ovp_Z3o)jw$r%^ZHMFrkl%KZ%cwO4zAe!`d#R_4H4qqTDGf5V6$z$P&p$4XPXApckJ~E9#*Z58U-eP!8w@e1(d-s8w`UP_(FL=l7`5*!h9n-u@Appt)bY8Ks&3h_wOM$Rft?X6y{=BF$g+^Q?(ZDYsU=j)W~=3!VJ3eAX|ZMVqtMHAh#F*#fhaDGkUcCoKVBXZOrfev?#pz}p@E$O%GFAYOPf@*+GW;xr4vcuJZxIww>kTINzbQLP#p5Gv_ZL|PTEmXf-#<W?Jb64yRZLCPondn3`hrtatp&z>zaetIJKF=pc@Am=7Iw7t3_2X>G~B`lGvuGGLKqkg;X?eK&~DT&>({Eg6Hr1C1{|ArXUaAvLmoRR(y0fe6ceJSAd@fqpES!EeJTWF6f7q7`sNF$5}?BY<u7=WL@XcRQmH2BQp#>7U0t}#&)FyeEKOt()si&Xwr@QKL`ad$m7#)TdAok9vkqxj&%oD%$^65BG0xY%Li&us0lpwV_(sMs|K^*Gfv~PMOD=yv^Z%G&`|lI<1d6sbvh#!_t&{5AKjlCl0RqAa7;68(83&B1!~j=9A}t%k9h!jK+`$mPp@4ZM)Oig{-<?<FOScFC#NWhsV?ux9VCfBs3>Np)IBFqmxw%&`ic`_TB$%gt7xaKQSh%<i_u2bP-XxVB=2kM^#$5Lx#KbreB2}NYa;bn6Z5E`5QxxEUC^9oXN7Rb^kh*JQ;Q{)l5F%eOAbSJY6&hfH?<!x#YPG|Y*^K6NDpM`-b|vgWa%)$zLK%s$IvMBp&yi23@@2{kDZWpH6=N~XI4HfW06dAGT1;-^N#`LS4Le@hg%KcFQQzQUVycP1;GVk;8ck)9fM?m{0&yog0%%}2+n`H5`WSC{ycY1b<@I<v;il%pV4|HJdCDgL+FBkfR?;t=u(BU{gbZ*i{xP)A)o2&?}f0u!BnJf2YN5|Q~~A=TVBL~vIzgnWdj7X6#E*$ryX3QS64KX4G)3do%zLPNHRmXXqG3Cg2wH|z{tK1w<qSFJ>g;p3Q}_Jo}qiravGrKJj#skj5Uxv%24R1oGv}@z!yi5<PI$$x-H{A4HZEtx)qZ!?PuqxDunHEFs{_BcZ^q0;Tjsk0AN1vbhir8noM2CSVD`F*?_p(&325)4tq;jzMu}#u6LBrPxTT@JzhSiCIjWF30=~Qa~##7Q=Sh)1JYQxAwULC-Iz~6fE|?87<-qCJ)b=Yx)@+=hdo@JO8S8<m9Ua~bc{jYVL;T3>qhxFS!T{0xc+6}HMGIQOQgj)&YIKg-VQ_PEO8Gi?jq6~2#HGMt6vb_{K@#M4DVzw_&h`A-^D<Gjmmz7>_(kGeTO=cphcoEL~eNuTK6lBQ%roR5Rl$)lphH8Ip54T(K!xHNUt0@J%}LBj5RVE(J_aGa=sL6S{?$PANv5PsB>@{VIUU!vbGFqG^}s~wr$xeq8&LJX34&yTp#8t2hj#L_+yafU&$oexo9_t>xk>`csDqcv76&p6fY|IZoszy>{&<25Z@;~SvFS(SMzAB0_2oT$bf-3mJ-+sp%`_%kH%t>J0w}`&Kk&s;B4iCB5vvF(3#qNPPwxlD=weS#|bJ?U;kF=e#dk*%kQWy<FTBL6}OMsMv7PHm63A-Kw6lVfXLM*x+eCOFr@4NM%9jhDtRE&nZIy9*yVk1J{$Q__Tx%K&Cxqo4zT8V9Xq@@6<14@+YT~xCAXjH9seKRqaW`kq0u73$RGdo$G=H|Kn+OxIsSA(o)*HJ7q!G0V#WpS97>Xs<XHB7*L+AdJF+2Kk<V!k3<DQW()QX#!L`dtMq3?qo7~h$T0|TV!xEFOX`r_p*RfPO0ihtF(0dR*Y6(fj_Js4qP;88sti|-@127-ORPZk5hFsr*EeE;wuzX+JsVS+meSsr!B2#VSF}&p$r(doP>DgVkPpa)>`}IG23mur}3BBwzb)$-3;tc|zSLWuR8E^nmG0T`QLoFT}+uj2&geMqkHzbX*$(=9g_3eAs5p{>3`9y6-IYQ^E!kuNRVRC|X8fq<~>|3VPEwL23Kv06r9VXfW&0y-*Xi89tg<GSHz259&D0Q94D)sjFM<pm3zzSJ8Jp?kM@~FJuq=8kCfzH#lg@waAY4`4NO2pSCMJFXNPCK+_Qq-gL4UlEnc3>L6CVQgPt~w}~u`W!-3p8)^Pq6Hr^W8DDb!){s{s>tg_JSAo3f+RFU8;S&$RPGmuv)G{y()3J0UoH*O=p=JSQS{M>hf48_~_y|Z6C4<>vw-7KE6gQ^Y*f_I;ah-{u@je(Pmy5zgka1*k72)%;K3H-`w-O?y<?-c`==cWq%{8<A!VaJIXrVeJ^5=C|c1a#cdcWU^c<IiC5@k+s@#g_TnKNLZ_?(j}LjKi<^HIBdo=Emt{CFJ5y3)NZ??po@LN}o?tLvF`h`*$YwN2*?8hRh<po4_>LwC@aTuohe6~z)!+UYUnk9lun&x1hbXw+jGBH(QUYP@I!KqV%<pn(ZOc~XED2#e_xVx(?Rys#cVPEyP8vUqhnQ~r_HI1D9k?v+C_De;-P`#L#GQHY&IQuJJ1{3>hkfk_8g=l+iAzJSkJ`u2PVw=oW(wdsrM(7@<@(h+AumUIA)6u&4wej)WE_SK_3fXOyc~<Nl<ZOVX&*AKbi`xn%_b*iP0O$0D|H@ttUnm^9s6158!{S_n<raBkee;HSv-c$=79{bF?WLMmghh8H?|HV)_v#um+Gdu9S+iS+j>PUYG=N6@d>1sy-rz`#=EeRMLHRIELR_x?%<24D2V1)%e}~HmEM~^8s3HYLNt)$VadneQj8@>*VJK11h&g&Rac1>6j@$@JTAverRWPu3pRBChXSc+GdiXNP14Saq;tV)WpY#$$^b_BeoBcB_Q>i1^XZFJmX0|IH!$~jy_Zm^?E6mLgS2~A&_AF&SOAlhwHIJ@O*}VAl@w7(UE?wBKj1VF5n-HJj<eevtY!hEBYK&FFlKvdYh?fzZKEv3m6Pzx6I$USht-S~T}ZOmSIFLx7&&8NkQyw*hY3jC!cwHw6*7%_z!{3*bMyz3{L>Mc*DYQ0oQj9bzK0W=Q@=tk%`fN=ZZL9o9H9vfefkyGot6lH#CF-F0Zw@t()DTJWWvOC(4>9K!G{D^Y&NH$;o^NK`(>L&=M*~%;#HymX(`0$Wld8_nj*v6cwo^!D>+7OF?<iX<YOs`{+%Tb5d-3wRR7sU$ZV#SGa*wtfNvCRvCZl)QuI$<eJyq6_I8qQXtHJ<&cY>ZbL$d|wUC1W0g*3^s<?Rg`YR;$*T_hIgEi;hU$BKqHw$)Lfj-1~!C-OlbbNb5sVv?A?Oya>>@vY$q!Xjha9f)ZKtNedoVFhw-fhG0044J8r$a82{!P2Xw*GPy4|q&309(EydxQfryTM~rL3nB4ISJaH+OEmgnfX%#rk0zLZxd?K<Qona1E-XmS+XutvLvorN(#{lm&(MS5LmKf$bjXl&fZ^ii`KE52lgq+cr4>YGwX39QEBMOWgaGERT~9cSvWViyv>1hvbFo5wTR2OM6;HP%MT6Lwr}ySl;YfIy60>l&c7pQpmS-<08bS9&innIk6rq~w2(e3H$@+Sf>q5+kZZU*r};tmMkd-U-hf)idn9Ta+pu9SzU=ez5IUt#=@XQ^mD4cD=R9@BFMB3VB^$kYLkHOPN4N(dGzzo<tdJ2wfp-VMN9Yx)`zr%f?bEqV2MR=&wh$oaADD;h67TH1t;qJA5uXlMC?Z}Cn>6T>R9oT%4TS2bpM02`XMFyieKVgu6YP|`QBfuV02nGM7A8p*sFdFFG-$uwS`fgJID~IgBL{#$8a@a)48HnuCI(>G=WX^><t}rJg;qGqjnv|Od_dA=dHmzfZV6Z)8Zk`O^w2iiDkwnrABu+KV1fYJFmk^@_<(O6Ph|5Ei;H6CF#ckRiB2MMw79+jJIffP6D$0HQ;vNOI%f&--(V$}<+@J3i1z%*3D9oAWp$Fn+Idj)I<kK9MnwTfRh32e2~a@>n{szBcLwK)1roGKZoJm_NuvbFrEvS4)6YnVg>EfJ%7m^F0cfwyVpjnpBBqePI)KmAWSq`BAz?Bj+Y2AJ)hT^*TtYb~#e;f}RwBX%xg17L+hU>!|45*d#Y;DaQ@hq#Igt@Vqh%Rq$r>#Y+h;5ih3QNEwUgmyXt8EQ<x5UH+S>tl;++OW4f{sKHVYd7;wVVsMEBg5<0&`jQc(1M#5}))fj(DXXh%<FDk~Tfy^!cc|Bc$T3!woGsLay}wtd{ZJct2z<nJkZR%Cj|2%4@&DRkjRUu(;GF7L;2LuZEmK$bVoV9U}qZzJFrVC3{#1<lX$rRQ}?W{K<5*!Jw7$!f?U3R9=&JN0fqdzwnj5mz4<0d%N-8FoA4uV|`3!NNhn#6s7qWNFYZHl)x}x4PeV!j558I}t~vrs)VZ+<f$f?%mJx6gTc7?>|1il@tNCCPuF&(&BTth~)nJ=BuBnE&)83EwI!ji2dP9u-#XDX8{lrAW|txdTpuI)^{jF6>7~1xxehsLjq%YVmt3q6sSyk5+oUsVC{MWJJ}*cU(X-~H2L@PtzG;UGs94h7HcUYWd=VI1>$d<?XeYNP_zlU%0c$h9VmRk_IqZLnk3}nI+1_q!}7nQHn0`MZs9429KJ;p!6s-uG!z1xTUverZk{tX7?AjdQS4~r5T!>md`D2*;MT}6)|tuq3gkl6L?!6a+as4}h3Q+<*6UI$@T`Igsr?GV`43dAK=sPXIiHpxeZftI9XunpaOZKkMC!*XKZ;V0>F#p*x5EeP)&*VJo97fnM&v<LQZxtXca4{fy+S)<vp~>>8*KpAoCfN-J>N41+wuFybM)IE)R?r>G0K7EVNtQwa{QnBQo6biNF$3N2GxinFkAPtp~qNZS00K$$Ek@RPxbr@<ZbvihCoP>dNcQ8{!msS#!S7LftI|4xHu^D8NuMonj-vj3le<sAH)XX>&oirXpe<Eb7Ft&uaiE5?B07D%FQ^u?|`|0=Mb0&vVLQ(V$N}C-Y}b^ii$@5g_T7sm0{p|mj7YV!pn3JrIOp8RgY`{B5`XdUY0jJW`!s>!&DJqiXV+CJhH9JiJW$OE}Obtom&~pJ3SE~CnSmFY`+M4U_+@V>oiSPL<oK%yBd-GurrlG=U-rz^;@^4idBy0h?yJ{RY|2+qu`;Okk0O?Q5rDxh);Au1CNYMi%9mNGE_o#yeFlT=#{+>E14h@@Tk5~l_GR;-}veu6S)5}yTZAWjal(89IWVXF)0-oK`x3}usqvVA<M6P5cXgmq=X7k(`P<>-2^o1S(K;V1d>>KXl>~)0m&-c>!N)r-QyjuZM<Z!Bfco%Yowim`2hwz>o~ZM>@c0#Nmo8~Vmfcv{FAZw^@t6xNA+M-xLK6yBXA020HWAb6sh&F@WkYh6_b1&D64rwBe;dCeocc#OA({y-?dnnNoJZ>pA=kG?1rh^NTMoy+P(RxOhf!m^fBcKT&#`DvC>lCQ@{lwr={TfFd_~c?K!@md5D$D#DX5^My=c4#zk>J=EAy8D_Xo7Yj~Ee-7Y17KYa_GqUToIUw>?UnZ<J~%<B0$mlW3muugBgSU@|YC1ODY1(ME>3HiEkZfcIVD|7+)_N>g1_qGF(7fKs!^l>;YX6L(0N7Us`hNYS5+bQ?^2pKhh?Jgx;bt)G);VjFiPrOHb-R>~s?J4l{F!~W(S^dqOjrZM-$|%r$i(j;LvFxl|f1FByYPndA&I!pCpuUod^Q}3g6Z=QN_7&#jihTFo|1{eG-RqA?2YQbtnA5mOoHc_~1%z1O83QZvmzD){Y<uyYD!Q8aOFXaBJiuw46qkw63@|XH)k=!OHT9m67XYRfoY3#e#UGoakEvzxl^dF<(L|vd-04<2{=V}m6C4Df5vhUsq-~lB-aHiP2evq!l0IiIKzrP3(FrRzkY*guk2q@OMLY3Fh(q4*mig84mr~!=#Ift#ZM!0c8840}O<<w~Ey=sjZx{{$Z#WQ`uf=>f*ibS?<xT{aIdRq68(~-F1Ck9|MK}d?fdAL9v_*4{Gnm{Gi`4={Zn#23u%oqn4+Yjxag1t-w!kK*v)oG|oL^fcdsUAG3_B!rqC7ND%wZVo8Q19mKlE5B5ow^V%m&j!zX?ocT6Xz#?MHNpcup|T^gi2j%bLsLi!`@aNbavbxRoipygnTi`&`<@GY8rz?K}HBrgHZaC$?|jUu!VRL@kL4q!sxTMNc5ilV4qdBcT5%0rJw|BSq6eL?eFV{klLF^XOrd2abZbI>#sQeMU|R`V-wE0g^m)g}7gSWU;L9?It!NTwt2@YB9uF<f*-I3HRyL4*UI!S5a4X!JqKaMvzlIdPYTj-H<x#IRnsw&{VKa)e(E3a@X@=v}Rb6fQAcqP6P632{lAOmzf+hfdTrC01#gQKDA-_gIov;qF`6J7AnPlul<mI!R#e5BHv`fes<_yz*+;uYrstKc>&fbhSMgzfEa+Z5mW~Df=?M_|EUZPr6tFmQER%2g$TvRSrIi&?U_JH#Mh0@(GJ^f8NP~8PL`|?p$R~aDFJ>9$GsynCjm)8%>7lPXap@Jf}^N-HdP$WMMr^1r+n07b^z>?$I63mMX{DR47_N#>$eZukB+u=6L<5UBXJpE{5{UqY}BH5>zB5}<5?LY(TXci^P?R8CMy1l4j^m<^|W3w*5%9+_sIxgrHpH^xz#J=&4Bu9l|t#57>LA7`Bi%kHZnwuP8q98It{f3qLSe51H52F*&k?)?vfo*n0o-%8JGG6jBBd6;x=I@?DcoQF<i;zOm*$Xn@`m}h{1topDV~&bY2-XVRh4i4v1FT;<*QPMjDdHb7^!7RP+hV5fF5`q8Ff3IvQMCC<YFDiD{Fr5Zoo16uq>T+Hp4f<GX_=SZZ1C)Zo-fFu}?dlij>2Y^m0^3&xFaS<QBXnP<#`LF&P9W0%334$!*BTV2C+dEPu*5%7JsN19T%Y*?*n8bEYEt=-k^R|QDVV+HAb_qH@8`rMwfLTM|LQi#tZI6^m)0;z&j!_%vJj0LqzNsAR}Xh1Q+2fTx1_bP@JU!fb8TI2w$4VlnQF(DYKX7QnR=#t|qgt(yFG3u(+2f-f>3i9|zbQP2~zo-_i-ItpJAq`Rhb5V#j{6}hZQUG`k^*T}t<Sh)HXv)pg(aJv0`f;PK)2O)25bqDl;cT|*Xoua(T82nBPep~;q-ljmQ2b(01kjt#qskdHVKm}v?mIwiK-CFtfvpuVQ1;N1Gkjkc@`aHKPZ%}ktMF`OegI+m2!`VH#O#A=0zq*tzc=d750g7bIxgN|bB}%fN@9m1duZld-1EJVyB=!cVKtyt*{0#IUF7KOQ#d%yzQo2l-x===1!1b2EGhold&7l}9LmqwYg_GrQ2Q0BSucln4_8B6YLj9^0@_)&Cr9yq;B!{wtqGR_Gc%4Pf2A(4_B7m3Rm#28B1tY{p&|#~;p9`j5PbB!`Qgkg*5A|^#7$a12J8t$K)w63M90d(0*&#)@!5XGyBqqre~^QQ@p~S^itgfhH5h}y>zWj#Nd+Nw{h}k-LHSoa%n3MPe6EUuj)SIeWuFqv?FC~#!Lo8$wov04`nKd?yH1G0*-IS9kI8@rvOY|ax%jAT$w^jf`15?*pG6b_*;mFVavaD80_NUjku#}%DEh-6Brz^B6YEY)i=@bl5ISDTCZnpncoFGEo*2cRuo(CiCWoM&<PeSw2?5}iuzpPii3d$IJzl$HVvXOWtp|$Jnj3szCMtou^745=q?-9dW@`dASycE(013qq1P<x&K(rF~uWBxXsrU@cI=x08DMR!;NqKa?xb%dmD=0*H$Z^ow_?-(cIAS30?{;ej+=m#6VNL7_mkZK5LRuJB!5mi&b~kcL@fr~yq=Z8?b;b-Z53wIARwV5Z01S*trwy#b#&;s*9B~<9+JkX1jiCpCI*ICUl_bzQNlp!u!;+G`|G@8*)dhCoH`TtTd4j)-Lq)XIhUTh|4Z(k1q#~Z}p=-RmuGj`x^iid)vFT#|thPe06VNGdx-=e0PZ2_8p((5$pded=510l!qBza8^%ilI%bd<#ohk$iE?kw=C&>OwX;xc7g|4glr#G&W*uX)6VsuEdMlElj>MMHVKx|<)2U<*Oh$rz7-N5=A(GeoDk)gwLRBlGskq&!|tq5@xR-OrZ(KDI83L;8;grwKrNliq{zb_6g?(r^wrpU#8z=mn=QCn66=nmP8xz?LOhHXa+q<*hxeC5ZAdVNv;Jr>A}!3V+m1z%}DzhxjOYJo=L@T@oW-X1hR_V+eu$iPoL1X7IwPO0TYt)hHVd(@#lZk4ZBR>e!|ItROitl^zNmvoq=1R8coGm5`OcYBgS`KQ#;g_mg&I`DxNxTF`5AjqT~YewmEj7W<SnMi2Tje-VIHLYYQNCsrdA+8ynG3&k(3UY4CrxXr*n1iB*@yq?TFFpLcX(_bLWX~J0RG%Se_%2A}(nLu=#o@Xrb^dh+zDCcB_2R#e!1e=JYs<oh=c3a;h?KPDM-dF|Cj0h~Pm=@M`Yx?v@?Ko>sd~zVVurxCK=R>M+83lDemJGZ`_Z6e<V#E@=iZx1HJ&sEd_)7S?rhXiWuW5=*@30j=CuC+^S{u18`g_nv>;!b2$KG2qG)c~j{@n&EaqEsI+_ZUUcZvT9L+<eN}L92e5sQ#1_S9LbssMu;r8y^JCKGLXDlz#^KW*ZITw3u6mWJ~c%%E4AI|jEkRa!Er6)AZ2<zdMck>;TDwZX`pxJ`-Bl-_}xqG*j?%J>BLdZ_vy$J~mrbw6r`2Nsj?_AswV3qHN{GN1gar?OT9u$)d93St#ep$k0K-P$b=zrxL5z#Q!x~t+%2i??X4PC0xztM$2b2a%QJG%n#7c$at!pWbsJ|@$`k-s+uMPfw4%kYORV=AwloZQREC#pLIvRAhj7aD;J9?%Le1N*0_7YVo@OPHbKB4TK0tq(zpMsog@8D7JPXZ3n}{8Sb>Bt>jsXh2jMhdcv?1C|J?J_0bFFC$R51(udW+m}(H$aib0o-?MMc{;#q1hooblxyC)Dho6+FqCIy8I!us*K1%PPfHNOen<QBCT|CdUxvF*%Nq@Yt}}}Uv}sm(o5=l2=RKUN*4-DNPKSO`b%}sDNzkB}_;Z-p!a<xBeH!r+SJ(;vD3rE0OX~H{$EWQUu7Zdp>F2flN95;r*xUc1zW^v#=;w=l4KU_wPK?eXKu0Y=gSFOG;T7rFo1W^36OZCQ2X)gVm6joik8I{3hGi3}wA?S(76fsk2Rxi)^?rE&fr5xSY5-L<+5SU!E#t7lvQa9WJH6WB+9ZjW<CfKVz))6ce{g<W+_G(sc)bvp8FGpNh}%6P(4?{@aK;flkdXz`&UV5F$3%3)iWPwtyNPVc)LCU(T1-%B1RfkOj}>`l%W^YR_o`c)ubd&opZUC#v{s6mE$|1KUr5(g>Z3vetma0;Evdld*i^&Bj<R!Q7>&SEM42>Jeicmg|F7uSTftO#_vNlR{8PS2iNaU|J9-hi)2^O`B+K|Y^Mdr?XLLC^33*pSIhC}OD%4#h{<NIW1E&)<-iI3e$(6ci8AWx%*6XajNMoX|OX}5R49dJBqbzJX)hlhH=LmfiDyJ{F(B=@R{y4?=Hsaa6dnyTL;vE@@vVgGoLhm>7$r0OPpx$UBWEZCvlcmAv-n1P5ptz7nnC$7!*Ymy|QCU3J6Hvx2F+lQ0gIt|(fLt=SEU-8n=#IP2zn2{ou@mEGDaKm<S#H_QYOH4Uoqj{842_ekjFmq8TypGhjjZZc{<+(5i0cD-f9#@uizi10)#qVB+y>uH+9I-H8_QZoEj2R_F%1G^INX#ILc5t|Nldumd&CJy)-SkL4ItA4?fJ1buMa^H18bikcH&Krp#5RrUS`ve+vaShL30C-Mu?_tCno7f)}c;S-x2dMn{$lMHxu4p4rE3MUnLRr-Fb)!)C>wSWi=YNiFJ>Qhq+F2*xUoGg?xM3RScU7Y?((pk;36`IYp%)e@qiOh*0tS;y{)HYW;lqWbzSm6?)b>xj({O#F|gVs4O9ic9EhukG!lSLSR7;d3*NhX9!t_COG$DSbQ`^SK&Z}6FWN3okf#K2v9A~?w@s&YBy+ID^X<u(QB_&fgX_?(NJ#nASDWcCo>R9fv5E$)dS0#WhLI{iznOA#c4n{uF1+~bWPr(djqmp4Y;aos(QX0`(<6!r?6P={-cYuJ1!eRG!SEZyt^1&k07KC)%GZpATZz#kl<S^_EXumJo{s@4GqN~nJP%;Zs;tBm-||SoWvyq4H-VTbCG5fj<nm7{6szfJ2jtssb-y*jIy_iIJ^{HG|}s^ke{+rmXQwi5>!94sBjA!2{$zy3j}29vm|$h*T}1L=ks_TZTa5SP*mB8SEHYcF<`a9!^K-8o2{AZ<^4=5!B~&iPF*Y3shS}#^kaYo>vrUqlnKa3YvPQBzWO?7bHr`n&ZkNz%6c7}ZNss;lA3!FdP-S%6ym@J&=jrk_Gq;U%?Pd+6VP$gn^1hH4esUzekBgph6B2{9Jb&${+EX5)yTo#%udJI3C}i&%SG}*b6)>JwQZM&895r1sDiK%C<A&|B*s*B@7d+Xh<}v`EAOcg{<LdTFu~`2nk2$XihF^&dg#D7rC*qyMS{mi-XVT6giiULC;rn)(L&R}^75;7l-T(czJt2T#OB>Zr`y_P%BnFg;?&@WtWqQ#S6dMTi^4V-#mh*T2*6goo6My;&F=9l&Z|Z4fkiC`t3GFnL{thLtvpls5~6Wq6E{;!zT2MC<c_@a{4@T8fP49aFe<0^GY|_{cQt#$MCLSM_k<DEhzmDdqNBsTmuu43OUWD}8#po|KDp{Rm!iS!sFQq;pJMD5ir@X=)#N~&hUcz`&}GNZAzJry#?tr+iiztANNgFyC_AF}!=h}J7`;n-wd}KA%Rmy<0@PsUf=O9V_)8FI%7%ut;(APDLMwVweD8Vi&!zT)dn3o*_$9~4SBThu@E-u&hx<7#?$txxn9!}O_)vo*p>j$|shLAZ1y~ms-c?sNKuwfXGH`pb7za}kw*4RIMGY@Dr4fHkU6F4@$@TC8+o}~jJkpLIdD+8ln+X6t*|!B{zajkV1-cBqPitL25u*<A8kBUFu7*kHDL(??rnWzP8<3olb!l|Ax!p?+^s`(Gz82{E>82u~d~8G?t7jHXMbI&_=oN7)AT#7(S}ZVO$B20xOm>%kAyBroZw5FRUB_jtuE@G0DFGE$kxC(cAz}bPhAAKHY?LBMkQZ$;hRyCHda-q_$}<f!<gAP2RM|#OjaSRa5fVPAu)g_ijyV|eMC!N>CZs!3)z8a0!s!^ezR02D9(&-qc!>-fw2d?oix(**um|GIWQn^W98Gc32D!)t805;-T@Vh+Z?@7#cF-s`hlFYDSbh;${ouWzMZBoz;=kIEn?4|NZn@)IHj?9&ceiYYRD!geCtE=Z>f90}z{GwGVLO@%O`HP9U4|?sPvkg?og4e&@~UMS(7YV;z}CO-wEU@k$vI*?8Em4Hdl~1k^VrM_RlHE)K&R+S!uMq-Xu0S~w0XHD1Z`HvO8j%NYW%|xn-`~~44Dn+$-#{+Kz#@U4!_n-+>I+W%2EKw`1dwLj{N>p@RaN&2EAW5g(kke+QjX%9Q{wgUw4CQq(PJ1YcM~v%LE&Vt=H(-<>+=&hJWW7LG(_mK1dka9W_M=6EC8zqnUk=4KtT>Jkvc~03<pZ^`u8o&+3qNkh~=(YV^WyjWXaS?xiJ0K2~z-a8OpzJi##jCb-M1oAfqzu(^p{nXr>+6+-M;m>dw;`e|4k(9}|~<&6e$YVs>xq#9a1)#L6N+@pupHLux|Hb;?4yy!uuW`LEb9gA?Pv9H7iS5u-L^)Twm*HLhwfwfZH=GkIe{IG}_13s{)KOIb$$pi4wMJdq<x_h!3fN-oj$H)FE(@%#T262gW2sVe8*@+VPT&aS>0U4b=DxVo#A60jmGXJ#;$kh{2ht}ijevBp)lHhB&!Xsz#&+oU3E%0O=^kbHR<4t5J-=?+i`MctU=d#mJwB9G7T!|X&adYVzG*+VrJZ+9~6+f4CSjb06Idc&|xg^0fKna~oQZRmlOK>bS(Y_XUSsM<1ilrfzi|9AOWAR1*TS2yx*s7w7x_fUykDy0;^-mn~r+;_iIA^HrCrX)s2C|rNxeDqhm!j}f-$CsgNc7F``*u+W$rsfgNS={dx<(io;>tk~OTw-pf(nRwM~uvP(I(?w<|`KSlt4LTi}1=q^q*fJ%<LW6=~}p<pC7#>1JKSg)+D~y+}h9MvIWGGCFaB#O@>+Fd;}_*sP4&tJM8^>#aa8F_gp<G`+TUCT0snHbW2n!Owe(ElTP;SBhB+S*-8O1V+CP}KBN$FEdTeGKvqP7wig4vjSqu@{sk5FUC#XeQ%An$UxLvlu4tj9{LALf%JB0;$LocPtRbCC)^THSB9uKD44g>tKTOjBu@3*Tu5!o42vqlz^2G#(jTXVg1iIfLpM=1Q#)&K%2^n1j8H+n;Iw_B%8^CmlAH0{Q;9dfLttcD3C6IuU2yMfO9ADuG3qH^|DHEkBD*>)?P_bV`lUcT}2{XN{xIlzl<fxkUGGWL0%fk#hb+hyAn!f@9Xb>X7ho@nDS_dMtUKP=)NR^=;79*YtZGyZaXt6#JA}EY>9Lq3hwonoLL5{^84;vMAFHgay%r><3BEq;9I6)KJg9ofHYmU%y<_oqAnekBQd`+B@S<VgKhv})raEVx$y-DV@qXO4B2d${#qFF-iO+NV7m22_UrDR15zf3*!Dgg11-fM!bBp;+^ej*D6ke69#i8-J3+5fmHpQJZ`RxAgD_8J5M!F=oi6%eQ$D~U~oDBrW1_*kj)T%ut82Ls<#4Q(OFK;TqkDmtTkh`c^g2I&|>DcVAPdC>oY{y%*SCV@tX;wzIgkAVP%0-7^B6RC5@glc9JtOVy{BzOFcC)%|QPaSC2+Okaer~m_Uu!AG`8i~$~g_|7)bZFEyEu^v<_H}hagX8zI2#CF~9tVfEF0l0}sDjG(@2BZYwngSOP_oyn3we3DWrPURQU$Pa8Oz}baxb8AT36%WpJuAygVTCX;4{)%ZX+75XdefDmZshtVPO42V8&8GAo9=2pzes9;f+|3g&RIgoscJ=3v~XV<t1=+0@A)QJ@)WjG$XtThK>~SeC$Vf5y|k@H{n%dTi!37u-Q}`?@@}SdmJE9NfM_{R@sMQ6IFd_KaUiOQ*erdxZ}!D6~Vw&YY?R2XsdgDO~wzt4A*?DD2KfeW!Ws@LpeA_yaBc!On<dgTvmYDc&lYn)La@;2ynIG2kBV{g}0@Ms#mvP&p^MsQ7Egkp&{u~uu46OzeB$;{e)_%i*fjpae{)2mz0(%yI{j8g0T4SzPM%faxoF;SSK5D?t@j%J5gZscSIw%BU%pNne&pFvsmU2-5s>L-fO;blpY&MT`X*9GkHJZw9!m-h9p;*$&Q#~Vud|9KE8Xn?JzDb0QsF`D%^{u+G4Dg{)M!XY$R*3NG<CGS>w6%2^WGy2we`(LFttfBa9Zsc3~DGN{pr478|7J@C+*}?8QVIGcftU1Aj9Vki63L)OKq$+XOu9OoH?|1@UWtJpLGnv2!XfK?<#Z;67AfjWe^0wTV6iacP=Gh9#^c?#s9G?6rE(0e_|74OLpfZM{*K%|6Wj-;nIG32L&@$wPMY1jzvnX{ZSvGG{aAc71bDv_U+qk~4}GUPqAy>EPxeTr5F?_ds7&dKfP8hI(i--zByC*nlC9E9Wf8?!p`1DI$Z19Z81+c{3n;a#1Ms;g)YkP+#4G7`koV=lEc^FhOG8Ep=e+8(~2Fk&mjGn3pyV1#u&w*orew<^UCUfN89B$#zE0aE|D%KStJU-^7WvMlSd%@9;?9Cn0OaP(^gkuY`8#anBHg#uJ<^II)_Nt!gYlCfYYAZ2rw*GxN_Ov(Fmib8gC47W{`5F{yK|wZMu4h%~vwC<JZDy-Ua)T~n~ofMD$Wh{(ZwfFcy(gK9pZV*yeh;uX?EWjx%b><k~=|5V<pn56;JWYV;yd>1+4U<rJAqI{G8jioV+C|d7jo-iw29FKl)<DFWRaJWa<V)5V{zI}g3bE*g5|4EgxTQ9}L%t(#Jrh@O#)Y$-e^CtAV&di?lw1*es`T~-0{421fAYDF3DHBOG2m>wxO`;q7>KHh$GkK_`X1I9y7CW)Q;qWnp_8-Q>FiY1&vG^><g45tNG{AWfrtb4dToxs1FFMw;^U7gZ42T~oMj98KRFL;KVKJY(DldNs!Sf3TCeoDz+O(3Yx1%|#I8y)k$jOgn5MLu5`C$Ay-g3b9ei+iQjM}rDMwn@zGoA%>6jx<<4u(}(R<ORxFLw)H{jWqMMPQ+VFslG&$2ekEL7p|2r4?PXQkPc{){U?@l$9h}dq0t67h9@T=z7UAi6fnV#3+3+>D-7t77{$#X}VesQ%<VPF)LyIAZRZF<CN!kh>)k8q$VVejwcWCazkf$8SyVIbB@m{kR-L>-TGs9$Qk~1%<?G6&5YV-hIVYW+foXB-%FH=upwkS$XbE>wiEqoYDW6)eEtRwY72ws=O=S|wlrw#$(;)oS?dQ?w|13x+Xm5z<oOGX(r7B<QwXBIQWYNDWmUO|dj;wlE34$Hq@Q_SZ5$kFaMd6cB0v7!wo($=)>Q#?jz78sNv_XHnU1L`<gEU`<!{AzV%MRZp8k-*C8+Q;(?%uQF-Qv4uv9x@*dzs%kyPBbZT#ibx%P}3n_Nxbfbw*{W+USJ;ocQG^Cm%{MmFc*IXMgB&RMrAO;l5>)5dD`?$S#A$N(m}e0@#?gRKFv3Eo6YFc^OmJZ&ipj#<q}+x``sS_GAQ(og}BLyvrDmt$E$Z68#w9GWW;i$R%@KFE|YRehH`E?so{i^vR%54Bv}HZWMRZ7kqZmY-5Au615IC}i=9tCdQdBO7xwh~{gW2qngoLyr>A!hzu<Fi>W!lLG)Z-{dIvVX|7px^8l?A!d#)6imsU9POc)H5sdr3=0zZOxU29b&ka6eMi@xoEoX+o#||wm2mTr2*zYHPb$epS?XV<iRL7WfFy??$=O)arI*s3aTTwSbR18MawNBHivg^U7Nmp5!PAY9uyse}*LfE{K}q)DhI38(w&9=8ih=AdiVjXlBpu3~b;L>1QEvJq9T}~IZo!vJ-mv0M?vZp{p$lx}0m28TOOT`ac}+TW|0^he`taoyrK2Jj<oi#A*aDfLiiw^<ZnviK?@B@^GG_dT{ffsk{|pu`vjLH8w1q@6>kRQ{Kx{WMu;vmKvt7g9pFO{7V(%PC$JWps7=g8=#i~9B5d<YzC*%z%d&PA9Ssirlqb-PU3`I_d)_MrqYvJdc4r=>{${y;bgFP>(;z{+%+;oVqmZ_Bh!<UwJ|7uS1ZILDr;LKM?ZVBbvv1j<|a7^0#nn!E2<MjWV<2Z=W%vhd@rkf^*5O%dyYDc5^9DLCp5uYO`d@|{9tD_-9evn>2{qTTPfx=QpE(ku!wdC&ctxn%GNf#9V8<4b2hG<YtjzgD;pBl&z`WB;y8SgHCQUS5+@(<TwUj0#f@t5v=E6@zE?E0oaZGDfbB?gnhlm!iMg1rP&-UNC+7UAl$kncDW0BU|keT8<emaI{4x+?_KevVd?hk7K=pBj$Hq`I?E-Q-jzu&r?m2(WpYq}w@Oyj)n8yqCJ*V#c!3LJC8M8MK3Dh*}qNtLz0>Gt?R$gw?3c49?K}AO|5U=A%&DZ;%Ug*dE#RR4qxeqE%UeViQN$s|I;!?KfIu^xp|~V3>sH%wt-ke|~T9Enhv9tN_A+l@P@WLss(efz^^$(0J6=WuZp)e$F^Cv_uZIe%};NMlvaG05T2@`LeYy*UEw!^5vW)jX4R^X9Lz3(Q8D?r^|b-M@A71KLWF#f#}_rhTmXXgW$^k5?qlf>~BN`RgGd#AcTrDR4!B*GNGY)kV(HH3gs)lw)C+ktF0{=Kp5W!ccw_Q$k3PNFvPz_gQAI4(m%$*I9;U;OZqU}wR$ant|0rvvSFRZRcV$=1ZofYtNg+Xt#2`b?OE=3Y#(|BteSvg2~@qbNBn-pVaXV$-YP0s)=NLvFi{FcS8yq=TtcPrsKN5HHAANw><pU8%0~}z7$-kBHK_EwujFU?Z!?apGC_~{lr$nu2%=~5!F-r(KQ|E#?f}Icf{~BUrFqZE2B*Q};jpwGKa!3fiZWb5;<h75GR>ZE^kUY@{(6YI;v*1^`~;6Ves^!sm7NK=7(!u;=?x;Vw=NtiU3kl8i;`nESyywij?e?cm^cbu<$tT?mSI&*BCt{}`*cdPF6WIFtCvu*)KENHGsCLuPc-y@P1V~dqA`T2^B0&F!pN5SH6hO8wkZ!KT|?4%N~3U88ThvO$p1AbZDtX*zhnZAtrU}yTpo7P+s`d23}<%qikS`MYq_A?ES5?u6M+aHAwjV+Y<YS>uML%nH#dGzP$od44G+b7%NZGwzz-}lmx(!Zom5kpP^m~w>1z0M(t%$y@2zrfook~I;uL(<c!tgaxLkuhwkTXZZB0sPE9JXG5R_|}<U*u*O?^@rI7vj@LDju%Q2`27!)MraE<(FI1S3Z(V$}-39;#ft;Vr)DwYwx_-fbis=p{oQ`FmK%-F=GsQ%2$M1A*?hDZ%!82Dt2ZkebQe4r58!wR+YwU@|JMC2j8wc(;j+uY?ddD6XTLC!DZgPF~fub2EME<6-@Q4tn;xQM)lO6>JI>Iy}>!fpGCdjxSsBIpuNYfn7Zz!gM?P=rG#}T0=OqqErTm7@nj>0}gd-F!flPj>hcDK{45(*S7)WsR)Du0<FX2YJ#5g+6zci7EJ+I=!Vi5PD@RY<*M1<4Di7MsdwLf6e5<c+0Ropv>|a7?sR$Yty9AmC2R>kK1FtXn4&J$2Z30OOzC+qX=~VYf7M?h{vg~^R6er<+VWpzP2STs8abWFouA-;FdC}PETXA%4_{oG$o9`X;lBa>sTj-!O`9eFCiJUcd@z3qz^Ivit;XRS#dpwNd@&s=KM#@0@f&<InH6xya2T;4{j@j(hcT>e<Q2g!A#2?0M33&&y5-?Uh+~}_zP8wBR6))xv%OvqF%kI96`nhs@D;FRnbOpF>&t<##R;{}f+)$3>#*JRx~I9DR#L-}_%h8BqpW;e=>JUQps$mH7<f*-TVRAe+$;%NHGTSN^(HUW(Vlk1=1pDwYb-h-dE?f8(Y#K3g$k9z5AO0id>ag{G)Ws#3!EUp6tRan+C?<J<;|8^zi4s4H*dF}w2&WvzVk-_pixBnegVfXgn(I-_O?1cqx)qaAi)PiGM+{RAH{X$q>&U6O7?C?1M_`TD#cg@wFpdNWc6|c_2;)gcEL1pbWzh@>b6lbfm(NCH+>+L015K~VbK)8V)nLr`PAgtnh4aQAO-@~hlKL}sKg--Rx^NxD(EbJS(gaRUI3zWGyA|v_LMhfc>fM1!1q$kEi*LGx=>6)xs`RHeQr4+D52CdPW7|6#WI#+R;C`8u`<q72>3JH3N5~6HXY@d?rAxll^TEg&Y>9!0p2tfsavin!R9Is9UK<n*ZV|@p`w#o)tccBz2M$B@gWx&tS-F+A2AcD3KPaRR{e_X9u6n#o)Z;Aat|AaH=hpC;muLzCh{-~{&#_JPj%j-aLZh<r}P%9Z_66Hv%6rya$4A;w9Pzby|@#J@hzz6`)5uUp@2UWXak{D?NBHnA2GTBqGf+VJ-a32v_M{kz5$pWz41kh$Pcu|lRVOCDD)DbDWKuhangrE=nFbIij+QhjduGf3Ab&<QR+h1w<Y9qX}WM1w3?Y4>TD&#)vDk0jKegO1#Pg4JPW0C)QbC*g)*KLE=!ViW@1pwRs;$qx*Ew>SXUrI2kGMc!R}q{jly}bGL1wcEIH{JWP<9lMXpy54xKZt*Ng={GJ|6}Z%lQ%;_KOY8I#m0ih3syRgo9e&u1x&J7DUhxdhCX@TWR4$x}M0er^UDjmCs=#4r+O<wC${xv%uBP_&(v%#a|UU3s{wB2UxaEY!9d)8=~BOe+VRh7jfYIFG^bDC6BU!|w(jF4DYFfdn<AdU?RU$|ux}`{Izg^PJFvyTNk;-g(P(e!rAh=~9F~gM5$|__nHQ)ULW*w%{*rgP%h-Edb8ykM#L{jy<dldEtAg=C~{+!F|7g>S}exV$;oDWvi*P+pBWWi(zRwd)%a#d@NVVTa1FfP=5sGW?F=bOqP-3m<!Tu2;je;Pr1j@))%N2xsqo^a_FOL|E>}VVjkv!w9(=oIx)gRE`kyq`Sk7jRydkS5E14(NH-;io0+Ykp4QpIrC~o{^MAQ9eTkI4PEo4C3Wd{U=ZB+0djNed$WkfTg*IR_%op$Y9<_(dVPmc74V|?kmh^bRT`^J^|Bpd;)zKhh4U`^%i<Emw6fQADAiduL@M|VEJyAmh%rc_O#-*F{VVOCD+~JHYv{Uu>38H%EW;s2>zGm~k`$s&7$vYf*+l(Uc(Uxw7ARGGDmoEqI9S2X<@?IbKRk)~ZRG0#arCc6A@NA0OERscoG9mF>snOW<lOb-d)flY&5H%UnJhX9~0|1qi^Mam+Le+2j0g$CFX=mj3rcE;ar-5hSW#A#y0oeh>0rZ-W^4e|q<83(dolfhWTKJVt<EyXEs&yLGq^ey?G6s^Cw@KBfEj8k*bxkx!EKXIftB}8M>uGJDxAku+%4$_7leVhd&Au*w87fapprV>2U5j#3EUrYV=UKP4xuzbDs$AzzIo(vLIG0<unuy0EHWtaP=IrQTJJ%YuxUaj>!C84s7Ps$qzK4fpm!$1J56XqA2ZT+Cti;PJVxgs4?X!HUv?7W_Jgt|2v_^?A>`lO6RB&L3z=0vc^Y)hie7c7vt=BzY_l0}EDgojEY~idLfXzI3vUV&iCdJ$Na^y{YqEt%XPf?Wx!==&xc_))|>GajLl$$2)z9v+)7cwS(S&+&o9YzTyvP`0OE%Etg$ED;Y`%U`}63<?zX}PDBCTW^LAgNPQODtSuRGq4W1V=<fQ0bC`wsQJv#m{OeH$LyHl9uyzl!{1}l%&HZ<8rXwSStysW?qK5GZA%q2cS|M7b*kgYY5@X_?G(1`11)yYo&w$6O>?Qo-`u|%QS5Y5n2_5X-t%dg2zKu3C=k^4GBU7F<u5@7KB`Dy&&=dA@L%HP56iaV!*4wk>GKNh^P^s$sE9Xs8PTq-$4;ik~kD9d|=2p1aIOEPb;kiHjzpEyb?q(nFMelBVCwGs7pt*lf}@<)RK(lUsL5$wXGzhQB_W@*0l*wHjXl_RzMZcRcc9Qsp(;w6J#)P2N*D8Fq;Y!g^A#Xavf(Vl=Q3CQAv6k3WSY-uqtIdlX02lkCTW+(4CYZTwSX#dl;)>U{sA}qOuaIH$XN6${-lD8yWRe-zY<^*oW&l#eIjpa?1{z>nuCBg^LEKQ?%Pi=5Ep%Ejcg$Iiu4^^Sz<<>&uar?1!`iulOUJ%1G@z3`-S}sxV{$XTl+bs01Mo({Q128wydO5MI~pue>7d_13)2QWB<2)j$E|TMXcLeCw@w2&d^jU$T4}d!bM2Z0g>1p0@ptMx(DnQT)M+FHlsr4<Cku{or62=J9N3Fzlc5)f*7{M!&ag3?k)_)|(Ek9<9fjVFDge04IFvoDk<@{0YV^VIx&tui=8DMoVdunMl^MMLC;(^);&gyVuD%_?e^4OGigX<>HeZj@<@sSE-ifU<{3Sl2)-y4i_46+3SiA1bPh@4Wgjki^GNvyzViAK%hzU5VEnVC0m86=MLd(-LR@4{=nAZs_VTDkT;SqV{WQLim`Tla7Cr{C^!AN+~9yC*i|79qweXlHJQvPrJ6~1sb+sRHX-+9!m4$$pqvrddf@L26=<;VUs^1vMxxPKMj6=I9rXk#>%8%HxQ=$q*}}i(n*LT?Yv1Mdj)eANG>VB9YH3k8m;MBZv!#vaW-~h+cr#*!RZN0>@N$1YcN8hDIHqk9=WID!{Xo6b0X=+mve`$<aNOZ(j=ky_8F^C(eIeXB>yQp{+lV$UW5XhT-fgWNf26PjHYEHNMw<?^h)6aV8_`8KjLnAqDf=$V`1<DBQ|edio+9!HOxP;QXZ1C`<!bl7FOP0Bfe$HdInif=Qsg7@nT|U2$>g}fZb;|*1ulTI=k;90de+QdwzO&gi`PzA$(pB{WiHQnQ58d`VD;ucU0s=$5VYWT_+v%PpoV`fRT_!L|8O0RzG^7XEX(GLFj}(dvo7tgC7zKH>Pd*poL9s%#KeU{t&-F#+m8Y-2QQVA>Eq?`ct8vP676KzmgR2!JC!cGTf%?8qsyo4zNoaKjMADPW0cf#$#3-q=~f?#vY{-g``KUXxa(yXXf;w>Xq}&>n=}-nOWD7oBF2W?O)}c$p0KC&^CR5}{9pnh1PJysq)Qnz82&3yC7W_^uv9#_iHXXm!l#0TvJ?+a0>yPd9%i||D<aDh;*fr1ghNIop9+X4;1<ski!DG67Z1dtCNyx~V?xIN<@cj)jZ;R(M#_}RNi7?y+K{Ul?89m#6bbu*cBLx0&}v+T;nu+?P14<7mPdG`X()}$*pO){if2JFfj_$J<>=OfoHSc;w&g2%KJ2DbLLbF{@-tjKVmb5mgCyt-!JH|2R|lTpPX$UjUbW(ZDIO?qgbTbbjezx<5m5O~m;bRNCbTdc|8z^`#O6`JqLMIFpjl8t)YP)6l+G906k3teIX}V`|H1O75g#?)8py^uFY+P6IAh5)ZIrF8Lu_+|=#l<QlWj<{(89HaYYJ-8wnmWF=xTqagH!WEvRBT$kU7q^_rsb$OK&r_O@+CaJ9o16kzB7?2)QgoaV``>fttuw(L}-quw!Tye@=Io0jgO;ilqc43Bx#pVHmXFOp4q1IBhI_mJG^TTvr8VKGz`EmJjK}(}9uyTDHW)NDEr8at_0I6Nty-nVz!@8-C`VW!b0te5QRHLXBK+wzrxaJQq@>YRN`SMKh{3WI77-VGt0I(PV=Mc;W#AJZZpz3J*k3+2Jy&mx@WPV9cjg0tlSytd#iaDFHxG0FyufARrV8q|s<F5=o*o&=fzA_80+SHWYC7B?bS8K-=OO&wE}rpF{y8TysCfEs0qd7rg{wuP`SxYk(+Z6hIUgk-mv=UZ&KUInXHkh`yhOoh7X+QH7d9dDD_l4p9kwi53vr6_U?}HQvRn9>g=kyOS;45W4|0^6pL^x2Jn2TgB*&0#4h%D;HFUwWhKDlz=UvR{}VhL;xXXDmBVv<6K5p(>&eKPg~Om+7Jz_c?I6GbrV1m$sKhrDab~LJX7alvMX*={v?wkiALv0LNmx?0gG2NyaK?)i3*uUm9MA?7(ZFu%cHy?vRIl?e$@>%M-%dU_j_r>cZCg4Avee`yC!1pvArJLYcua6bP#^aH2p+5FzBv2M%F`(UUli-A{A7j*1$Vb@$~=H)kKpYq<MR=at7No@RsS5t`_TRyM*Vd&X5^bb5<)2Y|qZ-i(fh+>H<9BY1bKTsmZM)yfx~ASvQ7n{O-i?h6?P&tlTtV?j;NS0q#lB9V3|fFfmo6FiCSpY=iy`hmpf=l`A6&ORQ_^_Wbkvwif&#uGhHR@n#1Gg1MV<7B!O!Yo^<Pw;pM6)&H3GB<R$h5!z|ka-Kf{HN)6%N0dFlWzDR9g)PU)7M5{>E0ehW9?~uVNyRZk@Be9cYR4tiWf)*DG0vd26^4meBY@L;dnc;!hwXT}Lbv$pBaCwk5qs#D%ezJA#g_rB{qV6%eh*o2aRxVfY};1XfKC4sQe#(VuAXQX`>u10ca)trDT3$G=O&mgO<Zo6Xd4dDL&k&ej^&2`2irfboGGHe4n+Ye=~Ym(g{?6gv~}R2F1ChJxt!L=*xgg)aiTD^DhQR|EORxkW8?Lxj72muI5Z%LL2Vi4t#jjuJMT|YOs>t+1q02$Ma`MhYwT=EH%!!^qv8+?pN5!G_66@+N6Yl`6IfMc&qt>gWm+Tx(Dq<dOJ=B+W6;LVqxj4W&H_3J`*Dbsjgohrr$?k-*$$Jbmr?9jE#P;3KU+o&@BVy{bn2DCc0^5NuIs@RGFNEpCox*f2R%R5;diFaF&<}(Qdg#)e`59p3Mo_RDI1xjIfswe6gZf)$nJ=T!3u~n*py9J+_!9XekL#2_p1iWfAH>8u$4nJ@H1jB$>cJIIviWqRB3m@>UdL{;e>T7cGnA?sKRP%1(8tUSBq+(UJly**T8^Y;i+D08nq)McP#1vb3bAp={D;vD&1;Esv#j5XGDYnd&}Uew2KVA`_~w$zNA8AiBDpbRm+os7jddB_m9qGXUBF@H5Gq~e_O@6Wsjbf<-UIjdJXqAqIAhI0kn{=^qdL%rVDo*9RqNMM;#&=uaLVu{caK?%)MF!G&)`sWoCr`#^ku^R8qCbMfLFkm(s)e4RljP@3!>O%M@g8`k{XTD6@zlowjS8k4w~)nu}^fuiNY-<RW9r(8PwdVI6ji5Y;9GHl;B}>r7mKi5M3efHJlzbzA=Mnu-1kkCC^Ka}P-KaHyS~f<Hsxq=4-0Eza=BoCPFFzdN^T!spXh3N=wA-B}g7`%|7rj-ERJKq~%^(#C{44@WH$$+{9kA`&3k&{GEixx&j7PH3i7+5sZzz^n*wiz6O{mQ>o&8^92t`iP)hf3-s0l@)wo^{%F0UcCC!H%vH{5guCsG~yXDjWc~G0KOD}3c>0E?L!BoZAn}rQmB$-@k|K!Y#ISTx=3}~=uF=z3`%wcB9EI4RDJbabUs^+#JK;4b-(yZCG~x3Nhg^og!gp9`51w6u}D-?!kH=#*^u=V5B<rhLcW32giYjVkkf&I2D8EjLY@-puM`6~K&a7XzaW+Na?8h}7Ec*jD!Lh&U1`m+b<33D2n4nk92pkP@Zi>sYLAK*V)1$?H!!KVX>j8lk<5WO0f^<8EJ@=21qNzru}-xSkcN}T{jb>N#pnnuBSfL*Raopt3p5y?9URKLz-y>1#@>cTI7f|mEp6HZOS6>M4UbO@qFb%Seyvd)o!7=xe(OV?PB^1~hrV2lLD&9PC_AP|vpll((UH9rZf89?Mep;=U-(O%146+<RKe2EU$0}rghEYym;{t@ZxCD{Ynq{&I4uOU;(5=p%~4(K#}HkNZB@NkcM`;J;?KqyP+Rt19w7%4`<b--bgu6OUBfj*G^e52s|{Cyt$ucoU^W#K-E&RDe6E`p-z<cEW<2{m*hct%FrSy`B=A}SD<>Ui*3L@q`cy1xo(xn{JU_E|1xm%4;&>s~B1DivG?)kUdo2G9x!iG3odYehS5S7vNk?<|4qwH_XhE#I9L2vfX&9{9B5UEO=`^1~8zS#CIFQ?&R1_l&a647h=}R@p1z5G$Yk2h4a+5$=m(rjnPh=!EdAO&tpQ{)~+9)}I#CB*1PgohE{z=S{=K!f&h|=X=dN`&qYgp!kpd-~zC0sQ^Ve-<&>pAIi5RUFb1G(qb`b$H)NPrO8Rwh?0`EY(5uE7F)a2T~<x6JKJR@>dRKBpaM1f6jI5I_5o9Zg?aIsFG^bez;@c%-)|o9`EBv1&bv(qIfZs+2E8A@>%Ew1Gf)kSs<V+DTcQYHDC0m)SbpHI7@ea52`n>h|Oo!xKgZD)&QUG8-~?L(L=p#@7m`JGIpFX>v$7;|Zb#!IXn7DjbN@+*V`z;dwmUhx)B|M3$5Y63K%Au5+|ZTYo7;MU6-2M&ia+Q0x~VGGNqBno$Vpo4$~jMSq4$pTUpNIUf4H9L^t*@rv&pZ|3n+=Xm2ZbUbNDbiC-s|35t@BL{$sosw01lNV7$%2<8l`IX1m|Hq?d2~{cUl=nc~KHFHE59aCNdtt$(ct<5D&kJ4i&=*H3WGaQru3;}{I3axn87LemLQ-($@d@6hX4Uf`uG%B<X!H?0Lv&>Np}3{$<JDR&DPvR;emmG+mKX4E^VxR+;oil#5V+hF`!*bHjOc#9vs8bB{=lrGt8g{7y_0)4VC!wkC>9TAVtGrCOu-C|9V`L4s0CzQWb*utmFl;KhV3a#%0jx(`RGI&n%c>U8WU_<yx&WgJNCm|WKQ|JE`1;X6EO*cd<{P98hop704CV|&Ki?w(~y}KGt-Ws#M0zQ4Bn4<E_BH05Z8RG(7*^n&{WC=lfkIHyo>VD*}$RmO92C0m=k;t>}ujcAv=W8%#-BAxJMw7e!su>3HF|;a#XEEL#7;NjnPguIZJ+rn%I$IltHWal#a}vn)Hc(=sY+bAL7#tRjMZJ$Lq}!0vRCfJb_fAi>sWik6N14AP28k{TNPhcSO^x#SspfHRN%72hQUHAHd<tip&<~scBVdH#KWkZf1*C)VsDnm>xIVB#pSz4oD0{p-Ci{d%d^WkgS~$q)tMEqZpyay&?Q6;zo$QzATh)Jl0WYr(?{@z=Lre;5P$L+8~8G7^M+m<s)RC5(kNzXcUh(r<>3cu@S!*l3FORfy&Yuxr1(nvTW|iQ6q^s0Hul$nA(&Rs(8QU6-cpA!$fpU<`xe|9B-uZ^x#6g^ME)ASe!P(K;usW0qMK0K51whdfa%+c)mW4Ul55df-rkAtj!@7pa%#PC{ztnJ~Mi08Ct?+z9bNd3B%+T4dR2|=?I^}3x@`(fce5&DPv+*=6<sbpPHSpvJmvQ2%E?^9`_zlX(MF~u0kDj5(L7&YJkw-DQ_)j@vD?V#>_=J%-|E<vpJDbMoo{sjd-5(s4UYkSg7;`GpjU;)$i3T{a$>RI$et~B@la|c_O=GH3e~*Un%?G`{Zw{un?-x{n!xTn~=dnX&A4KKw$hPicyLi>3@V0It?3O$srs>b-&_x>ZY=&jvOi}zlC;;%LF!nYNxN{s?bbuRd)3N`~R$pg_Y_FAJx$>O7-3@)FlC-@2DH*UG&85?nD@gN6-hlcg@DKYNK3{wqcou4xE$1NZf#ilJa{3ZFit0XzU%%EGSI$?kxW|8{=nr<96f-v^giiVHOms1y6!#G<}SSlr{tc&gN{6Vh(V8X(lVsTcWotQ+o0{CbDVEL(~}-lgtmQ@&Zk8nWcg0?DRxs4b|Ydq#l$wuC&VDv`)u&i4^$+7!-dTM0%6)WLi_)tP8L*<1}*%Du<sQo5qE8X+0Rvp1jOCVp9->dHPVA8TDnMcG&Q=$aXJ$p7|131ThaM_TQQF;IkJZR2B<+Lq1Zh%{R&%9)Em#6b)__K3xd$M9_UvzT5R{ysA79(r|uj>%^5-?`h*ySJrd^<)^Z1lt0Qsk+6@(EgZ&`B;ThyU$PigcXAlk0JMNG2yU^^;Rf8G5<~gXD_h_M1ydE(R<S%ug$38j?GM`0)$g>QSwNE0)n`Rlo<5Op%scK%2l8;x*;V0OOF%~RNr}YHrn%XS4XD<xFkZvoO&Hx;tNKg#q?^2Lc{n2}c@?Bf(?hyklcY;HaPC9tI!{7)ouC2Jf-0;hOm`nWBws;m?*RlcL1=?%d78DqHFt@w&)Qc6U@})!gi$Bc2DYF(Z4<Z>NQbrzH}iA>Cx}5C(k6^PT(${&UCN1LlLrPs+=gSS+ZRY46Qggs7o3?eVB}3<72YA^_ZonMuJ_|CiJ7^`+{lUay93M|1#RP{a}RT_LrEC>2P*K;Pd;oIvtJ~aoyA<z_1nV|BW=8BME^`NU#==0Z}O-9kVp~1YfXT}RnvYQtt_W`C-=uYw$kcW`ClTUK9FOlnp}jR76az!+mulUoBby?L>WxLr=BDQZTuHwR6u1pWtQH@?}IMlpPF7pG6E(n{w7&?J4P;g7?O7stf78mlBawu^Od32Q|<CayQjM9o;*aiMRr9^-oOxV%?VRM_hg7z^7ouoJHJsN3n`c^i!JZyOHoG2_`zbI%*y6ugBU*YhIT}c0bhM2?TO?90-45CRFh=^D9^@nAXroy9KzF%G!PFJSZeFuYE`=@mMoq96Gq4nPa{(LKJKMz620{77Q6jfW1#G~9avxizk~KlZ@#()C#kI$k{942#MUcI)8(WuJBwNTq8zwQI$d04ZC%J00l^^5RnluK^y=ST7jBiTWjSrJ*dz}jkgmtU=l1$YM7YJV<T4wyDOkODt<$`di=fJF*m=TF90Qu&vOC=qda2IdB^%?m^0^XrUP6I}@z4pdtPy77g{UhY7`5y+?9r{bIzT#g2IURLYFBBFloI>p+-CZtrDCj;%k54*v!c8Ejw;;=yXXIn(Co#J=uT{8DrN^2QVLZ4gR@f%z<ZFm?}2CkY=qCI{dIX~;rih`+;Sv;3p`01J&5GuHuVnsIT8@7+v}eWlIgMLGgow)$y39}AJ++{%hV1e=qNWKfk0&NEr7*#{#EKq<|E9mfuG*tG~9t9bH*N2o8R?kiiq(D#Af$XqgaYd8iYwo;-1b=*a9W9gQY4gb6U=zT;2V055321!+C(Lq({(d`GE3YDhYxPtOJp%FR513;AT4tLTS%Okyg7t2BJ-gOujU65ep~w@tx|F7=u?A@w}{ZS_~kaQbR5r;_vuLVil>ufsqiA`J_&@77b_(0u0KTuisL=yDX=?_?%FZ#sk)ZRy;A6OSUD;H@5x2UZCD}#YzFNi&_n9m_)Zjq9uQfQh<z34+sbk7f%$O{!uBye-7EPv(~8Gnf+^#jK!{HUVtCRYP2f@K#VSw`-mL_M<_<13^)QLHZnFQ*6kIop0sS7oUwA{y@5?;%%0v^fgK97+<QJ5s>j>2Fk#TfisU~FH;EHCx3q$4T!j?rz!NnZ?s-Hj&#`w*o<p?dreTE86G&q~5z_0|Gds&-j9NF9{NL_P79kg0RU76gqSrtbk9Nlb<YSX{YB(iHgQuYSN9Mi?C7`WaC$oZ=`+ViX>d_J&c@2NxL2666BW|?Pj@a-Mji?jV#*K6hKXzqdz0mbEwMHqe2h-2@O~UAeX0ieB7PH$P>D8MGWP&TI%~f{o&4lb45(AWHFLU_|n;D=yQtT}1&R9jsEQKTFnJbMO#;nX-=Xtul*BlT=P@VQSa`&|Q<<z!D=R9cvMv5c`he0LlZJ*bG#2q5gtJ&$ocXbk2l9Wxo!pWE6b_uR=%F_tQ>Bq#N(dpk)lyOlA5JY$=^x^tzcgE&F@)j_|q_b}}oX$wa3ED6HFHLG*3v9LUb@%f$C0r6_e=?M13~#euj?S=3S!^vI2ulvp?@iS;YgB}?)8dQnxy2}wtr0X{TeMD9MLeq2s4G|p2+!H{Xsr4<U8;g+VJKE_YebAh0Um0UqGUm_K|f`}YguDpD0EGjEKM|yM}cRES-bN}LN}UTG;notM2cdt*Q%>eL?_y)zcC1XqGay~XhD0pmN74wu-_T!snDt2*6Dw2KdAm?GXj8LPoJjOrGP(-v9>^t{8c`XXS#F&9S8#I9M1EYprziHyH7f3nk*ejUj{Wb?_u68(^y{o9S6j4n4fvNSt)IbW(svdy$??!_{)^<9WqZ%Rl%4*C<R#E6>k9<)j46N4Mp@gt_%n<80F@ijo4t;`xF4{u@faQWoep#di1M)anEVt{`68jTwY5n-MZAbqNG0>ZX!G8TY0b&8sWRVN|6~JI=xN~Eb_e?5I_rD++Xsp=97;Ps7OszO#anWC5q(wfk|l@EgMQcTXJ{e=2VheOe&0oL)cn7^jbLDlNLLTZ0#ckTh9oFgP+(egzakd>UpmDAs%m7Yw|=G9l}pswS&;KxADmq$*WGCE{`pUh$qtQz845BtIpsJI)zcX;5#tIv_-M3ayA=uI?X(8ypP2YtUu~19l}xlaE!3w1E`)GY&=`v28?z;40gYsl(Y_HR9QCCP(mfi0z$pBsj;VizC0hG3Y1jt6@_*Aw3L}>7d>euDh@i=t^QoCP;p*Jp=yit8F$nW#pvh7`jM=oC$(1SIJiiIM&>)Vd#?WPPa$m)A~N@s>;Nq&PTYn?RC2~1@{kJe_Uco2)P$T!B;fN7uR<i$!*sae?b@@)Us4?I?(&@Dx40E*t9}7H`8K)Y^*8V{W{t$Rm31GuDCNZiR=Fjp1^!Z%94~;7_l?BwqLM2p>7=aN%idvf7d>2eNAB<;oSI()^Sy5PJseqVn(1*1j@1jfp*ld5*N-hNG+OAG_np7Pkw6k~QmQWo_NMs;aDnONLl!vO!4lOt;9^hk$`rADw4PXOq!9fAxpk@GpX_79y(99}qQ5yp1GYzKrJQCRC@bD3wBnI9Run2so?0yiG?2FO^l3mu>^2Jaov`<4n5yh>4Ah75$RSiD-KQV@_&nqw{i`Z8jGo*VPJ&<nh~Bob3}gO^B35}d9y)Is!`lD-+@1=xqXXQ;fpYp*J4@q$sP@o`KscHdlCkF8BWe3m?{i)aTb{2W^pSkBq^xp#<Xw%Q?=6PI$$cUo@aIej`Ia(z)(7)j+=XaUKm}XM7%4Tv{WR;N*R^zLX5q=d1wAJOu5s#ybo%_AK;yC~uPxWEDg=MU5*}aJmOERjVeUkhAU_*lVx=<R#)uf<KB-Nq&IZJri295C`a;KCNMRL{aZoy(OKu!bkweU?ckW5vJw7GFf)na#!tYumB}A6{JT~MVKf0Vq1m1l;yXy&<zzqyS!w(N>%L2;3>X946V0^Hi2~LktdBvhD0R*LM4+(E|-956TdOh{ldje8p4I#tF$A=eo*^8poFVpXFvjG<jKvPV%&A(QLkLQ`!u{)MHo21UAvCfyA`5=a%vk>qol;-dqaPpvmP;xaXI2CU77vZ}GgzLKSo=8-2stBmR3XQ+y)KZPDNVxGYG6m0Sb2`^~D%G8Bh5SLMz!t^CX<bP1!nmz2y-w}}@nPwR7A>{80uxI*4)QZWD1+R9k2NVIIYH8)+BY@(iNK@+U^`0^UVs!4fO)X%u}&1_6R{miYl!*~Mer_bLpq^Z$=PQ(!RW1dw$`6q<ILB@<!GUzi!O{b+19Y%$FFr|3#5#SGG)JNgZEW%;avYTW}FNP;oPGz4sKsGYk7bZV-fkk%Yth6R7?OSQ5^LNMm{1MIx_Pt^8`8m;U;nMzBZ3_uk^G!kuKV6>KsR44nHVwAv)IFQUP;f(tRFMFr-n`Vs}s!aS|-M2KRGxHF+zNf|{Qr@j};H*qRF6y<0KmtAUt+$L($&2od-^pC5T*CMU|qc0GU`I#)4=squTa>_P8<*!!Jw6@6ql%X^K9&(@+-zRRrQf}U&}*2XO5K>vuIMOUPHq#wJ9UV;Ij3V!!aUlWaanjuX_li(I<d?9~+`J)Ktto=2|rx4yt@ld%60rCsqNZkcrB_87NBsrxz4J4;O8n^_Xv?=O%Bog0??n3m}paD^7DN$}hs*pRAnvDr1H%^kcF;3XzjLv8Q6vWgo)}ZMe$#}Z82;m4JGkH0ylm+7q%sqH!z<n@4+}uNlEYEh-qt2hB%5pU`maJdo7Nw!U$Y)!=&yK}nu++yrF&QhS6swrv$6`)&7~s)DxQH{&vc~NfY{Y$n=HhR*mqjK!dtz+esG9PkBLa&!n+wCXkoM8amo%u0(CVIo6g~lkG(tfT0Fm;g`5~k#1igu`#{yK@07zN`>?43%ACHf}X~(#mWiy+jI-e<%oHHop3$-4ULk9>1rQE}v<>J&)KvnOEOP#|Fa+fBsp6ucUcum3dC_}Z2CvOVi0@bHyB%dXoL{4+RDRQc=;Fb~(YW`9#z*jkt(jy7$k;p2S6E;noG(O0iBaQqUTwo-<KN>mwaagdH?ov+g+*5*zmr_F8_U0#~DNm)=*o9`8j8LyexP!R}u8-%c5t|La$(JXtJ<-zyLe*#;lb~a;w5KL4qBJ(W=)k5M=;o9=@9+<C&)1N?BHNs0qQ0P+wpB}&n+md^bpt#x7hSzcSr-{wjz(LdFc}yP_d@vpp@zt3T{H1${*NLr8(u!E7~$F#z$m@mYVuqkRJ;dl|KuDmLnvAJ#(FN50OuT=Gh;_JM+^SubP|D_rSN!6N3<Y}vvTaD2C>55sg)+>Zey8|LvKtt53fKYORdKnZxsQTt&1PgC6iS%V1A`A<d#x^drJXejUYw>i>jbQW{*p(*%{*NsDz?)-@^6I2vAl)O95{Zwl~twbSiPKGV%bU;H^(tel_27BO+T>o>DaeIR<lRCJ7!m9+~k!m>94Jm_{jIiWG{J@A4QiA)|BKl2khVazl`v(>Ej|;4&iaBDFYN3?U#hM2N%(@00{B@3GAwaKeofRVo;S{GL*la9VyKe7#5oPQe*bg>|3&hqP*LUClu$TvIs<*s<7V81`@Rkcd>WX&K)GPDQJH+kW4_@2um`l#)#=?!|3~m?3#fSWF67^zPdok|SKa(P0)PB^OlAZm*wrKR|x5WoCn13`T=F*<E2?0L0$^mhTbY_u+mO4-N&-&qfI!lG14`WHRp52CX&guryo{^AdBRc0#DI@Oxl2>4!Ie=~__`B>uc}p5@@GXJk-E^<x*+!X8Mj?6IIXn;ulYw=nQQU6Oi?6CovF?tqlubJf3<VyjE1bBjQTNJ#UNX698iA|Hin{SFn7<gmiup`EC<2*A3tI@Y`jdmst0eY}+QKyS5BaDj2Wys@@Gn3*wY$oa9d^Z6iHEiHz@ZT{#lYS>ng&F=7fBt!d()ODpZ;_j>QX+$xM{}-m*eV2K@(ef58y>5&7vR$);aEFc`S*YU&ayh;Q$wd({?-7R>+DQU+N%Ne>-Kh{^J9MF<vJSsuEH1NDpbBLCis>57!cxMO{mDQA>6c0oEE!aA$RCuDT$}ybnMFv<Dc57aB7e;wLIi>eXo#Pr&Zdh_%-sA0%@G@{LX<%IW9dI(E<;x}P7yxtgcYPU;*WMMeKRzSblR^80XEe~OpKyXYN3Xef1+|;(DNE~CAbs|x0UobVQ)sTSwkre!~5HRjf&>&F~V<G5Ro$Mp`uC7MH8i9G)j-~<%M-7Zw$SK-q_#C|9SoM#+9-GJtkMHsrL_ft#{P-U)UM>1UVQk-7hspOrUp3B*$s8{nOwjgNLM=ycYK2dgbLyLP4;I@PhGMe?wq&%MX#(*?wB4a!7M3i;5lnCP7U0)G6d31Z2U6rI}}2zw&UR9q$3NjWEYii=a`Mg*LnLc*l!&iftXPibPV%#+;K>|EE4m>7Td@h@ImmwTi@x*6(1l5Q;ol&Y7jk%bg?0Byv?lg2ejwF_zg$c7vhW%C03wLZb1X696aWa0@M;D2T2$KRMXSIp=AGB(J&eystkb(9iLJ{%@nE^<L~%4J8kRICL4s&hHrj88xyrHF*tYkJDHd5qqS&6L}?O$F~z3o{fIcOw11JE4-`7g0E-q?z0(A;3i@h{+pWUU#%<VkVsX}?7ZHBIVA44&t>^gOheFvhStnLk@eaqC!mlu1ucS%0PP}dr#$L{O>Sk9vxw9mtEGw0ss^yZImveTGic~?78hKM6^Tfp4H97jwn5dSn77>_Ea`BlUG!6-h$fe1vXs;<w+<r0^LaY)$iiX`N(@4k-GI+p_QW$xuy<;RtkN~LT*;;^QoZ?qLK_FTMf>ILb+8WxkL#om%9u}EG?Ag*OYLOPPr;BeFXM-OH!|Q*o!uKmgGP;&JJWm1f4TL8aEb;|86!s+zAjQ&aX0MLH3ak#8r_r&t@hR6n`P?}yUpb7TTjACd#7UHMC}d$kr(cXLij5MdGo2?&23pqOyKau%;3-j-sU5v3yRVZjaC-=Xm`Gs>A&m@4rLkw_J&|-88AVD>hCZ%JuYcjo0s$X9J14J%j&?igeX{_gqW5BSz@bF4}eS__@lc+5^TTWZ6N#J6W2uK^VAFlZ<_dEX2zH4$}&O}3W)C)k_(nDTtcoHYCXfVA0X|~m`n8MmG2EE2P#3S(L4j>bA}onM*laL7Yet39sX<3Kgktq8Mf@Hz$Sq0i@<M^`vUhE>(p?f{LS+#H4^+~#LSH}#tqyrkO>1Wiif3qTQqrT8Ih{MGTu$CB`}+nYn1LVex<KNOMxL2FL6%{xl|03o=tQ+5HsjNss$-Tn^-(<aNIwFH+*$-gSG}R43?uAIPgEa|M*E?cq(Z?0Y`ef4PxV<Ab`Npz8gS+ZoDKo)g*pcO$kk_Hs)M_uxXYuHcCRuyDqM5*Z>CM{VV~9yK>e2+~@ZyDT!+WB~GgFp`%r7`V@S3LJLnp(X!MP_n6@Y=aNS_6S@J$+~xHv;1$JexJ7zt^A>UHF{{7v{GUo+GAlPYAR1yyQ##D6{2hk@ynju*(iOl%Ni%jPP!%1BT7{CM+erM$XkdVcooe&88JGZ1qXDE~L#4C`r%+ylu!SLO1Jlih_@5W}GiwRzn(@$6J%|HFTD6+~MY7;98f$`u?toe2v3fm^ndx;`0ZTZQ$JW}uBEX7o1=*r$#As4)GVh0A4BVrVP^_iYT~c$DZoBHo9Fl_I45V6)a=rZnC!eBmf-5SL8!CcBTFWY-77Va6DAJ8mF&PK%yf<i*jLH3J6}tHyaDqX^nq)?m1XN369|%Zs-|R70?WAX?hxW?v4jg{)Br$~XaWxA-@B}+syRgQNhe-tPx3iCZ-?WdwmsF;hzO#oDh&@@_8;S5i#F+9~SKvMJ;k<dOtX27PV$U`42Pd=PN3A<x9#kVwfZ927hD0Np-h54J5+DU@^<n}hVmUOiTel1YEtu@{##0pdt&`Tz-zNh)62M7unzRD+VLYW%65~`2QO*D!FAtVIYr{(dzY&MTL2ORmuP9Dtj##)^Hp4^I0kbh}z%}LBYX?9Rj~G!RhHq1&U1B%$t)M+Y@ewwVmApx9K<vO`4aOC9f}@j!FSU{fmUs&5u2DY7`qLDo&E{Iy$eFNBgCC?ZPWwz^@Wi7C(w_bYToKN8NB$VO6~fRMLZxJVd65DJ!)ty;;-BzlCqzp2fZ!>;Qj4IdQrV$~e5!Fl!lu!KnGsd{F2f<MMVb&O+XjQ=g?$MEGiQyuIc;izIJha+&Nd6Wj9zs+gxHBZwyFdQ%OFLrPfY6kK=7!r-%%1_cDJ_E|ItLo55*7}2?~_Vt&{gkbIdn&;-g$zOr1rSII&Vw5-z6Ywp-RfD4^rm2q~d8lAkheI|0W#bl4X(-OlWx#k;c=^|HBDnMP-i=I>&{4Ta+p<NO5-o{q}&abqbN+YvXVWRGJ!BGZoCBmgyBMMX(j>MK0?`sZFz@M1_rX&&F5`#=FA|2gm!qQOg{Jn@p#I}U~Ovr{=MAKt;>(2MMi1h0dCf|#Jb=qxiK6AyA8L@bQwu0CqOC~6~#D}3S^;a!?c?*GBM9@&$MVLr1Jum}~cJ6^v;oFx-h+LbJ?v8-2)i|!fIZN0;b^s~xi?55XU2EHczwDzdW(jy<XQviybPBck`+8wCp`UIzg7u5MvDu5gx{Az>EV{EpoW0AqFsve;qtJKa{LlK~*7j+~++lW*VEc6Rr62Kb<-f3n*KFkW<uQFtn(85_#l2lN9MO{kt6tjvz(gzEL9d96F!1O-LjK3UQ!#OTeZ4S+q(P^~Q=J$@5q}wbeX`5mWm$Cq$r)=4ZJ_rZ^YqVi>(9Fp>DqMgyTbRJqA?#47!}bhC5b*A%EjA}tY8FcaB%nH=#-_Yt@?F)aLPl-=NBb-+{?(23>Nk(-!Z2Pm#(Hdt7x`&W^s1$=_1<lGlw&o_OJU!y(G#|+L}e29O(KF!WWOy3e`rC=va}V4Xal)z&*k(&7n5-9QBzsR7_3nyEEwk^EZ&j^ZI1;uFk3j7>PkIz@e?Zd+%DMoAfY`^DvAT<&CW*^-I7WViEGlA29MJ0<$g~~JFW-;!JWbaY}-}AW|GbBT==LDQv4uu<-SQPo@Hgua#8;fRjW-y9%U_zg2liXi4at6Gfp=O*`EAo=<0D|23UP}8+?tpU%&w7dY~Y<{&5_k?p2eeW7GzJND8z838jgxqZS*!D0-J58m6`bv9U2J2FMTN$HYME=|Opk#vJ>Ljj5J^t>4IGo!XTeu=auMPGJx-@$<%Lpja%nMfto;^z)9PVfkseyDWQ2BxxdPCs*H8=^iJ55wp5`&OyBWO~)8>G)GykiUk434mQ}Lic*X|hy#K3kyv%tITY?H99a#JI}kg%?YffAPgMh)OXWH)i=hE+o-K$E2^T$G+IygIR4`h?opR2%5TV1LMjH0?tZag3#Q6%26OP(yZB&j7P>P;CxYwiB0Z1IwU`G5YoYc{c@geAFdnOWWv!4_TXq{4I6{5m*=^19zz-6!1lQ#l|)HS{aU;(?B2{w(ma&mPVSoAz(deIALpzGG6oIXzO+M`=p7TlBRUrCOs%(8qD7f4gk%>mq%a@9ebtdgfxT{9~ckX`N)C(99l?Edn#v&d;bu=CAd%MfdV2*`4ibK2maV`8E6P+Ugxl12F<z{ot7p~R6iKJ(v%1wHVVoa6P19ZFkdo)+K1oumzV)U;m_R7Zi#8&sS@0A3mZBx&NaR>fFkYavVdHk9;w%-!7#>v@|Va2*!Nb~iR6pggrgj@S)&r6~KTH6U`}%d87Lg_n4D=f6mFjOh?7;9GVZ8}8KiKzK{OnAOYh?n@K$L0QA$STF!|*_4vXay<oD8CXgDipQY%oI;8{KBZghY<;XoDmP!|Jh8^<x`Y4d;t4XC$#i^EbD<DMSQJJuDg<@7rvJGIr%mI<VTGd#*N#L}q{q6-g-`2wNxi;Rz$&fa34>!Y5X}X`6SUJ&F>E4EY+BK=7}Y2`nGkOY_eKn^Ruw8y<bo?2$la5PfB~dG+5baBA!0>4pHFOC{a&WNg0y#VU<|`UKfO1<*+tnzd%aid$$fAyZ2_*SjkchIkpba@0OrNQ?D3!3>jy>@^@vI2*;%XVQ>;?C<LYcr!LnL+bL#xZ(mge7VPV^&{vrm}P9-x}a>HquO=jsW9kI{)Naqz6E~R;)pf^g@5fjsWm%X3^`9$enz`O4}yR78M<-rccGbHuz-#GYE$EQs3X#xf^oW$y~?@?5DyHTVVBV84kk<x67kskXt{jXNrSoE$$K`vWU49PsNq6Fnh7?ZqG$hbBJ(24tZR%Te3@c=>hFIhDc+DBkF%e^(7BX5@678A7vu%1CBJ;RwYT_1kf{T)H-un!@!J>=$XoQMC0o<~i`9~TxWML|0C_xKcs-HOR}Bi*AFv>~>*2vFigmH|Q#eB>KzR!;L{CUY4MTHUEvR3rq+n69j;?2*(JBGmp9yp|l*Nc^;F0Wd;~I<6rKNA+A@W?f-0I+S4RU>AEKYVF<4N|c@Nwyk3AG**bxSqzc>*DG^vHre=v*+gh<{J1{c5q5x6*=@+zI^g#PJMcv#Ay<yaHdl!ToIk+pl)0AKJk$~wYm^kr;zzl&`t<iSb(eW$Q3!%)uQMYPNO73ZX2ICkT)_z@3qX5#Orp2P)I34jE}JMEkZSGb*#g;Ja1k(D4h9yG=K*nY=3GS^e^$&cogTh?PT&>)21NF)8Kg`fBF=CX$_JS+jIAP_#101|CL;9wSbFhk$N|`QToL}Zco|h7S8fIkT-t1jxdft{$sD-+Hq_71hRi%KJ_$H?xdi++PbG-L8USx7FnNkkKrjs=sDa(kAAoCpdwlw)Op%TQxn^=}4@t)gtApwOHLn2;So3UF{l|5N3)TIypLH<*|6guD);B5D7y_l(oNOjO?ImsLu!v|3zZ^v__r$EWlBH$gfHocn^6{WN8&9BB!u!$1;URJ^Eh>sfn*CRvS_XlmAS4pKf*uk(^2MPhQz92c5Vsu&gv=TRQdiObL(Y`hv>phJX(Y$OWv<j!Po3;)7Px}R=VB?e-HR|u5293zuUDfb70KzUywI|(3;#xI=JRAE$Wog(<}ir9Swm^V#oYK7*cY_PXTOCe+e5ZO9fV&)%vttLRfJRx9u)Ci=%i&NX~s^%vi+m1FvrTdrx;O}bgr9^6hMFn_?p*=s+moB;F0+*RZWp#j5I;<o^%+C@coi~d914YsS+&P3uv}Wr_8VT<=*^)0CMXgN0}WR2PNADt!RLRus?(6tJGaBNQnUI`}K~2@GgqPaj6iBjHJZ_((8$e$5tRrCWCE(-jHgWVGnoEkORqGFkb99ZFtZSmRU>$Sj5-G9UPTFpJSM3eT33OY(~v~t1HI|`g<z`6}QHFSou$G8qBg7Z_>F$+^&h~=4}6gyQRz)DmS=|)tdZrxNrsKBvqF}25X?Pkw``p;l((kPisKRMhIMTM6!jrk&p<$UoVi-ZUlcD&3|!j6!IWKpQ3W87}u$v!I&J@2%Cy?ECe9yv{kc=vcCgZ!c`5Fcate=031f=giZwAoIyv=tp3q?q$heG@A{gzyFn?XI1G*ApilnCum@DU`Fv4DGB7pF`x<wnI=&2ZLp0{yhF{%O6?k$R@CcI`P&UGO{AAakNH^49_5fuObX=(lriQ^G3zHjK^nM+Hb){UgbZm&lqRU!$Ujuv%@nEz$Hgru5Al61EwyvNmYHynGZbg{beaM|xL*H6}bH<bFbE2eTwU$#-Guh00uKiWyh-Y=VYd!<KAlnS+fh2G0LaHcFhyz(~ZGjTFO3{_eI)yhGgnDf8D3w`V+5rjzy`dKl{iwHSxAbxZMOYb%=pSH1c2ccm1`-Vq`vpCAoF|=KyWsRnNqFz%py}%!H|jMb=!;*SMWwtbPpy&L<c*i=f(od~YgI*g?Id0|&|ow3f_Il=`h_{)_dE*sDxM)&gmO6W=_`r%pF~;{;rS)UhEIIb<vZ|LFVBjXgai0;Y&e9pjmf(0q&9*(PCFc<k-Y=gYA{#t$bU~8yI0Y%Ra=p`EA+7Z_xMBj809WpzZsTjXTM5@6W|v+8^2-kostxUVA5ivDo$$wXi6u=8_1dT_5`x+f6coG&!miPWlR1^EXW3izdElZ(OIc3i?lxFPA&+ohf*+aG!dd`4E3=Y)M+@P@D~<vcntK+tQYZ^D@8DIq$yoU^X15Z0msZh1rnZcKtRj=LdUeF1b`y`2)oIFZef`s%&g}$Nj2w|XLB@R1jaMdK+l}2!7t2VUqEAvu4;e4^k^(0AXIJI6`&jt8Bq@{(>~N}y5fE(Sae!m5O$#Dt};{Qe1TtL45ZX)pau09R<Ax3#Pf;*D8k^FhZYv<BSu_2g7V*_BAi!OL6=TfPftb<U_V{4F(TG>KEBDi1TtYi7FUe~*3b4nFlF_YgC5$$1JlJNL3VhW_o-zpLAw6WS(*zZo;vAFja#MizJoc`evxz)ZJQEU3_5iVF43Elmj)Okt4sg;Obe7EVy5((wi0!S+*iIT@sKza|3RHPXIY1cS0q8iMfzf-G}1^n6<&tUv*msRR-V9|o>t#<pcg4xHVFcw`Zb!JJ`6G+{0>Cjjjr4lL5u=3k|TMGt4~8;fjOq4`*(<+3(4{3Iu$*q=0LKTjx16C$Kw2tEDp|N>Z)dN4%<0OnQ?l9AGz)yuN={S6dLrD1p!&DsX=n{Q^D+gS*0-yLUOHSBC}Jt<@JdbVydi}jw|^-7M1|;4I;mB@JXtz0{G38$v2+#p%-`9q3>wrT*W0n9&0Vabcv~rBgm^3rdazdWK&x(6q|}^#upnmTNGvq#jMK7YYHuqdPGF|f5t0oGVjo0z)q58ba$e(V<}*-=(|WIg$^?2m@BY<+&BZ~czsp`KnU2N9nFwTiPhSV{?6inlyU}5EgsNDFUvJLV7Mx+Q*E0-20gw}>Ykt<9LE+B5{j&13(Md|>^X)5d&mjrI47SG90&Ql7ZTtNpg;R3l=i|%tMZ$CyRh%mZo~hv5*hC&btE5lXsABW`TtdTxX-aB%*4@0eFx*4{LUs3{bf`)IcVwZP)gsX2)z9_WO7x$yBfdLuCvTBallY-4lLMukGASrrKOFbJ&C=zCi%*lXM8ey3CNrupnn;PP&;{G_T4g`m_b|^F%o-b3`M?n!wDayQd3;+Pw`E5k8!YtHzWIoJM}7jVY-4xk&8}WnG2BQuM>U!8sUKGvphiOTf}s<Q7{9hlLiaRAQ99go?<C)5nTp$hMc*%u+QJ*sRVxXn<RlNL>?b-8FxP7+&@TM#1gEiuzoz)58^;fue1l+)l!ZqObC%bLO%yAd8ER!*St2n;-Z*1(+?w;$S?^Sa@>XyDMOl%7x?yb!I^T3s>6abxy`UgZT6z_6vs*LVU_}9RUe9wu73aTA6+V|RhZbn+y=<d&hoDb!%iaUpdYUFG9Dpe1m0Td7eTc8rtQtQQO+!(2&15sHCLOzoJTC>1e^l1C_fIaEn<99=a(oa_xJjSC}U|}H?eOhky&Ty<FkQ>KiD1XC)SkuMu`ilMdY4<vsc53m{zKIq3?zYyVHr}(5ky1$R#GYxIuCh4&vwEUY}2MVzCJ#e5Kbg>o8YY#pxA3w)$|cgu!d}@@P6mkgoh{@%y%(k+zb7x-s~slFbp>r=w^+H&oFOjp0}A@)2ECzB(X^*jLXl%47a6;7oma-Vq<-4dlK#B;xph)tH<CQa+Le9VG%faDh$WpM_C)gi&~;bmdCsrSx8zS0gw*U$qk9$|XJhd*Q;%U?9HTS~Und$A1bq69J-4y2E)LABLXZo?OzlKUt0kaGNrF&GMQ*14J)?bkjaKnScB)#0r057z56L^zEPy?DXX^91Pw?x_bAJ?c@9uwhy`)aZrtAW1HmW=)W;$_vfkTB*&iYVe`F53~t&wIn8+9C)4V*0mFkTe6>~o&Eilv?H6ogzgW?J6i1+xT=|~5#P;L-A_Ea21kpN4t~{^IXvJitdc=PmyOIvl<hZPe<*Jq&+rWR2k0KQ0PdFkSGRFkQ@g=f-i;s(n0jj<66wgv`W#%y3HgMII<QN>qkIkTb>&oM2{92G(JMG$MZ4Y*88VR@t@G!Qh$S?7L9pbB!asPU-PR};Sal^28477s_F=T3!=bXXYzG!xGU|myZJ?_fEeIl35GddR!;=#v*a{9mwJH)3!onogZ&*OiZN}+b>53^Fg%~N`_<pN>ra)nW!4mQEa*<J%W|G87kss!3c>N1<e7^=1}7?8&?D&kI!>OFVU8FV=g3~}YVQ<88F3`?YnFb*db;emZ$KRk}cYEXEF)b|2lMit?qY`$`5ft&{`uM2cFV&w3%@X3(P&9=b0WRO9R0U2#?F|x_P`Ll^@Y%)xBWnjp4-|ri{w}mck!o_6Hy~}XWz7UOjQaML3Y>!7r{X_9{6y}$hyuxSo@XA=Zgb<M`?&M{$#&Vh}X3Y@2w}wV0W_2<C36Gy`UhlU};qH0XC^`$JK-*k9I|wda`p{=k@Xr0Wx>{@C+kPRpbiY*0jcNq*CmI$w83Vt4jR%XTS%2!Zr@w@=9_2p739lJ~8Rb&0Q0;vDQ&H_<0#V5C;D^0GX^=51O83EVJD5lz(l4bIEvd8wSgADdK`{7YFhL#I6(%aA$LwFB(u+lVFhH6@;gaThx=>J0qbg#^fXu$z`(gmcpA63d9g)oJ@1F*A5+5A9aH0m{o?Cu{F<54Ex3xPJZpYW_$`LB4t_h}*l)nRyhz0#<4HX&RD@_uF?ro~WJ}QmSkJUl4KdnK<bZnuh5Wz2%@EF6xT7Dhd|FVQh5<nzF6)+nqxXiE|7hRX&;=IE(Izxq-Qx(x=)H1Y2mR8G)iP2JV&^zS1hlIQ23*Svjc*T50^})1(hLAb^@YbT13h2fud6OL_0S#1bEzhG-^Hr&y_M!z?NHEG<(qSbLg;?8q_tIsLT=Aw*22M_Q@`Qguh=d=Va&VSL=v9|NQK+6qc$<7u-1&$X%o_EUB0_6bqu!m`KOtK;DB}VSgGf+-(ko{kPgiVm4QFTPFLpd%9B3Fe?8VUCoMY%RniEW;r13}_9YK+M0!ECW!tlXlW{HCp73cFZG;b)gmf=Wj_EUM)!0rr+S+*a77#r)kCeF&4pS+T~r%*?If4x$bWSTtp5N4N!elMK0x-Y!;k#Wev#DiD%fUh0*#(_=d@O$xy^2ANBxX><xgYK<e{EiB-r+YkMEob+e=)`f^p?2AgZeMyVb_!%DbX;q3M<vb_xseZ~SPW6QvFIU^Ay0B>^@L5IU4OgqhR#sYgECD&W)8`}8{xmir_!(oC6V>m^-AD{%lKGc5kk(KU`~4{lg;Q|mfA*ha(zH=1={r@1)sC^Q=5Z)GlH<e7B&54^%OFqpLIM_OqxBlUA$CIHRgjkYbr6LQ6U&I^dP!)t*TT22WNeGphbN+SR+MfW=eGEKtiwPBmllGTJX-XuHn;yTD(VXve(!Y2vdg~D^NmF@YRnM;%I2wJgWxw^*gH7)#zcoR^lder#`#7REJEi>CpnICSl$kHdzPS^Q{uh<9mQqH0XD_qGLZZC9T0N)?Kke+gM$zUk_FX?8-rTtWx~50dIQxagbR?0SeWI*F>{*<(@tiIiuiwfxQV4OAlzC2~<}2eLxH#%A>&+6Ll1{%+m${6MBD@)u*tswp_5#xAS>}Tj%+Ycdm8~mw)gi<Z-rF@&2*6)JXbVxW5Wn5s9iarVt@aBL{Om2vzf4fxy8c^M~Wx&q6Gra6{`mCwi`O2fKL1WU^xBV#tP!uYs@l7hKvebX^1>TZ|L{2PPXgX`Sq}TE#Mo7`>fy4A`<H_Fz%WfWu(~!t}F|%Z+U#VL-c}7d#U>m;lO0v0W~`^PKXC!y17Q%=BLbHT@k_HKHuGYsdyd1c=HVF4@ZUUC{3Uo0U3guJpay;9&)SqfXBaw@DdPzFm0?3eHDV;Umh@5%no{XxI@fy|KM<6EHTC9dY01T20pZImoH;`LYqle&s1Rz`_qwAz}UV3BH1s4|;KKQ{TM)p``ZivqC2J55Y#j{Qzxd@#GxJ&-He1|BytcXU8Dibdacb42SfIK<n3L?zm)N5%Jn=#(w`a8NNQwKqEeOk~))Vd^Kd%mTibEoWb=IU}JaV`v97wKzOk*mG*viIS7|b=pHjnx-*UT#wmdeC@RL&fcyB3>f$T`q@KFAZ;){QsS-2zAPfJ<t#V<Syaj|!d+=-!@R`FxO=msDw)Cv%sKrha!ZwH#dCo({0F>Cx63XLcoD9^tW|{qFr0X^fkSgx`<>W05Rafwmgzx{^*CR&d+>N1aSd*-=VTkKv()U58A}BdVE}<~%c44c(LtN28UM&QY`0(LaQu1!Qx&z&l&Ny=lGAMhgkeipLc;O+15m|VCrx;SDai2rfo&xWfjk99I^EcEqT#4!}J9KHeoCKeDrq@{qiLq8GOSI}=WPodcvBhv5sidY(j`VbkMftMx2<xOeNrX==h{RvA`!T<MX#Z46YC66{!xXHiKcm>er9Crh?WS`cFW{AU@9?7gg*paiW_FT=dB?pMze(8q=f~L)je+ajEA$s3ppi)(x3TYV-@C+td6l&;V(-rm9s?AjA@pILUb`6BI=N58Fvh+Z6CyReM32Ar&#G&CCO2PmIX`qV5A42ooz8~JaR5)F%pj>m@7;5CPcny2)V4qa5L7HhVD<veH{LTF|MRZr!k)UA8eZ9BK|NUSdDN*QNc!An!s!mHfp?nN5V})}anLwGz`}`v?|@}lJuDQIuo4r}VZ%?`VG1?S+wymoc9O7wle_Z=dPf5AL=HhKLfKez7Hrm0N%dj#qFR}8sw2y>E8S@Fn)XVf0cM^Kf)daC9G7{=z$%k3l)0*_P+s1sZ{96)ZNxP^M4AlWmTQZD=X%OS`cd-m@WhrhcZ9D2HCqm;jx?O9u-ue;!w`6O0I8{Y_5!f9kcN2?br-<$#(CMM0f+uGRKNN$&NjVW0(KcC_VEu=Xm#O)hy(~PNf{<#L;Va@2t<?ReSPz8Pm=O$FAD8%J*0R#^!+1?ij)1wJ5#TIgy?dTjYp^`F_W?o&F10o{IyZl)ReQvcg^2@%U;H_(vsGE-5x2U1z^fcMv~9aBr1|k^t-R3SpIEM3!vSMyzCsH(u$5;u38BFnd%FBhA+3Pt!ypKhc>D4ZtJ}v{R9M(YRqRieq>o>6>Jjb?y!WtfXE;mg@H0)3eW;=1X6`C?_x`Yb_ph7`I+pbjbLnA{RnuMw4jT;nOQK?vx?FeglT{wk}r~>3bt696mj7q!8aOiQ`E(-w?Uv_`<w5NjYVXhnE-&af0uwU#l+0?l@S4(2_8GV?_xF7T(KPzZBFVQieeGM8<qn-I=Fzrw$cB4n}?I@U1Da<rc+n5%uE97EcAMMl7GbXxYmwPTP3p}(MBSzpwH)C2knP`F4}@HY{nI2qy-G^P5mM|DfzlCB9Vc8q}qt!0cnc<5j@U$S-U~soji3&^iBx~QWUX9s-9qu@N!MDzd92LmPp<=8|50W%%ng*gno9<p=Qw*3$KR>JyX;8Gy!;Gx+)h(3$$RTLAnUD1!<)-6FsDF>myI-33_O!aZyLf7;h8c=IE(9bqav9BKgs$I4kck?Y+bki5Lq{G|@PJ#yjXrFco&et}BefA++4~@QK6adJd{4re;n*aKB_gG9mT;L4$4o1*;KMC`&Eh<^6^Ck(=}{$s%Vvll4CH;iQ?$7c5FOr0t87DS<z|H0|Z}+m?LQW+71i-4Nc|f9YenWwm8*R2D@Q6Kr(oo<3N38A>{87VLoLdv_f>sjU-}@wKHQN-he}Q+nt$upAU}Hu4Dr-W}{2b7x=!43Ut707>@j5O@{5wivXY##+9<oL(S0%fY_Um$LORK5s$e>C{zks38^lEe?+A^G3BXKx@=eO4=!WTrPYuF$|*(go)pSz?@(>jlMujFb2SO;drx|ch-4@@iofDpdWsBo?HPWEs5hV!-5&MnBI%w9quX~*Gy$OPLdIs?u?$WtT512Me1UX%=jq6u|=Ed`c{>2XpFBvTg6NJFs-~?SCzm3kJkA^AnbGM4Zz<UZ0M&_+Kb?mGUK7nIdN)m#j;R&tr@{AMmi6Ep+jwis?bK;Zlbq!;Iwns!lZ}Af4;zUCeW3E3{ZL@GmkBHl?jmGspe)&HaA1B>Spo0XJ8FDD3xxjn#`niW+qmFX5wm^i4Q&{olSQ@yg_{#=-v<t0sv1H=1$aIb!2NRnOZaVr`wA{4*PcjG$w===xksRm%hc$54|b$;r-C%s!fMj*_wjTfD}1?fMlT2HU*w5<X#MC3?kJl6XeL2-u#rN4LqQq<O*K!Bu4wyDT>Ie0-`!>6CT_6fTJpvXwtA-jy77GG?olvDNi#6*8R-mDi}SmRGO#wbK9ZkgBA42mDf8}Tk*osr)9JZb{FY*UV<P^^J1<1w^0(H^UTi?oSmI4xnS5XY_WeA>FSA1?#KvnF@@QW{+F(iZ7Lp6WgtZS+k5!ANQ4w%v-V%ytpGuKo+>M|ML!yv!RLS8Q<qo29GG2hAAlEI8di-P=>{jeB)tk%z_nd5z0Y691eq(~d<FviRkh)R^jc`ofC5OJVd-JHWWZsogNG685I`-!fOCV=0{}sSfV|3B_i|f;4Z=9k!Jd5~fG5lcTz9<#nC2UhB)trh7v}|}NKpleL>n(YQ-VsT3J5a$Q7pDV;Ha8ye_7C3+;)F;5p!ZjA_l2(_70L(!MarC%d1Uc10#&U?zxK=gw2{c<z_ux%L)Vq(|TCxRSwTw@7B$yMu0JH7nIVsT}|QqGq}Q|!di<1*cTzK)`-XPvNol30x((?lKGf!noB@IKixzK1Q};Rei`d|Bi&m%;Sf#~DSGNIL+;6M;U{2P(+NsA_+W<*j`w9{Q!_9?9<I`YM}hLvBMHMC%|I_j{IR=I8BIX?wzW9PP`8jdZeL;(R?u%%3k8~+Z2J$6sHp)uUO}XI95g|?noahNmkc)EQ81}K<&h`UrkW>lNC&i@6?{`lZUQ@Dzr_nl*CIBdRgy286W@Ltd|dt*dYK^MRPhp^?2OAINXi8m|Kh|RkgG!*V*FRpPc=L1^hSM{kQR|=+IQ-#pkQG4Y=?|4bTrVKNBjBb5RX$w4j+|R)w$pTU197FQ>)J808f!y3lyTmFq!q8t)#G`G!K>`;}y-@r&v-7H};T+)9emaKr2C|R;;69hX<29%QkzY3q>T-X%mF)Hrey7`>qaEu5+#JMych5M%t@TY1oLh&qNwOu}7Q%)FC6NX<qCKpf{ZaB5jnzP1=QboBiH2Ex0n=$O>Y`8I3}bV2$X7q{r|VAN=}hHY~SCcB?sbed5v3m3+w-^0hhYMVrQAB+vqDaDyFrUBOV$U{Xo3Z3$6b$1^G5qD9@@UKloi2zrd`*Sq-mfR{t2j-5)Cp`9z(obq$wx5fOt*|)wjbwd7bF{bK%K$j`{qXDogh&OuB2MASl-Uqahvh;vss+_V1vTIGU4AP=XHv<TwF)CA&MNl0$v!P-@8LQ7-2ScH}IUwN^b?Lw(0S{IJMy%BpcA&1N2!0s_Z_t62SO=O8C>QF6cfkILM2gn~?btNB9v?+2`O0%%^Rx<mREp05->DtDRGRyGMDKNrIye|z>ugV2XV%$Zjj^H{sR_d|?d48(B_K|qgF%_?X{MD{(yO|v*=$0uG;UXikm!K~@b+XoXWkI%ECpI>v=<^l+Q||?Db5SInv9NF#b1Qhhu>3a>nQMzX-`6kS}W2z>R#%XkX<PJfed7qD_`k|L&7ULTZJd)1U|}NC_ZX%U>a%Hq=&rLOB`_K&6Hx1b_a&*pf5!qYRJIKjUo7*kA^oZ^GU(!N1d!HcIY)bKiT^`8v@;~jstF@*m$o!gr$VU5Xu3#SYTb}DY=5dfvgvjtW_{QJ)O&;o{#MY+}qL7s)twxT@E668dBWkOsx)S?g95Dgw*cR@y<?X{4GmYA3o0>tR^`XUG0~~Y^lHtOZzcm8=hNH!)`v<uly)us?yMEOg=*jq`<OjTeKlx!npDCBd$+8hL=u7L9I-;5G)+#Dh*>#S6h`W_$JyL^$iX@*=8jHAI5a#QOWCmgv&pTCYw>8e;koM*`}rhHe_pcpw6^?6^OP<m;s1lH{pX@VC`!oWACU134c*&NAgK^@zB}J#M?}~0Cr}9&D=z0RZKH(=n?yH&H2Fb|CoosxEVq$4Ro^pK(&y2s}4%;A4xDqLS|XZ+>3ELGLV=0W0(dK9t4*!WN-o>x&^xaqW%MHVi^~f^w<k`V{d2F$zE=TA!fYBE+rnCqjj(E5vyKpDmG#UdmBIk*|oiU#_9*;XMw4gxm8jAh=$v6CFIDlxJ+W>e+ydN{$VJbOO2Ucsg+S;waoZRXmEYnKk@UN4-tWr%nY@Kk(nq$UYT<@eQ&GuQszwSi9KThzP;Q2A(VSN`=>OkQTO+5#|9%jxFLByzjou|!GOj$&8xdr0)fZIUE-Q^2Vb#QOkBdNctT>q>l5W1Il_8Y{FR#~V{lD9mYHqGLQ=MeNRi!d{@C>`$bkrnasy-)3u8TIU2I3a#(|fTDFOK%^fvcRP~#8B9=wJ<DQ;n@yV+#d10C7YZPfKVB1iW$GBux7+NV;{w4!nA<deyJyC@|x(0H&Dmi#%2nJiKF#RHJ$Pf<#3&S4~wY0GXUnz?og^5r-gqpu4sM=v*f_mA5J91Wwdc`yL)Isqdb7sAn=Ex5^ROA&CL?mRiWs^SOmDntmP1RE9i0iuieFwi5KL=;jX`<Z(HV3W%^h$Os|z3CXh5Ps5%gq5AsO$zDPkihYkJe%W+`h=?oEZ4p=v*F%6K!o>@f{3d<&)-~U`{#&TWB5)lXC{#>qTdXVud>3UbG3=q5YN%&6kP7TNmsXh4y?TBy}~NvhY*!u80I7L%>Eui%$zLOeozF_^JW{uU#CD)ZA`*j@57nJGY@^Mwc(Ct5ptH^t*QaAtpY4ktvC!Ec6qh~58Ul8s>}Hn7IV4Cze?1=`pJn#Vm{ZCIwy(|WJudDt1C$))bK)4rP;1O&oewaK|G;&H5W}~*`_&9ux5hmuM-|dd^+1+n!cOTa3!raeg2iI>xN>dtpd0?vK~&Xhuh?HE$TW{h>DbEf8-6d&FLxp@b9`qhs7~bYSvX}TfUtq0I)zA9Q!RXXb}v^MfrVH&&xp^Do8ZDw8Hh1P+~NZ{r{B}-A`C2S`7~;6S)tRt5->2i;9OOI;-{nEBztavIfY2Q|V5-RJ3ox;-fH-J^}ts6jjwz&@9UgFNtYB(y8RyibO*t2;Y;>V9zU=bxMu$q}fhR8;49G1cW33S`}R%9Z)YQDCCn5Z36rQt{sT0vF_ZIxd}Pe7j{)uRRaeC>H*^c4i#zlv8Q^UewYwWs1Yhst@nl#XXx0)aAau@(K;ECVNGX117{Z@jMXL5xfR?%doYZqn&BoyY#fz_NH$2Q`*Lys257Crl=oV1DmTOg%2ez^XD%Tf7Dm@cr)Zvm;NRexbH<@<gDS#if(MOozyT%{iHHQL(1FMt{^`_LC6r_!${`dTPnZd{wA@ZwJ|V+L9v5yJ7C{s=2x_c2(-qMgx&Kg}Nfcc0R2pfFMyJBz1Hk|aFb&WDftZEv!-j<A3GIpR>@RV%hu{%AhDsr02c<hEWQIq=GynkzB);GRmf%JKr7VK8c-<f!bzW<TykNy5SlY_II_G``aflI6Le>H$=z1O>se}pJmF7{un{hPgnIs5<W9m+XMt+@;ee6r`h;=;G5z^m6$T7|Pg~r5@93m(RhJ&h*_|a$|<e_s&AOa5%8&P&`phH+x&5}C~b(}TEvgPr~M}@6}=iw-*g9#{$Ngx4NAM*R1LNn<ZsGl!k9xE(Nnf%Jx1pnMa#FdU#h0ts<qlGF61VSGO!Ne8OjjK0X9nukTP)33kzRD+1`cXrdA~ewfNf{FjnLC6|*l?oHTpUnffK7<S8VC?Te^}3VfDgC;AO1ijM#1!FC?!D1*b*E(6&c`!2tbJHA^ZoDNz!0Ui6I;a09e2T?g~&~?C8P?5b6Y*vSLvLv#nf&7D&i0aWNYrj3vg`2_ZH}#aZ0v#3CBU$G?vd^dwXk&Y3YizQQybfzFB}5;V)@a$d$<Y`(2~xyV$pNdyTFhGTwMJyW3v!8-g@7Ha+<a%8!xg(oWUZzkw42L9tZvIvo|M>ax8C*T@5>Jzt#A64i(uEWB>Kz#95mlnZQL#+^6j^85$jg)8B&3yL3B0-;&V~QIVv4MdhJ0YfNuz@KyL7c#Qgxe%|2@COphy@0#xIa{Lvx&N)=e}M;mbk-i`<n-$p<+G~(O(z;nITpYFU$#1xfHlgSj+)wdTC)oIGj9$MdEbqFsD2DO0>~S8`GE^MiE8KKnz)hj8);xL}@jmAd(wo%1m&Fu!JcqfeuE)!HJ#dtjJ>eKju+}eIwzOfkqDndP0o*12Kh|QSEmR*U+;2T4#*Ixl+4`<&K3$PG(b9Q|u8P((5a#$grFU28!?=iUBbm-0aIDo_aJr7pI7mwE_zWk2>x%#ZRb^%Sc~k2=O;MlX9Z=V|+o8?MzxBgRwM7E+g6A1nl9e^r1I!waDSHB0@BS49Un?ZfW$$Y1$bb^>k>$qZnLb3u2fTf&+o2lBkG`8cWQ`qTVJ!&Sg1byYh_QFnN0?NCZWwgaxy?2*D9aZp7@6Fw;nqXEfCiLc(Mg4ph+4bgUrtxFK%cU9@w;>|gKAKLs^s%zTfSQ_~4;P)vk77MYJl`b)3v=$gQ|h+?M2J<}%ea+l`^L`&oqvC8?o1x=?{h|z(N16%weNo1z#?H-dBj}YC2%v2k}f^2eV?l&uvN>pZw)aW%fp0Zh!3MW|OE#*=lqCCkEd;Z|v{h{J~Pl}m2D#K7{XqO;n8sKG0h-Atxc6rR~LwJl7c`~6z)Yy*jxX07ZJ7_~h!I#aD>OdL6gH|A>jOFY_q@4C^$Dd7q4J(%yGL*;2k{M44k;4blG35YfKLcaRy)i*~Chf{Rxoo~0im&$EnA2-G>UyKZf`lRjWr#?_+?UT_b0(%{!E#y&(V7GqqW-pbXwTGL9TQ>M{{y8wm-z=g(tX!U34TN@=}bxtBHa)-c)~eRDeO2-?|=t!#)PO5TFMKdA0legK-WP@vO)%nDbxk;za)u50)_r4*>@*7lRZIk)V=Z5q41}T7b<2p59LA<MBHo1#V`b|>1109_w<WNL}u~|tEP$QLUuJkoG=vSJd_#EA?@CZ?V!-ZC+A1_T|`y$R}w;6IvBHd62vDGGmD7Cr&y?v3m#9&jHJi^!t1aB7x*XG*;FFPe2%6S+E`%aU68Rq<b!zD|1n2Ok^YrEu2Cb9nQa?GR0gM4eX9(I9*4(%466z6KWzH?rR_yk;3HgNzd%hv!1h|FS9sLRrTe9h38J8uW6ITg<{}||V1z=Zp&fqA`IRtP1dr-)EEx`ppnnDSeFG)jgz&DEBNDG;9)d(^_Cd&@c!o4TKfhi0s(K%>1*fGJK2wFb3W+sj8wtfuv7C$Y6T%@Wc{KDO3^Qd#ATrKnLZ&z{hF68USjfku6`>U#aX4reiB`r2ak#F9>mZ6yQ!L&ttk;<LtZ@Xk>{y*dXGTN&KU7pCW?G%<gJc$JRoLT?O#QYJGi_thZP6qxBPJqxBUSd`$<k1~>PdJIG<XsuV!uaB$yf)E#MjYGEFSt!$uK6Ep-kosK3z`6Zr6*#2~A}n_71@?4HHp$p|K{Ig`wzg4(F%~xyZMO2+vi9MKM~WKg@!Wk>xuXq0qvT%Z4&jt<qShB0=;iXx^dH;BW{65rW7h&%z%;hfHIaXWk)+&K5DV5W7$!`k^zu)UO^^Cae%=@;wz&-rBF>W1{~sX^@C9%-zX|;?pAQnM=QxO!biY1j|HNP@2Rfy2HZ`UPlvRLKxzpCVv%;(5U20Z4Ar_2-CCy02GDF!O$?!1JwWwJtW}=7N8l(#!)FSDul;jC<QTO1PKBV00IC20Lq4LKX#)~9$eMfs5?5y1@H+4T@n&!9E#wIDmjkz%N7u-j#45;X0-9E$EN-qrH#$Jpcb*E9AjW-F}sGLvO`va>P4labb`O_npY`zV3LT)b>&K&t8uKdW^6dC6qrduUkbK<n$O{kc$_>rY;~wG^1iBr^5y0N_Ql}n=75vPE*RtxtAbYis0%0()aR7K+Wqa$X<&1<eUkLVKDHCU&H#P}^ILI-wE&#pYkHrPED7SSkq}$Lq87(~P;_Et23{`etH=$-|7wOF&Kh15p=Vz*dd*GIOAHc3JV`Z_d?fSr0T4f4^-_m@OkIEK?^9$y*<nvDz#V>t^qJq*9jb$r%-ek%@a+)50D;c$kERIC_k8XtN?@tSHwg37bY`v#jPxl6sPOwTl=NBG6ZXt#SyAAW8PvW;G+@C?uSm*6hyvG18ofJ(V^QXSEAXu!?~o13SqHZMUDGSta;NN5!Nv9PAC~gy(kCrDHT)J`;n*R)ekR%Smo95ANiT*;JX?+a_`C_AqEkx3jco(~3F34Um=ADEV}S<f5fiT%!e<8hn{#^&5;C^TAm0RDq)al}*5vRtU_a4|X2Z36Hm!JGuA9TQvYVr@3>Frj6lU7Pt}Nc$W0!NRRvmi+AjrZq5R9zu^=5$Is)GQo%C2XkmwxloBn8%G<*bV5Z+6e{*o`FyeIMBsShJzy>0+Ys08<pjpuXy_@IE<7qy;nTNF&$uYp_l+^x-lyBB8?5<9$I9uZRWqi)5IbJgsmJseirzXj^_c<n1rB_W=Gs9VT)jD6LYDySpbu1R^7%>$u+)+S(z9u?sqTo)?B<lrFIG8mL6xLl*Ae4`|5XJ`-vgg$Kx&tV{+Dl$$Y@C#i@-8h>0@c$u4^NH63ek$u@cZ24+Df}q|angr#*0+REwN#O%&1OkG3V9Y9eIM$A|%8Z5q0AV}=_4elYibNb%kkX(uS;jC%gB5q++7|g{(L}$x1~X<gVI76J1}a1SA_78_ETRB3Y@-EJ-_I7CkW~^r9DoJlj2+egF$xv50!1-aK$0e#h36R`fRqahwG^pVV|kpK4e+;251Fyk7B~?x9xI9myp4nI#=OI;xAv(~&YYC{>x@3;Sqtw#$vYv)ey9hDkCw<PLZxrrKgmatP%24aw~Ak7R2{k|gC0<D<pq@NY$>0<9#aNlnysbsRXPQfq2e^CM%o>?WQ~kh%?g<M4*U=e8mlOQ05P3;o{8E%QOtNiw*XLBZ6IP=9iciU1i3CgI`+*|7mqZ(pjOYcdXblpBg|b-HEu>krhvHt)9r^iXlc_sZ0X_{LOnA20L?K6_v~vM<sIfylktZ1IDfc)cm#?C(^AupDGxYo=iMFm3vS9e@s3mxH@vI)k@0QlVJ^k!;{g(52-V)=?;Hc)gH4#Lx84ZeK(h`;KyfylYBeBg(uqn1=v;|Z<&b)}ZO&wnp*4WSMpk32!ucE-3NTt7Pjv=)@f=fy!hsRDR=6?So-ZF=5vw<qc^Io$!7?yG(yVb3_(1mB4yn@mk-ll;Hyt_rr}DMmRU~;08WoTv-n%^%BetGbB!sAzeI!2AsCr6h#~mXK10W@c)@gNujQUi3xteepK#NME(g=*I;N=ZkSyR*uPmsTPLq4Q>!2TjYbo8N_Zr@Wr!A!JXI=lMt_bn7c-TnC}U4Jfbqx)*WX?|5>4q(dd*pbA2wZEkUX{;LKf)S`R0w!95=#gh%&M5+3T$>`P#|+|qZ%q6>1&QiDBaL6*Xxd7%pp}IBwE|#aQDs#2EiO(h?FIHLyK^i$qZFcu^mwo=odn$Qib-LyF;xWQ)c(OSCCC>ITX`VU@nRf7-ZYO<^ccT}FaSFnX5si#kuZ{L=>iy!TCSp}19}CiQ74seKP{+a_pmCTAs1b{OY!@zRY#<0&%G9}##ru%M%;&E7gMtlXyuQ}gDP?Ooh)^_U51IlmQ+&*MC!MVEFrS{2VgBi5(S73*?(+if#H(Ts&q*6mt9oeo2}D#4O{U)>efFMY4zE&71fxlVo%bT(L|NZ)>C=tFKh?)QF7}@q$fNdz>uo|>u2se(ueZR@F!I8L(2wW;ylf1u&mzWQq+pg6#uVt*ki<=M0@|#Z;@xGULcOJHJB4#MzkutR#BCQ7moUtPjFtq-XubH=R_w>!?RtzsR?jI^K!I6Oqtq0UTtK37p66m-XA_#M%ObENKvW8PSFMf5A>~rQ!Gcd(6_Xd|LX{;_|@u5xI{?JG_VFeMR}{3c>NkfqFX5VOEY~L*BZ7;E6xU7)+Z9ub+wuL$ctPpvbLFJSn-4PZ9{3GupJEu(!9Mo(LB>ARz*9GMsX$x{)GNq+FSnR2dP)PI(WoHg`aHzp*ib@fdq^(bn##-Q*8h7fcGwz;-|wVh3Xn9PPkIoWY;k{eCOpzXcnarrgll0Pw<if$z+t^4?kz%p(~~CYqeS3NtD3%GjIgY$x(l!;fLNEb2#|(e%N!1>YLOoQyvB0Yu{@8?!;iRW8-il7R<$N&#@CzCNAYG9(g|`@5~h~vWaqa6jlGu1ap?1Fij-s5_nTCNzM)M_ACacCFX+{&cB1z*?7;KZ-X`MEq^p@t(OP{7!we=Usu}ZjMMpTEyUdycSZ-Ru3UE2yk@V<uQbBSL%F7LSij36V1WU2^}z#cU$Zi}938K|^6|Y_0*4Or0&jHB$p_oBUL@QO687$aWAy266|H);m)#C%jLbBclE$9JT^bs<$LsD&uT=aa?2;7_f~$~E4c2J*^*FVpUxnH5IXrto>iy^ESPda7wP3r)&m+=RyG*lMzXjxS%I_XX1wj~6L=cEttQW)s^Ywfqn;(gm0b*n@j2Hwl7GRG}0@A3I?$afR0((rj42zmqgg$ihU<E+#EiR1HLjrY=CR&hCt()Mmo)7quv)*P^A_zN)_h<jC)II0{y0L)*6lhr*cf2ra%BQLummyWG78I%j5iRiTB|kbUF@!y|>v{jXFZ4*HaTq=ks7e5D-`HYHL!r-FW)c=k@m!>_p^bC-gLqr1xn%P~Rf#O@Xj?$z<9>hP3YJ52e~CHbbph_TDgSq455WF==dxt0hq1c65Hj>ky?5LtvA3lGqknn%Nl=Qt;#sHhT^LtI$&^<}acVS>wKhJIvG_w{H`Oc}J&0Yu<v3js;8y5zNMr6*Ol5TmUSLaot=NE{De$QSUJGqDvev$u_)nm>J&vV7f9G{InfIv(fa(!B6-%kxE2KYByT*<8@*@^AbFk+h%8XM9mbjs)<!n+T5a$=hMY!cbC+4b=5U7?RRGr@zU2;<V5~NdpYLOmbS-MpiDxM6xN;{$9#1R~CqHD|9;MB4tMi2Zz53SmK=i6QA4=cmwI;p6&uiRlTkIP6eGECCO{G-S@brp4pNvWg>3z*v93DK~H*9BeNnE0s4IoSZ~g)fMPQ6c)K-v}isI-btfN~#1f>GeMwtX;?75c3>=-k$X{D%$4Il&RyoK#dU^@5u|$FB*dG9kTLwFudOt@zm(}sy}5L(YJem2D5|2;n)+P3`qa_n`+n?yYHaIWc#6&3Rmy1aS#L6Jaj+P!qA)KL(ga`n~V`c1mm=5MR2fiqmeRLq=$8Y2Dp$c)@L-}>&ETgMmQQ))H){lD&7q8%l^QI)N-ss9&@M~M-Uk1^pI{grF~7=k8Fn@8AVW;N{pw3H3s~S_~KuXfX#zZ9Kjv9dc*6uz=V$A&j#L9Nc)W%Kx&1)H(?s%0Ev7R#evHhbq_HtU2LwBbS^}*rX>nkz*1R-3_Z5($VlQM(VAFj6d(wz+^Td*d{SRPMNH$zd#&P**#GUH{3P(WD%<=*=7HDX&q79hS6uoARv~4QKFrmJz^y+SpU;p~Hq1EJiIZ#IrGg7>S)~rP9b&(Gza585@)$@LlMr`|skcKc5uP@RvlJ!Fgvlqlr8F|8)j)-4ldhH-Q{Q#+-0zP17M~F}i5SNoQ%>ZQP_DZ+0taWWeriEfArv~Xpnbk3Hq1eW@s4W>U1QzPp@`}`pj<V@5<eLE>f~&0k4q9UjB0d+fj-m_xiyNw)~8$sLN_iAB+;oor9}vRq@q<E>~Plrc&w1{uYyO7wdgg2MIvrNIecVF^~Ao0{5+P@q3+jt4pq4;F;zX;ZQA4YI_dJHqx#ysqZtT_W;30BJYxgt5rs6g4v>sa%v0(};AO`KL-_|e3fMNGr9kK;kgvasb&PMCL5i}WO3C0y7C6vl1K0}ei63rg`-_T*KM2IV*o~zXMVb6!W#l9iH2N>lcm3GNCsE*K%^spHxIqINQ$F;XWCFSw;RqhqS!VoT6W+jNF5t;qft$YW$9!TOFN#{8B@)p$%HFtEMa@V&5^+08%}~{s=7QF+uOy}%7A2#2O_%WrY8Ah#yi8HBerZOd5Bl=%Ywp%Fc=h_U@EL$U0(;nB?_D}c`wLkcz_`&ujtJbmRN8IG@OnvY=$|}x-A!cDV7*OsdEp}A4JDa~C|hay5=r!wBH@nKg2z1nrw0ugdGM$&J(v^r^1Q0zX+o%rUY!2XsI}hezLub=5w>t|B>>GgLr7ZkCK4%LnoEuE5I+AfW`=PoEe7x-N>|jvUs2coSN*fUiMa;%dW?W?cC#9Z!<!R9&pyu*)0ZR)cQ>HGjsjTC;4stT!1iTsEr7eeDBAvkLcWx(1eTXni^^ul-ukVissG(Zl@1(Ws04ycR%34HY59!WU?>rFpjA<8E@AKQ)1)pupD|<g?R(~EW1%`m7K^A=+B9rL`O&{dM^kBzgixwao-KH%jx#|?G?Z>DOT~Oa_$?6tiyQJi$qD+=)QKg^4h#Iz4%8Zl1O)^^F*>+VOu@`f-dj7olEx9l8H?qxf%u!x3*aNaz>|e+j(cUAzkS?iquJfC@toa*PJ6Q2ND}_^OG4yx8XdvL1QKpg#~MKrRikdLeRiQr1z$;&jiOg?HjQ~5E$93<L=7^=igYrw%A2C$-{dOQf&MavELg?2Ti-}+rs-}!ub&_6&rOd1r?u~>6V&Hz7!*nr&cOtIvt0B*7-$O>feCynEI$5AboMfWe&+Q4@l)gOk3?t?T_o9x*4F?q2+jUpwkXXM<v|$-C>f3<(eU{VxMajXVB9>58o-0bN3F+xZl=dh7DVA62-*yGJKum87or97c=~BNK+M5Hb2oLI!HyS@RsEoR><rQY)z?cr02##_fUZ*FbuJnG0@0OB#KCbX06u}4QCL{=3GaXn<O`|)i=RX^lmPg*KeJLm_2oKsF{Rgqba*Nmv(cOZLAvh&_`phzDHZALX89qr95EFdvDgq9@T{a6d`m!W;9FTJJph(#(@hw4=|l=r!^}NC!5a5i8A|i<1#HEh`r>+PV~cHTyPCq6VQmuiNR$1Q??yQ`BK7g<kulpilld9CcMpuo=MTdjOqiG}nIAa<eqX?0<jx+{Nfwa$IQi6!%v0Rb0^m=Z2Z)&QuVP88RprhO;=V<WJkrJ={_-W?z)D6+CZ~N6zkyKs?BD_YA~EG=T&g$x-dx9RiPwMS!TNw8(CsF~Fkue}(p*u7*}>sPQ?QdfbN}A_?DrcB<~j%BBZZYQkcTKqORNa8M)<}*AVt)Eh**Tw;W2rY`%y+Eqm`0@MLe#D4^JS}o&8-^SyJIZ^mHr0L71#8ry(47@9DO-sjl7vY$s(#(IyxVP#qO0GxtA)T4C=;z3dh|jSXys3Zo5m#J)vK5jKBY?<*chAjSJlCs1j2q+9>bS<kZy%I3Fs>li!>2!eUdbCtS?fYPJ}bxVk(O&cE6^3*u@qc&hWB~g8MA54EG4is%+@#l;$ZcYxM<xKpGJ$Etr@7}1fJ{gVPdW58VrY;CZdFDn-;4lkbW0AX!P#k!8=@vML9t9`XZdckO(~bLLDxWRG{(yZufAx%1fFB=Z-5Z(PUL{6$cA&@2iHs=PCn|3Gw-b#C^L@j96@|uYDlLEDb5DZcKA5&ez9b(o(qu+fG8v~@34T>&fcj<cx5`897@~jgY;%N$Hh_1oK(+@10S@->(BpB?R&tzIX7j3~sqEVM0sv_ffaybkA5SB?ceqL}6s%L1CAUW>TR8}iBRTuY(ro57>wYME;p{ar^@qMYkFwiz!ZI_VW$Hz1{^AQwv!nSK(@OThpa0iGanxyX;BQ8kIk{zOm%nH~+CRCU?9tso3P%^E53aML#S{=BrZlk#nwkB`y?yJXX;t)c{Y4<P6P#o)=SkIC#P>D5_&kMWJVf7Z?<FKSY8)(=49}5|*ng!mEZM19G0|ZK)IO0d6M<}Z+dwZ+Vkj$=z+<&<Jb`15mv7iCTOc~>9)o6hmRdn;phGY1b{PGMI?XZV|Mo!Pgjj!qoQ#<+R{s@Mj#zHbGNLqLof{iqA1*Z0LObUgTQAoLf06s4DmPhzZf}KyvTJhT;2)4cv`1!&BYRK+*lbF54VBC7R@#75@{T{#lFB2Voy#A1NrcT*!$&3=NiU1j@8EPo7H^ZN8Ui6P@2V!6xS#=#T!Q3JAfJd7*y9tjZ|-#!ILId8MrLZ;1}hRsIjk`szqjM;iXr_SqpQI5<dOyJspjlaPQztHNS^;Q5R2}V9H<H1KX0W_hvb%oWxnw|<%wL`a+>ZxE(ld_94hm9b=$^g$&GNJM1+w_L>owQeU$+JPl10Jakih!H>J0!5x$kc{I!=2wLk-KrO0N)rh+fYY*hEcFIm5P(Xo0SJ&9T9^dSQs#V9vT$y*!Z2A9a_8s%?H)EMp=2dB4~6v6-W*2>l36ta)FxGJL}6znWuHzT$mtbG=jju;%Yt06-zog0!R)7p}<@P&5dAetnclD^1?+FhBq!xTM2EiJz}Jc|~ijCV^gY!qG-d{{nKg(vGEtaUC-&$y?QDD&G>Zb`;5#aRCDiX!G_bZf_Gn6We6B*n9{!hYDqSKM>yGzIBxp+1T||HXOh({bX=C-d$j&|IzWQ6w^5hO;JxS%*ePz#zCia)VwN;tCx04Uk@tVsb+K6xh`^#i26246xA&KS-Fh0l9-SK?Gd(5<u71m;<%|H^AWb#3EtDdEiQ6qPu-4CTw~U+~R;I;&UnOHnZj>`{K0<34tUt7~ut_GbfTDn&N+*KwLQdAwsLcrflg?zX&>ga!^l<rkUGRI9eJznehs+nC}3pi%|HW+r9Nyl8|tnsj*h;G@=F44xaBm2&_LsYR{#faIm7oqBwy<W`vSuB+#OMFCO*ls^PRTXzGCq<}m5Zl@>(r=jg;@mt98gLn3@ry6ScB4~6S26rd5h!G=Mn2Ni?HoJ`Md{>ee<V>&^LN8LAg#gE^0_)-%AY?esTWN=mDfhB`4x@oW>b88oJp=0?482yU^Qv8!vTXQ)I|FEY0f<1D$EM(}WK_`xNVD@E~MSkp#+JbR@)6YpHQb4=&g#S&jXp8vAqqncaYSnIyS7;IwOW+#Y>xTMPwWK{PM4}l_#m2hqt?ST=jz6kImCq*VXh6=@v=}MXvxmuzS4rtN_k_WK%OsQY2Lok%TC1VB@HcpqhTQTo{#`%>e@uEfE?7t|1wFc7fN&ngLMzdJMDAVR<y9^clYq;?kV?_z?-dWa%x|u)%@?B4Vj_)$Nf*uvmLqCBqs~C&fRdn*)J2W}o*uPBR`&^xht7RsN_J5uuD>JrATZsKh$+|;iRH{KjaGwlZ@N{VeySfIqof1&+OfO@O0%`XSBpS}?S?*#JnOXbqKf#x1<vpX1jmfBKR(QRtrQx=Yn)$qw8FDb2EA&#Gq^E8l2!Z?Q4SqMC;MtwJB2|3)r3kL<%$6b`wr{|$|56EJ)A2Qau>3M);0dK>w1Y=m%tI1kScvwuxnvpG7DHJ1mVfam{cx3fqNrQBtQQ)``W_4ga}!M)!=}3U;f_^u`)l~BKmKF#468!eh%*F%G6xVv9Qo1In`&I*6cYz6iIk~JU*tWyk5Fy6F1(hqpY7UW$&{_w6`7}7vR}lQzRc>B52RDFk0vPfdhP2q#asEB+&Y-XZGm{dk?fo$*)Va(y?n!X-j&EYHkc0mcLrA85CS2bk$a7Y>EiaT6<nUJ{dQLvO%1M8OyHB{j^wi-r{D(w?BSW?A-O$utnP_lv_!tg}8#zzj?S76UJ|}U`#DWA3d%!Hn4ft-RjHSBPdV}V!=HmK3rxtL(R>fc2gAffkv>fR3R(ss1x3(eZmpxIyae6LYrwyBN;BctAx!`qep=7_pjDCa2ZkYcjU@>L!?FBpus3ku4pj8<usd^&2!2WiKeiz;z8LN-ebVTJ7+i{aeNs{%AUjz0Hku16l+=<%qjtP?8=glo>OD{kJ5+kGRKbF4mN00mhiu%sqX@Sy^5QxJ@qczFZ(0cBPcDiW_@r)5P!gu&y}^+;Bj$c(z!{g`Y2*ejfRp$o|Tm;8Jd<wRH#J3fLYM1YbQ)=m!|!)lfCj6M@Uoa-_zE$qTA5d@PiGi1*&UhB`~i!z^z8K;@{gr9-1JGTkqlMU0+N<y+5#Z`AI8`DhKY&y{y}XP}`W-q}FT_Y==)&)45U+uSz?Cc78O?^mdg5DnJNBOqrq;<0OJpWkOSCtG16^lt{7pT3_2EOia=*rUH(AYD<_=kSJKY$3Q`%Fx!SLty<jSt}RD-M52Xup}OwO*sydOPPDuJmE&O{=A5yk7>dq}bjkto9YVLCm|_Wz@uC9kCC+H|BY~@VzVA%bvHv1v>-2B8`6(3m#HS<zZ3eH{0mm3SaM^#s#cUG(lXC{=RhQ|D&Q>~|tcr#wE#Cn#ARjyLTtLX{W-9m`YYt13<hW#T6agnsb@?-yGD&;SG*K=MP@J8HDPw>Tljb6jedlH?$A^P$hw!&4s+8vNYsQETu=rK$NrhiV;;!W*6yZMk6pFQ4Z25H7X{>b>fL}H4mwYx5@z1IAc&c9AhiGCyzz~(`y%Gca=TZwi)aJveY5r<Hi2o?bc8PUJEg2Q#NNO-^kWkqh3bQ$;ZC-g84@f*>9sC-FX`(*wC+A63a`{BZt=2|!f6}e3<ioeFz9t%JL{c*zBne|<c_G}&hu?-19W38sd`VO@-{@(=m+|ifZw7I>=A`)~dh{N{o~+TkQa^&6kP8;ggm<rGKhYt!J4qO9Qo9yaIQr|x<~b$4wI&SDqpr8vN@EVuN8YYOZH49*l}LoaB=Qw`dPl}0d`&5y00f|pRoZ+x#_-8Z9iItSO60i5jEuLG*%-!?M*|-+EVWsx1Yrw6QG$F^T%-*q`Vkd@{3R_^n;<ASCR-DmNl8G^UB4`{UUhZ+w=@lwXB|Hh0%Z$w8WV2J^c~wnB(@L#BwdPKP*(73fI~)=uF?;Bf~84!F|(4|nG%8S;-#JOL_<wHlN$-w00Go=6_+l)jZm%dW_g&Ngw`F4{PYbfaQ`v=#f4!(fh<yEeKeIzskKmoO)p&aPH8z6764-0{GY<;XxvcHKd?4j`(>bWqy_l}+%bph3NvnmtS$hirAZOcR}N*Y)e#{{nNpHcwiys6LjXbmL;xJR=`%ySc8xth$2H?UNXD3Xjc<H(nhPiV3kI;Mj*usDmDIP*%>YP$S6yW33#wV88WQqNGF5v`$VhX&V{k+#Q!$h2TvIB=s$QG@{w&UPTvdr#I-W>SYbuKgjS`d(Pc%VpGOrMQ!s6Xxv&3oGGv4a1Nmvvm$Fb6pk!U4=qZ%{fONmNn)$S@S;#}pK^mLJ-u#iLmZhbbh@X(AhiFjfZ?X4vCh}t0-1Aq@bW2z@Fkwm$6j+p4^!&I6hc2YqWXG#Hpz!(k$lqm!TLjgb-1c-g-ZU{L(kBU%A6A4dZ%DItIQ&~k-7&NQ<pRC<tUh;#&7S$Yp-s-feEw{3>;`0-KZSPvSf)cFK+p71HS_I)35@A?KF$v{tJ0rxSC8uQusW))fZ^7LJq)~Q{f)AzX_e2UW8c4*RGm|~f%OElp75+|{IZDv}YQL2m!aj-V&Pi+7t9F%Nu`Q$n4RCy-oK9yr_QBCnm3r7e?rnd2;Dma0359KKH`AOy`jp%RoJy*OktRD8YV(RX&b@sA(DAe|bnjp!^ra@RLVa@NtzM(OualG4XgGSez7B+ZjGkGr0{YAXGmb^*&1(f539l_OA$~ieo4%tt(6<JGRjRUu=J@5x1)SFWao@0e2szT2zrN90^81x^I?+<?Ifo?EI#7^U9ys-@O;88~p1XYzhM`SV%N^3CYkM3ZH6&ow{8TK2+fgR1iQT>3`aE9fVOoC5uvo$s%@#B1&MFdBz~Zj725>NV&m!=$+qLK*q>Egmks0O?rb8F<o_e{^VnBRbQgJqgRn|*`Q2aXFcu~A>kR%h@I1Gr&e|%9u00XH#AxJ*t+yCt;{>JNYCfpmi2d2EY0-B>C;tp&DFe0)iGY|~K+eP}d0@i>ht&Z|yS+DV;ML=8tO+Ux&%u$vFes$NDW?XdqbAuA1UEQP;!SS_Il=0UwG_+v6nXPc68_shX(q;TGWhJMaoXN&8{S#1@Qx<6xmvWvPa1aV3!W||gK7+RfImoS$i-!mZ{Uu%wv6r1-?!omOq~}|24F<+rZ)7B&Jl8cKk_$%N+QS++1ArAY2D@jZC*56K|Apc-Zd=|ofC|R%#bl9&o0-0LakYi#01$C2tax~D8N>`vrwW7-i#vCs;V8XedCIN&ER#2)8HAQZ3P$$Wa}KqL+P1=V-~=yWWWCgg*-jg5Mtn)d;6v+g4LZX9K$%l`13_to(4(hPx8nHOm}PDQfW_fV&=<?JVNPN4A66T<9A|UNzqH`z0UV<Jl$W3W1CZA?`dG-WSI|EwLK&KeGvxpCe7#JMNeA;G&0!n@%~2{V_vT;<ib{x93qaoQ!Q?yMNLA3n#0N@CnqDyYM(}F?2unqM%Jdg|ecwQ^{Ny}9tWCFm^RfAhjxD-H6-N?%eD)~MQaK`SXet~-5+Iw$(0OJwILS=Bd`LoRq+VB7z!%*N%7dGlRNqJfnBynRm{0tNCcLNF96gXLnNcG`pEuFOm^5E7zM}eKJ)fNt#L*FS3|lo@ReWdZ=8CZM_wYN3gCVu$a<D(QU_=2GxC$t}xkZ~jBx;%23=VhuP>m*A{86u&oF=PLzAtS=4%28N8A!7iiPC!%beoZ${5w+n5ztyJ8=`6i4ViLKSdYR5eB?8$7=StMGBANy4lBG{cb9N(@+&^fbmG5W2;*L4c@$ZYcD3tfCPTd4`kP)rwxKeluUfrC5%E<rh_*{kHk$UGd}4~QtG^ER(%JMP!HII5;0&LX>;sSBZx?!3HA+z(a%5!oOTt#5LZQ6s&#r$s$_gOo)cxQ0Pdi7%GCV{JCt?M)q!wf^B+diSup|eD8iBq8<2AqB$9p7cb$?vn-}|hdr1``7XLhvFP+TKI`GMspETKUV&Qqa{;MHD!UorGTdt<Euj4T3bylf#c@Q!L5%)m1+S;k6@c4#agzVmZ1@!u+-al!6hpa}>{i|p>5k}5YFCI4YP11}dZD*FNE0VD#?BXsHB08T2-?np@~pGp{M1dR}0Fd3KKhSEf*q)tP0ZAJ-c!>2F5f1#9ex+gQSSAx{rJ8xt|=(8KnfBNvzo;^d<XPiIVopR|ivTPZ-VL$iE_iy3j5JUc1Cj>0ZvaE|CjZ`+-K=@j3JS=5~W;h5SUh*u&ArzVTDA-f5MxlXJJ^XML$0<rW+L2B;BXupCQmDaQB_F5EMr;gfG*U-*kwhtVC~fC*NPm!W38#Dr!MJoT3VX^4|ND7k`3zL;@7pVulD=O9a{810s+(M_n>bJ=j)nd1-=b_eqf;pR!ZH~6APXR&ropi%Pl!Hut+oCGKQ^NQ-&N<XIOJrHhnTUKRaFhvQj$$non=)k;(?i`2iWf{7{K>CsYj>Y(`S7CAf)=WJAD808GrzQ$QOTUqq^VzyNLS3crk|kF<A^>n9PK))kGSfb|b9@(v3b{)pq-ogieBxv;Xd*H$DyMzN52zYCZOIK6&^O-JMHtV`6@>Gts_gxRPh1qG29~<9H;GD$Tnhp~S<v5J^orN2Hd=&haab6C>^SRAd<$%9jrL0Am=yz`($;aCY{r)Dnk<1LH?aSSd7!Z%RmiBEkbgds5V7$a_-0`Dmn^(g~huz~DiIbA&7|RfXjN1f(n`y-?Mxkd|1<cqqrN@d5r$A%rqUrYKVwspk04wC9uWIebx0`Olrw_|!*=`cwU=>GJ7QalR;@?AZ@#q*6lJ-fCB<82?$q_x%ee{0S*+`Y%chy2s}ff(Ho&?%eWa{D1UO?+`Mn<9{C8#rN!y&Yf4Z8wi^NaXxI>-?N<~^hf#kobL}PQ1R)1`=kBT^e8Fs_o!|<r}QW(C8-E0gg(*lp?Cim<#d#k^HGvR84l-rk9rS50t7POb<>WNq!AMpo>*)>q|;r<;ws+3hjaQyd2N>Mby>KkA<3l7ZL)RemD@Z-H>FM8R7m*H>4Q62!j`Xr@9v-vm;<AdH%I8bj?XM7ON#qnP6_|*w)U*bG9Fom+n&#5$hWi&$#S6VLhD^Tw3gbqXnPUC|DPD9eGd?^&wu&e@x=vW5=L9cxSy1nzB`>u(eAFK;r`$M(d9?_7*jH0Q)jJf)7o(*`5s}*%}BK4`^Q)t!hbS)x2Dtn#nT7nd->i#L;+f$bNz0p)f4+41*bct92Ut`WC%ZY_k6QrER^cG!BhTo4l{IwPvwIX!YJo+{M?lMU*`B>ioW>#&6gjJL_5{sf+&ChqQHX+7Ks87Ah1S~THhq03((X9ovv=fC?g;ZV%=PIe<8apv4wj7(RK5FocTmPjA6^8;xM&VdYMtb4aS6cvB-YfhdZ_NX>6(>&|1{5i^8#XaWK4LxGGORNk}wLM8Y8hdrOIggoNgC^~Dyh6=t8_BTj=^%$Y97ULX)(9c!{MUMpfX3D${p+68V|FN?2EhadLCS*JPF>Qm){rNfoTUY?6Rl#oyGIZvpWL!Ds?@rB|DRa_k?+zwU)RGkcn4=9#&(+gLUYD2M+P6D+|e#D|>7tvi`RfCJq$&LglftNj?BVfN~H4WpTCDrDd91jQw<KbYc^F#u6qu7-pkn6yMs*%JQ@<!*{oAIS7sxmg%-ocDY+6kr8<M%9Wal~&;!b(k>M-n2HgQ-kW)!3%;Vk6`MLn0tmLY2ufm9IKoi!6Tmq0!S~k@QpB=pxWD7Ok^t&1eh5QSdkSaLvH5?<&yMs2Amml)_*gM2`ps4lK9^aDxmE7V+`Yt^{~MrLq<(xU946k!6?0gSwKv!qlx?MTs03%*6%o?nb^cpS4)yG_Jy1xv)l6DMAyr!xtRki7tYOpgc%m0D>z%P_ft=5DE-{5C*8K8@_u;*#eg0R2eL)*a!W_XG<fGNh81n2ujp>wDYQA{V`;jGq^(*l__=o`JcN89fZI}GR8OCsrSCoIYyuGpGO-Sn8<>H!T8VqDMi_%^JKTX9F;{^htEJ8Sq1&ZI*Vpsis!0Y57e6AWw?qmu@%M%ozkTozPX$aFV)Y*66v{CFWF$7uI|W}cfIL>uUN0or&bzG)o|fL)X%LYaurR~nY77dH|$(%bLZwad0*^tzy_KgkrI$b1Ks0^8iO(_TE9=jx|So<-BVJV^2#kU)QpUZnz0c%_;LDo%NVMegK8HiGeA}>T>+VhqI5MQQ&H<Sep$7VrhFqBBp3!`Y`3|eL7;~9Pwmehu3#F7uPLh_4QCHoy2vAW)>B=oTCtLamy){qWOy@<u1!(Zf&sR<Tpl1zsPgvgZ;=_>w2n7n@Im(?@Zp_oTSfY{Cy7`MbDXJioQEjGaT@0WbpKjpTKFQVS<*vhvL@={or*iW+_^a$7p@##Lw#9Rt*Xk}{un)^s!}JvoTCDtYsH%y3SHG@?e}dX*(%nsD#9?1gJBHDb(*F})UIZ+-fVI4gr^9^6q!lQa5VAqH+J6TebB6>VqyBzPcYPtgFuc=ojFTpnK-J&!JM@Z9nHi+)w5bV<C+1&LV&=$6MYD+;%ZX`g*S@=L7CXB(%OP7mT7B+$XKvIfx<*&Ee`NmmIi+yd=3Z)3Pk4CF(8<`nkEof*ia}m^8_OZaVSFsKFK@QKo_iKm&mf3Hq$AJB-aJ9tftekL|8SQXx9R&R6c7UOJ<Q8h+FnB8dI<ak4zZmVp)8#Ivt0lVu?^}y)2T7%LR04?SJZvzg?GQ>QZ4<R2K$_ss{Z@nySy`^9h(VsKnNqJ`>Oa15p4RAP~+2B6&QV#TXLDp&#Vohn3DuWh6N%7K>PjVj)B@QN}<43<!il5&$XrR2@b$W3Z=Qa$9vJdyBG2`0|j`Am!bgxIB}?4i8s4MWt0=kasu>nTD8NvC!roZp-lPkj<|6Z=KcG`ZT3sK3J^`gD=X)Ff=x|&_jEIiYoyTcs7nw@6SNCI=3#(lW9f1nVVZPTlj9`0SEoE6X|^o0|bdPafZa~kmFGr2TLa#rbxV81H<{FLlMWK14KwKHA9Ek+&R*D=R@WpAa7#olfEa7L?U(!krlvufZaXax&>n*HO@<AuMItlIJ5fh6FBKjaaLzd)7Q$9+^L8@W%2pWBrdNbAF=j%GI(~Q1Wv>WzeWUAUQdl)84l(1=46P}GQrdBPaJFE-OrOCtvH$}_`~wCY6Oe)Z^;$2njcS>#F;vQX3tg%OfhF1Zb8Wq6V_SZo^eTTaqw3L$!|;Y-in~$hEV>xiImc>?-g7-sOA-b>8BrpQ1Ff*wU!DSgfmmHewMg54qJIPn^OLZjZJOM?x$L+5@QzCDf+nMrp8dcQT3Bq1gscI=!6aYbciqDD>}JUL-V$$CN^f#lP&p9J?B>(r&do&ZwCEprkChg;fUYBR6W@MLDVQ67G21eh1URCWPq#dZCl3&+D`Dqxcj)GkCAX*2ejqZs652XZ;t%?3OGE8m4YyX#vNF2yY)R-oalr`n8mm;M<;(@i3NdxP?sFr7P(kTO^-sWV<KHiRc-duW$A-jSLS|~WHQV+O}^V-(3hO02Vtf-y0RE_i-|uc&S*+7L<qVY=QAZ+Z8(eD|7MiGhqwI33h4z72jf?nf20ggvV*ogM{troB9HrxH|0HX<_<kv&EorydP1yC2o`X%ZKRXLnt*CPIzGXw&cd!Q6KTEWa7JE=d)|<e3~_wOPLmFJPFmW^mhE7ju&MK(r^--GYyhj==?GuZOUL9!Sv0&v2i<X^JjJ(%C)9=y?VsJ7uCTF&b`tj|rlva)c5<x^zIz7^DSMn%z?+E(E&i+_mkp=0$3oPthNaPOL@qda$-f$tWfONUt`mGq|0I|Gx)HvO??UTii6)P(f$*mKu#D=Ro$!XOK%r;^62P2eiP%>~T(?<qVr7H2zz%8*QsY6ad-_U!ivH=`EIJTU4_ul3oI}t|j3Y*f<H4HzCh2Z88)1XMC{PZM=PbwvX)mv*^+<(Hh{6mu7?mHfOw+<rus!iHCSJRNG9f1Y4=KN9t!6{m5|hNtX|?`n{geUZNgFH_5_Cl{&DXDFC)y1o;XDlOFD$O^rJwH}gk*H=!}enae9enex<4RUN#t*X62{nr`QL>JPEcIT_IRndA5XyEB_Ftyb<j7BSI`3@Rggw0BPsrD6zt@FRHMg^(5<R+*-jv6F`$#S`XL^Wx5mQ}Xy+irQ_H$Bli+;$zCf#9vtUA|cQ_uFYJN)0?bxI&N`{Yn-(l}(_l+N>7v)VGjRaiHI1?=j2!6*tq`Q62>lC+QWoeWu5q-|y=mJ|M5NycN5^I~LJy#Z5Q^PIu(mb@qx8x=>=EQdv<H90rwEuAbe<e<9QkI*xc;**iqM*>#3ZE4BWt#!V{=YYsm6l1Ky|dWr(R?xmwcCu-MB1*8j8={LG`Fuc0wV+oAbUp|{}VORboNDd2iY}l9z+ap7^wjFu_5^J9#?z7_OtG_4#M072`#5uIH2F)wA-4GT+<@$e6n2^FiV(;bN7Ij!R(3_PRzxlHHi=qhM`Ba@?L0UN<Q6uSdL_=@w2!AU3C0E{6<R>|1!9BxD7SBmq`j-ns&pQG+gLU9)Ki7UKzu<<<B}@Is7a=l@ByI-M0^o?6%{xnYz)QWT+bK4dXz`4*duU^#LyU5Tm$44>0Yl=wP2x5HT#hImDEa2#bkg5f|u~SVb6<`v9k5i|3F?wQ>kO3ZSMY+8<E_<@v`pBhK@}?$K!@tTe@1RC_wZQ<6;b*z*yyOY6>K-$21-OR1P#D`=2a+TFFubfHYC-chn#*<~GMr=c$?g`gpAZ9@}b+4xY6->@enZ{Z>a<mcu+?w&Zj>v_(RTz{`dNf~e_GzLm;(LdbshieKq)-nt*gmWkl2c>8x%q`?s_!SK~UVv2tJ*?3y4hwU3vwZBViBVH&DjF<E87?5>e6lehQhVfMM`PH(*K^l|^NCXS?$-OsmJl<G293&-_il0A<Foma`ILSdVvXx@_u4#w@+h)4;PqmjG(2u5H*z!jFi+vmfeKWLzoz7*F=LVebS-+Oa&=i>t)Bg9A_sleRALs=3knMr90h3yXsjiCQ_=^Kfk;y1<9?}Zw97U_!7*eV{qeq0)f_?JvsqU!%ZH^crGp$L$#g%#WL6~t88%RDja8^iTa<%+=I|VJP3nuc>2W8O9v_!fm`zJpjdeVCzAsbFA*}Rl+bYmv%TUCd#jiB6YvnpF7>V(`7A-G*X~KTvMvNB6Ndmjvc+P&^(ki`lS^^ztqOQ;T<!3YbZKkYTclzZyoSGH&5dxPUO9ri2Q00GEg*7&SvX+tL!n|g7rC;r(y=J!gtGO4wV>ji7)b!}ZM5;>CfM{!_gJ|Mx=Cm6d!yaK-M3B@F7fX8(8G*ffW2?z;ycZ*Z0#xTsd@xrWLZDMq@i}cNp94CxCEh9KI}%Mv!9d(g737qW#mqE@XvBwc5?=L?l^FL)odADvtk)QfCRAJTS_X2DfB1zSyS&Nd_1ycFrzn&+i_a12|8>ntNbjlcX14dVQ)b^=z8Pmvs68S7XU%)Q@-HCVQ;vF>0l4dp0YP?(`K#F&X4}$f)7b29BAhLpm-eoWPZ1<i`s#4;-E>5&7;|~IDR;wN74m1|Pm%-B(}~Nu0Iu9X`aqsjj;~%YjnTzu$uO3@5K6JTk}DXIkDXrP;WorRvBnaLhQooEg|ZP>*JezHA6TwS=zX6Z`@X6>+Ia<#Dc7dBE21`Y)hU53i(i`VE#9!5$~Y_>pZ?9*1K7;6aH#{pUrz>9=NnN|hnz?)0p57ldV)~>s$nESNsCO6l%E6WUseot>H?HF%p~mq253pI@#72riH9jg_!K$Cle5Vv)#lQ*?Rf+DiVekPFZcp~eV=yiUZs_%HMM4=w*3;fAPs-`&h+3nleX7(M!K=N8x5FZo6f3*xJo|!eNF+hj@guJC0AFbM5ene9jaFV8c18-zX?$gs1Zzh)>Tw7Ts{O#^&O!-pYr6rXbugW7%CBSBLtkP!*=MZtuy3Pwun_rg2`mrJKr-p^~@Pa$>%36HVJoid;E|QA>qcIn??4gssh&kkY}+d?MXFk%x~yVL=nejbyU?%qvN^Qduh}SuEc4O=m1si&(%cFx`S?=FgV7g-Z#v#W{~!7vDxjveDFI#R}jfQGHE1s6i|VkFJKHLMBvRwCr8KuVl${ym*^f*Y|SRv0bpp2tYZ&t4ja?z6M0i&Z-Hv5vXK9g!GZ!M2CdweTJv)D<)X$vr4Y%{LZh?iy)!!`YiPt40*XRAf>Y_$lFE0rr9iQZX@tEAbx4K$!4KHn*-NGu45J32JcLs%6=<>KN-=rebpKzGJ4u5|WBlGh^q0Ux{85<vt>G^TF~x1oBV}fiFMfNT<B*JQoCcU`eXT^CP<mZIv-sktr*Thz6!wtd5{<7RvV9f~$GKG<IdUPR*Z_eCMP&)G&+}4lObg})NSUSNU<<)XD%hZo(eVroU{;O?!E6wZga866jwQJvQCbro$V<oV;~#!R&%#V7*jQWARXw-4&IV_V#AgXuln=+WZvJoy7^}Q`#gg<a<^_oj>uc(dI4w45C{Iq(VaBA}{ohRpl5Shl{cZTj3Z!i>HKBqeG}u?h+FXve_&VN3@(#lLZr&n9J?#PVUa$hjCR8m%D_;y~0ppAU4Iuz?4EKE$W)(WNNx}8)aEx<*IvyzC95Gx4c%&aUUGjmuEoMt^k_p5^-8gY}{EdKJHgL#XIWXB6;zjboP!2Rk?|wfOkCmqGyBN1Z4jcPkmXewh5Lb?f1!(#ixH4N$UMI+jb&K!rdd_<Ta|~~EsGYi7^_{At(Yk>;RR&nt(>)lcNG<h|gNb@cdWg0%R&V^tVK80;f%ghig0V;of%w|wIBb*!*o}b~ApM-IO*TVvd8j15(=_t<O+y&_e^7wzDy3U0pfHa$Sl?Eo3W!TNK?pOQFgz(qE%4h#kLRax3a!ikcM*3)Gr*4@aCUFkJGymllGEe>(m9+82t;jmV6=wP?ihXQo#q$Gtv^+%5ILOY#oY9M5%LPdx<0F2KLyD!gr%Uun)0~jnT9Q*OtQA%_FwqsS6|><ICib%JP$K#$Fph64zY+$G_KZGPgQ<O4+{1p<_qv$e@HyMTl`6>su_jFR^PMamktO_K<349b&pyICm!c3-(uSs8-d%SMot<Qv>ROLfn2uXh*+t)NjGqd)q-WQ5u7-*fW>Nlj%@9mCd`ywolv7y*cz>Luw;MfDS=8Jp};A_<W=w}f;enf|L};T;}O8~kg=n7%g$P=G*OhSok=Z4GbaNqcp4%9RhWnOf*K49V+Y>8-Q*9-8ZX;JYSEi)IwyW1dfd8J+F`mk#d+Vz>>5zTA48dtzZ?xdRZeA>_9nLP^8$jAeM!P})YrdbCuy9goQ$EC`%ZdZp=~j6hUk$H-}o9v_R^0+kWhAKfG>63#*rc$!c5-z1&R4x%hJS}dbiO80@WbSk}{^yAfW7Uj4f=dB8mtQe_>aVPUejZc(8*C%oY{V;Z#f-m5B=2aH&tpCAD4#mKcLaXZb*2`h<>$!V0+dQ7WNZ$C~EcviI&GF~HT9%do^kG!{O7_$Pn*!@`*=%GX)#HKO6wm1hZZ5WDWncy9bOFTtGj7@X6~uNGMuBi3NejF02zrgIdwAHmi(!KxC+@S_q3zXvB6v+(8S16P@ZZDYIjyi{0X$Q3yS&tjFbm_0_d>u_}wc5Kldlb1&|_60hHiiHA`9N%uC%E*)#mv>FU_CwEToBU~E!j4r-!0X7UK)W>T&}uC_Z%P;^;4g8uVJvs{*AzW=!Djss^3iF{`<LI6$?r`f)sem-s0|RXd+7^e_*`@!XOkmVziE(%YbH(rJHXeF?Qc8&jn5TE)c_F0k91Oe2qWINS>&}@0t3BD^|O$aF9RCtZvr@B5P-x9ahgv_C0^~*G%g!Ut}uXpFaIHM--vFh{Ji2O><pa#ZM|Q0W8bTeRz$)ae_Dd~)&`Qa2qlw7t>Dsyt;oiNjxJ?+)s5Tw9dgC1{TE~W*ys2bLzx^#M2Q@+uI%6O>d(VRV%xRFlwvlR$@3w2)Q-O*IDog!mNojK9;MHae~|-FuW6v#cmaif&mKZ!L3sKhlMZWvL<Zzvv8z`Za7T&B82)$2AJ&~-7>|(%QjH%pGBISXBkFNHrdT_~;lx<|)WA-^<3}!lID~=iSQ8i5@-{Lq%_c#KGideKmgrNANy*3JKXE@C5l6s9<Y@y=FA5wteDs(H($bhDUj0)I5_*&(&i07jkPE#Ft_mmnOp+YBtBvx?jRL{6|Cac!C`(YRHIP_-bH`2#?8&W5ldF9U{`c}BULOY4%%x0gE-No{=|4+{y}QK5XTl$!Fy2WEh#^zgooe+oi7qoK?}e0CaqY-H?H0T#%mR8RwqUUAvXXt4j~{@Y7GB=7cvh=6!0eo;xy1LZzyTnPbNiqN{n^Pg2wRWtP~#)bpC-eeUwlC2^oPvl1}Jk!2_xq6jNur31tSIQf^9V>*(0|DQ@v`4G&zvTD=v+YwICT7`n;a*u~4UvSZZPWlc*x{C=amz<YORKBzzs($^ssj^q<HNWB>*Me6<0tfvLlGqfx;WEUvk2yl}IyGVzuyOCf?M6vn}KS;{XF;foCiv(zAFWBJY&cFRfTl-hj&li(S?+tv8r9Ca#Ia+2`G>e)iX>4&o<7$8+dsRt+WcdC+#<D_X^3qKp6Q{8%Bhw;a-Bq=X(U;916pp~sd;)lf}OUcViEk$`iH)*W;0qr#~FnSYkCuh#|M!XUM9m$z&A|`2BS_q%y_k7hTWVVqX#Jm*-w+_hr3X7r^=|l!qqss`+Y}Wmub7+2XF>h!L`ocm}bQ;n|aX1a3&+a~iPR~!Q+^t}1w@r;6VH7FZHcOh7&T?HBw3iPhQ=?KcHK2xStEP$!#XZj4ASG#%W5Jb^L2E5?sRNC_Blb}khL5Z?yCpY*ebL=zne>R8i7+CxIlPl<HkCvh{nFe~q9AGe)JpVn^zhN_Y3Qa)d(b_fna&8kI;!B7&L|b@g2>q&Y@E<+jgZE<@E206Yw^d-1WE6)7KiwOkeSzHaUoYa3`8o*;|BQzo%SeA%#mU{Lsoy->p(1o3=aJzRAA=Vo9tF`+WRLWs1g{MjCTF?n#@aRxAczW(|}9GrcN(YGYeK^+8sxvTV2DyU?ykTdymh3_!(gG#+^Qw6H!f1H;E{yQtmg3_Y~<*2qn|%DS=N}%fkA_f!uUb1+wvyuo#XdM}dDV$}<zp^tUsU7jQY=R!55in_<I%h2fU$UM|DQ7jwh>8qk9-$tv4IM!$_&#}^v2kuU*MadPb)QOyDl|7xbB&Z`nyE3%lfLSN7%=Yflv)v8a&p;&6;tVmWZz_ybp*P8XPc&tt2H9qjvIkT?93ZyCS105Vj(^A`K)R-i?Yp-t6ypVvYSj!!ih${yY!tz$YP0iGrH;}c#N<T{6p%OdtM@tV2UaKGU42oZty5d|#`_^gu*e0|WyXMDuGmnvZx7bcT(aEdqX9}EOYFJJ-GPCONIdbRNiDA@AxDcDiqhSQKftMd)d744aGNar4=)e-?$FGBBM_s-j?a-0oVTd-opZ92JnC^&gdu-4<8rB`eCcyLyXTMWmFPu(!B|#@&<gG+l6E$rH*SmRJSgH@?L1MBk3RdWKX+&+{F!DrFEAZA3Y&|qrE|JHGU_o304|yp*>7s=3n=hqyd1WGVM^9n5fZf;bg%DUg<nXn=qds>AIyfA^QvLz8J-OjUGr|_2L3*4$3?fx)V5Q-5P<O)NwXL$>|BHin!|6DNpd80}dG1%&OAh#u>qZd#tL(=I2QN`&YSc7H4)dQ~8>6!26FkfnHoYn1{-cu;+R!r#$$a@dwFTUt))hg*E1aO6Ko`@@T!BNThN~iuS%48X6FhMk{{$K|MY57sYsoSX81U}C`WSY6rIs%><+n4LpbPBP^f3XPh+>;Q5Xh41155%wM;~fqHV(B6Ys)lN18BH#FPc#rW5R;_EEdDvWt1!I*EdGN9CbRe<(`kazLLL9^yi<;k+e0?={J%y4qZwA(E>sVhZ09c-y<*bs&+q^XAUNiE@hVJyw%0bHSpRp(>K%csVzPpck<XIbUPrDmY9Hi`TG--NHApDc9O4AG$S7H$2XXLc%?7oTs#oarH1tG^m`#l%16^Q!Cz^Ep>&|<HD|kaMRcDl-Ou;8z}=vq3fs{!pJfL-P-?o{`o%^jxr&Ve3;+$rrpPYniP6VfMITHMQ3t_gCKmk@TrKcOWF*ritmn9hQd%c2fmtz3G9|yIVZ{3jtY|X8;40&MZ+R36QN2iz2wT_ELY(Rz=@0KkEpeOnzoQ^Gw8hDwtz!P4aE)SkGs?Enk%HKg0FcrUIZjJ5YO`ID#*qKtZ>%lkIBGwkE!`_Nf*VlAyk^fA9{FY;O@DalnoHWoppeocz$nF-fu!@R-bHU$R6*jh4JKsQb>U(ifFhb(GFwucg~Gv5MA_(1!lLJKvRHB;s;Z4F5QnoW#Ls-9fFd^u#6uzKLy@DQc(S3!jGfa2n1U@3U8b=8y`vCY8u%M^#ywi^7pj;a-$Y)An;w5Dtov~x=h&FqrjdKm0YWIT$GyCRovAeLweZ$G3%EfB-^G(ut(vCnJ3kjI0o&p7Psp!auG%wy(t4T2hFevdRpA4#Tcy-bds<hr3R*%%e^&L#ofaMOBw^oGFi)hw4vXiUpO&&7(m8%viEt(r?^kVEOFo|ek)%*U30idkFkm@i2~N$=<FXpaA{s|LL`-M#ds8T<xV-2srYvW0eukwVp;vDM#X<W57wh0a5X5tiRLkIHkRmuuMyn{172&g9{+%G>(z(<k1^EXcS;;~>+E>~asX%3H-ioH$LZZrY<Mlc^fDU83)P`!FF`px>=G+ok>oz$$kjA~xCYVLC9$IX?fQzmV_SHZMa}=7UZ!uZ9VXq9Q=wdoOyzC6E;sac}{cEuQUTLUL0;B4iqLKr|99a@VQ+n66vqDV~;Xty2xCrLTU3}U0(NM(_VaS_tm`X3{vk)Jm;39GtcFzn}BopK|mT`}g4jw<ilSz}u^0VJ3J|>D5%pxeA1ujM23d{iaCS5Wt;iPF7=+0Q805b!jhq1(MO=gmdCGs<+Zb{-F@a~?|Mmm?V<C5z=dShrL;LG$*9T!g`uIUm&3oR7Q(5{4fo3u;NP3=qZ?m?I9K`t!1GSpPxG1~}nm-e`})y>bap*8S0@4VUh`(@kj68P1|F}aVnziGd|e#-~kO)z5f7|4|k^gkh}9fVLc`%f)@B-9~oaE;a0rvta`^>a}uC{LX6O@>xHiDC1wyK)v>UbJ>X<M6b>G=YB$sT-TGuuL-&Y}j_52ld=t%!d5S>JC>lm>kW%M7vYGENZ87=i`BBZjTQVav2h`1!sTpR^usXd!R)oRkO4l={~E%KEcZ-I$OSiskT2M!1*P!Vj);k-Tqws3w*kRo(oX6U#908L|$aD(0>C7JXd^!1hq%EI643mWys<Esfby_#oL_7BL=7RSqx^SUHc#MtB6f^Vmy~EpY73==vYWC<+2G~Vfu(dAV45Mwef&n1(|0|y-2Gb<5!MNw7bpx?kmfX-@|hD*?FQPrf>rcAMM>rM&nlP;vw~7HHX=}2RJejX$Z5q+FAxSUS~*|<u?~>DzLgVY^gkjV+F*&sjlk{lMWmS5WQ8pt0j)FNLh-o%j!RAO~<95zAuXec*MJ)3lm{tr~GVNRD9wgh@Zg48IeFW<4zlqgAL)GRGEXuq(U=}Otah8K$TGbc$-u~n2YS!Y5Be`jwPL`Oqw|OzSDzhh>sV1@25MHG4Qx-k7CS<+0SzhHF8mk9`c!B-7R?jsxkmq!c5qo`ND8i3(M3p-Y(8?q}XnOxuZZ(T!PAwaW`v9G>Ge4%!ePWWru5X+y5gbo`H8Lm$fvIY#^;Rg4=KF(W4FSjOdQ}LJM}z!XIZ3pmDt)UGGl$T5L*XR7({h5SIR|*2>uyQg3{Q47Tv7!v=NSD^7|DSj`+=6kK+L3(2KJ)(BUDjWwK~x||0NrRC|SCxDHt8dE5sl^$lvU)McosVc;gbOL4nh!Z%>BQ%<lbPZh05=vL^5D!-}^^q){$ovDu;R~;;bpb19>y&ojkAigdDkr27)HyWEk}5Tca`lTYHBvwwu_v}!UeQD*Q0NPctKeis)20Enm8|5Z5V*DO-%y|sQ^Q4RtJp&-y*Pw826g4?BD=-jO7I8ISkB(sd+5#2x|vt35FHF0V5^U5t79ctruFBZ-9a-lwKMnHTH*y?KZ(;NpZ2bI^8!L#lhzzuS}q4Siqha`+j}vMnX}l-bhY}119NHChOl!^q19EQ%(4Bj)&B0`x>tA1F3aYuJ;>NaOF`$Vx&Oy-{mZ`QkT*K41r$mtp-?WyJY}MPwA|F#e_!+PMg6Kg&F#sp4n3{VT!HKHD*`De=NUc@>ZO$KR)p%+PCJ8n*I&WGsfeoM5Fc-13=4es+ENd{)JOnp&wfP%(>R1%=wO3kw;uP=B02YxDEFEgo*lFB79+)e8rB2}F64xO4uYBFGGb(n97Nm(VQ6>{B5s`QfN4y2K!aJV*ub>yVR+1067VO-l8dUDoJ1Hm-$OZxe#W?%<XB8$<E$n=hna~u%l{zGQr;yR)U6^8DvI(x0ZmTSHgigKZ}`3`^<udV4s*&XdQ>wo2w}XXlu*E%0$smSmG**yL0(KVS|67+(LGS0nPACSV0&c#6Wx|W5yt6+*s$I#IWKS!QXat3R(~2%1H(ZD;0h5eq4qq4a7!0Z2GN^VUVYA`yc;i2Y0(2yJcJQpkLbf?*Ymy{vlTP2_QHz00lXRk-&Ct+nQaO;wpgnI*TaPm(J=^h|J0mF`oc?tL|BfvXpAFCwu31WU%Llbio2uV!%QKxxEiOWc9CTIr`C^oJAy3-DKpN%bPq9Lr9WSpjKBK5Qm*tq`ux2oVe!>{iGu#*;&edrpFq}io)h|Pz8Y~@26)aZC&_f0|D=ENfDk_E_Ba2ezqdk>A(F(Xqb)6Zte$V)bsPud?Q6GRR_2eJwCMp1E*`B;CHz7}>{yK?4y0|QmP%+zUzF?K;%rCXpL))Ew#}*rH<9y$M)Hh6xLpyM6N{S~2EyvbahA(ski^1Z?FgKzf>1+Hu!MIP$XhT$u2vG_3T?UY>zwuMdc`!pLX?~Sl>l|N_AA$1b+eOIeu)SM^4#WJj?2}8q%rl9^*W;HexWMLFnH!&>L_96dXVl6c;60S?Y0d%w){7q=M9idp=kFZmO#U{A}0;cW9?`V2qVTl*u#sl(sQuu&yKbOnqR?jQd@WDaJL!|R$xIp@>BYPHD2Fcd9}*jWB7FyF%K}sZVp3aK<kScIcnL>u^Q0hSu|uXM<ST>b~HMx(IQ;XR<Rfp4XiY5x-;5b1|f1f#=1MuD2ZhV!T*RDGiztnNevp})o@~i&7?Wna6&fH9I4^Afh)?XssRaXCe&|w%s}+7@<pKWfqO8J)^oLpB@XfE2fZCPuNazLl{t^Zyle$Sx<2;+%}iar`nM#|iP{$w-pG3VElbNU=g4-%RxXgR$;4pp1`=Z(3$ZcX86FbwqWA*NRKAs>H-q`^o_ev{T$ZcHPVBy#?6}pIs@A=V25&DG>9fenLxm})l5y7q(Anj*jol{~x$%?71ls=KvO&}I2;I@`L;^mNA8F^~_Y85YVCXh$U$cNiNVFU})<xC86=4;~;@bGX@d7c~h}_l(%{g+Nt-_jh<;h&|Rc?!8g}*fJY+AziY)FL!eELIivt-eocx?7uQBPC!X?i8xnmf1C&oXXi+|<F>uu}(rS`ap7w~@`|ZNofw%*+;I!`?Rb7B>z_R(x$Ids>nu%7%ea#Napx-Y{_`lz*)31Q&#kn{ggUu2u7f&%T)S9p(^Ph^f7@^UKldQ{th*66N9IGtdc|wGnSD#ZHqKxqcUeogzi|4nuv_5Uh%zr1HdbONn8W^IMRaXSnOsMNj-0ffO-VhRcR4cF}&r1sNkn{i^Di;C1AWso{Ht5ejmHo=C{_l}<L%RcxQSUlGrQ-4Deznso^rIRR>=3Dp!@Nk;jRZNc6TShj2@p(iW})L;V;rA^J0iLham0O5}Epqz^#y~_7y_^te7QMfQ-bg9+)-?T}Zfs<Eq&~>3oz(j<N7dyOAA1=i4(|J^hUY$Mw_1S{xZ!;buE^}Z!Yy)>Gz7y8)Ec@dO3{Z>R4HgCW)hZYOZjcXwT78^AxpSR!G-tM2j+w?})QB=ME<>r^0qTW!93TE4g%Y8ox{HFCLjy4Z6>$QYvJTT@1c#16rOnltxw`>SV|dZ?EZelF%|5-)d^GxlQ0ztAg=hcShC2A|f`JOmCsH^cd~;c3Wv2a|iP!#uZ_+Ut{iyjE`<I`OQTPS*)oKISJxp$_4OkMqqToRE(_&Hc-wz^bQ2w%eC!4Mr2O&wq`?3X{7du`O-l@92Hj^Uceyjy~CXbpK5zbB(jD->`KCCg+y<F$ay%5QWjeOJ!vgriZsv(YFc(L5eEq5eCMRKqLGqdn!F^x$MhDk>MfV97RyZ4g$MM**@0aN~+G~QloCIpN<hJa%D4WDy`?C|xVNz#?n$dqwVp{dvS`!Cz-hoZak!L+9lB{fka8F-;=Ut{Cm5_LU&U|Ecx)>M4#IER+$Tx{Ltd3|4;4m1RM%xT?(Nr4#TfbTbUmp@@RO&aapic~?P;xTQD%+u*ggI{AZ*rP|3Dm>&x+us^lBf*4Y4Y|1Wuq-(j8!&?W_O*|bX;J|Q>;d-=9_GD>&WN~Os1-R64*9O&I5Ae+exY|!sPUj-d^)}g*F>?MIZ;Eu{fGpBHwuQE5D5HF((0BGNgTdLA;-0)N{{=|`UkOs74d;<7G~Ou0J0%n!xWbyK);OQNeSOZV23u|jN@`xV{#(UM?aQ#L6hAa2+aiE3{+gx?!*88sFKYM)zc)#LhE?tq?}>~7Nw^Ztn8cb!J7aO0APg$AS&^!hX_AkkA5bImcQ$KWKApJzA*-}*Mt1<q8UyzE>Uu&8*IK0!Hwdq)6m2Cp)a+=Qvx%M^!8}FWlA=T)-Y-VXvEIKxE1K(FBrMfR((n>xLpp2FL55$`sJ~F<GJQXuAzG2w0v=#2d2(Y1Q1bjwr!^B@Wpf@>TQRIJ^{C{i<Wrk2D|w&N!5#3@b|Rp2?LC8Uf5UZ*PjDRs9y@s_D5%-Qi&-zw|W@|cV%#Zxtmr7pEfJS%UQExnqFTY`q)tzJMH<vpba&Iw){AlVPa9`;xvwyCLBIavU&)xWYOD9KE`mPefdQKYouQAP!CGZkywqCjTJY)-U_JcGDxhh@=ns9tn+{XX5R~4D?aEuKHj0)npnI5ENqw1oL7rlh!35SiEzpST=`hQ2*Ob^z^TXqM0V0kO;HI=_cMnU4wYd@Oru{c?n)b;`PorH%3?s+4KgI@MJagQC2Un1$o-HLn>VnsVP!^xjv9C}VgE<Xps?X0^d?pW5bcaW12+dC%FEuL9aOZJC<sb@Kf_1%rx8nh=YmJTI>6jG=HxGuI2LB7$f_EO{4TrVwulIUPi*{<iQASG7v|WrvFsxe?G+hvC20NgNc-yWzv2aZA8jkkQ8~2uOza$-#y`a!e{+nulVo@>QJj_{8L7FzU;@mi51`hS1TS)}AV1t|nE@_s>?*_G%`xDC*XLc8LAd2ve`QrehgLzBO}_V<WHDtmtB1$bJYiY%fn2+>x{wTFBd)zlu?(G6_@vXIs@!Q!>vNIx8x$rRpl3o5t2-=<Kx$dP%5;pbb!F~MQe#2wen0C;dmHJpX|8pS<a(Y}LcLf8^Yr}8zpTi?ksJi;j~R_d#wz<7GNkp10U{O4)Uj5D22n0$auYuaf<Ht9cKzFAOWDhc0p$-ohfb0VT+$WQg(z1v1B=u>N`*W(m;_8uoG2F(g$McEBL|b1Gl*;sso6lgKmws)DIgm^4J<cn(sM$N;Rf_b5l1O=Xf%WpP=yiBdU2tUrG?UI(1&IjL=f89u?2xr8z=&l5zLb9U3IY_&}!|FE{w(;n-u2}3Is>|u0>_5LC;4bSVulcyM4{g_4#H<M)078+3C7V5DXqcyAY>n5kosG08fQzQQH`GB7W38;kEZe(<kr)XB~E}Im-S)r?i6Yacc(^&2|&%B$uLESlSlvZ1!@5m)K7$wl^d~-oY0UY>=<hyrp`5k1nvBYBO!B{mH(ktJyKJ*E8i^z}i(6@rogjuvDWPlm{nQQCOy#*mmKO)|S&txz`FHzB8DRkvD5w<^5jexo27thL>y*#YF4v9R?D(nbV>Hd}@HSH6$qbF=(YOyI-qAF%0-8N9Y~ZavNsm7gWV<&L8)LB?;N>w>YOq=uV(+3ZY6#{n4glahrcWPeV)N$1x{tp({RN=u(DhlS#R4(@o}64(%XkRD)1}e}tNK(W#GeCK^zXwo~A02Ji&1L%F|cdcKR|{j3TX>Pss;1tb>iEDUK?NR59GO;r;DW@E4asFAmqTWOt~V<wZsqYQq|4|=T>aJK(hgqkeW7A5Mv^`H+f#DYu$a*7t>z)ckM>iheNMY_PR(b^YMpBb`-Bd%?9r(O0BA^y&Ow6@~;G0<D12Djde&)(7#G&fNTjcz+sAF0B{&&p|!7&(!it-{6B+vvvbaNNGUp*^SZr;hFlWOrSH_`Y4>7(eR;nOL00LOM*8phHn_#6!X;dbFYBr0?p(f|E=->PT5q?ClMdVGp~LeSQ5ROW>TjiPplS62?gXo{YHS@PMK17M2HgqDSz^g}~+VC)F7vWO6-7oy#40c+ab=tbsIHG^>D#KX-RbtvAdJ;z!4jQJV!OO}*MLaK{p+jjN2g*3^^SWmEm?6N<~$dcDX_q)}zWJZuV-@2ol6)MTx~i9lNQ&2S3<GH_YVSlz)YiL-(XDF|5!Y<W1xT7@%aTjLjw#_0#HNfK~8Dl5W4K}t@BOe-Uh*`ZTa+VL|T4!0zZY!Em^T?_luDmqwlPD6LC)+>t!{X4SCWrw$rRt){B(dc|I=Y(1rwtO6w!k|h4okHA0UB;Pb=7jEE%%5+TVMD{25e$N?)s$Ag14u3|s6*%v#Aw2PS7sX*@!H4{psleA^4ren>D&|^4uUPCtSw3hlAm%oD2hnatE-HNR*M_rAi#VdXV+4l&3Zi@qz_s-5Nj<;?3Kr+F3(4|`9E$-2a)(`j`Sa>t_X;C!X1>1E}pFE)G#b;Vt@<mEXigABh0*BDS>470iG(o02s6n9=XD<>Orl*-PSD`8@>%F@4z?FsQ@u@djBn`8gMW5PVtD`r`vLzS575R1jH+jrBtG<H&GaOX90>~sHA$^C|lh5yZMM7rW0U-N@oU!wR)Ab-On-nl({2H)E7!s))OlMU0<6Z>Bv^_;qJbV>dFO>VyR1*u*)l{K+pO)@S-WiShPmXOa!=Q07ha*$iG4QNiow5`LFWvkgxQo#o2w#%ymtCID>)VU^9myo&&;Oy!>+c43$Mn5azg1MkQ5ug%x}yW+w^M?R4jXPcrySVq@b~J4QDx9Xh1c#N7)mB_j~4cw8O%gsiV!9$!4gevPTKsn~DOQ9~8Dc{gl1MUOhiSkGnHQcTwT39*ul8A@shun~Cbm0Ch*&vcG0b=~;UgXqv64_V2p*9UbGxzMxF?i&FeeB*vcb_*Z2<AF0)`v;ZQt4s?%x@rhwv3HJ=w@b52iMh~jH=$$S0TD^`U;0-A$F+1_o1+4jgFQZU!AZ%J@|tkeZ#2@KOC<1kmCRT?u{I|LM2p?o`Vqvr)fd{>D$FvB@BhN_oM}lGdO%S3#9L^uxj<(nPPEu!Z<Os$W!<A0pVadr!+RiBRRi`J>Yz&ia1YmKXK$ay@jbd65A4jV;Lk6M8G<G%F$Kmmlz|O7Gty%0PEr7F%2!~}(s@sQg~U}HA~VmrU>^*1AT{hl=ON){Kkz}4q`4@7eC&4I@4}Qz;7C11{_%43{UpvPDdxV5CsrNnK0l)KuN>PGA&mrxL|D3O5pLD;UnI;-kXyu8c!3TI1g;w2(0GIu@q>0oieg4WDr$+<|K86LKo<hexjU~_RRH*o6c}MEtf}aw4`WQuz8n2K4<``gg1Kr83l+R$6oGMRL%#I-M;H2|#C=KM$n}2;cR2xxMh_OsGBjjF;YTXv%C3z=ldSarGu$xIV7I0Nea6=-Av!LtiAQ7VFL@#96zHvq_)!_}yR_+vvqW-aySdn_&DiIG3G!2Tdjp<b&uRfcX|T5aO=9g=00WX=(OjKGQEH<wV)pKsUFoCOp^3F29mzk+FKp9ZL}pZ&0_Mth5+QPGkKoxQC9Cj<p3|vgjMnV1K%iD(>vOzY5ZOVA6fCd`0#;`$_x?JTO|_KAxx}Nlj%cXJ;<E*zPeBnD<WY*%&`{HVG^yDBS9=g535WZ4-5ItCPX9L8*e2*@y2%A&>}Gz+A6{|Nsc<1b=jBflD;fv1=shXl(6q=^nxffymq4B|K7Umc@YR}};eIBQ6Ht0v+ZV4m6mrF=cnd%7Bf`vz$pa?~p_%5Vet3WFhCJUK-GKjSp`fKn=FBPR3tghjj#|<dL8c0ss7y`O$!8h;e%){qm2N+2i61U%Ev(;;pwP0RZ+D;Ns|>L)>%jNIod;cBz^bjspFrRqLJdcN-TJ09S970{XnyAEG|7LYeZ)gJeR=Udx3x6D@`ZF9)}EecVpe=N>R%b;F_36=r;@vUeg)9!X9C_=aD+B@FNBay;9JSL#C!sZS9;`54yc$#SOVXJ)oshS2rGL1%}oP!t%>v5!)>glW*)2)u+^H%+Wsen$$s#AE(xq9dq`RMOhh`(7#D#dRw0>`Q7n{p0Nz$m$=jLWn4DO5|8H6I%?*>B!uCwrx<+>>h%t;Sy_j`0`J&VsiKkB&)kcs0>M>ee!%us$+M@}hEW}`khsns?@E0Lu$=uxN&U#oat;A~7t4-r$#adXQ-P3SF>r?{2{*tS{9E;JHbKW>a<TrQ#DV(e3_zdd-{1i%X(f;5Z?t6pU*t}kzL{Z<F#(*de&n1YRHmwLa`bw?)9+4pO)Br1r`x$x9KhkN49$|VNX{+^z$$`3;rU%SgDAN=LnPP$)2$V}7;xAqHygJt)xF^Rca%okDNSJSvH;#?K*B5)0-G72FGXMr4JDVWJ5%0Gw&tWz3HX+ap?HWLfqqQ@Afj_LAr?ML&cI)-q1PI&b)1xV``^(_EPS*+BbRwWpL|Pfd1qd>Dr|3ijN&);5$3c`5K1&-n`t^+dNVi*D<^dVpizn}JgF-rLN5bS<(yN6TfPh)F@XVM#7rz;99Zt<YoBJ7o%0azXNCWH+Z$ikFsgQ$$6vi&_wb2ARFw)o?ey==PRFQQ2F?_~v4?-PNF4;<)#F74K$>fG%p!2$oSQ#Sc3B1xk-=pG5fERRW2RaExzB+bVz84y5GR*L-XI~VtZPRIksNSv^zO)}rz5s~b4~~IyT=Xf8Rlwk0ia5eT&7uts{u&b7PH3zdSQ;Db<q(3uyV(a|ZqjF+dm1a6=x=v$aH9S0z}t&HU*2MB4gbdDqL`QpMy)wrx?8V(3<g;Ry*Ay(g?AadOjHRoMc7pp)s#9^3uk_jhIA|V<dUC4tm#wAT=AI~2NjYwqGUpzWKQV{W%t_#@ja2F0#F!UP064wUb|;s$F41Qh5ss<LrL@wHLXX-0g>3n3><zLnWNW!7~av%cBhATfeO~oEfi~@-(Xl0hUlg*Zt^`s$oJcZ3|t;PjE>CqX4Gxt$!GGB%je7dzz##I=YI9{wB)8{W>Uh8#)!y|yA=X`=#yZ=11&2aXzj4YB($Ps5opZ?MP#uT1Z-1PTcRJ-9v%+{P=+ldJOn8GCDo9LN_3VlMa}n1m@aw;5J3apu?Ktdxmo~T6?Hj7xxH4V^~?8iz?wh=2>EL)039r!2pIS3wfswuWO<UpJ%p4!lb3(=gh_@Yk)h3H%{rS@t3W#y;Fs9Y@0Do5|D&Cls&kLdNJ_{PlX7Tb>&$C;ow*>o{*ea|1lSt5Fwv{wy9e~VPL;mMV3!hFLf!bA!ImMM2GFQjhtago7-^l~*soi+z=PL_%i^6GAxJDHaz;%gE_Z0Jq!?%H%0J3BLK|p)Tq8(}RJ{tTg@?*^D(DhHI%&yN6Cf4pX$^=4?0<z9?kVear=wdHjA}FB521k|5zKpIGOc-G(wERvXm1~W$~TADIv}Q=w0Ez-u4nsyqfScB|F=CUjp)#Cj_L&5V~_#ZKG}cyt0P@HphI}{#*84bJaw?=HBRN+MqOx7|7@}^>=QTS{{m&WsTvX*yG1{*R4kV=!%s%UDB)VsGlaS?ZDEuY<qR6mkTNcE19wccsNg80WjM{lyW2eT!17c)^nbki8mN>Q4Uu`fL4Vz8^9IUd!R7wE8MIIRy|T%0-%kN>iyUTsj{r3PTY-t3?7hW*8#fJ*9T#-uaai%BDqO*zcyI!iChbxsU9+j8DOl#@Sv;df*p)H$vGQUQdy37NlA~Tmb5r0_03SC54G~SIQzWD8IDxzmU`qkICln$t4Ni^P(>AB^@$Tg*;9QWVi);YWGEW!A>8p;>V9@3x(ZN!G%Jsf6_gQa$38MO9X=?+0L>|#fMa+tSN_AtPSUbpk(3l0*^nz@sLP(T{XFT|i0(_Pj<)mD+B2f0BAtzWA#jamw#|;Qnr=N*HNjbbowY)}?>Kj<~99Ljcq9A5DMb@vMJ+r`5VY;;N=<x~Zu0sIF>TmLzb809RND-h?qN<SJ2!-Iz6=k+qSyG2-yK)1N2=Ch##@aDobZ;ml#i}VAs$sCCGxH-6M`$b2aRR40kKZcV>H}a(ApWit3_L3{w+5J$sec>8K=VJEzL>+AA-xvm#B#!t3C&Fbq~{^uI*l-ngfi~7mxwD4F`$gGN!!evoH@M&BP9Umf*t;*i7!zXIWQ;7uK`qbLMe<g**!tP4YS<=#@=sD*IbLlQuPrbZIgK|1Y6=3x@0HxSEsNfiE?zy2M!zX8bm0tQN1DL#y|&hl~$t3N?L>?hE)5!@We&4z%0i^*lZu>ek;X^)K#k<h;KdrKP2L*a66s&Z9<G(OnOGgW@&O*KGAl%47Z_<;GS!YM4mTX0X|+EyJM<IedWLA-U(c>Q-5P*XgpxFcyCJ7%Dcm%f8$&%eZxH`Qf1COy@m>n#t>8Vkq4N`Mp-8nAE$KH8Y6kPvA>vO5aNYHd=lqf3_uA$i;Hyv$pA+alp_3|iPq`(!QXyAd@wJWhXhoNc3UU+UimLOAk#1uKz0ytKPm{gtFD_=2V`!7ghySDRhF&X!!WspsFI(HHG+u)9rz|@uVowhrxW4uH6Le?n7KF{*|`8N8%c-p@w2+8zOzNIV-7A<S42HCe?e9qvK(d9|KC|HKseJ*g74&G@!cYCR80zE;j7*1B*rBy*?_tM>?#iXKmwC>uG)otiWWpBAdd055_<}}mv;k_qn|&yYt#aW1A>*#7v^7q*0Pth_+|idi21K<xRXTmAdV^LMaP77<!xwNw|DPoP%<u!Ww8H=04Yr7eO>`Pb%pq#33Rb1x0!Wb=G0?E`5hFxFALs=!Vt2Rip$q?VIdFMe4YZWk-rH*K)vG)y1lOry{q|orn{nQN_c8*d93g;A@In4SJh?!Z6YL%qSqsmH0grcQ8r4OnglNFgRvlZwjFs-aC7KN1S&%p;WET|yF+5d%yR^`0wKtOSbU50&cCQdLMO<2Iu*%k=qcUzM^BPMwJAuUbgppD!5M>^nXf*lteL_qj6+|6^b+h&DWIH4whUCGAtvpgNZ@3h99MJd$C!ozY<deSD6cRHf1p+72OJ6i8OVI<u6nZ5CzQ?En8y3R;*>J42udC~o)!W+&ImRSH<P+ZdHyyY`qKM(IYV$4%_KvINjB4$c7=$;yJ(^eoi|X*?L1Jjg<XXx64eFTXV8f$X`$}NsEMHm6%ORlvy|lngA}zUH_ytN8=tnd_!?W}x@Uqe6?vuh#L*nfc2SGs)taqoo;T44H(&o$i2us2JWC)zOY_`}6~g;$UTKkoQQ<YUd@6sNpH|$}h&`|0?VSY+b@C#v_t@Gw7^epC5wcNbT{34o0QeScAdlfuCWhzJikx7NK1zQ6Ik(XaTruM;{KU|Yl7q!6&7nPYpBo2)i#GUgVx3<jz_6KkPC6Y2%Ysmt3+|4oyiTOEIEqfVfrHAQFEw-Fy&DUBaGuV38UhDYNia$6GU+pcs<2&o);+LGG^-nYLSGc}0yji^hUjB9M*xEQ#6R%w8Q8b+IsE>nPCEt%6d>pp(in9Is);6?aZzA1Fra~q3!|CH9YbtXGz-9m?mi6@CYZz>N31mRUaSNx-3n$EBf8qskYRnK?d-J?5@Z3yqn1u(Rb#RwvY7=_!2rl{WHTHw9{nhBb%Mn6sdw$U9a;!3QxMj@y;4nkxdLEnmDmV5qh*0LTCd=i+nKK;2H~SGCi83(+r89t))jTycQ0h6lo~SQqpzWWd7k0I@PMsm2RV+hRh(Sl00vP^II~a0bbMm%e~{Jw$Ti2>q+X;&E1QjDxHmP9PVfc|fPd_LM(cN+A!QFc=WCV+_Q=Lo8(!WSl8!MkZgvAaB3Q?Hv5Sgb>^HIajt9T(Y6S4BrD=={a*W2V?*v>+!A5R=<cp)%l!oncDQA6%i-7FK3vqs}{Z2{sv4D}1Eq2T?G{Nv~7;F)EwTap%SuEx^LcBV+la<gPpy}s;49Y4nSCJ(QV3Tg24aE5x;K$c`C0x~plU=en3_uQAc$;SiL9fLb$4ASz^ni?AW<l3cfK4~0K(%&;7TsqxjM1Ra8b&Y^ah4}O=K456@X7|3$?+rsrpFtu$S^khV}}2Yj)4LkPKRb0JbaX!Nv28O_QBPkvI=C9*)LW0%cLGv$S5-*jg#Z9YD?LjnuY7pplY5%UD!?W5aOaILDK90@<ASZ!5`$V^5@ZjJSZ&pF74y26C3Nbr||sy@r{Rk`(ytbGi2rANHFNR9eluarbhFoIJiGM2td3G)TD1A>=gm}OSBCzAaAP!0IvXy!a9b*Yfu;wg4O3$|NkO%x>_L<#;Lz0M9L&nCMzXm*KR`~0RjyV!~oF%$^gpHCn6Dx&MTsN@4BX(w2HEwY|5l;My{=%t{w`-=Qg5{YhTs<$1biODKn1*UCN2ywZ>Uq(tqZsPOT%3?<&kiNgec{_`2gtmteDyKUjellPZj9{}(yv-bLLw8of!HG5pJL`H8&{l(?OC6(psb*uPx{kq*P?U!!IzaU^B#zww1Ra!}!N23@xm#*n7$&C`-O3Cv}f#5JLDWv}aPsGVjZxejIu?N<J##G4~&DlSEtA?fT=p)B*$NI0Ae3;`^)hfOIN%Tg5eJ}0Nl&zxWt%2I3F)Ze8-nHifgr(}DwEbC!`aqYqyH)-W?6l<ZFyafvrMtrt{0z)_}8s%LKyr57fZc(?{#F%iVyJSr?l!*poKCXe;WymKvDW!1|2F27}n#SAlZ&Om?X`rZIGna^nC1NV%(0AwsQ3@3?^HWV-#$+O$qLi9biu!6zdXEW5i0&#sPT{_uj>d;lYtu)QHrI}cqU3P0*{4hAzNdv6e;Z%ZsAnx=VWGP)+Nd4*7u-6>TimKK%+UtQ4=ac(GXjAv*n1<=`nh++2v@#CW{*zw{kSa=ASic|AN0&yD(}#Xq9>pB=YRNdX6$=UG4j=Z-5>~>pA-AtQK<i^9wp~X7?n90i1jf)8&__7*bzRRuq~0hD`_<g2jH^j?luGm7%#IeTb4HE1`(NQ@lXlTu=I>GdVmL^XcHbfs<IrPhZSA8@Hn&|4p$!3I+Nprec|?BN;r~4lSDp=jIX8g!>~b<SFu@^C7JMD1+x(i5r_&%$Jb7xACknQm!SjQy4f?Z*)x#EfAhIlop)f_XAwaaz#4#8NBG=FuV1E(Mh52{IKbHj@vdvSgo)$eBOe*X4)0L=yRU>CDjht0c+0F%6!oZVClxGfcQY<1lYu_Y>VC6TrLx-8&=$j{wLF&BL>?V2z}U5PLj%D=*kG@)4PM45I>+y2A>N%Ux4<G;F#h?M{C-v5&pDh;<*i<o{Q@&6oLThZN(RaAQKwl6eYOP!8uOv)frDk@o14PcA2}3T-D3a(O#}#T0EB=90u%^fbQ_H};big;wwn`k`Od8Yj2fs!_}MiIXaK`703;xg$OF=VI2ch=42|P{q``&|O^(INq{WC_4975<LO=q84A8)UKmcI?040<2s<FNWTHDxF{VTq({p&NiV-7cDHZz07CnZIUf$eWs7$S>1P*Xw>TH`$ql1~v#i?lps`>2N|&aGdLyV6i@R0!c0>9irsarnr$BLKl+IED0#^+a^IW>fM#YQMn=mC1|feJZh)V3H5lzj9t0Scd5HAT*H<Kg)B**<GX^CuykQCZ5r+DEuuzwUm8X)2SBZBc22)NTTcIGp?GO!7RoH(jlS_V$O@|*C>O*o&8#|k-r~MaF7~3{%(Ns5WmCEseb2NTDuiYG{s+m(lRpl2eLOaM*2J!2tw_Os@W{UDL_)2M@I|($j4}ydnv+jDm>v1lt)|N>-$wiA$xW&hLIdDp#6A*&VwPSSVW;k)TL=P#s<9d&^spO9#i@f-Qv*=l+IgL6#PfySel|U*+I^kS{h|uGiTyOJfJH*hd;d9rrD{OAMy|h`$6F)45*5Q^#O(|yeu4Nf`srhDhjGZf`EbhSZ8`hkg#hn-Ek0*)uwZKQ}1y`hYo<;q%un|a=FBx6~nvlO@4AmxiV^*ATjJY_TX0bnJp76C653w0Z0e>kD6q*e4I00GY=~!ReXR^mBZ^2*u~d~BS7k_7>#u5fPk&^=SmrftsJV0FR!TU`hk6Y)|;#dU;W>{G+QMSMD0ziLLeh_7#wd~c2^C1OJvv46&`?)1hr;$=SFv?VA~8j;pl&G)@d3PN!3|x!4suv;CDY_vsz$J!S1W?H>9IaZMQg+SPT5S{EVTbjo`{K3lQ=TCYpf!Z`e-M6)YcaVJQUEYPdz4iFkd)=ebVjY$4Cte_Z=^Rl{x)9M;uMRw5P09NEn5Wu_L)->W7UiDWw*@)s{U77f+5VRbb!$Zx3ejtjw|ybiIc9tik9AyCfBV%1+*Sj;~ROIb~7mRNgPT&bRBLA^S&?6z_%+Q!kWJtBmro(yGS6`5CL?nklxKAAT)M;HhzXB8`fX=_8CUi&@1i_KOkFvnRFoB}oLsH&YE)6?;rRyBV)`oLcXu%t_;DCa9&(P@?*E;g!%o61)2gQjX3(+dLc&0a8Vw~7h_eY-d@Qal!25!_-t8J<;|-FtrO-IySI7o?G!)A&K9O}7-j3VZo?55I>Wwu;&h`~qf<L=KN#^Ygxk*UW86A}6zmuUw~A#O$6SIzt*H4FDOR^G9vz5H{32yml)0mGixLKDcOIU;NK&gyf=KDGa&7n>R&xJGk<@Lt`Vn<$;rpUlH)b8To4W;1D%ch`X8#_dP+CC8J<P1iC)WAL8wL;C#M?o1Myb;+l3}PB5$<dFiG?bvzG=DxvBnaqd1UV|JF{JjJ46%RUfbp1+2E=r+cA48FB7Mp4rDC<}q?hMXQ7@|w5M@?Xb<B=A$F6N=1>zrm@nJ?ukFm$ViMTT!3eC9{^(wZBWZrg3nL5W_fY%Q%D{Zj1<>yLr^cW^(t_|6KOARwtsx_9%%SMo<*9;vi4Ya>x%bO3<eFs*#`UuP%I0Lng8BZqKo!1|_m_t$6NsQxo_pW-T<OX@l<k!UCtQ#DQZ(*ITyCEWT-*A$cQpknDAk{?rYX+VO>!bKeeX5ieio<d8r_t0)pdsU${j`R1id;oo?HW?h|r!)WWAM)Wwi7p(DSpbynrA`n4!2%SwHYE8H;DIZ86WZOz-{0qVSBh}LSFc?P|g@!%mAVimZ=^*!zVLJU+uXGkN*+vfw(g6jC-uqIFK@<Qz)&xMVc!{%NRc7)}5&s7YLAx*c7I6^`0%ENR9)gabM&t+m+SF`52o@!K(uTvqzUN44{2caYs*!1X`-jL08qV;VKU1Qk5qI45twlM@ijLF$Yb|ILKDq%xg%_Ak#?)#?y5K0<Z=DQlqq|$+a;%2tWqoY)IaaWC>eK`=Xq7mxXT&F(34;LPkl&g;f*#ty^a#+W2JGs5O}dth=S)9fDOf>~t(d`sP<7eR-06UD3&fh|yQz|76+|Y?@YLa@d5>{hG{7}O1RAJh{d@*d8A>cprCQB5o^G^iFy2Hq<C_`A*_A7IktEH7s|dFc2|wT&HLI%up8IF1?k;A7R_@K&v2)QLS|EK=QP9CZK!HtO_}-A~Cbi8LjgQi;Kn0VkqS4Z|M=|M3A*dEU9XuP@CEeh6+%Bo@%wiCNFN9qe7j~cLb#paduhZxfEzEVszz=6`_(ZG#`JY|=C^Aix45mt;jfkh(0YD!VdMzKmrUX)30f33J^i#0#lG&mROSJJ;W|Z`>`E!)DEe!V?McaJw;Otxy-zZ{Y_bN`t)Nw0-FZ)eCYX>7_#3zlD+s{nCSo$wEoIJK<>>Dw;jUj2S_y@iJJO%)TRb)dt^gnX@LHed@xHp7=D1mw(pJzzQzVrVCy|oHWtz998_5paNM2j?uxz#I)7E#{e@{I0+Bv_Espc<$@TJ=Up+o98r7B@77LjkU5_%8fkyjHA&yBuC#kb+(H?;A07C5?u%%$y<^67_&7?uwJ~6IVUe1RK4+U{yj!<oj}cnyC^sKRsAC^46ij#xp~wa92DRoS|rnJUfrV@y@-*6ZT(^lji%RLJ%-te~0}y;0iB(R=5NZ&~zjeIo0f9dj%O;J2w>Z0x^KfEp7QZ_sR2bYygX^x(<odF=pFNwIfAwg9e`!%HC_LRkQ`q4!;{xQVs|&;6@Yw31=n?PT5<|a~n&DopXX#)TaI&43Hkd+!A7cbu)NMs9tZV)bin#P`yEQvEn=Wqpz=#zP(^Z0Zvb-l?_EMDCt(o+G)4G59^bx7a2o-@K-YPtUEBcgQA@k(@PP(i9w$u_-+W|hmPar^{L{-@IUoiAus36>R`N6$FDPw!9a)6N0RGZwG#oIa}<ZgD-3F1lH{i1&c{`@+Q76R6SBTD7gqGU?kWhS$xq5GVTIxuZp0R2>vEw*@R!!_FHNBw+FFmRotU<tY-vmqP2Wfxkw)mQ4kyhN_SI!;$XMOtA|y6i4Qiab_D7}eWRpLeo2x+z?G^17wcH~JDp<w&A)+!(qIw276}sGp;#B{dp#$9U)t-ha;@z#0SWyPyyNb0j5wv*ix$i_eVl^AL#k*Tqq8@gDxPlVR^2kN!-eYclv@@piz)aXQ!X{D19TxoHn2qV<Fmp9^XjGKJWkpMR%2&_P&?UBnKA=_%ZsT@@K^@ee0=a2;%VL!TM1`a@=8PzXcoh52+9<0eh*@Swv9fY#(Lr=*dP|FO<-;(>Xnf#7*8WC2i%YWH7A8UzPEW+5i!S!!EQY?s)|h3vk^yM09mcO<q*ga_$pGJ#0iXLAX_bKz*gsBxF`vc2Uit2f8AW%{O-RDK1~$}_7+(%KV+Bki5a#NWaHfqbkD_qUjLFcD(?IUX^0LvBT`(_n!}v~rdxQv0Hr<f417E%?geu&286PoY%JIPEtDM~0XK{flY}xTHOl;n0+9{$ISg#8Y5!vgIpLit6&oVWajT<2e{B?%;rz?U}(kc2PF$a`gb3i*4PZd!0LFu#8yD$DBl8V<-T$oLU04V>GxLO0Kf`+N4woT4t*c1E_o{Hg}+c8cm5rWem*cGn^ep%H3;%$tniPkpb+rdvAz>SixhoD+WTgh_-7%T-D$Gs<zlHk054nRSm+VqC<#h0z+wL=@Q$EReK#YtBAjUo;&GpL>>o}uG+f~RJ!HQX=j^oFd#%u}jPEw{<B+a0yQ5n1MyUkANMyFgnNkM<(x>R6Q&63gbpWzCIHZU*%foY3uIO@=bcr*fB;t@%f2-|~sYYu1Muu?F}Mj$p>DIg=`U-I1_ubvVN8+LKM7zB0R0M~s8-&rGtu@PjRrOeYHZw7FUNN;Ue;rlepWJ#{gXL$#`^vOyR&xC}VPiOKZ0$i)GrH*0{J@Uv8dqDy(5C$wcZ8Y8~|Otwn?BqRMc;9^v{?Ui(IG_-L3<Kd+(!;BEbl1oS!GVDZ>Ld3eSiywYY4hU5J7Je=`In>L(-3LVUGHw+lHUiyc)F>8~G|IcyX~z%oEZgnd1VgRSOo{XYzucro91Rl@p91IPS`22)BET%Hlb!nIdo_<rv8~pzEdBH-GCApdF96V_r33@ThzXjb-V38|-NuKoo1iHue!uvlfykW32HB5OMDT6Z=wU@O&)4%5BlwE+Mb!gf_946r^5ek)u!3ffMI6eNh5INl#Fiv-0TI=JgP@{>vMC-x2l2Jznbf$;zsdp0rRl|wI}Z`L=KSr+?363cRg@08>tql;S`K%j-Al44J$eAxsvu&QK6Id%^AIg<apHHs9Hy_`oV~C1%d;Xa_XIk<NX6=oqL#YMT8}u(RnX|S#9JffJGy6%(ZO)i>v^Ce!(4H?;TV$Vw^h34oNtgnV*4NU==<B>&p2Qrl8>33z(zsvVL&KVEVm~?^FJ$z)<kTfujAXM`LLnd3WE{dvjAzw?YiKDD=LAFRYIq{m2un`(>oY!5VS)f^qrwl{d#A;9k4TRzey1Kj)T91XLnx$?v<tOzo=J3mrQ<yrLuq|{lr2ey-%WXhQy8-fUbMvwNxP*=lZx{tVEySsYT?8`+^0jFzt0br0j#|@SsnDbBoAU#NH|ak$dl($m&Ut<g2wbXX9By42%;Hs=gGWGV^@1SS;=|ErGLc+7ORH7}v&+PSSL=+xjq|kk84<%-q46Jo3>zmS*L}{x2SfAbrl>=`5QZvL`LFu?h2v5hVyHPu9ln4Q}wf(*|~oq~A?50V<ysl`qcqTWn2pD~>U4T%iRhhuTAO$W7#lj%2k9>O{6BfZf`~2zXd^;!e_n3rYZHU)9t?u)|<0FYs0dD{5q01Mh_*jY{d#rG#`G;`}UTNrd*EVoHQ6!C{0~ypDoTBBX+q$a6NhYfEF$&<2ie6z|v82IqIOXG^CxiK-Zmrp~c}M(&>DOi(_%{^qAaB)(qm8ArU5SeB28wXf)Hr=d^}6F(nTit%Qv#;!Y`CAKC#inIEIil!Iz7=`)q70<)*9R-e!6APStD0>mASu~55Zt*HHd)CcNchuBxn5vC`Y&4K;?Kz$uTx?w~+=dN}=-{k85%c0cJFMw6AXsnsz<eATdY*95d#^@sdy+)AENJwNYm}8zE?-Kyldxsix3hovaOeyS`R3C6Tu9peugTDELC_EO?J-|N-@y0^6(5giZG+mBLCZ0j-RC1^+kj@`t&$VO4|1>n)goB<5T7dMVr8xSsHCDRQG^jnnl;{Wzf(g}xZ00djYg0#9QQGde8}Xp%qP*aJko6_f^v|U4(Z(6)0*I_K-;MIQxfd8+2?@eg;cjAcY+8R9+Cl~TVMPn3I4@J+aGAjV*iFC^aa`!Kn&P2>6KXbzx+@k1r)5MQKdO*`SnU$U^85wgCUKiRNcWMUVZz@agtjmX~-K?1q)>I>&>Qd9?g3E!=XMVLP+g#05m^23#l^mhQq?a?qgYh+6}Hw@sUkqy2lJuQ7siTP|Ny$GKL*r_wWP8wf+Xox`+ZH&1?sZM?LY{MAwFRr>9^`4`FH%e6{^#T0=?2b_gq6#af>89f`ZF&?lywvb<gjrQkewT70%AbF#u(L0wPDklCl%6EA{_0@u9*iS}7f^AVjJb59a-vw<w?St=uAv)A_OD>Y=_EV_A!6?m2ed}0ybS!!?rTtaYwcb2A$Od30(rKuTaLQ8QLIP9w+YRxcURK)^)l(^2bthW{)GPG0=QuNhJx%{YSL+FoUId#I(PSPEWl-2xyRg-Ks*@VLNCmM^!U$6niN`6KoS7-_iX`Om1S|Dp~Of9yN`U2hC0SE2O`KcD^5Hj*I%Z>BG#M?)!qWJJHZy7SVev(t#ht7`F(PLw!U5abnm0>;+vPYfY^rP90MHHVwq8Fs9qW_<S0H&pixNmWV_@hB<l(YQlIToqg-#c4*&c_A<;CRyU!SsmQU|qTMMG<u!lPf=%`eSKPWMrM&uI}Fg#ag)Te*DfvhApa+J<LoyOy=#MiC4it<%^GEj~G+T8N4_*c`q2NY#q%3UnWOq23D0J<H!&yIvlFCG3OpPY$s5E?R1&0*)2}olmc4GzBAzsD{Sg$s!Ln(1~m~TECvV_H(B9xq<5=lgAt=x5o!HPjNGzy#7R^0ZZngn5#G~QULvhMfjJ|s;Wc=pK)d(X_jw(Ru6AhDR6?4Qcu>EtvuQo$Y4?aAGs-Bfcv;n_BKaFpZ1M<q&+*hIG23X&t%`!Khn|H<FTQJ}Tow6w;OUb!;wb1nb?7<=x+j`@3KF^gD{T?Rk2w0#(P`xms*<N<YE(tG<iuDL)sV&3n_8ILZpSZHgbFjm2@DbeN1(FJfVMJBLVH}DA*bRNUwh<QL=#r$PU|2|Hqmf2CHy5ZEt479$vI<%%imf(W|8_<N>Ryi8cgDCmB`0FRKEHd(grc0JH3v5&y>tyNl4J-;MOza?l14wz9S#_@kMvwvf)g;@!B;Qf#`Uxjq!|>)ikD9>>xg~(JWE*=ZI#}!fR-RkV*7-A5y_K6-H8z)nqxzb);2kiaW?sMt=2jBT0j4h=q&cta$Bk=Fo9ucU-uz3cKDxx_60qfp`aK{3o<`lnJ{)0TI;q)lgseVv+VPUQ`#0`q;c6*@IG{K8Ow45d~Z!KU6e@b|ay(pg8{4sv|?MCZ%yGkf1{Pa2d_EW3y=URa^FeVE(Z_K?0g(Y*vf<_Fo;I6<8a#Ah<<Y`ptQD2B*~)MWxW-P*~VaQa+!x(k(H9ObvUslD->QjO_v}L7Qq8V$(xt$q`3QWWOd*#Gn`)>BWZM3PDBxnbzesH4c(^;|3ciGQ^YXJ+Ze#`af#!seM?PBNre#?Y79+ZKN!Tn(FIT%XHQu$s9J!WeBiZDf|XFCIjZl8THH@2;dJ_qUcauv@y37HFC2)*qP$3nujrLYTv>2fTDshDC$p+oGw1`l$yyMeKZj%DxZ2<u+Sa*iV7iA_9hq8P-Ri66(K7sRrNijM5T)5h->8zjmCkS<;XSyk*tBi$Wtm>@k=W85j9Aq+7`np0yL$L1huCi#rj31=0GZS^PEWO84&5{Eqz7R9mM}$SSsL1gdfcHtZeR;3iZKCl^d^AvGJX>M+MZ;MvapIfl1Yi2sN&lch@VWgvG#Q-*~I2BH-;GN58r?iy!a;U{@wj9HT;`gA$J$s3xg#Cmk6NBBKP%joV7`k!G6`){SWDOQVy#6n2Q8eyk|#PNa$yrVN2(Nostk50P@GUef9bC<^to%uXu!-Z*f8n8|mO@RI6TI<#a()P$;Z?D%rwsg6LfXpJ0cN8c37+dlGj^i;6A=@#`?7@<@vV(BUhVqyzL%XY{GNx(WA;30K6#^>~FRoHaFj!fV!FXHJIT7!yQ2ZS2Sa{%IIOc64h01!D5EK7-DZt`l(ws7Nr#r;l0`#!6-RhK957aVW`Hxs{i1VXu+b{imQk`z?EeczB|C*8=Cl@uPNkuz&-t(K8*iC{S#jex!8DH>@s$S4G1=@;;u^!M}L7j9~`uIhJ2iqzh3)sj^gT&aJvjM9tSV+l74ydXQwMQ5i^R(GY6rJj9%FTCU3g3hGX+O7Tt+sFG8j*+z}(xzA$q7QAh8l}Rzq-9IJk=C=s${=MI$EoIBPCYsoD?O=weX>_pDPeS<{Q|Q*4F=yy#lWhqf5JOa6elI8u_q%33gd~i2d~$f3d4lo#2G4jLZrQFbbC5!WLP9A4F&-vEFP5QB^QR?qINSN0XgYA*|T>_vuYLymfY}Z8$j{`B+_>cN3~G%6cCf7x-NNcgwL}?4ziCB9peNQ>I_^fl>1qOt!<XUIS_O2pN+JRiX@>6I&4CJ2K=w6mX9NJgb|6AI|f9bo9lEMM%V@pi+BgSs6dn<V5d|sxjv-kP8t*O)maV|!x(3Pe_~^-T*NdH-Sl4G)=1oWW+3|;flgPi4)C}<&7an(bJWuUMt@}0COoFz<@gAH2G)iNrbS)F$MmQl?(vCmfuj~0=-UM{AJ7e}Tz@$N|12UtayWQ`PoLSpNbHutI5nv??SwYur>v}ncq<J&zvLv8@;Kb`fiq;fpAD0wD4xw^Y=l@ubj<@*E6UMQU7|fL>-MMa*BR9av9cgdD4rBSif0^1c5J{_pJ){?PkslGGdnE{@_=ZT$(4)R(1F83G`WKY<)n{LBXX7_Mo)}{7t2xIVMyQdl8*1y0^<HIzi!0sWcXkkp+yQjVf=l#L_6|`K+9L0uVNI>7JI7PbvWC^Z}FCZ+T(D>0X6?=m?}boX%T*^Al9fxJsbp3vwayZ%)*4v(<wse1NG~KJ8}0#zjANeI8S~yb$@b;9_Cb_OjV`rdK^1{YOVOf3&5g|ApthKzudg@Uu-gMqKW@2OL8?_f|)2*i=@Q>#YHViIa=z(ojobU<h7?8ztx0}J+6)pI>m<UA4p!547J+5Q|$mc>XSYWAv)wBKFP@F$V(A2Izy#zUZU(%NC50MrtyNdqQ@r_$T6T)*C$s1C^LcR-gnGbe$0Ja$a?E9S^tC1NW$NbWw;3KG@*mz4x_*N1A<OTz;>VH3%UQ@Slc}z3N^K_Z8bds#`IV2-PQvwSfU70<E?NfV@fj!Cu(?|`KTIC8%Yrk?4<Vw3W{G<N{|v!&$eiMEr;i+q-0Q)cDw0hw@W06^To!`;)@$ISHHdV98IG+Dl^pG8-W32u5>rqDh}AC*kD(!ZtnF3Dh|vWYvk8h9WZ9?$H$Tn4WW?RL`@p27FCy}*d%NCQy6e&&h!tma^<p9G<E}C2K}zk3PQfa^6ZU4MFcCm`Udh7d-g^&uw!0+1ssqG=4*-9u=*WEs>=2E%m&#GG!rkNpl+U^Tu3IeTLQ-`P{2&%tf1KVpLA{um7*C1X_$CG6-*%qpEY5k-%9GhDVScL^_~F?W_bg9^u}`VtrXTbpoVCFr+d+yY#JneUwUUk0?9(mWNV~mEGhIK&4vexqBcKcvQqYtO$U1Mm-%SLYAY7t7p`Wa5;SuEY3qE?PJiy82m<k`7{pdAt~TWH0OEU4!q9wg^Dac3@YwGyR*L+;T~Q8C@fqKA+oo2m+V!hFI}tsOs0dIsPi;TJdnW_8h)`XnKSWTvODc1kmvTnT_{QIz0mwpIc6ghyZcwKc1VXI}tX|UN+{AS~rze5Ks7yp9ge>h+I|tyy>)<gCSr_HfRj%Axj{>b=BN&@@bor#wJdR*op!T9I*7VE2KAv3vcQMcES8J_ojA<5zYI$Qv2ff}d;DqVYF*rSTYhu2e7Uq4rZI*-OHnWC01pmU(t~h+Gv3COOb7h+q>%t(5QhOIz5}8>BJizvt85#ke=$R=@lRrCUPie<bTj7yVVa7CMSmkhUcBKaw%S(QK#q5@?GfW4t(Ipz-7R7us*>H)SR||yia{WJ+zyeBKwe1*-H!PCoZ}CR=jPPhBN<&DxGdW{TA=DdB0Kq4mK>7MN-T*R|sb6zJb<E8Mj?CNs^+Lp25tC50uRqy1lihdOiFX3O0Lt<#S%$8h&xkclu0QjP%IcxM91@8QzbQ;go7wAL*K2$XtSN1!vjW;;g(Mk*;@d{N2!j1F*ZsC!cUp6<mfWJWl0{1R;1?d{MkLi)B=7jMfNX7_Z`&Dpv;jm87uM{i2gt)g^k5%8m`EE<zTCBOl~U=-Z|CgLYgCy5Xr^~p_pP4$)4(>ss@apjTS&1lA5YY0b+jHSOzX|fZSP+x78ydli;IX`P*Mdiq{A$NT6}SihayL_2Ro|B+d@u1s4I`iOEZ<LbtZ1hyWlzOhwepb0t)bnODr8-4tSxnxV<YEb=kmQm-`8vOF4L>Zk@q2!kHL9qXBr3lR+%Z3865;QAl;bc`-}Omi5@$oC5TVAHYq`ySix{AzOSlQp3Elr==9FHMtbD%r&%J@{cN36qZCz-5})}{kYJTUENJ!z>oYwQcPC`3y>1^AC`PXwi->X<*APA6$vd?1nThMYvNi_{el6`r)RL2?wRj2dWht@_>sRqB#;dHCSx}kszcQZRVY*&(slITLWuw=l&ka~p^h(;9$~#-%-u8SBGOC&Tg{;I-2$m*&>?u|A4AUk1%=$0SWxCNXQDu8Q-nv356g0s#iZvcM0ctK5{m5m>A;|Y^*yQeqq6v3b<bTYM)Def+vj11kB$}c*HXz>O*!LTi(_1%XVPp;W!RJex{hBj**I-6cCAw$Cs2caI^)3sTYmU;(rkO_YAq)%s<%f2#H%d9<-E-on!37Kd7PiwRm(}lLw>y^96xUeX~;sWd9SBPOeybX@8TTt^If~+X%lW@Cm!w@!oymQzibu(@-&~Idy_&=AVg}Ex9h$X(u3BqFnR4^@$lc{k_dL0UDqw`v`G3R+v1zElHq#b0oRc+5w$D{+z0_iFrhX8)pY#7RW|(R1xG|c{8(8d5MVe6GnsFEEG=A$R@FAiRepfIrIb?cq=a%Q&fo@;{#WS`0+Ile0FnTCr*JLDK_<HZ!Oea^V7*Q3_Tp%9>OdbKw6B{suCHy`7{!(<ep9V@!6h)lS?n|*fgxaR7%?hgZK~K-d@_)QTBJI<zkKGGo=W9~1)Z1^6J^Xxk_U`lA(Evf@ddWE0i;^Rx3k%XjbI{4+o?wi8z|{Y!;^{PO>qb_T^ho|0Mf{@o&}WjMY0q&3jO6z!_LcC&wZ`TJ#NK4KiT={bljZobHV^$|5nB9UI<scuL_T>-MYM)i%@<%t_T)hTeK+xRTl5BC}t72g;g3SBY~k*V7<OrRa=?hb83t=utZVkyjdwxBlnQ)X8q@$h>8T(wX1K5qbA6EHMTzHMawDLYaGYb)+#&;P0(mzL&4iqO^KD2>s3`zqqg?%x~erL^>5DQbTWsJ9qLyiLgC)`xz<TbP-YDl9^zC6H9|exYC9Yv%MBujh3DkVFU9wM!$a<-eQoE)Hv2n&6`#g)PWD=A6=%k`XGSI0`X%W$lU@#!AU~koM7`wsa~=z?teEbx+N22GZ{e*c5|qQ%ZF_us@<~PXV}o>)x9{Lh#zB$e=p;#TpSevZcePdfqyaiC)~@Wf{_)+e#2jO5?Y86f-`jS8JgjdHLwvC_&@dXN&#Lptv#*b0xtq6+*74|XBbg2mE&yDk+I0Ov%vC1DT%X`Nk)TtVi2~`3?obVq`smdV-{wyIB<D9hzKm6j!;exeC2>3~a?w%pN9Q3u7~b@WPVV5WIf-wK%S@Edd#ll15sNem94dNocVCPesN@<ajSvI?gCGD94v7Y2qPbKmQvnRcMExWo3YLwLB&M(x3`NoyX8;HQAOL`X1OOlaX5RSIzdsUvP#}V}>vEsRK>J)?20NA9eJBR6eRjmb=qqL!Q%Fte3R5AUi3=Q9yVg2>r9hj1<TjaK5vN)q)yZ6$ZRt0hS-TP2gU;IZ>$gs{s0x3M`8S<v9vQS404JraCbGq@vKJaT3A2uTZ=FH3b7A1zl6}4`iDpzvS$~wKFu3oSwyBh4dvnC?_|8E&NLb}EPk`pTv2nYPagq0F(~s6LbU6huZ_`}JB1IBFsZyF36t;#jGYLNW#$X{>0~58wpj-Ovo2b^Vw=Fyd14acJn1ngznAz!NbTt>UY~7J2d3d6`Sx6lZ43)-$p+KQ>r8(wD-W;|qE<V;jmIZU^Fb*Wkg6T1x!^)^IWZ{ZEU#W7$b^V8vSk8pKvP~34;j2=B$MO(a<=)vz<FV34P3!2An42fv@vh7L)Xt6!OK(=5QN6Rg=YMtshtMivK#mnV%vG$VoiDfbttU<Ydh~Ur0L-j}ZmZh#2I(l`wq7n_!A{|3w^23J(gn=zrEfyv5E%_<isar3N}#+|{Eyo_9=VTael>?0>Sr&4Tpm~rI{1qPUD%DgEsw|ctdJe85Wt$OP3oqqDGUd?l7fbEMo#uK1SG5g@`&#Q><t;}?hBl_>6fA0*Zv7t{`s7Hg|X~ii{{UBXq=)T*KFM)LQ2F~<M{F1MuFz6Wk!CXD0_+aWF>IdT64kY=41J9rys<T<!?K^Qvm;01K|u0YUPLxRfS<PzBM;!Qm-`rjZHaBYoQP;pqR#umAjswk)})g`t3E}sTjtY1JxNBBoij}{1SG#nKVG~DEK73WX2a~!_b@TZd)J*)LSNU>M2z85ZjxEu+2pVXhl`EwQ#_6&u72Yo)DWPq<xbmiEMewzr$gAiLA2kHx<;Mw~>hgrT_e*yb9UhOESgY=eJ16o2SDDZjk!`CB3IC`8liA5c3_?M<D4N>n^yM{{50Ahi7iQj}_>WGtM_gR82WG+B^r;7GUx(X5Nr-)bLl@WRb9Yn)KY4B)A8uw>E5HBa6Y`Eot!6=o;#9%x-p|MFVL;h9)1s;0`g5W2%PNq!D2dqnUhmGeW)u<52u}Nl^bYElNNpp>|$9X6r;!=KSy)5}s+shzBoc+>Bibs#lx!Tf30);B!zmzPPQJjy^nD&}$Pq^!AIJK5ewdo7g4<MrPxjsu73`6Us<`NH{^w)cM<_ZRT+90<|d8l5p3uUC@l`jJr_}>wz+V+j!wkE>_2CTgC=6PI&#O`$Fvst2V^MXuEl2Vj0$|144|PY~M8)DsjFsmn0fM2ntlm%x>{e3~LR0d-!P=PBl3ltl#m!UmRh`ias+n9`hkaHMrTF2#tmA3Wwbu4Hps~;<~vV5pEClRzB8pq=ku{iSSLeeCQAp|0IodQBkW&MAmEgUsXHNRmFR1pTpAUrWQw^01dvsN-$`oIxD{ha5;!Ci^1<VU4h;hm&+Z%a>c^jtg$o@=*n68>nKM22;LGw#Hi^7#p(L}+O(0q34RL2>L}BqD`?$Hz!BWsjux!I5<u~3jO`|Ba$C6D6lU`nOI2LC58@x@ID)>nl~=as6sR+<_Oz{zA`hZesf0ppDige3cyz3xm<ly>+jN2KA1s)YCRQ0!u^aO3+=~{gA*;FLogp?%>{t^?Op<EHy3n=cS&*EZLaK@oQkb*oN0GgOI@yh&M5`xUvmiemxbcKEN5tRXKo_BuyBcMhaXo3smlIjc7q3a_4t>RN^NrjRNQul6b#9a<{aadxWI2`Bu|X>~B)oa5_UkJ`6JX|MQ4x3mZXwWp{AmKgnJ+1-add=#M79U}E$(u`H24+B9lY4pniC{#`4l&JmbOAkSbiUGm?`AYMz{T0X|2_wE6V^=cEWc@JuRnA6=>3M82sh*2&)$v@Ux4Qr6>t{Ic)92<p1wDOHSl-m{;H(WaZS7XJX!F;pH+pw<1O@nMEOW(K1C^F38p*A4Ql$w%N^Uri4aq;iiv*<3PvP6c1Zrb^z?uRHbcM<Yp<T<YGrcsFY*+ITN(1Us>FTS0}>8^;98w$Wy2^l!6NOncfY_TFJQEbgPLck#|fzA?~sn4mph4t*6U~1Mb%5(_EMynt>Muf$?oJ0$E7_P(_+vDp5otylmfUkp274F4GMy%|TUP^_(7fCcN-L<%10qAIV5p0<Ze_st)rU?&ICW(Tr_k$k(r7c5A6Q_@h@r1I?q|t&4T72VMhC7Mt#xSK6Kr*0jAlsU|(Omqyw(#XpfM`cL<6&7HfdgI6)U_!^sWqIWU9<X6^4$vOzdCyPk(gUvUt&S5Mt0#jIO3tW!0Ap6kPf&*8+*$#EU-4ZmN|E~+O1AXYgB&a%+Pt>33OWBcrN3Rca8|TMxGw4Rxn`7c&ahqvV@@2V83oo2g4-gGO_Hlz09aPHbyRryw*P0IbTk4(>4<VC7mM~>j196DiW-QFOrsr-ZJ^7~Dr&#a6g$s8WVH{6j=xN&gGnvdS{d#qcr-#(p*CK$ZqKj*yif2m`*LG+>^K^q}<0=r&JrIe5v%A}==fn0g7LM!^ae9*+D9Hj-zJuU#Do0_<<Rd-ftVG3mN(T@6#|24PSBZ!XW-gc^YdrDLcTB|{kC2qMiJWn<0g4wo4DC%cW3S=U$4&z8yu!YTpvZhR{BsZc=UM3h>C4XkjX!~Y_A5ph{mz{8ddGp1Z8qhLY_D4j^J7~J0TU~EBWru4KTQq+T1NFc9w)x*x*<@X0*)`PR?&~5b_TiR=WPK@Ckh{Qe6d`_jyZ2hZ4<mji7qV?J6fy6=l0%Zav=xk1EAx=6m){!hdY5+KA-c6KX#G{^3ckN+(8X@0{2rdDoX_XE)hkk${`yk_WbPx1S5x5EX&aki-KGK6KI}cTVA0+4-^EPfK|`KmMzMksgl&slC#NVR`thXB0*)=+6Xzm3fkKsxAc<dLmKrI0>#Toz9*mvQ#}eFAP7ff-6+2&H7w=@n0Wj(@4<F$colKX%^hXkGII1tFrJ)-?Iy5Pgh^H)PV<%BA|z7z_+x4m?{@1DgxR%g{u91cy_#8s@gHY!k_$<7^cI$BGrl(~<gpp03J=kzV%#bm8&F6$G+FAZ7H`J2{_0->P4|7II^6Os-l67(TaFR4(};*w0v1@LyW>Ro%n4jnkg3~&#v|Xn9YLp_%7E6;1(_^-+=bc%6|GI2NW@U_J*NUe-49kTtJY5p23#u}e%N=1#HC;6TRx>@k9==h;(izGBNx7Qr`duwvuz0`-pxY1I7Yk(epvC*8b=iq92vA!C}H+w>=ac{etUjkDVc5pn6>NRaPXMXKbMp<4umk8c4$R-R}h1s!rMS!Zp*9DqqxTvHasz+Qj<xgnCYY)fqq+>&3W&}ChGjlPKey3`H|g*+gqmOZ?dukZ+2o2uQ(bU0R+Wt=6J!b?+;N!Q7e*Fg5RB=2@_m_VK$efZOF<457$TcW(sMzD3FULs2tA-51Ak}aeJzlI6%!>|6&e`?TJKR*ybW-2d<va))x3e0^a=^vUT<$AeB1Q<D^vSB2{;#51qgf3-T*4J-mGer7$yIF5xQ8n-@sXKH<PsfW%~;^*1SNjC92<Fo<G5ep&+>ZbH9J0TR_x42esN(^SUiu#~`8Xk6$eqv@#wXkaej@onImP82{tA(Vgvp5-oDh<6SYfC`CS06K!Qac^!bG+w?Fg=Gc#=@&6`+>@}VW_G3JE_r@@;S#9ply+4!eC=yDX_liUDlBRMoCOW~Vux5P4A*DWRJ~%PHWzZz)?;)mm2gy3SJfI+4C$iXaYWr;nSPh_t+9#dr%YD;&|rCoaK5y|u!5zrCcs1=GTOqh)u@x6tBSuU%q~7$!-8M&QCz3#)0~QgzJItHZeNryN6`oyw;e5xeeRVX`POS&Cup0AmvTEw=x529fJs83tdfZ~Dz32j_G#AKW&8AfWBe06A3X_I9(FaFtAR56Y^2=7mc+^3`V~)xZCAlmnssu8qqbi{gr|p8%2Yt&V%UP<Y7;~yZF$+A#WVkeJW@9+gFpXW65W+>&;oyggFHr0_rkEeVaI^zQ@OU#NvEzSrp;Dk7@|c7%oW8Jv0%i@>rw@JY^{uqs$sH`{g8hJ8}x+p*gZgw^tE6_EgaL(_#46<PR&Z`p4+Iy&ni-Ar|vY~o{KvCd=FVa!fa%P@jBgP&J^rF^~sZ`m7|oh6I|uKJ_1a4Ct?1P6gI+}o7;3NDKPkx5!uXeb%d0ZvK4H;BRj24cx$L-xPjI#El1l+D8N+-aX$NRx9o#9I}ZT<Fs0h})5f+fUP#0LUMPZL+vNL*GVbQBR(}=tyfkuVb`abubMw(J4Mr{2T9ER52!;I?==CsM%YMJNNQFAf^4C|%ZItT)(GMSrq5VQJ+FArtaS%e=BOEJ}qUHWl79S7?Nw#<9<l3AGelVwoqiJ^<B93hp;I?x8VM<|^jYnc_H6bHJ>5fRoiF@M3Ib{oyeok+FscF|TBQ(5MIqDwzqwZG~?5>>O5^~_y00T*r8!|Y`E*A<wjps?nPgzi>B;(t$S}8+Az>c_i3NeKnIOVNP071tTN{?!z7z^E_sDSMU#C&9{D^=#n2FGqe;_vmEQ$h)6DBUC&-lhZ1BTTcLrfn2?yajp9r`p$eLZF`DU}iH3fj02mi^wyAd{<dROoM@EVn%|f9>f9zH8KP4N{HvB=aF=TucTRc&<NR49~gaAP&e##^DNE=Ev&t0CdK&B1m4_wQWA?e{730W2v-(3#PwDZCT(e|yCh9QzA#i(hqk>#yh0(jL&T~nirtG&WQG`HKU(rkc4YW&KvMw9wd-hJn$Ol><$RnN#<bCVdRS613)x5qv6`YIES1CqL;5qPXA=s$UEKW-e#9X@q&`mTI(?+*!r6n8=q#$ig=&kRgiY+^rD@q(t)x5)eVZ{K=~t#xJ*n&Q`JrTZSo7|jIEHChWElk>%@Lwq&P|Ni!-%gzEAy2Bs6k_*=y_g^#qfYRH(Rjbf452;VGJ5h;-9Fw>H<uuV!jH2^_-7mFD)<i83E~`+kWe)<rWrUgw|*+EAFi*>@Cq{=$`eB!q(Qc^R0+d1TxChi=x&GRCg#V97{%QEV>C;N<7wWDWpE>>G$^kEfbBH?$1_CfKEr8#7-Ec%}&ePfm<cR1={jg%J+QUrtnEp3*S#z&0QhE4iOYC)~)VT=D(i;475<IZxGzNH&H~L2H*ouYAnR+#{-$@rY&%oz4%5cae@3j4;W3q*5=k244wf&iF*0z$V0Tms_hAJ6vbx|F7V)K^6v6yQ_Qz&@4u5EL9zY#2}R|P$lVVTAk>zdL>tkEYCV`+;<=u_+*1OD+9C0isa~8@L7}o^B2u?IV3m#E65YsqM}kr3FhoXsKH9|98FJdnf%Z7UeQuV$*v4K@$rCE$DsdGJ#hD|k2oC*#%%#Xcd_l*HbHl+O%W%XpW`?p5k0*9_l)<;S1Ove36fxnxthfY9*pBXH2Ic^#LKh`rdETD8+|C?kT0ppAEFy47NAHGgmD=K>1nD;2msQkK6-HsnK9BEs35>lS5%v7Hy<+2!k<JS@o)r>hisPP*zM>Z8%_uWf`IS~&BZA4?t-01HqbJg=rh3ynRtQwMbE#iZFS@^N&&%N|FU2;$&r{@H6Vcml1iZdqX}jsCISkEzyi2meF$Exi+%8jA+kI6AFlP7(9K%&_s;?~P-WwR#yQgi0V*kmPmLIISClV2ho7cBU7y;iqi=P{$0iOt_NSTW)s`PL{8XUvo!%(we?|5KP0!0s$6&Ga3VQ@Z?qL)1_-4n=Yn}u|Tv_%QBGRq+$fcWFD?no8x5tudSY5jUE-mFmM&Muzdb8iqgD1s0vu>5AN)Y3c9;;QVj`w(ppW^D6h`$t5)va(ALK}3|!CY5QLj0r&qr_Xi(U#TqjbZMlN101_CITnnyDX54Hv&^c^b;Jg+YR`Hg$*h3+=ua$3u|=LhgRj;#LZ$Ux7?bh9xw%y}_J|gU!L1-FmM!XxJc~$}lh;)wwG+MFSPxE)3BeRV@Xp$7T6Ii%yZ#JnZXUk2NKbo21AkZ!tl{REyg7stl`c2HWD8lcy-fW}f3(CI!GEroSu<p>WtaxN6Sx$E_#J1OkcX+*<el8E$;v?3JDIo~0c<|008m27$3itJe%)G%#tQ&*^rrOQx?)-Q^jSSB|4a%~ur|~2X>6$+@w;fL&E808QtBjV^|h;>53dCQvwv}h2nuv#6IO+J=Tg`<PYcP|JuTU81hpehPBA@`u{0q$Wp8$PSj4HV$d~KNWa*sHB@TUbl}IRhGM?b!@dVs5Mj)9?H7e@5l}aTc+;^B!eq<riIw}QiyOW<yV~K@fQD92IE@=1b&)Z;?+To=pf%X)Y8en})u+FUrq3rh5KN4izydJ{p{e{48@(#DPxjm=v3)ADSL|I&|J>~O$EEY8aAK@d0?%dASc%ZZO?+#;tbyG-0cF8k@gCqXMX8nRA9j#WNm=<Gwqo~wptv>Za#be0{Nb^!iNP8n#X|S#OOi<%h%XXv6hR~L3omzy`p^wfRrH=fZ)(>d6)_%!flYFDMkW@EJnN1G(uXRLE>#~1K??3Oh%fHIITZg924yb7Zk8wvnt3I5aGJQH1EcT}Ztp0DV20%RP+y$$R_@G6h^!{NG#|EYn5*)e}p~!pmbfkO_uu#^$P8c!9^Ej0SlubDFLe=QHBz2383}Z$_AfJ>ks0aV9lc<y}FE<{>=Xd+31L3n$IN872U4wk%Vz0bgabViwhkus&#`9*bH&Xg_wQ=rR?Wwh|uec&Z;a`(?D)Lnapw`?9-?vm4Cs<#OYC71eumk+Da;~_Jp{<JCeNsmY<mmWd$Vw+A`7oh;<~F)(k95pZ?i8W=wd}&IySXNIQ`pbH%F&r6=d+6vkj(a>YnWVfh*P9%(YJ*S$<B4XEAYu`SO1yjVriGR4l|UQEapr3FW2I<8SWAKDgad@N`~lal?p|D@&yZm_A;S3XdzL1UE^K5>f1B2f%jT`U&w5q7{KDN?Q)KQ1s>;GYZ1M+>+UJs;(!eGHrXDecN4i15GqI-*Mi;arG=XWw443(j2ZI-QIp5!?f*deAy5SkP63KiTf2vMN$9g+brz~@v#tKXPM-CKseA$w>_q%!=WbN3sF=8XgwoH+$w8}aJi3H6sO7s|j$Qx5jyx`L;4OAEk6KO?<M#ZPMLpbA$TFJ53VFy(hlSXEy+RgF=PZTahyUX)R*vO<=r2@oFpj5c?~lIb10M=qBMA5!EQ*e2N?x0%LhP#MqJcwExwKB8L%z0lbgPqg2%&2)hoOn1EB&U^;{f<J7<RtxP|3h8JnGrtYaUV9dVzR)I_Wj5K`L*T))A2XbW)ijz%X}ZSmkC#EuXjIQ$|gI&0Q)LqofCmcXDmjXF5$-qdMKObE(WT#YxSozWb5bWT$?iY@k%%L|&JYG}am5YdsbQRoSVw2YHlQL^WJ%|3b4er8?Ct1jl>x5Dpr8Eyf}YjKq|FUx0t~icE{qZ<N7568+k`x9nnEo73*>D^es%))L5pfQ_6KjO!jr3wjqN;OZjZaLAxv@+Lo8YvmcDp}r}e&#DFq<uNReeT?W@U1y+flY|f8UK2Cc0IsbkyXjqW%P#^EjVEhzyr`i2Y!7UpB=DcS2Z1y3;Vf9S$R-%WQbjzdX}JbBguKZ}8`#8CMQ*x@rxWcn^vj{7uikKnoXDN@{yHaggSbRWO}(2ywnpbn8bYr99=C=c5lpJv8K3eZFKTGkG6A4tv2_k^v2Hji&9Q(WKtxOK81-d>YCSMW$Q<0JgGzi5EJ&DMzpw%1M3c2?6W_-sh5PAzm`p)VLj67oGSRQ)rJqD0gbW@}XIY{sayT|+-Xs%EU;aSC|7EO6Yz#TKN3alx<R~gbwfbD8<&|i=k&`xwQZAmjQML%k30BqKScyF5IP@m^-f}KwD>p!VcVMC^V6<%tLs|$Q!kf(fL!`~p3sbKM5$>PIAE|BxoQ#<Ax{gUms_Lft^)X5jhR)Sr`yag|{po#|&Ji7%@ZoGVB)Y^SVV;YkX6>}{F1x+Yxlq4jcM{Yc!bT`th}Vptls0*#K;ZxjG=_~`om>gW-CoAc;|B7xI9dqgbUBQj;vSIVGJJL@cyP4^1I|Ll=_C_IIQm}S$W!E5AK#}U2eJ%m?O9~M#=YWbdRAQPr1|2c%}dlcz@^AvGLnX}%ozB?*>cIJ(*n1Dvw1sKf$>Ua16eKeIu*&PWLr>tn@1RdH#4ThF5w`zi|zjIpy$mw;{NToHIV)*NL-2tMyO3TEF{3e@vu;UEhuRx=>YR9^N8Bf4d5czh#?^qMHA6g*hn+HkDeO@1BJ#GRyB9vJ#Fq9oyh<ojGd4Hgf|$Hi;qTtp`m6vKWq~REGKW$z|`KS3l4>u-aZ_S8u5O_O2tqM^bA~Ybtos@CHBQFnq=xV51`(Z&mazP@CIbhVO^OY_vy1<>t}U5YfYbcc+STFidS~nO9g>Cv)xFANB1~aWsst<o1P80=@+ZKTkP7Omw9XpB=OibH5lE7?Y0@a2WOTt+-6_f{$U<0j7pUO+~(G4*J$}p1SD_I)si$DMsnbrFJ3e61|c>4aHAIB`*ItlcAKTEx#c(E@VL^CwZ7ZKU&-6)xWgJ<CmF}^iF#JNNK%sOBd0~UXuZO~fZWIGy>PlpiOO}kMS^#y@c)(Ud`!X*hxy~cj@I^ieEv!I$t@$QqAi{MJsKs)>$f~w2;G2%6#$>UVh2r;{TA`|twU$j+6Xz}Ghsu7G)a+EM^NI==|&DfnUb)_<C&1_Gb00!Dog#aEJ_#<?4R4I<@bf$2RF%qL`&x3xAoR(06s9(gi-j^O$HCdI~1d$W*5WWckntB)GHH6KmIq)a+=oinU!M>PI`4tn~}HXDN*oC(LobdadRWPUhg=yY-{xYropt1w9@?h!Fyl=tTC^#hg;Bo^I4rh-X$oxs$e#wfI^<oXew;$R|#e{_J%w4=I*<7*X5vg^vjq=U7YK?R|@nS0-q202yzlMRO`MVGUV7@aVPm2t1mpoT=fR<O~?;xK^Mi0htf2rRFT0hL|9c860}O;PJz3?Adt=1vQO`rbg`c)92N3o2_v3m2m^j*CT2uLSp!zFe$IEEV+-PMen4oadIEYf1pp;tyzZCC%GI64h5q{fraLsLn=y^Lo}@1*Juk_JyLc1tWaUIIJ+a58R@gYv4j9@ya4pQ$z1M0BLbLR`bZ|z#zQ~aR4#O)1RSh`zHmC4i?;)x}$o<Q19ha_Tb1Lx(4Q)&caE_#Q?I=~CcW+sZmAUvSIQ)_g@Yb;@=;r~6Q9L0HHB5w0Sk<^#q(N;!c#)sY5DaR@10}Q|d4Ksc<>ku1l~mq_iImD|c^{@pxL@t*SIQdAt-BQfJhdKrv7E4c>NR=0xypb9VJ~%P-g#&}7zK?!a>T+)<(z1!b-@C%aH!na$eP+Od%TA@<f0>oX8=HSa=4Y*9Z_qL$}$*^2yzVu0`DM9LR{yh9>x+YHP`>U+ysnNMoNK|P>~nfS`g1$+nh~$j>+JZpbl&N>JCcaH%k9C{%lt*P!48Ba5|WpV&iMC8t3UlPOsL;{O=DOCQfNnJm*iED)JvqY(pZ}c1dy!loL-i?;Y?OP-~FZu>tg;t={xmVb<Z*y#p9oyS22ff0-^$*WjSRma$f0LHcR2^&hDgJ1El;0`#mOQ-+fB%cBQ3o1(2zQ7glt35M0)?3Tq?(hGs>*S9=bss^4>#VUa0BY+X20D>SG@_O@`6}64%N=?39Q-hw?4!sM0y%M6x*c6L`rL;d`;ExuA?i-0wJ8-Ay)ogWKB5!8(eTD~=GB%>8a01&#5aYv;tK_>011pA`X13%^HnephgSKF);8-C&LJc@_ydLS8a*@_-Ic9M`XxOl!o~o<FT3goQ5&cZ=)@vwzxPOaRcStWboq4z12LX_#p#gAqFzh8e#*OI5t~VoPV51J+sY6%xtM{(%H1KwHEwXTr8UxGoA~zRQ$q99s`Gp=uV&ThoYj?_SlR?0XkALG`24lpYYj|+Wr$|L_kr|kC{!^z72v@vP08-5?CU98?e2ZKg=d4GwAubPvq|sP`r=5+vsy$3@nUYL0#bax<`VS#oD+1U9kvH&{`{bAOUC#KhH-(<9SL5aV=vXuNGKPteQeovQK5lLfy6!@*d;WQVCtIOLC5oLn9w-0Tg$ze3%hutP?3T`Sb^VSd7z>FuS5_N+&L%XY!{-dv7v0WcRN0F-faIvLv1Cq11>I4zNdkfP5Cwwb@-F`7=0uz4Q~6@I23fH94Gyz|=coc#PGdq41PBPkz)+aRaiAq4bq_*_Tp+19qsd$_B9o*bNu6a37({vsSDfesWGWNFz6`S%oGlHI+Y2g{yUWFdd;zoZbNvJ`N)7=&R&w8qPYm(%gdAY*!V>Dl??>6@#bL}|1quxo!iHfh0!eEH%+1>{tgZR`F(C}aXX6x9o8{W9E_#$HEl<jV`t!A*_NJZgg58?5R(uZMmvA=fM7<k~$^B52p1aVn2C=z^hlZdwH3y9~CcBbT7Gxicn<<OTdmtFAjOhR(p@keuXLy(4uNmAReG<${&_fA)pNG@Lh^p>CeRw4*H~Of(Xw+;c4A4`K`H`ksR+>t*?0Y4dcn=BSaHpn9337edd~9F`fGg#7MGj4ABBF~9xAqRe!jyFpyBRAt8XYr0lPI?6NjuNhv_<DKI<}8!31c(wMvWIKgtV<uw(07G)qWja+FpTCdRO9)A`~;`F>xj_T!$VyFkQD+#pwdscyoV|aVleEX!`NMFodTosKIJ%8V#X3hfbaiS}hbXxn(bST~feu6g@esFLKSG{k#bQmk_i81b^hJx|^J;w>V^1V%s%jpc{}6!b`(F{U8Vr3<TV4(1G??_LB~t1sy(8^YOsJ{e{&<HgiI%3F<bo!;ZS;XeGg~4n#dQf2!h0+0gu$L06_BQ9ZU)B(VHf>gjn<ojFA?68uMksHp1blZciK`GpeWgVdsdsuL->gXH7pCIEmaK2dfru3zV8U7OV_mhu8(3O~Z&9Cm?AVf%Kp9sPU)fn>J1&suyplVA+MUe1^f1(LP)jDQDW7~$)$LILck@JRywsNv8FE!eP&5AWG%qPGj!P0B$Xu}6{Kb$}VqQs^nt)Wfs$8tf;jfpps-Ov`o3eG5yT`Cl)Z;Q9`XQRAq`m*SH{CV%yi53O97)|tegxW|wTCCL&J9Shp1wYgi9h~i~^36n|c1w7;nC7E*mz=0Ds?+b@WPEv=iIj!lU&{pC9fpa=vU_xUQ2C$BMypy;>$jDD(d$9c8JxjgVyZ$ICOfiiiMT>BLkoC`aL|sGf;DVUuWAKXz8m#gzQQaC*RZM=NPBphmG-IwLpTRxHM>7TpHFPPKwn{sOOMj|PSye)zSOH}q^MZPkY)3z>|GzTDA}kVJiW0F4^#HRbOiBE3sWa4GZfNOYk~X4`89B!e>d8>~OMU>QeX4y1-6y%t3eJV=L+JKQn12z-df&r1L9o~8Gb!OIs|cK#f&rn$)xwfNCF_#iAb7~8oyCCPj#uCg>+BseP8Q<t({keck8$dK@o6}K&Er)}TzO6O2voi>W?mOa3xBQ^8H?qzr}&kKj;>M#+ep>Dh<Ks&$pC@X$3LY^GyGpiB20<vOprAp@#;46WD)iBVU|>}sLFBFaaoxFyzLVL7fWOcovquvgi&9v<NyMwpsE%D0Mj0ga3HJBpfCv$wDs)L%0o*n0@XZa;4*`F!WSXZ43w6*RTlKx8H;Z*RK0^cZ(Hs{f>;5}5x*R|a4(pyfL*rCs!ymd6sDNM1gQcZIqvVB8IWQPM)~$Mdie}7wDT{R%-gBLQb7clfAejj!aT8)nqRiOQ?(bD`&@3i5T_Snz6qX|Z&j&Zz%}J=KG&&;pV!0GpoyL8c1(3<v=3l6jF=uaLl+TE#X`3Kv}I{`xpdWj1e2u4jqt&xx|K}y#mi#HuT~U#WdeaS_;rIA{dPj~_@}0qNB{cC#*81&9cP;><n4z7D7A|CA8>>CxMcxy1eRH1PL6yM&5K$A#9w-|jx+M;5lVd6<MdO3oU%t=F_9YCJc<#BV$JTAePanIjJ!}gr}alQ#wp*nT|}{w&#eZ!ybIjkXs6TgaQ2T`XV?C7VQs>xd?hwx7C1Z6Z?kfghb%y7OI#Tf5coxtF&Hulx|ajAMkkjCfy%~ANt0xv8j5nyxf>e86cQf{aWpcex$nN8U>*w{fWFU0j?===q&N0?<Lp45Iqa5NA&K{l6UQD2LuN4$2yZq;`al(mx*tdq8-%kKjMR=7vnHXG{|KapNZ>YfAxZ7MOyaG>Wm5n>)ySjjyh}p>VG;#RtVmr|STqhc!;F3jSh!%K%y;Gzn`<{*C23258!${T8wCjy*$2a=xo!hEP2j4U>`;AhW*b~>h`?!~$j35U__lteN&Q2(2$RmjrBP6e09fs3wM1xZ-j#Xh&sE|h$~QUi@goZRy7<7#ie%Xt+ja6mN*&v0L~b}0ryXTk!J;}K&!MJo&s6Thgz+@}Tm~6g!@kqmf|j0%;nJ;J-pyVH>S~X+<)EGirMjC2*eGz)Z$SdV`E5X@I`ZxPS5(g%qKIT~Yr?#BoCIgaTgGa7t_j+4MMisAP+@1C1VsXliSfs|9(mlRLgO2yR9JQHm&pbBTTHMGYI);sS(PNL{(#n*E#G3Vaq3bcZl4fgMFu2GAo88?tr~{`CJTOt(7a+BcKP!cL<|6`X(SIXQ;oW46fq@>!mk*B_KAXhu*v6&T~F*hl-){R{Z7*&sza#5e1ssS5ubsym*K1fBNgdhQd<nnzD9mIF@NJ3kddsBf0Tz_S6`KsY~9I+ND&DR*_B(4uEe+`=Qi=M>(3M)L1uVp>yYP0#5$+4$CrpK3`~iHkA!yGF@%13>gY59=vVg*RA|O{)h0w{o@x;Uah1YRRisRP^R|H{X$Kyakd~61$tlA(#=uyhLS>JF3<g-8p<r|<L=s1)1|IO(i82ERCevMUcd&BuHJKkFopE76<1+zZ0H@%YQVO-kMPfjr64k`A*;0PJmkR^!K*yjhxB@=7#j#QMG_|^aYSwr_R5ng8+{IYi9xkI_o-)du#1yB$*yJlop<#06aLnQntAe{5IaG32h>AY_B}sQ-S+Ia~F#z6%LOfdFFfhCVW_YD5jrVJr=?9_@frWa_@z>1Z8YCiIP9JlfQPmaq^+lp^PwbkU>V~rDIGHsggv{Mo_XF{(pe@>02|q5X=}rzoy`>G6aJ!%qwZ&#9y=(>IUraf-M)(7eGDWX><TlS@mfqFWM1U{V!SLPmGW*P5;J^#?c!BbRW~P%5I>t29Dw82cE<zbkJHi$&j>sAUp&L4q4agrlszU#ftlsDtw2M5k_1g_W3tcl>wH=3d|9;H*!9z4~Kr^+IW3%?X?A9l}bqlW_eRmb275h_mJ{dC5ktqfc;KOn4$vNf9a1G4!11~BOB*+6A%ETl_@N(N6%)m47+}zZK-_z@==>Dx!b-l*4$XIjG;^OyXXQ-(CR{Q;`r>esJHi}ezRmd%HR&FViOqoq6NyltZ4Lk!slhaTFDFPq@oeF!@fnI~WrfDA26ml(dI4YvLCL$;Fx!EVA8=;cx@w1Q?ZH^qbAqveoX)+p&=tn%3YPm7sXGqM<TRu-X7VwBpteqwpsvbx!qct^CGoxsA;5Zl@5d@UEp^QdjHEm9FLb^~lJs#b5#BvqXF?V-MWFO8tEW4@%A!oC}sAst-m-p1|HWwly(snMpy4)2rPcvjQDUpoG`&nsE%d~NXDw%0*ymf^$QQjw{*=cgRH=9!@_`4cKHL266!%l5l)wj^vP$6B@vJu7coZ{$CH7iNm(=tyesEaU=TG*ml+-GKV6eH7_CYl(QkKO1~=ZV#kai2IWsYAMKv~3<$&xtm*nd{lCG$~FkOB1rq&2mvRcVcjGs%e=;VMW_am}#qRk9agH8}W>IbN~{mr^JE_iKG<~5%I7#O9X318%>KjEt;u1O`HwcIa`oG?(=*_n{*^2{L33@TdP_YBGSRlzPPCz$6dJSBhqmm8SI(U<H>kNI-a?GF7yo*%rBvIXNJq)9HFb|Sw&Mvwksh{z=A$?Gr~Hi$eg<)(-|Y0Cm3WjIuf1G0tXQZ5~Q9ru`n2IF{=<p#|mm*MjpP&(jC}}Dk|w(WJu<ThSNx_$c%u<IH1G>XG=VHm-$|t9p6!*T;@dpm(0YOTuMA}!++d<BJUBPloM<K`(0Ngc{?D2cgRLWijWQVT}5|)%jKt6K7Zcr!g1SWA+Y3XEaEt6Wl~{58rXr?!<B#{h7VIB#6Rir@#AP<zM_2oCs^Lzmt@EuaX&H;e*b<xo3z>H(S6&b{;sqNAETg#zx+GI50Yu+|2upgwSVuF{N<eDI`OKY*?IKf+6yG+hq6<s0A|TAB~*fAt5NC+3rVF(J$lwXxs3c*{0k4H_g?sytL*3-Twl(gpW9`Yrs`B#BlIaKL<bOGMdda%Kx9qp6~FjAfNE0R>y?GFJAS>Ay<>Un>Z}){F^9deDk*7wht{KXB15lN_51dV1bY3UvSdAg&kRe60R_pTNU$Z5MC0Vdf7gOvQtW=*f9Wz7e`Rl2ELWtF7A2-f*JfCe8|9N!Qk@PZNy}aPQ8qD{<>yo7md?9|VKAe5NR?2qHQ<1QWy1iIYf7ptyHie~O4e1fGLYALV-LP4y~6fCkVuT?WpwFZdj}k+qfs4=Q&CxAxcB(1n9igbA%OtVWSOaDCnRZVQg9)WPTX8cnkK8Y*acw%My|_rM2d}~2d1eCMVp;=qps_^u7f`NdEI)q-A&Kyl^x%E?<NMv0-eL}<0`jbEM)@`TYYchD11Htif##u5q+_IelaTUQyy0(R&`KN;uXE~bdjsK^r$4|AJoQX?KsAjeWK)p7KK7N->)4`%6}?}-7;1v8YKp22?`2B5d>c3HL>sQ7mRXyWCes(|GK{PUbu}S!vFos`@!`tiXkmDkZiB+U9#rcqf4pYn<csAI~18V*wCckg9`a|=e6DHToYyb=y+t?!7$FcXlIp#>)K~R5fo{WwcSeH>y;!ZlKASl5o!0a+BHh+dLrKY9OCLAUw&xM@Sq?XcaDp`Wp0YDQ;@>3bn@jBMh4={bBxyY90~zIn(QGVAt3NO8%H2!JqbrfERMJP=`yQQb(|Iq{t3ore#%M{geXYRjJgr1r`r`uq#mfnLv!&#EyVmhaRBDi6VlHImZ}}i65zP7GgOJKVko{J-2Nlv-h5LS<6H5X+old(|4HYUuYVo-a;wX!^3|d?of5H;V#6OMV&doD*c2O*3BTCw%`r;tHP+XL<7<5Pr(t}i1$%!k<@>CJ;Y=`6{GaplQLji?uD*9AP5dA`V^gJ*#yjNuFgL2E(zuu!9w{0Z-5Oc!l^9>OnwEDBNL@5ol&~^;xwM#Ey<D+gj#a#>?ebP``;enar2JD!T1lHMb3>XDyULdCPh$B6O;EuL{_#1hurx%tabd6IzTcIsR74-&i)3?*{%z9T9ZJYiLW=bFk<>7vZQB<w2%r!QkoKeG6>Hf$Ad&RP{tE*4^KZyG#we}BxH3jc^lf*yNR*%YufbO?m!axUJ)~SLNB#&UKd0CigX<8;Yr9c+&!cfi@4em);xp&mU6WaT!1(#ZXV@>_zsB<)U9u{e`4@E%K@R@(z4Hwea76f#f$Zw>pQS^S+pD2Fzx9W$@z8Q+IQ5SV#j26}b;hcU5Lr-G^4f<}k|^45-Cu}|1}hjiVM2q1hz%5&1U__VP0KERnSJ)nnZHa&M#D6I9iF|6FZcWVF?8q|*Zz7aJzgeezB3ujG%RMK6s-W!(3qG^1TqIeYVB@jO=KLfCQfXScoD(};X;2VpAUSP5-Lpm@0-uveY@L(Eelk$?P><<V<I2ym+25)K|Gi4ve6tYE*l$#f&O*fP&PuiPV=zXUeC@A_}ngeF&2M$|MmRww#nT1ycGdMj2?_2Ic^|L0N*>fU`OPH2Q_FJKJW|jnvensFhY58gm5PifrO6H@`fN<3?d8c9W{{eKadrK5MGwA1|hs(R-=%CKg$<=C1;i$y;ZFseZ*vxv9U{Hm&f;B!pD-MOmRZu*BIo;my}lq2m?xx2=Q49bjrgbeF(t*vm?MJK*zQ4&}l%G)zR*P+WCRkgYk7YGiS@UZS&u@ZF?yjIyc6$a5x-`HaR;rB9o+KM4TNBhwy#HcYOW$t=E+@oFZ5D>4OB~f%5UzCbXz3Myso-!f~C|N!A=`VObg)jVS7X7Hec3{P!e`%a=7VJE3@WZ{%LZQC!BYT79Zy-$v1ky0(q7&8@PDSTt3t8^X_<ip#1T<sao=MGBLgNA#(t$)z>gh{^5la+85MF*;(x$`nBmbPBc2UP`vc?Y^pI)dXQsPEj7}DWIEbvdj%fY(hF|Fhpb-d!<qzC80vE<ki)Ps+UBn(-Zc~6eyrQnX?6mCb^JJS;T<_FHpvjeKJ}$FD}Zv4^mB=(KO=WTwFNOiA6xfCmfm<s$HnmnU~=N5D);9FaQ)7kw?Vwa5xwZXIT)4{S<+Qk(L~YmqiZZu^}SEcnD)GPzC`5Krk>EXaE2}r?^1rnX3r%8$45S^YX&8kLb_XOt50289<s7!=FrJVd5m8!u7pv)A%>hOjy4iwhrQ~9g7?jkDiTkdg`prtq81W>PDxWs6$HFwG&Ky2RLj4oO_gKS@+dQS>iBX%{$`nI_+Kdvg}wXXnw6F1%-jI<rI3UT5DLb+BSLA02L|pWf<q!gZ=1K{da_9S$oeQsGjf_sjOjsO5+^6aKxkT1KeMb>{>N_qK76nN|<pb<Y!9#p%~voG-RQNwgE2eaCnZ{r&Dbk@h^=@rS)ptosr@<JxbRW3qNDAg3tdHwmopdF@!%8HbF7iUxfQ23PY%Cn@br3JMnjam%$jJ^*jpL8rsbwms^!KYj4Sn%4^%_#i{K<A~e9kLXB^<@76Mg&hgVoAjOvZUAczczSf-Oq~eQsM%^BXOOtC0Vq0vr>S-_HdLemT1`yci@N(V05WVp=<=s``YlRz`Tl;eUb}uz-TC8b|Fm|(RCg8yy+SoM=usg%A)y1qA;at<*`(tF=*``w!+0ft08S-dU6if8qvTH3OaPYwk5y~1KsKbh6h_e&w;)o!015;mpt&fwC7C_X4$YX4wRCcmS^EI1$8xxF~A+5*5J?I2rUx9`rRm=4_02k`3>z`0u!Nu6~YXL+RT~9gWnDx}c!1!R8-d-PL{70!QoH+Gj3-MpcQGiw4r@!X6T7F3mq14MhL3b*gK^T9I(}Z_7b!sE7Cv!Dqt7xowm$gO4UIvb~nEk963#2NwgSDfMuC!lL&|Dyw&yx+PgC%#RUuV(c*WXz0=qNh<!(aO_Z_kqhI-;z)J*%V@oG&g|uN;2&CbURngFo@raQesFVfJjbyn3M2umPLGM=$TS*3PsqOkN#EV03GVeA2nVfF#e8ci3U;Ix~KS+>b$Oc>@hWSu_=~`;aXS1#-?(=IQM;SX5&u$3hZ24`4_J@17k-D|w)6`6oLSL2@JVWC24^oGO(BcpxOz@%7C259~e*-C8snj+YoNgLcE9m#l&W+L@v6)dGF>$>J!ir)NDJu93e<BzbDiX$5F6Lz}LW7Zce**UP<|1a%doA|kvEsXqp+uA4*ziFq`%b=%T7I+r3DBbq&)wpmZR*4XFxhOKSn-}2RAD@r_U#nV@a{IFOp9VOumbNe-&Q5KB_#*C+dA%+MMoMb`_5J$y=pyq9~y+nZd_vL{7SO^GIssXb-KfjRVf{W_`#py6=R`8Lg5t>?gdJd*+*Qas&2Z02ZM8sOycRW-(Rj4wNP3TimR%#W%n>s*LoJt%qX2L85m$u0~v|f=07AvzR*0|>}*7%q%re4wtU10<}($fG}M>mJ?RknMa406PCq7tT^J~Og=@E3}FS-dGgSo0c@2Qhz6S!s+2O@^Yj0{S~xh|h|4pGu3~yy(&(1$}6!>WNn?(&MH6x;k#oLBP1U1PJQ)lw}WCp*12IfJ`zJ@^W;@e6`>oXXg38U}OOJaOPN8w&G-IIgL9`UAZ;;@m8Ur6zi!-%Byne=!C>aqGPLMq)wRN{dsK<PQ7Vq7ogL&AsBW%MH~t61-F#FK&6<~3f4S)JfPF}ISAjH2sFw+7%MY#%Mek(Gh5#S&EOlj#<0}`_EAL9m^1(-wfNEL0(8?B@e98!@#~z;5VCAQt{M;~ZMxxFA`N5;kB-NRRZ|9G40t7+kNY@G$&XXe3G;pnNst9qUXWW>fQ<<z1`63L!5E{RG2<|QDGhkrNU3R*?A)(IaBvu%X`2V|5ZE7Rp&~qYMIKVpcL2guy0_(Fq}nVsC3*Q~0>vbsPB@H{e1T@)25Rza@rc0M%S6`=Pf{$!vH*1nAvF>YrrQU1cBrfxp_+bpp}B%nnK`{e*q&VG$->doN)eTU8%rF*?KD7{V_oj71hHQ@_(G$RH}M26E&TuxX8bm-+DMA`;tZh8^W#;xCy%Qveb&xYH2#b|=D`Pu^EMl_(|Cu<xej-?@TS_qtk!i-jTCI8u5Ni!ts{*#d92k3<WQCGjg7`yhxOf(QAQ$p>ZSnb#+FPTTh0=Ff@yDo`&u>~lKvboYm17b#WeWc`%gD}xsK+>k^NV=U1OMKhcD8L2cK;liGIdv@pS6pl7s>#lqRaTHW2xZJ4uBH8aAM=P?&<dYFo0iKJ6UOg_9=LX%uJr2?d;~+0B7+^y!MY88zpkR~GL8kR2G?u!z-;cj?p5jzJE4mz%PJrbF)`4rSL<S`WB0;<sMY5%(pcfL@Bt|J0cV^OzZr{>~%F3^n-QOAkF-Goz0m0{O?Hd_Z!@w#f$1)Vlj>z!*&0LuqtFeXpEy6LFtlHyqUNZ|Il7pqT}tkV!)WCrhFb<)bJ_2lKg8B&;n{6Q@Q3mG`tlA3Yu*@TdGhY@LqiF7d1{OwhwuMjP!T9lUE`nuxqNyw$*~$Y7(CvmXN!pqmi6h=`&tMneZbDKIgXGO--2H?~m#V1WTHgA3!ih1Zau{*#gkaH@s8J}+cuxX+iEmt^S-l9aF3I{2lfT@m3pwieLg=19T+Tb`T#CQ5Vq16T==ua0=kJWt*j@W@XwwQt!f;78GO4do1CA4kX`aQb6QyLU>MY=1k_);FP0yQwli!tI#>u$8c~`Nvn@uy8(fnZPs$^2PwC>H*bvVBEQlL06hv)97))vCw477EqPoDX9=ewz|O7Twl6608qqfse#@aiaLpf&%o{<Ddm$-N$Blm&M31-%BmN>KHG$9C@4O5nZtM(YplJcY8b1JO|~cowGU@wFXUEi>#1%Qn*eNG>ITEZVuJ98B$fW{ebZuZ0Hr%CD?86DFhF=9u(2Eyzm5!r>*C<ZzZ6{N`_38OwA9cSZ#OK!_oqXn!qQlvt;lp1E{oV=Ic^j}WNrwRJK>@@8g2MteP{Kif~POFoO+n);wIZ7Rq>vT>oh_hzWQV;#UsHFuiMOG+oAB$=deiLQCfgmRVNw1&@OD{5BwHA+2ueVFcq(j#<4UkGQ8l*LzON&4eI2W<R*t(Khip*E+wb$!;VQZLD_?Juf_wOBCY8B($|$nriSmNG19^4(oZ)e8)UMFyCw!dDT)Q3?&E(b+Em7o2-SF}GC&L3Js05!l2)H`!;H|(ExCRq`e@3RhXhTIUu-ZI6dliuUEGP8uoNNg0&EEgvtdIsD9A6{1&Zd<3tM&dY8{I5A72m3C0}j0b+IEr>L2=9Ky9y6Ae6rZT_y;h-<E)2@YPrVI%j!~FH_oQW|;`QQ7KgwtB)?X{J=oJkmX`Ij2r8Y(5XFgSn^np6&SzNg5Gm@vCB->FhUBi2R;mebK*w2UIha%{J*<Q7vVwg>N1P_)kK||oqsHKqYNd2jf7!BwqP1L$H;6d=udExh^2BOP!0`MW)SiLykqN-W7B>}<oot|ff!+veWxK9;{$YKIw>E@&w8N6<6Cd^#q%Y0eNbm#A~(FfOhW!K6-;u0#DS+`e$9=12*6)!bdb)V`b`;3fprodh2T4Bwkdn&Pf>@`$ddOh{%<s1j0PBr8f2<)>*xf+9PbKjWr)()w_*<-{#F#QCPHdlWXO+XN{Vj4u}wcJr|+`ait^?`W^#zvuS=L-Myf^|?FeY!__vR{Ip#GlW3%(=dC#?>S0V$-Uw+V$E!aS@k|ZX@jjH_v^HzZ2=`G<8LDgz}oCmMvIaQJeHbuVlqbJ`mmQWo4*={)&CEy^+xlVw8PfsVPVxkePiY6eCF!ga#`o3OhGnj}D<{SkOTb0~_n_}4RU8x(f@+37LppUM>j<Ye$zfqG19F%|Mm#6rg$_R~$f@btL=3$~BD$zK^hcd>)ojw@-EM-Ye8dQqp_AJr@_$lZ}z4`CYDx7n5^ynJEgYuk%Cn}yNG8SfWEJ@1~q<Xx|YBm*H2Akn}5G-j#fA}u4k^aoKK6rpnm;}I=I7Z-%<>@GxR~D(pkxr4};nZ&fTRrHC4u{hdzB>#x|16KyJ2-CdB4F%dJtwfyq>rSZLjlRP&W4G1DrH)8QFlI+usLPbwaOwf5+c3eSXC%WnK<FoHdgXP1@Wnex*+Xz(kOF|d~~18=zkP+P>z^`@Gqu)ED?@PboZ+>rp*`^(qa{!epI=xNeGC#<|`BY_+}XgR`Qo~4aoPied4PzgneRrH6vbI9Zei7Wq_cfS*kkunWDLNvCday3@NAp&RD_cwZfe2Yxu8GlDgGsAY{=_{&N;Wnfys<bACjD!+%|lap)kgCv5X(i-w=gYT;dO_pO3)H)-lqy@cGG7V7u_V53lXG0UPiG}&-|Ht#zM>uYOHLQC9dl||dy0||s-fLfSGN$WK-5smOH4&6NvMPV_|&*2L^_2lGKdIs}a6WLj8BEn;))Y2b?h)q<?!ltMZ2J6me@6Q*n@?6Q4_CKk%w!ifj)jcA!IQ5hN*Eh>`Q@QAeKv5YVLGKYnDEM?k!87UeNEO1z_Aj*R%CaUqJ2pSh?fw|$<2a5acI2r<Za4K{W-V2acJ>($>*W_@W;VjPcqxuMtdYUCXG(}0xLfz4SS4JYv{c_62qvSC2O+72GVL%uC7+Y25-BVSgQ#U{?3~(ByxdIi`_n9Cy{+D``vS;6Y08qGgI8W35kDTDd@xPy{BcWtxlv@jAtVm~yCdD@cd&nQNEfNouLx?-d{o`abvS=*5)K`6ZHE?c^EcTL8=f`c){rPv+vyU@oThw-MRAIqPdFihM!+YwKYyQpbKzTk{@zSr1*Gogrw37S_5gJFEfS4^RpwB|bPh5Hy$w803izAM2Rs|AGc`^-BRMs$uT3WW$igy%N@YPuTUZcjmEdt=9rA_zjJfFq_$LQkjib*OP?y0~ynQ9iArr&9MAJC!<`VkQNUk@0C)&wS0Z>W3z#!SMk1HK<iD%vV_($PE{rO?Pbo0v<7Ai2JJhCY78XN&s^QAVSgHQz-pjCGn|AuW-lL>(r%xgAY!#gT2aH}C|w&yHJrEnVku@H4b)WeG{%V5=s5?~Uf@C;f>>K#ESL}r76c6%(weWb41w)ypD_@-N9*|+v@15jB>JqFQ_V5*LLrS!HBU9>@u<R;cA1F)P^XC<Nd-_)|ED;J4?x=p!wHR8`6%O&@;oFN4ZpvlJ&07;lohJ%O)x*qJ*dmTsXQE3oO)&TZ<h(3QUR1~D950T3IP+Elne>Bj}t|>k*#M=DNg9a}~?7gsFWgkKKE_ypg?8gl<B8Y<r?`YZH_ZabrrC&zeUJf)P7JXG5@vmIu^o!o^d@TAv<FyaIfU+kCzlvbs9oX_RhJRE8+mhjf1g?e(VR894|Aw$wF~D5s87z`jr{`j@$i2|PV$-n)5jtsWQ3#<x)dt)E2Egp}0Sb%pk^dc(qbva^=r;>|NGHFi;<Cs?;j-8)90HR65eP*&H8HnvS<K82`E!_C7S-OC#nC|cE7Ac(|B7ek4*^2vZd^}#8eU?w6{;&{qtN-uz`!EBIz@w=4@M*OEpuPy>zRtU@RYLu_l+_mDx^U&VUh5~VDW-2Lij|@&^ywa>$h0E7cMV7ZCO!y3lL5N-Qn0rELL8yEol;qiUt=g5ajQ!v&9P?fxiBQIb=rZx+g(7^Iz%V%{#_b$)VMG4z~zI2xS4QG&4)f7A%G4(Tk3mM=Rz*8$Rh3)HDTnXj^@+A$w`}cyv4Z-vljdoGcTjEglXn%aBezhokySlwsQ_Q7U@dnm<?3wu+$PNK2kVr?Q%aUP?ibeZ!>if))&%j3uX0#c6(qOYam8S@bwLLT60k%?lK-2&HXI_qX_7aU`<)kQ525OT9{r^J;^*okC$UvQaTv?2cVPRgzV@xU#3PoMlkQxB3-R^5QQ%Ampv@3=|2m(yPIX`CGD$K8GXB7lOWCCk|JPQNJmFT)snxw;nPCu`-?iS;xb<oSqz!q?8(Q^5S&c9}pNBI6e*grRszy{`OCXWa*<$<dZFyQNd+rChEBP&6UZiKa<C(o|%$<7YfFLV-_XdMlAy3j0VIPo5r!t>I6~!uew?GCNnnFpy;5RKvZO9SeMB+fDBU<qYo^csBIK1VyOj2|C|cDoU5wI-edF<`aUrA1t8Ca0bbmdxWJ2LSzZ3T8GXv)FkGqE7GoJ2kRaYSm)tKdaTkPYZ$n&IO6Rk|E#iseAt-i+P|ST|#wp0w&4W&mCO8bJ3eLfO?4(Z<(K{&7ne{Yj*U=90O`#?Ei7q+Aky9#v4XP>9kdc~Xpgo{i0ws~CynkHOEysw>&049wvn`W&w;c>+Z^$MMnH4+!+*mfUTDU5>2E@1nWJ-j4ByW9h&ePCL>I3s3B?f}2N72$na@MrtWK~t5Ox(C4!G4mD`vM#H;n~=Zp#urDiTd+9XS-MP2~MsM9R)Vhu1IzBFnOg>TU+rc|4ppR6utafA-${x9wE8Ov$Z3}$OOc0(|rw@7x3c=z_*j~Mbbopo^fU2h#z}kYAuw{0*2qOqseWVRat<w;;NzAS!5cLN>m2FO0Uk=SmN+2q8Tjd?(m%+IaV*JntKQsEk+`$vGCadJdsQkSwv^Y?8G<a>V>ku*G4l@raA-%6+0kF$$eu^ru)DmsmLQGv`UmjgV5)x<u^*ebB;LT5g9NNXdcwb;n{%sZ*}Qvc*|bJ8<{U-<0reAB(HRJEBBGnd`|lQgRlx@XpDXgO)N}Wu!u?=mDW*CBmuCD_X$-#`m2}ZbB527%)>7Xi4e{}$W;M_k(mL4^5Fv$ZEaKA=EMV>e8tJ;Ot)vE4y!lG*)JadwW{)L31@TFxHm?zl=EN$mRclYRNsWJwGziX)UkSA%f-Pz{27Ul!}?FYs!gIMxeu-npA^Qt+1ftMRjCNpqC*J`AX%Z<Q~1`0I{xGx*6FY%!@_oS_g}Z3D^mshdzKrc2t6&gP$?KCvvhPCjJtxJ84Qa`#kBB<P;W24Tp`@D*|*B}dOdvU5)s6e#&_mn+ABM0rq%ny8G?6Zkh}0yAlo6pYo;ZlP(VE|ta8a$p4Z6v(gMyKu9su)*?>}HOC}zZqDqVy(B!KIT9Ckxmq-AV2gGYAFtvxVwjKd=(X0-yPy?l0_6JNdw+ZP|HkU<A`>8`sEDGXwHEh&Jot?f-`}7&8w;aKM0o;KLfWuL>ZyE-jIAx>;bj;C6EEIVVB~y%WdK|oa)R=s<z;El=b7!j~6GGXi*HXohM%9ZL;L!nI6I3A9u@vcMUIS#w8amx(YD}W1Ei7A2Ru%&GOBFQQPm45%E5<{xgR6HTQD2V7x-)pYAn1H_B+#pgtLK5dGZx|!ny<#SV^Tz;$zo+<mcWw6jvIQo3Ij@2U!Pu9Fcp%>+zSl;QNOOlxm)47;2P?VOak&qDS=wh31h(y{DLsPtRHHMU<~uP*zMKS+Mbuy;pWo&pdQOHIsL*NR~dTEP_R5L_;4uxL5s*@4xL1$5(kq7Pg3|S+Ph$JbZ~@}{{{g2c)+=V6nv<WU|^nP>WEu`IyA93;B_J|rYLjAQD)A6?e+NZfTl3p^Cl_i7JgSMfpOo(Z%Q$iUtWDzQYcH*H#6l&7KLM6HKs#7YlL1jhmsUVj6~29O3554pv)vGQ@^vpVc>o`kfqhy#7|~eq<(!D^#Mr|P-Bjg{?aNZ4RRl_rc%ku1z-f&ZJ&+HQ+IHML<u_8fgcTJ5M?hZr$<pZ(X(4;G}<Pp?KK|naNFANw?HIABJrYVbTiCsB?Rk>4*AcbaZKcrD|AV)!kvWH3~d>dRyzx(>sk+e+lSVu3;8IiZ_g`@mMxFH2E#gRxE~o$et;Z!xxR}OE_PaCq_ozH3Gpr`g`j8dbY@jrSHSt?&a?VOF;rKLUgM$xTIB64s?BJm)C=R|U$Lw3OkzYZcURn_l^jx=)IhoB){!b@XUTJ=gAj7KdG4_FGLpTD)-ALu%AU{ZVH(%|2bumn`ZVo+7vh$|*^{Oy=zOoBt9T*o$3>0?KuT%hb_S;clUeIdr3iB4k8znOKXmW0n{Y@TD&O)5QtDi=>m-a>`Clbnax@CBj98e1Lt}RuQYBN5ZB)b>fC*1n!#{Rss=TgJ=|N36KrgI=Jo-+H7g7Pz8=3iPR{y}1y_VmnvOtgRK;;=!xsH(rv1qV3QwXd;l%k%}gm&Y9$Mf-lyzVT=#Gx*k#H}+?D9cnZIn}rDfNGSZ!g~fFx;qG&kRCO>a;xbT1^KZ8IK2A(N6LzGR7PK6)7bHa^k^+(hGOFhu#?RvxSLxG@$x?FU}{3i17H($weW{SIemg|)E$w>w=qB#w&HOFU-*+l{T~O$RVpL=IDJ|G7MC)BmyiLASuP1NT#^LQ6Fu#nx2%B6y*@F?Lbxz`dbf{iWYlv4Va1Opxi*<nRy6X9VJN_%pfX6(ijhDoeoi7mgkUdN-<O@>NzYp?(YbvEviyUDa6gIm-lmbra=@k;mr5;&Lz)sRSPKn@^i=DABNFa#Fz@YUKr74Z{9-*DUSn25`kB$O(fVnat2n=-X82g>|A$LCK3N?^mA90NdeXO^WLM9KK(mNNgX)=6;jx!JwlPOK%>B1*Q|NBhp>Sxl%5INsUVa1SMPjcrmT!-%8z_CNebl0^ML3=fPc<=Ro5E`*QK(Y7(7~H=B?7<;#3JM~sV^R?AmC|N_!=;6yWOw>7cbf00(lTgM@IQXHchwJ`(l<x%+-@u=L<c=aDVTbLQ)ti*3}&ylPkHbF7QLHoDFSm*wv9DH~)aA?t;Y?7A%cLlJVu&y|<Yx5`Gkd+_Ibj_eUk=IjT5gx%ZXSL)}$J0;nGO!%dh*FR@DX61dJ7-TX5K47qBiz3z^_=rHJl8zja7w-i=>u~|fnlmQy71tR6(_9TaONBMK%uFAi5248L}I65J8wZ9dl|4hkK4wkNv9X2KfnbIaXQcO;-8;^khQ0)==eri?f+;(BNZvt7xo#E>`ncV;viJQ}$$9!Cq{oasnK}nlEc>lam!Dfz880Z9Y!}o2FCTSR#=)$d=#5n{w`x{D%G>qrKENSe4I?l$69ik;ML9XL**e0Sgv`#~Rc^uFDf>j>JT5qbtA&wR_4ze`m3()}9TOKe9(mWy=%y5#?V9_$Evs+2XCvmX1quIs`Cv`X%;dh@H=VXv!1>#rhO1t<U(v?X~4io}YWk%yXf?{^fzkYrZ28ORD!JV07qtc@yER4wzvfd#1$xeVf#8}#chpZ1&KAsFgA!Q#No5BTH!j1`SJB&=F%{LHcq!$`p*U9X3)KAuhI-@@6`GKIL+u@)aGYFf3?|nJ+Y>H$poj-ndzQ}Rb4HVCEvQt%cG};NZeu1YHj3;RcJ{l)^u|8W@Q1SkatsbJL&=WYUQVIw!!D-P`=-;!t$1FC;OZb6Ngtxc2vV&gAVt7}J8imrxPZ0hpxo(v{C_Cv(^sKkh_kh42PmrfkSt3Hr`~+nN6#&c@N@psrbDP+vR-Ly2b2*=txdEb?3`YE4i2a@}ip^_kVx1G$&PSuEOGV$)$BgZDB3@M7cd#`~1$>;zZtK~1mMGW$KThatPN;_s<5&*sl^Df<rsDs`gw?+xBwdt7l~(UE@G_ySeo}<z%p51_hdx@VVg)@M_BCioER^vSdKe0ma*OrLoS9{Vm<MDV@MaJxIdd!-5BhWE%uJSRs;SW!4x6a~KS`bz42lp5TT|_qGFnlI+D1XFxJJ{x(lAHbhsS5{PyLYK&&*Y0i3XSZ`7er-7nw#p2j!MtKHpOgeB>J=w7$a)S#w@7S!Lk0p@psQ)zXlhHly*?;du8(>ybkA@?OW=ZxBkGG5FH-iMcZfEt3H5lBDi@TJ(9ZDaXQn-}0<A(b_yaS}qPLd%R@%Ua``GieNPipnU_Za36!mPg^!L;tmcI+zDM?s&4W<B2{34GX_yCzn%Ffa3yr@K({`FnRX}SFE-iZZf(M=<3QUvr$iVtAUqlH;-c%6r7<qJcb=Xss2_J$v4pmnsP-zYBP`uh0_lPLyz{HPS;@Q{;cAif71SF<V?6)X4&Q<3CwRhGH<#_6-m1=CcXFf^ikMd1(`5j(EUvtw6CnA+F9aL=V>C_~HYr0cx>cE;vVODVNm#|yd*NJPN-Y;1faVl$z2?v@nao(&c*v#<k}Vu;fVN=Ck;Q_$M1y@(St8V}3rJw~G?4QKdeTL~i@2*6V!JvofIt!Li&o}g@HTPQJd)v{BK9)kj(>2rwQrGL9IiU@t>i{kbY~!aD<Gt(WE*iqM13xVNl}8>SrWl^nsM-8t#k9(4GBZ+BVs5h%h_0-2j4DU@mNZu*kQ~6Z*YzpP=$<k?nlK&qc{Gj;<NU-7Vd(US7++JDJ5tk`w(R>wSGjZ>Vf@rU6r$?<hg)Av{`>RH?=IU;X`DG3RNhVdebXdb1|S=S6B*Q3|>s$FAN}a+A8`7%c9a9XSz+4IgR#rMx?m^UsLw?prv#&xqwPtS!*{X-~?Eo5YSK_r?QU7HaYp7exRB^9m)rV>dirioh=dJE`-&8X`(CD;%Z5F``td+^aE~Y@Yl_Vw_2nV9_SVr_v?-G;=%BAnw~+}UDaZ8pVm96F>|}QSd6>r2Gw}d+jV!G2Qu;`XW#2Ei7}%->f+DfF5X?0Fvv?OHmz}w#(y)io(xvg*&_tn3Roa&=RihvMc)a58W|+ASWr7TX1wu5Qo$f}Ed_!39rz$cun>KtQJ0cEXfhJJJEVu(lh~!f`)pk9X)Tz}!CDjpNB$-d&7P#aIaqcvDbXitATEv3o;K83YDxQMm{A-edhmxwq6aL|Y!({pZ;sGFn0UB4guV`nIxT}EZOgM7cV)YTJ&31hx5&GhU#WvqX$M+Ra-8ZavP6JlF3EfFhv6=~G>r~DDC%kX2Gke{EQ|J3b#Ht@PEoSm@Hi0m2K+E%<%K%uhMnU1T7C?GX_(dWc0oS^BR5^lq+H(W@f&E<uqJ6;I`D-ei1R}KFb}Y|kbVDS+8P__r94EXiKjAxz1&rP3mTs<kC(WROfa#VT!dh6(&Gk-24t~8mDTuT{#@@l(+1C@BZXUSyql|FFG@e0KCTh8U0l01w|c*t9xc1eW!YQ2g$CI#aD&Q&HjvE)n<D{2EL=Q;u%r1X*+-afV@gAr#nd@0bBU}h!z{0iBVv3Q%LR$WWe=NsMS#;Y78D-wi={?Dxcc(E^x@OM+d{K@Hoc1bWCr8=`DI9T4KC#XAHFi&e;U|tV3{TFhtFo%q@p$7%8H`Ia@9(zTcok$KkQImW?Str^AW_&GJq4)L29!M6<^2We+}(jOgBLEyqVk_GCK{N@6UioT6?NG2x@;Aupc^TU?CgqPx&(~hA^xQ38#nHUL;LlST;kCVM{8ndpS5GZ4GQlYXonZP24vCqd2#~8G4Tk;HvxMS#F*+$6%&N0F0C@)yu!TZn#+c8bu1hfz=U6FUU&o0yOLJDL@5Iwj{D4Tv*S(hs`eVtpcIO{0;Q(WD;w*cDhCvS|q^;3(&x)MePJcYG`M6k(zq6=Kx6f0P<Aru63@y@JUiuf@!D;ACvcnx);M)WaJ5mZ{wGCN$46>TN|^(=yZ<)dCx<#!>Auyhh#J7P)Wx*l0(v%Ro%X^Q&@>(DkCfoYE|4EC(U^wLJnLAZ)ztiYkCS$Q8-mp5NfgA9aJbuXAk!ZBwDblok+_|S*t`sXsz2eK+ldv$@vRva)QncVv0FP(c3}nl*gF#5{u`P{_*Vr>XTTo05aKnp{gZE9|;k%H9xu6^6%VsW+PU)RN2nWqz94v;(3{}IK0iwRk6|v3<f9FqafLW#=$svY=c(WY+{TOqOj^Q4@N^L;g)|qOGyZpElMIeQ}jrld|2AqK!i;7xroztC;5w^IO+XF(C0?zO+HwU#Y$~j@d;R9h#fueohDg1vPGE|iOkD6>n+#7%++3{&4MJW0K(vBpA6J{1<dI%rV9Efk(Qxv=wW;&=hI4&L7cyngd-Nz`mhzg{thI%K~`f2q#NW3U@%f<Fer6`4|Bt{)WCe<$9gwY$jhwo1##VIY*q-2H!9RXsV2}Xs(lX}DA-|hK(wB&MI_f3bh$wwWCWL(nM1V`90{)Dmm`C$Us%9ah<#UdP%P<$RNIkvM(OnH^N47o;SFenH(9t4iPj^Er^iS}S=<Xut~t}B6z+1N+I>Y?F>2R3jj6r2?H9AtZ`3lt$YWV1|JVMe^rvaSZN=Kbay#mU2cThFQN2O@Zz82T;{72&+R>=|7fWly4SBch2zXbnI<c~UmWb1hu1}<ahvMSH5}?X^?XGW09j0I~b0kfI*!vV$(z!WGNwAcE{(dS=d|v3hC6<w|?9Yt|Wvh|^dDRTPHnXpw9%~IYq{A9#8RbT(du(ppfb8)I>sxgoRQOGC-Ch%BGcIQ;T7h_E(SZka&%Qot_03K8dd5SyCfgFe1q^y_7^WOcEGTrm1V}8iixlfBy~+e6n{DiW0`aNvu%-h`oY|;tZZ<0n5S(PG2ygHH^EW)VR~bllwuX7>qbNvv_K>1zeXIX8G0sraLjop&baXqYWDkMCIlW$h6U4hVVr5@h)4SHj=USHOqR)By&P?Dv9RN5e^r<kJL^^))Z>tg?y?;c}9A?}f7_ieM4;^O`;>dbR>&j4yV#b9gH+^S3&Je)rI>F~?5<ovwPKFsmn2@O-=a5FdE$BgpLDCo<xB6kEelkD8s0~F9pz)qq-qH%}!0o~}iKk0sS+W%)nB(g$_rK-A+nsjT97cgC_@s->*gXlLuzoBD=!o1j2q6jK;;Bf~nVXl0MEv`SYF8H*M4qTP#x*^=VkQI1$gS&@#XP4@-zuMuU?d`l&+mkD1#f-f?c)<t&5rYB$S9(A$J9nyqTsw9DWD5Q(2mtx4<rS&+?I`Ny8ZkcxQnO{)Jp1CU@#?H>~rt2gxBiX3CjseSq;4r7W6p+iK{iO%jZ?s5U%yK9N1C^5O4yjP+bGe6pRd@Eb$p8;bMp&>VmHSC>dU6-ClKr82{}k5%z%DB1AT^bfaC3^bIlBUG;7|Q3vnIc?wCKZ!LOhnw_?*&SQ$FhN>4_>cnl_PCY4D&)6tHL%BDOoqsIw2eDXFnClZ(yHK)4E_RO=kH{BU3rMl%vdD-)8(8<f4g-VdH+5h|IAGz}Oqe`_nz=FDP}G&@sVyIOg<tzA^TrWR;c+YW*VRM&1i}xwQHHfCG%1MQXeO&xgOYbB#{DOVRMNvD#oC%T{@Pa|${red6C4=9gAh%TLKD`WVpxm)fhtcD?^`YY^GiFJvUPN-Q}AC|TXYP1xU2_Wb1!sb^{92rYht~7!qIp3{bF6Ikuqfsx$qaLIRdT=5YG#9yGPfRS#nTWv4GRs8LxR=?m1vm`skZ{UKb!M(7)+J0mAN9cCRYXBR(Qs29b2<<fa)+6CwS5L9?Y~VwcJ6DR65YFM>|{yVf&#_3=;}?0b#}&Q9PpsY2FWJ^1&9Fnsk^nM8^^d27l}8B$4XXl~Y%x2-Bx_GZ%;RLM$6zBY8)qAE)JiT#UjPPX7nX<Jzej)WYkQ1=by&BXOxg4L5@)Ji^qr7uk$^}<-PpWPTs+Te15F<m|Z+@QosB#`h@erE@1EiX1hjY?0_1k|lH8^qBUu#ZN;vVK~!ql<TVImW>5`(n_9krVS8AVNIMFK)fUx3w|X(VBpC&F(4B;67o|icz=Rd4FiqbZbQbrURBCUd^+s-$g8`akBkz9@ywWSj98={+%Q7YqcyY*TnoTW&!Uqx=!Y|i4Z>LG=U&<)`HkrJ6gDX5LH^{vBj~}YcG2g95iBa=4&rBreO2>P)=B^{@cM}u-JCu+&NGq=eIKj5Yuyr1bg2c7CLOB_3s9tamqU2iVT+C9xNB1%6VUba6=+AUzL9DXxafc($_!40d6LNnG{l}=mZ0L;)hI{YGjf+8mCU@PZ6>rTOT-1>C`+7qf>AoN=$sn5#PHNhglBu;zq5yqU80~VqGtXhBInvbSz6DYmoa2tSJ(L-lC|`gIG0r4{kYpmkr91TvqP-K!5J^NY1AZt!|E5G>2WcbEU>=%c`h+@p+J#Ve?%7W>`Nb!Rt;hk7tGf^(5{O#3*ngtuwH|2$5Xph2b~{5D($@GFP(>Kq-AaMyr-cn5N8b{|X4GgeWoTKmxWrCZI<#NQTjJGqpAStlEQqwMoeEZ2+2$eTFIrZk?CpI%L)qPRnAsx<)vLK7X3!-(ofZWZMo%N<j6b(k`B>q-46I9MSrhVGL4^HGGbTjVRXD_o==cg?Z9#&eX11w`+AyHxw;prr+!==2*GLCbNLV9GK(_`=Y3)EK!u~yp-Ogc|k??nSf=$G&plW#q1Fe_+5Ew1UV^Oe3>FjK99wNW1LQ>l3-%c1iu8N@JW8LLg8dBQOwB+sF6sDqQDx9xibio8CC^5`WAGYLmt4RuAZ($H!W5TH*r`{r#+Nuek{B2Dj-58TfMSihI^Z?sT4iE7PSqS4oGTkraWX4TVS04p}ur1z_ew@cZ_UvbR}xF!Ne)pEO46~;&>_wcO%TsDu2N=sQo$5%DCV?lY-g)=yK_v4*BNpV>9SKju48l*{xW3P+>?atir@4aS{<F9Yi+wdaH0-tu419mRk!_5$X|BqiqM4?O6lVXGWih8ZcOEckzc}`IW{xp_P<i75HI;XZgDwcD`h4qJ*^PR!V0fL|mWvYIei<KkheDIP99+EpY#UqH>FVq+zg`i$CGpbApt`3tPo0ITxc7@<gE{o{pM1r16-Ckr%tCc446NC_8GxifMa2W1DR9g?~Rs)y9=~m6WZTO(+TclI9jmAKt$814J5rrVMhG({mTxmIKR$1k-q@xwG`eHM4I{SY5$V@UduPsh=JBK)M~4Ap0L~;aY!&Y*y+d6%q}i*(3Mgvi7o_4Ltwc+^Z1yY`xF&`GYJ<^H!MDRW$)a5rwd&ZHT{q`?QtpXUsu3*L@6`9xd7<j^T@yV<X#J*UI=kqb&g7g!H7rWrsRFWF=c>_Pyt%y(Q?qs*En~GnTCj0m~Vd`J(YLd+j`LTy}i4(gL&(r3;(u(m9-hq#h6Dzt?j-0cihq5R7c{9Mx)Eq?%-_g`bfsD=<0?y2a6bMP_w4iTPZRFfz<AcU8xEJ+x#qrqtp93PvCU@uG8pejt~*#c-Qxmdt4Q`f&<ij)<(U+m&+EArpQ{;)ji;sHI5w)lWjbh81H;46RB=i#HJ^7XvCOI@&?C3x^UCArsTj*mtP|$DaFnB4>~}Nx{2)8MB3k+-eY3iUjkxx{ypd&lHoi=HKRKjtz1Ap7P!ONC=%eGgeEK%rVU)RQW7mI0{mi$%^8Gsj?A>ZcJV$*68xVRLtu*&nwK$Nyl(oPw6-J-nI0H<Sk~Qr0+nUbfUQd52n9BbLfjBV7b^(E7i5OvB6JV`8~|6Me~8PF9Gz^Pj3Q)6mSJaK}~@OjfRp3;K0E(8{~l1p+hWzS+a+&&5N{1vPJs)v%9J_byw6?>7?1s-11{)n~}>67c|%X_%`w{%mw2k735v7|CsURBJdh5@3*6cUg~!NWsvSC$g~K7Ch2YMup|T1jTuKMX~0j3q1=fkGeL3{jyPSd_vkjZf{&Gu%shMDqvnG_ZIuvPp77T4mjRJ*qVWzB(~UjXHdY)i#Wey-p)k%yf#CHgyh$GRh$ipcWF3#9@T^JD`EN{xP;~aST<$o#Z*A~S@1u&tZ#R#2Zr-<n0VXfNy73kd3TD{zbAlfPXFkSN4(Usra4!2Xs=cbg96hwI%tw{C!45O80O7<I3K5b9e^V<Ha9Surr$bMqBN0SbhE^&-zX=}?24MVYebs!M8qkaWgKwTWv{UQzlHX6L#CxTPvGBs>Soez6f?J{Vj0;JnTS{PDQ9FMN{g<)vDw-s!tOM!zH2$Qlc=z4ZJFl;S0wJw)Bl>Z%IG7&~BjMzEaPXrmWTz_KcFM)WQx^AAi*;t@aF?GgW`ZCmUgB-8P`1`muV_jLC$>-pldR*kJ;zNLDI_8Ti@Cu4fHoThkUVbo?OMb!6Gz<~Kk85K*rep9?4pD^g7yA*&?xKKjixA`Zj?0Qy&?dvb2`^lKy(Sd#TjE1N$!3-l~y!y8-*yxL*UMnSPSn`Pe&Km!zYI^4jt>?3O$HZQ(Q>j8jaKty(<vUh~zq@OVl)yi!!cUvW_f=jIl5+sISgK@Z~zDj~`HoPeW#bY|k-0@X}wHgrGg7>VpAgb;dp9a!2NgA&y5XLGI%^l>!pZAlhHR9p&&a1j+pDohb4KO^pYK*@ZrhMI@$jp>^V@#c7rvymowQyiWE{gxVJJy1oJ(Kk<d4_@wbaFEUtHll_~l#?HOV^<VKj*{X5xA1ztJ7%Y)2dEzewvH0_s16@fe#&8Z{Oif-BH?~IXBYxA_CoXakN92&M$<c6v?O(Kwl>ywcqr!%P&aY}d*svZyPzO}VA%H+Z)HndKzFMq5eXAgOv)T8nDIdaoZhfbzm98!iHc*s#`jCRus>RgTTegH4WIu4e_h`?wYWt(mvf(2E&pSt5zmutEGc}S{U)UfCk_Abe3kIJEXp{FRi3?9I9FZ?hh6|u0B-z0YrFKiRGdT6k6L*^>Q%XHAQbQWSaS%PtET^%&Pxcao{z6*|%()8J7$6~fcWd<Oe#jFwCSSNajU0pX&_$A#CNpUeJ*<fTXhOf3x_v0I?8(WU7~&mU`(UMFj2}H$fPaG_$@liP7l00LsIEZI)=B(B^Q|ge*|5leN`oK;ojRl`Hr)Wj0Q9Dy7$%%hC(*C}CiJ`Z^8%|om%Rl<T$PlFIc^|;pX;0cVl+|jmcDGpDLWues_cp@T)(_^DkfZ(#0Z^#7c93tRtf^k{IUjXXyVkN)kaasnPy<?pf>u_-I-+Ff);62gi|P*g0l46k8bE#PEeA=kT6&TiBj9AarTHuTDXr9<<ghSnJ>g(i#m$x>ZmOiXYD0nq24U+o%{nmNALP;xdbn>L)#tSrB#ORzI(tol@)r*GJVBx2w8#Y7S8Oe#tBi&!oWRWyLIF0MChkY^wf%q!zcrpWLmP?a8EH$89S-Gg2UPo=chPBwHtAX<ErAXj<!U@<7@nQn%C`~AYrRXS^^fKJ#KF-fH<1`UqIJ0(#KX<JOl5||AP3lw202v1Pu#F?MA4%79bl0TxIK4ab5d6JTxP)%jSXa<LYd<0lhs%&PJ---^>Cr!n?qxi7xNe&5DvP1Hd!XSb(7!7}e7Y8EPlAd^v`gIVpE5F<al9`*|pC+fpucb-9E+Q@;n{4rifCh~}LZrsO@xK<Q;JW{}OqbCuC75Ru>?KFU8oMoYqGK|KW63v@hX8#<zxtEfyNPnp09C}SfXy&AJ$I7R*`M&Dn<)Re|S_;l3ZiSoQktyqX4W-H2TopZ1v<Yx#mZ_OCRrmjgr;EUnjz>r8ipn;fS3T6qM%LT7ZQ<xDy9YwbV#{<5dG_2n^pR1#WMBtgjD#Zl=_y8bsG;ZdpzTgR{5J9s+B$0Rt=r_t_=TM6;pjmk{z_@#1tbt0<uo{KZGvApM@MxTx(Z!h`ql=T)$>JE)=6mF(g+Z8&0=U4d-lb1ZDsQUeZxFmo@70XJE9OOj)EEIVv@_qI|43Y@O)1p1_3)EhqQn$-#ok;>_)6|3VAFp-f*ET7;g~NS3()DDniK>dODYD}oCHNN!X4(oBr?HJBj{8q5n6!#V_aIx1OV7HyXvJWuh4%tsJbTdL_iW~BswNaTi}<#y?pLvF%#-zk|se>yg`XM!yz>n3i!n+>7aXzFloYm%wwDHYfH}DvpFHKCLa${cgwt4o%N1v!o~_Z31cV?8EzyrN4C{InD4eC#&OAahUeW_vS_T-(Yc7eXlJcZ$c6Q!K_WH>T7!t8j`n7EDoI_N6mA_#xzDuuhBmASH_H)T`nKdOAc4mr1xPw3T2yF9pW=J&$w;CH8-BSpzN4MTs0pGv6Drzm3I`{?1fdqeF)&9Z8)4DVaQl2NV!x!GkcAwYCh^6XXlMPtQ0=jV*J{eNEa9)bhg#)-N`UN&`ZDNK>b<=*0!vIrBJ3d+eQgLW{k}!3YU3N|Gb)>2>89J0H@w%rY^`{)UVS?XtCO7V`u9X^N1cFmnVSLF!sX|@+=APifvWJN{!RGqBi4W?k1GImB&O?k&kBCw-<h=a2m{}{hegsDs&AWAWEMQnpGOlrN5J}S1)&TuihZ!2FWq`>Al0uSX;9B@jTE1N1*WedQ}XV>yJ!if5i?|nMp@6+Jia=%@xsxF5Vwke7`VfVZ;#LzzcXh52cXz#9Kpsb3}jgpyqdxwHlDGW#yaQ8ob1V4ZS(qUmBLw?U*LAFV)MYGhty*VE?pWTW+!y+0$bvB!}s$cz8M4D?Qhhe0xB4s$sy87Tvn?PmFKUWbks}u>rs5<r$`w-0Rulxa1e4&t{ALY#VrMZlqRhkmPm;YJPOy04_Lpk>;ye^IjcU4fs$S~<;aU|mK!)`i_;bDs7Iz%?-+cJ;YS7sf4y_mBrGr?BxHA!RJ-N$&||g}k@{Q(5zOsL=VIkUks)>>R6o+ixu-tZ!yqAr*0ZevGxYlTGq>pT8(bBoJ$_cHIs$`;!d)1}HaCeyl9-1%^+WQ2piY_9Z4Eya)iyT}{utRD<7HpSkfC@HyG(+|5}U`Z$HNyr&!R=wK7Bc8H>Q(^o5Y3v|6h#OWk{98YVb*hMeDCL1OXvFW01^L-6TBeP#1Ce@@|?fYY7V#5jqmWu|8PL^-Do!a*F}|LNb@Xv#qwFutF^(sk%BMBbSW@^+qAFYJ5L9pB{p9H4`3q19$tJ)%a_G&jRz*4y#HNd|Z^%JZox#$on;q>2^WmFh&_!p?GVd)Jzn3B&5kRqv;szfGLP$sE<X%6J@BO8V}tkkt;r)+v<-j1c&BRa|s@&N|JPDRF(z>`LIW~4B=JN;8;c`LmeHL1_um(a;sm__~};(rWf3$5*gA;E7u<L60;`OPO#Nv;p_VtFB)FWn8p#%TV9LMpHLsF7Nw|>gOh$vsGF=y8=Vd+sLC6-`fiZ-Zj}3a-aIqLjIazU@?e?KrNJ-Ri4EGiG9(0@Xy?)Dc2u?V<EaI!?J-wkZ~n~|-MFBq=`?QG`JxRNj5og9gN@2FOJIGlWlr>>0l)JIgb@%%-^VHQCLDd$s~kacZ&QHA(kbJh$57}gtmv`Rkt0ztsv6<eil-KswQhbymzk-L7!(X343|3{^r+^ErZkt($RBV5s0|Ek8E{?o-c(<QHo15~y8+xfpY4KlPBo<sLzEl~td0+&Q%k0xk_<KCVy9IcFwpm31I=05QPDF^{byvbfiE?cfl|gkuwqCVbJ8VZ;#j`@i#x&#!J<$Z?3+=56*ewD>cUMVa6c*7$J|1O_!JTYSm)TQsBMuV<GaQ`5@Yrxz&%6}P6b)D_AD&kN#?8!MzeoHL0{UWPVwpiOMN}q5i<-_;@VK>;d7~-;HkTbtPdAQSE`Zo4`<kGQ0a}zG{xu<pbh(f;~+UApJ*i@VrBRddBNbA$eiKlKr3@472yvUxcM)G2L5JnIR&}dBf55_1Tvl=@x>Ho=-q(9A!)dyBO$D6@6{SG*bnm+EiofZY!66UeGnf5-#9=9!6$ulB`fOSLMZYH*g`aphtoqI7sjQg80}BAW=9@j2)8u&`j4l76o(4|x+sd!Z$$H8mUCqV!H;k-gk~z^hCB}Supl|SM^qG-Uro|4M1J<N>6UPKIqkucAlv~c-L1U`Cqa0_7?44fPpfhv0^Z-&F~zLc8Z4d~=F+TTDY(K&B~x*~_Bd<QHSN2b?fEmZnF)z+OWEDbJD<tlkK(#E6P<dzU6>0`IZKd902<C}2E3}x3agDe)g5l7>#ptFln=4n<8Te9;g}`F;)AmEG#bXOG^?e9LlsM66xi=OZ%AP4jo^^(twds5MXH}yyJH}HRmbi~nx~%Ee6da}5WiOCXvh8<Z{UewkWi+sQtO)}(Ph@iY=y6Aq}Z4Jel<$U#M!`@9arW`&fS<)*4v{k0Bp=$V|9BFHL@?j`%|PjeM$lAN+|nxD1<v=b*Ydne(q+End-{S$rqHKnS&rJZ@Rhp>EXc_{ppu*FC@)?1AiI2=zD;jMe#%c98pooKZ>%X?3yK1)OtkJEup=>kKa$3Ua4%<g?R!;2OBOSZuJLFjI%}Jy^Zi=h1s|~dVQv7n#tE@?T7>qC(66(ijE5^>BV(kuX8jCA4~AegE)psaF0mS@{eS*K0}17;oP&IvuoPZj+{J9zcsJ37+jQTPAw?+n_yz0QX)@bpm3*%mk0_T5+FS!VCE+VPm$e%UvvzLL2p%%{l^N#)@&JOB3a`<t`{qOdkB^Rixg&oFC*$sNgCpdPbm?l5kjobU=Z>UVzxmN&ml>VNgaT?qY?LdKVinA8a6K7#72roPJtU+11LGF%JKM8UL<;gkBm(xiTn7*4KPddRflwdbbg;OHQJZwoUEA`jt9HMzHS=6E?LnVFwQIUAa5d$kOPBZ5$}IaV&}d5tt{f`8hXVHq6Qv~bK@zh+6d`k8Psg5+iW4eo<PR}6T~S}X@*zYaJZ(s#F)b}{I$_{RiL@5<RQ?^Kv0#%4o%vY6CV2q3m-<^8mDcjw}J0cN+jgu7$BZ$GK(<f*ce9QSt+2hw`1S`PS3-tYRsh%*y=Sd8Lpui@HCWjFVvoQHxm>9ZR8<HAp~F7%Y>ZfE-#%fw_-Y;ayjvC_LvcMj?N$3G*7&cn1nmcnmDcrUT_rhMt!_=Re_H@-Wf?|(>V#h8qIa&N<EvvOW(WxCY9}rIUJ@E?PqZgKJQ=3aCh9{i~KqxwJJu7fpD@+Gh29F@~)1R)&aWQKAmQdww32u{>sg(SEU{bW6VF80J=TCya4^G?(=SB*Fvb^l?6#xat{bTB~L*)7JRv?%Zw(w#G}nles<XihxMkEd8pn!mWgOLv<6z{ll%j}!ENcINTiK)iL!+}8ziapqH&W6B%I)@t70pi!|8l^ej~9nrCV9-cDa2ZkIzW~|Juk;YdbiJOTvCBIYFGgj2ewgE?0xLyG=yKMUyQdvAj{SO1{pKK$3B0<<z9(WrTH)-SB2SEJr-&jgMUr6+nz=E!NT*qp8K)^iXezX)N`4Pk9dZcE8?pzVMzNtSte3cU{_*R04Q=?6F!)xgW)Y_pFW-20b}Sc63ULPLSD-L40+OCEP^gm0}LLf(jE3D)rb{u3Az@(d|N-0*L!{@dL@FbBq=cP(l-wSoQY$h}rEK22^zUOVK}amx9t2-Pm-32&6%<1LEIWw1-JxdZpYJ>#8GRUZO2{!-J-gT|SGkppJ@kRh%@JJ<v&4j*=ro8-({{8)cZHvN(-PYjTXocQuG9K$4N>5?AlYVsuZSklskq8g{OUux9}h*{8yQt?<HyRF$bd1O<fRgBm9HOL;PaT!E=yqLboE;fX;?u**_pN#DVsVBM1mW(=e<Es!(K)1-U!^&NLZ2`u|>E=(yBjia1UY`v9N55zpZj<W4nwxUO`DLx>4DAWne5pfBnha{X|zl9>)&?|jO87El=nKBfs?M42ijjzRG&kN+ec-$(Nhiu~MaSL;01Y6S&rQ$cB!a;j?5sO214RXD_-g-<j9#G0UOWRNh#Pfrp7^c5M7BC^Kpxp;+_w|mHTSKzOSV@A1G@_aYgw|83r(on}QWxa*zy_Uo{K@1eNVW`nWH@U|hQFh1=a(d`y?3(&MXp>R3CHM}yDhF~Br=358@u|rzL1J)lDC^pRrNyRa1#X3ghOweQ!C&?)Rh!~ZZ~i&BN+!F8yy41V0EE`5<EJ3x!Ot(1R_0<)(plIb+z)!J~rMQNt~lL1YKU^qcIJvVu@;OqQ48MP*TL?ul9!5-nmqn2i|Xsg!%tGaDsNDlUsWq`5sxB45kQZ`l^EPsg$(fy1=Kwpx#N(`G9DXG|kc^Q{qhCB2+GA9D$~3le~MWgdf|io5Pdzu?l)BBxA`U6XwWR*oP=`$mZ#~%=}>3ew?i@!+WBt+fUbwq{9fCuK{*^h_<8BwDkozWIujy7oI-K`=NLc9Pjk!07yB9dC)+>g*QbB{aC46F>dLt5Ql~hxI8=d*gA(cK~y0(aYFf8O*F31yIPrWg{GvL*h(%fCdr%KI+N$u7eF3AX=gi3!^fdBN#2hO2E#(8<&WPwJOYH(Bz|mx08FOUa5WqG5qF3CNoOyO90g&lZP0766wr7!r{h<oJnSwOeL*2iwf?TDLerh{v%wezLfe5wP$h=q90zlpa?`8FONTFV<7#|(B8JqkKsXFrgC9@OM=&!!gsOBZ;xY-M0}?)>h+9ysAnNSey|EkdqS|s_2?TE#bW}pxRT|xRDT%gl=h!G7dGtLx{Aax7Cj0q;tO|?IK+Z0wbb7Q4`G5S(bMoRoQG@@<Ffy}#n^Xl}-zGZmf1*GIpUDhblekz+JhgV?+Vjp<?aBhK=Cbf;C_5-1LK(Fp+i6gz54RO@5>=Gy_>t>9Bkj9jeP1HrF-l$@BzwymHqy*I({C9ZG;(Me1#q-agFg^|K*Aht<joj54u&rcx$5}h8Is<w`k95;v2J--Nr%q_*w2og?koRJ&*hpngirtqv`FjWtt6&u4a!JL9l|1)Tt_^@(`v)p`#g)E5O3;bBuD)twG!0P`08kl>=?sT@D=R5nSpPFjIpSK*fl<=l&6rYj2^s}MvX9y9v@Hp4sum(nTY!w-3iT3v^ag(z4xbSrBsV_o4FSD8jD5UnZ>mLiwIv>j=JxuLX{*Mm_*v}u%5rBI7;E>BU)S{(}oKfOhDO@IWQ|8SsGX(oTHFu-fW5`CgaE-!yU6#H|jSo<#4egtq!(W1}^wfk7p(PNrebduO8cE2exP8Hv(tH4^eJ|mlfCS&PM;dTwI&!CRI+HhmF<1ahaEPPc}IA>o-`X>L9GBh$aqThrSHl!m2(>3f)a_<hhMk(PMOq?(WAh{X2xt1hzKi_~0<$Sf~o;A4pM5$0TJl&iywL)p)Y6(P(ec{HcS1cY3TC^Fx^InJ%$9<5@nXJQF5`qI{n=r`;k241vaS=#T;gKq#<f5M`@g{6)~>ySG3AY6=$c1%+>u&zhH7+W4cMYmb=N>mi?TiG1oil4qea3Q{|V1eh0JN{tRgu(M1=Lyogx$$fS=W=VDy7?!M^#pZ0v?!m?gZLs>Pvz#5781^L<)^mw>ZkH5=oav0}a5*$Yu#JTOu1`D+u23--7uP-c<ch+@Cc64ElGOcC&GY%s-s!y=t^aVTizX9<W)=1)`q|v8x~}xTzJXOxjNP}_4IKzCcENB-&mf0#@yco~!dS=g6<B7A)xO>MM=Qq^QDz^&1zP*?XJt=?Xq1FZSs~qto#IjzkZCLo&eHRzu4a3TiS}O=PL{ES)c5wLv_BjJ*djnEc;O7J!oFTaxmR)FX;Uc_V1PE+8zaOQ&nnXp8Icym0DUX(?!VhyR}fR!wJ57NODC1HhkfkHptP-wQNPfJ#cl$VIn*)}JVM5J5s`!*;6#eqQwDfZrXc>|+|**K7$a+|`4>gcZnE2GO^P2{fjZx@O+4pFri4%n=nC4^jb;)zQ2j}e8(l%M1+{(`jS<uamkgbSr8aLed=^xtz?I<y1#eJoY_#(<4tvS4tf_~l8WCC0<lYn^)9xkqDre;B3)(3_&2W#U`nzLq(W*gU@qnNC#(l@)s1TtdhJ47bA&efvsg~sUg|nBK3>DM2e0dG+hNNa81+CfA#HlR0z?CUkVp7=9>h-`X&V_TxEu^A$@UcF$dJ;l%TxkK1E9HO@lus4hnQ>(Yc`wrH%ud*K1I;!jF6t%qk5}s(wrVMAAxf&plsY#F(mAFOBOWZB%rWPK>otcZwRl`&rF~qo3&$mGP8l;ZEYwVHG<}&&Z5*^SbHN=2oO%~ztXewtdd?p6fv&FnPTmy>DG`5C?|e7@oxE7Ve8(+YRT&0A)+PWQd@tXg--04V_OeUw%g5r)kTI^h3yxq@bZSJgV%RsXiNm;Fb+Wi}-kHIdxH{SlaYf4Dl;BFO2Cg~?aJ_s)kOeFYu9~eLw_jy{=(`HWiK{V#s~z(Aatgz+N9z86m&G5TN~v|AK1aN5Y0xo(6GCJr{dC0f4^EpRMeH~VjckL)C9WYKY3=Nn7-qWunk1V=EzFWEmXuSYj5uG>*P2O$gS}o5>*G1gpd&WZ<_#f`UdFZB-%qE~i8nqh48MAydRk=qNG)E5RSlF_)znu!HLikMcF!+A0rR0m9Jv9$xh!uuD}%Iu3ov8e_-sbRlra?uHVQ(&4w0c7Z_x|!@Z!8`X0SI9OPp6UfHOW{mI%nA?Ii@?rn=9gcHVo<^zmZni~v;v>?{A0I7Jsg+rSXRKW2cY*$oh=C2^}_-5zRfw!=o5D=4Nmee<0l-@9qgUvw@M)>g&CZuj2{5gb0Df;-qnf?~db0xbeP#nO-gOV#a<xI{<~ID=pzsQaPoH^&(l#P$r9hgb`de`GdLZFI=nFl8KRYdb@8&@_$Q6#8TI&uGa#dlZRL7z7!ZT3A-Gd#|o3Fc_t}0Ht+iTIlA??mY3uAHQk?I9BwrE5h!>z;T#PHY@KAK(lW0P;)o8l4+W6xWTpAHVbH(VJqZmLTh8cXU_qErLdiv>|7=iVLZL5MO-$jG(HLN|I6<8GO}lSo||*!_$Cq>Iau}QXsW-2w6qn>2q(`sN_~W)=x{vZZ<X%>2F6Kv+t8nRs32K1_)@AqZoIx;gC${xC&nRgM9yIX1c($BDeKQES(vM_dYi2n;ixm^CN555XXH@an9%6B6Bc@sGGl_7i-{d;S~cYWbSKRPnW0qv0l(}bn4^t5T<y?%e{%y3EL|c*CajV+k05xpm-lZ=Q3)XpPIt_%^a&F?Y7l8<x8MFPp)qi)OySRGh@5nbBGs1qD$@+q_WjyAm1F!B5pCii7SvA1v)v1owp#wj-`Me6d*&HMDPQS9;h<Z@=pWw650E$jl2kC$hvl#(K%td7J~Lm*C;XffasYwf9-Y>!k<)Y}301yt52XZyd|SRCGY&ZX!R-HPJT&ZFvDEJ3ixVTtRnpxg8_2+Xw65j>0%1p;FB(D~pJYb^fBl44bn(DNYFlspU~s$UVuHr|%SpG0krn$VltYW}qJu0A;rlA)e4U6rH!+U#)pK%c6+U$P4~{VCI&Ep<Nay$op;ZhJm#bsRy5kQ?8fn)eraes%B*jCw1d(EM`9lmPGuvBXcqKr2rGPL@qF|WvT1?XLu1g`bN3->CT49vCw8^BKb#`HYak5DniSG3;6vZ_#!uAnFoAP<!UPrN!UFU|IRo*)bW($efqX~tMuiIge^%PCFyX4EDgt1bRfG8+`Ukfu+>T*NBC}W=WI7Ba+n3zZ<mPNt{0l8A2)t`m$8-*sBHJ4WZ5?6F=R4u1Akz7T{@`zx&LZL$|m<00dy52{MA-!c3Tm8zb9E)dIT-=QY;8E&u#MhlErgyyx41>!d!d_MH!*-UZKk(J(n6xzbL0WYo8fhsvbRXsK)<G3^BE&;1MEFMMFGYEzu~WqFxS+X_0b?i$goCPxLV6kN$Sy5d=Cr#jBQ1QGPk8x-kB#6WUdXgh=Z(b0@}T@|&z1+7kI)ClwiZJi)mWqV%1btm2~G^&44>b>?lUwy08ztnG~GG5^1X;0+h>FPFtrd(;rO?UUknz%QBW{EN-0Kq0hp2d(phusj?rt>TP{0mCLP#ww^xYHnUCvg9&DlA_Z5z<RMrYiRX29mgtG-8{^wCRr?*GC2MX8=u8HLKO4@mxr)!k8S<^gsGUcib&AQu2rqq~HwM0Pc%AgXLwL20bI?buYH{RWcCOGH97TV)O8gF9#lEJkFAOZ{zf}IT^9{aV|B9jA+7{M^VI%A1=ZgwK-n#b)UmUiIlt_##$`qBce5$)4IT-OORDd@L|aQ_rwn2p#$!arI$#H&j<C3*e9;imkt0VnG5>Ed%9#ER3UYC<YuO<IPI5@M}JIPJ)G+bACV-l*en*lr59+Lpl-5F(ik8D*Q0UB?_w*&;gN`J^P*{f%_SYDpH#MB?25u}mqoQQE41XuLr7hQ=Fzx5n7WS{TyI%%KZ?e$!Q-!`4d-&>W-H@YLmqoVJG#Xz#8^zjVNforjG|%Sm4GWm)7&$$l-UIo$A__Tu4HF>i{qG5b9SLkEsbt9lri_Kcpkk_gUYhj5^J$SXdGW>V=I7ro(L2OW~`UT!P+^m;JN{IpPEnR_7=Pt59QQ9q$lpN*#`mSUWKHri_l2kmCt(zt&tzku~j_m(L-;MqFJ_jAP^NGSMnAvX2ifwTRhFGTBCVTjQ`4DqavFdI@eK0G2%4l{0|9HN)TV2GKI!m<&?>|X&!BFh25faAZ)c!zohC@jz)WAtl3)W1q=4J7~P<y_~(rp_|q{8h?CZZ$1wA3hN;|4%m@*QoqNU@RzJnoV_qR(ASeX`z+mH>^!ez`c5;iS;3B>2JX&tPcSby?A;HFaXD3mB%o{GEe~Odc!CMeR24?p>8Q&`(~7mUWlbfEM4w+`&!8`Ru^nXHz=zp57In2&D`kqRyjO$o2{}#hKSTqHEJ98Ob+QiF4Q9#XupTH@@@zW5~AV|59FUB`uE<S-Uh=rtk#!5CB3pg@O$R@6HNdurM!N2J}2*hL+(fsp<;Rp3rcck=z>T>?x8zAgf_5q_{@bV)4T=f>69_OAPz{5;h3_$y_wB4yR$xt59+BfzhqRmr;R0>BXOBiNQS(?WDiP_K2Mm-E|K!ZKNNzcG5BqVpm3R}^rmU;@m(`~Fd|AW_1VhsTVL<~Yp2VFBja_GW!|54t!tI(SG9nrj+`y-q)1D!Y*|of6@gs-z>qhSYi6YPbPj9q`LR@zin0aDSF|uFgNgOxrqECZcwUKZOpztO5T4T;<Yz?D-XdvIPw)`bq8NwI1J3x^{!JH|r1WDn?``0nM8AZaF1nn*nm1j<Z;{UVrs#H(DU#bDTN$Fzt22!t+ZI)DnGw+q{@R&_oT%g-J6WFsRTW+#xTT5$?pjkboQjn-x-$a{`GA;aK~!Z*g&uByWEWyV+znTbqRyzN0=y=FoXgQ)XZXk!um!TphS$PKfGHDidealu30Q&K<U&E$GjUDj`vd^O5ss(Q%GJ{7>TEW>PxyEf6@`=g8}F4Zo=FDK8lr3gZ~@Q$f$X`$#8WgM|JN+cDyEg|3CVEq^SzU6It$HK`~DVz%FS__BM7l0RgTmF7G${sTrf&Bt5(fTAqR(CuC@{jOrA0E*H?F{H#Q5SjB=@K9eBwg61z9_s70;ZQZKkzQw}neRi;I`Kx+09bzOFnb6sI*(C*;lR$3#dmv~{o=}bIkyQ<+Bh|H^Wjj7m01-OiO5PJAg*KD0f$1G@G!mHuno#NHcMYA@dHf=n{#9bfn_dD@0u3w?vg^6~Yz;UEVT+&`=DrO0j#OO6AHE!+W4o-`-F0D=m4u}o?AbKj|{Ni1_L4kTFpo<|Ngq`Mq>*e64?h#1zli`7dCnOAM4XJCQ(=5D###1%)l5S`YC*I(NNH{dY-tq?bjoqCEEo&|tB31Wa{PF$|6$ptJQqU)#Ai+Gc#T|!b@%#uf#@vK}F1c}-<NCHJ)LiKgc%_~v%=Ba{juD%>lL8C8=qZ~*&qcp^4MgdL(saqVf!8P(-@d~o7-g-;&XoJCl`mw60-1Ts*s9a*umLF}h~op|n}eYdV7}EAx`>#0iTz=SG0uy#Pc<7G53=+0MYB+?GKSQphTdXXCeitBVbr`S&cS~Jex-L(Ivz4D0egP_|AkyQv+1@Nn)cFSfwN42e5USf=(4Q9Zi~a$wvG5&u<WK-0q$)h{p&80Cd%Fj`ey_FC#^N<1rqQ@SNc_T3Tk}6QV>u}h9xL<)qyYdK0<Nldj>Wsp%vUK3A%~B0&&2HLS(7h<BX1{{0gL^{0PAc7^E!kse3Vor=frX(2E5_uC<e-fvIN?0{0JL7(_dd8huZPFsY4m{}}`3nd3#FO>%zYt8|{XaO-Frx3Y!JXEa|b%K(Cs+FxWlwISd`(rOZ)lJxxaFUdzHiMb^2Om_e#xv*IhG`L<3=ePQzGauRqX_ipi753W=YyXPDMWjvCUN>uiCQ<&!k~_1Xy=XvXJywfpq6Dy&Ao2k_>-z05Z8p{yHPK%87A{cm?KRP!!?|=w51?*sSzGTIL@@(U4Fn0t3=VD1z#Hg^vT+r0%j=-?sTULiH9rx{)J{%Y*H{eRRSle8LMf~-^S+K(dY$*2*){|x@sX7$Bgx;#H6qGj-7l9)>x);l-FF#})gLFa^TFUc-q^d3&mT2SA~vIWibTi>Q9e$q*DL4nH|{jAG9bR->(5GD&BrniMa=rQ-1?B65!he#_-r*!4BuDBgmH#7$fpFy^M}=j<rdgV?g0%1aJA<GAuyNQh5<^On_OQuDq<daAh^&u-}u=baqWoRZNj)Cb+I~I6syhGT-!_36?3YnFp9N#?wD$y+mo)iBMCfBFfv>OuIL*Eb`e2|mDMR~51l=!k&<t?r>6(b(s|3W3qy*TbP+gvD4LIl9cXfPfcwv|@m=M-2gEO7^_!?#igcQa+h<!C9GACmYa6USc_U1x#NeXuIU^LVpv1Ol`*Zl)K(y)*N82^~8M_Y|Ova+2j<MyY(h%5vgHa-nCb;;g8%zU6p-0~?QHRYpIb2%?3l#b1T2#p<lEcBW&tRF@dwWTXW%MaIV2{sUq^42iB&e#Toh}pqJEK@Z!}tGAf$;&nU=;xp1wupwt(ITqbB(bVkl9^+mq{1Mo(cdao#e21^?Xv;6ZJ-h1!;Nidsi!*{@T^ruM9cz&Sw5xJ>;#(1LDR<_DCq+n2E*UDMYglm)X0hV_}bgp|_V9*Nb(skhrE%3OR&y!*IG_g2+@N!bWc9sKpYheg4Uo<<bu5oMzOJ@M?q$xJUZ$=3<&TeEhzVL?#JAXny86g;h|*h^gXaFCEn34@b2&&81j)0hKhh=8xx@|3MhQ!MSV(Bz0Xg;>9lz1<#6?rxw)*N&040SeoCfps=l<BI3`Xe{CLo^BBR9oBmT=T8{#+r6~FjAclu)$n68T_}}j=YRp{l&WhOVJlDt$Wq7+i{gq3>5P(0r5~a-D@~E1--5v0smGQjYWzYE2L0kxfS_u&DLhy5@*E!^yg4AjUBpk9ztG{Rz6I#Om#P4Yl8L<2u{Z{Rq;3(_8;na@ZbElY-k1*o2&fa+qa~D|N8y_~g%GyM+%rq1T0BCd8%nlL(-N@^pUiNNqCgy5y8~-b`FZq&D!hVe9hGn7>jFjqtm^Ld4A402Xby{2NBeT%9AQX)esv-;Ne%r9)6sTTaVHL-!ZT8vw|1g9A+3|k<L7E0aCt3-v6C|ZKd-0Lu*PxZF3?0MCxTFUoG)L$Z$y0>Q$b`EL1fop^k1Kv96%ySZk1%ylFp}}~o4f4`zwEIF<1j1%y>-4%R6^Gx!~<Zoca6-dkJl$jN(`W&nfk~qT9oZi$&e;Vxws&%S5um1r!Gm?7+YW8xAf_s_MvomY=XE`JL0I?8(VJU%=_2qP>QP|m#{%C6|N6Fa#aOn!}+C3&YcMEb*my^Y(4!-h0H-hed>fXRw3BNU0FGC4^HRTBxmhcs4zS+zY92d^SAj7X@IzZ-cNK9FNUVg{$HftK3LkQ%f(NkRM2JqmRL$V)rEEL+aRXlQVAl%HOK<hH?<BevNRFBSB72^v{Gk*nf9rTIj|aLhZMVqc4aqmToT0B*`!G%w~liqCXqVFb`IX_ezK#*Nawu*8wuFgA@_3wK=-7~q1SY+py@~PwA(kQ^i*PzwY1E?k}K3_TEkFKs{7;ErHnx1@M6fA(=VX)VDtBq#Gu)P`*4#(QOUBmk0XmTzY#$$*)&m>ZJS)<U|Zf;sbmGgwqjy!2@WbNAl8xM`I6O}c^;`~Lxe3A@lIC#NTgV26e*UcYMi2S_LI=JXCbp5^UUT9{+hn-9h-|K*xm&=+_P~8dvQUBBuUs9HX;^%3F1|$5fa47x~Tzo^P7MJ+^yZn(nH4@|3F%WeO*$?+})60b^<jc&C=<X8f3^2L*@Vh*=;b9-YYD#z+BLaFs-C9R=ufMoU;KW2aMrTO{E3uou}Rn27dx64N)(S5*d5|16MiZg{29rtJ(HS!3fD|07tlt23Vo6p8?F%StHdC2`ojM)Kpq8_gxW1hPrwBQJu853=znu<c*sNW5cIkrfFuH8$$F6UC{^llT|27!Uvtj6Xxmbz$;GA0CDT!F6|@jXcL%Uza6fOM4X5~!}Mu?Z_7S+ESvC8Kx^_5SIIFh)YYUWJw03`&EcmK=em_jBqbnE$$}1B_<VgqTS@ogc>CuMy=4bOb)xMAp0u&vKdIHzo>nXM1*jq433YIB7Lsp?He2b_inNrU%F09&k$A9hQiIe0$%Xp2LCFoJpP`=Jz;#YQ^G6pSzq5QN$J1aWBEr8mK|sN7IyXSPGnFuW)fNV%auS)EX}Kp}PIL`slrw?zOZEJDZnV2b-V~HNM&q1&CwIN9{-R-3;6A#NunVSJy<B6>*O8(6z`jhzc9vgwk4vTOF5tS7GjVw3EiTYE@tu`^(>;-ep;y``aTs_WT|oU8%Kgci%8hLUcY9G^Wh0PF;WNPodFrg*^`IB%E>cPScY)i<Uj9{!l(+93I=ReD@nIvnjj3hy8V^%XLE%RM{ii4dR2U%a>lUzU)be??^d~>Z^$5hQ#%xMOi5Zjs{{4T+G>|dFvnnOOjib=f+?x>a0iYNe8)t51_2kmF4SQf<oggr2Fi!DHI#QaeYvn%_HkYecv|rrOux=a%GbgqvCgggXa5pj2CxA}q*&coN!a}Pfzq{mVN{aXB#Cs<9;Sr(53WJ>X1ll0ZFw$&Yd#Rq-v>JUz9k`QD(A)U-t4F8oU<_U>y0Fz#vEqumI>|d9Fsa5DM-1NPobSM1z5$LBohn4@jAQLLmOpSSmCqeUKgm^^wkuZkDzMTamF5`YgVh#pi%zB-CZvzfMHlU3Ds8bQVak!`io{#Hez7UT2W##iE-sEI&@-9VFk!rC8+@OHv}P<C|9B(9d<6WV=>Zh#El>V@3=rxLoz=p>LQM*GQmEClGXgVOBAbY+Vq*jf+l^D`QxH|<gjM{QMH@)=poTC=%ggKJnA}2MxU<(J+?HvQ&{qDMO;Y#ynjhirVm0=1Upx%iYkR|>21Lom$n;;s*1bVrIDewv<NH%s1c!pQ2em=G%uuAt;^+1w9TT7tq15iPE?wX+MY#X;v4m2pTjk~cTw>)f@>m&xP*X`4?7@ga)l2Fp`ar-%Ab8UY8pdW@$!fb+b($4JAqof53v7F%4d?VNX_TSD$S7mb_E|o;qa>4k$Y2la#u2(%6ALut4IZ}mhI6C{QYMfOLd7V<zoAdOmkO1W+#f?2NXbanH``dawQn;qttyJq12}PC5^@@IQNXY!9-g)OL?JM?RCUh!kUyq;2;TUT64lm|QH$Q8K!dvim;vJbpo$Du>86B$-F4FS1)3s5gv3qoz$+{*hj4Mon*^g$p)Y?D{W9P}`*o`J$u~>;FK#gd!vObWfQgwzuZt8jRr1v3wgN<j)0Svy-9Jd($%+S3r<@v}BRt0lCi^V%0#QkpmS(A<$5W~$?mHWRA`eE^5;fJ4c&i;vyAM(fPV9(yJ{#vOH%$)RdqwPxxpYEWrjfX}=&gkB$<Rs<;cz2yGcyvXYgoLrr3?E(0zhn3q81r76h?v%nnLbVTR4+(><P0Wgn#G!Wjw_AafU0}v-0U-xbLWbZ!+y(ux?ZN7ef)T(1eu5`R$bEZk2}rb!sc10_l?5Hz8^Fu|m|3(`|!Y5mtLsdi?6g1lRKpBT0ZLg=x5UNM<ZI^tEngvgTax>NdE^nwxi78k56;jrt<Ng5xo@m<J6K%WrU%FF4ksivZU;3EQaL;q)8>+qKFJgpH8tHh3k4EYe4AFP$bG@C6Hm9ASJ{Mxq)aEVnSIp6sp<&x0r;yb7W9*qIxYG`}u7uPyL8P7TmlHtygMu%lz5KFK;T=hm4O@dj8UR<p0HwF%Nf#GI%^VMC-!uvgs;z|_y}l<15CwGBvSp>l3Azsg;BSs(Ufx0B=S$)0RrAtIo{qG#N<DF_&MnI<GdTXur0+2>k+A%G{5vvCm}*+}0M(70_NCs7qpT%8?Kb$H4sF&JnkAw8qb=r8Q3UCghK2D0*CY8j3m1>cZfbV2g*GXa{U$D0X#K&6lN9U;~?sY3vPXbpC?n~TG$zs#S#Lz@TR%N4wXx%b))jEP5H<Ug>;H%6wyB_<D+vj`P>O=NkvMlTm+!MqUx;+%gN(>{HFP{*Zh>`HW~uQXnLWd1@k8;<4N&EV#w67yfFsXs@>v<h!yZ8#fzTm{XtrT}73&jLRn0i$RVedqF7Ct8>74e7G_X6`vfx`6Uz01vXQ%qJ^!*aE*ym9@N%=uRIf)6wtr`W-O7a7;WRb`r%O^T@B2%W!aDOlLT<Xl}~;09o$rV0<aWrx9^Qkd3a<yE_z|Ib!gbu`)$5+#VE20?t@UnplhILlWxX#7_Whd-LLyvupTuS)Smc8nsq79Jr$=2dF}%A~sY+_?6N$G?+Q919?WK#1?jtShL~A3`t;IJ1)QrA68Af!bovh@ud>HRLY;TQ`E5lxkkShIoh+^Bak+-8Tj%X<s=bBA<C;c;fa?DOF(&I$L!|VRy8HElbsrLQ+vMf$+Y3c6Y)f_{`e<)@IW%nm|b}sBK8b46$waw3?GSa07{QPWnXE=PY0|5mi0$O&3qjO7%`VI$O#-(G0{N45vZgAab)R5qXpA=1x&9rm_~RPM*EQt35;i)U&f<ACl3WU(FCr4iC4@Rn6%;9PDKhb05<H6P8b+26EY+!3~op)vQPDvzyqq{_yg2$q?qGbz2VEf4EvJuQu`F;lUqmxbM&lRBta;CE;itQ-<GZcMQibwA`e{yit3ZPn0W6SV&SY{LSi~{t!&UqRZDm^c=><nf140@C(8_{wWvAvyyVwO3{X9}+hH+A<0*HFP?ADS{kqwqD7`?lrqYnBJyLP0=?9h=w$DgM!pOsWI+nJMaRoruJBcza{XTtr@-YG@jvAMco;lN42!~<ASSKv82(uk9!V9bP%Y<4GgmeQ%gVBbZ>k1f6n?_JE1RUv)3%WpFYs55kVp`xZuU^M=<kr3<T~}>dDI>bqP%Vz45{v_3XPU2nyNRlOlO)+Rl~BmlO7~R?u)7NMGeGlBEHHneTaix5c!M_DBvbfnk3Gnf=O9r#UxzMS6%576rm;N=`EsC+@B+cVEi9r~g&-<GwpW@3chMR});S`c>SzI`jVOoUb9cNLb1%(RQNCf#gB1P0kdj4Jta01<S5XxJC2SVOvh0CS<-@FWF;$uAXxccLstkUb{FbW7N0OZ=ft0^I<6_p_2r#&^G?)a1i0#>3Onw9}sGw${-vIvKBMu8QEaHTm_oQ$&YWelBa4<!NY-N;nvp&Q=wP#BgD_4i=*sowwwN9`uWs=n8L(~>%|CJDs=!ALzOtO4$utkLw+>fTTOI_y?lQN-1*VJC|osEBbjRi^rCDt*W)KF0zVtGwgp;1)A($lyB0Aoz=>*hI}VXz6`k<3oKY7BbrPYs?JwsXm@9Tz(aK2B@{qFIV-cM%z$POA{JE=IWTRvaV5RxVlRW<<^1?a~~wB)ZdC2@9DT-Gl`#Wm&Lf99V)=JdeeYZ|^Yay&IVl8vp9RR_~~;XuQ(Kv9VxXY$JT<=Pl8-hK9|RJ%t$Xf%%Mc(iP`)dPB77xd@BuA#AL*J0MfM<YSnH2X+x|;NOG&Fo_^3={iYbr{YW+VDk3-l6?2cXKh<Ljra9y2#sCfxkP5pk3u46Q;UJVuSb(~u#NLA4TO&@Mj8DY5rE16W_#w9^4qv@o*+@$>1G9}tj~x=^_ux7^Z^a2YqYE8;Aw`xF;+Vgr1$M9sXk5=)Q@Q5z?)ma&I`fQ@9=6q6OywiCs4s<pbE22lG|+4n)_Ncv3}HExVztG1pG5Pw}e{*yEe=d5D-Ck@LUkSL#3|3IhZ5r2etD)D$j6s#>gI(vUU*rKe_MoaQ=uE@eu@EP7HCeacTqyB(HHm=K?MGT0jV3i!kNB^hv|0{t2DRDG$EFn-Q6a&zc?fB}FPGZCp_G$D|VveDyP$R{W|W$omRxao}yQx`oChN9Ho@Dsf=BmgT?lfa5S7Mk$K_$$-Gpav|dPYE8Q3b@ZWXWoZQVRDY;<hbS3Sf8Jq8pK+ab#a$ni408f_mAq56z*KPftnBEB!Fb%T_N+1|C6d8RK=tzT>m~eF`Oh?FPh@^TE;+PetMEt?g(78}V;(}Qj*a%BSvG1u#$s)M27LeI;LP(4p25C<BZn#1E0c!unE82p*E71NL<)r}<hgb{TQ8aV3nq)<K0E?to|yU5%T|w>-yZeq3jZriA4505=Cfb^*Ivn>LcYq83meD+Wicq_F{<7=VHDATTond%2BIGsf<aip;H-U*K+_e{HlT|g;KZN8^dMi)*`u(fvVu(^>wrhV3(;2_$f(k}1w1wyN%S96okYn*MjR9cUmueUU|NcP3`OC)G0X`!y5zM-j-20GGV^TcOEg{a>6lfFh&K(|wmBR-eNS9IS>t7_`kfM|;Ne}P;6`Gu+4I8&5A&QTVe5e~5vZzTT%o?Mk_5)Rk*D8kKNdYrTbi8ve-{uY1ch-YHjW`#)Ke-)pISmJQkwO+Z~sNaps<`xELQjn0{Z4QE@mPw$0bzO8X%Tmsv{0}?U9Siu|i+oL?oyGrF=*YK8v;*T_}mq$x24_EQ}}i-X(kR+I73p07&gH7gR_Ci`GV#^qV%0>#wRJxvFdEx;hChU8&in5RydHW|ml`Q#Qq}TR+LvV8{(rpv)7o`b9>+yiPK@aAuM*uXhJ6bA}lY^m&U(41W>l4rT5Y+{dkPj4B5HU#)%z@0xoJZ_l+aB@kn;K`<`qCLGdhqjM{u+LnT#8wW~~V|}5bfK5J50s9cL<@l<o1My$YAymr1%8US{N#f)GDSe>Q8zV&8Sz8zy%E(;hf_W9-cqSRW>t_<R6B!7D-L94qc$F9TcqPiDiX`SiQJN_+CO{Ds!8q8<g|HhwB&=Z&5LD2X=6R@?4Jv_(qYR34Ed)laIA0`nh8^J)(u)Gr5bC7EkCsB=xvaHm1~sMS`qD$;fNd{DTbHQVg{=R$;4)1GF8EYPe<Z4r61n})B4KUFjvf5J5g#bfL?qsrs=DeGau}^9H_N$@;O4Y2js-AiEy>4k=;Y*gR_;;x5s2=>Q)VQ8c|4`;AbIy;`Y}^J6DeQTA+Z~}3T;xKA=x44!Hu-n&of3{h=jxT5u4hW?xfeNaE-{>Wg>BZrwteJK~f&sa~dKiB7sS6Qcs`Pxuo0#ds%_Pk}d}mB+TH(_q;0N9|+y&o{iWcdOSeQJGDdUG?!>%jnsi{SIvzn^n5)_TAM{TkTu<+dafo%_1-X!ygCWg@6+_X89Os)a7uFIU2}t8_p2Y$^)t)nj%aUCyhSnwnTx(XHFp)_xU@Uw*OSUTFOO{$PPB{MVp_FP#vYvw6!btdedwdf2J~WaB-nppi!e?!J1~df&TQNq?5wZnm^5}pOGI-dcftp2wfhUPS_KYznH!9@F|fP!{m$9*T~Y`?nHEc)4?wt>>XNG%_}YH?3U9_aO9m%EKmo6k|6~Oqr6h)Hig@u3Em5j+)^MZs#1`}6oMvka=kk6%!2~NkiJHb<@0>jgKM3UjrF@n!c7Sivm8ZZ+-}2{8)Wt!7frJPSym%H2B#*ti`Zn3!l0Pr#%Bd|_#!=e%ADxtsM-!jSMA%#;%tJ(4#9d(Ad&3)VBH(frLXj=VTh5ev28)H}o!3c07LQbJLsH|&nm4<t5q|YyxW)@|NrKk7Md1ivx-3=`MhA@=r_9;RF1`F+`yprk`hA~Y{|5`hVyJB}I()97f{P9OJ&r!^2xI%ROUzi6m*uFgl?uPZ_OgJs$Lzo;^9cA<@6~>kA5%fyd158=xV<A|saD!!wak%C^lhHhG3pu*nVa~vHeCfzsV9Leg1v{rTg+uce=rxUe$h~WX~+&=Q>1*m?7_|vpmYj2E3Asn#1_l9CQETotAwy-@1ThQc+uKw@bFR*v^O$q0I3KDJGY7xhtL>f+-s)%j{wuSTSR(Z5dqdU2vb?RrTqRdJ8LRzudF~l3t1M|qiU}<l;w}ohKh0|tfkqarKi0^X)Hp;D)~VfE+rsO4>D6C;G~^FGvvgl?aFb)XutPBfQh+si9FEqR|675_J9jljM`ER5;s5FnL}nMo>&>C+FOPpzL#MD`!uxfy=k(uKO<74k&oKpZs`Ph1}WoJ+n0=6<#k66c_dhv)^th?N3c01KhW>^5mrZP1`MI4#jVkjCYk6;LOiFEjefwU(8O!SWV1y@m35>bt3V}_C6Sfj2^9tq@L4JH09j4|8}(J84R3!ooe(7kIIBOT(E6bSpg+4OYFd>^E*CscsP@*&(3?TRpG3f=Bs<UhGvBRW^%5yCq_sR<lX*z%=kJ3q<pP)sv)M4#>K*e<cZ_MG$kAsLc~#b6s?tZR3Kz>*5%dir0IZ|^v^ZdnnGyk38tU__Ei0NY+zRdVJys}3zx)=@+>`oD?MjZ4@foqvjOY?~q+~HkMIC?-3<#DZ4VxoPaJU^78OG$=XcvC#`%IApM@4DIN$!OCXl!*gMQZq-&{JS?-)@jBCS;R4tnQ)dcQOVPK^3qlz|Aam@<RONY)$cI0#_M2z%l?D$fb(F9e&iB+OB2euCAdfE|<o+iZJXtSXK0h0V46o*t|5f2MJQVG-hlz8|?Kty1gfb;4{RX%<G+sJY_}NRw)GlCfz2mUdLJEyCOz=h9U68<@42*xH^_yZ1e8darJ-p)H=z+)}O_wWAv|k7j+(>vv(<C9KLTir`qe2lp`IF=y$36O_|4f-iOlg_%sOovr|1dnKdGY>DB>RDcbH`-Jk8z^-Z<xnt+OxeEY8wrwUYU##Pw~WEQMXx(gXT3MRB3k6-c~h#ajV)<$8wOY8PWQKk*aMM*kjDFJq@izhI54!{<Z#{>=rbXPnHXcjQ-TU>{zQ_qz)ky1*9O=B3ZJ`~KMV1fXC0DAy-k672z;{3SO(N;D#lcL^?JbYgiVk(hnGy)Y7RLwU-Q6#!_^6y=nR2T?tuXbG6mc&+%ZrYe8H}`dYVMI0_^QcSguDyg{J$gxwm%Np=$t(-V0;IJh7B~4ST?5#PV-^VmR!Cq4Ors`6)3<ota=xYFKLswqqHLSmgPjh823K!fk}f0f9kDLmzVOW$<4@sYOP04s=B&zh`v`vUD7yY8>0>Kcup`#*p|7)lwWBseUZNXXvF}{JJ9wL-XEhNl44zJ3>!T`gW1}hAH}LwoM3*ZJZLxpbsc={(3fJggPraU=7xn*t?12W>B;FQlMIx-F7>Ic-y)*`h3TELpzqR)%2*qAFYOkv`EJa#Bp3|SY$-j~5MeAtvU;WRN;Pvuw;@CvP3W}m3yS=#7wbjb9Os%ff%H`jetKs6hXNN;DtZtf5>F0gz&i9TubH{wWK$7?7?YZ=vwQp>(zB-?rtuqIo7w1!Fjkjw(lKDI>H{<Ro)4zgVU1d7M^nuX-{%gX1AnU*oDf`kYGO7sifzJCLygBF~__&wT!S^Z{1pjyF)B5nl91J;DDId`MF@c?Ly5a*x2hfTGj)lW_4PeOh0ueEIf1Azbf>+BOd_k^Y7MpQmo7iGBSvW+5yF!(h$i9dG)PX@n;I~*hUj9PDxM%{6uB>!>z7+v;FaQ)7C=?2X5qU6{BvF>7{R=bL3kBjycq7_Y%+zc$EOn)MAM-$&0z4Gm6wZ^|vX&4u`zydOg<z0fN)2;!LUxQ2<q5HFdI*SRh>kEd%Cf{XzA+h#Rr_#<iWs53xXJg|B!-%yiwu5pPyOm}!=wtoCVQ?a^;G7--(HJKSQayIJEK1A&aN+DD8`^|uqw-=t9(P?vaftfFXJd8)s|9)sI0>FF7LwV^0tXPHJ;Jfx`Q<Z+Hwaj@JuNgU>)`nc9q0`NW8w${UTQ?;T)jc25qeK^})r<1g;CA_t8{F9ZDoY8W;X74f=V$e?*>Fcfc{;rJ8^)c{p7=IKc#iP;jcMs(b#b>I&sQk}d8y)(ZByE!{W>83pW-pM8#W(PjaNT_H5^?4!lGddMP4wj$+JU-~U@s}gbMpO~GCeT~M-X33V4uP>l(qd|NKp)92_;L|m1DX_?J^04Rm&>GRZbAZqw6&qOo8)#sYmt7z)CUB06fY1I&OoCp(`LPMqrkr7!H|C++XYJS>2Ld$?P-r|HCNGYHSGCZ&CQZ`FQ3T4zIEW4QZig(?WQpHEITk2=racZ%I-3OK6_|#6fdSc@bu2bX<OQa2*>R%ZoQ^l{Bo}T1WavsnyeWNgkOEM7w(URy#C0!KBQ`TmT_xuH!w*0V?FAgqFeRFVUlm8MyLcolB|uDSM+&C@WV<?xEt}177lqOyL8&Hd3NtY<v)M+^fSDN?%`D234S7x)arTV`KLc~#<FsRwm_v?wOd6{!TnLi{q;ht>CW)s!%XhC_SLt<pC9QGZPaaFW?*R`>7f9+nGz!A;`N*vCJ?*5$-sB=V^H4k?)E|9bgY-w^Kr*a;wzU~p`yMPo+K1byHK|n?X?=1<90e8xjfhX7;QomBb`&#h?b6|DVZt*oiidiaQ<!Gb%S@O~7J%x6y%&U<&Q@rE#ToaLKdp$E;e=Wt*Ci3sV?}!afX3rDT^zF8yY{}tyil_x20k{Cx$_ih-foyWBemsUKn>9ygM*^+-$a*<Tb`WKL?XOneGdFL3Ll{vyG+E?Gvt!@+&_B<tpgB(HD%M+Ee)ZD-Ub8FjvKgcQJ-IWR4H@uZk-FY^(OV{IPp`Hlke-oM<s-Jlg2E*a0C2w%6D^X4k}Bl5(scSFcJRnwCH(zMP|psBJiBWQ{y|jllE>+Qa9XgH)Vr9L3T#cp?BbKts&AP4oANNyR*SJ`_Js#+}u=KIvsITJyn}?Y-+e-<mX`Wfv^_FCaDisDJ@ma17v7yca5`txOZ7?qjy4rFzo8i-=SZXpjiHBLHHPLs7DaG@BND?o3KRJdw-f)in&E)2sGceXrG`5t!xi1){Me?;KxoiO3!4w;<1lE>%f|i;JRjVPVE<^^++o@{j-h-9jO*TwX%f}?Qvj<a<3(BP;OwlmP#+JhE!1=iKcGrTCpzkuK;z2(i2?yFcQQCzq-4~n;_D*l|GKG)k&R*h)Q@D)a^@KKPB~|v($*pCM)W|-}tMq-j#@X!C*V4UI0$&r3XMo&51>NDrwDuX2Ak{eHjA}5zngqdmD)k@TGkurp&Z;ILSZveaQJsZucWvfq~h$#EBtx^dm${)%I}J28Q5=n@mRqxuLh=xR^pP9rhTBZ*ClcwahTL^2!_uPbGM<)Rk75EhobMURkA8t%3Zf`aHXUO-Jz?louK>#cYsRi77CXasvRV#)35uwTrTO7~?D=Bg&wpo9&UfH+w5Ke|V%WNSiKb3ue)?4rpl%T6adQBWcjBJT7&BZIUe(58&fUwNx1NKqDOSV@YIno+XBAtq=V<9o0CL?^|Sb1M$h*wGrpj@Zg}z|2^H7)V@TRQ9BbI<Ve~n*@L33^UElBgRVx|F`~<$>s2Fq<5d7>Q2LGM*?VEF?((AHC|8W>6;yX@RFs0{7q>n24l86clL3t;GSg?{Fr;kmP*tZY8Hb4UGYZ+>g2E(^C8SH0fFG^-#M@NzH)vV)=%jrDLWgrCC1EJ*5(6YKonAA>CwwCb`!GeEulFhFqzabY3!m-nm(GH*o)<km@B_rRTA4IG&vI@O1dhdV`x%)F^hWz!W1*H{FSTNu#vA8=Q0IVb1<kAnd~Wt>iDyuUqZJ#L?4s<urg6rf0{OZAn3T-tC%ostV>)<fySC2%z}N!cOBE+4%QaKLJ>|QI#{vr8plmK{R=v<R8ynC=4$7lJ#2y!fc6y{)Hw><z1FPt39;=JTzA0-z+{mIYeMurz9W-C$_)ZRB9bL)50wygqIuu;*1zxTbgGC_m;nDv<V1e;EUM#|qiVwet$l!4!iP7iC4d`xc1+Zb{0D`g7T-%i%GRUVzFb+S_{V&kM8wLSjCBOuw@zwDF^Utd4skA|`Me`8FWSUEj2O|9~Rz*^~my$IyJ7)+Y5Y<zUj$$)wurhWmLLim>N%=7<AT~C)bA2*-XC{zNiQv?Qx3mkcRRSPadYHnP*^3Dg_XEHj733fu7q83fja3-HY#{NIWn32Ayf&;MI>sZy&9mN0!8ID=J=#u>1NWoF>Z@zdht0^1i-70s(Z9L1cLrL_nzIDa?DbQ`>5)SaqJzsbp|;RRO8Ayo{=?8lg;LomGQZlV>mfJ-S2xEVgWYF>b=>&W%w5UfU(kWBR#)I{8z^1Fbz=VJ%h?bJzH8x63NS>E2qCw51k_6ptXg6bOEpnynogw#e~e_}u{P6OJWWkMuBH4H&Gl~>q(W7~=G<H8VW<r^WLmn>Kv0O}^e!cq3VVDq%tL0L(Up-w<KB1V{x$}g7>sI`10K}FL`E&<GePcb{4dgqgkWQXn7$|WffW(BeLjTb_SULIIQw>!@tmQRm3M<)>84)B9hgvrE7T4Lr=703IfXv~N}{|gP%Hesf+7n<zZRMM$?=+(&Pi*v@Ih;*N$8k}5fCQ#?jsI|9*jXuf_kE(esO9&x%RQcWEY^s>`r!N)ywel->!&D3`D_1R2PUX4Dy@3P#M(ZZjy=#{Sr2TLdX3Q-dF}W{bbB)()sLxvJI^-kg)>-aVzF@;?J(SA|Zg2YC+{40tbv^BTdC4!kEtcQY{R09H|5`O|hc99>Qll#M8kl4B0m`A<`s|t5v+kY9|83x!pSngdj(l1jqbUp`^wyp%c`17TSIR0rNO)yMyB~*;4fl?`|_XOR43tb~5251;gGiPg(>QgfWbt_WnjSJw}<En*Yx*YJb{b1>TC+yj~|_YoX#4yU#;yy#g@4rkT_Q35c|7SKko*bYk^?ScYki8Mq$QuqXh%dcmK8s~`?@0X_Wm!$zg;Cl!vHvg@iJ;3J>-bB}4TMgwTtcajq~`rNZ-*jQMu)k8~UBs{uiHGY^i&K9xjt+HQvi<g??pOR#}zWkq)LmcvMEFv>2HTFNH&>fewZtXr&3PSOSAy^rO0HZ^Ow!@NaVJM*~@OMIc)Z^S<D@+VX&#RB1$;FVp6<0nZpe@nHr}&@sy%R>^A}`7rKj>Ivp{KDLabp|!FS^|94Kvsvz?&28QHw9X%m|ORiAMd+k2JQJ_RPaV=tT+PtSahBkY@BRqt~LAXHSsl@mNA5*oKhL&k7p<?gc+=+5}CsZCRB(wb0m}RPgghOXG8(TQ`1$?t|3v&<G%D_Ey8PW<fkQDz<lY{#Yl(V>0XQI`N|sEC(meHKte)rdgr-<f@NYDRK4sd0PO4=_S?to;XJBtUg*_I4r=m0DzwhiPBUbQ{@8k?-Y~m)MQ*6u!x_^>+f_hnCdx1A-e66tOLXeM27CH=uK^paM!DaB;rJ|1qYZUWFB?>b;A$?oLsOtIjrdxThb#}S2H8m>ZZwxkQN0$f{!t-R69Z#uPDUl_9!wie=%T@X^IoaKz7^r2Bu_hPbq7UUN1Xabjdyq=j&jq@j^{fmq(Ei2@}lcyG7n<3tU5;`1kxaUTb_a<*4vNg+>ZtD_%}cA}%$JvMwuEUZi7>G_@^aPNWa`FUhj1BC34Ydu$?TZzr6kU26m#*xjJutF`&SK}<p`d)~jz;9Wvx91;Wru1a*dqEvol^@0#CMuMN7hy>iq4iWQpS6M7A<(T2hDC;~bHAo<Hhoh|IFjQV)FZc_U_4o3x&sIX(Du~&ZOUD)inn4e!mMp?$TOV7bN4VE0a8GO~hahQtZLM(I9rX#Ob2Zt@>hTZmF5)GG0|pBn{W{VCJQM%BCYF{!21*uMkf7W%wu-<iDAod9ExE(<ZlFEyOZi(@puhoeo&fR2E_6j90SpemfniYi|4=z$DMslJ)v+{*DW^;Ud9wp^LNI^743G>W<U{pCw=V60P)TwFW@xWIg1;SI<5;)d9=#Jx?dlryq{rsb)ss6PK%X$TQzgeUNDfz$!ySQ#D~4Fuv>GyU*7~3-=Ij%qCIom#Gc<3U6VIXpB%r}XPf+4kIV#1@#1LKFy%+SlQi1^WD~i#$u26XN^NWR&C*6LOu*UE(EPm-%%3hx=hq2z}X(_*1qZ}@{Buz$bzowXiui-<2TgtVYLgfJpU;Q)S9x)Q50QOh~zeJVf_CP<71t?iOGCJcgIzjnjD)|+)5}G~g3#(4mn6_!5i842Jm?~Lvb##$aU}8Z2^~W<ETXRjc$$3$}@Oyb+k+<SoRWt~Pu~pF%7ZyrQcql7&X4I$UXHL|ARmK9TG810`u}p#lDiYfKA1Is>Lkf@Dk1PQi*Zs@ktsi4}*P+D>*L<zsH_4;W@@d2EtS3iZuyvuH0}3c1oQw#u^UTiqfYhur_zhhEoF*kplJs%u8?9T-?T*iPEBM&Po2C73Wi?|9@RA1efW-rcP2Iy-(Bqo9n(fPK6mu;9dLAK#v108Jo;ywq)-~{u`vPzj$#=Si3uOp-&&D8%SIDYhEn=m4s!W_f+9J^G*9=T9Z1p4^Xx+>W>{;3pl@w2Gy<j}^r{{&m8q(%*juWUw7S{=015!Q|8z&<(J^p<S>u@j!W1xC%f&AJpW~)p8bAUNOJm4UAPj~ej^>Su0S4PpYZwQO}Wq?KMG|<KXL7bHtytj4yMg-jZQCLdV@wyBPHJJl{hjEry-geay3b-OtmD(ZAvWlOm8vBr5&y(`nT&4)2;Tyr%xtKWcUR2B~vZ*&d8XgKDsG5;ByZtq<PiEYZWQ!uD0(@Blit7+6*-vEA6+aL+B7m1%K_rPB;6L?oA8=E)z;3Zk9C+3Y`E%BhGi5$U9o^WuJE@)G@)&$HM$pM+ziRbK29ja&DBs0@t+*(v0-lB|=ot3fv%UU+)kDB^1#q{;!|x5<;Iu>dQ-D_38ed9>4?v_}BE%LMuyU&>_gm~1O&xbBxUIr2%05L400fQ_XtE$#c$efc1Go$(?hnp<ms$kQr@ElfG24qIP$DT(?~Ty%*)tI9k~vHb^rzVw<a4g}bmTAIYA4^E^&9R{mq`$FV}&v)6m4>kc5SctzUuJk;Cu&rXO8)b<w6jm-5OKYbd|PLSJ0LNb^Nt&9d);GCcAaIc9}IgPX2+?nlmcqV09)}AYf)3(X6%qqfY5<ED5uXcUPFaWYc`n3?d=JPCjiSiNpCQTgmJN^+#{C13tS<i5;h^X^jzMw^Tl&1&`6lOO+znsF8<xD|GNYyKZ%9ntR?v*-@pfVe#7DL~t8bORSFvWQjLmQv@&So@{-GZ~yQs?>GC6@CehlGwpu>snsB6tQyks(%B(z5v8$#n=As@a;J{7z#~Pf^Lflvc|g9F+5*F3HaUF}aNzreNQJl&){0l(696Cq8cePYwPznxC}SJ}riACwj-BK*sPfd)=<2^P6!ivsiAY=NXy@F&94{(+3a99dEKR&e(VP1ML!JngEauo*(#S}hs;+^3lYqq7<XM^J4!oMgIC@Wcn+v$Hg%^R)1_>(&1)&fde^PIcmY}{_>FN<@5;hER0(x7$%I^oy&L(i$SR!)LRV-N|aSPB8un5flqDq2EZoPU}(2<w5z)^kaPNsi5Fq4>1cw+ZQ&@vYo$mD9<A#M}XN6<_QJS`Ixs|JNf6iry_d!wftkq>@>W&Cfh&Fjqf*W+Bx<$hiRHlT~ovCtb?`{7TILp{!3iP06sA;s{(%L>R<xOxVU@Yx*^%GGu!@Bki?D|at7@+2W!>yKy5%I~zasDIa#Az`lGfS786VHTA|nov93f!_(C{Dz%)xHrJh$3gmX`OgP`9C=_e6R9Rtla3DUJirU|Ut~s{f#hII8fVg$K=@E&Wchm@@3rd1FRWN{F)Jl8YC#^T!G^XhM4C;D3FED#3|)u$^6vS<{c_Kx;jcJ!VlN1IbF6ZkBGt1<elURYKvjt(?=o?ns6gvDl<U@QQN)%sZJ6iGA*~f!v{MJl_eum3@}Ef`KVPgZgyF*j(rl(s?a2mMa;}r_Skv_-OTz2Paj?+zkP;k8x^zl?ySUfXC7nP!EEg&T5yP|0U=jrpxB0HRZSm=I6q%?N^P>PI10jUZJ4T=N`uY3WQp_x9%K(goM;a7f5pmpOE^1q<1mZljl6L@yjeWo-+#S#lRzS-G4t7&c^9X*$+>7kwz<cZp{QLOx8<8Y((r=S~JX%5j_I+!IyWnik?y&lo_X%Q+YUMtm@)EIZ!;$>mi)S{1q0Pb8E&4!iL>NH0&*scgjp<A3=&M->mYR9*`?Ga@v+z~8_dV$PG*d2OC18BK2iJMJO6+jR7EOk!E+qsNr(+u+ReZ(MAOR$=OA>1eU?ftZOfd+(3Aj3DcrVe{sBuVz$mEdH0Xi{!;86;0eW~ZdQ=*m9VC;w(<hq`nABk*>=ZoXIsE$pUgO#_kInn(|ayq<>r-UT{g=Pm3uCQ{qCZVbU0=JImZ;7Qx;N+v7ddhJ^%YES1qQB9WHC_{@<=AZ@D&;LK26%LQ?R3Rh2cU@<)7BX%VI(+#`v$A4@Q(_ztV|fAI{tz5_vk5iB*5o5aaQ8_p$QJMb&W{47pG+rkLl)*)#2NgI+c(Or<%W9_|DNs`&W>u#r;a@hU@!n>81?idCdBU58*re0YGW4anFo5X*h;WxV2%Et{0Zb=3o)^?S-Z904eXk`lyDro~aiQ_IDw7?05!hDt67WsMtYmNqDnkGoEh5i>aUl?|K$B57M{Kkit-y_tIotm{(DEM#H?Q%+=^&;zUF)EuMB-GMHRkK5H$hGXSMr4qMMs-hvcvJIfC8W1Np+9=0UM;8=(-(^oH?YJHZ=%eS5%YwZuGuHw3qT8_MV{-TLkg9jz4wK-@WcCmo3hV63J>lqCmMY5oJZq2{Qx*3lJs?fUvewUo^qJ;m^lq3=Tdpw7v1RSi@D-+66oa6EgW&~%&wYt?O%nb$tEss6gq)b&`Sx!Xj26f-f3QU0x2ssAePHqFen>$sdaJvAU4&}p=QhTpd&mbtG2End{@Z=~ffb6{MN(nx7QOg~02ImHToFLf=`AxsrNOT3i>2>YQMX(#`GK1%3xbz-7v!@%-Z{xP)Qr1jET-<uZciEHH0_w-4u9MBStZxJo?D!rBBoO+*h>Ka_4_#T`zhLH>j;FX~Z0CK3Z~`Nm;wd%E-F`Bcye@rzFd=edBojMg2^#~Et0I0woiR2GmpV*f{P2K<P#`82{ws08&mRxMqRH)hx#*U3QL#eicI-rr(9i@=2$HLM2g2~_{`<pr(95}-u}C9l)NF0)uxc76gl#)qO(e$>A!j)}Vj!0K8%=Q}AR^Or<*ZPI^dV{v1Azcmy`Go~>m&QF3x#BI9^7Jcv(yJyv?mF<q-m*F*&J{;y<)i^>;l<3*K7UClo;g;{*(^o+QhFml<2zxspenvc+u)@;)}nHYn^6Jg9(g1H&K0{wxJA+J%3ZgKI%PUjpq^3(ge6*X>mYx2b#nxH5C2<3*F${o}d-!AWfJWl2~_rQv<!MI4Z60`Gzd%pCZyl6o=SVVj$FT2TP`>N!CRSuVe_afWG$U$cgV^4LySSwxq|1I5Y*9VW!!kf{FJbVxO7`J>GwDKeifquyZ4KWfn88tT*Y?)g<RaEJcxyZUA7)uotQathdu@vwK^?lWJpE4*(k+O4PYgd&}ZV^>f8yCl70dIOSC5i6mi`eI4Ii?WN4RT`Y|0V=nR%ilB)2*xZbohc~oX=Vk$qOA^1cKZQvNQzxF2wR((%o@6Xr=?=hJ;#aZi4mv2ydRKvFq++P)&YE@YIY{^PsJSvxh(@P|<agI|c~+{|o;Ja%!IY{D6^@HtOJ5T!{GvTF_aTcKqv4uzd8fhc0B78U<S%~71v{%CP#uMh6v9pd`tFM#<89*~`Qu1v|8jMQmQOIcv1tkqS}(o~gqxVzU=3#}4*A<!lgoQukkT@ljn~y^sHrZkR#*##lNoWmu`7VE_?#swm$<roU-@)n-PkqnrfS7SZ7b8f(7j0iw~=q?o~gLCEg_VGH*SsT?toPqR3it8rlu2Uo~iY<(9YvP*Bf0rptQLRHigWY#rih+&`J#zluMc@A#9*+5Tx)Q{@F!Oe)JMsfih>Z#8$)APtluIK%oW2-SsQ#a>F73f707Sz*?_`@B<`xmgo*qgU1?_vmg?oL{MM~1waFf8xV68R?vqmjNz3j?<c9~Z|eU=Xk-fLYKM?MOfx}_2b@j0s(68+Bw@_15?oH3cOd2g3_{s@UbS;fH1U{k^6>C5%KGtQSvh~>6qM9s&ri!^y|SF2Z;tg*^0=XUj?3_JD8x`{l588Fs0r_yO?=4=a5^FIzKUjKDwrXb)%7b3bE%-IkJR)O#qv!OWn$qWi67hFir6GAHdZ#;d}poVJx<X(F=IzX3rh8lTNfp!9Mo?FYi9(c6V}HzTxkiewe<61$WkKcZm9llz=_f$@FiI6_9C`Qkc7YH_-cE#CfuK^5#kTLC|ym#-cRSftodp<wK%B+RQ#pNa)~wQO;656=ed^&A|n?vk&sWx-pG>dk4fE|d4`c3(WEzuPn(=7lZm%BlyzFXC_aoZtUz9_cma4Vqhtx=;nwF;Gd2a+L0fL<cT`+rG8+474zIGz5F%s-<4`vPXf}5&Pzt%;krc@itcK~ts>_N=Nq5B50p`aIv_Of?{}n9F71++1*r3<4b9vZU!pTCX{Dv;D7?PyHbt$-^i@3IB!%<=+oQ4Mq$q#US;Ee>gD9x%4&7XI3OO<w4x**80#h9mw6~HsPZa0k$$rcpQ*SzvG9Bu#?o0|<bV#?_mTN+Oi(CJ5uz6nnoz$BEYtWoh(Nk(S^^;&M@P+ZxkLGF=v_UN)H!4-Q<?x5uSW!LHR2NLr`VZ3hfiJTZopRD*b+2$N|0#M0FW%vmr^KH67SaR*Bn}4V-Vs<7ED2;h1IyHE8B!(rmoMcRF0z2A<VY_|XlxeHDFJ|jtaXHm9cG_$#rjz!@o5dtiFCsZ0tG-29$Z~=#f2?Ttrx#VSo3hcznnXW={c&54RDPiXB`}}@2U=1o2)FgvC~pRC^_!#c5%^TOw0AzNI$)amEV7Q2O}_CeXA(qJJE^2dyvTwwlpv8OwTB|zlW10`dkDY2=1)VpSz6Ek`So8k5IK!~lq6d@;Ab(Umk|nI&E6fc3BS?>{99<I+{Ka`cZhfD*jTWU0~JRDFe9cBRs<p9lK>Ouo{Tl7a7P<p9fY&8{l~oCuq5=@#*+b}UO>>52QQKk8<QVq2P+%s_<J$tH9T?8td0-Fo*NGLUxr_!0e-3^`9Y1qGJ(rX5IvQV)bJ)#Zy(8~z~HErST!)CwBs>)P>@yJ*^Gj#V7Penk`u!5kJ2)3B7Pr7f`}wrNg2tCYmf+S<7?eu!9zeda!C5coLOSP@KkMgNp7b~4V{THW;dCAa4TF3{_c$B0jR0up^|Xf&QM7Y2+ZltjN^X=0Mm<2+w{JMd5N$P+(vHV##IoeY}JX|@vt6UN=^Ao^74PyD4>R;t~B1uzQ*M|bDY|!T#g_LYhT;`8pe3J;B*o_vIe8dpm!HI4cth9v1IXrjOV3am}Y~vWRd@E2aiFRtL}9{vqes!H1-aO9(W)BozPiT1|hDn-*3_yo3Yrrs#w>j+<Wfr4wyZtm3v$%HwmYQ$NSDTSVTL6mhqkk{bd4b={baOFrxTeYJa25>p!^OYP7481Y|Q9W(|IjrPTU8I7-fQziJ6cwdq9?a>G5>K5di({vtkN4ldeW(5Ki7=fT~hV1-CFqLpwMubYbaohHCCc^ND;MRM$iwY@Kh0^I^YYrFw}ZU7n<ZY#btB9k7f`MZeUtMzTQS-}=&V_lb?L)}m9S;eSwtF7#)O6}BimWFSVuI$!wUl9*S1V!;CXdWAi_E}-0{8HwIm>I=cnggiFkbsm(Fw*R%6TW~$1I$D75?6Q|=SMdV-Rn*O#1hAsMm2g>6&2u&s~I3ec1z=`-^}H*1>7}FK$@-H^5xB}@4}5X0~#!05C6+4o18T>P8xpN#DfiLNa^7A)M-%fO<XBbXH5BF$hxo?VS&|qhCRrd-&=!_C>U<t;>kDL<q7tl9BA00KtY5D{yhnIYmf%pFPgjrNxYifJv(sC-53@}nEQ=25hXb5LLH-y8Q~#$H=Q#C{GC$22WI459PAx^2(oKp$R_so1Y?010ZD*Lhq3kLu^3$3@g%!@F3=<L;ZI!ro5SowIWP5D2q^~D2F61FMTne@C;b%Ro+lgJBdC{>G0HkQs20GEHktHddYv&hL5K&p9W2ro_T4wnT)Iq{9obtCvJJ+H<GNu>3nh7VP-@TkX~LM-RbW4e7R7yKl(Evcwx`=g+p5Yx76ODlXX@FSsm?#fM?SysKqHZa33`l3h1;BWWy+O!4GHdlHu}6V>qYZrM8+!AJA*D54H)3a=SL%E$HILdGQ_l`RP@xP2CR2<e;Q4P_<@*015lDyCaw#drI*R*ixl^OYM66+dd@EwX?5Zb*nCZGEC=!T0`8)oOKr0ftRroo1oA8>mtZaos$WCfSiX3|RNv%Q`k0U|KyATtS;nc13&}8C_I%qtvSzwy@tuvIKn5Ugh2aq(q!|-6>3!J(n%HEYn6hZL?7#`LO3Ef>TFmL1HGsDmE1gcO<)z87k9L6Rz^`%3MZb|lK^-qF)2g3+vAhN-`6B3cRJ+|7UaA5)ZNxP#JKSupNcg(dOhwUuG#<|8Po~X{hM@;OTM@GHlX0~$!Hn#r0GUvhsHK5g?N!Z6(898s8AP*2w;^><Jy1K&He1-<3|U1Rz_Mt@-ZHwdR*6UKh(en%HJ+sPp<-T^6h##bkcVOth}x<?ol9rDyu;OIeSObb?oIFv_Wy^VfU%f(MQLOtHO8Mf`AS1H54r(!XL_Q#R8A3m)`rkTG4L=RHq-)f*&705frN8U?Xh>pH-rgVeT*X242@rARscq{9878O6-rvHNCN@2w<^GSSB{S>j7$RhN|o>bR5RB*sixb5a;hi3!1Vx`kCEx-de9WKV$VCrlU}UkU-P18@~r6wODk?QrN{7O08-d%QIEGWX<-)WefP^@&m%9Ht#?w^db{U!tz}bly>>KE1*eN`SZst|QR=bwpmiK{{@m1mDPiDJkTMthL}1i-YJJV_vWiv_-;VHMzUvYA>UjeU00qrN!Lk`3lw&w+6M#|9E`o#q?UU1vLUk&rL;y83^kGBCuLu(5o?MoAiVxi-0h(uY4l7_yQs^)YBN+y?AOjkv#@YxWht|h*HO)~fO+Ye9DP>Be*)u*)3kVoEIQIa}0LlPVGZrkia=qFkV<$0HiCet<YVn|`;xBqZYZ|XbPqNwbrVUw>?vN@wv2MtYe$B?1Or-UXF})%Ey5fpUoX0f3yPL)Y31t`@7W#&SVb<_g8)9PG_7$C#3K~OViZx_}SdV9}nZ#nLbOT$f-82a4R@ri;i<E|oiJ7m|ebA^WjT%|?{*`E`f&vVPfx!e9FcdHzAP@pLKs?~!K*9zaAQnmmiwqVtDBx9O^J`92XSXyuH?uT8%ZR!m>M;&#6X2T>h@-c20aU0^0TDq03?M+k0>i*CK?KCY1BAm7W9UeN2oNSh{%pV)$nb-Juu{eV3jq%_o+7i>U0uho%slf@UAYn|!oeaJ>y%@umMJAFSar(sDeROZm;VLNUUu2v=!%RgSKKRQWoE+X@186Tp8WwMuEizpkWf^~a2hXBE*qUzyya^r5?Zy2>M|X4cI-X&d|u~i*}RR<JwlRn-rkg~^(}v3&DnGr8ECwY`)CrCw6NTATR&de`DJRWp&AnBNmH{veCqDwMa6D$iiCsl%7aAgtX%AvJJralWhHaX8!1uMppr@ZuWZ(JC}@|>x|cG%F-liH+@@GVzI=yrjQt5qE_uwAU@3<#N7*S!$K*D!Ici4bKeD1HT3s)TIz^u$<)_iRoU5uLJSuLETII1eD!bDp<0Gjyv;C@+%|Xt@pNUEq_33)Kx;(n$Xi&BAV|QB7G_i)*7C2nFK5ABuN_2t6MB<50mija&?^dZ)%;~W;O*fFpvRGxO<9cV5gNjN!I);5H&uVJSEF(Od%dW}eq`yPyyWfz@ZIe39W0jSvtVBb3JS=79zTVQ4j%Ve1!U7eQhVHIc6#b!L5fLC}5(0-IfdmbSvH*aD8Z}xJ5l~Pl9*lz-6-EPyp+I3m9?xnl7Knud69@na3I+%aKsca`Tj~=b#J)?r)BGphk!)Dt;-N;f#&sK38|&}J5q_%g?{281`yodhtRLHbJ&n6TSu&`~a>fOx`Kh`hsu^;TaD4R9N+{-G(4JG}roTJ7GnpRer^9n=EX|c_#+FAbBc6ut_OZ6kXt2n|JeC!^++LM-8Qn4ovx#^4(t5hxW}Qk>w$!>~9y_BpW5XX6-y@q*D?!hjecE_dMJ1xP{JY^<xt@)#sPuNMwGwgw0HdJ*3=X4;!||9<RHMov=son{#uXJ7hL3|vL2)5C3WJ6~2nkRC#UKrb0UUyeMc6_E0Je}f|9x-;{<amtvH7tXJOa~hgD-<@!FMW1*iDfc%R3qpU_bu5AI5R}%-f6Dy_o`SEtRoX7BHCWJcikN?EIi{$>z~{sVWjGqX%_%bXr{kz3%ALG!P_?Py>REz3``Xcdh#xyrGWjV5jr)!v!Uvi8Zj>uXQf{y8V@M%E8-famYe1X^iB{6zCenS%_<tQv%OZxQ3Yb$pOqb@0plpYYMVf3aw~?KNYdE5!xkVCOK$V!!$;KtIS|IotmIkp11tn5Epg&rRRb{UX7oW#j5z-a|d`s6*u*<2g*CIGBrBwWw7UtS?d5bPC6+`$f^*dLa&UokY?;x6Z6{Mr)NTVXZ6|6d`P_zQc-4BnFi&Pg7<YVXTtj5v~FaKxALc7e&9mP8~mUrSCrX-#U&;8+kNnn3y3uG+KzQfuDuS;uGC)rac{l$nHA;3`dCu^LH)=EfNAWp)G9oMQ8JH*02+WPcN&5_i<G~j)VVNVSvuP2N3S59EZG%W9&YJ$09+Z5E0q!b-9K0~=&l|lE&6!q47w5J45TZ(W3`Z~hP}qT?)v-4a@6@5PvHqI^Q*dTnHu=V%ADVv2qRE9m#07g)89vYUu}&0^*Q?w-nV!L*QwTGWrff3V3>o$dC;%esEC`?x-#C*hdKQR2NgJnTC%6P;>{~Mk#g7A)$yPu6Q|9g?DHoFmlRUlEy~Gxi6$X4&~j+RfJ8j44P8Zulsf~k&e1)+D=}Wj*Enbz&C}kt9pJ`T&J>^uckcH~inU3h<3~@GMc?h#@+};lMJI&~n8nQNM&dnpDtlnF(fZ@qAhsXd@2NbwkDb=Du`rNZ_(y`R&<~&qa%6Ft{16``A0G9EAXka4jnI1uk`ee;4?JKDYbgkud^!GCJ~%ak_0=V2PssGY)PrVNPPm=t?g!F8S!mQXVJV}sMVd2a@lv&_&0xkv(|nESV!T1Yf;z3f^vr+5{Fk5zB@T;s^s=Nq7r&_+Mcx~1W@D$bh+?v70Ur#_BN*KlX8l4Fwxrwjz3v-{Dw7tNwN3IhryhH(>n~EJ-NB$3J<ZT>hq3NB$NLsZdkvw{Yk*aDY^_RzD@xSBO%0f&J6j+M2}~CU1KY~AgJJ77P4vt@C){!d?1h!+2dq^lAI{Av#W^Z%vb~rkP@NYh5uE!#%M^8#G4p&iq)=&UhTO`V)%{eRnb{1|Frm0YXv6=IUy-F3#hF4$fmVgla#hw>=Mo5A#<?wIoeW_SeToWjoN#j6lI92kU71H9x&(Rj&X>U!XsE~O$!No?m4I!VQbwb5MS449&fS?uO1+3bI2&TnMIgl7`f}8Sh#FE}0(K`h!$u#XRcBnojlT%5ai-ih<x8QF{(IHmW2U1rKHq@nRN}Q1d|@P;mz^mKD<?;`$yjv_()@p<_Ufu^BjgKkJ2z;`Np{e%BT3f%(x@YNL)lM2uLSs^$rE{M)4nIF5QkA}z+&w0D?9BMNL)eS@zWwm*dWF`zTCDttyx8vZ3}$jW3Slr9k)8Tr><j^>Ry1rH=r0q69}Olv<4$2d?adY+(qf=cZKPefN@R|QJs{nAw~ZYOjx#b?q_glqwxhVimGcZSXd26<>6m~5g-p@2oHuSAcf;jGsiAW>?Mc(7N7ihn;F4qYO$)QVMG!LpFdl}jvSy5Zd~0DACXUjKf;O%gFstCS(Cg>>#zNx#n~JXjdId+jV9YOv{9a$?vw|o30_nc+eCRrmOQk)e*BL**DEcJ2AsgC4AGja_`1uJy`FU8D*c%#QX~vW{TftzL+Y@Qsnq{IQM8$&gpW1QjvGW&ZkU&MRgt2oJW~ykMF&gdi#s#@h+6qQTCZ0*gQQKMxsH1k#v!Xs7>;hvt6u9_0NH3nUo4QZ`>I`-$L=3n-(lniW3Gx$qeM8<Ja~Y<LQC^eb`5;FO9_t*)j`PS`rHb7ED8#yK{_)m0nJMTx%+Yq`{f_w>DqYzl)^Moe3wmrQ}*R?kW<CWF!=@4B?~j#o+2)si#ok_6ETQCZ>0zTmr?1-B2Gb8wbc(khO)legcwMwrnCwjc{cu)n&;#;wLp||Xx9$^qa9YuI9M!z3DTMShQ2u;!IL@X*WXop<A|@)(1u6pRJHLA_;NZPIH~qjUndGAln~@zkcGxQqy?H=*LdUf)v$l`t&=<dZF?c9bdqjrMRNKt5Osx8(t04~N1MB3bJYInEX>FW$2wk6RxRPn_)<o4r{lbk7rsj6m7n44MbNXcfZpa?OD+MMJNj*a%9cpv;y*_H=rZ1e8oo^mkTCH{o~^eGvqQx?R#9&PXT;|sI>+XnAUV5l#(B=fRC#a}6_ELynhHYvrRbbMnn!X%=UJYn3}z&@z>*3l4amfPKZ&Mtaowv#5+rB0j@)$<81W3D>Z9nPurQ>Nzcy)5b@?1d<UVYHSaYeDo;!%M%6)9MqHivBEt*n;wsK)xYfki|n8q=bo-H%YcUw!))4fS=%Yz=}6hG4*bv$=2WOOioR#<#oJMB?A!_G??PL$`q3N3&^sbXhyN0njSPc{OP1*t`Y;0Vo(wk0yMAoj`o4QfLNcHY4qnxDaJNJbmUJU20%)6ZB9Zqq$UrKQG_1l@5vVU1KOhZhC7W67@4HaytpcWMbe;*ws1P3|@pJYwy#?>F*;986Eb&-PXECVC;2JT##}qtCubfIUBg_E9=^p<%?cO*{2(yFz2;cGWL=%yF>iAP*lKehoWdQD+Cb?^LD*&s}b+J!ow5bL9ht)g`2Uq*|ydtsqgBckC;;p_%df+Z#`d0$Bf+8YtO>Qx&>)Di;uhkBR-i{Uz{X0$?MPCLElVhJgb7SZ(2v!<Q@OXVl3>coF8Dlf36^!%xk^W5JDfWZSc{+Sy$b%@gvpR7iLln^Db*>UI=sD%~Y4XpEu<Tto%eU5mI-KR0TsMInn$IUTjF5-AQ?M!2+tPC~OtESzqKYeQ0*RrdO-uVZgeHUo|n7Ux2tEKGEex{-2t=R3OWt?jSB82WTSoo|#LUk(>0Q6lCmdN`l7*{bdJ-<CwEQ7hO)Cv8xm<O0~W$`lL&=^bruAHIG3FWEb3IR<t9tl|E`h8!5Dajm3B^yGDIMdo{!Qq8*=xLc+YqPn9t@|L>ugh%`)Yi1t~R+aNhqlrIOJ|$=_ON!Q1QlROaiH=4iGk+O(dtfu5jp`M;b3<L1@SOu^$Z7fjP`m$gU0Dq58{s_!nntsJc^NhqXQAO%1Df~evAck6;f5o1X6wQcip21#3hY3QPHdaP?MHr;nN_KHFo;{!D9Z<bv*wa?^MBsahG#T9x&uP5{HwhwkslNUT_ETe5^sSdX-i8sCm^v7bhFUL?mPa!ir;tz{X2@`&}f!AN;h8U=ViFriN~G~f!Ab01Qun^4w^`VQ1{km=bEs>WrqDqHN7Ko0@ijyjE5xqtrTrxUyMul9+74t8A}=Mc}-^Dzt+b30~*h4XrrsG2(|^}T7g`g$2b3ct3Mt?iE!E$7Ef@91&J>FRG&CzTKs;w_!sVzrohAqDbJZd)G@fcs{}Zk95V>XWi5endvg5T&u}k7lX7A9fj4x1!2T+?YaZB+!?j?{|2lur5*Bf4l)rqv0yP2)adA=OIoT)U;K`R>`}+=c>a{^coMkJe>m(6<HmqUzfb0VWJ3oHCE45_%rt0T;M{E;j6FGy5(!?w49G8X)yI}OgqM8((CT?Kwf=oEz0XO9N-E1<SyI`7TYX*)Jo0BOc*S_23$wJ~8i5{5mEGo%uzsULrbt#$!mq*MTfN=fLH&&iQTtV%y>zmEY$!kUTRe_n0Ogux4W}sr~wjc5z3Y`I&fJ)3@Dku0c`M?7~M&hx~<RI>|UYda;KYebn^UfhlQndPN$n`O?1aGB9Ac(8gn1jPg!&kOU$%xRd#nCE@whs4$_7dm>9yUTtMfpGH@#3oDekmpt``$OlXT#BJzIvx4%CmuOL*(!)J5{!#1S^`0uLpFBtH)u2$#55_+N;U`>#dO^@wgkGha3&!#tyldQtGJM{sG#jr%p(h1>VV~`UZ!MnZ#%bFl5uDbZ8NKKt5i8z5warU$$gaD{7Cs-LT?cG-`wO(Z%vo%GZO0N?W5XE54y#oFxX2aOgYKN3oXVDi*}aEIu^}PuAS&d?MB`gFqa02FROxkQp?|4iY`c6h&EA%sFedqS|9BArk@_?}1_pX<zJZz5&iz)Ex|&d>M~lp+hPU4{;iW()ir84?GGdLL>*0wRdK-g5h_^ZcY3I1c%+!=1%0EsE|s1o6~mtz$M*I(j+8i&TIQp(X{iAsa35Trn#zPD*N?pJpRAjFMJ^tbs*@O?LmqIgU@Tgj|FrKkgLTIeQk|Q`Ky1}5Hd3{t|RYzN8Fk_ViE$$7E5MrBFJXgf};3;p34#RY5nV`VQgfimP;NCBZ!R$dD+4wvnGsTUD%g(2oO+kMK^@eE*zSCr;%TC_10hXz(PIcJgv9}Z+sHw4)fN<EUw%WIeFVXBsec4dEK+jbO4~_Xa7S@Y_0(&Kf+$&Yvm1CuUf>o07@kT<pr|)sZ)j}{UpQac_s@AHXf|9g9gU9=_#74=hbYUu=>OZ5!mL6C0M95txnWnm3T>i1u;--eHb6t%@0<F0ds>r+8G4AtE3Pfzo5fIMpViaMB8-C-4b8YOm1gg!i5wXxh0V=uDT@W%rlI3q#~w{{+Wb_eazUjUj)}*M7MR*?lb|dHx@GXnYq;Nxe%$mRxe!IvaH!i_T*v4=MGm=qZKw06!`Ivtt-V^83Hm|+|QVQ^TnM=05Iv|Q=w@eQ6Sccv7;CS4jZwOs!Tb)6?kJcf&t~IDue^!nSQ>>a3#p&O9_X|y8vCCrD;nz(K^Ob9hP57cUgxs!&Lo#56V_j*dSXDRwjt{KUZW#F7kCe%peQz$>d22#%w7b!li`40Rw#tsWI_r^oC?OtR(0h^0V-99QK$DTe^bRT6iba7B2MGU=oqawwSOt5#*66tqvg=S@F=7QI&4<-zcDxLk^F-78xMTz!ZYKUkxV~ARNE5y3~{ofwBsLQ6~iEm_!k!P`!Rsx~yQ595uH)b!A0^<#<v6%h9XAz6c`7D5eqV@!?urGZHMO#k$SijC<*b`>OHi7KuImpG6y6U8QQVBKPdlM5Ki()XjiX<Y}VWR<UAp!}y6L>R7@Whxv^#j6OZy=>waO4%L*DmS=FneQ~!A7%Iz+aUoDU62Y+*Zt$fPrJwU{S@+oTjuw4d_T>f;suKh@V(?}h8g1v0VGSt>=~Z64+Vx5>Abxa~q)csYNd-vsE+ww(EMEfUEiGf_nO&K>yL=5`1_vd6hm9(o$yV2V(Mn&2%!Ej==c8uBSD)#biD!@zO%OO6YT3tts26qDQq4q=%x){{0;9IBMx!scVD>732wizmz#H<UOLn|8#Mn)wRKJ79^X%l#C-hW$-|qLs+7l!A%)KT<L^Q?F7k%XezghBB^*4StzjHqJSh)Em4ZwU0A)rF+27&vwiT`Y1M0g71=dlWM=oVp|>vfrWo1sl;P_-dOz@N5O>7I?F@13Fzt|HAzUk)ay5Bu24*$3tE>}1Y=?5S^;>QiiRVieTw3I+UWkRn5-4&Q8i24v$uu0$c8wp>RoK-58YqQ`s|+dgn~i3<-Of8Vo{q;3mV_-?~JqMgh5Qu6Qn5C6@;^F&jZLErD@StV!GHaHG!fT?SY_R<-pfdG(@oX*)A`%hyx9hl2<-JnMs*3AMyoP(Enfs~S?E~NXP?%vh_3`Ca)F5KMC$9et-v#D!b{g95k&%Rk^+k{dUIVnAXw-}GHMik%2ijv>bxUjO1w7n#2T+{-(JocV{p&dpFr-=_`?Kil5Lsw-W*Kj%Rbz|w$G848~=i+*d=k?Jqxg?<H6|BnKCJpcxxEZ3xFHCGG>g|3DX@6w$mD>R^V|9?@6|I+_lx!wENzF-pzCHK|y|oU-y1{k9;jVA>g^XE8j&QqaEWmfA3<ZxS5_0M)a+Pb1JW)HZh?sbrb~XGD4XnJcMW0$7I;;=ii)M*Ld}Ux+%o>E6X~$S9yvcW{)?HSmmh~VlfV5w*E}5`^>QMo1A&)$h#4P)fS3+tMdX}x|d3u;yB~JM!zxrAW_&df8ub83GAKF{<!+~CyfDnd}$%Q0cC^%O9;iw1h%0}5V@a5x*&Ako#Ro)DUp_lj3DwL6`I1a1GKG9Q+cXJ9$)iJjJTmiK%u7Gk`6%93v)f)X`ww_Wx7i<X2J_Mh(C+z{nCjdpx!G)Uydc`eWV&faW9z$+k9|d?U;i|&bW#R8Ig2f;+Kinv>OI^23nQp;JgzFsrLUP^3M6650guB?=^zPiL1iEP!0Vp)hC#Jtnqfqqw4zl_^X3MB3ZH69k8o{zdvrZ30n*eIMafYCB&fUrO`a8Xo;O%TgXMDIWnr62?{feyXvRUxD^NHQ_P}Mbun%p`kHN+8T@lbRSEcRXl1y%&VpO_~BM#<3%&ZjAgUE@$fK9JltmX@y}i{`Hf>J0<#uw$xk7%I)OdO>RCc_k$n)Cam;{s{Fd9(Hlj^ERh`)c!EtP?kw$Dpe;}O5e)$hES9p)wkzB0L5xBw=<9-d8};221#9PQ88!>C)bqtCE|2jBwhTH*Ze5GmqKpY6yzw|5vV!rZ90g-f;wAd`gaZI0;P+6uew|A-A`iSSjH2t1Ol$wIa{b<mGO$>5CsRT0hkGudYal(&_uiZ@Xj3MZ>9@BH)}QQ$P0_oD>520xw0M{I<5Huv5<Ee$XGY2TBdhGUQwYTb`Maw=mY^)MdFbFj4#}jOt)$1J2OXjWj&=~puQ;m(^2DL3o<S;N;#Oh!(ZIB1AsG*CPArV7l?v2gPiV*OxE)1JJ!n9Ya#TSH3AmZ0Hclro8*eVxlTE^wwULv&mO*qk>rTZczX=}^<>)mW}3RMz?cbTqw~jDokcMt#;2CLBciasVD#J|uCETxZbA=tXhKKgqAA#&rzm$AvMRFB#Efy3o1&;-2SVd$@4`))kbJKCcSn<4Z}4x`ri9lj5Wp%SrYU}a%d7c;6`EGBjJ6ZYkAzA`j7&9rC-b^=pt^I}Vm(QMf{Uoa$JSu-`uk<aq{y~5tY>9kqe{i{%gUbMWB9J|B5Y>HB1FxOe*J88Pa{1MEmKO;eVz2wEM~6}bP9_*W3KN5X`<r;3=uO$`r!ungC~sGT58n9D2V~#i(J&7l{&_alJemUH2HVFQ=jq}L-E-XyIMS<o5&ItlUWLBp>SosDPE40+gRROMm}o!K&mc6AmT`{(`jJ!xCGgeUcL#kAUk1MO!YrG*fY29&K-HMB7~g-*A56?55*x^!Vqwml5@E3>aOB8i9mRU-jsvxKzl!=`_ic?B;3R^>1Se1T#6+q#<2V=4=%bC1_rxslq%1-sG@23I^xfZVnGlp4gfBbIBA8pKy;FmS6a1Qiyd)s|3rof+%k`gPez)Ev|W#pw2=De;fLOD5rWalfWIF|>KCwK%=kmq5z~LkF&B1{lny4ohwnlTOk8}*f^olin$v>4ApYQC(S39s)~TCdnD#ZI+?xM`()7-jceuJR#XYYx8M%JfW(9~kH{UcrAJdxSk{E7;#bKyBXZsVNA8026CweMpv<kJfZW0E|`AWhi3F+7n)3Qn?kL#Pc=dByiJnccPUxtAntPPKYemM8w#AGYv#4f9Zii2-^-2Wfkt<1QqN4VZY45hmkT!TDPtCJ=v3yd>5C!;$=lO$cu5bYmNo-$uWJe7sndJKa(JB1h+R;*Fo!~*8An;}A2y$yH={aCzWVpo9HI5l*}E0Ekq!PuJt>MA!#cx@hHdFMDHKAWHC#2KD+Bl*;fGMfS@E`}CXpEmTd1?XTpV|)tVEQXZk%IbP)UfYwIAJ*O@mx(~i_~LnH^F!XLlj<>2KIh#G8ROE5#M=#3N_m_QsV3A{K%DN(tOgTOZTe_!B%jIr3jb1hS7g#Y$(4H@Z6k><mJxA|MplE?wN4^yIS4=~MTNFW4Q5mmP?m{H^k9_}*Gk>`;h@m6a+c$mJH=VQIF!=QncYysQ-Ji|h)@G&lu3*noJ@XGg-CzH?@j<&>)>Q;sp8-*B4T|xB7mc|NT3~+4MtEx!hv-67d!-P3}glgMxH(mlUKlr8g0m?`KlIBsZI`-5ZGhTS)I)d1{?5$^0|DO+aG2zfgoD@h!`CLPgm;0+fO2g?Z39cpvHfbhN1J|K1cdTx<pQVC<wGS#1gxmXcFaE4<**b8W)z}rg9NK)<(5{lGdSP!Td+Bsqw5dotO@ql*BHa3r!Y6qfA=d%|uVW&)li;%t1=4xnLUP`8bX2#kc-MfkwS9l;raHx0@&Q$ZQv#ifr&V(;KFB)I5>UGbb<>B@QmQu*$Lc=~EIrV2Df=z5_vL>yVFO>{QL?4p#TaTJ$n+jeUY9&!&+FJ<q2EH3n?^!gG7G7V;1p&RWLjfu?X|oxSCZqqff=D5!@jl2?hZM~h;OgAETNVb&4CTP4Uq(ZTZa<;9n1TLDP#OZ^M8nnYzaG?SLIu`-LhD-upYb0cRp|1wC9Ug$)4V)`hSM*JnbC@g$>F9ObC0KiMK{t!s1;%P7mt|3#da^gD`>@1d-!{oP_t(Nsj42Y`1VxZ_(5gbs`F+o{LU-%U5hB<m~1E)DVq1j>2t>BvQ`-(?Bnrd6b?-e7&R-I4}*-8Px^5cHPPE0o9Pt3W*{CB)HFP%9-4M11jY~H$-2V<pcD52FRPaWO@Iyk3fkjF4XcbZdjLFROn)Ky$X*q9dTqKmo7NKNdZv$^2z+r3!Bi)yE`ybyKn?|?u=oddF)C`M_aoiz)Gh*~W(e5ekNxGt4+^$!<(^CQ^74pPP&)0S#!DFIuWZ&jSuktUpL<y!fLfDaU95&6QLi9HJstehV&8$;pht*|+){$b8@9Zzg~Nj(KMS{7uNvX~n*Y5#D`9YI&4&psjKTXr+m@J1YN2y61PJ`~8?F@Tfk&f{(UJR{;maa|lrWlG%B|L6?9!x%$sc}i5<jl1tx6Ai5@@*9$x&7z$jPkbq<RwqS@e-OodqTlD^hZu!RxwgF(AxtE{yf9geFx+bU&%Ad!cL!7l34mw5ik}HPCUnq5I)Mqscrv6th!MD!jZw~r_A9Yrm$>hfYf}TV`U2d!QqNoM)^%+VJ_uT8C<-j<muz{$3^9Y0)`tf2Rr}4M_0RLRpAsrk!a-j&7EI~noYQHRHe5r0KyGX}YR9h!;~`0{o9C_)Jwv%?iy_1_S#ln|8D-(8R!Huads*LQYz^15zi+tpo>W9b&)MR~Y@72zF_y7CvG^}K)Q=Ui@rc7v(Avp!p}cWsHU&Q@h`BO#+gO$y*Q7Oa?h7})YLplK?an5utrSjPcK;Uo=j@;5;c+h#*eLWcXid1US<U<AgN@@iYK+kgHRIMz?Kk1ZOjM>vSi7%zBUJCzK!~`CS%Q3yvKSVtH*J&$t%RBQDDyJWPU37Z=ABv-ye$Wk>^+RT({i`4(d<?GBIHe|{4V~yQ5g=*m9Ml*^%7C~sU}CpS-^=Y%U||dDrfPN_tp_MGr2V*VHuvS=out4Y^nL|sA1z*;T@S@4HYq%vQw#;_P()6e{U|~F9ks7ATCyaciOA2j)5{~^<o9Pj9*E%24G&daBpgfvE|6yo*YGM=IZG|DmLOu&w{J2fgIbymoxLxb9vK}#xdnB1U?tW%7qHR_NJVSw8GjyadM6q`7iroh9!)Cqlw>!fPV=ZmF9)>-QxpcO&Ehe9LY@_;(%q}*IB!SIAZU!J~M~*#4&~}(E<x#;q5?EPhE(CZy?t4Z^sm6<(dvLjgya!0Y*eFjy3WsBym_&NRm3Eg5=4W>(XDBf(!QX=(N`_b!*JCX?o}C2HM9oiP;&I45rCvxz4lyElOMA?fHXTZ7fvKZnTq6Aac{kzS<-4){W*tlsXpgwZ)S{034)dLzx>2;nw5HHL)mXFK%Y*L01YmKL)3iXLInJc6aS`G?~a83iHI29*Ad`$S2wdn5@bAkrxMKtcLBIg4{K#sK5Xx!w0~8{T5renGZMr<_cf;x9ewo6X1FZPA?~ZtsG=p#qBIY*N)lpsC@TH%ocBMjL^pS8@p<6gqzMW9uM^>B!j<Fmz6Rm+S66>`qu{Fvw4Kjt>~0lEYg{zSjhAx3Y3F?hD(UqD4{FQuHo0&rC2t3|7ReC6lPWRx1BTjA1$Xy${FrO!JY*K94e#L&H7+0L&^ajca8=0y(SU<5i|P7sF33Q$+rCV%&!*#`0o}qqpF=)b_#WvwxZU=()OS~6E_Zo&6!vqWCm125{$gE#H0%e0(ee8dn74KYLCN4K8UM7WXG6bAD5lRl8(5)X9O#v^}Iz`vmT|89QZTtYvE;^5jjPjc{VV8roNs(dQx#&KoHqwoTbITJORAo&uF0~!f*ly16qi(YM(IsPj4x%k*o=Gm<E13QYH8=B9%Y^HZKH0{wBgD6|Iste2d%-JPul$tW7-~J4o(!$KADEp2yA<M90o@&1f&dckd-Mer!IzeyLLK%(yn3w41+4OoijI;B9`w1k#|JA{_LQdC)ulp)T2btBZtXE(s>=7S~628|<d!ucuvk49}7^9G9V!hbzBBJ$2Kp@MnUx22CjER<ug{d%tgbCPrbe4MjVgn`!sz&T`O0R{9+5o)YMu(n9pN`Jvtoo=oX)sSJ{MDTusW{R7!cbb{%HnF$IS2;RLErmFUw608)YozerNr-Jou4A*@hx+x2dQ=Sa=0hd*kUQDy`v1%mOsgwWE!z{n&P-ZktG!`dl-g?k0p`?0{Ls}>jZoslVJ`RF{QY6yLpWbaAxuc>hFGpDaX}`B?=}8R0;i}bSr)wVN0v{R}(3gI|lj*tO=<}U<QExXc4<0jyrBQSy@K+B5",558388),Enum.CompressionAlgorithm.Zstd)) local at=1
local box=Instance.new("Folder") box.Name="NYDTestModules" box.Parent=REAL:GetService("ServerStorage")
for _,q in ipairs({{"Airport",20230},{"Copter",47618},{"Guards",16821},{"Convoy",11461},{"Atlas",25206},{"Heist",44655},{"Showroom",20155},{"Yard",14136},{"Market",33938},{"Gang",35085},{"Perks",14514},{"Aurora",9288},{"Armour",7314},{"Liberty",24394},{"Story",19570},{"Motors",24388},{"Region",57655},{"Dynamics",27658},{"Geometry",149506},{"Coachwork",28461},{"CoachMesh",16032},{"Peds",52607},{"Venues",15809},{"Midtown",99820},{"Shell",10074},{"Wreck",5982},{"Scenery",12130},{"Traffic",89424},{"Mix",24138},{"Display",29408},{"Force",31563},{"Cops",25333},{"Teller",19676},{"Life",49895},{"Hustle",20460},{"Shine",7097},{"Villa",38090},{"Estate",114361},{"Radio",14955},{"Guns",39183},{"Boom",14919},{"Lamps",6068},{"Roll",6068},{"Posts",3230},{"Dents",13927},{"Lock",13270},{"Ride",23753},{"Boutique",45994},{"Arms",92446},{"Skies",14993},{"Motion",13684},{"Photo",22362},{"Opening",3838},{"Moments",5081},{"Water",5644},{"Prompts",10854},{"Radar",10349},{"CabinData",56666},{"Cabin",46200},{"Chase",50296},{"Rivals",3109},{"Career",67473},{"Phone",67502},{"Rise",10341},{"Works",39053},{"Auction",20758},{"RoomsData",44402},{"Rooms",3190}}) do local m=Instance.new("ModuleScript") m.Name=q[1] m.Source=all:sub(at,at+q[2]-1) at+=q[2] m.Parent=box MODS[q[1]]=function(game,script,req) return require(m)(game,script,req,typeof,_G,SRV,FIRE,FIREALL,TRIG,BIND,BRIDGE,invokes) end end end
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
guard("autoquality64",function()
assert(type(G.autoQualityStep)=="function"and type(G.autoQualityDriving)=="function","adaptive controller unavailable")
local function run(s,q,seconds,pattern,active)
local elapsed,changes,k=0,{},0
while elapsed<seconds do
k+=1 local dt=pattern[(k-1)%#pattern+1]
elapsed+=dt local n=G.autoQualityStep(s,q,active~=false,dt)
assert(n>=1 and n<=4 and math.abs(n-q)<=1,"jumped quality tier")
if n~=q then changes[#changes+1]={at=elapsed,q=n}q=n end
end
return q,changes
end
local function separated(changes)
for i=2,#changes do assert(changes[i].at-changes[i-1].at>=30-.001,"quality switched before 30 active seconds")end
end
local s={}local q,c=run(s,4,110,{1/28})
assert(q==1 and#c==3 and c[1].at>=14.9 and c[1].at<17,"sustained 28 FPS should descend one tier at a time")separated(c)
report("AUTOQUALITY64 weak",string.format("%.2f %.2f %.2f",c[1].at,c[2].at,c[3].at),"final",q)
for _,fps in ipairs({30,35,45,55})do
for _,initial in ipairs({1,3,4})do
local n,steps=run({},initial,100,{1/fps})assert(n==initial and#steps==0,"stable midrange changed quality "..fps)
end
end
q,c=run({},1,110,{1/60})assert(q==4 and#c==3 and c[1].at>=26.9 and c[1].at<29,"strong device rose too early or not at all")separated(c)
report("AUTOQUALITY64 strong",string.format("%.2f %.2f %.2f",c[1].at,c[2].at,c[3].at),"final",q)
q,c=run({},3,23,{.06,.01,.01,.01,.01})assert(q==2 and#c==1,"repeated hitches not detected")
local almost={}for i=1,50 do almost[i]=i%25==0 and .06 or .015 end
q,c=run({},2,80,almost)assert(q==2 and#c==0,"raised despite repeated slow frames")
local function window(s,q,dt)
local started=false
for _=1,math.ceil(12/dt)do
q=G.autoQualityStep(s,q,true,dt)
if s.frames>0 then started=true end
if started and s.frames==0 then return q end
end
error("fixture never completed a quality window")
end
s={}q=window(s,3,1/25)assert(q==3,"one bad window lowered")
q=window(s,q,1/30)assert(q==3 and s.streak==0,"stable window did not clear streak")
q=window(s,q,1/25)assert(q==3,"non-consecutive bad windows lowered")
q=window(s,q,1/25)assert(q==2,"consecutive bad windows did not lower")
s={}q=run(s,4,11,{1/25})assert(q==4)
q=G.autoQualityStep(s,q,true,8)assert(q==4 and not s.active,"suspended app interval became a bad sample")
q=run(s,q,10,{1/25})assert(q==4,"resume did not restart grace/hysteresis")
q=run(s,q,6,{1/25})assert(q==3,"sustained low retained after resume")
s={}q=run(s,3,11,{1/25})assert(q==3)
q=run(s,q,60,{1/15},false)assert(q==3 and not s.active,"manual/modal frames changed quality")
q=run(s,q,10,{1/25})assert(q==3,"menu samples carried into drive")
s={}q=run(s,4,11,{1/25})assert(q==4)
q=run(s,3,2,{1/25})assert(q==3,"external/manual tier change inherited old streak")
s={}q=run(s,4,8,{1/30})q=G.autoQualityStep(s,q,true,.50)q=run(s,q,36,{1/30})assert(q==4,"one lag frame lowered quality")
report("AUTOQUALITY64 deterministic","30–55 stable; slow windows; hitch; neutral; pause; manual; external tier; 30s hysteresis PASS")
local oldQuality,oldAuto,oldBudget,oldEnabled=G.quality,G.automatic,G.autoBudget,flow.enabled
flow.enabled=false G.automatic=true G.quality=4 flow.quality=4
player:SetAttribute("OnFoot",false)player:SetAttribute("NoCar",false)player:SetAttribute("InApartment",false)player:SetAttribute("InParking",false)player:SetAttribute("InStore",false)G.limbo=false
cameraMode=1 setMode()place({x=R.origin-640+13,y=0,z=1300,yaw=0})v.speed=0
local t=os.clock()while(G.opening or not G.career or not G.estate)and os.clock()-t<8 do wait_(.2)end
assert(G.autoQualityDriving(),"ordinary street view unavailable")
local function prime()
G.autoBudget={active=true,quality=4,grace=0,elapsed=5.98,frames=165,slow=0,trend=-1,streak=1,cooldown=0}
G.quality=4 flow.quality=4
end
local function blocked(name,open_,close_)
open_()assert(not G.autoQualityDriving(),name.." did not pause auto quality")
prime()render(.065)
assert(G.quality==4 and flow.quality==4 and not G.autoBudget.active,name.." changed graphics or retained stale samples")
close_()assert(G.autoQualityDriving(),name.." did not resume ordinary drive")
report("AUTOQUALITY64 pause",name)
end
blocked("manual",function()G.automatic=false end,function()G.automatic=true end)
blocked("phone",function()G.career.open()end,G.career.close)
blocked("radio",G.radio.toggle,G.radio.close)
blocked("map",G.life.open,G.life.close)
blocked("rules sheet",G.life.rules,G.life.rules)
blocked("settings",G.estate.settings,G.estate.settings)
blocked("purchase",function()G.purchase=true end,function()G.purchase=false end)
blocked("garage",toGarage,function()launch(false)end)
blocked("parking flag",function()player:SetAttribute("InParking","studio")end,function()player:SetAttribute("InParking",false)end)
blocked("foot flag",function()player:SetAttribute("OnFoot",true)end,function()player:SetAttribute("OnFoot",false)setFoot(false)G.limbo=false ui:showMenu(false)setMode()end)
prime()render(.065)
assert(G.quality==3 and flow.quality==3 and G.autoBudget.cooldown==30,"actual driving decision not applied to visual/traffic tier")
report("AUTOQUALITY64 actual",G.quality,flow.quality,"cooldown",G.autoBudget.cooldown,"manual/modal/park/foot PASS")
G.quality=oldQuality flow.quality=oldQuality G.automatic=oldAuto G.autoBudget=oldBudget flow.enabled=oldEnabled prefs()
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
